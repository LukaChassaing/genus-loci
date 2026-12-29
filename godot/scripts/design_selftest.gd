class_name DesignSelftest
extends RefCounted
## Auto-tests des panneaux du mode libre « Conception », « Comparer » et « Savoir » (main.gd, DENDRO_SELFTEST=1).
## Les conceptions de test vont dans un fichier à part (DesignStore.path), effacé avant et après.


static func run(host: Node, check: Callable) -> void:
	var sim: TreeSim = host.get("sim")
	var hud: Hud = host.get("hud")
	var design: DesignPanel = host.get("design_panel")
	var compare: ComparePanel = host.get("compare_panel")
	var savoir: SavoirPanel = host.get("savoir_panel")
	var keep_path: String = DesignStore.path
	DesignStore.path = "user://selftest_conceptions.json"
	DesignStore.clear()
	var apple: int = sim.find_species("malus_domestica")
	var start_species: int = sim.get_species()
	var start_days: float = sim.get_age_years() * 365.0
	host.call("set_design", apple, {})
	await host.get_tree().process_frame

	# D ouvre l'éditeur de génome (plein écran) ; K et B, leurs panneaux.
	host.call("_press_key", KEY_D)
	await host.get_tree().process_frame
	var ed: GenomeChamber = host.get("design_editor")
	check.call("mode libre : la touche D ouvre l'éditeur de génome sur la plante du jardin", ed != null and is_instance_valid(ed) and ed.design == design
		and ed.loci.size() == sim.get_heredity_axes().size() and hud.current_panel() == "", "%d perles" % (ed.loci.size() if ed != null else -1))
	if ed != null:
		host.call("close_design_editor", false)
	for pair: Array in [[KEY_K, "comparer"], [KEY_B, "savoir"]]:
		host.call("_press_key", pair[0])
		await host.get_tree().process_frame
		check.call("mode libre : la touche ouvre le panneau « %s »" % pair[1], hud.current_panel() == pair[1], hud.current_panel())
	# « Concevoir ▾ » : un seul bouton dans la barre, son menu ouvre les trois panneaux ; le menu ≡ reste à l'écran.
	hud.open_panel("")
	hud.design_button.button_pressed = true
	await host.get_tree().process_frame
	check.call("barre : « Concevoir ▾ » ouvre son menu", hud._design_menu.visible)
	var first: Button = null
	for c: Node in hud._design_menu.find_children("*", "Button", true, false):
		first = c as Button
		break
	if first != null:
		first.pressed.emit()
	await host.get_tree().process_frame
	ed = host.get("design_editor")
	check.call("barre : le menu « Concevoir » ouvre l'éditeur de génome et se ferme", ed != null and is_instance_valid(ed) and not hud._design_menu.visible)

	# L'éditeur de génome : le curseur du trait choisi règle la conception, la fiche chiffre l'écart, « Garder » la
	# range ; fermer sans replanter laisse l'arbre du jardin tel quel, la conception reste dans le panneau.
	if ed != null:
		var ax0: String = ed.axis
		var age0: float = sim.get_age_years()
		ed.trait_slider.value = 1.5
		var plants_ok: bool = ed.sims[0] != null and ed.sims[1] != null
		check.call("éditeur : le curseur règle le trait choisi, la fiche et la perle le montrent", is_equal_approx(float(ed.z.get(ax0, 0.0)), 1.5)
			and ed.trait_word.text != "comme l'espèce" and ed.sheet.get_child_count() >= 4 and plants_ok, ed.trait_word.text)
		ed.regrow()
		check.call("éditeur : à droite la conception, à gauche l'espèce, poussées côte à côte", (ed.sims[1] as TreeSim).get_breeding().get(ax0, 0.0) == 1.5
			and (ed.sims[0] as TreeSim).get_breeding().is_empty(), str((ed.sims[1] as TreeSim).get_breeding()))
		ed.name_edit.text = "Essai éditeur"
		ed.keep_design()
		check.call("éditeur : « Garder » range la conception", DesignStore.count() == 1 and String(DesignStore.all()[0]["nom"]) == "Essai éditeur")
		host.call("close_design_editor", false)
		check.call("éditeur : fermer sans replanter garde l'arbre, la conception reste au panneau", host.get("design_editor") == null
			and is_equal_approx(sim.get_age_years(), age0) and is_equal_approx(float(design.z.get(ax0, 0.0)), 1.5))
		design.z = {}
		design._sync_sliders()
		DesignStore.clear()
	var view_w: float = host.get_viewport().get_visible_rect().size.x
	check.call("barre : le menu ≡ tient dans la fenêtre", hud.menu_button.get_global_rect().end.x <= view_w + 0.5,
		"%.0f / %.0f px" % [hud.menu_button.get_global_rect().end.x, view_w])

	# Conception : un caractère poussé au-delà de la borne de l'espèce = curiosité ; Replanter refait pousser l'arbre.
	var axes: Array = sim.get_heredity_axes()
	check.call("conception : un réglage par caractère héréditaire", axes.size() > 0 and design._sliders.size() == axes.size(), "%d axes" % axes.size())
	var ax: String = ""
	for a: Dictionary in axes:
		if String(a["id"]) == "fruits":
			ax = "fruits"
	if ax == "":
		ax = String(axes[0]["id"])
	var far: float = sim.heredity_max_sigma() + 1.0
	(design._sliders[ax] as HSlider).value = far
	check.call("conception : au-delà de la borne, la plante est une curiosité", design._status.text.begins_with("Curiosité"), design._status.text)
	var vg: String = "vigueur" if design._sliders.has("vigueur") else ax
	var at_bound: Dictionary = sim.heredity_preview({vg: sim.heredity_max_sigma()})
	var past: Dictionary = sim.heredity_preview({vg: sim.heredity_edit_max_sigma()})
	check.call("mode libre : une curiosité pousse telle qu'on la règle (au-delà de la borne, la plante change encore)",
		sim.get_free_curiosities() and str(at_bound) != str(past), "%s / %s" % [str(at_bound.get("shoot_m")), str(past.get("shoot_m"))])
	check.call("conception : la fiche technique montre l'écart", design._sheet.get_child_count() >= 4)
	host.call("_advance_days_direct", 400.0)
	design.replant()
	await host.get_tree().process_frame
	check.call("conception : « Replanter » refait pousser l'arbre de la graine avec la conception", sim.get_age_years() < 0.1
		and is_equal_approx(float(design.applied.get(ax, 0.0)), far) and sim.get_species() == apple, "âge %.2f" % sim.get_age_years())
	design._name_edit.text = "Pommier d'essai"
	design.keep_design()
	check.call("conception : « Garder » range la conception", DesignStore.count() == 1 and String(DesignStore.all()[0]["nom"]) == "Pommier d'essai"
		and bool(DesignStore.all()[0]["curiosite"]))

	# Comparer : la conception et l'espèce telle quelle, 3 ans, une année par image.
	hud.open_panel("comparer")
	await host.get_tree().process_frame
	# La vigueur change la croissance en quelques années : les arbres simulés doivent différer.
	var vig: String = "vigueur" if design._sliders.has("vigueur") else ax
	compare.start([{"nom": "Vigueur +2", "espece": "malus_domestica", "z": {vig: 2.0}}, {"nom": "Pommier (espèce)", "espece": "malus_domestica", "z": {}}], 3)
	var frames: int = 0
	while compare.is_running() and frames < 200:
		await host.get_tree().process_frame
		frames += 1
	var ok: bool = compare.results.size() == 2
	for r: Dictionary in compare.results:
		ok = ok and float((r["valeurs"] as Dictionary).get("height", 0.0)) > 0.1
	check.call("comparer : deux plantes poussent 3 ans et se comparent", ok, str(compare.results))
	var hs: Array = compare.results.map(func(r: Dictionary) -> float: return float((r["valeurs"] as Dictionary).get("height", 0.0)) + float((r["valeurs"] as Dictionary).get("crown", 0.0)))
	check.call("comparer : la conception pousse autrement que l'espèce (les TreeSim de la comparaison reçoivent ses valeurs)",
		hs.size() == 2 and not is_equal_approx(hs[0], hs[1]), str(hs))
	host.call("set_design", apple, {})
	compare.plant(0)
	await host.get_tree().process_frame
	check.call("comparer : « Planter » remplace l'arbre par la conception", is_equal_approx(float(design.applied.get(ax, 0.0)), far))

	# Changer d'espèce efface la conception (elle vaut pour son espèce).
	hud.species_selected.emit(sim.find_species("prunus_avium"))
	await host.get_tree().process_frame
	check.call("conception : changer d'espèce repart de l'espèce telle quelle", design.z.is_empty() and design.applied.is_empty())

	# Savoir : les valeurs publiées de l'espèce, groupées, et tout le savoir-faire.
	host.call("set_design", apple, {})
	hud.open_panel("savoir")
	await host.get_tree().process_frame
	savoir.refresh(true)
	check.call("savoir : les valeurs publiées du pommier, avec leurs sources", savoir.shown_facts >= 5, "%d valeurs" % savoir.shown_facts)
	check.call("savoir : les formes de taille d'un fruitier", savoir._fruit.visible and savoir._fruit.text.contains("Formes de taille"))
	check.call("savoir : toutes les entrées Savoir-faire, sans déblocage", savoir.savoir_count() >= 8, str(savoir.savoir_count()))
	var cls: String = SavoirPanel.size_class([{"quantity": "height_m", "has_value": false, "has_min": true, "has_max": true, "min": 8.0, "max": 12.0}])
	check.call("savoir : classe de taille du Larousse d'après la hauteur publiée", cls.begins_with("taille moyenne")
		and SavoirPanel.size_class([{"quantity": "height_m", "has_value": false, "has_min": true, "has_max": false, "min": 15.0}]).begins_with("taille moyenne")
		and SavoirPanel.size_class([{"quantity": "height_m", "has_value": true, "has_min": false, "has_max": false, "value": 30.0}]).begins_with("grande"), cls)
	var frost: String = SavoirPanel.value_text({"unit": "degC", "value": -20.0, "min": -1.0, "max": -1.0, "has_value": true, "has_min": false, "has_max": false, "spread": "single"})
	check.call("savoir : une température négative s'écrit", frost.contains("20") and frost.contains("°C"), frost)
	var date: String = SavoirPanel.value_text({"unit": "doy", "value": -1.0, "min": 100.0, "max": 120.0, "has_value": false, "has_min": true, "has_max": true, "spread": "range"})
	check.call("savoir : une période de l'année s'écrit en dates", date.begins_with("du "), date)

	var tax: Dictionary = sim.get_taxonomy()
	var no_family: Array = []
	for n: String in sim.get_species_names():
		if SavoirPanel.family_text(tax, n) == "":
			no_family.append(n)
	check.call("savoir : chaque plante du jeu a sa famille et son genre (data/taxonomy.ron)", String(tax.get("erreur", "x")) == "" and no_family.is_empty(), str(no_family))
	check.call("savoir : la famille s'affiche sous le nom", savoir._family.text.begins_with("Famille des Rosacées"), savoir._family.text)

	# Botanique : écran plein, la clé du Larousse et la fiche ; un clic passe d'une plante à l'autre.
	hud.open_panel("")
	host.call("set_design", sim.find_species("quercus_robur"), {})
	host.call("_press_key", KEY_N)
	await host.get_tree().process_frame
	var bot: BotanyScreen = host.get("botany_screen")
	check.call("botanique : la touche N ouvre l'écran plein, sur la clé, centré sur la plante du jardin", bot.visible and bot.view == "cle" and bot.focus == "Quercus robur", bot.focus)
	check.call("botanique : la famille des Fagacées montre ses genres, le genre ses espèces, reliés par des filets",
		bot.nodes.has("famille:Fagaceae") and bot.nodes.has("genre:Castanea") and bot.nodes.has("genre:Fagus") and bot.nodes.has("Quercus petraea")
		and bot.links.has(["famille:Fagaceae", "genre:Fagus"]) and bot.links.has(["genre:Quercus", "Quercus robur"])
		and bot.nodes.has("Quercus robur f. fastigiata") and bot.links.has(["Quercus robur", "Quercus robur f. fastigiata"]), str(bot.nodes.keys()))
	check.call("botanique : un clic sur un genre recentre la clé sur ses espèces et leurs formes",
		bot.click("genre:Fagus") and bot.focus == "Fagus sylvatica" and bot.nodes.has("Fagus sylvatica f. pendula"), str(bot.nodes.keys()))
	# Rosacées : six genres, deux lignes de cases, quatorze rosiers ; aucun filet ne passe sur une case.
	for foc: String in ["Malus domestica", "Rosa canina"]:
		bot.show_plant(foc)
		for _f: int in 3:
			await host.get_tree().process_frame
		var bad: Array = []
		var rts: Array = bot._lines.routes()
		for r: Array in rts:
			if bot._lines.crosses(r[2], r[0], r[1]):
				bad.append("%s→%s" % [(r[0] as Control).get_meta("key", ""), (r[1] as Control).get_meta("key", "")])
		check.call("botanique : clé de %s, aucun filet ne passe sur une case" % foc, rts.size() > 6 and bad.is_empty(), "%d filets, %s" % [rts.size(), str(bad)])
	bot.show_plant("Populus × canescens")
	check.call("botanique : un hybride est relié à ses deux parents ; celui qui manque au jeu est grisé, pas cliquable",
		bot.links.has(["Populus alba", "Populus × canescens"]) and bot.links.has(["Populus tremula", "Populus × canescens"])
		and not bot.click("Populus tremula") and bot.click("Populus alba") and bot.focus == "Populus alba", str(bot.links))
	bot.show_view("fiche")
	var waited: int = 0
	while bot.sheet_plate == null and waited < 600:
		await host.get_tree().process_frame
		waited += 1
	check.call("botanique : la fiche est la planche botanique d'un exemplaire poussé par le moteur",
		bot.view == "fiche" and bot.sheet_plate != null and bot.plates.sample_age("populus_alba") >= float(BotanyPlates.YEARS) - 0.1, "%d images" % waited)
	bot.open_details("Populus alba")
	check.call("botanique : « Tout ce qu'on sait » ouvre les valeurs publiées de la plante", bot._modal != null and bot.fiche_facts >= 5, "%d valeurs" % bot.fiche_facts)
	check.call("botanique : les cases de la clé demandent leur miniature de planche", bot.plates._queue.size() + bot.plates._samples.size() >= 2)
	bot.see_in_3d("Populus alba")
	await host.get_tree().process_frame
	check.call("botanique : « Voir en 3D » met la plante au jardin et ferme l'écran", not bot.visible and sim.get_species() == sim.find_species("populus_alba"))
	hud.open_botany("fiche")
	check.call("botanique : le Savoir ouvre directement la fiche", bot.visible and bot.view == "fiche" and bot.focus == "Populus alba")
	var rose_fam: int = bot._family_keys.find("Rosaceae")
	bot._families.select(rose_fam)
	bot._families.item_selected.emit(rose_fam)
	check.call("botanique : « Famille » passe aux Rosacées", bot._family_of(bot.focus) == "Rosaceae", bot.focus)
	bot.close_screen()

	hud.open_panel("")
	DesignStore.clear()
	DesignStore.path = keep_path
	# La scène retrouve son arbre (les tests suivants lisent son espèce et son âge).
	host.call("set_design", start_species, {})
	host.call("_advance_days_direct", start_days)
