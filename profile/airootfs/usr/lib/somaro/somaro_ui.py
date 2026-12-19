"""SoMaro OS shared Qt (PyQt6) look for the SoMaro tools."""
from pathlib import Path

from PyQt6.QtCore import Qt
from PyQt6.QtGui import QPixmap
from PyQt6.QtWidgets import (QApplication, QFrame, QHBoxLayout, QLabel,
                             QSizePolicy, QVBoxLayout)

ART = "/usr/share/somaro/art"

PALETTES = {
    "dark": {
        "bg": "#07070A", "bg2": "#0B0B10", "card": "#101017", "card2": "#14141C",
        "border": "#25252F", "text": "#F5F5F2", "muted": "#9A9AA3",
        "red": "#E11D2E", "red_hover": "#FF2D3F", "red_soft": "#3A1118",
        "yellow": "#FFD60A", "on_red": "#FFFFFF",
    },
    "light": {
        "bg": "#F4F1EA", "bg2": "#EFEBE2", "card": "#FFFFFF", "card2": "#FBF9F5",
        "border": "#DAD6CE", "text": "#17171B", "muted": "#6B675F",
        "red": "#D81E2C", "red_hover": "#B91522", "red_soft": "#F7DDE0",
        "yellow": "#9A7400", "on_red": "#FFFFFF",
    },
}


def theme_name():
    try:
        name = Path.home().joinpath(".config/somaro/theme").read_text().strip()
        return name if name in PALETTES else "dark"
    except OSError:
        return "dark"


def palette():
    return PALETTES[theme_name()]


def qss(p=None):
    p = p or palette()
    return f"""
    QWidget {{ background-color: {p['bg']}; color: {p['text']}; font-family: "Montserrat", "Inter", "Vazirmatn"; font-size: 14px; }}
    QLabel {{ background: transparent; }}
    QLabel#h1 {{ font-size: 28px; font-weight: 800; letter-spacing: 1px; color: {p['text']}; }}
    QLabel#h2 {{ font-size: 12px; font-weight: 700; letter-spacing: 3px; color: {p['yellow']}; }}
    QLabel#muted {{ color: {p['muted']}; font-size: 13px; }}
    QLabel#tileTitle {{ font-size: 16px; font-weight: 800; color: {p['text']}; }}
    QLabel#tileDesc {{ font-size: 12px; color: {p['muted']}; }}
    QLabel#key {{ font-family: "JetBrains Mono"; font-weight: 700; color: {p['yellow']}; }}
    QFrame#card {{ background-color: {p['card']}; border: 1px solid {p['border']}; border-radius: 12px; }}
    QFrame#card[tile="true"]:hover {{ border: 1px solid {p['red']}; background-color: {p['card2']}; }}
    QFrame#header {{ background-color: {p['bg2']}; border: 1px solid {p['border']}; border-radius: 12px; }}
    QPushButton {{ background-color: {p['card']}; border: 1px solid {p['border']}; border-radius: 12px; padding: 10px 16px; color: {p['text']}; font-weight: 700; }}
    QPushButton:hover {{ border: 1px solid {p['red']}; background-color: {p['card2']}; }}
    QPushButton:focus {{ border: 2px solid {p['red']}; }}
    QPushButton#primary {{ background-color: {p['red']}; color: {p['on_red']}; border: 1px solid {p['yellow']}; }}
    QPushButton#primary:hover {{ background-color: {p['red_hover']}; }}
    QPushButton#ghost {{ background-color: transparent; }}
    QListWidget {{ background-color: {p['card']}; border: 1px solid {p['border']}; border-radius: 12px; padding: 6px; outline: 0; }}
    QListWidget::item {{ padding: 10px; border-radius: 8px; color: {p['text']}; }}
    QListWidget::item:selected {{ background-color: {p['red']}; color: {p['on_red']}; }}
    QListWidget::item:hover {{ background-color: {p['card2']}; }}
    QScrollBar:vertical {{ background: transparent; width: 8px; }}
    QScrollBar::handle:vertical {{ background: {p['red']}; border-radius: 4px; min-height: 24px; }}
    """


def app(desktop_name, argv=None):
    a = QApplication.instance() or QApplication(argv or [desktop_name])
    a.setApplicationName(desktop_name)
    a.setDesktopFileName(desktop_name)
    a.setStyleSheet(qss())
    return a


class Tile(QFrame):
    def __init__(self, title, desc, on_click):
        super().__init__()
        self._on_click = on_click
        self.setObjectName("card")
        self.setProperty("tile", "true")
        self.setCursor(Qt.CursorShape.PointingHandCursor)
        self.setMinimumHeight(94)
        self.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Expanding)
        lay = QVBoxLayout(self)
        lay.setContentsMargins(18, 14, 18, 14)
        lay.setSpacing(6)
        t = QLabel(title)
        t.setObjectName("tileTitle")
        d = QLabel(desc)
        d.setObjectName("tileDesc")
        d.setWordWrap(True)
        lay.addWidget(t)
        lay.addWidget(d)
        lay.addStretch(1)

    def mouseReleaseEvent(self, event):
        if event.button() == Qt.MouseButton.LeftButton:
            self._on_click()


def header(title, subtitle, art="mark-128.png"):
    box = QFrame()
    box.setObjectName("header")
    row = QHBoxLayout(box)
    row.setContentsMargins(16, 12, 16, 12)
    row.setSpacing(14)
    logo = QLabel()
    pm = QPixmap(f"{ART}/{art}")
    if not pm.isNull():
        logo.setPixmap(pm.scaled(56, 56, Qt.AspectRatioMode.KeepAspectRatio,
                                 Qt.TransformationMode.SmoothTransformation))
    col = QVBoxLayout()
    col.setSpacing(2)
    t = QLabel(title)
    t.setObjectName("h1")
    s = QLabel(subtitle)
    s.setObjectName("h2")
    col.addWidget(t)
    col.addWidget(s)
    row.addWidget(logo)
    row.addLayout(col)
    row.addStretch(1)
    return box
