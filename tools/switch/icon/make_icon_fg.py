# familyguy-nx: draws the NRO's original icon (no game art, no logo, no character): a swirling portal between
# universes, a few stars and "FG NX".
# python tools/switch/icon/make_icon_fg.py  ->  tools/switch/icon/familyguy_icon.jpg (256x256)
import math, os, random
from PIL import Image, ImageDraw, ImageFont
W = 256
img = Image.new('RGB', (W, W))
d = ImageDraw.Draw(img)
for y in range(W):  # background: night violet to deep teal
    t = y / W
    d.line([(0, y), (W, y)], fill=(int(30 - 18 * t), int(14 + 30 * t), int(60 + 10 * t)))
random.seed(7)
for _ in range(60):  # stars
    x, y = random.randrange(W), random.randrange(W)
    b = random.randint(150, 255)
    d.point((x, y), fill=(b, b, b))
cx, cy = 128, 150
d.ellipse([cx - 100, cy - 80, cx + 100, cy + 80], fill=(18, 60, 40))  # the portal's rim
for arm in range(5):  # the portal: five spiral arms, green at the rim to white at the centre
    for i in range(400):
        t = i / 400
        a = arm * 2 * math.pi / 5 + t * 7.5
        r = 96 * (1 - t)
        x, y = cx + math.cos(a) * r, cy + math.sin(a) * r * 0.8
        w = 2 + 9 * (1 - t)
        col = (int(90 + 165 * t), int(220 + 35 * t), int(80 + 175 * t))
        d.ellipse([x - w, y - w * 0.8, x + w, y + w * 0.8], fill=col)
d.ellipse([cx - 10, cy - 8, cx + 10, cy + 8], fill=(255, 255, 255))
try:
    f = ImageFont.truetype('arialbd.ttf', 58)
    f2 = ImageFont.truetype('arialbd.ttf', 28)
except OSError:
    f = f2 = ImageFont.load_default()
for dx, dy, c in ((3, 3, (0, 0, 0)), (0, 0, (255, 236, 90))):
    d.text((18 + dx, 12 + dy), 'FG', font=f, fill=c)
d.text((24, 74), 'NX', font=f2, fill=(235, 235, 245))
img.save(os.path.join(os.path.dirname(__file__), 'familyguy_icon.jpg'), quality=92)
