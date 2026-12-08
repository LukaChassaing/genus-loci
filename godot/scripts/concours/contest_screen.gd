class_name ContestScreen
extends Control
## Écran du concours (tranche jouable, docs/jeu/seed_master.md §3) : une carte par épreuve, où l'on choisit
## son entrée et où l'on peut la prévoir avec le simulateur ; puis le jour du jury, notre ville contre Haute-Culture,
## avec la vraie météo de l'année.
##
## Crochets de test : DENDRO_CONCOURS_SHOT=<png absolu> fait une capture (DENDRO_CONCOURS_JURY=1 : après le jury),
## DENDRO_CONCOURS_METEO=<graine> fixe la météo de l'année.

const ART: String = "concours/pres_printemps"
const HERO_COLORS: Dictionary = {"Line": Color(0.62, 0.86, 0.52), "Carl": Color(0.98, 0.62, 0.58)}

var edition: ContestEdition
var weather_seed: int = 0
## id d'épreuve -> entrée de notre ville (modifiée par les contrôles).
var entries: Dictionary = {}
var forecast_labels: Dictionary = {}
var jury_button: Button
var results_panel: PanelContainer
var results_box: VBoxContainer
var last_result: Dictionary = {}


func _ready() -> void:
	theme = UiStyle.make_theme(18)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edition = ContestEdition.load_edition()
	var env_seed: String = OS.get_environment("DENDRO_CONCOURS_METEO")
	weather_seed = int(env_seed) if env_seed != "" else randi() % 100000 + 1
	for ep: Dictionary in edition.epreuves():
		entries[String(ep["id"])] = edition.default_entry(ep)
	_build()
	var shot: String = OS.get_environment("DENDRO_CONCOURS_SHOT")
	if shot != "":
		_shot(shot)


# --------------------------------------------- layout --------------------------------------------

func _build() -> void:
	var art: Texture2D = Game.load_art(ART)
	if art != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = art
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tr)
	else:
		var bg: ColorRect = ColorRect.new()
		bg.color = Color(0.20, 0.27, 0.16)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	margin.add_child(col)
	col.add_child(_header())
	var cards: HBoxContainer = HBoxContainer.new()
	cards.add_theme_constant_override("separation", 18)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(cards)
	for ep: Dictionary in edition.epreuves():
		cards.add_child(_card(ep))
	col.add_child(_footer())
	_build_results()


func _panel(alpha: float = 0.9) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.panel_box(alpha))
	return p


func _header() -> Control:
	var p: PanelContainer = _panel(0.86)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	p.add_child(h)
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(UiStyle.caps_label("%s · %s · %s" % [edition.data.get("titre", "Concours"), edition.data.get("edition", ""), edition.data.get("region", "")], 13))
	var t: Label = UiStyle.serif_label("%s contre %s" % [edition.city(), edition.rival()], 34, UiStyle.TITLE)
	v.add_child(t)
	var s: Label = UiStyle.serif_label("%s gagne le prix de la région chaque année. Cette fois, %s s'est inscrite, avec son simulateur." % [edition.rival(), edition.city()], 16, UiStyle.TEXT_DIM, 400, true)
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(s)
	var back: Button = UiStyle.button("Menu", 16, HORIZONTAL_ALIGNMENT_CENTER)
	back.name = "Concours_Menu"
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void: Game.go_title())
	h.add_child(back)
	return p


func _card(ep: Dictionary) -> Control:
	var id: String = String(ep["id"])
	var p: PanelContainer = _panel(0.9)
	p.name = "Epreuve_" + id
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var hero: String = String(ep["heros"])
	v.add_child(UiStyle.caps_label("Aide %s" % hero, 14, HERO_COLORS.get(hero, UiStyle.ACCENT)))
	var t: Label = UiStyle.serif_label(String(ep["titre"]), 24, UiStyle.TITLE)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	var c: Label = UiStyle.serif_label(String(ep.get("consigne", "")), 16, UiStyle.TEXT_DIM, 400, true)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(c)
	v.add_child(UiStyle.serif_label("Jour du jury : %s" % ContestEdition.date_text(int(ep["jour_jury"])), 16, UiStyle.ACCENT))
	v.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	if ep.has("candidats"):
		v.add_child(UiStyle.caps_label("Tes choix", 12))
		var ob: OptionButton = OptionButton.new()
		ob.name = "Choix_" + id
		for sp: String in ep["candidats"]:
			ob.add_item(ContestEdition.common_name(sp))
		ob.item_selected.connect(func(i: int) -> void: _set_entry(id, "espece", String((ep["candidats"] as Array)[i])))
		v.add_child(ob)
	if String(ep["type"]) == ContestJury.KIND_GARDEN:
		v.add_child(UiStyle.caps_label("Date de semis", 12))
		var lab: Label = UiStyle.serif_label("", 16)
		var sl: HSlider = HSlider.new()
		sl.name = "Semis_" + id
		sl.min_value = float(ep["semis_min"])
		sl.max_value = float(ep["semis_max"])
		sl.step = 5.0
		sl.value = float(entries[id]["semis"])
		lab.text = ContestEdition.date_text(int(sl.value))
		sl.value_changed.connect(func(x: float) -> void:
			lab.text = ContestEdition.date_text(int(x))
			_set_entry(id, "semis", int(x)))
		v.add_child(sl)
		v.add_child(lab)
		for opt: Array in [["arroser", "Arroser chaque semaine"], ["pailler", "Pailler le sol"]]:
			var cb: CheckBox = CheckBox.new()
			cb.name = "Option_%s_%s" % [id, opt[0]]
			cb.text = opt[1]
			cb.toggled.connect(func(on: bool) -> void: _set_entry(id, String(opt[0]), on))
			v.add_child(cb)
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	var fb: Button = UiStyle.button("Prévoir avec le simulateur", 16, HORIZONTAL_ALIGNMENT_CENTER)
	fb.name = "Prevoir_" + id
	fb.pressed.connect(_on_forecast.bind(id))
	v.add_child(fb)
	var fl: Label = UiStyle.serif_label("Le simulateur fait pousser ta plante sous plusieurs météos possibles. Il ne connaît pas celle de cette année.", 15, UiStyle.TEXT_DIM, 400, true)
	fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fl.custom_minimum_size = Vector2(0, 66)
	v.add_child(fl)
	forecast_labels[id] = fl
	return p


