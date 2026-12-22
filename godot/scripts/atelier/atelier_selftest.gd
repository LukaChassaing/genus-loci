class_name AtelierSelftest
extends RefCounted
## Auto-test de l'atelier (appelé par UiSelftest) : une partie neuve, des actions qui coûtent du temps, des
## semaines qui avancent, une partie relue depuis son journal identique à la partie vivante, une météo commune
## aux plantes d'âges différents, le simulateur, la copie pour la vue 3D, et l'écran.

const SAVE: String = "user://atelier_selftest.json"


## Vrai quand `run` est allé au bout : une erreur de script l'interrompt sans échec visible (voir UiSelftest).
static var finished: bool = false


static func run(host: Node, check: Callable) -> void:
	finished = false
	# Les scènes du récit ne se lancent pas d'elles-mêmes pendant les tests des autres écrans (voir `_recit`).
	AtelierScreen.recit_auto = false
	var s: AtelierState = AtelierState.new_game(4242)
	s.save_path = SAVE
	check.call("atelier: partie neuve, verger de départ", s.live_plants("verger").size() == 3 and s.live_plants("potager").is_empty())
	check.call("atelier: temps plein en début de semaine", s.time_left("Line") == s.budget("Line") and s.budget("Line") > 0)
	await _three_labs(check)
	_parc(check)
	_market(check)
	_shop(check)
	_auberge(check)
	_encyclo(check)
	_contests(check)
	await _recit(host, check)
	_contests_story(check)
	_retours_partie_solo(check)

	# La suite essaie tous les gestes : le labo du Jardin des Hespérides, qui permet tout.
	s.labo = s.labs().size() - 1
	var stock0: int = int(s.stock.get("solanum_lycopersicum", 0))
	var err: String = s.sow("potager", "solanum_lycopersicum")
	var err2: String = s.sow("fleurs", "salvia_officinalis")
	check.call("atelier: semer au potager, planter au jardin de fleurs", err == "" and err2 == "" and s.live_plants("potager").size() == 1 and s.live_plants("fleurs").size() == 1, err + err2)
	check.call("atelier: une zone n'accepte que ses catégories", not "salvia_officinalis" in s.plantable("potager") and not "quercus_robur" in s.plantable("verger") and "quercus_robur" in s.plantable("foret"))
	check.call("atelier: la grainothèque et le temps diminuent", int(s.stock["solanum_lycopersicum"]) == stock0 - 1 and s.time_left("Line") == s.budget("Line") - s.cost("semer") - s.cost("planter"))
	var tom: int = int(s.live_plants("potager")[0]["id"])
	check.call("atelier: une planche de potager est un lit, une sauge non", bool(s.plant(tom)["lit"]) and not bool(s.live_plants("fleurs")[0]["lit"]))
	var drained: int = 0
	while s.time_left("Line") >= s.cost("arroser"):
		s.act(tom, "arroser")
		drained += 1
	check.call("atelier: plus de temps, action refusée", s.act(tom, "arroser") != "" and drained > 0)
	var tree: int = int(s.live_plants("verger")[0]["id"])
	check.call("atelier: Carl taille un arbre du verger", s.act(tree, "tailler") == "")

	s.end_week()
	var errg: String = s.sow("serre", "phaseolus_vulgaris")
	var gh: int = int(s.live_plants("serre")[0]["id"]) if errg == "" else -1
	s.set_serre(14.0, 26.0, 0.8)
	check.call("atelier: semer dans la serre, la régler", errg == "" and is_equal_approx(float(s.serre_at(s.day)["chauffage"]), 14.0), errg)
	var weeks: int = 1
	var any_line: bool = false
	while weeks < 12:
		var b: Dictionary = s.end_week()
		any_line = any_line or not (b["lignes"] as Array).is_empty()
		if weeks % 3 == 0:
			s.act(tom, "arroser")
		weeks += 1
	check.call("atelier: 12 semaines, le calendrier et le temps avancent", s.day == 12 * 7 and s.time_left("Line") <= s.budget("Line"), s.date_text())
	check.call("atelier: le bilan rapporte ce que le moteur montre", any_line, "; ".join(s.journal.slice(-3)))

	# La partie relue depuis son journal est la même que la partie vivante.
	var copy: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	var same: bool = copy.sims.size() == s.sims.size()
	for id: int in s.sims.keys():
		var a: TreeSim = s.sims[id]
		var c: TreeSim = copy.sims.get(id)
		same = same and c != null and a.get_height_m() == c.get_height_m() and a.get_flower_density() == c.get_flower_density() and a.get_days_elapsed() == c.get_days_elapsed()
		same = same and String(s.status(id)["texte"]) == String(copy.status(id)["texte"])
	check.call("atelier: une partie relue depuis le journal est identique (réglages de la serre compris)", same and copy.serre_log.size() == s.serre_log.size())
	if gh >= 0:
		check.call("atelier: dans la serre, jamais sous le chauffage", (s.sims[gh] as TreeSim).get_temperature_c() >= 14.0 - 0.01, str((s.sims[gh] as TreeSim).get_temperature_c()))

	# Une seule météo : la planche de tomates (née cette année) et le vieux poirier (12 ans) vivent le même jour.
	var ta: float = (s.sims[tom] as TreeSim).get_temperature_c()
	var tb: float = (s.sims[tree] as TreeSim).get_temperature_c()
	check.call("atelier: plantes d'âges différents, même météo", absf(ta - tb) < 0.05, "%.3f / %.3f" % [ta, tb])

	var f: Dictionary = s.forecast(tree, s.day + 28)
	check.call("atelier: le simulateur projette sous 8 météos", (f["mesures"] as Array).size() == 8 and String(f["texte"]).begins_with("Sur 8 années simulées"), String(f["texte"]))
	var view: TreeSim = s.copy_for_view(tree)
	var live_h: float = (s.sims[tree] as TreeSim).get_height_m()
	view.advance_days(200.0)
	check.call("atelier: la copie 3D part de la plante et ne la change pas", view.get_seed() == (s.sims[tree] as TreeSim).get_seed() and (s.sims[tree] as TreeSim).get_height_m() == live_h)

	# Le laboratoire : deux merisiers ont fleuri en avril, on les étudie et on les croise.
	var cherries: Array = s.live_plants("verger").filter(func(q: Dictionary) -> bool: return String(q["espece"]) == "prunus_avium")
	var ca: int = int(cherries[0]["id"])
	var cb: int = int(cherries[1]["id"])
	check.call("atelier: labo, chaque plante a ses valeurs génétiques", not s.values_of(ca).is_empty() and s.values_of(ca) != s.values_of(cb) and not s.heredity_axes("prunus_avium").is_empty())
	var pear: int = int(s.live_plants("verger").filter(func(q: Dictionary) -> bool: return String(q["espece"]) != "prunus_avium")[0]["id"])
	check.call("atelier: labo, deux merisiers fleuris se croisent, pas un merisier et un poirier", s.has_flowered(ca) and s.has_flowered(cb) and s.cross_problem(ca, cb) == "" and s.cross_problem(ca, pear) != "", s.cross_problem(ca, cb))
	s.used.clear()
	var est: String = s.study(ca) + s.study(cb)
	var crs: String = s.cross(ca, cb)
	var vkey: String = "prunus_avium@1"
	check.call("atelier: labo, étudier puis croiser donne une variété et ses sachets", est == "" and crs == "" and int(s.stock.get(vkey, 0)) == int(s.cfg.get("graines_croisement", 3)) and s.seed_name(vkey).begins_with("Merisier"), est + crs)
	s.used.clear()
	var sown: String = s.sow("verger", vkey)
	var kid: Dictionary = s.live_plants("verger")[-1]
	var mid: float = 0.5 * (float(s.values_of(ca)["precocite"]) + float(s.values_of(cb)["precocite"]))
	check.call("atelier: labo, un plant de la variété porte des valeurs autour de la moyenne des parents", sown == "" and String(kid["variete"]) == vkey and absf(float(kid["z"]["precocite"]) - mid) < 3.0, sown)
	# Une partie d'avant le labo (plantes sans valeurs) se rejoue à la moyenne de l'espèce, comme des valeurs nulles.
	var p0: Dictionary = (s.plant(ca) as Dictionary).duplicate(true)
	p0["z"] = {}
	var pz: Dictionary = p0.duplicate(true)
	pz["z"] = {"precocite": 0.0, "vigueur": 0.0, "fruits": 0.0, "floraison": 0.0}
	var g0: TreeSim = s._grow_plant(p0, s.day)
	var gz: TreeSim = s._grow_plant(pz, s.day)
	check.call("atelier: labo, une plante sans valeurs pousse comme la moyenne de l'espèce", g0.get_height_m() == gz.get_height_m() and g0.get_flower_density() == gz.get_flower_density())
	check.call("atelier: labo, un croisement garde la moyenne des parents (z_parent)", absf(float((s.varietes[0]["z_parent"] as Dictionary)["precocite"]) - mid) < 1e-6)
	# Garder des graines (on ne modifie jamais une plante, seulement des graines) : un sachet au nom du merisier B, avec
	# sa propre clé ; ses valeurs suivent la règle des demi-frères (la moitié de la mère), pas une copie de la mère.
	s.used.clear()
	var before: Dictionary = s.values_of(cb).duplicate()
	var n_var0: int = s.varietes.size()
	var carl_avant: int = s.time_left("Carl")
	check.call("atelier: garder des graines, un geste de la plante", s.actions_for(s.plant(cb)).any(func(a: Array) -> bool: return String(a[0]) == "garder_graines") and s.keep_seeds_problem(cb) == "", s.keep_seeds_problem(cb))
	var kg: String = s.act(cb, "garder_graines")
	var sachet: Dictionary = s.seed_variety_of(cb)
	var skey: String = AtelierState.variety_key(sachet) if not sachet.is_empty() else ""
	var gardees: int = int(s.cfg.get("graines_gardees", 2))
	check.call("atelier: garder des graines donne un sachet à son nom, distinct des graines de l'espèce", kg == "" and s.varietes.size() == n_var0 + 1 and String(sachet.get("origine", "")) == "graines" and int(s.stock.get(skey, 0)) == gardees and skey != "prunus_avium" and String(sachet.get("nom", "")) == "Graines de " + s.plant_name(cb) and s.time_left("Carl") == carl_avant - s.cost("garder_graines") and (s.plant(cb)["actions"] as Array).filter(func(a: Dictionary) -> bool: return String(a["a"]) == "garder_graines").is_empty(), kg + " " + skey)
	var half_ok: bool = not sachet.is_empty()
	var marked: bool = false
	for k: String in before.keys():
		half_ok = half_ok and absf(float((sachet["z"] as Dictionary).get(k, 0.0)) - 0.5 * float(before[k])) < 1e-6
		marked = marked or absf(float(before[k])) > 1e-3
	check.call("atelier: graines gardées, les valeurs attendues sont la moitié de celles de la mère, pas une copie", half_ok and marked and sachet["z"] != before and s.values_of(cb) == before and s.seed_known(skey), str(sachet.get("z", {})))
	check.call("atelier: graines gardées, une fois par an et par plante", s.keep_seeds(cb).contains("cette année") and int(s.stock.get(skey, 0)) == gardees)
	# Pollinisation libre : chaque plant a pour mère le merisier B et pour père un arbre tiré dans l'espèce
	# (heredity_sample), croisés par le moteur (heredity_cross). Demi-frères : moyenne z_mère/2, variance 1/4 (le père)
	# + 1/2 (la ségrégation) = 3/4 pour un arbre.
	var n_tirages: int = 400
	var sum: float = 0.0
	var sum2: float = 0.0
	var zm: float = float(before["precocite"])
	for i: int in n_tirages:
		var x: float = float(s.draw_values("prunus_avium", skey, 90001 + 7 * i)["precocite"])
		sum += x
		sum2 += x * x
	var mean_d: float = sum / n_tirages
	var var_d: float = sum2 / n_tirages - mean_d * mean_d
	check.call("atelier: graines gardées, les plants sont des demi-frères (moyenne z_mère/2, variance 3/4)", absf(mean_d - 0.5 * zm) < 4.0 * sqrt(0.75 / n_tirages) and absf(var_d - 0.75) < 4.0 * 0.75 * sqrt(2.0 / (n_tirages - 1)), "moyenne %.3f (attendu %.3f), variance %.3f" % [mean_d, 0.5 * zm, var_d])
	# Modifier le génome : le labo refuse une plante, il modifie un sachet (un axe d'un cran) ; aucune plante ne change.
	s.used.clear()
	s.modifs.clear()
	s.credits = 50
	check.call("atelier: labo, modifier refuse une plante, même étudiée", s.edit_problem(cb).contains("graines") and s.edit(cb, "fruits", 1.0).contains("graines") and s.edit_seed_problem(skey) == "", s.edit_problem(cb) + " / " + s.edit_seed_problem(skey))
	var sb: Dictionary = (sachet["z"] as Dictionary).duplicate()
	var ed: String = s.edit_seed(skey, "fruits", 1.0)
	var ev: Dictionary = s.varietes[-1]
	check.call("atelier: labo, modifier un sachet donne une variété d'un cran sur l'axe choisi", ed == "" and String(ev["origine"]) == "edition" and absf(float(ev["z"]["fruits"]) - minf(float(sb["fruits"]) + 1.0, 3.0)) < 1e-4 and absf(float(ev["z"]["precocite"]) - float(sb["precocite"])) < 1e-6 and s.values_of(cb) == before and s.credits == 50 - int(s.cfg.get("prix_modification", 20)) and int(s.stock.get(AtelierState.variety_key(ev), 0)) == 3 and int(s.stock.get(skey, 0)) == gardees - 1, ed)
	var lat: String = s.variety_latin(ev)
	check.call("atelier: nom latin, la variété modifiée est un cultivar (« Prunus avium ‘…’ »), le même à chaque lecture, le sachet garde le nom de l'espèce",
		lat.begins_with("Prunus avium ‘") and lat.ends_with("’") and s.variety_latin(ev) == lat and s.variety_latin(sachet) == "Prunus avium" and s.plant_latin(cb) == "Prunus avium", lat)
	check.call("atelier: labo, la variété modifiée garde le sachet de départ (z_parent) et le dit", ev.get("z_parent", {}) == sb and String(ev.get("source", "")) == skey and s.variety_origin(ev).contains(String(sachet["nom"])))
	# L'arbre des gènes (§6.14) : les quatre traits du départ sont ouverts ; étudier, croiser, modifier rapportent des
	# points (une seule fois) ; un trait se trouve sur une plante étudiée qui le porte, puis s'ouvre contre des points.
	var opened0: Array = (s.genes["ouverts"] as Array).duplicate()
	check.call("atelier: gènes, les traits du départ sont ouverts, les autres non", opened0.size() == 4 and "precocite" in opened0 and not s.is_open("froid"), str(opened0))
	check.call("atelier: gènes, étudier, croiser et modifier ont rapporté des points", s.gene_points() >= 3 and (s.genes["jalons"] as Dictionary).has("premiere_etude") and (s.genes["jalons"] as Dictionary).has("premier_croisement:Carl") and (s.genes["jalons"] as Dictionary).has("premiere_edition"), str((s.genes["jalons"] as Dictionary).keys()))
	var pts_before: int = s.gene_points()
	s.used.clear()
	s.study(cb)  # déjà étudiée : aucun nouveau point
	check.call("atelier: gènes, une réussite ne compte qu'une fois", s.gene_points() == pts_before)
	s.used.clear()
	var kga: String = s.keep_seeds(ca)
	var ska: String = AtelierState.variety_key(s.seed_variety_of(ca)) if kga == "" else ""
	check.call("atelier: gènes, un trait non ouvert ne se modifie pas", s.edit_seed(ska, "froid", 1.0).contains("pas encore ouvert"), kga)
	# Une plante qui porte nettement la résistance au froid : l'étude la révèle.
	(s.plant(pear)["z"] as Dictionary)["froid"] = 1.8
	(s.genes["trouves"] as Dictionary).erase("froid")  # un merisier étudié plus haut a pu le révéler déjà
	# Des graines du poirier (gardées hors du geste : il n'a peut-être pas fleuri) : inconnues tant qu'il n'est pas étudié.
	var pkey: String = AtelierState.variety_key(s._seed_variety_for(pear))
	s.stock[pkey] = 2
	check.call("atelier: labo, un sachet d'une plante pas étudiée ne se modifie pas", not s.seed_known(pkey) and s.seed_values(pkey).is_empty() and s.edit_seed_problem(pkey).contains("Étudie d'abord"), s.edit_seed_problem(pkey))
	s.used.clear()
	var est2: String = s.study(pear)
	check.call("atelier: gènes, l'étude d'une plante qui porte un trait le fait trouver", est2 == "" and s.is_found("froid") and int(s.genes["trouves"]["froid"]["plante"]) == pear, est2)
	s.genes["points"] = 0
	check.call("atelier: gènes, ouvrir un trait demande des points", s.open_trait("froid").contains("points"))
	s.genes["points"] = s.trait_price() + 1
	var op: String = s.open_trait("froid")
	check.call("atelier: gènes, un trait trouvé s'ouvre contre des points", op == "" and s.is_open("froid") and s.gene_points() == 1, op)
	s.used.clear()
	s.modifs.clear()
	s.credits = 50
	check.call("atelier: labo, un sachet d'une plante étudiée a des valeurs connues", s.seed_known(pkey) and absf(float(s.seed_values(pkey)["froid"]) - 0.9) < 1e-6)
	var ed2: String = s.edit_seed(pkey, "froid", 1.0)
	var ev2: Dictionary = s.varietes[-1]
	var pv: Dictionary = s.trait_preview(String(s.plant(pear)["espece"]), ev2["z"])
	var p0v: Dictionary = s.trait_preview(String(s.plant(pear)["espece"]), s.seed_values(pkey))
	check.call("atelier: gènes, modifier un trait ouvert ; l'aperçu du moteur suit (gèle plus bas)", ed2 == "" and float(pv["frost_c"]) < float(p0v["frost_c"]), ed2)
	var copy2: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	check.call("atelier: labo, variétés et études relues", copy2.varietes.size() == s.varietes.size() and copy2.seed_variety_of(cb)["id"] == sachet["id"] and copy2.keep_seeds_problem(cb).contains("cette année") and copy2.is_studied(ca) and (copy2.sims[int(kid["id"])] as TreeSim).get_height_m() == (s.sims[int(kid["id"])] as TreeSim).get_height_m())
	check.call("atelier: gènes, l'arbre est relu", copy2.is_open("froid") and copy2.is_found("froid") and copy2.gene_points() == s.gene_points() and (copy2.genes["jalons"] as Dictionary).size() == (s.genes["jalons"] as Dictionary).size())
	# Une sauvegarde d'avant les sachets : des génomes modifiés directement sur une plante (variété « edition » de
	# parents [plante], sans z_parent ni source), une plante semée de cette variété, et le journal des actions.
	var old_d: Dictionary = JSON.parse_string(JSON.stringify(s.to_dict()))
	var old_v: Array = (old_d["varietes"] as Array).filter(func(v: Dictionary) -> bool: return String(v.get("origine", "")) != "graines" and not v.has("source"))
	var old_id: int = 1
	for v: Dictionary in old_v:
		v.erase("z_parent")
		old_id = maxi(old_id, int(v["id"]) + 1)
	old_v.append({"id": old_id, "espece": "prunus_avium", "nom": "Merisier Clairsève n°%d" % old_id, "z": {"fruits": 1.2}, "parents": [cb], "j": 0, "origine": "edition", "axe": "fruits", "sens": 1.0, "curiosite": false})
	old_d["varietes"] = old_v
	var old_stock: Dictionary = {}
	for k: String in (old_d["stock"] as Dictionary).keys():
		if not k.contains("@") or s.variety(k).is_empty() or (String(s.variety(k).get("origine", "")) != "graines" and not s.variety(k).has("source")):
			old_stock[k] = old_d["stock"][k]
	old_stock["prunus_avium@%d" % old_id] = 2
	old_d["stock"] = old_stock
	var old_back: AtelierState = AtelierState.from_dict(old_d)
	var same_old: bool = old_back.sims.size() == s.sims.size()
	for id: int in s.sims.keys():
		var oc: TreeSim = old_back.sims.get(id)
		same_old = same_old and oc != null and oc.get_height_m() == (s.sims[id] as TreeSim).get_height_m() and oc.get_flower_density() == (s.sims[id] as TreeSim).get_flower_density() and oc.get_days_elapsed() == (s.sims[id] as TreeSim).get_days_elapsed()
	var old_ve: Dictionary = old_back.variety("prunus_avium@%d" % old_id)
	var origins_ok: bool = old_back.varietes.all(func(v: Dictionary) -> bool: return old_back.variety_origin(v) != "")
	check.call("atelier: une sauvegarde d'avant les sachets (génomes modifiés sur une plante) se relit à l'identique", same_old and old_back.variety_origin(old_ve).begins_with("génome de " + old_back.plant_name(cb)) and origins_ok and old_back.lab_seeds().has("prunus_avium@%d" % old_id) and old_back.seed_known("prunus_avium@%d" % old_id), old_back.variety_origin(old_ve))
	# Étape 2 (§6.14) : couleur des fleurs, ports pleureur et colonnaire ; la distance à l'espèce et les curiosités.
	var pear_sp: String = String(s.plant(pear)["espece"])
	var pax: Array = s.heredity_axes(pear_sp).map(func(a: Dictionary) -> String: return String(a["id"]))
	check.call("atelier: gènes, couleur des fleurs et ports offerts à un arbre à fleurs", "couleur_fleurs" in pax and "pleureur" in pax and "colonnaire" in pax, str(pax))
	var pink: Dictionary = s.trait_preview(pear_sp, {"couleur_fleurs": 3.0})
	var base_c: Dictionary = s.trait_preview(pear_sp, {})
	check.call("atelier: gènes, l'aperçu des fleurs rosit et le port retombe", (pink["flower_colour"] as Color).g < (base_c["flower_colour"] as Color).g - 0.2 and float(s.trait_preview(pear_sp, {"pleureur": 3.0})["twig_deg"]) > float(base_c["twig_deg"]) + 30.0)
	(s.variety(pkey)["z"] as Dictionary)["fruits"] = 2.9
	check.call("atelier: gènes, une plante à la borne de l'espèce reste viable", not bool(s.distance(pear_sp, {"fruits": 3.0})["curiosite"]) and absf(float(s.distance(pear_sp, {"fruits": 3.0})["distance"]) - 1.0) < 1e-4)
	s.used.clear()
	s.modifs.clear()
	s.credits = 50
	var n_var: int = s.varietes.size()
	var ed3: String = s.edit_seed(pkey, "fruits", 1.0)
	var ev3: Dictionary = s.varietes[-1]
	check.call("atelier: gènes, au-delà de la borne, une curiosité de laboratoire sans graines", ed3 == "" and s.varietes.size() == n_var + 1 and bool(ev3.get("curiosite", false)) and not s.stock.has("%s@%d" % [pear_sp, int(ev3["id"])]) and String(s.journal[-1]).contains("curiosité"), ed3)

	# L'écran.
	var tree_ref: SceneTree = host.get_tree()
	var prev: AtelierState = Game.atelier
	Game.atelier = s
	var scr: AtelierScreen = (load("res://scripts/atelier/atelier_screen.gd") as GDScript).new() as AtelierScreen
	host.add_child(scr)
	await tree_ref.process_frame
	await tree_ref.process_frame
	# Le prologue : « Les jardiniers de Clairsève » s'ouvre sur une partie qui ne l'a pas vu, au Parc, puis se ferme.
	var pro: StoryPanel = scr.prologue_panel
	var pro_lines: int = ((s.cfg["prologue"]["scenes"][0] as Dictionary)["lignes"] as Array).size()
	check.call("prologue: une partie neuve s'ouvre sur « Les jardiniers de Clairsève », au Parc", pro != null and is_instance_valid(pro) and pro.title_l.text == "Les jardiniers de Clairsève" and pro.current_text().begins_with("Un lundi de mars"), "" if pro == null else pro.title_l.text)
	check.call("prologue: pas d'annonce de l'encyclopédie pendant la scène", scr.encyclo_toast == null or not is_instance_valid(scr.encyclo_toast))
	for k: int in pro_lines:
		if pro != null and is_instance_valid(pro):
			pro.advanced.emit()
	await tree_ref.process_frame
	# Puis « L'atelier de Pépé Nière » enchaîne, dans le même présentateur ; une partie quittée entre les deux ne rejoue que la seconde.
	var pro2: Dictionary = s.cfg["prologue"]["scenes"][1]
	pro = scr.prologue_panel
	check.call("prologue: « L'atelier de Pépé Nière » suit, à l'atelier", pro != null and is_instance_valid(pro) and pro.title_l.text == "L'atelier de Pépé Nière" and String(pro2["planche"]) == "atelier/atelier_serres" and pro.current_text().begins_with("L'après-midi, Pépé Nière"), "" if pro == null else pro.title_l.text)
	check.call("prologue: entre les deux scènes, la sauvegarde ne rejoue que la seconde", String(AtelierState.load_game(SAVE).prologue_next().get("id", "")) == "atelier_pepe" and (scr.encyclo_toast == null or not is_instance_valid(scr.encyclo_toast)))
	for k: int in (pro2["lignes"] as Array).size():
		if pro != null and is_instance_valid(pro):
			pro.advanced.emit()
	await tree_ref.process_frame
	check.call("prologue: « Continuer » sur la dernière réplique ferme la scène, vue et sauvegardée", (scr.prologue_panel == null or not is_instance_valid(scr.prologue_panel)) and s.prologue_next().is_empty() and AtelierState.load_game(SAVE).prologue_next().is_empty())
	check.call("prologue: ensuite, l'encyclopédie annonce ce qu'on connaît", scr.encyclo_toast != null and is_instance_valid(scr.encyclo_toast))
	var old_save: Dictionary = s.to_dict()
	old_save.erase("vues")
	check.call("prologue: une partie commencée avant lui ne le rejoue pas", AtelierState.from_dict(old_save).prologue_next().is_empty())
	check.call("atelier: écran, barre du haut", scr.top_label.text.begins_with("Semaine 13"), scr.top_label.text)
	scr._on_poi("line")
	await tree_ref.process_frame
	check.call("atelier: la planche des jardins de Line, trois cadres", scr.place == "line" and scr.pois.pois.size() == 3 and scr.find_child("Cadre_serre", true, false) != null)
	scr._on_poi("zone_potager")
	await tree_ref.process_frame
	check.call("atelier: le cadre du potager ouvre sa fenêtre, plante et aperçu 3D", scr.modal.visible and scr.zone_open == "potager" and scr.find_child("Zone_Plante_%d" % tom, true, false) != null and scr.find_child("Apercu_3D", true, false) != null)
	check.call("marché: la fenêtre du potager n'a pas de bouton Récolter", scr.find_child("Action_%d_recolter" % tom, true, false) == null and scr.find_child("Action_%d_arroser" % tom, true, false) != null)
	scr._on_poi("zone_serre")
	await tree_ref.process_frame
	check.call("atelier: la fenêtre de la serre a ses réglages", scr.find_child("Serre_Regler", true, false) != null and scr.find_child("Serre_humidite", true, false) != null)
	scr._close()
	scr._on_poi("carl")
	await tree_ref.process_frame
	scr._on_poi("zone_verger")
	await tree_ref.process_frame
	check.call("atelier: le verger de Carl, choix de l'arbre", scr.zone_open == "verger" and scr.find_child("Zone_Plante_%d" % tree, true, false) != null)
	check.call("atelier: la fenêtre d'une plante propose « Garder des graines »", not scr.find_children("Action_*_garder_graines", "", true, false).is_empty())
	check.call("atelier: la fenêtre d'une plante montre son nom latin et un bouton « Planche »", scr.find_child("Latin_%d" % tree, true, false) != null and scr.find_child("Planche_%d" % tree, true, false) != null)
	scr._open_plant_plate(tree)
	await tree_ref.process_frame
	var pp: PlantPlate = scr.find_child("PlanchePlante", true, false) as PlantPlate
	check.call("atelier: « Planche » ouvre la planche de la plante, son nom latin en titre", pp != null and pp.info.get("latin", "") == s.plant_latin(tree), str(pp.info if pp != null else {}))
	if pp != null:
		pp.closed.emit()
		await tree_ref.process_frame
	check.call("atelier: la planche se referme", scr.find_child("PlanchePlante", true, false) == null)
	scr._close()
	scr._on_poi("grainotheque")
	await tree_ref.process_frame
	check.call("atelier: la planche de la grainothèque", scr.place == "grainotheque" and scr.side.visible)
	scr._on_poi("stock_plants")
	await tree_ref.process_frame
	var any_plant: String = ""
	for sp: String in s.stock.keys():
		if not s.is_bed_species(sp) and int(s.stock[sp]) > 0:
			any_plant = sp
	if any_plant != "":
		(scr.find_child("Graine_" + any_plant.replace("@", "_v"), true, false) as Button).pressed.emit()
		await tree_ref.process_frame
	check.call("atelier: la grainothèque, cliquer les pots montre un plant", any_plant == "" or scr.find_child("Graine_Carte", true, false) != null, any_plant)
	scr._on_poi("simulateur")
	await tree_ref.process_frame
	check.call("atelier: la planche du simulateur", scr.place == "simulateur" and scr.find_child("Sim_Ecran", true, false) != null)
	(scr.find_child("Sim_Projeter", true, false) as Button).pressed.emit()
	await tree_ref.process_frame
	check.call("atelier: projeter donne une prévision et un avenir médian", scr.sim_result.has("median") and scr.find_child("Sim_Resultat", true, false) != null)
	scr._on_poi("laboratoire")
	await tree_ref.process_frame
	check.call("atelier: la planche du laboratoire, la conversation du labo", scr.place == "laboratoire" and not scr.side.visible and scr.find_child("Labo_Conversation", true, false) is StoryPanel)
	scr.lab_pick = ca
	s.labo = 0
	scr.restart_talk()
	check.call("atelier: labo de l'Atelier, Pépé Nière demande quoi faire, pas de « Modifier », son nom et la progression", s.lab_host() == "pepe" and scr.lab_talk.find_child("Labo_Onglet_modifier", true, false) == null and scr.lab_talk.find_child("Labo_Onglet_croiser", true, false) != null and (scr.find_child("Labo_Nom", true, false) as Label).text == s.lab_name() and scr.lab_talk.acte_l.text.begins_with("LABO SUIVANT"))
	# Le carnet d'objectifs : le cartouche du haut (chapitre, objectifs cochés), déplié au clic, une ligne par objectif.
	scr._refresh()
	var n_goals: int = s.lab_goals().size()
	check.call("atelier: carnet, le cartouche dit l'acte et les objectifs", scr.carnet_button.text.begins_with("Acte I · ") and scr.carnet_button.text.ends_with("/%d" % n_goals) and scr.carnet_button.tooltip_text.contains("Pour ouvrir le labo de la Coopérative"))
	scr.carnet_button.pressed.emit()
	await tree_ref.process_frame
	check.call("atelier: carnet déplié, une ligne par objectif", scr.carnet_detail.visible and scr.carnet_detail.find_children("Carnet_Objectif_*", "", true, false).size() == n_goals)
	scr.carnet_button.pressed.emit()
	check.call("atelier: carnet replié au second clic", not scr.carnet_detail.visible)
	# La scène de passage : les deux lettres, le choix B, puis la scène de la voie choisie, et elle se ferme.
	s.labo = 1
	s.voie = "cooperative"
	s.voie_choisie = false
	var avant: Array = s.lab_choice()["avant"]
	scr._play_lab_scene(1)
	await tree_ref.process_frame
	var dlg: StoryPanel = scr.find_child("Atelier_Scene_Labo", true, false) as StoryPanel
	check.call("atelier: scène du deuxième labo, d'abord les deux lettres", dlg != null and dlg.current_text() == String(avant[0]["texte"]) and (scr.find_child("Scene_Titre", true, false) as Label).text == "Acte II · Deux lettres")
	for k: int in avant.size():
		scr._next_scene_line()
	check.call("atelier: scène, le choix B, deux réponses", dlg.choice_buttons().size() == 2 and scr.lab_scene != null)
	check.call("choix: chaque réponse dit ce qu'elle rapporte (graines, plants, traits)", (dlg.choice_buttons()[0] as Button).text.contains("Vous recevez") and (dlg.choice_buttons()[1] as Button).text.contains("traits"))
	var tom0: int = int(s.stock.get("solanum_lycopersicum", 0))
	dlg.choice_buttons()[0].pressed.emit()
	check.call("choix: la Coopérative donne ses sachets et plants, et ouvre ses traits d'office", int(s.stock.get("solanum_lycopersicum", 0)) == tom0 + 3 and int(s.stock.get("fragaria_ananassa", 0)) >= 2 and s.is_open("recolte") and s.is_open("secheresse") and not s.is_open("couleur_fleurs"))
	var lines: Array = s.lab_scene(1)
	check.call("atelier: scène, réponse la Coopérative, la scène d'Abel suit", s.voie == "cooperative" and s.voie_choisie and dlg.current_text() == String(lines[0]["texte"]) and (scr.find_child("Scene_Titre", true, false) as Label).text == "Acte II · Le labo de la Coopérative")
	scr._next_scene_line()
	check.call("atelier: scène, Abel parle avec son nom", dlg.current_text() == String(lines[1]["texte"]) and String(lines[1]["qui"]) == "abel" and s.speaker("abel")["nom"] == "Abel Yeille")
	for k: int in lines.size() - 1:
		scr._next_scene_line()
	check.call("atelier: scène finie, elle se ferme", scr.lab_scene == null)
	s.voie = "conservatoire"
	check.call("atelier: voie du Conservatoire, c'est Germaine qui écrit", (s.lab_scene(1) as Array).any(func(r: Dictionary) -> bool: return r["qui"] == "germaine") and s.lab_name(1) == "Le labo du Conservatoire")
	s.voie = "cooperative"
	check.call("atelier: une planche peinte par labo, par voie au deuxième", s.lab_art(0) == "atelier/laboratoire" and s.lab_art(1) == "atelier/labo_cooperative" and s.lab_art(2) == "atelier/labo_hesperides" and Game.load_art(s.lab_art(1)) != null and Game.load_art(s.lab_art(2)) != null and Game.load_art("atelier/labo_conservatoire") != null)
	check.call("atelier: scène d'arrivée aux Hespérides, Jeanne parle", (s.lab_scene(2) as Array).any(func(r: Dictionary) -> bool: return r["qui"] == "jeanne") and s.lab_scene(0).is_empty())
	# La carte de Clairsève : les lieux s'ouvrent avec les labos et la voie ; un lieu mène à sa planche ou dit ce qu'on y fera.
	s.labo = 0
	s.voie_choisie = false
	var ids0: Array = s.map_places().map(func(l: Dictionary) -> String: return String(l["id"]))
	check.call("carte: au premier labo, l'atelier et les lieux de l'acte I, sans labo 2 ni Hespérides", ids0.size() == 8 and "mairie" in ids0 and "auberge" in ids0 and not "marche" in ids0 and not "cooperative" in ids0 and not "hesperides" in ids0, str(ids0))
	s.labo = 1
	s.voie = "conservatoire"
	s.voie_choisie = true
	var ids1: Array = s.map_places().map(func(l: Dictionary) -> String: return String(l["id"]))
	check.call("carte: au deuxième labo, voie du Conservatoire, le Conservatoire s'ouvre, pas la Coopérative", "conservatoire" in ids1 and not "cooperative" in ids1 and ids1.size() == 11 and "arene_sablerive" in ids1 and "arene_montcimes" in ids1)
	s.labo = 2
	check.call("carte: au dernier labo, le Jardin des Hespérides et le Belvédère", s.map_places().size() == 13)
	scr.go("carte")
	await tree_ref.process_frame
	check.call("carte: la planche de la carte, un point par lieu ouvert", scr.place == "carte" and scr.pois.pois.size() == 13 and scr.bg_under.visible)
	scr._on_poi("lieu_arene_pres")
	check.call("carte: l'Arène des Prés mène à son concours", scr.place == "arene" and scr.arena_ed == "ete" and scr.find_child("Arene_Tableau", true, false) != null and scr.find_child("Arene_ete", true, false) != null)
	await tree_ref.process_frame
	check.call("carte: la première visite montre le tirage : Ève, les deux éventails, les deux cartes tirées", scr.draw_scene != null and scr.find_child("Tirage_familles", true, false) != null and scr.find_child("Tirage_criteres", true, false) != null and scr.find_child("Tirage_Dialogue", true, false) != null)
	var tdlg: StoryPanel = scr.find_child("Tirage_Dialogue", true, false) as StoryPanel
	check.call("carte: Ève annonce le tirage dans la colonne de dialogue (« à l'honneur »), avec son nom", tdlg != null and String(tdlg.get_meta("replique", "")).contains("à l'honneur") and String(tdlg.history.back()["qui"]) == "eve")
	var tok: Button = scr.find_child("Tirage_Continuer", true, false) as Button
	check.call("carte: « Continuer », la réponse du tirage, dans la colonne d'Ève", tok != null and tdlg != null and tdlg.is_ancestor_of(tok))
	scr._close_draw()
	var ae: Dictionary = scr._arena_entries().filter(func(e: Dictionary) -> bool: return String(e["categorie"]["id"]) == "concours")[0]
	var ib: Button = scr.find_child("Arene_Inscrire_ete", true, false) as Button
	if ib != null:
		ib.pressed.emit()
	check.call("carte: dans l'arène, la fenêtre d'inscription liste les plantes admises", ib != null and scr.modal.visible and scr.find_children("Arene_Plante_*", "", true, false).size() == s.contest_eligible(ae["categorie"]).size())
	scr._close()
	scr.go("carte")
	scr._on_poi("lieu_belvedere")
	check.call("carte: le Belvédère dit ce qu'on y fera", scr.modal.visible and scr.find_child("Carte_Revenir", true, false) != null)
	scr._close()
	scr._on_poi("lieu_auberge")
	await tree_ref.process_frame
	var aub_oui: Button = scr.find_child("Auberge_Oui", true, false) as Button
	check.call("auberge: la carte mène à l'Auberge, Ali se présente et demande", scr.place == "auberge" and aub_oui != null and String(scr.lab_talk.history.back()["qui"]) == "ali")
	if aub_oui != null:
		aub_oui.pressed.emit()
	await tree_ref.process_frame
	check.call("auberge: « Avec plaisir », Ali dit ses envies et la piste", s.auberge_vue and s.envies.size() == 2 and scr.lab_talk.history.any(func(r: Dictionary) -> bool: return String(r["texte"]).begins_with("Il me faudrait")) and scr.find_child("Auberge_Partir", true, false) != null)
	scr._refresh()
	check.call("encyclopédie: la visite de l'Auberge ajoute Ali Mentaire, annoncé à l'écran", s.encyclo.has("perso:ali") and scr.encyclo_toast != null and is_instance_valid(scr.encyclo_toast) and scr.encyclo_button.text.ends_with("•"))
	scr.show_encyclo("perso:ali")
	var et: Label = scr.find_child("Encyclo_Titre", true, false) as Label
	check.call("encyclopédie: « Lire » ouvre la fiche d'Ali, lue ensuite", et != null and et.text == "Ali Mentaire" and int(s.encyclo["perso:ali"]) == 1 and scr.find_child("Encyclo_Image", true, false) != null)
	scr._close()
	scr.go("carte")
	scr._on_poi("lieu_mairie")
	check.call("carte: l'Hôtel de ville mène aux demandes", scr.place == "demandes" and not scr.bg_under.visible)
	scr.go("carte")
	scr._on_poi("lieu_hesperides")
	check.call("carte: le Jardin des Hespérides mène au labo", scr.place == "laboratoire")
	s.labo = 0
	scr.go("carte")
	scr._on_poi("lieu_hesperides")
	check.call("carte: un lieu fermé ne mène nulle part", scr.place == "carte")
	# Le Parc des Vieux Arbres : sa planche (ou la planche de repli), le panneau des vieux arbres, étudier, récolter.
	scr._on_poi("lieu_parc")
	await tree_ref.process_frame
	var p_id: String = String(s.old_trees()[2]["id"])
	check.call("parc: la carte mène au Parc, sa planche et son panneau", scr.place == "parc" and scr.side.visible and scr.bg.texture != null and scr.find_child("Parc_Arbre_" + p_id, true, false) != null and scr.find_child("Parc_Carte", true, false) != null)
	check.call("parc: sans planche peinte, la planche de repli", Game.load_art("atelier/parc") != null or scr._parc_art() == String(s.parc_cfg()["planche_repli"]))
	s.used.clear()
	(scr.find_child("Parc_Arbre_" + p_id, true, false) as Button).pressed.emit()
	await tree_ref.process_frame
	var p_study: Button = scr.find_child("Parc_Etudier", true, false) as Button
	if p_study != null:
		p_study.pressed.emit()
		await tree_ref.process_frame
	check.call("parc: étudier depuis le panneau, ses traits rares s'affichent", s.old_tree_studied(p_id) and scr.find_child("Parc_Rares", true, false) != null and scr.find_child("Parc_Graines", true, false) != null)
	var p_vars: int = s.varietes.size()
	var p_day: int = s.day
	s.day = s.game_day(s.year_of(s.day), 320)
	(scr.find_child("Parc_Arbre_" + p_id, true, false) as Button).pressed.emit()
	await tree_ref.process_frame
	(scr.find_child("Parc_Graines", true, false) as Button).pressed.emit()
	await tree_ref.process_frame
	check.call("parc: récolter des graines depuis le panneau, la variété ancienne et son bouton Aller semer", s.varietes.size() == p_vars + 1 and not s.old_variety(p_id).is_empty() and scr.find_child("Parc_Semer", true, false) != null and (scr.find_child("Parc_Graines", true, false) as Button).disabled)
	s.day = p_day
	s.voie = "cooperative"
	scr.go("laboratoire")
	s.labo = s.labs().size() - 1
	scr.restart_talk()
	var talk: StoryPanel = scr.lab_talk
	var tbtn: Callable = func(n: String) -> Button: return scr.lab_talk.find_child(n, true, false) as Button if scr.lab_talk != null else null
	check.call("atelier: dernier labo, pas de progression affichée", talk != null and talk.acte_l.text == "")
	check.call("labo: Jeanne accueille Line et Carl et demande quoi faire : étudier, croiser, modifier", s.lab_host() == "jeanne" and talk.history.size() >= 1 and String(talk.history.back()["qui"]) == "jeanne" and ["etudier", "croiser", "modifier"].all(func(g: String) -> bool: return tbtn.call("Labo_Onglet_" + g) != null))
	(tbtn.call("Labo_Onglet_etudier") as Button).pressed.emit()
	await tree_ref.process_frame
	check.call("labo: « Quelle plante ? », une réponse par plante, avec son nom latin", tbtn.call("Labo_Plante_%d" % ca) != null and (tbtn.call("Labo_Plante_%d" % ca) as Button).text.contains(s.plant_latin(ca)))
	(tbtn.call("Labo_Plante_%d" % ca) as Button).pressed.emit()
	await tree_ref.process_frame
	var rose: TraitRose = talk.find_child("Labo_Rose", true, false) as TraitRose
	check.call("labo: l'étude dans la conversation : la rose des caractères (un pétale par caractère ouvert), le nom latin", scr.lab_pick == ca and rose != null and rose.petals.size() == s.heredity_axes(String(s.plant(ca)["espece"])).filter(func(ax: Dictionary) -> bool: return s.is_open(String(ax["id"]))).size() and (talk.find_child("Labo_Latin", true, false) as RichTextLabel).get_parsed_text() == s.plant_latin(ca) and tbtn.call("Labo_VersCroiser") != null)
	if rose != null and rose.petals.size() > 0:
		var pc: Vector2 = rose._center() + Vector2.from_angle(rose._angle(0)) * rose._r_mean() * 0.6
		check.call("labo: la rose, survoler un pétale le trouve", rose.petal_at(pc) == 0)
	(tbtn.call("Labo_Retour") as Button).pressed.emit()
	await tree_ref.process_frame
	check.call("labo: « Autre chose » repose la question du responsable", tbtn.call("Labo_Onglet_croiser") != null and talk.find_child("Reponse", true, false) != null)
	# Croiser : la première plante porte la fleur (A), la seconde donne le pollen (B), puis la prévision.
	scr.lab_a = -1
	scr.lab_b = -1
	(tbtn.call("Labo_Onglet_croiser") as Button).pressed.emit()
	await tree_ref.process_frame
	(tbtn.call("Labo_Plante_%d" % ca) as Button).pressed.emit()
	await tree_ref.process_frame
	check.call("labo: croiser, la première plante choisie est le parent A, la seconde n'est plus proposée", scr.lab_a == ca and tbtn.call("Labo_Plante_%d" % ca) == null and tbtn.call("Labo_Plante_%d" % cb) != null)
	(tbtn.call("Labo_Plante_%d" % cb) as Button).pressed.emit()
	await tree_ref.process_frame
	check.call("labo: croiser, la seconde est le parent B ; le responsable dit ce qu'on attend des graines et propose de croiser", scr.lab_b == cb and tbtn.call("Labo_Croiser") != null and String(talk.history.back()["texte"]).begins_with("Leurs graines"))
	# Modifier : « Quel sachet ? », puis l'éditeur de génome en 3D s'ouvre.
	scr.lab_axis = "fruits"
	scr.lab_sign = 1.0
	s.used.clear()
	s.credits = maxi(s.credits, 999)
	s.modifs.clear()
	s.stock[ska] = maxi(int(s.stock.get(ska, 0)), 2)
	var nv: int = s.varietes.size()
	var nst: int = int(s.stock[ska])
	scr.restart_talk()
	talk = scr.lab_talk
	(tbtn.call("Labo_Onglet_modifier") as Button).pressed.emit()
	await tree_ref.process_frame
	var sbtn: Button = tbtn.call("Labo_Sachet_" + ska.replace("@", "_v"))
	check.call("labo: modifier, « Quel sachet ? », une réponse par sachet, pas de plantes", sbtn != null and tbtn.call("Labo_Plante_%d" % ca) == null)
	check.call("atelier: labo, un sachet connu peut se modifier", s.edit_seed_problem(ska) == "", s.edit_seed_problem(ska))
	if sbtn != null:
		sbtn.pressed.emit()
		await tree_ref.process_frame
		await tree_ref.process_frame
		var ch: GenomeChamber = scr.chamber
		check.call("éditeur: le sachet choisi ouvre l'éditeur de génome en 3D, une perle par caractère, deux socles", scr.lab_seed == ska and ch != null and ch.beads.size() == ch.loci.size() and ch.mounts.size() == 2 and ch.axis == "fruits")
		if ch != null:
			ch.show_at(ch.total_days)
			var m0: PlantMount = ch.mounts[0]
			var m1: PlantMount = ch.mounts[1]
			check.call("éditeur: les deux plantes poussent par le moteur jusqu'à l'été, mêmes graine et météo", (m0.wood_mi.mesh != null or m0.bed) and (m1.wood_mi.mesh != null or m1.bed) and ch.grown[0] == ch.total_days and ch.grown[1] == ch.total_days and ch.values(false) != ch.values(true))
			var oth: Array = ch.loci.filter(func(l: Dictionary) -> bool: return bool(l["open"]) and String(l["id"]) != "fruits")
			if not oth.is_empty():
				var oid2: String = String(oth[0]["id"])
				var ck: InputEventMouseButton = InputEventMouseButton.new()
				ck.button_index = MOUSE_BUTTON_LEFT
				ck.pressed = true
				ck.position = ch.bead_screen(oid2)
				ch._gui_input(ck)
				var cku: InputEventMouseButton = ck.duplicate()
				cku.pressed = false
				ch._gui_input(cku)
				check.call("éditeur: un clic sur une perle de l'hélice choisit le trait", ch.axis == oid2 and scr.lab_axis == oid2, "%s / %s" % [ch.axis, oid2])
			# Glisser fait tourner la caméra autour de la scène, sans choisir de perle.
			var ax_before: String = ch.axis
			var dp: InputEventMouseButton = InputEventMouseButton.new()
			dp.button_index = MOUSE_BUTTON_LEFT
			dp.pressed = true
			dp.position = Vector2(300, 300)
			ch._gui_input(dp)
			var mv: InputEventMouseMotion = InputEventMouseMotion.new()
			mv.relative = Vector2(80, 0)
			mv.position = Vector2(380, 300)
			ch._gui_input(mv)
			var du: InputEventMouseButton = dp.duplicate()
			du.pressed = false
			du.position = ch.bead_screen(String(ch.loci[0]["id"]))
			ch._gui_input(du)
			check.call("éditeur: glisser fait tourner la caméra, sans choisir de perle", ch._yaw < -0.1 and ch.axis == ax_before, str(ch._yaw))
			ch._yaw = 0.0
			var rv: float = ch.rail_now.position.x
			var ra: float = ch.rail_after.position.x
			check.call("éditeur: la réglette montre la valeur du sachet et la valeur visée", ch.rail.visible and not is_equal_approx(rv, ra) or is_equal_approx(float(ch.values(false).get(ch.axis, 0.0)), float(ch.values(true).get(ch.axis, 0.0))), "%f %f" % [rv, ra])
			ch.minus_b.pressed.emit()
			check.call("éditeur: « moins » choisit le sens", is_equal_approx(scr.lab_sign, -1.0) and is_equal_approx(ch.sign, -1.0) and ch.minus_b.button_pressed and not ch.plus_b.button_pressed)
			var locked: Array = ch.loci.filter(func(l: Dictionary) -> bool: return not bool(l["open"]))
			if not locked.is_empty():
				var ax0: String = ch.axis
				ch.select(String(locked[0]["id"]))
				check.call("éditeur: une perle à trouver ne se choisit pas", ch.axis == ax0)
			ch.select("fruits")
			scr.lab_axis = "fruits"
			ch.plus_b.pressed.emit()
			ch.regrow()
			for fr: int in 3:
				await tree_ref.process_frame
			check.call("éditeur: la réglette de pousse ne bouge pas toute seule ; on est au jour où les plantes diffèrent le plus", not ch.growing and ch.best_day > 0 and int(ch.show_day) == ch.best_day and ch.grown[0] == ch.best_day)
			ch.day_slider.value = 30.0
			check.call("éditeur: la réglette de pousse se déplace librement (retour en arrière)", int(ch.show_day) == 30 and ch.grown[1] == 30)
			ch.replay_b.pressed.emit()
			check.call("éditeur: « le jour où ça se voit le plus » y ramène", int(ch.show_day) == ch.best_day)
			ch.go_b.pressed.emit()
			await tree_ref.process_frame
			check.call("éditeur: modifier joue la scène (le bouton se désactive)", ch._editing and ch.go_b.disabled)
			var ckk: InputEventMouseButton = InputEventMouseButton.new()
			ckk.button_index = MOUSE_BUTTON_LEFT
			ckk.pressed = true
			ckk.position = Vector2(10, 10)
			ch._gui_input(ckk)
			check.call("éditeur: après la scène, la perle de la réglette est à la valeur visée", is_equal_approx(ch.rail_now.position.x, ch.rail_after.position.x))
			check.call("éditeur: un clic passe la scène ; la variété nouvelle, un sachet de moins", not ch._editing and ch.result_box.visible and s.varietes.size() == nv + 1 and int(s.stock.get(ska, 0)) == nst - 1 and ch.result_label.text.contains(String(s.varietes.back()["nom"])), "%d/%d" % [s.varietes.size(), nv + 1])
			ch.result_b.pressed.emit()
			await tree_ref.process_frame
			var nvk: String = AtelierState.variety_key(s.varietes.back())
			check.call("atelier: après la modification, la grainothèque, la variété nouvelle choisie (ou la vitrine)", scr.chamber == null and scr.place == "grainotheque" and (scr.stock_pick == nvk or bool(s.varietes.back().get("curiosite", false))), "%s %s" % [scr.place, scr.stock_pick])
			if scr.stock_pick == nvk:
				check.call("grainothèque: la fiche d'une variété dit son nom latin et ce qui la distingue", scr.find_child("Graine_Latin", true, false) != null and scr.find_child("Graine_Distingue", true, false) != null)
			scr.go("laboratoire")
	# La jauge de distance et l'avertissement de curiosité : dans le pupitre de l'éditeur.
	s.stock[pkey] = 1
	scr.lab_axis = "fruits"
	scr.lab_sign = 1.0
	scr._open_chamber(pkey, AtelierState.species_of(pkey), scr.edit_loci(pkey, AtelierState.species_of(pkey)))
	await tree_ref.process_frame
	check.call("éditeur: la distance à l'espèce et l'avertissement de curiosité, au pupitre", scr.chamber != null and scr.chamber.info_label.text.begins_with("Distance à l'espèce") and scr.chamber.info_label.text.contains("curiosité"), scr.chamber.info_label.text if scr.chamber != null else "")
	(s.genes["ouverts"] as Array).append("pleureur")
	scr._open_chamber(pkey, AtelierState.species_of(pkey), scr.edit_loci(pkey, AtelierState.species_of(pkey)))
	check.call("éditeur: le port pleureur, un trait ouvert, se choisit sur l'hélice", scr.chamber.has_locus("pleureur"))
	scr.chamber.closed.emit()
	await tree_ref.process_frame
	scr._show_genes()
	await tree_ref.process_frame
	var gv: GeneTreeView = scr.find_child("Genes_Traits", true, false) as GeneTreeView
	check.call("atelier: l'arbre des gènes dessiné, ses rameaux, un trait ouvert et un trait à trouver", scr.modal.visible and gv != null and gv.node_index("froid") >= 0 and gv.node_index("secheresse") >= 0 and gv.node_index("rameau:Fleurs") >= 0 and gv.node_index("rameau:Parentés") >= 0 and scr.find_child("Genes_Reussites", true, false) != null)
	# La fiche a une largeur fixe : l'arbre (sa graine) ne bouge pas, quelle que soit la fiche affichée.
	var roots_x: Array = []
	for key: String in ["", "racine", "rameau:Résistances", "pleureur", "froid", "parentes:Groseilliers"]:
		scr._gene_card(gv.node_at(gv.node_index(key)) if key != "" else {})
		await tree_ref.process_frame
		await tree_ref.process_frame
		roots_x.append(snappedf(gv.get_global_rect().position.x, 0.5))
	check.call("atelier: arbre des gènes, l'arbre ne bouge pas avec la fiche", roots_x.all(func(x: float) -> bool: return is_equal_approx(x, float(roots_x[0]))), str(roots_x))
	# Un trait trouvé : sa fiche, le bouton, et l'arbre s'allume jusqu'à lui.
	var found_k: String = ""
	for nd: Dictionary in gv.nodes:
		if String(nd["state"]) == "trouve":
			found_k = String(nd["key"])
			break
	if found_k == "":
		var cand: String = "couleur_fleurs" if not s.is_open("couleur_fleurs") else "colonnaire"
		s.genes["trouves"][cand] = {"plante": pear, "nom": s.plant_name(pear), "j": s.day, "valeur": 1.2}
		scr._show_genes()
		gv = scr.find_child("Genes_Traits", true, false) as GeneTreeView
		found_k = cand
	s.genes["points"] = s.trait_price()
	scr._gene_card(gv.node_at(gv.node_index(found_k)))
	var ob: Button = scr.find_child("Gene_Ouvrir_" + found_k, true, false) as Button
	check.call("atelier: arbre des gènes, la fiche d'un trait trouvé et son bouton", ob != null and not ob.disabled, found_k)
	if ob != null:
		ob.pressed.emit()
	check.call("atelier: arbre des gènes, ouvrir depuis la fiche allume le bourgeon", s.is_open(found_k) and String(gv.node_at(gv.node_index(found_k))["state"]) == "ouvert" and s.gene_points() == 0, found_k)
	scr._close()
	scr.stock_pick = ""
	scr.stock_group = "graines"
	scr.go("grainotheque")
	check.call("grainothèque: la curiosité dans la vitrine du labo, au bas de la grainothèque", scr.find_child("Labo_Vitrine_%d" % int(ev3["id"]), true, false) != null)
	scr._on_poi("demandes")
	await tree_ref.process_frame
	check.call("atelier: le tableau des demandes", scr.place == "demandes" and (scr.find_child("Demandes_Tableau", true, false) as Node).get_child_count() == s.requests().size())
	check.call("atelier: l'Hôtel de ville n'affiche pas les demandes des marchands", s.requests().size() == 3 and s.requests().all(func(q: Dictionary) -> bool: return not q.has("livrer")))
	# La vente de la semaine, dans le bilan : une ligne par espèce, le calcul plié ; en haut, les crédits montent.
	var tn: String = s.plant_name(tom)
	var sale: Dictionary = {"j": s.day, "semaine": s.week() - 1, "credits": 29, "gardees": [{"id": tom, "nom": tn}], "especes": [
		{"espece": "solanum_lycopersicum", "nom": "Tomates", "pluriel": "tomates", "unite": "kg", "plants": 1, "n": 12, "kg": 1.4, "montant": 1.4, "credits": 1,
			"plantes": [{"id": tom, "nom": tn, "n": 12, "kg": 1.4, "masse_g": 117.0, "prix": 1.0, "calibre": 1.17, "montant": 1.4}]},
		{"espece": "cucurbita_pepo", "nom": "Courgettes", "pluriel": "courgettes", "unite": "piece", "plants": 1, "n": 14, "kg": 0.0, "montant": 28.0, "credits": 28,
			"plantes": [{"id": tom, "nom": tn, "n": 14, "kg": 0.0, "masse_g": 250.0, "prix": 2.0, "calibre": 1.0, "montant": 28.0}]}]}
	scr.last_week = {"semaine": s.week() - 1, "titre": "Semaine test", "tmin": INF, "tmax": -INF, "lignes": [], "demandes": [], "genes": [], "vente": sale}
	scr._sale_details = false
	scr.go("bilan")
	await tree_ref.process_frame
	var vt: Node = scr.find_child("Bilan_Vente_Total", true, false)
	var calc: VBoxContainer = scr.find_child("Bilan_Vente_Calcul", true, false) as VBoxContainer
	check.call("vente: au bilan, « Vendu au Marché », le total et une ligne par espèce", vt != null and scr.find_child("Bilan_Vente_solanum_lycopersicum", true, false) != null and scr.find_child("Bilan_Vente_cucurbita_pepo", true, false) != null and (vt.get_child(1) as Label).text == "+29")
	var grid: GridContainer = scr.find_child("Bilan_Vente_Especes", true, false) as GridContainer
	var cells: Array = grid.get_children().map(func(n: Node) -> String: return (n as Label).text)
	check.call("vente: une ligne dit les planches, le poids ou les pièces, les crédits", cells == ["Tomates", "1 planche", "1,4 kg", "+1", "Courgettes", "1 planche", "14 courgettes", "+28"], str(cells))
	check.call("vente: les plantes gardées pour un concours sont nommées", (scr.find_child("Bilan_Vente_Gardees", true, false) as Label).text.contains(tn))
	check.call("vente: le calcul est plié", calc != null and not calc.get_parent().get_parent().visible)
	(scr.find_child("Bilan_Vente_Detail", true, false) as Button).pressed.emit()
	var c0: String = (calc.get_child(0) as Label).text
	var c1: String = (calc.get_child(1) as Label).text
	check.call("vente: « Voir le calcul » montre chaque plante (au kilo : nombre × masse ; à la pièce : nombre × prix)", calc.get_parent().get_parent().visible and c0.contains("12 tomates de 117 g = 1,4 kg × 1 crédit le kilo = 1,4") and c1.contains("14 courgettes × 2 crédits = 28"), c0 + " | " + c1)
	var card: Control = scr.find_child("Bilan_Carte", true, false) as Control
	check.call("vente: le bilan déplié tient dans l'écran", card.get_global_rect().end.y <= scr.get_viewport_rect().size.y and card.position.y >= 0.0, str(card.get_global_rect()))
	scr._sale_details = false
	scr._credits_shown = s.credits - 29
	scr._refresh()
	check.call("vente: en haut, les crédits montent et un « +29 » s'envole", scr.find_child("Atelier_Gain", true, false) != null and (scr.find_child("Atelier_Gain", true, false) as Label).text == "+29")
	check.call("vente: plus de bouton du Marché en haut", scr.find_child("Atelier_Marche", true, false) == null)
	# L'achat spécial, en cartes sous la vente.
	s.credits = 10
	s.bons = 0
	scr.last_week["credits_avant"] = 2
	scr._quick_bought.clear()
	scr.go("bilan")
	await tree_ref.process_frame
	var crow: Node = scr.find_child("Bilan_Achats_Cartes", true, false)
	var cids: Array = crow.get_children().map(func(n: Node) -> String: return String(n.name).trim_prefix("Bilan_Achat_")) if crow != null else []
	check.call("achats: au bilan, trois cartes : graines de saison, bon de modification, plant surprise", cids == ["saison", "modifier", "surprise"], str(cids))
	var cg: Button = scr.find_child("Bilan_Achat_saison", true, false) as Button
	var csu: Button = scr.find_child("Bilan_Achat_surprise", true, false) as Button
	var cmo: Button = scr.find_child("Bilan_Achat_modifier", true, false) as Button
	var price_of: Callable = func(bt: Button) -> String: return ((bt.find_child("Prix", true, false) as Node).get_child(1) as Label).text
	check.call("achats: « Achat spécial » au-dessus des cartes", (scr.find_child("Bilan_Achats", true, false).get_child(1).get_child(0) as Label).text.begins_with("ACHAT SP"))
	check.call("achats: le prix inscrit sur la carte, avec le symbole des crédits (le bon : « 15 + 1 » sachet)", price_of.call(cg) == "3" and price_of.call(cmo) == "15" and (cmo.find_child("Sachets", true, false) as Label).text == "+ 1" and price_of.call(csu) == "30")
	check.call("achats: « Nouveau » sur ce que la semaine rend abordable", cg.find_child("Nouveau", true, false) != null and csu.find_child("Nouveau", true, false) == null)
	check.call("achats: trop cher, la carte dit combien il manque", csu.disabled and (csu.find_child("Manque", true, false) as Label).text == "il manque 20")
	check.call("achats: un visuel peint sur chaque carte", [cg, cmo, csu].all(func(bt: Button) -> bool: return bt.find_child("Visuel", true, false) != null))
	var card2: Control = scr.find_child("Bilan_Carte", true, false) as Control
	check.call("achats: le bilan avec ses cartes tient dans l'écran", card2.get_global_rect().end.y <= scr.get_viewport_rect().size.y and card2.position.y >= 0.0, str(card2.get_global_rect()))
	var sse: String = String(s.season_seed()["espece"])
	var nz0: int = int(s.stock.get(sse, 0))
	cg.pressed.emit()
	await tree_ref.process_frame
	var cg2: Button = scr.find_child("Bilan_Achat_saison", true, false) as Button
	check.call("achats: un clic achète les graines de saison, le bilan reste ouvert", scr.place == "bilan" and s.credits == 7 and int(s.stock[sse]) == nz0 + 1 and cg2 != null and (cg2.find_child("Phrase", true, false) as Label).text == "acheté ! %d en stock" % (nz0 + 1), "%d %d" % [s.credits, int(s.stock[sse])])
	s.credits = 30
	var pool0: int = s.surprise_pool().size()
	scr._place_scene()
	(scr.find_child("Bilan_Achat_surprise", true, false) as Button).pressed.emit()
	await tree_ref.process_frame
	var csu2: Button = scr.find_child("Bilan_Achat_surprise", true, false) as Button
	check.call("achats: le plant surprise s'achète sur la carte et se dévoile", s.credits == 0 and s.surprise_pool().size() == pool0 - 1 and csu2 != null and (csu2.find_child("Phrase", true, false) as Label).text.begins_with("Surprise : "))
	s.credits = 15
	scr._place_scene()
	var cmo2: Button = scr.find_child("Bilan_Achat_modifier", true, false) as Button
	if not cmo2.disabled:
		cmo2.pressed.emit()
		await tree_ref.process_frame
		check.call("achats: le bon de modification s'achète et mène au labo, onglet Modifier", s.bons == 1 and s.credits == 0 and scr.place == "laboratoire" and scr.lab_tab == "modifier")
		s.bons = 0
	else:
		check.call("achats: le bon n'est grisé que sans crédits ou sans aucun sachet", s.seed_total() == 0)
	var keep_stock: Dictionary = s.stock.duplicate()
	for k: String in s.stock.keys():
		s.stock[k] = 0
	s.credits = 15
	scr._refresh()
	scr.go("bilan")
	await tree_ref.process_frame
	var cmo3: Button = scr.find_child("Bilan_Achat_modifier", true, false) as Button
	check.call("achats: sans aucun sachet, la carte du bon est désactivée, sans message", cmo3.disabled and cmo3.find_child("Manque", true, false) == null)
	s.stock = keep_stock
	scr._refresh()
	check.call("achats: plus de compteur de sachets en haut", scr.find_child("Atelier_Sachets", true, false) == null)
	s.credits = 12
	scr.go("grainotheque")
	scr.stock_group = "acheter"
	scr._fill_side()
	await tree_ref.process_frame
	check.call("achats: l'onglet Acheter de la grainothèque, sans plant surprise (exclusif au bilan)", scr.find_child("Achat_Surprise", true, false) == null and scr.find_child("Achat_malus_domestica", true, false) != null)
	var buy: Button = scr.find_child("Achat_malus_domestica", true, false) as Button
	var nm0: int = int(s.stock.get("malus_domestica", 0))
	var had_buy: bool = buy != null
	if had_buy:
		buy.pressed.emit()
	await tree_ref.process_frame
	check.call("achats: un clic achète le plant (10 crédits), la grainothèque le dit", had_buy and s.credits == 2 and int(s.stock["malus_domestica"]) == nm0 + 1 and scr.find_child("Achat_Reponse", true, false) != null, "%s cr %d stock %d→%d %s" % [str(had_buy), s.credits, nm0, int(s.stock.get("malus_domestica", 0)), scr.shop_msg])
	scr.stock_group = "graines"
	var topbar: Control = scr.find_child("Atelier_Haut", true, false) as Control
	check.call("atelier: la barre du haut tient dans l'écran (jusqu'au bouton Menu)", topbar.get_global_rect().end.x <= scr.get_viewport_rect().size.x - 8.0, str(topbar.get_global_rect()))
	scr.last_week = {}
	scr.go("atelier")
	scr._on_poi("journal")
	await tree_ref.process_frame
	check.call("atelier: le journal en fenêtre sur la planche du carnet", scr.place == "journal" and scr.modal.visible and scr.find_child("Journal_Pages", true, false) != null)
	# Retour de la vue 3D : l'atelier se rouvre sur la planche d'où on l'avait ouverte.
	Game.atelier_view = {"place": "simulateur", "zone": "", "sim_pick": scr.sim_pick, "lab_tab": scr.lab_tab, "lab_pick": scr.lab_pick, "arena_ed": scr.arena_ed}
	scr._restore_view()
	await tree_ref.process_frame
	check.call("atelier: au retour de la vue 3D, on retrouve la planche d'où on l'avait ouverte", scr.place == "simulateur" and Game.atelier_view.is_empty())
	scr._on_poi("journal")
	await tree_ref.process_frame
	var jfrom: String = scr._before_journal
	scr._close()
	await tree_ref.process_frame
	check.call("atelier: fermer le journal ramène à la planche d'où on l'a ouvert", scr.place == jfrom and scr.place != "journal", jfrom)
	scr.go("carte")
	await tree_ref.process_frame
	var icones_barre: Array = []
	for bn: String in ["Barre_demandes", "Barre_journal", "Barre_carte", "Barre_encyclo"]:
		var bb: Button = scr.find_child(bn, true, false) as Button
		icones_barre.append(bb.icon if bb != null else null)
	icones_barre.append(scr.back_button.icon)
	var icones_distinctes: Dictionary = {}
	for t: Variant in icones_barre:
		if t != null:
			icones_distinctes[t] = true
	check.call("atelier: les cinq boutons du bas ont chacun leur icône, toutes différentes", icones_distinctes.size() == 5, str(icones_distinctes.size()))
	check.call("atelier: la barre du bas, un seul bouton pour l'Atelier, sans grainothèque, simulateur ni gènes", scr.back_button.visible and not scr.back_button.disabled and not scr.pois.names_shown and scr.find_child("Barre_genes", true, false) == null and scr.find_child("Barre_simulateur", true, false) == null and scr.find_child("Barre_grainotheque", true, false) == null)
	check.call("atelier: l'écran courant est retenu dans la partie, et relu", String(s.ecran.get("place", "")) == "carte" and String(AtelierState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict()))).ecran.get("place", "")) == "carte")
	scr.go("atelier")
	await tree_ref.process_frame
	check.call("atelier: retour à l'atelier, plus de barre de raccourcis ; les noms des zones (labo, simulateur, grainothèque, gènes) écrits sur la planche", scr.place == "atelier" and not scr.side.visible and scr.back_button.disabled and scr.find_child("Atelier_Raccourcis", true, false) == null and scr.pois.names_shown and ["laboratoire", "simulateur", "grainotheque", "genes"].all(func(z: String) -> bool: return scr.pois.pois.any(func(q: Dictionary) -> bool: return q["id"] == z)))
	var clic_heros: InputEventMouseButton = InputEventMouseButton.new()
	clic_heros.button_index = MOUSE_BUTTON_LEFT
	clic_heros.pressed = true
	(scr.find_child("Atelier_Heros_Carl", true, false) as Control).gui_input.emit(clic_heros)
	await tree_ref.process_frame
	check.call("atelier: un clic sur le portrait de Carl mène à son domaine ; plus de boutons Line et Carl en bas", scr.place == "carl" and scr.find_child("Barre_line", true, false) == null and scr.find_child("Barre_carl", true, false) == null, scr.place)
	check.call("atelier: en haut, « Niveau N » et la jauge d'XP avec ses chiffres", scr.rank_caption.text.begins_with("Niveau ") and scr.rep_label.text.contains("XP") and scr.xp_bar != null)
	var rep_avant: int = s.reputation
	s.reputation = 1403
	scr._refresh()
	var seuil_suivant: int = s.level_threshold(s.level_index() + 1)
	check.call("atelier: au-delà du dernier rang, les niveaux continuent : « 1403 / seuil XP », jauge en partie remplie", s.level_index() > s.ranks().size() - 1 and seuil_suivant > 1403 and scr.rep_label.text == "1403 / %d XP" % seuil_suivant and scr.xp_bar.value > 0.0 and scr.xp_bar.value < scr.xp_bar.max_value and s.rank_title() == String((s.ranks()[s.ranks().size() - 1] as Dictionary)["titre"]), scr.rank_caption.text + " · " + scr.rep_label.text)
	s.reputation = rep_avant
	scr._refresh()
	scr.go("atelier")
	await tree_ref.process_frame
	scr.pois.poi_clicked.emit("simulateur")
	await tree_ref.process_frame
	check.call("atelier: la zone Simulateur de la planche y mène", scr.place == "simulateur", scr.place)
	scr.go("atelier")
	await tree_ref.process_frame
	scr._on_end_week()
	await tree_ref.process_frame
	var confirm: Button = scr.find_child("Confirmer_FinSemaine", true, false) as Button
	if confirm != null:
		confirm.pressed.emit()
		await tree_ref.process_frame
	check.call("atelier: Finir la semaine ouvre la planche du bilan", scr.place == "bilan" and scr.find_child("Bilan_Continuer", true, false) != null and s.week() == 14)
	scr.queue_free()
	Game.atelier = prev
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	await tree_ref.process_frame
	finished = true


