class_name PlantPlateSelftest
extends RefCounted
## Auto-test de la planche d'une plante (PlantPlate) : elle se construit pour un chêne et pour une espèce sans
## planche dessinée, la feuille suit les getters du moteur (deux espèces aux lobes différents, et les mêmes réglages
## avec d'autres lobes), les axes marqués s'affichent avec leurs noms, aucun texte ne sort du cadre ni ne couvre
## les coins ornés, même avec un nom très long et beaucoup d'axes marqués.


static func _grow(id: String, years: float, z: Dictionary = {}) -> TreeSim:
	var s: TreeSim = TreeSim.new()
	var i: int = s.find_species(id)
	if i < 0:
		return null
	s.set_species(i)
	s.set_breeding(z)
	s.reset(3)
	s.advance_days(365.0 * years)
	return s


## Textes hors du cadre intérieur ou sur un coin orné : leur liste (vide = tout tient).
static func overflow(pp: PlantPlate) -> Array:
	var bad: Array = []
	for t: Dictionary in pp.layout():
		var r: Rect2 = t["rect"]
		if not PlantPlate.INNER.encloses(r):
			bad.append("hors cadre : " + String(t["s"]))
			continue
		for c: Rect2 in PlantPlate.CORNERS:
			if c.intersects(r):
				bad.append("sur un coin : " + String(t["s"]))
	return bad


