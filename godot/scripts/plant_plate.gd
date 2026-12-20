class_name PlantPlate
extends Control
## Planche botanique d'une plante précise (pas d'une espèce) : tout ce qui est dessiné vient du moteur.
## - le port : la vraie plante rendue par PlantVignette (nue si elle perd ses feuilles, pour lire la charpente) ;
## - la feuille : tracée à partir des getters (lobes, dents, lobes palmés, aiguille ou écaille, longueur, largeur, couleur) ;
## - la fleur : couleur et floraison du jour ; la coupe du tronc : ses vrais cernes ;
## - « En bref » : hauteur, diamètre, âge, parents ; la ligne « ce qui la distingue de l'espèce » : les axes génétiques
##   marqués (|z| >= 0,5), avec les noms fournis par l'appelant ou, à défaut, ceux du moteur.
## Aucun code propre à une espèce. Style : papier et cadre peints (res://art/planches/fond_planche.jpg s'il existe,
## sinon un papier dessiné ici), couleurs de la plante posterisées et réchauffées comme les vignettes de l'atelier,
## légendes en serif italique.
##
## Usage : `var pp := PlantPlate.new().setup(sim, {"nom": "Chêne pédonculé n°3", "latin": "Quercus robur", "age": 14,
##   "parents": "n°1 × n°2", "ecarts": {"pleureur": 1.6}, "labels": {"pleureur": "Port pleureur"}})` puis add_child(pp).
## `closable` : bandeau « Retour » en haut et Échap, signal `closed`. `info.distingue` remplace la ligne « ce qui la
## distingue de l'espèce » (planches de référence de l'écran Botanique).

signal closed

const PLATE_W: float = 1672.0
const PLATE_H: float = 941.0
const STRIP_H: float = 46.0
## Espace de dessin = celui du fond peint (1672 x 941). Bord du papier, filets du cadre (vert et or), zone où doit
## tenir tout le texte, et les quatre coins ornés de feuilles, que rien ne recouvre.
const FRAME: Rect2 = Rect2(14, 12, 1644, 917)
const RULE_GREEN: Rect2 = Rect2(62, 56, 1548, 814)
const RULE_GOLD: Rect2 = Rect2(74, 68, 1524, 790)
const INNER: Rect2 = Rect2(82, 74, 1508, 786)
const CORNERS: Array[Rect2] = [Rect2(60, 55, 230, 160), Rect2(1380, 55, 230, 160), Rect2(60, 700, 230, 170), Rect2(1380, 700, 230, 170)]
const LEAF_BOX: Rect2 = Rect2(110, 220, 460, 200)
const FLOWER_BOX: Rect2 = Rect2(110, 492, 460, 150)
const PORT_BOX: Rect2 = Rect2(640, 84, 400, 556)
const SECTION_C: Vector2 = Vector2(1270, 268)
const SECTION_R: float = 118.0
const FACTS_BOX: Rect2 = Rect2(1080, 466, 440, 228)
const TITLE_X: float = 835.0
const BG_ART: String = "planches/fond_planche"
const MARKED: float = 0.5

const INK: Color = Color(0.25, 0.17, 0.10)
const INK_MID: Color = Color(0.40, 0.29, 0.18)
const PAPER: Color = Color(0.93, 0.87, 0.74)
const LIGHT: Vector2 = Vector2(-0.62, -0.78)

## Fondu peint (le même que les vignettes de l'atelier) : posterisé et réchauffé.
const PAINT_SHADER: String = """
shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 q = floor(c.rgb * 7.0 + 0.5) / 7.0;
	c.rgb = mix(c.rgb, q, 0.35);
	c.rgb *= vec3(1.14, 1.10, 0.96);
	COLOR = c * COLOR;
}
"""

var sim: TreeSim
var info: Dictionary = {}
var closable: bool = false
## Texture du port (rendu du moteur), nulle tant que le rendu n'est pas revenu (ou en mode headless).
var port_texture: Texture2D = null
## Le port est dessiné sans feuilles ni fleurs.
var bare: bool = false
var _port_rect: TextureRect
var _vig: PlantVignette
var _bg: Texture2D = null
var _s: float = 1.0
var _o: Vector2 = Vector2.ZERO
var _top: float = 0.0
var _leaf: Dictionary = {}
var _items: Array = []


func setup(plant: TreeSim, plant_info: Dictionary = {}) -> PlantPlate:
	sim = plant
	info = plant_info
	_leaf = leaf_params(sim)
	bare = _wants_bare(sim)
	_items = layout()
	queue_redraw()
	return self


func _ready() -> void:
	clip_contents = true
	if get_parent() is not Container:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiStyle.make_theme(16)
	_bg = Game.load_art(BG_ART)  # null si le fond peint manque : papier dessiné en code
	_top = STRIP_H if closable else 0.0
	if closable:
		var strip: PanelContainer = PanelContainer.new()
		strip.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		strip.custom_minimum_size = Vector2(0, STRIP_H)
		strip.add_theme_stylebox_override("panel", UiStyle.box(Color(UiStyle.PANEL.r, UiStyle.PANEL.g, UiStyle.PANEL.b, 0.96), UiStyle.LINE, 1, 14.0, 5.0))
		add_child(strip)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		strip.add_child(h)
		var back: Button = UiStyle.button("‹  Retour", 15, HORIZONTAL_ALIGNMENT_CENTER)
		back.name = "PlantPlate_Retour"
		back.custom_minimum_size = Vector2(110, 32)
		back.pressed.connect(func() -> void: closed.emit())
		h.add_child(back)
		h.add_child(UiStyle.caps_label("Planche de la plante", 12))
	_port_rect = TextureRect.new()
	_port_rect.name = "PlantPlate_Port"
	_port_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_port_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_port_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh: Shader = Shader.new()
	sh.code = PAINT_SHADER
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	_port_rect.material = m
	_port_rect.self_modulate = Color(0.80, 0.74, 0.66)  # les rameaux fins, plus foncés pour se lire sur le papier
	add_child(_port_rect)
	resized.connect(_place)
	if sim != null:
		_render_port()


func _unhandled_input(event: InputEvent) -> void:
	if closable and visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		closed.emit()
		get_viewport().set_input_as_handled()


