extends Node
## Autoload "Game": settings (user://settings.cfg), the arboretum choice handed to the simulation scene,
## scene routing and optional painted backdrops (godot/art/*.png|jpg|webp, procedural fallback otherwise).

const SETTINGS_PATH: String = "user://settings.cfg"
const MAIN_SCENE: String = "res://main.tscn"
const TITLE_SCENE: String = "res://title.tscn"
const RESOLUTIONS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440)]
const UI_SCALES: Array[float] = [0.85, 1.0, 1.15, 1.3]
const AUTOMATION_VARS: Array[String] = ["DENDRO_SHOT", "DENDRO_SELFTEST", "DENDRO_BENCH", "DENDRO_YEARS", "DENDRO_SAVE", "DENDRO_LOAD"]
const SHELL_SCREENS: Array[String] = ["title", "story", "curios", "mes_plantes", "galerie", "plate0", "plate1", "options", "load", "load_confirm"]

## Émis quand un réglage change (panneau Options) : le Hud suit le mode Expert.
signal settings_changed

var settings: Dictionary = default_settings()
## Choice made on the setup screen, consumed once by main.gd. Empty = nothing chosen (env vars / defaults).
var pending: Dictionary = {}
## La partie de l'atelier en cours (AtelierState), gardée ici pour survivre à un passage en vue 3D.
var atelier: AtelierState = null
## Scène où revenir quand on quitte la vue 3D ouverte depuis une autre scène (l'atelier) ; "" : l'écran titre.
var back_to: String = ""
## Où rouvrir l'atelier au retour de la vue 3D d'une plante (AtelierScreen._open_3d) : planche, zone, choix.
var atelier_view: Dictionary = {}
var _art_cache: Dictionary = {}


static func default_settings() -> Dictionary:
	return {"fullscreen": false, "resolution": 0, "msaa": 4, "fxaa": true, "vsync": true, "ui_scale": 1.0, "expert": false,
		"vol_musique": 1.0, "vol_bruitages": 1.0, "voir": ""}


## Niveaux proposés pour la musique et les bruitages (part du volume plein, 0 = muet).
const VOLUME_STEPS: Array[float] = [0.0, 0.25, 0.5, 0.75, 1.0]


## Volume des bus « Musique » et « Bruitages » (default_bus_layout.tres) d'après les réglages.
func apply_audio() -> void:
	for pair: Array in [["Musique", "vol_musique"], ["Bruitages", "vol_bruitages"]]:
		var i: int = AudioServer.get_bus_index(String(pair[0]))
		if i < 0:
			continue
		var v: float = clampf(float(settings.get(String(pair[1]), 1.0)), 0.0, 1.0)
		AudioServer.set_bus_mute(i, v <= 0.0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))


func _ready() -> void:
	load_settings()
	apply_audio()
	if not is_automation() and OS.get_environment("DENDRO_STORY_SHOT") == "":
		apply_window()


## True when a debug / test hook wants the simulation scene straight away (title screen skipped) and the
## user's saved window settings must not alter the run.
static func is_automation() -> bool:
	for v: String in AUTOMATION_VARS:
		if OS.get_environment(v) != "":
			return true
	return false


## The DENDRO_SCREEN value if it names a shell screen (title, setup, plate0, plate1, options), else "".
static func shell_screen() -> String:
	var s: String = OS.get_environment("DENDRO_SCREEN")
	return s if s in SHELL_SCREENS else ""


# ------------------------------------------- settings ------------------------------------------

func load_settings(path: String = SETTINGS_PATH) -> void:
	settings = default_settings()
	var cf: ConfigFile = ConfigFile.new()
	if cf.load(path) != OK:
		return
	for k: String in settings.keys():
		if cf.has_section_key("display", k):
			var v: Variant = cf.get_value("display", k)
			if typeof(v) == typeof(settings[k]) or (k == "ui_scale" and (typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT)):
				settings[k] = v
	settings["resolution"] = clampi(int(settings["resolution"]), 0, RESOLUTIONS.size() - 1)
	settings["ui_scale"] = clampf(float(settings["ui_scale"]), 0.7, 1.5)
	if not int(settings["msaa"]) in [0, 2, 4]:
		settings["msaa"] = 4


func save_settings(path: String = SETTINGS_PATH) -> int:
	var cf: ConfigFile = ConfigFile.new()
	for k: String in settings.keys():
		cf.set_value("display", k, settings[k])
	return cf.save(path)


func msaa_mode() -> Viewport.MSAA:
	if is_automation():
		return Viewport.MSAA_4X  # hooks always run on the shipping defaults
	match int(settings["msaa"]):
		0:
			return Viewport.MSAA_DISABLED
		2:
			return Viewport.MSAA_2X
	return Viewport.MSAA_4X


func fxaa_mode() -> Viewport.ScreenSpaceAA:
	if is_automation():
		return Viewport.SCREEN_SPACE_AA_FXAA
	return Viewport.SCREEN_SPACE_AA_FXAA if bool(settings["fxaa"]) else Viewport.SCREEN_SPACE_AA_DISABLED


