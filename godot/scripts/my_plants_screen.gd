class_name MyPlantsScreen
extends Control
## « Mes plantes » : la page du mode libre entre le menu principal et la galerie (TitleScreen.show_my_plants).
## À gauche, une colonne de papier : les plantes sauvegardées (user://saves/, TreeSim.list_saves : chaque plante du mode
## libre s'y écrit en quittant, SaveFlow.autosave), en tuiles (vignette de l'espèce, nom, âge, taille, coupes).
## Un clic reprend la plante (Game.load_save) ; « Supprimer » demande un second clic.
## À droite, une planche peinte (le jardin des plantes du joueur ou de la joueuse) ; le gros bouton « Ajouter une plante »
## est posé sur le carré de terre vide de la planche et ouvre la galerie.

signal opened(path: String)
signal new_plant
signal closed
## « + Ajouter une plante » (AddPlantFlow) : la galerie pour « graine », « plant » ou « ogm », ou une plante à lancer.
signal gallery_requested(purpose: String)
signal launch_requested(species: int, years: int, extra: Dictionary)

## La planche, et où poser le bouton dessus (centre, en fraction de l'image) : sur la terre vide.
const PLATE_PATH: String = "res://art/mes_plantes/jardin.jpg"
const PLATE_FALLBACK: String = "res://art/atelier/atelier_serres.jpg"
const ADD_ART: String = "res://art/mes_plantes/bouton_ajouter.png"
const BUTTON_AT: Vector2 = Vector2(0.56, 0.78)
const COLUMN_W: float = 420.0
const THUMB: float = 88.0
## Marge intérieure d'une tuile (tous côtés) et la case de la croix.
const TILE_PAD: int = UiStyle.SP_M
const DEL_SIZE: int = 24

## Le dossier lu (absolu) ; l'auto-test le pointe sur un dossier à part.
var dir: String = ""
var entries: Array = []
var cards: Array[Button] = []
var list_box: VBoxContainer
var empty_label: Label
var new_b: Button
var plate: TextureRect
var column: Control
var _fade: TextureRect
## Le parcours « Ajouter une plante », posé sur la planche.
var flow: AddPlantFlow
var _add_label: Label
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
	resized.connect(_fit)
	refresh()


func _build() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.color = UiStyle.P_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	# La planche, à droite (couvre sa zone, rognée au besoin).
	plate = TextureRect.new()
	plate.name = "Planche"
	var path: String = PLATE_PATH if ResourceLoader.exists(PLATE_PATH) else PLATE_FALLBACK
	plate.texture = load(path) as Texture2D
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.clip_contents = true
	add_child(plate)
	# Le bord gauche de la planche se fond dans le papier de la colonne.
	_fade = TextureRect.new()
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g: Gradient = Gradient.new()
	g.set_color(0, UiStyle.P_BG)
	g.set_color(1, Color(UiStyle.P_BG, 0.0))
	var gt: GradientTexture2D = GradientTexture2D.new()
	gt.gradient = g
	gt.width = 256
	gt.height = 4
	_fade.texture = gt
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(_fade)
	_build_column()
	_build_add_button()
	flow = AddPlantFlow.new()
	flow.gallery_requested.connect(func(p: String) -> void: gallery_requested.emit(p))
	flow.launch_requested.connect(func(i: int, y: int, x: Dictionary) -> void: launch_requested.emit(i, y, x))
	flow.open_requested.connect(func(path: String) -> void: opened.emit(path))
	flow.closed.connect(func() -> void:
		new_b.visible = true
		UiStyle.focus_later(new_b))
	add_child(flow)


