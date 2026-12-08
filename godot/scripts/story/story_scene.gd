class_name StoryScene
extends Control
## Lecteur de scène peinte (story.tscn) : fond (Game.load_art, repli en dégradé de la palette de la bible), arbre ou
## rondelle incrustés, points d'intérêt, dialogues à révélation, choix, voix du Lieu à l'encre, carnet, inventaire,
## cartons de chapitre, lecture de la rondelle (P4), livre d'heures (C5). La logique (conditions, effets, variables)
## est dans l'autoload Story : ce script ne fait que montrer et transmettre les clics.

## Palettes de repli des fonds (bible §5.1) : registre aérien et registre sombre.
const AERIEN: Array = [Color(0.86, 0.84, 0.74), Color(0.55, 0.62, 0.58), Color(0.36, 0.40, 0.30)]
const SOMBRE: Array = [Color(0.12, 0.13, 0.22), Color(0.20, 0.18, 0.20), Color(0.10, 0.08, 0.07)]
const NAMES: Dictionary = {"lise": "Lise", "armand": "Armand", "perrine1801": "Perrine", "perrine1827": "Perrine",
	"mathurin": "Mathurin", "yves": "Yves", "carnet": "Carnet de Lise", "narration": "", "lieu": "", "page": ""}

var scene_id: String = ""
var data: Dictionary = {}
var art_rect: Rect2 = Rect2()
var _bg: TextureRect
var _bg_fallback: Control
var _bg_debug: Label
var _insert: Control
var _rings: Array[RingView] = []
var pois: PoiLayer
var box: DialogueBox
var _lieu: RichTextLabel
var _lieu_panel: PanelContainer
var _ink: InkEffect
var _title: Label
var _progress: ProgressBar
var _carnet_btn: Button
var _carnet: PanelContainer
var _carnet_text: RichTextLabel
var _inv: HBoxContainer
var _book: PanelContainer
var _book_text: RichTextLabel
var _hint: Label

# Exécution d'un nœud.
var node_id: String = ""
var _queue: Array = []
var _view: Dictionary = {}
var _busy: bool = false
var _wait_l0: bool = false
var _carton_wait: bool = false
var _dark: ColorRect
var _zoom_t: float = 0.0
# Lecture de la rondelle (P4).
var reading: String = ""      # "", "poncer", "compter", "trouver", "coeur"
var _passes: int = 0
var _counted: int = 0


func _ready() -> void:
	if OS.get_environment("DENDRO_STORY_SELFTEST") == "1" and not has_meta("embedded"):
		var t: StorySelftest = StorySelftest.new()
		add_child(t)
		return
	theme = UiStyle.make_theme(18)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	open(Story.position.get("scene", "p1_nuit"), String(Story.position.get("noeud", "")))
	var shot: String = OS.get_environment("DENDRO_STORY_SHOT")
	if shot != "" and not has_meta("embedded"):
		_shoot(shot)


# ============================================================================================ construction

func open(id: String, start_node: String = "") -> void:
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()
	_rings.clear()
	scene_id = id
	data = Story.scene(id)
	Story.scene_ligne = "L0" if String(data.get("ligne", "L0")) == "L0" else Story.ligne_courante
	Story.position = {"scene": id, "noeud": start_node}
	_build_background()
	_build_insert()
	pois = PoiLayer.new()
	pois.poi_clicked.connect(_on_poi)
	add_child(pois)
	_build_title()
	_build_lieu()
	_build_book()
	box = DialogueBox.new()
	box.set_paper(String(data.get("boite", "texture_carnet")))
	box.advanced.connect(_next_line)
	box.chosen.connect(_on_choice)
	box.visible = false
	add_child(box)
	_build_top()
	_layout()
	resized.connect(_layout)
	if start_node != "":
		run_node(start_node)
	elif data.has("entree") and not Story.taken(id, "_entree"):
		Story.mark_taken(id, "_entree")
		run_node(String(data["entree"]))
	else:
		_idle()


