class_name Hud
extends CanvasLayer
## Interface en jeu, direction hybride de docs/ui-recherche.md (décisions du 2026-11-21) :
## * squelette D1 : l'arbre occupe l'écran, une barre fine en haut (identité, panneaux, Voir, Chiffres, planche de
##   l'arbre, aide, ≡), une en bas (lecture, vitesse et sauts dans le temps, actions Sécheresse / Taille / Tempête,
##   jauge d'eau du sol) et la colonne « Vue » en haut à gauche (Sous terre, Couronne, Tronc, Ensemble) ;
## * niveau 2 à la demande : un seul panneau latéral ouvert à la fois (PanelSlot : Cernes, Flux, Sol, Mécanique,
##   Taille) ;
## * calques D3 (Eau, Flux), un seul à la fois, avec leur légende forme + couleur au-dessus de la barre du bas ;
## * Chiffres (mode Expert dans le code) : colonne permanente de cartes D2 (valeur, sparkline sur l'historique de la partie, bullet graph).
## Tout le texte visible est en français. Le Hud ne pilote pas la simulation : il émet des signaux (main.gd).

signal play_toggled(playing: bool)
signal speed_changed(days_per_second: float)
## L'heure du jour (« · 14 h »), affichée quand la simulation va assez lentement pour voir le jour et la nuit.
var hour_text: String = ""
signal drought_toggled(active: bool)
## L'espace de la grande serre choisi (GreenhouseSpaces.SPACES), ou -1 : plein air.
signal shelter_selected(index: int)
signal new_seed_requested
signal soil_selected(index: int)
signal species_selected(index: int)
signal rings_toggled(shown: bool)
signal soil_opacity_changed(opacity: float)
signal flux_toggled(on: bool)
signal guides_toggled(on: bool)
signal prune_toggled(on: bool)
signal mech_toggled(on: bool)
signal overlay_changed(id: String)
signal storm_requested
signal expert_toggled(on: bool)
signal root_view_requested
signal save_requested
signal load_requested
signal pause_requested
## « ◂ L'atelier » : revenir à l'atelier depuis la vue d'une plante.
signal back_requested
## Un panneau s'ouvre dans l'emplacement unique ("" : fermé) ; objectifs d'observation du récit.
signal panel_opened(id: String)
## « +10 ans » : simuler d'un coup ce nombre d'années (main.gd passe par l'outil de taille, PruneTool.jump_years).
signal jump_requested(years: int)
## Vue nommée (OrbitCamera.VIEWS) ou "" : l'arbre entier.
signal view_requested(id: String)
## « Planche de mon arbre » : la planche botanique de la plante (menu pause), enregistrable en PNG.
signal plate_requested
## « Choisir une autre plante… » (menu ≡) : la galerie du mode libre.
signal gallery_requested

const MONTHS: Array[String] = ["janvier", "février", "mars", "avril", "mai", "juin", "juillet",
	"août", "septembre", "octobre", "novembre", "décembre"]
const MONTH_DAYS: Array[int] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
const PHASES: Array[String] = ["Dormance hivernale", "Débourrement", "Expansion des feuilles",
	"Été — feuillage mature", "Coloration automnale", "Chute des feuilles"]
## Les mêmes phases pour un persistant (l'« automne » est la chute de la plus vieille cohorte d'aiguilles).
const PHASES_EVERGREEN: Array[String] = ["Repos hivernal — feuillage persistant", "Débourrement", "Allongement des pousses",
	"Été — feuillage mature", "Automne — les plus vieilles aiguilles jaunissent", "Chute des plus vieilles aiguilles"]
## Forme courte de la saison pour la barre du haut (la forme longue est dans l'info-bulle).
## Phase 0 : « Repos » (le repos végétatif, 2026-12-29) et non « Hiver » : un pêcher encore en repos le 20 avril
## lisait « 20 avril · Hiver » ; la saison du calendrier est sur la roue des saisons.
const SEASONS_SHORT: Array[String] = ["Repos", "Débourrement", "Feuillaison", "Été", "Automne", "Chute des feuilles"]
const SEASONS_SHORT_EVERGREEN: Array[String] = ["Repos", "Débourrement", "Pousses", "Été", "Automne", "Chute d'aiguilles"]
const MAX_SPEED_DAYS: float = 3650.0 # 10 ans / s
## « 1 an en 10 s » : 36,5 jours par seconde, une saison passe en 2 à 3 s.
const SPEED_YEAR_IN_10S: float = 36.5
## Vues nommées de la barre du bas : identifiant (OrbitCamera.VIEWS), libellé, info-bulle.
const VIEW_BUTTONS: Array = [
	["sous_terre", "Sous terre", "Les racines, vues par l'entaille du sol (R)"],
	["couronne", "Couronne", "La couronne en grand : branches, feuilles, fleurs et fruits"],
	["tronc", "Tronc", "Le pied de l'arbre : tronc, empattement, collet"],
	["ensemble", "Ensemble", "Tout le bloc : la couronne, le sol et ses racines (E)"],
	["fleur", "Fleur", "Un bouquet de fleurs au bord de la couronne (en floraison)"],
	["fruit", "Fruit", "Des fruits au bord de la couronne (quand l'arbre en porte)"],
	["graine", "Graine", "Les graines tombées au pied de l'arbre (fruits mûrs)"],
	["rameau", "Rameau", "Un bourgeon d'hiver au bout d'une pousse (arbre sans feuilles)"],
]
## Vues qui ne s'affichent qu'à leur saison (set_view_available).
const SEASONAL_VIEWS: Array[String] = ["fleur", "fruit", "graine", "rameau"]
const SOIL_LABELS: Array[String] = ["Limon profond", "Mince sur calcaire", "Argile engorgée", "Sable sec"]

const EDGE: float = 8.0         # marge des barres au bord de l'écran
const GAP: float = 8.0          # écart entre barres, colonne, panneau et zone 3D
const EXPERT_W: float = 236.0   # largeur de la colonne Expert
## Panneaux de niveau 2 : identifiant, titre, touche (texte), info-bulle.
const PANELS: Array = [
	["cernes", "Cernes", "C", "Coupe du tronc à 1,30 m : cernes annuels et courbe de leurs largeurs"],
	["flux", "Flux", "L", "Bilan des flux du jour (eau, sels, sucres, gaz, mycorhizes) ; montre les flux sur l'arbre"],
	["sol", "Sol", "S", "Horizons, eau de chaque couche, nappe, roche ; opacité du sol"],
	["meca", "Mécanique", "M", "Tenue au vent et au poids propre, vitesses critiques, tempêtes"],
	["conception", "Conception", "D", "Régler les caractères héréditaires de la plante, curiosités comprises, puis la replanter"],
	["comparer", "Comparer", "K", "Faire pousser côte à côte les conceptions gardées et les classer chiffre par chiffre"],
	["savoir", "Savoir", "B", "Ce que les sources disent de cette plante, et le savoir-faire du jardinier"],
	["botanique", "Botanique", "N", "Plein écran : la clé de classification (famille, genre, espèce, hybrides, cultivars) et la fiche botanique de chaque plante"],
]
## Panneaux rangés sous le bouton « Concevoir ▾ » (un seul bouton dans la barre : elle tient à 1280 px et 130 %).
const DESIGN_PANELS: Array[String] = ["conception", "comparer", "savoir", "botanique"]
## Calques : identifiant, nom, touche, info-bulle.
const OVERLAYS: Array = [
	["", "Rien", "0", "L'arbre seul, sans rien peint dessus"],
	["eau", "Eau du sol", "1", "Le sol coloré selon son eau (sec hachuré, humide plein, saturé à pois) et l'eau puisée par les racines"],
	["flux", "Flux", "2", "Tous les flux sur leur trajet réel : sève brute, sels, sève élaborée, gaz, mycorhizes"],
]
## Aide (F1) : groupes [titre, [[touche, action], ...]].
const SHORTCUTS: Array = [
	["Temps", [["Espace", "Lecture / pause"], ["Échap", "Menu pause (sauvegarder, options…)"], ["F5 / F9", "Sauvegarde / chargement rapides"]]],
	["Vue", [["Glisser", "Tourner autour de l'arbre"], ["Clic droit", "Déplacer la vue"], ["Molette", "Zoom"],
		["Double-clic", "Recentrer sur le tronc"], ["F", "Recadrer l'arbre"], ["R", "Vue des racines"],
		["E", "Vue d'ensemble"], ["X", "Sol transparent / opaque"], ["G", "Repères d'échelle"]]],
	["Panneaux (un seul à la fois)", [["C", "Cernes"], ["L", "Flux"], ["S", "Sol"], ["M", "Mécanique"], ["T", "Taille (outil)"]]],
	["Concevoir (mode libre)", [["D", "Conception"], ["K", "Comparer"], ["B", "Savoir"], ["N", "Botanique (plein écran)"]]],
	["Voir et affichage", [["1", "Voir l'eau du sol"], ["2", "Voir les flux"], ["0", "Ne rien voir de plus"], ["I", "Chiffres (colonne des valeurs)"],
		["F1 · ? · H", "Cette aide"]]],
	["Taille (outil actif)", [["Clic", "Couper la branche survolée"], ["Maj + clic", "Coupe rase"], ["Ctrl+Z", "Annuler la coupe"]]],
]

# --- état -------------------------------------------------------------------------------------------------------
var overlay: String = "flux"     # calque actif : "", "eau", "flux" (au lancement : _initial_overlay)
var expert: bool = false
var history: GameHistory = GameHistory.new()
var _last_ring_year: int = -1
var _state_key: int = -1
var _state_level: int = 0        # 0 bien, 1 déclin, 2 urgent
var _alert_text: String = ""
var _toast_t: float = 0.0
var _hist_year: int = -1
var _expert_age: float = 10.0
var _species_common: PackedStringArray = PackedStringArray()
var _species_sci: PackedStringArray = PackedStringArray()

