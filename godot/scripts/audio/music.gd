class_name Music
extends AudioStreamPlayer
## Musique de fond : un AudioStreamPlayer qui joue un Ogg ou un MP3 en boucle, avec un fondu d'entrée.
## Bus « Musique » s'il existe dans la disposition des bus, sinon « Master ».
## Rien ne joue dans les passes automatiques (Game.is_automation()) ni en mode headless.
##
## Usage : Music.play_on(self, Music.MENU)  — le lecteur vit et meurt avec son parent.

const MENU: String = "res://audio/musique/menu.ogg"
const BUS: String = "Musique"
## Volume final (dB) une fois le fondu terminé : discret, sous les bruitages.
const VOLUME_DB: float = -8.0
const SILENT_DB: float = -60.0

var _tween: Tween


## Crée le lecteur sous `parent` et lance `path` en boucle avec un fondu de `fade` secondes. En dB, le fondu traverse
## vite la zone inaudible puis ralentit en approchant du volume final : le morceau émerge au lieu de surgir.
## Renvoie null (et ne joue rien) en automatique, en headless, ou si le fichier manque.
static func play_on(parent: Node, path: String, fade: float = 6.0) -> Music:
	if Game.is_automation() or DisplayServer.get_name() == "headless":
		return null
	if not ResourceLoader.exists(path):
		push_warning("[musique] fichier absent : %s" % path)
		return null
	var stream: AudioStream = load(path)
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	var m: Music = Music.new()
	m.name = "Music"
	m.stream = stream
	m.bus = BUS if AudioServer.get_bus_index(BUS) >= 0 else &"Master"
	m.volume_db = SILENT_DB
	parent.add_child(m)
	m.play()
	m.fade_to(VOLUME_DB, fade, Tween.EASE_OUT)
	return m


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
