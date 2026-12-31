extends Node3D
## Dendrologia main scene: tree meshes, soil cross-section, light, camera, HUD, simulation stepping.

const REBUILD_INTERVAL: float = 0.1       # max ~10 mesh rebuilds per second
const FRAME_BUDGET_MS: float = 8.0        # max time spent simulating per frame
const MAX_BACKLOG_SECONDS: float = 1.0    # drop simulated time beyond this (UI never freezes)
## Départ de la vitrine du mode libre (Game.start_simulation, vitrine), en pause : le 11 mai (jour 130 de l'année, 0 = 1er janvier).
const VITRINE_DAY: float = 130.0

var sim: TreeSim = TreeSim.new()
var hud: Hud
var cam: OrbitCamera
var sun: DirectionalLight3D
var env: Environment
## Ambient light from a sky used for lighting only (the background stays the painted canvas): brighter from
## above than from below, so the underside of the crown is darker and warmer (see _apply_ambient).
var sky_mat: ShaderMaterial
var _sky_c: Color = Color(-1, -1, -1)
## Contact shadow on the ground at the foot of the trunk: a disc just above the soil surface that darkens what is
## under it (multiply), sized by the trunk. (A Decal would not do: the ground materials are drawn as transparent.)
var foot_shadow: MeshInstance3D
var foot_mat: ShaderMaterial
## DENDRO_FX_OFF=ao,hemi,soft,spec,flutter,foot : rendering effects turned off (A/B frame-time measures).
var _fx_off: PackedStringArray = PackedStringArray()

var wood_mi: MeshInstance3D
var leaf_mi: MeshInstance3D
## Feuillage HD (foliage_hd.gd) : les rameaux en 3D de la couronne de leaf_mi ; null avec DENDRO_FOLIAGE=cartes.
var foliage: FoliageHd = null
var flower_mi: MeshInstance3D
var flower_mat: ShaderMaterial
var leaf_mat: ShaderMaterial
var _tex_cache: Dictionary = {}   # species look key -> {leaf, bark}
var _oak_bark: Array[ImageTexture] = []
var _oak_leaf: ImageTexture
var root_mi: MeshInstance3D
var fine_root_mi: MeshInstance3D
var fine_root_mat: ShaderMaterial
var soil: SoilBlock
## The meadow around the plug, cut along the view (Landscape), and the region of the painted horizon.
var landscape: Landscape
var region: String = "pres"
var backdrop: Backdrop
var guides: Guides
var leaf_fall: GPUParticles3D
var leaf_fall_mat: StandardMaterial3D
var bark_mat: StandardMaterial3D   # the bark look (tuned by species / age); drawn through bark_shader (sway)
var bark_shader: ShaderMaterial    # WindSway.make_bark_shader, parameters copied from bark_mat
var root_mat: ShaderMaterial
var flux_panel: FluxPanel        # per-kind flux toggles, legend and live values (shown with Flux)
var prune_tool: PruneTool         # pruning tool « Taille » (T), wounds, control ghost
var save_flow: SaveFlow           # save / load: F5 / F9, autosave, loading card (save_flow.gd)
var time_bar: TimeBar             # mode libre : curseur du temps, vue côte à côte (time_bar.gd)
var flux: RootFlux               # root material + water / nutrient flux (dashes, motes)
var mech_panel: MechPanel         # static mechanics « Mécanique » (M): wind slider, safety, critical speeds
var design_panel: DesignPanel     # « Conception » (D) : caractères héréditaires réglables, curiosités comprises
var design_editor: GenomeChamber  # l'éditeur de génome plein écran où l'on règle cette conception (D, « Concevoir »)
var _editor_was_playing: bool = false
var compare_panel: ComparePanel   # « Comparer » (K) : conceptions gardées, poussées côte à côte
var savoir_panel: SavoirPanel     # « Savoir » (B) : valeurs publiées de l'espèce, savoir-faire
var botany_screen: BotanyScreen   # « Botanique » (N), plein écran : clé de classification et fiche de chaque plante
var mech_mi: MeshInstance3D       # the wood coloured by safety factor, shown instead of the bark while the panel is open
# Wind (wind_sway.gd): smoothed mean wind of the display, sway phases, sway parameters of the tree (TreeSim.get_sway).
var flowers: FlowerView           # flowers and fruits drawn in 3D (flower_mesh.gd), read by OrganViews
var buds: BudView                # winter buds on the leafless tree (bud_view.gd)
var _seed_view: SeedView          # vue « Graine » : la poignée tombée au pied de l'arbre (seed_view.gd)
var _seed_species: int = -2       # espèce dont _seed_look et _husk_look sont tirés
var _seed_look: Dictionary = {}
var _husk_look: Dictionary = {}
var _wind_u: float = 0.0
var _wind_az: float = 0.0
var _sway_phase: float = 0.0
var _flutter_phase: float = 0.0
var _sway: Dictionary = {}
var _sway_age: float = 10.0
var _storm_show: float = 0.0       # a storm asked for now: shown as a gust for a few seconds (m/s, decays)
var _debris: Array[Dictionary] = []   # falling / fallen branches: {node, pivot, axis, t}
var _fallen: bool = false         # the tree is uprooted: drawn lying down
var _root_plate: MeshInstance3D
const DEBRIS_FALL_S: float = 1.4
const DEBRIS_LIFE_S: float = 25.0
var _mech_mesh_age: float = 10.0
const MECH_MESH_INTERVAL: float = 0.15  # tinted wood rebuilt at most ~7 times a second while the slider moves
var _last_water_q: int = -1
# Tree stats cached once per frame (the core getters walk the tree: crown radius is not free).
var _stats_dirty: bool = true
const STATS_INTERVAL: float = 0.1  # while playing, the stats (crown and root walks in the core) at most 10 times a second
var _stats_age: float = 0.0
var tree_h: float = 0.0
var tree_crown_r: float = 0.0
var tree_root_depth: float = 0.0
var _litter_smooth: float = 0.0
var _fall_color: Color = Color(0.72, 0.42, 0.12)
var _fresh_smooth: float = 0.5
var _vigor_smooth: float = 1.0

var _wood_ver: int = -1
var _leaf_ver: int = -1
var _flower_ver: int = -1
var _bark_fissures: float = 0.85
var _root_ver: int = -1
var _rr: int = 0
# Fast time-lapse foliage: above TL_SPEED_DPS the leaf mesh is only rebuilt from a summer snapshot (a full
# crown that grows) and the season is drawn per frame by the leaf shader (_update_foliage_season): at
# several years per second a rebuilt-per-phase crown would strobe between bare and leafy.
const TL_SPEED_DPS: float = 1.5 * 365.0
const TL_SMOOTH_S: float = 0.1  # the seasonal look is low-passed: at 10 years/s it settles on the yearly mean
var _req_tl: bool = false       # the background build in flight was asked for in time-lapse mode
var _req_tl_base: Color = Color.WHITE
var _leaf_tl: bool = false      # the leaf mesh shown is such a summer crown (shader season on)
var _tl_base: Color = Color.WHITE  # leaf colour of that summer snapshot
var _tl_keep: float = 1.0       # low-passed leaf density (share of cards shown)
var _tl_col_w: Color = Color.WHITE  # low-passed leaf colour x density (/ _tl_keep: the leaf-area mean colour)
var _tl_sen_w: float = 0.0      # low-passed autumn styling x density
var proc_ms_sum: float = 0.0   # own _process() cost (sim + rebuild + HUD), for the bench
var proc_ms_max: float = 0.0
var rebuild_counts: Array[int] = [0, 0, 0, 0]  # wood, leaf, root, flower (stats / self-test)
var envelope_ms: float = 0.0   # time spent turning the root envelope into the soil goal (bench)
var _envelope_pending: bool = false
var _envelope_age: float = 10.0

var playing: bool = true
var benching: bool = false     # DENDRO_BENCH time-lapse: the death of the trunk does not pause it
var speed_dps: float = 1.0
## La nuit, 0 (jour) à 1 (nuit noire), quand le jour et la nuit se suivent (_update_daylight).
var _night: float = 0.0
var accumulator: float = 0.0
var mesh_dirty: bool = true
var since_rebuild: float = 1.0
var seed_value: int = 1
var frame_count: int = 0
var _root_spread: float = 0.0
var _peak_h: float = 0.0       # tallest the live tree has been since the last reset (framing floor)
var _last_phase: int = -1
# Récit (docs/jeu/conception.md §7.2, §7.4) : rien de cela ne sert hors du récit, tout est gardé par ces variables.
## Plafond d'avance (jour moteur) posé par le PassageController : l'accéléré ne dépasse pas un jalon ; -1 = aucun.
var advance_cap_day: int = -1
## Mode incrustation (tree_insert.gd) : {path, yaw_deg, pitch_deg, sun_az, sun_h, sun_color}, posé avant l'entrée dans
## l'arbre de scène. Rempli : ni HUD, ni sol, ni accroches ; un arbre chargé, une caméra, une lumière, rien d'autre.
var insert_cfg: Dictionary = {}
var passage: PassageController


func _ready() -> void:
	if not insert_cfg.is_empty():
		_ready_insert()
		return
	seed_value = randi() % 1000000
	var seed_env: String = OS.get_environment("DENDRO_SEED")
	if seed_env != "":
		seed_value = int(seed_env)
	var soil_env: String = OS.get_environment("DENDRO_SOIL")
	if soil_env != "":
		sim.set_soil(int(soil_env))

	var species_env: String = OS.get_environment("DENDRO_SPECIES")
	if species_env != "":
		sim.set_species(_species_from_env(species_env))
	# Arboretum choice from the title screen (the DENDRO_* variables above take precedence).
	var cfg: Dictionary = Game.take_pending()
	var start_days: float = 0.0
	var load_path: String = SaveFlow.requested_load(cfg)  # « Charger » choice or DENDRO_LOAD
	region = String(cfg.get("region", "pres"))
	if OS.get_environment("DENDRO_REGION") != "":
		region = OS.get_environment("DENDRO_REGION")
	if cfg.has("plante"):
		# Vue 3D d'une plante de l'atelier : une copie déjà poussée (Game.open_plant_view), pas de reset.
		sim = cfg["plante"] as TreeSim
		seed_value = sim.get_seed()
	elif not cfg.is_empty() and not cfg.has("load"):
		if seed_env == "" and int(cfg["seed"]) >= 0:
			seed_value = int(cfg["seed"])
		if soil_env == "":
			sim.set_soil(int(cfg["soil"]))
		if species_env == "":
			sim.set_species(int(cfg["species"]))
		if int(cfg["years"]) > 0:
			# Le printemps de cette année-là ; la vitrine du mode libre s'ouvre en mai, feuilles faites.
			start_days = float(cfg["years"]) * 365.0 + (VITRINE_DAY if cfg.get("vitrine", false) else 100.0)
	# Mode libre : les curiosités du panneau « Conception » poussent telles qu'on les règle ; une plante de
	# l'atelier ou du récit reste bornée à son espèce.
	sim.set_free_curiosities(not cfg.has("plante") and not cfg.has("story"))
	# Mode libre : copies annuelles de l'arbre pour le curseur du temps (TimeBar) ; gardées à travers reset et chargement.
	sim.time_enable(not cfg.has("plante") and not cfg.has("story") and insert_cfg.is_empty())
	# « Ajouter une plante » : le génome tiré (graine, croisement) ou réglé (OGM), l'origine et les parents.
	if cfg.has("breeding"):
		sim.set_breeding(cfg["breeding"])
	if cfg.has("origin"):
		sim.set_lineage(String(cfg["origin"]), PackedStringArray(cfg.get("parents", PackedStringArray())))
	if not cfg.has("plante"):
		sim.reset(seed_value)
	# A save: reset to its species / soil / seed now, regrow it by replay in the background (SaveFlow).
	var load_error: String = sim.begin_load(load_path) if load_path != "" else ""
	if load_path != "" and load_error == "":
		seed_value = sim.get_seed()
	if start_days > 0.0:
		_advance_days_direct(start_days)
	_apply_window_overrides()
	_build_environment()
	_build_ground()
	_build_tree_nodes()
	cam = OrbitCamera.new()
	add_child(cam)
	# L'ambiance de la vue 3D (audio/outils/compose_ambiances.py, « plante ») ; fondu enchaîné depuis l'atelier.
	Music.play_on(self, "res://audio/musique/plante.ogg", 2.5, Music.AMBIANCE_DB)
	# Toute l'interface de la vue 3D en parchemin (2026-12-29), comme l'atelier : les fabriques d'UiStyle rendent du
	# papier (l'écran titre aussi ; aucun écran ne le remet à faux : l'ordre de sortie et d'entrée des scènes
	# n'est pas garanti).
	UiStyle.paper = true
	hud = Hud.new()
	add_child(hud)
	if cfg.has("plante"):
		hud.set_plant_view()
		hud.back_requested.connect(Game.go_title)
	elif cfg.has("story"):
		# Un passage du récit : l'arbre est celui du récit, pas de choix d'espèce, de terrain ni de graine.
		hud.hide_site_controls()
	hud.play_toggled.connect(func(on: bool) -> void: playing = on)
	hud.speed_changed.connect(func(d: float) -> void: speed_dps = d)
	hud.drought_toggled.connect(func(on: bool) -> void: sim.set_drought(on))
	hud.shelter_selected.connect(_on_shelter_selected)
	hud.new_seed_requested.connect(_new_seed)
	hud.set_soil_names(sim.get_soil_names())
	hud.select_soil(sim.get_soil())
	hud.soil_selected.connect(_on_soil_selected)
	hud.set_species_names(sim.get_species_common_names(), sim.get_species_names(), sim.get_species_categories())
	hud.select_species(sim.get_species())
	hud.species_selected.connect(_on_species_selected)
	_apply_species_look()
	hud.soil_opacity_changed.connect(func(v: float) -> void: soil.set_opacity(v))
	hud.overlay_changed.connect(_apply_overlay)
	flux_panel = FluxPanel.new(flux.view)
	hud.register_panel("flux", flux_panel, "Flux de l'arbre")
	hud.guides_toggled.connect(func(on: bool) -> void: guides.set_shown(on))
	hud.storm_requested.connect(_on_storm_button)
	hud.root_view_requested.connect(func() -> void: cam.toggle_root_view())
	hud.pause_requested.connect(func() -> void: _open_pause_menu(true))
	prune_tool = PruneTool.new()
	add_child(prune_tool)
	prune_tool.setup(self)
	hud.jump_requested.connect(func(y: int) -> void: prune_tool.jump_years(y))
	hud.view_requested.connect(_on_view_requested)
	hud.plate_requested.connect(open_plant_plate)
	hud.gallery_requested.connect(func() -> void:
		save_flow.autosave()  # la plante reste dans « Mes plantes »
		Game.go_gallery())
	save_flow = SaveFlow.new()
	save_flow.name = "SaveFlow"
	add_child(save_flow)
	save_flow.setup(self, load_path, load_error)
	if not cfg.has("plante") and not cfg.has("story"):
		time_bar = TimeBar.new()
		time_bar.setup(self)  # curseur du temps et vue côte à côte (time_bar.gd, time_compare.gd)
	hud.save_requested.connect(save_flow.quick_save)
	hud.load_requested.connect(save_flow.quick_load)
	mech_panel = MechPanel.new(sim)
	mech_panel.host = self
	hud.register_panel("meca", mech_panel, "Mécanique")
	design_panel = DesignPanel.new(sim)
	design_panel.host = self
	hud.register_panel("conception", design_panel, "Conception")
	hud.design_editor = open_design_editor
	if cfg.has("breeding"):
		design_panel.rebuild(cfg["breeding"])
	if bool(cfg.get("open_editor", false)):
		open_design_editor.call_deferred()  # l'OGM : l'éditeur de génome s'ouvre dès l'arrivée
	compare_panel = ComparePanel.new(sim)
	compare_panel.host = self
	hud.register_panel("comparer", compare_panel, "Comparer")
	savoir_panel = SavoirPanel.new(sim)
	hud.register_panel("savoir", savoir_panel, "Savoir")
	botany_screen = BotanyScreen.new(sim, self)
	hud.set_botany(botany_screen)
	hud.mech_toggled.connect(func(on: bool) -> void:
		if on:
			mech_panel.refresh())
	hud.hover.cam = cam.get_camera()
	hud.hover.sim = sim
	_apply_overlay(hud.overlay)
	guides.soil = soil
	guides.cam = cam
	cam.wedge_dir = soil.wedge_dir
	cam.soil = soil
	hud.set_seed_text(seed_value)
	if cfg.get("vitrine", false):
		# Le temps attend le joueur ou la joueuse : arrivée en pause, Lecture (ou Espace) part à 1 an en 10 s.
		hud.set_speed_days(Hud.SPEED_YEAR_IN_10S)
		hud.set_playing(false)
	if cfg.has("story"):
		passage = PassageController.new()
		passage.name = "PassageController"
		add_child(passage)
		passage.setup(self, cfg["story"])
	_rebuild_meshes(start_days > 0.0)
	_settle_view()
	hud.update_from(sim)
	print("[dendro] TreeSim loaded: age=%.3f y, height=%.2f m, seed=%d" % [sim.get_age_years(), sim.get_height_m(), seed_value])
	var shot: String = OS.get_environment("DENDRO_SHOT")
	if SaveFlow.env_hook_active():
		save_flow.run_env_hooks()  # DENDRO_SAVE / DENDRO_LOAD
	elif OS.get_environment("DENDRO_SELFTEST") == "1":
		_run_selftest()
	elif OS.get_environment("DENDRO_BENCH") != "":
		_run_bench(float(OS.get_environment("DENDRO_BENCH")), shot)
	elif shot != "":
		_screenshot_and_quit(shot)
	elif OS.get_environment("DENDRO_ARRIVEE_SHOT") != "":
		_arrival_shot(OS.get_environment("DENDRO_ARRIVEE_SHOT"))


## DENDRO_ARRIVEE_SHOT=<png absolu> : l'arrivée en 3D telle que le joueur ou la joueuse la voit (parcours réel depuis
## l'écran titre, ni pause forcée ni avance) ; enregistre la vue après ~1,5 s, écrit lecture et vitesse, quitte.
func _arrival_shot(path: String) -> void:
	for i: int in 90:
		await get_tree().process_frame
	print("[dendro] arrivée : lecture=%s vitesse=%.1f j/s âge=%.2f ans" % [str(playing), speed_dps, sim.get_age_years()])
	if DisplayServer.get_name() != "headless":
		var img: Image = get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		print("[dendro] arrivée enregistrée (%d) -> %s" % [img.save_png(path), path])
	get_tree().quit()


## DENDRO_SPECIES: a registry id or latin name (`picea_abies`, « Picea abies »), or an index (indices shift when
## a species file is added: prefer ids).
func _species_from_env(v: String) -> int:
	if v.is_valid_int():
		return int(v)
	var i: int = sim.find_species(v)
	if i < 0:
		push_warning("DENDRO_SPECIES: unknown species %s" % v)
		return sim.get_default_species()
	return i


## A saved tree replaced the seedling (SaveFlow, once the replay is done): the refresh of a new seed,
## without resetting the simulation.
func on_tree_loaded() -> void:
	seed_value = sim.get_seed()
	_after_species_change(sim.get_breeding())  # une conception chargée garde ses réglages
	_clear_debris()
	if "_peak_h" in self:
		set("_peak_h", 0.0)
	if prune_tool != null:
		prune_tool.on_reset()
	_apply_species_look()
	hud.set_seed_text(seed_value)
	hud.force_ring_refresh()
	hud.reset_history()
	hud.drought_button.set_pressed_no_signal(sim.get_drought())
	hud.show_shelter(GreenhouseSpaces.index_of(sim.get_greenhouse()))
	_apply_landscape()
	accumulator = 0.0
	soil.reset()
	cam.reset_view()
	_stats_dirty = true
	_litter_smooth = 0.0
	_last_water_q = -1
	_wood_ver = -1
	_leaf_ver = -1
	_flower_ver = -1
	_root_ver = -1
	mesh_dirty = true
	_rebuild_meshes(true)
	_settle_view()
	on_mechanics_stale()


