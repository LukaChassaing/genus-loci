class_name ChoiceRow
extends Button
## Une plante dans une liste de choix (kit papier, PaperKit) : la vignette, le nom, une ligne de détail. `why` non vide :
## on ne peut pas la prendre, elle est éteinte et la raison suit le détail. `mark` (0, 1) : la sélection qui la tient,
## fond et bordure dans sa couleur, sa pastille à droite ; -1 aucune. Marge SP_S, vignette 48.

const PIC: float = 48.0


func _init(species_id: String, title: String, detail: String, why: String = "", mark: int = -1) -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(0, PIC + 2 * UiStyle.SP_S)
	disabled = why != ""
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if why == "" else Control.CURSOR_ARROW
	PaperKit.style_card(self, PaperKit.SELECTION[mark] if mark >= 0 else Color(0, 0, 0, 0))
	var h: HBoxContainer = HBoxContainer.new()
	h.name = "Corps"
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = UiStyle.SP_S
	h.offset_right = -UiStyle.SP_M
	h.add_theme_constant_override("separation", UiStyle.SP_M)
	add_child(h)
	h.add_child(PaperKit.picture(species_id, PIC))
	var v: VBoxContainer = VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(PaperKit.fit(UiStyle.serif_label(title, 15, UiStyle.P_INK, 700)))
	v.add_child(PaperKit.fit(UiStyle.serif_label(detail + (("  ·  " + why) if why != "" else ""), 13, UiStyle.P_DIM, 400, true)))
	if mark >= 0:
		h.add_child(NumberBadge.new(mark))
	PaperKit.pass_mouse(h)
	if why != "":
		modulate = Color(1, 1, 1, 0.55)
