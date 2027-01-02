class_name NumberBadge
extends PanelContainer
## La pastille ronde numérotée d'une sélection (kit papier, PaperKit) : le numéro en crème sur la couleur de la
## sélection (PaperKit.SELECTION).

func _init(k: int, d: float = 26.0) -> void:
	name = "Pastille_%d" % (k + 1)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(d, d)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = PaperKit.SELECTION[k]
	sb.set_corner_radius_all(int(d * 0.5))
	sb.anti_aliasing = true
	add_theme_stylebox_override("panel", sb)
	var l: Label = UiStyle.serif_label(str(k + 1), int(d * 0.6), Color(1.0, 0.97, 0.90), 800)
	l.add_theme_color_override("font_color", Color(1.0, 0.97, 0.90))  # serif_label assombrit les clairs sur papier
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
