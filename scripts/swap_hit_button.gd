extends Button





var avoid: Callable


func _has_point(point: Vector2) -> bool:
	if not Rect2(Vector2.ZERO, size).has_point(point):
		return false
	if avoid.is_valid() and avoid.call(get_global_transform() * point):
		return false
	return true
