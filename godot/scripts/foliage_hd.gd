class_name FoliageHd
extends Node3D
## Feuillage HD (vitrine du mode libre) : chaque carte de feuilles du moteur est dessinée par un petit rameau en 3D,
## instancié (MultiMesh) : une carte bombée de 8 triangles, pliée le long de sa tige peinte et arquée vers sa pointe,
## avec un atlas peint en 512 px par tuile et sa carte de normales (limbes bombés, nervures en relief) ; plus, pour
## chaque grappe, la ramille en 3D qui la relie au bois (le passage branche-feuille). Même couronne, carte pour carte,
## que le maillage de cartes plates (TreeSim.build_leaf_sprigs, conventions : dendro_core::SprigInstances).
##
## Niveaux de détail : `set_far(card_mi, d)` montre ces rameaux en deçà de `d` mètres de la caméra et le maillage de
## cartes plates au-delà (GeometryInstance3D.visibility_range_*), arbre par arbre.
## Tout vient des traits du génome (forme, marge, lobes, disposition et port des feuilles, aiguilles, couleur de
## l'écorce) : aucune branche par espèce. DENDRO_FOLIAGE=cartes : l'ancien rendu (cartes plates, atlas 256 px).

## Côté d'une tuile de l'atlas HD (deux tuiles côte à côte : pousse, gerbe).
const TILE_PX: int = 512
## Relief de la carte de normales des feuilles composées (nervures en creux) ; 1 = bombé doux des autres limbes.
const COMPOUND_RELIEF: float = 3.0
## Largeur d'une tuile en u, moins les marges (SHOOT_TILE et SPRAY_TILE de sim.rs).
const TILE_U: float = 0.492

## Atlas déjà peints : clé des traits -> [albédo, normales].
static var _atlas: Dictionary = {}
static var _card_meshes: Dictionary = {}
static var _twig_mesh: ArrayMesh = null

var cards_mmi: MultiMeshInstance3D
var twigs_mmi: MultiMeshInstance3D
var mat: ShaderMaterial
var twig_mat: ShaderMaterial
## Matériau des cartes plates dont on recopie la saison de l'accéléré (tl_*), ou null.
var source_mat: ShaderMaterial = null
var _droop_key: int = -1
## Cartes plates suivies (niveau de détail) et leur copie d'ombre.
var _card_mi: MeshInstance3D = null
var _shadow_mi: MeshInstance3D = null


static func enabled() -> bool:
	return OS.get_environment("DENDRO_FOLIAGE") != "cartes"


func _init() -> void:
	name = "FeuillageHD"
	mat = ShaderMaterial.new()
	mat.shader = _sprig_shader()
	twig_mat = ShaderMaterial.new()
	twig_mat.shader = _twig_shader()
	cards_mmi = MultiMeshInstance3D.new()
	cards_mmi.name = "Rameaux"
	cards_mmi.material_override = mat
	# Les ombres viennent des cartes plates (2 triangles par carte au lieu de 8 : voir set_far).
	cards_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cards_mmi)
	twigs_mmi = MultiMeshInstance3D.new()
	twigs_mmi.name = "Ramilles"
	twigs_mmi.material_override = twig_mat
	twigs_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(twigs_mmi)


func _process(_delta: float) -> void:
	var o: Vector3 = global_position
	cards_mmi.set_instance_shader_parameter(&"tree_origin", o)
	twigs_mmi.set_instance_shader_parameter(&"tree_origin", o)
	if source_mat != null:
		for p: StringName in [&"tl_on", &"tl_keep", &"tl_tint", &"tl_sen", &"ao_strength", &"leaf_specular", &"flutter_amp"]:
			var v: Variant = source_mat.get_shader_parameter(p)
			if v != null:
				mat.set_shader_parameter(p, v)
				twig_mat.set_shader_parameter(p, v)


