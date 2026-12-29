class_name TimeBar
extends VBoxContainer
## Le curseur du temps du mode libre : sa ligne prend place dans la barre du bas, entre la vitesse et les
## interventions, « ◂ 10 ans » à gauche et « +10 ans » (Hud.jump_button) à droite, ou « Aujourd'hui ▸ » à sa place
## quand on regarde le passé ; le bandeau d'explication et la ligne de la vue côte à côte s'ouvrent au-dessus,
## seulement quand ils servent (Hud.add_time_row, Hud.set_time_extras_visible).
##
## Le moteur garde une copie de l'arbre au début de chaque année (dendro_core::history ; une sur deux, sur
## quatre... au-delà de 256 Mo, à partir de 200 ans environ pour un chêne). Glisser le curseur vers une année
## passée remet l'arbre à cette année : la copie la plus proche avant elle, puis quelques jours ou années
## rejoués à l'identique (quelques millisecondes à 40 ms pour un chêne de 200 ans). Avancer ensuite refait
## exactement le même arbre, coupes, tempêtes et sécheresses comprises, chacune revenant à son jour.
##
## Règle de la suite abandonnée : une nouvelle intervention faite dans le passé (coupe, tempête, sécheresse,
## serre) efface tout ce qui suivait ; une nouvelle suite part de ce jour. L'ancienne suite n'est pas perdue :
## elle est écrite dans les sauvegardes (« Charger ») sous le nom « Suite abandonnée : de l'an A à l'an B », et
## un message le dit au joueur ou à la joueuse. Le bandeau sous le curseur l'annonce avant le geste.
##
## « Comparer » ouvre la vue côte à côte (TimeCompare) : le même arbre à un autre âge, taillé et sans taille,
## ou une autre espèce au même âge.

const Y: int = 365

var host: Node3D
var sim: TreeSim
var hud: Hud
var slider: HSlider
var compare: TimeCompare
var _year_l: Label
var _note: Label
var _back10: Button
var _now_b: Button
var _compare_b: Button
var _dragging: bool = false
var _age: float = 1.0
## Recul (flèche de gauche de la roue des saisons, Hud.rewinding) : jours à reculer, temps depuis le dernier recul.
var _rew_days: float = 0.0
var _rew_wait: float = 0.0
## Le recul remet l'arbre au plus 8 fois par seconde : chaque saut rejoue depuis la copie du début d'année.
const REWIND_STEP_S: float = 0.125
## Dernière suite abandonnée écrite dans les sauvegardes (chemin, lu par l'auto-test).
var last_abandoned_path: String = ""
var last_abandoned_name: String = ""


func setup(main: Node3D) -> void:
	host = main
	sim = main.get("sim") as TreeSim
	hud = main.get("hud") as Hud
	name = "TimeBar"
	add_theme_constant_override("separation", 2)
	var h: HBoxContainer = HBoxContainer.new()
	h.name = "TimeRow"
	h.add_theme_constant_override("separation", 6)
	_back10 = _bar_button("◂ 10 ans")
	_back10.focus_mode = Control.FOCUS_NONE
	_back10.tooltip_text = "Revenir dix ans en arrière (l'arbre redevient celui de cette année-là)"
	_back10.pressed.connect(func() -> void: seek_day(sim.get_days_elapsed() - 10 * Y))
	h.add_child(_back10)
	slider = HSlider.new()
	slider.name = "TimeSlider"
	slider.focus_mode = Control.FOCUS_NONE
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.step = 1.0
	slider.tooltip_text = "Glisser vers la gauche : l'arbre redevient celui de cette année. Avancer ensuite refait la même croissance."
	slider.drag_started.connect(func() -> void:
		_dragging = true
		hud.stop_rewind()
		hud.set_playing(false))
	slider.drag_ended.connect(func(_changed: bool) -> void:
		_dragging = false
		seek_day(int(slider.value)))
	slider.value_changed.connect(func(v: float) -> void:
		if _dragging:
			_year_l.text = "→ an %d" % int(v / Y))
	h.add_child(slider)
	_year_l = UiStyle.label("", "")
	_year_l.tooltip_text = "Le curseur remet l'arbre à n'importe quelle année déjà poussée"
	_year_l.mouse_filter = Control.MOUSE_FILTER_PASS
	_year_l.custom_minimum_size = Vector2(104, 0)
	h.add_child(_year_l)
	_now_b = _bar_button("Aujourd'hui ▸")
	_now_b.focus_mode = Control.FOCUS_NONE
	_now_b.tooltip_text = "Revenir à l'année la plus avancée de cette suite"
	_now_b.pressed.connect(func() -> void: seek_day(int(sim.time_get_info()["horizon"])))
	h.add_child(_now_b)
	# « +10 ans » de la barre du bas, au bout du curseur : avancer est l'autre geste du temps.
	var j: Button = hud.jump_button
	j.get_parent().remove_child(j)
	h.add_child(j)
	_compare_b = _bar_button("Côte à côte")
	_compare_b.focus_mode = Control.FOCUS_NONE
	_compare_b.toggle_mode = true
	_compare_b.tooltip_text = "Deux arbres côte à côte : le même à un autre âge, taillé et sans taille, ou une autre espèce au même âge"
	_compare_b.toggled.connect(func(on: bool) -> void:
		compare.set_open(on)
		refresh())
	h.add_child(_compare_b)
	_note = UiStyle.label("", "SmallLabel")
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.visible = false
	add_child(_note)
	compare = TimeCompare.new()
	compare.name = "TimeCompare"
	main.add_child(compare)
	compare.setup(main, self)
	add_child(compare.row)
	hud.add_time_row(self, h)
	if hud.season_wheel != null:
		hud.season_wheel.can_rewind = true
	refresh()


