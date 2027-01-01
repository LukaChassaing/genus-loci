class_name TitleScreen
extends Control
## Shell scene (run/main_scene): painted title screen with the menu column on the right, and the pages
## reached from it (the plant choice of the free mode, plates, options). Routes straight to the simulation when a debug /
## test hook is set (DENDRO_SHOT, DENDRO_SELFTEST, DENDRO_BENCH, DENDRO_YEARS).
##
## Hover capture: DENDRO_MENU_HOVER=<entry> [DENDRO_MENU_HOVER_K=0..1] lights that menu button (SunHover).
## Debug hook (galerie : + DENDRO_GALERIE_SURVOL, DENDRO_GALERIE_SELECTION, DENDRO_GALERIE_DEPART, DENDRO_GALERIE_PLANTATION, DENDRO_GALERIE_CHOIX) : DENDRO_SCREEN=title|mes_plantes|galerie|plate0|plate1|options|load|load_confirm (+ DENDRO_SHOT=<absolute png>, DENDRO_SIZE=WxH).
## DENDRO_SCREEN=pause|pause_save|pause_load|loading is handled by the simulation scene (it needs a running tree).

## Le menu principal : le mode libre en premier (le choix de la plante, puis la 3D en pause ; Entrée seule : un chêne
## de 10 ans en mai), le mode
## Récit (la campagne de l'atelier), le mode Curiosités (ce qui se joue à part), les options. Moins d'entrées, moins
## de distraction (décision du propriétaire, 2026-12-09).
const MENU_ENTRIES: Array = [
	["Mode libre", "libre", true],
	["Récit", "recit", true],
	["Curiosités", "curiosites", true],
	["Options", "options", true],
	["Quitter", "quitter", true],
]
## Le mode Curiosités : les éléments de jeu indépendants du récit. [libellé, id, phrase]
const CURIO_ENTRIES: Array = [
	["Charger un arbre", "charger", "Reprendre un arbre sauvegardé du mode libre."],
	["Le concours d'essai", "concours", "Une édition d'été seule : trois épreuves, un jury, Haute-Culture."],
	["La Mémoire du bois", "memoire", "Le premier récit : un chêne couché par la tempête, et l'année de son semis."],
	["Planches", "planches", "Les planches des espèces."],
]

var backdrop: PaintedBackdrop
var column: Control
var page: String = ""
var menu_buttons: Array[Button] = []
var options: OptionsPanel
var plates: PlateView
var saves: SaveBrowser
var gallery: SpeciesGallery
var my_plants: MyPlantsScreen
var _title_block: Control
var _col_content: Control
## Built inside another scene (self-test): never routes away.
var embedded: bool = false


func _ready() -> void:
	var scr: String = OS.get_environment("DENDRO_SCREEN")
	if not embedded and Story.env_route():
		return
	if not embedded and (scr.begins_with("pause") or scr == "loading" or (Game.shell_screen() == "" and Game.is_automation())):
		Game.start_simulation_direct.call_deferred()
		return
	# Parchemin (2026-12-29), comme la vue 3D et l'atelier : la colonne du menu est du papier, le texte de l'encre.
	UiStyle.paper = true
	theme = UiStyle.make_theme(18)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sz: String = OS.get_environment("DENDRO_SIZE")
	if sz != "" and DisplayServer.get_name() != "headless":
		var p: PackedStringArray = sz.split("x")
		if p.size() == 2:
			get_window().size = Vector2i(int(p[0]), int(p[1]))
	var bg: ColorRect = ColorRect.new()
	bg.color = UiStyle.PANEL
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	backdrop = PaintedBackdrop.new()
	add_child(backdrop)
	_build_title_block()
	_build_column()
	show_menu()
	if not embedded and Game.open_page == "galerie":
		Game.open_page = ""
		show_gallery()
	if not embedded:
		Music.play_on(self, Music.MENU)  # reprend la musique lancée par l'ouverture, ou la lance (rien en automatique)
	if scr != "":
		_run_screen_hook(scr)


# ------------------------------------------ layout ---------------------------------------------

