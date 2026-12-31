class_name DesignPanel
extends PanelContainer
## Panneau « Conception » du mode libre (touche D) : on conçoit sa plante comme on règle un moteur.
## - Un réglage par caractère héréditaire de l'espèce (TreeSim.get_heredity_axes), de « moins … » à « plus … », en
##   crans d'un demi-écart-type génétique, jusqu'à la borne la plus large du jeu (heredity_edit_max_sigma). Au-delà de
##   la borne de l'espèce (heredity_max_sigma), la plante devient une curiosité. Le mode libre la fait pousser telle
##   quelle (TreeSim.set_free_curiosities, `Heredity::express_within`) ; ailleurs, elle pousse comme à la borne.
## - La fiche technique « espèce → conception » (TreeSim.heredity_preview), dans les unités du jeu.
## - « Replanter » refait pousser l'arbre de la graine avec ces valeurs (mêmes graine et météo) ; « Revenir à
##   l'espèce » efface les réglages ; « Garder » range la conception pour le panneau « Comparer » (DesignStore).

const STEP: float = 0.5
## Fiche technique : clé de heredity_preview, libellé, unité, décimales, sens du « mieux » (1 : plus haut, -1 : plus bas,
## 0 : ni l'un ni l'autre). Les arbres seulement ; une planche du potager a sa propre fiche (BED_ROWS).
const TREE_ROWS: Array = [
	["height_limit_m", "Hauteur maximale", "m", 1, 0],
	["shoot_m", "Pousse annuelle maximale", "m", 2, 1],
	["spread", "Étalement de la couronne", "", 2, 0],
	["fruit_g", "Poids d'un fruit", "g", 1, 1],
	["fruit_set", "Nouaison (fleurs qui donnent un fruit)", "%", 0, 1],
	["flowers", "Abondance des fleurs", "", 2, 1],
	["ripening", "Jours jusqu'au fruit mûr", "j", 0, -1],
	["budburst_gdd", "Réveil des bourgeons (degrés-jours)", "", 0, 0],
	["bloom_gdd", "Floraison (degrés-jours)", "", 0, 0],
	["frost_c", "Gel supporté par les feuilles", "°C", 1, -1],
	["drought", "Tolérance à la sécheresse", "", 2, 1],
	["leaf_length_cm", "Longueur d'une feuille", "cm", 1, 0],
	["flower_cm", "Taille d'une fleur", "cm", 1, 0],
	["petals", "Pétales", "", 0, 0],
]
const BED_ROWS: Array = [
	["fruit_g", "Poids d'un fruit", "g", 1, 1],
	["ripening", "Remplissage jusqu'à maturité (degrés-jours)", "", 0, -1],
	["frost_c", "Gel mortel", "°C", 1, -1],
	["drought", "Fraction d'eau du sol épuisable sans stress", "", 2, 1],
	["flowers", "Abondance des fleurs", "", 2, 1],
]
const CURIO: Color = Color(0.80, 0.56, 0.92)

var sim: TreeSim
var host: Node        # scène principale : set_design(index, z), seed_value
var z: Dictionary = {}           # conception en cours : {axe: écarts-types}
var applied: Dictionary = {}     # valeurs de l'arbre qui pousse
var _axes: Array = []
var _sliders: Dictionary = {}    # axe -> HSlider
var _words: Dictionary = {}      # axe -> Label (« un peu plus … »)
var _rows_box: VBoxContainer
var _sheet: GridContainer
var _status: Label
var _name_edit: LineEdit
var _note: Label
var _replant: Button