func _build_column() -> void:
	var paper: ColorRect = ColorRect.new()
	paper.name = "Papier"
	paper.color = UiStyle.P_BG
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pm: ShaderMaterial = ShaderMaterial.new()
	pm.shader = SpeciesGallery._paper_shader()
	paper.material = pm
	column = paper
	add_child(paper)
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, UiStyle.GUTTER)
	paper.add_child(m)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", UiStyle.SP_L)
	m.add_child(v)
	var back: Button = UiStyle.button("‹  Retour", 15, HORIZONTAL_ALIGNMENT_CENTER)
	back.name = "Mes_plantes_Retour"
	back.custom_minimum_size = Vector2(110, 32)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.pressed.connect(func() -> void: closed.emit())
	v.add_child(back)
	v.add_child(UiStyle.serif_label("Mes plantes", 34, UiStyle.P_INK, 700))
	var rule: ColorRect = ColorRect.new()
	rule.color = Color(UiStyle.P_LINE, 0.45)
	rule.custom_minimum_size = Vector2(0, 1)
	v.add_child(rule)
	empty_label = UiStyle.serif_label("Aucune plante pour l'instant. Le bouton « Ajouter une plante », sur la planche, en choisit une dans la galerie.", 16, UiStyle.P_DIM, 400, true)
	empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_label.visible = false
	v.add_child(empty_label)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.name = "Mes_plantes_Liste"
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", UiStyle.SP_M)
	scroll.add_child(list_box)


## Le gros bouton sur la planche : un cartouche peint (bouton_ajouter.png, le « + » est dans l'image) et « Ajouter une plante ».
func _build_add_button() -> void:
	new_b = Button.new()
	new_b.name = "Mes_plantes_Nouvelle"
	new_b.focus_mode = Control.FOCUS_ALL
	new_b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		new_b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var art: TextureRect = TextureRect.new()
	art.name = "Cartouche"
	art.texture = load(ADD_ART) as Texture2D
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	new_b.add_child(art)
	_add_label = UiStyle.serif_label("Ajouter une plante", 30, Color(0.10, 0.07, 0.03), 800)
	# Un léger halo crème sous les lettres : le texte se détache des empâtements du cartouche.
	_add_label.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.88, 0.9))
	_add_label.add_theme_constant_override("outline_size", 6)
	_add_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	new_b.add_child(_add_label)
	new_b.mouse_entered.connect(func() -> void: _lift(true))
	new_b.mouse_exited.connect(func() -> void: _lift(new_b.has_focus()))
	new_b.focus_entered.connect(func() -> void: _lift(true))
	new_b.focus_exited.connect(func() -> void: _lift(false))
	new_b.pressed.connect(open_flow)
	add_child(new_b)


## Survol ou focus : le cartouche grossit un peu et s'éclaire.
func _lift(up: bool) -> void:
	new_b.pivot_offset = new_b.size * 0.5
	var tw: Tween = create_tween().set_parallel()
	tw.tween_property(new_b, "scale", Vector2.ONE * (1.05 if up else 1.0), 0.12)
	tw.tween_property(new_b, "modulate", Color(1.08, 1.06, 1.0) if up else Color.WHITE, 0.12)


## Place la colonne, la planche, le fondu et le bouton sur la terre vide (la planche est rognée pour couvrir sa zone).
func _fit() -> void:
	if plate == null:
		return
	var cw: float = roundf(clampf(size.x * 0.30, 340.0, COLUMN_W))
	column.position = Vector2.ZERO
	column.size = Vector2(cw, size.y)
	plate.position = Vector2(cw, 0)
	plate.size = Vector2(size.x - cw, size.y)
	if flow != null:
		flow.position = plate.position
		flow.size = plate.size
	_fade.position = Vector2(cw - 1, 0)
	_fade.size = Vector2(minf(140.0, plate.size.x * 0.15), size.y)
	var ts: Vector2 = plate.texture.get_size() if plate.texture != null else plate.size
	var s: float = maxf(plate.size.x / ts.x, plate.size.y / ts.y)
	var shown: Vector2 = ts * s
	var at: Vector2 = plate.position + (plate.size - shown) * 0.5 + BUTTON_AT * shown
	var bw: float = clampf(plate.size.x * 0.46, 460.0, 720.0)
	var bs: Vector2 = Vector2(bw, bw / 3.0)
	new_b.custom_minimum_size = bs
	# Le texte sur la partie lisse du cartouche (de 34 % à 95 % de la largeur, centrée à 55 % de la hauteur).
	_add_label.position = Vector2(bs.x * 0.29, bs.y * 0.27)
	_add_label.size = Vector2(bs.x * 0.64, bs.y * 0.56)
	_add_label.add_theme_font_size_override("font_size", int(bs.x * 0.068))
	var p: Vector2 = at - bs * 0.5
	var g: float = UiStyle.GUTTER
	p.x = clampf(p.x, cw + g, size.x - bs.x - g)
	p.y = clampf(p.y, g, size.y - bs.y - g)
	new_b.position = p
	new_b.size = bs


