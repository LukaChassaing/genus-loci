# Génère les fiches courtes docs/species/<id>.md des 34 espèces de l'arc potager, à partir des génomes
# (data/species/<id>.ron, valeurs et provenances en commentaire) et, si on le donne, du TSV du banc.
#
# Usage : python3 -I docs/potager/outils/fiches.py [chemin/report.tsv]
import os, re, sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..", "..")
sys.path.insert(0, HERE)
import genomes as G  # noqa: E402
import petits_fruits as P  # noqa: E402

FORMS = {"BasitonicShrub": "A. arbuste multicaule basitone", "SubShrub": "B. sous-arbrisseau", "MonocarpicHerb": "D. annuelle ou bisannuelle",
         "StoloniferousRosette": "F. rosette stolonifère", "BiennialCanes": "G. tiges bisannuelles (cannes)", "TendrilClimber": "H. liane ou grimpante à vrilles",
         "StorageOrgan": "I. organe de réserve souterrain"}
KEYS = ["sowing_doy", "transplant", "density_per_m2", "tdmin_c", "tdmax_c", "stlevlax", "stlevflo", "stlevdrp", "stdrpmat", "gdd", "kc_mid", "depletion_p",
        "root_depth_max_m", "height_max_m", "irmax", "rue_equiv_g_m2_day", "dureefruit_gdd", "mass_g", "photoperiod_h", "max_night_c", "tdebgel_c", "tletale_c",
        "demand_kg_ha", "hydraulic_path_max_m", "max_stems", "sucker_rate", "stem_lifespan_years", "support_height_m", "flower_frost_c", "bloom_gdd"]
LABELS = {"sowing_doy": "jour de semis ou de plantation", "transplant": "planté (plants)", "density_per_m2": "densité (plantes/m²)", "tdmin_c": "base de développement (°C)",
          "tdmax_c": "plafond de développement (°C)", "stlevlax": "levée → couvert complet (°C·j)", "stlevflo": "levée → floraison (°C·j)", "stlevdrp": "levée → organe récolté (°C·j)",
          "stdrpmat": "organe récolté → récolte (°C·j)", "gdd": "somme de germination (°C·j de sol)", "kc_mid": "Kc de mi-saison", "depletion_p": "fraction p (FAO-56)",
          "root_depth_max_m": "profondeur racinaire (m)", "height_max_m": "hauteur (m)", "irmax": "indice de récolte maximal", "rue_equiv_g_m2_day": "efficience (g/m²/j)",
          "dureefruit_gdd": "croissance d'un fruit (°C·j)", "mass_g": "masse d'un fruit (g)", "photoperiod_h": "seuil de jour (h)", "max_night_c": "nuit maximale (°C)",
          "tdebgel_c": "début du gel (°C)", "tletale_c": "gel létal (°C)", "demand_kg_ha": "besoin en azote (kg N/ha)", "hydraulic_path_max_m": "limite hydraulique (m)",
          "max_stems": "tiges du genet", "sucker_rate": "drageons ou stolons par an", "stem_lifespan_years": "durée de vie d'une tige (ans)",
          "support_height_m": "fil de palissage (m)", "flower_frost_c": "gel des fleurs (°C)", "bloom_gdd": "floraison (°C·j)"}


def lines_of(sp):
    out = {}
    for raw in open(os.path.join(ROOT, "data", "species", sp + ".ron")):
        m = re.match(r"^\s+([a-z_0-9]+): (.*?),\s*//\s*(.*)$", raw.rstrip())
        if m and m.group(1) not in out:
            out[m.group(1)] = (m.group(2), m.group(3))
    return out


def bench(tsv, sp):
    if not tsv:
        return None
    c = {}
    for l in open(tsv):
        f = l.rstrip("\n").split("\t")
        if f[0] == sp:
            c[f[3]] = c.get(f[3], 0) + 1
    return c


tsv = sys.argv[1] if len(sys.argv) > 1 else None
n = 0
for sp, d in sorted(list(G.C.items()) + list(P.S.items())):
    crop = sp in G.C
    L = lines_of(sp)
    fr, latin = d["fr"], d["species"]
    md = [f"# {fr} — *{latin}* : fiche de traits pour le génome", "",
          f"Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/{sp}.ron` ; "
          f"génome : `data/species/{sp}.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : "
          "`docs/potager/valeurs.md`) ; illustration de fiche : " + f"`godot/art/potager/planche_{sp}.webp`.", "",
          "## Modèle", ""]
    if crop:
        md.append(f"Modèle de couvert d'une planche (`crop.rs`), forme {FORMS.get(d['form'], d['form'])} ; organe récolté : {d['harvest']['organ']} ; "
                  f"cycle {'bisannuel (récolté la 1re année)' if d['life'] != 'Annual' else 'annuel'}.")
    else:
        md.append(f"Modèle par bourgeons et genet multicaule de l'arc fleurs, forme {FORMS.get(d['form'], d['form'])}. {d.get('head', '')}")
    if d.get("note"):
        md.append(d["note"])
    md += ["", "## Traits clés du génome", ""]
    for k in KEYS:
        if k in L:
            v, src = L[k]
            md.append(f"- {LABELS[k]} : {v} — {src}")
    cal = [(k, v, s) for k, (v, s) in L.items() if s.startswith("calib")]
    if cal:
        md += ["", "## Valeurs calées (ne comptent pas comme tests au banc)", ""]
        for k, v, s in cal:
            md.append(f"- `{k}` = {v} — {s}")
    b = bench(tsv, sp)
    md += ["", "## Banc", ""]
    if b:
        order = ["conforme", "limite", "hors plage", "indicatif", "non comparable", "non modélisé", "non mesurable", "entrée d'absence"]
        md.append("Verdicts (5 graines) : " + ", ".join(f"{b[o]} {o}" for o in order if o in b) + ".")
    md.append("Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).")
    open(os.path.join(ROOT, "docs", "species", sp + ".md"), "w").write("\n".join(md) + "\n")
    n += 1
print(f"{n} fiches")
