extends SceneTree
func _initialize():
	await process_frame
	var E = load("res://scripts/equipment.gd")
	var F = load("res://scripts/fittings.gd")
	var out := []
	for id in E.ITEMS:
		var it: Dictionary = E.ITEMS[id]
		if it.get("slot","") != E.ARMOR: continue
		out.append("armor\t%s\t%s" % [L.t(it.get("name","")), E.describe(id).replace("\n"," / ")])
	for id in F.FITTINGS:
		out.append("fitting\t%s\t%s" % [L.t(F.FITTINGS[id].get("name","")) if F.FITTINGS[id] is Dictionary else id, F.describe(id).replace("\n"," / ")])
	var f = FileAccess.open("/tmp/other_items.tsv", FileAccess.WRITE)
	f.store_string("\n".join(out)); f.close()
	quit()