func _build_title_block() -> void:
	_title_block = Control.new()
	_title_block.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title_block)
	var box: VBoxContainer = VBoxContainer.new()
	box.position = Vector2(60, 40)
	box.add_theme_constant_override("separation", 2)
	_title_block.add_child(box)
	var t: Label = UiStyle.serif_label("Bloomery", 78, UiStyle.TITLE)
	t.add_theme_font_override("font", UiStyle.font(400, false, 2))
	t.add_theme_color_override("font_color", UiStyle.TITLE)  # ivoire sur la peinture, pas l'encre du papier
	t.add_theme_color_override("font_shadow_color", UiStyle.TITLE_SHADOW)
	t.add_theme_constant_override("shadow_offset_x", 2)
	t.add_theme_constant_override("shadow_offset_y", 3)
	box.add_child(t)
	var sub: Label = UiStyle.caps_label("", 24, Color(0.98, 0.82, 0.46))
	sub.add_theme_font_override("font", UiStyle.font(400, false, 9))
	sub.add_theme_color_override("font_shadow_color", UiStyle.TITLE_SHADOW)
	sub.add_theme_constant_override("shadow_offset_x", 1)
	sub.add_theme_constant_override("shadow_offset_y", 2)
	var subm: MarginContainer = MarginContainer.new()
	subm.add_theme_constant_override("margin_left", 6)
	subm.add_child(sub)
	subm.visible = false  # le nom tient en un mot
	box.add_child(subm)
	var proto: Label = UiStyle.serif_label("prototype", 15, Color(0.95, 0.90, 0.75), 400, true)
	proto.add_theme_color_override("font_color", Color(0.95, 0.90, 0.75))
	proto.add_theme_color_override("font_shadow_color", UiStyle.TITLE_SHADOW)
	proto.add_theme_constant_override("shadow_offset_y", 1)
	var protom: MarginContainer = MarginContainer.new()
	protom.add_theme_constant_override("margin_left", 6)
	protom.add_theme_constant_override("margin_top", 8)
	protom.add_child(proto)
	box.add_child(protom)


func _build_column() -> void:
	column = Control.new()
	column.anchor_left = 0.66
	column.anchor_right = 1.0
	column.anchor_top = 0.0
	column.anchor_bottom = 1.0
	column.offset_left = 0
	add_child(column)
	var bg: ColorRect = ColorRect.new()
	bg.color = Color(UiStyle.P_BG, 0.93)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	column.add_child(bg)
	var edge: ColorRect = ColorRect.new()
	edge.color = Color(UiStyle.P_LINE, 0.9)
	edge.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	edge.offset_right = 1.0
	column.add_child(edge)
	_col_content = MarginContainer.new()
	_col_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_col_content.add_theme_constant_override("margin_left", 36)
	_col_content.add_theme_constant_override("margin_right", 36)
	_col_content.add_theme_constant_override("margin_top", 32)
	_col_content.add_theme_constant_override("margin_bottom", 26)
	column.add_child(_col_content)


func _clear_column() -> void:
	for c: Node in _col_content.get_children():
		_col_content.remove_child(c)
		c.queue_free()
	menu_buttons.clear()
	options = null
	saves = null
	if gallery != null:
		gallery.visible = false  # show_gallery la remontre ; toute autre page la cache (Retour vers le menu)


# ------------------------------------------- pages ---------------------------------------------

