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
## DENDRO_ATELIER_PANNEAU=<encyclo[:<entrée>]|encyclo_annonce|line|carl|zone:<id>|grainotheque|simulateur|demandes|journal|parc|vente|acheter> (y va après seize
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
## (La carte et l'encyclopédie n'ont pas encore d'icône peinte à elles : pas d'icône plutôt qu'une icône qui trompe.)
const BAR_ICONS: Dictionary = {"line": "planter", "carl": "fleur", "grainotheque": "semer", "simulateur": "temperature", "demandes": "reputation", "journal": "semaine", "genes": "vigueur", "carte": "carte", "encyclo": "encyclo"}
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
## Le bouton de l'encyclopédie (en haut), l'annonce des nouvelles entrées et l'entrée ouverte dans la fenêtre.
var encyclo_button: Button
var encyclo_toast: PanelContainer
var encyclo_pick: String = ""
var encyclo_tab: String = "personnages"
var time_labels: Dictionary = {}
var credit_label: Label
var rep_label: Label
var rep_box: Control
## Le bilan de la semaine montre le détail du calcul de la vente.
var _sale_details: bool = false
## Les crédits affichés en haut (ils montent jusqu'au nouveau total quand une vente arrive).
var _credits_shown: int = -1
var rank_caption: Label
## La jauge d'XP du niveau, en haut.
var xp_bar: ProgressBar
## Le rang affiché la dernière fois (-1 : pas encore affiché).
var _rank_seen: int = -1
var back_button: Button
## Les raccourcis de l'Atelier (labo, simulateur, grainothèque, gènes), au-dessus de la barre du bas, sur sa planche.
var hub_links: Control
var modal: Control
var modal_box: VBoxContainer
var modal_width: float = 900.0
## Le saut jusqu'au printemps est en cours (un seul à la fois).
var _skipping: bool = false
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
	_recit_on = OS.get_environment("DENDRO_ATELIER_SHOT") == "" or OS.get_environment("DENDRO_ATELIER_RECIT") == "1"
	_prologue_waiting = not state.choice_pending() and not state.prologue_next().is_empty() and (OS.get_environment("DENDRO_ATELIER_SHOT") == "" or OS.get_environment("DENDRO_ATELIER_PROLOGUE") == "1")
	go("atelier")
	if OS.get_environment("DENDRO_ATELIER_SHOT") == "":
		# Au retour de la vue 3D, la planche d'où on l'a ouverte ; sinon, à la reprise d'une partie, l'écran où l'on
		# l'avait quittée (pas pendant le prologue ni le choix B, qui se jouent depuis l'Atelier).
		if Game.atelier_view.is_empty() and not _prologue_waiting and not state.choice_pending():
			Game.atelier_view = state.ecran.duplicate()
		_restore_view()
	if state.choice_pending():
		# Une partie fermée avant de répondre au choix B le retrouve en rouvrant l'atelier.
		_play_lab_scene.call_deferred(state.labo)
	elif _prologue_waiting:
		play_prologue.call_deferred()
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


## Les planches où l'on revient à la reprise d'une partie (le bilan ramène à la planche d'avant la semaine).
const RESUMABLE: Array = ["atelier", "line", "carl", "grainotheque", "simulateur", "laboratoire", "demandes", "journal", "carte", "parc", "arene", "auberge"]


## Retient l'écran courant dans la partie (sauvegardé avec elle) : on y revient en rouvrant le jeu.
func _note_screen() -> void:
	var where: String = place
	if where == "bilan":
		where = _before_week if _before_week in RESUMABLE else "atelier"
	if not where in RESUMABLE:
		return
	state.ecran = {"place": where, "zone": zone_open, "sim_pick": sim_pick, "lab_tab": lab_tab, "lab_step": lab_step, "lab_pick": lab_pick, "arena_ed": arena_ed}


## Fermer la fenêtre du jeu sauvegarde la partie et l'écran où l'on est.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and state != null and OS.get_environment("DENDRO_ATELIER_SHOT") == "" and OS.get_environment("DENDRO_SELFTEST") == "":
		_note_screen()
		state.save()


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
	add_child(_hub_links())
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
	h.add_theme_constant_override("separation", 9)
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
	# Line et Carl : portrait, prénom et temps de la semaine ; un clic mène à leurs jardins (la barre du bas n'a plus
	# leurs boutons).
	for hero: String in ["Line", "Carl"]:
		var hv: HBoxContainer = HBoxContainer.new()
		hv.name = "Atelier_Heros_" + hero
		hv.add_theme_constant_override("separation", 6)
		hv.mouse_filter = Control.MOUSE_FILTER_STOP
		hv.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var por: Control = _portrait(hero, 34)
		por.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hv.add_child(por)
		var nv: VBoxContainer = VBoxContainer.new()
		nv.add_theme_constant_override("separation", -2)
		nv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var nm: Label = UiStyle.serif_label(hero, 15, HERO_COLORS.get(hero, UiStyle.TEXT).darkened(0.45), 600)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nv.add_child(nm)
		var tv: Array = AtelierIcons.value("temps", "", 15, UiStyle.TEXT, 18)
		time_labels[hero] = tv[1]
		(tv[0] as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		nv.add_child(tv[0])
		hv.add_child(nv)
		hv.tooltip_text = "%s : %s. Temps de la semaine.\nClic : aller à %s." % [hero, String(HERO_ROLE.get(hero, "")).to_lower(), "ses jardins" if hero == "Line" else "son domaine"]
		var where: String = hero.to_lower()
		hv.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				go(where))
		h.add_child(hv)
	# Les crédits, puis le niveau et sa jauge d'XP.
	var cv: Array = AtelierIcons.value("credits", "", 17, UiStyle.ACCENT)
	credit_label = cv[1]
	credit_label.name = "Atelier_Credits"
	(cv[0] as Control).tooltip_text = "Crédits. À la fin de chaque semaine, Line et Carl vendent au Marché ce qui est mûr ; le bilan de la semaine dit ce que la vente a rapporté."
	h.add_child(cv[0])
	# Le niveau (le rang de jardinier) et une jauge d'XP (la réputation) jusqu'au niveau suivant, les chiffres dedans.
	var rb: VBoxContainer = VBoxContainer.new()
	rb.add_theme_constant_override("separation", 2)
	rb.mouse_filter = Control.MOUSE_FILTER_PASS
	rank_caption = UiStyle.caps_label("", 11, UiStyle.ACCENT)
	rank_caption.name = "Atelier_Rang"
	rank_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rb.add_child(rank_caption)
	xp_bar = ProgressBar.new()
	xp_bar.name = "Atelier_XP"
	xp_bar.show_percentage = false
	xp_bar.custom_minimum_size = Vector2(130, 20)
	xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_sb: StyleBoxFlat = StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.36, 0.29, 0.18, 0.25)
	bg_sb.border_color = Color(0.55, 0.42, 0.22, 0.8)
	bg_sb.set_border_width_all(1)
	bg_sb.set_corner_radius_all(5)
	var fill_sb: StyleBoxFlat = StyleBoxFlat.new()
	fill_sb.bg_color = Color(0.74, 0.55, 0.22, 0.85)
	fill_sb.set_corner_radius_all(5)
	xp_bar.add_theme_stylebox_override("background", bg_sb)
	xp_bar.add_theme_stylebox_override("fill", fill_sb)
	rep_label = UiStyle.serif_label("", 13, UiStyle.TITLE, 600)
	rep_label.name = "Atelier_Reputation"
	rep_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rep_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rep_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rep_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_bar.add_child(rep_label)
	rb.add_child(xp_bar)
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
		_note_screen()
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
	h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	# Un seul bouton pour l'Atelier : le labo, le simulateur, la grainothèque et l'arbre des gènes s'ouvrent depuis
	# l'Atelier (sa planche et ses raccourcis), pas depuis la barre.
	back_button = UiStyle.button("L'atelier", 14, HORIZONTAL_ALIGNMENT_CENTER)
	back_button.name = "Barre_atelier"
	back_button.tooltip_text = "L'Atelier des serres : le laboratoire, le simulateur, la grainothèque et l'arbre des gènes."
	_tight(back_button)
	if AtelierIcons.texture("atelier") != null:
		back_button.icon = AtelierIcons.texture("atelier")
		back_button.add_theme_constant_override("icon_max_width", 24)
	back_button.pressed.connect(func() -> void: go("atelier"))
	h.add_child(back_button)
	# [id, libellé, actif] : les entrées « à venir » restent visibles mais inactives (comme le menu principal).
	for e: Array in [["demandes", "Demandes", true], ["journal", "Journal", true], ["carte", "Carte", true], ["encyclo", "Encyclopédie", true]]:
		var b: Button = UiStyle.button(e[1], 14, HORIZONTAL_ALIGNMENT_CENTER)
		b.name = "Barre_" + String(e[0])
		_tight(b)
		var ic: String = String(BAR_ICONS.get(String(e[0]), ""))
		if ic != "" and AtelierIcons.texture(ic) != null:
			b.icon = AtelierIcons.texture(ic)
			b.add_theme_constant_override("icon_max_width", 24)
		if String(e[0]) == "encyclo":
			encyclo_button = b
			b.tooltip_text = "Les personnages, les lieux, les événements et les plantes déjà rencontrés."
			b.pressed.connect(func() -> void: show_encyclo(""))
		elif bool(e[2]):
			b.pressed.connect(_on_poi.bind(String(e[0])))
		else:
			b.disabled = true
			b.tooltip_text = "À venir"
		h.add_child(b)
	return p


