class_name BotanyScreen
extends PanelContainer
## Écran « Botanique » du mode libre (touche N), plein écran, sur papier comme une page de livre.
## - La clé : la classification dessinée niveau par niveau, comme la clé visuelle du Larousse des plantes & fleurs
##   de jardin (p. 13) : famille, genres de la famille, espèces du genre, hybrides reliés à leurs deux parents,
##   sous-espèces, variétés et formes réelles, groupes, cultivars réels et conceptions gardées. Un clic sur une plante
##   la choisit (le reste de la clé se recentre sur son genre) ; la barre du bas mène à sa fiche ou à sa 3D.
## - La fiche : la page de la plante, comme une fiche du livre : nom, place dans la classification, pictogrammes
##   (exposition, sol, rusticité), silhouette à l'échelle, variantes réelles, réglages du jeu, et toutes les valeurs
##   publiées de data/validation/<espèce>.ron avec leur source.
## Données : data/taxonomy.ron (TreeSim.get_taxonomy), le registre des espèces, TreeSim.get_species_sheet et
## get_species_facts ; rien n'est écrit pour une espèce dans ce script.

## Définitions des niveaux (nos mots, d'après la p. 13 du Larousse).
const LEVELS: Array = [
	["famille", "Famille", "Des genres proches, aux caractères communs. Son nom latin finit par -aceae ; il s'écrit droit."],
	["genre", "Genre", "Des espèces proches. Premier mot du nom latin, avec une majuscule, en italique."],
	["espece", "Espèce", "Des plantes qui se reproduisent entre elles. Nom latin en deux mots, en italique."],
	["hybride", "Hybride", "Le croisement de deux espèces : un « × » dans le nom, relié à ses deux parents."],
	["sous", "Sous-espèce, variété, forme", "Des variantes nées dans la nature : « subsp. », « var. » ou « f. », puis un mot en italique."],
	["groupe", "Groupe de cultivars", "Des cultivars qui se ressemblent, réunis sous un nom commun."],
	["cultivar", "Cultivar", "Une plante obtenue en culture, par sélection : son nom, droit, entre apostrophes."],
]
const LINK: Color = Color(0.36, 0.62, 0.60)    # liens de la clé : vert d'eau, comme dans le livre
const LABEL_W: float = 250.0
const THUMB_W: float = 176.0     # miniature d'une case de la clé, à 16/9
const THUMB_MIN_W: float = 100.0 # en dessous, la rangée passe plutôt sur deux lignes
const CARD_PAD: float = 30.0     # marges intérieures d'une case (mesurées dès la première mise en page)
const CARD_SEP: float = 22.0     # écart entre deux cases d'une rangée

var sim: TreeSim
var host: Node                 # main.gd : set_design, hud
var tax: Dictionary = {}
var focus: String = ""         # nom latin de la plante choisie
var view: String = "cle"       # "cle" ou "fiche"
var nodes: Dictionary = {}     # clé de nœud (nom latin, « genre:X », « famille:X ») -> Control (lu par les auto-tests)
var links: Array = []          # [clé parent, clé enfant]
var selection: Dictionary = {} # ce que montre la barre du bas : {kind: espece|rang|conception, ...}
var fiche_facts: int = 0       # valeurs publiées montrées dans la fenêtre « Tout ce qu'on sait » (auto-tests)
var plates: BotanyPlates       # planches de référence : miniatures de la clé, planche de la fiche
var sheet_plate: PlantPlate    # la planche affichée sur la fiche (auto-tests)
var _thumb_rects: Dictionary = {}   # id d'espèce -> [TextureRect] des cases qui attendent sa miniature
var _sheet_slot: AspectRatioContainer
var _sheet_wait: Label
var _modal: PanelContainer

var _latin: PackedStringArray
var _common: PackedStringArray
var _ids: PackedStringArray
var _cats: PackedStringArray
var _families: OptionButton
var _family_keys: Array = []
var _tab_cle: Button
var _tab_fiche: Button
var _scroll: ScrollContainer
var _page: Control
var _bar: HBoxContainer
var _bar_text: RichTextLabel
var _bar_buttons: HBoxContainer
var _lines: _LinkLayer


func _init(s: TreeSim, h: Node) -> void:
	sim = s
	host = h


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiStyle.paper_theme()
	add_theme_stylebox_override("panel", UiStyle.box(UiStyle.P_BG, UiStyle.P_LINE, 1, 22.0, 14.0))
	tax = sim.get_taxonomy()
	plates = BotanyPlates.new(sim)
	plates.active = false
	add_child(plates)
	plates.thumb_ready.connect(_on_thumb)
	plates.sample_ready.connect(_on_sample)
	_latin = sim.get_species_names()
	_common = sim.get_species_common_names()
	_ids = sim.get_species_ids()
	_cats = sim.get_species_categories()
	var was: bool = UiStyle.paper
	UiStyle.paper = true
	var outer: VBoxContainer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	add_child(outer)
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.add_child(UiStyle.serif_label("Botanique", 26, UiStyle.TEXT, 700))
	_tab_cle = _tab("Clé de classification", "cle")
	_tab_fiche = _tab("Fiche de la plante", "fiche")
	head.add_child(_tab_cle)
	head.add_child(_tab_fiche)
	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(UiStyle.label("Famille", "SmallLabel"))
	_families = OptionButton.new()
	_families.custom_minimum_size = Vector2(230, 0)
	for f: String in _sorted_families():
		_family_keys.append(f)
		_families.add_item("%s (%d)" % [String(tax["familles"][f]["fr"]), _species_in_family(f).size()])
	_families.item_selected.connect(func(i: int) -> void:
		var spp: Array = _species_in_family(String(_family_keys[i]))
		if not spp.is_empty():
			show_plant(String(spp[0])))
	head.add_child(_families)
	var close: Button = UiStyle.button("Fermer (Échap)", 15)
	close.pressed.connect(close_screen)
	head.add_child(close)
	outer.add_child(head)
	outer.add_child(UiStyle.rule(UiStyle.LINE))
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(_scroll)
	outer.add_child(UiStyle.rule(UiStyle.LINE))
	_bar = HBoxContainer.new()
	_bar.add_theme_constant_override("separation", 10)
	_bar_text = UiStyle.latin_label("", 16, UiStyle.TEXT)
	_bar_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar.add_child(_bar_text)
	_bar_buttons = HBoxContainer.new()
	_bar_buttons.add_theme_constant_override("separation", 8)
	_bar.add_child(_bar_buttons)
	outer.add_child(_bar)
	UiStyle.paper = was
	if String(tax.get("erreur", "")) != "":
		push_warning("Botanique : %s" % String(tax["erreur"]))


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_ESCAPE:
		if _modal != null:
			_modal.queue_free()
			_modal = null
		else:
			close_screen()
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------------------------------ ouvrir, fermer

