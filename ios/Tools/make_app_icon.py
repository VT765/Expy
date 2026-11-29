#!/usr/bin/env python3
"""Renders Expy's app icon (blue, black and white) into the asset catalog.

The mark is the same "E" over a rounded underline as the splash screen
(UI/Splash/ExpyMark.swift), in its 360 x 492 unit frame. Writes three 1024 px
variants: the default (light) icon, the dark icon and the tinted icon.
Xcode builds every smaller size from these.

    python3 ios/Tools/make_app_icon.py [--preview DIR]
"""
import json, os, sys
from PIL import Image, ImageDraw

BLUE = (31, 95, 219)        # Theme.accent (light)
BLUE_DEEP = (22, 70, 176)   # bottom of the background gradient
BLACK = (11, 18, 32)        # Theme.ink (light)
WHITE = (255, 255, 255)
SIZE = 1024
SCALE = 1.12                # mark size relative to the original icon
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "Expy", "Assets.xcassets", "AppIcon.appiconset")

# (x, y, w, h) in mark units, from ExpyMark / MarkStroke.
STROKES = [(48, 0, 81, 372), (48, 0, 277, 69), (48, 149, 261, 64), (48, 303, 282, 69)]
LINE = (0, 456, 360, 36)


def gradient(top, bottom):
    img = Image.new("RGB", (SIZE, SIZE))
    d = ImageDraw.Draw(img)
    for y in range(SIZE):
        t = y / (SIZE - 1)
        d.line([(0, y), (SIZE, y)], fill=tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return img


def draw_mark(img, letter, line):
    d = ImageDraw.Draw(img)
    u = SCALE
    ox = (SIZE - 360 * u) / 2 + 12 * u   # optical centre: the E's open side reads lighter
    oy = (SIZE - 492 * u) / 2
    for x, y, w, h in STROKES:
        d.rectangle([ox + x * u, oy + y * u, ox + (x + w) * u - 1, oy + (y + h) * u - 1], fill=letter)
    x, y, w, h = LINE
    d.rounded_rectangle([ox + x * u - 12 * u, oy + y * u, ox + (x + w) * u - 12 * u, oy + (y + h) * u],
                        radius=h * u / 2, fill=line)
    return img


def main():
    variants = {
        # Light / default: blue with a white E and a black underline.
        "AppIcon.png": draw_mark(gradient(BLUE, BLUE_DEEP), WHITE, BLACK),
        # Dark: near-black with a white E and a blue underline.
        "AppIcon-Dark.png": draw_mark(gradient((20, 26, 40), (6, 9, 16)), WHITE, BLUE),
        # Tinted: greyscale; iOS applies the user's tint.
        "AppIcon-Tinted.png": draw_mark(Image.new("RGB", (SIZE, SIZE), (0, 0, 0)), WHITE, (150, 150, 150)),
    }
    for name, img in variants.items():
        img.save(os.path.join(OUT, name), optimize=True)
    contents = {
        "images": [
            {"filename": "AppIcon.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"},
            {"appearances": [{"appearance": "luminosity", "value": "dark"}],
             "filename": "AppIcon-Dark.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"},
            {"appearances": [{"appearance": "luminosity", "value": "tinted"}],
             "filename": "AppIcon-Tinted.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"},
        ],
        "info": {"author": "xcode", "version": 1},
    }
    with open(os.path.join(OUT, "Contents.json"), "w") as f:
        json.dump(contents, f, indent=2)
        f.write("\n")
    if "--preview" in sys.argv:
        # Home-screen sizes, to check the mark still reads small.
        out = sys.argv[sys.argv.index("--preview") + 1]
        sheet = Image.new("RGB", (60 + 40 + 29 + 80, 3 * 64), (236, 240, 246))
        for row, img in enumerate(variants.values()):
            x = 0
            for px in (60, 40, 29, 80):
                sheet.paste(img.resize((px, px), Image.LANCZOS), (x, row * 64 + (64 - px) // 2 if px < 64 else row * 64))
                x += px + 0
        sheet.save(os.path.join(out, "icon_small_sizes.png"))
        big = Image.new("RGB", (3 * 340, 330), (236, 240, 246))
        for i, img in enumerate(variants.values()):
            big.paste(img.resize((320, 320), Image.LANCZOS), (i * 340 + 10, 5))
        big.save(os.path.join(out, "icon_variants.png"))


if __name__ == "__main__":
    main()
