class_name AtelierScreen
extends Control
## L'atelier des serres (docs/jeu/seed_master.md §6.10) : une scène peinte avec des points cliquables (PoiLayer,
## hérité du récit), la barre du haut (semaine, date, temps de Line et de Carl, crédits), la barre d'icônes du bas,
## les planches des serres et du verger, le simulateur, « Finir la semaine » et son bilan.
##
## L'état de la partie vit dans l'autoload Game (`Game.atelier`), pour survivre à un passage en vue 3D.
## Crochets de test : DENDRO_ATELIER_SHOT=<png> (capture ; DENDRO_ATELIER_BILAN=1 : après une semaine),
## DENDRO_ATELIER_PANNEAU=<serres|verger|simulateur…> (ouvre ce panneau après dix semaines), DENDRO_ATELIER_METEO=<graine> (nouvelle partie avec cette météo, sans lire la sauvegarde).

const ART: String = "atelier/atelier_serres"
## Points cliquables, en coordonnées normalisées du tableau (placés sur la peinture de l'atelier).
const POIS: Array = [
	{"id": "serres", "etiquette": "Serres de Line", "zone": [[0.01, 0.16], [0.36, 0.16], [0.36, 0.64], [0.01, 0.64]]},
	{"id": "grainotheque", "etiquette": "Grainothèque", "zone": [[0.40, 0.28], [0.53, 0.28], [0.53, 0.50], [0.40, 0.50]]},
	{"id": "simulateur", "etiquette": "Simulateur", "zone": [[0.54, 0.36], [0.70, 0.36], [0.70, 0.74], [0.54, 0.74]]},
	{"id": "verger", "etiquette": "Verger de Carl", "zone": [[0.71, 0.17], [0.99, 0.17], [0.99, 0.64], [0.71, 0.64]]},
	{"id": "laboratoire", "etiquette": "Laboratoire", "zone": [[0.01, 0.68], [0.45, 0.68], [0.45, 0.88], [0.01, 0.88]]},
]
const HERO_COLORS: Dictionary = {"Line": Color(0.62, 0.86, 0.52), "Carl": Color(0.98, 0.62, 0.58)}

var state: AtelierState
var bg: TextureRect
var pois: PoiLayer
var top_label: Label
var time_label: Label
var money_label: Label
var modal: PanelContainer
var modal_box: VBoxContainer
var message: Label
var _sim_choice: Array = []


func _ready() -> void:
	theme = UiStyle.make_theme(18)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var env_meteo: String = OS.get_environment("DENDRO_ATELIER_METEO")
	if env_meteo != "":
		Game.atelier = AtelierState.new_game(int(env_meteo))
	elif Game.atelier == null:
		Game.atelier = AtelierState.load_game()
		if Game.atelier == null:
			Game.atelier = AtelierState.new_game(randi() % 100000 + 1)
	state = Game.atelier
	_build()
	resized.connect(_layout)
	_layout()
	_refresh()
	var shot: String = OS.get_environment("DENDRO_ATELIER_SHOT")
	if shot != "":
		_shot(shot)


# --------------------------------------------- layout --------------------------------------------

func _build() -> void:
	var fallback: ColorRect = ColorRect.new()
	fallback.color = Color(0.22, 0.30, 0.22)
	fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fallback)
	bg = TextureRect.new()
	bg.texture = Game.load_art(ART)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	pois = PoiLayer.new()
	pois.set_pois(POIS)
	pois.poi_clicked.connect(_on_poi)
	add_child(pois)
	add_child(_top_bar())
	add_child(_bottom_bar())
	modal = PanelContainer.new()
	modal.name = "Atelier_Modal"
	var veil: StyleBoxFlat = StyleBoxFlat.new()
	veil.bg_color = UiStyle.VEIL
	modal.add_theme_stylebox_override("panel", veil)
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.visible = false
	add_child(modal)
	var center: CenterContainer = CenterContainer.new()
	modal.add_child(center)
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiStyle.panel_box(0.97))
	center.add_child(card)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = "Atelier_Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card.add_child(scroll)
	modal_box = VBoxContainer.new()
	modal_box.add_theme_constant_override("separation", 8)
	modal_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(modal_box)


func _layout() -> void:
	var t: Texture2D = bg.texture
	var ar: float = 16.0 / 9.0 if t == null else float(t.get_width()) / float(t.get_height())
	var w: float = maxf(size.x, size.y * ar)
	var h: float = w / ar
	var r: Rect2 = Rect2((size - Vector2(w, h)) * 0.5, Vector2(w, h))
	bg.position = r.position
	bg.size = r.size
	pois.art_rect = r
	pois.queue_redraw()
	_fit_modal()


func _fit_modal_later() -> void:
	# La taille minimale du contenu n'est recalculée qu'à l'image suivante.
	await get_tree().process_frame
	_fit_modal()


