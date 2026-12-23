#!/usr/bin/env python3
"""Banc Pl@ntNet : les vues du jeu (scripts/vues_plantnet.sh) sont-elles reconnues comme la bonne espèce ?

    scripts/banc_plantnet.py [dossier]          # défaut : target/plantnet/vues
    scripts/banc_plantnet.py --essai ...        # liste ce qui serait envoyé, sans clé ni requête
    scripts/banc_plantnet.py --max 100 ...      # au plus 100 requêtes Pl@ntNet
    scripts/banc_plantnet.py --rapport          # refait seulement docs/validation/plantnet.md
    scripts/banc_plantnet.py --ici <dossier>    # essai : résultats dans <dossier>/plantnet.{tsv,md}, pas dans docs/

Clé d'API : comme scripts/verifier_photos.py (PLANTNET_API_KEY ou ~/.config/dendrologia/plantnet.key) ; elle n'est
jamais écrite ni affichée (elle passe dans l'URL : l'URL n'est jamais journalisée).

Chaque vue (une image, un organe) part seule à Pl@ntNet : projet « all », organe déclaré (port -> auto, feuille ->
leaf, écorce -> bark, fleur -> flower, fruit -> fruit), 20 réponses, sans rejet « pas une plante » (les images sont
des rendus). On note le rang de l'espèce attendue et celui du premier nom de son genre, comparés par clé
« genre espèce » (scripts/plante.py), et le verdict :
  - espèce : l'espèce attendue est première ;
  - espèce top 5 : elle est dans les cinq premières ;
  - genre : le premier nom est du bon genre (hybrides, cultivars, espèces voisines) ;
  - échec : sinon.

Résultats : docs/validation/plantnet.tsv (une ligne par espèce et organe ; l'empreinte de l'image sert de cache :
une vue inchangée n'est pas renvoyée) et docs/validation/plantnet.md (synthèse par organe).
Quota gratuit : 500 identifications par jour (https://my.plantnet.org/pricing) ; arrêt propre sur 429.
"""
import collections
import datetime
import hashlib
import json
import pathlib
import sys
import urllib.error
import urllib.parse
import urllib.request
import uuid

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from plante import ROOT, latin_key  # noqa: E402
from verifier_photos import UA, api_key  # noqa: E402

API = "https://my-api.plantnet.org/v2/identify/all"
RESULTS = ROOT / "docs" / "validation" / "plantnet.tsv"
REPORT = ROOT / "docs" / "validation" / "plantnet.md"
ORGANS = {"port": "auto", "feuille": "leaf", "ecorce": "bark", "fleur": "flower", "fruit": "fruit"}
ORDER = ["fleur", "fruit", "feuille", "port", "ecorce"]
VERDICTS = ["espèce", "espèce top 5", "genre", "échec"]
COLUMNS = ["id", "latin", "organe", "verdict", "rang_espece", "rang_genre", "premiere", "score_premiere",
           "score_attendue", "organe_devine", "empreinte", "rendu", "moteur", "date"]


def load() -> dict:
    rows = {}
    if RESULTS.exists():
        lines = RESULTS.read_text(encoding="utf-8").splitlines()
        head = lines[0].split("\t")
        for line in lines[1:]:
            r = dict(zip(head, line.split("\t")))
            rows[(r["id"], r["organe"])] = r
    return rows


def save(rows: dict) -> None:
    out = ["\t".join(COLUMNS)]
    for k in sorted(rows):
        out.append("\t".join(rows[k].get(c, "") for c in COLUMNS))
    RESULTS.write_text("\n".join(out) + "\n", encoding="utf-8")


def identify(image: bytes, organ: str, key: str) -> dict:
    boundary = uuid.uuid4().hex
    body = b"".join([
        f"--{boundary}\r\nContent-Disposition: form-data; name=\"organs\"\r\n\r\n{organ}\r\n".encode(),
        f"--{boundary}\r\nContent-Disposition: form-data; name=\"images\"; filename=\"vue.jpg\"\r\n"
        "Content-Type: image/jpeg\r\n\r\n".encode(), image, b"\r\n",
        f"--{boundary}--\r\n".encode(),
    ])
    q = {"api-key": key, "nb-results": 20, "lang": "fr", "no-reject": "true"}
    req = urllib.request.Request(f"{API}?" + urllib.parse.urlencode(q), data=body, method="POST", headers={
        "User-Agent": UA, "Content-Type": f"multipart/form-data; boundary={boundary}"})
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.loads(r.read())


def judge(expected: str, answer: dict) -> dict:
    results = answer.get("results", [])
    key = latin_key(expected)
    genus = key.split(" ")[0]
    names = [latin_key(r["species"]["scientificNameWithoutAuthor"]) for r in results]
    r_sp = next((i + 1 for i, n in enumerate(names) if n == key), None)
    r_ge = next((i + 1 for i, n in enumerate(names) if n.split(" ")[0] == genus), None)
    if r_sp == 1:
        v = "espèce"
    elif r_sp is not None and r_sp <= 5:
        v = "espèce top 5"
    elif r_ge == 1:
        v = "genre"
    else:
        v = "échec"
    first = results[0] if results else None
    pred = answer.get("predictedOrgans") or []
    return {
        "verdict": v,
        "rang_espece": str(r_sp or ""),
        "rang_genre": str(r_ge or ""),
        "premiere": first["species"]["scientificNameWithoutAuthor"] if first else "",
        "score_premiere": f"{first['score']:.3f}" if first else "",
        "score_attendue": f"{results[r_sp - 1]['score']:.3f}" if r_sp else "",
        "organe_devine": pred[0].get("organ", "") if pred else "",
        "moteur": str(answer.get("version", "")),
    }