## Sur la planche de l'Atelier : ce qu'on y trouve, en boutons (en plus des zones de la peinture).
func _hub_links() -> Control:
	var p: PanelContainer = _bar_panel()
	p.name = "Atelier_Raccourcis"
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_bottom = -84
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	for e: Array in [["laboratoire", "Laboratoire", "fleur"], ["simulateur", "Simulateur", "temperature"], ["grainotheque", "Grainothèque", "semer"], ["genes", "Arbre des gènes", "vigueur"]]:
		var b: Button = UiStyle.button(e[1], 14, HORIZONTAL_ALIGNMENT_CENTER)
		b.name = "Atelier_Lien_" + String(e[0])
		_tight(b)
		if AtelierIcons.texture(String(e[2])) != null:
			b.icon = AtelierIcons.texture(String(e[2]))
			b.add_theme_constant_override("icon_max_width", 24)
		b.pressed.connect(_on_poi.bind(String(e[0])))
		h.add_child(b)
	hub_links = p
	return p


## Marges de bouton resserrées (la barre du bas tient dix boutons sur un écran de 1280 px).
static func _tight(b: Button) -> void:
	for n: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		if b.has_theme_stylebox_override(n):
			var sb: StyleBox = b.get_theme_stylebox(n).duplicate()
			sb.content_margin_left = 10.0
			sb.content_margin_right = 10.0
			b.add_theme_stylebox_override(n, sb)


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
	_check_encyclo()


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
	# Pas de « +N » volant par-dessus une fenêtre, une scène ou un jury : le chiffre du haut suffit.
	if _recit_busy():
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


