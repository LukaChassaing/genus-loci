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
var _foot: Vector2 = Vector2(-1, -1)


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
	# Une incrustation déjà rendue pour ce fichier et cette taille : relue sur disque, sans rien recalculer.
	var t0: int = Time.get_ticks_usec()
	var cp: String = cache_path()
	if FileAccess.file_exists(cp):
		var img: Image = Image.load_from_file(cp)
		if img != null and not img.is_empty():
			_place(img)
			ms = float(Time.get_ticks_usec() - t0) / 1000.0
			print("[recit] incrustation relue du cache : %.1f ms" % ms)
			queue_redraw()
			rendered.emit(ms)
			return
	_render.call_deferred()


## Pose l'image : recadrée sur ce qui est peint (Image.get_used_rect), mise à l'échelle dans le cadre, le bas de
## l'arbre (collet ou galette racinaire) sur la ligne de sol du tableau (`sol_y` de la scène).
func _place(img: Image) -> void:
	var used: Rect2i = img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return
	var crop: Image = img.get_region(used)
	texture = ImageTexture.create_from_image(crop)
	_tex_rect.texture = texture
	_tex_rect.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
	var r: Array = inc.get("rect", [0.0, 0.0, 1.0, 1.0])
	var sol: float = clampf((float(inc.get("sol_y", r[3])) - float(r[1])) / maxf(0.01, float(r[3]) - float(r[1])), 0.2, 1.0) * size.y
	var k: float = minf(size.x / float(used.size.x), sol / float(used.size.y))
	var w: Vector2 = Vector2(used.size) * k
	_tex_rect.size = w
	_tex_rect.position = Vector2((size.x - w.x) * 0.5, sol - w.y)
	_foot = Vector2(size.x * 0.5, sol)


## Le cache d'une incrustation : à côté des .ron de la partie, clé = contenu du .ron, cadrage, taille.
func cache_path() -> String:
	var key: String = "%s|%s|%dx%d" % [FileAccess.get_md5(path), JSON.stringify(inc), int(size.x), int(size.y)]
	return path.get_base_dir().path_join("incrustation_%s.png" % key.md5_text().substr(0, 12))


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
	# Le rechargement de l'arbre (rejeu de sa vie) se fait sans bloquer : on attend qu'il soit prêt.
	var waited: int = 0
	while not bool(main.get("insert_ready")):
		await get_tree().process_frame
		waited += 1
		if waited > 3000:
			push_warning("[recit] incrustation abandonnée : l'arbre ne s'est pas rechargé (%s)" % path)
			_vp.queue_free()
			return
	build_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	# Les matériaux se compilent sur les premières images ; puis une copie, une seule.
	for i: int in 3:
		await RenderingServer.frame_post_draw
	var t1: int = Time.get_ticks_usec()
	var img: Image = _vp.get_texture().get_image()
	if OS.get_environment("DENDRO_STORY_INSERT_DUMP") != "":
		img.save_png(OS.get_environment("DENDRO_STORY_INSERT_DUMP"))
	img.save_png(cache_path())
	_place(img)
	_vp.queue_free()
	_vp = null
	ms = build_ms + float(Time.get_ticks_usec() - t1) / 1000.0
	print("[recit] incrustation %dx%d : %.0f ms jusqu'à l'image, dont %.0f ms de rechargement sur le fil de la liaison (sans bloquer l'interface)" % [px.x, px.y, ms, build_ms])
	queue_redraw()
	rendered.emit(ms)


func _draw() -> void:
	if texture == null:
		return
	# Ombre portée : une ellipse floue au pied, poussée à l'opposé du soleil.
	var sun: Dictionary = inc.get("soleil", {})
	var az: float = deg_to_rad(float(sun.get("azimut_deg", 135.0)))
	var c: Vector2 = (_foot if _foot.x >= 0.0 else Vector2(size.x * 0.5, size.y * 0.93)) - Vector2(cos(az) * size.x * 0.08, 0.0)
	for i: int in 6:
		var k: float = 1.0 - float(i) / 6.0
		var r: Vector2 = Vector2(size.x * (0.16 + 0.05 * i), size.y * (0.02 + 0.007 * i))
		var pts: PackedVector2Array = []
		for j: int in 32:
			var a: float = TAU * float(j) / 32.0
			pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		draw_colored_polygon(pts, Color(0.08, 0.07, 0.05, 0.07 * k))
