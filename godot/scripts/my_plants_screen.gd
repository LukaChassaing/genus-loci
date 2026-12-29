class_name MyPlantsScreen
extends Control
## « Mes plantes » : la page du mode libre entre le menu principal et la galerie (TitleScreen.show_my_plants).
## À gauche, une colonne de papier : les plantes sauvegardées (user://saves/, TreeSim.list_saves : chaque plante du mode
## libre s'y écrit en quittant, SaveFlow.autosave), en tuiles (vignette de l'espèce, nom, âge, taille, coupes, date).
## Un clic reprend la plante (Game.load_save) ; « Supprimer » demande un second clic.
## À droite, une planche peinte (le jardin des plantes du joueur ou de la joueuse) ; le gros bouton « Ajouter une plante »
## est posé sur le carré de terre vide de la planche et ouvre la galerie.

signal opened(path: String)
signal new_plant
signal closed

## La planche, et où poser le bouton dessus (centre, en fraction de l'image) : sur la terre vide.
const PLATE_PATH: String = "res://art/mes_plantes/jardin.jpg"
const PLATE_FALLBACK: String = "res://art/atelier/atelier_serres.jpg"
const BUTTON_AT: Vector2 = Vector2(0.56, 0.78)
const COLUMN_W: float = 420.0
const THUMB: float = 92.0

## Le dossier lu (absolu) ; l'auto-test le pointe sur un dossier à part.
var dir: String = ""
var entries: Array = []
var cards: Array[Button] = []
var list_box: VBoxContainer
var count_label: Label
var empty_label: Label
var new_b: Button
var plate: TextureRect
var column: Control
var _fade: TextureRect
var _add_row: HBoxContainer
var stats_label: Label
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
	m.add_theme_constant_override("margin_left", 28)
	m.add_theme_constant_override("margin_right", 20)
	m.add_theme_constant_override("margin_top", 18)
	m.add_theme_constant_override("margin_bottom", 14)
	paper.add_child(m)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	var back: Button = UiStyle.button("‹  Retour", 15, HORIZONTAL_ALIGNMENT_CENTER)
	back.name = "Mes_plantes_Retour"
	back.custom_minimum_size = Vector2(110, 32)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.pressed.connect(func() -> void: closed.emit())
	v.add_child(back)
	v.add_child(UiStyle.serif_label("Mes plantes", 34, UiStyle.P_INK, 700))
	count_label = UiStyle.serif_label("", 15, UiStyle.P_DIM, 400, true)
	count_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(count_label)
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
	list_box.add_theme_constant_override("separation", 10)
	scroll.add_child(list_box)
	var rule2: ColorRect = ColorRect.new()
	rule2.color = Color(UiStyle.P_LINE, 0.45)
	rule2.custom_minimum_size = Vector2(0, 1)
	v.add_child(rule2)
	v.add_child(UiStyle.serif_label("Le jardin en chiffres", 17, UiStyle.P_INK, 700))
	stats_label = UiStyle.serif_label("", 15, UiStyle.P_DIM)
	stats_label.name = "Mes_plantes_Chiffres"
	v.add_child(stats_label)


