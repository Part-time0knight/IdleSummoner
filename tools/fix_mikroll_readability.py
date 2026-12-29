#!/usr/bin/env python3
"""Improve MiKrollFantasy readability: missing UI punctuation and weak Cyrillic."""

from __future__ import annotations

from pathlib import Path

from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import Glyph

UPP = 64
DST = Path(r"D:\Rep\IdleSummoner\assets\ui\Font\MiKrollFantasy.ttf")

# Only glyphs that failed the readability audit. Latin outlines stay untouched.
# Pixel maps: top row first. '#' is ink.
UPPER = {
    # Own outlines: Latin K is a near-vertical stub and is unreadable as К.
    "К": (5, ["#..#", "#.#.", "##..", "#.#.", "#..#", "#..#"]),
    "З": (5, [".##.", "#..#", "..#.", "...#", "#..#", ".##."]),
    "Э": (5, [".##.", "#..#", "..##", "...#", "#..#", ".##."]),
    "Ы": (5, ["#...#", "#...#", "###.#", "#...#", "#...#", "###.#"]),
    "Ю": (5, ["#..##", "#.#.#", "###.#", "#.#.#", "#.#.#", "#..##"]),
    "Ж": (5, ["#.#.#", "#.#.#", ".###.", ".###.", "#.#.#", "#.#.#"]),
}

LOWER = {
    "к": (3, ["#..#", "#.#.", "##..", "#.#."]),
    "з": (3, ["###.", "..#.", ".##.", "###."]),
    "э": (3, ["##..", "..#.", ".##.", "##.."]),
    "ы": (3, ["#...#", "#...#", "###.#", "#..##"]),
    "ю": (3, ["#.##", "#.#.", "###.", "#.##"]),
    "ж": (3, ["#.#.#", ".###.", ".###.", "#.#.#"]),
}

PUNCT = {
    "—": (2, ["######"]),
    "–": (2, ["####"]),
    "·": (3, [".#.", "###", ".#."]),
}


def glyph_name(ch: str) -> str:
    return "uni%04X" % ord(ch)


def pixels_from_map(rows: list[str], top_y: int) -> set[tuple[int, int]]:
    pixels: set[tuple[int, int]] = set()
    y = top_y
    for row in rows:
        for x, cell in enumerate(row):
            if cell == "#":
                pixels.add((x, y))
        y -= 1
    return pixels


def glyph_from_pixels(pixels: set[tuple[int, int]]) -> Glyph:
    if not pixels:
        glyph = Glyph()
        glyph.numberOfContours = 0
        return glyph
    pen = TTGlyphPen(None)
    by_row: dict[int, list[int]] = {}
    for x, y in pixels:
        by_row.setdefault(y, []).append(x)
    for y, xs in by_row.items():
        xs.sort()
        start = xs[0]
        prev = xs[0]
        runs: list[tuple[int, int]] = []
        for x in xs[1:]:
            if x == prev + 1:
                prev = x
                continue
            runs.append((start, prev))
            start = prev = x
        runs.append((start, prev))
        for x0, x1 in runs:
            xa, xb = x0 * UPP, (x1 + 1) * UPP
            ya, yb = y * UPP, (y + 1) * UPP
            pen.moveTo((xa, ya))
            pen.lineTo((xa, yb))
            pen.lineTo((xb, yb))
            pen.lineTo((xb, ya))
            pen.closePath()
    return pen.glyph()


def advance_for(pixels: set[tuple[int, int]]) -> int:
    if not pixels:
        return UPP
    width = max(x for x, _y in pixels) + 1
    return (width + 1) * UPP


def upsert_glyph(font: TTFont, name: str, glyph: Glyph, advance: int) -> None:
    glyf = font["glyf"]
    glyf[name] = glyph
    if glyph.numberOfContours:
        glyph.recalcBounds(glyf)
    font["hmtx"][name] = (advance, 0)
    order = font.getGlyphOrder()
    if name not in order:
        order.append(name)
        font.setGlyphOrder(order)


def map_char(font: TTFont, ch: str, name: str) -> None:
    code = ord(ch)
    for table in font["cmap"].tables:
        if table.format == 0:
            continue
        table.cmap[code] = name


def emit(font: TTFont, ch: str, top_y: int, rows: list[str]) -> None:
    pixels = pixels_from_map(rows, top_y)
    name = glyph_name(ch)
    upsert_glyph(font, name, glyph_from_pixels(pixels), advance_for(pixels))
    map_char(font, ch, name)


def main() -> None:
    font = TTFont(DST)
    for ch, (top_y, rows) in UPPER.items():
        emit(font, ch, top_y, rows)
    for ch, (top_y, rows) in LOWER.items():
        emit(font, ch, top_y, rows)
    for ch, (top_y, rows) in PUNCT.items():
        emit(font, ch, top_y, rows)
    os2 = font["OS/2"]
    os2.ulUnicodeRange1 = os2.ulUnicodeRange1 | (1 << 9)
    os2.ulCodePageRange1 = os2.ulCodePageRange1 | (1 << 2)
    font["maxp"].recalc(font)
    font.save(DST)
    print("patched", DST)


if __name__ == "__main__":
    main()
