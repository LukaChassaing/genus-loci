#!/usr/bin/env python3
"""Écorces scannées (Poly Haven, CC0, ou photos CC0 de Wikimedia Commons) : téléchargement et manifeste.

    scripts/ecorces.py                 # télécharge les scans cités par les fiches (data/species/*.ron, bark.scan)
    scripts/ecorces.py pine_bark ...   # ces scans-là
    scripts/ecorces.py --res 1k ...    # résolution (défaut 2k)

Chaque scan va dans godot/art/ecorces/<scan>/ : albedo.jpg, normal.jpg (convention OpenGL, celle de Godot) et
rough.jpg. Les images ne sont pas versionnées (godot/art/ecorces/.gitignore) ; godot/data/ecorces.tsv l'est : taille
réelle du scan (m), auteur, licence, page source. Le jeu les charge à l'exécution sans import Godot
(ProcTextures.load_scan) ; un scan absent laisse l'écorce dessinée par le code.

Licence : CC0 (https://polyhaven.com/license), aucune attribution requise ; on garde quand même l'auteur.

Photos (PHOTOS) : une seule photo d'écorce prise de face devient un scan. Recadrage, éclairage aplani (photo divisée
par son propre flou large), bords raccordés (fondu sur RACCORD de la largeur), hauteur = luminance (les fissures
sombres sont creuses), normale tirée de la pente de cette hauteur, rugosité d'autant plus forte que le point est
creux. Pillow seul, pas de numpy. La photo source est versionnée (godot/art/ecorces/<scan>/photo.jpg) ; elle n'est
téléchargée que si elle manque.
"""
import json
import pathlib
import re
import sys
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "godot" / "art" / "ecorces"
MANIFEST = ROOT / "godot" / "data" / "ecorces.tsv"
API = "https://api.polyhaven.com"
UA = "dendrologia-ecorces/1.0"
MAPS = [("Diffuse", "albedo.jpg"), ("nor_gl", "normal.jpg"), ("Rough", "rough.jpg")]
COLUMNS = ["scan", "largeur_m", "hauteur_m", "auteur", "licence", "source"]
# Scans tirés d'une photo : url du fichier, page source, auteur, recadrage (fractions x0, y0, x1, y1), largeur réelle
# du recadrage (m), taille de sortie (px).
PHOTOS = {
    # Marronnier d'Inde, Ebertpark (Hockenheim), 9 février 2014. Lierre en haut à gauche retiré par le recadrage.
    # Largeur 0,45 m estimée d'après la taille des plaques [à sourcer] ; à 0,35 m, Pl@ntNet donnait les rangs —, 8, 7, —
    # au lieu de —, 15, 1, 11 (4 vues d'écorce, 2026-12-26).
    "aesculus_bark": {
        "url": "https://upload.wikimedia.org/wikipedia/commons/5/54/20140209Aesculus_hippocastanum4.jpg",
        "source": "https://commons.wikimedia.org/wiki/File:20140209Aesculus_hippocastanum4.jpg",
        "auteur": "AnRo0002", "crop": (0.18, 0.10, 0.98, 1.0), "largeur_m": 0.45, "px": (2048, 3072),
    },
}
# Fraction de la largeur (et de la hauteur) fondue d'un bord sur l'autre pour que le scan se raccorde.
RACCORD = 0.12
# Luminance moyenne visée de l'albédo (0-255). Les scans Poly Haven d'écorce brune sont à 75-90 ; sur le marronnier,
# 70 a donné sur Pl@ntNet les rangs —, 15, 1, 11 contre —, —, 2, 12 à 88 (4 vues d'écorce, 2026-12-26).
ALBEDO_MEAN = 70.0
# Relief de la normale : pente de hauteur (0-1 par pixel, mesurée sur ±2 px) multipliée par ce facteur ; 32 donne
# l'écart des composantes x, y du scan bark_platanus (écart type 32-37 sur 255).
NORMAL_FORCE = 32.0


