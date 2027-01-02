class_name PaperSheet
extends NinePatchRect
## Une feuille de papier ébarbé (kit papier, PaperKit) : l'image papier.png étirée en 9-slice, et `body`, la colonne du
## contenu, posée à INSET des quatre côtés (la zone ébarbée et ses coins, plus un écart). Les blocs de `body` sont à
## UiStyle.SP_L les uns des autres.

const PAPER: String = "papier.png"
## Marges du 9-slice (les coins ébarbés, environ 60 px, ne s'étirent pas) et retrait du contenu : le papier est plein
## à 36 px du bord au plus, son bourrelet peint va jusqu'à 55 px (papier.png, LISEZMOI).
const PATCH: int = 64
const INSET: int = 64

var body: VBoxContainer


func _init() -> void:
	name = "Feuille"
	texture = PaperKit.tex(PAPER)
	for side: int in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		set_patch_margin(side, PATCH)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, INSET)
	add_child(m)
	body = VBoxContainer.new()
	body.name = "Contenu"
	body.add_theme_constant_override("separation", UiStyle.SP_L)
	m.add_child(body)


## Vide le contenu.
func clear() -> void:
	for c: Node in body.get_children():
		body.remove_child(c)
		c.queue_free()


## Un espace qui pousse la suite en bas de la feuille (l'action d'un panneau).
func push_down() -> void:
	var gap: Control = Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(gap)
