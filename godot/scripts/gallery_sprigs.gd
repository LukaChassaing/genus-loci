class_name GallerySprigs
extends PlantNetViews
## Rameaux détourés de la galerie des espèces (`res://art/galerie/rameaux/<id>.webp`) : pour chaque plante, un gros
## plan du moteur sur une fleur et un autre sur un fruit (une pousse feuillée si elle n'a ni l'un ni l'autre), sur
## fond transparent, ne gardant que ce qui est près de l'organe visé. Même cadrage que les vues Fleur et Fruit du mode
## libre (OrganViews), même plante que le banc (PlantNetViews), arbres à ARBRE_ANS ans. La vue la plus colorée (le
## plus de pixels hors des verts, blancs compris) est la vue principale `<id>.webp`, l'autre `<id>_2.webp` (la galerie la montre au
## survol) ; `rameaux.json` donne l'organe de chacune. Une planche de potager n'a pas de rameau : la galerie garde sa
## miniature. Rien n'est propre à une espèce. Lancé hors des tests par `scripts/galerie_rameaux.sh` (fenêtre réelle).
## Une plante déjà dans rameaux.json est sautée (reprise).
##
## Variables : DENDRO_RAMEAUX_OUT (dossier absolu, défaut godot/art/galerie/rameaux), DENDRO_RAMEAUX_IDS=id1,id2,
## DENDRO_RAMEAUX_ANS (âge des arbres, défaut 25).

const SPRIG_PX: int = 1200
## Rayon de la boule gardée autour de l'organe, en cadres des vues Fleur et Fruit (OrganViews.blossom_frame) : ce qui
## en sort (feuilles, fleurs, fruits entiers ; bois triangle par triangle) disparaît, il reste un rameau coupé.
const SPRIG_R: float = 0.7
## Largeur de l'image, en rayons de la boule.
const SPRIG_FRAME: float = 3.0
## Seuils du rameau à l'écran (voir _shoot_sprig) ; en dessous, la boule grandit de SPRIG_GROW.
const SPRIG_COVER: float = 0.12
const SPRIG_SPAN: float = 0.45
const SPRIG_GROW: float = 1.7
const SPRIG_GROW_TRIES: int = 4
## Sans essai qui tienne les deux seuils, le meilleur est gardé s'il en tient au moins cette part.
const SPRIG_ACCEPT: float = 0.8
## Côté de l'image finale (px).
const SPRIG_OUT: int = 400
const SPRIG_QUALITY: float = 0.86


func _run() -> void:
	var out: String = OS.get_environment("DENDRO_RAMEAUX_OUT")
	if out == "":
		out = ProjectSettings.globalize_path("res://art/galerie/rameaux")
	DirAccess.make_dir_recursive_absolute(out)
	var ans: String = OS.get_environment("DENDRO_RAMEAUX_ANS")
	ARBRE_ANS = int(ans) if ans != "" else 25
	_build_viewport()
	_detour()
	var index_path: String = out.path_join("rameaux.json")
	var index: Dictionary = {}
	if FileAccess.file_exists(index_path):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(index_path))
		if d is Dictionary:
			index = d
	var reg: TreeSim = TreeSim.new()
	var cats: PackedStringArray = reg.get_species_categories()
	var only: String = OS.get_environment("DENDRO_RAMEAUX_IDS")
	var todo: PackedStringArray = reg.get_species_ids() if only == "" else PackedStringArray(only.split(",", false))
	var t0: int = Time.get_ticks_msec()
	var n: int = 0
	for id: String in todo:
		n += 1
		var idx: int = reg.find_species(id)
		if idx < 0 or (only == "" and index.has(id)):
			continue
		var t1: int = Time.get_ticks_msec()
		var organs: Array = await _sprig(reg, idx, id, cats[idx], out)
		index[id] = organs
		var f: FileAccess = FileAccess.open(index_path, FileAccess.WRITE)
		f.store_string(JSON.stringify(index, "\t", true))
		f.close()
		print("[rameaux] %3d/%d %s : %s (%.0f s)" % [n, todo.size(), id, ", ".join(PackedStringArray(organs)),
			(Time.get_ticks_msec() - t1) / 1000.0])
	print("[rameaux] fini en %.0f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	get_tree().quit()


## Fond transparent, ni ciel ni sol : la lumière reste celle du banc.
func _detour() -> void:
	_vp.size = Vector2i(SPRIG_PX, SPRIG_PX)
	_vp.transparent_bg = true
	for c: Node in _vp.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).visible = false  # le sol
	for c: Node in _host.get_children():
		if c is WorldEnvironment:
			var e: Environment = (c as WorldEnvironment).environment
			e.background_mode = Environment.BG_CLEAR_COLOR
			e.ssao_enabled = false
	_vp.get_viewport().transparent_bg = true


