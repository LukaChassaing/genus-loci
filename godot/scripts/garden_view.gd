class_name GardenView
extends Node3D
## Arc « potager » : une planche de culture (modèle de couvert, `dendro_core::crop`) dessinée par instances.
##
## Le cœur exporte les plantes (`get_bed_plants`, 11 flottants) et les organes récoltés (`get_bed_produce`,
## 13 flottants) ; cette vue construit une fois par espèce un gabarit de plante selon le port (`habit` : rosette,
## touffe, dressée, buisson, sympodiale tuteurée, volubile ou à vrilles sur rame, coureuse) et un gabarit d'organe
## par profil de révolution (`shape` : sphère, ovoïde, côtes, racine pivotante, tubercule, bulbe, pomme, gousse,
## grappe), puis remplit des `MultiMeshInstance3D` quand l'état change (une fois par jour simulé au plus). Rien
## n'est reconstruit par image. Les organes souterrains (racines charnues, tubercules) et les racines de la culture,
## avec les nodosités des légumineuses, sont sous le sol : on les voit par la coupe du sol (sol transparent,
## DENDRO_XRAY=1, ou le calque Sol). Les arbres et les petits fruits (modèle par bourgeons) ne passent pas par ici.
##
## Accroche : une ligne dans main.gd (`_build_tree_nodes`), comme FlowerView. DENDRO_NO_POTAGER=1 désactive la vue
## (mesure « avant » du banc DENDRO_BENCH). DENDRO_CAM=bed (planche entière), bedcut (coupe du sol), produce
## (gros plan sur un fruit ou un légume) visent la caméra pour les captures.

const PLANT_STRIDE: int = 11
const PRODUCE_STRIDE: int = 13
const NODULE_COLOR: Color = Color(0.92, 0.62, 0.62)
const ROOT_COLOR: Color = Color(0.86, 0.80, 0.66)

var host: Node3D
var counts: Vector3i = Vector3i.ZERO  # plantes, organes, nodosités
var builds: int = 0
var _species: int = -1
var _ver: int = -1
var _traits: Dictionary = {}
var _bed: bool = false
var _plant_mi: MultiMeshInstance3D
var _stake_mi: MultiMeshInstance3D
var _produce_mi: MultiMeshInstance3D
var _root_mi: MultiMeshInstance3D
var _nodule_mi: MultiMeshInstance3D
var _soil_mi: MeshInstance3D
var _edge_mi: MeshInstance3D
var _mulch_mi: MeshInstance3D
var _disabled: bool = OS.get_environment("DENDRO_NO_POTAGER") == "1"
var _aimed: bool = false


func _init(h: Node3D) -> void:
	host = h
	name = "GardenView"


func _ready() -> void:
	_plant_mi = _mmi("plants", true)
	_stake_mi = _mmi("stakes", true)
	_produce_mi = _mmi("produce", true)
	_root_mi = _mmi("roots", false)
	_nodule_mi = _mmi("nodules", false)
	_soil_mi = MeshInstance3D.new()
	_soil_mi.name = "bed_soil"
	add_child(_soil_mi)
	_edge_mi = MeshInstance3D.new()
	_edge_mi.name = "bed_edge"
	add_child(_edge_mi)
	_mulch_mi = MeshInstance3D.new()
	_mulch_mi.name = "mulch"
	add_child(_mulch_mi)


func _mmi(n: String, shadows: bool) -> MultiMeshInstance3D:
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.name = n
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _sim() -> Object:
	return host.get("sim") if host != null else null


func _process(_delta: float) -> void:
	var sim: Object = _sim()
	if sim == null or _disabled:
		visible = false
		return
	refresh()


## Met à jour la planche si l'espèce ou l'état a changé (chaque image ; appelé aussi par l'auto-test).
func refresh(force: bool = false) -> void:
	var sim: Object = _sim()
	if sim == null:
		return
	var sp: int = sim.get_species()
	if sp != _species:
		_species = sp
		_bed = bool(sim.is_bed())
		visible = _bed
		_aimed = false
		if _bed:
			_traits = sim.get_produce_traits()
			_build_templates()
		force = true
	if not _bed:
		if counts != Vector3i.ZERO:
			_clear()
		return
	var v: int = sim.get_flower_version()
	if v == _ver and not force:
		return
	_ver = v
	_fill(sim)


