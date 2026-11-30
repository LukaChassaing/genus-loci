import math, sys
from PIL import Image, ImageDraw, ImageChops, ImageFilter
src, out, alpha = sys.argv[1], sys.argv[2], int(sys.argv[3])
im = Image.open(src).convert("RGB"); W, H = im.size
# 1. l'anneau passe devant le pied du tronc : on recopie un pan d'anneau voisin
patch = im.crop((690, 538, 752, 560))
for x in (752, 790): im.paste(patch.crop((0, 0, min(62, 830 - x), 22)), (x, 538))
# 2. résille ténue sur le ciel, hors du petit dôme
lat = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(lat)
s = 105; h = math.sqrt(3) * s
for i in range(-2, int(W / (1.5 * s)) + 3):
    for j in range(-2, int(H / h) + 3):
        x = i * 1.5 * s; y = j * h + (h / 2 if i % 2 else 0)
        d.line([(x + s * math.cos(math.radians(60 * k)), y + s * math.sin(math.radians(60 * k))) for k in range(7)], fill=(250, 250, 245, alpha), width=2)
m = Image.new("L", (W, H), 0); dm = ImageDraw.Draw(m)
dm.rectangle([0, 0, W, 490], fill=255)
for y in range(490, 530): dm.line([(0, y), (W, y)], fill=int(255 * (530 - y) / 40))
dm.ellipse([430, 215, 1135, 905], fill=0)
lat.putalpha(ImageChops.multiply(lat.split()[3], m))
im.paste(lat, (0, 0), lat)
# 3. la Flèche, nette, bien à droite du verre (0,88 W), sort par le haut, pied derrière la lisière
d = ImageDraw.Draw(im)
fx, base = 1281, 508
d.polygon([(fx - 9, base), (fx + 9, base), (fx + 4, 0), (fx - 4, 0)], fill=(246, 242, 232))
d.polygon([(fx + 2, base), (fx + 9, base), (fx + 4, 0), (fx + 2, 0)], fill=(170, 165, 158))
im.save(out)
