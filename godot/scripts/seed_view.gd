class_name SeedView
extends Node3D
## A handful of seeds (or dry fruits sown whole) scattered on a sheet of light paper, as on a seed-collection photo:
## the « graine » view of the Pl@ntNet bench (PlantNetViews). The look comes from TreeSim.get_floral_traits()["seed"]
## (dendro_core::SeedLook): an ellipsoid of the given length, width and thickness, bent like a bean (`bend`), with a
## rounded-polygon section (`angles`), small points at the apex (`beaks`), a network of low ridges (`ridges`, a
## cellular-noise normal map), a glossy or matt coat (`gloss`) and a pale hilum on one face (`hilum`, `hilum_color`;
## the whole seed shares one roughness). Nothing is specific to a species.

## Seeds in the handful: 60 / length in mm, between 3 and 12 (12 seeds of 5 mm, 3 conkers): on a photo, a few
## conkers fill the frame as a dozen small seeds do.
const COUNT_MAX: int = 12
const COUNT_MIN: int = 3
const PAPER: Color = Color(0.62, 0.60, 0.56)
const LAT: int = 24
const LON: int = 36

var _mesh: ArrayMesh
var _material: StandardMaterial3D


## Builds the scattering for `look` (the dictionary above); `k` picks the arrangement. Returns the box of the seeds
## (local coordinates), empty when `look` is empty.
func build(look: Dictionary, k: int) -> AABB:
	for c: Node in get_children():
		c.queue_free()
	if look.is_empty():
		return AABB()
	var l: float = float(look["length_m"])
	_mesh = seed_mesh(look)
	_material = seed_material(look)
	var paper: MeshInstance3D = MeshInstance3D.new()
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(l * 40.0, l * 40.0)
	paper.mesh = pm
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = PAPER
	mat.roughness = 0.95
	paper.material_override = mat
	add_child(paper)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7919 + k
	var placed: Array[Vector2] = []
	var box: AABB = AABB()
	var faces: int = maxi(int(look["angles"]), 2)
	var tries: int = 0
	var count: int = clampi(int(round(0.06 / l)), COUNT_MIN, COUNT_MAX)
	var reach: float = l * 2.4 * sqrt(float(count) / COUNT_MAX)
	while placed.size() < count and tries < 2000:
		tries += 1
		var at: Vector2 = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * maxf(reach, l * 1.1)
		if at.length() > maxf(reach, l * 1.1):
			continue
		var free: bool = true
		for q: Vector2 in placed:
			if q.distance_to(at) < l * 1.05:
				free = false
				break
		if not free:
			continue
		placed.append(at)
		# Lying on one of its faces, turned at random.
		var roll: float = TAU * float(rng.randi_range(0, faces - 1)) / faces + rng.randf_range(-0.15, 0.15)
		var basis: Basis = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, roll)
		var low: float = INF
		for v: Vector3 in _mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			low = minf(low, (basis * v).y)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = _mesh
		mi.material_override = _material
		mi.transform = Transform3D(basis, Vector3(at.x, -low, at.y))
		add_child(mi)
		var b: AABB = mi.transform * _mesh.get_aabb()
		box = b if box.size == Vector3.ZERO else box.merge(b)
	return box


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