## La fenêtre prend la hauteur de son contenu, sans dépasser l'écran (au-delà, elle défile).
func _fit_modal() -> void:
	var scroll: ScrollContainer = modal.find_child("Atelier_Scroll", true, false) as ScrollContainer
	if scroll != null:
		var h: float = modal_box.get_combined_minimum_size().y
		scroll.custom_minimum_size = Vector2(minf(900.0, size.x - 80.0), clampf(h, 120.0, maxf(240.0, size.y - 120.0)))


func _bar_panel() -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.panel_box(0.88))
	return p


func _top_bar() -> Control:
	var p: PanelContainer = _bar_panel()
	p.name = "Atelier_Haut"
	p.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	p.offset_left = 24
	p.offset_right = -24
	p.offset_top = 16
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	p.add_child(h)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_child(UiStyle.caps_label("L'atelier des serres · %s" % state.cfg.get("ville", "Clairsève"), 12))
	top_label = UiStyle.serif_label("", 24, UiStyle.TITLE)
	v.add_child(top_label)
	h.add_child(v)
	time_label = UiStyle.serif_label("", 17)
	time_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	time_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(time_label)
	money_label = UiStyle.serif_label("", 17, UiStyle.ACCENT)
	money_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(money_label)
	var end: Button = UiStyle.button("Finir la semaine", 18, HORIZONTAL_ALIGNMENT_CENTER)
	end.name = "Atelier_FinSemaine"
	end.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	end.pressed.connect(_on_end_week)
	h.add_child(end)
	var menu: Button = UiStyle.button("Menu", 16, HORIZONTAL_ALIGNMENT_CENTER)
	menu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu.pressed.connect(func() -> void:
		state.save()
		Game.go_title())
	h.add_child(menu)
	return p


func _bottom_bar() -> Control:
	var p: PanelContainer = _bar_panel()
	p.name = "Atelier_Bas"
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_bottom = -16
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	# [id, libellé, actif] : les entrées « à venir » restent visibles mais inactives (comme le menu principal).
	for e: Array in [["simulateur", "Simulateur", true], ["grainotheque", "Grainothèque", true], ["demandes", "Demandes", true], ["journal", "Journal", true],
			["genes", "Arbre des gènes", false], ["reputation", "Réputation", false], ["echanges", "Échanges", false], ["carte", "Carte", false]]:
		var b: Button = UiStyle.button(e[1], 15, HORIZONTAL_ALIGNMENT_CENTER)
		b.name = "Barre_" + String(e[0])
		if bool(e[2]):
			b.pressed.connect(_on_poi.bind(String(e[0])))
		else:
			b.disabled = true
			b.tooltip_text = "À venir"
		h.add_child(b)
	return p


func _refresh() -> void:
	top_label.text = "Semaine %d · %s" % [state.week(), state.date_text()]
	time_label.text = "Temps cette semaine : Line %d/%d · Carl %d/%d" % [state.time_left("Line"), state.budget("Line"), state.time_left("Carl"), state.budget("Carl")]
	money_label.text = "%d crédits · réputation %d" % [state.credits, state.reputation]


# --------------------------------------------- fenêtres ------------------------------------------

func _open(title: String, hero: String = "") -> void:
	for c: Node in modal_box.get_children():
		modal_box.remove_child(c)
		c.queue_free()
	var head: HBoxContainer = HBoxContainer.new()
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if hero != "":
		v.add_child(UiStyle.caps_label("Aide %s" % hero, 13, HERO_COLORS.get(hero, UiStyle.ACCENT)))
	var t: Label = UiStyle.serif_label(title, 28, UiStyle.TITLE)
	t.name = "Modal_Titre"
	v.add_child(t)
	head.add_child(v)
	var close: Button = UiStyle.button("Fermer", 15, HORIZONTAL_ALIGNMENT_CENTER)
	close.name = "Modal_Fermer"
	close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(_close)
	head.add_child(close)
	modal_box.add_child(head)
	modal_box.add_child(UiStyle.rule())
	message = UiStyle.serif_label("", 15, UiStyle.URGENT, 400, true)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal.visible = true
	pois.enabled = false
	_fit_modal_later()


func _close() -> void:
	modal.visible = false
	pois.enabled = true
	_refresh()


func _text(s: String, size: int = 16, col: Color = UiStyle.TEXT, italic: bool = false) -> Label:
	var l: Label = UiStyle.serif_label(s, size, col, 400, italic)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal_box.add_child(l)
	return l


func _on_poi(id: String) -> void:
	match id:
		"serres", "verger":
			_show_place(id)
		"simulateur":
			_show_simulator()
		"grainotheque":
			_show_stock()
		"demandes":
			_show_requests()
		"journal":
			_show_journal()
		"laboratoire":
			_open("Le laboratoire")
			_text("Les croisements, les études et les modifications génétiques arriveront ici (jalon M6 du moteur). À venir.", 16, UiStyle.TEXT_DIM, true)


