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
## La cagette du Marché : espèce -> fruits mûrs récoltés, pas encore vendus ni livrés.
var cagette: Dictionary = {}
## Parmi elles, celles récoltées hors de la pleine saison de leur espèce (elles se vendent plus cher) : espèce -> nombre.
var cagette_hors: Dictionary = {}
## Les ventes au Marché : [{j, espece, n, credits}].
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
		return [["arroser", "Arroser"], ["pailler", "Pailler"], ["recolter", "Récolter"], ["garder_graines", "Garder des graines"], ["arracher", "Arracher"]]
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
		var m: Dictionary = ContestJury.measure(ContestJury.KIND_GARDEN, sim)
		var ripe: int = int((m["mesures"] as Dictionary).get("murs", 0))
		if ripe <= 0:
			return "Rien de mûr à récolter."
		_to_cagette(String(p["espece"]), ripe)  # les fruits vont dans la cagette, on les vend au Marché
		stock[String(p["espece"])] = int(stock.get(String(p["espece"]), 0)) + 1  # Line garde des graines
		journal.append("%s : récolte de %d %s, dans la cagette du Marché." % [date_text(), ripe, market_plural(String(p["espece"]))])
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
		_judge_day(day + d + 1)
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
	# Le Marché, au bilan (pas au journal) : les commandes livrables, sinon la cagette qui attend.
	var market_lines: Array = orders_ready().map(func(q: Dictionary) -> String: return "Au Marché, de quoi livrer : %s" % String(q["texte"]))
	if market_lines.is_empty() and cagette_total() > 0:
		market_lines.append("La cagette attend au Marché : %d pièce%s à vendre." % [cagette_total(), "s" if cagette_total() > 1 else ""])
	return {"semaine": week() - 1, "titre": head, "tmin": tmin, "tmax": tmax, "lignes": lines, "demandes": reqs + juries + market_lines, "genes": gains, "labo": lab_msg}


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
	if not r.has("avant"):
		return 1 << 30  # sans date limite
	var d: int = int(r["avant"]) - int(cfg.get("jour_depart", 0))
	return d if d >= 0 else d + DAYS_PER_YEAR


func _check_requests() -> Array:
	var msgs: Array = []
	for r: Dictionary in cfg.get("demandes", []):
		var id: String = String(r["id"])
		if done.has(id) or day > _request_deadline(r) + int(cfg.get("jours_semaine", 7)):
			continue
		if r.has("livrer"):
			continue  # une demande de marchand se livre depuis la cagette (deliver)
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
	return "%s n°%d" % [seed_name(key) if named else ContestEdition.common_name(String(p["espece"])), id]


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
	if credits < int(cfg.get("prix_modification", 10)):
		return "Pas assez de crédits (il en faut %d)." % int(cfg.get("prix_modification", 10))
	return ""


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
	credits -= int(cfg.get("prix_modification", 10))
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
		out.append({"texte": String(g.get("texte", "")), "fait": have >= need, "compte": ("%d / %d" % [mini(have, need), need]) if need > 1 else ""})
	return out