## Le Parc des Vieux Arbres (§6.15) : des arbres fixes qui portent un trait rare, qu'on étudie (temps de Carl,
## trouvaille) et dont on récolte les graines (une variété ancienne, une fois par an), sans les simuler.
static func _parc(check: Callable) -> void:
	var t: AtelierState = AtelierState.new_game(4245)
	t.save_path = SAVE
	var trees: Array = t.old_trees()
	var open0: Array = (t.genes["ouverts"] as Array).duplicate()
	var all_ok: bool = trees.size() >= 3
	var rare_axes: Dictionary = {}
	var why: String = ""
	for a: Dictionary in trees:
		var id: String = String(a["id"])
		var sp: String = String(a["espece"])
		var axes: Array = t.heredity_axes(sp).map(func(x: Dictionary) -> String: return String(x["id"]))
		var rare: Array = t.old_tree_rare(id)
		var z: Dictionary = t.old_tree_values(id)
		var ok: bool = t.species_index(sp) >= 0 and not rare.is_empty() and not bool(t.distance(sp, z)["curiosite"])
		for k: String in rare:
			ok = ok and k in axes and not k in open0 and absf(float(z[k])) >= t.trouvaille_seuil()
			rare_axes[k] = true
		if not ok:
			why += "%s %s ; " % [id, str(rare)]
		all_ok = all_ok and ok
	check.call("parc: chaque vieil arbre porte au moins un trait rare marqué, fermé au départ, dans la borne de l'espèce", all_ok, why)
	check.call("parc: les vieux arbres portent au moins trois traits rares différents", rare_axes.size() >= 3, str(rare_axes.keys()))
	var t2: AtelierState = AtelierState.new_game(9999)
	check.call("parc: les valeurs d'un vieil arbre viennent des données (les mêmes dans toutes les parties)", t2.old_tree_values(String(trees[0]["id"])) == t.old_tree_values(String(trees[0]["id"])))
	check.call("parc: les vieux arbres ne sont pas des plantes de l'atelier (ni plantés, ni simulés)", t.live_plants().size() == 3 and t.sims.size() == 3 and t.live_plants(AtelierState.PARC).is_empty())
	var parc_place: Dictionary = t.map_place("parc")
	check.call("parc: sur la carte, le Parc mène à sa planche et s'ouvre dès le début", String(parc_place.get("planche", "")) == "parc" and not parc_place.has("a_venir") and t.place_open(parc_place))
	# Étudier un vieil arbre : du temps de Carl, une trouvaille.
	var id0: String = String(trees[0]["id"])
	var id1: String = String(trees[1]["id"])
	var carl0: int = t.time_left("Carl")
	var line0: int = t.time_left("Line")
	check.call("parc: on ne récolte pas les graines d'un arbre pas encore étudié", t.harvest_old(id0).contains("Étudie d'abord"))
	var st: String = t.study_old(id0)
	var k0: String = String(t.old_tree_rare(id0)[0])
	check.call("parc: étudier un vieil arbre coûte du temps de Carl, pas de Line", st == "" and t.old_tree_studied(id0) and t.time_left("Carl") == carl0 - t.cost("etudier") and t.time_left("Line") == line0, st)
	check.call("parc: l'étude fait trouver son trait rare, trouvé au Parc", t.is_found(k0) and String(t.genes["trouves"][k0].get("lieu", "")) == "parc" and String(t.genes["trouves"][k0].get("arbre", "")) == id0 and t.parc_releves().has(k0), str(t.genes["trouves"].get(k0, {})))
	check.call("parc: une étude compte pour le carnet et la première étude", t.etudes.size() == 1 and (t.genes["jalons"] as Dictionary).has("premiere_etude"))
	check.call("parc: un vieil arbre ne s'étudie qu'une fois", t.study_old(id0) != "")
	# Récolter des graines anciennes : seulement quand elles sont mûres (les glands à l'automne).
	check.call("parc: au printemps, les glands du chêne ne sont pas mûrs", not t.old_tree_seeds_ripe(id0) and t.harvest_old(id0).contains("pas mûres"), t.harvest_old_problem(id0))
	t.day = t.game_day(t.year_of(t.day), 280)
	t.used.clear()
	check.call("parc: début octobre, les glands sont mûrs", t.old_tree_seeds_ripe(id0) and t.harvest_old_problem(id0) == "", t.harvest_old_problem(id0))
	t.day = t.game_day(t.year_of(t.day), 10)
	var pin_ok: bool = t.old_tree_seeds_ripe("pin")
	t.day = t.game_day(t.year_of(t.day), 280)
	check.call("parc: la saison du pin passe le 1er janvier (mûr en janvier, pas en octobre)", pin_ok and not t.old_tree_seeds_ripe("pin"))
	# Une variété ancienne en sachets, la moitié des valeurs de l'arbre, une fois par an.
	var hv: String = t.harvest_old(id0)
	var v: Dictionary = t.old_variety(id0)
	var key: String = "%s@%d" % [String(v.get("espece", "")), int(v.get("id", 0))]
	var n: int = int(t.parc_cfg().get("sachets", 2))
	check.call("parc: récolter des graines anciennes, une variété ancienne en sachets", hv == "" and String(v.get("origine", "")) == "ancienne" and int(t.stock.get(key, 0)) == n and t.variety_origin(v).contains("Parc des Vieux Arbres"), hv)
	check.call("parc: la variété ancienne vaut la moitié des valeurs de l'arbre (pollinisation libre)", absf(float(v["z"][k0]) - 0.5 * float(t.old_tree_values(id0)[k0])) < 1e-6)
	check.call("parc: une seule récolte par an sur un arbre", t.harvest_old(id0).contains("cette année") and int(t.stock.get(key, 0)) == n)
	# Semer la variété ancienne, comme une autre variété.
	t.used.clear()
	var zone: String = "foret" if t.category(String(v["espece"])) in ["Feuillus", "Résineux"] else "verger"
	var sw: String = t.sow(zone, key)
	var kid: Dictionary = t.live_plants(zone)[-1] if not t.live_plants(zone).is_empty() else {}
	check.call("parc: la variété ancienne se sème (plant de pépinière) avec des valeurs autour de la variété", sw == "" and String(kid.get("variete", "")) == key and absf(float((kid["z"] as Dictionary).get(k0, 0.0)) - float(v["z"][k0])) < 3.0, sw)
	t.used.clear()
	t.study_old(id1)
	check.call("parc: deux vieux arbres étudiés, au moins deux traits relevés", t.parc_releves().size() >= 2, str(t.parc_releves().keys()))
	# Sauvegarde, puis l'année suivante : une nouvelle récolte remplit la même variété.
	var back: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	check.call("parc: études, relevés et récoltes relus", back.old_tree_studied(id0) and back.old_tree_studied(id1) and back.parc_releves().size() == t.parc_releves().size() and back.harvest_old_problem(id0).contains("cette année") and back.old_variety(id0)["id"] == v["id"])
	back.day += AtelierState.DAYS_PER_YEAR
	back.used.clear()
	var hv2: String = back.harvest_old(id0)
	check.call("parc: l'année suivante, une nouvelle récolte remplit la même variété", hv2 == "" and int(back.stock.get(key, 0)) == n + n - 1 and back.varietes.filter(func(x: Dictionary) -> bool: return String(x.get("origine", "")) == "ancienne").size() == 1 and back.old_tree_age(id0) == int(trees[0]["age"]) + 1, hv2)
	var old_save: Dictionary = t.to_dict()
	old_save.erase("parc")
	check.call("parc: une sauvegarde d'avant le Parc se relit", AtelierState.from_dict(JSON.parse_string(JSON.stringify(old_save))).parc_releves().is_empty())


