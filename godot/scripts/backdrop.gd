class_name Backdrop
extends CanvasLayer
## Background drawn on a canvas layer behind the 3D scene (Environment.BG_CANVAS): a mid-tone sky above
## the world horizon and a dark cutaway ground below it, with a faint vignette and paper grain. Cool in
## winter, warm in summer; also tints the ambient light and the sun.
##
## Painted panorama (set_landscape): the region's painting (godot/art/paysages/<region>.jpg) fills the sky and the
## far land, its horizon on the world horizon. It turns with the camera (one painting = PANO_SPAN of azimuth,
## tiled four times around, each tile cross-fading into the next) and starts on the third that matches the plant: gardens (left), orchards (middle),
## forest (right). One painting per region; the season is a colour grade (spring freshness, autumn ochres, winter
## greys and, in the mountains, snow). Below the horizon the far meadow melts into the dark section ground, which
## stays dark so roots and flux dashes read on it; `dim` darkens the painting while a calque is shown.

# Sky: mid-tone, never near-white, so pale things (vapour, O2 dashes, blossom) stay readable against it.
const COOL_TOP: Color = Color(0.30, 0.38, 0.50)
const COOL_HORIZON: Color = Color(0.66, 0.66, 0.66)
const WARM_TOP: Color = Color(0.17, 0.34, 0.55)
const WARM_HORIZON: Color = Color(0.84, 0.69, 0.50)
# Below the horizon: a dark "cutaway" ground, so roots and luminous flux dashes read as light on dark
# when the soil is made transparent.
const COOL_EARTH: Color = Color(0.17, 0.17, 0.19)
const WARM_EARTH: Color = Color(0.23, 0.18, 0.14)
const DEEP: Color = Color(0.085, 0.075, 0.08)

## The regions' paintings: horizon height (v, measured on each painting) and whether winter brings snow.
const REGIONS: Dictionary = {
	"pres": {"horizon": 0.665, "montagne": false},
	"coteaux": {"horizon": 0.69, "montagne": false},
	"cimes": {"horizon": 0.71, "montagne": true},
	# La grande serre du mode libre (trois espaces : orangerie, palmarium, serre tropicale) : à l'abri, sa
	# peinture ne change pas avec les saisons.
	"serre": {"horizon": 0.585, "montagne": false, "abri": true},
}
## Share of a painting's width that cross-fades into its start (same value as SEAM in the shader), and the
## azimuth covered by one painting (radians): chosen so that 4 tiles of (1 - SEAM) close the full circle.
const PANO_SEAM: float = 0.12
const PANO_SPAN: float = TAU / (4.0 * (1.0 - PANO_SEAM))