def report(rows: dict) -> None:
    by_organ = collections.defaultdict(collections.Counter)
    for (_, organ), r in rows.items():
        by_organ[organ][r["verdict"]] += 1
    lines = ["# Banc Pl@ntNet", "",
             "Vues du jeu (scripts/vues_plantnet.sh) envoyées une à une à Pl@ntNet (scripts/banc_plantnet.py). "
             "Verdict : « espèce » = première réponse ; « espèce top 5 » = dans les cinq premières ; "
             "« genre » = la première réponse est du bon genre ; « échec » sinon. "
             "Fichier détaillé : plantnet.tsv.", "",
             "| organe | vues | espèce | espèce top 5 | genre | échec | espèce top 5 ou mieux |",
             "|---|---|---|---|---|---|---|"]
    for organ in ORDER:
        c = by_organ.get(organ)
        if not c:
            continue
        n = sum(c.values())
        top5 = c["espèce"] + c["espèce top 5"]
        lines.append(f"| {organ} | {n} | " + " | ".join(str(c[v]) for v in VERDICTS) + f" | {100 * top5 / n:.0f} % |")
    lines += ["", "## Par espèce", "", "| espèce | " + " | ".join(ORDER) + " |", "|---|" + "---|" * len(ORDER)]
    species = sorted({(r["latin"], k[0]) for k, r in rows.items()})
    for latin, sid in species:
        cells = []
        for organ in ORDER:
            r = rows.get((sid, organ))
            if r is None:
                cells.append("")
            else:
                rank = f" ({r['rang_espece']})" if r["rang_espece"] else ""
                cells.append(f"{r['verdict']}{rank}<br>*{r['premiere']}*")
        lines.append(f"| *{latin}* (`{sid}`) | " + " | ".join(cells) + " |")
    dates = sorted({r["date"] for r in rows.values()})
    rendus = sorted({r["rendu"] for r in rows.values()})
    moteurs = sorted({r["moteur"] for r in rows.values()})
    lines += ["", f"Dates : {', '.join(dates)}. Rendu : {', '.join(rendus)}. Moteur Pl@ntNet : {', '.join(moteurs)}."]
    REPORT.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main(argv) -> int:
    global RESULTS, REPORT
    dry = "--essai" in argv
    only_report = "--rapport" in argv
    limit = None
    args = [a for a in argv if not a.startswith("--")]
    if "--max" in argv:
        limit = int(argv[argv.index("--max") + 1])
        args.remove(argv[argv.index("--max") + 1])
    if "--ici" in argv:
        here = pathlib.Path(args[0] if args else ROOT / "target" / "plantnet" / "vues")
        RESULTS, REPORT = here / "plantnet.tsv", here / "plantnet.md"
    rows = load()
    if only_report:
        report(rows)
        return 0
    folder = pathlib.Path(args[0] if args else ROOT / "target" / "plantnet" / "vues")
    views = folder / "vues.tsv"
    if not views.exists():
        print(f"pas de {views} : lancer d'abord scripts/vues_plantnet.sh", file=sys.stderr)
        return 2
    lines = views.read_text(encoding="utf-8").splitlines()
    head = lines[0].split("\t")
    todo = []
    for line in lines[1:]:
        v = dict(zip(head, line.split("\t")))
        data = (folder / v["fichier"]).read_bytes()
        digest = hashlib.sha1(data).hexdigest()[:12]
        old = rows.get((v["id"], v["organe"]))
        if old and old.get("empreinte") == digest:
            continue
        todo.append((v, data, digest))
    print(f"{len(todo)} vues à envoyer ({len(lines) - 1 - len(todo)} déjà jugées, inchangées)")
    if dry:
        for v, _, _ in todo:
            print(f"  {v['id']} {v['organe']} -> {ORGANS[v['organe']]}")
        return 0
    key = api_key()
    if not key:
        print("clé Pl@ntNet absente (PLANTNET_API_KEY ou ~/.config/dendrologia/plantnet.key)", file=sys.stderr)
        return 2
    sent = 0
    today = datetime.date.today().isoformat()
    remaining = "?"
    try:
        for v, data, digest in todo:
            if limit is not None and sent >= limit:
                print(f"--max {limit} atteint")
                break
            try:
                answer = identify(data, ORGANS[v["organe"]], key)
            except urllib.error.HTTPError as e:
                if e.code == 429:
                    print(f"quota atteint (429, Retry-After {e.headers.get('Retry-After', '?')}) : arrêt")
                    break
                print(f"  {v['id']} {v['organe']} : erreur HTTP {e.code}", file=sys.stderr)
                continue
            sent += 1
            remaining = answer.get("remainingIdentificationRequests", remaining)
            r = {"id": v["id"], "latin": v["latin"], "organe": v["organe"], "empreinte": digest,
                 "rendu": v.get("rendu", ""), "date": today, **judge(v["latin"], answer)}
            rows[(v["id"], v["organe"])] = r
            print(f"  {v['id']:32s} {v['organe']:8s} {r['verdict']:13s} rang {r['rang_espece'] or '-':>2s}  {r['premiere']}")
            if sent % 10 == 0:
                save(rows)
    finally:
        save(rows)
        report(rows)
    print(f"{sent} requêtes ; il en reste {remaining} aujourd'hui")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