func show_menu() -> void:
	_clear_column()
	_set_plates(false)
	page = "menu"
	_title_block.visible = true
	backdrop.visible = true
	column.visible = true
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_col_content.add_child(v)
	var head: Label = UiStyle.caps_label("Menu principal", 13)
	v.add_child(head)
	v.add_child(UiStyle.rule())
	var spacer: Control = Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	v.add_child(spacer)
	for e: Array in MENU_ENTRIES:
		var b: Button = UiStyle.button(e[0], 20)
		b.custom_minimum_size = Vector2(0, 46)
		b.name = "Menu_" + (e[1] as String)
		if not (e[2] as bool):
			b.disabled = true
			b.focus_mode = Control.FOCUS_NONE
			var tag: Label = UiStyle.serif_label("à venir", 14, UiStyle.TEXT_DIM, 400, true)
			tag.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
			tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			tag.grow_vertical = Control.GROW_DIRECTION_BOTH
			tag.offset_right = -18
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(tag)
		else:
			b.pressed.connect(_on_menu.bind(e[1] as String))
			SunHover.attach(b)  # survol : la lumière se lève derrière le bouton
		v.add_child(b)
		menu_buttons.append(b)
	var foot: Label = UiStyle.serif_label("↑ ↓ naviguer · Entrée choisir · Échap retour", 13, UiStyle.TEXT_DIM, 400, true)
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var fm: MarginContainer = MarginContainer.new()
	fm.add_theme_constant_override("margin_top", 28)
	fm.add_child(foot)
	v.add_child(fm)
	for b: Button in menu_buttons:
		if not b.disabled:
			UiStyle.focus_later(b)
			break


func _on_menu(which: String) -> void:
	match which:
		"recit":
			show_story()
		"curiosites":
			show_curios()
		"atelier":
			Game.go_atelier()
		"concours":
			Game.go_contest()
		"memoire":
			show_recit()
		"libre":
			show_free()
		"arboretum", "galerie":
			show_gallery()
		"charger":
			show_load()
		"planches":
			show_plates(0)
		"options":
			show_options()
		"quitter":
			Game.quit_game()


## Le mode Récit : la campagne de l'atelier (Bloomery). Reprendre la partie, ou en commencer une nouvelle
## (un second clic confirme l'effacement de la partie en cours).
func show_story() -> void:
	_clear_column()
	_set_plates(false)
	page = "story"
	var v: VBoxContainer = VBoxContainer.new()
	v.name = "Page_Recit"
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_col_content.add_child(v)
	v.add_child(UiStyle.caps_label("Le mode Récit", 13))
	v.add_child(UiStyle.rule())
	var intro: Label = UiStyle.serif_label("Line et Carl, l'Atelier des serres de Clairsève, trois laboratoires et trois ans de concours pour battre Haute-Culture.", 16, UiStyle.TEXT_DIM, 400, true)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(intro)
	var has: bool = FileAccess.file_exists(AtelierState.SAVE_PATH)
	if has:
		var r: Button = UiStyle.button("Reprendre", 20)
		r.name = "Recit_reprendre"
		r.custom_minimum_size = Vector2(0, 46)
		r.pressed.connect(func() -> void: Game.go_atelier())
		v.add_child(r)
		menu_buttons.append(r)
	var c: Button = UiStyle.button("Nouvelle partie", 20)
	c.name = "Recit_nouvelle"
	c.custom_minimum_size = Vector2(0, 46)
	c.pressed.connect(func() -> void:
		if has and not c.has_meta("confirm"):
			c.set_meta("confirm", true)
			c.text = "Effacer la partie en cours ? Cliquer encore"
			return
		DirAccess.remove_absolute(ProjectSettings.globalize_path(AtelierState.SAVE_PATH))
		Game.atelier = null
		Game.go_atelier())
	v.add_child(c)
	menu_buttons.append(c)
	var back: Button = UiStyle.button("Retour", 18)
	back.pressed.connect(show_menu)
	v.add_child(back)
	UiStyle.focus_later(menu_buttons[0])


## Le mode Curiosités : ce qui se joue à part du récit, une phrase sous chaque entrée.
func show_curios() -> void:
	_clear_column()
	_set_plates(false)
	backdrop.visible = true
	page = "curiosites"
	var v: VBoxContainer = VBoxContainer.new()
	v.name = "Page_Curiosites"
	v.add_theme_constant_override("separation", 8)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_col_content.add_child(v)
	v.add_child(UiStyle.caps_label("Le mode Curiosités", 13))
	v.add_child(UiStyle.rule())
	for e: Array in CURIO_ENTRIES:
		var b: Button = UiStyle.button(e[0], 19)
		b.name = "Curio_" + String(e[1])
		b.custom_minimum_size = Vector2(0, 42)
		b.pressed.connect(_on_menu.bind(String(e[1])))
		SunHover.attach(b)
		v.add_child(b)
		menu_buttons.append(b)
		var l: Label = UiStyle.serif_label(String(e[2]), 14, UiStyle.TEXT_DIM, 400, true)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	var back: Button = UiStyle.button("Retour", 18)
	back.pressed.connect(show_menu)
	v.add_child(back)
	UiStyle.focus_later(menu_buttons[0])


