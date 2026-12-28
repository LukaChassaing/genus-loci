class_name PlantNetViews
extends Node
## Vues par organe de chaque plante du registre, pour le banc Pl@ntNet (scripts/banc_plantnet.py) : port, feuille,
## écorce, fleur, fruit. Lancé hors des tests par `scripts/vues_plantnet.sh` (scène `plantnet_vues.tscn`, fenêtre
## réelle : en mode sans écran, rien n'est dessiné).
##
## Chaque plante pousse sur le sol par défaut, graine BotanyPlates.SEED, comme la galerie (GalleryThumbs) ; un arbre
## (feuillu, fruitier, résineux) pousse ARBRE_ANS ans (60, ou DENDRO_PLANTNET_ANS) : forme adulte de la couronne,
## écorce passée au stade adulte ;
## les autres BotanyPlates.YEARS. Une plante dont le tronc meurt dehors repousse sous la serre tropicale.
## Graine (plantes dont la graine est décrite, SeedLook) : une poignée tombée au sol, terre et herbe (SeedView),
## loin de la plante, vue d'en haut à environ 60°, le cadre 1,3 fois plus large que la poignée.
## Dates : port, feuille et écorce le jour BotanyPlates.DOY (juillet) ; rameau (arbres seulement : le rameau d'hiver,
## nu chez un feuillu) le jour HIVER_JOUR de l'année qui suit ; fleur le jour des ANNEES_FLEUR dernières années
## où la densité de fleurs est la plus forte, fruit celui où la densité de fruits, pondérée par leur maturité, l'est ; graine le
## premier jour où le mode libre montre sa vue Graine (OrganViews.seasonal : fruits mûrs). Une planche de potager n'a que
## son port, au jour où ses plantes sont les plus hautes.
##
## Rendu : PlantMount (le moteur des vignettes de l'atelier) avec le feuillage HD du mode libre, en plein air, sans le fondu peint des planches, car
## Pl@ntNet est entraîné sur des photos : ciel, sol herbeux, soleil à ombres portées, occlusion ambiante. Port : au
## grand-angle (PORT_FOV), objectif à hauteur d'yeux (OEIL_M), la plante remplit l'image. Gros plans (GROS_PLAN_FOV) :
## la caméra vise, du côté éclairé, le point de l'organe le plus en dehors du houppier (fleur, fruit : le plus
## en dehors que rien ne cache, voir OrganViews.visible_point, le même choix que les vues Fleur et Fruit du mode libre ; fruits à l'aisselle des feuilles : la pousse qui les porte,
## dans un cadre de 1,5 longueur de feuille) ; le cadre fait 2,5 longueurs
## de feuille (feuille), 3 (fleur, fruit), 4 (rameau : l'extrémité du bois la plus en dehors) ou un peu plus que le diamètre du tronc (écorce, à 1,30 m). Rien n'est
## propre à une espèce.
##
## Sortie : <DENDRO_PLANTNET_OUT>/<id>_<organe>.jpg (JPEG 90 %, PX de côté) et vues.tsv (id, nom latin, catégorie,
## organe, âge, jour de l'année, fichier). Variables : DENDRO_PLANTNET_OUT (dossier absolu, obligatoire),
## DENDRO_PLANTNET_IDS=id1,id2 (une partie seulement), DENDRO_PLANTNET_ORGANES=graine,rameau (ces organes seulement), DENDRO_PLANTNET_ANS (âge des arbres), DENDRO_PLANTNET_VUES=N (N vues
## par gros plan, défaut 1 : la caméra tourne autour de la plante de -ECART_DEG à +ECART_DEG par rapport au côté
## éclairé et vise à chaque fois un autre organe ; fichiers <id>_<organe>_<k>.jpg, colonne « vue » = k ; le port
## reste unique). Une plante déjà dans vues.tsv est sautée (reprise).

