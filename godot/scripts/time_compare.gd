class_name TimeCompare
extends Node3D
## Vue côte à côte du mode libre (bouton « Comparer côte à côte » du curseur du temps, TimeBar) : un second
## arbre, dans son propre TreeSim, planté à côté de l'arbre affiché, avec son étiquette et ses chiffres.
##   - « Autre âge » : le même arbre, sur la même suite, à un autre âge (l'année la plus avancée de la suite
##     quand on regarde le passé, la moitié de son âge sinon) ; copie tirée des copies annuelles du moteur.
##   - « Sans taille » : le même arbre, mêmes graine, météo, sécheresses et tempêtes, sans aucune coupe ; il
##     repart de son état d'avant la première coupe et pousse jusqu'au même jour (une année par image).
##   - « Autre espèce » : une autre espèce, mêmes graine, sol et météo, poussée jusqu'au même jour.
## La caméra cadre les deux arbres ; fermer rend le cadrage habituel.

const Y: int = 365
const MODES: Array = [["age", "Autre âge"], ["unpruned", "Sans taille"], ["species", "Autre espèce"]]

var host: Node3D
var bar: TimeBar
var sim: TreeSim
var other: TreeSim
var row: HBoxContainer
var mode: String = "age"
var target_day: int = 0
var ready_to_show: bool = false
var _open: bool = false
var _mode_opt: OptionButton
var _species_opt: OptionButton
var _info: Label
var _wood: MeshInstance3D
var _leaf: MeshInstance3D
var _tag_live: Label3D
var _tag_other: Label3D
var _offset: Vector3 = Vector3.ZERO


func setup(main: Node3D, b: TimeBar) -> void:
	host = main
	bar = b
	sim = main.get("sim") as TreeSim
	row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.visible = false
	_mode_opt = OptionButton.new()
	_mode_opt.focus_mode = Control.FOCUS_NONE
	for m: Array in MODES:
		_mode_opt.add_item(String(m[1]))
	_mode_opt.item_selected.connect(func(i: int) -> void: set_mode(String(MODES[i][0])))
	row.add_child(_mode_opt)
	_species_opt = OptionButton.new()
	_species_opt.focus_mode = Control.FOCUS_NONE
	_species_opt.fit_to_longest_item = false
	_species_opt.custom_minimum_size = Vector2(170, 0)
	_species_opt.clip_text = true
	var names: PackedStringArray = sim.get_species_common_names()
	for i: int in names.size():
		_species_opt.add_item(names[i], i)
	_species_opt.visible = false
	_species_opt.item_selected.connect(func(_i: int) -> void: refresh())
	row.add_child(_species_opt)
	_info = UiStyle.label("", "SmallLabel")
	_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(_info)
	_wood = MeshInstance3D.new()
	_wood.material_override = main.get("bark_shader")
	add_child(_wood)
	_leaf = MeshInstance3D.new()
	_leaf.material_override = main.get("leaf_mat")
	add_child(_leaf)
	_tag_live = _tag()
	_tag_other = _tag()
	visible = false


func _tag() -> Label3D:
	var l: Label3D = Label3D.new()
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.fixed_size = true
	l.pixel_size = 0.0012
	l.font_size = 22
	l.outline_size = 8
	l.modulate = Color(1.0, 0.97, 0.88)
	add_child(l)
	return l


func is_open() -> bool:
	return _open


func set_open(on: bool) -> void:
	_open = on
	row.visible = on
	visible = on
	var cam: OrbitCamera = host.get("cam") as OrbitCamera
	if not on:
		cam.use_override = false
		other = null
		ready_to_show = false
		_wood.mesh = null
		_leaf.mesh = null
		return
	refresh()


func set_mode(m: String) -> void:
	mode = m
	for i: int in MODES.size():
		if String(MODES[i][0]) == m and _mode_opt.selected != i:
			_mode_opt.select(i)
	_species_opt.visible = m == "species"
	if m == "species" and _species_opt.selected == sim.get_species():
		_species_opt.select((sim.get_species() + 1) % _species_opt.item_count)
	refresh()


## Choisit l'espèce comparée (index du menu des espèces).
func set_species(i: int) -> void:
	_species_opt.select(clampi(i, 0, _species_opt.item_count - 1))
	refresh()


## Refait le second arbre pour le mode et le jour affichés.
func refresh() -> void:
	if not _open:
		return
	ready_to_show = false
	_wood.mesh = null
	_leaf.mesh = null
	var info: Dictionary = sim.time_get_info()
	var day: int = int(info["day"])
	var horizon: int = int(info["horizon"])
	other = TreeSim.new()
	match mode:
		"age":
			target_day = horizon if day < horizon else int(info["start_day"]) + (day - int(info["start_day"])) / 2
			sim.time_copy_into(other, target_day, false)
		"unpruned":
			target_day = day
			sim.time_copy_into(other, target_day, true)
		_:
			target_day = day
			other.set_free_curiosities(sim.get_free_curiosities())
			other.set_soil(sim.get_soil())
			other.set_species(_species_opt.get_selected_id())
			other.reset(int(host.get("seed_value")))
	_info.text = "Croissance du second arbre…"
	_process(0.0)