## Le gros bouton peint sur la planche : un cartouche crème, un « + » rond, deux lignes.
func _build_add_button() -> void:
	new_b = Button.new()
	new_b.name = "Mes_plantes_Nouvelle"
	new_b.tooltip_text = "Choisir une espèce dans la galerie et la planter"
	new_b.focus_mode = Control.FOCUS_ALL
	new_b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var looks: Dictionary = {
		"normal": _add_box(0.90, 2, 16),
		"hover": _add_box(0.97, 3, 24),
		"pressed": _add_box(1.0, 3, 10),
		"focus": _add_box(0.97, 3, 24),
		"hover_pressed": _add_box(1.0, 3, 10),
	}
	for st: String in looks:
		new_b.add_theme_stylebox_override(st, looks[st])
	var h: HBoxContainer = HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 18)
	h.position = Vector2(20, 14)
	_add_row = h
	new_b.add_child(h)
	var plus: PanelContainer = PanelContainer.new()
	plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plus.custom_minimum_size = Vector2(58, 58)
	plus.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var pb: StyleBoxFlat = UiStyle.box(UiStyle.P_GOOD, Color(1, 1, 1, 0.85), 2, 0, 0)
	pb.set_corner_radius_all(29)
	pb.anti_aliasing = true
	plus.add_theme_stylebox_override("panel", pb)
	var pl: Label = UiStyle.serif_label("+", 40, Color(1, 0.98, 0.92), 700)
	pl.add_theme_color_override("font_color", Color(1, 0.98, 0.92))   # serif_label passe les clairs à l'encre sur papier
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plus.add_child(pl)
	h.add_child(plus)
	var t: VBoxContainer = VBoxContainer.new()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_theme_constant_override("separation", 0)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.add_child(UiStyle.serif_label("Ajouter une plante", 30, UiStyle.P_INK, 700))
	t.add_child(UiStyle.serif_label("une espèce de la galerie, semée ici", 16, UiStyle.P_DIM, 400, true))
	h.add_child(t)
	for c: Node in t.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	new_b.custom_minimum_size = Vector2(0, 92)
	new_b.pivot_offset = Vector2.ZERO
	new_b.mouse_entered.connect(func() -> void: _lift(1.04))
	new_b.mouse_exited.connect(func() -> void: _lift(1.0))
	new_b.pressed.connect(func() -> void: new_plant.emit())
	add_child(new_b)


func _add_box(alpha: float, bw: int, shadow: int) -> StyleBoxFlat:
	var s: StyleBoxFlat = UiStyle.box(Color(UiStyle.P_BG.lightened(0.25), alpha), UiStyle.P_ACCENT, bw, 0, 0)
	s.set_corner_radius_all(46)
	s.anti_aliasing = true
	s.shadow_color = Color(0.18, 0.10, 0.02, 0.38)
	s.shadow_size = shadow
	s.shadow_offset = Vector2(0, 5)
	return s


func _lift(k: float) -> void:
	new_b.pivot_offset = new_b.size * 0.5
	create_tween().tween_property(new_b, "scale", Vector2(k, k), 0.12)


## Place la colonne, la planche, le fondu et le bouton sur la terre vide (la planche est rognée pour couvrir sa zone).
func _fit() -> void:
	if plate == null:
		return
	var cw: float = clampf(size.x * 0.30, 340.0, COLUMN_W)
	column.position = Vector2.ZERO
	column.size = Vector2(cw, size.y)
	plate.position = Vector2(cw, 0)
	plate.size = Vector2(size.x - cw, size.y)
	_fade.position = Vector2(cw - 1, 0)
	_fade.size = Vector2(minf(140.0, plate.size.x * 0.15), size.y)
	var ts: Vector2 = plate.texture.get_size() if plate.texture != null else plate.size
	var s: float = maxf(plate.size.x / ts.x, plate.size.y / ts.y)
	var shown: Vector2 = ts * s
	var at: Vector2 = plate.position + (plate.size - shown) * 0.5 + BUTTON_AT * shown
	var bs: Vector2 = _add_row.get_combined_minimum_size() + Vector2(48, 28)
	_add_row.size = _add_row.get_combined_minimum_size()
	new_b.custom_minimum_size = bs
	var p: Vector2 = at - bs * 0.5
	p.x = clampf(p.x, cw + 24.0, size.x - bs.x - 24.0)
	p.y = clampf(p.y, 24.0, size.y - bs.y - 24.0)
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
	count_label.text = summary(entries)
	stats_label.text = stats(entries)
	empty_label.visible = entries.is_empty()
	_fit()


## « 3 plantes · 2 espèces · la plus vieille a 10 ans » (vide sans plante).
static func summary(list: Array) -> String:
	if list.is_empty():
		return "Les plantes du mode libre se rangent ici quand on quitte le jardin."
	var species: Dictionary = {}
	var oldest: int = 0
	for e: Dictionary in list:
		species[String(e.get("species", ""))] = true
		oldest = maxi(oldest, int(float(e.get("age", 0.0))))
	var bits: Array = ["%d plante%s" % [list.size(), "s" if list.size() > 1 else ""]]
	if list.size() > 1:
		bits.append("%d espèce%s" % [species.size(), "s" if species.size() > 1 else ""])
	if oldest >= 1:
		bits.append("la plus vieille a %d an%s" % [oldest, "s" if oldest > 1 else ""] if list.size() > 1 else "%d an%s" % [oldest, "s" if oldest > 1 else ""])
	return " · ".join(bits) + "\nUn clic sur une plante la reprend."


