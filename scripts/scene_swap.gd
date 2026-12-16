class_name SceneSwap
extends Node





const OUT:= 0.08
const IN:= 0.2
const SETTLE_FRAMES:= 3

static var busy:= false

static var force:= false

var base_db:= 0.0



static func go(tree: SceneTree, path: String) -> void:
	# 管理者モードでは、出来事の画面を「団長の日誌」の見た目で開く
	if path == UI.EVENT_SCENE and Admin.new_ui():
		path = UI2.EVENT_SCENE
	if not use_fade() or busy:
		tree.change_scene_to_file(path)
		return
	busy = true
	var node:= SceneSwap.new()
	node.name = "SceneSwap"
	tree.root.add_child(node)
	node._run(path)


static func use_fade() -> bool:
	return force or OS.has_feature("web")


func _run(path: String) -> void:
	base_db = AudioServer.get_bus_volume_db(0)
	var tween:= create_tween()
	tween.tween_method(_set_level, 1.0, 0.0, OUT)
	await tween.finished
	await get_tree().process_frame
	SceneSwap.go(get_tree(), path)
	await get_tree().scene_changed
	for i in SETTLE_FRAMES:
		await get_tree().process_frame
	tween = create_tween()
	tween.tween_method(_set_level, 0.0, 1.0, IN)
	await tween.finished
	AudioServer.set_bus_volume_db(0, base_db)
	busy = false
	queue_free()


func _set_level(k: float) -> void:
	AudioServer.set_bus_volume_db(0, base_db + linear_to_db(maxf(k, 0.0001)))
