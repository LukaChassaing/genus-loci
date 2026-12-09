class_name ContestJury
extends RefCounted
## Jury du concours (docs/jeu/seed_master.md §3) : fait pousser une entrée avec le moteur jusqu'au jour du jury,
## puis la note à partir de ce que le moteur calcule. Aucune règle propre à une espèce : les épreuves, leurs
## espèces et leurs dates viennent du fichier de l'édition (godot/data/concours/*.json).
##
## Tout ce qui est réglage de jeu (jours du jury, pondérations, arrosage hebdomadaire, seuil de maturité) est
## un CHOIX DE CONCEPTION, pas un fait botanique ; les constantes ci-dessous le disent.

const DAYS_PER_YEAR: int = 365
## Réglage de jeu : un fruit est « mûr » pour le jury à partir de cette maturité (0..1 du moteur).
const RIPE_MATURITY: float = 0.9
## Réglage de jeu : l'option « arroser » apporte cette lame d'eau une fois par semaine (mm).
const WEEKLY_WATER_MM: float = 15.0
## Réglage de jeu : l'option « pailler » couvre le sol à cette fraction.
const MULCH_COVER: float = 0.8

## Types d'épreuve connus du jury (le champ `type` d'une épreuve).
const KIND_BLOOM: String = "floraison"
const KIND_GARDEN: String = "potager"
const KIND_YOUNG_TREE: String = "jeune_arbre"
const KIND_FRUIT: String = "fruits"


## Fait pousser une entrée et renvoie le TreeSim au jour du jury.
## `epreuve` : la définition de l'épreuve (fichier de l'édition). `entry` : {espece, graine, semis?, arroser?, pailler?}.
## `weather_seed` : la météo de l'année (la même pour toutes les villes le jour du concours).
static func grow(epreuve: Dictionary, entry: Dictionary, weather_seed: int) -> TreeSim:
	var sim: TreeSim = TreeSim.new()
	var idx: int = sim.find_species(String(entry["espece"]))
	if idx < 0:
		return null
	sim.set_species(idx)
	sim.reset(int(entry["graine"]))
	sim.reseed_weather(weather_seed)
	var jury_day: int = int(epreuve["jour_jury"]) + int(epreuve.get("age_ans", 0)) * DAYS_PER_YEAR
	if sim.is_bed():
		_grow_bed(sim, entry, jury_day)
	else:
		sim.advance_days(float(jury_day))
	return sim


## `stay` jours avant le jury, `go` emmène le lit au jardin du concours (le séjour sur le terrain).
static func _grow_bed(sim: TreeSim, entry: Dictionary, jury_day: int, stay: int = 0, go: Callable = Callable()) -> void:
	sim.garden_action("auto", 0.0)  # le jardinier automatique sèmerait et récolterait à sa guise
	var sow: int = int(entry.get("semis", 0))
	var water: bool = bool(entry.get("arroser", false))
	var day: int = 0
	if sow > 0:
		sim.advance_days(float(sow))
		day = sow
	sim.garden_action("sow", 0.0)
	if bool(entry.get("pailler", false)):
		sim.garden_action("mulch", MULCH_COVER)
	var leave: int = jury_day - stay if stay > 0 and go.is_valid() else -1
	while day < jury_day:
		var step: int = mini(7, jury_day - day)
		if leave > day and leave < day + step:
			step = leave - day
		sim.advance_days(float(step))
		day += step
		if day == leave:
			go.call()
		if water and step == 7:
			sim.garden_action("water", WEEKLY_WATER_MM)