## « Récit » : la Mémoire du bois. Reprendre la partie en cours, ou en commencer une (la précédente est effacée).
func show_recit() -> void:
	_clear_column()
	_set_plates(false)
	page = "recit"
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_col_content.add_child(v)
	v.add_child(UiStyle.caps_label("Bloomery : la Mémoire du bois", 13))
	v.add_child(UiStyle.rule())
	var intro: Label = UiStyle.serif_label("Un chêne couché par la tempête. Dans une rondelle de son bois, on lit l'année où il a été semé.", 16, UiStyle.TEXT_DIM, 400, true)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(intro)
	if Story.has_save():
		var r: Button = UiStyle.button("Reprendre", 20)
		r.name = "Recit_reprendre"
		r.custom_minimum_size = Vector2(0, 46)
		r.pressed.connect(func() -> void: Story.resume())
		v.add_child(r)
		menu_buttons.append(r)
	var c: Button = UiStyle.button("Commencer" if not Story.has_save() else "Recommencer", 20)
	c.name = "Recit_commencer"
	c.custom_minimum_size = Vector2(0, 46)
	if Story.has_save():
		# Recommencer efface la partie en cours : un second clic le confirme (§7.3).
		c.pressed.connect(func() -> void:
			if c.has_meta("confirm"):
				Story.start_new()
			else:
				c.set_meta("confirm", true)
				c.text = "Effacer la partie en cours ? Cliquer encore")
	else:
		c.pressed.connect(func() -> void: Story.start_new())
	v.add_child(c)
	menu_buttons.append(c)
	var back: Button = UiStyle.button("Retour", 18)
	back.pressed.connect(show_curios)
	v.add_child(back)
	UiStyle.focus_later(menu_buttons[0])


## « Charger »: saved trees, newest first; loading opens the simulation scene, which regrows the tree.
func show_load() -> void:
	_clear_column()
	_set_plates(false)
	page = "load"
	_title_block.visible = true
	saves = SaveBrowser.new("load")
	saves.load_requested.connect(func(path: String) -> void: Game.load_save(path))
	saves.closed.connect(show_curios)
	_col_content.add_child(saves)


func show_options() -> void:
	_clear_column()
	_set_plates(false)
	page = "options"
	_title_block.visible = true
	options = OptionsPanel.new()
	options.closed.connect(show_menu)
	_col_content.add_child(options)
	options.focus_first()


func show_plates(index: int) -> void:
	_clear_column()
	page = "plates"
	_title_block.visible = false
	if plates == null:
		plates = PlateView.new()
		plates.closed.connect(show_curios)
		add_child(plates)
	plates.set_species(index)
	_set_plates(true)


## Le mode libre : « Mes plantes » s'il y en a de sauvegardées (les reprendre, ou en planter une nouvelle), sinon
## directement la galerie.
func show_free() -> void:
	if MyPlantsScreen.list_plants().is_empty():
		show_gallery()
	else:
		show_my_plants()


## « Mes plantes » (MyPlantsScreen, pleine page) : un clic reprend une plante, « Nouvelle plante » ouvre la galerie.
func show_my_plants() -> void:
	_clear_column()
	_set_plates(false)
	page = "mes_plantes"
	_title_block.visible = false
	backdrop.visible = false
	column.visible = false
	if gallery != null:
		gallery.visible = false
	if my_plants == null:
		my_plants = MyPlantsScreen.new()
		my_plants.closed.connect(show_menu)
		my_plants.new_plant.connect(show_gallery)
		my_plants.gallery_requested.connect(show_gallery)
		my_plants.launch_requested.connect(func(i: int, years: int, extra: Dictionary) -> void:
			Game.start_simulation(i, SpeciesGallery._soil_keep, -1, years, years > 0, extra))
		my_plants.opened.connect(func(path: String) -> void: Game.load_save(path))
		add_child(my_plants)
	else:
		my_plants.refresh()
	my_plants.visible = true
	my_plants.focus_first()