## Atlas HD [albédo, normales] de l'espèce de `sim` (peint une fois par jeu de traits) ; `fruits` : avec les fruits
## à l'aisselle des feuilles (axillary_fruit, voir axil_fruits).
static func atlas(sim: TreeSim, fruits: bool = false) -> Array:
	var arr: Vector4 = sim.get_leaf_arrangement()
	var axil: float = sim.get_fruit_diameter_cm() / 100.0 / maxf(sim.get_leaf_length_m(), 0.01) if fruits else 0.0
	var key: String = "%d|%.2f|%.3f|%.3f|%s|%d|%.1f|%s|%.3f|%d" % [sim.get_leaf_lobes(), sim.get_leaf_serration(), sim.get_leaf_length_m(),
		sim.get_leaf_width_m(), arr, sim.get_leaf_type(), sim.get_leaf_cluster_size(), sim.get_leaf_palmate(), axil,
		sim.get_leaf_leaflets() * 10 + sim.get_leaves_per_node() + (1000 if sim.get_leaf_pinnate_leaflets() else 0) + int(sim.get_leaf_leaflet_aspect() * 100.0) * 10000 + int(sim.get_leaf_lobe_depth() * 100.0) * 1000000]
	var photo: Image = leaf_photo(String(sim.get_floral_traits().get("species_id", "")))
	if photo != null:
		key += "|photo:" + String(sim.get_floral_traits().get("species_id", ""))
	if _atlas.has(key):
		return _atlas[key]
	var t0: int = Time.get_ticks_msec()
	var tex: ImageTexture
	if sim.get_leaf_type() != 0:
		tex = ProcTextures.make_needle_cluster_texture(1.0 / maxf(sim.get_leaf_cluster_size(), 1.5), arr.y, arr.w, TILE_PX)
	else:
		tex = ProcTextures.make_leaf_cluster_texture(sim.get_leaf_lobes(), sim.get_leaf_serration(), sim.get_leaf_length_m(),
			sim.get_leaf_width_m(), arr.x, arr.y, arr.z, arr.w, sim.get_leaf_palmate(), TILE_PX, axil, sim.get_leaf_leaflets(),
			sim.get_leaves_per_node() > 1, sim.get_leaf_pinnate_leaflets(), sim.get_leaf_leaflet_aspect(), sim.get_leaf_lobe_depth(), photo)
	var img: Image = tex.get_image()
	var base: Image = img.duplicate() as Image
	base.clear_mipmaps()
	var w: int = base.get_width()
	var h: int = base.get_height()
	# Aiguilles : un relief plus fort (des cylindres fins), limbes : un bombé doux.
	var relief: float = 1.6 if sim.get_leaf_type() != 0 else 1.0
	# Folioles à nervures en creux (feuille composée, ProcTextures « obovate ») : limbe gaufré, relief marqué.
	if sim.get_leaf_type() == 0 and sim.get_leaf_leaflets() > 0:
		relief = COMPOUND_RELIEF
	var nb: PackedByteArray = TreeSim.leaf_normal_map(base.get_data(), w, h, relief)
	var ni: Image = Image.create_from_data(w, h, false, Image.FORMAT_RGB8, nb)
	ni.generate_mipmaps()
	var pair: Array = [tex, ImageTexture.create_from_image(ni)]
	_atlas[key] = pair
	print("[dendro] atlas HD (%d x %d) peint en %d ms" % [w, h, Time.get_ticks_msec() - t0])
	return pair


## Feuille photographiée de l'espèce (godot/art/feuilles/<id>.webp, chargée sans import ; ProcTextures
## make_leaf_cluster_texture), ou null.
static func leaf_photo(id: String) -> Image:
	if id == "":
		return null
	var path: String = ProjectSettings.globalize_path("res://art/feuilles").path_join(id + ".webp")
	if not FileAccess.file_exists(path):
		return null
	var img: Image = Image.load_from_file(path)
	return img if img != null and not img.is_empty() else null


