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
	["graine", "Semer", ""],
	["plant", "Planter", ""],
	["croiser", "Croiser", ""],
	["ogm", "OGM", ""],
]
## Les deux sélections du croisement (couleurs : PaperKit.SELECTION) et leur rôle.
const SLOT_ROLES: Array = ["Mère", "Père"]
const SLOT_HINTS: Array = ["La mère porte la graine.", "Le père donne le pollen."]
## Un caractère plus près de l'espèce que ce seuil (écarts-types additifs) se lit « comme l'espèce ».
const SAME_Z: float = 0.25
## Caractères montrés dans un panneau (les plus marqués).
const SHOWN: int = 6
## Les deux sources d'une plante : les tiennes, ou la bibliothèque.
const SOURCES: Array = [["mes", "Mes plantes"], ["biblio", "Bibliothèque"]]

## Les plantes de « Mes plantes » (MyPlantsScreen.list_plants) et nom latin -> index de l'espèce.
var plants: Array = []
var state: String = ""
var way_buttons: Array[TagButton] = []
var stack: VBoxContainer
var panel: PaperSheet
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
		var id: String = String(w[0])
		var b: TagButton = TagButton.new(id, String(w[1]))
		b.name = "Facon_" + id
		b.pressed.connect(func() -> void: _on_way(id))
		stack.add_child(b)
		way_buttons.append(b)
	panel = PaperSheet.new()
	panel.name = "Panneau"
	add_child(panel)
	body = panel.body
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
	for b: TagButton in way_buttons:
		b.set_width(w)
	# Les étiquettes peintes ont un vide transparent en haut et en bas (TagButton.EMPTY_Y) : l'écart vu entre deux
	# étiquettes est SP_L.
	stack.add_theme_constant_override("separation", UiStyle.SP_L - int(round(h * 2.0 * TagButton.EMPTY_Y)))
	var sh: float = stack.get_combined_minimum_size().y
	stack.size = Vector2(w, sh)
	var g: float = UiStyle.GUTTER
	stack.position = Vector2(size.x - w - g, (size.y - sh) * 0.5)
	var pw: float = roundf(clampf(size.x * 0.52, 440.0, 620.0))
	panel.size = Vector2(pw, size.y - 2.0 * g)
	panel.position = Vector2(size.x - pw - g, g)


# ------------------------------------------------ la pile ------------------------------------------------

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
	panel.clear()
	action_b = null
	var back: InkLink = InkLink.new("‹  Retour", func() -> void: cancel())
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


func _heading(species_latin: String, title: String) -> void:
	body.add_child(PaperKit.heading(title, String(_id_of.get(species_latin, species_latin)) if species_latin != "" else ""))


## L'action du panneau, en bas : l'étiquette peinte avec le sceau de la façon.
func _action(text: String, seal_id: String, f: Callable) -> void:
	panel.push_down()
	var b: TagButton = TagButton.new(seal_id, text, 22)
	b.name = "Panneau_Action"
	b.pressed.connect(f)
	var frame: Control = b.in_frame(330.0)
	frame.name = "Cadre_action"
	body.add_child(frame)
	action_b = b


func _note(text: String) -> Label:
	var l: Label = PaperKit.note(text)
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
	var again: InkLink = InkLink.new("Autre graine", func() -> void:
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
		txt.add_child(PaperKit.fit(UiStyle.serif_label(String(a.get("label", id)), 15, UiStyle.P_INK, 600)))
		txt.add_child(PaperKit.fit(UiStyle.serif_label(word(a, v), 13, UiStyle.P_DIM, 400, true)))
		var bar: TraitBar = TraitBar.new()
		bar.bound = bound
		bar.value = v
		bar.spread = float((spread.get(id, [0.0, 0.0]) as Array)[1]) if not spread.is_empty() else 0.0
		bar.custom_minimum_size = Vector2(168, 24)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(bar)
	if rows.size() > SHOWN:
		box.add_child(PaperKit.note("Les %d autres caractères sont moins marqués." % (rows.size() - SHOWN), 14))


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


## Une sélection : sa pastille, son rôle, la plante choisie. Bordure épaisse dans sa couleur quand elle attend.
func _slot_button(k: int) -> Button:
	var e: Dictionary = cross_pick[k]
	var c: Color = PaperKit.SELECTION[k]
	var b: Button = Button.new()
	b.name = "Selection_%d" % (k + 1)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 72)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb: StyleBoxFlat = UiStyle.box(PaperKit.tint(c) if not e.is_empty() else Color(1, 1, 1, 0.35), c, 3 if _slot == k else 1, 0, 0)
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
	h.add_child(NumberBadge.new(k))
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
		v.add_child(PaperKit.fit(l))
	b.pressed.connect(func() -> void:
		_slot = k
		_fill())
	return b


## La liste où l'on choisit la sélection `slot` : « Mes plantes » ou la bibliothèque (une plante par espèce). Les
## plantes déjà choisies portent la pastille de leur sélection ; celles qu'on ne peut pas prendre sont éteintes, en bas.
func _pick_list(slot: int) -> void:
	var tabs: InkTabs = InkTabs.new(SOURCES, cross_tab, "Croiser_onglet_")
	tabs.changed.connect(func(id: String) -> void:
		cross_tab = id
		_fill())
	body.add_child(tabs)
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
		var b: ChoiceRow = _row(e, why, mark)
		list.add_child(b)
		if why == "":
			b.pressed.connect(func() -> void: pick(slot, e))
			if first == null:
				first = b
	if first != null:
		UiStyle.focus_later(first)


## Une plante dans une liste de choix (ChoiceRow) : une plante de la bibliothèque est un plant de la fiche.
func _row(e: Dictionary, why: String = "", mark: int = -1) -> ChoiceRow:
	var lib: bool = is_library(e)
	return ChoiceRow.new(String(_id_of.get(String(e.get("species", "")), "")), String(e.get("common", "")) if lib else plant_label(e),
		"Plant de la fiche, en fleur" if lib else MyPlantsScreen.detail(e), why, mark)


# ------------------------------------------------ OGM ------------------------------------------------

func _fill_ogm() -> void:
	_heading("", "OGM : partir de…")
	var tabs: InkTabs = InkTabs.new(SOURCES, ogm_tab)
	tabs.changed.connect(func(id: String) -> void:
		ogm_tab = id
		_fill())
	body.add_child(tabs)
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
		var b: ChoiceRow = _row(e)
		if String(e.get("path", "")) == String(ogm_source.get("path", "")):
			PaperKit.style_card(b, UiStyle.P_ACCENT)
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
