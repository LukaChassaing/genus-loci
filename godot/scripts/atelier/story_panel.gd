class_name StoryPanel
extends Control
## Le présentateur des scènes du récit (docs/jeu/recit.md) : la planche du lieu occupe l'écran ; à droite, une
## colonne de papier où la scène s'écrit au fil des clics, la narration en italique, chaque réplique précédée du nom
## de qui parle. Les répliques passées restent lisibles, un peu estompées. Le portrait de qui parle est posé au bord
## de la colonne, à la hauteur de sa réplique. « Continuer » sous la dernière ligne ; à la fin, les réponses d'un
## choix en boutons. Rien n'avance tout seul.
## API : `setup(acte, titre, planche, speakers)`, `show_upto(lines, n)`, `show_choices([{i, texte}])`, `click()`,
## `current_text()`, `choice_buttons()` ; signaux `advanced`, `chosen(i)`.

signal advanced
signal chosen(index: int)

const INK: Color = Color(0.16, 0.11, 0.06)
const DIM: Color = Color(0.36, 0.28, 0.18)
const NAME_COL: Color = Color(0.52, 0.27, 0.06)
const COL_FRAC: float = 0.40

var speakers: Dictionary = {}
var bg: ColorRect
var plate: TextureRect
var column: PanelContainer
var title_l: Label
var acte_l: Label
var scroll: ScrollContainer
var lines_box: VBoxContainer
var cont_b: Button
var choices_box: VBoxContainer
var portrait: TextureRect
var portrait_frame: PanelContainer
var portrait_name: Label
var _shown: Array = []
var _waiting_choice: bool = false
## Mode conversation (`say`, `ask`) : les lignes s'ajoutent au fil des réponses, les plus anciennes s'en vont.
var history: Array = []
const HISTORY_MAX: int = 40
## La planche occupe-t-elle tout le panneau (scène du récit) ou seulement la gauche (conversation posée entre
## les barres de l'atelier, dont la planche est déjà derrière) ?
var plate_visible: bool = true


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	bg = ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.03)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	plate = TextureRect.new()
	plate.name = "Scene_Planche"
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plate)
	column = PanelContainer.new()
	column.name = "Scene_Colonne"
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.955, 0.925, 0.845, 0.97)
	sb.border_color = Color(0.52, 0.38, 0.20, 0.9)
	sb.border_width_left = 2
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 18
	sb.content_margin_left = 40
	sb.content_margin_right = 34
	sb.content_margin_top = 34
	sb.content_margin_bottom = 26
	column.add_theme_stylebox_override("panel", sb)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(v)
	acte_l = UiStyle.caps_label("", 12, NAME_COL)
	acte_l.add_theme_color_override("font_color", NAME_COL)
	v.add_child(acte_l)
	title_l = Label.new()
	title_l.name = "Scene_Titre"
	title_l.add_theme_font_override("font", UiStyle.font(400, true))
	title_l.add_theme_font_size_override("font_size", 26)
	title_l.add_theme_color_override("font_color", INK)
	title_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(title_l)
	var rule: ColorRect = ColorRect.new()
	rule.color = Color(0.52, 0.38, 0.20, 0.6)
	rule.custom_minimum_size = Vector2(0, 1)
	v.add_child(rule)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	v.add_child(scroll)
	var inner: VBoxContainer = VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 14)
	scroll.add_child(inner)
	lines_box = VBoxContainer.new()
	lines_box.name = "Scene_Lignes"
	lines_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines_box.add_theme_constant_override("separation", 12)
	inner.add_child(lines_box)
	cont_b = _paper_button("Continuer  ▿")
	cont_b.name = "Scene_Continuer"
	cont_b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	cont_b.custom_minimum_size = Vector2(240, 0)
	cont_b.pressed.connect(func() -> void: advanced.emit())
	inner.add_child(cont_b)
	choices_box = VBoxContainer.new()
	choices_box.name = "Scene_Choix"
	choices_box.add_theme_constant_override("separation", 8)
	inner.add_child(choices_box)
	# Le portrait de qui parle, au bord de la colonne, mi-planche mi-papier.
	portrait_frame = PanelContainer.new()
	portrait_frame.name = "Scene_Portrait"
	var pf: StyleBoxFlat = StyleBoxFlat.new()
	pf.bg_color = Color(0.10, 0.08, 0.05)
	pf.border_color = Color(0.80, 0.66, 0.36)
	pf.set_border_width_all(3)
	pf.shadow_color = Color(0, 0, 0, 0.5)
	pf.shadow_size = 10
	portrait_frame.add_theme_stylebox_override("panel", pf)
	portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(portrait_frame)
	var pv: VBoxContainer = VBoxContainer.new()
	pv.add_theme_constant_override("separation", 0)
	portrait_frame.add_child(pv)
	portrait = TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait.custom_minimum_size = Vector2(176, 210)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pv.add_child(portrait)
	portrait_name = UiStyle.caps_label("", 12, Color(0.98, 0.93, 0.80))
	portrait_name.add_theme_color_override("font_color", Color(0.98, 0.93, 0.80))
	portrait_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_name.custom_minimum_size = Vector2(176, 24)
	portrait_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pv.add_child(portrait_name)
	portrait_frame.visible = false
	resized.connect(_layout)


