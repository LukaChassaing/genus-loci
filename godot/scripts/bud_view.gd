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
const SIDES: int = 10
const RINGS: int = 8
## Irrégularité de forme d'un bourgeon (part du rayon).
const BUMP_SHAPE: float = 0.07
## Textures du bourgeon : largeur (px) ; gouttes de résine ; force du relief de la carte de normales.
const BUD_TEX_W: int = 128
const BUD_RESIN: int = 28
const BUD_RELIEF: float = 14.0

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
		xf.append(_frame(tip - dir * r * 0.5, dir, side0, 1.0))  # coiffe le bout du rameau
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
	return width * 0.5 * pow(sin(PI * clampf(t * 0.8 + 0.2, 0.0, 1.0)), 0.8) * (1.0 - 0.55 * t)


## Ovoïde de `length` × `width`, base en 0, pointe en +Y, rendu un peu irrégulier par un bruit basse fréquence (rayon
## ± BUMP_SHAPE) : un vrai bourgeon n'est pas une surface de révolution. Normales lissées sur la grille, tangentes pour
## la carte de normales ; UV : u autour de l'axe (0..1), v de la base à la pointe (bud_textures).
static func bud_mesh(length: float, width: float) -> ArrayMesh:
	var nz: FastNoiseLite = FastNoiseLite.new()
	nz.seed = 7
	nz.frequency = 1.0
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var row: int = SIDES + 1
	for k: int in RINGS:
		var t: float = float(k) / RINGS
		for sd: int in row:
			var a: float = TAU * sd / SIDES
			var lump: float = 1.0 + BUMP_SHAPE * nz.get_noise_3d(cos(a) * 0.9, sin(a) * 0.9, t * 2.5) * sin(PI * minf(t * 1.2, 1.0))
			var rr: float = _profile(t, width) * lump
			st.set_uv(Vector2(float(sd) / SIDES, t))
			st.add_vertex(Vector3(cos(a) * rr, t * length, sin(a) * rr))
	# Pointe : un sommet par secteur (la texture y garde son u ; pas de triangle dégénéré).
	var tip0: int = RINGS * row
	for sd: int in SIDES:
		st.set_uv(Vector2((float(sd) + 0.5) / SIDES, 1.0))
		st.add_vertex(Vector3(0.0, length, 0.0))
	for k: int in RINGS - 1:
		for sd: int in SIDES:
			var a0: int = k * row + sd
			var b0: int = (k + 1) * row + sd
			# Sens horaire vu de dehors (faces avant de Godot).
			for i: int in [a0, b0 + 1, b0, a0, a0 + 1, b0 + 1]:
				st.add_index(i)
	for sd: int in SIDES:
		var a0: int = (RINGS - 1) * row + sd
		for i: int in [a0, a0 + 1, tip0 + sd]:
			st.add_index(i)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


## Hauteur (0..~1.2), écaille la plus extérieure qui couvre le point et distance à son bord libre, en (u, v) : trois
## paires d'écailles opposées décussées, les extérieures plus courtes, leur bord libre irrégulier ; l'écaille
## extérieure est plus haute que celle qu'elle recouvre, et s'amincit vers son bord (une marche à chaque bord).
static func _scale_at(u: float, v: float, nz: FastNoiseLite) -> Vector3:
	var a: float = TAU * u
	var heights: Array[float] = [0.42, 0.72, 1.04]
	for k: int in heights.size():
		var phi: float = k * PI * 0.5 + 0.2 * k
		var d: float = absf(wrapf(a - phi + PI * 0.5, 0.0, PI) - PI * 0.5) / (PI * 0.5)
		var edge: float = heights[k] * (1.0 - 0.45 * d * d) + 0.025 * nz.get_noise_2d(u * 60.0, float(k) * 17.0)
		if v < edge:
			var gap: float = edge - v
			var h: float = float(heights.size() - 1 - k) * 0.6 - (1.0 - smoothstep(0.0, 0.03, gap)) * 0.35
			return Vector3(h, float(k), gap)
	return Vector3(0.0, float(heights.size()), 0.0)