## Les trois labos du récit (§6.15) : gestes, pas, borne, cadence, et le passage d'un labo au suivant.
static func _three_labs(check: Callable) -> void:
	var t: AtelierState = AtelierState.new_game(4243)
	t.save_path = SAVE
	var ids: Array = t.labs().map(func(l: Dictionary) -> String: return String(l["id"]))
	check.call("labos: trois labos, une partie neuve commence au labo de l'Atelier", ids == ["atelier", "station", "hesperides"] and t.labo == 0 and t.lab_name() == "Le labo de l'Atelier", str(ids))
	check.call("labos: l'Atelier étudie et croise, il ne modifie pas", t.lab_has("etudier") and t.lab_has("croiser") and not t.lab_has("modifier"))
	var ca: int = int(t.live_plants("verger")[0]["id"])
	t.etudes[str(ca)] = 0
	check.call("labos: l'éditeur de génome est fermé au labo de l'Atelier", t.edit_problem(ca).contains("ne modifie pas"), t.edit_problem(ca))
	(t.genes["trouves"] as Dictionary)["froid"] = {"plante": ca, "nom": "x", "j": 0, "valeur": 1.5}
	t.genes["points"] = 99
	check.call("labos: les traits trouvés ne s'ouvrent pas au labo de l'Atelier", t.open_trait("froid").contains("labo suivant") and not t.is_open("froid"))
	# Les objectifs du premier labo, remplis un à un.
	check.call("labos: cinq objectifs pour ouvrir le labo suivant, aucun fait", t.lab_goals().size() == 5 and not t.lab_ready() and t.lab_goals().all(func(g: Dictionary) -> bool: return not bool(g["fait"])))
	t.etudes[str(int(t.live_plants("verger")[1]["id"]))] = 0
	t.varietes.append({"id": 1, "espece": "prunus_avium", "nom": "Merisier Clairsève n°1", "z": {"precocite": 0.4}, "parents": [1, 2], "j": 0, "origine": "croisement"})
	(t.genes["jalons"] as Dictionary)["variete_en_fleur:Carl"] = {"j": 0}
	check.call("labos: trois objectifs sur cinq, pas encore", t.lab_goals().filter(func(g: Dictionary) -> bool: return bool(g["fait"])).size() == 3 and not t.lab_ready() and String(t.lab_goals()[0]["compte"]) == "2 / 2")
	t.done["sauge_juin"] = 0
	check.call("labos: sans inscription à l'Édition d'été, pas encore", not t.lab_ready())
	(t._contest_data()["engages"] as Dictionary)["100:ete:verger"] = true
	# Le carnet rempli au printemps : le deuxième labo attend sa saison (l'automne de l'an 1).
	t._check_lab()
	check.call("labos: carnet rempli au printemps, le deuxième labo attend l'automne", t.labo == 0 and (t.lab_waiting_until() >= t.game_day(100, 244) and t.lab_waiting_until() < t.game_day(100, 244) + 7 and (t.lab_waiting_until() - t.day) % 7 == 0), str(t.lab_waiting_until()))
	t.day = t.game_day(100, 240)
	var res: Dictionary = t.end_week()
	check.call("labos: tout est fait, la fin de semaine ouvre le deuxième labo et pose le choix B", t.labo == 1 and t.choice_pending() and String(res["labo"]).contains("deux lettres") and (t.lab_choice()["options"] as Array).size() == 2, String(res.get("labo", "")))
	check.call("labos: choix B, une voie inconnue est refusée", t.choose_voie("ailleurs") != "" and t.choice_pending())
	check.call("labos: choix B, le Conservatoire", t.choose_voie("conservatoire") == "" and not t.choice_pending() and t.voie == "conservatoire" and t.lab_name() == "Le labo du Conservatoire" and t.lab_art() == "atelier/labo_conservatoire" and t.journal.slice(-3).any(func(l: String) -> bool: return l.contains("le labo du Conservatoire ouvre ses portes")) and t.is_open("froid") and t.is_open("couleur_fleurs"))
	check.call("labos: choix B, une seule réponse", t.choose_voie("cooperative") != "" and t.voie == "conservatoire")
	var t2: AtelierState = AtelierState.from_dict(t.to_dict())
	check.call("labos: choix B gardé à la sauvegarde", t2.voie == "conservatoire" and t2.voie_choisie)
	var old_save: Dictionary = t.to_dict()
	old_save.erase("voie_choisie")
	old_save["voie"] = "cooperative"
	check.call("labos: une sauvegarde d'avant le choix B, au deuxième labo, garde la Coopérative", not AtelierState.from_dict(old_save).choice_pending() and AtelierState.from_dict(old_save).lab_name() == "Le labo de la Coopérative")
	# Le deuxième labo : un demi-cran, jusqu'à 2 écarts-types, une modification par semaine.
	t.used.clear()
	t.credits = 100
	# Le labo modifie un sachet : des graines gardées sur le merisier étudié (hors du geste : il n'a pas fleuri en mars).
	var tk: String = AtelierState.variety_key(t._seed_variety_for(ca))
	t.stock[tk] = 5
	var tz: Dictionary = t.variety(tk)["z"]
	tz["fruits"] = 1.8
	check.call("labos: le labo refuse une plante, il accepte un sachet", t.edit(ca, "fruits", 1.0).contains("graines") and t.edit_seed_problem(tk) == "", t.edit_seed_problem(tk))
	var e1: String = t.edit_seed(tk, "fruits", 1.0)
	check.call("labos: au deuxième labo, un demi-cran borné à 2 écarts-types", e1 == "" and absf(float(t.varietes[-1]["z"]["fruits"]) - 2.0) < 1e-4, e1)
	t.used.clear()
	check.call("labos: une seule modification par semaine au deuxième labo", t.edit_seed_problem(tk).contains("semaine prochaine") and t.edits_left() == 0, t.edit_seed_problem(tk))
	t.modifs.clear()
	tz["fruits"] = 0.0
	check.call("labos: le pas du deuxième labo est un demi-cran", absf(float(t.edit_seed_preview(tk, "fruits", -1.0)["fruits"]) + 0.5) < 1e-4)
	tz["fruits"] = 2.0
	check.call("labos: à la borne du deuxième labo, plus loin est impossible", t.edit_seed(tk, "fruits", 1.0).contains("plus loin"))
	# Le passage au troisième labo, puis tout le labo : un cran, au-delà de l'espèce, deux par semaine.
	t.plants.append({"id": 999, "lieu": "verger", "espece": "prunus_avium", "variete": "prunus_avium@%d" % int(t.varietes[-1]["id"]), "retiree": true, "slot": -1, "z": {}})
	t.varietes.append({"id": t.varietes.size() + 1, "espece": "prunus_avium", "nom": "x", "z": {"vigueur": 1.6}, "parents": [1, 2], "j": 0, "origine": "croisement"})
	# Le carnet du Conservatoire : des traits relevés sur les vieux arbres du Parc, une variété ancienne semée, une
	# variété marquée sur une couleur ou le port pleureur.
	check.call("labos: carnet du Conservatoire, cinq objectifs, la vigueur marquée ne compte pas", t.lab_goals().size() == 5 and not bool(t.lab_goals()[4]["fait"]) and String(t.lab_goals()[1]["texte"]).contains("vieux arbres du Parc") and String(t.lab_goals()[2]["texte"]).contains("variété ancienne"))
	# Les traits des vieux arbres déjà trouvés sur un arbre du verger : ils ne comptent pas pour le Parc...
	for a: Dictionary in t.old_trees():
		for k: String in t.old_tree_rare(String(a["id"])):
			(t.genes["trouves"] as Dictionary)[k] = {"plante": ca, "lieu": "verger", "nom": "x", "j": t.day}
	check.call("labos: carnet du Conservatoire, un trait trouvé au verger ne compte pas pour le Parc", String(t.lab_goals()[1]["compte"]) == "0 / 2", str(t.lab_goals()[1]))
	# ... mais étudier deux vieux arbres les relève quand même : le carnet ne se bloque pas.
	var trees: Array = t.old_trees()
	t.used.clear()
	var so: String = t.study_old(String(trees[0]["id"])) + t.study_old(String(trees[1]["id"]))
	check.call("labos: carnet du Conservatoire, deux vieux arbres étudiés relèvent deux traits, même déjà trouvés", so == "" and bool(t.lab_goals()[1]["fait"]), so + str(t.lab_goals()[1]))
	check.call("labos: carnet du Conservatoire, pas encore de variété ancienne semée", not bool(t.lab_goals()[2]["fait"]))
	t.used.clear()
	t.day = t.game_day(t.year_of(t.day) + (1 if t.doy() > 280 else 0), 280)
	var hv: String = t.harvest_old(String(trees[0]["id"]))
	var anc: Dictionary = t.old_variety(String(trees[0]["id"]))
	var anc_key: String = "%s@%d" % [String(anc.get("espece", "")), int(anc.get("id", 0))]
	var anc_zone: String = "foret" if t.category(String(anc.get("espece", ""))) in ["Feuillus", "Résineux"] else "verger"
	var sw: String = t.sow(anc_zone, anc_key)
	check.call("labos: carnet du Conservatoire, semer une variété ancienne la fait revivre", hv == "" and sw == "" and bool(t.lab_goals()[2]["fait"]), hv + sw)
	t.varietes.append({"id": t.varietes.size() + 1, "espece": "prunus_avium", "nom": "y", "z": {"couleur_fleurs": -1.7}, "parents": [1, 2], "j": 0, "origine": "croisement"})
	check.call("labos: carnet du Conservatoire rempli", t.lab_ready(), str(t.lab_goals()))
	# Le carnet de la Coopérative : des tomates modifiées, des ventes au Marché depuis l'ouverture du labo, une variété
	# marquée sur les fruits.
	t.voie = "cooperative"
	var goals_c: Array = t.lab_goals()
	check.call("labos: carnet de la Coopérative, quatre objectifs, ni tomates modifiées, ni ventes", goals_c.size() == 4 and not bool(goals_c[0]["fait"]) and not bool(goals_c[2]["fait"]) and not bool(goals_c[3]["fait"]) and not t.lab_ready(), str(goals_c))
	t.ventes.append({"j": t.labo_debut - 1, "espece": "solanum_lycopersicum", "n": 40, "credits": 80})
	check.call("labos: une vente d'avant l'ouverture du labo ne compte pas", t.lab_goals()[2]["compte"] == "0 / 50", str(t.lab_goals()[2]))
	t.ventes.append({"j": t.labo_debut, "espece": "solanum_lycopersicum", "n": 25, "credits": 50})
	t.varietes.append({"id": t.varietes.size() + 1, "espece": "solanum_lycopersicum", "nom": "t", "z": {"fruits": 0.5}, "parents": [1], "j": 0, "origine": "edition"})
	t.varietes.append({"id": t.varietes.size() + 1, "espece": "prunus_avium", "nom": "z", "z": {"fruits": 1.6}, "parents": [1, 2], "j": 0, "origine": "croisement"})
	check.call("labos: carnet de la Coopérative rempli", t.lab_ready(), str(t.lab_goals()))
	t.voie = "conservatoire"
	check.call("labos: les objectifs du deuxième labo sont faits", t.lab_ready(), str(t.lab_goals()))
	t._check_lab()
	check.call("labos: le Jardin des Hespérides attend l'été de l'an 2", t.labo == 1 and (t.lab_waiting_until() >= t.game_day(101, 152) and t.lab_waiting_until() < t.game_day(101, 152) + 7 and (t.lab_waiting_until() - t.day) % 7 == 0))
	t.day = t.game_day(101, 152)
	t._check_lab()
	check.call("labos: le labo du Jardin des Hespérides, le dernier", t.labo == 2 and t.is_last_lab() and t.lab_goals().size() == 4 and not t.lab_ready() and not t.acte3_ready())
	t.used.clear()
	t.modifs.clear()
	tz["fruits"] = 2.9
	var e3: String = t.edit_seed(tk, "fruits", 1.0)
	check.call("labos: au dernier labo, un cran au-delà de l'espèce (curiosité)", e3 == "" and absf(float(t.varietes[-1]["z"]["fruits"]) - 3.9) < 1e-4 and bool(t.varietes[-1]["curiosite"]), e3)
	t.used.clear()
	check.call("labos: deux modifications par semaine au dernier labo", t.edits_left() == 1 and t.edit_seed_problem(tk) == "", t.edit_seed_problem(tk))
	# Sauvegarde, et une partie d'avant les labos placée selon ses réussites.
	var back: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	check.call("labos: le labo, la voie et la cadence sont relus", back.labo == 2 and back.voie == "conservatoire" and back.edits_left() == t.edits_left())
	var old: Dictionary = t.to_dict()
	old.erase("labo")
	check.call("labos: une partie d'avant les labos, avec des génomes modifiés, a l'éditeur", AtelierState.from_dict(JSON.parse_string(JSON.stringify(old))).lab_has("modifier"))
	var fresh: Dictionary = AtelierState.new_game(4244).to_dict()
	fresh.erase("labo")
	check.call("labos: une partie d'avant les labos, sans rien fait, commence à l'Atelier", AtelierState.from_dict(JSON.parse_string(JSON.stringify(fresh))).labo == 0)


