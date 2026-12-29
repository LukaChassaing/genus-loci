class_name FlowerView
extends Node3D
## Fleurs placées par l'architecture (arc « fleurs », lot F4 ; docs/fleurs/conception.md §5).
##
## Le cœur exporte des instances (TreeSim.get_flower_instances : position, orientation, stade, taille, couleurs),
## pas des maillages. Ici, une fois par espèce, des gabarits sont construits à partir des traits floraux
## (TreeSim.get_floral_traits) :
## * fleur actinomorphe (Rosa) : `petal_count` pétales en grille 5 × 3 (largeur, échancrure, creux), couronne
##   d'étamines, réceptacle, sépales ;
## * corolle bilabiée (Salvia) : calice, tube, lèvre supérieure en casque (courbure en faucille), lèvre inférieure
##   à `lower_lip_lobes` lobes ;
## * fruits : cynorrhodon (ellipsoïde, couronne de sépales) ou calice persistant des nucules.
## Chaque gabarit est dessiné par une MultiMeshInstance3D ; le shader ouvre la fleur selon son stade (bouton,
## ouverture, flétrissure) et la balance avec le vent (WindSway). Rien n'est reconstruit d'un jour à l'autre : seul
## le tampon d'instances change.
##
## Niveaux de détail : la plage de visibilité de Godot s'applique au nœud entier (toute la plante), pas à chaque
## instance. Près (< NEAR_M) : gabarits complets ; loin : gabarits simplifiés (disque de 6 triangles, octaèdre),
## grossis pour une espèce à cartes selon la distance (_update_far_grow).
## L'imposteur pré-rendu de la conception (LOD1 par SubViewport) n'est pas fait : le banc DENDRO_BENCH ne l'a pas
## demandé (voir docs/fleurs/implementation.md, mesure de performance).
##
## Accroche dans main.gd : une seule ligne dans _build_tree_nodes (`add_child(FlowerView.new(self))`). Le nœud
## lit lui-même `host.sim` (version des fleurs, espèce) et suit `host.flower_mi.visible`.

const NEAR_M: float = 9.0
const NEAR_MARGIN: float = 0.5
## De loin, une fleur d'une espèce à cartes (son bouquet) garde au moins ce diamètre à l'écran, au plus FAR_MAX_GROW
## fois sa taille : sinon un merisier en fleurs vu en entier n'est qu'un semis de points (réglage du rendu, à l'œil).
const FAR_MIN_PX: float = 5.0
const FAR_MAX_GROW: float = 3.5
## Passage progressif : à NEAR_M, une fleur lointaine a la taille et la teinte d'une fleur détaillée ; elle prend
## celles de son bouquet (far_scale, teinte plate plus claire) en s'éloignant jusqu'à FAR_FULL_M. Sans cela, à 9 m le
## pêcher passait d'un coup de fleurs magenta éparses à des touffes roses deux fois plus grosses (réglage à l'œil).
const FAR_FULL_M: float = 24.0
const STRIDE: int = 18
## Floats par instance du tampon MultiMesh : transformation 3D (12) + données personnalisées (4).
const MM_STRIDE: int = 16

var host: Node
var _species: int = -1
var _seed_age: float = -1.0
var _ver: int = -1
var _traits: Dictionary = {}
var far_grow: float = 1.0       # grossissement lointain de l'image courante (lu par l'auto-test)
var far_ramp: float = 1.0       # 0 à NEAR_M (comme les fleurs détaillées), 1 à FAR_FULL_M (aspect bouquet)
var _mat: Dictionary = {}          # "flower", "fruit", "flower_far", "fruit_far" -> ShaderMaterial
var _mmi: Dictionary = {}          # same keys -> MultiMeshInstance3D
## Statistiques pour l'auto-test et le banc.
var counts: Vector2i = Vector2i.ZERO     # flowers, fruits drawn
var builds: int = 0


func _init(owner_node: Node = null) -> void:
	host = owner_node
	name = "FlowerView"


func _ready() -> void:
	for k: String in ["flower", "fruit", "flower_far", "fruit_far"]:
		var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mi.name = k
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mi.multimesh = mm
		var far: bool = k.ends_with("_far")
		# Bascule nette à NEAR_M, avec une hystérésis de NEAR_MARGIN (pas de battement à la limite). Le fondu
		# (VISIBILITY_RANGE_FADE_SELF) laissait un trou : ce shader (ciseaux alpha) ne se dessine pas pendant le
		# fondu, si bien qu'entre 6 et 11 m environ ni les fleurs proches ni les lointaines n'apparaissaient (2026-12-29).
		if far:
			mi.visibility_range_begin = NEAR_M
			mi.visibility_range_begin_margin = NEAR_MARGIN
		else:
			mi.visibility_range_end = NEAR_M
			mi.visibility_range_end_margin = NEAR_MARGIN
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		add_child(mi)
		_mmi[k] = mi


func _sim() -> Object:
	return host.get("sim") if host != null else null


## DENDRO_NO_FLORA=1 : FlowerView désactivée (mesure « avant » du banc DENDRO_BENCH).
var _disabled: bool = OS.get_environment("DENDRO_NO_FLORA") == "1"


func _process(_delta: float) -> void:
	var sim: Object = _sim()
	if sim == null or _disabled:
		visible = false
		return
	var fm: Node3D = host.get("flower_mi") as Node3D
	visible = fm == null or fm.visible
	refresh()
	_update_far_grow()


## De loin, la fleur d'une espèce à cartes (déjà grossie à son bouquet) garde au moins FAR_MIN_PX à l'écran : à 25 m,
## un bouquet de merisier de 6 cm ne couvre que 2 px et l'arbre en fleurs n'est qu'un semis de points.
func _update_far_grow() -> void:
	var m: ShaderMaterial = _mat.get("flower_far")
	if m == null or counts == Vector2i.ZERO:
		return
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	var mi: MultiMeshInstance3D = _mmi["flower_far"]
	var dist: float = cam.global_position.distance_to(mi.global_transform * mi.custom_aabb.get_center())
	far_ramp = smoothstep(NEAR_M, FAR_FULL_M, dist)
	for k: String in ["flower_far", "fruit_far"]:
		(_mat[k] as ShaderMaterial).set_shader_parameter("far_ramp", far_ramp)
	if bool(_traits.get("architectural", true)) or counts.x == 0:
		return
	var px: float = 2.0 * dist * tan(deg_to_rad(cam.fov) * 0.5) / maxf(get_viewport().get_visible_rect().size.y, 1.0)
	var d: float = 0.84 * lerpf(1.0, float(m.get_shader_parameter("far_scale")), far_ramp) * maxf(float(_traits.get("flower_size_cm", 1.0)), 0.1) / 100.0
	far_grow = clampf(FAR_MIN_PX * px / d, 1.0, FAR_MAX_GROW)
	m.set_shader_parameter("far_grow", far_grow)


## Met à jour les instances si l'espèce ou la version des fleurs a changé (appelé chaque image, et par l'auto-test).
func refresh(force: bool = false) -> void:
	var sim: Object = _sim()
	if sim == null:
		return
	var sp: int = sim.get_species()
	if sp != _species:
		_species = sp
		_traits = sim.get_floral_traits()
		_build_templates()
		force = true
	if not _in_3d(_traits):
		if counts != Vector2i.ZERO:
			_clear()
		return
	var v: int = sim.get_flower_version()
	if v == _ver and not force:
		return
	_ver = v
	var t0: int = Time.get_ticks_usec()
	var mm: Array = sim.get_flower_multimesh()
	Prof.add("gd.flora.get_multimesh", t0)
	t0 = Time.get_ticks_usec()
	_fill(mm[0], mm[1], mm[2])
	Prof.add("gd.flora.fill", t0)
	if OS.get_environment("DENDRO_CAM") == "flowers":
		_aim(sim.get_flower_instances())


