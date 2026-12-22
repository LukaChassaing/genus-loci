class_name GreenhouseSpaces
extends RefCounted
## Les espaces de la grande serre du mode libre : une plante qui ne passerait pas l'hiver dehors y vit à l'abri.
## Chaque espace a ses consignes (dendro_core::Greenhouse : la nuit ne descend pas sous le chauffage, le jour ne
## monte pas au-dessus de l'aération, l'air garde son humidité ; pas de pluie, mais un arrosage automatique) et
## son tiers du panorama peint (godot/art/paysages/serre.jpg : orangerie à gauche, palmarium au centre, serre
## tropicale à droite).
##
## Les consignes sont des RÉGLAGES DE JEU, choisis pour couvrir les minimums de culture que donne le Larousse
## (« Min. 10 °C », « Min. 15-18 °C », « Min. 18 °C ») : l'orangerie est hors gel, le palmarium à 12 °C,
## la serre tropicale à 18 °C. Ce ne sont pas des mesures d'une serre réelle.

## L'arrosage automatique : chaque jour, le sol reçoit l'eau que la serre a fait évaporer (règle de jeu).
const IRRIGATION: float = 1.0

## [id, nom, chauffage (°C), aération (°C), humidité (0..1), tiers du panorama, ce qu'on y met]
const SPACES: Array = [
	["orangerie", "Orangerie", 5.0, 28.0, 0.60, 0, "hors gel : agrumes, oliviers, plantes méditerranéennes"],
	["palmarium", "Palmarium", 12.0, 30.0, 0.70, 1, "sous la coupole : palmiers, figuiers, eucalyptus"],
	["tropicale", "Serre tropicale", 18.0, 32.0, 0.85, 2, "chaude et humide : plantes qui demandent 18 °C la nuit"],
]


## L'espace dont les consignes sont celles-ci (une sauvegarde rechargée), ou -1 (plein air, ou des consignes
## venues d'ailleurs).
static func index_of(gh: PackedFloat32Array) -> int:
	if gh.size() < 3:
		return -1
	for i: int in SPACES.size():
		if absf(float(SPACES[i][2]) - gh[0]) < 0.01 and absf(float(SPACES[i][3]) - gh[1]) < 0.01:
			return i
	return -1


static func label(i: int) -> String:
	if i < 0 or i >= SPACES.size():
		return "Plein air"
	return "%s (%d °C la nuit au moins)" % [String(SPACES[i][1]), int(SPACES[i][2])]
