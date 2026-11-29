extends Node
## Autoload « Story » : le récit « Genus Loci : la Mémoire du bois » (docs/jeu/conception.md). Données (story/*.json),
## état de la partie (variables story.*, lignes de l'arbre et leurs relevés, objets, carnet, position), exécution des
## nœuds sans affichage (le lecteur de scène peinte, story_scene.gd, ne fait que montrer), routage vers les passages
## en 3D (main.gd) et retour, sauvegarde en fichier compagnon user://story/<partie>/etat.json.
##
## Accroches : DENDRO_STORY=<scene>[:noeud] ouvre une scène (partie neuve, L0 calculée) ;
## DENDRO_STORY_SHOT=/abs.png capture la scène puis quitte ; DENDRO_STORY_SELFTEST=1 auto-test du récit ;
## DENDRO_STORY_ART_DEBUG=1 affiche le nom des images absentes.

signal changed

const STORY_SCENE: String = "res://story.tscn"
const DATA_DIR: String = "res://story/"
const ROOT_DIR: String = "user://story"
const FORMAT_PARTIE: String = "genus-loci-partie"
## Les accroches de test et de capture jouent dans leur propre partie : jamais dans celle du joueur.
const HOOK_PARTIE: String = "accroche"

var canon: Dictionary = {}
var objets_def: Dictionary = {}
var personnages: Dictionary = {}
var bible: Dictionary = {}
var _scenes: Dictionary = {}
var _passages: Dictionary = {}

# --- état de la partie ---------------------------------------------------------------------------------
var partie: String = "partie"
var vars: Dictionary = {}        # story.* (sans le préfixe)
var objets: Array = []
var carnet: Array = []           # [{ligne, texte}]
var position: Dictionary = {"scene": "", "noeud": ""}
var lignes: Dictionary = {}      # id -> {parent, choix: {}, fichiers: {moment: chemin}, releve: {}}
var ligne_courante: String = "L0"
## Ligne dont la scène affichée lit le relevé (champ `ligne` de la scène : "L0" ou "courante").
var scene_ligne: String = "L0"
## Passage en cours (données du JSON) et ce qu'il rapporte, lus par passage_controller.gd et au retour.
var passage: Dictionary = {}
var retour: Dictionary = {}
var art_debug: bool = false
## Calcul en cours (L0 au prologue, traversée de C4) : TimelineRunner, et ce qu'il faut faire quand il finit.
var runner: TimelineRunner
var _runner_done: Callable


func _ready() -> void:
	art_debug = OS.get_environment("DENDRO_STORY_ART_DEBUG") == "1" or OS.is_debug_build() and OS.get_environment("DENDRO_STORY_ART_DEBUG") != "0"
	load_data()


func _process(_delta: float) -> void:
	if runner != null and not runner.done:
		runner.step(10.0)
		if runner.done and _runner_done.is_valid():
			var cb: Callable = _runner_done
			_runner_done = Callable()
			cb.call()


# =========================================================================================== données

func load_data() -> void:
	canon = _read_json(DATA_DIR + "canon.json")
	objets_def = _read_json(DATA_DIR + "objets.json").get("objets", {})
	personnages = _read_json(DATA_DIR + "personnages.json").get("personnages", {})
	bible = _read_json(DATA_DIR + "bible.json")
	_scenes.clear()
	_passages.clear()


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if v is Dictionary:
		return v
	push_error("[recit] JSON illisible : %s" % path)
	return {}


func scene_ids() -> PackedStringArray:
	return _list(DATA_DIR + "scenes")


func passage_ids() -> PackedStringArray:
	return _list(DATA_DIR + "passages")


static func _list(dir: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".json"):
			out.append(f.trim_suffix(".json"))
	out.sort()
	return out


func scene(id: String) -> Dictionary:
	if not _scenes.has(id):
		_scenes[id] = _read_json(DATA_DIR + "scenes/%s.json" % id)
	return _scenes[id]


func passage_data(id: String) -> Dictionary:
	if not _passages.has(id):
		_passages[id] = _read_json(DATA_DIR + "passages/%s.json" % id)
	return _passages[id]


# =========================================================================================== variables

