class_name BudView
extends MultiMeshInstance3D
## Bourgeons d'hiver (LeafTraits::winter_bud, TreeSim.get_floral_traits()["winter_bud"]) : au bout de chaque pousse
## vivante qui finit par un bourgeon terminal (TreeSim.get_bud_sites), un ovoïde pointu dans l'axe de la pousse ; en
## dessous, des bourgeons latéraux plus petits (`lateral_scale`), `leaves_per_node` par nœud, un nœud tous les
## `internode_m`, les paires successives croisées à angle droit (feuilles opposées décussées). Ils ne se montrent que
## quand l'arbre est sans feuilles (densité de feuillage sous LEAFLESS). Une espèce sans `winter_bud` n'en a pas.
##
## Accroche : main.gd et PlantMount (banc Pl@ntNet, vignettes), une ligne chacun, comme FlowerView ; le nœud lit
## `host.sim` et se reconstruit quand le bois dessiné change (host.wood_mi) ; un bourgeon n'est posé que sur le bois dessiné.

## Densité de feuillage sous laquelle l'arbre est nu (bourgeons visibles).
const LEAFLESS: float = 0.05
## Nœuds latéraux dessinés au plus sous chaque bourgeon terminal (les bourgeons plus bas sont cachés par l'écorce
## âgée ou sont tombés ; choix de rendu).
const LATERAL_NODES: int = 2
## Position du premier nœud latéral sous la pointe, en entre-nœuds : la dernière paire de feuilles de l'année est
## serrée sous le bourgeon terminal [à sourcer].
const FIRST_NODE: float = 0.3
## Inclinaison des bourgeons latéraux sur l'axe de la pousse (deg) [à sourcer].
const LATERAL_TILT_DEG: float = 35.0
## Au-delà de cette distance (m) du centre de la plante, les bourgeons (quelques centimètres) ne sont plus dessinés.
const FAR_M: float = 40.0
## Plus de pointes que cela : on en prend une sur k (arbre très âgé), dans l'ordre du moteur.
const MAX_TIPS: int = 16000
## Largeur d'une cicatrice foliaire, en rayons de la pousse : grande, en bouclier (fer à cheval renversé aux traces
## de faisceaux en « clous ») [à sourcer : largeur mesurée].
const SCAR_WIDTH: float = 2.0
## m : un bourgeon n'est posé que si le bois dessiné a un sommet à moins d'environ une cellule de sa pointe : le
## maillage du bois laisse tomber les axes les plus fins quand son budget de triangles est plein.
const WOOD_CELL: float = 0.01
## Section et anneaux du maillage d'un bourgeon.
const SIDES: int = 8
const RINGS: int = 6

var host: Node
var _key: Array = []
var _look: Dictionary = {}
var _per_node: int = 1
## Bourgeons dessinés (terminaux, latéraux), lu par l'auto-test.
var counts: Vector2i = Vector2i.ZERO
## Pointe de chaque bourgeon terminal dessiné, dans le repère de l'hôte (vue « rameau » du banc, OrganViews).
var tips: PackedVector3Array = PackedVector3Array()
## Direction de la pousse de chaque pointe de `tips`.
var tip_dirs: PackedVector3Array = PackedVector3Array()


## Cicatrices foliaires sous les bourgeons latéraux (là où tombait le pétiole) : enfant de ce nœud.
var _scars: MultiMeshInstance3D


func _init(owner_node: Node = null) -> void:
	host = owner_node
	name = "BudView"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visibility_range_end = FAR_M
	visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_scars = MultiMeshInstance3D.new()
	_scars.name = "Cicatrices"
	_scars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_scars.visibility_range_end = FAR_M
	_scars.multimesh = MultiMesh.new()
	_scars.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	add_child(_scars)


func _sim() -> Object:
	return host.get("sim") if host != null else null


func _process(_delta: float) -> void:
	refresh()


## Reconstruit les instances si l'espèce, l'âge ou le bois ont changé ; cache tout quand l'arbre a des feuilles.
func refresh(force: bool = false) -> void:
	var sim: Object = _sim()
	if sim == null:
		visible = false
		return
	var bare: bool = float(sim.get_leaf_density()) < LEAFLESS
	# The drawn wood itself (built after the simulation, sometimes in the background): the buds follow its mesh.
	var wmi: MeshInstance3D = host.get("wood_mi") as MeshInstance3D
	var wm: int = wmi.mesh.get_instance_id() if wmi != null and wmi.mesh != null else 0
	var key: Array = [sim.get_species(), sim.get_wood_version(), sim.get_age_years(), wm]
	if force or key != _key:
		_key = key
		_build(sim)
	visible = bare and counts.x > 0


