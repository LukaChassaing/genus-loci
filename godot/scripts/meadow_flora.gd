class_name MeadowFlora
extends Node3D
## Le pré vivant autour de la plante : herbes hautes, fleurs des champs et feuilles tombées, qui suivent les saisons.
##
## Deux sortes de plantes :
## * modèles photographiés CC0 de Poly Haven (pissenlit, ficaire, oxalis, ortie : godot/art/prairie/, convertis par
##   scripts/prairie_assets.py, chargés sans import). Les pixels de fleur (jaunes, ou roses pour l'oxalis) ne
##   s'affichent qu'en floraison ; le pissenlit passe ensuite en aigrettes blanches ;
## * plantes calculées (herbes hautes, coquelicot, bleuet, marguerite, chardon) : une tige qui pousse au printemps, un
##   bouton, la fleur, puis la capsule ou les graines, et la tige qui sèche. Chaque partie du maillage porte son rôle
##   (CUSTOM0.w) et le centre de sa tête (CUSTOM0.xyz) : le shader ouvre, ferme ou remplace les têtes selon le jour.
## Chaque pied décale ses dates de quelques jours (INSTANCE_CUSTOM.x) : un pré mêle boutons, fleurs et graines.
##
## Les feuilles tombées de l'arbre (litière) restent au sol l'hiver : couleur d'automne, puis brunes, puis de la couleur
## de la terre, plus plates et un peu dispersées, avant de disparaître au printemps (main.gd : _litter_for_day,
## _litter_decay).
##
## Périodes de floraison (France, plaine) [à sourcer : flores régionales] : pissenlit mars à mai (aigrettes ensuite),
## ficaire février à mai (feuillage disparu l'été), coquelicot mai à juillet, bleuet mai à juillet, marguerite mai à
## juillet, chardon commun juillet à septembre, graminées (dactyle, fromental) épiaison mai-juin puis foin sec l'été.
## Hauteurs [à sourcer] : coquelicot 30-60 cm, bleuet 30-60 cm, marguerite 30-60 cm, chardon commun 60-150 cm, herbes
## hautes 40-80 cm.

const RAYON: float = 7.0

## Découpe, effacement au loin, saisons et vent : commun à toutes les plantes du pré (mêmes règles que GrassTufts).
const COMMON_GLSL: String = """
uniform float hide = 0.0;
uniform float hole_r = 1.0;
uniform vec2 to_cam = vec2(0.0, 1.0);
uniform float wedge_dir = 0.45;
uniform float wedge_w = 1.9;
uniform float fade_far = 6.0;
uniform float doy = 120.0;
uniform float vigor = 1.0;
uniform float dryness = 0.0;
uniform float frost = 0.0;
uniform float snow = 0.0;
""" + WindSway.GLSL + """
float plant_keep(vec3 o) {
	vec2 p = o.xz;
	float r = length(p);
	float a = atan(p.x, p.y);
	bool cut = r > hole_r ? dot(p, to_cam) > 0.0 : abs(mod(a - wedge_dir + 3.14159265, 6.2831853) - 3.14159265) < wedge_w * 0.5;
	return (cut ? 0.0 : 1.0) * (1.0 - hide) * (1.0 - smoothstep(fade_far * 0.6, fade_far, r));
}
// Jours écoulés depuis `a` (0..365, l'année boucle).
float since(float d, float a) { return mod(d - a + 730.0, 365.0); }
// 1 dans la fenêtre [a, b] (jours de l'année, peut passer le 31 décembre), bords adoucis sur `soft` jours.
float window(float d, float a, float b, float soft) {
	float x = since(d, a);
	float len = since(b, a);
	return smoothstep(0.0, soft, x) * (1.0 - smoothstep(len - soft, len, x));
}
// Avancement 0..1 de a vers b (0 avant, 1 après, dans l'année qui commence en a).
float prog(float d, float a, float b) { return clamp(since(d, a) / max(since(b, a), 1.0), 0.0, 1.0); }
vec2 plant_sway(vec3 o, float t, float k, float ph) {
	float gust = clamp(wind_b.z / 0.0075, 0.0, 3.0);
	return wind_a.xy * k * t * t * (0.35 + gust) * sin(wind_b.w * 0.8 + o.x * 1.3 + o.z * 1.1 + ph * 6.2831);
}
vec3 ground_tint(vec3 c, float t) {
	c = mix(c, c * vec3(1.15, 1.0, 0.55), dryness * 0.6);
	return mix(c, vec3(0.86, 0.90, 0.94), max(frost * 0.5 * t, snow * 0.7));
}
"""

