class_name PlotBench
extends RefCounted
## Banc « parcelle » (DENDRO_PLOT=n, avec DENDRO_BENCH et DENDRO_STATIC=1, ou DENDRO_SHOT) : l'arbre du mode libre
## et n - 1 voisins de la même espèce, au même âge, poussés chacun de sa graine (graine de l'arbre + 1, + 2…) et
## posés en couronne autour de lui. Les voisins sont des PlantMount : bois, feuilles et fleurs, sans racines ni sol.
## Sert à mesurer le coût du feuillage de plusieurs arbres (niveaux de détail) ; aucune compétition entre eux.


## Monte les voisins sous `host` et renvoie les montures. `crown` : largeur de la couronne de l'arbre principal (m),
## qui fixe l'espacement.
static func spawn(host: Node3D, sim: TreeSim, n: int, seed0: int, days: float, crown: float) -> Array[PlantMount]:
	var out: Array[PlantMount] = []
	var others: int = clampi(n - 1, 0, 24)
	var spacing: float = maxf(crown * 1.05, 6.0)
	var t0: int = Time.get_ticks_msec()
	for i: int in others:
		var t: TreeSim = TreeSim.new()
		t.set_soil(sim.get_soil())
		t.set_species(sim.get_species())
		t.reset(seed0 + 1 + i)
		var left: float = days
		while left > 0.0:
			var c: float = minf(left, 365.0)
			t.advance_days(c)
			left -= c
		var m: PlantMount = PlantMount.new()
		m.name = "Voisin%d" % (i + 1)
		host.add_child(m)
		m.mount(t)
		# Première couronne à 1 espacement (6 places), la suivante à 2 (12 places)…
		var ring: int = 1 if i < 6 else 2
		var slots: int = 6 * ring
		var k: int = i if ring == 1 else i - 6
		var a: float = TAU * (float(k) + 0.5 * float(ring - 1)) / float(slots)
		m.position = Vector3(cos(a), 0.0, sin(a)) * spacing * float(ring)
		m.rotation.y = 1.7 * float(i + 1)
		out.append(m)
	print("[dendro][plot] %d voisins montés en %d ms (espacement %.1f m)" % [others, Time.get_ticks_msec() - t0, spacing])
	return out