## La réputation et le rang de jardinier, en haut : « Jardiniers · 120 » ; au survol, le rang suivant et comment y
## arriver. Un rang gagné se fête (petit motif, le chiffre qui pulse).
func _refresh_rank() -> void:
	var k: int = state.rank_index()
	var nx: Dictionary = state.next_rank()
	var floor_xp: int = int((state.ranks()[k] as Dictionary).get("seuil", 0))
	rank_caption.text = "Niveau %d" % (k + 1)
	if nx.is_empty():
		rep_label.text = "%d XP" % state.reputation
		xp_bar.max_value = 1.0
		xp_bar.value = 1.0
	else:
		rep_label.text = "%d / %d XP" % [state.reputation, int(nx["seuil"])]
		xp_bar.max_value = float(int(nx["seuil"]) - floor_xp)
		xp_bar.value = float(state.reputation - floor_xp)
	var tip: String = "Niveau %d, %s : %d XP (la réputation de Clairsève)." % [k + 1, state.rank_title(k), state.reputation]
	if not nx.is_empty():
		tip += "\nNiveau %d, %s, à %d XP (encore %d)." % [k + 2, String(nx["titre"]), int(nx["seuil"]), int(nx["reste"])]
	else:
		tip += "\nC'est le plus haut niveau."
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
	if where != place and lab_talk != null and is_instance_valid(lab_talk):
		lab_talk.queue_free()
		lab_talk = null
	if where == "journal" and place != "journal":
		_before_journal = place if _arrived else "atelier"
	_plate_sound(place if _arrived else "", where)
	_arrived = true
	place = where
	state.visit(where)
	_note_screen()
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
		"auberge":
			art = "atelier/auberge" if Game.load_art("atelier/auberge") != null else ART_HUB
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
	back_button.disabled = where == "atelier"
	if hub_links != null:
		hub_links.visible = where == "atelier"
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
		var v: Array = AtelierIcons.value(String(ZONE_ICONS.get(z, "planter")), "%s · %d/%d" % [info.get("titre", z), n, state.slots(z)], 17, UiStyle.TITLE, 26)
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
		var lat2: RichTextLabel = UiStyle.latin_label(state.variety_latin(vv), 14, UiStyle.ACCENT)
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
		var empty_bed: bool = state.bed_harvested_on(id) >= 0
		var b: Button = UiStyle.button(state.plant_name(id) + (" (récoltée)" if empty_bed else ""), 15, HORIZONTAL_ALIGNMENT_LEFT)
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
	var harvested: int = state.bed_harvested_on(sim_pick)
	if harvested >= 0:
		_side_text("Cette planche a été récoltée le %s : elle est vide jusqu'au prochain semis." % state.date_text(harvested), 14, UiStyle.TEXT_DIM, true)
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
		if c == lab_talk:
			continue  # la conversation du labo garde son fil d'une réponse à l'autre
		scene_layer.remove_child(c)
		c.queue_free()
	match place:
		"simulateur":
			_scene_sim()
		"demandes":
			_scene_requests()
		"auberge":
			_scene_auberge()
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
	var harvested: int = state.bed_harvested_on(sim_pick)
	if harvested >= 0:
		# Une planche récoltée en entier est vide : l'écran le dit au lieu de rester blanc.
		var msg: Label = UiStyle.serif_label("Planche vide : récoltée le %s.\nRien à projeter avant le prochain semis." % state.date_text(harvested), 20, glow, 600)
		msg.name = "Sim_Vide"
		msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		msg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(msg)
		return
	for e: Array in [[sim_tex_now, "Aujourd'hui, %s" % state.date_text()], [sim_tex_future, ("Le %s (avenir typique)" % String(sim_result.get("date", ""))) if sim_result.has("median") else ""]]:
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
	# Le contenu défile quand il ne tient pas entre les deux barres ; « Continuer » reste toujours visible dessous.
	var outer: VBoxContainer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	card.add_child(outer)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = "Bilan_Defile"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var v: VBoxContainer = VBoxContainer.new()
	v.name = "Bilan_Contenu"
	v.add_theme_constant_override("separation", 8)
	v.custom_minimum_size = Vector2(minf(620.0, size.x - 120.0), 0)
	scroll.add_child(v)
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
		var row: Array = AtelierIcons.value("vigueur" if q.begins_with("Réussite") or q.begins_with("Trouvaille") else ("recolter" if q.begins_with("Ali ") else "reputation"), q, 16, UiStyle.ACCENT)
		(row[1] as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		(row[1] as Label).custom_minimum_size = Vector2(v.custom_minimum_size.x - 40, 0)
		v.add_child(row[0])
	_week_shop(v, int(b.get("credits_avant", state.credits)))
	if b.has("saut"):
		v.add_child(_carnet_text("%d semaines d'hiver passées d'un coup. Ventes au Marché pendant ce temps : %d crédits." % [int(b["saut"]["semaines"]), int(b["saut"]["ventes"])], true))
	var c: Button = UiStyle.button("Continuer", 16, HORIZONTAL_ALIGNMENT_CENTER)
	c.name = "Bilan_Continuer"
	c.pressed.connect(func() -> void: go(_before_week if _before_week != "bilan" else "atelier"))
	if state.winter_skip_available():
		# En hiver, enchaîner les semaines jusqu'au 1er mars (on s'arrête avant si quelque chose arrive).
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		var sk: Button = UiStyle.button("Passer jusqu'au printemps", 16, HORIZONTAL_ALIGNMENT_CENTER)
		sk.name = "Bilan_Printemps"
		sk.tooltip_text = "Finir les semaines d'hiver une à une jusqu'au 1er mars. On s'arrête avant si un jury attend, si une scène, un labo ou une demande arrive. Le temps de Line et Carl n'est pas employé."
		sk.pressed.connect(_skip_winter)
		hb.add_child(c)
		hb.add_child(sk)
		outer.add_child(hb)
	else:
		outer.add_child(c)
	scene_layer.add_child(card)
	_center_week_card(card)
	_center_week_card_later(card)


func _center_week_card_later(card: Control) -> void:
	# La hauteur des textes repliés n'est connue qu'à l'image suivante.
	await get_tree().process_frame
	if is_instance_valid(card):
		_center_week_card(card)


## Le bilan, entre la barre du haut et celle du bas : sa partie haute défile si elle ne tient pas.
func _center_week_card(card: Control) -> void:
	var top: float = 96.0
	var room: float = size.y - top - 84.0
	var scroll: ScrollContainer = card.find_child("Bilan_Defile", true, false) as ScrollContainer
	var cont: Control = card.find_child("Bilan_Contenu", true, false) as Control
	var cont_btn: Control = card.find_child("Bilan_Continuer", true, false) as Control
	if scroll != null and cont != null:
		var fixed: float = (cont_btn.get_combined_minimum_size().y if cont_btn != null else 40.0) + 8.0 + 40.0
		scroll.custom_minimum_size = Vector2(cont.custom_minimum_size.x, minf(cont.get_combined_minimum_size().y, maxf(160.0, room - fixed)))
	card.reset_size()
	card.position = Vector2((size.x - card.size.x) * 0.5, top + maxf(0.0, (room - card.size.y) * 0.5))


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
# Le labo se fait en conversation avec son responsable (§6.17) : étudier une plante, croiser deux plantes, modifier un
# sachet de graines dans l'éditeur de génome en 3D.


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


func _after_lab(err: String) -> void:
	state.save()
	_refresh()
	_fill_side()
	await _render_lab()
	var m: Label = scene_layer.find_child("Labo_Message", true, false) as Label
	if m != null and err != "":
		m.text = err


## Pose la conversation du labo (elle garde son fil, §6.17).
func _render_lab() -> void:
	_place_scene()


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


## Le labo, en conversation (§6.17) : son responsable accueille Line et Carl et leur demande ce qu'ils veulent faire ;
## chaque geste se fait en répondant, dans la colonne du présentateur de scènes. La conversation garde son fil d'une
## réponse à l'autre ; elle se ferme quand on quitte le labo.
var lab_talk: StoryPanel


func _scene_lab() -> void:
	if lab_talk == null or not is_instance_valid(lab_talk):
		lab_talk = StoryPanel.new()
		lab_talk.name = "Labo_Conversation"
		lab_talk.plate_visible = false
		scene_layer.add_child(lab_talk)
		lab_talk.setup(_lab_progress_text(), state.lab_name(), "", state.cfg.get("personnages", {}))
		lab_talk.title_l.name = "Labo_Nom"
		lab_talk.title_l.tooltip_text = _carnet_tip()
		lab_talk.title_l.mouse_filter = Control.MOUSE_FILTER_PASS
		_talk_root(true)
	# Entre la barre du haut et celle du bas.
	lab_talk.set_anchors_preset(Control.PRESET_FULL_RECT)
	lab_talk.offset_left = 0.0
	lab_talk.offset_right = 0.0
	lab_talk.offset_top = 92.0
	lab_talk.offset_bottom = -88.0


# ------------------------------------------------ l'auberge ----------------------------------------
# L'Auberge (§6.18) : Ali Mentaire, le cuisinier, parle de ses envies dans la colonne du présentateur de scènes.

func _scene_auberge() -> void:
	if lab_talk == null or not is_instance_valid(lab_talk):
		lab_talk = StoryPanel.new()
		lab_talk.name = "Auberge_Conversation"
		lab_talk.plate_visible = false
		scene_layer.add_child(lab_talk)
		lab_talk.setup("", "L'Auberge", "", state.cfg.get("personnages", {}))
		if not state.auberge_vue:
			lab_talk.say("narration", "Une odeur de beurre noisette passe la porte de l'Auberge. Un homme en tablier vous fait signe d'entrer.")
			lab_talk.say("ali", String(state.auberge().get("accueil", "")))
			lab_talk.ask([{"texte": "Avec plaisir.", "name": "Auberge_Oui", "cb": func() -> void:
				state.open_auberge()
				state.save()
				lab_talk.say("ali", "Formidable ! Voilà ce qui me ferait plaisir.")
				_auberge_envies()}])
		else:
			lab_talk.say("ali", "Ah, vous voilà ! Vous venez pour mes envies ?")
			_auberge_envies()
	lab_talk.set_anchors_preset(Control.PRESET_FULL_RECT)
	lab_talk.offset_left = 0.0
	lab_talk.offset_right = 0.0
	lab_talk.offset_top = 92.0
	lab_talk.offset_bottom = -88.0


## Ali dit ses envies en cours : ce qu'il voudrait, jusqu'à quand, et la piste (les espèces connues qui
## conviennent, combien restent à découvrir).
func _auberge_envies() -> void:
	if state.envies.is_empty():
		lab_talk.say("ali", "Je n'ai pas d'envie pour l'instant. Repassez la semaine prochaine.")
	for x: Dictionary in state.envies:
		var e: Dictionary = state.envie_def(String(x["id"]))
		var h: Dictionary = state.envie_hint(String(x["id"]))
		var known: Array = (h["connues"] as Array).map(func(sp: String) -> String: return ContestEdition.common_name(sp).to_lower())
		var hint: String = ""
		if not known.is_empty():
			hint = " Dans votre grainothèque, %s %s l'affaire, en fleur." % [_list_fr(known), "fera" if known.size() == 1 else "feront"]
		if int(h["inconnues"]) > 0:
			hint += " Et %s que vous n'avez pas encore." % ("une autre plante" if int(h["inconnues"]) == 1 else "%d autres plantes" % int(h["inconnues"]))
		var line: String = "Il me faudrait %s, d'ici le %s.%s Je passe chaque fin de semaine : si une de vos plantes est en fleur, je la prends." % [String(e["texte"]), state.date_text(int(x["fin"])), hint]
		lab_talk.say("ali", line)
	var opts: Array = []
	opts.append({"texte": "Voir le carnet de recettes (%d)." % state.recettes.size(), "name": "Auberge_Recettes", "off": state.recettes.is_empty(), "cb": func() -> void:
		var names: Array = state.recettes.map(func(r: Dictionary) -> String: return String(r["nom"]))
		lab_talk.say("ali", "Mon carnet : " + ", ".join(names) + ".")
		_auberge_envies_short()})
	opts.append({"texte": "À bientôt.", "name": "Auberge_Partir", "cb": func() -> void:
		lab_talk.say("ali", "Bonne semaine au jardin !")
		go("carte")})
	lab_talk.ask(opts)


func _auberge_envies_short() -> void:
	lab_talk.ask([{"texte": "À bientôt.", "name": "Auberge_Partir", "cb": func() -> void: go("carte")}])


static func _list_fr(items: Array) -> String:
	if items.size() <= 1:
		return "".join(items)
	return ", ".join(items.slice(0, items.size() - 1)) + " et " + String(items.back())


## Recommence la conversation du labo (le labo ou la voie ont changé).
func restart_talk() -> void:
	if lab_talk != null and is_instance_valid(lab_talk):
		lab_talk.free()
	lab_talk = null
	if place == "laboratoire":
		_place_scene()


func _lab_progress_text() -> String:
	if state.is_last_lab():
		return ""
	var goals: Array = state.lab_goals()
	return "Labo suivant · %d / %d" % [goals.filter(func(g: Dictionary) -> bool: return bool(g["fait"])).size(), goals.size()]


func _host() -> String:
	return state.lab_host()


func _talk_root(first: bool = false) -> void:
	lab_talk.say(_host(), state.lab_welcome() if first and state.lab_welcome() != "" else state.lab_line("quoi"))
	var opts: Array = [{"texte": "Étudier une plante.", "name": "Labo_Onglet_etudier", "cb": _talk_pick_study},
		{"texte": "Croiser deux plantes.", "name": "Labo_Onglet_croiser", "cb": _talk_pick_a}]
	if state.lab_has("modifier"):
		opts.append({"texte": "Modifier un sachet de graines.", "name": "Labo_Onglet_modifier", "cb": _talk_pick_seed, "tip": _edit_rule_text()})
	opts.append({"texte": "Ouvrir l'arbre des gènes (%d point%s)." % [state.gene_points(), "s" if state.gene_points() > 1 else ""], "name": "Labo_ArbreGenes", "cb": func() -> void:
		_show_genes()
		_talk_root(false)})
	opts.append({"texte": "Rien pour aujourd'hui.", "name": "Labo_Partir", "cb": func() -> void:
		lab_talk.say(_host(), state.lab_line("au_revoir"))
		go("atelier")})
	lab_talk.ask(opts)


## Une réponse par plante de l'atelier : son nom, son nom latin et son état ; `except` : une plante à ne pas proposer.
func _plant_options(cb: Callable, except: int = -1) -> Array:
	var out: Array = []
	for p: Dictionary in state.live_plants():
		var id: int = int(p["id"])
		if id == except:
			continue
		var tags: Array = []
		if state.is_studied(id):
			tags.append("étudiée")
		if state.has_flowered(id):
			tags.append("a fleuri")
		out.append({"texte": "%s, %s%s" % [state.plant_name(id), state.plant_latin(id), (" (" + ", ".join(tags) + ")") if not tags.is_empty() else ""],
			"name": "Labo_Plante_%d" % id, "cb": func() -> void: cb.call(id)})
	out.append({"texte": "Autre chose.", "name": "Labo_Retour", "cb": func() -> void: _talk_root(false)})
	return out


## La vignette peinte d'un geste (art/cartes/geste_<id>), posée dans la conversation quand on le choisit.
func _geste_image(id: String) -> Control:
	var t: TextureRect = TextureRect.new()
	t.name = "Labo_Geste_" + id
	t.texture = Game.load_art("cartes/geste_" + id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.custom_minimum_size = Vector2(0, 120)
	t.clip_contents = true
	return t


func _talk_pick_study() -> void:
	lab_talk.add_widget(_geste_image("etudier"))
	lab_talk.say(_host(), state.lab_line("quelle_plante"))
	lab_talk.ask(_plant_options(_talk_study))


func _talk_study(id: int) -> void:
	lab_pick = id
	if state.is_studied(id):
		_talk_show_study(id)
		return
	var hero: String = state.place_hero(String(state.plant(id)["lieu"]))
	lab_talk.say(_host(), state.lab_line("etude_avant"))
	lab_talk.ask([{"texte": "Oui, l'étudier (%d unité du temps de %s)." % [state.cost("etudier"), hero], "name": "Labo_Etudier", "off": state.time_left(hero) < state.cost("etudier"),
		"tip": "%s n'a plus le temps cette semaine." % hero if state.time_left(hero) < state.cost("etudier") else "", "cb": func() -> void:
			var err: String = state.study(id)
			state.save()
			_refresh()
			if err != "":
				lab_talk.say(_host(), err)
				_talk_root(false)
				return
			Sfx.cue(self, "trait")
			_talk_show_study(id)},
		{"texte": "Non, autre chose.", "name": "Labo_Retour", "cb": func() -> void: _talk_root(false)}])


## Ce qu'une plante étudiée transmettra : le responsable le dit, la rose des caractères le montre.
func _talk_show_study(id: int) -> void:
	var p: Dictionary = state.plant(id)
	var espece: String = String(p["espece"])
	lab_talk.say(_host(), state.lab_line("etude"))
	lab_talk.add_widget(_study_widget(id))
	lab_talk.say(_host(), _distinct_text(espece, state.values_of(id)))
	var hero: String = state.place_hero(String(p["lieu"]))
	var why_g: String = state.keep_seeds_problem(id)
	var opts: Array = [{"texte": "La croiser avec une autre.", "name": "Labo_VersCroiser", "cb": func() -> void:
		lab_a = id
		_talk_pick_b()},
		{"texte": "Garder de ses graines (%d unité du temps de %s)." % [state.cost("garder_graines"), hero], "name": "Labo_GarderGraines", "off": why_g != "", "tip": why_g, "cb": func() -> void:
			var err: String = state.keep_seeds(id)
			state.save()
			_refresh()
			if err != "":
				lab_talk.say(_host(), err)
			else:
				Sfx.cue(self, "recolter")
				lab_seed = AtelierState.variety_key(state.seed_variety_of(id))
				lab_talk.say(_host(), state.lab_line("graines", state.plant_name(id)))
			_talk_root(false)}]
	var own: Dictionary = state.seed_variety_of(id)
	if state.lab_has("modifier") and not own.is_empty() and int(state.stock.get(AtelierState.variety_key(own), 0)) > 0:
		opts.append({"texte": "Modifier ses graines.", "name": "Labo_VersModifier", "cb": func() -> void: _talk_edit(AtelierState.variety_key(own))})
	opts.append({"texte": "Autre chose.", "name": "Labo_Retour", "cb": func() -> void: _talk_root(false)})
	lab_talk.ask(opts)


## La rose des caractères d'une plante étudiée, son nom latin et la légende de ses caractères ouverts.
func _study_widget(id: int) -> Control:
	var p: Dictionary = state.plant(id)
	var espece: String = String(p["espece"])
	var z: Dictionary = state.values_of(id)
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Labo_Etude"
	row.add_theme_constant_override("separation", 14)
	var petals: Array = []
	for ax: Dictionary in state.heredity_axes(espece):
		var k: String = String(ax["id"])
		if not state.is_open(k):
			continue
		petals.append({"id": k, "label": String(ax["label"]), "color": GENE_COLORS.get(String(ax.get("rameau", "")), Color(0.7, 0.7, 0.6)),
			"value": float(z.get(k, 0.0)), "open": true, "words": _trait_words(ax, float(z.get(k, 0.0)))})
	var rose: TraitRose = TraitRose.new()
	rose.name = "Labo_Rose"
	rose.custom_minimum_size = Vector2(190, 190)
	rose.setup(petals, state._probe.heredity_edit_max_sigma())
	row.add_child(rose)
	var col: VBoxContainer = VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 2)
	row.add_child(col)
	var lat: RichTextLabel = UiStyle.latin_label(state.plant_latin(id), 15, UiStyle.ACCENT)
	lat.name = "Labo_Latin"
	col.add_child(lat)
	for q: Dictionary in petals:
		var hl: HBoxContainer = HBoxContainer.new()
		hl.add_theme_constant_override("separation", 6)
		var dot: ColorRect = ColorRect.new()
		dot.color = q["color"]
		dot.custom_minimum_size = Vector2(10, 10)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hl.add_child(dot)
		var wl: Label = UiStyle.serif_label("%s : %s" % [String(q["label"]), String(q["words"])], 13, UiStyle.TEXT)
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hl.add_child(wl)
		col.add_child(hl)
	return row


func _talk_pick_a() -> void:
	lab_talk.add_widget(_geste_image("croiser"))
	lab_talk.say(_host(), state.lab_line("premier_parent"))
	lab_talk.ask(_plant_options(func(id: int) -> void:
		lab_a = id
		_talk_pick_b()))


func _talk_pick_b() -> void:
	lab_talk.say(_host(), state.lab_line("second_parent"))
	lab_talk.ask(_plant_options(func(id: int) -> void:
		lab_b = id
		_talk_cross(), lab_a))


func _talk_cross() -> void:
	var why: String = state.cross_problem(lab_a, lab_b)
	var hero: String = state.place_hero(String(state.plant(lab_a)["lieu"]))
	if why == "" and state.time_left(hero) < state.cost("croiser"):
		why = "%s n'a plus le temps cette semaine." % hero
	var again: Dictionary = {"texte": "D'autres parents.", "name": "Labo_AutresParents", "cb": _talk_pick_a}
	var back: Dictionary = {"texte": "Autre chose.", "name": "Labo_Retour", "cb": func() -> void: _talk_root(false)}
	if why != "":
		lab_talk.say(_host(), why)
		lab_talk.ask([again, back])
		return
	lab_talk.say(_host(), state.lab_line("prevision"))
	var esp: String = String(state.plant(lab_a)["espece"])
	if state.is_studied(lab_a) and state.is_studied(lab_b):
		var pred: Dictionary = state.cross_prediction(lab_a, lab_b)
		var mid: Dictionary = {}
		for k: String in pred.keys():
			mid[k] = (pred[k] as Array)[0]
		var dtx: String = _distinct_text(esp, mid)
		lab_talk.say(_host(), "Leurs graines, en moyenne : " + dtx.substr(dtx.find(":") + 2) if dtx.contains(":") else dtx)
	lab_talk.ask([{"texte": "Croiser (%d unités du temps de %s)." % [state.cost("croiser"), hero], "name": "Labo_Croiser", "cb": func() -> void:
		var err: String = state.cross(lab_a, lab_b)
		state.save()
		_refresh()
		if err != "":
			lab_talk.say(_host(), err)
			_talk_root(false)
			return
		Sfx.cue(self, "trait")
		var v: Dictionary = state.varietes.back()
		lab_a = -1
		lab_b = -1
		lab_talk.say(_host(), state.lab_line("croise", String(v["nom"])))
		lab_talk.ask([{"texte": "La voir à la grainothèque.", "name": "Labo_VoirVariete", "cb": func() -> void: _show_variety(v)}, back])},
		again, back])


func _talk_pick_seed() -> void:
	var seeds: Array = state.lab_seeds()
	if seeds.is_empty():
		lab_talk.say(_host(), "Vous n'avez pas de sachet à modifier. Gardez des graines d'une plante qui a fleuri, ou croisez-en deux.")
		_talk_root(false)
		return
	lab_talk.add_widget(_geste_image("modifier"))
	lab_talk.say(_host(), state.lab_line("quel_sachet"))
	var opts: Array = []
	for key: String in seeds:
		var vv: Dictionary = state.variety(key)
		var n: int = int(state.stock.get(key, 0))
		opts.append({"texte": "%s (%d sachet%s)" % [String(vv["nom"]), n, "s" if n > 1 else ""], "name": "Labo_Sachet_" + key.replace("@", "_v"), "cb": func() -> void: _talk_edit(key)})
	opts.append({"texte": "Autre chose.", "name": "Labo_Retour", "cb": func() -> void: _talk_root(false)})
	lab_talk.ask(opts)


func _talk_edit(key: String) -> void:
	lab_seed = key
	var v: Dictionary = state.variety(key)
	var espece: String = AtelierState.species_of(key)
	if not state.seed_known(key):
		var mother: int = int(v.get("mere", -1))
		lab_talk.say(_host(), state.lab_line("sachet_inconnu", state.plant_name(mother)))
		lab_talk.ask([{"texte": "L'étudier d'abord.", "name": "Labo_Etudier", "cb": func() -> void: _talk_study(mother)},
			{"texte": "Autre chose.", "name": "Labo_Retour", "cb": func() -> void: _talk_root(false)}])
		return
	lab_talk.say(_host(), state.lab_line("editeur"))
	_open_chamber(key, espece, edit_loci(key, espece))


## Ce que permet le labo et, s'il en reste un après, les objectifs cochés ou non pour l'ouvrir.
func _carnet_tip() -> String:
	var tip: String = String(state.lab().get("apporte", ""))
	if not state.is_last_lab():
		var lines: PackedStringArray = []
		for g: Dictionary in state.lab_goals():
			lines.append("%s %s%s" % ["✓" if bool(g["fait"]) else "○", String(g["texte"]), (" (%s)" % g["compte"]) if String(g["compte"]) != "" else ""])
		tip += "\n\nPour ouvrir %s :\n%s\n\n%s" % [state.next_lab_label(), "\n".join(lines), String(state.lab(state.labo + 1).get("apporte", ""))]
	return tip


# --------------------------------------------- carnet d'objectifs --------------------------------

## Le cartouche du haut : le chapitre et les objectifs cochés ; au survol, le détail ; un clic le déplie.
## Une plume gratte quand un objectif se coche (comparé à ce que montrait le carnet juste avant).
func _refresh_carnet() -> void:
	if carnet_button == null:
		return
	var goals: Array = state.lab_goals()
	var n_done: int = goals.filter(func(g: Dictionary) -> bool: return bool(g["fait"])).size()
	var sig: String = "%s|%d|%s|%s|%d|%s" % [state.act_title(), state.labo, state.voie, ",".join(goals.map(func(g: Dictionary) -> String: return "%s:%s" % [g["fait"], g["compte"]])), state.reputation, ",".join(state.contests_signed().map(func(e: Dictionary) -> String: return String(e["cle"])))]
	if sig == _carnet_sig:
		return
	_carnet_sig = sig
	if _carnet_seen.x == state.labo and n_done > _carnet_seen.y:
		Sfx.play_one_of(self, Sfx.PLUME, Sfx.PLUME_DB)
	_carnet_seen = Vector2i(state.labo, n_done)
	var chap: String = state.act_title()
	carnet_button.text = ("%s · %d/%d" % [chap, n_done, goals.size()]) if not goals.is_empty() else chap
	carnet_button.tooltip_text = "Carnet d'objectifs · %s · %s\n\n%s\n\nClic : déplier le carnet." % [chap, state.lab_name(), _carnet_tip()]
	_fill_carnet()
	if carnet_detail.visible:
		_fit_carnet_later()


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
		_recit_tick()


func _toggle_carnet() -> void:
	carnet_detail.visible = not carnet_detail.visible
	if carnet_detail.visible:
		_fill_carnet()
		var r: Rect2 = carnet_button.get_global_rect()
		carnet_detail.position = Vector2(r.position.x, r.end.y + 14.0) - get_global_rect().position
		_fit_carnet()
		_fit_carnet_later()


func _fit_carnet_later() -> void:
	await get_tree().process_frame
	_fit_carnet()


## Le carnet déplié s'arrête au-dessus de la barre du bas ; au-delà, il défile.
func _fit_carnet() -> void:
	var sc: ScrollContainer = carnet_detail.find_child("Carnet_Defile", false, false) as ScrollContainer
	if sc == null or sc.get_child_count() == 0:
		return
	var content: Control = sc.get_child(0) as Control
	var room: float = maxf(160.0, size.y - carnet_detail.position.y - 110.0)
	sc.custom_minimum_size = Vector2(content.get_combined_minimum_size().x, minf(content.get_combined_minimum_size().y, room))
	carnet_detail.reset_size()


## Le carnet déplié : le chapitre, le labo, une ligne par objectif (coché ou non), et ce qu'apporte la suite.
func _fill_carnet() -> void:
	for c: Node in carnet_detail.get_children():
		carnet_detail.remove_child(c)
		c.queue_free()
	var sc: ScrollContainer = ScrollContainer.new()
	sc.name = "Carnet_Defile"
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	carnet_detail.add_child(sc)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.custom_minimum_size = Vector2(420, 0)
	sc.add_child(v)
	v.add_child(UiStyle.caps_label("Carnet d'objectifs · %s" % state.act_title(), 12, UiStyle.TEXT_DIM))
	v.add_child(UiStyle.serif_label(state.lab_name(), 20, UiStyle.TITLE))
	_carnet_contests(v)
	if state.is_last_lab() and state.lab_goals().is_empty():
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
		if String(g.get("aide", "")) != "":
			var aide: Label = _carnet_text(String(g["aide"]), true)
			aide.name = "Carnet_Aide_%d" % gi
			v.add_child(aide)
	v.add_child(HSeparator.new())
	if state.is_last_lab():
		v.add_child(_carnet_text(_finale_goal_text(), true))
		return
	var wait: int = state.lab_waiting_until()
	if wait >= 0:
		var nm: String = state.next_lab_label()
		v.add_child(_carnet_text("Tout est coché. %s ouvre le %s, au début de l'%s : d'ici là, les concours et les demandes continuent. %s" % [nm.substr(0, 1).to_upper() + nm.substr(1), state.date_text(wait), _lower_first(state.act_title(state.labo + 1)), String(state.lab(state.labo + 1).get("apporte", ""))], true))
	else:
		var open_d: int = state.lab_open_day(state.labo + 1)
		var when: String = (" (pas avant le %s)" % state.date_text(state.end_of_week_from(open_d))) if open_d > state.day else ""
		v.add_child(_carnet_text("Quand tout est coché, %s ouvre à la fin de la semaine%s. %s" % [state.next_lab_label(), when, String(state.lab(state.labo + 1).get("apporte", ""))], true))


## Le carnet ne liste que les jurys inscrits les plus proches.
const CARNET_CONTESTS: int = 3


## Dans le carnet : le rang de jardinier visé, puis les concours où Clairsève est inscrite (jury, plantes admises).
func _carnet_contests(v: VBoxContainer) -> void:
	var nx: Dictionary = state.next_rank()
	var rk: Label = _carnet_text((("Rang de jardinier : %s. Prochain rang, %s, à %d de réputation (encore %d)." % [state.rank_title(), String(nx["titre"]), int(nx["seuil"]), int(nx["reste"])]) if not nx.is_empty() else ("Rang de jardinier : %s, le plus haut." % state.rank_title())) + " La réputation vient des demandes et des concours ; le rang la dit en un mot, il ne change rien d'autre.")
	rk.name = "Carnet_Rang"
	v.add_child(rk)
	var list: Array = state.contests_signed()
	if list.is_empty():
		v.add_child(HSeparator.new())
		return
	v.add_child(UiStyle.caps_label("Concours inscrits", 12, UiStyle.TEXT_DIM))
	# Les trois jurys les plus proches ; les autres en une ligne, pour que le carnet tienne à l'écran.
	var more: int = maxi(0, list.size() - CARNET_CONTESTS)
	for i: int in mini(list.size(), CARNET_CONTESTS):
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
		var t: Label = _carnet_text("%s, %s : jury le %s, %s." % [String(e["edition"].get("titre", "")), String(e["categorie"].get("titre", "")), state.date_text(int(e["jour"])), who])
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(t)
		v.add_child(row)
	if more > 0:
		var rest: Label = _carnet_text("Et %d autre%s jury%s plus tard : la liste entière est à l'Arène." % [more, "s" if more > 1 else "", "s" if more > 1 else ""], true)
		rest.name = "Carnet_Concours_Autres"
		v.add_child(rest)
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


## Le prologue d'une partie neuve (partie.json, « prologue ») : chaque scène pas encore vue, l'une après l'autre,
## dans le présentateur ; « Continuer » sur la dernière réplique la marque vue et passe à la suivante.
var prologue_panel: StoryPanel
var _prologue_sc: Dictionary = {}
var _prologue_i: int = 0
## Vrai entre l'ouverture de l'écran et la fin du prologue : l'encyclopédie attend pour annoncer.
var _prologue_waiting: bool = false


func play_prologue() -> void:
	_prologue_sc = state.prologue_next()
	if _prologue_sc.is_empty():
		_prologue_waiting = false
		if prologue_panel != null and is_instance_valid(prologue_panel):
			prologue_panel.queue_free()
		prologue_panel = null
		_refresh()
		return
	if prologue_panel == null or not is_instance_valid(prologue_panel):
		prologue_panel = StoryPanel.new()
		prologue_panel.name = "Atelier_Prologue"
		add_child(prologue_panel)
		prologue_panel.advanced.connect(_next_prologue_line)
	prologue_panel.setup(String(_prologue_sc.get("acte", "Prologue")), String(_prologue_sc.get("titre", "")), String(_prologue_sc.get("planche", ART_HUB)), state.cfg.get("personnages", {}))
	Sfx.play_one_of(self, Sfx.PAGES, Sfx.PAGE_DB)
	_prologue_i = 0
	prologue_panel.show_upto(_prologue_sc.get("lignes", []), 0)


func _next_prologue_line() -> void:
	if prologue_panel == null or _prologue_sc.is_empty():
		return
	_prologue_i += 1
	var lines: Array = _prologue_sc.get("lignes", [])
	if _prologue_i < lines.size():
		prologue_panel.show_upto(lines, _prologue_i)
		return
	state.prologue_seen(String(_prologue_sc["id"]))
	state.save()
	play_prologue()


func _show_scene_line() -> void:
	(lab_scene as StoryPanel).show_upto(_scene_lines, _scene_i)


## Le titre de la scène : le chapitre et le labo, ou les deux lettres tant que le choix B attend.
func _scene_title() -> String:
	if _scene_labo == state.labo and state.choice_pending():
		return "%s · Deux lettres" % state.act_title(_scene_labo)
	return "%s · %s" % [state.act_title(_scene_labo), state.lab_name(_scene_labo)]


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
			opts.append({"i": k, "texte": String(list[k]["texte"]), "detail": state.gains_text(list[k].get("gains", {})) if list[k].has("gains") else ""})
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


## Icône d'un trait (rameau de l'arbre des gènes).
const RAMEAU_ICONS: Dictionary = {"Fleurs": "fleur", "Fruits": "fruit", "Feuilles": "planter", "Silhouette": "vigueur", "Écorce": "tailler", "Rythme": "semaine", "Résistances": "gel"}


## Les caractères d'un sachet pour l'établi et l'éditeur de génome : [{id, label, color, icon, open, plus, moins,
## now, help, after_plus, after_minus, pv_*, dist_*}].
func edit_loci(key: String, espece: String) -> Array:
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
			l["dist_plus"] = state.distance(espece, ap)
			l["dist_minus"] = state.distance(espece, am)
		loci.append(l)
	return loci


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
		_after_lab("")
		if lab_talk != null and is_instance_valid(lab_talk):
			_talk_root(false))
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
	_note_screen()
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
	var latin_l: RichTextLabel = UiStyle.latin_label(state.plant_latin(id), 15, UiStyle.TEXT_DIM)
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
	_journal_parcours(v)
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
		"line", "carl", "grainotheque", "simulateur", "demandes", "journal", "laboratoire", "carte", "parc", "auberge":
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
		var tag: String = " ✓" if state.old_tree_studied(id) else ""
		var b: Button = UiStyle.button(String(a["nom"]) + tag, 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Parc_Arbre_" + id
		# Le nom entier, sur deux lignes s'il le faut (« Le chêne de la Fontaine ✓ »).
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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


## « Passer jusqu'au printemps » : les semaines d'hiver une à une (une image entre chaque, l'écran le dit), jusqu'au
## 1er mars ou à la première chose qui arrive ; puis un seul bilan pour toutes.
func _skip_winter() -> void:
	if _skipping:
		return
	_skipping = true
	var weeks: Array = []
	var note: Label = scene_layer.find_child("Bilan_Contenu", true, false).get_child(0) as Label if scene_layer.find_child("Bilan_Contenu", true, false) != null else null
	while true:
		if note != null and is_instance_valid(note):
			note.text = "L'hiver passe… %s" % state.date_text()
		await get_tree().process_frame
		var w: Dictionary = state.end_week()
		weeks.append(w)
		if state.winter_skip_stops(w) or weeks.size() >= 20:
			break
	_skipping = false
	last_week = state.merge_weeks(weeks)
	_quick_bought.clear()
	state.save()
	Sfx.cue(self, "semaine")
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
				opts.append({"texte": String(o["texte"]), "gain": state.gains_text(o.get("gains", {})), "effet": "La voie de l'acte II : son labo, son carnet, ses lieux sur la carte."})
			e["choix"] = {"question": String(ch.get("note", "")), "options": opts, "note": String(ch.get("note", ""))}
		elif src.begins_with("prologue:"):
			for p: Dictionary in (state.cfg.get("prologue", {}) as Dictionary).get("scenes", []):
				if "prologue:" + String(p["id"]) == src:
					e["lignes"] = p.get("lignes", [])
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
				opts.append({"i": k, "texte": String(ol[k]["texte"]), "detail": String(ol[k].get("gain", ""))})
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
		# DENDRO_ATELIER_PANNEAU=encyclo[:<id d'entrée>] : l'encyclopédie (l'annonce visible derrière si encyclo_annonce).
		if panel.begins_with("encyclo"):
			if panel == "encyclo_annonce":
				_check_encyclo()
			else:
				_check_encyclo()
				show_encyclo(panel.trim_prefix("encyclo").trim_prefix(":"))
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
		var drawn: Array = state.contest_entries().filter(func(e: Dictionary) -> bool: return (e["categorie"] as Dictionary).has("critere"))
		if OS.get_environment("DENDRO_ATELIER_TIRAGE") == "1" and not drawn.is_empty():
			_show_draw(String(drawn[0]["cle"]), false)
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
				# DENDRO_ATELIER_TALK=<réponse>,<réponse>… : clique ces réponses dans la conversation du labo (« plante:A » : la
				# première plante étudiée à l'arrivée, « plante:B » : la seconde).
				if OS.get_environment("DENDRO_ATELIER_TALK") != "":
					go("laboratoire")
					for f: int in 3:
						await get_tree().process_frame
					for nm: String in OS.get_environment("DENDRO_ATELIER_TALK").split(","):
						var bn: String = nm.replace("plante:A", "Labo_Plante_%d" % lab_a).replace("plante:B", "Labo_Plante_%d" % lab_b)
						var tb: Button = lab_talk.find_child(bn, true, false) as Button if lab_talk != null else null
						if tb != null:
							tb.pressed.emit()
						for f: int in 3:
							await get_tree().process_frame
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


func _arena_edition() -> Dictionary:
	var es: Array = _arena_entries()
	if not es.is_empty():
		return es[0]["edition"]
	for ed: Dictionary in state.editions():
		if state.edition_arena(ed) == arena_ed:
			return ed
	return {}


func _arena_art() -> String:
	var art: String = String(_arena_edition().get("planche", ""))
	return art if art != "" and Game.load_art(art) != null else ART_HUB


## Le concours de l'arène ouverte (une entrée de contest_entries), ou {}.
func _arena_entry() -> Dictionary:
	var es: Array = _arena_entries()
	return es[0] if not es.is_empty() else {}


## Les concours de l'arène ouverte (plusieurs éditions et catégories peuvent s'y tenir), jury le plus proche d'abord.
func _arena_entries() -> Array:
	var es: Array = state.contest_entries().filter(func(e: Dictionary) -> bool: return state.edition_arena(e["edition"]) == arena_ed)
	es.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["jour"]) < int(b["jour"]))
	return es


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
		if not (state.jury_result(key) as Dictionary).has("notes") or state.edition_arena(state._contest_def(key)["edition"]) != arena_ed:
			continue
		any = true
		var d: Dictionary = state._contest_def(key)
		var l: Label = _side_text("An %d, %s : %s" % [int(d["annee"]) - int(state.cfg.get("annee_base", 100)) + 1, String(d["categorie"].get("titre", "")), _jury_line(state.jury_result(key))], 14)
		l.name = "Arene_Total"
	if not any:
		_side_text("Pas encore de résultat ici.", 15)
	# Le thème de l'année et les défis de saison, une fois tirés.
	var th: Dictionary = state.year_theme(state.year_of(state.day))
	if not th.is_empty():
		side_box.add_child(UiStyle.rule())
		_side_text("Le thème de l'année : %s." % String(th["titre"]), 15, UiStyle.ACCENT, true)
	for d: Dictionary in state.season_challenges(state.year_of(state.day)):
		_side_text("%s Défi : %s (+%d réputation)." % ["✓" if bool(d["reussi"]) else "○", String(d["titre"]), int(d.get("reputation", 0))], 14)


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
	# Les deux éventails à gauche ; à droite, la colonne où Ève annonce le tirage (comme toute conversation).
	var slots: Array = [Vector2(sz.x * 0.17, sz.y * 0.25), Vector2(sz.x * 0.43, sz.y * 0.25)]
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
	var fam: Dictionary = cat["famille"]
	var cri: Dictionary = cat["critere"]
	var said: String = "Ce concours mettra à l'honneur %s : %s Et le jury primera %s : %s" % [String(fam["titre"]).to_lower(), _lower_first(_sentence(String(fam.get("texte", "")))), _critere_phrase(String(cri["titre"])), _lower_first(_sentence(String(cri.get("texte", ""))))]
	var talk: StoryPanel = StoryPanel.new()
	talk.name = "Tirage_Dialogue"
	talk.plate_visible = false
	root.add_child(talk)
	talk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	talk.size = sz
	talk.setup(String(d["edition"].get("titre", "")), "Le tirage : %s" % String(cat.get("titre", "")), "", state.cfg.get("personnages", {}))
	talk.say("narration", "Ève Aluation retourne deux cartes, l'une dans chaque éventail.")
	talk.say("eve", said)
	talk.set_meta("replique", said)
	talk.ask([{"texte": "Continuer.", "name": "Tirage_Continuer", "cb": _close_draw}])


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
	# Plusieurs catégories : le tableau défile.
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = "Arene_Defile"
	scroll.position = r.position
	scroll.size = r.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	grid.position = Vector2.ZERO
	scene_layer.add_child(scroll)
	grid.reparent(scroll, false)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("v_separation", 10)
	for e: Dictionary in _arena_entries():
		var cat: Dictionary = e["categorie"]
		var key: String = String(e["cle"])
		var note: PanelContainer = _paper()
		# Le concours tiré au sort garde le nom de son édition ; une catégorie fixe y ajoute la sienne.
		var nid: String = String(e["edition"]["id"]) + ("" if String(cat["id"]) == "concours" else "_" + String(cat["id"]))
		note.name = "Arene_" + nid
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
			db.name = "Arene_Tirage_" + nid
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
				il.name = "Arene_Etat_" + nid
				il.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				v.add_child(il)
				var sb: Button = UiStyle.button("Se désinscrire" if signed else "S'inscrire au concours", 15, HORIZONTAL_ALIGNMENT_CENTER)
				sb.name = "Arene_Engager_" + nid
				sb.pressed.connect(func() -> void:
					var err: String = state.contest_signup(key, not state.contest_signed(key))
					if err == "":
						Sfx.cue(self, "tampon")
					state.save()
					_place_scene()
					_refresh_carnet_now())
				v.add_child(sb)
				var b: Button = UiStyle.button("Choisir les plantes", 15, HORIZONTAL_ALIGNMENT_CENTER)
				b.name = "Arene_Inscrire_" + nid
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
				res.name = "Arene_Resultat_" + nid
				res.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				v.add_child(res)
		grid.add_child(note)