## Relit le dossier et refait les tuiles.
func refresh() -> void:
	entries = list_plants(dir)
	for c: Node in list_box.get_children():
		c.queue_free()
	cards.clear()
	for i: int in entries.size():
		var c: Button = _card(entries[i])
		list_box.add_child(c)
		cards.append(c)
	empty_label.visible = entries.is_empty()
	_fit()


## D'où vient la plante (AddPlantFlow) : « Croisement de A × B », « OGM, à partir de A », « Graine », « Plant ».
static func origin_line(e: Dictionary) -> String:
	var parents: PackedStringArray = PackedStringArray(e.get("parents", PackedStringArray()))
	match String(e.get("origin", "")):
		"graine":
			return "Graine"
		"plant":
			return "Plant conforme à l'espèce"
		"croisement":
			return "Croisement de %s" % " × ".join(parents) if parents.size() > 0 else "Croisement"
		"ogm":
			return "OGM, à partir de %s" % parents[0] if parents.size() > 0 else "OGM"
	return ""


## Ouvre « Ajouter une plante » sur la planche (le gros bouton s'efface).
func open_flow() -> void:
	new_b.visible = false
	flow.open(entries)


## Échap : le parcours « Ajouter une plante » d'abord. Vrai si traité.
func cancel() -> bool:
	return flow != null and flow.cancel()


## « 10 ans · 3,4 m · 2 coupes »
static func detail(e: Dictionary) -> String:
	var age: int = int(float(e.get("age", 0.0)))
	var bits: Array = ["semis" if age < 1 else "%d an%s" % [age, "s" if age > 1 else ""], "%s m" % UiStyle.num(float(e.get("height_m", 0.0)), 1)]
	var cuts: int = int(e.get("cuts", 0))
	if cuts > 0:
		bits.append("%d coupe%s" % [cuts, "s" if cuts > 1 else ""])
	return " · ".join(bits)


func _tile_box(up: bool) -> StyleBoxFlat:
	var s: StyleBoxFlat = UiStyle.box(UiStyle.P_BG.lightened(0.35 if up else 0.18), Color(UiStyle.P_ACCENT if up else UiStyle.P_LINE, 0.9 if up else 0.45), 2 if up else 1, 0, 0)
	s.set_corner_radius_all(6)
	s.anti_aliasing = true
	if up:
		s.shadow_color = Color(0.18, 0.10, 0.02, 0.22)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 2)
	return s


