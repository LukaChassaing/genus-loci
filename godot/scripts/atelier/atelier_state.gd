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
## Décalage de la graine du père tiré pour une graine gardée (pollinisation libre), distinct de celle de la plante.
const FATHER_SALT: int = 1000003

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
## Réglages de la serre au fil de la partie : [{j, chauffage, aeration, humidite}] (le premier au jour 0).
var serre_log: Array = []
## Demandes accomplies : id -> jour.
var done: Dictionary = {}
## Journal lisible de la partie (le bilan des semaines).
var journal: Array = []
## Fichier de sauvegarde (l'auto-test en utilise un autre).
var save_path: String = SAVE_PATH
## Variétés obtenues au laboratoire : [{id, espece, nom, z (moyenne des parents), parents: [id, id], j}]. Leurs
## sachets sont dans `stock` sous la clé "<espece>@<id>". Origines : « croisement » ; « edition » (un sachet modifié :
## `source` = sa clé ; les parties d'avant le geste « Garder des graines » ont des éditions faites sur une plante,
## `parents` = [plante], relues telles quelles) ; « ancienne » (Parc des Vieux Arbres) ; « graines » (graines gardées
## sur une plante : `mere` = son id, `annee` = la dernière année gardée). Une variété née au labo porte `z_parent` :
## les valeurs du sachet de départ, ou la moyenne des parents d'un croisement.
var varietes: Array = []
## Plantes étudiées au laboratoire : id de plante (texte) -> jour de l'étude.
var etudes: Dictionary = {}
## Arbre des gènes (§6.14) : {points, jalons: {id: {j, heros, texte, detail, points}}, trouves: {axe: {plante, nom, j,
## valeur}}, ouverts: [axe], nouvelles: [texte]}. Un trait (axe héréditaire) se trouve sur une plante étudiée qui le
## porte, puis s'ouvre contre des points de gènes.
var genes: Dictionary = {}
## Le laboratoire du récit (§6.15) : 0 = le labo de l'Atelier, 1 = celui de la Coopérative ou du Conservatoire,
## 2 = celui du Jardin des Hespérides (`laboratoires` de partie.json).
var labo: int = 0
## La voie du choix B du récit (« cooperative » ou « conservatoire ») : donne son nom au deuxième labo.
var voie: String = "cooperative"
## Vrai quand le choix B est fait (ou n'a pas lieu d'être) ; faux entre l'ouverture du deuxième labo et la réponse.
var voie_choisie: bool = false
## Le jour où le labo courant a ouvert (les objectifs « depuis l'ouverture » comptent à partir de là).
var labo_debut: int = 0
## Modifications du génome faites, par semaine (numéro de semaine en texte -> nombre).
var modifs: Dictionary = {}
## Les ventes au Marché, une par semaine (voir `_sell_week`) ; les parties d'avant ont d'autres formes
## ({j, espece, n, credits} ou {…, lignes}) : seuls j et credits en sont relus.
var ventes: Array = []
## Les concours (partie.json, `concours`) : {"inscrits": {clé: [id de plante]}, "jury": {clé: résultat}} ;
## clé = "<année>:<édition>:<catégorie>", pour que chaque édition revienne chaque année.
var concours: Dictionary = {}
## Plantes vivantes : id -> TreeSim (reconstruites par `rebuild`, jamais sauvegardées).
var sims: Dictionary = {}
## Le Parc des Vieux Arbres : {releves: {axe: {arbre, j}}, recoltes: {arbre: année}}. Les études des vieux arbres
## sont dans `etudes` sous la clé "parc:<arbre>" ; leurs valeurs génétiques viennent des données (`old_tree_values`).
var parc: Dictionary = {}
## Valeurs génétiques des vieux arbres, calculées depuis partie.json (jamais sauvegardées).
var _parc_z: Dictionary = {}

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
	var sd: Dictionary = s.cfg.get("serre_defaut", {"chauffage_c": 10.0, "aeration_c": 28.0, "humidite": 0.7})
	s.serre_log = [{"j": 0, "chauffage": float(sd["chauffage_c"]), "aeration": float(sd["aeration_c"]), "humidite": float(sd["humidite"])}]
	for p: Dictionary in s.cfg.get("plantes_depart", []):
		s._add_plant(String(p["lieu"]), String(p["espece"]), int(p["graine"]), int(p.get("age", 0)), -1, s.draw_values(String(p["espece"]), "", int(p["graine"])))
	s._ensure_genes()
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
	var i: int = species_index(species_of(id))
	var cats: PackedStringArray = _probe.get_species_categories()
	return cats[i] if i >= 0 and i < cats.size() else ""


## Espèce d'une clé de la grainothèque ("solanum_lycopersicum" ou "solanum_lycopersicum@2" pour une variété).
static func species_of(key: String) -> String:
	return key.get_slice("@", 0)


func variety(key: String) -> Dictionary:
	if not key.contains("@"):
		return {}
	var vid: int = int(key.get_slice("@", 1))
	for v: Dictionary in varietes:
		if int(v["id"]) == vid:
			return v
	return {}


## Nom d'une clé de la grainothèque : « Tomate », ou le nom de la variété.
func seed_name(key: String) -> String:
	var v: Dictionary = variety(key)
	return String(v["nom"]) if not v.is_empty() else ContestEdition.common_name(key)


func is_bed_species(id: String) -> bool:
	id = species_of(id)
	var i: int = species_index(id)
	if i < 0:
		return false
	_probe.set_species(i)
	_probe.reset(1)
	return _probe.is_bed()


## Nombre de plantes que porte une plante du jeu : 1 pour un arbre, la population d'une planche de potager
## (densité de semis × surface, lue dans le moteur).
func population(espece: String) -> int:
	if not is_bed_species(espece):
		return 1
	return maxi(1, int(_probe.get_produce_traits().get("plants_per_bed", 1)))


## Valeurs génétiques d'une nouvelle plante (moyenne de sa population) : tirées dans la population de l'espèce
## pour une graine de la grainothèque, autour de la moyenne des parents pour une variété du labo. Une graine gardée
## sur une plante (pollinisation libre) a pour mère cette plante et pour père une plante tirée dans la population de
## l'espèce, un père neuf à chaque semis : en moyenne la moitié des valeurs de la mère (demi-frères, docs/sources.md).
func draw_values(espece: String, key: String, graine: int) -> Dictionary:
	var n: int = population(espece)
	var v: Dictionary = variety(key)
	if v.is_empty():
		return _probe.heredity_sample(graine, n)
	if String(v.get("origine", "")) == "graines":
		var pere: Dictionary = _probe.heredity_sample(graine + FATHER_SALT, n)
		return _probe.heredity_cross(seed_mother_values(v), pere, graine, n)
	return _probe.heredity_cross(v["z"], v["z"], graine, n)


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


## Nombre d'emplacements d'un lieu (planches des serres, places du verger), avec les places gagnées ou perdues
## aux choix du récit ; une place perdue mais occupée reste jusqu'au départ de sa plante.
func slots(lieu: String) -> int:
	var n: int = maxi(0, int(((cfg.get("lieux", {}) as Dictionary).get(lieu, {}) as Dictionary).get("places", 0)) + places_bonus(lieu))
	for p: Dictionary in live_plants(lieu):
		n = maxi(n, int(p.get("slot", -1)) + 1)
	return n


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
	return slots(lieu) - live_plants(lieu).size()


## Espèces de la grainothèque qu'on peut mettre en place dans ce lieu.
func plantable(lieu: String) -> Array:
	var cats: Array = ((cfg.get("lieux", {}) as Dictionary).get(lieu, {}) as Dictionary).get("categories", [])
	var out: Array = []
	for sp: String in stock.keys():
		if int(stock[sp]) > 0 and category(species_of(sp)) in cats:
			out.append(sp)
	out.sort()
	return out


## Ajoute une plante au jour courant (sans coût ni stock : voir `sow`). Une plante en pot ou un arbre arrive de
## pépinière avec son âge ; une planche de potager est semée le jour même.
func _add_plant(lieu: String, espece: String, graine: int, age: int, slot: int = -1, z: Dictionary = {}, key: String = "") -> Dictionary:
	var bed: bool = is_bed_species(espece)
	if slot < 0:
		slot = free_slot(lieu)
	var a: int = 0 if bed else age
	var offset: int = year_of(day) - a
	var decalage: int = a * DAYS_PER_YEAR + doy() - day
	var p: Dictionary = {"id": next_id, "lieu": lieu, "espece": espece, "graine": graine, "age": a, "debut": day, "decalage": decalage, "offset": offset, "lit": bed, "slot": slot, "actions": [], "z": z, "variete": key if key.contains("@") else ""}
	next_id += 1
	plants.append(p)
	sims[int(p["id"])] = _grow_plant(p, day)
	return p


## Reconstruit une plante jusqu'au jour `upto` de la partie, en rejouant son journal (et, dans la serre, les
## réglages de la serre).
func _grow_plant(p: Dictionary, upto: int) -> TreeSim:
	var sim: TreeSim = TreeSim.new()
	sim.set_species(species_index(String(p["espece"])))
	sim.set_breeding(p.get("z", {}))  # parties d'avant le labo : {} = la moyenne de l'espèce
	sim.reset(int(p["graine"]))
	sim.reseed_weather_at(weather, int(p["offset"]))
	var dec: int = int(p["decalage"])
	var debut: int = int(p["debut"])
	if bool(p["lit"]):
		sim.garden_action("auto", 0.0)  # le jardinier automatique sèmerait et récolterait à la place de Line
	sim.advance_days(float(dec + debut))
	var glass: bool = is_greenhouse(String(p["lieu"]))
	if glass:
		_apply_serre(sim, serre_at(debut))
	if bool(p["lit"]):
		sim.garden_action("sow", 0.0)
	# Les actions de la plante et les réglages de la serre, dans l'ordre des jours (réglage d'abord à jour égal).
	var events: Array = []
	if glass:
		for e: Dictionary in serre_log:
			if int(e["j"]) > debut:
				events.append({"j": int(e["j"]), "serre": e, "o": 0})
	var k: int = 1
	for act: Dictionary in p["actions"]:
		events.append({"j": int(act["j"]), "act": act, "o": k})
		k += 1
	events.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["j"]) < int(b["j"]) or (int(a["j"]) == int(b["j"]) and int(a["o"]) < int(b["o"])))
	var at: int = debut
	for ev: Dictionary in events:
		var j: int = int(ev["j"])
		if j > upto:
			break
		if j > at:
			sim.advance_days(float(j - at))
			at = j
		if ev.has("serre"):
			_apply_serre(sim, ev["serre"])
		else:
			_apply(sim, String(ev["act"]["a"]), float(ev["act"]["v"]))
	if upto > at:
		sim.advance_days(float(upto - at))
	return sim


# ------------------------------------------------- serre -----------------------------------------

func is_greenhouse(lieu: String) -> bool:
	return bool(((cfg.get("lieux", {}) as Dictionary).get(lieu, {}) as Dictionary).get("serre", false))


## Le réglage de la serre en vigueur au jour `g`.
func serre_at(g: int) -> Dictionary:
	var cur: Dictionary = serre_log[0] if not serre_log.is_empty() else {"chauffage": 10.0, "aeration": 28.0, "humidite": 0.7}
	for e: Dictionary in serre_log:
		if int(e["j"]) <= g:
			cur = e
	return cur


func _apply_serre(sim: TreeSim, e: Dictionary) -> void:
	sim.set_greenhouse(float(e["chauffage"]), float(e["aeration"]), float(e["humidite"]))


## Règle la serre à partir d'aujourd'hui (journalisé : rejoué au chargement). Sans coût de temps : ce sont
## des commandes.
func set_serre(chauffage: float, aeration: float, humidite: float) -> void:
	var e: Dictionary = {"j": day, "chauffage": chauffage, "aeration": maxf(aeration, chauffage + 1.0), "humidite": clampf(humidite, 0.0, 0.95)}
	if not serre_log.is_empty() and int((serre_log[-1] as Dictionary)["j"]) == day:
		serre_log[-1] = e
	else:
		serre_log.append(e)
	for p: Dictionary in live_plants():
		if is_greenhouse(String(p["lieu"])) and sims.has(int(p["id"])):
			_apply_serre(sims[int(p["id"])], e)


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
		"equilibrer":
			sim.prune_op("reduce", value)


## Reconstruit toutes les plantes depuis le journal (chargement d'une partie, ou contrôle de l'auto-test).
func rebuild() -> void:
	sims.clear()
	for p: Dictionary in live_plants():
		sims[int(p["id"])] = _grow_plant(p, day)


# ------------------------------------------------ actions ----------------------------------------

## Ce qu'on peut faire sur une plante : [[action, libellé]].
func actions_for(p: Dictionary) -> Array:
	if bool(p["lit"]):
		return [["arroser", "Arroser"], ["pailler", "Pailler"], ["garder_graines", "Garder des graines"], ["arracher", "Arracher"]]
	return [["tailler", "Tailler"], ["equilibrer", "Équilibrer"], ["garder_graines", "Garder des graines"], ["arracher", "Arracher"]]


## Sème ou plante une espèce de la grainothèque dans un lieu. Renvoie "" ou la raison du refus.
func sow(lieu: String, key: String, slot: int = -1) -> String:
	var espece: String = species_of(key)
	var hero: String = place_hero(lieu)
	var act: String = "semer" if is_bed_species(espece) else "planter"
	if int(stock.get(key, 0)) <= 0:
		return "Plus de %s dans la grainothèque." % seed_name(key)
	if places_left(lieu) <= 0:
		return "Plus de place."
	if slot >= 0 and not plant_at(lieu, slot).is_empty():
		return "Cet emplacement est déjà pris."
	if time_left(hero) < cost(act):
		return "%s n'a plus le temps cette semaine." % hero
	stock[key] = int(stock[key]) - 1
	used[hero] = int(used.get(hero, 0)) + cost(act)
	# Graine de la plante : propre à la partie et à la plante (variation individuelle), et ses valeurs
	# génétiques, tirées une fois ici et gardées dans la plante (jamais retirées au rechargement).
	var graine: int = weather * 31 + next_id
	_add_plant(lieu, espece, graine, nursery_age(espece), slot, draw_values(espece, key, graine), key)
	return ""


## Une action sur une plante, au jour courant. Renvoie "" ou la raison du refus.
func act(id: int, action: String) -> String:
	var p: Dictionary = plant(id)
	if p.is_empty() or bool(p.get("retiree", false)):
		return "Plante introuvable."
	if action == "garder_graines":
		return keep_seeds(id)  # rien ne change sur la plante : rien à rejouer dans son journal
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
		"equilibrer":
			value = float(cfg.get("taille_equilibre", 0.2))
	if action == "recolter":
		return "Line et Carl cueillent ce qui est mûr à la fin de chaque semaine."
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
## {semaine, du, au, tmin, tmax, lignes: [texte], demandes: [texte], vente, credits_avant (les crédits avant la semaine)}.
func end_week() -> Dictionary:
	var n: int = int(cfg.get("jours_semaine", 7))
	var credits_before: int = credits
	var before: Dictionary = {}
	for id: int in sims.keys():
		before[id] = _snapshot(id)
	var tmin: float = INF
	var tmax: float = -INF
	for d: int in n:
		for id: int in sims.keys():
			(sims[id] as TreeSim).advance_days(1.0)
		_judge_day(day + d + 1)
		if not sims.is_empty():
			var t: float = (sims.values()[0] as TreeSim).get_temperature_c()
			tmin = minf(tmin, t)
			tmax = maxf(tmax, t)
	var start_txt: String = date_text()
	day += n
	used.clear()
	var changes: Dictionary = {}
	for id: int in sims.keys():
		var l: String = _change_text(id, before[id], _snapshot(id))
		if l != "":
			changes[id] = l
	# La cueillette et la vente de la semaine (après le bilan des plantes : il dit ce qui avait mûri).
	var sale: Dictionary = _sell_week()
	# Une plante vendue cette semaine se lit dans la vente : sa ligne « N fruits mûrs » ferait doublon.
	var sold: Dictionary = {}
	for r: Dictionary in sale["especes"]:
		for pl: Dictionary in r["plantes"]:
			sold[int(pl["id"])] = true
	var lines: Array = []
	for id: int in changes.keys():
		if not (sold.has(id) and String(changes[id]).ends_with(" fruits mûrs")):
			lines.append(changes[id])
	var reqs: Array = _check_requests()
	reqs.append_array(_check_envies())
	reqs.append_array(_recit_week())
	for p: Dictionary in live_plants():
		var pv: Dictionary = variety(String(p.get("variete", "")))
		if not pv.is_empty() and String(pv.get("origine", "")) != "graines" and has_flowered(int(p["id"])):
			_award("variete_en_fleur", place_hero(String(p["lieu"])), plant_name(int(p["id"])))
	var gains: Array = _take_gene_news()
	var lab_msg: String = _check_lab()
	var juries: Array = _take_jury_news()
	var head: String = "Semaine %d (%s → %s)" % [week() - 1, start_txt, date_text()]
	journal.append(head + (" : " + "; ".join(lines) if not lines.is_empty() else " : rien de notable."))
	for r: String in reqs:
		journal.append(r)
	for r: String in gains:
		journal.append(r)
	if lab_msg != "":
		journal.append(lab_msg)
	for r: String in juries:
		journal.append(r)
	if not (sale["especes"] as Array).is_empty():
		journal.append("%s : vendu au Marché : %s." % [date_text(), sale_text(sale)])
	return {"semaine": week() - 1, "titre": head, "tmin": tmin, "tmax": tmax, "lignes": lines, "demandes": reqs + juries, "vente": sale, "genes": gains, "labo": lab_msg, "credits_avant": credits_before}


## « Passer jusqu'au printemps » (docs/jeu/recit.md §4) : de novembre à février, quand aucun jury n'attend, on peut
## enchaîner les semaines d'hiver jusqu'au 1er mars.
const SPRING_DOY: int = 59
const WINTER_DOY: int = 305


func winter_skip_available() -> bool:
	var d: int = doy()
	return (d >= WINTER_DOY or d < SPRING_DOY) and juries_waiting().is_empty()


## Après une semaine passée pendant le saut : faut-il s'arrêter (le printemps, un jury à choisir, un labo qui s'ouvre,
## une scène du récit, une demande accomplie ou manquée, une envie de l'Auberge) ?
func winter_skip_stops(b: Dictionary) -> bool:
	if not winter_skip_available():
		return true
	if String(b.get("labo", "")) != "":
		return true
	for l: String in b.get("demandes", []):
		if not l.contains("Billets des serres ouvertes"):
			return true
	return not recit_due("*").is_empty()


## Le bilan de plusieurs semaines passées d'un coup : un titre, les lignes de chaque semaine, les ventes réunies.
func merge_weeks(weeks: Array) -> Dictionary:
	if weeks.size() == 1:
		return weeks[0]
	var first: Dictionary = weeks[0]
	var last: Dictionary = weeks[-1]
	var out: Dictionary = last.duplicate()
	var t0: String = String(first["titre"]).get_slice("(", 1).get_slice(" →", 0)
	out["titre"] = "Semaines %d à %d (%s → %s)" % [int(first["semaine"]), int(last["semaine"]), t0, date_text()]
	var lines: Array = []
	var reqs: Array = []
	var genes_l: Array = []
	var tmin: float = INF
	var tmax: float = -INF
	var credits_sold: int = 0
	var billets: int = 0
	for w: Dictionary in weeks:
		for l: String in w["lignes"]:
			if not l in lines:
				lines.append(l)
		for l: String in w["demandes"]:
			if l.contains("Billets des serres ouvertes"):
				billets += 1
			else:
				reqs.append(l)
		genes_l.append_array(w.get("genes", []))
		tmin = minf(tmin, float(w["tmin"]))
		tmax = maxf(tmax, float(w["tmax"]))
		credits_sold += int((w.get("vente", {}) as Dictionary).get("credits", 0))
	if billets > 0:
		reqs.push_front("%d semaines de billets des serres ouvertes." % billets)
	out["lignes"] = lines
	out["demandes"] = reqs
	out["genes"] = genes_l
	out["tmin"] = tmin
	out["tmax"] = tmax
	out["credits_avant"] = int(first.get("credits_avant", credits))
	out["saut"] = {"semaines": weeks.size(), "ventes": credits_sold}
	return out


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


## Demandes : [{…, etat: "en cours" | "accomplie" | "manquée"}] au jour courant. `ou` : « mairie » (les demandes des
## habitants) ou « marche » (les demandes des marchands, `ou` dans les données).
func requests(ou: String = "mairie") -> Array:
	var out: Array = []
	for r: Dictionary in cfg.get("demandes", []):
		if String(r.get("ou", "mairie")) != ou:
			continue
		var id: String = String(r["id"])
		# Une demande d'une année à venir n'est pas encore affichée ; une demande passée depuis deux mois n'y est plus.
		if day < _request_start(r) or day > _request_deadline(r) + 60:
			continue
		var e: Dictionary = r.duplicate()
		if done.has(id):
			e["etat"] = "accomplie"
		elif day > _request_deadline(r):
			e["etat"] = "manquée"
		else:
			e["etat"] = "en cours"
		out.append(e)
	return out


## Le jour où une demande s'affiche : « an » (année après annee_base) et « des » (jour de l'année) ; sinon dès le début.
func _request_start(r: Dictionary) -> int:
	if not r.has("an"):
		return 0
	return game_day(int(cfg.get("annee_base", 100)) + int(r["an"]), int(r.get("des", 0)))


func _request_deadline(r: Dictionary) -> int:
	if not r.has("avant"):
		return 1 << 30  # sans date limite
	if r.has("an"):
		return game_day(int(cfg.get("annee_base", 100)) + int(r["an"]), int(r["avant"]))
	var d: int = int(r["avant"]) - int(cfg.get("jour_depart", 0))
	return d if d >= 0 else d + DAYS_PER_YEAR


func _check_requests() -> Array:
	var msgs: Array = []
	for r: Dictionary in cfg.get("demandes", []):
		var id: String = String(r["id"])
		if done.has(id) or day < _request_start(r):
			continue
		if day > _request_deadline(r) + int(cfg.get("jours_semaine", 7)):
			# Une demande manquée le dit une fois, au bilan de la semaine.
			if not vues.has("demande_manquee:" + id) and day <= _request_deadline(r) + 2 * int(cfg.get("jours_semaine", 7)):
				vues["demande_manquee:" + id] = day
				msgs.append("Demande manquée : %s" % String(r["texte"]))
			continue
		if r.has("livrer"):
			continue  # (parties d'avant : les anciennes commandes du Marché ne se vérifient plus)
		var zones: Array = r.get("lieux", [r.get("lieu", "")])
		for p: Dictionary in live_plants().filter(func(q: Dictionary) -> bool: return String(q["lieu"]) in zones):
			if r.has("espece") and String(p["espece"]) != String(r["espece"]):
				continue
			var st: Dictionary = status(int(p["id"]))
			var v: float = float((st["mesures"] as Dictionary).get(String(r["mesure"]), 0.0))
			if v >= float(r["seuil"]):
				done[id] = day
				var rew: Dictionary = r.get("recompense", {})
				credits += int(rew.get("credits", 0))
				gain_reputation(int(rew.get("reputation", 0)))
				msgs.append("Demande accomplie : %s (+%d crédits)" % [r["texte"], int(rew.get("credits", 0))])
				_award("demande", String(r.get("heros", place_hero(String(zones[0])))), String(r["texte"]), id)
				break
	return msgs


# ---------------------------------------------- laboratoire --------------------------------------

## Les axes héréditaires d'une espèce : [{id, label, cv_a, source}] (data/heredity.ron, lu dans le moteur).
func heredity_axes(espece: String) -> Array:
	_probe.set_species(species_index(espece))
	return _probe.get_heredity_axes()


## Une plante a-t-elle fleuri cette année (ou fleurit-elle) ? Il faut des fleurs pour croiser.
func has_flowered(id: int) -> bool:
	var sim: TreeSim = sims.get(id)
	var p: Dictionary = plant(id)
	if sim == null:
		return false
	if bool(p["lit"]):
		return bool(sim.get_bed_info().get("flowered", false))
	return sim.get_bloom_progress() > 0.0 or sim.get_flower_density() > 0.0


func is_studied(id: int) -> bool:
	return etudes.has(str(id))


## Valeurs génétiques d'une plante (connues après une étude).
func values_of(id: int) -> Dictionary:
	return plant(id).get("z", {})


func lab_hero() -> String:
	return String(cfg.get("labo_heros", "Line"))