## Le port se dessine nu (charpente lisible) quand la plante perd ses feuilles et a déjà du bois à montrer.
static func _wants_bare(p: TreeSim) -> bool:
	if p == null or p.is_bed() or p.get_evergreen():
		return false
	return p.get_height_m() >= 1.2


func _render_port() -> void:
	if DisplayServer.get_name() == "headless" or sim == null:
		return
	if _vig == null:
		_vig = PlantVignette.new()
		_vig.name = "PlantPlate_Vignette"
		add_child(_vig)
	_vig.host.leaf_mi.visible = not bare
	_vig.host.flower_mi.visible = not bare
	var tex: ImageTexture = await _vig.render(sim, PORT_BOX.size.x / PORT_BOX.size.y)
	if not is_instance_valid(self):
		return
	port_texture = tex
	_port_rect.texture = tex
	_place()


## Place le port : pied posé sur la ligne de sol, au centre de PORT_BOX, à l'échelle de la planche.
func _place() -> void:
	_fit()
	if _port_rect == null:
		return
	if port_texture == null:
		_port_rect.visible = false
		queue_redraw()
		return
	var ts: Vector2 = port_texture.get_size()
	var box: Rect2 = Rect2(PORT_BOX.position + Vector2(10, 10), PORT_BOX.size - Vector2(20, 14))
	var k: float = minf(box.size.x / maxf(ts.x, 1.0), box.size.y / maxf(ts.y, 1.0))
	var sz: Vector2 = ts * k
	var pos: Vector2 = Vector2(box.get_center().x - sz.x * 0.5, box.end.y - sz.y)
	_port_rect.position = _o + pos * _s
	_port_rect.size = sz * _s
	_port_rect.visible = true
	queue_redraw()


func _fit() -> void:
	var avail: Vector2 = Vector2(size.x, size.y - _top)
	_s = minf(avail.x / PLATE_W, avail.y / PLATE_H)
	_o = Vector2((size.x - PLATE_W * _s) * 0.5, _top + (avail.y - PLATE_H * _s) * 0.5)


# ------------------------------------------------ données -----------------------------------------

## Ce qu'il faut pour tracer la feuille, lu une fois dans le moteur.
static func leaf_params(p: TreeSim) -> Dictionary:
	if p == null:
		return {"lobes": 0, "serration": 0.0, "palmate": false, "type": 0, "length_m": 0.08, "width_m": 0.04, "color": Color(0.35, 0.5, 0.25)}
	return {
		"lobes": p.get_leaf_lobes(), "serration": p.get_leaf_serration(), "palmate": p.get_leaf_palmate(),
		"type": p.get_leaf_type(), "length_m": p.get_leaf_length_m(), "width_m": p.get_leaf_width_m(), "color": p.get_leaf_color(),
	}


## Demi-largeur du limbe (fraction) à t (0 base .. 1 pointe) : lobes pennés ou bord denté.
static func _leaf_hw(t: float, lobes_ps: int, serr: float, flip: float) -> float:
	var b: float
	if lobes_ps > 0:
		b = pow(sin(PI * pow(t, 0.70)), 0.85)
		if t > 0.12 and t < 0.97:
			var u: float = (t - 0.12) / 0.85
			var k: float = 0.5 - 0.5 * cos(TAU * (float(lobes_ps) * u + 0.22 * flip))
			b *= lerpf(0.36, 1.0, pow(k, 0.7))
		b += 0.15 * exp(-pow((t - 0.035) / 0.035, 2.0))
		if serr > 0.0 and t > 0.06 and t < 0.97:
			b *= 1.0 + 0.10 * serr * (fposmod(t * 40.0, 1.0) - 0.5)
	else:
		b = pow(sin(PI * pow(t, 0.78)), 0.80)
		b *= 1.0 - 0.45 * smoothstep(0.78, 1.0, t)
		if serr > 0.0 and t > 0.06 and t < 0.97:
			var saw: float = fposmod(t * 30.0, 1.0)
			b *= 1.0 + 0.12 * serr * (saw - 0.5)
			b += 0.085 * serr * saw * sin(PI * t)
	return maxf(b, 0.0)


