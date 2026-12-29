class_name IntroScreen
extends Node
## Ouverture du jeu (run/main_scene) : environ 3,5 s entre l'écran de démarrage et l'écran titre.
## La peinture de l'écran titre (art/title_backdrop) monte depuis la couleur unie du démarrage
## (application/boot_splash/bg_color, la même que SPLASH ci-dessous) en se posant doucement (léger
## recul de cadrage), une lumière chaude la balaie en diagonale, des pétales de pommier tombent (dessinés
## en code, graine fixe), puis « Bloomery » paraît au centre. Fondu enchaîné
## vers l'écran titre, instancié dessous : la même peinture au même cadrage, le menu apparaît par-dessus.
## Toute touche, tout clic ou bouton de manette abrège (fondu court). La musique du menu démarre ici (Music) et
## continue sur l'écran titre.
##
## Jamais dans les lancements automatiques : Game.is_automation(), DENDRO_SCREEN, les crochets du récit,
## de l'atelier et du concours (DENDRO_*_SHOT, *_SELFTEST…) ou DENDRO_NO_INTRO=1 passent directement à
## l'écran titre, qui fait son routage habituel.
## Crochet de capture : DENDRO_INTRO_SHOT=<png absolu> (DENDRO_INTRO_T=<s>, 2.2 par défaut ;
## DENDRO_SIZE=LxH) fige l'animation à cet instant, enregistre la vue et quitte.

## Couleur du démarrage : un parchemin clair, celui des nuages et du ciel pâle de la peinture titre.
const SPLASH: Color = Color(0.925, 0.894, 0.824)
const SKIP_VARS: Array[String] = [
	"DENDRO_NO_INTRO", "DENDRO_SCREEN", "DENDRO_STORY", "DENDRO_STORY_SELFTEST", "DENDRO_STORY_PASSAGE",
	"DENDRO_STORY_SHOT", "DENDRO_STORY_AUTO", "DENDRO_STORY_AUTOPLAY", "DENDRO_ATELIER_SHOT",
	"DENDRO_CONCOURS_SHOT", "DENDRO_MENU", "DENDRO_HELP", "DENDRO_SPEED_MENU",
]
const PAINT_IN: Vector2 = Vector2(0.0, 1.4)    # la peinture monte depuis la couleur du démarrage
const SWEEP: Vector2 = Vector2(0.5, 2.7)       # la lumière traverse
const TITLE_IN: Vector2 = Vector2(1.1, 2.0)
const RULE_IN: Vector2 = Vector2(1.5, 2.4)
const SUB_IN: Vector2 = Vector2(1.6, 2.3)
const SETTLE_END: float = 3.3                  # fin du recul de cadrage (échelle 1 : celle de l'écran titre)
const FADE_AT: float = 3.3
const FADE_S: float = 0.8
const FADE_SKIP_S: float = 0.35
const ZOOM_FROM: float = 1.06

const SWEEP_SHADER: String = """
shader_type canvas_item;
render_mode blend_add;
uniform float p = -0.5;
uniform float strength = 0.0;
void fragment() {
	float m = COLOR.a;
	float d = (UV.x + UV.y * 0.42) - p;
	float band = exp(-d * d / 0.010);
	float halo = exp(-d * d / 0.11);
	vec3 warm = vec3(1.0, 0.86, 0.60);
	COLOR = vec4(warm * (band * 0.20 + halo * 0.09) * strength * m, 1.0);
}
"""

var _t: float = 0.0
var _frames: int = 0
var _fading: bool = false
var _fade_t: float = 0.0
var _fade_len: float = FADE_S
var _fade_from_scale: float = 1.0
var _frozen: bool = false
var _layer: CanvasLayer
var _stage: Control
var _paint: PaintedBackdrop
var _veil: TextureRect
var _sweep_mat: ShaderMaterial
var _petals: IntroPetals
var _title: Label
var _sub: Label
var _rule: ColorRect
var _title_box: Control
var _next: Node


static func should_skip() -> bool:
	if Game.is_automation() or Game.shell_screen() != "":
		return true
	for v: String in SKIP_VARS:
		if OS.get_environment(v) != "":
			return true
	return false


func _ready() -> void:
	var shot: String = OS.get_environment("DENDRO_INTRO_SHOT")
	if shot == "" and should_skip():
		get_tree().change_scene_to_file.call_deferred(Game.TITLE_SCENE)
		set_process(false)
		set_process_input(false)
		return
	RenderingServer.set_default_clear_color(SPLASH)
	var sz: String = OS.get_environment("DENDRO_SIZE")
	if shot != "" and sz != "" and DisplayServer.get_name() != "headless":
		var p: PackedStringArray = sz.split("x")
		if p.size() == 2:
			get_window().size = Vector2i(int(p[0]), int(p[1]))
	_build()
	_apply(0.0)
	if shot != "":
		_frozen = true
		_take_shot.call_deferred(shot)
	else:
		# La musique du menu commence avec l'ouverture (fondu long) ; l'écran titre la reprend sans la relancer.
		Music.play_on(self, Music.MENU)


