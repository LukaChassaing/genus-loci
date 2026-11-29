# Rosier de mai — *Rosa majalis Herrm.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_majalis.ron` ; génome : `data/species/rosa_majalis.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_majalis.webp`.

## Forme
Forme A en colonies denses : 1-1,5 m, jusqu'à 2 m [`if_height`] ; stolons [`dewiki_clonal`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [121, 212] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 1.0-1.5 m [`if_height, pladias_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Fleurs solitaires [`pladias_inflorescence, if_flower_diameter`].
- Fleur : 3-4 cm [`if_flower_diameter`], environ 5 cm [`dewiki_flower_diameter`]. Couleur : Rose [`pladias_flower_colour`] ; rose vif (especes.md) ; teinte estimée.

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
