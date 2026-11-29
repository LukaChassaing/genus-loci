# Groseillier à maquereau — *Ribes uva-crispa* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/ribes_uva_crispa.ron` ; génome : `data/species/ribes_uva_crispa.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_ribes_uva_crispa.webp`.

## Modèle

Modèle par bourgeons et genet multicaule de l'arc fleurs, forme A. arbuste multicaule basitone. Forme A : arbuste multicaule épineux ; seulement 6 entrées de référence (especes.md).

## Traits clés du génome

- limite hydraulique (m) : 2.0 — calib : hauteur 1,5 m [fao56_height]
- tiges du genet : 10 — estimé
- drageons ou stolons par an : 0.0 — ne drageonne pas (estimé)
- durée de vie d'une tige (ans) : 6.0 — estimé : renouvellement des vieilles tiges
- gel des fleurs (°C) : -2.5 — proxy
- floraison (°C·j) : 250.0 — estimé : floraison précoce (avril)

## Valeurs calées (ne comptent pas comme tests au banc)

- `hydraulic_path_max_m` = 2.0 — calib : hauteur 1,5 m [fao56_height]

## Banc

Verdicts (5 graines) : 1 limite, 1 indicatif, 4 non modélisé, 1 entrée d'absence.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
