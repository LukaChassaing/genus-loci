class_name SeedView
extends Node3D
## A handful of seeds (or dry fruits sown whole) fallen on the ground, among soil, dry and green grass, as on a photo
## taken under the plant (on Pl@ntNet, seeds are photographed with the fruits, mostly where they fell): the « graine » view of the Pl@ntNet bench (PlantNetViews). The look comes from TreeSim.get_floral_traits()["seed"]
## (dendro_core::SeedLook): an ellipsoid of the given length, width and thickness, bent like a bean (`bend`), with a
## rounded-polygon section (`angles`), small points at the apex (`beaks`), a network of low ridges (`ridges`, a
## cellular-noise normal map), a glossy or matt coat (`gloss`) and a pale hilum on one face (`hilum`, `hilum_color`;
## the whole seed shares one roughness). Nothing is specific to a species.

## Seeds in the handful: 60 / length in mm, between 3 and 12 (12 seeds of 5 mm, 3 conkers): on a photo, a few
## conkers fill the frame as a dozen small seeds do.
const COUNT_MAX: int = 12
const COUNT_MIN: int = 3
## Ground: a noise of bare soil, dry grass and green grass, at its real size (one tile of GROUND_TILE m).
const GROUND_SIZE: float = 2.0
const GROUND_TILE: float = 0.25
const SOIL: Color = Color(0.24, 0.18, 0.13)
const DRY_GRASS: Color = Color(0.46, 0.39, 0.25)
const GRASS: Color = Color(0.28, 0.36, 0.16)
const LAT: int = 24
const LON: int = 36

var _mesh: ArrayMesh
var _material: StandardMaterial3D


## Builds the scattering for `look` (the dictionary above); `k` picks the arrangement. With a `husk`
## (get_floral_traits()["husk"], dendro_core::HuskLook), an open husk lies in the middle with one seed in it, the
## others around. Returns the box of the seeds and husk (local coordinates), empty when `look` is empty.
func build(look: Dictionary, k: int, husk: Dictionary = {}, with_ground: bool = true) -> AABB:
	for c: Node in get_children():
		c.queue_free()
	if look.is_empty():
		return AABB()
	var l: float = float(look["length_m"])
	_mesh = seed_mesh(look)
	_material = seed_material(look)
	if with_ground:
		add_child(ground())  # sans : posée sur le sol de la scène (mode libre)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7919 + k
	var placed: Array[Vector2] = []
	var box: AABB = AABB()
	var faces: int = maxi(int(look["angles"]), 2)
	var tries: int = 0
	var count: int = clampi(int(round(0.06 / l)), COUNT_MIN, COUNT_MAX)
	var reach: float = maxf(l * 2.4 * sqrt(float(count) / COUNT_MAX), l * 1.1)
	var keep_out: float = 0.0
	var lift: float = 0.0
	var husk_seed: Vector2 = Vector2.ZERO
	if not husk.is_empty():
		var hk: MeshInstance3D = MeshInstance3D.new()
		hk.mesh = husk_mesh(husk, rng.randf_range(0.0, HUSK_OPEN_MAX_DEG))
		var hm: StandardMaterial3D = StandardMaterial3D.new()
		hm.vertex_color_use_as_albedo = true
		hm.vertex_color_is_srgb = true
		hm.roughness = 0.9
		hk.material_override = hm
		# Fallen on its side, turned at random, resting on its lowest point.
		var hb: Basis = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, deg_to_rad(rng.randf_range(60.0, 100.0)))
		var hlow: float = INF
		for v: Vector3 in hk.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			hlow = minf(hlow, (hb * v).y)
		hk.transform = Transform3D(hb, Vector3(0.0, -hlow, 0.0))
		add_child(hk)
		box = hk.transform * hk.mesh.get_aabb()
		var r: float = float(husk["diameter_m"]) * 0.5
		keep_out = r * 1.5 + l * 0.6
		reach = maxf(reach, keep_out + l * 1.5)
		# One seed still inside, at the centre of the husk.
		var c: Vector3 = hk.transform * Vector3(0.0, r, 0.0)
		husk_seed = Vector2(c.x, c.z)
		placed.append(husk_seed)
		lift = c.y - float(look["thickness_m"]) * 0.5
	while placed.size() < count and tries < 2000:
		tries += 1
		var at: Vector2 = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * reach
		if at.length() > reach or at.length() < keep_out:
			continue
		var free: bool = true
		for q: Vector2 in placed:
			if q.distance_to(at) < l * 1.05:
				free = false
				break
		if not free:
			continue
		placed.append(at)
		box = _add_seed(at, 0.0, faces, rng, box)
	if lift > 0.0:
		box = _add_seed(husk_seed, lift, faces, rng, box)
	return box