## Contour d'une feuille (ou d'une aiguille, d'une écaille), base en (0, 0), pointe vers +x à `length`.
static func leaf_outline(p: Dictionary, length: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var ll: float = float(p.get("length_m", 0.08))
	var lw: float = float(p.get("width_m", 0.04))
	var ratio: float = clampf(lw / ll if ll > 0.001 else 0.55, 0.04, 1.6)
	var lobes: int = int(p.get("lobes", 0))
	var serr: float = float(p.get("serration", 0.0))
	var kind: int = int(p.get("type", 0))
	if kind == 1:  # aiguille : très étroite, pointue
		var hw: float = length * clampf(ratio, 0.02, 0.08) * 0.5
		for i: int in 25:
			var t: float = float(i) / 24.0
			pts.append(Vector2(t * length, hw * pow(sin(PI * pow(t, 0.6)), 0.5)))
		for i: int in range(24, -1, -1):
			var t: float = float(i) / 24.0
			pts.append(Vector2(t * length, -hw * pow(sin(PI * pow(t, 0.6)), 0.5)))
		return pts
	if kind == 2:  # écailles serrées le long d'un rameau aplati
		var n: int = 9
		var hw2: float = length * 0.09
		for i: int in n:
			var x0: float = float(i) / float(n) * length
			var x1: float = float(i + 1) / float(n) * length
			pts.append(Vector2(x0, hw2 * 0.55))
			pts.append(Vector2(lerpf(x0, x1, 0.8), hw2 * (1.0 - 0.3 * float(i) / float(n))))
		pts.append(Vector2(length, 0.0))
		for i: int in range(n - 1, -1, -1):
			var x0: float = float(i) / float(n) * length
			var x1: float = float(i + 1) / float(n) * length
			pts.append(Vector2(lerpf(x0, x1, 0.8), -hw2 * (1.0 - 0.3 * float(i) / float(n))))
			pts.append(Vector2(x0, -hw2 * 0.55))
		return pts
	if bool(p.get("palmate", false)) and lobes > 1:
		# Lobes rayonnant d'un point : pointes réparties sur ±150° autour de l'axe, sinus du pétiole à la base.
		var rad: float = length * 0.5
		var c: Vector2 = palm_center(lobes, length)
		var spread: float = deg_to_rad(150.0)
		var w: float = spread / float(lobes) * 0.9
		var depth: float = _palm_depth(lobes)
		var n: int = 360
		for i: int in n:
			var a: float = -PI + TAU * float(i) / float(n)
			var m: float = 0.0
			for k: int in lobes:
				var ak: float = -spread + 2.0 * spread * float(k) / float(lobes - 1)
				var lk: float = 1.0 - 0.28 * absf(ak) / spread
				m = maxf(m, lk * exp(-pow((a - ak) / w, 2.0)))
			var r: float = depth + (1.0 - depth) * m
			r *= 1.0 - 0.55 * exp(-pow((absf(a) - PI) / 0.30, 2.0))  # sinus à la base
			if serr > 0.0:
				r *= 1.0 + 0.07 * serr * (fposmod(a * 18.0, 1.0) - 0.5)
			# l'axe de la feuille est +x : angle 0 = la pointe ; on aplatit à la largeur de l'espèce.
			pts.append(c + Vector2(cos(a), sin(a) * clampf(ratio, 0.6, 1.3)) * rad * r)
		return pts
	var lobes_ps: int = maxi(lobes / 2, 0)
	var half_w: float = length * ratio * 0.5
	var nn: int = 240
	for i: int in nn + 1:
		var t: float = float(i) / float(nn)
		pts.append(Vector2(t * length, _leaf_hw(t, lobes_ps, serr, 0.0) * half_w))
	for i: int in range(nn, -1, -1):
		var t: float = float(i) / float(nn)
		pts.append(Vector2(t * length, -_leaf_hw(t, lobes_ps, serr, 1.0) * half_w))
	return pts


static func _palm_depth(lobes: int) -> float:
	return clampf(0.80 - 0.05 * float(lobes), 0.45, 0.72)


## Centre d'une feuille palmée de longueur `length` : le sinus du pétiole tombe en (0, 0).
static func palm_center(lobes: int, length: float) -> Vector2:
	return Vector2(length * 0.5 * 0.45 * _palm_depth(lobes), 0.0)


## Mots de la feuille, d'après les getters.
static func leaf_words(p: Dictionary) -> String:
	var kind: int = int(p.get("type", 0))
	var lc: float = float(p.get("length_m", 0.0)) * 100.0
	var wc: float = float(p.get("width_m", 0.0)) * 100.0
	if kind == 1:
		return "aiguille de %s cm" % _num(lc)
	if kind == 2:
		return "feuilles en écailles serrées"
	var lobes: int = int(p.get("lobes", 0))
	var serr: float = float(p.get("serration", 0.0))
	var form: String
	if lobes > 0 and bool(p.get("palmate", false)):
		form = "%d lobes en éventail" % lobes
	elif lobes > 0:
		form = "%d lobes, %d de chaque côté" % [lobes, maxi(lobes / 2, 1)]
	elif serr >= 0.4:
		form = "bord denté"
	elif serr > 0.05:
		form = "bord finement denté"
	else:
		form = "bord lisse"
	return "%s cm sur %s cm, %s" % [_num(lc), _num(wc), form]


static func _num(x: float, dec: int = 1) -> String:
	if x > 0.0 and x < 0.095:
		return ("%.2f" % x).replace(".", ",")
	if dec <= 0 or absf(x - roundf(x)) < 0.05 or absf(x) >= 20.0:
		return str(roundi(x))
	return (("%." + str(dec) + "f") % x).replace(".", ",")


## Noms latin et commun de l'espèce de la plante (repli quand l'appelant ne les donne pas).
func _species_names() -> Array:
	var i: int = sim.get_species() if sim != null else 0
	var latin: PackedStringArray = sim.get_species_names() if sim != null else PackedStringArray()
	var common: PackedStringArray = sim.get_species_common_names() if sim != null else PackedStringArray()
	return [latin[i] if i < latin.size() else "", common[i] if i < common.size() else ""]


## Les axes marqués (|z| >= 0,5), du plus fort au plus faible : [{id, label, z, words}].
func marked_axes() -> Array:
	var ecarts: Dictionary = info.get("ecarts", {})
	var labels: Dictionary = info.get("labels", {})
	var engine: Dictionary = {}
	if sim != null:
		for a: Dictionary in sim.get_heredity_axes():
			engine[String(a["id"])] = a
	var out: Array = []
	for k: Variant in ecarts.keys():
		var id: String = String(k)
		var z: float = float(ecarts[k])
		if absf(z) < MARKED:
			continue
		var ax: Dictionary = engine.get(id, {})
		if sim != null and ax.is_empty():
			continue  # un axe que l'espèce n'exprime pas (lobes d'un merisier) : rien à montrer
		var lab: Variant = labels.get(id, ax.get("label", id))
		var label: String = String(lab["label"]) if lab is Dictionary else String(lab)
		var word: String = String(ax.get("plus" if z > 0.0 else "moins", ""))
		if lab is Dictionary:
			word = String((lab as Dictionary).get("plus" if z > 0.0 else "moins", word))
		var how: String = "nettement" if absf(z) >= 1.5 else "un peu"
		var words: String = "%s %s" % [how, word] if word != "" else ("%s au-dessus de l'espèce" % how if z > 0.0 else "%s au-dessous de l'espèce" % how)
		out.append({"id": id, "label": label, "z": z, "words": words})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(float(a["z"])) > absf(float(b["z"])))
	return out


func distinct_text() -> String:
	var ecarts: Dictionary = info.get("ecarts", {})
	if String(info.get("distingue", "")) != "":  # l'appelant dit lui-même ce qu'elle est (planche de référence)
		return String(info["distingue"])
	if ecarts.is_empty():
		return "Ce qui la distingue de l'espèce : pas encore mesuré, la plante n'a pas été étudiée au laboratoire."
	var marked: Array = marked_axes()
	if marked.is_empty():
		return "Ce qui la distingue de l'espèce : rien de marqué, tous ses traits sont dans la moyenne."
	var parts: Array = []
	for m: Dictionary in marked:
		parts.append("%s (%s)" % [m["label"], m["words"]])
	return "Ce qui la distingue de l'espèce : " + ", ".join(parts) + "."


