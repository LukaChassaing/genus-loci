#!/usr/bin/env python3
"""Vérifie avec Pl@ntNet que les photos citées dans les fiches candidates montrent bien la plante de la fiche.

    scripts/verifier_photos.py                      # toutes les fiches, photos pas encore vérifiées
    scripts/verifier_photos.py alnus_cordata        # une ou plusieurs fiches
    scripts/verifier_photos.py --essai              # liste ce qui serait envoyé, sans clé ni requête
    scripts/verifier_photos.py --refaire ...        # renvoie aussi les photos déjà vérifiées
    scripts/verifier_photos.py --max 50 ...         # au plus 50 requêtes Pl@ntNet

Clé d'API (compte gratuit sur https://my.plantnet.org) : variable PLANTNET_API_KEY, ou fichier
~/.config/dendrologia/plantnet.key. La clé ne va jamais dans le dépôt.

Pour chaque lien `commons.wikimedia.org/wiki/File:…` de `docs/species/candidats/<id>.md` :
1. l'API de Wikimedia Commons donne une version de 1280 px de large, gardée en mémoire (rien n'est écrit sur le disque) ;
2. elle part à Pl@ntNet (projet « all », organe deviné), qui renvoie des espèces classées par score ;
3. le rang de l'espèce de la fiche dans cette liste donne le verdict, comparé par clé « genre espèce » (scripts/plante.py) :
   - ok : l'espèce de la fiche arrive en tête ;
   - à regarder : elle est dans la liste sans être première, ou seul le genre de la première correspond
     (cas courant des hybrides, que Pl@ntNet rattache souvent à un parent, et des photos de port d'hiver) ;
   - autre plante : ni l'espèce ni le genre, et Pl@ntNet est assez sûr de lui (première réponse à 0,3 ou plus) ;
   - incertain : ni l'espèce ni le genre, mais la première réponse est sous 0,3 (souvent un arbre entier vu de loin) ;
   - pas de plante : Pl@ntNet ne reconnaît aucune plante sur la photo.
Les liens vers une catégorie Commons ne sont pas vérifiés (pas une photo précise).

Les verdicts vont dans `docs/species/photos_verifiees.tsv` (une ligne par photo et par espèce attendue), qui sert aussi
de mémoire : une photo déjà vérifiée n'est pas renvoyée, pour ménager le quota gratuit (500 requêtes par jour).
Pl@ntNet ne garantit pas ses résultats : « à regarder » et « autre plante » se tranchent à l'œil.
"""

import datetime
import json
import os
import pathlib
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from plante import CANDIDATS, ROOT, front_matter, latin_key  # noqa: E402

RESULTS = ROOT / "docs" / "species" / "photos_verifiees.tsv"
KEY_FILE = pathlib.Path.home() / ".config" / "dendrologia" / "plantnet.key"
API = "https://my-api.plantnet.org/v2/identify/all"
COMMONS_API = "https://commons.wikimedia.org/w/api.php"
UA = "dendrologia-photo-check/1.0 (verification de photos de plantes)"
UNSURE = 0.3  # sous ce score, la première réponse de Pl@ntNet ne permet pas de dire « autre plante »
COLUMNS = ["fichier", "espece_attendue", "fiche", "verdict", "rang", "premiere_espece", "score_premiere", "score_attendue", "date"]
FILE_LINK = re.compile(r"https?://commons\.wikimedia\.org/wiki/(File:[^\s\]>\"]+)")
CATEGORY_LINK = re.compile(r"https?://commons\.wikimedia\.org/wiki/Category:")


def api_key() -> str:
    k = os.environ.get("PLANTNET_API_KEY", "").strip()
    if not k and KEY_FILE.exists():
        k = KEY_FILE.read_text(encoding="utf-8").strip()
    return k


def fiche_photos(path: pathlib.Path):
    """(espèce attendue, [titres « File:… » sans doublon], nombre de liens de catégorie)."""
    text = path.read_text(encoding="utf-8")
    espece = front_matter(text).get("espece", path.stem.replace("_", " "))
    titles = []
    for m in FILE_LINK.finditer(text):
        t = m.group(1)
        while t[-1] in ".,;:" or (t.endswith(")") and t.count("(") < t.count(")")):
            t = t[:-1]  # fin du lien Markdown ou ponctuation, pas le nom du fichier
        t = urllib.parse.unquote(t).replace("_", " ")
        if t not in titles:
            titles.append(t)
    return espece, titles, len(CATEGORY_LINK.findall(text))


def load_results() -> dict:
    out = {}
    if RESULTS.exists():
        lines = RESULTS.read_text(encoding="utf-8").splitlines()
        for line in lines[1:]:
            cells = line.split("\t")
            if len(cells) == len(COLUMNS):
                row = dict(zip(COLUMNS, cells))
                out[(row["fichier"], row["espece_attendue"])] = row
    return out


def save_results(rows: dict) -> None:
    body = ["\t".join(COLUMNS)]
    for k in sorted(rows):
        body.append("\t".join(str(rows[k][c]).replace("\t", " ") for c in COLUMNS))
    RESULTS.write_text("\n".join(body) + "\n", encoding="utf-8")


def get(url: str, timeout: int = 60) -> bytes:
    """Lecture d'une page de Commons ; sur 429 (trop de requêtes), attend ce que Commons demande puis réessaie."""
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    for wait in (10, 30, 60, 120, 0):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as r:
                return r.read()
        except urllib.error.HTTPError as e:
            if e.code != 429 or wait == 0:
                raise
            after = e.headers.get("Retry-After", "")
            time.sleep(max(wait, int(after)) if after.isdigit() else wait)
    raise AssertionError("inaccessible")


