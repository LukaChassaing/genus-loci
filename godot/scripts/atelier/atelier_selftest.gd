class_name AtelierSelftest
extends RefCounted
## Auto-test de l'atelier (appelé par UiSelftest) : une partie neuve, des actions qui coûtent du temps, des
## semaines qui avancent, une partie relue depuis son journal identique à la partie vivante, une météo commune
## aux plantes d'âges différents, le simulateur, la copie pour la vue 3D, et l'écran.

const SAVE: String = "user://atelier_selftest.json"


static func run(host: Node, check: Callable) -> void:
	var s: AtelierState = AtelierState.new_game(4242)
	s.save_path = SAVE
	check.call("atelier: partie neuve, verger de départ", s.live_plants("verger").size() == 2 and s.live_plants("serres").is_empty())
	check.call("atelier: temps plein en début de semaine", s.time_left("Line") == s.budget("Line") and s.budget("Line") > 0)
	var stock0: int = int(s.stock.get("solanum_lycopersicum", 0))
	var err: String = s.sow("serres", "solanum_lycopersicum")
	var err2: String = s.sow("serres", "salvia_officinalis")
	check.call("atelier: semer et planter dans les serres", err == "" and err2 == "" and s.live_plants("serres").size() == 2, err + err2)
	check.call("atelier: chaque plante a son emplacement", int(s.live_plants("serres")[0]["slot"]) != int(s.live_plants("serres")[1]["slot"]) and s.sow("serres", "phaseolus_vulgaris", int(s.live_plants("serres")[0]["slot"])) != "")
	check.call("atelier: la grainothèque et le temps diminuent", int(s.stock["solanum_lycopersicum"]) == stock0 - 1 and s.time_left("Line") == s.budget("Line") - s.cost("semer") - s.cost("planter"))
	var tom: int = int(s.live_plants("serres")[0]["id"])
	check.call("atelier: une planche de potager est un lit, une sauge non", bool(s.plant(tom)["lit"]) and not bool(s.live_plants("serres")[1]["lit"]))
	var drained: int = 0
	while s.time_left("Line") >= s.cost("arroser"):
		s.act(tom, "arroser")
		drained += 1
	check.call("atelier: plus de temps, action refusée", s.act(tom, "arroser") != "" and drained > 0)
	var tree: int = int(s.live_plants("verger")[0]["id"])
	check.call("atelier: Carl taille un arbre du verger", s.act(tree, "tailler") == "")

	var weeks: int = 0
	var any_line: bool = false
	while weeks < 12:
		var b: Dictionary = s.end_week()
		any_line = any_line or not (b["lignes"] as Array).is_empty()
		if weeks % 3 == 0:
			s.act(tom, "arroser")
		weeks += 1
	check.call("atelier: 12 semaines, le calendrier et le temps avancent", s.day == 12 * 7 and s.time_left("Line") <= s.budget("Line"), s.date_text())
	check.call("atelier: le bilan rapporte ce que le moteur montre", any_line, "; ".join(s.journal.slice(-3)))

	# La partie relue depuis son journal est la même que la partie vivante.
	var copy: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	var same: bool = copy.sims.size() == s.sims.size()
	for id: int in s.sims.keys():
		var a: TreeSim = s.sims[id]
		var c: TreeSim = copy.sims.get(id)
		same = same and c != null and a.get_height_m() == c.get_height_m() and a.get_flower_density() == c.get_flower_density() and a.get_days_elapsed() == c.get_days_elapsed()
		same = same and String(s.status(id)["texte"]) == String(copy.status(id)["texte"])
	check.call("atelier: une partie relue depuis le journal est identique", same)

	# Une seule météo : la planche de tomates (née cette année) et le vieux poirier (12 ans) vivent le même jour.
	var ta: float = (s.sims[tom] as TreeSim).get_temperature_c()
	var tb: float = (s.sims[tree] as TreeSim).get_temperature_c()
	check.call("atelier: plantes d'âges différents, même météo", absf(ta - tb) < 0.05, "%.3f / %.3f" % [ta, tb])

	var f: Dictionary = s.forecast(tree, s.day + 28)
	check.call("atelier: le simulateur projette sous 8 météos", (f["mesures"] as Array).size() == 8 and String(f["texte"]).begins_with("Sur 8 années simulées"), String(f["texte"]))
	var view: TreeSim = s.copy_for_view(tree)
	var live_h: float = (s.sims[tree] as TreeSim).get_height_m()
	view.advance_days(200.0)
	check.call("atelier: la copie 3D part de la plante et ne la change pas", view.get_seed() == (s.sims[tree] as TreeSim).get_seed() and (s.sims[tree] as TreeSim).get_height_m() == live_h)

	# L'écran.
	var tree_ref: SceneTree = host.get_tree()
	var prev: AtelierState = Game.atelier
	Game.atelier = s
	var scr: AtelierScreen = (load("res://scripts/atelier/atelier_screen.gd") as GDScript).new() as AtelierScreen
	host.add_child(scr)
	await tree_ref.process_frame
	check.call("atelier: écran, barre du haut", scr.top_label.text.begins_with("Semaine 13"), scr.top_label.text)
	scr._on_poi("serres")
	await tree_ref.process_frame
	check.call("atelier: on va sur la planche des serres", scr.place == "serres" and scr.side.visible and scr.pois.pois.size() == s.slots("serres"))
	var slot: int = int(s.plant(tom)["slot"])
	scr._on_poi("slot_%d" % slot)
	await tree_ref.process_frame
	check.call("atelier: un emplacement montre sa plante, avec Line", scr.find_child("Plante_%d" % tom, true, false) != null)
	check.call("atelier: un repère par emplacement", scr.markers.get_child_count() == s.slots("serres"))
	var free: int = s.free_slot("serres")
	scr._on_poi("slot_%d" % free)
	await tree_ref.process_frame
	check.call("atelier: un emplacement libre propose de semer", scr.find_child("Semer_serres", true, false) != null)
	scr._on_poi("grainotheque")
	await tree_ref.process_frame
	check.call("atelier: la planche de la grainothèque", scr.place == "grainotheque" and scr.side.visible)
	scr._on_poi("stock_plants")
	await tree_ref.process_frame
	var any_plant: String = ""
	for sp: String in s.stock.keys():
		if not s.is_bed_species(sp) and int(s.stock[sp]) > 0:
			any_plant = sp
	if any_plant != "":
		(scr.find_child("Graine_" + any_plant, true, false) as Button).pressed.emit()
		await tree_ref.process_frame
	check.call("atelier: la grainothèque, cliquer les pots montre un plant", any_plant == "" or scr.find_child("Graine_Carte", true, false) != null, any_plant)
	scr._on_poi("simulateur")
	await tree_ref.process_frame
	check.call("atelier: la planche du simulateur", scr.place == "simulateur" and scr.find_child("Sim_Ecran", true, false) != null)
	(scr.find_child("Sim_Projeter", true, false) as Button).pressed.emit()
	await tree_ref.process_frame
	check.call("atelier: projeter donne une prévision et un avenir médian", scr.sim_result.has("median") and scr.find_child("Sim_Resultat", true, false) != null)
	scr._on_poi("demandes")
	await tree_ref.process_frame
	check.call("atelier: le tableau des demandes", scr.place == "demandes" and (scr.find_child("Demandes_Tableau", true, false) as Node).get_child_count() == s.requests().size())
	scr._on_poi("journal")
	await tree_ref.process_frame
	check.call("atelier: les pages du journal", scr.place == "journal" and scr.find_child("Journal_Pages", true, false) != null)
	scr.go("atelier")
	await tree_ref.process_frame
	check.call("atelier: retour à l'atelier", scr.place == "atelier" and not scr.side.visible and not scr.back_button.visible)
	scr._on_end_week()
	await tree_ref.process_frame
	var confirm: Button = scr.find_child("Confirmer_FinSemaine", true, false) as Button
	if confirm != null:
		confirm.pressed.emit()
		await tree_ref.process_frame
	check.call("atelier: Finir la semaine ouvre la planche du bilan", scr.place == "bilan" and scr.find_child("Bilan_Continuer", true, false) != null and s.week() == 14)
	scr.queue_free()
	Game.atelier = prev
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	await tree_ref.process_frame