## Étudier une plante : le laboratoire mesure ses valeurs génétiques. Renvoie "" ou la raison du refus.
func study(id: int) -> String:
	var p: Dictionary = plant(id)
	if p.is_empty() or bool(p.get("retiree", false)):
		return "Plante introuvable."
	if is_studied(id):
		return "Déjà étudiée."
	var hero: String = place_hero(String(p["lieu"]))
	if time_left(hero) < cost("etudier"):
		return "%s n'a plus le temps cette semaine." % hero
	used[hero] = int(used.get(hero, 0)) + cost("etudier")
	etudes[str(id)] = day
	journal.append("%s : étude de %s au laboratoire." % [date_text(), plant_name(id)])
	_award("premiere_etude", hero, plant_name(id))
	_discover(id)
	_check_better_than_parents(id)
	for m: String in _take_gene_news():
		journal.append(m)
	return ""


## Nom d'une plante : espèce ou variété, et son numéro.
func plant_name(id: int) -> String:
	var p: Dictionary = plant(id)
	if p.is_empty():
		return ""
	var key: String = String(p.get("variete", ""))
	# Une plante semée de graines gardées porte le nom de l'espèce, pas « Graines de… ».
	var named: bool = key != "" and String(variety(key).get("origine", "")) != "graines"
	var base: String = seed_name(key) if named else ContestEdition.common_name(String(p["espece"]))
	# Une variété porte déjà son numéro (« Tomate Clairsève n°93 ») : celui de la plante se dit à part.
	if base.contains("n°"):
		return "%s (pied n°%d)" % [base, id]
	return "%s n°%d" % [base, id]


## Pourquoi on ne peut pas croiser A et B ("" si on peut).
func cross_problem(a: int, b: int) -> String:
	var pa: Dictionary = plant(a)
	var pb: Dictionary = plant(b)
	if pa.is_empty() or pb.is_empty():
		return "Choisis deux plantes."
	if a == b:
		return "Il faut deux plantes différentes."
	if String(pa["espece"]) != String(pb["espece"]):
		return "Le labo ne croise que deux plantes de la même espèce."
	for id: int in [a, b]:
		if not has_flowered(id):
			return "%s n'a pas encore fleuri cette année : pas de pollen ni de fleur à polliniser." % plant_name(id)
	return ""


## Ce qu'on attend d'un croisement : {axe: [moyenne des parents, écart de la descendance]}.
func cross_prediction(a: int, b: int) -> Dictionary:
	var espece: String = String(plant(a)["espece"])
	var n: int = population(espece)
	var sd: float = _probe.heredity_segregation_sd(n)
	var out: Dictionary = {}
	for ax: Dictionary in heredity_axes(espece):
		var k: String = String(ax["id"])
		out[k] = [0.5 * (float(values_of(a).get(k, 0.0)) + float(values_of(b).get(k, 0.0))), sd]
	return out


## Croiser A et B : une variété nouvelle et ses sachets de graines dans la grainothèque. Renvoie "" ou la raison.
func cross(a: int, b: int) -> String:
	var why: String = cross_problem(a, b)
	if why != "":
		return why
	var hero: String = place_hero(String(plant(a)["lieu"]))
	if time_left(hero) < cost("croiser"):
		return "%s n'a plus le temps cette semaine." % hero
	used[hero] = int(used.get(hero, 0)) + cost("croiser")
	var espece: String = String(plant(a)["espece"])
	var mid: Dictionary = {}
	for k: String in cross_prediction(a, b).keys():
		mid[k] = (cross_prediction(a, b)[k] as Array)[0]
	var vid: int = varietes.size() + 1
	var nom: String = "%s %s n°%d" % [ContestEdition.common_name(espece), String(cfg.get("ville", "Clairsève")), vid]
	varietes.append({"id": vid, "espece": espece, "nom": nom, "z": mid, "z_parent": mid.duplicate(), "parents": [a, b], "j": day, "origine": "croisement"})
	stock["%s@%d" % [espece, vid]] = int(cfg.get("graines_croisement", 3))
	journal.append("%s : croisement de %s et %s, la variété %s rejoint la grainothèque." % [date_text(), plant_name(a), plant_name(b), nom])
	_award("premier_croisement", hero, nom)
	for m: String in _take_gene_news():
		journal.append(m)
	return ""


# ------------------------------------------ garder des graines -----------------------------------
# On ne modifie jamais une plante, seulement des graines : « Garder des graines » met en sachet les graines d'une plante
# qui a fleuri (ou porte des fruits) cette année. Pollinisation libre : la mère est la plante, le père une plante
# quelconque de l'espèce ; les plants du sachet sont des demi-frères (docs/sources.md).

## Le sachet de graines gardées sur cette plante ({} tant qu'on n'en a pas gardé).
func seed_variety_of(id: int) -> Dictionary:
	for v: Dictionary in varietes:
		if String(v.get("origine", "")) == "graines" and int(v.get("mere", -1)) == id:
			return v
	return {}


## La clé de la grainothèque d'une variété ("<espece>@<id>").
static func variety_key(v: Dictionary) -> String:
	return "%s@%d" % [String(v["espece"]), int(v["id"])]


## Nom latin d'une variété (LatinNames) : l'espèce, et une épithète tirée d'après les axes les plus changés entre la
## variété et ce dont elle part (z_parent ; pour une modification d'avant les sachets, la plante modifiée). Le tirage ne
## dépend que de l'id de la variété : le même nom revient à chaque chargement, sans être stocké. Les sachets de graines
## gardées n'ont pas de variété botanique : le nom de l'espèce. Les noms déjà pris par les variétés plus anciennes
## sont évités.
func variety_latin(v: Dictionary) -> String:
	var espece: String = String(v.get("espece", ""))
	if v.is_empty() or String(v.get("origine", "")) == "graines":
		return LatinNames.species_latin(espece)
	var deja: Array = []
	for w: Dictionary in varietes:
		if int(w["id"]) >= int(v["id"]):
			break
		if String(w.get("origine", "")) != "graines":
			deja.append(variety_latin(w))
	var zp: Dictionary = v.get("z_parent", {})
	if zp.is_empty() and not v.has("z_parent") and (v.get("parents", []) as Array).size() == 1:
		zp = plant(int((v["parents"] as Array)[0])).get("z", {})
	return String(LatinNames.latin_for(espece, zp, v.get("z", {}), int(v["id"]), deja)["affichage"])


## Nom latin d'une plante : celui de sa variété, sinon celui de son espèce.
func plant_latin(id: int) -> String:
	var p: Dictionary = plant(id)
	if p.is_empty():
		return ""
	var key: String = String(p.get("variete", ""))
	return variety_latin(variety(key)) if key != "" else LatinNames.species_latin(String(p["espece"]))


## Les parents d'une plante, en mots, pour sa planche.
func plant_parents_text(id: int) -> String:
	var v: Dictionary = variety(String(plant(id).get("variete", "")))
	if v.is_empty():
		return "semis de la grainothèque"
	var names: Array = (v.get("parents", []) as Array).map(func(i: Variant) -> String: return plant_name(int(i)))
	match String(v.get("origine", "")):
		"croisement":
			return "croisement de %s" % " et ".join(PackedStringArray(names))
		"graines":
			return "graines gardées de %s" % ", ".join(PackedStringArray(names))
		_:
			return "graines modifiées au labo (%s)" % ", ".join(PackedStringArray(names))


## Les valeurs de la mère d'un sachet de graines gardées (lues sur la plante, gardée dans `plants` même arrachée).
func seed_mother_values(v: Dictionary) -> Dictionary:
	return plant(int(v.get("mere", -1))).get("z", {})