## Un bouton au style de la barre du bas, où la ligne du temps prend place.
static func _bar_button(text: String) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.theme_type_variation = "BarButton"
	return b


## Remet l'arbre au jour `day` de la suite en cours (en arrière ou en avant, borné à ce qui a déjà poussé).
func seek_day(day: int) -> void:
	var info: Dictionary = sim.time_get_info()
	day = clampi(day, int(info["start_day"]), int(info["horizon"]))
	if day == sim.get_days_elapsed():
		refresh()
		return
	sim.time_seek(day)
	host.set("accumulator", 0.0)
	host.set("mesh_dirty", true)
	var pt: Node = host.get("prune_tool")
	if pt != null:
		pt.call("_after_change", true)
	if compare.is_open():
		compare.refresh()
	refresh()


func _process(delta: float) -> void:
	_rewind(delta)
	_age += delta
	if _age >= 0.2 and not _dragging:
		_age = 0.0
		refresh()


## Le temps qui remonte : à la vitesse de la lecture (jours par seconde), par sauts de REWIND_STEP_S au plus ;
## s'arrête au début de la suite.
func _rewind(delta: float) -> void:
	if not hud.rewinding or _dragging:
		_rew_days = 0.0
		_rew_wait = 0.0
		return
	_rew_days += delta * float(host.get("speed_dps"))
	_rew_wait += delta
	if _rew_wait < REWIND_STEP_S or _rew_days < 1.0:
		return
	var back: int = int(_rew_days)
	_rew_days -= float(back)
	_rew_wait = 0.0
	var start: int = int(sim.time_get_info()["start_day"])
	var day: int = sim.get_days_elapsed() - back
	if day <= start:
		day = start
		hud.stop_rewind()
	seek_day(day)


## Relit l'état du temps : bornes du curseur, année, bandeau, suite abandonnée à garder.
func refresh() -> void:
	var info: Dictionary = sim.time_get_info()
	if bool(info.get("abandoned", false)):
		_keep_abandoned(info)
	var day: int = int(info["day"])
	var horizon: int = int(info["horizon"])
	slider.min_value = float(info["start_day"])
	slider.max_value = maxf(float(horizon), slider.min_value + 1.0)
	if not _dragging:
		slider.set_value_no_signal(float(day))
	var past: bool = day < horizon
	_year_l.text = ("An %d sur %d" % [day / Y, horizon / Y]) if past else ("An %d" % (day / Y))
	_back10.disabled = day <= int(info["start_day"])
	# Dans le passé, « Aujourd'hui ▸ » à la place de « +10 ans ».
	_now_b.visible = past
	hud.jump_button.visible = not past
	_note.visible = past
	hud.set_time_extras_visible(past or compare.is_open())
	if past:
		_note.text = ("Tu regardes l'an %d ; cette suite est allée jusqu'à l'an %d. Avancer refait la même croissance, avec ses coupes à leur jour. "
			+ "Une coupe, une tempête, une sécheresse ou la serre maintenant efface les ans %d à %d : une nouvelle suite part d'ici, "
			+ "l'ancienne est gardée dans « Charger ».") % [day / Y, horizon / Y, day / Y + 1, horizon / Y]


## Une intervention dans le passé a ouvert une nouvelle suite : l'ancienne est écrite dans les sauvegardes.
func _keep_abandoned(info: Dictionary) -> void:
	if OS.get_environment("DENDRO_SHOT") != "":
		sim.time_drop_abandoned()  # une capture (DENDRO_PRUNE rejoue ses coupes dans le passé) n'écrit pas de sauvegarde
		return
	var from_y: int = int(info["branch_day"]) / Y
	var to_y: int = int(info["abandoned_horizon"]) / Y
	var stamp: int = int(Time.get_unix_time_from_system())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SaveFlow.SAVES_DIR))
	var path: String = ProjectSettings.globalize_path("%s/suite_abandonnee_%d_%d.ron" % [SaveFlow.SAVES_DIR, stamp, from_y])
	var nm: String = "Suite abandonnée : de l'an %d à l'an %d" % [from_y, to_y]
	var err: String = sim.time_save_abandoned(path, nm, stamp)
	if err == "":
		last_abandoned_path = path
		last_abandoned_name = nm
		hud.show_urgent("Nouvelle suite depuis l'an %d : les ans %d à %d de l'ancienne sont effacés de l'arbre, et gardés dans « Charger » sous « %s »." % [from_y, from_y + 1, to_y, nm], 8.0)
	else:
		sim.time_drop_abandoned()
		hud.show_urgent("Nouvelle suite depuis l'an %d : l'ancienne (jusqu'à l'an %d) n'a pas pu être gardée (%s)." % [from_y, to_y, err], 8.0)


## Accroches de capture (jamais en jeu) : DENDRO_TIME_BACK=n remet l'arbre n ans en arrière ; DENDRO_COMPARE=
## age|unpruned|species[:id d'espèce] ouvre la vue côte à côte et attend le second arbre.
func prepare_shot() -> void:
	var back: String = OS.get_environment("DENDRO_TIME_BACK")
	if back != "":
		seek_day(sim.get_days_elapsed() - int(back) * Y)
	var cmp: String = OS.get_environment("DENDRO_COMPARE")
	if cmp != "":
		var parts: PackedStringArray = cmp.split(":")
		_compare_b.button_pressed = true
		if parts.size() > 1:
			compare.set_species(maxi(sim.find_species(parts[1]), 0))
		compare.set_mode(parts[0])
		var k: int = 0
		while not compare.ready_to_show and k < 600:
			await get_tree().process_frame
			k += 1
	for i: int in 3:
		await get_tree().process_frame
	(host.get("cam") as OrbitCamera).snap()
