class_name Music
extends AudioStreamPlayer
## Musique de fond : un AudioStreamPlayer qui joue un Ogg ou un MP3 en boucle, avec un fondu d'entrée.
## Bus « Musique » s'il existe dans la disposition des bus, sinon « Master ».
## Rien ne joue dans les passes automatiques (Game.is_automation()) ni en mode headless.
##
## Usage : Music.play_on(self, Music.MENU)
## Le lecteur est un enfant de l'appelant et meurt avec lui. Si le même morceau joue déjà, play_on ne le relance pas :
## il le déplace sous le nouvel appelant (sortir de l'arbre met la lecture en pause, y revenir la reprend au même
## point). C'est ainsi que la musique du menu, lancée par l'ouverture (IntroScreen), continue sur l'écran titre.

const MENU: String = "res://audio/musique/menu.ogg"
## Volume des ambiances des planches : plus discret que le thème du menu (on joue en l'écoutant).
const AMBIANCE_DB: float = -13.0
const BUS: String = "Musique"
## Volume final (dB) une fois le fondu terminé : discret, sous les bruitages.
const VOLUME_DB: float = -8.0
const SILENT_DB: float = -60.0
## Départ du fondu d'entrée : bas mais déjà audible, pour que la musique se fasse entendre juste avant que le titre
## paraisse dans l'ouverture (il monte à partir de 1,1 s), au lieu de passer d'abord des secondes dans l'inaudible.
const START_DB: float = -28.0

## Groupe du lecteur en cours (un seul à la fois).
const GROUP: StringName = &"music"

var path: String = ""
var _fade_in: float = 2.0
var _target_db: float = VOLUME_DB
var _tween: Tween


## Lance `path` en boucle sous `parent` (fondu de `fade` secondes jusqu'à `volume_db`) ; ou, si ce morceau joue déjà,
## le déplace sous `parent` sans l'interrompre. Un autre morceau en cours s'efface pendant ce temps (fondu enchaîné).
## Renvoie null (et ne joue rien) en automatique, en headless, ou si le fichier manque.
static func play_on(parent: Node, path: String, fade: float = 2.0, volume_db: float = VOLUME_DB) -> Music:
	if Game.is_automation() or DisplayServer.get_name() == "headless":
		return null
	var current: Music = parent.get_tree().get_first_node_in_group(GROUP) as Music
	if current != null and current.path == path and not current.is_queued_for_deletion():
		if current.get_parent() != parent:
			current.reparent.call_deferred(parent)
		return current
	if not ResourceLoader.exists(path):
		push_warning("[musique] fichier absent : %s" % path)
		return null
	var stream: AudioStream = load(path)
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	var crossfade: bool = current != null and current.is_inside_tree() and current.playing
	if current != null:
		current.remove_from_group(GROUP)
		if crossfade:
			# Fondu enchaîné : l'ancien morceau s'efface pendant que le nouveau monte, puis disparaît.
			current.fade_to(SILENT_DB, fade, Tween.EASE_IN)
			current._tween.tween_callback(current.queue_free)
		else:
			current.queue_free()
	var m: Music = Music.new()
	m.name = "Music"
	m.path = path
	m.stream = stream
	m.bus = BUS if AudioServer.get_bus_index(BUS) >= 0 else &"Master"
	m.volume_db = SILENT_DB if crossfade else START_DB
	m._fade_in = fade
	m._target_db = volume_db
	m.add_to_group(GROUP)
	# Différé : l'appelant peut être en train de construire ses enfants (appel depuis un _ready).
	parent.add_child.call_deferred(m)
	return m


func _ready() -> void:
	if playing:
		return  # simple changement de parent : la lecture continue
	play()
	# Depuis START_DB, le fondu monte d'abord vite puis ralentit en approchant du volume final : bien audible juste
	# avant que le titre de l'ouverture paraisse (~0,9 s : -15 dB), posé dès ~2 s, avant le relais de l'écran titre.
	fade_to(_target_db, _fade_in, Tween.EASE_OUT)


## Fondu du volume vers `db` en `seconds` secondes (`ease` : forme de la courbe, en dB).
func fade_to(db: float, seconds: float, ease: Tween.EaseType = Tween.EASE_IN_OUT) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "volume_db", db, maxf(seconds, 0.01)).set_trans(Tween.TRANS_SINE).set_ease(ease)


## Fondu de sortie puis arrêt (le nœud reste, prêt à rejouer).
func fade_out(seconds: float = 1.5) -> void:
	fade_to(SILENT_DB, seconds)
	_tween.tween_callback(stop)
