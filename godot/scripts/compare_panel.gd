class_name ComparePanel
extends PanelContainer
## Panneau « Comparer » du mode libre (touche K) : faire pousser côte à côte, jusqu'à trois plantes, les
## conceptions gardées (DesignStore) et, si on veut, l'espèce en cours telle quelle, avec la même graine et le même
## sol que l'arbre affiché (sans sa sécheresse forcée), puis les classer chiffre par chiffre (le meilleur de chaque
## ligne en vert).
## Chaque plante pousse dans son propre TreeSim, une année par image (la fenêtre reste fluide), lue en juillet de
## la dernière année. « Planter » remplace l'arbre affiché par cette conception.

const MAX_PICK: int = 3
const YEARS: Array[int] = [10, 20, 40]
## Lignes du classement : clé, libellé, unité, décimales, sens du « mieux » (1 : plus haut, -1 : plus bas, 0 : aucun).
const ROWS: Array = [
	["height", "Hauteur", "m", 1, 0],
	["diameter", "Diamètre du tronc", "cm", 0, 1],
	["crown", "Rayon de la couronne", "m", 1, 0],
	["fruits", "Fruits en juillet", "", 2, 1],
	["reserve", "Réserves (0 à 1)", "", 2, 1],
	["wind", "Vent qui le casse", "m/s", 0, 1],
	["frost", "Gel des feuilles", "°C", 1, -1],
	["fruit_set", "Nouaison", "%", 0, 1],
	["fruit_g", "Poids d'un fruit", "g", 1, 1],
]

var sim: TreeSim      # l'arbre affiché (graine, météo, sol)
var host: Node        # scène principale : set_design(index, z), seed_value
var _list: VBoxContainer
var _checks: Array = []          # CheckBox, une par conception (index = rang dans DesignStore), puis l'espèce
var _with_species: CheckBox
var _years: OptionButton
var _run: Button
var _progress: Label
var _grid: GridContainer
var _runs: Array = []            # [{nom, sim, done}]
var _target_days: int = 0
var results: Array = []          # [{nom, valeurs}] après une comparaison (lu par les auto-tests)


func _init(s: TreeSim) -> void:
	sim = s


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	add_child(col)
	var intro: Label = UiStyle.label("Coche jusqu'à trois plantes : elles poussent avec la même graine et le même sol que l'arbre affiché, puis se comparent ligne par ligne.", "SmallLabel")
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(intro)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 2)
	col.add_child(_list)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	col.add_child(row)
	_years = OptionButton.new()
	for y: int in YEARS:
		_years.add_item("%d ans" % y)
	_years.select(1)
	_years.tooltip_text = "Âge auquel les plantes sont comparées (lues en juillet)"
	row.add_child(_years)
	_run = UiStyle.button("Faire pousser", 15)
	_run.pressed.connect(start)
	row.add_child(_run)
	_progress = UiStyle.label("", "SmallLabel")
	_progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_progress)
	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 2)
	col.add_child(_grid)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			refresh_list())
	refresh_list()


## Relit les conceptions gardées.
func refresh_list() -> void:
	if _list == null:
		return
	for c: Node in _list.get_children():
		c.queue_free()
	_checks.clear()
	var designs: Array = DesignStore.all()
	if designs.is_empty():
		var none: Label = UiStyle.label("Aucune conception gardée : règle une plante dans « Conception », puis « Garder ».", "SmallLabel")
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_list.add_child(none)
	for i: int in designs.size():
		var d: Dictionary = designs[i]
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 4)
		var cb: CheckBox = CheckBox.new()
		cb.text = String(d.get("nom", "?")) + ("  (curiosité)" if bool(d.get("curiosite", false)) else "")
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.clip_text = true
		cb.tooltip_text = "%s, %d caractère(s) réglé(s)" % [_common(String(d.get("espece", ""))), (d.get("z", {}) as Dictionary).size()]
		cb.toggled.connect(func(_on: bool) -> void: _limit())
		h.add_child(cb)
		_checks.append(cb)
		var plant_b: Button = UiStyle.button("Planter", 13)
		plant_b.tooltip_text = "Remplace l'arbre affiché par cette conception"
		plant_b.pressed.connect(func() -> void: plant(i))
		h.add_child(plant_b)
		var del_b: Button = UiStyle.button("✕", 13)
		del_b.tooltip_text = "Oublier cette conception"
		del_b.pressed.connect(func() -> void:
			DesignStore.remove(i)
			refresh_list())
		h.add_child(del_b)
		_list.add_child(h)
	_with_species = CheckBox.new()
	_with_species.text = "%s, l'espèce telle quelle" % _common(_species_id())
	_with_species.toggled.connect(func(_on: bool) -> void: _limit())
	_list.add_child(_with_species)


func _species_id() -> String:
	return String(sim.get_species_ids()[sim.get_species()])


func _common(id: String) -> String:
	var i: int = sim.find_species(id)
	return String(sim.get_species_common_names()[i]) if i >= 0 else id


func _picked() -> Array:
	var designs: Array = DesignStore.all()
	var out: Array = []
	for i: int in mini(_checks.size(), designs.size()):
		if (_checks[i] as CheckBox).button_pressed:
			out.append(designs[i])
	if _with_species != null and _with_species.button_pressed:
		out.append({"nom": "%s (espèce)" % _common(_species_id()), "espece": _species_id(), "z": {}})
	return out


