class_name AtelierIcons
extends RefCounted
## Petites icônes peintes de l'atelier (godot/art/icones/<nom>.png, médaillons détourés), avec un repli en glyphe
## quand l'image manque. Une icône accompagne chaque valeur : temps, crédits, réputation, semaine, température…

## Nom de l'icône -> glyphe de repli.
const GLYPHS: Dictionary = {
	"temps": "◷", "credits": "◈", "reputation": "★", "semaine": "▦", "temperature": "°",
	"arroser": "≈", "pailler": "≋", "recolter": "◒", "tailler": "✂", "equilibrer": "◎", "semer": "∴", "planter": "↟",
	"arracher": "⤒", "fleur": "✿", "fruit": "●", "gel": "✳", "vigueur": "♥",
	"carte": "⌖", "encyclo": "❧", "atelier": "⌂",
}

static var _cache: Dictionary = {}


static func texture(name: String) -> Texture2D:
	if not _cache.has(name):
		_cache[name] = Game.load_art("icones/" + name)
	return _cache[name]


## Une icône de `px` pixels (TextureRect), ou son glyphe si l'image manque.
static func make(name: String, px: int = 22, tint: Color = UiStyle.ACCENT) -> Control:
	var t: Texture2D = texture(name)
	if t != null:
		var r: TextureRect = TextureRect.new()
		r.texture = t
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.custom_minimum_size = Vector2(px, px)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return r
	var l: Label = UiStyle.serif_label(String(GLYPHS.get(name, "·")), int(px * 0.8), tint)
	l.custom_minimum_size = Vector2(px, px)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


## Une icône suivie d'un texte : renvoie [boîte, étiquette] (l'étiquette pour la mettre à jour).
static func value(name: String, text: String, size: int = 17, color: Color = UiStyle.TEXT, px: int = 24) -> Array:
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.add_child(make(name, px))
	var l: Label = UiStyle.serif_label(text, size, color)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	return [h, l]
