"""SoMaro OS wallpaper drawings."""
import random
from PIL import Image, ImageDraw, ImageFilter
from art_common import *


def wall_dark_glass(w=1920, h=1080):
    img = new_dark(w, h)
    glow(img, 1500, 200, 560, 400, YELLOW, 42, 190)
    glow(img, 240, 920, 640, 430, RED, 120, 200)
    glow(img, 960, 520, 460, 300, (46, 46, 70), 90, 210)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for pts, a in [([(900, 0), (1420, 0), (780, 1080), (260, 1080)], 14),
                   ([(1460, 0), (1680, 0), (1040, 1080), (820, 1080)], 24),
                   ([(1720, 0), (1800, 0), (1160, 1080), (1080, 1080)], 12)]:
        d.polygon(pts, fill=(255, 255, 255, a))
    d.line([(900, 0), (260, 1080)], fill=RED + (150,), width=2)
    d.line([(1420, 0), (780, 1080)], fill=RED + (70,), width=2)
    d.line([(1460, 0), (820, 1080)], fill=YELLOW + (130,), width=2)
    d.line([(0, 930), (1920, 930)], fill=RED + (100,), width=1)
    img.alpha_composite(layer)
    d2 = ImageDraw.Draw(img)
    d2.rectangle([0, 929, 1920, 931], fill=RED + (90,))
    d2.rectangle([64, 964, 150, 968], fill=YELLOW + (230,))
    d2.rectangle([160, 964, 230, 968], fill=RED + (200,))
    add_noise(img, 8, 0.04)
    return img


def wall_red_horizon(w=1920, h=1080):
    img = new_dark(w, h)
    glow(img, 960, 700, 980, 180, RED, 130, 150)
    glow(img, 960, 660, 120, 100, YELLOW, 150, 70)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    dl = ImageDraw.Draw(layer)
    for i in range(-14, 15):
        dl.line([(960 + i * 62, 684), (960 + i * 250, h)], fill=RED + (72,), width=1)
    for y in (704, 730, 764, 806, 858, 922, 998, 1080):
        dl.line([(0, y), (w, y)], fill=RED + (48,), width=1)
    img.alpha_composite(layer)
    d = ImageDraw.Draw(img)
    d.ellipse([928, 628, 992, 692], fill=YELLOW + (255,))
    d.rectangle([0, 676, w, 682], fill=RED_BRIGHT + (255,))
    d.rectangle([300, 678, 1620, 680], fill=(255, 205, 205, 255))
    glow(img, 960, 680, 500, 14, RED_BRIGHT, 170, 26)
    add_noise(img, 8, 0.035)
    return img


def wall_yellow_accents(w=1920, h=1080):
    img = new_dark(w, h)
    glow(img, 1700, 880, 460, 320, YELLOW, 55, 170)
    glow(img, 120, 120, 460, 320, RED, 70, 170)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for x, bw, a, col in [(1380, 6, 220, RED), (1500, 26, 255, YELLOW), (1560, 10, 200, YELLOW),
                          (1600, 46, 235, YELLOW), (1680, 8, 160, YELLOW), (1700, 4, 180, RED),
                          (1790, 14, 220, YELLOW), (1840, 6, 160, RED)]:
        d.polygon([(x, 0), (x + bw, 0), (x + bw - 480, h), (x - 480, h)], fill=tuple(col) + (a,))
    for gx in range(9):
        for gy in range(5):
            if (gx + gy) % 3 == 0:
                d.rectangle([120 + gx * 26, 150 + gy * 26, 128 + gx * 26, 158 + gy * 26], fill=YELLOW + (190,))
    d.line([(120, 900), (760, 900)], fill=RED + (220,), width=3)
    d.line([(120, 918), (500, 918)], fill=(255, 255, 255, 46), width=1)
    d.rectangle([120, 952, 132, 964], fill=YELLOW + (230,))
    d.rectangle([140, 952, 152, 964], fill=YELLOW + (120,))
    img.alpha_composite(layer)
    add_noise(img, 8, 0.035)
    return img


