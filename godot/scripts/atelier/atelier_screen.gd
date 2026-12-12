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
## DENDRO_ATELIER_PANNEAU=<line|carl|zone:<id>|grainotheque|simulateur|demandes|journal|parc|vente|acheter> (y va après seize
## semaines ; « genes » : l'arbre des gènes, plantes étudiées), DENDRO_ATELIER_LABO=<onglet>, DENDRO_ATELIER_AXE=<trait>
## (onglet Modifier, trait choisi, ouvert pour la capture), DENDRO_ATELIER_Z=<trait>=<valeur> (valeur génétique de
## la plante choisie), DENDRO_ATELIER_METEO=<graine> (nouvelle partie avec cette météo, sans lire la sauvegarde).

const ART_HUB: String = "atelier/atelier_serres"
const ART_STOCK: String = "atelier/grainotheque"
const ART_SIM: String = "atelier/simulateur"
const ART_REQUESTS: String = "atelier/demandes"
const ART_JOURNAL: String = "atelier/journal"
const ART_LAB: String = "atelier/laboratoire"
## La paillasse du laboratoire, où le jeu pose le croisement (coordonnées normalisées du tableau).
const LAB_BENCH: Rect2 = Rect2(0.04, 0.15, 0.60, 0.70)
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
## Planche affichée : "atelier", "line", "carl", "grainotheque", "simulateur", "laboratoire", "demandes", "journal", "bilan".
var place: String = "atelier"
## Vrai dès la première planche affichée (le premier affichage ne fait pas de bruit de passage).
var _arrived: bool = false
var bg: TextureRect
## Sous la carte : la planche de l'atelier, assombrie (la table où la carte est posée).
var bg_under: TextureRect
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
var rep_box: Control
## Le bilan de la semaine montre le détail du calcul de la vente.
var _sale_details: bool = false
## Les crédits affichés en haut (ils montent jusqu'au nouveau total quand une vente arrive).
var _credits_shown: int = -1
var rank_caption: Label
## Le rang affiché la dernière fois (-1 : pas encore affiché).
var _rank_seen: int = -1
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
## Ce que la grainothèque répond au dernier achat (onglet Acheter).
var shop_msg: String = ""
## Les cartes d'achat rapide déjà achetées dans ce bilan (id -> true), remis à zéro à chaque fin de semaine.
var _quick_bought: Dictionary = {}
## En haut : les sachets de la grainothèque, en tout.
var seed_label: Label
## Simulateur : plante choisie, horizon (jours), dernière projection.
var sim_pick: int = -1
var sim_days: int = 28
var sim_result: Dictionary = {}
var sim_tex_now: Texture2D
var sim_tex_future: Texture2D
## Laboratoire : plante choisie, parents du croisement, vignettes des parents.
var lab_pick: int = -1
var lab_a: int = -1
var lab_b: int = -1
var lab_tex: Dictionary = {}
## Onglet de la paillasse ("etudier", "croiser", "modifier", "varietes") ; axe et sens de la modification.
var lab_tab: String = "etudier"
## L'étape du labo, en une colonne : 1 choisir le geste (cartes), 2 choisir la plante (ou les parents, ou le sachet),
## 3 faire le geste.
var lab_step: int = 1
## Onglet Modifier : le sachet de la grainothèque choisi (clé "<espece>@<id>").
var lab_seed: String = ""
var lab_axis: String = ""
var lab_sign: float = 1.0
## Planche d'où l'on vient (retour après le bilan) et dernier bilan.
var _before_week: String = "atelier"
## La planche d'où l'on a ouvert le journal : fermer le journal y ramène.
var _before_journal: String = "atelier"
var last_week: Dictionary = {}
## Le carnet d'objectifs : le cartouche du haut, son détail déplié, ce qu'il montrait (pour la plume).
var carnet_button: Button
var carnet_detail: PanelContainer
var _carnet_sig: String = ""
var _carnet_seen: Vector2i = Vector2i(-1, -1)   # (labo, objectifs cochés) au dernier affichage
var _carnet_t: float = 0.0
## La scène de passage d'un labo à l'autre (lecteur de dialogues du récit) et sa réplique courante.
var lab_scene: Control
var _scene_lines: Array = []
var _scene_i: int = 0
var _scene_labo: int = 0


func _ready() -> void:
	# L'atelier est en papier : panneaux de parchemin clair, texte à l'encre (UiStyle.paper).
	UiStyle.paper = true
	theme = UiStyle.paper_theme()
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
	if OS.get_environment("DENDRO_ATELIER_SHOT") == "":
		_restore_view()
	if state.choice_pending():
		# Une partie fermée avant de répondre au choix B le retrouve en rouvrant l'atelier.
		_play_lab_scene.call_deferred(state.labo)
	var shot: String = OS.get_environment("DENDRO_ATELIER_SHOT")
	if shot != "":
		_shot(shot)


func _exit_tree() -> void:
	UiStyle.paper = false


## La vue 3D d'une copie de plante ; « ◂ L'atelier » y ramène sur la même planche (et la même fenêtre de zone).
func _open_3d(copy: TreeSim) -> void:
	state.save()
	Game.atelier_view = {"place": place, "zone": zone_open, "sim_pick": sim_pick, "lab_tab": lab_tab, "lab_step": lab_step, "lab_pick": lab_pick, "arena_ed": arena_ed}
	Game.open_plant_view(copy, "res://atelier.tscn", String(state.cfg.get("region", "pres")))


## Au retour de la vue 3D : la planche (et la fenêtre de zone) d'où on l'avait ouverte.
func _restore_view() -> void:
	var v: Dictionary = Game.atelier_view
	Game.atelier_view = {}
	if v.is_empty():
		return
	sim_pick = int(v.get("sim_pick", sim_pick))
	lab_tab = String(v.get("lab_tab", lab_tab))
	lab_step = int(v.get("lab_step", lab_step))
	lab_pick = int(v.get("lab_pick", lab_pick))
	arena_ed = String(v.get("arena_ed", arena_ed))
	var where: String = String(v.get("place", "atelier"))
	if where != "atelier":
		go(where)
	var z: String = String(v.get("zone", ""))
	if z != "":
		open_zone(z)


# --------------------------------------------- layout --------------------------------------------

func _build() -> void:
	var fallback: ColorRect = ColorRect.new()
	fallback.color = Color(0.22, 0.30, 0.22)
	fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fallback)
	bg_under = TextureRect.new()
	bg_under.name = "Atelier_SousCarte"
	bg_under.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_under.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_under.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_under.modulate = Color(0.42, 0.38, 0.32)
	bg_under.visible = false
	add_child(bg_under)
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
	carnet_detail = PanelContainer.new()
	carnet_detail.name = "Atelier_Carnet_Detail"
	carnet_detail.add_theme_stylebox_override("panel", UiStyle.panel_box(0.97))
	carnet_detail.visible = false
	add_child(carnet_detail)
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
	card.name = "Atelier_Carte"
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
	if place == "carte":
		# La carte est posée entière entre les deux barres (aucun lieu sous une barre), comme un parchemin sur la table.
		var avail: Rect2 = Rect2(24.0, 96.0, size.x - 48.0, maxf(100.0, size.y - 96.0 - 84.0))
		h = minf(avail.size.y, avail.size.x / ar)
		w = h * ar
		r = Rect2(avail.position + (avail.size - Vector2(w, h)) * 0.5, Vector2(w, h))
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
	h.add_theme_constant_override("separation", 14)
	p.add_child(h)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_child(UiStyle.caps_label("L'atelier des serres · %s" % state.cfg.get("ville", "Clairsève"), 12))
	var wk: Array = AtelierIcons.value("semaine", "", 22, UiStyle.TITLE, 28)
	top_label = wk[1]
	v.add_child(wk[0])
	h.add_child(v)
	carnet_button = UiStyle.button("", 14, HORIZONTAL_ALIGNMENT_LEFT)
	carnet_button.name = "Atelier_Carnet"
	carnet_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	carnet_button.pressed.connect(_toggle_carnet)
	h.add_child(carnet_button)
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
	# Les crédits ; la réputation et, dessous, le rang.
	var cv: Array = AtelierIcons.value("credits", "", 17, UiStyle.ACCENT)
	credit_label = cv[1]
	credit_label.name = "Atelier_Credits"
	(cv[0] as Control).tooltip_text = "Crédits. À la fin de chaque semaine, Line et Carl vendent au Marché ce qui est mûr ; le bilan de la semaine dit ce que la vente a rapporté."
	h.add_child(cv[0])
	# Les sachets de graines de la grainothèque, en tout.
	var sv: Array = AtelierIcons.value("semer", "", 17, UiStyle.TEXT)
	seed_label = sv[1]
	seed_label.name = "Atelier_Sachets"
	(sv[0] as Control).tooltip_text = "Sachets de graines et plants dans la grainothèque, en tout. Une modification de génome au labo en prend un."
	h.add_child(sv[0])
	var rv: Array = AtelierIcons.value("reputation", "", 17, UiStyle.ACCENT)
	rep_label = rv[1]
	rep_label.name = "Atelier_Reputation"
	var rb: VBoxContainer = VBoxContainer.new()
	rb.add_theme_constant_override("separation", 0)
	rb.mouse_filter = Control.MOUSE_FILTER_PASS
	rb.add_child(rv[0])
	rank_caption = UiStyle.caps_label("", 10, UiStyle.ACCENT)
	rank_caption.name = "Atelier_Rang"
	rank_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rb.add_child(rank_caption)
	rep_box = rb
	h.add_child(rb)
	for c: Control in [cv[0], rb]:
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var end: Button = UiStyle.button("Finir la semaine", 17, HORIZONTAL_ALIGNMENT_CENTER)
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
			["demandes", "Demandes", true], ["journal", "Journal", true], ["genes", "Gènes", true], ["carte", "Carte", true]]:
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
	_refresh_credits()
	_refresh_rank()
	_refresh_carnet()


## Les crédits, en haut. Quand ils augmentent (la vente de la semaine, une récompense), le chiffre monte jusqu'au
## nouveau total et un « +N » s'envole au-dessus.
func _refresh_credits() -> void:
	if seed_label != null:
		seed_label.text = str(state.seed_total())
	var c: int = state.credits
	var from: int = _credits_shown
	_credits_shown = c
	credit_label.text = str(c)
	if from < 0 or c <= from or not is_inside_tree():
		return
	var tw: Tween = create_tween()
	tw.tween_method(func(x: float) -> void: credit_label.text = str(roundi(x)), float(from), float(c), 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: credit_label.text = str(state.credits))
	if modal != null and modal.visible:
		return
	var old: Node = get_node_or_null("Atelier_Gain")
	if old != null:
		remove_child(old)
		old.queue_free()
	var f: Label = UiStyle.serif_label("+%d" % (c - from), 20, UiStyle.ACCENT, 700)
	f.name = "Atelier_Gain"
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.z_index = 60
	f.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.88, 0.95))
	f.add_theme_constant_override("outline_size", 6)
	add_child(f)
	f.global_position = credit_label.global_position + Vector2(-4.0, 22.0)
	var tf: Tween = create_tween().set_parallel(true)
	tf.tween_property(f, "global_position:y", f.global_position.y + 30.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tf.tween_property(f, "modulate:a", 0.0, 0.7).set_delay(1.0)
	tf.chain().tween_callback(f.queue_free)


## La réputation et le rang de jardinier, en haut : « Greffon · 120 » ; au survol, le rang suivant et comment y
## arriver. Un rang gagné se fête (petit motif, le chiffre qui pulse).
func _refresh_rank() -> void:
	var k: int = state.rank_index()
	rep_label.text = str(state.reputation)
	rank_caption.text = state.rank_title(k)
	var nx: Dictionary = state.next_rank()
	var tip: String = "Rang de jardinier : %s (%d de réputation)." % [state.rank_title(k), state.reputation]
	if not nx.is_empty():
		tip += "\nRang suivant : %s, à %d (encore %d)." % [String(nx["titre"]), int(nx["seuil"]), int(nx["reste"])]
	else:
		tip += "\nC'est le plus haut rang."
	var rew: Dictionary = state.contest_cfg().get("recompenses", {})
	tip += "\n\nLa réputation se gagne en accomplissant les demandes (+10) et surtout aux concours : +%d pour une première place, +%d pour une deuxième." % [int((rew.get("premier", {}) as Dictionary).get("reputation", 0)), int((rew.get("second", {}) as Dictionary).get("reputation", 0))]
	rep_box.tooltip_text = tip
	if _rank_seen >= 0 and k > _rank_seen:
		Sfx.cue(self, "trait")
		rank_caption.pivot_offset = rank_caption.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(rank_caption, "scale", Vector2(1.35, 1.35), 0.18)
		tw.tween_property(rank_caption, "scale", Vector2.ONE, 0.3)
	_rank_seen = k


# --------------------------------------------- planches ------------------------------------------

func _lieu(lieu: String) -> Dictionary:
	return (state.cfg.get("lieux", {}) as Dictionary).get(lieu, {})


func _domain(d: String) -> Dictionary:
	return (state.cfg.get("domaines", {}) as Dictionary).get(d, {})


## Va sur une planche : son tableau, ses points cliquables, son panneau.
## La musique d'ambiance de chaque planche (audio/outils/compose_ambiances.py) ; le carnet sert aux demandes, au
## journal et au bilan.
const AMBIANCES: Dictionary = {"atelier": "atelier", "line": "line", "carl": "carl", "grainotheque": "grainotheque",
	"simulateur": "simulateur", "laboratoire": "laboratoire", "demandes": "carnet", "journal": "carnet", "bilan": "carnet", "carte": "carte",
	"parc": "parc"}
## L'ambiance de chaque arène, par édition.
const ARENA_MUSIC: Dictionary = {"ete": "arene_pres", "automne": "arene_sablerive", "hiver": "arene_montcimes"}
## Le son de chaque geste sur une plante.
const ACT_SFX: Dictionary = {"arroser": "arroser", "pailler": "pailler", "recolter": "recolter", "tailler": "tailler",
	"equilibrer": "tailler", "arracher": "arracher", "garder_graines": "recolter"}


## L'ambiance d'une planche : celle de l'arène ouverte, celle du labo atteint (une par labo et par voie), ou celle du lieu.
func _ambiance(to: String) -> String:
	if to == "arene":
		return String(ARENA_MUSIC.get(arena_ed, "atelier"))
	if to == "laboratoire":
		var art: String = state.lab_art().get_file()
		return art if art.begins_with("labo_") else "laboratoire"
	return String(AMBIANCES.get(to, "atelier"))


## Le son d'un passage de planche : une page qui se tourne (variante tirée au hasard), et le fondu
## enchaîné vers l'ambiance de la planche d'arrivée (rien si c'est la même).
func _plate_sound(from: String, to: String) -> void:
	if from != to and from != "":
		Sfx.play_one_of(self, Sfx.PAGES, Sfx.PAGE_DB)
	Music.play_on(self, "res://audio/musique/%s.ogg" % _ambiance(to), 2.5, Music.AMBIANCE_DB)


func go(where: String) -> void:
	_close_draw()
	if where == "journal" and place != "journal":
		_before_journal = place if _arrived else "atelier"
	_plate_sound(place if _arrived else "", where)
	_arrived = true
	place = where
	modal.visible = false
	carnet_detail.visible = false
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
		"laboratoire":
			art = state.lab_art() if state.lab_art() != "" and Game.load_art(state.lab_art()) != null else ART_LAB
			for k: String in ["lab_pick", "lab_a", "lab_b"]:
				var pid: int = int(get(k))
				if pid >= 0 and (state.plant(pid).is_empty() or bool(state.plant(pid).get("retiree", false))):
					set(k, -1)
		"demandes":
			art = ART_REQUESTS
		"journal":
			art = ART_JOURNAL
		"bilan":
			art = ART_WEEK
		"arene":
			art = _arena_art()
		"carte":
			art = String((state.cfg.get("carte", {}) as Dictionary).get("planche", ART_HUB))
			for l: Dictionary in state.map_places():
				var poi: Dictionary = {"id": "lieu_" + String(l["id"]), "etiquette": String(l["nom"]), "zone": l["zone"], "phrase": String(l.get("phrase", ""))}
				if l.has("point"):
					poi["point"] = l["point"]
				list.append(poi)
		"parc":
			art = _parc_art()
			list = _parc_pois()
	var tex: Texture2D = Game.load_art(art)
	bg.texture = tex if tex != null else Game.load_art(ART_HUB)
	bg_under.visible = where == "carte"
	if bg_under.visible and bg_under.texture == null:
		bg_under.texture = Game.load_art(ART_HUB)
	pois.set_pois(list)
	back_button.visible = where != "atelier"
	side.visible = where in ["grainotheque", "simulateur", "parc", "arene"]
	_layout()
	_refresh()
	_fill_side()
	_place_scene()
	if where == "simulateur":
		_render_sim_screen()
	if where == "journal":
		_show_journal()
	if where == "laboratoire":
		_render_lab()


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
		"laboratoire":
			_fill_lab_side()
		"parc":
			_fill_parc_side()
		"arene":
			_fill_arena_side()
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
	_side_text("Clique les bocaux pour les graines, les pots pour les plants de pépinière. Récolter une planche rend une poignée de graines de l'espèce ; « Garder des graines » sur une plante qui a fleuri donne des sachets à son nom, que le labo peut modifier.", 14, UiStyle.TEXT_DIM, true)
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	for g: Array in [["graines", "Graines", "semer"], ["plants", "Plants", "planter"], ["acheter", "Acheter", "credits"]]:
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
			shop_msg = ""
			_fill_side())
		if String(g[0]) == "acheter":
			# Troisième onglet, sur sa ligne : il ne tient pas à côté des deux autres.
			side_box.add_child(tabs)
			b.text = "Acheter avec les crédits"
			side_box.add_child(b)
		else:
			tabs.add_child(b)
	side_box.add_child(UiStyle.rule())
	if stock_group == "acheter":
		_fill_shop_side()
		return
	var keys: Array = state.stock.keys()
	keys.sort()
	for sp: String in keys:
		var bed: bool = state.is_bed_species(sp)
		if (stock_group == "graines") != bed:
			continue
		var n: int = int(state.stock[sp])
		var b: Button = UiStyle.button("%s · %d" % [state.seed_name(sp), n], 16, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Graine_" + sp.replace("@", "_v")  # « @ » est interdit dans un nom de nœud
		b.icon = AtelierIcons.texture("semer" if bed else "planter")
		b.add_theme_constant_override("icon_max_width", 22)
		b.disabled = n <= 0
		b.pressed.connect(func() -> void:
			stock_pick = sp
			_fill_side())
		side_box.add_child(b)
	if stock_pick == "":
		_stock_vitrine()
		return
	side_box.add_child(UiStyle.rule())
	var zone: String = _zone_for(stock_pick)
	var card: VBoxContainer = VBoxContainer.new()
	card.name = "Graine_Carte"
	card.add_child(UiStyle.serif_label(state.seed_name(stock_pick), 22, UiStyle.ACCENT))
	if not state.variety(stock_pick).is_empty():
		var vv: Dictionary = state.variety(stock_pick)
		var how: String = {"ancienne": "variété ancienne : ", "graines": ""}.get(String(vv.get("origine", "")), "obtenue au labo : ")
		var origin_t: String = how + state.variety_origin(vv)
		card.add_child(AtelierIcons.value("vigueur", origin_t.substr(0, 1).to_upper() + origin_t.substr(1), 14, UiStyle.TEXT_DIM)[0])
		var lat2: Label = UiStyle.serif_label(state.variety_latin(vv), 14, UiStyle.ACCENT, 400, true)
		lat2.name = "Graine_Latin"
		card.add_child(lat2)
		var dv: Label = UiStyle.serif_label(_distinct_text(String(vv["espece"]), vv["z"]), 14, UiStyle.TEXT, 400, true)
		dv.name = "Graine_Distingue"
		dv.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(dv)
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


## L'onglet Acheter de la grainothèque : le plant surprise, puis un sachet ou un plant de chaque espèce déjà eue,
## le prix à côté. Un clic achète tout de suite ; la réponse s'affiche en haut de l'onglet.
func _fill_shop_side() -> void:
	side_box.add_child(AtelierIcons.value("credits", "%s à dépenser" % _credits_text(state.credits), 17, UiStyle.ACCENT, 24)[0])
	if shop_msg != "":
		var ml: Label = _side_text(shop_msg, 15, UiStyle.ACCENT, false)
		ml.name = "Achat_Reponse"
	_side_text("Graines de saison, bon de modification et plant surprise : à l'achat spécial du bilan de la semaine, moins cher (le plant surprise ne s'achète que là).", 13, UiStyle.TEXT_DIM, true)
	side_box.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	for kind: Array in [["graine", "Sachets de graines", "semer"], ["plant", "Plants de pépinière", "planter"]]:
		var sps: Array = state.discovered_species().filter(func(x: String) -> bool: return state.shop_kind(x) == String(kind[0]))
		if sps.is_empty():
			continue
		side_box.add_child(UiStyle.caps_label(String(kind[1]), 13, UiStyle.TEXT_DIM))
		for es: String in sps:
			var price: int = state.seed_price(es)
			var b: Button = UiStyle.button(ContestEdition.common_name(es), 15, HORIZONTAL_ALIGNMENT_LEFT)
			b.name = "Achat_" + es
			b.icon = AtelierIcons.texture(String(kind[2]))
			b.add_theme_constant_override("icon_max_width", 20)
			b.disabled = state.credits < price
			b.tooltip_text = "En stock : %d. Un de plus pour %s." % [int(state.stock.get(es, 0)), _credits_text(price)]
			_price_tag(b, price)
			b.pressed.connect(func() -> void:
				var why: String = state.buy_seed(es)
				shop_msg = why if why != "" else "%s de %s de plus dans la grainothèque (%d en stock)." % ["Un sachet" if String(kind[0]) == "graine" else "Un plant", ContestEdition.common_name(es).to_lower(), int(state.stock.get(es, 0))]
				_after_purchase())
			side_box.add_child(b)


## Le prix d'un achat, à droite du bouton : le symbole des crédits et le nombre.
func _price_tag(b: Button, price: int) -> void:
	var h: Array = AtelierIcons.value("credits", str(price), 16, UiStyle.ACCENT if not b.disabled else UiStyle.TEXT_OFF, 20)
	var tag: Control = h[0]
	tag.name = "Prix"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tag.position.x -= 10.0
	b.add_child(tag)


func _after_purchase() -> void:
	state.save()
	_refresh()
	_fill_side()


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
		var b: Button = UiStyle.button(state.plant_name(id), 15, HORIZONTAL_ALIGNMENT_LEFT)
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
	sl.max_value = maxf(182.0, float(sim_days))
	sl.step = 7
	sl.value = sim_days
	var lab: Array = AtelierIcons.value("semaine", "Jusqu'au %s" % state.date_text(state.day + sim_days), 16)
	sl.value_changed.connect(func(x: float) -> void:
		sim_days = int(x)
		(lab[1] as Label).text = "Jusqu'au %s" % state.date_text(state.day + sim_days))
	side_box.add_child(sl)
	side_box.add_child(lab[0])
	# Une plante inscrite à un concours : projeter jusqu'au jour de son jury, d'un clic.
	var jury: Dictionary = _next_jury_of(sim_pick)
	if not jury.is_empty():
		var jb: Button = UiStyle.button("Jusqu'au jury : %s" % state.date_text(int(jury["jour"])), 15, HORIZONTAL_ALIGNMENT_CENTER)
		jb.name = "Sim_Jury"
		jb.tooltip_text = "%s · %s" % [String(jury["categorie"]["titre"]), String(jury["edition"]["titre"])]
		jb.pressed.connect(func() -> void:
			sim_days = int(jury["jour"]) - state.day
			sim_result = state.forecast(sim_pick, int(jury["jour"]), 8, jury)
			sim_result["date"] = state.date_text(int(jury["jour"]))
			_fill_side()
			_render_sim_screen())
		side_box.add_child(jb)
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
			_open_3d(copy))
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
		"laboratoire":
			_scene_lab()
		"arene":
			_scene_arena()
			_reveal_new_draw.call_deferred()


