class_name StorySelftest
extends Node
## Auto-test du récit, sans affichage (§8, lot 6) : DENDRO_STORY_SELFTEST=1 godot --headless --path godot.
## Linter des données, croisement avec la bible des images, fidélité (relevé de L0, classement, jetons remplacés),
## déterminisme (hachages), sauvegarde, parcours scriptés des embranchements principaux, coûts. Finit par
## « STORY ALL PASSED » (code 0) ou par la liste des échecs (code 1).
## DENDRO_STORY_AUTOPLAY="c1:gland,haut,appuyer;c3:etete" : ne joue que ce parcours.

const CODE_NODES: Dictionary = {
	"p4_grange_soir": ["compte", "annee_trouvee", "annee_fausse", "lieu"],
	"c6_grange_nuit": ["apres"],
}
const KNOWN_FORMATS: PackedStringArray = ["", "n0", "m1", "mm2", "ms0", "kmh0", "pct", "desc", "liste", "premiere_apres"]

var _fail: int = 0
var _pass: int = 0
var _missing_tokens: Array = []


func _ready() -> void:
	_run.call_deferred()


func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("PASS %s%s" % [name, (" — " + detail) if detail != "" else ""])
	else:
		_fail += 1
		print("FAIL %s%s" % [name, (" — " + detail) if detail != "" else ""])


func _run() -> void:
	Story.load_data()
	Story.partie = "selftest"
	var only: String = OS.get_environment("DENDRO_STORY_AUTOPLAY")
	if only == "":
		_lint()
		_assets()
	var t0: int = Time.get_ticks_msec()
	Story.new_game("selftest")
	Story.compute_l0(true)
	var l0_ms: int = Time.get_ticks_msec() - t0
	var rel0: Dictionary = Story.releve("L0")
	print("[recit] L0 calculée sans affichage en %d ms (225 ans, tempêtes, relevé)" % l0_ms)
	check("L0 : classée « deracine » en 2026 (lot 0)", rel0.get("etat") == "deracine", str(rel0.get("etat")))
	check("L0 : déracinée en 2026, pas en 1987", int(rel0.get("annee_deracinement", -1)) == 2026, str(rel0.get("annee_deracinement")))
	check("L0 : la rafale dépasse la vitesse critique de déracinement", float(rel0.get("crit_deracinement", 99.0)) < float(rel0.get("rafale_ms", 0.0)),
		"%.1f < %.1f" % [float(rel0.get("crit_deracinement", -1.0)), float(rel0.get("rafale_ms", 0.0))])
	check("L0 : la tête a été émondée (rel.recoupes > 0)", int(rel0.get("recoupes", 0)) > 0, str(rel0.get("recoupes")))
	check("L0 : 1976 est le cerne le plus étroit depuis 1970", int(rel0.get("annee_cerne_min_recent", 0)) == 1976, str(rel0.get("annee_cerne_min_recent")))
	check("L0 : 225 cernes", int(rel0.get("nb_cernes", 0)) == 225, str(rel0.get("nb_cernes")))
	if only == "":
		_determinism(rel0)
		_l0_tokens()
		_save_roundtrip()
		await _ui_smoke()
	var plays: Array = [only] if only != "" else [
		"c1:gland,haut,appuyer,rennes;c3:nom,etete",
		"c1:chataigne,lande,appuyer,rennes;c3:nom,elague",
		"c1:merisier,bas,regarder,vau;c3:regardez,laisse",
		"c1:gland,bas,appuyer,silence;c3:nom,libre",
		"c1:gland,haut,regarder,vau;c3:regardez,elague",
	]
	var hashes: Dictionary = {}
	for p: String in plays:
		var t1: int = Time.get_ticks_msec()
		var res: Dictionary = autoplay(p)
		check("parcours %s : jusqu'au carton de fin" % p, bool(res.get("fin", false)), str(res.get("trace", [])).substr(0, 300))
		check("parcours %s : aucun jeton manquant" % p, (res.get("manquants", []) as Array).is_empty(), str(res.get("manquants", [])))
		hashes[p] = res.get("hash", "")
		print("[recit] parcours %s : état %s, %d ms" % [p, res.get("etat", "?"), Time.get_ticks_msec() - t1])
	if only == "":
		check("mêmes gestes que L0, même arbre (hachage de L1 = hachage de L0)", hashes.get(plays[0], "") == String(rel0.get("hash", "")),
			"%s / %s" % [hashes.get(plays[0], ""), rel0.get("hash", "")])
		check("le refus de Perrine (confiance < 2) donne l'étêtage, donc L0", hashes.get(plays[4], "") == String(rel0.get("hash", "")))
	_wipe()
	print("%d passed, %d failed" % [_pass, _fail])
	if _fail == 0:
		print("STORY ALL PASSED")
	get_tree().quit(0 if _fail == 0 else 1)