func new_game(name: String = "partie") -> void:
	partie = name
	vars = {"confiance_perrine": 0, "versions_vecues": 0}
	objets = ["objet_tariere", "objet_loupe"]
	carnet = []
	position = {"scene": "p1_nuit", "noeud": ""}
	var l0: Dictionary = canon.get("L0", {})
	lignes = {"L0": {"parent": null, "choix": l0.duplicate(), "fichiers": {}, "releve": {}}}
	ligne_courante = "L0"
	scene_ligne = "L0"
	passage = {}
	retour = {}
	_wipe_dir()


func partie_dir() -> String:
	return ProjectSettings.globalize_path(ROOT_DIR).path_join(partie)


func _wipe_dir() -> void:
	var d: String = partie_dir()
	if DirAccess.dir_exists_absolute(d):
		for f: String in DirAccess.get_files_at(d):
			DirAccess.remove_absolute(d.path_join(f))
	DirAccess.make_dir_recursive_absolute(d)


## Valeur d'une variable « espace.cle » (null si absente).
func get_var(name: String) -> Variant:
	var dot: int = name.find(".")
	if dot < 0:
		return null
	var sp: String = name.substr(0, dot)
	var k: String = name.substr(dot + 1)
	match sp:
		"story":
			return vars.get(k)
		"ligne":
			return _ligne_var(ligne_courante, k)
		"rel":
			return (lignes.get(scene_ligne, {}).get("releve", {}) as Dictionary).get(k)
		"rel0":
			return (lignes.get("L0", {}).get("releve", {}) as Dictionary).get(k)
	return null


func _ligne_var(id: String, k: String) -> Variant:
	var l: Dictionary = lignes.get(id, {})
	var ch: Dictionary = l.get("choix", {})
	if ch.has(k):
		return ch[k]
	var lex: Dictionary = canon.get("lexique", {})
	match k:
		"essence_article":
			return (lex.get("essences", {}).get(String(ch.get("essence", "")), {}) as Dictionary).get("article")
		"essence_nom":
			return (lex.get("essences", {}).get(String(ch.get("essence", "")), {}) as Dictionary).get("nom")
		"site_texte":
			return lex.get("sites", {}).get(String(ch.get("site", "")))
		"est_L0":
			return id == "L0" or _same_as_l0(id)
	return null


func _same_as_l0(id: String) -> bool:
	var a: Dictionary = lignes.get(id, {}).get("choix", {})
	var b: Dictionary = lignes.get("L0", {}).get("choix", {})
	for k: String in ["essence", "site", "taille_1827"]:
		if str(a.get(k, "")) != str(b.get(k, "")):
			return false
	return true


func set_var(name: String, v: Variant) -> void:
	if name.begins_with("story."):
		vars[name.substr(6)] = v
	elif name.begins_with("ligne."):
		ligne_choix()[name.substr(6)] = v
	changed.emit()


func ligne_choix() -> Dictionary:
	if not lignes.has(ligne_courante):
		lignes[ligne_courante] = {"parent": "L0", "choix": {}, "fichiers": {}, "releve": {}}
	return lignes[ligne_courante]["choix"]


func releve(id: String) -> Dictionary:
	return lignes.get(id, {}).get("releve", {})


func has_item(id: String) -> bool:
	return id in objets


func cond(c: Variant) -> bool:
	return StoryCond.eval(c, get_var, has_item)


func text(t: String) -> String:
	return StoryText.expand(t, func(n: String) -> Array:
		var v: Variant = get_var(n)
		return [v != null, v])


func taken(scene_id: String, key: String) -> bool:
	return bool((vars.get("_pris", {}) as Dictionary).get("%s.%s" % [scene_id, key], false))


func mark_taken(scene_id: String, key: String) -> void:
	if not vars.has("_pris"):
		vars["_pris"] = {}
	vars["_pris"]["%s.%s" % [scene_id, key]] = true


func add_carnet(t: String) -> void:
	var e: Dictionary = {"ligne": ligne_courante, "texte": text(t)}
	for x: Dictionary in carnet:
		if x["texte"] == e["texte"]:
			return
	carnet.append(e)
	changed.emit()


# =========================================================================================== exécution