func _clear_debris() -> void:
	for d: Dictionary in _debris:
		(d["node"] as Node3D).queue_free()
	_debris.clear()
	sim.take_wind_debris()


func _new_seed() -> void:
	_apply_seed(randi() % 1000000)


## Changing the soil restarts the same seed on the new site, so the two trees can be compared.
func _on_soil_selected(index: int) -> void:
	sim.set_soil(index)
	_apply_seed(seed_value)


## Changing the species restarts the same seed with the other tree (same site).
func _on_species_selected(index: int) -> void:
	sim.set_species(index)
	sim.set_breeding({})  # une conception vaut pour son espèce
	_apply_seed(seed_value)
	_after_species_change({})


## « Conception » (D, menu « Concevoir ») : l'éditeur de génome en plein écran sur la conception de l'arbre du jardin
## (GenomeChamber.setup_free). Le jardin est en pause pendant ce temps. « Replanter au jardin » joue la modification,
## puis « Voir au jardin » refait pousser l'arbre de la graine avec ces valeurs.
func open_design_editor() -> void:
	if design_editor != null and is_instance_valid(design_editor):
		return
	_editor_was_playing = hud.is_playing()
	hud.set_playing(false)
	design_editor = GenomeChamber.new()
	hud.add_overlay(design_editor)
	design_editor.setup_free(design_panel, seed_value)
	design_editor.closed.connect(func() -> void: close_design_editor(false))
	design_editor.edit_requested.connect(func() -> void:
		design_editor.play_edit("Ta conception est prête : l'arbre du jardin va repousser de la graine avec elle.", func() -> void: pass))
	design_editor.result_b.pressed.connect(func() -> void: close_design_editor(true))


## Ferme l'éditeur ; `replant` : l'arbre du jardin repousse avec la conception de l'éditeur.
func close_design_editor(replant: bool) -> void:
	if design_editor == null or not is_instance_valid(design_editor):
		return
	if replant:
		design_panel.z = design_editor.z.duplicate()
		design_panel._sync_sliders()
		design_panel.replant()
	else:
		# La conception réglée reste dans le panneau (la rouvrir la retrouve), sans replanter.
		design_panel.z = design_editor.z.duplicate()
		design_panel._sync_sliders()
	design_editor.queue_free()
	design_editor = null
	if _editor_was_playing and not replant:
		hud.set_playing(true)


## Panneau « Conception » et « Comparer » : replante l'espèce `index` avec les valeurs génétiques `z` (même graine).
func set_design(index: int, z: Dictionary) -> void:
	var changed: bool = index != sim.get_species()
	sim.set_species(index)
	sim.set_breeding(z)
	if changed:
		hud.select_species(index)
	_apply_seed(seed_value)
	_after_species_change(z)


func _after_species_change(z: Dictionary) -> void:
	if design_panel != null:
		design_panel.rebuild(z)  # les caractères héréditaires changent avec l'espèce
	if savoir_panel != null:
		savoir_panel.refresh()



## Bark, leaf and info-panel look of the species now simulated (textures are generated on first use and
## cached; the oak ones are the startup default).
func _apply_species_look() -> void:
	_apply_landscape()
	var fis: float = sim.get_bark_fissures()
	var lent: float = sim.get_bark_lenticels()
	var lobes: int = sim.get_leaf_lobes()
	var palmate: bool = sim.get_leaf_palmate()
	var serr: float = sim.get_leaf_serration()
	var arr: Vector4 = sim.get_leaf_arrangement()  # leaves per shoot, tip bunching, petiole ratio, droop
	var leaf_type: int = sim.get_leaf_type()  # 0 broad, 1 needle, 2 scale
	var fruit_kind: int = ProcTextures.fruit_look_kind(sim)
	var key: String = "%d|%.2f|%.2f|%.2f|%.3f|%.3f|%s|%d|%.1f|%s|%d" % [lobes, serr, fis, lent, sim.get_leaf_length_m(),
		sim.get_leaf_width_m(), arr, leaf_type, sim.get_leaf_cluster_size(), palmate, sim.get_leaf_leaflets() * 10 + sim.get_leaves_per_node() + (1000 if sim.get_leaf_pinnate_leaflets() else 0) + int(sim.get_leaf_leaflet_aspect() * 100.0) * 10000 + int(sim.get_leaf_lobe_depth() * 100.0) * 1000000]
	if not _tex_cache.has(key):
		var t0: int = Time.get_ticks_msec()
		var oak_leaf_look: bool = lobes > 0 and not palmate and sim.get_leaf_leaflets() == 0 and sim.get_leaves_per_node() == 1 and arr.is_equal_approx(Vector4(7.0, 0.75, 0.06, 0.15))
		if oak_leaf_look and absf(fis - 0.85) < 0.01 and lent < 0.01 and leaf_type == 0:
			_tex_cache[key] = {"leaf": _oak_leaf, "bark": _oak_bark}  # the startup oak textures
		elif leaf_type != 0:
			# Conifers: needle sprays (needle length = 1 / card size in needle lengths; tufts from tip bunching,
			# needle angle from droop).
			_tex_cache[key] = {
			"leaf": ProcTextures.make_needle_cluster_texture(1.0 / maxf(sim.get_leaf_cluster_size(), 1.5), arr.y, arr.w),
			"bark": ProcTextures.make_bark_textures(fis, lent),
			}
		else:
			_tex_cache[key] = {
			"leaf": ProcTextures.make_leaf_cluster_texture(lobes, serr, sim.get_leaf_length_m(), sim.get_leaf_width_m(),
				arr.x, arr.y, arr.z, arr.w, palmate, ProcTextures.LEAF_SIZE, 0.0, sim.get_leaf_leaflets(), sim.get_leaves_per_node() > 1,
				sim.get_leaf_pinnate_leaflets(), sim.get_leaf_leaflet_aspect(), sim.get_leaf_lobe_depth()),
			"bark": ProcTextures.make_bark_textures(fis, lent),
			}
		print("[dendro] species textures generated in %d ms" % (Time.get_ticks_msec() - t0))
	var entry: Dictionary = _tex_cache[key]
	leaf_mat.set_shader_parameter("leaf_tex", entry["leaf"])
	if foliage != null:
		leaf_mat.set_shader_parameter("leaf_tex", foliage.setup_species(sim))  # atlas HD, aussi pour les cartes plates
	_apply_fruit_look(fruit_kind)
	var bt: Array[ImageTexture] = entry["bark"]
	bark_mat.albedo_texture = bt[0]
	bark_mat.normal_texture = bt[1]
	_bark_fissures = fis
	ProcTextures.set_bark_look(bark_mat, sim.get_bark_gloss(), fis)
	if bark_shader != null:
		WindSway.sync_bark(bark_shader, bark_mat)
		ProcTextures.apply_scan(bark_shader, sim.get_bark_scan())
	if hud != null:
		hud.select_species(sim.get_species())
		hud.set_bark_color(sim.get_bark_color())


## Fruit (and, for conifers, strobilus) texture of the species' fruit kind (ProcTextures.fruit_textures).
func _apply_fruit_look(kind: int) -> void:
	var pair: Array = ProcTextures.fruit_textures(kind)
	flower_mat.set_shader_parameter("flower_tex", ProcTextures.flower_texture(sim.get_blossom_shape(), pair[0]))
	flower_mat.set_shader_parameter("fruit_tex", ProcTextures.fruit_card_texture(sim.get_fruit_spines(), pair[1]))


func _apply_seed(new_seed: int) -> void:
	seed_value = new_seed
	sim.reset(seed_value)
	_sway = {}  # the sway of the tree just replaced (refreshed every 2 s otherwise)
	_clear_debris()
	_peak_h = 0.0
	if prune_tool != null:
		prune_tool.on_reset()
	_apply_species_look()
	hud.set_seed_text(seed_value)
	hud.force_ring_refresh()
	hud.reset_history()
	hud.reset_drought_button()
	hud.show_shelter(GreenhouseSpaces.index_of(sim.get_greenhouse()))
	_apply_landscape()
	accumulator = 0.0
	_last_water_q = -1
	soil.reset()
	cam.reset_view()
	_stats_dirty = true
	_litter_smooth = 0.0
	_last_water_q = -1
	_wood_ver = -1
	_leaf_ver = -1
	_flower_ver = -1
	_root_ver = -1
	mesh_dirty = true


func _build_environment() -> void:
	# No sky and no ground planes: the background is a 2-D gradient canvas (Backdrop), see BG_CANVAS.
	backdrop = Backdrop.new()
	add_child(backdrop)
	env = Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -5
	_fx_off = OS.get_environment("DENDRO_FX_OFF").split(",", false)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.64, 0.64, 0.64)  # neutral-ish; tinted by season in _update_view_state
	env.ambient_light_energy = 0.68
	if not _fx_off.has("hemi"):
		var sh: Shader = Shader.new()
		sh.code = """
shader_type sky;
uniform vec3 top = vec3(0.7);
uniform vec3 horizon = vec3(0.64);
uniform vec3 bottom = vec3(0.3);
void sky() {
	float y = EYEDIR.y;
	COLOR = y >= 0.0 ? mix(horizon, top, smoothstep(0.0, 0.7, y)) : mix(horizon, bottom, smoothstep(0.0, 0.35, -y));
}
"""
		sky_mat = ShaderMaterial.new()
		sky_mat.shader = sh
		var sky: Sky = Sky.new()
		sky.sky_material = sky_mat
		sky.radiance_size = Sky.RADIANCE_SIZE_32
		sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
		env.sky = sky
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_sky_contribution = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = false
	env.sdfgi_enabled = false
	env.volumetric_fog_enabled = false
	env.fog_enabled = false
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 120.0  # fitted to the tree and the camera in _update_view_state
	sun.shadow_normal_bias = 1.5
	sun.light_energy = 1.2
	sun.rotation_degrees = Vector3(-50.0, 62.0, 0.0)
	if not _fx_off.has("soft"):
		# Soft shadows: penumbra widening away from the occluder (the leaves' shadows on the ground blur),
		# lower biases so the shadows of the leaf cards stay attached to them.
		# 0.4° (the sun's disc is 0.53°): at 1.2° the leaves' shadows on the ground fade away. Cost (100-year
		# oak, 1600x900): ~1.2 ms of GPU per frame; with 0 (plain PCF) ~0.1 ms, but hard-edged.
		sun.light_angular_distance = 0.4
		sun.shadow_bias = 0.04
		sun.shadow_normal_bias = 1.0
	add_child(sun)

	foot_shadow = MeshInstance3D.new()
	foot_shadow.name = "FootShadow"
	var disc: PlaneMesh = PlaneMesh.new()
	disc.size = Vector2(2.0, 2.0)
	foot_shadow.mesh = disc
	foot_shadow.position.y = 0.02
	foot_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sh2: Shader = Shader.new()
	sh2.code = """
shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float strength = 0.5;
uniform float clip_radius = 1000.0;  // the soil plug: nothing beyond its rim
uniform float wedge_dir = 0.0;       // nor over the wedge cut out of it (SoilBlock.solid_at)
uniform float wedge_half = 0.0;
varying vec3 wpos;
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float d = length(UV * 2.0 - 1.0);
	float r = length(wpos.xz);
	float off = abs(mod(atan(wpos.x, wpos.z) - wedge_dir + PI, TAU) - PI);
	if (d >= 1.0 || r > clip_radius || (r > 0.3 && off < wedge_half)) discard;
	ALBEDO = vec3(0.0);
	ALPHA = strength * pow(1.0 - d, 1.6);
}
"""
	foot_mat = ShaderMaterial.new()
	foot_mat.shader = sh2
	foot_shadow.material_override = foot_mat
	foot_shadow.visible = not _fx_off.has("foot")
	add_child(foot_shadow)


## Self-test: the wood mesh's tangents (mesh.rs emit_rings) agree with the ones Godot computes itself from the
## positions, normals and UVs (MikkTSpace, as for an imported model): same direction along u, same bitangent
## sign, so the bark normal map is lit from the right side.
func _check_bark_tangents() -> void:
	if wood_mi.mesh == null or wood_mi.mesh.get_surface_count() == 0:
		_check("bark tangents agree with Godot's MikkTSpace", false, "no wood mesh")
		return
	var arr: Array = wood_mi.mesh.surface_get_arrays(0)
	var ours: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT]
	var st: SurfaceTool = SurfaceTool.new()
	st.create_from_arrays(arr)
	st.generate_tangents()
	var ref: PackedFloat32Array = st.commit_to_arrays()[Mesh.ARRAY_TANGENT]
	var n: int = mini(ours.size(), ref.size()) / 4
	var agree: int = 0
	for i: int in n:
		var a: Vector3 = Vector3(ours[4 * i], ours[4 * i + 1], ours[4 * i + 2])
		var b: Vector3 = Vector3(ref[4 * i], ref[4 * i + 1], ref[4 * i + 2])
		if a.dot(b) > 0.8 * a.length() * b.length() and signf(ours[4 * i + 3]) == signf(ref[4 * i + 3]):
			agree += 1
	_check("bark tangents agree with Godot's MikkTSpace", n > 100 and agree >= int(0.9 * n),
		"%d / %d vertices" % [agree, n])


## Ambient light: the sky gradient follows env.ambient_light_color (season, night), set only when it changes
## (the sky's radiance is recomputed then).
func _apply_ambient() -> void:
	if sky_mat == null:
		return
	var c: Color = env.ambient_light_color
	if absf(c.r - _sky_c.r) + absf(c.g - _sky_c.g) + absf(c.b - _sky_c.b) < 0.01:
		return
	_sky_c = c
	# From above as the flat ambient it replaces, a little cooler; from below (the ground, the crown's own
	# shade) darker and warm.
	sky_mat.set_shader_parameter("top", Vector3(c.r * 0.98, c.g * 1.02, c.b * 1.10))
	sky_mat.set_shader_parameter("horizon", Vector3(c.r * 0.95, c.g * 0.95, c.b * 0.95))
	sky_mat.set_shader_parameter("bottom", Vector3(c.r * 0.68, c.g * 0.58, c.b * 0.44))


func _mat(c: Color, rough: float = 0.9) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


func _build_tree_nodes() -> void:
	# All textures are generated once, here (a few hundred ms at startup).
	var t0: int = Time.get_ticks_msec()
	var bark_tex: Array[ImageTexture] = ProcTextures.make_bark_textures()   # oak bark: also used for roots
	var leaf_tex: ImageTexture = ProcTextures.make_leaf_cluster_texture()  # oak leaves
	_oak_bark = bark_tex
	_oak_leaf = leaf_tex
	print("[dendro] procedural textures generated in %d ms" % (Time.get_ticks_msec() - t0))
	wood_mi = MeshInstance3D.new()
	bark_mat = ProcTextures.make_bark_material(bark_tex)
	WindSway.setup()
	bark_shader = WindSway.make_bark_shader()
	WindSway.sync_bark(bark_shader, bark_mat)
	wood_mi.material_override = bark_shader
	add_child(wood_mi)
	leaf_mi = MeshInstance3D.new()
	leaf_mat = ProcTextures.make_leaf_material(leaf_tex)
	leaf_mi.material_override = leaf_mat
	add_child(leaf_mi)
	if FoliageHd.enabled():
		foliage = FoliageHd.new()
		foliage.source_mat = leaf_mat
		add_child(foliage)
		foliage.set_far(leaf_mi, 0.0)  # l'arbre du mode libre : toujours les rameaux (les voisins d'une parcelle : plot_bench.gd)
	flower_mi = MeshInstance3D.new()
	flower_mat = ProcTextures.make_flower_material(ProcTextures.make_flower_texture(), ProcTextures.make_fruit_texture())
	flower_mi.material_override = flower_mat
	flower_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flower_mi)
	# Arc « fleurs » : fleurs placées par l'architecture (seule accroche de main.gd, voir flower_mesh.gd).
	flowers = FlowerView.new(self)
	add_child(flowers)
	# Bourgeons d'hiver, sur l'arbre nu (bud_view.gd).
	buds = BudView.new(self)
	add_child(buds)
	# Arc « potager » : planches de culture dessinées par instances (seule accroche, voir garden_view.gd).
	add_child(GardenView.new(self))
	flux = RootFlux.new(bark_tex)
	add_child(flux)
	root_mi = MeshInstance3D.new()
	root_mi.name = "Roots"
	root_mat = flux.root_mat
	root_mi.material_override = root_mat
	add_child(root_mi)
	fine_root_mi = MeshInstance3D.new()
	fine_root_mi.name = "FineRoots"
	fine_root_mat = flux.fine_root_mat
	fine_root_mi.material_override = fine_root_mat
	fine_root_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fine_root_mi)
	mech_mi = MeshInstance3D.new()
	mech_mi.name = "MechanicsWood"
	mech_mi.material_override = WindSway.make_vertex_color_shader(0.85, false, false)
	mech_mi.visible = false
	add_child(mech_mi)
	_build_leaf_fall()


## The painted horizon of the region, turned to the plant's third (gardens, orchards, forest), and the ground.
## Under the big greenhouse (GreenhouseSpaces): its painting, turned to the space's third, on stone paving.
func _apply_landscape() -> void:
	if landscape == null or backdrop == null:
		return
	var space: int = GreenhouseSpaces.index_of(sim.get_greenhouse())
	if space >= 0:
		backdrop.set_landscape("serre", int(GreenhouseSpaces.SPACES[space][5]))
		landscape.set_forest(0.0)
		landscape.set_paved(1.0)
		return
	landscape.set_paved(0.0)
	var cats: PackedStringArray = sim.get_species_categories()
	var i: int = sim.get_species()
	var cat: String = cats[i] if i >= 0 and i < cats.size() else ""
	var sector: int = 2 if cat in ["Feuillus", "Résineux"] else (1 if cat == "Fruitiers" else 0)
	backdrop.set_landscape(region, sector)
	landscape.set_forest(1.0 if sector == 2 else 0.0)


## Plein air (-1) ou un espace de la grande serre, à partir d'aujourd'hui (journalisé : une sauvegarde le rejoue).
func _on_shelter_selected(index: int) -> void:
	if index < 0 or index >= GreenhouseSpaces.SPACES.size():
		sim.clear_greenhouse()
	else:
		var s: Array = GreenhouseSpaces.SPACES[index]
		sim.set_greenhouse_watered(float(s[2]), float(s[3]), float(s[4]), GreenhouseSpaces.IRRIGATION)
	_apply_landscape()


## Diorama plug (soil cylinder with a wedge cut away) and the scale references.
func _build_ground() -> void:
	soil = SoilBlock.new()
	add_child(soil)
	landscape = Landscape.new()
	add_child(landscape)
	guides = Guides.new()
	add_child(guides)


## A few falling leaves during leaf fall (GPU particles, low count).
func _build_leaf_fall() -> void:
	leaf_fall = GPUParticles3D.new()
	leaf_fall.amount = 70
	leaf_fall.lifetime = 8.0
	leaf_fall.emitting = false
	leaf_fall.local_coords = false
	leaf_fall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leaf_fall.visibility_aabb = AABB(Vector3(-60.0, -10.0, -60.0), Vector3(120.0, 90.0, 120.0))
	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(2.0, 0.5, 2.0)
	pm.direction = Vector3(0.0, -1.0, 0.0)
	pm.spread = 60.0
	pm.initial_velocity_min = 0.0
	pm.initial_velocity_max = 0.4
	pm.gravity = Vector3(0.0, -1.6, 0.0)
	pm.damping_min = 0.8
	pm.damping_max = 1.4
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 1.3
	pm.turbulence_noise_scale = 1.6
	pm.scale_min = 0.8
	pm.scale_max = 1.4
	leaf_fall.process_material = pm
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.16, 0.11)
	leaf_fall_mat = StandardMaterial3D.new()
	leaf_fall_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	leaf_fall_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaf_fall_mat.roughness = 1.0
	q.material = leaf_fall_mat
	leaf_fall.draw_pass_1 = q
	add_child(leaf_fall)


