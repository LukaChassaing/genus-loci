class_name GenomeChamber
extends Control
## L'éditeur de génome (labo, onglet Modifier, §6.14), en plein écran et en 3D : une chambre de nuit.
## - Au fond, la double hélice du sachet tourne lentement. Le long de son axe, une perle par caractère héréditaire
##   de l'espèce, de la couleur de son rameau dans l'arbre des gènes : allumée quand le trait est ouvert, en verre
##   sombre quand il reste à trouver. Cliquer une perle allumée choisit le trait.
## - Devant, deux socles : à gauche la plante que donne le sachet aujourd'hui, à droite celle que donnerait le
##   sachet modifié. Le moteur les fait pousser côte à côte, de la graine à l'été (TreeSim, mêmes graine et météo,
##   seules les valeurs génétiques changent) : la différence se voit en grandissant. La réglette de pousse permet de
##   revenir à un jour donné.
## - En bas, le trait choisi, le sens (« moins … » / « plus … »), ce que coûte la modification et le bouton.
## La modification se joue ici (`play_edit`) : l'hélice s'arrête, un faisceau frappe la perle, un éclair et une onde,
## puis la plante de droite repousse sous des étincelles. Un clic passe la scène.
## Données : `setup(state, key, loci, axis, sign)`, loci comme `edit_loci` de l'atelier ({id, label, color, open, plus, moins,
## after_plus, after_minus, now, …}).
## Mode libre (`setup_free`, « Concevoir » du jardin, main.gd) : la conception du panneau Conception (DesignPanel). Tous
## les traits sont ouverts, rien ne coûte ; à gauche l'espèce, à droite la conception. Le trait choisi se règle au curseur
## (crans d'un demi-écart-type, curiosités comprises), la fiche technique chiffre l'écart, « Garder » la range pour
## « Comparer », « Replanter au jardin » joue la modification puis refait pousser l'arbre du jardin avec ces valeurs.

signal axis_picked(axis: String)
signal sign_picked(sign: float)
signal edit_requested
signal closed

const SAP: Color = Color(1.0, 0.86, 0.50)
const CURIO: Color = Color(0.80, 0.56, 0.92)
const NIGHT: Color = Color(0.030, 0.045, 0.040)
const HELIX_POS: Vector3 = Vector3(0.0, 2.5, -1.3)
const HELIX_H: float = 4.6
const HELIX_Y0: float = -2.3
const HELIX_R: float = 0.34
const HELIX_TURNS: float = 3.5
const RUNGS: int = 40
const BEAD_R: float = 0.085
const PLANT_H: float = 1.6
const PLANT_W: float = 1.6
const GROW_S: float = 6.0
const PIVOT: Vector3 = Vector3(0.0, 1.2, -0.4)
const RAIL_HALF: float = 1.6
const SIDE_X: float = 1.95

var state: AtelierState
## Mode libre : le panneau Conception dont on édite la conception (null dans l'atelier), et cette conception.
var design: DesignPanel
var z: Dictionary = {}
var _regrow_wait: float = -1.0
var key: String = ""
var espece: String = ""
var loci: Array = []
var axis: String = ""
var sign: float = 1.0
var graine: int = 1

var viewport: SubViewport
var world: Node3D
var cam: Camera3D
var helix: Node3D
var beads: Array = []  # MeshInstance3D, une par locus
var bead_mats: Array = []
var halo: MeshInstance3D
var bead_light: OmniLight3D
var flash: OmniLight3D
var beam: MeshInstance3D
var wave: MeshInstance3D
var burst: GPUParticles3D
var sparks: GPUParticles3D
var mounts: Array = []  # [avant, après] PlantMount
var stands: Array = []  # [avant, après] Node3D tournants
var sims: Array = [null, null]
var grown: Array = [0, 0]
var total_days: int = 1
var show_day: float = 0.0
var growing: bool = false
## Le jour où les deux plantes diffèrent le plus (vu pendant la pousse) : la pousse s'y arrête.
var best_day: int = -1
var _best: float = -1.0
var _remount_t: float = 0.0
var _t: float = 0.0
var _spin: float = 0.25
var _cam_from: Transform3D
var _cam_to: Transform3D
var _cam_k: float = 1.0
var _cam_home: Transform3D
var _edit_tw: Tween
var _done_cb: Callable
var _editing: bool = false
## L'orbite de la caméra (glisser à la souris, molette) autour du centre de la scène.
var _yaw: float = 0.0
var _pitch: float = 0.0
var _zoom: float = 1.0
var _dragging: bool = false
var _drag_moved: float = 0.0
## La réglette 3D du trait choisi, devant l'hélice : la valeur du sachet (perle) et la valeur visée (perle fantôme) ;
## la borne de l'espèce marquée de deux traits violets. Pendant la modification, la perle glisse jusqu'à la valeur visée.
var rail: Node3D
var rail_now: MeshInstance3D
var rail_after: MeshInstance3D
var rail_marks: Array = []
var edit_max: float = 3.0
var species_bound: float = 2.0
var _rail_y: float = 1.0
## L'ambiance de la chambre (en boucle) et la musique du lieu, baissée pendant qu'on est dans la chambre.
var ambience: AudioStreamPlayer
var _music: Node
var _music_db: float = 0.0

# Interface posée sur la scène.
var title: Label
var seed_label: Label
var tags: Array = []  # [Label avant, Label après]
var trait_label: Label
var trait_help: Label
var minus_b: Button
var plus_b: Button
var day_slider: HSlider
var day_label: Label
var replay_b: Button
var info_label: Label
var why_label: Label
var cost_box: HBoxContainer
var go_b: Button
var close_b: Button
var result_box: VBoxContainer
var result_label: Label
var result_b: Button
# Mode libre.
var trait_slider: HSlider
var trait_word: Label
var free_panel: PanelContainer
var sheet: GridContainer
var name_edit: LineEdit
var keep_b: Button
var species_b: Button
var keep_note: Label


func _init() -> void:
	name = "Chambre_Genome"
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var vc: SubViewportContainer = SubViewportContainer.new()
	vc.name = "Chambre_Vue"
	vc.stretch = true
	vc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vc)
	viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	viewport.use_debanding = true
	vc.add_child(viewport)
	world = Node3D.new()
	world.name = "Monde"
	viewport.add_child(world)
	_build_world()
	_build_ui()


# ----------------------------------------------------------------------------------------- monde 3D

