# Rosier rouillé — *Rosa rubiginosa L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_rubiginosa.ron` ; génome : `data/species/rosa_rubiginosa.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_rubiginosa.webp`.

## Forme
Forme A : arbuste dense de 1-3 m [`dewiki_height`], 2-3 m [`enwiki_height`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 212] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 1.5-3.0 m [`dewiki_height, enwiki_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Corymbe [`pladias_inflorescence`] de 2 à 7 fleurs [`enwiki_flowers_per_cluster`].
- Fleur : 3-5 cm [`dewiki_flower_diameter`], 1,8-3 cm [`enwiki_flower_diameter`] : valeur commune aux deux. Couleur : Rose vif [`if_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