## One seed lying at `at` (ground plane), raised by `lift`, on one of its `faces`, turned at random; returns `box`
## grown by it.
func _add_seed(at: Vector2, lift: float, faces: int, rng: RandomNumberGenerator, box: AABB) -> AABB:
	# Lying on one of its faces, turned at random.
	var roll: float = TAU * float(rng.randi_range(0, faces - 1)) / faces + rng.randf_range(-0.15, 0.15)
	var basis: Basis = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, roll)
	var low: float = INF
	for v: Vector3 in _mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		low = minf(low, (basis * v).y)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _mesh
	mi.material_override = _material
	mi.transform = Transform3D(basis, Vector3(at.x, lift - low, at.y))
	add_child(mi)
	var b: AABB = mi.transform * _mesh.get_aabb()
	box = b if box.size == Vector3.ZERO else box.merge(b)
	return box


## A fallen husk, closed or just split: its `valves` (lunes of a sphere of the given diameter, the stalk end at the
## origin, the centre at y = radius) stay joined at the stalk end and part at the top by `open_deg` (0 to
## HUSK_OPEN_MAX_DEG in build), showing the pale inside and the seed through the slits; spines outside.
const HUSK_OPEN_MAX_DEG: float = 25.0


static func husk_mesh(h: Dictionary, open_deg: float) -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 104729
	var r: float = float(h["diameter_m"]) * 0.5
	var n: int = maxi(int(h["valves"]), 2)
	var wall: float = float(h["wall_m"])
	var out_c: Color = h["color_out"]
	var in_c: Color = h["color_in"]
	var spines: int = int(h.get("spines", 0))
	var sl: float = float(h.get("spine_length_m", 0.0))
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg_a: int = 14
	var seg_p: int = 10
	var base: int = 0
	for v: int in n:
		var gap: float = 0.02
		var p0: float = TAU * v / n + gap
		var p1: float = TAU * (v + 1) / n - gap
		var pm: float = 0.5 * (p0 + p1)
		# Parting: each valve turns outwards about the horizontal axis through the stalk end, across the valve.
		var axis: Vector3 = Vector3(-sin(pm), 0.0, cos(pm))
		var open: Basis = Basis(axis, -deg_to_rad(open_deg))
		for side: int in 2:
			var rad: float = r if side == 0 else r - wall
			var col: Color = out_c if side == 0 else in_c
			for i: int in seg_a + 1:
				var a: float = 0.08 + (PI - 0.25) * float(i) / seg_a
				for j: int in seg_p + 1:
					var ph: float = lerpf(p0, p1, float(j) / seg_p)
					var q: Vector3 = Vector3(sin(a) * cos(ph), -cos(a), sin(a) * sin(ph)) * rad + Vector3(0.0, r, 0.0)
					st.set_color(col)
					st.add_vertex(open * q)
			for i: int in seg_a:
				for j: int in seg_p:
					var a0: int = base + i * (seg_p + 1) + j
					var b0: int = a0 + seg_p + 1
					if side == 1:  # winding: front faces outwards on the outside, inwards on the inside
						st.add_index(a0); st.add_index(b0); st.add_index(a0 + 1)
						st.add_index(a0 + 1); st.add_index(b0); st.add_index(b0 + 1)
					else:
						st.add_index(a0); st.add_index(a0 + 1); st.add_index(b0)
						st.add_index(a0 + 1); st.add_index(b0 + 1); st.add_index(b0)
			base += (seg_a + 1) * (seg_p + 1)
		# Spines: thin four-sided points along the outward normal.
		for s: int in spines / n:
			var a: float = rng.randf_range(0.35, PI - 0.35)
			var ph: float = rng.randf_range(p0 + 0.05, p1 - 0.05)
			var nrm: Vector3 = Vector3(sin(a) * cos(ph), -cos(a), sin(a) * sin(ph))
			var at: Vector3 = nrm * r + Vector3(0.0, r, 0.0)
			var t1: Vector3 = nrm.cross(Vector3.UP if absf(nrm.y) < 0.9 else Vector3.RIGHT).normalized()
			var t2: Vector3 = nrm.cross(t1)
			var w: float = sl * 0.22
			var tip: Vector3 = open * (at + nrm * sl * rng.randf_range(0.7, 1.2))
			var ring: Array[Vector3] = [open * (at + t1 * w), open * (at + t2 * w), open * (at - t1 * w), open * (at - t2 * w)]
			for e: int in 4:
				st.set_color(out_c.darkened(0.15))
				st.add_vertex(ring[e])
				st.add_vertex(ring[(e + 1) % 4])
				st.add_vertex(tip)
				st.add_index(base); st.add_index(base + 1); st.add_index(base + 2)
				base += 3
	st.generate_normals()
	return st.commit()