const PX: int = 1024
var ARBRE_ANS: int = int(OS.get_environment("DENDRO_PLANTNET_ANS")) if OS.get_environment("DENDRO_PLANTNET_ANS") != "" else 60
const ARBRES: Array[String] = ["Feuillus", "Fruitiers", "Résineux"]
const RENDU: String = "plein-air-v2"
const GROS_PLAN_FOV: float = 32.0   # degrés, vues rapprochées
const PORT_FOV: float = 60.0       # degrés, à peu près le grand-angle d'un téléphone [à sourcer]
const OEIL_M: float = 1.6          # hauteur de l'objectif pour le port (m)
const ECART_DEG: float = 60.0      # écart des vues multiples de part et d'autre du côté éclairé
## Vue « rameau » sur un bourgeon : net jusqu'à RAMEAU_NET cadres derrière le bourgeon visé, flou au-delà, comme
## l'arrière-plan d'un gros plan pris au téléphone.
const RAMEAU_NET: float = 0.5
## Éclairage des vues (le même pour toutes les espèces) : DENDRO_PLANTNET_AMBIANT / _EXPOSITION pour un essai.
var AMBIANT: float = float(OS.get_environment("DENDRO_PLANTNET_AMBIANT")) if OS.get_environment("DENDRO_PLANTNET_AMBIANT") != "" else 0.3
var EXPOSITION: float = float(OS.get_environment("DENDRO_PLANTNET_EXPOSITION")) if OS.get_environment("DENDRO_PLANTNET_EXPOSITION") != "" else 1.1
## Années parcourues pour le jour des fleurs et des fruits (la plus belle floraison, la plus belle récolte).
const ANNEES_FLEUR: int = 3
const HIVER_JOUR: int = 15         # jour de l'année de la vue d'hiver des arbres (rameau nu, mi-janvier)
## Vue feuille : rayon de la sphère gardée autour de la carte visée et largeur du cadre, en côtés de carte (une carte
## couvre `cluster_size_leaves` longueurs de feuille) ; la carte doit faire face à la caméra (FEUILLE_FACE, cosinus).
## Le gros plan dans le houppier entier (2,5 longueurs de feuille) montrait une masse de feuillage, la feuille visée
## souvent cachée.
const FEUILLE_RAYON: float = 0.6
const FEUILLE_CADRE: float = 1.1
const FEUILLE_FACE: float = 0.3
var VUES: int = maxi(1, int(OS.get_environment("DENDRO_PLANTNET_VUES"))) if OS.get_environment("DENDRO_PLANTNET_VUES") != "" else 1
## Vues tirées au hasard (DENDRO_PLANTNET_ALEA=1) : pour juger le modèle et non une vue choisie, chaque gros plan prend
## un angle autour de la plante (dans ±ECART_DEG du côté éclairé), une hauteur de caméra (ALEA_HAUT) et un cadre
## (ALEA_CADRE fois le cadre de l'organe) tirés d'un hachage de l'espèce, de l'organe, de la vue et de la graine :
## reproductibles, les mêmes pour toutes les espèces. DENDRO_PLANTNET_GRAINE=N fait pousser l'arbre d'une autre graine
## (défaut BotanyPlates.SEED) : une autre couronne, d'autres bouquets.
var ALEA: bool = OS.get_environment("DENDRO_PLANTNET_ALEA") != ""
var GRAINE: int = int(OS.get_environment("DENDRO_PLANTNET_GRAINE")) if OS.get_environment("DENDRO_PLANTNET_GRAINE") != "" else BotanyPlates.SEED
const ALEA_HAUT: Vector2 = Vector2(-0.15, 0.6)
const ALEA_CADRE: Vector2 = Vector2(0.8, 1.4)

