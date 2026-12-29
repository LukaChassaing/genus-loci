class_name SeasonWheel
extends Control
## La roue des saisons : un cadran en parchemin qui dit où en est l'année, et qui mène le temps.
##
## * couronne des douze mois (initiale), le mois en cours à l'encre or ; une traînée dorée, de plus en plus dense,
##   du 1er janvier à aujourd'hui ;
## * au centre, un disque aux couleurs des saisons en dégradé continu (aquarelle) : la saison en cours vive, les
##   autres pâlies vers le papier ; dates astronomiques (équinoxes et solstices, hémisphère nord), chaque saison
##   avec son signe : fleur, soleil, feuille, flocon ;
## * une aiguille d'encre et d'or sur le jour de l'année ;
## * au milieu, le bouton lecture / pause ; la molette sur la roue change la vitesse ;
## * au-dessus, deux flèches en arc de cercle : à droite (sens des aiguilles) lancer puis accélérer le temps, à
##   gauche (sens inverse) le remonter, chaque nouveau clic plus vite (`can_rewind`, mode libre seulement) ;
## * sous la roue, dans un cartouche : la date, l'année, l'âge et la vitesse.
## Tout est dessiné (_draw), aux couleurs papier d'UiStyle (P_*) : rien à importer.

signal play_pressed
## Flèche de droite : lancer le temps, puis l'accélérer.
signal forward_pressed
## Flèche de gauche : remonter le temps, puis plus vite.
signal rewind_pressed
## +1 : plus vite, -1 : plus lent (molette sur la roue).
signal speed_step(direction: int)
## Clic sur le cartouche de la date (ou clic droit sur la roue) : ouvrir / fermer le réglage fin de la vitesse.
signal speed_menu_pressed

const DIAM: float = 176.0
## Place au-dessus de la roue pour les flèches.
const TOP_PAD: float = 26.0
const LABEL_H: float = 52.0
## Jour de l'année placé en haut du cadran : le milieu de l'hiver astronomique (4 février), l'hiver en haut, le
## printemps à droite, l'été en bas, l'automne à gauche, dans le sens des aiguilles d'une montre.
const TOP_DOY: float = 35.0
## Début des saisons (jour de l'année) : printemps 20 mars, été 21 juin, automne 22 septembre, hiver 21 décembre.
const SEASON_START: Array[float] = [79.0, 172.0, 265.0, 355.0]
## Couleurs d'aquarelle des saisons, posées sur le papier.
const SEASON_COL: Array[Color] = [Color(0.50, 0.73, 0.33), Color(0.97, 0.74, 0.22), Color(0.88, 0.44, 0.16), Color(0.45, 0.65, 0.88)]
const SEASON_NAME: Array[String] = ["Printemps", "Été", "Automne", "Hiver"]
const MONTH_START: Array[int] = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334, 365]
const MONTH_INITIAL: Array[String] = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]
## Flèches : de ARROW_A0 à ARROW_A1 radians de part et d'autre du haut du cadran.
const ARROW_A0: float = 0.20
const ARROW_A1: float = 0.98

enum Zone { NONE, CENTER, BACK, FORWARD, SPEED }

var doy: float = 0.0
## 1 : le temps avance, 0 : pause, -1 : il remonte.
var mode: int = 0
var playing: bool:
	get:
		return mode != 0
	set(v):
		mode = 1 if v else 0
var can_rewind: bool = false:
	set(v):
		can_rewind = v
		queue_redraw()
