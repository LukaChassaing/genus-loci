# Myrtille arbustive — *Vaccinium corymbosum* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/vaccinium_corymbosum.ron` ; génome : `data/species/vaccinium_corymbosum.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_vaccinium_corymbosum.webp`.

## Modèle

Modèle par bourgeons et genet multicaule de l'arc fleurs, forme A. arbuste multicaule basitone. Forme A : arbuste multicaule de sol acide (pH 4,5-5,5 [enwiki_soil_ph]) : il dépérit en sol calcaire.

## Traits clés du génome

- limite hydraulique (m) : 2.0 — calib : hauteur 1,5 m [fao56_height]
- tiges du genet : 8 — estimé
- drageons ou stolons par an : 0.0 — estimé
- durée de vie d'une tige (ans) : 8.0 — estimé
- gel des fleurs (°C) : -2.5 — proxy
- floraison (°C·j) : 700.0 — proxy

## Valeurs calées (ne comptent pas comme tests au banc)

- `hydraulic_path_max_m` = 2.0 — calib : hauteur 1,5 m [fao56_height]

## Banc

Verdicts (5 graines) : 1 conforme, 1 limite, 1 indicatif, 7 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
