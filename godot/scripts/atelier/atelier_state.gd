class_name AtelierState
extends RefCounted
## Une partie de l'atelier (docs/jeu/seed_master.md §6.10) : le calendrier, le temps de Line et de Carl, les
## plantes des serres et du verger, la grainothèque, les demandes des habitants.
##
## L'état se résume à une configuration et un JOURNAL d'actions ; les plantes (TreeSim) sont reconstruites en
## rejouant ce journal (`rebuild`). Une seule météo pour toute la partie : chaque plante tire la météo de la
## même graine, sur le même calendrier (TreeSim.reseed_weather_at), quel que soit son âge.
##
## Tous les réglages (temps, coûts, âges de pépinière, stocks, demandes) viennent de godot/data/atelier/partie.json :
## ce sont des choix de conception, pas des faits botaniques. Aucun code propre à une espèce.

const DATA_PATH: String = "res://data/atelier/partie.json"
const SAVE_PATH: String = "user://atelier.json"
const DAYS_PER_YEAR: int = 365
## Graine de base des météos possibles du simulateur (distinctes de la vraie).
const FORECAST_SEED_BASE: int = 700000

var cfg: Dictionary = {}
## Graine de la météo de la partie.
var weather: int = 1
## Jours écoulés depuis le début de la partie (jour 0 = `jour_depart` de l'année `annee_base`).
var day: int = 0
var credits: int = 0
var reputation: int = 0
## Temps déjà utilisé cette semaine, par héros.
var used: Dictionary = {}
## Grainothèque : espèce -> nombre (graines pour le potager, plants de pépinière sinon).
var stock: Dictionary = {}
## Plantes : [{id, lieu, espece, graine, age, debut, decalage, offset, actions: [{j, a, v}], retiree}].
var plants: Array = []
var next_id: int = 1
## Demandes accomplies : id -> jour.
var done: Dictionary = {}
## Journal lisible de la partie (le bilan des semaines).
var journal: Array = []
## Fichier de sauvegarde (l'auto-test en utilise un autre).
var save_path: String = SAVE_PATH
## Plantes vivantes : id -> TreeSim (reconstruites par `rebuild`, jamais sauvegardées).
var sims: Dictionary = {}

var _probe: TreeSim = TreeSim.new()


static func load_config() -> Dictionary:
	var f: FileAccess = FileAccess.open(DATA_PATH, FileAccess.READ)
	if f == null:
		push_error("Atelier : configuration introuvable %s" % DATA_PATH)
		return {}
	var d: Variant = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}


static func new_game(weather_seed: int) -> AtelierState:
	var s: AtelierState = AtelierState.new()
	s.cfg = load_config()
	s.weather = weather_seed
	s.credits = int(s.cfg.get("credits_depart", 0))
	s.stock = (s.cfg.get("grainotheque_depart", {}) as Dictionary).duplicate()
	for p: Dictionary in s.cfg.get("plantes_depart", []):
		s._add_plant(String(p["lieu"]), String(p["espece"]), int(p["graine"]), int(p.get("age", 0)))
	s.journal.append("Semaine 1 : %s. L'atelier des serres ouvre." % s.date_text())
	return s


# --------------------------------------------- calendrier ----------------------------------------

func year_of(g: int) -> int:
	return int(cfg.get("annee_base", 100)) + (int(cfg.get("jour_depart", 0)) + g) / DAYS_PER_YEAR


func doy_of(g: int) -> int:
	return (int(cfg.get("jour_depart", 0)) + g) % DAYS_PER_YEAR


func doy() -> int:
	return doy_of(day)


func week() -> int:
	return day / int(cfg.get("jours_semaine", 7)) + 1


func date_text(g: int = -1) -> String:
	return ContestEdition.date_text(doy_of(day if g < 0 else g))


# ------------------------------------------------ temps ------------------------------------------

func budget(hero: String) -> int:
	return int((cfg.get("temps_semaine", {}) as Dictionary).get(hero, 0))


func time_left(hero: String) -> int:
	return budget(hero) - int(used.get(hero, 0))


func cost(action: String) -> int:
	return int((cfg.get("couts", {}) as Dictionary).get(action, 1))


func place_hero(lieu: String) -> String:
	return String(((cfg.get("lieux", {}) as Dictionary).get(lieu, {}) as Dictionary).get("heros", ""))


