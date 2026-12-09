class_name GenomeBench
extends Control
## L'établi du génome (labo, onglet Modifier, §6.14) : un panneau de nuit, dans la langue de l'arbre des gènes.
## - En haut, la double hélice du sachet : un brin de sève dorée y coule. Chaque caractère héréditaire de l'espèce est
##   une perle de la couleur de son rameau : allumée quand le trait est ouvert (on peut le modifier), en pointillé quand
##   il reste à trouver dans l'arbre des gènes. Survoler une perle la grossit ; cliquer une perle ouverte la choisit.
## - Au milieu, la réglette du trait choisi : la valeur du sachet (perle dorée), la valeur visée (perle claire, flèche),
##   la borne de l'espèce (au-delà, en violet, une curiosité de laboratoire) et la borne du labo. Cliquer la moitié
##   gauche ou droite choisit le sens (« moins … » / « plus … »).
## - En bas, l'aperçu avant / après (TraitPreview, dessiné d'après le moteur) et sa phrase de valeurs.
## La modification se joue ici (`play_edit`) : la perle visée glisse, l'hélice s'illumine, des anneaux s'ouvrent.
## Données : `setup(loci, axis, sign, species_bound, lab_bound, edit_max)`, loci = [{id, label, color, icon, open, plus,
## moins, now, after_plus, after_minus, pv_now, pv_plus, pv_minus, help}]. Mise à jour sur place (`select`, `set_sign`) :
## l'animation et le survol ne repartent pas à zéro à chaque clic.

signal axis_picked(axis: String)
signal sign_picked(sign: float)
signal locked_picked(axis: String)

const SAP: Color = Color(1.0, 0.88, 0.52)
const CURIO: Color = Color(0.80, 0.56, 0.92)
const NIGHT: Color = Color(0.055, 0.075, 0.06)
const HELIX_H: float = 78.0
const RULER_H: float = 80.0

var loci: Array = []
var axis: String = ""
var sign: float = 1.0
var species_bound: float = 2.0
var lab_bound: float = 1.0
var edit_max: float = 3.0
var hover: int = -1
var preview: TraitPreview
var caption: Label
var _t: float = 0.0
var _edit: float = -1.0
var _rings: Array = []
var _icons: Dictionary = {}
var _font: Font
var _font_i: Font


func _init() -> void:
	custom_minimum_size = Vector2(420, 290)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	_font = UiStyle.font(400)
	_font_i = UiStyle.font(400, true)
	preview = TraitPreview.new("", {}, {})
	preview.name = "Labo_Apercu"
	preview.dark = true
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(preview)
	caption = UiStyle.serif_label("", 13, Color(0.86, 0.84, 0.74), 400, true)
	caption.add_theme_color_override("font_color", Color(0.86, 0.84, 0.74))
	caption.name = "Labo_Apercu_Phrase"
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caption)
	resized.connect(_place)


func setup(l: Array, ax: String, sg: float, sp_bound: float, l_bound: float, e_max: float) -> GenomeBench:
	loci = l
	species_bound = maxf(sp_bound, 0.1)
	lab_bound = maxf(l_bound, 0.1)
	edit_max = maxf(e_max, maxf(species_bound, lab_bound))
	axis = ax
	sign = sg
	_refresh_preview()
	queue_redraw()
	return self


func has_locus(id: String, open_only: bool = true) -> bool:
	for l: Dictionary in loci:
		if String(l["id"]) == id:
			return bool(l["open"]) or not open_only
	return false


func locus(id: String = "") -> Dictionary:
	var k: String = axis if id == "" else id
	for l: Dictionary in loci:
		if String(l["id"]) == k:
			return l
	return {}


func select(id: String) -> void:
	if id == axis or not has_locus(id):
		return
	axis = id
	_refresh_preview()
	queue_redraw()


func set_sign(sg: float) -> void:
	sign = sg
	_refresh_preview()
	queue_redraw()


## La valeur visée du trait choisi, dans le sens choisi.
func target() -> float:
	var l: Dictionary = locus()
	if l.is_empty():
		return 0.0
	return float((l["after_plus"] if sign > 0.0 else l["after_minus"]).get(axis, 0.0))


