class_name SpeciesGallery
extends Control
## Galerie des espèces : une fiche par plante du registre. Chaque fiche montre la miniature dessinée par le moteur
## (`res://art/galerie/<id>.webp`, précalculée par scripts/galerie_miniatures.sh), le nom commun, le nom latin et
## l'accroche de la plante (deux phrases sourcées, `res://data/galerie/accroches.json`). Filtres par catégorie (celle
## du registre) et par famille (data/taxonomy.ron, par le genre). Choisir une fiche émet `picked` avec l'index de la
## plante : l'appelant la lance dans le mode libre. Rien n'est propre à une espèce.

signal picked(index: int)
signal closed

const ACCROCHES_PATH: String = "res://data/galerie/accroches.json"
const THUMB_DIR: String = "res://art/galerie"
const CARD_W: float = 262.0
const CARD_BG: Color = Color(0.955, 0.945, 0.895)       # papier clair des fiches
const CARD_INK: Color = Color(0.20, 0.15, 0.08)
const CARD_INK_DIM: Color = Color(0.38, 0.32, 0.22)
const ALL: String = "Toutes"

static var _data: Dictionary = {}
static var _loaded: bool = false

var grid: GridContainer
var cat_seg: Segmented
var family_menu: OptionButton
var count_label: Label
var cards: Array[Control] = []          # une fiche par plante, dans l'ordre du registre
var _ids: PackedStringArray
var _cats: PackedStringArray
var _families: PackedStringArray        # nom français de la famille de chaque plante
var _cat_names: Array = []
var _family_names: Array = []
var _scroll: ScrollContainer


# ------------------------------------------- données --------------------------------------------

## Les accroches : {id: {nom, phrases: [{texte, source}]}} (lues une fois).
static func data() -> Dictionary:
	if not _loaded:
		_loaded = true
		var f: FileAccess = FileAccess.open(ACCROCHES_PATH, FileAccess.READ)
		if f != null:
			var d: Variant = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_data = d
	return _data


## Les phrases de l'accroche de `id` : [{texte, source}], [] si elle manque.
static func phrases(id: String) -> Array:
	var e: Variant = data().get(id, {})
	return (e as Dictionary).get("phrases", []) if e is Dictionary else []


## L'accroche de `id` en un paragraphe ("" si elle manque).
static func accroche(id: String) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for p: Variant in phrases(id):
		if p is Dictionary and String((p as Dictionary).get("texte", "")) != "":
			parts.append(String(p["texte"]))
	return " ".join(parts)


## Chemin absolu de la miniature de `id` (le fichier peut manquer).
static func thumb_path(id: String) -> String:
	return ProjectSettings.globalize_path("%s/%s.webp" % [THUMB_DIR, id])


static func load_thumb(id: String) -> Texture2D:
	var path: String = thumb_path(id)
	if not FileAccess.file_exists(path):
		return null
	var img: Image = Image.load_from_file(path)
	if img == null or img.is_empty():
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Nom français de la famille d'une plante, par son genre (premier mot du nom latin) ; "" si inconnu.
static func family_of(latin: String, tax: Dictionary) -> String:
	var genus: String = ""
	for w: String in latin.split(" ", false):
		if w != "×" and w != "x":
			genus = w
			break
	var g: Variant = (tax.get("genres", {}) as Dictionary).get(genus.trim_prefix("×"))
	if not g is Dictionary:
		return ""
	var fam: String = String((g as Dictionary).get("famille", ""))
	var f: Variant = (tax.get("familles", {}) as Dictionary).get(fam)
	return String((f as Dictionary).get("fr", fam)) if f is Dictionary else fam


# --------------------------------------------- écran ---------------------------------------------

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiStyle.make_theme(16)
	var reg: TreeSim = TreeSim.new()
	_ids = reg.get_species_ids()
	_cats = reg.get_species_categories()
	var names: PackedStringArray = reg.get_species_common_names()
	var latin: PackedStringArray = reg.get_species_names()
	var tax: Dictionary = reg.get_taxonomy()
	_families = PackedStringArray()
	for i: int in _ids.size():
		_families.append(family_of(latin[i], tax))
		if not _cat_names.has(_cats[i]):
			_cat_names.append(_cats[i])
		if _families[i] != "" and not _family_names.has(_families[i]):
			_family_names.append(_families[i])
	_family_names.sort()

	var bg: ColorRect = ColorRect.new()
	bg.color = UiStyle.PANEL
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 32)
	m.add_theme_constant_override("margin_top", 18)
	m.add_theme_constant_override("margin_bottom", 12)
	add_child(m)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)

	# Bandeau : retour, titre, nombre de fiches.
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	v.add_child(head)
	var back: Button = UiStyle.button("‹  Retour", 15, HORIZONTAL_ALIGNMENT_CENTER)
	back.name = "Galerie_Retour"
	back.custom_minimum_size = Vector2(110, 34)
	back.pressed.connect(func() -> void: closed.emit())
	head.add_child(back)
	var title: Label = UiStyle.serif_label("Galerie des espèces", 28, UiStyle.TITLE)
	head.add_child(title)
	count_label = UiStyle.serif_label("", 15, UiStyle.TEXT_DIM, 400, true)
	count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(count_label)

	# Filtres : catégorie (boutons), famille (menu).
	var filters: HBoxContainer = HBoxContainer.new()
	filters.add_theme_constant_override("separation", 14)
	v.add_child(filters)
	cat_seg = Segmented.new().setup([ALL] + _cat_names, 0, 1 + _cat_names.size(), 13)
	cat_seg.name = "Galerie_Categories"
	cat_seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cat_seg.picked.connect(func(_i: int) -> void: apply_filters())
	filters.add_child(cat_seg)
	family_menu = OptionButton.new()
	family_menu.name = "Galerie_Familles"
	family_menu.custom_minimum_size = Vector2(210, 34)
	family_menu.clip_text = true
	family_menu.fit_to_longest_item = false
	family_menu.add_theme_font_override("font", UiStyle.font())
	family_menu.add_theme_font_size_override("font_size", 15)
	UiStyle.apply_button(func(n: String, sb: StyleBox) -> void: family_menu.add_theme_stylebox_override(n, sb),
		func(n: String, c: Color) -> void: family_menu.add_theme_color_override(n, c), 8.0, 5.0)
	family_menu.add_item("Toutes les familles")
	for f: String in _family_names:
		family_menu.add_item("%s (%d)" % [f, _families.count(f)])
	family_menu.item_selected.connect(func(_k: int) -> void: apply_filters())
	filters.add_child(family_menu)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_scroll)
	var center: CenterContainer = CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(center)
	grid = GridContainer.new()
	grid.name = "Galerie_Grille"
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	center.add_child(grid)
	for i: int in _ids.size():
		var c: Control = _card(i, names[i], latin[i])
		grid.add_child(c)
		cards.append(c)
	resized.connect(_fit_columns)
	_fit_columns()
	apply_filters()


