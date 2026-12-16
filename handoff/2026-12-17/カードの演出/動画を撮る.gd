extends SceneTree
var CARDS:= ["slash","ax_reckless","armor_piercer","dr_fire_sweep","tech_bowl_over_3","rgtc_spear_front","poison_mist","bg_net","bg_prayer","bg_meal","tech_rally_4","tg_first_aid","fighting_spirit","bg_courier","bg_flee","bn_drum","thrust"]
var frame:= 0
func _wait(n: int) -> void:
	for i in n:
		await process_frame
func _initialize() -> void:
	Settings.load_and_apply()
	Settings.intro_seen = true
	Settings.skip_narration = true
	load("res://scripts/title.gd").settings_loaded = true
	L.set_lang("ja", self)
	load("res://scripts/guide.gd").enabled = false
	await process_frame
	load("res://scripts/battle.gd").new_run(Origins.DEFAULT, 0, [], [])
	Run.edict_shown = true
	Run.provisions = []
	var rows: Array = Run.map["rows"]
	for r in rows.size():
		for c in rows[r].size():
			if rows[r][c].get("kind", "") == "fight":
				Run.map_pos = [r, c]
				break
	change_scene_to_file(UI.BATTLE_SCENE)
	await _wait(240)
	pass
	var b = current_scene
	var label:= Label.new()
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	label.position = Vector2(500, 60)
	label.z_index = 100
	b.add_child(label)
	var mercs: Array = b.merc_views.keys()
	for id in CARDS:
		var card: CardData = load("res://cards/%s.tres" % id)
		card.source_path = "res://cards/%s.tres" % id
		var user = mercs[1]
		var uv = b.merc_views[user]
		var foes: Array = b._living_enemies()
		var hit: Array = foes if (card.target_all or card.front_count > 0) else foes.slice(0, 1)
		var results:= []
		if card.damage > 0:
			for i in hit.size():
				results.append({ "view": b._view_of(hit[i]), "dealt": card.damage * maxi(card.hits, 1), "max_hp": 20, "blocked": 0, "absorbed": 0, "first": i == 0, "index": i, "stopped": false })
		var debuffed:= []
		if not card.enemy_statuses.is_empty() or not card.all_enemy_statuses.is_empty():
			for e in (foes if not card.all_enemy_statuses.is_empty() or card.target_all else foes.slice(0, 1)):
				debuffed.append(b._view_of(e))
		var guarded:= []
		if card.block > 0 or card.block_self > 0:
			guarded = [uv]
		if card.block_all > 0:
			guarded = b._views_of(b._living_mercs())
		var rallied: Array = b._views_of(b._living_mercs()) if not card.allies_statuses.is_empty() else []
		if id == "thrust":
			hit[0].hp = 0
		label.text = card.shown_name()
		b._show_card_effects(card, user, b._hand_card_center(1), results, debuffed, guarded, rallied)
		for k in 36:
			await RenderingServer.frame_post_draw
			root.get_viewport().get_texture().get_image().save_jpg("/tmp/fxshots/f%04d.jpg" % frame, 0.9)
			frame += 1
			await process_frame
		await _wait(10)
	print("frames ", frame)
	quit()