func _emissive(c: Color, energy: float, alpha: float = 1.0) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(c, alpha)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	m.roughness = 0.3
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _build_world() -> void:
	var env: WorldEnvironment = WorldEnvironment.new()
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = NIGHT
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.45, 0.55, 0.50)
	e.ambient_light_energy = 0.35
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 1.1
	e.glow_enabled = true
	e.glow_intensity = 0.55
	e.glow_strength = 1.0
	e.glow_bloom = 0.03
	e.glow_hdr_threshold = 1.1
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	e.ssao_enabled = true
	e.ssr_enabled = true
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.035
	e.volumetric_fog_albedo = Color(0.55, 0.65, 0.58)
	e.volumetric_fog_emission = Color(0.02, 0.04, 0.03)
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.1
	env.environment = e
	world.add_child(env)
	cam = Camera3D.new()
	cam.fov = 42.0
	cam.near = 0.05
	cam.far = 60.0
	world.add_child(cam)
	_cam_home = _orbit_transform()
	cam.transform = _cam_home
	_cam_from = _cam_home
	_cam_to = _cam_home
	var key_l: DirectionalLight3D = DirectionalLight3D.new()
	key_l.light_color = Color(0.70, 0.80, 0.95)
	key_l.light_energy = 0.25
	key_l.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	world.add_child(key_l)
	# Le sol : une pierre sombre et polie, qui reflète la lueur de l'hélice.
	var floor_mi: MeshInstance3D = MeshInstance3D.new()
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(24.0, 24.0)
	floor_mi.mesh = pm
	var fm: StandardMaterial3D = StandardMaterial3D.new()
	fm.albedo_color = Color(0.06, 0.07, 0.06)
	fm.roughness = 0.22
	fm.metallic = 0.1
	floor_mi.material_override = fm
	world.add_child(floor_mi)
	_build_helix()
	for i: int in 2:
		var x: float = -SIDE_X if i == 0 else SIDE_X
		var ped: MeshInstance3D = MeshInstance3D.new()
		ped.name = "Socle_%s" % ["Avant", "Apres"][i]
		var cy: CylinderMesh = CylinderMesh.new()
		cy.top_radius = 0.78
		cy.bottom_radius = 0.88
		cy.height = 0.3
		cy.radial_segments = 48
		ped.mesh = cy
		var pmat: StandardMaterial3D = StandardMaterial3D.new()
		pmat.albedo_color = Color(0.36, 0.26, 0.16)
		pmat.roughness = 0.45
		pmat.metallic = 0.3
		ped.material_override = pmat
		ped.position = Vector3(x, 0.15, 0.7)
		world.add_child(ped)
		var ring: MeshInstance3D = MeshInstance3D.new()
		var tm: TorusMesh = TorusMesh.new()
		tm.inner_radius = 0.77
		tm.outer_radius = 0.80
		tm.rings = 64
		ring.mesh = tm
		ring.material_override = _emissive(SAP if i == 1 else Color(0.75, 0.85, 0.70), 0.8)
		ring.position = Vector3(x, 0.30, 0.7)
		world.add_child(ring)
		var stand: Node3D = Node3D.new()
		stand.position = Vector3(x, 0.30, 0.7)
		world.add_child(stand)
		var mount: PlantMount = PlantMount.new()
		mount.name = "Plante_%s" % ["Avant", "Apres"][i]
		mount.cam = cam
		stand.add_child(mount)
		stands.append(stand)
		mounts.append(mount)
		var spot: SpotLight3D = SpotLight3D.new()
		spot.light_color = Color(1.0, 0.88, 0.70) if i == 1 else Color(0.90, 0.92, 1.0)
		spot.light_energy = 9.0
		spot.spot_range = 8.0
		spot.spot_angle = 26.0
		spot.light_volumetric_fog_energy = 2.2
		spot.shadow_enabled = true
		spot.transform = Transform3D(Basis(), Vector3(x, 4.6, 1.6)).looking_at(Vector3(x, 0.6, 0.7), Vector3.UP)
		world.add_child(spot)
	# Les étincelles qui accompagnent la plante modifiée quand elle repousse.
	sparks = _motes(SAP, 90, Vector3(0.7, 0.9, 0.7), 1.8)
	sparks.position = Vector3(SIDE_X, 1.0, 0.7)
	sparks.emitting = false
	world.add_child(sparks)


## La caméra de la vue d'ensemble, selon l'orbite (lacet, tangage, zoom) autour du centre de la scène.
func _orbit_transform() -> Transform3D:
	var off: Vector3 = Vector3(0.0, 1.0, 7.6) * _zoom
	off = off.rotated(Vector3.RIGHT, _pitch).rotated(Vector3.UP, _yaw)
	return Transform3D(Basis(), PIVOT + off).looking_at(PIVOT, Vector3.UP)


func _helix_point(t: float, strand: int) -> Vector3:
	var a: float = TAU * HELIX_TURNS * t + (PI if strand == 1 else 0.0)
	return Vector3(cos(a) * HELIX_R, HELIX_Y0 + t * HELIX_H, sin(a) * HELIX_R)


