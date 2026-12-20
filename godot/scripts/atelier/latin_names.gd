class_name LatinNames
extends RefCounted
## Nom latin d'une variété créée au labo (croisement, modification du génome) : un cultivar, « Quercus robur ‘Pendula’ »
## (nom de l'espèce, puis nom du cultivar en romain, entre apostrophes, avec une majuscule : Larousse des plantes &
## fleurs de jardin, p. 13). Les mots gardent la forme latine accordée au genre, comme les cultivars anciens (‘Pendula’).
## Fonctions pures : aucun état de partie. Les mots et le genre grammatical de chaque genre botanique sont des
## données (data/atelier/noms_latins.json). L'épithète vient de l'axe héréditaire le plus modifié entre le parent
## et l'enfant (|Δz| le plus grand), dans le sens du changement, accordée au genre du nom de genre ; le tirage dépend
## seulement de `seed` (l'id de la variété) : un journal rejoué redonne le même nom.

const PATH: String = "res://data/atelier/noms_latins.json"
## Sous ce |Δz|, aucun axe ne domine : l'épithète est prise dans les génériques.
const SEUIL: float = 0.25
## Un second axe entre dans la sélection quand son |Δz| atteint cette part de celui du premier.
const SECOND: float = 0.6
## Taille de la mini-sélection où l'on tire l'épithète, et part du second axe dans cette sélection.
const SELECTION: int = 6
const SELECTION_SECOND: int = 2

static var _data: Dictionary = {}


## Les données du fichier (lues une fois ; un cache de lecture, pas un état de partie).
static func data() -> Dictionary:
	if _data.is_empty():
		var f: FileAccess = FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var d: Variant = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_data = d
	return _data


## Les axes connus, dans l'ordre du fichier (l'ordre de data/heredity.ron).
static func axes() -> Array:
	return (data().get("epithetes", {}) as Dictionary).keys()


## Les mots d'un axe dans un sens ("+" ou "-") : [{m, f, n}, ...].
static func words(axe: String, sens: String) -> Array:
	return ((data().get("epithetes", {}) as Dictionary).get(axe, {}) as Dictionary).get(sens, [])


static func generic_words() -> Array:
	return data().get("generiques", [])


## Genre grammatical du nom de genre botanique de l'espèce : "m", "f" ou "n" (féminin par défaut, comme les arbres).
static func gender_of(espece: String) -> String:
	var genus: String = espece.get_slice("_", 0).to_lower()
	return String((data().get("genres", {}) as Dictionary).get(genus, "f"))


## Nom latin de l'espèce seul, depuis son id : "quercus_robur" -> « Quercus robur », "ribes_uva_crispa" ->
## « Ribes uva-crispa » ; les exceptions (hybride « Fragaria × ananassa ») sont dans `especes` du fichier.
static func species_latin(espece: String) -> String:
	var special: Dictionary = data().get("especes", {})
	if special.has(espece):
		return String(special[espece])
	var p: PackedStringArray = _parts(espece)
	return (p[0] + " " + p[1]).strip_edges()


## [Genre, épithète d'espèce] : genre capitalisé, épithète en minuscules.
static func _parts(espece: String) -> PackedStringArray:
	var special: Dictionary = data().get("especes", {})
	if special.has(espece):
		var full: String = String(special[espece])
		var i: int = full.find(" ")
		return PackedStringArray([full.substr(0, i), full.substr(i + 1)]) if i > 0 else PackedStringArray([full, ""])
	var i: int = espece.find("_")
	var genus: String = espece if i < 0 else espece.substr(0, i)
	var sp: String = "" if i < 0 else espece.substr(i + 1).replace("_", "-")
	return PackedStringArray([genus.to_lower().capitalize(), sp.to_lower()])


## Nom d'un cultivar : « Quercus robur » et « pendula » -> « Quercus robur ‘Pendula’ ».
static func cultivar_name(species_lat: String, epithete: String) -> String:
	return "%s ‘%s’" % [species_lat, epithete.left(1).to_upper() + epithete.substr(1)]


## Mots d'un nom latin écrits en romain (le reste, genre et épithètes, en italique).
const ROMAN: Array[String] = ["×", "+", "=", "subsp.", "var.", "f.", "Groupe", "cv."]


## Nom latin en BBCode pour un RichTextLabel : « [i]Populus[/i] × [i]canadensis[/i] ‘Robusta’ ». Genre et épithètes
## en italique ; signe d'hybride, rangs et cultivar (entre apostrophes) en romain ; le nom d'un groupe aussi.
static func bbcode(latin: String) -> String:
	var q: int = latin.find("‘")
	var head: String = latin if q < 0 else latin.substr(0, q).strip_edges()
	var out: Array = []
	var roman_next: bool = false
	for w: String in head.split(" ", false):
		if w in ROMAN:
			out.append(w)
			roman_next = w == "Groupe"
		elif roman_next:
			out.append(_esc(w))
		else:
			out.append("[i]%s[/i]" % _esc(w))
	var s: String = " ".join(out)
	if q >= 0:
		s += (" " if s != "" else "") + _esc(latin.substr(q))
	return s


static func _esc(s: String) -> String:
	return s.replace("[", "[lb]")