func _sprig(reg: TreeSim, idx: int, id: String, cat: String, out: String) -> Array:
	var years: int = ARBRE_ANS if cat in ARBRES else BotanyPlates.YEARS
	var probe: TreeSim = _new_sim(reg, idx, false)
	if probe.is_bed():
		return []
	await _advance(probe, years * 365)
	var warm: bool = not bool(probe.get_vitality().get("trunk_alive", true))
	if warm:
		probe = _new_sim(reg, idx, true)
		await _advance(probe, years * 365)
	var best_f: float = 0.0
	var best_r: float = 0.0
	var day_f: int = -1
	var day_r: int = -1
	for d: int in range(1, 366):
		probe.advance_days(1.0)
		if probe.get_flower_density() > best_f + 1e-4:
			best_f = probe.get_flower_density()
			day_f = d
		var fr: float = probe.get_fruit_density() * (0.2 + 0.8 * probe.get_fruit_ripeness())
		if fr > best_r + 1e-4:
			best_r = fr
			day_r = d
		if d % 30 == 0:
			await get_tree().process_frame
	# Une vue par organe présent (fleur, fruit), sinon la pousse feuillée ; la plus colorée devient la principale.
	var shots: Array = []  # [organe, image, couleur]
	for tr: Array in [["fleur", day_f], ["fruit", day_r]]:
		if int(tr[1]) <= 0:
			continue
		var t: TreeSim = _new_sim(reg, idx, warm)
		await _advance(t, years * 365 + int(tr[1]))
		var img: Variant = await _shoot_sprig(t, tr[0])
		if img != null:
			shots.append([tr[0], img, _colourful(img)])
	if shots.is_empty():
		var t: TreeSim = _new_sim(reg, idx, warm)
		await _advance(t, years * 365 + BotanyPlates.DOY)
		var img: Variant = await _shoot_sprig(t, "feuille")
		if img != null:
			shots.append(["feuille", img, 0.0])
	shots.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) > float(b[2]))
	var organs: Array = []
	for k: int in shots.size():
		var img: Image = shots[k][1]
		img.save_webp(out.path_join("%s%s.webp" % [id, "" if k == 0 else "_2"]), true, SPRIG_QUALITY)
		organs.append(shots[k][0])
	return organs


## Part des pixels de la plante qui ne sont pas du feuillage : teinte hors des verts, ou blanc (fleurs blanches).
static func _colourful(img: Image) -> float:
	var n: int = 0
	var c: int = 0
	for y: int in range(0, img.get_height(), 3):
		for x: int in range(0, img.get_width(), 3):
			var p: Color = img.get_pixel(x, y)
			if p.a < 0.5:
				continue
			n += 1
			var white: bool = p.s < 0.25 and p.v > 0.8
			if white or (p.s > 0.25 and p.v > 0.25 and (p.h < 60.0 / 360.0 or p.h > 170.0 / 360.0)):
				c += 1
	return float(c) / maxf(1.0, float(n))


## Le rameau détouré de `organ` (fini : recadré, peint, SPRIG_OUT de côté), ou null s'il n'y en a pas.
func _shoot_sprig(t: TreeSim, organ: String) -> Variant:
	var l: Vector3 = _sun.global_transform.basis.z
	var side: Vector3 = Vector3(l.x, 0.0, l.z).normalized()
	var grow: float = 1.0
	var best: Image = null
	var best_score: float = 0.0
	for attempt: int in SPRIG_GROW_TRIES:
		var box: AABB = _host.mount(t, false)
		_host.flower_mi.visible = organ != "feuille"
		_host.flowers.visible = organ != "feuille"
		await get_tree().process_frame
		var w: float
		var pts: PackedVector3Array
		if organ == "feuille":
			w = clampf(t.get_leaf_length_m() * FEUILLE_CADRE, 0.08, 0.8)
			pts = _leaf_points()
		else:
			w = OrganViews.blossom_frame(t, organ == "fruit")
			pts = OrganViews.blossom_points(_host, t, organ == "fruit")
		var r: float = w * SPRIG_R * grow
		var lo: float = box.position.y + box.size.y * (0.3 if box.size.y > 2.0 else 0.0)
		var hi: float = box.position.y + box.size.y * (0.85 if box.size.y > 2.0 else 1.0)
		var dist: float = w * 0.5 / tan(deg_to_rad(GROS_PLAN_FOV * 0.5))
		var p: Variant = OrganViews.visible_point(_host, pts, lo, hi, side, dist, 0.2)
		if p == null:
			return null
		_clip(p, r)
		_frame_point(p, side, r * SPRIG_FRAME, 0.2)
		_cam.near = 0.02
		_cam.attributes = null
		await get_tree().process_frame
		_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img: Image = _vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		# Un rameau trop petit (cône seul) ou trop clairsemé (aiguilles fines) dans l'image agrandit la boule : la plante
		# doit couvrir SPRIG_COVER de sa boîte à l'écran, et cette boîte faire SPRIG_SPAN du diamètre de la boule.
		var used: Rect2i = img.get_used_rect()
		var span: float = maxf(used.size.x, used.size.y) / (2.0 * SPRIG_PX / SPRIG_FRAME)
		var cover: float = _opaque(img) / maxf(1.0, float(used.size.x * used.size.y))
		if OS.get_environment("DENDRO_RAMEAUX_DEBUG") != "":
			print("[rameaux]   %s essai %d : r %.2f m, étendue %.2f, couverture %.2f" % [organ, attempt, r, span, cover])
		# Le meilleur essai : le seuil le moins bien tenu, rapporté à sa valeur.
		var score: float = minf(cover / SPRIG_COVER, span / SPRIG_SPAN)
		if score > best_score:
			best_score = score
			best = img
		if score >= 1.0:
			break
		grow *= SPRIG_GROW
	return _finish(best) if best_score >= SPRIG_ACCEPT else null


