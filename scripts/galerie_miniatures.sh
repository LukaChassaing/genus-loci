#!/usr/bin/env bash
# Régénère les miniatures de la galerie des espèces (godot/art/galerie/<id>.webp) : chaque plante pousse 20 ans
# (graine 7, comme l'écran Botanique) puis le moteur la dessine (scripts/gallery_thumbs.gd). Il faut une fenêtre :
# ne pas lancer pendant les tests. Les images sont versionnées ; à relancer quand le rendu des plantes change.
#
#   scripts/galerie_miniatures.sh                      toutes les plantes
#   scripts/galerie_miniatures.sh quercus_robur,salvia_pratensis   une partie
#
# GODOT : chemin de l'exécutable Godot (défaut : godot).
set -euo pipefail
cd "$(dirname "$0")/.."
godot_bin="${GODOT:-godot}"
nice -n 19 ionice -c3 cargo build -q -p dendro-godot
DENDRO_GALERIE_IDS="${1:-}" nice -n 19 ionice -c3 "$godot_bin" --path godot --resolution 640x360 res://galerie_miniatures.tscn
du -sh godot/art/galerie
