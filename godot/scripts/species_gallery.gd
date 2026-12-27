class_name SpeciesGallery
extends Control
## Choix de la plante du mode libre (« Mode libre » au menu ouvre cet écran, un clic sur une fiche plante l'espèce en 3D).
## Une fiche par plante du registre : un aplat de couleur franche (une couleur par famille botanique), la
## miniature dessinée par le moteur (`res://art/galerie/<id>.webp`, fond transparent, précalculée par
## scripts/galerie_miniatures.sh), le nom commun et le nom latin. L'accroche de la plante survolée ou sélectionnée
## (deux phrases sourcées, `res://data/galerie/accroches.json`) s'affiche dans le bandeau du bas, avec le sol et l'âge
## de départ (réglés une fois, gardés pour les fiches suivantes). Filtres par catégorie et par famille
## (data/taxonomy.ron, par le genre). Choisir une fiche émet `picked` avec l'index de la plante. Rien n'est propre à
## une espèce.

signal picked(index: int)
signal closed

const ACCROCHES_PATH: String = "res://data/galerie/accroches.json"
const THUMB_DIR: String = "res://art/galerie"
const CARD_W: float = 216.0
const CARD_PIC_H: float = 168.0
const CARD_INK: Color = Color(0.12, 0.09, 0.05)
const CARD_INK_DIM: Color = Color(0.12, 0.09, 0.05, 0.72)
## Les aplats des fiches : des couleurs franches, jamais vertes (le feuillage des miniatures y disparaîtrait). Chaque
## famille botanique prend la suivante dans l'ordre alphabétique des familles : les plantes d'une famille ont la même
## couleur, et la grille (rangée par nom commun) mêle les couleurs.
const PALETTE: Array[Color] = [
	Color(0.93, 0.76, 0.33),  # moutarde
	Color(0.91, 0.52, 0.42),  # corail
	Color(0.45, 0.60, 0.82),  # bleu ardoise
	Color(0.71, 0.60, 0.84),  # lavande
	Color(0.95, 0.67, 0.75),  # rose
	Color(0.96, 0.64, 0.33),  # orange
	Color(0.47, 0.73, 0.82),  # bleu canard clair
	Color(0.89, 0.80, 0.62),  # sable
	Color(0.80, 0.47, 0.38),  # brique
]
const OTHER_COLOR: Color = Color(0.85, 0.80, 0.70)
const ALL: String = "Toutes"
## Départ : l'âge de la plante à l'arrivée en 3D (en années ; 0 : la graine). 40 ans par défaut.
const AGES: Array[int] = [0, 10, 40, 100]
const AGE_LABELS: Array[String] = ["Graine", "10 ans", "40 ans", "100 ans"]
const DEFAULT_AGE: int = 2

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
var soil_option: OptionButton
var age_seg: Segmented
var info_name: Label                    # bandeau du bas : la plante survolée ou sélectionnée
var info_text: Label                    # son accroche
var _names: PackedStringArray
var _latin: PackedStringArray
## Sol et âge choisis, gardés d'une ouverture à l'autre de la galerie (même partie du jeu).
static var _soil_keep: int = 0
static var _age_keep: int = DEFAULT_AGE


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


## La miniature de `id` recadrée sur la plante (marge transparente retirée, un peu d'air gardé) : la plante remplit
## la fiche. null si le fichier manque.
static func load_thumb_tight(id: String) -> Texture2D:
	var path: String = thumb_path(id)
	if not FileAccess.file_exists(path):
		return null
	var img: Image = Image.load_from_file(path)
	if img == null or img.is_empty():
		return null
	var r: Rect2i = img.get_used_rect()
	if r.size.x > 8 and r.size.y > 8:
		var pad: int = int(maxf(r.size.x, r.size.y) * 0.06)
		r = r.grow(pad).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		img = img.get_region(r)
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

