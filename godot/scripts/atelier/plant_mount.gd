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
var bark_mat: StandardMaterial3D
var leaf_mat: ShaderMaterial
var flower_mat: ShaderMaterial
var bed: bool = false
## Textures d'écorce et de feuilles, générées une fois par espèce.
static var _tex: Dictionary = {}
## Prototype du banc Pl@ntNet : écorces scannées, DENDRO_ECORCE_SCANS="<dossier>;id=scan:largeur:hauteur,…"
## (scan : sous-dossier de <dossier> ; largeur et hauteur réelles en mètres). id -> matériau.
static var _scans: Dictionary = {}
static var _scans_read: bool = false


func _init() -> void:
	wood_mi = MeshInstance3D.new()
	wood_mi.name = "Bois"
	bark_mat = ProcTextures.make_bark_material(ProcTextures.make_bark_textures())
	wood_mi.material_override = bark_mat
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


func _species_look(s: TreeSim) -> void:
	var sp: int = s.get_species()
	if not _tex.has(sp):
		var arr: Vector4 = s.get_leaf_arrangement()
		var leaf: ImageTexture
		if s.get_leaf_type() != 0:
			leaf = ProcTextures.make_needle_cluster_texture(1.0 / maxf(s.get_leaf_cluster_size(), 1.5), arr.y, arr.w)
		else:
			leaf = ProcTextures.make_leaf_cluster_texture(s.get_leaf_lobes(), s.get_leaf_serration(), s.get_leaf_length_m(),
				s.get_leaf_width_m(), arr.x, arr.y, arr.z, arr.w, s.get_leaf_palmate())
		_tex[sp] = {"leaf": leaf, "bark": ProcTextures.make_bark_textures(s.get_bark_fissures(), s.get_bark_lenticels())}
	var t: Dictionary = _tex[sp]
	var scan: StandardMaterial3D = _scan_bark(s.get_species_ids()[sp])
	wood_mi.material_override = scan if scan != null else bark_mat
	leaf_mat.set_shader_parameter("leaf_tex", t["leaf"])
	var bt: Array[ImageTexture] = t["bark"]
	bark_mat.albedo_texture = bt[0]
	bark_mat.normal_texture = bt[1]
	var bloom: float = s.get_bloom_progress()
	flower_mat.set_shader_parameter("flower_keep", clampf(s.get_flower_density() * 1.6, 0.0, 1.0) * (1.0 - 0.7 * smoothstep(0.6, 1.0, bloom)))
	flower_mat.set_shader_parameter("fruit_keep", clampf(s.get_fruit_density() * 1.5, 0.0, 1.0))


static func _scan_bark(id: String) -> StandardMaterial3D:
	if not _scans_read:
		_scans_read = true
		var spec: String = OS.get_environment("DENDRO_ECORCE_SCANS")
		if spec.contains(";"):
			var dir: String = spec.get_slice(";", 0)
			for e: String in spec.get_slice(";", 1).split(",", false):
				var kv: PackedStringArray = e.split("=")
				var p: PackedStringArray = kv[1].split(":")
				var m: StandardMaterial3D = ProcTextures.make_scan_bark_material(dir.path_join(p[0]), Vector2(float(p[1]), float(p[2])))
				if m != null:
					_scans[kv[0]] = m
				else:
					printerr("[ecorce] scan illisible : %s" % e)
	return _scans.get(id)


## Monte la plante ; renvoie la boîte à cadrer. `ground` : garder le sol et la bordure d'une planche.
func mount(s: TreeSim, ground: bool = false) -> AABB:
	sim = s
	bed = s.is_bed()
	var box: AABB
	if bed:
		wood_mi.mesh = null
		leaf_mi.mesh = null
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
		flowers.refresh(true)
		box = wood_mi.mesh.get_aabb() if wood_mi.mesh != null else AABB(Vector3(-0.2, 0, -0.2), Vector3(0.4, 0.4, 0.4))
		if leaf_mi.mesh != null:
			box = box.merge(leaf_mi.mesh.get_aabb())
		box.position.y = maxf(box.position.y, 0.0)
	return box