## Les axes modifiés entre parent et enfant, du plus modifié au moins modifié : [{axe, sens, delta}] avec
## delta = |Δz|. Une clé absente vaut 0 (parties d'avant le labo) ; un axe inconnu du fichier est ignoré ; à égalité,
## l'ordre du fichier départage (jamais l'ordre des clés de z, qui peut changer d'une sauvegarde à l'autre).
static func ranked_axes(z_parent: Dictionary, z_child: Dictionary) -> Array:
	var out: Array = []
	var known: Array = axes()
	for i: int in known.size():
		var axe: String = known[i]
		var d: float = float(z_child.get(axe, 0.0)) - float(z_parent.get(axe, 0.0))
		if d != 0.0:
			out.append({"axe": axe, "sens": "+" if d > 0.0 else "-", "delta": absf(d), "rang": i})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["delta"]) > float(b["delta"]) if float(a["delta"]) != float(b["delta"]) else int(a["rang"]) < int(b["rang"]))
	return out


## Nom latin d'une variété. `deja` : noms déjà pris, retirés du tirage ; une entrée avec une espace se compare au
## nom complet (« Quercus robur ‘Pendula’ »), une entrée sans espace à l'épithète seule. La même épithète sur deux
## espèces différentes est permise quand `deja` donne des noms complets.
## Rend {genre: « Quercus », espece: « robur », epithete: « pendula », affichage: « Quercus robur ‘Pendula’ »,
## accord: "f", axe: "pleureur" ("" si générique), sens: "+" / "-" ("" si générique)}.
static func latin_for(espece: String, z_parent: Dictionary, z_child: Dictionary, seed: int, deja: Array = []) -> Dictionary:
	var g: String = gender_of(espece)
	var p: PackedStringArray = _parts(espece)
	var prefix: String = species_latin(espece)
	var taken: Dictionary = {}
	for x: Variant in deja:
		taken[String(x)] = true

	var ranked: Array = ranked_axes(z_parent, z_child)
	var axe: String = ""
	var sens: String = ""
	var primary: Array = []
	var secondary: Array = []
	if not ranked.is_empty() and float(ranked[0]["delta"]) >= SEUIL:
		axe = String(ranked[0]["axe"])
		sens = String(ranked[0]["sens"])
		primary = words(axe, sens)
		if ranked.size() > 1:
			var d2: float = float(ranked[1]["delta"])
			if d2 >= SEUIL and d2 >= SECOND * float(ranked[0]["delta"]):
				secondary = words(String(ranked[1]["axe"]), String(ranked[1]["sens"]))
	else:
		primary = generic_words()

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = ("%d|%s|%s|%s" % [seed, espece, axe, sens]).hash()
	var free_primary: Array = _shuffled(_free(primary, g, p[1], prefix, taken), rng)
	var free_secondary: Array = _shuffled(_free(secondary, g, p[1], prefix, taken), rng)
	# Mini-sélection : surtout l'axe dominant, un peu du second ; puis un tirage dans cette sélection.
	var n2: int = mini(SELECTION_SECOND, free_secondary.size())
	var selection: Array = free_primary.slice(0, SELECTION - n2) + free_secondary.slice(0, n2)
	if selection.is_empty():
		selection = free_secondary.slice(0, SELECTION)
	if selection.is_empty() and axe != "":
		selection = _shuffled(_free(generic_words(), g, p[1], prefix, taken), rng).slice(0, SELECTION)
	var epithete: String = ""
	if not selection.is_empty():
		epithete = String(selection[rng.randi_range(0, selection.size() - 1)])
	else:
		epithete = _compound(primary if not primary.is_empty() else generic_words(), g, p[1], prefix, taken, rng)
	return {"genre": p[0], "espece": p[1], "epithete": epithete, "affichage": cultivar_name(prefix, epithete), "accord": g, "axe": axe, "sens": sens}


## Les formes accordées encore libres : ni l'épithète de l'espèce elle-même (pas de « Betula pendula ‘Pendula’ »),
## ni un nom déjà pris. `prefix` : le nom latin de l'espèce.
static func _free(ws: Array, g: String, sp: String, prefix: String, taken: Dictionary) -> Array:
	var out: Array = []
	for w: Variant in ws:
		var form: String = String((w as Dictionary).get(g, ""))
		if form != "" and form != sp and not taken.has(form) and not taken.has(cultivar_name(prefix, form)) and not out.has(form):
			out.append(form)
	return out


## Mélange de Fisher-Yates avec le tirage local (jamais le hasard global).
static func _shuffled(a: Array, rng: RandomNumberGenerator) -> Array:
	var out: Array = a.duplicate()
	for i: int in range(out.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var t: Variant = out[i]
		out[i] = out[j]
		out[j] = t
	return out


## Réserve épuisée : une épithète composée (« pendula-nova »), puis, en dernier recours, numérotée ; termine toujours.
static func _compound(base: Array, g: String, sp: String, prefix: String, taken: Dictionary, rng: RandomNumberGenerator) -> String:
	var heads: Array = _shuffled(_free(base, g, sp, prefix, {}), rng)
	var tails: Array = _shuffled(_free(generic_words(), g, sp, prefix, {}), rng)
	for h: String in heads:
		for t: String in tails:
			var c: String = h + "-" + t
			if h != t and not taken.has(c) and not taken.has(cultivar_name(prefix, c)):
				return c
	var root: String = String(heads[0]) if not heads.is_empty() else "nova"
	var k: int = 2
	while taken.has("%s-%d" % [root, k]) or taken.has(cultivar_name(prefix, "%s-%d" % [root, k])):
		k += 1
	return "%s-%d" % [root, k]