## Couleur de l'aplat de la plante `i` (par sa famille).
func card_color(i: int) -> Color:
	var k: int = _family_names.find(_families[i])
	return OTHER_COLOR if k < 0 else PALETTE[k % PALETTE.size()]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiStyle.make_theme(16)
	var reg: TreeSim = TreeSim.new()
	_ids = reg.get_species_ids()
	_cats = reg.get_species_categories()
	_names = reg.get_species_common_names()
	_latin = reg.get_species_names()
	var tax: Dictionary = reg.get_taxonomy()
	var soils: PackedStringArray = reg.get_soil_names()
	_families = PackedStringArray()
	for i: int in _ids.size():
		_families.append(family_of(_latin[i], tax))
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
	m.add_theme_constant_override("margin_bottom", 14)
	add_child(m)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)

	# Bandeau : retour, titre, nombre de plantes.
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	v.add_child(head)
	var back: Button = UiStyle.button("‹  Retour", 15, HORIZONTAL_ALIGNMENT_CENTER)
	back.name = "Galerie_Retour"
	back.custom_minimum_size = Vector2(110, 34)
	back.pressed.connect(func() -> void: closed.emit())
	head.add_child(back)
	var title: Label = UiStyle.serif_label("Choisir une plante", 28, UiStyle.TITLE)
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
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	center.add_child(grid)
	for i: int in _ids.size():
		var c: Control = _card(i)
		grid.add_child(c)
		cards.append(c)

	# Bandeau du bas : l'accroche de la plante survolée, puis le départ (sol, âge), gardé pour les fiches suivantes.
	var foot: HBoxContainer = HBoxContainer.new()
	foot.name = "Galerie_Depart"
	foot.add_theme_constant_override("separation", 18)
	v.add_child(foot)
	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	foot.add_child(info)
	info_name = UiStyle.serif_label("", 17, UiStyle.ACCENT, 600)
	info.add_child(info_name)
	info_text = UiStyle.serif_label("", 14, UiStyle.TEXT_DIM)
	info_text.name = "Accroche"
	info_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_text.max_lines_visible = 2
	info_text.custom_minimum_size = Vector2(0, 40)
	info.add_child(info_text)
	var opts: GridContainer = GridContainer.new()
	opts.columns = 2
	opts.add_theme_constant_override("h_separation", 10)
	opts.add_theme_constant_override("v_separation", 4)
	foot.add_child(opts)
	opts.add_child(UiStyle.caps_label("Sol", 12))
	soil_option = OptionButton.new()
	soil_option.name = "Galerie_Sol"
	soil_option.custom_minimum_size = Vector2(230, 32)
	soil_option.add_theme_font_override("font", UiStyle.font())
	soil_option.add_theme_font_size_override("font_size", 14)
	UiStyle.apply_button(func(n: String, sb: StyleBox) -> void: soil_option.add_theme_stylebox_override(n, sb),
		func(n: String, c: Color) -> void: soil_option.add_theme_color_override(n, c), 8.0, 4.0)
	for k: int in soils.size():
		soil_option.add_item(Hud.SOIL_LABELS[k] if k < Hud.SOIL_LABELS.size() else soils[k])
	soil_option.select(clampi(_soil_keep, 0, soils.size() - 1))
	soil_option.item_selected.connect(func(k: int) -> void: _soil_keep = k)
	opts.add_child(soil_option)
	opts.add_child(UiStyle.caps_label("Âge", 12))
	age_seg = Segmented.new().setup(AGE_LABELS, _age_keep, AGE_LABELS.size(), 14)
	age_seg.name = "Galerie_Age"
	for b: Button in age_seg.buttons:
		b.custom_minimum_size = Vector2(76, 30)
	age_seg.picked.connect(func(k: int) -> void: _age_keep = k)
	opts.add_child(age_seg)

	resized.connect(_fit_columns)
	_fit_columns()
	apply_filters()
	show_info(_default_index())


## Index de l'espèce par défaut du moteur (le chêne pédonculé), celle qui a le focus à l'ouverture.
func _default_index() -> int:
	return clampi(TreeSim.new().get_default_species(), 0, maxi(0, _ids.size() - 1))


## Sol choisi (index du moteur) et âge de départ (années) pour la plante choisie.
func start_soil() -> int:
	return soil_option.selected if soil_option != null else 0


func start_years() -> int:
	return AGES[age_seg.selected] if age_seg != null else AGES[DEFAULT_AGE]


