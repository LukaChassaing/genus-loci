#!/usr/bin/env python3
"""Rendus du banc Pl@ntNet comparés à des photos de référence, sans requête : mesures d'image et planche côte à côte.

    scripts/banc_reference.py <dossier des vues> <id> <organe> [<dossier des références>]

Références : défaut target/plantnet/refs/<id>/<organe>/ (scripts/refs_commons.py), de préférence étalonnées (jugées par
`scripts/banc_plantnet.py --ici` : seules celles que Pl@ntNet reconnaît au genre servent de référence quand leur
plantnet.tsv existe). Vues : les <id>_<organe>_<vue>.jpg de scripts/vues_plantnet.sh.

Mesures (image réduite à 256 px, PIL seul) :
  - feuillage : part des pixels verts (teinte 60-170°, saturation > 0,2), leur clarté, saturation et teinte ;
  - organe : part des pixels de l'organe (fleur : clairs et peu saturés, ou roses ; fruit : rouges, orangés ou jaunes
    saturés), leur clarté ;
  - image : clarté moyenne, contraste (écart type de la clarté), saturation moyenne, densité de contours.
Pour chaque vue, l'écart à la moyenne des références en écarts types (z) ; |z| > 2 est signalé : c'est ce qui
distingue le rendu des photos, à corriger avant de dépenser des requêtes. La planche
<dossier des vues>/reference_<id>_<organe>.jpg montre les références (rang du haut) et les vues (rang du bas).
"""
import colorsys
import math
import pathlib
import sys

from PIL import Image, ImageFilter, ImageStat

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from plante import ROOT  # noqa: E402

MEASURES = [
    ("feuillage_part", "part de feuillage vert"),
    ("feuillage_clarte", "clarté du feuillage"),
    ("feuillage_satur", "saturation du feuillage"),
    ("feuillage_teinte", "teinte du feuillage (°)"),
    ("organe_part", "part de l'organe"),
    ("organe_clarte", "clarté de l'organe"),
    ("clarte", "clarté moyenne"),
    ("contraste", "contraste"),
    ("saturation", "saturation moyenne"),
    ("contours", "densité de contours"),
]


def organ_pixel(organ: str, h: float, l: float, s: float) -> bool:
    deg = h * 360.0
    if organ == "fleur":
        return (l > 0.62 and s < 0.35) or ((deg > 290 or deg < 20) and s > 0.15 and l > 0.35)
    if organ == "fruit":
        return (deg < 60 or deg > 330) and s > 0.35 and 0.15 < l < 0.85
    return False


def measure(path: pathlib.Path, organ: str) -> dict:
    im = Image.open(path).convert("RGB")
    im.thumbnail((256, 256))
    px = list(im.get_flattened_data() if hasattr(im, "get_flattened_data") else im.getdata())
    n = len(px)
    fol, org = [], []
    ls, ss = [], []
    for r, g, b in px:
        h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
        ls.append(l)
        ss.append(s)
        if 60 / 360 < h < 170 / 360 and s > 0.2 and l > 0.06:
            fol.append((h, l, s))
        elif organ_pixel(organ, h, l, s):
            org.append(l)
    mean = lambda v: sum(v) / len(v) if v else 0.0
    lm = mean(ls)
    edges = ImageStat.Stat(im.convert("L").filter(ImageFilter.FIND_EDGES)).mean[0] / 255
    return {
        "feuillage_part": len(fol) / n,
        "feuillage_clarte": mean([f[1] for f in fol]),
        "feuillage_satur": mean([f[2] for f in fol]),
        "feuillage_teinte": mean([f[0] for f in fol]) * 360,
        "organe_part": len(org) / n,
        "organe_clarte": mean(org),
        "clarte": lm,
        "contraste": math.sqrt(mean([(x - lm) ** 2 for x in ls])),
        "saturation": mean(ss),
        "contours": edges,
    }


def recognised(folder: pathlib.Path) -> set:
    """Fichiers jugés au genre au moins (plantnet.tsv de banc_plantnet --ici) ; None si le dossier n'est pas jugé."""
    tsv = folder / "plantnet.tsv"
    views = folder / "vues.tsv"
    if not tsv.exists() or not views.exists():
        return None
    head, *rows = [l.split("\t") for l in tsv.read_text(encoding="utf-8").splitlines()]
    ok = {r[head.index("vue")] for r in rows if r[head.index("verdict")] != "échec" or r[head.index("rang_genre")]}
    vh, *vr = [l.split("\t") for l in views.read_text(encoding="utf-8").splitlines()]
    return {r[vh.index("fichier")] for r in vr if r[vh.index("vue")] in ok}


def sheet(refs: list, views: list, out: pathlib.Path) -> None:
    t = 256
    cols = max(len(refs), len(views), 1)
    s = Image.new("RGB", (cols * t, 2 * t), (40, 40, 40))
    for row, paths in enumerate([refs, views]):
        for k, p in enumerate(paths):
            im = Image.open(p).convert("RGB")
            w, h = im.size
            m = min(w, h)
            im = im.crop(((w - m) // 2, (h - m) // 2, (w - m) // 2 + m, (h - m) // 2 + m)).resize((t, t))
            s.paste(im, (k * t, row * t))
    s.save(out, quality=88)


def main(argv) -> int:
    if len(argv) < 3:
        print(__doc__, file=sys.stderr)
        return 2
    vdir = pathlib.Path(argv[0])
    sid, organ = argv[1], argv[2]
    rdir = pathlib.Path(argv[3]) if len(argv) > 3 else ROOT / "target" / "plantnet" / "refs" / sid / organ
    refs = sorted(rdir.glob("ref_*.jpg"))
    ok = recognised(rdir)
    if ok is not None:
        dropped = [p.name for p in refs if p.name not in ok]
        refs = [p for p in refs if p.name in ok]
        if dropped:
            print(f"références écartées (non reconnues au genre) : {', '.join(dropped)}")
    views = sorted(vdir.glob(f"{sid}_{organ}_*.jpg"))
    if not refs or not views:
        print(f"références : {len(refs)}, vues : {len(views)} : rien à comparer", file=sys.stderr)
        return 1
    rm = [measure(p, organ) for p in refs]
    vm = [(p.name, measure(p, organ)) for p in views]
    print(f"{len(refs)} références ({rdir.relative_to(ROOT) if rdir.is_relative_to(ROOT) else rdir}), {len(views)} vues\n")
    print(f"{'mesure':28s} {'références':>16s}  " + "  ".join(f"{n[-10:]:>14s}" for n, _ in vm))
    flags = []
    for key, label in MEASURES:
        vals = [m[key] for m in rm]
        mu = sum(vals) / len(vals)
        sd = max(math.sqrt(sum((v - mu) ** 2 for v in vals) / len(vals)), 0.02 * max(abs(mu), 1e-3), 1e-4)
        cells = []
        for name, m in vm:
            z = (m[key] - mu) / sd
            cells.append(f"{m[key]:7.3f} ({z:+5.1f})" + ("!" if abs(z) > 2 else " "))
            if abs(z) > 2:
                flags.append((abs(z), name, label, m[key], mu))
        print(f"{label:28s} {mu:8.3f} ± {sd:5.3f}  " + " ".join(cells))
    if flags:
        print("\nÉcarts marqués (|z| > 2), du plus grand :")
        for z, name, label, v, mu in sorted(flags, reverse=True):
            print(f"  {name} : {label} {v:.3f} contre {mu:.3f} (z {z:.1f})")
    out = vdir / f"reference_{sid}_{organ}.jpg"
    sheet(refs, [p for p in views], out)
    print(f"\nplanche : {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
