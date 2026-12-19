#!/usr/bin/env python3
"""SoMaro OS 1.00.1 Early Access - art generator.

Draws every SoMaro visual asset with Pillow so the ISO ships the exact SoMaro
look: cyber red, deep black, electric yellow.
"""
import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

import art_common
from art_common import *
from art_walls import *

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


def make_splash(w=1024, h=768):
    img = new_dark(w, h)
    glow(img, w // 2, h // 2, 460, 330, RED, 60, 180)
    glow(img, w // 2, h // 2, 260, 190, YELLOW, 45, 160)
    m = make_mark(168)
    img.alpha_composite(m, (w // 2 - 84, 150))
    d = ImageDraw.Draw(img)
    d.text((w // 2, 336), "SoMaro OS", font=font("bold", 62), fill=WHITE + (255,), anchor="ma")
    d.text((w // 2, 404), "1.00.1 EARLY ACCESS", font=font("mono", 22), fill=YELLOW + (255,), anchor="ma")
    d.rectangle([w // 2 - 110, 436, w // 2 + 110, 439], fill=RED + (255,))
    d.text((w // 2, 470), "Starting SoMaro OS...", font=font("monoreg", 18), fill=GREY + (255,), anchor="ma")
    d.text((w // 2, h - 38), "Real Arch Linux base  ·  Hyprland desktop  ·  SoMaro tools in your colours",
           font=font("monoreg", 13), fill=DIM + (255,), anchor="ma")
    return img


def make_sddm_bg(w=1920, h=1080):
    img = wall_dark_glass(w, h)
    m = make_mark(260)
    img.alpha_composite(m, (w // 2 - 130, 170))
    d = ImageDraw.Draw(img)
    d.text((w // 2, 480), "SoMaro OS", font=font("bold", 74), fill=WHITE + (255,), anchor="ma")
    d.text((w // 2, 556), "1.00.1 EARLY ACCESS", font=font("mono", 26), fill=YELLOW + (255,), anchor="ma")
    d.rectangle([w // 2 - 150, 590, w // 2 + 150, 594], fill=RED + (255,))
    d.text((w // 2, 640), "Sign in to your desktop", font=font("monoreg", 20), fill=GREY + (255,), anchor="ma")
    return img


def make_grub_bg(w=1920, h=1080):
    img = new_dark(w, h)
    glow(img, 200, 180, 420, 320, RED, 85, 180)
    glow(img, 1720, 900, 460, 340, YELLOW, 40, 180)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for x in range(0, w, 80):
        d.line([(x, 0), (x, h)], fill=(255, 255, 255, 10), width=1)
    for y in range(0, h, 80):
        d.line([(0, y), (w, y)], fill=(255, 255, 255, 10), width=1)
    img.alpha_composite(layer)
    m = make_mark(112)
    img.alpha_composite(m, (72, 56))
    d2 = ImageDraw.Draw(img)
    d2.text((200, 84), "SoMaro OS", font=font("bold", 46), fill=WHITE + (255,))
    d2.text((200, 134), "1.00.1 EARLY ACCESS", font=font("mono", 18), fill=YELLOW + (255,))
    d2.rectangle([72, 180, w - 72, 182], fill=RED + (255,))
    d2.text((w // 2, h - 108), "Select an entry with the arrow keys and press Enter", font=font("monoreg", 19), fill=GREY + (255,), anchor="ma")
    d2.text((w // 2, h - 72), "CYBER RED  ·  DEEP BLACK  ·  ELECTRIC YELLOW", font=font("mono", 15), fill=YELLOW + (255,), anchor="ma")
    d2.rectangle([w // 2 - 120, h - 136, w // 2 + 120, h - 134], fill=RED + (255,))
    add_noise(img, 8, 0.03)
    return img


def make_nine_slice(out_dir, name, w, h, color, radius):
    from PIL import Image, ImageDraw
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, w - 1, h - 1], radius=radius, fill=color, outline=color, width=1)
    save(img, out_dir / name)


def make_calamares_welcome(w=1280, h=720):
    img = new_dark(w, h)
    glow(img, w - 180, h - 120, 300, 240, RED, 100, 150)
    glow(img, 180, 120, 260, 200, YELLOW, 55, 150)
    # background mark watermark
    m = make_mark(420)
    img.alpha_composite(m, (w // 2 - 210, 120))
    d = ImageDraw.Draw(img)
    # header
    d.text((40, 34), "SoMaro OS", font=font("bold", 30), fill=WHITE + (255,))
    d.text((40, 70), "1.00.1 EARLY ACCESS", font=font("mono", 13), fill=YELLOW + (255,))
    d.text((w - 40, 40), "CALAMARES INSTALLER", font=font("mono", 15), fill=WHITE + (255,), anchor="ra")
    d.rectangle([w - 240, 62, w - 40, 64], fill=YELLOW + (255,))
    d.text((40, 118), "Welcome to your new desktop.", font=font("bold", 30), fill=WHITE + (255,))
    d.text((40, 160), "Five SoMaro tiles are ready: pick a look, add games, set up NVIDIA and keep it updated.",
           font=font("monoreg", 15), fill=GREY + (255,))
    # tiles
    tiles = [("theme", "Theme", "Dark main, light", "One click switch"),
             ("wallpaper", "Wallpaper", "Five dark, one light", "Red and yellow lines"),
             ("gaming", "Gaming setup", "Steam, Lutris,", "RetroArch, Sober"),
             ("nvidia", "NVIDIA setup", "GT 630 legacy", "nouveau + safe"),
             ("update", "Updates", "System and AUR", "Flatpak apps too")]
    tile_w, tile_h = 232, 196
    gap = 16
    x0 = 40
    y0 = 200
    for i, (key, title, l1, l2) in enumerate(tiles):
        x = x0 + i * (tile_w + gap)
        y = y0
        d.rounded_rectangle([x, y, x + tile_w, y + tile_h], radius=14,
                            fill=CARD + (255,), outline=BORDER + (255,), width=1)
        d.rectangle([x + 1, y + 1, x + tile_w - 1, y + 4], fill=YELLOW + (255,))
        # icon circle
        cx, cy = x + 36, y + 52
        d.ellipse([cx - 22, cy - 22, cx + 22, cy + 22], outline=YELLOW + (255,), width=2)
        if key == "theme":
            for col, (ix, iy) in zip([RED, WHITE, YELLOW], [(cx, cy - 8), (cx - 7, cy + 5), (cx + 7, cy + 5)]):
                d.ellipse([ix - 4, iy - 4, ix + 4, iy + 4], fill=col + (255,))
        elif key == "wallpaper":
            d.rectangle([cx - 14, cy - 10, cx + 14, cy + 10], outline=YELLOW + (255,), width=2)
            d.polygon([(cx - 6, cy + 6), (cx + 2, cy - 4), (cx + 6, cy + 6)], fill=RED + (255,))
        elif key == "gaming":
            d.rounded_rectangle([cx - 14, cy - 12, cx + 14, cy + 12], radius=6, outline=YELLOW + (255,), width=2)
            d.text((cx, cy), "+", font=font("bold", 18), fill=RED + (255,), anchor="mm")
        elif key == "nvidia":
            d.rectangle([cx - 14, cy - 14, cx + 14, cy + 14], outline=YELLOW + (255,), width=2)
            for yy in (-6, 6):
                d.rectangle([cx - 14, cy + yy - 2, cx - 10, cy + yy + 2], fill=RED + (255,))
                d.rectangle([cx + 10, cy + yy - 2, cx + 14, cy + yy + 2], fill=RED + (255,))
        else:
            d.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], outline=YELLOW + (255,), width=2)
            d.text((cx + 2, cy), "↓", font=font("bold", 16), fill=RED + (255,), anchor="mm")
        d.text((x + 18, y + 108), title, font=font("bold", 17), fill=WHITE + (255,))
        d.text((x + 18, y + 126), l1, font=font("monoreg", 11), fill=GREY + (255,))
        d.text((x + 18, y + 146), l2, font=font("monoreg", 11), fill=YELLOW + (255,))
    d.text((w // 2, h - 28), "Real Arch Linux base  ·  Hyprland desktop  ·  SoMaro tools in your colours",
           font=font("monoreg", 13), fill=DIM + (255,), anchor="ma")
    return img


def make_slide_desktop(w=640, h=360):
    img = new_dark(w, h)
    glow(img, w - 120, h - 80, 160, 120, RED, 80, 130)
    glow(img, 120, 80, 140, 100, YELLOW, 50, 130)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for x in range(0, w, 40):
        d.line([(x, 0), (x, h)], fill=(255, 255, 255, 10), width=1)
    for y in range(0, h, 40):
        d.line([(0, y), (w, y)], fill=(255, 255, 255, 10), width=1)
    img.alpha_composite(layer)
    # waybar pill
    d2 = ImageDraw.Draw(img)
    d2.rounded_rectangle([24, 24, w - 24, 56], radius=18, fill=(16, 16, 23, 220), outline=RED + (120,), width=1)
    d2.ellipse([36, 32, 52, 48], fill=YELLOW + (255,))
    d2.text((60, 34), "SoMaro", font=font("bold", 13), fill=WHITE + (255,))
    d2.rounded_rectangle([96, 32, 112, 48], radius=8, fill=RED + (255,))
    d2.rounded_rectangle([120, 32, 136, 48], radius=8, fill=(42, 42, 51, 255))
    d2.rounded_rectangle([144, 32, 160, 48], radius=8, fill=(42, 42, 51, 255))
    d2.rounded_rectangle([w - 130, 32, w - 40, 48], radius=10, fill=(42, 42, 51, 255))
    d2.text((w - 85, 34), "18:30", font=font("mono", 12), fill=YELLOW + (255,), anchor="ma")
    # kitty terminal
    d2.rounded_rectangle([40, 80, w - 40, h - 40], radius=14, fill=(10, 10, 15, 240), outline=RED + (200,), width=2)
    d2.rounded_rectangle([40, 80, w - 40, 108], radius=14, fill=(16, 16, 23, 255))
    for x, col in zip((52, 68, 84), [RED, YELLOW, GREY]):
        d2.ellipse([x, 90, x + 12, 102], fill=col + (255,))
    d2.text((w // 2, 88), "kitty - soMaro", font=font("monoreg", 11), fill=GREY + (255,), anchor="ma")
    for i, line in enumerate(["> fastfetch", "> somaro-devcheck", "> nvim main.py", "> code ."]):
        d2.text((56, 124 + i * 26), line, font=font("mono", 12), fill=YELLOW + (255,))
    d2.line([(56, h - 56), (w - 56, h - 56)], fill=(42, 42, 51, 255), width=1)
    d2.text((w // 2, h - 24), "Rounded corners, soft shadows, 150-250 ms motion, light on the GT 630",
            font=font("monoreg", 11), fill=DIM + (255,), anchor="ma")
    d2.text((w // 2, 18), "A fast Hyprland desktop", font=font("bold", 20), fill=WHITE + (255,), anchor="ma")
    d2.text((w // 2, 44), "WAYBAR · WOFI · KITTY · MAKO · HYPRLOCK · HYPRPAPER", font=font("mono", 10), fill=YELLOW + (255,), anchor="ma")
    return img


def make_slide_tools(w=640, h=360):
    img = new_dark(w, h)
    glow(img, 120, 300, 200, 160, RED, 90, 140)
    glow(img, 520, 80, 180, 140, YELLOW, 55, 140)
    d = ImageDraw.Draw(img)
    d.text((w // 2, 30), "SoMaro tools", font=font("bold", 22), fill=WHITE + (255,), anchor="ma")
    d.text((w // 2, 56), "MADE FOR THIS DESKTOP, IN YOUR COLOURS", font=font("mono", 10), fill=YELLOW + (255,), anchor="ma")
    card_w, card_h = 188, 92
    gap = 14
    x0 = 38
    y0 = 86
    cards = [("Theme", "somaro"), ("Wallpaper", "somaro"), ("NVIDIA setup", "somaro"),
             ("NTFS share", "somaro"), ("Updates", "somaro"), ("Keybindings", "somaro")]
    for i, (title, sub) in enumerate(cards):
        col = i % 3
        row = i // 3
        x = x0 + col * (card_w + gap)
        y = y0 + row * (card_h + gap)
        d.rounded_rectangle([x, y, x + card_w, y + card_h], radius=14, fill=CARD2 + (255,), outline=BORDER + (255,), width=1)
        cx, cy = x + 30, y + 30
        if title == "Theme":
            d.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], outline=YELLOW + (255,), width=2)
            for colr, (ix, iy) in zip([RED, WHITE, YELLOW], [(cx, cy - 6), (cx - 5, cy + 4), (cx + 5, cy + 4)]):
                d.ellipse([ix - 3, iy - 3, ix + 3, iy + 3], fill=colr + (255,))
        elif title == "Wallpaper":
            d.rectangle([cx - 14, cy - 10, cx + 14, cy + 10], outline=YELLOW + (255,), width=2)
            d.polygon([(cx - 6, cy + 6), (cx + 2, cy - 4), (cx + 6, cy + 6)], fill=RED + (255,))
        elif title == "NVIDIA setup":
            d.rectangle([cx - 14, cy - 14, cx + 14, cy + 14], outline=YELLOW + (255,), width=2)
            for yy in (-6, 6):
                d.rectangle([cx - 14, cy + yy - 2, cx - 10, cy + yy + 2], fill=RED + (255,))
                d.rectangle([cx + 10, cy + yy - 2, cx + 14, cy + yy + 2], fill=RED + (255,))
        elif title == "NTFS share":
            d.rectangle([cx - 14, cy - 14, cx + 14, cy + 14], outline=RED + (255,), width=2)
            for yy in (-6, 6):
                d.rectangle([cx - 14, cy + yy - 2, cx - 10, cy + yy + 2], fill=YELLOW + (255,))
                d.rectangle([cx + 10, cy + yy - 2, cx + 14, cy + yy + 2], fill=YELLOW + (255,))
        elif title == "Updates":
            d.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], outline=YELLOW + (255,), width=2)
            d.text((cx + 2, cy), "↓", font=font("bold", 16), fill=RED + (255,), anchor="mm")
        else:
            d.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], outline=YELLOW + (255,), width=2)
            d.text((cx, cy), "?", font=font("bold", 16), fill=RED + (255,), anchor="mm")
        d.text((x + 56, y + 16), title, font=font("bold", 14), fill=WHITE + (255,))
        d.text((x + 56, y + 42), sub, font=font("mono", 11), fill=YELLOW + (255,))
    d.text((w // 2, h - 18), "Super + / shows every key  ·  Super + T opens SoMaro Welcome",
           font=font("monoreg", 11), fill=DIM + (255,), anchor="ma")
    return img


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", required=True)
    ap.add_argument("--fonts", action="append", default=[])
    args = ap.parse_args()
    prof = Path(args.profile)
    art_common.FONT_DIRS = list(args.fonts) + [str(prof / "airootfs/usr/share/fonts"), "/usr/share/fonts", "/tmp/fonts"]
    art = prof / "airootfs/usr/share/somaro/art"
    art.mkdir(parents=True, exist_ok=True)
    wdir = prof / "airootfs/usr/share/wallpapers/somaro"
    wdir.mkdir(parents=True, exist_ok=True)
    cdir = prof / "airootfs/etc/calamares/branding/somaro"
    cdir.mkdir(parents=True, exist_ok=True)
    plydir = prof / "airootfs/usr/share/plymouth/themes/somaro"
    plydir.mkdir(parents=True, exist_ok=True)
    sddmdir = prof / "airootfs/usr/share/sddm/themes/somaro"
    sddmdir.mkdir(parents=True, exist_ok=True)
    grubdir = prof / "grub/themes/somaro"
    grubdir.mkdir(parents=True, exist_ok=True)
    sysdir = prof / "syslinux"
    sysdir.mkdir(parents=True, exist_ok=True)

    for px in (32, 64, 128, 256, 512, 1024):
        save(make_mark(px), art / f"mark-{px}.png")
    for px in (128, 256, 512):
        save(make_mascot(px), art / f"mascot-{px}.png")
    save(make_splash(1024, 768), plydir / "splash.png")
    save(make_sddm_bg(1920, 1080), sddmdir / "background.png")
    save(make_grub_bg(1920, 1080), grubdir / "background.png")
    for i, fn in enumerate([wall_dark_glass, wall_red_horizon, wall_yellow_accents, wall_grid, wall_speed_trails]):
        save(fn(), wdir / f"somaro-{['dark-glass', 'red-horizon', 'yellow-accents', 'grid', 'speed-trails'][i]}.png")
    save(wall_light(), wdir / "somaro-light.png")
    save(make_calamares_welcome(1280, 720), cdir / "welcome.png")
    for fn, name in [(make_slide_desktop, "slide-desktop.png"), (make_slide_tools, "slide-tools.png")]:
        save(fn(), cdir / name)
    # slide-logo: mark on a card
    logo = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    ImageDraw.Draw(logo).rounded_rectangle([0, 0, 639, 359], radius=18, fill=CARD + (255,), outline=BORDER + (255,), width=1)
    logo.alpha_composite(make_mark(220), (210, 70))
    save(logo, cdir / "slide-logo.png")
    # syslinux splash
    save(make_splash(640, 480), sysdir / "splash.png")
    # nine slices for GRUB theme
    make_nine_slice(grubdir, "box_c.png", 16, 16, (20, 20, 27, 230), 6)
    for n in ("nw", "n", "ne", "w", "e", "sw", "s", "se"):
        make_nine_slice(grubdir, f"box_{n}.png", 16, 16, (20, 20, 27, 230), 6)
    # small icons
    icon_dir = prof / "airootfs/usr/share/icons/hicolor/256x256/apps"
    icon_dir.mkdir(parents=True, exist_ok=True)
    save(make_mascot(256), icon_dir / "somaro-mascot.png")
    save(make_mark(256), prof / "airootfs/usr/share/pixmaps/somaro-mark.png")
    print("SoMaro art generated under", prof)


if __name__ == "__main__":
    main()
