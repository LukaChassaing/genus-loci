# Calage des génomes de culture de l'arc potager (docs/potager/outils/genomes.py), climat de Rennes par défaut.
#
# Usage : python3 -I docs/potager/outils/calage.py [dev] [yield] [espèce ...]
#
# 1. dev   : la somme de degrés-jours du semis à la récolte qui donne la durée de l'entrée de référence
#            (« calib:<id>[:jours] » du champ stdrpmat), mesurée par l'exemple crop_calib (5 graines x 3 ans) ;
# 2. yield : l'efficience rue_equiv qui donne le rendement de l'entrée « calib:<id> » du champ harvest.rue
#            (rendement proportionnel à l'efficience : une règle de trois, répétée deux fois).
# Les espèces sans rendement publié prennent la moyenne des efficiences calées de leur organe (proxy déclaré).
# Écrit docs/potager/outils/calage.json puis régénère les génomes.
import json, os, subprocess, sys
sys.dont_write_bytecode = True

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..", "..")
sys.path.insert(0, HERE)
import genomes as G

CAL_F = os.path.join(HERE, "calage.json")
CAL = json.load(open(CAL_F)) if os.path.exists(CAL_F) else {}


def regen():
    subprocess.run([sys.executable, "-I", os.path.join(HERE, "genomes.py")], check=True)


def run(mode, specs):
    out = subprocess.run(["cargo", "run", "-q", "--release", "-p", "dendro-core", "--example", "crop_calib", "--", mode] + specs,
                         cwd=ROOT, check=True, capture_output=True, text=True).stdout
    return [json.loads(l) for l in out.splitlines() if l.startswith("{")]


def target_days(sp, d):
    src = d["stdrpmat"]
    if isinstance(src, tuple):
        return None
    parts = src.split(":")
    if len(parts) > 2:
        return int(parts[2])
    e = G.refs(sp)[parts[1]]
    return int(e["v"] if e["v"] is not None else 0.5 * (e["min"] + e["max"]))


def target_yield(sp, d):
    r = d["harvest"]["rue"]
    if r == "est":
        return None
    e = G.refs(sp)[r.split(":")[1]]
    if e["v"] is not None:
        return e["v"]
    a, b = e["min"], e["max"]
    return (a * b) ** 0.5 if a and b else (a or b)


args = sys.argv[1:]
modes = [a for a in args if a in ("dev", "yield")] or ["dev", "yield"]
only = [a for a in args if a not in ("dev", "yield")] or sorted(G.C)

for _pass in range(2 if "dev" in modes else 0):
    specs = []
    for sp in only:
        d = G.C[sp]
        t = target_days(sp, d)
        if t:
            specs.append(f"{sp}:{d['sowing_doy'][0]}:{t}")
    regen()
    for r in run("dev", specs):
        c = CAL.setdefault(r["id"], {})
        c["total"] = round(r["total"], 1)
        if r["dev_drp"] > 0:
            c["dev_drp"] = round(r["dev_drp"], 1)
        print("dev", r)
    json.dump(CAL, open(CAL_F, "w"), indent=1, sort_keys=True)
    regen()

if "yield" in modes:
    for it in range(2):
        res = {r["id"]: r for r in run("yield", only)}
        for sp in only:
            d = G.C[sp]
            ty = target_yield(sp, d)
            c = CAL.setdefault(sp, {})
            rue = c.get("rue", 20.0)
            y = res[sp]["yield"]
            if ty and y > 0:
                c["rue"] = round(rue * ty / y, 3)
            print(f"yield it{it} {sp}: {y:.2f} t/ha (cible {ty}) cycle {res[sp]['cycle']} j -> rue {c.get('rue')}")
        # Proxy for the species without a published yield: mean of the calibrated ones with the same organ.
        by = {}
        for sp, d in G.C.items():
            if d["harvest"]["rue"] != "est" and "rue" in CAL.get(sp, {}):
                by.setdefault(d["harvest"]["organ"], []).append(CAL[sp]["rue"])
        # Leaves and heads: no calibrated species; the leek (aerial vegetative organ) stands in.
        for o in ("Leaves", "Head"):
            by.setdefault(o, list(by.get("Shank", [])))
        allv = [v for l in by.values() for v in l]
        for sp, d in G.C.items():
            if d["harvest"]["rue"] == "est":
                l = by.get(d["harvest"]["organ"]) or allv
                CAL.setdefault(sp, {})["rue"] = round(sum(l) / len(l), 3)
        json.dump(CAL, open(CAL_F, "w"), indent=1, sort_keys=True)
        regen()