## Le Marché : chaque fin de semaine, ce qui est mûr est cueilli et vendu (nombre × prix × calibre) ; rien n'est
## payé deux fois ; une partie relue vend la même chose ; une partie d'avant garde la valeur de sa cagette.
static func _market(check: Callable) -> void:
	var m: AtelierState = AtelierState.new_game(4245)
	m.save_path = SAVE
	var tom: String = "solanum_lycopersicum"
	var lettuce: String = "lactuca_sativa"
	var e1: String = m.sow("potager", tom)
	m.used.clear()
	var e2: String = m.sow("potager", lettuce)
	var tid: int = int(m.live_plants("potager")[0]["id"])
	var lid: int = int(m.live_plants("potager")[1]["id"])
	check.call("marché: plus de bouton Récolter, on ne cueille pas à la main", e1 == "" and e2 == "" and not m.actions_for(m.plant(tid)).any(func(a: Array) -> bool: return String(a[0]) == "recolter") and m.act(tid, "recolter") != "", e1 + e2)
	var sold: Dictionary = {}
	var cr_sales: int = 0
	var cr_before: int = m.credits
	var again_empty: bool = true
	var mid: Dictionary = {}
	var mid_fr: float = -1.0
	var mid_w: int = -1
	var week_cr: Array = []
	var rows_ok: bool = true
	var kg_ok: bool = true
	var dup_lines: Array = []
	var w: int = 0
	while w < 34:
		m.used.clear()
		var r: Dictionary = m.end_week()
		w += 1
		var v: Dictionary = r["vente"]
		if (v["gardees"] as Array).is_empty():
			for row0: Dictionary in v["especes"]:
				var nm0: String = ContestEdition.common_name(String(row0["espece"]))
				for l0: String in r["lignes"]:
					if l0.begins_with(nm0 + " : ") and l0.ends_with(" fruits mûrs"):
						dup_lines.append(l0)
		var sum: int = 0
		for row: Dictionary in v["especes"]:
			var k: String = String(row["espece"])
			sold[k] = int(sold.get(k, 0)) + int(row["n"])
			sum += int(row["credits"])
			rows_ok = rows_ok and int(row["credits"]) == roundi(float(row["montant"])) and int(row["plants"]) == (row["plantes"] as Array).size()
			for pl: Dictionary in row["plantes"]:
				if String(row["unite"]) == "kg":
					kg_ok = kg_ok and is_equal_approx(float(pl["kg"]), float(pl["n"]) * float(pl["masse_g"]) / 1000.0) and is_equal_approx(float(pl["montant"]), float(pl["kg"]) * float(pl["prix"]))
				else:
					kg_ok = kg_ok and is_equal_approx(float(pl["montant"]), float(pl["n"]) * float(pl["prix"]))
		rows_ok = rows_ok and sum == int(v["credits"])
		cr_sales += int(v["credits"])
		week_cr.append(int(v["credits"]))
		if not (v["especes"] as Array).is_empty():
			# Le même jour, une deuxième vente ne trouve plus rien : les lits sont cueillis, les arbres ont noté.
			again_empty = again_empty and (m._sell_week()["especes"] as Array).is_empty()
			if mid.is_empty() and sold.has(tom):
				mid = JSON.parse_string(JSON.stringify(m.to_dict()))
				mid_fr = float(m.sims[tid].get_bed_info().get("fruits_m2", -1.0))
				mid_w = w
	check.call("marché: au fil de la saison, les tomates, la laitue et les cerises du verger sont vendues", int(sold.get(tom, 0)) > 0 and int(sold.get(lettuce, 0)) > 0 and int(sold.get("prunus_avium", 0)) > 0, str(sold))
	check.call("marché: rien n'est vendu deux fois le même jour", again_empty)
	check.call("marché: une ligne par espèce, arrondie au crédit ; le total de la semaine est leur somme", rows_ok)
	check.call("marché: au kilo, poids = nombre × masse d'un fruit × prix du kilo ; à la pièce, nombre × prix", kg_ok)
	check.call("bilan: une plante vendue n'a plus sa ligne « N fruits mûrs » (la vente la dit)", dup_lines.is_empty(), str(dup_lines))
	check.call("marché: les crédits des ventes sont ceux des bilans, et le Marché les compte", m.market_earnings_since(0) == cr_sales and cr_sales > 0 and m.credits >= cr_before + cr_sales, "%d / %d" % [m.market_earnings_since(0), cr_sales])
	check.call("marché: la vente s'écrit au journal et au bilan", m.journal.any(func(l: String) -> bool: return l.contains("vendu au Marché")))
	var cherry: Dictionary = m.live_plants("verger").filter(func(p: Dictionary) -> bool: return String(p["espece"]) == "prunus_avium")[0]
	var cherry_n: int = 0
	for v: Dictionary in m.ventes:
		for row: Dictionary in v.get("especes", []):
			for l: Dictionary in row["plantes"]:
				if int(l["id"]) == int(cherry["id"]):
					cherry_n += int(l["n"])
	check.call("marché: un arbre vend sa charge de fruits mûrs une fois dans l'année", cherry_n > 0 and int((cherry.get("vendu", {}) as Dictionary).get(str(m.year_of(m.day)), 0)) == cherry_n, "%d / %s" % [cherry_n, str(cherry.get("vendu", {}))])
	check.call("marché: la laitue est cueillie entière, une fois", m.plant(lid)["actions"].filter(func(a: Dictionary) -> bool: return String(a["a"]) == "recolter").size() == 1)
	# Relue au milieu de la saison (juste après une vente de tomates) : la même suite de ventes.
	check.call("marché: une partie relue après une cueillette, les lits sont les mêmes", not mid.is_empty())
	if not mid.is_empty():
		var a: AtelierState = AtelierState.from_dict(mid)
		var same: bool = is_equal_approx(float(a.sims[tid].get_bed_info().get("fruits_m2", -2.0)), mid_fr)
		var ca: Array = []
		for i: int in mini(4, week_cr.size() - mid_w):
			a.used.clear()
			ca.append(int((a.end_week()["vente"] as Dictionary)["credits"]))
		check.call("marché: relue, la partie a les mêmes lits et vend les mêmes fruits les semaines suivantes", same and ca == week_cr.slice(mid_w, mid_w + ca.size()) and ca.size() > 0, "%s / %s" % [str(ca), str(week_cr.slice(mid_w, mid_w + 4))])
	# Le calibre : une lignée aux plus gros fruits vend plus cher chaque fruit ; une espèce sans masse de fruit : 1.
	var c: AtelierState = AtelierState.new_game(4246)
	c.sow("potager", tom)
	var cid: int = int(c.live_plants("potager")[0]["id"])
	var cal0: float = c.plant_calibre(cid)
	c.plant(cid)["z"] = {"fruits": 2.0}
	var cal1: float = c.plant_calibre(cid)
	check.call("marché: le calibre suit le génome (trait Fruits), borné", is_equal_approx(cal0, 1.0) or absf(cal0 - 1.0) < 0.3)
	check.call("marché: des tomates plus grosses (trait Fruits +2) se vendent plus cher", cal1 > cal0 and cal1 <= float(c.market().get("calibre_max", 2.0)), "%s → %s" % [cal0, cal1])
	check.call("marché: une espèce que le Marché n'achète pas ne se vend pas", not c.market_buys("quercus_robur") and c.market_buys(tom) and c.plant_sale_text(-1) == "")
	var ps: Dictionary = c.plant_sale(cid)
	var st: String = c.plant_sale_text(cid)
	check.call("marché: des tomates au kilo ; une lignée aux plus gros fruits pèse plus (le génome) au même prix du kilo", bool(ps["kg"]) and float(ps["masse_g"]) > 110.0 and is_equal_approx(float(ps["prix"]), c.market_base_price(tom)) and st.contains("117 g") and st.contains("de plus") and st.contains("le kilo"), st)
	c.sow("potager", "cucurbita_pepo")
	var zid: int = int(c.live_plants("potager")[-1]["id"])
	c.plant(zid)["z"] = {"fruits": 2.0}
	var pz: Dictionary = c.plant_sale(zid)
	check.call("marché: des courgettes à la pièce, payées plus cher quand la lignée les fait plus grosses", not bool(pz["kg"]) and float(pz["prix"]) > c.market_base_price("cucurbita_pepo") and c.plant_sale_text(zid).contains("pièce"), c.plant_sale_text(zid))
	check.call("marché: les poids s'écrivent en grammes sous le kilo, en kilos au-dessus", AtelierState.weight_text(0.3) == "300 g" and AtelierState.weight_text(4.26) == "4,3 kg" and AtelierState.weight_text(2.0) == "2 kg")
	# Une partie d'avant : sa cagette est vendue au prix d'un fruit au chargement.
	var old: Dictionary = c.to_dict()
	old["cagette"] = {tom: 25}
	old["vente_reste"] = 0.4
	var ob: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(old)))
	check.call("marché: une partie d'avant, la cagette est vendue au chargement (25 tomates de 100 g à 1 crédit le kilo, et le reste)", ob.credits == c.credits + 3, "%d / %d" % [ob.credits, c.credits])
	var back: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	check.call("marché: ventes relues", back.ventes.size() == m.ventes.size() and back.market_earnings_since(0) == m.market_earnings_since(0))


