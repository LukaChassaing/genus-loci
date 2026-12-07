class_name AtelierScreen
extends Control
## L'atelier des serres (docs/jeu/seed_master.md §6.10-6.11) : on va de planche peinte en planche peinte. L'atelier
## mène aux jardins de Line (potager, serre, jardin de fleurs) et au domaine de Carl (verger, forêt) ; chaque zone
## y est un cadre cliquable qui ouvre sa fenêtre : la liste des plantes de la zone, un aperçu 3D vivant de la plante
## choisie (dessinée par le moteur), ses valeurs et ses actions, de quoi semer ou planter, et pour la serre ses
## réglages (chauffage, aération, humidité). La grainothèque et le simulateur gardent leur panneau latéral ; les
## demandes et le bilan s'écrivent sur leur planche ; le journal s'ouvre en fenêtre. Toute fenêtre floute la planche
## derrière elle.
##
## L'état de la partie vit dans l'autoload Game (`Game.atelier`), pour survivre à un passage en vue 3D.
## Crochets de test : DENDRO_ATELIER_SHOT=<png> (capture ; DENDRO_ATELIER_BILAN=1 : après une semaine),
## DENDRO_ATELIER_PANNEAU=<line|carl|zone:<id>|grainotheque|simulateur|demandes|journal> (y va après seize
## semaines), DENDRO_ATELIER_METEO=<graine> (nouvelle partie avec cette météo, sans lire la sauvegarde).

