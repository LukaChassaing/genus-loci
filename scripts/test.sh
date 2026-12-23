#!/usr/bin/env bash
# Entrée unique des tests (docs/tests/strategie.md).
#
#   scripts/test.sh rapide   lecture de toutes les plantes et tests unitaires du moteur (secondes)
#   scripts/test.sh commit   tous les tests du moteur de chaque commit, puis les auto-tests du jeu (défaut)
#   scripts/test.sh complet  commit + tout ce qui coûte par plante : empreintes à 100 ans de toutes les
#                            plantes, âges de mort, banc de validation comparé à docs/validation/report.tsv
#   scripts/test.sh mesures  les mesures de temps (tests `performance_*`, `load_time_*`), une à une et
#                            sans basse priorité : un temps mesuré en arrière-plan ne veut rien dire
#
# Tout tourne en basse priorité (nice, ionice) : la machine reste utilisable.
# GODOT : chemin de l'exécutable Godot (défaut : godot).
set -euo pipefail
cd "$(dirname "$0")/.."

mode="${1:-commit}"
godot_bin="${GODOT:-godot}"
low() { nice -n 19 ionice -c3 "$@"; }
step() { printf '\n== %s\n' "$*"; }

rapide() {
    step "moteur : lecture de toutes les plantes, tests unitaires"
    low cargo test --release -q -p dendro-core --lib --test species_registry
}

commit() {
    step "moteur : tests de chaque commit (coût fixe ou très faible par plante)"
    low cargo test --release -q --workspace
    step "jeu : auto-tests Godot"
    low cargo build -q -p dendro-godot
    DENDRO_SELFTEST=1 low "$godot_bin" --headless --path godot
}

complet() {
    commit
    step "moteur : passage complet (tests marqués #[ignore], sauf les mesures de temps)"
    low cargo test --release -q --workspace -- --ignored --skip performance_ --skip load_time_
    step "banc de validation, comparé au rapport publié"
    out="target/validation/report.md"
    low cargo run --release -q -p dendro-validate -- --seeds 5 --out "$out" \
        --compare-with docs/validation/report.tsv "rapport publié" --fail-on-worse
    echo "rapport : $out"
}

mesures() {
    step "mesures de temps (machine au repos de préférence)"
    cargo test --release -q --workspace -- --ignored --exact --nocapture --test-threads=1 \
        performance_200_years performance_cherry_130_years performance_mechanics_old_oak \
        performance_garden_10_years load_time_200_year_pruned_oak \
        performance_history_oak
}

case "$mode" in
    rapide) rapide ;;
    mesures) mesures ;;
    commit) commit ;;
    complet) complet ;;
    *) echo "usage : scripts/test.sh rapide|commit|complet|mesures" >&2; exit 2 ;;
esac
step "terminé ($mode)"
