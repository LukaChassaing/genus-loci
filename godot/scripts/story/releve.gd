class_name Releve
extends RefCounted
## Le relevé (§3.4, §6.3) : l'unique pont de la simulation vers le texte. Lu sur un TreeSim (sans affichage ou celui
## de main.gd), figé dans un Dictionary `rel.*` stocké avec la ligne. Le classement de l'état ne lit que des champs
## numériques, jamais le libellé `cause` (affichage seulement).

## Calibrations de récit (lot 0, docs/jeu/matrice.md) :
## part des racines en couches saturées au-delà de laquelle le texte dit « la terre était pleine d'eau ».
const SATURE_RACINES: float = 0.10
## Un cerne « retenu » est plus étroit que cette part de la médiane des dix précédents.
const CERNE_RETENU: float = 0.5
## Fenêtre de l'année étroite récente (indices 168 à 224, 1970 à 2026).
const MIN_RECENT_DEBUT: int = 168
const MIN_RECENT_FIN: int = 224
const T1987_TEXTE: Dictionary = {-1: "Il tient.", 2: "Une charpentière tombe.", 1: "La cime casse.",
	0: "Le tronc casse. Les bourgeons latents repartiront.", 3: "Il est déraciné."}


## get_mechanics(g) une fois la recherche des vitesses critiques finie (fil de travail de la liaison, ~1 s au plus).
static func mechanics(sim: TreeSim, g: float) -> Dictionary:
	var m: Dictionary = sim.get_mechanics(g)
	var t0: int = Time.get_ticks_msec()
	while bool(m.get("critical_pending", false)) and Time.get_ticks_msec() - t0 < 8000:
		OS.delay_msec(5)
		m = sim.get_mechanics(g)
	return m


## Relevé de la veille de la tempête finale (« pré »).
static func pre(sim: TreeSim, g: float, out: Dictionary) -> void:
	var up: bool = sim.get_uprooted().x >= 0.0
	if not up and sim.get_trunk_alive():
		var m: Dictionary = mechanics(sim, g)
		out["crit_deracinement"] = float(m.get("critical_uproot", -1.0))
		out["crit_tronc"] = float(m.get("critical_stem", -1.0))
		out["crit_branche"] = float(m.get("critical_limb", -1.0))
		out["premier_mode"] = String(m.get("first_label", ""))
		out["premier_mode_kmh"] = float(m.get("first_speed", -1.0)) * 3.6
		out["racines_saturees"] = float(m.get("saturated_root_fraction", 0.0))
	else:
		for k: String in ["crit_deracinement", "crit_tronc", "crit_branche", "premier_mode_kmh"]:
			out[k] = -1.0
		out["premier_mode"] = ""
		out["racines_saturees"] = 0.0
	out["sol_sature"] = float(out["racines_saturees"]) >= SATURE_RACINES
	out["eau_sol"] = sim.get_soil_water()
	out["hauteur_m"] = sim.get_height_m()
	out["dbh_cm"] = sim.get_trunk_diameter_cm()
	out["age_ans"] = sim.get_age_years()
	out["collet_cm"] = sim.get_collar_diameter_cm()
	var pm: Dictionary = sim.get_prune_metrics()
	out["recoupes"] = int(pm.get("pollard_max_recuts", 0))
	out["tetes"] = int(pm.get("pollard_heads", 0))
	out["_vent_avant"] = sim.get_wind_history().size()


## Relevé du lendemain (« post ») et classement. `felled` : l'abattage canonique (coppice de 1917) a été appliqué.
static func post(sim: TreeSim, canon: Dictionary, final_day: int, felled: bool, out: Dictionary) -> void:
	var yz: int = int(canon.get("annee_zero", 1802))
	var g: float = float(canon.get("G", 35.0))
	out["rafale_ms"] = g
	out["rafale_kmh"] = g * 3.6
	var hist: Array = sim.get_wind_history()
	var new: Array = []
	for i: int in range(int(out.get("_vent_avant", hist.size())), hist.size()):
		if int(hist[i]["day"]) == final_day:
			new.append(hist[i])
	var vit: Dictionary = sim.get_vitality()
	var pm: Dictionary = sim.get_prune_metrics()
	var death: int = int(vit.get("death_age", -1))
	var kinds: Array = new.map(func(d: Dictionary) -> int: return int(d["kind"]))
	var etat: String = "intact"
	if felled and int(pm.get("sprouts", 0)) > 0:
		etat = "mort_abattu_rejets"
	elif felled:
		etat = "mort_abattu"
	elif sim.get_uprooted().x >= 0.0:
		etat = "deracine"
	elif death >= 0 and bool(vit.get("resprouted", false)):
		etat = "mort_rejets"
	elif death >= 0 and bool(vit.get("standing_dead", false)) and not bool(vit.get("collapsed", false)):
		etat = "mort_sur_pied"
	elif death >= 0 and bool(vit.get("collapsed", false)):
		etat = "mort_effondre"
	elif death >= 0:
		etat = "mort_autre"
	elif 0 in kinds:
		etat = "tronc_casse"
	elif 1 in kinds:
		etat = "cime_cassee"
	elif 2 in kinds:
		etat = "branches"
	out["etat"] = etat
	out["etat_texte"] = StoryText.ETAT_TEXTE.get(etat, etat)
	out["vivant"] = etat in ["tronc_casse", "cime_cassee", "branches", "intact", "mort_abattu_rejets", "mort_rejets"]
	out["nb_degats_2026"] = new.size()
	out["casse_hauteur_m"] = -1.0
	for d: Dictionary in new:
		if int(d["kind"]) in [0, 1]:
			out["casse_hauteur_m"] = float(d["height_m"])
			break
	var upd: float = sim.get_uprooted().x
	out["annee_deracinement"] = yz + int(upd) / 365 if upd >= 0.0 else -1
	# death_age (vitality.rs) est l'âge à la mort, soit l'indice de l'année de la mort + 1.
	out["annee_mort"] = yz + death - 1 if death >= 0 else -1
	out["rejets"] = bool(vit.get("resprouted", false)) or int(pm.get("sprouts", 0)) > 0
	out["cause_libelle"] = String(vit.get("cause", ""))
	out["abattu"] = felled
	# 1987 : le dégât le plus grave (déracinement > tronc > cime > branche).
	var sev: Dictionary = {3: 4, 0: 3, 1: 2, 2: 1}
	var k87: int = -1
	for d: Dictionary in hist:
		if bool(d["storm"]) and int(d["year"]) == 185 and int(sev.get(int(d["kind"]), 0)) > int(sev.get(k87, 0)):
			k87 = int(d["kind"])
	out["t1987_kind"] = k87
	out["t1987_texte"] = T1987_TEXTE.get(k87, "")
	rings(sim, yz, out)
	var last_cut: int = -1
	for e: Dictionary in sim.get_prune_journal():
		if not bool(e["natural"]):
			last_cut = maxi(last_cut, yz + int(e["year"]))
	out["derniere_emonde"] = last_cut
	out["annees_retenues"] = annees_retenues(sim, yz)
	out["hash"] = sim.get_state_hash()
	out.erase("_vent_avant")


