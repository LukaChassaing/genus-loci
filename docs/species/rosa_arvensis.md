# Rosier des champs — *Rosa arvensis Huds.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_arvensis.ron` ; génome : `data/species/rosa_arvensis.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_arvensis.webp`.

## Forme
Forme E : sarmenteux sans support ; 1 m au plus [`if_height`], rameaux couchés de plusieurs mètres qui s'enracinent [`dewiki_habit`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 212] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.5-1.0 m [`if_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Corymbe [`pladias_inflorescence`] ; nombre de fleurs estimé. Styles soudés en colonne [`if_styles`] : non dessinés.
- Fleur : 2,5-5 cm [`dewiki_flower_diameter`]. Couleur : Blanche [`pladias_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