func _clear() -> void:
	for mi: MultiMeshInstance3D in [_plant_mi, _stake_mi, _produce_mi, _root_mi, _nodule_mi]:
		mi.multimesh.instance_count = 0
	counts = Vector3i.ZERO


# ------------------------------------------------------------------ remplissage

func _fill(sim: Object) -> void:
	var info: Dictionary = sim.get_bed_info()
	var pl: PackedFloat32Array = sim.get_bed_plants()
	var pr: PackedFloat32Array = sim.get_bed_produce()
	var n: int = pl.size() / PLANT_STRIDE
	var habit: String = String(_traits.get("habit", "upright"))
	var leaf: Color = _traits.get("leaf_color", Color(0.3, 0.5, 0.2))
	var staked: bool = habit in ["sympodial", "twining", "tendril"] or (habit == "upright" and float(_traits.get("height_max_m", 0.0)) > 1.0)
	# Plantes.
	var mm: MultiMesh = _plant_mi.multimesh
	mm.instance_count = 0
	mm.instance_count = n
	var sm: MultiMesh = _stake_mi.multimesh
	sm.instance_count = 0
	sm.instance_count = n if staked else 0
	var rm: MultiMesh = _root_mi.multimesh
	rm.instance_count = 0
	rm.instance_count = n
	var depth: float = float(info.get("root_depth_m", 0.0))
	var nod: int = int(info.get("nodules", 0))
	var km: MultiMesh = _nodule_mi.multimesh
	km.instance_count = 0
	km.instance_count = n * nod
	var k_nod: int = 0
	for i: int in n:
		var o: int = i * PLANT_STRIDE
		var x: float = pl[o]
		var z: float = pl[o + 1]
		var h: float = maxf(pl[o + 2], 0.02)
		var r: float = maxf(pl[o + 3], 0.02)
		var yaw: float = pl[o + 4]
		var sen: float = pl[o + 6]
		var frost: float = pl[o + 7]
		var stalk: float = pl[o + 8]
		var twining: bool = pl[o + 10] > 0.5
		var hh: float = maxf(h, stalk)
		var basis: Basis = Basis(Vector3.UP, yaw).scaled(Vector3(r, hh, r))
		mm.set_instance_transform(i, Transform3D(basis, Vector3(x, 0.0, z)))
		# Feuillage : vert de l'espèce, jaunit en fin de cycle, brunit au gel.
		var c: Color = leaf.lerp(Color(0.72, 0.66, 0.28), clampf(sen, 0.0, 1.0) * 0.8).lerp(Color(0.35, 0.25, 0.14), clampf(frost, 0.0, 1.0))
		mm.set_instance_color(i, c)
		if staked:
			var sh: float = maxf(float(_traits.get("height_max_m", 1.0)) * (1.15 if habit != "tendril" else 1.0), 0.6)
			if twining:
				sh = maxf(sh, 2.0)
			sm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(1.0, sh, 1.0)), Vector3(x + 0.05, 0.0, z)))
			sm.set_instance_color(i, Color(0.55, 0.42, 0.28))
		rm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw * 1.7).scaled(Vector3(maxf(r * 0.6, 0.04), maxf(depth, 0.03), maxf(r * 0.6, 0.04))), Vector3(x, 0.0, z)))
		rm.set_instance_color(i, ROOT_COLOR)
		# Nodosités : petites sphères roses le long des racines (positions fixes par plante).
		for k: int in nod:
			var a: float = float((i * 37 + k * 101) % 360) * PI / 180.0
			var t: float = 0.15 + 0.6 * float((i * 13 + k * 29) % 97) / 97.0
			var rr: float = maxf(r * 0.6, 0.04) * (0.3 + 0.6 * t)
			var p: Vector3 = Vector3(x + rr * cos(a), -t * maxf(depth, 0.05), z + rr * sin(a))
			km.set_instance_transform(k_nod, Transform3D(Basis().scaled(Vector3.ONE * 0.006), p))
			km.set_instance_color(k_nod, NODULE_COLOR)
			k_nod += 1
	# Organes récoltés.
	var m: int = pr.size() / PRODUCE_STRIDE
	var pm: MultiMesh = _produce_mi.multimesh
	pm.instance_count = 0
	pm.instance_count = m
	for i: int in m:
		var o: int = i * PRODUCE_STRIDE
		var p: Vector3 = Vector3(pr[o], pr[o + 1], pr[o + 2])
		var length: float = maxf(pr[o + 3], 0.002)
		var dia: float = maxf(pr[o + 4], 0.002)
		var tilt: float = pr[o + 9]
		var yaw2: float = pr[o + 10]
		var b: Basis = Basis(Vector3.UP, yaw2) * Basis(Vector3.RIGHT, tilt)
		pm.set_instance_transform(i, Transform3D(b.scaled(Vector3(dia, length, dia)), p))
		pm.set_instance_color(i, Color(pr[o + 6], pr[o + 7], pr[o + 8]))
	counts = Vector3i(n, m, k_nod)
	_mulch_mi.visible = float(info.get("mulch", 0.0)) > 0.05
	var aabb: AABB = AABB(Vector3(-1.0, -1.6, -1.6), Vector3(2.0, 4.0, 3.2))
	for mi: MultiMeshInstance3D in [_plant_mi, _stake_mi, _produce_mi, _root_mi, _nodule_mi]:
		mi.custom_aabb = aabb
	var cam_env: String = OS.get_environment("DENDRO_CAM")
	if cam_env in ["bed", "bedcut", "produce"]:
		_aim(cam_env, pr, m)