## Ce qu'un nœud donne à voir, sans affichage : répliques retenues (texte remplacé), choix visibles, suite.
func node_view(scene_id: String, node_id: String) -> Dictionary:
	var sc: Dictionary = scene(scene_id)
	var n: Dictionary = (sc.get("noeuds", {}) as Dictionary).get(node_id, {})
	var reps: Array = []
	for r: Dictionary in n.get("repliques", []):
		if cond(r.get("si")):
			reps.append({"qui": r.get("qui", "narration"), "expr": r.get("expr", ""), "texte": text(String(r.get("texte", ""))),
				"brut": String(r.get("texte", "")), "poetique": bool(r.get("poetique", false))})
	var ch: Array = []
	var arr: Array = n.get("choix", [])
	for i: int in arr.size():
		var c: Dictionary = arr[i]
		var key: String = "%s#%d" % [node_id, i]
		if bool(c.get("une_fois", false)) and taken(scene_id, key):
			continue
		var ok: bool = cond(c.get("si"))
		if ok:
			ch.append({"i": i, "texte": text(String(c.get("texte", ""))), "barre": false})
		elif c.has("indice") and cond(c.get("indice_si")):
			ch.append({"i": i, "texte": text(String(c.get("texte", ""))), "barre": true, "indice": text(String(c["indice"]))})
	var suite: Variant = n.get("suite")
	for pair: Variant in n.get("aiguillage", []):
		if cond((pair as Array)[0]):
			suite = (pair as Array)[1]
			break
	return {"repliques": reps, "choix": ch, "suite": suite, "effets": n.get("effets", []), "special": n.get("special", "")}


## Applique des effets. Rend la navigation demandée : {} ou {"scene": id, "noeud": n} / {"passage": id} / {"fin": true}
## / {"special": nom}.
func apply_effects(effects: Array) -> Dictionary:
	var nav: Dictionary = {}
	for e: Variant in effects:
		if not (e is Array) or (e as Array).is_empty():
			continue
		var a: Array = e
		match String(a[0]):
			"fixe":
				set_var(String(a[1]), a[2])
			"ajoute":
				set_var(String(a[1]), float(get_var(String(a[1])) if get_var(String(a[1])) != null else 0.0) + float(a[2]))
			"objet+":
				if not String(a[1]) in objets:
					objets.append(String(a[1]))
			"objet-":
				objets.erase(String(a[1]))
			"carnet":
				add_carnet(String(a[1]))
			"ligne":
				ligne_choix()[String(a[1])] = a[2]
			"nouvelle_ligne":
				new_line(String(a[1]))
			"passage":
				nav = {"passage": String(a[1])}
			"scene":
				nav = {"scene": String(a[1]), "noeud": String(a[2]) if a.size() > 2 else ""}
			"special":
				nav = {"special": String(a[1])}
			"fin":
				nav = {"fin": true}
			"audio":
				pass  # lot 7 : les fichiers audio n'existent pas encore
	changed.emit()
	return nav


func choose(scene_id: String, node_id: String, index: int) -> Dictionary:
	var n: Dictionary = (scene(scene_id).get("noeuds", {}) as Dictionary).get(node_id, {})
	var c: Dictionary = (n.get("choix", []) as Array)[index]
	if bool(c.get("une_fois", false)):
		mark_taken(scene_id, "%s#%d" % [node_id, index])
	var nav: Dictionary = apply_effects(c.get("effets", []))
	if nav.is_empty() and c.get("aller") != null:
		nav = {"noeud": String(c["aller"])}
	return nav


## Une nouvelle version de l'arbre (C1) : L1, L2… héritent de L0 pour ce qui n'est pas choisi.
func new_line(id: String) -> void:
	lignes[id] = {"parent": "L0", "choix": {}, "fichiers": {}, "releve": {}}
	ligne_courante = id
	vars["versions_vecues"] = int(vars.get("versions_vecues", 0)) + 1


func pi_visible(scene_id: String, pi: Dictionary) -> bool:
	if bool(pi.get("une_fois", false)) and taken(scene_id, "pi." + String(pi["id"])):
		return false
	return cond(pi.get("si"))


# =========================================================================================== lignes

## Calcule L0 sans affichage (pendant P1) : la veille et le lendemain de la tempête sont sauvegardés.
func compute_l0(sync: bool = false, done: Callable = Callable()) -> void:
	var r: TimelineRunner = TimelineRunner.new()
	r.start_fresh(canon, lignes["L0"]["choix"], partie_dir(), "L0", true)
	_run(r, sync, func() -> void:
		lignes["L0"]["releve"] = r.rel
		lignes["L0"]["fichiers"] = r.files
		if done.is_valid():
			done.call())