func current() -> float:
	var l: Dictionary = locus()
	return 0.0 if l.is_empty() else float((l["now"] as Dictionary).get(axis, 0.0))


func _refresh_preview() -> void:
	var l: Dictionary = locus()
	if l.is_empty():
		preview.visible = false
		caption.text = ""
		return
	preview.visible = true
	preview.axis = axis
	preview.before = l["pv_now"]
	preview.after = l["pv_plus"] if sign > 0.0 else l["pv_minus"]
	preview.queue_redraw()
	caption.text = TraitPreview.caption(axis, preview.before, preview.after)
	tooltip_text = String(l.get("help", ""))


## La modification jouée : la perle visée glisse jusqu'à sa place, l'hélice s'illumine ; `done` à la fin.
func play_edit(done: Callable) -> void:
	_edit = 0.0
	var i: int = _index(axis)
	if i >= 0:
		_rings.append({"p": _bead_pos(i), "t": 0.0, "c": Color(locus()["color"])})
	var tw: Tween = create_tween()
	tw.tween_property(self, "_edit", 1.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		_edit = -1.0
		done.call())


func _index(id: String) -> int:
	for i: int in loci.size():
		if String(loci[i]["id"]) == id:
			return i
	return -1


func _place() -> void:
	var top: float = HELIX_H + RULER_H + 6.0
	var cap_h: float = 22.0
	preview.position = Vector2(14, top)
	preview.size = Vector2(size.x - 28, maxf(60.0, size.y - top - cap_h - 6.0))
	caption.position = Vector2(14, size.y - cap_h - 2.0)
	caption.size = Vector2(size.x - 28, cap_h)


func _process(delta: float) -> void:
	_t += delta
	for r: Dictionary in _rings:
		r["t"] = float(r["t"]) + delta
	_rings = _rings.filter(func(r: Dictionary) -> bool: return float(r["t"]) < 1.4)
	if is_visible_in_tree():
		queue_redraw()


func _icon(name: String) -> Texture2D:
	if not _icons.has(name):
		_icons[name] = AtelierIcons.texture(name)
	return _icons[name]


# ----------------------------------------------------------------------------- géométrie

func _helix_y(x: float, phase: float) -> float:
	return HELIX_H * 0.5 + sin(x * 0.032 + _t * 0.9 + phase) * 13.0


func _bead_pos(i: int) -> Vector2:
	var n: int = maxi(loci.size(), 1)
	var x0: float = 34.0
	var x1: float = size.x - 34.0
	var x: float = lerpf(x0, x1, (float(i) + 0.5) / float(n)) if n > 1 else size.x * 0.5
	return Vector2(x, HELIX_H * 0.5)


func _bead_r(i: int) -> float:
	var l: Dictionary = loci[i]
	var base: float = 13.0 if bool(l["open"]) else 7.0
	var n: int = maxi(loci.size(), 1)
	base = minf(base, (size.x - 68.0) / float(n) * 0.42)
	if String(l["id"]) == axis:
		return base * (1.32 + 0.05 * sin(_t * 3.0))
	if i == hover:
		return base * 1.22
	return base


func _ruler() -> Rect2:
	return Rect2(44, HELIX_H + 36.0, size.x - 88, 14)


func _x_of(v: float) -> float:
	var r: Rect2 = _ruler()
	return r.position.x + r.size.x * (0.5 + 0.5 * clampf(v / edit_max, -1.0, 1.0))