## Ce qu'on attend des graines gardées sur une plante de valeurs `zm` : la moitié de chaque valeur (le père est en
## moyenne la moyenne de l'espèce).
func half_sib_mean(espece: String, zm: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for a: Dictionary in heredity_axes(espece):
		var k: String = String(a["id"])
		out[k] = 0.5 * float(zm.get(k, 0.0))
	# Les valeurs de la mère sur des axes que l'espèce n'exprime pas (tirées pour tous les axes) suivent la même règle.
	for k: String in zm.keys():
		if not out.has(k):
			out[k] = 0.5 * float(zm[k])
	return out


## Une plante peut-elle donner des graines cette année ? Une fleur fécondée donne la graine : il faut qu'elle ait fleuri
## (une planche : sa floraison, lue dans le moteur) ou qu'elle porte des fruits.
func bears_seeds(id: int) -> bool:
	var sim: TreeSim = sims.get(id)
	if sim == null:
		return false
	return has_flowered(id) or sim.get_fruit_density() > 0.0 or sim.get_fruit_ripeness() > 0.0


## Pourquoi on ne peut pas garder des graines de cette plante ("" si on peut).
func keep_seeds_problem(id: int) -> String:
	var p: Dictionary = plant(id)
	if p.is_empty() or bool(p.get("retiree", false)):
		return "Plante introuvable."
	if not bears_seeds(id):
		return "%s n'a ni fleuri ni porté de fruits cette année : pas encore de graines." % plant_name(id)
	if int(seed_variety_of(id).get("annee", -1)) == year_of(day):
		return "Graines déjà gardées cette année sur %s : reviens l'an prochain." % plant_name(id)
	var hero: String = place_hero(String(p["lieu"]))
	if time_left(hero) < cost("garder_graines"):
		return "%s n'a plus le temps cette semaine." % hero
	return ""


## Le sachet de cette plante, créé s'il n'existe pas encore (sans coût ni contrôle : voir `keep_seeds`).
func _seed_variety_for(id: int) -> Dictionary:
	var v: Dictionary = seed_variety_of(id)
	if not v.is_empty():
		return v
	var p: Dictionary = plant(id)
	var espece: String = String(p["espece"])
	v = {"id": varietes.size() + 1, "espece": espece, "nom": "Graines de %s" % plant_name(id), "z": half_sib_mean(espece, values_of(id)), "parents": [id], "mere": id, "j": day, "origine": "graines", "annee": -1}
	varietes.append(v)
	return v


## Garder des graines : des sachets à son nom dans la grainothèque (une fois par an et par plante). La plante ne change
## pas. Renvoie "" ou la raison du refus.
func keep_seeds(id: int) -> String:
	var why: String = keep_seeds_problem(id)
	if why != "":
		return why
	var hero: String = place_hero(String(plant(id)["lieu"]))
	used[hero] = int(used.get(hero, 0)) + cost("garder_graines")
	var v: Dictionary = _seed_variety_for(id)
	v["annee"] = year_of(day)
	var n: int = int(cfg.get("graines_gardees", 2))
	var key: String = variety_key(v)
	stock[key] = int(stock.get(key, 0)) + n
	journal.append("%s : %s garde des graines de %s : %d sachets « %s » rejoignent la grainothèque." % [date_text(), hero, plant_name(id), n, String(v["nom"])])
	return ""


# ------------------------------------------ modifier un sachet -----------------------------------

## Les valeurs connues d'un sachet : celles d'une variété du labo, ou, pour des graines gardées, ce qu'on attend des
## graines d'une mère étudiée ({} si on ne les connaît pas).
func seed_values(key: String) -> Dictionary:
	var v: Dictionary = variety(key)
	return v.get("z", {}) if seed_known(key) else {}


## Connaît-on les valeurs de ce sachet ? Graines gardées : si la mère est étudiée ; une variété du labo ou ancienne :
## oui ; une graine de l'espèce, tirée au hasard dans la population : non.
func seed_known(key: String) -> bool:
	var v: Dictionary = variety(key)
	if v.is_empty():
		return false
	if String(v.get("origine", "")) == "graines":
		return is_studied(int(v.get("mere", -1)))
	return true


## Les sachets que le labo peut modifier : graines gardées sur une plante et variétés obtenues, qui restent dans la
## grainothèque (les curiosités n'ont pas de graines). Graines gardées d'abord.
func lab_seeds() -> Array:
	var out: Array = []
	for v: Dictionary in varietes:
		var key: String = variety_key(v)
		if not bool(v.get("curiosite", false)) and int(stock.get(key, 0)) > 0:
			out.append(key)
	out.sort_custom(func(a: String, b: String) -> bool:
		var ga: bool = String(variety(a).get("origine", "")) == "graines"
		var gb: bool = String(variety(b).get("origine", "")) == "graines"
		return ga and not gb or (ga == gb and int(variety(a)["id"]) < int(variety(b)["id"])))
	return out


## Qui fait la modification d'un sachet : celui qui s'occupe de la mère, sinon le héros du labo.
func seed_hero(key: String) -> String:
	var m: Dictionary = plant(int(variety(key).get("mere", -1)))
	return place_hero(String(m["lieu"])) if not m.is_empty() else lab_hero()


## Pourquoi on ne peut pas modifier le génome de cette plante : le labo ne modifie que des graines. Gardé pour les
## appels d'avant les sachets ; toujours un refus.
func edit_problem(id: int) -> String:
	var p: Dictionary = plant(id)
	if p.is_empty() or bool(p.get("retiree", false)):
		return "Choisis un sachet de graines."
	if not lab_has("modifier"):
		return "%s ne modifie pas les génomes : l'éditeur de génome arrive au labo suivant." % lab_name()
	return "Le labo modifie des graines, pas une plante : garde d'abord des graines de %s, puis choisis son sachet." % plant_name(id)


## Une plante ne se modifie pas (voir `edit_seed`). Renvoie toujours la raison du refus.
func edit(id: int, _axis: String = "", _sign: float = 1.0) -> String:
	return edit_problem(id)


## Pourquoi on ne peut pas modifier ce sachet ("" si on peut).
func edit_seed_problem(key: String) -> String:
	var v: Dictionary = variety(key)
	if v.is_empty() or bool(v.get("curiosite", false)):
		return "Choisis un sachet de graines gardées ou d'une variété."
	if not lab_has("modifier"):
		return "%s ne modifie pas les génomes : l'éditeur de génome arrive au labo suivant." % lab_name()
	if int(stock.get(key, 0)) <= 0:
		return "Plus de sachet « %s » dans la grainothèque." % String(v["nom"])
	if not seed_known(key):
		return "Étudie d'abord %s : on ne modifie que des graines qu'on connaît." % plant_name(int(v.get("mere", -1)))
	if edits_left() <= 0:
		return "%s permet %s par semaine : la suivante, ce sera la semaine prochaine." % [lab_name(), _count_text(int(lab().get("par_semaine", 1)), "modification", "modifications")]
	var hero: String = seed_hero(key)
	if time_left(hero) < cost("modifier"):
		return "%s n'a plus le temps cette semaine." % hero
	if credits < edit_price():
		return "Pas assez de crédits (il en faut %d)." % edit_price()
	return ""


## Une plante d'essai pour l'éditeur de génome : l'espèce, les valeurs génétiques `z`, la graine ; pas encore
## poussée (jour 0 = 1er janvier de l'année courante). Une planche est semée par le jardinier du moteur à sa date.
func trial_sim(espece: String, z: Dictionary, graine: int) -> TreeSim:
	var sim: TreeSim = TreeSim.new()
	sim.set_species(species_index(species_of(espece)))
	sim.set_breeding(z)
	sim.reset(graine)
	sim.reseed_weather_at(weather, year_of(day))
	if sim.is_bed():
		sim.garden_action("auto", 0.0)
	return sim


## Combien de jours l'éditeur fait pousser la plante d'essai : une planche jusqu'à 110 jours après sa date de semis ;
## un arbre ou une vivace jusqu'à l'été (fin juillet) de l'année qui suit son âge de pépinière.
func trial_days(espece: String) -> int:
	var d: int = sowing_doy(espece)
	if d > 0:
		return d + 110
	return (nursery_age(species_of(espece)) + 1) * DAYS_PER_YEAR + 210


## Les valeurs qu'aurait la variété tirée de ce sachet après une modification de l'axe `axis` (sens +1 ou -1).
func edit_seed_preview(key: String, axis: String, sign: float) -> Dictionary:
	return _probe.heredity_edit_with(seed_values(key), axis, sign, lab_step(), lab_bound())


## Modifier le génome d'un sachet : le labo prend un sachet, une édition ciblée sur un axe donne une variété nouvelle
## (ses sachets), au-delà de la borne de l'espèce une curiosité sans graines. Aucune plante ne change. Renvoie "" ou
## la raison du refus.
func edit_seed(key: String, axis: String, sign: float) -> String:
	var why: String = edit_seed_problem(key)
	if why != "":
		return why
	var src: Dictionary = variety(key)
	var espece: String = String(src["espece"])
	var axes: Array = heredity_axes(espece).map(func(a: Dictionary) -> String: return String(a["id"]))
	if not axis in axes:
		return "Ce trait ne change rien chez cette espèce."
	if not is_open(axis):
		return "Ce trait n'est pas encore ouvert dans l'arbre des gènes."
	var z0: Dictionary = seed_values(key)
	var z: Dictionary = edit_seed_preview(key, axis, sign)
	if is_equal_approx(float(z.get(axis, 0.0)), float(z0.get(axis, 0.0))):
		return "Déjà au plus loin dans ce sens."
	var hero: String = seed_hero(key)
	used[hero] = int(used.get(hero, 0)) + cost("modifier")
	if bons > 0:
		bons -= 1  # le bon acheté au bilan paie la modification
	else:
		credits -= int(cfg.get("prix_modification", 20))
	modifs[str(week())] = int(modifs.get(str(week()), 0)) + 1
	stock[key] = int(stock[key]) - 1
	var vid: int = varietes.size() + 1
	var nom: String = "%s %s n°%d" % [ContestEdition.common_name(espece), String(cfg.get("ville", "Clairsève")), vid]
	var curious: bool = bool(distance(espece, z).get("curiosite", false))
	varietes.append({"id": vid, "espece": espece, "nom": nom, "z": z, "z_parent": z0.duplicate(), "parents": [], "source": key, "j": day, "origine": "edition", "axe": axis, "sens": signf(sign), "curiosite": curious})
	if curious:
		# Au-delà de la borne de l'espèce : une curiosité de laboratoire, pour le plaisir ; pas de graines (§6.14).
		journal.append("%s : modification d'un sachet « %s » (%s). Trop loin de l'espèce, %s est une curiosité de laboratoire : elle rejoint la vitrine du labo, sans graines." % [date_text(), String(src["nom"]), axis_label(espece, axis), nom])
	else:
		stock["%s@%d" % [espece, vid]] = int(cfg.get("graines_croisement", 3))
		journal.append("%s : modification d'un sachet « %s » (%s), la variété %s rejoint la grainothèque." % [date_text(), String(src["nom"]), axis_label(espece, axis), nom])
	_award("premiere_edition", hero, nom)
	for m: String in _take_gene_news():
		journal.append(m)
	return ""


# ------------------------------------------ les trois labos --------------------------------------

## Les laboratoires du récit, dans l'ordre (partie.json, §6.15).
func labs() -> Array:
	return cfg.get("laboratoires", [])


## Le laboratoire `i` (le labo courant par défaut). Sans données : un labo qui permet tout.
func lab(i: int = -1) -> Dictionary:
	var l: Array = labs()
	if l.is_empty():
		return {"nom": "Le laboratoire", "gestes": ["etudier", "croiser", "modifier", "varietes"], "ouvrir_traits": true, "pas": 1.0, "par_semaine": 99}
	return l[clampi(labo if i < 0 else i, 0, l.size() - 1)]


func lab_name(i: int = -1) -> String:
	var d: Dictionary = lab(i)
	if d.has("noms"):
		return String((d["noms"] as Dictionary).get(voie, (d["noms"] as Dictionary).values()[0]))
	return String(d.get("nom", "Le laboratoire"))


func is_last_lab() -> bool:
	return labo >= labs().size() - 1


## Un geste du labo (« etudier », « croiser », « modifier », « varietes ») est-il possible dans le labo courant ?
func lab_has(geste: String) -> bool:
	return geste in (lab().get("gestes", []) as Array)


## Pas d'une modification dans le labo courant (écarts-types additifs).
func lab_step() -> float:
	return float(lab().get("pas", 1.0))


## Borne d'une modification dans le labo courant ; sans borne : celle du moteur (au-delà de l'espèce).
func lab_bound() -> float:
	return float(lab().get("borne", _probe.heredity_edit_max_sigma()))


## Modifications encore permises cette semaine.
func edits_left() -> int:
	return maxi(0, int(lab().get("par_semaine", 1)) - int(modifs.get(str(week()), 0)))


static func _count_text(n: int, one: String, many: String) -> String:
	return "une %s" % one if n == 1 else "%d %s" % [n, many]


## Ce qu'il faut avoir fait pour passer au labo suivant : [{texte, fait (bool), compte ("1 / 2" ou "")}].
func lab_goals(i: int = -1) -> Array:
	var out: Array = []
	var pp: Variant = lab(i).get("pour_passer", [])
	if pp is Dictionary:
		pp = (pp as Dictionary).get(voie, (pp as Dictionary).values()[0] if not (pp as Dictionary).is_empty() else [])
	for g: Dictionary in pp:
		var have: int = _goal_count(g)
		var need: int = int(g.get("n", 1))
		var row: Dictionary = {"texte": String(g.get("texte", "")), "fait": have >= need, "compte": ("%d / %d" % [mini(have, need), need]) if need > 1 else ""}
		if have < need and String(g.get("type", "")) == "trait_marque":
			row["aide"] = marked_goal_hint(g)
		out.append(row)
	return out


## L'aide d'un objectif « trait_marque » : le seuil, et le couple de plantes étudiées de la même espèce dont le milieu
## (la variété qu'un croisement donne) est le plus marqué sur l'un des traits visés.
func marked_goal_hint(g: Dictionary) -> String:
	var seuil: float = float(g.get("seuil", 1.5))
	var axes: Array = g.get("axes", [])
	var head: String = "Une variété croisée vaut le milieu de ses deux parents : il faut un milieu à %s cran au moins (un cran : l'écart entre une plante ordinaire et une plante qu'on remarque dans le rang)." % _num1(seuil)
	var studied: Array = plants.filter(func(p: Dictionary) -> bool: return not bool(p.get("retiree", false)) and is_studied(int(p["id"])))
	var best: Dictionary = {}
	var axes_of: Dictionary = {}
	for p: Dictionary in studied:
		if not axes_of.has(String(p["espece"])):
			axes_of[String(p["espece"])] = heredity_axes(String(p["espece"]))
	for i: int in studied.size():
		for k: int in range(i + 1, studied.size()):
			var a: Dictionary = studied[i]
			var b: Dictionary = studied[k]
			if String(a["espece"]) != String(b["espece"]):
				continue
			var za: Dictionary = values_of(int(a["id"]))
			var zb: Dictionary = values_of(int(b["id"]))
			for ax: Dictionary in axes_of[String(a["espece"])]:
				var key: String = String(ax["id"])
				if not axes.is_empty() and not key in axes:
					continue
				var mid: float = 0.5 * (float(za.get(key, 0.0)) + float(zb.get(key, 0.0)))
				if best.is_empty() or absf(mid) > absf(float(best["mid"])):
					best = {"a": int(a["id"]), "b": int(b["id"]), "mid": mid, "mot": String(ax["plus"] if mid > 0.0 else ax["moins"]), "trait": String(ax["label"])}
	if best.is_empty():
		return head + " Étudie au labo des plantes qui portent ces traits : le carnet dira lesquelles croiser."
	# Arrondi vers le bas : « 1,5 » ne s'affiche que si le seuil est vraiment atteint.
	var pair: String = "Le meilleur couple parmi les plantes étudiées : %s et %s, %s au milieu à %s (trait « %s »)." % [plant_name(int(best["a"])), plant_name(int(best["b"])), String(best["mot"]), _num1(floorf(absf(float(best["mid"])) * 10.0) / 10.0), String(best["trait"])]
	if absf(float(best["mid"])) >= seuil:
		return head + " " + pair + " Croise-les quand elles ont fleuri."
	return head + " " + pair + " C'est encore trop peu : croise-les, sème la variété, étudie ses plantes et recroise les plus marquées."


func _goal_count(g: Dictionary) -> int:
	var origine: String = String(g.get("origine", ""))
	# « depuis_labo » : seul compte ce qui a été obtenu depuis l'ouverture du labo (l'acte III ne se coche pas d'avance).
	var since: int = labo_debut if bool(g.get("depuis_labo", false)) else -(1 << 30)
	match String(g.get("type", "")):
		"etudes":
			return etudes.size()
		"varietes":
			var esp: String = String(g.get("espece", ""))
			return varietes.filter(func(v: Dictionary) -> bool: return String(v.get("origine", "")) == origine and not bool(v.get("curiosite", false)) and (esp == "" or String(v.get("espece", "")) == esp) and int(v.get("j", 0)) >= since).size()
		"recoltes":
			var n: int = 0
			for p: Dictionary in plants:
				for a: Dictionary in p.get("actions", []):
					if String(a.get("a", "")) == "recolter" and int(a.get("j", 0)) >= labo_debut:
						n += 1
			return n
		"trouvailles":
			# Traits trouvés sur des plantes des lieux donnés ; au Parc, aussi les traits relevés sur les vieux
			# arbres, même déjà trouvés ailleurs (le carnet ne se bloque pas).
			var lieux: Array = g.get("lieux", [])
			var seen: Dictionary = {}
			var tr: Dictionary = genes.get("trouves", {})
			for k: String in tr.keys():
				var t: Dictionary = tr[k]
				var where: String = String(t.get("lieu", plant(int(t.get("plante", -1))).get("lieu", "")))
				if lieux.is_empty() or where in lieux:
					seen[k] = true
			if PARC in lieux:
				for k: String in parc_releves().keys():
					seen[k] = true
			return seen.size()
		"jalon":
			var id: String = String(g.get("id", ""))
			var jal: Dictionary = genes.get("jalons", {})
			return jal.keys().filter(func(k: String) -> bool: return (k == id or k.begins_with(id + ":")) and int((jal[k] as Dictionary).get("j", 0) if jal[k] is Dictionary else 0) >= since).size()
		"choix":
			return 1 if recit_choice(String(g.get("id", ""))) != "" else 0
		"demandes":
			var ou: String = String(g.get("ou", ""))
			var ids: Array = (cfg.get("demandes", []) as Array).filter(func(r: Dictionary) -> bool: return ou == "" or String(r.get("ou", "mairie")) == ou).map(func(r: Dictionary) -> String: return String(r["id"]))
			return done.keys().filter(func(k: String) -> bool: return k in ids).size()
		"ventes":
			return market_earnings_since(labo_debut)
		"inscriptions":
			# Les catégories d'une édition où Clairsève s'est inscrite (ou a été jugée), toutes années.
			var ed_id: String = String(g.get("edition", ""))
			var keys: Dictionary = {}
			for k: String in (_contest_data()["engages"] as Dictionary).keys() + (_contest_data()["inscrits"] as Dictionary).keys() + (_contest_data()["jury"] as Dictionary).keys():
				if ed_id == "" or k.get_slice(":", 1) == ed_id:
					if (_contest_data()["jury"] as Dictionary).has(k) and int(concours["jury"][k].get("choix", -2)) == -2:
						continue
					keys[k] = true
			return keys.size()
		"semis":
			return plants.filter(func(p: Dictionary) -> bool: return String(variety(String(p.get("variete", ""))).get("origine", "")) == origine).size()
		"trait_marque":
			var seuil: float = float(g.get("seuil", 1.5))
			return varietes.filter(func(v: Dictionary) -> bool:
				# Des graines gardées ne sont pas une variété obtenue : elles ne comptent pas.
				if (origine != "" and String(v.get("origine", "")) != origine) or bool(v.get("curiosite", false)) or String(v.get("origine", "")) == "graines" or int(v.get("j", 0)) < since:
					return false
				var axes: Array = g.get("axes", [])
				var z: Dictionary = v.get("z", {})
				for k: String in z.keys():
					if (axes.is_empty() or k in axes) and absf(float(z[k])) >= seuil:
						return true
				return false).size()
	return 0


## Tout est-il fait pour passer au labo suivant ?
func lab_ready() -> bool:
	if is_last_lab():
		return false
	for g: Dictionary in lab_goals():
		if not bool(g["fait"]):
			return false
	return true


## Le premier jour où le labo `i` peut s'ouvrir (« pas_avant » : [an après annee_base, jour de l'année], la saison de
## son acte, docs/jeu/recit.md §4) ; 0 sans date.
func lab_open_day(i: int) -> int:
	var pa: Array = lab(i).get("pas_avant", []) if i >= 0 and i < labs().size() else []
	if pa.size() < 2:
		return 0
	return game_day(int(cfg.get("annee_base", 100)) + int(pa[0]), int(pa[1]))


## Le carnet est rempli mais le labo suivant attend sa saison : le jour où il s'ouvrira ; -1 sinon.
func lab_waiting_until() -> int:
	if not lab_ready():
		return -1
	var d: int = lab_open_day(labo + 1)
	return end_of_week_from(d) if day < d else -1


## La première fin de semaine à partir du jour `d` (le labo s'ouvre à une fin de semaine, pas au jour près).
func end_of_week_from(d: int) -> int:
	var n: int = int(cfg.get("jours_semaine", 7))
	return day + n * maxi(1, ceili(float(d - day) / float(n))) if d > day else day + n


## Le nom du labo suivant pour le carnet : quand son ouverture pose le choix B, les deux labos possibles.
func next_lab_label() -> String:
	var l: Dictionary = lab(labo + 1)
	if l.has("noms") and not voie_choisie and (l.get("noms") as Dictionary).size() > 1:
		return " ou ".join((l["noms"] as Dictionary).values().map(func(x: Variant) -> String: return _lower_first(String(x)))) + " (selon la lettre que vous choisirez)"
	return _lower_first(lab_name(labo + 1))


## En fin de semaine : si tout est fait (et que la saison du labo suivant est venue), on passe au labo suivant.
## Renvoie le message du journal, ou "".
func _check_lab() -> String:
	if not lab_ready() or day < lab_open_day(labo + 1):
		return ""
	labo += 1
	labo_debut = day
	if choice_pending():
		return "%s : %s" % [date_text(), String((lab()["choix"] as Dictionary).get("journal", ""))]
	return _lab_open_text()


func _lab_open_text() -> String:
	var nom: String = lab_name()
	return "%s : %s ouvre ses portes. %s" % [date_text(), nom.substr(0, 1).to_lower() + nom.substr(1), String(lab().get("apporte", ""))]


## Le choix B attend-il sa réponse (le labo courant pose un choix de voie, pas encore fait) ?
func choice_pending() -> bool:
	return lab().has("choix") and not voie_choisie


## Le choix du labo courant : {avant, options, note} ; {} s'il n'y en a pas.
func lab_choice() -> Dictionary:
	return lab().get("choix", {})


## Répondre au choix B : la voie donne son nom, sa planche et sa scène au labo. Écrit l'ouverture au journal.
func choose_voie(v: String) -> String:
	if not choice_pending():
		return "Il n'y a pas de choix à faire."
	if not (lab_choice().get("options", []) as Array).any(func(o: Dictionary) -> bool: return String(o["voie"]) == v):
		return "Cette voie n'existe pas."
	voie = v
	voie_choisie = true
	journal.append(_lab_open_text())
	for o: Dictionary in lab_choice().get("options", []):
		if String(o["voie"]) == v:
			apply_gains(o.get("gains", {}))
	return ""


## La planche peinte du labo courant (« planche », ou « planches » par voie) ; "" : celle de l'atelier.
## Le nom de l'acte d'un labo (« Acte I » au premier labo…) ; pour l'acte en cours, « Grande Finale » quand elle est
## ouverte, « Saisons libres » quand elle est jugée.
func act_title(i: int = -1) -> String:
	if i < 0 and not finale_result().is_empty():
		return "Saisons libres"
	if i < 0 and finale_open():
		return "Grande Finale"
	var k: int = labo if i < 0 else i
	var romans: Array = ["I", "II", "III", "IV", "V"]
	return "Acte %s" % (String(romans[k]) if k >= 0 and k < romans.size() else str(k + 1))


func lab_art(i: int = -1) -> String:
	var d: Dictionary = lab(i)
	if d.has("planches"):
		return String((d["planches"] as Dictionary).get(voie, ""))
	return String(d.get("planche", ""))


## Les lieux de la carte de Clairsève ouverts maintenant (selon le labo atteint et la voie du choix B).
func map_places() -> Array:
	return ((cfg.get("carte", {}) as Dictionary).get("lieux", []) as Array).filter(func(l: Dictionary) -> bool: return place_open(l))


func place_open(l: Dictionary) -> bool:
	var o: Dictionary = l.get("ouvre", {})
	if labo < int(o.get("labo", 0)):
		return false
	var v: String = String(o.get("voie", ""))
	return v == "" or (voie_choisie and voie == v)


func map_place(id: String) -> Dictionary:
	for l: Dictionary in (cfg.get("carte", {}) as Dictionary).get("lieux", []):
		if String(l["id"]) == id:
			return l
	return {}


## La scène de dialogue jouée à l'ouverture du labo `i` (« arrivee », par voie quand elle en dépend) : [{qui, texte}].
func lab_scene(i: int = -1) -> Array:
	var a: Variant = lab(i).get("arrivee", [])
	if a is Dictionary:
		var d: Dictionary = a
		a = d.get(voie, d.values()[0] if not d.is_empty() else [])
	return a as Array


## Ce que rapporte une réponse à un choix du récit (§6.17) : des sachets et des plants dans la grainothèque
## (« stock » : espèce -> nombre), des traits ouverts d'office dans l'arbre des gènes (« traits »). Écrit au journal.
func apply_gains(g: Dictionary) -> void:
	if g.is_empty():
		return
	for sp: String in (g.get("stock", {}) as Dictionary).keys():
		stock[sp] = int(stock.get(sp, 0)) + int(g["stock"][sp])
	_ensure_genes()
	for t: String in g.get("traits", []):
		if not is_open(t):
			(genes["ouverts"] as Array).append(t)
	journal.append("%s : %s" % [date_text(), gains_text(g)])


## « Vous recevez 3 sachets de tomate, 2 plants de fraisier et les traits Récolte et Sécheresse. »
func gains_text(g: Dictionary) -> String:
	var parts: Array = []
	for sp: String in (g.get("stock", {}) as Dictionary).keys():
		var n: int = int(g["stock"][sp])
		var kind: String = "sachet" if is_bed_species(sp) else "plant"
		parts.append("%d %s%s de %s" % [n, kind, "s" if n > 1 else "", _lower_first(ContestEdition.common_name(sp))])
	var tr: Array = (g.get("traits", []) as Array).map(func(t: String) -> String: return _axis_label_any(t))
	var txt: String = "Vous recevez " + _join_fr(parts) if not parts.is_empty() else ""
	if not tr.is_empty():
		txt += (", et " if txt != "" else "Vous ouvrez ") + ("le trait " if tr.size() == 1 else "les traits ") + _join_fr(tr)
	return txt + "."


static func _join_fr(items: Array) -> String:
	if items.size() <= 1:
		return "".join(items)
	return ", ".join(items.slice(0, items.size() - 1)) + " et " + String(items.back())


## Le nom d'un trait, quelle que soit l'espèce (le premier axe qui le porte).
func _axis_label_any(axis: String) -> String:
	for id: String in _probe.get_species_ids():
		for a: Dictionary in heredity_axes(id):
			if String(a["id"]) == axis:
				return String(a["label"])
	return axis


## Le responsable du labo (« hote », ou « hotes » par voie), qui accueille Line et Carl et leur demande quoi faire.
func lab_host(i: int = -1) -> String:
	var d: Dictionary = lab(i)
	if d.has("hotes"):
		return String((d["hotes"] as Dictionary).get(voie, "carl"))
	return String(d.get("hote", "carl"))


func lab_welcome(i: int = -1) -> String:
	var d: Dictionary = lab(i)
	if d.has("accueils"):
		return String((d["accueils"] as Dictionary).get(voie, ""))
	return String(d.get("accueil", ""))


## Une réplique du labo (partie.json, « labo_dialogue »), `%s` remplacé par `arg`.
func lab_line(k: String, arg: String = "") -> String:
	var t: String = String((cfg.get("labo_dialogue", {}) as Dictionary).get(k, ""))
	return t % arg if t.contains("%s") else t


## Qui parle dans une scène : nom, portrait, côté ; « narration » ou inconnu : sans nom ni portrait.
func speaker(qui: String) -> Dictionary:
	return (cfg.get("personnages", {}) as Dictionary).get(qui, {"nom": "", "portrait": "", "cote": ""})


## Une partie d'avant les trois labos commence au labo où ses réussites la placent.
func _place_in_labs() -> void:
	labo = 0
	while lab_ready():
		labo += 1
	if varietes.any(func(v: Dictionary) -> bool: return String(v.get("origine", "")) == "edition"):
		labo = maxi(labo, mini(1, labs().size() - 1))


func axis_label(espece: String, axis: String) -> String:
	for a: Dictionary in heredity_axes(espece):
		if String(a["id"]) == axis:
			return String(a["label"])
	return axis


## D'où vient une variété, en une ligne.
func variety_origin(v: Dictionary) -> String:
	var par: Array = v.get("parents", [])
	if String(v.get("origine", "")) == "ancienne":
		return "graines récoltées sur %s, au Parc des Vieux Arbres" % _lower_first(String(old_tree(String(v.get("arbre", ""))).get("nom", "un vieil arbre")))
	if String(v.get("origine", "")) == "graines":
		return "graines gardées sur %s ; le pollen vient d'une plante quelconque du voisinage" % plant_name(int(v.get("mere", -1)))
	if String(v.get("origine", "croisement")) == "edition" and v.has("source"):
		var src: Dictionary = variety(String(v["source"]))
		return "sachet « %s » modifié : %s %s" % [String(src.get("nom", "?")), axis_label(String(v["espece"]), String(v.get("axe", ""))).to_lower(), "en plus" if float(v.get("sens", 1.0)) > 0.0 else "en moins"]
	if String(v.get("origine", "croisement")) == "edition" and not par.is_empty():
		# Parties d'avant les sachets : le génome d'une plante modifié.
		return "génome de %s modifié : %s %s" % [plant_name(int(par[0])), axis_label(String(v["espece"]), String(v.get("axe", ""))).to_lower(), "en plus" if float(v.get("sens", 1.0)) > 0.0 else "en moins"]
	if par.size() < 2:
		return "obtenue au labo"
	return "croisement de %s et %s" % [plant_name(int(par[0])), plant_name(int(par[1]))]


# -------------------------------------------- arbre des gènes ------------------------------------

## Valeurs par défaut de l'arbre des gènes (nouvelle partie, ou partie d'avant l'arbre) : les traits « ouverts »
## dès le début (data/heredity.ron) sont ouverts.
func _ensure_genes() -> void:
	for k: String in ["jalons", "trouves"]:
		if not genes.has(k) or not genes[k] is Dictionary:
			genes[k] = {}
	if not genes.has("points"):
		genes["points"] = 0
	if not genes.has("ouverts") or not genes["ouverts"] is Array or (genes["ouverts"] as Array).is_empty():
		genes["ouverts"] = []
		for a: Dictionary in _probe.get_all_heredity_axes():
			if bool(a["ouvert"]):
				(genes["ouverts"] as Array).append(String(a["id"]))
	if not genes.has("nouvelles") or not genes["nouvelles"] is Array:
		genes["nouvelles"] = []


func gene_points() -> int:
	return int(genes.get("points", 0))


func is_open(axis: String) -> bool:
	return axis in (genes.get("ouverts", []) as Array)


func is_found(axis: String) -> bool:
	return (genes.get("trouves", {}) as Dictionary).has(axis)


func trait_price() -> int:
	return int((cfg.get("genes", {}) as Dictionary).get("prix_trait", 2))


## Tous les traits de la table (quelle que soit l'espèce) : [{id, label, rameau, ouvert}].
func all_traits() -> Array:
	return _probe.get_all_heredity_axes()


## Une réussite : comptée une seule fois (par héros si le jalon est « par_heros »), elle rapporte des points de
## gènes. `sub` distingue les jalons répétables par nature (une demande : son id).
func _award(kind: String, hero: String, detail: String, sub: String = "") -> void:
	var def: Dictionary = ((cfg.get("genes", {}) as Dictionary).get("jalons", {}) as Dictionary).get(kind, {})
	if def.is_empty():
		return
	var id: String = kind
	if sub != "":
		id += ":" + sub
	elif bool(def.get("par_heros", false)):
		id += ":" + hero
	var jal: Dictionary = genes["jalons"]
	if jal.has(id):
		return
	var pts: int = int(def.get("points", 1))
	jal[id] = {"j": day, "heros": hero, "texte": String(def.get("texte", kind)), "detail": detail, "points": pts}
	genes["points"] = gene_points() + pts
	(genes["nouvelles"] as Array).append("Réussite (%s) : %s, %s · +%d point%s de gènes" % [hero, String(def.get("texte", kind)), detail, pts, "s" if pts > 1 else ""])


## Les annonces de l'arbre des gènes depuis la dernière fois (réussites, trouvailles), puis vidées.
func _take_gene_news() -> Array:
	var out: Array = (genes.get("nouvelles", []) as Array).duplicate()
	genes["nouvelles"] = []
	return out


## Une étude peut révéler un trait pas encore trouvé : la plante le porte de façon marquée.
func _discover(id: int) -> void:
	var p: Dictionary = plant(id)
	_discover_in(String(p["espece"]), values_of(id), plant_name(id), place_hero(String(p["lieu"])), {"plante": id, "lieu": String(p["lieu"])})


func trouvaille_seuil() -> float:
	return float((cfg.get("genes", {}) as Dictionary).get("seuil_trouvaille", 1.0))


## Le cœur d'une trouvaille : `ref` dit où le trait a été trouvé ({plante, lieu} ou {arbre, lieu}).
func _discover_in(espece: String, z: Dictionary, nom: String, hero: String, ref: Dictionary) -> void:
	var seuil: float = trouvaille_seuil()
	for a: Dictionary in heredity_axes(espece):
		var k: String = String(a["id"])
		if is_open(k) or is_found(k):
			continue
		var v: float = float(z.get(k, 0.0))
		if absf(v) >= seuil:
			var rec: Dictionary = ref.duplicate()
			rec.merge({"nom": nom, "j": day, "valeur": v}, true)
			(genes["trouves"] as Dictionary)[k] = rec
			# Le mot du sens trouvé d'abord (« plus étalé »), puis le trait qui le porte : un « port colonnaire » trouvé
			# en moins est un port plus étalé.
			(genes["nouvelles"] as Array).append("Trouvaille : %s se distingue nettement de l'espèce, %s (trait « %s »). Ouvre ce trait dans l'arbre des gènes pour pouvoir le modifier dans l'éditeur de génome." % [nom, String(a["plus"] if v > 0.0 else a["moins"]), String(a["label"])])
			_award("premiere_trouvaille", hero, String(a["label"]).to_lower())


## Une plante d'une variété du labo qui dépasse ses parents (les deux, pour un croisement) sur un trait ouvert.
func _check_better_than_parents(id: int) -> void:
	var p: Dictionary = plant(id)
	var v: Dictionary = variety(String(p.get("variete", "")))
	if v.is_empty():
		return
	var par: Array = v.get("parents", [])
	if par.is_empty() and not v.has("z_parent"):
		return  # graines anciennes : pas de parents au labo
	var z: Dictionary = values_of(id)
	for a: Dictionary in heredity_axes(String(p["espece"])):
		var k: String = String(a["id"])
		if not is_open(k):
			continue
		var best: float = -INF
		for q: Variant in par:
			best = maxf(best, float(values_of(int(q)).get(k, 0.0)))
		if par.is_empty():
			best = float((v["z_parent"] as Dictionary).get(k, 0.0))  # un sachet modifié : comparé au sachet de départ
		if float(z.get(k, 0.0)) > best + 0.25:
			_award("variete_superieure", place_hero(String(p["lieu"])), "%s (%s)" % [plant_name(id), String(a["label"]).to_lower()])
			return


## Ouvrir un trait trouvé, contre des points de gènes. Renvoie "" ou la raison du refus.
func open_trait(axis: String) -> String:
	if is_open(axis):
		return "Ce trait est déjà ouvert."
	if not is_found(axis):
		return "Trouve d'abord une plante qui porte ce trait : étudie des plantes au laboratoire."
	if not bool(lab().get("ouvrir_traits", true)):
		return "%s ne fait qu'étudier et croiser : les traits trouvés s'ouvriront au labo suivant." % lab_name()
	if gene_points() < trait_price():
		return "Il faut %d points de gènes." % trait_price()
	genes["points"] = gene_points() - trait_price()
	(genes["ouverts"] as Array).append(axis)
	journal.append("%s : le trait « %s » s'ouvre dans l'arbre des gènes." % [date_text(), trait_label(axis).to_lower()])
	return ""


func trait_label(axis: String) -> String:
	for a: Dictionary in all_traits():
		if String(a["id"]) == axis:
			return String(a["label"])
	return axis


## Ce que serait une plante de cette espèce avec ces valeurs génétiques (aperçu visuel du labo, lu dans le moteur).
## Distance à l'espèce (§6.14) : {distance (0 = la moyenne de l'espèce, 1 = sa borne), curiosite (au-delà : une
## curiosité de laboratoire, non viable dans le jeu)}, calculée par le moteur.
func distance(espece: String, z: Dictionary) -> Dictionary:
	_probe.set_species(species_index(espece))
	return _probe.heredity_distance(z)


func trait_preview(espece: String, z: Dictionary) -> Dictionary:
	_probe.set_species(species_index(espece))
	return _probe.heredity_preview(z)


# ------------------------------------------ le Parc des Vieux Arbres -----------------------------
# Des arbres fixes (partie.json, `parc`) : ni plantés ni arrachés, et pas simulés (le moteur ne fait pousser que les
# plantes de Line et de Carl). On les étudie (une trouvaille possible) et on récolte leurs graines, qui donnent une
# variété ancienne dans la grainothèque.

const PARC: String = "parc"


func parc_cfg() -> Dictionary:
	return cfg.get("parc", {})


func old_trees() -> Array:
	return parc_cfg().get("arbres", [])


func old_tree(id: String) -> Dictionary:
	for a: Dictionary in old_trees():
		if String(a["id"]) == id:
			return a
	return {}


func parc_hero() -> String:
	return String(parc_cfg().get("heros", "Carl"))


## Valeurs génétiques d'un vieil arbre : tirées comme une graine de la grainothèque (graine fixe), puis ses traits
## marqués (« marques »), réglés en données. Toujours les mêmes pour les mêmes données.
func old_tree_values(id: String) -> Dictionary:
	if _parc_z.has(id):
		return _parc_z[id]
	var a: Dictionary = old_tree(id)
	if a.is_empty():
		return {}
	var z: Dictionary = draw_values(String(a["espece"]), "", int(a.get("graine", 1)))
	var axes: Array = heredity_axes(String(a["espece"])).map(func(x: Dictionary) -> String: return String(x["id"]))
	var m: Dictionary = a.get("marques", {})
	for k: String in m.keys():
		if k in axes:
			z[k] = float(m[k])
	_parc_z[id] = z
	return z


## Âge d'un vieil arbre aujourd'hui : son âge au début de la partie, plus les années passées.
func old_tree_age(id: String) -> int:
	return int(old_tree(id).get("age", 0)) + year_of(day) - year_of(0)


func old_tree_studied(id: String) -> bool:
	return etudes.has("parc:" + id)


## Les traits relevés au Parc : {axe: {arbre, j}} (traits rares et marqués, sur un vieil arbre étudié).
func parc_releves() -> Dictionary:
	return parc.get("releves", {})


## Les traits fermés au départ (à trouver), quelle que soit l'espèce.
func _rare_axes() -> Array:
	return _probe.get_all_heredity_axes().filter(func(a: Dictionary) -> bool: return not bool(a["ouvert"])).map(func(a: Dictionary) -> String: return String(a["id"]))


## Les traits rares que porte un vieil arbre (marqués, fermés au départ) : [axe].
func old_tree_rare(id: String) -> Array:
	var a: Dictionary = old_tree(id)
	if a.is_empty():
		return []
	var z: Dictionary = old_tree_values(id)
	var rare: Array = _rare_axes()
	var out: Array = []
	for ax: Dictionary in heredity_axes(String(a["espece"])):
		var k: String = String(ax["id"])
		if k in rare and absf(float(z.get(k, 0.0))) >= trouvaille_seuil():
			out.append(k)
	return out


## Étudier un vieil arbre : comme une étude au labo (du temps de Carl, une trouvaille possible) ; ses traits rares
## sont relevés au Parc. Renvoie "" ou la raison du refus.
func study_old(id: String) -> String:
	var a: Dictionary = old_tree(id)
	if a.is_empty():
		return "Arbre introuvable."
	if old_tree_studied(id):
		return "Déjà étudié."
	var hero: String = parc_hero()
	if time_left(hero) < cost("etudier"):
		return "%s n'a plus le temps cette semaine." % hero
	used[hero] = int(used.get(hero, 0)) + cost("etudier")
	etudes["parc:" + id] = day
	var nom: String = String(a["nom"])
	journal.append("%s : %s étudie %s au Parc des Vieux Arbres." % [date_text(), hero, _lower_first(nom)])
	_award("premiere_etude", hero, _lower_first(nom))
	_discover_in(String(a["espece"]), old_tree_values(id), nom, hero, {"arbre": id, "lieu": PARC})
	if not parc.has("releves"):
		parc["releves"] = {}
	for k: String in old_tree_rare(id):
		if not (parc["releves"] as Dictionary).has(k):
			(parc["releves"] as Dictionary)[k] = {"arbre": id, "j": day}
	for m: String in _take_gene_news():
		journal.append(m)
	return ""


## La variété ancienne d'un vieil arbre ({} tant qu'on n'a pas récolté ses graines).
func old_variety(id: String) -> Dictionary:
	for v: Dictionary in varietes:
		if String(v.get("origine", "")) == "ancienne" and String(v.get("arbre", "")) == id:
			return v
	return {}


## Pourquoi on ne peut pas récolter les graines de ce vieil arbre ("" si on peut).
func harvest_old_problem(id: String) -> String:
	if old_tree(id).is_empty():
		return "Arbre introuvable."
	if not old_tree_studied(id):
		return "Étudie d'abord cet arbre : on ne récolte que les graines d'un arbre qu'on connaît."
	if not old_tree_seeds_ripe(id):
		var w: Array = old_tree(id)["graines_mures"]
		return "Ses graines ne sont pas mûres : on les récolte du %s au %s." % [ContestEdition.date_text(int(w[0])), ContestEdition.date_text(int(w[1]))]
	if int((parc.get("recoltes", {}) as Dictionary).get(id, -1)) == year_of(day):
		return "Graines déjà récoltées cette année sur cet arbre : reviens l'an prochain."
	if time_left(parc_hero()) < cost("graines_anciennes"):
		return "%s n'a plus le temps cette semaine." % parc_hero()
	return ""


## Les graines de ce vieil arbre sont-elles mûres aujourd'hui (« graines_mures », un intervalle de jours de l'année qui
## peut passer le 1er janvier) ? Vrai sans saison donnée.
func old_tree_seeds_ripe(id: String) -> bool:
	var w: Array = old_tree(id).get("graines_mures", [])
	if w.size() < 2:
		return true
	var d: int = doy()
	var a: int = int(w[0])
	var b: int = int(w[1])
	return (d >= a and d <= b) if a <= b else (d >= a or d <= b)


## Récolter des graines anciennes : des sachets de la variété ancienne de l'arbre dans la grainothèque (la variété
## naît à la première récolte). Pollinisation libre : la variété vaut la moitié des valeurs de l'arbre, le père
## étant un arbre quelconque (la moyenne de l'espèce). Renvoie "" ou la raison du refus.
func harvest_old(id: String) -> String:
	var why: String = harvest_old_problem(id)
	if why != "":
		return why
	var a: Dictionary = old_tree(id)
	var hero: String = parc_hero()
	used[hero] = int(used.get(hero, 0)) + cost("graines_anciennes")
	if not parc.has("recoltes"):
		parc["recoltes"] = {}
	(parc["recoltes"] as Dictionary)[id] = year_of(day)
	var espece: String = String(a["espece"])
	var v: Dictionary = old_variety(id)
	if v.is_empty():
		var half: Dictionary = {}
		var z: Dictionary = old_tree_values(id)
		for k: String in z.keys():
			half[k] = 0.5 * float(z[k])
		v = {"id": varietes.size() + 1, "espece": espece, "nom": String(a.get("variete", a["nom"])), "z": half, "parents": [], "j": day, "origine": "ancienne", "arbre": id}
		varietes.append(v)
	var key: String = "%s@%d" % [espece, int(v["id"])]
	var n: int = int(parc_cfg().get("sachets", 2))
	stock[key] = int(stock.get(key, 0)) + n
	journal.append("%s : %s récolte des graines sur %s : %d sachets de la variété ancienne %s rejoignent la grainothèque." % [date_text(), hero, _lower_first(String(a["nom"])), n, String(v["nom"])])
	return ""


static func _lower_first(t: String) -> String:
	return t.substr(0, 1).to_lower() + t.substr(1) if t != "" else t


# ---------------------------------------------- simulateur ---------------------------------------

## Projette une plante jusqu'au jour `target` de la partie sous `n` météos futures possibles (même passé).
## `entry` (une catégorie de contest_entries) : la note du jury de cette catégorie (thèmes de l'année).
func forecast(id: int, target: int, n: int = 8, entry: Dictionary = {}) -> Dictionary:
	var p: Dictionary = plant(id)
	var sim: TreeSim = sims.get(id)
	if sim == null or target <= day:
		return {"texte": "", "mesures": []}
	var harvested: int = bed_harvested_on(id)
	if harvested >= 0:
		return {"texte": "Planche récoltée le %s : il n'y pousse plus rien. Semez-la de nouveau pour projeter." % date_text(harvested), "mesures": []}
	var kind: String = ContestJury.KIND_GARDEN if bool(p["lit"]) else ContestJury.KIND_BLOOM
	var cat: Dictionary = entry.get("categorie", {})
	var themed: bool = cat.has("critere")
	var ms: Array = []
	var forks: Array = []
	for k: int in n:
		var f: TreeSim = sim.fork_weather(FORECAST_SEED_BASE + k * 7919 + day)
		f.advance_days(float(target - day))
		ms.append(contest_measure(cat, f) if themed else ContestJury.measure(kind, f))
		forks.append(f)
	# L'avenir « médian » : la projection dont la note est au milieu des autres (pour la montrer).
	var order: Array = range(n)
	order.sort_custom(func(a: int, b: int) -> bool: return float(ms[a]["raw"]) < float(ms[b]["raw"]))
	var txt: String
	if themed:
		txt = "Sur %d années simulées, le %s (%s) : au pire %s, au milieu %s, au mieux %s." % [n, date_text(target), String(cat["critere"]["titre"]).to_lower(), String(ms[order[0]]["resume"]), String(ms[order[n / 2]]["resume"]), String(ms[order[n - 1]]["resume"])]
	else:
		var organ: String = String(sim.get_produce_traits().get("organ", "fruit")) if bool(p["lit"]) else "fruit"
		txt = ContestEdition.forecast_text(kind, ms, organ).replace("le jour du jury", "le " + date_text(target))
	return {"texte": txt, "mesures": ms, "median": forks[order[n / 2]] if n > 0 else null}


## Le jour où une planche a été récoltée en entier (légume-feuille, haricot), s'il n'y pousse plus rien ; -1 sinon.
func bed_harvested_on(id: int) -> int:
	var p: Dictionary = plant(id)
	var sim: TreeSim = sims.get(id)
	if sim == null or not bool(p.get("lit", false)) or sim.get_height_m() > 0.0 or sim.get_bed_produce().size() > 0:
		return -1
	var last: int = -1
	for a: Dictionary in p.get("actions", []):
		if String(a.get("a", "")) == "recolter":
			last = int(a.get("j", -1))
	return last


## Une copie de la plante pour la vue 3D : même passé, même avenir que la partie, mais rien ne revient dans la partie.
func copy_for_view(id: int) -> TreeSim:
	var sim: TreeSim = sims.get(id)
	return null if sim == null else sim.fork_weather(weather)


# ----------------------------------------------- boutique ----------------------------------------
# Ce que les crédits achètent (docs/jeu/seed_master.md §6.16) : un sachet de graines ou un plant de pépinière d'une
# espèce que l'atelier a déjà eue ; un plant surprise (une espèce qu'il n'a jamais eue, tirée au hasard) ; la
# modification d'un génome, au labo (prix_modification). Prix : réglages de jeu (partie.json, « boutique »).

func shop() -> Dictionary:
	return cfg.get("boutique", {})


## Les espèces que l'atelier a déjà eues : celles de la grainothèque (même à zéro sachet) et celles plantées.
func discovered_species() -> Array:
	var seen: Dictionary = {}
	for k: String in stock.keys():
		seen[species_of(k)] = true
	for p: Dictionary in plants:
		seen[String(p["espece"])] = true
	var out: Array = seen.keys()
	out.sort()
	return out


## « graine » (une planche de potager, semée) ou « plant » (un pied de pépinière).
func shop_kind(espece: String) -> String:
	return "graine" if is_bed_species(espece) else "plant"


## Prix d'un sachet de graines ou d'un plant de pépinière de l'espèce.
func seed_price(espece: String) -> int:
	return int((shop().get("prix", {}) as Dictionary).get(shop_kind(species_of(espece)), 5))


func surprise_price() -> int:
	return int(shop().get("surprise", 15))


## Les espèces du moteur qu'un plant surprise peut donner : celles qu'un lieu de l'atelier accueille et que
## l'atelier n'a jamais eues.
func surprise_pool() -> Array:
	var cats: Dictionary = {}
	for l: Dictionary in (cfg.get("lieux", {}) as Dictionary).values():
		for c: String in l.get("categories", []):
			cats[c] = true
	var seen: Array = discovered_species()
	var out: Array = []
	for id: String in _probe.get_species_ids():
		if cats.has(category(id)) and not id in seen:
			out.append(id)
	out.sort()
	return out


## Acheter un sachet (ou un plant) d'une espèce déjà eue. Renvoie "" ou la raison du refus.
func buy_seed(espece: String) -> String:
	espece = species_of(espece)
	if not espece in discovered_species():
		return "L'atelier n'a jamais eu cette espèce : elle s'obtient en plant surprise."
	var price: int = seed_price(espece)
	if credits < price:
		return "Pas assez de crédits (il en faut %d)." % price
	credits -= price
	stock[espece] = int(stock.get(espece, 0)) + 1
	journal.append("%s : acheté %s de %s (%s)." % [date_text(), "un sachet" if shop_kind(espece) == "graine" else "un plant", _lower_first(ContestEdition.common_name(espece)), _credit_word(float(price))])
	return ""


## Acheter un plant surprise : une espèce que l'atelier n'a jamais eue, tirée au hasard (le tirage dépend de la
## partie, du jour et de ce qui a déjà été découvert). Renvoie {espece} ou {erreur}.
func buy_surprise() -> Dictionary:
	var pool: Array = surprise_pool()
	if pool.is_empty():
		return {"erreur": "L'atelier a déjà eu toutes les espèces."}
	var price: int = surprise_price()
	if credits < price:
		return {"erreur": "Pas assez de crédits (il en faut %d)." % price}
	var h: int = absi(hash([weather, day, pool.size(), "surprise"]))
	var espece: String = String(pool[h % pool.size()])
	credits -= price
	stock[espece] = int(stock.get(espece, 0)) + 1
	journal.append("%s : plant surprise (%s) : %s rejoint la grainothèque, une espèce que l'atelier n'avait jamais eue." % [date_text(), _credit_word(float(price)), ContestEdition.common_name(espece)])
	return {"espece": espece}


## Les achats spéciaux, pour les cartes du bilan, moins chers qu'ailleurs : [{id, titre, phrase, prix, icone,
## espece?, sachets?}].
## - « saison » : un sachet de graines de saison, l'espèce déjà eue dont la date de semis (moteur) est la plus proche
##   (aujourd'hui ou à venir), moins cher qu'à la grainothèque ;
## - « modifier » : un bon de modification, moins cher que la modification payée au labo (le sachet reste à fournir) ;
##   seulement avec un labo qui modifie les génomes ;
## - « surprise » : le plant surprise, qu'on n'achète qu'ici, tant qu'il reste des espèces à découvrir.
func shop_offers() -> Array:
	var out: Array = []
	var ss: Dictionary = season_seed()
	if not ss.is_empty():
		out.append({"id": "saison", "titre": "Graines de saison", "phrase": String(ss["phrase"]), "prix": special_price("saison"), "icone": "semer", "espece": String(ss["espece"])})
	if lab_has("modifier"):
		out.append({"id": "modifier", "titre": "Bon de modification", "phrase": "un génome, au labo", "prix": special_price("modifier"), "sachets": 1, "icone": "vigueur"})
	if not surprise_pool().is_empty():
		out.append({"id": "surprise", "titre": "Plant surprise", "phrase": "une espèce jamais vue", "prix": surprise_price(), "icone": "fleur"})
	return out


func special_price(id: String) -> int:
	return int((shop().get("special", {}) as Dictionary).get(id, 3))


## Jour de l'année (1..365) où le jardinier du moteur sème l'espèce, 0 pour un arbre ou un plant de pépinière.
func sowing_doy(espece: String) -> int:
	var i: int = species_index(species_of(espece))
	if i < 0:
		return 0
	_probe.set_species(i)
	_probe.reset(1)
	return int(_probe.get_produce_traits().get("sowing_doy", 0)) if _probe.is_bed() else 0


## Les graines de saison : parmi les espèces de planche déjà eues (découvrir une espèce, c'est le plant surprise), celle
## dont la date de semis du moteur est la plus proche : passée depuis moins de `saison_retard` jours (on sème encore),
## sinon la prochaine. {espece, jours (0 : à semer maintenant), phrase} ; {} s'il n'y en a aucune.
func season_seed() -> Dictionary:
	var cats: Dictionary = {}
	for l: Dictionary in (cfg.get("lieux", {}) as Dictionary).values():
		for c: String in l.get("categories", []):
			cats[c] = true
	var late: int = int(shop().get("saison_retard", 21))
	var best: String = ""
	var wait: int = 0
	var today: int = doy() + 1  # jour de l'année, compté à partir de 1 comme dans le moteur
	for sp: String in discovered_species():
		if not cats.has(category(sp)):
			continue
		var d: int = sowing_doy(sp)
		if d <= 0:
			continue
		var w: int = posmod(d - today, DAYS_PER_YEAR)
		if w > DAYS_PER_YEAR - late:
			w = 0  # la date est passée de peu : on sème encore
		if best == "" or w < wait:
			best = sp
			wait = w
	if best == "":
		return {}
	var nm: String = _lower_first(ContestEdition.common_name(best))
	var when: String = "à semer maintenant" if wait < int(cfg.get("jours_semaine", 7)) else "à semer le %s" % ContestEdition.date_text(posmod(doy() + wait, DAYS_PER_YEAR))
	return {"espece": best, "jours": wait, "phrase": "%s, %s" % [nm, when]}


## Les bons de modification achetés au bilan et pas encore utilisés au labo.
var bons: int = 0
## Les envies d'Ali en cours : [{id, debut (jour), fin (jour)}] ; les recettes servies : [{envie, espece, nom, j}] ;
## l'Auberge déjà visitée (Ali s'est présenté).
var envies: Array = []
var recettes: Array = []
var auberge_vue: bool = false


## Acheter au bilan : les graines de saison (un sachet), un bon de modification, un plant surprise. Renvoie
## {espece?} ou {erreur}.
func buy_special(id: String) -> Dictionary:
	var offer: Dictionary = {}
	for o: Dictionary in shop_offers():
		if String(o["id"]) == id:
			offer = o
	if offer.is_empty():
		return {"erreur": "Cet achat n'est pas proposé."}
	if id == "surprise":
		return buy_surprise()
	var price: int = int(offer["prix"])
	if credits < price:
		return {"erreur": "Pas assez de crédits (il en faut %d)." % price}
	if id == "modifier":
		if bons >= int(shop().get("bons_max", 1)):
			return {"erreur": "Un bon attend déjà au labo."}
		credits -= price
		bons += 1
		journal.append("%s : acheté un bon de modification (%s), à utiliser au labo." % [date_text(), _credit_word(float(price))])
		return {}
	var es: String = String(offer["espece"])
	credits -= price
	stock[es] = int(stock.get(es, 0)) + 1
	journal.append("%s : acheté des graines de saison, un sachet de %s (%s)." % [date_text(), _lower_first(ContestEdition.common_name(es)), _credit_word(float(price))])
	return {"espece": es}


## Ce que coûte une modification au labo : 0 crédit avec un bon acheté au bilan, sinon prix_modification.
func edit_price() -> int:
	return 0 if bons > 0 else int(cfg.get("prix_modification", 20))


## Les sachets (et plants) de la grainothèque, en tout.
func seed_total() -> int:
	var n: int = 0
	for k: String in stock.keys():
		n += maxi(0, int(stock[k]))
	return n


## Un sachet qu'on peut modifier au labo (gardé ou d'une variété, connu, en stock) ?
func has_editable_seed() -> bool:
	for k: String in stock.keys():
		var v: Dictionary = variety(k)
		if int(stock[k]) > 0 and not v.is_empty() and not bool(v.get("curiosite", false)) and seed_known(k):
			return true
	return false


# ------------------------------------------------ auberge ----------------------------------------
# Les envies d'Ali Mentaire (partie.json, « auberge ») : une envie se décrit par des critères (couleur de la fleur,
# partie qui se mange) ; elle est servie quand une plante de l'atelier qui y répond est en fleur au moment où Ali
# passe, à la fin d'une semaine. Rien à récolter. Données de chaque espèce : la table « comestibles ».

func auberge() -> Dictionary:
	return cfg.get("auberge", {})


func envie_def(id: String) -> Dictionary:
	for e: Dictionary in auberge().get("envies", []):
		if String(e["id"]) == id:
			return e
	return {}


## Les espèces qui répondent à une envie (couleur de fleur, partie comestible, catégorie), parmi celles qu'un lieu
## de l'atelier accueille.
func envie_species(id: String) -> Array:
	var e: Dictionary = envie_def(id)
	var cats: Dictionary = {}
	for l: Dictionary in (cfg.get("lieux", {}) as Dictionary).values():
		for c: String in l.get("categories", []):
			cats[c] = true
	var out: Array = []
	var com: Dictionary = auberge().get("comestibles", {})
	for sp: String in com.keys():
		var c: Dictionary = com[sp]
		if species_index(sp) < 0 or not cats.has(category(sp)):
			continue
		if not String(c.get("fleur", "")) in (e.get("couleurs", []) as Array):
			continue
		if not String(e.get("partie", "")) in (c.get("parties", []) as Array):
			continue
		if bool(e.get("arbre", false)) and (is_bed_species(sp) or not category(sp) in ["Fruitiers", "Feuillus"]):
			continue  # « un arbre fruitier en fleur » : un arbre du verger, pas une planche ni un fraisier
		out.append(sp)
	out.sort()
	return out


## Ce que dit une envie sur ses espèces : celles que l'atelier connaît déjà, et combien restent à découvrir.
func envie_hint(id: String) -> Dictionary:
	var all: Array = envie_species(id)
	var seen: Array = discovered_species()
	var known: Array = all.filter(func(sp: String) -> bool: return sp in seen)
	return {"connues": known, "inconnues": all.size() - known.size(), "a_decouvrir": all.filter(func(sp: String) -> bool: return not sp in seen)}


## Ali se présente : ses premières envies.
func open_auberge() -> void:
	if auberge_vue:
		return
	auberge_vue = true
	_fill_envies()
	journal.append("%s : Ali Mentaire, le cuisinier de l'Auberge, cherche des plantes en fleur pour ses assiettes." % date_text())


## Complète les envies jusqu'à envies_max : tirées parmi celles qui ne sont pas en cours (le tirage dépend de la
## partie et du jour) ; une envie déjà servie peut revenir, avec une autre espèce.
func _fill_envies() -> void:
	var defs: Array = auberge().get("envies", [])
	var maxi_n: int = int(auberge().get("envies_max", 2))
	var guard: int = 0
	while envies.size() < maxi_n and guard < 20:
		guard += 1
		var cur: Array = envies.map(func(x: Dictionary) -> String: return String(x["id"]))
		# Une envie ne se tire qu'en sa saison (« saison » : [premier, dernier jour de l'année]) : pas d'arbre en fleur
		# demandé à l'automne.
		var d0: int = doy()
		var free: Array = defs.filter(func(e: Dictionary) -> bool:
			var sa: Array = e.get("saison", [])
			var in_season: bool = sa.size() < 2 or (d0 >= int(sa[0]) and d0 <= int(sa[1]))
			return in_season and not String(e["id"]) in cur and not envie_species(String(e["id"])).is_empty())
		if free.is_empty():
			return
		var e: Dictionary = free[absi(hash([weather, day, envies.size(), recettes.size()])) % free.size()]
		envies.append({"id": String(e["id"]), "debut": day, "fin": day + int(auberge().get("fenetre", 16)) * int(cfg.get("jours_semaine", 7))})
		# Aucune plante connue de l'atelier n'y répond : Ali donne un sachet d'une espèce qui convient.
		var h: Dictionary = envie_hint(String(e["id"]))
		if (h["connues"] as Array).is_empty() and not (h["a_decouvrir"] as Array).is_empty():
			var sp: String = String((h["a_decouvrir"] as Array)[0])
			stock[sp] = int(stock.get(sp, 0)) + 1
			journal.append("%s : Ali Mentaire laisse un %s de %s à la grainothèque, pour %s." % [date_text(), "sachet" if is_bed_species(sp) else "plant", _lower_first(ContestEdition.common_name(sp)), String(e["texte"])])


## Une plante de l'atelier en fleur aujourd'hui : une planche en floraison, un arbre ou une vivace fleuri.
func in_flower(id: int) -> bool:
	var sim: TreeSim = sims.get(id)
	if sim == null:
		return false
	if sim.is_bed():
		return bool(sim.get_bed_info().get("flowering", false))
	return sim.get_flower_density() >= 0.05


## Ali passe à la fin de la semaine : chaque envie servie par une plante en fleur rapporte crédits, réputation et
## une recette ; une envie dont la fenêtre est passée s'en va. Renvoie les lignes du bilan.
func _check_envies() -> Array:
	var out: Array = []
	if not auberge_vue:
		return out
	var keep: Array = []
	for x: Dictionary in envies:
		var e: Dictionary = envie_def(String(x["id"]))
		var ok: Array = envie_species(String(x["id"]))
		var served: int = -1
		for p: Dictionary in live_plants():
			if String(p["espece"]) in ok and in_flower(int(p["id"])):
				served = int(p["id"])
				break
		if served >= 0:
			var sp: String = String(plant(served)["espece"])
			var nom: String = String(e.get("recette", "%s")) % _lower_first(ContestEdition.common_name(sp))
			credits += int(e.get("credits", 0))
			reputation += int(e.get("reputation", 0))
			recettes.append({"envie": String(x["id"]), "espece": sp, "nom": nom, "j": day})
			var line: String = "Ali est passé prendre %s : %s (+%d crédits, +%d réputation). Nouvelle recette : %s." % [String(e["texte"]), plant_name(served), int(e.get("credits", 0)), int(e.get("reputation", 0)), nom]
			out.append(line)
		elif day > int(x["fin"]):
			out.append("Ali n'a pas eu %s à temps. Il a une autre envie." % String(e["texte"]))
		else:
			keep.append(x)
	envies = keep
	_fill_envies()
	return out


# ------------------------------------------------ marché -----------------------------------------
# Le Marché de Clairsève (partie.json, « marche ») : chaque fin de semaine, Line et Carl cueillent ce qui est mûr
# sur les plantes des espèces que le Marché achète, et le vendent, espèce par espèce. Le nombre de fruits vient du
# moteur : les fruits cueillis d'un lit de potager, la récolte entière d'un légume-feuille ou d'un haricot quand
# elle est prête, la charge de fruits mûrs d'un arbre (une fois par an). Courgettes et laitues se vendent à la
# pièce (prix × calibre de la lignée), le reste au kilo (nombre × masse d'un fruit de la lignée × prix du kilo).
# Prix, masses, calibres bornés, fruits au m² de couronne : réglages de jeu, pas des faits.

func market() -> Dictionary:
	return cfg.get("marche", {})


## Ce que le Marché achète d'une espèce : {unite, prix, nom, pluriel, masse_g?, fruits_m2?}, ou {} s'il ne l'achète pas.
func _market_entry(espece: String) -> Dictionary:
	return (market().get("prix", {}) as Dictionary).get(species_of(espece), {})


## Le Marché achète-t-il les fruits (ou la récolte) de cette espèce ?
func market_buys(espece: String) -> bool:
	return not _market_entry(espece).is_empty()


## Vendue au kilo (true) ou à la pièce (false) ?
func market_by_kg(espece: String) -> bool:
	return String(_market_entry(espece).get("unite", "piece")) == "kg"


## Le prix de base de l'espèce : crédits le kilo, ou crédits la pièce.
func market_base_price(espece: String) -> float:
	return float(_market_entry(espece).get("prix", 0.0))


## Le nom de l'espèce au Marché (« Tomates »).
func market_name(espece: String) -> String:
	return String(_market_entry(espece).get("nom", ContestEdition.common_name(species_of(espece))))


## Le nom au pluriel, en minuscules (« tomates »).
func market_plural(espece: String) -> String:
	return String(_market_entry(espece).get("pluriel", market_name(espece).to_lower()))


## La masse d'un fruit de l'espèce, en grammes : celle des données de l'espèce, ou l'estimation du Marché.
func _species_fruit_g(espece: String, sim: TreeSim) -> float:
	var g: float = float(sim.heredity_preview({}).get("fruit_g", 0.0)) if sim != null else 0.0
	return g if g > 0.0 else float(_market_entry(espece).get("masse_g", 0.0))


## Le calibre d'une plante : la masse d'un fruit de sa lignée (génome) sur celle de l'espèce, bornée
## (marche.calibre_min / calibre_max). 1 quand l'espèce n'a pas de masse de fruit dans ses données.
func plant_calibre(id: int) -> float:
	var p: Dictionary = plant(id)
	var sim: TreeSim = sims.get(id)
	if p.is_empty() or sim == null:
		return 1.0
	var mean_g: float = float(sim.heredity_preview({}).get("fruit_g", 0.0))
	var own_g: float = float(sim.heredity_preview(p.get("z", {})).get("fruit_g", 0.0))
	if mean_g <= 0.0 or own_g <= 0.0:
		return 1.0
	return clampf(own_g / mean_g, float(market().get("calibre_min", 0.5)), float(market().get("calibre_max", 2.0)))


## Comment se vend une plante : {kg: bool, masse_g (un fruit de sa lignée), calibre, prix (le kilo, ou la pièce de
## sa lignée : prix de base × calibre)}.
func plant_sale(id: int) -> Dictionary:
	var sp: String = String(plant(id).get("espece", ""))
	var cal: float = plant_calibre(id)
	var kg: bool = market_by_kg(sp)
	var base: float = market_base_price(sp)
	return {"kg": kg, "masse_g": _species_fruit_g(sp, sims.get(id)) * cal, "calibre": cal, "prix": base if kg else base * cal}


## Ce qu'un arbre a de fruits mûrs à vendre aujourd'hui : charge de fruits (0..1) × maturité × surface de la
## couronne × fruits au m² (réglage de jeu de l'espèce).
func _tree_ripe_units(espece: String, sim: TreeSim) -> int:
	var fd: float = clampf(sim.get_fruit_density(), 0.0, 1.0)
	var mat: float = clampf((sim.get_fruit_ripeness() - 0.5) / 0.4, 0.0, 1.0)
	var r: float = sim.get_crown_radius_m()
	return floori(fd * mat * PI * r * r * float(_market_entry(espece).get("fruits_m2", 0.0)))


## Les plantes gardées pour un concours : celles qui concourront à un jury à venir ne sont pas cueillies (le jury
## compte les fruits mûrs).
func _kept_for_contest() -> Dictionary:
	var out: Dictionary = {}
	for e: Dictionary in contests_signed():
		# Une plante inscrite n'est gardée (pas cueillie, pas vendue) que dans les dernières semaines avant son jury.
		if int(e["jour"]) - day > keep_days():
			continue
		for id: Variant in contest_candidates(String(e["cle"]), e["categorie"]):
			out[int(id)] = true
	return out


## Combien de jours avant son jury une plante inscrite est gardée pour le concours (concours.garde_jours).
func keep_days() -> int:
	return int(contest_cfg().get("garde_jours", 28))


## Ce qu'une plante a de mûr à cueillir aujourd'hui (et la cueillette, si `pick`) : le nombre de fruits ou de pièces.
func _pick(p: Dictionary, sim: TreeSim, pick: bool) -> int:
	var sp: String = String(p["espece"])
	if not bool(p["lit"]):
		var sold: Dictionary = p.get("vendu", {})
		var y: String = str(year_of(day))
		var now: int = _tree_ripe_units(sp, sim)
		var n: int = maxi(0, now - int(sold.get(y, 0)))
		if pick and n > 0:
			sold[y] = now
			p["vendu"] = sold
		return n
	var b: Dictionary = sim.get_bed_info()
	if not b.has("species"):
		return 0
	var n2: int = 0
	if float(sim.heredity_preview({}).get("fruit_g", 0.0)) > 0.0:
		# Légume-fruit : on cueille les fruits mûrs, la plante continue.
		var before: float = float(b.get("fruits_m2", 0.0))
		if not pick:
			return 0
		sim.garden_action("harvest", 0.0)
		n2 = roundi((before - float(sim.get_bed_info().get("fruits_m2", 0.0))) * float(b.get("area_m2", 1.0)))
	else:
		# Légume-feuille, haricot : la récolte entière, quand toute la planche est prête.
		var pr: PackedFloat32Array = sim.get_bed_produce()
		var all: int = pr.size() / 13
		var ripe: int = 0
		var i: int = 0
		while i + 12 < pr.size():
			if pr[i + 5] >= ContestJury.RIPE_MATURITY:
				ripe += 1
			i += 13
		if all > 0 and (ripe == all or bool(b.get("ripe", false))):
			n2 = all
			if pick:
				sim.garden_action("harvest", 0.0)
	if pick and n2 > 0:
		(p["actions"] as Array).append({"j": day, "a": "recolter", "v": 0.0})
	return n2


## La cueillette et la vente de la fin de semaine, au jour courant. Une cueillette de potager entre dans le journal
## de la plante (elle est rejouée au chargement) ; un arbre garde ce qu'il a déjà vendu dans l'année. Renvoie
## la vente : {j, semaine, credits, especes: [{espece, nom, plants, n, kg (poids, 0 à la pièce), credits,
## plantes: [{id, nom, n, kg, prix, calibre, montant}]}], gardees: [{id, nom}]}.
func _sell_week() -> Dictionary:
	var kept: Dictionary = _kept_for_contest()
	var by: Dictionary = {}
	var order: Array = []
	var gardees: Array = []
	for p: Dictionary in live_plants():
		var id: int = int(p["id"])
		var sp: String = String(p["espece"])
		var sim: TreeSim = sims.get(id)
		if sim == null or not market_buys(sp):
			continue
		if kept.has(id):
			gardees.append({"id": id, "nom": plant_name(id)})
			continue
		var n: int = _pick(p, sim, true)
		if n <= 0:
			continue
		var ps: Dictionary = plant_sale(id)
		var w: float = float(n) * float(ps["masse_g"]) / 1000.0 if bool(ps["kg"]) else 0.0
		var amount: float = (w if bool(ps["kg"]) else float(n)) * float(ps["prix"])
		var key: String = species_of(sp)
		if not by.has(key):
			order.append(key)
			by[key] = {"espece": key, "nom": market_name(key), "pluriel": market_plural(key), "unite": "kg" if bool(ps["kg"]) else "piece", "plants": 0, "n": 0, "kg": 0.0, "montant": 0.0, "plantes": []}
		var row: Dictionary = by[key]
		row["plants"] = int(row["plants"]) + 1
		row["n"] = int(row["n"]) + n
		row["kg"] = float(row["kg"]) + w
		row["montant"] = float(row["montant"]) + amount
		(row["plantes"] as Array).append({"id": id, "nom": plant_name(id), "n": n, "kg": w, "masse_g": float(ps["masse_g"]), "prix": float(ps["prix"]), "calibre": float(ps["calibre"]), "montant": amount})
	var rows: Array = []
	var total: int = 0
	for k: String in order:
		var row2: Dictionary = by[k]
		row2["credits"] = roundi(float(row2["montant"]))
		total += int(row2["credits"])
		rows.append(row2)
	credits += total
	var v: Dictionary = {"j": day, "semaine": week() - 1, "credits": total, "especes": rows, "gardees": gardees}
	if not rows.is_empty():
		ventes.append(v)
	return v


## Une quantité vendue : « 14 courgettes », « 4,3 kg de tomates », « 300 g de fraises ».
func sale_quantity(row: Dictionary) -> String:
	if String(row.get("unite", "piece")) == "kg":
		return "%s de %s" % [weight_text(float(row["kg"])), String(row.get("pluriel", ""))]
	var n: int = int(row["n"])
	var sg: String = String(_market_entry(String(row["espece"])).get("singulier", String(row.get("pluriel", ""))))
	return "%d %s" % [n, String(row.get("pluriel", "")) if n > 1 else sg]


## Un poids : « 4,3 kg », « 300 g ».
static func weight_text(kg: float) -> String:
	if kg < 1.0:
		return "%d g" % maxi(10, roundi(kg * 100.0) * 10)
	return "%s kg" % _num1(kg)


static func _num1(x: float) -> String:
	var t: String = ("%.1f" % x).replace(".", ",")
	return t.trim_suffix(",0")


## Une vente en une ligne : « 14 courgettes, 4,3 kg de tomates : 42 crédits ».
func sale_text(v: Dictionary) -> String:
	var parts: Array = (v.get("especes", []) as Array).map(func(r: Dictionary) -> String: return sale_quantity(r))
	var cr: int = int(v.get("credits", 0))
	return "%s : %d crédit%s" % [", ".join(parts), cr, "s" if cr > 1 else ""]


## La dernière vente (celle de la semaine qui vient de finir), ou {}.
func last_sale() -> Dictionary:
	if ventes.is_empty():
		return {}
	var v: Dictionary = ventes[-1]
	return v if int(v.get("j", -1)) == day and v.has("especes") else {}


## Les crédits gagnés en vendant au Marché depuis le jour `g`.
func market_earnings_since(g: int) -> int:
	var n: int = 0
	for v: Dictionary in ventes:
		if int(v.get("j", 0)) >= g:
			n += int(v.get("credits", 0))
	return n


## Sur la fiche d'une plante : ce que le Marché paie ses fruits (« Ses tomates pèsent 117 g, 17 % de plus que
## celles de l'espèce : le Marché les achète 1 crédit le kilo. »), ou "" si le Marché ne l'achète pas.
func plant_sale_text(id: int) -> String:
	var sp: String = String(plant(id).get("espece", ""))
	if not market_buys(sp):
		return ""
	var ps: Dictionary = plant_sale(id)
	var cal: float = float(ps["calibre"])
	var diff: String = ""
	var pct: int = roundi(absf(cal - 1.0) * 100.0)
	if pct >= 1:
		diff = ", %d %% %s que celles de l'espèce" % [pct, "de plus" if cal > 1.0 else "de moins"]
	var pl: String = market_plural(sp)
	if bool(ps["kg"]):
		var cr: String = _credit_word(float(ps["prix"]))
		if cal != 1.0 or float(sim_fruit_g(id)) > 0.0:
			return "Ses %s pèsent %d g%s : le Marché les achète %s le kilo." % [pl, roundi(float(ps["masse_g"])), diff, cr]
		return "Le Marché achète ses %s %s le kilo." % [pl, cr]
	if pct >= 1:
		return "Ses %s sont %s%s : le Marché les paie %s pièce." % [pl, "plus grosses" if cal > 1.0 else "plus petites", diff.replace(", ", " (") + ")", _credit_word(float(ps["prix"]))]
	return "Le Marché paie ses %s %s pièce." % [pl, _credit_word(float(ps["prix"]))]


func sim_fruit_g(id: int) -> float:
	var sim: TreeSim = sims.get(id)
	return float(sim.heredity_preview({}).get("fruit_g", 0.0)) if sim != null else 0.0


## « 1 crédit », « 2,3 crédits ».
static func _credit_word(x: float) -> String:
	var t: String = _num1(x) if absf(x - roundf(x)) >= 0.05 else str(roundi(x))
	return "%s crédit%s" % [t, "s" if x >= 2.0 else ""]


func _request(id: String) -> Dictionary:
	for r: Dictionary in cfg.get("demandes", []):
		if String(r["id"]) == id:
			return r
	return {}


# ------------------------------------------------ prologue ---------------------------------------
# Les scènes du début d'une partie neuve (partie.json, « prologue ») : jouées une fois chacune, dans l'ordre.

## Scènes du récit déjà jouées : « prologue:<id> » -> true.
var vues: Dictionary = {}
## L'écran où l'on était en quittant (planche, plante du simulateur, édition de l'arène…), pour y revenir à la reprise.
var ecran: Dictionary = {}


## La prochaine scène du prologue à jouer ({id, acte, titre, planche, lignes}), {} s'il n'y en a plus.
func prologue_next() -> Dictionary:
	for sc: Dictionary in (cfg.get("prologue", {}) as Dictionary).get("scenes", []):
		if not bool(vues.get("prologue:" + String(sc["id"]), false)):
			return sc
	return {}


func prologue_seen(id: String) -> void:
	vues["prologue:" + id] = true


# ---------------------------------------------- encyclopédie ------------------------------------
# §6.19 : tout ce que le joueur ou la joueuse a rencontré (personnages, lieux, événements, plantes). Les entrées et
# leurs conditions sont dans partie.json (« encyclopedie ») ; les plantes sont les espèces que l'atelier a eues.

## Entrées déjà annoncées : id -> 0 (annoncée, pas encore lue) ou 1 (lue).
var encyclo: Dictionary = {}
## Lieux où Line et Carl sont déjà allés (planche de la carte ouverte au moins une fois).
var visites: Dictionary = {}

const ENCYCLO_RUBRIQUES: Array = [["personnages", "Personnages"], ["lieux", "Lieux"], ["evenements", "Événements"], ["plantes", "Plantes"], ["savoir", "Savoir-faire"]]


func encyclo_cfg() -> Dictionary:
	return cfg.get("encyclopedie", {})


func visit(lieu: String) -> void:
	visites[lieu] = true


## Une condition « quand » : labo atteint, voie, lieu visité, jury d'une édition passé, choix de voie fait,
## action déjà faite sur une plante (« action » : une liste, l'une d'elles suffit).
func encyclo_ok(q: Dictionary) -> bool:
	if q.has("action") and not did_action(q["action"]):
		return false
	if labo < int(q.get("labo", 0)):
		return false
	var v: String = String(q.get("voie", ""))
	if v != "" and not (voie_choisie and voie == v):
		return false
	if bool(q.get("voie_choisie", false)) and not voie_choisie:
		return false
	if q.has("visite") and not bool(visites.get(String(q["visite"]), false)):
		return false
	if q.has("jury"):
		var ed: String = String(q["jury"])
		if not (_contest_data()["jury"] as Dictionary).keys().any(func(k: String) -> bool: return k.split(":").size() > 1 and k.split(":")[1] == ed):
			return false
	return true


## Vrai si l'atelier a déjà fait l'une de ces actions sur une plante, même arrachée depuis.
func did_action(names: Array) -> bool:
	for p: Dictionary in plants:
		for a: Dictionary in p.get("actions", []):
			if String(a.get("a", "")) in names:
				return true
	return false


## Les entrées connues maintenant, rubrique par rubrique : [{id, rubrique, titre, sous_titre, texte, image, latin}].
## `light` : sans le texte des plantes (lu dans le moteur), pour savoir vite ce qui est nouveau.
func encyclo_entries(light: bool = false) -> Array:
	var ec: Dictionary = encyclo_cfg()
	var out: Array = []
	var pers: Dictionary = cfg.get("personnages", {})
	for e: Dictionary in ec.get("personnages", []):
		var pid: String = String(e["id"])
		if not pers.has(pid) or not encyclo_ok(e.get("quand", {})):
			continue
		out.append({"id": "perso:" + pid, "rubrique": "personnages", "titre": String(pers[pid].get("nom", pid)), "texte": String(e.get("texte", "")), "image": String(pers[pid].get("portrait", "")), "portrait": true})
	var lx: Dictionary = ec.get("lieux", {})
	for l: Dictionary in (cfg.get("carte", {}) as Dictionary).get("lieux", []):
		if not place_open(l) or l.has("a_venir"):
			continue
		# Un lieu de la carte entre dans l'encyclopédie à la première visite (l'Atelier, dès le début) : pas trente
		# entrées d'un coup à la première semaine.
		if String(l["id"]) != "atelier" and not bool(visites.get(String(l.get("planche", l["id"])), false)) and not encyclo.has("lieu:" + String(l["id"])):
			continue
		var extra: Dictionary = lx.get(String(l["id"]), {})
		var txt: String = String(l.get("phrase", ""))
		if extra.has("texte"):
			txt = String(extra["texte"]) + "\n\n" + txt
		out.append({"id": "lieu:" + String(l["id"]), "rubrique": "lieux", "titre": String(l["nom"]), "texte": txt, "image": String(extra.get("image", ""))})
	for lid: String in lx.keys():
		var extra2: Dictionary = lx[lid]
		if not extra2.has("nom") or not encyclo_ok(extra2.get("quand", {})):
			continue
		out.append({"id": "lieu:" + lid, "rubrique": "lieux", "titre": String(extra2["nom"]), "texte": String(extra2.get("texte", "")), "image": String(extra2.get("image", ""))})
	for e: Dictionary in ec.get("evenements", []):
		if not encyclo_ok(e.get("quand", {})):
			continue
		var tx: String = String(e.get("texte", ""))
		if e.has("textes"):
			tx = String((e["textes"] as Dictionary).get(voie, tx))
		out.append({"id": "evt:" + String(e["id"]), "rubrique": "evenements", "titre": String(e["titre"]), "texte": tx, "image": String(e.get("image", ""))})
	for ed: Dictionary in editions():
		if labo < int((ed.get("ouvre", {}) as Dictionary).get("labo", 0)) or not (edition_held(ed, year_of(day)) or edition_held(ed, year_of(day) + 1)):
			continue
		# La Grande Finale n'entre dans l'encyclopédie qu'à son ouverture, pas un an avant.
		if bool(ed.get("finale", false)) and not finale_open():
			continue
		var jours: Array = []
		for cat: Dictionary in edition_categories(ed, year_of(day)):
			if cat.has("jour_jury"):
				jours.append(ContestEdition.date_text(int(cat["jour_jury"])))
		var tx2: String = "Une édition du Grand Concours, à %s. Jours du jury : %s. On y inscrit ses plantes avant chaque jury ; Ève Aluation juge chaque catégorie (dans la catégorie tirée au sort : une famille de plantes et un critère) et classe les villes." % [String(ed.get("ville", "")) + ("" if String(ed.get("terrain", "")) in ["", String(ed.get("ville", ""))] else " (%s)" % String(ed["terrain"])), ", ".join(jours)]
		out.append({"id": "edition:" + String(ed["id"]), "rubrique": "evenements", "titre": String(ed["titre"]), "texte": tx2, "image": String(ed.get("planche", ""))})
	for e: Dictionary in ec.get("savoir", []):
		if not encyclo_ok(e.get("quand", {})):
			continue
		out.append({"id": "savoir:" + String(e["id"]), "rubrique": "savoir", "titre": String(e["titre"]), "texte": String(e.get("texte", "")), "image": String(e.get("image", ""))})
	var com: Dictionary = auberge().get("comestibles", {})
	# Une plante entre dans l'encyclopédie quand l'atelier l'a semée ou plantée, pas pour un sachet en réserve.
	var grown: Dictionary = {}
	for p: Dictionary in plants:
		grown[String(p["espece"])] = true
	for sp: String in discovered_species().filter(func(x: String) -> bool: return grown.has(x) or encyclo.has("plante:" + x)):
		if light:
			out.append({"id": "plante:" + sp, "rubrique": "plantes", "espece": sp, "titre": sp, "texte": "", "image": ""})
			continue
		var zones: Array = []
		var heros: Dictionary = {}
		for z: String in (cfg.get("lieux", {}) as Dictionary).keys():
			var lz: Dictionary = cfg["lieux"][z]
			if category(sp) in (lz.get("categories", []) as Array):
				zones.append(String(lz.get("titre", z)).to_lower())
				heros[String(lz.get("heros", ""))] = true
		var lines: Array = ["Catégorie : %s." % category(sp).to_lower()]
		if not zones.is_empty():
			lines.append("Se cultive dans %s, chez %s." % [_join_fr(zones), _join_fr(heros.keys())])
		if is_bed_species(sp) and sowing_doy(sp) > 0:
			lines.append("Se sème vers le %s." % ContestEdition.date_text(sowing_doy(sp)))
		if com.has(sp):
			lines.append("Comestible : %s. Peut servir une envie d'Ali Mentaire quand elle est en fleur." % _join_fr((com[sp] as Dictionary).get("parties", [])))
		var n: int = 0
		for k: String in stock.keys():
			if species_of(k) == sp:
				n += int(stock[k])
		var fr: Dictionary = (ec.get("fruitiers", {}) as Dictionary).get(sp, {})
		if fr.has("formes"):
			lines.append("Formes de taille : %s" % String(fr["formes"]))
		if fr.has("porte_greffes"):
			lines.append("Selon le porte-greffe : %s" % String(fr["porte_greffes"]))
		lines.append("À la grainothèque : aucun sachet ni plant pour l'instant." if n == 0 else "À la grainothèque : %d sachet%s ou plant%s." % [n, "s" if n > 1 else "", "s" if n > 1 else ""])
		out.append({"id": "plante:" + sp, "rubrique": "plantes", "titre": ContestEdition.common_name(sp), "latin": LatinNames.species_latin(sp), "texte": "\n".join(lines), "image": ""})
	return out


## Les entrées pas encore annoncées : elles sont marquées annoncées (non lues) et renvoyées, pour l'annonce à l'écran.
func encyclo_news() -> Array:
	var out: Array = []
	for e: Dictionary in encyclo_entries(true):
		if not encyclo.has(String(e["id"])):
			encyclo[String(e["id"])] = 0
			if e.has("espece"):
				e["titre"] = ContestEdition.common_name(String(e["espece"]))
			out.append(e)
	return out


func encyclo_read(id: String) -> void:
	if encyclo.has(id):
		encyclo[id] = 1


func encyclo_unread() -> int:
	return encyclo.values().filter(func(x: Variant) -> bool: return int(x) == 0).size()


# -------------------------------------------- sauvegarde -----------------------------------------

func to_dict() -> Dictionary:
	var d: Dictionary = {"version": 1, "weather": weather, "day": day, "credits": credits, "reputation": reputation, "used": used, "stock": stock, "plants": plants, "next_id": next_id, "done": done, "journal": journal, "serre_log": serre_log, "varietes": varietes, "etudes": etudes, "genes": genes, "labo": labo, "voie": voie, "voie_choisie": voie_choisie, "labo_debut": labo_debut, "modifs": modifs, "parc": parc, "bons": bons, "envies": envies, "recettes": recettes, "auberge_vue": auberge_vue, "encyclo": encyclo, "visites": visites, "vues": vues, "ecran": ecran}
	d["ventes"] = ventes
	d["concours"] = concours
	d["recit"] = recit
	return d


static func from_dict(d: Dictionary) -> AtelierState:
	var s: AtelierState = AtelierState.new()
	s.cfg = load_config()
	s.weather = int(d.get("weather", 1))
	s.day = int(d.get("day", 0))
	s.credits = int(d.get("credits", 0))
	s.bons = int(d.get("bons", 0))
	s.envies = d.get("envies", [])
	s.recettes = d.get("recettes", [])
	s.auberge_vue = bool(d.get("auberge_vue", false))
	s.encyclo = d.get("encyclo", {})
	s.visites = d.get("visites", {})
	s.vues = d.get("vues", {})
	s.ecran = d.get("ecran", {})
	s.recit = d.get("recit", {})
	if not d.has("vues") and s.day > 0:
		# Une partie commencée avant le prologue ne le rejoue pas.
		for sc: Dictionary in (s.cfg.get("prologue", {}) as Dictionary).get("scenes", []):
			s.prologue_seen(String(sc["id"]))
	if s.auberge_vue:
		s.visites["auberge"] = true
	s.reputation = int(d.get("reputation", 0))
	s.used = d.get("used", {})
	s.stock = d.get("stock", {})
	s.plants = d.get("plants", [])
	# JSON relit les nombres en flottants : les clés et les entiers sont relus par int() partout.
	s.next_id = int(d.get("next_id", 1))
	s.done = d.get("done", {})
	s.journal = d.get("journal", [])
	s.serre_log = d.get("serre_log", [])
	s.varietes = d.get("varietes", [])
	s.etudes = d.get("etudes", {})
	s.genes = d.get("genes", {})
	s._ensure_genes()
	s.genes["points"] = int(s.genes["points"])
	s.voie = String(d.get("voie", "cooperative"))
	s.modifs = d.get("modifs", {})
	s.parc = d.get("parc", {})
	if d.has("labo"):
		s.labo = clampi(int(d["labo"]), 0, maxi(0, s.labs().size() - 1))
	else:
		s._place_in_labs()
	# Une partie d'avant le choix B, déjà au-delà du premier labo, garde la Coopérative.
	s.voie_choisie = bool(d.get("voie_choisie", s.labo >= 1))
	s.labo_debut = int(d.get("labo_debut", 0))
	s.concours = d.get("concours", {})
	var vt: Variant = d.get("ventes", [])
	if vt is Array:
		s.ventes = vt
	# Parties d'avant la vente de la semaine : la cagette restante est vendue (au kilo : la masse du Marché, ou
	# 100 g), avec le reste de la vente d'alors.
	var due: float = float(d.get("vente_reste", 0.0))
	var cg: Variant = d.get("cagette", {})
	if cg is Dictionary:
		for k: String in (cg as Dictionary).keys():
			var en: Dictionary = s._market_entry(k)
			var each: float = float(en.get("prix", 0.0))
			if String(en.get("unite", "piece")) == "kg":
				each *= float(en.get("masse_g", 100.0)) / 1000.0
			due += float(cg[k]) * each
	s.credits += roundi(due)
	if s.serre_log.is_empty():
		var sd: Dictionary = s.cfg.get("serre_defaut", {"chauffage_c": 10.0, "aeration_c": 28.0, "humidite": 0.7})
		s.serre_log = [{"j": 0, "chauffage": float(sd["chauffage_c"]), "aeration": float(sd["aeration_c"]), "humidite": float(sd["humidite"])}]
	# Parties d'avant les zones : les anciennes « serres » (en plein air) deviennent le potager.
	for p: Dictionary in s.plants:
		if String(p["lieu"]) == "serres":
			p["lieu"] = "potager" if bool(p.get("lit", false)) else "fleurs"
	for p: Dictionary in s.plants:  # parties d'avant les emplacements
		if not p.has("slot") and not bool(p.get("retiree", false)):
			p["slot"] = -2
	for p: Dictionary in s.plants:
		if int(p.get("slot", 0)) == -2:
			p["slot"] = s.free_slot(String(p["lieu"]))
	s.rebuild()
	if not d.has("recit") and s.day > 0:
		s._recit_mark_past()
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

# ------------------------------------------------ concours ---------------------------------------
# Les éditions de la vallée jouées avec les plantes de l'atelier (partie.json, `concours`) : on inscrit des
# plantes à la Gare ; le jour du jury, le jury (ContestJury) mesure chaque plante inscrite et l'entrée de
# Haute-Culture, qui pousse sous la même météo que la partie ; on choisit ensuite la plante présentée.

func contest_cfg() -> Dictionary:
	return cfg.get("concours", {})


func _contest_data() -> Dictionary:
	for k: String in ["inscrits", "jury", "engages"]:
		if not concours.has(k) or not concours[k] is Dictionary:
			concours[k] = {}
	return concours


## Le jour de la partie où tombe le jour de l'année `doy_` de l'année `y`.
func game_day(y: int, doy_: int) -> int:
	return (y - int(cfg.get("annee_base", 100))) * DAYS_PER_YEAR + doy_ - int(cfg.get("jour_depart", 0))


func contest_key(y: int, ed: Dictionary, cat: Dictionary) -> String:
	return "%d:%s:%s" % [y, String(ed["id"]), String(cat["id"])]


## Les catégories à afficher maintenant : l'édition de l'année, ou celle de l'an prochain une fois le jury
## passé depuis plus de 60 jours. [{edition, categorie, cle, annee, jour (jour de partie du jury), etat}]
func contest_entries() -> Array:
	var out: Array = []
	var y: int = year_of(day)
	for ed0: Dictionary in editions():
		if not edition_open(ed0):
			continue
		# La Grande Finale ne prend d'inscriptions qu'une fois ouverte (pas un an avant).
		if bool(ed0.get("finale", false)) and not finale_open():
			continue
		# L'édition de l'année, tant que son jury est à venir ou jugé depuis moins de 60 jours ; sinon (ou si
		# l'édition s'est ouverte après son jury, sans rien juger), celle de l'an prochain, si elle a lieu.
		var shown: Dictionary = {}
		for yy: int in [y, y + 1]:
			if not edition_held(ed0, yy):
				continue
			var ed: Dictionary = edition_for(ed0, yy)
			for cat: Dictionary in edition_categories(ed0, yy):
				var cid: String = String(cat["id"])
				if shown.has(cid):
					continue
				var key: String = contest_key(yy, ed, cat)
				var g: int = game_day(yy, int(cat["jour_jury"]))
				var j: Dictionary = (_contest_data()["jury"] as Dictionary).get(key, {})
				if yy == y and not (day < g or (not j.is_empty() and g + 60 >= day)):
					continue
				shown[cid] = true
				var etat: String = "inscriptions" if day < g else ("à choisir" if int(j.get("choix", -3)) == -1 else "jugée")
				out.append({"edition": ed, "categorie": resolve_cat(yy, ed, cat), "cle": key, "annee": yy, "jour": g, "etat": etat})
	# D'abord les choix à faire, puis les inscriptions ouvertes (jury le plus proche d'abord), puis les résultats.
	var rank: Dictionary = {"à choisir": 0, "inscriptions": 1, "jugée": 2}
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra: int = int(rank.get(String(a["etat"]), 3))
		var rb: int = int(rank.get(String(b["etat"]), 3))
		return ra < rb or (ra == rb and int(a["jour"]) < int(b["jour"])))
	return out


