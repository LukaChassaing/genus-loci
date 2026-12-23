class_name GallerySelftest
extends RefCounted
## Auto-test de la galerie des espèces (appelé par UiSelftest) : chaque plante du registre a sa miniature
## (res://art/galerie/<id>.webp) et son accroche (deux phrases ou plus, chacune avec sa source) ; la galerie montre une
## fiche par plante, ses filtres par catégorie et par famille réduisent la liste, choisir une fiche émet son index ;
## la planche d'une plante sans planche dessinée montre son accroche, plus aucun chemin de fichier.


static func run(host: Node, check: Callable) -> void:
	var tree: SceneTree = host.get_tree()
	var reg: TreeSim = TreeSim.new()
	var ids: PackedStringArray = reg.get_species_ids()

	var no_thumb: Array = []
	var no_text: Array = []
	for id: String in ids:
		if not FileAccess.file_exists(SpeciesGallery.thumb_path(id)):
			no_thumb.append(id)
		var ph: Array = SpeciesGallery.phrases(id)
		var ok: bool = ph.size() >= 2
		for p: Variant in ph:
			ok = ok and p is Dictionary and String((p as Dictionary).get("texte", "")).length() > 20 \
				and String((p as Dictionary).get("source", "")) != ""
		if not ok:
			no_text.append(id)
	check.call("galerie: chaque plante du registre a sa miniature", no_thumb.is_empty(), "%d sans : %s" % [no_thumb.size(), str(no_thumb.slice(0, 6))])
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
	var got: Array = []
	g.picked.connect(func(i: int) -> void: got.append(i))
	var k: int = reg.find_species("salvia_pratensis")
	var ev: InputEventMouseButton = InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	g.cards[k].gui_input.emit(ev)
	check.call("galerie: cliquer une fiche choisit cette plante", got == [k], str(got))
	g.cards[k].mouse_entered.emit()
	check.call("galerie: survoler une fiche montre son accroche au bas de l'écran", g.info_text.text == SpeciesGallery.accroche("salvia_pratensis") and g.info_text.text != "")
	var sb: StyleBoxFlat = g.cards[k].get_theme_stylebox("panel") as StyleBoxFlat
	check.call("galerie: la fiche est un aplat de la couleur de sa famille", sb != null and sb.bg_color.is_equal_approx(g.card_color(k).lightened(0.12)), str(sb.bg_color if sb != null else null))
	var rose_i: int = reg.find_species("rosa_canina")
	var cherry_i: int = reg.find_species("prunus_avium")
	check.call("galerie: deux plantes d'une même famille ont la même couleur", g.card_color(rose_i) == g.card_color(cherry_i))
	var green: Array = []
	for c: Color in SpeciesGallery.PALETTE:
		if c.g > c.r and c.g > c.b:
			green.append(c.to_html(false))
	check.call("galerie: aucun aplat vert (le feuillage y disparaîtrait)", green.is_empty(), str(green))
	g.age_seg.buttons[0].pressed.emit()
	g.soil_option.select(2)
	g.soil_option.item_selected.emit(2)
	check.call("galerie: départ réglable (sol, âge : graine)", g.start_years() == 0 and g.start_soil() == 2)
	g.age_seg.buttons[SpeciesGallery.DEFAULT_AGE].pressed.emit()
	g.soil_option.select(0)
	g.soil_option.item_selected.emit(0)
	g.queue_free()

	var d: Dictionary = PlateView.species_data(reg.find_species("populus_nigra"))
	check.call("galerie: la planche montre l'accroche, pas un chemin de fichier", String(d["blurb"]) == SpeciesGallery.accroche("populus_nigra") and not String(d["blurb"]).contains("docs/"), String(d["blurb"]).left(60))