func _build_helix() -> void:
	helix = Node3D.new()
	helix.name = "Helice"
	helix.position = HELIX_POS
	# À l'horizontale, comme l'hélice de l'établi : l'axe local Y du dessin devient l'axe X du monde.
	helix.rotation = Vector3(0.0, 0.0, -PI * 0.5)
	world.add_child(helix)
	# Les deux brins : des perles de sève, serrées.
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var n: int = 170
	mm.instance_count = n * 2
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.034
	sm.height = 0.068
	sm.radial_segments = 10
	sm.rings = 6
	mm.mesh = sm
	for s: int in 2:
		for i: int in n:
			mm.set_instance_transform(s * n + i, Transform3D(Basis(), _helix_point(float(i) / float(n - 1), s)))
	var strands: MultiMeshInstance3D = MultiMeshInstance3D.new()
	strands.name = "Brins"
	strands.multimesh = mm
	strands.material_override = _emissive(SAP.darkened(0.15), 0.7)
	helix.add_child(strands)
	# Les barreaux, d'un brin à l'autre.
	var rm: MultiMesh = MultiMesh.new()
	rm.transform_format = MultiMesh.TRANSFORM_3D
	rm.instance_count = RUNGS
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.012
	cyl.bottom_radius = 0.012
	cyl.height = 1.0
	cyl.radial_segments = 6
	rm.mesh = cyl
	for i: int in RUNGS:
		var t: float = (float(i) + 0.5) / float(RUNGS)
		var a: Vector3 = _helix_point(t, 0)
		var b: Vector3 = _helix_point(t, 1)
		var mid: Vector3 = (a + b) * 0.5
		var dir: Vector3 = (b - a)
		var y: Vector3 = dir.normalized()
		var x: Vector3 = y.cross(Vector3.UP).normalized() if absf(y.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
		var z: Vector3 = x.cross(y)
		rm.set_instance_transform(i, Transform3D(Basis(x, y * dir.length(), z), mid))
	var rungs: MultiMeshInstance3D = MultiMeshInstance3D.new()
	rungs.name = "Barreaux"
	rungs.multimesh = rm
	rungs.material_override = _emissive(Color(0.70, 0.85, 0.75), 0.35, 0.6)
	helix.add_child(rungs)
	var glow: OmniLight3D = OmniLight3D.new()
	glow.light_color = Color(0.75, 0.95, 0.70)
	glow.light_energy = 1.2
	glow.omni_range = 4.0
	glow.light_volumetric_fog_energy = 1.5
	glow.position = Vector3(0.0, HELIX_Y0 + HELIX_H * 0.5, 0.0)
	helix.add_child(glow)
	var motes: GPUParticles3D = _motes(SAP, 160, Vector3(0.9, HELIX_H * 0.5, 0.9), 5.0)
	motes.position = Vector3(0.0, HELIX_Y0 + HELIX_H * 0.5, 0.0)
	helix.add_child(motes)
	# Ce qui sert à la modification : le halo de la perle choisie, sa lumière, le faisceau, l'éclair, l'onde.
	halo = MeshInstance3D.new()
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = BEAD_R * 1.6
	tm.outer_radius = BEAD_R * 1.85
	tm.rings = 48
	halo.mesh = tm
	halo.material_override = _emissive(SAP, 1.4)
	world.add_child(halo)
	bead_light = OmniLight3D.new()
	bead_light.light_energy = 1.5
	bead_light.omni_range = 1.6
	world.add_child(bead_light)
	beam = MeshInstance3D.new()
	var bc: CylinderMesh = CylinderMesh.new()
	bc.top_radius = 0.05
	bc.bottom_radius = 0.02
	bc.height = 7.0
	beam.mesh = bc
	beam.material_override = _emissive(Color(1.0, 0.95, 0.80), 3.0, 0.0)
	beam.visible = false
	world.add_child(beam)
	wave = MeshInstance3D.new()
	var wt: TorusMesh = TorusMesh.new()
	wt.inner_radius = 0.96
	wt.outer_radius = 1.0
	wt.rings = 64
	wave.mesh = wt
	wave.material_override = _emissive(SAP, 2.5, 0.0)
	wave.visible = false
	world.add_child(wave)
	flash = OmniLight3D.new()
	flash.light_color = Color(1.0, 0.92, 0.75)
	flash.light_energy = 0.0
	flash.omni_range = 7.0
	flash.light_volumetric_fog_energy = 0.6
	world.add_child(flash)
	burst = _motes(SAP, 220, Vector3(0.05, 0.05, 0.05), 1.4)
	burst.one_shot = true
	burst.explosiveness = 0.95
	burst.emitting = false
	var bpm: ParticleProcessMaterial = burst.process_material as ParticleProcessMaterial
	bpm.direction = Vector3(0.0, 0.0, 1.0)
	bpm.spread = 180.0
	bpm.initial_velocity_min = 0.8
	bpm.initial_velocity_max = 2.4
	bpm.gravity = Vector3(0.0, -0.4, 0.0)
	bpm.damping_min = 1.0
	bpm.damping_max = 2.0
	world.add_child(burst)
	_build_rail()


func _build_rail() -> void:
	rail = Node3D.new()
	rail.name = "Reglette"
	world.add_child(rail)
	var rod: MeshInstance3D = MeshInstance3D.new()
	var cy: CylinderMesh = CylinderMesh.new()
	cy.top_radius = 0.008
	cy.bottom_radius = 0.008
	cy.height = RAIL_HALF * 2.0
	rod.mesh = cy
	rod.rotation = Vector3(0.0, 0.0, PI * 0.5)
	rod.material_override = _emissive(Color(0.80, 0.85, 0.75), 0.6, 0.7)
	rail.add_child(rod)
	for k: int in 3:
		var tick: MeshInstance3D = MeshInstance3D.new()
		var tb: BoxMesh = BoxMesh.new()
		tb.size = Vector3(0.012, 0.12 if k < 2 else 0.07, 0.012)
		tick.mesh = tb
		tick.material_override = _emissive(CURIO if k < 2 else Color(0.85, 0.88, 0.80), 1.8 if k < 2 else 0.8)
		rail.add_child(tick)
		rail_marks.append(tick)
	rail_now = MeshInstance3D.new()
	rail_now.name = "Reglette_Valeur"
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.06
	sm.height = 0.12
	rail_now.mesh = sm
	rail_now.material_override = _emissive(SAP, 2.0)
	rail.add_child(rail_now)
	rail_after = MeshInstance3D.new()
	rail_after.name = "Reglette_Visee"
	rail_after.mesh = sm
	rail_after.material_override = _emissive(Color(1, 1, 1), 1.2, 0.35)
	rail.add_child(rail_after)


func _rail_x(v: float) -> float:
	return clampf(v / maxf(edit_max, 0.1), -1.0, 1.0) * RAIL_HALF


## Place la réglette à la hauteur de la perle choisie et y pose la valeur du sachet et la valeur visée.
func _place_rail() -> void:
	var i: int = _index(axis)
	rail.visible = i >= 0
	if i < 0:
		return
	# Sous l'hélice, comme la réglette de l'établi.
	rail.position = Vector3(0.0, HELIX_POS.y - 0.62, HELIX_POS.z + 0.35)
	(rail_marks[0] as Node3D).position = Vector3(_rail_x(-species_bound), 0.0, 0.0)
	(rail_marks[1] as Node3D).position = Vector3(_rail_x(species_bound), 0.0, 0.0)
	(rail_marks[2] as Node3D).position = Vector3.ZERO
	var c: Color = loci[i]["color"]
	(rail_now.material_override as StandardMaterial3D).emission = c.lightened(0.2)
	(rail_now.material_override as StandardMaterial3D).albedo_color = c
	if not _editing:
		rail_now.position = Vector3(_rail_x(float(values(false).get(axis, 0.0))), 0.0, 0.0)
	rail_after.position = Vector3(_rail_x(float(values(true).get(axis, 0.0))), 0.0, 0.0)
	var curious: bool = absf(float(values(true).get(axis, 0.0))) > species_bound + 1e-4
	(rail_after.material_override as StandardMaterial3D).emission = CURIO if curious else Color(1, 1, 1)


## Des poussières lumineuses qui montent doucement dans une boîte.
func _motes(c: Color, amount: int, extents: Vector3, life: float) -> GPUParticles3D:
	var p: GPUParticles3D = GPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 25.0
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.22
	pm.gravity = Vector3(0.0, 0.03, 0.0)
	pm.scale_min = 0.5
	pm.scale_max = 1.3
	var fade: Gradient = Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.2, Color(1, 1, 1, 1))
	fade.add_point(0.7, Color(1, 1, 1, 0.8))
	var gt: GradientTexture1D = GradientTexture1D.new()
	gt.gradient = fade
	pm.color_ramp = gt
	p.process_material = pm
	var dot: SphereMesh = SphereMesh.new()
	dot.radius = 0.012
	dot.height = 0.024
	dot.radial_segments = 6
	dot.rings = 3
	var dm: StandardMaterial3D = _emissive(c, 4.0)
	dm.vertex_color_use_as_albedo = true
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dot.material = dm
	p.draw_pass_1 = dot
	p.visibility_aabb = AABB(-extents - Vector3.ONE * 2.0, extents * 2.0 + Vector3.ONE * 4.0)
	return p


## Où est la perle d'un locus, dans le monde (sur l'axe de l'hélice, à la hauteur de son barreau).
func bead_world(i: int) -> Vector3:
	var t: float = (float(i) + 0.5) / float(maxi(loci.size(), 1))
	# Juste devant l'hélice, pour qu'aucun brin ne la cache.
	return HELIX_POS + Vector3(-HELIX_H * 0.5 + HELIX_H * (0.05 + 0.90 * t), 0.0, HELIX_R + 0.12)


func _build_beads() -> void:
	for b: Node in beads:
		b.queue_free()
	beads.clear()
	bead_mats.clear()
	for i: int in loci.size():
		var l: Dictionary = loci[i]
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "Perle_" + String(l["id"])
		var sm: SphereMesh = SphereMesh.new()
		var rr: float = BEAD_R if bool(l["open"]) else BEAD_R * 0.7
		sm.radius = rr
		sm.height = rr * 2.0
		mi.mesh = sm
		var c: Color = l["color"]
		var m: StandardMaterial3D
		if bool(l["open"]):
			m = _emissive(c, 1.8)
		else:
			m = StandardMaterial3D.new()
			m.albedo_color = Color(c.darkened(0.3), 0.55)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.05
			m.metallic = 0.2
			m.emission_enabled = true
			m.emission = c.darkened(0.2)
			m.emission_energy_multiplier = 0.5
		mi.material_override = m
		mi.position = bead_world(i)
		world.add_child(mi)
		beads.append(mi)
		bead_mats.append(m)


# --------------------------------------------------------------------------------------------- interface

