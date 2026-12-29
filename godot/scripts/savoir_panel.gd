class_name SavoirPanel
extends PanelContainer
## Panneau « Savoir » du mode libre (touche B) : ce qu'on sait de l'espèce affichée, et le savoir-faire du jardinier.
## - Ce qu'en disent les sources : les valeurs publiées de `data/validation/<espèce>.ron` (TreeSim.get_species_facts),
##   chiffre par chiffre, avec leurs conditions et leur source. Rien n'est écrit à la main pour une espèce : chaque
##   nouvelle plante qui a son fichier de références a sa fiche.
## - Pour un fruitier : les formes de taille et les porte-greffes (encyclopédie de l'atelier, `partie.json`).
## - Savoir-faire : toutes les entrées de l'encyclopédie de l'atelier (le mode libre n'attend aucun déblocage),
##   repliées, un clic ouvre le texte.

const PARTIE: String = "res://data/atelier/partie.json"
## Observables montrés (les autres restent dans le rapport du banc) : clé, libellé.
const LABELS: Dictionary = {
	"height_m": "Hauteur",
	"dbh_cm": "Diamètre du tronc",
	"crown_width_m": "Largeur de la couronne",
	"longevity_years": "Longévité",
	"age_first_flowering_years": "Premières fleurs",
	"budburst_doy": "Débourrement",
	"flowering_doy": "Floraison",
	"fruit_maturity_doy": "Fruits mûrs",
	"leaf_fall_doy": "Chute des feuilles",
	"sowing_doy": "Semis",
	"harvest_doy": "Récolte",
	"emergence_days": "Levée après semis",
	"crop_cycle_days": "Cycle de culture",
	"root_depth_m": "Profondeur des racines",
	"max_altitude_m": "Altitude maximale",
	"flower_diameter_cm": "Diamètre d'une fleur",
	"yield_t_ha": "Rendement",
	"frost_kill_90pct_c": "Gel qui tue 90 % des plantes",
	"germination_temp_min_c": "Germination, température minimale",
	"germination_temp_opt_c": "Germination, température idéale",
	"height_increment_cm_yr": "Croissance en hauteur",
	"ring_width_mm": "Largeur des cernes",
	"needle_length_cm": "Longueur des aiguilles",
	"cone_length_cm": "Longueur des cônes",
	"soil_ph_range": "pH du sol",
	"dry_density_kg_m3": "Densité du bois sec",
}
## Classes de taille des arbres de jardin (Larousse des plantes & fleurs de jardin, p. 59) : petite jusqu'à 10 m,
## moyenne de 10 à 15 m, grande au-delà ; pour les catégories d'arbres seulement.
const SIZE_CLASSES: Array = [[10.0, "petite taille (jusqu'à 10 m)"], [15.0, "taille moyenne (10 à 15 m)"], [INF, "grande taille (plus de 15 m)"]]
const TREE_CATEGORIES: Array[String] = ["Feuillus", "Fruitiers", "Résineux"]
const UNITS: Dictionary = {"years": "ans", "days": "jours", "degC": "°C", "cm/yr": "cm par an", "t/ha": "t/ha", "kg/m3": "kg/m³", "pH": "", "m": "m", "cm": "cm", "mm": "mm"}

var sim: TreeSim
var _partie: Dictionary = {}
var _species: int = -1
var _head: RichTextLabel
var _family: Label
var _facts: VBoxContainer
var _fruit: Label
var _savoir: VBoxContainer
var shown_facts: int = 0       # nombre de chiffres affichés (lu par les auto-tests)