## Captures : planche entière (bed), coupe du sol (bedcut) ou gros plan sur un organe (produce).
func _aim(mode: String, pr: PackedFloat32Array, m: int) -> void:
	var cam: Object = host.get("cam")
	if cam == null:
		return
	var d: String = OS.get_environment("DENDRO_CAMDIST")
	var h: float = float(_traits.get("height_max_m", 0.4))
	cam.set("use_override", true)
	if mode == "bed":
		cam.set("override_point", Vector3(0.0, clampf(0.35 * h, 0.08, 0.6), 0.0))
		cam.set("override_dist", float(d) if d != "" else clampf(2.2 + h, 2.4, 4.5))
		cam.call("set_angles", 0.55, 0.42)
	elif mode == "bedcut":
		cam.set("override_point", Vector3(0.0, -0.12, 0.0))
		cam.set("override_dist", float(d) if d != "" else 1.9)
		cam.call("set_angles", 0.35, 0.12)
	else:
		# Un organe mûr (ou le plus mûr) au bord de la planche, pas sous terre.
		var best: int = -1
		var score: float = -1e9
		for i: int in m:
			var o: int = i * PRODUCE_STRIDE
			if pr[o + 11] > 0.5:
				continue
			var s: float = pr[o + 5] * 2.0 + pr[o + 2] * 0.3 - absf(pr[o]) * 0.2
			if s > score:
				score = s
				best = o
		if best < 0:
			return
		cam.set("override_point", Vector3(pr[best], pr[best + 1], pr[best + 2]))
		cam.set("override_dist", float(d) if d != "" else maxf(pr[best + 3] * 6.0, 0.35))
		cam.call("set_angles", 0.4, 0.25)


# ------------------------------------------------------------------ gabarits