## Fleurs placées par l'architecture, ou fleurs voyantes et fruits charnus d'une espèce à cartes (pommier, cerisier,
## groseillier : le moteur les répartit sur ses bouquets, TreeSim.get_floral_traits « flowers_3d » / « fruits_3d »).
static func _in_3d(t: Dictionary) -> bool:
	return bool(t.get("architectural", false)) or bool(t.get("flowers_3d", false)) or bool(t.get("fruits_3d", false))


func _clear() -> void:
	for k: String in _mmi:
		(_mmi[k] as MultiMeshInstance3D).multimesh.instance_count = 0
	counts = Vector2i.ZERO


## Instances déjà rangées par le moteur (TreeSim.get_flower_multimesh : repère, stade, couleurs, taille).
func _fill(bf: PackedFloat32Array, bt: PackedFloat32Array, aabb: AABB) -> void:
	var kf: int = bf.size() / MM_STRIDE
	var kt: int = bt.size() / MM_STRIDE
	for k: String in _mmi:
		var mi: MultiMeshInstance3D = _mmi[k]
		var mm: MultiMesh = mi.multimesh
		var is_fruit: bool = k.begins_with("fruit")
		mm.instance_count = 0
		mm.instance_count = kt if is_fruit else kf
		if mm.instance_count > 0:
			mm.buffer = bt if is_fruit else bf
		mi.custom_aabb = aabb
	counts = Vector2i(kf, kt)


## DENDRO_CAM=flowers (captures) : vise une fleur ouverte (ou un fruit s'il n'y en a pas) sur le pourtour, à mi-hauteur
## ; main.gd vise les cartes de fleurs, vides pour ces espèces. DENDRO_CAMDIST règle la distance (0,5 m par défaut).
func _aim(a: PackedFloat32Array) -> void:
	var cam: Object = host.get("cam")
	var sim: Object = _sim()
	if cam == null or sim == null:
		return
	var n: int = a.size() / STRIDE
	var h: float = maxf(float(sim.get_height_m()), 0.1)
	var want_fruit: bool = counts.x == 0
	var best: Vector3 = Vector3.ZERO
	var best_r: float = -1.0
	var face: Vector3 = Vector3.FORWARD
	for i: int in n:
		var o: int = i * STRIDE
		if (a[o] > 0.5) != want_fruit or (not want_fruit and (a[o + 10] < 0.2 or a[o + 10] > 0.7)):
			continue
		var p: Vector3 = Vector3(a[o + 1], a[o + 2], a[o + 3])
		if p.y < 0.3 * h or p.y > 0.85 * h:
			continue
		var r: float = Vector2(p.x, p.z).length()
		if r > best_r:
			best_r = r
			best = p
			face = Vector3(a[o + 4], a[o + 5], a[o + 6])
	if best_r < 0.0:
		return
	cam.set("use_override", true)
	cam.set("override_point", best)
	var d: String = OS.get_environment("DENDRO_CAMDIST")
	cam.set("override_dist", float(d) if d != "" else 0.5)
	cam.call("set_angles", atan2(face.x, face.z), clampf(asin(clampf(face.y, -1.0, 1.0)) * 0.6, -0.2, 0.6))


# ------------------------------------------------------------------ templates

func _build_templates() -> void:
	builds += 1
	var t: Dictionary = _traits.duplicate()
	if not _in_3d(t):
		return
	var zygo: bool = String(t.get("symmetry", "")) == "zygomorphic"
	t["petal_photo"] = not zygo and not _petal_photo(String(t.get("species_id", ""))).is_empty()
	var fkind: int = int(host.get("sim").get_fruit_kind()) if host != null else 0
	var hip: bool = fkind == 6
	if not bool(t.get("architectural", false)) and bool(t.get("showy_corolla", false)) and float(t.get("stamen_display", 0.0)) <= 0.0:
		t["stamen_display"] = 0.6  # corolle voyante d'une espèce à cartes (Rosacées) : sa couronne d'étamines
	var hr: float = _fruit_hr(t)
	var fruit_mesh: ArrayMesh = _hip(t) if hip else (_bunch_fruit() if _is_bunch() else (_calyx_fruit(t) if fkind == 7 else _fleshy(t)))
	var meshes: Dictionary = {
		"flower": _bilabiate(t) if zygo else _actinomorphic(t),
		"fruit": fruit_mesh,
		"flower_far": _far_flower(zygo),
		"fruit_far": _octahedron(hr if fkind == 0 else float(t.get("fruit_elongation", 1.0))),
	}
	var modes: Dictionary = {"flower": 1 if zygo else 0, "fruit": 2, "flower_far": 3, "fruit_far": 2}
	for k: String in meshes:
		var mi: MultiMeshInstance3D = _mmi[k]
		mi.multimesh.instance_count = 0
		mi.multimesh.mesh = meshes[k]
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = _shader()
		m.set_shader_parameter("mode", modes[k])
		m.set_shader_parameter("calyx_color", t.get("calyx_color", Color(0.3, 0.4, 0.2)))
		m.set_shader_parameter("stamen_color", t.get("anther_color", Color(0.96, 0.78, 0.18)))
		m.set_shader_parameter("petal_fade", float(t.get("petal_fade", 0.0)))
		m.set_shader_parameter("petal_n", float(maxi(int(t.get("petal_count", 5)), 3)))
		m.set_shader_parameter("petal_eye", float(t.get("petal_eye", 0.0)))
		var photo: Array = _petal_photo(String(t.get("species_id", "")))
		m.set_shader_parameter("petal_photo_on", 1.0 if not photo.is_empty() and k == "flower" and not zygo else 0.0)
		if not photo.is_empty():
			m.set_shader_parameter("petal_photo", photo[0])
			m.set_shader_parameter("photo_mean", photo[1])
		m.set_shader_parameter("zygo", zygo)
		var ground: Color = (t.get("fruit_color_unripe", Color(0.5, 0.6, 0.25)) as Color).lerp(Color(0.88, 0.80, 0.36), 0.5)
		m.set_shader_parameter("ground_color", ground)
		m.set_shader_parameter("blush", float(t.get("fruit_blush", 0.0)))
		m.set_shader_parameter("ripe_color", t.get("fruit_color_ripe", Color(0.7, 0.2, 0.1)))
		m.set_shader_parameter("lenticels", 1.0 if String(t.get("fruit_core", "")) == "pips" else 0.0)
		m.set_shader_parameter("stalk_color", Color(0.40, 0.30, 0.16))
		# Espèce à cartes, de loin : la fleur grossie à la taille de son bouquet (moins, pour un gros fruit seul).
		var far_k: float = 1.0
		if k.ends_with("_far") and not bool(t.get("architectural", false)):
			# Fleurs en bouquets (flowers_per_node > 1) : chaque fleur du bouquet est une instance ; grossie à la
			# taille du bouquet, un pommier vu de loin était couvert de blanc puis presque nu en approchant.
			if k.begins_with("flower") and float(t.get("flowers_per_node", 1.0)) <= 1.0:
				far_k = clampf(_cluster_ratio(t, false), 1.0, 4.0)
			else:
				far_k = clampf(_cluster_ratio(t, true), 1.3, 3.0)
		m.set_shader_parameter("far_scale", far_k)
		mi.material_override = m
		_mat[k] = m


## Partie du gabarit dans la couleur des sommets : r = 0 pétale / corolle (couleur 1), 0.33 lèvre inférieure ou
## centre (couleur 2), 0.66 calice, 1 étamines ; g = paramètre radial (0 centre, 1 bout du pétale).
## Arc « potager » : les fruits en grappe (raisin, groseilles, framboise vue de près) sont dessinés comme une grappe
## de baies (`produce.shape = Bunch`) au lieu d'un fruit isolé ; unité = une baie.
func _is_bunch() -> bool:
	var sim: Object = host.get("sim") if host != null else null
	return sim != null and String(sim.get_produce_traits().get("shape", "")) == "bunch"


