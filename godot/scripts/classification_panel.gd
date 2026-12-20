class_name ClassificationPanel
extends PanelContainer
## Panneau « Classification » du mode libre (touche N) : la place d'une plante dans la classification, niveau par
## niveau, comme la clé visuelle du Larousse des plantes & fleurs de jardin (p. 13) : famille, genres de la famille,
## espèces du genre, hybrides et leurs parents, sous-espèces, variétés et formes réelles, groupes et cultivars (réels,
## puis les conceptions gardées). Un clic sur une plante recentre la clé sur elle, pour passer d'une plante à
## l'autre ; « Planter » la met dans le jardin. Données : data/taxonomy.ron (TreeSim.get_taxonomy) et le registre
## des espèces ; rien n'est écrit pour une espèce dans ce script.

## Définitions des niveaux (nos mots, d'après la p. 13 du Larousse).
const LEVELS: Dictionary = {
	"famille": ["Famille", "Des genres proches, aux caractères communs. Son nom latin finit par -aceae."],
	"genre": ["Genre", "Des espèces proches. Premier mot du nom latin, avec une majuscule, en italique."],
	"espece": ["Espèce", "Des plantes qui se reproduisent entre elles. Le nom latin a deux mots, en italique."],
	"hybride": ["Hybride", "Le croisement de deux espèces, marqué d'un « × » dans le nom."],
	"sous": ["Sous-espèce, variété, forme", "Des variantes nées dans la nature : « subsp. », « var. », « f. » puis un mot en italique."],
	"groupe": ["Groupe de cultivars", "Des cultivars qui se ressemblent, sous un nom commun."],
	"cultivar": ["Cultivar", "Une plante obtenue en culture, par sélection : son nom, droit, entre apostrophes."],
}
const RAIL: Color = Color(0.55, 0.78, 0.74)    # filet des niveaux, vert d'eau comme les liens de la clé du livre

var sim: TreeSim
var host: Node                 # main.gd : set_design, hud
var tax: Dictionary = {}
var focus: String = ""         # nom latin de la plante au centre de la clé
var chips: Dictionary = {}     # nom latin -> pastille cliquable (lu par les auto-tests)
var plant_button: Button
var _col: VBoxContainer
var _families: OptionButton
var _family_keys: Array = []
var _latin: PackedStringArray
var _common: PackedStringArray
var _ids: PackedStringArray


func _init(s: TreeSim, h: Node) -> void:
	sim = s
	host = h


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	tax = sim.get_taxonomy()
	_latin = sim.get_species_names()
	_common = sim.get_species_common_names()
	_ids = sim.get_species_ids()
	var outer: VBoxContainer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 6)
	add_child(outer)
	var top: HBoxContainer = HBoxContainer.new()
	top.add_child(UiStyle.label("Aller à la famille", "SmallLabel"))
	_families = OptionButton.new()
	_families.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_families.fit_to_longest_item = false
	for f: String in _sorted_families():
		_family_keys.append(f)
		_families.add_item("%s (%d)" % [String(((tax.get("familles", {}) as Dictionary)[f] as Dictionary).get("fr", f)), _species_in_family(f).size()])
	_families.item_selected.connect(func(i: int) -> void:
		var sp: Array = _species_in_family(String(_family_keys[i]))
		if not sp.is_empty():
			show_plant(String(sp[0])))
	top.add_child(_families)
	outer.add_child(top)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 2)
	outer.add_child(_col)
	plant_button = UiStyle.button("Planter", 14)
	plant_button.pressed.connect(plant_focus)
	outer.add_child(plant_button)
	if String(tax.get("erreur", "")) != "":
		outer.add_child(UiStyle.label("Classification illisible : %s" % String(tax["erreur"]), "SmallLabel"))
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			show_plant(_latin[sim.get_species()]))
	show_plant(_latin[sim.get_species()])


# ------------------------------------------------------------------------------------------ données

static func genus_of(latin: String) -> String:
	return latin.get_slice(" ", 0)


func _index_of(latin: String) -> int:
	return _latin.find(latin)


func _family_of(latin: String) -> String:
	return String(((tax.get("genres", {}) as Dictionary).get(genus_of(latin), {}) as Dictionary).get("famille", ""))


