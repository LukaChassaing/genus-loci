class_name GalleryThumbs
extends Node
## Génère les miniatures de la galerie des espèces (`res://art/galerie/<id>.webp`), une par plante du registre.
## Lancé hors des tests par `scripts/galerie_miniatures.sh` (scène `galerie_miniatures.tscn`, fenêtre réelle : en mode
## sans écran, rien n'est dessiné).
##
## Chaque plante pousse comme l'exemplaire de l'écran Botanique (BotanyPlates : graine 7, sol par défaut, jusqu'au
## 19 juillet de sa 20e année) ; une planche de potager est semée par le jardinier du moteur et montrée au jour
## où ses plantes sont les plus hautes ; une plante dont le tronc meurt dehors repousse sous la serre tropicale. PlantVignette la dessine sur
## fond transparent ; l'image est recadrée sur la plante, passée au même fondu peint que le port des planches
## (PlantPlate.PAINT_SHADER, refait ici pixel par pixel), réduite et posée pied en bas dans un cadre 4:3 transparent,
## avec une ombre douce au pied. Rien n'est propre à une espèce. Même graine, même moteur : mêmes images.
##
## Variables : DENDRO_GALERIE_OUT=<dossier absolu> (défaut : godot/art/galerie), DENDRO_GALERIE_IDS=id1,id2 (une
## partie seulement), DENDRO_GALERIE_QUALITY=0..1 (WebP avec perte, défaut 0,86).

const OUT_PX: Vector2i = Vector2i(400, 300)
const RENDER_H: int = 760            # rendu deux fois plus grand que la sortie, puis réduit : bords nets
const MARGIN: Vector2 = Vector2(14, 12)
const FOOT: float = 12.0             # place sous le pied, pour l'ombre

var _vig: PlantVignette


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("[galerie] il faut une fenêtre : rien n'est dessiné sans écran")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	var out: String = OS.get_environment("DENDRO_GALERIE_OUT")
	if out == "":
		out = ProjectSettings.globalize_path("res://art/galerie")
	DirAccess.make_dir_recursive_absolute(out)
	var q: String = OS.get_environment("DENDRO_GALERIE_QUALITY")
	var quality: float = float(q) if q != "" else 0.86
	var reg: TreeSim = TreeSim.new()
	var ids: PackedStringArray = reg.get_species_ids()
	var only: String = OS.get_environment("DENDRO_GALERIE_IDS")
	if only != "":
		ids = PackedStringArray(only.split(",", false))
	_vig = PlantVignette.new()
	add_child(_vig)
	var t0: int = Time.get_ticks_msec()
	var n: int = 0
	for id: String in ids:
		var idx: int = reg.find_species(id)
		if idx < 0:
			printerr("[galerie] espèce inconnue : %s" % id)
			continue
		var t: TreeSim = await _grow(reg, idx, false)
		var shelter: String = ""
		if not t.is_bed() and not bool(t.get_vitality().get("trunk_alive", true)):
			# Le tronc n'a pas passé les hivers dehors (plante non rustique) : elle pousse sous la serre tropicale.
			t = await _grow(reg, idx, true)
			shelter = ", sous la serre"
		var img: Image = await make_image(_vig, t)
		var path: String = out.path_join(id + ".webp")
		var err: int = img.save_webp(path, true, quality)
		n += 1
		print("[galerie] %3d/%d %s (%.1f m%s) -> %s (%d)" % [n, ids.size(), id, t.get_height_m(), shelter, path, err])
	print("[galerie] %d images en %.0f s" % [n, (Time.get_ticks_msec() - t0) / 1000.0])
	get_tree().quit()


## Fait pousser l'exemplaire de `idx` (graine BotanyPlates.SEED, sol par défaut) ; `warm` : sous la serre tropicale
## du mode libre (GreenhouseSpaces, la plus chaude).
func _grow(reg: TreeSim, idx: int, warm: bool) -> TreeSim:
	var t: TreeSim = TreeSim.new()
	t.set_soil(reg.get_soil())
	t.set_species(idx)
	t.reset(BotanyPlates.SEED)
	if warm:
		var sp: Array = GreenhouseSpaces.SPACES[GreenhouseSpaces.SPACES.size() - 1]
		t.set_greenhouse_watered(float(sp[2]), float(sp[3]), float(sp[4]), GreenhouseSpaces.IRRIGATION)
	var days: int = BotanyPlates.YEARS * 365 + BotanyPlates.DOY
	if t.is_bed():
		# Planche de potager (semée et récoltée à ses dates par le jardinier du moteur) : montrée au jour où ses
		# plantes sont les plus hautes avant la récolte.
		days = bed_peak_day(reg, idx)
	while days > 0:
		var step: int = mini(days, 365)
		t.advance_days(float(step))
		days -= step
		await get_tree().process_frame
	return t