## Rebuilds the meshes whose own version changed (all of them when `force`). Outside `force` at most
## ONE mesh is rebuilt per call (round-robin, so none starves) and the four rebuilds land on different
## frames instead of one big hitch.
func _rebuild_meshes(force: bool = false) -> void:
	if force:
		sim.mesh_invalidate()  # a background build of an older state must not land over this one
	var vers: Array[int] = [sim.get_wood_version(), sim.get_leaf_version(), sim.get_root_version(), sim.get_flower_version()]
	var have: Array[int] = [_wood_ver, _leaf_ver, _root_ver, _flower_ver]
	for step: int in 4:
		var k: int = (_rr + step) % 4
		if not force and vers[k] == have[k]:
			continue
		var t0: int = Time.get_ticks_usec()
		match k:
			0:
				wood_mi.mesh = sim.build_wood_mesh()
				_wood_ver = vers[0]
				flux.mark_geometry_dirty()
			1:
				leaf_mi.mesh = sim.build_leaf_mesh()
				if foliage != null:
					foliage.set_buffers(sim.build_leaf_sprigs())
				_leaf_ver = vers[1]
				_leaf_tl = false
			2:
				root_mi.mesh = sim.build_root_mesh()
				fine_root_mi.mesh = sim.build_fine_root_mesh()
				_root_ver = vers[2]
				_envelope_pending = true  # applied in _process, at most 4 times per second
				flux.set_fine_roots(fine_root_mi.mesh)
				flux.mark_geometry_dirty()
			_:
				flower_mi.mesh = sim.build_flower_mesh()
				_flower_ver = vers[3]
		Prof.add(["gd.mesh.wood", "gd.mesh.leaf", "gd.mesh.roots", "gd.mesh.flower"][k], t0)
		rebuild_counts[k] += 1
		if not force:
			_rr = (k + 1) % 4
			break
	mesh_dirty = false
	since_rebuild = 0.0


## Keeps the meshes in step with the simulation without stalling the frame: the stale ones are built on
## the binding's worker thread from a snapshot of the tree (TreeSim.mesh_request) and swapped in together
## when ready (at most one build in flight, at most one swap per REBUILD_INTERVAL). The leaves, the biggest
## upload, go in the frame after the rest so no single frame pays for everything.
func _update_meshes_async() -> void:
	var ready: int = sim.mesh_poll()
	if ready != 0:
		var first: int = ready & ~2
		_install_meshes(sim.mesh_take(first if first != 0 else ready))
		return
	var tl: bool = _timelapse()
	if _leaf_tl and not tl:
		_leaf_ver = -1  # slowed down or paused: the true leaf mesh of today again (the shader season holds till then)
	if since_rebuild < REBUILD_INTERVAL or sim.mesh_busy():
		return
	if tl and sim.get_phase() != 3:
		return  # time-lapse: snapshots in full summer leaf only (phase 3, mature)
	var mask: int = _stale_mask()
	sim.set_leaf_sprigs(foliage != null)
	if mask != 0 and sim.mesh_request(mask):
		since_rebuild = 0.0
		_req_tl = tl
		_req_tl_base = sim.get_leaf_color()


func _timelapse() -> bool:
	return playing and speed_dps >= TL_SPEED_DPS


## Per-frame foliage season of a time-lapse summer crown (leaf shader uniforms, see make_leaf_material):
## share of cards shown = leaf density, tint = today's leaf colour / the snapshot's summer colour, autumn
## styling from the phase; low-passed over TL_SMOOTH_S, colour and styling weighted by the leaf density (what
## the eye averages: a bare winter adds no colour, an oak's dead winter leaves add their brown).
func _update_foliage_season(delta: float) -> void:
	leaf_mat.set_shader_parameter("tl_on", 1.0 if _leaf_tl else 0.0)
	if not _leaf_tl:
		return
	var k: float = 1.0 - exp(-delta / TL_SMOOTH_S)
	var dens: float = clampf(sim.get_leaf_density(), 0.0, 1.0)
	_tl_keep = lerpf(_tl_keep, dens, k)
	_tl_col_w = _tl_col_w.lerp(sim.get_leaf_color() * dens, k)
	_tl_sen_w = lerpf(_tl_sen_w, _autumn_look() * dens, k)
	var w: float = maxf(_tl_keep, 0.001)
	var c: Color = _tl_col_w / w
	var b: Color = _tl_base
	leaf_mat.set_shader_parameter("tl_keep", _tl_keep)
	leaf_mat.set_shader_parameter("tl_tint", Vector3(c.r / maxf(b.r, 0.02), c.g / maxf(b.g, 0.02),
		c.b / maxf(b.b, 0.02)).clamp(Vector3.ZERO, Vector3(8.0, 8.0, 8.0)))
	leaf_mat.set_shader_parameter("tl_sen", clampf(_tl_sen_w / w, 0.0, 1.0))


## 1 when the leaves on the tree are autumn or dead winter leaves (colouring, leaf fall, dormancy), else 0.
## Evergreens: never (their winter crown is green; only the cast cohort yellows).
func _autumn_look() -> float:
	if sim.get_evergreen():
		return 0.0
	var phase: int = sim.get_phase()
	return 1.0 if phase == 4 or phase == 5 or phase == 0 else 0.0


## Bit mask of the meshes whose version moved on (1 wood, 2 leaves, 4 roots, 8 flowers).
func _stale_mask() -> int:
	var m: int = 0
	if sim.get_wood_version() != _wood_ver:
		m |= 1
	if sim.get_leaf_version() != _leaf_ver:
		m |= 2
	if sim.get_root_version() != _root_ver:
		m |= 4
	if sim.get_flower_version() != _flower_ver:
		m |= 8
	return m


## Swaps in a finished background build (TreeSim.mesh_take: [kinds, versions, wood, leaf, roots, fine roots, flowers]).
func _install_meshes(r: Array) -> void:
	if r.is_empty():
		return
	var kinds: int = r[0]
	var vers: PackedInt64Array = r[1]
	if kinds & 1:
		wood_mi.mesh = r[2]
		_wood_ver = vers[0]
		flux.mark_geometry_dirty()
		rebuild_counts[0] += 1
	if kinds & 2:
		leaf_mi.mesh = r[3]
		if foliage != null and r.size() > 7:
			foliage.set_buffers(r[7])
		_leaf_ver = vers[1]
		if _req_tl and not _leaf_tl:
			_tl_keep = clampf(sim.get_leaf_density(), 0.0, 1.0)  # start the smoothed season from today
			_tl_col_w = sim.get_leaf_color() * _tl_keep
			_tl_sen_w = _autumn_look() * _tl_keep
		_leaf_tl = _req_tl
		_tl_base = _req_tl_base
		rebuild_counts[1] += 1
	if kinds & 4:
		root_mi.mesh = r[4]
		fine_root_mi.mesh = r[5]
		_root_ver = vers[2]
		_envelope_pending = true
		flux.set_fine_roots(fine_root_mi.mesh)
		flux.mark_geometry_dirty()
		rebuild_counts[2] += 1
	if kinds & 8:
		flower_mi.mesh = r[6]
		_flower_ver = vers[3]
		rebuild_counts[3] += 1
	mesh_dirty = false


## Wind of the display: today's mean wind (smoothed; in time-lapse the yearly average) or a storm just asked for,
## sway of the tree in the shaders (wind_sway.gd), falling branches, the tree lying down once uprooted.
func _update_wind(delta: float) -> void:
	var w: Vector3 = sim.get_wind_today()  # mean, gust, direction (towards)
	var target: float = w.x
	if _storm_show > 0.0:
		target = maxf(target, _storm_show / 1.49)  # mean wind of the gust (EN 1991-1-4 peak factor at 10 m)
		_storm_show = maxf(0.0, _storm_show - delta * 6.0)
	var tau: float = 2.0 if _timelapse() else 0.6
	_wind_u = lerpf(_wind_u, target, 1.0 - exp(-delta / tau))
	_wind_az = w.z
	_sway_age += delta
	if _sway.is_empty() or (_sway_age > 2.0 and not _timelapse()) or _sway_age > 8.0:
		_sway_age = 0.0
		_sway = sim.get_sway()
	var f: float = clampf(float(_sway.get("freq_hz", 0.3)), 0.05, 3.0)
	# En pause, le vent s'arrête avec le temps du jeu : l'arbre reste figé dans sa dernière pose.
	var dt: float = delta if playing else 0.0
	_sway_phase = fmod(_sway_phase + TAU * f * dt, TAU * 1000.0)
	var ff: float = minf(f * WindSway.FLUTTER_RATIO, WindSway.FLUTTER_MAX_HZ)
	_flutter_phase = fmod(_flutter_phase + TAU * ff * dt, TAU * 1000.0)
	WindSway.apply(_wind_az, 0.0 if _fallen else _wind_u, _sway, _sway_phase, _flutter_phase)
	_update_debris(delta)
	_update_fallen()


## Broken parts (TreeSim.take_wind_debris): each falls from its break point to the ground, rotating about the break,
## then lies there for a while (a display effect, not simulated).
func _update_debris(delta: float) -> void:
	for d: Dictionary in sim.take_wind_debris():
		var mesh: ArrayMesh = d["mesh"]
		if mesh == null or mesh.get_surface_count() == 0:
			continue
		var pivot: Vector3 = d["pivot"]
		var holder: Node3D = Node3D.new()
		holder.name = "WindDebris"
		holder.position = pivot
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = bark_mat
		mi.position = -pivot
		holder.add_child(mi)
		add_child(holder)
		var a: float = deg_to_rad(_wind_az)
		var wd: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var axis: Vector3 = Vector3.UP.cross(wd).normalized()
		# Shots and fast time-lapse: no animation, the branch lies on the ground at once.
		var t0: float = DEBRIS_FALL_S if (_timelapse() or OS.get_environment("DENDRO_SHOT") != "") else 0.0
		_debris.append({"node": holder, "pivot": pivot, "axis": axis, "drift": wd, "t": t0})
	var keep: Array[Dictionary] = []
	for d: Dictionary in _debris:
		var holder: Node3D = d["node"]
		d["t"] = float(d["t"]) + delta
		var t: float = float(d["t"])
		var k: float = clampf(t / DEBRIS_FALL_S, 0.0, 1.0)
		var fall: float = k * k  # accelerating fall
		var pivot: Vector3 = d["pivot"]
		holder.position = Vector3(pivot.x, lerpf(pivot.y, 0.15, fall), pivot.z) + (d["drift"] as Vector3) * (1.5 * fall)
		holder.basis = Basis(d["axis"] as Vector3, 1.35 * fall)
		if t > DEBRIS_LIFE_S:
			holder.queue_free()
		else:
			keep.append(d)
	_debris = keep


## Uprooted (chablis): the core already lays the dead stem on the ground (`ShootSystem::lay_down`, towards where the
## wind blew); the display adds the torn-out root plate standing on its edge at the base. Stump sprouts, when the
## species has them, grow upright from the collar.
func _update_fallen() -> void:
	var up: Vector2 = sim.get_uprooted()
	var fallen: bool = up.x >= 0.0
	if fallen == _fallen:
		return
	_fallen = fallen
	if fallen:
		var a: float = deg_to_rad(up.y)
		var wd: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var axis: Vector3 = Vector3.UP.cross(wd).normalized()
		var plate_r: float = clampf(0.025 * sim.get_collar_diameter_cm(), 0.8, 3.0)
		# The plate turned with the stem (86 deg, as in the core), hinged at the collar.
		var rot: Basis = Basis(axis, deg_to_rad(86.0))
		var xf: Transform3D = Transform3D(rot, Vector3.ZERO)
		if _root_plate == null:
			_root_plate = MeshInstance3D.new()
			_root_plate.name = "RootPlate"
			var cyl: CylinderMesh = CylinderMesh.new()
			cyl.top_radius = 1.0
			cyl.bottom_radius = 0.85
			cyl.height = 1.0
			_root_plate.mesh = cyl
			var pm: StandardMaterial3D = StandardMaterial3D.new()
			pm.albedo_color = Color(0.36, 0.28, 0.20)
			pm.roughness = 1.0
			_root_plate.material_override = pm
			add_child(_root_plate)
		_root_plate.visible = true
		var depth: float = clampf(0.25 * plate_r, 0.3, 0.8)
		# The plate: a disc of soil and roots torn out with the stump, now standing on its edge.
		_root_plate.transform = xf * Transform3D(Basis.from_scale(Vector3(plate_r, depth, plate_r)), Vector3(0.0, -0.5 * depth, 0.0))
	elif _root_plate != null:
		_root_plate.visible = false
	if hud != null:
		hud.set_fallen(fallen)


## Calque du Hud (un seul à la fois) : recolore l'existant, sans passe de rendu supplémentaire. Eau : le sol peint
## selon l'eau de ses couches (paramètre du shader du sol) et, des flux, seulement l'eau puisée et la transpiration ;
## Flux : tous les flux ; aucun : ni l'un ni l'autre.
func _apply_overlay(id: String) -> void:
	flux.view.only = PackedStringArray(["water", "vapour"]) if id == "eau" else PackedStringArray()
	flux.set_enabled(id != "")
	soil.set_water_view(id == "eau")


## « Tempête » de la barre du bas : ouvre le panneau Mécanique (où se lisent les dégâts) et souffle la rafale réglée.
func _on_storm_button() -> void:
	hud.open_panel("meca")
	mech_panel.blow_storm()


## A storm now (« Tempête » of the mechanics panel): the gust tests the tree, what fails breaks (logged, replayed).
func storm(gust_ms: float) -> int:
	var n: int = sim.storm(gust_ms)
	if hud != null:
		if sim.get_uprooted().x >= 0.0:
			hud.show_urgent("Tempête à %s m/s : l'arbre est déraciné" % MechPanel.num(gust_ms, 0))
		elif n > 0:
			hud.show_urgent("Tempête à %s m/s : %d rupture%s (voir Mécanique)" % [MechPanel.num(gust_ms, 0), n, "s" if n > 1 else ""])
	_storm_show = gust_ms
	mesh_dirty = true
	_wood_ver = -1
	_leaf_ver = -1
	_flower_ver = -1
	_stats_dirty = true
	if prune_tool != null:
		prune_tool.on_external_change()
	on_mechanics_stale()
	return n


## The tree was cut, rewound, undone or replaced: the mechanics panel recomputes (now if open, else when opened)
## and the tinted wood follows. The binding drops its own cache on the same paths.
func on_mechanics_stale() -> void:
	if mech_panel != null:
		mech_panel.refresh()


## While the « Mécanique » panel is open (and « Colorer le bois » on), the wood is drawn coloured by safety factor
## (TreeSim.build_mechanics_mesh) in place of the bark mesh; rebuilt when the panel recomputed, throttled.
func _update_mech_overlay(delta: float) -> void:
	_mech_mesh_age += delta
	# Not while time runs: the tinted mesh is built on the main thread (~100 ms on an old oak) and would lag
	# behind the growing wood; the bark mesh (built on the worker thread) is shown instead.
	var on: bool = mech_panel != null and mech_panel.visible and mech_panel.tint_on and not playing
	if on and mech_panel.mesh_dirty and _mech_mesh_age >= MECH_MESH_INTERVAL:
		mech_panel.mesh_dirty = false
		_mech_mesh_age = 0.0
		mech_mi.mesh = sim.build_mechanics_mesh(mech_panel.wind)
	var tinted: bool = on and mech_mi.mesh != null
	mech_mi.visible = tinted
	wood_mi.visible = not tinted


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var k: InputEventKey = event
		if not k.pressed or k.echo:
			return
		match k.keycode:
			KEY_ESCAPE:
				_open_pause_menu(true)
			KEY_SPACE:
				hud.set_playing(not hud.is_playing())
			KEY_X:
				hud.set_soil_opacity(SoilBlock.LOW_OPACITY if soil.opacity > 0.5 else 1.0)
			KEY_G:
				hud.guides_button.button_pressed = not hud.guides_button.button_pressed
			KEY_F:
				cam.reframe()
			KEY_R:
				cam.toggle_root_view()
			KEY_E:
				cam.toggle_ensemble()
			KEY_M:
				hud.mech_button.button_pressed = not hud.mech_button.button_pressed
			KEY_F5:
				save_flow.quick_save()
			KEY_F9:
				save_flow.quick_load()
			_:
				return
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	var t_proc: int = Time.get_ticks_usec()
	frame_count += 1
	since_rebuild += delta
	var t: int = t_proc
	if playing:
		accumulator = minf(accumulator + delta * speed_dps, speed_dps * MAX_BACKLOG_SECONDS)
		_simulate()
	Prof.add("gd.simulate", t)
	t = Time.get_ticks_usec()
	_update_meshes_async()
	Prof.add("gd.rebuild_meshes", t)
	t = Time.get_ticks_usec()
	_stats_age += delta
	if _stats_age >= STATS_INTERVAL or not playing:
		_refresh_tree_stats()
	_envelope_age += delta
	if _envelope_pending and _envelope_age >= 0.25:
		_update_soil_envelope()
	Prof.add("gd.stats_envelope", t)
	t = Time.get_ticks_usec()
	soil.fit(delta)
	Prof.add("gd.soil_fit", t)
	t = Time.get_ticks_usec()
	_update_view_state(delta)
	Prof.add("gd.view_state", t)
	t = Time.get_ticks_usec()
	_update_wind(delta)
	Prof.add("gd.wind", t)
	t = Time.get_ticks_usec()
	_frame_camera(delta)
	Prof.add("gd.frame_camera", t)
	t = Time.get_ticks_usec()
	flux.update(sim, delta, playing, cam.distance)
	Prof.add("gd.flux_update", t)
	t = Time.get_ticks_usec()
	_update_mech_overlay(delta)
	Prof.add("gd.mech_overlay", t)
	t = Time.get_ticks_usec()
	hud.update_from(sim, delta)
	_update_seasonal_views()
	Prof.add("gd.hud_update", t)
	t = Time.get_ticks_usec()
	guides.update_from(tree_h)
	hud.set_legend_visible(soil.xray or cam.root_view)
	Prof.add("gd.guides", t)
	var pm: float = float(Time.get_ticks_usec() - t_proc) / 1000.0
	proc_ms_sum += pm
	proc_ms_max = maxf(proc_ms_max, pm)


func _refresh_tree_stats() -> void:
	if not _stats_dirty:
		return
	_stats_dirty = false
	_stats_age = 0.0
	tree_h = sim.get_height_m()
	tree_crown_r = sim.get_crown_radius_m()
	tree_root_depth = sim.get_root_depth_m()
	_root_spread = sim.get_root_spread_m()


func _frame_camera(delta: float) -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var t0: int = Time.get_ticks_usec()
	cam.set_free_rect(hud.free_rect(view) if delta == 0.0 else hud.free_rect_cached(view), view)
	Prof.add("gd.cam.free_rect", t0)
	# The framed tree is the larger of: the live tree, the ghost control tree (when shown), and a floor of a
	# quarter of the tallest the live tree has been or half its root spread (a coppiced or dead tree must not zoom in on empty space).
	_peak_h = maxf(_peak_h, tree_h)
	var fh: float = maxf(maxf(tree_h, 0.25 * _peak_h), 0.5 * _root_spread)
	var fc: float = tree_crown_r
	if prune_tool != null and prune_tool.ghost_on:
		fh = maxf(fh, prune_tool.ghost_extent.y)
		fc = maxf(fc, prune_tool.ghost_extent.x)
	t0 = Time.get_ticks_usec()
	cam.fit_to(fh, fc, soil.radius, soil.depth, soil.wedge_width, soil.keel_depth)
	Prof.add("gd.cam.fit_to", t0)
	hud.set_view_active(cam.current_view())  # les boutons de vue suivent les touches R, E et la nouvelle graine