def get_json(url: str):
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": UA}), timeout=60) as r:
        return json.loads(r.read())


def cited_scans() -> list:
    found = set()
    for p in sorted((ROOT / "data" / "species").glob("*.ron")):
        found.update(re.findall(r'\bscan:\s*Some\("([a-z0-9_]+)"\)', p.read_text(encoding="utf-8")))
    return sorted(found)


def load_manifest() -> dict:
    rows = {}
    if MANIFEST.exists():
        lines = MANIFEST.read_text(encoding="utf-8").splitlines()
        head = lines[0].split("\t")
        for line in lines[1:]:
            r = dict(zip(head, line.split("\t")))
            rows[r["scan"]] = r
    return rows


def seamless(im, frac: float):
    """Fond les bords : l'image perd `frac` de sa largeur et de sa hauteur, la bande ôtée à droite (en bas) est
    fondue sur la gauche (le haut), si bien que le bord droit continue le bord gauche."""
    from PIL import Image
    for axis in (0, 1):
        w, h = im.size
        n = int((w if axis == 0 else h) * frac)
        if axis == 0:
            core, tail = im.crop((0, 0, w - n, h)), im.crop((w - n, 0, w, h))
            ramp = Image.linear_gradient("L").rotate(90).resize((n, h))  # 255 à gauche -> 0 à droite
            head = core.crop((0, 0, n, h))
            core.paste(Image.composite(tail, head, ramp), (0, 0))
        else:
            core, tail = im.crop((0, 0, w, h - n)), im.crop((0, h - n, w, h))
            ramp = Image.linear_gradient("L").rotate(180).resize((w, n))  # 255 en haut -> 0 en bas
            head = core.crop((0, 0, w, n))
            core.paste(Image.composite(tail, head, ramp), (0, 0))
        im = core
    return im


