class_name SunHover
extends Control
## Survol « soleil derrière » d'un bouton : au lieu d'un contour qui change d'un coup, une lumière chaude se lève
## derrière le bouton et déborde de ses bords (halo), le fond s'éclaircit et le filet se dore progressivement ;
## à la sortie, la lumière retombe plus lentement, comme un soleil qui passe derrière un nuage. Au survol tenu,
## la lueur respire à peine.
##
## Usage : SunHover.attach(bouton). Le nœud est un enfant du bouton dessiné DERRIÈRE lui (show_behind_parent) :
## on voit la lumière à travers le fond translucide du bouton et autour de lui. Rien sur un bouton désactivé.

const RISE_S: float = 0.45      # montée de la lumière
const FALL_S: float = 0.75      # retombée
const SPILL: Vector2 = Vector2(30.0, 10.0)  # débord du halo autour du bouton (px)
const WARM: Color = Color(1.0, 0.80, 0.42)
const BG_LIT: Color = Color(0.40, 0.36, 0.14, 0.42)   # fond en pleine lumière : doré et translucide (la lumière passe)

const SHADER: String = """
shader_type canvas_item;
uniform float k = 0.0;            // 0 = éteint, 1 = pleine lumière
uniform vec2 inner = vec2(0.8, 0.6); // taille du bouton / taille du halo
uniform vec4 warm : source_color = vec4(1.0, 0.80, 0.42, 1.0);
void fragment() {
	// Coordonnées centrées, normalisées sur la demi-taille du bouton.
	vec2 p = (UV - 0.5) / (inner * 0.5);
	// Le soleil est derrière le bas du bouton : un disque large et doux, plus un voile horizontal.
	vec2 s = p - vec2(0.0, 0.35);
	float core = exp(-dot(s * vec2(0.50, 1.35), s * vec2(0.50, 1.35)) * 1.2);
	// Le halo hors du bouton : décroît avec la distance au rectangle du bouton.
	vec2 q = max(abs(p) - vec2(1.0), vec2(0.0));
	float rim = exp(-length(q * vec2(2.2, 1.7)) * 3.2);
	float a = k * clamp(0.95 * core + 0.55 * rim * (0.55 + 0.45 * core), 0.0, 1.0);
	// Le cœur blanchit, les bords restent ambrés.
	vec3 col = mix(warm.rgb * vec3(0.95, 0.75, 0.55), vec3(1.0, 0.95, 0.82), core * k);
	COLOR = vec4(col, a);
}
"""

var k: float = 0.0
var _btn: Button
var _mat: ShaderMaterial
var _box: StyleBoxFlat
var _base_bg: Color
var _base_line: Color
var _tween: Tween
var _t: float = 0.0


## Ajoute la lueur au bouton et remplace son survol instantané par la transition.
static func attach(b: Button) -> SunHover:
	var h: SunHover = SunHover.new()
	h._btn = b
	b.add_child(h)
	return h


func _ready() -> void:
	name = "SunHover"
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = -SPILL.x
	offset_right = SPILL.x
	offset_top = -SPILL.y
	offset_bottom = SPILL.y
	var sh: Shader = Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("warm", WARM)
	material = _mat
	# Le fond et le filet du bouton suivent la lumière : un même StyleBox pour « normal » et « hover »,
	# modifié image par image (plus de bascule instantanée au survol).
	var normal: StyleBoxFlat = _btn.get_theme_stylebox("normal") as StyleBoxFlat
	if normal != null:
		_box = normal.duplicate() as StyleBoxFlat
		_base_bg = _box.bg_color
		_base_line = _box.border_color
		_btn.add_theme_stylebox_override("normal", _box)
		_btn.add_theme_stylebox_override("hover", _box)
	# Le texte garde son contraste sur l'or : un contour sombre et doux qui suit la lumière.
	_btn.add_theme_constant_override("outline_size", 5)
	_btn.mouse_entered.connect(func() -> void: _go(1.0, RISE_S, Tween.EASE_OUT))
	_btn.mouse_exited.connect(func() -> void: _go(0.0, FALL_S, Tween.EASE_IN_OUT))
	_apply()


func _go(to: float, seconds: float, ease: Tween.EaseType) -> void:
	if _btn.disabled and to > 0.0:
		return
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "k", to, seconds * absf(to - k) + 0.05).set_trans(Tween.TRANS_SINE).set_ease(ease)


## Allume ou éteint d'un coup (captures d'écran).
func set_lit(v: float) -> void:
	if _tween != null:
		_tween.kill()
	k = v


func _process(delta: float) -> void:
	_t += delta
	_apply()


func _apply() -> void:
	visible = k > 0.002
	var breath: float = 0.94 + 0.06 * sin(_t * 1.7)  # la lueur respire à peine quand elle est tenue
	var kk: float = k * lerpf(1.0, breath, k)
	if _mat != null:
		var sz: Vector2 = size
		var inner: Vector2 = Vector2(1.0, 1.0)
		if sz.x > 0.0 and sz.y > 0.0:
			inner = (sz - 2.0 * SPILL) / sz
		_mat.set_shader_parameter("inner", inner)
		_mat.set_shader_parameter("k", kk)
	if _box != null:
		_box.bg_color = _base_bg.lerp(BG_LIT, kk)
		_box.border_color = _base_line.lerp(UiStyle.LINE_HI, kk)
	if _btn != null:
		_btn.add_theme_color_override("font_outline_color", Color(0.16, 0.11, 0.03, 0.42 * kk))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)
