"""Regenerate every iOS AppIcon PNG from one square source image.

usage: python make_ios_icons.py <source.png> <AppIcon.appiconset dir>
Icons are flattened onto white with no alpha channel (App Store rejects a
1024px marketing icon with transparency).
"""
import json, os, sys
from PIL import Image

src, out = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGBA")
w, h = im.size
side = min(w, h)
im = im.crop(((w - side) // 2, (h - side) // 2, (w + side) // 2, (h + side) // 2))
flat = Image.new("RGB", im.size, (255, 255, 255))
flat.paste(im, mask=im.split()[3])

contents = json.load(open(os.path.join(out, "Contents.json")))
done = set()
for entry in contents["images"]:
    name = entry.get("filename")
    if not name or name in done:
        continue
    px = round(float(entry["size"].split("x")[0]) * int(entry["scale"].rstrip("x")))
    flat.resize((px, px), Image.LANCZOS).save(os.path.join(out, name), optimize=True)
    done.add(name)
    print(f"{name}: {px}px")
print(f"source {w}x{h}; {len(done)} icons written")
