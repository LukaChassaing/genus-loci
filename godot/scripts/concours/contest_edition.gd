class_name ContestEdition
extends RefCounted
## Une édition du concours : lit sa définition (godot/data/concours/*.json), fait concourir notre ville et
## Haute-Culture avec la même météo et le même jury (ContestJury), et prévoit une entrée avec le simulateur.
##
## Le simulateur (§5 du doc) ne connaît pas la météo de l'année : il fait pousser la même plante sous plusieurs
## autres tirages de météo (TreeSim.reseed_weather). C'est ce qui le rend utile sans le rendre infaillible.

const DEFAULT_PATH: String = "res://data/concours/edition_ete.json"
## Réglage de jeu : base des graines de météo des années simulées par le simulateur (distinctes des vraies).
const FORECAST_SEED_BASE: int = 900000

var data: Dictionary = {}


static func load_edition(path: String = DEFAULT_PATH) -> ContestEdition:
	var e: ContestEdition = ContestEdition.new()
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Concours : édition introuvable %s" % path)
		return e
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		e.data = parsed
	return e


func epreuves() -> Array:
	return data.get("epreuves", [])


func epreuve(id: String) -> Dictionary:
	for ep: Dictionary in epreuves():
		if String(ep["id"]) == id:
			return ep
	return {}


func city() -> String:
	return String(data.get("ville", "Clairsève"))


func rival() -> String:
	return String(data.get("rivale", "Haute-Culture"))


## L'entrée de notre ville par défaut pour une épreuve (avant tout choix du joueur).
func default_entry(ep: Dictionary) -> Dictionary:
	var e: Dictionary = {"graine": int(ep.get("graine", 1))}
	if ep.has("candidats"):
		e["espece"] = String((ep["candidats"] as Array)[0])
	else:
		e["espece"] = String(ep["espece"])
	if String(ep["type"]) == ContestJury.KIND_GARDEN:
		e["semis"] = int(ep.get("semis_defaut", ep.get("semis_min", 90)))
		e["arroser"] = false
		e["pailler"] = false
	return e


## Prévision du simulateur : la même entrée sous `n` autres tirages de météo.
## Renvoie {mesures: Array de Dictionary (ContestJury.measure), texte: String}.
func forecast(ep: Dictionary, entry: Dictionary, n: int = -1) -> Dictionary:
	if n <= 0:
		n = int(data.get("tirages_prevision", 5))
	var kind: String = String(ep["type"])
	var out: Array = []
	for k: int in n:
		var sim: TreeSim = ContestJury.grow(ep, entry, FORECAST_SEED_BASE + k)
		out.append(ContestJury.measure(kind, sim))
	return {"mesures": out, "texte": forecast_text(kind, out)}


## Ce qu'on compte sur une planche, selon l'organe récolté (« organ » de get_produce_traits) : [aucun, un, plusieurs].
static func produce_words(organ: String) -> Array:
	match organ:
		"fruit", "":
			return ["aucun fruit mûr", "fruit mûr", "fruits mûrs"]
		"pod":
			return ["aucune gousse mûre", "gousse mûre", "gousses mûres"]
	return ["aucun pied prêt à récolter", "pied prêt à récolter", "pieds prêts à récolter"]


static func forecast_text(kind: String, ms: Array, organ: String = "fruit") -> String:
	var n: int = ms.size()
	if n == 0:
		return ""
	var head: String = "Sur %d années simulées : " % n
	match kind:
		ContestJury.KIND_BLOOM:
			var full: int = 0
			var vals: Array = []
			for m: Dictionary in ms:
				var b: float = float((m["mesures"] as Dictionary).get("floraison", 0.0))
				vals.append(b)
				if b >= 0.6:
					full += 1
			vals.sort()
			return head + "en pleine fleur %d fois sur %d le jour du jury (floraison de %d à %d %%)." % [full, n, int(round(100.0 * vals[0])), int(round(100.0 * vals[n - 1]))]
		ContestJury.KIND_GARDEN:
			var ripe: Array = []
			for m: Dictionary in ms:
				ripe.append(int((m["mesures"] as Dictionary).get("murs", 0)))
			ripe.sort()
			var w: Array = produce_words(organ)
			if ripe[n - 1] == 0:
				return head + "%s le jour du jury." % String(w[0])
			return head + "de %d à %d %s le jour du jury (médiane %d)." % [ripe[0], ripe[n - 1], String(w[2]), ripe[n / 2]]
	return head + String((ms[0] as Dictionary)["resume"])


## Le jour du concours : la vraie météo de l'année (`weather_seed`), la même pour les deux villes.
## `ours` : id d'épreuve -> entrée de notre ville (les épreuves absentes prennent l'entrée par défaut).
## Renvoie {epreuves: [{id, titre, heros, lignes: [{ville, entree, raw, resume, note}], gagnant}],
##          totaux: {ville: points}, classement: [ville...], gagnant: ville, meteo: weather_seed}.
func run(ours: Dictionary, weather_seed: int) -> Dictionary:
	var cities: Array = [city(), rival()]
	var totals: Dictionary = {}
	for c: String in cities:
		totals[c] = 0.0
	var rows: Array = []
	for ep: Dictionary in epreuves():
		var id: String = String(ep["id"])
		var entries: Array = [ours.get(id, default_entry(ep)), ep["concordia"]]
		var ms: Array = []
		var raws: Array = []
		for e: Dictionary in entries:
			var m: Dictionary = ContestJury.measure(String(ep["type"]), ContestJury.grow(ep, e, weather_seed))
			ms.append(m)
			raws.append(float(m["raw"]))
		var notes: Array = ContestJury.scores(raws)
		var lines: Array = []
		var best: int = -1
		for i: int in cities.size():
			lines.append({"ville": cities[i], "entree": entries[i], "raw": raws[i], "resume": ms[i]["resume"], "note": notes[i]})
			totals[cities[i]] = float(totals[cities[i]]) + float(notes[i])
			if best < 0 or float(raws[i]) > float(raws[best]):
				best = i
		var tie: bool = false
		for i: int in cities.size():
			tie = tie or (i != best and is_equal_approx(float(raws[i]), float(raws[best])))
		var winner: String = "" if float(raws[best]) <= 0.0 or tie else String(cities[best])
		rows.append({"id": id, "titre": ep["titre"], "heros": ep["heros"], "lignes": lines, "gagnant": winner})
	var ranking: Array = cities.duplicate()
	ranking.sort_custom(func(a: String, b: String) -> bool: return float(totals[a]) > float(totals[b]))
	var overall: String = String(ranking[0]) if float(totals[ranking[0]]) > float(totals[ranking[1]]) else ""
	return {"epreuves": rows, "totaux": totals, "classement": ranking, "gagnant": overall, "meteo": weather_seed}


## Nom commun d'une espèce (pour l'interface), d'après le registre du moteur.
static func common_name(species_id: String) -> String:
	var t: TreeSim = TreeSim.new()
	var i: int = t.find_species(species_id)
	if i < 0:
		return species_id
	var names: PackedStringArray = t.get_species_common_names()
	return names[i] if i < names.size() else species_id


## « 20 mai » pour un jour de l'année (année de 365 jours, 1er janvier = 0).
static func date_text(doy: int) -> String:
	const MONTHS: Array = ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"]
	const LEN: Array = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	var d: int = clampi(doy, 0, 364)
	var m: int = 0
	while d >= int(LEN[m]):
		d -= int(LEN[m])
		m += 1
	return "%s %s" % ["1er" if d == 0 else str(d + 1), MONTHS[m]]