func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 20  # au-dessus de l'écran titre pendant le fondu enchaîné
	add_child(_layer)
	_stage = Control.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_stage)
	var bg: ColorRect = ColorRect.new()
	bg.color = SPLASH
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(bg)
	# La peinture titre, au même cadrage « cover » que l'écran titre (et déjà en cache pour lui).
	_paint = PaintedBackdrop.new()
	_paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_paint)
	_paint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Un voile doux et sombre derrière le titre : l'ivoire reste lisible sur le ciel clair.
	var g: Gradient = Gradient.new()
	g.set_color(0, Color(0.10, 0.08, 0.12, 0.58))
	g.set_color(1, Color(0.10, 0.08, 0.12, 0.0))
	var gt: GradientTexture2D = GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gt.width = 256
	gt.height = 128
	_veil = TextureRect.new()
	_veil.texture = gt
	_veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_veil.stretch_mode = TextureRect.STRETCH_SCALE
	_veil.anchor_left = 0.12
	_veil.anchor_right = 0.88
	_veil.anchor_top = 0.12
	_veil.anchor_bottom = 0.84
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_veil)
	var sweep: ColorRect = ColorRect.new()
	sweep.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sweep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh: Shader = Shader.new()
	sh.code = SWEEP_SHADER
	_sweep_mat = ShaderMaterial.new()
	_sweep_mat.shader = sh
	sweep.material = _sweep_mat
	_stage.add_child(sweep)
	_petals = IntroPetals.new()
	_petals.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_petals.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_petals)
	_build_title()


func _build_title() -> void:
	_title_box = VBoxContainer.new()
	_title_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_title_box.add_theme_constant_override("separation", 10)
	_title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_title_box)
	_title = UiStyle.serif_label("Bloomery", 96, UiStyle.TITLE)
	_title.add_theme_font_override("font", UiStyle.font(400, false, 2))
	_title.add_theme_color_override("font_shadow_color", UiStyle.TITLE_SHADOW)
	_title.add_theme_constant_override("shadow_offset_x", 2)
	_title.add_theme_constant_override("shadow_offset_y", 3)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_box.add_child(_title)
	var rc: CenterContainer = CenterContainer.new()
	rc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rule = ColorRect.new()
	_rule.color = UiStyle.LINE_HI
	_rule.custom_minimum_size = Vector2(0, 1.5)
	_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rc.add_child(_rule)
	_title_box.add_child(rc)
	_sub = UiStyle.caps_label("", 28, Color(0.98, 0.82, 0.46))
	_sub.add_theme_font_override("font", UiStyle.font(400, false, 9))
	_sub.add_theme_color_override("font_shadow_color", UiStyle.TITLE_SHADOW)
	_sub.add_theme_constant_override("shadow_offset_x", 1)
	_sub.add_theme_constant_override("shadow_offset_y", 2)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.visible = false  # le nom tient en un mot ; le sous-titre reste prêt pour une accroche
	_title_box.add_child(_sub)
	# une marge basse : le bloc se tient un peu au-dessus du centre
	var pad: Control = Control.new()
	pad.custom_minimum_size = Vector2(0, 70)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_box.add_child(pad)


## 0 → 1 entre a.x et a.y, adouci.
static func _k(t: float, a: Vector2) -> float:
	return smoothstep(a.x, a.y, t)


## Pose tout l'écran à l'instant t (déterministe : la capture et le jeu montrent la même chose).
func _apply(t: float) -> void:
	var vp: Vector2 = _stage.size
	var settle: float = clampf(t / SETTLE_END, 0.0, 1.0)
	var s: float = lerpf(ZOOM_FROM, 1.0, 1.0 - pow(1.0 - settle, 3.0))
	if _fading:
		s = lerpf(_fade_from_scale, 1.0, clampf(_fade_t / _fade_len, 0.0, 1.0))
	_paint.pivot_offset = vp * Vector2(0.42, 0.5)
	_paint.scale = Vector2(s, s)
	_paint.modulate.a = _k(t, PAINT_IN)
	var title_a: float = _k(t, TITLE_IN)
	_veil.modulate.a = title_a
	_title.modulate.a = title_a
	_title_box.position.y = (1.0 - title_a) * 14.0  # le titre se pose en montant
	_sub.modulate.a = _k(t, SUB_IN)
	_rule.custom_minimum_size.x = 320.0 * _k(t, RULE_IN)
	_rule.modulate.a = minf(1.0, _k(t, RULE_IN) * 2.0)
	var sw: float = clampf((t - SWEEP.x) / (SWEEP.y - SWEEP.x), 0.0, 1.0)
	_sweep_mat.set_shader_parameter("p", lerpf(-0.45, 1.85, sw))
	_sweep_mat.set_shader_parameter("strength", sin(sw * PI) * _k(t, PAINT_IN))
	_petals.t = t
	_petals.alpha = _k(t, Vector2(0.3, 1.3))
	_petals.queue_redraw()