func _build_background() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.04)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_bg_fallback = Control.new()
	_bg_fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_fallback.draw.connect(_draw_fallback)
	add_child(_bg_fallback)
	_bg = TextureRect.new()
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_bg_debug = UiStyle.serif_label("", 13, Color(1, 1, 1, 0.55), 400, true)
	_bg_debug.position = Vector2(12, 8)
	add_child(_bg_debug)
	set_fond(String(data.get("fond", "")))
	_dark = ColorRect.new()
	_dark.color = Color(0.02, 0.03, 0.08, float(data.get("assombrir", 0.0)))
	_dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dark)


func set_fond(art: String) -> void:
	var t: Texture2D = Game.load_art(art) if art != "" else null
	_bg.texture = t
	_bg_fallback.visible = t == null
	_bg_debug.visible = t == null and Story.art_debug
	_bg_debug.text = "[%s]" % art
	_bg_fallback.queue_redraw()


func _draw_fallback() -> void:
	var pal: Array = SOMBRE if String(data.get("registre", "aerien")) == "sombre" else AERIEN
	var r: Rect2 = art_rect
	var n: int = 24
	for i: int in n:
		var t: float = float(i) / float(n - 1)
		var c: Color = (pal[0] as Color).lerp(pal[1], clampf(t * 1.6, 0.0, 1.0)) if t < 0.62 else (pal[1] as Color).lerp(pal[2], (t - 0.62) / 0.38)
		_bg_fallback.draw_rect(Rect2(r.position.x, r.position.y + r.size.y * t, r.size.x, r.size.y / n + 1.0), c)
	# Ligne d'horizon et touches de couteau : une toile, pas un écran vide.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(scene_id)
	for i: int in 60:
		var p: Vector2 = r.position + Vector2(rng.randf(), rng.randf()) * r.size
		var col: Color = (pal[rng.randi_range(0, 2)] as Color).lightened(rng.randf_range(-0.1, 0.12))
		col.a = 0.35
		_bg_fallback.draw_rect(Rect2(p, Vector2(rng.randf_range(30, 140), rng.randf_range(4, 14))), col)


func _build_insert() -> void:
	var inc: Dictionary = data.get("incrustation", {})
	if inc.is_empty():
		return
	var src: String = String(inc.get("source", "arbre"))
	if src == "arbre":
		var path: String = _insert_file(inc)
		if path == "":
			return
		var ti: TreeInsert = TreeInsert.new()
		ti.configure(path, inc)
		_insert = ti
		add_child(ti)
	else:
		_insert = Control.new()
		_insert.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_insert)
		var lines: Array = ["L0"] if src == "rondelle" else ["L0", Story.ligne_courante]
		for l: String in lines:
			var rel: Dictionary = Story.releve(l)
			var w: Variant = rel.get("largeurs", [])
			if (w as Array).is_empty() if w is Array else (w as PackedFloat32Array).is_empty():
				continue
			var rv: RingView = RingView.new()
			rv.hide_info = true
			rv.pan_enabled = false
			rv.set_data(PackedFloat32Array(w), PackedFloat32Array(rel.get("stress", [])),
				PackedFloat32Array(rel.get("early", [])), PackedByteArray(rel.get("forced", [])))
			rv.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_insert.add_child(rv)
			_rings.append(rv)


## Le fichier .ron de la ligne lue au moment demandé (« post_2026 », « 1827 »…).
func _insert_file(inc: Dictionary) -> String:
	var l: String = Story.scene_ligne
	var f: Dictionary = Story.lignes.get(l, {}).get("fichiers", {})
	return String(f.get(String(inc.get("moment", "post_2026")), ""))


func _build_title() -> void:
	_title = UiStyle.serif_label("", 46, UiStyle.TITLE, 400, false)
	_title.add_theme_font_override("font", StoryFonts.body(400, false, 2))
	_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	_title.add_theme_constant_override("shadow_offset_y", 3)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.text = String(data.get("carton", ""))
	_title.visible = _title.text != ""
	add_child(_title)
	_progress = ProgressBar.new()
	_progress.show_percentage = false
	_progress.custom_minimum_size = Vector2(0, 4)
	_progress.visible = false
	add_child(_progress)


