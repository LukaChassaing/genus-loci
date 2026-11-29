# Aubergine — *Solanum melongena* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/solanum_melongena.ron` ; génome : `data/species/solanum_melongena.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_solanum_melongena.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Fruit ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 152 — [civam_transplanting] conv: plantation au 1er juin ; minimale à 10 °C [frwiki_transplant_min_temp]
- planté (plants) : true — [civam_transplanting]
- densité (plantes/m²) : 2.5 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 10.0 — [frwiki_growth_temp_range] (plage de croissance dès 10-12 °C)
- plafond de développement (°C) : 30.0 — proxy : tomate
- levée → couvert complet (°C·j) : 489.7 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 270.0 — proxy : tomate [solanum_lycopersicum:stics_lev_flo]
- levée → organe récolté (°C·j) : 300.0 — proxy : tomate
- organe récolté → récolte (°C·j) : 674.6 — calib : cycle du semis à la récolte calé sur [civam_harvest] (121 j, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 35.2 — calib : levée en 8 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.05 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.45 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.95 — [fao56_root_depth] conv: milieu de 0.7-1.2 m
- hauteur (m) : 0.8 — [fao56_height]
- indice de récolte maximal : 0.6 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 92.2 — calib : rendement [frwiki_yield_france] (outil calage.py)
- croissance d'un fruit (°C·j) : 655.0 — proxy : tomate [solanum_lycopersicum:stics_dureefruit]
- masse d'un fruit (g) : 250.0 — estimé : aubergine moyenne (aucune masse lue)
- début du gel (°C) : 0.0 — proxy : tomate [solanum_lycopersicum:stics_frost_veg]
- gel létal (°C) : -5.0 — proxy : tomate [solanum_lycopersicum:stics_tletale]

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 35.2 — calib : levée en 8 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 674.6 — calib : cycle du semis à la récolte calé sur [civam_harvest] (121 j, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 92.2 — calib : rendement [frwiki_yield_france] (outil calage.py)

## Banc

Verdicts (5 graines) : 6 conforme, 8 indicatif, 5 non modélisé, 1 entrée d'absence.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
