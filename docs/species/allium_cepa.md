# Oignon — *Allium cepa* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/allium_cepa.ron` ; génome : `data/species/allium_cepa.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_allium_cepa.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme I. organe de réserve souterrain ; organe récolté : Bulb ; cycle bisannuel (récolté la 1re année).
Type de jours longs (oignons européens) : bulbaison après 14 h de jour [enwiki_long_day].

## Traits clés du génome

- jour de semis ou de plantation : 91 — [fao56_cycle] conv: semis d'avril de la FAO, dans les plages [dewiki_sowing] et [civam_sowing]
- densité (plantes/m²) : 40.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (25 x 10 cm)
- base de développement (°C) : 1.7 — proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min]
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 1140.0 — estimé : 55 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pas de floraison la 1re année
- levée → organe récolté (°C·j) : 1276.0 — calib : bulbaison 12-18 semaines après le semis [enwiki_bulbing_weeks] (milieu, 105 j ; outil crop_calib)
- organe récolté → récolte (°C·j) : 789.9 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 91.5 — calib : levée en 5 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.05 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.3 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.45 — [fao56_root_depth] conv: milieu de 0.3-0.6 m
- hauteur (m) : 0.4 — [fao56_height]
- indice de récolte maximal : 0.8 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 107.99 — calib : rendement [frwiki_yield_france_2017] (outil calage.py)
- seuil de jour (h) : Some(14.0) — [enwiki_long_day]

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 91.5 — calib : levée en 5 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stlevdrp` = 1276.0 — calib : bulbaison 12-18 semaines après le semis [enwiki_bulbing_weeks] (milieu, 105 j ; outil crop_calib)
- `stdrpmat` = 789.9 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 107.99 — calib : rendement [frwiki_yield_france_2017] (outil calage.py)

## Banc

Verdicts (5 graines) : 8 conforme, 11 indicatif, 2 non comparable, 2 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
