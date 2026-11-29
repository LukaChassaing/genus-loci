class_name StoryPortrait
extends Control
## Portrait de dialogue (§7.5). Un PNG détouré (avec alpha) est montré tel quel ; un portrait sur fond gris uni est
## posé dans un médaillon ovale qui assume son fond ; sans image, un médaillon d'encre porte l'initiale (et le nom de
## l'image attendue en mode debug). Fondu de 0,15 s entre deux expressions.

const MEDALLION_SHADER: String = """
shader_type canvas_item;
uniform vec4 rim : source_color = vec4(0.80, 0.66, 0.36, 1.0);
uniform float fade = 1.0;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float d = length(p * vec2(1.0, 0.86));
	float inside = 1.0 - smoothstep(0.92, 0.95, d);
	float ring = smoothstep(0.90, 0.93, d) * (1.0 - smoothstep(0.97, 1.0, d));
	vec4 tex = texture(TEXTURE, UV);
	// Vignettage doux vers le bord du médaillon.
	tex.rgb *= mix(1.0, 0.72, smoothstep(0.55, 0.93, d));
	vec3 col = mix(tex.rgb, rim.rgb, ring);
	COLOR = vec4(col, max(inside, ring) * fade);
}
"""

var art_name: String = ""
var _tex: TextureRect
var _mat: ShaderMaterial
var _fallback: Label
var _debug: Label
var _fade_t: float = 1.0


func _init() -> void:
	custom_minimum_size = Vector2(116, 156)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex = TextureRect.new()
	_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tex)
	var sh: Shader = Shader.new()
	sh.code = MEDALLION_SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_fallback = UiStyle.serif_label("", 64, UiStyle.PAPER, 400, true)
	_fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_fallback)
	_debug = UiStyle.serif_label("", 12, UiStyle.PAPER, 400, true)
	_debug.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_debug.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_debug.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_debug.offset_top = -34
	add_child(_debug)


## `name` : portrait_<qui>_<expr> ; `initial` : la lettre du médaillon de repli.
func show_portrait(art: String, initial: String) -> void:
	if art == art_name:
		return
	art_name = art
	_fade_t = 0.0
	var t: Texture2D = Game.load_art(art) if art != "" else null
	_tex.texture = t
	_fallback.visible = t == null
	_fallback.text = initial
	_debug.visible = t == null and Story.art_debug and art != ""
	_debug.text = art
	var alpha: bool = false
	if t != null:
		var img: Image = t.get_image()
		alpha = img != null and img.detect_alpha() != Image.ALPHA_NONE
	_tex.material = null if alpha else _mat
	queue_redraw()


func _process(delta: float) -> void:
	if _fade_t < 1.0:
		_fade_t = minf(1.0, _fade_t + delta / 0.15)
		_tex.modulate.a = _fade_t
		_mat.set_shader_parameter("fade", _fade_t)


func _draw() -> void:
	if _tex.texture == null and art_name != "":
		# Médaillon de repli : ovale d'encre bordé d'or.
		var c: Vector2 = size * 0.5
		var r: Vector2 = Vector2(size.x * 0.46, size.y * 0.40)
		var pts: PackedVector2Array = []
		for i: int in 48:
			var a: float = TAU * float(i) / 48.0
			pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		draw_colored_polygon(pts, Color(0.20, 0.17, 0.13, 0.92))
		pts.append(pts[0])
		draw_polyline(pts, UiStyle.LINE, 2.0, true)