# ----------------------------------------------------------------------------- dessin

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	# La nuit : un fond vert très sombre, plus clair au centre, et un liseré doré.
	draw_rect(Rect2(Vector2.ZERO, size), NIGHT)
	for k: int in 6:
		var f: float = float(k) / 6.0
		draw_rect(Rect2(w * 0.5 * f, h * 0.5 * f, w * (1.0 - f), h * (1.0 - f)), Color(0.10, 0.16, 0.10, 0.07))
	draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color(SAP, 0.35), false, 1.0)
	_draw_helix()
	_draw_ruler()
	for r: Dictionary in _rings:
		var t: float = float(r["t"]) / 1.4
		for k: int in 3:
			var tt: float = clampf(t - 0.15 * k, 0.0, 1.0)
			if tt > 0.0:
				draw_arc(r["p"], 14.0 + 70.0 * tt, 0.0, TAU, 48, Color(r["c"], (1.0 - tt) * 0.8), 2.0, true)
	# Le cadre de l'aperçu : « Ce sachet » / « La variété visée ».
	if preview.visible:
		var pr: Rect2 = Rect2(preview.position, preview.size)
		_text_c("CE SACHET", Vector2(pr.position.x + pr.size.x * 0.25, pr.position.y - 4), 11, Color(0.80, 0.78, 0.66, 0.85))
		_text_c("LA VARIÉTÉ VISÉE", Vector2(pr.position.x + pr.size.x * 0.75, pr.position.y - 4), 11, Color(SAP, 0.95))


func _draw_helix() -> void:
	var w: float = size.x
	var glow: float = 0.0 if _edit < 0.0 else sin(PI * _edit)
	# Les barreaux, puis les deux brins (le brin de devant plus clair).
	var x: float = 14.0
	while x < w - 14.0:
		var ya: float = _helix_y(x, 0.0)
		var yb: float = _helix_y(x, PI)
		var depth: float = 0.5 + 0.5 * cos(x * 0.032 + _t * 0.9)
		draw_line(Vector2(x, ya), Vector2(x, yb), Color(0.55, 0.70, 0.45, 0.16 + 0.18 * depth + 0.3 * glow), 2.0)
		x += 11.0
	for phase: float in [PI, 0.0]:
		var pts: PackedVector2Array = PackedVector2Array()
		var xx: float = 10.0
		while xx <= w - 10.0:
			pts.append(Vector2(xx, _helix_y(xx, phase)))
			xx += 6.0
		var col: Color = Color(0.62, 0.80, 0.50, 0.75) if phase == 0.0 else Color(0.40, 0.55, 0.34, 0.55)
		draw_polyline(pts, col.lerp(SAP, glow * 0.7), 2.5 if phase == 0.0 else 2.0, true)
	# La sève : des gouttes dorées qui courent le long du brin de devant, plus vite pendant une modification.
	var speed: float = 60.0 + 260.0 * glow
	for k: int in 14:
		var px: float = fposmod(_t * speed + k * (w / 14.0), w - 28.0) + 14.0
		draw_circle(Vector2(px, _helix_y(px, 0.0)), 2.2 + 1.5 * glow, Color(SAP, 0.55 + 0.4 * glow))
	# Les perles.
	for i: int in loci.size():
		_draw_bead(i)
	if loci.any(func(l: Dictionary) -> bool: return not bool(l["open"])):
		# La légende, en haut à droite : un anneau en pointillé = un trait à trouver (Gènes).
		var leg: String = "à trouver (Gènes)"
		var f: Font = _font_i
		var sz: Vector2 = f.get_string_size(leg, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
		var lp: Vector2 = Vector2(w - sz.x - 12.0, 14.0)
		for k: int in 8:
			var a0: float = TAU * k / 8.0
			draw_arc(lp + Vector2(-10, -4), 5.0, a0, a0 + TAU / 16.0, 3, Color(0.80, 0.78, 0.66, 0.7), 1.2, true)
		draw_string(f, lp, leg, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.80, 0.78, 0.66, 0.75))


