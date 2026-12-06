class_name AtelierScreen
extends Control
## L'atelier des serres (docs/jeu/seed_master.md §6.10-6.11) : on va de planche peinte en planche peinte (l'atelier,
## les serres de Line, le verger de Carl, la grainothèque). Chaque planche a ses points cliquables (PoiLayer, hérité
## du récit) : dans l'atelier, les lieux ; dans les serres et le verger, les emplacements des plantes. Un panneau
## latéral, avec le portrait du héros concerné, montre la plante choisie et ses actions. Les valeurs portent des
## icônes (AtelierIcons). Le simulateur, les demandes, le journal et le bilan de la semaine restent des fenêtres.
##
## L'état de la partie vit dans l'autoload Game (`Game.atelier`), pour survivre à un passage en vue 3D.
## Crochets de test : DENDRO_ATELIER_SHOT=<png> (capture ; DENDRO_ATELIER_BILAN=1 : après une semaine),
## DENDRO_ATELIER_PANNEAU=<serres|verger|grainotheque|simulateur…> (y va après dix semaines),
## DENDRO_ATELIER_METEO=<graine> (nouvelle partie avec cette météo, sans lire la sauvegarde).

const ART_HUB: String = "atelier/atelier_serres"
const ART_STOCK: String = "atelier/grainotheque"
const ART_SIM: String = "atelier/simulateur"
const ART_REQUESTS: String = "atelier/demandes"
const ART_JOURNAL: String = "atelier/journal"
const ART_WEEK: String = "atelier/bilan"
## Zones des planches où le jeu écrit (coordonnées normalisées du tableau) : l'écran du simulateur, le tableau des
## demandes, les pages du carnet, la carte du bilan.
const SIM_SCREEN: Rect2 = Rect2(0.16, 0.22, 0.35, 0.45)
const BOARD: Rect2 = Rect2(0.10, 0.17, 0.44, 0.46)
const NOTEBOOK_LEFT: Rect2 = Rect2(0.14, 0.47, 0.22, 0.29)
const NOTEBOOK_RIGHT: Rect2 = Rect2(0.385, 0.44, 0.20, 0.25)
## Inclinaison du carnet peint (radians).
const NOTEBOOK_TILT: float = -0.12
## Points cliquables de la grainothèque : les bocaux et tiroirs (graines), les pots de la pépinière (plants).
const STOCK_POIS: Array = [
	{"id": "stock_graines", "etiquette": "Graines", "zone": [[0.04, 0.06], [0.50, 0.06], [0.50, 0.52], [0.39, 0.52], [0.39, 0.66], [0.04, 0.66]]},
	{"id": "stock_plants", "etiquette": "Plants de pépinière", "zone": [[0.40, 0.53], [0.61, 0.53], [0.61, 0.74], [0.40, 0.74]]},
]
## Points cliquables de l'atelier, en coordonnées normalisées du tableau.
const HUB_POIS: Array = [
	{"id": "serres", "etiquette": "Serres de Line", "zone": [[0.01, 0.16], [0.36, 0.16], [0.36, 0.64], [0.01, 0.64]]},
	{"id": "grainotheque", "etiquette": "Grainothèque", "zone": [[0.40, 0.28], [0.53, 0.28], [0.53, 0.50], [0.40, 0.50]]},
	{"id": "simulateur", "etiquette": "Simulateur", "zone": [[0.54, 0.36], [0.70, 0.36], [0.70, 0.74], [0.54, 0.74]]},
	{"id": "verger", "etiquette": "Verger de Carl", "zone": [[0.71, 0.17], [0.99, 0.17], [0.99, 0.64], [0.71, 0.64]]},
	{"id": "laboratoire", "etiquette": "Laboratoire", "zone": [[0.01, 0.68], [0.45, 0.68], [0.45, 0.88], [0.01, 0.88]]},
]
const HERO_COLORS: Dictionary = {"Line": Color(0.62, 0.86, 0.52), "Carl": Color(0.98, 0.62, 0.58)}
const HERO_ROLE: Dictionary = {"Line": "Le potager, les fleurs, les plantes", "Carl": "Les arbres, les fruitiers"}
## Icône de chaque bouton de la barre du bas.
const BAR_ICONS: Dictionary = {"serres": "planter", "verger": "fleur", "grainotheque": "semer", "simulateur": "temperature", "demandes": "reputation", "journal": "semaine", "genes": "vigueur", "carte": "credits"}
## Largeur du panneau latéral (part de l'écran).
const SIDE_FRAC: float = 0.25