func _paper_button(t: String) -> Button:
	var b: Button = Button.new()
	b.text = t
	b.add_theme_font_override("font", UiStyle.font(400, false, 1))
	b.add_theme_font_size_override("font_size", 17)
	for st: Array in [["normal", Color(0.90, 0.85, 0.72), Color(0.52, 0.38, 0.20)], ["hover", Color(0.95, 0.84, 0.58), Color(0.52, 0.27, 0.06)],
			["pressed", Color(0.85, 0.70, 0.40), Color(0.52, 0.27, 0.06)], ["focus", Color(0, 0, 0, 0), Color(0.52, 0.27, 0.06)]]:
		var s: StyleBoxFlat = StyleBoxFlat.new()
		s.bg_color = st[1]
		s.border_color = st[2]
		s.set_border_width_all(1)
		s.set_corner_radius_all(3)
		s.content_margin_left = 16
		s.content_margin_right = 16
		s.content_margin_top = 8
		s.content_margin_bottom = 8
		if st[0] == "focus":
			s.draw_center = false
		b.add_theme_stylebox_override(String(st[0]), s)
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, INK)
	return b


func setup(acte: String, titre: String, planche: String, sp: Dictionary) -> void:
	speakers = sp
	acte_l.text = acte.to_upper()
	title_l.text = titre
	var t: Texture2D = Game.load_art(planche)
	plate.texture = t
	_layout()


func set_title(t: String) -> void:
	title_l.text = t


func _layout() -> void:
	var cw: float = maxf(470.0, size.x * COL_FRAC)
	# Ancrée au bord droit, sur toute la hauteur du panneau : elle suit la taille du panneau.
	column.anchor_left = 1.0
	column.anchor_right = 1.0
	column.anchor_top = 0.0
	column.anchor_bottom = 1.0
	column.offset_left = -cw
	column.offset_right = 0.0
	column.offset_top = 0.0
	column.offset_bottom = 0.0
	# La planche occupe la partie gauche, et se prolonge sous la colonne.
	plate.position = Vector2.ZERO
	plate.size = Vector2(size.x - cw * 0.55, size.y)
	plate.visible = plate_visible
	bg.visible = plate_visible
	_place_portrait()


## Montre les `n + 1` premières lignes de `lines` ; la dernière est la ligne courante.
func show_upto(lines: Array, n: int) -> void:
	_waiting_choice = false
	for c: Node in choices_box.get_children():
		c.queue_free()
	cont_b.visible = true
	_shown = lines.slice(0, n + 1)
	for c: Node in lines_box.get_children():
		lines_box.remove_child(c)
		c.queue_free()
	for k: int in _shown.size():
		lines_box.add_child(_line_label(_shown[k], k == _shown.size() - 1))
	var cur: Dictionary = _shown.back() if not _shown.is_empty() else {}
	var who: Dictionary = speakers.get(String(cur.get("qui", "narration")), {})
	var tex: Texture2D = Game.load_art(String(who.get("portrait", ""))) if String(who.get("portrait", "")) != "" else null
	portrait_frame.visible = tex != null
	portrait.texture = tex
	portrait_name.text = String(who.get("nom", "")).to_upper()
	_scroll_down()


func _line_label(rep: Dictionary, current: bool) -> RichTextLabel:
	var r: RichTextLabel = RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_theme_font_override("normal_font", UiStyle.font(400))
	r.add_theme_font_override("italics_font", UiStyle.font(400, true))
	r.add_theme_font_override("bold_font", UiStyle.font(700, false, 2))
	r.add_theme_font_size_override("normal_font_size", 18)
	r.add_theme_font_size_override("italics_font_size", 18)
	r.add_theme_font_size_override("bold_font_size", 14)
	r.add_theme_color_override("default_color", INK if current else DIM)
	var qui: String = String(rep.get("qui", "narration"))
	var t: String = String(rep.get("texte", ""))
	var who: Dictionary = speakers.get(qui, {})
	if qui == "narration" or String(who.get("nom", "")) == "":
		r.text = "[i]%s[/i]" % t
	else:
		var col: String = NAME_COL.to_html(false) if current else DIM.to_html(false)
		r.text = "[b][color=#%s]%s[/color][/b]  –  « %s »" % [col, String(who["nom"]).to_upper(), t]
	r.modulate.a = 1.0 if current else 0.78
	return r


