#!/usr/bin/env bash
# Vues par organe (port, feuille, écorce, fleur, fruit) de chaque plante, pour le banc Pl@ntNet
# (scripts/banc_plantnet.py ; scène godot/scripts/plantnet_views.gd). Il faut une fenêtre : ne pas lancer pendant
# les tests. Les images ne sont pas versionnées.
#
#   scripts/vues_plantnet.sh [dossier] [id1,id2]     défaut : target/plantnet/vues, toutes les plantes
#   DENDRO_PLANTNET_VUES=4 scripts/vues_plantnet.sh ...  4 vues par gros plan (feuille, écorce, fleur, fruit)
#
# GODOT : chemin de l'exécutable Godot (défaut : godot).
set -euo pipefail
cd "$(dirname "$0")/.."
godot_bin="${GODOT:-godot}"
out="$(realpath -m "${1:-target/plantnet/vues}")"
mkdir -p "$out"
nice -n 19 ionice -c3 cargo build -q -p dendro-godot
DENDRO_PLANTNET_OUT="$out" DENDRO_PLANTNET_IDS="${2:-}" nice -n 19 ionice -c3 "$godot_bin" --path godot --resolution 640x360 res://plantnet_vues.tscn
echo "vues : $out"