## Snaps plug, season look and camera to the current tree (start-up, screenshots, tests).
func _settle_view() -> void:
	_stats_dirty = true
	_refresh_tree_stats()
	_update_soil_envelope()
	soil.snap()
	flux.snap(sim)
	_update_view_state(100.0)
	_frame_camera(0.0)
	cam.snap()


## The soil body follows the root system (TreeSim.get_root_envelope); called on each root rebuild.
func _update_soil_envelope() -> void:
	_envelope_pending = false
	_envelope_age = 0.0
	var t0: int = Time.get_ticks_usec()
	soil.set_envelope(sim.get_root_envelope(SoilBlock.ENV_SECTORS, SoilBlock.ENV_BINS), sim.get_bedrock_depth_m())
	envelope_ms += float(Time.get_ticks_usec() - t0) / 1000.0


## Le jour et la nuit, quand la simulation va à moins d'un jour par seconde : l'heure est la fraction de jour
## que le moteur garde en réserve (TreeSim.get_day_fraction). Le soleil suit sa hauteur réelle à la latitude
## du site (déclinaison, angle horaire) ; la nuit, la lumière tombe et le décor s'assombrit ; les échanges
## gazeux des feuilles suivent la lumière, au prorata de sin(hauteur du soleil) rapporté à midi : un
## découpage horaire du bilan journalier du moteur, pas un calcul heure par heure de la photosynthèse.
func _update_daylight(doy: int) -> void:
	var diurnal: bool = speed_dps < 0.97
	if not diurnal:
		flux.view.daylight = 1.0
		hud.hour_text = ""
		_night = 0.0
		return
	var hour: float = 24.0 * sim.get_day_fraction()
	var lat: float = deg_to_rad(sim.get_latitude_deg())
	var decl: float = deg_to_rad(23.44) * sin(TAU * (284.0 + float(doy)) / 365.0)
	var ha: float = deg_to_rad(15.0 * (hour - 12.0))
	var sin_b: float = sin(lat) * sin(decl) + cos(lat) * cos(decl) * cos(ha)
	var sin_noon: float = maxf(0.05, sin(lat) * sin(decl) + cos(lat) * cos(decl))
	var elev: float = rad_to_deg(asin(clampf(sin_b, -1.0, 1.0)))
	flux.view.daylight = clampf(sin_b / sin_noon, 0.0, 1.0)
	hud.hour_text = " · %d h" % int(floor(hour))
	# Le soleil : sa hauteur, et l'azimut qui tourne avec l'heure (est le matin, ouest le soir).
	sun.rotation_degrees.x = -maxf(elev, 3.0)
	sun.rotation_degrees.y = 62.0 - 15.0 * (hour - 12.0)
	# La nuit : de 0 (soleil levé) à 1 (soleil à 6° sous l'horizon), comme le crépuscule civil.
	_night = smoothstep(2.0, -6.0, elev)
	sun.light_energy *= 1.0 - 0.95 * _night
	env.ambient_light_color = env.ambient_light_color.lerp(Color(0.16, 0.20, 0.32), _night)
	_apply_ambient()


## Crown occlusion, leaf sheen and flutter, the shadow at the foot, shadow range (DENDRO_FX_OFF turns them off).
func _update_crown_light() -> void:
	var leafy: bool = leaf_mi.mesh != null and leaf_mi.mesh.get_surface_count() > 0
	var ao: float = 0.0 if _fx_off.has("ao") else 1.0
	# A bare crown lets the sky in: the light of the shoots was computed with their leaves.
	bark_shader.set_shader_parameter("ao_strength", ao * (1.0 if leafy else 0.4))
	leaf_mat.set_shader_parameter("ao_strength", ao)
	leaf_mat.set_shader_parameter("leaf_specular", 0.0 if _fx_off.has("spec") else 0.3)
	leaf_mat.set_shader_parameter("leaf_roughness", 0.9 if _fx_off.has("spec") else 0.6)
	leaf_mat.set_shader_parameter("flutter_amp", 0.0 if _fx_off.has("flutter") else 0.035)
	var r: float = clampf(sim.get_trunk_diameter_cm() * 0.025 + 0.3, 0.3, 3.0)
	foot_shadow.scale = Vector3(r, 1.0, r)
	foot_mat.set_shader_parameter("clip_radius", soil.radius)
	foot_mat.set_shader_parameter("wedge_dir", soil.wedge_dir)
	foot_mat.set_shader_parameter("wedge_half", soil.wedge_width * 0.5)
	foot_shadow.visible = not _fx_off.has("foot") and soil.opacity > 0.99 and not _fallen
	# Shadow range fitted to the tree and the camera: the shadow map's texels go to the tree, not 120 m of meadow.
	sun.directional_shadow_max_distance = clampf(cam.distance + 1.5 * tree_h + 10.0, 25.0, 120.0)


## Everything that follows the simulation state but is not geometry: backdrop, light, bark age, root
## clipping, soil horizons / moisture, seasonal ground, falling leaves.
func _update_view_state(delta: float) -> void:
	var doy: int = sim.get_day_of_year()
	backdrop.set_season(doy)
	var warm: float = backdrop.warmth
	env.ambient_light_color = Color(0.60, 0.64, 0.70).lerp(Color(0.68, 0.65, 0.60), warm)
	sun.light_color = Color(0.95, 0.97, 1.0).lerp(Color(1.0, 0.95, 0.86), warm)
	sun.light_energy = lerpf(1.0, 1.25, warm)
	var season: float = sin(TAU * (float(doy) - 80.0) / 365.0)
	sun.rotation_degrees.x = -(40.0 + 13.0 * season)
	_update_daylight(doy)

	# Roots are clipped at the plug (radius / depth uniforms).
	for m: ShaderMaterial in [root_mat, fine_root_mat]:
		m.set_shader_parameter("clip_radius", soil.radius)
		m.set_shader_parameter("clip_depth", soil.depth)
	flux.set_clip(soil.radius, soil.depth)

	# Bark: darker and rougher with trunk diameter, so an old trunk reads massive rather than pale.
	var age_t: float = smoothstep(8.0, 90.0, sim.get_trunk_diameter_cm())
	var rough_k: float = clampf(_bark_fissures / 0.85, 0.0, 1.0)  # smooth bark barely darkens / roughens
	bark_mat.albedo_color = Color(1.0, 1.0, 1.0).lerp(Color(0.68, 0.64, 0.60), age_t * rough_k)
	bark_mat.normal_scale = lerpf(0.35, 1.0, rough_k) * (1.0 + 1.0 * age_t * rough_k)
	WindSway.sync_bark(bark_shader, bark_mat)
	_update_crown_light()

	# Blossom / fruit visibility (per-card hash thresholds in the shader).
	var bloom: float = sim.get_bloom_progress()
	var fl_keep: float = clampf(sim.get_flower_density() * 1.6, 0.0, 1.0) * (1.0 - 0.7 * smoothstep(0.6, 1.0, bloom))
	flower_mat.set_shader_parameter("flower_keep", fl_keep)
	flower_mat.set_shader_parameter("fruit_keep", clampf(sim.get_fruit_density() * 1.5, 0.0, 1.0))
	if foliage != null and sim.get_axillary_fruit():
		leaf_mat.set_shader_parameter("leaf_tex", foliage.setup_species(sim))  # fruits à l'aisselle, selon la saison

	_update_soil_layers()

	# Seasonal ground.
	var phase: int = sim.get_phase()
	var water: float = sim.get_soil_water()
	var temp: float = sim.get_temperature_c()
	var k: float = 1.0 - exp(-3.0 * delta)
	var vigor_t: float = smoothstep(0.12, 0.42, warm)
	var fresh_t: float = 1.0 if (phase == 1 or phase == 2) else (0.3 if phase == 3 else 0.1)
	var crown_r: float = tree_crown_r
	var litter_t: float = _litter_for_day(doy) * smoothstep(0.2, 1.2, crown_r)
	_vigor_smooth = lerpf(_vigor_smooth, vigor_t, k)
	_fresh_smooth = lerpf(_fresh_smooth, fresh_t, k)
	_litter_smooth = lerpf(_litter_smooth, litter_t, k)
	var dryness: float = smoothstep(0.25, 0.04, water) * 0.85
	var frost: float = smoothstep(1.5, -3.0, temp)
	# Snow of the region's winter (mountains) whitens the plug's top like the meadow around it.
	var snow: float = backdrop.snow_cover()
	var decay: float = _litter_decay(doy)
	soil.set_ground(_vigor_smooth, _fresh_smooth, dryness, _litter_smooth, maxf(frost, snow), crown_r, decay)
	landscape.set_ground(_vigor_smooth, _fresh_smooth, dryness, _litter_smooth, frost, snow)
	# Feuilles tombées en 3D : la couleur d'automne du feuillage, retenue à la chute ; peu sous un persistant.
	if phase == 5:
		_fall_color = sim.get_leaf_color()
	var leaves_k: float = 0.25 if sim.get_evergreen() else 1.0
	landscape.set_season(float(doy), _litter_smooth * leaves_k, decay, _fall_color, crown_r)
	landscape.set_extent(soil.radius, cam.distance if cam != null else 6.0)
	landscape.set_wedge(soil.wedge_dir, soil.wedge_width)
	landscape.set_rim(soil.rim_samples())
	landscape.visible = not soil.xray
	backdrop.set_dim(0.5 if soil.xray else (0.2 if flux.enabled else 0.0))
	backdrop.set_night(_night)

	# Falling leaves.
	var h: float = tree_h
	leaf_fall.emitting = phase == 5 and crown_r > 1.5 and not sim.get_evergreen()
	leaf_fall.position = Vector3(0.0, 0.72 * h, 0.0)
	leaf_fall.lifetime = clampf(0.72 * h / 1.0, 3.0, 25.0)
	(leaf_fall.process_material as ParticleProcessMaterial).emission_box_extents = Vector3(crown_r * 0.85, 0.15 * h + 0.2, crown_r * 0.85)
	leaf_fall_mat.albedo_color = sim.get_leaf_color()
	_update_foliage_season(delta)


## Ground litter 0..1 over the year: builds up during leaf fall (Oct-Nov), stays through winter (the leaves rot
## in place, _litter_decay), gone by early summer when the grass has grown back over it.
static func _litter_for_day(doy: int) -> float:
	var d: float = float(doy)
	if d < 150.0:
		return lerpf(1.0, 0.0, smoothstep(85.0, 150.0, d))
	return smoothstep(265.0, 325.0, d)


## Décomposition des feuilles tombées 0..1 : fraîches à la chute (octobre-novembre), brunes en janvier, de la couleur
## de la terre au printemps (vers de terre, champignons : [à sourcer], durée réglée à l'œil).
static func _litter_decay(doy: int) -> float:
	var d: float = float(doy)
	if d >= 330.0:
		return smoothstep(330.0, 365.0 + 120.0, d)
	if d < 265.0:
		return smoothstep(330.0 - 365.0, 120.0, d)
	return 0.0


## SOIL HORIZONS. Placeholder: fixed horizon depths, per-layer water derived from the single
## `get_soil_water()` value (surface dries first, depth stays moister), plus a drying front.
## TO USE REAL DATA (core `soil_layers`): replace the body with
##   soil.set_layers(bottom_m, kind, water)   # PackedFloat32Array, PackedInt32Array, PackedFloat32Array
## (one entry per layer, top to bottom; bottom depth in m; kind = SoilBlock.KIND_*; water 0..1), and call
##   soil.set_dry_front(depth_m)              # optional: 0 = none
func _update_soil_layers() -> void:
	var w: float = sim.get_soil_water()
	var q: int = int(w * 200.0) + sim.get_day_of_year() / 5 * 1000
	if q == _last_water_q:
		return
	_last_water_q = q
	var bottoms: PackedFloat32Array = sim.get_horizon_bottoms()
	if bottoms.size() > 8:
		bottoms.resize(8)
	if bottoms.size() > 0:
		bottoms[bottoms.size() - 1] = 99.0  # the last layer runs to the bottom of the plug
	var kinds: PackedInt32Array = sim.get_horizon_kinds()
	kinds.resize(bottoms.size())
	var waters: PackedFloat32Array = sim.get_horizon_water()
	waters.resize(bottoms.size())
	soil.set_layers(bottoms, kinds, waters)
	soil.set_dry_front(sim.get_dry_front_m())


## Steps the simulation in chunks, bounded by a per-frame time budget.
func _simulate() -> void:
	var t0: int = Time.get_ticks_usec()
	var trunk_alive: bool = sim.get_trunk_alive()
	while accumulator > 0.0:
		var chunk: float = minf(accumulator, 30.0)
		if advance_cap_day >= 0:
			var left: int = advance_cap_day - sim.get_days_elapsed()
			if left <= 0:
				accumulator = 0.0
				break
			chunk = minf(chunk, float(left))
		accumulator -= chunk
		_stats_dirty = true
		if sim.advance_days(chunk):
			mesh_dirty = true
		# The trunk just died (dendro_core::vitality): the time-lapse pauses on the event, so that an
		# accelerated run does not race past it; « Lecture » resumes (the dead stem stands, sheds its twigs
		# and limbs, then collapses; a resprouting stump grows on).
		if trunk_alive and not sim.get_trunk_alive() and not benching:
			accumulator = 0.0
			hud.set_playing(false)
			var d: Dictionary = sim.get_vitality()
			print("[dendro] trunk died at %d years (%s)" % [int(d.get("death_age", -1)), String(d.get("cause", ""))])
			hud.show_urgent("Le tronc est mort à %d ans%s. Lecture pour continuer." % [int(d.get("death_age", -1)),
				(" : " + String(d.get("cause", ""))) if String(d.get("cause", "")) != "" else ""], 8.0)
			break
		if float(Time.get_ticks_usec() - t0) / 1000.0 > FRAME_BUDGET_MS:
			break


# ---------------------------------------------------------------------------------------------
# Debug / verification hooks (env vars, never used in normal play)
#   DENDRO_SHOT=path.png  fast-forward and save a screenshot, then quit (DENDRO_SHOT_WAIT=N : N images de plus avant)
#   DENDRO_SPECIES=picea_abies  species: registry id (data/species/<id>.ron) or latin name; an index still works
#   DENDRO_YEARS=60       years to fast-forward (default 40)
#   DENDRO_DOY=300        day of year to stop at (default 200 = mid-July)
#   DENDRO_HOUR=14        at 1 h/s, this hour of the day (day / night, leaf gas exchange)
#   DENDRO_CAM=leaves|flowers|trunk|low|roots|wide|default   camera preset (wide = whole block; roots = root view through the wedge;
#                         flowers = blossoms/fruit, also the fallback of leaves when the crown is bare)
#   DENDRO_SEED=n         fixed random seed (weather and phenology vary a lot between seeds)
#   DENDRO_YAW / DENDRO_PITCH   camera angles in degrees (override the preset)
#   DENDRO_XRAY=1         see-through soil (opacity SoilBlock.LOW_OPACITY);  DENDRO_GUIDES=1  scale references
#   DENDRO_SOIL_OPACITY=0..1  soil opacity;  DENDRO_FLUX=0|1  flux dashes / motes on the roots
#   DENDRO_FLUX_T=0.25    extra flux phase (dashes travelled) for motion stills
#   DENDRO_FLUX_KINDS=all|none|water,minerals,sugar,o2,co2,vapour,myco   flux kinds shown (panel toggles)
#   DENDRO_MECA=32        « Mécanique » panel open at that gust speed (m/s), wood coloured by safety factor;
#                         DENDRO_MECA_TINT=0 keeps the bark
#   DENDRO_STORM="year:doy:speed;..."  storms asked for (gust m/s at 10 m) on those days (prune_tool.gd, merged with
#                         DENDRO_PRUNE); the daily wind never breaks anything
#   DENDRO_DROUGHT_YEARS=n  forced drought during the last n years before the shot
#   DENDRO_SERRE=orangerie|palmarium|tropicale  the plant lives in that space of the big greenhouse from sowing
#   DENDRO_STATIC=1       with DENDRO_BENCH: no time-lapse, the camera orbits (tree at DENDRO_YEARS, day DENDRO_DOY)
#   DENDRO_CAMDIST=1.5    distance for the "leaves" preset
#   DENDRO_RINGS=0|1      ring panel visibility in the shot (default 0 : panneau fermé)
#   DENDRO_TIME_BACK=40   curseur du temps : l'arbre remis 40 ans en arrière (TimeBar) ;
#   DENDRO_COMPARE=age|unpruned|species[:id]   vue côte à côte ouverte (TimeCompare)
#   DENDRO_PANEL=cernes|flux|sol|meca|taille|conception|comparer|savoir|botanique   panneau latéral ouvert (un seul à la fois ;
#                         conception : l'éditeur de génome) ; DENDRO_DESIGN_Z="0:2,3:-1.5" conception réglée (rang : écarts-types)
#   DENDRO_OVERLAY=eau|flux|none   calque actif (Flux par défaut) ; DENDRO_EXPERT=1 mode Expert (lu par le Hud)
#   DENDRO_MENU=1, DENDRO_HELP=1   menu ≡ ou aide ouverts ; DENDRO_SPEED_MENU=1 réglage fin de la vitesse (roue) ; DENDRO_HOVER=tronc|racines étiquette de survol
#   DENDRO_URGENT="texte"  bandeau urgent (capture)
#   DENDRO_RINGZOOM=6     ring-view zoom factor in the shot
#   DENDRO_SIZE=1920x1080 window size
#   DENDRO_MSAA=0|2|4, DENDRO_FXAA=1   anti-aliasing overrides
#   DENDRO_BENCH=8        run 8 s at 10 years/s and print frame-time stats (with DENDRO_SHOT: also shoot);
#                         time-lapse from DENDRO_YEARS (default: from seed) at DENDRO_SPEED years/s (default 10),
#                         DENDRO_RINGS=0 closes the ring panel, DENDRO_FLUX=0|1, DENDRO_VSYNC=0 uncapped frame rate,
#                         DENDRO_PROFILE=1 prints the per-frame cost of each section (Prof, TreeSim.prof_take)
#   DENDRO_SELFTEST=1     scripted UI self-test, prints PASS/FAIL, exits non-zero on failure
#   DENDRO_SAVE=/abs.ron, DENDRO_LOAD=/abs.ron   save / load-by-replay checks (see save_flow.gd)
#   DENDRO_SCREEN=pause_save|pause_load|loading  save / load screens for DENDRO_SHOT
#   DENDRO_UISCALE=1.3    interface scale (screenshots)
#   DENDRO_FX_OFF=ao,hemi,soft,spec,flutter,foot   rendering effects turned off (A/B frame-time measures): crown
#                         occlusion, sky ambient, soft shadows, leaf sheen, leaf flutter, shadow at the foot
#   DENDRO_VITRINE=1      with DENDRO_SHOT: the speed of the free-mode start (« 1 an en 10 s », paused), as after a gallery card
#                         (with DENDRO_YEARS=40 DENDRO_DOY=131 : the start of the showcase)
#   DENDRO_ARRIVEE_SHOT=/abs.png   the real arrival in 3D (title_screen: DENDRO_SCREEN=galerie DENDRO_GALERIE_CHOIX=<id>),
#                         saved after ~1.5 s without forcing pause or advancing time
# ---------------------------------------------------------------------------------------------

func _apply_window_overrides() -> void:
	var vp: Viewport = get_viewport()
	vp.msaa_3d = Game.msaa_mode()  # user setting; the shipping 4x under automation hooks
	var m: String = OS.get_environment("DENDRO_MSAA")
	if m != "":
		vp.msaa_3d = {"0": Viewport.MSAA_DISABLED, "2": Viewport.MSAA_2X, "4": Viewport.MSAA_4X}.get(m, Viewport.MSAA_4X)
	# MSAA 4x (edges, alpha-to-coverage leaves) + FXAA (sub-pixel twigs that MSAA cannot resolve).
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED if OS.get_environment("DENDRO_FXAA") == "0" else Game.fxaa_mode()
	var sz: String = OS.get_environment("DENDRO_SIZE")
	if sz != "" and DisplayServer.get_name() != "headless":
		var p: PackedStringArray = sz.split("x")
		if p.size() == 2:
			get_window().size = Vector2i(int(p[0]), int(p[1]))
	if OS.get_environment("DENDRO_VSYNC") == "0" and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)  # bench: frame rate not capped
	var uis: String = OS.get_environment("DENDRO_UISCALE")  # screenshot hook: interface scale (see Game.UI_SCALES)
	if uis != "" and DisplayServer.get_name() != "headless":
		get_window().content_scale_factor = float(uis)