func _draw_bead(i: int) -> void:
	var l: Dictionary = loci[i]
	var p: Vector2 = _bead_pos(i)
	var r: float = _bead_r(i)
	var col: Color = Color(l["color"])
	var chosen: bool = String(l["id"]) == axis
	if not bool(l["open"]):
		# À trouver : un anneau en pointillé, sans couleur pleine.
		for k: int in 10:
			var a0: float = TAU * k / 10.0
			draw_arc(p, r, a0, a0 + TAU / 20.0, 4, Color(col, 0.55 if i == hover else 0.35), 1.5, true)
		return
	if chosen:
		draw_circle(p, r * 1.9, Color(col, 0.10 + 0.05 * sin(_t * 3.0)))
		draw_circle(p, r * 1.45, Color(col, 0.18))
	# Le marquage du sachet sur ce trait : l'anneau d'or s'épaissit avec l'écart à l'espèce.
	var z: float = absf(float((l["now"] as Dictionary).get(String(l["id"]), 0.0)))
	draw_circle(p, r, Color(col.darkened(0.35), 0.95))
	draw_circle(p, r * 0.82, col)
	if z >= 0.25:
		draw_arc(p, r + 2.5, 0.0, TAU, 32, Color(SAP, clampf(z / species_bound, 0.25, 1.0)), 1.5 + 1.5 * clampf(z / species_bound, 0.0, 1.0), true)
	var ic: Texture2D = _icon(String(l["icon"]))
	if ic != null:
		var s: float = r * 1.15
		draw_texture_rect(ic, Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false)
	if i == hover and not chosen:
		_text_c(String(l["label"]), p + Vector2(0, -r - 6), 12, Color(0.92, 0.90, 0.80))


func _draw_ruler() -> void:
	var l: Dictionary = locus()
	var r: Rect2 = _ruler()
	if l.is_empty():
		_text_c("Choisis une perle allumée : un trait ouvert dans l'arbre des gènes.", Vector2(size.x * 0.5, r.position.y + 10), 14, Color(0.86, 0.84, 0.74))
		return
	var col: Color = Color(l["color"])
	# Le nom du trait, à sa couleur.
	_text_c(String(l["label"]), Vector2(size.x * 0.5, HELIX_H + 6.0), 17, col.lightened(0.25))
	# Les zones : l'espèce (vert doux), au-delà les curiosités (violet) ; la borne du labo en tirets d'or.
	var xs0: float = _x_of(-species_bound)
	var xs1: float = _x_of(species_bound)
	draw_rect(Rect2(r.position, Vector2(xs0 - r.position.x, r.size.y)), Color(CURIO, 0.30))
	draw_rect(Rect2(Vector2(xs1, r.position.y), Vector2(r.end.x - xs1, r.size.y)), Color(CURIO, 0.30))
	draw_rect(Rect2(Vector2(xs0, r.position.y), Vector2(xs1 - xs0, r.size.y)), Color(0.42, 0.62, 0.36, 0.45))
	draw_rect(r, Color(0.9, 0.9, 0.8, 0.25), false, 1.0)
	var xm: float = _x_of(0.0)
	draw_line(Vector2(xm, r.position.y - 3), Vector2(xm, r.end.y + 3), Color(0.92, 0.90, 0.80, 0.55), 1.0)
	for sgn: float in [-1.0, 1.0]:
		var xb: float = _x_of(sgn * species_bound)
		draw_line(Vector2(xb, r.position.y - 5), Vector2(xb, r.end.y + 5), Color(0.95, 0.95, 0.85, 0.8), 1.5)
		if lab_bound < edit_max - 0.01:
			var xl: float = _x_of(sgn * lab_bound)
			var y: float = r.position.y - 6
			while y < r.end.y + 6:
				draw_line(Vector2(xl, y), Vector2(xl, minf(y + 3, r.end.y + 6)), Color(SAP, 0.8), 1.5)
				y += 5
	_text_c("espèce", Vector2(xm, r.end.y + 15), 11, Color(0.80, 0.86, 0.70, 0.8))
	_text_c("curiosités", Vector2(lerpf(r.position.x, xs0, 0.5), r.end.y + 15), 11, Color(CURIO, 0.9))
	_text_c("curiosités", Vector2(lerpf(xs1, r.end.x, 0.5), r.end.y + 15), 11, Color(CURIO, 0.9))
	# Le sens : deux chevrons, « moins … » à gauche, « plus … » à droite ; le sens choisi est allumé.
	for sgn: float in [-1.0, 1.0]:
		var on: bool = is_equal_approx(sgn, sign)
		var word: String = String(l["plus"] if sgn > 0.0 else l["moins"])
		if word == "":
			word = "plus" if sgn > 0.0 else "moins"
		var cx: float = r.position.x - 22.0 if sgn < 0.0 else r.end.x + 22.0
		var cy: float = r.get_center().y
		var tip: Vector2 = Vector2(cx + sgn * 9.0, cy)
		var c2: Color = Color(SAP, 1.0) if on else Color(0.80, 0.78, 0.66, 0.45)
		draw_colored_polygon(PackedVector2Array([tip, Vector2(cx - sgn * 7.0, cy - 10), Vector2(cx - sgn * 7.0, cy + 10)]), c2)
		var wy: float = r.position.y - 12.0
		var wx: float = lerpf(r.position.x, r.end.x, 0.22 if sgn < 0.0 else 0.78)
		_text_c(word, Vector2(wx, wy), 13 if not on else 14, c2)
	# Le sachet (perle d'or) et la variété visée (perle claire), une flèche de l'un à l'autre.
	var cur: float = current()
	var tgt: float = target()
	var xc: float = _x_of(cur)
	var xt: float = _x_of(tgt)
	var cy2: float = r.get_center().y
	if _edit >= 0.0:
		xc = lerpf(xc, xt, _edit)
	if absf(xt - xc) > 2.0:
		draw_line(Vector2(xc, cy2), Vector2(xt, cy2), Color(SAP, 0.9), 2.5)
		var d: float = signf(xt - xc)
		draw_colored_polygon(PackedVector2Array([Vector2(xt - d * 9.0, cy2 - 6), Vector2(xt - d * 9.0, cy2 + 6), Vector2(xt - d * 1.0, cy2)]), SAP)
	var beyond: bool = absf(tgt) > species_bound + 1e-3
	draw_circle(Vector2(xt, cy2), 8.0, Color(CURIO if beyond else Color(0.96, 0.95, 0.88), 0.9 if _edit < 0.0 else 1.0 - _edit * 0.3))
	draw_arc(Vector2(xt, cy2), 8.0, 0.0, TAU, 24, Color(0.15, 0.15, 0.10, 0.8), 1.2, true)
	draw_circle(Vector2(xc, cy2), 7.0, SAP)
	draw_arc(Vector2(xc, cy2), 7.0, 0.0, TAU, 24, Color(0.35, 0.25, 0.05), 1.2, true)


