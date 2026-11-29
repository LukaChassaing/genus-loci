# Melon — *Cucumis melo* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/cucumis_melo.ron` ; génome : `data/species/cucumis_melo.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_cucumis_melo.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Fruit ; cycle annuel.
Rendement non calé : le rendement français [frwiki_yield_france_2024] vient surtout du Sud-Ouest et du Sud-Est ; en Bretagne, sans abri, la saison est trop courte (efficience proxy, écart consigné).

## Traits clés du génome

- jour de semis ou de plantation : 135 — [fao56_cycle] conv: plantation de mai de la FAO (mi-mai) ; aucune date française lue
- planté (plants) : true — estimé : planté (plants élevés sous abri)
- densité (plantes/m²) : 1.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 10.0 — proxy : courgette (tomate)
- plafond de développement (°C) : 32.0 — estimé
- levée → couvert complet (°C·j) : 425.8 — estimé : 45 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 331.2 — estimé : début du remplissage de l'floraison, part du cycle (35 % du cycle calé)
- levée → organe récolté (°C·j) : 359.6 — estimé : début du remplissage de l'organe récolté, part du cycle (38 % du cycle calé)
- organe récolté → récolte (°C·j) : 580.7 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 35.2 — calib : levée en 8 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.05 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.4 — [fao56_depletion_p]
- profondeur racinaire (m) : 1.15 — [fao56_root_depth] conv: milieu de 0.8-1.5 m
- hauteur (m) : 0.4 — [fao56_height]
- indice de récolte maximal : 0.6 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 125.854 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)
- croissance d'un fruit (°C·j) : 450.0 — estimé : du fruit noué au melon mûr (aucune durée lue)
- masse d'un fruit (g) : 1200.0 — estimé : melon charentais ; le melon d'hiver pèse 1,5-3 kg [dewiki_winter_melon_mass]
- début du gel (°C) : 0.0 — proxy : tomate [solanum_lycopersicum:stics_frost_veg]
- gel létal (°C) : -5.0 — proxy : tomate [solanum_lycopersicum:stics_tletale]

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 35.2 — calib : levée en 8 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 580.7 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 2 conforme, 9 indicatif, 1 non comparable, 2 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
