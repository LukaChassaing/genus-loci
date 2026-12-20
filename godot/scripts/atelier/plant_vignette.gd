class_name PlantVignette
extends SubViewport
## Vignette d'une vraie plante de l'atelier : le moteur la dessine (bois, feuilles, fleurs ; ou la planche de
## potager par GardenView), hors de la scène principale, sur fond transparent, dans un SubViewport réutilisé.
## L'écran de l'atelier pose ces vignettes sur la peinture vide des serres et du verger : ce qu'on voit sur la
## planche est l'état réel de la plante, pas un décor fixe.
##
## Une seule plante à la fois : `render(sim)` renvoie une ImageTexture (attend deux images de rendu). Les textures
## d'écorce et de feuilles sont générées une fois par espèce (comme main.gd `_apply_species_look`, en plus court).

const PX: Vector2i = Vector2i(320, 320)

var host: PlantMount
var cam3d: Camera3D
## Aperçu vivant : la caméra tourne autour de la plante.
var spinning: bool = false
var azimuth: float = 0.0
var _box: AABB = AABB(Vector3(-0.5, 0, -0.5), Vector3(1, 1, 1))
var _bed: bool = false


func _init() -> void:
	size = PX
	transparent_bg = true
	own_world_3d = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	host = PlantMount.new()
	add_child(host)
	var env: WorldEnvironment = WorldEnvironment.new()
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.95, 0.90, 0.80)
	e.ambient_light_energy = 1.05
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	host.add_child(env)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.93, 0.80)  # lumière chaude du matin, comme les peintures
	sun.light_energy = 1.5
	sun.rotation_degrees = Vector3(-42.0, -35.0, 0.0)
	host.add_child(sun)
	cam3d = Camera3D.new()
	cam3d.fov = 32.0
	host.add_child(cam3d)


## Monte la plante dans la scène de la vignette ; renvoie la boîte à cadrer.
func _mount(sim: TreeSim) -> AABB:
	_box = host.mount(sim)
	_bed = host.bed
	return _box


## Dessine la plante et renvoie sa vignette (fond transparent). `aspect` : largeur / hauteur voulue.
func render(sim: TreeSim, aspect: float = 1.0) -> ImageTexture:
	var img: Image = await render_image(sim, aspect, PX.y)
	# Recadrée sur la plante : le bas de l'image est son pied (le placement sur la peinture en dépend).
	var used: Rect2i = img.get_used_rect()
	if used.size.x > 2 and used.size.y > 2:
		img = img.get_region(used)
	return ImageTexture.create_from_image(img)


## L'image entière du rendu, sans recadrage (`px_h` de haut) : deux rendus de la même plante (feuilles montrées
## ou cachées) gardent ainsi la même caméra et peuvent être recadrés ensemble (planche : port d'été et d'hiver).
func render_image(sim: TreeSim, aspect: float = 1.0, px_h: int = 320) -> Image:
	spinning = false
	size = Vector2i(int(px_h * clampf(aspect, 0.4, 2.5)), px_h)
	var box: AABB = _mount(sim)
	azimuth = 0.0
	_frame(box, _bed)
	render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return get_texture().get_image()


## Aperçu vivant (dans un SubViewportContainer) : la plante tourne lentement ; `turn` la fait pivoter.
func show_live(sim: TreeSim) -> void:
	_mount(sim)
	azimuth = 0.6
	spinning = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_frame(_box, _bed)


func turn(radians: float) -> void:
	azimuth += radians
	_frame(_box, _bed)


func _process(delta: float) -> void:
	if spinning:
		azimuth += delta * 0.25
		_frame(_box, _bed)


## Cadre la boîte : un peu de haut pour une planche (on voit les rangs), presque de face pour un arbre.
func _frame(box: AABB, bed: bool) -> void:
	var c: Vector3 = box.get_center()
	var r: float = maxf(box.size.length() * 0.5, 0.2)
	if bed:
		# La longueur remplit la largeur de l'image (rapport 2:1) : on cadre sur la demi-longueur.
		r = maxf(maxf(box.size.z, box.size.x) * 0.5 / 1.6, box.size.y)
	var pitch: float = deg_to_rad(38.0 if bed else 8.0)
	var dist: float = r / sin(deg_to_rad(cam3d.fov * 0.5)) * 1.02
	# Une planche est longue selon z : on la regarde de côté (depuis +x), sa longueur à l'horizontale.
	var dir: Vector3 = Vector3(cos(pitch), sin(pitch), 0.0) if bed else Vector3(0.0, sin(pitch), cos(pitch))
	dir = dir.rotated(Vector3.UP, azimuth)
	cam3d.position = c + dir * dist
	cam3d.look_at(c, Vector3.UP)
	cam3d.near = maxf(0.02, dist - r * 2.0)
	cam3d.far = dist + r * 3.0
