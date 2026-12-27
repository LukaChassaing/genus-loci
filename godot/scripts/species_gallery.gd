class_name SpeciesGallery
extends Control
## Choix de la plante du mode libre (« Mode libre » au menu ouvre cet écran, un clic sur une fiche plante l'espèce en 3D).
## Sur papier (le mode papier de l'atelier, UiStyle.paper_theme), une fiche par plante du registre : son rameau
## détouré tiré du moteur (`res://art/galerie/rameaux/<id>.webp`, une fleur, un fruit ou une pousse feuillée,
## précalculé par scripts/galerie_rameaux.sh ; une planche de potager garde la miniature de son port,
## `res://art/galerie/<id>.webp`), le nom commun, le nom latin, deux étiquettes (la famille, l'organe montré).
## Au survol ou au focus, la fiche se soulève, le rameau bouge au vent (un shader) et passe à son autre organe
## (`<id>_2.webp`, la fleur après le fruit ou l'inverse). L'accroche de la plante survolée ou sélectionnée (deux
## phrases sourcées, `res://data/galerie/accroches.json`) s'affiche au bas de l'écran, avec le sol et l'âge de départ
## (réglés une fois, gardés pour les fiches suivantes). Filtres par catégorie et par famille (data/taxonomy.ron, par le
## genre). Choisir une fiche couvre l'écran d'une carte « la plante pousse » (la 3D se construit derrière, l'écran
## reste figé sur elle), puis émet `picked` avec l'index de la plante. Rien n'est propre à une espèce.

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
## Départ : l'âge de la plante à l'arrivée en 3D (en années ; 0 : la graine). 40 ans par défaut.
const AGES: Array[int] = [0, 10, 40, 100]
const AGE_LABELS: Array[String] = ["Graine", "10 ans", "40 ans", "100 ans"]
const DEFAULT_AGE: int = 2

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
	center.add_theme_constant_override("margin_bottom", 6)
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

	# Bas de l'écran, sous un filet : l'accroche de la plante survolée, puis le départ (sol, âge).
	var rule: ColorRect = ColorRect.new()
	rule.color = Color(UiStyle.P_LINE, 0.6)
	rule.custom_minimum_size = Vector2(0, 1)
	v.add_child(rule)
	var foot: HBoxContainer = HBoxContainer.new()
	foot.name = "Galerie_Depart"
	foot.add_theme_constant_override("separation", 24)
	v.add_child(foot)
	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	foot.add_child(info)
	info_name = UiStyle.serif_label("", 17, NAME_INK, 700)
	info.add_child(info_name)
	info_text = UiStyle.serif_label("", 14, UiStyle.P_INK)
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
	opts.add_child(UiStyle.caps_label("Sol", 12, UiStyle.P_DIM))
	soil_option = _option("Galerie_Sol", Vector2(230, 32), 14)
	for k: int in soils.size():
		soil_option.add_item(Hud.SOIL_LABELS[k] if k < Hud.SOIL_LABELS.size() else soils[k])
	soil_option.select(clampi(_soil_keep, 0, soils.size() - 1))
	soil_option.item_selected.connect(func(k: int) -> void: _soil_keep = k)
	opts.add_child(soil_option)
	opts.add_child(UiStyle.caps_label("Âge", 12, UiStyle.P_DIM))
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
	return soil_option.selected if soil_option != null else 0


func start_years() -> int:
	return AGES[age_seg.selected] if age_seg != null else AGES[DEFAULT_AGE]


## Le bas de l'écran montre la plante `i` : nom, catégorie et famille, accroche.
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
## étiquettes. Survol ou focus : la fiche se soulève, le rameau bouge et passe à son autre organe, l'accroche au bas
## de l'écran. Clic ou Entrée : choose().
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
		if not cards[i].has_focus():
			_lit(i, false))
	card.focus_entered.connect(func() -> void:
		_lit(i, true)
		_scroll.ensure_control_visible(cards[i]))
	card.focus_exited.connect(func() -> void: _lit(i, false))
	card.gui_input.connect(func(ev: InputEvent) -> void:
		var click: bool = ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed \
			and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
		if click or ev.is_action_pressed("ui_accept"):
			cards[i].accept_event()
			choose(i))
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
	tile.add_theme_stylebox_override("panel", _tile_box(on, on and card.has_focus()))
	if on:
		_hover = i
		show_info(i)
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
	count_label.text = "%d plante%s · un clic ouvre la plante en 3D" % [n, "" if n == 1 else "s"]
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
		closed.emit()
		get_viewport().set_input_as_handled()