func _init(s: TreeSim) -> void:
	sim = s


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var f: FileAccess = FileAccess.open(PARTIE, FileAccess.READ)
	if f != null:
		var d: Variant = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_partie = d
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	add_child(col)
	_head = UiStyle.latin_label("", 16, UiStyle.on(UiStyle.TEXT), 700)
	col.add_child(_head)
	var fam_row: HBoxContainer = HBoxContainer.new()
	_family = UiStyle.label("", "SmallLabel")
	_family.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_family.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fam_row.add_child(_family)
	var to_key: Button = UiStyle.button("Fiche botanique (N)", 13)
	to_key.tooltip_text = "Écran Botanique : la fiche complète de la plante et sa place dans la clé de classification"
	to_key.pressed.connect(func() -> void:
		var hud: Node = _find_hud()
		if hud != null:
			hud.call("open_botany", "fiche"))
	fam_row.add_child(to_key)
	col.add_child(fam_row)
	col.add_child(UiStyle.caps_label("Ce qu'en disent les sources"))
	_facts = VBoxContainer.new()
	_facts.add_theme_constant_override("separation", 4)
	col.add_child(_facts)
	_fruit = UiStyle.label("", "SmallLabel")
	_fruit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_fruit)
	col.add_child(UiStyle.rule(UiStyle.on(UiStyle.LINE_DIM)))
	col.add_child(UiStyle.caps_label("Savoir-faire"))
	_savoir = VBoxContainer.new()
	_savoir.add_theme_constant_override("separation", 2)
	col.add_child(_savoir)
	_build_savoir()
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			refresh())
	refresh()


## Relit la fiche si l'espèce affichée a changé.
func refresh(force: bool = false) -> void:
	if _facts == null or (sim.get_species() == _species and not force):
		return
	_species = sim.get_species()
	var id: String = String(sim.get_species_ids()[_species])
	var latin: String = String(sim.get_species_names()[_species])
	_head.text = "%s — %s (%s)" % [String(sim.get_species_common_names()[_species]), LatinNames.bbcode(latin), String(sim.get_species_categories()[_species]).to_lower()]
	_family.text = family_text(sim.get_taxonomy(), latin)
	for c: Node in _facts.get_children():
		c.queue_free()
	shown_facts = 0
	var facts: Array = sim.get_species_facts(id)
	var cls: String = size_class(facts) if String(sim.get_species_categories()[_species]) in TREE_CATEGORIES else ""
	if cls != "":
		var c: Label = UiStyle.label("Au jardin : arbre de %s, d'après la plus grande hauteur publiée ci-dessous (classes du Larousse)." % cls, "SmallLabel")
		c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_facts.add_child(c)
	shown_facts = fill_facts(_facts, facts)
	if shown_facts == 0:
		var none: Label = UiStyle.label("Pas encore de valeurs publiées relevées pour cette plante.", "SmallLabel")
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_facts.add_child(none)
	var fr: Dictionary = ((_partie.get("encyclopedie", {}) as Dictionary).get("fruitiers", {}) as Dictionary).get(id, {})
	var lines: Array = []
	if fr.has("formes"):
		lines.append("Formes de taille : %s" % String(fr["formes"]))
	if fr.has("porte_greffes"):
		lines.append("Selon le porte-greffe : %s" % String(fr["porte_greffes"]))
	_fruit.text = "\n".join(lines)
	_fruit.visible = not lines.is_empty()


## « Famille des Fagacées (Fagaceae), genre Quercus : les chênes. » ("" si la classification ne connaît pas le genre).
static func family_text(tax: Dictionary, latin: String) -> String:
	var genus: String = latin.get_slice(" ", 0)
	var g: Dictionary = (tax.get("genres", {}) as Dictionary).get(genus, {})
	if g.is_empty():
		return ""
	var f: Dictionary = (tax.get("familles", {}) as Dictionary).get(String(g["famille"]), {})
	return "Famille des %s (%s), genre %s : les %s." % [String(f.get("fr", "?")), String(g["famille"]), genus, String(g.get("fr", ""))]


func _find_hud() -> Node:
	var n: Node = get_parent()
	while n != null and not (n is Hud):
		n = n.get_parent()
	return n


