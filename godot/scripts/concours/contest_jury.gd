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


static func _grow_bed(sim: TreeSim, entry: Dictionary, jury_day: int) -> void:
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
	while day < jury_day:
		var step: int = mini(7, jury_day - day)
		sim.advance_days(float(step))
		day += step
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


# ------------------------------------------------ thèmes ------------------------------------------
# Les concours de l'atelier : chaque édition impose un thème du lieu (une condition : la plante le remplit le
# jour du jury ou ne concourt pas) et un thème du jury, tiré chaque année, qui classe les plantes. Tout se lit
# dans ce que le moteur expose (fleurs, leur couleur, fruits, taille) ; seuils et pondérations : réglages de jeu.

## Réglage de jeu : une plante est « en fleur » à partir de cette densité de fleurs (0..1 du moteur).
const IN_BLOOM: float = 0.1
## Réglage de jeu : un panier de potager de ce volume (dm³) compte comme un arbre pleinement chargé.
const FULL_BASKET_DM3: float = 5.0


## Les conditions de lieu connues : en fleur, fruits mûrs.
static func condition_met(cond: String, sim: TreeSim) -> bool:
	if sim == null or not bool(sim.get_vitality().get("alive", true)):
		return false
	match cond:
		"en_fleur":
			return sim.get_flower_density() >= IN_BLOOM
		"fruits_murs":
			return _fruit_load(sim) > 0.0
	return true


## Ce que dit le jury d'une plante qui ne remplit pas la condition du lieu.
static func condition_text(cond: String) -> String:
	match cond:
		"en_fleur":
			return "pas en fleur le jour du jury"
		"fruits_murs":
			return "pas de fruits mûrs le jour du jury"
	return ""


## La note d'une plante pour un thème : {raw, resume}. Hors condition du lieu : 0 et la raison.
static func judge(cond: String, theme: String, sim: TreeSim) -> Dictionary:
	if sim == null:
		return {"raw": 0.0, "resume": "absente"}
	if not bool(sim.get_vitality().get("alive", true)):
		return {"raw": 0.0, "resume": "la plante est morte"}
	if not condition_met(cond, sim):
		return {"raw": 0.0, "resume": condition_text(cond)}
	var reserve: float = clampf(float(sim.get_vitality().get("reserve", 1.0)), 0.0, 1.0)
	var fd: float = clampf(sim.get_flower_density(), 0.0, 1.0)
	var col: Color = sim.get_flower_color()
	var pct: int = int(round(fd * 100.0))
	match theme:
		"fleurs":
			return {"raw": fd * (0.6 + 0.4 * reserve), "resume": "en fleur à %d %%" % pct}
		"fleurs_bleues", "fleurs_blanches", "fleurs_roses", "fleurs_jaunes":
			var k: float = colour_match(theme, col)
			return {"raw": fd * k * (0.6 + 0.4 * reserve), "resume": "en fleur à %d %%, fleurs %s" % [pct, colour_name(col)]}
		"fruits":
			var ld: float = _fruit_load(sim)
			return {"raw": ld * (0.6 + 0.4 * reserve), "resume": "chargée de fruits mûrs à %d %%" % int(round(ld * 100.0))}
		"calibre":
			var m: Dictionary = measure(KIND_GARDEN, sim)
			var cm: float = float((m["mesures"] as Dictionary).get("calibre_cm", 0.0))
			return {"raw": cm, "resume": "calibre moyen %s cm" % UiStyle.num(cm, 1) if cm > 0.0 else "pas de légume mûr à mesurer"}
		"hauteur":
			var h: float = sim.get_height_m()
			return {"raw": h, "resume": "%s m de haut" % UiStyle.num(h, 2)}
		"symetrie":
			var sy: float = sim.get_crown_symmetry()
			return {"raw": sy, "resume": "couronne régulière à %d %%" % int(round(sy * 100.0))}
		"largeur":
			var w: float = 2.0 * sim.get_crown_radius_m()
			return {"raw": w, "resume": "couronne de %s m" % UiStyle.num(w, 1)}
		"tronc":
			var dcm: float = sim.get_trunk_diameter_cm()
			return {"raw": dcm, "resume": "tronc de %s cm" % UiStyle.num(dcm, 1)}
		"panier":
			var mg: Dictionary = measure(KIND_GARDEN, sim) if sim.is_bed() else {"raw": 0.0, "resume": "pas un légume"}
			return {"raw": float(mg["raw"]), "resume": String(mg["resume"])}
		"petit_fruit":
			# Le plus petit calibre moyen des légumes mûrs : la note brute est l'inverse du calibre (en cm).
			var mp: Dictionary = measure(KIND_GARDEN, sim) if sim.is_bed() else {"mesures": {}}
			var pc: float = float((mp["mesures"] as Dictionary).get("calibre_cm", 0.0))
			return {"raw": 1.0 / pc if pc > 0.0 else 0.0, "resume": "calibre moyen %s cm" % UiStyle.num(pc, 1) if pc > 0.0 else "pas de légume mûr à mesurer"}
		"fleur_nouvelle":
			# Des fleurs ouvertes, sur une plante loin de la moyenne de son espèce ; une curiosité ne concourt pas.
			var dd: Dictionary = species_distance(sim)
			if bool(dd.get("curiosite", false)):
				return {"raw": 0.0, "resume": "une curiosité de laboratoire : elle ne concourt pas"}
			var dist: float = clampf(float(dd.get("distance", 0.0)), 0.0, 1.0)
			return {"raw": fd * dist * (0.6 + 0.4 * reserve), "resume": "en fleur à %d %%, à %d %% de la borne de l'espèce" % [pct, int(round(dist * 100.0))]}
	return {"raw": 0.0, "resume": "thème inconnu"}


