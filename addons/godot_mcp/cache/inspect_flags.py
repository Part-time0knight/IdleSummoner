from PIL import Image
import os

tileset = Image.open(r"D:\Rep\IdleSummoner\assets\dungeon\character and tileset\Dungeon_Tileset.png")
flag1 = Image.open(r"D:\Rep\IdleSummoner\assets\dungeon\items and trap_animation\flag\flag_1.png")
tile = tileset.crop((4 * 16, 7 * 16, 4 * 16 + 16, 7 * 16 + 16))
print("flag1 vs tile 4:7 equal", list(flag1.getdata()) == list(tile.getdata()))
# count differing pixels
diff = 0
for a, b in zip(flag1.getdata(), tile.getdata()):
    if a != b:
        diff += 1
print("diff pixels", diff, "of", 16 * 16)

# dump remaining row 6 and 7 tiles
out = r"D:\Rep\IdleSummoner\addons\godot_mcp\cache\screenshots"
for ay in (6, 7):
    for ax in range(10):
        crop = tileset.crop((ax * 16, ay * 16, ax * 16 + 16, ay * 16 + 16)).resize((64, 64), Image.NEAREST)
        crop.save(os.path.join(out, "tile_%d_%d.png" % (ax, ay)))

# list flag folder
flag_dir = r"D:\Rep\IdleSummoner\assets\dungeon\items and trap_animation\flag"
print("flag folder", os.listdir(flag_dir))

# gray flag tiles vs anything
for tid, ax, ay in (("5:7", 5, 7), ("6:7", 6, 7), ("4:7", 4, 7)):
    t = tileset.crop((ax * 16, ay * 16, ax * 16 + 16, ay * 16 + 16))
    opaque = sum(1 for p in t.getdata() if p[3] > 0)
    print(tid, "opaque", opaque)
