# Sauge glutineuse — *Salvia glutinosa L.* : fiche de traits pour le génome

Arc « fleurs, arbustes » (lot F8, 2026-11-29). Fiche botanique sourcée : `docs/fleurs/especes.md` ; références :
`data/validation/salvia_glutinosa.ron` ; génome : `data/species/salvia_glutinosa.ron` (chaque valeur y renvoie à l'identifiant d'une
entrée, ou est déclarée « calibration » ou « estimé », voir `docs/sources.md`, « Arc fleurs : valeurs calibrées et
estimées ») ; illustration de fiche : `godot/art/fleurs/planche_salvia_glutinosa.webp`.

## Forme
Forme C : hémicryptophyte vivace [`if_life_form`] de 40-100 cm [`if_height`], polycarpique [`pladias_growth_form`] ; plante d'ombre.

## Traits clés du génome
- Floraison : pleine floraison visée dans [182, 273] (jours de l'année) [`if_flowering, dewiki_flowering`] ; `bloom_gdd` calé à Rennes.
- Hauteur visée : 0.4-1.0 m [`if_height, pladias_height`] (`hydraulic_path_max_m` calé).
- Inflorescence : Pseudo-épi de verticillastres [`pladias_inflorescence`] ; peu de fleurs par verticille (estimé).
- Fleur : Corolle de 3-4,5 cm [`if_corolla`]. Couleur : Jaune [`pladias_flower_colour`] ; ponctuée de brun rouge (especes.md, non dessiné).

## Banc
Verdicts dans `docs/validation/report.md` ; écarts dans `docs/sources.md`, « Écarts connus ».