func _night_label(t: String, sz: int, col: Color = Color(0.90, 0.88, 0.78), italic: bool = false, weight: int = 400) -> Label:
	var l: Label = Label.new()
	l.text = t
	l.add_theme_font_override("font", UiStyle.font(weight, italic))
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _night_button(t: String, sz: int = 16) -> Button:
	var b: Button = Button.new()
	b.text = t
	b.add_theme_font_override("font", UiStyle.font(400, false, 1))
	b.add_theme_font_size_override("font_size", sz)
	for st: Array in [["normal", Color(0.06, 0.09, 0.07, 0.85), Color(0.55, 0.62, 0.48)], ["hover", Color(0.14, 0.19, 0.13, 0.95), SAP],
			["pressed", Color(0.85, 0.68, 0.32, 0.95), SAP], ["disabled", Color(0.06, 0.07, 0.06, 0.6), Color(0.3, 0.32, 0.28)], ["focus", Color(0, 0, 0, 0), SAP]]:
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = st[1]
		sb.border_color = st[2]
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		if st[0] == "focus":
			sb.draw_center = false
		b.add_theme_stylebox_override(String(st[0]), sb)
	b.add_theme_color_override("font_color", Color(0.92, 0.90, 0.80))
	b.add_theme_color_override("font_hover_color", SAP)
	b.add_theme_color_override("font_pressed_color", Color(0.10, 0.08, 0.04))
	b.add_theme_color_override("font_hover_pressed_color", Color(0.10, 0.08, 0.04))
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.46, 0.40))
	return b


func _build_ui() -> void:
	var top: VBoxContainer = VBoxContainer.new()
	top.position = Vector2(36, 26)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	var cap: Label = _night_label("ÉDITEUR DE GÉNOME", 13, SAP)
	cap.add_theme_font_override("font", UiStyle.font(400, false, 3))
	top.add_child(cap)
	title = _night_label("", 30, Color(0.98, 0.95, 0.84))
	title.name = "Chambre_Titre"
	top.add_child(title)
	seed_label = _night_label("", 14, Color(0.78, 0.80, 0.70), true)
	top.add_child(seed_label)
	close_b = _night_button("◂ Retour au labo", 15)
	close_b.name = "Chambre_Fermer"
	close_b.anchor_left = 1.0
	close_b.anchor_right = 1.0
	close_b.offset_left = -210
	close_b.offset_right = -30
	close_b.offset_top = 28
	close_b.offset_bottom = 64
	close_b.pressed.connect(func() -> void: closed.emit())
	add_child(close_b)
	for i: int in 2:
		var t: Label = _night_label("", 15, Color(0.95, 0.93, 0.84))
		t.name = "Chambre_Etiquette_%s" % ["Avant", "Apres"][i]
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.custom_minimum_size = Vector2(220, 0)
		add_child(t)
		tags.append(t)
	# Le pupitre, en bas.
	var desk: PanelContainer = PanelContainer.new()
	desk.name = "Chambre_Pupitre"
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.04, 0.82)
	sb.border_color = Color(0.85, 0.70, 0.38, 0.55)
	sb.border_width_top = 1
	sb.set_content_margin_all(14)
	desk.add_theme_stylebox_override("panel", sb)
	desk.anchor_top = 1.0
	desk.anchor_bottom = 1.0
	desk.anchor_right = 1.0
	desk.offset_top = -150
	add_child(desk)
	var cols: HBoxContainer = HBoxContainer.new()
	cols.add_theme_constant_override("separation", 26)
	desk.add_child(cols)
	var left: VBoxContainer = VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	cols.add_child(left)
	trait_label = _night_label("", 22, SAP)
	trait_label.name = "Chambre_Trait"
	left.add_child(trait_label)
	trait_help = _night_label("", 13, Color(0.78, 0.80, 0.70), true)
	trait_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(trait_help)
	var signs: HBoxContainer = HBoxContainer.new()
	signs.add_theme_constant_override("separation", 10)
	left.add_child(signs)
	minus_b = _night_button("", 15)
	minus_b.name = "Chambre_Moins"
	minus_b.toggle_mode = true
	minus_b.pressed.connect(func() -> void: _choose_sign(-1.0))
	signs.add_child(minus_b)
	plus_b = _night_button("", 15)
	plus_b.name = "Chambre_Plus"
	plus_b.toggle_mode = true
	plus_b.pressed.connect(func() -> void: _choose_sign(1.0))
	signs.add_child(plus_b)
	# Mode libre : le curseur du trait choisi, de « moins … » à « plus … », et ce qu'il dit.
	var srow: HBoxContainer = HBoxContainer.new()
	srow.add_theme_constant_override("separation", 10)
	srow.visible = false
	srow.name = "Chambre_Reglage"
	left.add_child(srow)
	trait_slider = HSlider.new()
	trait_slider.name = "Chambre_Curseur"
	trait_slider.step = 0.5
	trait_slider.custom_minimum_size = Vector2(260, 22)
	trait_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	trait_slider.value_changed.connect(_on_trait_slider)
	srow.add_child(trait_slider)
	trait_word = _night_label("", 14, Color(0.92, 0.90, 0.80))
	trait_word.name = "Chambre_Valeur"
	srow.add_child(trait_word)
	var mid: VBoxContainer = VBoxContainer.new()
	mid.custom_minimum_size = Vector2(330, 0)
	mid.add_theme_constant_override("separation", 6)
	cols.add_child(mid)
	var dl_row: HBoxContainer = HBoxContainer.new()
	mid.add_child(dl_row)
	var pl: Label = _night_label("POUSSE", 12, Color(0.70, 0.74, 0.64))
	pl.add_theme_font_override("font", UiStyle.font(400, false, 3))
	pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dl_row.add_child(pl)
	day_label = _night_label("", 14, Color(0.92, 0.90, 0.80))
	day_label.name = "Chambre_Jour"
	dl_row.add_child(day_label)
	day_slider = HSlider.new()
	day_slider.name = "Chambre_Pousse"
	day_slider.min_value = 0.0
	day_slider.step = 1.0
	day_slider.custom_minimum_size = Vector2(320, 22)
	day_slider.value_changed.connect(func(v: float) -> void:
		if not _editing:
			growing = false
			show_at(int(v)))
	mid.add_child(day_slider)
	replay_b = _night_button("★ Le jour où ça se voit le plus", 14)
	replay_b.name = "Chambre_Revoir"
	replay_b.pressed.connect(func() -> void:
		if best_day >= 0:
			show_at(best_day))
	mid.add_child(replay_b)
	var right: VBoxContainer = VBoxContainer.new()
	right.custom_minimum_size = Vector2(300, 0)
	right.add_theme_constant_override("separation", 6)
	cols.add_child(right)
	info_label = _night_label("", 13, Color(0.80, 0.82, 0.72), true)
	info_label.name = "Chambre_Distance"
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(info_label)
	why_label = _night_label("", 13, Color(1.0, 0.62, 0.48), true)
	why_label.name = "Chambre_Pourquoi"
	why_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(why_label)
	var act: HBoxContainer = HBoxContainer.new()
	act.add_theme_constant_override("separation", 12)
	right.add_child(act)
	cost_box = HBoxContainer.new()
	cost_box.name = "Chambre_Cout"
	cost_box.add_theme_constant_override("separation", 10)
	act.add_child(cost_box)
	go_b = _night_button("Modifier le génome", 18)
	go_b.name = "Chambre_Modifier"
	go_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go_b.pressed.connect(func() -> void:
		if not _editing:
			edit_requested.emit())
	act.add_child(go_b)
	_build_free_panel()
	# Le résultat, après la modification.
	result_box = VBoxContainer.new()
	result_box.name = "Chambre_Resultat"
	result_box.visible = false
	result_box.alignment = BoxContainer.ALIGNMENT_CENTER
	result_box.anchor_left = 0.5
	result_box.anchor_right = 0.5
	result_box.offset_left = -300
	result_box.offset_right = 300
	result_box.offset_top = 96
	result_box.add_theme_constant_override("separation", 10)
	add_child(result_box)
	result_label = _night_label("", 24, SAP)
	result_label.name = "Chambre_Variete"
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_box.add_child(result_label)
	result_b = _night_button("Voir à la grainothèque", 17)
	result_b.name = "Chambre_Voir"
	result_b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	result_box.add_child(result_b)