## Ce que le jury relève sur une entrée : {raw (la note brute), resume (texte court), mesures (Dictionary)}.
static func measure(kind: String, sim: TreeSim) -> Dictionary:
	if sim == null:
		return {"raw": 0.0, "resume": "absente", "mesures": {}}
	var vit: Dictionary = sim.get_vitality()
	var reserve: float = clampf(float(vit.get("reserve", 1.0)), 0.0, 1.0)
	var alive: bool = bool(vit.get("alive", true))
	if not alive:
		return {"raw": 0.0, "resume": "la plante est morte", "mesures": {}}
	match kind:
		KIND_BLOOM:
			var bloom: float = clampf(sim.get_flower_density(), 0.0, 1.0)
			var progress: float = clampf(sim.get_bloom_progress(), 0.0, 1.0)
			# Réglage de jeu : la floraison visible compte pour l'essentiel, la vigueur pour le reste.
			var raw: float = bloom * (0.6 + 0.4 * reserve)
			return {"raw": raw, "resume": _bloom_text(bloom, progress), "mesures": {"floraison": bloom, "avancement": progress, "vigueur": reserve}}
		KIND_GARDEN:
			var p: PackedFloat32Array = sim.get_bed_produce()
			var n_ripe: int = 0
			var n_all: int = 0
			var vol: float = 0.0
			var diam_sum: float = 0.0
			var i: int = 0
			while i + 12 < p.size():
				var length: float = p[i + 3]
				var diam: float = p[i + 4]
				var mat: float = p[i + 5]
				n_all += 1
				if mat >= RIPE_MATURITY:
					n_ripe += 1
					vol += diam * diam * maxf(length, diam)
					diam_sum += diam
				i += 13
			var mean_cm: float = 100.0 * diam_sum / float(n_ripe) if n_ripe > 0 else 0.0
			# La note brute : le volume des récoltes mûres (un panier plein de beaux calibres), en dm³.
			var raw_g: float = vol * 1000.0
			var txt: String = "aucun fruit mûr (%d en route)" % n_all if n_ripe == 0 else "%d mûrs sur %d, calibre moyen %s cm" % [n_ripe, n_all, UiStyle.num(mean_cm, 1)]
			return {"raw": raw_g, "resume": txt, "mesures": {"murs": n_ripe, "total": n_all, "calibre_cm": mean_cm}}
		KIND_YOUNG_TREE:
			var h: float = sim.get_height_m()
			var cr: float = sim.get_crown_radius_m()
			var d: float = sim.get_trunk_diameter_cm()
			# Réglage de jeu : la vigueur d'un jeune arbre = sa taille (hauteur et couronne) pondérée par ses réserves.
			var raw_t: float = (h + cr) * (0.5 + 0.5 * reserve)
			return {"raw": raw_t, "resume": "%s m de haut, couronne de %s m, tronc de %s cm" % [UiStyle.num(h, 2), UiStyle.num(2.0 * cr, 1), UiStyle.num(d, 1)], "mesures": {"hauteur_m": h, "couronne_m": 2.0 * cr, "tronc_cm": d, "vigueur": reserve}}
		KIND_FRUIT:
			var fd: float = clampf(sim.get_fruit_density(), 0.0, 1.0)
			var ripe: float = clampf(sim.get_fruit_ripeness(), 0.0, 1.0)
			# Réglage de jeu : les fruits visibles comptent quand ils sont mûrs (maturité de 0,5 à 0,9 : en proportion),
			# la vigueur pour le reste.
			var mat: float = clampf((ripe - 0.5) / 0.4, 0.0, 1.0)
			var raw_f: float = fd * mat * (0.6 + 0.4 * reserve)
			var t: String = "pas de fruits" if fd < 0.02 else ("chargé de fruits mûrs (%d %%)" % int(round(fd * 100.0)) if mat >= 1.0 else "fruits encore verts (%d %%)" % int(round(fd * 100.0)))
			return {"raw": raw_f, "resume": t, "mesures": {"fruits": fd, "maturite": ripe, "vigueur": reserve}}
	return {"raw": 0.0, "resume": "épreuve inconnue", "mesures": {}}


static func _bloom_text(bloom: float, progress: float) -> String:
	if progress <= 0.0:
		return "encore en boutons"
	if progress >= 1.0 and bloom < 0.05:
		return "déjà défleuri"
	if bloom >= 0.6:
		return "en pleine fleur (%d %%)" % int(round(bloom * 100.0))
	if progress < 0.5:
		return "commence à fleurir (%d %%)" % int(round(bloom * 100.0))
	return "en fin de floraison (%d %%)" % int(round(bloom * 100.0))


## Notes du jury pour une épreuve : chaque entrée reçoit 0..100, la meilleure note brute faisant 100.
## `raws` : notes brutes dans l'ordre des villes. Ex aequo à 0 : tout le monde à 0.
static func scores(raws: Array) -> Array:
	var best: float = 0.0
	for r: float in raws:
		best = maxf(best, r)
	var out: Array = []
	for r: float in raws:
		out.append(0.0 if best <= 0.0 else round(100.0 * r / best))
	return out