## Une édition existe-t-elle déjà dans la partie (« ouvre » : à partir d'un labo) ?
func edition_open(ed: Dictionary) -> bool:
	return labo >= int((ed.get("ouvre", {}) as Dictionary).get("labo", 0))


## L'âge d'une plante aujourd'hui, en années (âge de pépinière à la plantation, plus le temps passé).
func plant_age_years(p: Dictionary) -> float:
	return float(p.get("age", 0)) + float(day - int(p.get("debut", 0))) / float(DAYS_PER_YEAR)


func contest_entry(key: String) -> Dictionary:
	for e: Dictionary in contest_entries():
		if String(e["cle"]) == key:
			return e
	return {}


## Les plantes vivantes qu'on peut inscrire dans une catégorie (espèce admise).
func contest_eligible(cat: Dictionary) -> Array:
	var esp: Array = cat.get("especes", [])
	var amax: float = float(cat.get("age_max", 9999))
	var orig: String = String(cat.get("origine", ""))
	return live_plants().filter(func(p: Dictionary) -> bool:
		return (esp.is_empty() or String(p["espece"]) in esp) and plant_age_years(p) <= amax and (orig == "" or String(variety(String(p.get("variete", ""))).get("origine", "")) == orig))


func contest_registered(key: String) -> Array:
	return ((_contest_data()["inscrits"] as Dictionary).get(key, []) as Array).filter(func(id: Variant) -> bool:
		var p: Dictionary = plant(int(id))
		return not p.is_empty() and not bool(p.get("retiree", false)))