## Pause overlay (Esc). `freeze` pauses the scene tree; the DENDRO_SCREEN=pause screenshot shows it unfrozen.
## « Planche de mon arbre » (barre du bas) : la planche de la plante, par le menu pause ; la refermer rend la main au jeu.
func open_plant_plate() -> void:
	_open_pause_menu(true)
	var pm: PauseMenu = get_node_or_null("PauseMenu") as PauseMenu
	if pm != null:
		pm.open_plant_plate_direct()


func _open_pause_menu(freeze: bool) -> void:
	if get_tree().paused or get_node_or_null("PauseMenu") != null:
		return
	var pm: PauseMenu = PauseMenu.new()
	pm.name = "PauseMenu"
	pm.species = sim.get_species()
	add_child(pm)
	if freeze:
		get_tree().paused = true


func _advance_days_direct(days: float) -> void:
	while days > 0.0:
		var c: float = minf(days, 30.0)
		_stats_dirty = true
		sim.advance_days(c)
		days -= c
		if hud != null:
			hud.sample_history(sim)
	_sway = {}  # years may have passed: the sway is read again from the grown tree


## DENDRO_PLOT=n (banc et capture) : n - 1 voisins autour de l'arbre (plot_bench.gd), pour mesurer une parcelle.
var plot_mounts: Array[PlantMount] = []
func _spawn_plot_env() -> void:
	var pv: String = OS.get_environment("DENDRO_PLOT")
	if pv == "" or int(pv) < 2 or not plot_mounts.is_empty():
		return
	var crown: float = 2.0 * sim.get_crown_radius_m()
	plot_mounts = PlotBench.spawn(self, sim, int(pv), seed_value, sim.get_age_years() * 365.0, crown)
	if foliage != null:
		foliage.set_far(leaf_mi, PlotBench.lod_distance(sim.get_height_m()))  # dans une parcelle, le même niveau de détail


func _screenshot_and_quit(path: String) -> void:
	playing = false
	hud.set_playing(false)
	hud.set_rings_visible(OS.get_environment("DENDRO_RINGS") == "1")
	if OS.get_environment("DENDRO_VITRINE") == "1":
		hud.set_speed_days(Hud.SPEED_YEAR_IN_10S)
	var years_env: String = OS.get_environment("DENDRO_YEARS")
	var years: float = float(years_env) if years_env != "" else 40.0
	var doy_env: String = OS.get_environment("DENDRO_DOY")
	var doy: float = float(doy_env) if doy_env != "" else 200.0
	var dy_env: String = OS.get_environment("DENDRO_DROUGHT_YEARS")
	var dry_years: float = minf(float(dy_env), years) if dy_env != "" else 0.0
	# DENDRO_SERRE=orangerie|palmarium|tropicale : la plante vit dans cet espace de la grande serre dès le semis.
	var serre_env: String = OS.get_environment("DENDRO_SERRE")
	for i: int in GreenhouseSpaces.SPACES.size():
		if String(GreenhouseSpaces.SPACES[i][0]) == serre_env:
			hud.show_shelter(i)
			_on_shelter_selected(i)
	_advance_days_direct((years - dry_years) * 365.0)
	if dry_years > 0.0:
		sim.set_drought(true)
		_advance_days_direct(dry_years * 365.0)
	_advance_days_direct(doy - 1.0)
	# DENDRO_HOUR=<0..23> : la simulation à 1 h/s, à cette heure du jour (le jour et la nuit, les échanges des feuilles).
	var hour_env: String = OS.get_environment("DENDRO_HOUR")
	if hour_env != "":
		hud.speed_slider.value = hud.speed_slider.min_value
		sim.advance_days(float(hour_env) / 24.0)
	_apply_view_env()
	_rebuild_meshes(true)
	_spawn_plot_env()
	for i: int in 4:
		await get_tree().process_frame
	_apply_camera_preset()
	_settle_view()
	cam.snap()
	await prune_tool.prepare_shot()  # DENDRO_GHOST / DENDRO_PRUNE_HOVER
	if time_bar != null:
		await time_bar.prepare_shot()  # DENDRO_TIME_BACK / DENDRO_COMPARE
	_frame_camera(0.0)  # the ghost's size is known only now
	if not cam.use_override:
		cam.snap()
	hud.update_from(sim)
	print("[dendro] view: h=%.1f crown_r=%.1f root_depth=%.1f spread=%.1f plug r=%.1f d=%.1f cam dist=%.1f target=%s" % [
		sim.get_height_m(), sim.get_crown_radius_m(), sim.get_root_depth_m(), sim.get_root_spread_m(),
		soil.radius, soil.depth, cam.distance, str(cam.target)])
	print("[dendro] framing extent px=%s free=%s cam=%s" % [str(cam.projected_extent()), str(hud.free_rect(get_viewport().get_visible_rect().size)), str(cam.get_camera().global_position)])
	for mi: MeshInstance3D in [root_mi, fine_root_mi]:
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var out_n: int = 0
			var worst: float = 0.0
			var vs: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for p: Vector3 in vs:
				var o: float = soil.outside(p)
				if o > 0.02:
					out_n += 1
				worst = maxf(worst, o)
			print("[dendro] %s: %d / %d vertices outside the soil body (worst %.2f m)" % [mi.name, out_n, vs.size(), worst])
	if flower_mi.mesh != null and flower_mi.mesh.get_surface_count() > 0:
		print("[dendro] flowers: verts=%d density=%.2f bloom=%.2f fruit=%.2f keep=%.2f" % [
			(flower_mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), sim.get_flower_density(),
			sim.get_bloom_progress(), sim.get_fruit_density(), flower_mat.get_shader_parameter("flower_keep") as float])
	if flowers != null:
		flowers.refresh()
		print("[dendro] fleurs 3D : %d fleurs, %d fruits" % [flowers.counts.x, flowers.counts.y])
	var rz: String = OS.get_environment("DENDRO_RINGZOOM")
	if rz != "":
		var rv: RingView = hud.get_ring_view()
		rv._zoom_at(Vector2(rv.size.x * 0.5 + 40.0, (rv.size.y - RingView.TEXT_H) * 0.5 - 10.0), float(rz))
	_apply_ui_env()
	for i: int in int(OS.get_environment("DENDRO_SHOT_WAIT")):  # DENDRO_SHOT_WAIT : images de plus, interface ouverte
		await get_tree().process_frame
	if OS.get_environment("DENDRO_SCREEN").begins_with("pause"):  # pause, pause_save, pause_load
		_open_pause_menu(false)
	for i: int in 12:
		await get_tree().process_frame
	if DisplayServer.get_name() == "headless":
		print("[dendro] headless: screenshot skipped")
	else:
		var img: Image = get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		var err: int = img.save_png(path)
		print("[dendro] screenshot saved (%d, %dx%d) -> %s" % [err, img.get_width(), img.get_height(), path])
	get_tree().quit()


func _apply_view_env() -> void:
	prune_tool.apply_env_script()  # DENDRO_PRUNE / DENDRO_TAILLE / DENDRO_GHOST
	if OS.get_environment("DENDRO_XRAY") == "1":
		hud.set_soil_opacity(SoilBlock.LOW_OPACITY)
	var so: String = OS.get_environment("DENDRO_SOIL_OPACITY")
	if so != "":
		hud.set_soil_opacity(float(so) / (100.0 if float(so) > 1.0 else 1.0))  # 0..1, or a percentage
	var fx: String = OS.get_environment("DENDRO_FLUX")
	if fx != "":
		hud.flux_button.button_pressed = fx != "0"
	var ov: String = OS.get_environment("DENDRO_OVERLAY")  # eau | flux | none
	if ov != "":
		hud.set_overlay("" if ov == "none" else ov)
	var ft: String = OS.get_environment("DENDRO_FLUX_T")
	if ft != "":
		flux.phase += float(ft)
		for k: String in flux.view.phases:
			flux.view.phases[k] += float(ft)
	var fk: String = OS.get_environment("DENDRO_FLUX_KINDS")
	if fk != "":
		flux.view.set_kinds_from_string(fk)
		flux_panel.sync_checks()
	if OS.get_environment("DENDRO_GUIDES") == "1":
		hud.guides_button.button_pressed = true
	var meca: String = OS.get_environment("DENDRO_MECA")
	if meca != "":
		mech_panel.set_wind(float(meca))
		if OS.get_environment("DENDRO_MECA_TINT") == "0":
			mech_panel.tint_check.button_pressed = false
		hud.mech_button.button_pressed = true
		mech_panel.refresh()
		_mech_mesh_age = MECH_MESH_INTERVAL
		_update_mech_overlay(0.0)
		var d: Dictionary = mech_panel.values
		print("[dendro] mechanics at %.1f m/s: min safety %.2f (%s), first failure %s at %.1f m/s, mass %.0f kg" % [
			mech_panel.wind, float(d.get("min_safety", -1.0)), String(d.get("expected_label", "")),
			String(d.get("first_label", "")), float(d.get("first_speed", -1.0)), float(d.get("mass_kg", 0.0))])


## Accroches de l'interface pour les captures : DENDRO_PANEL=cernes|flux|sol|meca|taille (panneau ouvert),
## DENDRO_MENU=1 (menu ≡ ouvert), DENDRO_HELP=1 (aide), DENDRO_HOVER=tronc|racines (étiquette de survol),
## DENDRO_URGENT="texte" (bandeau urgent). DENDRO_EXPERT=1 est lu par le Hud au démarrage.
func _apply_ui_env() -> void:
	# DENDRO_DESIGN_Z="0:2,3:-1.5" : la conception (rang du caractère héréditaire : écarts-types), avant DENDRO_PANEL=conception.
	var dz: String = OS.get_environment("DENDRO_DESIGN_Z")
	if dz != "" and design_panel != null:
		var axes: Array = sim.get_heredity_axes()
		for kv: String in dz.split(","):
			var p: PackedStringArray = kv.split(":")
			if p.size() == 2 and int(p[0]) < axes.size():
				design_panel.z[String(axes[int(p[0])]["id"])] = float(p[1])
	var pn: String = OS.get_environment("DENDRO_PANEL")
	if pn != "":
		if pn == "taille":
			prune_tool.set_active(true)
		else:
			hud.open_panel(pn)
	if OS.get_environment("DENDRO_MENU") == "1":
		hud.open_menu(true)
	if OS.get_environment("DENDRO_SPEED_MENU") == "1":
		hud.speed_button.button_pressed = true
	if OS.get_environment("DENDRO_HELP") == "1":
		hud.toggle_help()
	var ur: String = OS.get_environment("DENDRO_URGENT")
	if ur != "":
		hud.show_urgent(ur, 30.0)
	var vw: String = OS.get_environment("DENDRO_VIEW")  # vue nommée du Hud (sous_terre... fleur, fruit, graine)
	if vw != "":
		_update_seasonal_views()
		var b: Button = hud.view_buttons.get(vw)
		if b != null and b.visible:
			hud.set_view_active(vw)
			_on_view_requested(vw)
	var hv: String = OS.get_environment("DENDRO_HOVER")
	if hv != "":
		var camera: Camera3D = cam.get_camera()
		var p3: Vector3 = Vector3(0.0, 1.3, 0.0) if hv == "tronc" else Vector3(0.0, -0.5 * sim.get_root_depth_m(), 0.0)
		hud.hover.force_point = camera.unproject_position(p3)
	for i: int in 2:
		await get_tree().process_frame
	_frame_camera(0.0)
	cam.snap()


## The outermost flower (`want_fruit` false) or fruit in the middle band of the crown (OrganViews.blossom_points);
## null when there is none.
func _blossom_point(want_fruit: bool) -> Variant:
	var h: float = sim.get_height_m()
	var best: Variant = null
	var best_r: float = -1.0
	for c: Vector3 in OrganViews.blossom_points(self, sim, want_fruit):
		var r: float = Vector2(c.x, c.z).length()
		if c.y > 0.35 * h and c.y < 0.7 * h and r > best_r:
			best_r = r
			best = c
	return best


## Bouton de vue du Hud. Fleur, fruit : le bouquet le plus en dehors de la couronne, dans un cadre de trois longueurs
## de feuille. Rameau : un bourgeon d'hiver au bout d'une pousse (arbre nu). Graine : une poignée posée au pied de l'arbre, du côté de la caméra, vue d'en haut.
func _on_view_requested(id: String) -> void:
	if _seed_view != null and id != "graine":
		_seed_view.visible = false
	if not (id in OrbitCamera.POINT_VIEWS):
		cam.show_view(id)
		return
	if id == "graine":
		_refresh_seed_looks()
		if _seed_look.is_empty():
			cam.show_view("")
			return
		if _seed_view == null:
			_seed_view = SeedView.new()
			_seed_view.name = "SeedView"
			add_child(_seed_view)
		# Beside the trunk, opposite the wedge cut in the soil (it shows the roots, not the surface).
		var a: float = cam.wedge_dir + PI
		var d: Vector3 = Vector3(sin(a), 0.0, cos(a))
		_seed_view.position = d * (cam.trunk_radius() + 0.8)
		var box: AABB = _seed_view.build(_seed_look, sim.get_year(), _husk_look, false)
		_seed_view.visible = true
		cam.show_point(id, _seed_view.position + box.get_center(), maxf(box.size.x, box.size.z) * 0.65)
		return
	# The same choice as the bench's flower, fruit and winter twig views (OrganViews): of the flowers, fruits or
	# terminal buds furthest out on the side the camera looks from, the first one nothing hides; a frame of three leaf
	# lengths (flowers, fruits) or OrganViews.RAMEAU_FRAME (buds).
	var want: bool = id == "fruit"
	var rameau: bool = id == "rameau"
	var w: float = OrganViews.RAMEAU_FRAME if rameau else OrganViews.blossom_frame(sim, want)
	var h: float = sim.get_height_m()
	var e: Vector3 = cam.get_camera().global_position
	var side: Vector3 = Vector3(e.x, 0.0, e.z).normalized() if Vector2(e.x, e.z).length() > 0.01 else Vector3.BACK
	var dist: float = w * 0.5 / tan(deg_to_rad(OrbitCamera.FOV_DEG * 0.5))
	var p: Variant = OrganViews.visible_point(self, OrganViews.profile_tips(buds, side) if rameau else OrganViews.blossom_points(self, sim, want),
		0.3 * h if h > 2.0 else 0.0, 0.85 * h if h > 2.0 else h, side, dist, OrganViews.RAMEAU_UP if rameau else 0.2,
		0.0 if rameau else w * 0.25)
	if p == null:
		cam.show_view("")
		return
	cam.show_point(id, p, w * 0.5, side)


## Seed and husk looks of the species (TreeSim.get_floral_traits), read again when the species changes.
func _refresh_seed_looks() -> void:
	if _seed_species == sim.get_species():
		return
	_seed_species = sim.get_species()
	var fl: Dictionary = sim.get_floral_traits()
	_seed_look = fl.get("seed", {})
	_husk_look = fl.get("husk", {})


## Les vues de saison du Hud (OrganViews.seasonal, la même règle que le banc Pl@ntNet) : fleur en floraison, fruit
## quand l'arbre en porte, graine des fruits mûrs jusqu'à quelques mois après. Une vue qui n'a plus d'objet revient à
## l'arbre entier.
var _seed_ground: Dictionary = {}
func _update_seasonal_views() -> void:
	_refresh_seed_looks()
	var avail: Dictionary = OrganViews.seasonal(sim, _seed_ground, not _seed_look.is_empty(), buds.counts.x > 0)
	for id: String in avail:
		if hud.set_view_available(id, avail[id]):
			_on_view_requested("")
			hud.set_view_active("")
	if _seed_view != null and _seed_view.visible and cam.current_view() != "graine":
		_seed_view.visible = false


## Close-up on an outer cluster of blossoms (or of fruit once the bloom is over), seen from outside the crown.
func _aim_at_blossoms() -> void:
	var want_fruit: bool = sim.get_fruit_density() > 0.1 and sim.get_flower_density() < 0.2
	var p: Variant = _blossom_point(want_fruit)
	if p == null:
		return
	var best: Vector3 = p
	cam.use_override = true
	cam.override_point = best
	var d: String = OS.get_environment("DENDRO_CAMDIST")
	cam.override_dist = float(d) if d != "" else 1.2
	cam.set_angles(atan2(best.x, best.z), 0.1)


func _apply_camera_preset() -> void:
	var preset: String = OS.get_environment("DENDRO_CAM")
	if preset == "flowers" or (preset == "leaves" and leaf_mi.mesh.get_aabb().size.length() < 0.01):
		_aim_at_blossoms()  # blossoms / fruit (also a leafless cherry in bloom)
	elif preset == "leaves" and leaf_mi.mesh != null:
		var bb: AABB = leaf_mi.mesh.get_aabb()
		cam.use_override = true
		cam.override_point = Vector3(bb.position.x + bb.size.x * 0.5, bb.position.y + bb.size.y * 0.62,
			bb.end.z - bb.size.z * 0.3)
		var d: String = OS.get_environment("DENDRO_CAMDIST")
		cam.override_dist = float(d) if d != "" else 1.6
		cam.set_angles(0.0, 0.1)
	elif preset == "trunk":
		cam.use_override = true
		cam.override_point = Vector3(0.0, 1.3, 0.0)
		cam.override_dist = 1.4
		cam.set_angles(0.0, 0.05)
	elif preset == "low":
		cam.frame_from(0.5, -0.3)
	elif preset == "wide":
		cam.toggle_ensemble()
	elif preset == "roots":
		cam.toggle_root_view()
	var yw: String = OS.get_environment("DENDRO_YAW")
	var pt: String = OS.get_environment("DENDRO_PITCH")
	if yw != "" or pt != "":
		cam.set_angles(deg_to_rad(float(yw)) if yw != "" else cam.goal_yaw,
			deg_to_rad(float(pt)) if pt != "" else cam.goal_pitch)