func _text_c(s: String, at: Vector2, px: int, col: Color) -> void:
	var f: Font = _font_i if px <= 13 else _font
	var sz: Vector2 = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	var x: float = clampf(at.x - sz.x * 0.5, 4.0, size.x - sz.x - 4.0)
	draw_string(f, Vector2(x, at.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)


# ----------------------------------------------------------------------------- souris

func _pick_bead(p: Vector2) -> int:
	for i: int in loci.size():
		if p.distance_to(_bead_pos(i)) <= maxf(_bead_r(i), 10.0) + 4.0:
			return i
	return -1


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		var hv: int = _pick_bead((ev as InputEventMouseMotion).position)
		if hv != hover:
			hover = hv
			if hover >= 0:
				var l: Dictionary = loci[hover]
				tooltip_text = String(l["label"]) + " · " + (String(l.get("help", "")) if bool(l["open"]) else "à trouver : fais étudier une plante qui porte ce caractère, puis ouvre-le dans l'arbre des gènes (bouton « Gènes »).")
			else:
				tooltip_text = String(locus().get("help", ""))
	elif ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = (ev as InputEventMouseButton).position
		var i: int = _pick_bead(p)
		if i >= 0:
			var id: String = String(loci[i]["id"])
			if bool(loci[i]["open"]):
				if id != axis:
					select(id)
					axis_picked.emit(id)
			else:
				locked_picked.emit(id)
			accept_event()
			return
		# La réglette : la moitié gauche choisit « moins », la droite « plus ».
		if p.y >= HELIX_H and p.y <= HELIX_H + RULER_H and not locus().is_empty():
			var sg: float = -1.0 if p.x < size.x * 0.5 else 1.0
			if not is_equal_approx(sg, sign):
				set_sign(sg)
				sign_picked.emit(sg)
			accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and hover >= 0:
		hover = -1
