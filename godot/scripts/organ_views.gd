class_name OrganViews
extends RefCounted
## Organ views shared by the free mode (main.gd, the « Vue » column) and the Pl@ntNet bench (PlantNetViews): when a
## seasonal view has something to show, and which flower, fruit or leafy shoot a close-up aims at. `host` is the node
## that holds the plant's meshes, in its own frame: main.gd or a PlantMount, with leaf_mi, wood_mi, flower_mi,
## flower_mat, foliage (FoliageHd or null) and flowers (FlowerView).

## Seeds lie on the ground this many days after the last ripe fruits (display choice [à sourcer]).
const SEED_GROUND_DAYS: int = 90
## Close-ups try this many candidates for a clear line of sight.
const VISIBLES_MAX: int = 200
## m: the line of sight stops this short of the organ (the leaves around it do not hide it).
const VISIBLE_MARGIN: float = 0.03


## m: frame width of the « rameau » close-up on a terminal winter bud (BudView): the bud fills two thirds of the frame,
## as in a bud photograph (a real horse chestnut bud photo, Commons 20140225Aesculus_hippocastanum.jpg, is rank 1 on
## Pl@ntNet, score 0.63). Rendering choice: 8 and 6.5 cm frames did worse, 25 cm gave one view in 4 a rank.
const RAMEAU_FRAME: float = 0.05
## « Rameau » close-up: the eye level with the bud (slope RAMEAU_UP), as in that photograph; from below (-0.6), against
## the sky, the horse chestnut was never ranked.
const RAMEAU_UP: float = 0.0


## Seasonal views: {"fleur", "fruit", "graine", "rameau"} -> bool. `state` keeps the days the seeds stay on the ground
## between calls ({} to start); `has_seed`: the species' seed is described (get_floral_traits()["seed"]); `has_bud`:
## winter buds are drawn (BudView), shown while the tree is leafless.
static func seasonal(sim: TreeSim, state: Dictionary, has_seed: bool, has_bud: bool = false) -> Dictionary:
	var fruit: bool = sim.get_fruit_density() > 0.05
	var today: int = sim.get_year() * 365 + sim.get_day_of_year()
	if today < int(state.get("seen", -1)):
		state["until"] = -1  # back in time (new seed, loading)
	state["seen"] = today
	if fruit and sim.get_fruit_ripeness() > 0.8:
		state["until"] = today + SEED_GROUND_DAYS
	return {
		"fleur": sim.get_flower_density() > 0.05,
		"fruit": fruit,
		"graine": has_seed and today <= int(state.get("until", -1)),
		"rameau": has_bud and sim.get_leaf_density() < BudView.LEAFLESS,
	}


## Centres of the flowers (`want_fruit` false) or fruits drawn: FlowerView's 3D instances (the origin is the point of
## attachment, the organ hangs along +Y over its size), else the centre of each card the shader keeps
## (ProcTextures.card_hash; cards with alpha >= 0.75 are flowers, dendro_core::mesh::build_leaves). Fruits painted at
## the leaf axils (FoliageHd.axil_fruits): the leaf vertices (the leafy shoot that bears them).
static func blossom_points(host: Node3D, sim: TreeSim, want_fruit: bool) -> PackedVector3Array:
	var pts: PackedVector3Array = PackedVector3Array()
	if want_fruit and FoliageHd.axil_fruits(sim):
		return mesh_points(host.get("leaf_mi").mesh)
	var fv: Node = host.get("flowers")
	var mmi: MultiMeshInstance3D = fv.get_node_or_null("fruit" if want_fruit else "flower") if fv != null else null
	if mmi != null and mmi.multimesh != null:
		var mm: MultiMesh = mmi.multimesh
		var n: int = mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
		for i: int in n:
			var xf: Transform3D = mmi.transform * mm.get_instance_transform(i)
			pts.append(xf.origin + xf.basis.y * 0.5)
	if not pts.is_empty():
		return pts
	var m: Mesh = (host.get("flower_mi") as MeshInstance3D).mesh
	if m == null:
		return pts
	var mat: ShaderMaterial = host.get("flower_mat")
	var keep: float = float(mat.get_shader_parameter("fruit_keep" if want_fruit else "flower_keep"))
	for s: int in m.get_surface_count():
		var a: Array = m.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var col: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for i: int in range(0, v.size() - 3, 4):
			var is_fruit: bool = col.size() > i and col[i].a < 0.75
			if is_fruit == want_fruit and ProcTextures.card_hash(i / 4) <= keep:
				pts.append((v[i] + v[i + 1] + v[i + 2] + v[i + 3]) * 0.25)
	return pts