func _bunch_fruit() -> ArrayMesh:
	var pt: Dictionary = host.get("sim").get_produce_traits()
	var berry: float = maxf(float(pt.get("diameter_cm", 1.0)), 0.1)
	var ly: float = clampf(float(pt.get("length_cm", 3.0)) / berry, 1.0, 12.0)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Baies d'une unité (une baie = la taille du fruit instancié) sur un axe conique qui part du point d'attache (+Y,
	# le sens de « facing » d'un fruit pendant) ; le pédoncule en couleur de calice.
	var n: int = clampi(int(ly * 3.0), 6, 40)
	for k: int in n:
		var t: float = (float(k) + 0.5) / float(n)
		var a: float = float(k) * 2.4
		var rr: float = 0.22 * ly * (1.0 - 0.75 * t)
		GardenView._ball(st, Vector3(rr * cos(a), t * ly * 0.9, rr * sin(a)), 0.5, _c(0.0, 0.5))
	st.generate_normals()
	return st.commit()


static func _c(part: float, radial: float) -> Color:
	return Color(part, radial, 0.0, 1.0)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ca: Color, cb: Color, cc: Color, cd: Color) -> void:
	st.set_color(ca); st.add_vertex(a)
	st.set_color(cb); st.add_vertex(b)
	st.set_color(cc); st.add_vertex(c)
	st.set_color(ca); st.add_vertex(a)
	st.set_color(cc); st.add_vertex(c)
	st.set_color(cd); st.add_vertex(d)


