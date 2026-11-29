# Framboisier — *Rubus idaeus* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/rubus_idaeus.ron` ; génome : `data/species/rubus_idaeus.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_rubus_idaeus.webp`.

## Modèle

Modèle par bourgeons et genet multicaule de l'arc fleurs, forme G. tiges bisannuelles (cannes). Forme G : tiges bisannuelles ; non remontant : fruits sur les tiges de 2e année (floricanes) [enwiki_fruiting_canes].

## Traits clés du génome

- limite hydraulique (m) : 2.0 — calib : hauteur 1,5 m [fao56_height] (catégorie FAO « Berries (bushes) »)
- tiges du genet : 12 — estimé
- drageons ou stolons par an : 0.5 — estimé : drageonnant (non chiffré, especes.md)
- durée de vie d'une tige (ans) : 2.0 — tiges bisannuelles [enwiki_fruiting_canes]
- gel des fleurs (°C) : -2.5 — proxy
- floraison (°C·j) : 600.0 — estimé

## Valeurs calées (ne comptent pas comme tests au banc)

- `hydraulic_path_max_m` = 2.0 — calib : hauteur 1,5 m [fao56_height] (catégorie FAO « Berries (bushes) »)

## Banc

Verdicts (5 graines) : 2 conforme, 1 hors plage, 1 indicatif, 6 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
