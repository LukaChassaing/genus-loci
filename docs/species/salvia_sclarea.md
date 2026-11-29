# Sauge sclarée — *Salvia sclarea L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_sclarea.ron` ; génome : `data/species/salvia_sclarea.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_sclarea.webp`.

## Forme
Forme D : hémicryptophyte monocarpique [`if_life_form`], bisannuelle [`itwiki_life_form`] ; hampe de 40-80 cm [`if_height`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 212] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.4-0.8 m [`if_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Pseudo-épi composé de verticillastres [`pladias_inflorescence`] de 4-6 fleurs [`if_flowers_per_cluster`] sur 15-40 cm [`dewiki_inflorescence_length`].
- Fleur : Corolle de 20-30 mm [`if_corolla`]. Couleur : Lèvre supérieure lilas, lèvre inférieure jaune blanchâtre [`if_corolla`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
