# Rosier des buissons — *Rosa corymbifera Borkh.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_corymbifera.ron` ; génome : `data/species/rosa_corymbifera.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_corymbifera.webp`.

## Forme
Forme A : 2-3 m [`dewiki_height`] ; folioles pubescentes dessous [`if_leaf`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 181] (jours de l'année) [`if_flowering, dewiki_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 2.0-3.0 m [`dewiki_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Corymbe (nom de l'espèce) ; nombre de fleurs estimé.
- Fleur : 4-5 cm [`dewiki_flower_diameter`]. Couleur : Rose pâle (description lue, conception §6.1) ; teinte estimée.

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