func _process(delta: float) -> void:
	if _frozen:
		return
	_frames += 1
	if _frames <= 2:
		return  # la première image (chargement de la peinture) ne compte pas dans l'animation
	var dt: float = minf(delta, 1.0 / 30.0)
	_t += dt
	if _fading:
		_fade_t += dt
		_stage.modulate.a = 1.0 - smoothstep(0.0, _fade_len, _fade_t)
		_apply(_t)
		if _fade_t >= _fade_len:
			queue_free()
		return
	_apply(_t)
	if _t >= FADE_AT:
		_start_fade(FADE_S)


func _input(event: InputEvent) -> void:
	if _fading or _frozen:
		return
	var skip: bool = false
	if event is InputEventKey:
		skip = (event as InputEventKey).pressed and not event.is_echo()
	elif event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventScreenTouch:
		skip = event.is_pressed()
	if skip:
		get_viewport().set_input_as_handled()
		_start_fade(FADE_SKIP_S)


## L'écran titre est instancié sous l'ouverture (scène courante), puis l'ouverture s'efface par-dessus.
func _start_fade(length: float) -> void:
	_fading = true
	_fade_t = 0.0
	_fade_len = length
	_fade_from_scale = _paint.scale.x
	_next = load(Game.TITLE_SCENE).instantiate()
	get_tree().root.add_child(_next)
	get_tree().current_scene = _next


func _take_shot(path: String) -> void:
	for i: int in 4:
		await get_tree().process_frame
	var t: float = float(OS.get_environment("DENDRO_INTRO_T")) if OS.get_environment("DENDRO_INTRO_T") != "" else 2.2
	_apply(t)
	for i: int in 6:
		await get_tree().process_frame
	if DisplayServer.get_name() == "headless":
		print("[dendro] headless: intro screenshot skipped")
	else:
		var img: Image = get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		var err: int = img.save_png(path)
		print("[dendro] intro t=%.2f s saved (%d, %dx%d) -> %s" % [t, err, img.get_width(), img.get_height(), path])
	get_tree().quit()


## Pétales de pommier qui tombent en tournoyant, dessinés en code (graine fixe, position = fonction du temps).
class IntroPetals:
	extends Control

	const COUNT: int = 60
	const COLORS: Array[Color] = [
		Color(1.0, 0.95, 0.96), Color(0.99, 0.83, 0.88), Color(0.98, 0.76, 0.83), Color(1.0, 0.91, 0.84),
	]
	var t: float = 0.0
	var alpha: float = 0.0
	var _p: Array[Dictionary] = []
	var _shape: PackedVector2Array

	func _init() -> void:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 1867
		for i: int in COUNT:
			_p.append({
				"x": rng.randf(), "y": rng.randf_range(-0.2, 1.0), "v": rng.randf_range(0.055, 0.12),
				"drift": rng.randf_range(0.015, 0.05), "amp": rng.randf_range(8.0, 26.0),
				"f": rng.randf_range(0.7, 1.6), "ph": rng.randf() * TAU, "size": rng.randf_range(7.0, 14.0),
				"spin": rng.randf_range(1.2, 3.4) * (1.0 if rng.randf() < 0.5 else -1.0),
				"rot": rng.randf() * TAU, "c": COLORS[rng.randi() % COLORS.size()],
				"depth": rng.randf_range(0.55, 1.0),
			})
		# une goutte arrondie à pointe échancrée : le pétale de rosacée
		for k: int in 20:
			var a: float = float(k) / 20.0 * TAU
			var r: float = 1.0 - 0.18 * maxf(0.0, cos(a)) ** 6
			_shape.append(Vector2(cos(a) * r * 1.0, sin(a) * r * 0.62 * (1.0 - 0.25 * cos(a))))

	func _draw() -> void:
		if alpha <= 0.0:
			return
		var w: float = size.x
		var h: float = size.y
		for p: Dictionary in _p:
			var dep: float = p["depth"]
			var yy: float = fposmod(float(p["y"]) + float(p["v"]) * dep * t, 1.25) - 0.12
			var xx: float = fposmod(float(p["x"]) + float(p["drift"]) * t, 1.1) - 0.05
			var pos: Vector2 = Vector2(xx * w + sin(t * float(p["f"]) + float(p["ph"])) * float(p["amp"]), yy * h)
			var flip: float = cos(t * float(p["spin"]) + float(p["ph"]))
			var s: float = float(p["size"]) * dep * clampf(h / 720.0, 0.8, 2.0)
			var col: Color = p["c"]
			col.a = alpha * (0.55 + 0.4 * dep) * (0.75 + 0.25 * absf(flip))
			draw_set_transform(pos, float(p["rot"]) + t * float(p["spin"]) * 0.35, Vector2(s, s * maxf(0.25, absf(flip))))
			draw_colored_polygon(_shape, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
