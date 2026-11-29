class_name ScriptedOps
extends RefCounted
## Opérations scriptées « annee:jour:op:arg » (jour 1..365, comme DENDRO_DOY ; jour moteur = annee × 365 + jour − 1),
## communes à DENDRO_PRUNE (prune_tool.gd), au canon du récit (story/canon.json) et à l'exemple Rust story_matrix.
## Ops : raise (m), top (m), coppice, pollard, thin, reduce, limb…, storm (m/s), drought (1 / 0).
## Suffixe « ?vivant » : l'op n'est appliquée que si le tronc vit. Argument « $G » : la rafale du canon.


## Une op : {day, op, arg (float), g (bool : l'argument est $G), if_alive (bool), text}. {} si mal formée.
static func parse_one(part: String) -> Dictionary:
	var body: String = part.strip_edges()
	var if_alive: bool = body.ends_with("?vivant")
	if if_alive:
		body = body.trim_suffix("?vivant")
	var f: PackedStringArray = body.split(":")
	if f.size() < 3 or not f[0].is_valid_int() or not f[1].is_valid_int():
		return {}
	var g: bool = f.size() > 3 and f[3] == "$G"
	return {"day": int(f[0]) * 365 + maxi(int(f[1]) - 1, 0), "op": f[2], "arg": 0.0 if g or f.size() <= 3 else float(f[3]),
		"g": g, "if_alive": if_alive, "text": part}


## Une liste « a;b;c » ou un tableau de chaînes, triée par jour (tri stable : l'ordre d'écriture le même jour est gardé).
static func parse(spec: Variant) -> Array:
	var parts: Array = []
	if spec is String:
		parts = Array((spec as String).split(";", false))
	elif spec is Array:
		parts = spec
	var out: Array = []
	for p: Variant in parts:
		var e: Dictionary = parse_one(str(p))
		if not e.is_empty():
			e["order"] = out.size()
			out.append(e)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["day"]) < int(b["day"]) or (int(a["day"]) == int(b["day"]) and int(a["order"]) < int(b["order"])))
	return out


## Applique une op sur un TreeSim déjà au bon jour. Rend le nombre de coupes / dégâts (1 pour une sécheresse).
## `storm` d'argument $G est sauté sur un arbre déjà couché.
static func apply(sim: TreeSim, e: Dictionary, g_ms: float) -> int:
	if bool(e.get("if_alive", false)) and not sim.get_trunk_alive():
		return 0
	var arg: float = g_ms if bool(e.get("g", false)) else float(e["arg"])
	match String(e["op"]):
		"drought":
			sim.set_drought(arg > 0.5)
			return 1
		"storm":
			if bool(e.get("g", false)) and sim.get_uprooted().x >= 0.0:
				return 0
			return sim.storm(arg)
		"top", "raise", "coppice", "pollard", "thin", "reduce":
			return sim.prune_op(String(e["op"]), arg)
	return 0
