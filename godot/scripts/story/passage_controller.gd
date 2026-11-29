class_name PassageController
extends Node
## Un passage du récit dans la scène de simulation (§3.3, §7.2) : enfant de main.gd quand la configuration porte la
## clé `story`. Verrous du HUD, carte d'objectifs et d'actions (en haut à gauche), jalons à leur jour exact (plafond
## d'avance de main.gd), arrêt, puis retour aux scènes peintes. N'écrit dans la simulation que des entrées permises
## (une tempête, la coupe de 1827) ; tout le reste se lit.

var host: Node3D
var sim: TreeSim
var hud: Hud
var data: Dictionary = {}
var kind: String = ""
var phase: String = ""            # tailler_traverser : "tailler", "calcul", "rejeu", "fin"
var _layer: CanvasLayer
var _card: PanelContainer
var _title: Label
var _list: VBoxContainer
var _actions: VBoxContainer
var _banner: PanelContainer
var _banner_text: RichTextLabel
var _banner_t: float = 0.0
var _progress: ProgressBar
var _objectives: Dictionary = {}  # id -> CheckBox
var _jalons: Array = []
var _stop_day: int = -1
var _done: bool = false
var _budburst_seen: bool = false
var _was_alive: bool = true
var _replay_pending: bool = false
## Hachages comparés (auto-test, rapport) : {attendu, obtenu}.
var hash_check: Dictionary = {}
## DENDRO_STORY_AUTO=1 : le contrôleur joue seul (vérification des ponts sans affichage).
var auto: bool = OS.get_environment("DENDRO_STORY_AUTO") == "1"
var _auto_t: float = 0.0


func setup(main: Node3D, passage: Dictionary) -> void:
	host = main
	sim = main.get("sim")
	hud = main.get("hud")
	data = passage
	kind = String(data.get("type", ""))
	var sf: SaveFlow = main.get("save_flow")
	if sf != null:
		sf.story_mode = true
	hud.apply_story_locks(data.get("verrous", {}))
	(host.get("mech_panel") as MechPanel).storm_button.visible = false
	_build_ui()
	hud.panel_opened.connect(func(id: String) -> void: _observe("panneau:" + id))
	hud.overlay_changed.connect(func(id: String) -> void: _observe("calque:" + id))
	hud.hover.hovered.connect(func(o: String) -> void: _observe("survol:" + o))
	var pt: PruneTool = host.get("prune_tool")
	pt.cut_applied.connect(func(_k: int) -> void: _observe("coupe"))
	var arr: Dictionary = data.get("arret", {})
	if arr.has("jour_cible"):
		var a: Array = arr["jour_cible"]
		_stop_day = int(a[0]) * 365 + int(a[1]) - 1
	for j: Dictionary in data.get("jalons", []):
		_jalons.append({"day": int(j["annee_indice"]) * 365 + int(j["jour"]) - 1, "j": j})
	_jalons.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["day"]) < int(b["day"]))
	if bool(data.get("_jalon_mort", false)) == false and kind == "tailler_traverser":
		var am: int = int(Story.releve(Story.ligne_courante).get("annee_mort", -1))
		if am > 1827 and am <= 2026:
			_jalons.append({"day": (am - 1802) * 365 + 180, "j": {"texte": "{rel.annee_mort}. L'arbre meurt ({rel.cause_libelle}).",
				"suites": [{"si": ["vrai", "rel.rejets"], "texte": "La souche rejette."}]}})
			_jalons.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["day"]) < int(b["day"]))
	phase = String(data.get("phase", "tailler" if kind == "tailler_traverser" else ""))
	_start.call_deferred()


func _start() -> void:
	match kind:
		"constat":
			hud.set_playing(false)
			_title.text = String(data.get("titre", "Le chablis"))
			(host.get("mech_panel") as MechPanel).set_wind(float(Story.canon.get("G", 35.0)))
			var v: Array = Story.canon["jalons"]["veille_2026"]
			_stop_day = int(v[0]) * 365 + int(v[1]) - 1  # la nuit ne passe qu'une fois : le temps ne coule pas
			host.set("advance_cap_day", _stop_day)
		"semer":
			_title.text = String(data.get("titre", "Semer"))
			hud.speed_slider.value = hud.speed_slider.max_value * 0.62
			hud.set_playing(true)
		"tailler_traverser":
			if phase == "rejeu":
				_replay_pending = true
			else:
				hud.set_playing(false)
				_title.text = String(data.get("titre", "Tailler, puis traverser"))
				# Février 1827 : le temps ne coule pas pendant la taille (la coupe tombe au jour du canon).
				var c: Array = Story.canon["jalons"]["arret_1827"]
				_stop_day = int(c[0]) * 365 + int(c[1]) - 1
				_setup_cut()
	_update_cap()


