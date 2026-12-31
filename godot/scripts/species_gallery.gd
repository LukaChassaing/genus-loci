class_name SpeciesGallery
extends Control
## Choix de la plante du mode libre (« Mode libre » au menu ouvre cet écran).
## Sur papier (le mode papier de l'atelier, UiStyle.paper_theme), une fiche par plante du registre : son rameau
## détouré tiré du moteur (`res://art/galerie/rameaux/<id>.webp`, une fleur, un fruit ou une pousse feuillée,
## précalculé par scripts/galerie_rameaux.sh ; une planche de potager garde la miniature de son port,
## `res://art/galerie/<id>.webp`), le nom commun, le nom latin, deux étiquettes (la famille, l'organe montré).
## Au survol ou au focus, la fiche se soulève, le rameau bouge au vent (un shader) et passe à son autre organe
## (`<id>_2.webp`, la fleur après le fruit ou l'inverse). Filtres par catégorie et par famille (data/taxonomy.ron, par
## le genre). Trois temps :
##  1. un clic (ou Entrée) sélectionne la fiche : un volet monte au bas de l'écran, avec le nom, la catégorie, la
##     famille et l'accroche (deux phrases sourcées, `res://data/galerie/accroches.json`) ;
##  2. « Choisir » (ou un second clic sur la fiche) ouvre l'écran du départ : le sol et l'âge de la plante à l'arrivée
##     (gardés d'une ouverture à l'autre) ;
##  3. « Planter » couvre l'écran d'une carte « la plante pousse » (la 3D se construit derrière), puis émet `picked`.
## Échap revient d'un temps en arrière. Rien n'est propre à une espèce.

signal picked(index: int)
signal closed

const ACCROCHES_PATH: String = "res://data/galerie/accroches.json"
const THUMB_DIR: String = "res://art/galerie"
const SPRIG_DIR: String = "res://art/galerie/rameaux"
const CARD_W: float = 214.0
const CARD_PIC: float = 196.0
## Encres et papiers des fiches (le papier de l'atelier, UiStyle.P_*).
const TILE: Color = Color(0.915, 0.875, 0.775)        # le fond de l'image, un ton sous le papier
const NAME_INK: Color = Color(0.17, 0.38, 0.13)       # le nom commun, encre verte
const TAG_BG: Color = Color(0.52, 0.38, 0.20, 0.14)
## L'organe montré, en étiquette.
const ORGAN_TAGS: Dictionary = {"fleur": "En fleurs", "fruit": "En fruits", "feuille": "Rameau feuillé"}
## Soulèvement de la fiche survolée (px) et durée de l'effet (s).
const LIFT: float = 7.0
const LIFT_S: float = 0.18
const ALL: String = "Toutes"
## Départ : l'âge de la plante à l'arrivée en 3D (en années ; 0 : la graine). 10 ans par défaut (2026-12-29 : un arbre jeune, la scène aérée).
const AGES: Array[int] = [0, 10, 40, 100]
const AGE_LABELS: Array[String] = ["Graine", "10 ans", "40 ans", "100 ans"]
const DEFAULT_AGE: int = 1
## « Planter un plant » (MyPlantsScreen, AddPlantFlow) : un plant déjà formé, sans la graine.
const PLANT_AGES: Array[int] = [10, 40, 100]
const PLANT_AGE_LABELS: Array[String] = ["10 ans", "40 ans", "100 ans"]

static var _data: Dictionary = {}
static var _loaded: bool = false
static var _organs: Dictionary = {}
static var _organs_loaded: bool = false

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
var soil_seg: Segmented
var age_seg: Segmented
## Pourquoi la galerie est ouverte (AddPlantFlow) : "" (le choix complet, graine ou âge), "graine" (pas d'âge : le
## tirage se fait dans « Mes plantes »), "plant" (10, 40 ou 100 ans, conforme à la fiche), "ogm" (une graine, puis
## l'éditeur de génome).
var purpose: String = ""
var _age_caps: Label
var selected: int = -1                  # la fiche sélectionnée (-1 : aucune)
var sheet: PanelContainer               # le volet du bas : la plante sélectionnée
var info_name: Label
var info_meta: Label                    # catégorie, famille
var info_text: Label                    # l'accroche
var _sheet_pic: TextureRect
var depart: Control                     # l'écran du départ (sol, âge), par-dessus la grille
var _depart_pic: TextureRect
var _depart_name: Label
var _depart_latin: Label
var _depart_meta: Label
var _depart_text: Label
var _planter: Button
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


