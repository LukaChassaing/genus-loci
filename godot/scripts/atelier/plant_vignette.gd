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

## Hôte lu par GardenView et FlowerView (`host.sim`, `host.flower_mi`, `host.soil`, `host.cam`).
class Host extends Node3D:
	var sim: TreeSim
	var flower_mi: MeshInstance3D
	var soil: Object = null
	var cam: Object = null

var host: Host
var cam3d: Camera3D
var wood_mi: MeshInstance3D
var leaf_mi: MeshInstance3D
var garden: GardenView
var flowers: FlowerView
var bark_mat: StandardMaterial3D
var leaf_mat: ShaderMaterial
var flower_mat: ShaderMaterial
var _tex: Dictionary = {}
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
	host = Host.new()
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
	wood_mi = MeshInstance3D.new()
	bark_mat = ProcTextures.make_bark_material(ProcTextures.make_bark_textures())
	wood_mi.material_override = bark_mat
	host.add_child(wood_mi)
	leaf_mi = MeshInstance3D.new()
	leaf_mat = ProcTextures.make_leaf_material(ProcTextures.make_leaf_cluster_texture())
	leaf_mi.material_override = leaf_mat
	host.add_child(leaf_mi)
	host.flower_mi = MeshInstance3D.new()
	flower_mat = ProcTextures.make_flower_material(ProcTextures.make_flower_texture(), ProcTextures.make_fruit_texture())
	host.flower_mi.material_override = flower_mat
	host.add_child(host.flower_mi)
	garden = GardenView.new(host)
	host.add_child(garden)
	flowers = FlowerView.new(host)
	host.add_child(flowers)


func _species_look(sim: TreeSim) -> void:
	var sp: int = sim.get_species()
	if not _tex.has(sp):
		var arr: Vector4 = sim.get_leaf_arrangement()
		var leaf: ImageTexture
		if sim.get_leaf_type() != 0:
			leaf = ProcTextures.make_needle_cluster_texture(1.0 / maxf(sim.get_leaf_cluster_size(), 1.5), arr.y, arr.w)
		else:
			leaf = ProcTextures.make_leaf_cluster_texture(sim.get_leaf_lobes(), sim.get_leaf_serration(), sim.get_leaf_length_m(),
				sim.get_leaf_width_m(), arr.x, arr.y, arr.z, arr.w, sim.get_leaf_palmate())
		_tex[sp] = {"leaf": leaf, "bark": ProcTextures.make_bark_textures(sim.get_bark_fissures(), sim.get_bark_lenticels())}
	var t: Dictionary = _tex[sp]
	leaf_mat.set_shader_parameter("leaf_tex", t["leaf"])
	var bt: Array[ImageTexture] = t["bark"]
	bark_mat.albedo_texture = bt[0]
	bark_mat.normal_texture = bt[1]
	var bloom: float = sim.get_bloom_progress()
	flower_mat.set_shader_parameter("flower_keep", clampf(sim.get_flower_density() * 1.6, 0.0, 1.0) * (1.0 - 0.7 * smoothstep(0.6, 1.0, bloom)))
	flower_mat.set_shader_parameter("fruit_keep", clampf(sim.get_fruit_density() * 1.5, 0.0, 1.0))


## Monte la plante dans la scène de la vignette ; renvoie la boîte à cadrer.
func _mount(sim: TreeSim) -> AABB:
	host.sim = sim
	var bed: bool = sim.is_bed()
	_bed = bed
	var box: AABB
	if bed:
		wood_mi.mesh = null
		leaf_mi.mesh = null
		host.flower_mi.mesh = null
		garden.refresh(true)
		# La pierre de la planche est déjà peinte, et l'on ne voit pas sous la terre : seulement les plantes.
		for n: String in ["bed_soil", "bed_edge", "mulch", "roots", "nodules", "stolons"]:
			var c: Node = garden.find_child(n, true, false)
			if c is Node3D:
				(c as Node3D).visible = false
		# Cadre : les vraies positions des plantes (11 flottants chacune : x, z, hauteur, rayon…).
		var bp: PackedFloat32Array = sim.get_bed_plants()
		var lo: Vector3 = Vector3(INF, 0.0, INF)
		var hi: Vector3 = Vector3(-INF, 0.1, -INF)
		var i: int = 0
		while i + 10 < bp.size():
			var rad: float = bp[i + 3]
			lo.x = minf(lo.x, bp[i] - rad)
			lo.z = minf(lo.z, bp[i + 1] - rad)
			hi.x = maxf(hi.x, bp[i] + rad)
			hi.z = maxf(hi.z, bp[i + 1] + rad)
			hi.y = maxf(hi.y, bp[i + 2])
			i += 11
		if lo.x == INF:
			var tr: Dictionary = sim.get_produce_traits()
			var hw: float = float(tr.get("bed_width_m", 1.2)) * 0.5
			var hl: float = float(tr.get("bed_length_m", 3.0)) * 0.5
			lo = Vector3(-hw, 0.0, -hl)
			hi = Vector3(hw, 0.2, hl)
		box = AABB(lo, hi - lo)
	else:
		_species_look(sim)
		wood_mi.mesh = sim.build_wood_mesh()
		leaf_mi.mesh = sim.build_leaf_mesh()
		host.flower_mi.mesh = sim.build_flower_mesh()
		flowers.refresh(true)
		box = wood_mi.mesh.get_aabb() if wood_mi.mesh != null else AABB(Vector3(-0.2, 0, -0.2), Vector3(0.4, 0.4, 0.4))
		if leaf_mi.mesh != null:
			box = box.merge(leaf_mi.mesh.get_aabb())
		box.position.y = maxf(box.position.y, 0.0)
	_box = box
	return box


## Dessine la plante et renvoie sa vignette (fond transparent). `aspect` : largeur / hauteur voulue.
func render(sim: TreeSim, aspect: float = 1.0) -> ImageTexture:
	spinning = false
	size = Vector2i(int(PX.y * clampf(aspect, 0.4, 2.5)), PX.y)
	var box: AABB = _mount(sim)
	azimuth = 0.0
	_frame(box, _bed)
	render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = get_texture().get_image()
	# Recadrée sur la plante : le bas de l'image est son pied (le placement sur la peinture en dépend).
	var used: Rect2i = img.get_used_rect()
	if used.size.x > 2 and used.size.y > 2:
		img = img.get_region(used)
	return ImageTexture.create_from_image(img)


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