func _build_templates() -> void:
	builds += 1
	var habit: String = String(_traits.get("habit", "upright"))
	_plant_mi.multimesh.mesh = _plant_mesh(habit)
	_plant_mi.material_override = _vc_material(0.85, true)
	_stake_mi.multimesh.mesh = _cylinder(0.008, 1.0, 5, Color(0.55, 0.42, 0.28))
	_stake_mi.material_override = _vc_material(0.9, false)
	_produce_mi.multimesh.mesh = produce_mesh(String(_traits.get("shape", "sphere")), int(_traits.get("lobes", 0)))
	var surf: String = String(_traits.get("surface", "smooth"))
	var rough: float = {"glossy": 0.25, "smooth": 0.55, "bloom": 0.85, "hairy": 0.9, "netted": 0.95, "achenes": 0.6}.get(surf, 0.6)
	_produce_mi.material_override = _vc_material(rough, false)
	_root_mi.multimesh.mesh = _root_fan()
	_root_mi.material_override = _vc_material(0.95, false)
	_nodule_mi.multimesh.mesh = _sphere(6, 4)
	_nodule_mi.material_override = _vc_material(0.6, false)
	var w: float = float(_traits.get("bed_width_m", 1.2))
	var l: float = float(_traits.get("bed_length_m", 2.4))
	var soil_box: BoxMesh = BoxMesh.new()
	soil_box.size = Vector3(w, 0.03, l)
	_soil_mi.mesh = soil_box
	_soil_mi.position = Vector3(0.0, 0.003, 0.0)
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.albedo_color = Color(0.20, 0.14, 0.10)
	sm.roughness = 1.0
	_soil_mi.material_override = sm
	_edge_mi.mesh = _edging(w, l)
	var em: StandardMaterial3D = StandardMaterial3D.new()
	em.albedo_color = Color(0.45, 0.33, 0.22)
	em.roughness = 0.9
	_edge_mi.material_override = em
	var mulch: BoxMesh = BoxMesh.new()
	mulch.size = Vector3(w - 0.04, 0.02, l - 0.04)
	_mulch_mi.mesh = mulch
	_mulch_mi.position = Vector3(0.0, 0.022, 0.0)
	var mm2: StandardMaterial3D = StandardMaterial3D.new()
	mm2.albedo_color = Color(0.80, 0.70, 0.42)
	mm2.roughness = 1.0
	_mulch_mi.material_override = mm2


static func _vc_material(rough: float, two_sided: bool) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = rough
	if two_sided:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Feuille : un limbe courbé (quad subdivisé) de la base `b` vers la direction `dir`, longueur `len`, largeur `wid`,
## courbure `bend` (retombée du bout). Ajoute ses triangles à `st`.
static func _blade(st: SurfaceTool, b: Vector3, dir: Vector3, len: float, wid: float, bend: float, col: Color) -> void:
	var side: Vector3 = dir.cross(Vector3.UP)
	if side.length_squared() < 1e-6:
		side = Vector3.RIGHT
	side = side.normalized()
	var seg: int = 4
	var prev_l: Vector3 = b
	var prev_r: Vector3 = b
	for s: int in range(1, seg + 1):
		var t: float = float(s) / float(seg)
		var w: float = wid * sin(PI * minf(t * 0.95 + 0.05, 1.0)) * 0.5
		var c: Vector3 = b + dir * (len * t) + Vector3.DOWN * (bend * len * t * t)
		var lft: Vector3 = c - side * w
		var rgt: Vector3 = c + side * w
		var nrm: Vector3 = (dir.cross(side)).normalized()
		if nrm.y < 0.0:
			nrm = -nrm
		var shade: Color = col.darkened(0.15 * (1.0 - t))
		for v: Vector3 in [prev_l, lft, rgt, prev_l, rgt, prev_r]:
			st.set_color(shade)
			st.set_normal(nrm)
			st.add_vertex(v)
		prev_l = lft
		prev_r = rgt


static func _stem(st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color) -> void:
	var d: Vector3 = (b - a)
	if d.length() < 1e-5:
		return
	var u: Vector3 = d.normalized().cross(Vector3.FORWARD if absf(d.normalized().y) > 0.9 else Vector3.UP).normalized()
	var v: Vector3 = d.normalized().cross(u).normalized()
	var k: int = 4
	for i: int in k:
		var a0: float = TAU * float(i) / float(k)
		var a1: float = TAU * float(i + 1) / float(k)
		var o0: Vector3 = (u * cos(a0) + v * sin(a0)) * r
		var o1: Vector3 = (u * cos(a1) + v * sin(a1)) * r
		for p: Vector3 in [a + o0, b + o0, b + o1, a + o0, b + o1, a + o1]:
			st.set_color(col)
			st.set_normal((p - a - d.normalized() * (p - a).dot(d.normalized())).normalized())
			st.add_vertex(p)


