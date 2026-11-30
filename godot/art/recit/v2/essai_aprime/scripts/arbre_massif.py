# Recompose l'Arbre de v15_2050d_2 : couronne large et basse, tronc épais et court lisible au-dessus de l'anneau.
import sys
from PIL import Image, ImageFilter, ImageChops, ImageDraw
src, out = sys.argv[1], sys.argv[2]
CW = int(sys.argv[3]) if len(sys.argv) > 3 else 357   # largeur de couronne
CH = int(sys.argv[4]) if len(sys.argv) > 4 else 140   # hauteur de couronne
im = Image.open(src).convert("RGB"); W, H = im.size
RING_TOP, BASE, CX = 540, 562, 787
def treemask(box):
    m = Image.new("L", (W, H), 0); px = im.load(); mp = m.load()
    x0, y0, x1, y1 = box
    for y in range(y0, y1):
        for x in range(x0, x1):
            r, g, b = px[x, y]; lum = (r + g + b) / 3
            if lum < 135 and not (b > r + 8 and b > g):  # vert sombre, olive, brun ; pas le verre bleuté
                mp[x, y] = 255
    return m
crown_box = (615, 340, 935, 535); trunk_box = (755, 495, 820, RING_TOP)
mc = treemask(crown_box); mt = treemask(trunk_box)
m = ImageChops.lighter(mc, mt).filter(ImageFilter.MaxFilter(5))
# 1. effacer l'ancien Arbre : remplissage par le fond flouté (convolution normalisée)
inv = ImageChops.invert(m)
ImageDraw.Draw(inv).rectangle([0, 532, W, H], fill=0)
bg = Image.composite(im, Image.new("RGB", (W, H)), inv)
num = bg.filter(ImageFilter.GaussianBlur(18)); den = inv.filter(ImageFilter.GaussianBlur(18))
nump, denp = num.load(), den.load(); fill = Image.new("RGB", (W, H)); fp = fill.load()
for y in range(330, 545):
    for x in range(600, 950):
        d = max(denp[x, y], 1) / 255
        r, g, b = nump[x, y]; fp[x, y] = (min(255, int(r / d)), min(255, int(g / d)), min(255, int(b / d)))
clean = Image.composite(fill, im, m)
band = im.crop((470, 490, 610, RING_TOP))
for x in range(610, 960, 140):
    seg = band.crop((0, 0, min(140, 960 - x), RING_TOP - 490))
    clean.paste(seg, (x, 490), m.crop((x, 490, x + seg.width, RING_TOP)))
# 2. couronne : découpe RGBA, élargie et tassée
crown = im.crop(crown_box); crown.putalpha(mc.crop(crown_box))
bb = crown.getbbox(); crown = crown.crop(bb).resize((CW, CH), Image.LANCZOS)
# 3. tronc : morceau de tronc d'origine, épaissi
import random; random.seed(7)
crown_bottom = RING_TOP - 42
dd = ImageDraw.Draw(clean)
top, bot = crown_bottom - 25, BASE
for y in range(top, bot):
    t = (y - top) / (bot - top); hw = 24 + 10 * t * t
    for x in range(int(CX - hw), int(CX + hw)):
        u = (x - (CX - hw)) / (2 * hw)
        shade = 0.55 + 0.6 * (1 - abs(u - 0.4))
        n = random.randint(-12, 12) if (x % 5) else -25
        dd.point((x, y), fill=(max(0, int(120 * shade) + n), max(0, int(66 * shade) + n // 2), max(0, int(30 * shade))))
clean.paste(crown, (CX - CW // 2, crown_bottom - CH + 10), crown)
# 4. l'anneau repasse devant le pied du tronc
patch = im.crop((690, RING_TOP, 752, BASE))
for x in (745, 790, 835): clean.paste(patch.crop((0, 0, min(62, 860 - x), BASE - RING_TOP)), (x, RING_TOP))
clean.save(out)
print("sommet couronne y=", crown_bottom - CH + 10, " hauteur Arbre / dôme =", round((BASE - (crown_bottom - CH + 10)) / (BASE - 225), 2), " couronne / dôme =", round(CW / 690, 2))