## Cernes : nombre, 1976 et la décennie d'avant, l'année la plus étroite depuis 1970.
static func rings(sim: TreeSim, yz: int, out: Dictionary) -> void:
	var w: PackedFloat32Array = sim.get_ring_widths()
	out["nb_cernes"] = w.size()
	out["annee_germination"] = yz
	out["largeurs"] = Array(w)
	out["stress"] = Array(sim.get_ring_stress())
	out["early"] = Array(sim.get_ring_earlywood_fraction())
	out["forced"] = Array(sim.get_ring_forced_drought())
	if w.size() > 174:
		var base: float = 0.0
		for i: int in range(164, 174):
			base += w[i]
		base /= 10.0
		out["cerne_1976_mm"] = w[174]
		out["cerne_1966_1975_mm"] = base
		out["cerne_1976_rapport"] = w[174] / base if base > 0.0 else 0.0
	var best: int = -1
	for i: int in range(MIN_RECENT_DEBUT, mini(MIN_RECENT_FIN + 1, w.size())):
		if best < 0 or w[i] < w[best]:
			best = i
	out["indice_cerne_min_recent"] = best
	out["annee_cerne_min_recent"] = yz + best if best >= 0 else -1
	out["cerne_min_recent_mm"] = w[best] if best >= 0 else 0.0


## Les années que le bois a retenues (§3.4) : sécheresse forcée, cerne étroit, tempête, coupe, première et dernière.
static func annees_retenues(sim: TreeSim, yz: int) -> Array:
	var w: PackedFloat32Array = sim.get_ring_widths()
	var forced: PackedByteArray = sim.get_ring_forced_drought()
	var years: Dictionary = {}
	for i: int in w.size():
		var narrow: bool = false
		if i >= 10:
			var prev: Array = Array(w.slice(i - 10, i))
			prev.sort()
			narrow = w[i] < CERNE_RETENU * float(prev[prev.size() / 2])
		if (i < forced.size() and forced[i] != 0) or narrow or i == 0 or i == w.size() - 1:
			years[yz + i] = true
	for d: Dictionary in sim.get_wind_history():
		if bool(d["storm"]):
			years[yz + int(d["year"])] = true
	for e: Dictionary in sim.get_prune_journal():
		if not bool(e["natural"]):
			years[yz + int(e["year"])] = true
	var out: Array = years.keys()
	out.sort()
	return out


## Relevé d'un jalon (C2, C4) : hauteur, diamètre, houppier, vigueur, vie du tronc.
static func milestone(sim: TreeSim, key: String, out: Dictionary) -> void:
	var vit: Dictionary = sim.get_vitality()
	match key:
		"h1812":
			out["h1812_m"] = sim.get_height_m()
		"arret_1827":
			out["vivant_1827"] = sim.get_trunk_alive()
			out["h1827_m"] = sim.get_height_m()
			out["dbh1827_cm"] = sim.get_trunk_diameter_cm()
			out["houppier1827_m"] = sim.get_crown_radius_m()
			out["vigueur1827"] = float(vit.get("vigour", 0.0))
			var st: PackedFloat32Array = sim.get_ring_stress()
			var s: float = 0.0
			for i: int in mini(25, st.size()):
				s += st[i]
			out["stress_moyen_1802_1826"] = s / maxf(1.0, float(mini(25, st.size())))
			var death: int = int(vit.get("death_age", -1))
			out["annee_mort"] = int(1801 + death) if death >= 0 else -1
			out["cause_libelle"] = String(vit.get("cause", ""))
			out["rejets"] = bool(vit.get("resprouted", false))
			out["nb_cernes"] = sim.get_ring_widths().size()
		"h1851":
			out["h1851_m"] = sim.get_height_m()
		"dbh1917":
			out["dbh1917_cm"] = sim.get_trunk_diameter_cm()
			out["vivant_1917"] = sim.get_trunk_alive()