var _vp: SubViewport
var _host: PlantMount
var _cam: Camera3D
var _sun: DirectionalLight3D
var _seeds: SeedView


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("[plantnet] il faut une fenêtre : rien n'est dessiné sans écran")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _build_viewport() -> void:
	_vp = SubViewport.new()
	_vp.size = Vector2i(PX, PX)
	_vp.transparent_bg = false
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	_host = PlantMount.new()
	_host.use_hd_foliage()  # la couronne du mode libre, pas les cartes plates des vignettes
	_vp.add_child(_host)
	# Plein air, comme une photo : ciel, sol herbeux, soleil qui porte des ombres (la couronne prend du volume),
	# occlusion ambiante à l'écran ; la lumière du ciel éclaire les ombres.
	var env: WorldEnvironment = WorldEnvironment.new()
	var e: Environment = Environment.new()
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.36, 0.52, 0.78)
	sky_mat.sky_horizon_color = Color(0.72, 0.78, 0.84)
	sky_mat.ground_horizon_color = Color(0.62, 0.64, 0.58)
	sky_mat.ground_bottom_color = Color(0.30, 0.32, 0.24)
	var sky: Sky = Sky.new()
	sky.sky_material = sky_mat
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	# Lumière du ciel presque neutre, comme après la balance des blancs d'un appareil photo (le ciel procédural,
	# très bleu, bleuissait le vert des couronnes), et exposition un peu relevée.
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.90, 0.92, 0.95)
	# Ombres plus franches (lumière du ciel 0,55 -> AMBIANT, rendu ACES) : le contraste des vues valait 0,07 à 0,15
	# contre ~0,20 sur les photos de référence (scripts/banc_reference.py, fleurs de 5 espèces, 2026-12-28).
	e.ambient_light_energy = AMBIANT
	e.tonemap_exposure = EXPOSITION
	e.ssao_enabled = true
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.environment = e
	_host.add_child(env)
	_sun = DirectionalLight3D.new()
	_sun.light_color = Color(1.0, 0.97, 0.92)
	_sun.light_energy = 1.6
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 120.0
	_sun.rotation_degrees = Vector3(-42.0, -35.0, 0.0)
	_host.add_child(_sun)
	var ground: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(400.0, 400.0)
	ground.mesh = plane
	var gm: StandardMaterial3D = StandardMaterial3D.new()
	gm.albedo_color = Color(0.30, 0.38, 0.18)
	gm.roughness = 1.0
	ground.material_override = gm
	ground.position.y = -0.01
	_vp.add_child(ground)  # hors de PlantMount : il n'entre pas dans la boîte de la plante
	_seeds = SeedView.new()
	_seeds.position = Vector3(150.0, 0.0, 150.0)  # loin de la plante, sur sa feuille de papier
	_vp.add_child(_seeds)
	_cam = Camera3D.new()
	_cam.fov = GROS_PLAN_FOV
	_cam.near = 0.02
	_host.add_child(_cam)


func _run() -> void:
	var out: String = OS.get_environment("DENDRO_PLANTNET_OUT")
	if out == "":
		printerr("[plantnet] DENDRO_PLANTNET_OUT manque")
		get_tree().quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out)
	_build_viewport()
	var reg: TreeSim = TreeSim.new()
	var ids: PackedStringArray = reg.get_species_ids()
	var latin: PackedStringArray = reg.get_species_names()
	var cats: PackedStringArray = reg.get_species_categories()
	var only: String = OS.get_environment("DENDRO_PLANTNET_IDS")
	var todo: PackedStringArray = ids if only == "" else PackedStringArray(only.split(",", false))
	# Reprise : les plantes déjà dans vues.tsv sont sautées (effacer le dossier pour tout refaire).
	var path: String = out.path_join("vues.tsv")
	var seen: Dictionary = {}
	var tsv: FileAccess
	if FileAccess.file_exists(path):
		for line: String in FileAccess.get_file_as_string(path).split("\n", false).slice(1):
			seen[line.get_slice("\t", 0)] = true
		tsv = FileAccess.open(path, FileAccess.READ_WRITE)
		tsv.seek_end()
	else:
		tsv = FileAccess.open(path, FileAccess.WRITE)
		tsv.store_line("id\tlatin\tcategorie\torgane\tage\tjour\tfichier\trendu\tvue")
	var t0: int = Time.get_ticks_msec()
	var n: int = 0
	for id: String in todo:
		var idx: int = reg.find_species(id)
		if idx < 0:
			printerr("[plantnet] espèce inconnue : %s" % id)
			continue
		n += 1
		if seen.has(id):
			continue
		var t1: int = Time.get_ticks_msec()
		var cat: String = cats[idx]
		var rows: Array = await _species_views(reg, idx, id, cat, out)
		for r: Array in rows:
			tsv.store_line("\t".join(PackedStringArray([id, latin[idx], cat, r[0], str(r[1]), str(r[2]), r[3], RENDU + ("-alea-g%d" % GRAINE if ALEA else ""), str(r[4])])))
		tsv.flush()
		print("[plantnet] %3d/%d %s (%.0f s) : %s" % [n, todo.size(), id, (Time.get_ticks_msec() - t1) / 1000.0,
			", ".join(PackedStringArray(rows.map(func(r: Array) -> String: return r[0])))])
	tsv.close()
	print("[plantnet] %d plantes en %.0f s" % [n, (Time.get_ticks_msec() - t0) / 1000.0])
	get_tree().quit()