## Window mode, size, vsync, UI scale and anti-aliasing of the root viewport.
func apply_window() -> void:
	var win: Window = get_window()
	if DisplayServer.get_name() == "headless":
		return
	win.content_scale_factor = float(settings["ui_scale"])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(settings["vsync"]) else DisplayServer.VSYNC_DISABLED)
	if bool(settings["fullscreen"]):
		win.mode = Window.MODE_FULLSCREEN
	else:
		if win.mode == Window.MODE_FULLSCREEN:
			win.mode = Window.MODE_WINDOWED
		var res: Vector2i = RESOLUTIONS[int(settings["resolution"])]
		var screen: Vector2i = DisplayServer.screen_get_size()
		if res.x <= screen.x and res.y <= screen.y:
			win.size = res
			win.move_to_center()
	apply_aa(win)


func apply_aa(vp: Viewport) -> void:
	vp.msaa_3d = msaa_mode()
	vp.screen_space_aa = fxaa_mode()


# ------------------------------------------- routing -------------------------------------------

## Launches the simulation with an arboretum choice: species, soil, seed (-1 = random), start age in years.
## `vitrine` : départ du mode libre (main.gd) : un arbre déjà poussé s'ouvre en mai, en pause (Lecture : 1 an en 10 s).
## `extra` (« Ajouter une plante », MyPlantsScreen) : {breeding: {axe: z}, origin, parents: PackedStringArray,
## open_editor: bool (l'OGM : l'éditeur de génome s'ouvre dès l'arrivée)}.
func start_simulation(species: int, soil: int, seed_value: int, years: int, vitrine: bool = false, extra: Dictionary = {}) -> void:
	pending = {"species": species, "soil": soil, "seed": seed_value, "years": years}
	if vitrine:
		pending["vitrine"] = true
	pending.merge(extra)
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_SCENE)


## Opens a saved tree (absolute path of a .ron in user://saves/): the simulation scene regrows it by replay.
func load_save(path: String) -> void:
	pending = {"load": path}
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_SCENE)


## Passage en 3D du récit (Story.play_passage) : comme start_simulation ou load_save, plus la clé `story` (les
## données du passage) que main.gd confie à son PassageController. `cfg` : {species, soil, seed, years} ou {load}.
func start_passage(cfg: Dictionary) -> void:
	pending = cfg.duplicate()
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_SCENE)


## L'atelier des serres (docs/jeu/seed_master.md §6.10).
func go_atelier() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://atelier.tscn")


## Vue 3D d'une plante (une copie : rien n'y revient dans la partie), puis retour à `back` (Menu de la pause).
func open_plant_view(copy: TreeSim, back: String, region: String = "pres") -> void:
	pending = {"plante": copy, "region": region}
	back_to = back
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_SCENE)


## Le concours (tranche jouable, docs/jeu/seed_master.md §3).
func go_contest() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://concours.tscn")


## Retour aux scènes peintes du récit.
func go_story() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://story.tscn")


## Boots the simulation scene with no arboretum choice (env vars / defaults), used by the debug hooks.
func start_simulation_direct() -> void:
	get_tree().change_scene_to_file(MAIN_SCENE)


func take_pending()-> Dictionary:
	var p: Dictionary = pending
	pending = {}
	return p


func go_title() -> void:
	get_tree().paused = false
	if back_to != "":
		var b: String = back_to
		back_to = ""
		get_tree().change_scene_to_file(b)
		return
	get_tree().change_scene_to_file(TITLE_SCENE)


## Le mode libre, de la 3D à sa galerie (« Choisir une autre plante… » du menu ≡) : l'écran titre l'ouvre à
## l'arrivée (TitleScreen._ready lit `open_page`).
var open_page: String = ""


func go_gallery() -> void:
	open_page = "galerie"
	back_to = ""
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)


func quit_game() -> void:
	get_tree().quit()


# --------------------------------------------- art ---------------------------------------------

## Optional painted image `godot/art/<name>.(png|jpg|jpeg|webp)` (then `godot/art/recit/<name>.…`, the narrative's
## images), loaded at runtime without import.
## Returns null when absent (callers then use their procedural version).
func load_art(art_name: String) -> Texture2D:
	if _art_cache.has(art_name):
		return _art_cache[art_name]
	var tex: Texture2D = null
	for ext: String in ["png", "jpg", "jpeg", "webp"]:
		var path: String = ProjectSettings.globalize_path("res://art/%s.%s" % [art_name, ext])
		if not FileAccess.file_exists(path) and not art_name.contains("/"):
			path = ProjectSettings.globalize_path("res://art/recit/%s.%s" % [art_name, ext])  # images du récit
		if FileAccess.file_exists(path):
			var img: Image = Image.load_from_file(path)
			if img != null and not img.is_empty():
				img.generate_mipmaps()
				tex = ImageTexture.create_from_image(img)
				break
	_art_cache[art_name] = tex
	return tex
