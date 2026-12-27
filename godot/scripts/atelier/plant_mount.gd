class_name PlantMount
extends Node3D
## Une plante du moteur montée dans une scène 3D : bois, feuilles, fleurs et fruits d'un arbre ou d'un arbuste, ou
## la planche de potager (GardenView). La vignette de l'atelier (PlantVignette) et l'éditeur de génome
## (GenomeChamber) s'en servent. `mount(sim)` (re)construit la plante et renvoie la boîte qui l'entoure.
## GardenView et FlowerView lisent `sim`, `flower_mi`, `soil` et `cam` sur cet hôte.

var sim: TreeSim
var flower_mi: MeshInstance3D
var soil: Object = null
var cam: Object = null
var wood_mi: MeshInstance3D
var leaf_mi: MeshInstance3D
var garden: GardenView
var flowers: FlowerView
var buds: BudView               # bourgeons d'hiver (bud_view.gd)
var bark_mat: StandardMaterial3D
var leaf_mat: ShaderMaterial
var flower_mat: ShaderMaterial
var bed: bool = false
## Textures d'écorce et de feuilles, générées une fois par espèce.
static var _tex: Dictionary = {}
## Le bois est dessiné par le shader d'écorce du jeu (WindSway), réglé depuis bark_mat ; il porte l'écorce scannée.
var bark_shader: ShaderMaterial
## Feuillage HD du mode libre (rameaux en 3D), après use_hd_foliage() ; null : les cartes plates des vignettes.
var foliage: FoliageHd = null


func _init() -> void:
	wood_mi = MeshInstance3D.new()
	wood_mi.name = "Bois"
	bark_mat = ProcTextures.make_bark_material(ProcTextures.make_bark_textures())
	bark_shader = WindSway.make_bark_shader()
	WindSway.sync_bark(bark_shader, bark_mat)
	wood_mi.material_override = bark_shader
	add_child(wood_mi)
	leaf_mi = MeshInstance3D.new()
	leaf_mi.name = "Feuilles"
	leaf_mat = ProcTextures.make_leaf_material(ProcTextures.make_leaf_cluster_texture())
	leaf_mi.material_override = leaf_mat
	add_child(leaf_mi)
	flower_mi = MeshInstance3D.new()
	flower_mi.name = "Fleurs"
	flower_mat = ProcTextures.make_flower_material(ProcTextures.make_flower_texture(), ProcTextures.make_fruit_texture())
	flower_mi.material_override = flower_mat
	add_child(flower_mi)
	garden = GardenView.new(self)
	add_child(garden)
	flowers = FlowerView.new(self)
	add_child(flowers)
	buds = BudView.new(self)
	add_child(buds)


## Dessine la couronne comme le mode libre (FoliageHd, toujours en rameaux ; les cartes plates ne portent plus que
## l'ombre). À appeler avant le premier mount().
func use_hd_foliage() -> void:
	if foliage != null:
		return
	foliage = FoliageHd.new()
	foliage.source_mat = leaf_mat
	add_child(foliage)
	foliage.set_far(leaf_mi, 0.0)


func _species_look(s: TreeSim) -> void:
	var sp: int = s.get_species()
	if not _tex.has(sp):
		var arr: Vector4 = s.get_leaf_arrangement()
		var leaf: ImageTexture
		if s.get_leaf_type() != 0:
			leaf = ProcTextures.make_needle_cluster_texture(1.0 / maxf(s.get_leaf_cluster_size(), 1.5), arr.y, arr.w)
		else:
			leaf = ProcTextures.make_leaf_cluster_texture(s.get_leaf_lobes(), s.get_leaf_serration(), s.get_leaf_length_m(),
				s.get_leaf_width_m(), arr.x, arr.y, arr.z, arr.w, s.get_leaf_palmate(), ProcTextures.LEAF_SIZE, 0.0,
				s.get_leaf_leaflets(), s.get_leaves_per_node() > 1, s.get_leaf_pinnate_leaflets(), s.get_leaf_leaflet_aspect(), s.get_leaf_lobe_depth())
		_tex[sp] = {"leaf": leaf, "bark": ProcTextures.make_bark_textures(s.get_bark_fissures(), s.get_bark_lenticels())}
	var t: Dictionary = _tex[sp]
	leaf_mat.set_shader_parameter("leaf_tex", foliage.setup_species(s) if foliage != null else t["leaf"])
	var bt: Array[ImageTexture] = t["bark"]
	bark_mat.albedo_texture = bt[0]
	bark_mat.normal_texture = bt[1]
	WindSway.sync_bark(bark_shader, bark_mat)
	ProcTextures.apply_scan(bark_shader, s.get_bark_scan())
	var fruit: Array = ProcTextures.fruit_textures(ProcTextures.fruit_look_kind(s))
	flower_mat.set_shader_parameter("flower_tex", ProcTextures.flower_texture(s.get_blossom_shape(), fruit[0]))
	flower_mat.set_shader_parameter("fruit_tex", ProcTextures.fruit_card_texture(s.get_fruit_spines(), fruit[1]))
	var bloom: float = s.get_bloom_progress()
	flower_mat.set_shader_parameter("flower_keep", clampf(s.get_flower_density() * 1.6, 0.0, 1.0) * (1.0 - 0.7 * smoothstep(0.6, 1.0, bloom)))
	flower_mat.set_shader_parameter("fruit_keep", clampf(s.get_fruit_density() * 1.5, 0.0, 1.0))


## Monte la plante ; renvoie la boîte à cadrer. `ground` : garder le sol et la bordure d'une planche.
func mount(s: TreeSim, ground: bool = false) -> AABB:
	sim = s
	bed = s.is_bed()
	var box: AABB
	if bed:
		wood_mi.mesh = null
		leaf_mi.mesh = null
		if foliage != null:
			foliage.set_buffers(null)
		flower_mi.mesh = null
		garden.refresh(true)
		# Sous la terre, on ne voit rien ; la pierre de la planche n'est gardée que si on la demande.
		for n: String in ["roots", "nodules", "stolons"] + ([] if ground else ["bed_soil", "bed_edge", "mulch"]):
			var c: Node = garden.find_child(n, true, false)
			if c is Node3D:
				(c as Node3D).visible = false
		# Cadre : les vraies positions des plantes (11 flottants chacune : x, z, hauteur, rayon…).
		var bp: PackedFloat32Array = s.get_bed_plants()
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
		if lo.x == INF or ground:
			var tr: Dictionary = s.get_produce_traits()
			var hw: float = float(tr.get("bed_width_m", 1.2)) * 0.5
			var hl: float = float(tr.get("bed_length_m", 3.0)) * 0.5
			lo = Vector3(minf(lo.x, -hw), 0.0, minf(lo.z, -hl))
			hi = Vector3(maxf(hi.x, hw), maxf(hi.y, 0.2), maxf(hi.z, hl))
		box = AABB(lo, hi - lo)
	else:
		_species_look(s)
		wood_mi.mesh = s.build_wood_mesh()
		leaf_mi.mesh = s.build_leaf_mesh()
		flower_mi.mesh = s.build_flower_mesh()
		if foliage != null:
			foliage.set_buffers(s.build_leaf_sprigs())
		flowers.refresh(true)
		buds.refresh(true)
		box = wood_mi.mesh.get_aabb() if wood_mi.mesh != null else AABB(Vector3(-0.2, 0, -0.2), Vector3(0.4, 0.4, 0.4))
		if leaf_mi.mesh != null:
			box = box.merge(leaf_mi.mesh.get_aabb())
		box.position.y = maxf(box.position.y, 0.0)
	return box
