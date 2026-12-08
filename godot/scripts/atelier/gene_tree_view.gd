class_name GeneTreeView
extends Control
## L'arbre des gènes dessiné (§6.14) : une graine en bas, les Traits qui s'ouvrent en éventail vers le haut (un rameau
## par famille, chacun sa couleur), les Parentés à gauche, les Alliances à droite. Les chemins vers les traits ouverts
## s'allument et la sève y coule ; un trait trouvé pulse ; un trait à venir reste en pointillé.
## Survoler un bourgeon le grossit et le montre dans la fiche (`hovered`) ; cliquer le choisit (`picked`).
## Données : `setup(branches, points, price)`, branches = [{key, label, icon, color, group ("traits" | "parentes" |
## "alliances"), leaves: [{key, label, state ("ouvert" | "trouve" | "atrouver" | "venir"), sub, axis}]}].

signal hovered(node: Dictionary)
signal picked(node: Dictionary)

const ROOT_GAP: float = 58.0
const SAP: Color = Color(1.0, 0.88, 0.52)

var branches: Array = []
var points: int = 0
var price: int = 2
## Nœuds calculés : {key, label, kind ("root" | "hub" | "leaf"), state, color, icon, pos, r, parent, angle, data}.
var nodes: Array = []
var hover: int = -1
var selected: int = -1
var _t: float = 0.0
var _grow: Dictionary = {}
var _bursts: Array = []
var _icons: Dictionary = {}
var _font: Font


func _init() -> void:
	custom_minimum_size = Vector2(760, 520)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = UiStyle.font(400)


func _ready() -> void:
	resized.connect(_layout)
	_layout()


func setup(b: Array, pts: int, pr: int) -> void:
	var keep: String = String(nodes[selected]["key"]) if selected >= 0 and selected < nodes.size() else ""
	branches = b
	points = pts
	price = pr
	_layout()
	selected = node_index(keep) if keep != "" else -1


func node_index(key: String) -> int:
	for i: int in nodes.size():
		if String(nodes[i]["key"]) == key:
			return i
	return -1


func node_at(i: int) -> Dictionary:
	return nodes[i] if i >= 0 and i < nodes.size() else {}


## Une éclosion sur un nœud (un trait qu'on vient d'ouvrir).
func burst(key: String) -> void:
	var i: int = node_index(key)
	if i >= 0:
		_bursts.append({"i": i, "t0": _t})


func _icon(name: String) -> Texture2D:
	if not _icons.has(name):
		_icons[name] = AtelierIcons.texture(name)
	return _icons[name]


func _root() -> Vector2:
	return Vector2(size.x * 0.5, size.y - ROOT_GAP)


## Demi-axes de l'éventail (largeur, hauteur) : tout l'espace de la vue.
func _radii() -> Vector2:
	return Vector2(size.x * 0.5 - 40.0, size.y - ROOT_GAP - 36.0)


## Un point de l'éventail : angle depuis la verticale (degrés), fraction du rayon.
func _at(a_deg: float, f: float) -> Vector2:
	var a: float = deg_to_rad(a_deg)
	var rr: Vector2 = _radii()
	return _root() + Vector2(sin(a) * f * rr.x, -cos(a) * f * rr.y)


