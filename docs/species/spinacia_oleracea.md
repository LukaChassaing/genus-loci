# Épinard — *Spinacia oleracea* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/spinacia_oleracea.ron` ; génome : `data/species/spinacia_oleracea.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_spinacia_oleracea.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Leaves ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 60 — [civam_sowing] conv: 1er mars, dans la plage février-avril
- densité (plantes/m²) : 30.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 1.7 — proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min]
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 465.8 — estimé : 60 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pas de floraison dans le cycle récolté
- levée → organe récolté (°C·j) : 0.0 — plante entière récoltée
- organe récolté → récolte (°C·j) : 768.1 — calib : cycle du semis à la récolte calé sur [civam_harvest] (90 j, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 109.8 — calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.0 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.2 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.4 — [fao56_root_depth] conv: milieu de 0,3-0,5 m
- hauteur (m) : 0.3 — [fao56_height]
- indice de récolte maximal : 1.0 — rosette entière récoltée (estimé)
- efficience (g/m²/j) : 63.102 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 109.8 — calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 768.1 — calib : cycle du semis à la récolte calé sur [civam_harvest] (90 j, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 5 conforme, 1 limite, 1 hors plage, 9 indicatif, 1 non comparable, 2 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
