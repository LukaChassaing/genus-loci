class_name TraitPreview
extends Control
## L'aperçu d'un trait au laboratoire (onglet Modifier, §6.14) : « aujourd'hui » à gauche, « la variété visée » à
## droite, dessinés à partir de ce que le moteur exprimerait (`AtelierState.trait_preview`, binding
## `heredity_preview`) : des fruits à leur taille et leur couleur, une silhouette, des fleurs sur un rameau, une
## frise de saison, un thermomètre, des gouttes. Une phrase dessous donne les valeurs du moteur.
## Aucun chiffre inventé : seules les valeurs du moteur et leurs rapports sont dessinés.

var axis: String = ""
var before: Dictionary = {}
var after: Dictionary = {}
var ink: Color = UiStyle.TEXT
var gold: Color = UiStyle.ACCENT
## Sur le panneau de nuit de l'établi du génome (GenomeBench) : encre claire, cadres sombres, et pas de cadres
## dessinés (l'établi les pose lui-même).
var dark: bool = false


func _init(a: String, b: Dictionary, c: Dictionary) -> void:
	axis = a
	before = b
	after = c
	custom_minimum_size = Vector2(340, 96)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _f(d: Dictionary, k: String) -> float:
	return float(d.get(k, 0.0))


## Rapport après / avant (1 si la valeur d'avant est nulle).
func _ratio(k: String) -> float:
	var a: float = _f(before, k)
	return _f(after, k) / a if absf(a) > 1e-6 else 1.0


func _draw() -> void:
	ink = UiStyle.TEXT if dark else UiStyle.on(UiStyle.TEXT)
	gold = UiStyle.ACCENT if dark else UiStyle.on(UiStyle.ACCENT)
	var w: float = size.x
	var h: float = size.y
	var half: float = w * 0.5
	# Les deux cadres et la flèche.
	for i: int in 2:
		var r: Rect2 = Rect2(i * half + 6, 4, half - 12 - (14 if i == 0 else 0), h - 8)
		if dark:
			draw_rect(r, Color(0.0, 0.0, 0.0, 0.22))
			draw_rect(r, Color(gold, 0.30 if i == 0 else 0.6), false, 1.0)
			continue
		draw_rect(r, Color(UiStyle.P_LINE, 0.10) if UiStyle.paper else Color(0, 0, 0, 0.18))
		draw_rect(r, Color(ink, 0.25), false, 1.0)
	var ax: float = half - 10
	draw_line(Vector2(ax - 6, h * 0.5), Vector2(ax + 8, h * 0.5), gold, 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(ax + 12, h * 0.5), Vector2(ax + 4, h * 0.5 - 5), Vector2(ax + 4, h * 0.5 + 5)]), gold)
	for i: int in 2:
		var d: Dictionary = before if i == 0 else after
		var box: Rect2 = Rect2(i * half + 12, 10, half - 24 - (14 if i == 0 else 0), h - 20)
		_draw_one(d, box, i == 1)


