#!/usr/bin/env python3
"""Recherche dans les plantes que le projet connaît déjà, avant d'en créer une.

    scripts/plante.py chercher "Aesculus hippocastanum"      # nom latin, avec ou sans ×, cultivar, forme…
    scripts/plante.py chercher "marronnier d'Inde"           # ou nom français
    scripts/plante.py liste                                  # toutes les plantes connues et leurs états

Une plante peut être connue à cinq endroits :
- espèce du jeu : `data/species/<id>.ron` (champs `species`, `common_name_fr`) ;
- références sourcées : `data/validation/<id>.ron` ;
- candidate : `docs/species/candidats/<id>.md` (tête : espece, nom_fr, synonymes, états) ;
- variété réelle notée : une ligne des tableaux de `docs/species/candidats.md` ;
- mention dans les sources : `docs/sources.md`.

Le nom est ramené à sa clé « genre espèce » (minuscules, sans accents, sans signe d'hybride, sans
cultivar, forme, variété ni sous-espèce), si bien que « Fagus sylvatica f. pendula » retrouve
l'espèce `fagus_sylvatica` et la variété notée. Code de sortie : 0 si la plante est connue, 1 sinon.
Réponse sans dépendance (bibliothèque standard), en un passage sur les fichiers : tient à des milliers de plantes.
"""

import difflib
import pathlib
import re
import sys
import unicodedata

ROOT = pathlib.Path(__file__).resolve().parent.parent
SPECIES = ROOT / "data" / "species"
VALIDATION = ROOT / "data" / "validation"
CANDIDATS = ROOT / "docs" / "species" / "candidats"
INDEX_MD = ROOT / "docs" / "species" / "candidats.md"
SOURCES = ROOT / "docs" / "sources.md"
TAXONOMY = ROOT / "data" / "taxonomy.ron"

RANKS = {"subsp", "ssp", "var", "f", "forma", "cv", "syn"}


def fold(s: str) -> str:
    """Minuscules, sans accents ni ponctuation superflue."""
    s = unicodedata.normalize("NFKD", s)
    s = "".join(c for c in s if not unicodedata.combining(c)).lower()
    s = s.replace("×", " ").replace("_", " ")
    s = re.sub(r"[‘’'\"«»*`()]", " ", s)
    return re.sub(r"\s+", " ", s).strip()


def latin_key(name: str) -> str:
    """« Populus × canadensis ‘Robusta’ » -> « populus canadensis » ; « Fagus sylvatica f. pendula » -> « fagus sylvatica »."""
    s = unicodedata.normalize("NFKD", name)
    s = "".join(c for c in s if not unicodedata.combining(c))
    s = re.sub(r"[‘'][^’']*[’']", " ", s)  # cultivar entre apostrophes
    words = [w for w in re.split(r"[\s_]+", s.replace("×", " ")) if w and w.lower() != "x"]
    out = []
    for w in words:
        w = w.strip(".,;:()*`\"").lower()
        if not w or w in RANKS or w.rstrip(".") in RANKS:
            break  # rang infra-spécifique : la suite ne fait pas partie de l'espèce
        if not re.fullmatch(r"[a-z-]+", w):
            break
        out.append(w)
        if len(out) == 2:
            break
    return " ".join(out)


def front_matter(text: str) -> dict:
    m = re.match(r"---\n(.*?)\n---", text, re.S)
    out = {}
    if m:
        for line in m.group(1).splitlines():
            if ":" in line:
                k, v = line.split(":", 1)
                out[k.strip()] = v.split("  #", 1)[0].strip()
    return out


