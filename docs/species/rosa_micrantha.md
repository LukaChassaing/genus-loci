# Rosier à petites fleurs — *Rosa micrantha Borrer ex Sm.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_micrantha.ron` ; génome : `data/species/rosa_micrantha.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_micrantha.webp`.

## Forme
Forme A : 1-2,5 m [`pladias_height`], jusqu'à 1,5 m en Espagne [`eswiki_height`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 181] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 1.0-2.5 m [`pladias_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Par 2 à 4 [`eswiki_flowers_per_cluster`].
- Fleur : Jusqu'à 3 cm [`eswiki_flower_diameter`], 1-4 cm [`frwiki_flower_diameter`]. Couleur : Rose [`pladias_flower_colour`] ; teinte estimée.

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
