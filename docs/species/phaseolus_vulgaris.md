# Haricot — *Phaseolus vulgaris* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/phaseolus_vulgaris.ron` ; génome : `data/species/phaseolus_vulgaris.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_phaseolus_vulgaris.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Pod ; cycle annuel.
Haricot vert nain par défaut ; port volubile si 30 °C au stade de la première feuille trifoliolée [frwiki_twining_trigger].

## Traits clés du génome

- jour de semis ou de plantation : 135 — [frwiki_sowing_temp] conv: mi-mai, dans la plage [civam_sowing]
- densité (plantes/m²) : 25.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 10.0 — estimé : base de développement des légumineuses de saison chaude (aucune valeur STICS lue)
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 186.4 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 167.8 — estimé : début du remplissage de l'floraison, part du cycle (45 % du cycle calé)
- levée → organe récolté (°C·j) : 205.1 — estimé : début du remplissage de l'organe récolté, part du cycle (55 % du cycle calé)
- organe récolté → récolte (°C·j) : 162.6 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 48.4 — calib : levée en 11 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.05 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.45 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.6 — [fao56_root_depth] conv: milieu de 0.5-0.7 m
- hauteur (m) : 0.4 — [fao56_height]
- indice de récolte maximal : 0.5 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 86.01 — calib : rendement [frwiki_yield_green_dwarf] (outil calage.py)
- début du gel (°C) : -1.0 — [frwiki_foliage_frost]
- gel létal (°C) : -5.0 — proxy : tomate
- besoin en azote (kg N/ha) : 150.0 — estimé : besoin plus faible que le pois (rendement plus faible) ; aucune valeur lue

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 48.4 — calib : levée en 11 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 162.6 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 86.01 — calib : rendement [frwiki_yield_green_dwarf] (outil calage.py)

## Banc

Verdicts (5 graines) : 6 conforme, 1 hors plage, 11 indicatif, 3 non comparable, 5 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