## Gabarit d'une plante de hauteur 1 et de rayon 1 (mis à l'échelle par instance) selon le port.
static func _plant_mesh(habit: String) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g: Color = Color(1, 1, 1)
	var stem_c: Color = Color(0.82, 0.88, 0.70)
	match habit:
		"rosette":
			# Feuilles radiales en deux couronnes, les intérieures plus dressées.
			for ring: int in 2:
				var nl: int = 9 if ring == 0 else 6
				for i: int in nl:
					var a: float = TAU * (float(i) + 0.5 * ring) / float(nl)
					var up: float = 0.35 if ring == 0 else 0.9
					var dir: Vector3 = Vector3(cos(a), up, sin(a)).normalized()
					_blade(st, Vector3(0, 0.02, 0), dir, 1.05 if ring == 0 else 0.75, 0.55, 0.25 if ring == 0 else 0.1, g)
		"tuft":
			for i: int in 7:
				var a: float = TAU * float(i) / 7.0
				var dir: Vector3 = Vector3(0.18 * cos(a), 1.0, 0.18 * sin(a)).normalized()
				_blade(st, Vector3(0, 0.0, 0), dir, 1.0, 0.09, 0.08, g)
		"sympodial":
			# Tige en zigzag tuteurée, feuilles composées alternes.
			var p: Vector3 = Vector3.ZERO
			for s: int in 6:
				var q: Vector3 = p + Vector3(0.08 * (1 if s % 2 == 0 else -1), 1.0 / 6.0, 0.0)
				_stem(st, p, q, 0.012, stem_c)
				var a: float = float(s) * 2.4
				_blade(st, q, Vector3(cos(a), 0.15, sin(a)).normalized(), 0.9, 0.5, 0.3, g)
				p = q
		"twining", "tendril":
			# Tige en hélice autour de la rame, feuilles écartées.
			var turns: float = 3.0 if habit == "twining" else 1.5
			var prev: Vector3 = Vector3(0.05, 0, 0)
			for s: int in range(1, 13):
				var t: float = float(s) / 12.0
				var a: float = TAU * turns * t
				var q: Vector3 = Vector3(0.05 + 0.04 * cos(a), t, 0.04 * sin(a))
				_stem(st, prev, q, 0.008, stem_c)
				if s % 2 == 0:
					_blade(st, q, Vector3(cos(a + 1.2), 0.2, sin(a + 1.2)).normalized(), 0.6, 0.45, 0.2, g)
				prev = q
		"trailing":
			# Coureurs au sol, grandes feuilles dressées sur pétioles.
			for i: int in 4:
				var a: float = TAU * float(i) / 4.0 + 0.4
				var d: Vector3 = Vector3(cos(a), 0, sin(a))
				_stem(st, Vector3(0, 0.02, 0), d * 1.0 + Vector3(0, 0.02, 0), 0.015, stem_c)
				for k: int in 3:
					var b: Vector3 = d * (0.3 + 0.3 * k) + Vector3(0, 0.02, 0)
					_blade(st, b, (Vector3(0, 1, 0) + d * 0.3).normalized(), 0.55, 0.6, 0.35, g)
		"bush":
			for i: int in 5:
				var a: float = TAU * float(i) / 5.0
				var top: Vector3 = Vector3(0.35 * cos(a), 0.75, 0.35 * sin(a))
				_stem(st, Vector3.ZERO, top, 0.01, stem_c)
				_blade(st, top, Vector3(cos(a), 0.35, sin(a)).normalized(), 0.75, 0.5, 0.25, g)
				_blade(st, top * 0.6, Vector3(cos(a + 1.0), 0.2, sin(a + 1.0)).normalized(), 0.6, 0.45, 0.25, g)
		_:
			# Dressé : tige centrale, feuilles alternes sur quatre niveaux.
			_stem(st, Vector3.ZERO, Vector3(0, 1.0, 0), 0.012, stem_c)
			for s: int in 6:
				var t: float = 0.2 + 0.15 * float(s)
				var a: float = float(s) * 2.4
				_blade(st, Vector3(0, t, 0), Vector3(cos(a), 0.3, sin(a)).normalized(), 0.8 * (1.1 - 0.5 * t), 0.4, 0.25, g)
	return st.commit()


