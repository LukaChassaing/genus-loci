# Rosier velu — *Rosa villosa L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_villosa.ron` ; génome : `data/species/rosa_villosa.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_villosa.webp`.

## Forme
Forme A : 1,5-2 m, souvent à stolons [`dewiki_height, dewiki_clonal`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 181] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 1.5-2.0 m [`dewiki_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Corymbe [`pladias_inflorescence`] ; nombre de fleurs estimé.
- Fleur : Jusqu'à 5 cm [`dewiki_flower_diameter`], 4-5 cm [`frwiki_flower_diameter`]. Couleur : Rose [`pladias_flower_colour`] ; teinte estimée.

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