func _draw_one(d: Dictionary, box: Rect2, is_after: bool) -> void:
	var c: Vector2 = box.get_center()
	match axis:
		"fruits", "couleur_fruits":
			var col: Color = d.get("fruit_colour", Color(0.6, 0.2, 0.2))
			var r0: float = minf(box.size.y * 0.22, 18.0)
			var r: float = r0
			var n: int = 3
			if axis == "fruits" and is_after:
				r = r0 * clampf(pow(maxf(_ratio("fruit_g"), 0.05), 1.0 / 3.0), 0.5, 1.6)
				if not bool(d.get("bed", false)):
					n = clampi(int(round(3.0 * _ratio("fruit_set"))), 1, 6)
			if axis == "couleur_fruits":
				r = r0 * 1.25
				n = 1
			for k: int in n:
				var off: float = (k - (n - 1) * 0.5) * r * 2.1
				var p: Vector2 = c + Vector2(off, 4)
				draw_circle(p, r, col)
				draw_circle(p + Vector2(-r * 0.35, -r * 0.35), r * 0.25, Color(1, 1, 1, 0.35))
				draw_line(p + Vector2(0, -r), p + Vector2(r * 0.3, -r - 7), Color(0.35, 0.25, 0.12), 2.0)
		"vigueur":
			var s: float = clampf(_ratio("rue") if bool(d.get("bed", false)) else _ratio("shoot_m"), 0.6, 1.4) if is_after else 1.0
			var base: Vector2 = Vector2(c.x, box.end.y - 4)
			var th: float = box.size.y * 0.35 * s
			draw_line(base, base - Vector2(0, th), Color(0.42, 0.30, 0.18), 4.0 * s)
			draw_circle(base - Vector2(0, th + box.size.y * 0.18 * s), box.size.y * 0.26 * s, Color(0.36, 0.55, 0.24))
			draw_circle(base - Vector2(-box.size.y * 0.12 * s, th + box.size.y * 0.10 * s), box.size.y * 0.18 * s, Color(0.30, 0.48, 0.20))
		"floraison":
			var n2: int = clampi(int(round(7.0 * (_ratio("flowers") if is_after else 1.0))), 1, 14)
			var a: Vector2 = Vector2(box.position.x + 8, box.end.y - 10)
			var b: Vector2 = Vector2(box.end.x - 8, box.position.y + 18)
			draw_line(a, b, Color(0.42, 0.30, 0.18), 3.0)
			for k: int in n2:
				var t: float = (k + 0.5) / n2
				var p: Vector2 = a.lerp(b, t) + Vector2(0, -6 if k % 2 == 0 else 6)
				for q: int in 5:
					var ang: float = TAU * q / 5.0
					draw_circle(p + Vector2(cos(ang), sin(ang)) * 4.0, 3.2, Color(1.0, 0.86, 0.90))
				draw_circle(p, 2.0, Color(0.95, 0.80, 0.35))
		"precocite", "recolte":
			var key: String = "bloom_gdd" if axis == "precocite" else "ripening"
			var y: float = c.y
			var x0: float = box.position.x + 6
			var x1: float = box.end.x - 6
			var seg: int = 6
			for k: int in seg:
				var col2: Color = Color(0.45, 0.62, 0.30).lerp(Color(0.85, 0.62, 0.25), float(k) / (seg - 1))
				draw_rect(Rect2(x0 + (x1 - x0) * k / seg, y - 6, (x1 - x0) / seg - 2, 12), Color(col2, 0.7))
			var pos: float = 0.5
			if is_after:
				pos = clampf(0.5 + (_ratio(key) - 1.0) * 1.6, 0.08, 0.92)
			var mx: float = lerpf(x0, x1, pos)
			draw_line(Vector2(mx, y - 18), Vector2(mx, y + 18), gold, 3.0)
			draw_circle(Vector2(mx, y - 20), 6.0, Color(1.0, 0.86, 0.90) if axis == "precocite" else Color(0.75, 0.20, 0.18))
		"froid":
			# Une même échelle pour les deux thermomètres, resserrée autour des deux seuils : l'écart se voit.
			var lo: float = minf(_f(before, "frost_c"), _f(after, "frost_c")) - 5.0
			var hi: float = maxf(_f(before, "frost_c"), _f(after, "frost_c")) + 3.0
			var x: float = c.x
			var top: float = box.position.y + 4
			var bot: float = box.end.y - 14
			draw_rect(Rect2(x - 5, top, 10, bot - top), Color(ink, 0.3), false, 1.5)
			draw_circle(Vector2(x, bot + 6), 9.0, Color(0.55, 0.75, 0.95))
			var tv: float = _f(d, "frost_c")
			if not is_nan(tv):
				var yy: float = lerpf(bot, top, clampf((tv - lo) / (hi - lo), 0.0, 1.0))
				draw_rect(Rect2(x - 3, yy, 6, bot - yy), Color(0.55, 0.75, 0.95))
				draw_line(Vector2(x - 22, yy), Vector2(x + 22, yy), gold, 2.0)
		"couleur_fleurs":
			var fc: Color = d.get("flower_colour", Color(1, 1, 1))
			for k: int in 3:
				var p: Vector2 = c + Vector2((k - 1) * box.size.x * 0.3, (4 if k == 1 else -4))
				var pr: float = minf(box.size.y * 0.16, 11.0)
				for q: int in 5:
					var ang: float = TAU * q / 5.0 - PI * 0.5
					draw_circle(p + Vector2(cos(ang), sin(ang)) * pr, pr * 0.85, fc)
					draw_arc(p + Vector2(cos(ang), sin(ang)) * pr, pr * 0.85, 0.0, TAU, 16, Color(0, 0, 0, 0.18), 1.0)
				draw_circle(p, pr * 0.45, Color(0.95, 0.80, 0.35))
		"pleureur", "colonnaire", "etalement":
			_draw_habit(d, box)
		"lobes_feuille", "taille_feuille", "dentelure":
			_draw_leaf(d, box, is_after)
		"taille_fleur", "fleur_double":
			_draw_flower(d, box, is_after)
		"hauteur":
			_draw_height(d, box, is_after)
		"secheresse":
			var v: float = _f(d, "drought")
			if bool(d.get("bed", false)):
				v = v / 0.8
			var lvl: float = clampf(v, 0.0, 1.0) * 5.0
			for k: int in 5:
				var p: Vector2 = Vector2(box.position.x + box.size.x * (k + 0.5) / 5.0, c.y + 6)
				var fill: float = clampf(lvl - k, 0.0, 1.0)
				var col3: Color = Color(0.45, 0.70, 0.95, 0.25 + 0.75 * fill)
				draw_circle(p, 8.0, col3)
				draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -3), p + Vector2(7, -3), p + Vector2(0, -16)]), col3)


