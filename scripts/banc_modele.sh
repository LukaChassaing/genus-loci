#!/usr/bin/env bash
# Banc du modèle : plusieurs arbres (graines) et des vues tirées au hasard par organe (godot/scripts/plantnet_views.gd,
# DENDRO_PLANTNET_ALEA), comparées aux photos de référence sans requête (scripts/banc_reference.py), puis, sauf
# --local, jugées par Pl@ntNet (scripts/banc_plantnet.py --ici). Bilan par espèce : part des vues reconnues au genre
# au moins, à l'espèce dans les cinq premières, score moyen du genre. Voir docs/validation/methode_plantnet.md.
#
#   scripts/banc_modele.sh <dossier> <id1,id2> [organe] [graines] [vues] [--local]
#   ex. scripts/banc_modele.sh target/plantnet/m1 malus_domestica,pyrus_communis fleur "1 2" 3
#
# Défauts : organe fleur, graines « 1 2 », 3 vues par arbre. Chaque capture est bornée à 1500 s (une capture a déjà
# tourné 11 h). Une graine déjà capturée (son vues.tsv) n'est pas refaite.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$1"; ids="$2"; organ="${3:-fleur}"; seeds="${4:-1 2}"; views="${5:-3}"
local_only=0
for a in "$@"; do [[ "$a" == "--local" ]] && local_only=1; done
mkdir -p "$out"
# Arrête un processus et tous ses descendants, par PID (Godot est un petit-enfant de timeout).
killtree() { local c; for c in $(pgrep -P "$1"); do killtree "$c"; done; kill "$1" 2>/dev/null || true; }
for g in $seeds; do
  d="$out/g$g"
  if [[ ! -f "$d/vues.tsv" ]]; then
    DENDRO_PLANTNET_ALEA=1 DENDRO_PLANTNET_GRAINE="$g" DENDRO_PLANTNET_ORGANES="$organ" DENDRO_PLANTNET_VUES="$views" \
      timeout 1500 scripts/vues_plantnet.sh "$d" "$ids" > "$d.log" 2>&1 &
    pid=$!
    # Une erreur de script ne ferme pas Godot : arrêt dès qu'elle paraît dans le journal (sinon 25 min d'attente).
    while kill -0 "$pid" 2>/dev/null; do
      if grep -q "SCRIPT ERROR" "$d.log" 2>/dev/null; then
        echo "capture graine $g : erreur de script, arrêt (voir $d.log)"
        killtree "$pid"
        exit 3
      fi
      sleep 5
    done
    wait "$pid" || echo "capture graine $g : échec ou délai (voir $d.log)"
  fi
  IFS=, read -ra list <<< "$ids"
  for id in "${list[@]}"; do
    if [[ -d "target/plantnet/refs/$id/$organ" ]]; then
      python3 scripts/banc_reference.py "$d" "$id" "$organ" | sed -n '/Écarts marqués/,$p' | head -12 || true
    fi
  done
  if [[ $local_only == 0 ]]; then
    python3 scripts/banc_plantnet.py --ici "$d" "$d" | tail -n +2
  fi
done
[[ $local_only == 1 ]] && exit 0
python3 - "$out" "$organ" <<'PY'
import collections, pathlib, sys
out, organ = pathlib.Path(sys.argv[1]), sys.argv[2]
acc = collections.defaultdict(lambda: [0, 0, 0, 0.0])
for tsv in sorted(out.glob("g*/plantnet.tsv")):
    head, *rows = [l.split("\t") for l in tsv.read_text(encoding="utf-8").splitlines()]
    for r in rows:
        r = dict(zip(head, r))
        if r["organe"] != organ:
            continue
        a = acc[r["id"]]
        a[0] += 1
        a[1] += r["verdict"] != "échec"
        a[2] += r["verdict"] in ("espèce", "espèce top 5")
        a[3] += float(r.get("score_genre") or 0)
print(f"\nBilan {organ} ({out}) : vues, genre au moins, espèce top 5, score moyen du genre")
for sid, (n, g, s, sc) in sorted(acc.items()):
    print(f"  {sid:28s} {n:3d}  {100*g/n:4.0f} %  {100*s/n:4.0f} %  {sc/n:.3f}")
PY
