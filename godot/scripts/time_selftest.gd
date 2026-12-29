class_name TimeSelftest
extends RefCounted
## Auto-test du curseur du temps (TimeBar) et de la vue côte à côte (TimeCompare), appelé par main.gd : un chêne
## de 12 ans avec une éclaircie à 8 ans ; le curseur le remet à 5 ans (même arbre qu'à 5 ans), puis à 12 ans
## (exactement l'arbre de départ) ; une coupe faite à 6 ans ouvre une nouvelle suite et l'ancienne est écrite
## dans les sauvegardes ; les trois comparaisons poussent leur second arbre et la caméra cadre les deux.

const Y: int = 365


static func _frames(host: Node, n: int) -> void:
	for i: int in n:
		await host.get_tree().process_frame


static func run(host: Node, check: Callable) -> void:
	var bar: TimeBar = host.get("time_bar") as TimeBar
	check.call("temps : curseur présent dans la barre du bas (mode libre)", bar != null and bar.slider != null and bar.is_inside_tree())
	if bar == null:
		return
	var sim: TreeSim = host.get("sim") as TreeSim
	var hud: Hud = host.get("hud") as Hud
	hud.set_playing(false)
	var oak: int = sim.find_species("quercus_robur")
	sim.set_species(maxi(oak, 0))
	host.call("_apply_seed", 4242)
	host.call("_advance_days_direct", 5.0 * Y)
	var h5: float = sim.get_height_m()
	var d5: float = sim.get_trunk_diameter_cm()
	host.call("_advance_days_direct", 3.0 * Y + 100.0)
	var cuts: int = sim.prune_op("thin", 0.25)
	host.call("_advance_days_direct", 4.0 * Y - 100.0)
	var hash12: String = sim.get_state_hash()
	var h12: float = sim.get_height_m()
	var info: Dictionary = sim.time_get_info()
	check.call("temps : une copie par année, l'arbre est allé jusqu'à 12 ans", bool(info["on"]) and int(info["copies"]) >= 11 and int(info["horizon"]) == 12 * Y,
		"%d copies, horizon %d, %.1f Mo, éclaircie de %d coupes" % [int(info.get("copies", 0)), int(info["horizon"]), float(info.get("mb", 0.0)), cuts])
	bar.refresh()
	check.call("temps : le curseur va de 0 à 12 ans", is_equal_approx(bar.slider.max_value, 12.0 * Y) and is_equal_approx(bar.slider.value, 12.0 * Y))

	# Glisser à 5 ans : l'arbre redevient celui de 5 ans.
	bar.slider.value = 5.0 * Y
	bar.seek_day(int(bar.slider.value))
	await _frames(host, 2)
	info = sim.time_get_info()
	check.call("temps : glisser à 5 ans remet l'arbre de 5 ans (hauteur, tronc)", sim.get_days_elapsed() == 5 * Y and sim.get_height_m() == h5 and sim.get_trunk_diameter_cm() == d5,
		"%.3f m / %.3f m, saut %.1f ms" % [sim.get_height_m(), h5, float(info["seek_ms"])])
	check.call("temps : le bandeau annonce la règle de la suite", bar._note.visible and bar._note.text.contains("nouvelle suite"))
	check.call("temps : dans le passé, « Aujourd'hui ▸ » à la place de « +10 ans », le bandeau au-dessus de la barre",
		bar._now_b.visible and not hud.jump_button.visible and hud._time_panel.visible and hud.jump_button.get_parent() == bar.slider.get_parent())
	check.call("temps : l'éclaircie de 8 ans reste au journal, refaite quand son jour revient", cuts > 0 and sim.get_prune_cut_count() == cuts, "%d / %d" % [sim.get_prune_cut_count(), cuts])

	# Retour à 12 ans : exactement le même arbre (le journal et ses coupes compris).
	bar.seek_day(12 * Y)
	check.call("temps : revenir à 12 ans redonne exactement le même arbre", sim.get_state_hash() == hash12, "%s / %s" % [sim.get_state_hash(), hash12])
	check.call("temps : au présent, « +10 ans » revient, le bandeau se ferme", not bar._now_b.visible and hud.jump_button.visible and not hud._time_panel.visible)

	# La roue des saisons : la flèche de gauche remonte le temps à la vitesse en cours (1 mois/s : une seconde de
	# recul ≈ 30 jours), la flèche de droite relance la lecture.
	var speed_was: float = hud.speed_slider.value
	hud.set_speed_days(30.4)
	hud._on_wheel_rewind()
	var d0: int = sim.get_days_elapsed()
	for i: int in 10:
		bar._rewind(0.1)
	var back: int = d0 - sim.get_days_elapsed()
	check.call("temps : la flèche de gauche de la roue remonte le temps (1 s à 1 mois/s)", hud.rewinding and not hud.is_playing() and back >= 20 and back <= 31
		and hud.season_wheel.mode == -1 and hud.season_wheel.can_rewind, "%d jours" % back)
	hud._on_wheel_forward()
	check.call("temps : la flèche de droite relance le temps vers l'avant", not hud.rewinding and hud.is_playing() and hud.season_wheel.mode == 1)
	hud.set_playing(false)
	hud.speed_slider.value = speed_was
	bar.seek_day(12 * Y)

	# Une coupe dans le passé : nouvelle suite, l'ancienne gardée dans « Charger ».
	bar.seek_day(6 * Y + 30)
	var n: int = sim.prune_op("top", 1.2)
	bar.refresh()
	info = sim.time_get_info()
	var kept: bool = bar.last_abandoned_path != "" and FileAccess.file_exists(bar.last_abandoned_path)
	check.call("temps : une coupe à 6 ans ouvre une nouvelle suite (le curseur s'arrête à ce jour)", n > 0 and int(info["horizon"]) == 6 * Y + 30 and not bool(info["abandoned"]),
		"%d coupes, horizon %d" % [n, int(info["horizon"])])
	check.call("temps : l'ancienne suite est écrite dans les sauvegardes", kept and bar.last_abandoned_name.contains("de l'an 6 à l'an 12"), bar.last_abandoned_name)
	if kept:
		var meta: Dictionary = TreeSim.read_save_info(bar.last_abandoned_path)
		check.call("temps : la suite abandonnée se relit (12 ans, éclaircie comprise)", bool(meta["ok"]) and int(meta["day"]) == 12 * Y and int(meta["cuts"]) == cuts
			and is_equal_approx(float(meta["height_m"]), h12), str(meta))
		DirAccess.remove_absolute(bar.last_abandoned_path)
	host.call("_advance_days_direct", 2.0 * Y)

	# Côte à côte : autre âge, sans taille, autre espèce.
	var cam: OrbitCamera = host.get("cam") as OrbitCamera
	var cmp: TimeCompare = bar.compare
	for m: String in ["age", "unpruned", "species"]:
		if not cmp.is_open():
			bar._compare_b.button_pressed = true
		cmp.set_mode(m)
		var k: int = 0
		while not cmp.ready_to_show and k < 200:
			await host.get_tree().process_frame
			k += 1
		var ok: bool = cmp.ready_to_show and cmp.other != null and cmp.other.get_days_elapsed() == cmp.target_day and cmp._wood.mesh != null and cam.use_override
		var detail: String = "%s, an %d, %.2f m" % [m, cmp.target_day / Y, cmp.other.get_height_m() if cmp.other != null else -1.0]
		check.call("temps : côte à côte « %s », second arbre poussé et cadré" % m, ok, detail)
		if m == "unpruned":
			check.call("temps : l'arbre sans taille a plus de bois que le taillé", cmp.other.get_prune_cut_count() == 0 and cmp.other.get_trunk_diameter_cm() >= sim.get_trunk_diameter_cm(),
				"%.1f / %.1f cm" % [cmp.other.get_trunk_diameter_cm(), sim.get_trunk_diameter_cm()])
		if m == "species":
			check.call("temps : l'autre espèce n'est pas celle de l'arbre", cmp.other.get_species() != sim.get_species())
	bar._compare_b.button_pressed = false
	check.call("temps : fermer la comparaison rend le cadrage habituel", not cam.use_override and not cmp.visible)
