extends SceneTree
func _initialize():
	await process_frame
	await process_frame
	print("T:", L.t("item.kind_name.axe"))
	var E = load("res://scripts/equipment.gd")
	var out := []
	for id in E.ITEMS:
		var it: Dictionary = E.ITEMS[id]
		if it.get("slot","") != E.WEAPON: continue
		out.append("%s\t%s\t%s\t%s" % [id, L.t(it.get("name","")), E.short_effect(id), E.describe(id).replace("\n"," / ")])
	var f = FileAccess.open("/tmp/weapons.tsv", FileAccess.WRITE)
	f.store_string("\n".join(out)); f.close()
	quit()
