# Laitue — *Lactuca sativa* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/lactuca_sativa.ron` ; génome : `data/species/lactuca_sativa.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_lactuca_sativa.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Head ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 91 — [fao56_cycle] conv: semis d'avril de la FAO (1er avril), dans la plage [civam_sowing]
- densité (plantes/m²) : 11.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (30 x 30 cm)
- base de développement (°C) : 3.5 — [stics_tdmin]
- plafond de développement (°C) : 30.0 — [stics_tdmax]
- levée → couvert complet (°C·j) : 356.0 — [stics_lev_lax]
- levée → floraison (°C·j) : 0.0 — pas de floraison dans le cycle récolté
- levée → organe récolté (°C·j) : 0.0 — organe récolté : la plante entière, depuis la levée
- organe récolté → récolte (°C·j) : 696.4 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)
- somme de germination (°C·j de sol) : 54.9 — calib : levée en 3 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.0 — [fao56_kc_mid]
- fraction p (FAO-56) : 0.3 — [fao56_depletion_p]
- profondeur racinaire (m) : 0.4 — [fao56_root_depth] conv: milieu de 0,3-0,5 m
- hauteur (m) : 0.3 — [fao56_height]
- indice de récolte maximal : 1.0 — la tête entière est récoltée (estimé)
- efficience (g/m²/j) : 63.102 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)
- début du gel (°C) : 0.0 — estimé : début des dégâts 1 °C au-dessus de t10
- gel létal (°C) : -5.0 — [stics_tletale]

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 54.9 — calib : levée en 3 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- `stdrpmat` = 696.4 — calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib)

## Banc

Verdicts (5 graines) : 5 conforme, 15 indicatif, 4 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
