class_name TimelineRunner
extends RefCounted
## Calcul sans affichage d'une ligne du récit (§7.2) : un TreeSim à part, les événements canoniques (story/canon.json)
## appliqués à leur jour, les jalons relevés, la veille et le lendemain de la tempête finale sauvegardés (.ron v2).
## Avance par tranches (`step`) pour que l'interface vive pendant le calcul ; `run_all` pour l'auto-test.
## Déterministe : mêmes gestes, même arbre (le hachage d'état final ne dépend pas du découpage des tranches).

const CHUNK_DAYS: int = 730   # au plus deux ans par appel de `step`

var sim: TreeSim = TreeSim.new()
var canon: Dictionary = {}
var g: float = 35.0
var rel: Dictionary = {}
## moment -> chemin .ron écrit : "1827", "veille_2026", "post_2026".
var files: Dictionary = {}
var dir: String = ""
var prefix: String = "L0"
var done: bool = false
var felled: bool = false
var error: String = ""
var _events: Array = []        # [{day, kind: "op"|"jalon"|"save"|"final", ...}]
var _i: int = 0
var _start_day: int = 0
var _end_day: int = 0
var _watch_budburst: bool = false


## Ligne neuve depuis la graine (L0, ou C1 → C2 sans affichage). `apply_gesture` : le geste de 1827 de la coutume
## (L0 seulement : personne ne joue). `stop_day` ≥ 0 : arrêt à ce jour (sauvegarde « 1827 »), sans traversée.
func start_fresh(c: Dictionary, line: Dictionary, out_dir: String, file_prefix: String, apply_gesture: bool, stop_day: int = -1) -> void:
	canon = c
	g = float(c.get("G", 35.0))
	dir = out_dir
	prefix = file_prefix
	var sp: int = sim.find_species(String(line.get("essence", "quercus_robur")))
	var so: int = sim.find_soil(String(line.get("site", "brown_forest_soil")))
	if sp < 0 or so < 0:
		error = "essence ou sol inconnu : %s / %s" % [line.get("essence"), line.get("site")]
		done = true
		return
	sim.set_species(sp)
	sim.set_soil(so)
	sim.reset(int(c.get("graine", 1801)))
	_watch_budburst = true
	_build(String(line.get("taille_1827", "laisse")), apply_gesture, 0, stop_day)


## Suite d'une ligne depuis une sauvegarde (C4 : l'arbre taillé par le joueur en 1827). Le geste de 1827 est déjà
## dans le journal du fichier : seuls la suite de la coutume et les communs postérieurs au jour courant s'appliquent.
func start_from(c: Dictionary, path: String, custom: String, out_dir: String, file_prefix: String) -> void:
	canon = c
	g = float(c.get("G", 35.0))
	dir = out_dir
	prefix = file_prefix
	var err: String = sim.begin_load(path)
	if err != "":
		error = err
		done = true
		return
	while sim.is_loading():
		sim.load_poll()
		OS.delay_msec(1)
	sim.load_poll()
	_build(custom, false, sim.get_days_elapsed(), -1)