## Une feuille tracée comme sur la planche botanique (PlantPlate.leaf_outline) : lobes, dents, longueur et largeur
## que le moteur exprimerait ; la taille suit la longueur du limbe (avant = la même échelle).
func _draw_leaf(d: Dictionary, box: Rect2, is_after: bool) -> void:
	var lp: Dictionary = {"lobes": int(round(_f(d, "leaf_lobes"))), "serration": _f(d, "leaf_serration"), "palmate": false, "type": 0,
		"length_m": maxf(_f(d, "leaf_length_cm"), 0.5) * 0.01, "width_m": maxf(_f(d, "leaf_width_cm"), 0.3) * 0.01}
	var s: float = clampf(_f(d, "leaf_length_cm") / maxf(_f(before, "leaf_length_cm"), 0.1), 0.55, 1.5) if is_after else 1.0
	var length: float = minf(box.size.x * 0.82, box.size.y * 1.6) * 0.78 * s
	var pts: PackedVector2Array = PlantPlate.leaf_outline(lp, length)
	if pts.size() < 3:
		return
	# Base à gauche, pointe à droite, légèrement relevée.
	var xf: Transform2D = Transform2D(-0.18, Vector2(box.get_center().x - length * 0.5, box.get_center().y + length * 0.08))
	var poly: PackedVector2Array = xf * pts
	var green: Color = Color(0.40, 0.62, 0.30)
	draw_colored_polygon(poly, green)
	draw_polyline(poly + PackedVector2Array([poly[0]]), Color(0.20, 0.34, 0.14), 1.2, true)
	draw_line(xf * Vector2(-10, 0), xf * Vector2(length * 0.96, 0), Color(0.85, 0.92, 0.55, 0.8), 1.4)


## Une fleur : autant de pétales que le moteur en donne, à la taille de la fleur (l'après à l'échelle de l'avant).
func _draw_flower(d: Dictionary, box: Rect2, is_after: bool) -> void:
	var fc: Color = d.get("flower_colour", Color(1, 0.92, 0.95))
	var s: float = clampf(_f(d, "flower_cm") / maxf(_f(before, "flower_cm"), 0.05), 0.5, 1.6) if is_after else 1.0
	var r: float = minf(box.size.y, box.size.x) * 0.26 * s
	var n: int = clampi(int(round(_f(d, "petals"))), 3, 40)
	var c: Vector2 = box.get_center()
	# Plus de 8 pétales : en rangs (fleur double), le rang du dessous plus grand.
	var rows: int = clampi(int(ceil(float(n) / 8.0)), 1, 4)
	var per: int = int(ceil(float(n) / float(rows)))
	for row: int in rows:
		var rr: float = r * (1.0 - 0.22 * row)
		var off: float = PI / float(per) * row
		var shade: Color = fc.darkened(0.12 * float(rows - 1 - row))
		for q: int in per:
			var a: float = TAU * q / per + off - PI * 0.5
			var pc: Vector2 = c + Vector2(cos(a), sin(a)) * rr * 0.62
			var petal: PackedVector2Array = PackedVector2Array()
			for k: int in 14:
				var t: float = TAU * k / 14.0
				petal.append(pc + Vector2(cos(t) * rr * 0.42, sin(t) * rr * 0.26).rotated(a))
			draw_colored_polygon(petal, shade)
			draw_polyline(petal + PackedVector2Array([petal[0]]), Color(0, 0, 0, 0.15), 1.0, true)
	draw_circle(c, r * 0.20, Color(0.95, 0.80, 0.35))


