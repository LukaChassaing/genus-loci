class_name PlantPlate
extends Control
## Planche botanique d'une plante précise (pas d'une espèce) : tout ce qui est dessiné vient du moteur.
## - le port : la vraie plante rendue par PlantVignette ; un arbre qui perd ses feuilles a deux ports à la même échelle,
##   en été (feuilles, fleurs et fruits du jour) et en hiver (nu, en gravure, pour lire la charpente), et une règle en m ;
## - la feuille : tracée à partir des getters (lobes, dents, lobes palmés, aiguille ou écaille, longueur, largeur, couleur),
##   avec sa barre d'échelle ;
## - la fleur et le fruit : dessinés d'après les traits floraux du moteur (get_floral_traits : inflorescence, pétales,
##   couleurs, corolle voyante ou fleurs discrètes ; type, taille, forme et couleur du fruit mûr) ;
## - la coupe du tronc : ses vrais cernes ;
## - « En bref » : hauteur, diamètre, âge, parents ; la ligne « ce qui la distingue de l'espèce » : les axes génétiques
##   marqués (|z| >= 0,5), avec les noms fournis par l'appelant ou, à défaut, ceux du moteur.
## Aucun code propre à une espèce. Style : papier et cadre peints (res://art/planches/fond_planche.jpg s'il existe,
## sinon un papier dessiné ici), l'intérieur voilé d'un papier uni pour que les dessins se lisent ; couleurs de la plante
## posterisées et réchauffées comme les vignettes de l'atelier ; légendes en serif italique.
## `thumb` : miniature (papier uni, sans texte ni coupe du tronc ; le port d'été en grand, la feuille, la fleur, le fruit).
## `info.reference` : planche de référence d'une espèce (écran Botanique) : pas de ligne « ce qui la distingue » ;
## `info.bloom_doy`, `info.ripe_doy` : jours de pleine floraison et de fruits mûrs relevés pendant la croissance.
##
## Usage : `var pp := PlantPlate.new().setup(sim, {"nom": "Chêne pédonculé n°3", "latin": "Quercus robur", "age": 14,
##   "parents": "n°1 × n°2", "ecarts": {"pleureur": 1.6}, "labels": {"pleureur": "Port pleureur"}})` puis add_child(pp).
## `closable` : bandeau « Retour » en haut (avec « Enregistrer en PNG », save_png) et Échap, signal `closed`. `info.distingue` remplace la ligne « ce qui la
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
const LEAF_BOX: Rect2 = Rect2(110, 222, 420, 186)
const FLOWER_BOX: Rect2 = Rect2(110, 486, 205, 124)
const FRUIT_BOX: Rect2 = Rect2(322, 472, 228, 150)
const PORT_SUMMER: Rect2 = Rect2(560, 84, 300, 560)
const PORT_WINTER: Rect2 = Rect2(880, 84, 300, 560)
const PORT_ONE: Rect2 = Rect2(560, 84, 620, 560)
const PORT_BOX: Rect2 = Rect2(560, 84, 620, 560)   # la zone des ports (sol commun à PORT_BOX.end.y)
const RULER_X: float = 1205.0
const SECTION_C: Vector2 = Vector2(1405, 300)
const SECTION_R: float = 85.0
const FACTS_BOX: Rect2 = Rect2(1235, 452, 340, 200)
## Miniature : le port d'été à gauche, la feuille, la fleur et le fruit à droite (pas de texte).
const T_PORT: Rect2 = Rect2(90, 70, 900, 800)
const T_LEAF: Rect2 = Rect2(1030, 90, 560, 390)
const T_FLOWER: Rect2 = Rect2(1030, 520, 270, 340)
const T_FRUIT: Rect2 = Rect2(1320, 520, 270, 340)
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
## Port d'hiver en gravure : la luminance devient un dégradé d'encre brune, les rameaux fins renforcés.
const ENGRAVE_SHADER: String = """
shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float l = dot(c.rgb, vec3(0.30, 0.59, 0.11));
	vec3 ink = vec3(0.22, 0.15, 0.09);
	vec3 light = vec3(0.55, 0.43, 0.30);
	COLOR = vec4(mix(ink, light, clamp(l * 1.2, 0.0, 1.0)), clamp(c.a * 1.7, 0.0, 1.0)) * COLOR;
}
"""

var sim: TreeSim
var info: Dictionary = {}
var closable: bool = false
## Texture du port d'été (rendu du moteur), nulle tant que le rendu n'est pas revenu (ou en mode headless).
var port_texture: Texture2D = null
## Texture du port d'hiver (arbres qui perdent leurs feuilles), même cadrage et même échelle que l'été.
var winter_texture: Texture2D = null
## Deux ports, été et hiver (arbre caduc qui a déjà du bois à montrer).
var bare: bool = false
## Miniature : papier uni, pas de texte.
var thumb: bool = false
var _port_rect: TextureRect
var _winter_rect: TextureRect
var _floral: Dictionary = {}
var _px_per_m: float = 0.0       # échelle des ports (espace de planche), pour la règle
var _vig: PlantVignette
var _bg: Texture2D = null
var _s: float = 1.0
var _o: Vector2 = Vector2.ZERO
var _top: float = 0.0
var _leaf: Dictionary = {}
var _items: Array = []
## « Enregistrer en PNG » et la ligne qui dit où l'image est partie (bandeau des planches `closable`).
var png_button: Button
var png_status: Label


func setup(plant: TreeSim, plant_info: Dictionary = {}) -> PlantPlate:
	sim = plant
	info = plant_info
	_leaf = leaf_params(sim)
	_floral = sim.get_floral_traits() if sim != null else {}
	bare = _wants_bare(sim)
	_items = layout()
	queue_redraw()
	return self


func _ready() -> void:
	clip_contents = true
	if get_parent() is not Container:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiStyle.make_theme(16)
	_bg = null if thumb else Game.load_art(BG_ART)  # null si le fond peint manque : papier dessiné en code
	_top = STRIP_H if closable else 0.0
	if closable:
		var strip: PanelContainer = PanelContainer.new()
		strip.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		strip.custom_minimum_size = Vector2(0, STRIP_H)
		strip.add_theme_stylebox_override("panel", UiStyle.box(Color(UiStyle.on(UiStyle.PANEL).r, UiStyle.on(UiStyle.PANEL).g, UiStyle.on(UiStyle.PANEL).b, 0.96), UiStyle.on(UiStyle.LINE), 1, 14.0, 5.0))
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
		png_button = UiStyle.button("Enregistrer en PNG", 15, HORIZONTAL_ALIGNMENT_CENTER)
		png_button.name = "PlantPlate_PNG"
		png_button.custom_minimum_size = Vector2(190, 32)
		png_button.tooltip_text = "Enregistrer la planche en image, dans le dossier Images (sous-dossier Bloomery)"
		png_button.pressed.connect(func() -> void: save_png())
		h.add_child(png_button)
		png_status = UiStyle.serif_label("", 13, UiStyle.on(UiStyle.TEXT_DIM), 400, true)
		png_status.name = "PlantPlate_PNGStatut"
		png_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		png_status.clip_text = true
		png_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		h.add_child(png_status)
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
	add_child(_port_rect)
	_winter_rect = TextureRect.new()
	_winter_rect.name = "PlantPlate_PortHiver"
	_winter_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_winter_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_winter_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh2: Shader = Shader.new()
	sh2.code = ENGRAVE_SHADER
	var m2: ShaderMaterial = ShaderMaterial.new()
	m2.shader = sh2
	_winter_rect.material = m2
	_winter_rect.visible = false
	add_child(_winter_rect)
	resized.connect(_place)
	if sim != null:
		_render_port()


func _unhandled_input(event: InputEvent) -> void:
	if closable and visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		closed.emit()
		get_viewport().set_input_as_handled()


## Dossier des planches enregistrées : Images/Bloomery (ou user://planches si le système n'a pas de dossier Images).
static func png_dir() -> String:
	var pics: String = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if pics == "" or not DirAccess.dir_exists_absolute(pics):
		return ProjectSettings.globalize_path("user://planches")
	return pics.path_join("Bloomery")


