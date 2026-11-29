# Rosier toujours vert — *Rosa sempervirens L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_sempervirens.ron` ; génome : `data/species/rosa_sempervirens.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_sempervirens.webp`.

## Forme
Forme E : buisson de 1,5 m [`enwiki_height_bush`], grimpant jusqu'à 3,5-5 m sur un support [`enwiki_height_climbing, eswiki_height`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [121, 181] (jours de l'année) [`eswiki_phenology (printemps : mai-juin, conversion par nous)`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 1.0-1.5 m [`enwiki_height_bush`] (`hydraulic_path_max_m` calé).
- Inflorescence : Seules ou par 2 à 9 [`eswiki_flowers_per_cluster`].
- Fleur : 3-5 cm [`frwiki_flower_diameter`]. Couleur : Blanches (especes.md ; [`frwiki_flower_diameter`]).

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