## Les vues d'une espèce : [[organe, âge, jour, fichier, vue]].
func _species_views(reg: TreeSim, idx: int, id: String, cat: String, out: String) -> Array:
	var rows: Array = []
	var years: int = ARBRE_ANS if cat in ARBRES else BotanyPlates.YEARS
	var probe: TreeSim = _new_sim(reg, idx, false)
	if probe.is_bed():
		var day: int = GalleryThumbs.bed_peak_day(reg, idx)
		await _advance(probe, day)
		for f: Array in await _shoot(probe, "port", id, out):
			rows.append(["port", 0, day % 365, f[0], f[1]])
		return rows
	# Le tronc meurt-il dehors avant l'âge des vues ? Alors elle pousse sous la serre tropicale.
	await _advance(probe, years * 365)
	var warm: bool = not bool(probe.get_vitality().get("trunk_alive", true))
	if warm:
		probe = _new_sim(reg, idx, true)
		await _advance(probe, years * 365)
	# Arbre de vie courte (le pêcher meurt vers 20 ans) : plus jeune, de moitié en moitié, jusqu'à 5 ans.
	while years > 5 and not bool(probe.get_vitality().get("trunk_alive", true)):
		years = maxi(5, years / 2)
		probe = _new_sim(reg, idx, warm)
		await _advance(probe, years * 365)
	var best_f: float = 0.0
	var best_r: float = 0.0
	var day_f: int = -1
	var day_r: int = -1
	var day_g: int = -1
	var has_seed: bool = not (probe.get_floral_traits().get("seed", {}) as Dictionary).is_empty()
	while true:
		# Les ANNEES_FLEUR dernières années : jours de la plus forte densité de fleurs et de fruits (comme un photographe
		# attend une belle floraison : la dernière année seule tombait sur une année creuse du pommier, qui alterne).
		best_f = 0.0
		best_r = 0.0
		day_f = -1
		day_r = -1
		# Graine : le premier jour où le mode libre montre sa vue Graine (fruits mûrs, OrganViews.seasonal).
		day_g = -1
		var ground: Dictionary = {}
		for d: int in range(1, 365 * ANNEES_FLEUR + 1):
			probe.advance_days(1.0)
			if day_g < 0 and bool(OrganViews.seasonal(probe, ground, has_seed)["graine"]):
				day_g = d
			if probe.get_flower_density() > best_f + 1e-4:
				best_f = probe.get_flower_density()
				day_f = d
			# Fruits nombreux et mûrs : la densité pondérée par la maturité.
			var fr: float = probe.get_fruit_density() * (0.2 + 0.8 * probe.get_fruit_ripeness())
			if fr > best_r + 1e-4:
				best_r = fr
				day_r = d
			if d % 30 == 0:
				await get_tree().process_frame
		# Un fruitier qui ne fleurit plus à cet âge (déclin) : plus jeune, de moitié en moitié.
		if day_f > 0 or day_r > 0 or cat != "Fruitiers" or years <= 5:
			break
		years = maxi(5, years / 2)
		probe = _new_sim(reg, idx, warm)
		await _advance(probe, years * 365)
	var shots: Array = [[BotanyPlates.DOY, "port"], [BotanyPlates.DOY, "feuille"]]
	if cat in ARBRES:
		shots.append([BotanyPlates.DOY, "ecorce"])
		shots.append([HIVER_JOUR, "rameau"])
	if day_f > 0:
		shots.append([day_f, "fleur"])
	if day_r > 0:
		shots.append([day_r, "fruit"])
	if day_g > 0:
		shots.append([day_g, "graine"])
	var organes: String = OS.get_environment("DENDRO_PLANTNET_ORGANES")
	if organes != "":
		shots = shots.filter(func(s: Array) -> bool: return s[1] in organes.split(","))
	shots.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var t: TreeSim = _new_sim(reg, idx, warm)
	var done: int = 0
	for s: Array in shots:
		var target: int = years * 365 + int(s[0])
		await _advance(t, target - done)
		done = target
		for f: Array in await _shoot(t, s[1], id, out):
			rows.append([s[1], years + int(s[0]) / 365, int(s[0]) % 365, f[0], f[1]])
	return rows