## Nom de fichier de la planche : espèce, âge, date du jour (« chene_pedoncule_40_ans_2026-12-23_14h05.png »).
func png_name() -> String:
	var nm: String = ""
	if sim != null:
		var names: PackedStringArray = sim.get_species_common_names()
		var i: int = sim.get_species()
		nm = names[i] if i >= 0 and i < names.size() else ""
	var clean: String = ""
	for ch: String in nm.to_lower().replace("é", "e").replace("è", "e").replace("ê", "e").replace("à", "a").replace("ç", "c").replace("ô", "o").replace("î", "i").replace("ï", "i").replace("û", "u").replace("ù", "u").replace("â", "a"):
		clean += ch if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") else "_"
	var age: int = int(sim.get_age_years()) if sim != null else 0
	var t: Dictionary = Time.get_datetime_dict_from_system()
	return "%s_%d_ans_%04d-%02d-%02d_%02dh%02d.png" % [clean if clean != "" else "plante", age, t["year"], t["month"], t["day"], t["hour"], t["minute"]]


## Enregistre la planche telle qu'elle est affichée (sans le bandeau) en PNG ; `path` vide : png_dir()/png_name().
## Renvoie le chemin écrit, ou "" (sans rendu, en headless, rien n'est écrit) ; png_status dit le résultat.
func save_png(path: String = "") -> String:
	if path == "":
		path = png_dir().path_join(png_name())
	var img: Image = null
	if DisplayServer.get_name() != "headless":  # sans rendu, frame_post_draw n'arrive jamais
		await RenderingServer.frame_post_draw
		img = get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		_png_said("Pas d'image à enregistrer (aucun rendu à l'écran).")
		return ""
	var k: Vector2 = Vector2(img.get_size()) / get_viewport().get_visible_rect().size
	var x: Transform2D = get_global_transform_with_canvas()
	var r: Rect2 = Rect2(x * _o, x.basis_xform(Vector2(PLATE_W, PLATE_H) * _s))
	var px: Rect2i = Rect2i(Vector2i((r.position * k).round()), Vector2i((r.size * k).round())).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if px.size.x < 8 or px.size.y < 8:
		_png_said("Pas d'image à enregistrer (planche hors de l'écran).")
		return ""
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var err: int = img.get_region(px).save_png(path)
	if err != OK:
		_png_said("Échec de l'enregistrement (%s)." % error_string(err))
		return ""
	_png_said("Enregistrée : %s" % path)
	return path


func _png_said(t: String) -> void:
	if png_status != null:
		png_status.text = t
		png_status.tooltip_text = t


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
	var two: bool = bare and not thumb
	var box: Rect2 = T_PORT if thumb else (PORT_SUMMER if two else PORT_ONE)
	var px_h: int = 360 if thumb else 760
	# Été : feuilles, fleurs et fruits du jour ; hiver : le bois seul. Même caméra, même recadrage : même échelle.
	_vig.host.leaf_mi.visible = true
	_vig.host.flower_mi.visible = true
	var summer: Image = await _vig.render_image(sim, box.size.x / box.size.y, px_h)
	if not is_instance_valid(self):
		return
	var winter: Image = null
	if two:
		_vig.host.leaf_mi.visible = false
		_vig.host.flower_mi.visible = false
		winter = await _vig.render_image(sim, box.size.x / box.size.y, px_h)
		if not is_instance_valid(self):
			return
	var used: Rect2i = summer.get_used_rect()
	if winter != null:
		used = used.merge(winter.get_used_rect())
	if used.size.x > 2 and used.size.y > 2:
		summer = summer.get_region(used)
		if winter != null:
			winter = winter.get_region(used)
	port_texture = ImageTexture.create_from_image(summer)
	_port_rect.texture = port_texture
	if winter != null:
		winter_texture = ImageTexture.create_from_image(winter)
		_winter_rect.texture = winter_texture
	_place()


## Place les ports : pied posé sur la ligne de sol, centrés dans leur boîte, à la même échelle.
func _place() -> void:
	_fit()
	if _port_rect == null:
		return
	if port_texture == null:
		_port_rect.visible = false
		_winter_rect.visible = false
		queue_redraw()
		return
	var two: bool = winter_texture != null
	var boxes: Array = [T_PORT] if thumb else ([PORT_SUMMER, PORT_WINTER] if two else [PORT_ONE])
	var ts: Vector2 = port_texture.get_size()
	var b0: Rect2 = Rect2((boxes[0] as Rect2).position + Vector2(8, 8), (boxes[0] as Rect2).size - Vector2(16, 12))
	var k: float = minf(b0.size.x / maxf(ts.x, 1.0), b0.size.y / maxf(ts.y, 1.0))
	var sz: Vector2 = ts * k
	var h: float = sim.get_height_m()
	_px_per_m = sz.y / h if h > 0.05 else 0.0
	var rects: Array = [_port_rect, _winter_rect]
	for i: int in boxes.size():
		var b: Rect2 = Rect2((boxes[i] as Rect2).position + Vector2(8, 8), (boxes[i] as Rect2).size - Vector2(16, 12))
		var pos: Vector2 = Vector2(b.get_center().x - sz.x * 0.5, b.end.y - sz.y)
		var r: TextureRect = rects[i]
		r.position = _o + pos * _s
		r.size = sz * _s
		r.visible = true
	_winter_rect.visible = two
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
## Légendes : titre à 24, ligne concrète à 18 au moins 17 ; rien sur une miniature.
func layout() -> Array:
	var it: Array = []
	if sim == null or thumb:
		return it
	var names: Array = _species_names()
	var latin: String = String(info.get("latin", names[0]))
	var nom: String = String(info.get("nom", names[1]))
	var age: float = float(info.get("age", sim.get_age_years()))
	var h: float = sim.get_height_m()
	var d: float = sim.get_trunk_diameter_cm()
	var bed: bool = sim.is_bed()
	var cx_l: float = LEAF_BOX.get_center().x
	it.append(_put("La feuille", cx_l, LEAF_BOX.end.y + 30, 24, INK, LEAF_BOX.size.x, 1))
	it.append(_put(leaf_words(_leaf), cx_l, LEAF_BOX.end.y + 54, 18, INK_MID, LEAF_BOX.size.x, 1, true, 17))
	it.append(_put("La fleur", FLOWER_BOX.get_center().x, FLOWER_BOX.end.y + 30, 24, INK, FLOWER_BOX.size.x, 1))
	it.append_array(_wrap(flower_words(), FLOWER_BOX.get_center().x, FLOWER_BOX.end.y + 54, 18, INK_MID, FLOWER_BOX.size.x, 2, 20, 1, 17))
	it.append(_put("Le fruit", FRUIT_BOX.get_center().x, FRUIT_BOX.end.y + 30, 24, INK, FRUIT_BOX.size.x, 1))
	it.append_array(_wrap(fruit_words(), FRUIT_BOX.get_center().x, FRUIT_BOX.end.y + 54, 18, INK_MID, FRUIT_BOX.size.x, 2, 20, 1, 17))
	if bare:
		it.append(_put(String(info.get("titre_ete", "Aujourd'hui")), PORT_SUMMER.get_center().x, PORT_BOX.end.y + 30, 24, INK, PORT_SUMMER.size.x, 1))
		it.append(_put("%s, %s m" % [String(info.get("jour", "tel qu'il pousse")), _num(h)], PORT_SUMMER.get_center().x, PORT_BOX.end.y + 54, 18, INK_MID, PORT_SUMMER.size.x, 1, true, 17))
		it.append(_put("En hiver", PORT_WINTER.get_center().x, PORT_BOX.end.y + 30, 24, INK, PORT_WINTER.size.x, 1))
		it.append(_put("sans les feuilles : la charpente", PORT_WINTER.get_center().x, PORT_BOX.end.y + 54, 18, INK_MID, PORT_WINTER.size.x, 1, true, 17))
	else:
		it.append(_put("Le port", PORT_ONE.get_center().x, PORT_BOX.end.y + 30, 24, INK, PORT_ONE.size.x, 1))
		it.append(_put(("%s m de haut, %s" % [_num(h), "feuillage persistant" if sim.get_evergreen() else "tel qu'il pousse"]) if not bed else "la planche de potager, %s m de haut" % _num(h), PORT_ONE.get_center().x, PORT_BOX.end.y + 54, 18, INK_MID, PORT_ONE.size.x, 1, true, 17))
	var rings: PackedFloat32Array = sim.get_ring_widths()
	var ry: float = SECTION_C.y + SECTION_R + 34
	if not (bed or d <= 0.05):
		it.append(_put("La coupe du tronc", SECTION_C.x, ry, 24, INK, 330, 1))
		var rtxt: String
		if rings.is_empty():
			rtxt = "%s cm, pas encore de cerne complet" % _num(d)
		else:
			var lo: float = INF
			var hi: float = 0.0
			for w: float in rings:
				if w > 0.0:
					lo = minf(lo, w)
				hi = maxf(hi, w)
			rtxt = "%d cernes, de %s à %s mm par an" % [rings.size(), _num(lo), _num(hi)]
		it.append(_put(rtxt, SECTION_C.x, ry + 24, 18, INK_MID, 330, 1, true, 17))
	# « En bref » : les vraies mesures.
	var fx: float = FACTS_BOX.position.x + 20
	var vx: float = FACTS_BOX.position.x + 140
	var vw: float = FACTS_BOX.end.x - vx - 14
	var y: float = FACTS_BOX.position.y + 38
	it.append(_put("En bref", FACTS_BOX.get_center().x, y, 24, INK, FACTS_BOX.size.x - 40, 1))
	y += 36
	var rows: Array = [["Hauteur", "%s m" % _num(h)], ["Diamètre", "—" if bed or d <= 0.05 else "%s cm à 1,30 m" % _num(d) if h > 1.3 else "%s cm" % _num(d)],
		["Âge", "moins d'un an" if age < 1.0 else ("%d an%s" % [floori(age), "s" if floori(age) > 1 else ""])]]
	var parents: String = String(info.get("parents", ""))
	for r: Array in rows:
		it.append(_put(String(r[0]), fx, y, 18, INK_MID, vx - fx - 8, 0, true, 17))
		it.append(_put(String(r[1]), vx, y, 18, INK, vw, 0, false, 17))
		y += 30
	it.append(_put("Parents", fx, y, 18, INK_MID, vx - fx - 8, 0, true, 17))
	it.append_array(_wrap(parents if parents != "" else "inconnus", vx, y, 18, INK, vw, 2, 22, 0, 17))
	# Titre : nom latin en grand, nom commun dessous ; ce qui la distingue (pas sur une planche de référence).
	it.append(_put(latin, TITLE_X, 768, 48, INK, 1000, 1, true, 24))
	it.append(_put(nom, TITLE_X, 798, 24, INK_MID, 1000, 1, true, 17))
	if not bool(info.get("reference", false)):
		it.append_array(_wrap(distinct_text(), TITLE_X, 824, 17, INK_MID, 1000, 2, 20, 1, 17))
	return it