func _init(s: TreeSim) -> void:
	sim = s


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	add_child(col)
	var intro: Label = UiStyle.label("Chaque réglage change une valeur génétique de l'espèce. « Replanter » refait pousser l'arbre de la graine avec ces valeurs.", "SmallLabel")
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(intro)
	_status = UiStyle.label("", "SmallLabel")
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_status)
	var btns: HBoxContainer = HBoxContainer.new()
	btns.add_theme_constant_override("separation", 6)
	col.add_child(btns)
	_replant = UiStyle.button("Replanter", 15)
	_replant.tooltip_text = "Refait pousser l'arbre de la graine avec cette conception (même graine, même météo)"
	_replant.pressed.connect(replant)
	btns.add_child(_replant)
	var back: Button = UiStyle.button("Revenir à l'espèce", 15)
	back.tooltip_text = "Efface tous les réglages et replante l'espèce telle quelle"
	back.pressed.connect(func() -> void:
		z = {}
		_sync_sliders()
		replant())
	btns.add_child(back)
	col.add_child(UiStyle.rule(UiStyle.on(UiStyle.LINE_DIM)))
	col.add_child(UiStyle.caps_label("Caractères héréditaires"))
	_rows_box = VBoxContainer.new()
	_rows_box.add_theme_constant_override("separation", 2)
	col.add_child(_rows_box)
	col.add_child(UiStyle.rule(UiStyle.on(UiStyle.LINE_DIM)))
	col.add_child(UiStyle.caps_label("Fiche technique : espèce → conception"))
	_sheet = GridContainer.new()
	_sheet.columns = 2
	_sheet.add_theme_constant_override("h_separation", 8)
	col.add_child(_sheet)
	col.add_child(UiStyle.rule(UiStyle.on(UiStyle.LINE_DIM)))
	var keep: HBoxContainer = HBoxContainer.new()
	keep.add_theme_constant_override("separation", 6)
	col.add_child(keep)
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "Nom de la conception"
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keep.add_child(_name_edit)
	var save_b: Button = UiStyle.button("Garder", 15)
	save_b.tooltip_text = "Range cette conception pour la comparer à d'autres (panneau Comparer)"
	save_b.pressed.connect(keep_design)
	keep.add_child(save_b)
	_note = UiStyle.label("", "SmallLabel")
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_note)
	rebuild(z)  # garde des valeurs données avant l'entrée dans l'arbre (l'OGM, main.gd)


## Recharge les caractères de l'espèce en cours (après un changement d'espèce ou un chargement).
func rebuild(values: Dictionary = {}) -> void:
	z = values.duplicate()
	applied = values.duplicate()
	if _rows_box == null:
		return
	for c: Node in _rows_box.get_children():
		c.queue_free()
	_sliders.clear()
	_words.clear()
	_axes = sim.get_heredity_axes()
	var bound: float = sim.heredity_edit_max_sigma()
	for a: Dictionary in _axes:
		var id: String = String(a["id"])
		var box: VBoxContainer = VBoxContainer.new()
		box.add_theme_constant_override("separation", 0)
		var head: HBoxContainer = HBoxContainer.new()
		var lbl: Label = UiStyle.label(String(a["label"]))
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(lbl)
		var w: Label = UiStyle.label("", "SmallLabel")
		head.add_child(w)
		box.add_child(head)
		var s: HSlider = HSlider.new()
		s.min_value = -bound
		s.max_value = bound
		s.step = STEP
		s.value = float(z.get(id, 0.0))
		s.tooltip_text = "%s ← → %s" % [String(a.get("moins", "moins")), String(a.get("plus", "plus"))]
		s.value_changed.connect(func(v: float) -> void: _on_slider(id, v))
		box.add_child(s)
		_rows_box.add_child(box)
		_sliders[id] = s
		_words[id] = w
	_refresh()


func _sync_sliders() -> void:
	for id: String in _sliders:
		(_sliders[id] as HSlider).set_value_no_signal(float(z.get(id, 0.0)))
	_refresh()


func _on_slider(id: String, v: float) -> void:
	if is_zero_approx(v):
		z.erase(id)
	else:
		z[id] = v
	_refresh()


## « comme l'espèce », « un peu plus … », « nettement moins … », « curiosité : beaucoup plus … ».
func word(a: Dictionary, v: float) -> String:
	if is_zero_approx(v):
		return "comme l'espèce"
	var side: String = String(a.get("plus" if v > 0.0 else "moins", "plus" if v > 0.0 else "moins")).to_lower()
	var m: float = absf(v)
	var bound: float = sim.heredity_max_sigma()
	if m > bound + 0.01:
		return "curiosité : %s" % side
	if m <= 1.0:
		return "un peu : %s" % side
	if m <= 2.0:
		return "nettement : %s" % side
	return "fortement : %s" % side