## Le verdict d'Ève : la place de Clairsève, puis le classement des quatre villes, de la meilleure note à la moins bonne.
static func _jury_line(j: Dictionary) -> String:
	if not j.has("notes"):
		return ""
	var eqs: Array = AtelierState.jury_teams(j)
	var rows: Array = []
	if int(j.get("choix", -1)) != -2:
		rows.append(["Clairsève", float(j["notes"][0])])
	for k: int in eqs.size():
		rows.append([String(eqs[k]["nom"]), float(j["notes"][k + 1])])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return float(a[1]) > float(b[1]) or (float(a[1]) == float(b[1]) and String(a[0]) == "Clairsève"))
	var ranking: String = ", ".join(rows.map(func(r: Array) -> String: return "%s %d" % [String(r[0]), roundi(float(r[1]))]))
	if int(j.get("choix", -1)) == -2:
		return "Pas d'entrée de Clairsève. Classement : %s." % ranking
	var rang: int = int(j.get("rang", 2))
	var head: String = "Médaille d'or" if rang == 1 else AtelierState.place_text(rang).substr(0, 1).to_upper() + AtelierState.place_text(rang).substr(1)
	return "%s pour Clairsève. Classement : %s." % [head, ranking]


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


## Le jour du jury, en conversation (§6.17) : devant la planche de l'arène, Ève Aluation dit l'édition, la catégorie et
## le thème, demande quelle plante on présente, puis annonce le verdict.
var jury_panel: StoryPanel


