# Sauge d'Éthiopie — *Salvia aethiopis L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_aethiopis.ron` ; génome : `data/species/salvia_aethiopis.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_aethiopis.webp`.

## Forme
Forme D : vivace monocarpique [`pladias_growth_form`] ; bisannuelle ou pluriannuelle polycarpique selon [`dewiki_life_cycle`] : divergence, Pladias retenu.

## Traits clés du génome
- Floraison : pleine floraison visée dans [121, 181] (jours de l'année) [`pladias_flowering, itwiki_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.4-0.8 m [`pladias_height, dewiki_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Inflorescence en candélabre très ramifiée jusqu'à 45 cm [`dewiki_inflorescence_length`] ; fleurs par verticille estimées.
- Fleur : Fleur de 14-20 mm [`dewiki_flower_length`]. Couleur : Blanches [`pladias_flower_colour`].

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
