class_name UiSelftest
extends RefCounted
## Self-test of the shell screens (title, arboretum setup, plates, options, pause, settings round-trip, HUD fit),
## then of the redesigned in-game interface (HudSelftest).
## Called from main.gd's self-test with its `_check(name, ok, detail)`; builds nodes only, never reads pixels
## (the headless renderer is a dummy).

static func run(host: Node, check: Callable) -> void:
	var tree: SceneTree = host.get_tree()

	# Title screen: the menu entries, the "à venir" ones disabled.
	var title: TitleScreen = TitleScreen.new()
	title.embedded = true
	host.add_child(title)
	await tree.process_frame
	var disabled: int = 0
	for b: Button in title.menu_buttons:
		if b.disabled:
			disabled += 1
	var off: int = 0
	for e: Array in TitleScreen.MENU_ENTRIES:
		off += 0 if bool(e[2]) else 1
	check.call("title: one button per menu entry", title.menu_buttons.size() == TitleScreen.MENU_ENTRIES.size(), str(title.menu_buttons.size()))
	check.call("title: entries à venir disabled", disabled == off, "%d of %d" % [disabled, off])
	check.call("title: Mode libre en premier, puis Récit, Curiosités, Options et Quitter", title.menu_buttons.size() == 5 and title.menu_buttons[0].text == "Mode libre" and title.menu_buttons[1].text == "Récit" and title.menu_buttons[2].text == "Curiosités" and title.menu_buttons[3].text == "Options" and title.menu_buttons[4].text == "Quitter" and disabled == 0)
	title.menu_buttons[0].pressed.emit()
	await tree.process_frame
	# Des plantes sauvegardées : « Mes plantes » d'abord ; aucune : directement la galerie.
	var has_plants: bool = not MyPlantsScreen.list_plants().is_empty()
	if has_plants:
		check.call("title: Mode libre ouvre « Mes plantes » (des plantes sont sauvegardées)", title.page == "mes_plantes" and title.my_plants != null and title.my_plants.visible
			and title.my_plants.cards.size() == MyPlantsScreen.list_plants().size(), "%d cartes" % (title.my_plants.cards.size() if title.my_plants != null else -1))
		title.my_plants.new_b.pressed.emit()
		await tree.process_frame
		var fl: AddPlantFlow = title.my_plants.flow
		check.call("title: « Ajouter une plante » ouvre les quatre façons sur la planche", fl.visible and fl.state == "choix" and fl.way_buttons.size() == 4 and not title.my_plants.new_b.visible)
		fl.way_buttons[1].pressed.emit()
		await tree.process_frame
		check.call("title: « Planter un plant » ouvre la galerie, âges 10, 40 ou 100 ans", title.page == "galerie" and title.gallery != null and title.gallery.visible
			and not title.my_plants.visible and title.gallery.purpose == "plant")
	else:
		check.call("title: Mode libre ouvre directement le choix de la plante (aucune plante sauvegardée)", title.page == "galerie" and title.gallery != null and title.gallery.visible)
	check.call("title: le choix de la plante part du limon, à 10 ans",
		title.gallery.start_soil() == 0 and title.gallery.start_years() == 10)
	title.show_menu()
	await tree.process_frame
	title.show_story()
	await tree.process_frame
	check.call("title: le mode Récit propose une nouvelle partie", title.page == "story" and title.find_child("Recit_nouvelle", true, false) != null)
	title.show_curios()
	await tree.process_frame
	var cur: Array = title.menu_buttons.map(func(b: Button) -> String: return b.text)
	check.call("title: le mode Curiosités rassemble les arbres sauvegardés, le concours d'essai, la Mémoire du bois, les planches (le mode libre est au menu)", title.page == "curiosites" and cur.size() == TitleScreen.CURIO_ENTRIES.size() and not ("Arboretum" in cur) and "Charger un arbre" in cur and "La Mémoire du bois" in cur, str(cur))
	title.show_recit()
	await tree.process_frame
	check.call("title: récit page opens", title.page == "recit" and title.menu_buttons.size() >= 1)
	title.show_menu()
	await tree.process_frame
	title.show_gallery()
	await tree.process_frame
	title.gallery.closed.emit()
	await tree.process_frame
	check.call("title: Retour du choix de la plante ramène à « Mes plantes » s'il y en a, sinon au menu",
		title.page == ("mes_plantes" if has_plants else "menu") and not title.gallery.visible, title.page)
	if has_plants:
		title.show_menu()
		await tree.process_frame
		check.call("title: le menu cache « Mes plantes »", title.page == "menu" and not title.my_plants.visible)
	title.show_options()
	await tree.process_frame
	check.call("title: options page opens", title.page == "options" and title.options != null)
	title.show_load()
	await tree.process_frame
	check.call("title: load page opens", title.page == "load" and title.saves != null and title.saves.mode == "load")
	title.show_menu()
	check.call("title: back to menu", title.page == "menu")
	title.queue_free()

	var reg: TreeSim = TreeSim.new()

	# Plates: the two hand-drawn plates build and lay out; other species get a generic card, no plate.
	for p: int in PlateView.PLATE_IDS.size():
		var i: int = reg.find_species(PlateView.PLATE_IDS[p])
		var pv: PlateView = PlateView.new()
		host.add_child(pv)
		pv.size = Vector2(1280, 720)
		pv.set_species(i)
		await tree.process_frame
		await tree.process_frame
		check.call("plate %d builds and is laid out" % p, pv.species == p and pv._s > 0.3 and PlateView.species_data(i)["latin"] != "", "scale %.2f" % pv._s)
		pv.queue_free()
	var spruce_i: int = reg.find_species("picea_abies")
	check.call("plate: a species without plate gets a generic card", spruce_i < 0 or (not PlateView.has_plate(spruce_i)
		and PlateView.species_data(spruce_i)["latin"] == "Picea abies"))
	check.call("plate leaf data: oak lobed, cherry serrate", _leaf_ok())

	# Settings round-trip (temporary file, the real settings are untouched).
	var saved: Dictionary = Game.settings.duplicate()
	var tmp: String = "user://settings_selftest.cfg"
	Game.settings = {"fullscreen": true, "resolution": 2, "msaa": 2, "fxaa": false, "vsync": false, "ui_scale": 1.15}
	var err: int = Game.save_settings(tmp)
	Game.settings = Game.default_settings()
	Game.load_settings(tmp)
	check.call("settings: round-trip", err == OK and Game.settings["fullscreen"] == true and Game.settings["resolution"] == 2 \
		and Game.settings["msaa"] == 2 and Game.settings["fxaa"] == false and Game.settings["vsync"] == false \
		and absf(float(Game.settings["ui_scale"]) - 1.15) < 0.001, str(Game.settings))
	check.call("settings: msaa mode follows setting only without hooks", Game.msaa_mode() == Viewport.MSAA_4X)  # hooks active here
	var op: OptionsPanel = OptionsPanel.new()
	op.apply_live = false
	op.save_path = tmp
	host.add_child(op)
	await tree.process_frame
	op.apply_choice("msaa", 0)
	op.apply_choice("vsync", 1)
	Game.settings = Game.default_settings()
	Game.load_settings(tmp)
	check.call("options panel: change is saved", Game.settings["msaa"] == 0 and Game.settings["vsync"] == true, str(Game.settings))
	op.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	Game.settings = saved
	check.call("art: missing image gives null (procedural fallback)", Game.load_art("no_such_backdrop") == null)

	# Pause overlay (not frozen here: the self-test keeps running).
	host.call("_open_pause_menu", false)
	await tree.process_frame
	var pm: PauseMenu = host.get_node_or_null("PauseMenu") as PauseMenu
	check.call("pause: overlay opens with 8 entries", pm != null and pm.buttons.size() == 8, str(pm.buttons.size() if pm != null else -1))
	if pm != null:
		pm._on_entry("plant_plate")
		await tree.process_frame
		var ppl: PlantPlate = pm.find_child("PlantPlate", true, false) as PlantPlate
		check.call("pause: Planche de mon arbre opens the plate of the 3D plant", ppl != null and ppl.sim == host.get("sim") and not ppl.layout().is_empty())
		pm._show_menu_again()
		await tree.process_frame
		pm._on_entry("save")
		await tree.process_frame
		var psb: SaveBrowser = pm.get_node_or_null("Control/PanelContainer/SaveBrowser") as SaveBrowser
		if psb == null:
			psb = pm.find_child("SaveBrowser", true, false) as SaveBrowser
		check.call("pause: Sauvegarder opens the save page with a default name", psb != null and psb.mode == "save"
			and psb.name_edit.text.contains(" an"), psb.name_edit.text if psb != null else "none")
		pm._show_menu_again()
		await tree.process_frame
	if pm != null:
		pm.close()
		await tree.process_frame
	check.call("pause: Reprendre closes it", host.get_node_or_null("PauseMenu") == null or (host.get_node("PauseMenu") as Node).is_queued_for_deletion())

	await _save_load_checks(tree, check)

	# Pruning tool (« Taille »): hover, cut, undo, control tree, panel.
	var pt: PruneTool = host.get("prune_tool") as PruneTool
	if pt != null:
		await pt.selftest(check)

	# HUD bottom bar still fits at 1280 px.
	var hud_node: Hud = host.get("hud") as Hud
	var need: float = hud_node._bottom_panel.get_combined_minimum_size().x
	var parts: String = ""
	for c: Node in hud_node._bottom_panel.get_child(0).get_children():
		if (c as Control).visible:
			parts += "%s %.0f, " % [String(c.get("text")) if c.get("text") != null else c.get_class(), (c as Control).get_combined_minimum_size().x]
	check.call("hud: bottom bar fits at 1280 px", need <= 1280.0 - 28.0, "needs %.0f px (%s)" % [need, parts])
	# Flux panel: fits beside the ring panel at 1280 x 720, readable number format.
	var fp: FluxPanel = host.get("flux_panel") as FluxPanel
	if fp != null:
		var fsz: Vector2 = fp.get_combined_minimum_size()
		check.call("flux panel: compact (< 400 x 300 px)", fsz.x < 400.0 and fsz.y < 300.0, str(fsz))
	check.call("flux panel: number format", FluxPanel.num(2705.4) == "2705" and FluxPanel.num(3.27) == "3.3"
		and FluxPanel.num(0.042) == "0.04" and FluxPanel.num(31400.0) == "31.4 k")

	# Panneaux latéraux : un seul à la fois dans l'emplacement unique (HudSelftest vérifie tous les chemins). Ici :
	# la Taille ouverte remplace Cernes, le panneau reste dans la vue au-dessus de la barre, la zone 3D s'arrête avant.
	if pt != null and fp != null:
		var view: Vector2 = host.get_viewport().get_visible_rect().size
		hud_node.rings_button.button_pressed = true
		hud_node.flux_button.button_pressed = true
		pt.set_active(true)
		await tree.process_frame
		await tree.process_frame
		var fr: Rect2 = hud_node.free_rect(view)
		var rects: Array[Rect2] = hud_node.side_panel_rects()
		var bar_y: float = hud_node._bottom_panel.global_position.y
		check.call("side panel: Taille replaces Cernes (one rect, rings closed)", rects.size() == 1 and not hud_node.is_rings_visible()
			and hud_node.current_panel() == "taille", str(rects))
		check.call("side panel: inside the view and above the control bar", rects.size() == 1 and rects[0].position.x >= 0.0
			and rects[0].end.x <= view.x and rects[0].end.y <= bar_y + 0.5, "%s bar_y=%.0f" % [str(rects), bar_y])
		check.call("side panel: free area stops before it", rects.size() == 1 and fr.end.x <= rects[0].position.x, "%.0f" % fr.end.x)
		fp.set_user_collapsed(true)
		await tree.process_frame
		check.call("flux panel: click header folds it to a strip", fp.is_collapsed() and not fp._body.visible and fp._strip.visible)
		fp.set_user_collapsed(false)
		var mp: MechPanel = host.get("mech_panel") as MechPanel
		if mp != null:
			mp.set_user_collapsed(true)
			await tree.process_frame
			check.call("mechanics panel: header folds it to slider + summary", mp.is_collapsed() and not mp._body.visible and mp._summary.visible)
			mp.set_user_collapsed(false)

		# Ghost framing: with the control tree shown, both trees are inside the free area; hidden, framing returns.
		var cam_node: OrbitCamera = host.get("cam") as OrbitCamera
		pt.run_op("top", 0.45)
		pt.set_ghost(false)
		for i: int in 3:
			await tree.process_frame  # the topped tree's stats refresh
		host.call("_frame_camera", 0.0)
		var dist_live: float = cam_node.goal_distance
		pt.set_ghost(true)
		await pt.prepare_shot()
		host.call("_frame_camera", 0.0)
		cam_node.snap()
		var gr: Rect2 = hud_node.free_rect(view)
		gr = gr.grow(maxf(4.0, 0.02 * gr.size.x))
		var gcam: Camera3D = cam_node.get_camera()
		var ge: Vector2 = pt.ghost_extent
		var ghost_in: bool = ge.y > 0.0
		var gdetail: String = "extent %s free %s" % [str(ge), str(gr)]
		for p: Vector3 in [Vector3(0.0, ge.y, 0.0), Vector3(ge.x, 0.7 * ge.y, 0.0), Vector3(-ge.x, 0.7 * ge.y, 0.0), Vector3(0.0, 0.7 * ge.y, ge.x), Vector3(0.0, 0.7 * ge.y, -ge.x)]:
			ghost_in = ghost_in and gr.has_point(gcam.unproject_position(p))
		check.call("ghost: control tree measured", ge.y > 0.0, gdetail)
		check.call("ghost: shown -> whole ghost inside the free area", ghost_in, gdetail)
		var dist_ghost: float = cam_node.goal_distance
		pt.set_ghost(false)
		host.call("_frame_camera", 0.0)
		check.call("ghost: hidden -> framing returns to the live tree", cam_node.goal_distance < dist_ghost and absf(cam_node.goal_distance - dist_live) < 0.05 * dist_live + 0.05,
			"live %.1f ghost %.1f now %.1f" % [dist_live, dist_ghost, cam_node.goal_distance])
		pt.undo()
		pt.set_active(false)
		hud_node.rings_button.button_pressed = false
		await tree.process_frame

	await HudSelftest.run(host, check)  # interface refondue : panneaux, Expert, calques, contrastes, polices
	await GallerySelftest.run(host, check)  # galerie des espèces : miniatures, accroches, filtres
	await FloraSelftest.run(host, check)  # arc « fleurs » : FlowerView, catégories, planches illustrées
	await GardenSelftest.run(host, check)  # arc « potager » : planches, fruits, coupe du sol, petits fruits, illustrations
	await ContestSelftest.run(host, check)  # concours : jury, édition, simulateur, écran
	check.call("concours : l'auto-test est allé au bout (pas d'erreur de script)", ContestSelftest.finished)
	await LatinNamesSelftest.run(host, check)  # noms latins des variétés : réserve, accord, tirage
	check.call("noms latins : l'auto-test est allé au bout (pas d'erreur de script)", LatinNamesSelftest.finished)
	await PlantPlateSelftest.run(host, check)  # planche botanique de la plante observée
	await AtelierSelftest.run(host, check)  # atelier : semaine, actions, journal rejoué, labo, simulateur, écran
	check.call("atelier : l'auto-test est allé au bout (pas d'erreur de script)", AtelierSelftest.finished)


