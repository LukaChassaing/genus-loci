# Pois — *Lathyrus oleraceus* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/lathyrus_oleraceus.ron` ; génome : `data/species/lathyrus_oleraceus.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_lathyrus_oleraceus.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme H. liane ou grimpante à vrilles ; organe récolté : Pod ; cycle annuel.
Synonyme d'usage : Pisum sativum L. (FAO, STICS, BBCH).

## Traits clés du génome

- jour de semis ou de plantation : 121 — [fao56_cycle] conv: semis de mai de la FAO (1er mai), dans la plage [civam_sowing], sol à 10 °C au moins [enwiki_sowing_soil_temp]
- densité (plantes/m²) : 80.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 0.0 — [stics_tdmin]
- plafond de développement (°C) : 25.0 — [stics_tdmax]
- levée → couvert complet (°C·j) : 729.4 — estimé : 55 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 684.0 — [stics_lev_flo]
- levée → organe récolté (°C·j) : 780.0 — estimé : début du remplissage des graines 100 °C·j après la floraison
- organe récolté → récolte (°C·j) : 534.5 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 109.2 — calib : levée en 7 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.15 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.35 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.8 — [fao56_root_depth] conv: milieu de 0.6-1.0 m
- hauteur (m) : 0.5 — [fao56_height]
- indice de récolte maximal : 0.65 — [stics_irmax]
- efficience (g/m²/j) : 14.11 — calib : rendement [frwiki_yield_france_2006] (outil calage.py)
- début du gel (°C) : -3.5 — [frwiki_flower_frost]
- gel létal (°C) : -25.0 — [stics_tletale]
- besoin en azote (kg N/ha) : 250.0 — [frwiki_n_need]

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 109.2 — calib : levée en 7 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 534.5 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 14.11 — calib : rendement [frwiki_yield_france_2006] (outil calage.py)

## Banc

Verdicts (5 graines) : 7 conforme, 20 indicatif, 1 non comparable, 4 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