## Clairsève est-elle inscrite à ce concours (inscription sans plante, ou au moins une plante inscrite) ?
func contest_signed(key: String) -> bool:
	return (_contest_data()["engages"] as Dictionary).has(key) or not contest_registered(key).is_empty()


## S'inscrire à un concours (ou se désinscrire) sans avoir encore de plante à présenter : le jour du jury, les
## plantes inscrites concourent, ou à défaut les plus âgées de celles qui sont alors admises (au plus
## « par_categorie »). Renvoie "" ou la
## raison du refus.
func contest_signup(key: String, on: bool = true) -> String:
	var e: Dictionary = contest_entry(key)
	if e.is_empty() or String(e["etat"]) != "inscriptions":
		return "Les inscriptions de ce concours sont closes."
	var eng: Dictionary = _contest_data()["engages"]
	if on:
		eng[key] = true
	else:
		eng.erase(key)
		(_contest_data()["inscrits"] as Dictionary).erase(key)
	return ""


## Les concours où Clairsève est inscrite et dont le jury est à venir (contest_entries), jury le plus proche d'abord.
func contests_signed() -> Array:
	return contest_entries().filter(func(e: Dictionary) -> bool: return String(e["etat"]) == "inscriptions" and contest_signed(String(e["cle"])))


## Les plantes qui concourront au jury `key` : les inscrites, ou à défaut (inscription sans plante) les plus âgées
## de celles de l'atelier admises dans la catégorie ce jour-là, au plus « par_categorie ».
func contest_candidates(key: String, cat: Dictionary) -> Array:
	var reg: Array = contest_registered(key)
	if not reg.is_empty() or not (_contest_data()["engages"] as Dictionary).has(key):
		return reg
	# Au plus « par_categorie » plantes, comme une inscription choisie : les plus âgées d'abord.
	var el: Array = contest_eligible(cat)
	el.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return plant_age_years(a) > plant_age_years(b) or (is_equal_approx(plant_age_years(a), plant_age_years(b)) and int(a["id"]) < int(b["id"])))
	return el.slice(0, int(contest_cfg().get("par_categorie", 3))).map(func(p: Dictionary) -> int: return int(p["id"]))