## Espèces du jeu d'un genre, puis les parents d'hybrides absents du jeu (grisés).
func _species_in_genus(genus: String) -> Array:
	var out: Array = []
	for l: String in _latin:
		if genus_of(l) == genus:
			out.append(l)
	for h: Dictionary in (tax.get("hybrides", {}) as Dictionary).values():
		for p: String in h["parents"]:
			if genus_of(p) == genus and not out.has(p):
				out.append(p)
	return out


func _genera_in_family(fam: String) -> Array:
	var out: Array = []
	var gens: Dictionary = tax.get("genres", {})
	for g: String in gens:
		if String((gens[g] as Dictionary).get("famille", "")) == fam and _species_in_genus(g).any(func(l: String) -> bool: return _index_of(l) >= 0):
			out.append(g)
	out.sort()
	return out


func _species_in_family(fam: String) -> Array:
	var out: Array = []
	for g: String in _genera_in_family(fam):
		for l: String in _species_in_genus(g):
			if _index_of(l) >= 0:
				out.append(l)
	return out


func _sorted_families() -> Array:
	var out: Array = []
	for f: String in tax.get("familles", {}):
		if not _species_in_family(f).is_empty():
			out.append(f)
	out.sort_custom(func(a: String, b: String) -> bool:
		return String((tax["familles"][a] as Dictionary)["fr"]) < String((tax["familles"][b] as Dictionary)["fr"]))
	return out


func _hybrid_of(latin: String) -> Dictionary:
	return (tax.get("hybrides", {}) as Dictionary).get(latin, {})


## Hybrides du jeu dont `latin` est un parent.
func _children_of(latin: String) -> Array:
	var out: Array = []
	var hs: Dictionary = tax.get("hybrides", {})
	for h: String in hs:
		if (hs[h]["parents"] as PackedStringArray).has(latin):
			out.append(h)
	return out


func _ranks(latin: String, kinds: Array) -> Array:
	return (tax.get("rangs", []) as Array).filter(func(r: Dictionary) -> bool: return String(r["espece"]) == latin and String(r["rang"]) in kinds)


# ------------------------------------------------------------------------------------------ affichage

