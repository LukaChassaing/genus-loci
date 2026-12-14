class_name FloraSelftest
extends RefCounted
## Auto-test de l'arc « fleurs » (appelé par UiSelftest) : catégories du menu, fleurs placées par l'architecture
## dessinées par FlowerView (rose en juin, sauge en fleur, cynorrhodons en janvier), cartes de fleurs vides pour ces
## espèces, illustration de planche facultative, croissance de chaque espèce de l'arc selon sa forme de vie.


static func _advance(host: Node, days: float) -> void:
	host.call("_advance_days_direct", days)


static func run(host: Node, check: Callable) -> void:
	var tree: SceneTree = host.get_tree()
	var sim: TreeSim = host.get("sim") as TreeSim
	var view: FlowerView = host.get_node_or_null("FlowerView") as FlowerView
	check.call("flora: FlowerView present (main.gd hook)", view != null)
	if view == null:
		return
	var cats: PackedStringArray = sim.get_species_categories()
	check.call("flora: menu categories Arbustes / Herbacées", cats.has("Arbustes et arbrisseaux") and cats.has("Fleurs et herbacées"))

	# Églantier : en juin de sa 7e année, des fleurs une à une (gabarit actinomorphe), pas de cartes.
	var rose: int = sim.find_species("rosa_canina")
	check.call("flora: rosa_canina in the registry", rose >= 0)
	if rose >= 0:
		sim.set_species(rose)
		host.call("_apply_seed", 1)
		# Juin de la 7e année : jusqu'à la pleine floraison (la date varie d'une année à l'autre).
		_advance(host, 6.0 * 365.0 + 140.0)
		var doy0: int = sim.get_day_of_year()
		for d: int in 60:
			if sim.get_bloom_progress() > 0.3:
				break
			_advance(host, 1.0)
		host.call("_rebuild_meshes", true)
		view.refresh(true)
		await tree.process_frame
		var tr: Dictionary = sim.get_floral_traits()
		var fm: ArrayMesh = sim.build_flower_mesh()
		check.call("flora: rose flowers from the architecture, no blossom cards", bool(tr["architectural"])
			and String(tr["symmetry"]) == "actinomorphic" and (fm.get_surface_count() == 0), str(tr["inflorescence"]))
		check.call("flora: rose in June, flowers drawn as instances", view.counts.x > 20, "%d flowers, day %d (from %d)" % [view.counts.x, sim.get_day_of_year(), doy0])
		var mmi: MultiMeshInstance3D = view.get_node("flower") as MultiMeshInstance3D
		check.call("flora: rose template has 5 petals' worth of triangles", mmi.multimesh.mesh != null
			and mmi.multimesh.mesh.get_faces().size() / 3 >= 60 and mmi.multimesh.instance_count == view.counts.x)
		_advance(host, 365.0 - float(sim.get_day_of_year()) + 15.0)  # mi-janvier
		view.refresh()
		check.call("flora: rose hips kept in January", view.counts.y > 3, "%d hips" % view.counts.y)
		check.call("flora: illustration of the plate found", PlateView.illustration_path(rose) != "" and PlateView.has_plate(rose))
		var pv: PlateView = PlateView.new()
		host.add_child(pv)
		pv.set_species(rose)
		await tree.process_frame
		check.call("flora: plate screen shows the illustration", pv.illustration != null and pv.illustration_species == rose)
		pv.queue_free()

	# Sauge des prés : verticillastres de fleurs bilabiées, tige carrée, feuilles opposées.
	var sage: int = sim.find_species("salvia_pratensis")
	if sage >= 0:
		sim.set_species(sage)
		host.call("_apply_seed", 2)
		var open: int = 0
		_advance(host, 2.0 * 365.0 + 120.0)
		for d: int in 90:
			_advance(host, 1.0)
			view.refresh()
			open = maxi(open, view.counts.x)
			if sim.get_bloom_progress() > 0.4:
				break
		var st: Dictionary = sim.get_floral_traits()
		check.call("flora: sage flowers (bilabiate, square stem, opposite leaves)", open > 20 and String(st["symmetry"]) == "zygomorphic"
			and bool(st["square_stem"]) and int(st["leaves_per_node"]) == 2, "%d flowers" % open)

	# Une espèce par catégorie de l'arc (la première du registre) pousse et dessine ses maillages : le chemin du jeu
	# ne dépend pas de l'espèce ; chaque espèce est vérifiée par les tests du moteur (species_registry.rs).
	var ids: PackedStringArray = sim.get_species_ids()
	var bad: Array[String] = []
	var seen_cat: Dictionary = {}
	for i: int in ids.size():
		if cats[i] != "Arbustes et arbrisseaux" and cats[i] != "Fleurs et herbacées":
			continue
		if seen_cat.has(cats[i]):
			continue
		seen_cat[cats[i]] = true
		sim.set_species(i)
		host.call("_apply_seed", 3)
		_advance(host, 3.0 * 365.0 + 170.0)
		host.call("_rebuild_meshes", true)
		view.refresh(true)
		var info: Dictionary = sim.get_life_info()
		var alive: bool = bool(info.get("alive", true))
		var dead_ok: bool = not alive and bool(info.get("monocarpic", false))
		if not dead_ok and (sim.get_height_m() <= 0.05 or (host.get("wood_mi") as MeshInstance3D).mesh == null):
			bad.append("%s (%.2f m)" % [ids[i], sim.get_height_m()])
	check.call("flora: one shrub and one herb grow 3 years (monocarpic ones may be dead)", bad.is_empty() and seen_cat.size() == 2, str(bad))

	var oak: int = sim.find_species("quercus_robur")
	sim.set_species(oak)
	host.call("_apply_seed", 1)
	_advance(host, 30.0)
	view.refresh()
	check.call("flora: oak draws no flower instance", view.counts == Vector2i.ZERO)