var date_text: String = ""
var sub_text: String = ""
var _hover: Zone = Zone.NONE
## Cartouche sous la roue (rectangle du dernier dessin) : il ouvre le réglage fin de la vitesse.
var _box: Rect2 = Rect2()
## Vrai pendant que le réglage fin est ouvert (le cartouche reste allumé).
var speed_open: bool = false:
	set(v):
		if v != speed_open:
			speed_open = v
			queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(DIAM + 16.0, TOP_PAD + DIAM + LABEL_H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = " "  # le vrai texte vient de _get_tooltip, selon la zone survolée


func set_state(day: float, run_mode: int, date_line: String, sub_line: String) -> void:
	if absf(day - doy) < 0.05 and run_mode == mode and date_line == date_text and sub_line == sub_text:
		return
	doy = day
	mode = run_mode
	date_text = date_line
	sub_text = sub_line
	queue_redraw()


func set_mode(run_mode: int) -> void:
	if run_mode != mode:
		mode = run_mode
		queue_redraw()


func _center() -> Vector2:
	return Vector2(size.x * 0.5, TOP_PAD + DIAM * 0.5)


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


## Couleur de la saison au jour `d` : fondu continu d'une saison à la suivante autour de leurs milieux.
static func season_color(d: float) -> Color:
	var mids: Array[float] = []
	for s: int in 4:
		var e: float = SEASON_START[(s + 1) % 4] + (365.0 if s == 3 else 0.0)
		mids.append(fmod((SEASON_START[s] + e) * 0.5, 365.0))
	for s: int in 4:
		var m0: float = mids[s]
		var m1: float = mids[(s + 1) % 4]
		var span: float = fposmod(m1 - m0, 365.0)
		var t: float = fposmod(d - m0, 365.0)
		if t <= span:
			var k: float = smoothstep(0.0, 1.0, t / span)
			return SEASON_COL[s].lerp(SEASON_COL[(s + 1) % 4], k)
	return SEASON_COL[season_of(d)]


func _zone_at(p: Vector2) -> Zone:
	var c: Vector2 = _center()
	var R: float = DIAM * 0.5
	var d: float = p.distance_to(c)
	if _box.has_point(p):
		return Zone.SPEED
	if d < R * 0.19:
		return Zone.CENTER
	if d > R - 2.0 and d < R + 26.0 and p.y < c.y:
		var a: float = atan2(p.x - c.x, -(p.y - c.y))  # 0 en haut, positif vers la droite
		if absf(a) > ARROW_A0 - 0.12 and absf(a) < ARROW_A1 + 0.2:
			if a > 0.0:
				return Zone.FORWARD
			if can_rewind:
				return Zone.BACK
	return Zone.NONE


func _get_tooltip(at_position: Vector2) -> String:
	match _zone_at(at_position):
		Zone.CENTER:
			return "Lecture / pause (Espace)"
		Zone.FORWARD:
			return "Avancer le temps ; chaque clic de plus l'accélère"
		Zone.BACK:
			return "Remonter le temps : l'arbre redevient celui des jours passés ; chaque clic de plus va plus vite"
		Zone.SPEED:
			return "Réglage fin de la vitesse : préréglages et curseur, de 1 heure à 10 ans par seconde"
	return "Roue des saisons : l'aiguille montre le jour de l'année.\nMolette : vitesse ; clic droit : réglage fin."


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var z: Zone = _zone_at((event as InputEventMouseMotion).position)
		if z != _hover:
			_hover = z
			mouse_default_cursor_shape = Control.CURSOR_ARROW if z == Zone.NONE else Control.CURSOR_POINTING_HAND
			queue_redraw()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			speed_step.emit(1)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			speed_step.emit(-1)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			match _zone_at(mb.position):
				Zone.CENTER:
					play_pressed.emit()
					accept_event()
				Zone.FORWARD:
					forward_pressed.emit()
					accept_event()
				Zone.BACK:
					rewind_pressed.emit()
					accept_event()
				Zone.SPEED:
					speed_menu_pressed.emit()
					accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			speed_menu_pressed.emit()
			accept_event()


func _has_point(point: Vector2) -> bool:
	# Seuls la roue, ses flèches et le cartouche prennent la souris ; les coins restent à la vue 3D.
	var c: Vector2 = _center()
	if point.distance_to(c) < DIAM * 0.5 + 2.0 or _zone_at(point) != Zone.NONE:
		return true
	return point.y > TOP_PAD + DIAM + 2.0 and absf(point.x - size.x * 0.5) < size.x * 0.5


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _hover != Zone.NONE:
		_hover = Zone.NONE
		queue_redraw()


# --------------------------------------------------------------------------------------------- dessin

## Anneau de r0 à r1 entre les angles a0 et a1, chaque sommet coloré par `col_at(angle, rayon_interne?)` : dégradés
## le long de l'arc et du centre vers le bord.
func _ring(c: Vector2, r0: float, r1: float, a0: float, a1: float, seg: int, col_at: Callable) -> void:
	for i: int in seg:
		var t0: float = lerpf(a0, a1, float(i) / seg)
		var t1: float = lerpf(a0, a1, float(i + 1) / seg)
		var u0: Vector2 = Vector2(cos(t0), sin(t0))
		var u1: Vector2 = Vector2(cos(t1), sin(t1))
		draw_polygon(PackedVector2Array([c + u0 * r0, c + u0 * r1, c + u1 * r1, c + u1 * r0]),
			PackedColorArray([col_at.call(t0, true), col_at.call(t0, false), col_at.call(t1, false), col_at.call(t1, true)]))


## Disque en dégradé radial (centre `ci`, bord `co`).
func _disc(c: Vector2, r: float, ci: Color, co: Color, seg: int = 48) -> void:
	for i: int in seg:
		var t0: float = TAU * i / seg
		var t1: float = TAU * (i + 1) / seg
		draw_polygon(PackedVector2Array([c, c + Vector2(cos(t0), sin(t0)) * r, c + Vector2(cos(t1), sin(t1)) * r]),
			PackedColorArray([ci, co, co]))


func _draw() -> void:
	var c: Vector2 = _center()
	var R: float = DIAM * 0.5
	var r_ring: float = R * 0.79     # bord intérieur de la couronne des mois
	var r_in: float = R * 0.75       # disque des saisons
	var r_hub: float = R * 0.19
	var cur_season: int = season_of(doy)
	var paper: Color = UiStyle.P_BG
	var paper_lo: Color = UiStyle.PAPER_DARK
	# Ombre douce, en plusieurs voiles.
	for k: int in 4:
		draw_circle(c + Vector2(0, 3.0 + k), R + 4.0 - k, Color(0.10, 0.06, 0.02, 0.07))
	draw_circle(c, R - 3.0, paper_lo)
	# Lunette dorée (dégradé : plus claire en haut à gauche, comme éclairée).
	_ring(c, R - 4.0, R + 1.5, 0.0, TAU, 72, func(a: float, _inner: bool) -> Color:
		var lit: float = 0.5 + 0.5 * cos(a + PI * 0.75)
		return Color(0.62, 0.45, 0.20).lerp(Color(0.93, 0.80, 0.50), lit))
	# Couronne des mois : papier, plus clair vers l'intérieur.
	_ring(c, r_ring, R - 4.0, 0.0, TAU, 72, func(_a: float, inner: bool) -> Color:
		return paper.lightened(0.25) if inner else paper)
	# Année écoulée : une traînée dorée du 1er janvier à aujourd'hui, de plus en plus dense.
	if doy > 0.5:
		var a_start: float = angle_of(0.0)
		var a_now: float = angle_of(doy)
		_ring(c, r_ring + 1.0, R - 4.0, a_start, a_now, maxi(2, int(doy / 4.0)), func(a: float, inner: bool) -> Color:
			var k: float = clampf((a - a_start) / maxf(a_now - a_start, 0.001), 0.0, 1.0)
			return Color(Color(0.91, 0.58, 0.14), (0.38 + 0.50 * k) * (0.75 if inner else 1.0)))
	# Disque des saisons : aquarelle continue, la saison en cours vive, les autres pâlies vers le papier.
	var shade: Callable = func(a: float, inner: bool) -> Color:
		var d: float = fposmod((a + PI * 0.5) / TAU * 365.0 + TOP_DOY, 365.0)
		var col: Color = season_color(d)
		var on: float = 1.0 if season_of(d) == cur_season else 0.0
		col = col.lerp(paper, 0.55 - 0.45 * on)
		return col.lerp(Color.WHITE, 0.35) if inner else col.darkened(0.08 * on)
	_ring(c, r_hub + 2.0, r_in, 0.0, TAU, 146, shade)
	# Reflet : un voile clair en haut à gauche, comme une pastille vernie.
	_ring(c, r_hub + 2.0, r_in, PI * 0.95, PI * 1.55, 24, func(a: float, inner: bool) -> Color:
		var k: float = sin((a - PI * 0.95) / (PI * 0.6) * PI)
		return Color(1, 1, 1, 0.22 * k * (0.4 if inner else 1.0)))
	# Traits entre les saisons, signes.
	for s: int in 4:
		var a: float = angle_of(SEASON_START[s])
		draw_line(c + Vector2(cos(a), sin(a)) * (r_hub + 2.0), c + Vector2(cos(a), sin(a)) * r_in, Color(paper, 0.95), 1.5, true)
	for s: int in 4:
		var a0: float = angle_of(SEASON_START[s])
		var a1: float = angle_of(SEASON_START[(s + 1) % 4] + (365.0 if s == 3 else 0.0))
		var am: float = (a0 + a1) * 0.5
		var on: bool = s == cur_season
		var p: Vector2 = c + Vector2(cos(am), sin(am)) * r_in * 0.62
		if on:
			_draw_sign(s, p + Vector2(0.8, 1.2), R * 0.16, Color(UiStyle.P_INK, 0.30))
		_draw_sign(s, p, R * 0.16, Color(1, 1, 1, 0.97) if on else Color(SEASON_COL[s].darkened(0.25), 0.55))
	draw_arc(c, r_in, 0.0, TAU, 96, Color(UiStyle.P_LINE, 0.55), 1.0, true)
	# Graduations et initiales des mois.
	var month: int = 0
	for m: int in 12:
		if doy >= MONTH_START[m]:
			month = m
	var font: Font = UiStyle.font(700)
	for m: int in 12:
		var a0: float = angle_of(MONTH_START[m])
		var a1: float = angle_of(MONTH_START[m + 1])
		draw_line(c + Vector2(cos(a0), sin(a0)) * r_ring, c + Vector2(cos(a0), sin(a0)) * (R - 4.0), Color(UiStyle.P_LINE, 0.55), 1.0, true)
		var am: float = (a0 + a1) * 0.5
		var p: Vector2 = c + Vector2(cos(am), sin(am)) * (r_ring + R - 4.0) * 0.5
		var fs: int = 13 if m == month else 11
		var col: Color = UiStyle.P_ACCENT if m == month else UiStyle.P_DIM
		var w: float = font.get_string_size(MONTH_INITIAL[m], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font, p + Vector2(-w * 0.5, fs * 0.36), MONTH_INITIAL[m], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	draw_arc(c, r_ring, 0.0, TAU, 96, Color(UiStyle.P_LINE, 0.7), 1.0, true)
	draw_arc(c, R - 4.0, 0.0, TAU, 96, UiStyle.P_LINE, 1.2, true)
	# L'aiguille : encre à la base, or à la pointe, ombrée ; bleu-gris quand le temps remonte.
	var ah: float = angle_of(doy)
	var dir: Vector2 = Vector2(cos(ah), sin(ah))
	var nrm: Vector2 = Vector2(-dir.y, dir.x)
	var tip: Vector2 = c + dir * (R - 5.0)
	var base: Vector2 = c + dir * (r_hub * 0.6)
	var needle: PackedVector2Array = PackedVector2Array([base + nrm * 4.0, tip, base - nrm * 4.0])
	var shadow: PackedVector2Array = PackedVector2Array()
	for q: Vector2 in needle:
		shadow.append(q + Vector2(1.5, 2.0))
	draw_colored_polygon(shadow, Color(0.10, 0.06, 0.02, 0.30))
	var tip_col: Color = Color(0.30, 0.45, 0.70) if mode < 0 else Color(0.86, 0.58, 0.14)
	draw_polygon(needle, PackedColorArray([UiStyle.P_INK, tip_col.lightened(0.2), UiStyle.P_INK]))
	draw_circle(tip, 2.6, tip_col)
	# Centre : lecture / pause, un bouton de papier serti d'or.
	var hub_hi: bool = _hover == Zone.CENTER
	draw_circle(c + Vector2(0.8, 1.5), r_hub + 2.5, Color(0.10, 0.06, 0.02, 0.25))
	_disc(c, r_hub + 2.5, Color(0.95, 0.82, 0.50), Color(0.62, 0.45, 0.20), 32)
	_disc(c + Vector2(-r_hub * 0.25, -r_hub * 0.3), r_hub, Color.WHITE.lerp(paper, 0.2), paper_lo if not hub_hi else paper, 32)
	draw_arc(c, r_hub, 0.0, TAU, 40, Color(UiStyle.P_LINE, 0.8), 1.0, true)
	var ink: Color = UiStyle.P_ACCENT if hub_hi else UiStyle.P_INK
	if mode != 0:
		var bw: float = r_hub * 0.22
		var bh: float = r_hub * 0.9
		draw_rect(Rect2(c + Vector2(-bw * 2.0, -bh * 0.5), Vector2(bw, bh)), ink)
		draw_rect(Rect2(c + Vector2(bw, -bh * 0.5), Vector2(bw, bh)), ink)
	else:
		var k: float = r_hub * 0.5
		draw_colored_polygon(PackedVector2Array([c + Vector2(-k * 0.7, -k), c + Vector2(k * 1.05, 0), c + Vector2(-k * 0.7, k)]), ink)
	# Les flèches au-dessus : avancer à droite, remonter à gauche.
	_draw_arrow(c, R + 12.0, 1.0, mode > 0, _hover == Zone.FORWARD, Color(0.86, 0.58, 0.14))
	if can_rewind:
		_draw_arrow(c, R + 12.0, -1.0, mode < 0, _hover == Zone.BACK, Color(0.30, 0.45, 0.70))
	# Cartouche sous la roue : la date (à l'encre de la saison), puis l'année, l'âge et la vitesse.
	var fb: Font = UiStyle.font(700)
	var fr: Font = UiStyle.font(400)
	var dw: float = fb.get_string_size(date_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var sub_line: String = sub_text + "  ▾"
	var sw: float = fr.get_string_size(sub_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var bw2: float = minf(maxf(dw, sw) + 22.0, size.x)
	var box: Rect2 = Rect2(Vector2(size.x * 0.5 - bw2 * 0.5, TOP_PAD + DIAM + 6.0), Vector2(bw2, 42.0))
	_box = box
	var lit: bool = _hover == Zone.SPEED or speed_open
	var sb: StyleBoxFlat = UiStyle.box(Color(paper.lightened(0.35) if lit else paper, 0.97), UiStyle.P_ACCENT if lit else Color(UiStyle.P_LINE, 0.9), 2 if lit else 1)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0.10, 0.06, 0.02, 0.22)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 2)
	draw_style_box(sb, box)
	var y: float = box.position.y + 18.0
	draw_string(fb, Vector2(size.x * 0.5 - dw * 0.5, y), date_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, SEASON_COL[cur_season].darkened(0.55))
	draw_string(fr, Vector2(size.x * 0.5 - sw * 0.5, y + 17.0), sub_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiStyle.P_ACCENT if lit else UiStyle.P_DIM)


## Flèche en arc de cercle au-dessus du cadran, rayon `r`, côté `side` (+1 droite, sens horaire ; -1 gauche, sens
## inverse) ; la pointe au bout. Pleine et vive quand le temps va dans son sens, papier sinon.
func _draw_arrow(c: Vector2, r: float, side: float, active: bool, hover: bool, hue: Color) -> void:
	var top: float = -PI * 0.5
	var a0: float = top + side * ARROW_A0
	var a1: float = top + side * (ARROW_A1 - 0.16)
	var tip_a: float = top + side * ARROW_A1
	var half: float = 4.5 if not hover else 5.5
	var col_end: Color = hue if active else hue.lerp(UiStyle.P_LINE, 0.25 if hover else 0.6)
	var col_start: Color = col_end.lerp(UiStyle.P_BG, 0.75)
	# Contour d'encre (lisible devant le ciel comme devant le sol), puis le corps en dégradé, puis la pointe.
	var seg: int = 20
	var outline: Color = Color(UiStyle.P_INK, 0.55)
	draw_arc(c, r, minf(a0, a1), maxf(a0, a1), seg, outline, half * 2.0 + 2.0, true)
	_ring(c, r - half, r + half, a0, a1, seg, func(a: float, _inner: bool) -> Color:
		return col_start.lerp(col_end, clampf((a - a0) / (a1 - a0), 0.0, 1.0)))
	var u: Vector2 = Vector2(cos(a1), sin(a1))
	var tip: Vector2 = c + Vector2(cos(tip_a), sin(tip_a)) * r
	var w: float = half * 2.1
	var head: PackedVector2Array = PackedVector2Array([c + u * (r - w), tip, c + u * (r + w)])
	var grow: PackedVector2Array = PackedVector2Array()
	var g: Vector2 = (head[0] + head[1] + head[2]) / 3.0
	for q: Vector2 in head:
		grow.append(g + (q - g) * 1.25)
	draw_colored_polygon(grow, outline)
	draw_colored_polygon(head, col_end)
	if active:
		# Un reflet clair le long de l'arc : la flèche « allumée ».
		draw_arc(c, r + half * 0.35, minf(a0, a1), maxf(a0, a1), seg, Color(1, 1, 1, 0.45), 1.2, true)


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
			draw_line(p - ax * r * 1.15, p + ax * r * 0.9, Color(SEASON_COL[2].darkened(0.4), col.a * 0.8), 1.5, true)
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
