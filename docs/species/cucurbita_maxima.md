# Potiron — *Cucurbita maxima* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/cucurbita_maxima.ron` ; génome : `data/species/cucurbita_maxima.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_cucurbita_maxima.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Fruit ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 152 — [fao56_cycle] conv: semis de juin de la FAO (1er juin) ; aucune date française lue
- densité (plantes/m²) : 0.5 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (2 m2 par pied)
- base de développement (°C) : 10.0 — proxy : courgette (tomate)
- plafond de développement (°C) : 32.0 — estimé
- levée → couvert complet (°C·j) : 333.2 — estimé : 45 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 259.2 — estimé : début du remplissage de l'floraison, part du cycle (35 % du cycle calé)
- levée → organe récolté (°C·j) : 281.4 — estimé : début du remplissage de l'organe récolté, part du cycle (38 % du cycle calé)
- organe récolté → récolte (°C·j) : 453.3 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 40.0 — estimé : proxy courgette
- Kc de mi-saison : 1.0 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.35 — [fao56_depletion_p]
- profondeur racinaire (m) : 1.25 — [fao56_root_depth] conv: milieu de 1.0-1.5 m
- hauteur (m) : 0.4 — [fao56_height]
- indice de récolte maximal : 0.6 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 125.854 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)
- croissance d'un fruit (°C·j) : 400.0 — estimé : fruit de garde mûri sur pied (aucune durée lue)
- masse d'un fruit (g) : 5000.0 — estimé : potiron de 5 kg, dans la plage « < 1 kg à > 200 kg » [frwiki_fruit_mass]
- début du gel (°C) : 0.0 — proxy : tomate [solanum_lycopersicum:stics_frost_veg]
- gel létal (°C) : -5.0 — proxy : tomate [solanum_lycopersicum:stics_tletale]

## Valeurs calées (ne comptent pas comme tests au banc)

- `stdrpmat` = 453.3 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 1 conforme, 1 limite, 7 indicatif, 2 non comparable, 3 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
