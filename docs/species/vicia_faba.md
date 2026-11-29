# Fève — *Vicia faba* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/vicia_faba.ron` ; génome : `data/species/vicia_faba.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_vicia_faba.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Pod ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 306 — [enwiki_sowing_italy] et [fao56_cycle_autumn] (semis de novembre)
- densité (plantes/m²) : 20.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 2.5 — proxy : germination dès 2-3 °C [dewiki_germination_min]
- plafond de développement (°C) : 25.0 — proxy : pois [lathyrus_oleraceus:stics_tdmax]
- levée → couvert complet (°C·j) : 461.3 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 507.4 — estimé : début du remplissage de l'floraison, part du cycle (55 % du cycle calé)
- levée → organe récolté (°C·j) : 599.7 — estimé : début du remplissage de l'organe récolté, part du cycle (65 % du cycle calé)
- organe récolté → récolte (°C·j) : 317.8 — calib : cycle du semis à la récolte calé sur [fao56_cycle_autumn] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 150.0 — estimé : aucune durée de levée lue
- Kc de mi-saison : 1.15 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.45 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.6 — [fao56_root_depth] conv: milieu de 0.5-0.7 m
- hauteur (m) : 0.8 — [fao56_height]
- indice de récolte maximal : 0.5 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 29.96 — calib : rendement [dewiki_seed_yield] (outil calage.py)
- début du gel (°C) : -4.0 — proxy : pois [lathyrus_oleraceus:frwiki_flower_frost], fève « bonne résistance au gel » [dewiki_vernalisation]
- gel létal (°C) : -15.0 — estimé
- besoin en azote (kg N/ha) : 250.0 — proxy : pois [lathyrus_oleraceus:frwiki_n_need]

## Valeurs calées (ne comptent pas comme tests au banc)

- `stdrpmat` = 317.8 — calib : cycle du semis à la récolte calé sur [fao56_cycle_autumn] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 29.96 — calib : rendement [dewiki_seed_yield] (outil calage.py)
- `residue_share` = 0.45 — calib : reliquat jusqu'à 125 kg N/ha [dewiki_n_residual] (borne haute)

## Banc

Verdicts (5 graines) : 6 conforme, 6 indicatif, 3 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