def wall_grid(w=1920, h=1080):
    img = new_dark(w, h)
    glow(img, 960, 540, 960, 620, (32, 32, 52), 95, 230)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for x in range(0, w + 1, 60):
        d.line([(x, 0), (x, h)], fill=(255, 255, 255, 14), width=1)
    for y in range(0, h + 1, 60):
        d.line([(0, y), (w, y)], fill=(255, 255, 255, 14), width=1)
    for x in range(0, w + 1, 300):
        d.line([(x, 0), (x, h)], fill=(255, 255, 255, 26), width=1)
    for y in range(0, h + 1, 300):
        d.line([(0, y), (w, y)], fill=(255, 255, 255, 26), width=1)
    for x, y in [(600, 300), (1200, 300), (900, 600), (1500, 780), (300, 780)]:
        d.rectangle([x - 5, y - 5, x + 5, y + 5], fill=RED + (230,))
    for x, y in [(900, 300), (1200, 600), (600, 600), (1500, 300)]:
        d.rectangle([x - 4, y - 4, x + 4, y + 4], fill=YELLOW + (230,))
    d.polygon([(1420, 1080), (1920, 700), (1920, 730), (1470, 1080)], fill=YELLOW + (210,))
    d.polygon([(1300, 1080), (1920, 610), (1920, 618), (1320, 1080)], fill=RED + (200,))
    img.alpha_composite(layer)
    add_noise(img, 8, 0.03)
    return img


def wall_speed_trails(w=1920, h=1080):
    random.seed(7)
    img = new_dark(w, h)
    glow(img, 300, 540, 560, 400, RED, 105, 190)
    glow(img, 1620, 420, 460, 340, YELLOW, 50, 190)
    trail = Image.new("RGBA", img.size, (0, 0, 0, 0))
    dt = ImageDraw.Draw(trail)
    for y, x0, ln, col, th in [(400, 120, 700, RED_BRIGHT, 5), (520, 700, 900, YELLOW, 4),
                               (610, 20, 520, RED, 4), (760, 900, 820, YELLOW, 3), (300, 900, 600, RED, 3)]:
        dt.rectangle([x0, y, x0 + ln, y + th], fill=tuple(col) + (190,))
    img.alpha_composite(trail.filter(ImageFilter.GaussianBlur(14)))
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for _ in range(80):
        y = random.randint(50, h - 40)
        x0 = random.randint(-300, 1400)
        ln = random.randint(140, 900)
        th = random.choice([1, 1, 2, 2, 3, 4])
        col = random.choice([RED, RED, YELLOW, WHITE, RED_BRIGHT, YELLOW])
        d.rectangle([x0, y, x0 + ln, y + th], fill=tuple(col) + (random.randint(40, 190),))
    img.alpha_composite(layer)
    add_noise(img, 8, 0.035)
    return img


def wall_light(w=1920, h=1080):
    img = Image.new("RGBA", (w, h), LIGHT_BG + (255,))
    glow(img, 1600, 160, 620, 420, (255, 255, 255), 200, 200)
    glow(img, 220, 940, 640, 440, LIGHT_GREY, 170, 190)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse([1320, 620, 2140, 1440], fill=(255, 255, 255, 150))
    d.ellipse([-260, -340, 560, 480], fill=LIGHT_GREY + (140,))
    img.alpha_composite(layer)
    d2 = ImageDraw.Draw(img)
    for cx, cy, r in [(1500, 300, 220), (1500, 300, 156), (420, 830, 180), (420, 830, 116), (1500, 300, 92)]:
        d2.ellipse([cx - r, cy - r, cx + r, cy + r], outline=tuple(LIGHT_RED) + (255,), width=2)
    d2.line([(0, 768), (1920, 300)], fill=tuple(LIGHT_RED) + (100,), width=1)
    d2.line([(0, 812), (1920, 344)], fill=tuple(LIGHT_RED) + (45,), width=1)
    d2.line([(150, 150), (700, 150)], fill=tuple(LIGHT_RED) + (255,), width=4)
    d2.line([(150, 172), (460, 172)], fill=tuple(LIGHT_MID) + (255,), width=1)
    for x, y in [(900, 250), (1150, 820), (1260, 600), (760, 900), (1700, 760)]:
        d2.line([(x - 11, y), (x + 11, y)], fill=tuple(LIGHT_RED) + (255,), width=2)
        d2.line([(x, y - 11), (x, y + 11)], fill=tuple(LIGHT_RED) + (255,), width=2)
    d2.line([(1560, 880), (1820, 880)], fill=tuple(LIGHT_GOLD) + (255,), width=3)
    add_noise(img, 6, 0.018)
    return img