## Les fruits de `sim` se peignent-ils sur les rameaux aujourd'hui : fruits à l'aisselle des feuilles
## (TreeSim.get_axillary_fruit) et arbre en fruits.
static func axil_fruits(sim: TreeSim) -> bool:
	return sim.get_axillary_fruit() and sim.get_fruit_density() > 0.0


## Textures et forme des rameaux d'après l'espèce de `sim` (et ses fruits du jour, axil_fruits) ; renvoie l'albédo
## (pour les cartes plates aussi).
func setup_species(sim: TreeSim) -> ImageTexture:
	var pair: Array = atlas(sim, axil_fruits(sim))
	mat.set_shader_parameter("leaf_tex", pair[0])
	mat.set_shader_parameter("leaf_nrm", pair[1])
	var needles: bool = sim.get_leaf_type() != 0
	mat.set_shader_parameter("normal_depth", 1.4 if needles else 1.0)
	# Port du rameau : les feuilles pendantes (leaf_droop) arquent la pousse ; les aiguilles en brosse restent planes.
	var droop: float = clampf(sim.get_leaf_arrangement().w, 0.0, 1.0)
	var k: int = roundi(droop * 10.0) + (100 if needles else 0)
	if k != _droop_key:
		_droop_key = k
		if not _card_meshes.has(k):
			_card_meshes[k] = _make_card_mesh(0.10 if needles else 0.20, 0.06 + 0.22 * droop)
		_set_mesh(cards_mmi, _card_meshes[k])
	if _twig_mesh == null:
		_twig_mesh = _make_twig_mesh()
	_set_mesh(twigs_mmi, _twig_mesh)
	var bc: Color = sim.get_bark_color()
	# Ramille : du bois de l'année, brun (l'écorce du tronc, blanche chez un bouleau, n'en donne qu'une nuance), assez
	# sombre pour ne pas briller contre le ciel.
	twig_mat.set_shader_parameter("twig_color", Vector3(bc.r, bc.g, bc.b).lerp(Vector3(0.26, 0.20, 0.14), 0.8) * 0.8)
	return pair[0]


func _set_mesh(mmi: MultiMeshInstance3D, m: Mesh) -> void:
	if mmi.multimesh == null:
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mmi.multimesh = mm
	mmi.multimesh.mesh = m


## Instances de TreeSim.build_leaf_sprigs / mesh_take (case 7) : [cartes, ramilles] ; null ou vide : rien.
func set_buffers(bufs: Variant) -> void:
	var a: Array = bufs if bufs is Array else []
	var cards: PackedFloat32Array = a[0] if a.size() > 0 else PackedFloat32Array()
	var twigs: PackedFloat32Array = a[1] if a.size() > 1 else PackedFloat32Array()
	_fill(cards_mmi, cards)
	_fill(twigs_mmi, twigs)
	if _shadow_mi != null and _card_mi != null:
		_shadow_mi.mesh = _card_mi.mesh  # appelé après le remplacement du maillage de cartes


func _fill(mmi: MultiMeshInstance3D, buf: PackedFloat32Array) -> void:
	if mmi.multimesh == null:
		_set_mesh(mmi, null)
	var n: int = buf.size() / 20
	mmi.multimesh.instance_count = n
	if n > 0:
		mmi.multimesh.buffer = buf
	mmi.visible = n > 0


func instance_count() -> int:
	return cards_mmi.multimesh.instance_count if cards_mmi.multimesh != null else 0


