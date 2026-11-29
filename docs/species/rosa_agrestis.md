# Rosier des haies — *Rosa agrestis Savi* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_agrestis.ron` ; génome : `data/species/rosa_agrestis.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_agrestis.webp`.

## Forme
Forme A : plus de 2 m [`dewiki_height`], jusqu'à 3 m [`eswiki_height`] ; 1-1,5 m en Tchéquie [`pladias_height`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 212] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 1.0-2.5 m [`pladias_height, dewiki_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Corymbe [`pladias_inflorescence`] ; nombre de fleurs estimé.
- Fleur : 2-4 cm [`frwiki_flower_diameter`]. Couleur : Blanc rosé ou blanc [`if_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