## La première fois qu'on voit le tirage d'une arène, les cartes se retournent.
func _reveal_new_draw() -> void:
	if modal.visible or draw_scene != null:
		return
	var key: String = state.next_unseen_draw(arena_ed)
	if key != "":
		state.mark_draw_seen(key)
		state.save()
		_show_draw(key, OS.get_environment("DENDRO_ATELIER_SHOT") == "")  # en capture, les cartes déjà retournées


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
	for e: Array in [[sim_tex_now, "Aujourd'hui, %s" % state.date_text()], [sim_tex_future, ("Le %s (avenir typique)" % String(sim_result.get("date", ""))) if not sim_result.is_empty() else ""]]:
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
	var col_w: float = floorf((r.size.x - 16.0 * float(grid.columns - 1)) / float(grid.columns))
	for q: Dictionary in state.requests():
		var note: PanelContainer = _paper()
		note.custom_minimum_size = Vector2(col_w, 0)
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
	if (b["lignes"] as Array).is_empty() and ((b.get("vente", {}) as Dictionary).get("especes", []) as Array).is_empty():
		v.add_child(UiStyle.serif_label("Rien de notable dans les serres ni au verger.", 16))
	for l: String in b["lignes"]:
		v.add_child(AtelierIcons.value(_line_icon(l), l, 16)[0])
	_week_sale(v, b.get("vente", {}), card)
	for q: String in b["demandes"] + (b.get("genes", []) as Array):
		var row: Array = AtelierIcons.value("vigueur" if q.begins_with("Réussite") or q.begins_with("Trouvaille") else "reputation", q, 16, UiStyle.ACCENT)
		(row[1] as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		(row[1] as Label).custom_minimum_size = Vector2(v.custom_minimum_size.x - 40, 0)
		v.add_child(row[0])
	_week_shop(v, int(b.get("credits_avant", state.credits)))
	var c: Button = UiStyle.button("Continuer", 16, HORIZONTAL_ALIGNMENT_CENTER)
	c.name = "Bilan_Continuer"
	c.pressed.connect(func() -> void: go(_before_week if _before_week != "bilan" else "atelier"))
	v.add_child(c)
	scene_layer.add_child(card)
	card.reset_size()
	_center_week_card(card)


## Le bilan, centré entre la barre du haut et celle du bas (au centre de l'écran s'il ne tient pas entre elles).
func _center_week_card(card: Control) -> void:
	var top: float = 96.0
	var room: float = size.y - top - 84.0
	card.position = Vector2((size.x - card.size.x) * 0.5, top + (room - card.size.y) * 0.5 if card.size.y <= room else (size.y - card.size.y) * 0.5)


## La vente de la semaine, dans le bilan : une ligne par espèce (combien de planches ou de pieds, ce qui a été
## vendu, les crédits), les plantes gardées pour un concours, et le calcul plante par plante pour qui veut le voir.
func _week_sale(v: VBoxContainer, sale: Dictionary, card: Control) -> void:
	var rows: Array = sale.get("especes", [])
	var kept: Array = sale.get("gardees", [])
	if rows.is_empty() and kept.is_empty():
		return
	var w: float = v.custom_minimum_size.x
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "Bilan_Vente"
	box.add_theme_constant_override("separation", 6)
	v.add_child(box)
	box.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	var hic: TextureRect = TextureRect.new()
	hic.texture = AtelierIcons.texture("recolter")
	hic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hic.custom_minimum_size = Vector2(26, 26)
	head.add_child(hic)
	var ht: Label = UiStyle.caps_label("Vendu au Marché" if not rows.is_empty() else "Rien de vendu au Marché", 14, UiStyle.ACCENT)
	ht.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ht.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(ht)
	if not rows.is_empty():
		var tot: Array = AtelierIcons.value("credits", "+%d" % int(sale.get("credits", 0)), 24, UiStyle.ACCENT, 26)
		(tot[0] as Control).name = "Bilan_Vente_Total"
		head.add_child(tot[0])
	box.add_child(head)
	if not rows.is_empty():
		var grid: GridContainer = GridContainer.new()
		grid.name = "Bilan_Vente_Especes"
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 18)
		grid.add_theme_constant_override("v_separation", 4)
		for r: Dictionary in rows:
			var nm: Label = UiStyle.serif_label(String(r["nom"]), 17, UiStyle.TEXT, 600)
			nm.name = "Bilan_Vente_" + String(r["espece"])
			nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(nm)
			grid.add_child(UiStyle.serif_label(_sale_plants_text(r), 15, UiStyle.TEXT_DIM, 400, true))
			var q: Label = UiStyle.serif_label(_sale_qty(r), 16, UiStyle.TEXT)
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			grid.add_child(q)
			var cr: Label = UiStyle.serif_label("+%d" % int(r["credits"]), 17, UiStyle.ACCENT, 600)
			cr.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			cr.custom_minimum_size = Vector2(44, 0)
			grid.add_child(cr)
		var gm: MarginContainer = MarginContainer.new()
		gm.add_theme_constant_override("margin_left", 36)
		gm.add_child(grid)
		box.add_child(gm)
	if not kept.is_empty():
		var names: Array = kept.map(func(k: Dictionary) -> String: return String(k["nom"]))
		var kl: Label = UiStyle.serif_label("Pas cueilli, gardé pour le concours : %s." % ", ".join(names), 14, UiStyle.TEXT_DIM, 400, true)
		kl.name = "Bilan_Vente_Gardees"
		kl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		kl.custom_minimum_size = Vector2(w - 36.0, 0)
		var km: MarginContainer = MarginContainer.new()
		km.add_theme_constant_override("margin_left", 36)
		km.add_child(kl)
		box.add_child(km)
	if rows.is_empty():
		return
	# Le calcul, plié : une ligne par plante.
	var det: VBoxContainer = VBoxContainer.new()
	det.name = "Bilan_Vente_Calcul"
	det.add_theme_constant_override("separation", 3)
	var n_lines: int = 0
	for r: Dictionary in rows:
		for pl: Dictionary in r["plantes"]:
			var l: Label = UiStyle.serif_label(_sale_calc(r, pl), 14, UiStyle.TEXT_DIM)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(w - 60.0, 0)
			det.add_child(l)
			n_lines += 1
	var foot: Label = UiStyle.serif_label("Chaque espèce est arrondie au crédit. Le poids et le calibre d'un fruit viennent du génome de la lignée (le trait Fruits, au labo).", 13, UiStyle.TEXT_DIM, 400, true)
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot.custom_minimum_size = Vector2(w - 60.0, 0)
	det.add_child(foot)
	var sc: ScrollContainer = ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(0, minf(40.0 + 24.0 * float(n_lines), 230.0))
	var dm: MarginContainer = MarginContainer.new()
	dm.add_theme_constant_override("margin_left", 36)
	dm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dm.add_child(det)
	sc.add_child(dm)
	sc.visible = _sale_details
	var tog: Button = UiStyle.button("", 14, HORIZONTAL_ALIGNMENT_LEFT)
	tog.name = "Bilan_Vente_Detail"
	tog.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tog.text = "▾ Cacher le calcul" if _sale_details else "▸ Voir le calcul"
	tog.tooltip_text = "Le calcul, plante par plante : combien de fruits, leur poids ou leur prix."
	tog.pressed.connect(func() -> void:
		_sale_details = not _sale_details
		sc.visible = _sale_details
		tog.text = "▾ Cacher le calcul" if _sale_details else "▸ Voir le calcul"
		card.reset_size()
		_center_week_card(card))
	var tm: MarginContainer = MarginContainer.new()
	tm.add_theme_constant_override("margin_left", 28)
	tm.add_child(tog)
	box.add_child(tm)
	box.add_child(sc)


## Ce que les crédits achètent, en cartes : un sachet, un plant, la modification d'un génome, un plant surprise, le
## prix inscrit avec le symbole des crédits. Une carte devenue abordable cette semaine porte « Nouveau » ; une carte
## trop chère dit combien il manque. Cliquer mène à la grainothèque (onglet Acheter) ou au labo (onglet Modifier).
func _week_shop(v: VBoxContainer, before: int) -> void:
	var offers: Array = state.shop_offers()
	if offers.is_empty():
		return
	var w: float = v.custom_minimum_size.x
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "Bilan_Achats"
	box.add_theme_constant_override("separation", 8)
	v.add_child(box)
	box.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	var head: HBoxContainer = HBoxContainer.new()
	var ht: Label = UiStyle.caps_label("Achat spécial", 14, UiStyle.ACCENT)
	ht.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(ht)
	var have: Array = AtelierIcons.value("credits", str(state.credits), 16, UiStyle.TEXT_DIM, 20)
	head.add_child(have[0])
	box.add_child(head)
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Bilan_Achats_Cartes"
	row.add_theme_constant_override("separation", 10)
	var cw: float = floorf((w - 10.0 * float(offers.size() - 1)) / float(offers.size()))
	for o: Dictionary in offers:
		row.add_child(_shop_card(o, before, cw))
	box.add_child(row)


func _shop_card(o: Dictionary, before: int, cw: float) -> Button:
	var id: String = String(o["id"])
	var price: int = int(o["prix"])
	var seeds: int = int(o.get("sachets", 0))
	var afford: bool = state.credits >= price
	var lack: String = ""
	if id == "modifier" and state.bons >= int(state.shop().get("bons_max", 1)):
		lack = "un bon attend au labo"
	elif not afford:
		lack = "il manque %d" % (price - state.credits)
	var done_t: String = String(_quick_bought.get(id, ""))
	var fresh: bool = afford and before < price and done_t == ""
	var b: Button = UiStyle.button("", 14, HORIZONTAL_ALIGNMENT_CENTER)
	b.name = "Bilan_Achat_" + id
	b.custom_minimum_size = Vector2(cw, 196)
	b.disabled = lack != "" or (seeds > 0 and state.seed_total() == 0)
	var cost_t: String = _credits_text(price) + (" (le sachet de graines se donne au labo)" if seeds > 0 else "")
	var where: String = {"saison": "Le sachet rejoint la grainothèque ; il y coûte %s." % _credits_text(state.seed_price(String(o.get("espece", "")))), "modifier": "Le bon paie une modification au labo, qui y coûte sinon %s." % _credits_text(int(state.cfg.get("prix_modification", 20))), "surprise": "Seulement ici."}.get(id, "")
	b.tooltip_text = "%s (%s) : %s. %s" % [String(o["titre"]), String(o["phrase"]), cost_t, where]
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for k: String in ["margin_left", "margin_right", "margin_top"]:
		m.add_theme_constant_override(k, 6)
	m.add_theme_constant_override("margin_bottom", 6)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(m)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(col)
	# Le visuel peint de la carte (art/cartes/achat_<id>), sinon son icône.
	var tex: Texture2D = Game.load_art("cartes/achat_" + id)
	if tex != null:
		var img: TextureRect = TextureRect.new()
		img.name = "Visuel"
		img.texture = tex
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		img.custom_minimum_size = Vector2(cw - 12.0, 96)
		img.clip_contents = true
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(img)
	else:
		var ic: Control = AtelierIcons.make(String(o["icone"]), 30)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(ic)
	var t: Label = UiStyle.serif_label(String(o["titre"]), 15, UiStyle.TEXT, 600)
	t.name = "Titre"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.custom_minimum_size = Vector2(cw - 12.0, 0)
	col.add_child(t)
	var ph: Label = UiStyle.serif_label(done_t if done_t != "" else String(o["phrase"]), 13, UiStyle.ACCENT if done_t != "" else UiStyle.TEXT_DIM, 400, true)
	ph.name = "Phrase"
	ph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ph.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ph.custom_minimum_size = Vector2(cw - 12.0, 0)
	col.add_child(ph)
	var sp: Control = Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(sp)
	# Le prix : le symbole des crédits et le nombre ; pour un bon de modification, « + 1 » et l'icône du sachet.
	var pc: Color = UiStyle.ACCENT if afford else UiStyle.TEXT_OFF
	var pr: Array = AtelierIcons.value("credits", str(price), 22, pc, 24)
	var prow: HBoxContainer = pr[0]
	prow.name = "Prix"
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if seeds > 0:
		var plus: Label = UiStyle.serif_label("+ %d" % seeds, 20, pc)
		plus.name = "Sachets"
		prow.add_child(plus)
		prow.add_child(AtelierIcons.make("semer", 22))
	col.add_child(prow)
	if lack != "":
		var miss: Label = UiStyle.serif_label(lack, 13, UiStyle.TEXT_DIM, 400, true)
		miss.name = "Manque"
		miss.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(miss)
		b.modulate.a = 0.7
	if fresh and lack == "":
		var tag: Label = UiStyle.caps_label("Nouveau", 12, UiStyle.ACCENT)
		tag.name = "Nouveau"
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.88, 0.95))
		tag.add_theme_constant_override("outline_size", 5)
		tag.position = Vector2(12, 10)
		b.add_child(tag)
	b.pressed.connect(func() -> void: _on_shop_card(o))
	return b


func _on_shop_card(o: Dictionary) -> void:
	var id: String = String(o["id"])
	var r: Dictionary = state.buy_special(id)
	if r.has("erreur"):
		_quick_bought[id] = String(r["erreur"])
		_place_scene()
		return
	state.save()
	_refresh()
	match id:
		"modifier":
			# Le bon s'utilise au labo : on y choisit le sachet à modifier.
			lab_tab = "modifier"
			lab_step = 2
			go("laboratoire")
			return
		"surprise":
			var es: String = String(r["espece"])
			_quick_bought[id] = "Surprise : %s ! Dans la grainothèque." % ContestEdition.common_name(es)
		_:
			_quick_bought[id] = "acheté ! %d en stock" % int(state.stock.get(String(r.get("espece", "")), 0))
	_place_scene()


static func _credits_text(n: int) -> String:
	return "%d crédit%s" % [n, "s" if n > 1 else ""]


## « 3 planches », « 2 pieds ».
func _sale_plants_text(r: Dictionary) -> String:
	var beds: int = 0
	for pl: Dictionary in r["plantes"]:
		if bool(state.plant(int(pl["id"])).get("lit", false)):
			beds += 1
	var n: int = int(r["plants"])
	if beds == n:
		return "%d planche%s" % [n, "s" if n > 1 else ""]
	if beds == 0:
		return "%d pied%s" % [n, "s" if n > 1 else ""]
	return "%d plantes" % n


## Ce qui a été vendu, sans le nom de l'espèce (il est dans la première colonne) : « 4,3 kg », « 14 pièces ».
func _sale_qty(r: Dictionary) -> String:
	if String(r.get("unite", "piece")) == "kg":
		return AtelierState.weight_text(float(r["kg"]))
	return state.sale_quantity(r)


## Le calcul d'une plante : « Tomate « Cœur » : 12 tomates de 117 g = 1,4 kg × 1 crédit le kilo = 1,4 ».
func _sale_calc(r: Dictionary, pl: Dictionary) -> String:
	var n: int = int(pl["n"])
	var name: String = String(pl["nom"])
	var pls: String = String(r.get("pluriel", ""))
	var amount: String = UiStyle.num(float(pl["montant"]), 1)
	if String(r.get("unite", "piece")) == "kg":
		return "%s : %d %s de %d g = %s × %s le kilo = %s" % [name, n, pls, roundi(float(pl["masse_g"])), AtelierState.weight_text(float(pl["kg"])), AtelierState._credit_word(float(pl["prix"])), amount]
	var cal: float = float(pl["calibre"])
	var why: String = ""
	if absf(cal - 1.0) >= 0.01:
		why = " (calibre %s : fruits %s gros que ceux de l'espèce)" % [UiStyle.num(cal, 2), "plus" if cal > 1.0 else "moins"]
	return "%s : %d %s × %s%s = %s" % [name, n, pls, AtelierState._credit_word(float(pl["prix"])), why, amount]


# ------------------------------------------- laboratoire ----------------------------------------
# La planche du labo : à droite, les plantes de l'atelier (on en choisit une) ; sur la paillasse, quatre onglets,
# un par geste : Étudier (lire les valeurs génétiques), Croiser (deux parents fleuris), Modifier (une édition ciblée
# sur un axe), Variétés (ce que le labo a obtenu, et aller les semer).

## Ce que fait chaque onglet du labo (info-bulle) ; « Modifier » est l'éditeur de génome.
const LAB_TAB_TIPS: Dictionary = {"etudier": "Lire les caractères d'une plante (ce qu'elle transmettra).", "croiser": "Croiser deux plantes de la même espèce qui ont fleuri.",
	"modifier": "L'éditeur de génome : prendre un sachet de graines et changer un caractère ouvert dans l'arbre des gènes. Les plantes ne changent pas.", "varietes": "Les variétés obtenues, prêtes à semer."}
const LAB_TABS: Array = [["etudier", "Étudier", "vigueur"], ["croiser", "Croiser", "fleur"], ["modifier", "Modifier", "temperature"], ["varietes", "Variétés", "semer"]]

## Une barre de valeur génétique : la moyenne de l'espèce au milieu, la valeur en point plein ; pour un croisement,
## la plage où tombe le plus souvent la descendance (± 2 écarts) ; pour une modification, la valeur visée (anneau).
class GeneBar extends Control:
	var value: float = 0.0
	var spread: float = 0.0
	var known: bool = true
	var target: float = NAN
	var span: float = 3.0
	var ink: Color = Color.WHITE

	func _init(v: float, sd: float, k: bool, c: Color, t: float = NAN) -> void:
		value = v
		spread = sd
		known = k
		ink = c
		target = t
		custom_minimum_size = Vector2(160, 18)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _x(v: float) -> float:
		return size.x * (0.5 + 0.5 * clampf(v / span, -1.0, 1.0))

	func _draw() -> void:
		var y: float = size.y * 0.5
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(UiStyle.on(ink), 0.35), 2.0)
		draw_line(Vector2(size.x * 0.5, 2), Vector2(size.x * 0.5, size.y - 2), Color(UiStyle.on(ink), 0.6), 1.5)
		if not known:
			return
		if spread > 0.0:
			var a: float = _x(value - 2.0 * spread)
			var b: float = _x(value + 2.0 * spread)
			draw_rect(Rect2(a, y - 5, b - a, 10), Color(UiStyle.on(UiStyle.ACCENT), 0.35))
		if not is_nan(target):
			draw_line(Vector2(_x(value), y), Vector2(_x(target), y), UiStyle.on(UiStyle.ACCENT), 3.0)
			draw_arc(Vector2(_x(target), y), 7.0, 0.0, TAU, 24, UiStyle.on(UiStyle.ACCENT), 2.5)
		draw_circle(Vector2(_x(value), y), 6.0, UiStyle.on(UiStyle.ACCENT))


## La distance à l'espèce (§6.14) : une jauge de 0 (la moyenne de l'espèce) à la borne de l'espèce (1), puis la zone
## des curiosités de laboratoire. Point plein : aujourd'hui ; anneau : la variété visée.
class DistanceGauge extends Control:
	var now: float = 0.0
	var after: float = NAN
	const TOP: float = 5.0 / 3.0

	func _init(n: float, a: float = NAN) -> void:
		now = n
		after = a
		custom_minimum_size = Vector2(160, 18)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _x(v: float) -> float:
		return size.x * clampf(v / TOP, 0.0, 1.0)

	func _draw() -> void:
		var y: float = size.y * 0.5
		var edge: float = _x(1.0)
		draw_rect(Rect2(0, y - 4, edge, 8), Color(0.45, 0.62, 0.30, 0.55))
		draw_rect(Rect2(edge, y - 4, size.x - edge, 8), Color(0.62, 0.30, 0.62, 0.55))
		draw_line(Vector2(edge, 0), Vector2(edge, size.y), Color(UiStyle.on(UiStyle.TEXT), 0.8), 1.5)
		if not is_nan(after) and not is_equal_approx(after, now):
			draw_line(Vector2(_x(now), y), Vector2(_x(after), y), UiStyle.on(UiStyle.ACCENT), 3.0)
			draw_arc(Vector2(_x(after), y), 7.0, 0.0, TAU, 24, UiStyle.on(UiStyle.ACCENT), 2.5)
		draw_circle(Vector2(_x(now), y), 6.0, UiStyle.on(UiStyle.ACCENT))