var state: AtelierState
## Planche affichée : "atelier", "serres", "verger" ou "grainotheque".
var place: String = "atelier"
## Emplacement choisi dans les serres ou le verger (-1 : aucun).
var selected: int = -1
var bg: TextureRect
var pois: PoiLayer
var markers: Control
## Les vraies plantes, dessinées par le moteur, posées sur la peinture vide (PlantVignette).
var plants_layer: Control
var vignette: PlantVignette
## id de plante -> {cle, tex} : la vignette en cache et l'état qui l'a produite.
var _vig: Dictionary = {}
var _vig_busy: bool = false
var side: PanelContainer
var side_box: VBoxContainer
var top_label: Label
var time_labels: Dictionary = {}
var credit_label: Label
var rep_label: Label
var back_button: Button
var modal: PanelContainer
var modal_box: VBoxContainer
var message: Label
var _sim_choice: Array = []
## Couche des contenus posés sur la peinture (écran du simulateur, notes du tableau, pages du carnet, bilan).
var scene_layer: Control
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
	plants_layer = Control.new()
	plants_layer.name = "Atelier_Plantes"
	plants_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plants_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plants_layer)
	pois = PoiLayer.new()
	pois.poi_clicked.connect(_on_poi)
	add_child(pois)
	scene_layer = Control.new()
	scene_layer.name = "Atelier_Scene"
	scene_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scene_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scene_layer)
	markers = Control.new()
	markers.name = "Atelier_Reperes"
	markers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	markers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(markers)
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
	modal = PanelContainer.new()
	modal.name = "Atelier_Modal"
	var veil: StyleBoxFlat = StyleBoxFlat.new()
	veil.bg_color = UiStyle.VEIL
	modal.add_theme_stylebox_override("panel", veil)
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.visible = false
	add_child(modal)
	var center: CenterContainer = CenterContainer.new()
	modal.add_child(center)
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiStyle.panel_box(0.97))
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
	if plants_layer != null:
		_place_plants()
	var sw: float = maxf(320.0, size.x * SIDE_FRAC)
	side.position = Vector2(size.x - sw - 24.0, 104.0)
	side.size = Vector2(sw, maxf(200.0, size.y - 104.0 - 92.0))
	var sc: ScrollContainer = side.get_child(0) as ScrollContainer
	sc.custom_minimum_size = side.size - Vector2(24, 24)
	_place_markers()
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
	for e: Array in [["serres", "Serres", true], ["verger", "Verger", true], ["grainotheque", "Grainothèque", true], ["simulateur", "Simulateur", true],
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


## Va sur une planche : son tableau, ses points cliquables, son panneau.
func go(where: String) -> void:
	place = where
	var art: String = ART_HUB
	var list: Array = []
	match where:
		"atelier":
			list = HUB_POIS
		"serres", "verger":
			art = String(_lieu(where).get("art", ART_HUB))
			list = _slot_pois(where)
			selected = -1
			for p: Dictionary in state.live_plants(where):
				selected = int(p["slot"])
				break
			if selected < 0:
				selected = 0
		"grainotheque":
			art = ART_STOCK
			list = STOCK_POIS
		"simulateur":
			art = ART_SIM
			if sim_pick < 0 or state.plant(sim_pick).is_empty() or bool(state.plant(sim_pick).get("retiree", false)):
				var live: Array = state.live_plants()
				sim_pick = int(live[0]["id"]) if not live.is_empty() else -1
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
	side.visible = where in ["serres", "verger", "grainotheque", "simulateur"]
	_layout()
	_refresh()
	_fill_side()
	_place_scene()
	if where == "simulateur":
		_render_sim_screen()


## Les emplacements d'un lieu, tirés des zones posées sur sa peinture (godot/data/atelier/partie.json).
func _slot_pois(lieu: String) -> Array:
	var out: Array = []
	var zones: Array = _lieu(lieu).get("emplacements", [])
	for i: int in state.slots(lieu):
		var p: Dictionary = state.plant_at(lieu, i)
		var label: String = "Emplacement libre" if p.is_empty() else ContestEdition.common_name(String(p["espece"]))
		var z: Array = zones[i] if i < zones.size() else [[0.05 + 0.1 * i, 0.4], [0.13 + 0.1 * i, 0.4], [0.13 + 0.1 * i, 0.6], [0.05 + 0.1 * i, 0.6]]
		out.append({"id": "slot_%d" % i, "etiquette": label, "zone": z})
	return out


func _slot_zone(lieu: String, i: int) -> Array:
	var zones: Array = _lieu(lieu).get("emplacements", [])
	return zones[i] if i < zones.size() else [[0.4, 0.4], [0.5, 0.4], [0.5, 0.5], [0.4, 0.5]]


## Un repère sur chaque emplacement : icône de l'état et nom court, toujours visibles.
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
var _vig_mat: ShaderMaterial


## La clé d'état d'une plante : on redessine sa vignette quand elle change (jour, actions).
func _vig_key(p: Dictionary) -> String:
	return "%d|%d" % [state.day, (p["actions"] as Array).size()]


## Pose les vignettes des plantes du lieu affiché ; dessine en arrière-plan celles qui ont changé.
func _place_plants() -> void:
	for c: Node in plants_layer.get_children():
		plants_layer.remove_child(c)
		c.queue_free()
	if place != "serres" and place != "verger":
		return
	if _vig_mat == null:
		_vig_mat = ShaderMaterial.new()
		var sh: Shader = Shader.new()
		sh.code = VIGNETTE_SHADER
		_vig_mat.shader = sh
	var stale: bool = false
	for p: Dictionary in state.live_plants(place):
		var id: int = int(p["id"])
		var v: Dictionary = _vig.get(id, {})
		if v.is_empty() or String(v["cle"]) != _vig_key(p):
			stale = true
		if v.is_empty():
			continue
		var r: Rect2 = _plant_rect(p, v["tex"])
		var tr: TextureRect = TextureRect.new()
		tr.texture = v["tex"]
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.position = r.position
		tr.size = r.size
		tr.material = _vig_mat
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plants_layer.add_child(tr)
	if stale:
		_render_stale()


## Où poser la vignette : au pied de l'emplacement, à l'échelle de la plante.
func _plant_rect(p: Dictionary, tex: Texture2D) -> Rect2:
	var slot: int = int(p["slot"])
	var info: Dictionary = _lieu(String(p["lieu"]))
	var ar: float = float(tex.get_width()) / float(tex.get_height())
	var sim: TreeSim = state.sims.get(int(p["id"]))
	var sols: Array = info.get("sols", [])
	if slot < sols.size():
		var q: Array = sols[slot]
		var a: Vector2 = pois.to_px([q[0], q[1]])
		var b: Vector2 = pois.to_px([q[2], q[3]])
		var w: float = (b.x - a.x)
		if bool(p["lit"]):
			# Une planche de potager : la vignette couvre la terre, son bas sur le bord avant.
			var h: float = w / ar
			return Rect2(Vector2(a.x, b.y - h), Vector2(w, h))
		# Une vivace en pot sur la planche : au centre, à l'échelle de sa hauteur (1 m = la moitié de la largeur).
		var hh: float = clampf(sim.get_height_m() if sim != null else 0.5, 0.4, 1.5) * w * 0.8
		return Rect2(Vector2((a.x + b.x) * 0.5 - hh * ar * 0.5, (a.y + b.y) * 0.5 - hh), Vector2(hh * ar, hh))
	var pieds: Array = info.get("pieds", [])
	if slot < pieds.size():
		# Un arbre : son pied sur le bac ; `pieds` = [x, y, hauteur à l'écran d'un arbre de 8 m].
		var f: Array = pieds[slot]
		var base: Vector2 = pois.to_px([f[0], f[1]])
		var full: float = pois.to_px([0.0, float(f[2])]).y - pois.to_px([0.0, 0.0]).y
		var hm: float = sim.get_height_m() if sim != null else 4.0
		var h2: float = full * clampf(hm / 8.0, 0.08, 1.6)
		return Rect2(Vector2(base.x - h2 * ar * 0.5, base.y - h2), Vector2(h2 * ar, h2))
	return Rect2(pois.centre("slot_%d" % slot) - Vector2(60, 60), Vector2(120, 120))


func _render_stale() -> void:
	if _vig_busy:
		return
	_vig_busy = true
	var where: String = place
	for p: Dictionary in state.live_plants(where):
		var id: int = int(p["id"])
		var v: Dictionary = _vig.get(id, {})
		if not v.is_empty() and String(v["cle"]) == _vig_key(p):
			continue
		var sim: TreeSim = state.sims.get(id)
		if sim == null:
			continue
		var tex: ImageTexture = await vignette.render(sim, 2.0 if bool(p["lit"]) else 0.85)
		_vig[id] = {"cle": _vig_key(p), "tex": tex}
		var dump: String = OS.get_environment("DENDRO_VIG_DUMP")
		if dump != "":
			print("[vignette] %s %s used=%s" % [p["espece"], tex.get_size(), tex.get_image().get_used_rect()])
			tex.get_image().save_png("%s/vig_%d_%s.png" % [dump, id, String(p["espece"])])
		if place != where:
			break
	_vig_busy = false
	_place_plants()


func _place_markers() -> void:
	for c: Node in markers.get_children():
		markers.remove_child(c)
		c.queue_free()
	if place != "serres" and place != "verger":
		return
	for i: int in state.slots(place):
		var id: String = "slot_%d" % i
		var c: Vector2 = pois.centre(id)
		var p: Dictionary = state.plant_at(place, i)
		var tag: PanelContainer = PanelContainer.new()
		var sb: StyleBoxFlat = UiStyle.panel_box(0.86)
		if i == selected:
			sb.border_color = UiStyle.ACCENT
			sb.set_border_width_all(2)
		tag.add_theme_stylebox_override("panel", sb)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon: String = "semer"
		var txt: String = "Libre"
		if not p.is_empty():
			var st: Dictionary = state.status(int(p["id"]))
			var m: Dictionary = st["mesures"]
			icon = "recolter" if int(m.get("murs", 0)) > 0 else ("fleur" if float(m.get("floraison", 0.0)) >= 0.05 else "planter")
			txt = ContestEdition.common_name(String(p["espece"]))
		var v: Array = AtelierIcons.value(icon, txt, 14, UiStyle.TEXT, 20)
		tag.add_child(v[0])
		markers.add_child(tag)
		tag.reset_size()
		# Au-dessus de l'emplacement, pour ne pas cacher la plante.
		var poly: PackedVector2Array = pois.polygon({"zone": _slot_zone(place, i)})
		var top: float = INF
		for q: Vector2 in poly:
			top = minf(top, q.y)
		tag.position = Vector2(c.x - tag.size.x * 0.5, top - tag.size.y - 2.0)


func _clear_side() -> void:
	for c: Node in side_box.get_children():
		side_box.remove_child(c)
		c.queue_free()


func _side_text(s: String, size: int = 16, col: Color = UiStyle.TEXT, italic: bool = false) -> Label:
	var l: Label = UiStyle.serif_label(s, size, col, 400, italic)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(l)
	return l


## L'en-tête du panneau : portrait, nom, domaine, temps restant.
func _side_head(hero: String, title: String) -> void:
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.add_child(_portrait(hero, 88))
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UiStyle.caps_label("Aide %s" % hero, 13, HERO_COLORS.get(hero, UiStyle.ACCENT)))
	var t: Label = UiStyle.serif_label(title, 24, UiStyle.TITLE)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	v.add_child(UiStyle.serif_label(String(HERO_ROLE.get(hero, "")), 14, UiStyle.TEXT_DIM, 400, true))
	v.add_child(AtelierIcons.value("temps", "%d/%d cette semaine" % [state.time_left(hero), state.budget(hero)], 15)[0])
	h.add_child(v)
	side_box.add_child(h)
	side_box.add_child(UiStyle.rule())


