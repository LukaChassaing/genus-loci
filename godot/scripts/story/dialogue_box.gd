class_name DialogueBox
extends PanelContainer
## Boîte de dialogue du récit (§3.2, §7.5) : portrait à gauche ou à droite, nom en petites capitales, réplique révélée
## à environ 45 caractères par seconde (premier clic : la complète ; second : la suivante ; pas d'avance automatique),
## puis de deux à quatre choix sans minuterie. Fond papier (texture_carnet en 2026, texture_parchemin avant), repli
## procédural quand l'image manque. Encre sombre sur papier clair (contraste WCAG AA).

signal advanced
signal chosen(index: int)

const CPS: float = 45.0
const TEXT_SIZE: int = 19
const NAME_SIZE: int = 14

var instant: bool = OS.get_environment("DENDRO_STORY_INSTANT") == "1"
var paper: String = "texture_carnet"
var _left: StoryPortrait
var _right: StoryPortrait
var _name: Label
var _text: RichTextLabel
var _choices: VBoxContainer
var _hint: Label
var _reveal: float = 0.0
var _total: int = 0
var _waiting_choice: bool = false
var _hold: bool = false   # la dernière réplique attend (calcul en cours)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	add_child(h)
	_left = StoryPortrait.new()
	h.add_child(_left)
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	h.add_child(v)
	_name = UiStyle.caps_label("", NAME_SIZE, Color(0.36, 0.20, 0.08))
	_name.add_theme_font_override("font", StoryFonts.body(700, false, 3))
	v.add_child(_name)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.fit_content = true
	_text.scroll_active = false
	_text.custom_minimum_size = Vector2(560, 84)
	_text.mouse_filter = Control.MOUSE_FILTER_PASS
	_text.add_theme_color_override("default_color", UiStyle.PAPER_INK)
	_text.add_theme_font_size_override("normal_font_size", TEXT_SIZE)
	_text.add_theme_font_size_override("italics_font_size", TEXT_SIZE)
	_text.add_theme_font_override("normal_font", StoryFonts.body())
	_text.add_theme_font_override("italics_font", StoryFonts.body(400, true))
	v.add_child(_text)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 4)
	v.add_child(_choices)
	_hint = UiStyle.serif_label("Clic : continuer", 13, Color(0.30, 0.24, 0.16), 400, true)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_hint)
	_right = StoryPortrait.new()
	h.add_child(_right)
	_left.visible = false
	_right.visible = false


func set_paper(art: String) -> void:
	paper = art
	var t: Texture2D = Game.load_art(art)
	if t != null:
		var sb: StyleBoxTexture = StyleBoxTexture.new()
		sb.texture = t
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		sb.content_margin_left = 22
		sb.content_margin_right = 22
		sb.content_margin_top = 14
		sb.content_margin_bottom = 12
		add_theme_stylebox_override("panel", sb)
	else:
		# Repli : papier ivoire (carnet) ou parchemin plus chaud, filet d'encre.
		var col: Color = Color(0.94, 0.91, 0.82, 0.97) if art == "texture_carnet" else Color(0.92, 0.85, 0.68, 0.97)
		var sb2: StyleBoxFlat = UiStyle.box(col, Color(0.36, 0.26, 0.14, 0.9), 2, 22, 14)
		sb2.set_corner_radius_all(3)
		sb2.shadow_color = Color(0, 0, 0, 0.35)
		sb2.shadow_size = 8
		add_theme_stylebox_override("panel", sb2)


## Une réplique : {qui, expr, texte, poetique}. `who_name` : nom affiché ; `side` : "gauche" / "droite" / "".
func show_line(rep: Dictionary, who_name: String, side: String, portrait: String) -> void:
	_clear_choices()
	_waiting_choice = false
	var qui: String = String(rep.get("qui", "narration"))
	_name.text = who_name.to_upper()
	_name.visible = who_name != ""
	var t: String = String(rep.get("texte", ""))
	var italic: bool = qui in ["carnet", "narration"]
	_text.text = ("[i]%s[/i]" % t) if italic else t
	_text.visible = true
	_total = _text.get_total_character_count()
	_reveal = float(_total) if instant else 0.0
	_text.visible_characters = -1 if instant else 0
	_left.visible = side == "gauche"
	_right.visible = side == "droite"
	var p: StoryPortrait = _left if side == "gauche" else _right
	if side != "":
		p.show_portrait(portrait, who_name.substr(0, 1))
	_hint.text = "Clic : continuer"
	_hint.visible = true


func show_choices(list: Array) -> void:
	_clear_choices()
	_waiting_choice = true
	_hint.visible = false
	if _text.text == "":
		_text.visible = false
		_name.visible = false
	for c: Dictionary in list:
		var b: Button = Button.new()
		b.text = "— " + String(c["texte"])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.flat = true
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_override("font", StoryFonts.body(400, false))
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_color_override("font_color", Color(0.24, 0.12, 0.04))
		b.add_theme_color_override("font_hover_color", Color(0.55, 0.20, 0.05))
		b.add_theme_color_override("font_focus_color", Color(0.55, 0.20, 0.05))
		b.add_theme_color_override("font_disabled_color", Color(0.36, 0.32, 0.26))
		b.custom_minimum_size = Vector2(600, 0)
		if bool(c.get("barre", false)):
			# Échafaudage implicite (A6) : visible, barré d'une encre pâle, avec l'indice ; pas cliquable.
			var r: RichTextLabel = RichTextLabel.new()
			r.bbcode_enabled = true
			r.fit_content = true
			r.scroll_active = false
			r.custom_minimum_size = Vector2(600, 0)
			r.add_theme_font_override("normal_font", StoryFonts.body())
			r.add_theme_font_override("italics_font", StoryFonts.body(400, true))
			r.add_theme_font_size_override("normal_font_size", 18)
			r.add_theme_font_size_override("italics_font_size", 16)
			r.add_theme_color_override("default_color", Color(0.36, 0.30, 0.22))
			r.text = "— [s]%s[/s]   [i]%s[/i]" % [c["texte"], c.get("indice", "")]
			b.queue_free()
			_choices.add_child(r)
			continue
		var i: int = int(c["i"])
		b.pressed.connect(func() -> void: chosen.emit(i))
		_choices.add_child(b)
	for b: Node in _choices.get_children():
		if b is Button:
			UiStyle.focus_later(b as Button)
			break


func _clear_choices() -> void:
	for c: Node in _choices.get_children():
		_choices.remove_child(c)
		c.queue_free()


func set_hold(on: bool, label: String = "") -> void:
	_hold = on
	_hint.text = label if on else "Clic : continuer"


func revealing() -> bool:
	return _text.visible_characters >= 0 and _text.visible_characters < _total


func _process(delta: float) -> void:
	if _text.visible_characters >= 0 and _text.visible_characters < _total:
		_reveal += delta * CPS
		_text.visible_characters = mini(_total, int(_reveal))


func click() -> void:
	if _waiting_choice:
		return
	if revealing():
		_text.visible_characters = -1
		return
	if _hold:
		return
	advanced.emit()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		click()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_accept") and not _waiting_choice:
		click()
		get_viewport().set_input_as_handled()


func choice_buttons() -> Array[Button]:
	var out: Array[Button] = []
	for b: Node in _choices.get_children():
		if b is Button:
			out.append(b as Button)
	return out


func current_text() -> String:
	return _text.get_parsed_text()