const ART_HUB: String = "atelier/atelier_serres"
const ART_STOCK: String = "atelier/grainotheque"
const ART_SIM: String = "atelier/simulateur"
const ART_REQUESTS: String = "atelier/demandes"
const ART_JOURNAL: String = "atelier/journal"
const ART_WEEK: String = "atelier/bilan"
## Zones des planches où le jeu écrit (coordonnées normalisées du tableau) : l'écran du simulateur, le tableau des
## demandes.
const SIM_SCREEN: Rect2 = Rect2(0.16, 0.22, 0.35, 0.45)
const BOARD: Rect2 = Rect2(0.10, 0.17, 0.44, 0.46)
## Points cliquables de la grainothèque : les bocaux et tiroirs (graines), les pots de la pépinière (plants).
const STOCK_POIS: Array = [
	{"id": "stock_graines", "etiquette": "Graines", "zone": [[0.04, 0.06], [0.50, 0.06], [0.50, 0.52], [0.39, 0.52], [0.39, 0.66], [0.04, 0.66]]},
	{"id": "stock_plants", "etiquette": "Plants de pépinière", "zone": [[0.40, 0.53], [0.61, 0.53], [0.61, 0.74], [0.40, 0.74]]},
]
## Points cliquables de l'atelier, en coordonnées normalisées du tableau.
const HUB_POIS: Array = [
	{"id": "line", "etiquette": "Les jardins de Line", "zone": [[0.01, 0.16], [0.36, 0.16], [0.36, 0.64], [0.01, 0.64]]},
	{"id": "grainotheque", "etiquette": "Grainothèque", "zone": [[0.40, 0.28], [0.53, 0.28], [0.53, 0.50], [0.40, 0.50]]},
	{"id": "simulateur", "etiquette": "Simulateur", "zone": [[0.54, 0.36], [0.70, 0.36], [0.70, 0.74], [0.54, 0.74]]},
	{"id": "carl", "etiquette": "Le domaine de Carl", "zone": [[0.71, 0.17], [0.99, 0.17], [0.99, 0.64], [0.71, 0.64]]},
	{"id": "laboratoire", "etiquette": "Laboratoire", "zone": [[0.01, 0.68], [0.45, 0.68], [0.45, 0.88], [0.01, 0.88]]},
]
const HERO_COLORS: Dictionary = {"Line": Color(0.62, 0.86, 0.52), "Carl": Color(0.98, 0.62, 0.58)}
const HERO_ROLE: Dictionary = {"Line": "Le potager, la serre, les fleurs", "Carl": "Le verger, la forêt"}
## Icône de chaque bouton de la barre du bas, et de chaque zone.
const BAR_ICONS: Dictionary = {"line": "planter", "carl": "fleur", "grainotheque": "semer", "simulateur": "temperature", "demandes": "reputation", "journal": "semaine", "genes": "vigueur", "carte": "credits"}
const ZONE_ICONS: Dictionary = {"potager": "recolter", "serre": "temperature", "fleurs": "fleur", "verger": "fruit", "foret": "vigueur"}
## Largeur du panneau latéral (part de l'écran).
const SIDE_FRAC: float = 0.25
## Le fond d'une fenêtre : la planche floutée et un peu assombrie.
const BLUR_SHADER: String = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float lod = 3.2;
void fragment() {
	vec3 c = textureLod(screen_tex, SCREEN_UV, lod).rgb;
	COLOR = vec4(mix(c, vec3(0.07, 0.10, 0.05), 0.38), 1.0);
}
"""
## Fondu peint des vignettes : couleurs un peu posterisées et réchauffées, pour s'asseoir dans la peinture.
const VIGNETTE_SHADER: String = """
shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 q = floor(c.rgb * 7.0 + 0.5) / 7.0;
	c.rgb = mix(c.rgb, q, 0.35);
	c.rgb *= vec3(1.14, 1.10, 0.96);
	COLOR = c * COLOR;
}
"""

var state: AtelierState
## Planche affichée : "atelier", "line", "carl", "grainotheque", "simulateur", "demandes", "journal", "bilan".
var place: String = "atelier"
var bg: TextureRect
var pois: PoiLayer
## Les cadres des zones, toujours visibles, sur les planches des domaines.
var markers: Control
var vignette: PlantVignette
var _vig_busy: bool = false
var _vig_mat: ShaderMaterial
var side: PanelContainer
var side_box: VBoxContainer
var top_label: Label
var time_labels: Dictionary = {}
var credit_label: Label
var rep_label: Label
var back_button: Button
var modal: Control
var modal_box: VBoxContainer
var modal_width: float = 900.0
var message: Label
## Couche des contenus posés sur la peinture (écran du simulateur, notes du tableau, bilan).
var scene_layer: Control
## Fenêtre de zone : la zone ouverte, la plante choisie, l'aperçu vivant.
var zone_open: String = ""
var zone_pick: int = -1
var live: PlantVignette
## Grainothèque : la famille choisie ("graines" / "plants") et l'espèce choisie.
var stock_group: String = "graines"
var stock_pick: String = ""
## Simulateur : plante choisie, horizon (jours), dernière projection.
var sim_pick: int = -1
var sim_days: int = 28
var sim_result: Dictionary = {}
var sim_tex_now: Texture2D
var sim_tex_future: Texture2D
## Planche d'où l'on vient (retour après le bilan) et dernier bilan.
var _before_week: String = "atelier"
var last_week: Dictionary = {}


func _ready() -> void:
	theme = UiStyle.make_theme(18)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var env_meteo: String = OS.get_environment("DENDRO_ATELIER_METEO")
	if env_meteo != "":
		Game.atelier = AtelierState.new_game(int(env_meteo))
	elif Game.atelier == null:
		Game.atelier = AtelierState.load_game()
		if Game.atelier == null:
			Game.atelier = AtelierState.new_game(randi() % 100000 + 1)
	state = Game.atelier
	_vig_mat = ShaderMaterial.new()
	var sh: Shader = Shader.new()
	sh.code = VIGNETTE_SHADER
	_vig_mat.shader = sh
	_build()
	resized.connect(_layout)
	go("atelier")
	var shot: String = OS.get_environment("DENDRO_ATELIER_SHOT")
	if shot != "":
		_shot(shot)


# --------------------------------------------- layout --------------------------------------------

func _build() -> void:
	var fallback: ColorRect = ColorRect.new()
	fallback.color = Color(0.22, 0.30, 0.22)
	fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fallback)
	bg = TextureRect.new()
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	vignette = PlantVignette.new()
	add_child(vignette)
	markers = Control.new()
	markers.name = "Atelier_Cadres"
	markers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	markers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(markers)
	pois = PoiLayer.new()
	pois.poi_clicked.connect(_on_poi)
	add_child(pois)
	scene_layer = Control.new()
	scene_layer.name = "Atelier_Scene"
	scene_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scene_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scene_layer)
	side = PanelContainer.new()
	side.name = "Atelier_Cote"
	side.add_theme_stylebox_override("panel", UiStyle.panel_box(0.93))
	add_child(side)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side.add_child(scroll)
	side_box = VBoxContainer.new()
	side_box.add_theme_constant_override("separation", 10)
	side_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(side_box)
	add_child(_top_bar())
	add_child(_bottom_bar())
	# La fenêtre : la planche floutée derrière, une carte au centre.
	modal = Control.new()
	modal.name = "Atelier_Modal"
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.visible = false
	add_child(modal)
	var blur: ColorRect = ColorRect.new()
	blur.name = "Atelier_Flou"
	blur.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bm: ShaderMaterial = ShaderMaterial.new()
	var bs: Shader = Shader.new()
	bs.code = BLUR_SHADER
	bm.shader = bs
	blur.material = bm
	modal.add_child(blur)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.add_child(center)
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiStyle.panel_box(0.95))
	center.add_child(card)
	var mscroll: ScrollContainer = ScrollContainer.new()
	mscroll.name = "Atelier_Scroll"
	mscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card.add_child(mscroll)
	modal_box = VBoxContainer.new()
	modal_box.add_theme_constant_override("separation", 8)
	modal_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mscroll.add_child(modal_box)


func _layout() -> void:
	var t: Texture2D = bg.texture
	var ar: float = 16.0 / 9.0 if t == null else float(t.get_width()) / float(t.get_height())
	var w: float = maxf(size.x, size.y * ar)
	var h: float = w / ar
	var r: Rect2 = Rect2((size - Vector2(w, h)) * 0.5, Vector2(w, h))
	bg.position = r.position
	bg.size = r.size
	pois.art_rect = r
	pois.queue_redraw()
	var sw: float = maxf(320.0, size.x * SIDE_FRAC)
	side.position = Vector2(size.x - sw - 24.0, 104.0)
	side.size = Vector2(sw, maxf(200.0, size.y - 104.0 - 92.0))
	var sc: ScrollContainer = side.get_child(0) as ScrollContainer
	sc.custom_minimum_size = side.size - Vector2(24, 24)
	_place_frames()
	if scene_layer != null:
		_place_scene()
	_fit_modal()


func _bar_panel() -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiStyle.panel_box(0.88))
	return p


func _top_bar() -> Control:
	var p: PanelContainer = _bar_panel()
	p.name = "Atelier_Haut"
	p.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	p.offset_left = 24
	p.offset_right = -24
	p.offset_top = 16
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 22)
	p.add_child(h)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_child(UiStyle.caps_label("L'atelier des serres · %s" % state.cfg.get("ville", "Clairsève"), 12))
	var wk: Array = AtelierIcons.value("semaine", "", 22, UiStyle.TITLE, 28)
	top_label = wk[1]
	v.add_child(wk[0])
	h.add_child(v)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(spacer)
	for hero: String in ["Line", "Carl"]:
		var hv: HBoxContainer = HBoxContainer.new()
		hv.add_theme_constant_override("separation", 6)
		hv.add_child(_portrait(hero, 34))
		var tv: Array = AtelierIcons.value("temps", "", 17, UiStyle.TEXT, 22)
		time_labels[hero] = tv[1]
		(tv[0] as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hv.add_child(tv[0])
		hv.tooltip_text = "Temps de %s cette semaine" % hero
		h.add_child(hv)
	var cv: Array = AtelierIcons.value("credits", "", 17, UiStyle.ACCENT)
	credit_label = cv[1]
	(cv[0] as Control).tooltip_text = "Crédits"
	h.add_child(cv[0])
	var rv: Array = AtelierIcons.value("reputation", "", 17, UiStyle.ACCENT)
	rep_label = rv[1]
	(rv[0] as Control).tooltip_text = "Réputation"
	h.add_child(rv[0])
	for c: Control in [cv[0], rv[0]]:
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var end: Button = UiStyle.button("Finir la semaine", 18, HORIZONTAL_ALIGNMENT_CENTER)
	end.name = "Atelier_FinSemaine"
	end.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	end.pressed.connect(_on_end_week)
	h.add_child(end)
	var menu: Button = UiStyle.button("Menu", 16, HORIZONTAL_ALIGNMENT_CENTER)
	menu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu.pressed.connect(func() -> void:
		state.save()
		Game.go_title())
	h.add_child(menu)
	return p


func _bottom_bar() -> Control:
	var p: PanelContainer = _bar_panel()
	p.name = "Atelier_Bas"
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_bottom = -16
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	back_button = UiStyle.button("◂ L'atelier", 15, HORIZONTAL_ALIGNMENT_CENTER)
	back_button.name = "Barre_atelier"
	back_button.pressed.connect(func() -> void: go("atelier"))
	h.add_child(back_button)
	# [id, libellé, actif] : les entrées « à venir » restent visibles mais inactives (comme le menu principal).
	for e: Array in [["line", "Line", true], ["carl", "Carl", true], ["grainotheque", "Grainothèque", true], ["simulateur", "Simulateur", true],
			["demandes", "Demandes", true], ["journal", "Journal", true], ["genes", "Gènes", false], ["carte", "Carte", false]]:
		var b: Button = UiStyle.button(e[1], 15, HORIZONTAL_ALIGNMENT_CENTER)
		b.name = "Barre_" + String(e[0])
		var ic: String = String(BAR_ICONS.get(String(e[0]), ""))
		if ic != "" and AtelierIcons.texture(ic) != null:
			b.icon = AtelierIcons.texture(ic)
			b.add_theme_constant_override("icon_max_width", 24)
		if bool(e[2]):
			b.pressed.connect(_on_poi.bind(String(e[0])))
		else:
			b.disabled = true
			b.tooltip_text = "À venir"
		h.add_child(b)
	return p


## Portrait de Line ou de Carl (les références du canon visuel, recadrées au visage).
func _portrait(hero: String, px: int) -> Control:
	var frame: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = HERO_COLORS.get(hero, UiStyle.LINE)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(int(px * 0.5))
	frame.add_theme_stylebox_override("panel", sb)
	var t: Texture2D = Game.load_art("atelier/portrait_" + hero.to_lower())
	if t == null:
		var l: Label = UiStyle.serif_label(hero.left(1), int(px * 0.5), HERO_COLORS.get(hero, UiStyle.TEXT))
		l.custom_minimum_size = Vector2(px, px)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		frame.add_child(l)
		return frame
	var r: TextureRect = TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.custom_minimum_size = Vector2(px, px)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(r)
	return frame


func _refresh() -> void:
	top_label.text = "Semaine %d · %s" % [state.week(), state.date_text()]
	for hero: String in time_labels.keys():
		(time_labels[hero] as Label).text = "%d/%d" % [state.time_left(hero), state.budget(hero)]
	credit_label.text = str(state.credits)
	rep_label.text = str(state.reputation)


# --------------------------------------------- planches ------------------------------------------

func _lieu(lieu: String) -> Dictionary:
	return (state.cfg.get("lieux", {}) as Dictionary).get(lieu, {})


func _domain(d: String) -> Dictionary:
	return (state.cfg.get("domaines", {}) as Dictionary).get(d, {})


## Va sur une planche : son tableau, ses points cliquables, son panneau.
func go(where: String) -> void:
	place = where
	modal.visible = false
	pois.enabled = true
	zone_open = ""
	var art: String = ART_HUB
	var list: Array = []
	match where:
		"atelier":
			list = HUB_POIS
		"line", "carl":
			var d: Dictionary = _domain(where)
			art = String(d.get("art", ART_HUB))
			var frames: Dictionary = d.get("cadres", {})
			for z: String in d.get("zones", []):
				list.append({"id": "zone_" + z, "etiquette": String(_lieu(z).get("titre", z)), "zone": frames.get(z, [[0.1, 0.3], [0.3, 0.3], [0.3, 0.7], [0.1, 0.7]])})
		"grainotheque":
			art = ART_STOCK
			list = STOCK_POIS
		"simulateur":
			art = ART_SIM
			if sim_pick < 0 or state.plant(sim_pick).is_empty() or bool(state.plant(sim_pick).get("retiree", false)):
				var lp: Array = state.live_plants()
				sim_pick = int(lp[0]["id"]) if not lp.is_empty() else -1
		"demandes":
			art = ART_REQUESTS
		"journal":
			art = ART_JOURNAL
		"bilan":
			art = ART_WEEK
	var tex: Texture2D = Game.load_art(art)
	bg.texture = tex if tex != null else Game.load_art(ART_HUB)
	pois.set_pois(list)
	back_button.visible = where != "atelier"
	side.visible = where in ["grainotheque", "simulateur"]
	_layout()
	_refresh()
	_fill_side()
	_place_scene()
	if where == "simulateur":
		_render_sim_screen()
	if where == "journal":
		_show_journal()


## Les cadres des zones sur la planche d'un domaine : un liseré et une étiquette (icône, nom, plantes / places).
func _place_frames() -> void:
	for c: Node in markers.get_children():
		markers.remove_child(c)
		c.queue_free()
	if place != "line" and place != "carl":
		return
	for poi: Dictionary in pois.pois:
		var z: String = String(poi["id"]).trim_prefix("zone_")
		var poly: PackedVector2Array = pois.polygon(poi)
		var r: Rect2 = Rect2(poly[0], Vector2.ZERO)
		for q: Vector2 in poly:
			r = r.expand(q)
		var frame: Panel = Panel.new()
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = Color(1.0, 0.95, 0.75, 0.06)
		sb.border_color = Color(0.98, 0.88, 0.55, 0.85)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(12)
		frame.add_theme_stylebox_override("panel", sb)
		frame.position = r.position + Vector2(6, 6)
		frame.size = r.size - Vector2(12, 12)
		markers.add_child(frame)
		var tag: PanelContainer = PanelContainer.new()
		tag.name = "Cadre_" + z
		tag.add_theme_stylebox_override("panel", UiStyle.panel_box(0.90))
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var info: Dictionary = _lieu(z)
		var n: int = state.live_plants(z).size()
		var v: Array = AtelierIcons.value(String(ZONE_ICONS.get(z, "planter")), "%s · %d/%d" % [info.get("titre", z), n, int(info.get("places", 0))], 17, UiStyle.TITLE, 26)
		tag.add_child(v[0])
		markers.add_child(tag)
		tag.reset_size()
		tag.position = Vector2(r.position.x + 16, r.position.y + 14)


func _clear_side() -> void:
	for c: Node in side_box.get_children():
		side_box.remove_child(c)
		c.queue_free()


func _side_text(s: String, size: int = 16, col: Color = UiStyle.TEXT, italic: bool = false) -> Label:
	var l: Label = UiStyle.serif_label(s, size, col, 400, italic)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(l)
	return l


func _fill_side() -> void:
	_clear_side()
	match place:
		"grainotheque":
			_fill_stock_side()
		"simulateur":
			_fill_sim_side()
	_place_frames()


## La zone où va une espèce (la première zone dont la catégorie l'accueille).
func _zone_for(sp: String) -> String:
	for z: String in (state.cfg.get("lieux", {}) as Dictionary).keys():
		if state.category(sp) in (_lieu(z).get("categories", []) as Array) and not state.is_greenhouse(z):
			return z
	return "potager"


func _fill_stock_side() -> void:
	var t: Label = UiStyle.serif_label("La grainothèque", 26, UiStyle.TITLE)
	side_box.add_child(t)
	_side_text("Clique les bocaux pour les graines, les pots pour les plants de pépinière. Récolter un fruit mûr rend des graines de la même plante.", 14, UiStyle.TEXT_DIM, true)
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	for g: Array in [["graines", "Graines", "semer"], ["plants", "Plants", "planter"]]:
		var b: Button = UiStyle.button(g[1], 15, HORIZONTAL_ALIGNMENT_CENTER)
		b.name = "Stock_" + String(g[0])
		b.icon = AtelierIcons.texture(String(g[2]))
		b.add_theme_constant_override("icon_max_width", 22)
		b.toggle_mode = true
		b.button_pressed = stock_group == String(g[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			stock_group = String(g[0])
			stock_pick = ""
			_fill_side())
		tabs.add_child(b)
	side_box.add_child(tabs)
	side_box.add_child(UiStyle.rule())
	var keys: Array = state.stock.keys()
	keys.sort()
	for sp: String in keys:
		var bed: bool = state.is_bed_species(sp)
		if (stock_group == "graines") != bed:
			continue
		var n: int = int(state.stock[sp])
		var b: Button = UiStyle.button("%s · %d" % [ContestEdition.common_name(sp), n], 16, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Graine_" + sp
		b.icon = AtelierIcons.texture("semer" if bed else "planter")
		b.add_theme_constant_override("icon_max_width", 22)
		b.disabled = n <= 0
		b.pressed.connect(func() -> void:
			stock_pick = sp
			_fill_side())
		side_box.add_child(b)
	if stock_pick == "":
		return
	side_box.add_child(UiStyle.rule())
	var zone: String = _zone_for(stock_pick)
	var card: VBoxContainer = VBoxContainer.new()
	card.name = "Graine_Carte"
	card.add_child(UiStyle.serif_label(ContestEdition.common_name(stock_pick), 22, UiStyle.ACCENT))
	card.add_child(UiStyle.serif_label(state.category(stock_pick), 14, UiStyle.TEXT_DIM, 400, true))
	var age: int = state.nursery_age(stock_pick)
	card.add_child(AtelierIcons.value("planter", "se sème le jour même" if age == 0 else "plant de %d an%s" % [age, "s" if age > 1 else ""], 15)[0])
	card.add_child(AtelierIcons.value(String(ZONE_ICONS.get(zone, "planter")), "pour %s" % String(_lieu(zone).get("titre", zone)).to_lower(), 15)[0])
	var go_b: Button = UiStyle.button("Aller semer" if state.is_bed_species(stock_pick) else "Aller planter", 16, HORIZONTAL_ALIGNMENT_CENTER)
	go_b.name = "Graine_Aller"
	go_b.disabled = state.places_left(zone) <= 0
	go_b.pressed.connect(func() -> void:
		go(String(_lieu(zone).get("domaine", "line")))
		open_zone(zone))
	card.add_child(go_b)
	side_box.add_child(card)


## Le simulateur, sur sa planche : choisir une plante, un horizon, projeter ; l'écran peint montre la plante
## aujourd'hui et, après projection, son avenir « médian ».
func _fill_sim_side() -> void:
	var t: Label = UiStyle.serif_label("Le simulateur", 26, UiStyle.TITLE)
	side_box.add_child(t)
	_side_text("Il fait pousser une copie de la plante sous huit météos possibles. Il ne connaît pas la vraie.", 14, UiStyle.TEXT_DIM, true)
	side_box.add_child(UiStyle.rule())
	var live: Array = state.live_plants()
	if live.is_empty():
		_side_text("Aucune plante à projeter.")
		return
	for p: Dictionary in live:
		var id: int = int(p["id"])
		var b: Button = UiStyle.button(ContestEdition.common_name(String(p["espece"])), 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Sim_Plante_%d" % id
		b.icon = AtelierIcons.texture(String(ZONE_ICONS.get(String(p["lieu"]), "planter")))
		b.add_theme_constant_override("icon_max_width", 20)
		b.toggle_mode = true
		b.button_pressed = id == sim_pick
		b.pressed.connect(func() -> void:
			sim_pick = id
			sim_result = {}
			_fill_side()
			_render_sim_screen())
		side_box.add_child(b)
	side_box.add_child(UiStyle.rule())
	var sl: HSlider = HSlider.new()
	sl.name = "Sim_Jours"
	sl.min_value = 7
	sl.max_value = 182
	sl.step = 7
	sl.value = sim_days
	var lab: Array = AtelierIcons.value("semaine", "Jusqu'au %s" % state.date_text(state.day + sim_days), 16)
	sl.value_changed.connect(func(x: float) -> void:
		sim_days = int(x)
		(lab[1] as Label).text = "Jusqu'au %s" % state.date_text(state.day + sim_days))
	side_box.add_child(sl)
	side_box.add_child(lab[0])
	var proj: Button = UiStyle.button("Projeter", 16, HORIZONTAL_ALIGNMENT_CENTER)
	proj.name = "Sim_Projeter"
	proj.icon = AtelierIcons.texture("temperature")
	proj.add_theme_constant_override("icon_max_width", 22)
	proj.pressed.connect(func() -> void:
		sim_result = state.forecast(sim_pick, state.day + sim_days)
		sim_result["date"] = state.date_text(state.day + sim_days)
		_fill_side()
		_render_sim_screen())
	side_box.add_child(proj)
	if not sim_result.is_empty():
		var out: Label = _side_text(String(sim_result["texte"]), 16, UiStyle.ACCENT)
		out.name = "Sim_Resultat"
	var view: Button = UiStyle.button("Voir en 3D", 15, HORIZONTAL_ALIGNMENT_CENTER)
	view.name = "Sim_3D"
	view.pressed.connect(func() -> void:
		var copy: TreeSim = state.copy_for_view(sim_pick)
		if copy != null:
			state.save()
			Game.open_plant_view(copy, "res://atelier.tscn"))
	side_box.add_child(view)
	_side_text("La vue 3D montre une copie : ce qu'on y fait ne change pas la plante de l'atelier.", 13, UiStyle.TEXT_DIM, true)


## Dessine sur l'écran du simulateur la plante d'aujourd'hui et, s'il y en a une, sa projection médiane.
## Dessine sur l'écran du simulateur la plante d'aujourd'hui et, s'il y en a une, sa projection médiane.
func _render_sim_screen() -> void:
	sim_tex_now = null
	sim_tex_future = null
	_place_scene()
	var sim: TreeSim = state.sims.get(sim_pick)
	if sim == null:
		return
	while _vig_busy:
		await get_tree().process_frame
	_vig_busy = true
	var p: Dictionary = state.plant(sim_pick)
	var ar: float = 2.0 if bool(p["lit"]) else 0.85
	sim_tex_now = await vignette.render(sim, ar)
	var med: TreeSim = sim_result.get("median") as TreeSim
	if med != null:
		sim_tex_future = await vignette.render(med, ar)
	_vig_busy = false
	if place == "simulateur":
		_place_scene()


func _art_rect(r: Rect2) -> Rect2:
	var a: Vector2 = pois.to_px([r.position.x, r.position.y])
	var b: Vector2 = pois.to_px([r.end.x, r.end.y])
	return Rect2(a, b - a)


## Une note de papier (encre sombre sur papier crème) pour le tableau des demandes et le carnet.
func _paper(alpha: float = 0.96) -> PanelContainer:
	var pc: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.98, 0.95, 0.86, alpha)
	sb.border_color = Color(0.80, 0.70, 0.50)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.shadow_color = Color(0, 0, 0, 0.18)
	sb.shadow_size = 4
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	pc.add_theme_stylebox_override("panel", sb)
	return pc


## Ce que le jeu pose sur la peinture de la planche courante.
func _place_scene() -> void:
	for c: Node in scene_layer.get_children():
		scene_layer.remove_child(c)
		c.queue_free()
	match place:
		"simulateur":
			_scene_sim()
		"demandes":
			_scene_requests()
		"bilan":
			_scene_week()


func _scene_sim() -> void:
	var r: Rect2 = _art_rect(SIM_SCREEN)
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Sim_Ecran"
	row.position = r.position
	row.size = r.size
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene_layer.add_child(row)
	var glow: Color = Color(0.12, 0.30, 0.16)
	for e: Array in [[sim_tex_now, "Aujourd'hui, %s" % state.date_text()], [sim_tex_future, ("Le %s (avenir médian)" % String(sim_result.get("date", ""))) if not sim_result.is_empty() else ""]]:
		var v: VBoxContainer = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tr: TextureRect = TextureRect.new()
		tr.texture = e[0]
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tr.material = _vig_mat
		v.add_child(tr)
		var l: Label = UiStyle.serif_label(String(e[1]), 15, glow, 600)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		row.add_child(v)


func _scene_requests() -> void:
	var r: Rect2 = _art_rect(BOARD)
	var grid: GridContainer = GridContainer.new()
	grid.name = "Demandes_Tableau"
	grid.columns = 2 if r.size.x < 900 else 3
	grid.position = r.position
	grid.size = r.size
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	scene_layer.add_child(grid)
	var ink: Color = Color(0.20, 0.16, 0.10)
	for q: Dictionary in state.requests():
		var note: PanelContainer = _paper()
		note.custom_minimum_size = Vector2(r.size.x / grid.columns - 16, 0)
		var v: VBoxContainer = VBoxContainer.new()
		v.add_theme_constant_override("separation", 6)
		note.add_child(v)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.add_child(_portrait(String(q["heros"]), 40))
		var st: String = String(q["etat"])
		var stl: Label = UiStyle.serif_label(st, 14, Color(0.25, 0.45, 0.20) if st == "accomplie" else (Color(0.55, 0.30, 0.20) if st == "manquée" else ink), 600, true)
		stl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(stl)
		v.add_child(h)
		var l: Label = UiStyle.serif_label(String(q["texte"]), 15, ink)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
		var rew: Dictionary = q.get("recompense", {})
		var rw: HBoxContainer = HBoxContainer.new()
		rw.add_theme_constant_override("separation", 14)
		rw.add_child(AtelierIcons.value("credits", "+%d" % int(rew.get("credits", 0)), 14, ink, 20)[0])
		rw.add_child(AtelierIcons.value("reputation", "+%d" % int(rew.get("reputation", 0)), 14, ink, 20)[0])
		v.add_child(rw)
		grid.add_child(note)


func _scene_week() -> void:
	var b: Dictionary = last_week
	if b.is_empty():
		return
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiStyle.panel_box(0.92))
	card.name = "Bilan_Carte"
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.custom_minimum_size = Vector2(minf(620.0, size.x - 120.0), 0)
	card.add_child(v)
	v.add_child(UiStyle.caps_label("Fin de la semaine", 13))
	v.add_child(UiStyle.serif_label(String(b["titre"]), 28, UiStyle.TITLE))
	v.add_child(UiStyle.rule())
	if float(b["tmin"]) != INF:
		v.add_child(AtelierIcons.value("temperature", "Températures moyennes du jour : de %s à %s °C" % [UiStyle.num(float(b["tmin"]), 1), UiStyle.num(float(b["tmax"]), 1)], 15, UiStyle.TEXT_DIM)[0])
	if (b["lignes"] as Array).is_empty():
		v.add_child(UiStyle.serif_label("Rien de notable dans les serres ni au verger.", 16))
	for l: String in b["lignes"]:
		v.add_child(AtelierIcons.value(_line_icon(l), l, 16)[0])
	for q: String in b["demandes"]:
		var row: Array = AtelierIcons.value("reputation", q, 16, UiStyle.ACCENT)
		(row[1] as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		(row[1] as Label).custom_minimum_size = Vector2(v.custom_minimum_size.x - 40, 0)
		v.add_child(row[0])
	var c: Button = UiStyle.button("Continuer", 16, HORIZONTAL_ALIGNMENT_CENTER)
	c.name = "Bilan_Continuer"
	c.pressed.connect(func() -> void: go(_before_week if _before_week != "bilan" else "atelier"))
	v.add_child(c)
	scene_layer.add_child(card)
	card.reset_size()
	card.position = (size - card.size) * 0.5


# ------------------------------------------ fenêtre de zone ---------------------------------------

## Ouvre la fenêtre d'une zone (potager, serre, jardin de fleurs, verger, forêt).
func open_zone(z: String) -> void:
	if zone_open != z:
		zone_pick = -1
	zone_open = z
	var lp: Array = state.live_plants(z)
	if zone_pick < 0 or state.plant(zone_pick).is_empty() or bool(state.plant(zone_pick).get("retiree", false)) or String(state.plant(zone_pick)["lieu"]) != z:
		zone_pick = int(lp[0]["id"]) if not lp.is_empty() else -1
	var info: Dictionary = _lieu(z)
	var hero: String = String(info.get("heros", ""))
	modal_width = 1120.0
	_open(String(info.get("titre", z)), hero)
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Zone_" + z
	row.add_theme_constant_override("separation", 18)
	modal_box.add_child(row)
	# Colonne de gauche : les plantes de la zone, semer ou planter, la serre.
	var left: VBoxContainer = VBoxContainer.new()
	left.custom_minimum_size = Vector2(340, 0)
	left.add_theme_constant_override("separation", 8)
	row.add_child(left)
	left.add_child(AtelierIcons.value("temps", "%s : %d/%d cette semaine" % [hero, state.time_left(hero), state.budget(hero)], 15)[0])
	left.add_child(AtelierIcons.value(String(ZONE_ICONS.get(z, "planter")), "%d plante%s, %d place%s libre%s" % [lp.size(), "s" if lp.size() > 1 else "", state.places_left(z), "s" if state.places_left(z) > 1 else "", "s" if state.places_left(z) > 1 else ""], 15)[0])
	left.add_child(message)
	for p: Dictionary in lp:
		var id: int = int(p["id"])
		var st: Dictionary = state.status(id)
		var m: Dictionary = st["mesures"]
		var icon: String = "recolter" if int(m.get("murs", 0)) > 0 else ("fleur" if float(m.get("floraison", 0.0)) >= 0.05 else "planter")
		var b: Button = UiStyle.button(ContestEdition.common_name(String(p["espece"])), 16, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Zone_Plante_%d" % id
		b.icon = AtelierIcons.texture(icon)
		b.add_theme_constant_override("icon_max_width", 22)
		b.toggle_mode = true
		b.button_pressed = id == zone_pick
		b.tooltip_text = String(st["texte"])
		b.pressed.connect(func() -> void:
			zone_pick = id
			open_zone(z))
		left.add_child(b)
	var choices: Array = state.plantable(z)
	left.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	if state.places_left(z) <= 0:
		left.add_child(UiStyle.serif_label("Plus de place dans %s." % String(info.get("titre", z)).to_lower(), 14, UiStyle.TEXT_DIM, 400, true))
	elif choices.is_empty():
		left.add_child(UiStyle.serif_label("La grainothèque n'a rien à mettre ici.", 14, UiStyle.TEXT_DIM, 400, true))
	else:
		var ob: OptionButton = OptionButton.new()
		ob.name = "Semer_Choix"
		for sp: String in choices:
			ob.add_item("%s (%d)" % [ContestEdition.common_name(sp), int(state.stock[sp])])
		left.add_child(ob)
		var sb: Button = UiStyle.button("Semer / planter · %d" % state.cost("semer"), 16, HORIZONTAL_ALIGNMENT_CENTER)
		sb.name = "Semer_" + z
		sb.icon = AtelierIcons.texture("semer")
		sb.add_theme_constant_override("icon_max_width", 22)
		sb.pressed.connect(func() -> void:
			var err: String = state.sow(z, String(choices[ob.selected]))
			if err == "":
				zone_pick = int(state.live_plants(z)[-1]["id"])
			_after_zone(err))
		left.add_child(sb)
	if state.is_greenhouse(z):
		left.add_child(UiStyle.rule(UiStyle.LINE_DIM))
		_serre_controls(left)
	# Colonne de droite : la plante choisie.
	var right: VBoxContainer = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	row.add_child(right)
	var p: Dictionary = state.plant(zone_pick)
	if p.is_empty():
		var l: Label = UiStyle.serif_label("Aucune plante ici pour l'instant. Sème ou plante depuis la grainothèque.", 16, UiStyle.TEXT_DIM, 400, true)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		right.add_child(l)
		return
	_plant_card(right, p, hero)


## L'aperçu vivant, les valeurs et les actions d'une plante.
func _plant_card(box: VBoxContainer, p: Dictionary, hero: String) -> void:
	var id: int = int(p["id"])
	var sim: TreeSim = state.sims.get(id)
	var holder: PanelContainer = PanelContainer.new()
	var hsb: StyleBoxFlat = StyleBoxFlat.new()
	hsb.bg_color = Color(0.93, 0.95, 0.88, 0.16)
	hsb.set_corner_radius_all(10)
	holder.add_theme_stylebox_override("panel", hsb)
	box.add_child(holder)
	var svc: SubViewportContainer = SubViewportContainer.new()
	svc.name = "Apercu_3D"
	svc.stretch = true
	svc.custom_minimum_size = Vector2(600, 330)
	svc.tooltip_text = "Glisse pour tourner autour de la plante"
	holder.add_child(svc)
	live = PlantVignette.new()
	svc.add_child(live)
	if sim != null:
		live.show_live(sim)
	svc.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseMotion and ((e as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			live.spinning = false
			live.turn(-(e as InputEventMouseMotion).relative.x * 0.01))
	box.add_child(UiStyle.serif_label(ContestEdition.common_name(String(p["espece"])), 24, UiStyle.ACCENT))
	var since: String = "planche semée le %s" % state.date_text(int(p["debut"])) if bool(p["lit"]) else "arrivée le %s (%d an%s à l'arrivée)" % [state.date_text(int(p["debut"])), int(p["age"]), "s" if int(p["age"]) > 1 else ""]
	box.add_child(UiStyle.serif_label("%s · %s" % [state.category(String(p["espece"])), since], 14, UiStyle.TEXT_DIM, 400, true))
	var st: Dictionary = state.status(id)
	var m: Dictionary = st["mesures"]
	var vals: HFlowContainer = HFlowContainer.new()
	vals.add_theme_constant_override("h_separation", 22)
	var h_m: float = float(sim.get_bed_info().get("height_m", 0.0)) if bool(p["lit"]) else sim.get_height_m()
	vals.add_child(AtelierIcons.value("planter", "%s m" % UiStyle.num(h_m, 2), 16)[0])
	if bool(p["lit"]):
		vals.add_child(AtelierIcons.value("fruit", "%d mûrs sur %d" % [int(m.get("murs", 0)), int(m.get("total", 0))], 16)[0])
		vals.add_child(AtelierIcons.value("temperature", "%s °C aujourd'hui" % UiStyle.num(sim.get_temperature_c(), 1), 16)[0])
	else:
		vals.add_child(AtelierIcons.value("fleur", "floraison %d %%" % int(round(100.0 * float(m.get("floraison", 0.0)))), 16)[0])
		vals.add_child(AtelierIcons.value("vigueur", "réserves %d %%" % int(round(100.0 * float(m.get("vigueur", 0.0)))), 16)[0])
	box.add_child(vals)
	var s: Label = UiStyle.serif_label(String(st["texte"]), 14, UiStyle.TEXT_DIM, 400, true)
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(s)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for a: Array in state.actions_for(p):
		var act: String = String(a[0])
		var b: Button = UiStyle.button("%s · %d" % [a[1], state.cost(act)], 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Action_%d_%s" % [id, act]
		b.icon = AtelierIcons.texture(act)
		b.add_theme_constant_override("icon_max_width", 22)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = state.time_left(hero) < state.cost(act)
		b.tooltip_text = "Coûte %d unité%s du temps de %s" % [state.cost(act), "s" if state.cost(act) > 1 else "", hero]
		b.pressed.connect(func() -> void: _after_zone(state.act(id, act)))
		grid.add_child(b)
	var proj: Button = UiStyle.button("Projeter", 15, HORIZONTAL_ALIGNMENT_LEFT)
	proj.icon = AtelierIcons.texture("temperature")
	proj.add_theme_constant_override("icon_max_width", 22)
	proj.pressed.connect(func() -> void:
		sim_pick = id
		sim_result = {}
		go("simulateur"))
	grid.add_child(proj)
	var view: Button = UiStyle.button("Voir en 3D", 15, HORIZONTAL_ALIGNMENT_LEFT)
	view.name = "Zone_3D"
	view.pressed.connect(func() -> void:
		var copy: TreeSim = state.copy_for_view(id)
		if copy != null:
			state.save()
			Game.open_plant_view(copy, "res://atelier.tscn"))
	grid.add_child(view)
	box.add_child(grid)


## Les commandes de la serre : chauffage (plancher), aération (plafond), humidité de l'air.
func _serre_controls(box: VBoxContainer) -> void:
	var cur: Dictionary = state.serre_at(state.day)
	box.add_child(UiStyle.caps_label("Réglages de la serre", 13, UiStyle.ACCENT))
	var vals: Dictionary = {"chauffage": float(cur["chauffage"]), "aeration": float(cur["aeration"]), "humidite": float(cur["humidite"])}
	for c: Array in [["chauffage", "Chauffage : jamais sous %s °C", 0.0, 25.0, 1.0, 1.0], ["aeration", "Aération : jamais au-dessus de %s °C", 15.0, 40.0, 1.0, 1.0], ["humidite", "Humidité de l'air : %s %%", 0.2, 0.95, 0.05, 100.0]]:
		var key: String = String(c[0])
		var lab: Array = AtelierIcons.value("temperature" if key != "humidite" else "arroser", String(c[1]) % UiStyle.num(float(vals[key]) * float(c[5]), 0), 15)
		box.add_child(lab[0])
		var sl: HSlider = HSlider.new()
		sl.name = "Serre_" + key
		sl.min_value = float(c[2])
		sl.max_value = float(c[3])
		sl.step = float(c[4])
		sl.value = float(vals[key])
		sl.value_changed.connect(func(x: float) -> void:
			vals[key] = x
			(lab[1] as Label).text = String(c[1]) % UiStyle.num(x * float(c[5]), 0))
		box.add_child(sl)
	var apply: Button = UiStyle.button("Régler la serre", 15, HORIZONTAL_ALIGNMENT_CENTER)
	apply.name = "Serre_Regler"
	apply.pressed.connect(func() -> void:
		state.set_serre(float(vals["chauffage"]), float(vals["aeration"]), float(vals["humidite"]))
		_after_zone(""))
	box.add_child(apply)
	var note: Label = UiStyle.serif_label("Il ne pleut pas sous le verre : arrose les planches.", 13, UiStyle.TEXT_DIM, 400, true)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(note)


func _after_zone(err: String) -> void:
	state.save()
	_refresh()
	_place_frames()
	var z: String = zone_open
	open_zone(z)
	if message != null:
		message.text = err


## Le journal : la planche du carnet en fond, et une fenêtre (sur fond flouté) avec les entrées, les plus récentes
## en haut.
func _show_journal() -> void:
	modal_width = 760.0
	_open("Le journal de l'atelier")
	var lines: Array = state.journal.duplicate()
	lines.reverse()
	var v: VBoxContainer = VBoxContainer.new()
	v.name = "Journal_Pages"
	v.add_theme_constant_override("separation", 6)
	modal_box.add_child(v)
	for l: String in lines:
		var row: Array = AtelierIcons.value(_line_icon(l), l, 15, UiStyle.TEXT, 22)
		(row[1] as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		(row[1] as Label).custom_minimum_size = Vector2(modal_width - 80.0, 0)
		v.add_child(row[0])


# --------------------------------------------- fenêtres ------------------------------------------

func _fit_modal_later() -> void:
	# La taille minimale du contenu n'est recalculée qu'à l'image suivante.
	await get_tree().process_frame
	_fit_modal()


## La fenêtre prend la hauteur de son contenu, sans dépasser l'écran (au-delà, elle défile).
func _fit_modal() -> void:
	var scroll: ScrollContainer = modal.find_child("Atelier_Scroll", true, false) as ScrollContainer
	if scroll != null:
		var h: float = modal_box.get_combined_minimum_size().y
		scroll.custom_minimum_size = Vector2(minf(modal_width, size.x - 80.0), clampf(h, 120.0, maxf(240.0, size.y - 120.0)))


func _open(title: String, hero: String = "") -> void:
	for c: Node in modal_box.get_children():
		modal_box.remove_child(c)
		c.queue_free()
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	if hero != "":
		head.add_child(_portrait(hero, 64))
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if hero != "":
		v.add_child(UiStyle.caps_label("Aide %s" % hero, 13, HERO_COLORS.get(hero, UiStyle.ACCENT)))
	var t: Label = UiStyle.serif_label(title, 28, UiStyle.TITLE)
	t.name = "Modal_Titre"
	v.add_child(t)
	head.add_child(v)
	var close: Button = UiStyle.button("Fermer", 15, HORIZONTAL_ALIGNMENT_CENTER)
	close.name = "Modal_Fermer"
	close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(_close)
	head.add_child(close)
	modal_box.add_child(head)
	modal_box.add_child(UiStyle.rule())
	message = UiStyle.serif_label("", 15, UiStyle.URGENT, 400, true)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal.visible = true
	pois.enabled = false
	_fit_modal()
	_fit_modal_later()


func _close() -> void:
	modal.visible = false
	modal_width = 900.0
	pois.enabled = true
	zone_open = ""
	live = null
	_refresh()
	_fill_side()


func _text(s: String, size: int = 16, col: Color = UiStyle.TEXT, italic: bool = false) -> Label:
	var l: Label = UiStyle.serif_label(s, size, col, 400, italic)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal_box.add_child(l)
	return l


func _on_poi(id: String) -> void:
	if id.begins_with("zone_"):
		open_zone(id.trim_prefix("zone_"))
		return
	if id.begins_with("stock_"):
		stock_group = id.trim_prefix("stock_")
		stock_pick = ""
		_fill_side()
		return
	match id:
		"line", "carl", "grainotheque", "simulateur", "demandes", "journal":
			go(id)
		"laboratoire":
			modal_width = 760.0
			_open("Le laboratoire")
			_text("Les croisements, les études et les modifications génétiques arriveront ici (jalon M6 du moteur). À venir.", 16, UiStyle.TEXT_DIM, true)


# --------------------------------------------- semaine -------------------------------------------

func _on_end_week() -> void:
	var left: Array = []
	for hero: String in ["Line", "Carl"]:
		if state.time_left(hero) > 0:
			left.append("%s (%d)" % [hero, state.time_left(hero)])
	if left.is_empty():
		_do_end_week()
		return
	modal_width = 700.0
	_open("Finir la semaine ?")
	_text("Il reste du temps à %s. Il sera perdu." % " et ".join(left))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var back: Button = UiStyle.button("Revenir", 16, HORIZONTAL_ALIGNMENT_CENTER)
	back.pressed.connect(_close)
	h.add_child(back)
	var go_b: Button = UiStyle.button("Finir la semaine", 16, HORIZONTAL_ALIGNMENT_CENTER)
	go_b.name = "Confirmer_FinSemaine"
	go_b.pressed.connect(_do_end_week)
	h.add_child(go_b)
	modal_box.add_child(h)


func _do_end_week() -> void:
	modal.visible = false
	pois.enabled = true
	last_week = state.end_week()
	state.save()
	if place != "bilan":
		_before_week = place
	go("bilan")


## Icône d'une ligne du bilan, d'après ce qu'elle raconte.
static func _line_icon(l: String) -> String:
	if l.contains("gel"):
		return "gel"
	if l.contains("mûrs"):
		return "fruit"
	if l.contains("fleur"):
		return "fleur"
	if l.contains("levé"):
		return "planter"
	if l.contains("branches") or l.contains("morte"):
		return "vigueur"
	return "semaine"


func _shot(path: String) -> void:
	for i: int in 4:
		await get_tree().process_frame
	if OS.get_environment("DENDRO_ATELIER_BILAN") == "1":
		state.sow("potager", "solanum_lycopersicum")
		state.sow("fleurs", "salvia_officinalis")
		for w: int in 9:
			state.end_week()
		_do_end_week()
	var panel: String = OS.get_environment("DENDRO_ATELIER_PANNEAU")
	if panel != "":
		state.sow("potager", "solanum_lycopersicum")
		state.sow("fleurs", "salvia_officinalis")
		state.sow("potager", "lactuca_sativa")
		state.sow("serre", "phaseolus_vulgaris")
		state.sow("verger", "prunus_domestica")
		state.sow("foret", "quercus_robur")
		for w: int in 16:
			state.end_week()
		_refresh()
		if panel.begins_with("zone:"):
			var z: String = panel.trim_prefix("zone:")
			go(String(_lieu(z).get("domaine", "line")))
			open_zone(z)
		else:
			_on_poi(panel)
		if panel == "simulateur":
			sim_pick = int(state.live_plants("potager")[0]["id"])
			sim_result = state.forecast(sim_pick, state.day + 42)
			sim_result["date"] = state.date_text(state.day + 42)
			_fill_side()
			_render_sim_screen()
		for i: int in 120:
			await get_tree().process_frame
			if not _vig_busy and i > 20:
				break
	if OS.get_environment("DENDRO_ATELIER_3D") == "1":
		# Ouvre la copie 3D du premier arbre du verger ; la scène 3D fait sa propre capture (DENDRO_SHOT).
		for w: int in 10:
			state.end_week()
		Game.open_plant_view(state.copy_for_view(int(state.live_plants("verger")[0]["id"])), "res://atelier.tscn")
		return
	for i: int in 8:
		await get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		var img: Image = get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		print("[atelier] capture %d -> %s" % [img.save_png(path), path])
	get_tree().quit()