func _build_lieu() -> void:
	_lieu_panel = PanelContainer.new()
	var sb: StyleBoxFlat = UiStyle.box(Color(0.95, 0.90, 0.76, 0.80), Color(0, 0, 0, 0), 0, 24, 14)
	sb.set_corner_radius_all(40)
	sb.shadow_color = Color(0.95, 0.88, 0.70, 0.45)
	sb.shadow_size = 22
	_lieu_panel.add_theme_stylebox_override("panel", sb)
	_lieu_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_lieu_panel.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			_next_line())
	_lieu_panel.visible = false
	_lieu = RichTextLabel.new()
	_lieu.bbcode_enabled = true
	_lieu.fit_content = true
	_lieu.scroll_active = false
	_lieu.custom_minimum_size = Vector2(560, 0)
	_lieu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lieu.add_theme_font_override("normal_font", StoryFonts.body(400, true))
	_lieu.add_theme_font_size_override("normal_font_size", 26)
	_lieu.add_theme_color_override("default_color", Color(0.17, 0.10, 0.05))
	_ink = InkEffect.new()
	_ink.instant = OS.get_environment("DENDRO_STORY_INSTANT") == "1"
	_lieu.install_effect(_ink)
	_lieu_panel.add_child(_lieu)
	add_child(_lieu_panel)


func _build_book() -> void:
	_book = PanelContainer.new()
	var t: Texture2D = Game.load_art("texture_parchemin")
	if t != null:
		var sb: StyleBoxTexture = StyleBoxTexture.new()
		sb.texture = t
		for side: int in 4:
			sb.set_content_margin(side, 48)
		_book.add_theme_stylebox_override("panel", sb)
	else:
		_book.add_theme_stylebox_override("panel", UiStyle.box(Color(0.92, 0.85, 0.68), Color(0.35, 0.24, 0.12), 2, 48, 40))
	_book_text = RichTextLabel.new()
	_book_text.bbcode_enabled = true
	_book_text.fit_content = true
	_book_text.scroll_active = false
	_book_text.custom_minimum_size = Vector2(620, 0)
	_book_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_text.add_theme_font_override("normal_font", StoryFonts.cursive())
	_book_text.add_theme_font_override("italics_font", StoryFonts.body(400, true))
	_book_text.add_theme_font_size_override("normal_font_size", 34)
	_book_text.add_theme_font_size_override("italics_font_size", 18)
	_book_text.add_theme_color_override("default_color", Color(0.20, 0.12, 0.06))
	_book.add_child(_book_text)
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			_next_line())
	_book.visible = false
	add_child(_book)


func _build_top() -> void:
	var bar: HBoxContainer = HBoxContainer.new()
	bar.name = "TopBar"
	bar.add_theme_constant_override("separation", 6)
	bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bar.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	bar.offset_right = -12
	bar.offset_top = 10
	add_child(bar)
	_inv = HBoxContainer.new()
	_inv.add_theme_constant_override("separation", 4)
	bar.add_child(_inv)
	_carnet_btn = UiStyle.button("Carnet", 15)
	_carnet_btn.toggle_mode = true
	_carnet_btn.toggled.connect(_show_carnet)
	bar.add_child(_carnet_btn)
	var menu: Button = UiStyle.button("Menu", 15)
	menu.pressed.connect(func() -> void:
		Story.save_game()
		Game.go_title())
	bar.add_child(menu)
	_carnet = PanelContainer.new()
	_carnet.add_theme_stylebox_override("panel", UiStyle.box(Color(0.94, 0.91, 0.82, 0.97), Color(0.36, 0.26, 0.14), 2, 26, 20))
	_carnet.visible = false
	var sc: ScrollContainer = ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_carnet.add_child(sc)
	_carnet_text = RichTextLabel.new()
	_carnet_text.bbcode_enabled = true
	_carnet_text.fit_content = true
	_carnet_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_carnet_text.add_theme_font_override("normal_font", StoryFonts.hand())
	_carnet_text.add_theme_font_override("bold_font", StoryFonts.body(700))
	_carnet_text.add_theme_font_size_override("normal_font_size", 22)
	_carnet_text.add_theme_font_size_override("bold_font_size", 16)
	_carnet_text.add_theme_color_override("default_color", Color(0.10, 0.16, 0.36))
	sc.add_child(_carnet_text)
	add_child(_carnet)
	_hint = UiStyle.serif_label("", 15, UiStyle.TEXT, 400, true)
	_hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_hint.add_theme_constant_override("shadow_offset_y", 1)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)
	_refresh_inventory()