## « fleur de 3 cm, en grappe » ; « fleurs discrètes, sans pétales voyants » ; date de pleine floraison si relevée.
func flower_words() -> String:
	var t: String
	var fk: int = sim.get_fruit_kind()
	if fk == 3 or fk == 4:
		t = "jeune cône"
	elif _discreet_flowers():
		t = "discrètes, sans pétales"
	else:
		var inf: String = {"solitary": "seule", "corymb": "en corymbe", "raceme": "en grappe", "panicle": "en panicule",
			"spike": "en épi", "verticillaster": "en étages", "cluster": "en bouquet"}.get(String(_floral.get("inflorescence", "")), "")
		t = "%s cm%s" % [_num(float(_floral.get("flower_size_cm", 0.0))), (", " + inf) if inf != "" else ""]
	if info.has("bloom_doy") and int(info["bloom_doy"]) > 0:
		t = "%s, le %s" % [t, ContestEdition.date_text(int(info["bloom_doy"]))]
	return t


## « fruit charnu de 6 cm, mûr vers le 20 septembre ».
func fruit_words() -> String:
	var kind: int = sim.get_fruit_kind()
	var names_k: Array = ["charnu", "noix", "samare", "cône pendant", "cône dressé", "graine à arille", "cynorrhodon", "akènes"]
	var nm: String = names_k[clampi(kind, 0, 7)]
	if kind == 0:
		nm = {"pips": "à pépins", "stone": "à noyau", "seeds": "baie"}.get(String(_floral.get("fruit_core", "")), nm)
	var t: String = "%s, %s cm" % [nm, _num(float(_floral.get("fruit_size_cm", 0.0)))]
	if kind == 0 and String(_floral.get("fruit_core", "")) != "":
		t += ", et sa coupe"
	if info.has("ripe_doy") and int(info["ripe_doy"]) > 0:
		t += ", mûr le %s" % ContestEdition.date_text(int(info["ripe_doy"]))
	return t


func _discreet_flowers() -> bool:
	return float(_floral.get("flower_display", 1.0)) < 0.1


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
	if thumb:
		draw_rect(r, PAPER.lightened(0.12))
		draw_rect(RULE_GREEN, Color(0.30, 0.38, 0.22, 0.85), false, 6.0)
		return
	if _bg != null:
		# Image peinte : couvre la planche en gardant ses proportions.
		var ts: Vector2 = _bg.get_size()
		var k: float = maxf(PLATE_W / ts.x, PLATE_H / ts.y)
		var src_size: Vector2 = Vector2(PLATE_W, PLATE_H) / k
		draw_texture_rect_region(_bg, r, Rect2((ts - src_size) * 0.5, src_size))
		_veil()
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
	_veil()


## Voile de papier uni sur l'intérieur du cadre (le cadre peint et ses coins restent), plus fort derrière les ports :
## les dessins se lisent sur un fond calme.
func _veil() -> void:
	var inner: Rect2 = RULE_GOLD.grow(-4)
	draw_rect(inner, Color(PAPER.lightened(0.10), 0.86))
	if thumb:
		draw_rect(inner, Color(PAPER.lightened(0.12), 0.95))
		return
	for k: int in 4:
		draw_rect(PORT_BOX.grow(-float(k) * 6.0 + 10.0), Color(PAPER.lightened(0.14), 0.22))


func _draw() -> void:
	if size.x < 60.0 or size.y < 40.0 or sim == null:
		return
	_fit()
	_text_mode()
	draw_rect(Rect2(Vector2.ZERO, size), UiStyle.WALL)
	_shapes()
	_paper()
	if thumb:
		_draw_leaf(T_LEAF, false)
		_draw_flowers(T_FLOWER)
		_draw_fruit(T_FRUIT)
		_draw_port_ground(T_PORT)
		return
	_draw_leaf(LEAF_BOX, true)
	_draw_flowers(FLOWER_BOX)
	_draw_fruit(FRUIT_BOX, true)
	for b: Rect2 in ([PORT_SUMMER, PORT_WINTER] if bare else [PORT_ONE]):
		_draw_port_ground(b)
	_draw_ruler()
	if not (sim.is_bed() or sim.get_trunk_diameter_cm() <= 0.05):
		_draw_section()
	_draw_facts_box()
	_draw_title_rule()
	_text_mode()
	for t: Dictionary in _items:
		var fs: int = maxi(8, roundi(float(t["size"]) * _s))
		draw_string(_font(bool(t["italic"])), _o + Vector2(float(t["x"]), float(t["y"])) * _s, String(t["s"]), HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs, t["col"])
	_shapes()


## Règle graduée en mètres à côté des ports, du sol au sommet de l'arbre (même échelle que les ports).
func _draw_ruler() -> void:
	if _px_per_m <= 0.0 or port_texture == null:
		return
	var h: float = sim.get_height_m()
	var gy: float = PORT_BOX.end.y - 4.0
	var top: float = gy - h * _px_per_m
	var x: float = RULER_X
	draw_line(Vector2(x, gy), Vector2(x, top), Color(INK, 0.75), 1.4, true)
	var step: float = 1.0
	for c: float in [0.5, 1.0, 2.0, 5.0, 10.0]:
		step = c
		if h / c <= 8.0:
			break
	var m: float = 0.0
	while m <= h + 0.001:
		var y: float = gy - m * _px_per_m
		draw_line(Vector2(x - 6, y), Vector2(x + 6, y), Color(INK, 0.75), 1.2, true)
		m += step
	_text_mode()
	var f: Font = _font(true)
	draw_string(f, _o + Vector2(x - 12, top - 10) * _s, "%s m" % _num(h), HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(8, roundi(17 * _s)), INK)
	draw_string(f, _o + Vector2(x + 9, gy + 5) * _s, "0", HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(8, roundi(15 * _s)), INK_MID)
	_shapes()


