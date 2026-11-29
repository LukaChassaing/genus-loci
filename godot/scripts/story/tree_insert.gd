class_name TreeInsert
extends Control
## L'arbre simulé dans la toile (§7.4) : main.tscn instancié en mode incrustation dans un SubViewport transparent,
## rendu UNE fois, copié en ImageTexture, puis le SubViewport est libéré (aucun coût par image ensuite). L'image passe
## par painterly.gdshader ; une ombre portée peinte par le code (ellipse floue orientée par le soleil) la pose au sol.
## Sans rendu réel (--headless), rien n'est rendu : le fond reste seul et `ms` vaut -1.

signal rendered(ms: float)

const PAINTERLY: String = "res://shaders/painterly.gdshader"

var path: String = ""
var inc: Dictionary = {}
## Coût mesuré de l'incrustation (ms) : construction de l'arbre et copie de l'image, hors attente des images.
var ms: float = -1.0
var build_ms: float = -1.0
var texture: Texture2D
var _tex_rect: TextureRect
var _vp: SubViewport


func configure(p: String, incrustation: Dictionary) -> void:
	path = p
	inc = incrustation


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex_rect = TextureRect.new()
	_tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = load(PAINTERLY)
	var sun: Dictionary = inc.get("soleil", {})
	sm.set_shader_parameter("tint", Color(String(sun.get("couleur", "#f1ead6"))))
	_tex_rect.material = sm
	add_child(_tex_rect)
	if DisplayServer.get_name() == "headless" or path == "":
		return
	_render.call_deferred()


func _render() -> void:
	var t0: int = Time.get_ticks_usec()
	var px: Vector2i = Vector2i(maxi(64, int(size.x)), maxi(64, int(size.y)))
	_vp = SubViewport.new()
	_vp.size = px
	_vp.transparent_bg = true
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	var main: Node = (load("res://main.tscn") as PackedScene).instantiate()
	var sun: Dictionary = inc.get("soleil", {})
	var cam: Dictionary = inc.get("camera", {})
	main.set("insert_cfg", {"path": path, "yaw_deg": cam.get("yaw_deg", 205.0), "pitch_deg": cam.get("pitch_deg", 4.0),
		"sun_az": sun.get("azimut_deg", 135.0), "sun_h": sun.get("hauteur_deg", 20.0), "sun_color": sun.get("couleur", "#f1ead6")})
	_vp.add_child(main)
	build_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	# Les matériaux se compilent sur les premières images ; puis une copie, une seule.
	for i: int in 3:
		await RenderingServer.frame_post_draw
	var t1: int = Time.get_ticks_usec()
	var img: Image = _vp.get_texture().get_image()
	texture = ImageTexture.create_from_image(img)
	_tex_rect.texture = texture
	_vp.queue_free()
	_vp = null
	ms = build_ms + float(Time.get_ticks_usec() - t1) / 1000.0
	print("[recit] incrustation %dx%d : %.0f ms (construction %.0f ms)" % [px.x, px.y, ms, build_ms])
	queue_redraw()
	rendered.emit(ms)


func _draw() -> void:
	if texture == null:
		return
	# Ombre portée : une ellipse floue au pied, poussée à l'opposé du soleil.
	var sun: Dictionary = inc.get("soleil", {})
	var az: float = deg_to_rad(float(sun.get("azimut_deg", 135.0)))
	var c: Vector2 = Vector2(size.x * 0.5 - cos(az) * size.x * 0.08, size.y * 0.93)
	for i: int in 6:
		var k: float = 1.0 - float(i) / 6.0
		var r: Vector2 = Vector2(size.x * (0.16 + 0.05 * i), size.y * (0.02 + 0.007 * i))
		var pts: PackedVector2Array = []
		for j: int in 32:
			var a: float = TAU * float(j) / 32.0
			pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		draw_colored_polygon(pts, Color(0.08, 0.07, 0.05, 0.07 * k))