static func _outline_differs(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	if a.size() != b.size():
		return true
	for i: int in a.size():
		if a[i].distance_to(b[i]) > 0.5:
			return true
	return false


static func run(host: Node, check: Callable) -> void:
	var tree: SceneTree = host.get_tree()
	var oak: TreeSim = _grow("quercus_robur", 3.0)
	check.call("planche plante : un chêne pousse", oak != null)
	if oak == null:
		return
	var axes: Array = oak.get_heredity_axes()
	var labels: Dictionary = {}
	var ecarts: Dictionary = {}
	for a: Dictionary in axes:
		labels[String(a["id"])] = String(a["label"])
	if not axes.is_empty():
		ecarts[String(axes[0]["id"])] = 1.8
	if axes.size() > 1:
		ecarts[String(axes[1]["id"])] = 0.2
	var pp: PlantPlate = PlantPlate.new().setup(oak, {"nom": "Chêne pédonculé n°3", "latin": "Quercus robur", "age": 3,
		"parents": "n°1 × n°2", "ecarts": ecarts, "labels": labels})
	host.add_child(pp)
	await tree.process_frame
	var items: Array = pp.layout()
	var texts: String = "\n".join(items.map(func(t: Dictionary) -> String: return String(t["s"])))
	check.call("planche plante : construite pour un chêne (titre, nom, mesures)", texts.contains("Quercus robur") and texts.contains("Chêne pédonculé n°3") and texts.contains("En bref"), "%d textes" % items.size())
	check.call("planche plante : chêne, aucun texte hors du cadre", overflow(pp).is_empty(), ", ".join(overflow(pp)))
	var tiny: Array = pp.layout().filter(func(t: Dictionary) -> bool: return int(t["size"]) < 17).map(func(t: Dictionary) -> String: return String(t["s"]))
	check.call("planche plante : aucune légende sous la taille 17 (lisible à l'écran)", tiny.is_empty(), ", ".join(tiny))
	var ref: PlantPlate = PlantPlate.new()
	ref.thumb = true
	ref.setup(oak, {})
	check.call("planche plante : la miniature n'a pas de texte", ref.layout().is_empty())
	check.call("planche plante : fleur et fruit décrits d'après le moteur", pp.flower_words() != "" and pp.fruit_words().contains("cm"), pp.flower_words() + " / " + pp.fruit_words())
	if not axes.is_empty():
		var first: String = String(axes[0]["label"])
		var second: String = String(axes[1]["label"]) if axes.size() > 1 else "§"
		check.call("planche plante : l'axe marqué est nommé, l'axe dans la moyenne non", pp.distinct_text().contains(first) and not pp.distinct_text().contains(second + " ("), pp.distinct_text())
	pp.info = {"nom": "Chêne n°4"}
	check.call("planche plante : non étudiée, la ligne le dit", pp.distinct_text().contains("pas été étudiée"), pp.distinct_text())
	pp.queue_free()

	# Une espèce sans planche dessinée : la planche se construit pareil.
	var other_id: String = ""
	for id: String in ["vitis_vinifera", "acer_pseudoplatanus", "ribes_nigrum", "betula_pendula"]:
		var k: int = oak.find_species(id)
		if k >= 0 and PlateView.plate_of(k) < 0:
			other_id = id
			break
	var other: TreeSim = _grow(other_id, 2.0) if other_id != "" else null
	check.call("planche plante : une espèce sans planche dessinée pousse", other != null, other_id)
	if other != null:
		var po: PlantPlate = PlantPlate.new().setup(other)
		host.add_child(po)
		await tree.process_frame
		var lat: String = String(other.get_species_names()[other.get_species()])
		check.call("planche plante : construite sans planche dessinée (nom latin du moteur)", po.layout().any(func(t: Dictionary) -> bool: return String(t["s"]) == lat), lat)
		check.call("planche plante : %s, aucun texte hors du cadre" % other_id, overflow(po).is_empty(), ", ".join(overflow(po)))
		# La feuille vient des getters : deux espèces aux lobes différents donnent deux contours différents.
		var lo: Dictionary = PlantPlate.leaf_params(oak)
		var lv: Dictionary = PlantPlate.leaf_params(other)
		check.call("planche plante : feuille du chêne et de %s différentes" % other_id, _outline_differs(PlantPlate.leaf_outline(lo, 300.0), PlantPlate.leaf_outline(lv, 300.0)),
			"lobes %d / %d, palmé %s / %s" % [lo["lobes"], lv["lobes"], lo["palmate"], lv["palmate"]])
		check.call("planche plante : les mots de la feuille suivent les lobes", PlantPlate.leaf_words(lo) != PlantPlate.leaf_words(lv), PlantPlate.leaf_words(lo) + " / " + PlantPlate.leaf_words(lv))
		po.queue_free()
	# Mêmes réglages, autres lobes : le contour change (un chêne aux lobes modifiés aurait une autre feuille).
	var lo2: Dictionary = PlantPlate.leaf_params(oak)
	var lo3: Dictionary = lo2.duplicate()
	lo3["lobes"] = int(lo2["lobes"]) + 4
	var lo0: Dictionary = lo2.duplicate()
	lo0["lobes"] = 0
	check.call("planche plante : plus de lobes, autre feuille", _outline_differs(PlantPlate.leaf_outline(lo2, 300.0), PlantPlate.leaf_outline(lo3, 300.0))
		and _outline_differs(PlantPlate.leaf_outline(lo2, 300.0), PlantPlate.leaf_outline(lo0, 300.0)))
	var needle: TreeSim = _grow("picea_abies", 1.0)
	if needle != null:
		var ln: Dictionary = PlantPlate.leaf_params(needle)
		check.call("planche plante : un résineux a une aiguille", int(ln["type"]) == 1 and PlantPlate.leaf_words(ln).begins_with("aiguille"), PlantPlate.leaf_words(ln))

	# Cas extrême : nom et parents très longs, tous les axes marqués.
	var many: Dictionary = {}
	for a: Dictionary in axes:
		many[String(a["id"])] = -2.4
	var px: PlantPlate = PlantPlate.new().setup(oak, {"nom": "Chêne pédonculé « Grand pleureur du bas du verger de Line » n°1234",
		"latin": "Quercus robur var. pendula subvar. tortuosa-longissima", "age": 147,
		"parents": "Chêne pédonculé n°12 du Parc de Clairsève × Chêne pédonculé n°47 de la Coopérative des Hespérides", "ecarts": many, "labels": labels})
	host.add_child(px)
	await tree.process_frame
	check.call("planche plante : long nom et tous les axes marqués, rien ne déborde", overflow(px).is_empty(), ", ".join(overflow(px)))
	px.queue_free()
	await tree.process_frame
