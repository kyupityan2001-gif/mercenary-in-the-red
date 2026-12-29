extends Button





var avoid: Callable
# 見えている札。ここは、印と重なっていても必ず押せる
var face: Control


func _has_point(point: Vector2) -> bool:
	if not Rect2(Vector2.ZERO, size).has_point(point):
		return false
	if face != null and Rect2(face.position, face.size).has_point(point):
		return true
	if avoid.is_valid() and avoid.call(get_global_transform() * point):
		return false
	return true