## Jour (depuis le 1er janvier de la première année) où les plantes de la planche de l'espèce `idx` sont les plus
## hautes, cherché jour par jour sur deux ans (graine BotanyPlates.SEED, sol par défaut).
static func bed_peak_day(reg: TreeSim, idx: int) -> int:
	var t: TreeSim = TreeSim.new()
	t.set_soil(reg.get_soil())
	t.set_species(idx)
	t.reset(BotanyPlates.SEED)
	var best: float = 0.0
	var best_day: int = BotanyPlates.DOY
	for d: int in range(1, 730):
		t.advance_days(1.0)
		var bp: PackedFloat32Array = t.get_bed_plants()
		var h: float = 0.0
		var i: int = 0
		while i + 10 < bp.size():
			h = maxf(h, bp[i + 2])
			i += 11
		if h > best + 0.001:
			best = h
			best_day = d
		elif best > 0.0 and bp.is_empty():
			break  # récoltée : le maximum est passé
	return best_day


## L'image de la galerie d'une plante déjà poussée : OUT_PX, fond transparent.
static func make_image(vig: PlantVignette, t: TreeSim) -> Image:
	var aspect: float = float(OUT_PX.x) / float(OUT_PX.y)
	var raw: Image = await vig.render_image(t, aspect, RENDER_H)
	var used: Rect2i = raw.get_used_rect()
	if used.size.x > 2 and used.size.y > 2:
		raw = raw.get_region(used)
	raw.convert(Image.FORMAT_RGBA8)
	_paint(raw)
	var box: Vector2 = Vector2(OUT_PX) - MARGIN * 2.0 - Vector2(0, FOOT)
	var k: float = minf(box.x / float(raw.get_width()), box.y / float(raw.get_height()))
	var w: int = maxi(1, roundi(raw.get_width() * k))
	var h: int = maxi(1, roundi(raw.get_height() * k))
	raw.resize(w, h, Image.INTERPOLATE_LANCZOS)
	var img: Image = Image.create_empty(OUT_PX.x, OUT_PX.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var foot_y: int = OUT_PX.y - int(MARGIN.y) - int(FOOT)
	_shadow(img, Vector2(OUT_PX.x * 0.5, foot_y), clampf(w * 0.42, 20.0, OUT_PX.x * 0.42))
	img.blend_rect(raw, Rect2i(Vector2i.ZERO, raw.get_size()), Vector2i((OUT_PX.x - w) / 2, foot_y - h))
	return img


## Le fondu peint des ports de planche (PlantPlate.PAINT_SHADER) : posterisé à 35 %, réchauffé.
static func _paint(img: Image) -> void:
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var r: float = lerpf(c.r, floorf(c.r * 7.0 + 0.5) / 7.0, 0.35) * 1.14
			var g: float = lerpf(c.g, floorf(c.g * 7.0 + 0.5) / 7.0, 0.35) * 1.10
			var b: float = lerpf(c.b, floorf(c.b * 7.0 + 0.5) / 7.0, 0.35) * 0.96
			img.set_pixel(x, y, Color(minf(r, 1.0), minf(g, 1.0), minf(b, 1.0), c.a))


## Ombre douce au pied : une ellipse brun-vert qui s'efface vers ses bords.
static func _shadow(img: Image, c: Vector2, rx: float) -> void:
	var ry: float = maxf(4.0, rx * 0.11)
	var col: Color = Color(0.25, 0.24, 0.14)
	for y: int in range(int(c.y - ry) - 1, int(c.y + ry) + 2):
		for x: int in range(int(c.x - rx) - 1, int(c.x + rx) + 2):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var d: float = Vector2((x - c.x) / rx, (y - c.y) / ry).length()
			if d < 1.0:
				img.set_pixel(x, y, Color(col, 0.22 * (1.0 - d * d)))