func _refresh_inventory() -> void:
	for c: Node in _inv.get_children():
		c.queue_free()
	for id: String in Story.objets:
		var d: Dictionary = Story.objets_def.get(id, {})
		var m: StoryPortrait = StoryPortrait.new()
		m.custom_minimum_size = Vector2(40, 40)
		m.tooltip_text = String(d.get("nom", id))
		m.mouse_filter = Control.MOUSE_FILTER_PASS
		m.show_portrait(id, String(d.get("nom", id)).substr(0, 1))
		_inv.add_child(m)


func _layout() -> void:
	var vs: Vector2 = size
	# Recadrage « cover » du tableau 16:9.
	var ar: float = 16.0 / 9.0
	var t: Texture2D = _bg.texture
	if t != null:
		ar = float(t.get_width()) / float(t.get_height())
	var w: float = maxf(vs.x, vs.y * ar)
	var h: float = w / ar
	art_rect = Rect2((vs - Vector2(w, h)) * 0.5, Vector2(w, h))
	if _zoom_t > 0.0:
		art_rect = art_rect.grow(art_rect.size.x * 0.06 * _zoom_t)
	_bg.position = art_rect.position
	_bg.size = art_rect.size
	_bg_fallback.position = Vector2.ZERO

	pois.art_rect = art_rect

	var inc: Dictionary = data.get("incrustation", {})
	if _insert != null and not inc.is_empty():
		var r: Array = inc.get("rect", [0.1, 0.2, 0.5, 0.86])
		var p0: Vector2 = pois.to_px([r[0], r[1]])
		var p1: Vector2 = pois.to_px([r[2], r[3]])
		_insert.position = p0
		_insert.size = p1 - p0
		var n: int = _rings.size()
		for i: int in n:
			_rings[i].position = Vector2(_insert.size.x * float(i) / n, 0)
			_rings[i].size = Vector2(_insert.size.x / n, _insert.size.y)
	var bw: float = minf(vs.x - 40.0, 980.0)
	box.custom_minimum_size = Vector2(bw, 0)
	box.size = Vector2(bw, 0)
	box.position = Vector2((vs.x - bw) * 0.5, vs.y - box.get_combined_minimum_size().y - 18.0)
	box.reset_size()
	box.position.y = vs.y - box.size.y - 18.0
	_title.position = Vector2(60, vs.y * 0.18)
	_title.size = Vector2(vs.x - 120, 120)
	_progress.position = Vector2(vs.x * 0.2, vs.y - 10)
	_progress.size = Vector2(vs.x * 0.6, 4)
	_carnet.position = Vector2(vs.x - 460, 56)
	_carnet.size = Vector2(440, vs.y - 260)
	_book.size = Vector2(minf(720, vs.x - 80), 0)
	_book.reset_size()
	_book.position = (vs - _book.size) * 0.5 - Vector2(0, 60)
	_hint.position = Vector2(20, vs.y - 34)
	_layout_lieu()


func _layout_lieu() -> void:
	var vs: Vector2 = size
	var w: float = minf(680.0, vs.x - 80.0)
	_lieu_panel.size = Vector2(w, 0)
	_lieu_panel.reset_size()
	var c: Vector2 = vs * Vector2(0.5, 0.40)
	if _insert != null:
		c = _insert.position + _insert.size * Vector2(0.5, 0.45)
	_lieu_panel.position = c - _lieu_panel.size * 0.5
	_lieu_panel.position.x = clampf(_lieu_panel.position.x, 20.0, vs.x - _lieu_panel.size.x - 20.0)


# ============================================================================================ exécution

func run_node(id: Variant) -> void:
	if id == null or String(id) == "":
		_idle()
		return
	node_id = String(id)
	Story.position["noeud"] = node_id
	_view = Story.node_view(scene_id, node_id)
	var n: Dictionary = (data.get("noeuds", {}) as Dictionary).get(node_id, {})
	if n.has("fond"):
		set_fond(String(n["fond"]))
		_layout()
	if n.has("carton"):
		_title.text = String(n["carton"])
		_title.visible = _title.text != ""
	if n.has("attente") and String(n["attente"]) == "L0":
		_start_l0()
	_queue = (_view["repliques"] as Array).duplicate()
	_busy = true
	pois.enabled = false
	pois.queue_redraw()
	if _queue.is_empty() and _title.visible and _title.text != "":
		# Carton : un clic continue.
		_carton_wait = true
		box.visible = false
		_hint.text = "Clic : continuer"
		return
	_next_line()