func _layout() -> void:
	nodes.clear()
	if size.x < 10.0:
		return
	nodes.append({"key": "racine", "label": "La graine", "kind": "root", "state": "ouvert", "color": SAP, "icon": "semer", "pos": _root(), "r": 30.0, "parent": -1, "angle": 0.0, "data": {}})
	var traits: Array = branches.filter(func(b: Dictionary) -> bool: return String(b["group"]) == "traits")
	var span: float = 124.0
	for b: Dictionary in branches:
		var g: String = String(b["group"])
		var a: float
		var sw: float
		if g == "traits":
			var k: int = traits.find(b)
			sw = span / traits.size()
			a = -span * 0.5 + sw * (k + 0.5)
		else:
			sw = 28.0
			a = -80.0 if g == "parentes" else 80.0
		var leaves: Array = b.get("leaves", [])
		var any_open: bool = leaves.any(func(l: Dictionary) -> bool: return String(l["state"]) == "ouvert")
		var any_live: bool = leaves.any(func(l: Dictionary) -> bool: return String(l["state"]) != "venir")
		var hub_r: float = (0.40 if traits.find(b) % 2 == 0 else 0.52) if g == "traits" else 0.46
		var hi: int = nodes.size()
		nodes.append({"key": "rameau:" + String(b["key"]), "label": String(b["label"]), "kind": "hub", "state": "ouvert" if any_open else ("atrouver" if any_live else "venir"),
			"color": b["color"], "icon": String(b["icon"]), "pos": _at(a, hub_r), "r": 24.0, "parent": 0, "angle": a, "data": b})
		var n: int = leaves.size()
		var step: float = sw / maxf(n, 1.0) if g == "traits" else sw / maxf(n - 1, 1.0)
		for i: int in n:
			var l: Dictionary = leaves[i]
			var la: float = a + (i - (n - 1) * 0.5) * step
			var lr: float = [0.72, 0.98, 0.85][i % 3] if g == "traits" else (0.70 if i % 2 == 0 else 0.93)
			nodes.append({"key": String(l["key"]), "label": String(l["label"]), "kind": "leaf", "state": String(l["state"]), "color": b["color"], "icon": String(b["icon"]),
				"pos": _at(la, lr), "r": 19.0, "parent": hi, "angle": la, "data": l})
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	for i: int in nodes.size():
		var want: float = 1.22 if i == hover else (1.1 if i == selected else 1.0)
		_grow[i] = lerpf(float(_grow.get(i, 1.0)), want, 1.0 - exp(-delta * 14.0))
	_bursts = _bursts.filter(func(b: Dictionary) -> bool: return _t - float(b["t0"]) < 1.2)
	queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		var h: int = _pick((ev as InputEventMouseMotion).position)
		if h != hover:
			hover = h
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h >= 0 else Control.CURSOR_ARROW
			hovered.emit(node_at(h))
	elif ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var p: int = _pick((ev as InputEventMouseButton).position)
		if p >= 0:
			selected = p
			_bursts.append({"i": p, "t0": _t, "small": true})
			picked.emit(node_at(p))
			accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and hover >= 0:
		hover = -1
		hovered.emit({})


func _pick(p: Vector2) -> int:
	var best: int = -1
	var bd: float = 1e9
	for i: int in nodes.size():
		var d: float = p.distance_to(nodes[i]["pos"])
		if d < float(nodes[i]["r"]) + 8.0 and d < bd:
			best = i
			bd = d
	return best


# ------------------------------------------------ dessin -------------------------------------------------

## Le chemin d'un lien : une courbe douce qui part dans la direction de la branche (un rameau, pas un trait droit).
func _curve(i: int) -> PackedVector2Array:
	var n: Dictionary = nodes[i]
	var p: Dictionary = nodes[int(n["parent"])]
	var a: Vector2 = p["pos"]
	var b: Vector2 = n["pos"]
	var c: Vector2
	if String(p["kind"]) == "root":
		c = Vector2(a.x, lerpf(a.y, b.y, 0.75))
	else:
		c = a + (a - _root()).normalized() * a.distance_to(b) * 0.45
	var pts: PackedVector2Array = PackedVector2Array()
	for k: int in 25:
		var s: float = k / 24.0
		pts.append(a.lerp(c, s).lerp(c.lerp(b, s), s))
	return pts


func _lit(i: int) -> String:
	var n: Dictionary = nodes[i]
	return String(n["state"])