static func _finish(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	return st.commit()


## Fleur actinomorphe de diamètre 1, tournée vers +Y. Couleur des sommets : r = pièce (0 pétale, 0,66 calice, 0,75
## style, 1 étamine), g = position le long de la pièce (0 base, 1 bout), b = position en travers du pétale (0..1), que
## le shader lit pour les nervures.
static func _actinomorphic(t: Dictionary) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = maxi(int(t.get("petal_count", 5)), 3)
	var wr: float = float(t.get("petal_width_ratio", 1.0))
	var notch: float = float(t.get("petal_notch", 0.0))
	var cup: float = float(t.get("petal_cup", 0.3))
	var hinge: float = 0.06
	var photo: bool = bool(t.get("petal_photo", false))
	var nu: int = 9
	var nv: int = 7
	for i: int in n:
		# Chaque pétale un peu différent : longueur, angle, ondulation du bord (une corolle parfaitement régulière se
		# lisait comme une fleur en plastique).
		var hs: float = fposmod(sin(float(i) * 78.233 + 1.7) * 43758.5453, 1.0)
		var hs2: float = fposmod(sin(float(i) * 12.9898 + 4.1) * 43758.5453, 1.0)
		var phi: float = TAU * (float(i) + 0.10 * (hs - 0.5)) / float(n)
		var dr: Vector3 = Vector3(cos(phi), 0.0, sin(phi))
		var side: Vector3 = Vector3(-sin(phi), 0.0, cos(phi))
		var length_k: float = 0.94 + 0.12 * hs2
		var half: float = 0.5 * wr * TAU * 0.30 / float(n)
		var grid: Array = []
		for iu: int in nu:
			# Rangs resserrés vers le bout arrondi (sinon un contour polygonal).
			var u: float = pow(float(iu) / float(nu - 1), 0.7)
			var row: Array = []
			# Obovale : onglet étroit, plus large aux deux tiers, bout arrondi.
			var tip: float = maxf(0.0, (u - 0.55) / 0.45)
			var w: float = half * 0.95 * (0.14 + 0.86 * smoothstep(0.0, 0.7, u)) * sqrt(maxf(0.0, 1.0 - tip * tip))
			if photo:
				# Pétale photographié : un rectangle aux proportions de la photo élargies par petal_width_ratio (la photo
				# est prise de biais, raccourcie en largeur), son contour vient de l'alpha.
				w = 0.5 * (0.5 - hinge) * PHOTO_ASPECT * wr
			for iv: int in nv:
				var v: float = float(iv) / float(nv - 1) * 2.0 - 1.0
				var r: float = (hinge + (0.5 - hinge) * u) * length_k
				r -= notch * 0.07 * u * u * (1.0 - absf(v))
				# Bord ondulé vers le bout.
				r += 0.012 * u * u * u * sin(v * 3.3 + hs * 6.0)
				# Bol (le long et en travers), bout un peu relevé, et recouvrement tournant : le bord droit de chaque
				# pétale passe au-dessus du gauche du suivant (préfloraison imbriquée), sans pétales confondus.
				var h: float = cup * 0.22 * u * u + 0.12 * u * v * v * cup + 0.025 * u * v
				h += 0.02 * u * u * sin(v * 2.0 + hs2 * 5.0)
				row.append(dr * r + side * (w * v) + Vector3.UP * h)
			grid.append(row)
		for iu: int in nu - 1:
			for iv: int in nv - 1:
				var u0: float = pow(float(iu) / float(nu - 1), 0.7)
				var u1: float = pow(float(iu + 1) / float(nu - 1), 0.7)
				var v0: float = float(iv) / float(nv - 1)
				var v1: float = float(iv + 1) / float(nv - 1)
				# Alpha : angle de l'axe du pétale (÷ TAU), que le shader lit pour refermer le bouton en boule.
				var ax: float = fposmod(phi, TAU) / TAU
				_quad(st, grid[iu][iv], grid[iu + 1][iv], grid[iu + 1][iv + 1], grid[iu][iv + 1],
					Color(0.0, u0, v0, ax), Color(0.0, u1, v0, ax), Color(0.0, u1, v1, ax), Color(0.0, u0, v1, ax))
	# Réceptacle : coupe vert-jaune au cœur.
	var nr: int = 10
	for k: int in nr:
		var a0: float = TAU * float(k) / float(nr)
		var a1: float = TAU * float(k + 1) / float(nr)
		st.set_color(_c(0.66, 0.0)); st.add_vertex(Vector3(0.0, 0.012, 0.0))
		st.set_color(_c(0.66, 0.4)); st.add_vertex(Vector3(cos(a1), 0.0, sin(a1)) * hinge * 1.15 + Vector3.UP * 0.03)
		st.set_color(_c(0.66, 0.4)); st.add_vertex(Vector3(cos(a0), 0.0, sin(a0)) * hinge * 1.15 + Vector3.UP * 0.03)
	# Pistil : un style par pétale (cinq chez le pommier et le poirier), pâles, dressés au centre.
	for k: int in n:
		var a: float = TAU * (float(k) + 0.5) / float(n)
		var out: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var sd: Vector3 = Vector3(-sin(a), 0.0, cos(a)) * 0.007
		var b0: Vector3 = out * 0.008 + Vector3.UP * 0.015
		var b1: Vector3 = out * 0.022 + Vector3.UP * 0.12
		_quad(st, b0 - sd, b1 - sd, b1 + sd, b0 + sd, _c(0.75, 0.0), _c(0.75, 1.0), _c(0.75, 1.0), _c(0.75, 0.0))
	var show: float = float(t.get("stamen_display", 0.0))
	# anther_size > 0 : anthère en fuseau plein de cette longueur ; sinon deux lames croisées de 0,026 (le rendu
	# jugé au banc pour le poirier et le pêcher : en fuseau, le pêcher perdait son genre sur une vue).
	var asz: float = float(t.get("anther_size", 0.0))
	var splay: float = clampf(float(t.get("stamen_spread", 1.0)), 0.05, 1.5)
	if show > 0.05:
		# Étamines : filet pâle arqué en deux segments, anthère en deux lames croisées au bout.
		var ns: int = int(t.get("stamen_count", 0.0)) if float(t.get("stamen_count", 0.0)) > 0.0 else 20
		for k: int in ns:
			var hk: float = fposmod(sin(float(k) * 91.7 + 0.3) * 43758.5453, 1.0)
			var a: float = TAU * (float(k) + 0.4 * hk) / float(ns)
			var out: Vector3 = Vector3(cos(a), 0.0, sin(a))
			var sd: Vector3 = Vector3(-sin(a), 0.0, cos(a))
			var hk2: float = fposmod(sin(float(k) * 37.1 + 2.9) * 43758.5453, 1.0)
			var len: float = (0.09 + 0.06 * show) * (0.7 + 0.6 * hk)
			var spread: float = (0.5 + 0.7 * hk2) * splay
			var base: Vector3 = out * hinge * (0.75 + 0.3 * hk2) + Vector3.UP * 0.025
			var mid: Vector3 = base + out * len * 0.3 * spread + Vector3.UP * len * 0.6
			var top: Vector3 = base + out * len * 0.8 * spread + Vector3.UP * len * (0.95 - 0.2 * spread)
			var fw: Vector3 = sd * 0.004
			_quad(st, base - fw, mid - fw, mid + fw, base + fw, _c(1.0, 0.0), _c(1.0, 0.3), _c(1.0, 0.3), _c(1.0, 0.0))
			_quad(st, mid - fw, top - fw, top + fw, mid + fw, _c(1.0, 0.3), _c(1.0, 0.45), _c(1.0, 0.45), _c(1.0, 0.3))
			var ax: Vector3 = (top - mid).normalized()
			var nrm: Vector3 = ax.cross(sd).normalized()
			if asz <= 0.0:
				for wv: Vector3 in [sd * 0.013, nrm * 0.013]:
					_quad(st, top - wv - ax * 0.004, top - wv + ax * 0.02, top + wv + ax * 0.02, top + wv - ax * 0.004,
						_c(1.0, 1.0), _c(1.0, 1.0), _c(1.0, 1.0), _c(1.0, 1.0))
				continue
			# Anthère en fuseau plein (6 faces de chaque côté), éclairée comme un volume.
			var ac: Vector3 = top + ax * asz * 0.45
			var ar: float = asz * 0.42
			var ah: float = asz * 0.55
			for q: int in 6:
				var b0: float = TAU * float(q) / 6.0
				var b1: float = TAU * float(q + 1) / 6.0
				var e0: Vector3 = ac + (sd * cos(b0) + nrm * sin(b0)) * ar
				var e1: Vector3 = ac + (sd * cos(b1) + nrm * sin(b1)) * ar
				# Même sens de rotation vu de dehors sur les deux moitiés (normales vers l'extérieur).
				for tri: Array in [[e0, e1, ac + ax * ah], [e1, e0, ac - ax * ah]]:
					for pv: Vector3 in tri:
						st.set_color(_c(1.0, 1.0)); st.add_vertex(pv)
	# Pédicelle : la queue de la fleur, derrière elle (−Y), de la longueur de la fiche rapportée au diamètre de la fleur
	# (2,5 cm pour une fleur de 3,5 cm chez le pommier) ; sans lui un bouquet flottait, détaché du rameau.
	var ped: float = clampf(float(t.get("pedicel_m", 0.0)) / maxf(float(t.get("flower_size_cm", 3.0)) * 0.01, 1e-3), 0.0, 2.0)
	if ped > 0.04:
		var segs: int = 4
		for wv: Vector3 in [Vector3(0.012, 0.0, 0.0), Vector3(0.0, 0.0, 0.012)]:
			for k: int in segs:
				var t0: float = float(k) / float(segs)
				var t1: float = float(k + 1) / float(segs)
				# Un peu arqué.
				var p0: Vector3 = Vector3(0.04 * sin(t0 * PI), -0.02 - ped * t0, 0.0)
				var p1: Vector3 = Vector3(0.04 * sin(t1 * PI), -0.02 - ped * t1, 0.0)
				_quad(st, p0 - wv, p1 - wv, p1 + wv, p0 + wv, _c(0.6, t0), _c(0.6, t1), _c(0.6, t1), _c(0.6, t0))
	# Sépales : réfléchis sous la corolle, entre les pétales, cachés de face par les pétales.
	for i: int in n:
		var phi: float = TAU * (float(i) + 0.5) / float(n)
		var dr: Vector3 = Vector3(cos(phi), 0.0, sin(phi))
		var side: Vector3 = Vector3(-sin(phi), 0.0, cos(phi))
		st.set_color(_c(0.66, 0.0)); st.add_vertex(dr * 0.03 - side * 0.03 - Vector3.UP * 0.02)
		st.set_color(_c(0.66, 0.0)); st.add_vertex(dr * 0.03 + side * 0.03 - Vector3.UP * 0.02)
		st.set_color(_c(0.66, 1.0)); st.add_vertex(dr * 0.17 - Vector3.UP * 0.13)
	return _finish(st)


## Corolle bilabiée de longueur 1 (calice compris), bouche vers +Y, lèvre supérieure vers +Z.
static func _bilabiate(t: Dictionary) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var falc: float = float(t.get("upper_lip_falcate", 0.5))
	var lip_ratio: float = float(t.get("lip_ratio", 1.0))
	var lobes: int = maxi(int(t.get("lower_lip_lobes", 3)), 1)
	var sides: int = 6
	# Calice (cône à 5 dents) puis tube de la corolle.
	var rings: Array = [[0.0, 0.035, 0.66], [0.30, 0.075, 0.66], [0.26, 0.05, 0.0], [0.50, 0.075, 0.0]]
	for seg: int in [0, 2]:
		var y0: float = rings[seg][0]
		var r0: float = rings[seg][1]
		var y1: float = rings[seg + 1][0]
		var r1: float = rings[seg + 1][1]
		var part: float = rings[seg][2]
		for k: int in sides:
			var a0: float = TAU * float(k) / float(sides)
			var a1: float = TAU * float(k + 1) / float(sides)
			var p00: Vector3 = Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var p01: Vector3 = Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var p10: Vector3 = Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var p11: Vector3 = Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			_quad(st, p00, p10, p11, p01, _c(part, 0.0), _c(part, 0.3), _c(part, 0.3), _c(part, 0.0))
	# Dents du calice.
	for k: int in 5:
		var a: float = TAU * float(k) / 5.0 + 0.3
		var c: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var sd: Vector3 = Vector3(-sin(a), 0.0, cos(a)) * 0.03
		st.set_color(_c(0.66, 0.3)); st.add_vertex(c * 0.075 + Vector3.UP * 0.30 - sd)
		st.set_color(_c(0.66, 0.3)); st.add_vertex(c * 0.075 + Vector3.UP * 0.30 + sd)
		st.set_color(_c(0.66, 0.5)); st.add_vertex(c * 0.09 + Vector3.UP * 0.38)
	# Lèvre supérieure : casque arqué au-dessus de la bouche, courbure en faucille.
	var up_len: float = 0.42 * clampf(lip_ratio, 0.6, 1.6) / 1.2
	var nseg: int = 6
	var across: int = 3
	var prev: Array = []
	for i: int in nseg + 1:
		var s: float = float(i) / float(nseg)
		var ang: float = s * (0.6 + 1.4 * falc)      # l'arc se referme vers l'avant (faucille)
		var spine: Vector3 = Vector3(0.0, 0.48, 0.07) + Vector3(0.0, sin(ang), -(1.0 - cos(ang))) * up_len * 0.8 + Vector3(0.0, 0.0, 0.05 * s)
		var halfw: float = 0.085 * (1.0 - 0.55 * s * s)
		var row: Array = []
		for j: int in across:
			var v: float = float(j) / float(across - 1) * 2.0 - 1.0
			# Section en voûte : les bords descendent (casque comprimé latéralement).
			row.append(spine + Vector3(v * halfw, 0.0, -0.06 * v * v * (1.0 - 0.5 * s)))
		if i > 0:
			for j: int in across - 1:
				_quad(st, prev[j], row[j], row[j + 1], prev[j + 1], _c(0.0, s - 1.0 / nseg), _c(0.0, s), _c(0.0, s), _c(0.0, s - 1.0 / nseg))
		prev = row
	# Lèvre inférieure : plaque inclinée vers le bas, en lobes (le central plus grand).
	var low_len: float = 0.36
	var nl: int = 4
	var nw: int = 2 * lobes + 1
	var grid: Array = []
	for i: int in nl + 1:
		var s: float = float(i) / float(nl)
		var row: Array = []
		for j: int in nw:
			var v: float = float(j) / float(nw - 1) * 2.0 - 1.0
			var lobe: float = 1.0 - 0.35 * absf(sin(PI * (v + 1.0) * 0.5 * float(lobes)))
			var reach: float = low_len * s * (0.75 + 0.25 * lobe) * (1.15 if absf(v) < 0.34 else 0.85)
			var width: float = 0.07 + 0.16 * s
			var droop: float = 0.55 + 0.35 * s
			row.append(Vector3(v * width, 0.48 + reach * cos(droop) * 0.6, -0.07 - reach * sin(droop)))
		grid.append(row)
	for i: int in nl:
		for j: int in nw - 1:
			var s0: float = float(i) / float(nl)
			var s1: float = float(i + 1) / float(nl)
			_quad(st, grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1], _c(0.33, s0), _c(0.33, s1), _c(0.33, s1), _c(0.33, s0))
	# Style saillant sous la pointe du casque.
	var tip: Vector3 = prev[1] as Vector3
	st.set_color(_c(0.0, 1.0)); st.add_vertex(tip + Vector3(-0.008, 0.0, 0.0))
	st.set_color(_c(0.0, 1.0)); st.add_vertex(tip + Vector3(0.008, 0.0, 0.0))
	st.set_color(_c(0.0, 1.0)); st.add_vertex(tip + Vector3(0.0, -0.04, -0.10))
	return _finish(st)


