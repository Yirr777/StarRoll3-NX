"""Draws switch/icon.jpg (the .nro's and the NSP's 256x256 icon) and switch/art/icon-star.png: Star Roll's die with a
yellow star on its face over a trail of board spaces, on green filling the whole square (the HOME menu rounds the corners
itself), with a "3" badge: Star Roll 3. Original art only.
    python switch/art/make_icon.py
"""
import math, os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
N, SS = 512, 4
S = N * SS

def star(cx, cy, r_out, r_in, rot=-90):
    pts = []
    for i in range(10):
        r = r_out if i % 2 == 0 else r_in
        a = math.radians(rot + i * 36)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts

def rotated_square(cx, cy, half, radius, angle, fill):
    """A rounded square of side 2*half turned by angle degrees, drawn on its own layer."""
    layer = Image.new("RGBA", (S, S))
    ImageDraw.Draw(layer).rounded_rectangle([cx - half, cy - half, cx + half, cy + half], radius, fill=fill)
    return layer.rotate(angle, resample=Image.BICUBIC, center=(cx, cy))

def make():
    img = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(img)
    top, bottom = (72, 200, 96), (18, 92, 52)
    for y in range(S):
        t = y / (S - 1)
        d.line([(0, y), (S, y)], fill=tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)) + (255,))

    # The trail of spaces, along a gentle wave across the lower part, each whole inside the square.
    colours = [(60, 160, 255), (235, 64, 64), (60, 160, 255), (52, 190, 80), (60, 160, 255), (255, 200, 40),
               (235, 64, 64)]
    spaces = len(colours)
    for i, c in enumerate(colours):
        t = i / (spaces - 1)
        x = (56 + t * 400) * SS
        y = (418 - 30 * math.sin(t * math.pi * 1.6 + 0.3)) * SS
        rx, ry = 27 * SS, 18 * SS
        d.ellipse([x - rx, y - ry + 6 * SS, x + rx, y + ry + 6 * SS], fill=(80, 10, 20, 150))
        d.ellipse([x - rx, y - ry, x + rx, y + ry], fill=(255, 255, 255, 255))
        d.ellipse([x - rx + 5 * SS, y - ry + 5 * SS, x + rx - 5 * SS, y + ry - 5 * SS], fill=c + (255,))

    # The die: shadow, side, face, star.
    cx, cy, half, angle = 256 * SS, 205 * SS, 118 * SS, 10
    shadow = rotated_square(cx + 14 * SS, cy + 22 * SS, half, 46 * SS, angle, (70, 8, 20, 140))
    img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(10 * SS)))
    img.alpha_composite(rotated_square(cx + 6 * SS, cy + 14 * SS, half, 46 * SS, angle, (196, 204, 226, 255)))
    img.alpha_composite(rotated_square(cx, cy, half, 46 * SS, angle, (246, 248, 253, 255)))
    d = ImageDraw.Draw(img)
    d.polygon(star(cx + 3 * SS, cy + 6 * SS, 78 * SS, 33 * SS, rot=-90 - angle), fill=(150, 80, 0, 255))
    d.polygon(star(cx, cy, 76 * SS, 32 * SS, rot=-90 - angle), fill=(255, 204, 36, 255), outline=(205, 125, 0, 255),
              width=4 * SS)
    d.polygon(star(cx - 8 * SS, cy - 10 * SS, 34 * SS, 14 * SS, rot=-90 - angle), fill=(255, 236, 140, 255))
    # The badge: a "3" in a purple disc at the top right.
    bx, by, br = 430 * SS, 82 * SS, 64 * SS
    d.ellipse([bx - br + 6 * SS, by - br + 8 * SS, bx + br + 6 * SS, by + br + 8 * SS], fill=(30, 8, 50, 150))
    d.ellipse([bx - br, by - br, bx + br, by + br], fill=(150, 64, 220, 255), outline=(255, 255, 255, 255),
              width=8 * SS)
    f = None
    for path in (os.path.join(ROOT, "..", "..", "mp4-switch", "res", "Inter-Bold.ttf"), "C:/Windows/Fonts/ariblk.ttf"):
        if os.path.exists(path):
            f = ImageFont.truetype(path, 96 * SS)
            break
    if f is not None:
        d.text((bx, by + 2 * SS), "3", font=f, fill=(255, 255, 255, 255), anchor="mm")
    return img.resize((N, N), Image.LANCZOS)

icon = make()
icon.save(os.path.join(HERE, "icon-star.png"), optimize=True)
icon.convert("RGB").resize((256, 256), Image.LANCZOS).save(os.path.join(ROOT, "switch", "icon.jpg"), quality=95)
print("icon.jpg and icon-star.png written")