## Ouvre l'écran sur la plante du jardin (ou `latin`), dans la vue `v` (« cle » ou « fiche »).
func open(v: String = "cle", latin: String = "") -> void:
	visible = true
	plates.active = true
	view = v
	show_plant(latin if latin != "" else String(_latin[sim.get_species()]))


func close_screen() -> void:
	visible = false
	plates.active = false
	if _modal != null:
		_modal.queue_free()
		_modal = null


func toggle() -> void:
	if visible:
		close_screen()
	else:
		open()


func show_view(v: String) -> void:
	view = v
	show_plant(focus)


# ------------------------------------------------------------------------------------------ données

static func genus_of(latin: String) -> String:
	return latin.get_slice(" ", 0)


func _index_of(latin: String) -> int:
	return _latin.find(latin)


func _family_of(latin: String) -> String:
	return String(((tax.get("genres", {}) as Dictionary).get(genus_of(latin), {}) as Dictionary).get("famille", ""))


## Espèces d'un genre : celles du jeu, puis les parents d'hybrides absents du jeu.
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
		if String(gens[g]["famille"]) == fam and _species_in_genus(g).any(func(l: String) -> bool: return _index_of(l) >= 0):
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
	out.sort_custom(func(a: String, b: String) -> bool: return String(tax["familles"][a]["fr"]) < String(tax["familles"][b]["fr"]))
	return out


func _hybrid_of(latin: String) -> Dictionary:
	return (tax.get("hybrides", {}) as Dictionary).get(latin, {})


func _ranks(latin: String, kinds: Array) -> Array:
	return (tax.get("rangs", []) as Array).filter(func(r: Dictionary) -> bool: return String(r["espece"]) == latin and String(r["rang"]) in kinds)


func _designs(latin: String) -> Array:
	var i: int = _index_of(latin)
	var out: Array = []
	if i < 0:
		return out
	for k: int in DesignStore.count():
		var d: Dictionary = DesignStore.all()[k]
		if String(d.get("espece", "")) == String(_ids[i]):
			out.append(d)
	return out


# ------------------------------------------------------------------------------------------ affichage

## Choisit `latin` et redessine la vue courante autour de lui.
func show_plant(latin: String) -> void:
	if _scroll == null or latin == "":
		return
	focus = latin
	var fi: int = _family_keys.find(_family_of(latin))
	if fi >= 0 and _families.selected != fi:
		_families.select(fi)
	_tab_cle.set_pressed_no_signal(view == "cle")
	_tab_fiche.set_pressed_no_signal(view == "fiche")
	nodes.clear()
	links.clear()
	_thumb_rects.clear()
	if _modal != null:
		_modal.queue_free()
		_modal = null
	if _page != null:
		_page.queue_free()
	_page = _build_key(latin) if view == "cle" else _build_sheet(latin)
	_scroll.add_child(_page)
	_scroll.scroll_vertical = 0
	_select_species(latin)


func _tab(text: String, v: String) -> Button:
	var b: Button = UiStyle.button(text, 16)
	b.toggle_mode = true
	b.pressed.connect(func() -> void: show_view(v))
	return b


## La clé : une rangée par niveau, son titre et sa définition à gauche, les plantes à droite, reliées par des
## filets comme dans le livre.
func _build_key(latin: String) -> Control:
	var was: bool = UiStyle.paper
	UiStyle.paper = true
	var wrap: Control = Control.new()
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rows: VBoxContainer = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 0)
	rows.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	wrap.add_child(rows)
	_lines = _LinkLayer.new()
	_lines.screen = self
	_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(_lines)
	rows.resized.connect(func() -> void:
		wrap.custom_minimum_size = Vector2(0, rows.size.y)
		_lines.queue_redraw())

	var genus: String = genus_of(latin)
	var fam: String = _family_of(latin)
	var famd: Dictionary = (tax.get("familles", {}) as Dictionary).get(fam, {})
	var gend: Dictionary = (tax.get("genres", {}) as Dictionary).get(genus, {})
	var row: HFlowContainer

	# Famille.
	row = _row(rows, 0)
	var fnote: String = ""
	if not (famd.get("autres_noms", PackedStringArray()) as PackedStringArray).is_empty():
		fnote = "aussi " + ", ".join(famd["autres_noms"])
	row.add_child(_node("famille:" + fam, "%s\n%s" % [fam, String(famd.get("fr", ""))], fnote, false, true, false,
		func() -> void: pass))
	# Genres.
	row = _row(rows, 1)
	for g: String in _genera_in_family(fam):
		var n: int = _species_in_genus(g).filter(func(l: String) -> bool: return _index_of(l) >= 0).size()
		var sub: String = "%s · %d" % [String(tax["genres"][g]["fr"]), n]
		if g == genus and String(gend.get("ancienne_famille", "")) != "":
			sub += "\nautrefois %s" % String(gend["ancienne_famille"])
		var rep_sp: Array = _species_in_genus(g).filter(func(l: String) -> bool: return _index_of(l) >= 0 and not l.contains("×"))
		if rep_sp.is_empty():  # genre dont le jeu n'a qu'un hybride (le fraisier cultivé)
			rep_sp = _species_in_genus(g).filter(func(l: String) -> bool: return _index_of(l) >= 0)
		var g_thumb: String = String(_ids[_index_of(String(rep_sp[0]))]) if not rep_sp.is_empty() else ""
		row.add_child(_node("genre:" + g, g, sub, g == genus, true, true, func() -> void:
			var first: Array = _species_in_genus(g).filter(func(l: String) -> bool: return _index_of(l) >= 0 and not l.contains("×"))
			if first.is_empty():
				first = _species_in_genus(g).filter(func(l: String) -> bool: return _index_of(l) >= 0)
			show_plant(String(first[0]))))
		_add_thumb(nodes["genre:" + g], g_thumb)
		links.append(["famille:" + fam, "genre:" + g])
	# Espèces (hors hybrides) et hybrides.
	var all: Array = _species_in_genus(genus)
	var pure: Array = all.filter(func(l: String) -> bool: return not l.contains("×"))
	var hybs: Array = all.filter(func(l: String) -> bool: return l.contains("×"))
	row = _row(rows, 2)
	for l: String in pure:
		row.add_child(_species_node(l))
		links.append(["genre:" + genus, l])
	row = _row(rows, 3)
	if hybs.is_empty():
		row.add_child(_empty("Aucun hybride de ce genre dans le jeu."))
	for h: String in hybs:
		row.add_child(_species_node(h))
		var hd: Dictionary = _hybrid_of(h)
		if hd.is_empty():
			links.append(["genre:" + genus, h])
		for p: String in hd.get("parents", []):
			links.append([p, h])
	# Sous l'espèce, groupes, cultivars : pour toutes les espèces du genre, reliés à la leur.
	for spec: Array in [[4, ["sous_espece", "variete", "forme"]], [5, ["groupe"]], [6, ["cultivar"]]]:
		row = _row(rows, int(spec[0]))
		var n_items: int = 0
		for l: String in all:
			for r: Dictionary in _ranks(l, spec[1]):
				row.add_child(_rank_node(r))
				links.append([l, String(r["nom_complet"])])
				n_items += 1
			if int(spec[0]) == 6:
				for d: Dictionary in _designs(l):
					var nm: String = LatinNames.cultivar_name(l, String(d.get("nom", "Sans nom")))
					row.add_child(_node(nm, nm, "votre conception", false, true, true, func() -> void: _select_design(l, d)))
					links.append([l, nm])
					n_items += 1
		if n_items == 0:
			row.add_child(_empty("Rien de relevé pour ce genre." if int(spec[0]) != 6 else "Aucun cultivar relevé ; vos conceptions gardées s'ajouteront ici."))
	UiStyle.paper = was
	return wrap


