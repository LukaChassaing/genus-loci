# Sauge d'Autriche — *Salvia austriaca Jacq.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_austriaca.ron` ; génome : `data/species/salvia_austriaca.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_austriaca.webp`.

## Forme
Forme C : hémicryptophyte vivace [`pladias_life_form`] à rosette plaquée au sol [`dewiki_rosette`] ; hampe de 60-80 cm [`dewiki_height`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [121, 181] (jours de l'année) [`pladias_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.6-0.8 m [`dewiki_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Pseudo-épi de verticillastres [`pladias_inflorescence`] sur 20-25 cm [`enwiki_inflorescence_length`] ; fleurs par verticille estimées.
- Fleur : Corolle de 15-20 mm [`dewiki_corolla`]. Couleur : Blanc jaunâtre [`pladias_flower_colour, dewiki_corolla`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