func _new_sim(reg: TreeSim, idx: int, warm: bool) -> TreeSim:
	var t: TreeSim = TreeSim.new()
	t.set_soil(reg.get_soil())
	t.set_species(idx)
	t.reset(GRAINE)
	if warm:
		var sp: Array = GreenhouseSpaces.SPACES[GreenhouseSpaces.SPACES.size() - 1]
		t.set_greenhouse_watered(float(sp[2]), float(sp[3]), float(sp[4]), GreenhouseSpaces.IRRIGATION)
	return t


func _advance(t: TreeSim, days: int) -> void:
	while days > 0:
		var step: int = mini(days, 365)
		t.advance_days(float(step))
		days -= step
		await get_tree().process_frame


## Monte la plante, cadre l'organe et enregistre ses vues : [[fichier, vue]] (vide quand l'organe n'est pas visible).
func _shoot(t: TreeSim, organ: String, id: String, out: String) -> Array:
	var box: AABB = _host.mount(t, organ == "port")
	var show_flowers: bool = organ in ["port", "fleur", "fruit"]
	_host.flower_mi.visible = show_flowers
	_host.flowers.visible = show_flowers
	_host.leaf_mi.visible = organ != "ecorce"
	_host.foliage.visible = organ != "ecorce"
	# Direction d'où vient la lumière, à l'horizontale : la caméra se place de ce côté (à ±ECART_DEG près).
	var l: Vector3 = _sun.global_transform.basis.z
	var lit: Vector3 = Vector3(l.x, 0.0, l.z).normalized()
	var n: int = 1 if organ == "port" else VUES
	var shots: Array = []
	await get_tree().process_frame  # FlowerView remplit ses fleurs et fruits 3D dans _process
	for k: int in n:
		var off: float = 0.0 if n == 1 else ECART_DEG * (2.0 * k / (n - 1) - 1.0)
		# Tirages de la vue (ALEA) : 0..1, reproductibles.
		var ra: Array[float] = []
		for j: int in 3:
			ra.append(float(hash("%s|%s|%d|%d|%d" % [id, organ, k, GRAINE, j]) & 0xFFFFFF) / float(0xFFFFFF))
		if ALEA and organ != "port":
			off = ECART_DEG * (2.0 * ra[0] - 1.0)
		var cam_up: float = lerpf(ALEA_HAUT.x, ALEA_HAUT.y, ra[1]) if ALEA else 0.2
		var zoom: float = lerpf(ALEA_CADRE.x, ALEA_CADRE.y, ra[2]) if ALEA else 1.0
		var side: Vector3 = lit.rotated(Vector3.UP, deg_to_rad(off))
		_cam.near = 0.05
		_cam.attributes = null
		_sun.directional_shadow_max_distance = 120.0
		_sun.light_energy = 1.6
		_sun.shadow_bias = 0.1
		_sun.shadow_normal_bias = 2.0
		match organ:
			"graine":
				var look: Dictionary = t.get_floral_traits().get("seed", {})
				var sb: AABB = _seeds.build(look, k, t.get_floral_traits().get("husk", {}))
				if sb.size == Vector3.ZERO:
					return shots
				for i: int in 4:
					await get_tree().process_frame  # la carte de relief (bruit) se calcule en tâche de fond
				var sl: float = float(look["length_m"])
				_cam.near = sl * 0.5
				_sun.directional_shadow_max_distance = sl * 60.0
				_sun.light_energy = 1.3
				_sun.shadow_bias = 0.002  # à l'échelle du millimètre, le décalage par défaut efface les ombres
				_sun.shadow_normal_bias = 0.0
				_frame_point(_seeds.position + sb.get_center(), side, maxf(maxf(sb.size.x, sb.size.z) * 1.3, sl * 3.0), 1.6)
			"port":
				_frame_box(box, side)
			"ecorce":
				var d_m: float = t.get_trunk_diameter_cm() / 100.0
				if d_m < 0.03:
					return shots
				var y: float = minf(1.3, box.size.y * 0.25)
				var w: float = clampf(d_m * 1.4, 0.12, 1.2)
				var ax: Vector3 = _trunk_axis(y, d_m)
				_frame_point(ax + side * d_m * 0.5, side, w, 0.0)
			"rameau":
				# Espèce aux bourgeons d'hiver décrits (BudView) : gros plan sur un bourgeon terminal que rien ne cache,
				# comme les fleurs (OrganViews.visible_point), cadre OrganViews.RAMEAU_FRAME (celui de la vue Rameau du
				# mode libre). Sinon : l'extrémité du bois la plus en dehors du houppier, le cadre recule d'un quart vers
				# l'intérieur pour que le rameau le traverse.
				var p: Variant = null
				var w: float = clampf(t.get_leaf_length_m() * 4.0, 0.15, 0.5)
				var up: float = 0.25
				if _host.buds.counts.x > 0:
					w = OrganViews.RAMEAU_FRAME
					up = OrganViews.RAMEAU_UP
					var lo: float = box.position.y + box.size.y * (0.3 if box.size.y > 2.0 else 0.0)
					var hi: float = box.position.y + box.size.y * (0.85 if box.size.y > 2.0 else 1.0)
					var dist: float = w * 0.5 / tan(deg_to_rad(GROS_PLAN_FOV * 0.5))
					p = OrganViews.visible_point(_host, OrganViews.profile_tips(_host.buds, side), lo, hi, side, dist, up)
				else:
					p = _outer_point(OrganViews.mesh_points(_host.wood_mi.mesh, 0), box, side)
					if p != null:
						p = (p as Vector3) - side * w * 0.25
				if p == null:
					return shots
				_frame_point(p, side, w, up)
				if _host.buds.counts.x > 0:
					# Gros plan au téléphone : le bourgeon net, le reste du houppier flou derrière.
					var ca: CameraAttributesPractical = CameraAttributesPractical.new()
					ca.dof_blur_far_enabled = true
					ca.dof_blur_far_distance = _cam.position.distance_to(p) + w * RAMEAU_NET
					ca.dof_blur_far_transition = w
					ca.dof_blur_amount = 0.2
					_cam.attributes = ca
			"feuille":
				# Une feuille cueillie du regard : la carte de feuilles la plus en dehors, tournée vers la caméra, dans
				# le haut du houppier ; seul son rameau est gardé (une sphère autour d'elle, _clip, comme les rameaux de la
				# galerie), le reste du houppier ne cache plus rien. La vue suivante remonte la plante entière.
				if k > 0:
					_host.mount(t, false)
					_host.flower_mi.visible = false
					_host.flowers.visible = false
					await get_tree().process_frame
				var pick: Variant = _leaf_card(box, side)
				if pick == null:
					return shots
				var cs: float = pick[1]
				_clip(pick[0], cs * FEUILLE_RAYON)
				_frame_point(pick[0], side, cs * FEUILLE_CADRE, 0.25)
			"fleur", "fruit":
				# Le même choix que les vues Fleur et Fruit du mode libre (OrganViews).
				var want: bool = organ == "fruit"
				var w: float = OrganViews.blossom_frame(t, want) * zoom
				var lo: float = box.position.y + box.size.y * (0.3 if box.size.y > 2.0 else 0.0)
				var hi: float = box.position.y + box.size.y * (0.85 if box.size.y > 2.0 else 1.0)
				var dist: float = w * 0.5 / tan(deg_to_rad(GROS_PLAN_FOV * 0.5))
				var p: Variant = OrganViews.visible_point(_host, OrganViews.blossom_points(_host, t, want), lo, hi, side, dist, cam_up, w * 0.25)
				if p == null:
					return shots
				_frame_point(p, side, w, cam_up)
				# Comme une photo de fleur ou de fruit : net sur l'organe, l'arrière-plan flou (net partout, le bouquet se
				# perdait dans le feuillage).
				var cf: CameraAttributesPractical = CameraAttributesPractical.new()
				cf.dof_blur_far_enabled = true
				cf.dof_blur_far_distance = _cam.position.distance_to(p) + w * 0.5
				cf.dof_blur_far_transition = w
				cf.dof_blur_amount = 0.15
				_cam.attributes = cf
		await get_tree().process_frame  # FlowerView met ses instances à jour dans _process
		_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img: Image = _vp.get_texture().get_image()
		var name: String = "%s_%s.jpg" % [id, organ] if n == 1 else "%s_%s_%d.jpg" % [id, organ, k]
		img.save_jpg(out.path_join(name), 0.9)
		shots.append([name, k])
	return shots