## C2 sans affichage : la ligne courante de la graine à février 1827 (relevé des jalons, sauvegarde « 1827 »).
func compute_to_1827(sync: bool = false, done: Callable = Callable()) -> void:
	var r: TimelineRunner = TimelineRunner.new()
	var day: int = int(canon["jalons"]["arret_1827"][0]) * 365 + int(canon["jalons"]["arret_1827"][1]) - 1
	r.start_fresh(canon, ligne_choix(), partie_dir(), ligne_courante, false, day)
	_run(r, sync, func() -> void:
		var l: Dictionary = lignes[ligne_courante]
		(l["releve"] as Dictionary).merge(r.rel, true)
		(l["fichiers"] as Dictionary).merge(r.files, true)
		if done.is_valid():
			done.call())


## C4 sans affichage : la traversée de 1827 à 2026 depuis l'arbre taillé (`path`), suite canonique de la coutume.
func compute_traversal(path: String, sync: bool = false, done: Callable = Callable()) -> void:
	var r: TimelineRunner = TimelineRunner.new()
	var custom: String = String(ligne_choix().get("taille_1827", "laisse"))
	r.start_from(canon, path, custom, partie_dir(), ligne_courante)
	_run(r, sync, func() -> void:
		var l: Dictionary = lignes[ligne_courante]
		(l["releve"] as Dictionary).merge(r.rel, true)
		(l["fichiers"] as Dictionary).merge(r.files, true)
		vars["plus_haut"] = float(r.rel.get("hauteur_m", 0.0)) > float(releve("L0").get("hauteur_m", 0.0))
		if done.is_valid():
			done.call())


func _run(r: TimelineRunner, sync: bool, done: Callable) -> void:
	if r.error != "":
		push_warning("[recit] calcul : %s" % r.error)
	if sync:
		r.run_all()
		done.call()
		return
	runner = r
	_runner_done = done


## Le geste de 1827 appliqué sans affichage (parcours scripté, auto-test) : charge « 1827 », coupe, sauvegarde « 1827_taille ».
func apply_gesture_headless(custom: String) -> String:
	var src: String = String(lignes[ligne_courante]["fichiers"].get("1827", ""))
	var sim: TreeSim = TreeSim.new()
	if sim.begin_load(src) != "":
		return ""
	while sim.is_loading():
		sim.load_poll()
		OS.delay_msec(1)
	sim.load_poll()
	var gest: Variant = canon.get("geste_1827", {}).get(custom, "")
	var specs: Array = gest if gest is Array else ([gest] if str(gest) != "" else [])
	for e: Dictionary in ScriptedOps.parse(specs):
		ScriptedOps.apply(sim, e, float(canon.get("G", 35.0)))
	return save_tree(sim, "1827_taille")


func save_tree(sim: TreeSim, moment: String) -> String:
	DirAccess.make_dir_recursive_absolute(partie_dir())
	var path: String = partie_dir().path_join("%s_%s.ron" % [ligne_courante, moment])
	var err: String = sim.save_to(path, "%s %s" % [ligne_courante, moment], int(Time.get_unix_time_from_system()))
	if err != "":
		push_warning("[recit] %s" % err)
		return ""
	lignes[ligne_courante]["fichiers"][moment] = path
	return path


# =========================================================================================== routage

## Ouvre une scène peinte (changement de scène Godot vers story.tscn).
func goto_scene(id: String, node: String = "") -> void:
	position = {"scene": id, "noeud": node}
	save_game()
	get_tree().paused = false
	get_tree().change_scene_to_file(STORY_SCENE)


## Vers un passage en 3D : la scène de simulation (main.tscn) avec la clé `story`.
func play_passage(id: String) -> void:
	passage = passage_data(id)
	retour = {}
	var dep: Dictionary = passage.get("depart", {})
	var cfg: Dictionary = {"story": passage}
	var line: String = "L0" if String(passage.get("ligne", "courante")) == "L0" else ligne_courante
	if dep.has("charger"):
		var path: String = String(lignes.get(line, {}).get("fichiers", {}).get(String(dep["charger"]), ""))
		cfg["load"] = path
	else:
		var probe: TreeSim = TreeSim.new()
		cfg["species"] = probe.find_species(String(get_var(String(dep.get("espece", "ligne.essence")))))
		cfg["soil"] = probe.find_soil(String(get_var(String(dep.get("sol", "ligne.site")))))
		cfg["seed"] = int(dep.get("graine", canon.get("graine", 1801)))
		cfg["years"] = 0
	save_game()
	Game.start_passage(cfg)