static func _opaque(img: Image) -> float:
	var n: int = 0
	for y: int in range(0, img.get_height(), 2):
		for x: int in range(0, img.get_width(), 2):
			if img.get_pixel(x, y).a > 0.5:
				n += 4
	return float(n)


## Recadré sur la plante, le fondu peint de la galerie (GalleryThumbs._paint), posé au centre d'un carré transparent.
static func _finish(raw: Image) -> Image:
	var used: Rect2i = raw.get_used_rect()
	if used.size.x > 2 and used.size.y > 2:
		raw = raw.get_region(used)
	GalleryThumbs._paint(raw)
	var box: float = SPRIG_OUT * 0.92
	var k: float = minf(box / raw.get_width(), box / raw.get_height())
	var w: int = maxi(1, roundi(raw.get_width() * k))
	var h: int = maxi(1, roundi(raw.get_height() * k))
	raw.resize(w, h, Image.INTERPOLATE_LANCZOS)
	var img: Image = Image.create_empty(SPRIG_OUT, SPRIG_OUT, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.blend_rect(raw, Rect2i(Vector2i.ZERO, raw.get_size()), Vector2i((SPRIG_OUT - w) / 2, (SPRIG_OUT - h) / 2))
	return img


## Ne garde de la plante que ce qui est à moins de `r` de `c` (repère de l'hôte).
func _clip(c: Vector3, r: float) -> void:
	for mi: MeshInstance3D in [_host.wood_mi, _host.leaf_mi, _host.flower_mi]:
		if mi.mesh is ArrayMesh:
			mi.mesh = _clip_mesh(mi.mesh as ArrayMesh, mi.transform.affine_inverse() * c, r)
	_host.buds.visible = false
	var mmis: Array = []
	if _host.foliage != null:
		mmis.append(_host.foliage.cards_mmi)
		mmis.append(_host.foliage.twigs_mmi)
	for n: Node in _host.flowers.get_children():
		if n is MultiMeshInstance3D:
			mmis.append(n)
	for mmi: MultiMeshInstance3D in mmis:
		var mm: MultiMesh = mmi.multimesh
		if mm == null:
			continue
		var lc: Vector3 = mmi.global_transform.affine_inverse() * (_host.global_transform * c)
		var n: int = mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
		for i: int in n:
			var xf: Transform3D = mm.get_instance_transform(i)
			if (xf.origin + xf.basis.y * 0.5).distance_to(lc) > r:
				mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), xf.origin))


## Les triangles dont le centre est à moins de `r` de `c`.
static func _clip_mesh(m: ArrayMesh, c: Vector3, r: float) -> ArrayMesh:
	var out: ArrayMesh = ArrayMesh.new()
	for s: int in m.get_surface_count():
		var arr: Array = m.surface_get_arrays(s)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if idx.is_empty():
			idx.resize(v.size())
			for i: int in v.size():
				idx[i] = i
		var keep: PackedInt32Array = PackedInt32Array()
		for t: int in range(0, idx.size() - 2, 3):
			if ((v[idx[t]] + v[idx[t + 1]] + v[idx[t + 2]]) / 3.0).distance_to(c) <= r:
				keep.append_array([idx[t], idx[t + 1], idx[t + 2]])
		if keep.is_empty():
			continue
		arr[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(m.surface_get_primitive_type(s), arr)
		out.surface_set_material(out.get_surface_count() - 1, m.surface_get_material(s))
	return out