## Les organes des rameaux : {id: [organe de <id>.webp, organe de <id>_2.webp]} ; [] pour une plante sans rameau.
static func organs(id: String) -> Array:
	if not _organs_loaded:
		_organs_loaded = true
		var path: String = ProjectSettings.globalize_path(SPRIG_DIR.path_join("rameaux.json"))
		if FileAccess.file_exists(path):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if d is Dictionary:
				_organs = d
	var o: Variant = _organs.get(id, [])
	return o if o is Array else []


## Chemin absolu du rameau de `id` (`second` : l'autre organe) ; le fichier peut manquer.
static func sprig_path(id: String, second: bool = false) -> String:
	return ProjectSettings.globalize_path("%s/%s%s.webp" % [SPRIG_DIR, id, "_2" if second else ""])


## Le rameau de `id`, sinon la miniature de son port (planche de potager), sinon null.
static func load_picture(id: String, second: bool = false) -> Texture2D:
	var path: String = sprig_path(id, second)
	if FileAccess.file_exists(path):
		var img: Image = Image.load_from_file(path)
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			return ImageTexture.create_from_image(img)
	return null if second else load_thumb_tight(id)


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

var _launch: Control = null              # la carte « la plante pousse », après un choix
var _hover: int = -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var was: bool = UiStyle.paper
	UiStyle.paper = true
	theme = UiStyle.paper_theme()
	_build()
	UiStyle.paper = was


func _build() -> void:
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

	# Le papier : un grain fin et un léger voile sur les bords, dessinés par la carte graphique.
	var bg: ColorRect = ColorRect.new()
	bg.name = "Papier"
	bg.color = UiStyle.P_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pm: ShaderMaterial = ShaderMaterial.new()
	pm.shader = _paper_shader()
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
	var title: Label = UiStyle.serif_label("Choisir une plante", 30, UiStyle.P_INK, 700)
	head.add_child(title)
	count_label = UiStyle.serif_label("", 15, UiStyle.P_DIM, 400, true)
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
	family_menu = _option("Galerie_Familles", Vector2(210, 34), 15)
	family_menu.clip_text = true
	family_menu.fit_to_longest_item = false
	family_menu.add_item("Toutes les familles")
	for f: String in _family_names:
		family_menu.add_item("%s (%d)" % [f, _families.count(f)])
	family_menu.item_selected.connect(func(_k: int) -> void: apply_filters())
	filters.add_child(family_menu)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_scroll)
	var center: MarginContainer = MarginContainer.new()  # de l'air au-dessus : la fiche se soulève
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("margin_top", int(LIFT) + 2)
	center.add_theme_constant_override("margin_bottom", 150)  # la dernière rangée passe au-dessus du volet
	_scroll.add_child(center)
	grid = GridContainer.new()
	grid.name = "Galerie_Grille"
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 18)
	center.add_child(grid)
	for i: int in _ids.size():
		var c: Control = _card(i)
		grid.add_child(c)
		cards.append(c)

	_build_sheet()
	_build_depart(soils)

	resized.connect(_fit_columns)
	_fit_columns()
	apply_filters()


func _option(n: String, min_size: Vector2, fs: int) -> OptionButton:
	var o: OptionButton = OptionButton.new()
	o.name = n
	o.custom_minimum_size = min_size
	o.add_theme_font_override("font", UiStyle.font())
	o.add_theme_font_size_override("font_size", fs)
	UiStyle.apply_button(func(k: String, sb: StyleBox) -> void: o.add_theme_stylebox_override(k, sb),
		func(k: String, c: Color) -> void: o.add_theme_color_override(k, c), 8.0, 4.0)
	return o


## Index de l'espèce par défaut du moteur (le chêne pédonculé), celle qui a le focus à l'ouverture.
func _default_index() -> int:
	return clampi(TreeSim.new().get_default_species(), 0, maxi(0, _ids.size() - 1))


## Sol choisi (index du moteur) et âge de départ (années) pour la plante choisie.
func start_soil() -> int:
	return soil_seg.selected if soil_seg != null else _soil_keep