# ------------------------------------------------ plantes ----------------------------------------

func species_index(id: String) -> int:
	return _probe.find_species(id)


func category(id: String) -> String:
	var i: int = species_index(id)
	var cats: PackedStringArray = _probe.get_species_categories()
	return cats[i] if i >= 0 and i < cats.size() else ""


func is_bed_species(id: String) -> bool:
	var i: int = species_index(id)
	if i < 0:
		return false
	_probe.set_species(i)
	_probe.reset(1)
	return _probe.is_bed()


func nursery_age(id: String) -> int:
	if is_bed_species(id):
		return 0
	return int((cfg.get("ages_pepiniere", {}) as Dictionary).get(category(id), 1))


func live_plants(lieu: String = "") -> Array:
	return plants.filter(func(p: Dictionary) -> bool: return not bool(p.get("retiree", false)) and (lieu == "" or String(p["lieu"]) == lieu))


func plant(id: int) -> Dictionary:
	for p: Dictionary in plants:
		if int(p["id"]) == id:
			return p
	return {}


## Nombre d'emplacements d'un lieu (planches des serres, places du verger).
func slots(lieu: String) -> int:
	return int(((cfg.get("lieux", {}) as Dictionary).get(lieu, {}) as Dictionary).get("places", 0))


## La plante à cet emplacement, ou {} s'il est libre.
func plant_at(lieu: String, slot: int) -> Dictionary:
	for p: Dictionary in live_plants(lieu):
		if int(p.get("slot", -1)) == slot:
			return p
	return {}


func free_slot(lieu: String) -> int:
	for i: int in slots(lieu):
		if plant_at(lieu, i).is_empty():
			return i
	return -1


func places_left(lieu: String) -> int:
	return int(((cfg.get("lieux", {}) as Dictionary).get(lieu, {}) as Dictionary).get("places", 0)) - live_plants(lieu).size()


## Espèces de la grainothèque qu'on peut mettre en place dans ce lieu.
func plantable(lieu: String) -> Array:
	var cats: Array = ((cfg.get("lieux", {}) as Dictionary).get(lieu, {}) as Dictionary).get("categories", [])
	var out: Array = []
	for sp: String in stock.keys():
		if int(stock[sp]) > 0 and category(sp) in cats:
			out.append(sp)
	out.sort()
	return out


## Ajoute une plante au jour courant (sans coût ni stock : voir `sow`). Une plante en pot ou un arbre arrive de
## pépinière avec son âge ; une planche de potager est semée le jour même.
func _add_plant(lieu: String, espece: String, graine: int, age: int, slot: int = -1) -> Dictionary:
	var bed: bool = is_bed_species(espece)
	if slot < 0:
		slot = free_slot(lieu)
	var a: int = 0 if bed else age
	var offset: int = year_of(day) - a
	var decalage: int = a * DAYS_PER_YEAR + doy() - day
	var p: Dictionary = {"id": next_id, "lieu": lieu, "espece": espece, "graine": graine, "age": a, "debut": day, "decalage": decalage, "offset": offset, "lit": bed, "slot": slot, "actions": []}
	next_id += 1
	plants.append(p)
	sims[int(p["id"])] = _grow_plant(p, day)
	return p


## Reconstruit une plante jusqu'au jour `upto` de la partie, en rejouant son journal.
func _grow_plant(p: Dictionary, upto: int) -> TreeSim:
	var sim: TreeSim = TreeSim.new()
	sim.set_species(species_index(String(p["espece"])))
	sim.reset(int(p["graine"]))
	sim.reseed_weather_at(weather, int(p["offset"]))
	var dec: int = int(p["decalage"])
	if bool(p["lit"]):
		sim.garden_action("auto", 0.0)  # le jardinier automatique sèmerait et récolterait à la place de Line
	sim.advance_days(float(dec + int(p["debut"])))
	if bool(p["lit"]):
		sim.garden_action("sow", 0.0)
	var at: int = int(p["debut"])
	for act: Dictionary in p["actions"]:
		var j: int = int(act["j"])
		if j > upto:
			break
		if j > at:
			sim.advance_days(float(j - at))
			at = j
		_apply(sim, String(act["a"]), float(act["v"]))
	if upto > at:
		sim.advance_days(float(upto - at))
	return sim


