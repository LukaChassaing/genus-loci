# Sauge de Grèce — *Salvia fruticosa Mill.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_fruticosa.ron` ; génome : `data/species/salvia_fruticosa.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_fruticosa.webp`.

## Forme
Forme B : arbrisseau persistant de 0,6 m [`enwiki_height`], jusqu'à 2 m [`frwiki_height`] ; gèle en hiver froid [`dewiki_height_cultivated`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [60, 181] (jours de l'année) [`dewiki_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.6-0.75 m [`enwiki_height, dewiki_height_cultivated`] (`hydraulic_path_max_m` calé).
- Inflorescence : Verticillastres de 2-6 fleurs [`dewiki_flowers_per_cluster`], jusqu'à 30 cm [`dewiki_inflorescence_length`].
- Fleur : Corolle de 16-25 mm [`dewiki_corolla`], environ 1,3 cm [`enwiki_corolla`] : valeur entre les deux. Couleur : Bleu violet à rose (especes.md ; [`dewiki_corolla`]).

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