## Recentre la clé sur `latin` (une espèce du jeu, ou un parent d'hybride absent du jeu).
func show_plant(latin: String) -> void:
	if _col == null:
		return
	focus = latin
	chips.clear()
	for c: Node in _col.get_children():
		c.queue_free()
	var genus: String = genus_of(latin)
	var gen: Dictionary = (tax.get("genres", {}) as Dictionary).get(genus, {})
	var fam_key: String = _family_of(latin)
	var fam: Dictionary = (tax.get("familles", {}) as Dictionary).get(fam_key, {})
	var fi: int = _family_keys.find(fam_key)
	if fi >= 0 and _families.selected != fi:
		_families.select(fi)

	# Famille.
	var fbox: VBoxContainer = _level("famille")
	var fl: RichTextLabel = UiStyle.latin_label("", 16, UiStyle.ACCENT, 700)
	fl.text = "%s — %s" % [String(fam.get("fr", "?")), fam_key]  # un nom de famille s'écrit droit
	fbox.add_child(fl)
	var notes: Array = []
	if not (fam.get("autres_noms", PackedStringArray()) as PackedStringArray).is_empty():
		notes.append("aussi appelée %s" % ", ".join(fam["autres_noms"]))
	if String(gen.get("ancienne_famille", "")) != "":
		notes.append("le genre %s était rangé autrefois dans les %s" % [genus, String(gen["ancienne_famille"])])
	if not notes.is_empty():
		fbox.add_child(_dim("; ".join(notes).left(1).to_upper() + "; ".join(notes).substr(1) + "."))

	# Genres de la famille.
	var gbox: VBoxContainer = _level("genre")
	var gflow: HFlowContainer = _flow(gbox)
	for g: String in _genera_in_family(fam_key):
		var gd: Dictionary = tax["genres"][g]
		var n: int = _species_in_genus(g).filter(func(l: String) -> bool: return _index_of(l) >= 0).size()
		gflow.add_child(_chip(g, "%s · %d" % [String(gd.get("fr", "")), n], g == genus, true, func() -> void:
			var first: Array = _species_in_genus(g).filter(func(l: String) -> bool: return _index_of(l) >= 0 and not l.contains("×"))
			if first.is_empty():
				first = _species_in_genus(g).filter(func(l: String) -> bool: return _index_of(l) >= 0)
			show_plant(String(first[0]))))

	# Espèces du genre.
	var sbox: VBoxContainer = _level("espece")
	var sflow: HFlowContainer = _flow(sbox)
	for l: String in _species_in_genus(genus):
		var i: int = _index_of(l)
		var sub: String = String(_common[i]) if i >= 0 else "pas dans le jeu"
		sflow.add_child(_chip(l, sub, l == latin, i >= 0, func() -> void: show_plant(l)))

	# Hybrides : ses parents, ou les hybrides dont il est parent.
	var hyb: Dictionary = _hybrid_of(latin)
	var kids: Array = _children_of(latin)
	if not hyb.is_empty() or not kids.is_empty():
		var hbox: VBoxContainer = _level("hybride")
		if not hyb.is_empty():
			var ps: PackedStringArray = hyb["parents"]
			hbox.add_child(UiStyle.latin_label("%s = %s × %s" % [latin, ps[0], ps[1]], 13, UiStyle.TEXT))
			var hflow: HFlowContainer = _flow(hbox)
			for p: String in ps:
				hflow.add_child(_chip(p, String(_common[_index_of(p)]) if _index_of(p) >= 0 else "pas dans le jeu", false, _index_of(p) >= 0, func() -> void: show_plant(p)))
			if not String(hyb.get("source", "")).begins_with("["):  # « [à sourcer] » reste dans les données
				hbox.add_child(_dim("Source : %s" % String(hyb["source"])))
		else:
			hbox.add_child(_dim("Parent de :"))
			var kflow: HFlowContainer = _flow(hbox)
			for h: String in kids:
				kflow.add_child(_chip(h, String(_common[_index_of(h)]) if _index_of(h) >= 0 else "", false, _index_of(h) >= 0, func() -> void: show_plant(h)))

	# Sous l'espèce : variantes naturelles, groupes, cultivars réels puis conceptions gardées.
	var natural: Array = _ranks(latin, ["sous_espece", "variete", "forme"])
	if not natural.is_empty():
		var nbox: VBoxContainer = _level("sous")
		for r: Dictionary in natural:
			nbox.add_child(_rank_card(r))
	var groups: Array = _ranks(latin, ["groupe"])
	if not groups.is_empty():
		var gpbox: VBoxContainer = _level("groupe")
		for r: Dictionary in groups:
			gpbox.add_child(_rank_card(r))
	var cults: Array = _ranks(latin, ["cultivar"])
	var designs: Array = []
	var idx: int = _index_of(latin)
	if idx >= 0:
		for k: int in DesignStore.count():
			if String(DesignStore.all()[k].get("espece", "")) == String(_ids[idx]):
				designs.append(k)
	if not cults.is_empty() or not designs.is_empty():
		var cbox: VBoxContainer = _level("cultivar")
		for r: Dictionary in cults:
			cbox.add_child(_rank_card(r))
		if not designs.is_empty():
			cbox.add_child(_dim("Vos conceptions gardées (panneau Conception) :"))
			var dflow: HFlowContainer = _flow(cbox)
			for k: int in designs:
				var d: Dictionary = DesignStore.all()[k]
				var nm: String = LatinNames.cultivar_name(latin, String(d.get("nom", "Sans nom")))
				dflow.add_child(_chip(nm, "curiosité" if bool(d.get("curiosite", false)) else "conception", false, true, func() -> void:
					host.call("set_design", idx, (d.get("z", {}) as Dictionary).duplicate())))
	if natural.is_empty() and cults.is_empty() and designs.is_empty():
		_col.add_child(_dim("Aucune variante réelle relevée pour cette plante, et aucune conception gardée."))

	var here: bool = idx >= 0 and idx == sim.get_species()
	plant_button.disabled = idx < 0 or here
	plant_button.text = "Déjà au jardin" if here else ("Planter : %s" % String(_common[idx]) if idx >= 0 else "Pas dans le jeu")