const SHADER: String = """
shader_type canvas_item;
uniform sampler2D pano : source_color, filter_linear_mipmap, repeat_enable;
uniform float pano_on = 0.0;
const float SEAM = 0.12;
uniform float pano_horizon = 0.6;   // v of the horizon in the painting
uniform float u_center = 0.5;       // painting u at the screen centre (any real: mirrored repeat)
uniform float u_per_screen = 0.7;   // painting widths across the screen
uniform float v_per_screen = 1.2;   // painting heights across the screen height
uniform float spring = 0.0;
uniform float autumn = 0.0;
uniform float winter = 0.0;
uniform float snow = 0.0;
uniform float dim = 0.0;
uniform float night = 0.0;          // 0 day .. 1 night (1 h/s: the sun below the horizon)
uniform float lod = 0.0;
uniform float cut_v = 0.6;          // screen v of the landscape's cut line (the trunk base)
uniform vec4 top : source_color = vec4(0.17, 0.34, 0.55, 1.0);
uniform vec4 horizon_col : source_color = vec4(0.84, 0.69, 0.50, 1.0);
uniform vec4 earth : source_color = vec4(0.17, 0.13, 0.10, 1.0);
uniform vec4 deep : source_color = vec4(0.045, 0.04, 0.05, 1.0);
uniform float horizon = 0.45;  // screen-space v of the world horizon
uniform float vignette = 0.30;
float lum0(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
void fragment() {
	float d = UV.y - horizon;  // > 0 below the horizon
	// Sky: glow concentrated near the horizon, deepening quickly upward.
	float up = clamp(-d / 0.75, 0.0, 1.0);
	vec3 sky = mix(horizon_col.rgb, top.rgb, pow(up, 0.55));
	// Ground: hazy at the horizon line, then dark, then near-black with depth.
	float down = clamp(d / 0.8, 0.0, 1.0);
	vec3 ground = mix(earth.rgb, deep.rgb, pow(down, 0.7));
	ground = mix(mix(horizon_col.rgb, earth.rgb, 0.72), ground, smoothstep(0.0, 0.10, d));
	vec3 c = mix(sky, ground, smoothstep(-0.012, 0.012, d));
	if (pano_on > 0.5) {
		// Tiled with a cross-fade: the last SEAM of the painting fades into its start (no mirrored copies).
		float period = 1.0 - SEAM;
		float iu = mod(u_center + (UV.x - 0.5) * u_per_screen, period);
		float iv_raw = pano_horizon + d * v_per_screen;
		float iv = clamp(iv_raw, 0.002, 0.998);
		// Explicit LOD: `mod` breaks the screen derivatives at the wrap (a 1-px line otherwise).
		vec3 pc = textureLod(pano, vec2(iu, iv), lod).rgb;
		if (iu < SEAM) {
			pc = mix(textureLod(pano, vec2(iu + period, iv), lod).rgb, pc, smoothstep(0.0, 1.0, iu / SEAM));
		}
		// Season grade: greens freshen in spring, turn ochre in autumn, grey in winter; snow on the light tops.
		float lum = dot(pc, vec3(0.299, 0.587, 0.114));
		float green = clamp((pc.g - pc.b) * 3.0 - max(pc.r - pc.g, 0.0) * 4.0, 0.0, 1.0);
		pc = mix(pc, pc * vec3(0.92, 1.06, 0.90) + 0.03, spring * green);
		// Autumn: the far trees turn ochre; the meadow below the horizon only dulls a little.
		float far = 1.0 - smoothstep(pano_horizon - 0.01, pano_horizon + 0.03, iv);
		pc = mix(pc, vec3(lum * 1.22, lum * 0.92, lum * 0.50), autumn * green * mix(0.18, 0.6, far));
		pc = mix(pc, mix(vec3(lum), vec3(0.62, 0.60, 0.56) * (lum + 0.35), 0.5), winter * (0.35 + 0.45 * green));
		pc = mix(pc, vec3(0.93, 0.95, 0.98), snow * smoothstep(0.25, 0.55, lum) * (0.4 + 0.6 * step(0.0, d)));
		// Hors de la peinture (caméra très levée ou très plongeante) : sa rangée du bord étirée faisait des traînées
		// verticales. Au-dessus, la couleur moyenne de son ciel (très floue) puis le dégradé du ciel ; en dessous,
		// la terre sombre de la coupe.
		if (iv_raw < 0.04) {
			vec3 sky_avg = textureLod(pano, vec2(iu, 0.02), 7.0).rgb;
			pc = mix(pc, sky_avg, smoothstep(0.04, -0.02, iv_raw));
			pc = mix(pc, mix(sky_avg, top.rgb, 0.6), smoothstep(-0.10, -0.6, iv_raw));
		}
		if (iv_raw > 0.96) {
			vec3 low_avg = textureLod(pano, vec2(iu, 0.98), 7.0).rgb;
			// Le pré de la peinture continue dans sa couleur moyenne, en grandes plages plus ou moins sombres.
			vec2 q2 = vec2(UV.x * 3.0, iv_raw * 2.0);
			float m2 = 0.5 + 0.25 * sin(q2.x * 2.1 + sin(q2.y * 1.7)) + 0.25 * sin(q2.y * 2.9 + q2.x * 0.8);
			pc = mix(pc, low_avg * (0.88 + 0.18 * m2), smoothstep(0.96, 1.0, iv_raw));
		}
		pc *= 1.0 - 0.45 * dim;
		// Sky, far land and meadow from the painting down to the cut of the landscape (the line through the
		// trunk base, see Landscape); below it, the dark section ground.
		float keep = 1.0 - smoothstep(cut_v - 0.004, cut_v + 0.004, UV.y);
		c = mix(c, pc, keep);
	}
	// La nuit : la peinture et le ciel passent au bleu sombre (la lune n'est pas dessinée).
	c = mix(c, c * vec3(0.16, 0.20, 0.34) + vec3(0.01, 0.015, 0.035), night);
	vec2 q = UV - 0.5;
	c *= 1.0 - vignette * smoothstep(0.25, 0.85, length(q * vec2(1.3, 1.0)));
	c += (hash(floor(FRAGCOORD.xy)) - 0.5) * 0.012;  // paper grain
	COLOR = vec4(c, 1.0);
}
"""

var _mat: ShaderMaterial
## Painting loaded for the region (null: plain gradient), its horizon, and the painting u where the view starts.
var _pano: Texture2D
var _u0: float = 0.5
var _yaw0: float = INF
## 0 = coldest winter, 1 = high summer (eased from the day of year).
var warmth: float = 1.0


func _ready() -> void:
	layer = -10
	var rect: ColorRect = ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh: Shader = Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	rect.material = _mat
	add_child(rect)
	set_season(172)


static func warmth_for_day(day_of_year: int) -> float:
	return 0.5 + 0.5 * sin(TAU * (float(day_of_year) - 80.0) / 365.0)


