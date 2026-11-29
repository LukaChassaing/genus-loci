# Romarin — *Salvia rosmarinus Spenn.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_rosmarinus.ron` ; génome : `data/species/salvia_rosmarinus.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_rosmarinus.webp`.

## Forme
Nanophanérophyte [`if_life_form`] persistant de 50-150 cm [`if_height`] ; feuilles linéaires révolutées [`if_leaf_length`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [60, 120] (jours de l'année) [`dewiki_flowering_main`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.5-1.5 m [`if_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Grappes courtes axillaires de 5-10 fleurs [`if_flowers_per_cluster`] sur le bois de l'année précédente (estimé).
- Fleur : Corolle d'environ 1 cm [`if_corolla`]. Couleur : Bleu clair [`if_corolla`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