## Plantes calculées. Parties (CUSTOM0.w) : 0 tige et feuilles de tige, 1 pétales (ou épillets), 2 bouton, 3 cœur,
## 4 capsule ou tête en graines, 5 rosette de la base, 6 involucre (chardon). COLOR : g = hauteur 0..1 dans la
## plante, b = position le long du pétale 0..1.
const FLORA_SHADER: String = """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
""" + COMMON_GLSL + """
uniform vec3 life = vec3(60.0, 250.0, 15.0);
uniform vec3 bloom = vec3(130.0, 190.0, 6.0);
uniform vec3 seed = vec3(185.0, 240.0, 8.0);
uniform vec3 grow = vec3(70.0, 290.0, 40.0);
uniform float rest_h = 0.5;        // hauteur de la rosette hors saison
uniform float annual = 0.0;        // 1 : la rosette meurt avec la tige
uniform float ripen = 0.0;         // 1 : les feuilles virent au foin après les graines (graminées)
uniform float jitter = 24.0;
uniform float sway_k = 0.04;
uniform vec3 petal_col : source_color = vec3(0.85, 0.08, 0.05);
uniform vec3 petal_base : source_color = vec3(0.08, 0.05, 0.05);
uniform vec3 disk_col : source_color = vec3(0.10, 0.10, 0.08);
uniform vec3 bud_col : source_color = vec3(0.30, 0.42, 0.16);
uniform vec3 seed_col : source_color = vec3(0.45, 0.42, 0.28);
uniform vec3 green : source_color = vec3(0.20, 0.36, 0.10);
varying float v_part;
varying float v_t;
varying float v_pt;
varying float v_dry;
varying float v_sd;
varying float v_tone;

void vertex() {
	vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec4 ic = INSTANCE_CUSTOM;
	float d = doy + (ic.x - 0.5) * jitter;
	float keep = plant_keep(o);
	// Partie : l'entier le plus proche ; l'écart (±0,4) décale la tête de ±40 jours : sur un même pied, boutons,
	// fleurs et graines se suivent.
	float part = floor(CUSTOM0.w + 0.5);
	float dh = d - (CUSTOM0.w - part) * 100.0;
	vec3 head = CUSTOM0.xyz;
	float alive = window(d, life.x, life.y, life.z);
	float bl = window(dh, bloom.x, bloom.y, bloom.z);
	float sd = window(dh, seed.x, seed.y, seed.z);
	float x = since(d, life.x);
	float xh = since(dh, life.x);
	float bx = since(bloom.x, life.x);
	// La tige monte du début de la vie à la floraison, sous la neige elle se couche.
	float sy = alive * mix(0.3, 1.0, smoothstep(0.0, bx, x)) * (1.0 - 0.6 * snow);
	float ps = 1.0;
	if (part > 0.5 && part < 1.5) ps = bl;
	else if (part > 1.5 && part < 2.5) ps = alive * (1.0 - smoothstep(bx - 3.0, bx + 3.0, xh));
	else if (part > 2.5 && part < 3.5) ps = max(bl, sd);
	else if (part > 3.5 && part < 4.5) ps = sd * (1.0 - bl);
	else if (part > 5.5) ps = alive;
	vec3 v = VERTEX;
	float present = alive;
	if (part > 4.5 && part < 5.5) {
		float rh = mix(rest_h, 1.0, window(d, grow.x, grow.y, grow.z)) * mix(0.7, 1.0, vigor) * (1.0 - 0.7 * snow);
		v.y *= rh;
		present = annual > 0.5 ? alive : 1.0;
	} else if (part < 0.5) {
		v.y *= sy;
	} else {
		vec3 nh = head * vec3(1.0, sy, 1.0);
		v = nh + (v - head) * ps;
		present = alive * step(0.02, ps);
	}
	v.xz += plant_sway(o, COLOR.g, sway_k * 10.0, ic.y) * sy;
	VERTEX = (keep * present > 0.01) ? v : vec3(0.0);
	v_part = part;
	v_sd = sd;
	v_t = COLOR.g;
	v_pt = COLOR.b;
	v_sd = sd;
	// Après les graines, la plante sèche (et le foin des graminées dès l'été).
	v_dry = max(smoothstep(0.0, 25.0, since(d, seed.x)) * step(since(d, seed.x), since(life.y, seed.x) + 1.0),
		ripen * window(d, seed.x - 10.0, life.y + 40.0, 25.0));
	v_tone = ic.z;
}

void fragment() {
	vec3 straw = vec3(0.55, 0.46, 0.25);
	vec3 c;
	if (v_part < 0.5 || (v_part > 4.5 && v_part < 5.5) || v_part > 5.5) {
		c = green * (0.65 + 0.5 * v_t) * (0.85 + 0.3 * v_tone);
		c = mix(vec3(0.27, 0.25, 0.14), c, vigor);
		float dry = v_part > 4.5 && v_part < 5.5 ? v_dry * ripen : v_dry;
		c = mix(c, straw * (0.75 + 0.4 * v_t), dry * 0.85);
	} else if (v_part < 1.5) {
		c = mix(petal_base, petal_col, smoothstep(0.08, 0.3, v_pt)) * (0.9 + 0.2 * v_tone);
	} else if (v_part < 2.5) {
		c = bud_col;
	} else if (v_part < 3.5) {
		c = mix(disk_col, seed_col, v_sd);
	} else {
		c = seed_col * (0.85 + 0.3 * v_t);
	}
	ALBEDO = ground_tint(c, v_t);
	ROUGHNESS = 0.85;
	BACKLIGHT = c * 0.35;
}
"""

## Modèles photographiés : texture RGBA (masque en alpha) ; `flower_kind` : 0 jaune (pissenlit, ficaire), 1 rose.
const PHOTO_SHADER: String = """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
""" + COMMON_GLSL + """
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform int flower_kind = 0;
uniform vec3 life = vec3(0.0, 365.0, -1.0);    // z < 0 : vivace, toujours là
uniform vec3 bloom = vec3(80.0, 150.0, 8.0);
uniform vec3 clock = vec3(400.0, 400.0, 1.0); // aigrettes (pissenlit)
uniform float rest_h = 0.6;
uniform float jitter = 24.0;
uniform float sway_k = 0.4;
varying float v_bl;
varying float v_ck;
varying float v_t;

void vertex() {
	vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec4 ic = INSTANCE_CUSTOM;
	float d = doy + (ic.x - 0.5) * jitter;
	float keep = plant_keep(o);
	float alive = life.z < 0.0 ? 1.0 : window(d, life.x, life.y, life.z);
	v_bl = window(d, bloom.x, bloom.y, bloom.z);
	v_ck = clock.x < 365.0 ? window(d, clock.x, clock.y, clock.z) : 0.0;
	float h = mix(rest_h, 1.0, vigor) * mix(0.3, 1.0, alive) * (1.0 - 0.7 * snow);
	vec3 v = VERTEX * vec3(1.0, h, 1.0);
	v_t = clamp(VERTEX.y / 0.15, 0.0, 1.0);
	v.xz += plant_sway(o, v_t, sway_k, ic.y);
	VERTEX = (keep * alive > 0.02) ? v : vec3(0.0);
}

void fragment() {
	vec4 t = texture(tex, UV);
	if (t.a < 0.45) discard;
	vec3 c = t.rgb;
	float fl = flower_kind == 1 ? smoothstep(0.15, 0.25, c.r - c.g)
		: smoothstep(0.3, 0.4, min(c.r, c.g * 1.15) - c.b) * step(0.55, c.r);
	if (fl > 0.5 && v_bl < 0.5 && v_ck < 0.5) discard;
	if (v_ck > 0.5) c = mix(c, vec3(0.93, 0.93, 0.90), fl);
	vec3 leaf = mix(vec3(0.27, 0.25, 0.14) * 1.3, c, mix(0.35, 1.0, vigor));
	c = mix(leaf, c, fl);
	ALBEDO = ground_tint(c, v_t);
	ROUGHNESS = 0.8;
	BACKLIGHT = c * 0.3;
}
"""