func _footer() -> Control:
	var h: HBoxContainer = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	jury_button = UiStyle.button("Jour du jury", 22, HORIZONTAL_ALIGNMENT_CENTER)
	jury_button.name = "Concours_Jury"
	jury_button.custom_minimum_size = Vector2(320, 52)
	jury_button.pressed.connect(_on_jury)
	h.add_child(jury_button)
	return h


func _build_results() -> void:
	# Un voile plein écran, et au centre un panneau de largeur fixe dont le contenu défile.
	results_panel = PanelContainer.new()
	results_panel.name = "Concours_Resultats"
	var veil: StyleBoxFlat = StyleBoxFlat.new()
	veil.bg_color = UiStyle.VEIL
	results_panel.add_theme_stylebox_override("panel", veil)
	results_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	results_panel.visible = false
	add_child(results_panel)
	var center: CenterContainer = CenterContainer.new()
	results_panel.add_child(center)
	var card: PanelContainer = _panel(0.97)
	center.add_child(card)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(880, 0)
	card.add_child(scroll)
	results_box = VBoxContainer.new()
	results_box.add_theme_constant_override("separation", 8)
	results_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(results_box)
	resized.connect(_fit_results.bind(scroll))
	_fit_results(scroll)


func _fit_results(scroll: ScrollContainer) -> void:
	scroll.custom_minimum_size = Vector2(minf(880.0, size.x - 80.0), maxf(200.0, size.y - 80.0))


# --------------------------------------------- actions -------------------------------------------

func _set_entry(id: String, key: String, value: Variant) -> void:
	(entries[id] as Dictionary)[key] = value
	var fl: Label = forecast_labels.get(id)
	if fl != null:
		fl.text = "Choix modifiés : relance une prévision."


func _on_forecast(id: String) -> void:
	var ep: Dictionary = edition.epreuve(id)
	var f: Dictionary = edition.forecast(ep, entries[id])
	(forecast_labels[id] as Label).text = String(f["texte"])


func _on_jury() -> void:
	last_result = edition.run(entries, weather_seed)
	_show_results(last_result)


func _show_results(r: Dictionary) -> void:
	for c: Node in results_box.get_children():
		c.queue_free()
	var winner: String = String(r["gagnant"])
	var head: String = "Égalité parfaite !" if winner == "" else ("%s bat %s !" % [edition.city(), edition.rival()] if winner == edition.city() else "%s garde son titre." % edition.rival())
	results_box.add_child(UiStyle.caps_label("Le jour du jury", 13))
	var h: Label = UiStyle.serif_label(head, 32, UiStyle.TITLE)
	h.name = "Resultat_Titre"
	results_box.add_child(h)
	results_box.add_child(UiStyle.rule())
	for row: Dictionary in r["epreuves"]:
		var t: Label = UiStyle.serif_label("%s  ·  %s" % [row["titre"], row["heros"]], 19, UiStyle.ACCENT)
		results_box.add_child(t)
		for ln: Dictionary in row["lignes"]:
			# Étoile : la meilleure note de l'épreuve (les deux villes en cas d'égalité).
			var medal: String = "  ★" if int(ln["note"]) == 100 and float(ln["raw"]) > 0.0 else ""
			var who: String = ContestEdition.common_name(String((ln["entree"] as Dictionary)["espece"]))
			var l: Label = UiStyle.serif_label("%s — %s : %d / 100%s\n      %s" % [ln["ville"], who, int(ln["note"]), medal, ln["resume"]], 16)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			results_box.add_child(l)
	results_box.add_child(UiStyle.rule())
	var tot: Dictionary = r["totaux"]
	results_box.add_child(UiStyle.serif_label("Total : %s %d · %s %d" % [edition.city(), int(tot[edition.city()]), edition.rival(), int(tot[edition.rival()])], 20, UiStyle.TITLE))
	var btns: HBoxContainer = HBoxContainer.new()
	btns.add_theme_constant_override("separation", 14)
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	var again: Button = UiStyle.button("Revenir aux choix", 16, HORIZONTAL_ALIGNMENT_CENTER)
	again.name = "Resultat_Retour"
	again.pressed.connect(func() -> void: results_panel.visible = false)
	btns.add_child(again)
	var year: Button = UiStyle.button("Nouvelle année (autre météo)", 16, HORIZONTAL_ALIGNMENT_CENTER)
	year.name = "Resultat_Annee"
	year.pressed.connect(func() -> void:
		weather_seed = randi() % 100000 + 1
		results_panel.visible = false)
	btns.add_child(year)
	results_box.add_child(btns)
	results_panel.visible = true


func _shot(path: String) -> void:
	for i: int in 4:
		await get_tree().process_frame
	if OS.get_environment("DENDRO_CONCOURS_JURY") == "1":
		for id: String in entries.keys():
			_on_forecast(id)
		_on_jury()
	for i: int in 8:
		await get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		var img: Image = get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		print("[concours] capture %d -> %s" % [img.save_png(path), path])
	get_tree().quit()