func _show_jury(key: String) -> void:
	var j: Dictionary = state.jury_result(key)
	var d: Dictionary = state._contest_def(key)
	var cat: Dictionary = d["categorie"]
	arena_ed = state.edition_arena(d["edition"])
	var jury_art: String = String(d["edition"].get("planche", ""))
	if jury_art == "" or Game.load_art(jury_art) == null:
		jury_art = _arena_art()
	if jury_panel != null and is_instance_valid(jury_panel):
		jury_panel.queue_free()
	jury_panel = StoryPanel.new()
	jury_panel.name = "Jury_Scene"
	add_child(jury_panel)
	jury_panel.setup(String(d["edition"].get("titre", "")), "Jour du jury : %s" % String(cat.get("titre", "")), jury_art, state.cfg.get("personnages", {}))
	var th: String = ""
	if cat.has("theme_annee") and String(cat.get("consigne", "")) != "":
		th = " Le jury mesure : %s" % AtelierState._lower_first(String(cat["consigne"]))
	elif String(j.get("theme", "")) != "" and String(j["theme"]) != String(cat.get("titre", "")):
		th = " Le thème du jury : %s." % String(j["theme"])
	jury_panel.say("narration", "%s, %s. Les plantes inscrites sont alignées sur les tables du jury." % [String(d["edition"].get("terrain", d["edition"].get("titre", ""))), state.date_text(int(j.get("jour", state.day)))])
	if String(d["edition"].get("hote", "")) != "" and String(d["edition"].get("accueil_jury", "")) != "":
		# La ville qui reçoit l'édition accueille les concurrents, puis Ève Aluation ouvre le jury.
		jury_panel.say(String(d["edition"]["hote"]), String(d["edition"]["accueil_jury"]))
	var rivals: Array = AtelierState.jury_teams(j).map(func(t: Dictionary) -> String: return String(t["nom"]))
	var face: String = (" face à " + AtelierState._join_fr(rivals)) if not rivals.is_empty() else ""
	jury_panel.say("eve", "Catégorie : %s.%s Nous avons relevé l'état de chaque plante inscrite. Laquelle présentez-vous%s ?" % [String(cat.get("titre", "")).to_lower(), th, face])
	var opts: Array = []
	for pid: String in (j.get("mesures", {}) as Dictionary).keys():
		var m: Dictionary = j["mesures"][pid]
		opts.append({"texte": "%s : %s" % [state.plant_name(int(pid)), String(m.get("resume", ""))], "name": "Jury_Plante_" + pid, "cb": func() -> void:
			state.present(key, int(pid))
			state.save()
			_show_jury_result(key)})
	jury_panel.ask(opts)