# ------------------------------------------------ mise en page ------------------------------------

func _font(italic: bool = true, weight: int = 400) -> Font:
	return PlateView.pf(weight, italic)


func _w(s: String, sz: int, f: Font) -> float:
	return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x


## Un texte posé : taille réduite jusqu'à tenir dans `maxw`, puis coupé avec « … » s'il le faut.
## align : 0 gauche (x = bord gauche), 1 centré (x = centre), 2 droite (x = bord droit).
func _put(s: String, x: float, y: float, sz: int, col: Color, maxw: float, align: int = 0, italic: bool = true, min_sz: int = 11) -> Dictionary:
	var f: Font = _font(italic)
	var size_i: int = sz
	while size_i > min_sz and _w(s, size_i, f) > maxw:
		size_i -= 1
	var txt: String = s
	if _w(txt, size_i, f) > maxw:
		while txt.length() > 1 and _w(txt + "…", size_i, f) > maxw:
			txt = txt.substr(0, txt.length() - 1)
		txt = txt.strip_edges() + "…"
	var w: float = _w(txt, size_i, f)
	var left: float = x if align == 0 else (x - w * 0.5 if align == 1 else x - w)
	var asc: float = f.get_ascent(size_i)
	var item: Dictionary = {"s": txt, "x": left, "y": y, "size": size_i, "col": col, "italic": italic,
		"rect": Rect2(left, y - asc, w, asc + f.get_descent(size_i))}
	return item


## Coupe `s` en lignes de largeur `maxw` (au plus `max_lines`, la dernière coupée avec « … »), taille réduite d'abord.
func _wrap(s: String, x: float, y: float, sz: int, col: Color, maxw: float, max_lines: int, line_h: float, align: int = 1, min_sz: int = 12) -> Array:
	var f: Font = _font(true)
	var size_i: int = sz
	var lines: Array = []
	while true:
		lines = _split(s, size_i, f, maxw)
		if lines.size() <= max_lines or size_i <= min_sz:
			break
		size_i -= 1
	if lines.size() > max_lines:
		var keep: Array = lines.slice(0, max_lines)
		keep[max_lines - 1] = String(keep[max_lines - 1]) + " " + " ".join(lines.slice(max_lines))
		lines = keep
	var out: Array = []
	for i: int in lines.size():
		out.append(_put(String(lines[i]), x, y + float(i) * line_h, size_i, col, maxw, align, true, size_i))
	return out


func _split(s: String, sz: int, f: Font, maxw: float) -> Array:
	var lines: Array = []
	var cur: String = ""
	for word: String in s.split(" ", false):
		var t: String = word if cur == "" else cur + " " + word
		if cur != "" and _w(t, sz, f) > maxw:
			lines.append(cur)
			cur = word
		else:
			cur = t
	if cur != "":
		lines.append(cur)
	return lines


## Tous les textes de la planche (espace de dessin), calculés sans dessiner : le dessin et l'auto-test les lisent.
func layout() -> Array:
	var it: Array = []
	if sim == null:
		return it
	var names: Array = _species_names()
	var latin: String = String(info.get("latin", names[0]))
	var nom: String = String(info.get("nom", names[1]))
	var age: float = float(info.get("age", sim.get_age_years()))
	var h: float = sim.get_height_m()
	var d: float = sim.get_trunk_diameter_cm()
	var bed: bool = sim.is_bed()
	# Légendes des éléments : un titre et une ou deux lignes concrètes.
	var cx_l: float = LEAF_BOX.get_center().x
	it.append(_put("La feuille", cx_l, LEAF_BOX.end.y + 26, 23, INK, LEAF_BOX.size.x, 1))
	it.append(_put(leaf_words(_leaf), cx_l, LEAF_BOX.end.y + 48, 16, INK_MID, LEAF_BOX.size.x, 1))
	var fd: float = sim.get_flower_density()
	var bloom: float = sim.get_bloom_progress()
	var fl: String
	if fd > 0.02:
		fl = "en fleur aujourd'hui, floraison à %d %%" % roundi(clampf(fd, 0.0, 1.0) * 100.0)
	elif bloom >= 1.0:
		fl = "floraison passée cette année"
	else:
		fl = "pas en fleur aujourd'hui ; dessinée à la couleur de ses fleurs"
	it.append(_put("La fleur", cx_l, FLOWER_BOX.end.y + 26, 23, INK, FLOWER_BOX.size.x, 1))
	it.append(_put(fl, cx_l, FLOWER_BOX.end.y + 48, 16, INK_MID, FLOWER_BOX.size.x, 1))
	var cx_p: float = PORT_BOX.get_center().x
	it.append(_put("Le port en hiver" if bare else "Le port aujourd'hui", cx_p, PORT_BOX.end.y + 28, 23, INK, PORT_BOX.size.x, 1))
	it.append(_put(("sans les feuilles, pour voir les branches ; %s m de haut" if bare else "tel qu'il pousse, %s m de haut") % _num(h), cx_p, PORT_BOX.end.y + 50, 16, INK_MID, PORT_BOX.size.x + 40, 1))
	var cx_r: float = SECTION_C.x
	var rings: PackedFloat32Array = sim.get_ring_widths()
	var ry: float = SECTION_C.y + SECTION_R + 34
	it.append(_put("La coupe du tronc", cx_r, ry, 23, INK, 440, 1))
	var rtxt: String
	if bed or d <= 0.05:
		rtxt = "pas de tronc à couper"
	elif rings.is_empty():
		rtxt = "%s cm de diamètre, pas encore de cerne complet" % _num(d)
	else:
		var lo: float = INF
		var hi: float = 0.0
		for w: float in rings:
			if w > 0.0:
				lo = minf(lo, w)
			hi = maxf(hi, w)
		rtxt = "%d cernes, de %s à %s mm par an" % [rings.size(), _num(lo), _num(hi)]
	it.append(_put(rtxt, cx_r, ry + 22, 16, INK_MID, 440, 1))
	# « En bref » : les vraies mesures.
	var fx: float = FACTS_BOX.position.x + 22
	var vx: float = FACTS_BOX.position.x + 170
	var vw: float = FACTS_BOX.end.x - vx - 18
	var y: float = FACTS_BOX.position.y + 40
	it.append(_put("En bref", FACTS_BOX.get_center().x, y, 24, INK, FACTS_BOX.size.x - 40, 1))
	y += 38
	var rows: Array = [["Hauteur", "%s m" % _num(h)], ["Diamètre", "—" if bed or d <= 0.05 else "%s cm à 1,30 m" % _num(d) if h > 1.3 else "%s cm" % _num(d)],
		["Âge", "moins d'un an" if age < 1.0 else ("%d an%s" % [floori(age), "s" if floori(age) > 1 else ""])],
		["Feuillage", "persistant" if sim.get_evergreen() else "caduc"]]
	var parents: String = String(info.get("parents", ""))
	for r: Array in rows:
		it.append(_put(String(r[0]), fx, y, 17, INK_MID, vx - fx - 10, 0))
		it.append(_put(String(r[1]), vx, y, 18, INK, vw, 0, false))
		y += 30
	it.append(_put("Parents", fx, y, 17, INK_MID, vx - fx - 10, 0))
	it.append_array(_wrap(parents if parents != "" else "inconnus", vx, y, 18, INK, vw, 2, 22, 0, 13))
	# Titre : nom latin en grand, nom commun dessous, ce qui la distingue.
	it.append(_put(latin, TITLE_X, 782, 52, INK, 1060, 1, true, 24))
	it.append(_put(nom, TITLE_X, 811, 23, INK_MID, 1000, 1, true, 14))
	it.append_array(_wrap(distinct_text(), TITLE_X, 836, 15, INK_MID, 1060, 2, 18, 1, 12))
	return it


