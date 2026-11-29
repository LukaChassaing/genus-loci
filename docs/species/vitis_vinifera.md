# Vigne — *Vitis vinifera* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/vitis_vinifera.ron` ; génome : `data/species/vitis_vinifera.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_vitis_vinifera.webp`.

## Modèle

Modèle par bourgeons et genet multicaule de l'arc fleurs, forme H. liane ou grimpante à vrilles. Forme H : liane à vrilles palissée (taille Guyot : un geste du joueur, pruning.rs) ; support = fil à 0,8 m (estimé).

## Traits clés du génome

- limite hydraulique (m) : 4.0 — calib : hauteur palissée 1,5-2 m [fao56_height]
- tiges du genet : 1 — un cep
- drageons ou stolons par an : 0.0 — estimé
- durée de vie d'une tige (ans) : 60.0 — estimé : le cep vit des décennies
- fil de palissage (m) : 0.8 — estimé : fil porteur d'une taille Guyot (aucune hauteur lue)
- gel des fleurs (°C) : -2.0 — [stics_frost_veg]
- floraison (°C·j) : 280.0 — [stics_lev_flo_cultivars] conv: milieu, base 10 °C

## Valeurs calées (ne comptent pas comme tests au banc)

- `hydraulic_path_max_m` = 4.0 — calib : hauteur palissée 1,5-2 m [fao56_height]

## Banc

Verdicts (5 graines) : 2 conforme, 2 limite, 1 hors plage, 1 indicatif, 1 non comparable, 13 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
