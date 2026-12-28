class_name ProcTextures
extends RefCounted
## Procedurally generated textures and materials (no files on disk). Everything is generated once at startup.

## Share of an obovate leaflet's length drawn out into its acuminate tip (horse chestnut).
const OBOVATE_TIP: float = 0.15
## Teeth along an obovate leaflet (doubly serrate: every other tooth smaller), deep enough to show in a close-up
## (the entire lobes of Manihot are what Pl@ntNet confused it with).
const OBOVATE_TEETH: float = 24.0
## Palmately compound leaves (horse chestnut): leaves painted per shoot (two opposite pairs) and leaflet length
## relative to a simple blade of the same leaf length. The middle leaflet is the leaf length (LeafTraits.length_cm is
## the terminal leaflet); at 7 leaves and scale 1 the shoot read as a rosette of small hands (Manihot on Pl@ntNet).
const COMPOUND_LEAVES: int = 4
const LEAFLET_SCALE: float = 1.25
## Common petiole of a compound leaf, in leaflet lengths: 7-20 cm for leaflets of (8)10-20(25) cm
## [bfbi_leaflet_length]; at 0.06 the leaves met at the shoot tip in one disc.
const COMPOUND_PETIOLE: float = 0.6
## Odd-pinnate leaves (ash, walnut): leaves per painted shoot, default leaflet width / length, spacing of the pairs
## along the rachis (in leaflet lengths) and angle of the leaflets from the rachis.
const PINNATE_LEAVES: int = 3
const PINNATE_ASPECT: float = 0.4
const PINNATE_GAP: float = 0.62
const PINNATE_DEG: float = 62.0
## Palmately lobed blades: angle between the axes of neighbouring lobes and depth of the sinuses (share of the
## lobe's length cut between two lobes, LeafTraits.lobe_depth when the species gives none) and fullness of a lobe
## (exponent of its profile across: below 1 broad and ovate, above 1 narrow and starry, read as Liquidambar).
const PALMATE_SPREAD_DEG: float = 54.0
const PALMATE_DEPTH: float = 0.5
const PALMATE_FULL: float = 0.45
## Odd-pinnate leaves: whole leaf length relative to a simple blade of the same leaf length (the card spans more).
const PINNATE_SCALE: float = 1.6
const LEAF_SIZE: int = 256
const BARK_SIZE: int = 256


