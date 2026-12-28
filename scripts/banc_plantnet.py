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
leaf, écorce -> bark, fleur -> flower, fruit -> fruit, rameau -> branch, graine -> fruit : les galeries de Pl@ntNet
n'ont pas de catégorie graine, les graines y sont rangées avec les fruits), 20 réponses, sans rejet « pas une plante » (les images sont
des rendus). On note le rang de l'espèce attendue et celui du premier nom de son genre, comparés par clé
« genre espèce » (scripts/plante.py), et le verdict :
  - espèce : l'espèce attendue est première ;
  - espèce top 5 : elle est dans les cinq premières ;
  - genre : le premier nom est du bon genre (hybrides, cultivars, espèces voisines) ;
  - échec : sinon.

Plusieurs vues d'un même organe (DENDRO_PLANTNET_VUES, colonne « vue ») sont jugées chacune à part : une seule
image tient du hasard (une retouche de la couronne déplace le verdict). La synthèse donne, par organe, la part des
vues où l'espèce est première, la part où elle est dans les cinq premières, et le score moyen que Pl@ntNet lui
donne (0 quand elle n'est pas parmi les 20 réponses).

Résultats : docs/validation/plantnet.tsv (une ligne par espèce, organe et vue ; l'empreinte de l'image sert de
cache : une vue inchangée n'est pas renvoyée) et docs/validation/plantnet.md (synthèse par organe et par espèce).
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
ORGANS = {"port": "auto", "feuille": "leaf", "ecorce": "bark", "fleur": "flower", "fruit": "fruit", "rameau": "branch", "graine": "fruit"}
ORDER = ["fleur", "fruit", "graine", "feuille", "port", "ecorce", "rameau"]
VERDICTS = ["espèce", "espèce top 5", "genre", "échec"]
COLUMNS = ["id", "latin", "organe", "vue", "verdict", "rang_espece", "rang_genre", "premiere", "score_premiere",
           "score_attendue", "organe_devine", "empreinte", "rendu", "moteur", "date", "score_genre", "score_famille",
           "famille_premiere"]


def load() -> dict:
    rows = {}
    if RESULTS.exists():
        lines = RESULTS.read_text(encoding="utf-8").splitlines()
        head = lines[0].split("\t")
        for line in lines[1:]:
            r = dict(zip(head, line.split("\t")))
            r["vue"] = r.get("vue") or "0"
            rows[(r["id"], r["organe"], r["vue"])] = r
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


def family_of(genus: str) -> str:
    """Famille d'un genre d'après data/taxonomy.ron (clé latin_key du genre), "" si inconnue."""
    import re
    from plante import TAXONOMY
    for m in re.finditer(r'"([A-Za-z]+)": \(famille: "([A-Za-z]+)"', TAXONOMY.read_text(encoding="utf-8")):
        if latin_key(m.group(1)) == genus:
            return m.group(2)
    return ""


def judge(expected: str, answer: dict) -> dict:
    """Verdict, rangs et scores continus : score_genre et score_famille somment les scores des réponses du genre et
    de la famille attendus (parmi les 20) ; ils bougent quand le verdict ne bouge pas, et servent à comparer deux
    variantes d'un rendu."""
    results = answer.get("results", [])
    key = latin_key(expected)
    genus = key.split(" ")[0]
    fam = family_of(genus)
    fam_of = lambda r: ((r["species"].get("family") or {}).get("scientificNameWithoutAuthor") or "")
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
        "score_genre": f"{sum(r['score'] for r, n in zip(results, names) if n.split(' ')[0] == genus):.3f}",
        "score_famille": f"{sum(r['score'] for r in results if fam and fam_of(r) == fam):.3f}" if fam else "",
        "famille_premiere": fam_of(first) if first else "",
        "moteur": str(answer.get("version", "")),
    }


class Tally:
    """Vues d'un organe : combien, espèce première, espèce dans les cinq premières, somme des scores attendus."""

    def __init__(self):
        self.n = self.top1 = self.top5 = 0
        self.score = 0.0

    def add(self, r: dict) -> None:
        self.n += 1
        self.top1 += r["verdict"] == "espèce"
        self.top5 += r["verdict"] in ("espèce", "espèce top 5")
        self.score += float(r["score_attendue"] or 0.0)

    def cells(self) -> list:
        return [f"{100 * self.top1 / self.n:.0f} %", f"{100 * self.top5 / self.n:.0f} %", f"{self.score / self.n:.3f}"]


def report(rows: dict) -> None:
    by_organ = collections.defaultdict(Tally)
    by_species = collections.defaultdict(Tally)
    latin = {}
    for (sid, organ, _), r in rows.items():
        by_organ[organ].add(r)
        by_species[(sid, organ)].add(r)
        latin[sid] = r["latin"]
    lines = ["# Banc Pl@ntNet", "",
             "Vues du jeu (scripts/vues_plantnet.sh) envoyées une à une à Pl@ntNet (scripts/banc_plantnet.py). "
             "« 1re » = part des vues où l'espèce attendue est la première réponse ; « top 5 » = part où elle est "
             "dans les cinq premières ; « score » = score moyen que Pl@ntNet donne à l'espèce attendue (0 quand elle "
             "n'est pas parmi les 20 réponses). Fichier détaillé : plantnet.tsv.", "",
             "| organe | vues | 1re | top 5 | score |", "|---|---|---|---|---|"]
    for organ in ORDER:
        c = by_organ.get(organ)
        if c:
            lines.append(f"| {organ} | {c.n} | " + " | ".join(c.cells()) + " |")
    lines += ["", "## Par espèce", "", "Par organe : 1re / top 5 / score, sur n vues.", "",
              "| espèce | " + " | ".join(ORDER) + " |", "|---|" + "---|" * len(ORDER)]
    for sid in sorted(latin, key=lambda s: (latin[s], s)):
        cells = []
        for organ in ORDER:
            c = by_species.get((sid, organ))
            cells.append(" / ".join(c.cells()) + f" (n {c.n})" if c else "")
        lines.append(f"| *{latin[sid]}* (`{sid}`) | " + " | ".join(cells) + " |")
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
        v["vue"] = v.get("vue") or "0"
        data = (folder / v["fichier"]).read_bytes()
        digest = hashlib.sha1(data).hexdigest()[:12]
        old = rows.get((v["id"], v["organe"], v["vue"]))
        if old and old.get("empreinte") == digest:
            continue
        todo.append((v, data, digest))
    print(f"{len(todo)} vues à envoyer ({len(lines) - 1 - len(todo)} déjà jugées, inchangées)")
    if dry:
        for v, _, _ in todo:
            print(f"  {v['id']} {v['organe']} {v['vue']} -> {ORGANS[v['organe']]}")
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
            # Réponse brute (20 noms et scores, sans la clé) : relue sans nouvelle requête (scripts/banc_reference.py).
            raw = RESULTS.parent / "reponses"
            raw.mkdir(exist_ok=True)
            (raw / f"{v['id']}_{v['organe']}_{v['vue']}.json").write_text(json.dumps(answer, ensure_ascii=False), encoding="utf-8")
            r = {"id": v["id"], "latin": v["latin"], "organe": v["organe"], "vue": v["vue"], "empreinte": digest,
                 "rendu": v.get("rendu", ""), "date": today, **judge(v["latin"], answer)}
            rows[(v["id"], v["organe"], v["vue"])] = r
            print(f"  {v['id']:32s} {v['organe']:8s} {v['vue']:>2s} {r['verdict']:13s} rang {r['rang_espece'] or '-':>2s}"
                  f"  genre {r['score_genre']}  famille {r['score_famille'] or '-'}  {r['premiere']} ({r['famille_premiere']})")
            if sent % 10 == 0:
                save(rows)
    finally:
        save(rows)
        report(rows)
    print(f"{sent} requêtes ; il en reste {remaining} aujourd'hui")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
