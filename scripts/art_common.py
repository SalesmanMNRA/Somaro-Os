#!/usr/bin/env python3
"""Shared helpers for the SoMaro OS art generators.

Draws every SoMaro visual asset with Pillow so the ISO ships the exact SoMaro
look: cyber red, deep black, electric yellow.
"""
import fnmatch
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

RED = (225, 29, 46)
RED_BRIGHT = (255, 45, 63)
RED_DARK = (122, 20, 32)
YELLOW = (255, 214, 10)
YELLOW_SOFT = (255, 225, 77)
WHITE = (245, 245, 242)
GREY = (154, 154, 163)
DIM = (106, 106, 117)
BLACK = (7, 7, 10)
INK = (5, 5, 7)
CARD = (16, 16, 23)
CARD2 = (20, 20, 27)
BORDER = (42, 42, 51)
LIGHT_BG = (244, 241, 234)
LIGHT_GREY = (231, 226, 216)
LIGHT_TEXT = (23, 23, 27)
LIGHT_MID = (107, 103, 95)
LIGHT_RED = (216, 30, 44)
LIGHT_GOLD = (154, 116, 0)

FONT_DIRS = ["/usr/share/fonts", "/tmp/fonts"]
FONT_CACHE = {}


def find_font(patterns):
    for root in FONT_DIRS:
        if not os.path.isdir(root):
            continue
        for pat in patterns:
            hits = []
            for dirpath, _dirs, files in os.walk(root):
                for name in files:
                    if fnmatch.fnmatch(name.lower(), pat.lower()):
                        hits.append(os.path.join(dirpath, name))
            if hits:
                hits.sort()
                return hits[0]
    return None


def font(kind, size):
    key = (kind, size)
    if key in FONT_CACHE:
        return FONT_CACHE[key]
    patterns = {
        "bold": ["montserrat-extrabold.ttf", "*montserrat*extrabold*.ttf", "*montserrat*bold*.ttf", "*montserrat*.ttf", "dejavusans-bold.ttf"],
        "semi": ["montserrat-semibold.ttf", "*montserrat*semibold*.ttf", "*montserrat*.ttf", "dejavusans.ttf"],
        "mono": ["jetbrainsmono-bold.ttf", "jetbrainsmono-regular.ttf", "*jetbrainsmono*.ttf", "dejavusansmono.ttf"],
        "monoreg": ["jetbrainsmono-regular.ttf", "*jetbrainsmono*.ttf", "dejavusansmono.ttf"],
        "fa": ["vazirmatn-bold.ttf", "*vazirmatn*.ttf", "dejavusans-bold.ttf"],
    }
    path = find_font(patterns[kind])
    if path:
        f = ImageFont.truetype(path, size)
    else:
        try:
            f = ImageFont.load_default(size=size)
        except TypeError:
            f = ImageFont.load_default()
    FONT_CACHE[key] = f
    return f


def new_dark(w=1920, h=1080, base=BLACK):
    return Image.new("RGBA", (w, h), base + (255,))


def glow(img, cx, cy, rx, ry, color, alpha=110, blur=140):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=tuple(color) + (alpha,))
    layer = layer.filter(ImageFilter.GaussianBlur(blur))
    img.alpha_composite(layer)


def add_noise(img, sigma=8, opacity=0.035):
    noise = Image.effect_noise(img.size, sigma).convert("L")
    overlay = Image.merge("RGBA", (noise, noise, noise, Image.new("L", img.size, int(255 * opacity))))
    img.alpha_composite(overlay)


def save(img, path, opaque=False, optimize=True):
    from pathlib import Path
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    out = img
    if opaque or img.mode == "RGBA":
        out = img.convert("RGB")
    out.save(path, "PNG", optimize=optimize)

def make_mark(px):
    """Geometric angular S inside a hex shield: red border, yellow-to-red S on black."""
    w = 1024
    img = Image.new("RGBA", (w, w), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    shield = [(512, 52), (920, 186), (920, 548), (512, 972), (104, 548), (104, 186)]
    d.polygon(shield, fill=BLACK + (255,))
    d.line(shield + [shield[0]], fill=RED + (255,), width=46, joint="curve")
    d.polygon([(462, 118), (512, 96), (562, 118), (512, 146)], fill=YELLOW + (255,))

    cell = 76
    cols, rows = 3, 5
    x0 = 512 - (cols * cell) // 2 - 14
    y0 = 512 - (rows * cell) // 2 + 16
    grid = ["XXX", "X..", "XXX", "..X", "XXX"]
    for r, row in enumerate(grid):
        for c, ch in enumerate(row):
            if ch != "X":
                continue
            col = YELLOW if r < 3 else RED
            py = y0 + r * cell
            bx = x0 + c * cell - r * 14
            slant = 20
            pts = [(bx + slant, py), (bx + cell + slant, py), (bx + cell, py + cell), (bx, py + cell)]
            d.polygon(pts, fill=col + (255,))
    if px == w:
        return img
    return img.resize((px, px), Image.LANCZOS)


def make_mascot(px):
    """Small cyber mascot: helmet, glowing visor, antenna, yellow ears, black body."""
    w = 1024
    img = Image.new("RGBA", (w, w), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([286, 704, 738, 980], radius=96, fill=CARD + (255,), outline=RED + (255,), width=30)
    d.polygon([(430, 800), (512, 760), (594, 800), (594, 840), (512, 800), (430, 840)], fill=YELLOW + (255,))
    d.polygon([(470, 880), (554, 880), (554, 912), (470, 912)], fill=RED + (255,))
    d.line([(512, 190), (512, 92)], fill=RED + (255,), width=26)
    d.ellipse([476, 40, 548, 112], fill=YELLOW + (255,))
    d.rounded_rectangle([208, 388, 282, 560], radius=30, fill=YELLOW + (255,))
    d.rounded_rectangle([742, 388, 816, 560], radius=30, fill=YELLOW + (255,))
    d.rounded_rectangle([252, 176, 772, 720], radius=170, fill=CARD + (255,), outline=RED + (255,), width=30)
    d.rounded_rectangle([316, 356, 708, 500], radius=66, fill=INK + (255,), outline=YELLOW + (255,), width=20)
    d.rounded_rectangle([382, 396, 448, 462], radius=24, fill=YELLOW + (255,))
    d.rounded_rectangle([576, 396, 642, 462], radius=24, fill=YELLOW + (255,))
    d.rounded_rectangle([350, 372, 470, 388], radius=8, fill=(255, 255, 255, 50))
    d.rounded_rectangle([448, 596, 576, 628], radius=16, fill=RED + (255,))
    if px == w:
        return img
    return img.resize((px, px), Image.LANCZOS)