func _draw_leaf(box: Rect2, with_scale: bool) -> void:
	var p: Dictionary = _leaf
	var kind: int = int(p.get("type", 0))
	var col: Color = p.get("color", Color(0.35, 0.5, 0.25))
	col.a = 1.0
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
	if with_scale:
		_scale_bar(Vector2(box.position.x + 4, box.end.y + 2), length / (ll * 100.0))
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


## Barre d'échelle : une longueur ronde (1, 2, 5, 10, 20 cm…) qui fait de 40 à 140 px de planche.
func _scale_bar(at: Vector2, px_per_cm: float) -> void:
	if px_per_cm <= 0.0:
		return
	var cm: float = 1.0
	for c: float in [0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 50.0]:
		cm = c
		if c * px_per_cm >= 40.0:
			break
	var w: float = cm * px_per_cm
	draw_line(at, at + Vector2(w, 0), Color(INK, 0.8), 2.0, true)
	for x: float in [0.0, w]:
		draw_line(at + Vector2(x, -5), at + Vector2(x, 5), Color(INK, 0.8), 1.4, true)
	_text_mode()
	draw_string(_font(true), _o + (at + Vector2(w + 8, 6)) * _s, "%s cm" % _num(cm), HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(8, roundi(16 * _s)), INK_MID)
	_shapes()


## La fleur d'après les traits du moteur : corolle (nombre, largeur, échancrure, coupe des pétales ; deux lèvres si
## zygomorphe ; cœur et étamines) disposée selon l'inflorescence ; chaton ou épi discret si les fleurs ne sont pas
## voyantes ; petit cône dressé pour un résineux.
func _draw_flowers(box: Rect2) -> void:
	var col: Color = _floral.get("flower_color", sim.get_flower_color())
	col.a = 1.0
	var green: Color = paint(Color(0.36, 0.42, 0.22))
	var fk: int = sim.get_fruit_kind()
	var c: Vector2 = box.get_center()
	var u: float = minf(box.size.x, box.size.y)
	if fk == 3 or fk == 4:
		draw_line(Vector2(c.x, box.end.y - 6), Vector2(c.x, c.y + u * 0.30), green, 3.0, true)
		_cone(Vector2(c.x, c.y + u * 0.30), u * 0.5, col, 1.0, 50)
		return
	if _discreet_flowers():
		# Chatons pendants : une chaîne de petites écailles le long d'un axe courbe.
		for k: int in 2:
			var top: Vector2 = Vector2(box.position.x + box.size.x * (0.35 + 0.3 * k), box.position.y + 10)
			draw_line(top - Vector2(0, 6), top, green, 2.0, true)
			var n: int = 11
			for i: int in n:
				var t: float = float(i) / float(n - 1)
				var pt: Vector2 = top + Vector2(sin(t * 1.6) * u * 0.10 * (1.0 if k == 0 else -1.0), t * box.size.y * 0.78)
				var rr: float = u * 0.055 * (1.0 - 0.35 * t)
				draw_circle(pt, rr, Color(paint(col).darkened(0.1 * float(i % 2)), 1.0))
				draw_arc(pt, rr, 0.0, TAU, 12, Color(INK, 0.35), 0.8, true)
		return
	var inf: String = String(_floral.get("inflorescence", "solitary"))
	var spots: Array = []   # [position, rayon]
	match inf:
		"solitary":
			draw_line(Vector2(c.x - u * 0.1, box.end.y - 4), c + Vector2(0, u * 0.1), green, 3.0, true)
			spots.append([c - Vector2(0, u * 0.05), u * 0.40])
		"corymb", "cluster":
			# Bouquet : pédoncules arqués depuis un même point, deux fleurs de face, deux de trois quarts, des boutons.
			var spur: Vector2 = Vector2(c.x - u * 0.05, box.end.y - 6)
			var plan: Array = [[-0.32, -0.10, 1.0, false], [0.30, -0.22, 0.55, false], [0.02, -0.34, 0.85, false],
				[-0.08, 0.06, 0.5, false], [0.40, 0.02, 0.0, true], [-0.42, -0.30, 0.0, true]]
			if inf == "corymb":
				plan.append([0.18, 0.10, 0.7, false])
			for i: int in plan.size():
				var q: Array = plan[i]
				var pos: Vector2 = c + Vector2(float(q[0]) * box.size.x * 0.9, float(q[1]) * box.size.y * 1.1)
				var mid: Vector2 = spur.lerp(pos, 0.5) + Vector2(float(q[0]) * u * 0.25, u * 0.05)
				var curve: PackedVector2Array = PackedVector2Array()
				for k: int in 9:
					var t: float = float(k) / 8.0
					curve.append(spur.lerp(mid, t).lerp(mid.lerp(pos, t), t))
				draw_polyline(curve, green, 1.6, true)
				if bool(q[3]):
					spots.append([pos, u * 0.11, -1.0])
				else:
					spots.append([pos, u * 0.27, float(q[2])])
			# Deux feuilles de la rosette autour du point d'attache.
			for side: float in [-1.0, 1.0]:
				var tip: Vector2 = spur + Vector2(side * u * 0.42, -u * 0.12)
				var lf: PackedVector2Array = PackedVector2Array()
				for k: int in 13:
					var t: float = float(k) / 12.0 * PI
					var along: Vector2 = spur.lerp(tip, (1.0 - cos(t)) * 0.5)
					lf.append(along + (tip - spur).normalized().orthogonal() * sin(t) * u * 0.07 * side)
				for k: int in 12:
					var t: float = float(12 - k) / 12.0 * PI
					var along: Vector2 = spur.lerp(tip, (1.0 - cos(t)) * 0.5)
					lf.append(along - (tip - spur).normalized().orthogonal() * sin(t) * u * 0.07 * side)
				_daub(lf, Color(0.30, 0.45, 0.20), 61 + int(side), 0.7)
				draw_line(spur, tip, Color(INK, 0.3), 0.8, true)
		_:
			# Grappe, panicule, épi, étages : un axe, les fleurs plus petites vers la pointe.
			var base: Vector2 = Vector2(c.x - u * 0.15, box.end.y - 4)
			var tip: Vector2 = Vector2(c.x + u * 0.12, box.position.y + 6)
			draw_line(base, tip, green, 2.6, true)
			var nn2: int = 8
			for i: int in nn2:
				var t2: float = 0.12 + 0.85 * float(i) / float(nn2 - 1)
				var on: Vector2 = base.lerp(tip, t2)
				var side: float = 1.0 if i % 2 == 0 else -1.0
				var stalk: float = 0.0 if inf == "spike" or inf == "verticillaster" else u * 0.10 * (1.0 - t2 * 0.6)
				var pos2: Vector2 = on + Vector2(side * (stalk + u * 0.06), 0)
				if stalk > 0.0:
					draw_line(on, pos2, green, 1.2, true)
				spots.append([pos2, u * 0.13 * (1.0 - 0.45 * t2)])
	var zyg: bool = String(_floral.get("symmetry", "")) == "zygomorphic"
	# Les boutons et les fleurs de trois quarts d'abord, les fleurs de face par-dessus.
	spots.sort_custom(func(a: Array, b: Array) -> bool: return (float(a[2]) if a.size() > 2 else 1.0) < (float(b[2]) if b.size() > 2 else 1.0))
	for k2: int in spots.size():
		var sp: Array = spots[k2]
		var tilt: float = float(sp[2]) if sp.size() > 2 else 1.0
		if zyg:
			_lipped(sp[0], sp[1], col)
		elif tilt < 0.0:
			_bud(sp[0], sp[1], col, 0.3 * (_h(float(k2) * 3.7) - 0.5))
		else:
			_corolla(sp[0], sp[1], 0.6 * _h(float(k2) * 5.1), col, 50 + k2, tilt)