## La hauteur : une silhouette posée sur une règle, haute comme le moteur le permet (hauteur limite).
func _draw_height(d: Dictionary, box: Rect2, is_after: bool) -> void:
	var ratio: float = clampf(_f(d, "height_limit_m") / maxf(_f(before, "height_limit_m"), 0.05), 0.5, 1.5) if is_after else 1.0
	var base: Vector2 = Vector2(box.get_center().x, box.end.y - 4)
	var h: float = (box.size.y - 12.0) * 0.72 * ratio
	var wood: Color = Color(0.48, 0.34, 0.20)
	draw_line(Vector2(box.position.x + 6, base.y), Vector2(box.end.x - 6, base.y), Color(ink, 0.35), 1.0)
	for k: int in 5:
		var y: float = base.y - (box.size.y - 12.0) * 0.72 * 1.4 * k / 4.0
		if y > box.position.y:
			draw_line(Vector2(box.position.x + 6, y), Vector2(box.position.x + 14, y), Color(ink, 0.35), 1.0)
	draw_line(base, base - Vector2(0, h), wood, 3.0)
	var crown: Vector2 = base - Vector2(0, h * 0.72)
	draw_circle(crown, h * 0.30, Color(0.36, 0.55, 0.24))
	draw_circle(crown + Vector2(h * 0.14, -h * 0.12), h * 0.20, Color(0.30, 0.48, 0.20))


## Une silhouette d'arbre : un tronc, des charpentières qui partent à l'angle de consigne du moteur (depuis la
## verticale ; au-delà de 90°, elles retombent), leurs rameaux à l'angle des rameaux ; la largeur suit l'étalement.
func _draw_habit(d: Dictionary, box: Rect2) -> void:
	var wood: Color = Color(0.42, 0.30, 0.18)
	var leaf: Color = Color(0.36, 0.55, 0.24, 0.85)
	var base: Vector2 = Vector2(box.get_center().x, box.end.y - 2)
	var top: Vector2 = Vector2(base.x, box.position.y + 4)
	draw_line(base, top, wood, 3.0)
	var limb: float = clampf(_f(d, "limb_deg"), 2.0, 175.0)
	var twig: float = clampf(_f(d, "twig_deg"), 2.0, 175.0)
	var spread: float = clampf(_f(d, "spread") / maxf(_f(before, "spread"), 0.05), 0.4, 1.6)
	var reach: float = box.size.y * 0.32 * spread
	for lvl: int in 4:
		var y: float = lerpf(base.y - box.size.y * 0.35, top.y + 6, lvl / 3.0)
		var l: float = reach * (1.0 - 0.18 * lvl)
		for side: float in [-1.0, 1.0]:
			var a: float = deg_to_rad(limb)
			var p0: Vector2 = Vector2(base.x, y)
			var p1: Vector2 = p0 + Vector2(side * sin(a), -cos(a)) * l
			draw_line(p0, p1, wood, 2.0)
			var b: float = deg_to_rad(twig)
			var p2: Vector2 = p1 + Vector2(side * sin(b), -cos(b)) * l * 0.55
			draw_line(p1, p2, wood, 1.5)
			draw_circle(p2, 3.5, leaf)
			draw_circle(p1, 3.0, leaf)


static func _n(v: float, dec: int = 1) -> String:
	return UiStyle.num(v, dec)


