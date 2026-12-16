extends SceneTree
var out:= "/home/user/shots/"
func _wait(n: int) -> void:
	for i in n:
		await process_frame
func _snap(name: String) -> void:
	await _wait(40)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out + name + ".png")
	print("shot ", name)
func _find(kind: String) -> Array:
	var rows: Array = Run.map["rows"]
	for r in rows.size():
		for c in rows[r].size():
			if rows[r][c].get("kind", "") == kind:
				return [r, c]
	return []
func _initialize() -> void:
	Settings.load_and_apply()
	Settings.intro_seen = true
	Settings.skip_narration = true
	load("res://scripts/title.gd").settings_loaded = true
	L.set_lang("ja", self)
	load("res://scripts/guide.gd").enabled = false
	await process_frame
	var mode: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "camp"
	load("res://scripts/battle.gd").new_run(Origins.DEFAULT, 0, [], [])
	Run.gold = 240
	Run.edict_shown = true
	Run.provisions = []
	var kind:= mode.split("_")[0]
	if kind == "map":
		change_scene_to_file("res://map.tscn")
		await _wait(60)
		await _snap(mode)
		quit()
		return
	if kind != "camp":
		var f:= _find(kind)
		print("found ", f)
		if f.size() > 0:
			Run.map_pos = [f[0], f[1]]
			Run.place = "site"
			print("cur ", WorldMap.current().get("kind",""))
	change_scene_to_file(UI.CAMP_SCENE)
	await _wait(60)
	if mode.contains("_"):
		current_scene.open_store(mode.split("_")[1])
	await _snap(mode)
	quit()