## Une valeur génétique en mots (z en écarts-types additifs de l'espèce).
static func _gene_words(axis: String, v: float) -> String:
	var more: Dictionary = {"precocite": "précoce", "vigueur": "vigoureuse", "fruits": "fructifère", "floraison": "florifère"}
	var w: String = String(more.get(axis, "marquée"))
	var a: float = absf(v)
	if a < 0.5:
		return "dans la moyenne"
	if v > 0.0:
		return "%s %s" % ["nettement plus" if a >= 1.5 else "un peu plus", w]
	return "%s %s" % ["nettement moins" if a >= 1.5 else "un peu moins", w]


## Ce que change chaque axe, pour les bulles d'aide.
const AXIS_HELP: Dictionary = {
	"precocite": "Moins de chaleur cumulée avant le débourrement et la floraison (ou la levée et la floraison d'une planche).",
	"vigueur": "Des pousses annuelles plus longues ; pour une planche, plus de matière produite par la lumière reçue.",
	"fruits": "Plus de fleurs qui nouent et des fruits plus lourds.",
	"floraison": "Plus de fleurs sur les rameaux.",
	"recolte": "Moins de temps entre la floraison et le fruit mûr (ou jusqu'à la maturité d'une planche).",
	"couleur_fruits": "La couleur du fruit mûr : vers le rouge pourpre, ou vers le jaune.",
	"froid": "Les seuils de gel des feuilles et des fleurs (ou de la planche) descendent : la plante supporte un froid plus vif.",
	"secheresse": "La plante supporte de puiser plus loin dans la réserve d'eau du sol avant de souffrir.",
	"couleur_fleurs": "La couleur des pétales : vers le rose vif, ou vers le blanc. Seulement chez les plantes à vraies fleurs colorées, pas à chatons. Dans le jeu, le trait est progressif : on recroise pour l'intensifier.",
	"pleureur": "Les rameaux visent plus bas, ploient davantage, la flèche s'arque : un port retombant. Dans le jeu, le trait est progressif : on recroise pour l'intensifier.",
	"colonnaire": "Des branches plus serrées contre le tronc, plus dressées, une couronne étroite. Dans le jeu, le trait est progressif : on recroise pour l'intensifier.",
	"lobes_feuille": "Le nombre de lobes de la feuille, chez les espèces aux feuilles déjà lobées (chêne, érable, vigne).",
	"taille_feuille": "La longueur et la largeur du limbe.",
	"dentelure": "Les dents du bord de la feuille, plus ou moins marquées.",
	"taille_fleur": "Le diamètre des fleurs et la taille des bouquets.",
	"fleur_double": "Des pétales en plus : la fleur devient double.",
	"hauteur": "Des entre-nœuds plus longs et une hauteur limite plus haute : un arbre plus grand.",
	"etalement": "Une couronne plus large, des branches plus ouvertes.",
}


func _fill_lab_side() -> void:
	side_box.add_child(UiStyle.serif_label("Le laboratoire", 26, UiStyle.TITLE))
	(side_box.get_child(side_box.get_child_count() - 1) as Control).tooltip_text = "Choisis une plante, puis un geste sur la paillasse."
	(side_box.get_child(side_box.get_child_count() - 1) as Control).mouse_filter = Control.MOUSE_FILTER_PASS
	side_box.add_child(UiStyle.rule())
	if lab_tab == "modifier" and state.lab_has("modifier"):
		_fill_lab_seeds()
		return
	var lp: Array = state.live_plants()
	if lp.is_empty():
		_side_text("Aucune plante dans l'atelier.")
		return
	for p: Dictionary in lp:
		var id: int = int(p["id"])
		var flowered: bool = state.has_flowered(id)
		var tags: Array = []
		if id == lab_a:
			tags.append("parent A")
		elif id == lab_b:
			tags.append("parent B")
		elif state.is_studied(id):
			tags.append("étudiée")
		var b: Button = UiStyle.button(state.plant_name(id) + ((" · " + ", ".join(tags)) if not tags.is_empty() else ""), 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Labo_Plante_%d" % id
		b.icon = AtelierIcons.texture("fleur" if flowered else String(ZONE_ICONS.get(String(p["lieu"]), "planter")))
		b.add_theme_constant_override("icon_max_width", 20)
		b.tooltip_text = "a fleuri cette année : on peut la croiser" if flowered else "n'a pas encore fleuri cette année"
		b.toggle_mode = true
		b.button_pressed = id == lab_pick
		b.pressed.connect(func() -> void:
			lab_pick = id
			_after_lab(""))
		side_box.add_child(b)
	side_box.add_child(UiStyle.rule())
	side_box.add_child(AtelierIcons.value("fleur", "a fleuri cette année", 13, UiStyle.TEXT_DIM, 18)[0])
	var gb: Button = UiStyle.button("Arbre des gènes · %d point%s" % [state.gene_points(), "s" if state.gene_points() > 1 else ""], 15, HORIZONTAL_ALIGNMENT_LEFT)
	gb.name = "Labo_ArbreGenes"
	gb.icon = AtelierIcons.texture("vigueur")
	gb.add_theme_constant_override("icon_max_width", 20)
	gb.pressed.connect(_show_genes)
	side_box.add_child(gb)


## L'onglet Modifier : à droite, les sachets de la grainothèque que le labo peut modifier (graines gardées sur une
## plante, variétés obtenues), au lieu des plantes.
func _fill_lab_seeds() -> void:
	(side_box.get_child(0) as Control).tooltip_text = "Choisis un sachet de graines, puis le caractère à changer."
	var seeds: Array = state.lab_seeds()
	if seeds.is_empty():
		_side_text("Aucun sachet à modifier. Garde des graines d'une plante qui a fleuri (dans sa zone, ou dans l'onglet Étudier), ou obtiens une variété en croisant deux plantes.", 14, UiStyle.TEXT_DIM, true)
	for key: String in seeds:
		var v: Dictionary = state.variety(key)
		var n: int = int(state.stock.get(key, 0))
		var tag: String = "" if state.seed_known(key) else " · à étudier"
		var b: Button = UiStyle.button("%s · %d%s" % [String(v["nom"]), n, tag], 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Labo_Sachet_" + key.replace("@", "_v")  # « @ » est interdit dans un nom de nœud
		b.icon = AtelierIcons.texture("semer")
		b.add_theme_constant_override("icon_max_width", 20)
		b.tooltip_text = state.variety_origin(v)
		b.toggle_mode = true
		b.button_pressed = key == lab_seed
		b.pressed.connect(func() -> void:
			lab_seed = key
			_after_lab(""))
		side_box.add_child(b)
	side_box.add_child(UiStyle.rule())
	var back: Button = UiStyle.button("Revenir aux plantes", 15, HORIZONTAL_ALIGNMENT_LEFT)
	back.name = "Labo_VersPlantes"
	back.icon = AtelierIcons.texture("planter")
	back.add_theme_constant_override("icon_max_width", 20)
	back.pressed.connect(func() -> void:
		lab_tab = "etudier"
		_after_lab(""))
	side_box.add_child(back)


## Le sachet que montre l'onglet Modifier : celui choisi s'il est encore là, sinon celui de la plante choisie, sinon
## le premier.
func _current_lab_seed() -> String:
	var seeds: Array = state.lab_seeds()
	if lab_seed in seeds:
		return lab_seed
	var own: Dictionary = state.seed_variety_of(lab_pick)
	if not own.is_empty() and AtelierState.variety_key(own) in seeds:
		return AtelierState.variety_key(own)
	return String(seeds[0]) if not seeds.is_empty() else ""


func _after_lab(err: String) -> void:
	state.save()
	_refresh()
	_fill_side()
	await _render_lab()
	var m: Label = scene_layer.find_child("Labo_Message", true, false) as Label
	if m != null and err != "":
		m.text = err


## Dessine les plantes du geste en cours (vignettes du moteur), puis pose la paillasse.
func _render_lab() -> void:
	_place_scene()
	var want: Dictionary = {}
	match lab_tab:
		"etudier":
			want["pick"] = lab_pick
		"modifier":
			# Le sachet n'est pas une plante : on dessine sa mère, s'il a été gardé sur une plante de l'atelier.
			want["pick"] = int(state.variety(_current_lab_seed()).get("mere", -1))
		"croiser":
			want["lab_a"] = lab_a
			want["lab_b"] = lab_b
	for k: String in want.keys():
		var id: int = int(want[k])
		var sim: TreeSim = state.sims.get(id)
		if sim == null:
			lab_tex.erase(k)
			continue
		if lab_tex.has(k) and int(lab_tex.get(k + "_id", -1)) == id and int(lab_tex.get(k + "_day", -1)) == state.day:
			continue
		while _vig_busy:
			await get_tree().process_frame
		_vig_busy = true
		lab_tex[k] = await vignette.render(sim, 2.0 if bool(state.plant(id)["lit"]) else 0.85)
		lab_tex[k + "_id"] = id
		lab_tex[k + "_day"] = state.day
		_vig_busy = false
	if place == "laboratoire":
		_place_scene()


func _lab_vignette(key: String, id: int, h: float) -> Control:
	var col: VBoxContainer = VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tr: TextureRect = TextureRect.new()
	tr.texture = lab_tex.get(key) if id >= 0 and int(lab_tex.get(key + "_id", -1)) == id else null
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.custom_minimum_size = Vector2(0, h)
	tr.material = _vig_mat
	col.add_child(tr)
	return col


func _lab_label(s: String, size: int = 15, col: Color = UiStyle.TEXT, italic: bool = false) -> Label:
	var l: Label = UiStyle.serif_label(s, size, col, 400, italic)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _lab_button(text: String, icon: String, name_: String, disabled: bool, tip: String, cb: Callable) -> Button:
	var b: Button = UiStyle.button(text, 16, HORIZONTAL_ALIGNMENT_CENTER)
	b.name = name_
	if icon != "":
		b.icon = AtelierIcons.texture(icon)
		b.add_theme_constant_override("icon_max_width", 22)
	b.disabled = disabled
	b.tooltip_text = tip
	b.pressed.connect(cb)
	return b


## Les valeurs génétiques d'une plante, une ligne par trait : l'icône de sa famille, son nom, la barre, les mots (ou
## « ? »). Les traits ouverts d'abord ; ceux qui ne sont pas encore ouverts dans l'arbre des gènes ensuite, grisés,
## marqués « à ouvrir ». `compact` : seulement les traits qui s'écartent de la moyenne (ou visés), pour les listes.
func _gene_grid(espece: String, z: Dictionary, known: bool, target: Dictionary = {}, spread: float = 0.0, compact: bool = false) -> GridContainer:
	var g: GridContainer = GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 5)
	var axes: Array = state.heredity_axes(espece)
	var open_ax: Array = axes.filter(func(a: Dictionary) -> bool: return state.is_open(String(a["id"])))
	var shut_ax: Array = axes.filter(func(a: Dictionary) -> bool: return not state.is_open(String(a["id"])))
	var shown: int = 0
	var shut_txt: Array = []
	for ax: Dictionary in shut_ax:
		shut_txt.append("%s : %s" % [String(ax["label"]), "?" if not known else _trait_words(ax, float(z.get(String(ax["id"]), 0.0)))])
	for ax: Dictionary in open_ax:
		var k: String = String(ax["id"])
		var v: float = float(z.get(k, 0.0))
		var t: float = float(target[k]) if target.has(k) and not is_equal_approx(float(target[k]), v) else NAN
		if compact and known and absf(v) < 0.5 and is_nan(t):
			continue
		shown += 1
		var locked: bool = not state.is_open(k)
		var name_box: HBoxContainer = AtelierIcons.value(String(RAMEAU_ICONS.get(String(ax.get("rameau", "")), "vigueur")), String(ax["label"]), 15, UiStyle.TEXT_DIM if locked else UiStyle.TEXT, 18)[0]
		name_box.modulate.a = 0.6 if locked else 1.0
		name_box.tooltip_text = String(AXIS_HELP.get(k, "")) + ("\nPas encore ouvert dans l'arbre des gènes : on le lit, on ne peut pas encore le modifier." if locked else "")
		name_box.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(name_box)
		var bar: GeneBar = GeneBar.new(v, spread, known, UiStyle.TEXT, t)
		bar.custom_minimum_size.x = 140
		bar.modulate.a = 0.6 if locked else 1.0
		g.add_child(bar)
		var words: String = "?" if not known else (_trait_words(ax, t) + " (visé)" if not is_nan(t) else _trait_words(ax, v))
		var wl: Label = UiStyle.serif_label(words, 14, UiStyle.TEXT_DIM, 400, true)
		wl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		wl.clip_text = true
		wl.custom_minimum_size.x = 120
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wl.tooltip_text = words
		wl.mouse_filter = Control.MOUSE_FILTER_PASS
		wl.modulate.a = 0.75 if locked else 1.0
		g.add_child(wl)
	if compact and shown == 0:
		g.add_child(UiStyle.serif_label("Tous les traits dans la moyenne de l'espèce.", 14, UiStyle.TEXT_DIM, 400, true))
		g.add_child(Control.new())
		g.add_child(Control.new())
	if not shut_ax.is_empty():
		# Les traits pas encore ouverts : une ligne, le détail au survol (moins de fouillis).
		var more: Label = UiStyle.serif_label("+ %d trait%s à ouvrir" % [shut_ax.size(), "s" if shut_ax.size() > 1 else ""], 13, UiStyle.TEXT_DIM, 400, true)
		more.name = "Labo_TraitsFermes"
		more.tooltip_text = "Lus par l'étude, à ouvrir dans l'arbre des gènes pour les modifier :\n" + "\n".join(shut_txt)
		more.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(more)
		g.add_child(Control.new())
		g.add_child(Control.new())
	return g


## Ce qui distingue une plante, en une phrase : ses traits les plus marqués (au plus trois), avec leurs mots.
func _distinct_text(espece: String, z: Dictionary) -> String:
	var marked: Array = state.heredity_axes(espece).filter(func(a: Dictionary) -> bool: return absf(float(z.get(String(a["id"]), 0.0))) >= 0.5)
	if marked.is_empty():
		return "Dans la moyenne de l'espèce sur tous les traits."
	marked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(float(z.get(String(a["id"]), 0.0))) > absf(float(z.get(String(b["id"]), 0.0))))
	var parts: Array = []
	for a: Dictionary in marked.slice(0, 3):
		var v: float = float(z.get(String(a["id"]), 0.0))
		var w: String = String(a["plus"] if v > 0.0 else a["moins"])
		var how: String = "nettement" if absf(v) >= 1.5 else "un peu"
		if w == "":
			parts.append(_gene_words(String(a["id"]), v))
		elif w.begins_with("plus") or w.begins_with("moins"):
			parts.append("%s %s" % [how, w])
		else:
			parts.append("%s (%s)" % [w, how])
	return "Ce qui la distingue : " + ", ".join(parts) + "."


func _scene_lab() -> void:
	# Une seule colonne, au milieu de la planche, entre les deux barres.
	var w: float = minf(1000.0, size.x - 120.0)
	var card: PanelContainer = PanelContainer.new()
	card.name = "Labo_Paillasse"
	card.add_theme_stylebox_override("panel", UiStyle.panel_box(0.9))
	card.position = Vector2((size.x - w) * 0.5, 100.0)
	card.size = Vector2(w, maxf(300.0, size.y - 100.0 - 88.0))
	scene_layer.add_child(card)
	var v: VBoxContainer = VBoxContainer.new()
	v.name = "Labo_Contenu"
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)
	v.add_child(_lab_header())
	if not state.lab_has(lab_tab) or lab_tab == "varietes":
		lab_tab = "etudier"
		lab_step = 1
	v.add_child(_lab_steps())
	v.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	var msg: Label = _lab_label("", 15, UiStyle.URGENT, true)
	msg.name = "Labo_Message"
	match lab_step:
		1:
			_lab_gestures(v)
		2:
			_lab_subjects(v)
		_:
			match lab_tab:
				"etudier":
					_lab_study(v)
				"croiser":
					_lab_cross(v)
				"modifier":
					_lab_edit(v)
	v.add_child(msg)


## Le fil des étapes : « 1 · Le geste › 2 · La plante › 3 · Étudier » ; une étape faite se rouvre d'un clic.
## À droite, l'arbre des gènes.
func _lab_steps() -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Labo_Etapes"
	row.add_theme_constant_override("separation", 6)
	var label: String = ""
	for t: Array in LAB_TABS:
		if String(t[0]) == lab_tab:
			label = String(t[1])
	var second: String = {"croiser": "Les parents", "modifier": "Le sachet"}.get(lab_tab, "La plante")
	var names: Array = ["Le geste", second, label]
	for k: int in 3:
		if k > 0:
			var sep: Label = UiStyle.serif_label("›", 18, UiStyle.TEXT_DIM)
			sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(sep)
		var b: Button = UiStyle.button("%d · %s" % [k + 1, names[k]], 14, HORIZONTAL_ALIGNMENT_CENTER)
		b.name = "Labo_Etape_%d" % (k + 1)
		b.toggle_mode = true
		b.button_pressed = lab_step == k + 1
		b.disabled = k + 1 > lab_step
		b.pressed.connect(func() -> void:
			lab_step = k + 1
			_after_lab(""))
		row.add_child(b)
	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	var gb: Button = UiStyle.button("Arbre des gènes · %d point%s" % [state.gene_points(), "s" if state.gene_points() > 1 else ""], 14, HORIZONTAL_ALIGNMENT_LEFT)
	gb.name = "Labo_ArbreGenes"
	gb.icon = AtelierIcons.texture("vigueur")
	gb.add_theme_constant_override("icon_max_width", 20)
	gb.pressed.connect(_show_genes)
	row.add_child(gb)
	return row


## Étape 1 : les gestes du labo, en cartes peintes (art/cartes/geste_<id>), leur titre et ce qu'ils font. Un geste
## que ce labo ne permet pas est absent (§6.15) : le labo suivant l'apportera.
func _lab_gestures(v: VBoxContainer) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Labo_Gestes"
	row.add_theme_constant_override("separation", 14)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(row)
	# Les variétés ne sont pas un geste : elles sont rangées avec les autres graines, à la grainothèque.
	var shown: Array = LAB_TABS.filter(func(t: Array) -> bool: return String(t[0]) != "varietes" and state.lab_has(String(t[0])))
	var cw: float = floorf((minf(1000.0, size.x - 120.0) - 40.0) / float(maxi(shown.size(), 3))) - 14.0
	for t: Array in shown:
		var id: String = String(t[0])
		var b: Button = UiStyle.button("", 14, HORIZONTAL_ALIGNMENT_CENTER)
		b.name = "Labo_Onglet_" + id
		b.custom_minimum_size = Vector2(cw, 0)
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.tooltip_text = String(LAB_TAB_TIPS.get(id, "")) + ("\n" + _edit_rule_text() if id == "modifier" else "")
		var m: MarginContainer = MarginContainer.new()
		m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for k: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
			m.add_theme_constant_override(k, 8)
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(m)
		var col: VBoxContainer = VBoxContainer.new()
		col.add_theme_constant_override("separation", 6)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.add_child(col)
		var tex: Texture2D = Game.load_art("cartes/geste_" + id)
		if tex != null:
			var img: TextureRect = TextureRect.new()
			img.name = "Visuel"
			img.texture = tex
			img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			img.size_flags_vertical = Control.SIZE_EXPAND_FILL
			img.custom_minimum_size = Vector2(0, 150)
			img.clip_contents = true
			img.mouse_filter = Control.MOUSE_FILTER_IGNORE
			col.add_child(img)
		else:
			var ic: Control = AtelierIcons.make(String(t[2]), 56)
			ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			col.add_child(ic)
		var hl: HBoxContainer = HBoxContainer.new()
		hl.alignment = BoxContainer.ALIGNMENT_CENTER
		hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hl.add_child(AtelierIcons.make(String(t[2]), 24))
		var tl: Label = UiStyle.serif_label(String(t[1]), 20, UiStyle.TEXT, 600)
		hl.add_child(tl)
		col.add_child(hl)
		var dl: Label = UiStyle.serif_label(String(LAB_TAB_TIPS.get(id, "")), 13, UiStyle.TEXT_DIM, 400, true)
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.custom_minimum_size = Vector2(cw - 20.0, 0)
		col.add_child(dl)
		b.pressed.connect(func() -> void:
			lab_tab = id
			lab_step = 2
			Sfx.cue(self, "carte")
			_after_lab(""))
		row.add_child(b)