func _limit() -> void:
	var n: int = _picked().size()
	for cb: CheckBox in _checks + [_with_species]:
		cb.disabled = n >= MAX_PICK and not cb.button_pressed
	_run.disabled = n == 0 or not _runs.is_empty()


func plant(i: int) -> void:
	var d: Dictionary = DesignStore.all()[i]
	var idx: int = sim.find_species(String(d.get("espece", "")))
	if idx >= 0:
		host.call("set_design", idx, (d.get("z", {}) as Dictionary).duplicate())


## Lance la comparaison des plantes cochées (ou de la liste `picks` donnée, pour les auto-tests).
func start(picks: Array = [], years: int = -1) -> void:
	if picks.is_empty():
		picks = _picked()
	if picks.is_empty():
		return
	var y: int = years if years > 0 else YEARS[maxi(_years.selected, 0)]
	_target_days = y * 365 + 200
	_runs.clear()
	results.clear()
	for d: Dictionary in picks:
		var t: TreeSim = TreeSim.new()
		t.set_free_curiosities(sim.get_free_curiosities())
		t.set_soil(sim.get_soil())
		t.set_species(maxi(sim.find_species(String(d.get("espece", ""))), 0))
		t.set_breeding((d.get("z", {}) as Dictionary).duplicate())
		t.reset(int(host.get("seed_value")))
		_runs.append({"nom": String(d.get("nom", "?")), "sim": t, "z": d.get("z", {}), "days": 0})
	_run.disabled = true
	_progress.text = "Croissance…"
	for c: Node in _grid.get_children():
		c.queue_free()


func is_running() -> bool:
	return not _runs.is_empty()


func _process(_dt: float) -> void:
	if _runs.is_empty():
		return
	var left: int = 0
	for r: Dictionary in _runs:
		var t: TreeSim = r["sim"]
		var todo: int = _target_days - int(r["days"])
		if todo > 0:
			var n: int = mini(todo, 365)
			t.advance_days(float(n))
			r["days"] = int(r["days"]) + n
			left = maxi(left, todo - n)
	if left > 0:
		_progress.text = "Croissance… encore %d ans" % ceili(float(left) / 365.0)
		return
	_finish()


func _finish() -> void:
	for r: Dictionary in _runs:
		var t: TreeSim = r["sim"]
		var v: Dictionary = {}
		var bed: bool = t.is_bed()
		if not bed:
			v["height"] = t.get_height_m()
			v["diameter"] = t.get_trunk_diameter_cm()
			v["crown"] = t.get_crown_radius_m()
			v["fruits"] = t.get_fruit_density()
			v["reserve"] = float(t.get_vitality().get("reserve", -1.0))
			var w: float = float(t.get_mechanics(25.0).get("first_speed", -1.0))
			if w > 0.0:
				v["wind"] = w
		var pv: Dictionary = t.heredity_preview(r["z"])
		v["frost"] = float(pv.get("frost_c", 0.0))
		v["fruit_set"] = 100.0 * float(pv.get("fruit_set", 0.0))
		if float(pv.get("fruit_g", 0.0)) > 0.0:
			v["fruit_g"] = float(pv.get("fruit_g", 0.0))
		v["alive"] = t.get_trunk_alive() if not bed else true
		results.append({"nom": r["nom"], "valeurs": v})
	_runs.clear()
	_progress.text = "Lu en juillet, à %d ans. En vert : le meilleur de la ligne." % roundi(float(_target_days) / 365.0)
	_show()
	_limit()


func _show() -> void:
	for c: Node in _grid.get_children():
		c.queue_free()
	_grid.columns = results.size() + 1
	_grid.add_child(Control.new())
	for r: Dictionary in results:
		var h: Label = UiStyle.label(String(r["nom"]), "SmallLabel")
		h.clip_text = true
		h.custom_minimum_size.x = 64.0
		h.tooltip_text = String(r["nom"])
		_grid.add_child(h)
	for row: Array in ROWS:
		var k: String = row[0]
		var vals: Array = []
		for r: Dictionary in results:
			vals.append((r["valeurs"] as Dictionary).get(k, null))
		if vals.all(func(x: Variant) -> bool: return x == null):
			continue
		var best: float = NAN
		if int(row[4]) != 0 and results.size() > 1:
			for x: Variant in vals:
				if x != null and (is_nan(best) or (float(x) - best) * float(row[4]) > 0.0):
					best = float(x)
		var name_l: Label = UiStyle.label(String(row[1]), "SmallLabel")
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_grid.add_child(name_l)
		for x: Variant in vals:
			var t: String = "—" if x == null else ("%s %s" % [UiStyle.num(float(x), int(row[3])), row[2]]).strip_edges()
			var l: Label = UiStyle.label(t, "SmallLabel")
			if x != null and not is_nan(best) and is_equal_approx(float(x), best):
				l.add_theme_color_override("font_color", UiStyle.on(UiStyle.GOOD))
			_grid.add_child(l)
	var dead: Array = results.filter(func(r: Dictionary) -> bool: return not bool((r["valeurs"] as Dictionary).get("alive", true)))
	if not dead.is_empty():
		_progress.text += " Tronc mort avant la fin : %s." % ", ".join(dead.map(func(r: Dictionary) -> String: return String(r["nom"])))
