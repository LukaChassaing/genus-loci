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
## Les noms des zones toujours écrits dessus, en léger (la planche de l'Atelier) : on voit où cliquer sans survoler.
var names_shown: bool = false:
	set(v):
		names_shown = v
		queue_redraw()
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


## Rayon (pixels) d'un médaillon : les PI qui ont un « point » (la carte) sont des médaillons, pas des polygones.
const MEDAL_R: float = 19.0
const MEDAL_FILL: Color = Color(0.13, 0.27, 0.27, 0.96)
const MEDAL_RIM: Color = Color(0.86, 0.70, 0.40)
const MEDAL_GLOW: Color = Color(1.0, 0.62, 0.22)


func poi_at(pos: Vector2) -> String:
	# Le dernier listé est au-dessus (un PI conditionnel posé sur l'arbre gagne).
	for i: int in range(pois.size() - 1, -1, -1):
		if pois[i].has("point"):
			if pos.distance_to(to_px(pois[i]["point"])) <= MEDAL_R * 1.4:
				return String(pois[i]["id"])
			continue
		var poly: PackedVector2Array = polygon(pois[i])
		if poly.size() >= 3 and Geometry2D.is_point_in_polygon(pos, poly):
			return String(pois[i]["id"])
	return ""


func centre(id: String) -> Vector2:
	for p: Dictionary in pois:
		if p["id"] == id and p.has("point"):
			return to_px(p["point"])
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
		if p.has("point"):
			_draw_medal(to_px(p["point"]), p["id"] == hovered, bool(p.get("halo", false)))
			if p["id"] != hovered:
				_draw_medal_name(to_px(p["point"]), String(p.get("etiquette", "")))
			continue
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
			if names_shown:
				_draw_zone_name(p)
	if hovered != "":
		var lbl: String = ""
		var sub: String = ""
		var medal: bool = false
		for p: Dictionary in pois:
			if p["id"] == hovered:
				lbl = String(p.get("etiquette", ""))
				sub = String(p.get("phrase", ""))
				medal = p.has("point")
		if medal:
			_draw_medal_label(centre(hovered), lbl, sub)
			return
		var c: Vector2 = centre(hovered)
		var w: float = _label_font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		var r: Rect2 = Rect2(c - Vector2(w * 0.5 + 12, 18), Vector2(w + 24, 32))
		r.position.x = clampf(r.position.x, 8.0, size.x - r.size.x - 8.0)
		r.position.y = clampf(r.position.y, 8.0, size.y - r.size.y - 8.0)
		draw_rect(r, Color(0.10, 0.08, 0.05, 0.82))
		draw_rect(r, Color(INK.r, INK.g, INK.b, 0.8), false, 1.0)
		draw_string(_label_font, r.position + Vector2(12, 23), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, INK)


## Le nom d'une zone, posé en léger au milieu de la zone (fond sombre translucide) ; le survol le remplace par l'étiquette pleine.
func _draw_zone_name(poi: Dictionary) -> void:
	var lbl: String = String(poi.get("etiquette", ""))
	if lbl == "":
		return
	var c: Vector2 = centre(String(poi["id"]))
	var w: float = _label_font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var r: Rect2 = Rect2(c - Vector2(w * 0.5 + 10.0, 14.0), Vector2(w + 20.0, 27.0))
	r.position.x = clampf(r.position.x, 4.0, maxf(4.0, size.x - r.size.x - 4.0))
	draw_rect(r, Color(0.10, 0.08, 0.05, 0.42))
	draw_rect(r, Color(INK.r, INK.g, INK.b, 0.30), false, 1.0)
	draw_string(_label_font, r.position + Vector2(10.0, 19.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(INK.r, INK.g, INK.b, 0.92))


## Un médaillon de la carte : halo orangé (lieu à voir, ou survolé), disque sombre cerclé d'or, une étoile à quatre branches.
func _draw_medal(c: Vector2, hot: bool, halo: bool) -> void:
	var r: float = MEDAL_R * (1.15 if hot else 1.0)
	if halo or hot:
		for k: int in 6:
			var g: float = r * (2.2 - 0.18 * k)
			draw_circle(c, g, Color(MEDAL_GLOW.r, MEDAL_GLOW.g, MEDAL_GLOW.b, (0.05 if not hot else 0.12) + 0.035 * k))
	draw_circle(c + Vector2(0, 2), r + 3.0, Color(0.05, 0.04, 0.02, 0.45))
	draw_circle(c, r + 2.5, MEDAL_RIM)
	draw_circle(c, r, MEDAL_FILL)
	draw_arc(c, r * 0.78, 0.0, TAU, 32, Color(MEDAL_RIM.r, MEDAL_RIM.g, MEDAL_RIM.b, 0.55), 1.2, true)
	var star: PackedVector2Array = []
	for k: int in 8:
		var a: float = k * TAU / 8.0 - PI / 2.0
		var d: float = r * (0.62 if k % 2 == 0 else 0.20)
		star.append(c + Vector2(cos(a), sin(a)) * d)
	draw_colored_polygon(star, Color(0.93, 0.84, 0.62) if not hot else Color(1.0, 0.92, 0.70))


## Le nom d'un médaillon, toujours lisible sous lui : on sait où mène un lieu sans le survoler.
func _draw_medal_name(c: Vector2, lbl: String) -> void:
	if lbl == "":
		return
	var w: float = _label_font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var r: Rect2 = Rect2(c + Vector2(-w * 0.5 - 8.0, MEDAL_R + 6.0), Vector2(w + 16.0, 22.0))
	r.position.x = clampf(r.position.x, 4.0, maxf(4.0, size.x - r.size.x - 4.0))
	draw_rect(r, Color(0.10, 0.08, 0.05, 0.72))
	draw_string(_label_font, r.position + Vector2(8.0, 16.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.96, 0.90, 0.74))


## L'info-bulle d'un médaillon, au-dessus de lui : le nom en petites capitales, puis une phrase.
func _draw_medal_label(c: Vector2, lbl: String, sub: String) -> void:
	var t: String = lbl.to_upper()
	var w1: float = _label_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var w2: float = _label_font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x if sub != "" else 0.0
	var w: float = maxf(w1, w2) + 32.0
	var h: float = 58.0 if sub != "" else 36.0
	var r: Rect2 = Rect2(c - Vector2(w * 0.5, MEDAL_R + 14.0 + h), Vector2(w, h))
	r.position.x = clampf(r.position.x, 8.0, size.x - r.size.x - 8.0)
	if r.position.y < 8.0:
		r.position.y = c.y + MEDAL_R + 14.0
	draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0, 0, 0, 0.35))
	draw_rect(r, Color(0.12, 0.10, 0.07, 0.90))
	draw_rect(r, Color(MEDAL_RIM.r, MEDAL_RIM.g, MEDAL_RIM.b, 0.7), false, 1.0)
	draw_string(_label_font, Vector2(r.position.x + (r.size.x - w1) * 0.5, r.position.y + 24), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, INK)
	if sub != "":
		draw_string(_label_font, Vector2(r.position.x + (r.size.x - w2) * 0.5, r.position.y + 47), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(INK.r, INK.g, INK.b, 0.85))
