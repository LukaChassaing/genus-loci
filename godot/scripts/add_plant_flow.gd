class_name AddPlantFlow
extends Control
## « + Ajouter une plante » (MyPlantsScreen) : posé sur la planche, il montre les quatre façons d'avoir une nouvelle
## plante en une pile de cartouches peints, puis le panneau de la façon choisie, sur un parchemin ancré à droite.
## - Semer une graine : la galerie (sans âge), puis le tirage de la graine autour de l'espèce (TreeSim.heredity_sample),
##   montré caractère par caractère, « Autre graine » pour retirer ; « Semer » plante au jour 0.
## - Planter un plant : la galerie avec l'âge (10, 40, 100 ans) ; la plante est l'espèce telle que décrite.
## - Croiser deux plantes : deux sélections, chacune dans sa couleur (pastille 1 prune, 2 bleu canard), prises dans
##   « Mes plantes » ou dans la bibliothèque (un plant de la fiche). Même espèce, et une plante sauvegardée doit être en
##   âge de fleurir (l'âge de première floraison de l'espèce, + 1 an : chaque pied varie de ± 1 an) ; la graine est tirée
##   autour de la moyenne des parents (TreeSim.heredity_cross, comme le labo de l'atelier).
## - Créer un OGM : on part d'une plante de « Mes plantes » (son génome) ou d'une espèce de la bibliothèque, l'éditeur de
##   génome s'ouvre à l'arrivée en 3D (main.gd, open_editor) ; la plante de départ ne change pas.
## Le croisement entre deux espèces d'un même genre n'existe pas encore dans le moteur (une espèce a ses propres
## caractères héréditaires) : le panneau le dit.

## La galerie à ouvrir, pour « graine », « plant » ou « ogm » (TitleScreen).
signal gallery_requested(purpose: String)
## Lance une plante : index de l'espèce, âge de départ (années), {breeding, origin, parents, open_editor}.
signal launch_requested(species: int, years: int, extra: Dictionary)
## Ouvre une plante sauvegardée (le parent trop jeune qu'il faut faire pousser).
signal open_requested(path: String)
signal closed

const ART: String = "res://art/mes_plantes/"
const WAYS: Array = [
	["graine", "Semer une graine", "Chaque graine est un peu différente."],
	["plant", "Planter un plant", "Conforme à l'espèce, déjà grand."],
	["croiser", "Croiser deux plantes", "Deux plantes de même espèce, à toi ou de la bibliothèque."],
	["ogm", "Créer un OGM", "Régler les gènes d'une plante."],
]
## Les deux sélections du croisement : une couleur chacune (pastille, bordure, fond des plantes choisies), et leur rôle.
const SLOT_COLORS: Array = [Color(0.55, 0.22, 0.45), Color(0.13, 0.40, 0.50)]
const SLOT_ROLES: Array = ["Mère", "Père"]
const SLOT_HINTS: Array = ["La mère porte la graine.", "Le père donne le pollen."]
## Un caractère plus près de l'espèce que ce seuil (écarts-types additifs) se lit « comme l'espèce ».
const SAME_Z: float = 0.25
## Caractères montrés dans un panneau (les plus marqués).
const SHOWN: int = 6
## Le vide transparent au-dessus et au-dessous du cartouche peint (56 px sur 400, cartouche_vierge.png).
const CART_EMPTY: float = 56.0 / 400.0
## Retrait du contenu dans le parchemin, le même des quatre côtés : la bordure peinte (36 px, parchemin.png) et la
## courbe des coins (62 px sur la diagonale), plus un écart.
const PANEL_INSET: int = 64

## Les plantes de « Mes plantes » (MyPlantsScreen.list_plants) et nom latin -> index de l'espèce.
var plants: Array = []
var state: String = ""
var way_buttons: Array[Button] = []
var stack: VBoxContainer
var panel: NinePatchRect
var body: VBoxContainer
var action_b: Button
var veil: ColorRect
## Graine : l'espèce, le tirage et sa graine.
var seed_species: int = -1
var seed_z: Dictionary = {}
var _seed_n: int = 0
## Croisement : les deux sélections (plantes de `plants` ou de la bibliothèque, library_plant), celle qui attend son
## choix (0, 1, -1 aucune : la graine attendue est montrée) et la source de la liste (« mes », « biblio »).
var cross_pick: Array = [{}, {}]
var _slot: int = -1
var cross_tab: String = "mes"
## OGM : l'onglet (« mes », « biblio ») et la plante de départ.
var ogm_tab: String = "mes"
var ogm_source: Dictionary = {}

