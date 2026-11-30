# Panais — *Pastinaca sativa* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/pastinaca_sativa.ron` ; génome : `data/species/pastinaca_sativa.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_pastinaca_sativa.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme I. organe de réserve souterrain ; organe récolté : Root ; cycle bisannuel (récolté la 1re année).

## Traits clés du génome

- jour de semis ou de plantation : 75 — [civam_sowing] conv: mi-mars, dans les plages [civam_sowing] et [frwiki_sowing]
- densité (plantes/m²) : 25.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 1.7 — proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min]
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 624.5 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pas de floraison la 1re année
- levée → organe récolté (°C·j) : 374.7 — estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé)
- organe récolté → récolte (°C·j) : 866.5 — calib : cycle du semis à la récolte calé sur [frwiki_sowing] (120 j, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 232.4 — calib : levée en 14 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.05 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.4 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.75 — [fao56_root_depth] conv: milieu de 0.5-1.0 m
- hauteur (m) : 0.4 — [fao56_height]
- indice de récolte maximal : 0.75 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 109.88 — calib : rendement [dewiki_yield] (outil calage.py)

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 232.4 — calib : levée en 14 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 866.5 — calib : cycle du semis à la récolte calé sur [frwiki_sowing] (120 j, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 109.88 — calib : rendement [dewiki_yield] (outil calage.py)

## Banc

Verdicts (5 graines) : 7 conforme, 1 limite, 1 hors plage, 9 indicatif, 3 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