## Feuilles tombées : quadrilatères bombés posés sur un disque unité, mis à l'échelle du houppier dans le shader.
const LEAF_SHADER: String = """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled, world_vertex_coords;
""" + COMMON_GLSL + """
uniform float amount = 0.0;   // part des feuilles au sol (0..1)
uniform float decay = 0.0;    // 0 tombée, 0,5 brune, 1 couleur de la terre
uniform float crown_r = 2.0;
uniform vec3 leaf_col : source_color = vec3(0.70, 0.42, 0.10);
varying float v_tone;
varying vec2 v_uv;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec4 ic = INSTANCE_CUSTOM;
	// Les feuilles dérivent en tombant : au-delà du houppier, et plus encore en se dispersant l'hiver.
	float spread = (crown_r * 1.3 + 0.8) * (1.0 + 0.4 * decay * ic.y);
	vec3 no = vec3(o.x * spread, 0.0, o.z * spread);
	float show = step(ic.x, amount) * plant_keep(no);
	vec3 lv = (VERTEX - o) * (1.0 - 0.25 * decay);
	lv.y *= 1.0 - 0.8 * decay;
	// Fraîchement tombées, les feuilles reposent sur l'herbe ; en pourrissant elles s'affaissent jusqu'à la terre.
	float rest = mix(0.02 + 0.05 * ic.w, 0.004 + 0.004 * ic.w, smoothstep(0.0, 0.7, decay)) * (1.0 - 0.6 * snow);
	VERTEX = show > 0.5 ? no + lv + vec3(0.0, rest, 0.0) : vec3(0.0);
	v_tone = ic.z;
	v_uv = UV;
}

void fragment() {
	// Limbe pointé aux deux bouts, nervure médiane plus sombre.
	float w = pow(sin(3.14159 * clamp(v_uv.y, 0.0, 1.0)), 0.75) * 0.5;
	float xa = abs(v_uv.x - 0.5);
	if (xa > w) discard;
	// Chaque feuille sa teinte : la couleur d'automne de l'arbre, plus rousse, plus brune ou encore un peu verte.
	vec3 c = leaf_col;
	c = mix(c, c * vec3(1.1, 0.6, 0.35), smoothstep(0.55, 0.9, v_tone));
	c = mix(c, vec3(0.36, 0.22, 0.10), smoothstep(0.35, 0.0, v_tone) * 0.7);
	c = mix(c, vec3(0.45, 0.48, 0.18), step(0.93, v_tone) * 0.6);
	c = clamp(c * (0.6 + 0.35 * fract(v_tone * 7.3)), 0.0, 1.0);
	c *= 1.0 - 0.25 * (1.0 - smoothstep(0.0, 0.03, xa));
	c = mix(c, vec3(0.30, 0.19, 0.09) * (0.85 + 0.3 * v_tone), smoothstep(0.0, 0.35, decay));
	c = mix(c, vec3(0.12, 0.085, 0.055) * (0.85 + 0.3 * v_tone), smoothstep(0.5, 1.0, decay));
	c = mix(c, vec3(0.86, 0.90, 0.94), max(frost * 0.6, snow * 0.85));
	ALBEDO = c;
	ROUGHNESS = 0.95;
	BACKLIGHT = c * 0.2;
}
"""

## Plantes photographiées : fichier, nombre de pieds, saisons.
const PHOTO_PLANTS: Array[Dictionary] = [
	{"id": "taraxacum", "n": 190, "kind": 0, "scale": 1.3, "life": Vector3(0, 365, -1), "bloom": Vector3(75, 145, 8),
		"clock": Vector3(140, 175, 6), "rmin": 0.3, "patch": 0.7, "rest": 0.55},
	{"id": "ficaria", "n": 120, "kind": 0, "scale": 1.0, "life": Vector3(35, 150, 15), "bloom": Vector3(55, 130, 8),
		"clock": Vector3(400, 400, 1), "rmin": 0.6, "patch": 0.3, "rest": 0.8},
	{"id": "oxalis", "n": 170, "kind": 1, "scale": 1.6, "life": Vector3(0, 365, -1), "bloom": Vector3(95, 160, 8),
		"clock": Vector3(400, 400, 1), "rmin": 0.4, "patch": 0.4, "rest": 0.7},
	{"id": "urtica", "n": 26, "kind": 0, "scale": 2.6, "life": Vector3(85, 315, 25), "bloom": Vector3(400, 400, 1),
		"clock": Vector3(400, 400, 1), "rmin": 2.5, "patch": 0.15, "rest": 0.5},
]

var _mats: Array[ShaderMaterial] = []
var leaf_mat: ShaderMaterial
var _hide: float = 0.0