func start_years() -> int:
	if purpose in ["graine", "ogm"]:
		return 0
	if purpose == "plant":
		return PLANT_AGES[clampi(age_seg.selected if age_seg != null else 0, 0, PLANT_AGES.size() - 1)]
	return AGES[age_seg.selected] if age_seg != null else AGES[_age_keep]


func _age_segmented() -> Segmented:
	var seg: Segmented
	if purpose == "plant":
		seg = Segmented.new().setup(PLANT_AGE_LABELS, 0, PLANT_AGE_LABELS.size(), 15)
	else:
		seg = Segmented.new().setup(AGE_LABELS, _age_keep, AGE_LABELS.size(), 15)
		seg.picked.connect(func(k: int) -> void: _age_keep = k)
	seg.name = "Galerie_Age"
	return seg


## Change le but de la galerie (voir `purpose`) : le choix d'âge et le bouton du départ suivent.
func set_purpose(p: String) -> void:
	purpose = p
	if age_seg != null:
		var parent: Node = age_seg.get_parent()
		var at: int = age_seg.get_index()
		age_seg.queue_free()
		age_seg = _age_segmented()
		parent.add_child(age_seg)
		parent.move_child(age_seg, at)
		age_seg.visible = p in ["", "plant"]
		_age_caps.visible = age_seg.visible
	if _planter != null:
		_planter.text = {"graine": "Semer", "ogm": "Ouvrir l'éditeur"}.get(p, "Planter")


## Un bouton plein, à l'encre du papier : l'action qui fait avancer (Choisir, Planter).
func _primary(text: String, n: String, fs: int) -> Button:
	var b: Button = UiStyle.button(text, fs, HORIZONTAL_ALIGNMENT_CENTER)
	b.name = n
	for st: String in ["normal", "hover", "pressed", "focus"]:
		var c: Color = UiStyle.P_ACCENT.lightened(0.12) if st == "hover" or st == "focus" else UiStyle.P_ACCENT
		var sb: StyleBoxFlat = UiStyle.box(c, UiStyle.P_INK if st == "focus" else c, 2 if st == "focus" else 0, 22.0, 9.0)
		sb.set_corner_radius_all(8)
		sb.anti_aliasing = true
		b.add_theme_stylebox_override(st, sb)
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, UiStyle.P_BG)
	return b


## Le carreau d'une grande image (le volet, le départ) : le rameau, au vent.
func _big_pic(n: String, px: float) -> PanelContainer:
	var tile: PanelContainer = PanelContainer.new()
	tile.name = n
	tile.custom_minimum_size = Vector2(px, px)
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_theme_stylebox_override("panel", _tile_box(false, false))
	var pics: Control = Control.new()
	pics.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(pics)
	var pic: TextureRect = _pic("Image", null)
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = _sway_shader()
	mat.set_shader_parameter("amp", 0.7)
	pic.material = mat
	pics.add_child(pic)
	return tile


## Le volet du bas (caché tant que rien n'est sélectionné) : l'image, le nom, la catégorie et la famille, l'accroche,
## « Choisir ».
func _build_sheet() -> void:
	var layer: MarginContainer = MarginContainer.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_theme_constant_override("margin_bottom", 16)
	add_child(layer)
	var col: VBoxContainer = VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(col)
	var spacer: Control = Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)
	sheet = PanelContainer.new()
	sheet.name = "Selection"
	sheet.visible = false
	sheet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sheet.custom_minimum_size = Vector2(860, 0)
	var sb: StyleBoxFlat = UiStyle.box(UiStyle.P_BG.lightened(0.25), Color(UiStyle.P_LINE, 0.35), 1, 16.0, 14.0)
	sb.set_corner_radius_all(16)
	sb.anti_aliasing = true
	sb.shadow_color = Color(0.30, 0.20, 0.08, 0.28)
	sb.shadow_size = 22
	sb.shadow_offset = Vector2(0, 6)
	sheet.add_theme_stylebox_override("panel", sb)
	col.add_child(sheet)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	sheet.add_child(row)
	var tile: PanelContainer = _big_pic("Carreau", 112.0)
	_sheet_pic = tile.get_child(0).get_node("Image")
	row.add_child(tile)
	var txt: VBoxContainer = VBoxContainer.new()
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt.alignment = BoxContainer.ALIGNMENT_CENTER
	txt.add_theme_constant_override("separation", 2)
	row.add_child(txt)
	info_name = UiStyle.serif_label("", 22, NAME_INK, 700)
	txt.add_child(info_name)
	info_meta = UiStyle.caps_label("", 12, UiStyle.P_DIM)
	txt.add_child(info_meta)
	info_text = UiStyle.serif_label("", 15, UiStyle.P_INK)
	info_text.name = "Accroche"
	info_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_text.max_lines_visible = 3
	txt.add_child(info_text)
	var choose_b: Button = _primary("Choisir  ›", "Galerie_Choisir", 17)
	choose_b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	choose_b.pressed.connect(func() -> void:
		if selected >= 0:
			open_depart(selected))
	row.add_child(choose_b)


