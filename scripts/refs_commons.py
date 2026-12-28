#!/usr/bin/env python3
"""Photos de référence d'une espèce et d'un organe, prises sur Wikimedia Commons sous licence CC0 ou CC BY seulement.

    scripts/refs_commons.py <id> <organe> [--n 6]

Cherche les catégories « <Latin> (<organe>) » puis « <Latin> » (organes : fleur -> flowers, fruit -> fruit,
feuille -> leaves, ecorce -> bark, rameau -> buds, port -> habit), garde les fichiers JPEG sous CC0 ou CC BY (pas
CC BY-SA ni autre : demander d'abord), en télécharge au plus N en 1280 px dans
target/plantnet/refs/<id>/<organe>/ avec refs.tsv (fichier, titre Commons, auteur, licence, adresse) et un vues.tsv
au format de scripts/vues_plantnet.sh : `scripts/banc_plantnet.py --ici <dossier> <dossier>` fait juger ces photos
(étalonnage : une photo que Pl@ntNet ne reconnaît pas n'est pas une référence). Les photos ne sont pas versionnées.
"""
import json
import pathlib
import re
import sys
import urllib.parse
import urllib.request

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from plante import ROOT  # noqa: E402

API = "https://commons.wikimedia.org/w/api.php"
UA = "dendrologia-bench/1.0"
CAT = {"fleur": ["flowers"], "fruit": ["fruit", "fruits"], "feuille": ["leaves"], "ecorce": ["bark"],
       "rameau": ["buds"], "port": ["habit"], "graine": ["seeds"]}


def get(params: dict) -> dict:
    q = urllib.parse.urlencode({"format": "json", **params})
    req = urllib.request.Request(f"{API}?{q}", headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.loads(r.read())


def latin_of(sid: str) -> str:
    m = re.search(r'^\s*species:\s*"([^"]+)"', (ROOT / "data" / "species" / f"{sid}.ron").read_text(encoding="utf-8"), re.M)
    if not m:
        raise SystemExit(f"pas de champ species dans data/species/{sid}.ron")
    return m.group(1)


def files(category: str) -> list:
    d = get({"action": "query", "generator": "categorymembers", "gcmtitle": f"Category:{category}", "gcmtype": "file",
             "gcmlimit": 50, "prop": "imageinfo", "iiprop": "url|extmetadata|mime", "iiurlwidth": 1280})
    out = []
    for p in d.get("query", {}).get("pages", {}).values():
        ii = (p.get("imageinfo") or [{}])[0]
        meta = ii.get("extmetadata", {})
        lic = meta.get("LicenseShortName", {}).get("value", "")
        if ii.get("mime") != "image/jpeg" or not (lic == "CC0" or re.fullmatch(r"CC BY \d\.\d", lic)):
            continue
        author = re.sub(r"<[^>]+>", "", meta.get("Artist", {}).get("value", "")).strip().replace("\t", " ").replace("\n", " ")
        out.append({"titre": p["title"], "auteur": author, "licence": lic, "url": ii.get("thumburl") or ii.get("url"),
                    "page": ii.get("descriptionurl", "")})
    return sorted(out, key=lambda f: f["titre"])


def main(argv) -> int:
    args = [a for a in argv if not a.startswith("--")]
    n = int(argv[argv.index("--n") + 1]) if "--n" in argv else 6
    if "--n" in argv:
        args.remove(str(n))
    if len(args) != 2 or args[1] not in CAT:
        print(__doc__, file=sys.stderr)
        return 2
    sid, organ = args
    latin = latin_of(sid)
    picked = []
    for c in [f"{latin} ({e})" for e in CAT[organ]] + [latin]:
        picked = files(c)
        if picked:
            print(f"catégorie {c} : {len(picked)} photos CC0 ou CC BY")
            break
    if not picked:
        print("aucune photo CC0 ou CC BY trouvée")
        return 1
    out = ROOT / "target" / "plantnet" / "refs" / sid / organ
    out.mkdir(parents=True, exist_ok=True)
    refs = ["fichier\ttitre\tauteur\tlicence\tpage"]
    views = ["id\tlatin\tcategorie\torgane\tage\tjour\tfichier\trendu\tvue"]
    # Réparties sur la liste triée (pas les N premières : souvent une seule série d'un même auteur).
    step = max(1, len(picked) // n)
    for k, f in enumerate(picked[::step][:n]):
        name = f"ref_{k}.jpg"
        req = urllib.request.Request(f["url"], headers={"User-Agent": UA})
        with urllib.request.urlopen(req, timeout=120) as r:
            (out / name).write_bytes(r.read())
        refs.append("\t".join([name, f["titre"], f["auteur"], f["licence"], f["page"]]))
        views.append("\t".join([sid, latin, "", organ, "0", "0", name, "photo", str(k)]))
        print(f"  {name}  {f['licence']:9s} {f['auteur'][:30]:30s} {f['titre']}")
    (out / "refs.tsv").write_text("\n".join(refs) + "\n", encoding="utf-8")
    (out / "vues.tsv").write_text("\n".join(views) + "\n", encoding="utf-8")
    print(f"-> {out.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
