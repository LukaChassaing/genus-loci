"""Planche contact numérotée pour le contrôle de cohérence.

Usage : python3 -I planche_contact.py SORTIE.jpg IMG1 [IMG2 ...] [--ref REF1 --ref REF2]
Les références (--ref) sont placées en première ligne, encadrées, pour comparer à l'œil.
"""
import sys
from PIL import Image, ImageDraw

def main(argv):
    out, rest = argv[1], argv[2:]
    refs, imgs, i = [], [], 0
    while i < len(rest):
        if rest[i] == "--ref":
            refs.append(rest[i + 1]); i += 2
        else:
            imgs.append(rest[i]); i += 1
    W, H, cols = 560, 315, 4
    rows_ref = (len(refs) + cols - 1) // cols
    rows = rows_ref + (len(imgs) + cols - 1) // cols
    sheet = Image.new("RGB", (W * cols, H * max(rows, 1)), "white")
    d = ImageDraw.Draw(sheet)
    def put(path, slot, label, frame):
        im = Image.open(path).convert("RGB"); im.thumbnail((W, H))
        x, y = (slot % cols) * W, (slot // cols) * H
        sheet.paste(im, (x, y))
        d.rectangle([x, y, x + 200, y + 22], fill="black"); d.text((x + 4, y + 4), label, fill="white")
        if frame: d.rectangle([x, y, x + W - 1, y + H - 1], outline="red", width=4)
    for k, p in enumerate(refs): put(p, k, "REF " + p.rsplit("/", 1)[-1], True)
    for k, p in enumerate(imgs): put(p, rows_ref * cols + k, f"{k} " + p.rsplit("/", 1)[-1], False)
    sheet.save(out, quality=88)

if __name__ == "__main__":
    main(sys.argv)
