#!/usr/bin/env python3
"""Add Cyrillic glyphs to MiKrollFantasy, matching its 1px pixel outlines."""

from __future__ import annotations

import shutil
from pathlib import Path

from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import Glyph

UPP = 64
SRC = Path(r"C:\Users\Waifu bastion\Downloads\HAS UI\Font\MiKrollFantasy.ttf")
DST = Path(r"D:\Rep\IdleSummoner\assets\ui\Font\MiKrollFantasy.ttf")

# Pixel maps: top row first. '#' is ink. Baseline is the last row unless noted.
# Advance is width + 1, matching the Latin letters of the same body width.

REUSE = {
    "А": "A",
    "В": "B",
    "Е": "E",
    "К": "K",
    "М": "M",
    "Н": "H",
    "О": "O",
    "Р": "P",
    "С": "C",
    "Т": "T",
    "Х": "X",
    "а": "a",
    "е": "e",
    "о": "o",
    "р": "p",
    "с": "c",
    "у": "y",
    "х": "x",
}

# Unique uppercase. y of first row is 5 (cap height), except Ё/Й which start higher.
UPPER = {
    "Б": (5, ["####", "#...", "###.", "#..#", "#..#", "###."]),
    "Г": (5, ["####", "#...", "#...", "#...", "#...", "#..."]),
    "Д": (5, [".###.", ".#.#.", ".#.#.", ".#.#.", "#####", "#...#"]),
    "Ё": (7, ["#.#.", "....", "####", "#...", "###.", "#...", "#...", "####"]),
    "Ж": (5, ["#.#.#", "#.#.#", ".###.", ".###.", "#.#.#", "#.#.#"]),
    "З": (5, ["###.", "...#", ".##.", "...#", "...#", "###."]),
    "И": (5, ["#..#", "#..#", "#.##", "##.#", "#..#", "#..#"]),
    "Й": (7, [".##.", "....", "#..#", "#..#", "#.##", "##.#", "#..#", "#..#"]),
    "Л": (5, [".###", ".#.#", ".#.#", ".#.#", ".#.#", "#..#"]),
    "П": (5, ["####", "#..#", "#..#", "#..#", "#..#", "#..#"]),
    "У": (5, ["#..#", "#..#", "#..#", ".###", "...#", ".##."]),
    "Ф": (5, ["..#..", ".###.", "#.#.#", "#.#.#", ".###.", "..#.."]),
    "Ц": (5, ["#..#.", "#..#.", "#..#.", "#..#.", "#..#.", "#####", "....#"]),
    "Ч": (5, ["#..#", "#..#", "#..#", ".###", "...#", "...#"]),
    "Ш": (5, ["#.#.#", "#.#.#", "#.#.#", "#.#.#", "#.#.#", "#####"]),
    "Щ": (5, ["#.#.#.", "#.#.#.", "#.#.#.", "#.#.#.", "#.#.#.", "######", ".....#"]),
    "Ъ": (5, ["##...", ".#...", ".###.", ".#..#", ".#..#", ".###."]),
    "Ы": (5, ["#...#", "#...#", "###.#", "#..##", "#..##", "###.#"]),
    "Ь": (5, ["#...", "#...", "###.", "#..#", "#..#", "###."]),
    "Э": (5, ["###.", "...#", ".###", "...#", "...#", "###."]),
    "Ю": (5, ["#..##", "#.#.#", "###.#", "#.#.#", "#.#.#", "#..##"]),
    "Я": (5, [".###", "#..#", "#..#", ".###", ".#.#", "#..#"]),
}