## Corolle régulière : `petal_count` pétales (5 si le moteur n'en donne pas), largeur, échancrure et coupe du moteur,
## vue de face (`tilt` 1) ou de trois quarts (`tilt` < 1, la fleur s'aplatit et laisse voir ses sépales). Chaque
## pétale est peint du fond au bord (base plus soutenue, nervures, bord à l'encre) ; au centre le réceptacle, les
## styles, et la couronne d'étamines (filets et anthères) selon `stamen_display`.
func _corolla(c: Vector2, r: float, rot: float, col: Color, seed_i: int, tilt: float = 1.0) -> void:
	var n: int = int(_floral.get("petal_count", 5))
	if n < 3:
		n = 5
	var wr: float = clampf(float(_floral.get("petal_width_ratio", 0.6)), 0.25, 1.2)
	var notch: float = clampf(float(_floral.get("petal_notch", 0.0)), 0.0, 1.0)
	var cup: float = clampf(float(_floral.get("petal_cup", 0.0)), 0.0, 1.0)
	var rr: float = r * (1.0 - 0.3 * cup)
	var ty: float = clampf(tilt, 0.35, 1.0)
	var flat: Callable = func(v: Vector2) -> Vector2: return c + Vector2(v.x, v.y * ty)
	var sec: Color = _floral.get("flower_color_secondary", col)
	var base_tint: Color = col.lerp(sec, 0.5).darkened(0.12) if sec != col else col.darkened(0.10).lerp(Color(0.85, 0.80, 0.45), 0.25)
	# Sépales entre les pétales, visibles surtout de trois quarts.
	var calyx: Color = paint(_floral.get("calyx_color", Color(0.35, 0.45, 0.22)))
	for i: int in 5:
		var a: float = rot + TAU * (float(i) + 0.5) / 5.0
		var tri: PackedVector2Array = PackedVector2Array([flat.call(Vector2.from_angle(a + 0.25) * rr * 0.12), flat.call(Vector2.from_angle(a) * rr * (0.55 + 0.25 * (1.0 - ty))), flat.call(Vector2.from_angle(a - 0.25) * rr * 0.12)])
		draw_colored_polygon(tri, calyx)
	# Pétales, du fond vers l'avant (de trois quarts, ceux du haut passent derrière).
	var order: Array = []
	for i: int in n:
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool: return sin(rot + TAU * float(a) / float(n) - PI * 0.5) < sin(rot + TAU * float(b) / float(n) - PI * 0.5))
	for i: int in order:
		var ang: float = rot + TAU * float(i) / float(n) - PI * 0.5
		var pts: PackedVector2Array = PackedVector2Array()
		for s2: int in 21:
			var uu: float = float(s2) / 20.0 * PI
			var half: float = sin(uu) * rr * 0.5 * wr * (1.0 - 0.2 * cos(uu))
			var ly: float = (1.0 - cos(uu)) * 0.5 * rr
			if notch > 0.05 and s2 > 8 and s2 < 12:
				ly -= rr * 0.18 * notch * (1.0 - absf(float(s2) - 10.0) / 2.0)
			# Bord légèrement ondulé.
			ly += rr * 0.015 * sin(float(s2) * 2.3 + float(seed_i + i))
			pts.append(flat.call(Vector2(half, ly).rotated(ang)))
		_daub(pts, col.lerp(PAPER, 0.04), seed_i * 7 + i, 0.0)
		# Base du pétale plus soutenue, en fondu.
		for layer: int in 3:
			var k: float = 0.55 - 0.15 * float(layer)
			var inner: PackedVector2Array = PackedVector2Array()
			for s3: int in 13:
				var uu2: float = float(s3) / 12.0 * PI
				inner.append(flat.call(Vector2(sin(uu2) * rr * 0.5 * wr * k * 0.9, (1.0 - cos(uu2)) * 0.5 * rr * k).rotated(ang)))
			draw_colored_polygon(inner, Color(paint(base_tint), 0.22))
		# Nervures.
		for v: int in 5:
			var f: float = (float(v) - 2.0) / 2.0
			var tip: Vector2 = flat.call(Vector2(f * rr * 0.22 * wr, rr * (0.78 - 0.12 * absf(f))).rotated(ang))
			var mid: Vector2 = flat.call(Vector2(f * rr * 0.12 * wr, rr * 0.40).rotated(ang))
			draw_polyline(PackedVector2Array([flat.call(Vector2(0, rr * 0.08).rotated(ang)), mid, tip]), Color(col.darkened(0.25), 0.22), 0.7, true)
		var closed: PackedVector2Array = pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, Color(INK, 0.45), 0.8, true)
	# Réceptacle, styles, étamines.
	var heart: Color = _floral.get("flower_color_secondary", Color(0.80, 0.78, 0.40))
	draw_colored_polygon(_oval(c, rr * 0.16, rr * 0.16 * ty), paint(heart.lerp(Color(0.62, 0.68, 0.30), 0.5)))
	var st: float = clampf(float(_floral.get("stamen_display", 0.3)), 0.0, 1.0)
	if st <= 0.0 and bool(_floral.get("showy_corolla", false)):
		st = 0.6
	var ns: int = roundi(8.0 + 14.0 * st)
	for i: int in ns:
		var a: float = TAU * float(i) / float(ns) + rot
		var len_: float = rr * (0.24 + 0.16 * st) * (0.85 + 0.3 * _h(float(i) * 1.7 + float(seed_i)))
		var e: Vector2 = flat.call(Vector2.from_angle(a) * len_) - Vector2(0, rr * 0.06 * (1.0 - ty))
		draw_line(flat.call(Vector2.from_angle(a) * rr * 0.10), e, Color(0.92, 0.90, 0.80, 0.9), 0.9, true)
		draw_circle(e, maxf(1.2, rr * 0.04), paint(Color(0.90, 0.72, 0.22)))
		draw_arc(e, maxf(1.2, rr * 0.04), 0.0, TAU, 8, Color(INK, 0.35), 0.6, true)
	for k: int in 5:  # styles
		var a2: float = TAU * float(k) / 5.0 + rot
		draw_line(c, flat.call(Vector2.from_angle(a2) * rr * 0.07) - Vector2(0, rr * 0.05), paint(Color(0.70, 0.74, 0.42)), 1.2, true)


## Bouton fermé : pétales serrés en goutte, teinte plus soutenue (couleur secondaire si le moteur en donne une),
## dans son calice.
func _bud(c: Vector2, r: float, col: Color, lean: float) -> void:
	var sec: Color = _floral.get("flower_color_secondary", col)
	var bud_col: Color = (sec if sec != col else col).darkened(0.10)
	var pts: PackedVector2Array = PackedVector2Array()
	for k: int in 20:
		var t: float = TAU * float(k) / 20.0
		var w: float = r * 0.55 * (0.75 + 0.25 * sin(t))
		pts.append(c + Vector2(cos(t) * w, sin(t) * r * 0.75 - r * 0.2 * (1.0 - sin(t))).rotated(lean))
	_daub(pts, bud_col, 41, 0.8)
	draw_line(c + Vector2(0, -r * 0.7).rotated(lean), c + Vector2(0, r * 0.3).rotated(lean), Color(bud_col.darkened(0.3), 0.4), 0.8, true)
	var calyx: Color = paint(_floral.get("calyx_color", Color(0.35, 0.45, 0.22)))
	for k: int in 3:
		var a: float = PI * 0.5 + (float(k) - 1.0) * 0.6 + lean
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, r * 0.45).rotated(lean), c + Vector2.from_angle(a + 0.3) * r * 0.2, c + Vector2.from_angle(a - PI) * r * 0.55 + Vector2(0, r * 0.2)]), calyx)