def known() -> list:
    """Toutes les plantes connues : [{key, noms, kind, file, detail}]."""
    items = []
    for p in sorted(SPECIES.glob("*.ron")):
        t = p.read_text(encoding="utf-8")
        lat = re.search(r'\bspecies:\s*"([^"]+)"', t)
        fr = re.search(r'\bcommon_name_fr:\s*"([^"]+)"', t)
        noms = [p.stem.replace("_", " ")] + [m.group(1) for m in (lat, fr) if m]
        items.append({"key": latin_key(lat.group(1) if lat else p.stem), "noms": noms, "kind": "espèce du jeu", "file": p, "detail": ""})
    for p in sorted(VALIDATION.glob("*.ron")):
        if p.stem == "physics":
            continue
        n = len(re.findall(r"\bquantity:", p.read_text(encoding="utf-8")))
        items.append({"key": latin_key(p.stem), "noms": [p.stem.replace("_", " ")], "kind": "références sourcées", "file": p, "detail": f"{n} valeurs publiées"})
    for p in sorted(CANDIDATS.glob("*.md")):
        fm = front_matter(p.read_text(encoding="utf-8"))
        noms = [p.stem.replace("_", " ")] + [fm[k] for k in ("espece", "nom_fr") if fm.get(k)]
        noms += [s.strip() for s in fm.get("synonymes", "").split(",") if s.strip()]
        detail = f"recherche avancée : {fm.get('recherche_avancee', '?')} ; implémentation : {fm.get('implementation', '?')}"
        items.append({"key": latin_key(fm.get("espece", p.stem)), "noms": noms, "kind": "candidate", "file": p, "detail": detail})
        for syn in fm.get("synonymes", "").split(","):
            if syn.strip():
                items.append({"key": latin_key(syn), "noms": [syn.strip()], "kind": "candidate (synonyme)", "file": p, "detail": detail})
    if INDEX_MD.exists():
        for line in INDEX_MD.read_text(encoding="utf-8").splitlines():
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if line.startswith("|") and len(cells) >= 2 and not set(cells[0]) <= set("-: ") and cells[0] not in ("Plante", "Variété"):
                items.append({"key": latin_key(cells[0].replace("*", "")), "noms": [cells[0].replace("*", ""), cells[1]], "kind": "ligne de candidats.md", "file": INDEX_MD, "detail": " | ".join(cells[1:])})
    return items


def search(query: str) -> int:
    items = known()
    key = latin_key(query)
    q = fold(query)
    hits = [i for i in items if key and i["key"] == key]
    if not hits:  # nom français, ou orthographe approchée
        for i in items:
            if any(q == fold(n) or (len(q) > 4 and q in fold(n)) for n in i["noms"]):
                hits.append(i)
    print(f"« {query} » -> clé « {key or '?'} »")
    if hits:
        for i in hits:
            print(f"  - {i['kind']} : {i['file'].relative_to(ROOT)}" + (f" ({i['detail']})" if i["detail"] else ""))
        genus = key.split(" ")[0].capitalize()
        if TAXONOMY.exists():
            m = re.search(r'"%s":\s*\(famille:\s*"([^"]+)"' % re.escape(genus), TAXONOMY.read_text(encoding="utf-8"))
            print(f"  - genre {genus}, famille " + (m.group(1) if m else "inconnue de data/taxonomy.ron (à ajouter avant l'implémentation)"))
        cites = sum(1 for line in SOURCES.read_text(encoding="utf-8").splitlines() if key and key in fold(line))
        if cites:
            print(f"  - cité dans docs/sources.md : {cites} ligne(s)")
        print("Connue : mettre à jour ces fichiers, ne pas créer de nouvelle plante.")
        return 0
    names = sorted({fold(n) for i in items for n in i["noms"]})
    close = difflib.get_close_matches(fold(query), names, n=5, cutoff=0.75)
    print("Inconnue." + (f" Noms proches : {', '.join(close)}." if close else ""))
    print("Créer une candidate : docs/species/candidats/<genre_espece>.md (voir docs/species/candidats.md).")
    return 1


def liste() -> int:
    by = {}
    for i in known():
        by.setdefault(i["key"], []).append(i)
    for key in sorted(by):
        kinds = sorted({i["kind"] for i in by[key]})
        cand = next((i["detail"] for i in by[key] if i["kind"] == "candidate"), "")
        print(f"{key:32} {', '.join(kinds)}" + (f" — {cand}" if cand else ""))
    print(f"{len(by)} plantes connues")
    return 0


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "chercher":
        sys.exit(search(" ".join(sys.argv[2:])))
    if len(sys.argv) == 2 and sys.argv[1] == "liste":
        sys.exit(liste())
    print(__doc__)
    sys.exit(2)