## Un niveau de la clé : filet à gauche, titre et définition, contenu.
func _level(key: String) -> VBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var rail: ColorRect = ColorRect.new()
	rail.color = RAIL
	rail.custom_minimum_size = Vector2(3, 0)
	row.add_child(rail)
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 3)
	var t: Label = UiStyle.caps_label(String(LEVELS[key][0]))
	t.tooltip_text = String(LEVELS[key][1])
	t.mouse_filter = Control.MOUSE_FILTER_PASS
	v.add_child(t)
	v.add_child(_dim(String(LEVELS[key][1])))
	row.add_child(v)
	_col.add_child(row)
	return v


func _flow(parent: Control) -> HFlowContainer:
	var f: HFlowContainer = HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 4)
	f.add_theme_constant_override("v_separation", 4)
	parent.add_child(f)
	return f


func _dim(text: String) -> Label:
	var l: Label = UiStyle.label(text, "DimLabel")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 12)
	return l


## Pastille d'une plante : nom latin mis en forme et une ligne dessous ; cliquable si `enabled`.
func _chip(latin: String, sub: String, selected: bool, enabled: bool, on_click: Callable) -> Control:
	var p: PanelContainer = PanelContainer.new()
	var border: Color = UiStyle.ACCENT if selected else (UiStyle.LINE_DIM if enabled else UiStyle.BTN_OFF)
	p.add_theme_stylebox_override("panel", UiStyle.box(UiStyle.ACCENT_BG if selected else UiStyle.CARD, border, 2 if selected else 1, 8.0, 4.0))
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col: Color = UiStyle.INK if selected else (UiStyle.TEXT if enabled else UiStyle.TEXT_OFF)
	var l: RichTextLabel = UiStyle.latin_label(latin, 14, col)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	if sub != "":
		var s: Label = UiStyle.label(sub, "DimLabel")
		s.add_theme_font_size_override("font_size", 11)
		s.add_theme_color_override("font_color", col if selected else (UiStyle.TEXT_DIM if enabled else UiStyle.TEXT_OFF))
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(s)
	p.add_child(v)
	if enabled:
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		p.tooltip_text = "Voir %s dans la classification" % latin
		p.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				on_click.call())
	p.set_meta("on_click", on_click if enabled else Callable())
	chips[latin] = p
	return p


## Fiche d'un rang réel : nom complet, nom français, ce qui change, source ; « Essayer » pousse le caractère du jeu
## qui s'en approche dans le panneau Conception.
func _rank_card(r: Dictionary) -> Control:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.box(UiStyle.CARD, UiStyle.LINE_DIM, 1, 8.0, 4.0))
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	v.add_child(UiStyle.latin_label(String(r["nom_complet"]), 14, UiStyle.TEXT))
	var line: String = String(r["note"])
	if String(r["fr"]) != "":
		line = "%s : %s" % [String(r["fr"]), line]
	var nl: Label = UiStyle.label(line, "SmallLabel")
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(nl)
	v.add_child(_dim("Source : %s" % String(r["source"])))
	var idx: int = _index_of(String(r["espece"]))
	if String(r["trait"]) != "" and idx >= 0:
		var b: Button = UiStyle.button("Essayer en conception", 13)
		b.tooltip_text = "Planter l'espèce avec ce caractère poussé, puis l'ajuster dans le panneau Conception"
		var tr: String = String(r["trait"])
		b.pressed.connect(func() -> void: try_rank(idx, tr))
		v.add_child(b)
	p.add_child(v)
	chips[String(r["nom_complet"])] = p
	return p


# ------------------------------------------------------------------------------------------ actions

## Met la plante au centre de la clé dans le jardin (une espèce du jeu).
func plant_focus() -> void:
	var i: int = _index_of(focus)
	if i >= 0:
		host.call("set_design", i, {})
		show_plant(focus)


## Plante l'espèce avec le caractère `trait` poussé de deux écarts, et ouvre la Conception pour l'ajuster.
func try_rank(idx: int, trait_id: String) -> void:
	host.call("set_design", idx, {trait_id: 2.0})
	var hud: Hud = host.get("hud")
	if hud != null:
		hud.open_panel("conception")


## Clic sur la pastille d'une plante (auto-tests) ; false si elle n'est pas affichée ou pas cliquable.
func click(latin: String) -> bool:
	if not chips.has(latin):
		return false
	var cb: Callable = (chips[latin] as Control).get_meta("on_click", Callable())
	if not cb.is_valid():
		return false
	cb.call()
	return true
