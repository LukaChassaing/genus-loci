# Rosier glauque — *Rosa glauca Pourr.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_glauca.ron` ; génome : `data/species/rosa_glauca.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_glauca.webp`.

## Forme
Forme A : 1-3 m [`if_height`] ; feuillage glauque lavé de pourpre, rameaux pourpres [`if_leaf_colour`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 212] (jours de l'année) [`if_flowering, dewiki_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 1.5-2.5 m [`if_height, pladias_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Généralement par 3 [`if_flower_diameter`], 1 à 5 [`dewiki_flowers_per_cluster`].
- Fleur : 2-4 cm [`if_flower_diameter`]. Couleur : Rose vif (especes.md) ; rouge violacé [`pladias_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