## Cynorrhodon de diamètre 1 et de longueur `fruit_elongation`, pendant le long de +Y depuis le pédicelle.
static func _hip(t: Dictionary) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var el: float = clampf(float(t.get("fruit_elongation", 1.0)), 0.6, 3.0)
	var nlat: int = 7
	var nlon: int = 9
	var pts: Array = []
	for i: int in nlat + 1:
		var th: float = PI * float(i) / float(nlat)
		var row: Array = []
		# Ovale un peu plus large vers le bout (forme de bouteille quand allongé).
		var bulge: float = 1.0 + 0.12 * (el - 1.0) * sin(th - 0.4)
		for j: int in nlon:
			var ph: float = TAU * float(j) / float(nlon)
			var r: float = 0.5 * sin(th) * bulge
			row.append(Vector3(cos(ph) * r, el * 0.5 * (1.0 - cos(th)), sin(ph) * r))
		pts.append(row)
	for i: int in nlat:
		for j: int in nlon:
			var j1: int = (j + 1) % nlon
			_quad(st, pts[i][j], pts[i + 1][j], pts[i + 1][j1], pts[i][j1], _c(0.0, 0.0), _c(0.0, 0.0), _c(0.0, 0.0), _c(0.0, 0.0))
	# Couronne de sépales au bout (dressés si sepals_on_fruit = 1, sinon de petits moignons sombres).
	var sep: float = float(t.get("sepals_on_fruit", 0.0))
	var top: Vector3 = Vector3(0.0, el, 0.0)
	for k: int in 5:
		var a: float = TAU * float(k) / 5.0
		var c: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var sd: Vector3 = Vector3(-sin(a), 0.0, cos(a)) * 0.07
		var length: float = 0.12 + 0.45 * sep
		st.set_color(_c(0.33, 0.0)); st.add_vertex(top - Vector3.UP * 0.03 + c * 0.06 - sd)
		st.set_color(_c(0.33, 0.0)); st.add_vertex(top - Vector3.UP * 0.03 + c * 0.06 + sd)
		st.set_color(_c(0.33, 1.0)); st.add_vertex(top + Vector3.UP * length * 0.8 + c * (0.12 + 0.25 * (1.0 - sep)))
	# Pédicelle.
	for k: int in 3:
		var a0: float = TAU * float(k) / 3.0
		var a1: float = TAU * float(k + 1) / 3.0
		var p0: Vector3 = Vector3(cos(a0), 0.0, sin(a0)) * 0.05
		var p1: Vector3 = Vector3(cos(a1), 0.0, sin(a1)) * 0.05
		_quad(st, p0 - Vector3.UP * 0.9, p0, p1, p1 - Vector3.UP * 0.9, _c(0.66, 0.0), _c(0.66, 0.0), _c(0.66, 0.0), _c(0.66, 0.0))
	return _finish(st)


## Bouquet sur fleur (ou grappe de fruits sur fruit) d'une espèce à cartes, d'après le moteur.
static func _cluster_ratio(t: Dictionary, fruit: bool) -> float:
	var one: float = maxf(float(t.get("fruit_size_cm" if fruit else "flower_size_cm", 1.0)), 0.1)
	var cluster: float = float(t.get("fruit_cluster_cm" if fruit else "flower_cluster_cm", one))
	return cluster / one


## Hauteur sur diamètre d'un fruit charnu (génome : fruit_height_ratio, sinon fruit_elongation).
static func _fruit_hr(t: Dictionary) -> float:
	var hr: float = float(t.get("fruit_height_ratio", 0.0))
	return hr if hr > 0.0 else clampf(float(t.get("fruit_elongation", 1.0)), 0.6, 2.4)