func _show_place(lieu: String) -> void:
	var info: Dictionary = (state.cfg.get("lieux", {}) as Dictionary).get(lieu, {})
	var hero: String = String(info.get("heros", ""))
	_open(String(info.get("titre", lieu)), hero)
	_text("%s a encore %d unités de temps cette semaine. Places : %d libres." % [hero, state.time_left(hero), state.places_left(lieu)], 15, UiStyle.TEXT_DIM)
	modal_box.add_child(message)
	for p: Dictionary in state.live_plants(lieu):
		var id: int = int(p["id"])
		var row: VBoxContainer = VBoxContainer.new()
		row.name = "Plante_%d" % id
		var st: Dictionary = state.status(id)
		var age: String = "planche semée le %s" % state.date_text(int(p["debut"])) if bool(p["lit"]) else "arrivée le %s" % state.date_text(int(p["debut"]))
		row.add_child(UiStyle.serif_label("%s  ·  %s" % [ContestEdition.common_name(String(p["espece"])), age], 18, UiStyle.ACCENT))
		var s: Label = UiStyle.serif_label(String(st["texte"]), 15, UiStyle.TEXT_DIM, 400, true)
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(s)
		var btns: HBoxContainer = HBoxContainer.new()
		btns.add_theme_constant_override("separation", 8)
		for a: Array in state.actions_for(p):
			var b: Button = UiStyle.button("%s (%d)" % [a[1], state.cost(String(a[0]))], 14, HORIZONTAL_ALIGNMENT_CENTER)
			b.name = "Action_%d_%s" % [id, a[0]]
			b.disabled = state.time_left(hero) < state.cost(String(a[0]))
			b.pressed.connect(_on_action.bind(lieu, id, String(a[0])))
			btns.add_child(b)
		row.add_child(btns)
		modal_box.add_child(row)
		modal_box.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	var choices: Array = state.plantable(lieu)
	if choices.is_empty():
		_text("La grainothèque n'a rien à mettre ici.", 15, UiStyle.TEXT_DIM, true)
	else:
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var ob: OptionButton = OptionButton.new()
		ob.name = "Semer_Choix"
		for sp: String in choices:
			ob.add_item("%s (%d)" % [ContestEdition.common_name(sp), int(state.stock[sp])])
		h.add_child(ob)
		var verb: String = "Semer / planter (%d)" % state.cost("semer")
		var b: Button = UiStyle.button(verb, 15, HORIZONTAL_ALIGNMENT_CENTER)
		b.name = "Semer_" + lieu
		b.pressed.connect(func() -> void:
			var err: String = state.sow(lieu, String(choices[ob.selected]))
			_after(lieu, err))
		h.add_child(b)
		modal_box.add_child(h)


func _on_action(lieu: String, id: int, action: String) -> void:
	_after(lieu, state.act(id, action))


func _after(lieu: String, err: String) -> void:
	state.save()
	_show_place(lieu)
	message.text = err
	_refresh()


func _show_stock() -> void:
	_open("La grainothèque")
	var keys: Array = state.stock.keys()
	keys.sort()
	for sp: String in keys:
		var kind: String = "graines" if state.is_bed_species(sp) else "plants de pépinière"
		_text("%s : %d %s" % [ContestEdition.common_name(sp), int(state.stock[sp]), kind])
	_text("Récolter un fruit mûr rend des graines de la même plante.", 15, UiStyle.TEXT_DIM, true)


func _show_requests() -> void:
	_open("Les demandes des habitants")
	for r: Dictionary in state.requests():
		var col: Color = UiStyle.TEXT if String(r["etat"]) == "en cours" else (UiStyle.ACCENT if String(r["etat"]) == "accomplie" else UiStyle.TEXT_OFF)
		_text("%s — %s" % [r["texte"], r["etat"]], 16, col)


func _show_journal() -> void:
	_open("Le journal")
	var lines: Array = state.journal.duplicate()
	lines.reverse()
	for l: String in lines:
		_text(l, 15)