## Of `pts` between heights `lo` and `hi`, the one furthest towards `side` that can be seen from `side`: candidates
## one per 2 cm cell, the VISIBLES_MAX furthest out tried in turn; the line of sight from the eye at `dist` metres
## along (side + `up` y) must cross neither the leaves (flat cards and the HD foliage's sprigs and twigs) nor the wood,
## up to VISIBLE_MARGIN from the point. None clear: the furthest out; null when no point is in the band.
static func visible_point(host: Node3D, pts: PackedVector3Array, lo: float, hi: float, side: Vector3, dist: float,
		up: float, radius: float = 0.0) -> Variant:
	var cells: Dictionary = {}
	for p: Vector3 in pts:
		if p.y < lo or p.y > hi:
			continue
		var key: Vector3i = Vector3i((p / 0.02).floor())
		if not cells.has(key):
			cells[key] = p
	var cand: Array = cells.values()
	if cand.is_empty():
		return null
	cand.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.dot(side) > b.dot(side))
	var blockers: Array[TriangleMesh] = []
	for mi: MeshInstance3D in [host.get("leaf_mi"), host.get("wood_mi")]:
		if mi != null and mi.visible and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var tm_mi: TriangleMesh = mi.mesh.generate_triangle_mesh()
			if tm_mi != null:  # null for a mesh without triangles (the bare tree's leaf mesh)
				blockers.append(tm_mi)
	var foliage: FoliageHd = host.get("foliage")
	if foliage != null:
		for mmi: MultiMeshInstance3D in [foliage.cards_mmi, foliage.twigs_mmi]:
			var tm: TriangleMesh = multimesh_triangles(host, mmi)
			if tm != null:
				blockers.append(tm)
	var look: Vector3 = (side + Vector3(0.0, up, 0.0)).normalized()
	# With `radius`, four more lines of sight to points around the target (a bouquet, not just its centre flower);
	# none fully clear: the point with the most clear lines.
	var rs: Vector3 = look.cross(Vector3.UP).normalized() * radius
	var ru: Vector3 = look.cross(rs).normalized() * radius
	var offsets: Array = [Vector3.ZERO] if radius <= 0.0 else [Vector3.ZERO, rs, -rs, ru, -ru]
	var best: Vector3 = cand[0]
	var best_clear: int = -1
	for i: int in mini(cand.size(), VISIBLES_MAX):
		var p: Vector3 = cand[i]
		var clear: int = 0
		for o: Vector3 in offsets:
			var eye: Vector3 = p + look * dist
			var stop: Vector3 = p + o + look * VISIBLE_MARGIN
			var hidden: bool = false
			for tm: TriangleMesh in blockers:
				if not tm.intersect_segment(eye, stop).is_empty():
					hidden = true
					break
			if not hidden:
				clear += 1
		if clear == offsets.size():
			return p
		if clear > best_clear:
			best_clear = clear
			best = p
	return best


## Winter bud close-up (« rameau »): the terminal buds of `buds` (BudView) whose shoot is seen side on from `side`
## (|cos| to the line of sight under PROFILE_COS) and points upwards (PROFILE_UP), as a twig is photographed; the shoots furthest
## out point at the camera, their bud seen end on. All the tips when none qualifies.
const PROFILE_COS: float = 0.5
## ... and stands up (dir.y over PROFILE_UP, about 37 deg from the vertical): a bud close-up shows an upright shoot
## (on Pl@ntNet, the horse chestnut's level buds failed where the upright ones ranked 2-4).
const PROFILE_UP: float = 0.8
static func profile_tips(buds: BudView, side: Vector3) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for i: int in buds.tips.size():
		var d: Vector3 = buds.tip_dirs[i]
		if absf(d.dot(side)) < PROFILE_COS and d.y > PROFILE_UP:
			out.append(buds.tips[i])
	return out if not out.is_empty() else buds.tips