func _next_line() -> void:
	if box.visible and box.revealing():
		box.click()
		return
	if _queue.is_empty():
		_end_lines()
		return
	if _queue.size() <= 2 and _wait_l0:
		# Les dernières répliques lisent le relevé de L0 : elles attendent la fin du calcul.
		box.set_hold(true, "Le bois se calcule…")
		return
	var r: Dictionary = _queue.pop_front()
	r["texte"] = Story.text(String(r.get("brut", r.get("texte", ""))))
	_show_line(r)


func _show_line(r: Dictionary) -> void:
	var qui: String = String(r["qui"])
	_lieu_panel.visible = qui == "lieu"
	_book.visible = qui == "page"
	box.visible = not (qui in ["lieu", "page"])
	if qui == "lieu":
		_ink.start = Time.get_ticks_msec() / 1000.0
		_lieu.text = "[encre]%s[/encre]" % r["texte"]
		_layout_lieu()
		return
	if qui == "page":
		_book_text.text = String(r["texte"])
		_book.reset_size()
		_layout()
		return
	var side: String = ""
	for p: Dictionary in data.get("personnages", []):
		if String(p["id"]) == qui:
			side = String(p.get("cote", "gauche"))
	if side == "" and not qui in ["carnet", "narration"]:
		side = "gauche" if qui == "lise" else "droite"
	var art: String = "portrait_%s_%s" % [qui, r.get("expr", "")] if side != "" else ""
	box.show_line(r, String(NAMES.get(qui, qui.capitalize())), side, art)
	_layout()


func _end_lines() -> void:
	_lieu_panel.visible = false
	_book.visible = false
	var nav: Dictionary = Story.apply_effects(_view.get("effets", []))
	_refresh_inventory()
	if not nav.is_empty():
		_navigate(nav)
		return
	var sp: String = String(_view.get("special", ""))
	if sp != "":
		_special(sp)
		return
	var ch: Array = _view.get("choix", [])
	if not ch.is_empty():
		box.visible = true
		box.show_choices(ch)
		_layout()
		return
	if _view.get("suite") != null and String(_view.get("suite")) != "":
		run_node(_view["suite"])
		return
	_idle()


func _on_choice(i: int) -> void:
	var nav: Dictionary = Story.choose(scene_id, node_id, i)
	_refresh_inventory()
	if nav.is_empty():
		_idle()
	else:
		_navigate(nav)


func _navigate(nav: Dictionary) -> void:
	if nav.has("noeud") and not nav.has("scene"):
		run_node(nav["noeud"])
	elif nav.has("scene"):
		if String(nav["scene"]) == scene_id:
			run_node(nav.get("noeud", ""))
		else:
			Story.goto_scene(String(nav["scene"]), String(nav.get("noeud", "")))
	elif nav.has("passage"):
		Story.play_passage(String(nav["passage"]))
	elif nav.has("special"):
		_special(String(nav["special"]))
	elif nav.has("fin"):
		_special("fin")


## Plus de dialogue : la main revient aux points d'intérêt (ou un clic continue un carton).
func _idle() -> void:
	_busy = false
	node_id = ""
	box.visible = false
	_lieu_panel.visible = false
	_book.visible = false
	var list: Array = []
	for p: Dictionary in data.get("pi", []):
		if Story.pi_visible(scene_id, p):
			list.append(p)
	pois.set_pois(list)
	pois.enabled = reading == ""
	_hint.text = "Survole le tableau ; clique sur ce qui t'intrigue." if not list.is_empty() and reading == "" else _hint.text
	Story.save_game()


