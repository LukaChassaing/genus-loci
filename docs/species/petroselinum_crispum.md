# Persil — *Petroselinum crispum* : fiche de traits pour le génome

Arc « fruits et légumes » (lot P8, 2026-11-29). Fiche botanique sourcée : `docs/potager/especes.md` ; références : `data/validation/petroselinum_crispum.ron` ; génome : `data/species/petroselinum_crispum.ron` (chaque valeur y porte sa provenance : entrée lue `[id]`, conversion, calibration, proxy ou estimé ; table : `docs/potager/valeurs.md`) ; illustration de fiche : `godot/art/potager/planche_petroselinum_crispum.webp`.

## Modèle

Modèle de couvert d'une planche (`crop.rs`), forme D. annuelle ou bisannuelle ; organe récolté : Leaves ; cycle bisannuel (récolté la 1re année).

## Traits clés du génome

- jour de semis ou de plantation : 91 — [civam_sowing] conv: 1er avril, début de la plage
- densité (plantes/m²) : 25.0 — estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue
- base de développement (°C) : 4.4 — proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min]
- plafond de développement (°C) : 30.0 — estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce
- levée → couvert complet (°C·j) : 420.0 — estimé : 60 % du cycle calé (indice foliaire maximal)
- levée → floraison (°C·j) : 0.0 — pas de floraison la 1re année
- levée → organe récolté (°C·j) : 0.0 — feuilles récoltées depuis la levée
- organe récolté → récolte (°C·j) : 700.0 — estimé : aucune durée de cycle lue (le persil se récolte toute l'année [civam_harvest])
- somme de germination (°C·j de sol) : 218.4 — calib : levée en 14 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours
- Kc de mi-saison : 1.0 — proxy : [lactuca_sativa:fao56_kc_mid]
- fraction p (FAO-56) : 0.3 — proxy : [lactuca_sativa:fao56_depletion_p]
- profondeur racinaire (m) : 0.4 — proxy : laitue [lactuca_sativa:fao56_root_depth]
- hauteur (m) : 0.3 — [dewiki_height] conv: bas de la plage 30-90 cm (hauteur des feuilles, la hampe monte plus haut)
- indice de récolte maximal : 0.8 — estimé : part des feuilles coupées
- efficience (g/m²/j) : 63.102 — proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)
- début du gel (°C) : -4.0 — estimé
- gel létal (°C) : -12.0 — estimé

## Valeurs calées (ne comptent pas comme tests au banc)

- `gdd` = 218.4 — calib : levée en 14 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours

## Banc

Verdicts (5 graines) : 4 conforme, 5 indicatif, 2 non modélisé.
Détail dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus » (arc potager).
