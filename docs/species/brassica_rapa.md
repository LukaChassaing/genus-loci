# Navet — *Brassica rapa* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/brassica_rapa.ron` ; génome : `data/species/brassica_rapa.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_brassica_rapa.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme I. organe de réserve souterrain ; organe récolté : Root ; cycle bisannuel (récolté la 1re année).
Groupe Rapifera (navet).

## Traits clés du génome

- jour de semis ou de plantation : 91 — estimé : semis de printemps (aucune date française lue pour le navet)
- densité (plantes/m²) : 25.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 4.4 — proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min]
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 324.2 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pas de floraison la 1re année
- levée → organe récolté (°C·j) : 194.5 — estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé)
- organe récolté → récolte (°C·j) : 447.7 — calib : cycle du semis à la récolte calé sur [dewiki_sowing_to_harvest] (75 j, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 31.2 — calib : levée en 2 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.1 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.5 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.75 — [fao56_root_depth] conv: milieu de 0.5-1.0 m
- hauteur (m) : 0.6 — [fao56_height]
- indice de récolte maximal : 0.6 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 95.007 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 31.2 — calib : levée en 2 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 447.7 — calib : cycle du semis à la récolte calé sur [dewiki_sowing_to_harvest] (75 j, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 3 conforme, 8 indicatif, 2 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