## Fast-forward at max speed (10 years/s) through the normal _process path and report frame times.
func _run_bench(seconds: float, shot: String) -> void:
	benching = true
	hud.set_rings_visible(true)
	var static_bench: bool = OS.get_environment("DENDRO_STATIC") == "1"
	if static_bench:
		var by: String = OS.get_environment("DENDRO_YEARS")
		var bd: String = OS.get_environment("DENDRO_DOY")
		_advance_days_direct((float(by) if by != "" else 200.0) * 365.0 + (float(bd) - 1.0 if bd != "" else 199.0))
		_apply_view_env()
		_rebuild_meshes(true)
		hud.set_playing(false)
		_spawn_plot_env()
		_settle_view()
	else:
		# Time-lapse from DENDRO_YEARS (default: from seed) at DENDRO_SPEED years/s (default 10, the maximum).
		var fy: String = OS.get_environment("DENDRO_YEARS")
		if fy != "":
			_advance_days_direct(float(fy) * 365.0 + 100.0)
			_rebuild_meshes(true)
			_settle_view()
		_apply_view_env()
		var sp: String = OS.get_environment("DENDRO_SPEED")
		var dps: float = (float(sp) if sp != "" else 10.0) * 365.0
		hud.speed_slider.value = log(dps) / log(Hud.MAX_SPEED_DAYS)
		hud.set_playing(true)
	hud.set_rings_visible(OS.get_environment("DENDRO_RINGS") == "1")
	var bp: String = OS.get_environment("DENDRO_PANEL")
	if bp != "":
		hud.open_panel(bp)
	var vp_rid: RID = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp_rid, true)
	for i: int in 30:
		await get_tree().process_frame
	var t_start: int = Time.get_ticks_usec()
	var last: int = t_start
	var n: int = 0
	var worst: float = 0.0
	var frame_ms: PackedFloat32Array = PackedFloat32Array()
	var proc_sum: float = 0.0
	var gpu_sum: float = 0.0
	var cpu_sum: float = 0.0
	var counts0: Array[int] = rebuild_counts.duplicate()
	envelope_ms = 0.0
	soil.build_ms = 0.0
	var soil_builds0: int = soil.rebuild_count
	proc_ms_sum = 0.0
	proc_ms_max = 0.0
	var age_start: float = sim.get_age_years()
	Prof.take()
	sim.prof_take()
	while float(Time.get_ticks_usec() - t_start) / 1.0e6 < seconds:
		await get_tree().process_frame
		if static_bench:
			cam.set_angles(cam.yaw + 0.02, 0.1 + 0.4 * sin(float(n) * 0.01))
		var now: int = Time.get_ticks_usec()
		var ft: float = float(now - last) / 1000.0
		last = now
		worst = maxf(worst, ft)
		frame_ms.append(ft)
		proc_sum += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		gpu_sum += RenderingServer.viewport_get_measured_render_time_gpu(vp_rid)
		cpu_sum += RenderingServer.viewport_get_measured_render_time_cpu(vp_rid)
		n += 1
	var wall: float = float(Time.get_ticks_usec() - t_start) / 1000.0
	print("[dendro][bench] msaa=%d frames=%d avg_frame=%.2f ms (%.1f FPS) worst=%.1f ms script_process avg=%.2f ms max=%.1f ms, avg_render_cpu=%.2f ms avg_render_gpu=%.2f ms" % [
		get_viewport().msaa_3d, n, wall / n, 1000.0 * n / wall, worst, proc_ms_sum / n, proc_ms_max, cpu_sum / n, gpu_sum / n])
	print("[dendro][bench] end age=%.1f y height=%.1f m rings=%d, mesh rebuilds (wood/leaf/root) = %d/%d/%d in %.1f s" % [
		sim.get_age_years(), sim.get_height_m(), sim.get_ring_widths().size(),
		rebuild_counts[0] - counts0[0], rebuild_counts[1] - counts0[1], rebuild_counts[2] - counts0[2], wall / 1000.0])
	print("[dendro][bench] soil body: %d rebuilds, %.1f ms building, %.1f ms envelope processing (total over the run)" % [
		soil.rebuild_count - soil_builds0, soil.build_ms, envelope_ms])
	frame_ms.sort()
	var over33: int = 0
	var over50: int = 0
	for f: float in frame_ms:
		over33 += 1 if f > 33.4 else 0
		over50 += 1 if f > 50.0 else 0
	print("[dendro][bench] frame times: median %.1f ms, p95 %.1f ms, p99 %.1f ms, %d frames > 33 ms, %d > 50 ms" % [
		frame_ms[frame_ms.size() / 2], frame_ms[int(frame_ms.size() * 0.95)], frame_ms[int(frame_ms.size() * 0.99)], over33, over50])
	print("[dendro][bench] simulated %.2f years in %.1f s = %.2f years/s (asked %.2f), flux=%s rings=%s" % [
		sim.get_age_years() - age_start, wall / 1000.0, (sim.get_age_years() - age_start) / (wall / 1000.0), speed_dps / 365.0,
		str(flux.enabled), str(hud.is_rings_visible())])
	if Prof.on:
		_print_profile(n, proc_ms_sum / n, cpu_sum / n, gpu_sum / n, wall / n)
	if shot != "" and DisplayServer.get_name() != "headless":
		var img: Image = get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(shot.get_base_dir())
		img.save_png(shot)
	get_tree().quit()


## Per-frame cost breakdown of the bench run (DENDRO_PROFILE=1): GDScript sections (Prof) and the binding's
## own timers (TreeSim.prof_take: simulation, mesh build / conversion / surface upload per mesh).
func _print_profile(n: int, process_ms: float, render_cpu: float, render_gpu: float, frame_ms: float) -> void:
	print("[dendro][prof] per frame (%d frames): frame %.2f ms; main.gd _process %.2f ms, render cpu %.2f ms, gpu %.2f ms" % [
		n, frame_ms, process_ms, render_cpu, render_gpu])
	# GDScript sections (gd.mesh.* are inside gd.rebuild_meshes), then the binding (rs.<mesh>.build / .convert /
	# .upload are inside the gd.mesh.* that asked for them; rs.sim is inside gd.simulate).
	for d: Dictionary in [Prof.take(), sim.prof_take()]:
		var keys: Array = d.keys()
		keys.sort_custom(func(a: String, b: String) -> bool: return (d[a] as Vector3).x > (d[b] as Vector3).x)
		for k: String in keys:
			var v: Vector3 = d[k]
			print("[dendro][prof]   %-22s %7.3f ms/frame  (%5d calls, %.2f ms/call, longest %.1f ms)" % [k, v.x / n, int(v.y), v.x / maxf(v.y, 1.0), v.z])


# ------------------------------------ self-test --------------------------------------------

var _failures: int = 0


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		print("[selftest] PASS  %s %s" % [name, detail])
	else:
		_failures += 1
		print("[selftest] FAIL  %s %s" % [name, detail])


func _press_key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev: InputEventKey = InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)


func _run_days_ui(days: float) -> void:
	accumulator = days
	while accumulator > 0.0:
		_simulate()


func _run_until_rings(count: int, max_days: int = 4000) -> void:
	var d: int = 0
	while sim.get_ring_widths().size() < count and d < max_days:
		_run_days_ui(5.0)
		d += 5


## The shown soil body (snapped) contains every cell of the core's root envelope: rim beyond the farthest
## root of each sector, underside below the deepest root at each distance.
func _check_soil_encloses_roots(label: String) -> void:
	var ns: int = SoilBlock.ENV_SECTORS
	var nb: int = SoilBlock.ENV_BINS
	var env: PackedFloat32Array = sim.get_root_envelope(ns, nb)
	var bw: float = env[0] / nb
	var worst: String = ""
	for s: int in ns:
		var a: float = PI * 0.5 - (float(s) + 0.5) / ns * TAU  # core sector centre -> soil azimuth
		for b: int in nb:
			var d: float = env[1 + s * nb + b]
			if d <= 0.0:
				continue
			var r: float = (float(b) + 0.5) * bw
			if soil.rim_radius(a) < r - 0.5 * bw:
				worst = "rim %.2f < root at %.2f (sector %d)" % [soil.rim_radius(a), r, s]
			elif soil.depth_at(r, a) < d - 0.03:
				worst = "underside %.2f above root at %.2f m (r %.2f, sector %d)" % [soil.depth_at(r, a), d, r, s]
	_check("soil body encloses the roots (%s)" % label, worst == "", worst + " r=%.1f d=%.1f spread=%.1f root depth=%.1f" % [
		soil.radius, soil.depth, sim.get_root_spread_m(), sim.get_root_depth_m()])


