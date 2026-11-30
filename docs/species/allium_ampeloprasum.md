# Poireau — *Allium ampeloprasum* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/allium_ampeloprasum.ron` ; génome : `data/species/allium_ampeloprasum.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_allium_ampeloprasum.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme I. organe de réserve souterrain ; organe récolté : Shank ; cycle bisannuel (récolté la 1re année).
Groupe Porrum (poireau) ; synonyme d'usage : Allium porrum L.

## Traits clés du génome

- jour de semis ou de plantation : 152 — [dewiki_transplanting] conv: plantation au 1er juin, dans les plages [civam_transplanting]
- planté (plants) : true — [dewiki_transplanting]
- densité (plantes/m²) : 25.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (rangs de 30 cm, 13 cm sur le rang)
- base de développement (°C) : 1.7 — proxy : seuil de germination de l'oignon [allium_cepa:harrington_germ_min], aucune valeur pour le poireau
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 1522.7 — estimé : 60 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pas de floraison la 1re année
- levée → organe récolté (°C·j) : 761.4 — estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé)
- organe récolté → récolte (°C·j) : 1765.7 — calib : cycle du semis à la récolte calé sur [frwiki_planting_to_harvest] (180 j, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 91.5 — proxy : oignon (calage sur [allium_cepa:harrington_emergence_20c])
- Kc de mi-saison : 1.05 — proxy : [allium_cepa:fao56_kc_mid]
- fraction p (FAO-56) : 0.3 — proxy : [allium_cepa:fao56_depletion_p]
- profondeur racinaire (m) : 0.45 — proxy : oignon [allium_cepa:fao56_root_depth] conv: milieu de 0,3-0,6 m
- hauteur (m) : 0.7 — [dewiki_height] conv: milieu de 60-80 cm
- indice de récolte maximal : 0.8 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 63.1 — calib : rendement [frwiki_yield_france_2017] (outil calage.py)

## Valeurs calées (ne comptent pas comme tests au banc)

- `stdrpmat` = 1765.7 — calib : cycle du semis à la récolte calé sur [frwiki_planting_to_harvest] (180 j, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 63.1 — calib : rendement [frwiki_yield_france_2017] (outil calage.py)

## Banc

Verdicts (5 graines) : 6 conforme, 2 indicatif, 1 non comparable, 3 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