## Les concours joués avec les plantes de l'atelier : un concours par édition, thème du lieu (condition) et
## thème du jury (tiré chaque année) ; inscriptions, jury au jour exact, Haute-Culture sous la même météo, choix de
## la plante présentée, notes, récompenses, sauvegarde.
## La boutique (§6.16) : sachets et plants des espèces déjà eues, plant surprise d'une espèce jamais eue.
static func _shop(check: Callable) -> void:
	var a: AtelierState = AtelierState.new_game(4245)
	a.save_path = SAVE
	var seen: Array = a.discovered_species()
	var pool: Array = a.surprise_pool()
	check.call("boutique: les espèces de départ sont découvertes, pas dans le plant surprise", "solanum_lycopersicum" in seen and "prunus_avium" in seen and not pool.has("solanum_lycopersicum") and pool.size() >= 20, "%d vues, %d à découvrir" % [seen.size(), pool.size()])
	var cats: Array = []
	for l: Dictionary in (a.cfg.get("lieux", {}) as Dictionary).values():
		cats.append_array(l.get("categories", []))
	check.call("boutique: un plant surprise va dans un lieu de l'atelier", pool.all(func(x: String) -> bool: return a.category(x) in cats))
	a.credits = 30
	var e0: String = a.buy_seed("solanum_lycopersicum")
	check.call("boutique: à la grainothèque, un sachet de tomate coûte 4 crédits", e0 == "" and a.credits == 26 and int(a.stock["solanum_lycopersicum"]) == 3, e0)
	var e1: String = a.buy_seed("malus_domestica")
	check.call("boutique: à la grainothèque, un plant de pommier coûte 10 crédits", e1 == "" and a.credits == 16 and int(a.stock["malus_domestica"]) == 2, e1)
	check.call("boutique: une espèce jamais eue ne s'achète pas en sachet", a.buy_seed(String(pool[0])) != "" and a.credits == 16)
	# Achat spécial du bilan.
	var ids: Array = a.shop_offers().map(func(o: Dictionary) -> String: return String(o["id"]))
	check.call("boutique: achat spécial, graines de saison et plant surprise (pas de bon au premier labo)", ids == ["saison", "surprise"], str(ids))
	check.call("boutique: la date de semis vient du moteur", a.sowing_doy("solanum_lycopersicum") == 121 and a.sowing_doy("lactuca_sativa") == 91 and a.sowing_doy("malus_domestica") == 0)
	var ss: Dictionary = a.season_seed()
	check.call("boutique: graines de saison, l'espèce déjà eue semée le plus tôt (laitue, le 1er avril, début mars)", String(ss.get("espece", "")) == "lactuca_sativa" and String(ss.get("phrase", "")) == "laitue, à semer le 1er avril", str(ss))
	check.call("boutique: les graines de saison ne font pas découvrir d'espèce (épinard, semé le 1er mars, jamais eu)", not "spinacia_oleracea" in a.discovered_species())
	var o0: Dictionary = a.shop_offers()[0]
	check.call("boutique: les graines de saison coûtent moins cher qu'à la grainothèque", int(o0["prix"]) == 3 and a.seed_price("lactuca_sativa") == 4)
	var nl: int = int(a.stock.get("lactuca_sativa", 0))
	var rs: Dictionary = a.buy_special("saison")
	check.call("boutique: acheter les graines de saison donne un sachet", String(rs.get("espece", "")) == "lactuca_sativa" and a.credits == 13 and int(a.stock["lactuca_sativa"]) == nl + 1, str(rs))
	a.day += 7 * 4  # fin mars : la laitue (1er avril) se sème maintenant
	check.call("boutique: à une semaine de la date, « à semer maintenant »", String(a.season_seed().get("phrase", "")) == "laitue, à semer maintenant", str(a.season_seed()))
	a.day += 7 * 3  # mi-avril : la laitue est passée de moins de 21 jours, elle reste de saison
	check.call("boutique: passée de peu, la date reste de saison", String(a.season_seed().get("espece", "")) == "lactuca_sativa", str(a.season_seed()))
	a.day -= 7 * 7
	check.call("boutique: pas de plant surprise sans les crédits", a.buy_special("surprise").has("erreur") and a.credits == 13)
	check.call("boutique: le plant surprise coûte 30 crédits ; la modification 20 au labo, 15 en bon", a.surprise_price() == 30 and int(a.cfg.get("prix_modification", 0)) == 20 and a.special_price("modifier") == 15)
	a.credits = 30
	var r: Dictionary = a.buy_special("surprise")
	var es: String = String(r.get("espece", ""))
	check.call("boutique: le plant surprise donne une espèce jamais eue, qui rejoint la grainothèque", es in pool and a.credits == 0 and int(a.stock.get(es, 0)) == 1 and es in a.discovered_species() and a.surprise_pool().size() == pool.size() - 1, es)
	var b: AtelierState = AtelierState.new_game(4245)
	b.credits = 40
	check.call("boutique: le tirage du plant surprise est le même pour la même partie", String(b.buy_surprise().get("espece", "")) == es)
	# Le bon de modification : moins cher au bilan, il paie la modification au labo.
	a.labo = a.labs().size() - 1
	ids = a.shop_offers().map(func(o: Dictionary) -> String: return String(o["id"]))
	check.call("boutique: avec l'éditeur de génome, le bon de modification", ids == ["saison", "modifier", "surprise"], str(ids))
	a.credits = 30
	var rb: Dictionary = a.buy_special("modifier")
	check.call("boutique: un bon coûte 15 crédits ; au labo, la modification ne coûte plus rien", not rb.has("erreur") and a.credits == 15 and a.bons == 1 and a.edit_price() == 0, str(rb))
	check.call("boutique: un seul bon en attente", a.buy_special("modifier").has("erreur") and a.credits == 15)
	a.save()
	var a2: AtelierState = AtelierState.load_game(SAVE)
	check.call("boutique: les achats sont gardés au rechargement", a2 != null and int(a2.stock.get(es, 0)) == 1 and a2.credits == 15 and a2.bons == 1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


## L'Auberge (§6.18) : les envies d'Ali, servies par une plante de l'atelier en fleur, sans récolte.
static func _auberge(check: Callable) -> void:
	var a: AtelierState = AtelierState.new_game(4245)
	a.save_path = SAVE
	check.call("auberge: les espèces des fleurs jaunes comestibles, la courgette en tête ; pas la tomate (ses fleurs ne se mangent pas)", "cucurbita_pepo" in a.envie_species("fleurs_jaunes") and not "solanum_lycopersicum" in a.envie_species("fleurs_jaunes"), str(a.envie_species("fleurs_jaunes")))
	check.call("auberge: un arbre fruitier en fleur : le merisier, le pommier, pas la courgette", "prunus_avium" in a.envie_species("verger_en_fleur") and "malus_domestica" in a.envie_species("verger_en_fleur") and not "cucurbita_pepo" in a.envie_species("verger_en_fleur"))
	check.call("auberge: pas d'envie avant la première visite", a.envies.is_empty() and a._check_envies().is_empty())
	a.open_auberge()
	check.call("auberge: Ali se présente, deux envies, chacune avec au moins une espèce possible", a.auberge_vue and a.envies.size() == 2 and a.envies.all(func(x: Dictionary) -> bool: return not a.envie_species(String(x["id"])).is_empty()) and String(a.envies[0]["id"]) != String(a.envies[1]["id"]), str(a.envies))
	var h: Dictionary = a.envie_hint("fleurs_jaunes")
	check.call("auberge: la piste, les espèces connues qui conviennent et combien restent à découvrir", "cucurbita_pepo" in h["connues"] and int(h["inconnues"]) + (h["connues"] as Array).size() == a.envie_species("fleurs_jaunes").size(), str(h))
	# Une courgette semée : quand elle fleurit, Ali prend l'envie au passage, sans récolte.
	a.envies = [{"id": "fleurs_jaunes", "debut": a.day, "fin": a.day + 400}]
	a.day = 7 * 8  # fin avril : la courgette se sème
	a.sow("potager", "cucurbita_pepo")
	var cr0: int = a.credits
	var rep0: int = a.reputation
	var served: Array = []
	var w: int = 0
	while w < 20 and served.is_empty():
		a.used.clear()
		var r: Dictionary = a.end_week()
		served = (r["demandes"] as Array).filter(func(t: String) -> bool: return t.begins_with("Ali est passé"))
		w += 1
	check.call("auberge: la courgette en fleur sert l'envie de fleurs jaunes : crédits, réputation, une recette", not served.is_empty() and a.credits >= cr0 + 40 and a.reputation >= rep0 + 15 and a.recettes.size() == 1 and String(a.recettes[0]["nom"]) == "Beignets de fleurs de courgette", "%d semaines, %s" % [w, str(served)])
	check.call("auberge: l'envie servie est remplacée par une autre", a.envies.size() == 2 and a.envies.all(func(x: Dictionary) -> bool: return String(x["id"]) != "fleurs_jaunes" or int(x["debut"]) > 0))
	# Une envie dont la fenêtre est passée s'en va.
	a.envies = [{"id": "fleurs_roses", "debut": 0, "fin": 1}]
	var lines: Array = a._check_envies()
	check.call("auberge: une envie passée s'en va, Ali en a une autre", lines.size() == 1 and String(lines[0]).contains("pas eu") and a.envies.size() == 2 and not a.envies.any(func(x: Dictionary) -> bool: return int(x["fin"]) == 1), str(lines))
	a.save()
	var a2: AtelierState = AtelierState.load_game(SAVE)
	check.call("auberge: envies et recettes gardées au rechargement", a2 != null and a2.auberge_vue and a2.envies.size() == 2 and a2.recettes.size() == 1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


static func _contests(check: Callable) -> void:
	var t: AtelierState = AtelierState.new_game(4)
	t.save_path = SAVE
	var es: Array = t.contest_entries()
	var ed_ids: Dictionary = {}
	for e: Dictionary in es:
		ed_ids[String(e["edition"]["id"])] = true
	check.call("concours: au début, la Fête des semis et l'Édition d'été, ouvertes aux inscriptions", ed_ids.keys().size() == 2 and ed_ids.has("ete") and ed_ids.has("fete_semis") and es.all(func(e: Dictionary) -> bool: return String(e["etat"]) == "inscriptions"), str(ed_ids.keys()))
	var ete: Dictionary = es.filter(func(e: Dictionary) -> bool: return String(e["edition"]["id"]) == "ete" and String(e["categorie"]["id"]) == "concours")[0]
	var tir: Callable = func(ed: Dictionary) -> Dictionary:
		var cs: Array = (ed["categories"] as Array).filter(func(c: Dictionary) -> bool: return bool(c.get("tirage", false)))
		return cs[0] if not cs.is_empty() else {}
	var vk: String = String(ete["cle"])
	var cat: Dictionary = ete["categorie"]
	var fam: Dictionary = cat.get("famille", {})
	var crit: Dictionary = cat.get("critere", {})
	check.call("concours: l'édition tire une carte Famille et une carte Critère", not fam.is_empty() and not crit.is_empty() and String(cat["titre"]).contains(String(fam["titre"])), String(cat.get("titre", "")))
	check.call("concours: le tirage est le même à chaque fois", t.resolve_cat(int(ete["annee"]), ete["edition"], tir.call(ete["edition"]))["titre"] == cat["titre"])
	check.call("concours: le critère tiré est permis par la famille", not String(crit["id"]) in (fam.get("exclut", []) as Array))
	# Les paquets des lieux, sur 40 années : jamais une carte retirée par le lieu, ni une paire exclue.
	var ok_decks: bool = true
	var seen_f: Dictionary = {}
	for ed: Dictionary in t.contest_cfg()["editions"]:
		var c0: Dictionary = tir.call(ed)
		if c0.is_empty():
			continue
		for yy: int in range(100, 140):
			var dr: Dictionary = t.draw_cards(yy, ed, c0)
			var fi: String = String(dr["famille"]["id"])
			var ci: String = String(dr["critere"]["id"])
			seen_f[fi] = true
			if fi in (c0["exclut"] as Array) or ci in (c0["exclut"] as Array) or ci in (dr["famille"].get("exclut", []) as Array):
				ok_decks = false
			for pr: Array in c0.get("paires_exclues", []):
				if String(pr[0]) == fi and String(pr[1]) == ci:
					ok_decks = false
	check.call("concours: les tirages respectent les paquets des lieux et les familles", ok_decks)
	check.call("concours: plusieurs familles sortent au fil des ans", seen_f.size() >= 4, str(seen_f.keys()))
	var hiver: Dictionary = (t.contest_cfg()["editions"] as Array).filter(func(e: Dictionary) -> bool: return String(e["id"]) == "hiver")[0]
	check.call("concours: Montcimes, au printemps, retire les rosiers et le potager de son paquet, pas les fruitiers", not t.deck(tir.call(hiver), "familles").any(func(c: Dictionary) -> bool: return String(c["id"]) in ["rosiers", "potager"]) and t.deck(tir.call(hiver), "familles").any(func(c: Dictionary) -> bool: return String(c["id"]) == "fruitiers") and int(tir.call(hiver)["jour_jury"]) > 120)
	check.call("concours: les sauges ne concourent pas aux plus gros légumes", not t.criteria_for(tir.call(ete["edition"]), t.card("familles", "sauges")).any(func(c: Dictionary) -> bool: return String(c["id"]) == "calibre"))
	check.call("concours: la famille des sauges, ce sont les espèces salvia_", t.family_species(t.card("familles", "sauges")).all(func(x: String) -> bool: return x.begins_with("salvia_")) and t.family_species(t.card("familles", "sauges")).size() >= 10)
	# Des plantes de la famille tirée pour s'inscrire (le verger de départ n'en est pas toujours).
	var esp: Array = cat.get("especes", [])
	if not esp.is_empty():
		for k: int in 3:
			t._add_plant("verger", String(esp[0]), 60 + k, 3, -1, t.draw_values(String(esp[0]), "", 60 + k))
	var all_plants: Array = t.contest_eligible(cat)
	check.call("concours: les plantes de la famille tirée peuvent s'inscrire, et elles seules", all_plants.size() >= 3 and (esp.is_empty() or all_plants.all(func(p: Dictionary) -> bool: return String(p["espece"]) in esp)))
	var trees: Array = all_plants.slice(0, 3)
	for p: Dictionary in trees:
		t.contest_toggle(vk, int(p["id"]))
	check.call("concours: trois plantes inscrites", t.contest_registered(vk).size() == 3)
	t.contest_toggle(vk, int(trees[0]["id"]))
	check.call("concours: un deuxième clic désinscrit", t.contest_registered(vk).size() == 2)
	t.contest_toggle(vk, int(trees[0]["id"]))
	# Haute-Culture pousse sous la météo de la partie : une plante de l'atelier, même espèce, graine et âge, fleurit pareil.
	var r0: Dictionary = t.rival_entries(cat)[0]
	var g0: int = int(t.rival_seeds(cat, r0)[0])
	var twin: Dictionary = t._add_plant("verger", String(r0["espece"]), g0, int(r0.get("age", 0)), -1, t.draw_values(String(r0["espece"]), "", g0))
	var jury_day: int = int(ete["jour"])
	# Avancer jusqu'au jury, jour par jour, comme la semaine (les semaines entières, puis le reste).
	var guard: int = 0
	while t.day + 7 < jury_day and guard < 60:
		t.used.clear()
		t.end_week()
		guard += 1
	var twin_sim: TreeSim = t.sims[int(twin["id"])]
	twin_sim.advance_days(float(jury_day - t.day))
	var rs: TreeSim = t.rival_sim(cat, t.year_of(jury_day), g0, r0)
	check.call("concours: Haute-Culture pousse sous la même météo que l'atelier (température du jour)", absf(twin_sim.get_temperature_c() - rs.get_temperature_c()) < 1e-3, "%s °C / %s °C" % [twin_sim.get_temperature_c(), rs.get_temperature_c()])
	var tm: Array = t.teams()
	var rs_s: TreeSim = t.rival_sim(cat, t.year_of(jury_day), g0, r0, tm[1])
	check.call("concours: les plantes de Sablerive sont d'autres graines que celles de Haute-Culture, plus résistantes à la sécheresse", rs_s != null and String(tm[1]["id"]) == "sablerive" and t.draw_values(String(r0["espece"]), "", g0 + 500) != t.draw_values(String(r0["espece"]), "", g0))
	t.plants.erase(twin)
	t.sims.erase(int(twin["id"]))
	# Le jury passe au jour exact, pendant la semaine qui le contient.
	t.used.clear()
	var wk: Dictionary = t.end_week()
	var j: Dictionary = t.jury_result(vk)
	check.call("concours: le jury passe le jour exact et mesure les trois plantes selon les cartes", int(j.get("jour", -1)) == jury_day and (j["mesures"] as Dictionary).size() == 3 and j.has("rival") and String(j.get("theme", "")) == String(cat["titre"]), str(j.get("jour")))
	check.call("concours: le bilan annonce le jury et attend le choix", (wk["demandes"] as Array).any(func(l: String) -> bool: return l.contains("Choisis la plante")) and vk in t.juries_waiting())
	check.call("concours: la fiche de la Gare dit qu'il faut choisir", String(t.contest_entry(vk)["etat"]) == "à choisir")
	var best: String = ""
	var bv: float = -1.0
	for pid: String in (j["mesures"] as Dictionary).keys():
		if float(j["mesures"][pid]["raw"]) > bv:
			bv = float(j["mesures"][pid]["raw"])
			best = pid
	check.call("concours: une plante non inscrite ne se présente pas", t.present(vk, 99999) != "")
	var rep_before: int = t.reputation
	check.call("concours: présenter la meilleure plante", t.present(vk, int(best)) == "" and (t.jury_result(vk)["notes"] as Array).size() == 4 and not vk in t.juries_waiting())
	check.call("concours: on ne présente qu'une fois", t.present(vk, int(best)) != "")
	# (Une ligne « nouveau rang » peut suivre celle du jury.)
	check.call("concours: le journal dit les notes des quatre villes et la place", t.journal.slice(-2).any(func(l: String) -> bool: return l.contains("Haute-Culture") and l.contains("Sablerive") and l.contains("Montcimes") and l.contains("place")))
	var eqs: Array = AtelierState.jury_teams(t.jury_result(vk))
	check.call("concours: trois équipes rivales, chacune sa plante mesurée", eqs.size() == 3 and eqs.all(func(e: Dictionary) -> bool: return String(e["resume"]) != "") and String(eqs[0]["nom"]) == "Haute-Culture")
	var rg: int = int(t.jury_result(vk)["rang"])
	var nts: Array = t.jury_result(vk)["notes"]
	check.call("concours: le rang de Clairsève suit les notes des quatre villes", rg == 1 + range(1, nts.size()).filter(func(k: int) -> bool: return float(nts[k]) > float(nts[0])).size(), "%d %s" % [rg, str(nts)])
	var rang: int = int(t.jury_result(vk)["rang"])
	check.call("concours: +100 de réputation pour une première place, +30 pour une deuxième", t.reputation - rep_before == (100 if rang == 1 else 30), "%d -> %d, rang %d" % [rep_before, t.reputation, rang])
	check.call("concours: première place, médaille dans l'arbre des gènes ; deuxième, pas de médaille", (rang == 1) == (t.genes["jalons"] as Dictionary).keys().any(func(k: String) -> bool: return k.begins_with("medaille")))
	var tot: Array = t.edition_total(int(ete["annee"]), ete["edition"])
	check.call("concours: le total de l'édition, Clairsève et chaque ville (l'été a quatre catégories)", int(tot[3]) == 4 and int(tot[2]) >= 1 and (tot[4] as Dictionary).has("Sablerive") and (tot[4] as Dictionary).has("Montcimes"))
	var t2: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	check.call("concours: inscriptions et résultats gardés à la sauvegarde", t2.jury_result(vk).has("notes") and int(t2.jury_result(vk)["choix"]) == int(best))
	var old: Dictionary = t.to_dict()
	old.erase("concours")
	check.call("concours: une sauvegarde d'avant les concours se relit", AtelierState.from_dict(old).contest_entries().size() >= 1)
	# Au deuxième labo, Sablerive (automne) et Montcimes (hiver) s'ajoutent ; sans plante inscrite, Haute-Culture l'emporte.
	t.labo = 1
	var ids: Array = t.contest_entries().map(func(e: Dictionary) -> String: return String(e["edition"]["id"]))
	check.call("concours: au deuxième labo, l'automne et le printemps de Montcimes s'ajoutent", "automne" in ids and "hiver" in ids and not "finale" in ids, str(ids))
	var au: Dictionary = t.contest_entries().filter(func(e: Dictionary) -> bool: return String(e["edition"]["id"]) == "automne")[0]
	check.call("concours: Sablerive retire les rosiers de son paquet", not t.deck(tir.call(au["edition"]), "familles").any(func(c: Dictionary) -> bool: return String(c["id"]) == "rosiers"))
	guard = 0
	while t.day <= int(au["jour"]) and guard < 30:
		t.used.clear()
		t.end_week()
		guard += 1
	var jt: Dictionary = t.jury_result(String(au["cle"]))
	check.call("concours: sans plante inscrite, pas de choix, Haute-Culture l'emporte", int(jt.get("choix", 0)) == -2 and float(jt["notes"][0]) == 0.0 and not String(au["cle"]) in t.juries_waiting())
	check.call("concours: à Sablerive, le jury a mesuré l'entrée de Haute-Culture", String(jt["rival"]["resume"]) != "", String(jt["rival"]["resume"]))
	# S'inscrire sans plante (Montcimes) : le concours entre au carnet ; le jour du jury, les plantes admises concourent.
	var hv: Dictionary = t.contest_entries().filter(func(e: Dictionary) -> bool: return String(e["edition"]["id"]) == "hiver")[0]
	var hk: String = String(hv["cle"])
	check.call("concours: pas inscrite au départ", not t.contest_signed(hk) and not t.contests_signed().any(func(e: Dictionary) -> bool: return String(e["cle"]) == hk))
	check.call("concours: s'inscrire sans plante", t.contest_signup(hk) == "" and t.contest_signed(hk) and t.contest_registered(hk).is_empty() and t.contests_signed().any(func(e: Dictionary) -> bool: return String(e["cle"]) == hk))
	var t3: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	check.call("concours: l'inscription sans plante est gardée à la sauvegarde", t3.contest_signed(hk))
	var hesp: Array = (hv["categorie"] as Dictionary).get("especes", [])
	var hsp: String = String(hesp[0]) if not hesp.is_empty() else String(t.live_plants()[0]["espece"])
	var newcomer: Dictionary = t._add_plant("verger", hsp, 77, 2, -1, t.draw_values(hsp, "", 77))
	var amax: float = float((hv["categorie"] as Dictionary).get("age_max", 9999))
	guard = 0
	while t.day <= int(hv["jour"]) and guard < 60:
		t.used.clear()
		t.end_week()
		guard += 1
	var jh: Dictionary = t.jury_result(hk)
	var admitted: bool = t.plant_age_years(t.plant(int(newcomer["id"]))) <= amax
	# Au plus « par_categorie » plantes, les plus âgées d'abord : la nouvelle venue concourt, ou trois plus âgées.
	check.call("concours: inscrite sans plante, le jury mesure les plantes admises ce jour-là", (not admitted) or (jh.get("mesures", {}) as Dictionary).has(str(int(newcomer["id"]))) or (jh.get("mesures", {}) as Dictionary).size() == int(t.contest_cfg().get("par_categorie", 3)), "%s ; %s" % [hk, str((jh.get("mesures", {}) as Dictionary).keys())])
	# Les rangs de jardinier : seuils croissants, la réputation fait monter, le journal le dit.
	var rk: AtelierState = AtelierState.new_game(5)
	var rl: Array = rk.ranks()
	var inc: bool = rl.size() >= 5
	for i: int in range(1, rl.size()):
		inc = inc and int(rl[i]["seuil"]) > int(rl[i - 1]["seuil"])
	check.call("rangs: au moins cinq rangs, seuils croissants, on commence au premier", inc and rk.rank_index() == 0 and rk.rank_title() == String(rl[0]["titre"]))
	var nj: int = rk.journal.size()
	rk.gain_reputation(int(rl[1]["seuil"]))
	check.call("rangs: la réputation fait monter de rang, et le journal le dit", rk.rank_index() == 1 and rk.journal.size() == nj + 1 and String(rk.journal[-1]).contains(String(rl[1]["titre"])))
	check.call("rangs: le rang suivant et ce qu'il reste", int(rk.next_rank().get("reste", -1)) == int(rl[2]["seuil"]) - rk.reputation)
	# La symétrie : une mesure du moteur, et l'équilibrage de Carl.
	var cher: TreeSim = TreeSim.new()
	cher.set_species(cher.find_species("prunus_avium"))
	cher.reset(5)
	cher.advance_days(365.0 * 6)
	var sy: Dictionary = ContestJury.judge("", "symetrie", cher)
	check.call("concours: la symétrie se lit dans le moteur, entre 0 et 1", float(sy["raw"]) > 0.0 and float(sy["raw"]) <= 1.0 and String(sy["resume"]).contains("régulière"), String(sy["resume"]))
	check.call("concours: Carl peut équilibrer un arbre", t.actions_for(t.live_plants("verger")[0]).any(func(a: Array) -> bool: return a[0] == "equilibrer"))
	check.call("concours: couleur des fleurs, le bleu d'une sauge est bleu et pas blanc", ContestJury.colour_match("fleurs_bleues", Color("5747c7")) > 0.9 and ContestJury.colour_match("fleurs_blanches", Color("5747c7")) == 0.0 and ContestJury.colour_match("fleurs_blanches", Color("f7f5eb")) > 0.9)
	# L'an prochain, l'édition d'été revient, avec de nouvelles inscriptions.
	var nx: Array = t.contest_entries().filter(func(e: Dictionary) -> bool: return String(e["edition"]["id"]) == "ete" and String(e["categorie"]["id"]) == "concours")
	check.call("concours: l'édition revient l'année suivante", nx.size() == 1 and int(nx[0]["annee"]) == int(ete["annee"]) + 1 and String(nx[0]["etat"]) == "inscriptions")
	var jours: Array = t.contest_entries().filter(func(e: Dictionary) -> bool: return String(e["etat"]) == "inscriptions").map(func(e: Dictionary) -> int: return int(e["jour"]))
	var sorted_j: Array = jours.duplicate()
	sorted_j.sort()
	check.call("concours: les inscriptions ouvertes viennent dans l'ordre des jurys", jours == sorted_j)
	# Les sons : chaque bruitage de Sfx.CUES et chaque ambiance des planches existe.
	var missing: Array = []
	for nm: String in Sfx.CUES.keys():
		var nv: int = int(Sfx.CUES[nm][0])
		for k: int in maxi(nv, 1):
			var path: String = "res://audio/bruitages/%s.ogg" % nm if nv == 0 else "res://audio/bruitages/%s_%02d.ogg" % [nm, k + 1]
			if not ResourceLoader.exists(path):
				missing.append(path)
	var musics: Array = AtelierScreen.AMBIANCES.values() + AtelierScreen.ARENA_MUSIC.values() + ["laboratoire", "labo_cooperative", "labo_conservatoire", "labo_hesperides", "plante"]
	for mu: String in musics:
		if not ResourceLoader.exists("res://audio/musique/%s.ogg" % mu):
			missing.append(mu)
	check.call("sons : tous les bruitages et toutes les ambiances des planches existent", missing.is_empty(), str(missing))


## Les concours du récit (docs/jeu/recit.md §4 à §6) : chaque édition à sa date, la Grande Finale et son classement,
## le thème de l'année, le choix D au jury, les saisons libres, la Nouvelle saison+.
static func _contests_story(check: Callable) -> void:
	var t: AtelierState = AtelierState.new_game(9)
	var y1: int = int(t.cfg.get("annee_base", 100))
	# Chaque édition à sa date.
	var fete: Array = t.contest_entries().filter(func(e: Dictionary) -> bool: return String(e["edition"]["id"]) == "fete_semis")
	check.call("récit: la Fête des semis, fin du printemps de l'an 1, sans Haute-Culture, deux catégories", fete.size() == 2 and fete.all(func(e: Dictionary) -> bool: return int(e["annee"]) == y1 and t.doy_of(int(e["jour"])) == 152) and t.teams_for(fete[0]["edition"]).size() == 1 and String(t.teams_for(fete[0]["edition"])[0]["id"]) == "voisins")
	check.call("récit: la Fête des semis n'a lieu que l'an 1 ; la Finale que l'an 3", not t.edition_held(t.edition_by_id("fete_semis"), y1 + 1) and t.edition_held(t.edition_by_id("finale"), y1 + 2) and not t.edition_held(t.edition_by_id("finale"), y1 + 1))
	var ete_cats: Array = t.edition_categories(t.edition_by_id("ete"), y1).map(func(c: Dictionary) -> String: return String(c["id"]))
	check.call("récit: l'Édition d'été, sauges, tomates, floraison du verger et la catégorie tirée", ete_cats.has("sauges") and ete_cats.has("tomates") and ete_cats.has("verger") and ete_cats.has("concours"), str(ete_cats))
	var au_cats: Array = t.edition_categories(t.edition_by_id("automne"), y1).map(func(c: Dictionary) -> String: return String(c["id"]))
	check.call("récit: Sablerive, grosse courge, fruits d'automne, graines gardées", au_cats.has("grosse_courge") and au_cats.has("fruits_automne") and au_cats.has("graines_gardees"), str(au_cats))
	var hv: Dictionary = t.edition_by_id("hiver")
	check.call("récit: Montcimes au printemps (après le gel de fin avril), floraison, jeunes plants et couronne", String(hv["titre"]).contains("printemps") and t.edition_categories(hv, y1).all(func(c: Dictionary) -> bool: return int(c["jour_jury"]) >= 120 and int(c["jour_jury"]) <= 140) and t.edition_categories(hv, y1).size() == 4)
	check.call("récit: l'été de l'an 2 a son titre ; pas d'Édition d'été l'an 3 (la Finale)", String(t.edition_for(t.edition_by_id("ete"), y1 + 1)["titre"]) == "L'Édition d'été de l'an 2" and not t.edition_held(t.edition_by_id("ete"), y1 + 2))
	# Chaque édition, celles des saisons libres comprises, se tient dans une arène de la carte.
	var arenes: Array = ((t.cfg.get("carte", {}) as Dictionary).get("lieux", []) as Array).filter(func(l: Dictionary) -> bool: return l.has("edition")).map(func(l: Dictionary) -> String: return String(l["edition"]))
	var lost: Array = []
	for ed: Dictionary in t.editions():
		for yy: int in [y1, y1 + 2, y1 + 3, y1 + 4, y1 + 5]:
			if t.edition_held(ed, yy) and not t.edition_arena(t.edition_for(ed, yy)) in arenes:
				lost.append("%s/%d" % [String(ed["id"]), yy])
	check.call("récit: chaque édition a son arène sur la carte (on peut s'y inscrire)", lost.is_empty(), str(lost))
	# Graines gardées : seules les plantes nées de graines gardées.
	var gg: Dictionary = t.edition_categories(t.edition_by_id("automne"), y1).filter(func(c: Dictionary) -> bool: return String(c["id"]) == "graines_gardees")[0]
	check.call("récit: une plante achetée ne concourt pas aux graines gardées", t.contest_eligible(gg).is_empty())
	# Le thème de l'année : tiré à l'acte III, d'après la graine de la partie, mesurable.
	check.call("récit: pas de thème avant l'acte III", t.year_theme(y1 + 1).is_empty() and not t.edition_categories(t.edition_by_id("ete"), y1 + 1).any(func(c: Dictionary) -> bool: return String(c["id"]) == "theme"))
	t.labo = t.labs().size() - 1
	var th: Dictionary = t.year_theme(y1 + 1)
	check.call("récit: à l'acte III, Ève tire le thème ; l'été de l'an 2 a sa catégorie", not th.is_empty() and t.edition_categories(t.edition_by_id("ete"), y1 + 1).any(func(c: Dictionary) -> bool: return String(c["id"]) == "theme" and String(c["titre"]).contains(String(th["titre"]))), str(th.get("titre", "")))
	var seen_t: Dictionary = {}
	for w: int in 12:
		var o: AtelierState = AtelierState.new_game(100 + w)
		o.labo = o.labs().size() - 1
		seen_t[String(o.year_theme(y1 + 2)["id"])] = true
	check.call("récit: le thème change d'une partie à l'autre", seen_t.size() >= 3, str(seen_t.keys()))
	var probe: TreeSim = TreeSim.new()
	probe.set_species(probe.find_species("salvia_pratensis"))
	probe.reset(21)
	probe.reseed_weather_at(1, 0)
	probe.advance_days(365.0 * 3 + 135.0)
	var known: bool = true
	for tt: Dictionary in t.themes():
		known = known and String(ContestJury.judge("", String(tt["mesure"]), probe)["resume"]) != "thème inconnu"
	check.call("récit: chaque thème se mesure dans le moteur", known)
	var blue: Dictionary = ContestJury.judge("", "fleurs_bleues", probe)
	check.call("récit: le bleu d'une sauge des prés se juge", float(blue["raw"]) > 0.0, String(blue["resume"]))
	# Le choix D : par défaut aucun ; il pondère la note des plantes de Clairsève.
	check.call("récit: sans choix D, le jury ne pondère pas", t.choice_d() == "" and is_equal_approx(t.choice_factor(probe, ""), 1.0))
	var far: TreeSim = TreeSim.new()
	far.set_species(far.find_species("salvia_pratensis"))
	var zf: Dictionary = {}
	for ax: Dictionary in far.get_heredity_axes():
		zf[String(ax["id"])] = 1.2
	far.set_breeding(zf)
	far.reset(3)
	var mean: TreeSim = TreeSim.new()
	mean.set_species(mean.find_species("salvia_pratensis"))
	mean.set_breeding({})
	mean.reset(3)
	check.call("récit: fidèle, le jury récompense la justesse ; audace, l'originalité", t.choice_factor(mean, "fidele") > t.choice_factor(far, "fidele") and t.choice_factor(far, "audace") > t.choice_factor(mean, "audace"), "%.3f %.3f %.3f %.3f" % [t.choice_factor(mean, "fidele"), t.choice_factor(far, "fidele"), t.choice_factor(mean, "audace"), t.choice_factor(far, "audace")])
	t.set_choice_d("Audace")
	check.call("récit: le choix D se lit par un accesseur", t.choice_d() == "audace")
	t.set_choice_d("fidele")
	# La Grande Finale : toutes les catégories, un classement total, le prix du public.
	var fin: Dictionary = t.edition_by_id("finale")
	var y3: int = t.finale_year()
	var fcats: Array = t.edition_categories(fin, y3)
	check.call("récit: la Finale reprend toutes les catégories fixes, plus le thème", fcats.size() == 10 and fcats.any(func(c: Dictionary) -> bool: return String(c["id"]) == "theme"), str(fcats.size()))
	check.call("récit: avant la Finale, pas de résultat", t.finale_result().is_empty())
	t.day = t.game_day(y3, 100)
	t.rebuild()
	t.recit["finale"] = t.game_day(y3, 60)
	var fe: Array = t.contest_entries().filter(func(e: Dictionary) -> bool: return String(e["edition"]["id"]) == "finale")
	check.call("récit: la Finale s'ouvre l'an 3, à Haute-Culture", fe.size() == 10 and String(fe[0]["edition"]["planche"]) == "concours/haute_culture")
	for sp: String in ["salvia_pratensis", "fragaria_ananassa"]:
		t._add_plant("fleurs", sp, 5, 2, -1, t.draw_values(sp, "", 5))
	for e: Dictionary in fe:
		t.contest_signup(String(e["cle"]))
	var days: Array = []
	for c: Dictionary in fcats:
		if not int(c["jour_jury"]) in days:
			days.append(int(c["jour_jury"]))
	days.sort()
	for d: int in days:
		var g: int = t.game_day(y3, d)
		for id: int in t.sims.keys():
			(t.sims[id] as TreeSim).advance_days(float(g - t.day))
		t.day = g
		t._judge_day(g)
	var weighted: bool = false
	for k: String in t.juries_waiting():
		var j: Dictionary = t.jury_result(k)
		weighted = weighted or (String(j.get("choix_d", "")) == "fidele" and (j["mesures"] as Dictionary).values().any(func(m: Dictionary) -> bool: return float(m.get("ponderation", 1.0)) > 1.0))
		var best: String = ""
		for pid: String in (j["mesures"] as Dictionary).keys():
			if best == "" or float(j["mesures"][pid]["raw"]) > float(j["mesures"][best]["raw"]):
				best = pid
		t.present(k, int(best))
	check.call("récit: le choix D fidèle pondère la note au jury", weighted)
	var fr: Dictionary = t.finale_result()
	check.call("récit: la Finale produit un classement total des quatre villes", bool(fr.get("termine", false)) and bool(fr["jouee"]) and (fr["classement"] as Array).size() == 4 and fr.has("prix_public") and int(fr["jugees"]) == 10, str(fr))
	check.call("récit: total gagné si Clairsève est devant Haute-Culture", bool(fr["total_gagne"]) == (float(fr["clairseve"]) > float(fr["haute_culture"])))
	check.call("récit: le prix du public suit ce que le public a vu", bool(fr["prix_public"]) == t.public_prize(y3, fin) and float(t.public_votes(y3, fin)["Clairsève"]) > 0.0, str(t.public_votes(y3, fin)))
	# Les saisons libres : une édition par saison, le terrain qui tourne, Haute-Culture qui progresse, les défis.
	var y4: int = y3 + 1
	check.call("récit: une saison libre suit la Finale", t.is_free_year(y4) and not t.is_free_year(y3) and t.edition_held(t.edition_by_id("ete"), y4) and t.edition_held(t.edition_by_id("libre_hiver"), y4) and not t.edition_held(t.edition_by_id("libre_hiver"), y3))
	var arenas: Dictionary = {}
	for yy: int in [y4, y4 + 1, y4 + 2]:
		arenas[t.edition_arena(t.edition_for(t.edition_by_id("ete"), yy))] = true
	check.call("récit: le terrain de l'été tourne, les Prés, Sablerive, Montcimes", arenas.size() == 3, str(arenas.keys()))
	var saisons: Dictionary = {}
	for ed: Dictionary in t.editions():
		if t.edition_held(ed, y4) and ed.has("saison"):
			saisons[String(ed["saison"])] = true
	check.call("récit: une édition par saison pendant les saisons libres", saisons.size() == 4, str(saisons.keys()))
	var e4: Dictionary = t.edition_for(t.edition_by_id("ete"), y4)
	check.call("récit: le terrain change l'arène et la ville, pas le climat", e4.has("libre") and not e4.has("climat") and String(e4["ville"]) != "" and String(e4["titre"]).contains(" · "), String(e4.get("titre", "")))
	var hc: Dictionary = t.teams()[0]
	check.call("récit: Haute-Culture progresse chaque année des saisons libres", float(t.team_strengths(hc, y4 + 1).get("vigueur", 0.0)) > float(t.team_strengths(hc, y4).get("vigueur", 0.0)) and t.team_strengths(hc, y3).get("vigueur", 0.0) == 0.0)
	check.call("récit: les thèmes des saisons libres changent chaque année", String(t.year_theme(y4)["id"]) != String(t.year_theme(y4 + 1)["id"]) and String(t.year_theme(y4 + 1)["id"]) != String(t.year_theme(y4 + 2)["id"]))
	check.call("récit: trois défis de saison, pas avant les saisons libres", t.season_challenges(y4).size() == 3 and t.season_challenges(y3).is_empty())
	# La Nouvelle saison+ garde l'herbier et les médailles, avec une Haute-Culture plus forte.
	t.concours["herbier"] = [{"nom": "Sauge des prés 'Ciel d'été'", "espece": "salvia_pratensis", "origine": "croisement"}]
	var n_med: int = t.medals().size()
	var ng: AtelierState = t.new_game_plus()
	check.call("récit: la Nouvelle saison+ garde l'herbier et les médailles", ng.herbier().any(func(h: Dictionary) -> bool: return String(h["nom"]) == "Sauge des prés 'Ciel d'été'") and ng.medals().size() == n_med and ng.day == 0 and ng.labo == 0, "%d médailles" % n_med)
	check.call("récit: Haute-Culture plus forte d'entrée en Nouvelle saison+", ng.ng_plus_level() == 1 and float(ng.team_strengths(ng.teams()[0], y1).get("vigueur", 0.0)) > 0.0)
	var ng2: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(ng.to_dict())))
	check.call("récit: la Nouvelle saison+ est gardée à la sauvegarde", ng2.ng_plus_level() == 1 and ng2.herbier().size() == ng.herbier().size())