def commons_image(title: str) -> bytes:
    """La photo en 1280 px de large (ou l'original s'il est plus petit), en mémoire."""
    q = urllib.parse.urlencode({"action": "query", "titles": title, "prop": "imageinfo", "iiprop": "url|mime",
                                "iiurlwidth": 1280, "format": "json", "formatversion": 2})
    info = json.loads(get(f"{COMMONS_API}?{q}"))
    page = info["query"]["pages"][0]
    if page.get("missing") or "imageinfo" not in page:
        raise LookupError("fichier introuvable sur Commons")
    ii = page["imageinfo"][0]
    if ii.get("mime") not in ("image/jpeg", "image/png"):
        raise LookupError(f"format {ii.get('mime')} refusé par Pl@ntNet")
    return get(ii.get("thumburl") or ii["url"])


def identify(image: bytes, key: str) -> dict:
    """Envoi multipart à Pl@ntNet ; {} si aucune plante reconnue (404)."""
    boundary = uuid.uuid4().hex
    body = b"".join([
        f"--{boundary}\r\nContent-Disposition: form-data; name=\"organs\"\r\n\r\nauto\r\n".encode(),
        f"--{boundary}\r\nContent-Disposition: form-data; name=\"images\"; filename=\"photo.jpg\"\r\n"
        "Content-Type: image/jpeg\r\n\r\n".encode(), image, b"\r\n",
        f"--{boundary}--\r\n".encode(),
    ])
    url = f"{API}?" + urllib.parse.urlencode({"api-key": key, "nb-results": 10, "lang": "fr"})
    req = urllib.request.Request(url, data=body, method="POST", headers={
        "User-Agent": UA, "Content-Type": f"multipart/form-data; boundary={boundary}"})
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            return json.loads(r.read())
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return {}
        raise


def verdict(expected: str, answer: dict):
    """(verdict, rang, première espèce, score de la première, score de l'espèce attendue)."""
    results = answer.get("results", [])
    if not results:
        return "pas de plante", "", "", "", ""
    key = latin_key(expected)
    names = [r["species"]["scientificNameWithoutAuthor"] for r in results]
    first, s_first = names[0], f"{results[0]['score']:.3f}"
    for i, n in enumerate(names):
        if latin_key(n) == key:
            return ("ok" if i == 0 else "à regarder"), str(i + 1), first, s_first, f"{results[i]['score']:.3f}"
    if latin_key(first).split(" ")[0] == key.split(" ")[0]:
        return "à regarder", "", first, s_first, ""
    if results[0]["score"] < UNSURE:
        return "incertain", "", first, s_first, ""
    return "autre plante", "", first, s_first, ""


def main(argv) -> int:
    essai = "--essai" in argv
    refaire = "--refaire" in argv
    maxi = 480
    if "--max" in argv:
        maxi = int(argv[argv.index("--max") + 1])
    ids = [a for a in argv if not a.startswith("--") and not a.isdigit()]
    paths = [CANDIDATS / f"{i}.md" for i in ids] if ids else sorted(CANDIDATS.glob("*.md"))
    for p in paths:
        if not p.exists():
            print(f"Fiche introuvable : {p.relative_to(ROOT)}")
            return 2

    rows = load_results()
    todo, categories = [], 0
    for p in paths:
        espece, titles, cats = fiche_photos(p)
        categories += cats
        for t in titles:
            if refaire or (t, espece) not in rows:
                todo.append((p.stem, espece, t))
    print(f"{len(todo)} photo(s) à vérifier dans {len(paths)} fiche(s) ; {categories} lien(s) de catégorie non vérifiés.")
    if essai:
        for fiche, espece, t in todo:
            print(f"  {fiche:28} {espece:28} {t}")
        return 0
    key = api_key()
    if not key:
        print("Pas de clé : PLANTNET_API_KEY, ou ~/.config/dendrologia/plantnet.key (compte gratuit sur my.plantnet.org).")
        return 2

    today = datetime.date.today().isoformat()
    sent = 0
    for fiche, espece, t in todo:
        if sent >= maxi:
            print(f"Arrêt à {maxi} requêtes (--max) ; relancer pour la suite.")
            break
        try:
            image = commons_image(t)
        except (LookupError, urllib.error.URLError, KeyError) as e:
            print(f"  ? {fiche} — {t} : {e}")
            continue
        try:
            answer = identify(image, key)
        except urllib.error.HTTPError as e:
            if e.code == 429:
                print("Quota du jour épuisé (429) ; relancer demain.")
                break
            if e.code in (401, 403):
                print(f"Clé refusée par Pl@ntNet ({e.code}).")
                return 2
            print(f"  ? {fiche} — {t} : Pl@ntNet {e.code}")
            continue
        sent += 1
        v, rang, first, s_first, s_exp = verdict(espece, answer)
        rows[(t, espece)] = dict(zip(COLUMNS, [t, espece, fiche, v, rang, first, s_first, s_exp, today]))
        save_results(rows)  # à chaque photo : une interruption ne perd rien
        print(f"  {v:13} {fiche} — {t}" + (f" (1re : {first} {s_first})" if v != "ok" else f" ({s_first})"))
        time.sleep(2)  # Commons limite les téléchargements rapprochés
        if answer.get("remainingIdentificationRequests") == 0:
            print("Quota du jour épuisé ; relancer demain.")
            break

    shown = [r for r in rows.values() if r["fiche"] in {p.stem for p in paths}]
    counts = {}
    for r in shown:
        counts[r["verdict"]] = counts.get(r["verdict"], 0) + 1
    print(f"{sent} requête(s) envoyée(s). Bilan des fiches demandées : " + ", ".join(f"{n} {v}" for v, n in sorted(counts.items())))
    if RESULTS.exists():
        print(f"Détail : {RESULTS.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
