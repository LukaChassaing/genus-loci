# Ail — *Allium sativum* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/allium_sativum.ron` ; génome : `data/species/allium_sativum.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_allium_sativum.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme I. organe de réserve souterrain ; organe récolté : Bulb ; cycle annuel.
Multiplication par caïeux : plantés comme des plants (la germination n'est pas simulée).

## Traits clés du génome

- jour de semis ou de plantation : 305 — [civam_sowing] conv: 1er novembre, dans la plage octobre-novembre
- planté (plants) : true — caïeux plantés : la levée n'est pas simulée (simplification)
- densité (plantes/m²) : 25.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (25 x 15 cm)
- base de développement (°C) : 1.7 — proxy : oignon [allium_cepa:harrington_germ_min]
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 880.3 — estimé : 55 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — hampe non simulée
- levée → organe récolté (°C·j) : 720.3 — estimé : début du remplissage de l'organe récolté, part du cycle (45 % du cycle calé)
- organe récolté → récolte (°C·j) : 877.1 — calib : cycle du semis à la récolte calé sur [civam_harvest] (210 j, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 91.5 — proxy : oignon
- Kc de mi-saison : 1.0 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.3 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.4 — [fao56_root_depth] conv: milieu de 0.3-0.5 m
- hauteur (m) : 0.3 — [fao56_height]
- indice de récolte maximal : 0.7 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 107.986 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)

## Valeurs calées (ne comptent pas comme tests au banc)

- `stdrpmat` = 877.1 — calib : cycle du semis à la récolte calé sur [civam_harvest] (210 j, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 2 conforme, 4 indicatif, 5 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