## Textures du bourgeon [albédo, normales, rugosité] (u autour, v de la base à la pointe ; BUD_TEX_W × 2 px) :
## * écailles imbriquées (_scale_at) : marche et ombre sous chaque bord, bord libre un peu plus clair ;
## * bosselures et grain irréguliers (une surface de révolution lisse se lisait comme une image de synthèse),
##   marbrures de teinte ;
## * gouttes de résine (BUD_RESIN) : bosses luisantes et plus sombres.
## Stylisation des écailles imbriquées et de la résine collante [à sourcer : nombre de paires visibles].
static func bud_textures() -> Array[Texture2D]:
	var w: int = BUD_TEX_W
	var h: int = BUD_TEX_W * 2
	var nz: FastNoiseLite = FastNoiseLite.new()
	nz.seed = 11
	nz.frequency = 1.0
	var hgt: PackedFloat32Array = PackedFloat32Array()
	hgt.resize(w * h)
	var alb: Image = Image.create(w, h, false, Image.FORMAT_RGB8)
	var rough: Image = Image.create(w, h, false, Image.FORMAT_RGB8)
	# Gouttes de résine : centres et rayons tirés du bruit (déterministes).
	var drops: Array = []
	for i: int in BUD_RESIN:
		drops.append(Vector3(fposmod(0.37 * i + 0.13 * sin(i * 3.1), 1.0), 0.15 + 0.75 * fposmod(0.61 * i + 0.07, 1.0),
			0.012 + 0.012 * fposmod(0.43 * i, 1.0)))
	for y: int in h:
		var v: float = (float(y) + 0.5) / h
		for x: int in w:
			var u: float = (float(x) + 0.5) / w
			var a: float = TAU * u
			var c3: Vector3 = Vector3(cos(a) * 1.5, sin(a) * 1.5, v * 3.0)
			var sc: Vector3 = _scale_at(u, v, nz)
			var wr: float = nz.get_noise_3d(c3.x * 9.0, c3.y * 9.0, c3.z * 9.0)  # bosselures irrégulières
			var grain: float = nz.get_noise_3d(c3.x * 25.0, c3.y * 25.0, c3.z * 12.0)
			var mott: float = nz.get_noise_3d(c3.x * 2.0 + 9.0, c3.y * 2.0, c3.z * 1.5)
			var hh: float = sc.x + 0.04 * wr + 0.015 * grain
			var shade: float = 0.82 + 0.12 * mott
			var r_val: float = 0.35 + 0.1 * grain
			# La résine nappe la pointe : plus sombre et plus luisante vers le haut.
			var cap: float = smoothstep(0.7, 1.0, v)
			shade *= 1.0 - 0.35 * cap
			r_val = lerpf(r_val, 0.08, cap)
			if sc.z < 0.014:
				shade *= 0.5  # la résine s'amasse le long du bord libre de l'écaille : un liseré sombre et luisant
				r_val = 0.06
			# Ombre juste au-dessus du bord de l'écaille extérieure (sur l'écaille qu'elle recouvre).
			var above: Vector3 = _scale_at(u, v - 0.03, nz)
			if above.y < sc.y:
				shade *= 0.72
			for dp: Vector3 in drops:
				var du: float = absf(wrapf(u - dp.x, -0.5, 0.5)) * 2.0  # u fait deux fois v en longueur
				var dd: float = Vector2(du, v - dp.y).length() / dp.z
				if dd < 1.0:
					hh += 0.05 * sqrt(1.0 - dd * dd)
					shade *= 0.85
					r_val = 0.08
			hgt[y * w + x] = hh
			shade = clampf(shade, 0.0, 1.0)
			alb.set_pixel(x, y, Color(shade, shade, shade))
			rough.set_pixel(x, y, Color(r_val, r_val, r_val))
	var nrm: Image = Image.create(w, h, false, Image.FORMAT_RGB8)
	for y: int in h:
		for x: int in w:
			var dx: float = hgt[y * w + (x + 1) % w] - hgt[y * w + (x - 1 + w) % w]
			var dy: float = hgt[mini(y + 1, h - 1) * w + x] - hgt[maxi(y - 1, 0) * w + x]
			var n: Vector3 = Vector3(-dx * BUD_RELIEF, dy * BUD_RELIEF, 1.0).normalized()
			nrm.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5))
	alb.generate_mipmaps()
	nrm.generate_mipmaps()
	rough.generate_mipmaps()
	return [ImageTexture.create_from_image(alb), ImageTexture.create_from_image(nrm), ImageTexture.create_from_image(rough)]


## Écailles brun-rouge en relief (bud_textures) ; `gloss` 1 = vernies, la résine collante du marronnier : vernis net
## qui renvoie le ciel en reflets clairs, plus mat entre les gouttes (un bourgeon mat se lisait comme le bouton velouté
## d'un Pseudobombax sur Pl@ntNet ; un bourgeon lisse, comme une image de synthèse).
static func bud_material(color: Color, gloss: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	var g: float = clampf(gloss, 0.0, 1.0)
	var tex: Array[Texture2D] = bud_textures()
	m.albedo_color = color
	m.albedo_texture = tex[0]
	m.normal_enabled = true
	m.normal_texture = tex[1]
	m.normal_scale = 1.0
	m.roughness_texture = tex[2]
	m.roughness = lerpf(1.0, 0.7, g)
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if g > 0.3:
		m.clearcoat_enabled = true
		m.clearcoat = g
		m.clearcoat_roughness = 0.08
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
