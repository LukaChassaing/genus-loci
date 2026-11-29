# Carotte — *Daucus carota* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/daucus_carota.ron` ; génome : `data/species/daucus_carota.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_daucus_carota.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme I. organe de réserve souterrain ; organe récolté : Root ; cycle bisannuel (récolté la 1re année).
Carotte cultivée (subsp. sativus).

## Traits clés du génome

- jour de semis ou de plantation : 75 — [fao56_cycle] conv: mi-mars (semis de février-mars de la FAO), dans la plage [civam_sowing]
- densité (plantes/m²) : 80.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (rangs de 25 cm, 5 cm sur le rang)
- base de développement (°C) : 4.4 — proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min]
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 757.9 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pas de floraison la 1re année
- levée → organe récolté (°C·j) : 454.7 — estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé)
- organe récolté → récolte (°C·j) : 1054.8 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 109.2 — calib : levée en 7 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.05 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.35 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.75 — [fao56_root_depth] conv: milieu de 0.5-1.0 m
- hauteur (m) : 0.3 — [fao56_height]
- indice de récolte maximal : 0.75 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 80.13 — calib : rendement [frwiki_yield_france_2017] (outil calage.py)

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 109.2 — calib : levée en 7 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 1054.8 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 80.13 — calib : rendement [frwiki_yield_france_2017] (outil calage.py)

## Banc

Verdicts (5 graines) : 6 conforme, 10 indicatif, 4 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
