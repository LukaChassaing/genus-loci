class_name PoiLayer
extends Control
## Points d'intérêt d'une scène peinte (§3.2) : polygones en coordonnées normalisées du tableau. Au survol, un liseré
## d'encre et une étiquette de un à trois mots ; au clic, `poi_clicked(id)`. Les PI restent discrètement visibles
## (trait pâle) pour que rien ne se cherche au pixel près.

signal poi_clicked(id: String)

const INK: Color = Color(0.98, 0.90, 0.66)
const SHADOW: Color = Color(0.05, 0.04, 0.02, 0.75)

## [{id, etiquette, zone: [[x, y], ...]}] visibles.
var pois: Array = []
## Rectangle (pixels) où le tableau est affiché (recadrage « cover »).
var art_rect: Rect2 = Rect2()
var hovered: String = ""
var enabled: bool = true
var _label_font: Font


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_label_font = StoryFonts.body(400, true)


func set_pois(list: Array) -> void:
	pois = list
	if not pois.any(func(p: Dictionary) -> bool: return p["id"] == hovered):
		hovered = ""
	queue_redraw()


func to_px(p: Array) -> Vector2:
	return art_rect.position + Vector2(float(p[0]), float(p[1])) * art_rect.size


func polygon(poi: Dictionary) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for p: Variant in poi.get("zone", []):
		out.append(to_px(p))
	return out


func poi_at(pos: Vector2) -> String:
	# Le dernier listé est au-dessus (un PI conditionnel posé sur l'arbre gagne).
	for i: int in range(pois.size() - 1, -1, -1):
		var poly: PackedVector2Array = polygon(pois[i])
		if poly.size() >= 3 and Geometry2D.is_point_in_polygon(pos, poly):
			return String(pois[i]["id"])
	return ""


func centre(id: String) -> Vector2:
	for p: Dictionary in pois:
		if p["id"] == id:
			var poly: PackedVector2Array = polygon(p)
			var c: Vector2 = Vector2.ZERO
			for v: Vector2 in poly:
				c += v
			return c / maxf(1.0, float(poly.size()))
	return Vector2(-1, -1)


func _gui_input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventMouseMotion:
		var h: String = poi_at((event as InputEventMouseMotion).position)
		if h != hovered:
			hovered = h
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h != "" else Control.CURSOR_ARROW
			queue_redraw()
	elif event is InputEventMouseButton:
		var b: InputEventMouseButton = event
		if b.pressed and b.button_index == MOUSE_BUTTON_LEFT:
			var id: String = poi_at(b.position)
			if id != "":
				accept_event()
				poi_clicked.emit(id)


func _draw() -> void:
	if not enabled:
		return
	for p: Dictionary in pois:
		var poly: PackedVector2Array = polygon(p)
		if poly.size() < 3:
			continue
		var closed: PackedVector2Array = poly.duplicate()
		closed.append(poly[0])
		var hot: bool = p["id"] == hovered
		if hot:
			draw_colored_polygon(poly, Color(INK.r, INK.g, INK.b, 0.10))
			draw_polyline(closed, SHADOW, 4.0, true)
			draw_polyline(closed, INK, 2.0, true)
		else:
			draw_polyline(closed, Color(INK.r, INK.g, INK.b, 0.22), 1.0, true)
	if hovered != "":
		var lbl: String = ""
		for p: Dictionary in pois:
			if p["id"] == hovered:
				lbl = String(p.get("etiquette", ""))
		var c: Vector2 = centre(hovered)
		var w: float = _label_font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		var r: Rect2 = Rect2(c - Vector2(w * 0.5 + 12, 18), Vector2(w + 24, 32))
		r.position.x = clampf(r.position.x, 8.0, size.x - r.size.x - 8.0)
		r.position.y = clampf(r.position.y, 8.0, size.y - r.size.y - 8.0)
		draw_rect(r, Color(0.10, 0.08, 0.05, 0.82))
		draw_rect(r, Color(INK.r, INK.g, INK.b, 0.8), false, 1.0)
		draw_string(_label_font, r.position + Vector2(12, 23), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, INK)