# --- nœuds ------------------------------------------------------------------------------------------------------
var _root: Control
var _info_panel: PanelContainer   # barre du haut (nom gardé : prune_tool et les tests le lisent)
var _bottom_panel: PanelContainer # barre du bas
var _name_lbl: Label
var _sci_lbl: Label
var _ident: Label
var _alert: HBoxContainer
var _alert_lbl: Label
var _toast: PanelContainer
var _toast_lbl: Label
var slot: PanelSlot
var rings_panel: RingsPanel
var soil_panel: SoilPanel
var overlay_legend: OverlayLegend
var _legend: OverlayLegend        # horizons du sol (sol transparent ou vue des racines)
var _legends: VBoxContainer
var _expert_col: ScrollContainer
var _menu: PanelContainer         # menu ≡
var _speed_menu: PanelContainer   # préréglages et curseur de la vitesse (bouton de vitesse de la barre du bas)
var speed_button: Button          # la vitesse en cours ; ouvre _speed_menu
var season_wheel: SeasonWheel     # roue des saisons : jour de l'année, lecture / pause, vitesse (molette)
var _overlay_menu: PanelContainer # choix du calque
var help: HelpOverlay
var hover: OrganHover
var _water_gauge: BulletGraph
var _water_pct: Label
var _speed_label: Label
var _seed_label: Label
## Les réglages « Arbre et site » du menu ≡ (espèce, terrain, graine), cachés dans la vue d'une plante de l'atelier.
var _site_nodes: Array[Control] = []
## « ◂ L'atelier » dans la barre du bas, visible dans la vue d'une plante de l'atelier.
var back_button: Button
var _play: Button
var _speed_slider: HSlider
## Boutons des vues nommées (id -> Button), un seul enfoncé ; aucun : l'arbre entier.
var view_buttons: Dictionary = {}
var _views_panel: PanelContainer   # colonne « Vue »
var year10s_button: Button     # « 1 an en 10 s »
var fast_button: Button        # « 10 ans/s »
var jump_button: Button        # « +10 ans »
var plate_button: Button       # « Planche de mon arbre »
# Cartes du mode Expert
var _card_h: ValueCard
var _card_d: ValueCard
var _card_r: ValueCard
var _card_w: ValueCard
var _card_t: ValueCard
var _card_root: ValueCard
var _wind_spark: Sparkline
var _state: Label   # « État » : vigueur, réserves, mort du tronc (dendro_core::vitality)
var _wind: Label    # vent du jour (moyen et rafale à 10 m)
var _fallen_lbl: Label
var _root_spread: Label

## Contrôles exposés : le selftest et les accroches DENDRO_* passent par les mêmes signaux qu'un clic.
var play_button: Button
var speed_slider: HSlider
var drought_button: Button
## Plein air ou un espace de la grande serre (mode libre seulement).
var shelter_option: OptionButton
var prune_button: Button
var storm_button: Button
var rings_button: Button
var flux_panel_button: Button
var soil_panel_button: Button
var mech_button: Button
var overlay_button: Button
var design_button: Button          # « Concevoir ▾ » : Conception, Comparer, Savoir
var design_locked: bool = false    # vue d'une plante de l'atelier ou du récit : pas de « Concevoir »
var _design_menu: PanelContainer
var water_button: Button        # calque Eau
var flux_button: Button         # calque Flux
var none_button: Button         # aucun calque
var expert_button: Button
var help_button: Button
var menu_button: Button
var seed_button: Button
var guides_button: Button
var expert_menu_check: CheckBox
var soil_slider: HSlider
var soil_option: OptionButton
var species_option: OptionButton
## Anciennes colonnes latérales (compatibilité) : non utilisées, l'emplacement unique les remplace.
var side_panels: Array[Control] = []
var _panel_buttons: Dictionary = {}   # id -> Button


func _ready() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UiStyle.current_theme()
	add_child(_root)
	_build_expert(_root)
	_build_legends(_root)
	slot = PanelSlot.new()
	_root.add_child(slot)
	slot.changed.connect(_on_slot_changed)
	rings_panel = RingsPanel.new()
	slot.register("cernes", rings_panel, "Cernes de croissance")
	soil_panel = SoilPanel.new()
	soil_panel.root_view_requested.connect(func() -> void: root_view_requested.emit())
	slot.register("sol", soil_panel, "Sol")
	soil_slider = soil_panel.soil_slider
	soil_slider.value_changed.connect(func(v: float) -> void: soil_opacity_changed.emit(v))
	_build_top_bar(_root)
	_build_bottom_bar(_root)
	_build_wheel(_root)
	_build_views(_root)
	_build_menus(_root)
	_build_toast(_root)
	hover = OrganHover.new()
	hover.blocked = _hover_blocked
	_root.add_child(hover)
	help = HelpOverlay.new()
	help.set_shortcuts(SHORTCUTS)
	help.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	help.grow_horizontal = Control.GROW_DIRECTION_BOTH
	help.grow_vertical = Control.GROW_DIRECTION_BOTH
	_root.add_child(help)
	overlay = _initial_overlay()
	_sync_overlay_buttons()
	_apply_overlay_legend()
	set_expert(_initial_expert(), false)
	Game.settings_changed.connect(func() -> void:
		var want: bool = bool(Game.settings.get("expert", false))
		if want != expert:
			set_expert(want, false))


## Calque au lancement : aucun (2026-12-29), pour que l'arbre se voie d'abord tel qu'il est, la scène aérée ; le
## joueur ou la joueuse l'allume au besoin (« Voir », touches 1 et 2). En automatisation, Flux comme avant
## (captures et tests ; DENDRO_OVERLAY le change).
static func _initial_overlay() -> String:
	if Game.is_automation():
		return "flux"
	return ""


## Mode Expert au lancement : réglage mémorisé (options) ; en automatisation, seulement DENDRO_EXPERT=1
## (le réglage réel de l'utilisateur ne doit pas changer les tests ni les captures).
static func _initial_expert() -> bool:
	if Game.is_automation():
		return OS.get_environment("DENDRO_EXPERT") == "1"
	return bool(Game.settings.get("expert", false))


func _no_focus(c: Control) -> Control:
	c.focus_mode = Control.FOCUS_NONE # Espace reste à lecture / pause
	return c


## La vue 3D d'une plante de l'atelier : pas de choix d'espèce, de terrain ni de graine (la plante est celle du
## jardin), et un bouton permanent pour revenir à l'atelier.
func set_plant_view() -> void:
	hide_site_controls()
	back_button.visible = true


## Cache « Arbre et site » (espèce, terrain, nouvelle graine) du menu ≡ : le récit choisit l'arbre.
func hide_site_controls() -> void:
	for n: Control in _site_nodes:
		n.visible = false
	# Concevoir sa plante (D, K, B) appartient au mode libre : une plante de l'atelier ou du récit ne se replante pas.
	if design_button != null:
		design_button.visible = false
	design_locked = true


func _bar_button(text: String, tip: String, toggle: bool = true) -> Button:
	var b: Button = _no_focus(Button.new()) as Button
	b.text = text
	b.toggle_mode = toggle
	b.theme_type_variation = "BarButton"
	b.tooltip_text = tip
	return b


# ------------------------------------------------------------------------------------------------ barre haute

func _build_top_bar(root: Control) -> void:
	var p: PanelContainer = PanelContainer.new()
	p.theme_type_variation = "BarPanel"
	p.set_anchors_preset(Control.PRESET_TOP_WIDE)
	p.offset_left = EDGE
	p.offset_right = -EDGE
	p.offset_top = EDGE
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	_info_panel = p
	root.add_child(p)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	_name_lbl = UiStyle.label("Chêne pédonculé", "")
	_name_lbl.add_theme_font_override("font", UiStyle.font(700))
	_name_lbl.add_theme_font_size_override("font_size", 16)
	h.add_child(_name_lbl)
	_sci_lbl = UiStyle.label("Quercus robur", "DimLabel")
	_sci_lbl.add_theme_font_override("font", UiStyle.font(400, true))
	h.add_child(_sci_lbl)
	_ident = UiStyle.label("", "")
	_ident.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ident.clip_text = true
	_ident.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_ident.mouse_filter = Control.MOUSE_FILTER_PASS
	h.add_child(_ident)
	# Signal urgent : triangle dessiné + texte, couleur dédiée.
	_alert = HBoxContainer.new()
	_alert.add_theme_constant_override("separation", 4)
	_alert.mouse_filter = Control.MOUSE_FILTER_PASS
	_alert.visible = false
	_alert.add_child(LegendGlyph.new("tri", UiStyle.on(UiStyle.URGENT)))
	_alert_lbl = UiStyle.label("", "UrgentLabel")
	_alert.add_child(_alert_lbl)
	h.add_child(_alert)
	h.add_child(VSeparator.new())
	for e: Array in PANELS:
		var id: String = e[0]
		if id in DESIGN_PANELS:
			continue
		var b: Button = _bar_button(e[1], "%s (%s) — %s" % [e[1], e[2], e[3]])
		b.toggled.connect(func(on: bool) -> void: _on_panel_button(id, on))
		_panel_buttons[id] = b
		h.add_child(b)
	rings_button = _panel_buttons["cernes"]
	flux_panel_button = _panel_buttons["flux"]
	soil_panel_button = _panel_buttons["sol"]
	mech_button = _panel_buttons["meca"]
	design_button = _bar_button("Concevoir ▾", "Concevoir sa plante : Conception (D), Comparer (K), Savoir (B)")
	design_button.toggled.connect(func(on: bool) -> void: _show_dropdown(_design_menu, design_button, on))
	h.add_child(design_button)
	h.add_child(VSeparator.new())
	overlay_button = _bar_button("Voir", "Voir (1 : l'eau du sol, 2 : les flux, 0 : rien) : un thème à la fois, peint sur l'arbre et le sol")
	overlay_button.toggled.connect(func(on: bool) -> void: _show_dropdown(_overlay_menu, overlay_button, on))
	h.add_child(overlay_button)
	expert_button = _bar_button("Chiffres", "Chiffres (I) : colonne permanente des valeurs, avec leur évolution depuis le début de la partie")
	expert_button.toggled.connect(func(on: bool) -> void: set_expert(on))
	h.add_child(expert_button)
	plate_button = _bar_button("Planche", "La planche botanique de cet arbre : son port, sa feuille, ses fleurs et fruits, ses cernes ; enregistrable en image PNG", false)
	plate_button.name = "Hud_Planche"
	plate_button.pressed.connect(func() -> void: plate_requested.emit())
	h.add_child(plate_button)
	help_button = _bar_button("?", "Aide : raccourcis clavier et souris (F1, ?, H)", false)
	help_button.pressed.connect(toggle_help)
	h.add_child(help_button)
	menu_button = _bar_button("≡", "Menu : espèce, terrain, nouvelle graine, repères, sauvegarde, pause")
	menu_button.toggled.connect(func(on: bool) -> void: _show_dropdown(_menu, menu_button, on))
	h.add_child(menu_button)


# ------------------------------------------------------------------------------------------------- barre basse