## Leaf texture atlas (512 x 256, two square tiles; see the core's leaf mesh conventions):
## * left tile: one leafy shoot - a twig rising from the bottom centre with `leaves` alternate leaves, evenly
##   spaced (`bunching` 0) or crowded at the tip (`bunching` 1, oak), on petioles of `petiole` x the blade
##   length, held forward (`droop` 0) or hanging back along the shoot (`droop` 1, cherry);
## * right tile: a twig spray (a short branchlet with side twigs, same leaf arrangement) for lumped twigs,
##   short shoots and spurs.
## One card spans ~3 leaf lengths, so blades are ~0.3 of a tile. Near-white/grey albedo (vertex colour drives
## the hue); alpha = silhouette. v = 0 at the distal end: twig bases are at the bottom of the image.
## `lobes` > 0 gives lobed oak blades; lobes == 0 gives unlobed ovate-acuminate blades whose margin is toothed
## by `serration` (wild cherry). `length_m` / `width_m` set the blade aspect ratio.
## `axil_fruit` > 0: a fruit of that diameter (in blade lengths) sits in the axil of most leaves (sessile fruits,
## genome `axillary_fruit`); like the blades it is grey, the vertex colour gives it the leaf's hue (a green drupe).
## `leaflets` > 0: palmately compound leaves (horse chestnut): that many unlobed obovate leaflets fanned over about
## 210° from the end of each petiole (drawn from the shoot), `opposite`: leaves in pairs, one each side of the node
## (horse chestnut, maples; HabitTraits::leaves_per_node 2), the middle one as long as the blade, the outer ones about half as long.
## `pinnate` (with `leaflets` > 0): odd-pinnate leaves (ash, walnut): the leaflets in opposite pairs along a rachis
## as long as the blade, one more at its end; the lowest pair smallest. `leaflet_aspect`: leaflet width / length
## (0 = PINNATE_ASPECT). The leaflets are ovate-acuminate, toothed by `serration` like a simple blade.
static func make_leaf_cluster_texture(lobes: int = 10, serration: float = 0.0, length_m: float = 0.10,
		width_m: float = 0.06, leaves: float = 7.0, bunching: float = 0.75, petiole: float = 0.06,
		droop: float = 0.15, palmate: bool = false, tile_px: int = LEAF_SIZE, axil_fruit: float = 0.0,
		leaflets: int = 0, opposite: bool = false, pinnate: bool = false, leaflet_aspect: float = 0.0,
		lobe_depth: float = 0.0, leaf_photo: Image = null) -> ImageTexture:
	var n: int = tile_px
	var cfg: Dictionary = {"lobed": lobes > 0, "serr": serration, "half_w": 0.34, "bend": 0.0, "veins": 5.0,
		"pet": clampf(petiole, 0.02, 0.6), "palmate": palmate and lobes > 0, "nlobes": maxi(lobes, 3),
		"sinus": 1.0 - (lobe_depth if lobe_depth > 0.0 else PALMATE_DEPTH)}
	if palmate and lobes > 0:
		cfg["half_w"] = 0.6
	if lobes <= 0:
		cfg["half_w"] = clampf(0.6 * width_m / maxf(length_m, 0.01), 0.18, 0.40)
		cfg["veins"] = 8.0
	cfg["bend"] = 0.25 * clampf(droop, 0.0, 1.0)
	if leaf_photo != null and lobes <= 0 and leaflets <= 0:
		# Feuille photographiée (godot/art/feuilles/<id>.webp, nervure médiane au centre, pointe en haut) : son contour,
		# ses dents et ses nervures remplacent le limbe peint ; sa luminance rapportée à la moyenne module le gris de
		# l'atlas, la couleur reste celle du moteur (saison, espèce).
		var lum: float = 0.0
		var cnt: int = 0
		for y: int in range(0, leaf_photo.get_height(), 3):
			for x: int in range(0, leaf_photo.get_width(), 3):
				var c: Color = leaf_photo.get_pixel(x, y)
				if c.a > 0.5:
					lum += c.get_luminance()
					cnt += 1
		cfg["photo"] = leaf_photo
		cfg["photo_mean"] = maxf(lum / float(maxi(cnt, 1)), 0.02)
		cfg["half_w"] = 0.5 * float(leaf_photo.get_width()) / float(leaf_photo.get_height())
	var atlas: Image = Image.create_empty(2 * n, n, false, Image.FORMAT_RGBA8)
	for tile: int in 2:
		var data: PackedByteArray = PackedByteArray()
		data.resize(n * n * 4)
		# Background RGB = mid grey so mip-mapping does not bleed black into the silhouette edge.
		for i: int in n * n:
			data[i * 4] = 150
			data[i * 4 + 1] = 150
			data[i * 4 + 2] = 150
			data[i * 4 + 3] = 0
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 20240611 + tile
		var nl: int = clampi(roundi(leaves), 3, 14)
		if leaflets > 0:
			nl = COMPOUND_LEAVES  # a few large compound leaves per shoot, not a rosette of small ones
			cfg["pet"] = COMPOUND_PETIOLE
			if pinnate:
				nl = PINNATE_LEAVES
				cfg["pet"] = 0.0  # the rachis is drawn from the shoot
		var twig_col: Color = Color(0.36, 0.31, 0.25)
		# Twigs: [base, tip, leaves, blade length, side bias]
		var twigs: Array[Array] = []
		if tile == 0:
			twigs.append([Vector2(0.5, 1.0), Vector2(0.52, 0.40), nl, 0.31])
		else:
			# Branchlet with two side twigs (a lumped spray of short shoots).
			twigs.append([Vector2(0.5, 1.0), Vector2(0.47, 0.42), maxi(nl - 2, 3), 0.27])
			twigs.append([Vector2(0.49, 0.80), Vector2(0.20, 0.50), maxi(nl / 2 + 1, 3), 0.25])
			twigs.append([Vector2(0.48, 0.66), Vector2(0.78, 0.40), maxi(nl / 2 + 1, 3), 0.25])
		var blades: Array[Array] = []
		var fruits: Array[Array] = []  # [centre, radius, axis angle]
		var frng: RandomNumberGenerator = RandomNumberGenerator.new()
		frng.seed = 9137 + tile
		for tw: Array in twigs:
			var p0: Vector2 = tw[0]
			var p1: Vector2 = tw[1]
			# The shoot painted in the card: about 4-6 px wide in the 256 px tile, tapering to the tip, so that it
			# survives mip-mapping and alpha testing as a continuous stem (at 2 px it broke into a dotted hairline,
			# read in game as "secondary branches too thin to see"; play test 2026-12-09).
			# Bowed like the thin wood (dendro_core WOOD_BOW): the middle of the shoot offset sideways by about 8 % of
			# its length, to one side or the other (the control point of the quadratic is twice as far out).
			var perp: Vector2 = Vector2(-(p1 - p0).y, (p1 - p0).x)
			var bow: Vector2 = perp * (0.16 * (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(0.6, 1.2))
			var ctl: Vector2 = p0.lerp(p1, 0.5) + bow
			_stalk(data, n, p0, ctl, p1, 0.0115, twig_col, 0.006)
			var cnt: int = tw[2]
			var bl: float = tw[3]
			var side: float = 1.0 if rng.randf() < 0.5 else -1.0
			# Opposite leaves: nodes of two, the pair on both sides at the same point, at the same angle.
			var per: int = 2 if opposite else 1
			var nodes: int = maxi(1, (cnt + per - 1) / per) if opposite else cnt
			var pair_deg: float = 0.0
			for k: int in nodes * per:
				var node: int = k / per
				var last: bool = node == nodes - 1 and not opposite
				var even: float = (float(node) + 0.6) / float(nodes)
				# Tip bunching: positions crowd towards the shoot tip.
				var t: float = 1.0 if last else clampf(1.0 - pow(1.0 - even, 1.0 + 3.5 * bunching), 0.12, 0.97 if not opposite else 0.92)
				# On the bowed shoot, angles taken from its tangent there.
				var at: Vector2 = p0.lerp(ctl, t).lerp(ctl.lerp(p1, t), t)
				var axis: Vector2 = ((ctl - p0) * (1.0 - t) + (p1 - ctl) * t).normalized()
				# Angle from the shoot axis: forward near the tip, wider (and hanging, with droop) lower down.
				var a_deg: float = lerpf(30.0, 62.0, 1.0 - t) + droop * lerpf(25.0, 70.0, 1.0 - t) + rng.randf_range(-12.0, 12.0)
				if last:
					a_deg = rng.randf_range(-8.0, 8.0) + droop * 25.0
				if opposite:
					if k % per == 0:
						pair_deg = a_deg
					a_deg = pair_deg + rng.randf_range(-6.0, 6.0)
				var ang: float = atan2(axis.x, -axis.y) + side * deg_to_rad(a_deg)
				side = -side
				# Blades seen at varied angles: foreshortened length/width; younger (distal) blades a bit smaller
				# on evenly leaved shoots.
				var ln: float = bl * rng.randf_range(0.82, 1.06) * lerpf(1.0, 0.85, t * (1.0 - bunching))
				var ws: float = rng.randf_range(0.78, 1.04)
				var dirv: Vector2 = Vector2(sin(ang), -cos(ang))
				var o: Vector2 = at + dirv * (ln * cfg["pet"])
				blades.append([o.x, o.y, ang, ln, rng.randf_range(0.70, 0.98), ws, at])
				# A fruit in the axil (between the petiole and the shoot, towards the tip), on most leaves but the last.
				if axil_fruit > 0.0 and not last and frng.randf() < 0.75:
					var rad: float = 0.5 * axil_fruit * bl * frng.randf_range(0.85, 1.1)
					var bis: Vector2 = (axis + dirv).normalized()
					fruits.append([at + bis * rad * 1.15, rad, ang])
		# Lower blades first so the distal ones overlap them.
		blades.sort_custom(func(x: Array, y: Array) -> bool: return x[1] > y[1])
		for lf: Array in blades:
			if leaflets > 0 and pinnate:
				_paint_pinnate(data, n, lf, leaflets, cfg, leaflet_aspect if leaflet_aspect > 0.0 else PINNATE_ASPECT)
			elif leaflets > 0:
				# The common petiole, from the shoot to where the leaflets fan out.
				var pa: Vector2 = lf[6]
				var po: Vector2 = Vector2(lf[0], lf[1])
				_stalk(data, n, pa, pa.lerp(po, 0.5), po, 0.0045, Color(0.52, 0.56, 0.36), 0.0035)
				var lcfg: Dictionary = cfg.duplicate()
				lcfg["pet"] = 0.04  # leaflets nearly sessile on the end of the petiole
				lcfg["obovate"] = true
				lcfg["veins"] = 16.0  # many straight, parallel lateral veins
				lcfg["midrib"] = 1.05
				var nlf: int = maxi(leaflets, 3)
				var mid: float = 0.5 * float(nlf - 1)
				var fan: float = deg_to_rad(210.0) / float(nlf - 1)
				# Outer leaflets first, the middle one on top.
				var order: Array = range(nlf)
				order.sort_custom(func(a: int, b: int) -> bool: return absf(a - mid) > absf(b - mid))
				for i: int in order:
					var k: float = absf(float(i) - mid) / maxf(mid, 1.0)
					var f: float = 1.0 - 0.55 * pow(k, 1.5)
					_paint_leaf(data, n, lf[0], lf[1], float(lf[2]) + (float(i) - mid) * fan, float(lf[3]) * f * LEAFLET_SCALE, lf[4], lcfg, lf[5])
			else:
				_paint_leaf(data, n, lf[0], lf[1], lf[2], lf[3], lf[4], cfg, lf[5])
		for f: Array in fruits:
			_paint_drupe(data, n, f[0], f[1], f[2])
		var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
		atlas.blit_rect(img, Rect2i(0, 0, n, n), Vector2i(tile * n, 0))
	atlas.generate_mipmaps()
	return ImageTexture.create_from_image(atlas)


## One odd-pinnate leaf: from the node `lf[6]`, a rachis along the blade direction `lf[2]` as long as the blade
## `lf[3]`, a short bare petiole, then `leaflets / 2` opposite pairs and a terminal leaflet. Leaflet length so that the
## whole leaf spans the blade; the pairs grow from 0.7 (lowest) to 0.95 of the terminal one.
static func _paint_pinnate(data: PackedByteArray, n: int, lf: Array, leaflets: int, cfg: Dictionary, aspect: float) -> void:
	var base: Vector2 = lf[6]
	var ang: float = lf[2]
	var total: float = float(lf[3]) * PINNATE_SCALE
	var dir: Vector2 = Vector2(sin(ang), -cos(ang))
	var pairs: int = maxi((leaflets - 1) / 2, 1)
	var ll: float = total / (0.2 + PINNATE_GAP * float(pairs) + 1.0)  # petiole + pairs + terminal leaflet
	var tip: Vector2 = base + dir * (total - ll)
	_stalk(data, n, base, base.lerp(tip, 0.5), tip, 0.0042, Color(0.50, 0.55, 0.34), 0.003)
	var lcfg: Dictionary = cfg.duplicate()
	lcfg["lobed"] = false
	lcfg["palmate"] = false
	lcfg["pet"] = 0.05
	lcfg["half_w"] = clampf(0.6 * aspect, 0.12, 0.40)
	lcfg["veins"] = 9.0
	var shade: float = lf[4]
	for k: int in pairs:
		var t: float = (0.2 + PINNATE_GAP * (float(k) + 0.5)) * ll
		var at: Vector2 = base + dir * t
		var f: float = lerpf(0.7, 0.95, float(k) / maxf(float(pairs - 1), 1.0))
		for sgn: float in [-1.0, 1.0]:
			var a2: float = ang + sgn * deg_to_rad(PINNATE_DEG - 10.0 * float(k) / float(pairs))
			_paint_leaf(data, n, at.x, at.y, a2, ll * f, shade * (0.92 if sgn < 0.0 else 1.0), lcfg, lf[5])
	_paint_leaf(data, n, tip.x, tip.y, ang, ll, shade, lcfg, lf[5])


## A small sessile fruit seen from the side: a slightly lopsided ovoid (0.85 as wide across `ang`), lit from the
## upper left like the cherries of make_fruit_texture, with a small highlight; grey, tinted by the vertex colour.
static func _paint_drupe(data: PackedByteArray, n: int, c: Vector2, rad: float, ang: float) -> void:
	var u: Vector2 = Vector2(cos(ang), sin(ang))
	var v: Vector2 = Vector2(-u.y, u.x)
	var x0: int = maxi(0, int((c.x - rad * 1.3) * n))
	var x1: int = mini(n - 1, int((c.x + rad * 1.3) * n))
	var y0: int = maxi(0, int((c.y - rad * 1.3) * n))
	var y1: int = mini(n - 1, int((c.y + rad * 1.3) * n))
	for yi: int in range(y0, y1 + 1):
		for xi: int in range(x0, x1 + 1):
			var q: Vector2 = Vector2((float(xi) + 0.5) / n, (float(yi) + 0.5) / n) - c
			var qn: Vector2 = Vector2(q.dot(u) / (rad * 0.85), q.dot(v) / rad)
			var r: float = qn.length()
			if r > 1.05:
				continue
			var a: float = clampf((1.0 - r) * rad * n + 0.5, 0.0, 1.0)
			var z: float = sqrt(maxf(0.0, 1.0 - qn.length_squared()))
			var nrm: Vector3 = Vector3(q.x / rad, q.y / rad, z).normalized()
			var diff: float = clampf(nrm.dot(Vector3(-0.45, -0.6, 0.65).normalized()), 0.0, 1.0)
			var g: float = 0.55 + 0.45 * diff
			var spec: float = pow(clampf(nrm.dot(Vector3(-0.35, -0.5, 0.79).normalized()), 0.0, 1.0), 20.0)
			g = minf(g + 0.35 * spec, 1.0)
			_put(data, n, xi, yi, g, g, g, a)


## Needle-spray atlas for conifers (same 512 x 256 layout and conventions as make_leaf_cluster_texture: left tile
## one shoot, right tile a branchlet spray; v = 0 at the distal end, near-white albedo, alpha = silhouette).
## `needle_len` is the needle length as a fraction of the tile (= 1 / cluster_size_leaves of the genome).
## `tufted` 0..1 (genome `tip_bunching`): 0 = needles all along the shoot, both sides, a bottle brush seen
## from the side (Picea, Abies, Taxus); 1 = long needles in tufts crowded at the shoot tips (Pinus, Larix
## short shoots). `spread` 0..1 (genome `leaf_droop`): needle angle from the shoot, forward (0) to square (1).
static func make_needle_cluster_texture(needle_len: float = 0.12, tufted: float = 0.0, spread: float = 0.5, tile_px: int = LEAF_SIZE) -> ImageTexture:
	var n: int = tile_px
	var atlas: Image = Image.create_empty(2 * n, n, false, Image.FORMAT_RGBA8)
	var nl: float = clampf(needle_len, 0.04, 0.45)
	for tile: int in 2:
		var data: PackedByteArray = _new_card_image(n, 120)
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 7071 + tile
		var shoots: Array[Array] = []
		if tile == 0:
			shoots.append([Vector2(0.5, 1.0), Vector2(0.5, 0.06)])
		else:
			shoots.append([Vector2(0.5, 1.0), Vector2(0.48, 0.08)])
			shoots.append([Vector2(0.49, 0.72), Vector2(0.12, 0.30)])
			shoots.append([Vector2(0.50, 0.55), Vector2(0.88, 0.22)])
			shoots.append([Vector2(0.49, 0.88), Vector2(0.20, 0.62)])
			shoots.append([Vector2(0.50, 0.82), Vector2(0.82, 0.58)])
		for sh: Array in shoots:
			var p0: Vector2 = sh[0]
			var p1: Vector2 = sh[1]
			_stalk(data, n, p0, p0.lerp(p1, 0.5), p1, 0.010, Color(0.45, 0.36, 0.26), 0.006)
			var axis: Vector2 = (p1 - p0).normalized()
			var side_n: Vector2 = Vector2(-axis.y, axis.x)
			var length: float = (p1 - p0).length()
			# Needles per unit shoot length: dense brush, or tufts at the tip.
			var count: int = int(length / (nl * 0.11)) if tufted < 0.5 else int(18.0 + 10.0 * length)
			for k: int in count:
				var t: float = rng.randf()
				if tufted >= 0.5:
					t = 1.0 - pow(rng.randf(), 0.25) * 0.35  # crowded at the tip
				var at: Vector2 = p0.lerp(p1, t)
				var sgn: float = 1.0 if rng.randf() < 0.5 else -1.0
				# Angle from the shoot axis (towards the tip); foreshortened needles seen end-on are shorter.
				var a_deg: float = lerpf(35.0, 80.0, spread) + rng.randf_range(-15.0, 15.0)
				if tufted >= 0.5:
					a_deg = rng.randf_range(5.0, 55.0)
				var a: float = deg_to_rad(a_deg)
				var dirv: Vector2 = (axis * cos(a) + side_n * sgn * sin(a)).normalized()
				var ln: float = nl * rng.randf_range(0.55, 1.0) * (1.0 - 0.25 * t * (1.0 - tufted))
				var shade: float = rng.randf_range(0.62, 0.98)
				_needle(data, n, at, at + dirv * ln, 0.0042, shade)
		var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
		atlas.blit_rect(img, Rect2i(0, 0, n, n), Vector2i(tile * n, 0))
	atlas.generate_mipmaps()
	return ImageTexture.create_from_image(atlas)


## One needle: a thin segment `a` -> `b` (UV units) of half-width `hw`, tapering to the tip, grey `shade`.
static func _needle(data: PackedByteArray, n: int, a: Vector2, b: Vector2, hw: float, shade: float) -> void:
	var x0: int = maxi(0, int((minf(a.x, b.x) - hw) * n) - 1)
	var x1: int = mini(n - 1, int((maxf(a.x, b.x) + hw) * n) + 1)
	var y0: int = maxi(0, int((minf(a.y, b.y) - hw) * n) - 1)
	var y1: int = mini(n - 1, int((maxf(a.y, b.y) + hw) * n) + 1)
	var ab: Vector2 = b - a
	var l2: float = maxf(ab.length_squared(), 1e-8)
	for yi: int in range(y0, y1 + 1):
		for xi: int in range(x0, x1 + 1):
			var p: Vector2 = Vector2((float(xi) + 0.5) / n, (float(yi) + 0.5) / n)
			var t: float = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
			var d: float = (p - a - ab * t).length()
			var w: float = hw * (1.0 - 0.6 * t)
			var cov: float = clampf((w - d) * n + 0.6, 0.0, 1.0)
			if cov <= 0.0:
				continue
			var v: float = shade * (0.85 + 0.15 * (1.0 - t))
			_put(data, n, xi, yi, v, v, v, cov)


static func _paint_leaf(data: PackedByteArray, n: int, ox: float, oy: float, ang: float, length: float, shade: float,
		cfg: Dictionary, wscale: float = 1.0) -> void:
	var dir: Vector2 = Vector2(sin(ang), -cos(ang))  # image y grows downward, "up" = -y
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var half_w: float = cfg["half_w"] * wscale
	var pet: float = cfg.get("pet", 0.15)
	var lobed: bool = cfg["lobed"]
	var serr: float = cfg["serr"]
	var veins: float = cfg["veins"]
	# Droop: the blade sags to the side it points to (sag grows with t^2 along the blade).
	var bend: float = cfg["bend"]
	# Bounding box from the rotated rectangle corners.
	var xmin: float = 2.0
	var xmax: float = -1.0
	var ymin: float = 2.0
	var ymax: float = -1.0
	for t: float in [-pet, 1.0]:
		for s: float in [-half_w, half_w]:
			var p: Vector2 = Vector2(ox, oy) + (dir * t + perp * s) * length
			xmin = minf(xmin, p.x)
			xmax = maxf(xmax, p.x)
			ymin = minf(ymin, p.y)
			ymax = maxf(ymax, p.y)
	ymax += bend * length
	var x0: int = maxi(0, int(xmin * n) - 1)
	var x1: int = mini(n - 1, int(xmax * n) + 1)
	var y0: int = maxi(0, int(ymin * n) - 1)
	var y1: int = mini(n - 1, int(ymax * n) + 1)
	var px_l: float = float(n) * length  # pixels per leaf-length unit
	for yi: int in range(y0, y1 + 1):
		for xi: int in range(x0, x1 + 1):
			var p: Vector2 = Vector2((float(xi) + 0.5) / n - ox, (float(yi) + 0.5) / n - oy)
			if bend != 0.0:
				var t0: float = maxf(p.dot(dir) / length, 0.0)
				p.y -= bend * t0 * t0 * length  # sag: sample the undrooped leaf from higher up
			var t: float = p.dot(dir) / length
			if t < -pet or t > 1.0:
				continue
			var s: float = p.dot(perp) / length
			var d: float  # signed distance inside the shape, leaf-length units
			var v: float = shade
			if cfg.has("photo") and t >= 0.0:
				var ph: Image = cfg["photo"]
				var pxi: int = int((0.5 + s / (2.0 * half_w)) * float(ph.get_width()))
				var pyi: int = int((1.0 - t) * float(ph.get_height()))
				if pxi < 0 or pxi >= ph.get_width() or pyi < 0 or pyi >= ph.get_height():
					continue
				var pc: Color = ph.get_pixel(pxi, pyi)
				d = (pc.a - 0.5) / px_l
				v = shade * clampf(pc.get_luminance() / float(cfg["photo_mean"]), 0.45, 1.7)
			elif t < 0.0:
				d = 0.013 - absf(s)  # petiole
				v = shade * 0.7
			else:
				var tb: float = t
				var hw: float
				if bool(cfg.get("palmate", false)):
					# Palmately lobed (maples, grapevine, currants): pointed lobes radiating from a point 42 % up the blade,
					# the middle one longest, the basal pair short, acute sinuses between them, a heart-shaped notch at the
					# petiole; toothed by `serr`. Polar outline r(phi) around that point (phi 0 = towards the tip).
					var q2: Vector2 = Vector2(s, tb - 0.42)
					var rho: float = q2.length()
					var phi: float = atan2(q2.x, q2.y)
					var nl2: int = int(cfg["nlobes"])
					var kmax: int = (nl2 - 1) / 2
					var spread: float = deg_to_rad(PALMATE_SPREAD_DEG) * (5.0 / float(maxi(nl2, 3))) if nl2 < 5 else deg_to_rad(PALMATE_SPREAD_DEG)
					var kf: int = clampi(roundi(phi / spread), -kmax, kmax)
					var dphi: float = phi - float(kf) * spread
					var half: float = 0.5 * spread
					var rk: float = 0.56 * (1.0 if kf == 0 else (0.86 if absi(kf) < kmax or kmax == 1 else 0.55))
					var w: float = clampf(1.0 - absf(dphi) / half, 0.0, 1.0)
					var sinus: float = cfg["sinus"]
					var rr: float = rk * (sinus + (1.0 - sinus) * pow(w, PALMATE_FULL))
					var edge: float = (float(kmax) + 0.5) * spread
					if absf(phi) > edge:
						# Below the basal lobes: down to the notch at the petiole (cordate base).
						var u: float = clampf((absf(phi) - edge) / maxf(PI - edge, 0.01), 0.0, 1.0)
						rr = lerpf(rk * sinus, 0.30, u)
					var saw2: float = absf(fposmod(dphi / half * 2.5, 1.0) - 0.5) * 2.0
					rr *= 1.0 - serr * 0.075 * (1.0 - saw2) * w
					hw = rr - rho + absf(s)
					# Main veins along each lobe.
					if absf(sin(dphi)) * rho < 0.008 and absf(phi) < edge:
						v *= 1.16
				elif lobed:
					var env: float = sin(PI * pow(tb, 1.35))
					var lobe: float = 0.52 + 0.48 * pow(absf(sin(PI * (4.6 * tb + 0.35))), 0.55)
					hw = half_w * pow(env, 0.85) * lobe
				else:
					var env2: float
					if bool(cfg.get("obovate", false)):
						# Obovate (horse chestnut leaflet): a wedge-shaped base, widest ~65 % up, then abruptly drawn out
						# into a point with concave sides (acuminate) over the last OBOVATE_TIP of the length: a rounded
						# tip read as Manihot or Schefflera on Pl@ntNet.
						env2 = sin(PI * pow(tb, 2.3))
						hw = half_w * 1.15 * pow(maxf(env2, 0.0), 0.6)
						var t_tip: float = 1.0 - OBOVATE_TIP
						if tb > t_tip:
							var hw_tip: float = half_w * 1.15 * pow(sin(PI * pow(t_tip, 2.3)), 0.6)
							hw = minf(hw, hw_tip * pow((1.0 - tb) / OBOVATE_TIP, 1.6))
						# Fine, sharp, doubly serrate margin (every other tooth smaller).
						var saw_o: float = absf(fposmod(tb * OBOVATE_TEETH, 1.0) - 0.5) * 2.0
						hw *= 1.0 - serr * 0.22 * (1.0 - saw_o) * (0.55 + 0.45 * absf(sin(tb * OBOVATE_TEETH * PI * 0.5)))
					else:
						# Ovate, widest ~40 % from the base, drawn out into a pointed tip.
						env2 = sin(PI * pow(tb, 0.75))
						hw = half_w * pow(maxf(env2, 0.0), 0.8) * (1.0 - 0.35 * pow(tb, 4.0))
					# Toothed margin.
					var saw: float = absf(fposmod(tb * 22.0, 1.0) - 0.5) * 2.0
					hw *= 1.0 - serr * 0.06 * (1.0 - saw) - serr * 0.02
				d = hw - absf(s)
				# Midrib + lateral veins + slight base-to-tip gradient + edge darkening.
				if absf(s) < 0.011:
					v *= float(cfg.get("midrib", 1.18))
				else:
					var q: float = absf(fposmod((tb - 0.45 * absf(s)) * veins, 1.0) - 0.5)
					if q < 0.035:
						v *= 1.1 if not cfg.has("midrib") else 0.86  # impressed veins: darker grooves
				v *= 0.88 + 0.12 * tb
				v *= 0.82 + 0.18 * clampf(d * px_l / 5.0, 0.0, 1.0)
			var a: float = clampf(d * px_l + 0.5, 0.0, 1.0)
			if a <= 0.0:
				continue
			var o: int = (yi * n + xi) * 4
			var g: int = clampi(int(v * 235.0), 0, 255)
			if a >= 1.0 or data[o + 3] < 255:
				# Overwrite where fully covered; blend edge over nothing/other leaf.
				var old_a: float = float(data[o + 3]) / 255.0
				var k: float = a
				data[o] = int(lerpf(float(data[o]), float(g), k))
				data[o + 1] = int(lerpf(float(data[o + 1]), float(g), k))
				data[o + 2] = int(lerpf(float(data[o + 2]), float(g), k))
				data[o + 3] = int(maxf(old_a, a) * 255.0)
			else:
				var k2: float = a
				data[o] = int(lerpf(float(data[o]), float(g), k2))
				data[o + 1] = int(lerpf(float(data[o + 1]), float(g), k2))
				data[o + 2] = int(lerpf(float(data[o + 2]), float(g), k2))


## Tileable bark: returns [albedo ImageTexture, normal ImageTexture]. u wraps around the circumference,
## v runs along the axis; features are stretched along v (vertical furrows).
## `fissures` 0..1 (oak 0.85 = the original deep furrows; low = smooth periderm) and `lenticels` 0..1
## (horizontal bands of pale lenticels, wild cherry) pick the species look.
static func make_bark_textures(fissures: float = 0.85, lenticels: float = 0.0) -> Array[ImageTexture]:
	var n: int = BARK_SIZE
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.seed = 77
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 3
	noise.frequency = 1.0
	var fiss_amt: float = clampf(fissures / 0.85, 0.0, 1.0)
	var ru: float = 4.5   # radius of the circle in noise space around the trunk (more = more furrows)
	var lv: float = 4.0   # noise-space length of one tile along the axis (more = shorter furrows)
	var cu: PackedFloat32Array = PackedFloat32Array()
	var su: PackedFloat32Array = PackedFloat32Array()
	for i: int in n:
		cu.append(cos(TAU * i / n) * ru)
		su.append(sin(TAU * i / n) * ru)
	var h: PackedFloat32Array = PackedFloat32Array()
	h.resize(n * n)
	for y: int in n:
		var t: float = float(y) / n
		var z: float = t * lv
		for x: int in n:
			# u wraps via the cylinder; v wraps via a cross-fade between the noise and its shifted copy.
			var f: float = lerpf(noise.get_noise_3d(cu[x], su[x], z), noise.get_noise_3d(cu[x], su[x], z - lv), t)
			var r: float = 1.0 - pow(1.0 - absf(f) * 2.2, 2.0) if absf(f) < 0.4545 else 1.0
			if fiss_amt < 1.0:
				# Smooth periderm: only a faint, low-contrast undulation of the same noise.
				r = lerpf(0.93 + 0.07 * r, r, fiss_amt)
			h[y * n + x] = clampf(r, 0.0, 1.0)
	var len_mask: PackedFloat32Array = PackedFloat32Array()
	len_mask.resize(n * n)
	if lenticels > 0.01:
		var ln: FastNoiseLite = FastNoiseLite.new()
		ln.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		ln.seed = 311
		ln.frequency = 1.0
		var lru: float = 1.6    # few features around the stem: wide dashes
		var llv: float = 14.0   # many bands along the axis (integer cycles over one tile)
		for y: int in n:
			var tz: float = float(y) / n
			var zz: float = tz * llv
			for x: int in n:
				var cx: float = cos(TAU * x / n) * lru
				var sx: float = sin(TAU * x / n) * lru
				var band: float = 0.5 + 0.5 * cos(TAU * tz * 16.0 + 2.2 * ln.get_noise_3d(cx * 0.8, sx * 0.8, 3.0))
				var dash: float = lerpf(ln.get_noise_3d(cx * 2.0, sx * 2.0, zz), ln.get_noise_3d(cx * 2.0, sx * 2.0, zz - llv), tz)
				var m: float = smoothstep(0.82, 0.97, band) * smoothstep(-0.05, 0.25, dash)
				len_mask[y * n + x] = m * lenticels
	var albedo: PackedByteArray = PackedByteArray()
	albedo.resize(n * n * 3)
	var nrm: PackedByteArray = PackedByteArray()
	nrm.resize(n * n * 3)
	for y: int in n:
		for x: int in n:
			var i: int = y * n + x
			var lm: float = len_mask[i]
			var hv: float = h[i] + 0.12 * lm if fiss_amt < 1.0 else h[i]
			var hx: float = h[y * n + (x + 1) % n] - h[y * n + (x + n - 1) % n]
			var hy: float = h[((y + 1) % n) * n + x] - h[((y + n - 1) % n) * n + x]
			var g: float = 0.50 + 0.50 * hv
			if fiss_amt < 1.0:
				# Smooth bark: calmer base value, lenticels pale and cool-grey against it.
				g = lerpf(0.60 + 0.08 * hv, g, fiss_amt)
				g = lerpf(g, 1.0, clampf(lm * 1.6, 0.0, 1.0))
			var tint: float = g * (0.97 + 0.03 * hy)
			albedo[i * 3] = clampi(int(tint * 255.0 * 1.02), 0, 255)
			albedo[i * 3 + 1] = clampi(int(tint * 255.0), 0, 255)
			albedo[i * 3 + 2] = clampi(int(tint * 255.0 * 0.97), 0, 255)
			var nv: Vector3 = Vector3(-hx * 2.2, hy * 2.2, 1.0).normalized()
			nrm[i * 3] = int((nv.x * 0.5 + 0.5) * 255.0)
			nrm[i * 3 + 1] = int((nv.y * 0.5 + 0.5) * 255.0)
			nrm[i * 3 + 2] = int((nv.z * 0.5 + 0.5) * 255.0)
	var ai: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGB8, albedo)
	ai.generate_mipmaps()
	var ni: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGB8, nrm)
	ni.generate_mipmaps()
	return [ImageTexture.create_from_image(ai), ImageTexture.create_from_image(ni)]