## Niveau de détail : les rameaux jusqu'à `dist` m de la caméra, les cartes plates de `card_mi` au-delà (marge de 10 %
## pour ne pas battre à la limite). `dist` <= 0 : toujours les rameaux. Dans les deux cas l'ombre portée reste celle
## des cartes plates, quatre fois moins de triangles dans chaque passe d'ombre (sur la carte graphique de référence,
## les rameaux projetant leur ombre coûtaient la moitié du temps d'image).
func set_far(card_mi: GeometryInstance3D, dist: float) -> void:
	if dist <= 0.0:
		for g: GeometryInstance3D in [cards_mmi, twigs_mmi]:
			g.visibility_range_end = 0.0
		if card_mi != null:
			card_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		return
	for g: GeometryInstance3D in [cards_mmi, twigs_mmi]:
		g.visibility_range_end = dist
		g.visibility_range_end_margin = 0.1 * dist
	if card_mi != null:
		card_mi.visibility_range_begin = dist
		card_mi.visibility_range_begin_margin = 0.1 * dist
		card_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# L'ombre, de près comme de loin : une copie des cartes qui ne dessine que l'ombre (même maillage).
		var mi: MeshInstance3D = card_mi as MeshInstance3D
		if mi != null and _shadow_mi == null:
			_card_mi = mi
			var sh: MeshInstance3D = MeshInstance3D.new()
			sh.name = "OmbreFeuilles"
			sh.mesh = mi.mesh
			sh.material_override = mi.material_override
			sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			mi.add_child(sh)
			_shadow_mi = sh


## La carte bombée : 3 x 3 sommets (8 triangles), x de -0,5 à 0,5 (u de la tuile), y de la base (0) à la pointe (1, v = 0), z hors
## de la face (vers l'extérieur de la couronne). Les bords retombent de `fold` (pli le long de la tige peinte), la
## pointe s'arque de `arch` ; normales lisses, tangente le long de u.
static func _make_card_mesh(fold: float, arch: float) -> ArrayMesh:
	var xs: Array[float] = [-0.5, 0.0, 0.5]
	var rows: int = 3
	var verts: PackedVector3Array = PackedVector3Array()
	var nrms: PackedVector3Array = PackedVector3Array()
	var tans: PackedFloat32Array = PackedFloat32Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	for r: int in rows:
		var y: float = float(r) / float(rows - 1)
		for x: float in xs:
			# Le pli s'ouvre vers la pointe (la tige est raide à la base).
			var f: float = fold * (0.4 + 0.6 * y)
			var z: float = -f * absf(x) * 2.0 * 0.5 - arch * y * y
			verts.append(Vector3(x, y, z))
			var dzdx: float = -f * signf(x) if x != 0.0 else 0.0
			var dzdy: float = -fold * 0.6 * absf(x) - 2.0 * arch * y
			nrms.append(Vector3(-dzdx, -dzdy, 1.0).normalized())
			var t: Vector3 = Vector3(1.0, 0.0, dzdx).normalized()
			tans.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
			uvs.append(Vector2(x + 0.5, 1.0 - y))
	var idx: PackedInt32Array = PackedInt32Array()
	var c: int = xs.size()
	for r: int in rows - 1:
		for i: int in c - 1:
			var a: int = r * c + i
			var b: int = a + 1
			var d: int = a + c
			var e: int = d + 1
			# Sens horaire vu de +z (face avant de Godot).
			idx.append_array(PackedInt32Array([a, e, b, a, d, e]))
	return _array_mesh(verts, nrms, uvs, idx, tans)


## La ramille : un prisme à 3 pans, de rayon 1 à la base (y = 0) et 0,55 au bout (y = 1) ; les instances l'étirent du
## bois à la base de la carte.
## Twig of one leaf cluster: a thin tube from y = 0 to 1 (the instance scales it to the twig), tapering to 0.55, in
## TWIG_RINGS rings; the twig shader bows it like the thin wood (dendro_core::mesh::bow_axis, WOOD_BOW): its middle
## offset sideways by TWIG_BOW of its length, towards a side drawn per instance.
const TWIG_BOW: float = 0.08
const TWIG_RINGS: int = 5
static func _make_twig_mesh() -> ArrayMesh:
	var verts: PackedVector3Array = PackedVector3Array()
	var nrms: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var sides: int = 3
	for ring: int in TWIG_RINGS:
		var t: float = float(ring) / float(TWIG_RINGS - 1)
		var rad: float = lerpf(1.0, 0.55, t)
		var off: Vector3 = Vector3(0.0, t, 0.0)
		for k: int in sides:
			var a: float = TAU * float(k) / float(sides)
			var d: Vector3 = Vector3(cos(a), 0.0, sin(a))
			verts.append(d * rad + off)
			nrms.append(d)
			uvs.append(Vector2(float(k) / float(sides), t))
	var idx: PackedInt32Array = PackedInt32Array()
	for ring: int in TWIG_RINGS - 1:
		var b: int = ring * sides
		for k: int in sides:
			var a0: int = b + k
			var a1: int = b + (k + 1) % sides
			idx.append_array(PackedInt32Array([a0, a1, a1 + sides, a0, a1 + sides, a0 + sides]))
	return _array_mesh(verts, nrms, uvs, idx, PackedFloat32Array())