var _reg: TreeSim
var _index_of: Dictionary = {}
var _common: PackedStringArray
var _id_of: Dictionary = {}
var _cartouche: Texture2D
var _parchment: Texture2D


func _init() -> void:
	name = "Ajouter_une_plante"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reg = TreeSim.new()
	var latin: PackedStringArray = _reg.get_species_names()
	var ids: PackedStringArray = _reg.get_species_ids()
	_common = _reg.get_species_common_names()
	for i: int in latin.size():
		_index_of[latin[i]] = i
		if i < ids.size():
			_id_of[latin[i]] = ids[i]
	_cartouche = _tex("cartouche_vierge.png")
	_parchment = _tex("parchemin.png")


static func _tex(file: String) -> Texture2D:
	var p: String = ART + file
	return load(p) as Texture2D if ResourceLoader.exists(p) else null


func _ready() -> void:
	veil = ColorRect.new()
	veil.name = "Voile"
	veil.color = Color(0.08, 0.05, 0.02, 0.22)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and state == "choix":
			close())
	add_child(veil)
	stack = VBoxContainer.new()
	stack.name = "Facons"
	add_child(stack)
	for w: Array in WAYS:
		var b: Button = _way_button(String(w[0]), String(w[1]), String(w[2]))
		stack.add_child(b)
		way_buttons.append(b)
	panel = NinePatchRect.new()
	panel.name = "Panneau"
	panel.texture = _parchment
	for side: int in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		panel.set_patch_margin(side, 130)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)
	if _parchment == null:
		var bg: Panel = Panel.new()
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var sb: StyleBoxFlat = UiStyle.box(UiStyle.P_BG.lightened(0.3), UiStyle.P_ACCENT, 3, 0, 0)
		sb.set_corner_radius_all(18)
		bg.add_theme_stylebox_override("panel", sb)
		panel.add_child(bg)
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, PANEL_INSET)
	panel.add_child(m)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", UiStyle.SP_L)
	m.add_child(body)
	visible = false
	resized.connect(_layout)


# ------------------------------------------------ ouverture ------------------------------------------------

## Ouvre la pile des quatre façons. `p_plants` : les plantes de « Mes plantes ».
func open(p_plants: Array) -> void:
	plants = p_plants
	visible = true
	_show_choice()
	stack.modulate.a = 0.0
	for k: int in way_buttons.size():
		var b: Button = way_buttons[k]
		b.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.tween_interval(0.05 * k)
		tw.tween_property(b, "modulate:a", 1.0, 0.18).set_ease(Tween.EASE_OUT)
	stack.modulate.a = 1.0
	UiStyle.focus_later(way_buttons[0])


func close() -> void:
	visible = false
	state = ""
	closed.emit()


## Échap : d'un panneau à la pile, de la pile à « Mes plantes ». Vrai si traité.
func cancel() -> bool:
	if not visible:
		return false
	if state == "croiser" and _slot >= 0 and not (cross_pick[0] as Dictionary).is_empty() and not (cross_pick[1] as Dictionary).is_empty():
		_slot = -1
		_fill()
	elif state == "choix":
		close()
	else:
		_show_choice()
	return true


func _show_choice() -> void:
	state = "choix"
	panel.visible = false
	stack.visible = true
	_layout()


## Après la galerie « graine » : le tirage de la graine de l'espèce `i`.
func open_seed(i: int, p_plants: Array) -> void:
	plants = p_plants
	visible = true
	seed_species = i
	_draw_seed()
	_show_panel("graine")