## Leaf material: single pass, alpha-scissor with alpha-to-coverage (no blending), both faces.
## Vertex colour RGB = leaf colour; A = autumn senescence 0..1 (see the core's mesh conventions). Summer
## greens are used as linear albedo (the established look); autumn hues were picked as display colours, so
## they are moved most of the way towards linear (gamma 1.5) as the leaf turns - otherwise scarlet reads as
## copper (full sRGB decoding reads too dark and crimson). Light shining through a leaf takes its
## colour: the yellow-green summer backlight gives way to the leaf's own hue.
## Alpha is raised with the texture's mip level so distant crowns keep their coverage (mip-mapped cut-outs
## otherwise thin out with distance).
static func make_leaf_material(tex: ImageTexture) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, alpha_to_coverage;
uniform sampler2D leaf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 summer_backlight = vec3(0.42, 0.46, 0.26);
uniform float autumn_backlight = 0.75;
// Compensates the self-shadowing of the denser crown, so summer greens keep their established brightness.
uniform float summer_gain = 1.12;
uniform float autumn_gamma = 1.5;
uniform float autumn_gain = 1.45;
uniform float mip_alpha_boost = 0.22;
// Fast time-lapse (main.gd _update_foliage_season): the mesh is a summer crown and the season is drawn here,
// every frame: a share of the cards (whole cards, by a hash of the card index) folds away, the colour is
// tinted from the summer green to today's leaf colour. tl_on = 0: the mesh is drawn exactly as built.
uniform float tl_on = 0.0;
uniform float tl_keep = 1.0;
uniform vec3 tl_tint = vec3(1.0);
uniform float tl_sen = 0.0;
// Crown occlusion: UV2.x is the light the card's shoot receives (mesh.rs, Node.light). Inner cards get less sky
// (ambient) and a little less sun; ao_strength 0 = off.
uniform float ao_strength = 1.0;
uniform float ao_min = 0.5;
uniform float ao_light = 0.15;
// Sheen of the leaf cuticle.
uniform float leaf_specular = 0.3;
uniform float leaf_roughness = 0.6;
// Flutter of each card (on top of the tree's sway): the distal end (v = 0) swings along the card normal, the base
// stays on its twig; amplitude (m) at a moderate wind, grows with the wind (wind_b.z), phase per card.
uniform float flutter_amp = 0.035;
""" + WindSway.GLSL + """
void vertex() {
	VERTEX = wind_sway(VERTEX);
	uint h = uint(VERTEX_ID) / 4u;  // 4 vertices per card (mesh.rs build_leaves)
	h ^= h >> 16u;
	h *= 0x7feb352du;
	h ^= h >> 15u;
	h *= 0x846ca68bu;
	h ^= h >> 16u;
	float card = float(h & 0xFFFFu) / 65535.0;
	float card2 = float(h >> 16u) / 65535.0;
	float gust = clamp(wind_b.z / 0.0075, 0.0, 3.0);  // 1 at 5 m/s (wind_sway.gd: flutter = 0.0015 U)
	float f = (1.0 - UV.y) * flutter_amp * gust * (0.6 + 0.8 * card2);
	// Battement de la feuille : 1,6 et 2,1 fois le frémissement (au plus ~2,4 et 3,2 Hz ; à 4 et 5,3 fois, elles tremblaient).
	VERTEX += NORMAL * f * sin(1.6 * wind_b.w + TAU * card) + vec3(0.0, 0.3 * f * sin(2.1 * wind_b.w + TAU * card2), 0.0);
	if (tl_on > 0.5) {
		if (card >= tl_keep) {
			VERTEX = vec3(0.0);  // zero-area card: not drawn, casts no shadow
		}
	}
}
void fragment() {
	vec2 tsize = vec2(textureSize(leaf_tex, 0));
	vec4 t = texture(leaf_tex, UV);
	float sen = smoothstep(0.0, 0.5, COLOR.a);
	vec3 c = COLOR.rgb;
	if (tl_on > 0.5) {
		sen = tl_sen;
		c *= tl_tint;
	}
	c = mix(c * summer_gain, pow(c, vec3(autumn_gamma)) * autumn_gain, sen);
	ALBEDO = t.rgb * c;
	BACKLIGHT = mix(summer_backlight, c * autumn_backlight, sen);
	ROUGHNESS = leaf_roughness;
	SPECULAR = leaf_specular;
	AO = mix(1.0, mix(ao_min, 1.0, smoothstep(0.05, 0.75, UV2.x)), ao_strength);
	AO_LIGHT_AFFECT = ao_light * ao_strength;
	vec2 dx = dFdx(UV * tsize);
	vec2 dy = dFdy(UV * tsize);
	float lod = max(0.0, 0.5 * log2(max(dot(dx, dx), dot(dy, dy))));
	ALPHA = t.a * (1.0 + mip_alpha_boost * lod);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * tsize;
}
"""
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("leaf_tex", tex)
	return m


## Species look of the bark material: glossy and smooth (cherry) vs dry and rough (oak, gloss 0 = the
## original values).
static func set_bark_look(m: StandardMaterial3D, gloss: float, fissures: float) -> void:
	m.roughness = lerpf(0.95, 0.42, clampf(gloss, 0.0, 1.0))
	m.metallic_specular = lerpf(0.15, 0.55, clampf(gloss, 0.0, 1.0))
	m.normal_scale = lerpf(0.35, 1.0, clampf(fissures / 0.85, 0.0, 1.0))


static func make_bark_material(tex: Array[ImageTexture]) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_texture = tex[0]
	m.vertex_color_use_as_albedo = true
	m.normal_enabled = true
	m.normal_texture = tex[1]
	m.normal_scale = 1.0
	m.roughness = 0.95
	m.metallic_specular = 0.15
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


## Écorces scannées (scripts/ecorces.py) : scan id -> [albedo, normale, rugosité, taille (m)] ; [] si absent.
static var _scans: Dictionary = {}
static var _scan_sizes: Dictionary = {}


## Les textures d'un scan (godot/art/ecorces/<id>/, chargées sans import) et sa taille réelle (godot/data/ecorces.tsv).
static func load_scan(id: String) -> Array:
	if id == "":
		return []
	if _scans.has(id):
		return _scans[id]
	if _scan_sizes.is_empty():
		var f: FileAccess = FileAccess.open("res://data/ecorces.tsv", FileAccess.READ)
		if f != null:
			f.get_line()
			while not f.eof_reached():
				var c: PackedStringArray = f.get_line().split("\t")
				if c.size() >= 3:
					_scan_sizes[c[0]] = Vector2(float(c[1]), float(c[2]))
	var out: Array = []
	var dir: String = ProjectSettings.globalize_path("res://art/ecorces").path_join(id)
	for name: String in ["albedo.jpg", "normal.jpg", "rough.jpg"]:
		var img: Image = Image.load_from_file(dir.path_join(name)) if FileAccess.file_exists(dir.path_join(name)) else null
		if img == null or img.is_empty():
			out = []
			break
		img.generate_mipmaps()
		out.append(ImageTexture.create_from_image(img))
	if not out.is_empty():
		out.append(_scan_sizes.get(id, Vector2(1.0, 1.0)))
	_scans[id] = out
	return out


## Pose le scan d'écorce `id` (ou l'écorce peinte seule si "" ou absent) sur le shader d'écorce de WindSway.
static func apply_scan(mat: ShaderMaterial, id: String) -> void:
	var t: Array = load_scan(id)
	mat.set_shader_parameter("scan_on", 0.0 if t.is_empty() else 1.0)
	if t.is_empty():
		return
	mat.set_shader_parameter("scan_albedo", t[0])
	mat.set_shader_parameter("scan_normal", t[1])
	mat.set_shader_parameter("scan_rough", t[2])
	mat.set_shader_parameter("scan_size", t[3])


## Roots: real 3-D geometry, clipped at the plug radius / depth (discard). The inside of a clipped tube
## (back faces) is painted with `cap_color`, so cut root ends read as darker discs. `fine_style` (0..1)
## switches to a thinner/paler look for fine roots once the mesh carries per-vertex root class info.
static func make_root_material(tex: Array[ImageTexture]) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float clip_radius = 1000.0;
uniform float clip_depth = 1000.0;
uniform float fine_style = 0.0;
uniform vec3 root_tint = vec3(1.40, 1.18, 0.92);
uniform vec4 cap_color : source_color = vec4(0.36, 0.25, 0.15, 1.0);
varying vec3 wpos;
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	if (length(wpos.xz) > clip_radius || -wpos.y > clip_depth) {
		discard;
	}
	if (!FRONT_FACING) {
		ALBEDO = cap_color.rgb;
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
	} else {
		vec3 a = texture(albedo_tex, UV).rgb * COLOR.rgb * root_tint;
		ALBEDO = mix(a, mix(a, vec3(0.80, 0.70, 0.52), 0.55), fine_style);
		NORMAL_MAP = texture(normal_tex, UV).xyz;
		NORMAL_MAP_DEPTH = 0.7;
		ROUGHNESS = 0.88;
		SPECULAR = 0.12;
	}
}
"""
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("albedo_tex", tex[0])
	m.set_shader_parameter("normal_tex", tex[1])
	return m


