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
	var s: AtelierState = AtelierState.new_game(4242)
	s.save_path = SAVE
	check.call("atelier: partie neuve, verger de départ", s.live_plants("verger").size() == 3 and s.live_plants("potager").is_empty())
	check.call("atelier: temps plein en début de semaine", s.time_left("Line") == s.budget("Line") and s.budget("Line") > 0)
	await _three_labs(check)
	_parc(check)
	_market(check)
	_contests(check)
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
	check.call("atelier: labo, modifier un sachet donne une variété d'un cran sur l'axe choisi", ed == "" and String(ev["origine"]) == "edition" and absf(float(ev["z"]["fruits"]) - minf(float(sb["fruits"]) + 1.0, 3.0)) < 1e-4 and absf(float(ev["z"]["precocite"]) - float(sb["precocite"])) < 1e-6 and s.values_of(cb) == before and s.credits == 50 - int(s.cfg.get("prix_modification", 10)) and int(s.stock.get(AtelierState.variety_key(ev), 0)) == 3 and int(s.stock.get(skey, 0)) == gardees - 1, ed)
	var lat: String = s.variety_latin(ev)
	check.call("atelier: nom latin, la variété modifiée a son épithète (« Prunus avium var. … »), le même à chaque lecture, le sachet garde le nom de l'espèce",
		lat.begins_with("Prunus avium var. ") and s.variety_latin(ev) == lat and s.variety_latin(sachet) == "Prunus avium" and s.plant_latin(cb) == "Prunus avium", lat)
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
	check.call("atelier: écran, barre du haut", scr.top_label.text.begins_with("Semaine 13"), scr.top_label.text)
	scr._on_poi("line")
	await tree_ref.process_frame
	check.call("atelier: la planche des jardins de Line, trois cadres", scr.place == "line" and scr.pois.pois.size() == 3 and scr.find_child("Cadre_serre", true, false) != null)
	scr._on_poi("zone_potager")
	await tree_ref.process_frame
	check.call("atelier: le cadre du potager ouvre sa fenêtre, plante et aperçu 3D", scr.modal.visible and scr.zone_open == "potager" and scr.find_child("Zone_Plante_%d" % tom, true, false) != null and scr.find_child("Apercu_3D", true, false) != null)
	s.cagette["solanum_lycopersicum"] = int(s.cagette.get("solanum_lycopersicum", 0)) + 3
	scr._harvest_note("solanum_lycopersicum", int(s.cagette["solanum_lycopersicum"]) - 3)
	check.call("marché: après une récolte, la fenêtre dit que les fruits sont dans la cagette", scr.find_child("Zone_Recolte", true, false) != null and scr.message.text.begins_with("3 tomates dans la cagette") and scr.message.text.contains("en haut"), scr.message.text)
	s.cagette.erase("solanum_lycopersicum")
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
	check.call("atelier: la planche du laboratoire, sa paillasse", scr.place == "laboratoire" and scr.side.visible and scr.find_child("Labo_Paillasse", true, false) != null)
	scr.lab_pick = ca
	s.labo = 0
	scr.lab_tab = "modifier"
	scr._place_scene()
	check.call("atelier: labo de l'Atelier, pas d'onglet Modifier, son nom et la progression", scr.find_child("Labo_Onglet_modifier", true, false) == null and scr.find_child("Labo_Onglet_croiser", true, false) != null and scr.lab_tab == "etudier" and (scr.find_child("Labo_Nom", true, false) as Label).text == s.lab_name() and scr.find_child("Labo_Progression", true, false) != null and scr.find_child("Labo_VersModifier", true, false) == null)
	# Le carnet d'objectifs : le cartouche du haut (chapitre, objectifs cochés), déplié au clic, une ligne par objectif.
	scr._refresh()
	var n_goals: int = s.lab_goals().size()
	check.call("atelier: carnet, le cartouche dit le chapitre et les objectifs", scr.carnet_button.text.begins_with("Chapitre 1 · ") and scr.carnet_button.text.ends_with("/%d" % n_goals) and scr.carnet_button.tooltip_text.contains("Pour ouvrir le labo de la Coopérative"))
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
	var dlg: DialogueBox = scr.find_child("Scene_Dialogue", true, false) as DialogueBox
	check.call("atelier: scène du deuxième labo, d'abord les deux lettres", dlg != null and dlg.current_text() == String(avant[0]["texte"]) and (scr.find_child("Scene_Titre", true, false) as Label).text == "Chapitre 2 · Deux lettres")
	for k: int in avant.size():
		scr._next_scene_line()
	check.call("atelier: scène, le choix B, deux réponses", dlg.choice_buttons().size() == 2 and dlg.current_text() == String(s.lab_choice()["note"]) and scr.lab_scene != null)
	dlg.choice_buttons()[0].pressed.emit()
	var lines: Array = s.lab_scene(1)
	check.call("atelier: scène, réponse la Coopérative, la scène d'Abel suit", s.voie == "cooperative" and s.voie_choisie and dlg.current_text() == String(lines[0]["texte"]) and (scr.find_child("Scene_Titre", true, false) as Label).text == "Chapitre 2 · Le labo de la Coopérative")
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
	check.call("carte: au premier labo, l'atelier et les lieux de l'acte I, sans labo 2 ni Hespérides", ids0.size() == 8 and "mairie" in ids0 and "marche" in ids0 and not "cooperative" in ids0 and not "hesperides" in ids0, str(ids0))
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
	scr._on_poi("lieu_marche")
	check.call("carte: le Marché mène à sa planche", scr.place == "marche" and not scr.modal.visible)
	scr.go("carte")
	scr._on_poi("lieu_arene_pres")
	check.call("carte: l'Arène des Prés mène à son concours", scr.place == "arene" and scr.arena_ed == "ete" and scr.find_child("Arene_Tableau", true, false) != null and scr.find_child("Arene_ete", true, false) != null)
	await tree_ref.process_frame
	check.call("carte: la première visite montre le tirage : Ève, les deux éventails, les deux cartes tirées", scr.draw_scene != null and scr.find_child("Tirage_familles", true, false) != null and scr.find_child("Tirage_criteres", true, false) != null and scr.find_child("Tirage_Dialogue", true, false) != null)
	var tdlg: DialogueBox = scr.find_child("Tirage_Dialogue", true, false) as DialogueBox
	check.call("carte: Ève annonce le tirage en bas, sur toute la largeur (« à l'honneur »), avec le nom du personnage", tdlg != null and String(tdlg.get_meta("replique", "")).contains("à l'honneur") and tdlg.size.x > scr.get_viewport_rect().size.x * 0.9 and tdlg.position.y > scr.get_viewport_rect().size.y * 0.6)
	var tok: Button = scr.find_child("Tirage_Continuer", true, false) as Button
	check.call("carte: le bouton Continuer du tirage est dans le bandeau d'Ève", tok != null and tdlg != null and Rect2(tdlg.position, tdlg.size).encloses(Rect2(tok.position, tok.size)))
	scr._close_draw()
	var ae: Dictionary = scr._arena_entry()
	var ib: Button = scr.find_child("Arene_Inscrire_ete", true, false) as Button
	if ib != null:
		ib.pressed.emit()
	check.call("carte: dans l'arène, la fenêtre d'inscription liste les plantes admises", ib != null and scr.modal.visible and scr.find_children("Arene_Plante_*", "", true, false).size() == s.contest_eligible(ae["categorie"]).size())
	scr._close()
	scr.go("carte")
	scr._on_poi("lieu_belvedere")
	check.call("carte: le Belvédère dit ce qu'on y fera", scr.modal.visible and scr.find_child("Carte_Revenir", true, false) != null)
	scr._close()
	scr._on_poi("lieu_mairie")
	check.call("carte: la Mairie mène aux demandes", scr.place == "demandes" and not scr.bg_under.visible)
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
	(scr.find_child("Parc_Graines", true, false) as Button).pressed.emit()
	await tree_ref.process_frame
	check.call("parc: récolter des graines depuis le panneau, la variété ancienne et son bouton Aller semer", s.varietes.size() == p_vars + 1 and not s.old_variety(p_id).is_empty() and scr.find_child("Parc_Semer", true, false) != null and (scr.find_child("Parc_Graines", true, false) as Button).disabled)
	s.voie = "cooperative"
	scr.go("laboratoire")
	scr.lab_pick = ca
	s.labo = 0
	scr._place_scene()
	s.labo = s.labs().size() - 1
	scr.lab_tab = "etudier"
	scr._place_scene()
	check.call("atelier: dernier labo, pas de progression affichée", scr.find_child("Labo_Progression", true, false) == null)
	check.call("atelier: labo, onglet Étudier, ses quatre onglets", scr.find_child("Labo_Onglet_modifier", true, false) != null and scr.find_child("Labo_VersCroiser", true, false) != null)
	scr.lab_a = ca
	scr.lab_b = cb
	scr.lab_tab = "croiser"
	scr._place_scene()
	check.call("atelier: labo, deux parents étudiés, la descendance prévue", scr.find_child("Labo_Prevision", true, false) != null and scr.find_child("Labo_Croiser", true, false) != null)
	await tree_ref.process_frame
	await tree_ref.process_frame
	var bench: Control = scr.find_child("Labo_Paillasse", true, false) as Control
	var xb: Control = scr.find_child("Labo_Croiser", true, false) as Control
	check.call("atelier: labo, le bouton Croiser tient dans la paillasse", bench != null and xb != null and xb.get_global_rect().end.y <= bench.get_global_rect().end.y + 0.5, "%s / %s" % [xb.get_global_rect() if xb else null, bench.get_global_rect() if bench else null])
	scr.lab_tab = "modifier"
	scr.lab_axis = "fruits"
	scr.lab_seed = ""
	scr._fill_side()
	scr._place_scene()
	var etabli: GenomeBench = scr.find_child("Labo_Etabli", true, false) as GenomeBench
	check.call("atelier: labo, onglet Modifier, l'établi du génome, l'aperçu et le bouton", etabli != null and scr.find_child("Labo_Apercu", true, false) is TraitPreview and etabli.has_locus("fruits") and scr.find_child("Labo_Modifier", true, false) != null and not etabli.has_locus("secheresse") and etabli.has_locus("secheresse", false))
	if etabli != null:
		# Choisir un trait ou un sens met l'établi à jour sur place (le même nœud, pas de reconstruction).
		var opened: Array = etabli.loci.filter(func(l: Dictionary) -> bool: return bool(l["open"]) and String(l["id"]) != etabli.axis)
		if not opened.is_empty():
			var other: String = String(opened[0]["id"])
			etabli.select(other)
			etabli.axis_picked.emit(other)
			etabli.set_sign(-1.0)
			etabli.sign_picked.emit(-1.0)
			check.call("atelier: labo, choisir un trait et un sens dans l'établi, sans reconstruire l'onglet", scr.find_child("Labo_Etabli", true, false) == etabli and scr.lab_axis == other and is_equal_approx(scr.lab_sign, -1.0) and (scr.find_child("Labo_Apercu", true, false) as TraitPreview).axis == other)
			scr.lab_axis = "fruits"
			scr.lab_sign = 1.0
	check.call("atelier: labo, onglet Modifier, les sachets à droite et pas les plantes ; celui de la plante choisie", scr.find_child("Labo_Sachet_" + ska.replace("@", "_v"), true, false) != null and scr.find_child("Labo_Plante_%d" % ca, true, false) == null and scr.lab_seed == ska and (scr.find_child("Labo_SachetNom", true, false) as Label).text == s.seed_name(ska), scr.lab_seed)
	# Les vrais clics dans l'établi : une perle ouverte choisit le trait, la moitié gauche de la réglette le sens.
	await tree_ref.process_frame
	etabli = scr.find_child("Labo_Etabli", true, false) as GenomeBench
	if etabli != null:
		etabli.set_sign(1.0)
		scr.lab_sign = 1.0
		var others: Array = etabli.loci.filter(func(l: Dictionary) -> bool: return bool(l["open"]) and String(l["id"]) != etabli.axis)
		if not others.is_empty():
			var oid: String = String(others[0]["id"])
			var click_bead: InputEventMouseButton = InputEventMouseButton.new()
			click_bead.button_index = MOUSE_BUTTON_LEFT
			click_bead.pressed = true
			click_bead.position = etabli._bead_pos(etabli._index(oid))
			etabli._gui_input(click_bead)
			var click_half: InputEventMouseButton = InputEventMouseButton.new()
			click_half.button_index = MOUSE_BUTTON_LEFT
			click_half.pressed = true
			click_half.position = Vector2(etabli.size.x * 0.25, GenomeBench.HELIX_H + 40.0)
			etabli._gui_input(click_half)
			check.call("atelier: labo, un clic sur une perle choisit le trait, un clic à gauche de la réglette le sens « moins »", scr.lab_axis == oid and is_equal_approx(scr.lab_sign, -1.0) and etabli.axis == oid, "%s %s" % [scr.lab_axis, scr.lab_sign])
		# « Modifier le génome » : l'animation se joue, puis la variété nouvelle est là et l'onglet Variétés s'ouvre.
		scr.lab_axis = "fruits"
		scr.lab_sign = 1.0
		s.used.clear()
		s.credits = maxi(s.credits, 999)
		s.modifs.clear()
		s.stock[ska] = maxi(int(s.stock.get(ska, 0)), 2)
		scr._place_scene()
		await tree_ref.process_frame
		var mb: Button = scr.find_child("Labo_Modifier", true, false) as Button
		var nv: int = s.varietes.size()
		var nst: int = int(s.stock[ska])
		check.call("atelier: labo, le bouton Modifier le génome est actif sur un sachet connu", mb != null and not mb.disabled, s.edit_seed_problem(ska))
		if mb != null and not mb.disabled:
			mb.pressed.emit()
			await tree_ref.create_timer(1.5).timeout
			check.call("atelier: labo, modifier le génome : la variété nouvelle, un sachet de moins, l'onglet Variétés", s.varietes.size() == nv + 1 and int(s.stock.get(ska, 0)) == nst - 1 and scr.lab_tab == "varietes", "%d/%d, %s" % [s.varietes.size(), nv + 1, scr.lab_tab])
		scr.lab_tab = "modifier"
		scr.lab_seed = ska
		scr._place_scene()
	s.stock[pkey] = 1
	scr.lab_pick = pear
	scr.lab_seed = pkey
	scr.lab_axis = "fruits"
	scr.lab_sign = 1.0
	scr._place_scene()
	check.call("atelier: labo, la jauge de distance à l'espèce et l'avertissement de curiosité", scr.find_child("Labo_Distance", true, false) != null and scr.find_child("Labo_Curiosite", true, false) != null)
	scr.lab_axis = "pleureur"
	(s.genes["ouverts"] as Array).append("pleureur")
	scr._place_scene()
	check.call("atelier: labo, l'aperçu du port pleureur", scr.find_child("Labo_Apercu", true, false) is TraitPreview and (scr.find_child("Labo_Apercu", true, false) as TraitPreview).axis == "pleureur")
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
	scr.lab_tab = "varietes"
	scr._place_scene()
	check.call("atelier: labo, onglet Variétés, une ligne par variété", (scr.find_child("Labo_Varietes", true, false) as Node).get_child_count() == s.varietes.size())
	check.call("atelier: labo, la curiosité dans la vitrine du labo", scr.find_child("Labo_Vitrine_%d" % int(ev3["id"]), true, false) != null)
	scr._on_poi("demandes")
	await tree_ref.process_frame
	check.call("atelier: le tableau des demandes", scr.place == "demandes" and (scr.find_child("Demandes_Tableau", true, false) as Node).get_child_count() == s.requests().size())
	check.call("atelier: la Mairie n'affiche pas les demandes des marchands", s.requests().size() == 3 and s.requests().all(func(q: Dictionary) -> bool: return not q.has("livrer")))
	# La planche du Marché : la cagette et ses ventes à droite, les demandes des marchands sur le tableau.
	s.cagette["solanum_lycopersicum"] = 30
	scr.go("marche")
	await tree_ref.process_frame
	check.call("marché: la planche du Marché, une planche peinte (ou celle de secours), la cagette et les demandes", scr.place == "marche" and scr.side.visible and scr.bg.texture != null and scr.find_child("Marche_Vendre_solanum_lycopersicum", true, false) != null and (scr.find_child("Marche_Demandes", true, false) as Node).get_child_count() == s.requests("marche").size())
	var cr_m: int = s.credits
	var quote: Dictionary = s.sale_quote("solanum_lycopersicum")
	(scr.find_child("Marche_Vendre_solanum_lycopersicum", true, false) as Button).pressed.emit()
	check.call("marché: le bouton Vendre crédite et vide la cagette", s.credits == cr_m + int(quote["credits"]) and int(s.cagette["solanum_lycopersicum"]) == 30 - int(quote["pieces"]) and int(quote["credits"]) > 0)
	# Les commandes : chacune dit comment la remplir, tiennent dans le tableau (deux colonnes), et mènent au jardin.
	var board: Rect2 = scr._art_rect(scr.BOARD)
	var fits: bool = true
	for c: Node in (scr.find_child("Marche_Demandes", true, false) as Node).get_children():
		fits = fits and (c as Control).get_global_rect().end.x <= board.end.x + 24.0
	check.call("marché: les commandes tiennent dans le tableau", fits)
	check.call("marché: chaque commande en cours dit comment la remplir", s.requests("marche").filter(func(q: Dictionary) -> bool: return String(q["etat"]) == "en cours").all(func(q: Dictionary) -> bool: return scr.find_child("Marche_Conseil_" + String(q["id"]), true, false) != null))
	var lettuce_go: Button = scr.find_child("Marche_Aller_marche_laitues", true, false) as Button
	if lettuce_go != null:
		lettuce_go.pressed.emit()
		await tree_ref.process_frame
		check.call("marché: « Aller à… » ouvre la zone du jardin où remplir la commande", scr.place in ["line", "carl", "grainotheque"] and (scr.place == "grainotheque" or scr.zone_open != ""), "%s / %s" % [scr.place, scr.zone_open])
		scr._close()
	scr._refresh()
	check.call("marché: la cagette en haut compte les pièces et mène au Marché", scr.cagette_button.text == str(s.cagette_total()))
	var topbar: Control = scr.find_child("Atelier_Haut", true, false) as Control
	check.call("atelier: la barre du haut tient dans l'écran (jusqu'au bouton Menu)", topbar.get_global_rect().end.x <= scr.get_viewport_rect().size.x - 8.0, str(topbar.get_global_rect()))
	scr.cagette_button.pressed.emit()
	await tree_ref.process_frame
	check.call("marché: clic sur la cagette, on est au Marché", scr.place == "marche")
	s.cagette["solanum_lycopersicum"] = 25
	scr._place_scene()
	check.call("marché: une commande livrable, le bouton Livrer remplace le conseil", not (scr.find_child("Marche_Conseil_marche_tomates", true, false) as Label).visible and not (scr.find_child("Marche_Livrer_marche_tomates", true, false) as Button).disabled)
	var lb: Button = scr.find_child("Marche_Livrer_marche_tomates", true, false) as Button
	check.call("marché: une demande de marchand se livre depuis le tableau", lb != null and not lb.disabled)
	if lb != null:
		lb.pressed.emit()
	check.call("marché: livrée, elle est accomplie", s.done.has("marche_tomates") and int(s.cagette["solanum_lycopersicum"]) == 5 and scr.find_child("Marche_Livrer_marche_tomates", true, false) == null)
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
	scr.go("atelier")
	await tree_ref.process_frame
	check.call("atelier: retour à l'atelier", scr.place == "atelier" and not scr.side.visible and not scr.back_button.visible)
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
	# Récolter des graines anciennes : une variété ancienne en sachets, la moitié des valeurs de l'arbre, une fois par an.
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
	check.call("labos: quatre objectifs pour ouvrir le labo suivant, aucun fait", t.lab_goals().size() == 4 and not t.lab_ready() and t.lab_goals().all(func(g: Dictionary) -> bool: return not bool(g["fait"])))
	t.etudes[str(int(t.live_plants("verger")[1]["id"]))] = 0
	t.varietes.append({"id": 1, "espece": "prunus_avium", "nom": "Merisier Clairsève n°1", "z": {"precocite": 0.4}, "parents": [1, 2], "j": 0, "origine": "croisement"})
	(t.genes["jalons"] as Dictionary)["variete_en_fleur:Carl"] = {"j": 0}
	check.call("labos: trois objectifs sur quatre, pas encore", t.lab_goals().filter(func(g: Dictionary) -> bool: return bool(g["fait"])).size() == 3 and not t.lab_ready() and String(t.lab_goals()[0]["compte"]) == "2 / 2")
	t.done["sauge_juin"] = 0
	var res: Dictionary = t.end_week()
	check.call("labos: tout est fait, la fin de semaine ouvre le deuxième labo et pose le choix B", t.labo == 1 and t.choice_pending() and String(res["labo"]).contains("deux lettres") and (t.lab_choice()["options"] as Array).size() == 2, String(res.get("labo", "")))
	check.call("labos: choix B, une voie inconnue est refusée", t.choose_voie("ailleurs") != "" and t.choice_pending())
	check.call("labos: choix B, le Conservatoire", t.choose_voie("conservatoire") == "" and not t.choice_pending() and t.voie == "conservatoire" and t.lab_name() == "Le labo du Conservatoire" and t.lab_art() == "atelier/labo_conservatoire" and String(t.journal[-1]).contains("le labo du Conservatoire ouvre ses portes"))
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
	var hv: String = t.harvest_old(String(trees[0]["id"]))
	var anc: Dictionary = t.old_variety(String(trees[0]["id"]))
	var anc_key: String = "%s@%d" % [String(anc.get("espece", "")), int(anc.get("id", 0))]
	var anc_zone: String = "foret" if t.category(String(anc.get("espece", ""))) in ["Feuillus", "Résineux"] else "verger"
	var sw: String = t.sow(anc_zone, anc_key)
	check.call("labos: carnet du Conservatoire, semer une variété ancienne la fait revivre", hv == "" and sw == "" and bool(t.lab_goals()[2]["fait"]), hv + sw)
	t.varietes.append({"id": t.varietes.size() + 1, "espece": "prunus_avium", "nom": "y", "z": {"couleur_fleurs": -1.7}, "parents": [1, 2], "j": 0, "origine": "croisement"})
	check.call("labos: carnet du Conservatoire rempli", t.lab_ready(), str(t.lab_goals()))
	# Le carnet de la Coopérative : des tomates modifiées, des ventes au Marché depuis l'ouverture du labo, une demande
	# d'un marchand, une variété marquée sur les fruits.
	t.voie = "cooperative"
	var goals_c: Array = t.lab_goals()
	check.call("labos: carnet de la Coopérative, cinq objectifs, ni tomates modifiées, ni ventes, ni demande de marchand (une demande de la Mairie ne compte pas)", goals_c.size() == 5 and not bool(goals_c[0]["fait"]) and not bool(goals_c[2]["fait"]) and not bool(goals_c[3]["fait"]) and not bool(goals_c[4]["fait"]) and t.done.has("sauge_juin") and not t.lab_ready(), str(goals_c))
	t.ventes.append({"j": t.labo_debut - 1, "espece": "solanum_lycopersicum", "n": 40, "credits": 80})
	check.call("labos: une vente d'avant l'ouverture du labo ne compte pas", t.lab_goals()[2]["compte"] == "0 / 50", str(t.lab_goals()[2]))
	t.ventes.append({"j": t.labo_debut, "espece": "solanum_lycopersicum", "n": 25, "credits": 50})
	t.done["marche_panier"] = t.day
	t.varietes.append({"id": t.varietes.size() + 1, "espece": "solanum_lycopersicum", "nom": "t", "z": {"fruits": 0.5}, "parents": [1], "j": 0, "origine": "edition"})
	t.varietes.append({"id": t.varietes.size() + 1, "espece": "prunus_avium", "nom": "z", "z": {"fruits": 1.6}, "parents": [1, 2], "j": 0, "origine": "croisement"})
	check.call("labos: carnet de la Coopérative rempli", t.lab_ready(), str(t.lab_goals()))
	t.voie = "conservatoire"
	check.call("labos: les objectifs du deuxième labo sont faits", t.lab_ready(), str(t.lab_goals()))
	t._check_lab()
	check.call("labos: le labo du Jardin des Hespérides, le dernier", t.labo == 2 and t.is_last_lab() and t.lab_goals().is_empty() and not t.lab_ready())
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


