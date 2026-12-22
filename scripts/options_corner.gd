extends CanvasLayer
## Puts the options cog in the top-right corner of every screen that has none of its own.

const SKIP_SCENES:= []
const OWN_BUTTONS:= ["OptionsButton", "HeaderOptions"]

var button: Button
var _wait:= 0.0


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	button = OptionsMenu.make_open_button(null)
	button.name = "CornerOptions"
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.offset_left = -OptionsMenu.OPEN_SIZE - 8
	button.offset_right = -8
	button.offset_top = 8
	button.offset_bottom = 8 + OptionsMenu.OPEN_SIZE
	button.pressed.connect(_open)
	button.hide()
	add_child(button)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.25
	button.visible = _wanted()
	if button.visible:
		_dodge()


func _wanted() -> bool:
	var scene:= get_tree().current_scene
	if scene == null or not scene is Control or not scene.is_visible_in_tree():
		return false
	var path:= str(scene.scene_file_path)
	if path == "":
		path = str(scene.get_script().resource_path) if scene.get_script() != null else ""
	for skip in SKIP_SCENES:
		if path.get_file().get_basename() == skip:
			return false
	if scene.find_child("OptionsMenu", true, false) != null:
		return false
	for own in OWN_BUTTONS:
		var found:= scene.find_child(own, true, false)
		if found is CanvasItem and found.is_visible_in_tree():
			return false
	return true


func _open() -> void:
	var scene:= get_tree().current_scene
	if scene is Control:
		if scene.has_method("open_options"):
			scene.open_options()
		elif scene.has_method("_on_options_pressed"):
			scene.call("_on_options_pressed")
		else:
			OptionsMenu.open(scene, null)
		button.hide()


# 右上にほかのボタン（「戻る」など）があれば、その左へずらす
func _dodge() -> void:
	var width:= get_viewport().get_visible_rect().size.x
	var spot:= Rect2(width - OptionsMenu.OPEN_SIZE - 8, 8, OptionsMenu.OPEN_SIZE, OptionsMenu.OPEN_SIZE)
	var right_edge:= width - 8
	for _i in 4:
		var hit:= _button_at(get_tree().current_scene, spot)
		if hit == null:
			break
		right_edge = hit.get_global_rect().position.x - 6
		spot.position.x = right_edge - OptionsMenu.OPEN_SIZE
	button.offset_right = right_edge - width
	button.offset_left = button.offset_right - OptionsMenu.OPEN_SIZE


func _button_at(node: Node, spot: Rect2) -> Control:
	for child in node.get_children():
		if child is CanvasItem and not child.visible:
			continue
		if child is BaseButton and (child as Control).get_global_rect().intersects(spot):
			return child
		var found:= _button_at(child, spot)
		if found != null:
			return found
	return null