func _frame_box(box: AABB, side: Vector3) -> void:
	# Comme une photo de port prise au téléphone : champ large (PORT_FOV), objectif à hauteur d'yeux (OEIL_M, ou au
	# centre de la plante si elle est plus basse), la plante remplit l'image carrée à 5 % près.
	_cam.fov = PORT_FOV
	var c: Vector3 = box.get_center()
	var wide: float = maxf(box.size.x, box.size.z)
	var half: float = maxf(maxf(box.size.y, wide) * 0.525, 0.05)
	var dist: float = half / tan(deg_to_rad(_cam.fov * 0.5)) + wide * 0.25
	var eye: Vector3 = c + side * dist
	eye.y = minf(OEIL_M, c.y)
	_cam.position = eye
	_cam.look_at(c, Vector3.UP)


## Caméra à l'extérieur de `p`, du côté `side`, relevée de `up`, cadre de `w` mètres de large.
func _frame_point(p: Vector3, side: Vector3, w: float, up: float) -> void:
	_cam.fov = GROS_PLAN_FOV
	_cam.position = _eye(p, side, w, up)
	_cam.look_at(p, Vector3.UP)


static func _eye(p: Vector3, side: Vector3, w: float, up: float) -> Vector3:
	var dist: float = w * 0.5 / tan(deg_to_rad(GROS_PLAN_FOV * 0.5))
	return p + (side + Vector3(0, up, 0)).normalized() * dist


