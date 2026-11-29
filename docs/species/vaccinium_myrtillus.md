# Myrtille — *Vaccinium myrtillus* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/vaccinium_myrtillus.ron` ; génome : `data/species/vaccinium_myrtillus.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_vaccinium_myrtillus.webp`.

## Modèle

Modèle par bourgeons et genet multicaule de l'arc fleurs, forme B. sous-arbrisseau. Forme B : sous-arbrisseau rhizomateux [dewiki_clonal] de sol très acide (Landolt R = 3) [dewiki_landolt_r].

## Traits clés du génome

- limite hydraulique (m) : 0.45 — calib : 10-60 cm [dewiki_height]
- tiges du genet : 14 — estimé
- drageons ou stolons par an : 0.8 — rhizomes traçants [dewiki_clonal] (taux estimé)
- durée de vie d'une tige (ans) : 6.0 — estimé
- gel des fleurs (°C) : -2.5 — proxy
- floraison (°C·j) : 200.0 — calib : floraison avril-mai [enwiki_flowering]

## Valeurs calées (ne comptent pas comme tests au banc)

- `hydraulic_path_max_m` = 0.45 — calib : 10-60 cm [dewiki_height]
- `bloom_gdd` = 200.0 — calib : floraison avril-mai [enwiki_flowering]
- `fruit_ripening_days` = 70.0 — calib : baies de juillet-septembre [dewiki_fruit]

## Banc

Verdicts (5 graines) : 6 conforme, 1 limite, 1 hors plage, 2 non modélisé, 1 non mesurable.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