# ============================================================================================ interface

func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 5
	add_child(_layer)
	_card = PanelContainer.new()
	_card.theme = UiStyle.theme()
	_card.add_theme_stylebox_override("panel", UiStyle.box(Color(0.94, 0.91, 0.82, 0.96), Color(0.36, 0.26, 0.14), 2, 16, 12))
	_card.position = Vector2(12, 64)
	_card.custom_minimum_size = Vector2(300, 0)
	_layer.add_child(_card)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_card.add_child(v)
	_title = UiStyle.caps_label("", 14, Color(0.36, 0.20, 0.08))
	v.add_child(_title)
	_list = VBoxContainer.new()
	v.add_child(_list)
	for o: Dictionary in data.get("objectifs", []):
		var cb: CheckBox = CheckBox.new()
		cb.text = String(o["libelle"])
		cb.disabled = true
		cb.focus_mode = Control.FOCUS_NONE
		cb.add_theme_color_override("font_disabled_color", Color(0.18, 0.13, 0.08))
		cb.add_theme_font_size_override("font_size", 15)
		_list.add_child(cb)
		_objectives[String(o["id"])] = cb
	_actions = VBoxContainer.new()
	_actions.add_theme_constant_override("separation", 4)
	v.add_child(_actions)
	_progress = ProgressBar.new()
	_progress.show_percentage = false
	_progress.custom_minimum_size = Vector2(0, 8)
	_progress.visible = false
	v.add_child(_progress)
	_banner = PanelContainer.new()
	_banner.add_theme_stylebox_override("panel", UiStyle.box(Color(0.94, 0.91, 0.82, 0.95), Color(0.36, 0.26, 0.14), 1, 22, 12))
	_banner.visible = false
	_layer.add_child(_banner)
	_banner_text = RichTextLabel.new()
	_banner_text.bbcode_enabled = true
	_banner_text.fit_content = true
	_banner_text.custom_minimum_size = Vector2(560, 0)
	_banner_text.add_theme_font_override("normal_font", StoryFonts.hand())
	_banner_text.add_theme_font_size_override("normal_font_size", 22)
	_banner_text.add_theme_color_override("default_color", Color(0.10, 0.16, 0.36))
	_banner.add_child(_banner_text)
	for a: Dictionary in data.get("actions", []):
		_action(String(a["libelle"]), _on_action.bind(a))


func _action(text: String, cb: Callable) -> Button:
	var b: Button = UiStyle.button(text, 16)
	b.pressed.connect(cb)
	_actions.add_child(b)
	return b


func _clear_actions() -> void:
	for c: Node in _actions.get_children():
		c.queue_free()


## Bandeau d'encre du carnet (non bloquant sauf `pause`), en bas au centre.
func banner(text: String, seconds: float = 4.0) -> void:
	_banner_text.text = text
	_banner.visible = true
	_banner.reset_size()
	var vs: Vector2 = host.get_viewport().get_visible_rect().size
	_banner.position = Vector2((vs.x - _banner.size.x) * 0.5, vs.y - _banner.size.y - 74.0)
	_banner_t = seconds


func _observe(what: String) -> void:
	for o: Dictionary in data.get("objectifs", []):
		if String(o["quand"]) == what or (what == "calque:eau" and String(o["quand"]) == "panneau:sol"):
			var cb: CheckBox = _objectives.get(String(o["id"]))
			if cb != null and not cb.button_pressed:
				cb.button_pressed = true
				Story.apply_effects(o.get("effets", []))


# ============================================================================================ boucle