# Unique lowercase. Body sits on y=3..0 like Latin x-height, unless noted.
LOWER = {
    "б": (5, [".##.", "#...", "###.", "#..#", "#..#", ".##."]),
    "в": (3, ["###.", "#..#", "###.", "###."]),
    "г": (3, ["###.", "#...", "#...", "#..."]),
    "д": (3, [".##.", "#..#", "#..#", "####", "#..#"]),
    "ё": (5, ["#.#.", "....", ".##.", "#..#", "###.", ".###"]),
    "ж": (3, ["#.#.#", ".###.", ".###.", "#.#.#"]),
    "з": (3, ["###.", "..#.", ".##.", "###."]),
    "и": (3, ["#..#", "#.##", "##.#", "#..#"]),
    "й": (5, [".##.", "....", "#..#", "#.##", "##.#", "#..#"]),
    "к": (3, ["#..#", "#.#.", "##..", "#.#."]),
    "л": (3, [".##.", ".#.#", ".#.#", "#..#"]),
    "м": (3, ["#...#", "##.##", "#.#.#", "#...#"]),
    "н": (3, ["#..#", "####", "#..#", "#..#"]),
    "п": (3, ["####", "#..#", "#..#", "#..#"]),
    "т": (3, ["###.", ".#..", ".#..", ".#.."]),
    "ф": (5, ["..#..", ".###.", "#.#.#", "#.#.#", ".###.", "..#..", "..#.."]),
    "ц": (3, ["#..#.", "#..#.", "#..#.", "#####", "....#"]),
    "ч": (3, ["#..#", "#..#", ".###", "...#"]),
    "ш": (3, ["#.#.#", "#.#.#", "#.#.#", "#####"]),
    "щ": (3, ["#.#.#.", "#.#.#.", "#.#.#.", "######", ".....#"]),
    "ъ": (3, ["##..", ".#..", ".##.", ".##."]),
    "ы": (3, ["#..#", "##.#", "#.##", "##.#"]),
    "ь": (3, ["#...", "##..", "#.#.", "##.."]),
    "э": (3, ["##..", "..#.", ".##.", "##.."]),
    "ю": (3, ["#.##", "###.", "#.#.", "#.##"]),
    "я": (3, [".###", "#..#", ".###", "#..#"]),
}

# д and ф and ц/щ tails go below baseline.
DESCENDERS = {
    "Ц": -1,
    "Щ": -1,
    "д": -1,
    "ф": -1,
    "ц": -1,
    "щ": -1,
}


def glyph_name(ch: str) -> str:
    return "uni%04X" % ord(ch)


def pixels_from_map(rows: list[str], top_y: int, bottom_y: int | None = None) -> set[tuple[int, int]]:
    pixels: set[tuple[int, int]] = set()
    y = top_y
    for row in rows:
        for x, cell in enumerate(row):
            if cell == "#":
                pixels.add((x, y))
        y -= 1
    if bottom_y is not None and y + 1 != bottom_y:
        raise ValueError("map height does not match top/bottom")
    return pixels


def glyph_from_pixels(pixels: set[tuple[int, int]]) -> Glyph:
    if not pixels:
        glyph = Glyph()
        glyph.numberOfContours = 0
        return glyph
    pen = TTGlyphPen(None)
    # Merge horizontal runs, then emit one rectangle per run.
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
            # TrueType filled contours are clockwise.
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


def add_glyph(font: TTFont, name: str, glyph: Glyph, advance: int) -> None:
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


def build() -> None:
    if not SRC.exists():
        raise SystemExit("source font missing: %s" % SRC)
    DST.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(SRC, DST)
    font = TTFont(DST)

    for ch, latin in REUSE.items():
        map_char(font, ch, latin)

    def emit(ch: str, top_y: int, rows: list[str]) -> None:
        bottom = DESCENDERS.get(ch)
        pixels = pixels_from_map(rows, top_y, None)
        if bottom is not None:
            lowest = min(y for _x, y in pixels)
            if lowest != bottom:
                raise SystemExit("%s lowest y %s != %s" % (ch, lowest, bottom))
        name = glyph_name(ch)
        add_glyph(font, name, glyph_from_pixels(pixels), advance_for(pixels))
        map_char(font, ch, name)

    for ch, (top_y, rows) in UPPER.items():
        emit(ch, top_y, rows)
    for ch, (top_y, rows) in LOWER.items():
        emit(ch, top_y, rows)

    os2 = font["OS/2"]
    os2.ulUnicodeRange1 = os2.ulUnicodeRange1 | (1 << 9)  # Cyrillic
    os2.ulCodePageRange1 = os2.ulCodePageRange1 | (1 << 2)  # 1251
    os2.fsSelection = os2.fsSelection  # keep original

    font["maxp"].recalc(font)
    font.save(DST)
    print("wrote", DST)


if __name__ == "__main__":
    build()
