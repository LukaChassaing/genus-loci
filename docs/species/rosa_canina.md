# Églantier — *Rosa canina L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_canina.ron` ; génome : `data/species/rosa_canina.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_canina.webp`.

## Forme
Forme A : arbuste multicaule basitone ; pousses de la base > 2 m la 1re année [`dewiki_shoot_first_year`] ; drageons et stolons [`dewiki_clonal`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 181] (jours de l'année) [`if_flowering, dewiki_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 2.0-3.0 m [`dewiki_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Corymbe [`pladias_inflorescence`] ; fleurs par corymbe non publiées (estimé).
- Fleur : 3,5-4,5 cm [`dewiki_flower_diameter`]. Couleur : Rose pâle [`if_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