## Les valeurs publiées, groupées par grandeur dans un ordre fixe (taille, âge, calendrier, racines…), chacune avec ses
## conditions et sa source ; rend le nombre de valeurs montrées. Sert au Savoir et à la fiche de l'écran Botanique.
static func fill_facts(box: VBoxContainer, facts: Array) -> int:
	var by_q: Dictionary = {}
	var n: int = 0
	for e: Dictionary in facts:
		var q: String = String(e["quantity"])
		if LABELS.has(q) and value_text(e) != "":
			if not by_q.has(q):
				by_q[q] = []
			(by_q[q] as Array).append(e)
	for q: String in LABELS:
		if not by_q.has(q):
			continue
		box.add_child(UiStyle.label(String(LABELS[q]), "CardTitle"))
		for e: Dictionary in by_q[q]:
			var cond: Array = []
			if float(e["age"]) > 0.0:
				cond.append("à %d ans" % roundi(float(e["age"])))
			if String(e["site"]) != "":
				cond.append(String(e["site"]))
			var l: Label = UiStyle.label("%s%s" % [value_text(e), (" — " + ", ".join(cond)) if not cond.is_empty() else ""], "SmallLabel")
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.tooltip_text = "Source : %s" % String(e["source"])
			l.mouse_filter = Control.MOUSE_FILTER_PASS
			box.add_child(l)
			var src: Label = UiStyle.label("    " + short_source(String(e["source"])), "DimLabel")
			src.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			src.add_theme_font_size_override("font_size", 12)
			box.add_child(src)
			n += 1
	return n


## Classe de taille d'après la plus grande hauteur publiée ("" sans hauteur).
static func size_class(facts: Array) -> String:
	var h: float = -1.0
	for e: Dictionary in facts:
		if String(e.get("quantity", "")) != "height_m":
			continue
		for k: Array in [["has_max", "max"], ["has_value", "value"], ["has_min", "min"]]:
			if bool(e.get(k[0], false)):
				h = maxf(h, float(e[k[1]]))
				break
	if h <= 0.0:
		return ""
	for c: Array in SIZE_CLASSES:
		if h <= float(c[0]):
			return String(c[1])
	return ""


## « 25 à 35 m », « 30 m », « vers le 12 avril », « au plus 50 ans »… ; "" si rien de chiffré.
static func value_text(e: Dictionary) -> String:
	var unit: String = String(e["unit"])
	var v: float = float(e["value"])
	var lo: float = float(e["min"])
	var hi: float = float(e["max"])
	var has_v: bool = bool(e.get("has_value", false))
	var has_lo: bool = bool(e.get("has_min", false))
	var has_hi: bool = bool(e.get("has_max", false))
	var doy: bool = unit == "doy" or unit == "day of year"
	if not doy and not UNITS.has(unit):
		return ""
	var fmt: Callable = func(x: float) -> String:
		if doy:
			return ContestEdition.date_text(roundi(x))
		var digits: int = 0 if absf(x) >= 10.0 or is_equal_approx(x, roundf(x)) else 1
		return UiStyle.num(x, digits)
	var u: String = "" if doy else String(UNITS[unit])
	var core: String = ""
	if has_lo and has_hi and not is_equal_approx(lo, hi):
		core = "du %s au %s" % [fmt.call(lo), fmt.call(hi)] if doy else "%s à %s" % [fmt.call(lo), fmt.call(hi)]
	elif has_v:
		core = ("vers le %s" if doy else "%s") % fmt.call(v)
		if String(e["spread"]) == "max_record":
			core = "jusqu'à " + core
	elif has_hi:
		core = ("jusqu'au %s" if doy else "au plus %s") % fmt.call(hi)
	elif has_lo:
		core = ("à partir du %s" if doy else "au moins %s") % fmt.call(lo)
	if core == "":
		return ""
	return ("%s %s" % [core, u]).strip_edges()


## Auteurs et année d'une référence (« Stephan B.R., Wagner I., Kleinschmit J. 2003 »).
static func short_source(s: String) -> String:
	var re: RegEx = RegEx.create_from_string("\\b(1[5-9]|20)\\d\\d\\b")
	var m: RegExMatch = re.search(s)
	if m != null and m.get_end() <= 120:
		return s.substr(0, m.get_end())
	return s.substr(0, 80) + ("…" if s.length() > 80 else "")


func _build_savoir() -> void:
	for e: Dictionary in (_partie.get("encyclopedie", {}) as Dictionary).get("savoir", []):
		var b: Button = UiStyle.button("▸ " + String(e.get("titre", "")), 14)
		b.flat = true
		var t: Label = UiStyle.label(String(e.get("texte", "")), "SmallLabel")
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.visible = false
		b.pressed.connect(func() -> void:
			t.visible = not t.visible
			b.text = ("▾ " if t.visible else "▸ ") + String(e.get("titre", "")))
		_savoir.add_child(b)
		_savoir.add_child(t)


func savoir_count() -> int:
	return _savoir.get_child_count() / 2 if _savoir != null else 0