func _fill_side() -> void:
	_clear_side()
	match place:
		"serres", "verger":
			_fill_place_side()
		"grainotheque":
			_fill_stock_side()
		"simulateur":
			_fill_sim_side()
	_place_markers()
	_place_plants()


func _fill_place_side() -> void:
	var info: Dictionary = _lieu(place)
	var hero: String = String(info.get("heros", ""))
	_side_head(hero, String(info.get("titre", place)))
	message = _side_text("", 15, UiStyle.URGENT, true)
	var p: Dictionary = state.plant_at(place, selected)
	if p.is_empty():
		side_box.add_child(AtelierIcons.value("semer", "Emplacement %d, libre" % (selected + 1), 19, UiStyle.ACCENT)[0])
		var choices: Array = state.plantable(place)
		if choices.is_empty():
			_side_text("La grainothèque n'a rien à mettre ici.", 15, UiStyle.TEXT_DIM, true)
			return
		var ob: OptionButton = OptionButton.new()
		ob.name = "Semer_Choix"
		for sp: String in choices:
			ob.add_item("%s (%d)" % [ContestEdition.common_name(sp), int(state.stock[sp])])
		side_box.add_child(ob)
		var b: Button = UiStyle.button("Semer / planter", 16, HORIZONTAL_ALIGNMENT_CENTER)
		b.name = "Semer_" + place
		b.icon = AtelierIcons.texture("semer")
		b.expand_icon = false
		b.add_theme_constant_override("icon_max_width", 22)
		b.pressed.connect(func() -> void:
			_after(state.sow(place, String(choices[ob.selected]), selected)))
		side_box.add_child(b)
		side_box.add_child(AtelierIcons.value("temps", "coûte %d" % state.cost("semer"), 14, UiStyle.TEXT_DIM, 18)[0])
		return
	var id: int = int(p["id"])
	var card: VBoxContainer = VBoxContainer.new()
	card.name = "Plante_%d" % id
	card.add_theme_constant_override("separation", 6)
	side_box.add_child(card)
	card.add_child(UiStyle.serif_label(ContestEdition.common_name(String(p["espece"])), 22, UiStyle.ACCENT))
	var since: String = "planche semée le %s" % state.date_text(int(p["debut"])) if bool(p["lit"]) else "arrivée le %s (%d an%s à l'arrivée)" % [state.date_text(int(p["debut"])), int(p["age"]), "s" if int(p["age"]) > 1 else ""]
	card.add_child(UiStyle.serif_label(since, 14, UiStyle.TEXT_DIM, 400, true))
	var sim: TreeSim = state.sims.get(id)
	var st: Dictionary = state.status(id)
	var m: Dictionary = st["mesures"]
	var h_m: float = float(sim.get_bed_info().get("height_m", 0.0)) if bool(p["lit"]) else sim.get_height_m()
	card.add_child(AtelierIcons.value("planter", "%s m de haut" % UiStyle.num(h_m, 2), 16)[0])
	if bool(p["lit"]):
		card.add_child(AtelierIcons.value("fruit", "%d fruits mûrs sur %d" % [int(m.get("murs", 0)), int(m.get("total", 0))], 16)[0])
	else:
		card.add_child(AtelierIcons.value("fleur", "floraison %d %%" % int(round(100.0 * float(m.get("floraison", 0.0)))), 16)[0])
		card.add_child(AtelierIcons.value("vigueur", "réserves %d %%" % int(round(100.0 * float(m.get("vigueur", 0.0)))), 16)[0])
	var s: Label = UiStyle.serif_label(String(st["texte"]), 14, UiStyle.TEXT_DIM, 400, true)
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(s)
	card.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2 if side.size.x >= 440.0 else 1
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
		b.clip_text = true
		b.pressed.connect(func() -> void: _after(state.act(id, act)))
		grid.add_child(b)
	card.add_child(grid)
	var proj: Button = UiStyle.button("Projeter avec le simulateur", 15, HORIZONTAL_ALIGNMENT_CENTER)
	proj.pressed.connect(func() -> void:
		sim_pick = id
		sim_result = {}
		go("simulateur"))
	card.add_child(proj)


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
	var lieu: String = "serres" if state.category(stock_pick) in (_lieu("serres").get("categories", []) as Array) else "verger"
	var card: VBoxContainer = VBoxContainer.new()
	card.name = "Graine_Carte"
	card.add_child(UiStyle.serif_label(ContestEdition.common_name(stock_pick), 22, UiStyle.ACCENT))
	card.add_child(UiStyle.serif_label(state.category(stock_pick), 14, UiStyle.TEXT_DIM, 400, true))
	var age: int = state.nursery_age(stock_pick)
	card.add_child(AtelierIcons.value("planter", "se sème le jour même" if age == 0 else "plant de %d an%s" % [age, "s" if age > 1 else ""], 15)[0])
	card.add_child(AtelierIcons.value("temps", "pour %s" % ("les serres de Line" if lieu == "serres" else "le verger de Carl"), 15)[0])
	var go_b: Button = UiStyle.button("Aller semer" if state.is_bed_species(stock_pick) else "Aller planter", 16, HORIZONTAL_ALIGNMENT_CENTER)
	go_b.name = "Graine_Aller"
	go_b.disabled = state.free_slot(lieu) < 0
	go_b.pressed.connect(func() -> void:
		var free: int = state.free_slot(lieu)
		go(lieu)
		if free >= 0:
			selected = free
			_fill_side())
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
		b.icon = AtelierIcons.texture("planter" if String(p["lieu"]) == "serres" else "fleur")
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
	if _vig_mat == null:
		_vig_mat = ShaderMaterial.new()
		var sh: Shader = Shader.new()
		sh.code = VIGNETTE_SHADER
		_vig_mat.shader = sh
	for c: Node in scene_layer.get_children():
		scene_layer.remove_child(c)
		c.queue_free()
	match place:
		"simulateur":
			_scene_sim()
		"demandes":
			_scene_requests()
		"journal":
			_scene_journal()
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