func _show_jury_result(key: String) -> void:
	var j: Dictionary = state.jury_result(key)
	Sfx.cue(self, "medaille" if int(j.get("rang", 2)) == 1 else "deuxieme")
	for t: Dictionary in AtelierState.jury_teams(j):
		jury_panel.say("narration", "%s présentait : %s." % [String(t["nom"]), String(t.get("resume", ""))])
	jury_panel.say("eve", _jury_line(j))
	jury_panel.ask([{"texte": "Continuer.", "name": "Jury_Continuer", "cb": func() -> void:
		jury_panel.queue_free()
		jury_panel = null
		_refresh()
		_show_next_jury()}])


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


# ---------------------------------------------- encyclopédie ------------------------------------
# §6.19 : chaque nouvelle entrée (personnage, lieu, événement, plante) s'annonce en haut de l'écran ; le bouton
# « Encyclopédie » ouvre la fenêtre, une rubrique par onglet, l'entrée choisie à droite.

## Annonce les entrées apparues depuis la dernière fois, et met à jour le compte des entrées non lues.
func _check_encyclo() -> void:
	if _prologue_waiting:
		return  # les nouveautés s'annoncent après le prologue
	var news: Array = state.encyclo_news()
	if encyclo_button != null:
		var n: int = state.encyclo_unread()
		encyclo_button.text = "Encyclopédie •" if n > 0 else "Encyclopédie"
		encyclo_button.tooltip_text = "Les personnages, les lieux, les événements et les plantes déjà rencontrés." + ("\n%d entrée%s pas encore lue%s." % [n, "s" if n > 1 else "", "s" if n > 1 else ""] if n > 0 else "")
	if not news.is_empty():
		_encyclo_toast(news)


