extends SceneTree
func _initialize():
	await process_frame
	var out := []
	for id in FileAccess.get_file_as_string("/tmp/fxs/used.txt").split("\n"):
		if id == "": continue
		var c: CardData = load("res://cards/%s.tres" % id)
		if c == null: continue
		out.append("%s\t%s\t%d\t%s" % [id, c.shown_name(), c.cost, c.describe_for_tier(1).replace("\n", " / ")])
	var f = FileAccess.open("/tmp/cards.tsv", FileAccess.WRITE)
	f.store_string("\n".join(out)); f.close()
	quit()
