# Betterave potagère — *Beta vulgaris* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/beta_vulgaris.ron` ; génome : `data/species/beta_vulgaris.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_beta_vulgaris.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme I. organe de réserve souterrain ; organe récolté : Root ; cycle bisannuel (récolté la 1re année).
Groupe Conditiva (betterave potagère) ; les seuils STICS sont ceux de la betterave sucrière (proxy déclaré).

## Traits clés du génome

- jour de semis ou de plantation : 105 — [fao56_cycle] conv: mi-avril (semis d'avril-mai de la FAO), dans la plage [civam_sowing]
- densité (plantes/m²) : 25.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (30 x 13 cm)
- base de développement (°C) : 3.0 — [stics_tdmin] (betterave sucrière, proxy)
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 344.4 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pas de floraison la 1re année
- levée → organe récolté (°C·j) : 206.7 — estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé)
- organe récolté → récolte (°C·j) : 476.0 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 93.6 — calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.05 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.5 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.8 — [fao56_root_depth] conv: milieu de 0.6-1.0 m
- hauteur (m) : 0.4 — [fao56_height]
- indice de récolte maximal : 0.6 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 95.007 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 93.6 — calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 476.0 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 5 conforme, 10 indicatif, 2 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
