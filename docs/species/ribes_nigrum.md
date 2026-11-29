# Cassissier — *Ribes nigrum* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/ribes_nigrum.ron` ; génome : `data/species/ribes_nigrum.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_ribes_nigrum.webp`.

## Modèle

Modèle par bourgeons et genet multicaule de l'arc fleurs, forme A. arbuste multicaule basitone. Forme A : arbuste multicaule à feuilles aromatiques.

## Traits clés du génome

- limite hydraulique (m) : 2.0 — calib : hauteur 1,5 m [fao56_height]
- tiges du genet : 10 — estimé
- drageons ou stolons par an : 0.0 — ne drageonne pas (estimé)
- durée de vie d'une tige (ans) : 6.0 — estimé : renouvellement des vieilles tiges
- gel des fleurs (°C) : -1.9 — [enwiki_flower_frost]
- floraison (°C·j) : 250.0 — estimé : floraison précoce (avril)

## Valeurs calées (ne comptent pas comme tests au banc)

- `hydraulic_path_max_m` = 2.0 — calib : hauteur 1,5 m [fao56_height]

## Banc

Verdicts (5 graines) : 1 conforme, 1 limite, 3 indicatif, 5 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