func _draw() -> void:
	if nodes.is_empty():
		return
	# Les arcs de repère (comme les cernes d'un tronc vu en coupe).
	for f: float in [0.46, 0.74, 0.97]:
		var arc: PackedVector2Array = PackedVector2Array()
		for k: int in 61:
			arc.append(_at(lerpf(-96.0, 96.0, k / 60.0), f))
		draw_polyline(arc, Color(1, 1, 1, 0.05), 1.5, true)
	# Les titres des trois parties.
	_text("T R A I T S", Vector2(size.x * 0.5, 14), 13, Color(UiStyle.ACCENT, 0.9))
	_text("P A R E N T É S", Vector2(70, size.y - 8), 13, Color(0.78, 0.62, 0.98, 0.9))
	_text("A L L I A N C E S", Vector2(size.x - 76, size.y - 8), 13, Color(0.45, 0.88, 0.82, 0.9))
	# Les liens : d'abord les éteints, puis les vivants, puis les allumés (avec la sève qui coule).
	for pass_: int in 3:
		for i: int in range(1, nodes.size()):
			var st: String = _lit(i)
			var col: Color = nodes[i]["color"]
			var pts: PackedVector2Array = _curve(i)
			match pass_:
				0:
					if st == "venir":
						_dashed(pts, Color(col, 0.22), 1.5)
				1:
					if st == "atrouver" or st == "trouve":
						draw_polyline(pts, Color(col, 0.30 if st == "atrouver" else 0.55), 2.0 if st == "atrouver" else 2.5, true)
				2:
					if st == "ouvert":
						var warm: Color = col.lerp(SAP, 0.35)
						draw_polyline(pts, Color(warm, 0.10), 14.0, true)
						draw_polyline(pts, Color(warm, 0.22), 7.0, true)
						draw_polyline(pts, warm.lightened(0.15), 3.0, true)
						for k: int in 3:
							var s: float = fmod(_t * 0.45 + k / 3.0 + i * 0.137, 1.0)
							var q: Vector2 = _along(pts, s)
							draw_circle(q, 4.5, Color(SAP, 0.25))
							draw_circle(q, 2.2, Color(1, 1, 0.9, 0.95))
	# Le chemin du bourgeon survolé, depuis la graine : une lumière blanche qui remonte la branche.
	var h: int = hover
	while h > 0:
		var hp: PackedVector2Array = _curve(h)
		draw_polyline(hp, Color(1, 1, 1, 0.10), 12.0, true)
		draw_polyline(hp, Color(1, 1, 0.92, 0.65), 2.0, true)
		h = int(nodes[h]["parent"])
	# Les nœuds.
	for i: int in nodes.size():
		_node(i)
	# Les éclosions.
	for b: Dictionary in _bursts:
		var i: int = int(b["i"])
		if i >= nodes.size():
			continue
		var age: float = (_t - float(b["t0"])) / (0.5 if bool(b.get("small", false)) else 1.2)
		if age > 1.0:
			continue
		var p: Vector2 = nodes[i]["pos"]
		var col: Color = Color(nodes[i]["color"]).lerp(SAP, 0.3)
		var rr: float = float(nodes[i]["r"]) * (1.0 + age * (1.2 if bool(b.get("small", false)) else 3.0))
		draw_arc(p, rr, 0, TAU, 40, Color(col, 1.0 - age), 3.0 * (1.0 - age) + 1.0, true)
		if not bool(b.get("small", false)):
			for k: int in 14:
				var ang: float = TAU * k / 14.0 + i
				var d: float = float(nodes[i]["r"]) + age * 70.0
				draw_circle(p + Vector2(cos(ang), sin(ang)) * d, 3.5 * (1.0 - age) + 0.5, Color(col.lightened(0.3), 1.0 - age))
	# Les points, sous la graine.
	var root: Vector2 = _root()
	_text("%d point%s de gènes  ·  un trait s'ouvre pour %d" % [points, "s" if points > 1 else "", price], root + Vector2(0, 50), 15, UiStyle.ACCENT if points >= price else UiStyle.TEXT_DIM)