## Fleur à deux lèvres (zygomorphe) vue de profil : lèvre supérieure en casque, lèvre inférieure lobée.
func _lipped(c: Vector2, r: float, col: Color) -> void:
	var lip: float = clampf(float(_floral.get("lip_ratio", 1.0)), 0.4, 2.0)
	var tube: PackedVector2Array = PackedVector2Array([c + Vector2(-r * 0.6, r * 0.1), c + Vector2(0, -r * 0.08), c + Vector2(0, r * 0.18), c + Vector2(-r * 0.6, r * 0.22)])
	_daub(tube, col.darkened(0.1), 71, 0.6)
	var up: PackedVector2Array = PackedVector2Array()
	for i: int in 12:
		var a: float = PI + PI * float(i) / 11.0
		up.append(c + Vector2(cos(a) * r * 0.45 + r * 0.25, sin(a) * r * 0.55 * lip))
	_daub(up, col, 72, 0.7)
	var low: PackedVector2Array = PackedVector2Array()
	var lobes: int = maxi(int(_floral.get("lower_lip_lobes", 3)), 1)
	for i: int in 16:
		var t: float = float(i) / 15.0
		var wob: float = 1.0 + 0.15 * sin(t * PI * float(lobes))
		low.append(c + Vector2(r * (0.05 + 0.6 * t), r * (0.15 + 0.35 * sin(t * PI) * wob)))
	_daub(low, col.lightened(0.08), 73, 0.7)


## Le fruit mûr d'après le moteur : forme selon `fruit_kind`, allongement, sépales, pendant ou dressé, couleur mûre.
func _draw_fruit(box: Rect2, with_scale: bool = false) -> void:
	_fruit_scale = with_scale
	var kind: int = sim.get_fruit_kind()
	var col: Color = _floral.get("fruit_color_ripe", sim.get_fruit_color())
	col.a = 1.0
	var c: Vector2 = box.get_center() + Vector2(0, box.size.y * 0.06)
	var u: float = minf(box.size.x, box.size.y)
	var elong: float = clampf(float(_floral.get("fruit_elongation", 1.0)), 0.5, 3.0)
	var stalk_col: Color = paint(Color(0.38, 0.30, 0.18))
	match kind:
		1:  # noix (gland, noisette, châtaigne) : ovoïde et sa cupule
			var r: float = u * 0.26
			_daub(_oval(c - Vector2(0, r * 0.2), r * 0.8, r * 0.8 * elong * 1.15), col, 81, 1.0)
			var cup: PackedVector2Array = PackedVector2Array()
			for i: int in 17:
				var a: float = float(i) / 16.0 * PI
				cup.append(c + Vector2(-cos(a) * r * 0.95, r * 0.35 + sin(a) * r * 0.55))
			_daub(cup, col.darkened(0.35).lerp(Color(0.45, 0.38, 0.22), 0.4), 82, 1.0)
			for i: int in 6:
				var y: float = c.y + r * (0.45 + 0.08 * i)
				draw_line(Vector2(c.x - r * 0.8, y), Vector2(c.x + r * 0.8, y), Color(INK, 0.25), 0.8, true)
			draw_line(c + Vector2(0, r * 0.9), c + Vector2(0, r * 1.3), stalk_col, 3.0, true)
		2:  # samare : la graine et son aile
			var seedp: Vector2 = c + Vector2(-u * 0.22, u * 0.12)
			var wing: PackedVector2Array = PackedVector2Array([seedp, seedp + Vector2(u * 0.18, -u * 0.30), seedp + Vector2(u * 0.48, -u * 0.32), seedp + Vector2(u * 0.50, -u * 0.20), seedp + Vector2(u * 0.10, u * 0.06)])
			_daub(wing, col.lerp(PAPER, 0.25), 83, 0.9)
			for i: int in 5:
				draw_line(seedp, seedp + Vector2(u * (0.20 + 0.07 * i), -u * (0.30 - 0.02 * i)), Color(INK, 0.25), 0.8, true)
			_daub(_oval(seedp, u * 0.09, u * 0.07), col.darkened(0.25), 84, 1.0)
		3, 4:  # cône mûr, pendant ou dressé
			var dir: float = 1.0 if kind == 3 else -1.0
			draw_line(c - Vector2(0, dir * u * 0.40), c - Vector2(0, dir * u * 0.30), stalk_col, 3.0, true)
			var cone_c: Vector2 = c + Vector2(0, dir * u * 0.05)
			var rx: float = u * 0.15
			var ry: float = u * 0.15 * clampf(elong * 1.8, 1.4, 3.2)
			ry = minf(ry, u * 0.40)
			_daub(_oval(cone_c, rx, ry), col, 85, 1.0)
			var rows: int = 9
			for i: int in rows:
				var y: float = cone_c.y - ry + (float(i) + 0.5) * 2.0 * ry / float(rows)
				var half: float = rx * sqrt(maxf(0.0, 1.0 - pow((y - cone_c.y) / ry, 2.0)))
				draw_line(Vector2(cone_c.x - half, y), Vector2(cone_c.x, y + dir * ry * 0.10), Color(INK, 0.45), 0.9, true)
				draw_line(Vector2(cone_c.x + half, y), Vector2(cone_c.x, y + dir * ry * 0.10), Color(INK, 0.45), 0.9, true)
		5:  # arille : coupe charnue ouverte sur une graine sombre
			var r5: float = u * 0.20
			_daub(_oval(c, r5, r5 * 1.1), col, 86, 1.0)
			_daub(_oval(c - Vector2(0, r5 * 0.25), r5 * 0.45, r5 * 0.55), Color(0.18, 0.14, 0.10), 87, 0.8)
			draw_line(c - Vector2(0, r5 * 1.1), c - Vector2(0, r5 * 1.6), stalk_col, 2.5, true)
		7:  # akènes / nucules : le calice qui les garde, et les graines
			var cal: PackedVector2Array = PackedVector2Array([c + Vector2(-u * 0.16, -u * 0.20), c + Vector2(u * 0.16, -u * 0.20), c + Vector2(u * 0.08, u * 0.22), c + Vector2(-u * 0.08, u * 0.22)])
			_daub(cal, paint(_floral.get("calyx_color", Color(0.40, 0.46, 0.26))), 88, 0.9)
			for i: int in 4:
				_daub(_oval(c + Vector2((float(i) - 1.5) * u * 0.07, -u * 0.24), u * 0.04, u * 0.05), col.darkened(0.3), 89 + i, 0.6)
		_:  # charnu (0) et cynorrhodon (6) : le fruit entier, et sa coupe si le moteur sait ce qu'elle montre
			_draw_fleshy(box, kind, col)
	if float(_floral.get("fruit_display", 1.0)) <= 0.0 and kind != 3 and kind != 4:
		draw_rect(box, Color(PAPER, 0.35))  # fruits peu visibles sur l'arbre : dessinés pâles


var _fruit_scale: bool = false


