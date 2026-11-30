# Concombre — *Cucumis sativus* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/cucumis_sativus.ron` ; génome : `data/species/cucumis_sativus.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_cucumis_sativus.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme H. liane ou grimpante à vrilles ; organe récolté : Fruit ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 152 — [civam_transplanting] conv: plantation au 1er juin (FAO : juin-août)
- planté (plants) : true — [civam_transplanting]
- densité (plantes/m²) : 2.5 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 10.0 — proxy : courgette (tomate)
- plafond de développement (°C) : 32.0 — estimé
- levée → couvert complet (°C·j) : 393.6 — estimé : 45 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 262.4 — estimé : début du remplissage de l'floraison, part du cycle (30 % du cycle calé)
- levée → organe récolté (°C·j) : 279.9 — estimé : début du remplissage de l'organe récolté, part du cycle (32 % du cycle calé)
- organe récolté → récolte (°C·j) : 591.5 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 26.4 — calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.0 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.5 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.95 — [fao56_root_depth] conv: milieu de 0.7-1.2 m
- hauteur (m) : 1.5 — estimé : palissé (la FAO donne 0,3 m au sol [fao56_height])
- indice de récolte maximal : 0.6 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 64.54 — calib : rendement [dewiki_yield_usa_2023] (outil calage.py)
- croissance d'un fruit (°C·j) : 150.0 — estimé : concombre cueilli vert (aucune durée lue)
- masse d'un fruit (g) : 300.0 — estimé : concombre de 25 cm
- début du gel (°C) : 0.0 — proxy : tomate [solanum_lycopersicum:stics_frost_veg]
- gel létal (°C) : -5.0 — proxy : tomate [solanum_lycopersicum:stics_tletale]

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 26.4 — calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 591.5 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 64.54 — calib : rendement [dewiki_yield_usa_2023] (outil calage.py)

## Banc

Verdicts (5 graines) : 4 conforme, 9 indicatif, 1 non comparable, 2 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