## Le curseur du temps du mode libre (TimeBar) : `row` (« ◂ 10 ans », curseur, année, « Côte à côte ») prend place
## dans la barre du bas, entre la vitesse et les interventions ; `extras` (le bandeau qui explique le passé, la
## ligne de la vue côte à côte) vont dans un bandeau juste au-dessus, montré seulement quand il a quelque chose à
## dire (set_time_extras_visible). Le cadrage de l'arbre (free_rect) et les clics (covers) en tiennent compte.
var _time_panel: PanelContainer
var _time_slot: HBoxContainer


func add_time_row(extras: Control, row: Control) -> void:
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_time_slot.add_child(row)
	if _time_panel == null:
		_time_panel = PanelContainer.new()
		_time_panel.name = "TimePanel"
		_time_panel.theme_type_variation = "BarPanel"
		_time_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		_time_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_time_panel.offset_left = EDGE
		_time_panel.offset_right = -EDGE
		_time_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		_time_panel.visible = false
		_bottom_panel.get_parent().add_child(_time_panel)
	_time_panel.add_child(extras)


## Le bandeau au-dessus de la barre du bas : seulement quand on regarde le passé ou que la vue côte à côte est ouverte.
func set_time_extras_visible(on: bool) -> void:
	if _time_panel != null and _time_panel.visible != on:
		_time_panel.visible = on


func _build_bottom_bar(root: Control) -> void:
	var p: PanelContainer = PanelContainer.new()
	p.theme_type_variation = "BarPanel"
	p.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_left = EDGE
	p.offset_right = -EDGE
	p.offset_bottom = -EDGE
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	_bottom_panel = p
	root.add_child(p)
	# Une seule barre (2026-12-27) : la lecture et sa vitesse, le temps (« ◂ 10 ans », le curseur des années déjà
	# poussées, « +10 ans » à l'autre bout), les interventions, l'eau du sol. Avant, deux barres l'une sur l'autre,
	# où « ◂ 10 ans » (revenir) et « +10 ans » (simuler) se lisaient dans deux bandeaux.
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	# Retour à l'atelier (vue 3D d'une plante de l'atelier seulement, voir set_plant_view).
	back_button = _bar_button("◂ L'atelier", "Revenir à l'atelier, là où la plante a été ouverte (Échap ouvre aussi le menu)", false)
	back_button.name = "Hud_Retour"
	back_button.visible = false
	back_button.pressed.connect(func() -> void: back_requested.emit())
	h.add_child(back_button)

	_play = _bar_button("‖ Pause", "Lecture / pause (Espace)")
	_play.button_pressed = true
	_play.custom_minimum_size = Vector2(104, 0)
	_play.toggled.connect(_on_play_toggled)
	play_button = _play
	# La roue des saisons (2026-12-29) mène le temps : le bouton reste l'état de la lecture (Espace, auto-tests),
	# caché de la barre.
	_play.visible = false
	h.add_child(_play)
	_on_play_toggled(true)
	# La vitesse : un bouton qui la dit, et ouvre ses préréglages et son curseur (_speed_menu).
	speed_button = _bar_button("", "Vitesse de la simulation : préréglages et curseur, de 1 heure à 10 ans par seconde")
	speed_button.name = "Hud_Vitesse"
	speed_button.custom_minimum_size = Vector2(112, 0)
	speed_button.toggled.connect(func(on: bool) -> void:
		_show_dropdown(_speed_menu, speed_button, on)
		if on:
			_place_speed_menu()
		if season_wheel != null:
			season_wheel.speed_open = on)
	speed_button.visible = false  # la vitesse se règle sur la roue (flèches, molette)
	h.add_child(speed_button)
	_speed_menu = _dropdown_panel()
	root.add_child(_speed_menu)
	var sv: VBoxContainer = VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	sv.custom_minimum_size = Vector2(260, 0)
	_speed_menu.add_child(sv)
	sv.add_child(UiStyle.label("VITESSE", "CardTitle"))
	var presets: HBoxContainer = HBoxContainer.new()
	presets.add_theme_constant_override("separation", 6)
	sv.add_child(presets)
	# Allumés quand ils sont la vitesse en cours (_sync_speed_presets).
	year10s_button = _bar_button("1 an en 10 s", "Vitesse : une année en 10 secondes, les saisons se suivent sous les yeux")
	year10s_button.name = "Hud_1an10s"
	year10s_button.pressed.connect(func() -> void:
		set_speed_days(SPEED_YEAR_IN_10S)
		set_playing(true)
		_sync_speed_presets())
	presets.add_child(year10s_button)
	fast_button = _bar_button("10 ans/s", "Vitesse maximale : dix années par seconde")
	fast_button.name = "Hud_10ansS"
	fast_button.pressed.connect(func() -> void:
		set_speed_days(MAX_SPEED_DAYS)
		set_playing(true)
		_sync_speed_presets())
	presets.add_child(fast_button)
	var srow: HBoxContainer = HBoxContainer.new()
	srow.add_theme_constant_override("separation", 6)
	sv.add_child(srow)
	_speed_slider = _no_focus(HSlider.new()) as HSlider
	# De 1 heure à 10 ans par seconde ; 1 jour par seconde au départ. Sous 1 jour par seconde, le jour et la
	# nuit se suivent (main.gd : soleil, nuit, échanges des feuilles au rythme de la lumière).
	# Arrondie au cran du curseur (0,001), pour que le maximum tombe pile sur un cran.
	_speed_slider.min_value = snappedf(log(1.0 / 24.0) / log(MAX_SPEED_DAYS), 0.001)
	_speed_slider.max_value = 1.0
	_speed_slider.step = 0.001
	_speed_slider.value = 0.0
	_speed_slider.custom_minimum_size = Vector2(170, 0)
	_speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speed_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_speed_slider.tooltip_text = "Vitesse de la simulation : de 1 heure à 10 ans par seconde. Sous 1 jour par seconde, le jour et la nuit se suivent."
	_speed_slider.value_changed.connect(_on_speed_changed)
	speed_slider = _speed_slider
	srow.add_child(_speed_slider)
	_speed_label = UiStyle.label("", "")
	_speed_label.custom_minimum_size = Vector2(72, 0)
	srow.add_child(_speed_label)
	var hint: Label = UiStyle.label("Sur la roue : molette, un cran ; flèche droite, lancer puis accélérer ; flèche gauche, remonter le temps.", "SmallLabel")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(260, 0)
	sv.add_child(hint)
	# Le temps : le curseur du mode libre (TimeBar, add_time_row) vient ici ; sans lui (vue d'une plante de
	# l'atelier, passage du récit), cet emplacement vide écarte simplement les interventions vers la droite.
	_time_slot = HBoxContainer.new()
	_time_slot.name = "TimeSlot"
	_time_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(_time_slot)
	jump_button = _bar_button("+10 ans", "Simuler dix années d'un coup (même effet que le panneau Taille)", false)
	jump_button.name = "Hud_Plus10ans"
	jump_button.pressed.connect(func() -> void: jump_requested.emit(10))
	h.add_child(jump_button)
	h.add_child(VSeparator.new())
	# Où vit la plante (plein air ou un espace de la grande serre) : dans le menu ≡, avec l'espèce et le terrain.
	shelter_option = _no_focus(OptionButton.new()) as OptionButton
	shelter_option.name = "Hud_Serre"
	shelter_option.fit_to_longest_item = false
	shelter_option.clip_text = true
	shelter_option.custom_minimum_size = Vector2(210, 0)
	shelter_option.add_item("Plein air", 0)
	for i: int in GreenhouseSpaces.SPACES.size():
		shelter_option.add_item(String(GreenhouseSpaces.SPACES[i][1]), i + 1)
		shelter_option.set_item_tooltip(i + 1, "%s : %s." % [GreenhouseSpaces.label(i), String(GreenhouseSpaces.SPACES[i][6])])
	shelter_option.tooltip_text = "Où vit la plante : en plein air, ou dans un espace de la grande serre (la nuit n'y descend pas sous son chauffage ; pas de pluie, un arrosage automatique rend chaque jour l'eau évaporée). Pour les plantes qui ne passeraient pas l'hiver dehors."
	shelter_option.item_selected.connect(func(i: int) -> void: shelter_selected.emit(i - 1))
	_site_nodes.append(shelter_option)
	drought_button = _bar_button("Sécheresse", "Sécheresse forcée : ni pluie, évaporation accrue (montre l'eau du sol)")
	drought_button.toggled.connect(func(on: bool) -> void:
		if on:
			set_overlay("eau")
		drought_toggled.emit(on))
	h.add_child(drought_button)
	prune_button = _bar_button("✂ Taille", "Outil de taille (T) : survoler une branche, clic pour couper ; ouvre le panneau Taille")
	prune_button.toggled.connect(func(on: bool) -> void:
		if on and slot.has_panel("taille"):
			slot.open("taille")
		elif not on and slot.current == "taille":
			slot.close()
		prune_toggled.emit(on))
	h.add_child(prune_button)
	storm_button = _bar_button("Tempête", "Tempête : une rafale frappe l'arbre maintenant, ce qui cède casse (vitesse réglable dans Mécanique ; ouvre ce panneau)", false)
	storm_button.pressed.connect(func() -> void: storm_requested.emit())
	h.add_child(storm_button)
	h.add_child(VSeparator.new())

	var wl: Button = _bar_button("Eau", "Eau du sol disponible dans la zone racinaire ; trait : seuil de sécheresse. Clic : voir l'eau du sol (1)", false)
	wl.theme_type_variation = "FlatButton"
	wl.pressed.connect(func() -> void: set_overlay("" if overlay == "eau" else "eau"))
	h.add_child(wl)
	_water_gauge = BulletGraph.new()
	_water_gauge.bands = PackedFloat32Array([SoilPanel.DRY, 0.6])
	_water_gauge.threshold = SoilPanel.DRY
	_water_gauge.bar_color = UiStyle.on(UiStyle.WATER)
	_water_gauge.custom_minimum_size = Vector2(90, 14)
	_water_gauge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_water_gauge)
	_water_pct = UiStyle.label("", "")
	_water_pct.custom_minimum_size = Vector2(44, 0)
	_water_pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(_water_pct)
	_on_speed_changed(_speed_slider.value)


## Crans de la molette sur la roue des saisons (jours simulés par seconde) : 1 h, 6 h, 1 jour, 3 jours, 10 jours,
## 1 mois, 1 an en 10 s, 3 mois, 1 an, 10 ans par seconde.
const WHEEL_SPEEDS: Array[float] = [1.0 / 24.0, 0.25, 1.0, 3.0, 10.0, 30.4, 36.5, 91.0, 365.0, 3650.0]


