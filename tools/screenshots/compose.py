"""Кладёт снимок окна на фон 2880x1800 (размер, который принимает App Store для Mac)."""
import sys
from PIL import Image

src, dst = sys.argv[1], sys.argv[2]
W, H = 2880, 1800
bg = Image.new("RGB", (W, H))
top, bottom = (122, 20, 28), (38, 10, 14)
for y in range(H):
    t = y / (H - 1)
    c = tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
    bg.paste(c, (0, y, W, y + 1))
win = Image.open(src).convert("RGBA")
scale = min((W - 240) / win.width, (H - 200) / win.height)
win = win.resize((round(win.width * scale), round(win.height * scale)), Image.LANCZOS)
bg.paste(win, ((W - win.width) // 2, (H - win.height) // 2), win)
bg.save(dst)