func _ready() -> void:
	name = "PreVivant"
	# DENDRO_PRE=0 : sans le pré vivant (captures de comparaison) ; =fleurs, =feuilles, =photos : une seule famille.
	var only: String = OS.get_environment("DENDRO_PRE")
	if only == "0":
		visible = false
	_add_procedural("herbes_hautes", 1400, 3, _grass_clump, 1.0, 0.5, {
		"life": Vector3(60, 330, 30), "bloom": Vector3(140, 185, 8), "seed": Vector3(180, 300, 15),
		"grow": Vector3(70, 300, 45), "rest_h": 0.35, "ripen": 1.0, "sway_k": 0.09,
		"petal_col": Color(0.55, 0.50, 0.42), "petal_base": Color(0.45, 0.42, 0.30),
		"disk_col": Color(0.36, 0.40, 0.22), "seed_col": Color(0.62, 0.54, 0.32), "green": Color(0.24, 0.40, 0.12)}, false)
	_add_procedural("coquelicot", 700, 3, _poppy, 0.8, 0.35, {
		"life": Vector3(70, 235, 15), "bloom": Vector3(128, 200, 5), "seed": Vector3(190, 240, 8),
		"annual": 1.0, "rest_h": 0.8, "sway_k": 0.08,
		"petal_col": Color(0.86, 0.07, 0.04), "petal_base": Color(0.06, 0.04, 0.04),
		"disk_col": Color(0.25, 0.30, 0.18), "bud_col": Color(0.28, 0.38, 0.15), "seed_col": Color(0.42, 0.40, 0.30)}, false)
	_add_procedural("bleuet", 380, 3, _cornflower, 0.8, 0.3, {
		"life": Vector3(75, 235, 15), "bloom": Vector3(135, 205, 5), "seed": Vector3(195, 240, 8),
		"annual": 1.0, "rest_h": 0.8, "sway_k": 0.08,
		"petal_col": Color(0.26, 0.40, 0.95), "petal_base": Color(0.36, 0.26, 0.80),
		"disk_col": Color(0.20, 0.09, 0.32), "bud_col": Color(0.36, 0.42, 0.26), "seed_col": Color(0.48, 0.42, 0.30),
		"green": Color(0.33, 0.43, 0.28)}, false)
	_add_procedural("marguerite", 520, 3, _daisy, 0.8, 0.35, {
		"life": Vector3(95, 240, 15), "bloom": Vector3(132, 200, 5), "seed": Vector3(195, 235, 8),
		"rest_h": 0.6, "sway_k": 0.08,
		"petal_col": Color(0.96, 0.96, 0.93), "petal_base": Color(0.90, 0.92, 0.80),
		"disk_col": Color(0.95, 0.72, 0.08), "bud_col": Color(0.30, 0.40, 0.16), "seed_col": Color(0.42, 0.36, 0.20)}, false)
	_add_procedural("chardon", 40, 3, _thistle, 1.8, 0.5, {
		"life": Vector3(120, 315, 20), "bloom": Vector3(190, 255, 6), "seed": Vector3(245, 300, 8),
		"rest_h": 0.85, "sway_k": 0.03,
		"petal_col": Color(0.66, 0.18, 0.62), "petal_base": Color(0.55, 0.20, 0.50),
		"disk_col": Color(0.66, 0.18, 0.62), "bud_col": Color(0.30, 0.38, 0.18), "seed_col": Color(0.90, 0.88, 0.82),
		"green": Color(0.24, 0.36, 0.16)}, true)
	for p: Dictionary in PHOTO_PLANTS:
		_add_photo(p)
	_add_leaves()


# --- Placement ---------------------------------------------------------------------------------

## Positions en taches (bruit) : un pré a ses coins de coquelicots, ses touffes de chardons. `patch` : part de la
## surface où l'espèce pousse (seuil pris sur la distribution du bruit, pas sur sa valeur).
static func _scatter(n: int, seed: int, rmin: float, patch: float) -> Array[Vector3]:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = seed
	noise.frequency = 0.35
	var samples: Array[float] = []
	for i: int in 2000:
		samples.append(noise.get_noise_2d(rng.randf_range(-RAYON, RAYON), rng.randf_range(-RAYON, RAYON)))
	samples.sort()
	var thr: float = samples[clampi(int((1.0 - patch) * samples.size()), 0, samples.size() - 1)]
	var out: Array[Vector3] = []
	var tries: int = 0
	while out.size() < n and tries < n * 40:
		tries += 1
		var r: float = lerpf(rmin, RAYON, pow(rng.randf(), 0.75))
		var a: float = rng.randf() * TAU
		var p: Vector3 = Vector3(sin(a) * r, 0.0, cos(a) * r)
		# Bords des taches adoucis : quelques pieds isolés en dehors.
		if noise.get_noise_2d(p.x, p.z) < thr - 0.08 * rng.randf():
			continue
		out.append(p)
	return out


func _new_mm(mesh: Mesh, pts: Array[Vector3], seed: int, scale: float, mat: ShaderMaterial, shadow: bool) -> void:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = pts.size()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed
	for i: int in pts.size():
		var s: float = scale * rng.randf_range(0.75, 1.25)
		var b: Basis = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.85, 1.15), s))
		mm.set_instance_transform(i, Transform3D(b, pts[i]))
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-RAYON - 1.0, -0.2, -RAYON - 1.0), Vector3(2.0 * RAYON + 2.0, 3.0, 2.0 * RAYON + 2.0))
	add_child(mi)


func _add_procedural(id: String, n: int, variants: int, builder: Callable, rmin: float, patch: float, params: Dictionary, shadow: bool) -> void:
	var sh: Shader = Shader.new()
	sh.code = FLORA_SHADER
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	for k: String in params:
		var v: Variant = params[k]
		mat.set_shader_parameter(k, Vector3(v.r, v.g, v.b) if v is Color else v)
	_mats.append(mat)
	var pts: Array[Vector3] = _scatter(n, hash(id), rmin, patch)
	for k: int in variants:
		var part: Array[Vector3] = []
		for i: int in range(k, pts.size(), variants):
			part.append(pts[i])
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = hash(id) + 31 * k
		_new_mm(builder.call(rng), part, hash(id) + k, 1.0, mat, shadow)


func _add_photo(p: Dictionary) -> void:
	var meshes: Array[ArrayMesh] = []
	# Les variantes trop lourdes (plus de 10 000 triangles : deux des cinq pissenlits) sont écartées.
	for m: ArrayMesh in load_photo_meshes(p.id):
		if m.surface_get_array_index_len(0) / 3 <= 10000:
			meshes.append(m)
	var tex: ImageTexture = _load_texture(p.id)
	if meshes.is_empty() or tex == null:
		push_warning("MeadowFlora : modèle absent : art/prairie/%s" % p.id)
		return
	var sh: Shader = Shader.new()
	sh.code = PHOTO_SHADER
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("tex", tex)
	mat.set_shader_parameter("flower_kind", p.kind)
	mat.set_shader_parameter("life", p.life)
	mat.set_shader_parameter("bloom", p.bloom)
	mat.set_shader_parameter("clock", p.clock)
	mat.set_shader_parameter("rest_h", p.rest)
	_mats.append(mat)
	var pts: Array[Vector3] = _scatter(p.n, hash(p.id), p.rmin, p.patch)
	# Les variantes plus lourdes ont moins de pieds.
	var weights: Array[float] = []
	var total: float = 0.0
	for m: ArrayMesh in meshes:
		var w: float = 1.0 / sqrt(maxf(float(m.surface_get_array_index_len(0)) / 3.0, 300.0))
		weights.append(w)
		total += w
	var start: int = 0
	for k: int in meshes.size():
		var cnt: int = pts.size() - start if k == meshes.size() - 1 else int(round(pts.size() * weights[k] / total))
		var part: Array[Vector3] = pts.slice(start, start + cnt)
		start += cnt
		if not part.is_empty():
			_new_mm(meshes[k], part, hash(p.id) + k, p.scale, mat, false)