func _wipe() -> void:
	var d: String = Story.partie_dir()
	for f: String in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d.path_join(f))
	DirAccess.remove_absolute(d)


# ============================================================================================ linter

func _lint() -> void:
	var problems: Array[String] = []
	var bible: Array = Story.bible.get("images", [])
	for id: String in Story.scene_ids():
		var sc: Dictionary = Story.scene(id)
		if sc.get("format") != "genus-loci-scene" or int(sc.get("version", 0)) != 1 or sc.get("id") != id:
			problems.append("%s : en-tête (format, version, id)" % id)
		var nodes: Dictionary = sc.get("noeuds", {})
		if not nodes.has(String(sc.get("entree", ""))):
			problems.append("%s : entrée absente" % id)
		if String(sc.get("fond", "")) != "" and not String(sc["fond"]) in bible:
			problems.append("%s : fond hors bible %s" % [id, sc["fond"]])
		if not String(sc.get("boite", "")) in bible:
			problems.append("%s : boîte hors bible" % id)
		var reach: Dictionary = {}
		var roots: Array = [String(sc.get("entree", ""))]
		roots.append_array(CODE_NODES.get(id, []))
		for p: Dictionary in sc.get("pi", []):
			problems.append_array(_lint_cond(id, "PI " + str(p.get("id")), p.get("si")))
			problems.append_array(_lint_effects(id, "PI", p.get("effets", [])))
			if p.get("aller") != null:
				roots.append(String(p["aller"]))
			if (p.get("zone", []) as Array).size() < 3:
				problems.append("%s : PI %s sans polygone" % [id, p.get("id")])
		for nid: String in nodes:
			var n: Dictionary = nodes[nid]
			if n.has("fond") and not String(n["fond"]) in bible:
				problems.append("%s/%s : fond hors bible" % [id, nid])
			for r: Dictionary in n.get("repliques", []):
				problems.append_array(_lint_cond(id, nid, r.get("si")))
				problems.append_array(_lint_text(id, nid, String(r.get("texte", ""))))
				var qui: String = String(r.get("qui", ""))
				if not qui in ["carnet", "narration", "lieu", "page"]:
					var art: String = "portrait_%s_%s" % [qui, r.get("expr", "")]
					if not art in bible:
						problems.append("%s/%s : portrait hors bible %s" % [id, nid, art])
				if qui == "lieu" and not bool(r.get("poetique", false)) and r.get("si") == null and StoryText.tokens(String(r.get("texte", ""))).is_empty():
					problems.append("%s/%s : réplique du Lieu sans jeton ni condition ni « poetique »" % [id, nid])
			for c: Dictionary in n.get("choix", []):
				problems.append_array(_lint_cond(id, nid, c.get("si")))
				problems.append_array(_lint_effects(id, nid, c.get("effets", [])))
				if c.get("aller") != null and not nodes.has(String(c["aller"])):
					problems.append("%s/%s : choix vers un nœud absent %s" % [id, nid, c["aller"]])
			problems.append_array(_lint_effects(id, nid, n.get("effets", [])))
			if n.get("suite") != null and not nodes.has(String(n["suite"])):
				problems.append("%s/%s : suite vers un nœud absent" % [id, nid])
			for pair: Variant in n.get("aiguillage", []):
				problems.append_array(_lint_cond(id, nid, (pair as Array)[0]))
				if not nodes.has(String((pair as Array)[1])):
					problems.append("%s/%s : aiguillage vers un nœud absent" % [id, nid])
		# Atteignabilité.
		while not roots.is_empty():
			var r0: String = roots.pop_back()
			if reach.has(r0) or not nodes.has(r0):
				continue
			reach[r0] = true
			var n: Dictionary = nodes[r0]
			if n.get("suite") != null:
				roots.append(String(n["suite"]))
			for c: Dictionary in n.get("choix", []):
				if c.get("aller") != null:
					roots.append(String(c["aller"]))
			for pair: Variant in n.get("aiguillage", []):
				roots.append(String((pair as Array)[1]))
		for nid: String in nodes:
			if not reach.has(nid):
				problems.append("%s : nœud orphelin %s" % [id, nid])
	for id: String in Story.passage_ids():
		var p: Dictionary = Story.passage_data(id)
		if p.get("format") != "genus-loci-passage" or p.get("id") != id:
			problems.append("passage %s : en-tête" % id)
		var s: Dictionary = p.get("sortie", {})
		if not Story.scene_ids().has(String(s.get("scene", ""))):
			problems.append("passage %s : scène de sortie absente" % id)
		for j: Dictionary in p.get("jalons", []):
			problems.append_array(_lint_text("passage " + id, "jalon", String(j.get("texte", ""))))
			problems.append_array(_lint_cond("passage " + id, "jalon", j.get("si")))
		for o: Dictionary in p.get("objectifs", []):
			problems.append_array(_lint_effects("passage " + id, "objectif", o.get("effets", [])))
	for p: String in problems:
		print("  linter : " + p)
	check("linter : aucune erreur dans les scènes et passages (%d scènes, %d passages)" % [Story.scene_ids().size(), Story.passage_ids().size()],
		problems.is_empty(), "%d problème(s)" % problems.size())