## Inscrire ou désinscrire une plante. Renvoie "" ou la raison du refus.
func contest_toggle(key: String, id: int) -> String:
	var e: Dictionary = contest_entry(key)
	if e.is_empty() or String(e["etat"]) != "inscriptions":
		return "Les inscriptions de cette catégorie sont closes."
	var ins: Dictionary = _contest_data()["inscrits"]
	var list: Array = (ins.get(key, []) as Array).map(func(x: Variant) -> int: return int(x))
	if id in list:
		list.erase(id)
		ins[key] = list
		return ""
	if not contest_eligible(e["categorie"]).any(func(p: Dictionary) -> bool: return int(p["id"]) == id):
		return "Cette plante ne peut pas concourir dans cette catégorie."
	var n: int = int(contest_cfg().get("par_categorie", 3))
	if contest_registered(key).size() >= n:
		return "%d plantes au plus par concours." % n
	list.append(id)
	ins[key] = list
	(_contest_data()["engages"] as Dictionary)[key] = true
	return ""


## L'entrée de Haute-Culture, poussée jusqu'au jour du jury de l'année `y`, sous la météo de la partie
## (même graine, même calendrier que les plantes de l'atelier : reseed_weather_at).
## `graine` : une des graines de son entrée (« graines » : elle en cultive plusieurs et présente la meilleure).
func rival_sim(cat: Dictionary, y: int, graine: int = -1, rivale: Dictionary = {}, equipe: Dictionary = {}) -> TreeSim:
	var r: Dictionary = rivale if not rivale.is_empty() else cat.get("rivale", {})
	var sim: TreeSim = TreeSim.new()
	var idx: int = sim.find_species(String(r.get("espece", "")))
	if idx < 0:
		return null
	sim.set_species(idx)
	var gr: int = (graine if graine >= 0 else int(r.get("graine", 1))) + int(equipe.get("decalage", 0))
	# Ses plantes varient comme celles de l'atelier : valeurs génétiques tirées comme pour une graine de la grainothèque,
	# plus les atouts de l'équipe (Sablerive : la sécheresse ; Montcimes : le froid…), sur les traits de l'espèce.
	var z: Dictionary = draw_values(String(r["espece"]), "", gr)
	var axes: Array = heredity_axes(String(r["espece"])).map(func(a: Dictionary) -> String: return String(a["id"]))
	var atouts: Dictionary = team_strengths(equipe, y)
	for k: String in atouts.keys():
		if k in axes:
			z[k] = float(z.get(k, 0.0)) + float(atouts[k])
	sim.set_breeding(z)
	sim.reset(gr)
	var age: int = int(r.get("age", 0))
	sim.reseed_weather_at(weather, y - age)
	if sim.is_bed():
		ContestJury._grow_bed(sim, r, int(cat["jour_jury"]))
	else:
		# Carte « taille_rivale » (la symétrie) : Haute-Culture réduit la couronne au cœur de l'hiver de l'année du jury.
		var cut: float = float((cat.get("critere", {}) as Dictionary).get("taille_rivale", cat.get("taille_rivale", 0.0))) if String(equipe.get("id", "haute_culture")) == "haute_culture" else 0.0
		var winter: int = int(contest_cfg().get("jour_taille_rivale", 40))
		if cut > 0.0 and int(cat["jour_jury"]) > winter:
			sim.advance_days(float(age * DAYS_PER_YEAR + winter))
			sim.prune_op("reduce", cut)
			sim.advance_days(float(int(cat["jour_jury"]) - winter))
		else:
			sim.advance_days(float(age * DAYS_PER_YEAR + int(cat["jour_jury"])))
	return sim


## Les graines des plantes que Haute-Culture cultive pour une catégorie (« graines », ou la seule « graine »).
func rival_seeds(cat: Dictionary, rivale: Dictionary = {}) -> Array:
	var r: Dictionary = rivale if not rivale.is_empty() else cat.get("rivale", {})
	return r.get("graines", [r.get("graine", 1)])


## Les équipes rivales de Clairsève (concours.equipes) ; Haute-Culture seule si la liste manque.
func teams() -> Array:
	return contest_cfg().get("equipes", [{"id": "haute_culture", "nom": "Haute-Culture", "decalage": 0, "atouts": {}}])


## Les entrées que Haute-Culture cultive pour une catégorie (« rivales », ou la seule « rivale »).
func rival_entries(cat: Dictionary) -> Array:
	return cat.get("rivales", [cat.get("rivale", {})])


## Les cartes des concours (partie.json, concours.cartes) : `kind` = "familles" ou "criteres".
func cards(kind: String) -> Array:
	return (contest_cfg().get("cartes", {}) as Dictionary).get(kind, [])


func card(kind: String, id: String) -> Dictionary:
	for c: Dictionary in cards(kind):
		if String(c["id"]) == id:
			return c
	return {}


## Le paquet d'un lieu : les cartes que le lieu n'exclut pas.
func deck(cat: Dictionary, kind: String) -> Array:
	var ex: Array = cat.get("exclut", [])
	return cards(kind).filter(func(c: Dictionary) -> bool: return not String(c["id"]) in ex)


## Les critères possibles avec une famille dans un lieu : ni exclus par le lieu, ni par la famille, ni en paire.
func criteria_for(cat: Dictionary, fam: Dictionary) -> Array:
	var ex: Array = fam.get("exclut", [])
	var pairs: Array = cat.get("paires_exclues", [])
	return deck(cat, "criteres").filter(func(c: Dictionary) -> bool:
		return not String(c["id"]) in ex and not pairs.any(func(pr: Array) -> bool: return String(pr[0]) == String(fam["id"]) and String(pr[1]) == String(c["id"])))


## Le tirage de l'édition de l'année `y` : {famille, critere}. Tiré d'après la météo de la partie, l'année et
## l'édition, le même à chaque chargement. Une famille sans critère possible dans ce lieu n'est pas tirée.
func draw_cards(y: int, ed: Dictionary, cat: Dictionary) -> Dictionary:
	var fams: Array = deck(cat, "familles").filter(func(f: Dictionary) -> bool: return not criteria_for(cat, f).is_empty())
	if fams.is_empty():
		return {}
	var h: int = absi((weather * 7919 + y * 104729 + absi(String(ed.get("id", "")).hash()) % 997) % 1000003)
	var fam: Dictionary = fams[h % fams.size()]
	var crits: Array = criteria_for(cat, fam)
	var h2: int = absi((h * 31 + 17) % 1000033)
	return {"famille": fam, "critere": crits[(h2 / 7) % crits.size()]}


## Les espèces d'une carte Famille (par catégories de la grainothèque ou par préfixe ; toutes : []).
func family_species(fam: Dictionary) -> Array:
	var cats: Array = fam.get("categories", [])
	var pre: String = String(fam.get("prefixe", ""))
	if cats.is_empty() and pre == "":
		return []
	var out: Array = []
	for id: String in _probe.get_species_ids():
		if (pre != "" and id.begins_with(pre)) or category(id) in cats:
			out.append(id)
	return out


## Une catégorie à tirage, résolue pour l'année `y` : ses cartes, son titre, ses espèces admises, son âge maximal,
## les entrées de Haute-Culture de la famille tirée. Une catégorie sans tirage est rendue telle quelle.
func resolve_cat(y: int, ed: Dictionary, cat: Dictionary) -> Dictionary:
	if not bool(cat.get("tirage", false)):
		return cat
	var d: Dictionary = draw_cards(y, ed, cat)
	if d.is_empty():
		return cat
	var r: Dictionary = cat.duplicate()
	var fam: Dictionary = d["famille"]
	var crit: Dictionary = d["critere"]
	r["famille"] = fam
	r["critere"] = crit
	r["titre"] = "%s · %s" % [String(fam["titre"]), String(crit["titre"])]
	var esp: Array = family_species(fam)
	r["especes"] = esp
	if crit.has("age_max"):
		r["age_max"] = crit["age_max"]
	var amax: float = float(crit.get("age_max", 9999))
	r["rivales"] = (cat.get("rivales", []) as Array).filter(func(x: Dictionary) -> bool:
		return (esp.is_empty() or String(x["espece"]) in esp) and float(x.get("age", 0)) <= amax)
	return r


## Le premier tirage pas encore montré au joueur ou à la joueuse ("" s'il n'y en a pas).
func next_unseen_draw(ed_id: String = "") -> String:
	var seen: Dictionary = concours.get("vus", {})
	for e: Dictionary in contest_entries():
		if ed_id != "" and String(e["edition"]["id"]) != ed_id and edition_arena(e["edition"]) != ed_id:
			continue
		if (e["categorie"] as Dictionary).has("critere") and String(e["etat"]) == "inscriptions" and not seen.has(String(e["cle"])):
			return String(e["cle"])
	return ""


func mark_draw_seen(key: String) -> void:
	if not concours.has("vus") or not concours["vus"] is Dictionary:
		concours["vus"] = {}
	concours["vus"][key] = true


## La règle d'une catégorie de contest_entries, en une phrase : les deux cartes, ou la consigne.
func contest_rules(e: Dictionary) -> String:
	var cat: Dictionary = e["categorie"]
	if not cat.has("critere"):
		return String(cat.get("consigne", ""))
	return "%s : %s %s : %s" % [String(cat["famille"]["titre"]), String(cat["famille"]["texte"]), String(cat["critere"]["titre"]), String(cat["critere"]["texte"])]


## La note d'une plante dans une catégorie : le critère tiré, ou l'épreuve (« type »).
func contest_measure(cat: Dictionary, sim: TreeSim) -> Dictionary:
	if cat.has("critere"):
		return ContestJury.judge("", String(cat["critere"]["mesure"]), sim)
	if cat.has("mesure"):
		return ContestJury.judge("", String(cat["mesure"]), sim)
	return ContestJury.measure(String(cat.get("type", ContestJury.KIND_BLOOM)), sim)


## Le jour `g` de la partie : le jury passe dans les catégories dont c'est le jour (mesures gardées ; le choix
## de la plante présentée vient après, dans le bilan).
func _judge_day(g: int) -> void:
	var y: int = year_of(g)
	for ed0: Dictionary in editions():
		if not edition_open(ed0) or not edition_held(ed0, y):
			continue
		var ed: Dictionary = edition_for(ed0, y)
		for cat0: Dictionary in edition_categories(ed0, y):
			if game_day(y, int(cat0["jour_jury"])) != g:
				continue
			var key: String = contest_key(y, ed, cat0)
			var jury: Dictionary = _contest_data()["jury"]
			if jury.has(key):
				continue
			var cat: Dictionary = resolve_cat(y, ed, cat0)
			var res: Dictionary = {"jour": g, "mesures": {}, "choix": -1, "nouveau": true, "theme": String(cat.get("titre", "")) if cat.has("critere") or cat.has("theme_annee") else ""}
			var dc: String = choice_d()
			if dc != "":
				res["choix_d"] = dc
			for id: Variant in contest_candidates(key, cat):
				var sim: TreeSim = sims.get(int(id))
				if sim == null:
					continue
				var m: Dictionary = contest_measure(cat, sim)
				var f: float = choice_factor(sim, dc)
				(res["mesures"] as Dictionary)[str(int(id))] = {"raw": float(m["raw"]) * f, "resume": String(m["resume"]), "public": ContestJury.spectacle(sim), "ponderation": f}
			# Chaque équipe rivale cultive elle aussi plusieurs plantes et présente la meilleure.
			var eqs: Array = []
			for team: Dictionary in teams_for(ed):
				var rm: Dictionary = {"raw": 0.0, "resume": "", "public": 0.0}
				for r: Dictionary in rival_entries(cat):
					for gr: Variant in rival_seeds(cat, r):
						var rs: TreeSim = rival_sim(cat, y, int(gr), r, team)
						if rs == null:
							continue
						var m2: Dictionary = contest_measure(cat, rs)
						if float(m2["raw"]) > float(rm["raw"]) or String(rm["resume"]) == "":
							rm = m2
							rm["public"] = ContestJury.spectacle(rs)
				eqs.append({"id": String(team["id"]), "nom": String(team["nom"]), "raw": float(rm["raw"]), "resume": String(rm["resume"]), "public": float(rm["public"])})
			res["equipes"] = eqs
			res["rival"] = {"raw": float(eqs[0]["raw"]), "resume": String(eqs[0]["resume"])} if not eqs.is_empty() else {"raw": 0.0, "resume": ""}
			jury[key] = res
			if (res["mesures"] as Dictionary).is_empty():
				_score(key, -2)


## Les jurys passés cette semaine (une ligne de journal chacun), puis marqués comme lus.
func _take_jury_news() -> Array:
	var out: Array = []
	for key: String in (_contest_data()["jury"] as Dictionary).keys():
		var j: Dictionary = concours["jury"][key]
		if not bool(j.get("nouveau", false)):
			continue
		j["nouveau"] = false
		var e: Dictionary = _contest_def(key)
		var t: String = String(e["categorie"].get("titre", key))
		if int(j["choix"]) == -2:
			out.append("%s : jury de « %s » (%s). Aucune plante de Clairsève inscrite." % [date_text(int(j["jour"])), t, String(e["edition"].get("titre", ""))])
		else:
			out.append("%s : jury de « %s » (%s). Choisis la plante à présenter." % [date_text(int(j["jour"])), t, String(e["edition"].get("titre", ""))])
	return out


## Édition et catégorie d'une clé "<année>:<édition>:<catégorie>".
func _contest_def(key: String) -> Dictionary:
	var parts: PackedStringArray = key.split(":")
	for ed0: Dictionary in editions():
		if String(ed0["id"]) != parts[1]:
			continue
		var ed: Dictionary = edition_for(ed0, int(parts[0]))
		for cat: Dictionary in edition_categories(ed0, int(parts[0])):
			if String(cat["id"]) == parts[2]:
				return {"edition": ed, "categorie": resolve_cat(int(parts[0]), ed, cat), "annee": int(parts[0])}
	return {"edition": {}, "categorie": {}, "annee": int(parts[0])}


## Les jurys qui attendent le choix de la plante présentée.
func juries_waiting() -> Array:
	return (_contest_data()["jury"] as Dictionary).keys().filter(func(k: String) -> bool: return int(concours["jury"][k].get("choix", -3)) == -1)


func jury_result(key: String) -> Dictionary:
	return (_contest_data()["jury"] as Dictionary).get(key, {})


## Présenter la plante `id` au jury de `key` : les notes (la meilleure entrée reçoit 100), la médaille, les
## récompenses, le journal. Renvoie "" ou la raison du refus.
func present(key: String, id: int) -> String:
	var j: Dictionary = jury_result(key)
	if j.is_empty() or int(j.get("choix", -3)) != -1:
		return "Il n'y a pas de choix à faire pour ce jury."
	if not (j["mesures"] as Dictionary).has(str(id)):
		return "Cette plante ne concourait pas."
	_score(key, id)
	return ""


## Les équipes rivales d'un jury : la liste « equipes », ou Haute-Culture seule (jurys d'avant les équipes).
static func jury_teams(j: Dictionary) -> Array:
	if j.has("equipes"):
		return j["equipes"]
	return [{"id": "haute_culture", "nom": "Haute-Culture", "raw": float(j.get("rival", {}).get("raw", 0.0)), "resume": String(j.get("rival", {}).get("resume", ""))}]