func _layout() -> void:
	# Des tailles entières : les conteneurs arrondissent, une demi-unité ferait mentir les marges.
	var w: float = roundf(clampf(size.x * 0.50, 380.0, 560.0))
	var h: float = roundf(w / 3.0)
	for b: Button in way_buttons:
		b.custom_minimum_size = Vector2(w, h)
		_place_way(b, Vector2(w, h))
	# Les cartouches peints ont un vide transparent en haut et en bas (CART_EMPTY de leur hauteur) : l'écart vu entre
	# deux cartouches est SP_L.
	stack.add_theme_constant_override("separation", UiStyle.SP_L - int(round(h * 2.0 * CART_EMPTY)))
	var sh: float = stack.get_combined_minimum_size().y
	stack.size = Vector2(w, sh)
	var g: float = UiStyle.GUTTER
	stack.position = Vector2(size.x - w - g, (size.y - sh) * 0.5)
	var pw: float = roundf(clampf(size.x * 0.52, 440.0, 620.0))
	panel.size = Vector2(pw, size.y - 2.0 * g)
	panel.position = Vector2(size.x - pw - g, g)


# ------------------------------------------------ la pile ------------------------------------------------

## Un cartouche peint : le cartouche vierge, le sceau de la façon dans son creux, le titre et sa ligne.
func _way_button(id: String, title: String, line: String) -> Button:
	var b: Button = Button.new()
	b.name = "Facon_" + id
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st: String in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var art: TextureRect = TextureRect.new()
	art.name = "Cartouche"
	art.texture = _cartouche
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(art)
	var seal: TextureRect = TextureRect.new()
	seal.name = "Sceau"
	seal.texture = _tex("sceau_%s.png" % id)
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(seal)
	var txt: VBoxContainer = VBoxContainer.new()
	txt.name = "Texte"
	txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.alignment = BoxContainer.ALIGNMENT_CENTER
	txt.add_theme_constant_override("separation", 0)
	b.add_child(txt)
	var t: Label = UiStyle.serif_label(title, 24, Color(0.10, 0.07, 0.03), 800)
	t.name = "Titre"
	t.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.88, 0.9))
	t.add_theme_constant_override("outline_size", 5)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.add_child(t)
	var l: Label = UiStyle.serif_label(line, 15, UiStyle.P_DIM, 400, true)
	l.name = "Ligne"
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.add_child(l)
	b.mouse_entered.connect(func() -> void: _lift(b, true))
	b.mouse_exited.connect(func() -> void: _lift(b, b.has_focus()))
	b.focus_entered.connect(func() -> void: _lift(b, true))
	b.focus_exited.connect(func() -> void: _lift(b, false))
	b.pressed.connect(func() -> void: _on_way(id))
	return b


## Le sceau dans le creux du cartouche (16 % de la largeur, au milieu), le texte sur la partie lisse.
func _place_way(b: Button, s: Vector2) -> void:
	var seal: Control = b.get_node("Sceau")
	var d: float = s.x * 0.17
	seal.size = Vector2(d, d)
	seal.position = Vector2(s.x * 0.158 - d * 0.5, s.y * 0.5 - d * 0.5)
	var txt: Control = b.get_node("Texte")
	txt.position = Vector2(s.x * 0.28, s.y * 0.2)
	txt.size = Vector2(s.x * 0.67, s.y * 0.6)
	(txt.get_node("Titre") as Label).add_theme_font_size_override("font_size", int(s.x * 0.046))
	(txt.get_node("Ligne") as Label).add_theme_font_size_override("font_size", maxi(13, int(s.x * 0.029)))


static func _lift(b: Control, up: bool) -> void:
	b.pivot_offset = b.size * 0.5
	var tw: Tween = b.create_tween().set_parallel()
	tw.tween_property(b, "scale", Vector2.ONE * (1.04 if up else 1.0), 0.12)
	tw.tween_property(b, "modulate", Color(1.08, 1.06, 1.0) if up else Color.WHITE, 0.12)


func _on_way(id: String) -> void:
	match id:
		"graine", "plant":
			gallery_requested.emit(id)
		"croiser":
			open_cross()
		"ogm":
			ogm_tab = "mes" if not plants.is_empty() else "biblio"
			ogm_source = plants[0] if not plants.is_empty() else {}
			_show_panel("ogm")


# ------------------------------------------------ le panneau ------------------------------------------------

