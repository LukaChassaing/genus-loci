class_name TagButton
extends Button
## L'étiquette de terre cuite peinte (kit papier, PaperKit) : l'étiquette vierge, le sceau rond dans son creux à gauche,
## un mot sur la partie lisse. Elle se met en page seule à chaque changement de taille : il suffit de lui donner une
## largeur (hauteur = largeur / 3, l'image fait 1200 × 400). Survol ou focus : elle grossit un peu et s'éclaire.
## L'image a un vide transparent en haut et en bas (EMPTY_Y) : in_frame() la pose dans un cadre qui ne compte que la
## partie peinte, pour que les écarts tombent sur son bord visible.

const TAG: String = "etiquette.png"
## Géométrie de l'étiquette, en fraction de l'image : vide en haut et en bas, centre et diamètre du creux du sceau,
## début et largeur de la partie lisse.
const EMPTY_Y: float = 53.0 / 400.0
const SEAL_X: float = 0.157
const SEAL_D: float = 0.17
const TEXT_X: float = 0.30
const TEXT_W: float = 0.65
## Taille du mot : cette fraction de la largeur, sauf si `title_px` est donné.
const TITLE_K: float = 0.058

var seal_id: String
var title: String
var title_px: int = 0
var _art: TextureRect
var _seal: TextureRect
var _label: Label


func _init(p_seal: String = "", p_title: String = "", p_title_px: int = 0) -> void:
	seal_id = p_seal
	title = p_title
	title_px = p_title_px
	name = "Etiquette_" + p_seal
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st: String in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_art = TextureRect.new()
	_art.name = "Etiquette"
	_art.texture = PaperKit.tex(TAG)
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_SCALE
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_art)
	_seal = TextureRect.new()
	_seal.name = "Sceau"
	_seal.texture = PaperKit.tex("sceau_%s.png" % p_seal)
	_seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_seal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_seal)
	_label = UiStyle.serif_label(p_title, 24, PaperKit.INK_ON_PAINT, 800)
	_label.name = "Titre"
	_label.add_theme_color_override("font_color", PaperKit.INK_ON_PAINT)
	_label.add_theme_color_override("font_outline_color", PaperKit.HALO)
	_label.add_theme_constant_override("outline_size", 5)
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	PaperKit.fit(_label)
	add_child(_label)
	PaperKit.pass_mouse(_art)
	PaperKit.pass_mouse(_seal)
	resized.connect(_place)
	mouse_entered.connect(func() -> void: lift(true))
	mouse_exited.connect(func() -> void: lift(has_focus()))
	focus_entered.connect(func() -> void: lift(true))
	focus_exited.connect(func() -> void: lift(false))


## La largeur de l'étiquette ; la hauteur suit (1200 × 400).
func set_width(w: float) -> void:
	var s: Vector2 = Vector2(roundf(w), roundf(w / 3.0))
	custom_minimum_size = s
	size = s
	_place()


## La hauteur de la partie peinte.
func painted_height() -> float:
	return size.y * (1.0 - 2.0 * EMPTY_Y)


func _place() -> void:
	var s: Vector2 = size
	var d: float = s.x * SEAL_D
	_seal.size = Vector2(d, d)
	_seal.position = Vector2(s.x * SEAL_X - d * 0.5, s.y * 0.5 - d * 0.5)
	_label.position = Vector2(s.x * TEXT_X, s.y * EMPTY_Y)
	_label.size = Vector2(s.x * TEXT_W, s.y * (1.0 - 2.0 * EMPTY_Y))
	# Le mot tient toujours sur la partie lisse : la taille baisse jusqu'à ce qu'il y entre.
	var fs: int = title_px if title_px > 0 else int(s.x * TITLE_K)
	var f: Font = _label.get_theme_font("font")
	while fs > UiStyle.FONT_MIN and f != null and f.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > _label.size.x:
		fs -= 1
	_label.add_theme_font_size_override("font_size", fs)


func lift(up: bool) -> void:
	pivot_offset = size * 0.5
	var tw: Tween = create_tween().set_parallel()
	tw.tween_property(self, "scale", Vector2.ONE * (1.04 if up else 1.0), 0.12)
	tw.tween_property(self, "modulate", Color(1.08, 1.06, 1.0) if up else Color.WHITE, 0.12)


## Pose l'étiquette de largeur `w` dans un cadre qui ne compte que sa partie peinte (le vide transparent dépasse en
## haut et en bas). Le cadre se centre dans sa colonne.
func in_frame(w: float) -> Control:
	set_width(w)
	var empty: float = roundf(size.y * EMPTY_Y)
	var frame: Control = Control.new()
	frame.name = "Cadre_" + name
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.custom_minimum_size = Vector2(size.x, size.y - 2.0 * empty)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	position = Vector2(0, -empty)
	frame.add_child(self)
	return frame
