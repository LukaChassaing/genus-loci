class_name Sfx
extends AudioStreamPlayer
## Bruitages ponctuels : un son joué une fois puis libéré. `play_one_of` tire une variante au hasard dans une liste
## (jamais deux fois de suite la même), avec un léger écart de hauteur pour que la répétition ne s'entende pas.
## Bus « Bruitages » s'il existe, sinon « Master ». Rien en automatique ni en headless.

const BUS: String = "Bruitages"
## Le passage d'une planche à l'autre : une page qui se tourne (audio/outils/synth_page.py), huit variantes.
const PAGES: Array[String] = [
	"res://audio/bruitages/page_01.ogg", "res://audio/bruitages/page_02.ogg", "res://audio/bruitages/page_03.ogg",
	"res://audio/bruitages/page_04.ogg", "res://audio/bruitages/page_05.ogg", "res://audio/bruitages/page_06.ogg",
	"res://audio/bruitages/page_07.ogg", "res://audio/bruitages/page_08.ogg",
]
const PAGE_DB: float = -4.0
## Un objectif coché au carnet : une plume qui trace une coche (audio/outils/synth_plume.py), quatre variantes.
const PLUME: Array[String] = [
	"res://audio/bruitages/plume_01.ogg", "res://audio/bruitages/plume_02.ogg", "res://audio/bruitages/plume_03.ogg",
	"res://audio/bruitages/plume_04.ogg",
]
const PLUME_DB: float = -3.0

## Les gestes, les cartes et les petits motifs musicaux (audio/outils/synth_bruitages.py, compose_jingles.py) :
## nom → [nombre de variantes (0 : un seul fichier, joué sans écart de hauteur), volume en dB].
const CUES: Dictionary = {
	"eventail": [4, -8.0], "carte": [4, -5.0], "arroser": [3, -7.0], "tailler": [4, -6.0], "semer": [3, -4.0],
	"recolter": [3, -6.0], "pailler": [3, -7.0], "arracher": [3, -5.0], "tampon": [3, -5.0], "pieces": [3, -8.0],
	"clic": [4, -14.0], "carte_tiree": [0, -6.0], "medaille": [0, -4.0], "deuxieme": [0, -5.0], "objectif": [0, -6.0],
	"trait": [0, -6.0], "labo": [0, -4.0], "semaine": [0, -9.0],
	"genome_perle": [0, -9.0], "genome_charge": [0, -4.0], "genome_eclat": [0, -2.0], "genome_pousse": [0, -6.0],
}

static var _last: Dictionary = {}


## Joue le son `name` de CUES (une variante au hasard) sous `parent`. Renvoie le lecteur, ou null.
static func cue(parent: Node, name: String) -> Sfx:
	if not CUES.has(name):
		return null
	var n: int = int(CUES[name][0])
	var paths: Array[String] = []
	if n == 0:
		paths.append("res://audio/bruitages/%s.ogg" % name)
	else:
		for k: int in n:
			paths.append("res://audio/bruitages/%s_%02d.ogg" % [name, k + 1])
	return play_one_of(parent, paths, float(CUES[name][1]), 0.05 if n > 0 else 0.0)


## Joue une variante de `paths` sous `parent` (volume `db`, hauteur ± `pitch_spread`). Renvoie le lecteur, ou null.
static func play_one_of(parent: Node, paths: Array[String], db: float = 0.0, pitch_spread: float = 0.05) -> Sfx:
	if Game.is_automation() or DisplayServer.get_name() == "headless" or paths.is_empty():
		return null
	var key: String = paths[0]
	var k: int = randi() % paths.size()
	if paths.size() > 1 and k == int(_last.get(key, -1)):
		k = (k + 1 + randi() % (paths.size() - 1)) % paths.size()
	_last[key] = k
	if not ResourceLoader.exists(paths[k]):
		push_warning("[bruitage] fichier absent : %s" % paths[k])
		return null
	var p: Sfx = Sfx.new()
	p.stream = load(paths[k])
	p.volume_db = db
	p.pitch_scale = 1.0 + randf_range(-pitch_spread, pitch_spread)
	p.bus = BUS if AudioServer.get_bus_index(BUS) >= 0 else &"Master"
	p.finished.connect(p.queue_free)
	parent.add_child(p)
	p.play()
	return p