func _lint_cond(sc: String, where: String, c: Variant) -> Array[String]:
	var out: Array[String] = []
	var e: String = StoryCond.check(c)
	if e != "":
		out.append("%s/%s : condition %s (%s)" % [sc, where, str(c), e])
	for v: String in StoryCond.variables(c):
		if v.ends_with(".cause_libelle") or v.ends_with(".cause"):
			out.append("%s/%s : une condition lit le libellé de la cause (fidélité)" % [sc, where])
		if not v.split(".")[0] in StoryText.SPACES:
			out.append("%s/%s : variable d'espace inconnu %s" % [sc, where, v])
	return out


func _lint_text(sc: String, where: String, t: String) -> Array[String]:
	var out: Array[String] = []
	for tk: Array in StoryText.tokens(t):
		if not String(tk[0]) in StoryText.SPACES:
			out.append("%s/%s : jeton d'espace inconnu %s" % [sc, where, tk[0]])
		if not String(tk[2]) in KNOWN_FORMATS:
			out.append("%s/%s : formateur inconnu %s" % [sc, where, tk[2]])
	if t.contains("[à sourcer]") or t.contains("[à vérifier]"):
		out.append("%s/%s : marque de travail dans un texte livré" % [sc, where])
	return out


func _lint_effects(sc: String, where: String, effects: Array) -> Array[String]:
	var out: Array[String] = []
	var known: PackedStringArray = ["fixe", "ajoute", "objet+", "objet-", "carnet", "ligne", "passage", "scene", "audio", "fin", "special", "nouvelle_ligne"]
	for e: Variant in effects:
		var a: Array = e
		if a.is_empty() or not String(a[0]) in known:
			out.append("%s/%s : effet inconnu %s" % [sc, where, str(e)])
			continue
		match String(a[0]):
			"scene":
				if not Story.scene_ids().has(String(a[1])):
					out.append("%s/%s : scène absente %s" % [sc, where, a[1]])
			"passage":
				if not Story.passage_ids().has(String(a[1])):
					out.append("%s/%s : passage absent %s" % [sc, where, a[1]])
			"objet+", "objet-":
				if not Story.objets_def.has(String(a[1])):
					out.append("%s/%s : objet hors objets.json %s" % [sc, where, a[1]])
			"carnet":
				out.append_array(_lint_text(sc, where, String(a[1])))
	return out


# ============================================================================================ images

func _assets() -> void:
	var bible: Array = Story.bible.get("images", [])
	check("bible : 43 images", bible.size() == 43, str(bible.size()))
	var used: Dictionary = {}
	for id: String in Story.scene_ids():
		var sc: Dictionary = Story.scene(id)
		used[String(sc.get("fond", ""))] = true
		used[String(sc.get("boite", ""))] = true
		for nid: String in sc.get("noeuds", {}):
			var n: Dictionary = sc["noeuds"][nid]
			if n.has("fond"):
				used[String(n["fond"])] = true
			for r: Dictionary in n.get("repliques", []):
				used["portrait_%s_%s" % [r.get("qui"), r.get("expr", "")]] = true
	for o: String in Story.objets_def:
		used[o] = true
	var unused: Array = []
	for b: String in bible:
		# Les références de production ne s'affichent pas ; l'écran titre est celui du jeu entier.
		if not used.has(b) and not b.ends_with("_reference") and b != "ecran_titre":
			unused.append(b)
	check("bible : chaque image affichable est citée par les données", unused.is_empty(), str(unused))
	var missing: Array = []
	for b: String in bible:
		if Game.load_art(b) == null:
			missing.append(b)
	if missing.size() == bible.size():
		print("  images : aucune présente, le récit tourne sur ses replis")
	else:
		check("images : toutes les images de la bible se chargent (godot/art/recit/*.webp)", missing.is_empty(), str(missing))
	check("polices : au moins le repli système", StoryFonts.body() != null)
	print("  polices embarquées : %s" % str(StoryFonts.embedded()))


