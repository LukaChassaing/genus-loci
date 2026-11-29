# Génère data/validation/<espèce>.ron de l'arc potager à partir des tables de gen_core.py et gen_wiki.py.
# Usage : python3 -I emit.py <dossier de sortie | ->   (« - » : contrôle seul, sans écrire).
# Les entrées sont saisies à la main dans ces tables à partir des sources lues. Les pages téléchargées (FAO-56, OSU,
# fichiers STICS, wikitextes) ne sont pas versionnées ; seul wiki/meta.json (révisions Wikipédia citées) est requis :
# il est copié à côté de ce script.
import re, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen_core import E
import gen_wiki  # adds to E
from meta_species import META

_src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "crates", "dendro-validate", "src", "data.rs")).read()
_blk=_src[_src.index("KNOWN_UNITS"):]
_blk=_blk[_blk.index("["):_blk.index("];")]
KNOWN=set(re.findall(r'"([^"]*)"', _blk))
NEW_UNITS = {"degC.day", "t/ha", "kg/ha"}
OUT = sys.argv[1]

def s(x):
    return '"' + x.replace("\\", "\\\\").replace('"', '\\"') + '"'

def opt_s(x):
    return "None" if x is None else f"Some({s(x)})"

def opt_f(x):
    return "None" if x is None else f"Some({float(x)!r})"

errs = []
total = 0
newq = set()
for sp, entries in sorted(E.items()):
    ids = set()
    for e in entries:
        i = e["id"]
        if i in ids: errs.append(f"{sp}: duplicate {i}")
        ids.add(i)
        if not re.fullmatch(r"[A-Za-z0-9_]+", i): errs.append(f"{sp}:{i} bad id")
        if e["unit"] not in KNOWN | NEW_UNITS: errs.append(f"{sp}:{i} unit {e['unit']}")
        v, a, b = e["value"], e["min"], e["max"]
        if a is not None and b is not None and a > b: errs.append(f"{sp}:{i} min>max")
        if v is not None and a is not None and v < a: errs.append(f"{sp}:{i} v<min")
        if v is not None and b is not None and v > b: errs.append(f"{sp}:{i} v>max")
        if e["quote"] and len(e["quote"].split()) >= 15: errs.append(f"{sp}:{i} quote too long")
        if not e["source"] or not e["kind"] or not e["read"]: errs.append(f"{sp}:{i} missing source/kind/read")
        if e["spread"] == "range" and a is None and b is None: errs.append(f"{sp}:{i} range without bounds")
        if not i.startswith("absence_") and v is None and a is None and b is None and e["unit"] not in ("category",):
            errs.append(f"{sp}:{i} no number")
    m = META[sp]
    lines = [f"// Jeu de référence {m['latin']} ({m['fr']}). {m['family']} ; groupe : {m['group']}. Arc « fruits et légumes » (docs/potager/conception.md, docs/potager/especes.md).",
             "// Format : data/validation/FORMAT.md. Pas encore de génome data/species/ : fichier vérifié par `dendro-validate --check` seulement.",
             "// Cultures : age_years est None ; les jours après semis ou plantation sont dans conditions.extra.",
             "// Dates : mois publiés convertis en jours de l'année (1-based, année non bissextile) par nous, comme l'arc fleurs.",
             "// Paramètres STICS : valeurs calées d'un modèle (source_kind \"secondary\"), jamais des mesures.",
             "// Fichier généré par docs/potager/outils/emit.py (table unique : gen_core.py, gen_wiki.py) ; en cas d'édition à la main, garder ids et unités cohérents.",
             "(", f"    subject: {s(sp)},", "    entries: ["]
    for e in entries:
        total += 1
        newq.add(e["quantity"])
        lines += ["        (",
                  f"            id: {s(e['id'])},",
                  f"            quantity: {s(e['quantity'])},",
                  f"            conditions: (age_years: {opt_f(e['age'])}, site: {opt_s(e['site'])}, extra: {opt_s(e['extra'])}),",
                  f"            value: {opt_f(e['value'])},",
                  f"            min: {opt_f(e['min'])},",
                  f"            max: {opt_f(e['max'])},",
                  f"            unit: {s(e['unit'])},",
                  f"            spread_kind: {s(e['spread'])},",
                  f"            source: {s(e['source'])},",
                  f"            url: {opt_s(e['url'])},",
                  f"            accessed: {s(e['accessed'])},",
                  f"            source_kind: {s(e['kind'])},",
                  f"            read: {s(e['read'])},",
                  f"            language: {s(e['lang'])},",
                  f"            quote: {opt_s(e['quote'])},",
                  f"            note: {opt_s(e['note'])},",
                  "        ),"]
    lines += ["    ],", ")", ""]
    if OUT != "-":
        open(os.path.join(OUT, sp + ".ron"), "w").write("\n".join(lines))
print("species", len(E), "entries", total)
for sp, entries in sorted(E.items()):
    print(f"  {sp}: {len(entries)}")
print("quantities:", sorted(newq))
print("ERRORS:" if errs else "no errors")
for x in errs: print("  ", x)
