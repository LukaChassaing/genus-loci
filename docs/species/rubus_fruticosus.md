# Ronce — *Rubus fruticosus* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/rubus_fruticosus.ron` ; génome : `data/species/rubus_fruticosus.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_rubus_fruticosus.webp`.

## Modèle

Modèle par bourgeons et genet multicaule de l'arc fleurs, forme G. tiges bisannuelles (cannes). Agrégat de microespèces ; tiges bisannuelles [frwiki_cane_cycle] de 3-4 m, dressées puis arquées [frwiki_cane_length], qui marcottent [dewiki_clonal].

## Traits clés du génome

- limite hydraulique (m) : 2.8 — calib : tiges de 3-4 m [frwiki_cane_length]
- tiges du genet : 12 — estimé
- drageons ou stolons par an : 0.6 — estimé, de l'ordre de 3 drageons par m2 [frwiki_suckers]
- durée de vie d'une tige (ans) : 2.0 — tiges bisannuelles [frwiki_cane_cycle]
- gel des fleurs (°C) : -2.5 — proxy
- floraison (°C·j) : 750.0 — estimé

## Valeurs calées (ne comptent pas comme tests au banc)

- `hydraulic_path_max_m` = 2.8 — calib : tiges de 3-4 m [frwiki_cane_length]
- `self_support` = 0.15 — calib : tiges qui s'arquent au-delà de 1-2 m (cf. rosier des champs, arc fleurs)

## Banc

Verdicts (5 graines) : 2 conforme, 1 limite, 1 hors plage, 1 indicatif, 7 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