func _encyclo_toast(news: Array) -> void:
	if encyclo_toast != null and is_instance_valid(encyclo_toast):
		encyclo_toast.queue_free()
	# Pas d'annonce par-dessus une fenêtre (le bilan, le carnet…), une scène ou un jury : le point sur le bouton
	# « Encyclopédie » suffit à dire qu'il y a du nouveau.
	if _recit_busy() or (carnet_detail != null and carnet_detail.visible):
		return
	var p: PanelContainer = PanelContainer.new()
	p.name = "Encyclo_Annonce"
	p.add_theme_stylebox_override("panel", UiStyle.panel_box(0.96))
	# En haut, sous la barre, à l'écart des titres (au centre) : à droite, ou à gauche quand le panneau latéral
	# (Parc, grainothèque, simulateur, Arène) occupe la droite.
	if side != null and side.visible:
		p.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		p.offset_left = 16
	else:
		p.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		p.offset_right = -16
	p.offset_top = 104
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	p.add_child(h)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	h.add_child(v)
	v.add_child(UiStyle.caps_label("Nouveau dans l'encyclopédie", 12, UiStyle.ACCENT))
	var names: Array = []
	for e: Dictionary in news.slice(0, 3):
		names.append("%s (%s)" % [String(e["titre"]), _encyclo_rubrique_one(String(e["rubrique"]))])
	var txt: String = ", ".join(names)
	if news.size() > 3:
		txt += " et %d autre%s" % [news.size() - 3, "s" if news.size() > 4 else ""]
	var l: Label = UiStyle.serif_label(txt, 17, UiStyle.TITLE)
	l.name = "Encyclo_Annonce_Texte"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(340, 0)
	v.add_child(l)
	var first: String = String(news[0]["id"])
	var b: Button = UiStyle.button("Lire", 15, HORIZONTAL_ALIGNMENT_CENTER)
	b.name = "Encyclo_Annonce_Lire"
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void:
		p.queue_free()
		show_encyclo(first))
	h.add_child(b)
	add_child(p)
	encyclo_toast = p
	var tw: Tween = p.create_tween()
	p.modulate.a = 0.0
	tw.tween_property(p, "modulate:a", 1.0, 0.3)
	tw.tween_interval(7.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.8)
	tw.tween_callback(p.queue_free)


static func _encyclo_rubrique_one(r: String) -> String:
	return {"personnages": "personnage", "lieux": "lieu", "evenements": "événement", "plantes": "plante", "savoir": "savoir-faire"}.get(r, r)


