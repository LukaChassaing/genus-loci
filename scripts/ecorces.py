#!/usr/bin/env python3
"""Écorces scannées (Poly Haven, CC0) : téléchargement et manifeste.

    scripts/ecorces.py                 # télécharge les scans cités par les fiches (data/species/*.ron, bark.scan)
    scripts/ecorces.py pine_bark ...   # ces scans-là
    scripts/ecorces.py --res 1k ...    # résolution (défaut 2k)

Chaque scan va dans godot/art/ecorces/<scan>/ : albedo.jpg, normal.jpg (convention OpenGL, celle de Godot) et
rough.jpg. Les images ne sont pas versionnées (godot/art/ecorces/.gitignore) ; godot/data/ecorces.tsv l'est : taille
réelle du scan (m), auteur, licence, page source. Le jeu les charge à l'exécution sans import Godot
(ProcTextures.load_scan) ; un scan absent laisse l'écorce dessinée par le code.

Licence : CC0 (https://polyhaven.com/license), aucune attribution requise ; on garde quand même l'auteur.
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


def main(argv) -> int:
    res = "2k"
    if "--res" in argv:
        res = argv[argv.index("--res") + 1]
        argv = [a for a in argv if a not in ("--res", res)]
    scans = argv or cited_scans()
    rows = load_manifest()
    for scan in scans:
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