## La roue des saisons (SeasonWheel), en bas à droite au-dessus de la barre : le jour de l'année sur un cadran,
## lecture / pause au centre, la vitesse à la molette.
func _build_wheel(root: Control) -> void:
	season_wheel = SeasonWheel.new()
	season_wheel.name = "Hud_RoueSaisons"
	root.add_child(season_wheel)
	season_wheel.size = season_wheel.custom_minimum_size
	# Placée par free_rect (place_wheel) : en bas à droite de la zone 3D, à gauche d'un panneau ouvert, au-dessus du
	# bandeau du passé.
	season_wheel.play_pressed.connect(func() -> void:
		if rewinding:
			stop_rewind()
		else:
			set_playing(not is_playing()))
	season_wheel.forward_pressed.connect(_on_wheel_forward)
	season_wheel.rewind_pressed.connect(_on_wheel_rewind)
	season_wheel.speed_step.connect(step_speed)
	season_wheel.speed_menu_pressed.connect(func() -> void: speed_button.button_pressed = not speed_button.button_pressed)


## Vrai pendant que le temps remonte (flèche de gauche de la roue) : TimeBar recule l'arbre jour après jour, à la
## vitesse en cours ; la lecture est alors en pause.
var rewinding: bool = false


## Un cran de vitesse sur l'échelle de la roue (WHEEL_SPEEDS) : +1 plus vite, -1 plus lent.
func step_speed(dirn: int) -> void:
	var cur: float = pow(MAX_SPEED_DAYS, _speed_slider.value)
	var k: int = 0
	for i: int in WHEEL_SPEEDS.size():
		if WHEEL_SPEEDS[i] <= cur * 1.01:
			k = i
	if dirn < 0 and WHEEL_SPEEDS[k] >= cur * 0.99:
		k -= 1
	elif dirn > 0:
		k += 1
	set_speed_days(WHEEL_SPEEDS[clampi(k, 0, WHEEL_SPEEDS.size() - 1)])
	_sync_speed_presets()


## Flèche de droite : lancer le temps (depuis la pause ou le recul), puis l'accélérer d'un cran à chaque clic.
func _on_wheel_forward() -> void:
	if rewinding or not is_playing():
		set_playing(true)
	else:
		step_speed(1)


## Flèche de gauche : remonter le temps à la vitesse en cours, puis plus vite d'un cran à chaque clic.
func _on_wheel_rewind() -> void:
	if rewinding:
		step_speed(1)
		return
	set_playing(false)
	rewinding = true
	_sync_wheel_mode()


## Fin du recul (pause au centre de la roue, ou début de la suite atteint).
func stop_rewind() -> void:
	if rewinding:
		rewinding = false
		_sync_wheel_mode()


func _sync_wheel_mode() -> void:
	if season_wheel != null:
		season_wheel.set_mode(-1 if rewinding else (1 if is_playing() else 0))


# ---------------------------------------------------------------------------------------- vues nommées

## Colonne « Vue » en haut à gauche de la zone 3D (à droite des Chiffres quand ils sont ouverts) : posée sur la vue,
## sans réduire le cadrage (l'arbre est centré, la colonne ne couvre que le bord).
func _build_views(root: Control) -> void:
	var p: PanelContainer = PanelContainer.new()
	p.name = "Hud_Vues"
	p.theme_type_variation = "BarPanel"
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	_views_panel = p
	root.add_child(p)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	v.add_child(UiStyle.label("VUE", "CardTitle"))
	for e: Array in VIEW_BUTTONS:
		var vid: String = e[0]
		var vb: Button = _bar_button(e[1], e[2])
		vb.name = "Hud_Vue_" + vid
		vb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		vb.toggled.connect(func(on: bool) -> void:
			if on:
				view_requested.emit(vid)
			elif view_id() == "":
				view_requested.emit(""))  # le bouton de la vue en cours relâché : retour à l'arbre entier
		view_buttons[vid] = vb
		v.add_child(vb)


# -------------------------------------------------------------------------------------- menus déroulants

func _dropdown_panel() -> PanelContainer:
	var d: PanelContainer = PanelContainer.new()
	d.theme_type_variation = "MenuPanel"
	d.mouse_filter = Control.MOUSE_FILTER_STOP
	d.visible = false
	return d


func _build_menus(root: Control) -> void:
	_design_menu = _dropdown_panel()
	root.add_child(_design_menu)
	var dv: VBoxContainer = VBoxContainer.new()
	dv.add_theme_constant_override("separation", 4)
	_design_menu.add_child(dv)
	dv.add_child(UiStyle.label("CONCEVOIR SA PLANTE", "CardTitle"))
	for e: Array in PANELS:
		if not (String(e[0]) in DESIGN_PANELS):
			continue
		var pid: String = e[0]
		var db: Button = _no_focus(Button.new()) as Button
		db.text = "%s  (%s)" % [e[1], e[2]]
		db.alignment = HORIZONTAL_ALIGNMENT_LEFT
		db.tooltip_text = e[3]
		db.pressed.connect(func() -> void:
			_show_dropdown(_design_menu, design_button, false)
			design_button.set_pressed_no_signal(false)
			open_panel(pid))
		dv.add_child(db)
	# Calques (exclusivité gérée par set_overlay / _sync_overlay_buttons, pas par un ButtonGroup : un groupe
	# relâcherait les autres boutons avec signal, au milieu du changement)
	_overlay_menu = _dropdown_panel()
	root.add_child(_overlay_menu)
	var ov: VBoxContainer = VBoxContainer.new()
	ov.add_theme_constant_override("separation", 4)
	_overlay_menu.add_child(ov)
	ov.add_child(UiStyle.label("VOIR (UN SEUL À LA FOIS)", "CardTitle"))
	for e: Array in OVERLAYS:
		var id: String = e[0]
		var b: Button = _no_focus(Button.new()) as Button
		b.text = "%s  (%s)" % [e[1], e[2]]
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text = e[3]
		b.toggled.connect(func(on: bool) -> void:
			if on:
				set_overlay(id)
			elif overlay == id:
				set_overlay(""))
		ov.add_child(b)
		match id:
			"":
				none_button = b
			"eau":
				water_button = b
			"flux":
				flux_button = b
	# Menu ≡
	_menu = _dropdown_panel()
	root.add_child(_menu)
	var m: VBoxContainer = VBoxContainer.new()
	m.add_theme_constant_override("separation", 5)
	m.custom_minimum_size = Vector2(300, 0)
	_menu.add_child(m)
	var site_title: Label = UiStyle.label("ARBRE ET SITE", "CardTitle")
	m.add_child(site_title)
	_site_nodes.append(site_title)
	var gal: Button = _no_focus(Button.new()) as Button
	gal.name = "Hud_Galerie"
	gal.text = "Choisir une autre plante…"
	gal.alignment = HORIZONTAL_ALIGNMENT_LEFT
	gal.tooltip_text = "La galerie des plantes, avec leurs miniatures, leurs familles, le sol et l'âge de départ"
	gal.pressed.connect(func() -> void:
		_close_dropdowns()
		gallery_requested.emit())
	m.add_child(gal)
	_site_nodes.append(gal)
	var g: GridContainer = GridContainer.new()
	_site_nodes.append(g)
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 4)
	m.add_child(g)
	g.add_child(UiStyle.label("Espèce", "DimLabel"))
	species_option = _no_focus(OptionButton.new()) as OptionButton
	species_option.tooltip_text = "Espèce (relance la même graine sur le même site)"
	species_option.clip_text = true
	species_option.fit_to_longest_item = false
	species_option.custom_minimum_size = Vector2(210, 0)
	species_option.item_selected.connect(func(i: int) -> void: species_selected.emit(species_option.get_item_id(i)))
	g.add_child(species_option)
	g.add_child(UiStyle.label("Terrain", "DimLabel"))
	soil_option = _no_focus(OptionButton.new()) as OptionButton
	soil_option.tooltip_text = "Type de sol (relance la même graine)"
	soil_option.clip_text = true
	soil_option.fit_to_longest_item = false
	soil_option.custom_minimum_size = Vector2(210, 0)
	soil_option.item_selected.connect(func(i: int) -> void: soil_selected.emit(i))
	g.add_child(soil_option)
	g.add_child(UiStyle.label("Lieu", "DimLabel"))
	g.add_child(shelter_option)  # construit avec la barre du bas ; un des _site_nodes
	var seed_row: HBoxContainer = HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 8)
	m.add_child(seed_row)
	_site_nodes.append(seed_row)
	seed_button = _no_focus(Button.new()) as Button
	seed_button.text = "Nouvelle graine"
	seed_button.tooltip_text = "Un autre individu (autre graine, même espèce, même site)"
	seed_button.pressed.connect(func() -> void:
		_close_dropdowns()
		new_seed_requested.emit())
	seed_row.add_child(seed_button)
	_seed_label = UiStyle.label("", "DimLabel")
	_seed_label.tooltip_text = "Numéro de la graine : la même graine redonne le même arbre"
	_seed_label.mouse_filter = Control.MOUSE_FILTER_PASS
	_seed_label.visible = false  # le numéro reste interne (sauvegardes, comparaisons) : rien à en faire en jeu
	seed_row.add_child(_seed_label)
	var site_rule: ColorRect = UiStyle.rule(UiStyle.on(UiStyle.LINE_DIM))
	m.add_child(site_rule)
	_site_nodes.append(site_rule)
	m.add_child(UiStyle.label("AFFICHAGE", "CardTitle"))
	guides_button = _no_focus(CheckBox.new()) as CheckBox
	guides_button.text = "Repères d'échelle (G)"
	guides_button.tooltip_text = "Échelles de hauteur et de profondeur"
	guides_button.toggled.connect(func(on: bool) -> void: guides_toggled.emit(on))
	m.add_child(guides_button)
	expert_menu_check = _no_focus(CheckBox.new()) as CheckBox
	expert_menu_check.text = "Chiffres (I)"
	expert_menu_check.tooltip_text = "Colonne permanente des valeurs (réglage mémorisé, aussi dans Options)"
	expert_menu_check.toggled.connect(func(on: bool) -> void: set_expert(on))
	m.add_child(expert_menu_check)
	var hb: Button = _no_focus(Button.new()) as Button
	hb.text = "Aide des raccourcis (F1)"
	hb.alignment = HORIZONTAL_ALIGNMENT_LEFT
	hb.pressed.connect(func() -> void:
		_close_dropdowns()
		toggle_help())
	m.add_child(hb)
	m.add_child(UiStyle.rule(UiStyle.on(UiStyle.LINE_DIM)))
	m.add_child(UiStyle.label("PARTIE", "CardTitle"))
	for e: Array in [["Sauvegarde rapide (F5)", save_requested], ["Chargement rapide (F9)", load_requested],
			["Menu pause, options… (Échap)", pause_requested]]:
		var b: Button = _no_focus(Button.new()) as Button
		b.text = e[0]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var sig: Signal = e[1]
		b.pressed.connect(func() -> void:
			_close_dropdowns()
			sig.emit())
		m.add_child(b)