def build_photo(scan: str, p: dict) -> dict:
    from PIL import Image, ImageFilter, ImageMath, ImageStat
    d = OUT / scan
    d.mkdir(parents=True, exist_ok=True)
    src = d / "photo.jpg"
    if not src.exists():
        urllib.request.urlretrieve(p["url"], src)
    im = Image.open(src).convert("RGB")
    w, h = im.size
    x0, y0, x1, y1 = p["crop"]
    im = im.crop((int(x0 * w), int(y0 * h), int(x1 * w), int(y1 * h)))
    out_w, out_h = p["px"]
    keep = 1.0 - RACCORD
    im = im.resize((round(out_w / keep), round(out_h / keep)), Image.LANCZOS)
    # Éclairage aplani : chaque canal divisé par son flou large (un quart de la largeur), ramené à ALBEDO_MEAN.
    blur = im.filter(ImageFilter.GaussianBlur(im.size[0] / 4))
    lum = ImageStat.Stat(im.convert("L")).mean[0]
    k = ALBEDO_MEAN / lum
    bands = []
    for c, b in zip(im.split(), blur.split()):
        mean = ImageStat.Stat(c).mean[0]
        f = ImageMath.lambda_eval(lambda a: a["min"](a["c"] * (a["m"] * a["k"]) / (a["b"] + 1.0), 255.0),
                                  c=c.convert("F"), b=b.convert("F"), m=mean, k=k)
        bands.append(f.convert("L"))
    albedo = seamless(Image.merge("RGB", bands), RACCORD).resize((out_w, out_h), Image.LANCZOS)
    albedo.save(d / "albedo.jpg", quality=92)
    # Hauteur : luminance, légèrement adoucie ; 0-1.
    hgt = albedo.convert("L").filter(ImageFilter.GaussianBlur(2.5)).convert("F")
    hgt = ImageMath.lambda_eval(lambda a: a["h"] / 255.0, h=hgt)
    from PIL import ImageChops

    def shift(img, dx, dy):
        return ImageChops.offset(img, dx, dy)  # enroulé : la pente se raccorde aussi ; le pixel x reçoit x - dx
    # dh/dx et dh/dy (y vers le bas de l'image), différences centrées sur ±2 px.
    gx = ImageMath.lambda_eval(lambda a: (a["r"] - a["l"]) * 0.25, r=shift(hgt, -2, 0), l=shift(hgt, 2, 0))
    gy = ImageMath.lambda_eval(lambda a: (a["d"] - a["u"]) * 0.25, d=shift(hgt, 0, -2), u=shift(hgt, 0, 2))
    # Normale OpenGL (vert vers le haut de l'image) : (-dh/dx, +dh/dy_image, 1) normalisée.
    nx = ImageMath.lambda_eval(lambda a: -a["g"] * NORMAL_FORCE, g=gx)
    ny = ImageMath.lambda_eval(lambda a: a["g"] * NORMAL_FORCE, g=gy)
    inv = ImageMath.lambda_eval(lambda a: 1.0 / (a["x"] * a["x"] + a["y"] * a["y"] + 1.0) ** 0.5, x=nx, y=ny)
    enc = [ImageMath.lambda_eval(lambda a: (a["n"] * a["i"] * 0.5 + 0.5) * 255.0, n=n, i=inv).convert("L")
           for n in (nx, ny)]
    nz = ImageMath.lambda_eval(lambda a: (a["i"] * 0.5 + 0.5) * 255.0, i=inv).convert("L")
    Image.merge("RGB", enc + [nz]).save(d / "normal.jpg", quality=92)
    # Rugosité : 0,80 sur les plaques, jusqu'à 0,98 au fond des fissures (scans Poly Haven d'écorce : 0,87-0,95).
    rough = ImageMath.lambda_eval(lambda a: (0.98 - 0.18 * a["h"]) * 255.0, h=hgt).convert("L")
    rough.save(d / "rough.jpg", quality=92)
    return {"scan": scan, "largeur_m": f"{p['largeur_m']:.2f}",
            "hauteur_m": f"{p['largeur_m'] * out_h / out_w:.2f}", "auteur": p["auteur"], "licence": "CC0",
            "source": p["source"]}


def main(argv) -> int:
    res = "2k"
    if "--res" in argv:
        res = argv[argv.index("--res") + 1]
        argv = [a for a in argv if a not in ("--res", res)]
    scans = argv or cited_scans()
    rows = load_manifest()
    for scan in scans:
        if scan in PHOTOS:
            rows[scan] = build_photo(scan, PHOTOS[scan])
            print(f"{scan:24s} {rows[scan]['largeur_m']} x {rows[scan]['hauteur_m']} m  (photo)")
            continue
        info = get_json(f"{API}/info/{scan}")
        files = get_json(f"{API}/files/{scan}")
        w_mm, h_mm = info.get("dimensions", [2000, 2000])
        d = OUT / scan
        d.mkdir(parents=True, exist_ok=True)
        size = 0
        for key, name in MAPS:
            f = files[key][res]["jpg"]
            target = d / name
            if not target.exists() or target.stat().st_size != f["size"]:
                urllib.request.urlretrieve(f["url"], target)
            size += f["size"]
        rows[scan] = {"scan": scan, "largeur_m": f"{w_mm / 1000:.2f}", "hauteur_m": f"{h_mm / 1000:.2f}",
                      "auteur": ", ".join(info.get("authors", {}).keys()), "licence": "CC0",
                      "source": f"https://polyhaven.com/a/{scan}"}
        print(f"{scan:24s} {w_mm / 1000:.2f} x {h_mm / 1000:.2f} m  {size / 1e6:.1f} Mo")
    out = ["\t".join(COLUMNS)] + ["\t".join(rows[k][c] for c in COLUMNS) for k in sorted(rows)]
    MANIFEST.write_text("\n".join(out) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