## Triangles of a MultiMesh in the frame of `host`; null when empty.
static func multimesh_triangles(host: Node3D, mmi: MultiMeshInstance3D) -> TriangleMesh:
	var mm: MultiMesh = mmi.multimesh
	if not mmi.visible or mm == null or mm.mesh == null or mm.visible_instance_count == 0:
		return null
	var n: int = mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
	var faces: PackedVector3Array = mm.mesh.get_faces()
	var to_plant: Transform3D = host.global_transform.affine_inverse() * mmi.global_transform
	var all: PackedVector3Array = PackedVector3Array()
	all.resize(n * faces.size())
	var j: int = 0
	for i: int in n:
		var xf: Transform3D = to_plant * mm.get_instance_transform(i)
		for f: Vector3 in faces:
			all[j] = xf * f
			j += 1
	var tm: TriangleMesh = TriangleMesh.new()
	tm.create_from_faces(all)
	return tm


## Mesh vertices, about `cap` per surface at most (0: all).
static func mesh_points(m: Mesh, cap: int = 4000) -> PackedVector3Array:
	var pts: PackedVector3Array = PackedVector3Array()
	if m == null:
		return pts
	for s: int in m.get_surface_count():
		var a: Array = m.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var step: int = 1 if cap <= 0 else maxi(1, v.size() / cap)
		for i: int in range(0, v.size(), step):
			pts.append(v[i])
	return pts


## Gros plan d'un chaton, d'une grappe pendante, d'une touffe ou d'un fruit sec : largeur du cadre en tailles de grappe.
const BLOSSOM_FRAME_CLUSTERS: float = 2.5

## Close-up frame width (m) of a flower or fruit view: three leaf lengths (a framing on the organ's own size cost the
## zelkova's fruit on Pl@ntNet, rank 2 to 8: the leaves around it name the plant), 12-60 cm; fruits painted at the
## leaf axils: the leafy shoot, 1.5 leaf lengths, 5-60 cm.
## Largeur de la vue Fleur d'un arbre à bouquets, en diamètres de bouquet.
const BOUQUET_FRAME: float = 1.6


static func blossom_frame(sim: TreeSim, want_fruit: bool) -> float:
	if want_fruit and FoliageHd.axil_fruits(sim):
		return clampf(sim.get_leaf_length_m() * 1.5, 0.05, 0.6)
	# Catkins, hanging racemes, tufts (drawn at their real size) and dry fruits (nuts, acorns, samaras): framed on
	# the cluster itself, BLOSSOM_FRAME_CLUSTERS of its size (three leaf lengths left a 3 cm oak catkin a speck).
	if not want_fruit and sim.get_blossom_shape() >= 2:
		return clampf(sim.get_flower_cluster_cm() * 0.01 * BLOSSOM_FRAME_CLUSTERS, 0.06, 0.6)
	# Un arbre aux fleurs en bouquets (pommier, poirier) : cadré sur le bouquet, comme on photographie une fleur de
	# pommier ; trois longueurs de feuille le noyaient dans le feuillage (un tiers de l'image).
	var ft: Dictionary = sim.get_floral_traits()
	# Même règle pour un corymbe placé par l'architecture (rosiers) : cadré sur la longueur d'une feuille, l'églantier
	# ne montrait que des taches roses (5 % de l'image contre ~15 % sur les photos de référence).
	var bouquet_like: bool = not bool(ft.get("architectural", false)) or String(ft.get("inflorescence", "")) == "corymb"
	if not want_fruit and bouquet_like and float(ft.get("flowers_per_node", 1.0)) > 1.0:
		var bouquet: float = 2.0 * 0.8 * float(ft.get("pedicel_m", 0.0)) + float(ft.get("flower_size_cm", 3.0)) * 0.01
		return clampf(bouquet * BOUQUET_FRAME, 0.06, 0.6)
	if want_fruit and sim.get_fruit_kind() in [1, 2, 8]:
		return clampf(sim.get_fruit_cluster_cm() * 0.01 * BLOSSOM_FRAME_CLUSTERS, 0.06, 0.6)
	return clampf(sim.get_leaf_length_m() * 3.0, 0.12, 0.6)