## Fruit charnu, à la manière des planches de pomologie : le fruit entier, pédoncule en haut, peint en volume (fond
## de la couleur du fruit vert, joue et stries de la couleur mûre si `fruit_blush`, ombre propre, reflet, lenticelles
## et œil du calice pour un fruit à pépins, sillon pour un fruit à noyau) ; à côté (ou dessous dans une case haute),
## sa coupe : loges en étoile et pépins, noyau dans la chair, ou graines dans la pulpe. Les petits fruits vont par deux
## ou trois. Forme (hauteur sur diamètre, col de poire), couleurs et coupe viennent du génome.
func _draw_fleshy(box: Rect2, kind: int, ripe_in: Color) -> void:
	var ripe: Color = paint(ripe_in)
	var blush: float = clampf(float(_floral.get("fruit_blush", 0.0)), 0.0, 1.0)
	# Le fond d'un fruit mûr à joue colorée : le vert du fruit jeune, jauni.
	var ground: Color = paint((_floral.get("fruit_color_unripe", ripe_in) as Color).lerp(Color(0.88, 0.80, 0.36), 0.5))
	ground.a = 1.0
	var core: String = String(_floral.get("fruit_core", ""))
	var size_cm: float = maxf(float(_floral.get("fruit_size_cm", 3.0)), 0.3)
	var hr: float = float(_floral.get("fruit_height_ratio", 0.0))
	if hr <= 0.0:
		hr = clampf(float(_floral.get("fruit_elongation", 1.0)), 0.6, 2.4)
	var neck: float = clampf(float(_floral.get("fruit_neck", 0.0)), 0.0, 1.0)
	var section: bool = kind == 0 and core != ""
	var tall: bool = box.size.y > box.size.x * 1.1
	var whole: Rect2 = box
	var cut: Rect2 = Rect2()
	if section:
		if tall:
			whole = Rect2(box.position, Vector2(box.size.x, box.size.y * 0.58))
			cut = Rect2(box.position + Vector2(0, box.size.y * 0.58), Vector2(box.size.x, box.size.y * 0.42))
		else:
			whole = Rect2(box.position, Vector2(box.size.x * 0.58, box.size.y))
			cut = Rect2(box.position + Vector2(box.size.x * 0.58, 0), Vector2(box.size.x * 0.42, box.size.y))
	var n: int = 1 if size_cm >= 2.5 else (3 if core == "seeds" else 2)
	# Rayon : le fruit et son pédoncule (0,6 r au-dessus) tiennent dans la case.
	var r: float = minf(whole.size.x / (2.1 * float(n) - 0.3 * float(n - 1)), whole.size.y / (2.0 * hr + 0.75)) * 0.92
	var top_y: float = whole.get_center().y - (2.0 * hr * r + 0.6 * r) * 0.5 + 0.6 * r
	for i: int in n:
		var off: float = (float(i) - float(n - 1) * 0.5) * r * 1.85
		var cy: float = top_y + hr * r + (0.10 * r if i % 2 == 1 else 0.0)
		_fruit_body(Vector2(whole.get_center().x + off, cy), r, hr, neck, kind, core, ground, ripe, blush, 90 + i)
	if n > 1:  # les pédoncules rejoignent un même point
		var knot: Vector2 = Vector2(whole.get_center().x, top_y - 0.55 * r)
		for i: int in n:
			var off2: float = (float(i) - float(n - 1) * 0.5) * r * 1.85
			var st: Vector2 = Vector2(whole.get_center().x + off2, top_y + (0.10 * r if i % 2 == 1 else 0.0) + _dip(core) * hr * r)
			draw_polyline(PackedVector2Array([st, st.lerp(knot, 0.5) + Vector2(0, -r * 0.12), knot]), paint(Color(0.40, 0.33, 0.18)), maxf(1.6, r * 0.07), true)
	if section:
		var rc: float = minf(cut.size.x * 0.46, cut.size.y / (2.0 * hr + 0.2) * 0.95)
		if n > 1:
			rc = minf(rc, r * 1.35)
		_fruit_section(cut.get_center(), rc, hr, neck, core, ground, ripe, blush)
	if _fruit_scale:
		_scale_bar(Vector2(box.position.x + 4, box.end.y + 2), 2.0 * r / size_cm)


## Creux du pédoncule (en part de la demi-hauteur) : marqué sur un fruit à pépins, léger sur un fruit à noyau.
func _dip(core: String) -> float:
	return 0.16 if core == "pips" else (0.06 if core == "stone" else 0.0)


## Contour du fruit, pédoncule en haut : ovale de hauteur `hr`, col de poire, creux du pédoncule, cuvette de l'œil.
func _fruit_outline(c: Vector2, r: float, hr: float, neck: float, core: String) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var dip: float = _dip(core)
	var eye: float = 0.06 if core == "pips" else 0.0
	for k: int in 64:
		var a: float = TAU * float(k) / 64.0
		var x: float = sin(a)
		var y: float = -cos(a)
		if y < 0.0:  # moitié du pédoncule : le col
			x *= 1.0 - neck * 0.55 * pow(-y, 1.4)
		else:
			x *= 1.0 + neck * 0.10 * y
		if absf(x) < 0.32:
			var w: float = 1.0 - pow(x / 0.32, 2.0)
			y += (dip * w) if y < 0.0 else (-eye * w)
		pts.append(c + Vector2(x * r, y * r * hr))
	return pts


func _fruit_body(c: Vector2, r: float, hr: float, neck: float, kind: int, core: String, ground: Color, ripe: Color, blush: float, seed_i: int) -> void:
	var shape: PackedVector2Array = _fruit_outline(c, r, hr, neck, core)
	var rg: RandomNumberGenerator = RandomNumberGenerator.new()
	rg.seed = seed_i
	var top: Vector2 = c + Vector2(0, -r * hr * (1.0 - _dip(core)))
	# Pédoncule, posé dans son creux.
	var stalk: Color = paint(Color(0.40, 0.31, 0.17))
	draw_polyline(PackedVector2Array([top + Vector2(0, r * 0.05), top + Vector2(r * 0.04, -r * 0.30), top + Vector2(r * 0.14, -r * 0.58)]), stalk, maxf(1.6, r * 0.075), true)
	# Fond, puis joue colorée côté lumière, et ses stries le long des méridiens.
	draw_colored_polygon(shape, ground if blush > 0.0 else ripe)
	if blush > 0.0:
		var bc: Vector2 = c + LIGHT * r * 0.35
		var br: float = r * (0.45 + blush * 0.85)
		for layer: int in 6:  # joue fondue : des ovales de plus en plus petits, de plus en plus couvrants
			var k: float = 1.25 - 0.13 * float(layer)
			var disc: PackedVector2Array = _oval(bc, br * k, br * k * hr)
			for poly: PackedVector2Array in Geometry2D.intersect_polygons(shape, disc):
				if _valid(poly):
					draw_colored_polygon(poly, Color(ripe.lerp(ground, 0.25 - 0.04 * float(layer)), 0.30))
		for i: int in 22:
			var phi: float = rg.randf_range(-1.35, 1.35)
			var line: PackedVector2Array = PackedVector2Array()
			for k: int in 13:
				var t: float = -0.92 + 1.84 * float(k) / 12.0
				var hw: float = sqrt(maxf(0.0, 1.0 - t * t))
				var p: Vector2 = c + Vector2(sin(phi) * hw * r * (1.0 - neck * 0.55 * pow(maxf(-t, 0.0), 1.4)), t * r * hr)
				if p.distance_to(bc) < br * rg.randf_range(0.8, 1.2):
					line.append(p)
				elif line.size() > 1:
					break
			if line.size() > 1:
				draw_polyline(line, Color(ripe.darkened(rg.randf_range(0.05, 0.25)), rg.randf_range(0.25, 0.5)), maxf(1.0, r * rg.randf_range(0.02, 0.045)), true)
	# Ombre propre côté opposé à la lumière, en deux passes.
	for pass_: Array in [[0.42, 0.30, 0.40], [0.20, 0.45, 0.30]]:
		var moved: PackedVector2Array = PackedVector2Array()
		for p: Vector2 in shape:
			moved.append(p + LIGHT * r * float(pass_[0]))
		for poly: PackedVector2Array in Geometry2D.clip_polygons(shape, moved):
			if _valid(poly):
				draw_colored_polygon(poly, Color(0.16, 0.07, 0.04, float(pass_[1]) * float(pass_[2]) * 2.0))
	# Lenticelles d'un fruit à pépins : petits points clairs.
	if core == "pips":
		var inner: PackedVector2Array = _fruit_outline(c, r * 0.86, hr, neck, core)
		for i: int in 46:
			var q: Vector2 = c + Vector2(rg.randf_range(-r, r), rg.randf_range(-r * hr, r * hr))
			if Geometry2D.is_point_in_polygon(q, inner):
				draw_circle(q, maxf(0.7, r * 0.018), Color(ground.lightened(0.45), 0.75))
	# Sillon d'un fruit à noyau.
	if core == "stone":
		var groove: PackedVector2Array = PackedVector2Array()
		for k: int in 11:
			var t2: float = -0.85 + 1.7 * float(k) / 10.0
			groove.append(c + Vector2(r * 0.30 * sqrt(maxf(0.0, 1.0 - t2 * t2)) + r * 0.05, t2 * r * hr))
		draw_polyline(groove, Color(ripe.darkened(0.45), 0.45), maxf(1.0, r * 0.03), true)
	# Reflet de la lumière, et contour à l'encre.
	var hl: Vector2 = c + Vector2(LIGHT.x * r * 0.42, LIGHT.y * r * hr * 0.42)
	draw_colored_polygon(_oval(hl, r * 0.17, r * 0.11), Color(1, 1, 1, 0.28))
	draw_circle(hl + Vector2(-r * 0.03, -r * 0.02), r * 0.05, Color(1, 1, 1, 0.55))
	var closed: PackedVector2Array = shape.duplicate()
	closed.append(shape[0])
	draw_polyline(closed, Color(INK, 0.55), maxf(1.0, r * 0.02), true)
	# Œil du calice d'un fruit à pépins (sépales séchés au fond de la cuvette) ; sépales d'un cynorrhodon.
	var bottom: Vector2 = c + Vector2(0, r * hr * (1.0 - (0.06 if core == "pips" else 0.0)))
	if core == "pips":
		for s3: int in 5:
			var a3: float = -PI * 0.5 + (float(s3) - 2.0) * 0.38
			draw_line(bottom, bottom + Vector2(cos(a3), sin(a3)) * r * 0.10, Color(0.30, 0.22, 0.12, 0.85), maxf(1.0, r * 0.03), true)
	if kind == 6 or float(_floral.get("sepals_on_fruit", 0.0)) > 0.3:
		for s4: int in 5:
			var a4: float = PI * 0.5 + (float(s4) - 2.0) * 0.45
			draw_line(bottom, bottom + Vector2(cos(a4), sin(a4)) * r * 0.5, paint(Color(0.30, 0.34, 0.18)), maxf(1.5, r * 0.06), true)