func _show_dropdown(d: PanelContainer, anchor: Button, on: bool) -> void:
	if on:
		for other: Array in [[_menu, menu_button], [_overlay_menu, overlay_button], [_design_menu, design_button], [_speed_menu, speed_button]]:
			if other[0] != d:
				(other[0] as Control).visible = false
				(other[1] as Button).set_pressed_no_signal(false)
		if d != _speed_menu and season_wheel != null:
			season_wheel.speed_open = false
	d.visible = on
	if on:
		d.size = d.get_combined_minimum_size()
		var r: Rect2 = anchor.get_global_rect()
		var view: Vector2 = _root.get_viewport_rect().size
		# Sous le bouton de la barre du haut ; au-dessus de celui de la barre du bas, aligné sur sa gauche.
		if r.position.y > view.y * 0.5:
			d.position = Vector2(clampf(r.position.x, EDGE, view.x - d.size.x - EDGE), r.position.y - d.size.y - 6.0)
		else:
			d.position = Vector2(clampf(r.end.x - d.size.x, EDGE, view.x - d.size.x - EDGE), r.end.y + 6.0)


## Le réglage fin de la vitesse s'ouvre à gauche de la roue des saisons, en bas aligné sur son cartouche (le bouton
## de vitesse de la barre est caché : la roue mène le temps).
func _place_speed_menu() -> void:
	if season_wheel == null or not season_wheel.is_visible_in_tree():
		return
	var r: Rect2 = season_wheel.get_global_rect()
	var view: Vector2 = _root.get_viewport_rect().size
	_speed_menu.size = _speed_menu.get_combined_minimum_size()
	var sz: Vector2 = _speed_menu.size
	_speed_menu.position = Vector2(clampf(r.position.x - sz.x - 6.0, EDGE, view.x - sz.x - EDGE),
		clampf(r.end.y - sz.y, EDGE, view.y - sz.y - EDGE))


func _close_dropdowns() -> void:
	_show_dropdown(_menu, menu_button, false)
	_show_dropdown(_overlay_menu, overlay_button, false)
	_show_dropdown(_design_menu, design_button, false)
	_show_dropdown(_speed_menu, speed_button, false)
	speed_button.set_pressed_no_signal(false)
	if season_wheel != null:
		season_wheel.speed_open = false
	menu_button.set_pressed_no_signal(false)
	overlay_button.set_pressed_no_signal(false)
	design_button.set_pressed_no_signal(false)


func is_menu_open() -> bool:
	return _menu.visible


func open_menu(on: bool) -> void:
	menu_button.button_pressed = on


# ----------------------------------------------------------------------------------------- colonne Expert

func _build_expert(root: Control) -> void:
	_expert_col = ScrollContainer.new()
	_expert_col.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_expert_col.mouse_filter = Control.MOUSE_FILTER_PASS
	_expert_col.visible = false
	root.add_child(_expert_col)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	v.custom_minimum_size = Vector2(EXPERT_W - 4.0, 0)
	_expert_col.add_child(v)
	_card_h = ValueCard.new("Hauteur")
	_card_h.definition = "Hauteur totale de l'arbre, du collet au bourgeon le plus haut. Courbe : depuis le début de la partie."
	_card_d = ValueCard.new("Diamètre à 1,30 m (DBH)")
	_card_d.definition = "Diamètre du tronc à hauteur de poitrine (1,30 m), la mesure de base du forestier. Courbe : depuis le début de la partie."
	_card_r = ValueCard.new("Réserves et état", true)
	_card_r.definition = "Réserves carbonées (amidon) en part du plein, et classe de vigueur. Trait du graphique : 60 % (en dessous, l'arbre est dit « en déclin » ; sous 25 %, « dépérissant »). Seuils d'affichage, pas des catégories publiées."
	_card_r.bullet.bands = PackedFloat32Array([0.25, 0.6])
	_card_r.bullet.threshold = 0.6
	_card_r.spark.y_min = 0.0
	_card_r.spark.y_max = 1.0
	_card_w = ValueCard.new("Eau du sol", true)
	_card_w.definition = "Eau disponible dans la zone racinaire, de 0 (point de flétrissement) à 100 % (capacité au champ). Trait : seuil de sécheresse (25 %)."
	_card_w.bullet.bands = PackedFloat32Array([SoilPanel.DRY, 0.6])
	_card_w.bullet.threshold = SoilPanel.DRY
	_card_w.bullet.bar_color = UiStyle.on(UiStyle.WATER)
	_card_w.spark.color = UiStyle.on(UiStyle.WATER)
	_card_w.spark.y_min = 0.0
	_card_w.spark.y_max = 1.0
	_card_w.spark.threshold = SoilPanel.DRY
	_card_t = ValueCard.new("Température et vent")
	_card_t.definition = "Température de l'air du jour et vent du jour à 10 m en terrain dégagé (moyen et rafale ; climat calé sur Rennes). Courbes : température, puis rafales."
	_card_root = ValueCard.new("Racines")
	_card_root.definition = "Profondeur atteinte par les racines et étalement horizontal (rayon). Courbe : profondeur depuis le début de la partie."
	for c: ValueCard in [_card_h, _card_d, _card_r, _card_w, _card_t, _card_root]:
		v.add_child(c)
	_state = _card_r.add_line("SmallLabel")
	_fallen_lbl = _card_r.add_line("UrgentLabel")
	_fallen_lbl.add_theme_font_size_override("font_size", 13)
	_fallen_lbl.text = "Arbre déraciné (chablis) : le tronc est mort, à terre"
	_fallen_lbl.visible = false
	_wind = _card_t.add_line("SmallLabel")
	_wind_spark = _card_t.add_spark()
	_root_spread = _card_root.add_line("SmallLabel")


func set_expert(on: bool, save: bool = true) -> void:
	expert = on
	_expert_col.visible = on
	if expert_button.button_pressed != on:
		expert_button.set_pressed_no_signal(on)
	if expert_menu_check.button_pressed != on:
		expert_menu_check.set_pressed_no_signal(on)
	_expert_age = 10.0
	if save and not Game.is_automation():
		Game.settings["expert"] = on
		Game.save_settings()
	expert_toggled.emit(on)


func is_expert_visible() -> bool:
	return _expert_col.visible


# ------------------------------------------------------------------------------------- légendes, bandeau

func _build_legends(root: Control) -> void:
	_legends = VBoxContainer.new()
	_legends.add_theme_constant_override("separation", 4)
	_legends.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_legends)
	overlay_legend = OverlayLegend.new()
	_legends.add_child(overlay_legend)
	_legend = OverlayLegend.new()
	var items: Array = []
	for i: int in SoilBlock.KIND_NAMES.size():
		items.append(["swatch", SoilBlock.KIND_COLORS[i], SoilBlock.KIND_NAMES[i]])
	_legend.set_items("Horizons", items)
	_legend.visible = false
	_legends.add_child(_legend)


func _build_toast(root: Control) -> void:
	_toast = PanelContainer.new()
	_toast.theme_type_variation = "UrgentPanel"
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.visible = false
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	_toast.add_child(h)
	h.add_child(LegendGlyph.new("tri", UiStyle.on(UiStyle.URGENT)))
	_toast_lbl = UiStyle.label("", "")
	_toast_lbl.add_theme_font_override("font", UiStyle.font(700))
	h.add_child(_toast_lbl)
	root.add_child(_toast)


## Bandeau urgent (tempête, mort du tronc...) : triangle + texte, quelques secondes sous la barre du haut.
func show_urgent(text: String, seconds: float = 5.0) -> void:
	_toast_lbl.text = text
	_toast.visible = true
	_toast_t = seconds
	_toast.size = _toast.get_combined_minimum_size()


## Opacité du sol 0..1 par le curseur du panneau Sol (même chemin qu'un glisser ; touche X).
func set_soil_opacity(v: float) -> void:
	soil_slider.value = clampf(v, 0.0, 1.0)


func set_legend_visible(on: bool) -> void:
	_legend.visible = on


func is_legend_visible() -> bool:
	return _legend.visible


# ----------------------------------------------------------------------------------------------- calques

## Calque actif : "" (aucun), "eau" ou "flux". Un seul à la fois.
func set_overlay(id: String) -> void:
	if id != "" and id != "eau" and id != "flux":
		id = ""
	if id == overlay:
		_sync_overlay_buttons()
		return
	overlay = id
	_sync_overlay_buttons()
	_apply_overlay_legend()
	if not Game.is_automation():
		Game.settings["voir"] = id
		Game.save_settings()
	overlay_changed.emit(id)
	flux_toggled.emit(id == "flux")


func _sync_overlay_buttons() -> void:
	if flux_button == null:
		return
	for pair: Array in [[none_button, ""], [water_button, "eau"], [flux_button, "flux"]]:
		var b: Button = pair[0]
		if b.button_pressed != (overlay == pair[1]):
			b.set_pressed_no_signal(overlay == pair[1])
	var name: String = "rien"
	for e: Array in OVERLAYS:
		if e[0] == overlay:
			name = e[1]
	overlay_button.text = "Voir : %s ▾" % name


func _apply_overlay_legend() -> void:
	match overlay:
		"eau":
			overlay_legend.set_items("Eau du sol", [
				["hatch", SoilBlock.WATER_DRY, "sec", "Sol sec : moins de 25 % de l'eau disponible (hachures)"],
				["solid", SoilBlock.WATER_MOIST, "humide", "Sol humide (aplat)"],
				["grid", SoilBlock.WATER_WET, "saturé", "Sol proche de la saturation : plus de 75 % (pois)"],
				["dash", TreeFluxView.COLORS["water"], "eau puisée (sève brute)", "Tirets longs : l'eau monte des racines aux feuilles"],
				["puff", TreeFluxView.COLORS["vapour"], "transpiration", "Nuages : vapeur d'eau rejetée par les feuilles"],
			])
			overlay_legend.visible = true
		"flux":
			var items: Array = []
			for r: Array in FluxPanel.ROWS:
				items.append([TreeFluxView.SHAPES[r[0]], TreeFluxView.COLORS[r[0]], r[3], r[2]])
			overlay_legend.set_items("Flux", items)
			overlay_legend.visible = true
		_:
			overlay_legend.visible = false


func is_overlay(id: String) -> bool:
	return overlay == id