# ------------------------------------------------ dessin ------------------------------------------

## Couleur « peinte » : même fondu que les vignettes (posterisée, réchauffée).
static func paint(c: Color) -> Color:
	var q: Color = Color(floorf(c.r * 7.0 + 0.5) / 7.0, floorf(c.g * 7.0 + 0.5) / 7.0, floorf(c.b * 7.0 + 0.5) / 7.0)
	var m: Color = c.lerp(q, 0.35)
	return Color(minf(m.r * 1.14, 1.0), minf(m.g * 1.10, 1.0), minf(m.b * 0.96, 1.0), c.a)


static func _h(x: float) -> float:
	return fposmod(sin(x * 12.9898 + 78.233) * 43758.5453, 1.0)


func _shapes() -> void:
	draw_set_transform(_o, 0.0, Vector2(_s, _s))


func _text_mode() -> void:
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _valid(pts: PackedVector2Array) -> bool:
	return pts.size() >= 3 and not Geometry2D.triangulate_polygon(pts).is_empty()


func _centroid(pts: PackedVector2Array) -> Vector2:
	var c: Vector2 = Vector2.ZERO
	for p: Vector2 in pts:
		c += p
	return c / float(maxi(pts.size(), 1))


func _scaled(pts: PackedVector2Array, c: Vector2, k: float, shift: Vector2 = Vector2.ZERO) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in pts:
		out.append(c + (p - c) * k + shift)
	return out


## Aplat au couteau : couleur de fond, côté lumière plus clair, ombre en bas à droite, quelques touches larges
## dans la forme, un contour brun léger.
func _daub(pts_in: PackedVector2Array, base_raw: Color, seed_i: int, edge: float = 1.1) -> void:
	var pts: PackedVector2Array = pts_in
	if not _valid(pts):
		pts = Geometry2D.convex_hull(pts)
		if not _valid(pts):
			return
	var base: Color = paint(base_raw)
	var c: Vector2 = _centroid(pts)
	var bb: Rect2 = Rect2(pts[0], Vector2.ZERO)
	for p: Vector2 in pts:
		bb = bb.expand(p)
	var m: float = minf(bb.size.x, bb.size.y)
	draw_colored_polygon(pts, base)
	for poly: PackedVector2Array in Geometry2D.intersect_polygons(pts, _scaled(pts, c, 1.0, -LIGHT * m * 0.16)):
		if _valid(poly):
			draw_colored_polygon(poly, Color(base.darkened(0.22), 0.55))
	for poly2: PackedVector2Array in Geometry2D.intersect_polygons(pts, _scaled(pts, c, 0.9, LIGHT * m * 0.18)):
		if _valid(poly2):
			draw_colored_polygon(poly2, Color(base.lightened(0.16), 0.45))
	var rg: RandomNumberGenerator = RandomNumberGenerator.new()
	rg.seed = seed_i
	var n: int = clampi(int(bb.size.x * bb.size.y / 260.0), 6, 140)
	var ang: float = rg.randf_range(-0.6, 0.6)
	for i: int in n:
		var a: Vector2 = Vector2(rg.randf_range(bb.position.x, bb.end.x), rg.randf_range(bb.position.y, bb.end.y))
		var len_: float = rg.randf_range(0.10, 0.28) * maxf(bb.size.x, bb.size.y)
		var b: Vector2 = a + Vector2.from_angle(ang + rg.randf_range(-0.35, 0.35)) * len_
		if not Geometry2D.is_point_in_polygon(a, pts) or not Geometry2D.is_point_in_polygon(b, pts):
			continue
		var tone: Color = base.lightened(rg.randf_range(0.04, 0.22)) if rg.randf() < 0.55 else base.darkened(rg.randf_range(0.05, 0.20))
		tone = tone.lerp(Color(0.95, 0.80, 0.50), 0.10 * rg.randf())
		draw_line(a, b, Color(tone, 0.45), clampf(m * rg.randf_range(0.05, 0.12), 1.5, 9.0), true)
	if edge > 0.0:
		var closed_pts: PackedVector2Array = pts.duplicate()
		closed_pts.append(pts[0])
		draw_polyline(closed_pts, Color(INK, 0.55), edge, true)