func _goal_count(g: Dictionary) -> int:
	var origine: String = String(g.get("origine", ""))
	match String(g.get("type", "")):
		"etudes":
			return etudes.size()
		"varietes":
			var esp: String = String(g.get("espece", ""))
			return varietes.filter(func(v: Dictionary) -> bool: return String(v.get("origine", "")) == origine and not bool(v.get("curiosite", false)) and (esp == "" or String(v.get("espece", "")) == esp)).size()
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
			return (genes.get("jalons", {}) as Dictionary).keys().filter(func(k: String) -> bool: return k == id or k.begins_with(id + ":")).size()
		"demandes":
			var ou: String = String(g.get("ou", ""))
			var ids: Array = (cfg.get("demandes", []) as Array).filter(func(r: Dictionary) -> bool: return ou == "" or String(r.get("ou", "mairie")) == ou).map(func(r: Dictionary) -> String: return String(r["id"]))
			return done.keys().filter(func(k: String) -> bool: return k in ids).size()
		"ventes":
			return market_earnings_since(labo_debut)
		"semis":
			return plants.filter(func(p: Dictionary) -> bool: return String(variety(String(p.get("variete", ""))).get("origine", "")) == origine).size()
		"trait_marque":
			var seuil: float = float(g.get("seuil", 1.5))
			return varietes.filter(func(v: Dictionary) -> bool:
				# Des graines gardées ne sont pas une variété obtenue : elles ne comptent pas.
				if (origine != "" and String(v.get("origine", "")) != origine) or bool(v.get("curiosite", false)) or String(v.get("origine", "")) == "graines":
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


## En fin de semaine : si tout est fait, on passe au labo suivant. Renvoie le message du journal, ou "".
func _check_lab() -> String:
	if not lab_ready():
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
	return ""


## La planche peinte du labo courant (« planche », ou « planches » par voie) ; "" : celle de l'atelier.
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
			(genes["nouvelles"] as Array).append("Trouvaille : %s porte un caractère remarquable, « %s » (%s). Ouvre-le dans l'arbre des gènes pour pouvoir le modifier dans l'éditeur de génome." % [nom, String(a["label"]).to_lower(), String(a["plus"] if v > 0.0 else a["moins"])])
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
	if int((parc.get("recoltes", {}) as Dictionary).get(id, -1)) == year_of(day):
		return "Graines déjà récoltées cette année sur cet arbre : reviens l'an prochain."
	if time_left(parc_hero()) < cost("graines_anciennes"):
		return "%s n'a plus le temps cette semaine." % parc_hero()
	return ""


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
		txt = ContestEdition.forecast_text(kind, ms).replace("le jour du jury", "le " + date_text(target))
	return {"texte": txt, "mesures": ms, "median": forks[order[n / 2]] if n > 0 else null}


## Une copie de la plante pour la vue 3D : même passé, même avenir que la partie, mais rien ne revient dans la partie.
func copy_for_view(id: int) -> TreeSim:
	var sim: TreeSim = sims.get(id)
	return null if sim == null else sim.fork_weather(weather)


# ------------------------------------------------ marché -----------------------------------------
# Le Marché de Clairsève (partie.json, « marche ») : récolter remplit la cagette ; au Marché, on vend (prix par espèce,
# plus cher hors de la pleine saison) ou on livre les demandes des marchands. Réglages de jeu, pas des faits.

func market() -> Dictionary:
	return cfg.get("marche", {})


func _market_entry(espece: String) -> Dictionary:
	var m: Dictionary = market()
	return (m.get("prix", {}) as Dictionary).get(species_of(espece), m.get("prix_defaut", {"prix": 1, "par": 1}))


## Le nom au pluriel d'une espèce au Marché (« tomates »).
func market_plural(espece: String) -> String:
	return String(_market_entry(espece).get("pluriel", ContestEdition.common_name(species_of(espece)).to_lower()))


## Met `n` fruits récoltés aujourd'hui dans la cagette ; le prix se fixe à la récolte (pleine saison ou hors saison).
func _to_cagette(espece: String, n: int) -> void:
	var k: String = species_of(espece)
	cagette[k] = int(cagette.get(k, 0)) + n
	if String(market_price(k)["saison"]) == "hors":
		cagette_hors[k] = int(cagette_hors.get(k, 0)) + n


## Fruits d'une espèce récoltés hors saison, encore dans la cagette.
func off_season_count(espece: String) -> int:
	var k: String = species_of(espece)
	return mini(int(cagette_hors.get(k, 0)), int(cagette.get(k, 0)))


## Retire `n` fruits de la cagette ; `hors_first` : d'abord ceux récoltés hors saison. Renvoie combien l'étaient.
func _take_cagette(k: String, n: int, hors_first: bool) -> int:
	var h: int = off_season_count(k)
	var base: int = int(cagette.get(k, 0)) - h
	var from_h: int = mini(n, h) if hors_first else maxi(0, n - base)
	cagette[k] = int(cagette.get(k, 0)) - n
	cagette_hors[k] = h - from_h
	return from_h


## Ce qu'il y a dans la cagette : [espèce] (triées), celles qui en ont au moins un.
func cagette_species() -> Array:
	var out: Array = cagette.keys().filter(func(k: String) -> bool: return int(cagette[k]) > 0)
	out.sort()
	return out


## Le prix d'une espèce au jour `g` (aujourd'hui par défaut) : {prix (crédits par lot), par (pièces par lot), saison
## (« pleine », « hors », ou "" sans fenêtre), debut, fin (jours de l'année de la pleine saison)}.
func market_price(espece: String, g: int = -1) -> Dictionary:
	var e: Dictionary = _market_entry(espece)
	var base: int = int(e.get("prix", 1))
	var out: Dictionary = {"prix": base, "par": maxi(1, int(e.get("par", 1))), "saison": "", "base": base, "hors": base}
	var ps: Array = e.get("pleine_saison", [])
	if ps.size() == 2:
		var d: int = doy_of(day if g < 0 else g)
		var a: int = int(ps[0])
		var b: int = int(ps[1])
		var full: bool = (d >= a and d <= b) if a <= b else (d >= a or d <= b)
		out["saison"] = "pleine" if full else "hors"
		out["debut"] = a
		out["fin"] = b
		out["hors"] = roundi(float(base) * float(market().get("bonus_hors_saison", 2.0)))
		if not full:
			out["prix"] = out["hors"]
	return out


## Ce que rapporte la vente de `n` pièces (toute la cagette de l'espèce si n < 0) : {lots, pieces, hors, credits}.
## Le prix est celui du jour de la récolte : les fruits récoltés hors saison (vendus d'abord) au prix hors saison, les
## autres au prix de pleine saison, par lots entiers.
func sale_quote(espece: String, n: int = -1) -> Dictionary:
	var have: int = int(cagette.get(species_of(espece), 0))
	n = have if n < 0 else mini(n, have)
	var pr: Dictionary = market_price(espece)
	var par: int = int(pr["par"])
	var lots: int = n / par
	var pieces: int = lots * par
	var h: int = mini(off_season_count(espece), pieces)
	return {"lots": lots, "pieces": pieces, "hors": h, "credits": (h * int(pr["hors"]) + (pieces - h) * int(pr["base"])) / par}


## Vendre au Marché `n` pièces d'une espèce de la cagette (toutes si n < 0), par lots entiers. Renvoie "" ou la raison.
func sell(espece: String, n: int = -1) -> String:
	var k: String = species_of(espece)
	if int(cagette.get(k, 0)) <= 0:
		return "Il n'y a pas de %s dans la cagette." % market_plural(k)
	var q: Dictionary = sale_quote(k, n)
	if int(q["lots"]) <= 0:
		return "Il faut %d %s pour un lot." % [int(market_price(k)["par"]), market_plural(k)]
	_take_cagette(k, int(q["pieces"]), true)
	credits += int(q["credits"])
	ventes.append({"j": day, "espece": k, "n": int(q["pieces"]), "credits": int(q["credits"])})
	journal.append("%s : vente au Marché de %d %s, %d crédits." % [date_text(), int(q["pieces"]), market_plural(k), int(q["credits"])])
	return ""


## Les crédits gagnés en vendant au Marché depuis le jour `g`.
func market_earnings_since(g: int) -> int:
	var n: int = 0
	for v: Dictionary in ventes:
		if int(v.get("j", 0)) >= g:
			n += int(v.get("credits", 0))
	return n


func _request(id: String) -> Dictionary:
	for r: Dictionary in cfg.get("demandes", []):
		if String(r["id"]) == id:
			return r
	return {}


## Ce qu'une demande de marchand prendrait dans la cagette : {espèce: nombre}, ou {} s'il n'y a pas assez.
func delivery_take(r: Dictionary) -> Dictionary:
	var liv: Dictionary = r.get("livrer", {})
	var n: int = int(liv.get("n", 1))
	if liv.has("espece"):
		var k: String = String(liv["espece"])
		return {k: n} if int(cagette.get(k, 0)) >= n else {}
	var want: int = int(liv.get("especes", 1))
	var ok: Array = cagette_species().filter(func(k: String) -> bool: return int(cagette[k]) >= n)
	if ok.size() < want:
		return {}
	ok.sort_custom(func(a: String, b: String) -> bool: return int(cagette[a]) > int(cagette[b]) or (int(cagette[a]) == int(cagette[b]) and a < b))
	var out: Dictionary = {}
	for k: String in ok.slice(0, want):
		out[k] = n
	return out


## Où en est la cagette pour une demande de marchand, en une ligne (« dans la cagette : 8 / 20 tomates »).
func delivery_progress(r: Dictionary) -> String:
	var liv: Dictionary = r.get("livrer", {})
	var n: int = int(liv.get("n", 1))
	if liv.has("espece"):
		return "dans la cagette : %d / %d %s" % [mini(int(cagette.get(String(liv["espece"]), 0)), n), n, market_plural(String(liv["espece"]))]
	var want: int = int(liv.get("especes", 1))
	var have: int = cagette_species().filter(func(k: String) -> bool: return int(cagette[k]) >= n).size()
	return "dans la cagette : %d / %d légumes avec au moins %d pièces" % [mini(have, want), want, n]


## Comment remplir une commande de marchand, en une phrase concrète, et où aller : {texte, lieu} (lieu : une zone
## du jardin, « grainotheque », ou "" quand il n'y a qu'à livrer).
func order_hint(r: Dictionary) -> Dictionary:
	var liv: Dictionary = r.get("livrer", {})
	var n: int = int(liv.get("n", 1))
	if not delivery_take(r).is_empty():
		return {"texte": "La cagette a de quoi livrer : clique sur « Livrer ».", "lieu": ""}
	if not liv.has("espece"):
		var veg: Array = live_plants().filter(func(p: Dictionary) -> bool: return place_hero(String(p["lieu"])) == "Line" and String(p["lieu"]) in ["potager", "serre"])
		return {"texte": "Il faut %d légumes différents, au moins %d de chaque : sème plusieurs légumes au potager, puis récolte-les mûrs." % [int(liv.get("especes", 1)), n], "lieu": "potager" if veg.is_empty() else String(veg[0]["lieu"])}
	var sp: String = String(liv["espece"])
	var name: String = market_plural(sp)
	var growing: Array = live_plants().filter(func(p: Dictionary) -> bool: return String(p["espece"]) == sp)
	var in_box: int = int(cagette.get(sp, 0))
	if not growing.is_empty():
		return {"texte": "%d plant%s au jardin, %d dans la cagette : récolte les %s mûres (bouton Récolter de la plante), elles vont dans la cagette." % [growing.size(), "s" if growing.size() > 1 else "", in_box, name], "lieu": String(growing[0]["lieu"])}
	var packets: int = 0
	for k: String in stock.keys():
		if species_of(k) == sp:
			packets += int(stock[k])
	if packets > 0:
		return {"texte": "Aucun plant de %s au jardin : sème-en au potager (%d sachet%s à la grainothèque)." % [name, packets, "s" if packets > 1 else ""], "lieu": "potager"}
	return {"texte": "Plus aucune graine de %s à la grainothèque ni de plant au jardin : cette commande ne peut pas être remplie." % name, "lieu": ""}


## Les commandes de marchands qu'on peut livrer tout de suite.
func orders_ready() -> Array:
	return requests("marche").filter(func(q: Dictionary) -> bool: return String(q["etat"]) == "en cours" and not delivery_take(q).is_empty())


## Le nombre de pièces dans la cagette.
func cagette_total() -> int:
	var t: int = 0
	for k: String in cagette.keys():
		t += int(cagette[k])
	return t


## Livrer une demande de marchand depuis la cagette. Renvoie "" ou la raison du refus.
func deliver(id: String) -> String:
	var r: Dictionary = _request(id)
	if r.is_empty() or not r.has("livrer"):
		return "Demande introuvable."
	if done.has(id):
		return "Demande déjà livrée."
	if day > _request_deadline(r):
		return "Trop tard : la date est passée."
	var take: Dictionary = delivery_take(r)
	if take.is_empty():
		return "Pas assez dans la cagette (%s)." % delivery_progress(r)
	for k: String in take.keys():
		_take_cagette(k, int(take[k]), false)  # une livraison prend d'abord les fruits de pleine saison
	done[id] = day
	var rew: Dictionary = r.get("recompense", {})
	credits += int(rew.get("credits", 0))
	gain_reputation(int(rew.get("reputation", 0)))
	journal.append("%s : demande livrée au Marché : %s (+%d crédits)" % [date_text(), String(r["texte"]), int(rew.get("credits", 0))])
	_award("demande", String(r.get("heros", "Line")), String(r["texte"]), id)
	for m: String in _take_gene_news():
		journal.append(m)
	return ""


# -------------------------------------------- sauvegarde -----------------------------------------

func to_dict() -> Dictionary:
	var d: Dictionary = {"version": 1, "weather": weather, "day": day, "credits": credits, "reputation": reputation, "used": used, "stock": stock, "plants": plants, "next_id": next_id, "done": done, "journal": journal, "serre_log": serre_log, "varietes": varietes, "etudes": etudes, "genes": genes, "labo": labo, "voie": voie, "voie_choisie": voie_choisie, "labo_debut": labo_debut, "modifs": modifs, "parc": parc}
	d["cagette"] = cagette
	d["cagette_hors"] = cagette_hors
	d["ventes"] = ventes
	d["concours"] = concours
	return d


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
	# Parties d'avant le Marché : la cagette est vide, aucune vente (JSON relit les nombres en flottants).
	var cg: Variant = d.get("cagette", {})
	if cg is Dictionary:
		for k: String in (cg as Dictionary).keys():
			s.cagette[k] = int(cg[k])
	var ch: Variant = d.get("cagette_hors", {})
	if ch is Dictionary:
		for k: String in (ch as Dictionary).keys():
			s.cagette_hors[k] = int(ch[k])
	var vt: Variant = d.get("ventes", [])
	if vt is Array:
		s.ventes = vt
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
	for ed: Dictionary in contest_cfg().get("editions", []):
		if not edition_open(ed):
			continue
		for cat: Dictionary in ed.get("categories", []):
			# L'édition de l'année, tant que son jury est à venir ou jugé depuis moins de 60 jours ; sinon (ou si
			# l'édition s'est ouverte après son jury, sans rien juger), celle de l'an prochain.
			var g0: int = game_day(y, int(cat["jour_jury"]))
			var judged: bool = (_contest_data()["jury"] as Dictionary).has(contest_key(y, ed, cat))
			var yy: int = y if day < g0 or (judged and g0 + 60 >= day) else y + 1
			var key: String = contest_key(yy, ed, cat)
			var g: int = game_day(yy, int(cat["jour_jury"]))
			var j: Dictionary = (_contest_data()["jury"] as Dictionary).get(key, {})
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
	if esp.is_empty():
		return live_plants().filter(func(p: Dictionary) -> bool: return plant_age_years(p) <= amax)
	return live_plants().filter(func(p: Dictionary) -> bool: return String(p["espece"]) in esp and plant_age_years(p) <= amax)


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
func rival_sim(cat: Dictionary, y: int, graine: int = -1, rivale: Dictionary = {}) -> TreeSim:
	var r: Dictionary = rivale if not rivale.is_empty() else cat.get("rivale", {})
	var sim: TreeSim = TreeSim.new()
	var idx: int = sim.find_species(String(r.get("espece", "")))
	if idx < 0:
		return null
	sim.set_species(idx)
	var gr: int = graine if graine >= 0 else int(r.get("graine", 1))
	# Ses plantes varient comme celles de l'atelier : valeurs génétiques tirées comme pour une graine de la grainothèque.
	sim.set_breeding(draw_values(String(r["espece"]), "", gr))
	sim.reset(gr)
	var age: int = int(r.get("age", 0))
	sim.reseed_weather_at(weather, y - age)
	if sim.is_bed():
		ContestJury._grow_bed(sim, r, int(cat["jour_jury"]))
	else:
		# Carte « taille_rivale » (la symétrie) : Haute-Culture réduit la couronne au cœur de l'hiver de l'année du jury.
		var cut: float = float((cat.get("critere", {}) as Dictionary).get("taille_rivale", 0.0))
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
		if ed_id != "" and String(e["edition"]["id"]) != ed_id:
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
	return ContestJury.measure(String(cat.get("type", ContestJury.KIND_BLOOM)), sim)


## Le jour `g` de la partie : le jury passe dans les catégories dont c'est le jour (mesures gardées ; le choix
## de la plante présentée vient après, dans le bilan).
func _judge_day(g: int) -> void:
	var y: int = year_of(g)
	for ed: Dictionary in contest_cfg().get("editions", []):
		if not edition_open(ed):
			continue
		for cat0: Dictionary in ed.get("categories", []):
			if game_day(y, int(cat0["jour_jury"])) != g:
				continue
			var key: String = contest_key(y, ed, cat0)
			var jury: Dictionary = _contest_data()["jury"]
			if jury.has(key):
				continue
			var cat: Dictionary = resolve_cat(y, ed, cat0)
			var res: Dictionary = {"jour": g, "mesures": {}, "choix": -1, "nouveau": true, "theme": String(cat.get("titre", "")) if cat.has("critere") else ""}
			for id: Variant in contest_candidates(key, cat):
				var sim: TreeSim = sims.get(int(id))
				if sim == null:
					continue
				var m: Dictionary = contest_measure(cat, sim)
				(res["mesures"] as Dictionary)[str(int(id))] = {"raw": float(m["raw"]), "resume": String(m["resume"])}
			# Haute-Culture cultive elle aussi plusieurs plantes et présente la meilleure.
			var rm: Dictionary = {"raw": 0.0, "resume": ""}
			for r: Dictionary in rival_entries(cat):
				for gr: Variant in rival_seeds(cat, r):
					var rs: TreeSim = rival_sim(cat, y, int(gr), r)
					if rs == null:
						continue
					var m2: Dictionary = contest_measure(cat, rs)
					if float(m2["raw"]) > float(rm["raw"]) or String(rm["resume"]) == "":
						rm = m2
			res["rival"] = {"raw": float(rm["raw"]), "resume": String(rm["resume"])}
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
			out.append("%s : jury de « %s » (%s). Aucune plante de Clairsève inscrite : Haute-Culture l'emporte." % [date_text(int(j["jour"])), t, String(e["edition"].get("titre", ""))])
		else:
			out.append("%s : jury de « %s » (%s). Choisis la plante à présenter." % [date_text(int(j["jour"])), t, String(e["edition"].get("titre", ""))])
	return out


## Édition et catégorie d'une clé "<année>:<édition>:<catégorie>".
func _contest_def(key: String) -> Dictionary:
	var parts: PackedStringArray = key.split(":")
	for ed: Dictionary in contest_cfg().get("editions", []):
		if String(ed["id"]) != parts[1]:
			continue
		for cat: Dictionary in ed.get("categories", []):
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


func _score(key: String, id: int) -> void:
	var j: Dictionary = concours["jury"][key]
	var ours: float = float((j["mesures"] as Dictionary).get(str(id), {}).get("raw", 0.0)) if id >= 0 else 0.0
	var notes: Array = ContestJury.scores([ours, float(j["rival"]["raw"])])
	j["choix"] = id
	j["notes"] = notes
	var e: Dictionary = _contest_def(key)
	var cat: Dictionary = e["categorie"]
	var first: bool = id >= 0 and float(notes[0]) >= float(notes[1]) and ours > 0.0
	j["rang"] = 1 if first else 2
	if id < 0:
		return
	var rew: Dictionary = (contest_cfg().get("recompenses", {}) as Dictionary).get("premier" if first else "second", {})
	credits += int(rew.get("credits", 0))
	var rank0: int = rank_index()
	reputation += int(rew.get("reputation", 0))
	var hero: String = String(cat.get("heros", "Line"))
	if first:
		_award("medaille", hero, "%s (%s)" % [String(cat.get("titre", "")), plant_name(id)], key)
	journal.append("%s : « %s », %s présente %s. Clairsève %d, Haute-Culture %d : %s. +%d crédits, +%d réputation." % [
		date_text(int(j["jour"])), String(cat.get("titre", "")), hero, plant_name(id), roundi(float(notes[0])), roundi(float(notes[1])),
		"première place" if first else "deuxième place", int(rew.get("credits", 0)), int(rew.get("reputation", 0))])
	_note_rank(rank0)


# ------------------------------------------------ rangs de jardinier --------------------------------------------
# La réputation (demandes, concours) fait monter de rang (partie.json, `rangs` : seuil et nom).

func ranks() -> Array:
	return cfg.get("rangs", [{"seuil": 0, "titre": "Semis"}])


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


## Gagner de la réputation (une ligne de journal quand le rang monte).
func gain_reputation(n: int) -> void:
	var k0: int = rank_index()
	reputation += n
	_note_rank(k0)


func _note_rank(k0: int) -> void:
	var k: int = rank_index()
	if k > k0:
		journal.append("%s : nouveau rang de jardinier, %s (%d de réputation)." % [date_text(), rank_title(k), reputation])


## Le total d'une édition (année, édition) sur les catégories jugées : [Clairsève, Haute-Culture, jugées, total].
func edition_total(y: int, ed: Dictionary) -> Array:
	var a: float = 0.0
	var b: float = 0.0
	var n: int = 0
	for cat: Dictionary in ed.get("categories", []):
		var j: Dictionary = jury_result(contest_key(y, ed, cat))
		if j.has("notes"):
			a += float(j["notes"][0])
			b += float(j["notes"][1])
			n += 1
	return [a, b, n, (ed.get("categories", []) as Array).size()]
