from PIL import Image
import os

src = r"D:\Rep\IdleSummoner\addons\godot_mcp\cache\screenshots\hud_flags_combat_verify.png"
im = Image.open(src)
print("shot", im.size)
sx = im.size[0] / 1280.0
sy = im.size[1] / 720.0
out = r"D:\Rep\IdleSummoner\addons\godot_mcp\cache\screenshots"

def crop_vp(name, x, y, w, h, zoom=3):
    box = (
        int(x * sx),
        int(y * sy),
        int((x + w) * sx),
        int((y + h) * sy),
    )
    c = im.crop(box)
    if zoom != 1:
        c = c.resize((c.size[0] * zoom, c.size[1] * zoom), Image.NEAREST)
    path = os.path.join(out, name)
    c.save(path)
    print(name, box, c.size)

crop_vp("hud_flags_hp_bar.png", 0, 0, 480, 100, 2)
crop_vp("hud_flags_slots.png", 480, 520, 360, 180, 3)
crop_vp("hud_flags_summoner_name.png", 980, 200, 280, 180, 3)
crop_vp("hud_flags_arena.png", 280, 130, 740, 200, 2)

# flag pixel compare between verify and t1, tight north-wall flag boxes
t1 = Image.open(r"D:\Rep\IdleSummoner\addons\godot_mcp\cache\screenshots\hud_flags_combat_verify_t1.png")
# flags around viewport x ~ 8*16*3 + origin. We'll just crop a north wall strip.
box = (int(520 * sx), int(150 * sy), int(760 * sx), int(230 * sy))
a = im.crop(box)
b = t1.crop(box)
diff = sum(1 for p, q in zip(a.getdata(), b.getdata()) if p != q)
print("north flag strip diffs", diff, "of", a.size[0] * a.size[1])
a.resize((a.size[0] * 2, a.size[1] * 2), Image.NEAREST).save(os.path.join(out, "hud_flags_north_t0.png"))
b.resize((b.size[0] * 2, b.size[1] * 2), Image.NEAREST).save(os.path.join(out, "hud_flags_north_t1.png"))