func _build(custom: String, apply_gesture: bool, from_day: int, stop_day: int) -> void:
	var specs: Array = []
	if apply_gesture:
		var gest: Variant = (canon.get("geste_1827", {}) as Dictionary).get(custom, "")
		if gest is Array:
			specs.append_array(gest)
		elif gest != null and str(gest) != "":
			specs.append(str(gest))
	specs.append_array((canon.get("coutumes", {}) as Dictionary).get(custom, []))
	specs.append_array(canon.get("communs", []))
	var ops: Array = ScriptedOps.parse(specs)
	var final: Dictionary = {}
	for e: Dictionary in ops:
		if bool(e["g"]) and String(e["op"]) == "storm":
			final = e
	_events.clear()
	var jalons: Dictionary = canon.get("jalons", {})
	for k: String in jalons:
		if k.begins_with("_") or k == "veille_2026":
			continue
		var a: Array = jalons[k]
		_events.append({"day": int(a[0]) * 365 + int(a[1]) - 1, "kind": "jalon", "key": k, "order": -1})
	for e: Dictionary in ops:
		var ev: Dictionary = e.duplicate()
		ev["kind"] = "final" if e == final else "op"
		_events.append(ev)
	if stop_day >= 0:
		_events.append({"day": stop_day, "kind": "stop", "order": 9999})
	_events = _events.filter(func(e: Dictionary) -> bool: return int(e["day"]) >= from_day and (stop_day < 0 or int(e["day"]) <= stop_day))
	# Same day: milestones first (the state before the gesture), then the ops in canon order, then the stop.
	_events.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["day"]) != int(b["day"]):
			return int(a["day"]) < int(b["day"])
		return int(a.get("order", 0)) < int(b.get("order", 0)))
	if stop_day >= 0:
		_events = _events.filter(func(e: Dictionary) -> bool: return not (int(e["day"]) == stop_day and e["kind"] == "op"))
	_start_day = from_day
	_end_day = int(_events[_events.size() - 1]["day"]) if not _events.is_empty() else from_day
	_i = 0


func progress() -> float:
	if done:
		return 1.0
	return clampf(float(sim.get_days_elapsed() - _start_day) / maxf(1.0, float(_end_day - _start_day)), 0.0, 1.0)


## Avance d'au plus `budget_ms` de calcul. Rend vrai quand tout est fait.
func step(budget_ms: float = 12.0) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not done and float(Time.get_ticks_msec() - t0) < budget_ms:
		if _i >= _events.size():
			done = true
			break
		var e: Dictionary = _events[_i]
		var now: int = sim.get_days_elapsed()
		var target: int = int(e["day"])
		if now < target:
			if _watch_budburst and now < 365:
				_advance_watch(mini(target, 365) - now)
			else:
				sim.advance_days(float(mini(target - now, CHUNK_DAYS)))
			continue
		_handle(e)
		_i += 1
	return done


func run_all() -> void:
	while not step(1000.0):
		pass


## Première année : jour par jour, pour le mois du premier débourrement.
func _advance_watch(days: int) -> void:
	for i: int in days:
		sim.advance_days(1.0)
		if sim.get_phase() >= 1 and sim.get_phase() <= 3 and not rel.has("mois_debourrement_1802"):
			rel["mois_debourrement_1802"] = Hud.MONTHS[_month(sim.get_day_of_year())].capitalize()
			_watch_budburst = false
			return


static func _month(doy: int) -> int:
	var d: int = doy
	for i: int in 12:
		if d <= Hud.MONTH_DAYS[i]:
			return i
		d -= Hud.MONTH_DAYS[i]
	return 11


func _handle(e: Dictionary) -> void:
	match String(e["kind"]):
		"jalon":
			Releve.milestone(sim, String(e["key"]), rel)
		"op":
			var n: int = ScriptedOps.apply(sim, e, g)
			if String(e["op"]) == "coppice" and n > 0:
				felled = true
		"final":
			Releve.pre(sim, g, rel)
			_save("veille_2026")
			ScriptedOps.apply(sim, e, g)
			Releve.post(sim, canon, int(e["day"]), felled, rel)
			_save("post_2026")
		"stop":
			_save("1827")
			rel["hash_1827"] = sim.get_state_hash()


func _save(moment: String) -> void:
	if dir == "":
		return
	DirAccess.make_dir_recursive_absolute(dir)
	var path: String = dir.path_join("%s_%s.ron" % [prefix, moment])
	var err: String = sim.save_to(path, "%s %s" % [prefix, moment], int(Time.get_unix_time_from_system()))
	if err != "":
		error = err
		push_warning("[recit] sauvegarde %s : %s" % [path, err])
	else:
		files[moment] = path
