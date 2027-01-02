class_name InkLink
extends Button
## Un lien d'encre (kit papier, PaperKit) : texte d'accent sans fond ni rembourrage, il part du bord du contenu comme le
## texte autour. `selected` : l'onglet actif (encre foncée, plus gras). Retour, « Autre graine », onglets (InkTabs).

var selected: bool = false:
	set(v):
		selected = v
		_paint()


func _init(p_text: String = "", on_press: Callable = Callable(), px: int = 16) -> void:
	text = p_text
	flat = true
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	for st: String in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		add_theme_stylebox_override(st, StyleBoxEmpty.new())
	add_theme_font_size_override("font_size", px)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_paint()
	if on_press.is_valid():
		pressed.connect(on_press)


func _paint() -> void:
	add_theme_font_override("font", UiStyle.font(800 if selected else 600))
	var c: Color = UiStyle.P_INK if selected else UiStyle.P_ACCENT
	add_theme_color_override("font_color", c)
	for st: String in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		add_theme_color_override(st, UiStyle.P_INK if selected else UiStyle.P_ACCENT.darkened(0.35))
