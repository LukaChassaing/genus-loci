# Chou cabus — *Brassica oleracea* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/brassica_oleracea.ron` ; génome : `data/species/brassica_oleracea.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_brassica_oleracea.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Head ; cycle bisannuel (récolté la 1re année).
Génome du groupe Capitata (chou cabus) : un génome par groupe de cultivars (décision du 2026-11-29) ; les autres groupes sont à faire.

## Traits clés du génome

- jour de semis ou de plantation : 121 — [civam_transplanting] conv: plantation au 1er mai, dans la plage mars-août
- planté (plants) : true — [civam_transplanting]
- densité (plantes/m²) : 2.8 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (60 x 60 cm)
- base de développement (°C) : 4.4 — proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min]
- plafond de développement (°C) : 24.0 — [enwiki_growth_temp] conv: borne haute de la meilleure croissance
- levée → couvert complet (°C·j) : 1143.5 — estimé : 55 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pas de floraison la 1re année
- levée → organe récolté (°C·j) : 935.6 — estimé : début du remplissage de l'organe récolté, part du cycle (45 % du cycle calé)
- organe récolté → récolte (°C·j) : 1135.3 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 93.6 — calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.05 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.45 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.65 — [fao56_root_depth] conv: milieu de 0,5-0,8 m
- hauteur (m) : 0.4 — [fao56_height]
- indice de récolte maximal : 0.6 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 63.102 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 93.6 — calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 1135.3 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 6 conforme, 1 limite, 10 indicatif, 4 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