func _show_simulator() -> void:
	_open("Le simulateur")
	_text("Le simulateur projette une plante telle qu'elle est aujourd'hui sous plusieurs météos possibles. Il ne connaît pas la vraie.", 15, UiStyle.TEXT_DIM, true)
	modal_box.add_child(message)
	_sim_choice = state.live_plants()
	if _sim_choice.is_empty():
		_text("Aucune plante à projeter.")
		return
	var ob: OptionButton = OptionButton.new()
	ob.name = "Sim_Choix"
	for p: Dictionary in _sim_choice:
		ob.add_item("%s (%s)" % [ContestEdition.common_name(String(p["espece"])), "serres" if String(p["lieu"]) == "serres" else "verger"])
	modal_box.add_child(ob)
	var lab: Label = UiStyle.serif_label("", 16)
	var sl: HSlider = HSlider.new()
	sl.name = "Sim_Jours"
	sl.min_value = 7
	sl.max_value = 182
	sl.step = 7
	sl.value = 28
	lab.text = "Jusqu'au %s" % state.date_text(state.day + int(sl.value))
	sl.value_changed.connect(func(x: float) -> void: lab.text = "Jusqu'au %s" % state.date_text(state.day + int(x)))
	modal_box.add_child(sl)
	modal_box.add_child(lab)
	var out: Label = _text("", 16, UiStyle.ACCENT)
	out.name = "Sim_Resultat"
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var proj: Button = UiStyle.button("Projeter", 16, HORIZONTAL_ALIGNMENT_CENTER)
	proj.name = "Sim_Projeter"
	proj.pressed.connect(func() -> void:
		var p: Dictionary = _sim_choice[ob.selected]
		out.text = String(state.forecast(int(p["id"]), state.day + int(sl.value))["texte"]))
	h.add_child(proj)
	var view: Button = UiStyle.button("Voir en 3D", 16, HORIZONTAL_ALIGNMENT_CENTER)
	view.name = "Sim_3D"
	view.pressed.connect(func() -> void:
		var p: Dictionary = _sim_choice[ob.selected]
		var copy: TreeSim = state.copy_for_view(int(p["id"]))
		if copy != null:
			state.save()
			Game.open_plant_view(copy, "res://atelier.tscn"))
	h.add_child(view)
	modal_box.add_child(h)
	_text("La vue 3D montre une copie : ce qu'on y fait ne change pas la plante de l'atelier.", 14, UiStyle.TEXT_DIM, true)


# --------------------------------------------- semaine -------------------------------------------

func _on_end_week() -> void:
	var left: Array = []
	for hero: String in ["Line", "Carl"]:
		if state.time_left(hero) > 0:
			left.append("%s (%d)" % [hero, state.time_left(hero)])
	if left.is_empty():
		_do_end_week()
		return
	_open("Finir la semaine ?")
	_text("Il reste du temps à %s. Il sera perdu." % " et ".join(left))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var back: Button = UiStyle.button("Revenir", 16, HORIZONTAL_ALIGNMENT_CENTER)
	back.pressed.connect(_close)
	h.add_child(back)
	var go: Button = UiStyle.button("Finir la semaine", 16, HORIZONTAL_ALIGNMENT_CENTER)
	go.name = "Confirmer_FinSemaine"
	go.pressed.connect(_do_end_week)
	h.add_child(go)
	modal_box.add_child(h)


func _do_end_week() -> void:
	var b: Dictionary = state.end_week()
	state.save()
	_open(String(b["titre"]))
	if float(b["tmin"]) != INF:
		_text("Températures moyennes du jour : de %s à %s °C." % [UiStyle.num(float(b["tmin"]), 1), UiStyle.num(float(b["tmax"]), 1)], 15, UiStyle.TEXT_DIM)
	if (b["lignes"] as Array).is_empty():
		_text("Rien de notable dans les serres ni au verger.")
	for l: String in b["lignes"]:
		_text("· " + l)
	for r: String in b["demandes"]:
		_text(r, 16, UiStyle.ACCENT)
	var c: Button = UiStyle.button("Continuer", 16, HORIZONTAL_ALIGNMENT_CENTER)
	c.name = "Bilan_Continuer"
	c.pressed.connect(_close)
	modal_box.add_child(c)
	_refresh()


func _shot(path: String) -> void:
	for i: int in 4:
		await get_tree().process_frame
	if OS.get_environment("DENDRO_ATELIER_BILAN") == "1":
		state.sow("serres", "solanum_lycopersicum")
		_do_end_week()
	var panel: String = OS.get_environment("DENDRO_ATELIER_PANNEAU")
	if panel != "":
		state.sow("serres", "solanum_lycopersicum")
		state.sow("serres", "salvia_officinalis")
		for w: int in 10:
			state.end_week()
		_refresh()
		_on_poi(panel)
	if OS.get_environment("DENDRO_ATELIER_3D") == "1":
		# Ouvre la copie 3D du premier arbre du verger ; la scène 3D fait sa propre capture (DENDRO_SHOT).
		for w: int in 10:
			state.end_week()
		Game.open_plant_view(state.copy_for_view(int(state.live_plants("verger")[0]["id"])), "res://atelier.tscn")
		return
	for i: int in 8:
		await get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		var img: Image = get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		print("[atelier] capture %d -> %s" % [img.save_png(path), path])
	get_tree().quit()
