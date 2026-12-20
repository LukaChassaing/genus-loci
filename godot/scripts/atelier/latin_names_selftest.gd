class_name LatinNamesSelftest
extends RefCounted
## Auto-test des noms latins des variétés (LatinNames) : réserve complète (chaque axe, chaque sens), genres de tous
## les genres botaniques du jeu, noms d'espèce identiques à ceux du moteur, déterminisme, variété du tirage, accord
## (Acer neutre, Quercus féminin), axe dominant et sens respectés, pas d'autonyme, pas de doublon avec `deja`.

## Nombre minimal de mots par axe et par sens.
const MIN_WORDS: int = 10
## Axes attendus : ceux de data/heredity.ron, plus les axes ajoutés avec l'arbre des feuilles et des fleurs.
const AXES: Array = ["precocite", "vigueur", "fruits", "floraison", "recolte", "couleur_fruits", "froid", "secheresse",
		"couleur_fleurs", "pleureur", "colonnaire", "lobes_feuille", "taille_feuille", "dentelure", "taille_fleur",
		"fleur_double", "hauteur", "etalement"]
## Épithètes d'espèce qui ne s'accordent pas (noms en apposition, génitifs) : exclues de la vérification des genres.
const NOT_ADJ: Array = ["cepa", "carota", "melo", "myrtillus", "betulus", "rosmarinus", "avium", "abies", "pinaster",
		"robur", "faba", "lens", "melongena", "pepo", "ampeloprasum", "uva_crispa", "menziesii", "lycopersicum",
		"ananassa", "pseudoplatanus", "hippocastanum", "maximowiczii", "tulipifera"]


## Vrai quand `run` est allé au bout : une erreur de script l'interrompt sans échec visible (voir UiSelftest).
static var finished: bool = false


static func _forms(axe: String, sens: String, g: String) -> Array:
	var out: Array = []
	for w: Dictionary in LatinNames.words(axe, sens):
		out.append(String(w[g]))
	return out


