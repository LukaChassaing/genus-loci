# Tomate — *Solanum lycopersicum* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/solanum_lycopersicum.ron` ; génome : `data/species/solanum_lycopersicum.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_solanum_lycopersicum.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Fruit ; cycle annuel.
Tomate indéterminée de plein champ, tuteurée.

## Traits clés du génome

- jour de semis ou de plantation : 121 — [frwiki_transplanting] et [civam_transplanting] conv: plantation au 1er mai
- planté (plants) : true — [frwiki_transplanting]
- densité (plantes/m²) : 2.5 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (80 x 50 cm)
- base de développement (°C) : 10.0 — [stics_tdmin]
- plafond de développement (°C) : 30.0 — [stics_tdmax]
- levée → couvert complet (°C·j) : 538.6 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 270.0 — [stics_lev_flo]
- levée → organe récolté (°C·j) : 300.0 — [stics_lev_flo] (stlevdrp 300)
- organe récolté → récolte (°C·j) : 771.7 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 80.0 — calib : levée en 8 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.15 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.4 — [fao56_depletion_p]
- profondeur racinaire (m) : 1.1 — [fao56_root_depth] conv: milieu de 0.7-1.5 m
- hauteur (m) : 1.5 — [fao56_kc_mid_staked] (tuteurs de 1,5-2 m ; la FAO donne 0,6 m sans tuteur [fao56_height])
- indice de récolte maximal : 0.7 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 220.82 — calib : rendement [frwiki_yield_south_europe] (outil calage.py)
- croissance d'un fruit (°C·j) : 655.0 — [stics_dureefruit]
- masse d'un fruit (g) : 100.0 — estimé : tomate ronde moyenne (aucune masse lue)
- début du gel (°C) : 0.0 — [stics_frost_veg] (tdebgel)
- gel létal (°C) : -5.0 — [stics_tletale]

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 80.0 — calib : levée en 8 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 771.7 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 220.82 — calib : rendement [frwiki_yield_south_europe] (outil calage.py)

## Banc

Verdicts (5 graines) : 10 conforme, 1 hors plage, 14 indicatif, 2 non comparable, 3 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