# ============================================================================================ fidélité

func _determinism(rel0: Dictionary) -> void:
	var path: String = String(Story.lignes["L0"]["fichiers"].get("post_2026", ""))
	var sim: TreeSim = TreeSim.new()
	var err: String = sim.begin_load(path)
	while sim.is_loading():
		sim.load_poll()
		OS.delay_msec(1)
	sim.load_poll()
	var info: Dictionary = sim.get_load_info()
	check("déterminisme : L0_post_2026.ron rechargé redonne le même hachage", err == "" and bool(info.get("match", false)) and sim.get_state_hash() == String(rel0.get("hash", "")),
		"%s %s %s" % [err, sim.get_state_hash(), rel0.get("hash", "")])
	# P3 : la veille rechargée, puis la tempête G, donne le lendemain (contrôle de cohérence du passage).
	var v: TreeSim = TreeSim.new()
	v.begin_load(String(Story.lignes["L0"]["fichiers"].get("veille_2026", "")))
	while v.is_loading():
		v.load_poll()
		OS.delay_msec(1)
	v.load_poll()
	v.storm(float(Story.canon.get("G", 35.0)))
	check("P3 : veille + storm(G) = hachage du lendemain", v.get_state_hash() == String(rel0.get("hash", "")), v.get_state_hash())


## Chaque jeton rel.* des scènes qui lisent L0 existe dans le relevé de L0.
func _l0_tokens() -> void:
	var missing: Array = []
	var rel0: Dictionary = Story.releve("L0")
	for id: String in ["p1_nuit", "p2_champ_matin", "p4_grange_soir", "p5_descente"]:
		var sc: Dictionary = Story.scene(id)
		for nid: String in sc.get("noeuds", {}):
			for r: Dictionary in sc["noeuds"][nid].get("repliques", []):
				for tk: Array in StoryText.tokens(String(r.get("texte", ""))):
					if tk[0] == "rel" and not rel0.has(String(tk[1])):
						missing.append("%s/%s : rel.%s" % [id, nid, tk[1]])
	check("fidélité : tous les jetons rel.* du prologue sont dans le relevé de L0", missing.is_empty(), str(missing))


func _save_roundtrip() -> void:
	Story.vars["confiance_perrine"] = 2
	Story.position = {"scene": "p2_champ_matin", "noeud": "hub_armand"}
	var err: String = Story.save_game()
	var before: String = JSON.stringify(Story.vars)
	Story.vars = {}
	var err2: String = Story.load_game("selftest")
	check("sauvegarde : aller-retour de etat.json (scène, nœud, variables)", err == "" and err2 == "" and Story.position.get("noeud") == "hub_armand"
		and JSON.stringify(Story.vars) == before and Story.vars.get("confiance_perrine") is int, "%s %s" % [err, err2])
	check("sauvegarde : le relevé de L0 survit au rechargement", Story.releve("L0").get("etat") == "deracine")


# ============================================================================================ interface

func _ui_smoke() -> void:
	Story.vars = {"confiance_perrine": 0}
	Story.position = {"scene": "p2_champ_matin", "noeud": ""}
	var sc: StoryScene = StoryScene.new()
	sc.set_meta("embedded", true)
	sc.size = Vector2(1280, 720)
	add_child(sc)
	await get_tree().process_frame
	check("interface : la scène P2 s'ouvre sur sa première réplique", sc.box.visible and sc._busy)
	for i: int in 12:
		sc._next_line()
		sc._next_line()
	await get_tree().process_frame
	check("interface : après l'ouverture, la main revient aux points d'intérêt", not sc._busy and sc.pois.pois.size() >= 5, str(sc.pois.pois.size()))
	var small: Array = []
	for c: Node in sc.find_children("*", "Label", true, false):
		var l: Label = c
		var fs: int = l.get_theme_font_size("font_size")
		if l.visible and l.text != "" and fs < UiStyle.FONT_MIN:
			small.append("%s (%d)" % [l.text, fs])
	check("interface : aucun texte sous %d px" % UiStyle.FONT_MIN, small.is_empty(), str(small))
	var ink: Color = UiStyle.PAPER_INK
	check("interface : encre sur papier, contraste AA", UiStyle.contrast(ink, Color(0.94, 0.91, 0.82)) >= 4.5 and UiStyle.contrast(ink, Color(0.92, 0.85, 0.68)) >= 4.5)
	sc.queue_free()


