"""Draws switch/art/banner.png, the README banner: Star Roll 3's icon (switch/art/icon-star.png, from make_icon.py) on the icon's green,
with the title in plain type. Original art only: no game asset, character or logo.
    python switch/art/make_banner.py
"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
FONTS = os.path.join(ROOT, "..", "..", "mp4-switch", "res")
W, H, SS = 1280, 360, 2

def font(name, size):
    for path in (os.path.join(FONTS, name), "C:/Windows/Fonts/ariblk.ttf"):
        if os.path.exists(path):
            return ImageFont.truetype(path, size * SS)
    return ImageFont.load_default()

img = Image.new("RGB", (W * SS, H * SS))
top, bottom = (64, 190, 92), (16, 84, 48)
d = ImageDraw.Draw(img)
for y in range(H * SS):
    t = y / (H * SS - 1)
    d.line([(0, y), (W * SS, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bottom)))
# The icon's board spaces, scattered along the bottom.
colors = [(255, 72, 72), (66, 166, 255), (52, 196, 72), (255, 204, 40)]
for i in range(14):
    x, y = (60 + i * 92) * SS, (H - 38 - (i % 3) * 14) * SS
    d.ellipse([x - 34 * SS, y - 18 * SS, x + 34 * SS, y + 18 * SS], fill=colors[i % 4], outline="white",
              width=5 * SS)
icon = Image.open(os.path.join(HERE, "icon-star.png")).convert("RGBA").resize((280 * SS, 280 * SS),
                                                                                   Image.LANCZOS)
shadow = Image.new("RGBA", icon.size, (0, 0, 0, 0))
shadow.putalpha(icon.getchannel("A").point(lambda a: a * 0.45))
shadow = shadow.filter(ImageFilter.GaussianBlur(10 * SS))
img.paste(shadow, (48 * SS, 46 * SS), shadow)
img.paste(icon, (40 * SS, 32 * SS), icon)

title, sub = font("Inter-Bold.ttf", 76), font("Inter-Bold.ttf", 31)
x = 360 * SS
def text(xy, s, f, fill):
    d.text((xy[0] + 4 * SS, xy[1] + 5 * SS), s, font=f, fill=(8, 48, 24))
    d.text(xy, s, font=f, fill=fill, stroke_width=0)
title = font("Inter-Bold.ttf", 104)
text((x, 62 * SS), "Star", title, "white")
text((x + d.textlength("Star ", font=title), 62 * SS), "Roll 3", title, (255, 214, 64))
text((x + 4 * SS, 200 * SS), "The third N64 party, native on Switch homebrew", sub, (220, 234, 255))
img.resize((W, H), Image.LANCZOS).save(os.path.join(HERE, "banner.png"), optimize=True)
print("banner.png written")