func _apply(sim: TreeSim, action: String, value: float) -> void:
	match action:
		"arroser":
			sim.garden_action("water", value)
		"pailler":
			sim.garden_action("mulch", value)
		"recolter":
			sim.garden_action("harvest", 0.0)
		"tailler":
			sim.prune_op("thin", value)


## Reconstruit toutes les plantes depuis le journal (chargement d'une partie, ou contrôle de l'auto-test).
func rebuild() -> void:
	sims.clear()
	for p: Dictionary in live_plants():
		sims[int(p["id"])] = _grow_plant(p, day)


# ------------------------------------------------ actions ----------------------------------------

## Ce qu'on peut faire sur une plante : [[action, libellé]].
func actions_for(p: Dictionary) -> Array:
	if bool(p["lit"]):
		return [["arroser", "Arroser"], ["pailler", "Pailler"], ["recolter", "Récolter"], ["arracher", "Arracher"]]
	return [["tailler", "Tailler"], ["arracher", "Arracher"]]


## Sème ou plante une espèce de la grainothèque dans un lieu. Renvoie "" ou la raison du refus.
func sow(lieu: String, espece: String, slot: int = -1) -> String:
	var hero: String = place_hero(lieu)
	var act: String = "semer" if is_bed_species(espece) else "planter"
	if int(stock.get(espece, 0)) <= 0:
		return "Plus de %s dans la grainothèque." % ContestEdition.common_name(espece)
	if places_left(lieu) <= 0:
		return "Plus de place."
	if slot >= 0 and not plant_at(lieu, slot).is_empty():
		return "Cet emplacement est déjà pris."
	if time_left(hero) < cost(act):
		return "%s n'a plus le temps cette semaine." % hero
	stock[espece] = int(stock[espece]) - 1
	used[hero] = int(used.get(hero, 0)) + cost(act)
	# Graine de la plante : propre à la partie et à la plante (variation individuelle).
	_add_plant(lieu, espece, weather * 31 + next_id, nursery_age(espece), slot)
	return ""


## Une action sur une plante, au jour courant. Renvoie "" ou la raison du refus.
func act(id: int, action: String) -> String:
	var p: Dictionary = plant(id)
	if p.is_empty() or bool(p.get("retiree", false)):
		return "Plante introuvable."
	var hero: String = place_hero(String(p["lieu"]))
	if time_left(hero) < cost(action):
		return "%s n'a plus le temps cette semaine." % hero
	var sim: TreeSim = sims[id]
	if action == "arracher":
		p["retiree"] = true
		sims.erase(id)
		used[hero] = int(used.get(hero, 0)) + cost(action)
		return ""
	var value: float = 0.0
	match action:
		"arroser":
			value = float(cfg.get("arrosage_mm", 15.0))
		"pailler":
			value = float(cfg.get("paillage", 0.8))
		"tailler":
			value = float(cfg.get("taille_eclaircie", 0.15))
	if action == "recolter":
		var m: Dictionary = ContestJury.measure(ContestJury.KIND_GARDEN, sim)
		var ripe: int = int((m["mesures"] as Dictionary).get("murs", 0))
		if ripe <= 0:
			return "Rien de mûr à récolter."
		credits += ripe * int(cfg.get("prix_fruit_mur", 1))
		stock[String(p["espece"])] = int(stock.get(String(p["espece"]), 0)) + 1  # Line garde des graines
		journal.append("%s : récolte de %d fruits mûrs (%s)." % [date_text(), ripe, ContestEdition.common_name(String(p["espece"]))])
	(p["actions"] as Array).append({"j": day, "a": action, "v": value})
	_apply(sim, action, value)
	used[hero] = int(used.get(hero, 0)) + cost(action)
	return ""


# ------------------------------------------------ semaine ----------------------------------------

## Ce que voit le joueur d'une plante, lu dans le moteur : {texte, mesures}.
func status(id: int) -> Dictionary:
	var p: Dictionary = plant(id)
	var sim: TreeSim = sims.get(id)
	if sim == null:
		return {"texte": "", "mesures": {}}
	var kind: String = ContestJury.KIND_GARDEN if bool(p["lit"]) else ContestJury.KIND_BLOOM
	var m: Dictionary = ContestJury.measure(kind, sim)
	var h: float = sim.get_height_m()
	var txt: String = "%s m · %s" % [UiStyle.num(h, 2), m["resume"]]
	if bool(p["lit"]):
		var b: Dictionary = sim.get_bed_info()
		if not bool(b.get("emerged", false)):
			txt = "semé, pas encore levé"
		else:
			txt = "%s m · %s" % [UiStyle.num(float(b.get("height_m", 0.0)), 2), m["resume"]]
	return {"texte": txt, "mesures": m["mesures"], "raw": m["raw"]}


