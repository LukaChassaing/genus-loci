class_name PaperKit
extends RefCounted
## Le kit des pages de papier (Mes plantes, Ajouter une plante, et toute page qui pose du texte sombre sur du papier) :
## les briques qui se répètent, pour que chaque page ait les mêmes marges, les mêmes couleurs et les mêmes gestes.
## - PaperSheet : la feuille de papier ébarbé, son contenu à INSET des quatre côtés.
## - TagButton : l'étiquette de terre cuite peinte, son sceau et son mot (les gros choix, l'action d'un panneau).
## - InkLink, InkTabs : un lien d'encre sans rembourrage (retour, « Autre graine »), une rangée d'onglets.
## - NumberBadge : la pastille numérotée d'une sélection (1, 2), dans la couleur de la sélection.
## - ChoiceRow : une plante dans une liste (vignette, nom, détail), éteinte avec sa raison, ou marquée d'une sélection.
## - TraitBar : un caractère héréditaire (repère de l'espèce, zone attendue, point).
## Ici, les fonctions communes : la tuile, la vignette, le titre de panneau, la note.
## Les espacements viennent de UiStyle (SP_XS, SP_S, SP_M, SP_L, GUTTER), jamais d'un chiffre posé à la main.

const ART: String = "res://art/mes_plantes/"
## Les couleurs des sélections (1 prune, 2 bleu canard) : pastille, bordure, fond teinté des choix.
const SELECTION: Array[Color] = [Color(0.55, 0.22, 0.45), Color(0.13, 0.40, 0.50)]
## Encre foncée des titres posés sur une image peinte, et le halo crème qui les détache des empâtements.
const INK_ON_PAINT: Color = Color(0.10, 0.07, 0.03)
const HALO: Color = Color(1.0, 0.97, 0.88, 0.9)


static func tex(file: String) -> Texture2D:
	var p: String = ART + file
	return load(p) as Texture2D if ResourceLoader.exists(p) else null


## Le fond teinté d'un choix dans la couleur `c` (assez clair pour l'encre).
static func tint(c: Color) -> Color:
	return c.lerp(Color.WHITE, 0.86)


## La tuile d'une plante (liste de Mes plantes, choix dans un panneau) : papier un ton plus clair, filet fin ; soulevée
## (survol, focus) : filet d'accent, ombre douce. `mark` : la couleur d'une sélection qui la tient (alpha 0 : aucune).
static func card_box(up: bool, mark: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var marked: bool = mark.a > 0.0
	var bg: Color = tint(mark) if marked else UiStyle.P_BG.lightened(0.35 if up else 0.18)
	var line: Color = mark if marked else Color(UiStyle.P_ACCENT if up else UiStyle.P_LINE, 0.9 if up else 0.45)
	var s: StyleBoxFlat = UiStyle.box(bg, line, (3 if up else 2) if marked else (2 if up else 1), 0, 0)
	s.set_corner_radius_all(6)
	s.anti_aliasing = true
	if up:
		s.shadow_color = Color(0.18, 0.10, 0.02, 0.22)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 2)
	return s


## Applique card_box à tous les états d'un bouton.
static func style_card(b: Button, mark: Color = Color(0, 0, 0, 0)) -> void:
	for st: String in ["normal", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, card_box(false, mark))
	for st: String in ["hover", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, card_box(true, mark))


## La vignette d'une espèce (identifiant de l'espèce), carrée, de `px` de côté.
static func picture(species_id: String, px: float) -> TextureRect:
	var pic: TextureRect = TextureRect.new()
	pic.name = "Vignette"
	pic.texture = SpeciesGallery.load_picture(species_id)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pic.custom_minimum_size = Vector2(px, px)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic


## Le titre d'un panneau, avec la vignette de l'espèce devant s'il y en a une.
static func heading(title: String, species_id: String = "") -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Entete"
	row.add_theme_constant_override("separation", UiStyle.SP_M)
	if species_id != "":
		row.add_child(picture(species_id, 64))
	var t: Label = UiStyle.serif_label(title, 26, UiStyle.P_INK, 800)
	t.name = "Panneau_Titre"
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(t)
	return row


## Une note en italique atténuée, qui passe à la ligne.
static func note(text: String, px: int = 15) -> Label:
	var l: Label = UiStyle.serif_label(text, px, UiStyle.P_DIM, 400, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## Une ligne qui ne déborde jamais (points de suspension).
static func fit(l: Label) -> Label:
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Rend tout un sous-arbre transparent à la souris (le texte et les images posés sur un bouton).
static func pass_mouse(n: Node) -> void:
	if n is Control:
		(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c: Node in n.get_children():
		pass_mouse(c)