static func _leaf_ok() -> bool:
	var ts: TreeSim = TreeSim.new()
	ts.set_species(ts.find_species("quercus_robur"))
	ts.reset(1)
	var oak: bool = ts.get_leaf_lobes() > 0
	ts.set_species(ts.find_species("prunus_avium"))
	ts.reset(1)
	var cherry: bool = ts.get_leaf_lobes() == 0 and ts.get_leaf_serration() > 0.0
	return oak and cherry


## Save -> load by replay -> same state hash; listing, overwrite name, deletion, clean failures. Uses a
## scratch folder (the player's saves are untouched).
static func _save_load_checks(tree: SceneTree, check: Callable) -> void:
	var dir: String = ProjectSettings.globalize_path("user://saves_selftest")
	DirAccess.make_dir_recursive_absolute(dir)
	for f: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	var a: TreeSim = TreeSim.new()
	var cherry_i: int = a.find_species("prunus_avium")
	a.set_species(cherry_i)
	a.set_soil(2)
	a.reset(4321)
	a.advance_days(365.0 * 7.0 + 140.0)
	a.set_drought(true)
	a.advance_days(45.0)
	a.set_drought(false)
	a.advance_days(300.0)
	var cuts: int = a.prune_op("raise", 1.0) + a.prune_op("thin", 0.3) + a.prune_op("top", a.get_height_m() * 0.8)
	a.advance_days(200.0)
	a.set_lineage("croisement", PackedStringArray(["Merisier, 9 ans", "Merisier, 12 ans"]))
	var path: String = SaveFlow.path_for(dir, "Merisier d'essai")
	var err: String = a.save_to(path, "Merisier d'essai", SaveFlow.now_unix())
	check.call("save: written", err == "" and FileAccess.file_exists(path), err)
	var text: String = FileAccess.get_file_as_string(path)
	check.call("save: versioned RON recipe", text.contains("version: 4") and text.contains("Prunus avium") and text.contains("Drought(true)"),
		"%d bytes, %d cuts" % [text.length(), cuts])
	var b: TreeSim = TreeSim.new()
	var t0: int = Time.get_ticks_msec()
	var e2: String = b.begin_load(path)
	var polls: int = 0
	var last: float = 0.0
	var monotonic: bool = true
	while b.is_loading() and polls < 6000:
		var p: float = b.load_poll()
		monotonic = monotonic and p >= last
		last = p
		polls += 1
		await tree.process_frame
	var info: Dictionary = b.get_load_info()
	check.call("load: replay in the background with progress", e2 == "" and not b.is_loading() and monotonic and polls >= 1,
		"%d polls, %d ms" % [polls, Time.get_ticks_msec() - t0])
	check.call("load: same state hash as the saved tree", b.get_state_hash() == a.get_state_hash() and bool(info.get("match", false)),
		"%s vs %s" % [b.get_state_hash(), a.get_state_hash()])
	check.call("load: species, soil, seed, day, drought restored", b.get_species() == cherry_i and b.get_soil() == 2 and b.get_seed() == 4321
		and b.get_days_elapsed() == a.get_days_elapsed() and b.get_drought() == a.get_drought() and b.get_prune_cut_count() == a.get_prune_cut_count())
	check.call("load: the history has cuts, undo works on the loaded tree", cuts > 0 and b.prune_undo(), "%d cuts" % cuts)
	check.call("load: l'origine et les parents reviennent avec la plante", String(b.get_lineage().get("origin", "")) == "croisement"
		and PackedStringArray(b.get_lineage().get("parents", [])).size() == 2, str(b.get_lineage()))
	var list: Array = TreeSim.list_saves(dir)
	check.call("saves: la liste dit l'origine, les parents et l'âge de floraison de l'espèce", not list.is_empty() and String(list[0].get("origin", "")) == "croisement"
		and PackedStringArray(list[0].get("parents", [])).size() == 2 and float(list[0].get("flowering_age", 0.0)) > 0.0
		and MyPlantsScreen.origin_line(list[0]) == "Croisement de Merisier, 9 ans × Merisier, 12 ans", str(list[0].get("origin", "")))
	check.call("saves: listed with metadata", list.size() == 1 and list[0]["name"] == "Merisier d'essai" and list[0]["common"] == "Merisier"
		and float(list[0]["age"]) > 7.0, str(list))
	var sb: SaveBrowser = SaveBrowser.new("save", dir, "Merisier, 8 ans")
	tree.root.add_child(sb)
	await tree.process_frame
	check.call("save page: one row, default name", sb.rows.size() == 1 and sb.name_edit.text == "Merisier, 8 ans")
	sb._select(0)
	check.call("save page: picking a row reuses its name (overwrite target)", sb.target_path() == path, sb.target_path())
	var asked: Array = []
	sb.save_requested.connect(func(n: String, p: String) -> void: asked.append([n, p]))
	sb._on_action()
	check.call("save page: overwrite asks first", asked.is_empty() and sb._confirm.visible)
	sb._on_confirm_yes()
	check.call("save page: confirmed overwrite saves", asked.size() == 1 and asked[0][1] == path)
	sb.queue_free()
	var bad: String = dir.path_join("futur.ron")
	var fw: FileAccess = FileAccess.open(bad, FileAccess.WRITE)
	fw.store_string(text.replace("version: 4", "version: 99"))
	fw.close()
	var c: TreeSim = TreeSim.new()
	var e3: String = c.begin_load(bad)
	check.call("load: unknown version refused cleanly", e3.contains("v99") and not c.is_loading(), e3)
	check.call("load: missing file refused cleanly", c.begin_load(dir.path_join("absent.ron")) != "")
	var lb: SaveBrowser = SaveBrowser.new("load", dir)
	tree.root.add_child(lb)
	await tree.process_frame
	var n_bad: int = 0
	for e: Dictionary in lb.entries:
		n_bad += 0 if bool(e["ok"]) else 1
	check.call("load page: lists both, unreadable one flagged", lb.rows.size() == 2 and n_bad == 1, str(lb.entries.size()))
	for i: int in lb.entries.size():
		if not bool(lb.entries[i]["ok"]):
			lb._select(i)
	check.call("load page: an unreadable save cannot be loaded", lb.action_button.disabled and SaveBrowser.describe(lb.entries[lb.selected]).begins_with("illisible"))
	lb._on_delete()
	lb._on_confirm_yes()
	check.call("load page: delete after confirmation", TreeSim.list_saves(dir).size() == 1 and not FileAccess.file_exists(bad))
	lb.queue_free()
	# « Mes plantes » (mode libre) : une carte par plante sauvegardée, un clic la reprend, « Supprimer » en deux clics.
	var mp: MyPlantsScreen = MyPlantsScreen.new(dir)
	tree.root.add_child(mp)
	await tree.process_frame
	await tree.process_frame
	# Une marge se compare au pixel : les rectangles globaux passent par des transformées en flottants (465,9998 pour 466).
	var px: Callable = func(a: float, b: float) -> bool: return absf(a - b) < 0.5
	# Les marges suivent l'échelle de UiStyle : GUTTER au bord de la colonne, TILE_PAD de tous côtés dans une tuile.
	var col_r: Rect2 = mp.column.get_global_rect()
	var back_r: Rect2 = (mp.find_child("Mes_plantes_Retour", true, false) as Control).get_global_rect()
	var list_r: Rect2 = mp.list_box.get_global_rect()
	check.call("marges : la colonne a la même marge à gauche, en haut et à droite", px.call(back_r.position.x - col_r.position.x, UiStyle.GUTTER)
		and px.call(back_r.position.y - col_r.position.y, UiStyle.GUTTER) and px.call(col_r.end.x - list_r.end.x, UiStyle.GUTTER),
		"%s %s %s" % [back_r, list_r, col_r])
	if not mp.cards.is_empty():
		var card_r: Rect2 = mp.cards[0].get_global_rect()
		var in_r: Rect2 = (mp.cards[0].get_node("Corps") as Control).get_global_rect()
		var x_r: Rect2 = (mp.cards[0].get_node("Supprimer") as Control).get_global_rect()
		var pad: float = MyPlantsScreen.TILE_PAD
		check.call("marges : une tuile a la même marge des quatre côtés, la croix comprise", px.call(in_r.position.x - card_r.position.x, pad)
			and px.call(in_r.position.y - card_r.position.y, pad) and px.call(card_r.end.y - in_r.end.y, pad)
			and px.call(card_r.end.x - x_r.end.x, pad) and px.call(x_r.position.y - card_r.position.y, pad),
			"%s %s %s" % [card_r, in_r, x_r])
	var got: Array = []
	mp.opened.connect(func(p: String) -> void: got.append(p))
	if not mp.cards.is_empty():
		mp.cards[0].pressed.emit()
	check.call("mes plantes : une carte par plante, avec son nom ; un clic la reprend", mp.cards.size() == 1 and got == [path]
		and mp.cards[0].tooltip_text.contains("Merisier d'essai"), str(got))
	var del: Button = mp.cards[0].find_child("Supprimer", true, false) as Button if not mp.cards.is_empty() else null
	if del != null:
		del.pressed.emit()
	check.call("mes plantes : « Supprimer » demande un second clic", FileAccess.file_exists(path) and del != null and del.text.contains("?"))
	if del != null:
		del.pressed.emit()
	await tree.process_frame
	check.call("mes plantes : le second clic efface la plante, la page le dit", not FileAccess.file_exists(path) and mp.cards.is_empty() and mp.empty_label.visible)
	# « Ajouter une plante » (AddPlantFlow) : floraison, paires, tirage de la graine, retour en arrière.
	var young: Dictionary = {"path": "a", "species": "Malus domestica", "common": "Pommier", "age": 3.0, "flowering_age": 5.0}
	var old1: Dictionary = {"path": "b", "species": "Malus domestica", "common": "Pommier", "age": 12.0, "flowering_age": 5.0, "breeding": {"vigueur": 1.0}}
	var old2: Dictionary = {"path": "c", "species": "Malus domestica", "common": "Pommier", "age": 20.0, "flowering_age": 5.0, "breeding": {"vigueur": -0.4}}
	var oak: Dictionary = {"path": "d", "species": "Quercus robur", "common": "Chêne pédonculé", "age": 80.0, "flowering_age": 40.0}
	check.call("ajout : une plante trop jeune ne croise pas, et dit à quel âge elle fleurit", AddPlantFlow.flower_problem(young) == "fleurit vers 5 ans" and AddPlantFlow.flower_problem(old1) == "")
	var fl2: AddPlantFlow = mp.flow
	fl2.plants = [young, old1, old2, oak]
	fl2.cross_pick = [old1, {}]
	check.call("ajout : la sélection 2 refuse une autre espèce, la même plante, une plante trop jeune", fl2.pick_problem(oak, 1) == "autre espèce"
		and fl2.pick_problem(old1, 1) == "déjà choisie" and fl2.pick_problem(young, 1) == "fleurit vers 5 ans" and fl2.pick_problem(old2, 1) == "")
	var lib_apple: Dictionary = fl2.library_plant(TreeSim.new().find_species("malus_domestica"))
	fl2.cross_pick = [lib_apple, {}]
	check.call("ajout : une plante de la bibliothèque fleurit, et peut se croiser avec elle-même", AddPlantFlow.flower_problem(lib_apple) == ""
		and fl2.pick_problem(lib_apple, 1) == "" and AddPlantFlow.plant_label(lib_apple) == "Pommier de la bibliothèque")
	fl2.open_cross()
	check.call("ajout : le croisement s'ouvre sur la sélection 1, dans Mes plantes", fl2.state == "croiser" and fl2._slot == 0 and fl2.cross_tab == "mes"
		and fl2.body.find_child("Choix_parent", true, false) != null)
	fl2.pick(0, old1)
	check.call("ajout : choisir la 1 passe à la 2, la plante choisie porte la pastille 1", fl2._slot == 1
		and (fl2.body.find_child("Choix_parent", true, false) as Node).find_child("Pastille_1", true, false) != null)
	fl2.cross_tab = "biblio"
	fl2.pick(1, lib_apple)
	check.call("ajout : les deux choisies, la graine attendue et « Semer le croisement »", fl2._slot == -1 and fl2.action_b != null
		and fl2.body.find_child("Caracteres", true, false) != null)
	fl2.cancel()
	check.call("ajout : Échap sort du croisement vers les quatre façons", fl2.state == "choix")
	var spread: Dictionary = fl2.cross_spread(old1, old2)
	check.call("ajout : la graine d'un croisement est attendue entre les deux parents", is_equal_approx(float((spread.get("vigueur", [9.0]) as Array)[0]), 0.3), str(spread.get("vigueur")))
	var launched: Array = []
	fl2.launch_requested.connect(func(i: int, y: int, x: Dictionary) -> void: launched.append([i, y, x]))
	var apple: int = TreeSim.new().find_species("malus_domestica")
	fl2.open_seed(apple, [])
	await tree.process_frame
	var first_z: Dictionary = fl2.seed_z.duplicate()
	(fl2.body.find_child("Autre_graine", true, false) as Button).pressed.emit()
	check.call("ajout : la graine est tirée autour de l'espèce, « Autre graine » retire", fl2.state == "graine" and not first_z.is_empty() and fl2.seed_z != first_z)
	fl2.action_b.pressed.emit()
	check.call("ajout : « Semer » plante la graine tirée, au jour 0, origine « graine »", launched.size() == 1 and int(launched[0][0]) == apple and int(launched[0][1]) == 0
		and String((launched[0][2] as Dictionary).get("origin", "")) == "graine" and (launched[0][2] as Dictionary).get("breeding", {}) == fl2.seed_z)
	check.call("ajout : Échap revient du panneau aux quatre façons, puis referme", fl2.cancel() and fl2.state == "choix" and fl2.cancel() and not fl2.visible)
	# Le panneau : GUTTER autour, PaperSheet.INSET des quatre côtés de la feuille, tout aligné sur le bord gauche du contenu ;
	# la pile des façons sur le même bord droit que le panneau.
	fl2.open_seed(apple, [])
	await tree.create_timer(0.4).timeout  # le panneau glisse 0,2 s avant sa place
	var fr: Rect2 = fl2.get_global_rect()
	var pr: Rect2 = fl2.panel.get_global_rect()
	var br: Rect2 = fl2.body.get_global_rect()
	var ins: float = PaperSheet.INSET
	var act_r: Rect2 = (fl2.body.find_child("Cadre_action", true, false) as Control).get_global_rect()
	var lefts: Array = ["Panneau_Retour", "Caracteres", "Autre_graine"].map(func(n: String) -> float: return (fl2.body.find_child(n, true, false) as Control).get_global_rect().position.x)
	check.call("marges : le panneau est à GUTTER des bords, son contenu à INSET des quatre côtés",
		px.call(fr.end.x - pr.end.x, UiStyle.GUTTER) and px.call(pr.position.y - fr.position.y, UiStyle.GUTTER) and px.call(fr.end.y - pr.end.y, UiStyle.GUTTER)
		and px.call(br.position.x - pr.position.x, ins) and px.call(br.position.y - pr.position.y, ins) and px.call(pr.end.x - br.end.x, ins)
		and px.call(pr.end.y - act_r.end.y, ins), "%s %s %s %s" % [fr, pr, br, act_r])
	check.call("marges : le retour, les caractères et « Autre graine » partent du même bord", lefts.all(func(x: float) -> bool: return px.call(x, br.position.x)), str(lefts, " ", br.position.x))
	fl2.cancel()
	await tree.process_frame
	check.call("marges : la pile des façons a le même bord droit que le panneau", px.call(fl2.stack.get_global_rect().end.x, pr.end.x), "%s %s" % [fl2.stack.get_global_rect(), pr])
	# Le kit papier : le mot d'une étiquette tient toujours sur sa partie lisse, même long et petite étiquette.
	var tag: TagButton = TagButton.new("croiser", "Semer le croisement", 22)
	tree.root.add_child(tag)
	tag.set_width(300.0)
	var tl: Label = tag.get_node("Titre")
	var tw_px: float = tl.get_theme_font("font").get_string_size(tl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tl.get_theme_font_size("font_size")).x
	check.call("kit : le mot d'une étiquette tient sur sa partie lisse", tw_px <= tl.size.x and tl.get_theme_font_size("font_size") < 22, "%.0f / %.0f" % [tw_px, tl.size.x])
	tag.queue_free()
	check.call("ajout : un parent se nomme par l'espèce et l'âge", AddPlantFlow.plant_label(old1) == "Pommier, 12 ans" and AddPlantFlow.plant_label({"common": "Pommier", "age": 0.4}) == "Pommier, semis")
	mp.queue_free()
	TreeSim.delete_save(path)
	DirAccess.remove_absolute(dir)