## L'encyclopédie (§6.19) : ce qu'on connaît au début, ce qui s'ajoute (labo, voie), annoncé une seule fois, sauvegardé.
static func _encyclo(check: Callable) -> void:
	var s: AtelierState = AtelierState.new_game(77)
	var ids: Array = s.encyclo_news().map(func(e: Dictionary) -> String: return String(e["id"]))
	check.call("encyclopédie: au début, Line, Carl, Paul, Pépé, l'Atelier, le Grand Concours, l'Édition d'été et les plantes de départ", "perso:line" in ids and "perso:pepe" in ids and "lieu:atelier" in ids and "lieu:haute_culture" in ids and "evt:grand_concours" in ids and "edition:ete" in ids and ids.any(func(i: String) -> bool: return i.begins_with("plante:")), str(ids))
	check.call("encyclopédie: pas encore Ali, Ève, Germaine ni l'Édition d'automne", not "perso:ali" in ids and not "perso:eve" in ids and not "perso:germaine" in ids and not "edition:automne" in ids)
	check.call("encyclopédie: une entrée ne s'annonce qu'une fois", s.encyclo_news().is_empty() and s.encyclo_unread() == ids.size())
	s.labo = 1
	s.voie_choisie = true
	s.voie = "conservatoire"
	s.visit("laboratoire")
	var ids2: Array = s.encyclo_news().map(func(e: Dictionary) -> String: return String(e["id"]))
	check.call("encyclopédie: la voie du Conservatoire ajoute Germaine, son lieu (une fois visité), les deux lettres et l'Édition d'automne, pas Abel", "perso:germaine" in ids2 and "lieu:conservatoire" in ids2 and "evt:voie" in ids2 and "edition:automne" in ids2 and not "perso:abel" in ids2, str(ids2))
	check.call("encyclopédie: une tomate en sachet seulement n'a pas encore de fiche", not s.encyclo_entries().any(func(e: Dictionary) -> bool: return String(e["id"]) == "plante:solanum_lycopersicum"))
	s.used.clear()
	s.sow("potager", "solanum_lycopersicum")
	var tom: Array = s.encyclo_entries().filter(func(e: Dictionary) -> bool: return String(e["id"]) == "plante:solanum_lycopersicum")
	check.call("encyclopédie: la tomate semée, sa fiche dit son nom latin et où elle pousse", tom.size() == 1 and String(tom[0]["latin"]) == "Solanum lycopersicum" and String(tom[0]["texte"]).contains("potager"), str(tom))
	# Savoir-faire : le porte-greffe dès le début, la taille après la première taille de Carl ; la fiche d'un fruitier dit ses formes et ses porte-greffes.
	check.call("encyclopédie: le porte-greffe est connu dès le début, pas encore la taille", "savoir:porte_greffe" in ids and not ids.any(func(i: String) -> bool: return i == "savoir:trois_tailles"))
	check.call("encyclopédie: « Le nom d'une plante » est connu dès le début", "savoir:noms_plantes" in ids)
	var tree: int = -1
	for p: Dictionary in s.plants:
		if not bool(p["lit"]):
			tree = int(p["id"])
	s.act(tree, "equilibrer")
	var ids3: Array = s.encyclo_news().map(func(e: Dictionary) -> String: return String(e["id"]))
	check.call("encyclopédie: après « Équilibrer », les cinq entrées de la taille s'annoncent", ["savoir:trois_tailles", "savoir:trois_etages", "savoir:seve_haut", "savoir:court_long", "savoir:desequilibre"].all(func(i: String) -> bool: return i in ids3), str(ids3))
	var poire: Array = s.encyclo_entries().filter(func(e: Dictionary) -> bool: return String(e["id"]) == "plante:pyrus_communis")
	check.call("encyclopédie: la fiche du poirier dit ses formes de taille et ses porte-greffes", poire.size() == 1 and String(poire[0]["texte"]).contains("Formes de taille : ") and String(poire[0]["texte"]).contains("cognassier d'Angers"), str(poire))
	s.encyclo_read("perso:line")
	var back: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	check.call("encyclopédie: les entrées annoncées et lues sont sauvegardées", back.encyclo_news().is_empty() and int(back.encyclo["perso:line"]) == 1 and back.encyclo_unread() == s.encyclo_unread())


