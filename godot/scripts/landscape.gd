class_name Landscape
extends Node3D
## The ground around the soil plug: a meadow at soil-surface height that runs from the plug to the painted
## horizon (Backdrop), so the plant stands in a landscape instead of an island in the void.
##
## The landscape is shown CUT, like the plug: the half toward the camera is removed along a line through the
## trunk, perpendicular to the view, so the cut faces of the plug (horizons, roots) stay in sight; below the cut
## is the dark "section" ground of the Backdrop. The far ground fades into the painting. Same grass as the top
## of the plug (SoilBlock TOP_GLSL: season, dryness, frost, litter), plus a ground type per category: mown grass
## (garden, orchard), forest litter (forest trees).

const SIZE: float = 400.0
const SHADER: String = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert, specular_disabled;
uniform float vigor = 1.0;
uniform float fresh = 0.5;
uniform float dryness = 0.0;
uniform float litter = 0.0;
uniform float decay = 0.0;      // feuilles tombées : 0 fraîches, 1 retournées à la terre
uniform float crown_r = 2.0;
uniform float frost = 0.0;
uniform float snow = 0.0;
uniform float forest = 0.0;     // 0 = grass, 1 = forest floor
uniform float paved = 0.0;      // 1 = the stone paving of the greenhouse
uniform float hole_r = 1.0;     // the plug's own top is drawn by SoilBlock
uniform vec2 to_cam = vec2(0.0, 1.0);
uniform float rim[32];          // bord irrégulier de la motte (SoilBlock.rim_samples), par secteur
uniform float fade_near = 18.0;
uniform float fade_far = 70.0;
uniform float cut_soft = 0.04;
varying vec3 wpos;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = wpos.xz;
	float r = length(p);
	// Le pré s'arrête au bord réel de la motte (irrégulier) : un trou rond laissait voir la peinture du fond entre les
	// deux. Même convention que SoilBlock._sample (azimut atan(x, z), secteur 0 centré sur +x).
	float az = mod(1.5707963 - atan(p.x, p.y), 6.2831853) / 6.2831853 * 32.0 - 0.5;
	int i0 = int(floor(az));
	float fr = az - float(i0);
	i0 = (i0 + 32) % 32;
	float rim_r = rim[0] > 0.0 ? mix(rim[i0], rim[(i0 + 1) % 32], fr) : hole_r;
	if (r < rim_r - 0.01) discard;
	// The cut: nothing on the camera's side of the line through the trunk.
	if (dot(p, to_cam) > 0.0) discard;
	float patch = vn(p * 0.7) * 0.6 + vn(p * 2.3) * 0.4;
	float far_patch = vn(p * 0.08);
	float blades = vn(p * vec2(38.0, 31.0)) * 0.6 + vn(p * 90.0) * 0.4;
	vec3 deep = vec3(0.10, 0.22, 0.06);
	vec3 bright = vec3(0.20, 0.37, 0.10);
	vec3 grass = mix(deep, bright, clamp(fresh + (patch - 0.5) * 0.6 + (far_patch - 0.5) * 0.4, 0.0, 1.0));
	grass = mix(vec3(0.27, 0.25, 0.14), grass, vigor);
	grass = mix(grass, vec3(0.46, 0.38, 0.19) * (0.85 + 0.3 * patch), dryness);
	vec3 col = grass * (0.80 + 0.40 * blades);
	// Un pré n'est pas uniforme : touffes plus sombres (herbe haute, ombre au pied), plages de trèfle plus claires,
	// rares coins de terre nue ; le grain s'efface au loin (sinon un moiré).
	float tuss = smoothstep(0.55, 0.85, vn(p * 4.1) * 0.7 + vn(p * 11.0) * 0.3);
	float clover = smoothstep(0.62, 0.8, vn(p * 1.6 + 7.3));
	float bare = smoothstep(0.82, 0.92, vn(p * 0.9 + 3.1)) * (1.0 - forest);
	col *= 1.0 - 0.28 * tuss;
	// Vert moyen d'un pré au soleil (le pré se lisait vert pâle, presque blanc, à côté de l'herbe en relief).
	col *= 0.72;
	col = mix(col, col * vec3(0.92, 1.12, 0.95), clover * 0.6);
	col = mix(col, vec3(0.30, 0.24, 0.15) * (0.8 + 0.4 * blades), bare * 0.55 * (1.0 - dryness * 0.5));
	// Forest floor: moss and old leaves, more litter.
	vec3 floor_c = mix(vec3(0.22, 0.17, 0.09), vec3(0.16, 0.24, 0.09), vn(p * 1.3));
	col = mix(col, floor_c * (0.8 + 0.4 * blades), forest * 0.75);
	float under = smoothstep(crown_r * (1.5 + 0.6 * decay) + 1.0, crown_r * 0.3, r);
	col = mix(col, col * vec3(1.15, 0.78, 0.50), clamp(litter * (0.35 + 0.65 * under) + forest * 0.3, 0.0, 1.0) * 0.45);
	// Feuilles qui pourrissent l'hiver : sous le houppier (un peu plus large à mesure qu'elles se dispersent) le sol
	// fonce vers la couleur de la terre, puis l'herbe reprend au printemps.
	col = mix(col, vec3(0.13, 0.095, 0.06) * (0.8 + 0.4 * blades), litter * decay * under * 0.55);
	col = mix(col, vec3(0.86, 0.90, 0.94) * (0.9 + 0.1 * blades), max(frost * 0.72, snow * (0.75 + 0.25 * patch)));
	// Greenhouse: light stone slabs (about 1.2 m x 0.8 m) with pale joints, no frost, no litter.
	vec2 slab = p / vec2(1.2, 0.8);
	slab.x += floor(slab.y) * 0.5;
	vec2 sf = fract(slab);
	float joint = 1.0 - smoothstep(0.0, 0.035, min(min(sf.x, 1.0 - sf.x) * 1.2, min(sf.y, 1.0 - sf.y) * 0.8));
	vec3 stone = mix(vec3(0.80, 0.74, 0.64), vec3(0.88, 0.83, 0.74), h21(floor(slab))) * (0.92 + 0.08 * vn(p * 3.0));
	stone = mix(stone, vec3(0.62, 0.56, 0.48), joint * 0.6);
	col = mix(col, stone, paved);
	// The cut edge reads as a thin dark line; far away the ground melts into the painting.
	float d = -dot(p, to_cam);
	col *= 0.55 + 0.45 * smoothstep(0.0, cut_soft * 4.0, d);
	ALBEDO = col;
	ROUGHNESS = 1.0;
	ALPHA = 1.0 - smoothstep(fade_near, fade_far, r);
}
"""

var mat: ShaderMaterial
var mesh_i: MeshInstance3D
## Herbe en relief près de la motte (GrassTufts).
var grass: GrassTufts
## Herbes hautes, fleurs des champs et feuilles tombées (MeadowFlora).
var flora: MeadowFlora
var _forest: float = 0.0
var _paved: float = 0.0


func _ready() -> void:
	mesh_i = MeshInstance3D.new()
	mesh_i.name = "LandscapeGround"
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(SIZE, SIZE)
	pm.subdivide_width = 8
	pm.subdivide_depth = 8
	mesh_i.mesh = pm
	mesh_i.position = Vector3(0.0, -0.004, 0.0)  # just under the plug's top: no z-fighting at the rim
	var sh: Shader = Shader.new()
	sh.code = SHADER
	mat = ShaderMaterial.new()
	mat.shader = sh
	mesh_i.material_override = mat
	mesh_i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh_i)
	grass = GrassTufts.new()
	add_child(grass)
	flora = MeadowFlora.new()
	add_child(flora)


func set_ground(vigor: float, fresh: float, dryness: float, litter: float, frost: float, snow: float) -> void:
	mat.set_shader_parameter("vigor", vigor)
	mat.set_shader_parameter("fresh", fresh)
	mat.set_shader_parameter("dryness", dryness)
	mat.set_shader_parameter("litter", litter)
	mat.set_shader_parameter("frost", frost)
	mat.set_shader_parameter("snow", snow)
	grass.set_ground(vigor, fresh, dryness, frost, snow)
	flora.set_ground(vigor, dryness, frost, snow)


## Feuilles tombées (part au sol, décomposition, couleur d'automne) et jour de l'année des fleurs des champs.
func set_season(doy: float, litter: float, decay: float, leaf_col: Color, crown_r: float) -> void:
	mat.set_shader_parameter("decay", decay)
	mat.set_shader_parameter("crown_r", crown_r)
	flora.set_season(doy, litter, decay, leaf_col, crown_r)


func _update_hide() -> void:
	grass.mat.set_shader_parameter("hide", maxf(_paved, _forest * 0.85))
	flora.set_hide(maxf(_paved, _forest), _paved)


func set_forest(v: float) -> void:
	mat.set_shader_parameter("forest", v)
	_forest = v
	_update_hide()


## 1 : le dallage de la grande serre (mode libre, plante à l'abri).
func set_paved(v: float) -> void:
	mat.set_shader_parameter("paved", v)
	_paved = v
	_update_hide()


## The plug's rim (the landscape starts there) and the view distance (where it fades into the painting).
## Near the plug the ground is 3-D (it takes the tree's shadow); farther it fades into the painted meadow.
func set_extent(hole_r: float, view_dist: float) -> void:
	mat.set_shader_parameter("hole_r", maxf(hole_r * 0.96, 0.1))
	mat.set_shader_parameter("fade_near", maxf(hole_r * 1.3, view_dist * 0.35))
	mat.set_shader_parameter("fade_far", maxf(hole_r * 3.5, view_dist * 1.2))
	grass.mat.set_shader_parameter("hole_r", hole_r)
	grass.mat.set_shader_parameter("fade_far", clampf(maxf(hole_r * 2.5, view_dist * 0.6), 2.0, GrassTufts.RAYON))
	flora.set_param(&"hole_r", hole_r)
	flora.set_param(&"fade_far", clampf(maxf(hole_r * 2.5, view_dist * 0.7), 2.5, MeadowFlora.RAYON))


## Bord de la motte par secteur (SoilBlock.rim_samples) : le pré commence là.
func set_rim(samples: PackedFloat32Array) -> void:
	if samples.size() == 32:
		mat.set_shader_parameter("rim", samples)


## Le coin ouvert de la motte (SoilBlock.wedge_dir, wedge_width) : pas d'herbe dans la coupe.
func set_wedge(dir_rad: float, width_rad: float) -> void:
	grass.mat.set_shader_parameter("wedge_dir", dir_rad)
	grass.mat.set_shader_parameter("wedge_w", width_rad)
	flora.set_param(&"wedge_dir", dir_rad)
	flora.set_param(&"wedge_w", width_rad)


func _process(_delta: float) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	var c: Vector2 = Vector2(cam.global_position.x, cam.global_position.z)
	if c.length() > 0.001:
		mat.set_shader_parameter("to_cam", c.normalized())
		grass.mat.set_shader_parameter("to_cam", c.normalized())
		flora.set_param(&"to_cam", c.normalized())