## « Finir la semaine » : le moteur avance de 7 jours pour toutes les plantes. Renvoie le bilan :
## {semaine, du, au, tmin, tmax, lignes: [texte], demandes: [texte]}.
func end_week() -> Dictionary:
	var n: int = int(cfg.get("jours_semaine", 7))
	var before: Dictionary = {}
	for id: int in sims.keys():
		before[id] = _snapshot(id)
	var tmin: float = INF
	var tmax: float = -INF
	for d: int in n:
		for id: int in sims.keys():
			(sims[id] as TreeSim).advance_days(1.0)
		if not sims.is_empty():
			var t: float = (sims.values()[0] as TreeSim).get_temperature_c()
			tmin = minf(tmin, t)
			tmax = maxf(tmax, t)
	var start_txt: String = date_text()
	day += n
	used.clear()
	var lines: Array = []
	for id: int in sims.keys():
		var l: String = _change_text(id, before[id], _snapshot(id))
		if l != "":
			lines.append(l)
	var reqs: Array = _check_requests()
	var head: String = "Semaine %d (%s → %s)" % [week() - 1, start_txt, date_text()]
	journal.append(head + (" : " + "; ".join(lines) if not lines.is_empty() else " : rien de notable."))
	for r: String in reqs:
		journal.append(r)
	return {"semaine": week() - 1, "titre": head, "tmin": tmin, "tmax": tmax, "lignes": lines, "demandes": reqs}


func _snapshot(id: int) -> Dictionary:
	var sim: TreeSim = sims[id]
	var p: Dictionary = plant(id)
	var s: Dictionary = {"vivant": bool(sim.get_vitality().get("alive", true)), "dieback": int(sim.get_vitality().get("dieback", 0))}
	if bool(p["lit"]):
		var b: Dictionary = sim.get_bed_info()
		s["leve"] = bool(b.get("emerged", false))
		s["fleurit"] = bool(b.get("flowering", false))
		var frost: float = 0.0
		var bp: PackedFloat32Array = sim.get_bed_plants()
		var i: int = 0
		while i + 10 < bp.size():
			frost = maxf(frost, bp[i + 7])
			i += 11
		s["gel"] = frost
		s["murs"] = int((ContestJury.measure(ContestJury.KIND_GARDEN, sim)["mesures"] as Dictionary).get("murs", 0))
	else:
		s["fleur"] = sim.get_flower_density()
	return s


func _change_text(id: int, a: Dictionary, b: Dictionary) -> String:
	var name: String = ContestEdition.common_name(String(plant(id)["espece"]))
	if bool(a["vivant"]) and not bool(b["vivant"]):
		return "%s est morte" % name
	if b.has("leve"):
		if not bool(a["leve"]) and bool(b["leve"]):
			return "%s a levé" % name
		if float(b["gel"]) > float(a["gel"]) + 0.05:
			return "%s a souffert du gel" % name
		if int(b["murs"]) > int(a["murs"]):
			return "%s : %d fruits mûrs" % [name, int(b["murs"])]
		if not bool(a["fleurit"]) and bool(b["fleurit"]):
			return "%s fleurit" % name
	else:
		if float(a["fleur"]) < 0.05 and float(b["fleur"]) >= 0.05:
			return "%s commence à fleurir" % name
		if float(a["fleur"]) >= 0.05 and float(b["fleur"]) < 0.05:
			return "%s a défleuri" % name
	if int(b["dieback"]) > int(a["dieback"]):
		return "%s a perdu des branches" % name
	return ""


## Demandes : [{…, etat: "en cours" | "accomplie" | "manquée"}] au jour courant.
func requests() -> Array:
	var out: Array = []
	for r: Dictionary in cfg.get("demandes", []):
		var e: Dictionary = r.duplicate()
		var id: String = String(r["id"])
		if done.has(id):
			e["etat"] = "accomplie"
		elif day > _request_deadline(r):
			e["etat"] = "manquée"
		else:
			e["etat"] = "en cours"
		out.append(e)
	return out


