# Courgette — *Cucurbita pepo* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/cucurbita_pepo.ron` ; génome : `data/species/cucurbita_pepo.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_cucurbita_pepo.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Fruit ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 120 — [frwiki_sowing] conv: fin avril, dernier jour de la plage (la FAO sème en mai-juin [fao56_cycle])
- densité (plantes/m²) : 1.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (1 m2 par pied)
- base de développement (°C) : 10.0 — proxy : tomate [solanum_lycopersicum:stics_tdmin] (plante de saison chaude ; aucun seuil lu pour les cucurbitacées)
- plafond de développement (°C) : 32.0 — estimé
- levée → couvert complet (°C·j) : 124.5 — estimé : 45 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 83.0 — estimé : début du remplissage de l'floraison, part du cycle (30 % du cycle calé)
- levée → organe récolté (°C·j) : 88.5 — estimé : début du remplissage de l'organe récolté, part du cycle (32 % du cycle calé)
- organe récolté → récolte (°C·j) : 183.0 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 40.0 — estimé : aucune durée de levée lue (proxy de l'ordre du concombre)
- Kc de mi-saison : 0.95 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.5 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.8 — [fao56_root_depth] conv: milieu de 0.6-1.0 m
- hauteur (m) : 0.3 — [fao56_height]
- indice de récolte maximal : 0.6 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 125.854 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)
- croissance d'un fruit (°C·j) : 100.0 — estimé : courgette cueillie jeune, une semaine après la floraison (aucune durée lue)
- masse d'un fruit (g) : 250.0 — estimé : courgette cueillie à 20 cm
- début du gel (°C) : 0.0 — proxy : tomate [solanum_lycopersicum:stics_frost_veg]
- gel létal (°C) : -5.0 — proxy : tomate [solanum_lycopersicum:stics_tletale]

## Valeurs calées (ne comptent pas comme tests au banc)

- `stdrpmat` = 183.0 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 3 conforme, 7 indicatif, 2 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
