class_name SeasonWheel
extends Control
## La roue des saisons : un cadran qui dit où en est l'année, à la place d'une date en texte seul.
##
## * couronne des douze mois (initiale), le mois en cours éclairé ;
## * quatre quartiers aux couleurs des saisons (dates astronomiques : équinoxes et solstices, hémisphère nord), chacun
##   avec son signe dessiné : flocon, fleur, soleil, feuille ;
## * une aiguille dorée sur le jour de l'année, et une trace claire de l'année déjà écoulée ;
## * au centre, le bouton lecture / pause ; la molette sur la roue change la vitesse ;
## * sous la roue : la date, l'année et la vitesse.
## Tout est dessiné (_draw), aux couleurs d'UiStyle : rien à importer.

signal play_pressed
## +1 : plus vite, -1 : plus lent (molette ou clic droit / gauche sur la couronne).
signal speed_step(direction: int)

const DIAM: float = 176.0
const LABEL_H: float = 46.0
## Jour de l'année placé en haut du cadran : le milieu de l'hiver astronomique (4 février), l'hiver en haut, le
## printemps à droite, l'été en bas, l'automne à gauche, dans le sens des aiguilles d'une montre.
const TOP_DOY: float = 35.0
## Début des saisons (jour de l'année) : printemps 20 mars, été 21 juin, automne 22 septembre, hiver 21 décembre.
const SEASON_START: Array[float] = [79.0, 172.0, 265.0, 355.0]
const SEASON_COL: Array[Color] = [Color(0.56, 0.78, 0.42), Color(0.98, 0.78, 0.30), Color(0.93, 0.52, 0.20), Color(0.55, 0.74, 0.92)]
const SEASON_NAME: Array[String] = ["Printemps", "Été", "Automne", "Hiver"]
const MONTH_START: Array[int] = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334, 365]
const MONTH_INITIAL: Array[String] = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]

var doy: float = 0.0
var playing: bool = false
var date_text: String = ""
var sub_text: String = ""
var _hover_center: bool = false