func _request_deadline(r: Dictionary) -> int:
	var d: int = int(r["avant"]) - int(cfg.get("jour_depart", 0))
	return d if d >= 0 else d + DAYS_PER_YEAR


func _check_requests() -> Array:
	var msgs: Array = []
	for r: Dictionary in cfg.get("demandes", []):
		var id: String = String(r["id"])
		if done.has(id) or day > _request_deadline(r) + int(cfg.get("jours_semaine", 7)):
			continue
		for p: Dictionary in live_plants(String(r["lieu"])):
			if r.has("espece") and String(p["espece"]) != String(r["espece"]):
				continue
			var st: Dictionary = status(int(p["id"]))
			var v: float = float((st["mesures"] as Dictionary).get(String(r["mesure"]), 0.0))
			if v >= float(r["seuil"]):
				done[id] = day
				var rew: Dictionary = r.get("recompense", {})
				credits += int(rew.get("credits", 0))
				reputation += int(rew.get("reputation", 0))
				msgs.append("Demande accomplie : %s (+%d crédits)" % [r["texte"], int(rew.get("credits", 0))])
				break
	return msgs


# ---------------------------------------------- simulateur ---------------------------------------

## Projette une plante jusqu'au jour `target` de la partie sous `n` météos futures possibles (même passé).
func forecast(id: int, target: int, n: int = 8) -> Dictionary:
	var p: Dictionary = plant(id)
	var sim: TreeSim = sims.get(id)
	if sim == null or target <= day:
		return {"texte": "", "mesures": []}
	var kind: String = ContestJury.KIND_GARDEN if bool(p["lit"]) else ContestJury.KIND_BLOOM
	var ms: Array = []
	var forks: Array = []
	for k: int in n:
		var f: TreeSim = sim.fork_weather(FORECAST_SEED_BASE + k * 7919 + day)
		f.advance_days(float(target - day))
		ms.append(ContestJury.measure(kind, f))
		forks.append(f)
	var txt: String = ContestEdition.forecast_text(kind, ms).replace("le jour du jury", "le " + date_text(target))
	# L'avenir « médian » : la projection dont la note est au milieu des autres (pour la montrer).
	var order: Array = range(n)
	order.sort_custom(func(a: int, b: int) -> bool: return float(ms[a]["raw"]) < float(ms[b]["raw"]))
	return {"texte": txt, "mesures": ms, "median": forks[order[n / 2]] if n > 0 else null}


## Une copie de la plante pour la vue 3D : même passé, même avenir que la partie, mais rien ne revient dans la partie.
func copy_for_view(id: int) -> TreeSim:
	var sim: TreeSim = sims.get(id)
	return null if sim == null else sim.fork_weather(weather)


# -------------------------------------------- sauvegarde -----------------------------------------

func to_dict() -> Dictionary:
	return {"version": 1, "weather": weather, "day": day, "credits": credits, "reputation": reputation, "used": used, "stock": stock, "plants": plants, "next_id": next_id, "done": done, "journal": journal}


static func from_dict(d: Dictionary) -> AtelierState:
	var s: AtelierState = AtelierState.new()
	s.cfg = load_config()
	s.weather = int(d.get("weather", 1))
	s.day = int(d.get("day", 0))
	s.credits = int(d.get("credits", 0))
	s.reputation = int(d.get("reputation", 0))
	s.used = d.get("used", {})
	s.stock = d.get("stock", {})
	s.plants = d.get("plants", [])
	# JSON relit les nombres en flottants : les clés et les entiers sont relus par int() partout.
	s.next_id = int(d.get("next_id", 1))
	s.done = d.get("done", {})
	s.journal = d.get("journal", [])
	for p: Dictionary in s.plants:  # parties d'avant les emplacements
		if not p.has("slot") and not bool(p.get("retiree", false)):
			p["slot"] = -2
	for p: Dictionary in s.plants:
		if int(p.get("slot", 0)) == -2:
			p["slot"] = s.free_slot(String(p["lieu"]))
	s.rebuild()
	return s


func save(path: String = "") -> int:
	var f: FileAccess = FileAccess.open(save_path if path == "" else path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(to_dict(), "\t"))
	return OK


static func load_game(path: String = SAVE_PATH) -> AtelierState:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var d: Variant = JSON.parse_string(f.get_as_text())
	return AtelierState.from_dict(d) if d is Dictionary else null