func _scroll_down() -> void:
	await get_tree().process_frame
	if is_instance_valid(scroll):
		scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)
		_place_portrait()


## Le portrait, à la hauteur de la réplique courante, à cheval sur le bord gauche de la colonne.
func _place_portrait() -> void:
	if portrait_frame == null:
		return
	var y: float = size.y * 0.35
	if lines_box.get_child_count() > 0:
		var last: Control = lines_box.get_child(lines_box.get_child_count() - 1) as Control
		y = last.get_global_rect().position.y - get_global_rect().position.y - 20.0
	var ph: float = 238.0
	portrait_frame.position = Vector2(column.position.x - 176.0 - 14.0, clampf(y, 80.0, size.y - ph - 40.0))


func show_choices(list: Array, note: String = "") -> void:
	_waiting_choice = true
	cont_b.visible = false
	for c: Node in choices_box.get_children():
		c.queue_free()
	if note != "":
		var nl: Label = UiStyle.serif_label(note, 15, DIM, 400, true)
		nl.add_theme_color_override("font_color", DIM)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		choices_box.add_child(nl)
	for c: Dictionary in list:
		var detail: String = String(c.get("detail", ""))
		var b: Button = _paper_button("›  " + String(c["texte"]) + ("\n     " + detail if detail != "" else ""))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.name = "Scene_Reponse_%d" % int(c["i"])
		var k: int = int(c["i"])
		b.pressed.connect(func() -> void: chosen.emit(k))
		choices_box.add_child(b)
	_scroll_down()


func choice_buttons() -> Array:
	return choices_box.get_children().filter(func(n: Node) -> bool: return n is Button)


func current_text() -> String:
	return String((_shown.back() as Dictionary).get("texte", "")) if not _shown.is_empty() else ""


func click() -> void:
	if not _waiting_choice:
		advanced.emit()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		click()
		accept_event()


# ---------------------------------------------------------------------------------- mode conversation

## Ajoute une réplique (ou une ligne de narration) à la conversation ; le portrait passe à qui parle.
func say(qui: String, texte: String) -> void:
	_dim_previous()
	var rep: Dictionary = {"qui": qui, "texte": texte}
	history.append(rep)
	var l: RichTextLabel = _line_label(rep, true)
	lines_box.add_child(l)
	_trim()
	var who: Dictionary = speakers.get(qui, {})
	if String(who.get("portrait", "")) != "":
		var tex: Texture2D = Game.load_art(String(who["portrait"]))
		portrait_frame.visible = tex != null
		portrait.texture = tex
		portrait_name.text = String(who.get("nom", "")).to_upper()
	_scroll_down()


## Pose un contrôle dans la conversation (la rose des caractères d'une plante, une vignette…).
func add_widget(c: Control) -> void:
	lines_box.add_child(c)
	_trim()
	_scroll_down()


## Les réponses possibles : [{texte, cb: Callable, off?: bool, tip?: String, name?: String}]. La réponse choisie
## s'écrit dans la conversation (« › … »), puis son rappel est appelé.
func ask(opts: Array) -> void:
	_waiting_choice = true
	cont_b.visible = false
	for c: Node in choices_box.get_children():
		choices_box.remove_child(c)
		c.queue_free()
	for o: Dictionary in opts:
		var b: Button = _paper_button("›  " + String(o["texte"]))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if o.has("name"):
			b.name = String(o["name"])
		b.disabled = bool(o.get("off", false))
		b.tooltip_text = String(o.get("tip", ""))
		var cb: Callable = o["cb"]
		var txt: String = String(o["texte"])
		b.pressed.connect(func() -> void:
			_dim_previous()
			var r: RichTextLabel = _line_label({"qui": "narration", "texte": "› " + txt}, false)
			r.name = "Reponse"
			lines_box.add_child(r)
			for c2: Node in choices_box.get_children():
				c2.queue_free()
			cb.call())
		choices_box.add_child(b)
	_scroll_down()


func clear_history() -> void:
	history.clear()
	for c: Node in lines_box.get_children():
		lines_box.remove_child(c)
		c.queue_free()


func _dim_previous() -> void:
	for c: Node in lines_box.get_children():
		if c is CanvasItem:
			(c as CanvasItem).modulate.a = 0.6


func _trim() -> void:
	while lines_box.get_child_count() > HISTORY_MAX:
		var c: Node = lines_box.get_child(0)
		lines_box.remove_child(c)
		c.queue_free()
