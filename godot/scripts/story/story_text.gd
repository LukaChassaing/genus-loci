class_name StoryText
extends RefCounted
## Jetons et formateurs du récit (docs/jeu/conception.md §6.4) : `{espace.cle|format|arg}` remplacé par la valeur
## du relevé ou d'une variable, nombres à la française. Une clé absente s'affiche ⟨?⟩ (le linter la refuse avant).

const MISSING: String = "⟨?⟩"
const NBSP_FINE: String = " "   # espace fine insécable (avant %)
const SPACES: PackedStringArray = ["story", "ligne", "rel", "rel0"]
const FORMATS: PackedStringArray = ["", "n0", "m1", "mm2", "ms0", "kmh0", "pct", "desc", "liste", "premiere_apres"]

## Libellés français des classes d'état (§3.4), pour {rel.etat_texte}.
const ETAT_TEXTE: Dictionary = {
	"deracine": "couché, déraciné",
	"tronc_casse": "le tronc cassé, vivant",
	"cime_cassee": "la cime cassée",
	"branches": "debout, quelques branches perdues",
	"intact": "debout et entier",
	"mort_abattu_rejets": "abattu, la souche en cépée",
	"mort_abattu": "abattu, sans rejets",
	"mort_rejets": "mort, la souche a rejeté",
	"mort_sur_pied": "mort, resté debout",
	"mort_effondre": "mort, tombé de lui-même",
	"mort_autre": "mort",
}

static var _re: RegEx


static func _regex() -> RegEx:
	if _re == null:
		_re = RegEx.new()
		_re.compile("\\{([a-z0-9_]+)\\.([a-z0-9_]+)((?:\\|[^}|]*)*)\\}")
	return _re


## Les jetons d'un texte : [[espace, cle, format, arg], ...].
static func tokens(text: String) -> Array:
	var out: Array = []
	for m: RegExMatch in _regex().search_all(text):
		var parts: PackedStringArray = m.get_string(3).split("|", false)
		var fmt: String = parts[0] if parts.size() > 0 else ""
		var arg: String = parts[1] if parts.size() > 1 else ""
		if fmt.begins_with("premiere_apres_"):
			arg = fmt.trim_prefix("premiere_apres_")
			fmt = "premiere_apres"
		out.append([m.get_string(1), m.get_string(2), fmt, arg])
	return out


## Remplace les jetons. `lookup(var_name)` rend [trouvé: bool, valeur].
static func expand(text: String, lookup: Callable) -> String:
	var out: String = ""
	var last: int = 0
	for m: RegExMatch in _regex().search_all(text):
		out += text.substr(last, m.get_start() - last)
		last = m.get_end()
		var tk: Array = tokens(m.get_string())[0]
		var name: String = "%s.%s" % [tk[0], tk[1]]
		var r: Array = lookup.call(name)
		out += format_value(r[1], tk[2], tk[3]) if bool(r[0]) else MISSING
	return out + text.substr(last)


## Nombre à la française : virgule décimale, espace fine insécable pour les milliers.
static func num(v: float, digits: int = 0) -> String:
	var s: String = ("%." + str(digits) + "f") % v
	var neg: bool = s.begins_with("-")
	if neg:
		s = s.substr(1)
	var ip: String = s.split(".")[0]
	var fp: String = s.split(".")[1] if s.contains(".") else ""
	var grouped: String = ""
	if ip.length() > 4:
		var k: int = 0
		for i: int in range(ip.length() - 1, -1, -1):
			grouped = ip[i] + grouped
			k += 1
			if k % 3 == 0 and i > 0:
				grouped = NBSP_FINE + grouped
	else:
		grouped = ip
	return ("-" if neg else "") + grouped + ("," + fp if fp != "" else "")


static func format_value(v: Variant, fmt: String, arg: String = "") -> String:
	match fmt:
		"n0":
			return num(float(v), 0)
		"m1":
			return num(float(v), 1)
		"mm2":
			return num(float(v), 2)
		"ms0":
			return num(float(v), 0)
		"kmh0":
			return num(float(v) * 3.6, 0)
		"pct":
			return num(100.0 * float(v), 0) + NBSP_FINE + "%"
		"desc":
			var a: Array = _years(v)
			a.sort()
			a.reverse()
			var k: int = int(arg) if arg != "" else a.size()
			var p: PackedStringArray = []
			for y: Variant in a.slice(0, k):
				p.append(str(int(y)))
			return ". ".join(p)
		"liste":
			var a: Array = _years(v)
			a.sort()
			var p: PackedStringArray = []
			for y: Variant in a:
				p.append(str(int(y)))
			if p.size() <= 1:
				return "".join(p)
			return ", ".join(p.slice(0, p.size() - 1)) + " et " + p[p.size() - 1]
		"premiere_apres":
			var a: Array = _years(v)
			a.sort()
			for y: Variant in a:
				if int(y) > int(arg):
					return str(int(y))
			return MISSING
	if v is bool:
		return "oui" if v else "non"
	if v is float:
		var f: float = v
		return num(f, 0) if is_equal_approx(f, roundf(f)) else num(f, 1)
	return str(v)


static func _years(v: Variant) -> Array:
	if v is Array:
		return (v as Array).duplicate()
	if v is PackedInt32Array or v is PackedFloat32Array or v is PackedInt64Array:
		return Array(v)
	return []
