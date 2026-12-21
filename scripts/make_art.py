"""Generate SoMaro OS assets: wallpapers, logos, bootsplash, calamares branding."""
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import os, pathlib, math

ROOT = pathlib.Path(__file__).resolve().parents[1]
prof = ROOT / "profile"


def make_mark(size):
    """SoMaro mark: dark glass disc with red accent."""
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx = cy = size // 2
    r = size // 2 - 4
    # outer ring
    d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=(220, 40, 40, 255), width=max(2, size // 64))
    # glass fill
    for i in range(r):
        t = i / r
        col = (int(30 + 10 * t), int(10 + 5 * t), int(15 + 5 * t), int(180 * (1 - t * 0.6)))
        d.ellipse((cx - r + i, cy - r + i, cx + r - i, cy + r - i), fill=col)
    # red accent dot
    dr = size // 8
    d.ellipse((cx - dr, cy - dr, cx + dr, cy + dr), fill=(220, 40, 40, 255))
    # highlight
    d.ellipse((cx - dr // 2, cy - dr // 2, cx + dr // 2, cy + dr // 2), fill=(255, 120, 120, 200))
    return im


def save(img, path, opaque=False, optimize=True):
    path = pathlib.Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    if opaque:
        bg = Image.new("RGB", img.size, (10, 10, 15))
        if img.mode in ("RGBA", "LA"):
            bg.paste(img, mask=img.split()[-1])
        else:
            bg.paste(img)
        img = bg
    img.save(path, optimize=optimize)


def wallpaper_widescreen():
    w, h = 1920, 1080
    im = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(im)
    for y in range(h):
        t = y / h
        r = int(15 + 40 * t)
        g = int(8 + 12 * t)
        b = int(20 + 25 * t)
        d.line([(0, y), (w, y)], fill=(r, g, b))
    # red glass glow
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    cx, cy = w // 2, h // 2
    for i in range(200, 0, -1):
        alpha = int(60 * (1 - i / 200))
        gd.ellipse((cx - i, cy - i, cx + i, cy + i), fill=(220, 40, 40, alpha))
    im.paste(glow, (0, 0), glow)
    # noise
    import random
    random.seed(42)
    for _ in range(5000):
        x = random.randrange(w)
        y = random.randrange(h)
        v = random.randrange(20)
        im.putpixel((x, y), (v + 15, v + 8, v + 20))
    return im


def calamares_welcome():
    w, h = 800, 480
    im = Image.new("RGB", (w, h), (15, 10, 20))
    d = ImageDraw.Draw(im)
    # red header band
    d.rectangle((0, 0, w, 96), fill=(200, 30, 30))
    mark = make_mark(128)
    im.paste(mark, (w // 2 - 64, 120), mark)
    return im


def main():
    # Wallpaper
    wp = prof / "airootfs/usr/share/wallpapers/somaro"
    wp.mkdir(parents=True, exist_ok=True)
    save(wallpaper_widescreen(), wp / "somaro-dark-glass.png", opaque=True, optimize=True)
    # Logo / mark
    logos = prof / "airootfs/usr/share/pixmaps"
    logos.mkdir(parents=True, exist_ok=True)
    save(make_mark(256), logos / "somaro-logo.png", opaque=True, optimize=True)
    # Calamares branding
    cal = prof / "airootfs/etc/calamares/branding/somaro"
    cal.mkdir(parents=True, exist_ok=True)
    save(make_mark(512), cal / "logo.png", opaque=True, optimize=True)
    save(calamares_welcome(), cal / "welcome.png", opaque=True, optimize=True)
    # Bootsplash
    bs = prof / "airootfs/usr/share/plymouth/themes/somaro"
    bs.mkdir(parents=True, exist_ok=True)
    save(make_mark(128), bs / "logo.png", opaque=True, optimize=True)
    # sddm
    sddm = prof / "airootfs/usr/share/sddm/themes/somaro"
    sddm.mkdir(parents=True, exist_ok=True)
    save(make_mark(64), sddm / "logo.png", opaque=True, optimize=True)


if __name__ == "__main__":
    main()