## Le bandeau du bas montre la plante `i` : nom, catégorie et famille, accroche.
func show_info(i: int) -> void:
	if info_name == null or i < 0 or i >= _ids.size():
		return
	var fam: String = _families[i]
	info_name.text = "%s  ·  %s%s" % [_names[i], _cats[i], ("  ·  " + fam) if fam != "" else ""]
	info_text.text = accroche(_ids[i])


func _fit_columns() -> void:
	if grid == null:
		return
	var w: float = size.x - 64.0 - 14.0
	grid.columns = maxi(1, int((w + 14.0) / (CARD_W + 14.0)))


## Une fiche : un aplat de la couleur de sa famille, la plante en grand, le nom commun et le nom latin.
## Survol ou focus : un contour sombre, et l'accroche au bas de l'écran. Clic ou Entrée : `picked`.
func _card(i: int) -> Control:
	var id: String = _ids[i]
	var col: Color = card_color(i)
	var card: PanelContainer = PanelContainer.new()
	card.name = "Fiche_" + id
	card.custom_minimum_size = Vector2(CARD_W, 0)
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal: StyleBoxFlat = UiStyle.box(col, col, 3, 10.0, 10.0)
	normal.set_corner_radius_all(4)
	var lit: StyleBoxFlat = UiStyle.box(col.lightened(0.12), CARD_INK, 3, 10.0, 10.0)
	lit.set_corner_radius_all(4)
	card.add_theme_stylebox_override("panel", normal)
	card.mouse_entered.connect(func() -> void:
		card.add_theme_stylebox_override("panel", lit)
		show_info(i))
	card.mouse_exited.connect(func() -> void:
		if not card.has_focus():
			card.add_theme_stylebox_override("panel", normal))
	card.focus_entered.connect(func() -> void:
		card.add_theme_stylebox_override("panel", lit)
		show_info(i)
		_scroll.ensure_control_visible(card))
	card.focus_exited.connect(func() -> void: card.add_theme_stylebox_override("panel", normal))
	card.gui_input.connect(func(ev: InputEvent) -> void:
		var click: bool = ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed \
			and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
		if click or ev.is_action_pressed("ui_accept"):
			card.accept_event()
			picked.emit(i))
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(v)
	var pic: TextureRect = TextureRect.new()
	pic.name = "Miniature"
	pic.texture = load_thumb_tight(id)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pic.custom_minimum_size = Vector2(CARD_W - 20.0, CARD_PIC_H)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(pic)
	var name_l: Label = UiStyle.serif_label(_names[i], 18, CARD_INK, 700)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_l.custom_minimum_size = Vector2(CARD_W - 20.0, 0)
	v.add_child(name_l)
	var lat: Label = UiStyle.serif_label(_latin[i], 14, CARD_INK_DIM, 400, true)
	lat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(lat)
	for c: Node in [name_l, lat]:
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
	count_label.text = "%d plante%s · couleur de la fiche : la famille · un clic ouvre la plante en 3D" % [n, "" if n == 1 else "s"]
	if _scroll != null:
		_scroll.scroll_vertical = 0
	return n


## Choisit la catégorie `name` ("" : toutes) et la famille `family` ("" : toutes) ; renvoie le nombre de fiches.
func set_filters(name: String, family: String) -> int:
	cat_seg.select(_cat_names.find(name) + 1 if name != "" else 0)
	family_menu.select(_family_names.find(family) + 1 if family != "" else 0)
	return apply_filters()


## Donne le focus à la fiche de l'espèce par défaut si elle est visible (Entrée la plante aussitôt), sinon à la
## première fiche visible.
func focus_first() -> void:
	var target: Control = null
	var d: int = _default_index()
	if d < cards.size() and cards[d].visible:
		target = cards[d]
	else:
		for c: Control in cards:
			if c.visible:
				target = c
				break
	if target == null:
		return
	UiStyle.focus_later(target)
	for k: int in 3:  # une fois la grille placée, la fiche est amenée à l'écran
		await get_tree().process_frame
	if is_instance_valid(target) and is_instance_valid(_scroll):
		_scroll.ensure_control_visible(target)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		closed.emit()
		get_viewport().set_input_as_handled()