# ---------------------------------------------------------------------------------------------
# Flowers and fruits (one material, two procedural textures)
# ---------------------------------------------------------------------------------------------

const BLOSSOM_SIZE: int = 256


static func _new_card_image(n: int, bg: int) -> PackedByteArray:
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * n * 4)
	for i: int in n * n:
		data[i * 4] = bg
		data[i * 4 + 1] = bg
		data[i * 4 + 2] = bg
		data[i * 4 + 3] = 0
	return data


static func _put(data: PackedByteArray, n: int, xi: int, yi: int, r: float, g: float, b: float, a: float) -> void:
	if xi < 0 or yi < 0 or xi >= n or yi >= n or a <= 0.0:
		return
	var o: int = (yi * n + xi) * 4
	var old_a: float = float(data[o + 3]) / 255.0
	var k: float = clampf(a, 0.0, 1.0)
	data[o] = int(lerpf(float(data[o]), r * 255.0, k))
	data[o + 1] = int(lerpf(float(data[o + 1]), g * 255.0, k))
	data[o + 2] = int(lerpf(float(data[o + 2]), b * 255.0, k))
	data[o + 3] = int(maxf(old_a, k) * 255.0)


## A short stalk (quadratic curve) from `a` to `c` through control point `b`, UV units.
static func _stalk(data: PackedByteArray, n: int, a: Vector2, b: Vector2, c: Vector2, half_w: float, col: Color, half_w_tip: float = -1.0) -> void:
	var steps: int = 60
	for i: int in steps + 1:
		var t: float = float(i) / float(steps)
		var p: Vector2 = a.lerp(b, t).lerp(b.lerp(c, t), t)
		var rpx: float = (half_w if half_w_tip < 0.0 else lerpf(half_w, half_w_tip, t)) * n
		for dy: int in range(-ceili(rpx) - 1, ceili(rpx) + 2):
			for dx: int in range(-ceili(rpx) - 1, ceili(rpx) + 2):
				var px: int = int(p.x * n) + dx
				var py: int = int(p.y * n) + dy
				var dd: float = Vector2(float(dx), float(dy)).length()
				_put(data, n, px, py, col.r, col.g, col.b, clampf(rpx - dd + 0.5, 0.0, 1.0))


