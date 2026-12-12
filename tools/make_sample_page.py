"""Генерирует tools/screenshots/sample-page.png — образец документа для скриншотов App Store."""
import random
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H = 1700, 2200
img = Image.new("RGB", (W, H), (246, 243, 236))
d = ImageDraw.Draw(img)
serif = "/usr/share/fonts/truetype/liberation/LiberationSerif-Regular.ttf"
bold = "/usr/share/fonts/truetype/liberation/LiberationSerif-Bold.ttf"
mono = "/usr/share/fonts/truetype/liberation/LiberationMono-Regular.ttf"
title = ImageFont.truetype(bold, 64)
sub = ImageFont.truetype(serif, 34)
body = ImageFont.truetype(mono, 34)

y = 170
d.text((W // 2, y), "THE LIGHTHOUSE KEEPER", font=title, fill=(30, 30, 30), anchor="mm")
y += 80
d.text((W // 2, y), "Chapter One", font=sub, fill=(60, 60, 60), anchor="mm")
y += 120
paras = [
    "The storm came in from the west late in the afternoon, and by evening the old lighthouse "
    "was the only light left on the whole coast. Martin climbed the spiral stairs slowly, "
    "counting the steps as his father had taught him, and stopped at the narrow window to "
    "watch the waves break against the rocks below.",
    "He had kept the lamp burning for thirty-one years. In all that time he had never once "
    "let it go dark, not during the great flood, not during the winter when the supply boat "
    "failed to come, and not on the night his daughter was born in the village across the bay.",
    "Tonight there was a ship out there. He could see its lights rising and falling between "
    "the swells, too close to the reef, much too close. Martin wound the clockwork, trimmed "
    "the wick and turned the great lens a little faster, as if the light itself could pull "
    "the vessel back into deep water.",
    "Somewhere below, the radio crackled. A voice, thin and distant, was asking for anyone "
    "who could hear it.",
]
import textwrap
for p in paras:
    for i, line in enumerate(textwrap.wrap(p, 62)):
        x = 150 + (60 if i == 0 else 0) + random.randint(-2, 2)
        d.text((x, y + random.randint(-1, 1)), line, font=body, fill=(35, 35, 40))
        y += 52
    y += 40
d.text((W // 2, H - 150), "— 1 —", font=sub, fill=(80, 80, 80), anchor="mm")
img = img.rotate(-0.6, resample=Image.BICUBIC, fillcolor=(246, 243, 236)).filter(ImageFilter.GaussianBlur(0.6))
img.save("tools/screenshots/sample-page.png", optimize=True)
