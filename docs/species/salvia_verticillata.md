# Sauge verticillée — *Salvia verticillata L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_verticillata.ron` ; génome : `data/species/salvia_verticillata.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_verticillata.webp`.

## Forme
Forme C : hémicryptophyte vivace [`if_life_form`] de 30-60 cm [`if_height`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 273] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.3-0.6 m [`if_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Verticillastres très fournis de 15-30 fleurs [`if_flowers_per_cluster`], espacés (description lue) ; nœuds et longueur estimés.
- Fleur : Corolle de 10-15 mm [`if_corolla`]. Couleur : Violet clair [`if_corolla`] ; rose, violet [`pladias_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
