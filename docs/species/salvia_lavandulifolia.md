# Sauge d'Espagne — *Salvia lavandulifolia Vahl* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_lavandulifolia.ron` ; génome : `data/species/salvia_lavandulifolia.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_lavandulifolia.webp`.

## Forme
Forme B : sous-arbrisseau [`dewiki_growth_form`] de 30-50 cm [`eswiki_height`] ; persistant, gris blanchâtre [`enwiki_leaf_habit`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [140, 181] (jours de l'année) [`enwiki_flowering_duration (fin du printemps, début de l'été : conversion par nous)`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.3-0.5 m [`eswiki_height, dewiki_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Verticillastres espacés de 6-8 fleurs [`dewiki_flowers_per_cluster`] ; nœuds et longueur estimés.
- Fleur : Corolle de 20-25 mm [`dewiki_corolla`]. Couleur : Bleu violet clair (especes.md ; [`dewiki_corolla`]).

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