# ------------------------------------------------------------------------------------------------ panneaux

func _on_panel_button(id: String, on: bool) -> void:
	if on:
		open_panel(id)
	elif slot.current == id:
		open_panel("")


## Ouvre le panneau `id` dans l'emplacement unique ("" : ferme). Seule porte d'entrée : boutons, touches, accroches
## et tests passent par ici (ou par les boutons, qui y mènent).
func open_panel(id: String) -> void:
	if id == "conception" and design_editor.is_valid():
		slot.open("")
		design_editor.call()
		return
	if id.begins_with("botanique"):  # « botanique » : la clé ; « botanique_fiche » : la fiche (captures)
		open_botany("fiche" if id == "botanique_fiche" else "cle")
		return
	if id != "" and not slot.has_panel(id):
		id = ""
	slot.open(id)


## L'écran Botanique (plein écran, main.gd) : ouvert par la touche N, le menu « Concevoir » et le Savoir.
var botany: Control
## « Conception » (touche D, menu « Concevoir ») ouvre l'éditeur de génome en plein écran (main.gd) au lieu du panneau.
var design_editor: Callable


## Un écran plein écran posé sur le jeu (l'éditeur de génome du mode libre).
func add_overlay(c: Control) -> void:
	_root.add_child(c)


## Ouvre l'écran Botanique sur la plante du jardin, dans la vue « cle » ou « fiche ».
func open_botany(view: String = "cle") -> void:
	if botany != null and not design_locked:
		botany.call("open", view)


func set_botany(c: Control) -> void:
	botany = c
	_root.add_child(c)


## Ajoute un panneau à l'emplacement (main.gd : flux, mécanique ; prune_tool.gd : taille).
func register_panel(id: String, c: Control, title: String) -> void:
	slot.register(id, c, title)


func current_panel() -> String:
	return slot.current


func _on_slot_changed(id: String) -> void:
	for k: String in _panel_buttons:
		var b: Button = _panel_buttons[k]
		if b.button_pressed != (k == id):
			b.set_pressed_no_signal(k == id)
	if prune_button.button_pressed != (id == "taille"):
		prune_button.set_pressed_no_signal(id == "taille")
		if id != "taille":
			prune_toggled.emit(false)
	if id == "flux" and overlay != "flux":
		set_overlay("flux")
	rings_toggled.emit(id == "cernes")
	mech_toggled.emit(id == "meca")
	panel_opened.emit(id)
	_free_key = []


func set_rings_visible(on: bool) -> void:
	if on:
		open_panel("cernes")
	elif slot.current == "cernes":
		open_panel("")


func is_rings_visible() -> bool:
	return slot.is_open("cernes")


func get_ring_view() -> RingView:
	return rings_panel.ring_view


# ---------------------------------------------------------------------------------------------- clavier

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var k: InputEventKey = event
	if not k.pressed or k.echo or k.ctrl_pressed or k.alt_pressed or k.meta_pressed:
		return
	var handled: bool = true
	if k.keycode == KEY_F1 or k.unicode == 63 or k.keycode == KEY_H:  # 63 = « ? » (Maj + , en AZERTY)
		toggle_help()
	elif k.keycode == KEY_ESCAPE and (help.visible or _menu.visible or _overlay_menu.visible or _design_menu.visible or _speed_menu.visible):
		help.visible = false
		_close_dropdowns()
	elif k.keycode == KEY_C:
		slot.toggle("cernes")
	elif k.keycode == KEY_L:
		slot.toggle("flux")
	elif k.keycode == KEY_S:
		slot.toggle("sol")
	elif k.keycode == KEY_D and not design_locked:
		open_panel("conception")
	elif k.keycode == KEY_K and not design_locked:
		slot.toggle("comparer")
	elif k.keycode == KEY_B and not design_locked:
		slot.toggle("savoir")
	elif k.keycode == KEY_N and not design_locked and botany != null:
		botany.call("toggle")
	elif k.keycode == KEY_I:
		set_expert(not expert)
	elif k.physical_keycode == KEY_1 or k.keycode == KEY_KP_1:
		set_overlay("" if overlay == "eau" else "eau")
	elif k.physical_keycode == KEY_2 or k.keycode == KEY_KP_2:
		set_overlay("" if overlay == "flux" else "flux")
	elif k.physical_keycode == KEY_0 or k.keycode == KEY_KP_0:
		set_overlay("")
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()


## Clic hors d'un menu déroulant : il se ferme (sans consommer le clic).
func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton) or not (event as InputEventMouseButton).pressed:
		return
	var p: Vector2 = (event as InputEventMouseButton).position
	if _speed_menu.visible and not _speed_menu.get_global_rect().has_point(p) and season_wheel != null \
			and not season_wheel.get_global_rect().has_point(p):
		_show_dropdown(_speed_menu, speed_button, false)
		speed_button.set_pressed_no_signal(false)
		season_wheel.speed_open = false
	for pair: Array in [[_menu, menu_button], [_overlay_menu, overlay_button], [_design_menu, design_button]]:
		var d: Control = pair[0]
		if not d.visible:
			continue
		if species_option.get_popup().visible or soil_option.get_popup().visible:
			continue
		if not d.get_global_rect().has_point(p) and not (pair[1] as Button).get_global_rect().has_point(p):
			_show_dropdown(d, pair[1], false)
			(pair[1] as Button).set_pressed_no_signal(false)


func toggle_help() -> void:
	help.visible = not help.visible
	if help.visible:
		help.size = help.get_combined_minimum_size()
		help.position = (_root.get_viewport_rect().size - help.size) * 0.5


# --------------------------------------------------------------------------------- disposition, zone 3D libre

## Le point d'écran est-il sur l'interface (barres, panneau, colonne, menus) ? Sert à l'outil de taille et au survol.
func covers(p: Vector2) -> bool:
	for c: Control in [_info_panel, _bottom_panel, _time_panel, _views_panel, slot, _expert_col, _menu, _overlay_menu, _design_menu, _speed_menu, help, overlay_legend, _legend, _toast, botany]:
		if c != null and c.is_visible_in_tree() and c.get_global_rect().has_point(p):
			return true
	return false


func _hover_blocked() -> bool:
	if slot.current == "taille":
		return true
	var p: Vector2 = _root.get_viewport().get_mouse_position()
	return covers(p) or _root.get_viewport().gui_get_hovered_control() != null


## free_rect à chaque image pour le cadrage : recalculé dès que la taille de la vue, l'échelle, le panneau ouvert,
## le mode Expert ou les légendes changent, sinon au plus toutes les FREE_RECT_REFRESH_MS.
const FREE_RECT_REFRESH_MS: int = 200
var _free_cache: Rect2
var _free_key: Array = []
var _free_time: int = -1000000


func free_rect_cached(view: Vector2) -> Rect2:
	var key: Array = [view, get_window().content_scale_factor, slot.current, slot.visible, _expert_col.visible,
		overlay_legend.visible, _legend.visible, _info_panel.size, _bottom_panel.size,
		_time_panel.get_combined_minimum_size() if _time_panel != null and _time_panel.visible else Vector2.ZERO]
	var now: int = Time.get_ticks_msec()
	if key != _free_key or now - _free_time >= FREE_RECT_REFRESH_MS:
		_free_key = key
		_free_time = now
		_free_cache = free_rect(view)
	return _free_cache


## Partie de la vue (unités du canevas) que l'interface ne couvre pas : sous la barre du haut, au-dessus des légendes
## et de la barre du bas, à droite de la colonne Expert, à gauche du panneau ouvert. La caméra y cadre l'arbre.
func free_rect(view: Vector2) -> Rect2:
	var top: float = _info_panel.position.y + _info_panel.size.y + GAP
	var bar_y: float = view.y - EDGE - _bottom_panel.get_combined_minimum_size().y
	if _time_panel != null and _time_panel.visible:
		_time_panel.offset_bottom = bar_y - view.y - GAP
		_time_panel.offset_top = _time_panel.offset_bottom - _time_panel.get_combined_minimum_size().y
		bar_y += _time_panel.offset_top - _time_panel.offset_bottom - GAP
	var left: float = EDGE
	if _expert_col.visible:
		left = EDGE + EXPERT_W + GAP
	_views_panel.size = _views_panel.get_combined_minimum_size()
	_views_panel.position = Vector2(left, top)
	var right: float = layout_side_panels(view, top, bar_y - GAP)
	place_wheel(right, bar_y)
	# Les légendes s'arrêtent avant la roue (elles passent à la ligne plutôt que dessous).
	var legend_right: float = season_wheel.position.x - GAP if season_wheel != null else right
	var bottom: float = _layout_legends(left, legend_right, bar_y) - GAP
	return Rect2(left, top, maxf(right - left, 200.0), maxf(bottom - top, 200.0))


## La roue des saisons dans le coin bas droit de la zone 3D : bord droit `right` (le panneau ouvert ou le bord de
## l'écran), au-dessus de `bar_y` (la barre du bas ou le bandeau du passé).
func place_wheel(right: float, bar_y: float) -> void:
	if season_wheel == null:
		return
	var sz: Vector2 = season_wheel.custom_minimum_size
	season_wheel.size = sz
	season_wheel.position = Vector2(right - sz.x - EDGE, bar_y - GAP - sz.y)


## Place l'emplacement du panneau (à droite, entre les barres) et la colonne Expert (à gauche). Renvoie la limite
## droite de la zone 3D. (Nom gardé : l'ancienne colonne de panneaux empilés.)
func layout_side_panels(view: Vector2, top: float, bottom: float) -> float:
	_expert_col.position = Vector2(EDGE, top)
	_expert_col.size = Vector2(EXPERT_W, maxf(bottom - top, 100.0))
	if not slot.visible:
		return view.x - EDGE
	var p: Control = slot.panel(slot.current)
	if p != null and p.has_meta("dock_fit"):
		(p.get_meta("dock_fit") as Callable).call(100000.0)
	var h: float = minf(slot.natural_height(), bottom - top)
	var w: float = maxf(PanelSlot.WIDTH, slot.get_combined_minimum_size().x)
	slot.size = Vector2(w, maxf(h, 120.0))
	slot.position = Vector2(view.x - EDGE - w, top)
	return slot.position.x - GAP