static func _cylinder(r: float, h: float, k: int, col: Color) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_stem(st, Vector3.ZERO, Vector3(0, h, 0), r, col)
	return st.commit()


## Racines d'une plante (profondeur 1, rayon 1) : pivot et cinq radicelles obliques.
static func _root_fan() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c: Color = Color(1, 1, 1)
	_stem(st, Vector3.ZERO, Vector3(0, -1.0, 0), 0.02, c)
	for i: int in 5:
		var a: float = TAU * float(i) / 5.0
		_stem(st, Vector3(0, -0.05, 0), Vector3(cos(a), -0.7, sin(a)), 0.012, c)
	return st.commit()


static func _sphere(seg: int, rings: int) -> ArrayMesh:
	return produce_mesh("sphere", 0, seg, rings)


## Rayon relatif (diamètre 1) le long de l'axe, t = 0 (bas) .. 1 (haut), pour un profil de révolution.
static func profile(shape: String, t: float) -> float:
	var s: float = sin(PI * t)
	match shape:
		"ovoid":
			return 0.5 * sin(PI * pow(t, 0.8))
		"pyriform":
			return 0.5 * sin(PI * t) * (1.0 - 0.45 * t)
		"elongated", "pod":
			return 0.5 * pow(maxf(s, 0.0), 0.35)
		"taproot":
			# Pivot effilé : épais en haut (collet), pointe en bas.
			return 0.5 * pow(t, 1.6) * (1.0 - 0.6 * pow(t, 8.0)) + 0.02
		"bulb":
			return 0.5 * sin(PI * pow(t, 0.7)) * (1.0 - 0.15 * t)
		"tuber":
			return 0.5 * pow(maxf(s, 0.0), 0.6)
		_:
			return 0.5 * s


## Gabarit d'un organe de longueur 1 et de diamètre 1, centré (axe +Y), par profil de révolution (8 x 6 au LOD0) ;
## côtes : rayon modulé en cos(lobes x angle) ; grappe : petites sphères sur un axe ; pomme : coquilles imbriquées.
static func produce_mesh(shape: String, lobes: int = 0, seg: int = 10, rings: int = 7) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if shape == "bunch":
		# Grappe : baies sur un axe conique (raisin, groseilles, framboise vue de loin).
		for i: int in 18:
			var t: float = float(i) / 18.0
			var a: float = float(i) * 2.4
			var rr: float = 0.35 * (1.0 - 0.7 * t)
			_ball(st, Vector3(rr * cos(a), 0.45 - t * 0.9, rr * sin(a)), 0.16, Color(1, 1, 1))
		return st.commit()
	var layers: int = 3 if shape == "head" else 1
	for layer: int in layers:
		var scale: float = 1.0 - 0.18 * float(layer)
		var pts: Array = []
		for j: int in rings + 1:
			var t: float = float(j) / float(rings)
			var row: Array = []
			for i: int in seg + 1:
				var a: float = TAU * float(i) / float(seg)
				var r: float = profile(shape, t)
				if shape == "ribbed" and lobes > 0:
					r *= 1.0 + 0.12 * cos(float(lobes) * a)
				if shape == "head":
					r *= 1.0 + 0.06 * cos(5.0 * a + float(layer))
				var flat: float = 0.55 if shape == "pod" else 1.0
				row.append(Vector3(r * cos(a) * scale, (t - 0.5) * scale, r * sin(a) * scale * flat))
			pts.append(row)
		for j: int in rings:
			for i: int in seg:
				var p00: Vector3 = pts[j][i]
				var p10: Vector3 = pts[j][i + 1]
				var p01: Vector3 = pts[j + 1][i]
				var p11: Vector3 = pts[j + 1][i + 1]
				for p: Vector3 in [p00, p01, p11, p00, p11, p10]:
					var n: Vector3 = Vector3(p.x, 0.0, p.z).normalized() if Vector3(p.x, 0.0, p.z).length() > 1e-4 else Vector3(0, signf(p.y), 0)
					st.set_color(Color(1, 1, 1).darkened(0.12 * float(layer)))
					st.set_normal(n)
					st.add_vertex(p)
	return st.commit()