## The region's painting and the plant's sector: 0 = gardens (left third), 1 = orchards, 2 = forest.
## `horizon` is the painting's horizon (v); paintings live in godot/art/paysages/<region>.jpg.
func set_landscape(region: String, sector: int) -> void:
	var info: Dictionary = REGIONS.get(region, REGIONS["pres"])
	var horizon: float = float(info["horizon"])
	var mountains: bool = bool(info["montagne"])
	_pano = Game.load_art("paysages/" + region)
	_mat.set_shader_parameter("pano_on", 1.0 if _pano != null else 0.0)
	if _pano == null:
		return
	_mat.set_shader_parameter("pano", _pano)
	_mat.set_shader_parameter("pano_horizon", horizon)
	_u0 = (float(clampi(sector, 0, 2)) + 0.5) / 3.0
	_yaw0 = INF
	_mountains = mountains
	_sheltered = bool(info.get("abri", false))
	set_season(_day)


## Snow on the ground (0..1): winter in the mountains.
func snow_cover() -> float:
	return float(_mat.get_shader_parameter("snow"))


## Darken the painting (calques: flux, soil): pale dashes must read on it.
func set_dim(v: float) -> void:
	_mat.set_shader_parameter("dim", v)


## La nuit, 0 (jour) à 1 (nuit) : quand la simulation va à 1 h/s, le jour et la nuit se suivent.
func set_night(v: float) -> void:
	_mat.set_shader_parameter("night", v)


var _mountains: bool = false
## Sous la verrière : la peinture garde sa lumière d'été toute l'année.
var _sheltered: bool = false
var _day: int = 172


func set_season(day_of_year: int) -> void:
	_day = day_of_year
	warmth = 1.0 if _sheltered else warmth_for_day(day_of_year)
	var d: float = 172.0 if _sheltered else float(day_of_year)
	# Seasons of the grade: spring Mar-May, autumn Sep-Nov, winter Dec-Feb, eased at the edges (no source:
	# a colour grade, not a phenology).
	_mat.set_shader_parameter("spring", smoothstep(60.0, 90.0, d) * (1.0 - smoothstep(130.0, 160.0, d)))
	_mat.set_shader_parameter("autumn", smoothstep(245.0, 280.0, d) * (1.0 - smoothstep(320.0, 345.0, d)))
	var winter: float = maxf(smoothstep(320.0, 350.0, d), 1.0 - smoothstep(45.0, 75.0, d))
	_mat.set_shader_parameter("winter", winter)
	_mat.set_shader_parameter("snow", winter * (0.8 if _mountains else 0.0))
	var w: float = smoothstep(0.0, 1.0, warmth)
	_mat.set_shader_parameter("top", COOL_TOP.lerp(WARM_TOP, w))
	_mat.set_shader_parameter("horizon_col", COOL_HORIZON.lerp(WARM_HORIZON, w))
	_mat.set_shader_parameter("earth", COOL_EARTH.lerp(WARM_EARTH, w))
	_mat.set_shader_parameter("deep", DEEP)


func _process(_delta: float) -> void:
	var t0: int = Time.get_ticks_usec()
	_follow_horizon()
	Prof.add("gd.backdrop", t0)


func _follow_horizon() -> void:
	# Follow the camera so the sky/ground split sits on the true world horizon.
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	var fwd: Vector3 = -cam.global_transform.basis.z
	var elev: float = asin(clampf(fwd.y, -1.0, 1.0))
	var half: float = deg_to_rad(cam.fov) * 0.5
	var v: float = 0.5 + 0.5 * tan(clampf(elev, -1.4, 1.4)) / tan(half)
	_mat.set_shader_parameter("horizon", clampf(v, -0.5, 1.5))
	if _pano != null:
		# The painting turns with the camera: its azimuth scale matches the view (PANO_SPAN per painting).
		var yaw: float = atan2(fwd.x, fwd.z)
		if _yaw0 == INF:
			_yaw0 = yaw
		var vp: Vector2 = get_viewport().get_visible_rect().size
		var hfov: float = 2.0 * atan(tan(half) * vp.x / maxf(vp.y, 1.0))
		var pw: float = float(_pano.get_width())
		var ph: float = float(_pano.get_height())
		var vspan: float = PANO_SPAN * ph / pw
		_mat.set_shader_parameter("u_per_screen", hfov / PANO_SPAN)
		_mat.set_shader_parameter("v_per_screen", 2.0 * half / vspan)
		_mat.set_shader_parameter("u_center", _u0 - wrapf(yaw - _yaw0, -PI, PI) / PANO_SPAN)
		# Texels per screen pixel -> mip level (a far zoom-out shows the painting smaller than its pixels).
		var texel_per_px: float = (hfov / PANO_SPAN) * pw / maxf(vp.x, 1.0)
		_mat.set_shader_parameter("lod", maxf(0.0, log(texel_per_px) / log(2.0)))
		var base: Vector3 = Vector3.ZERO
		var cut: float = 2.0 if cam.is_position_behind(base) else cam.unproject_position(base).y / maxf(vp.y, 1.0)
		_mat.set_shader_parameter("cut_v", clampf(cut, v, 2.0))