## Ouvre l'encyclopédie (sur l'entrée `focus` si elle est donnée).
func show_encyclo(focus: String = "") -> void:
	if encyclo_toast != null and is_instance_valid(encyclo_toast):
		encyclo_toast.queue_free()
	var all: Array = state.encyclo_entries()
	if focus != "":
		for e: Dictionary in all:
			if String(e["id"]) == focus:
				encyclo_tab = String(e["rubrique"])
		encyclo_pick = focus
	var list: Array = all.filter(func(e: Dictionary) -> bool: return String(e["rubrique"]) == encyclo_tab)
	if list.filter(func(e: Dictionary) -> bool: return String(e["id"]) == encyclo_pick).is_empty():
		encyclo_pick = String(list[0]["id"]) if not list.is_empty() else ""
	state.encyclo_read(encyclo_pick)
	modal_width = 1120.0
	_open("L'encyclopédie")
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	modal_box.add_child(tabs)
	for r: Array in AtelierState.ENCYCLO_RUBRIQUES:
		var rid: String = String(r[0])
		var n: int = all.filter(func(e: Dictionary) -> bool: return String(e["rubrique"]) == rid).size()
		var unread: int = all.filter(func(e: Dictionary) -> bool: return String(e["rubrique"]) == rid and int(state.encyclo.get(String(e["id"]), 1)) == 0).size()
		var tb: Button = UiStyle.button("%s (%d)%s" % [String(r[1]), n, " •" if unread > 0 else ""], 15, HORIZONTAL_ALIGNMENT_CENTER)
		tb.name = "Encyclo_Onglet_" + rid
		tb.toggle_mode = true
		tb.button_pressed = rid == encyclo_tab
		tb.pressed.connect(func() -> void:
			encyclo_tab = rid
			encyclo_pick = ""
			show_encyclo(""))
		tabs.add_child(tb)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	modal_box.add_child(row)
	var ls: ScrollContainer = ScrollContainer.new()
	ls.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ls.custom_minimum_size = Vector2(300, 520)
	row.add_child(ls)
	var left: VBoxContainer = VBoxContainer.new()
	left.add_theme_constant_override("separation", 4)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ls.add_child(left)
	var picked: Dictionary = {}
	for e: Dictionary in list:
		var eid: String = String(e["id"])
		var nouveau: bool = int(state.encyclo.get(eid, 1)) == 0
		var b: Button = UiStyle.button(String(e["titre"]) + ("  • nouveau" if nouveau else ""), 15, HORIZONTAL_ALIGNMENT_LEFT)
		b.name = "Encyclo_" + eid.replace(":", "_")
		b.toggle_mode = true
		b.button_pressed = eid == encyclo_pick
		b.pressed.connect(func() -> void: show_encyclo(eid))
		left.add_child(b)
		if eid == encyclo_pick:
			picked = e
	var right: VBoxContainer = VBoxContainer.new()
	right.name = "Encyclo_Fiche"
	right.add_theme_constant_override("separation", 10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.custom_minimum_size = Vector2(700, 0)
	row.add_child(right)
	if picked.is_empty():
		right.add_child(UiStyle.serif_label("Rien encore dans cette rubrique.", 16, UiStyle.TEXT_DIM, 400, true))
		_fit_modal_later()
		_check_encyclo()
		return
	var img: Texture2D = Game.load_art(String(picked["image"])) if String(picked["image"]) != "" else null
	if img != null:
		var tr: TextureRect = TextureRect.new()
		tr.name = "Encyclo_Image"
		tr.texture = img
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if bool(picked.get("portrait", false)) else TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(700, 260 if bool(picked.get("portrait", false)) else 300)
		tr.clip_contents = true
		right.add_child(tr)
	right.add_child(UiStyle.caps_label(_encyclo_rubrique_one(String(picked["rubrique"])), 12, UiStyle.ACCENT))
	var title: Label = UiStyle.serif_label(String(picked["titre"]), 26, UiStyle.TITLE)
	title.name = "Encyclo_Titre"
	right.add_child(title)
	if String(picked.get("latin", "")) != "":
		right.add_child(UiStyle.serif_label(String(picked["latin"]), 17, UiStyle.TEXT_DIM, 400, true))
	var body: Label = UiStyle.serif_label(String(picked["texte"]), 16, UiStyle.TEXT)
	body.name = "Encyclo_Texte"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(700, 0)
	right.add_child(body)
	_fit_modal_later()
	_check_encyclo()


# ------------------------------------------------ récit ------------------------------------------
# Les scènes du récit (data/atelier/recit.json) se jouent d'elles-mêmes quand leur déclencheur est rempli
# (AtelierState.recit_due), dans le présentateur, une à la fois : jamais par-dessus le prologue, une scène de labo,
# une autre scène ou une fenêtre ouverte (le choix de la plante présentée au jury, par exemple).

## Faux : aucune scène du récit ne se lance d'elle-même (les auto-tests des autres écrans).
static var recit_auto: bool = true
## Faux pendant une capture d'écran (DENDRO_ATELIER_SHOT), sauf DENDRO_ATELIER_RECIT=1.
var _recit_on: bool = true
var recit_panel: StoryPanel
var _recit_sc: Dictionary = {}
var _recit_i: int = 0


func _recit_busy() -> bool:
	return _prologue_waiting or modal.visible or (lab_scene != null and is_instance_valid(lab_scene)) \
		or (prologue_panel != null and is_instance_valid(prologue_panel)) or (recit_panel != null and is_instance_valid(recit_panel)) \
		or (jury_panel != null and is_instance_valid(jury_panel))


## Deux fois par seconde : la scène due à la planche où l'on est, s'il y en a une et que rien d'autre n'est ouvert.
func _recit_tick() -> void:
	if not recit_auto or not _recit_on or _recit_busy():
		return
	var sc: Dictionary = state.recit_due(place)
	if not sc.is_empty():
		play_recit(sc)


func play_recit(sc: Dictionary) -> void:
	_recit_sc = sc
	_recit_i = 0
	if recit_panel == null or not is_instance_valid(recit_panel):
		recit_panel = StoryPanel.new()
		recit_panel.name = "Atelier_Recit"
		add_child(recit_panel)
		recit_panel.advanced.connect(_next_recit_line)
		recit_panel.chosen.connect(_on_recit_chosen)
	var art: String = String(sc.get("planche", ART_HUB))
	recit_panel.setup(String(sc.get("acte", "Le récit")), String(sc.get("titre", "")), art if Game.load_art(art) != null else ART_HUB, state.cfg.get("personnages", {}))
	Sfx.play_one_of(self, Sfx.PAGES, Sfx.PAGE_DB)
	recit_panel.show_upto(sc.get("lignes", []), 0)


func _next_recit_line() -> void:
	if recit_panel == null or _recit_sc.is_empty():
		return
	_recit_i += 1
	var lines: Array = _recit_sc.get("lignes", [])
	if _recit_i < lines.size():
		recit_panel.show_upto(lines, _recit_i)
		return
	if _recit_sc.has("choix") and state.recit_choice_letter(String(_recit_sc["id"])) != "":
		var ch: Dictionary = _recit_sc["choix"]
		var opts: Array = []
		var list: Array = ch.get("options", [])
		for k: int in list.size():
			opts.append({"i": k, "texte": String(list[k]["texte"]), "detail": String(list[k].get("gain", ""))})
		recit_panel.show_choices(opts, String(ch.get("question", "")))
		return
	state.recit_play_done(String(_recit_sc["id"]))
	_end_recit()


func _on_recit_chosen(k: int) -> void:
	if _recit_sc.is_empty() or state.choose_recit(String(_recit_sc["id"]), k) != "":
		return
	_end_recit()


func _end_recit() -> void:
	state.save()
	var ending: bool = String(_recit_sc.get("acte", "")) == "Fins"
	_recit_sc = {}
	if recit_panel != null and is_instance_valid(recit_panel):
		recit_panel.queue_free()
	recit_panel = null
	_refresh()
	if place in ["line", "carl"]:
		go(place)
	if ending:
		show_ending_recap()


## L'écran de fin du récit, après la scène de fin : le classement de la Grande Finale, ce que Clairsève y a gagné, le
## parcours (choix A à D), l'herbier ; puis continuer en saisons libres, ou recommencer en Nouvelle saison+.
func show_ending_recap() -> void:
	var r: Dictionary = state.finale_result()
	modal_width = 760.0
	_open("Fin du récit")
	if not r.is_empty():
		modal_box.add_child(UiStyle.caps_label("La Grande Finale", 12, UiStyle.TEXT_DIM))
		var cl: Array = r.get("classement", [])
		for i: int in cl.size():
			var row: Dictionary = cl[i]
			var me: bool = String(row["nom"]) == String(state.cfg.get("ville", "Clairsève"))
			var l: Label = _text("%d. %s, %d points" % [i + 1, String(row["nom"]), roundi(float(row["total"]))], 17, UiStyle.ACCENT if me else UiStyle.TEXT)
			l.name = "Fin_Rang_%d" % (i + 1)
		var won: Array = []
		won.append("%d médaille%s" % [int(r.get("medailles", 0)), "s" if int(r.get("medailles", 0)) > 1 else ""])
		if bool(r.get("prix_public", false)):
			won.append("le prix du public")
		if bool(r.get("theme_gagne", false)):
			won.append("le prix du thème")
		_text("Clairsève à la Grande Finale : %s." % AtelierState._join_fr(won), 16, UiStyle.TEXT_DIM, true)
		modal_box.add_child(HSeparator.new())
	var list: Array = state.parcours()
	if not list.is_empty():
		modal_box.add_child(UiStyle.caps_label("Le parcours", 12, UiStyle.TEXT_DIM))
		for e: Dictionary in list:
			_text("Choix %s · %s : %s." % [String(e["lettre"]), String(e["titre"]), _lower_first(String(e["reponse"]).trim_suffix("."))], 15)
		modal_box.add_child(HSeparator.new())
	# Les graines gardées ne sont pas des variétés : l'herbier de l'écran de fin ne les compte pas.
	var herb: Array = state.herbier().filter(func(h: Dictionary) -> bool: return String(h.get("origine", "")) != "graines")
	var obtained: int = herb.filter(func(h: Dictionary) -> bool: return String(h.get("origine", "")) in ["croisement", "edition"]).size()
	_text("Dans l'herbier : %d variétés, dont %d obtenues au labo. Toutes les médailles de la partie : %d." % [herb.size(), obtained, state.medals().size()], 15)
	_text("Les saisons libres commencent : une édition par saison, un thème nouveau chaque année, et Haute-Culture plus forte d'année en année. La Nouvelle saison+ recommence le récit sur une autre météo, en gardant l'herbier et les médailles, contre une Haute-Culture plus forte dès le départ.", 15, UiStyle.TEXT_DIM, true)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var keep: Button = UiStyle.button("Continuer en saisons libres", 16, HORIZONTAL_ALIGNMENT_CENTER)
	keep.name = "Fin_Continuer"
	keep.pressed.connect(_close)
	h.add_child(keep)
	var ng: Button = UiStyle.button("Nouvelle saison+", 16, HORIZONTAL_ALIGNMENT_CENTER)
	ng.name = "Fin_NouvelleSaison"
	ng.tooltip_text = "Une partie neuve : le récit recommence. Cette partie-ci est remplacée."
	ng.pressed.connect(func() -> void:
		var nxt: AtelierState = state.new_game_plus()
		nxt.save()
		Game.atelier = nxt
		Game.go_atelier())
	h.add_child(ng)
	modal_box.add_child(h)
	_fit_modal_later()


## En haut du journal : le parcours, un choix par ligne (A à D).
func _journal_parcours(v: VBoxContainer) -> void:
	var list: Array = state.parcours()
	if list.is_empty():
		return
	v.add_child(UiStyle.caps_label("Le parcours", 12, UiStyle.TEXT_DIM))
	for e: Dictionary in list:
		var l: Label = _carnet_text("Choix %s · %s : %s." % [String(e["lettre"]), String(e["titre"]), _lower_first(String(e["reponse"]).trim_suffix("."))])
		l.name = "Parcours_%s" % String(e["lettre"])
		l.custom_minimum_size = Vector2(modal_width - 80.0, 0)
		v.add_child(l)
	v.add_child(HSeparator.new())


## Au carnet de l'acte III : ce qui suit les objectifs.
func _finale_goal_text() -> String:
	if state.finale_open():
		return "La Grande Finale est ouverte : toutes les catégories, à Haute-Culture."
	var d: int = state._finale_open_day()
	var an: int = state.year_of(d) - int(state.cfg.get("annee_base", 100)) + 1
	if state.acte3_ready():
		return "Tout est coché : la Grande Finale s'ouvre le %s de l'an %d, à Haute-Culture." % [state.date_text(d), an]
	return "Quand tout est coché, la Grande Finale s'ouvre le %s de l'an %d, à Haute-Culture. Sinon, elle est repoussée d'un an." % [state.date_text(d), an]
