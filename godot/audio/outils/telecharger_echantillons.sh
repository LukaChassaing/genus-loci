#!/usr/bin/env bash
# Récupère les banques d'échantillons libres utilisées par compose_menu.py (voir ../LICENCES.md).
# Seuls les instruments utilisés sont extraits (clone partiel) : environ 1 Go en tout, hors du dépôt.
# Dossier : $DENDRO_ECHANTILLONS, ou ~/.cache/dendrologia/samples par défaut.
set -euo pipefail
D="${DENDRO_ECHANTILLONS:-$HOME/.cache/dendrologia/samples}"
mkdir -p "$D"
cd "$D"

sparse() {  # sparse <dépôt> <dossier> <motifs…>
	local url="$1" dir="$2"
	shift 2
	[ -d "$dir" ] || git clone -q --filter=blob:none --no-checkout "$url" "$dir"
	git -C "$dir" sparse-checkout init --no-cone
	printf '%s\n' "$@" > "$dir/.git/info/sparse-checkout"
	git -C "$dir" checkout -q
}

sparse https://github.com/sgossner/VSCO-2-CE.git VSCO-2-CE \
	'/LICENSE' '/Strings/Harp/' '/Strings/Violin Section/susVib/' '/Strings/Viola Section/susvib/' \
	'/Strings/Cello Section/susvib/' '/Strings/Solo Contrabass/SusNV/' '/Woodwinds/Flute/susvib/' \
	'/Woodwinds/Clarinet/susLong/' '/Woodwinds/Oboe/Vib/' '/Woodwinds/Oboe/Sus/' '/Percussion/Marimba/' '/Percussion/Glock/'

# Piano : 4 des 16 couches de nuance suffisent (v4, v7, v10, v13).
sparse https://github.com/sfzinstruments/SalamanderGrandPiano.git SalamanderGrandPiano \
	'/*.sfz' '/*.md' '/LICENSE*' '/Samples/*v4.flac' '/Samples/*v7.flac' '/Samples/*v10.flac' '/Samples/*v13.flac'

du -sh "$D"/*/
