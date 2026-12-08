class_name ContestSelftest
extends RefCounted
## Auto-test du concours (appelé par UiSelftest) : l'édition se lit, le jury est déterministe et le même pour
## les deux villes, le classement suit les notes, le simulateur ne voit pas la vraie météo, la date de semis
## compte, et l'écran du concours se construit et affiche les résultats.

const WEATHER: int = 4242


## Vrai quand `run` est allé au bout : une erreur de script l'interrompt sans échec visible (voir UiSelftest).
static var finished: bool = false


static func run(host: Node, check: Callable) -> void:
	finished = false
	var ed: ContestEdition = ContestEdition.load_edition()
	var eps: Array = ed.epreuves()
	check.call("concours: édition lue, 3 épreuves", eps.size() == 3, str(eps.size()))
	var known: bool = true
	var t: TreeSim = TreeSim.new()
	for ep: Dictionary in eps:
		known = known and String(ep["type"]) in [ContestJury.KIND_BLOOM, ContestJury.KIND_GARDEN, ContestJury.KIND_YOUNG_TREE]
		var ids: Array = ep.get("candidats", [ep.get("espece", "")])
		ids = ids + [String((ep["concordia"] as Dictionary)["espece"])]
		for sp: String in ids:
			known = known and t.find_species(sp) >= 0
	check.call("concours: types d'épreuve et espèces connus du moteur", known)

	# Déterminisme : la même année donne les mêmes notes.
	var ours: Dictionary = {}
	for ep: Dictionary in eps:
		ours[String(ep["id"])] = ed.default_entry(ep)
	var r1: Dictionary = ed.run(ours, WEATHER)
	var r2: Dictionary = ed.run(ours, WEATHER)
	check.call("concours: une même année donne les mêmes résultats", JSON.stringify(r1) == JSON.stringify(r2))

	# Haute-Culture est notée par le même jury, avec la même météo.
	var same_jury: bool = true
	for row: Dictionary in r1["epreuves"]:
		var ep: Dictionary = ed.epreuve(String(row["id"]))
		var m: Dictionary = ContestJury.measure(String(ep["type"]), ContestJury.grow(ep, ep["concordia"], WEATHER))
		var line: Dictionary = (row["lignes"] as Array)[1]
		same_jury = same_jury and String(line["ville"]) == ed.rival() and is_equal_approx(float(line["raw"]), float(m["raw"]))
	check.call("concours: Haute-Culture notée par le même jury et la même météo", same_jury)

	# Notes et classement.
	var notes_ok: bool = true
	var tot_city: float = 0.0
	var tot_rival: float = 0.0
	for row: Dictionary in r1["epreuves"]:
		var ls: Array = row["lignes"]
		var best: float = maxf(float(ls[0]["note"]), float(ls[1]["note"]))
		var any_raw: bool = float(ls[0]["raw"]) > 0.0 or float(ls[1]["raw"]) > 0.0
		notes_ok = notes_ok and (best == 100.0 if any_raw else best == 0.0)
		tot_city += float(ls[0]["note"])
		tot_rival += float(ls[1]["note"])
	check.call("concours: la meilleure entrée de chaque épreuve a 100", notes_ok)
	var tot: Dictionary = r1["totaux"]
	var ranking_ok: bool = is_equal_approx(float(tot[ed.city()]), tot_city) and is_equal_approx(float(tot[ed.rival()]), tot_rival)
	var expect_winner: String = ed.city() if tot_city > tot_rival else (ed.rival() if tot_rival > tot_city else "")
	ranking_ok = ranking_ok and String(r1["gagnant"]) == expect_winner
	check.call("concours: totaux et vainqueur suivent les notes", ranking_ok, "%s %d / %s %d" % [ed.city(), int(tot_city), ed.rival(), int(tot_rival)])

	# Le simulateur : plusieurs météos, qui ne sont pas celle de l'année, et des prévisions qui varient.
	var sauges: Dictionary = ed.epreuve("sauges")
	var f: Dictionary = ed.forecast(sauges, ed.default_entry(sauges), 5)
	var vals: Dictionary = {}
	for m: Dictionary in f["mesures"]:
		vals[snappedf(float((m["mesures"] as Dictionary).get("floraison", 0.0)), 0.01)] = true
	check.call("concours: prévision sur 5 années simulées, avec un texte", (f["mesures"] as Array).size() == 5 and String(f["texte"]).begins_with("Sur 5 années simulées"), String(f["texte"]))
	check.call("concours: les années simulées ne donnent pas toutes la même floraison", vals.size() > 1)

	# Le levier du potager : semer tôt donne des tomates mûres le jour du jury, semer tard non.
	var tom: Dictionary = ed.epreuve("tomates")
	var early: Dictionary = ed.default_entry(tom)
	early["semis"] = int(tom["semis_min"])
	var late: Dictionary = ed.default_entry(tom)
	late["semis"] = int(tom["semis_max"])
	var me: Dictionary = ContestJury.measure(ContestJury.KIND_GARDEN, ContestJury.grow(tom, early, WEATHER))
	var ml: Dictionary = ContestJury.measure(ContestJury.KIND_GARDEN, ContestJury.grow(tom, late, WEATHER))
	check.call("concours: la date de semis compte (tôt > tard)", float(me["raw"]) > float(ml["raw"]), "%s / %s" % [me["resume"], ml["resume"]])

	# L'écran.
	var tree: SceneTree = host.get_tree()
	var scr: ContestScreen = (load("res://scripts/concours/contest_screen.gd") as GDScript).new() as ContestScreen
	host.add_child(scr)
	await tree.process_frame
	check.call("concours: écran construit, une carte par épreuve", scr.find_child("Epreuve_sauges", true, false) != null and scr.find_child("Epreuve_verger", true, false) != null and scr.find_child("Epreuve_tomates", true, false) != null)
	var pb: Button = scr.find_child("Prevoir_verger", true, false) as Button
	pb.pressed.emit()
	check.call("concours: le bouton Prévoir affiche une prévision", String((scr.forecast_labels["verger"] as Label).text).begins_with("Sur "))
	scr.weather_seed = WEATHER
	scr.jury_button.pressed.emit()
	await tree.process_frame
	var title: Label = scr.find_child("Resultat_Titre", true, false) as Label
	check.call("concours: le jour du jury affiche les résultats", scr.results_panel.visible and title != null and title.text != "", title.text if title != null else "")
	scr.queue_free()
	await tree.process_frame
	finished = true