func _show_panel(which: String) -> void:
	state = which
	stack.visible = false
	panel.visible = true
	_layout()
	_fill()
	var x: float = panel.position.x
	panel.position.x = x + 40.0
	panel.modulate.a = 0.0
	var tw: Tween = create_tween().set_parallel()
	tw.tween_property(panel, "position:x", x, 0.2).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.2)


func _fill() -> void:
	for c: Node in body.get_children():
		body.remove_child(c)
		c.queue_free()
	action_b = null
	var back: Button = _link("‹  Retour", func() -> void: cancel())
	back.name = "Panneau_Retour"
	body.add_child(back)
	match state:
		"graine":
			_fill_seed()
		"croiser":
			_fill_cross()
		"ogm":
			_fill_ogm()
	UiStyle.focus_later(action_b if action_b != null else back)


func _link(text: String, f: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.flat = true
	for st: String in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_override("font", UiStyle.font(600))
	b.add_theme_font_size_override("font_size", 16)
	for st: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(st, UiStyle.P_ACCENT if st == "font_color" else UiStyle.P_ACCENT.darkened(0.35))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(f)
	return b


func _heading(species_latin: String, title: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", UiStyle.SP_M)
	body.add_child(row)
	if species_latin != "":
		var pic: TextureRect = TextureRect.new()
		pic.texture = SpeciesGallery.load_picture(String(_id_of.get(species_latin, species_latin)))
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(64, 64)
		row.add_child(pic)
	var t: Label = UiStyle.serif_label(title, 26, UiStyle.P_INK, 800)
	t.name = "Panneau_Titre"
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(t)


## L'action du panneau, en bas : le cartouche peint avec le sceau de la façon.
func _action(text: String, seal_id: String, f: Callable) -> void:
	var gap: Control = Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(gap)
	var b: Button = _way_button(seal_id, text, "")
	b.name = "Panneau_Action"
	(b.get_node("Texte/Ligne") as Label).visible = false
	for c: Callable in [f]:
		for conn: Dictionary in b.pressed.get_connections():
			b.pressed.disconnect(conn["callable"])
		b.pressed.connect(c)
	var s: Vector2 = Vector2(330, 110)
	b.custom_minimum_size = s
	b.size = s
	_place_way(b, s)
	(b.get_node("Texte/Titre") as Label).add_theme_font_size_override("font_size", 22)
	# Le cadre ne compte que la partie peinte du cartouche : le vide transparent dépasse en haut et en bas, et l'écart
	# avec le bloc du dessus comme le retrait du bas du parchemin tombent sur le bord peint.
	var empty: float = round(s.y * CART_EMPTY)
	var frame: Control = Control.new()
	frame.name = "Cadre_action"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.custom_minimum_size = Vector2(s.x, s.y - 2.0 * empty)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.position = Vector2(0, -empty)
	frame.add_child(b)
	body.add_child(frame)
	action_b = b


func _note(text: String) -> Label:
	var l: Label = UiStyle.serif_label(text, 15, UiStyle.P_DIM, 400, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(l)
	return l


# ------------------------------------------------ graine ------------------------------------------------

func _draw_seed() -> void:
	_seed_n += 1
	seed_z = _reg.heredity_sample(int(Time.get_ticks_usec()) + _seed_n * 7919, 1)


func _fill_seed() -> void:
	var latin: String = _latin(seed_species)
	_heading(latin, "Graine de %s" % _common[seed_species].to_lower())
	_traits(seed_species, seed_z, {})
	var again: Button = _link("Autre graine", func() -> void:
		_draw_seed()
		_fill())
	again.name = "Autre_graine"
	body.add_child(again)
	_action("Semer", "graine", func() -> void:
		launch_requested.emit(seed_species, 0, {"breeding": seed_z.duplicate(), "origin": "graine"}))


## Les caractères héréditaires de l'espèce `i` : un repère au milieu (l'espèce), le point (`z`), la zone attendue
## (`spread` : {axe: [centre, écart]}) pour un croisement.
func _traits(i: int, z: Dictionary, spread: Dictionary) -> void:
	_reg.set_species(i)
	var bound: float = _reg.heredity_max_sigma()
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "Caracteres"
	box.add_theme_constant_override("separation", UiStyle.SP_S)
	body.add_child(box)
	var rows: Array = []
	for a: Dictionary in _reg.get_heredity_axes():
		var id: String = String(a["id"])
		var v: float = float(z.get(id, 0.0)) if spread.is_empty() else float((spread.get(id, [0.0, 0.0]) as Array)[0])
		rows.append([a, v])
	# Les caractères les plus marqués d'abord ; au-delà de SHOWN, une ligne les résume.
	rows.sort_custom(func(x: Array, y: Array) -> bool: return absf(float(x[1])) > absf(float(y[1])))
	for r: Array in rows.slice(0, SHOWN):
		var a: Dictionary = r[0]
		var id: String = String(a["id"])
		var v: float = float(r[1])
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", UiStyle.SP_M)
		box.add_child(row)
		# Le caractère et ce que la graine en fait, sur deux lignes ; la barre à droite.
		var txt: VBoxContainer = VBoxContainer.new()
		txt.add_theme_constant_override("separation", 0)
		txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(txt)
		var name_l: Label = UiStyle.serif_label(String(a.get("label", id)), 15, UiStyle.P_INK, 600)
		name_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_l.clip_text = true
		txt.add_child(name_l)
		var w: Label = UiStyle.serif_label(word(a, v), 13, UiStyle.P_DIM, 400, true)
		w.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		w.clip_text = true
		w.tooltip_text = w.text
		txt.add_child(w)
		var bar: TraitBar = TraitBar.new()
		bar.bound = bound
		bar.value = v
		bar.spread = float((spread.get(id, [0.0, 0.0]) as Array)[1]) if not spread.is_empty() else 0.0
		bar.custom_minimum_size = Vector2(168, 24)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(bar)
	if rows.size() > SHOWN:
		var more: Label = UiStyle.serif_label("Les %d autres caractères sont moins marqués." % (rows.size() - SHOWN), 14, UiStyle.P_DIM, 400, true)
		more.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(more)


## « comme l'espèce », « un peu plus vigoureux », « nettement … ».
static func word(a: Dictionary, v: float) -> String:
	if absf(v) < SAME_Z:
		return "comme l'espèce"
	return String(a.get("plus" if v > 0.0 else "moins", "plus" if v > 0.0 else "moins")).to_lower()


# ------------------------------------------------ croisement ------------------------------------------------

## Une plante peut-elle donner une graine ? "" si oui, sinon la raison. Une plante de la bibliothèque est un plant de
## la fiche en âge de fleurir.
static func flower_problem(e: Dictionary) -> String:
	if is_library(e):
		return ""
	var fa: float = float(e.get("flowering_age", 0.0))
	if float(e.get("age", 0.0)) < fa + 1.0:
		return "fleurit vers %d ans" % int(ceil(fa))
	return ""


static func is_library(e: Dictionary) -> bool:
	return String(e.get("source", "")) == "biblio"


## La plante de la bibliothèque de l'espèce `i` : l'espèce telle que décrite (génome moyen).
func library_plant(i: int) -> Dictionary:
	var latin: String = _latin(i)
	return {"path": "biblio:" + latin, "species": latin, "common": _common[i], "source": "biblio", "breeding": {}}


## Pourquoi `e` ne peut pas aller dans la sélection `slot` ("" si elle peut). Deux fois la même plante de la
## bibliothèque, c'est deux plants de la fiche : permis.
func pick_problem(e: Dictionary, slot: int) -> String:
	var other: Dictionary = cross_pick[1 - slot]
	if not other.is_empty():
		if String(other.get("path", "")) == String(e.get("path", "")) and not is_library(e):
			return "déjà choisie"
		if String(other.get("species", "")) != String(e.get("species", "")):
			return "autre espèce"
	return flower_problem(e)


## « Pommier, 12 ans » (« Pommier, semis », « Pommier de la bibliothèque ») : le nom d'une plante dans les listes et
## comme parent.
static func plant_label(e: Dictionary) -> String:
	var common: String = String(e.get("common", ""))
	if common == "":
		common = String(e.get("name", ""))
	if is_library(e):
		return "%s de la bibliothèque" % common
	var age: int = int(float(e.get("age", 0.0)))
	return "%s, %s" % [common, "semis" if age < 1 else "%d an%s" % [age, "s" if age > 1 else ""]]


## Ouvre le croisement : la sélection 1 attend, dans « Mes plantes » s'il y en a, sinon dans la bibliothèque.
func open_cross() -> void:
	visible = true
	cross_pick = [{}, {}]
	_slot = 0
	cross_tab = "mes" if not plants.is_empty() else "biblio"
	_show_panel("croiser")


## Met `e` dans la sélection `slot`, puis passe à l'autre si elle est vide (sinon montre la graine attendue).
func pick(slot: int, e: Dictionary) -> void:
	cross_pick[slot] = e
	_slot = 1 - slot if (cross_pick[1 - slot] as Dictionary).is_empty() else -1
	_fill()


func _fill_cross() -> void:
	_heading("", "Croiser deux plantes")
	var slots: HBoxContainer = HBoxContainer.new()
	slots.name = "Selections"
	slots.add_theme_constant_override("separation", UiStyle.SP_S)
	body.add_child(slots)
	for k: int in 2:
		slots.add_child(_slot_button(k))
	if _slot >= 0:
		_pick_list(_slot)
		return
	var a: Dictionary = cross_pick[0]
	var b: Dictionary = cross_pick[1]
	var sp: int = int(_index_of.get(String(a.get("species", "")), 0))
	_traits(sp, {}, cross_spread(a, b))
	_action("Semer le croisement", "croiser", func() -> void:
		var z: Dictionary = _reg.heredity_cross(a.get("breeding", {}), b.get("breeding", {}), int(Time.get_ticks_usec()), 1)
		launch_requested.emit(sp, 0, {"breeding": z, "origin": "croisement", "parents": PackedStringArray([plant_label(a), plant_label(b)])}))


## Ce qu'on attend de la graine : {axe: [moyenne des parents, écart de la descendance]}.
func cross_spread(a: Dictionary, b: Dictionary) -> Dictionary:
	var za: Dictionary = a.get("breeding", {})
	var zb: Dictionary = b.get("breeding", {})
	var sd: float = _reg.heredity_segregation_sd(1)
	var out: Dictionary = {}
	_reg.set_species(int(_index_of.get(String(a.get("species", "")), 0)))
	for ax: Dictionary in _reg.get_heredity_axes():
		var id: String = String(ax["id"])
		out[id] = [0.5 * (float(za.get(id, 0.0)) + float(zb.get(id, 0.0))), sd]
	return out


## La pastille numérotée d'une sélection, dans sa couleur.
static func badge(k: int, d: float = 26.0) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.name = "Pastille_%d" % (k + 1)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.custom_minimum_size = Vector2(d, d)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = SLOT_COLORS[k]
	sb.set_corner_radius_all(int(d * 0.5))
	sb.anti_aliasing = true
	p.add_theme_stylebox_override("panel", sb)
	var l: Label = UiStyle.serif_label(str(k + 1), int(d * 0.6), Color(1.0, 0.97, 0.90), 800)
	l.add_theme_color_override("font_color", Color(1.0, 0.97, 0.90))  # serif_label assombrit les clairs sur papier
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	return p


## Une sélection : sa pastille, son rôle, la plante choisie. Bordure épaisse dans sa couleur quand elle attend.
func _slot_button(k: int) -> Button:
	var e: Dictionary = cross_pick[k]
	var c: Color = SLOT_COLORS[k]
	var b: Button = Button.new()
	b.name = "Selection_%d" % (k + 1)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 72)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb: StyleBoxFlat = UiStyle.box(c.lerp(Color.WHITE, 0.86) if not e.is_empty() else Color(1, 1, 1, 0.35), c, 3 if _slot == k else 1, 0, 0)
	sb.set_corner_radius_all(8)
	sb.anti_aliasing = true
	for st: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, sb)
	var h: HBoxContainer = HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = UiStyle.SP_M
	h.offset_right = -UiStyle.SP_M
	h.add_theme_constant_override("separation", UiStyle.SP_S)
	b.add_child(h)
	h.add_child(badge(k))
	var v: VBoxContainer = VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	b.tooltip_text = String(SLOT_HINTS[k])
	# Trois lignes qui ne débordent jamais : le rôle, la plante, d'où elle vient (points de suspension si trop long).
	var lines: Array = [UiStyle.caps_label(String(SLOT_ROLES[k]), 12, c)]
	if e.is_empty():
		lines.append(UiStyle.serif_label("Choisir…", 15, c, 700))
	else:
		lines.append(UiStyle.serif_label(String(e.get("common", "")), 15, UiStyle.P_INK, 700))
		lines.append(UiStyle.serif_label("bibliothèque" if is_library(e) else plant_label(e).get_slice(", ", 1), 13, UiStyle.P_DIM, 400, true))
	for l: Label in lines:
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text = true
		v.add_child(l)
	b.pressed.connect(func() -> void:
		_slot = k
		_fill())
	return b


## La liste où l'on choisit la sélection `slot` : « Mes plantes » ou la bibliothèque (une plante par espèce). Les
## plantes déjà choisies portent la pastille de leur sélection ; celles qu'on ne peut pas prendre sont éteintes, en bas.
func _pick_list(slot: int) -> void:
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", UiStyle.GUTTER)
	body.add_child(tabs)
	for t: Array in [["mes", "Mes plantes"], ["biblio", "Bibliothèque"]]:
		var id: String = String(t[0])
		var tb: Button = _link(String(t[1]), func() -> void:
			cross_tab = id
			_fill())
		tb.name = "Croiser_onglet_" + id
		if id == cross_tab:
			tb.add_theme_color_override("font_color", UiStyle.P_INK)
			tb.add_theme_font_override("font", UiStyle.font(800))
		tabs.add_child(tb)
	var entries: Array = plants if cross_tab == "mes" else range(_common.size()).map(func(i: int) -> Dictionary: return library_plant(i))
	if entries.is_empty():
		_note("Aucune plante pour l'instant : prends-en une dans la bibliothèque.")
		return
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var list: VBoxContainer = VBoxContainer.new()
	list.name = "Choix_parent"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", UiStyle.SP_S)
	scroll.add_child(list)
	var ok: Array = []
	var off: Array = []
	for e: Dictionary in entries:
		var why: String = pick_problem(e, slot)
		(ok if why == "" else off).append([e, why])
	var first: Button = null
	for r: Array in ok + off:
		var e: Dictionary = r[0]
		var why: String = String(r[1])
		var mark: int = -1
		for k: int in 2:
			if String((cross_pick[k] as Dictionary).get("path", "-")) == String(e.get("path", "")):
				mark = k
		var b: Button = _plant_row(e, why, mark)
		list.add_child(b)
		if why == "":
			b.pressed.connect(func() -> void: pick(slot, e))
			if first == null:
				first = b
	if first != null:
		UiStyle.focus_later(first)


## Une plante dans une liste : vignette, nom, détail (et la raison si on ne peut pas la prendre). `mark` : la sélection
## qui la tient (pastille et fond dans sa couleur), -1 aucune.
func _plant_row(e: Dictionary, why: String, mark: int = -1) -> Button:
	var b: Button = Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 48 + 2 * UiStyle.SP_S)
	b.disabled = why != ""
	var bg: Color = UiStyle.P_BG.lightened(0.25) if mark < 0 else (SLOT_COLORS[mark] as Color).lerp(Color.WHITE, 0.86)
	var line: Color = Color(UiStyle.P_LINE, 0.5) if mark < 0 else SLOT_COLORS[mark]
	var sb: StyleBoxFlat = UiStyle.box(bg, line, 1 if mark < 0 else 2, 0, 0)
	sb.set_corner_radius_all(6)
	var hb: StyleBoxFlat = sb.duplicate()
	hb.border_color = UiStyle.P_ACCENT if mark < 0 else SLOT_COLORS[mark]
	hb.set_border_width_all(2 if mark < 0 else 3)
	for st: String in ["normal", "disabled", "pressed"]:
		b.add_theme_stylebox_override(st, sb)
	for st: String in ["hover", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, hb)
	var h: HBoxContainer = HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = UiStyle.SP_S
	h.offset_right = -UiStyle.SP_M
	h.add_theme_constant_override("separation", UiStyle.SP_M)
	b.add_child(h)
	var pic: TextureRect = TextureRect.new()
	pic.texture = SpeciesGallery.load_picture(String(_id_of.get(String(e.get("species", "")), "")))
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(48, 48)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pic)
	var v: VBoxContainer = VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	var n: Label = UiStyle.serif_label(String(e.get("common", "")) if is_library(e) else plant_label(e), 15, UiStyle.P_INK, 700)
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(n)
	var det: String = "Plant de la fiche, en fleur" if is_library(e) else MyPlantsScreen.detail(e)
	var d: Label = UiStyle.serif_label(det + (("  ·  " + why) if why != "" else ""), 13, UiStyle.P_DIM, 400, true)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(d)
	if mark >= 0:
		h.add_child(badge(mark))
	if why != "":
		b.modulate = Color(1, 1, 1, 0.55)
	return b


