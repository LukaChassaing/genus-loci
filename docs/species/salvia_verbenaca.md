# Sauge fausse-verveine — *Salvia verbenaca L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_verbenaca.ron` ; génome : `data/species/salvia_verbenaca.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_verbenaca.webp`.

## Forme
Forme C : hémicryptophyte vivace [`if_life_form`] de 20-60 cm [`if_height`], à rosette.

## Traits clés du génome
- Floraison : pleine floraison visée dans [121, 243] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.2-0.6 m [`if_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Pseudoverticilles de 6-10 fleurs [`if_flowers_per_cluster`] ; nœuds et longueur estimés.
- Fleur : Petite corolle de 6-10 mm [`if_corolla`]. Couleur : Lilas (especes.md) ; violette, bleue [`pladias_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
