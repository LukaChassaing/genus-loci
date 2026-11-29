# Rosier de France — *Rosa gallica L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/rosa_gallica.ron` ; génome : `data/species/rosa_gallica.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_rosa_gallica.webp`.

## Forme
Forme A basse en colonies : 0,2-1 m [`if_height`] ; longs stolons souterrains [`dewiki_clonal`].

## Traits clés du génome
- Floraison : pleine floraison visée dans [152, 181] (jours de l'année) [`if_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.3-1.0 m [`if_height, pladias_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Fleurs solitaires [`pladias_inflorescence`], sur long pédoncule [`if_flower_diameter`].
- Fleur : 5-7 cm [`if_flower_diameter`]. Couleur : Rose à pourpre (especes.md ; rose [`pladias_flower_colour`]) ; teinte estimée.

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