func _paper() -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, Vector2(PLATE_W, PLATE_H))
	if _bg != null:
		# Image peinte : couvre la planche en gardant ses proportions.
		var ts: Vector2 = _bg.get_size()
		var k: float = maxf(PLATE_W / ts.x, PLATE_H / ts.y)
		var src_size: Vector2 = Vector2(PLATE_W, PLATE_H) / k
		draw_texture_rect_region(_bg, r, Rect2((ts - src_size) * 0.5, src_size))
		return
	# Papier peint en code : fond crème, touches de couteau, bords plus chauds, cadre brun à deux filets.
	draw_rect(r, Color(0.36, 0.27, 0.18))
	var rg: RandomNumberGenerator = RandomNumberGenerator.new()
	rg.seed = 7
	for i: int in 420:
		var p: Vector2 = Vector2(rg.randf() * PLATE_W, rg.randf() * PLATE_H)
		if FRAME.grow(-24).has_point(p):
			continue
		var col: Color = Color(0.36, 0.27, 0.18).lerp(Color(0.62, 0.46, 0.28), rg.randf()).lerp(Color(0.25, 0.30, 0.22), rg.randf() * 0.25)
		var b: Vector2 = p + Vector2.from_angle(rg.randf_range(-0.4, 0.4) + (PI * 0.5 if rg.randf() < 0.5 else 0.0)) * rg.randf_range(20, 60)
		draw_line(p, b, Color(col, 0.55), rg.randf_range(4, 12), true)
	var paper: Rect2 = FRAME.grow(-12)
	draw_rect(paper, PAPER)
	for i: int in 900:
		var p: Vector2 = Vector2(rg.randf_range(paper.position.x, paper.end.x), rg.randf_range(paper.position.y, paper.end.y))
		var b: Vector2 = p + Vector2.from_angle(rg.randf_range(-0.5, 0.5)) * rg.randf_range(14, 50)
		var tone: Color = PAPER.lightened(rg.randf_range(0.02, 0.14)) if rg.randf() < 0.6 else PAPER.darkened(rg.randf_range(0.02, 0.08))
		draw_line(p, b, Color(tone.lerp(Color(0.98, 0.84, 0.60), 0.2 * rg.randf()), 0.35), rg.randf_range(3, 10), true)
	for k: int in 10:
		draw_rect(paper.grow(-float(k) * 6.0), Color(0.55, 0.38, 0.20, 0.035), false, 6.0)
	draw_rect(paper, Color(0.30, 0.21, 0.13), false, 3.0)
	draw_rect(RULE_GREEN, Color(0.30, 0.38, 0.22, 0.85), false, 2.0)
	draw_rect(RULE_GREEN.grow(-5), Color(0.30, 0.38, 0.22, 0.6), false, 1.0)
	draw_rect(RULE_GOLD, Color(0.78, 0.60, 0.22, 0.8), false, 1.2)


func _draw() -> void:
	if size.x < 100.0 or size.y < 100.0 or sim == null:
		return
	_fit()
	_text_mode()
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.WALL)
	_shapes()
	_paper()
	_draw_leaf()
	_draw_flowers()
	_draw_port_ground()
	_draw_section()
	_draw_facts_box()
	_draw_title_rule()
	_text_mode()
	for t: Dictionary in _items:
		var fs: int = maxi(8, roundi(float(t["size"]) * _s))
		draw_string(_font(bool(t["italic"])), _o + Vector2(float(t["x"]), float(t["y"])) * _s, String(t["s"]), HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs, t["col"])
	_shapes()


func _draw_leaf() -> void:
	var p: Dictionary = _leaf
	var kind: int = int(p.get("type", 0))
	var col: Color = p.get("color", Color(0.35, 0.5, 0.25))
	col.a = 1.0
	var box: Rect2 = LEAF_BOX
	if kind == 1 or kind == 2:
		# Rameau garni : aiguilles (ou écailles) de part et d'autre d'un rameau brun.
		var a: Vector2 = Vector2(box.position.x + 30, box.get_center().y + 60)
		var b: Vector2 = Vector2(box.end.x - 30, box.get_center().y - 50)
		var bark: Color = paint(sim.get_bark_color())
		draw_line(a, b, Color(INK, 0.6), 7.0, true)
		draw_line(a, b, bark, 5.0, true)
		var dir: Vector2 = (b - a).normalized()
		if kind == 2:
			for s: int in 5:
				var t: float = 0.15 + 0.17 * float(s)
				var base: Vector2 = a.lerp(b, t)
				var side: float = 1.0 if s % 2 == 0 else -1.0
				var rot: float = dir.angle() + side * 0.7
				var pts: PackedVector2Array = PackedVector2Array()
				for q: Vector2 in leaf_outline(p, 120.0):
					pts.append(base + q.rotated(rot))
				_daub(pts, col, 30 + s, 0.9)
			var main_: PackedVector2Array = PackedVector2Array()
			for q: Vector2 in leaf_outline(p, a.distance_to(b) * 1.05):
				main_.append(a + q.rotated(dir.angle()))
			_daub(main_, col, 29, 0.9)
			return
		var nl: float = clampf(float(p.get("length_m", 0.02)) * 100.0 * 22.0, 40.0, 110.0)
		var count: int = 26
		for s: int in count:
			var t: float = 0.08 + 0.88 * float(s) / float(count - 1)
			var base: Vector2 = a.lerp(b, t)
			for side: float in [1.0, -1.0]:
				var rot: float = dir.angle() + side * (0.75 + 0.25 * _h(float(s) + side))
				var pts: PackedVector2Array = PackedVector2Array()
				for q: Vector2 in leaf_outline(p, nl * (0.85 + 0.3 * _h(float(s) * 3.1))):
					pts.append(base + q.rotated(rot))
				draw_colored_polygon(pts, paint(col.darkened(0.15 * _h(float(s) * 1.7 + side))))
				draw_polyline(pts, Color(INK, 0.35), 0.6, true)
		return
	# Feuille large : à l'échelle de la boîte, inclinée, pétiole court.
	var ll: float = maxf(float(p.get("length_m", 0.08)), 0.005)
	var lw: float = maxf(float(p.get("width_m", 0.04)), 0.003)
	var palm: bool = bool(p.get("palmate", false)) and int(p.get("lobes", 0)) > 1
	var rot2: float = -1.2 if palm else -0.42
	# Taille : le contour tourné (pétiole compris) remplit la boîte, centré.
	var unit: PackedVector2Array = leaf_outline(p, 100.0)
	unit.append(Vector2(-12.0, 0.0))
	var ub: Rect2 = Rect2(unit[0].rotated(rot2), Vector2.ZERO)
	for q: Vector2 in unit:
		ub = ub.expand(q.rotated(rot2))
	var k: float = minf(box.size.x * 0.88 / maxf(ub.size.x, 1.0), box.size.y * 0.90 / maxf(ub.size.y, 1.0))
	var length: float = 100.0 * k
	var pet: float = length * 0.12
	var dirv: Vector2 = Vector2.from_angle(rot2)
	var origin: Vector2 = box.get_center() - ub.get_center() * k
	var node: Vector2 = origin - dirv * pet
	var xf: Transform2D = Transform2D(rot2, origin)
	draw_line(node - dirv * 6.0, origin, Color(INK, 0.6), 4.0, true)
	draw_line(node - dirv * 6.0, origin, paint(col.darkened(0.25)), 2.6, true)
	var pts2: PackedVector2Array = PackedVector2Array()
	var raw: PackedVector2Array = leaf_outline(p, length)
	for i: int in raw.size():
		if i > 0 and raw[i].distance_to(raw[i - 1]) < 0.2:
			continue
		pts2.append(xf * raw[i])
	_daub(pts2, col, 11, 1.2)
	var vein: Color = Color(paint(col).lightened(0.45), 0.8)
	if palm:
		var lobes: int = int(p.get("lobes", 0))
		var c: Vector2 = palm_center(lobes, length)
		for kk: int in lobes:
			var ak: float = deg_to_rad(-150.0) + deg_to_rad(300.0) * float(kk) / float(lobes - 1)
			var tip: Vector2 = c + Vector2(cos(ak), sin(ak)) * length * 0.42
			draw_line(xf * c, xf * tip, vein, 1.6, true)
		return
	draw_line(xf * Vector2.ZERO, xf * Vector2(length * 0.95, 0), vein, 2.2, true)
	var lobes_ps: int = maxi(int(p.get("lobes", 0)) / 2, 0)
	var hw: float = length * (lw / ll) * 0.5
	var serr: float = float(p.get("serration", 0.0))
	if lobes_ps > 0:
		for kk: int in lobes_ps:
			var tc: float = 0.12 + 0.85 * (float(kk) + 0.5) / float(lobes_ps)
			for sg: float in [1.0, -1.0]:
				var hh: float = _leaf_hw(tc, lobes_ps, serr, 0.0 if sg > 0.0 else 1.0) * hw
				draw_line(xf * Vector2((tc - 0.07) * length, 0), xf * Vector2(minf(tc + 0.02, 0.97) * length, sg * hh * 0.86), vein, 1.3, true)
	else:
		var tv: float = 0.10
		while tv < 0.86:
			var te: float = tv + 0.13
			var hw2: float = _leaf_hw(te, 0, serr, 0.0) * hw
			for sg2: float in [1.0, -1.0]:
				draw_polyline(PackedVector2Array([xf * Vector2(tv * length, 0), xf * Vector2((tv + 0.06) * length, sg2 * hw2 * 0.30), xf * Vector2(te * length, sg2 * hw2 * 0.86)]), vein, 1.2, true)
			tv += 0.09