func _score(key: String, id: int) -> void:
	var j: Dictionary = concours["jury"][key]
	var ours: float = float((j["mesures"] as Dictionary).get(str(id), {}).get("raw", 0.0)) if id >= 0 else 0.0
	var eqs: Array = jury_teams(j)
	var raws: Array = [ours]
	for t: Dictionary in eqs:
		raws.append(float(t["raw"]))
	var notes: Array = ContestJury.scores(raws)
	j["choix"] = id
	j["notes"] = notes
	var e: Dictionary = _contest_def(key)
	var cat: Dictionary = e["categorie"]
	# Le rang de Clairsève : une place derrière chaque équipe mieux notée (à égalité, Clairsève passe devant). Sans
	# plante notée, elle passe derrière chaque équipe qui a marqué, à égalité avec les autres.
	var rang: int = 1
	for k: int in range(1, notes.size()):
		if float(notes[k]) > float(notes[0]) or (ours <= 0.0 and float(notes[k]) > 0.0):
			rang += 1
	var first: bool = id >= 0 and rang == 1 and ours > 0.0
	j["rang"] = rang
	if id < 0:
		return
	var rew: Dictionary = ((e["edition"] as Dictionary).get("recompenses", contest_cfg().get("recompenses", {})) as Dictionary).get("premier" if first else "second", {})
	# Une plante présentée qui n'a rien marqué (0 point) ne rapporte rien : ni crédits ni réputation.
	if ours <= 0.0:
		rew = {}
	credits += int(rew.get("credits", 0))
	var rank0: int = rank_index()
	reputation += int(rew.get("reputation", 0))
	# Celui ou celle qui cultive la plante la présente (un arbre du verger, Carl), sinon le héros de la catégorie.
	var hero: String = place_hero(String(plant(id).get("lieu", ""))) if not plant(id).is_empty() else String(cat.get("heros", "Line"))
	if hero == "":
		hero = String(cat.get("heros", "Line"))
	if first:
		_award("medaille", hero, "%s (%s)" % [String(cat.get("titre", "")), plant_name(id)], key)
	var scores_t: Array = ["Clairsève %d" % roundi(float(notes[0]))]
	for k: int in eqs.size():
		scores_t.append("%s %d" % [String(eqs[k]["nom"]), roundi(float(notes[k + 1]))])
	journal.append("%s : « %s », %s présente %s. %s : %s. +%d crédits, +%d réputation." % [
		date_text(int(j["jour"])), String(cat.get("titre", "")), hero, plant_name(id), ", ".join(scores_t),
		place_text(rang) if ours > 0.0 else "aucun point", int(rew.get("credits", 0)), int(rew.get("reputation", 0))])
	_note_rank(rank0)
	_check_challenges(key)


static func place_text(rang: int) -> String:
	return ["première place", "deuxième place", "troisième place", "quatrième place", "cinquième place"][clampi(rang - 1, 0, 4)]


# ------------------------------------------------ rangs de jardinier --------------------------------------------
# La réputation (demandes, concours) fait monter de rang (partie.json, `rangs` : seuil et nom).

func ranks() -> Array:
	return cfg.get("rangs", [{"seuil": 0, "titre": "Apprentis jardiniers"}])


## L'indice du rang atteint avec `rep` de réputation (la réputation de la partie par défaut).
func rank_index(rep: int = -1) -> int:
	var r: int = reputation if rep < 0 else rep
	var k: int = 0
	var list: Array = ranks()
	for i: int in list.size():
		if r >= int(list[i].get("seuil", 0)):
			k = i
	return k


func rank_title(i: int = -1) -> String:
	var list: Array = ranks()
	return String(list[clampi(rank_index() if i < 0 else i, 0, list.size() - 1)].get("titre", ""))


## Le rang suivant : {titre, seuil, reste} ; {} au dernier rang.
func next_rank() -> Dictionary:
	var list: Array = ranks()
	var i: int = rank_index() + 1
	if i >= list.size():
		return {}
	var s: int = int(list[i].get("seuil", 0))
	return {"titre": String(list[i].get("titre", "")), "seuil": s, "reste": s - reputation}


## Le seuil d'XP du niveau `k` (0 = le premier) : celui du rang, puis, au-delà du dernier rang, des paliers de plus en
## plus espacés (partie.json, `niveaux_au_dela`).
func level_threshold(k: int) -> int:
	var list: Array = ranks()
	if k < list.size():
		return int((list[maxi(k, 0)] as Dictionary).get("seuil", 0))
	var more: Dictionary = cfg.get("niveaux_au_dela", {"ecart": 320, "hausse": 70})
	var t: int = int((list[list.size() - 1] as Dictionary).get("seuil", 0))
	for j: int in k - list.size() + 1:
		t += int(more.get("ecart", 320)) + int(more.get("hausse", 70)) * j
	return t


## Le niveau (0 = le premier) atteint avec `rep` XP (la réputation de la partie par défaut).
func level_index(rep: int = -1) -> int:
	var r: int = reputation if rep < 0 else rep
	var k: int = 0
	while r >= level_threshold(k + 1):
		k += 1
	return k


## Gagner de la réputation (une ligne de journal quand le rang, ou au-delà du dernier rang le niveau, monte).
func gain_reputation(n: int) -> void:
	var k0: int = rank_index()
	var l0: int = level_index()
	reputation += n
	_note_rank(k0, l0)


func _note_rank(k0: int, l0: int = -1) -> void:
	var k: int = rank_index()
	if k > k0:
		journal.append("%s : nouveau rang de jardinier, %s (%d de réputation)." % [date_text(), rank_title(k), reputation])
	elif l0 >= 0 and level_index() > l0:
		journal.append("%s : niveau %d, toujours %s (%d de réputation)." % [date_text(), level_index() + 1, rank_title(k), reputation])


## Le total d'une édition (année, édition) sur les catégories jugées : [Clairsève, Haute-Culture, jugées, total].
## Le total d'une édition : [Clairsève, Haute-Culture, catégories jugées, catégories, {équipe: total}].
func edition_total(y: int, ed: Dictionary) -> Array:
	var teams_sum: Dictionary = {}
	var a: float = 0.0
	var b: float = 0.0
	var n: int = 0
	var cats: Array = edition_categories(ed, y)
	for cat: Dictionary in cats:
		var j: Dictionary = jury_result(contest_key(y, ed, cat))
		if j.has("notes"):
			a += float(j["notes"][0])
			b += float(j["notes"][1]) if (j["notes"] as Array).size() > 1 else 0.0
			n += 1
			var eqs: Array = jury_teams(j)
			for k: int in eqs.size():
				var nom: String = String(eqs[k]["nom"])
				teams_sum[nom] = float(teams_sum.get(nom, 0.0)) + float(j["notes"][k + 1])
	return [a, b, n, cats.size(), teams_sum]


# ------------------------------------------------ récit ------------------------------------------
# Les scènes du récit (data/atelier/recit.json, docs/jeu/recit.md §5, §9) jouées dans la partie : chaque scène dit
# quand elle se joue (« declencheur »). Les effets des choix A, C et D, la Grande Finale et les fins sont dans
# partie.json (« recit »). Une scène jouée est notée dans `vues` (« recit:<id> » -> jour de partie).

const RECIT_PATH: String = "res://data/atelier/recit.json"

## Les choix du récit faits dans la partie : {"choix": {lettre: {option, j}}, "finale": jour où la Grande Finale s'est
## ouverte}.
var recit: Dictionary = {}
## Les scènes de recit.json (lues une fois, jamais sauvegardées).
var _recit_scenes: Array = []


func recit_cfg() -> Dictionary:
	return cfg.get("recit", {})


func recit_scenes() -> Array:
	if _recit_scenes.is_empty():
		var f: FileAccess = FileAccess.open(RECIT_PATH, FileAccess.READ)
		if f != null:
			var d: Variant = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_recit_scenes = (d as Dictionary).get("scenes", [])
	return _recit_scenes


func recit_scene(id: String) -> Dictionary:
	for sc: Dictionary in recit_scenes():
		if String(sc["id"]) == id:
			return sc
	return {}


## Une scène du récit est-elle jouée ? Celles qui se jouaient déjà (« source » : prologue, choix B, arrivées aux
## labos) se lisent dans la partie.
func recit_seen(id: String) -> bool:
	var src: String = String(recit_scene(id).get("source", ""))
	if src.begins_with("prologue:"):
		return vues.has(src)
	if src == "choix_b":
		return voie_choisie and labo >= 1
	if src.begins_with("arrivee:"):
		var parts: PackedStringArray = src.split(":")
		for k: int in labs().size():
			if String(lab(k).get("id", "")) == parts[1]:
				return labo >= k and (parts.size() < 3 or (voie_choisie and voie == parts[2]))
		return false
	return vues.has("recit:" + id)


## La prochaine scène du récit à jouer, à la planche `lieu` où l'on est ({} s'il n'y en a pas) : la première, dans
## l'ordre de recit.json, qui n'est pas jouée et dont le déclencheur est rempli. Rien tant que le prologue ou le
## choix B attendent.
func recit_due(lieu: String = "") -> Dictionary:
	if choice_pending() or not prologue_next().is_empty():
		return {}
	for sc: Dictionary in recit_scenes():
		if not sc.has("declencheur") or not sc.has("lignes") or recit_seen(String(sc["id"])):
			continue
		if recit_ready(sc, lieu):
			return recit_resolve(sc)
	return {}


## Une scène dite d'après ce qui s'est vraiment passé dans la partie. Les mots entre accolades sont remplacés, et une
## ligne à « si » n'est dite que si toutes ses conditions tiennent.
## - La Grande Finale (scènes de fin) : {vainqueur} (la ville première), {rang_clairseve} (« deuxième »…) ;
##   « si »: {"prix_public": vrai ou faux} ; « titre_sans_prix_public » remplace le titre quand Clairsève ne l'a pas.
## - Une édition (déclencheur « edition ») : {ed_palmares} (le gagnant de chaque catégorie), {ed_vainqueur},
##   {ed_rang_clairseve}, {ed_categories_clairseve} (les catégories gagnées par Clairsève) ; « si » : « ed_gagnee »
##   (Clairsève première au total), « ed_categorie » (au moins une catégorie gagnée), « ed_prix_public ».
## - Le thème de l'année : {theme}, {theme_consigne}, {theme_reaction}.
## - {villes} : le nombre de villes qui concourent, en lettres (« quatre »).
func recit_resolve(sc: Dictionary) -> Dictionary:
	if not sc.has("lignes"):
		return sc
	var out: Dictionary = sc.duplicate()
	var tokens: Dictionary = {"{villes}": _nombre_fr(teams().size() + 1), "{varietes_fideles}": _nombre_fr(varietes_fideles())}
	var flags: Dictionary = {}
	var r: Dictionary = finale_result()
	if not r.is_empty():
		var pp: bool = bool(r.get("prix_public", false))
		flags["prix_public"] = pp
		if not pp and sc.has("titre_sans_prix_public"):
			out["titre"] = sc["titre_sans_prix_public"]
		var cl: Array = r.get("classement", [])
		tokens["{vainqueur}"] = String((cl[0] as Dictionary)["nom"]) if not cl.is_empty() else "Haute-Culture"
		tokens["{rang_clairseve}"] = ordinal_fr(int(r.get("rang", 0)))
		var md: int = int(r.get("medailles", 0))
		flags["finale_medaille"] = md > 0
		tokens["{medailles_finale}"] = "%s médaille%s" % [_nombre_fr(md), "s" if md > 1 else ""]
	var ev: Dictionary = recit_edition_result(sc)
	if not ev.is_empty():
		tokens["{ed_palmares}"] = String(ev["palmares"])
		tokens["{ed_vainqueur}"] = String(ev["vainqueur"])
		tokens["{ed_rang_clairseve}"] = ordinal_fr(int(ev["rang"]))
		tokens["{ed_categories_clairseve}"] = _join_fr(ev["gagnees"])
		flags["ed_gagnee"] = int(ev["rang"]) == 1
		flags["ed_categorie"] = not (ev["gagnees"] as Array).is_empty()
		flags["ed_prix_public"] = bool(ev["prix_public"])
	var th: Dictionary = year_theme(year_of(day))
	if not th.is_empty():
		tokens["{theme}"] = String(th["titre"])
		tokens["{theme_consigne}"] = String(th.get("texte", ""))
		tokens["{theme_reaction}"] = String(th.get("reaction", ""))
	var lines: Array = []
	for l: Dictionary in sc["lignes"]:
		var si: Dictionary = l.get("si", {})
		var ok: bool = true
		for k: String in si.keys():
			if bool(flags.get(k, false)) != bool(si[k]):
				ok = false
		if not ok:
			continue
		var l2: Dictionary = l.duplicate()
		var t: String = String(l.get("texte", ""))
		for k: String in tokens.keys():
			t = t.replace(k, String(tokens[k]))
		l2["texte"] = t
		if t.strip_edges() != "":
			lines.append(l2)
	out["lignes"] = lines
	return out


static func ordinal_fr(rang: int) -> String:
	var ordinals: Array = ["première", "deuxième", "troisième", "quatrième", "cinquième", "sixième"]
	return String(ordinals[rang - 1]) if rang >= 1 and rang <= ordinals.size() else "%de" % rang


static func _nombre_fr(n: int) -> String:
	var mots: Array = ["zéro", "une", "deux", "trois", "quatre", "cinq", "six", "sept", "huit"]
	return String(mots[n]) if n >= 0 and n < mots.size() else str(n)


## L'édition qu'une scène commente (déclencheur « edition ») : la dernière année où toutes ses catégories sont jugées.
## {} si la scène n'en commente pas, ou si aucune n'est finie.
func recit_edition_result(sc: Dictionary) -> Dictionary:
	var d: Variant = sc.get("declencheur", {})
	for c: Dictionary in (d if d is Array else [d]):
		if not c.has("edition"):
			continue
		var y: int = _recit_edition_year(c["edition"], int(c.get("an", -1)))
		if y < 0:
			continue
		for id: Variant in c["edition"]:
			var ed: Dictionary = edition_by_id(String(id))
			if not ed.is_empty() and edition_complete(ed, y):
				return edition_result(ed, y)
	return {}


## Toutes les catégories d'une édition sont-elles jugées l'année `y` (la plante présentée choisie) ?
func edition_complete(ed: Dictionary, y: int) -> bool:
	if not edition_held(ed, y):
		return false
	var cats: Array = edition_categories(ed, y)
	if cats.is_empty():
		return false
	var judged: int = 0
	for cat: Dictionary in cats:
		var key: String = contest_key(y, edition_for(ed, y), cat)
		if _jury_skipped(key, y, cat):
			continue
		if not jury_result(key).has("notes"):
			return false
		judged += 1
	return judged > 0


## Une catégorie dont le jour de jury est passé sans jury (le thème tiré après son jour) ne compte pas.
func _jury_skipped(key: String, y: int, cat: Dictionary) -> bool:
	return jury_result(key).is_empty() and game_day(y, int(cat.get("jour_jury", 0))) < day


## La dernière année où l'une de ces éditions est finie (l'année annee_base + `an` seulement, si donnée) ; -1 sinon.
func _recit_edition_year(eds: Array, an: int) -> int:
	var y0: int = int(cfg.get("annee_base", 100))
	var best: int = -1
	for y: int in range(y0, year_of(day) + 1):
		if an >= 0 and y != y0 + an:
			continue
		for id: Variant in eds:
			var ed: Dictionary = edition_by_id(String(id))
			if not ed.is_empty() and edition_complete(ed, y):
				best = y
	return best


## Le résultat d'une édition finie : {palmares (« Floraison du verger : Sablerive. … »), gagnees (titres des catégories
## gagnées par Clairsève), vainqueur (la ville première au total), rang (de Clairsève au total), prix_public}.
func edition_result(ed: Dictionary, y: int) -> Dictionary:
	var edy: Dictionary = edition_for(ed, y)
	var parts: Array = []
	var won: Array = []
	for cat0: Dictionary in edition_categories(ed, y):
		var key: String = contest_key(y, edy, cat0)
		var j: Dictionary = jury_result(key)
		if j.is_empty():
			continue
		var titre: String = String(_contest_def(key)["categorie"].get("titre", cat0.get("titre", "")))
		var win: String = ""
		if int(j.get("rang", 0)) == 1 and int(j.get("choix", -2)) >= 0:
			win = String(cfg.get("ville", "Clairsève"))
			won.append("« %s »" % titre)
		else:
			# Le gagnant d'une catégorie ; à égalité en tête, toutes les villes ex aequo.
			var best: float = 0.0
			var tied: Array = []
			var eqs: Array = jury_teams(j)
			var nts: Array = j.get("notes", [])
			for k: int in eqs.size():
				var n: float = float(nts[k + 1]) if nts.size() > k + 1 else 0.0
				if n > best + 1e-6:
					best = n
					tied = [String(eqs[k]["nom"])]
				elif n > 0.0 and absf(n - best) <= 1e-6:
					tied.append(String(eqs[k]["nom"]))
			if nts.size() > 0 and float(nts[0]) > 0.0 and absf(float(nts[0]) - best) <= 1e-6:
				tied.push_front(String(cfg.get("ville", "Clairsève")))
			win = _join_fr(tied) + (" à égalité" if tied.size() > 1 else "")
		parts.append("%s : %s." % [titre, win if win != "" else "personne"])
	var tot: Array = edition_total(y, ed)
	var rows: Array = [{"nom": String(cfg.get("ville", "Clairsève")), "total": float(tot[0])}]
	for k: String in (tot[4] as Dictionary).keys():
		rows.append({"nom": k, "total": float(tot[4][k])})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["total"]) > float(b["total"]) or (float(a["total"]) == float(b["total"]) and String(a["nom"]) == "Clairsève"))
	var rang: int = rows.map(func(r: Dictionary) -> String: return String(r["nom"])).find(String(cfg.get("ville", "Clairsève"))) + 1
	# Au total, les villes à égalité en tête sont toutes nommées.
	var heads: Array = rows.filter(func(r: Dictionary) -> bool: return absf(float(r["total"]) - float(rows[0]["total"])) <= 1e-6).map(func(r: Dictionary) -> String: return String(r["nom"]))
	var vainqueur: String = _join_fr(heads) + (", à égalité," if heads.size() > 1 else "")
	return {"palmares": " ".join(parts), "gagnees": won, "vainqueur": vainqueur, "rang": rang,
		"prix_public": bool(ed.get("prix_public", false)) and public_prize(y, edy)}


## Le déclencheur d'une scène est-il rempli (un objet, ou une liste d'alternatives) ? `lieu` = "*" : n'importe où.
func recit_ready(sc: Dictionary, lieu: String) -> bool:
	var d: Variant = sc.get("declencheur", {})
	for c: Dictionary in (d if d is Array else [d]):
		if _recit_cond(c, lieu):
			return true
	return false


func _recit_cond(c: Dictionary, lieu: String) -> bool:
	if c.has("lieu") and lieu != "*" and String(c["lieu"]) != lieu:
		return false
	if c.has("semaine") and week() < int(c["semaine"]):
		return false
	if c.has("date") and day < _recit_date(c["date"]):
		return false
	if c.has("labo") and labo < int(c["labo"]):
		return false
	if c.has("apres"):
		var id: String = String(c["apres"])
		if not recit_seen(id):
			return false
		if c.has("delai") and day - int(vues.get("recit:" + id, day)) < int(c["delai"]):
			return false
	if c.has("jury") and not _recit_jury_held(c["jury"], int(c.get("an", -1))):
		return false
	if c.has("edition") and _recit_edition_year(c["edition"], int(c.get("an", -1))) < 0:
		return false
	if c.has("finale") and not finale_open():
		return false
	if c.has("fin") and recit_ending() != String(c["fin"]):
		return false
	return true


## Le jour de partie d'une date du récit [an après annee_base, jour de l'année].
func _recit_date(dt: Array) -> int:
	return game_day(int(cfg.get("annee_base", 100)) + int(dt[0]), int(dt[1]))


## Un jury s'est-il tenu pour l'une de ces éditions (l'année annee_base + `an`, ou n'importe laquelle) ?
func _recit_jury_held(eds: Array, an: int) -> bool:
	for key: String in (_contest_data()["jury"] as Dictionary).keys():
		var parts: PackedStringArray = key.split(":")
		if parts.size() >= 2 and parts[1] in eds and (an < 0 or int(parts[0]) == int(cfg.get("annee_base", 100)) + an):
			return true
	return false


## Une scène sans choix est jouée : on la note (le jour sert aux délais des scènes suivantes).
func recit_play_done(id: String) -> void:
	vues["recit:" + id] = day


## Une partie d'avant le récit joué ne rejoue pas les scènes déjà dépassées ; les choix restent à faire.
func _recit_mark_past() -> void:
	var changed: bool = true
	while changed:
		changed = false
		for sc: Dictionary in recit_scenes():
			var id: String = String(sc["id"])
			if sc.has("declencheur") and sc.has("lignes") and not sc.has("choix") and not recit_seen(id) and recit_ready(sc, "*"):
				recit_play_done(id)
				changed = true


# Les choix A, C et D (partie.json, « recit.choix ») ; le choix B est celui du deuxième labo (`choose_voie`).

## L'option retenue d'un choix du récit (« a », « c », « d ») : son « id », "" tant qu'il n'est pas fait.
func recit_choice(letter: String) -> String:
	return String(((recit.get("choix", {}) as Dictionary).get(letter, {}) as Dictionary).get("option", ""))


## La lettre du choix posé par la scène `scene_id`, "" si la scène ne pose pas de choix du récit.
func recit_choice_letter(scene_id: String) -> String:
	var all: Dictionary = recit_cfg().get("choix", {})
	for k: String in all.keys():
		if String((all[k] as Dictionary).get("scene", "")) == scene_id:
			return k
	return ""


func _recit_option(letter: String, option: String) -> Dictionary:
	for o: Dictionary in ((recit_cfg().get("choix", {}) as Dictionary).get(letter, {}) as Dictionary).get("options", []):
		if String(o["id"]) == option:
			return o
	return {}


## Répondre au choix de la scène `scene_id` par l'option `k` : la scène est jouée, l'effet appliqué (réputation,
## places, gains), le parcours écrit au journal. Renvoie "" ou la raison du refus.
func choose_recit(scene_id: String, k: int) -> String:
	var letter: String = recit_choice_letter(scene_id)
	if letter == "":
		return "Cette scène ne pose pas de choix."
	if recit_choice(letter) != "":
		return "Ce choix est déjà fait."
	var ch: Dictionary = (recit_cfg().get("choix", {}) as Dictionary)[letter]
	var opts: Array = ch.get("options", [])
	if k < 0 or k >= opts.size():
		return "Cette réponse n'existe pas."
	var o: Dictionary = opts[k]
	if not recit.has("choix"):
		recit["choix"] = {}
	(recit["choix"] as Dictionary)[letter] = {"option": String(o["id"]), "j": day}
	vues["recit:" + scene_id] = day
	journal.append("%s : choix %s, « %s » : %s." % [date_text(), letter.to_upper(), String(ch.get("titre", "")), String(o.get("resume", o["id"]))])
	if int(o.get("reputation", 0)) != 0:
		gain_reputation(int(o["reputation"]))
		journal.append("%s : +%d de réputation." % [date_text(), int(o["reputation"])])
	_recit_relocate()
	_recit_gains(o.get("gains", {}))
	return ""


## Les places gagnées ou perdues dans un lieu par les choix faits.
func places_bonus(lieu: String) -> int:
	var n: int = 0
	for letter: String in (recit.get("choix", {}) as Dictionary).keys():
		n += int((_recit_option(letter, recit_choice(letter)).get("places", {}) as Dictionary).get(lieu, 0))
	return n


## Une place perdue : la plante qui l'occupe passe sur une place libre restante, s'il y en a une.
func _recit_relocate() -> void:
	for lieu: String in (cfg.get("lieux", {}) as Dictionary).keys():
		var n: int = maxi(0, int((cfg["lieux"][lieu] as Dictionary).get("places", 0)) + places_bonus(lieu))
		for p: Dictionary in live_plants(lieu):
			if int(p.get("slot", -1)) < n:
				continue
			for i: int in n:
				if plant_at(lieu, i).is_empty():
					p["slot"] = i
					break


## Les gains d'une réponse : sachets, plants et traits (apply_gains), bons de modification, variétés anciennes du Parc.
func _recit_gains(g: Dictionary) -> void:
	var base: Dictionary = {}
	for k: String in ["stock", "traits"]:
		if g.has(k):
			base[k] = g[k]
	apply_gains(base)
	if int(g.get("bons", 0)) > 0:
		bons += int(g["bons"])
		journal.append("%s : vous recevez %d bons de modification, pour le labo." % [date_text(), int(g["bons"])])
	var an: Dictionary = g.get("anciennes", {})
	for id: String in an.get("arbres", []):
		var a: Dictionary = old_tree(id)
		if a.is_empty():
			continue
		var v: Dictionary = old_variety(id)
		if v.is_empty():
			var half: Dictionary = {}
			var z: Dictionary = old_tree_values(id)
			for k: String in z.keys():
				half[k] = 0.5 * float(z[k])
			v = {"id": varietes.size() + 1, "espece": String(a["espece"]), "nom": String(a.get("variete", a["nom"])), "z": half, "parents": [], "j": day, "origine": "ancienne", "arbre": id}
			varietes.append(v)
		var key: String = "%s@%d" % [String(a["espece"]), int(v["id"])]
		var n: int = int(an.get("sachets", 1))
		stock[key] = int(stock.get(key, 0)) + n
		journal.append("%s : %d sachets de la variété ancienne %s rejoignent la grainothèque." % [date_text(), n, String(v["nom"])])