func _process(_dt: float) -> void:
	if not _open or other == null:
		return
	if ready_to_show:
		_frame()
		return
	var left: int = target_day - other.get_days_elapsed()
	if left > 0:
		other.advance_days(float(mini(left, Y)))
		_info.text = "Croissance du second arbre… encore %d ans" % ceili(float(target_day - other.get_days_elapsed()) / Y)
		return
	_show()


func _title(t: TreeSim, is_live: bool) -> String:
	var age: int = t.get_days_elapsed() / Y
	match mode:
		"age":
			return "An %d" % age
		"unpruned":
			return ("Taillé, an %d" if is_live else "Sans taille, an %d") % age
		_:
			return "%s, an %d" % [String(t.get_species_common_names()[t.get_species()]), age]


func _numbers(t: TreeSim) -> String:
	return "%s m, tronc %s cm" % [UiStyle.num(t.get_height_m(), 1), UiStyle.num(t.get_trunk_diameter_cm(), 0)]


func _show() -> void:
	ready_to_show = true
	_wood.mesh = other.build_wood_mesh()
	_leaf.mesh = other.build_leaf_mesh()
	# À côté de l'arbre affiché, vers la droite de l'écran, hors du bloc de sol et des deux couronnes.
	var cam: OrbitCamera = host.get("cam") as OrbitCamera
	var right: Vector3 = cam.get_camera().global_transform.basis.x
	right.y = 0.0
	right = right.normalized() if right.length() > 0.01 else Vector3.RIGHT
	var r_live: float = sim.get_crown_radius_m()
	var r_other: float = other.get_crown_radius_m()
	var soil: SoilBlock = host.get("soil") as SoilBlock
	var gap: float = maxf(r_live + r_other + 0.6, (soil.radius if soil != null else 1.0) + r_other + 0.3)
	_offset = right * gap
	_wood.position = _offset
	_leaf.position = _offset
	var h_live: float = sim.get_height_m()
	var h_other: float = other.get_height_m()
	_tag_live.text = "%s\n%s" % [_title(sim, true), _numbers(sim)]
	_tag_live.position = Vector3(0.0, h_live + 0.25 + 0.04 * maxf(h_live, h_other), 0.0)
	_tag_other.text = "%s\n%s" % [_title(other, false), _numbers(other)]
	# Deux arbres de même hauteur : l'étiquette du second monte d'un cran, les deux ne se chevauchent pas.
	var lift: float = 0.14 * maxf(h_live, h_other) if absf(h_live - h_other) < 0.14 * maxf(h_live, h_other) else 0.0
	_tag_other.position = _offset + Vector3(0.0, maxf(h_other, h_live) + lift + 0.25 + 0.04 * maxf(h_live, h_other), 0.0)
	if lift > 0.0:
		_tag_other.position.y = h_other + lift + 0.25 + 0.04 * maxf(h_live, h_other)
	var dh: float = other.get_height_m() - sim.get_height_m()
	_info.text = "%s : %s. %s : %s (%s%s m)." % [_title(sim, true), _numbers(sim), _title(other, false), _numbers(other), "+" if dh >= 0.0 else "", UiStyle.num(dh, 1)]
	_frame()


## Cadre les deux arbres et leurs étiquettes dans la partie de la vue que l'interface laisse libre (refait à
## chaque image : le bandeau du temps change de hauteur avec son texte).
func _frame() -> void:
	var cam: OrbitCamera = host.get("cam") as OrbitCamera
	var h_live: float = sim.get_height_m()
	var h_other: float = other.get_height_m()
	var r_live: float = sim.get_crown_radius_m()
	var r_other: float = other.get_crown_radius_m()
	var gap: float = _offset.length()
	var top: float = maxf(h_live, h_other) * 1.25 + 0.9
	var half_w: float = 0.5 * gap + maxf(r_live, r_other) + 0.4
	var vp: Vector2 = host.get_viewport().get_visible_rect().size
	var hud: Hud = host.get("hud") as Hud
	var free: Rect2 = hud.free_rect(vp) if hud != null else Rect2(Vector2.ZERO, vp)
	var t: float = tan(deg_to_rad(OrbitCamera.FOV_DEG * 0.5))
	var frac_h: float = free.size.y / maxf(vp.y, 1.0)
	var frac_w: float = free.size.x / maxf(vp.x, 1.0)
	var aspect: float = vp.x / maxf(vp.y, 1.0)
	var dist: float = 1.08 * maxf(half_w / (t * aspect * frac_w), 0.5 * (top + 0.3) / (t * frac_h)) + half_w * 0.3
	# Le centre de la zone libre n'est pas celui de la vue : la cible descend d'autant.
	var dy: float = (free.get_center().y - vp.y * 0.5) / vp.y * 2.0 * t * dist
	var mid: Vector3 = _offset * 0.5
	cam.override_point = Vector3(mid.x, 0.5 * (top - 0.3) + dy, mid.z)
	cam.override_dist = dist
	cam.use_override = true