## The ground the seeds lie on (GROUND_SIZE m square, centred on the origin).
static func ground() -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(GROUND_SIZE, GROUND_SIZE)
	mi.mesh = pm
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.fractal_octaves = 5
	noise.frequency = 0.012
	var ramp: Gradient = Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.35, 0.5, 0.65, 1.0])
	ramp.colors = PackedColorArray([SOIL, SOIL.lerp(DRY_GRASS, 0.5), DRY_GRASS, GRASS.lerp(DRY_GRASS, 0.3), GRASS])
	var alb: NoiseTexture2D = NoiseTexture2D.new()
	alb.width = 512
	alb.height = 512
	alb.seamless = true
	alb.noise = noise
	alb.color_ramp = ramp
	var nrm: NoiseTexture2D = NoiseTexture2D.new()
	nrm.width = 512
	nrm.height = 512
	nrm.seamless = true
	nrm.as_normal_map = true
	nrm.bump_strength = 4.0
	nrm.noise = noise
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_texture = alb
	m.normal_enabled = true
	m.normal_texture = nrm
	m.roughness = 1.0
	var tiles: float = GROUND_SIZE / GROUND_TILE
	m.uv1_scale = Vector3(tiles, tiles, 1.0)
	mi.material_override = m
	return mi


## Body of one seed, its length along x.
static func seed_mesh(look: Dictionary) -> ArrayMesh:
	var l: float = float(look["length_m"])
	var w: float = float(look["width_m"])
	var t: float = float(look["thickness_m"])
	var bend: float = float(look.get("bend", 0.0))
	var n: int = int(look.get("angles", 0))
	var beaks: int = int(look.get("beaks", 0))
	# Hilum: a pale patch on the side, towards the base (the end of -x), covering the share `hilum` of the surface
	# (on a sphere the cap d . c > k covers (1 - k) / 2 of it), with a soft edge.
	var centre: Vector3 = Vector3(-0.6, 0.0, 1.0).normalized()
	var hilum: float = float(look.get("hilum", 0.0))
	var coat: Color = look.get("color", Color(0.45, 0.33, 0.2))
	var scar: Color = look.get("hilum_color", coat)
	var cap: float = 1.0 - 2.0 * hilum
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in LAT + 1:
		var th: float = -PI * 0.5 + PI * float(i) / LAT
		for j: int in LON + 1:
			var ph: float = TAU * float(j) / LON
			# Rounded polygon section: n angles, the radius 1 + 0.22 cos(n phi).
			var k: float = 1.0 + (0.22 * cos(n * ph) if n >= 3 else 0.0)
			var x: float = sin(th) * l * 0.5
			var y: float = cos(th) * cos(ph) * t * 0.5 * k
			var z: float = cos(th) * sin(ph) * w * 0.5 * k
			# Bean: the axis bends, sagitta bend x l / 4.
			var u: float = 2.0 * x / l
			y += bend * l * 0.25 * (1.0 - u * u)
			# Beaks: short points at the apex, evenly spaced around it.
			if beaks > 0:
				var apex: float = smoothstep(0.55, 1.0, sin(th))
				var best: float = 0.0
				for b: int in beaks:
					var c: float = cos(ph - TAU * float(b) / beaks - PI * 0.5)
					best = maxf(best, pow(maxf(c, 0.0), 6.0))
				x += 0.06 * l * apex * best
				var spread: float = 0.15 * apex * best
				y *= 1.0 + spread
				z *= 1.0 + spread
			var dir: Vector3 = Vector3(sin(th), cos(th) * cos(ph), cos(th) * sin(ph))
			var f: float = smoothstep(cap - 0.06, cap + 0.06, dir.dot(centre)) if hilum > 0.0 else 0.0
			st.set_color(coat.lerp(scar, f))
			st.set_uv(Vector2(float(j) / LON * 3.0, float(i) / LAT * 2.0))
			st.add_vertex(Vector3(x, y, z))
	for i: int in LAT:
		for j: int in LON:
			var a: int = i * (LON + 1) + j
			var b: int = a + LON + 1
			st.add_index(a)
			st.add_index(a + 1)
			st.add_index(b)
			st.add_index(a + 1)
			st.add_index(b + 1)
			st.add_index(b)
	st.generate_normals()
	return st.commit()


static func seed_material(look: Dictionary) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true  # the coat colour and the hilum (seed_mesh)
	m.vertex_color_is_srgb = true
	var gloss: float = float(look.get("gloss", 0.0))
	m.roughness = lerpf(0.75, 0.2, gloss)
	m.metallic_specular = lerpf(0.25, 0.6, gloss)
	var ridges: float = float(look.get("ridges", 0.0))
	if ridges > 0.0:
		# Network of low ridges: the cell borders of a cellular noise, as a normal map.
		var noise: FastNoiseLite = FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_CELLULAR
		noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
		noise.frequency = 0.05
		var tex: NoiseTexture2D = NoiseTexture2D.new()
		tex.width = 256
		tex.height = 256
		tex.seamless = true
		tex.as_normal_map = true
		tex.bump_strength = 6.0
		tex.noise = noise
		m.normal_enabled = true
		m.normal_texture = tex
		m.normal_scale = ridges * 3.0
	return m