## Les corrections des retours de la partie solo (docs/jeu/retours_partie_solo_2026-12-22.md) : demandes des années 2
## et 3, demande manquée annoncée, plante inscrite gardée seulement avant son jury, nom d'une plante de variété, nom de
## l'acte, aide de l'objectif « nettement marquée ».
static func _retours_partie_solo(check: Callable) -> void:
	var t: AtelierState = AtelierState.new_game(4260)
	t.save_path = SAVE
	var ids: Callable = func() -> Array: return t.requests().map(func(q: Dictionary) -> String: return String(q["id"]))
	check.call("retours: an 1, seules les trois demandes de l'an 1", ids.call().size() == 3 and not "fleurs_ecole_an2" in ids.call(), str(ids.call()))
	t.day = t.game_day(101, 40)
	check.call("retours: février de l'an 2, les demandes de l'an 2 s'affichent, celles de l'an 1 sont parties", "fleurs_ecole_an2" in ids.call() and "verger_journal_an2" in ids.call() and not "tomate_aout" in ids.call() and not "tomate_epicerie_an2" in ids.call(), str(ids.call()))
	t.day = t.game_day(101, 128)
	var miss: Array = t._check_requests()
	check.call("retours: une demande manquée le dit une fois", miss.any(func(m: String) -> bool: return m.begins_with("Demande manquée") and m.contains("30 avril")) and not t._check_requests().any(func(m: String) -> bool: return m.contains("30 avril")), str(miss))
	check.call("retours: le nom de l'acte", t.act_title() == "Acte I" and t.act_title(1) == "Acte II" and t.act_title(2) == "Acte III")
	# Une plante d'une variété du labo : le numéro de la variété et celui du pied ne se suivent pas.
	t.varietes.append({"id": 8, "espece": "fragaria_ananassa", "nom": "Fraisier Clairsève n°8", "z": {}, "parents": [], "j": 0, "origine": "croisement"})
	var p: Dictionary = t._add_plant("fleurs", "fragaria_ananassa", 1, 1, -1, {}, "fragaria_ananassa@8")
	check.call("retours: une plante de variété, « Fraisier Clairsève n°8 (pied n°X) »", t.plant_name(int(p["id"])) == "Fraisier Clairsève n°8 (pied n°%d)" % int(p["id"]), t.plant_name(int(p["id"])))
	# L'aide de l'objectif « nettement marquée » : le seuil, puis le meilleur couple de plantes étudiées.
	var g: Dictionary = {"type": "trait_marque", "origine": "croisement", "seuil": 1.5, "axes": ["pleureur"]}
	check.call("retours: aide de l'objectif marqué, sans plante étudiée, dire d'étudier", t.marked_goal_hint(g).contains("1,5 cran") and t.marked_goal_hint(g).contains("Étudie au labo"), t.marked_goal_hint(g))
	var a1: Dictionary = t._add_plant("verger", "prunus_avium", 11, 5, -1, {"pleureur": 1.9})
	var a2: Dictionary = t._add_plant("verger", "prunus_avium", 12, 5, -1, {"pleureur": 1.7})
	t.etudes[str(int(a1["id"]))] = t.day
	t.etudes[str(int(a2["id"]))] = t.day
	var h: String = t.marked_goal_hint(g)
	check.call("retours: aide de l'objectif marqué, le meilleur couple étudié et son milieu", h.contains(t.plant_name(int(a1["id"]))) and h.contains(t.plant_name(int(a2["id"]))) and h.contains("à 1,8") and h.contains("Croise-les"), h)
	# Une plante inscrite n'est gardée (pas vendue) que dans les quatre semaines avant son jury.
	var kd: int = t.keep_days()
	check.call("retours: une plante inscrite est gardée au plus quatre semaines avant son jury", kd == 28)
	# Passer jusqu'au printemps : de novembre à février ; on s'arrête au printemps ou quand quelque chose arrive.
	var w: AtelierState = AtelierState.new_game(4261)
	for sc: Dictionary in (w.cfg["prologue"] as Dictionary)["scenes"]:
		w.prologue_seen(String(sc["id"]))
	w.day = w.game_day(100, 200)
	check.call("retours: pas de saut d'hiver en juillet", not w.winter_skip_available())
	w.day = w.game_day(100, 320)
	w._recit_mark_past()
	w.choose_recit("choix_a", 1)
	check.call("retours: saut d'hiver possible mi-novembre", w.winter_skip_available())
	var calm: Dictionary = {"labo": "", "demandes": ["Billets des serres ouvertes, +6 crédits."]}
	check.call("retours: une semaine calme ne l'arrête pas, une demande ou un labo l'arrête", not w.winter_skip_stops(calm) and w.winter_skip_stops({"labo": "x", "demandes": []}) and w.winter_skip_stops({"labo": "", "demandes": ["Demande manquée : y"]}), String(w.recit_due("*").get("id", "")))
	w.day = w.game_day(101, 59)
	check.call("retours: le 1er mars, le saut s'arrête", w.winter_skip_stops(calm))
	var wk1: Dictionary = {"semaine": 38, "titre": "Semaine 38 (17 novembre → 24 novembre)", "tmin": 1.0, "tmax": 8.0, "lignes": ["a"], "demandes": ["Billets des serres ouvertes, +6 crédits."], "vente": {"credits": 4}, "genes": [], "labo": "", "credits_avant": 10}
	var wk2: Dictionary = {"semaine": 39, "titre": "Semaine 39 (24 novembre → 1er décembre)", "tmin": -2.0, "tmax": 6.0, "lignes": ["a", "b"], "demandes": ["Billets des serres ouvertes, +6 crédits."], "vente": {"credits": 3}, "genes": [], "labo": "", "credits_avant": 20}
	var mg: Dictionary = w.merge_weeks([wk1, wk2])
	check.call("retours: deux semaines en un bilan, lignes réunies, ventes additionnées", String(mg["titre"]).begins_with("Semaines 38 à 39 (17 novembre →") and mg["lignes"] == ["a", "b"] and int(mg["saut"]["ventes"]) == 7 and int(mg["credits_avant"]) == 10 and float(mg["tmin"]) == -2.0 and String(mg["demandes"][0]).begins_with("2 semaines de billets"), str(mg))