## Fruit charnu de diamètre 1, pendu sous son pédoncule le long de +Y (l'attache à l'origine) : corps de révolution
## de hauteur `fruit_height_ratio`, col de poire (`fruit_neck`), creux du pédoncule (marqué pour un fruit à pépins,
## léger pour un fruit à noyau), cuvette de l'œil et ses sépales séchés (pépins). Couleurs des sommets : r = partie
## (0 peau, 0.33 œil, 0.85 pédoncule), g = latitude (0 pédoncule .. 1 œil), b = longitude / 2π (joue et stries).
static func _fleshy(t: Dictionary) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hr: float = _fruit_hr(t)
	var neck: float = clampf(float(t.get("fruit_neck", 0.0)), 0.0, 1.0)
	var core: String = String(t.get("fruit_core", ""))
	var dip: float = 0.16 if core == "pips" else (0.07 if core == "stone" else 0.02)
	var eye: float = 0.07 if core == "pips" else 0.0
	var fruit_m: float = maxf(float(t.get("fruit_size_cm", 2.0)) * 0.01, 0.002)
	var stalk: float = clampf(float(t.get("pedicel_m", 0.01)) / fruit_m, 0.25, 3.0)
	var top: float = stalk  # haut du fruit (épaule), sous le pédoncule
	var nlat: int = 14
	var nlon: int = 18
	var rings: Array = []
	for i: int in nlat + 1:
		var tt: float = float(i) / float(nlat)
		var th: float = PI * tt
		var y: float = -cos(th)  # -1 épaule (pédoncule) .. 1 œil
		var r: float = 0.5 * sin(th)
		if y < 0.0:
			r *= 1.0 - neck * 0.55 * pow(-y, 1.4)
		else:
			r *= 1.0 + neck * 0.10 * y
		var yy: float = top + hr * 0.5 * (1.0 + y)
		if tt < 0.16:
			yy += dip * hr * pow(1.0 - tt / 0.16, 2.0)  # le creux du pédoncule
		if tt > 0.86:
			yy -= eye * hr * pow((tt - 0.86) / 0.14, 2.0)  # la cuvette de l'œil
		var row: Array = []
		for j: int in nlon + 1:
			var ph: float = TAU * float(j) / float(nlon)
			row.append(Vector3(cos(ph) * r, yy, sin(ph) * r))
		rings.append(row)
	for i: int in nlat:
		for j: int in nlon:
			var t0: float = float(i) / float(nlat)
			var t1: float = float(i + 1) / float(nlat)
			var l0: float = float(j) / float(nlon)
			var l1: float = float(j + 1) / float(nlon)
			_quad(st, rings[i][j], rings[i + 1][j], rings[i + 1][j + 1], rings[i][j + 1],
				Color(0.0, t0, l0), Color(0.0, t1, l0), Color(0.0, t1, l1), Color(0.0, t0, l1))
	# Pédoncule : tige fine un peu arquée, de l'attache au fond du creux.
	var sr: float = 0.035 if stalk < 0.8 else 0.025
	var bottom_y: float = top + dip * hr * 0.9
	var sides: int = 4
	var segs: Array = [Vector3(0.0, 0.0, 0.0), Vector3(0.03, bottom_y * 0.5, 0.0), Vector3(0.0, bottom_y, 0.0)]
	for k: int in 2:
		for q: int in sides:
			var a0: float = TAU * float(q) / float(sides)
			var a1: float = TAU * float(q + 1) / float(sides)
			var o0: Vector3 = Vector3(cos(a0), 0.0, sin(a0)) * sr
			var o1: Vector3 = Vector3(cos(a1), 0.0, sin(a1)) * sr
			var c: Color = Color(0.85, 0.0, 0.0)
			_quad(st, segs[k] + o0, segs[k + 1] + o0, segs[k + 1] + o1, segs[k] + o1, c, c, c, c)
	# Œil : cinq sépales séchés au fond de la cuvette.
	if core == "pips":
		var ey: float = top + hr - eye * hr
		for k: int in 5:
			var a: float = TAU * float(k) / 5.0
			var d: Vector3 = Vector3(cos(a), 0.0, sin(a))
			var sd: Vector3 = Vector3(-sin(a), 0.0, cos(a)) * 0.025
			st.set_color(Color(0.33, 1.0, 0.0)); st.add_vertex(Vector3(0.0, ey, 0.0) - sd)
			st.set_color(Color(0.33, 1.0, 0.0)); st.add_vertex(Vector3(0.0, ey, 0.0) + sd)
			st.set_color(Color(0.33, 1.0, 0.0)); st.add_vertex(Vector3(0.0, ey + 0.01, 0.0) + d * 0.09)
	return _finish(st)


## Calice persistant (tétrakène des Lamiacées) : cloche à 5 dents, diamètre 1 au bord ; la couleur 2 de l'instance.
static func _calyx_fruit(t: Dictionary) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var el: float = clampf(float(t.get("fruit_elongation", 1.5)), 0.8, 3.0)
	var sides: int = 6
	for k: int in sides:
		var a0: float = TAU * float(k) / float(sides)
		var a1: float = TAU * float(k + 1) / float(sides)
		var p00: Vector3 = Vector3(cos(a0), 0.0, sin(a0)) * 0.15
		var p01: Vector3 = Vector3(cos(a1), 0.0, sin(a1)) * 0.15
		var p10: Vector3 = Vector3(cos(a0), 0.0, sin(a0)) * 0.42 + Vector3.UP * el * 0.8
		var p11: Vector3 = Vector3(cos(a1), 0.0, sin(a1)) * 0.42 + Vector3.UP * el * 0.8
		_quad(st, p00, p10, p11, p01, _c(0.33, 0.0), _c(0.33, 0.8), _c(0.33, 0.8), _c(0.33, 0.0))
	for k: int in 5:
		var a: float = TAU * float(k) / 5.0
		var c: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var sd: Vector3 = Vector3(-sin(a), 0.0, cos(a)) * 0.12
		st.set_color(_c(0.33, 0.8)); st.add_vertex(c * 0.42 + Vector3.UP * el * 0.8 - sd)
		st.set_color(_c(0.33, 0.8)); st.add_vertex(c * 0.42 + Vector3.UP * el * 0.8 + sd)
		st.set_color(_c(0.33, 1.0)); st.add_vertex(c * 0.5 + Vector3.UP * el)
	return _finish(st)


## Loin : trois disques de 6 triangles croisés (lisibles sous tous les angles, 18 triangles), ou deux quads croisés
## pour une corolle bilabiée.
static func _far_flower(zygo: bool) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if zygo:
		_quad(st, Vector3(-0.15, 0.2, 0.0), Vector3(-0.2, 0.8, 0.0), Vector3(0.2, 0.8, 0.0), Vector3(0.15, 0.2, 0.0), _c(0.0, 0.0), _c(0.0, 1.0), _c(0.0, 1.0), _c(0.0, 0.0))
		_quad(st, Vector3(0.0, 0.2, -0.2), Vector3(0.0, 0.8, -0.25), Vector3(0.0, 0.8, 0.2), Vector3(0.0, 0.2, 0.15), _c(0.33, 0.0), _c(0.33, 1.0), _c(0.33, 1.0), _c(0.33, 0.0))
	else:
		var frames: Array = [[Vector3.RIGHT, Vector3.BACK], [Vector3.RIGHT, Vector3.UP], [Vector3.UP, Vector3.BACK]]
		for fr: Array in frames:
			var u: Vector3 = fr[0]
			var w: Vector3 = fr[1]
			for k: int in 6:
				var a0: float = TAU * float(k) / 6.0
				var a1: float = TAU * float(k + 1) / 6.0
				st.set_color(_c(0.33, 0.0)); st.add_vertex(Vector3.ZERO)
				st.set_color(_c(0.0, 1.0)); st.add_vertex((u * cos(a1) + w * sin(a1)) * 0.42)
				st.set_color(_c(0.0, 1.0)); st.add_vertex((u * cos(a0) + w * sin(a0)) * 0.42)
	return _finish(st)


