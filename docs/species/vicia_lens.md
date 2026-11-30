# Lentille — *Vicia lens* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/vicia_lens.ron` ; génome : `data/species/vicia_lens.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_vicia_lens.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Pod ; cycle annuel.
Synonyme d'usage : Lens culinaris Medik.

## Traits clés du génome

- jour de semis ou de plantation : 91 — [fao56_cycle] conv: semis d'avril de la FAO
- densité (plantes/m²) : 150.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 0.0 — proxy : pois [lathyrus_oleraceus:stics_tdmin]
- plafond de développement (°C) : 25.0 — proxy : pois
- levée → couvert complet (°C·j) : 1090.6 — estimé : 50 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 1090.6 — estimé : début du remplissage de l'floraison, part du cycle (50 % du cycle calé)
- levée → organe récolté (°C·j) : 1308.7 — estimé : début du remplissage de l'organe récolté, part du cycle (60 % du cycle calé)
- organe récolté → récolte (°C·j) : 862.9 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 130.0 — proxy : pois (calage du pois)
- Kc de mi-saison : 1.1 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.5 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.7 — [fao56_root_depth] conv: milieu de 0.6-0.8 m
- hauteur (m) : 0.5 — [fao56_height]
- indice de récolte maximal : 0.4 — estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)
- efficience (g/m²/j) : 4.8 — calib : rendement [frwiki_yield] (outil calage.py)
- besoin en azote (kg N/ha) : 120.0 — estimé : proportionné au rendement, plus faible que le pois ; aucune valeur lue

## Valeurs calées (ne comptent pas comme tests au banc)

- `stdrpmat` = 862.9 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- `rue_equiv_g_m2_day` = 4.8 — calib : rendement [frwiki_yield] (outil calage.py)

## Banc

Verdicts (5 graines) : 1 conforme, 1 limite, 6 indicatif, 3 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