func _on_poi(id: String) -> void:
	if _busy:
		return
	for p: Dictionary in data.get("pi", []):
		if String(p["id"]) == id:
			if bool(p.get("une_fois", false)):
				Story.mark_taken(scene_id, "pi." + id)
			var nav: Dictionary = Story.apply_effects(p.get("effets", []))
			if not nav.is_empty():
				_navigate(nav)
			elif p.get("aller") != null:
				run_node(p["aller"])
			return


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if _carton_wait:
			_carton_wait = false
			_hint.text = ""
			_end_lines()
			accept_event()
			return
		if _busy:
			_next_line()
			accept_event()


var max_frame_ms: float = 0.0


func _process(delta: float) -> void:
	max_frame_ms = maxf(max_frame_ms, delta * 1000.0)
	if bool(data.get("zoom_lent", false)) and _zoom_t < 1.0:
		_zoom_t = minf(1.0, _zoom_t + delta / 30.0)
		_layout()
	if _wait_l0:
		_progress.value = 100.0 * (Story.runner.progress() if Story.runner != null else 1.0)
		if Story.runner == null or Story.runner.done:
			_wait_l0 = false
			_progress.visible = false
			box.set_hold(false)
			if _busy and not _carton_wait and not box.revealing():
				_next_line()
	if reading == "compter" and not _rings.is_empty():
		var hv: int = _rings[0].get_hover()
		if hv >= 0:
			_counted = maxi(_counted, _rings[0]._widths.size() - hv)
			_hint.text = "Cernes comptés depuis l'écorce : %d" % _counted
			if hv <= 1:
				_reading_step("trouver")


# ============================================================================================ modes spéciaux

func _start_l0() -> void:
	if Story.runner != null and not Story.runner.done:
		_wait_l0 = true
		_progress.visible = true
		return
	if not Story.releve("L0").is_empty():
		return
	_wait_l0 = true
	_progress.visible = true
	Story.compute_l0(false)


func _special(sp: String) -> void:
	match sp:
		"lecture_rondelle":
			_reading_step("poncer")
		"carnet_comparer":
			_carnet_btn.set_pressed_no_signal(true)
			_show_carnet(true, true)
			run_node("apres")
		"rondelle_trouver":
			reading = "trouver"
			_busy = false
			box.visible = false
			_hint.text = "Trouve le cerne le plus étroit depuis 1970, et clique dessus."
		"rondelle_coeur":
			_reading_step("coeur")
		"fin":
			box.visible = false
			_title.text = "Fin de la tranche verticale.\nLe bois se souvient de toi."
			_title.visible = true
			pois.set_pois([])
			_hint.text = "Clic : retour au menu"
			Story.save_game()
			_busy = false
			set_meta("fin", true)
		_:
			_idle()


func _unhandled_input(event: InputEvent) -> void:
	if has_meta("fin") and event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		Game.go_title()


## Lecture de la rondelle (P4) : poncer (trois passes), compter jusqu'au cœur, trouver l'année étroite, toucher le cœur.
func _reading_step(step: String) -> void:
	reading = step
	_busy = false
	box.visible = false
	pois.enabled = false
	pois.set_pois([])
	if _rings.is_empty():
		reading = ""
		run_node("lieu")
		return
	var rv: RingView = _rings[0]
	rv.mouse_filter = Control.MOUSE_FILTER_STOP
	if not rv.stroked.is_connected(_on_stroke):
		rv.stroked.connect(_on_stroke)
		rv.ring_clicked.connect(_on_ring_click)
	match step:
		"poncer":
			_passes = 0
			rv.contrast = 0.3
			rv.set_data(rv._widths, rv._stress, rv._early_frac, rv._forced)
			_hint.text = "Poncer : glisse de gauche à droite sur la rondelle (trois passes)."
		"compter":
			_counted = 0
			_hint.text = "Compter : survole les cernes de l'écorce jusqu'au cœur."
		"trouver":
			_hint.text = "Trouve le cerne le plus étroit depuis 1970, et clique dessus."
			run_node("compte")
		"coeur":
			_hint.text = "Le cœur brille faiblement. Clique dessus."
			rv.selected = 0
			rv.queue_redraw()