func _add_leaves() -> void:
	var sh: Shader = Shader.new()
	sh.code = LEAF_SHADER
	leaf_mat = ShaderMaterial.new()
	leaf_mat.shader = sh
	_mats.append(leaf_mat)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# 3 x 3 sommets : bords relevés (la feuille sèche se recourbe).
	var L: float = 0.085
	var W: float = 0.05
	for j: int in 2:
		for i: int in 2:
			var q: Array[Vector2] = [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]
			for g: Vector2 in q:
				var u: float = g.x / 2.0
				var t: float = g.y / 2.0
				st.set_uv(Vector2(u, t))
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3((u - 0.5) * W, 0.008 * absf(u - 0.5) * 2.0 + 0.004 * sin(PI * t), (t - 0.5) * L))
	var mesh: ArrayMesh = st.commit()
	var n: int = 7000
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = n
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5150
	for i: int in n:
		# Disque unité (mis à l'échelle du houppier dans le shader), quelques feuilles emportées plus loin.
		var r: float = pow(rng.randf(), 0.6) * (1.0 if rng.randf() < 0.85 else 1.6)
		var a: float = rng.randf() * TAU
		var s: float = rng.randf_range(0.7, 1.3)
		var b: Basis = Basis(Vector3.UP, rng.randf() * TAU).rotated(Vector3(cos(a), 0.0, sin(a)), rng.randf_range(-0.25, 0.25)).scaled(Vector3(s, s, s))
		mm.set_instance_transform(i, Transform3D(b, Vector3(sin(a) * r, 0.0, cos(a) * r)))
		# x : rang d'apparition (les premières tombées restent), y : dispersion, z : teinte, w : empilement.
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.name = "FeuillesTombees"
	mi.multimesh = mm
	mi.material_override = leaf_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-40.0, -0.2, -40.0), Vector3(80.0, 0.5, 80.0))
	add_child(mi)


# --- Modèles photographiés ---------------------------------------------------------------------

## Maillages de godot/art/prairie/<id>.bin (format : scripts/prairie_assets.py).
static func load_photo_meshes(id: String) -> Array[ArrayMesh]:
	var out: Array[ArrayMesh] = []
	var f: FileAccess = FileAccess.open("res://art/prairie/%s.bin" % id, FileAccess.READ)
	if f == null:
		return out
	var nm: int = f.get_32()
	for k: int in nm:
		var nv: int = f.get_32()
		var ni: int = f.get_32()
		var pf: PackedFloat32Array = f.get_buffer(12 * nv).to_float32_array()
		var nf: PackedFloat32Array = f.get_buffer(12 * nv).to_float32_array()
		var uf: PackedFloat32Array = f.get_buffer(8 * nv).to_float32_array()
		var idx: PackedInt32Array = f.get_buffer(4 * ni).to_int32_array()
		var pos: PackedVector3Array = PackedVector3Array()
		var nor: PackedVector3Array = PackedVector3Array()
		var uv: PackedVector2Array = PackedVector2Array()
		pos.resize(nv)
		nor.resize(nv)
		uv.resize(nv)
		for i: int in nv:
			pos[i] = Vector3(pf[3 * i], pf[3 * i + 1], pf[3 * i + 2])
			nor[i] = Vector3(nf[3 * i], nf[3 * i + 1], nf[3 * i + 2])
			uv[i] = Vector2(uf[2 * i], uf[2 * i + 1])
		# glTF : faces dans le sens trigonométrique ; Godot : sens horaire.
		for i: int in range(0, ni, 3):
			var t: int = idx[i + 1]
			idx[i + 1] = idx[i + 2]
			idx[i + 2] = t
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = pos
		arrays[Mesh.ARRAY_NORMAL] = nor
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_INDEX] = idx
		var m: ArrayMesh = ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.append(m)
	return out


static func _load_texture(id: String) -> ImageTexture:
	var path: String = ProjectSettings.globalize_path("res://art/prairie").path_join(id + ".webp")
	if not FileAccess.file_exists(path):
		return null
	var img: Image = Image.load_from_file(path)
	if img == null or img.is_empty():
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


# --- Plantes calculées -------------------------------------------------------------------------

