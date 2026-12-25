extends SceneTree
# 出す前の確かめ：scripts/ の .gd をすべて読み込み、書き間違い（パースエラー）が 1つでもあれば失敗で終わる。
# 灰色の画面（野営などの画面の台本が読めない）をそのまま出さないため、build_web.sh などから呼ぶ。
func _initialize() -> void:
	var bad: Array = []
	var files: Array = []
	_collect("res://scripts", files)
	for path in files:
		var script = load(path)
		if script == null or not (script is GDScript) or not script.can_instantiate() and not script.is_abstract():
			bad.append(path)
	if bad.is_empty():
		print("check_scripts: OK (%d files)" % files.size())
		quit(0)
	else:
		for path in bad:
			printerr("check_scripts: 読めない台本: ", path)
		quit(1)


func _collect(dir: String, out: Array) -> void:
	var d:= DirAccess.open(dir)
	if d == null:
		return
	for name in d.get_files():
		if name.ends_with(".gd"):
			out.append(dir + "/" + name)
	for sub in d.get_directories():
		_collect(dir + "/" + sub, out)