## L'écran du départ (caché) : la plante en grand à gauche ; à droite son nom, son accroche, le sol, l'âge, « Planter ».
func _build_depart(soils: PackedStringArray) -> void:
	depart = ColorRect.new()
	depart.name = "Depart"
	(depart as ColorRect).color = UiStyle.P_BG
	depart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	depart.visible = false
	var pm: ShaderMaterial = ShaderMaterial.new()
	pm.shader = _paper_shader()
	depart.material = pm
	add_child(depart)
	var back: Button = UiStyle.button("‹  Autre plante", 15, HORIZONTAL_ALIGNMENT_CENTER)
	back.name = "Depart_Retour"
	back.position = Vector2(32, 18)
	back.custom_minimum_size = Vector2(150, 34)
	back.pressed.connect(close_depart)
	depart.add_child(back)
	var c: CenterContainer = CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	depart.add_child(c)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 48)
	c.add_child(row)
	var tile: PanelContainer = _big_pic("Carreau", 380.0)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_depart_pic = tile.get_child(0).get_node("Image")
	row.add_child(tile)
	var v: VBoxContainer = VBoxContainer.new()
	v.custom_minimum_size = Vector2(470, 0)
	v.add_theme_constant_override("separation", 4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(v)
	_depart_name = UiStyle.serif_label("", 34, NAME_INK, 700)
	_depart_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_depart_name)
	_depart_latin = UiStyle.serif_label("", 18, UiStyle.P_DIM, 400, true)
	v.add_child(_depart_latin)
	_depart_meta = UiStyle.caps_label("", 12, UiStyle.P_DIM)
	v.add_child(_depart_meta)
	_depart_text = UiStyle.serif_label("", 15, UiStyle.P_INK)
	_depart_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_depart_text.custom_minimum_size = Vector2(470, 0)
	v.add_child(_depart_text)
	for gap_h: int in [14]:
		var gap: Control = Control.new()
		gap.custom_minimum_size = Vector2(0, gap_h)
		v.add_child(gap)
	v.add_child(UiStyle.caps_label("Sol", 12, UiStyle.P_DIM))
	var soil_labels: Array = []
	for k: int in soils.size():
		soil_labels.append(Hud.SOIL_LABELS[k] if k < Hud.SOIL_LABELS.size() else soils[k])
	soil_seg = Segmented.new().setup(soil_labels, clampi(_soil_keep, 0, soils.size() - 1), 2, 15)
	soil_seg.name = "Galerie_Sol"
	soil_seg.picked.connect(func(k: int) -> void: _soil_keep = k)
	v.add_child(soil_seg)
	var gap2: Control = Control.new()
	gap2.custom_minimum_size = Vector2(0, 6)
	v.add_child(gap2)
	_age_caps = UiStyle.caps_label("Âge de départ", 12, UiStyle.P_DIM)
	v.add_child(_age_caps)
	age_seg = _age_segmented()
	v.add_child(age_seg)
	var gap3: Control = Control.new()
	gap3.custom_minimum_size = Vector2(0, 16)
	v.add_child(gap3)
	_planter = _primary("Planter", "Galerie_Planter", 20)
	_planter.custom_minimum_size = Vector2(0, 46)
	_planter.pressed.connect(func() -> void:
		if selected >= 0:
			choose(selected))
	v.add_child(_planter)


## Catégorie et famille de la plante `i`, en une ligne.
func _meta(i: int) -> String:
	return _cats[i] + (("  ·  " + _families[i]) if _families[i] != "" else "")