## Écrit un sommet : COLOR (g = hauteur relative, b = position sur le pétale), CUSTOM0 (centre de tête, partie).
class Geo:
	var st: SurfaceTool = SurfaceTool.new()
	var top: float = 1.0
	var part: float = 0.0
	var head: Vector3 = Vector3.ZERO
	## Décalage de floraison de la tête courante, en centaines de jours (±0,4) : ajouté à la partie (CUSTOM0.w).
	var delay: float = 0.0

	func _init(height: float) -> void:
		top = height
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)

	func v(p: Vector3, pt: float = 0.0) -> void:
		st.set_color(Color(0.0, clampf(p.y / top, 0.0, 1.0), pt, 1.0))
		st.set_custom(0, Color(head.x, head.y, head.z, part + (delay if part > 0.5 and part < 4.5 else 0.0)))
		st.add_vertex(p)

	func tri(a: Vector3, b: Vector3, c: Vector3, ta: float = 0.0, tb: float = 0.0, tc: float = 0.0) -> void:
		v(a, ta)
		v(b, tb)
		v(c, tc)

	## Ruban le long de `pts` (largeurs `w`), face orientée par `side` ; `pt` : coordonnée le long (pour les pétales).
	func ribbon(pts: Array[Vector3], w: Array[float], side: Vector3) -> void:
		for j: int in pts.size() - 1:
			var t0: float = float(j) / float(pts.size() - 1)
			var t1: float = float(j + 1) / float(pts.size() - 1)
			var a0: Vector3 = pts[j] - side * w[j]
			var b0: Vector3 = pts[j] + side * w[j]
			var a1: Vector3 = pts[j + 1] - side * w[j + 1]
			var b1: Vector3 = pts[j + 1] + side * w[j + 1]
			tri(a0, b0, b1, t0, t0, t1)
			tri(a0, b1, a1, t0, t1, t1)

	## Tige : deux rubans croisés.
	func stem(pts: Array[Vector3], w0: float, w1: float) -> void:
		var w: Array[float] = []
		for j: int in pts.size():
			w.append(lerpf(w0, w1, float(j) / float(pts.size() - 1)))
		ribbon(pts, w, Vector3.RIGHT)
		ribbon(pts, w, Vector3.BACK)

	## Ovoïde (bouton, capsule, involucre) : `rings` anneaux de `sides` côtés, rayons `radii` le long de l'axe.
	func lathe(base: Vector3, axis: Vector3, length: float, radii: Array[float], sides: int = 6) -> void:
		var ax: Vector3 = axis.normalized()
		var u: Vector3 = ax.cross(Vector3.FORWARD if absf(ax.y) > 0.9 else Vector3.UP).normalized()
		var w: Vector3 = ax.cross(u)
		var n: int = radii.size()
		for j: int in n - 1:
			for k: int in sides:
				var a0: float = TAU * k / sides
				var a1: float = TAU * (k + 1) / sides
				var c0: Vector3 = base + ax * (length * j / (n - 1))
				var c1: Vector3 = base + ax * (length * (j + 1) / (n - 1))
				var p00: Vector3 = c0 + (u * cos(a0) + w * sin(a0)) * radii[j]
				var p01: Vector3 = c0 + (u * cos(a1) + w * sin(a1)) * radii[j]
				var p10: Vector3 = c1 + (u * cos(a0) + w * sin(a0)) * radii[j + 1]
				var p11: Vector3 = c1 + (u * cos(a1) + w * sin(a1)) * radii[j + 1]
				tri(p00, p01, p11)
				tri(p00, p11, p10)

	## Pétale : de la base `at` vers `dir`, profil de largeurs `prof` (multiplié par `width`), creusé de `cup`.
	func petal(at: Vector3, dir: Vector3, length: float, width: float, prof: Array[float], cup: float = 0.0) -> void:
		var d: Vector3 = dir.normalized()
		var side: Vector3 = d.cross(Vector3.UP).normalized()
		if side.length() < 0.1:
			side = Vector3.RIGHT
		var up: Vector3 = side.cross(d).normalized()
		var n: int = prof.size()
		for j: int in n - 1:
			var t0: float = float(j) / float(n - 1)
			var t1: float = float(j + 1) / float(n - 1)
			var m0: Vector3 = at + d * length * t0
			var m1: Vector3 = at + d * length * t1
			var w0: float = prof[j] * width
			var w1: float = prof[j + 1] * width
			# Les bords remontent (coupe) : le pétale forme un bol.
			var e0: Vector3 = up * cup * w0
			var e1: Vector3 = up * cup * w1
			tri(m0 - side * w0 + e0, m0, m1, t0, t0, t1)
			tri(m0 - side * w0 + e0, m1, m1 - side * w1 + e1, t0, t1, t1)
			tri(m0, m0 + side * w0 + e0, m1 + side * w1 + e1, t0, t0, t1)
			tri(m0, m1 + side * w1 + e1, m1, t0, t1, t1)

	## Fleuron en entonnoir (bleuet) : tube étroit qui s'évase, bouche découpée en `teeth` dents pointues.
	func floret(at: Vector3, dir: Vector3, length: float, mouth: float, teeth: int) -> void:
		var d: Vector3 = dir.normalized()
		var side: Vector3 = d.cross(Vector3.UP).normalized()
		if side.length() < 0.1:
			side = Vector3.RIGHT
		var up: Vector3 = side.cross(d).normalized()
		# Le tube : un pétale creusé dont la largeur croît jusqu'à la bouche.
		petal(at, d, length * 0.75, mouth, [0.1, 0.18, 0.35, 0.65, 1.0], 0.9)
		var m: Vector3 = at + d * length * 0.75
		for k: int in teeth:
			var u0: float = -1.0 + 2.0 * k / teeth
			var u1: float = -1.0 + 2.0 * (k + 1) / teeth
			var um: float = (u0 + u1) * 0.5
			var curl: float = 0.9 * mouth
			var p0: Vector3 = m + side * u0 * mouth + up * curl * absf(u0)
			var p1: Vector3 = m + side * u1 * mouth + up * curl * absf(u1)
			var tip: Vector3 = m + d * length * 0.25 + side * um * mouth * 1.3 + up * curl * absf(um) * 1.2
			tri(p0, p1, tip, 0.75, 0.75, 1.0)

	## Feuille découpée (lobes en dents de scie) le long d'une courbe arquée.
	func lobed_leaf(at: Vector3, az: float, length: float, width: float, rise: float, lobes: int, depth: float) -> void:
		var d: Vector3 = Vector3(sin(az), 0.0, cos(az))
		var side: Vector3 = Vector3(cos(az), 0.0, -sin(az))
		var pts: Array[Vector3] = []
		var w: Array[float] = []
		var n: int = lobes * 2 + 2
		for j: int in n + 1:
			var t: float = float(j) / float(n)
			pts.append(at + d * length * t + Vector3.UP * (rise * sin(PI * t * 0.8)))
			var lobe: float = 1.0 - depth * float(j % 2)
			w.append(width * sin(PI * minf(t * 1.1, 1.0)) * lobe + 0.001)
		ribbon(pts, w, side)

	func commit() -> ArrayMesh:
		st.generate_normals()
		return st.commit()


## Herbes hautes : touffe de feuilles longues et arquées, 2 à 4 tiges à panicule (dactyle, fromental).
static func _grass_clump(rng: RandomNumberGenerator) -> ArrayMesh:
	var top: float = rng.randf_range(0.5, 0.8)
	var g: Geo = Geo.new(top)
	g.part = 5.0
	for k: int in 12:
		var a: float = rng.randf() * TAU
		var out: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var h: float = rng.randf_range(0.25, 0.5)
		var lean: float = rng.randf_range(0.3, 0.9)
		var pts: Array[Vector3] = []
		var w: Array[float] = []
		for j: int in 5:
			var t: float = j / 4.0
			pts.append(out * (0.01 + lean * h * t * t) + Vector3.UP * h * (t - 0.3 * lean * t * t))
			w.append(0.004 * (1.0 - t) + 0.0005)
		g.ribbon(pts, w, Vector3(-out.z, 0.0, out.x))
	for s: int in rng.randi_range(2, 4):
		var a: float = rng.randf() * TAU
		var tip: Vector3 = Vector3(cos(a) * 0.06, top * rng.randf_range(0.8, 1.0), sin(a) * 0.06)
		g.part = 0.0
		g.stem([Vector3.ZERO, tip * 0.5 + Vector3(0, 0.02, 0), tip], 0.0016, 0.0009)
		# Panicule : épillets en petits pétales le long du sommet (partie 1 en fleur, 3 ensuite : le cœur reste).
		g.head = tip
		for e: int in 9:
			var t: float = e / 8.0
			var at: Vector3 = tip - Vector3(0, 0.12 * t, 0) + Vector3(cos(a), 0, sin(a)) * 0.004 * t
			var ea: float = rng.randf() * TAU
			var dir: Vector3 = Vector3(cos(ea) * 0.5, 0.8, sin(ea) * 0.5)
			g.part = 3.0
			g.petal(at, dir, 0.014 * (1.0 - 0.4 * t), 0.0035, [0.3, 1.0, 0.8, 0.0])
			g.part = 1.0
			g.petal(at + dir.normalized() * 0.006, dir + Vector3(0, 0.3, 0), 0.006, 0.002, [0.4, 1.0, 0.0])
	return g.commit()