## Le journal s'écrit à l'encre sur les deux pages du carnet peint : les plus récentes à gauche.
func _scene_journal() -> void:
	var ink: Color = Color(0.24, 0.18, 0.10)
	var lines: Array = state.journal.duplicate()
	lines.reverse()
	var pages: Array = [NOTEBOOK_LEFT, NOTEBOOK_RIGHT]
	var k: int = 0
	for pi: int in pages.size():
		var r: Rect2 = _art_rect(pages[pi])
		var v: VBoxContainer = VBoxContainer.new()
		v.name = "Journal_Pages" if pi == 0 else "Journal_Page_2"
		v.position = r.position
		v.size = r.size
		v.rotation = NOTEBOOK_TILT
		v.clip_contents = true
		v.add_theme_constant_override("separation", 4)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scene_layer.add_child(v)
		if pi == 0:
			v.add_child(UiStyle.serif_label("Journal de l'atelier", 20, ink, 600, true))
		var used: float = 30.0 if pi == 0 else 0.0
		while k < lines.size():
			var lab: Label = UiStyle.serif_label(String(lines[k]), 13, ink, 400, true)
			lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lab.custom_minimum_size = Vector2(r.size.x, 0)
			# Estimation de la hauteur : environ 7 px par caractère et par ligne de 13 px.
			var h: float = ceilf(float(String(lines[k]).length()) * 7.0 / maxf(r.size.x, 1.0)) * 18.0 + 4.0
			if used + h > r.size.y and used > 0.0:
				break
			v.add_child(lab)
			used += h
			k += 1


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