## Fleur générique : cinq pétales de la couleur du moteur ; autant de fleurs sur le brin que la floraison du jour.
func _draw_flowers() -> void:
	var col: Color = sim.get_flower_color()
	col.a = 1.0
	var fd: float = clampf(sim.get_flower_density(), 0.0, 1.0)
	var n: int = clampi(1 + roundi(fd * 7.0), 1, 8)
	var box: Rect2 = FLOWER_BOX
	var a: Vector2 = Vector2(box.position.x + 40, box.end.y - 20)
	var c1: Vector2 = Vector2(box.position.x + 160, box.position.y + 40)
	var b: Vector2 = Vector2(box.end.x - 50, box.position.y + 70)
	var stem: PackedVector2Array = PackedVector2Array()
	for i: int in 25:
		var t: float = float(i) / 24.0
		stem.append(a.lerp(c1, t).lerp(c1.lerp(b, t), t))
	var green: Color = paint(Color(0.36, 0.42, 0.22))
	draw_polyline(stem, Color(INK, 0.55), 4.5, true)
	draw_polyline(stem, green, 3.0, true)
	var alpha: float = 1.0 if fd > 0.02 else 0.6
	var cones: bool = sim.get_fruit_kind() == 3 or sim.get_fruit_kind() == 4  # résineux : un petit cône dressé
	var big: bool = n == 1
	for k: int in n:
		var t: float = 0.95 if big else 0.30 + 0.65 * float(k) / float(maxi(n - 1, 1))
		var j: int = int(t * 24.0)
		var base: Vector2 = stem[clampi(j, 0, 24)]
		var off: Vector2 = Vector2(0, -22).rotated(0.9 * (_h(float(k) * 2.3) - 0.5))
		var cpos: Vector2 = base + off
		draw_line(base, cpos, green, 1.6, true)
		var r: float = (44.0 if big else 24.0) * (0.85 + 0.3 * _h(float(k) + 0.4))
		if cones:
			_cone(cpos, r, col, alpha, 50 + k)
		else:
			_flower(cpos, r, 0.6 * _h(float(k) * 5.1), col, alpha, 50 + k)


## Fleur d'un résineux (cône femelle) : écailles en losanges serrées sur un ovale dressé.
func _cone(c: Vector2, r: float, col: Color, alpha: float, seed_i: int) -> void:
	var oval: PackedVector2Array = PackedVector2Array()
	for k: int in 32:
		var a: float = TAU * float(k) / 32.0
		oval.append(c + Vector2(cos(a) * r * 0.42, sin(a) * r * 0.85 - r * 0.6))
	var cc: Color = col
	cc.a = alpha
	_daub(oval, cc, seed_i, 0.9)
	for row: int in 6:
		var y: float = c.y - r * 0.6 - r * 0.7 + float(row) * r * 0.28
		var half: float = r * 0.42 * sqrt(maxf(0.0, 1.0 - pow((y - (c.y - r * 0.6)) / (r * 0.85), 2.0)))
		draw_line(Vector2(c.x - half, y), Vector2(c.x, y + r * 0.12), Color(INK, 0.4 * alpha), 0.8, true)
		draw_line(Vector2(c.x + half, y), Vector2(c.x, y + r * 0.12), Color(INK, 0.4 * alpha), 0.8, true)


