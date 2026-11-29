# Poivron — *Capsicum annuum* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/capsicum_annuum.ron` ; génome : `data/species/capsicum_annuum.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_capsicum_annuum.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Fruit ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 152 — [civam_transplanting] conv: plantation au 1er juin
- planté (plants) : true — [civam_transplanting]
- densité (plantes/m²) : 3.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 10.0 — proxy : tomate [solanum_lycopersicum:stics_tdmin]
- plafond de développement (°C) : 30.0 — proxy : tomate
- levée → couvert complet (°C·j) : 499.8 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 270.0 — proxy : tomate [solanum_lycopersicum:stics_lev_flo]
- levée → organe récolté (°C·j) : 300.0 — proxy : tomate
- organe récolté → récolte (°C·j) : 694.8 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 52.8 — calib : levée en 12 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.05 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.3 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.75 — [fao56_root_depth] conv: milieu de 0.5-1.0 m
- hauteur (m) : 0.7 — [fao56_height]
- indice de récolte maximal : 0.6 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 125.854 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)
- croissance d'un fruit (°C·j) : 655.0 — proxy : tomate [solanum_lycopersicum:stics_dureefruit]
- masse d'un fruit (g) : 150.0 — estimé : poivron carré (aucune masse lue)
- début du gel (°C) : 0.0 — proxy : tomate [solanum_lycopersicum:stics_frost_veg]
- gel létal (°C) : -5.0 — proxy : tomate [solanum_lycopersicum:stics_tletale]

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 52.8 — calib : levée en 12 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 694.8 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 5 conforme, 9 indicatif, 3 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
