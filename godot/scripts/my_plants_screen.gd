class_name MyPlantsScreen
extends Control
## « Mes plantes » : la page du mode libre entre le menu principal et la galerie (TitleScreen.show_my_plants). Les plantes
## sauvegardées (user://saves/, TreeSim.list_saves : chaque plante du mode libre s'y écrit en quittant, SaveFlow.autosave),
## en cartes comme celles de la galerie : la vignette de l'espèce, le nom, la taille, les coupes, la date. Un clic reprend
## la plante (Game.load_save) ; « Nouvelle plante » ouvre la galerie ; « Supprimer » demande un second clic.

signal opened(path: String)
signal new_plant
signal closed

## Le dossier lu (absolu) ; l'auto-test le pointe sur un dossier à part.
var dir: String = ""
var entries: Array = []
var cards: Array[Button] = []
var grid: GridContainer
var count_label: Label
var empty_label: Label
var new_b: Button
var _scroll: ScrollContainer
var _id_of: Dictionary = {}   # nom latin (champ « species » d'une sauvegarde) -> identifiant de l'espèce (vignette)


func _init(p_dir: String = "") -> void:
	dir = p_dir if p_dir != "" else SaveFlow.saves_dir()
	name = "Mes_plantes"


## Les plantes qu'on a : les sauvegardes lisibles du dossier, la plus récente d'abord.
static func list_plants(p_dir: String = "") -> Array:
	var d: String = p_dir if p_dir != "" else SaveFlow.saves_dir()
	if not DirAccess.dir_exists_absolute(d):
		return []
	return TreeSim.list_saves(d).filter(func(e: Dictionary) -> bool: return bool(e.get("ok", false)))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var reg: TreeSim = TreeSim.new()
	var latin: PackedStringArray = reg.get_species_names()
	var ids: PackedStringArray = reg.get_species_ids()
	for i: int in mini(latin.size(), ids.size()):
		_id_of[latin[i]] = ids[i]
	var was: bool = UiStyle.paper
	UiStyle.paper = true
	theme = UiStyle.paper_theme()
	_build()
	UiStyle.paper = was
	refresh()


func _build() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.name = "Papier"
	bg.color = UiStyle.P_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pm: ShaderMaterial = ShaderMaterial.new()
	pm.shader = SpeciesGallery._paper_shader()
	bg.material = pm
	add_child(bg)
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 32)
	m.add_theme_constant_override("margin_top", 18)
	m.add_theme_constant_override("margin_bottom", 12)
	add_child(m)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	m.add_child(v)
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	v.add_child(head)
	var back: Button = UiStyle.button("‹  Retour", 15, HORIZONTAL_ALIGNMENT_CENTER)
	back.name = "Mes_plantes_Retour"
	back.custom_minimum_size = Vector2(110, 34)
	back.pressed.connect(func() -> void: closed.emit())
	head.add_child(back)
	head.add_child(UiStyle.serif_label("Mes plantes", 30, UiStyle.P_INK, 700))
	count_label = UiStyle.serif_label("", 15, UiStyle.P_DIM, 400, true)
	count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(count_label)
	new_b = UiStyle.button("+  Nouvelle plante", 16, HORIZONTAL_ALIGNMENT_CENTER)
	new_b.name = "Mes_plantes_Nouvelle"
	new_b.tooltip_text = "Choisir une espèce dans la galerie et la planter"
	new_b.custom_minimum_size = Vector2(200, 36)
	new_b.add_theme_stylebox_override("normal", UiStyle.box(UiStyle.P_ACCENT.lightened(0.55), UiStyle.P_ACCENT, 1, 14.0, 6.0))
	new_b.pressed.connect(func() -> void: new_plant.emit())
	head.add_child(new_b)
	empty_label = UiStyle.serif_label("Aucune plante pour l'instant : « Nouvelle plante » en choisit une dans la galerie.", 17, UiStyle.P_DIM, 400, true)
	empty_label.visible = false
	v.add_child(empty_label)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_scroll)
	var center: MarginContainer = MarginContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("margin_top", 6)
	center.add_theme_constant_override("margin_bottom", 24)
	_scroll.add_child(center)
	grid = GridContainer.new()
	grid.name = "Mes_plantes_Grille"
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 18)
	center.add_child(grid)
	resized.connect(_fit_columns)


func _fit_columns() -> void:
	grid.columns = maxi(1, int((size.x - 64.0 + 22.0) / (SpeciesGallery.CARD_W + 22.0)))


## Relit le dossier et refait les cartes.
func refresh() -> void:
	entries = list_plants(dir)
	for c: Node in grid.get_children():
		c.queue_free()
	cards.clear()
	for i: int in entries.size():
		var c: Button = _card(entries[i])
		grid.add_child(c)
		cards.append(c)
	count_label.text = "%d plante%s · un clic pour la reprendre" % [entries.size(), "s" if entries.size() > 1 else ""] if not entries.is_empty() else ""
	empty_label.visible = entries.is_empty()
	_fit_columns()