## Le poids de la justesse et de l'originalité dans la note du jury (choix D) : {justesse, originalite}.
func jury_weights() -> Dictionary:
	var o: Dictionary = _recit_option("d", recit_choice("d"))
	var w: Dictionary = o.get("ponderation", recit_cfg().get("ponderation_defaut", {"justesse": 1.0, "originalite": 1.0}))
	return {"justesse": float(w.get("justesse", 1.0)), "originalite": float(w.get("originalite", 1.0))}


## Le journal du parcours : les choix faits, dans l'ordre du récit : [{lettre, titre, reponse, j}].
func parcours() -> Array:
	var out: Array = []
	var all: Dictionary = recit_cfg().get("choix", {})
	for letter: String in ["a", "b", "c", "d"]:
		if letter == "b":
			if voie_choisie and labo >= 1:
				for o: Dictionary in (lab(1).get("choix", {}) as Dictionary).get("options", []):
					if String(o["voie"]) == voie:
						out.append({"lettre": "B", "titre": "Qui nous ouvre sa porte ?", "reponse": String(o["texte"]), "j": -1})
			continue
		var opt: String = recit_choice(letter)
		if opt == "" or not all.has(letter):
			continue
		out.append({"lettre": letter.to_upper(), "titre": String((all[letter] as Dictionary).get("titre", "")), "reponse": String(_recit_option(letter, opt).get("resume", opt)), "j": int(((recit["choix"] as Dictionary)[letter] as Dictionary).get("j", 0))})
	return out


## À chaque fin de semaine : les crédits des choix (billets des serres ouvertes), l'ouverture de la Grande Finale.
func _recit_week() -> Array:
	var out: Array = []
	for letter: String in (recit.get("choix", {}) as Dictionary).keys():
		var o: Dictionary = _recit_option(letter, recit_choice(letter))
		var n: int = int(o.get("credits_semaine", 0))
		if n != 0:
			credits += n
			out.append("%s : %s, +%d crédits." % [date_text(), String(o.get("semaine", o["id"])), n])
	if not recit.has("finale") and _finale_reached():
		recit["finale"] = day
		out.append("%s : %s" % [date_text(), String((recit_cfg().get("finale", {}) as Dictionary).get("journal", "La Grande Finale s'ouvre."))])
	elif not recit.has("finale") and day >= _finale_open_day():
		# Les objectifs de l'acte III ne sont pas remplis le jour prévu : la Finale attend un an de plus, et
		# les éditions de saison reviennent cette année.
		recit["report"] = finale_delay() + 1
		out.append("%s : les objectifs de l'acte III ne sont pas remplis. La Grande Finale est repoussée à l'an %d ; cette année, les éditions de saison reviennent." % [date_text(), story_year(finale_year())])
	return out


# L'acte III, la Grande Finale et les fins.

## Les objectifs de l'acte III (« pour_passer » du dernier labo) sont-ils tous remplis ?
func acte3_ready() -> bool:
	if not is_last_lab():
		return false
	var goals: Array = lab_goals()
	return not goals.is_empty() and goals.all(func(g: Dictionary) -> bool: return bool(g["fait"]))


func _finale_reached() -> bool:
	return acte3_ready() and day >= _finale_open_day()


## Le jour où la Grande Finale s'ouvre si les objectifs de l'acte III sont remplis (repoussé d'un an par report).
func _finale_open_day() -> int:
	var dt: Array = (recit_cfg().get("finale", {}) as Dictionary).get("ouvre", [2, 60])
	return _recit_date([int(dt[0]) + finale_delay(), int(dt[1])])


## La Grande Finale est-elle ouverte (objectifs de l'acte III remplis et an 3 commencé) ? Une fois ouverte, elle le reste.
func finale_open() -> bool:
	return recit.has("finale") or _finale_reached()


## Le classement de la Grande Finale : voir `finale_result` (concours, plus bas).


## Les variétés obtenues sans curiosité (croisement, modification, variété ancienne) : le compte de la fin du
## Conservatoire, en attendant l'herbier des variétés réelles.
func varietes_fideles() -> int:
	return varietes.filter(func(v: Dictionary) -> bool: return not bool(v.get("curiosite", false)) and String(v.get("origine", "")) != "graines").size()


## La fin du récit (« id » de partie.json, « recit.fins »), "" tant que la Grande Finale n'est pas jugée.
func recit_ending() -> String:
	var r: Dictionary = finale_result()
	if not bool(r.get("jouee", false)):
		return ""
	for f: Dictionary in recit_cfg().get("fins", []):
		if _ending_ok(f.get("si", {}), r):
			return String(f["id"])
	return ""


func _ending_ok(si: Dictionary, r: Dictionary) -> bool:
	if bool(si.get("devant", false)) and not float(r.get("clairseve", 0.0)) > float(r.get("haute_culture", 0.0)):
		return false
	if si.has("voie") and not (voie_choisie and voie == String(si["voie"])):
		return false
	var ch: Dictionary = si.get("choix", {})
	for letter: String in ch.keys():
		if recit_choice(letter) != String(ch[letter]):
			return false
	if si.has("varietes") and varietes_fideles() < int(si["varietes"]):
		return false
	if si.has("prix_public") and bool(r.get("prix_public", false)) != bool(si["prix_public"]):
		return false
	return true


# ------------------------------------------- éditions du récit et saisons libres -----------------------------------
# Les éditions de partie.json (`concours.editions`) ont lieu certaines années (« an », « an_min », « an_max »,
# « sauf_an », comptées depuis l'an 1 = `annee_base`) ; à partir de `saisons_libres.des_l_an`, une édition de
# saison change de terrain chaque année (Prés, Sud, Montagne). La Grande Finale reprend les catégories fixes des
# autres éditions (« categories_de ») ; les éditions à « theme » ont en plus la catégorie du thème de l'année.

func editions() -> Array:
	return contest_cfg().get("editions", [])


func edition_by_id(id: String) -> Dictionary:
	for ed: Dictionary in editions():
		if String(ed["id"]) == id:
			return ed
	return {}


## L'année du récit (1 pour `annee_base`) de l'année `y`.
func story_year(y: int) -> int:
	return y - int(cfg.get("annee_base", 100)) + 1


## Les années dont la Grande Finale a été repoussée : objectifs de l'acte III pas remplis le jour où elle devait
## s'ouvrir (voir `_recit_week`).
func finale_delay() -> int:
	return int(recit.get("report", 0))


## L'année du calendrier des concours : l'année du récit, sauf quand la Grande Finale est repoussée. L'année qu'elle
## devait occuper rejoue alors le calendrier de l'année d'avant (les éditions de saison), et la Finale, puis les
## saisons libres, viennent d'autant plus tard.
func contest_year(y: int) -> int:
	var a: int = story_year(y)
	var fa: int = int((finale_edition().get("an", [3]) as Array)[0])
	if finale_delay() == 0 or a < fa:
		return a
	return maxi(fa - 1, a - finale_delay())


## L'édition a-t-elle lieu l'année `y` ?
func edition_held(ed: Dictionary, y: int) -> bool:
	var a: int = contest_year(y)
	if ed.has("an") and not a in (ed["an"] as Array).map(func(x: Variant) -> int: return int(x)):
		return false
	if a < int(ed.get("an_min", 1)) or a > int(ed.get("an_max", 1000000)):
		return false
	return not a in (ed.get("sauf_an", []) as Array).map(func(x: Variant) -> int: return int(x))


func free_cfg() -> Dictionary:
	return contest_cfg().get("saisons_libres", {})


## Les saisons libres ont-elles commencé l'année `y` (après la Grande Finale) ?
func is_free_year(y: int) -> bool:
	return contest_year(y) >= int(free_cfg().get("des_l_an", 4))


## Le terrain d'une édition de saison pendant les saisons libres : les Prés, Sablerive, Montcimes, l'un après l'autre
## selon l'année et la saison ({} pendant le récit, ou pour une édition sans saison). Le terrain change l'arène, la
## ville qui reçoit et sa planche, pas le climat : toutes les plantes poussent au climat de Clairsève.
func edition_terrain(ed: Dictionary, y: int) -> Dictionary:
	var sa: String = String(ed.get("saison", ""))
	var ts: Array = free_cfg().get("terrains", [])
	if sa == "" or ts.is_empty() or not is_free_year(y):
		return {}
	var k: int = maxi(0, (free_cfg().get("saisons", []) as Array).find(sa))
	return ts[(contest_year(y) + k) % ts.size()]


## L'édition telle qu'elle se tient l'année `y` : son titre de l'année (« titres »), et pendant les saisons libres
## le terrain qui tourne (arène, ville, hôte, planche).
func edition_for(ed: Dictionary, y: int) -> Dictionary:
	var r: Dictionary = ed.duplicate()
	var t: String = String((ed.get("titres", {}) as Dictionary).get(str(story_year(y)), ""))
	if t != "":
		r["titre"] = t
	var tr: Dictionary = edition_terrain(ed, y)
	if not tr.is_empty():
		for k: String in ["terrain", "ville", "hote", "arene", "planche", "accueil_jury"]:
			if tr.has(k):
				r[k] = tr[k]
		r["titre"] = "%s · %s" % [String(ed.get("titre", "")), String(tr.get("nom", ""))]
		r["libre"] = true
	return r


## L'arène (le lieu de la carte, par son « edition ») où se tient une édition.
func edition_arena(ed: Dictionary) -> String:
	return String(ed.get("arene", ed.get("id", "")))


## Les catégories d'une édition l'année `y` : les siennes, celles des éditions qu'elle reprend (la Finale : toutes les
## catégories fixes), et la catégorie du thème de l'année quand il est tiré.
func edition_categories(ed: Dictionary, y: int) -> Array:
	var raw: Dictionary = edition_by_id(String(ed.get("id", "")))
	if raw.is_empty():
		raw = ed
	var out: Array = (raw.get("categories", []) as Array).duplicate()
	for src: Variant in raw.get("categories_de", []):
		for c: Dictionary in edition_by_id(String(src)).get("categories", []):
			if not bool(c.get("tirage", false)):
				out.append(c)
	if bool(raw.get("theme", false)):
		var tc: Dictionary = theme_category(y)
		if not tc.is_empty():
			out.append(tc)
	# Une catégorie fixe à « prefixe » admet les espèces de ce genre.
	return out.map(func(c: Dictionary) -> Dictionary:
		if c.has("prefixe") and not c.has("especes"):
			var r: Dictionary = c.duplicate()
			r["especes"] = family_species({"prefixe": c["prefixe"]})
			return r
		return c)


## Les équipes rivales d'une édition : celles qu'elle nomme (« equipes », parmi les équipes et les équipes
## locales), ou toutes les villes rivales.
func teams_for(ed: Dictionary) -> Array:
	if not ed.has("equipes"):
		return teams()
	var all: Array = teams() + (contest_cfg().get("equipes_locales", []) as Array)
	var ids: Array = (ed["equipes"] as Array).map(func(x: Variant) -> String: return String(x))
	return all.filter(func(t: Dictionary) -> bool: return String(t["id"]) in ids)


## Les atouts d'une équipe l'année `y` : les siens ; pour Haute-Culture, plus sa progression de chaque année des
## saisons libres et le niveau de Nouvelle saison+.
func team_strengths(equipe: Dictionary, y: int) -> Dictionary:
	var at: Dictionary = (equipe.get("atouts", {}) as Dictionary).duplicate()
	if String(equipe.get("id", "haute_culture")) != "haute_culture":
		return at
	var years: int = maxi(0, contest_year(y) - int(free_cfg().get("des_l_an", 4)) + 1)
	for k: String in (free_cfg().get("progression", {}) as Dictionary).keys():
		at[k] = float(at.get(k, 0.0)) + float(free_cfg()["progression"][k]) * years
	var lv: int = ng_plus_level()
	for k: String in ((contest_cfg().get("nouvelle_saison_plus", {}) as Dictionary).get("atouts", {}) as Dictionary).keys():
		at[k] = float(at.get(k, 0.0)) + float(contest_cfg()["nouvelle_saison_plus"]["atouts"][k]) * lv
	return at


# ------------------------------------------------ le thème de l'année ----------------------------------------------

func themes() -> Array:
	return contest_cfg().get("themes", [])


## Le thème a-t-il été tiré ? Ève Aluation le tire au début de l'acte III (le labo du Jardin des Hespérides).
func theme_drawn() -> bool:
	return labo >= labs().size() - 1 and labs().size() >= 3


## Le thème de l'année `y` : pendant le récit, celui tiré au début de l'acte III, d'après la graine de la partie (un
## autre à chaque partie) ; pendant les saisons libres, un autre chaque année, jamais celui de l'année d'avant.
## {} avant le tirage.
func year_theme(y: int) -> Dictionary:
	var ts: Array = themes()
	if ts.is_empty() or (not theme_drawn() and not is_free_year(y)):
		return {}
	return ts[_theme_index(y)]


func _theme_index(y: int) -> int:
	var n: int = themes().size()
	var story: int = absi(weather * 2654435 + 977) % n
	if not is_free_year(y) or n < 2:
		return story
	var prev: int = _theme_index(y - 1)
	var k: int = absi(weather * 7919 + y * 104729 + 31) % (n - 1)
	return k if k < prev else k + 1


## La catégorie du thème de l'année `y` ({} sans thème) : sa mesure, sa famille, son jour, les entrées rivales.
func theme_category(y: int) -> Dictionary:
	var t: Dictionary = year_theme(y)
	if t.is_empty():
		return {}
	var c: Dictionary = {"id": "theme", "titre": "Le thème de l'année : %s" % String(t["titre"]), "theme_annee": String(t["id"]),
		"heros": String(t.get("heros", "Line")), "mesure": String(t["mesure"]), "consigne": String(t.get("texte", "")),
		"jour_jury": int(t.get("jour_jury", 172)), "rivales": t.get("rivales", [])}
	if t.has("taille_rivale"):
		c["taille_rivale"] = t["taille_rivale"]
	var fam: Dictionary = card("familles", String(t.get("famille", "toutes")))
	var esp: Array = family_species(fam)
	if not esp.is_empty():
		c["especes"] = esp
	return c


# ------------------------------------------------ le choix D ---------------------------------------------------------

## Le choix D du récit : "fidele", "audace", ou "" (pas encore fait). Lu dans le récit (`recit_choice("d")`), ou à
## défaut dans `concours.choix_d` (set_choice_d, pour un test).
func choice_d() -> String:
	var r: String = _norm_choice_d(recit_choice("d"))
	return r if r != "" else _norm_choice_d(concours.get("choix_d", null))


static func _norm_choice_d(v: Variant) -> String:
	if v == null:
		return ""
	if v is int or v is float:
		return ["fidele", "audace"][clampi(int(v), 0, 1)]
	var t: String = String(v).to_lower()
	if t.begins_with("fid"):
		return "fidele"
	if t.begins_with("aud"):
		return "audace"
	return ""


## Noter le choix D (pour la session récit-choix, ou un test) : "fidele" ou "audace".
func set_choice_d(v: String) -> void:
	concours["choix_d"] = _norm_choice_d(v)


## Le facteur du choix D sur la note brute d'une plante de Clairsève : justesse × (1 − distance) + originalité ×
## distance, avec les poids de l'option choisie (`recit.choix.d`, « ponderation » : fidèle, la justesse pèse plus ;
## audace, l'originalité). Distance à la moyenne de l'espèce, 0..1 (TreeSim.heredity_distance). Une curiosité ne
## concourt pas quand l'originalité pèse plus (l'audace). 1 sans choix.
func choice_factor(sim: TreeSim, dc: String = "") -> float:
	if dc == "" or sim == null:
		return 1.0
	var w: Dictionary = _recit_option("d", dc).get("ponderation", {})
	var wj: float = float(w.get("justesse", 1.0))
	var wo: float = float(w.get("originalite", 1.0))
	var d: Dictionary = ContestJury.species_distance(sim)
	if bool(d.get("curiosite", false)):
		return 0.0 if wo > wj else 1.0
	var dist: float = clampf(float(d.get("distance", 0.0)), 0.0, 1.0)
	return wj * (1.0 - dist) + wo * dist


# ------------------------------------------------ le prix du public, la Grande Finale ---------------------------------

## Ce que le public a vu d'une ville dans une édition : la somme des fleurs et des fruits mûrs de ses plantes
## présentées (ContestJury.spectacle). {nom: total}, Clairsève comprise.
func public_votes(y: int, ed: Dictionary) -> Dictionary:
	var out: Dictionary = {"Clairsève": 0.0}
	for cat: Dictionary in edition_categories(ed, y):
		var j: Dictionary = jury_result(contest_key(y, ed, cat))
		if not j.has("notes"):
			continue
		var ch: int = int(j.get("choix", -2))
		if ch >= 0:
			out["Clairsève"] = float(out["Clairsève"]) + float((j.get("mesures", {}) as Dictionary).get(str(ch), {}).get("public", 0.0))
		for t: Dictionary in jury_teams(j):
			out[String(t["nom"])] = float(out.get(String(t["nom"]), 0.0)) + float(t.get("public", 0.0))
	return out


## Le prix du public revient-il à Clairsève (à égalité, Clairsève) ? Faux sans plante présentée.
func public_prize(y: int, ed: Dictionary) -> bool:
	var v: Dictionary = public_votes(y, ed)
	var ours: float = float(v["Clairsève"])
	if ours <= 0.0:
		return false
	for k: String in v.keys():
		if k != "Clairsève" and float(v[k]) > ours:
			return false
	return true


## L'édition de la Grande Finale et son année ({} s'il n'y en a pas).
func finale_edition() -> Dictionary:
	for ed: Dictionary in editions():
		if bool(ed.get("finale", false)):
			return ed
	return {}


func finale_year() -> int:
	var ed: Dictionary = finale_edition()
	var an: Array = ed.get("an", [3])
	return int(cfg.get("annee_base", 100)) + int(an[0]) - 1 + finale_delay()


## Le résultat de la Grande Finale, que le récit lit pour choisir sa fin : {} tant que toutes ses catégories ne sont pas
## jugées, puis {jouee et termine (vrais), jugees, categories, total_gagne (Clairsève devant Haute-Culture au total),
## clairseve, haute_culture (totaux des notes), rang (de Clairsève parmi les villes), classement ([{nom, total}], du
## premier au dernier), prix_public, theme_gagne, medailles (premières places de Clairsève)}.
func finale_result() -> Dictionary:
	var ed: Dictionary = finale_edition()
	if ed.is_empty():
		return {}
	var y: int = finale_year()
	var tot: Array = edition_total(y, ed)
	if int(tot[2]) == 0 or int(tot[2]) < int(tot[3]):
		return {}
	var rows: Array = [{"nom": "Clairsève", "total": float(tot[0])}]
	for k: String in (tot[4] as Dictionary).keys():
		rows.append({"nom": k, "total": float(tot[4][k])})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["total"]) > float(b["total"]) or (float(a["total"]) == float(b["total"]) and String(a["nom"]) == "Clairsève"))
	var done_all: bool = true
	var hc: float = float((tot[4] as Dictionary).get("Haute-Culture", tot[1]))
	var medals: int = 0
	var theme_won: bool = false
	for cat: Dictionary in edition_categories(ed, y):
		var j: Dictionary = jury_result(contest_key(y, ed, cat))
		if int(j.get("rang", 0)) == 1 and int(j.get("choix", -2)) >= 0:
			medals += 1
			if String(cat["id"]) == "theme":
				theme_won = true
	return {"jouee": true, "termine": done_all, "jugees": int(tot[2]), "categories": int(tot[3]), "total_gagne": float(tot[0]) > hc,
		"clairseve": float(tot[0]), "haute_culture": hc, "rang": rows.map(func(r: Dictionary) -> String: return String(r["nom"])).find("Clairsève") + 1, "classement": rows, "prix_public": done_all and public_prize(y, ed),
		"theme_gagne": theme_won, "medailles": medals}


# ------------------------------------------------ les défis de saison ------------------------------------------------

## Les défis de saison de l'année `y` (pendant les saisons libres) : [{id, titre, reputation, reussi}].
func season_challenges(y: int) -> Array:
	if not is_free_year(y):
		return []
	var got: Dictionary = concours.get("defis", {})
	return (free_cfg().get("defis", []) as Array).map(func(d: Dictionary) -> Dictionary:
		var r: Dictionary = d.duplicate()
		r["reussi"] = got.has("%d:%s" % [y, String(d["id"])])
		return r)


## Après un jury présenté : les défis de saison qu'il remplit (une fois par année), réputation et journal.
func _check_challenges(key: String) -> void:
	var j: Dictionary = jury_result(key)
	var y: int = int(key.get_slice(":", 0))
	if not is_free_year(y) or int(j.get("rang", 0)) != 1 or int(j.get("choix", -2)) < 0:
		return
	if not concours.has("defis") or not concours["defis"] is Dictionary:
		concours["defis"] = {}
	var p: Dictionary = plant(int(j["choix"]))
	for d: Dictionary in free_cfg().get("defis", []):
		var k: String = "%d:%s" % [y, String(d["id"])]
		if (concours["defis"] as Dictionary).has(k):
			continue
		var ok: bool = false
		match String(d.get("type", "")):
			"sans_modif":
				ok = edits_in_year(y) == 0
			"arbre_plante":
				ok = not p.is_empty() and not bool(p.get("lit", false)) and int(p.get("debut", 0)) > 0 and category(String(p["espece"])) in ["Fruitiers", "Feuillus", "Résineux"]
			"theme":
				ok = key.get_slice(":", 2) == "theme"
		if ok:
			concours["defis"][k] = day
			gain_reputation(int(d.get("reputation", 0)))
			journal.append("%s : défi de saison réussi, « %s ». +%d réputation." % [date_text(), String(d["titre"]), int(d.get("reputation", 0))])


## Les modifications de génome faites pendant l'année `y`.
func edits_in_year(y: int) -> int:
	var n: int = 0
	var spw: int = int(cfg.get("jours_semaine", 7))
	for wk: String in modifs.keys():
		if year_of((int(wk) - 1) * spw) == y:
			n += int(modifs[wk])
	return n


# ------------------------------------------------ la Nouvelle saison+ ------------------------------------------------

func ng_plus_level() -> int:
	return int(concours.get("ng_plus", 0))


## L'herbier : les variétés obtenues dans cette partie et celles gardées des parties d'avant (Nouvelle saison+),
## [{nom, espece, origine}] ; `concours.herbier` s'il a été rempli autrement.
func herbier() -> Array:
	var out: Array = (concours.get("herbier", []) as Array).duplicate()
	var seen: Dictionary = {}
	for h: Dictionary in out:
		seen["%s|%s" % [String(h.get("espece", "")), String(h.get("nom", ""))]] = true
	for v: Dictionary in varietes:
		var k: String = "%s|%s" % [String(v.get("espece", "")), String(v.get("nom", ""))]
		if not seen.has(k):
			seen[k] = true
			out.append({"nom": String(v.get("nom", "")), "espece": String(v.get("espece", "")), "origine": String(v.get("origine", "croisement"))})
	return out


## Les médailles : celles des parties d'avant et les premières places de celle-ci, [{cle, titre, annee}].
func medals() -> Array:
	var out: Array = (concours.get("medailles", []) as Array).duplicate()
	for key: String in (_contest_data()["jury"] as Dictionary).keys():
		var j: Dictionary = concours["jury"][key]
		if int(j.get("rang", 0)) == 1 and int(j.get("choix", -2)) >= 0:
			out.append({"cle": key, "titre": String(_contest_def(key)["categorie"].get("titre", "")), "annee": story_year(int(key.get_slice(":", 0)))})
	return out


## La Nouvelle saison+ : une partie neuve, sur une autre météo, qui garde l'herbier et les médailles et recommence le
## récit avec une Haute-Culture plus forte d'entrée (un niveau de plus).
func new_game_plus() -> AtelierState:
	var s: AtelierState = AtelierState.new_game(weather * 31 + 7)
	s.save_path = save_path
	s.concours["ng_plus"] = ng_plus_level() + 1
	s.concours["herbier"] = herbier()
	s.concours["medailles"] = medals()
	s.journal.append("Nouvelle saison+ (niveau %d) : l'herbier (%d variétés) et les médailles (%d) sont gardés ; Haute-Culture revient plus forte." % [int(s.concours["ng_plus"]), (s.concours["herbier"] as Array).size(), (s.concours["medailles"] as Array).size()])
	return s