# ============================================================================================ parcours

## Joue la tranche sans affichage selon un script « c1:graine,lieu,geste,ouverture;c3:reponse,taille ».
## Rend {fin, etat, hash, manquants, trace}.
func autoplay(script: String) -> Dictionary:
	var opts: Dictionary = {}
	for part: String in script.split(";", false):
		var kv: PackedStringArray = part.split(":")
		opts[kv[0]] = kv[1].split(",") if kv.size() > 1 else PackedStringArray()
	var l0: Dictionary = Story.lignes["L0"].duplicate(true)
	Story.new_game("selftest")
	Story.lignes["L0"] = l0
	_missing_tokens = []
	var trace: Array = []
	var c1: PackedStringArray = opts.get("c1", PackedStringArray())
	var c3: PackedStringArray = opts.get("c3", PackedStringArray())
	var wish: Array = []
	wish.append_array(Array(c1))
	wish.append_array(Array(c3))
	var words: Dictionary = {"gland": "un gland", "chataigne": "une châtaigne", "merisier": "un noyau", "haut": "Le haut du talus",
		"bas": "Le bas, près", "lande": "La lande", "appuyer": "Appuyer", "regarder": "Regarder faire", "rennes": "Je viens de Rennes",
		"vau": "Je cherche", "silence": "Ne rien dire", "nom": "Je m'appelle", "regardez": "Regardez-le", "etete": "Étêtez",
		"elague": "Élaguez", "laisse": "N'y touchez", "libre": "Laissez-moi faire"}
	# Prologue : P2 → constat (P3) → cause → P4 → lecture → Lieu → P5 → C0 → C1.
	var scene: String = "p2_champ_matin"
	var node: String = "ouverture"
	var steps: int = 0
	var fin: bool = false
	var pis_done: Dictionary = {}
	while steps < 400 and not fin:
		steps += 1
		Story.scene_ligne = "L0" if String(Story.scene(scene).get("ligne", "L0")) == "L0" else Story.ligne_courante
		if node == "":
			# Plus de dialogue : un point d'intérêt, selon la scène.
			node = _next_pi(scene, pis_done)
			if node == "":
				trace.append("bloqué dans %s" % scene)
				break
			if node.begins_with("__scene__"):
				scene = node.trim_prefix("__scene__")
				node = String(Story.scene(scene).get("entree", ""))
				Story.mark_taken(scene, "_entree")
				pis_done = {}
			continue
		trace.append("%s/%s" % [scene, node])
		var v: Dictionary = Story.node_view(scene, node)
		for r: Dictionary in v["repliques"]:
			if String(r["texte"]).contains(StoryText.MISSING):
				_missing_tokens.append("%s/%s : %s" % [scene, node, r["texte"]])
		var nav: Dictionary = Story.apply_effects(v.get("effets", []))
		if OS.get_environment("DENDRO_STORY_DEBUG") == "1":
			print("  [debug] %s/%s -> %s (choix %d)" % [scene, node, nav, (v["choix"] as Array).size()])
		if nav.is_empty() and String(v.get("special", "")) != "":
			nav = {"special": String(v["special"])}
		if nav.is_empty() and not (v["choix"] as Array).is_empty():
			var ch: Array = v["choix"]
			var pick: int = _pick(ch, wish, words, scene)
			nav = Story.choose(scene, node, int(ch[pick]["i"]))
			if nav.is_empty():
				node = ""
				continue
		if nav.is_empty():
			node = String(v["suite"]) if v.get("suite") != null else ""
			continue
		if nav.has("noeud") and not nav.has("scene"):
			node = String(nav["noeud"])
		elif nav.has("scene"):
			scene = String(nav["scene"])
			node = String(nav.get("noeud", ""))
			if node == "":
				node = String(Story.scene(scene).get("entree", ""))
				Story.mark_taken(scene, "_entree")
			pis_done = {}
		elif nav.has("passage"):
			var back: Dictionary = _passage(String(nav["passage"]))
			scene = String(back["scene"])
			node = String(back.get("noeud", ""))
			if node == "":
				node = String(Story.scene(scene).get("entree", ""))
				Story.mark_taken(scene, "_entree")
			pis_done = {}
		elif nav.has("special"):
			match String(nav["special"]):
				"lecture_rondelle":
					node = "compte"
				"rondelle_trouver":
					node = "annee_trouvee"
				"rondelle_coeur":
					node = "lieu"
				"carnet_comparer":
					node = "apres"
				_:
					node = ""
		elif nav.has("fin"):
			fin = true
	var rel: Dictionary = Story.releve(Story.ligne_courante)
	return {"fin": fin, "etat": rel.get("etat", "?"), "hash": rel.get("hash", ""), "manquants": _missing_tokens, "trace": trace}


