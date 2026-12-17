extends SceneTree
func _initialize():
	await process_frame
	var out := []
	for id in FileAccess.get_file_as_string("/tmp/fxs/used.txt").split("\n"):
		if id == "": continue
		if not ResourceLoader.exists("res://cards/%s.tres" % id): continue
		var c: CardData = load("res://cards/%s.tres" % id)
		var st := []
		for d in [c.enemy_statuses, c.all_enemy_statuses, c.hit_statuses]: st += d.keys()
		var ss := []
		for d in [c.self_statuses, c.allies_statuses, c.receiver_statuses, c.guard_statuses]: ss += d.keys()
		var blk: int = c.block + c.block_self + c.block_front + c.block_all + c.fence_hp
		out.append("\t".join([id, c.shown_name(), c.motion(), str(c.damage), str(c.hits), str(blk), ",".join(st), ",".join(ss), str(c.heal_owner + c.heal_ally), str(c.draw + c.once_draw + c.kill_draw), str(c.energy_gain + c.next_energy), str(c.target_all or c.front_count > 0), str(c.reach), str(c.cost), str(c.technique), c.describe_for_tier(1).replace("\n", " / ")]))
	var f = FileAccess.open("/tmp/snd_cards.tsv", FileAccess.WRITE)
	f.store_string("\n".join(out)); f.close()
	quit()