static func _octahedron(el: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var e: float = clampf(el, 0.6, 3.0)
	var top: Vector3 = Vector3(0.0, e, 0.0)
	var bot: Vector3 = Vector3.ZERO
	var m: Array[Vector3] = [Vector3(0.5, e * 0.5, 0.0), Vector3(0.0, e * 0.5, 0.5), Vector3(-0.5, e * 0.5, 0.0), Vector3(0.0, e * 0.5, -0.5)]
	for k: int in 4:
		var a: Vector3 = m[k]
		var b: Vector3 = m[(k + 1) % 4]
		for tri: Array in [[top, b, a], [bot, a, b]]:
			for p: Vector3 in tri:
				st.set_color(_c(0.0, 0.0)); st.add_vertex(p)
	return _finish(st)


static var _shader_cache: Shader = null


## Largeur sur longueur des pétales photographiés (le cadre de la découpe, scripts/petale_photo.py).
const PHOTO_ASPECT: float = 220.0 / 323.0
static var _photos: Dictionary = {}


## Pétale photographié de l'espèce (godot/art/fleurs/petales/<id>.webp, chargé sans import) : [texture, couleur moyenne
## linéaire des pixels opaques] ; [] si absent.
static func _petal_photo(id: String) -> Array:
	return _photo("petales", id)


static func _photo(kind: String, id: String) -> Array:
	if id == "":
		return []
	var key: String = kind + "/" + id
	if _photos.has(key):
		return _photos[key]
	var path: String = ProjectSettings.globalize_path("res://art/fleurs").path_join(kind).path_join(id + ".webp")
	var out: Array = []
	if FileAccess.file_exists(path):
		var img: Image = Image.load_from_file(path)
		if img != null and not img.is_empty():
			var sum: Vector3 = Vector3.ZERO
			var n: int = 0
			for y: int in range(0, img.get_height(), 4):
				for x: int in range(0, img.get_width(), 4):
					var c: Color = img.get_pixel(x, y)
					if c.a > 0.5:
						var l: Color = c.srgb_to_linear()
						sum += Vector3(l.r, l.g, l.b)
						n += 1
			img.generate_mipmaps()
			var mean: Vector3 = sum / float(maxi(n, 1))
			out = [ImageTexture.create_from_image(img), mean]
	_photos[key] = out
	return out


static func _shader() -> Shader:
	if _shader_cache != null:
		return _shader_cache
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;
uniform int mode = 0;            // 0 rose (actinomorphe), 1 sauge (bilabiée), 2 fruit, 3 fleur lointaine
uniform bool zygo = false;
uniform vec3 calyx_color : source_color = vec3(0.3, 0.4, 0.2);
uniform vec3 stamen_color : source_color = vec3(0.96, 0.78, 0.18);
uniform float petal_fade = 0.0;
uniform float petal_n = 5.0;
uniform float petal_eye = 0.0;  // part du pétale, depuis la base, dans la couleur 2 (l'œil pâle d'un églantier)
// Pétale photographié (godot/art/fleurs/petales/<id>.webp) : redressé base -> pointe, contour en alpha ; teinté par la
// couleur de la fiche rapportée à sa couleur moyenne (photo_mean, linéaire).
uniform float petal_photo_on = 0.0;
uniform sampler2D petal_photo : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 photo_mean = vec3(0.8);
uniform vec3 ground_color : source_color = vec3(0.7, 0.72, 0.3);
uniform vec3 stalk_color : source_color = vec3(0.40, 0.30, 0.16);
uniform vec3 ripe_color : source_color = vec3(0.7, 0.2, 0.1);
uniform float blush = 0.0;
uniform float far_scale = 1.0;   // de loin, une fleur (un fruit) d'une espèce à cartes figure tout son bouquet
uniform float far_ramp = 1.0;    // 0 près de la bascule (taille et teinte des fleurs détaillées), 1 au loin
uniform float far_grow = 1.0;    // de loin, grossissement pour que le bouquet ne se réduise pas à un point (FlowerView)
uniform float lenticels = 0.0;   // points clairs d'un fruit à pépins
varying vec3 c1;
varying float lon;
varying float turn;
varying vec3 lp;
varying float rip;
varying vec3 c2;
varying float part;
varying float radial;
varying float wilt;
varying float across;
varying float stage_v;
""" + WindSway.GLSL + """
vec3 unpack(float p) {
	float r = mod(p, 256.0);
	float g = mod(floor(p / 256.0), 256.0);
	float b = floor(p / 65536.0);
	// Les couleurs des fiches sont en sRGB ; ALBEDO attend du linéaire (comme un uniform source_color). Sans
	// conversion, un rouge sombre (0,8 ; 0,18 ; 0,26) s'affichait saumon et un rose vif presque blanc.
	vec3 s = vec3(r, g, b) / 255.0;
	return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(0.04045, s));
}
void vertex() {
	float stage = INSTANCE_CUSTOM.x;
	c1 = unpack(INSTANCE_CUSTOM.y);
	c2 = unpack(INSTANCE_CUSTOM.z);
	part = COLOR.r;
	radial = COLOR.g;
	lon = COLOR.b * 6.2831853;
	across = COLOR.b;
	stage_v = stage;
	turn = fract(sin(float(INSTANCE_ID) * 12.9898) * 43758.5453) * 6.2831853;
	lp = VERTEX;
	rip = clamp(stage - 1.0, 0.0, 1.0);
	vec3 v = VERTEX;
	wilt = 0.0;
	if (mode == 0 || mode == 1 || mode == 3) {
		// Bouton (stade -1..0) qui gonfle, ouverture (0..0,15), fleur ouverte, flétrissure (0,8..1).
		float o = smoothstep(0.0, 0.15, stage);
		wilt = smoothstep(0.8, 1.0, stage);
		// Le bouton grossit jusqu'à ~0,75 du diamètre de la fleur avant de s'ouvrir (le « ballon » rose du pommier,
		// ~1 cm pour une fleur de 3,5 cm ; à 0,45 il ne se lisait pas).
		float sc = stage < 0.0 ? mix(0.3, 0.75, stage + 1.0) : mix(0.75, 1.0, o);
		if (mode == 0 && part < 0.2) {
			// Pétale : s'ouvre autour de sa charnière, puis retombe. Fermé, il s'enroule sur un arc (rayon 0,175,
			// départ à 0,5 rad) : les pétales se rejoignent au sommet en boule, chacun sur son secteur.
			float r = length(v.xz);
			float hinge = 0.06;
			if (r > hinge) {
				float dr = r - hinge;
				float th = (1.0 - o) * 1.35 - wilt * 0.5;
				float nr = hinge + dr * cos(th);
				vec3 vo = v;
				vo.y += dr * sin(th);
				vo.xz *= nr / r;
				float a = COLOR.a * 6.2831853;
				vec2 d = vec2(cos(a), sin(a));
				float along = max(dot(v.xz, d) - hinge, 0.0);
				float R = 0.175;
				float t0 = 0.5;
				float rc = hinge + R * (sin(t0 + along / R) - sin(t0));
				float yc = v.y + R * (cos(t0) - cos(t0 + along / R));
				float az = a + (COLOR.b * 2.0 - 1.0) * 3.14159265 / petal_n * 1.3;
				vec3 vc = vec3(cos(az) * rc, yc, sin(az) * rc);
				v = mix(vc, vo, smoothstep(0.0, 1.0, o));
			}
		} else if (mode == 0 && (part > 0.9 || (part > 0.7 && part < 0.8))) {
			v *= o;
		} else if (mode == 1 && part < 0.5) {
			// Corolle bilabiée : elle s'allonge hors du calice ; la lèvre inférieure s'abaisse en s'ouvrant.
			if (v.y > 0.26) {
				v.y = 0.26 + (v.y - 0.26) * mix(0.35, 1.0, o);
			}
			if (part > 0.2) {
				float a = (1.0 - o) * 0.9 + wilt * 0.3;
				vec2 hz = vec2(v.y - 0.48, v.z + 0.07);
				float ca = cos(a);
				float sa = sin(a);
				vec2 rz = vec2(hz.x * ca + hz.y * sa, -hz.x * sa + hz.y * ca);
				v.y = 0.48 + rz.x;
				v.z = rz.y - 0.07;
			}
		}
		// Le pédicelle garde sa longueur (il relie la fleur, bouton compris, au dard) ; le reste grandit avec le bouton.
		if (!(mode == 0 && part > 0.55 && part < 0.63)) {
			v *= sc;
		}
	} else if (mode == 2) {
		// Fruit : il grossit (stade 0..1) puis mûrit (1..2).
		v *= mix(0.3, 1.0, clamp(stage, 0.0, 1.0));
	}
	v *= mix(1.0, far_scale, far_ramp);
	// Le grossissement « 5 px au moins » aussi entre progressivement : à 9,6 m il multipliait déjà chaque fleur par 3,5.
	v *= mix(1.0, far_grow, far_ramp);
	vec3 o3 = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 off = wind_sway(o3) - o3;
	VERTEX = v + inverse(mat3(MODEL_MATRIX)) * off;
}
void fragment() {
	vec3 col;
	float alpha = 1.0;
	if (mode == 2) {
		if (part < 0.2) {
			col = c1;
			if (blush > 0.0) {
				// Joue du côté tourné vers le soleil (au hasard d'un fruit à l'autre) et stries le long des méridiens.
				float side = 0.5 + 0.5 * cos(lon - turn);
				float streak = sin(lon * 23.0 + sin(lon * 5.0 + turn) * 2.5) * 0.5 + 0.5;
				float m = smoothstep(1.0 - blush - 0.15, 1.0 - blush + 0.30, side + 0.22 * (streak - 0.5));
				// Le fond jaunit en mûrissant ; la joue prend la couleur mûre franche (pas le brun d'un mélange vert-rouge).
				vec3 ground = mix(c1, ground_color, 0.4 + 0.5 * rip);
				col = mix(ground, ripe_color, m * smoothstep(0.05, 0.8, rip));
			}
			// Creux du pédoncule et cuvette de l'œil, plus sombres.
			col *= 1.0 - 0.35 * smoothstep(0.14, 0.0, radial) - 0.25 * smoothstep(0.88, 1.0, radial);
			if (lenticels > 0.5) {
				// Un point par cellule, à une place tirée au hasard : petits points ronds.
				vec3 q = lp * 70.0;
				vec3 cell = floor(q);
				vec3 at = fract(sin(vec3(dot(cell, vec3(12.9898, 78.233, 37.719)), dot(cell, vec3(39.35, 11.13, 83.17)), dot(cell, vec3(73.1, 52.9, 19.7)))) * 43758.5453);
				float d = length(fract(q) - at);
				col = mix(col, mix(ground_color, vec3(0.95, 0.90, 0.70), 0.6), (1.0 - smoothstep(0.10, 0.16, d)) * step(0.45, at.x) * 0.7);
			}
		} else if (part < 0.5) {
			col = c2 * 0.45;
		} else if (part > 0.8) {
			col = stalk_color;
		} else {
			col = calyx_color;
		}
		// Peau cireuse, pas vernie : un lustre doux, rompu par un fin marbré (une peau parfaite se lisait en plastique,
		// la pomme orange et luisante du banc Pl@ntNet).
		float mott = fract(sin(dot(floor(lp * 40.0), vec3(12.9898, 78.233, 37.719))) * 43758.5453);
		col *= 0.95 + 0.08 * mott;
		ROUGHNESS = part < 0.2 ? 0.55 : 0.8;
		SPECULAR = part < 0.2 ? 0.35 : 0.2;
	} else {
		float lit = 0.35;
		if (part < 0.2 && !zygo && mode == 0) {
			// Pétale : cœur de la couleur 2 resserré à la base, onglet plus vert et à l'ombre, nervures rayonnantes
			// qui s'effacent vers le bout, fin grain, revers teinté de la couleur 2 ; plus translucide vers le bord.
			float u = radial;
			float v = across * 2.0 - 1.0;
			// Cœur vert-jaune (l'onglet), la couleur 2 seulement en liseré à la base.
			col = mix(c2, c1, smoothstep(0.02 + 0.6 * petal_eye, 0.12 + 1.1 * petal_eye, u));
			col = mix(col, c1 * vec3(0.80, 0.92, 0.55), smoothstep(0.14, 0.0, u));
			float fan = v * (0.45 + 0.55 * u);
			float veins = 0.0;
			for (int k = -3; k <= 3; k++) {
				float d = abs(fan - float(k) * 0.14 * (0.4 + 0.6 * u));
				veins += 1.0 - smoothstep(0.0, 0.018 + 0.01 * u, d);
			}
			veins = clamp(veins, 0.0, 1.0) * (1.0 - 0.45 * smoothstep(0.4, 1.0, u));
			col *= 1.0 - 0.09 * veins;
			// Modelé : le pétale creusé se voile vers ses bords ; les nervures en léger relief.
			col *= 0.86 + 0.14 * (1.0 - v * v);
			NORMAL = normalize(NORMAL + TANGENT * v * 0.25 * (1.0 - veins * 0.5));
			float grain = fract(sin(dot(floor(vec2(u * 60.0, v * 25.0)), vec2(12.9898, 78.233))) * 43758.5453);
			col *= 0.975 + 0.04 * grain;
			col *= 0.72 + 0.28 * smoothstep(0.0, 0.3, u);
			if (petal_photo_on > 0.5) {
				// La photo porte nervures, plis, transparence et liseré rose ; l'onglet reste celui du shader.
				vec4 ph = texture(petal_photo, vec2(across, 1.0 - u));
				vec3 pc = ph.rgb * (c1 / max(photo_mean, vec3(0.05)));
				col = mix(col, pc, smoothstep(0.06, 0.16, u));
				alpha = ph.a;
			}
			if (!FRONT_FACING) {
				col = mix(col, c2, 0.45);
			}
			// Corolle qui pâlit (petal_fade) : ouverte dans la couleur 2, surtout vers le bout et les bords des
			// pétales, elle passe à la couleur 1 en vieillissant ; une touche reste au bord.
			if (petal_fade > 0.0 && petal_photo_on < 0.5) {
				float young = 1.0 - smoothstep(0.05, 0.6, stage_v);
				float edge = smoothstep(0.35, 1.0, u) * (0.6 + 0.4 * v * v);
				col = mix(col, c2 * 0.95, clamp(petal_fade * edge * (0.25 + 0.75 * young) * (0.7 + 0.8 * veins), 0.0, 1.0));
			}
			// Bouton : plus soutenu (la couleur 2 au-dehors des pétales repliés).
			col = mix(col, c2 * 0.92, 0.65 * (1.0 - smoothstep(-0.2, 0.1, stage_v)));
			// Réflectance : la couleur de la fiche est celle d'une photo ; un pétale blanc pris à 0,93 brûlait au soleil
			// (poirier tout blanc, sans ombre ni nervure). Même facteur pour toutes les espèces.
			col *= 0.8;
			lit = 0.12 + 0.18 * u;
		} else if (part < 0.2) {
			col = zygo ? mix(c1 * 0.85, c1, radial) : mix(c2, c1, smoothstep(0.02, 0.28, radial));
		} else if (part < 0.5) {
			col = mix(c2 * 0.9, c2, radial);
		} else if (part < 0.7) {
			col = calyx_color * (0.8 + 0.3 * radial);
		} else if (part < 0.8) {
			// Style : vert pâle, stigmate jaune.
			col = mix(vec3(0.62, 0.72, 0.42), vec3(0.85, 0.80, 0.45), smoothstep(0.7, 1.0, radial));
		} else {
			// Étamine : filet pâle, anthère colorée au bout (radial 1).
			col = radial > 0.5 ? stamen_color : vec3(0.93, 0.90, 0.80);
		}
		if (mode == 3) {
			// De loin : un bouquet de corolles se lit dans leur couleur (le cœur ne fait qu'une touche), éclairé
			// comme une masse tournée vers le regard plutôt que par trois plans croisés (sinon un semis gris).
			// Près de la bascule (far_ramp 0), la teinte moyenne d'une fleur détaillée : pétale à 0,8 et peu de
			// lumière traversante.
			col = mix(c1, c2, 0.12) * mix(0.72, 1.0, far_ramp);
			NORMAL = normalize(NORMAL * 0.5 + VIEW * 0.5);
			lit = mix(0.2, 0.6, far_ramp);
		}
		col = mix(col, vec3(0.45, 0.34, 0.24), wilt * 0.6);
		ROUGHNESS = part < 0.2 ? 0.5 : 0.65;
		SPECULAR = part < 0.2 ? 0.3 : 0.25;
		BACKLIGHT = col * lit;
	}
	ALBEDO = col;
	if (petal_photo_on > 0.5) {
		ALPHA = alpha;
		ALPHA_SCISSOR_THRESHOLD = 0.5;
	}
}
"""
	_shader_cache = sh
	return sh