## Le récit joué (docs/jeu/recit.md §5, §7, §9) : chaque scène de recit.json se déclenche à son moment, chaque choix
## (A, C, D) a ses effets, les objectifs de l'acte III ouvrent la Grande Finale, les trois fins se lisent dans son
## classement ; une partie relue garde tout ; une partie d'avant ne rejoue pas les scènes dépassées ; à l'écran, une
## scène s'ouvre seule dans le présentateur et un choix se fait par ses boutons.
static func _recit(host: Node, check: Callable) -> void:
	var t: AtelierState = AtelierState.new_game(4250)
	t.save_path = SAVE
	var due: Callable = func(lieu: String) -> String: return String(t.recit_due(lieu).get("id", ""))
	var props: Array = t.recit_scenes().filter(func(sc: Dictionary) -> bool: return sc.has("declencheur"))
	check.call("récit: seize scènes ont un déclencheur, toutes au statut « jeu »", props.size() == 16 and props.all(func(sc: Dictionary) -> bool: return String(sc["statut"]) == "jeu" and sc.has("lignes")) and t.recit_scenes().all(func(sc: Dictionary) -> bool: return String(sc["statut"]) == "jeu"))
	check.call("récit: rien avant la fin du prologue", due.call("carte") == "" and due.call("laboratoire") == "")
	for sc: Dictionary in (t.cfg["prologue"] as Dictionary)["scenes"]:
		t.prologue_seen(String(sc["id"]))
	check.call("récit: déclencheur prologue_carte, la première ouverture de la carte", due.call("carte") == "prologue_carte" and due.call("atelier") == "")
	check.call("récit: déclencheur acte1_labo, la première visite au labo", due.call("laboratoire") == "acte1_labo")
	t.recit_play_done("prologue_carte")
	t.recit_play_done("acte1_labo")
	check.call("récit: une scène jouée ne revient pas", due.call("carte") == "" and due.call("laboratoire") == "" and t.recit_seen("acte1_labo"))
	t.day = 3 * 7
	check.call("récit: déclencheur prologue_haute_tige, la quatrième semaine", t.week() == 4 and due.call("atelier") == "prologue_haute_tige")
	t.recit_play_done("prologue_haute_tige")
	check.call("récit: pas de Fête des semis avant la cinquième semaine", due.call("atelier") == "")
	t.day = 4 * 7
	check.call("récit: déclencheur acte1_fete_semis, la cinquième semaine, avant le premier jury de l'été", t.week() == 5 and due.call("atelier") == "acte1_fete_semis" and t.day < t.game_day(100, 115))
	t.recit_play_done("acte1_fete_semis")
	t.day = t.game_day(100, 172)
	check.call("récit: ni verdict ni choix A sans jury", due.call("atelier") == "", due.call("atelier"))
	# Une édition jugée en entier : chaque catégorie a ses notes (Clairsève absente, Haute-Culture devant).
	var finish: Callable = func(ed_id: String, y: int, won: Array) -> void:
		var ed: Dictionary = t.edition_by_id(ed_id)
		for cat: Dictionary in t.edition_categories(ed, y):
			var w: bool = String(cat["id"]) in won
			(t._contest_data()["jury"] as Dictionary)[t.contest_key(y, t.edition_for(ed, y), cat)] = {"choix": 1 if w else -2, "jour": t.day, "mesures": {"1": {"raw": 1.0, "resume": "", "public": 0.0}},
				"notes": [100.0, 50.0] if w else [0.0, 100.0], "rang": 1 if w else 2, "equipes": [{"id": "haute_culture", "nom": "Haute-Culture", "raw": 1.0, "resume": "", "public": 0.0}]}
	(t._contest_data()["jury"] as Dictionary)["100:ete:verger"] = {"choix": -1, "jour": t.day}
	check.call("récit: déclencheur choix_a, le premier jury de l'Édition d'été ; pas de verdict avant la fin de l'édition", due.call("atelier") == "choix_a")
	finish.call("ete", 100, ["sauges"])
	check.call("récit: déclencheur acte1_verdict_ete, l'Édition d'été de l'an 1 jugée en entier", due.call("atelier") == "acte1_verdict_ete")
	var verdict: String = "\n".join((t.recit_due("atelier")["lignes"] as Array).map(func(l: Dictionary) -> String: return String(l["texte"])))
	check.call("récit: le verdict de l'été dit le palmarès réel (sauges à Clairsève, le reste et le total à Haute-Culture)", verdict.contains("Beauté florale : les sauges : Clairsève.") and verdict.contains("Floraison du verger : Haute-Culture.") and verdict.contains("Au total : Haute-Culture, première. Clairsève termine deuxième.") and verdict.contains("On gagne « Beauté florale : les sauges » à notre premier concours !") and not verdict.contains("{") and not verdict.contains("Premiers !"), verdict)
	t.recit_play_done("acte1_verdict_ete")
	check.call("récit: après le verdict, le choix A", due.call("atelier") == "choix_a")
	var u: AtelierState = AtelierState.new_game(4251)
	for sc: Dictionary in (u.cfg["prologue"] as Dictionary)["scenes"]:
		u.prologue_seen(String(sc["id"]))
	u.day = u.game_day(100, 185)
	u._recit_mark_past()
	check.call("récit: choix_a, sans jury d'été, pas avant juillet", String(u.recit_due("atelier").get("id", "")) == "")
	u.day += 1
	check.call("récit: choix_a, sans jury d'été, se pose quand même début juillet", String(u.recit_due("atelier").get("id", "")) == "choix_a", String(u.recit_due("atelier").get("id", "")))
	check.call("récit: une scène à choix n'est pas jouée tant qu'on n'a pas répondu", not t.recit_seen("choix_a") and t.recit_choice("a") == "")
	# Choix A, « Garder fermé » : les boutures de Pépé.
	var shut: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	var ros0: int = int(shut.stock.get("rosa_gallica", 0))
	var scl0: int = int(shut.stock.get("salvia_sclarea", 0))
	check.call("récit: choix A, une réponse inconnue est refusée", shut.choose_recit("choix_a", 5) != "" and shut.recit_choice("a") == "")
	check.call("récit: effet choix A fermé, 2 plants de rosier de France, 2 de sauge sclarée, le trait Fleur double, toutes les places", shut.choose_recit("choix_a", 1) == "" and shut.recit_choice("a") == "fermer" and int(shut.stock["rosa_gallica"]) == ros0 + 2 and int(shut.stock["salvia_sclarea"]) == scl0 + 2 and shut.is_open("fleur_double") and shut.slots("potager") == 6 and shut.slots("serre") == 4 and shut.recit_seen("choix_a"))
	check.call("récit: choix A, une seule réponse", shut.choose_recit("choix_a", 0) != "" and shut.recit_choice("a") == "fermer")
	# Choix A, « Ouvrir » : un potager plein garde sa sixième plante jusqu'à son départ.
	t.stock["lactuca_sativa"] = 10
	for k: int in 6:
		t.used.clear()
		t.sow("potager", "lactuca_sativa")
	var rep0: int = t.reputation
	check.call("récit: effet choix A ouvert, +3 de réputation tout de suite", t.choose_recit("choix_a", 0) == "" and t.recit_choice("a") == "ouvrir" and t.reputation == rep0 + 3)
	check.call("récit: effet choix A ouvert, une place de moins à la serre, et au potager plein la plante reste", t.slots("serre") == 3 and t.slots("potager") == 6 and t.places_left("potager") == 0 and t.live_plants("potager").size() == 6)
	var last: Dictionary = t.plant_at("potager", 5)
	last["retiree"] = true
	t.sims.erase(int(last["id"]))
	check.call("récit: effet choix A ouvert, la plante partie, le potager a cinq places", t.slots("potager") == 5 and t.places_left("potager") == 0 and t.sow("potager", "lactuca_sativa") != "")
	var cr0: int = t.credits
	var wk: Array = t._recit_week()
	check.call("récit: effet choix A ouvert, 6 crédits de billets par semaine", t.credits == cr0 + 6 and wk.size() == 1 and String(wk[0]).contains("Billets des serres ouvertes, +6 crédits"), str(wk))
	var b: Dictionary = t.end_week()
	check.call("récit: effet choix A ouvert, les billets au bilan de chaque fin de semaine", (b["demandes"] as Array).any(func(l: String) -> bool: return l.contains("Billets des serres ouvertes, +6 crédits")), str(b["demandes"]))
	# Le choix B (déjà en jeu), puis l'acte II.
	t.labo = 1
	t.voie = "conservatoire"
	t.voie_choisie = true
	t.day = t.game_day(100, 334)
	check.call("récit: pas d'hiver avant décembre", due.call("atelier") == "", due.call("atelier"))
	t.day = t.game_day(100, 335)
	check.call("récit: déclencheur acte2_hiver, le début de l'hiver de l'an 1, au deuxième labo", due.call("atelier") == "acte2_hiver")
	t.recit_play_done("acte2_hiver")
	t.day = t.game_day(101, 15)
	check.call("récit: déclencheur choix_c, à l'Hôtel de ville au milieu de l'hiver", due.call("demandes") == "choix_c" and due.call("atelier") == "")
	t.day = t.game_day(101, 46)
	check.call("récit: choix_c, sans visite à l'Hôtel de ville, se pose mi-février", due.call("atelier") == "choix_c")
	var vg: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	var tom0: int = int(t.stock.get("solanum_lycopersicum", 0))
	var cou0: int = int(t.stock.get("cucurbita_pepo", 0))
	check.call("récit: effet choix C serre, deux places de plus dans la serre, tomates, courgettes, le trait Taille des fleurs", t.choose_recit("choix_c", 0) == "" and t.recit_choice("c") == "serre" and t.slots("serre") == 5 and t.slots("verger") == 5 and int(t.stock["solanum_lycopersicum"]) == tom0 + 3 and int(t.stock["cucurbita_pepo"]) == cou0 + 3 and t.is_open("taille_fleur"))
	var pru0: int = int(vg.stock.get("prunus_domestica", 0))
	check.call("récit: effet choix C verger, trois places de plus au verger, de jeunes arbres, le trait Étalement", vg.choose_recit("choix_c", 1) == "" and vg.recit_choice("c") == "verger" and vg.slots("verger") == 8 and vg.slots("serre") == 3 and int(vg.stock["prunus_domestica"]) == pru0 + 2 and int(vg.stock.get("prunus_avium", 0)) >= 1 and vg.is_open("etalement"))
	check.call("récit: pas de Sablerive avant le jury de l'Édition d'automne", due.call("atelier") == "", due.call("atelier"))
	(t._contest_data()["jury"] as Dictionary)["100:automne:concours"] = {"choix": -1, "jour": t.day}
	check.call("récit: pas de Sablerive après un seul jury de l'Édition d'automne", due.call("atelier") == "")
	finish.call("automne", 100, [])
	check.call("récit: déclencheur acte2_sablerive, l'Édition d'automne jugée en entier", due.call("atelier") == "acte2_sablerive")
	var sab: String = "\n".join((t.recit_due("atelier")["lignes"] as Array).map(func(l: Dictionary) -> String: return String(l["texte"])))
	check.call("récit: Sablerive, sans catégorie gagnée, Narcisse ne parle pas de chance", sab.contains("Rien pour Clairsève") and not sab.contains("de la chance") and not sab.contains("{"), sab)
	t.recit_play_done("acte2_sablerive")
	finish.call("hiver", 101, ["couronne"])
	check.call("récit: déclencheur acte2_montcimes, l'Édition de printemps jugée en entier", due.call("atelier") == "acte2_montcimes")
	var mon: String = "\n".join((t.recit_due("atelier")["lignes"] as Array).map(func(l: Dictionary) -> String: return String(l["texte"])))
	check.call("récit: Montcimes nomme la vraie catégorie gagnée, pas de « meilleure greffe »", mon.contains("La plus belle couronne : Clairsève.") and not mon.contains("greffe"), mon)
	t.recit_play_done("acte2_montcimes")
	# L'acte III.
	t.labo = 2
	t.labo_debut = t.day
	check.call("récit: déclencheur acte3_theme, l'arrivée au Jardin des Hespérides", t.recit_seen("arrivee_hesperides") and due.call("atelier") == "acte3_theme")
	t.recit_play_done("acte3_theme")
	check.call("récit: déclencheur choix_d, au labo du Jardin", due.call("laboratoire") == "choix_d" and due.call("atelier") == "")
	t.day += 28
	check.call("récit: choix_d, sans visite au labo, se pose quatre semaines après le thème", due.call("atelier") == "choix_d")
	check.call("récit: choix D pas fait, le jury pèse justesse et originalité à égalité", t.jury_weights() == {"justesse": 1.0, "originalite": 1.0})
	var au: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	var bons0: int = au.bons
	check.call("récit: effet choix D audace, l'originalité pèse plus, 2 bons de modification, Fleur double et Port pleureur", au.choose_recit("choix_d", 1) == "" and au.recit_choice("d") == "audace" and au.jury_weights() == {"justesse": 0.5, "originalite": 1.5} and au.bons == bons0 + 2 and au.is_open("fleur_double") and au.is_open("pleureur"))
	var nv: int = t.varietes.size()
	check.call("récit: effet choix D fidèle, la justesse pèse plus, les variétés anciennes du poirier et du pommier du Parc, Couleur des fruits", t.choose_recit("choix_d", 0) == "" and t.recit_choice("d") == "fidele" and t.jury_weights() == {"justesse": 1.5, "originalite": 0.5} and t.varietes.size() == nv + 2 and int(t.stock.get("pyrus_communis@%d" % int(t.old_variety("poirier")["id"]), 0)) == 2 and int(t.stock.get("malus_domestica@%d" % int(t.old_variety("pommier")["id"]), 0)) == 2 and t.is_open("couleur_fruits"))
	# Les objectifs de l'acte III, puis la Grande Finale.
	var g3: Array = t.lab_goals()
	check.call("récit: acte III, quatre objectifs, le choix D est fait, pas encore la Finale", g3.size() == 4 and bool(g3[0]["fait"]) and not t.acte3_ready() and not t.finale_open())
	# Objectifs de l'acte III pas remplis à l'an 3 : la Grande Finale est repoussée d'un an, l'an 3 rejoue les éditions
	# de saison, et ni la Finale ni les saisons libres n'ont lieu (partie de la Coopérative jouée par un agent, 2026-12-22).
	var rp: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	rp.day = rp.game_day(102, 53)
	var brp: Dictionary = rp.end_week()
	check.call("récit: objectifs de l'acte III manqués à l'an 3, la Grande Finale est repoussée à l'an 4 (journal)", rp.finale_delay() == 1 and not rp.finale_open() and rp.finale_year() == 103 and (brp["demandes"] as Array).any(func(l: String) -> bool: return l.contains("repoussée")), str(brp["demandes"]))
	check.call("récit: Finale repoussée, l'an 3 rejoue les éditions de saison sans la Finale, l'an 4 a la Finale, pas de saisons libres", rp.edition_held(rp.edition_by_id("ete"), 102) and not rp.edition_held(rp.finale_edition(), 102) and rp.edition_held(rp.finale_edition(), 103) and not rp.edition_held(rp.edition_by_id("ete"), 103) and not rp.is_free_year(103) and rp.is_free_year(104))
	rp.day = rp.game_day(103, 53)
	rp.end_week()
	check.call("récit: toujours pas d'objectifs à l'an 4, la Finale passe à l'an 5", rp.finale_delay() == 2 and rp.finale_year() == 104 and rp.edition_held(rp.edition_by_id("ete"), 103))
	for k: int in 3:
		t.varietes.append({"id": t.varietes.size() + 1, "espece": "solanum_lycopersicum", "nom": "x", "z": {"fruits": 2.2}, "parents": [], "j": t.day, "origine": "edition"})
	(t.genes["jalons"] as Dictionary)["medaille:test"] = {"j": t.day}
	check.call("récit: acte III, les objectifs remplis", t.acte3_ready(), str(t.lab_goals()))
	t.day = t.game_day(102, 53)
	check.call("récit: la Grande Finale attend l'an 3", not t.finale_open() and due.call("atelier") == "")
	var b3: Dictionary = t.end_week()
	check.call("récit: objectifs remplis et an 3 commencé, la Grande Finale s'ouvre (journal)", t.finale_open() and t.recit.has("finale") and (b3["demandes"] as Array).any(func(l: String) -> bool: return l.contains("Grande Finale vous attend")), str(b3["demandes"]))
	check.call("récit: déclencheur finale_ouverture, la Grande Finale ouverte", due.call("atelier") == "finale_ouverture")
	t.recit_play_done("finale_ouverture")
	check.call("récit: pas de fin tant que la Grande Finale n'est pas jugée", t.finale_result().is_empty() and t.recit_ending() == "" and due.call("atelier") == "")
	# Les fins, lues dans le classement de la Grande Finale (une édition « finale » simulée ici).
	var fin_ed: Dictionary = t.finale_edition()
	fin_ed["categories"] = [{"id": "fleurs", "jour_jury": 172}, {"id": "fruits", "jour_jury": 200}]
	fin_ed.erase("categories_de")
	fin_ed.erase("theme")
	var jury: Dictionary = t._contest_data()["jury"]
	var hc: Array = [{"id": "haute_culture", "nom": "Haute-Culture", "raw": 1.0, "resume": ""}]
	jury["102:finale:fleurs"] = {"choix": 1, "jour": t.day, "notes": [100.0, 70.0], "equipes": hc}
	check.call("récit: une Grande Finale à moitié jugée n'a pas de classement", t.finale_result().is_empty())
	jury["102:finale:fruits"] = {"choix": 1, "jour": t.day, "notes": [60.0, 100.0], "equipes": hc}
	var r: Dictionary = t.finale_result()
	check.call("récit: finale_result, Clairsève 160, Haute-Culture 170, deuxième", bool(r.get("jouee", false)) and is_equal_approx(float(r["clairseve"]), 160.0) and is_equal_approx(float(r["haute_culture"]), 170.0) and int(r["rang"]) == 2, str(r))
	check.call("récit: fin par défaut, le Prix du public", t.recit_ending() == "prix_public" and due.call("atelier") == "fin_prix_public")
	var fl: Array = t.recit_due("atelier").get("lignes", [])
	check.call("récit: la fin dit le vrai vainqueur, la place de Clairsève, et le prix du public seulement s'il est gagné", not fl.is_empty() and String(fl[0]["texte"]) == "Haute-Culture remporte la Grande Finale. Clairsève termine deuxième." and fl.all(func(l: Dictionary) -> bool: return not String(l["texte"]).contains("{") and (bool(r["prix_public"]) or not String(l["texte"]).contains("prix du public"))), str(fl))
	t.voie = "conservatoire"
	while t.varietes_fideles() < 8:
		t.varietes.append({"id": t.varietes.size() + 1, "espece": "salvia_officinalis", "nom": "x", "z": {}, "parents": [], "j": t.day, "origine": "croisement"})
	check.call("récit: fin du Conservatoire, voie B, choix D fidèle, 8 variétés", t.recit_ending() == "conservatoire" and due.call("atelier") == "fin_conservatoire")
	t.voie = "cooperative"
	check.call("récit: pas de Conservatoire par la Coopérative", t.recit_ending() == "prix_public")
	jury["102:finale:fruits"]["notes"] = [90.0, 80.0]
	check.call("récit: fin du Grand Prix, Clairsève devant Haute-Culture", t.recit_ending() == "grand_prix" and due.call("atelier") == "fin_grand_prix" and int(t.finale_result()["rang"]) == 1)
	# Le journal du parcours.
	var pc: Array = t.parcours()
	check.call("récit: journal du parcours, A, B, C, D dans l'ordre", pc.map(func(e: Dictionary) -> String: return String(e["lettre"])) == ["A", "B", "C", "D"] and String(pc[0]["reponse"]).contains("ouvertes") and String(pc[2]["reponse"]).contains("serre") and t.journal.any(func(l: String) -> bool: return l.contains("choix C, « Le budget de Paul »")), str(pc))
	# Sauvegarde, et une partie d'avant le récit joué.
	var back: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	check.call("récit: une partie relue garde les choix, les places, la Finale et les scènes jouées", back.recit_choice("a") == "ouvrir" and back.recit_choice("c") == "serre" and back.recit_choice("d") == "fidele" and back.slots("serre") == 5 and back.finale_open() and back.recit_seen("acte3_theme") and back.jury_weights()["justesse"] == 1.5)
	var old: Dictionary = AtelierState.new_game(4252).to_dict()
	old.erase("recit")
	old["day"] = AtelierState.new_game(4252).game_day(100, 190)
	(old["vues"] as Dictionary)["prologue:jardiniers"] = true
	(old["vues"] as Dictionary)["prologue:atelier_pepe"] = true
	var ob: AtelierState = AtelierState.from_dict(old)
	check.call("récit: une partie d'avant ne rejoue pas les scènes dépassées, mais le choix A reste à faire", ob.recit_seen("prologue_haute_tige") and ob.recit_seen("acte1_fete_semis") and ob.recit_seen("prologue_carte") and String(ob.recit_due("atelier").get("id", "")) == "choix_a", str(ob.vues))
	# À l'écran : la carte ouvre « Clairsève, sur les toits », puis le choix A se fait par ses boutons.
	var w: AtelierState = AtelierState.new_game(4253)
	w.save_path = SAVE
	for sc: Dictionary in (w.cfg["prologue"] as Dictionary)["scenes"]:
		w.prologue_seen(String(sc["id"]))
	var tree_ref: SceneTree = host.get_tree()
	var prev: AtelierState = Game.atelier
	Game.atelier = w
	AtelierScreen.recit_auto = true
	var scr: AtelierScreen = (load("res://scripts/atelier/atelier_screen.gd") as GDScript).new() as AtelierScreen
	host.add_child(scr)
	await tree_ref.process_frame
	scr._recit_tick()
	check.call("récit: écran, rien à l'atelier au début", scr.recit_panel == null)
	scr.go("carte")
	scr._recit_tick()
	var pn: StoryPanel = scr.recit_panel
	check.call("récit: écran, la carte ouvre « Clairsève, sur les toits » dans le présentateur", pn != null and is_instance_valid(pn) and pn.title_l.text == "Clairsève, sur les toits" and pn.current_text().begins_with("Carl déplie la carte"), "" if pn == null else pn.title_l.text)
	for k: int in (w.recit_scene("prologue_carte")["lignes"] as Array).size():
		if pn != null and is_instance_valid(pn):
			pn.advanced.emit()
	await tree_ref.process_frame
	check.call("récit: écran, la dernière réplique ferme la scène, jouée et sauvegardée", scr.recit_panel == null and w.recit_seen("prologue_carte") and AtelierState.load_game(SAVE).recit_seen("prologue_carte"))
	scr.go("atelier")
	scr.play_recit(w.recit_scene("choix_a"))
	pn = scr.recit_panel
	for k: int in (w.recit_scene("choix_a")["lignes"] as Array).size():
		pn.advanced.emit()
	check.call("récit: écran, le choix A propose ses deux réponses", pn.choice_buttons().size() == 2 and scr.recit_panel == pn)
	pn.chosen.emit(1)
	await tree_ref.process_frame
	check.call("récit: écran, « Garder fermé » ferme la scène et fait le choix", scr.recit_panel == null and w.recit_choice("a") == "fermer" and w.is_open("fleur_double"))
	scr.go("journal")
	await tree_ref.process_frame
	check.call("récit: écran, le journal montre le parcours", scr.find_child("Parcours_A", true, false) != null)
	AtelierScreen.recit_auto = false
	scr.queue_free()
	Game.atelier = prev
	await tree_ref.process_frame