## Légendes au-dessus de la barre du bas, alignées sur la zone 3D. Renvoie le haut du bloc (ou bar_y sans légende).
func _layout_legends(left: float, right: float, bar_y: float) -> float:
	var any: bool = overlay_legend.visible or _legend.visible
	_legends.visible = any
	if not any:
		return bar_y
	# Largeur bornée par la zone 3D : les légendes passent à la ligne plutôt que de glisser sous le panneau
	# (la hauteur du retour à la ligne est connue après le tri du conteneur, à la mise à jour suivante).
	var line: float = 0.0
	for l: OverlayLegend in [overlay_legend, _legend]:
		if l.visible:
			line = maxf(line, l.line_width())
	var w: float = minf(line, maxf(right - left, 200.0))
	_legends.size = Vector2(w, 0.0)
	var sz: Vector2 = Vector2(w, _legends.get_combined_minimum_size().y)
	_legends.size = sz
	_legends.position = Vector2(left, bar_y - GAP - sz.y)
	return _legends.position.y


## Rectangles (canevas) des panneaux latéraux visibles (tests) : l'emplacement unique.
func side_panel_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if slot.visible:
		out.append(Rect2(slot.global_position, slot.size))
	return out


func _process(delta: float) -> void:
	if _toast.visible:
		_toast_t -= delta
		var view: Vector2 = _root.get_viewport_rect().size
		_toast.position = Vector2((view.x - _toast.size.x) * 0.5, _info_panel.position.y + _info_panel.size.y + 14.0)
		_toast.modulate.a = clampf(_toast_t, 0.0, 1.0)
		if _toast_t <= 0.0:
			_toast.visible = false


# ------------------------------------------------------------------------------------- lecture et vitesse

## L'espace de la grande serre affiché (-1 : plein air), sans signal (un arbre rechargé, une nouvelle graine).
func show_shelter(index: int) -> void:
	if shelter_option != null:
		shelter_option.select(clampi(index + 1, 0, shelter_option.item_count - 1))


func reset_drought_button() -> void:
	if drought_button.button_pressed:
		drought_button.button_pressed = false


## Verrous d'un passage du récit (§7.2) : on cache, on ne grise pas (règle A8). Drapeaux : especes, sol, graine,
## taille, tempete, secheresse, sauvegarde_rapide ; vitesse_max_ans_s plafonne la vitesse (0 : aucun plafond).
func apply_story_locks(locks: Dictionary) -> void:
	var hide: Callable = func(c: Control, on: bool) -> void:
		if c != null and on:
			c.visible = false
	hide.call(species_option.get_parent() as Control, bool(locks.get("especes", false)) or bool(locks.get("sol", false)))
	hide.call(seed_button.get_parent() as Control, bool(locks.get("graine", false)))
	if bool(locks.get("especes", false)) and bool(locks.get("sol", false)) and bool(locks.get("graine", false)):
		var m: Node = species_option.get_parent().get_parent()
		var title: Node = m.get_child(0)
		if title is Label:
			(title as Label).visible = false
	hide.call(prune_button, bool(locks.get("taille", false)))
	hide.call(storm_button, bool(locks.get("tempete", false)))
	hide.call(drought_button, bool(locks.get("secheresse", false)))
	if bool(locks.get("sauvegarde_rapide", false)):
		for b: Node in species_option.get_parent().get_parent().get_children():
			if b is Button and ((b as Button).text.begins_with("Sauvegarde rapide") or (b as Button).text.begins_with("Chargement rapide")):
				(b as Button).visible = false
			if b is Label and (b as Label).text == "PARTIE":
				(b as Label).visible = false
	var vmax: float = float(locks.get("vitesse_max_ans_s", 0.0))
	if vmax > 0.0:
		_speed_slider.max_value = clampf(log(vmax * 365.0) / log(MAX_SPEED_DAYS), 0.0, 1.0)
	if bool(locks.get("tempete", false)) and _panel_buttons.has("meca"):
		pass  # le panneau Mécanique reste lisible ; son bouton Tempête est caché par le PassageController


func set_playing(on: bool) -> void:
	_play.button_pressed = on


## Vitesse en jours simulés par seconde (curseur logarithmique, de 1 heure à 10 ans par seconde).
func set_speed_days(dps: float) -> void:
	var v: float = log(clampf(dps, 1.0 / 24.0, MAX_SPEED_DAYS)) / log(MAX_SPEED_DAYS)
	_speed_slider.value = clampf(v, _speed_slider.min_value, _speed_slider.max_value)


## Vue nommée enfoncée ("" : aucune, l'arbre entier).
func view_id() -> String:
	for k: String in view_buttons:
		if (view_buttons[k] as Button).button_pressed:
			return k
	return ""


## Montre ou cache le bouton d'une vue de saison (fleur, fruit, graine) ; vrai quand il vient de disparaître alors
## qu'il était enfoncé (la vue n'a plus d'objet : main.gd revient à l'arbre entier).
func set_view_available(id: String, on: bool) -> bool:
	var b: Button = view_buttons.get(id)
	if b == null or b.visible == on:
		return false
	b.visible = on
	if not on and b.button_pressed:
		b.set_pressed_no_signal(false)
		return true
	return false


## Les boutons de vue suivent la caméra (touches R, E, nouvelle graine) sans réémettre.
func set_view_active(id: String) -> void:
	for k: String in view_buttons:
		var b: Button = view_buttons[k]
		if b.button_pressed != (k == id):
			b.set_pressed_no_signal(k == id)


func is_playing() -> bool:
	return _play.button_pressed


func set_seed_text(seed_value: int) -> void:
	_seed_label.text = "graine n° %d" % seed_value


func _on_play_toggled(on: bool) -> void:
	# Le geste du clic, avec son signe : à l'arrivée (en pause), « ▶ Lecture » dit qu'il faut lancer le temps.
	_play.text = "‖ Pause" if on else "▶ Lecture"
	if on:
		rewinding = false
	_sync_wheel_mode()
	play_toggled.emit(on)


func _on_speed_changed(v: float) -> void:
	var dps: float = pow(MAX_SPEED_DAYS, v)
	_speed_label.text = _speed_text(dps)
	_sync_speed_presets()
	if speed_button != null:
		var preset: bool = year10s_button.button_pressed
		speed_button.text = "%s ▾" % ("1 an en 10 s" if preset else _speed_text(dps))
	speed_changed.emit(dps)


## « 1 an en 10 s » et « 10 ans/s » enfoncés quand la vitesse en cours est la leur (à 2 % près : le curseur va par
## crans de 0,001).
func _sync_speed_presets() -> void:
	if year10s_button == null or fast_button == null:
		return
	var dps: float = pow(MAX_SPEED_DAYS, _speed_slider.value)
	for pair: Array in [[year10s_button, SPEED_YEAR_IN_10S], [fast_button, MAX_SPEED_DAYS]]:
		var b: Button = pair[0]
		var on: bool = absf(dps / float(pair[1]) - 1.0) < 0.02
		if b.button_pressed != on:
			b.set_pressed_no_signal(on)


static func _speed_text(dps: float) -> String:
	if dps < 0.97:
		var hh: int = maxi(1, roundi(dps * 24.0))
		return "%d h/s" % hh
	if dps < 28.0:
		var n: int = maxi(1, roundi(dps))
		return "%d jour/s" % n if n == 1 else "%d jours/s" % n
	if dps < 330.0:
		var mo: int = maxi(1, roundi(dps / 30.4))
		return "%d mois/s" % mo
	var yr: float = dps / 365.0
	if yr < 9.5:
		var s: String = ("%.1f" % yr).replace(".", ",")
		if s.ends_with(",0"):
			s = s.trim_suffix(",0")
		return s + (" an/s" if yr < 1.5 else " ans/s")
	return "%d ans/s" % roundi(yr)


static func date_text(day_of_year: int) -> String:
	var d: int = day_of_year
	for i: int in 12:
		if d <= MONTH_DAYS[i]:
			return "%d %s" % [d, MONTHS[i]]
		d -= MONTH_DAYS[i]
	return "31 décembre"


# ------------------------------------------------------------------------------------------- mise à jour

## Rafraîchit la barre du haut, la jauge, l'historique, les cartes (4 fois par seconde au plus) et les cernes
## (seulement quand le nombre d'années change).
func update_from(sim: TreeSim, delta: float = 0.0) -> void:
	var age: float = sim.get_age_years()
	var year: int = sim.get_year()
	var doy: int = sim.get_day_of_year()
	var alive: bool = sim.get_trunk_alive()
	var ph: int = clampi(sim.get_phase(), 0, 5)
	var ever: bool = sim.get_evergreen()
	var season: String = (SEASONS_SHORT_EVERGREEN if ever else SEASONS_SHORT)[ph] if alive else "tronc mort"
	# Fleurs ouvertes (le pêcher fleurit avant ses feuilles, encore en repos) : la floraison prime sur la phase.
	var bloom: float = sim.get_bloom_progress()
	if alive and ph <= 2 and bloom > 0.02 and bloom < 0.98 and sim.get_flower_density() > 0.05:
		season = "Floraison"
	# Sans « an N » (le curseur du temps l'affiche déjà) : à 1280 px, la saison était coupée (« 11 mai, … »).
	_ident.text = "· %s ans · %s%s · %s" % [UiStyle.num(age, 1), date_text(doy), hour_text, season]
	if sim.is_bed():
		# Arc « potager » : une planche n'a ni âge d'arbre ni phase de feuillage ; le stade de la culture en place.
		_ident.text = "· planche · %s, an %d · %s" % [date_text(doy), year, GardenView.stage_text(sim.get_bed_info(), String(sim.get_produce_traits().get("organ", "")))]
	_ident.tooltip_text = "Âge %s ans · %s de l'année %d · %s" % [UiStyle.num(age, 1), date_text(doy), year,
		(PHASES_EVERGREEN if ever else PHASES)[ph] if alive else "tronc mort"]
	if season_wheel != null:
		season_wheel.set_state(float(doy), -1 if rewinding else (1 if is_playing() else 0), date_text(doy),
			"an %d · %s ans · %s%s" % [year, UiStyle.num(age, 1), "recul " if rewinding else "", _speed_label.text])
	var water: float = sim.get_soil_water()
	_water_gauge.set_value(water)
	_water_pct.text = "%d %%" % roundi(water * 100.0)
	# État : une fois par année simulée, ou quand le tronc meurt ou tombe (`get_vitality` construit un dictionnaire).
	var vkey: int = year * 4 + (2 if alive else 0) + (1 if sim.get_height_m() > 0.5 else 0)
	if vkey != _state_key:
		_state_key = vkey
		var vd: Dictionary = sim.get_vitality()
		var st: String = vitality_text(vd)
		_state.text = st if st != "" else "État : —"
		_update_alert(vd, sim)
		if bool(vd.get("modelled", false)) and int(vd.get("death_age", -1)) < 0:
			var r: float = float(vd.get("reserve", 1.0))
			history.sample("reserve", sim.get_days_elapsed(), r, true)
			_card_r.bullet.set_value(r)
			_card_r.set_value("%d %%" % roundi(100.0 * r))
		elif bool(vd.get("modelled", false)):
			_card_r.bullet.set_value(0.0)
			_card_r.set_value("mort")
	var sb: int = sim.get_last_stem_break_year()
	if not _fallen_lbl.visible or _fallen_lbl.text.begins_with("Tronc"):
		_fallen_lbl.visible = sb >= 0
		if sb >= 0:
			_fallen_lbl.text = "Tronc cassé l'an %d : chandelle, rejets épicormiques" % sb
	var w: Vector3 = sim.get_wind_today()
	_wind.text = "Vent : %s m/s, rafale %s m/s (%d km/h)" % [UiStyle.num(w.x, 1), ("%.0f" % w.y), roundi(w.y * 3.6)]
	_record_history(sim, w)
	_expert_age += delta
	if _expert_col.visible and (_expert_age >= 0.25 or delta == 0.0):
		_expert_age = 0.0
		_refresh_cards(sim, w)
	soil_panel.refresh(sim, soil_option.get_item_text(soil_option.selected) if soil_option.selected >= 0 else "", delta if delta > 0.0 else 1.0)
	if year != _last_ring_year:
		_last_ring_year = year
		rings_panel.ring_view.contrast = sim.get_ring_contrast()
		rings_panel.set_data(sim.get_ring_widths(), sim.get_ring_stress(), sim.get_ring_earlywood_fraction(), sim.get_ring_forced_drought())