func _node(i: int) -> void:
	var n: Dictionary = nodes[i]
	var p: Vector2 = n["pos"]
	var g: float = float(_grow.get(i, 1.0))
	var r: float = float(n["r"]) * g
	var col: Color = n["color"]
	var st: String = String(n["state"])
	var kind: String = String(n["kind"])
	var pulse: float = 0.5 + 0.5 * sin(_t * 3.0 + i)
	var tex: Texture2D = _icon(String(n["icon"]))
	var icon_a: float = 1.0
	match st:
		"ouvert":
			for k: int in 4:
				draw_circle(p, r + 4.0 + k * 4.0 + pulse * 2.0, Color(col.lerp(SAP, 0.3), 0.10 - k * 0.02))
			draw_circle(p, r, col.darkened(0.45))
			draw_arc(p, r, 0, TAU, 48, col.lerp(SAP, 0.45).lightened(0.2), 3.0, true)
		"trouve":
			draw_circle(p, r + 6.0 + pulse * 5.0, Color(col, 0.10 + 0.12 * pulse))
			draw_circle(p, r, Color(0.07, 0.09, 0.05, 0.92))
			draw_arc(p, r, 0, TAU, 48, col.lightened(0.1), 2.5, true)
			var sa: float = _t * 1.6 + i
			draw_arc(p, r + 5.0, sa, sa + 1.4, 16, Color(col.lightened(0.4), 0.9), 2.0, true)
			draw_arc(p, r + 5.0, sa + PI, sa + PI + 1.4, 16, Color(col.lightened(0.4), 0.9), 2.0, true)
		"atrouver":
			draw_circle(p, r, Color(0.06, 0.08, 0.05, 0.85))
			draw_arc(p, r, 0, TAU, 48, Color(col, 0.55), 2.0, true)
			icon_a = 0.55
		_:
			draw_circle(p, r, Color(0.05, 0.06, 0.04, 0.55))
			var seg: int = 16
			for k: int in seg:
				if k % 2 == 0:
					draw_arc(p, r, TAU * k / seg, TAU * (k + 1) / seg, 4, Color(0.8, 0.8, 0.75, 0.30), 1.5, true)
			icon_a = 0.22
	if i == selected:
		draw_arc(p, r + 9.0, 0, TAU, 48, Color(1, 1, 1, 0.85), 2.0, true)
	if tex != null:
		var s: float = r * (1.25 if kind == "leaf" else 1.4)
		draw_texture_rect(tex, Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, icon_a))
	if st == "trouve":
		# La pastille du prix.
		var bp: Vector2 = p + Vector2(r * 0.75, -r * 0.75)
		draw_circle(bp, 9.0, SAP if points >= price else Color(0.5, 0.45, 0.35))
		_text(str(price), bp + Vector2(0, 5), 12, Color(0.15, 0.12, 0.05))
	# Les noms : les rameaux toujours, les bourgeons en petit (plus lisibles au survol).
	if kind == "hub":
		_text(String(n["label"]), p + Vector2(0, r + 17), 14, col.lightened(0.25))
	elif kind == "leaf":
		# Les noms : ouverts et trouvés toujours ; les autres au survol (l'arbre reste lisible).
		if i == hover or i == selected or st == "ouvert" or st == "trouve":
			var lc: Color = Color(1, 1, 1, 0.97) if i == hover else col.lightened(0.4)
			_text(String(n["label"]), p + Vector2(0, r + 15), 14 if i == hover else 12, lc)


func _text(s: String, at: Vector2, px: int, col: Color) -> void:
	var w: float = _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string_outline(_font, at - Vector2(w * 0.5, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, Color(0.03, 0.05, 0.02, 0.85))
	draw_string(_font, at - Vector2(w * 0.5, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)


func _dashed(pts: PackedVector2Array, col: Color, w: float) -> void:
	for k: int in range(0, pts.size() - 1, 2):
		draw_line(pts[k], pts[k + 1], col, w, true)


func _along(pts: PackedVector2Array, s: float) -> Vector2:
	var f: float = s * (pts.size() - 1)
	var k: int = mini(int(f), pts.size() - 2)
	return pts[k].lerp(pts[k + 1], f - k)
