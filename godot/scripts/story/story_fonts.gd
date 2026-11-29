class_name StoryFonts
extends RefCounted
## Polices du récit (§7.5) : embarquées dans godot/fonts/ (licences dans godot/fonts/LICENCES.md) quand elles y sont,
## sinon la police à empattements du système (UiStyle.font). Texte courant : une Garamond libre ; carnet de Lise :
## une manuscrite contemporaine ; livre d'heures de Perrine : une cursive ancienne (18 px au moins).

const BODY: PackedStringArray = ["res://fonts/EBGaramond-Regular.ttf", "res://fonts/EBGaramond.ttf"]
const BODY_ITALIC: PackedStringArray = ["res://fonts/EBGaramond-Italic.ttf"]
const HAND: PackedStringArray = ["res://fonts/Caveat-Regular.ttf", "res://fonts/Caveat.ttf"]
const CURSIVE: PackedStringArray = ["res://fonts/PinyonScript-Regular.ttf", "res://fonts/Italianno-Regular.ttf"]

static var _cache: Dictionary = {}


static func _file(paths: PackedStringArray) -> Font:
	for p: String in paths:
		if _cache.has(p):
			return _cache[p]
		if ResourceLoader.exists(p):
			var f: Font = load(p) as Font
			if f != null:
				_cache[p] = f
				return f
	return null


static func _vary(base: Font, weight: int, tracking: int) -> Font:
	if weight == 400 and tracking == 0:
		return base
	var key: String = "%s|%d|%d" % [base.resource_path, weight, tracking]
	if _cache.has(key):
		return _cache[key]
	var fv: FontVariation = FontVariation.new()
	fv.base_font = base
	if weight > 400:
		fv.variation_embolden = 0.6
	fv.spacing_glyph = tracking
	_cache[key] = fv
	return fv


static func body(weight: int = 400, italic: bool = false, tracking: int = 0) -> Font:
	var f: Font = _file(BODY_ITALIC if italic else BODY)
	if f == null and italic:
		f = _file(BODY)
	if f == null:
		return UiStyle.font(weight, italic, tracking)
	return _vary(f, weight, tracking)


static func hand() -> Font:
	var f: Font = _file(HAND)
	return f if f != null else UiStyle.font(400, true)


static func cursive() -> Font:
	var f: Font = _file(CURSIVE)
	return f if f != null else UiStyle.font(400, true)


## Les polices embarquées trouvées (auto-test, rapport).
static func embedded() -> PackedStringArray:
	var out: PackedStringArray = []
	for group: PackedStringArray in [BODY, BODY_ITALIC, HAND, CURSIVE]:
		for p: String in group:
			if ResourceLoader.exists(p):
				out.append(p)
	return out