## Échantillonne l'historique de la partie (pas en jours simulés, voir GameHistory) : au plus une fois par image.
func _record_history(sim: TreeSim, w: Vector3) -> void:
	var day: int = sim.get_days_elapsed()
	history.sample("height", day, sim.get_height_m())
	history.sample("dbh", day, sim.get_trunk_diameter_cm())
	history.sample("water", day, sim.get_soil_water())
	history.sample("temp", day, sim.get_temperature_c())
	history.sample("gust", day, w.y)
	history.sample("root_depth", day, sim.get_root_depth_m())


## Échantillon pendant une avance directe (sans images : départ à 10, 40 ou 100 ans, captures) : les mêmes séries,
## et les réserves une fois par année simulée.
func sample_history(sim: TreeSim) -> void:
	_record_history(sim, sim.get_wind_today())
	var y: int = sim.get_year()
	if y != _hist_year:
		_hist_year = y
		var vd: Dictionary = sim.get_vitality()
		if bool(vd.get("modelled", false)) and int(vd.get("death_age", -1)) < 0:
			history.sample("reserve", sim.get_days_elapsed(), float(vd.get("reserve", 1.0)), true)


func _refresh_cards(sim: TreeSim, w: Vector3) -> void:
	_card_h.set_value("%s m" % UiStyle.num(sim.get_height_m(), 1))
	_card_h.set_series(history.values("height"))
	_card_h.trend = GameHistory.trend_text(history.change("height"), "m")
	_card_d.set_value("%s cm" % UiStyle.num(sim.get_trunk_diameter_cm(), 1))
	_card_d.set_series(history.values("dbh"))
	_card_d.trend = GameHistory.trend_text(history.change("dbh"), "cm")
	_card_r.set_series(history.values("reserve"))
	_card_r.trend = GameHistory.trend_text(100.0 * history.change("reserve", 730), "points", 0, "en deux ans")
	var water: float = sim.get_soil_water()
	_card_w.set_value("%d %%" % roundi(water * 100.0))
	_card_w.bullet.set_value(water)
	_card_w.set_series(history.values("water"))
	_card_w.trend = GameHistory.trend_text(100.0 * history.change("water", 30), "points", 0, "en un mois")
	_card_t.set_value("%s °C" % UiStyle.num(sim.get_temperature_c(), 1))
	_card_t.set_series(history.values("temp"))
	_wind_spark.set_data(history.values("gust"))
	_card_t.trend = "Vent du jour : moyen %s m/s, rafale %s m/s" % [UiStyle.num(w.x, 1), UiStyle.num(w.y, 0)]
	_card_root.set_value("%s m" % UiStyle.num(sim.get_root_depth_m(), 1))
	_card_root.set_series(history.values("root_depth"))
	_card_root.trend = GameHistory.trend_text(history.change("root_depth"), "m")
	_root_spread.text = "Étalement : %s m (rayon)" % UiStyle.num(sim.get_root_spread_m(), 1)


## Signal urgent dans la barre du haut : déclin, dépérissement, mort du tronc, chablis, tronc cassé.
func _update_alert(vd: Dictionary, sim: TreeSim) -> void:
	var txt: String = ""
	var level: int = 0
	if sim.get_uprooted().x >= 0.0:
		txt = "Déraciné"
		level = 2
	elif bool(vd.get("modelled", false)) and int(vd.get("death_age", -1)) >= 0:
		txt = "Tronc mort"
		level = 2
	elif bool(vd.get("modelled", false)):
		var r: float = float(vd.get("reserve", 1.0))
		var v: float = float(vd.get("vigour", 1.0))
		if v < 0.35 or r < 0.25:
			txt = "Dépérissant"
			level = 2
		elif v < 0.7 or r < 0.6:
			txt = "En déclin"
			level = 1
	if txt == "" and sim.get_last_stem_break_year() >= 0:
		txt = "Tronc cassé"
		level = 1
	_alert_text = txt
	_state_level = level
	_alert.visible = txt != ""
	_alert_lbl.text = txt
	_alert.tooltip_text = vitality_text(vd)


func alert_text() -> String:
	return _alert_text if _alert.visible else ""


## Ligne « État » depuis `TreeSim.get_vitality()` : classe de vigueur et réserves tant que le tronc vit ; une fois
## mort, âge et cause, chandelle et chute attendue, rejets de souche. "" quand l'espèce n'a pas de bilan carboné
## (génome sans `maintenance_per_m`). Les classes de vigueur sont des conventions d'affichage (seuils de l'indice
## de vigueur et des réserves), pas des catégories publiées. Un hôte de scolytes (épicéa) en année de crise
## (réserves épuisées) montre aussi son risque annuel d'attaque (`bark_beetle_probability`, `dendro_core::vitality`) ;
## une mort par scolytes se lit « Cause : scolytes … ».
static func vitality_text(d: Dictionary) -> String:
	if not bool(d.get("modelled", false)):
		return ""
	var death: int = int(d.get("death_age", -1))
	if death < 0:
		var r: float = float(d.get("reserve", 1.0))
		var v: float = float(d.get("vigour", 1.0))
		var cls: String = "vigoureux"
		if v < 0.35 or r < 0.25:
			cls = "dépérissant"
		elif v < 0.7 or r < 0.6:
			cls = "en déclin"
		var txt_alive: String = "État : %s — réserves %d %%" % [cls, roundi(100.0 * r)]
		var bb: float = float(d.get("bark_beetle_probability", 0.0))
		if bb > 0.0:
			txt_alive += "\nRisque de scolytes : %s %% par an (arbre affaibli)" % ("%.1f" % (100.0 * bb)).replace(".", ",")
		return txt_alive
	var cause: String = String(d.get("cause", ""))
	var txt: String = "État : tronc mort à %d ans" % death
	if cause != "":
		txt += "\nCause : " + cause
	if bool(d.get("standing_dead", false)):
		var left: int = int(d.get("collapse_in", -1))
		txt += "\nMort sur pied" + (", chute dans ~%d ans" % left if left > 0 else "")
	elif bool(d.get("collapsed", false)):
		txt += "\nTronc effondré"
	if bool(d.get("resprouted", false)):
		txt += "\nRejets de souche" + (" vivants" if bool(d.get("alive", false)) else " morts")
	return txt


## L'arbre est à terre (déraciné) : une ligne explicite et le signal urgent.
func set_fallen(on: bool) -> void:
	_fallen_lbl.text = "Arbre déraciné (chablis) : le tronc est mort, à terre ; la souche peut rejeter selon l'essence"
	_fallen_lbl.visible = on
	_state_key = -1


## L'arbre a changé hors du temps normal (graine, coupe, annulation, chargement) : cernes et état sont relus.
func force_ring_refresh() -> void:
	_last_ring_year = -1
	_state_key = -1
	rings_panel.ring_view.reset_view()


## Nouvelle partie (graine, espèce, terrain, chargement) : l'historique des sparklines repart de zéro.
func reset_history() -> void:
	history.reset()
	_hist_year = -1
	_expert_age = 10.0


# ------------------------------------------------------------------------------------------ espèce, terrain

## Remplit le choix du terrain ; au-delà des étiquettes françaises connues, le nom du cœur.
func set_soil_names(names: PackedStringArray) -> void:
	soil_option.clear()
	for i: int in names.size():
		soil_option.add_item(SOIL_LABELS[i] if i < SOIL_LABELS.size() else names[i])


func select_soil(index: int) -> void:
	if index >= 0 and index < soil_option.item_count:
		soil_option.select(index)


## Remplit le choix de l'espèce avec les noms français, groupés par catégorie (« Feuillus », « Fruitiers »,
## « Résineux » ; le cœur liste déjà les espèces groupées). L'id de chaque entrée est l'indice de l'espèce.
func set_species_names(common: PackedStringArray, scientific: PackedStringArray, categories: PackedStringArray = PackedStringArray()) -> void:
	_species_common = common
	_species_sci = scientific
	species_option.clear()
	var last: String = ""
	for i: int in common.size():
		var cat: String = categories[i] if i < categories.size() else ""
		if cat != "" and cat != last:
			species_option.add_separator(cat)
			last = cat
		species_option.add_item(common[i], i)


## Sélectionne l'entrée et affiche l'espèce dans la barre du haut (nom commun en gras, nom latin en italique).
func select_species(index: int) -> void:
	if index < 0 or index >= _species_common.size():
		return
	species_option.select(species_option.get_item_index(index))
	_name_lbl.text = _species_common[index]
	_sci_lbl.text = _species_sci[index] if index < _species_sci.size() else ""


## Couleur d'écorce de l'espèce simulée, pour l'anneau d'écorce de la coupe.
func set_bark_color(c: Color) -> void:
	rings_panel.ring_view.set_bark_color(c)


## Thème unique : tous les Labels et Buttons sous le Hud (test de la taille minimale de police).
func all_text_controls() -> Array[Control]:
	var out: Array[Control] = []
	for n: Node in _root.find_children("*", "Control", true, false):
		if n is Label or n is Button:
			out.append(n as Control)
	return out