## Cluster of small five-petal blossoms on thin pedicels. Near-white albedo (vertex colour tints it).
static func make_flower_texture() -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 215)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5150
	# Blossoms: [centre, radius, rotation]
	var blossoms: Array[Array] = [
		[Vector2(0.50, 0.19), 0.19, 0.2], [Vector2(0.25, 0.33), 0.18, 1.1], [Vector2(0.76, 0.32), 0.18, 0.6],
		[Vector2(0.45, 0.46), 0.18, 0.0], [Vector2(0.68, 0.56), 0.17, 1.4], [Vector2(0.24, 0.62), 0.16, 0.8],
		[Vector2(0.80, 0.76), 0.15, 0.3], [Vector2(0.48, 0.70), 0.17, 1.0], [Vector2(0.30, 0.86), 0.12, 0.5],
		[Vector2(0.64, 0.88), 0.12, 0.9]]
	var base: Vector2 = Vector2(0.5, 1.0)
	for b: Array in blossoms:
		var c: Vector2 = b[0]
		_stalk(data, n, base, Vector2(c.x, lerpf(base.y, c.y, 0.55)), c, 0.008, Color(0.45, 0.55, 0.30))
	for b: Array in blossoms:
		var c: Vector2 = b[0]
		var rad: float = b[1]
		var rot: float = b[2]
		var x0: int = maxi(0, int((c.x - rad * 1.1) * n))
		var x1: int = mini(n - 1, int((c.x + rad * 1.1) * n))
		var y0: int = maxi(0, int((c.y - rad * 1.1) * n))
		var y1: int = mini(n - 1, int((c.y + rad * 1.1) * n))
		for yi: int in range(y0, y1 + 1):
			for xi: int in range(x0, x1 + 1):
				var q: Vector2 = Vector2((float(xi) + 0.5) / n - c.x, (float(yi) + 0.5) / n - c.y)
				var r: float = q.length() / rad
				if r > 1.1:
					continue
				var th: float = atan2(q.y, q.x) - rot
				# Five broad rounded petals with a small notch at the tip.
				var pc: float = absf(cos(2.5 * th))
				var edge: float = 0.62 + 0.38 * pow(pc, 0.55)
				var notch: float = 1.0 - 0.10 * pow(maxf(0.0, 1.0 - pc * 6.0), 2.0)
				var d: float = (edge * notch - r) * rad * n
				var a: float = clampf(d + 0.5, 0.0, 1.0)
				if a <= 0.0:
					continue
				# White petals, faintly pink-grey towards the base, with a yellow-green centre and stamens.
				var v: float = 0.96 - 0.10 * (1.0 - clampf(r / 0.7, 0.0, 1.0)) - 0.05 * pow(1.0 - pc, 3.0)
				var col: Color = Color(v, v * 0.985, v * 0.99)
				if r < 0.22:
					col = col.lerp(Color(0.80, 0.72, 0.32), smoothstep(0.22, 0.12, r))
				elif r < 0.45 and fposmod(th * 10.0 / TAU * 1.0, 1.0) < 0.18:
					col = col.lerp(Color(0.85, 0.75, 0.40), 0.55)
				_put(data, n, xi, yi, col.r, col.g, col.b, a)
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Erect panicle (« chandelle » of the horse chestnut): a cone of small white flowers on a green rachis rising from the
## bottom-centre (the card's base, dendro_core BlossomShape::ErectPanicle), about twice as tall as wide (15-30 x 10 cm
## [bfbi]). Each flower: four or five white petals with a basal blotch, yellow on the younger (upper) flowers, pink on
## the older ones [bfbi]; near-white, the vertex colour tints it.
static func make_panicle_texture() -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 215)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7741
	var base: Vector2 = Vector2(0.5, 0.98)
	var tip: Vector2 = Vector2(0.5, 0.04)
	_stalk(data, n, base, base.lerp(tip, 0.5), tip, 0.010, Color(0.42, 0.52, 0.28), 0.004)
	# Flowers: lower ones first (the upper overlap them), spread across a cone that narrows to the tip.
	var flowers: Array[Array] = []
	for i: int in 70:
		var t: float = pow(rng.randf(), 0.8)  # 0 at the base of the cone, 1 at its tip
		var y: float = lerpf(0.90, 0.07, t)
		var hw: float = 0.23 * pow(1.0 - t, 0.75) + 0.03
		var x: float = 0.5 + rng.randf_range(-1.0, 1.0) * hw
		flowers.append([Vector2(x, y), lerpf(0.060, 0.040, t), rng.randf() * TAU, t])
	flowers.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y > b[0].y)
	for f: Array in flowers:
		var c: Vector2 = f[0]
		_stalk(data, n, Vector2(0.5, c.y + 0.03), Vector2((0.5 + c.x) * 0.5, c.y + 0.02), c, 0.004, Color(0.45, 0.55, 0.30))
	for f: Array in flowers:
		var c: Vector2 = f[0]
		var rad: float = f[1]
		var rot: float = f[2]
		var young: bool = float(f[3]) > 0.45 or rng.randf() < 0.3
		var blotch: Color = Color(0.92, 0.78, 0.25) if young else Color(0.86, 0.45, 0.45)
		var x0: int = maxi(0, int((c.x - rad * 1.1) * n))
		var x1: int = mini(n - 1, int((c.x + rad * 1.1) * n))
		var y0: int = maxi(0, int((c.y - rad * 1.1) * n))
		var y1: int = mini(n - 1, int((c.y + rad * 1.1) * n))
		for yi: int in range(y0, y1 + 1):
			for xi: int in range(x0, x1 + 1):
				var q: Vector2 = Vector2((float(xi) + 0.5) / n - c.x, (float(yi) + 0.5) / n - c.y)
				var r: float = q.length() / rad
				if r > 1.1:
					continue
				var th: float = atan2(q.y, q.x) - rot
				# Four or five frilled petals (2 cm flower, petals about 1 cm [bfbi]).
				var pc: float = absf(cos(2.25 * th))
				var edge: float = 0.55 + 0.45 * pow(pc, 0.5)
				var a: float = clampf((edge - r) * rad * n + 0.5, 0.0, 1.0)
				if a <= 0.0:
					continue
				var v: float = 0.97 - 0.06 * (1.0 - clampf(r / 0.8, 0.0, 1.0))
				var col: Color = Color(v, v * 0.985, v * 0.975)
				if r < 0.35:
					col = col.lerp(blotch, smoothstep(0.35, 0.18, r))
				_put(data, n, xi, yi, col.r, col.g, col.b, a)
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## A catkin (dendro_core BlossomShape::PendentCatkin; walnut, oak and hazel male flowers): a slender spike about six
## times as long as wide, rising from the bottom-centre (the card's base, which hangs from the shoot), packed with small
## rounded scale-like flowers in a spiral, each with a few anther dots; slightly curved, narrowing at both ends.
## Near-white, the vertex colour (flower_color) tints it.
static func make_catkin_texture() -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 200)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3301
	var base: Vector2 = Vector2(0.5, 0.99)
	var ctl: Vector2 = Vector2(0.56, 0.5)
	var tip: Vector2 = Vector2(0.47, 0.03)
	_stalk(data, n, base, base.lerp(ctl, 0.5), base.lerp(ctl, 0.12), 0.012, Color(0.40, 0.42, 0.26))
	var scales: Array[Array] = []
	for i: int in 150:
		var t: float = float(i) / 150.0 * 0.9 + 0.08
		var p: Vector2 = base.lerp(ctl, t).lerp(ctl.lerp(tip, t), t)
		var w: float = 0.055 * sqrt(sin(PI * clampf((t - 0.06) / 0.94, 0.02, 1.0)))
		var side: float = sin(float(i) * 2.4) # spiral: the scales seen at all sides of the spike
		scales.append([p + Vector2(side * w * 0.8, rng.randf_range(-0.006, 0.006)), (w * 0.55 + 0.010) * rng.randf_range(0.8, 1.15), side, rng.randf()])
	# The back (sides seen edge-on) first, the front on top.
	scales.sort_custom(func(a: Array, b: Array) -> bool: return absf(a[2]) > absf(b[2]))
	for sc: Array in scales:
		var c: Vector2 = sc[0]
		var rad: float = sc[1]
		var shade: float = 0.72 + 0.26 * (1.0 - absf(sc[2]))
		for yi: int in range(maxi(0, int((c.y - rad) * n)), mini(n - 1, int((c.y + rad) * n)) + 1):
			for xi: int in range(maxi(0, int((c.x - rad) * n)), mini(n - 1, int((c.x + rad) * n)) + 1):
				var q: Vector2 = Vector2((float(xi) + 0.5) / n - c.x, (float(yi) + 0.5) / n - c.y)
				# A rounded scale, a little wider than tall, its lower edge (towards the base) lit.
				var e: float = Vector2(q.x / (rad * 1.1), q.y / (rad * 0.8)).length()
				if e > 1.05:
					continue
				var a: float = clampf((1.0 - e) * rad * n * 0.9 + 0.5, 0.0, 1.0)
				var v: float = shade * (0.82 + 0.18 * clampf(q.y / rad + 0.5, 0.0, 1.0))
				var col: Color = Color(v, v, v * 0.96)
				# Anthers: a few darker yellowish dots on each flower.
				if fposmod((q.x * 61.0 + float(sc[3]) * 7.0) * (q.y * 47.0 + 3.0), 1.0) < 0.08 and e < 0.7:
					col = Color(v * 0.95, v * 0.88, v * 0.55)
				_put(data, n, xi, yi, col.r, col.g, col.b, a)
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## A hanging raceme (dendro_core BlossomShape::PendentRaceme; sycamore): a rachis from the bottom-centre (the base,
## hanging from the shoot) bearing 25-30 small flowers on short pedicels, each five narrow perianth parts in a star
## with long stamens tipped with anthers. Near-white, the vertex colour (flower_color) tints it.
static func make_raceme_texture() -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 205)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 6113
	var base: Vector2 = Vector2(0.5, 0.99)
	var ctl: Vector2 = Vector2(0.44, 0.5)
	var tip: Vector2 = Vector2(0.53, 0.06)
	_stalk(data, n, base, ctl, tip, 0.008, Color(0.50, 0.55, 0.32), 0.004)
	var fl: Array[Array] = []
	for i: int in 28:
		var t: float = 0.12 + 0.86 * float(i) / 27.0
		var p: Vector2 = base.lerp(ctl, t).lerp(ctl.lerp(tip, t), t)
		var sgn: float = 1.0 if i % 2 == 0 else -1.0
		var reach: float = lerpf(0.13, 0.05, t) * rng.randf_range(0.7, 1.1)
		var c: Vector2 = p + Vector2(sgn * reach, -reach * 0.5)
		_stalk(data, n, p, p.lerp(c, 0.5) + Vector2(0, 0.01), c, 0.003, Color(0.52, 0.58, 0.34))
		fl.append([c, lerpf(0.045, 0.03, t), rng.randf() * TAU])
	for f: Array in fl:
		var c: Vector2 = f[0]
		var rad: float = f[1]
		var rot: float = f[2]
		for yi: int in range(maxi(0, int((c.y - rad * 1.6) * n)), mini(n - 1, int((c.y + rad * 1.6) * n)) + 1):
			for xi: int in range(maxi(0, int((c.x - rad * 1.6) * n)), mini(n - 1, int((c.x + rad * 1.6) * n)) + 1):
				var q: Vector2 = Vector2((float(xi) + 0.5) / n - c.x, (float(yi) + 0.5) / n - c.y)
				var r: float = q.length() / rad
				var th: float = atan2(q.y, q.x) - rot
				# Five narrow perianth parts.
				var pc: float = absf(cos(2.5 * th))
				var a: float = clampf(((0.35 + 0.65 * pow(pc, 2.5)) - r) * rad * n + 0.5, 0.0, 1.0)
				var col: Color = Color(0.93, 0.95, 0.80)
				# Stamens: thin rays between the parts, out to 1.5 radii, a dot at the end.
				var ray: float = absf(fposmod((th + rot * 0.3) * 8.0 / TAU, 1.0) - 0.5)
				if a <= 0.0 and r < 1.55 and (ray < 0.05 * (1.5 / maxf(r, 0.3)) or (r > 1.3 and ray < 0.16)):
					a = 1.0
					col = Color(0.82, 0.80, 0.52) if r > 1.3 else Color(0.85, 0.88, 0.70)
				if a > 0.0:
					_put(data, n, xi, yi, col.r, col.g, col.b, a)
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## A tuft of petal-less flowers (dendro_core BlossomShape::Tuft; ash): from the bottom-centre, 80 short stalks
## splaying out in a dense half-dome, each ending in a pair of plump anthers. Grey-white with darker anthers; the vertex
## colour (flower_color, purple for the ash) tints it.
static func make_tuft_texture() -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 120)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4421
	var base: Vector2 = Vector2(0.5, 0.92)
	var ends: Array[Array] = []
	for i: int in 80:
		var a: float = rng.randf_range(-1.5, 1.5)
		var l: float = rng.randf_range(0.10, 0.36) * (1.0 - 0.25 * absf(a))
		var e: Vector2 = base + Vector2(sin(a), -cos(a)) * l
		_stalk(data, n, base, base.lerp(e, 0.5) + Vector2(sin(a) * 0.03, 0.0), e, 0.004, Color(0.55, 0.52, 0.45), 0.003)
		ends.append([e, a])
	for e: Array in ends:
		var c: Vector2 = e[0]
		var a: float = e[1]
		var side: Vector2 = Vector2(cos(a), sin(a)) * 0.022
		for k: int in 2:
			var cc: Vector2 = c + side * (1.0 if k == 0 else -1.0) * 0.5
			var rad: float = 0.024
			for yi: int in range(maxi(0, int((cc.y - rad) * n)), mini(n - 1, int((cc.y + rad) * n)) + 1):
				for xi: int in range(maxi(0, int((cc.x - rad) * n)), mini(n - 1, int((cc.x + rad) * n)) + 1):
					var q: Vector2 = Vector2((float(xi) + 0.5) / n - cc.x, (float(yi) + 0.5) / n - cc.y)
					var r: float = Vector2(q.x / (rad * 0.8), q.y / rad).length()
					if r > 1.05:
						continue
					var v: float = 0.55 + 0.35 * clampf(1.0 - Vector2(q.x + rad * 0.3, q.y + rad * 0.3).length() / rad, 0.0, 1.0)
					_put(data, n, xi, yi, v, v, v, clampf((1.0 - r) * rad * n + 0.5, 0.0, 1.0))
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static var _shape_tex: Dictionary = {}
## Flower card picture of a blossom shape (TreeSim.get_blossom_shape): 1 an erect panicle, 2 a catkin, 3 a hanging
## raceme, 4 a tuft, else `fallback` (the fruit look's flower picture, fruit_textures).
static func flower_texture(shape: int, fallback: ImageTexture) -> ImageTexture:
	if shape < 1 or shape > 4:
		return fallback
	if not _shape_tex.has(shape):
		match shape:
			1:
				_shape_tex[shape] = make_panicle_texture()
			2:
				_shape_tex[shape] = make_catkin_texture()
			3:
				_shape_tex[shape] = make_raceme_texture()
			4:
				_shape_tex[shape] = make_tuft_texture()
	return _shape_tex[shape]