## Le Marché : la cagette remplie par les récoltes, les prix par espèce et par saison, la vente, les demandes des
## marchands, la sauvegarde.
static func _market(check: Callable) -> void:
	var m: AtelierState = AtelierState.new_game(4245)
	m.save_path = SAVE
	for p: Dictionary in m.live_plants("verger"):
		p["retiree"] = true  # seule la planche de laitues compte ici
	m.sims.clear()
	var lettuce: String = "lactuca_sativa"
	var e0: String = m.sow("potager", lettuce)
	var lid: int = int(m.live_plants("potager")[0]["id"]) if e0 == "" else -1
	var ripe: int = 0
	var w: int = 0
	while lid >= 0 and w < 20 and ripe <= 0:
		m.end_week()
		w += 1
		ripe = int((m.status(lid)["mesures"] as Dictionary).get("murs", 0))
	m.used.clear()
	var cr0: int = m.credits
	var seeds0: int = int(m.stock.get(lettuce, 0))
	var h: String = m.act(lid, "recolter")
	check.call("marché: récolter met les fruits mûrs dans la cagette, sans crédits ; Line garde une graine", ripe > 0 and h == "" and int(m.cagette.get(lettuce, 0)) == ripe and m.credits == cr0 and int(m.stock[lettuce]) == seeds0 + 1 and String(m.journal[-1]).contains("cagette"), "%d mûres, %s" % [ripe, h])
	check.call("marché: une récolte ne se refait pas sur les mêmes fruits", m.act(lid, "recolter") != "" and int(m.cagette.get(lettuce, 0)) == ripe)
	# Les prix : un réglage par espèce, plus cher hors de la pleine saison.
	var tom: String = "solanum_lycopersicum"
	var ent: Dictionary = (m.market()["prix"] as Dictionary)[tom]
	var j0: int = int(m.cfg.get("jour_depart", 0))
	var g_in: int = posmod(int(ent["pleine_saison"][0]) - j0, 365)
	var g_out: int = g_in - 30
	var p_in: Dictionary = m.market_price(tom, g_in)
	var p_out: Dictionary = m.market_price(tom, g_out)
	check.call("marché: prix de pleine saison et prix hors saison, plus haut", String(p_in["saison"]) == "pleine" and int(p_in["prix"]) == int(ent["prix"]) and String(p_out["saison"]) == "hors" and int(p_out["prix"]) == roundi(float(ent["prix"]) * float(m.market().get("bonus_hors_saison", 2.0))) and int(p_out["prix"]) > int(p_in["prix"]), "%s / %s" % [p_in, p_out])
	check.call("marché: une espèce sans prix prend le prix par défaut, sans saison", String(m.market_price("salvia_officinalis")["saison"]) == "" and int(m.market_price("salvia_officinalis")["prix"]) == int((m.market().get("prix_defaut", {}) as Dictionary).get("prix", 1)))
	# Vendre.
	m.day = g_in
	m.cagette[tom] = 10
	var cr1: int = m.credits
	var sv: String = m.sell(tom, 4)
	check.call("marché: vendre 4 tomates en pleine saison crédite, vide la cagette d'autant, s'écrit au journal", sv == "" and m.credits == cr1 + 4 * int(p_in["prix"]) and int(m.cagette[tom]) == 6 and int(m.ventes[-1]["n"]) == 4 and String(m.journal[-1]).contains("vente au Marché"), sv)
	check.call("marché: les crédits gagnés au Marché se comptent", m.market_earnings_since(g_in) == 4 * int(p_in["prix"]) and m.market_earnings_since(g_in + 1) == 0)
	# Le prix se fixe à la récolte : des tomates récoltées hors saison gardent leur prix ; garder des tomates de pleine
	# saison dans la cagette ne les fait pas monter.
	m.day = g_out
	m._to_cagette(tom, 3)
	m.day = g_in
	var cr_h: int = m.credits
	var sh: String = m.sell(tom, 4)
	check.call("marché: 3 tomates récoltées hors saison au prix hors saison, 1 au prix de pleine saison", sh == "" and m.credits == cr_h + 3 * int(p_out["prix"]) + int(p_in["prix"]) and m.off_season_count(tom) == 0 and int(m.cagette[tom]) == 5, sh)
	m.day = g_out
	var cr_k: int = m.credits
	m.sell(tom, 1)
	check.call("marché: vendue hors saison, une tomate de pleine saison garde son prix", m.credits == cr_k + int(p_in["prix"]))
	var lot_sp: String = ""
	for k: String in (m.market()["prix"] as Dictionary).keys():
		if int(((m.market()["prix"] as Dictionary)[k] as Dictionary).get("par", 1)) > 1:
			lot_sp = k
	if lot_sp != "":
		var par: int = int(m.market_price(lot_sp)["par"])
		m.cagette[lot_sp] = 2 * par + par / 2
		var cr2: int = m.credits
		var sl: String = m.sell(lot_sp)
		check.call("marché: vendu par lots entiers, le reste reste dans la cagette", sl == "" and int(m.cagette[lot_sp]) == par / 2 and m.credits == cr2 + 2 * int(m.market_price(lot_sp)["prix"]), sl)
		check.call("marché: pas assez pour un lot, vente refusée", m.sell(lot_sp).contains("pour un lot"))
	check.call("marché: rien à vendre, vente refusée", m.sell("cucurbita_pepo") != "")
	# Les demandes des marchands : livrées depuis la cagette, une récompense, une réussite de l'arbre des gènes.
	m.day = 0
	var reqs: Array = m.requests("marche")
	check.call("marché: des demandes de marchands, en cours, à part de la Mairie", reqs.size() >= 3 and reqs.all(func(q: Dictionary) -> bool: return String(q["etat"]) == "en cours" and q.has("livrer")))
	m.cagette[tom] = 5
	check.call("marché: pas assez de tomates, livraison refusée", m.deliver("marche_tomates").contains("Pas assez") and not m.done.has("marche_tomates"))
	m.cagette[tom] = 25
	var cr3: int = m.credits
	var rep3: int = m.reputation
	var dv: String = m.deliver("marche_tomates")
	check.call("marché: 20 tomates livrées, la demande est accomplie et récompensée", dv == "" and m.done.has("marche_tomates") and int(m.cagette[tom]) == 5 and m.credits == cr3 + 20 and m.reputation == rep3 + 10 and (m.genes["jalons"] as Dictionary).has("demande:marche_tomates"), dv)
	check.call("marché: une demande ne se livre qu'une fois", m.deliver("marche_tomates") != "")
	m.cagette = {tom: 5, lettuce: 5, "cucurbita_pepo": 4}
	check.call("marché: le panier veut trois légumes différents, 5 de chaque", m.deliver("marche_panier") != "")
	m.cagette["cucurbita_pepo"] = 9
	var pn: String = m.deliver("marche_panier")
	check.call("marché: le panier livré prend 5 de chaque", pn == "" and int(m.cagette[tom]) == 0 and int(m.cagette[lettuce]) == 0 and int(m.cagette["cucurbita_pepo"]) == 4, pn)
	m.day = 400
	var late: Array = m.requests("marche")
	var miss: Dictionary = late.filter(func(q: Dictionary) -> bool: return String(q["id"]) == "marche_laitues")[0]
	m.cagette[lettuce] = 50
	check.call("marché: une demande à date passée est manquée, sans date limite elle ne l'est jamais", String(miss["etat"]) == "manquée" and m.deliver("marche_laitues").contains("Trop tard") and late.all(func(q: Dictionary) -> bool: return q.has("avant") or String(q["etat"]) != "manquée"))
	# La sauvegarde : la cagette et les ventes sont relues ; une partie d'avant le Marché a une cagette vide.
	m.cagette_hors[lettuce] = 7
	var back: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	check.call("marché: cagette et ventes relues", back.cagette == m.cagette and back.off_season_count(lettuce) == 7 and back.ventes.size() == m.ventes.size() and back.market_earnings_since(0) == m.market_earnings_since(0) and back.cagette[lettuce] is int)
	var old: Dictionary = m.to_dict()
	old.erase("cagette")
	old.erase("ventes")
	var ob: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(old)))
	check.call("marché: une partie d'avant le Marché, cagette vide, aucune vente", ob.cagette.is_empty() and ob.ventes.is_empty() and ob.sell(tom) != "")