## Le volet du bas montre la plante `i` : image, nom, catégorie et famille, accroche.
func show_info(i: int) -> void:
	if info_name == null or i < 0 or i >= _ids.size():
		return
	info_name.text = _names[i]
	info_meta.text = _meta(i).to_upper()
	info_text.text = accroche(_ids[i])
	_sheet_pic.texture = load_picture(_ids[i])


## Sélectionne la fiche `i` (le volet monte) ; une fiche déjà sélectionnée ouvre le départ.
func select(i: int) -> void:
	if i < 0 or i >= cards.size():
		return
	if i == selected:
		open_depart(i)
		return
	var old: int = selected
	selected = i
	if old >= 0:
		_lit(old, cards[old].has_focus() or _hover == old)
	_lit(i, true)
	show_info(i)
	if not sheet.visible:
		sheet.visible = true
		sheet.modulate.a = 0.0
		sheet.create_tween().tween_property(sheet, "modulate:a", 1.0, LIFT_S)
	_keep_above_sheet(i)


## Fait défiler la grille si le volet cache la fiche `i` (une image plus tard : le volet est alors placé).
func _keep_above_sheet(i: int) -> void:
	await get_tree().process_frame
	if not is_instance_valid(sheet) or selected != i or not sheet.visible:
		return
	var over: float = cards[i].get_global_rect().end.y - sheet.get_global_rect().position.y + 12.0
	if over > 0.0:
		_scroll.scroll_vertical += int(over)


## Retire la sélection (le volet descend).
func deselect() -> void:
	var old: int = selected
	selected = -1
	sheet.visible = false
	if old >= 0:
		_lit(old, cards[old].has_focus())


## L'écran du départ pour la plante `i` (sélectionnée au passage).
func open_depart(i: int) -> void:
	if i != selected:
		select(i)
	_depart_pic.texture = load_picture(_ids[i])
	_depart_name.text = _names[i]
	_depart_latin.text = _latin[i]
	_depart_meta.text = _meta(i).to_upper()
	_depart_text.text = accroche(_ids[i])
	age_seg.visible = purpose in ["", "plant"]
	_age_caps.visible = age_seg.visible
	_planter.text = {"graine": "Semer", "ogm": "Ouvrir l'éditeur"}.get(purpose, "Planter")
	depart.visible = true
	depart.modulate.a = 0.0
	depart.create_tween().tween_property(depart, "modulate:a", 1.0, LIFT_S)
	UiStyle.focus_later(_planter)


## Revient à la grille, la fiche toujours sélectionnée.
func close_depart() -> void:
	depart.visible = false
	if selected >= 0 and cards[selected].visible:
		UiStyle.focus_later(cards[selected])


func _fit_columns() -> void:
	if grid == null:
		return
	var w: float = size.x - 64.0 - 14.0
	grid.columns = maxi(1, int((w + 22.0) / (CARD_W + 22.0)))


## Les étiquettes de la plante `i` : sa famille, l'organe que montre son rameau.
func tags(i: int) -> PackedStringArray:
	var t: PackedStringArray = PackedStringArray()
	if _families[i] != "":
		t.append(_families[i])
	var o: Array = organs(_ids[i])
	if not o.is_empty():
		t.append(String(ORGAN_TAGS.get(String(o[0]), "")))
	return t