## Le mode libre : le choix de la plante (SpeciesGallery, pleine page : sélection, puis départ). « Planter » lance la plante en 3D,
## avec le sol et l'âge du bandeau du bas ; la graine est tirée en silence (main.gd), la 3D s'ouvre en pause.
## `purpose` (« Ajouter une plante ») : "graine", "plant" ou "ogm" (SpeciesGallery.purpose) ; "" : le choix complet.
func show_gallery(purpose: String = "") -> void:
	_clear_column()
	_set_plates(false)
	page = "galerie"
	_title_block.visible = false
	backdrop.visible = false
	column.visible = false
	if my_plants != null:
		my_plants.visible = false
	if gallery == null:
		gallery = SpeciesGallery.new()
		gallery.name = "Galerie"
		gallery.closed.connect(func() -> void:
			if MyPlantsScreen.list_plants().is_empty():
				show_menu()
			else:
				show_my_plants())
		gallery.picked.connect(_on_gallery_picked)
		add_child(gallery)
	gallery.set_purpose(purpose)
	gallery.visible = true
	gallery.focus_first()


## La galerie a choisi l'espèce `i` : selon son but, le tirage de la graine dans « Mes plantes », un plant conforme,
## une graine pour l'éditeur de génome (OGM), ou le départ complet d'avant.
func _on_gallery_picked(i: int) -> void:
	match gallery.purpose:
		"graine":
			show_my_plants()
			my_plants.new_b.visible = false
			my_plants.flow.open_seed(i, my_plants.entries)
		"plant":
			Game.start_simulation(i, gallery.start_soil(), -1, gallery.start_years(), true, {"origin": "plant"})
		"ogm":
			Game.start_simulation(i, gallery.start_soil(), -1, 0, false, {"origin": "ogm", "open_editor": true})
		_:
			Game.start_simulation(i, gallery.start_soil(), -1, gallery.start_years(), true)


## Capture : DENDRO_AJOUT=choix|graine:<id espèce>|croiser|croiser2|croiser3|ogm ouvre cet état de « Ajouter une plante »
## (croiser2 : la sélection 1 prise, la 2 dans la bibliothèque ; croiser3 : les deux prises, la graine attendue).
func _capture_add_flow(what: String) -> void:
	if what == "":
		return
	await get_tree().process_frame
	var f: AddPlantFlow = my_plants.flow
	my_plants.open_flow()
	if what.begins_with("graine:"):
		var i: int = TreeSim.new().find_species(what.get_slice(":", 1))
		f.open_seed(maxi(0, i), my_plants.entries)
	elif what != "choix":
		f._on_way("croiser" if what.begins_with("croiser") else "ogm")
		if what in ["croiser2", "croiser3"]:
			var first: Dictionary = f.plants[0] if not f.plants.is_empty() else f.library_plant(0)
			f.pick(0, first)
			f.cross_tab = "biblio"
			if what == "croiser3":
				f.pick(1, f.library_plant(int(f._index_of.get(String(first.get("species", "")), 0))))
			else:
				f._fill()


func _set_plates(on: bool) -> void:
	if gallery != null and page != "galerie":
		gallery.visible = false
	if my_plants != null:
		my_plants.visible = false  # show_my_plants la rallume
	if plates != null:
		plates.visible = on
	backdrop.visible = not on
	column.visible = not on


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		if page == "galerie":
			return  # la galerie traite Échap (retour à sa page d'origine)
		if page == "mes_plantes":
			if not my_plants.cancel():
				show_menu()
			get_viewport().set_input_as_handled()
			return
		if page in ["load", "plates", "recit"]:
			show_curios()
			get_viewport().set_input_as_handled()
		elif page != "menu":
			show_menu()
			get_viewport().set_input_as_handled()


# ------------------------------------------ screenshots ----------------------------------------