func _card(e: Dictionary) -> Button:
	var b: Button = Button.new()
	b.name = "Plante_" + String(e.get("file", "")).get_basename()
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.tooltip_text = "Reprendre « %s »" % String(e.get("name", ""))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for st: String in ["normal", "pressed"]:
		b.add_theme_stylebox_override(st, _tile_box(false))
	for st: String in ["hover", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, _tile_box(true))
	var h: HBoxContainer = HBoxContainer.new()
	h.name = "Corps"
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", UiStyle.SP_M)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Même marge de tous côtés ; à droite, la croix et un écart S en plus.
	h.offset_left = TILE_PAD
	h.offset_top = TILE_PAD
	h.offset_right = -(TILE_PAD + DEL_SIZE + UiStyle.SP_S)
	h.offset_bottom = -TILE_PAD
	b.add_child(h)
	var pic_box: PanelContainer = PanelContainer.new()
	pic_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic_box.custom_minimum_size = Vector2(THUMB, THUMB)
	pic_box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var tb: StyleBoxFlat = UiStyle.box(SpeciesGallery.TILE, Color(UiStyle.P_LINE, 0.35), 1, 2, 2)
	tb.set_corner_radius_all(4)
	pic_box.add_theme_stylebox_override("panel", tb)
	var pic: TextureRect = TextureRect.new()
	pic.texture = SpeciesGallery.load_picture(String(_id_of.get(String(e.get("species", "")), String(e.get("species", "")))))
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic_box.add_child(pic)
	h.add_child(pic_box)
	var body: VBoxContainer = VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", UiStyle.SP_XS)
	h.add_child(body)
	# Le nom commun en titre ; le nom de la sauvegarde dessous s'il dit autre chose (« Mon pommier », « Sauvegarde rapide »).
	var common: String = String(e.get("common", ""))
	var nm: String = String(e.get("name", ""))
	var title: Label = UiStyle.serif_label(common if common != "" else nm, 19, SpeciesGallery.NAME_INK, 700)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(title)
	if common != "" and nm != "" and not nm.begins_with(common):
		var sub: Label = UiStyle.serif_label(nm, 14, UiStyle.P_DIM, 400, true)
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(sub)
	body.add_child(UiStyle.serif_label(detail(e), 15, UiStyle.P_INK))
	var o: String = origin_line(e)
	if o != "":
		var ol: Label = UiStyle.serif_label(o, 13, UiStyle.P_ACCENT if String(e.get("origin", "")) == "ogm" else UiStyle.P_DIM, 400, true)
		ol.name = "Origine"
		ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(ol)
	for c: Node in body.get_children():
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Une croix rouge dans le coin haut droit ; le premier clic demande « Supprimer ? ».
	var del: Button = Button.new()
	del.name = "Supprimer"
	del.flat = true
	del.text = "✕"
	del.tooltip_text = "Supprimer cette plante"
	del.add_theme_font_size_override("font_size", 18)
	del.add_theme_color_override("font_color", UiStyle.P_URGENT)
	del.add_theme_color_override("font_hover_color", UiStyle.P_URGENT.darkened(0.3))
	del.add_theme_color_override("font_pressed_color", UiStyle.P_URGENT.darkened(0.3))
	del.focus_mode = Control.FOCUS_NONE
	del.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		del.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	del.custom_minimum_size = Vector2(DEL_SIZE, DEL_SIZE)
	del.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	del.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	del.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	# La croix dans le coin, à la marge de la tuile : son haut sur le haut de la vignette, son bord droit à TILE_PAD.
	del.offset_top = TILE_PAD
	del.offset_bottom = TILE_PAD + DEL_SIZE
	del.offset_right = -TILE_PAD
	del.offset_left = -TILE_PAD - DEL_SIZE
	var path: String = String(e.get("path", ""))
	del.pressed.connect(func() -> void: _delete(del, path))
	b.add_child(del)
	h.minimum_size_changed.connect(func() -> void: b.custom_minimum_size = Vector2(0, h.get_combined_minimum_size().y + 2.0 * TILE_PAD))
	b.custom_minimum_size = Vector2(0, THUMB + 2.0 * TILE_PAD)
	b.pressed.connect(func() -> void: opened.emit(path))
	return b


## Premier clic sur la croix : « Supprimer ? » ; second clic : la sauvegarde est effacée.
func _delete(del: Button, path: String) -> void:
	if not del.has_meta("armed"):
		del.set_meta("armed", true)
		del.text = "Supprimer ?"
		del.add_theme_font_size_override("font_size", 14)
		del.add_theme_color_override("font_color", UiStyle.P_URGENT)
		return
	TreeSim.delete_save(path)
	refresh()


func focus_first() -> void:
	if not cards.is_empty():
		UiStyle.focus_later(cards[0])
	else:
		UiStyle.focus_later(new_b)
