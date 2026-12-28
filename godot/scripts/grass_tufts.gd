class_name GrassTufts
extends MultiMeshInstance3D
## Herbe en relief autour de la plante : des touffes de brins en 3D (MultiMesh), sur le dessus de la motte et sur le pré
## proche, là où le pré peint seul se lisait comme du papier plat. Même couleur que le pré (Landscape, SoilBlock
## TOP_GLSL : saison, sécheresse, givre, neige), balancée par le vent du jeu (WindSway : figée en pause).
##
## Les touffes sont semées une fois sur un disque de RAYON mètres (graine fixe) ; le shader cache celles de la coupe :
## sur le pré, la moitié tournée vers la caméra (comme Landscape) ; sur la motte, le coin ouvert (SoilBlock.wedge_*).
## Elles s'effacent au-delà de `fade_far`, rapetissent sous la neige et en hiver, et disparaissent sur le dallage de la
## serre et en sous-bois (le sol de feuilles).
## Hauteur : 6 à 14 cm, une pelouse tondue de jardin ou de verger (réglage du rendu, à l'œil, [à sourcer]).

const RAYON: float = 7.0
const TOUFFES: int = 6000
const BRINS: int = 5

const SHADER: String = """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float vigor = 1.0;
uniform float fresh = 0.5;
uniform float dryness = 0.0;
uniform float frost = 0.0;
uniform float snow = 0.0;
uniform float hide = 0.0;        // 1 : pas d'herbe (dallage de la serre, sous-bois)
uniform float hole_r = 1.0;      // rayon de la motte
uniform vec2 to_cam = vec2(0.0, 1.0);
uniform float wedge_dir = 0.45;
uniform float wedge_w = 1.9;
uniform float fade_far = 6.0;
varying float tip;
varying float shade;
""" + WindSway.GLSL + """
float h11(float x) { return fract(sin(x * 91.3458) * 47453.5453); }
void vertex() {
	vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 p = o.xz;
	float r = length(p);
	float a = atan(p.x, p.y);
	bool cut = r > hole_r ? dot(p, to_cam) > 0.0 : abs(mod(a - wedge_dir + 3.14159265, 6.2831853) - 3.14159265) < wedge_w * 0.5;
	float keep = (cut ? 0.0 : 1.0) * (1.0 - hide) * (1.0 - smoothstep(fade_far * 0.6, fade_far, r));
	// Hiver (herbe rase et sèche) et neige (enfouie) : moins haute.
	float h = keep * mix(0.55, 1.0, vigor) * (1.0 - 0.85 * snow);
	tip = COLOR.g;
	shade = COLOR.r;
	vec3 v = VERTEX * vec3(1.0, h, 1.0);
	// Le vent couche un peu les pointes (frémissement du jeu, figé en pause).
	float gust = clamp(wind_b.z / 0.0075, 0.0, 3.0);
	float sway = 0.012 * gust * tip * tip * sin(wind_b.w * 0.8 + o.x * 1.7 + o.z * 1.3);
	v.xz += wind_a.xy * sway * 3.0;
	VERTEX = v;
	if (keep <= 0.0) {
		VERTEX = vec3(0.0);
	}
}
void fragment() {
	vec3 deep = vec3(0.10, 0.22, 0.06);
	vec3 bright = vec3(0.20, 0.37, 0.10);
	vec3 grass = mix(deep, bright, clamp(fresh + (shade - 0.5) * 0.5, 0.0, 1.0));
	grass = mix(vec3(0.27, 0.25, 0.14), grass, vigor);
	grass = mix(grass, vec3(0.46, 0.38, 0.19), dryness);
	// Pied à l'ombre des autres brins, pointe plus claire et un peu jaunie.
	vec3 col = grass * mix(0.6, 1.15, tip);
	col = mix(col, col * vec3(1.15, 1.1, 0.7), 0.25 * tip * tip);
	col = mix(col, vec3(0.86, 0.90, 0.94), max(frost * 0.6 * tip, snow * 0.8));
	ALBEDO = col;
	ROUGHNESS = 0.9;
	BACKLIGHT = col * 0.25;
}
"""

var mat: ShaderMaterial


func _ready() -> void:
	name = "HerbeEnRelief"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sh: Shader = Shader.new()
	sh.code = SHADER
	mat = ShaderMaterial.new()
	mat.shader = sh
	material_override = mat
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _tuft_mesh()
	mm.instance_count = TOUFFES
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 424242
	for i: int in TOUFFES:
		# Plus serrées près de la plante, là où la caméra s'approche.
		var r: float = RAYON * pow(rng.randf(), 0.8)
		var a: float = rng.randf() * TAU
		var s: float = rng.randf_range(0.7, 1.3)
		var b: Basis = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.2), s))
		mm.set_instance_transform(i, Transform3D(b, Vector3(sin(a) * r, 0.0, cos(a) * r)))
	multimesh = mm
	custom_aabb = AABB(Vector3(-RAYON, -0.1, -RAYON), Vector3(2.0 * RAYON, 0.4, 2.0 * RAYON))


## Une touffe : BRINS brins arqués et effilés depuis un pied commun (couleur : r = teinte du brin, g = hauteur 0..1).
static func _tuft_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for k: int in BRINS:
		var a: float = TAU * (float(k) + rng.randf() * 0.6) / float(BRINS)
		var out: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var side: Vector3 = Vector3(-sin(a), 0.0, cos(a))
		var h: float = rng.randf_range(0.06, 0.14)
		var lean: float = rng.randf_range(0.15, 0.55)
		var w: float = rng.randf_range(0.0035, 0.006)
		var tint: float = rng.randf()
		var base: Vector3 = out * rng.randf_range(0.0, 0.025)
		var pts: Array[Vector3] = []
		var segs: int = 3
		for j: int in segs + 1:
			var t: float = float(j) / float(segs)
			pts.append(base + out * (lean * h * t * t) + Vector3.UP * (h * (t - 0.25 * lean * t * t)))
		for j: int in segs:
			var t0: float = float(j) / float(segs)
			var t1: float = float(j + 1) / float(segs)
			var w0: float = w * (1.0 - t0)
			var w1: float = w * (1.0 - t1) + 0.0004
			var c0: Color = Color(tint, t0, 0.0)
			var c1: Color = Color(tint, t1, 0.0)
			st.set_color(c0); st.add_vertex(pts[j] - side * w0)
			st.set_color(c0); st.add_vertex(pts[j] + side * w0)
			st.set_color(c1); st.add_vertex(pts[j + 1] + side * w1)
			st.set_color(c0); st.add_vertex(pts[j] - side * w0)
			st.set_color(c1); st.add_vertex(pts[j + 1] + side * w1)
			st.set_color(c1); st.add_vertex(pts[j + 1] - side * w1)
	st.generate_normals()
	return st.commit()


func set_ground(vigor: float, fresh: float, dryness: float, frost: float, snow: float) -> void:
	mat.set_shader_parameter("vigor", vigor)
	mat.set_shader_parameter("fresh", fresh)
	mat.set_shader_parameter("dryness", dryness)
	mat.set_shader_parameter("frost", frost)
	mat.set_shader_parameter("snow", snow)
