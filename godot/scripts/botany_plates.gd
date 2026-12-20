class_name BotanyPlates
extends Node
## Planches botaniques de référence de l'écran Botanique, une par espèce : un exemplaire poussé par le moteur (graine
## fixe, jusqu'au 19 juillet de sa 20e année ; une plante de planche de potager, de sa première année), dessiné par
## PlantPlate. Deux produits, faits à la demande, un à la fois, une année de croissance par image (l'écran ne fige
## pas) et gardés pour la session :
## - l'exemplaire lui-même (`sample`), pour la fiche : la planche vivante à pleine taille ;
## - la miniature (`thumb`), une image de la planche, pour les cases de la clé.
## Rien n'est propre à une espèce : tout vient du moteur et du registre.

signal sample_ready(id: String)
signal thumb_ready(id: String, tex: Texture2D)

const SEED: int = 7
const YEARS: int = 20
const DOY: int = 200
const THUMB_PX: Vector2i = Vector2i(528, 297)   # miniature dédiée (PlantPlate.thumb), 3 fois la case de la clé
const KEEP_SAMPLES: int = 24                    # exemplaires gardés en mémoire (les plus récents)

var sim: TreeSim                    # celui du jardin : registre des espèces
var active: bool = true             # false : la file attend (écran fermé)
var _samples: Dictionary = {}       # id -> TreeSim poussé
var _order: Array = []              # ids des exemplaires, du plus ancien au plus récent
var _thumbs: Dictionary = {}        # id -> Texture2D
var _queue: Array = []              # ids à faire, dans l'ordre
var _job: Dictionary = {}           # {id, sim, days, target}
var _rendering: bool = false
var _dates: Dictionary = {}         # id -> {bloom_doy, ripe_doy} relevés pendant la dernière année de croissance


func _init(s: TreeSim) -> void:
	sim = s


func has_sample(id: String) -> bool:
	return _samples.has(id)


func sample(id: String) -> TreeSim:
	return _samples.get(id)


func thumb(id: String) -> Texture2D:
	return _thumbs.get(id)


## Âge de l'exemplaire, en années (pour la légende de la planche).
func sample_age(id: String) -> float:
	var t: TreeSim = _samples.get(id)
	return t.get_age_years() if t != null else 0.0


## Demande la planche de `id` ; `urgent` la fait passer en tête (la fiche ouverte).
func request(id: String, urgent: bool = false) -> void:
	if id == "" or (_thumbs.has(id) and _samples.has(id)) or (not _job.is_empty() and String(_job["id"]) == id):
		return
	if _thumbs.has(id) and not urgent:
		return
	_queue.erase(id)
	if urgent:
		_queue.push_front(id)
	else:
		_queue.append(id)


## Progression de l'exemplaire en cours : [id, années poussées, années visées] ([] si rien ne pousse).
func progress() -> Array:
	if _job.is_empty():
		return []
	return [String(_job["id"]), float(_job["days"]) / 365.0, float(_job["target"]) / 365.0]


func _process(_dt: float) -> void:
	if not active or _rendering:
		return
	if _job.is_empty():
		_start_next()
		return
	var t: TreeSim = _job["sim"]
	var todo: int = int(_job["target"]) - int(_job["days"])
	if todo > 0:
		var n: int = mini(todo, 365)
		if todo > 365:
			t.advance_days(float(n))
		else:
			# Dernière année : par pas de 3 jours, on relève le jour de pleine floraison et le premier jour de fruits mûrs.
			var best: float = 0.0
			var k: int = 0
			while k < n:
				var step: int = mini(3, n - k)
				t.advance_days(float(step))
				k += step
				var fd: float = t.get_flower_density()
				if fd > best + 0.001:
					best = fd
					_job["bloom_doy"] = t.get_day_of_year()
				if int(_job.get("ripe_doy", 0)) == 0 and t.get_fruit_ripeness() >= 0.98 and t.get_fruit_density() > 0.0:
					_job["ripe_doy"] = t.get_day_of_year()
		_job["days"] = int(_job["days"]) + n
		return
	var id: String = String(_job["id"])
	_dates[id] = {"bloom_doy": int(_job.get("bloom_doy", 0)), "ripe_doy": int(_job.get("ripe_doy", 0))}
	_keep_sample(id, t)
	_job = {}
	sample_ready.emit(id)
	if not _thumbs.has(id):
		_render_thumb(id, t)


func _start_next() -> void:
	while not _queue.is_empty():
		var id: String = String(_queue.pop_front())
		if _samples.has(id):
			if not _thumbs.has(id):
				_render_thumb(id, _samples[id])
				return
			continue
		var idx: int = sim.find_species(id)
		if idx < 0:
			continue
		var t: TreeSim = TreeSim.new()
		t.set_soil(sim.get_soil())
		t.set_species(idx)
		t.reset(SEED)
		var years: int = 0 if t.is_bed() else YEARS
		_job = {"id": id, "sim": t, "days": 0, "target": years * 365 + DOY}
		return


func _keep_sample(id: String, t: TreeSim) -> void:
	_samples[id] = t
	_order.erase(id)
	_order.append(id)
	while _order.size() > KEEP_SAMPLES:
		_samples.erase(_order.pop_front())


## Dessine la planche dans une SubViewport et en garde l'image (pas en mode sans écran : rien n'est dessiné).
func _render_thumb(id: String, t: TreeSim) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_rendering = true
	var vp: SubViewport = SubViewport.new()
	vp.size = THUMB_PX
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var pp: PlantPlate = PlantPlate.new()
	pp.thumb = true
	pp.setup(t, info_for(id, t))
	pp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pp.size = Vector2(THUMB_PX)
	vp.add_child(pp)
	var frames: int = 0
	while pp.port_texture == null and frames < 40 and is_instance_valid(pp):
		await get_tree().process_frame
		frames += 1
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	vp.queue_free()
	_rendering = false
	if img == null or img.is_empty():
		return
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_thumbs[id] = tex
	thumb_ready.emit(id, tex)


## Légende de la planche : nom français, nom latin, âge de l'exemplaire, dates relevées ; planche de référence.
func info_for(id: String, t: TreeSim) -> Dictionary:
	var idx: int = sim.find_species(id)
	var d: Dictionary = {"nom": String(sim.get_species_common_names()[idx]) if idx >= 0 else id,
		"latin": String(sim.get_species_names()[idx]) if idx >= 0 else "",
		"age": t.get_age_years(), "parents": "graine de l'espèce, telle qu'en nature", "reference": true,
		"titre_ete": "En été", "jour": "au 19 juillet"}
	d.merge(_dates.get(id, {}))
	return d
