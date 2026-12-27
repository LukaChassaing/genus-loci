#!/usr/bin/env bash
# Régénère les rameaux détourés de la galerie des espèces (godot/art/galerie/rameaux/<id>.webp, <id>_2.webp,
# rameaux.json) : scène godot/galerie_rameaux.tscn (scripts/gallery_sprigs.gd). Il faut une fenêtre : ne pas lancer
# pendant les tests. Les images sont versionnées ; à relancer quand le rendu des plantes change. Une plante déjà dans
# rameaux.json est sautée (effacer le fichier pour tout refaire).
#
#   scripts/galerie_rameaux.sh                       toutes les plantes
#   scripts/galerie_rameaux.sh malus_domestica,salvia_pratensis   une partie (refaites même si déjà faites)
#
# GODOT : chemin de l'exécutable Godot (défaut : godot).
set -euo pipefail
cd "$(dirname "$0")/.."
godot_bin="${GODOT:-godot}"
nice -n 19 ionice -c3 cargo build -q -p dendro-godot
DENDRO_RAMEAUX_IDS="${1:-}" nice -n 19 ionice -c3 "$godot_bin" --path godot --resolution 640x360 res://galerie_rameaux.tscn
du -sh godot/art/galerie/rameaux