func _run_screen_hook(scr: String) -> void:
	# Capture du survol : DENDRO_MENU_HOVER=<entrée> (atelier, concours…) allume ce bouton en pleine lumière ;
	# DENDRO_MENU_HOVER_K=<0..1> pour un instant de la transition.
	var hv: String = OS.get_environment("DENDRO_MENU_HOVER")
	if hv != "" and page == "menu":
		var hb: Node = _col_content.find_child("Menu_" + hv, true, false)
		if hb != null and hb.has_node("SunHover"):
			var kv: String = OS.get_environment("DENDRO_MENU_HOVER_K")
			(hb.get_node("SunHover") as SunHover).set_lit(float(kv) if kv != "" else 1.0)
	match scr:
		"mes_plantes":
			show_my_plants()
			_capture_add_flow(OS.get_environment("DENDRO_AJOUT"))
		"story":
			show_story()
		"curios":
			show_curios()
		"galerie":
			show_gallery()
			var gf: String = OS.get_environment("DENDRO_GALERIE_FILTRE")  # « catégorie|famille » pour une capture
			if gf != "":
				var gp: PackedStringArray = gf.split("|")
				gallery.set_filters(gp[0], gp[1] if gp.size() > 1 else "")
			var choix: String = OS.get_environment("DENDRO_GALERIE_CHOIX")  # le parcours réel : cette fiche est choisie
			if choix != "":
				await get_tree().process_frame
				var age_env: String = OS.get_environment("DENDRO_GALERIE_AGE")  # index de l'âge de départ (0 : graine)
				if age_env != "":
					gallery.age_seg.buttons[int(age_env)].pressed.emit()
				gallery.choose(TreeSim.new().find_species(choix))
				return
			# Captures : DENDRO_GALERIE_SURVOL=<id> allume cette fiche (soulevée, au vent, l'autre organe) ;
			# DENDRO_GALERIE_SELECTION=<id> la sélectionne (le volet du bas) ; DENDRO_GALERIE_DEPART=<id> ouvre son départ ;
			# DENDRO_GALERIE_PLANTATION=<id> montre la carte « la plante pousse » de cette plante.
			var survol: String = OS.get_environment("DENDRO_GALERIE_SURVOL")
			if survol != "":
				await get_tree().process_frame
				var si: int = TreeSim.new().find_species(survol)
				gallery._scroll.ensure_control_visible(gallery.cards[si])
				gallery.cards[si].mouse_entered.emit()
				for f: int in 40:
					await get_tree().process_frame
			var sel: String = OS.get_environment("DENDRO_GALERIE_SELECTION")
			if sel != "":
				await get_tree().process_frame
				var ki: int = TreeSim.new().find_species(sel)
				gallery._scroll.ensure_control_visible(gallery.cards[ki])
				gallery.select(ki)
				for f: int in 40:
					await get_tree().process_frame
			var dep: String = OS.get_environment("DENDRO_GALERIE_DEPART")
			if dep != "":
				await get_tree().process_frame
				gallery.open_depart(TreeSim.new().find_species(dep))
				for f: int in 30:
					await get_tree().process_frame
			var plant: String = OS.get_environment("DENDRO_GALERIE_PLANTATION")
			if plant != "":
				gallery.show_launch(TreeSim.new().find_species(plant))
		"options":
			show_options()
		"load":
			show_load()
		"load_confirm":  # the deletion confirmation of the first save
			show_load()
			await get_tree().process_frame
			saves._on_delete()
		"plate0":
			show_plates(0)
		"plate1":
			show_plates(1)
	var shot: String = OS.get_environment("DENDRO_SHOT")
	if shot == "":
		return
	var tries: int = 0
	while tries < 1200 and page != "galerie" and not backdrop.settled:
		await get_tree().process_frame
		tries += 1
	for i: int in 8:
		await get_tree().process_frame
	if DisplayServer.get_name() == "headless":
		print("[dendro] headless: screenshot skipped")
	else:
		var img: Image = get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(shot.get_base_dir())
		var err: int = img.save_png(shot)
		print("[dendro] screen '%s' saved (%d, %dx%d) -> %s" % [scr, err, img.get_width(), img.get_height(), shot])
	get_tree().quit()