func _build(sim: Object) -> void:
	var ft: Dictionary = sim.get_floral_traits()
	_look = ft.get("winter_bud", {})
	_per_node = maxi(1, int(ft.get("leaves_per_node", 1)))
	multimesh.instance_count = 0
	_scars.multimesh.instance_count = 0
	counts = Vector2i.ZERO
	tips = PackedVector3Array()
	tip_dirs = PackedVector3Array()
	if _look.is_empty():
		return
	if multimesh.mesh == null or material_override == null:
		multimesh.mesh = bud_mesh(float(_look["length_m"]), float(_look["width_m"]))
		material_override = bud_material(_look["color"], float(_look["gloss"]))
	var sites: PackedFloat32Array = sim.get_bud_sites()
	var n: int = sites.size() / 8
	var wood: Dictionary = _wood_cells()
	var step: int = maxi(1, ceili(float(n) / MAX_TIPS))
	var internode: float = maxf(float(_look["internode_m"]), 0.005)
	var lat: float = float(_look["lateral_scale"])
	var tilt: float = deg_to_rad(LATERAL_TILT_DEG)
	var xf: Array[Transform3D] = []
	var scar_xf: Array[Transform3D] = []
	var terminals: int = 0
	for i: int in range(0, n, step):
		var o: int = i * 8
		var tip: Vector3 = Vector3(sites[o], sites[o + 1], sites[o + 2])
		var dir: Vector3 = Vector3(sites[o + 3], sites[o + 4], sites[o + 5]).normalized()
		var r: float = sites[o + 6]
		var length: float = sites[o + 7]
		# Axe non dessiné (budget de triangles du bois) : pas de bourgeon dans le vide. Le test se fait un peu sous
		# la pointe, sur la pousse elle-même.
		if not wood.is_empty() and not _near_wood(wood, tip - dir * minf(length * 0.5, 0.02)):
			continue
		var side0: Vector3 = _perpendicular(dir, i)
		xf.append(_frame(tip, dir, side0, 1.0))
		tips.append(tip + dir * float(_look["length_m"]) * 0.4)
		tip_dirs.append(dir)
		terminals += 1
		# Nœuds latéraux : sous la pointe, un tous les `internode`, tant que la pousse est assez longue.
		for k: int in range(1, LATERAL_NODES + 1):
			# Le dernier nœud de la pousse est juste sous le bourgeon terminal (FIRST_NODE de l'entre-nœud), les
			# suivants un entre-nœud plus bas chacun.
			var d: float = internode * (k - 1 + FIRST_NODE)
			if d > length * 0.9:
				break
			var at: Vector3 = tip - dir * d
			var base_angle: float = (k - 1) * PI * 0.5 if _per_node >= 2 else k * deg_to_rad(137.5)
			for j: int in _per_node:
				var a: float = base_angle + TAU * j / _per_node
				var out: Vector3 = side0.rotated(dir, a)
				var axis: Vector3 = (dir * cos(tilt) + out * sin(tilt)).normalized()
				xf.append(_frame(at + out * r * 0.8, axis, out, lat))
				# Cicatrice juste sous le bourgeon, à plat sur l'écorce, face au-dehors ; largeur SCAR_WIDTH rayons.
				var tang: Vector3 = dir.cross(out).normalized()
				var sw: float = r * SCAR_WIDTH
				scar_xf.append(Transform3D(Basis(tang * sw, dir * sw, out * sw), at + out * r * 1.03 - dir * sw * 0.45))
	if _scars.multimesh.mesh == null:
		var q: QuadMesh = QuadMesh.new()
		q.size = Vector2.ONE
		_scars.multimesh.mesh = q
		_scars.material_override = scar_material()
	_scars.multimesh.instance_count = scar_xf.size()
	for i: int in scar_xf.size():
		_scars.multimesh.set_instance_transform(i, scar_xf[i])
	multimesh.instance_count = xf.size()
	for i: int in xf.size():
		multimesh.set_instance_transform(i, xf[i])
	counts = Vector2i(terminals, xf.size() - terminals)