## Small cluster of round, glossy cherries on long stalks hanging from the bottom-centre... the card's
## v = 0 edge is the distal end, so the stalks rise from the bottom of the image and the fruit hang at
## the top. Albedo is a grey shading (vertex colour gives green -> red).
static func make_fruit_texture(single: bool = false) -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 190)
	var base: Vector2 = Vector2(0.5, 1.0)
	var cherries: Array[Array] = [[Vector2(0.30, 0.34), 0.17], [Vector2(0.68, 0.30), 0.18], [Vector2(0.50, 0.12), 0.15]]
	if single:
		# One large pome (apple, pear) on a short stalk.
		cherries = [[Vector2(0.50, 0.42), 0.36]]
	for c: Array in cherries:
		var p: Vector2 = c[0]
		_stalk(data, n, base, Vector2(lerpf(base.x, p.x, 0.3), lerpf(base.y, p.y, 0.5)), p - Vector2(0.0, c[1] * 0.8), 0.010, Color(0.50, 0.60, 0.30))
	for c: Array in cherries:
		var p: Vector2 = c[0]
		var rad: float = c[1]
		var x0: int = maxi(0, int((p.x - rad * 1.2) * n))
		var x1: int = mini(n - 1, int((p.x + rad * 1.2) * n))
		var y0: int = maxi(0, int((p.y - rad * 1.2) * n))
		var y1: int = mini(n - 1, int((p.y + rad * 1.2) * n))
		for yi: int in range(y0, y1 + 1):
			for xi: int in range(x0, x1 + 1):
				var q: Vector2 = Vector2((float(xi) + 0.5) / n - p.x, (float(yi) + 0.5) / n - p.y)
				var r: float = q.length() / rad
				if r > 1.05:
					continue
				var a: float = clampf((1.0 - r) * rad * n + 0.5, 0.0, 1.0)
				var qn: Vector2 = q / rad
				var z: float = sqrt(maxf(0.0, 1.0 - qn.length_squared()))
				var nrm: Vector3 = Vector3(qn.x, qn.y, z)
				var diff: float = clampf(nrm.dot(Vector3(-0.45, -0.6, 0.65).normalized()), 0.0, 1.0)
				var v: float = 0.50 + 0.50 * diff
				# Stem dimple at the top and a small specular highlight.
				v *= 1.0 - 0.45 * smoothstep(0.30, 0.0, (qn - Vector2(0.0, -0.78)).length())
				var spec: float = pow(clampf(nrm.dot(Vector3(-0.35, -0.5, 0.79).normalized()), 0.0, 1.0), 28.0)
				var col: Color = Color(v, v, v).lerp(Color(1.4, 1.4, 1.4), spec * 0.8)
				col = Color(minf(col.r, 1.0), minf(col.g, 1.0), minf(col.b, 1.0))
				_put(data, n, xi, yi, col.r, col.g, col.b, a)
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Spiny capsules (horse chestnut husks): `count` round capsules on short stalks from a common point at the bottom of
## the card, each covered with short conical spines (seen on the outline and, on the face, as small dark-based points).
## Grey shading as make_fruit_texture; the vertex colour gives the hue (green, then brown when ripe).
static func make_spiny_fruit_texture(count: int = 3) -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 170)
	var base: Vector2 = Vector2(0.5, 1.0)
	var all: Array[Array] = [[Vector2(0.50, 0.38), 0.26], [Vector2(0.27, 0.62), 0.21], [Vector2(0.74, 0.60), 0.22]]
	var balls: Array[Array] = all.slice(0, clampi(count, 1, 3))
	for c: Array in balls:
		var p: Vector2 = c[0]
		_stalk(data, n, base, Vector2(lerpf(base.x, p.x, 0.4), lerpf(base.y, p.y, 0.4)), p + Vector2(0.0, c[1] * 0.8), 0.012, Color(0.50, 0.55, 0.32))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4421
	for c: Array in balls:
		var p: Vector2 = c[0]
		var rad: float = c[1]
		# Spines: angles around the outline (outward points) and points on the face.
		var tips: Array[Vector2] = []
		for k: int in 22:
			tips.append(Vector2.from_angle(TAU * (k + rng.randf_range(-0.3, 0.3)) / 22.0))
		var dots: Array[Vector2] = []
		for k: int in 26:
			var a: float = rng.randf() * TAU
			dots.append(Vector2.from_angle(a) * sqrt(rng.randf()) * 0.85)
		var ext: float = 1.3
		var x0: int = maxi(0, int((p.x - rad * ext) * n))
		var x1: int = mini(n - 1, int((p.x + rad * ext) * n))
		var y0: int = maxi(0, int((p.y - rad * ext) * n))
		var y1: int = mini(n - 1, int((p.y + rad * ext) * n))
		for yi: int in range(y0, y1 + 1):
			for xi: int in range(x0, x1 + 1):
				var q: Vector2 = Vector2((float(xi) + 0.5) / n - p.x, (float(yi) + 0.5) / n - p.y)
				var qn: Vector2 = q / rad
				var r: float = qn.length()
				# Outline spine: a thin cone from the surface out to 1.25 radii.
				var spine: float = 0.0
				if r > 0.95 and r < 1.25:
					var dir: Vector2 = qn / maxf(r, 1e-4)
					for t: Vector2 in tips:
						var across: float = absf(dir.cross(t))
						var w: float = 0.06 * (1.25 - r) / 0.3
						if dir.dot(t) > 0.0 and across < w:
							spine = 1.0
							break
				if r > 1.0 and spine <= 0.0:
					continue
				var a2: float = clampf((1.0 - r) * rad * n + 0.5, 0.0, 1.0) if spine <= 0.0 else 1.0
				var z: float = sqrt(maxf(0.0, 1.0 - minf(qn.length_squared(), 1.0)))
				var nrm: Vector3 = Vector3(qn.x, qn.y, z).normalized()
				var diff: float = clampf(nrm.dot(Vector3(-0.45, -0.6, 0.65).normalized()), 0.0, 1.0)
				var v: float = 0.45 + 0.50 * diff
				if spine > 0.0:
					v = 0.55
				else:
					for d: Vector2 in dots:
						var dd: float = (qn - d).length()
						if dd < 0.07:
							v = lerpf(v * 0.6, minf(v * 1.3, 1.0), dd / 0.07)  # spine base shadow, lit tip
							break
				_put(data, n, xi, yi, v, v, v, a2)
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static var _spiny_tex: ImageTexture = null
## Fruit card picture: spiny capsules when the husk has spines (TreeSim.get_fruit_spines), else `fallback`.
static func fruit_card_texture(spines: int, fallback: ImageTexture) -> ImageTexture:
	if spines <= 0:
		return fallback
	if _spiny_tex == null:
		_spiny_tex = make_spiny_fruit_texture()
	return _spiny_tex