## Tige feuillée commune aux fleurs simples ; renvoie le sommet (centre de la tête).
static func _flower_stem(g: Geo, rng: RandomNumberGenerator, h: float, leaf_len: float, leaf_w: float, lobes: int, depth: float) -> Vector3:
	var bend: Vector3 = Vector3(rng.randf_range(-0.05, 0.05), 0.0, rng.randf_range(-0.05, 0.05))
	var tip: Vector3 = Vector3.UP * h + bend
	g.part = 5.0
	for k: int in 5:
		g.lobed_leaf(Vector3.ZERO, TAU * k / 5.0 + rng.randf() * 0.6, leaf_len, leaf_w, 0.02, lobes, depth)
	g.part = 0.0
	g.stem([Vector3.ZERO, Vector3.UP * h * 0.5 + bend * 0.3, tip], 0.0022, 0.0014)
	for k: int in 2:
		var y: float = h * (0.2 + 0.2 * k)
		g.lobed_leaf(Vector3.UP * y + bend * (y / h), rng.randf() * TAU, leaf_len * 0.55, leaf_w * 0.6, 0.03, maxi(lobes - 1, 1), depth)
	return tip


## Coquelicot : 4 pétales larges en coupe, tache noire à la base ; bouton ovoïde, capsule en urne.
static func _poppy(rng: RandomNumberGenerator) -> ArrayMesh:
	var h: float = rng.randf_range(0.32, 0.55)
	var g: Geo = Geo.new(h + 0.04)
	var tip: Vector3 = _flower_stem(g, rng, h, 0.09, 0.016, 3, 0.6)
	g.head = tip
	g.part = 1.0
	var a0: float = rng.randf() * TAU
	for k: int in 4:
		var a: float = a0 + TAU * k / 4.0 + (0.0 if k % 2 == 0 else 0.15)
		g.petal(tip, Vector3(cos(a), 0.6, sin(a)), 0.042, 0.03, [0.35, 0.8, 1.0, 0.95, 0.6, 0.0], 0.45)
	g.part = 3.0
	g.lathe(tip - Vector3(0, 0.002, 0), Vector3.UP, 0.012, [0.004, 0.0055, 0.0045, 0.0])
	g.part = 2.0
	g.lathe(tip - Vector3(0, 0.006, 0), Vector3(0.3, 1.0, 0.0), 0.02, [0.003, 0.007, 0.006, 0.0])
	g.part = 4.0
	g.lathe(tip - Vector3(0, 0.004, 0), Vector3.UP, 0.016, [0.003, 0.006, 0.0065, 0.004, 0.0])
	return g.commit()


## Bleuet (d'après un modèle 3D de bleuet et des photos) : tige ramifiée à feuilles étroites gris-vert, chaque
## rameau finit par une tête : involucre ovoïde, une couronne d'une dizaine de fleurons en entonnoir évasés et dentés,
## d'autres plus courts et plus droits au-dessus, un cœur violet sombre. Les têtes fleurissent à des dates décalées.
static func _cornflower(rng: RandomNumberGenerator) -> ArrayMesh:
	var h: float = rng.randf_range(0.4, 0.7)
	var g: Geo = Geo.new(h + 0.03)
	g.part = 5.0
	for k: int in 4:
		g.lobed_leaf(Vector3.ZERO, TAU * k / 4.0 + rng.randf() * 0.6, 0.09, 0.006, 0.03, 2, 0.4)
	var lean: Vector3 = Vector3(rng.randf_range(-0.06, 0.06), 0.0, rng.randf_range(-0.06, 0.06))
	var tips: Array[Vector3] = []
	var main_tip: Vector3 = Vector3.UP * h + lean
	g.part = 0.0
	g.stem([Vector3.ZERO, Vector3.UP * h * 0.5 + lean * 0.3, main_tip], 0.0022, 0.0013)
	tips.append(main_tip)
	for b: int in rng.randi_range(2, 4):
		var y: float = h * rng.randf_range(0.35, 0.7)
		var base: Vector3 = Vector3.UP * y + lean * (y / h)
		var a: float = rng.randf() * TAU
		var len: float = h * rng.randf_range(0.3, 0.5)
		var end: Vector3 = base + Vector3(cos(a) * len * 0.45, len, sin(a) * len * 0.45)
		g.stem([base, (base + end) * 0.5 + Vector3(cos(a), 0, sin(a)) * 0.015, end], 0.0013, 0.0009)
		tips.append(end)
	# Feuilles de tige : linéaires, étroites.
	for k: int in 5:
		var y: float = h * rng.randf_range(0.1, 0.6)
		g.lobed_leaf(Vector3.UP * y + lean * (y / h), rng.randf() * TAU, rng.randf_range(0.05, 0.09), 0.0028, 0.03, 1, 0.0)
	for t: Vector3 in tips:
		g.head = t
		g.delay = rng.randf_range(-0.25, 0.25)
		g.part = 6.0
		g.lathe(t - Vector3(0, 0.014, 0), Vector3.UP, 0.015, [0.002, 0.0055, 0.0062, 0.0045])
		g.part = 2.0
		g.lathe(t - Vector3(0, 0.002, 0), Vector3.UP, 0.007, [0.0042, 0.0035, 0.0])
		g.part = 1.0
		var n: int = rng.randi_range(9, 12)
		var a0: float = rng.randf() * TAU
		for k: int in n:
			var a: float = a0 + TAU * k / n + rng.randf_range(-0.12, 0.12)
			g.floret(t, Vector3(cos(a), rng.randf_range(0.25, 0.55), sin(a)), rng.randf_range(0.018, 0.024), 0.0045, 5)
		for k: int in 5:
			var a: float = a0 + TAU * (k + 0.5) / 5.0
			g.floret(t, Vector3(cos(a) * 0.5, 1.0, sin(a) * 0.5), 0.012, 0.003, 4)
		g.part = 3.0
		g.lathe(t - Vector3(0, 0.001, 0), Vector3.UP, 0.006, [0.0045, 0.0035, 0.0])
		for k: int in 7:
			var a: float = TAU * k / 7.0
			g.petal(t + Vector3(0, 0.003, 0), Vector3(cos(a) * 0.4, 1.0, sin(a) * 0.4), 0.007, 0.0006, [1.0, 0.6, 0.0])
		g.part = 4.0
		g.lathe(t - Vector3(0, 0.002, 0), Vector3.UP, 0.009, [0.005, 0.006, 0.003, 0.0])
		g.delay = 0.0
	return g.commit()