func _init() -> void:
	custom_minimum_size = Vector2(DIAM + 8.0, DIAM + LABEL_H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = "Roue des saisons : l'aiguille montre le jour de l'année.\nCentre : lecture / pause (Espace). Molette : vitesse."


func set_state(day: float, is_playing: bool, date_line: String, sub_line: String) -> void:
	if absf(day - doy) < 0.05 and is_playing == playing and date_line == date_text and sub_line == sub_text:
		return
	doy = day
	playing = is_playing
	date_text = date_line
	sub_text = sub_line
	queue_redraw()


func _center() -> Vector2:
	return Vector2(size.x * 0.5, DIAM * 0.5 + 2.0)


## Angle (radians, 0 = droite, sens horaire à l'écran) du jour `d`.
static func angle_of(d: float) -> float:
	return -PI * 0.5 + (d - TOP_DOY) / 365.0 * TAU


static func season_of(d: float) -> int:
	if d >= SEASON_START[3] or d < SEASON_START[0]:
		return 3
	if d < SEASON_START[1]:
		return 0
	if d < SEASON_START[2]:
		return 1
	return 2


func _gui_input(event: InputEvent) -> void:
	var c: Vector2 = _center()
	if event is InputEventMouseMotion:
		var h: bool = (event as InputEventMouseMotion).position.distance_to(c) < DIAM * 0.17
		if h != _hover_center:
			_hover_center = h
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h else Control.CURSOR_ARROW
			queue_redraw()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			speed_step.emit(1)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			speed_step.emit(-1)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT and mb.position.distance_to(c) < DIAM * 0.17:
			play_pressed.emit()
			accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _hover_center:
		_hover_center = false
		queue_redraw()


func _arc_poly(c: Vector2, r0: float, r1: float, a0: float, a1: float, seg: int = 24) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in seg + 1:
		var a: float = lerpf(a0, a1, float(i) / seg)
		pts.append(c + Vector2(cos(a), sin(a)) * r1)
	for i: int in seg + 1:
		var a: float = lerpf(a1, a0, float(i) / seg)
		pts.append(c + Vector2(cos(a), sin(a)) * r0)
	return pts


func _draw() -> void:
	var c: Vector2 = _center()
	var R: float = DIAM * 0.5
	var r_ring: float = R * 0.80     # bord intérieur de la couronne des mois
	var r_in: float = R * 0.76       # disque des saisons
	var cur_season: int = season_of(doy)
	# Ombre portée, puis fond.
	draw_circle(c + Vector2(0, 3), R + 2.0, Color(0, 0, 0, 0.28))
	draw_circle(c, R, UiStyle.PANEL_A)
	# Quartiers des saisons : couleur pleine pour la saison en cours, voilée pour les autres.
	for s: int in 4:
		var a0: float = angle_of(SEASON_START[s])
		var a1: float = angle_of(SEASON_START[(s + 1) % 4] + (365.0 if s == 3 else 0.0))
		var col: Color = SEASON_COL[s]
		var on: bool = s == cur_season
		draw_colored_polygon(_arc_poly(c, R * 0.20, r_in, a0, a1, 32), col.darkened(0.15) if on else col.darkened(0.55) * Color(1, 1, 1, 0.9))
		# Halo intérieur plus clair (un peu de relief, comme une pastille peinte).
		draw_colored_polygon(_arc_poly(c, R * 0.20, r_in * 0.62, a0, a1, 32), Color(1, 1, 1, 0.10 if on else 0.04))
		var am: float = (a0 + a1) * 0.5
		_draw_sign(s, c + Vector2(cos(am), sin(am)) * r_in * 0.60, R * 0.15, Color(1, 1, 1, 0.95) if on else Color(1, 1, 1, 0.45))
	# Traits entre les saisons.
	for s: int in 4:
		var a: float = angle_of(SEASON_START[s])
		draw_line(c + Vector2(cos(a), sin(a)) * R * 0.20, c + Vector2(cos(a), sin(a)) * r_in, Color(UiStyle.PANEL, 0.9), 2.0, true)
	# Année écoulée : un voile clair du 1er janvier à aujourd'hui, sur la couronne.
	var month: int = 0
	for m: int in 12:
		if doy >= MONTH_START[m]:
			month = m
	draw_colored_polygon(_arc_poly(c, r_ring, R - 2.0, angle_of(0.0), angle_of(doy), maxi(2, int(doy / 6.0))), Color(UiStyle.ACCENT, 0.18))
	# Couronne des mois.
	var font: Font = UiStyle.font(600)
	for m: int in 12:
		var a0: float = angle_of(MONTH_START[m])
		var a1: float = angle_of(MONTH_START[m + 1])
		draw_line(c + Vector2(cos(a0), sin(a0)) * r_ring, c + Vector2(cos(a0), sin(a0)) * (R - 2.0), UiStyle.LINE_DIM, 1.0, true)
		var am: float = (a0 + a1) * 0.5
		var p: Vector2 = c + Vector2(cos(am), sin(am)) * (r_ring + R) * 0.5
		var fs: int = 13 if m == month else 11
		var col: Color = UiStyle.ACCENT if m == month else UiStyle.TEXT_DIM
		var w: float = font.get_string_size(MONTH_INITIAL[m], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font, p + Vector2(-w * 0.5, fs * 0.36), MONTH_INITIAL[m], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	draw_arc(c, R - 1.0, 0.0, TAU, 96, UiStyle.LINE, 2.0, true)
	draw_arc(c, r_ring, 0.0, TAU, 96, UiStyle.LINE_DIM, 1.0, true)
	# L'aiguille : effilée, dorée, ombrée.
	var ah: float = angle_of(doy)
	var dir: Vector2 = Vector2(cos(ah), sin(ah))
	var nrm: Vector2 = Vector2(-dir.y, dir.x)
	var tip: Vector2 = c + dir * (R - 4.0)
	var base: Vector2 = c + dir * (R * 0.16)
	var needle: PackedVector2Array = PackedVector2Array([base + nrm * 3.5, tip, base - nrm * 3.5])
	var shadow: PackedVector2Array = PackedVector2Array()
	for q: Vector2 in needle:
		shadow.append(q + Vector2(1.5, 2.0))
	draw_colored_polygon(shadow, Color(0, 0, 0, 0.35))
	draw_colored_polygon(needle, UiStyle.ACCENT)
	draw_line(base, tip, UiStyle.LINE_HI, 1.0, true)
	# Centre : lecture / pause.
	var rc: float = R * 0.17
	draw_circle(c, rc + 2.0, UiStyle.LINE if not _hover_center else UiStyle.LINE_HI)
	draw_circle(c, rc, UiStyle.BTN_HOVER if _hover_center else Color(UiStyle.PANEL, 1.0))
	if playing:
		var bw: float = rc * 0.22
		var bh: float = rc * 0.9
		draw_rect(Rect2(c + Vector2(-bw * 2.0, -bh * 0.5), Vector2(bw, bh)), UiStyle.TEXT)
		draw_rect(Rect2(c + Vector2(bw, -bh * 0.5), Vector2(bw, bh)), UiStyle.TEXT)
	else:
		var k: float = rc * 0.5
		draw_colored_polygon(PackedVector2Array([c + Vector2(-k * 0.7, -k), c + Vector2(k * 1.05, 0), c + Vector2(-k * 0.7, k)]), UiStyle.TEXT)
	# Sous la roue : la date (la saison en couleur), puis l'année et la vitesse.
	var fb: Font = UiStyle.font(700)
	var y: float = DIAM + 18.0
	var dw: float = fb.get_string_size(date_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	draw_string(fb, Vector2(size.x * 0.5 - dw * 0.5 + 1, y + 1), date_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0, 0, 0, 0.6))
	draw_string(fb, Vector2(size.x * 0.5 - dw * 0.5, y), date_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, SEASON_COL[cur_season].lightened(0.35))
	var fr: Font = UiStyle.font(400)
	var sw: float = fr.get_string_size(sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(fr, Vector2(size.x * 0.5 - sw * 0.5 + 1, y + 19), sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0, 0, 0, 0.6))
	draw_string(fr, Vector2(size.x * 0.5 - sw * 0.5, y + 18), sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiStyle.TEXT_DIM)


## Signe de la saison `s` (0 printemps : fleur, 1 été : soleil, 2 automne : feuille, 3 hiver : flocon).
func _draw_sign(s: int, p: Vector2, r: float, col: Color) -> void:
	match s:
		0:
			for k: int in 5:
				var a: float = TAU * k / 5.0 - PI * 0.5
				draw_circle(p + Vector2(cos(a), sin(a)) * r * 0.52, r * 0.42, col)
			draw_circle(p, r * 0.34, Color(0.98, 0.80, 0.25, col.a))
		1:
			draw_circle(p, r * 0.48, col)
			for k: int in 8:
				var a: float = TAU * k / 8.0
				draw_line(p + Vector2(cos(a), sin(a)) * r * 0.66, p + Vector2(cos(a), sin(a)) * r * 0.98, col, 2.0, true)
		2:
			var pts: PackedVector2Array = PackedVector2Array()
			var ax: Vector2 = Vector2(cos(-0.8), sin(-0.8))
			var nx: Vector2 = Vector2(-ax.y, ax.x)
			for k: int in 17:
				var t: float = float(k) / 16.0
				pts.append(p + ax * (t - 0.5) * r * 2.0 + nx * sin(PI * t) * r * 0.48)
			for k: int in range(15, 0, -1):
				var t: float = float(k) / 16.0
				pts.append(p + ax * (t - 0.5) * r * 2.0 - nx * sin(PI * t) * r * 0.48)
			draw_colored_polygon(pts, col)
			draw_line(p - ax * r * 1.15, p + ax * r * 0.9, Color(UiStyle.PANEL, col.a * 0.8), 1.5, true)
		3:
			for k: int in 3:
				var a: float = PI * k / 3.0
				var d: Vector2 = Vector2(cos(a), sin(a)) * r
				draw_line(p - d, p + d, col, 2.0, true)
				for sgn: float in [-1.0, 1.0]:
					var e: Vector2 = p + d * 0.6 * sgn
					var n: Vector2 = Vector2(-d.y, d.x).normalized() * r * 0.25
					draw_line(e, e + d.normalized() * r * 0.25 * sgn + n, col, 1.5, true)
					draw_line(e, e + d.normalized() * r * 0.25 * sgn - n, col, 1.5, true)
