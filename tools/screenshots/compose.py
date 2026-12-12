"""Кладёт снимок окна на фон 2880x1800 — размер, который App Store принимает для Mac."""
import sys
from PIL import Image

src = sys.argv[1]
W, H = 2880, 1800
bg = Image.new("RGB", (W, H))
top, bottom = (150, 26, 34), (52, 12, 18)
for y in range(H):
    t = y / (H - 1)
    bg.paste(tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3)), (0, y, W, y + 1))
win = Image.open(src).convert("RGBA")
scale = min(1.0, (W - 240) / win.width, (H - 200) / win.height)
if scale < 1:
    win = win.resize((round(win.width * scale), round(win.height * scale)), Image.LANCZOS)
bg.paste(win, ((W - win.width) // 2, (H - win.height) // 2), win)
bg.save(src)
