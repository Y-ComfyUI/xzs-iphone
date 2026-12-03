#!/usr/bin/env python3
"""在 GitHub 的 macOS 编译机上生成 App 图标（1024x1024），供 Xcode 打包使用。"""
import os
from PIL import Image, ImageDraw, ImageFilter

S = 1024
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "XZS", "Assets.xcassets", "AppIcon.appiconset", "icon-1024.png")

img = Image.new("RGB", (S, S), (10, 13, 18))
glow = Image.new("RGB", (S, S), (10, 13, 18))
dg = ImageDraw.Draw(glow)
for r in (640, 520, 400):
    dg.ellipse((S / 2 - r, S / 2 - r - 120, S / 2 + r, S / 2 + r - 120), fill=(20, 60, 45))
glow = glow.filter(ImageFilter.GaussianBlur(60))
img = Image.blend(img, glow, 0.55)

d = ImageDraw.Draw(img)
d.rounded_rectangle((232, 262, 792, 762), radius=90, fill=(16, 22, 28),
                    outline=(52, 235, 160), width=6)
for i, c in enumerate([(255, 95, 86), (255, 189, 46), (52, 235, 160)]):
    cx = 300 + i * 58
    d.ellipse((cx - 13, 300, cx + 13, 326), fill=c)
d.line((360, 490, 500, 560), fill=(240, 248, 245), width=14)
d.line((500, 560, 360, 630), fill=(240, 248, 245), width=14)
d.rectangle((560, 612, 690, 626), fill=(52, 235, 160))

os.makedirs(os.path.dirname(OUT), exist_ok=True)
img.save(OUT)
print("icon written:", OUT)
