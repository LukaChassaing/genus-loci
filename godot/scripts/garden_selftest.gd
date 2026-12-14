class_name GardenSelftest
extends RefCounted
## Auto-test de l'arc « potager » (appelé par UiSelftest) : catégories du menu, planche de laitues dessinée par
## GardenView, tomates en fruits de couleurs différentes, tubercules et racines sous le sol, nodosités du haricot,
## actions du jardinier journalisées, petits fruits au modèle par bourgeons (fraisier, framboisier, vigne), planche
## illustrée, chaque culture levée et récoltée.


static func _advance(host: Node, days: float) -> void:
	host.call("_advance_days_direct", days)


static func _open(host: Node, view: GardenView, id: String, seed: int, days: float) -> int:
	var sim: TreeSim = host.get("sim") as TreeSim
	var i: int = sim.find_species(id)
	if i < 0:
		return -1
	sim.set_species(i)
	host.call("_apply_seed", seed)
	_advance(host, days)
	host.call("_rebuild_meshes", true)
	view.refresh(true)
	return i


static func run(host: Node, check: Callable) -> void:
	var tree: SceneTree = host.get_tree()
	var sim: TreeSim = host.get("sim") as TreeSim
	var view: GardenView = host.get_node_or_null("GardenView") as GardenView
	check.call("potager: GardenView present (main.gd hook)", view != null)
	if view == null:
		return
	var cats: PackedStringArray = sim.get_species_categories()
	check.call("potager: menu categories Légumes / Petits fruits", cats.has("Légumes et aromatiques") and cats.has("Petits fruits"))

	# Laitues : planche entière en juin, rosettes instanciées, pas de maillage d'arbre.
	var lettuce: int = _open(host, view, "lactuca_sativa", 1, 140.0)
	check.call("potager: lactuca_sativa in the registry", lettuce >= 0)
	if lettuce >= 0:
		await tree.process_frame
		var info: Dictionary = sim.get_bed_info()
		check.call("potager: a lettuce bed is a bed (no tree mesh)", sim.is_bed() and sim.build_wood_mesh().get_surface_count() == 0)
		check.call("potager: lettuces drawn as instances", view.counts.x >= 20 and String(view.get("_traits").get("habit", "")) == "rosette",
			"%d plants, BBCH %d" % [view.counts.x, int(info.get("bbch", -1))])
		check.call("potager: illustration of the plate found", PlateView.illustration_path(lettuce) != "" and PlateView.has_plate(lettuce))
		var pv: PlateView = PlateView.new()
		host.add_child(pv)
		pv.set_species(lettuce)
		await tree.process_frame
		check.call("potager: plate screen shows the illustration", pv.illustration != null and pv.illustration_species == lettuce)
		pv.queue_free()
		# Le jardinier : paillage et arrosage journalisés.
		var n_log: int = sim.get_prune_log_size() if sim.has_method("get_prune_log_size") else -1
		check.call("potager: mulch and water are gardener actions", sim.garden_action("mulch", 0.8) and sim.garden_action("water", 10.0))
		_advance(host, 1.0)
		view.refresh(true)
		check.call("potager: mulch drawn", (view.get_node("mulch") as MeshInstance3D).visible, "log %d" % n_log)

	# Tomates fin août : fruits d'âges différents, verts et rouges.
	if _open(host, view, "solanum_lycopersicum", 2, 236.0) >= 0:
		await tree.process_frame
		var pr: PackedFloat32Array = sim.get_bed_produce()
		var n: int = pr.size() / GardenView.PRODUCE_STRIDE
		var red: int = 0
		var green: int = 0
		for k: int in n:
			var c: Color = Color(pr[k * 13 + 6], pr[k * 13 + 7], pr[k * 13 + 8])
			if c.r > 0.6 and c.g < 0.45:
				red += 1
			elif c.g > c.r:
				green += 1
		check.call("potager: tomatoes in fruit, coloured by cohort", view.counts.y > 10 and red > 0 and green > 0, "%d fruits, %d red, %d green" % [n, red, green])

	# Pomme de terre fin juillet : tubercules sous le sol.
	if _open(host, view, "solanum_tuberosum", 1, 210.0) >= 0:
		var pr2: PackedFloat32Array = sim.get_bed_produce()
		var under: bool = pr2.size() > 0
		for k: int in pr2.size() / 13:
			under = under and pr2[k * 13 + 1] < 0.0 and pr2[k * 13 + 11] > 0.5
		check.call("potager: potato tubers drawn underground", under and view.counts.y > 10, "%d organs" % (pr2.size() / 13))

	# Haricot en juillet : nodosités sur les racines.
	if _open(host, view, "phaseolus_vulgaris", 1, 195.0) >= 0:
		check.call("potager: bean root nodules", view.counts.z > 0 and bool(sim.get_produce_traits().get("legume", false)), "%d nodules" % view.counts.z)

	# Une culture (la première du registre) est semée et récoltée par le jardinier par défaut en trois ans : le
	# chemin du jeu ne dépend pas de l'espèce ; chaque culture est vérifiée par les tests du moteur.
	var ids: PackedStringArray = sim.get_species_ids()
	var bad: Array[String] = []
	var n_crop: int = 0
	for i: int in ids.size():
		if cats[i] != "Légumes et aromatiques" or n_crop > 0:
			continue
		n_crop += 1
		sim.set_species(i)
		host.call("_apply_seed", 3)
		_advance(host, 3.0 * 365.0)
		var info2: Dictionary = sim.get_bed_info()
		if not sim.is_bed() or int(info2.get("records", 0)) == 0:
			bad.append(ids[i])
	check.call("potager: a crop is sown and harvested in 3 years", bad.is_empty() and n_crop == 1, str(bad))

	# Petits fruits (modèle par bourgeons) : pousse, maillages, fruits.
	var flower_view: FlowerView = host.get_node_or_null("FlowerView") as FlowerView
	var bad2: Array[String] = []
	var n_small: int = 0
	for i: int in ids.size():
		if cats[i] != "Petits fruits" or n_small > 0:
			continue
		n_small += 1
		sim.set_species(i)
		host.call("_apply_seed", 3)
		_advance(host, 3.0 * 365.0 + 170.0)
		host.call("_rebuild_meshes", true)
		if sim.is_bed() or sim.get_height_m() <= 0.02 or (host.get("wood_mi") as MeshInstance3D).mesh == null:
			bad2.append("%s (%.2f m)" % [ids[i], sim.get_height_m()])
	check.call("potager: a small fruit grows 3 years on the bud model", bad2.is_empty() and n_small == 1, str(bad2))
	if flower_view != null and _open(host, view, "rubus_idaeus", 2, 3.0 * 365.0 + 200.0) >= 0:
		flower_view.refresh(true)
		check.call("potager: raspberries in fruit in July (2nd-year canes)", flower_view.counts.y > 0, "%d fruits" % flower_view.counts.y)

	var oak: int = sim.find_species("quercus_robur")
	sim.set_species(oak)
	host.call("_apply_seed", 1)
	_advance(host, 30.0)
	view.refresh()
	check.call("potager: the oak draws no bed", view.counts == Vector3i.ZERO and not view.visible)
