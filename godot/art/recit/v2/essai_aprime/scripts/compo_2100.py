import math, sys, json, base64
from PIL import Image, ImageDraw, ImageFilter
src, out = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGB"); W, H = im.size
# résille ténue sur le ciel, hors du petit dôme
lat = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(lat)
s = 105; h = math.sqrt(3) * s
for i in range(-2, int(W / (1.5 * s)) + 3):
    for j in range(-2, int(H / h) + 3):
        x = i * 1.5 * s; y = j * h + (h / 2 if i % 2 else 0)
        d.line([(x + s * math.cos(math.radians(60 * k)), y + s * math.sin(math.radians(60 * k))) for k in range(7)], fill=(250, 250, 245, 34), width=2)
m = Image.new("L", (W, H), 0); dm = ImageDraw.Draw(m)
dm.rectangle([0, 0, W, 500], fill=255)
for y in range(500, 540): dm.line([(0, y), (W, y)], fill=int(255 * (540 - y) / 40))
dm.ellipse([430, 218, 1140, 218 + 2 * (561 - 218)], fill=0)
a = lat.split()[3].point(lambda v: v)
from PIL import ImageChops
a = ImageChops.multiply(a, m)
lat.putalpha(a)
im.paste(lat, (0, 0), lat)
# la Flèche : fine, blanche, derrière à droite, sort par le haut
d = ImageDraw.Draw(im)
fx, base = 1290, 548
d.polygon([(fx - 8, base), (fx + 8, base), (fx + 4, 0), (fx - 4, 0)], fill=(238, 235, 226))
d.polygon([(fx + 1, base), (fx + 8, base), (fx + 4, 0), (fx + 1, 0)], fill=(196, 196, 192))
im = im.filter(ImageFilter.SMOOTH)
im.save(out)