## Cellules de WOOD_CELL m occupées par les sommets du bois dessiné (host.wood_mi) ; {} si le bois n'est pas encore là.
func _wood_cells() -> Dictionary:
	var mi: MeshInstance3D = host.get("wood_mi") as MeshInstance3D
	var cells: Dictionary = {}
	if mi == null or mi.mesh == null:
		return cells
	for sf: int in mi.mesh.get_surface_count():
		var v: PackedVector3Array = mi.mesh.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]
		for q: Vector3 in v:
			cells[Vector3i((q / WOOD_CELL).floor())] = true
	return cells


## Un sommet du bois dessiné dans la cellule de `p` ou une voisine.
static func _near_wood(cells: Dictionary, p: Vector3) -> bool:
	var c: Vector3i = Vector3i((p / WOOD_CELL).floor())
	for dx: int in [-1, 0, 1]:
		for dy: int in [-1, 0, 1]:
			for dz: int in [-1, 0, 1]:
				if cells.has(c + Vector3i(dx, dy, dz)):
					return true
	return false


## Repère d'un bourgeon : base en `p`, axe Y le long de `axis`, échelle `s`.
static func _frame(p: Vector3, axis: Vector3, side: Vector3, s: float) -> Transform3D:
	var y: Vector3 = axis.normalized()
	var x: Vector3 = (side - y * side.dot(y)).normalized()
	if x.length_squared() < 1e-6:
		x = _perpendicular(y, 0)
	var z: Vector3 = x.cross(y)
	return Transform3D(Basis(x * s, y * s, z * s), p)


## Une perpendiculaire à `d`, tournée d'un angle tiré de `i` (les paires de deux pousses voisines ne sont pas alignées).
static func _perpendicular(d: Vector3, i: int) -> Vector3:
	var ref: Vector3 = Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT
	var p: Vector3 = d.cross(ref).normalized()
	return p.rotated(d, float((i * 2654435761) % 6283) * 0.001)


## Rayon du bourgeon à la hauteur relative `t` (0 base, 1 pointe) : le plus large au tiers inférieur, pointu.
static func _profile(t: float, width: float) -> float:
	return width * 0.5 * pow(sin(PI * clampf(t * 0.92 + 0.08, 0.0, 1.0)), 0.7) * (1.0 - 0.35 * t)


## Ovoïde de `length` × `width`, base en 0, pointe en +Y. Normales lisses tirées du profil ; UV : u autour de l'axe
## (0..1, sur l'axe X local), v de la base à la pointe (la texture des écailles, scale_texture).
static func bud_mesh(length: float, width: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dt: float = 0.01
	var pos: Array = []
	var nor: Array = []
	for k: int in RINGS:
		var t: float = float(k) / RINGS
		var rr: float = _profile(t, width)
		var slope: float = (_profile(minf(t + dt, 1.0), width) - _profile(maxf(t - dt, 0.0), width)) / (2.0 * dt * length)
		var rp: Array = []
		var rn: Array = []
		for sd: int in SIDES + 1:
			var a: float = TAU * sd / SIDES
			var radial: Vector3 = Vector3(cos(a), 0.0, sin(a))
			rp.append(radial * rr + Vector3(0.0, t * length, 0.0))
			rn.append((radial + Vector3(0.0, -slope, 0.0)).normalized())
		pos.append(rp)
		nor.append(rn)
	for k: int in RINGS - 1:
		for sd: int in SIDES:
			var quad: Array = [[k, sd], [k + 1, sd + 1], [k + 1, sd], [k, sd], [k, sd + 1], [k + 1, sd + 1]]  # sens horaire vu de dehors (faces avant de Godot)
			for q: Array in quad:
				st.set_normal(nor[q[0]][q[1]])
				st.set_uv(Vector2(float(q[1]) / SIDES, float(q[0]) / RINGS))
				st.add_vertex(pos[q[0]][q[1]])
	# Pointe : un sommet par secteur (pas de triangle dégénéré, dont la normale nulle faisait un reflet bleu).
	var top: Vector3 = Vector3(0.0, length, 0.0)
	for sd: int in SIDES:
		for q: Array in [[RINGS - 1, sd], [RINGS - 1, sd + 1], [-1, sd]]:
			if q[0] < 0:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2((float(sd) + 0.5) / SIDES, 1.0))
				st.add_vertex(top)
			else:
				st.set_normal(nor[q[0]][q[1]])
				st.set_uv(Vector2(float(q[1]) / SIDES, float(q[0]) / RINGS))
				st.add_vertex(pos[q[0]][q[1]])
	return st.commit()