## Les fruits mûrs, 0..1 : un arbre, sa charge de fruits comptée quand ils sont mûrs ; un lit de potager, le
## volume de ses récoltes mûres rapporté à FULL_BASKET_DM3.
static func _fruit_load(sim: TreeSim) -> float:
	if sim.is_bed():
		var m: Dictionary = measure(KIND_GARDEN, sim)
		return clampf(float(m["raw"]) / FULL_BASKET_DM3, 0.0, 1.0)
	var fd: float = clampf(sim.get_fruit_density(), 0.0, 1.0)
	var mat: float = clampf((sim.get_fruit_ripeness() - 0.5) / 0.4, 0.0, 1.0)
	return fd * mat


## À quel point une couleur de fleur répond au thème, 0..1 (teinte et saturation ; réglage de jeu).
static func colour_match(theme: String, c: Color) -> float:
	var h: float = c.h
	var s: float = c.s
	match theme:
		"fleurs_blanches":
			return clampf((c.v - 0.75) / 0.15, 0.0, 1.0) * clampf((0.25 - s) / 0.15, 0.0, 1.0)
		"fleurs_bleues":
			return _band(h, 0.55, 0.80) * clampf(s / 0.25, 0.0, 1.0)
		"fleurs_roses":
			return maxf(_band(h, 0.85, 1.0), _band(h + 1.0, 1.0, 1.04)) * clampf((s - 0.12) / 0.2, 0.0, 1.0)
		"fleurs_jaunes":
			return _band(h, 0.09, 0.2) * clampf((s - 0.15) / 0.25, 0.0, 1.0)
	return 1.0


## 1 dans [a, b], décroît jusqu'à 0 à 0,04 de part et d'autre.
static func _band(h: float, a: float, b: float) -> float:
	return clampf(minf((h - a + 0.04) / 0.04, (b + 0.04 - h) / 0.04), 0.0, 1.0)


static func colour_name(c: Color) -> String:
	for t: String in ["fleurs_blanches", "fleurs_bleues", "fleurs_roses", "fleurs_jaunes"]:
		if colour_match(t, c) >= 0.5:
			return {"fleurs_blanches": "blanches", "fleurs_bleues": "bleues", "fleurs_roses": "roses", "fleurs_jaunes": "jaunes"}[t]
	return "d'une autre couleur"


## La distance d'une plante à la moyenne de son espèce, lue sur ses valeurs génétiques : {distance (0 = la
## moyenne, 1 = la borne), curiosite (au-delà de la borne)} (TreeSim.heredity_distance).
static func species_distance(sim: TreeSim) -> Dictionary:
	if sim == null:
		return {"distance": 0.0, "curiosite": false}
	return sim.heredity_distance(sim.get_breeding())


## Ce que le public voit d'une plante présentée : ses fleurs ouvertes et ses fruits mûrs (0..2). Réglage de jeu.
static func spectacle(sim: TreeSim) -> float:
	if sim == null or not bool(sim.get_vitality().get("alive", true)):
		return 0.0
	return clampf(sim.get_flower_density(), 0.0, 1.0) + _fruit_load(sim)