## A pendent woody cone (Picea, Pinus, Larix: `erect` false) or an erect cone (Abies: `erect` true), drawn as an
## elongated ovoid of overlapping scales. Same conventions as make_fruit_texture (stalk at the bottom of the image
## = the attachment, v = 0 at the distal end; grey shading, vertex colour gives the hue). Conifer strobili (the
## "flowers" of the flower mesh) use the same picture, small and tinted red.
static func make_cone_texture(slender: float = 0.32) -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 160)
	var c: Vector2 = Vector2(0.5, 0.47)
	var half_len: float = 0.40
	var half_w: float = half_len * clampf(slender, 0.15, 0.8)
	_stalk(data, n, Vector2(0.5, 1.0), Vector2(0.5, 0.94), Vector2(0.5, c.y + half_len * 0.95), 0.012, Color(0.45, 0.35, 0.25))
	for yi: int in n:
		for xi: int in n:
			var q: Vector2 = Vector2((float(xi) + 0.5) / n - c.x, (float(yi) + 0.5) / n - c.y)
			var ty: float = q.y / half_len  # -1 distal tip .. 1 base
			if absf(ty) > 1.0:
				continue
			# Ovoid outline, blunt at the base, tapering to the tip.
			var prof: float = sqrt(maxf(0.0, 1.0 - ty * ty)) * (0.78 + 0.22 * ty)
			var w: float = half_w * prof
			var d: float = (w - absf(q.x)) * n
			var a: float = clampf(d + 0.5, 0.0, 1.0)
			if a <= 0.0:
				continue
			# Scales: a lattice of rounded tiles, each lighter at its exposed tip (round body shading).
			var u: float = q.x / maxf(w, 1e-4)
			var row: float = (ty + 1.0) * 9.0
			var col: float = u * 2.2 + 0.5 * floorf(row)
			var fr: Vector2 = Vector2(fposmod(col, 1.0) - 0.5, fposmod(row, 1.0) - 0.5)
			var scale_v: float = 0.55 + 0.45 * clampf(1.0 - fr.length() * 1.6, 0.0, 1.0)
			var body: float = 0.55 + 0.45 * sqrt(maxf(0.0, 1.0 - u * u)) * (0.9 - 0.25 * u)
			var v: float = body * scale_v
			_put(data, n, xi, yi, v, v * 0.97, v * 0.94, a)
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Two winged samaras (Acer, Fraxinus-like) hanging from the attachment, grey shading.
## Samaras, near-white (the vertex colour gives green -> brown). `shape` (TreeSim.get_samara_shape):
## 0 a pair of winged nutlets joined at the base on one stalk (maples), the wings `angle_deg` apart (0 = 58);
## 1 a hanging bunch of single samaras, each a seed at the base of a long narrow wing (ash);
## 2 a cluster of round papery wings, a seed in the middle near the notched top (elm).
static func make_samara_texture(shape: int = 0, angle_deg: float = 0.0) -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 170)
	var base: Vector2 = Vector2(0.5, 1.0)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2207 + shape
	match shape:
		1:
			# A branched stalk, 7 samaras hanging from its tips (drawn upwards: the card hangs from the shoot).
			var fork: Vector2 = Vector2(0.5, 0.86)
			_stalk(data, n, base, base.lerp(fork, 0.5), fork, 0.009, Color(0.45, 0.42, 0.30))
			for k: int in 9:
				var a: float = deg_to_rad(lerpf(-62.0, 62.0, float(k) / 8.0) + rng.randf_range(-7.0, 7.0))
				var att: Vector2 = fork + Vector2(sin(a), -cos(a)) * rng.randf_range(0.05, 0.16)
				_stalk(data, n, fork, fork.lerp(att, 0.5), att, 0.004, Color(0.45, 0.42, 0.30))
				_paint_wing(data, n, att, a + rng.randf_range(-0.12, 0.12), rng.randf_range(0.40, 0.50), 0.042, 0.3)
		2:
			var hub: Vector2 = Vector2(0.5, 0.80)
			_stalk(data, n, base, base.lerp(hub, 0.5), hub, 0.009, Color(0.45, 0.42, 0.30))
			var discs: Array[Array] = []
			for k: int in 11:
				var a: float = deg_to_rad(rng.randf_range(-70.0, 70.0))
				var c: Vector2 = hub + Vector2(sin(a), -cos(a)) * rng.randf_range(0.18, 0.55)
				discs.append([c, rng.randf_range(0.10, 0.13), a])
			discs.sort_custom(func(x: Array, y: Array) -> bool: return x[0].y < y[0].y)
			for d: Array in discs:
				_stalk(data, n, hub, hub.lerp(d[0], 0.5), d[0], 0.003, Color(0.48, 0.45, 0.32))
			for d: Array in discs:
				_paint_disc_samara(data, n, d[0], d[1], d[2])
		_:
			var half: float = deg_to_rad(0.5 * (angle_deg if angle_deg > 0.0 else 58.0))
			for side: float in [-1.0, 1.0]:
				var seed_c: Vector2 = Vector2(0.5 + 0.06 * side, 0.62)
				_stalk(data, n, base, Vector2(0.5, 0.82), seed_c, 0.008, Color(0.5, 0.45, 0.32))
				_paint_wing(data, n, seed_c, side * half, 0.57, 0.11, 0.15)
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## One samara wing from its seed at `seed_c`, along angle `a` (0 = up the image), `ln` long, `w` wide at most; the
## seed is the first `seed_share` of its length, darker and plumper; fine veins run along the wing.
static func _paint_wing(data: PackedByteArray, n: int, seed_c: Vector2, a: float, ln: float, w: float, seed_share: float) -> void:
	var ax: Vector2 = Vector2(sin(a), -cos(a))
	var pr: Vector2 = Vector2(-ax.y, ax.x)
	var tip: Vector2 = seed_c + ax * ln
	var x0: int = maxi(0, int((minf(seed_c.x, tip.x) - w * 1.3) * n))
	var x1: int = mini(n - 1, int((maxf(seed_c.x, tip.x) + w * 1.3) * n))
	var y0: int = maxi(0, int((minf(seed_c.y, tip.y) - w * 1.3) * n))
	var y1: int = mini(n - 1, int((maxf(seed_c.y, tip.y) + w * 1.3) * n))
	for yi: int in range(y0, y1 + 1):
		for xi: int in range(x0, x1 + 1):
			var p: Vector2 = Vector2((float(xi) + 0.5) / n, (float(yi) + 0.5) / n) - seed_c
			var t: float = p.dot(ax) / ln
			if t < -0.06 or t > 1.0:
				continue
			var s2: float = p.dot(pr)
			# Wing widest two thirds out, rounded tip; the seed a plump swelling at the base.
			var ww: float = w * pow(sin(PI * clampf(t * 0.9 + 0.08, 0.0, 1.0)), 0.7) * (0.55 + 0.45 * t)
			if t < seed_share:
				ww = maxf(ww, w * 0.5 * sin(PI * clampf((t + 0.06) / (seed_share + 0.06), 0.0, 1.0)))
			var a2: float = clampf((ww - absf(s2)) * n + 0.5, 0.0, 1.0)
			if a2 <= 0.0:
				continue
			var v: float = 0.70 + 0.25 * t
			if fposmod(s2 / maxf(w, 0.01) * 4.0 + t * 1.5, 1.0) < 0.12:
				v -= 0.06  # veins
			if t < seed_share:
				v = 0.52 + 0.12 * (1.0 - absf(s2) / maxf(ww, 0.001))
			_put(data, n, xi, yi, v, v, v * 0.95, a2)