## La coupe : à pépins, coupe en travers (cinq loges en étoile, un pépin dans chacune, faisceaux en cercle) ; à noyau,
## coupe en long (le noyau dans la chair) ; baie, coupe en travers (graines dans la pulpe).
func _fruit_section(c: Vector2, r: float, hr: float, neck: float, core: String, ground: Color, ripe: Color, blush: float) -> void:
	var flesh: Color = paint(_floral.get("fruit_flesh_color", Color(0.95, 0.90, 0.70)))
	flesh.a = 1.0
	var skin: Color = ripe if blush <= 0.0 else ripe.lerp(ground, 0.35)
	var ink: Color = Color(INK, 0.5)
	match core:
		"stone":
			var outer: PackedVector2Array = _fruit_outline(c, r, hr, neck, core)
			draw_colored_polygon(outer, skin)
			draw_colored_polygon(_fruit_outline(c, r * 0.93, hr, neck, core), flesh)
			var stone_c: Vector2 = c + Vector2(0, r * hr * 0.05)
			var stone: PackedVector2Array = _oval(stone_c, r * 0.36, r * hr * 0.50)
			draw_colored_polygon(stone, paint(Color(0.78, 0.66, 0.48)))
			draw_colored_polygon(_oval(stone_c + Vector2(-r * 0.08, -r * 0.10), r * 0.12, r * hr * 0.20), Color(1, 1, 1, 0.18))
			var cs: PackedVector2Array = stone.duplicate()
			cs.append(stone[0])
			draw_polyline(cs, ink, 1.2, true)
			draw_line(stone_c + Vector2(0, -r * hr * 0.50), stone_c + Vector2(0, r * hr * 0.50), Color(INK, 0.3), 1.0, true)
			var co: PackedVector2Array = outer.duplicate()
			co.append(outer[0])
			draw_polyline(co, ink, 1.2, true)
		_:
			var ry: float = r * (0.96 if core == "pips" else 1.0)
			var disc: PackedVector2Array = _oval(c, r, ry)
			draw_colored_polygon(disc, skin)
			var fl: PackedVector2Array = _oval(c, r * 0.94, ry * 0.94)
			draw_colored_polygon(fl, flesh)
			draw_colored_polygon(_oval(c + Vector2(r * 0.15, r * 0.18), r * 0.70, ry * 0.70), Color(flesh.darkened(0.06), 0.5))
			if core == "pips":
				for k: int in 10:  # faisceaux libéro-ligneux
					var a: float = TAU * float(k) / 10.0 + 0.31
					draw_circle(c + Vector2.from_angle(a) * r * 0.56, maxf(0.8, r * 0.022), Color(INK, 0.30))
				var star: PackedVector2Array = PackedVector2Array()
				for k: int in 10:
					var a2: float = -PI * 0.5 + TAU * float(k) / 10.0
					star.append(c + Vector2.from_angle(a2) * r * (0.46 if k % 2 == 0 else 0.15))
				draw_colored_polygon(star, flesh.darkened(0.10))
				var cl: PackedVector2Array = star.duplicate()
				cl.append(star[0])
				draw_polyline(cl, Color(INK, 0.40), maxf(1.0, r * 0.02), true)
				for k: int in 5:
					var a3: float = -PI * 0.5 + TAU * float(k) / 5.0
					var pc: Vector2 = c + Vector2.from_angle(a3) * r * 0.29
					var pip: PackedVector2Array = PackedVector2Array()
					for j: int in 16:  # pépin en goutte, pointe vers le centre
						var t: float = TAU * float(j) / 16.0
						var w: float = r * 0.075 * (0.6 + 0.4 * cos(t))
						pip.append(pc + Vector2(cos(t) * r * 0.14, sin(t) * w).rotated(a3))
					draw_colored_polygon(pip, paint(Color(0.32, 0.18, 0.09)))
					draw_circle(pc + Vector2.from_angle(a3) * r * 0.03 + Vector2(-r * 0.01, -r * 0.015), maxf(0.6, r * 0.015), Color(1, 1, 1, 0.35))
			else:
				var rg: RandomNumberGenerator = RandomNumberGenerator.new()
				rg.seed = 97
				for k: int in 9:
					var a4: float = TAU * float(k) / 9.0 + rg.randf_range(-0.2, 0.2)
					var sc: Vector2 = c + Vector2.from_angle(a4) * r * rg.randf_range(0.30, 0.55)
					var sd: PackedVector2Array = _oval(Vector2.ZERO, r * 0.075, r * 0.045)
					var placed: PackedVector2Array = PackedVector2Array()
					for q: Vector2 in sd:
						placed.append(sc + q.rotated(a4))
					draw_colored_polygon(placed, paint(Color(0.66, 0.54, 0.32)))
			var cd: PackedVector2Array = disc.duplicate()
			cd.append(disc[0])
			draw_polyline(cd, ink, 1.2, true)


func _oval(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for k: int in 32:
		var a: float = TAU * float(k) / 32.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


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


func _draw_port_ground(box: Rect2) -> void:
	var gy: float = box.end.y - 4.0
	var rg: RandomNumberGenerator = RandomNumberGenerator.new()
	rg.seed = 21
	for i: int in 26:
		var x: float = rg.randf_range(box.position.x + 30, box.end.x - 30)
		var w: float = rg.randf_range(30, 90)
		draw_line(Vector2(x - w * 0.5, gy + rg.randf_range(-3, 5)), Vector2(x + w * 0.5, gy + rg.randf_range(-3, 5)),
			Color(paint(Color(0.48, 0.42, 0.26)).lerp(PAPER, rg.randf_range(0.1, 0.5)), 0.55), rg.randf_range(3, 7), true)
	if port_texture == null:
		var f: Font = _font(true)
		_text_mode()
		var s: String = "…"
		draw_string(f, _o + Vector2(box.get_center().x - 6, box.get_center().y) * _s, s, HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(8, roundi(30 * _s)), Color(INK, 0.5))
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
	draw_rect(b, Color(PAPER.lightened(0.10), 0.92))
	draw_rect(b, Color(INK, 0.55), false, 1.2)
	draw_rect(b.grow(-5), Color(INK, 0.30), false, 0.7)
	var y: float = b.position.y + 50
	draw_line(Vector2(b.position.x + 40, y), Vector2(b.end.x - 40, y), Color(INK, 0.35), 0.8, true)


func _draw_title_rule() -> void:
	var y: float = 716.0
	var cx: float = TITLE_X
	draw_line(Vector2(cx - 220, y), Vector2(cx - 18, y), Color(INK, 0.6), 1.0, true)
	draw_line(Vector2(cx + 18, y), Vector2(cx + 220, y), Color(INK, 0.6), 1.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(cx, y - 6), Vector2(cx + 6, y), Vector2(cx, y + 6), Vector2(cx - 6, y)]), Color(INK, 0.8))