## Étape 2 : sur quoi faire le geste. Étudier : une plante ; Croiser : deux plantes (A puis B) ; Modifier : un sachet.
func _lab_subjects(v: VBoxContainer) -> void:
	var hint: String = {"etudier": "Choisis la plante à étudier.", "croiser": "Choisis deux plantes de la même espèce qui ont fleuri cette année : la première donne la fleur (A), la seconde le pollen (B).", "modifier": "Choisis le sachet de graines à modifier : des graines gardées sur une plante, ou une variété obtenue."}.get(lab_tab, "")
	v.add_child(_lab_label(hint, 15, UiStyle.TEXT_DIM, true))
	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var grid: GridContainer = GridContainer.new()
	grid.name = "Labo_Sujets"
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	sc.add_child(grid)
	if lab_tab == "modifier":
		var seeds: Array = state.lab_seeds()
		if seeds.is_empty():
			v.add_child(_lab_label("Aucun sachet à modifier. Garde des graines d'une plante qui a fleuri (étape 3 d'une étude), ou obtiens une variété en croisant deux plantes.", 14, UiStyle.TEXT_DIM, true))
		for key: String in seeds:
			var vv: Dictionary = state.variety(key)
			var sub: Array = ["%d sachet%s" % [int(state.stock.get(key, 0)), "s" if int(state.stock.get(key, 0)) > 1 else ""]]
			if not state.seed_known(key):
				sub.append("à étudier")
			var b: Button = _subject_card(String(vv["nom"]), state.variety_latin(vv), " · ".join(sub), "semer", key == lab_seed, "")
			b.name = "Labo_Sachet_" + key.replace("@", "_v")  # « @ » est interdit dans un nom de nœud
			b.tooltip_text = state.variety_origin(vv)
			b.pressed.connect(func() -> void:
				lab_seed = key
				lab_step = 3
				_after_lab(""))
			grid.add_child(b)
		return
	var lp: Array = state.live_plants()
	if lp.is_empty():
		v.add_child(_lab_label("Aucune plante dans l'atelier.", 15, UiStyle.TEXT_DIM, true))
		return
	for p: Dictionary in lp:
		var id: int = int(p["id"])
		var flowered: bool = state.has_flowered(id)
		var tags: Array = []
		if state.is_studied(id):
			tags.append("étudiée")
		if flowered:
			tags.append("a fleuri")
		var badge: String = ""
		if lab_tab == "croiser":
			badge = "A" if id == lab_a else ("B" if id == lab_b else "")
		var b: Button = _subject_card(state.plant_name(id), state.plant_latin(id), " · ".join(tags), "fleur" if flowered else String(ZONE_ICONS.get(String(p["lieu"]), "planter")), id == lab_pick and lab_tab == "etudier" or badge != "", badge)
		b.name = "Labo_Plante_%d" % id
		b.tooltip_text = "a fleuri cette année : on peut la croiser" if flowered else "n'a pas encore fleuri cette année"
		b.pressed.connect(func() -> void:
			lab_pick = id
			if lab_tab == "croiser":
				if id == lab_a:
					lab_a = -1
				elif id == lab_b:
					lab_b = -1
				elif lab_a < 0:
					lab_a = id
				else:
					lab_b = id
				if lab_a >= 0 and lab_b >= 0:
					lab_step = 3
			else:
				lab_step = 3
			_after_lab(""))
		grid.add_child(b)


## Une carte de l'étape 2 : l'icône, le nom, le nom latin, une ligne d'état ; `badge` (« A », « B ») en coin.
func _subject_card(title: String, latin: String, sub: String, icon: String, on: bool, badge: String) -> Button:
	var b: Button = UiStyle.button("", 14, HORIZONTAL_ALIGNMENT_LEFT)
	b.toggle_mode = true
	b.button_pressed = on
	b.custom_minimum_size = Vector2(290, 78)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h: HBoxContainer = HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 10
	h.offset_right = -10
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var ic: Control = AtelierIcons.make(icon, 34)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var col: VBoxContainer = VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(col)
	var tl: Label = UiStyle.serif_label(title, 16, UiStyle.TEXT, 600)
	tl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tl.clip_text = true
	col.add_child(tl)
	if latin != "":
		col.add_child(UiStyle.serif_label(latin, 13, UiStyle.ACCENT, 400, true))
	if sub != "":
		col.add_child(UiStyle.serif_label(sub, 12, UiStyle.TEXT_DIM, 400, true))
	if badge != "":
		var bl: Label = UiStyle.serif_label(badge, 22, UiStyle.ACCENT, 700)
		bl.name = "Badge"
		bl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(bl)
	return b


## Le nom du labo et, au survol, ce qu'il permet et ce qu'il reste à faire pour ouvrir le suivant.
func _lab_header() -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Labo_Entete"
	row.add_theme_constant_override("separation", 10)
	var name_l: Label = UiStyle.serif_label(state.lab_name(), 18, UiStyle.TITLE)
	name_l.name = "Labo_Nom"
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_l.clip_text = true
	row.add_child(name_l)
	var tip: String = _carnet_tip()
	if not state.is_last_lab():
		var goals: Array = state.lab_goals()
		var n_done: int = goals.filter(func(g: Dictionary) -> bool: return bool(g["fait"])).size()
		var prog: Label = UiStyle.caps_label("Labo suivant · %d / %d" % [n_done, goals.size()], 12, UiStyle.TEXT_DIM)
		prog.name = "Labo_Progression"
		prog.tooltip_text = tip
		prog.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(prog)
	name_l.tooltip_text = tip
	name_l.mouse_filter = Control.MOUSE_FILTER_PASS
	return row


## Ce que permet le labo et, s'il en reste un après, les objectifs cochés ou non pour l'ouvrir.
func _carnet_tip() -> String:
	var tip: String = String(state.lab().get("apporte", ""))
	if not state.is_last_lab():
		var lines: PackedStringArray = []
		for g: Dictionary in state.lab_goals():
			lines.append("%s %s%s" % ["✓" if bool(g["fait"]) else "○", String(g["texte"]), (" (%s)" % g["compte"]) if String(g["compte"]) != "" else ""])
		tip += "\n\nPour ouvrir %s :\n%s\n\n%s" % [_lower_first(state.lab_name(state.labo + 1)), "\n".join(lines), String(state.lab(state.labo + 1).get("apporte", ""))]
	return tip


# --------------------------------------------- carnet d'objectifs --------------------------------

## Le cartouche du haut : le chapitre et les objectifs cochés ; au survol, le détail ; un clic le déplie.
## Une plume gratte quand un objectif se coche (comparé à ce que montrait le carnet juste avant).
func _refresh_carnet() -> void:
	if carnet_button == null:
		return
	var goals: Array = state.lab_goals() if not state.is_last_lab() else []
	var n_done: int = goals.filter(func(g: Dictionary) -> bool: return bool(g["fait"])).size()
	var sig: String = "%d|%s|%s|%d|%s" % [state.labo, state.voie, ",".join(goals.map(func(g: Dictionary) -> String: return "%s:%s" % [g["fait"], g["compte"]])), state.reputation, ",".join(state.contests_signed().map(func(e: Dictionary) -> String: return String(e["cle"])))]
	if sig == _carnet_sig:
		return
	_carnet_sig = sig
	if _carnet_seen.x == state.labo and n_done > _carnet_seen.y:
		Sfx.play_one_of(self, Sfx.PLUME, Sfx.PLUME_DB)
	_carnet_seen = Vector2i(state.labo, n_done)
	var chap: String = "Chapitre %d" % (state.labo + 1)
	carnet_button.text = ("%s · %d/%d" % [chap, n_done, goals.size()]) if not goals.is_empty() else chap
	carnet_button.tooltip_text = "Carnet d'objectifs · %s · %s\n\n%s\n\nClic : déplier le carnet." % [chap, state.lab_name(), _carnet_tip()]
	_fill_carnet()


## Le carnet se redessine tout de suite (une inscription, un rang).
func _refresh_carnet_now() -> void:
	_carnet_sig = ""
	_refresh_carnet()


func _process(delta: float) -> void:
	# Les objectifs se lisent dans la partie : on regarde deux fois par seconde si le carnet a changé.
	_carnet_t += delta
	if _carnet_t >= 0.5:
		_carnet_t = 0.0
		_refresh_carnet()


func _toggle_carnet() -> void:
	carnet_detail.visible = not carnet_detail.visible
	if carnet_detail.visible:
		_fill_carnet()
		var r: Rect2 = carnet_button.get_global_rect()
		carnet_detail.position = Vector2(r.position.x, r.end.y + 14.0) - get_global_rect().position
		carnet_detail.reset_size()


## Le carnet déplié : le chapitre, le labo, une ligne par objectif (coché ou non), et ce qu'apporte la suite.
func _fill_carnet() -> void:
	for c: Node in carnet_detail.get_children():
		carnet_detail.remove_child(c)
		c.queue_free()
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.custom_minimum_size = Vector2(420, 0)
	carnet_detail.add_child(v)
	v.add_child(UiStyle.caps_label("Carnet d'objectifs · Chapitre %d" % (state.labo + 1), 12, UiStyle.TEXT_DIM))
	v.add_child(UiStyle.serif_label(state.lab_name(), 20, UiStyle.TITLE))
	_carnet_contests(v)
	if state.is_last_lab():
		v.add_child(_carnet_text(String(state.lab().get("apporte", ""))))
		v.add_child(_carnet_text("Il n'y a plus de labo à ouvrir : tous les gestes sont permis.", true))
		return
	var goals: Array = state.lab_goals()
	for gi: int in goals.size():
		var g: Dictionary = goals[gi]
		var row: HBoxContainer = HBoxContainer.new()
		row.name = "Carnet_Objectif_%d" % gi
		row.add_theme_constant_override("separation", 8)
		var mark: Label = UiStyle.serif_label("✓" if bool(g["fait"]) else "○", 18, UiStyle.ACCENT if bool(g["fait"]) else UiStyle.TEXT_DIM)
		mark.custom_minimum_size = Vector2(20, 0)
		row.add_child(mark)
		var t: Label = _carnet_text(String(g["texte"]) + ((" (%s)" % g["compte"]) if String(g["compte"]) != "" else ""))
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(t)
		v.add_child(row)
	v.add_child(HSeparator.new())
	v.add_child(_carnet_text("Quand tout est coché, %s ouvre à la fin de la semaine. %s" % [_lower_first(state.lab_name(state.labo + 1)), String(state.lab(state.labo + 1).get("apporte", ""))], true))


## Dans le carnet : le rang de jardinier visé, puis les concours où Clairsève est inscrite (jury, plantes admises).
func _carnet_contests(v: VBoxContainer) -> void:
	var nx: Dictionary = state.next_rank()
	var rk: Label = _carnet_text(("Rang de jardinier : %s. Prochain rang, %s, à %d de réputation (encore %d)." % [state.rank_title(), String(nx["titre"]), int(nx["seuil"]), int(nx["reste"])]) if not nx.is_empty() else ("Rang de jardinier : %s, le plus haut." % state.rank_title()))
	rk.name = "Carnet_Rang"
	v.add_child(rk)
	var list: Array = state.contests_signed()
	if list.is_empty():
		v.add_child(HSeparator.new())
		return
	v.add_child(UiStyle.caps_label("Concours inscrits", 12, UiStyle.TEXT_DIM))
	for i: int in list.size():
		var e: Dictionary = list[i]
		var key: String = String(e["cle"])
		var n_el: int = state.contest_eligible(e["categorie"]).size()
		var n_reg: int = state.contest_registered(key).size()
		var who: String = ("%d plante%s inscrite%s" % [n_reg, "s" if n_reg > 1 else "", "s" if n_reg > 1 else ""]) if n_reg > 0 else (("%d plante%s admise%s à l'atelier" % [n_el, "s" if n_el > 1 else "", "s" if n_el > 1 else ""]) if n_el > 0 else "aucune plante admise pour l'instant")
		var row: HBoxContainer = HBoxContainer.new()
		row.name = "Carnet_Concours_%d" % i
		row.add_theme_constant_override("separation", 8)
		var mark: Label = UiStyle.serif_label("○" if n_reg + n_el == 0 else "◐", 18, UiStyle.TEXT_DIM if n_reg + n_el == 0 else UiStyle.ACCENT)
		mark.custom_minimum_size = Vector2(20, 0)
		row.add_child(mark)
		var t: Label = _carnet_text("%s, %s : jury le %s, %s." % [_place_title_of(String(e["edition"]["id"])), String(e["categorie"].get("titre", "")), state.date_text(int(e["jour"])), who])
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(t)
		v.add_child(row)
	v.add_child(HSeparator.new())


func _carnet_text(t: String, italic: bool = false) -> Label:
	var l: Label = UiStyle.serif_label(t, 15, UiStyle.TEXT_DIM if italic else UiStyle.TEXT, 400, italic)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(380, 0)
	return l


# --------------------------------------------- scène de passage ----------------------------------

## La scène de dialogue à l'ouverture d'un labo, sur le papier du carnet, par-dessus le bilan de la semaine.
func _play_lab_scene(i: int) -> void:
	_scene_labo = i
	var choosing: bool = i == state.labo and state.choice_pending()
	_scene_lines = (state.lab_choice().get("avant", []) as Array) if choosing else state.lab_scene(i)
	_scene_i = 0
	if _scene_lines.is_empty():
		return
	Sfx.cue(self, "labo")
	if lab_scene != null:
		lab_scene.queue_free()
	var panel: StoryPanel = StoryPanel.new()
	panel.name = "Atelier_Scene_Labo"
	lab_scene = panel
	add_child(panel)
	panel.setup("Le récit", _scene_title(), ART_HUB if choosing else state.lab_art(i), state.cfg.get("personnages", {}))
	panel.advanced.connect(_next_scene_line)
	panel.chosen.connect(_on_voie_chosen)
	Sfx.play_one_of(self, Sfx.PAGES, Sfx.PAGE_DB)
	_show_scene_line()


func _show_scene_line() -> void:
	(lab_scene as StoryPanel).show_upto(_scene_lines, _scene_i)


## Le titre de la scène : le chapitre et le labo, ou les deux lettres tant que le choix B attend.
func _scene_title() -> String:
	if _scene_labo == state.labo and state.choice_pending():
		return "Chapitre %d · Deux lettres" % (_scene_labo + 1)
	return "Chapitre %d · %s" % [_scene_labo + 1, state.lab_name(_scene_labo)]


func _next_scene_line() -> void:
	if lab_scene == null:
		return
	_scene_i += 1
	if _scene_i < _scene_lines.size():
		_show_scene_line()
		return
	if _scene_labo == state.labo and state.choice_pending():
		# Le choix B : une réponse par voie, et la note (« pour toute la partie »), sans minuterie.
		var ch: Dictionary = state.lab_choice()
		var opts: Array = []
		var list: Array = ch.get("options", [])
		for k: int in list.size():
			opts.append({"i": k, "texte": String(list[k]["texte"])})
		(lab_scene as StoryPanel).show_choices(opts, String(ch.get("note", "")))
		return
	lab_scene.queue_free()
	lab_scene = null
	_refresh()
	if place == "laboratoire":
		go("laboratoire")


## La réponse au choix B : la voie est fixée (nom, planche, scène du labo), puis la scène de la voie se joue.
func _on_voie_chosen(k: int) -> void:
	var list: Array = state.lab_choice().get("options", [])
	if k < 0 or k >= list.size() or state.choose_voie(String(list[k]["voie"])) != "":
		return
	state.save()
	Sfx.play_one_of(self, Sfx.PAGES, Sfx.PAGE_DB)
	var panel: StoryPanel = lab_scene as StoryPanel
	panel.setup("Le récit", _scene_title(), state.lab_art(_scene_labo), state.cfg.get("personnages", {}))
	_scene_lines = state.lab_scene(_scene_labo)
	_scene_i = 0
	if _scene_lines.is_empty():
		_scene_i = -1
		_next_scene_line()
		return
	_show_scene_line()


static func _lower_first(t: String) -> String:
	return t.substr(0, 1).to_lower() + t.substr(1)


## Ce que permet l'éditeur de génome dans ce labo : le pas, la borne, la cadence (réglages de jeu, partie.json).
func _edit_rule_text() -> String:
	var step: float = state.lab_step()
	var step_t: String = "un demi-cran" if is_equal_approx(step, 0.5) else ("un cran" if is_equal_approx(step, 1.0) else "%s cran" % str(step))
	var lim: String = ("jusqu'à %s écarts-types, sans sortir de l'espèce" % str(state.lab_bound()).replace(".", ",")) if state.lab().has("borne") else "jusqu'à la borne de l'espèce et au-delà"
	var n: int = int(state.lab().get("par_semaine", 1))
	return "Ici : %s par modification, %s, %s par semaine." % [step_t, lim, "une" if n == 1 else str(n)]


func _lab_study(v: VBoxContainer) -> void:
	var p: Dictionary = state.plant(lab_pick)
	if p.is_empty():
		lab_step = 2
		_lab_subjects(v)
		return
	var espece: String = String(p["espece"])
	var studied: bool = state.is_studied(lab_pick)
	var hero: String = state.place_hero(String(p["lieu"]))
	var z: Dictionary = state.values_of(lab_pick)
	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 18)
	v.add_child(row)
	var left: Control = _lab_vignette("pick", lab_pick, 220)
	left.size_flags_horizontal = Control.SIZE_FILL
	left.custom_minimum_size.x = 170
	row.add_child(left)
	# La rose des caractères : un pétale par caractère, le cercle en pointillé est la moyenne de l'espèce.
	var petals: Array = []
	for ax: Dictionary in state.heredity_axes(espece):
		var k: String = String(ax["id"])
		var val: float = float(z.get(k, 0.0)) if studied else 0.0
		petals.append({"id": k, "label": String(ax["label"]), "color": GENE_COLORS.get(String(ax.get("rameau", "")), Color(0.7, 0.7, 0.6)),
			"value": val, "open": studied and state.is_open(k), "words": _trait_words(ax, val) if studied else "?"})
	var rose: TraitRose = TraitRose.new()
	rose.name = "Labo_Rose"
	rose.custom_minimum_size = Vector2(300, 300)
	rose.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# Étudiée : un pétale par caractère ouvert (les autres se lisent dans l'arbre des gènes) ; sinon tous, pâles.
	var shown_petals: Array = petals.filter(func(q: Dictionary) -> bool: return bool(q["open"])) if studied else petals
	rose.setup(shown_petals if not shown_petals.is_empty() else petals, state._probe.heredity_edit_max_sigma())
	row.add_child(rose)
	var right: VBoxContainer = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	row.add_child(right)
	right.add_child(UiStyle.serif_label(state.plant_name(lab_pick), 24, UiStyle.ACCENT))
	var lat: Label = UiStyle.serif_label(state.plant_latin(lab_pick), 17, UiStyle.TEXT, 400, true)
	lat.name = "Labo_Latin"
	lat.tooltip_text = "Le nom latin : le genre, l'espèce et, pour une variété du labo, son épithète."
	lat.mouse_filter = Control.MOUSE_FILTER_PASS
	right.add_child(lat)
	right.add_child(UiStyle.serif_label("%s · %s" % [ContestEdition.common_name(espece), state.category(espece)], 13, UiStyle.TEXT_DIM, 400, true))
	if not studied:
		right.add_child(_lab_label("Pas encore étudiée : la rose est vide. L'étude lit ses caractères, ce qu'elle transmettra à sa descendance au-delà de ce qu'elle montre cette année.", 14, UiStyle.TEXT_DIM, true))
		right.add_child(_lab_button("Étudier · %d" % state.cost("etudier"), "vigueur", "Labo_Etudier", state.time_left(hero) < state.cost("etudier"),
			"Coûte %d unité du temps de %s" % [state.cost("etudier"), hero], func() -> void: _after_lab(state.study(lab_pick))))
	else:
		var dt: Label = _lab_label(_distinct_text(espece, z), 15, UiStyle.ACCENT, true)
		dt.name = "Labo_Distingue"
		right.add_child(dt)
		# La légende : les caractères ouverts, du plus marqué au moins marqué ; le survol d'un pétale allume sa ligne.
		var legend: VBoxContainer = VBoxContainer.new()
		legend.name = "Labo_Legende"
		legend.add_theme_constant_override("separation", 2)
		right.add_child(legend)
		var opened: Array = petals.filter(func(q: Dictionary) -> bool: return bool(q["open"]))
		opened.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(float(a["value"])) > absf(float(b["value"])))
		var lines: Dictionary = {}
		for q: Dictionary in opened:
			var hl: HBoxContainer = HBoxContainer.new()
			hl.add_theme_constant_override("separation", 8)
			var dot: ColorRect = ColorRect.new()
			dot.color = q["color"]
			dot.custom_minimum_size = Vector2(12, 12)
			dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			hl.add_child(dot)
			hl.add_child(UiStyle.serif_label(String(q["label"]), 14, UiStyle.TEXT, 600))
			var wl: Label = UiStyle.serif_label(String(q["words"]), 14, UiStyle.TEXT_DIM, 400, true)
			wl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			wl.clip_text = true
			wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hl.add_child(wl)
			legend.add_child(hl)
			lines[String(q["id"])] = hl
		rose.petal_hovered.connect(func(id: String) -> void:
			for k2: String in lines.keys():
				(lines[k2] as Control).modulate = Color(1, 1, 1, 1.0 if id == "" or id == k2 else 0.45))
		var shut: int = petals.size() - opened.size()
		if shut > 0:
			var more: Label = UiStyle.serif_label("+ %d caractère%s lu%s par l'étude, à ouvrir dans l'arbre des gènes" % [shut, "s" if shut > 1 else "", "s" if shut > 1 else ""], 13, UiStyle.TEXT_DIM, 400, true)
			more.name = "Labo_TraitsFermes"
			right.add_child(more)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.add_child(_lab_button("Croiser avec…", "fleur", "Labo_VersCroiser", false, "Prendre cette plante comme parent A", func() -> void:
			lab_a = lab_pick
			if lab_b == lab_a:
				lab_b = -1
			lab_tab = "croiser"
			lab_step = 2
			_after_lab("")))
		if state.lab_has("modifier"):
			var own: Dictionary = state.seed_variety_of(lab_pick)
			h.add_child(_lab_button("Modifier ses graines…", "temperature", "Labo_VersModifier", false, "Le labo modifie un sachet de graines de cette plante, pas la plante elle-même", func() -> void:
				if not own.is_empty():
					lab_seed = AtelierState.variety_key(own)
				lab_tab = "modifier"
				lab_step = 3 if not own.is_empty() else 2
				_after_lab("")))
		right.add_child(h)
	# Garder des graines : un sachet à son nom dans la grainothèque, que l'onglet Modifier peut changer.
	var why_g: String = state.keep_seeds_problem(lab_pick)
	var keep: Button = _lab_button("Garder des graines · %d" % state.cost("garder_graines"), "semer", "Labo_GarderGraines", why_g != "",
		why_g if why_g != "" else "Coûte %d unité du temps de %s ; donne %d sachets « Graines de %s ». Le pollen vient d'une plante quelconque du voisinage : les plants ressembleront à moitié à celle-ci." % [state.cost("garder_graines"), hero, int(state.cfg.get("graines_gardees", 2)), state.plant_name(lab_pick)], func() -> void:
			var err: String = state.keep_seeds(lab_pick)
			if err == "":
				Sfx.cue(self, "recolter")
				lab_seed = AtelierState.variety_key(state.seed_variety_of(lab_pick))
			_after_lab(err))
	keep.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	right.add_child(keep)