static func _ball(st: SurfaceTool, c: Vector3, r: float, col: Color) -> void:
	var seg: int = 6
	var rings: int = 4
	for j: int in rings:
		for i: int in seg:
			var t0: float = PI * float(j) / float(rings)
			var t1: float = PI * float(j + 1) / float(rings)
			var a0: float = TAU * float(i) / float(seg)
			var a1: float = TAU * float(i + 1) / float(seg)
			var q: Array[Vector3] = [
				Vector3(sin(t0) * cos(a0), cos(t0), sin(t0) * sin(a0)), Vector3(sin(t1) * cos(a0), cos(t1), sin(t1) * sin(a0)),
				Vector3(sin(t1) * cos(a1), cos(t1), sin(t1) * sin(a1)), Vector3(sin(t0) * cos(a1), cos(t0), sin(t0) * sin(a1))]
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.set_color(col)
				st.set_normal(q[k])
				st.add_vertex(c + q[k] * r)


## Bordure en planches de la planche (largeur w, longueur l).
static func _edging(w: float, l: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c: Color = Color(1, 1, 1)
	var th: float = 0.025
	var h: float = 0.12
	for side: int in 4:
		var horiz: bool = side < 2
		var sx: float = (w * 0.5 + th * 0.5) * (1.0 if side % 2 == 0 else -1.0)
		var sz: float = (l * 0.5 + th * 0.5) * (1.0 if side % 2 == 0 else -1.0)
		var size: Vector3 = Vector3(th, h, l + 2.0 * th) if horiz else Vector3(w, h, th)
		var center: Vector3 = Vector3(sx, h * 0.5 - 0.06, 0.0) if horiz else Vector3(0.0, h * 0.5 - 0.06, sz)
		_box(st, center, size, c)
	return st.commit()


static func _box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var hx: float = s.x * 0.5
	var hy: float = s.y * 0.5
	var hz: float = s.z * 0.5
	var faces: Array = [
		[Vector3(1, 0, 0), [Vector3(hx, -hy, -hz), Vector3(hx, hy, -hz), Vector3(hx, hy, hz), Vector3(hx, -hy, hz)]],
		[Vector3(-1, 0, 0), [Vector3(-hx, -hy, hz), Vector3(-hx, hy, hz), Vector3(-hx, hy, -hz), Vector3(-hx, -hy, -hz)]],
		[Vector3(0, 1, 0), [Vector3(-hx, hy, -hz), Vector3(-hx, hy, hz), Vector3(hx, hy, hz), Vector3(hx, hy, -hz)]],
		[Vector3(0, 0, 1), [Vector3(-hx, -hy, hz), Vector3(hx, -hy, hz), Vector3(hx, hy, hz), Vector3(-hx, hy, hz)]],
		[Vector3(0, 0, -1), [Vector3(hx, -hy, -hz), Vector3(-hx, -hy, -hz), Vector3(-hx, hy, -hz), Vector3(hx, hy, -hz)]],
	]
	for f: Array in faces:
		var n: Vector3 = f[0]
		var q: Array = f[1]
		for k: int in [0, 1, 2, 0, 2, 3]:
			st.set_color(col)
			st.set_normal(n)
			st.add_vertex(c + q[k])
