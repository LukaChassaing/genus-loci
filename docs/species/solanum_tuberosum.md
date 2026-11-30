# Pomme de terre — *Solanum tuberosum* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/solanum_tuberosum.ron` ; génome : `data/species/solanum_tuberosum.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_solanum_tuberosum.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme I. organe de réserve souterrain ; organe récolté : Tuber ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 91 — [fao56_cycle] conv: plantation d'avril de la FAO (1er avril), dans la plage [civam_transplanting]
- densité (plantes/m²) : 4.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (75 x 33 cm)
- base de développement (°C) : 2.0 — [stics_tdmin]
- plafond de développement (°C) : 25.0 — [stics_tdmax]
- levée → couvert complet (°C·j) : 938.0 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — floraison non simulée
- levée → organe récolté (°C·j) : 450.0 — [stics_lev_drp]
- organe récolté → récolte (°C·j) : 1412.7 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 150.0 — estimé : levée des tubercules de semence (aucune durée lue)
- Kc de mi-saison : 1.15 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.35 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.5 — [fao56_root_depth] conv: milieu de 0.4-0.6 m
- hauteur (m) : 0.6 — [fao56_height]
- indice de récolte maximal : 0.85 — [stics_irmax]
- efficience (g/m²/j) : 58.35 — calib : rendement [dewiki_yield_germany] (outil calage.py)
- nuit maximale (°C) : Some(15.0) — [dewiki_tuber_night_temp]
- début du gel (°C) : 0.0 — proxy : tomate [solanum_lycopersicum:stics_frost_veg]
- gel létal (°C) : -5.0 — proxy : tomate [solanum_lycopersicum:stics_tletale]

## Valeurs calées (ne comptent pas comme tests au banc)

- `stdrpmat` = 1412.7 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 58.35 — calib : rendement [dewiki_yield_germany] (outil calage.py)

## Banc

Verdicts (5 graines) : 9 conforme, 1 hors plage, 15 indicatif, 4 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