## Centre du tronc à la hauteur `y` : moyenne des sommets de l'anneau du bois le plus proche de `y`, près du pied
## (les anneaux du tronc sont espacés de plusieurs décimètres).
func _trunk_axis(y: float, d_m: float) -> Vector3:
	var near: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in OrganViews.mesh_points(_host.wood_mi.mesh, 0):
		if Vector2(p.x, p.z).length() < d_m * 1.5 + 0.3:
			near.append(p)
	var best: float = INF
	for p: Vector3 in near:
		best = minf(best, absf(p.y - y))
	var sum: Vector3 = Vector3.ZERO
	var n: int = 0
	for p: Vector3 in near:
		if absf(p.y - y) < best + 0.02:
			sum += p
			n += 1
	return Vector3(sum.x / n, y, sum.z / n) if n > 0 else Vector3(0.0, y, 0.0)


func _leaf_points() -> PackedVector3Array:
	return OrganViews.mesh_points(_host.leaf_mi.mesh)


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


## La carte de feuilles du feuillage HD la plus en dehors vers `side`, face tournée vers lui, entre 30 et 85 % de la
## hauteur (toute la hauteur d'une plante basse) : [centre de ses feuilles, côté de la carte], ou null.
func _leaf_card(box: AABB, side: Vector3) -> Variant:
	if _host.foliage == null or _host.foliage.cards_mmi.multimesh == null:
		return null
	var mmi: MultiMeshInstance3D = _host.foliage.cards_mmi
	var mm: MultiMesh = mmi.multimesh
	var lo: float = box.position.y + box.size.y * (0.3 if box.size.y > 2.0 else 0.0)
	var hi: float = box.position.y + box.size.y * (0.85 if box.size.y > 2.0 else 1.0)
	var n: int = mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
	var best: float = -INF
	var res: Variant = null
	for i: int in n:
		var xf: Transform3D = mmi.global_transform * mm.get_instance_transform(i)
		var s: float = xf.basis.x.length()
		if s <= 0.0:
			continue
		var c: Vector3 = xf.origin + xf.basis.y * 0.55
		if c.y < lo or c.y > hi or (xf.basis.z / s).dot(side) < FEUILLE_FACE:
			continue
		var d: float = c.dot(side)
		if d > best:
			best = d
			res = [c, s]
	return res


## Le point le plus avancé vers `side` parmi ceux de la moitié haute du houppier (toute la hauteur pour une plante
## basse) ; null s'il n'y en a pas.
static func _outer_point(pts: PackedVector3Array, box: AABB, side: Vector3) -> Variant:
	if pts.is_empty():
		return null
	var lo: float = box.position.y + box.size.y * (0.3 if box.size.y > 2.0 else 0.0)
	var hi: float = box.position.y + box.size.y * (0.85 if box.size.y > 2.0 else 1.0)
	var best: float = -INF
	var bp: Variant = null
	for p: Vector3 in pts:
		if p.y < lo or p.y > hi:
			continue
		var s: float = p.dot(side)
		if s > best:
			best = s
			bp = p
	return bp