## « 10 ans · 3,4 m · 2 coupes »
static func detail(e: Dictionary) -> String:
	var age: int = int(float(e.get("age", 0.0)))
	var bits: Array = ["semis" if age < 1 else "%d an%s" % [age, "s" if age > 1 else ""], "%s m" % UiStyle.num(float(e.get("height_m", 0.0)), 1)]
	var cuts: int = int(e.get("cuts", 0))
	if cuts > 0:
		bits.append("%d coupe%s" % [cuts, "s" if cuts > 1 else ""])
	return " · ".join(bits)


func _card(e: Dictionary) -> Button:
	var b: Button = Button.new()
	b.name = "Plante_" + String(e.get("file", "")).get_basename()
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.tooltip_text = "Reprendre « %s »" % String(e.get("name", ""))
	for st: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var body: VBoxContainer = VBoxContainer.new()
	body.name = "Corps"
	body.add_theme_constant_override("separation", 2)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(body)
	var tile: PanelContainer = PanelContainer.new()
	tile.name = "Carreau"
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.custom_minimum_size = Vector2(SpeciesGallery.CARD_W, SpeciesGallery.CARD_PIC)
	tile.add_theme_stylebox_override("panel", SpeciesGallery._tile_box(false, false))
	body.add_child(tile)
	var pic: TextureRect = TextureRect.new()
	pic.texture = SpeciesGallery.load_picture(String(_id_of.get(String(e.get("species", "")), String(e.get("species", "")))))
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(pic)
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0, 6)
	body.add_child(gap)
	# Le nom commun en titre ; le nom de la sauvegarde dessous s'il dit autre chose (« Mon pommier », « Sauvegarde rapide »).
	var common: String = String(e.get("common", ""))
	var nm: String = String(e.get("name", ""))
	var title: Label = UiStyle.serif_label(common if common != "" else nm, 18, SpeciesGallery.NAME_INK, 700)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size = Vector2(SpeciesGallery.CARD_W, 0)
	body.add_child(title)
	if common != "" and nm != "" and not nm.begins_with(common):
		var sub: Label = UiStyle.serif_label(nm, 14, UiStyle.P_DIM, 400, true)
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.custom_minimum_size = Vector2(SpeciesGallery.CARD_W, 0)
		body.add_child(sub)
	body.add_child(UiStyle.serif_label(detail(e), 14, UiStyle.P_INK))
	body.add_child(UiStyle.serif_label(SaveFlow.format_date_short(int(e.get("written", 0))), 13, UiStyle.P_DIM, 400, true))
	for c: Node in body.get_children():
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	var del: Button = Button.new()
	del.name = "Supprimer"
	del.flat = true
	del.text = "Supprimer"
	del.alignment = HORIZONTAL_ALIGNMENT_LEFT
	del.add_theme_font_size_override("font_size", 13)
	del.add_theme_color_override("font_color", UiStyle.P_DIM)
	del.add_theme_color_override("font_hover_color", UiStyle.P_URGENT)
	del.focus_mode = Control.FOCUS_NONE
	del.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var path: String = String(e.get("path", ""))
	del.pressed.connect(func() -> void: _delete(del, path))
	body.add_child(del)
	b.custom_minimum_size = Vector2(SpeciesGallery.CARD_W, 0)
	body.minimum_size_changed.connect(func() -> void: b.custom_minimum_size = Vector2(SpeciesGallery.CARD_W, body.get_combined_minimum_size().y))
	b.mouse_entered.connect(func() -> void: tile.add_theme_stylebox_override("panel", SpeciesGallery._tile_box(true, b.has_focus())))
	b.mouse_exited.connect(func() -> void: tile.add_theme_stylebox_override("panel", SpeciesGallery._tile_box(false, b.has_focus())))
	b.focus_entered.connect(func() -> void: tile.add_theme_stylebox_override("panel", SpeciesGallery._tile_box(true, true)))
	b.focus_exited.connect(func() -> void: tile.add_theme_stylebox_override("panel", SpeciesGallery._tile_box(false, false)))
	b.pressed.connect(func() -> void: opened.emit(path))
	return b


## Premier clic : « Supprimer ? Oui » ; second clic : la sauvegarde est effacée.
func _delete(del: Button, path: String) -> void:
	if not del.has_meta("armed"):
		del.set_meta("armed", true)
		del.text = "Supprimer pour de bon ?"
		del.add_theme_color_override("font_color", UiStyle.P_URGENT)
		return
	TreeSim.delete_save(path)
	refresh()


func focus_first() -> void:
	if not cards.is_empty():
		UiStyle.focus_later(cards[0])
	else:
		UiStyle.focus_later(new_b)
