"""SoMaro OS core helpers (theme, wallpaper) shared by somaro-theme and somaro-wallpaper."""
import shutil
import subprocess
import time
from pathlib import Path

WALL_DIR = "/usr/share/wallpapers/somaro"
WALLPAPERS = [
    ("Dark Glass", "somaro-dark-glass.png"),
    ("Red Horizon", "somaro-red-horizon.png"),
    ("Electric Yellow", "somaro-yellow-accents.png"),
    ("Deep Grid", "somaro-grid.png"),
    ("Speed Trails", "somaro-speed-trails.png"),
    ("Light - Warm Paper", "somaro-light.png"),
]
DEFAULT_WALL = f"{WALL_DIR}/somaro-dark-glass.png"
LIGHT_WALL = f"{WALL_DIR}/somaro-light.png"
THEME_CSS_DIR = "/usr/share/somaro/theme"


def home():
    return Path.home()


def state_dir():
    d = home() / ".config/somaro"
    d.mkdir(parents=True, exist_ok=True)
    return d


def read_state(name, default=""):
    try:
        return (state_dir() / name).read_text().strip() or default
    except OSError:
        return default


def write_state(name, value):
    (state_dir() / name).write_text(value + "\n")


def notify(title, body):
    if shutil.which("notify-send"):
        subprocess.Popen(["notify-send", "-i", "/usr/share/somaro/art/mark-64.png", title, body],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def set_wallpaper(path):
    conf = home() / ".config/hypr/hyprpaper.conf"
    conf.parent.mkdir(parents=True, exist_ok=True)
    conf.write_text(f"# SoMaro OS wallpaper daemon\npreload = {path}\nwallpaper = ,{path}\nsplash = false\nipc = on\n")
    write_state("wallpaper", path)
    subprocess.run(["pkill", "-x", "hyprpaper"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(0.25)
    if shutil.which("hyprpaper") and (home() / ".config/hypr/hyprpaper.conf").exists():
        subprocess.Popen(["hyprpaper"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                         start_new_session=True)


def _write_gtk(theme):
    light = theme == "light"
    name = "SoMaro-Light" if light else "SoMaro-Dark"
    dark_flag = "0" if light else "1"
    gtk3 = home() / ".config/gtk-3.0"
    gtk4 = home() / ".config/gtk-4.0"
    gtk3.mkdir(parents=True, exist_ok=True)
    gtk4.mkdir(parents=True, exist_ok=True)
    (gtk3 / "settings.ini").write_text(
        "[Settings]\n"
        f"gtk-theme-name={name}\n"
        "gtk-icon-theme-name=Adwaita\n"
        "gtk-font-name=Inter 10\n"
        "gtk-cursor-theme-name=Adwaita\n"
        f"gtk-application-prefer-dark-theme={dark_flag}\n"
        "gtk-decoration-layout=menu:close\n"
        "gtk-enable-animations=true\n"
    )
    (gtk4 / "settings.ini").write_text(
        "[Settings]\n"
        f"gtk-theme-name={name}\n"
        "gtk-icon-theme-name=Adwaita\n"
        "gtk-font-name=Inter 10\n"
        f"gtk-application-prefer-dark-theme={dark_flag}\n"
        "gtk-decoration-layout=menu:close\n"
        "gtk-enable-animations=true\n"
    )
    base3 = "resource:///org/gtk/libgtk/theme/Adwaita/gtk-contained-dark.css"
    if light:
        base3 = "resource:///org/gtk/libgtk/theme/Adwaita/gtk-contained.css"
    (gtk3 / "gtk.css").write_text(f"/* SoMaro OS {theme} overrides */\n@import url(\"{base3}\");\n")
    (gtk4 / "gtk.css").write_text(f"/* SoMaro OS {theme} overrides */\n")


def _write_waybar(theme):
    src = Path(THEME_CSS_DIR) / f"waybar-{theme}.css"
    dst = home() / ".config/waybar/style.css"
    if src.exists():
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, dst)
        subprocess.run(["pkill", "-SIGUSR2", "-x", "waybar"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def apply_theme(theme):
    theme = "light" if theme == "light" else "dark"
    write_state("theme", theme)
    if theme == "light":
        current = read_state("wallpaper", DEFAULT_WALL)
        if current != LIGHT_WALL:
            write_state("dark_wallpaper", current)
        set_wallpaper(LIGHT_WALL)
    else:
        dark_wall = read_state("dark_wallpaper", DEFAULT_WALL)
        if not Path(dark_wall).exists():
            dark_wall = DEFAULT_WALL
        set_wallpaper(dark_wall)
    _write_gtk(theme)
    _write_waybar(theme)
    notify("SoMaro theme", f"{theme.title()} theme applied")
    return theme