func _process(delta: float) -> void:
	if auto:
		_auto_step(delta)
	if _banner_t > 0.0:
		_banner_t -= delta
		if _banner_t <= 0.0:
			_banner.visible = false
	if _done:
		return
	if sim.is_loading():
		return
	if _replay_pending:
		_replay_pending = false
		_start_replay()
		return
	var day: int = sim.get_days_elapsed()
	if host.get("prune_tool") != null and (host.get("prune_tool") as PruneTool).ghost_on and hud.current_panel() == "taille":
		_observe("temoin")
	match kind:
		"semer":
			_process_semer(day)
		"tailler_traverser":
			if phase == "rejeu":
				_process_jalons(day)
				if day >= _stop_day:
					_arrive_2026()
			elif phase == "calcul" and Story.runner != null:
				_progress.value = 100.0 * Story.runner.progress()


## Jeu automatique : presse le premier bouton d'action visible toutes les 0,3 s, à vitesse maximale.
func _auto_step(delta: float) -> void:
	_auto_t += delta
	if _auto_t < 0.3 or sim.is_loading():
		return
	_auto_t = 0.0
	if kind != "constat" and hud.is_playing() and hud.speed_slider.value < hud.speed_slider.max_value:
		hud.speed_slider.value = hud.speed_slider.max_value
	for b: Node in _actions.get_children():
		if b is Button and (b as Button).visible and not (b as Button).is_queued_for_deletion():
			print("[recit] auto : « %s » (jour %d)" % [(b as Button).text, sim.get_days_elapsed()])
			(b as Button).pressed.emit()
			return


func _update_cap() -> void:
	var cap: int = _stop_day
	var day: int = sim.get_days_elapsed()
	for j: Dictionary in _jalons:
		if int(j["day"]) > day and bool(j["j"].get("pause", false)):
			cap = int(j["day"]) if cap < 0 else mini(cap, int(j["day"]))
			break
	for j: Dictionary in _jalons:
		if int(j["day"]) > day:
			cap = int(j["day"]) if cap < 0 else mini(cap, int(j["day"]))
			break
	host.set("advance_cap_day", cap)


func _process_jalons(day: int) -> void:
	while not _jalons.is_empty() and day >= int(_jalons[0]["day"]):
		var j: Dictionary = _jalons.pop_front()["j"]
		if j.has("releve"):
			var l: Dictionary = Story.lignes[Story.ligne_courante]
			Releve.milestone(sim, String(j["releve"]), l["releve"])
		Story.scene_ligne = Story.ligne_courante
		if Story.cond(j.get("si")):
			var t: String = Story.text(String(j["texte"]))
			for sub: Dictionary in j.get("suites", []):
				if Story.cond(sub.get("si")):
					t += " " + Story.text(String(sub["texte"]))
			banner(t, 6.0 if bool(j.get("pause", false)) else 3.5)
			if bool(j.get("pause", false)):
				hud.set_playing(false)
				_clear_actions()
				_action("Reprendre", func() -> void:
					_clear_actions()
					_banner.visible = false
					hud.set_playing(true))
		_update_cap()


func _process_semer(day: int) -> void:
	if not _budburst_seen and day < 365 and sim.get_phase() >= 1 and sim.get_phase() <= 3:
		_budburst_seen = true
		var l: Dictionary = Story.lignes[Story.ligne_courante]
		l["releve"]["mois_debourrement_1802"] = Hud.MONTHS[TimelineRunner._month(sim.get_day_of_year())].capitalize()
		Story.scene_ligne = Story.ligne_courante
		var j: Dictionary = data.get("debourrement", {})
		if j.has("texte"):
			banner(Story.text(String(j["texte"])), 4.0)
	_process_jalons(day)
	var alive: bool = sim.get_trunk_alive()
	if _was_alive and not alive:
		_was_alive = false
		_finish_semer(true)
		return
	if _stop_day >= 0 and day >= _stop_day:
		_finish_semer(false)


# ============================================================================================ passages

func _on_action(a: Dictionary) -> void:
	var op: Array = a.get("op", [])
	if op.size() >= 1 and String(op[0]) == "storm":
		var g: float = float(Story.canon.get("G", 35.0)) if str(op[1]) == "$G" else float(op[1])
		host.call("storm", g)
		hud.open_panel("meca")
		_observe("action:" + String(a["id"]))
		var expected: String = String(Story.releve("L0").get("hash", ""))
		hash_check = {"attendu": expected, "obtenu": sim.get_state_hash()}
		print("[recit] P3 : hachage après la tempête %s, attendu %s (%s)" % [hash_check["obtenu"], expected,
			"identique" if hash_check["obtenu"] == expected else "DIFFÉRENT"])
		_clear_actions()
		_action("Revenir au champ", _leave)