## Largeur des miniatures pour que toutes les cases d'une rangée tiennent sur une ligne, d'après la largeur réelle de
## la rangée (sans descendre sous THUMB_MIN_W : au-delà, la rangée passe sur plusieurs lignes, et ses filets sur un
## râteau à gauche).
func _fit_row(flow: HFlowContainer) -> void:
	var cards: Array = flow.get_children().filter(func(c: Node) -> bool: return (c as Control).has_meta("thumb"))
	if cards.is_empty() or flow.size.x <= 0.0:
		return
	var pad: float = CARD_PAD
	var c0: Control = cards[0]
	var t0: Control = c0.get_meta("thumb")
	if c0.size.x > t0.size.x:
		pad = c0.size.x - t0.size.x
	var w: float = clampf(floorf((flow.size.x - 2.0) / float(cards.size()) - CARD_SEP - pad), THUMB_MIN_W, THUMB_W)
	if absf(w - t0.custom_minimum_size.x) < 1.0:
		return
	for c: Control in cards:
		var t: Control = c.get_meta("thumb")
		t.custom_minimum_size = Vector2(w, roundf(w * 9.0 / 16.0))
		for l: Node in (t.get_parent().get_parent() as Control).get_children():
			if l is Label:
				(l as Control).custom_minimum_size = Vector2(w, 0)


## Une rangée de la clé : titre et définition à gauche, plantes à droite.
func _row(rows: VBoxContainer, level: int) -> HFlowContainer:
	var r: HBoxContainer = HBoxContainer.new()
	r.add_theme_constant_override("separation", 16)
	var left: VBoxContainer = VBoxContainer.new()
	left.custom_minimum_size = Vector2(LABEL_W, 0)
	left.add_theme_constant_override("separation", 2)
	left.add_child(UiStyle.serif_label(String(LEVELS[level][1]), 17, UiStyle.TEXT, 700))
	var d: Label = UiStyle.serif_label(String(LEVELS[level][2]), 13, UiStyle.TEXT_DIM, 400, true)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(LABEL_W, 0)
	left.add_child(d)
	r.add_child(left)
	var flow: HFlowContainer = HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", int(CARD_SEP))
	flow.add_theme_constant_override("v_separation", 18)
	flow.sort_children.connect(func() -> void:
		if _lines != null:
			_lines.queue_redraw())
	r.add_child(flow)
	flow.resized.connect(func() -> void: _fit_row(flow))
	var m: MarginContainer = MarginContainer.new()
	m.add_theme_constant_override("margin_top", 12)
	m.add_theme_constant_override("margin_bottom", 12)
	m.add_child(r)
	rows.add_child(m)
	var rule: ColorRect = ColorRect.new()
	rule.color = Color(UiStyle.P_LINE, 0.25)
	rule.custom_minimum_size = Vector2(0, 1)
	rows.add_child(rule)
	return flow


func _empty(text: String) -> Label:
	var l: Label = UiStyle.serif_label(text, 13, UiStyle.TEXT_OFF, 400, true)
	return l


func _species_node(l: String) -> Control:
	var i: int = _index_of(l)
	var sub: String = String(_common[i]) if i >= 0 else "pas dans le jeu"
	var n: Control = _node(l, l, sub, l == focus, i >= 0, true, func() -> void: show_plant(l))
	_add_thumb(n, String(_ids[i]) if i >= 0 else "")
	return n


func _rank_node(r: Dictionary) -> Control:
	var sub: String = String(r["fr"]) if String(r["fr"]) != "" else String(r["note"])
	return _node(String(r["nom_complet"]), String(r["nom_complet"]), sub, false, true, true, func() -> void: _select_rank(r))


## Une case de la clé : nom latin mis en forme, une ligne dessous. `latin` false : le texte s'écrit droit (famille).
func _node(key: String, text: String, sub: String, selected: bool, enabled: bool, latin: bool, on_click: Callable) -> Control:
	var p: PanelContainer = PanelContainer.new()
	var bg: Color = Color(UiStyle.P_ACCENT, 0.16) if selected else Color(1, 1, 1, 0.55 if enabled else 0.18)
	var border: Color = UiStyle.P_ACCENT if selected else (UiStyle.P_LINE if enabled else Color(UiStyle.P_LINE, 0.4))
	p.add_theme_stylebox_override("panel", UiStyle.box(bg, border, 2 if selected else 1, 12.0, 6.0))
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col: Color = UiStyle.TEXT if enabled else UiStyle.TEXT_OFF
	var name_l: RichTextLabel = UiStyle.latin_label(text, 16, col, 700 if selected else 400)
	if not latin:
		name_l.text = text.replace("[", "[lb]")
	name_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(name_l)
	if sub != "":
		var s: Label = UiStyle.label(sub, "DimLabel")
		s.add_theme_font_size_override("font_size", 12)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(s)
	p.add_child(v)
	p.set_meta("on_click", on_click if enabled else Callable())
	if enabled and on_click.is_valid():
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		p.gui_input.connect(func(ev: InputEvent) -> void:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				on_click.call()
				if mb.double_click and _index_of(key) >= 0:
					show_view("fiche"))
	p.set_meta("key", key)
	nodes[key] = p
	return p