## Les concours joués avec les plantes de l'atelier : un concours par édition, thème du lieu (condition) et
## thème du jury (tiré chaque année) ; inscriptions, jury au jour exact, Haute-Culture sous la même météo, choix de
## la plante présentée, notes, récompenses, sauvegarde.
static func _contests(check: Callable) -> void:
	var t: AtelierState = AtelierState.new_game(4)
	t.save_path = SAVE
	var es: Array = t.contest_entries()
	check.call("concours: au début, l'édition d'été seule, ouverte aux inscriptions", es.size() == 1 and String(es[0]["edition"]["id"]) == "ete" and String(es[0]["etat"]) == "inscriptions")
	var ete: Dictionary = es[0]
	var vk: String = String(ete["cle"])
	var cat: Dictionary = ete["categorie"]
	var fam: Dictionary = cat.get("famille", {})
	var crit: Dictionary = cat.get("critere", {})
	check.call("concours: l'édition tire une carte Famille et une carte Critère", not fam.is_empty() and not crit.is_empty() and String(cat["titre"]).contains(String(fam["titre"])), String(cat.get("titre", "")))
	check.call("concours: le tirage est le même à chaque fois", t.resolve_cat(int(ete["annee"]), ete["edition"], (ete["edition"]["categories"] as Array)[0])["titre"] == cat["titre"])
	check.call("concours: le critère tiré est permis par la famille", not String(crit["id"]) in (fam.get("exclut", []) as Array))
	# Les paquets des lieux, sur 40 années : jamais une carte retirée par le lieu, ni une paire exclue.
	var ok_decks: bool = true
	var seen_f: Dictionary = {}
	for ed: Dictionary in t.contest_cfg()["editions"]:
		var c0: Dictionary = (ed["categories"] as Array)[0]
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
	check.call("concours: Montcimes retire les fruitiers et le potager de son paquet", not t.deck((hiver["categories"] as Array)[0], "familles").any(func(c: Dictionary) -> bool: return String(c["id"]) in ["fruitiers", "potager"]))
	check.call("concours: les sauges ne concourent pas aux plus gros légumes", not t.criteria_for((ete["edition"]["categories"] as Array)[0], t.card("familles", "sauges")).any(func(c: Dictionary) -> bool: return String(c["id"]) == "calibre"))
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
	check.call("concours: présenter la meilleure plante", t.present(vk, int(best)) == "" and (t.jury_result(vk)["notes"] as Array).size() == 2 and not vk in t.juries_waiting())
	check.call("concours: on ne présente qu'une fois", t.present(vk, int(best)) != "")
	# (Une ligne « nouveau rang » peut suivre celle du jury.)
	check.call("concours: le journal dit la note et la place", t.journal.slice(-2).any(func(l: String) -> bool: return l.contains("Haute-Culture") and l.contains("place")))
	var rang: int = int(t.jury_result(vk)["rang"])
	check.call("concours: +100 de réputation pour une première place, +30 pour une deuxième", t.reputation - rep_before == (100 if rang == 1 else 30), "%d -> %d, rang %d" % [rep_before, t.reputation, rang])
	check.call("concours: première place, médaille dans l'arbre des gènes ; deuxième, pas de médaille", (rang == 1) == (t.genes["jalons"] as Dictionary).keys().any(func(k: String) -> bool: return k.begins_with("medaille")))
	var tot: Array = t.edition_total(int(ete["annee"]), ete["edition"])
	check.call("concours: le total de l'édition", int(tot[2]) == 1 and int(tot[3]) == 1)
	var t2: AtelierState = AtelierState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	check.call("concours: inscriptions et résultats gardés à la sauvegarde", t2.jury_result(vk).has("notes") and int(t2.jury_result(vk)["choix"]) == int(best))
	var old: Dictionary = t.to_dict()
	old.erase("concours")
	check.call("concours: une sauvegarde d'avant les concours se relit", AtelierState.from_dict(old).contest_entries().size() == 1)
	# Au deuxième labo, Sablerive (automne) et Montcimes (hiver) s'ajoutent ; sans plante inscrite, Haute-Culture l'emporte.
	t.labo = 1
	var ids: Array = t.contest_entries().map(func(e: Dictionary) -> String: return String(e["edition"]["id"]))
	check.call("concours: au deuxième labo, l'automne et l'hiver s'ajoutent", "automne" in ids and "hiver" in ids and ids.size() == 3, str(ids))
	var au: Dictionary = t.contest_entries().filter(func(e: Dictionary) -> bool: return String(e["edition"]["id"]) == "automne")[0]
	check.call("concours: Sablerive retire les rosiers de son paquet", not t.deck((au["edition"]["categories"] as Array)[0], "familles").any(func(c: Dictionary) -> bool: return String(c["id"]) == "rosiers"))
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
	check.call("concours: inscrite sans plante, le jury mesure les plantes admises ce jour-là", (not admitted) or (jh.get("mesures", {}) as Dictionary).has(str(int(newcomer["id"]))), "%s ; %s" % [hk, str((jh.get("mesures", {}) as Dictionary).keys())])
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
	var nx: Array = t.contest_entries().filter(func(e: Dictionary) -> bool: return String(e["edition"]["id"]) == "ete")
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