## A round samara (elm): a papery disc of radius `rad` with a small notch at the top, the seed a darker oval above its
## centre, the wing edge a little paler.
static func _paint_disc_samara(data: PackedByteArray, n: int, c: Vector2, rad: float, a: float) -> void:
	var up: Vector2 = Vector2(sin(a), -cos(a))
	var rt: Vector2 = Vector2(-up.y, up.x)
	for yi: int in range(maxi(0, int((c.y - rad) * n)), mini(n - 1, int((c.y + rad) * n)) + 1):
		for xi: int in range(maxi(0, int((c.x - rad) * n)), mini(n - 1, int((c.x + rad) * n)) + 1):
			var q: Vector2 = Vector2((float(xi) + 0.5) / n, (float(yi) + 0.5) / n) - c
			var lq: Vector2 = Vector2(q.dot(rt), q.dot(up)) / rad
			var r: float = Vector2(lq.x, lq.y * 1.1).length()
			var notch: float = 0.25 * maxf(0.0, 1.0 - absf(lq.x) * 5.0) * float(lq.y > 0.5)
			var d: float = (1.0 - notch - r) * rad * n
			var al: float = clampf(d + 0.5, 0.0, 1.0)
			if al <= 0.0:
				continue
			var v: float = 0.80 + 0.12 * r
			var sd: float = Vector2(lq.x / 0.28, (lq.y - 0.22) / 0.36).length()
			if sd < 1.0:
				v = 0.55 + 0.15 * (1.0 - sd)
			_put(data, n, xi, yi, v, v, v * 0.95, al)


## Acorns (FruitKind Acorn): a long common peduncle rising from the bottom-centre (the card hangs from the shoot), two
## or three acorns at its end, each an ovoid nut with a short point seated in a scaly cupule that covers its base.
## Near-white, the vertex colour gives green -> brown.
static func make_acorn_texture() -> ImageTexture:
	var n: int = BLOSSOM_SIZE
	var data: PackedByteArray = _new_card_image(n, 160)
	var base: Vector2 = Vector2(0.5, 1.0)
	var end: Vector2 = Vector2(0.52, 0.58)
	_stalk(data, n, base, Vector2(0.46, 0.75), end, 0.010, Color(0.50, 0.48, 0.36), 0.008)
	var nuts: Array = [[0.05, 0.7], [-0.85, 0.85], [0.8, 0.8]]
	for nt: Array in nuts:
		var a: float = float(nt[0])
		var sc: float = float(nt[1])
		var ax: Vector2 = Vector2(sin(a), -cos(a))
		var pr: Vector2 = Vector2(-ax.y, ax.x)
		var cup_c: Vector2 = end + ax * 0.13 * sc
		var ln: float = 0.40 * sc
		var wd: float = 0.13 * sc
		_stalk(data, n, end, end.lerp(cup_c, 0.5), cup_c, 0.007, Color(0.50, 0.48, 0.36))
		var lo: Vector2 = cup_c - Vector2(1, 1) * (ln + wd)
		var hi: Vector2 = cup_c + Vector2(1, 1) * (ln + wd)
		for yi: int in range(maxi(0, int(lo.y * n)), mini(n - 1, int(hi.y * n)) + 1):
			for xi: int in range(maxi(0, int(lo.x * n)), mini(n - 1, int(hi.x * n)) + 1):
				var p: Vector2 = Vector2((float(xi) + 0.5) / n, (float(yi) + 0.5) / n) - cup_c
				var t: float = p.dot(ax) / ln       # 0 at the cupule's base, 1 at the nut's tip
				var s2: float = p.dot(pr) / wd
				if t < -0.05 or t > 1.0:
					continue
				# Nut: an ellipsoid, rounded at both ends, with a short point at the tip.
				var nw: float = sqrt(maxf(0.0, 1.0 - pow((t - 0.47) / 0.49, 2.0))) * 0.78
				if t > 0.93:
					nw = maxf(nw, 0.10 * (1.0 - t) / 0.07)
				var in_nut: bool = absf(s2) < nw and t > 0.08
				# Cupule: a shallow cup over the lowest quarter, a little wider than the nut, its rim level.
				var cw: float = 0.86 * sqrt(clampf((t + 0.05) / 0.3, 0.0, 1.0))
				var in_cup: bool = t < 0.27 and absf(s2) < cw
				if not in_nut and not in_cup:
					continue
				var v: float
				if in_cup:
					# Overlapping scales: a fine diamond pattern, lit from the left.
					var sx: float = fposmod(s2 * 6.0 + t * 18.0, 1.0)
					var sy: float = fposmod(-s2 * 6.0 + t * 18.0, 1.0)
					v = 0.55 + 0.12 * (1.0 - absf(s2)) - 0.08 * float(sx < 0.18 or sy < 0.18)
				else:
					# Smooth glossy nut with faint lengthwise stripes and a highlight.
					var z: float = sqrt(maxf(0.0, 1.0 - pow(s2 / maxf(nw, 0.05), 2.0)))
					v = 0.62 + 0.28 * z * (0.7 + 0.3 * float(s2 < 0.0))
					v -= 0.04 * float(fposmod(s2 * 5.0, 1.0) < 0.15)
					if absf(s2 + 0.35 * nw) < 0.12 and t > 0.35 and t < 0.7:
						v = minf(v + 0.2, 1.0)
					if t > 0.95:
						v = 0.45  # the dark point at the tip
				var edge: float = clampf((maxf(nw if in_nut else 0.0, cw if in_cup else 0.0) - absf(s2)) * wd * n + 0.5, 0.0, 1.0)
				_put(data, n, xi, yi, v, v * 0.98, v * 0.92, edge)
	var img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## One material for the flower mesh: cards with vertex alpha >= 0.75 are blossoms, the others fruit.
## Visibility is per card: a hash of the card's index (`card_hash`, the same in GDScript: the Pl@ntNet views aim at
## a card that is drawn) is compared with the current flower / fruit density (petal fall thins the blossoms out card
## by card instead of fading them).
## Fruit card picture of a species: its fruit kind (TreeSim.get_fruit_kind), or 100 when a cluster holds a single
## fruit (a large pome, or a fruit not much smaller than its cluster: same rule as the 3D fruits of
## dendro_core::Simulation::blossom_layout), drawn alone on a short stalk.
static func fruit_look_kind(sim: TreeSim) -> int:
	var kind: int = sim.get_fruit_kind()
	if kind == 2 and (sim.get_samara_shape() != 0 or sim.get_samara_angle_deg() > 0.0):
		return 2000 + sim.get_samara_shape() * 200 + clampi(int(sim.get_samara_angle_deg()), 0, 199)
	var cluster: float = sim.get_fruit_cluster_cm()
	if kind in [0, 1] and (cluster >= 5.0 and kind == 0 or sim.get_fruit_diameter_cm() * 1.5 >= cluster):
		return 100
	return kind


static var _fruit_tex: Dictionary = {}
## [flower texture, fruit texture] of a fruit look (fruit_look_kind), generated once per look.
static func fruit_textures(kind: int) -> Array:
	if _fruit_tex.is_empty():
		_fruit_tex[-1] = [make_flower_texture(), make_fruit_texture()]
	if not _fruit_tex.has(kind):
		match kind:
			3, 4:  # cones: the female strobili (the "flowers") are small cones too
				var cone: ImageTexture = make_cone_texture(0.32 if kind == 3 else 0.42)
				_fruit_tex[kind] = [cone, cone]
			2:
				_fruit_tex[kind] = [_fruit_tex[-1][0], make_samara_texture()]
			8:
				_fruit_tex[kind] = [_fruit_tex[-1][0], make_acorn_texture()]
			100:
				_fruit_tex[kind] = [_fruit_tex[-1][0], make_fruit_texture(true)]
			_:
				if kind >= 2000:  # samaras of a given shape and angle (fruit_look_kind)
					_fruit_tex[kind] = [_fruit_tex[-1][0], make_samara_texture((kind - 2000) / 200, float((kind - 2000) % 200))]
				else:
					_fruit_tex[kind] = _fruit_tex[-1]
	return _fruit_tex[kind]


static func card_hash(card: int) -> float:
	# Hash PCG d'un entier sur 32 bits, comme card_hash01 du shader de make_flower_material.
	var h: int = (card * 747796405 + 2891336453) & 0xFFFFFFFF
	h = (((h >> ((h >> 28) + 4)) ^ h) * 277803737) & 0xFFFFFFFF
	h = (h >> 22) ^ h
	return float(h >> 8) / 16777216.0


static func make_flower_material(flower_tex: ImageTexture, fruit_tex: ImageTexture) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
uniform sampler2D flower_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D fruit_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float flower_keep = 1.0;
uniform float fruit_keep = 1.0;
// Same as the leaves (make_leaf_material): on a horse chestnut in bloom seen whole, 12 % more white than without.
uniform float mip_alpha_boost = 0.22;
varying flat float card_hash;
varying flat float is_fruit;
""" + WindSway.GLSL + """
float card_hash01(uint i) {
	uint h = i * 747796405u + 2891336453u;
	h = ((h >> ((h >> 28u) + 4u)) ^ h) * 277803737u;
	h = (h >> 22u) ^ h;
	return float(h >> 8u) / 16777216.0;
}
void vertex() {
	VERTEX = wind_sway(VERTEX);
	card_hash = card_hash01(uint(VERTEX_ID) / 4u);
	is_fruit = COLOR.a < 0.75 ? 1.0 : 0.0;
}
void fragment() {
	float keep = mix(flower_keep, fruit_keep, is_fruit);
	if (card_hash > keep) {
		discard;
	}
	vec4 tf = texture(flower_tex, UV);
	vec4 tr = texture(fruit_tex, UV);
	vec4 t = mix(tf, tr, is_fruit);
	// Couleur de la fiche en sRGB, comme la texture (source_color) : en linéaire pour ALBEDO.
	vec3 vc = COLOR.rgb;
	ALBEDO = t.rgb * mix(vc / 12.92, pow((vc + 0.055) / 1.055, vec3(2.4)), step(0.04045, vc));
	// Mip-mapping averages the cut-outs away at a distance: push the alpha back up, the more the coarser the mip
	// level (as the leaves, make_leaf_material), so a crown in bloom stays a cloud.
	vec2 tsize = vec2(textureSize(flower_tex, 0));
	vec2 dx = dFdx(UV * tsize);
	vec2 dy = dFdy(UV * tsize);
	float lod = max(0.0, 0.5 * log2(max(dot(dx, dx), dot(dy, dy))));
	ALPHA = clamp((t.a - 0.15) * 1.7 * (1.0 + mip_alpha_boost * lod), 0.0, 1.0);
	// Cut out, not blended: blended, the cards were drawn in the transparent pass and the leaves behind a horse
	// chestnut candle covered it (two flower close-ups out of four showed no candle).
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = mix(0.8, 0.35, is_fruit);
	SPECULAR = mix(0.2, 0.6, is_fruit);
	BACKLIGHT = ALBEDO * 0.35 * (1.0 - is_fruit);
	EMISSION = ALBEDO * 0.22 * (1.0 - is_fruit);
}
"""
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("flower_tex", flower_tex)
	m.set_shader_parameter("fruit_tex", fruit_tex)
	return m