static func run(_host: Node, check: Callable) -> void:
	finished = false
	# La réserve : chaque axe, chaque sens, assez de mots, trois formes non vides.
	var known: Array = LatinNames.axes()
	var missing: Array = []
	var short: Array = []
	var total: int = 0
	var forms_ok: bool = true
	for axe: String in AXES:
		if not known.has(axe):
			missing.append(axe)
		for sens: String in ["+", "-"]:
			var ws: Array = LatinNames.words(axe, sens)
			total += ws.size()
			if ws.size() < MIN_WORDS:
				short.append("%s%s=%d" % [axe, sens, ws.size()])
			for w: Dictionary in ws:
				forms_ok = forms_ok and String(w.get("m", "")) != "" and String(w.get("f", "")) != "" and String(w.get("n", "")) != ""
	check.call("noms latins: tous les axes dans la réserve", missing.is_empty(), str(missing))
	check.call("noms latins: au moins %d mots par axe et par sens" % MIN_WORDS, short.is_empty(), str(short))
	check.call("noms latins: plusieurs centaines d'épithètes, trois terminaisons chacune", total >= 300 and forms_ok, str(total))
	check.call("noms latins: des épithètes génériques", LatinNames.generic_words().size() >= MIN_WORDS)

	# Les axes du moteur sont tous couverts.
	var sim: TreeSim = TreeSim.new()
	var engine_axes: Array = sim.heredity_sample(1, 1).keys()
	var uncovered: Array = engine_axes.filter(func(a: Variant) -> bool: return not known.has(String(a)))
	check.call("noms latins: chaque axe héréditaire du moteur a ses mots", not engine_axes.is_empty() and uncovered.is_empty(), str(uncovered))

	# Les espèces du moteur : un genre grammatical pour chaque genre, accordé à l'épithète d'espèce quand elle est
	# un adjectif, et le même nom latin que le moteur.
	var ids: PackedStringArray = sim.get_species_ids()
	var names: PackedStringArray = sim.get_species_names()
	var genres: Dictionary = LatinNames.data().get("genres", {})
	var no_gender: Array = []
	var bad_gender: Array = []
	var bad_name: Array = []
	for i: int in ids.size():
		var id: String = ids[i]
		var genus: String = id.get_slice("_", 0)
		if not genres.has(genus):
			no_gender.append(genus)
		var ep: String = id.substr(id.find("_") + 1)
		if not NOT_ADJ.has(ep):
			var g: String = LatinNames.gender_of(id)
			var expect: String = "m" if ep.ends_with("us") else ("f" if ep.ends_with("a") else ("n" if ep.ends_with("um") else g))
			if expect != g:
				bad_gender.append("%s (%s)" % [id, g])
		if LatinNames.species_latin(id) != names[i]:
			bad_name.append("%s -> %s / %s" % [id, LatinNames.species_latin(id), names[i]])
	check.call("noms latins: un genre grammatical pour chaque genre du jeu", no_gender.is_empty(), str(no_gender))
	check.call("noms latins: le genre s'accorde aux épithètes d'espèce", bad_gender.is_empty(), str(bad_gender))
	check.call("noms latins: le nom d'espèce est celui du moteur", ids.size() > 0 and bad_name.is_empty(), str(bad_name))
	check.call("noms latins: Quercus robur, Fragaria × ananassa, Ribes uva-crispa", LatinNames.species_latin("quercus_robur") == "Quercus robur" and LatinNames.species_latin("fragaria_ananassa") == "Fragaria × ananassa" and LatinNames.species_latin("ribes_uva_crispa") == "Ribes uva-crispa")

	# Déterminisme et variété du tirage.
	var zp: Dictionary = {"pleureur": 0.2, "vigueur": 0.1}
	var zc: Dictionary = {"pleureur": 2.4, "vigueur": 0.3}
	var a: Dictionary = LatinNames.latin_for("quercus_robur", zp, zc, 17)
	var b: Dictionary = LatinNames.latin_for("quercus_robur", zp.duplicate(), zc.duplicate(), 17)
	check.call("noms latins: un même id de variété redonne le même nom", JSON.stringify(a) == JSON.stringify(b), str(a))
	var seen: Dictionary = {}
	for s: int in 30:
		seen[String(LatinNames.latin_for("quercus_robur", zp, zc, s)["epithete"])] = true
	check.call("noms latins: des ids différents donnent des noms variés", seen.size() >= 3, str(seen.keys()))
	# L'ordre des clés de z ne change rien, même à égalité de |Δz|.
	var t1: Dictionary = LatinNames.latin_for("malus_domestica", {}, {"fruits": 1.0, "floraison": 1.0}, 5)
	var t2: Dictionary = LatinNames.latin_for("malus_domestica", {}, {"floraison": 1.0, "fruits": 1.0}, 5)
	check.call("noms latins: l'ordre des clés de z ne change pas le nom", JSON.stringify(t1) == JSON.stringify(t2))

	# Forme et accord.
	check.call("noms latins: un cultivar, « Quercus robur ‘…’ », majuscule, féminin", String(a["affichage"]) == LatinNames.cultivar_name("Quercus robur", String(a["epithete"])) and String(a["affichage"]).contains(" ‘" + String(a["epithete"]).left(1).to_upper()) and a["genre"] == "Quercus" and a["espece"] == "robur" and a["accord"] == "f" and _forms("pleureur", "+", "f").has(a["epithete"]), str(a))
	var acer: Dictionary = LatinNames.latin_for("acer_pseudoplatanus", {}, {"pleureur": 2.0}, 3)
	check.call("noms latins: Acer est neutre (pendulum, pas pendula)", acer["accord"] == "n" and _forms("pleureur", "+", "n").has(acer["epithete"]) and String(acer["affichage"]).begins_with("Acer pseudoplatanus ‘"), str(acer))
	var acer_all: bool = true
	var quercus_all: bool = true
	for s: int in 20:
		acer_all = acer_all and _forms("couleur_fruits", "+", "n").has(LatinNames.latin_for("acer_pseudoplatanus", {}, {"couleur_fruits": 1.5}, s)["epithete"])
		quercus_all = quercus_all and _forms("couleur_fruits", "+", "f").has(LatinNames.latin_for("quercus_robur", {}, {"couleur_fruits": 1.5}, s)["epithete"])
	check.call("noms latins: accord tenu sur vingt tirages (Acer rubrum, Quercus rubra)", acer_all and quercus_all)
	var rubus: Dictionary = LatinNames.latin_for("rubus_idaeus", {}, {"hauteur": -2.0}, 9)
	check.call("noms latins: Rubus est masculin", rubus["accord"] == "m" and _forms("hauteur", "-", "m").has(rubus["epithete"]), str(rubus))

	# Axe dominant et sens.
	var dom_ok: bool = true
	for s: int in 20:
		var r: Dictionary = LatinNames.latin_for("prunus_avium", {"colonnaire": 0.5, "fruits": 0.0}, {"colonnaire": -1.5, "fruits": 0.3}, s)
		dom_ok = dom_ok and r["axe"] == "colonnaire" and r["sens"] == "-" and _forms("colonnaire", "-", "f").has(r["epithete"])
	check.call("noms latins: l'axe le plus modifié et son sens donnent l'épithète", dom_ok)
	var two: Dictionary = {}
	for s: int in 60:
		var r2: Dictionary = LatinNames.latin_for("malus_domestica", {}, {"fruits": 2.0, "precocite": -1.8}, s)
		var ep2: String = r2["epithete"]
		two["fruits"] = two.get("fruits", false) or _forms("fruits", "+", "f").has(ep2)
		two["precocite"] = two.get("precocite", false) or _forms("precocite", "-", "f").has(ep2)
		two["autre"] = two.get("autre", false) or not (_forms("fruits", "+", "f").has(ep2) or _forms("precocite", "-", "f").has(ep2))
	check.call("noms latins: deux axes proches entrent tous deux dans la sélection, rien d'autre", two.get("fruits", false) and two.get("precocite", false) and not two.get("autre", false), str(two))
	var gen_forms: Array = []
	for w: Dictionary in LatinNames.generic_words():
		gen_forms.append(String(w["f"]))
	var flat: Dictionary = LatinNames.latin_for("prunus_avium", {"vigueur": 0.1}, {"vigueur": 0.2}, 4)
	check.call("noms latins: sans axe dominant, une épithète générique", flat["axe"] == "" and gen_forms.has(flat["epithete"]), str(flat))
	var old: Dictionary = LatinNames.latin_for("pyrus_communis", {}, {}, 4)
	check.call("noms latins: z vides (parties d'avant le labo) : un nom quand même", gen_forms.has(old["epithete"]), str(old))

	# Pas d'autonyme : Betula pendula pleureuse n'est jamais ‘Pendula’.
	var autonym: bool = false
	for s: int in 50:
		autonym = autonym or LatinNames.latin_for("betula_pendula", {}, {"pleureur": 2.0}, s)["epithete"] == "pendula"
	check.call("noms latins: jamais l'épithète de l'espèce elle-même", not autonym)

	# Doublons : un nom pris est retiré ; une réserve entière prise donne encore un nom libre.
	var again: Dictionary = LatinNames.latin_for("quercus_robur", zp, zc, 17, [a["affichage"]])
	check.call("noms latins: un nom déjà pris est évité", again["affichage"] != a["affichage"] and _forms("pleureur", "+", "f").has(again["epithete"]), str(again))
	var bare: Dictionary = LatinNames.latin_for("quercus_robur", zp, zc, 17, [a["epithete"]])
	check.call("noms latins: une épithète seule dans `deja` est évitée aussi", bare["epithete"] != a["epithete"])
	var all_taken: Array = []
	for f: String in _forms("pleureur", "+", "f"):
		all_taken.append(LatinNames.cultivar_name("Quercus robur", f))
	var spill: Dictionary = LatinNames.latin_for("quercus_robur", {}, {"pleureur": 2.0}, 1, all_taken)
	check.call("noms latins: axe épuisé, un autre nom libre", not all_taken.has(spill["affichage"]) and String(spill["epithete"]) != "", str(spill))
	for f: String in gen_forms:
		all_taken.append(LatinNames.cultivar_name("Quercus robur", f))
	var last: Dictionary = LatinNames.latin_for("quercus_robur", {}, {"pleureur": 2.0}, 1, all_taken)
	check.call("noms latins: réserve et génériques épuisés, un nom composé libre", not all_taken.has(last["affichage"]) and String(last["epithete"]).contains("-"), str(last))
	var other_species: Dictionary = LatinNames.latin_for("prunus_avium", {}, {"pleureur": 2.0}, 1, all_taken)
	check.call("noms latins: la même épithète reste permise sur une autre espèce", not String(other_species["epithete"]).contains("-"), str(other_species))
	# Mise en forme : genre et épithètes en italique, signe d'hybride, rangs et cultivar en romain.
	check.call("noms latins: BBCode d'un cultivar d'hybride", LatinNames.bbcode("Populus × canadensis ‘Robusta’") == "[i]Populus[/i] × [i]canadensis[/i] ‘Robusta’", LatinNames.bbcode("Populus × canadensis ‘Robusta’"))
	check.call("noms latins: BBCode d'une forme", LatinNames.bbcode("Fagus sylvatica f. pendula") == "[i]Fagus[/i] [i]sylvatica[/i] f. [i]pendula[/i]", LatinNames.bbcode("Fagus sylvatica f. pendula"))
	finished = true