func _after(err: String) -> void:
	state.save()
	pois.set_pois(_slot_pois(place))
	_refresh()
	_fill_side()
	if message != null:
		message.text = err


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
		scroll.custom_minimum_size = Vector2(minf(900.0, size.x - 80.0), clampf(h, 120.0, maxf(240.0, size.y - 120.0)))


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
	_fit_modal_later()


func _close() -> void:
	modal.visible = false
	pois.enabled = true
	_refresh()
	_fill_side()


func _text(s: String, size: int = 16, col: Color = UiStyle.TEXT, italic: bool = false) -> Label:
	var l: Label = UiStyle.serif_label(s, size, col, 400, italic)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal_box.add_child(l)
	return l


func _on_poi(id: String) -> void:
	if id.begins_with("slot_"):
		selected = int(id.trim_prefix("slot_"))
		_fill_side()
		return
	if id.begins_with("stock_"):
		stock_group = id.trim_prefix("stock_")
		stock_pick = ""
		_fill_side()
		return
	match id:
		"serres", "verger", "grainotheque", "simulateur", "demandes", "journal":
			go(id)
		"laboratoire":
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
	_vig.clear()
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
		state.sow("serres", "solanum_lycopersicum")
		state.sow("serres", "salvia_officinalis")
		for w: int in 9:
			state.end_week()
		_do_end_week()
	var panel: String = OS.get_environment("DENDRO_ATELIER_PANNEAU")
	if panel != "":
		state.sow("serres", "solanum_lycopersicum")
		state.sow("serres", "salvia_officinalis")
		state.sow("serres", "lactuca_sativa")
		state.sow("serres", "phaseolus_vulgaris")
		state.sow("verger", "prunus_domestica")
		for w: int in 16:
			state.end_week()
		_refresh()
		_on_poi(panel)
		if panel == "simulateur":
			sim_pick = int(state.live_plants("serres")[0]["id"])
			sim_result = state.forecast(sim_pick, state.day + 42)
			sim_result["date"] = state.date_text(state.day + 42)
			_fill_side()
			_render_sim_screen()
		for i: int in 120:
			await get_tree().process_frame
			if not _vig_busy and i > 10:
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