static func _array_mesh(verts: PackedVector3Array, nrms: PackedVector3Array, uvs: PackedVector2Array, idx: PackedInt32Array,
		tans: PackedFloat32Array) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = nrms
	if not tans.is_empty():
		arrays[Mesh.ARRAY_TANGENT] = tans
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var m: ArrayMesh = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


## Le matériau des rameaux : celui des cartes plates (ProcTextures.make_leaf_material : couleur des sommets = couleur
## de la feuille et sénescence, contre-jour, saison de l'accéléré), plus la carte de normales, un reflet discret
## de cuticule, la normale de couronne mêlée à celle du rameau, et le vent dans l'espace de l'arbre.
static func _sprig_shader() -> Shader:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, alpha_to_coverage, world_vertex_coords;
uniform sampler2D leaf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D leaf_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float normal_depth = 1.0;
// Part de la normale de couronne (arrondie, comme les cartes plates) dans la normale du rameau.
uniform float crown_bend = 0.5;
uniform vec3 summer_backlight = vec3(0.42, 0.46, 0.26);
uniform float autumn_backlight = 0.75;
uniform float summer_gain = 1.12;
uniform float autumn_gamma = 1.5;
uniform float autumn_gain = 1.45;
uniform float mip_alpha_boost = 0.22;
uniform float tl_on = 0.0;
uniform float tl_keep = 1.0;
uniform vec3 tl_tint = vec3(1.0);
uniform float tl_sen = 0.0;
// Occlusion du houppier, reflet et frémissement : mêmes réglages que les cartes plates (make_leaf_material).
uniform float ao_strength = 1.0;
uniform float ao_min = 0.5;
uniform float ao_light = 0.15;
uniform float leaf_specular = 0.3;
uniform float leaf_roughness = 0.6;
uniform float flutter_amp = 0.035;
instance uniform vec3 tree_origin = vec3(0.0);
varying float shoot_light;
""" + WindSway.GLSL + """
void vertex() {
	vec4 cu = INSTANCE_CUSTOM;
	float lit = floor(cu.w / 4.0);
	shoot_light = lit / 100.0;
	float w = cu.w - 4.0 * lit;
	bool mir = w > 1.5;
	float u0 = w - (mir ? 2.0 : 0.0);
	UV = vec2(u0 + %.3f * (mir ? 1.0 - UV.x : UV.x), UV.y);
	if (mir) {
		TANGENT = -TANGENT;
	}
	vec3 crown = normalize(mat3(MODEL_MATRIX) * cu.xyz);
	NORMAL = normalize(mix(NORMAL, crown, crown_bend));
	VERTEX = tree_origin + wind_sway(VERTEX - tree_origin);
	uint h = uint(INSTANCE_ID);
	h ^= h >> 16u;
	h *= 0x7feb352du;
	h ^= h >> 15u;
	h *= 0x846ca68bu;
	h ^= h >> 16u;
	float card = float(h & 0xFFFFu) / 65535.0;
	float card2 = float(h >> 16u) / 65535.0;
	float gust = clamp(wind_b.z / 0.0075, 0.0, 3.0);
	float f = (1.0 - UV.y) * flutter_amp * gust * (0.6 + 0.8 * card2);
	// Battement de la feuille : 1,6 et 2,1 fois le frémissement (au plus ~2,4 et 3,2 Hz ; à 4 et 5,3 fois, elles tremblaient).
	VERTEX += NORMAL * f * sin(1.6 * wind_b.w + TAU * card) + vec3(0.0, 0.3 * f * sin(2.1 * wind_b.w + TAU * card2), 0.0);
	if (tl_on > 0.5 && card >= tl_keep) {
		VERTEX = tree_origin;
	}
}
void fragment() {
	vec2 tsize = vec2(textureSize(leaf_tex, 0));
	vec4 t = texture(leaf_tex, UV);
	float sen = smoothstep(0.0, 0.5, COLOR.a);
	vec3 c = COLOR.rgb;
	if (tl_on > 0.5) {
		sen = tl_sen;
		c *= tl_tint;
	}
	c = mix(c * summer_gain, pow(c, vec3(autumn_gamma)) * autumn_gain, sen);
	ALBEDO = t.rgb * c;
	BACKLIGHT = mix(summer_backlight, c * autumn_backlight, sen);
	NORMAL_MAP = texture(leaf_nrm, UV).xyz;
	NORMAL_MAP_DEPTH = normal_depth;
	ROUGHNESS = leaf_roughness;
	SPECULAR = leaf_specular;
	AO = mix(1.0, mix(ao_min, 1.0, smoothstep(0.05, 0.75, shoot_light)), ao_strength);
	AO_LIGHT_AFFECT = ao_light * ao_strength;
	vec2 dx = dFdx(UV * tsize);
	vec2 dy = dFdy(UV * tsize);
	float lod = max(0.0, 0.5 * log2(max(dot(dx, dx), dot(dy, dy))));
	ALPHA = t.a * (1.0 + mip_alpha_boost * lod);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * tsize;
}
""" % TILE_U
	return sh


## La ramille : couleur d'écorce jeune, assombrie vers le bois, même vent et même saison que les rameaux.
static func _twig_shader() -> Shader:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, world_vertex_coords;
uniform vec3 twig_color = vec3(0.40, 0.34, 0.26);
uniform float twig_bow = """ + str(TWIG_BOW) + """;
uniform float tl_on = 0.0;
uniform float tl_keep = 1.0;
uniform vec3 tl_tint = vec3(1.0);
uniform float tl_sen = 0.0;
instance uniform vec3 tree_origin = vec3(0.0);
varying float along;
""" + WindSway.GLSL + """
void vertex() {
	along = UV.y;
	// Bow: the instance's x and z columns are the twig's cross-section (scaled to its radius), y its length; the
	// middle moves sideways by twig_bow of the length, towards a side drawn from the instance.
	uint hb = uint(INSTANCE_ID) * 0x85EBCA6Bu;
	hb ^= hb >> 13u;
	hb *= 0xC2B2AE35u;
	hb ^= hb >> 16u;
	float ab = float(hb & 0xFFFFu) / 65535.0 * 6.2831853;
	vec3 side = cos(ab) * normalize(MODEL_MATRIX[0].xyz) + sin(ab) * normalize(MODEL_MATRIX[2].xyz);
	VERTEX += side * (twig_bow * 4.0 * UV.y * (1.0 - UV.y) * length(MODEL_MATRIX[1].xyz));
	VERTEX = tree_origin + wind_sway(VERTEX - tree_origin);
	if (tl_on > 0.5) {
		// Même tirage que le rameau de la grappe n'est pas possible (une ramille par grappe) : un tirage à part.
		uint h = uint(INSTANCE_ID) * 0x9E3779B9u;
		h ^= h >> 15u;
		h *= 0x846ca68bu;
		h ^= h >> 16u;
		if (float(h & 0xFFFFu) / 65535.0 >= tl_keep) {
			VERTEX = tree_origin;
		}
	}
}
void fragment() {
	ALBEDO = twig_color * mix(0.7, 1.0, along);
	ROUGHNESS = 0.95;
	SPECULAR = 0.04;
}
"""
	return sh
