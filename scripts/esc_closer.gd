class_name EscCloser
extends Node
# 置いた画面を Esc で閉じる（オプションなど）

var on_escape: Callable


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if on_escape.is_valid():
			on_escape.call()