func _fit_columns() -> void:
	if grid == null:
		return
	var w: float = size.x - 64.0 - 14.0
	grid.columns = maxi(1, int((w + 16.0) / (CARD_W + 16.0)))


## Une fiche : miniature sur papier clair, nom commun, nom latin, famille, accroche. Cliquable et focalisable.
func _card(i: int, common: String, latin: String) -> Control:
	var id: String = _ids[i]
	var card: PanelContainer = PanelContainer.new()
	card.name = "Fiche_" + id
	card.custom_minimum_size = Vector2(CARD_W, 0)
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.tooltip_text = ""
	var normal: StyleBoxFlat = UiStyle.box(CARD_BG, Color(UiStyle.LINE, 0.0), 2, 12.0, 10.0)
	normal.set_corner_radius_all(6)
	var lit: StyleBoxFlat = UiStyle.box(CARD_BG.lightened(0.25), UiStyle.LINE_HI, 2, 12.0, 10.0)
	lit.set_corner_radius_all(6)
	card.add_theme_stylebox_override("panel", normal)
	card.mouse_entered.connect(func() -> void: card.add_theme_stylebox_override("panel", lit))
	card.mouse_exited.connect(func() -> void:
		if not card.has_focus():
			card.add_theme_stylebox_override("panel", normal))
	card.focus_entered.connect(func() -> void:
		card.add_theme_stylebox_override("panel", lit)
		_scroll.ensure_control_visible(card))
	card.focus_exited.connect(func() -> void: card.add_theme_stylebox_override("panel", normal))
	card.gui_input.connect(func(ev: InputEvent) -> void:
		var click: bool = ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed \
			and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
		if click or ev.is_action_pressed("ui_accept"):
			card.accept_event()
			picked.emit(i))
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(v)
	var pic: TextureRect = TextureRect.new()
	pic.name = "Miniature"
	pic.texture = load_thumb(id)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pic.custom_minimum_size = Vector2(CARD_W - 24.0, (CARD_W - 24.0) * 0.75)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(pic)
	var name_l: Label = UiStyle.serif_label(common, 19, CARD_INK, 600)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(name_l)
	var lat: Label = UiStyle.serif_label(latin, 15, CARD_INK_DIM, 400, true)
	lat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(lat)
	var fam: String = _families[i]
	var tag: Label = UiStyle.caps_label(_cats[i] + ("  ·  " + fam if fam != "" else ""), 11, CARD_INK_DIM)
	tag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(tag)
	var txt: Label = UiStyle.serif_label(accroche(id), 14, CARD_INK)
	txt.name = "Accroche"
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.custom_minimum_size = Vector2(CARD_W - 24.0, 0)
	v.add_child(txt)
	for c: Node in [name_l, lat, tag, txt]:
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	return card


## Montre les fiches qui passent les deux filtres ; renvoie leur nombre.
func apply_filters() -> int:
	var cat: String = "" if cat_seg.selected <= 0 else String(_cat_names[cat_seg.selected - 1])
	var k: int = family_menu.selected
	var fam: String = "" if k <= 0 else String(_family_names[k - 1])
	var n: int = 0
	for i: int in cards.size():
		var ok: bool = (cat == "" or _cats[i] == cat) and (fam == "" or _families[i] == fam)
		cards[i].visible = ok
		n += 1 if ok else 0
	count_label.text = "%d plante%s · choisir une fiche la plante dans le mode libre" % [n, "" if n == 1 else "s"]
	if _scroll != null:
		_scroll.scroll_vertical = 0
	return n


## Choisit la catégorie `name` ("" : toutes) et la famille `family` ("" : toutes) ; renvoie le nombre de fiches.
func set_filters(name: String, family: String) -> int:
	cat_seg.select(_cat_names.find(name) + 1 if name != "" else 0)
	family_menu.select(_family_names.find(family) + 1 if family != "" else 0)
	return apply_filters()


## Donne le focus à la première fiche visible et ramène la liste en haut (une fois la grille placée).
func focus_first() -> void:
	for c: Control in cards:
		if c.visible:
			UiStyle.focus_later(c)
			break
	for i: int in 3:
		await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = 0


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		closed.emit()
		get_viewport().set_input_as_handled()
