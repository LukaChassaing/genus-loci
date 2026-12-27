class_name GallerySelftest
extends RefCounted
## Auto-test de la galerie des espèces (appelé par UiSelftest) : chaque plante du registre a sa miniature
## (res://art/galerie/<id>.webp), chaque plante qui n'est pas une planche de potager son rameau
## (res://art/galerie/rameaux/<id>.webp, organe noté dans rameaux.json), et son accroche (deux phrases ou plus, chacune avec sa source) ; la galerie montre une
## fiche par plante, ses filtres par catégorie et par famille réduisent la liste, choisir une fiche émet son index ;
## la planche d'une plante sans planche dessinée montre son accroche, plus aucun chemin de fichier.


static func run(host: Node, check: Callable) -> void:
	var tree: SceneTree = host.get_tree()
	var reg: TreeSim = TreeSim.new()
	var ids: PackedStringArray = reg.get_species_ids()

	var no_thumb: Array = []
	var no_text: Array = []
	var no_sprig: Array = []
	for id: String in ids:
		if not FileAccess.file_exists(SpeciesGallery.thumb_path(id)):
			no_thumb.append(id)
		var probe: TreeSim = TreeSim.new()
		probe.set_species(reg.find_species(id))
		# Hors potager : le générateur est passé (l'organe est noté, [] quand aucun rameau ne tenait ses seuils : la
		# fiche garde alors la miniature du port), et chaque organe noté a son image.
		var o: Variant = SpeciesGallery._organs.get(id) if SpeciesGallery.organs(id) != null else null
		var ok_s: bool = o is Array
		if ok_s and not (o as Array).is_empty():
			ok_s = FileAccess.file_exists(SpeciesGallery.sprig_path(id))
		if ok_s and (o as Array).size() > 1:
			ok_s = FileAccess.file_exists(SpeciesGallery.sprig_path(id, true))
		if not probe.is_bed() and not ok_s:
			no_sprig.append(id)
		var ph: Array = SpeciesGallery.phrases(id)
		var ok: bool = ph.size() >= 2
		for p: Variant in ph:
			ok = ok and p is Dictionary and String((p as Dictionary).get("texte", "")).length() > 20 \
				and String((p as Dictionary).get("source", "")) != ""
		if not ok:
			no_text.append(id)
	check.call("galerie: chaque plante du registre a sa miniature", no_thumb.is_empty(), "%d sans : %s" % [no_thumb.size(), str(no_thumb.slice(0, 6))])
	check.call("galerie: chaque plante hors potager passée au générateur de rameaux, ses images présentes", no_sprig.is_empty(), "%d sans : %s" % [no_sprig.size(), str(no_sprig.slice(0, 6))])
	check.call("galerie: chaque plante a son accroche (2 phrases sourcées)", no_text.is_empty(), "%d sans : %s" % [no_text.size(), str(no_text.slice(0, 6))])
	var known: int = 0
	for k: String in SpeciesGallery.data().keys():
		known += 1 if ids.has(k) else 0
	check.call("galerie: aucune accroche d'une plante absente du registre", known == SpeciesGallery.data().size() - 1, "%d / %d" % [known, SpeciesGallery.data().size()])

	var g: SpeciesGallery = SpeciesGallery.new()
	host.add_child(g)
	await tree.process_frame
	check.call("galerie: une fiche par plante", g.cards.size() == ids.size(), "%d / %d" % [g.cards.size(), ids.size()])
	var all: int = g.apply_filters()
	var cats: PackedStringArray = reg.get_species_categories()
	var n_cat: int = g.set_filters(cats[0], "")
	check.call("galerie: le filtre de catégorie garde les plantes de cette catégorie", n_cat == cats.count(cats[0]) and n_cat < all, "%s : %d / %d" % [cats[0], n_cat, all])
	var fam: String = SpeciesGallery.family_of(String(reg.get_species_names()[reg.find_species("rosa_canina")]), reg.get_taxonomy())
	var n_fam: int = g.set_filters("", fam)
	var none_family: int = 0
	for f: String in g._families:
		none_family += 1 if f == "" else 0
	check.call("galerie: famille trouvée pour chaque plante (genre dans data/taxonomy.ron)", none_family == 0 and fam == "Rosacées", "%d sans famille ; églantier : %s" % [none_family, fam])
	check.call("galerie: le filtre de famille réduit la liste", n_fam > 1 and n_fam < all, "%s : %d" % [fam, n_fam])
	g.set_filters("", "")
	var k: int = reg.find_species("salvia_pratensis")
	g.cards[k].mouse_entered.emit()
	check.call("galerie: survoler une fiche n'ouvre pas le volet", not g.sheet.visible)
	var tile: PanelContainer = g.cards[k].get_node("Corps/Carreau")
	var sb: StyleBoxFlat = tile.get_theme_stylebox("panel") as StyleBoxFlat
	check.call("galerie: la fiche survolée se soulève (ombre plus grande)", sb != null and sb.shadow_size > SpeciesGallery._tile_box(false, false).shadow_size)
	for f: int in 20:
		await tree.process_frame
	var body: Control = g.cards[k].get_node("Corps")
	check.call("galerie: la fiche survolée monte au-dessus de sa place", body.position.y < -1.0, str(body.position.y))
	var pic: TextureRect = tile.get_child(0).get_node("Miniature")
	check.call("galerie: le rameau survolé bouge au vent (shader)", pic.material is ShaderMaterial)
	g.cards[k].mouse_exited.emit()
	check.call("galerie: la fiche quittée perd le vent", pic.material == null)
	var rose_i: int = reg.find_species("rosa_canina")
	check.call("galerie: la fiche porte l'étiquette de sa famille", g.tags(rose_i).has("Rosacées"), str(g.tags(rose_i)))
	var bed: int = -1
	for i: int in ids.size():
		var probe: TreeSim = TreeSim.new()
		probe.set_species(i)
		if probe.is_bed():
			bed = i
			break
	check.call("galerie: une planche de potager garde la miniature de son port", bed < 0 or SpeciesGallery.load_picture(ids[bed]) != null)
	var got: Array = []
	g.picked.connect(func(i: int) -> void: got.append(i))
	var ev: InputEventMouseButton = InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	g.cards[k].gui_input.emit(ev)
	check.call("galerie: un clic sélectionne la fiche (le volet monte, avec l'accroche)", g.selected == k and g.sheet.visible
		and g.info_text.text == SpeciesGallery.accroche("salvia_pratensis") and g.info_text.text != "")
	check.call("galerie: le volet ne lance rien", got.is_empty() and g.get_node_or_null("Plantation") == null and not g.depart.visible)
	g.set_filters("", "Rosacées")
	check.call("galerie: une fiche cachée par un filtre perd la sélection", g.selected == -1 and not g.sheet.visible)
	g.set_filters("", "")
	g.cards[k].gui_input.emit(ev)
	(g.sheet.find_child("Galerie_Choisir", true, false) as Button).pressed.emit()
	check.call("galerie: « Choisir » ouvre le départ (sol et âge hors de la grille)", g.depart.visible and g.age_seg.is_visible_in_tree()
		and g.soil_seg.is_visible_in_tree() and got.is_empty())
	g.close_depart()
	check.call("galerie: « Autre plante » revient à la grille, la fiche toujours sélectionnée", not g.depart.visible and g.selected == k)
	g.cards[k].gui_input.emit(ev)
	check.call("galerie: un second clic sur la fiche sélectionnée ouvre le départ", g.depart.visible)
	g.age_seg.buttons[0].pressed.emit()
	g.soil_seg.buttons[2].pressed.emit()
	check.call("galerie: départ réglable (sol, âge : graine)", g.start_years() == 0 and g.start_soil() == 2)
	(g.depart.find_child("Galerie_Planter", true, false) as Button).pressed.emit()
	check.call("galerie: « Planter » couvre l'écran de la carte « la plante pousse »", g.get_node_or_null("Plantation") != null and got.is_empty())
	for f: int in 3:
		await tree.process_frame
	check.call("galerie: puis choisit cette plante", got == [k], str(got))
	g.age_seg.buttons[SpeciesGallery.DEFAULT_AGE].pressed.emit()
	g.soil_seg.buttons[0].pressed.emit()
	g.queue_free()

	var d: Dictionary = PlateView.species_data(reg.find_species("populus_nigra"))
	check.call("galerie: la planche montre l'accroche, pas un chemin de fichier", String(d["blurb"]) == SpeciesGallery.accroche("populus_nigra") and not String(d["blurb"]).contains("docs/"), String(d["blurb"]).left(60))