## Marguerite : une vingtaine de ligules blanches étalées, cœur jaune bombé.
static func _daisy(rng: RandomNumberGenerator) -> ArrayMesh:
	var h: float = rng.randf_range(0.35, 0.6)
	var g: Geo = Geo.new(h + 0.02)
	var tip: Vector3 = _flower_stem(g, rng, h, 0.06, 0.008, 4, 0.5)
	g.head = tip
	g.part = 1.0
	for k: int in 20:
		var a: float = TAU * k / 20.0 + rng.randf() * 0.1
		g.petal(tip, Vector3(cos(a), 0.12, sin(a)), 0.028, 0.0045, [0.5, 1.0, 1.0, 0.9, 0.0], 0.1)
	g.part = 3.0
	g.lathe(tip - Vector3(0, 0.002, 0), Vector3.UP, 0.006, [0.010, 0.009, 0.0], 8)
	g.part = 2.0
	g.lathe(tip - Vector3(0, 0.004, 0), Vector3.UP, 0.008, [0.004, 0.006, 0.0])
	return g.commit()


## Chardon commun : grande rosette épineuse, tige ramifiée, capitules en urne épineuse surmontés d'une brosse pourpre
## (puis d'une houppe blanche de graines).
static func _thistle(rng: RandomNumberGenerator) -> ArrayMesh:
	var h: float = rng.randf_range(0.8, 1.3)
	var g: Geo = Geo.new(h + 0.06)
	g.part = 5.0
	for k: int in 7:
		g.lobed_leaf(Vector3.ZERO, TAU * k / 7.0 + rng.randf() * 0.4, rng.randf_range(0.18, 0.28), 0.03, 0.05, 6, 0.75)
	g.part = 0.0
	var tip: Vector3 = Vector3(rng.randf_range(-0.05, 0.05), h, rng.randf_range(-0.05, 0.05))
	g.stem([Vector3.ZERO, tip * 0.5, tip], 0.006, 0.003)
	var heads: Array[Vector3] = [tip]
	for b: int in rng.randi_range(2, 4):
		var y: float = h * rng.randf_range(0.55, 0.85)
		var a: float = rng.randf() * TAU
		var base: Vector3 = tip * (y / h)
		var end: Vector3 = base + Vector3(cos(a) * 0.12, h * 0.15, sin(a) * 0.12)
		g.part = 0.0
		g.stem([base, (base + end) * 0.5 + Vector3(0, 0.02, 0), end], 0.003, 0.002)
		g.lobed_leaf(base, a + 0.8, 0.12, 0.02, 0.04, 4, 0.75)
		heads.append(end)
	for hd: Vector3 in heads:
		g.head = hd
		g.delay = rng.randf_range(-0.2, 0.2)
		g.part = 6.0
		g.lathe(hd - Vector3(0, 0.028, 0), Vector3.UP, 0.03, [0.004, 0.014, 0.015, 0.010])
		# Épines de l'involucre.
		for k: int in 8:
			var a: float = TAU * k / 8.0
			var at: Vector3 = hd - Vector3(0, 0.012, 0) + Vector3(cos(a), 0, sin(a)) * 0.014
			g.petal(at, Vector3(cos(a), 0.6, sin(a)), 0.012, 0.0015, [1.0, 0.0])
		g.part = 1.0
		for k: int in 14:
			var a: float = TAU * k / 14.0
			g.petal(hd, Vector3(cos(a) * 0.35, 1.0, sin(a) * 0.35), 0.022, 0.005, [1.0, 1.0, 0.8, 0.0])
		g.part = 4.0
		for k: int in 12:
			var a: float = TAU * k / 12.0
			g.petal(hd, Vector3(cos(a) * 0.8, 1.0, sin(a) * 0.8), 0.03, 0.008, [0.5, 1.0, 1.0, 0.0], 0.2)
	return g.commit()


# --- Réglages depuis Landscape / main ----------------------------------------------------------

func set_param(key: StringName, value: Variant) -> void:
	for m: ShaderMaterial in _mats:
		m.set_shader_parameter(key, value)


func set_ground(vigor: float, dryness: float, frost: float, snow: float) -> void:
	set_param(&"vigor", vigor)
	set_param(&"dryness", dryness)
	set_param(&"frost", frost)
	set_param(&"snow", snow)


## Pas de fleurs des champs sur le dallage ni en sous-bois ; les feuilles tombées restent en sous-bois.
func set_hide(flowers: float, leaves: float) -> void:
	for m: ShaderMaterial in _mats:
		m.set_shader_parameter(&"hide", leaves if m == leaf_mat else flowers)


## Jour de l'année ; litière : part au sol, décomposition 0..1, couleur d'automne, rayon du houppier.
func set_season(doy: float, litter: float, decay: float, leaf_col: Color, crown_r: float) -> void:
	set_param(&"doy", doy)
	leaf_mat.set_shader_parameter(&"amount", litter)
	leaf_mat.set_shader_parameter(&"decay", decay)
	leaf_mat.set_shader_parameter(&"leaf_col", Vector3(leaf_col.r, leaf_col.g, leaf_col.b))
	leaf_mat.set_shader_parameter(&"crown_r", maxf(crown_r, 0.3))