func _pick(ch: Array, wish: Array, words: Dictionary, scene: String) -> int:
	for w: Variant in wish:
		var key: String = String(words.get(String(w), String(w)))
		for i: int in ch.size():
			if String(ch[i]["texte"]).contains(key) and not bool(ch[i].get("barre", false)):
				# Une graine ou un lieu déjà pris : passer à la suite (« Choisir le lieu », « Semer »).
				if (key in ["un gland", "une châtaigne", "un noyau"] and Story.ligne_choix().has("essence")) \
						or (key.begins_with("Le haut") or key.begins_with("Le bas") or key.begins_with("La lande")) and Story.ligne_choix().has("site"):
					continue
				return i
	for pref: String in ["Semer", "Choisir le lieu", "Prendre la serpe", "Le regarder de près", "Il n'est pas tombé", "Poser la main", "Comparer", "Redescendre"]:
		for i: int in ch.size():
			if String(ch[i]["texte"]).contains(pref) and not bool(ch[i].get("barre", false)):
				return i
	for i: int in ch.size():
		var t: String = String(ch[i]["texte"])
		if not bool(ch[i].get("barre", false)) and not t.begins_with("Revenir") and not t.begins_with("Laisser") and not t.begins_with("Changer") and not t.begins_with("Montrer"):
			return i
	return 0


## Le PI suivant d'une scène, dans l'ordre du jeu (un seul passage par PI pour les scènes sans fin de dialogue).
func _next_pi(scene: String, done: Dictionary) -> String:
	var order: Dictionary = {
		"p2_champ_matin": ["galette", "ornieres", "arbre", "armand"],
		"p4_grange_soir": ["lampe", "rondelle"],
		"c1_talus_1801": ["perrine"],
		"c3_talus_1827": ["arbre", "decision", "partir"],
		"c5_champ_soir": ["armand", "arbre", "grange"],
	}
	for id: String in order.get(scene, []):
		for p: Dictionary in Story.scene(scene).get("pi", []):
			if String(p["id"]) == id and Story.pi_visible(scene, p):
				if int(done.get(id, 0)) >= 2:
					continue
				done[id] = int(done.get(id, 0)) + 1
				if bool(p.get("une_fois", false)):
					Story.mark_taken(scene, "pi." + id)
				var nav: Dictionary = Story.apply_effects(p.get("effets", []))
				if nav.has("scene"):
					return "__scene__" + String(nav["scene"])
				return String(p.get("aller", ""))
	return ""


## Passages sans affichage : ce que le joueur ferait en 3D, par les mêmes fonctions que le jeu.
func _passage(id: String) -> Dictionary:
	var p: Dictionary = Story.passage_data(id)
	Story.passage = p
	match String(p.get("type", "")):
		"constat":
			Story.apply_effects([["fixe", "story.a_vu_vitesse_critique", true], ["fixe", "story.a_vu_sol", true]])
		"semer":
			Story.compute_to_1827(true)
			var rel: Dictionary = Story.releve(Story.ligne_courante)
			if not bool(rel.get("vivant_1827", false)):
				Story.ligne_choix()["taille_1827"] = "laisse"
				Story.compute_traversal(Story.apply_gesture_headless("laisse"), true)
		"tailler_traverser":
			var custom: String = String(Story.ligne_choix().get("taille_1827", "laisse"))
			Story.compute_traversal(Story.apply_gesture_headless(custom), true)
	var s: Dictionary = p.get("sortie", {})
	Story.apply_effects(s.get("effets", []))
	Story.passage = {}
	return {"scene": String(s.get("scene", "")), "noeud": String(s.get("noeud", ""))}