## Mode libre : en haut à droite, la fiche technique « espèce → conception », « Revenir à l'espèce » et « Garder ».
func _build_free_panel() -> void:
	free_panel = PanelContainer.new()
	free_panel.name = "Chambre_Fiche"
	free_panel.visible = false
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.04, 0.78)
	sb.border_color = Color(0.85, 0.70, 0.38, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(12)
	free_panel.add_theme_stylebox_override("panel", sb)
	free_panel.anchor_left = 1.0
	free_panel.anchor_right = 1.0
	free_panel.offset_left = -330
	free_panel.offset_right = -24
	free_panel.offset_top = 76
	add_child(free_panel)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	free_panel.add_child(col)
	var cap: Label = _night_label("FICHE : ESPÈCE → CONCEPTION", 12, SAP)
	cap.add_theme_font_override("font", UiStyle.font(400, false, 3))
	col.add_child(cap)
	sheet = GridContainer.new()
	sheet.name = "Chambre_Fiche_Valeurs"
	sheet.columns = 2
	sheet.add_theme_constant_override("h_separation", 10)
	sheet.add_theme_constant_override("v_separation", 0)
	col.add_child(sheet)
	species_b = _night_button("Revenir à l'espèce", 13)
	species_b.name = "Chambre_Espece"
	species_b.tooltip_text = "Efface tous les réglages (la plante de droite redevient l'espèce)"
	species_b.pressed.connect(func() -> void:
		z = {}
		_refresh()
		_regrow_wait = 0.05)
	col.add_child(species_b)
	var keep: HBoxContainer = HBoxContainer.new()
	keep.add_theme_constant_override("separation", 6)
	col.add_child(keep)
	name_edit = LineEdit.new()
	name_edit.name = "Chambre_Nom"
	name_edit.placeholder_text = "Nom de la conception"
	name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for st: String in ["normal", "focus"]:
		var eb: StyleBoxFlat = StyleBoxFlat.new()
		eb.bg_color = Color(0.06, 0.09, 0.07, 0.9)
		eb.border_color = SAP if st == "focus" else Color(0.55, 0.62, 0.48)
		eb.set_border_width_all(1)
		eb.set_corner_radius_all(4)
		eb.content_margin_left = 8
		eb.content_margin_right = 8
		name_edit.add_theme_stylebox_override(st, eb)
	name_edit.add_theme_color_override("font_color", Color(0.95, 0.93, 0.84))
	name_edit.add_theme_color_override("font_placeholder_color", Color(0.62, 0.64, 0.56))
	name_edit.add_theme_font_size_override("font_size", 13)
	keep.add_child(name_edit)
	keep_b = _night_button("Garder", 13)
	keep_b.name = "Chambre_Garder"
	keep_b.tooltip_text = "Range cette conception pour la comparer à d'autres (Concevoir ▸ Comparer)"
	keep_b.pressed.connect(keep_design)
	keep.add_child(keep_b)
	keep_note = _night_label("", 12, Color(0.78, 0.80, 0.70), true)
	keep_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	keep_note.custom_minimum_size = Vector2(300, 0)
	col.add_child(keep_note)


# ------------------------------------------------------------------------------------------------ données

## Mode libre : l'éditeur de génome sur la conception du panneau Conception `dp`, graine `seed_v` (celle du jardin).
func setup_free(dp: DesignPanel, seed_v: int) -> void:
	design = dp
	z = dp.z.duplicate()
	var s: TreeSim = dp.sim
	var sp: int = s.get_species()
	espece = String(s.get_species_ids()[sp])
	graine = maxi(seed_v, 1)
	species_bound = s.heredity_max_sigma()
	edit_max = s.heredity_edit_max_sigma()
	# Jusqu'à l'été de la 3e année (un arbre se distingue en grandissant) ; une planche, 110 jours après son semis.
	var probe: TreeSim = _trial({})
	total_days = (int(probe.get_produce_traits().get("sowing_doy", 0)) + 110) if probe.is_bed() else 2 * 365 + 210
	day_slider.max_value = float(total_days)
	loci = []
	for a: Dictionary in s.get_heredity_axes():
		var rameau: String = String(a.get("rameau", ""))
		loci.append({"id": String(a["id"]), "label": String(a["label"]), "color": AtelierScreen.GENE_COLORS.get(rameau, Color(0.8, 0.8, 0.6)),
			"open": true, "plus": String(a.get("plus", "")), "moins": String(a.get("moins", "")), "help": String(AtelierScreen.AXIS_HELP.get(String(a["id"]), ""))})
	axis = ""
	for l: Dictionary in loci:
		if z.has(String(l["id"])):
			axis = String(l["id"])
			break
	if axis == "" and not loci.is_empty():
		axis = String(loci[0]["id"])
	title.text = String(s.get_species_common_names()[sp])
	seed_label.text = "Ta conception, de la graine à l'été de la 3e année" if not probe.is_bed() else "Ta conception, du semis à la récolte"
	close_b.text = "◂ Retour au jardin"
	go_b.text = "Replanter au jardin"
	go_b.tooltip_text = "Refait pousser l'arbre du jardin de la graine avec cette conception (même graine, même météo)"
	result_b.text = "Voir au jardin"
	minus_b.visible = false
	plus_b.visible = false
	cost_box.visible = false
	(trait_slider.get_parent() as Control).visible = true
	trait_slider.min_value = -edit_max
	trait_slider.max_value = edit_max
	free_panel.visible = true
	_build_beads()
	_refresh()
	regrow()


func _on_trait_slider(v: float) -> void:
	if design == null or axis == "":
		return
	if is_zero_approx(v):
		z.erase(axis)
	else:
		z[axis] = v
	_refresh()
	# Les deux plantes repoussent quand le curseur s'arrête (chaque cran ne relance pas tout).
	_regrow_wait = 0.35


## Mode libre : la conception en cours est rangée (DesignStore, par le panneau Conception).
func keep_design() -> void:
	if design == null:
		return
	design.z = z.duplicate()
	var nom: String = design.keep_design(name_edit.text)
	name_edit.text = ""
	keep_note.text = "« %s » est gardée : Concevoir ▸ Comparer la fait pousser à côté d'autres." % nom


## Mode libre : la valeur du trait `id` en mots (« comme l'espèce », « nettement : plus … », « curiosité : … »).
func value_word(id: String) -> String:
	var l: Dictionary = locus(id)
	if design == null or l.is_empty():
		return ""
	return design.word(l, float(z.get(id, 0.0)))


func setup(st: AtelierState, k: String, l: Array, ax: String, sg: float) -> void:
	state = st
	key = k
	espece = AtelierState.species_of(k)
	loci = l
	axis = ax
	sign = sg if sg != 0.0 else 1.0
	graine = absi(hash(k)) % 100000 + 1
	total_days = st.trial_days(espece)
	species_bound = st._probe.heredity_max_sigma()
	edit_max = st._probe.heredity_edit_max_sigma()
	day_slider.max_value = float(total_days)
	title.text = st.seed_name(k)
	seed_label.text = "%s · %d sachet%s dans la grainothèque" % [ContestEdition.common_name(espece), int(st.stock.get(k, 0)), "s" if int(st.stock.get(k, 0)) > 1 else ""]
	_build_beads()
	_refresh()
	regrow()


func locus(id: String = "") -> Dictionary:
	var want: String = axis if id == "" else id
	for l: Dictionary in loci:
		if String(l["id"]) == want:
			return l
	return {}


func has_locus(id: String, open_only: bool = true) -> bool:
	var l: Dictionary = locus(id)
	return not l.is_empty() and (bool(l["open"]) or not open_only)


func select(id: String) -> void:
	if not has_locus(id) or id == axis:
		return
	axis = id
	_refresh()
	if design == null:  # en mode libre, les deux plantes ne dépendent pas du trait choisi
		regrow()


func set_sign(sg: float) -> void:
	if is_equal_approx(sg, sign):
		return
	sign = sg
	_refresh()
	regrow()


func _choose_sign(sg: float) -> void:
	set_sign(sg)
	sign_picked.emit(sg)
	_refresh()


## Les valeurs génétiques : aujourd'hui, et après la modification (axe et sens choisis).
func values(after: bool) -> Dictionary:
	var l: Dictionary = locus()
	if l.is_empty():
		return {}
	if design != null:
		return z if after else {}
	if not after:
		return l.get("now", {})
	return l.get("after_plus", {}) if sign > 0.0 else l.get("after_minus", {})


func _refresh() -> void:
	var l: Dictionary = locus()
	for i: int in beads.size():
		var sel: bool = String(loci[i]["id"]) == axis
		(beads[i] as MeshInstance3D).scale = Vector3.ONE * (1.45 if sel else 1.0)
		if bool(loci[i]["open"]):
			(bead_mats[i] as StandardMaterial3D).emission_energy_multiplier = 2.2 if sel else 1.5
	var i_sel: int = _index(axis)
	if i_sel >= 0:
		halo.position = bead_world(i_sel)
		bead_light.position = bead_world(i_sel) + Vector3(0.0, 0.0, 0.3)
		bead_light.light_color = loci[i_sel]["color"]
	halo.visible = i_sel >= 0
	_place_rail()
	if l.is_empty():
		trait_label.text = "Choisis un trait sur l'hélice"
		return
	trait_label.text = String(l["label"])
	trait_label.add_theme_color_override("font_color", (l["color"] as Color).lightened(0.25))
	trait_help.text = String(l.get("help", ""))
	minus_b.text = "− " + String(l.get("moins", "moins"))
	plus_b.text = "+ " + String(l.get("plus", "plus"))
	minus_b.button_pressed = sign < 0.0
	plus_b.button_pressed = sign > 0.0
	if design != null:
		_refresh_free()


## Mode libre : curseur et mot du trait choisi, perles des traits réglés, écart à l'espèce, fiche technique.
func _refresh_free() -> void:
	var v: float = float(z.get(axis, 0.0))
	trait_slider.set_value_no_signal(v)
	trait_slider.tooltip_text = "%s ← → %s" % [String(locus().get("moins", "moins")), String(locus().get("plus", "plus"))]
	trait_word.text = value_word(axis)
	trait_word.add_theme_color_override("font_color", CURIO if absf(v) > species_bound + 0.01 else Color(0.92, 0.90, 0.80))
	for i: int in beads.size():
		var id: String = String(loci[i]["id"])
		var set_v: bool = z.has(id)
		var sel: bool = id == axis
		# Un trait réglé : sa perle plus grosse et plus vive, violette pour une curiosité.
		(beads[i] as MeshInstance3D).scale = Vector3.ONE * (1.45 if sel else (1.25 if set_v else 1.0))
		var m: StandardMaterial3D = bead_mats[i]
		var c: Color = loci[i]["color"]
		m.emission = CURIO if set_v and absf(float(z[id])) > species_bound + 0.01 else (c.lerp(SAP, 0.35) if set_v else c)
		m.emission_energy_multiplier = 2.2 if sel else (3.0 if set_v else 1.2)
	var st: Array = design.status_of(z)
	info_label.text = String(st[0])
	info_label.add_theme_color_override("font_color", CURIO if bool(st[1]) else Color(0.80, 0.82, 0.72))
	why_label.text = ""
	go_b.disabled = _editing
	for c: Node in sheet.get_children():
		c.queue_free()
	for r: Array in design.sheet_rows(z):
		var nl: Label = _night_label(String(r[0]), 11, Color(0.78, 0.80, 0.70))
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sheet.add_child(nl)
		var mood: int = int(r[2])
		sheet.add_child(_night_label(String(r[1]), 11, Color(0.62, 0.90, 0.52) if mood > 0 else (Color(1.0, 0.70, 0.45) if mood < 0 else Color(0.92, 0.90, 0.80))))


func _index(id: String) -> int:
	for i: int in loci.size():
		if String(loci[i]["id"]) == id:
			return i
	return -1


## Écrit la distance à l'espèce, la raison d'un refus et le coût (par l'écran de l'atelier, qui sait le calculer).
func set_status(info: String, why: String, cost_items: Array, can_edit: bool) -> void:
	info_label.text = info
	why_label.text = why
	for c: Node in cost_box.get_children():
		c.queue_free()
	for it: Array in cost_items:
		var v: Array = AtelierIcons.value(String(it[0]), String(it[1]), 16, Color(0.95, 0.90, 0.75), 22)
		(v[1] as Label).add_theme_color_override("font_color", Color(0.95, 0.90, 0.75))
		(v[0] as Control).tooltip_text = String(it[2]) if it.size() > 2 else ""
		cost_box.add_child(v[0])
	go_b.disabled = not can_edit or _editing


# ------------------------------------------------------------------------------------------- les plantes

func _live() -> bool:
	return state != null or design != null


## Une plante d'essai avec ces valeurs génétiques (même graine pour les deux).
func _trial(v: Dictionary) -> TreeSim:
	if design == null:
		return state.trial_sim(espece, v, graine)
	var s: TreeSim = TreeSim.new()
	s.set_species(design.sim.get_species())
	s.set_free_curiosities(design.sim.get_free_curiosities())
	s.set_breeding(v)
	s.reset(graine)
	if s.is_bed():
		s.garden_action("auto", 0.0)
	return s


## Refait pousser les deux plantes depuis la graine, en accéléré.
func regrow() -> void:
	if not _live() or locus().is_empty():
		return
	# On cherche, semaine après semaine, le jour où les deux plantes diffèrent le plus, puis on s'y place. La
	# réglette de pousse reste libre : rien ne la fait avancer tout seul.
	growing = false
	best_day = -1
	_best = -1.0
	for i: int in 2:
		sims[i] = _trial(values(i == 1))
		grown[i] = 0
	var d: int = 0
	while d < total_days:
		var step: int = mini(7, total_days - d)
		for i: int in 2:
			(sims[i] as TreeSim).advance_days(float(step))
			grown[i] = d + step
		d += step
		var dd: float = difference()
		if dd > _best + 1e-4:
			_best = dd
			best_day = d
	show_at(maxi(best_day, 0))


## Combien les deux plantes diffèrent aujourd'hui, à vue : hauteur et couronne (relatives), feuillage, fleurs,
## fruits et maturité ; pour une planche, chaque mesure de la planche (relative).
func difference() -> float:
	var a: TreeSim = sims[0]
	var b: TreeSim = sims[1]
	if a == null or b == null:
		return 0.0
	var rel: Callable = func(x: float, y: float, floor_v: float) -> float: return absf(x - y) / maxf(maxf(absf(x), absf(y)), floor_v)
	var d: float = 0.0
	if a.is_bed():
		var ia: Dictionary = a.get_bed_info()
		var ib: Dictionary = b.get_bed_info()
		for k: Variant in ia.keys():
			var va: Variant = ia[k]
			var vb: Variant = ib.get(k, va)
			if (va is float or va is int) and (vb is float or vb is int):
				d += rel.call(float(va), float(vb), 0.2)
			elif va is bool and vb is bool and va != vb:
				d += 1.0
		return d
	d += rel.call(a.get_height_m(), b.get_height_m(), 0.3)
	d += rel.call(a.get_crown_radius_m(), b.get_crown_radius_m(), 0.2)
	d += absf(a.get_leaf_density() - b.get_leaf_density())
	d += 1.5 * absf(a.get_flower_density() - b.get_flower_density())
	d += 1.5 * absf(a.get_fruit_density() - b.get_fruit_density())
	d += absf(a.get_fruit_ripeness() - b.get_fruit_ripeness())
	# À différence égale, une plante plus grande se montre mieux qu'un semis.
	return d * (0.6 + 0.4 * minf(1.0, maxf(a.get_height_m(), b.get_height_m()) / 1.5))


## Montre les deux plantes au jour `d` (depuis le 1er janvier de la pousse).
func show_at(d: int) -> void:
	if not _live() or locus().is_empty():
		return
	d = clampi(d, 0, total_days)
	for i: int in 2:
		if sims[i] == null or grown[i] > d:
			sims[i] = _trial(values(i == 1))
			grown[i] = 0
		(sims[i] as TreeSim).advance_days(float(d - int(grown[i])))
		grown[i] = d
	show_day = float(d)
	_remount()


func _remount() -> void:
	for i: int in 2:
		if sims[i] == null:
			continue
		var m: PlantMount = mounts[i]
		m.scale = Vector3.ONE
		m.position = Vector3.ZERO
		var box: AABB = m.mount(sims[i] as TreeSim)
		var k: float = clampf(minf(PLANT_H / maxf(box.size.y, 0.05), PLANT_W / maxf(maxf(box.size.x, box.size.z), 0.05)), 0.05, 9.0)
		# Même échelle pour les deux plantes : c'est la plus grande qui la fixe, pour comparer à vue.
		if i == 1:
			var k0: float = (mounts[0] as PlantMount).scale.x
			var b0: AABB = (mounts[0] as PlantMount).get_meta("box", box)
			var kk: float = minf(k0, k)
			for j: int in 2:
				var mj: PlantMount = mounts[j]
				var bj: AABB = b0 if j == 0 else box
				mj.scale = Vector3.ONE * kk
				mj.position = Vector3(-bj.get_center().x * kk, -bj.position.y * kk, -bj.get_center().z * kk)
		else:
			m.scale = Vector3.ONE * k
			m.set_meta("box", box)
	_tags()


func _tags() -> void:
	var date: String = ContestEdition.date_text(posmod(int(show_day) - 1, 365))
	var years: int = int(show_day) / 365
	day_label.text = "%s%s%s" % ["★ " if int(show_day) == best_day else "", date, ("" if years == 0 else " · %de année" % (years + 1))]
	day_label.tooltip_text = "★ : le jour où les deux plantes diffèrent le plus." if int(show_day) == best_day else ""
	if not day_slider.has_focus():
		day_slider.set_value_no_signal(show_day)
	for i: int in 2:
		var s: TreeSim = sims[i]
		if s == null:
			continue
		var t: String = ("L'espèce" if i == 0 else "Ta conception") if design != null else ("Le sachet aujourd'hui" if i == 0 else "Après la modification")
		var h: float = float(s.get_bed_info().get("height_m", 0.0)) if s.is_bed() else s.get_height_m()
		var bits: Array = ["%s m" % UiStyle.num(h, 2)]
		if s.get_flower_density() > 0.05:
			bits.append("en fleur")
		if s.get_fruit_density() > 0.05:
			bits.append("en fruits")
		(tags[i] as Label).text = "%s\n%s" % [t, " · ".join(bits)]


func _process(delta: float) -> void:
	_t += delta
	if helix != null:
		helix.rotate_object_local(Vector3.UP, delta * _spin)
		halo.rotate_object_local(Vector3.UP, delta * 1.3)
		halo.rotation.x = PI * 0.5
	for st: Node3D in stands:
		st.rotate_y(delta * 0.12)
	if _regrow_wait > 0.0:
		_regrow_wait -= delta
		if _regrow_wait <= 0.0:
			regrow()
	if growing and _live():
		show_day = minf(show_day + delta / GROW_S * float(total_days), float(total_days))
		_remount_t -= delta
		if _remount_t <= 0.0 or show_day >= float(total_days):
			_remount_t = 0.12
			show_at(int(show_day))
			var dd: float = difference()
			if dd > _best + 1e-4:
				_best = dd
				best_day = int(show_day)
		if show_day >= float(total_days):
			growing = false
			# La pousse finie, on revient au jour où la différence se voit le plus.
			if best_day >= 0 and not _editing:
				show_at(best_day)
	if _cam_k < 1.0:
		_cam_k = minf(_cam_k + delta / 0.9, 1.0)
		var e: float = ease(_cam_k, -2.2)
		cam.transform = _cam_from.interpolate_with(_cam_to, e)
	elif not _editing:
		# La caméra suit l'orbite, avec un léger balancement pour que la scène respire.
		_cam_home = _orbit_transform()
		var sway: Transform3D = Transform3D(Basis(Vector3.UP, sin(_t * 0.15) * 0.05), Vector3.ZERO)
		cam.transform = Transform3D(Basis(), PIVOT) * sway * Transform3D(Basis(), -PIVOT) * _cam_home
	# Les étiquettes suivent les socles.
	for i: int in 2:
		if i < stands.size() and cam != null and cam.is_inside_tree():
			# Sur le côté extérieur du socle, à mi-hauteur de la plante.
			# Mode libre : côté intérieur (la fiche occupe le bord droit de l'écran).
			var out: bool = (i == 0) == (design == null)
			var p: Vector3 = (stands[i] as Node3D).global_position + Vector3((-1.0 if i == 0 else 1.0) * (1.0 if design == null else -1.0), 0.75, 0.0)
			if not cam.is_position_behind(p):
				var sp: Vector2 = cam.unproject_position(p)
				var tg: Label = tags[i]
				tg.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if out else HORIZONTAL_ALIGNMENT_LEFT
				tg.position = sp - Vector2(tg.size.x if out else 0.0, tg.size.y * 0.5)


func _move_cam(to: Transform3D) -> void:
	_cam_from = cam.transform
	_cam_to = to
	_cam_k = 0.0


# ------------------------------------------------------------------------------------------------ choisir

## La perle sous ce point de l'écran ("" sinon) : un rayon depuis la caméra contre chaque perle.
func pick_at(screen: Vector2) -> String:
	if cam == null or not cam.is_inside_tree():
		return ""
	var o: Vector3 = cam.project_ray_origin(screen)
	var d: Vector3 = cam.project_ray_normal(screen)
	var best: String = ""
	var best_t: float = INF
	for i: int in beads.size():
		var c: Vector3 = bead_world(i)
		var oc: Vector3 = o - c
		var b: float = oc.dot(d)
		var r: float = BEAD_R * 1.5  # une cible un peu plus large que la perle, sans toucher la voisine
		var disc: float = b * b - (oc.dot(oc) - r * r)
		if disc < 0.0:
			continue
		var t: float = -b - sqrt(disc)
		if t > 0.0 and t < best_t:
			best_t = t
			best = String(loci[i]["id"])
	return best


## Où apparaît la perle d'un locus à l'écran (pour viser un clic).
func bead_screen(id: String) -> Vector2:
	var i: int = _index(id)
	return cam.unproject_position(bead_world(i)) if i >= 0 else Vector2.ZERO


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if mb.pressed and not _editing:
				_zoom = clampf(_zoom * (0.92 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.08), 0.55, 1.35)
			accept_event()
			return
		if mb.button_index != MOUSE_BUTTON_LEFT and mb.button_index != MOUSE_BUTTON_RIGHT:
			return
		if mb.pressed:
			if _editing:
				skip()
				accept_event()
				return
			_dragging = true
			_drag_moved = 0.0
			accept_event()
			return
		# Relâché : un clic sans glisser choisit la perle visée ; un glisser a fait tourner la caméra.
		_dragging = false
		if _drag_moved > 6.0 or mb.button_index != MOUSE_BUTTON_LEFT:
			return
		var id: String = pick_at(mb.position)
		if id == "":
			return
		accept_event()
		if has_locus(id):
			Sfx.cue(self, "genome_perle")
			select(id)
			axis_picked.emit(id)
		_refresh()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if _dragging and not _editing:
			_drag_moved += mm.relative.length()
			_yaw = clampf(_yaw - mm.relative.x * 0.005, -1.1, 1.1)
			_pitch = clampf(_pitch - mm.relative.y * 0.004, -0.25, 0.45)
			return
		var id2: String = pick_at(mm.position)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if id2 != "" and has_locus(id2) else (Control.CURSOR_MOVE if _dragging else Control.CURSOR_ARROW)
		var l: Dictionary = locus(id2)
		tooltip_text = "Glisser pour tourner autour, molette pour s'approcher." if l.is_empty() else (String(l["label"]) + ("" if bool(l["open"]) else " : à trouver dans l'arbre des gènes")
			+ (" : " + value_word(id2) if design != null else ""))


# -------------------------------------------------------------------------------------------- modifier

## La modification, jouée : l'hélice s'arrête, la caméra s'approche de la perle, un faisceau la frappe, un éclair,
## une onde et une gerbe d'étincelles ; la caméra recule et la plante modifiée repousse. `variety` : le nom de la
## variété nouvelle. `done` est appelé à la fin (ou au premier clic, qui passe la scène).
func play_edit(variety: String, done: Callable) -> void:
	_editing = true
	_done_cb = done
	go_b.disabled = true
	result_label.text = variety if design != null else "Nouvelle variété : %s" % variety
	var i: int = maxi(_index(axis), 0)
	var bp: Vector3 = bead_world(i)
	var c: Color = loci[i]["color"] if not loci.is_empty() else SAP
	_move_cam(Transform3D(Basis(), bp + Vector3(0.5, 0.25, 2.7)).looking_at(bp, Vector3.UP))
	Sfx.cue(self, "genome_charge")
	var v0: float = float(values(false).get(axis, 0.0))
	var v1: float = float(values(true).get(axis, 0.0))
	_edit_tw = create_tween()
	_edit_tw.tween_property(self, "_spin", 0.0, 0.8)
	_edit_tw.tween_callback(func() -> void:
		beam.visible = true
		beam.position = bp + Vector3(0.0, 3.5, 0.0)
		(beam.material_override as StandardMaterial3D).albedo_color.a = 0.0)
	_edit_tw.tween_method(func(a: float) -> void:
		var m: StandardMaterial3D = beam.material_override as StandardMaterial3D
		m.albedo_color = Color(m.albedo_color, a)
		(beads[i] as MeshInstance3D).scale = Vector3.ONE * (1.45 + a * 0.6), 0.0, 0.9, 0.7)
	_edit_tw.tween_callback(func() -> void:
		flash.position = bp + Vector3(0.0, 0.0, 0.4)
		wave.visible = true
		wave.position = bp
		wave.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		burst.position = bp
		burst.restart()
		burst.emitting = true
		Sfx.cue(self, "genome_eclat")
		(bead_mats[i] as StandardMaterial3D).emission = c.lerp(Color.WHITE, 0.5)
		(bead_mats[i] as StandardMaterial3D).emission_energy_multiplier = 4.0)
	_edit_tw.tween_method(func(k: float) -> void:
		flash.light_energy = 7.0 * (1.0 - k) * (1.0 - k)
		wave.scale = Vector3.ONE * (0.15 + k * 3.5)
		(wave.material_override as StandardMaterial3D).albedo_color.a = 1.0 - k
		var m: StandardMaterial3D = beam.material_override as StandardMaterial3D
		m.albedo_color = Color(m.albedo_color, 0.9 * (1.0 - k))
		# La perle de la réglette glisse de la valeur du sachet à la valeur visée.
		rail_now.position.x = _rail_x(lerpf(v0, v1, smoothstep(0.0, 1.0, k))), 0.0, 1.0, 1.1)
	_edit_tw.tween_callback(func() -> void:
		beam.visible = false
		wave.visible = false
		(bead_mats[i] as StandardMaterial3D).emission = c.lerp(SAP, 0.35)
		(bead_mats[i] as StandardMaterial3D).emission_energy_multiplier = 5.0
		(beads[i] as MeshInstance3D).scale = Vector3.ONE * 1.45
		_spin = 0.25
		# La caméra recule vers la plante modifiée, qui repousse sous des étincelles.
		var target: Vector3 = (stands[1] as Node3D).global_position + Vector3(0.0, 0.9, 0.0)
		_move_cam(Transform3D(Basis(), target + Vector3(-0.9, 0.55, 3.4)).looking_at(target, Vector3.UP))
		sparks.emitting = true
		Sfx.cue(self, "genome_pousse")
		sims[1] = _trial(values(true))
		grown[1] = 0
		show_day = 0.0
		growing = true)
	_edit_tw.tween_interval(GROW_S * 0.85)
	_edit_tw.tween_callback(func() -> void: _finish())


## Passe la scène de la modification (un clic pendant qu'elle se joue).
func skip() -> void:
	if not _editing:
		return
	if _edit_tw != null and _edit_tw.is_valid():
		_edit_tw.kill()
	beam.visible = false
	wave.visible = false
	flash.light_energy = 0.0
	_spin = 0.25
	growing = false
	rail_now.position.x = _rail_x(float(values(true).get(axis, 0.0)))
	show_at(total_days)
	_finish()


func _finish() -> void:
	if not _editing:
		return
	_editing = false
	sparks.emitting = false
	_move_cam(_cam_home)
	result_box.visible = true
	go_b.disabled = true
	if _done_cb.is_valid():
		var cb: Callable = _done_cb
		_done_cb = Callable()
		cb.call()


func _ready() -> void:
	if Game.is_automation() or DisplayServer.get_name() == "headless":
		return
	var st: AudioStream = load("res://audio/bruitages/genome_chambre.ogg") as AudioStream
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	if st != null:
		ambience = AudioStreamPlayer.new()
		ambience.stream = st
		ambience.bus = "Musique" if AudioServer.get_bus_index("Musique") >= 0 else "Master"
		ambience.volume_db = -40.0
		add_child(ambience)
		ambience.play()
		create_tween().tween_property(ambience, "volume_db", -15.0, 2.0)
	# La musique du lieu s'efface sous l'ambiance de la chambre ; elle revient à la sortie.
	_music = get_tree().get_first_node_in_group(Music.GROUP)
	if _music != null:
		_music_db = float(_music.get("volume_db"))
		_music.call("fade_to", -40.0, 1.5)


## Échap ferme l'éditeur (pendant la modification, la passe).
func _unhandled_key_input(event: InputEvent) -> void:
	var k: InputEventKey = event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if _editing:
			skip()
		else:
			closed.emit()


func _exit_tree() -> void:
	if _music != null and is_instance_valid(_music):
		_music.call("fade_to", _music_db, 1.5)
