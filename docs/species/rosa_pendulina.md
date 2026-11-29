# Rosier des Alpes — *Rosa pendulina L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_pendulina.ron` ; génome : `data/species/rosa_pendulina.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_pendulina.webp`.

## Forme
Forme A : 0,5-2 m [`if_height`] ; peu d'aiguillons dans le haut [`enwiki_height`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 212] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.8-2.0 m [`if_height, pladias_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Fleurs solitaires [`pladias_inflorescence`].
- Fleur : Environ 4 cm [`if_flower_diameter`]. Couleur : Rouge carmin (especes.md) ; rose, rouge violacé [`pladias_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