## Une fiche : le rameau sur un carreau de papier un ton plus sombre, le nom commun en encre verte, le nom latin, les
## étiquettes. Survol ou focus : la fiche se soulève, le rameau bouge et passe à son autre organe. Clic ou Entrée :
## select() (une seconde fois, ou double clic : le départ).
func _card(i: int) -> Control:
	var id: String = _ids[i]
	var card: Control = Control.new()
	card.name = "Fiche_" + id
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var body: VBoxContainer = VBoxContainer.new()
	body.name = "Corps"
	body.add_theme_constant_override("separation", 2)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(body)
	var tile: PanelContainer = PanelContainer.new()
	tile.name = "Carreau"
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.custom_minimum_size = Vector2(CARD_W, CARD_PIC)
	tile.add_theme_stylebox_override("panel", _tile_box(false, false))
	body.add_child(tile)
	var pics: Control = Control.new()
	pics.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(pics)
	var pic: TextureRect = _pic("Miniature", load_picture(id))
	pics.add_child(pic)
	var alt: TextureRect = _pic("Autre", null)  # l'autre organe, chargé au premier survol
	alt.modulate.a = 0.0
	pics.add_child(alt)
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0, 6)
	body.add_child(gap)
	var name_l: Label = UiStyle.serif_label(_names[i], 18, NAME_INK, 700)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_l.custom_minimum_size = Vector2(CARD_W, 0)
	body.add_child(name_l)
	var lat: Label = UiStyle.serif_label(_latin[i], 14, UiStyle.P_DIM, 400, true)
	lat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lat.custom_minimum_size = Vector2(CARD_W, 0)
	body.add_child(lat)
	var tag_row: HFlowContainer = HFlowContainer.new()
	tag_row.name = "Etiquettes"
	tag_row.add_theme_constant_override("h_separation", 6)
	tag_row.add_theme_constant_override("v_separation", 4)
	tag_row.custom_minimum_size = Vector2(CARD_W, 0)
	body.add_child(tag_row)
	for t: String in tags(i):
		if t == "":
			continue
		var tl: Label = UiStyle.serif_label(t, 13, UiStyle.P_DIM)
		var tb: StyleBoxFlat = UiStyle.box(TAG_BG, Color(0, 0, 0, 0), 0, 7.0, 2.0)
		tb.set_corner_radius_all(4)
		tl.add_theme_stylebox_override("normal", tb)
		tag_row.add_child(tl)
	for c: Control in [name_l, lat, tag_row]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# La fiche prend la taille de son corps (Control simple : le conteneur ne replace pas le corps quand il se soulève).
	body.minimum_size_changed.connect(_fit_card.bind(card))
	_fit_card(card)
	# Les fonctions ne capturent que l'index (la fiche se retrouve par `cards`) : à la fermeture du jeu, la fiche qui
	# avait le focus le perd alors qu'elle est déjà libérée.
	card.mouse_entered.connect(func() -> void: _lit(i, true))
	card.mouse_exited.connect(func() -> void:
		if _hover == i:
			_hover = -1
		if not cards[i].has_focus() and i != selected:
			_lit(i, false))
	card.focus_entered.connect(func() -> void:
		_lit(i, true)
		_scroll.ensure_control_visible(cards[i]))
	card.focus_exited.connect(func() -> void:
		if i != selected:
			_lit(i, false))
	card.gui_input.connect(func(ev: InputEvent) -> void:
		var click: bool = ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed \
			and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
		if click and (ev as InputEventMouseButton).double_click:
			cards[i].accept_event()
			open_depart(i)
		elif click or ev.is_action_pressed("ui_accept"):
			cards[i].accept_event()
			select(i))
	return card


func _fit_card(card: Control) -> void:
	if is_instance_valid(card):
		card.custom_minimum_size = (card.get_node("Corps") as Control).get_combined_minimum_size()


func _pic(n: String, tex: Texture2D) -> TextureRect:
	var pic: TextureRect = TextureRect.new()
	pic.name = n
	pic.texture = tex
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pic.offset_left = 8.0
	pic.offset_top = 8.0
	pic.offset_right = -8.0
	pic.offset_bottom = -8.0
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic


## Le carreau de l'image : papier un ton plus sombre, coins ronds, ombre douce (plus grande et plus basse soulevé).
static func _tile_box(up: bool, focus: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat = UiStyle.box(TILE.lightened(0.05) if up else TILE, UiStyle.P_ACCENT if focus else Color(0, 0, 0, 0), 2 if focus else 0, 0.0, 0.0)
	sb.set_corner_radius_all(14)
	sb.anti_aliasing = true
	sb.shadow_color = Color(0.30, 0.20, 0.08, 0.26 if up else 0.16)
	sb.shadow_size = 16 if up else 6
	sb.shadow_offset = Vector2(0, 7 if up else 2)
	return sb


## Allume (survol, focus) ou éteint la fiche `i`.
func _lit(i: int, on: bool) -> void:
	if not is_inside_tree() or i >= cards.size() or not is_instance_valid(cards[i]) or not cards[i].is_inside_tree():
		return
	var card: Control = cards[i]
	var body: Control = card.get_node("Corps")
	var tile: PanelContainer = body.get_node("Carreau")
	var alt: TextureRect = tile.get_child(0).get_node("Autre")
	var pic: TextureRect = tile.get_child(0).get_node("Miniature")
	tile.add_theme_stylebox_override("panel", _tile_box(on, i == selected or (on and card.has_focus())))
	if on:
		_hover = i
		if alt.texture == null and not alt.has_meta("tried"):
			alt.set_meta("tried", true)
			alt.texture = load_picture(_ids[i], true)
	var tw: Tween = card.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(body, "position:y", -LIFT if on else 0.0, LIFT_S)
	if alt.texture != null:
		tw.tween_property(alt, "modulate:a", 1.0 if on else 0.0, LIFT_S * 3.0)
		tw.tween_property(pic, "modulate:a", 0.0 if on else 1.0, LIFT_S * 3.0)
	# Le vent : seulement sur la fiche allumée (un matériau à la fois).
	for t: TextureRect in [pic, alt]:
		if on:
			var mat: ShaderMaterial = ShaderMaterial.new()
			mat.shader = _sway_shader()
			t.material = mat
			tw.tween_method(func(a: float) -> void: mat.set_shader_parameter("amp", a), 0.0, 1.0, LIFT_S * 4.0)
		else:
			t.material = null


## Choisit la plante `i` : la carte « la plante pousse » couvre l'écran (rendue avant que la 3D ne se construise),
## puis `picked`.
func choose(i: int) -> void:
	if _launch != null:
		return
	if purpose == "graine":
		picked.emit(i)  # le tirage de la graine se fait dans « Mes plantes » (AddPlantFlow)
		return
	show_launch(i)
	for k: int in 2:  # deux images : la carte est à l'écran pendant que la 3D se construit
		await get_tree().process_frame
	picked.emit(i)


## Montre la carte « la plante pousse » de la plante `i` (sans la choisir : captures).
func show_launch(i: int) -> void:
	_launch = _launch_card(i)
	add_child(_launch)


func _launch_card(i: int) -> Control:
	var veil: ColorRect = ColorRect.new()
	veil.name = "Plantation"
	veil.color = UiStyle.P_BG
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pm: ShaderMaterial = ShaderMaterial.new()
	pm.shader = _paper_shader()
	veil.material = pm
	var c: CenterContainer = CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.add_child(c)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	c.add_child(v)
	var pic: TextureRect = TextureRect.new()
	pic.texture = load_picture(_ids[i])
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(340, 340)
	v.add_child(pic)
	var n: Label = UiStyle.serif_label(_names[i], 30, NAME_INK, 700)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	var y: int = start_years()
	var what: String = "La graine est semée…" if y == 0 else "La plante pousse jusqu'à %d ans…" % y
	var l: Label = UiStyle.serif_label(what, 17, UiStyle.P_DIM, 400, true)
	l.name = "Pousse"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	return veil


## Le grain du papier : bruit fin et voile sombre vers les bords.
static func _paper_shader() -> Shader:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type canvas_item;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 px = FRAGCOORD.xy;
	float g = h(floor(px)) * 0.6 + h(floor(px * 0.25)) * 0.4;
	vec2 q = SCREEN_UV - 0.5;
	float vign = smoothstep(0.35, 0.85, length(q * vec2(1.0, 0.8)));
	COLOR = vec4(COLOR.rgb * (0.975 + 0.035 * g) * (1.0 - 0.10 * vign), COLOR.a);
}
"""
	return sh


## Le vent sur le rameau de la fiche allumée : l'image ondule, plus loin du centre (le pied du rameau) que près.
static func _sway_shader() -> Shader:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type canvas_item;
uniform float amp = 0.0;
void fragment() {
	vec2 uv = UV;
	float d = length(uv - vec2(0.5));
	vec2 off = vec2(sin(TIME * 1.7 + uv.y * 5.0), 0.6 * cos(TIME * 1.3 + uv.x * 4.0)) * 0.012 * amp * d;
	COLOR = texture(TEXTURE, uv + off) * COLOR;
}
"""
	return sh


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
	if selected >= 0 and not cards[selected].visible:
		deselect()
	count_label.text = "%d plante%s · un clic pour voir la plante" % [n, "" if n == 1 else "s"]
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
	if visible and _launch == null and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		if depart.visible:
			close_depart()
		elif selected >= 0:
			deselect()
		else:
			closed.emit()
		get_viewport().set_input_as_handled()