## Miniature de la planche en tête d'une case (espèce, ou espèce type d'un genre) ; papier vide en attendant, et
## pour une plante absente du jeu.
func _add_thumb(n: Control, id: String) -> void:
	var v: VBoxContainer = n.get_child(0) as VBoxContainer
	var holder: PanelContainer = PanelContainer.new()
	holder.add_theme_stylebox_override("panel", UiStyle.box(Color(UiStyle.PAPER_DARK, 0.35), Color(0, 0, 0, 0), 0, 0.0, 0.0))
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r: TextureRect = TextureRect.new()
	r.custom_minimum_size = Vector2(THUMB_W, roundf(THUMB_W * 9.0 / 16.0))
	n.set_meta("thumb", r)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(r)
	v.add_child(holder)
	v.move_child(holder, 0)
	# La ligne sous le nom passe à la ligne plutôt que d'élargir la case.
	for c: Node in v.get_children():
		if c is Label:
			(c as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			(c as Control).custom_minimum_size = Vector2(THUMB_W, 0)
	if id == "":
		return
	var t: Texture2D = plates.thumb(id)
	if t != null:
		r.texture = t
		return
	if not _thumb_rects.has(id):
		_thumb_rects[id] = []
	(_thumb_rects[id] as Array).append(r)
	plates.request(id)


func _on_thumb(id: String, tex: Texture2D) -> void:
	for r: TextureRect in _thumb_rects.get(id, []):
		if is_instance_valid(r):
			r.texture = tex
	_thumb_rects.erase(id)
	if _lines != null:
		_lines.queue_redraw()


func _on_sample(id: String) -> void:
	if view == "fiche" and _index_of(focus) >= 0 and String(_ids[_index_of(focus)]) == id and _sheet_slot != null and is_instance_valid(_sheet_slot):
		_show_sheet_plate(id)


func _process(_dt: float) -> void:
	if _sheet_wait != null and is_instance_valid(_sheet_wait) and _sheet_wait.visible:
		var pr: Array = plates.progress()
		if not pr.is_empty() and _index_of(focus) >= 0 and String(pr[0]) == String(_ids[_index_of(focus)]):
			_sheet_wait.text = "La planche se prépare : l'exemplaire pousse (%d / %d ans)…" % [floori(float(pr[1])), roundi(float(pr[2]))]


# ------------------------------------------------------------------------------------------ barre du bas

func _clear_bar() -> void:
	for c: Node in _bar_buttons.get_children():
		c.queue_free()


func _bar_button(text: String, f: Callable) -> Button:
	var was: bool = UiStyle.paper
	UiStyle.paper = true
	var b: Button = UiStyle.button(text, 15)
	UiStyle.paper = was
	b.pressed.connect(f)
	_bar_buttons.add_child(b)
	return b


func _select_species(latin: String) -> void:
	selection = {"kind": "espece", "latin": latin}
	_clear_bar()
	var i: int = _index_of(latin)
	var fam: String = _family_of(latin)
	var famfr: String = String(((tax.get("familles", {}) as Dictionary).get(fam, {}) as Dictionary).get("fr", fam))
	_bar_text.text = "%s%s · %s" % [LatinNames.bbcode(latin), (" — " + String(_common[i])) if i >= 0 else " — pas encore dans le jeu", famfr]
	if i < 0:
		return
	if view == "cle":
		_bar_button("Fiche botanique", func() -> void: show_view("fiche"))
	else:
		_bar_button("Voir dans la clé", func() -> void: show_view("cle"))
	_bar_button("Concevoir à partir d'elle", func() -> void:
		see_in_3d(latin)
		var hud: Hud = host.get("hud")
		if hud != null:
			hud.open_panel("conception"))
	_bar_button("Déjà au jardin : revenir à la 3D" if i == sim.get_species() else "Voir en 3D", func() -> void: see_in_3d(latin))


func _select_rank(r: Dictionary) -> void:
	selection = {"kind": "rang", "rang": r}
	_clear_bar()
	_bar_text.text = "%s — %s. [color=#%s]Source : %s[/color]" % [LatinNames.bbcode(String(r["nom_complet"])),
		(String(r["fr"]) + " : " if String(r["fr"]) != "" else "") + String(r["note"]), UiStyle.P_DIM.to_html(false), String(r["source"]).replace("[", "[lb]")]
	var i: int = _index_of(String(r["espece"]))
	_bar_button("Fiche de l'espèce", func() -> void:
		view = "fiche"
		show_plant(String(r["espece"])))
	if String(r["trait"]) != "" and i >= 0:
		var tr: String = String(r["trait"])
		_bar_button("Essayer en conception", func() -> void:
			host.call("set_design", i, {tr: 2.0})
			close_screen()
			var hud: Hud = host.get("hud")
			if hud != null:
				hud.open_panel("conception"))


func _select_design(latin: String, d: Dictionary) -> void:
	selection = {"kind": "conception", "conception": d}
	_clear_bar()
	_bar_text.text = "%s — votre conception%s" % [LatinNames.bbcode(LatinNames.cultivar_name(latin, String(d.get("nom", "")))), ", une curiosité" if bool(d.get("curiosite", false)) else ""]
	var i: int = _index_of(latin)
	_bar_button("La planter et voir en 3D", func() -> void:
		host.call("set_design", i, (d.get("z", {}) as Dictionary).duplicate())
		close_screen())


## Met `latin` au jardin (si ce n'est pas déjà lui) et revient à la vue 3D.
func see_in_3d(latin: String) -> void:
	var i: int = _index_of(latin)
	if i >= 0 and i != sim.get_species():
		host.call("set_design", i, {})
	close_screen()


## Clic sur une case de la clé (auto-tests) ; false si elle n'est pas affichée ou pas cliquable.
func click(key: String) -> bool:
	if not nodes.has(key):
		return false
	var cb: Callable = (nodes[key] as Control).get_meta("on_click", Callable())
	if not cb.is_valid():
		return false
	cb.call()
	return true


# ------------------------------------------------------------------------------------------ la fiche

## La fiche : la planche botanique de la plante (un exemplaire poussé par le moteur), et à côté ce qui la situe :
## nom, place dans la classification, pictogrammes, silhouette, variantes. Tout le reste (valeurs publiées et leurs
## sources, réglages du jeu) s'ouvre dans la fenêtre « Tout ce qu'on sait ».
func _build_sheet(latin: String) -> Control:
	var was: bool = UiStyle.paper
	UiStyle.paper = true
	var i: int = _index_of(latin)
	var page: HBoxContainer = HBoxContainer.new()
	page.add_theme_constant_override("separation", 28)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var left: VBoxContainer = VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 2.4
	left.add_theme_constant_override("separation", 4)
	page.add_child(left)
	var right: VBoxContainer = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.0
	right.custom_minimum_size = Vector2(340, 0)
	right.add_theme_constant_override("separation", 8)
	page.add_child(right)

	# La planche.
	_sheet_slot = AspectRatioContainer.new()
	_sheet_slot.ratio = PlantPlate.PLATE_W / PlantPlate.PLATE_H
	_sheet_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sheet_slot.custom_minimum_size = Vector2(0, 520)
	left.add_child(_sheet_slot)
	sheet_plate = null
	_sheet_wait = UiStyle.serif_label("", 16, UiStyle.TEXT_DIM, 400, true)
	_sheet_wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sheet_wait.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sheet_slot.add_child(_sheet_wait)
	if i < 0:
		_sheet_wait.text = "Pas encore dans le jeu : pas de planche."
	else:
		var id: String = String(_ids[i])
		_sheet_wait.text = "La planche se prépare : l'exemplaire pousse…"
		if plates.has_sample(id):
			_show_sheet_plate.call_deferred(id)
		else:
			plates.request(id, true)
		left.add_child(_note("Planche d'un exemplaire simulé (graine %d, cueilli le 19 juillet de sa %de année%s) : port, feuille, fleur et coupe du tronc viennent du moteur." % [BotanyPlates.SEED, BotanyPlates.YEARS, ", ou de sa première année pour une plante de potager"]))

	# À côté : nom, classification, pictogrammes, silhouette, variantes.
	right.add_child(UiStyle.latin_label(latin, 28, UiStyle.TEXT, 700))
	if i >= 0:
		right.add_child(UiStyle.serif_label("(%s)" % String(_common[i]), 19, UiStyle.TEXT))
	var fam: String = _family_of(latin)
	var famd: Dictionary = (tax.get("familles", {}) as Dictionary).get(fam, {})
	var gend: Dictionary = (tax.get("genres", {}) as Dictionary).get(genus_of(latin), {})
	var cl: RichTextLabel = UiStyle.latin_label("", 14, UiStyle.TEXT_DIM)
	cl.text = "Famille des %s (%s)\nGenre %s : les %s" % [String(famd.get("fr", "?")), fam, LatinNames.bbcode(genus_of(latin)), String(gend.get("fr", ""))]
	right.add_child(cl)
	var hd: Dictionary = _hybrid_of(latin)
	if not hd.is_empty():
		right.add_child(UiStyle.latin_label("Hybride : %s × %s" % [hd["parents"][0], hd["parents"][1]], 14, UiStyle.TEXT))
	if i < 0:
		UiStyle.paper = was
		return page
	var facts: Array = sim.get_species_facts(String(_ids[i]))
	var sheet: Dictionary = sim.get_species_sheet(i)
	var pict: _Pictos = _Pictos.new()
	pict.setup(sheet, facts)
	pict.tooltip_text = "%s\nExposition et sol : tolérances de la plante simulée (ombre %s, sol gorgé d'eau %s, sur 1). Rusticité : la plus basse température d'hiver publiée. Pictogrammes lus comme la légende du Larousse (p. 8)." % [
		pict.captions()[0], UiStyle.num(float(sheet.get("shade", 0.0)), 2), UiStyle.num(float(sheet.get("waterlogging", 0.0)), 2)]
	pict.mouse_filter = Control.MOUSE_FILTER_PASS
	right.add_child(pict)
	right.add_child(_note(pict.captions()[0]))
	var sil: _Silhouette = _Silhouette.new()
	sil.setup(facts, String(_cats[i]), bool(sheet.get("deciduous", true)))
	sil.custom_minimum_size.y = 170.0 if sil.h_m > 0.0 else 0.0
	sil.tooltip_text = sil.caption()
	sil.mouse_filter = Control.MOUSE_FILTER_PASS
	right.add_child(sil)
	right.add_child(_note(sil.caption()))
	var variants: Array = _ranks(latin, ["sous_espece", "variete", "forme", "groupe", "cultivar"])
	if not variants.is_empty():
		right.add_child(UiStyle.caps_label("Variantes réelles", 13, UiStyle.TEXT))
		for r: Dictionary in variants:
			var rl: RichTextLabel = UiStyle.latin_label("", 14, UiStyle.TEXT)
			rl.text = LatinNames.bbcode(String(r["nom_complet"])) + ((" — " + String(r["fr"])) if String(r["fr"]) != "" else "")
			rl.tooltip_text = "%s\nSource : %s" % [String(r["note"]), String(r["source"])]
			rl.mouse_filter = Control.MOUSE_FILTER_PASS
			right.add_child(rl)
	var n_pub: int = facts.filter(func(e: Dictionary) -> bool: return SavoirPanel.LABELS.has(String(e["quantity"])) and SavoirPanel.value_text(e) != "").size()
	var more: Button = UiStyle.button("Tout ce qu'on sait (%d valeurs publiées)" % n_pub, 15)
	more.pressed.connect(func() -> void: open_details(latin))
	right.add_child(more)
	UiStyle.paper = was
	return page


## Met la planche vivante de l'exemplaire à la place de l'attente.
func _show_sheet_plate(id: String) -> void:
	if _sheet_slot == null or not is_instance_valid(_sheet_slot) or not plates.has_sample(id):
		return
	if sheet_plate != null and is_instance_valid(sheet_plate):
		return
	var t: TreeSim = plates.sample(id)
	sheet_plate = PlantPlate.new().setup(t, plates.info_for(id, t))
	_sheet_wait.visible = false
	_sheet_slot.add_child(sheet_plate)


## La fenêtre « Tout ce qu'on sait » : toutes les valeurs publiées avec leurs sources, les pictogrammes expliqués,
## les réglages du jeu, les variantes et leurs sources.
func open_details(latin: String) -> void:
	if _modal != null:
		_modal.queue_free()
	var i: int = _index_of(latin)
	if i < 0:
		return
	var was: bool = UiStyle.paper
	UiStyle.paper = true
	_modal = PanelContainer.new()
	_modal.add_theme_stylebox_override("panel", UiStyle.box(UiStyle.P_BG, UiStyle.P_ACCENT, 2, 22.0, 16.0))
	_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal.offset_left = 90
	_modal.offset_right = -90
	_modal.offset_top = 70
	_modal.offset_bottom = -70
	_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_modal.add_child(v)
	var head: HBoxContainer = HBoxContainer.new()
	var title: RichTextLabel = UiStyle.latin_label("", 22, UiStyle.TEXT, 700)
	title.text = "Tout ce qu'on sait : " + LatinNames.bbcode(latin)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var x: Button = UiStyle.button("Fermer", 15)
	x.pressed.connect(func() -> void:
		_modal.queue_free()
		_modal = null)
	head.add_child(x)
	v.add_child(head)
	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var cols: HBoxContainer = HBoxContainer.new()
	cols.add_theme_constant_override("separation", 36)
	cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(cols)
	var a: VBoxContainer = VBoxContainer.new()
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a.size_flags_stretch_ratio = 1.4
	cols.add_child(a)
	var b: VBoxContainer = VBoxContainer.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_constant_override("separation", 6)
	cols.add_child(b)
	var facts: Array = sim.get_species_facts(String(_ids[i]))
	a.add_child(UiStyle.caps_label("Ce qu'en disent les sources", 14, UiStyle.TEXT))
	fiche_facts = SavoirPanel.fill_facts(a, facts)
	if fiche_facts == 0:
		a.add_child(_note("Pas encore de valeurs publiées relevées pour cette plante."))
	var sheet: Dictionary = sim.get_species_sheet(i)
	var pict: _Pictos = _Pictos.new()
	pict.setup(sheet, facts)
	b.add_child(UiStyle.caps_label("Pictogrammes", 14, UiStyle.TEXT))
	b.add_child(pict)
	b.add_child(_note(pict.captions()[0] + ". Exposition et sol : tolérances de la plante simulée ; rusticité : la plus basse température d'hiver publiée ; lecture de la légende du Larousse (p. 8)."))
	var cls: String = SavoirPanel.size_class(facts) if String(_cats[i]) in SavoirPanel.TREE_CATEGORIES else ""
	if cls != "":
		b.add_child(_note("Au jardin : arbre de %s (classes du Larousse, d'après la plus grande hauteur publiée)." % cls))
	b.add_child(UiStyle.caps_label("Dans le jeu", 14, UiStyle.TEXT))
	b.add_child(_note("Réglages de la plante simulée (tolérances de 0 à 1, d'après les notes publiées de 0 à 5) : ombre %s, sécheresse %s, sol gorgé d'eau %s ; les jeunes feuilles gèlent à %s °C, les fleurs à %s °C ; feuillage %s." % [
		UiStyle.num(float(sheet.get("shade", 0.0)), 2), UiStyle.num(float(sheet.get("drought", 0.0)), 2), UiStyle.num(float(sheet.get("waterlogging", 0.0)), 2),
		UiStyle.num(float(sheet.get("leaf_frost_c", 0.0)), 1), UiStyle.num(float(sheet.get("flower_frost_c", 0.0)), 1), "caduc" if bool(sheet.get("deciduous", true)) else "persistant"]))
	var gend: Dictionary = (tax.get("genres", {}) as Dictionary).get(genus_of(latin), {})
	if String(gend.get("ancienne_famille", "")) != "":
		b.add_child(_note("Les livres anciens rangent le genre %s dans les %s (Cronquist 1981)." % [genus_of(latin), String(gend["ancienne_famille"])]))
	var hd: Dictionary = _hybrid_of(latin)
	if not hd.is_empty() and not String(hd["source"]).begins_with("["):
		b.add_child(_note("Parents de l'hybride, source : %s." % String(hd["source"])))
	var variants: Array = _ranks(latin, ["sous_espece", "variete", "forme", "groupe", "cultivar"])
	if not variants.is_empty():
		b.add_child(UiStyle.caps_label("Variantes réelles", 14, UiStyle.TEXT))
		for r: Dictionary in variants:
			var rl: RichTextLabel = UiStyle.latin_label("", 14, UiStyle.TEXT)
			rl.text = "%s — %s%s\n[color=#%s]Source : %s[/color]" % [LatinNames.bbcode(String(r["nom_complet"])), (String(r["fr"]) + " : ") if String(r["fr"]) != "" else "", String(r["note"]), UiStyle.P_DIM.to_html(false), String(r["source"]).replace("[", "[lb]")]
			b.add_child(rl)
	add_child(_modal)
	UiStyle.paper = was


func _note(text: String) -> Label:
	var l: Label = UiStyle.label(text, "SmallLabel")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


# ------------------------------------------------------------------------------------------ dessins

## Les filets de la clé, entre le bas d'une case et le haut de ses cases filles. Un coude simple quand il ne traverse
## aucune case ; sinon (case fille sur une deuxième ligne de sa rangée, ou rangée sautée) le filet passe par les
## couloirs vides : sous la ligne du parent, le long d'une colonne libre à gauche des cases, puis au-dessus de la
## ligne de la fille. Jamais un filet ne passe sur une case.
class _LinkLayer:
	extends Control
	var screen: BotanyScreen

	## Le tracé d'un filet, en coordonnées globales.
	func route(a: Control, b: Control, lane: int, trunk_lane: int) -> PackedVector2Array:
		var ra: Rect2 = a.get_global_rect()
		var rb: Rect2 = b.get_global_rect()
		var p0: Vector2 = Vector2(ra.get_center().x, ra.end.y)
		var p1: Vector2 = Vector2(rb.get_center().x, rb.position.y)
		if p1.y <= p0.y:
			return PackedVector2Array([ra.get_center(), rb.get_center()])
		var mid: float = maxf(p0.y + 6.0, p1.y - 10.0 - 9.0 * float(lane))
		var direct: PackedVector2Array = PackedVector2Array([p0, Vector2(p0.x, mid), Vector2(p1.x, mid), p1])
		if not crosses(direct, a, b):
			return direct
		# Par les couloirs : bas de la ligne du parent, colonne à gauche de la rangée de la fille, haut de sa ligne.
		var below: float = _line_edge(a, true) + 8.0
		# Parent sur la dernière ligne de sa rangée : le râteau part du même filet que la première ligne de la fille.
		var flow_top: float = (b.get_parent() as Control).get_global_rect().position.y - 10.0
		if flow_top > below and not crosses(PackedVector2Array([p0, Vector2(p0.x, flow_top)]), a, b):
			below = flow_top
		var above: float = _line_edge(b, false) - 8.0 - 4.0 * float(lane)
		var flow: Control = b.get_parent() as Control
		var x: float = flow.get_global_rect().position.x - 5.0 - 4.0 * float(trunk_lane % 3)
		return PackedVector2Array([p0, Vector2(p0.x, below), Vector2(x, below), Vector2(x, above), Vector2(p1.x, above), p1])

	## Bas (ou haut) de la ligne de cases où se trouve `c` dans sa rangée.
	func _line_edge(c: Control, bottom: bool) -> float:
		var r: Rect2 = c.get_global_rect()
		var edge: float = r.end.y if bottom else r.position.y
		for s: Node in c.get_parent().get_children():
			var sc: Control = s as Control
			if sc == null or not sc.visible:
				continue
			var sr: Rect2 = sc.get_global_rect()
			if sr.position.y < r.end.y and sr.end.y > r.position.y:
				edge = maxf(edge, sr.end.y) if bottom else minf(edge, sr.position.y)
		return edge

	## Vrai si le tracé passe sur une case autre que ses deux bouts.
	func crosses(pts: PackedVector2Array, a: Control, b: Control) -> bool:
		for k: String in screen.nodes:
			var c: Control = screen.nodes[k]
			if c == a or c == b or not is_instance_valid(c) or not c.is_visible_in_tree():
				continue
			var r: Rect2 = c.get_global_rect().grow(-1.0)
			for i: int in pts.size() - 1:
				if _seg_hits(pts[i], pts[i + 1], r):
					return true
		return false

	static func _seg_hits(p: Vector2, q: Vector2, r: Rect2) -> bool:
		var lo: Vector2 = Vector2(minf(p.x, q.x), minf(p.y, q.y))
		var hi: Vector2 = Vector2(maxf(p.x, q.x), maxf(p.y, q.y))
		return lo.x <= r.end.x and hi.x >= r.position.x and lo.y <= r.end.y and hi.y >= r.position.y

	## Tous les tracés de la clé (global), avec leurs couloirs : [[a, b, points], ...].
	func routes() -> Array:
		var out: Array = []
		if screen == null:
			return out
		# Une hauteur de coude par hybride d'une même rangée : les filets de deux hybrides ne se confondent pas.
		var lanes: Dictionary = {}
		var per_row: Dictionary = {}
		var n_parents: Dictionary = {}
		var trunks: Dictionary = {}
		for pair: Array in screen.links:
			n_parents[pair[1]] = int(n_parents.get(pair[1], 0)) + 1
		for pair: Array in screen.links:
			var c: Control = screen.nodes.get(pair[1])
			if c == null or lanes.has(pair[1]) or int(n_parents[pair[1]]) < 2:
				continue
			var ry: int = roundi(c.get_global_rect().position.y)
			lanes[pair[1]] = int(per_row.get(ry, 0))
			per_row[ry] = int(per_row.get(ry, 0)) + 1
		for pair: Array in screen.links:
			var a: Control = screen.nodes.get(pair[0])
			var b: Control = screen.nodes.get(pair[1])
			if a == null or b == null or not a.is_visible_in_tree() or not b.is_visible_in_tree():
				continue
			if not trunks.has(pair[0]):
				trunks[pair[0]] = trunks.size()
			out.append([a, b, route(a, b, int(lanes.get(pair[1], 0)), int(trunks[pair[0]]))])
		return out

	func _draw() -> void:
		var inv: Transform2D = get_global_transform().affine_inverse()
		for r: Array in routes():
			var pts: PackedVector2Array = r[2]
			var loc: PackedVector2Array = PackedVector2Array()
			for p: Vector2 in pts:
				loc.append(inv * p)
			draw_polyline(loc, LINK, 2.0, true)


## Pictogrammes de la fiche, lus comme la légende du Larousse (p. 8) : exposition (soleil, mi-ombre, ombre),
## sol (bien drainé, humide, très humide), rusticité (un, deux ou trois flocons). Exposition et sol viennent des
## tolérances du jeu (elles-mêmes tirées des notes publiées) ; la rusticité, de la plus basse température
## d'hiver publiée (frost_hardiness_c).
class _Pictos:
	extends Control
	var expo: int = 1      # 1 soleil, 2 jusqu'à la mi-ombre, 3 jusqu'à l'ombre
	var soil: int = 1      # 1 bien drainé, 2 humide, 3 très humide
	var snow: int = -1     # 0 à 3 flocons ; -1 sans valeur publiée
	var cold_c: float = 0.0

	func setup(sheet: Dictionary, facts: Array) -> void:
		var sh: float = float(sheet.get("shade", 0.0))
		expo = 3 if sh >= 0.65 else (2 if sh >= 0.35 else 1)
		var wl: float = float(sheet.get("waterlogging", 0.0))
		soil = 3 if wl >= 0.65 else (2 if wl >= 0.35 else 1)
		var lo: float = INF
		for e: Dictionary in facts:
			if String(e.get("quantity", "")) != "frost_hardiness_c":
				continue
			for k: Array in [["has_min", "min"], ["has_value", "value"], ["has_max", "max"]]:
				if bool(e.get(k[0], false)):
					lo = minf(lo, float(e[k[1]]))
					break
		if lo < INF:
			cold_c = lo
			snow = 3 if lo <= -15.0 else (2 if lo <= -5.0 else (1 if lo <= 0.0 else 0))
		custom_minimum_size = Vector2(0, 46)

	func captions() -> Array:
		var e: String = ["", "au soleil", "du soleil à la mi-ombre", "du soleil à l'ombre"][expo]
		var s: String = ["", "sol bien drainé", "supporte un sol humide", "supporte un sol très humide"][soil]
		var c: String = "rusticité : pas de valeur publiée"
		if snow >= 0:
			c = "%s (jusqu'à %s °C publiés)" % [["non rustique", "semi-rustique", "rustique", "très rustique"][snow], UiStyle.num(cold_c, 0)]
		return ["%s · %s · %s" % [e.left(1).to_upper() + e.substr(1), s, c]]

	func _draw() -> void:
		var ink: Color = UiStyle.P_INK
		var off: Color = Color(UiStyle.P_OFF, 0.45)
		var x: float = 18.0
		var y: float = 22.0
		# Exposition : soleil, demi-soleil, ombre.
		for k: int in 3:
			var c: Color = ink if k < expo else off
			var ctr: Vector2 = Vector2(x, y)
			if k == 0:
				draw_arc(ctr, 7.0, 0.0, TAU, 24, c, 1.6, true)
				for a: int in 8:
					var d: Vector2 = Vector2.RIGHT.rotated(a * TAU / 8.0)
					draw_line(ctr + d * 10.0, ctr + d * 14.0, c, 1.6, true)
			elif k == 1:
				draw_arc(ctr, 10.0, 0.0, TAU, 24, c, 1.6, true)
				draw_colored_polygon(_half_disc(ctr, 10.0), c)
			else:
				draw_circle(ctr, 10.0, c)
			x += 36.0
		x += 16.0
		# Sol : goutte vide, à moitié pleine, pleine.
		for k: int in 3:
			var c2: Color = ink if k + 1 == soil else off
			_drop(Vector2(x, y), k, c2)
			x += 30.0
		x += 16.0
		# Rusticité : flocons.
		for k: int in 3:
			var c3: Color = ink if k < snow else off
			_flake(Vector2(x, y), c3)
			x += 30.0

	func _half_disc(c: Vector2, r: float) -> PackedVector2Array:
		var pts: PackedVector2Array = PackedVector2Array()
		for a: int in 13:
			pts.append(c + Vector2.UP.rotated(PI * a / 12.0) * r)
		return pts

	func _drop(c: Vector2, fill: int, col: Color) -> void:
		var pts: PackedVector2Array = PackedVector2Array([c + Vector2(0, -13)])
		for a: int in 17:
			pts.append(c + Vector2(0, 3) + Vector2.RIGHT.rotated(-PI * 0.15 + PI * 1.3 * a / 16.0) * 8.0)
		pts.append(c + Vector2(0, -13))
		draw_polyline(pts, col, 1.6, true)
		if fill == 1:
			draw_colored_polygon(_arc(c + Vector2(0, 3), 8.0, 0.0, PI), col)  # moitié basse
		elif fill == 2:
			draw_colored_polygon(pts.slice(0, pts.size() - 1), col)

	func _arc(c: Vector2, r: float, a0: float, a1: float) -> PackedVector2Array:
		var out: PackedVector2Array = PackedVector2Array()
		for a: int in 9:
			out.append(c + Vector2.RIGHT.rotated(a0 + (a1 - a0) * a / 8.0) * r)
		return out

	func _flake(c: Vector2, col: Color) -> void:
		for a: int in 3:
			var d: Vector2 = Vector2.UP.rotated(a * PI / 3.0) * 11.0
			draw_line(c - d, c + d, col, 1.8, true)
			for s: float in [-1.0, 1.0]:
				var tip: Vector2 = c + d * s
				var back: Vector2 = c + d * s * 0.6
				draw_line(back, tip.lerp(back, 0.4) + d.orthogonal().normalized() * 3.5, col, 1.4, true)
				draw_line(back, tip.lerp(back, 0.4) - d.orthogonal().normalized() * 3.5, col, 1.4, true)


## Silhouette à l'échelle, comme dans les fiches du livre : axe des hauteurs (0 à 30 m, plus si la plante dépasse)
## et axe de l'étalement ; hauteur et largeur = les plus grandes valeurs publiées (largeur absente : contour
## pointillé, à 0,6 fois la hauteur).
class _Silhouette:
	extends Control
	var h_m: float = 0.0
	var w_m: float = 0.0
	var w_known: bool = false
	var conifer: bool = false
	var low: bool = false

	func setup(facts: Array, category: String, _deciduous: bool) -> void:
		for e: Dictionary in facts:
			var q: String = String(e.get("quantity", ""))
			if q != "height_m" and q != "crown_width_m":
				continue
			var v: float = -1.0
			for k: Array in [["has_max", "max"], ["has_value", "value"], ["has_min", "min"]]:
				if bool(e.get(k[0], false)):
					v = float(e[k[1]])
					break
			if q == "height_m":
				h_m = maxf(h_m, v)
			else:
				w_m = maxf(w_m, v)
		w_known = w_m > 0.0
		if not w_known:
			w_m = h_m * 0.6
		conifer = category == "Résineux"
		low = h_m > 0.0 and h_m < 3.0
		custom_minimum_size = Vector2(0, 200 if h_m > 0.0 else 0)

	func caption() -> String:
		if h_m <= 0.0:
			return "Silhouette : aucune hauteur publiée."
		var t: String = "Silhouette : jusqu'à %s m de haut" % UiStyle.num(h_m, 0 if h_m >= 10.0 else 1)
		t += (", %s m d'étalement" % UiStyle.num(w_m, 0 if w_m >= 10.0 else 1)) if w_known else ", étalement non publié (pointillés)"
		return t + " — plus grandes valeurs publiées."

	func _draw() -> void:
		if h_m <= 0.0:
			return
		var ink: Color = UiStyle.P_INK
		var green: Color = Color(0.20, 0.58, 0.36)
		var top: float = 30.0 if h_m <= 30.0 else ceilf(h_m / 10.0) * 10.0
		if low:
			top = ceilf(h_m)
		var H: float = size.y - 26.0
		var scale: float = H / top
		var base: Vector2 = Vector2(70.0 + w_m * 0.5 * scale + 10.0, H + 6.0)
		var axis_x: float = base.x + w_m * 0.5 * scale + 30.0
		# Axes : hauteur à droite, étalement dessous, comme dans le livre.
		draw_line(Vector2(axis_x, base.y), Vector2(axis_x, base.y - top * scale), ink, 1.2)
		draw_line(Vector2(axis_x - 4, base.y - top * scale), Vector2(axis_x + 4, base.y - top * scale), ink, 1.2)
		var f: Font = UiStyle.font(400)
		draw_string(f, Vector2(axis_x + 6, base.y - top * scale + 4), "%s m" % UiStyle.num(top, 0), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ink)
		draw_string(f, Vector2(axis_x + 6, base.y + 4), "0", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ink)
		var wx0: float = base.x - w_m * 0.5 * scale
		draw_line(Vector2(wx0, base.y + 8), Vector2(axis_x, base.y + 8), ink, 1.2)
		draw_string(f, Vector2(wx0 - 2, base.y + 22), "%s m" % UiStyle.num(w_m, 0 if w_m >= 10.0 else 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ink)
		# Silhouette : tronc, puis cône (résineux) ou couronne arrondie.
		var h: float = h_m * scale
		var w: float = w_m * scale
		var trunk: float = h * (0.12 if conifer else 0.28)
		draw_rect(Rect2(base.x - maxf(2.0, w * 0.03), base.y - trunk, maxf(4.0, w * 0.06), trunk), green)
		var pts: PackedVector2Array = PackedVector2Array()
		if conifer:
			pts = PackedVector2Array([Vector2(base.x, base.y - h), Vector2(base.x + w * 0.5, base.y - trunk), Vector2(base.x - w * 0.5, base.y - trunk)])
		else:
			var cy: float = base.y - trunk - (h - trunk) * 0.5
			for a: int in 40:
				var t: float = TAU * a / 40.0
				pts.append(Vector2(base.x + cos(t) * w * 0.5, cy + sin(t) * (h - trunk) * 0.5))
		if w_known:
			draw_colored_polygon(pts, green)
		else:
			var closed: PackedVector2Array = pts.duplicate()
			closed.append(pts[0])
			for k: int in closed.size() - 1:
				if k % 2 == 0:
					draw_line(closed[k], closed[k + 1], green, 2.0, true)