func _lab_cross(v: VBoxContainer) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	for k: String in ["lab_a", "lab_b"]:
		var id: int = int(get(k))
		var col: Control = _lab_vignette(k, id, 110)
		var l: Label = UiStyle.serif_label(state.plant_name(id) if id >= 0 else "Parent %s" % ("A" if k == "lab_a" else "B"), 16, UiStyle.TITLE if id >= 0 else UiStyle.TEXT_DIM, 600)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(l)
		if id >= 0:
			var lt: Label = UiStyle.serif_label(state.plant_latin(id), 13, UiStyle.ACCENT, 400, true)
			lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			col.add_child(lt)
		col.add_child(_lab_button("Changer", "", "Labo_Parent_" + ("A" if k == "lab_a" else "B"), false, "Revenir au choix des parents", func() -> void:
			lab_step = 2
			_after_lab("")))
		row.add_child(col)
		if k == "lab_a":
			var x: Label = UiStyle.serif_label("×", 40, UiStyle.ACCENT)
			x.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(x)
	if lab_a < 0 or lab_b < 0:
		v.add_child(_lab_label("Deux plantes de la même espèce, qui ont fleuri cette année : l'une donne le pollen, l'autre la fleur. La descendance tourne autour de la moyenne des parents.", 14, UiStyle.TEXT_DIM, true))
		return
	var why: String = state.cross_problem(lab_a, lab_b)
	var esp: String = String(state.plant(lab_a)["espece"])
	var hero: String = state.place_hero(String(state.plant(lab_a)["lieu"]))
	if why == "" and state.time_left(hero) < state.cost("croiser"):
		why = "%s n'a plus le temps cette semaine." % hero
	# Le geste d'abord, toujours visible ; la prévision dessous, défilante.
	var act: HBoxContainer = HBoxContainer.new()
	act.add_theme_constant_override("separation", 12)
	act.add_child(AtelierIcons.value("temps", "%d" % state.cost("croiser"), 15)[0])
	var cb: Button = _lab_button("Croiser", "fleur", "Labo_Croiser", why != "",
		"Coûte %d unités du temps de %s ; donne %d sachets de graines" % [state.cost("croiser"), hero, int(state.cfg.get("graines_croisement", 3))], func() -> void:
			var err: String = state.cross(lab_a, lab_b)
			if err == "":
				Sfx.cue(self, "trait")
				lab_a = -1
				lab_b = -1
				lab_step = 1
				state.save()
				_show_variety(state.varietes.back())
				return
			_after_lab(err))
	cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act.add_child(cb)
	v.add_child(act)
	if why != "":
		v.add_child(_lab_label(why, 14, UiStyle.URGENT, true))
	if String(state.plant(lab_b)["espece"]) == esp:
		var both: bool = state.is_studied(lab_a) and state.is_studied(lab_b)
		var ct: Label = UiStyle.serif_label("Ce qu'on attend de la descendance" if both else "Étudie les deux parents pour prévoir la descendance.", 15, UiStyle.TEXT, 600 if both else 400, not both)
		ct.tooltip_text = "Le point : la moyenne des parents. La bande : là où tombe le plus souvent la descendance. Les traits dans la moyenne ne sont pas listés." if both else ""
		ct.mouse_filter = Control.MOUSE_FILTER_PASS
		v.add_child(ct)
		var pred: Dictionary = state.cross_prediction(lab_a, lab_b)
		var mid: Dictionary = {}
		var sd: float = 0.0
		for k: String in pred.keys():
			mid[k] = (pred[k] as Array)[0]
			sd = float((pred[k] as Array)[1])
		var sc: ScrollContainer = ScrollContainer.new()
		sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var g: GridContainer = _gene_grid(esp, mid, both, {}, sd, both)
		g.name = "Labo_Prevision"
		g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(g)
		v.add_child(sc)


## Icône d'un trait (rameau de l'arbre des gènes).
const RAMEAU_ICONS: Dictionary = {"Fleurs": "fleur", "Fruits": "fruit", "Feuilles": "planter", "Silhouette": "vigueur", "Écorce": "tailler", "Rythme": "semaine", "Résistances": "gel"}


## L'onglet Modifier, visuel (§6.14) : on choisit un trait ouvert (une carte par trait, avec son icône), on voit
## « ce sachet → la variété visée » dessiné d'après le moteur, on choisit le sens avec les mots du trait. Le labo modifie
## un sachet de graines (choisi à droite), jamais une plante.
func _lab_edit(v: VBoxContainer) -> void:
	var key: String = _current_lab_seed()
	lab_seed = key
	var sv: Dictionary = state.variety(key)
	if sv.is_empty():
		v.add_child(_lab_label("Le labo modifie des graines, pas une plante. Garde des graines d'une plante qui a fleuri (bouton « Garder des graines », dans sa zone ou dans l'onglet Étudier) : son sachet apparaît à droite. On le modifie, et on obtient une nouvelle variété, en sachets.", 16, UiStyle.TEXT_DIM, true))
		var why_g: String = state.keep_seeds_problem(lab_pick) if lab_pick >= 0 else "Choisis d'abord une plante dans l'onglet Étudier."
		if lab_pick >= 0 and not state.plant(lab_pick).is_empty():
			v.add_child(_lab_button("Garder des graines de %s · %d" % [state.plant_name(lab_pick), state.cost("garder_graines")], "semer", "Labo_GarderGraines", why_g != "", why_g, func() -> void:
				var err: String = state.keep_seeds(lab_pick)
				if err == "":
					Sfx.cue(self, "recolter")
					lab_seed = AtelierState.variety_key(state.seed_variety_of(lab_pick))
				_after_lab(err)))
		return
	var mother: int = int(sv.get("mere", -1))
	var p: Dictionary = {"espece": String(sv["espece"]), "lieu": String(state.plant(mother).get("lieu", ""))}
	var espece: String = String(p["espece"])
	var axes: Array = state.heredity_axes(espece).filter(func(a: Dictionary) -> bool: return state.is_open(String(a["id"])))
	if lab_axis == "" or not lab_axis in axes.map(func(a: Dictionary) -> String: return String(a["id"])):
		lab_axis = String(axes[0]["id"]) if not axes.is_empty() else ""
	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	var left: Control = _lab_vignette("pick", mother, 160)
	left.size_flags_stretch_ratio = 0.30
	row.add_child(left)
	var right: VBoxContainer = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 5)
	row.add_child(right)
	var title: Label = UiStyle.serif_label(String(sv["nom"]), 22, UiStyle.ACCENT)
	title.name = "Labo_SachetNom"
	title.tooltip_text = "%s. %d sachet%s dans la grainothèque ; modifier en prend un." % [state.variety_origin(sv).substr(0, 1).to_upper() + state.variety_origin(sv).substr(1), int(state.stock.get(key, 0)), "s" if int(state.stock.get(key, 0)) > 1 else ""]
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	right.add_child(title)
	if not state.seed_known(key):
		right.add_child(_lab_label("On ne modifie que des graines qu'on connaît : étudie d'abord %s, la plante sur laquelle ces graines ont été gardées." % state.plant_name(mother), 15, UiStyle.TEXT_DIM, true))
		right.add_child(_lab_button("Étudier %s · %d" % [state.plant_name(mother), state.cost("etudier")], "vigueur", "Labo_Etudier", false, "", func() -> void: _after_lab(state.study(mother))))
		return
	# L'établi du génome : l'hélice du sachet (une perle par caractère de l'espèce), la réglette du trait choisi,
	# l'aperçu avant / après. Il se met à jour sur place : choisir un trait ou un sens ne reconstruit pas l'onglet.
	var now: Dictionary = state.seed_values(key)
	var loci: Array = []
	for a: Dictionary in state.heredity_axes(espece):
		var k: String = String(a["id"])
		var open: bool = state.is_open(k)
		var rameau: String = String(a.get("rameau", ""))
		var l: Dictionary = {"id": k, "label": String(a["label"]), "color": GENE_COLORS.get(rameau, Color(0.8, 0.8, 0.6)), "icon": String(RAMEAU_ICONS.get(rameau, "vigueur")),
			"open": open, "plus": String(a.get("plus", "")), "moins": String(a.get("moins", "")), "now": now, "help": String(AXIS_HELP.get(k, ""))}
		if open:
			var ap: Dictionary = state.edit_seed_preview(key, k, 1.0)
			var am: Dictionary = state.edit_seed_preview(key, k, -1.0)
			l["after_plus"] = ap
			l["after_minus"] = am
			l["pv_now"] = state.trait_preview(espece, now)
			l["pv_plus"] = state.trait_preview(espece, ap)
			l["pv_minus"] = state.trait_preview(espece, am)
			l["dist_plus"] = state.distance(espece, ap)
			l["dist_minus"] = state.distance(espece, am)
		loci.append(l)
	var gb: GenomeBench = GenomeBench.new()
	gb.name = "Labo_Etabli"
	gb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gb.setup(loci, lab_axis, lab_sign, state._probe.heredity_max_sigma(), state.lab_bound(), state._probe.heredity_edit_max_sigma())
	right.add_child(gb)
	if lab_axis == "":
		return
	var one: GridContainer = GridContainer.new()
	one.columns = 3
	one.add_theme_constant_override("h_separation", 14)
	one.add_child(UiStyle.serif_label("Distance à l'espèce", 13, UiStyle.TEXT_DIM))
	var dn: Dictionary = state.distance(espece, now)
	var gauge: DistanceGauge = DistanceGauge.new(float(dn["distance"]), float(dn["distance"]))
	gauge.name = "Labo_Distance"
	gauge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gauge.mouse_filter = Control.MOUSE_FILTER_PASS
	one.add_child(gauge)
	var dl: Label = UiStyle.serif_label("", 13, UiStyle.TEXT_DIM, 400, true)
	dl.mouse_filter = Control.MOUSE_FILTER_PASS
	one.add_child(dl)
	right.add_child(one)
	var why_l: Label = _lab_label("", 14, UiStyle.URGENT, true)
	why_l.name = "Labo_Pourquoi"
	right.add_child(why_l)
	var price: int = int(state.cfg.get("prix_modification", 20))
	var cost_row: HBoxContainer = HBoxContainer.new()
	cost_row.add_theme_constant_override("separation", 14)
	var tbox: Control = AtelierIcons.value("temps", "%d" % state.cost("modifier"), 15)[0]
	tbox.tooltip_text = "Temps de %s cette semaine" % state.seed_hero(key)
	tbox.mouse_filter = Control.MOUSE_FILTER_PASS
	cost_row.add_child(tbox)
	var cbox: Control = AtelierIcons.value("credits", "bon" if state.bons > 0 else "%d" % price, 15)[0]
	cbox.name = "Labo_Prix"
	cbox.tooltip_text = "Payé par le bon de modification acheté au bilan." if state.bons > 0 else "Crédits (%d avec un bon de modification, à l'achat spécial du bilan)" % state.special_price("modifier")
	cbox.mouse_filter = Control.MOUSE_FILTER_PASS
	cost_row.add_child(cbox)
	right.add_child(cost_row)
	var left_n: int = state.edits_left()
	var lbox: Label = UiStyle.serif_label("%d / %d cette semaine" % [left_n, int(state.lab().get("par_semaine", 1))], 13, UiStyle.TEXT_DIM)
	lbox.name = "Labo_Cadence"
	lbox.tooltip_text = "Modifications encore possibles cette semaine.\n" + _edit_rule_text()
	lbox.mouse_filter = Control.MOUSE_FILTER_PASS
	cost_row.add_child(lbox)
	var go_b: Button = _lab_button("Modifier le génome", "temperature", "Labo_Modifier", true, "", func() -> void: pass)
	for c: Dictionary in go_b.pressed.get_connections():
		go_b.pressed.disconnect(c["callable"])
	go_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cost_row.add_child(go_b)
	var refresh: Callable = func() -> void:
		_edit_refresh(key, espece, gb, gauge, dl, why_l, go_b, dn, price)
	gb.axis_picked.connect(func(id: String) -> void:
		lab_axis = id
		Sfx.cue(self, "clic")
		refresh.call())
	gb.sign_picked.connect(func(sg: float) -> void:
		lab_sign = sg
		Sfx.cue(self, "clic")
		refresh.call())
	gb.locked_picked.connect(func(_id: String) -> void: _show_genes())
	go_b.pressed.connect(func() -> void: _open_chamber(key, espece, loci))
	go_b.text = "Ouvrir l'éditeur de génome"
	refresh.call()


## L'éditeur de génome en 3D, plein écran (GenomeChamber) : on y choisit le trait et le sens, on voit pousser côte
## à côte la plante du sachet et celle du sachet modifié, et la modification s'y joue.
var chamber: GenomeChamber


func _open_chamber(key: String, espece: String, loci: Array) -> void:
	if chamber != null and is_instance_valid(chamber):
		chamber.queue_free()
	chamber = GenomeChamber.new()
	add_child(chamber)
	chamber.setup(state, key, loci, lab_axis, lab_sign)
	_chamber_status(key, espece)
	chamber.axis_picked.connect(func(id: String) -> void:
		lab_axis = id
		Sfx.cue(self, "clic")
		_chamber_status(key, espece))
	chamber.sign_picked.connect(func(sg: float) -> void:
		lab_sign = sg
		Sfx.cue(self, "clic")
		_chamber_status(key, espece))
	chamber.closed.connect(func() -> void:
		chamber.queue_free()
		chamber = null
		_after_lab(""))
	chamber.edit_requested.connect(func() -> void:
		var err: String = state.edit_seed(key, lab_axis, lab_sign)
		if err != "":
			_chamber_status(key, espece, err)
			return
		state.save()
		_refresh()
		var nv: Dictionary = state.varietes.back()
		chamber.play_edit(String(nv["nom"]) + (" (une curiosité de laboratoire, sans graines)" if bool(nv.get("curiosite", false)) else ""), func() -> void: pass))
	chamber.result_b.pressed.connect(func() -> void:
		lab_step = 1
		chamber.queue_free()
		chamber = null
		state.save()
		_show_variety(state.varietes.back()))


## Le pupitre de l'éditeur : la distance à l'espèce, la raison d'un refus, ce que coûte la modification.
func _chamber_status(key: String, espece: String, err: String = "") -> void:
	if chamber == null:
		return
	var l: Dictionary = chamber.locus()
	var info: String = ""
	if not l.is_empty() and bool(l["open"]):
		var dn: Dictionary = state.distance(espece, state.seed_values(key))
		var da: Dictionary = l["dist_plus"] if lab_sign > 0.0 else l["dist_minus"]
		info = "Distance à l'espèce : %s → %s écart-type%s." % [UiStyle.num(float(dn["distance"]), 1), UiStyle.num(float(da["distance"]), 1), "s" if float(da["distance"]) >= 2.0 else ""]
		if bool(da["curiosite"]):
			info += " Au-delà de la borne de l'espèce : la variété serait une curiosité de laboratoire, sans graines."
	var why: String = err if err != "" else state.edit_seed_problem(key)
	var price: Array = ["credits", "bon", "Payé par le bon de modification acheté au bilan."] if state.bons > 0 else ["credits", str(int(state.cfg.get("prix_modification", 20))), "Crédits (%d avec un bon de modification, à l'achat spécial du bilan)" % state.special_price("modifier")]
	var items: Array = [["temps", str(state.cost("modifier")), "Temps de %s cette semaine" % state.seed_hero(key)], price, ["semer", "1", "Un sachet de « %s »" % state.seed_name(key)]]
	chamber.set_status(info, why if why != "" and err == "" and why.begins_with("Pas") else why, items, why == "")


## Après un choix de trait ou de sens dans l'établi : la jauge, la phrase de distance, le refus éventuel et le bouton,
## sans reconstruire l'onglet.
func _edit_refresh(key: String, espece: String, gb: GenomeBench, gauge: DistanceGauge, dl: Label, why_l: Label, go_b: Button, dn: Dictionary, price: int) -> void:
	var l: Dictionary = gb.locus(lab_axis)
	if l.is_empty() or not bool(l["open"]):
		return
	var da: Dictionary = l["dist_plus"] if lab_sign > 0.0 else l["dist_minus"]
	var t: float = gb.target()
	var cur: float = gb.current()
	gauge.now = float(dn["distance"])
	gauge.after = float(da["distance"])
	gauge.queue_redraw()
	gauge.tooltip_text = ("Le trait le plus éloigné de l'espèce fixe la distance : ici, %s.\n" % state.axis_label(espece, String(da.get("axe", ""))).to_lower() if String(da.get("axe", "")) != "" else "") + "À gauche du trait, une variété de l'espèce : on la sème, on la plante, elle concourt. Au-delà, on sort de l'espèce : c'est une curiosité de laboratoire, gardée dans la vitrine du labo, sans graines."
	var curious: bool = bool(da["curiosite"]) and not is_equal_approx(t, cur)
	var far: String = String(da.get("axe", ""))
	var far_txt: String = (" · " + state.axis_label(espece, far).to_lower()) if far != "" and far != lab_axis and not curious else ""
	dl.text = "%d %% → %d %%%s%s" % [int(round(100.0 * float(dn["distance"]))), int(round(100.0 * float(da["distance"]))), " · curiosité" if curious else "", far_txt]
	dl.add_theme_color_override("font_color", Color(0.62, 0.36, 0.72) if curious else UiStyle.on(UiStyle.TEXT_DIM))
	dl.name = "Labo_Curiosite" if curious else "Labo_DistanceTexte"
	dl.tooltip_text = "Trop loin de l'espèce : ce sera une curiosité de laboratoire. Elle ira dans la vitrine du labo, sans graines : on ne pourra ni la semer ni la planter." if curious else ""
	var why: String = state.edit_seed_problem(key)
	if why == "" and is_equal_approx(t, cur):
		why = "Déjà au plus loin dans ce sens."
	why_l.text = why
	why_l.visible = why != ""
	go_b.disabled = why != ""
	go_b.tooltip_text = why if why != "" else (("Prend un sachet, coûte %d unités de temps et %d crédits ; une curiosité de laboratoire, sans graines" % [state.cost("modifier"), price]) if bool(da["curiosite"]) else ("Prend un sachet, coûte %d unités de temps et %d crédits ; donne %d sachets de la variété nouvelle" % [state.cost("modifier"), price, int(state.cfg.get("graines_croisement", 3))]))


## Une valeur génétique en mots, avec les mots du trait (« un peu plus précoce », « dans la moyenne »).
static func _trait_words(ax: Dictionary, v: float) -> String:
	var a: float = absf(v)
	if a < 0.5:
		return "dans la moyenne"
	var w: String = String(ax["plus"] if v > 0.0 else ax["moins"])
	if w == "":
		return _gene_words(String(ax["id"]), v)
	return ("nettement : " if a >= 1.5 else "un peu : ") + w


## Montre une variété nouvelle à la grainothèque : son sachet choisi (sa fiche dit d'où elle vient et ce qui la
## distingue), ou la vitrine du labo pour une curiosité, qui n'a pas de graines.
func _show_variety(x: Dictionary) -> void:
	var key: String = AtelierState.variety_key(x)
	stock_group = "graines" if state.is_bed_species(key) else "plants"
	stock_pick = "" if bool(x.get("curiosite", false)) else key
	shop_msg = ""
	go("grainotheque")


## La vitrine du labo, au bas de la grainothèque : les curiosités (trop loin de l'espèce pour vivre au jardin,
## sans graines), ce qui les distingue au survol.
func _stock_vitrine() -> void:
	var cur: Array = state.varietes.filter(func(x: Dictionary) -> bool: return bool(x.get("curiosite", false)))
	if cur.is_empty():
		return
	side_box.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	side_box.add_child(UiStyle.caps_label("Vitrine du labo", 13, Color(0.62, 0.40, 0.72)))
	for x: Dictionary in cur:
		var l: Array = AtelierIcons.value("vigueur", String(x["nom"]), 15, UiStyle.TEXT_DIM, 20)
		(l[0] as Control).name = "Labo_Vitrine_%d" % int(x["id"])
		(l[0] as Control).tooltip_text = "Curiosité de laboratoire, trop loin de l'espèce pour vivre au jardin : pas de graines.\n" + _distinct_text(String(x["espece"]), x["z"])
		(l[0] as Control).mouse_filter = Control.MOUSE_FILTER_PASS
		side_box.add_child(l[0])