## La phrase sous l'aperçu : les valeurs du moteur, avant → après.
static func caption(a: String, b: Dictionary, c: Dictionary) -> String:
	var bed: bool = bool(b.get("bed", false))
	var f: Callable = func(d: Dictionary, k: String) -> float: return float(d.get(k, 0.0))
	var pct: Callable = func(k: String) -> String:
		var x: float = float(b.get(k, 0.0))
		return "%+d %%" % int(round(100.0 * (float(c.get(k, 0.0)) / x - 1.0))) if absf(x) > 1e-6 else "—"
	match a:
		"fruits":
			# Sans masse de fruit dans les données de l'espèce (champ facultatif), seulement les fleurs qui nouent.
			if f.call(b, "fruit_g") <= 0.0:
				return "Fleurs qui nouent : %s" % pct.call("fruit_set")
			return "Fruit moyen : %s g → %s g%s" % [_n(f.call(b, "fruit_g")), _n(f.call(c, "fruit_g")), "" if bed else " · fleurs qui nouent : %s" % pct.call("fruit_set")]
		"couleur_fruits":
			return "La couleur du fruit mûr, aujourd'hui et dans la variété visée."
		"vigueur":
			if bed:
				return "Croissance de la planche : %s" % pct.call("rue")
			return "Pousses de l'année jusqu'à %s m → %s m" % [_n(f.call(b, "shoot_m"), 2), _n(f.call(c, "shoot_m"), 2)]
		"floraison":
			return "Fleurs sur les rameaux : %s" % pct.call("flowers")
		"precocite":
			return "Chaleur cumulée avant la floraison : %s (moins = plus tôt)" % pct.call("bloom_gdd")
		"recolte":
			if bed:
				return "Chaleur cumulée jusqu'à la récolte : %s (moins = plus tôt)" % pct.call("ripening")
			return "Fruit mûr %d jours après la floraison → %d jours" % [int(round(f.call(b, "ripening"))), int(round(f.call(c, "ripening")))]
		"froid":
			if bed:
				return "La plante meurt du gel à %s °C → %s °C" % [_n(f.call(b, "frost_c")), _n(f.call(c, "frost_c"))]
			return "Les jeunes feuilles gèlent à %s °C → %s °C" % [_n(f.call(b, "frost_c")), _n(f.call(c, "frost_c"))]
		"couleur_fleurs":
			return "La couleur des pétales, aujourd'hui et dans la variété visée."
		"pleureur":
			return "Les rameaux visent %d° → %d° depuis la verticale (au-delà de 90°, ils retombent)" % [int(round(f.call(b, "twig_deg"))), int(round(f.call(c, "twig_deg")))]
		"colonnaire":
			return "Branches insérées à %d° → %d° du tronc ; couronne %s" % [int(round(f.call(b, "branch_deg"))), int(round(f.call(c, "branch_deg"))), pct.call("spread")]
		"lobes_feuille":
			return "Lobes de la feuille : %d → %d" % [int(round(f.call(b, "leaf_lobes"))), int(round(f.call(c, "leaf_lobes")))]
		"taille_feuille":
			return "Feuille de %s × %s cm → %s × %s cm" % [_n(f.call(b, "leaf_length_cm")), _n(f.call(b, "leaf_width_cm")), _n(f.call(c, "leaf_length_cm")), _n(f.call(c, "leaf_width_cm"))]
		"dentelure":
			return "Dents du bord de la feuille : %s → %s (sur 1)" % [_n(f.call(b, "leaf_serration"), 2), _n(f.call(c, "leaf_serration"), 2)]
		"taille_fleur":
			return "Fleur de %s cm → %s cm" % [_n(f.call(b, "flower_cm")), _n(f.call(c, "flower_cm"))]
		"fleur_double":
			return "Pétales par fleur : %d → %d" % [int(round(f.call(b, "petals"))), int(round(f.call(c, "petals")))]
		"hauteur":
			return "Hauteur que l'arbre peut atteindre : %s m → %s m" % [_n(f.call(b, "height_limit_m")), _n(f.call(c, "height_limit_m"))]
		"etalement":
			return "Couronne : largeur %s ; branches à %d° → %d° du tronc" % [pct.call("spread"), int(round(f.call(b, "branch_deg"))), int(round(f.call(c, "branch_deg")))]
		"secheresse":
			if bed:
				return "Réserve d'eau épuisable sans souffrir : %d %% → %d %%" % [int(round(100.0 * f.call(b, "drought"))), int(round(100.0 * f.call(c, "drought")))]
			return "Tolérance à la sécheresse : %s → %s (sur 1)" % [_n(f.call(b, "drought"), 2), _n(f.call(c, "drought"), 2)]
	return ""