# ------------------------------------------------ OGM ------------------------------------------------

func _fill_ogm() -> void:
	_heading("", "OGM : partir de…")
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", UiStyle.GUTTER)
	body.add_child(tabs)
	for t: Array in [["mes", "Mes plantes"], ["biblio", "Bibliothèque"]]:
		var id: String = String(t[0])
		var b: Button = _link(String(t[1]), func() -> void:
			ogm_tab = id
			_fill())
		b.name = "Onglet_" + id
		if id == ogm_tab:
			b.add_theme_color_override("font_color", UiStyle.P_INK)
			b.add_theme_font_override("font", UiStyle.font(800))
		tabs.add_child(b)
	if ogm_tab == "biblio":
		_note("Une espèce telle que décrite, choisie dans la galerie.")
		_action("Choisir l'espèce", "ogm", func() -> void: gallery_requested.emit("ogm"))
		return
	if plants.is_empty():
		_note("Aucune plante pour l'instant.")
		return
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var list: VBoxContainer = VBoxContainer.new()
	list.name = "Source_OGM"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", UiStyle.SP_S)
	scroll.add_child(list)
	for e: Dictionary in plants:
		var b: Button = _plant_row(e, "")
		if String(e.get("path", "")) == String(ogm_source.get("path", "")):
			b.add_theme_stylebox_override("normal", b.get_theme_stylebox("focus"))
		var ee: Dictionary = e
		b.pressed.connect(func() -> void:
			ogm_source = ee
			_fill())
		list.add_child(b)
	_action("Ouvrir l'éditeur", "ogm", func() -> void:
		var sp: int = int(_index_of.get(String(ogm_source.get("species", "")), -1))
		if sp < 0:
			return
		launch_requested.emit(sp, 0, {"breeding": (ogm_source.get("breeding", {}) as Dictionary).duplicate(), "origin": "ogm", "parents": PackedStringArray([plant_label(ogm_source)]), "open_editor": true}))