func _flower(c: Vector2, r: float, rot: float, col: Color, alpha: float, seed_i: int) -> void:
	for i: int in 5:
		var ang: float = rot + TAU * float(i) / 5.0
		var pts: PackedVector2Array = PackedVector2Array()
		for s: int in 16:
			var u: float = float(s) / 15.0 * PI
			var pr: Vector2 = Vector2(sin(u) * r * 0.55 * (1.0 - 0.2 * cos(u)), (1.0 - cos(u)) * 0.5 * r)
			pts.append(c + Vector2(pr.x * 0.9, pr.y).rotated(ang - PI * 0.5) * 1.0)
		var cc: Color = col.lerp(PAPER, 0.08)
		cc.a = alpha
		_daub(pts, cc, seed_i * 7 + i, 0.8)
	draw_circle(c, r * 0.20, Color(paint(Color(0.85, 0.66, 0.20)), alpha))
	for i: int in 9:
		draw_circle(c + Vector2.from_angle(float(i) * 0.7 + rot) * r * 0.16, 1.4, Color(INK, 0.5 * alpha))


func _draw_port_ground() -> void:
	var gy: float = PORT_BOX.end.y - 4.0
	var rg: RandomNumberGenerator = RandomNumberGenerator.new()
	rg.seed = 21
	for i: int in 26:
		var x: float = rg.randf_range(PORT_BOX.position.x + 40, PORT_BOX.end.x - 40)
		var w: float = rg.randf_range(30, 90)
		draw_line(Vector2(x - w * 0.5, gy + rg.randf_range(-3, 5)), Vector2(x + w * 0.5, gy + rg.randf_range(-3, 5)),
			Color(paint(Color(0.48, 0.42, 0.26)).lerp(PAPER, rg.randf_range(0.1, 0.5)), 0.55), rg.randf_range(3, 7), true)
	if port_texture == null:
		var f: Font = _font(true)
		_text_mode()
		var s: String = "…"
		draw_string(f, _o + Vector2(PORT_BOX.get_center().x - 6, PORT_BOX.get_center().y) * _s, s, HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(8, roundi(30 * _s)), Color(INK, 0.5))
		_shapes()


## Coupe du tronc : écorce de la couleur du moteur, un trait par cerne réel (bois initial clair, bois final sombre).
func _draw_section() -> void:
	var c: Vector2 = SECTION_C
	var r: float = SECTION_R
	var d: float = sim.get_trunk_diameter_cm()
	if sim.is_bed() or d <= 0.05:
		draw_circle(c, r * 0.5, Color(INK, 0.08))
		return
	var rings: PackedFloat32Array = sim.get_ring_widths()
	var early: PackedFloat32Array = sim.get_ring_earlywood_fraction()
	var stress: PackedFloat32Array = sim.get_ring_stress()
	var contrast: float = clampf(sim.get_ring_contrast(), 0.0, 1.0)
	var bark_col: Color = sim.get_bark_color()
	bark_col.a = 1.0
	var outer: PackedVector2Array = _ring_poly(c, r, 0.02, 3)
	_daub(outer, bark_col, 91, 1.4)
	var bark_in: float = 0.90
	var wood_r: float = r * bark_in
	var wood_col: Color = Color(0.86, 0.72, 0.50)
	var late_col: Color = Color(0.60, 0.40, 0.22)
	_daub(_ring_poly(c, wood_r, 0.015, 4), wood_col, 92, 0.8)
	var total: float = 0.0
	for w: float in rings:
		total += maxf(w, 0.0)
	if total > 0.0:
		var rr: float = 0.0
		for i: int in rings.size():
			var w: float = maxf(rings[i], 0.0) / total * wood_r
			var ef: float = clampf(early[i] if i < early.size() else 0.6, 0.1, 0.95)
			var st: float = clampf(stress[i] if i < stress.size() else 0.0, 0.0, 1.0)
			var r_late: float = rr + w * ef
			rr += w
			if w * _s > 0.6:
				var band: Color = paint(late_col.lerp(Color(0.40, 0.24, 0.12), st * 0.6))
				band.a = 0.35 + 0.45 * contrast
				var lw: float = maxf((rr - r_late), 0.6)
				draw_arc(c, (r_late + rr) * 0.5, 0.0, TAU, 96, band, lw, true)
			draw_arc(c, rr, 0.0, TAU, 96, Color(INK, 0.35 + 0.3 * st), 0.6, true)
	else:
		draw_arc(c, wood_r * 0.5, 0.0, TAU, 64, Color(INK, 0.3), 0.6, true)
	for k: int in 18:
		var a: float = TAU * float(k) / 18.0 + 0.1 * sin(float(k) * 1.7)
		draw_line(c + Vector2.from_angle(a) * wood_r * 0.06, c + Vector2.from_angle(a) * wood_r * 0.97, Color(INK, 0.10), 0.7, true)
	draw_circle(c, 2.4, Color(INK, 0.8))


func _ring_poly(c: Vector2, r: float, amp: float, seed_i: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for k: int in 96:
		var a: float = TAU * float(k) / 96.0
		var m: float = 1.0 + amp * (sin(3.0 * a + float(seed_i)) * 0.6 + sin(7.0 * a + float(seed_i) * 2.0) * 0.4)
		pts.append(c + Vector2(cos(a), sin(a)) * r * m)
	return pts


func _draw_facts_box() -> void:
	var b: Rect2 = FACTS_BOX
	draw_rect(b, Color(PAPER.lightened(0.10), 0.55))
	draw_rect(b, Color(INK, 0.55), false, 1.2)
	draw_rect(b.grow(-5), Color(INK, 0.30), false, 0.7)
	var y: float = b.position.y + 54
	draw_line(Vector2(b.position.x + 40, y), Vector2(b.end.x - 40, y), Color(INK, 0.35), 0.8, true)


func _draw_title_rule() -> void:
	var y: float = 728.0
	var cx: float = TITLE_X
	draw_line(Vector2(cx - 220, y), Vector2(cx - 18, y), Color(INK, 0.6), 1.0, true)
	draw_line(Vector2(cx + 18, y), Vector2(cx + 220, y), Color(INK, 0.6), 1.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(cx, y - 6), Vector2(cx + 6, y), Vector2(cx, y + 6), Vector2(cx - 6, y)]), Color(INK, 0.8))
