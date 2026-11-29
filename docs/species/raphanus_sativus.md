# Radis — *Raphanus sativus* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/raphanus_sativus.ron` ; génome : `data/species/raphanus_sativus.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_raphanus_sativus.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme I. organe de réserve souterrain ; organe récolté : Root ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 75 — [fao56_cycle] conv: mi-mars (semis de mars-avril de la FAO), dans la plage [civam_sowing]
- densité (plantes/m²) : 100.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (rangs de 20 cm, 5 cm sur le rang)
- base de développement (°C) : 4.4 — proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min]
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 88.0 — estimé : 60 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — récolté avant la montée
- levée → organe récolté (°C·j) : 44.0 — estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé)
- organe récolté → récolte (°C·j) : 99.5 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 62.4 — calib : levée en 4 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 0.9 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.3 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.4 — [fao56_root_depth] conv: milieu de 0.3-0.5 m
- hauteur (m) : 0.3 — [fao56_height]
- indice de récolte maximal : 0.5 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 95.007 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 62.4 — calib : levée en 4 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 99.5 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 5 conforme, 1 hors plage, 9 indicatif, 1 non comparable, 3 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