func _latin(i: int) -> String:
	for k: String in _index_of:
		if int(_index_of[k]) == i:
			return k
	return ""


## Une barre de caractère : le repère de l'espèce au milieu, la zone attendue, le point.
class TraitBar:
	extends Control
	var value: float = 0.0
	var spread: float = 0.0
	var bound: float = 2.0

	func _draw() -> void:
		var y: float = size.y * 0.5
		var x_of: Callable = func(v: float) -> float: return size.x * (0.5 + 0.5 * clampf(v / maxf(bound, 0.1), -1.0, 1.0))
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(UiStyle.P_LINE, 0.45), 4.0, true)
		if spread > 0.0:
			var a: float = x_of.call(value - spread)
			var b: float = x_of.call(value + spread)
			draw_rect(Rect2(a, y - 5.0, b - a, 10.0), Color(UiStyle.P_ACCENT, 0.25))
		draw_line(Vector2(size.x * 0.5, y - 8.0), Vector2(size.x * 0.5, y + 8.0), UiStyle.P_DIM, 2.0, true)
		draw_circle(Vector2(x_of.call(value), y), 7.0, Color(1, 0.98, 0.92))
		draw_circle(Vector2(x_of.call(value), y), 5.5, UiStyle.P_GOOD if spread == 0.0 else UiStyle.P_ACCENT)