## Texture des écailles (u autour, v de la base à la pointe) : trois paires d'écailles opposées, chaque paire tournée
## d'un quart de tour sur la précédente (décussées), les extérieures plus courtes ; la partie visible d'un point est
## l'écaille la plus extérieure qui le couvre. Bord d'écaille un peu plus clair, l'écaille suivante dans son ombre
## juste au-dessus (stylisation des écailles imbriquées [à sourcer : nombre de paires visibles]).
static func scale_texture() -> ImageTexture:
	var w: int = 64
	var h: int = 128
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGB8)
	var heights: Array[float] = [0.45, 0.75, 1.02]
	for y: int in h:
		var v: float = (float(y) + 0.5) / h
		for x: int in w:
			var a: float = TAU * (float(x) + 0.5) / w
			var shade: float = 0.8
			for k: int in heights.size():
				var phi: float = k * PI * 0.5
				# Distance angulaire au centre de l'écaille la plus proche de la paire (0..PI/2).
				var d: float = absf(wrapf(a - phi + PI * 0.5, 0.0, PI) - PI * 0.5) / (PI * 0.5)
				var edge: float = heights[k] * (1.0 - 0.45 * d * d)
				if v < edge:
					var gap: float = edge - v
					shade = 1.0 if gap < 0.03 else 0.8  # bord clair
					break
				elif k + 1 < heights.size() and v - edge < 0.05:
					shade = 0.45  # ombre du bord de l'écaille au-dessus
					break
			var g: float = clampf(shade * (0.93 + 0.07 * sin(a * 7.0 + v * 30.0)), 0.0, 1.0)
			img.set_pixel(x, y, Color(g, g, g))  # ligne y = v (UV)
	return ImageTexture.create_from_image(img)


## Écailles brun-rouge ; `gloss` 1 = vernies, la résine collante du marronnier : peu rugueuses, sous un vernis net qui
## renvoie le ciel en reflets clairs (un bourgeon mat se lisait comme le bouton velouté d'un Pseudobombax sur
## Pl@ntNet).
static func bud_material(color: Color, gloss: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	var g: float = clampf(gloss, 0.0, 1.0)
	m.albedo_color = color
	m.albedo_texture = scale_texture()
	m.roughness = lerpf(0.85, 0.2, g)
	if g > 0.3:
		m.clearcoat_enabled = true
		m.clearcoat = g
		m.clearcoat_roughness = 0.05
	return m


## Cicatrice foliaire : fer à cheval renversé (ouvert vers le bas) brun clair, sept traces de faisceaux sombres le long
## de l'arc ; le reste transparent (alpha scissor). Repère du quad : x le long du tour du rameau, y vers la pointe.
static func scar_material() -> StandardMaterial3D:
	var n: int = 64
	var img: Image = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c: Vector2 = Vector2(0.5, 0.42)
	for y: int in n:
		for x: int in n:
			var p: Vector2 = Vector2((float(x) + 0.5) / n, 1.0 - (float(y) + 0.5) / n)  # y vers le haut
			var d: Vector2 = p - c
			var rr: float = Vector2(d.x / 0.46, d.y / 0.40).length()
			var col: Color = Color(0, 0, 0, 0)
			# Bouclier plein au-dessus, échancré en bas (le fer à cheval).
			var notch: bool = d.y < 0.0 and absf(d.x) < 0.18 and rr > 0.35
			if rr < 1.0 and not notch:
				col = Color(0.58, 0.47, 0.34, 1.0) if rr > 0.25 else Color(0.50, 0.40, 0.28, 1.0)
				for k: int in 7:
					var a: float = lerpf(-PI * 0.15, PI * 1.15, float(k) / 6.0)
					var dot_p: Vector2 = c + Vector2(cos(a) * 0.46, sin(a) * 0.40) * 0.72
					if p.distance_to(dot_p) < 0.045:
						col = Color(0.22, 0.15, 0.10, 1.0)
			img.set_pixel(x, y, col)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	return m
