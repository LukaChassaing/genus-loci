class_name TraitRose
extends Control
## La rose des caractères d'une plante étudiée (labo, étude) : un pétale par caractère héréditaire de l'espèce,
## de la couleur de son rameau dans l'arbre des gènes. Le cercle en pointillé est la moyenne de l'espèce : un pétale
## qui le dépasse dit « plus » (plus précoce, plus de fruits…), un pétale plus court dit « moins ». Les caractères pas
## encore ouverts dans l'arbre des gènes sont des pétales pâles, en traits fins. Le survol d'un pétale l'allume et
## donne ses mots ; `petal_hovered` le dit à la légende.
## Données : `setup(petals, edit_max)`, petals = [{id, label, color, value, open, words}].

signal petal_hovered(id: String)

const INK: Color = Color(0.25, 0.20, 0.12)

var petals: Array = []
var edit_max: float = 3.0
var hover: int = -1
var _grow: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(280, 280)
	mouse_filter = Control.MOUSE_FILTER_STOP


func setup(p: Array, emax: float) -> void:
	petals = p
	edit_max = maxf(emax, 0.5)
	_grow = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if _grow < 1.0:
		_grow = minf(_grow + delta / 0.7, 1.0)
		queue_redraw()


func _center() -> Vector2:
	return size * 0.5


func _radius() -> float:
	return minf(size.x, size.y) * 0.5 - 10.0


## Rayon du cercle de l'espèce, et longueur d'un pétale pour la valeur `v` (écarts-types).
func _r_mean() -> float:
	return _radius() * 0.5


func _r_of(v: float) -> float:
	return clampf(_r_mean() * (1.0 + 1.6 * v / edit_max), _radius() * 0.15, _radius())


func _angle(i: int) -> float:
	return -PI * 0.5 + TAU * float(i) / float(maxi(petals.size(), 1))


func _petal_poly(i: int, r: float, width: float) -> PackedVector2Array:
	var a: float = _angle(i)
	var dir: Vector2 = Vector2.from_angle(a)
	var nrm: Vector2 = Vector2(-dir.y, dir.x)
	var c: Vector2 = _center()
	var pts: PackedVector2Array = []
	var steps: int = 18
	for k: int in steps + 1:
		var t: float = float(k) / float(steps)
		var w: float = sin(PI * pow(t, 0.75)) * width
		pts.append(c + dir * (t * r) + nrm * w)
	for k: int in range(steps, -1, -1):
		var t: float = float(k) / float(steps)
		var w: float = sin(PI * pow(t, 0.75)) * width
		pts.append(c + dir * (t * r) - nrm * w)
	return pts


func _draw() -> void:
	if petals.is_empty():
		return
	var c: Vector2 = _center()
	var n: int = petals.size()
	var width: float = clampf(_radius() * 2.2 / float(n), 7.0, 44.0)
	# Le cercle de l'espèce, en pointillé.
	var seg: int = 64
	for k: int in seg:
		if k % 2 == 0:
			var a0: float = TAU * float(k) / float(seg)
			var a1: float = TAU * float(k + 1) / float(seg)
			draw_line(c + Vector2.from_angle(a0) * _r_mean(), c + Vector2.from_angle(a1) * _r_mean(), Color(INK, 0.45), 1.5, true)
	draw_arc(c, _radius(), 0.0, TAU, 96, Color(INK, 0.12), 1.0, true)
	for i: int in n:
		var p: Dictionary = petals[i]
		var col: Color = p["color"]
		var open: bool = bool(p["open"])
		var r: float = lerpf(_r_mean() * 0.2, _r_of(float(p["value"])), ease(_grow, -1.6))
		var poly: PackedVector2Array = _petal_poly(i, r, width * (1.15 if i == hover else 1.0))
		var fill: Color = Color(col, 0.85 if open else 0.22)
		if i == hover:
			fill = fill.lightened(0.15)
		draw_colored_polygon(poly, fill)
		var edge: PackedVector2Array = poly.duplicate()
		edge.append(poly[0])
		draw_polyline(edge, Color(col.darkened(0.45), 0.9 if open else 0.45), 1.6 if open else 1.0, true)
		# Le bout du pétale : plus ou moins que l'espèce.
		var tip: Vector2 = c + Vector2.from_angle(_angle(i)) * r
		draw_circle(tip, 3.0 if open else 2.0, col.darkened(0.3))
	draw_circle(c, 6.0, Color(0.95, 0.82, 0.45))
	draw_arc(c, 6.0, 0.0, TAU, 24, Color(INK, 0.6), 1.2, true)


func petal_at(pos: Vector2) -> int:
	var d: Vector2 = pos - _center()
	if d.length() < 8.0 or d.length() > _radius() + 6.0:
		return -1
	var a: float = fposmod(d.angle() + PI * 0.5 + PI / float(maxi(petals.size(), 1)), TAU)
	return clampi(int(a / (TAU / float(maxi(petals.size(), 1)))), 0, petals.size() - 1)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var i: int = petal_at((event as InputEventMouseMotion).position)
		if i != hover:
			hover = i
			queue_redraw()
			petal_hovered.emit(String(petals[i]["id"]) if i >= 0 else "")
		tooltip_text = "" if i < 0 else "%s : %s" % [String(petals[i]["label"]), String(petals[i]["words"])]


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
		hover = -1
		queue_redraw()
		petal_hovered.emit("")
