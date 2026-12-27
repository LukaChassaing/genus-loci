extends Node
## Outil : enregistre l'atlas HD des feuilles (FoliageHd.atlas, albédo) des plantes demandées, pour les regarder de
## près sans faire pousser d'arbre, et les images des fleurs en carte (fleur_forme_<n>.png). DENDRO_FEUILLES_IDS=id1,id2 (défaut : toutes), DENDRO_FEUILLES_OUT=<dossier absolu>.
## Lancer : godot --headless --path godot res://atlas_feuilles.tscn


func _ready() -> void:
	var out: String = OS.get_environment("DENDRO_FEUILLES_OUT")
	if out == "":
		out = ProjectSettings.globalize_path("res://../target/feuilles")
	DirAccess.make_dir_recursive_absolute(out)
	# Les images des fleurs en carte (ProcTextures.flower_texture, formes 1 à 4).
	for shape: int in range(1, 5):
		var fimg: Image = ProcTextures.flower_texture(shape, null).get_image()
		fimg.clear_mipmaps()
		fimg.save_png(out.path_join("fleur_forme_%d.png" % shape))
	for k: int in [2, 8, 2200, 2400, 2090]:  # samares (paire, simple, ronde, paire à 90°), glands
		var timg: Image = (ProcTextures.fruit_textures(k)[1] as ImageTexture).get_image()
		timg.clear_mipmaps()
		timg.save_png(out.path_join("fruit_%d.png" % k))
	var reg: TreeSim = TreeSim.new()
	var ids: PackedStringArray = reg.get_species_ids()
	var only: String = OS.get_environment("DENDRO_FEUILLES_IDS")
	for i: int in ids.size():
		if only != "" and not ids[i] in only.split(","):
			continue
		var t: TreeSim = TreeSim.new()
		t.set_species(i)
		t.reset(1)
		var a: Array = FoliageHd.atlas(t)
		var img: Image = (a[0] as ImageTexture).get_image()
		img.clear_mipmaps()
		img.save_png(out.path_join(ids[i] + ".png"))
		print("[feuilles] ", ids[i])
	get_tree().quit()