## Écart des plants d'une variété autour de sa valeur attendue.
func _probe_sd(n: int) -> float:
	return TreeSim.new().heredity_segregation_sd(n)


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
		var b: Button = UiStyle.button(state.plant_name(id), 16, HORIZONTAL_ALIGNMENT_LEFT)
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
			ob.add_item("%s (%d)" % [state.seed_name(sp), int(state.stock[sp])])
		left.add_child(ob)
		var sb: Button = UiStyle.button("Semer / planter · %d" % state.cost("semer"), 16, HORIZONTAL_ALIGNMENT_CENTER)
		sb.name = "Semer_" + z
		sb.icon = AtelierIcons.texture("semer")
		sb.add_theme_constant_override("icon_max_width", 22)
		sb.pressed.connect(func() -> void:
			var err: String = state.sow(z, String(choices[ob.selected]))
			if err == "":
				zone_pick = int(state.live_plants(z)[-1]["id"])
				Sfx.cue(self, "semer")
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
	box.add_child(UiStyle.serif_label(state.plant_name(id), 24, UiStyle.ACCENT))
	var latin_l: Label = UiStyle.serif_label(state.plant_latin(id), 15, UiStyle.TEXT_DIM, 400, true)
	latin_l.name = "Latin_%d" % id
	box.add_child(latin_l)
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
	var sale_t: String = state.plant_sale_text(id)
	if sale_t != "":
		var sr: Array = AtelierIcons.value("credits", sale_t, 14, UiStyle.ACCENT, 20)
		(sr[0] as Control).name = "Vente_%d" % id
		(sr[1] as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		(sr[1] as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		(sr[1] as Label).custom_minimum_size = Vector2(520, 0)
		box.add_child(sr[0])
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for a: Array in state.actions_for(p):
		var act: String = String(a[0])
		var b: Button = UiStyle.button("%s · %d" % [a[1], state.cost(act)], 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Action_%d_%s" % [id, act]
		b.icon = AtelierIcons.texture("semer" if act == "garder_graines" else act)
		b.add_theme_constant_override("icon_max_width", 22)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = state.time_left(hero) < state.cost(act)
		b.tooltip_text = "Coûte %d unité%s du temps de %s" % [state.cost(act), "s" if state.cost(act) > 1 else "", hero]
		if act == "garder_graines":
			# Un sachet au nom de cette plante dans la grainothèque ; le labo pourra le modifier.
			var why_g: String = state.keep_seeds_problem(id)
			b.disabled = why_g != ""
			b.tooltip_text = why_g if why_g != "" else "%s ; donne %d sachets « Graines de %s » dans la grainothèque. Le pollen vient d'une plante quelconque du voisinage : les plants ressembleront à moitié à celle-ci. Le labo pourra modifier ces graines." % [b.tooltip_text, int(state.cfg.get("graines_gardees", 2)), state.plant_name(id)]
		b.pressed.connect(func() -> void:
			var err_act: String = state.act(id, act)
			if err_act == "":
				Sfx.cue(self, String(ACT_SFX.get(act, "clic")))
			_after_zone(err_act))
		grid.add_child(b)
	var proj: Button = UiStyle.button("Projeter", 15, HORIZONTAL_ALIGNMENT_LEFT)
	proj.icon = AtelierIcons.texture("temperature")
	proj.add_theme_constant_override("icon_max_width", 22)
	proj.pressed.connect(func() -> void:
		sim_pick = id
		sim_result = {}
		go("simulateur"))
	grid.add_child(proj)
	var plate_b: Button = UiStyle.button("Planche", 15, HORIZONTAL_ALIGNMENT_LEFT)
	plate_b.name = "Planche_%d" % id
	plate_b.icon = AtelierIcons.texture("fleur")
	plate_b.add_theme_constant_override("icon_max_width", 22)
	plate_b.tooltip_text = "La planche botanique de cette plante : son port, sa feuille, sa fleur, ses cernes et ce qui la distingue de l'espèce."
	plate_b.pressed.connect(_open_plant_plate.bind(id))
	grid.add_child(plate_b)
	var view: Button = UiStyle.button("Voir en 3D", 15, HORIZONTAL_ALIGNMENT_LEFT)
	view.name = "Zone_3D"
	view.pressed.connect(func() -> void:
		var copy: TreeSim = state.copy_for_view(id)
		if copy != null:
			_open_3d(copy))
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


# ------------------------------------------- arbre des gènes -------------------------------------
# §6.14 : les Traits en sept rameaux (ce qu'on voit sur la plante), puis les Parentés et les Alliances (à venir).
# Un trait se TROUVE (une plante étudiée qui le porte de façon marquée), puis s'OUVRE contre des points de gènes ;
# ouvert, on peut le modifier au laboratoire. Les points viennent de réussites observées (Line ou Carl).

const GENE_TREE_PATH: String = "res://data/atelier/arbre_genes.json"


static func _gene_tree_data() -> Dictionary:
	var f: FileAccess = FileAccess.open(GENE_TREE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var d: Variant = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}


## Couleur de chaque famille de traits, des Parentés et des Alliances (l'arbre des gènes dessiné).
const GENE_COLORS: Dictionary = {"Fleurs": Color(0.95, 0.55, 0.72), "Fruits": Color(0.93, 0.36, 0.30), "Feuilles": Color(0.46, 0.80, 0.34),
	"Silhouette": Color(0.88, 0.76, 0.46), "Écorce": Color(0.82, 0.50, 0.32), "Rythme": Color(0.99, 0.78, 0.30), "Résistances": Color(0.50, 0.76, 0.98),
	"Parentés": Color(0.74, 0.56, 0.96), "Alliances": Color(0.36, 0.84, 0.78)}
const GENE_GROUP_TEXT: Dictionary = {
	"traits": "Les caractères que tu peux modifier dans l'éditeur de génome (onglet Modifier du labo). Tu les découvres en jouant : fais étudier au labo une plante qui porte un caractère de façon marquée, puis ouvre-le ici avec des points de gènes.",
	"parentes": "Croiser deux espèces proches du même genre.",
	"alliances": "Ce que le domaine de Line apporte à celui de Carl, et l'inverse.",
}

var gene_view: GeneTreeView
var gene_card: VBoxContainer
## Largeur fixe de la fiche à gauche de l'arbre des gènes.
const GENE_CARD_W: float = 280.0


## Les branches de l'arbre pour la vue : les rameaux des Traits (data/atelier/arbre_genes.json, états de la partie),
## puis les Parentés et les Alliances (à venir).
func _gene_branches() -> Array:
	var data: Dictionary = _gene_tree_data()
	var traits: Dictionary = {}
	for a: Dictionary in state.all_traits():
		traits[String(a["id"])] = a
	var out: Array = []
	for r: Dictionary in data.get("rameaux", []):
		var leaves: Array = []
		for t: Dictionary in r.get("traits", []):
			var axis: String = String(t.get("axe", ""))
			if axis == "" or not traits.has(axis):
				leaves.append({"key": "venir:" + String(t.get("nom", "?")), "label": String(t.get("nom", "?")), "state": "venir", "axis": "", "group": "traits"})
			elif state.is_open(axis):
				leaves.append({"key": axis, "label": String(traits[axis]["label"]), "state": "ouvert", "axis": axis, "group": "traits"})
			elif state.is_found(axis):
				var f: Dictionary = state.genes["trouves"][axis]
				leaves.append({"key": axis, "label": String(traits[axis]["label"]), "state": "trouve", "axis": axis, "group": "traits",
					"sub": "Trouvé sur %s, le %s." % [String(f.get("nom", "")), state.date_text(int(f.get("j", 0)))]})
			else:
				leaves.append({"key": axis, "label": String(traits[axis]["label"]), "state": "atrouver", "axis": axis, "group": "traits"})
		var nom: String = String(r["nom"])
		out.append({"key": nom, "label": nom, "icon": String(r.get("icone", "vigueur")), "color": GENE_COLORS.get(nom, UiStyle.ACCENT), "group": "traits", "leaves": leaves})
	for sec: Array in [["Parentés", "parentes", "planter"], ["Alliances", "alliances", "reputation"]]:
		var leaves2: Array = []
		for n: String in data.get(String(sec[1]), []):
			leaves2.append({"key": "%s:%s" % [sec[1], n], "label": n, "state": "venir", "axis": "", "group": String(sec[1])})
		out.append({"key": String(sec[0]), "label": String(sec[0]), "icon": String(sec[2]), "color": GENE_COLORS[String(sec[0])], "group": String(sec[1]), "leaves": leaves2})
	return out


func _show_genes() -> void:
	# L'arbre des gènes garde sa nuit (fond forêt, couleurs vives) : la fenêtre se construit hors du mode papier.
	UiStyle.paper = false
	_show_genes_dark()
	UiStyle.paper = true


func _show_genes_dark() -> void:
	modal_width = minf(1220.0, size.x - 60.0)
	_open("L'arbre des gènes")
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	modal_box.add_child(row)
	# Largeurs fixes : la fiche ne s'élargit jamais avec son texte (tout y passe à la ligne), l'arbre garde sa place.
	gene_card = VBoxContainer.new()
	gene_card.name = "Genes_Fiche"
	gene_card.custom_minimum_size = Vector2(GENE_CARD_W, 0)
	gene_card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	gene_card.clip_contents = true
	gene_card.add_theme_constant_override("separation", 8)
	row.add_child(gene_card)
	gene_view = GeneTreeView.new()
	gene_view.name = "Genes_Traits"
	gene_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gene_view.custom_minimum_size = Vector2(modal_width - GENE_CARD_W - 40.0, clampf(size.y - 200.0, 430.0, 640.0))
	gene_view.setup(_gene_branches(), state.gene_points(), state.trait_price())
	gene_view.hovered.connect(func(n: Dictionary) -> void:
		_gene_card(n if not n.is_empty() else gene_view.node_at(gene_view.selected)))
	gene_view.picked.connect(_gene_card)
	row.add_child(gene_view)
	_gene_card({})
	_fit_modal_later()


## La fiche à gauche de l'arbre : le bourgeon survolé ou choisi (et, pour un trait trouvé, le bouton pour l'ouvrir) ;
## sans bourgeon, ce qu'est l'arbre et la liste des réussites.
func _gene_card(n: Dictionary) -> void:
	var was: bool = UiStyle.paper
	UiStyle.paper = false
	_gene_card_dark(n)
	UiStyle.paper = was


func _gene_card_dark(n: Dictionary) -> void:
	if gene_card == null:
		return
	for c: Node in gene_card.get_children():
		gene_card.remove_child(c)
		c.queue_free()
	var add_caps: Callable = func(t: String, px: int, col: Color) -> void:
		var c: Label = UiStyle.caps_label(t, px, col)
		c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.custom_minimum_size.x = 0
		gene_card.add_child(c)
	var add_text: Callable = func(t: String, px: int, col: Color, it: bool) -> Label:
		var l: Label = UiStyle.serif_label(t, px, col, 400, it)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		gene_card.add_child(l)
		return l
	if n.is_empty():
		add_text.call("Survole un bourgeon pour le lire ; clique pour le garder ici.", 15, UiStyle.TEXT, true)
		add_text.call("Chaque bourgeon est un caractère (couleur des fleurs, port pleureur…) que tu pourras modifier dans l'éditeur de génome, onglet Modifier du labo. Pour en découvrir un, fais étudier en jouant une plante qui le porte de façon marquée : il apparaît ici, et tu l'ouvres avec des points de gènes. Les points se gagnent avec les réussites de Line et de Carl.", 13, UiStyle.TEXT_DIM, true)
		gene_card.add_child(UiStyle.rule(UiStyle.LINE_DIM))
		add_caps.call("Réussites", 13, UiStyle.ACCENT)
		var sc: ScrollContainer = ScrollContainer.new()
		sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		gene_card.add_child(sc)
		var list: VBoxContainer = VBoxContainer.new()
		list.name = "Genes_Reussites"
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 6)
		sc.add_child(list)
		var jal: Array = (state.genes.get("jalons", {}) as Dictionary).values()
		jal.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["j"]) > int(b["j"]))
		if jal.is_empty():
			var l0: Label = UiStyle.serif_label("Pas encore de réussite. Étudier une plante, croiser, accomplir une demande : chaque première fois rapporte des points.", 13, UiStyle.TEXT_DIM, 400, true)
			l0.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			list.add_child(l0)
		for e: Dictionary in jal:
			var hero: String = String(e.get("heros", ""))
			var l: Label = UiStyle.serif_label("%s · %s : %s  +%d" % [hero, String(e.get("texte", "")), String(e.get("detail", "")), int(e.get("points", 0))], 13, UiStyle.TEXT, 400, false)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.add_theme_color_override("font_color", Color(HERO_COLORS.get(hero, UiStyle.TEXT)).lerp(UiStyle.TEXT, 0.5))
			list.add_child(l)
		return
	var col: Color = n.get("color", UiStyle.ACCENT)
	var kind: String = String(n.get("kind", ""))
	var st: String = String(n.get("state", ""))
	var t: Label = add_text.call(String(n.get("label", "")), 24, col.lightened(0.2), false)
	t.name = "Genes_Fiche_Titre"
	var d: Dictionary = n.get("data", {})
	match kind:
		"root":
			add_text.call("Tout part d'ici. En haut, les Traits : ce qu'on voit sur la plante. À gauche, les Parentés ; à droite, les Alliances.", 14, UiStyle.TEXT, true)
		"hub":
			var leaves: Array = d.get("leaves", [])
			var no: int = leaves.filter(func(l: Dictionary) -> bool: return String(l["state"]) == "ouvert").size()
			var nf: int = leaves.filter(func(l: Dictionary) -> bool: return String(l["state"]) == "trouve").size()
			add_caps.call("%d ouvert%s · %d trouvé%s · %d en tout" % [no, "s" if no > 1 else "", nf, "s" if nf > 1 else "", leaves.size()], 12, col)
			add_text.call(String(GENE_GROUP_TEXT.get(String(d.get("group", "traits")), "")), 14, UiStyle.TEXT, true)
		_:
			var words: Dictionary = {"ouvert": "Ouvert", "trouve": "Trouvé, prêt à ouvrir", "atrouver": "À trouver", "venir": "À venir"}
			add_caps.call(String(words.get(st, "")), 12, col if st != "venir" else UiStyle.TEXT_DIM)
			var axis: String = String(d.get("axis", ""))
			var group: String = String(d.get("group", "traits"))
			if axis != "":
				add_text.call(String(AXIS_HELP.get(axis, "")), 14, UiStyle.TEXT, true)
			elif group != "traits":
				add_text.call(String(GENE_GROUP_TEXT.get(group, "")), 14, UiStyle.TEXT, true)
			match st:
				"ouvert":
					add_text.call("Tu peux le modifier dans l'éditeur de génome, onglet Modifier du labo.", 13, UiStyle.TEXT_DIM, true)
				"trouve":
					add_text.call(String(d.get("sub", "")), 13, UiStyle.TEXT_DIM, true)
					var ok: bool = state.gene_points() >= state.trait_price()
					var b: Button = UiStyle.button("Ouvrir · %d points" % state.trait_price(), 16, HORIZONTAL_ALIGNMENT_CENTER)
					b.name = "Gene_Ouvrir_" + axis
					b.disabled = not ok
					b.tooltip_text = "" if ok else "Il faut %d points de gènes." % state.trait_price()
					b.pressed.connect(func() -> void: _gene_open(axis))
					if ok:
						SunHover.attach(b)
					gene_card.add_child(b)
					if not ok:
						add_text.call("Il te faut %d points de gènes (tu en as %d)." % [state.trait_price(), state.gene_points()], 13, UiStyle.URGENT, true)
				"atrouver":
					add_text.call("Pas encore découvert. En jouant, fais étudier au labo des plantes de différentes espèces : dès qu'une plante porte ce caractère de façon marquée, il apparaît ici, prêt à être ouvert.", 13, UiStyle.TEXT_DIM, true)
				_:
					add_text.call("Arrive dans une prochaine version du jeu.", 13, UiStyle.TEXT_DIM, true)


## Ouvrir un trait trouvé depuis la fiche : l'arbre s'allume jusqu'à lui.
func _gene_open(axis: String) -> void:
	var err: String = state.open_trait(axis)
	state.save()
	if err == "":
		Sfx.cue(self, "trait")
	if err != "":
		_gene_card(gene_view.node_at(gene_view.node_index(axis)))
		var l: Label = UiStyle.serif_label(err, 13, UiStyle.URGENT, 400, true)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		gene_card.add_child(l)
		return
	gene_view.setup(_gene_branches(), state.gene_points(), state.trait_price())
	gene_view.selected = gene_view.node_index(axis)
	gene_view.burst(axis)
	_gene_card(gene_view.node_at(gene_view.selected))
	_refresh()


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
	# Papier ou nuit selon le mode courant (l'arbre des gènes s'ouvre de nuit).
	(modal.find_child("Atelier_Carte", true, false) as PanelContainer).add_theme_stylebox_override("panel", UiStyle.panel_box(0.95))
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
	if place == "journal":
		# Le journal n'a rien d'autre que sa fenêtre : la fermer ramène à la planche d'où on l'a ouvert.
		go(_before_journal if _before_journal != "journal" else "atelier")
		return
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
	if id.begins_with("lieu_"):
		_go_place(id.trim_prefix("lieu_"))
		return
	if id.begins_with("arbre_"):
		parc_pick = id.trim_prefix("arbre_")
		_fill_side()
		_parc_show_card()
		return
	match id:
		"line", "carl", "grainotheque", "simulateur", "demandes", "journal", "laboratoire", "carte", "parc":
			go(id)
		"genes":
			_show_genes()


## Un lieu de la carte : la planche de l'atelier où il mène, ou une fenêtre qui dit ce qu'on y fera plus tard.
func _go_place(id: String) -> void:
	var l: Dictionary = state.map_place(id)
	if l.is_empty() or not state.place_open(l):
		return
	if l.has("edition"):
		arena_ed = String(l["edition"])
		go("arene")
		return
	if l.has("planche"):
		go(String(l["planche"]))
		return
	modal_width = 640.0
	_open(String(l["nom"]))
	_text(String(l.get("a_venir", "")))
	var b: Button = UiStyle.button("Revenir à la carte", 16, HORIZONTAL_ALIGNMENT_CENTER)
	b.name = "Carte_Revenir"
	b.pressed.connect(_close)
	modal_box.add_child(b)


# --------------------------------------- le Parc des Vieux Arbres ---------------------------------
# La planche du Parc (atelier/parc, ou sa planche de repli tant qu'elle n'est pas peinte) et, dans le panneau, les
# vieux arbres : les étudier, récolter leurs graines anciennes (partie.json, `parc`).

## Le vieil arbre choisi dans le panneau du Parc.
var parc_pick: String = ""


func _parc_art() -> String:
	var art: String = String(state.parc_cfg().get("planche", "atelier/parc"))
	if Game.load_art(art) == null:
		art = String(state.parc_cfg().get("planche_repli", ART_HUB))
	return art


## Les vieux arbres cliquables sur la planche (ceux qui ont une « zone » dans les données, quand la planche est peinte).
func _parc_pois() -> Array:
	var out: Array = []
	if Game.load_art(String(state.parc_cfg().get("planche", "atelier/parc"))) == null:
		return out
	for a: Dictionary in state.old_trees():
		if a.has("zone"):
			out.append({"id": "arbre_" + String(a["id"]), "etiquette": String(a["nom"]), "zone": a["zone"]})
	return out


func _fill_parc_side() -> void:
	var hero: String = state.parc_hero()
	side_box.add_child(UiStyle.serif_label(String(state.parc_cfg().get("titre", "Le Parc des Vieux Arbres")), 26, UiStyle.TITLE))
	_side_text("Les plus vieux arbres de %s. On ne les plante pas, on ne les arrache pas : %s les étudie et récolte leurs graines." % [String(state.cfg.get("ville", "Clairsève")), hero], 14, UiStyle.TEXT_DIM, true)
	side_box.add_child(AtelierIcons.value("temps", "%s : %d/%d cette semaine" % [hero, state.time_left(hero), state.budget(hero)], 15)[0])
	side_box.add_child(UiStyle.rule())
	var trees: Array = state.old_trees()
	if trees.is_empty():
		_side_text("Aucun vieil arbre dans les données.")
		return
	if parc_pick == "" or state.old_tree(parc_pick).is_empty():
		parc_pick = String(trees[0]["id"])
	for a: Dictionary in trees:
		var id: String = String(a["id"])
		var tag: String = " · étudié" if state.old_tree_studied(id) else ""
		var b: Button = UiStyle.button(String(a["nom"]) + tag, 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Parc_Arbre_" + id
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.tooltip_text = "%s, %d ans%s" % [ContestEdition.common_name(String(a["espece"])), state.old_tree_age(id), " : étudié" if tag != "" else ""]
		b.icon = AtelierIcons.texture("vigueur")
		b.add_theme_constant_override("icon_max_width", 20)
		b.toggle_mode = true
		b.button_pressed = id == parc_pick
		b.pressed.connect(func() -> void:
			parc_pick = id
			_fill_side()
			_parc_show_card())
		side_box.add_child(b)
	side_box.add_child(UiStyle.rule())
	_parc_card(parc_pick, hero)


## La fiche d'un vieil arbre : ce qu'on en sait, l'étude, la récolte des graines anciennes.
func _parc_card(id: String, hero: String) -> void:
	var a: Dictionary = state.old_tree(id)
	var espece: String = String(a["espece"])
	var card: VBoxContainer = VBoxContainer.new()
	card.name = "Parc_Carte"
	card.add_theme_constant_override("separation", 8)
	side_box.add_child(card)
	card.add_child(UiStyle.serif_label(String(a["nom"]), 22, UiStyle.ACCENT))
	card.add_child(UiStyle.serif_label("%s · %d ans" % [ContestEdition.common_name(espece), state.old_tree_age(id)], 14, UiStyle.TEXT_DIM, 400, true))
	var msg: Label = UiStyle.serif_label("", 14, UiStyle.URGENT, 400, true)
	msg.name = "Parc_Message"
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var studied: bool = state.old_tree_studied(id)
	if not studied:
		var t: Label = UiStyle.serif_label("Étudier ce vieil arbre (%d temps de %s) : tu lis ses traits, et s'il porte un trait rare, il rejoint l'arbre des gènes." % [state.cost("etudier"), hero], 14, UiStyle.TEXT, 400, false)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(t)
		var sb: Button = UiStyle.button("Étudier · %d" % state.cost("etudier"), 16, HORIZONTAL_ALIGNMENT_CENTER)
		sb.name = "Parc_Etudier"
		sb.icon = AtelierIcons.texture("vigueur")
		sb.add_theme_constant_override("icon_max_width", 22)
		sb.disabled = state.time_left(hero) < state.cost("etudier")
		sb.tooltip_text = "Coûte %d unité du temps de %s" % [state.cost("etudier"), hero]
		sb.pressed.connect(func() -> void: _after_parc(state.study_old(id)))
		card.add_child(sb)
		card.add_child(msg)
		return
	var dt: Label = UiStyle.serif_label(_distinct_text(espece, state.old_tree_values(id)), 15, UiStyle.ACCENT, 400, true)
	dt.name = "Parc_Distingue"
	dt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(dt)
	var rare: Array = state.old_tree_rare(id)
	if not rare.is_empty():
		var names: Array = []
		for ax: Dictionary in state.heredity_axes(espece):
			if String(ax["id"]) in rare:
				names.append("« %s »" % String(ax["label"]).to_lower())
		var rl: Label = UiStyle.serif_label("Trait%s rare%s relevé%s au Parc : %s." % ["s" if rare.size() > 1 else "", "s" if rare.size() > 1 else "", "s" if rare.size() > 1 else "", ", ".join(names)], 14, UiStyle.TEXT, 400, false)
		rl.name = "Parc_Rares"
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(rl)
	card.add_child(UiStyle.rule(UiStyle.LINE_DIM))
	var v: Dictionary = state.old_variety(id)
	var vname: String = String(v.get("nom", a.get("variete", a["nom"])))
	var n: int = int(state.parc_cfg().get("sachets", 2))
	var ht: Label = UiStyle.serif_label("Récolter des graines anciennes (%d temps de %s, une fois par an) : %d sachets de la variété « %s » dans la grainothèque. Les graines viennent d'une pollinisation par d'autres arbres : en moyenne, les plants portent ses traits à moitié." % [state.cost("graines_anciennes"), hero, n, vname], 14, UiStyle.TEXT, 400, false)
	ht.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(ht)
	var why: String = state.harvest_old_problem(id)
	var hb: Button = UiStyle.button("Récolter des graines · %d" % state.cost("graines_anciennes"), 16, HORIZONTAL_ALIGNMENT_CENTER)
	hb.name = "Parc_Graines"
	hb.icon = AtelierIcons.texture("semer")
	hb.add_theme_constant_override("icon_max_width", 22)
	hb.disabled = why != ""
	hb.tooltip_text = why if why != "" else "Coûte %d unité du temps de %s" % [state.cost("graines_anciennes"), hero]
	hb.pressed.connect(func() -> void: _after_parc(state.harvest_old(id)))
	card.add_child(hb)
	if why != "" and not state.time_left(hero) < state.cost("graines_anciennes"):
		card.add_child(UiStyle.serif_label(why, 13, UiStyle.TEXT_DIM, 400, true))
		(card.get_child(card.get_child_count() - 1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not v.is_empty():
		var key: String = "%s@%d" % [espece, int(v["id"])]
		var zone: String = _zone_for(key)
		var go_b: Button = UiStyle.button("Aller semer · %d sachet%s" % [int(state.stock.get(key, 0)), "s" if int(state.stock.get(key, 0)) > 1 else ""], 15, HORIZONTAL_ALIGNMENT_CENTER)
		go_b.name = "Parc_Semer"
		go_b.disabled = int(state.stock.get(key, 0)) <= 0
		go_b.pressed.connect(func() -> void:
			go(String(_lieu(zone).get("domaine", "carl")))
			open_zone(zone))
		card.add_child(go_b)
	card.add_child(msg)


func _after_parc(err: String) -> void:
	state.save()
	_refresh()
	_fill_side()
	var msg: Label = side_box.find_child("Parc_Message", true, false) as Label
	if msg != null:
		msg.text = err
	_parc_show_card()


## Fait défiler le panneau jusqu'à la fiche de l'arbre choisi (la liste des arbres peut la pousser hors de l'écran).
func _parc_show_card() -> void:
	await get_tree().process_frame
	var card: Control = side_box.find_child("Parc_Carte", true, false) as Control
	if card != null and is_instance_valid(card):
		(side.get_child(0) as ScrollContainer).ensure_control_visible(card)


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
	_quick_bought.clear()
	state.save()
	Sfx.cue(self, "semaine")
	if (last_week.get("demandes", []) as Array).any(func(l: String) -> bool: return l.begins_with("Demande accomplie")):
		Sfx.cue(self, "objectif")
	if place != "bilan":
		_before_week = place
	go("bilan")
	if String(last_week.get("labo", "")) != "":
		_play_lab_scene(state.labo)
	_show_next_jury()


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


## Les scènes du récit (data/atelier/recit.json) avec leurs répliques : celles d'une scène déjà en jeu sont lues dans
## partie.json (« source »), les autres dans le fichier. Renvoie [{…scène, lignes, choix?}].
func story_scenes() -> Array:
	var f: FileAccess = FileAccess.open("res://data/atelier/recit.json", FileAccess.READ)
	if f == null:
		return []
	var d: Variant = JSON.parse_string(f.get_as_text())
	if not d is Dictionary:
		return []
	var out: Array = []
	for sc: Dictionary in (d as Dictionary).get("scenes", []):
		var e: Dictionary = sc.duplicate(true)
		var src: String = String(sc.get("source", ""))
		if src == "choix_b":
			var ch: Dictionary = state.lab(1).get("choix", {})
			e["lignes"] = ch.get("avant", [])
			var opts: Array = []
			for o: Dictionary in ch.get("options", []):
				opts.append({"texte": String(o["texte"]), "effet": "La voie de l'acte II : son labo, son carnet, ses lieux sur la carte."})
			e["choix"] = {"question": String(ch.get("note", "")), "options": opts, "note": String(ch.get("note", ""))}
		elif src.begins_with("arrivee:"):
			var parts: PackedStringArray = src.split(":")
			for k: int in state.labs().size():
				if String(state.lab(k).get("id", "")) == parts[1]:
					var a: Variant = state.lab(k).get("arrivee", [])
					e["lignes"] = (a as Dictionary).get(parts[2], []) if a is Dictionary else a
		out.append(e)
	return out


## DENDRO_ATELIER_RECIT_DIR=<dossier> : joue chaque scène du récit dans le présentateur, une image par réplique
## (<id>_<nn>.png) et une pour le choix (<id>_choix.png), et écrit recit_resolu.json (les scènes et leurs répliques).
func _shoot_story(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var scenes: Array = story_scenes()
	var only: String = OS.get_environment("DENDRO_ATELIER_RECIT_SCENE")
	var jf: FileAccess = FileAccess.open(dir.path_join("recit_resolu.json"), FileAccess.WRITE)
	jf.store_string(JSON.stringify({"scenes": scenes, "personnages": state.cfg.get("personnages", {})}, "\t"))
	jf.close()
	for sc: Dictionary in scenes:
		if only != "" and String(sc["id"]) != only:
			continue
		var panel: StoryPanel = StoryPanel.new()
		add_child(panel)
		panel.setup(String(sc.get("acte", "")), String(sc.get("titre", "")), String(sc.get("planche", ART_HUB)), state.cfg.get("personnages", {}))
		var lines: Array = sc.get("lignes", [])
		for n: int in lines.size():
			panel.show_upto(lines, n)
			for fr: int in 4:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(dir.path_join("%s_%02d.png" % [String(sc["id"]), n]))
		if sc.has("choix"):
			var opts: Array = []
			var ol: Array = (sc["choix"] as Dictionary).get("options", [])
			for k: int in ol.size():
				opts.append({"i": k, "texte": String(ol[k]["texte"])})
			panel.show_choices(opts, String((sc["choix"] as Dictionary).get("note", "")))
			for fr: int in 4:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(dir.path_join("%s_choix.png" % String(sc["id"])))
		panel.queue_free()
		print("[recit] %s : %d répliques" % [String(sc["id"]), lines.size()])


func _shot(path: String) -> void:
	for i: int in 4:
		await get_tree().process_frame
	if OS.get_environment("DENDRO_ATELIER_RECIT_DIR") != "":
		await _shoot_story(OS.get_environment("DENDRO_ATELIER_RECIT_DIR"))
		get_tree().quit()
		return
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
		# DENDRO_ATELIER_JURY=1 : tout ce qui peut concourir est inscrit, puis la fenêtre du jour du jury s'ouvre.
		var jury_shot: bool = OS.get_environment("DENDRO_ATELIER_JURY") == "1"
		if jury_shot:
			for e: Dictionary in state.contest_entries():
				for q: Dictionary in state.contest_eligible(e["categorie"]):
					state.contest_toggle(String(e["cle"]), int(q["id"]))
		for w: int in 16:
			state.end_week()
		# DENDRO_ATELIER_NIVEAU=<0..2> : le labo du récit (par défaut le dernier, qui permet tout).
		state.labo = int(OS.get_environment("DENDRO_ATELIER_NIVEAU")) if OS.get_environment("DENDRO_ATELIER_NIVEAU") != "" else state.labs().size() - 1
		_refresh()
		# DENDRO_ATELIER_CARNET=1 : le carnet déplié ; DENDRO_ATELIER_SCENE=<n> : la n-ième réplique de la scène d'arrivée.
		if OS.get_environment("DENDRO_ATELIER_CARNET") == "1":
			for e: Dictionary in state.contest_entries():
				if String(e["etat"]) == "inscriptions":
					state.contest_signup(String(e["cle"]))
					break
			_toggle_carnet()
		# DENDRO_ATELIER_CHOIX=1 : le choix B attend sa réponse ; sinon il est fait (DENDRO_ATELIER_VOIE, la Coopérative par défaut).
		state.voie_choisie = OS.get_environment("DENDRO_ATELIER_CHOIX") != "1"
		if OS.get_environment("DENDRO_ATELIER_VOIE") != "":
			state.voie = OS.get_environment("DENDRO_ATELIER_VOIE")
		if jury_shot:
			_show_next_jury.call_deferred()
		# DENDRO_ATELIER_SURVOL=<id> : un point cliquable survolé (info-bulle d'un médaillon de la carte).
		if OS.get_environment("DENDRO_ATELIER_SURVOL") != "":
			if panel == "carte":
				go(panel)
			pois.hovered = OS.get_environment("DENDRO_ATELIER_SURVOL")
			pois.queue_redraw()
		if OS.get_environment("DENDRO_ATELIER_SCENE") != "":
			_play_lab_scene(state.labo)
			for k: int in int(OS.get_environment("DENDRO_ATELIER_SCENE")):
				_next_scene_line()
		if panel == "genes":
			# L'arbre en cours de partie : toutes les plantes étudiées (trouvailles, réussites), un trait ouvert.
			for q: Dictionary in state.live_plants():
				state.used.clear()
				state.study(int(q["id"]))
			for k: String in (state.genes["trouves"] as Dictionary).keys():
				state.genes["points"] = maxi(state.gene_points(), state.trait_price() + 1)
				state.open_trait(k)
				break
		if panel == "vente":
			# Le bilan d'une semaine de vente : des semaines jouées jusqu'à une vente ; DENDRO_ATELIER_DETAIL=1 : le
			# calcul déplié.
			for i: int in 20:
				last_week = state.end_week()
				if not ((last_week["vente"] as Dictionary)["especes"] as Array).is_empty():
					break
			_sale_details = OS.get_environment("DENDRO_ATELIER_DETAIL") == "1"
			state.save()
			go("bilan")
			panel = "vente_vue"
		if panel == "acheter":
			# L'onglet Acheter de la grainothèque, après l'achat d'un sachet.
			state.credits = maxi(state.credits, 40)
			stock_group = "acheter"
			var rs: String = state.buy_seed("solanum_lycopersicum")
			shop_msg = rs if rs != "" else "Un sachet de tomate de plus dans la grainothèque."
			panel = "grainotheque"
		if panel.begins_with("zone:"):
			var z: String = panel.trim_prefix("zone:")
			go(String(_lieu(z).get("domaine", "line")))
			open_zone(z)
		else:
			_on_poi(panel)
		# DENDRO_ATELIER_TIRAGE=1 : la scène du tirage de la première édition (état final).
		if OS.get_environment("DENDRO_ATELIER_TIRAGE") == "1" and not state.contest_entries().is_empty():
			_show_draw(String(state.contest_entries()[0]["cle"]), false)
		if panel == "laboratoire":
			var tom: Array = state.live_plants("potager").filter(func(q: Dictionary) -> bool: return String(q["espece"]) == "solanum_lycopersicum")
			var cer: Array = state.live_plants("verger").filter(func(q: Dictionary) -> bool: return String(q["espece"]) == "prunus_avium")
			var pair: Array = cer if cer.size() >= 2 else tom
			if pair.size() >= 2:
				lab_a = int(pair[0]["id"])
				lab_b = int(pair[1]["id"])
				lab_pick = lab_a
				state.used.clear()
				state.study(lab_a)
				state.study(lab_b)
				lab_tab = OS.get_environment("DENDRO_ATELIER_LABO") if OS.get_environment("DENDRO_ATELIER_LABO") != "" else "croiser"
				lab_step = int(OS.get_environment("DENDRO_ATELIER_ETAPE")) if OS.get_environment("DENDRO_ATELIER_ETAPE") != "" else 3
				if OS.get_environment("DENDRO_ATELIER_AXE") != "":
					lab_axis = OS.get_environment("DENDRO_ATELIER_AXE")
					if not state.is_open(lab_axis):
						(state.genes["ouverts"] as Array).append(lab_axis)
				if lab_tab in ["modifier", "varietes"]:
					# Des graines gardées sur le parent A (même hors floraison, pour la capture) : le sachet à modifier.
					var sv: Dictionary = state._seed_variety_for(lab_a)
					lab_seed = AtelierState.variety_key(sv)
					state.stock[lab_seed] = maxi(int(state.stock.get(lab_seed, 0)), int(state.cfg.get("graines_gardees", 2)))
				# DENDRO_ATELIER_Z=<trait>=<valeur> : la valeur génétique du sachet choisi, ou de la plante (capture de la jauge).
				var zset: PackedStringArray = OS.get_environment("DENDRO_ATELIER_Z").split("=")
				if zset.size() == 2:
					var zt: Dictionary = state.variety(lab_seed).get("z", state.plant(lab_pick)["z"])
					zt[zset[0]] = float(zset[1])
				if OS.get_environment("DENDRO_ATELIER_CHAMBRE") != "":
					# L'éditeur de génome en 3D ; « modifier » : la modification en train de se jouer.
					lab_tab = "modifier"
					lab_step = 3
					_fill_side()
					await _render_lab()
					var mb: Button = scene_layer.find_child("Labo_Modifier", true, false) as Button
					if mb != null:
						mb.pressed.emit()
					await get_tree().create_timer(float(OS.get_environment("DENDRO_ATELIER_POUSSE")) if OS.get_environment("DENDRO_ATELIER_POUSSE") != "" else 6.5).timeout
					if OS.get_environment("DENDRO_ATELIER_CHAMBRE") == "modifier" and chamber != null:
						state.credits = maxi(state.credits, 50)
						state.used.clear()
						chamber.edit_requested.emit()
						await get_tree().create_timer(float(OS.get_environment("DENDRO_ATELIER_TEMPS")) if OS.get_environment("DENDRO_ATELIER_TEMPS") != "" else 2.0).timeout
						# Fige la scène à cet instant (le temps du jeu s'arrête ; la capture attend des images).
						Engine.time_scale = 0.0
				if lab_tab == "varietes":
					state.cross(lab_a, lab_b)
					state.used.clear()
					state.edit_seed(lab_seed, "precocite", 1.0)
				_fill_side()
				_render_lab()
		if panel == "parc":
			# DENDRO_ATELIER_ARBRE=<id> : ce vieil arbre, étudié (le premier par défaut) ; DENDRO_ATELIER_GRAINES=1 : ses graines récoltées.
			var arb: String = OS.get_environment("DENDRO_ATELIER_ARBRE")
			parc_pick = arb if arb != "" else String(state.old_trees()[0]["id"])
			state.used.clear()
			state.study_old(parc_pick)
			if OS.get_environment("DENDRO_ATELIER_GRAINES") == "1":
				state.harvest_old(parc_pick)
			_refresh()
			_fill_side()
			for f: int in 3:
				await get_tree().process_frame
			_parc_show_card()
		if panel == "simulateur":
			sim_pick = int(state.live_plants("potager")[0]["id"])
			sim_result = state.forecast(sim_pick, state.day + 42)
			sim_result["date"] = state.date_text(state.day + 42)
			_fill_side()
			_render_sim_screen()
		# DENDRO_ATELIER_GENE=<clé> : choisit ce bourgeon de l'arbre des gènes (sa fiche à gauche).
		if OS.get_environment("DENDRO_ATELIER_GENE") != "" and gene_view != null:
			for f: int in 3:
				await get_tree().process_frame
			gene_view.selected = gene_view.node_index(OS.get_environment("DENDRO_ATELIER_GENE"))
			_gene_card(gene_view.node_at(gene_view.selected))
		# DENDRO_ATELIER_DEFIL=<px> : fait défiler la fenêtre ouverte (capture du bas de l'arbre des gènes).
		if OS.get_environment("DENDRO_ATELIER_DEFIL") != "":
			for f: int in 4:
				await get_tree().process_frame
			var msc: ScrollContainer = modal.find_child("Atelier_Scroll", true, false) as ScrollContainer
			if msc != null:
				msc.scroll_vertical = int(OS.get_environment("DENDRO_ATELIER_DEFIL"))
		for i: int in 120:
			await get_tree().process_frame
			if not _vig_busy and i > 20:
				break
		if gene_view != null and modal.visible:
			# L'arbre des gènes pousse depuis la graine à l'ouverture : la capture attend qu'il soit en place.
			await get_tree().create_timer(float(OS.get_environment("DENDRO_ATELIER_POUSSE")) if OS.get_environment("DENDRO_ATELIER_POUSSE") != "" else 1.8).timeout
	if OS.get_environment("DENDRO_ATELIER_3D") == "1":
		# Ouvre la copie 3D du premier arbre du verger ; la scène 3D fait sa propre capture (DENDRO_SHOT).
		for w: int in 10:
			state.end_week()
		Game.open_plant_view(state.copy_for_view(int(state.live_plants("verger")[0]["id"])), "res://atelier.tscn", String(state.cfg.get("region", "pres")))
		return
	for i: int in 8:
		await get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		var img: Image = get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		print("[atelier] capture %d -> %s" % [img.save_png(path), path])
	get_tree().quit()

# --------------------------------------------- les arènes : les concours --------------------------
# Une arène par édition (partie.json, `carte` : les lieux à « edition » ; `concours`) : on y voit le tirage de
# l'année, on y inscrit ses plantes, le jury s'y tient, puis le résultat. La planche est celle de l'édition.

## L'édition de l'arène ouverte (« ete », « automne », « hiver »).
var arena_ed: String = "ete"
## La planche où revenir après le dernier jury (le bilan de la semaine, ou l'arène).
var _jury_return: String = ""


func _arena_edition() -> Dictionary:
	for ed: Dictionary in state.contest_cfg().get("editions", []):
		if String(ed["id"]) == arena_ed:
			return ed
	return {}


func _arena_art() -> String:
	var art: String = String(_arena_edition().get("planche", ""))
	return art if art != "" and Game.load_art(art) != null else ART_HUB


## Le concours de l'arène ouverte (une entrée de contest_entries), ou {}.
func _arena_entry() -> Dictionary:
	for e: Dictionary in state.contest_entries():
		if String(e["edition"]["id"]) == arena_ed:
			return e
	return {}


## La prochaine catégorie où la plante `id` est inscrite et pas encore jugée.
func _next_jury_of(id: int) -> Dictionary:
	for e: Dictionary in state.contest_entries():
		if String(e["etat"]) == "inscriptions" and id in state.contest_registered(String(e["cle"])):
			return e
	return {}


func _fill_arena_side() -> void:
	var ed: Dictionary = _arena_edition()
	side_box.add_child(UiStyle.serif_label(_place_title(), 26, UiStyle.TITLE))
	side_box.add_child(UiStyle.caps_label(String(ed.get("titre", "")), 13, UiStyle.ACCENT))
	_side_text("Inscris jusqu'à %d plantes de la famille tirée ; le jour du jury, présentes-en une." % int(state.contest_cfg().get("par_categorie", 3)), 15, UiStyle.TEXT_DIM, true)
	side_box.add_child(UiStyle.rule())
	# Les résultats des années passées dans cette arène.
	var any: bool = false
	for key: String in (state.concours.get("jury", {}) as Dictionary).keys():
		if key.get_slice(":", 1) != arena_ed or not (state.jury_result(key) as Dictionary).has("notes"):
			continue
		any = true
		var d: Dictionary = state._contest_def(key)
		var l: Label = _side_text("An %d, %s : %s" % [int(d["annee"]) - int(state.cfg.get("annee_base", 100)) + 1, String(d["categorie"].get("titre", "")), _jury_line(state.jury_result(key))], 14)
		l.name = "Arene_Total"
	if not any:
		_side_text("Pas encore de résultat ici.", 15)


## Le nom de l'arène ouverte (le lieu de la carte qui y mène).
func _place_title() -> String:
	return _place_title_of(arena_ed)


func _place_title_of(ed_id: String) -> String:
	for l: Dictionary in (state.cfg.get("carte", {}) as Dictionary).get("lieux", []):
		if String(l.get("edition", "")) == ed_id:
			return String(l["nom"])
	return ed_id


# ------------------------------------------------ cartes -----------------------------------------
# Les cartes des concours : papier ivoire, cadre doré, illustration peinte (art/cartes/<id>) dans un filet doré,
# le titre dans un cartouche vert et or. Le tirage est une scène : Ève Aluation, deux éventails de cartes (les
# cartes retirées par l'arène en sépia sombre), la carte tirée qui sort de l'éventail et se retourne.

const CARD_PAPER: Color = Color(0.95, 0.91, 0.82)
const CARD_GOLD: Color = Color(0.74, 0.58, 0.24)
const CARD_GREEN: Color = Color(0.17, 0.27, 0.16)
const CARD_TINT: Dictionary = {"familles": Color(0.55, 0.66, 0.45), "criteres": Color(0.50, 0.60, 0.76)}
const SEPIA_SHADER: String = """
shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float g = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(vec3(g * 0.95, g * 0.78, g * 0.58) * 0.68, c.a);
}
"""
var _sepia: ShaderMaterial = null


func _sepia_material() -> ShaderMaterial:
	if _sepia == null:
		var sh: Shader = Shader.new()
		sh.code = SEPIA_SHADER
		_sepia = ShaderMaterial.new()
		_sepia.shader = sh
	return _sepia


func _card_box(bg: Color, border: Color, bw: int, radius: int, margin: float) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb


## Une carte de `w` pixels de large (hauteur 1,5 w). `etat` : "" ; "tiree" (lueur dorée) ; "retiree" (sépia sombre).
func _contest_card(c: Dictionary, kind: String, w: float, etat: String = "") -> PanelContainer:
	var h: float = round(w * 1.5)
	var p: PanelContainer = PanelContainer.new()
	p.name = "Carte_" + String(c.get("id", "?"))
	p.custom_minimum_size = Vector2(w, h)
	p.size = Vector2(w, h)
	p.pivot_offset = Vector2(w, h) * 0.5
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = _card_box(CARD_PAPER, CARD_GOLD, int(maxf(2.0, w * 0.03)), int(maxf(3.0, w * 0.07)), maxf(3.0, w * 0.06))
	sb.shadow_color = Color(1.0, 0.85, 0.4, 0.7) if etat == "tiree" else Color(0, 0, 0, 0.35)
	sb.shadow_size = int(w * 0.09) if etat == "tiree" else int(maxf(2.0, w * 0.03))
	p.add_theme_stylebox_override("panel", sb)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", int(maxf(2.0, w * 0.04)))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(v)
	# L'illustration dans un filet doré.
	var frame: PanelContainer = PanelContainer.new()
	frame.add_theme_stylebox_override("panel", _card_box(CARD_GREEN, CARD_GOLD, int(maxf(1.0, w * 0.015)), int(maxf(2.0, w * 0.03)), maxf(1.0, w * 0.015)))
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(frame)
	var art: Texture2D = Game.load_art("cartes/" + String(c.get("id", "")))
	var pic: Control
	if art != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = art
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic = tr
	else:
		var cr: ColorRect = ColorRect.new()
		cr.color = CARD_TINT.get(kind, CARD_GOLD)
		pic = cr
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(pic)
	# Le cartouche du titre (ni au dos ni sur les petites cartes des éventails : l'illustration suffit).
	if kind in ["familles", "criteres"] and w >= 80.0:
		var cart: PanelContainer = PanelContainer.new()
		cart.add_theme_stylebox_override("panel", _card_box(CARD_GREEN, CARD_GOLD, int(maxf(1.0, w * 0.012)), int(maxf(2.0, w * 0.04)), maxf(2.0, w * 0.03)))
		cart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var t: Label = UiStyle.serif_label(String(c.get("titre", "")), int(clampf(w * 0.09, 9.0, 22.0)), Color(0.98, 0.86, 0.52), 600)
		# Or clair sur le vert, même en mode papier (UiStyle.on assombrirait le titre).
		t.add_theme_color_override("font_color", Color(0.99, 0.90, 0.60))
		t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
		t.add_theme_constant_override("shadow_offset_y", 1)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(w * 0.78, round(w * 0.24))
		cart.add_child(t)
		v.add_child(cart)
		if etat == "retiree":
			t.modulate = Color(0.55, 0.47, 0.38)
	if etat == "retiree":
		p.material = _sepia_material()
		v.use_parent_material = true
		frame.use_parent_material = true
		pic.use_parent_material = true
	return p


## Le dos d'une carte (art/cartes/dos).
func _card_back(w: float) -> PanelContainer:
	var p: PanelContainer = _contest_card({"id": "dos", "titre": ""}, "", w)
	p.name = "Carte_dos"
	return p


## La scène du tirage (une couche par-dessus tout l'écran) ; null quand elle est fermée.
var draw_scene: CanvasLayer = null


func _close_draw() -> void:
	if draw_scene != null:
		draw_scene.queue_free()
		draw_scene = null
	pois.enabled = true


## Le tirage d'une édition. `animate` : les éventails s'ouvrent, la carte tirée en sort et se retourne ; sinon
## l'état final d'emblée (captures, auto-test).
func _show_draw(key: String, animate: bool) -> void:
	var d: Dictionary = state._contest_def(key)
	var cat: Dictionary = d["categorie"]
	if not cat.has("critere"):
		return
	_close_draw()
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "Tirage"
	layer.layer = 20
	add_child(layer)
	draw_scene = layer
	var sz: Vector2 = get_viewport_rect().size
	var root: Control = Control.new()
	root.size = sz
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(root)
	pois.enabled = false
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.05, 0.06, 0.04, 0.80)
	dim.size = sz
	root.add_child(dim)
	var cards_layer: Control = Control.new()
	cards_layer.name = "Tirage_Cartes"
	cards_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	cards_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(cards_layer)
	var big: float = minf(190.0, sz.y * 0.25)
	var slots: Array = [Vector2(sz.x * 0.30, sz.y * 0.25), Vector2(sz.x * 0.70, sz.y * 0.25)]
	var ex: Array = cat.get("exclut", [])
	# L'animation appartient à la scène du tirage : fermée avant la fin, ses étapes ne s'exécutent plus.
	var tw: Tween = layer.create_tween() if animate else null
	var k: int = 0
	for kind: String in ["familles", "criteres"]:
		var drawn: Dictionary = cat["famille" if kind == "familles" else "critere"]
		var deck_cards: Array = state.cards(kind)
		var n: int = deck_cards.size()
		var small: float = minf(66.0, sz.y * 0.09)
		var centre: Vector2 = Vector2(slots[k].x, sz.y * 0.50)
		var spread: float = deg_to_rad(6.5 if n > 8 else 9.0)
		var radius: float = small * 4.0
		var drawn_node: Control = null
		var drawn_fan_pos: Vector2 = Vector2.ZERO
		for i: int in n:
			var c: Dictionary = deck_cards[i]
			var is_drawn: bool = String(c["id"]) == String(drawn["id"])
			var node: PanelContainer = _contest_card(c, kind, small, "retiree" if String(c["id"]) in ex else "")
			cards_layer.add_child(node)
			var ang: float = (float(i) - float(n - 1) * 0.5) * spread
			var pos: Vector2 = centre + Vector2(sin(ang), -cos(ang)) * radius + Vector2(0, radius) - node.size * 0.5
			if is_drawn:
				drawn_node = node
				drawn_fan_pos = pos
			if animate:
				node.position = centre - node.size * 0.5 + Vector2(0, 40)
				node.rotation = 0.0
				node.modulate.a = 0.0
				tw.parallel().tween_property(node, "position", pos, 0.45).set_delay(0.03 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(node, "rotation", ang, 0.45).set_delay(0.03 * i)
				tw.parallel().tween_property(node, "modulate:a", 1.0, 0.25).set_delay(0.03 * i)
				if i == 0:
					tw.parallel().tween_callback(func() -> void: Sfx.cue(self, "eventail"))
			else:
				node.position = pos
				node.rotation = ang
		# La carte tirée : elle sort de l'éventail, puis la grande carte se retourne à sa place.
		var front: PanelContainer = _contest_card(drawn, kind, big, "tiree")
		front.name = "Tirage_" + kind
		front.position = slots[k] - front.size * 0.5
		cards_layer.add_child(front)
		if animate:
			var back: PanelContainer = _card_back(big)
			back.position = front.position
			back.scale = Vector2(0, 1)
			cards_layer.add_child(back)
			front.scale = Vector2(0, 1)
			tw.tween_interval(0.35)
			if drawn_node != null:
				tw.tween_property(drawn_node, "position", drawn_fan_pos + Vector2(0, -small * 0.6), 0.25)
				tw.parallel().tween_property(drawn_node, "scale", Vector2(1.25, 1.25), 0.25)
				tw.tween_property(drawn_node, "modulate:a", 0.0, 0.2)
			tw.tween_property(back, "scale", Vector2(1, 1), 0.18)
			tw.tween_interval(0.25)
			tw.tween_property(back, "scale", Vector2(0, 1), 0.16)
			tw.tween_callback(func() -> void: Sfx.cue(self, "carte"))
			tw.tween_property(front, "scale", Vector2(1, 1), 0.16)
			if kind == "criteres":
				tw.tween_callback(func() -> void: Sfx.cue(self, "carte_tiree"))
		elif drawn_node != null:
			drawn_node.modulate.a = 0.35
		k += 1
	# Ève Aluation annonce le tirage dans un bandeau de dialogue sur toute la largeur, en bas (il couvre la barre du
	# bas : le seul bouton à cliquer est le sien).
	var band_h: float = clampf(sz.y * 0.24, 150.0, 210.0)
	var box: DialogueBox = DialogueBox.new()
	box.name = "Tirage_Dialogue"
	box.set_paper("texture_carnet")
	box.position = Vector2(16, sz.y - band_h - 12)
	box.size = Vector2(sz.x - 32, band_h)
	box.custom_minimum_size = box.size
	box.advanced.connect(_close_draw)
	root.add_child(box)
	var who: Dictionary = state.speaker("eve")
	var fam: Dictionary = cat["famille"]
	var cri: Dictionary = cat["critere"]
	var said: String = "Ce concours mettra à l'honneur %s : %s Et le jury primera %s : %s" % [String(fam["titre"]).to_lower(), _lower_first(_sentence(String(fam.get("texte", "")))), _critere_phrase(String(cri["titre"])), _lower_first(_sentence(String(cri.get("texte", ""))))]
	var ok: Button = UiStyle.button("Continuer", 16, HORIZONTAL_ALIGNMENT_CENTER)
	ok.name = "Tirage_Continuer"
	ok.size = Vector2(150, 40)
	ok.position = Vector2(sz.x - 16 - 24 - ok.size.x, sz.y - 12 - 18 - ok.size.y)
	ok.pressed.connect(_close_draw)
	root.add_child(ok)
	var say: Callable = func() -> void:
		if not is_instance_valid(box):
			return
		box.show_line({"qui": "eve", "texte": said}, String(who.get("nom", "Ève Aluation")), "gauche", String(who.get("portrait", "personnages/eve_aluation")))
		box._hint.visible = false  # le bouton Continuer est dans le bandeau
	box.set_meta("replique", said)
	if animate:
		box.modulate.a = 0.0
		ok.modulate.a = 0.0
		tw.tween_callback(say)
		tw.tween_property(box, "modulate:a", 1.0, 0.3)
		tw.parallel().tween_property(ok, "modulate:a", 1.0, 0.3)
	else:
		say.call()
	UiStyle.focus_later(ok)


## Une phrase terminée par un point.
static func _sentence(t: String) -> String:
	t = t.strip_edges()
	if t == "":
		return ""
	return t if t.ends_with(".") or t.ends_with("!") or t.ends_with("?") else t + "."


## « La plus large » → « la plus large » ; « Fleurs bleues » → « les fleurs bleues ».
static func _critere_phrase(titre: String) -> String:
	var l: String = titre.to_lower()
	for art: String in ["la ", "le ", "les ", "l'"]:
		if l.begins_with(art):
			return l
	return "les " + l


## La fiche du concours de l'arène, posée sur sa planche.
func _scene_arena() -> void:
	var r: Rect2 = _art_rect(Rect2(0.06, 0.14, 0.40, 0.72))
	var grid: GridContainer = GridContainer.new()
	grid.name = "Arene_Tableau"
	grid.columns = 1
	grid.position = r.position
	grid.size = r.size
	scene_layer.add_child(grid)
	var ink: Color = Color(0.20, 0.16, 0.10)
	var entry: Dictionary = _arena_entry()
	for e: Dictionary in ([entry] if not entry.is_empty() else []):
		var cat: Dictionary = e["categorie"]
		var key: String = String(e["cle"])
		var note: PanelContainer = _paper()
		note.name = "Arene_" + String(e["edition"]["id"])
		note.custom_minimum_size = Vector2(r.size.x, 0)
		var v: VBoxContainer = VBoxContainer.new()
		v.add_theme_constant_override("separation", 6)
		note.add_child(v)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.add_child(_portrait(String(cat.get("heros", "Line")), 36))
		var tl: Label = UiStyle.serif_label(String(cat["titre"]), 16, ink, 600)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(tl)
		v.add_child(h)
		if cat.has("critere"):
			# Les deux cartes tirées, en petit ; un clic rouvre le tirage.
			var row: HBoxContainer = HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			row.add_child(_contest_card(cat["famille"], "familles", 62.0))
			row.add_child(_contest_card(cat["critere"], "criteres", 62.0))
			var side: VBoxContainer = VBoxContainer.new()
			side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var jl: Label = UiStyle.serif_label("Jury le %s." % state.date_text(int(e["jour"])), 14, ink, 400, true)
			jl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			side.add_child(jl)
			var db: Button = UiStyle.button("Le tirage", 14, HORIZONTAL_ALIGNMENT_CENTER)
			db.name = "Arene_Tirage_" + String(e["edition"]["id"])
			db.pressed.connect(_show_draw.bind(key, true))
			side.add_child(db)
			row.add_child(side)
			v.add_child(row)
		else:
			var c: Label = UiStyle.serif_label("%s Jury le %s." % [state.contest_rules(e), state.date_text(int(e["jour"]))], 14, ink, 400, true)
			c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(c)
		var reg: Array = state.contest_registered(key)
		var names: Array = reg.map(func(id: Variant) -> String: return state.plant_name(int(id)))
		match String(e["etat"]):
			"inscriptions":
				var signed: bool = state.contest_signed(key)
				var itxt: String = ("Plantes inscrites : " + ", ".join(names) + ".") if not names.is_empty() else ("Clairsève est inscrite, sans plante choisie : le jour du jury, toutes les plantes de l'atelier admises concourront." if signed else "Clairsève n'est pas inscrite.")
				var il: Label = UiStyle.serif_label(itxt, 14, ink)
				il.name = "Arene_Etat_" + String(e["edition"]["id"])
				il.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				v.add_child(il)
				var sb: Button = UiStyle.button("Se désinscrire" if signed else "S'inscrire au concours", 15, HORIZONTAL_ALIGNMENT_CENTER)
				sb.name = "Arene_Engager_" + String(e["edition"]["id"])
				sb.pressed.connect(func() -> void:
					var err: String = state.contest_signup(key, not state.contest_signed(key))
					if err == "":
						Sfx.cue(self, "tampon")
					state.save()
					_place_scene()
					_refresh_carnet_now())
				v.add_child(sb)
				var b: Button = UiStyle.button("Choisir les plantes", 15, HORIZONTAL_ALIGNMENT_CENTER)
				b.name = "Arene_Inscrire_" + String(e["edition"]["id"])
				b.icon = AtelierIcons.texture("reputation")
				b.add_theme_constant_override("icon_max_width", 20)
				b.pressed.connect(_show_register.bind(key))
				v.add_child(b)
			"à choisir":
				var cb: Button = UiStyle.button("Choisir la plante présentée", 15, HORIZONTAL_ALIGNMENT_CENTER)
				cb.pressed.connect(_show_jury.bind(key))
				v.add_child(cb)
			_:
				var j: Dictionary = state.jury_result(key)
				var res: Label = UiStyle.serif_label(_jury_line(j), 14, Color(0.25, 0.45, 0.20) if int(j.get("rang", 2)) == 1 else ink, 600, true)
				res.name = "Arene_Resultat_" + String(e["edition"]["id"])
				res.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				v.add_child(res)
		grid.add_child(note)


static func _jury_line(j: Dictionary) -> String:
	if not j.has("notes"):
		return ""
	var a: int = roundi(float(j["notes"][0]))
	var b: int = roundi(float(j["notes"][1]))
	if int(j.get("choix", -1)) == -2:
		return "Pas d'entrée de Clairsève. Haute-Culture %d." % b
	return "%s : Clairsève %d, Haute-Culture %d." % ["Médaille d'or" if int(j.get("rang", 2)) == 1 else "Deuxième place", a, b]


## La fenêtre d'inscription : les plantes admises, à cocher (au plus « par_categorie »).
func _show_register(key: String) -> void:
	var e: Dictionary = state.contest_entry(key)
	if e.is_empty():
		return
	var cat: Dictionary = e["categorie"]
	modal_width = 640.0
	_open(String(cat["titre"]), String(cat.get("heros", "")))
	_text("%s Jury le %s. Coche jusqu'à %d plantes : le jour du jury, tu choisiras celle que tu présentes." % [state.contest_rules(e), state.date_text(int(e["jour"])), int(state.contest_cfg().get("par_categorie", 3))], 15, UiStyle.TEXT_DIM, true)
	var el: Array = state.contest_eligible(cat)
	if el.is_empty():
		var esp: Array = cat.get("especes", [])
		var which: String = ", ".join(esp.slice(0, 8).map(func(x: Variant) -> String: return ContestEdition.common_name(String(x)))) + (", …" if esp.size() > 8 else "")
		_text("Aucune plante de l'atelier ne peut encore concourir ici (espèces admises : %s). Tu peux quand même inscrire Clairsève : sème ou plante d'ici le jury, les plantes admises ce jour-là concourront." % which, 15)
		if not state.contest_signed(key):
			var sb: Button = UiStyle.button("Inscrire Clairsève sans plante", 15, HORIZONTAL_ALIGNMENT_CENTER)
			sb.name = "Arene_Engager_Fenetre"
			sb.pressed.connect(func() -> void:
				state.contest_signup(key, true)
				Sfx.cue(self, "tampon")
				state.save()
				_show_register(key)
				_place_scene()
				_refresh_carnet_now())
			modal_box.add_child(sb)
		else:
			_text("Clairsève est inscrite : ce concours est dans le carnet d'objectifs.", 15, UiStyle.ACCENT, true)
	var reg: Array = state.contest_registered(key)
	for p: Dictionary in el:
		var id: int = int(p["id"])
		var b: Button = UiStyle.button(state.plant_name(id), 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Arene_Plante_%d" % id
		b.toggle_mode = true
		b.button_pressed = id in reg
		b.pressed.connect(func() -> void:
			var err: String = state.contest_toggle(key, id)
			if err == "":
				Sfx.cue(self, "tampon")
			state.save()
			_show_register(key)
			if err != "":
				message.text = err
			_place_scene())
		modal_box.add_child(b)
	modal_box.add_child(message)


## Le jour du jury : on choisit la plante présentée parmi les inscrites, d'après ce que le jury a relevé.
func _show_next_jury() -> void:
	var w: Array = state.juries_waiting()
	if not w.is_empty():
		_show_jury(String(w[0]))


func _show_jury(key: String) -> void:
	var j: Dictionary = state.jury_result(key)
	var d: Dictionary = state._contest_def(key)
	var cat: Dictionary = d["categorie"]
	# Le jury se tient dans l'arène de l'édition : sa planche derrière la fenêtre.
	var back_to: String = place
	if place != "arene" or arena_ed != String(d["edition"].get("id", "")):
		arena_ed = String(d["edition"].get("id", ""))
		_jury_return = back_to
		go("arene")
	modal_width = 680.0
	_open("Jour du jury : %s" % String(cat.get("titre", "")), String(cat.get("heros", "")))
	var th: String = (" Thème du jury : %s." % String(j["theme"])) if String(j.get("theme", "")) != "" else ""
	_text("%s, %s.%s Le jury a relevé l'état de chaque plante inscrite. Choisis celle que tu présentes face à Haute-Culture." % [String(d["edition"].get("titre", "")), state.date_text(int(j.get("jour", state.day))), th], 15, UiStyle.TEXT_DIM, true)
	for pid: String in (j.get("mesures", {}) as Dictionary).keys():
		var m: Dictionary = j["mesures"][pid]
		var b: Button = UiStyle.button("%s : %s" % [state.plant_name(int(pid)), String(m.get("resume", ""))], 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Jury_Plante_" + pid
		b.pressed.connect(func() -> void:
			state.present(key, int(pid))
			state.save()
			_show_jury_result(key))
		modal_box.add_child(b)


func _show_jury_result(key: String) -> void:
	var j: Dictionary = state.jury_result(key)
	var d: Dictionary = state._contest_def(key)
	modal_width = 620.0
	_open(String(d["categorie"].get("titre", "")), String(d["categorie"].get("heros", "")))
	var l: Label = _text(_jury_line(j), 20, UiStyle.ACCENT)
	l.name = "Jury_Resultat"
	Sfx.cue(self, "medaille" if int(j.get("rang", 2)) == 1 else "deuxieme")
	_text("Haute-Culture présentait : %s." % String(j["rival"].get("resume", "")), 15, UiStyle.TEXT_DIM, true)
	var b: Button = UiStyle.button("Continuer", 16, HORIZONTAL_ALIGNMENT_CENTER)
	b.name = "Jury_Continuer"
	b.pressed.connect(func() -> void:
		_close()
		if state.juries_waiting().is_empty() and _jury_return != "":
			go(_jury_return)
			_jury_return = ""
		_show_next_jury())
	modal_box.add_child(b)


## La planche botanique d'une plante (PlantPlate) : une copie de la plante, son nom latin, ses parents, et ses valeurs
## génétiques si le labo l'a étudiée.
func _open_plant_plate(id: int) -> void:
	var p: Dictionary = state.plant(id)
	var copy: TreeSim = state.copy_for_view(id)
	if p.is_empty() or copy == null:
		return
	var pp: PlantPlate = PlantPlate.new()
	pp.name = "PlanchePlante"
	pp.closable = true
	pp.setup(copy, {"nom": state.plant_name(id), "latin": state.plant_latin(id), "age": state.plant_age_years(p),
		"parents": state.plant_parents_text(id), "ecarts": state.values_of(id) if state.is_studied(id) else {}})
	pp.closed.connect(pp.queue_free)
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 30
	layer.name = "PlancheCalque"
	add_child(layer)
	layer.add_child(pp)
	pp.closed.connect(layer.queue_free)
	Sfx.play_one_of(self, Sfx.PAGES, Sfx.PAGE_DB)