func _refresh() -> void:
	var bound: float = sim.heredity_max_sigma()
	for a: Dictionary in _axes:
		var id: String = String(a["id"])
		var v: float = float(z.get(id, 0.0))
		var w: Label = _words[id]
		w.text = word(a, v)
		w.add_theme_color_override("font_color", CURIO if absf(v) > bound + 0.01 else UiStyle.on(UiStyle.TEXT_DIM))
	var st: Array = status_of(z)
	_status.text = st[0]
	if bool(st[1]):
		_status.add_theme_color_override("font_color", CURIO)
	else:
		_status.remove_theme_color_override("font_color")
	_replant.text = "Replanter" if z == applied else "Replanter •"
	_fill_sheet()


## [texte, curiosité] : où en est la conception `zz` par rapport à l'espèce (aussi pour l'éditeur de génome).
func status_of(zz: Dictionary) -> Array:
	var d: Dictionary = sim.heredity_distance(zz)
	if bool(d.get("curiosite", false)):
		return [("Curiosité : au moins un caractère dépasse ce que l'espèce produit dans la nature. Le mode libre la fait pousser telle quelle."
			if sim.get_free_curiosities() else "Curiosité de laboratoire : au moins un caractère dépasse ce que l'espèce produit. Elle pousse comme à la borne de l'espèce : au-delà, la plante ne change plus."), true]
	if zz.is_empty():
		return ["L'espèce telle qu'elle est.", false]
	return ["Écart à l'espèce : %d %% du chemin jusqu'à sa borne." % roundi(100.0 * float(d.get("distance", 0.0))), false]


func _fmt(v: float, unit: String, digits: int) -> String:
	if unit == "%":
		return "%s %%" % UiStyle.num(100.0 * v, digits)
	return ("%s %s" % [UiStyle.num(v, digits), unit]).strip_edges()


func _fill_sheet() -> void:
	for c: Node in _sheet.get_children():
		c.queue_free()
	for r: Array in sheet_rows(z):
		var name_l: Label = UiStyle.label(String(r[0]), "SmallLabel")
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_sheet.add_child(name_l)
		var val: Label = UiStyle.label(String(r[1]), "SmallLabel")
		if int(r[2]) != 0:
			val.add_theme_color_override("font_color", UiStyle.on(UiStyle.GOOD) if int(r[2]) > 0 else UiStyle.on(UiStyle.WARN))
		_sheet.add_child(val)


## La fiche technique de la conception `zz` : [[libellé, « espèce → conception », 1 mieux / -1 moins bien / 0]].
func sheet_rows(zz: Dictionary) -> Array:
	var out: Array = []
	var base: Dictionary = sim.heredity_preview({})
	var now: Dictionary = sim.heredity_preview(zz)
	for r: Array in (BED_ROWS if bool(base.get("bed", false)) else TREE_ROWS):
		var k: String = r[0]
		if not base.has(k) or not now.has(k):
			continue
		var a: float = float(base[k])
		var b: float = float(now[k])
		if is_zero_approx(a) and is_zero_approx(b):
			continue  # la valeur n'existe pas pour cette plante (un pommier sans poids de fruit écrit)
		var t: String = _fmt(a, r[2], r[3])
		var same: bool = _fmt(b, r[2], r[3]) == t
		var mood: int = 0
		if not same:
			t += " → " + _fmt(b, r[2], r[3])
			if int(r[4]) != 0:
				mood = 1 if (b - a) * float(r[4]) > 0.0 else -1
		out.append([String(r[1]), t, mood])
	return out


## Refait pousser l'arbre avec la conception en cours.
func replant() -> void:
	applied = z.duplicate()
	host.call("set_design", sim.get_species(), z.duplicate())
	_refresh()


## Range la conception en cours (nom tapé ici, ou `nom_in` venu de l'éditeur de génome) ; renvoie le nom gardé.
func keep_design(nom_in: String = "") -> String:
	var ids: PackedStringArray = sim.get_species_ids()
	var sp: String = ids[sim.get_species()]
	var nom: String = nom_in.strip_edges() if nom_in.strip_edges() != "" else _name_edit.text.strip_edges()
	if nom == "":
		nom = "%s n°%d" % [sim.get_species_common_names()[sim.get_species()], DesignStore.count() + 1]
	DesignStore.add({"nom": nom, "espece": sp, "z": z.duplicate(), "curiosite": bool(sim.heredity_distance(z).get("curiosite", false))})
	_name_edit.text = ""
	_note.text = "« %s » est gardée : ouvre « Comparer » pour la faire pousser à côté d'autres." % nom
	return nom