func _on_stroke(dx: float) -> void:
	if reading != "poncer" or dx < 60.0:
		return
	_passes += 1
	var rv: RingView = _rings[0]
	rv.contrast = [0.3, 0.55, 0.8, 1.0][mini(_passes, 3)]
	rv.set_data(rv._widths, rv._stress, rv._early_frac, rv._forced)
	if _passes >= 3:
		Story.add_carnet("Papier 80, puis 180, puis 400. Le bois de printemps s'ouvre en pores, le bois d'été se ferme. Un chêne se lit comme un livre aux lignes doubles.")
		_reading_step("compter")


func _on_ring_click(i: int) -> void:
	var rel: Dictionary = Story.releve("L0")
	if reading == "trouver" and i >= 0:
		var w: Array = Array(rel.get("largeurs", []))
		Story.vars["cerne_clic_mm"] = float(w[i]) if i < w.size() else 0.0
		if i == int(rel.get("indice_cerne_min_recent", -2)):
			_rings[0].selected = i
			reading = ""
			run_node("annee_trouvee")
		else:
			run_node("annee_fausse")
	elif reading == "coeur" and i >= 0 and i <= 2:
		reading = ""
		_hint.text = ""
		run_node("lieu")


## Appelé par les nœuds de la lecture (effet ["special", "rondelle_coeur"] etc.).
func reading_continue(step: String) -> void:
	_reading_step(step)


# ============================================================================================ carnet

func _show_carnet(on: bool, compare: bool = false) -> void:
	_carnet.visible = on
	if not on:
		return
	var t: String = "[b]CARNET DE LISE[/b]\n\n"
	if compare:
		t += _comparison() + "\n\n"
	for e: Dictionary in Story.carnet:
		t += "— %s\n" % e["texte"]
	if Story.carnet.is_empty():
		t += "(Rien encore.)"
	_carnet_text.text = t


func _comparison() -> String:
	var a: Dictionary = Story.releve("L0")
	var b: Dictionary = Story.releve(Story.ligne_courante)
	var rows: Array = [["Hauteur (m)", "hauteur_m", 1], ["Diamètre (cm)", "dbh_cm", 0], ["Cernes", "nb_cernes", 0],
		["État", "etat_texte", -1], ["Cerne de 1976 (mm)", "cerne_1976_mm", 2], ["Émondes", "recoupes", 0]]
	var t: String = "[b]LES DEUX VERSIONS[/b]   première · celle-ci\n"
	for r: Array in rows:
		var f: Callable = func(d: Dictionary) -> String:
			var v: Variant = d.get(r[1])
			if v == null:
				return "—"
			return String(v) if int(r[2]) < 0 else StoryText.num(float(v), int(r[2]))
		t += "%s : %s · %s\n" % [r[0], f.call(a), f.call(b)]
	return t


# ============================================================================================ capture

func _shoot(path: String) -> void:
	if OS.get_environment("DENDRO_VSYNC") == "0":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var clicks: int = int(OS.get_environment("DENDRO_STORY_CLICKS")) if OS.get_environment("DENDRO_STORY_CLICKS") != "" else 0
	for i: int in 30:
		await get_tree().process_frame
	if _insert is TreeInsert:
		var t0: int = Time.get_ticks_msec()
		while (_insert as TreeInsert).texture == null and Time.get_ticks_msec() - t0 < 30000:
			await get_tree().process_frame
	for i: int in clicks:
		_next_line()
		for k: int in 3:
			await get_tree().process_frame
	var hv: String = OS.get_environment("DENDRO_STORY_HOVER")
	if hv != "":
		pois.hovered = hv
		pois.queue_redraw()
	if OS.get_environment("DENDRO_STORY_FPS") == "1":
		# Coût d'une image de la scène peinte (sans vsync : DENDRO_VSYNC=0 est conseillé).
		var t0: int = Time.get_ticks_usec()
		for i: int in 240:
			await get_tree().process_frame
		var ms: float = float(Time.get_ticks_usec() - t0) / 1000.0 / 240.0
		print("[recit] scène %s : %.2f ms par image (%.0f images/s) ; image la plus longue depuis l'entrée : %.0f ms" % [scene_id, ms, 1000.0 / ms, max_frame_ms])
	if box.visible:
		box._text.visible_characters = -1  # révélation complète
	for i: int in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png(path)
	print("[recit] capture %s (%dx%d)" % [path, img.get_width(), img.get_height()])
	get_tree().quit()
