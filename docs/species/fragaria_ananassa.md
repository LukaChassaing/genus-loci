# Fraisier — *Fragaria × ananassa* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/fragaria_ananassa.ron` ; génome : `data/species/fragaria_ananassa.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_fragaria_ananassa.webp`.

## Modèle

Modèle par bourgeons et genet multicaule de l'arc fleurs, forme F. rosette stolonifère. Forme F : rosette pérenne qui se multiplie par stolons [bbch_stolons] ; plantes filles = genets clonaux (drageons sur stolon aérien).

## Traits clés du génome

- limite hydraulique (m) : 0.25 — calib : hauteur du couvert 0,2 m [fao56_height] (0,4 m dans STICS [stics_hautmax])
- tiges du genet : 6 — estimé : couronnes de la touffe
- drageons ou stolons par an : 4.0 — estimé : stolons par an [bbch_stolons] (aucun nombre lu)
- durée de vie d'une tige (ans) : 3.0 — estimé
- gel des fleurs (°C) : -2.0 — [stics_tgelflo] (10 % de dégâts)
- floraison (°C·j) : 250.0 — estimé

## Valeurs calées (ne comptent pas comme tests au banc)

- `internode_length_m` = 0.05 — calib : hauteur du couvert 0,2 m [fao56_height]
- `hydraulic_path_max_m` = 0.25 — calib : hauteur du couvert 0,2 m [fao56_height] (0,4 m dans STICS [stics_hautmax])
- `rosette_internode_factor` = 0.6 — calib : rosette (forme F) assez haute pour un couvert de 0,2 m [fao56_height] ; couronne persistante : la mort hivernale des feuilles n'est pas simulée, pour garder stolons et plantes filles (simplification)

## Banc

Verdicts (5 graines) : 3 conforme, 1 hors plage, 5 indicatif, 14 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
