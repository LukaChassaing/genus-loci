# Sauge des prés — *Salvia pratensis L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_pratensis.ron` ; génome : `data/species/salvia_pratensis.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_pratensis.webp`.

## Forme
Forme C : hémicryptophyte vivace [`if_life_form`], polycarpique non clonale [`pladias_growth_form`] ; hampes de 30-60 cm [`if_height`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [121, 243] (jours de l'année) [`if_flowering, dewiki_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.3-0.6 m [`if_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Pseudo-épi [`pladias_inflorescence`] de 6-12 verticillastres [`dewiki_verticillasters`] de 4-6 fleurs [`enwiki_flowers_per_cluster`] sur 10-30 cm [`dewiki_inflorescence_length`].
- Fleur : Corolle de 2-2,5 cm [`if_corolla`]. Couleur : Bleu violacé [`if_corolla, pladias_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