func _leave() -> void:
	_done = true
	host.set("advance_cap_day", -1)
	Story.end_passage()


func _finish_semer(dead: bool) -> void:
	_done = true
	hud.set_playing(false)
	var d: Dictionary = sim.get_vitality()
	var label: String = "Février 1827" if not dead else str(1801 + int(d.get("death_age", 0)))  # âge à la mort = indice de l'année + 1
	banner(label + ("" if not dead else ". " + String(d.get("cause", ""))), 30.0)
	_clear_actions()
	_action("Revenir au talus", func() -> void:
		_clear_actions()
		_progress.visible = true
		_title.text = "Le bois se range…"
		Story.end_semer(sim))


func _setup_cut() -> void:
	var custom: String = String(Story.ligne_choix().get("taille_1827", "laisse"))
	var pt: PruneTool = host.get("prune_tool")
	if Story.cond(["vrai", "story.veut_temoin"]):
		pt.set_ghost(true)
	_clear_actions()
	match custom:
		"etete", "elague":
			var label: String = "Étêter à 2,5 m (Yves)" if custom == "etete" else "Élaguer le bas à 3 m"
			_action(label, func() -> void:
				_apply_gesture(custom)
				_offer_traverse())
		"laisse":
			_action("Ne rien couper", _offer_traverse)
		"libre":
			pt.set_active(true)
			_action("J'ai fini", _offer_traverse)
		_:
			_offer_traverse()


## Le geste de la coutume, exactement celui du canon (geste_1827), donc celui de L0 pour « etete ».
func _apply_gesture(custom: String) -> void:
	var gest: Variant = Story.canon.get("geste_1827", {}).get(custom, "")
	var specs: Array = gest if gest is Array else ([gest] if str(gest) != "" else [])
	for e: Dictionary in ScriptedOps.parse(specs):
		ScriptedOps.apply(sim, e, float(Story.canon.get("G", 35.0)))
	(host.get("prune_tool") as PruneTool).on_external_change()
	host.set("mesh_dirty", true)
	_observe("coupe")


func _offer_traverse() -> void:
	_clear_actions()
	(host.get("prune_tool") as PruneTool).set_active(false)
	_action("Laisser passer les années", func() -> void:
		_clear_actions()
		phase = "calcul"
		_title.text = "Deux siècles passent…"
		_progress.visible = true
		var path: String = Story.save_tree(sim, "1827_taille")
		Story.compute_traversal(path, false, func() -> void:
			Story.play_replay()))


## C4, partie 2 : l'arbre de 2026 rechargé, ramené au jour de la coupe, rejoue sous les yeux du joueur.
func _start_replay() -> void:
	_title.text = "1827 → 2026"
	var rel: Dictionary = Story.releve(Story.ligne_courante)
	var final: Array = Story.canon["jalons"]["veille_2026"]
	_stop_day = int(final[0]) * 365 + int(final[1]) - 1
	var cut: Array = Story.canon["jalons"]["arret_1827"]
	sim.prune_seek_day(int(cut[0]) * 365 + int(cut[1]) - 1)
	host.call("on_tree_loaded")
	_jalons = _jalons.filter(func(j: Dictionary) -> bool: return int(j["day"]) > sim.get_days_elapsed())
	hud.speed_slider.value = hud.speed_slider.max_value
	hud.set_playing(true)
	_update_cap()
	print("[recit] C4 : rejeu depuis le jour %d, état attendu en 2026 %s" % [sim.get_days_elapsed(), rel.get("hash", "")])


func _arrive_2026() -> void:
	_done = true
	hud.set_playing(false)
	var expected: String = String(Story.releve(Story.ligne_courante).get("hash", ""))
	hash_check = {"attendu": expected, "obtenu": sim.get_state_hash()}
	print("[recit] C4 : hachage à l'arrivée %s, attendu %s (%s)" % [hash_check["obtenu"], expected,
		"identique" if hash_check["obtenu"] == expected else "DIFFÉRENT"])
	_clear_actions()
	_action("Revenir au champ", _leave)