## Fin d'un passage (passage_controller.gd) : effets de sortie, puis la scène de sortie.
func end_passage(result: Dictionary = {}) -> void:
	retour = result
	if OS.get_environment("DENDRO_STORY_AUTO") == "1":
		apply_effects((passage.get("sortie", {}) as Dictionary).get("effets", []))
		print("[recit] passage %s terminé ; story = %s" % [passage.get("id", ""), JSON.stringify(vars)])
		get_tree().quit(0)
		return
	var s: Dictionary = passage.get("sortie", {})
	apply_effects(s.get("effets", []))
	var dest: String = String(result.get("scene", s.get("scene", "")))
	var node: String = String(result.get("noeud", s.get("noeud", "")))
	passage = {}
	goto_scene(dest, node)


## Fin de C2 (passage_controller.gd) : l'arbre de 1827 sauvegardé, relevé des jalons recalculé sans affichage (et
## vérifié : même hachage que la scène 3D), puis C3. Mort avant 1827 : la traversée est calculée sans taille, et C3
## (variante B) mène à C5.
func end_semer(sim: TreeSim) -> void:
	var stop: int = int(canon["jalons"]["arret_1827"][0]) * 365 + int(canon["jalons"]["arret_1827"][1]) - 1
	var live: String = sim.get_state_hash() if sim.get_days_elapsed() == stop else ""
	compute_to_1827(true)
	var rel: Dictionary = releve(ligne_courante)
	if live != "":
		print("[recit] C2 : hachage 1827 de la scène 3D %s, du calcul %s (%s)" % [live, rel.get("hash_1827", ""),
			"identique" if live == String(rel.get("hash_1827", "")) else "DIFFÉRENT"])
	if not bool(rel.get("vivant_1827", false)):
		ligne_choix()["taille_1827"] = "laisse"
		compute_traversal(apply_gesture_headless("laisse"), true)
	end_passage()


## C4, partie 2 : retour en 3D sur l'arbre de 2026 calculé, rejoué depuis la coupe.
func play_replay() -> void:
	if OS.get_environment("DENDRO_STORY_AUTO") == "1":
		print("[recit] C4 : traversée calculée, état %s, hachage %s" % [releve(ligne_courante).get("etat"), releve(ligne_courante).get("hash")])
	var p: Dictionary = passage.duplicate(true)
	p["phase"] = "rejeu"
	var cfg: Dictionary = {"story": p, "load": String(lignes[ligne_courante]["fichiers"].get("post_2026", ""))}
	passage = p
	save_game()
	Game.start_passage(cfg)


# =========================================================================================== sauvegarde

func save_game() -> String:
	var d: String = partie_dir()
	DirAccess.make_dir_recursive_absolute(d)
	var data: Dictionary = {"format": FORMAT_PARTIE, "version": 1, "position": position, "story": vars, "objets": objets,
		"carnet": carnet, "lignes": lignes, "ligne_courante": ligne_courante, "scene_ligne": scene_ligne,
		"moteur": String(releve("L0").get("hash", ""))}
	var tmp: String = d.path_join("etat.json.tmp")
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return "écriture impossible : %s" % tmp
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	var err: int = DirAccess.rename_absolute(tmp, d.path_join("etat.json"))
	return "" if err == OK else "renommage impossible (%d)" % err


func has_save(name: String = "partie") -> bool:
	return FileAccess.file_exists(ProjectSettings.globalize_path(ROOT_DIR).path_join(name).path_join("etat.json"))


func load_game(name: String = "partie") -> String:
	partie = name
	var data: Dictionary = _read_json(partie_dir().path_join("etat.json"))
	if String(data.get("format", "")) != FORMAT_PARTIE:
		return "pas une partie du récit"
	position = data.get("position", {"scene": "p1_nuit", "noeud": ""})
	vars = data.get("story", {})
	objets = data.get("objets", [])
	carnet = data.get("carnet", [])
	lignes = data.get("lignes", {})
	ligne_courante = String(data.get("ligne_courante", "L0"))
	scene_ligne = String(data.get("scene_ligne", "L0"))
	# JSON rend les nombres en float : les entiers du relevé et de story.* redeviennent des entiers.
	for k: String in ["confiance_perrine", "versions_vecues"]:
		if vars.has(k):
			vars[k] = int(vars[k])
	for f: String in _all_files():
		var info: Dictionary = TreeSim.read_save_info(f)
		if not bool(info.get("ok", false)):
			push_warning("[recit] sauvegarde de ligne illisible : %s" % f)
	return ""


