# Sauge officinale — *Salvia officinalis L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_officinalis.ron` ; génome : `data/species/salvia_officinalis.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_officinalis.webp`.

## Forme
Forme B : chaméphyte, sous-arbrisseau [`if_life_form, pladias_growth_form`] à tige ligneuse à la base [`if_woody_base`] ; persistant [`enwiki_leaf_habit`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [121, 212] (jours de l'année) [`if_flowering, dewiki_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.4-0.8 m [`if_height, pladias_height, dewiki_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Pseudo-épi de verticillastres [`pladias_inflorescence`] de 2-10 fleurs [`if_flowers_per_cluster`] ; nœuds et longueur estimés.
- Fleur : Corolle de 17-25 mm [`if_corolla`]. Couleur : Bleu violacé [`if_corolla`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
