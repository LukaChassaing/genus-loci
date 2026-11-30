# Basilic — *Ocimum basilicum* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/ocimum_basilicum.ron` ; génome : `data/species/ocimum_basilicum.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_ocimum_basilicum.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Leaves ; cycle annuel.

## Traits clés du génome

- jour de semis ou de plantation : 146 — [frwiki_transplanting] conv: milieu de la plage 21-31 mai
- planté (plants) : true — [frwiki_transplanting]
- densité (plantes/m²) : 16.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (25 x 25 cm)
- base de développement (°C) : 12.0 — proxy : seuil de croissance [dewiki_growth_min]
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 300.0 — estimé : 60 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pincé avant floraison (non simulée)
- levée → organe récolté (°C·j) : 0.0 — feuilles récoltées
- organe récolté → récolte (°C·j) : 500.0 — estimé : aucune durée de cycle lue
- somme de germination (°C·j de sol) : 80.0 — estimé : aucune durée de levée lue
- Kc de mi-saison : 1.0 — proxy : [lactuca_sativa:fao56_kc_mid]
- fraction p (FAO-56) : 0.3 — proxy : [lactuca_sativa:fao56_depletion_p]
- profondeur racinaire (m) : 0.4 — proxy : laitue
- hauteur (m) : 0.4 — [frwiki_height] conv: milieu de 20-60 cm
- indice de récolte maximal : 0.6 — estimé
- efficience (g/m²/j) : 63.102 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)
- début du gel (°C) : 0.0 — proxy : tomate [solanum_lycopersicum:stics_frost_veg]
- gel létal (°C) : -5.0 — proxy : tomate [solanum_lycopersicum:stics_tletale]

## Banc

Verdicts (5 graines) : 7 conforme, 2 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