func _all_files() -> Array:
	var out: Array = []
	for l: Dictionary in lignes.values():
		out.append_array((l.get("fichiers", {}) as Dictionary).values())
	return out


## Reprendre : la dernière scène. Le relevé de L0 est recalculé si le moteur a changé (le carnet le dit).
func resume() -> void:
	if load_game() != "":
		start_new()
		return
	# La fidélité d'abord (§9, décision 10) : L0 est recalculée (2 s environ) et comparée au relevé gardé.
	var expected: String = String(releve("L0").get("hash", ""))
	compute_l0(true)
	if String(releve("L0").get("hash", "")) != expected:
		add_carnet("Le moteur a changé depuis votre dernière visite : cette version de l'arbre a été recalculée.")
	goto_scene(String(position.get("scene", "p1_nuit")), String(position.get("noeud", "")))


func start_new() -> void:
	new_game()
	goto_scene("p1_nuit")


## Accroches d'environnement, appelées par l'écran titre avant le routage des autres accroches. Vrai si elles prennent la main.
func env_route() -> bool:
	if OS.get_environment("DENDRO_STORY_SELFTEST") == "1":
		get_tree().change_scene_to_file.call_deferred(STORY_SCENE)
		return true
	var pa: String = OS.get_environment("DENDRO_STORY_PASSAGE")
	if pa != "":
		# DENDRO_STORY_PASSAGE=p3_chablis|c2_semer|c4_tailler_traverser : le passage en 3D, joué seul par le
		# contrôleur (DENDRO_STORY_AUTO=1 : actions automatiques, vérifications imprimées, puis on quitte).
		new_game(HOOK_PARTIE)
		_prepare_for_hook("c3_talus_1827" if pa.begins_with("c4") else ("c1_talus_1801" if pa.begins_with("c2") else "p2_champ_matin"))
		if pa.begins_with("c2"):
			new_line("L1")
			ligne_choix()["essence"] = "quercus_robur"
			ligne_choix()["site"] = "brown_forest_soil"
			ligne_choix()["taille_1827"] = "etete"
		(func() -> void: play_passage(pa)).call_deferred()
		return true
	var s: String = OS.get_environment("DENDRO_STORY")
	if s == "":
		return false
	new_game(HOOK_PARTIE)
	var p: PackedStringArray = s.split(":")
	_prepare_for_hook(p[0])
	(func() -> void: goto_scene(p[0], p[1] if p.size() > 1 else "")).call_deferred()
	return true


## Une scène ouverte directement (captures) : L0 calculée, et une ligne L1 par défaut si la scène la lit.
func _prepare_for_hook(scene_id: String) -> void:
	compute_l0(true)
	var ln: String = OS.get_environment("DENDRO_STORY_LINE")  # « essence,site,taille » pour L1
	if scene_id.begins_with("c") and scene_id != "c0_carton" and scene_id != "c1_talus_1801":
		if OS.get_environment("DENDRO_STORY_PASSAGE").begins_with("c4"):
			scene_id = "c3_talus_1827"
		new_line("L1")
		var f: PackedStringArray = (ln if ln != "" else "quercus_robur,brown_forest_soil,etete").split(",")
		ligne_choix()["essence"] = f[0]
		ligne_choix()["site"] = f[1] if f.size() > 1 else "brown_forest_soil"
		ligne_choix()["taille_1827"] = f[2] if f.size() > 2 else "etete"
		compute_to_1827(true)
		if scene_id in ["c5_champ_soir", "c6_grange_nuit"]:
			var p: String = apply_gesture_headless(String(ligne_choix()["taille_1827"]))
			compute_traversal(p, true)
		vars["confiance_perrine"] = 3
	scene_ligne = "L0" if String(scene(scene_id).get("ligne", "L0")) == "L0" else ligne_courante