## Les chiffres du bas de la colonne : la plus haute, la plus vieille, les coupes, les espèces.
static func stats(list: Array) -> String:
	if list.is_empty():
		return "Rien de planté pour l'instant."
	var tall: Dictionary = list[0]
	var old: Dictionary = list[0]
	var cuts: int = 0
	var species: Dictionary = {}
	for e: Dictionary in list:
		if float(e.get("height_m", 0.0)) > float(tall.get("height_m", 0.0)):
			tall = e
		if float(e.get("age", 0.0)) > float(old.get("age", 0.0)):
			old = e
		cuts += int(e.get("cuts", 0))
		species[String(e.get("species", ""))] = true
	var name_of: Callable = func(e: Dictionary) -> String: return String(e.get("common", "")) if String(e.get("common", "")) != "" else String(e.get("name", ""))
	var lines: Array = [
		"La plus haute : %s, %s m" % [name_of.call(tall), UiStyle.num(float(tall.get("height_m", 0.0)), 1)],
		"La plus vieille : %s, %d an%s" % [name_of.call(old), int(float(old.get("age", 0.0))), "s" if int(float(old.get("age", 0.0))) > 1 else ""],
		"Coupes en tout : %d" % cuts,
		"Espèces différentes : %d" % species.size(),
	]
	return "\n".join(lines)


## « 10 ans · 3,4 m · 2 coupes »
static func detail(e: Dictionary) -> String:
	var age: int = int(float(e.get("age", 0.0)))
	var bits: Array = ["semis" if age < 1 else "%d an%s" % [age, "s" if age > 1 else ""], "%s m" % UiStyle.num(float(e.get("height_m", 0.0)), 1)]
	var cuts: int = int(e.get("cuts", 0))
	if cuts > 0:
		bits.append("%d coupe%s" % [cuts, "s" if cuts > 1 else ""])
	return " · ".join(bits)


func _tile_box(up: bool) -> StyleBoxFlat:
	var s: StyleBoxFlat = UiStyle.box(UiStyle.P_BG.lightened(0.35 if up else 0.18), Color(UiStyle.P_ACCENT if up else UiStyle.P_LINE, 0.9 if up else 0.45), 2 if up else 1, 10, 10)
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
	h.add_theme_constant_override("separation", 14)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 10
	h.offset_top = 10
	h.offset_right = -10
	h.offset_bottom = -10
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
	body.add_theme_constant_override("separation", 1)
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
	var foot: HBoxContainer = HBoxContainer.new()
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(foot)
	var date: Label = UiStyle.serif_label(SaveFlow.format_date_short(int(e.get("written", 0))), 13, UiStyle.P_DIM, 400, true)
	date.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	date.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	foot.add_child(date)
	for c: Node in body.get_children():
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	var del: Button = Button.new()
	del.name = "Supprimer"
	del.flat = true
	del.text = "Supprimer"
	del.add_theme_font_size_override("font_size", 13)
	del.add_theme_color_override("font_color", UiStyle.P_DIM)
	del.add_theme_color_override("font_hover_color", UiStyle.P_URGENT)
	del.focus_mode = Control.FOCUS_NONE
	var path: String = String(e.get("path", ""))
	del.pressed.connect(func() -> void: _delete(del, path))
	foot.add_child(del)
	h.minimum_size_changed.connect(func() -> void: b.custom_minimum_size = Vector2(0, h.get_combined_minimum_size().y + 20.0))
	b.custom_minimum_size = Vector2(0, THUMB + 20.0)
	b.pressed.connect(func() -> void: opened.emit(path))
	return b


## Premier clic : « Supprimer pour de bon ? » ; second clic : la sauvegarde est effacée.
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