func _run_selftest() -> void:
	print("[selftest] start (display driver: %s)" % DisplayServer.get_name())
	get_window().size = Vector2i(1600, 1000)  # the performance-target window (headless defaults to a square one)
	for i: int in 3:
		await get_tree().process_frame

	# 1. Play / pause through the button and through the Space key.
	hud.play_button.button_pressed = false
	await get_tree().process_frame
	_check("pause button stops sim flag", not playing and not hud.is_playing())
	_check("pause button label", hud.play_button.text == "▶ Lecture", hud.play_button.text)
	var age0: float = sim.get_age_years()
	for i: int in 5:
		await get_tree().process_frame
	_check("paused: age frozen", sim.get_age_years() == age0)
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = KEY_SPACE
	ev.physical_keycode = KEY_SPACE
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	_check("Space key resumes play", playing and hud.is_playing())
	hud.speed_slider.value = 0.6
	for i: int in 20:
		await get_tree().process_frame
	_check("playing: age advances", sim.get_age_years() > age0, "%.3f -> %.3f" % [age0, sim.get_age_years()])
	hud.play_button.button_pressed = false

	# 2. Speed extremes.
	hud.speed_slider.value = hud.speed_slider.min_value
	_check("speed min = 1 hour/s", absf(speed_dps - 1.0 / 24.0) < 0.002, "%.4f" % speed_dps)
	hud.speed_slider.value = hud.speed_slider.max_value
	_check("speed max = 10 years/s", absf(speed_dps - 3650.0) < 1.0, "%.1f" % speed_dps)
	hud.speed_slider.value = 0.5

	# 3. New seed resets age, rings, soil block, drought button.
	_apply_seed(11)
	_run_days_ui(3.0 * 365.0 + 100.0)
	hud.drought_button.button_pressed = true
	var old_seed: int = seed_value
	var rings_before: int = sim.get_ring_widths().size()
	_check("grown before reseed", sim.get_age_years() > 3.0 and rings_before >= 3, "age %.1f rings %d" % [sim.get_age_years(), rings_before])
	hud.seed_button.pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check("new seed: age reset", sim.get_age_years() < 0.1, "%.3f" % sim.get_age_years())
	_check("new seed: rings cleared", sim.get_ring_widths().size() == 0)
	_check("new seed: seed changed", seed_value != old_seed)
	_check("new seed: drought released", not hud.drought_button.button_pressed)
	# 3 bis. The big greenhouse: a space of it puts the plant under its set points (logged), shows its painting
	# and paving; open air takes it out; a new seed starts in open air.
	hud.shelter_option.select(3)
	hud.shelter_option.item_selected.emit(3)
	var gh: PackedFloat32Array = sim.get_greenhouse()
	_check("greenhouse: the tropical house puts the plant under 18 °C nights, watered", gh.size() == 4 and absf(gh[3] - GreenhouseSpaces.IRRIGATION) < 0.01 and absf(gh[0] - 18.0) < 0.01 and GreenhouseSpaces.index_of(gh) == 2, str(gh))
	_check("greenhouse: its painting and paving", backdrop._pano == Game.load_art("paysages/serre") and float(landscape.mat.get_shader_parameter("paved")) == 1.0)
	_run_days_ui(40.0)
	_check("greenhouse: nights held above the heating set point", sim.get_temperature_c() >= 18.0 - 0.01, "%.2f °C" % sim.get_temperature_c())
	hud.shelter_option.select(0)
	hud.shelter_option.item_selected.emit(0)
	_check("greenhouse: back to open air", sim.get_greenhouse().size() == 0 and float(landscape.mat.get_shader_parameter("paved")) == 0.0)
	hud.shelter_option.item_selected.emit(1)
	hud.seed_button.pressed.emit()
	await get_tree().process_frame
	_check("greenhouse: a new seed starts in open air", sim.get_greenhouse().size() == 0 and hud.shelter_option.selected == 0)
	_check("new seed: soil body back to a seedling clod", soil.depth < 0.6 and soil.radius < 1.0, "r=%.2f d=%.2f" % [soil.radius, soil.depth])

	# 4. Drought produces a narrower ring (same seed with / without forced drought in year 10).
	_apply_seed(4242)
	_run_until_rings(10)
	var a_w: PackedFloat32Array = sim.get_ring_widths()
	var a_f: PackedByteArray = sim.get_ring_forced_drought()
	_apply_seed(4242)
	_run_until_rings(9)
	hud.drought_button.button_pressed = true
	_run_until_rings(10)
	hud.drought_button.button_pressed = false
	var b_w: PackedFloat32Array = sim.get_ring_widths()
	var b_f: PackedByteArray = sim.get_ring_forced_drought()
	var ok_sizes: bool = a_w.size() >= 10 and b_w.size() >= 10
	_check("rings produced", ok_sizes, "A=%d B=%d" % [a_w.size(), b_w.size()])
	if ok_sizes:
		_check("drought year: narrower ring", b_w[9] < a_w[9] * 0.95, "normal %.3f mm vs drought %.3f mm" % [a_w[9], b_w[9]])
		_check("drought year: flagged forced", b_f[9] == 1 and a_f[9] == 0)
		_check("earlier rings identical", is_equal_approx(a_w[8], b_w[8]))

	# 5. Ring panel toggle + ring view interaction.
	var view: Vector2 = get_viewport().get_visible_rect().size
	hud.flux_button.button_pressed = false  # sections 5 and 7 measure the layout without the flux panel (it docks in the side column)
	hud.rings_button.button_pressed = false
	await get_tree().process_frame
	var free_closed: Rect2 = hud.free_rect(view)
	hud.rings_button.button_pressed = true
	await get_tree().process_frame
	await get_tree().process_frame
	_check("rings button shows panel", hud.is_rings_visible())
	_check("rings panel shrinks free area", hud.free_rect(view).end.x < free_closed.end.x,
		"%.0f < %.0f" % [hud.free_rect(view).end.x, free_closed.end.x])
	var rv: RingView = hud.get_ring_view()
	var w: PackedFloat32Array = PackedFloat32Array()
	var st: PackedFloat32Array = PackedFloat32Array()
	var ef: PackedFloat32Array = PackedFloat32Array()
	for i: int in 150:
		w.append(0.5 + 1.5 * exp(-float(i) / 40.0))
		st.append(0.6 if i == 100 else 0.05)
		ef.append(0.5)
	rv.size = Vector2(360.0, 420.0)
	rv.set_data(w, st, ef, PackedByteArray())
	var g: Dictionary = rv._geometry()
	_check("ring view: centre hits an inner ring", rv._ring_at(g["c"]) == 0)
	_check("ring view: outside = none", rv._ring_at((g["c"] as Vector2) + Vector2(1000.0, 0.0)) == -1)
	var edge: float = rv._radii[149] * (g["scale"] as float)
	_check("ring view: outermost ring picked", rv._ring_at((g["c"] as Vector2) + Vector2(edge - 0.5, 0.0)) == 149)
	rv._zoom_at(g["c"], 1.25)
	_check("ring view: wheel zoom", rv.get_zoom() > 1.2, "%.2f" % rv.get_zoom())
	rv.reset_view()
	_check("ring view: reset", rv.get_zoom() == 1.0)
	await get_tree().process_frame
	hud.rings_button.button_pressed = false
	await get_tree().process_frame
	_check("rings button hides panel", not hud.is_rings_visible())

	# 6. Mesh rebuild gating: unchanged versions -> no rebuild.
	for i: int in 4:
		_rebuild_meshes()  # one stale mesh per call
	var c0: Array[int] = rebuild_counts.duplicate()
	for i: int in 4:
		_rebuild_meshes()
	_check("mesh rebuild skipped when versions unchanged", c0 == rebuild_counts, str(rebuild_counts))
	_run_days_ui(1.0)
	_check("versions reported", sim.get_wood_version() >= 0 and sim.get_leaf_version() >= 0 and sim.get_root_version() >= 0)
	# Background builds (paused: _process requests the stale meshes, swaps them in when the worker is done).
	hud.set_playing(false)
	_run_days_ui(40.0)
	var stale0: int = _stale_mask()
	var waited: int = 0
	while _stale_mask() != 0 and waited < 600:
		await get_tree().process_frame
		waited += 1
	_check("async meshes: stale meshes rebuilt in the background, versions caught up", stale0 != 0 and _stale_mask() == 0
		and wood_mi.mesh != null and wood_mi.mesh.get_surface_count() == 1, "mask %d, %d frames" % [stale0, waited])
	_run_days_ui(40.0)
	var started: bool = sim.mesh_request(_stale_mask())
	var w0: Mesh = wood_mi.mesh
	_apply_seed(seed_value)  # the tree is replaced while the build runs: its result must be dropped
	for i: int in 30:
		await get_tree().process_frame
	_check("async meshes: a build of a replaced tree is discarded", started and not sim.mesh_busy() and sim.mesh_poll() == 0
		and (wood_mi.mesh != w0 or _wood_ver == sim.get_wood_version()))
	# Time-lapse with the mesh worker busy: the live tree equals one grown directly (threads read copies only).
	hud.speed_slider.value = hud.speed_slider.max_value
	hud.set_playing(true)
	var saw_tl: bool = false
	for i: int in 90:
		await get_tree().process_frame
		saw_tl = saw_tl or _leaf_tl
	hud.set_playing(false)
	_check("time-lapse: summer crown with the season drawn by the leaf shader", saw_tl)
	waited = 0
	while (_leaf_tl or _stale_mask() != 0) and waited < 600:
		await get_tree().process_frame
		waited += 1
	_check("paused after time-lapse: the true leaf mesh of today is back, shader season off", not _leaf_tl
		and (leaf_mat.get_shader_parameter("tl_on") as float) == 0.0 and _leaf_ver == sim.get_leaf_version(), "%d frames" % waited)
	var ref: TreeSim = TreeSim.new()

	ref.set_species(sim.get_species())
	ref.set_soil(sim.get_soil())
	ref.reset(seed_value)
	ref.advance_days(float(sim.get_days_elapsed()))
	_check("time-lapse with background mesh builds: same state hash as a direct run", sim.get_days_elapsed() > 365
		and ref.get_state_hash() == sim.get_state_hash(), "%d days, %s vs %s" % [sim.get_days_elapsed(), sim.get_state_hash(), ref.get_state_hash()])
	hud.speed_slider.value = 0.5
	var cmp: String = sim.debug_compare_surfaces()
	_check("Rust surface encoding identical to Godot's add_surface_from_arrays", cmp == "" or cmp == "skipped", cmp)
	_check_bark_tangents()

	# 7. Framing at default angles: crown + plug inside the free area, tree fills >= 55 % of its height.
	hud.rings_button.button_pressed = false  # default layout (the ring panel narrows the free area)
	await get_tree().process_frame
	var lens_r: Array[float] = []
	var species0: int = sim.get_species()
	var combos: Array[Vector2i] = []
	for sp: int in [sim.find_species("quercus_robur"), sim.find_species("prunus_avium")]:
		for yrs: int in [1, 5, 20, 40, 100, 200, 300]:
			combos.append(Vector2i(sp, yrs))
	# The pilot conifer and fruit tree too (a tall narrow cone, a low broad crown). The apple is framed at
	# 80 y, the low end of its published longevity (80-100 y): at 100 y the seed-7 apple may already be dead.
	for sp_id: String in ["picea_abies", "malus_domestica"]:
		if sim.find_species(sp_id) >= 0:
			for yrs: int in [20, 80 if sp_id == "malus_domestica" else 100]:
				combos.append(Vector2i(sim.find_species(sp_id), yrs))
	for combo: Vector2i in combos:
		var years: int = combo.y
		sim.set_species(combo.x)
		_apply_seed(7)
		_advance_days_direct(float(years) * 365.0 + 200.0)
		_rebuild_meshes(true)
		for i: int in 3:
			await get_tree().process_frame
		cam.reset_view()
		_settle_view()
		var vsize: Vector2 = get_viewport().get_visible_rect().size
		var free_raw: Rect2 = hud.free_rect(vsize)
		# 4 px, or 2 % of the width: a wide root lens is width-bound, and its near rim points shift by ~2 % with
		# the viewport offset the solver treats as centred.
		var free: Rect2 = free_raw.grow(maxf(4.0, 0.02 * free_raw.size.x))
		var camera: Camera3D = cam.get_camera()
		var h: float = sim.get_height_m()
		var cr: float = sim.get_crown_radius_m()
		var detail: String = "age %d h=%.1f cr=%.1f plug r=%.1f d=%.1f dist=%.1f view=%s free=%s" % [years, h, cr, soil.radius, soil.depth, cam.distance, str(vsize), str(free_raw)]
		var all_in: bool = true
		var ymin_s: float = INF
		var ymax_s: float = -INF
		var xmin_s: float = INF
		var xmax_s: float = -INF
		for p: Vector3 in cam.framing_points(h, cr, soil.radius, soil.depth, soil.wedge_width, soil.keel_depth):
			var sp2: Vector2 = camera.unproject_position(p)
			xmin_s = minf(xmin_s, sp2.x)
			xmax_s = maxf(xmax_s, sp2.x)
			ymin_s = minf(ymin_s, sp2.y)
			ymax_s = maxf(ymax_s, sp2.y)
			if not free.has_point(sp2):
				all_in = false
				detail += " OUT(%s->%s)" % [str(p), str(sp2)]
		_check("framing: crown+plug inside free area", all_in, detail + " ys=[%.0f..%.0f] free=[%.0f..%.0f]" % [ymin_s, ymax_s, free_raw.position.y, free_raw.end.y])
		var y_base: float = camera.unproject_position(Vector3.ZERO).y
		var y_top: float = camera.unproject_position(Vector3(0.0, h, 0.0)).y
		var frac: float = (y_base - y_top) / free_raw.size.y
		# The default view frames the TREE (crown + trunk + the soil mass under it), not the 80 m soil disc: the
		# rim of an old tree's lens may run off-screen, so the tree must still fill the free height.
		# (A seedling is smaller than the clod it grows in: only 28 % there.)
		_check("framing: tree fills 50-98 %% of the free height (sp %d)" % combo.x, frac >= (0.5 if h >= 3.0 else 0.28) and frac <= 0.98,
			"age %d: height %.0f %%" % [years, frac * 100.0])
		_check("framing: camera outside the trunk and the soil", not cam.is_blocked(camera.global_position),
			"cam %s" % str(camera.global_position))
		# Soil body follow rules (the camera/soil were just snapped to this tree).
		_check_soil_encloses_roots("age %d" % years)
		lens_r.append(soil.radius)
		_check("root clip uniform equals soil radius", is_equal_approx(root_mat.get_shader_parameter("clip_radius") as float, soil.radius),
			"%.3f vs %.3f" % [root_mat.get_shader_parameter("clip_radius") as float, soil.radius])
		_check("root clip depth equals plug depth", is_equal_approx(root_mat.get_shader_parameter("clip_depth") as float, soil.depth))
	sim.set_species(species0)
	_check("soil body scales with the roots (1 y clod -> 200 y lens)", lens_r.size() >= 14 and lens_r[5] > 4.0 * lens_r[0] and lens_r[4] > lens_r[3],
		str(lens_r))
	# Eases toward a new envelope, rebuilding only when it moved noticeably (no per-frame rebuild).
	var builds0: int = soil.rebuild_count
	for i: int in 10:
		soil.fit(1.0 / 60.0)
	_check("soil mesh not rebuilt while the envelope is unchanged", soil.rebuild_count == builds0)
	_apply_seed(9)
	_advance_days_direct(30.0 * 365.0)
	var d_small: float = soil.depth
	_update_soil_envelope()
	var frames: int = 0
	while not soil.settled() and frames < 900:
		soil.fit(1.0 / 60.0)
		frames += 1
	_check("soil eases to the grown roots in a few seconds, with few rebuilds (final shape built)", soil.settled() and soil.depth > d_small
		and soil.rebuild_count - builds0 <= 16, "%d frames, %d rebuilds, d %.2f -> %.2f" % [frames, soil.rebuild_count - builds0, d_small, soil.depth])
	soil.reset()
	_check("soil reset on new seed", soil.radius < 1.0 and soil.depth < 0.6)
	_check("wedge opens 110 degrees", is_equal_approx(rad_to_deg(soil.wedge_width), 110.0))

	# 7b. Ageing and death (dendro_core::vitality): a plum (short-lived) declines and dies at its own pace, the
	# time-lapse pauses on the death, the HUD « État » line says so, the dead stem stands, then collapses.
	var age_sp_keep: int = sim.get_species()
	var age_speed_keep: float = hud.speed_slider.value
	var age_play_keep: bool = hud.is_playing()
	sim.set_species(sim.find_species("prunus_domestica"))
	_apply_seed(3)
	var age_vd: Dictionary = sim.get_vitality()
	_check("vitality: modelled, trunk alive at the start", bool(age_vd["modelled"]) and bool(age_vd["trunk_alive"]) and int(age_vd["death_age"]) == -1, str(age_vd))
	_check("HUD state: vigorous young tree", Hud.vitality_text(age_vd).begins_with("État : vigoureux"), Hud.vitality_text(age_vd))
	# Bark-beetle risk and death (host in a crisis year, dendro_core::vitality): the HUD lines, on a
	# synthetic state (the core tests the mechanism, tests/ageing.rs).
	var bb_live: String = Hud.vitality_text({"modelled": true, "death_age": -1, "reserve": 0.1, "vigour": 0.2, "bark_beetle_probability": 0.05})
	_check("HUD state: bark-beetle risk of a weakened host", bb_live.contains("Risque de scolytes : 5,0 % par an"), bb_live)
	_check("HUD state: no beetle line without risk", not Hud.vitality_text(age_vd).contains("scolytes"), Hud.vitality_text(age_vd))
	var bb_dead: String = Hud.vitality_text({"modelled": true, "death_age": 233, "cause": "scolytes (attaque d'un arbre affaibli)", "standing_dead": true, "collapse_in": 20})
	_check("HUD state: bark-beetle death, standing snag", bb_dead.contains("Cause : scolytes") and bb_dead.contains("Mort sur pied"), bb_dead)
	# The game's reaction to a dead trunk, on a young tree killed by the test hook (same path as an emergent
	# death): the death ages themselves are engine facts, checked once in dendro-core/tests/ageing.rs.
	_advance_days_direct(8.0 * 365.0)
	hud.speed_slider.value = hud.speed_slider.max_value
	hud.set_playing(true)
	await get_tree().process_frame
	sim.test_trunk_dies()
	var death_frames: int = 0
	while playing and death_frames < 600:
		await get_tree().process_frame
		death_frames += 1
	age_vd = sim.get_vitality()
	_check("vitality: the trunk dies (test hook), death age recorded", not sim.get_trunk_alive() and int(age_vd["death_age"]) >= 8
		and String(age_vd["cause"]) != "", "age %.1f, %s" % [sim.get_age_years(), str(age_vd)])
	_check("time-lapse pauses when the trunk dies", not playing and not hud.is_playing())
	var age_st: String = Hud.vitality_text(age_vd)
	_check("HUD state: dead trunk, age and cause", age_st.begins_with("État : tronc mort à %d ans" % int(age_vd["death_age"])) and String(age_vd["cause"]) != "", age_st)
	_check("dead stem stands (snag) with a collapse ahead", bool(age_vd["standing_dead"]) and int(age_vd["collapse_in"]) > 0 and age_st.contains("Mort sur pied"), age_st)
	_check("dead stem: no leafy shoot left", not bool(age_vd["alive"]) or bool(age_vd["resprouted"]), str(age_vd))
	var age_h_dead: float = sim.get_height_m()
	_advance_days_direct((float(age_vd["collapse_in"]) + 1.0) * 365.0)
	age_vd = sim.get_vitality()
	_check("dead stem collapses", bool(age_vd["collapsed"]) and not bool(age_vd["standing_dead"]) and Hud.vitality_text(age_vd).contains("Tronc effondré"),
		"%s ; height %.1f -> %.1f m" % [str(age_vd), age_h_dead, sim.get_height_m()])
	# (Stump sprouts, when the plum resprouted, may already be a few metres tall.)
	_check("collapsed stem: height drops (dead stem gone)", sim.get_height_m() < (0.8 if bool(age_vd["resprouted"]) else 0.3) * age_h_dead,
		"%.1f -> %.1f m, resprouted %s" % [age_h_dead, sim.get_height_m(), str(age_vd["resprouted"])])
	_rebuild_meshes(true)
	hud.speed_slider.value = age_speed_keep
	hud.set_playing(age_play_keep)
	sim.set_species(age_sp_keep)
	_apply_seed(5)

	hud.flux_button.button_pressed = true

	# 8. Camera: free 360-degree orbit (no yaw limit), pitch below the horizon, screen-space pan, zoom.
	_apply_seed(5)
	_advance_days_direct(40.0 * 365.0 + 200.0)
	_rebuild_meshes(true)
	_settle_view()
	var yaw0: float = cam.yaw
	var mm: InputEventMouseMotion = InputEventMouseMotion.new()
	mm.position = Vector2(700.0, 400.0)
	mm.relative = Vector2(-700.0, 0.0)
	mm.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(mm)
	await get_tree().process_frame
	_check("orbit: yaw is unlimited (way past the old +-1.15 rad)", cam.yaw - yaw0 > 3.0 and cam.goal_yaw == cam.yaw, "%.2f -> %.2f" % [yaw0, cam.yaw])
	cam.orbit(0.0, -300.0)
	_check("orbit: pitch can go below the horizon", cam.pitch < -0.3 and cam.pitch >= OrbitCamera.MIN_PITCH - 0.001, "%.2f" % cam.pitch)
	cam.orbit(0.0, 3000.0)
	_check("orbit: pitch clamped from above", cam.pitch <= OrbitCamera.MAX_PITCH + 0.001)
	cam.reset_view()
	cam.snap()
	var cam_before: Vector3 = cam.get_camera().global_position
	cam.zoom(0.5)
	_check("zoom takes manual control", cam.manual and cam.goal_distance < cam.distance)
	var gd: float = cam.goal_distance
	_frame_camera(0.0)
	_check("manual: auto-framing no longer overrides the zoom", is_equal_approx(cam.goal_distance, gd))
	cam.reframe()
	_frame_camera(0.0)
	_check("F re-frames (manual off, distance restored)", not cam.manual and cam.goal_distance > gd)
	cam.snap()
	var right: Vector3 = cam.get_camera().global_transform.basis.x
	var tgt0: Vector3 = cam.goal_target
	cam.pan(100.0, 0.0)
	var moved: Vector3 = cam.goal_target - tgt0
	_check("pan works in screen space (along camera right)", cam.manual and moved.length() > 0.1 and absf(moved.normalized().dot(-right)) > 0.99,
		"dot=%.3f" % moved.normalized().dot(-right))
	cam.reframe()
	_frame_camera(0.0)
	cam.snap()
	var tr: Vector2 = cam.get_camera().unproject_position(Vector3(0.0, sim.get_height_m() * 0.3, 0.0))
	cam.recentre_at(tr)
	_check("double-click on the trunk re-centres on the axis", cam.manual and absf(cam.goal_target.x) < 0.01 and absf(cam.goal_target.z) < 0.01 and cam.goal_target.y > 0.5,
		str(cam.goal_target))
	cam.reframe()
	_frame_camera(0.0)
	cam.snap()
	_check("camera position sane after re-frame", cam.get_camera().global_position.distance_to(cam_before) < 1.0,
		"%.2f m from %s" % [cam.get_camera().global_position.distance_to(cam_before), str(cam_before)])
	# Never inside the trunk or the ground, even at maximum zoom, with a low pitch, or aimed at the trunk.
	var blocked: String = ""
	for pitch_t: float in [OrbitCamera.MIN_PITCH, 0.0, 0.5]:
		for dist_t: float in [OrbitCamera.MIN_DIST, 0.5, 2.0, 8.0]:
			cam.manual = true
			cam.goal_target = Vector3(0.0, 1.0, 0.0)
			cam.target = cam.goal_target
			cam.set_angles(0.9, pitch_t)
			cam.goal_distance = dist_t
			cam.distance = dist_t
			cam.snap()
			if cam.is_blocked(cam.get_camera().global_position):
				blocked += " (pitch %.2f dist %.2f)" % [pitch_t, dist_t]
	_check("camera never ends up inside the trunk or the soil", blocked == "", blocked)
	_check("zoom limits: leaf to whole block", OrbitCamera.MIN_DIST <= 0.2 and OrbitCamera.MAX_DIST >= 3.0 * soil.radius)
	# Ensemble preset (E / DENDRO_CAM=wide): crown, full rim and keel all inside the free area.
	cam.reset_view()
	cam.toggle_ensemble()
	_frame_camera(0.0)
	cam.snap()
	var ext: Rect2 = cam.projected_extent()
	var free_e: Rect2 = hud.free_rect(get_viewport().get_visible_rect().size).grow(6.0)
	_check("ensemble preset frames everything", cam.ensemble and free_e.encloses(ext), "%s in %s" % [str(ext), str(free_e)])
	cam.toggle_ensemble()
	_check("ensemble toggles off", not cam.ensemble)

	# 9. Keys and controls: X / "Sol" slider (soil opacity), "Flux", G (Repères), R (root view), F (re-frame)
	#    through the real input path.
	_check("soil opaque by default", is_equal_approx(hud.soil_slider.value, 1.0) and soil.opacity == 1.0 and not soil.xray)
	_press_key(KEY_X)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("key X: soil see-through", soil.xray and is_equal_approx(soil.opacity, SoilBlock.LOW_OPACITY)
		and is_equal_approx(hud.soil_slider.value, SoilBlock.LOW_OPACITY), "%.2f" % soil.opacity)
	_check("legend shown when the soil is see-through", hud.is_legend_visible())
	_check("see-through soil casts no shadow", soil._soil_mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	_press_key(KEY_X)
	await get_tree().process_frame
	_check("key X again: opaque", not soil.xray and soil.opacity == 1.0 and soil._soil_mi.material_override == soil._soil_mat)
	hud.soil_slider.value = 0.5
	await get_tree().process_frame
	_check("Sol slider sets the opacity (dithered material)", is_equal_approx(soil.opacity, 0.5) and (soil._soil_mi.material_override == soil._soil_dither_mat or soil._soil_mi.material_override == soil._soil_a2c_mat)
		and is_equal_approx(soil._soil_dither_mat.get_shader_parameter("opacity") as float, 0.5))
	hud.soil_slider.value = 1.0
	await get_tree().process_frame
	_check("legend hidden again", not hud.is_legend_visible())
	# Flux follows the uptake: none in winter dormancy, strong in July; the toggle hides it.
	_apply_seed(5)
	_advance_days_direct(40.0 * 365.0 + 15.0)
	flux.snap(sim)
	_check("flux: nothing in January", flux.level == 0.0 and sim.get_water_uptake_mm() == 0.0)
	_advance_days_direct(185.0)
	flux.snap(sim)
	var july: float = flux.level
	_check("flux: strong in July", july > 0.3, "level %.2f, uptake %.2f mm/day" % [july, sim.get_water_uptake_mm()])
	var cmp40: String = sim.debug_compare_surfaces()
	_check("Rust surface encoding identical to Godot's (40-year oak in leaf)", cmp40 == "" or cmp40 == "skipped", cmp40)
	var up: PackedFloat32Array = sim.get_uptake_profile()
	_check("uptake profile: one triplet per soil layer", up.size() % 3 == 0 and up.size() >= 24)
	_check("flux uniforms reach the root shader", is_equal_approx(root_mat.get_shader_parameter("flux_level") as float, july)
		and (root_mat.get_shader_parameter("up_n") as int) > 0)
	_rebuild_meshes(true)
	var rm: ArrayMesh = root_mi.mesh as ArrayMesh
	_check("root mesh carries the along-root coordinate (UV2)", rm != null and rm.get_surface_count() > 0
		and (rm.surface_get_format(0) & Mesh.ARRAY_FORMAT_TEX_UV2) != 0)
	var ph0: float = flux.phase
	hud.set_playing(false)
	for i: int in 3:
		await get_tree().process_frame
	_check("flux frozen while paused", is_equal_approx(flux.phase, ph0))
	hud.flux_button.button_pressed = false
	await get_tree().process_frame
	_check("Flux button hides the flux", not flux.enabled and (root_mat.get_shader_parameter("flux_on") as float) == 0.0)
	hud.flux_button.button_pressed = true
	await get_tree().process_frame
	_check("Flux button shows it again", flux.enabled and (fine_root_mat.get_shader_parameter("flux_on") as float) == 1.0)
	# Whole-tree flux (TreeFluxView): real-unit values, paths, panel toggles.
	var fv: Dictionary = sim.get_flux()
	_check("flux: July sap and sugar flows", float(fv["xylem_l"]) > 1.0 and float(fv["phloem_down_gc"]) > float(fv["phloem_up_gc"])
		and float(fv["co2_in_g"]) > 0.0, "xylem %.1f L/j" % float(fv["xylem_l"]))
	flux.view.rebuild_geometry(sim)
	var paths: Array = sim.build_flux_geometry()
	_check("flux: path ribbons and gas sites built", (paths[0] as ArrayMesh).get_surface_count() == 1
		and (paths[1] as ArrayMesh).get_surface_count() == 1 and (paths[3] as PackedVector3Array).size() > 0)
	hud.flux_button.button_pressed = false
	hud.open_panel("flux")
	await get_tree().process_frame
	_check("flux panel opens (L) and turns the Flux overlay on", flux_panel.visible and hud.overlay == "flux" and flux.enabled)
	flux_panel.toggle_for("sugar").button_pressed = false
	await get_tree().process_frame
	_check("flux panel: sugar toggle hides phloem dashes", not flux.view.kind_on["sugar"])
	flux_panel.toggle_for("sugar").button_pressed = true
	hud.open_panel("")
	await get_tree().process_frame
	_check("flux panel closed with its slot", not flux_panel.visible)
	hud.flux_button.button_pressed = true
	_press_key(KEY_G)
	await get_tree().process_frame
	_check("key G: Repères on", hud.guides_button.button_pressed and guides.shown)
	hud.guides_button.button_pressed = false
	await get_tree().process_frame
	_check("Repères button off", not guides.shown)
	var steps_small: Vector2 = Guides.scale_steps(5.0)
	var steps_mid: Vector2 = Guides.scale_steps(20.0)
	var steps_big: Vector2 = Guides.scale_steps(45.0)
	_check("height scale adapts (1 / 5 / 10 m)", steps_small.y == 1.0 and steps_mid.y == 5.0 and steps_big.y == 10.0)
	_press_key(KEY_R)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("key R: root view on, legend shown", cam.root_view and hud.is_legend_visible())
	_check("root view looks through the wedge", absf(wrapf(cam.goal_yaw - soil.wedge_dir, -PI, PI)) < 0.01)
	_press_key(KEY_R)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("key R again: back to the tree view", not cam.root_view and not hud.is_legend_visible())
	# Seasonal views: a button only while there is something to see; a point view frames its point.
	_update_seasonal_views()
	_check("seasonal views follow the season",
		(hud.view_buttons["fleur"] as Button).visible == (sim.get_flower_density() > 0.05)
		and (hud.view_buttons["fruit"] as Button).visible == (sim.get_fruit_density() > 0.05)
		and (hud.view_buttons["rameau"] as Button).visible == (buds.counts.x > 0 and sim.get_leaf_density() < BudView.LEAFLESS),
		"fl %.2f fr %.2f buds %d leaves %.2f" % [sim.get_flower_density(), sim.get_fruit_density(), buds.counts.x, sim.get_leaf_density()])
	# Winter bud mesh: every triangle faces out (Godot's front faces turn clockwise; the other way round, the bud was
	# drawn from the inside, its shading reversed).
	var bm: ArrayMesh = BudView.bud_mesh(0.03, 0.012)
	var bf: PackedVector3Array = bm.get_faces()
	var outward: int = 0
	for i: int in range(0, bf.size(), 3):
		var c: Vector3 = (bf[i] + bf[i + 1] + bf[i + 2]) / 3.0
		var n: Vector3 = (bf[i + 2] - bf[i]).cross(bf[i + 1] - bf[i])
		if n.dot(Vector3(c.x, 0.0, c.z)) > 0.0 or (c.x * c.x + c.z * c.z < 1e-8 and n.y > 0.0):
			outward += 1
	_check("winter bud mesh faces out", bf.size() > 0 and outward == bf.size() / 3, "%d / %d" % [outward, bf.size() / 3])
	cam.show_point("fruit", Vector3(1.0, 2.0, 0.5), 0.1)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("point view aims at its point", cam.current_view() == "fruit" and cam.goal_target.is_equal_approx(Vector3(1.0, 2.0, 0.5))
		and cam.goal_distance < 1.0, "%s %.2f" % [cam.goal_target, cam.goal_distance])
	cam.show_view("")
	cam.zoom(0.7)
	_press_key(KEY_F)
	await get_tree().process_frame
	_check("key F: re-frame", not cam.manual)

	# 10. Season look: backdrop warm in summer / cool in winter, litter in autumn, soil layer defaults.
	_check("backdrop: summer warm, winter cool", Backdrop.warmth_for_day(172) > 0.95 and Backdrop.warmth_for_day(355) < 0.15)
	_check("litter: autumn heavy, summer gone", _litter_for_day(310) > 0.8 and _litter_for_day(200) < 0.02)
	_check("litter: stays all winter, rots by spring", _litter_for_day(40) > 0.95 and _litter_decay(300) == 0.0 and _litter_decay(20) > 0.2 and _litter_decay(110) > 0.9)
	var hb: PackedFloat32Array = sim.get_horizon_bottoms()
	var increasing: bool = hb.size() >= 2
	for i: int in range(1, hb.size()):
		increasing = increasing and hb[i] > hb[i - 1]
	_check("soil layers: horizons come from the simulation, top to bottom",
		increasing and soil.layer_count == mini(hb.size(), 8) and sim.get_horizon_kinds().size() == hb.size(), "%d horizons" % hb.size())
	sim.set_soil(1)
	_apply_seed(seed_value)
	_check("soil choice: shallow soil has rock, default has none", sim.get_bedrock_depth_m() > 0.0, "%.2f m" % sim.get_bedrock_depth_m())
	_advance_days_direct(50.0 * 365.0 + 200.0)
	_rebuild_meshes(true)
	_settle_view()
	var rock: float = sim.get_bedrock_depth_m() + SoilBlock.ROCK_SLAB
	var flat: bool = true
	for f: float in [0.0, 0.2, 0.5, 0.75]:
		for a: float in [soil.wedge_dir + PI, soil.wedge_dir + PI * 0.6]:
			flat = flat and absf(soil.depth_at(f * soil.rim_radius(a), a) - rock) < 0.02
	_check("shallow soil: flat rock bottom under the bedrock surface", flat and soil.depth <= rock + 0.2, "rock %.2f m, depth %.2f" % [rock, soil.depth])
	_check_soil_encloses_roots("shallow soil")
	sim.set_soil(0)
	_apply_seed(seed_value)
	_check("soil choice: back to deep loam", sim.get_bedrock_depth_m() < 0.0 and sim.get_age_years() < 0.1)

	# 11. Species: selector populated (every registry species, grouped by category), every species loads and
	# grows, cherry blooms (flower mesh), oak never does, the evergreen spruce stays green in winter.
	var oak_i: int = sim.find_species("quercus_robur")
	var cherry_i: int = sim.find_species("prunus_avium")
	var n_sp: int = sim.get_species_ids().size()
	var n_items: int = 0
	var n_headers: int = 0
	for k: int in hud.species_option.item_count:
		if hud.species_option.is_item_separator(k):
			n_headers += 1
		else:
			n_items += 1
	_check("species selector lists every registry species", n_items == n_sp and n_sp >= 4, "%d items, %d species" % [n_items, n_sp])
	var cats: PackedStringArray = sim.get_species_categories()
	var distinct: Dictionary = {}
	for c: String in cats:
		distinct[c] = true
	_check("species selector grouped under category headers", n_headers == distinct.size(), "%d headers, %d categories" % [n_headers, distinct.size()])
	_check("species selector shows French common names",
		hud.species_option.get_item_text(hud.species_option.get_item_index(cherry_i)) == "Merisier")
	var ids: PackedStringArray = sim.get_species_ids()
	var bad: Array[String] = []
	# One species per tree category (the first of the registry): the game's path (species switch, meshes) does
	# not depend on the species; every species grows and builds its meshes in the engine tests
	# (dendro-core/tests/species_registry.rs), so this loop does not grow with the number of species.
	var seen_cat: Dictionary = {}
	for i: int in n_sp:
		if cats[i] == "Arbustes et arbrisseaux" or cats[i] == "Fleurs et herbacées":
			continue  # arc « fleurs » : FloraSelftest
		if cats[i] == "Légumes et aromatiques" or cats[i] == "Petits fruits":
			continue  # arc « potager » : GardenSelftest
		if seen_cat.has(cats[i]):
			continue
		seen_cat[cats[i]] = true
		sim.set_species(i)
		_apply_seed(3)
		_advance_days_direct(6.0 * 365.0 + 190.0)
		_rebuild_meshes(true)
		var lm: ArrayMesh = leaf_mi.mesh as ArrayMesh
		if sim.get_species() != i or sim.get_height_m() <= 0.3 or wood_mi.mesh == null or lm == null or lm.get_surface_count() == 0:
			bad.append("%s (%.2f m)" % [ids[i], sim.get_height_m()])
	_check("one species per tree category loads, grows 6 years and builds its meshes", bad.is_empty() and seen_cat.size() >= 1, str(bad))
	var spruce_i: int = sim.find_species("picea_abies")
	if spruce_i >= 0:
		sim.set_species(spruce_i)
		_apply_seed(3)
		_advance_days_direct(15.0 * 365.0 + 15.0)  # mid-January
		_rebuild_meshes(true)
		var wl: ArrayMesh = leaf_mi.mesh as ArrayMesh
		var c: Color = sim.get_leaf_color()
		_check("spruce: evergreen, needles in winter, green", sim.get_evergreen() and sim.get_leaf_type() == 1 and wl != null
			and wl.get_surface_count() > 0 and c.g > c.r and sim.get_leaf_density() > 0.6, "density %.2f, colour %s" % [sim.get_leaf_density(), c])
		_check("spruce: needle texture, cone fruit", leaf_mat.get_shader_parameter("leaf_tex") != _oak_leaf and sim.get_fruit_kind() == 3)
		_check("spruce: no autumn look in winter", _autumn_look() == 0.0)
	hud.species_selected.emit(cherry_i)  # same path as the OptionButton
	_check("species switch: cherry simulated", sim.get_species() == cherry_i and sim.get_age_years() < 0.1 and sim.get_leaf_lobes() == 0)
	_check("cherry bark look: lenticels, no fissures", sim.get_bark_lenticels() > 0.5 and sim.get_bark_fissures() < 0.5 and bark_mat.roughness < 0.7,
		"rough %.2f" % bark_mat.roughness)
	_advance_days_direct(12.0 * 365.0)
	# Fleurs voyantes d'une espèce à cartes : dessinées en 3D par FlowerView (instances du moteur), plus en cartes.
	var bloom_n: int = 0
	var bloom_doy: int = -1
	for d: int in 140:
		sim.advance_days(1.0)
		var n_inst: int = sim.get_flower_instances().size() / 18
		if n_inst > 0 and sim.get_flower_density() > 0.3:
			bloom_n = n_inst
			bloom_doy = sim.get_day_of_year()
			break
	_check("cherry >= 10 y: 3D flowers at bloom, no blossom cards", bloom_n > 0 and bloom_n <= 20000 and sim.build_flower_mesh().get_surface_count() == 0,
		"%d flowers, doy %d" % [bloom_n, bloom_doy])
	_rebuild_meshes(true)
	_update_view_state(1.0)
	var fview: FlowerView = null
	for ch: Node in get_children():
		if ch is FlowerView:
			fview = ch
	if fview != null:
		fview.refresh(true)
	_check("FlowerView draws the cherry blossoms", fview != null and fview.counts.x > 0, str(fview.counts if fview != null else Vector2i.ZERO))
	if fview != null:
		fview._update_far_grow()
	_check("FlowerView: seen whole, the cherry bouquets are enlarged so the bloom reads as a cloud",
		fview != null and fview.far_grow > 1.2 and fview.far_grow <= FlowerView.FAR_MAX_GROW, str(fview.far_grow if fview != null else 0.0))
	hud.species_selected.emit(oak_i)
	_check("species switch back: oak simulated", sim.get_species() == oak_i and sim.get_leaf_lobes() > 0)
	_advance_days_direct(12.0 * 365.0 + 102.0)
	var oak_fl: ArrayMesh = sim.build_flower_mesh()
	_check("oak: flower mesh empty", oak_fl.get_surface_count() == 0 or (oak_fl.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == 0)
	_check("oak bark look restored", bark_mat.roughness > 0.9 and bark_mat.albedo_texture == _oak_bark[0])

	# 12. Mechanics panel (« Mécanique », key M): static wind load, safety factors, critical speeds, tinted wood.
	_check("Beaufort scale (gust label)", MechPanel.beaufort(0.2) == 0 and MechPanel.beaufort(10.0) == 5
		and MechPanel.beaufort(32.7) == 12 and MechPanel.beaufort(20.8) == 9)
	_check("mechanics panel closed by default", not mech_panel.visible and wood_mi.visible)
	_press_key(KEY_M)
	await get_tree().process_frame
	await get_tree().process_frame
	var md: Dictionary = mech_panel.values
	_check("key M: mechanics panel open with values", mech_panel.visible and hud.mech_button.button_pressed
		and md.has("min_safety") and md.has("critical_uproot") and float(md["mass_kg"]) > 1.0,
		"mass %.0f kg" % float(md.get("mass_kg", 0.0)))
	_mech_mesh_age = MECH_MESH_INTERVAL
	_update_mech_overlay(0.0)
	_check("mechanics: wood drawn coloured by safety", mech_mi.visible and not wood_mi.visible and mech_mi.mesh != null
		and mech_mi.mesh.get_surface_count() == 1)
	var seg_sf: PackedFloat32Array = sim.get_mechanics_safety(mech_panel.wind)
	var sf_ok: bool = seg_sf.size() > 10
	for v: float in seg_sf:
		sf_ok = sf_ok and v > 0.0
	_check("mechanics: a positive safety factor per shoot segment", sf_ok, "%d segments" % seg_sf.size())
	mech_panel.set_wind(0.0)
	mech_panel.refresh()
	var calm: float = float(mech_panel.values["min_safety"])
	var calm_drag: float = float(mech_panel.values["drag_kn"])
	mech_panel.slider.value = 45.0  # same path as a drag of the slider
	mech_panel.refresh()
	var gale: float = float(mech_panel.values["min_safety"])
	_check("mechanics: more wind, less safety; no drag in calm air", gale < calm and calm_drag == 0.0
		and float(mech_panel.values["drag_kn"]) > 0.0, "calm %.2f, 45 m/s %.2f" % [calm, gale])
	var crit: Array = [float(md["critical_stem"]), float(md["critical_limb"]), float(md["critical_uproot"])]
	var first: float = float(mech_panel.values["first_speed"])
	var lowest: float = 1e9
	for c: float in crit:
		if c >= 0.0:
			lowest = minf(lowest, c)
	_check("mechanics: first failure = lowest critical speed", first < 0.0 or is_equal_approx(first, lowest), "%s / %.1f" % [str(crit), first])
	var rects: Array[Rect2] = hud.side_panel_rects()
	var overlap: bool = false
	for i: int in rects.size():
		for j: int in range(i + 1, rects.size()):
			overlap = overlap or rects[i].grow(-1.0).intersects(rects[j].grow(-1.0))
	_check("mechanics panel docked in the side column without overlap", not overlap, str(rects))
	mech_panel.tint_check.button_pressed = false
	_update_mech_overlay(0.0)
	_check("mechanics: tint off shows the bark", wood_mi.visible and not mech_mi.visible)
	mech_panel.tint_check.button_pressed = true
	_press_key(KEY_M)
	await get_tree().process_frame
	_update_mech_overlay(0.0)
	_check("key M again: panel closed, bark back", not mech_panel.visible and wood_mi.visible and not mech_mi.visible)

	# 13. Wind (dendro_core::wind): today's wind in the HUD, sway uniforms, storm on demand, history, debris, uprooting.
	var wt: Vector3 = sim.get_wind_today()
	_check("wind of the day: mean and gust, gust >= mean", wt.y >= wt.x and wt.x >= 0.0 and hud._wind.text.begins_with("Vent"), str(wt))
	_update_wind(0.1)
	var wa: Vector4 = WindSway.last_a
	var wb: Vector4 = WindSway.last_b
	_check("sway: uniforms set (direction, tree height), natural frequency known", absf(Vector2(wa.x, wa.y).length() - 1.0) < 1e-3
		and wb.y > 1.0 and float(_sway.get("freq_hz", 0.0)) > 0.05, "%s %s %s" % [wa, wb, _sway])
	_check("sway: wood, wound and overlay materials share the shader sway", wood_mi.material_override is ShaderMaterial
		and prune_tool.wound_mi.material_override is ShaderMaterial and mech_mi.material_override is ShaderMaterial)
	# A sapling bends in a storm (play test 2026-12-09: a 3.5-year oak stood still; nothing under 2.5 cm bent).
	sim.set_species(sim.find_species("quercus_robur"))
	_apply_seed(133)
	_advance_days_direct(3.0 * 365.0 + 175.0)
	_sway = {}
	_storm_show = 40.0
	_update_wind(5.0)
	_check("sway: a 3.5-year oak bends several centimetres in a 40 m/s gust", float(_sway.get("freq_hz", 0.0)) > 0.05 and WindSway.last_a.z > 0.05,
		"f0 %.2f Hz, bend %.3f m, h %.2f m" % [float(_sway.get("freq_hz", 0.0)), WindSway.last_a.z, sim.get_height_m()])
	_storm_show = 0.0
	# A known tree for the storm: an 80-year oak in winter (seed 7).
	sim.set_species(sim.find_species("quercus_robur"))
	_apply_seed(7)
	_advance_days_direct(80.0 * 365.0 + 20.0)
	_check("daily wind: no damage without a storm (80 years)", sim.get_wind_history().is_empty(), "%d entries" % sim.get_wind_history().size())
	var h_standing: float = sim.get_height_m()
	_rebuild_meshes(true)
	await get_tree().process_frame
	var n_hist: int = sim.get_wind_history().size()
	_press_key(KEY_M)
	await get_tree().process_frame
	mech_panel.storm_slider.value = 60.0
	var hits: int = mech_panel.blow_storm()
	for i: int in 3:
		await get_tree().process_frame
	var hist: Array = sim.get_wind_history()
	_check("storm 60 m/s: something breaks, logged in the history", hits > 0 and hist.size() == n_hist + hits
		and bool((hist[hist.size() - 1] as Dictionary)["storm"]), "%d entries" % hits)
	_check("storm: listed in the panel", mech_panel._hist.text.contains("tempête"), mech_panel._hist.text)
	var falling: bool = false
	for d: Dictionary in _debris:
		falling = falling or (d["node"] as Node3D).is_inside_tree()
	var down: bool = sim.get_uprooted().x >= 0.0
	_check("storm: broken wood falls (debris) or the tree is down", falling or down, "debris %d, uprooted %s" % [_debris.size(), down])
	if not down:
		for i: int in 6:
			if sim.get_uprooted().x >= 0.0:
				break
			mech_panel.blow_storm()
	await get_tree().process_frame
	_update_wind(0.0)
	if sim.get_uprooted().x >= 0.0:
		_check("uprooted: tree lying down (core geometry), root plate shown, HUD says so", _fallen and sim.get_height_m() < 0.7 * h_standing
			and _root_plate != null and _root_plate.visible and hud._fallen_lbl.visible, "height %.1f m (standing %.1f m)" % [sim.get_height_m(), h_standing])
		mech_panel.refresh()
		_check("uprooted: the mechanics panel shows a state, no safety factor", mech_panel._summary.text.begins_with("Arbre déraciné")
			and (mech_panel._rows["safety"] as Label).text == "—", mech_panel._summary.text)
	var log_n: int = sim.get_prune_journal().size()
	var breaks: int = 0
	for e: Dictionary in sim.get_wind_history():
		breaks += 1 if int(e["kind"]) != 3 else 0
	_check("storm breaks enter the cut journal as torn wounds (uprooting: none)", log_n >= breaks and (breaks == 0) == (log_n == 0),
		"%d breaks, %d journal entries" % [breaks, log_n])
	_press_key(KEY_M)
	await get_tree().process_frame

	await TimeSelftest.run(self, _check)  # free mode: curseur du temps, suite abandonnée, côte à côte
	await DesignSelftest.run(self, _check)  # free mode: Conception, Comparer, Savoir panels
	await UiSelftest.run(self, _check)  # shell screens: title, setup, plates, options, pause, settings, HUD fit

	print("[selftest] %s (%d failure%s)" % ["ALL PASSED" if _failures == 0 else "FAILED", _failures, "" if _failures == 1 else "s"])
	get_tree().quit(0 if _failures == 0 else 1)


# ---------------------------------------------------------------------------------------------
# Mode incrustation (récit, §7.4) : un arbre sauvegardé rendu une fois dans un SubViewport par tree_insert.gd.
# Aucun HUD, aucun sol, aucune accroche DENDRO_*, aucun réglage de fenêtre, Game.pending intact.
# ---------------------------------------------------------------------------------------------

## Prêt quand l'arbre est rechargé et ses maillages construits (tree_insert.gd attend ce drapeau).
var insert_ready: bool = false


func _ready_insert() -> void:
	set_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	var err: String = sim.begin_load(String(insert_cfg.get("path", "")))
	if err != "":
		push_warning("[recit] incrustation : %s" % err)
		return
	# Le rejeu tourne sur le fil de la liaison : on attend image par image, la scène peinte reste vivante.
	while sim.is_loading():
		sim.load_poll()
		await get_tree().process_frame
	sim.load_poll()
	env = Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(insert_cfg.get("sun_color", "#f1ead6")).darkened(0.25)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.light_color = Color(insert_cfg.get("sun_color", "#f1ead6"))
	sun.light_energy = 1.0
	sun.shadow_enabled = false
	sun.rotation_degrees = Vector3(-float(insert_cfg.get("sun_h", 20.0)), float(insert_cfg.get("sun_az", 135.0)), 0.0)
	add_child(sun)
	_build_tree_nodes()
	_apply_species_look()
	root_mi.visible = false
	fine_root_mi.visible = false
	flux.visible = false
	leaf_fall.emitting = false
	_rebuild_meshes(true)
	_update_fallen()
	if _root_plate != null:
		_root_plate.visible = _fallen
	# Feuillage du jour sauvegardé ; écorce selon le diamètre.
	var age_t: float = smoothstep(8.0, 90.0, sim.get_trunk_diameter_cm())
	bark_mat.albedo_color = Color(0.78, 0.74, 0.70).lerp(Color(0.52, 0.48, 0.44), age_t)
	WindSway.sync_bark(bark_shader, bark_mat)
	var aabb: AABB = AABB()
	for mi: MeshInstance3D in [wood_mi, leaf_mi]:
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var b: AABB = mi.transform * mi.mesh.get_aabb()
			aabb = b if aabb.size == Vector3.ZERO else aabb.merge(b)
	if _fallen:
		aabb = aabb.merge(AABB(Vector3(-1, -0.5, -1), Vector3(2, 2, 2)))
	if aabb.size == Vector3.ZERO:
		aabb = AABB(Vector3(-1, 0, -1), Vector3(2, 2, 2))
	var c3: Camera3D = Camera3D.new()
	c3.fov = 30.0
	var yaw: float = deg_to_rad(float(insert_cfg.get("yaw_deg", 205.0)))
	var pitch: float = deg_to_rad(float(insert_cfg.get("pitch_deg", 4.0)))
	var centre: Vector3 = aabb.get_center()
	var radius: float = maxf(aabb.size.length() * 0.5, 0.5)
	var dist: float = radius / tan(deg_to_rad(c3.fov * 0.5)) * 0.82
	var dir: Vector3 = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	add_child(c3)
	c3.look_at_from_position(centre + dir * dist, centre, Vector3.UP)
	c3.current = true
	# Pied de l'arbre (collet) projeté : tree_insert.gd le pose sur la ligne de sol du tableau.
	set_meta("collar_px", c3.unproject_position(Vector3.ZERO))
	insert_ready = true
