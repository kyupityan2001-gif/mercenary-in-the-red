extends Node
## Keeps every pop-up on screen.
##
## A pop-up here is a CenterContainer that fills its parent (a dimmed overlay or a
## CanvasLayer). When what it centers is bigger than the screen, the content is
## shrunk (down to MIN_SCALE). If it still does not fit, the center is put inside a
## ScrollContainer so the rest can be scrolled to (mouse wheel or drag).
## Pop-ups that fit are never touched.

const MIN_SCALE:= 0.8
const MARGIN:= 10.0
const META:= "popup_fit"

var _queued: Dictionary = {}


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	get_viewport().size_changed.connect(_refit_all)


func _on_node_added(node: Node) -> void:
	if node is CenterContainer:
		_watch.call_deferred(node)


# 呼ばれる前に消えた部品も来る（遅れて呼ぶため）。型を付けると、消えた部品で変換の失敗になるので付けない
func _watch(node) -> void:
	if not is_instance_valid(node) or not node is CenterContainer:
		return
	var center: CenterContainer = node
	if not center.is_inside_tree() or center.has_meta(META):
		return
	if not _is_popup(center):
		return
	center.set_meta(META, true)
	# When the content is shrunk, the center still asks for its unshrunk size;
	# growing both ways keeps the shrunk content in the middle of the screen.
	center.grow_horizontal = Control.GROW_DIRECTION_BOTH
	center.grow_vertical = Control.GROW_DIRECTION_BOTH
	center.resized.connect(_queue.bind(center))
	center.child_entered_tree.connect(_follow.bind(center))
	for child in center.get_children():
		_follow(child, center)
	_queue(center)


func _follow(child: Node, center: CenterContainer) -> void:
	if not child is Control:
		return
	var call:= _queue.bind(center)
	if not (child as Control).minimum_size_changed.is_connected(call):
		(child as Control).minimum_size_changed.connect(call)


func _is_popup(center: CenterContainer) -> bool:
	var parent:= center.get_parent()
	if center.has_meta("not_popup") or parent is ScrollContainer:
		return false
	if not (parent is CanvasLayer or (parent is Control and not parent is Container)):
		return false
	return center.anchor_left == 0.0 and center.anchor_top == 0.0 and center.anchor_right == 1.0 and center.anchor_bottom == 1.0


func _queue(center: CenterContainer) -> void:
	if _queued.has(center):
		return
	_queued[center] = true
	_fit.call_deferred(center)


func _refit_all() -> void:
	for node in get_tree().root.find_children("*", "CenterContainer", true, false):
		if node.has_meta(META):
			_queue(node)


## The room the pop-up may use: the area of the overlay it was put in.
func _room(center: CenterContainer) -> Vector2:
	var holder:= center.get_parent()
	if holder is Control:
		return (holder as Control).size
	return center.get_viewport_rect().size


func _fit(node) -> void:
	_queued.erase(node)
	if not is_instance_valid(node) or not node is CenterContainer:
		return
	var center: CenterContainer = node
	if not center.is_inside_tree():
		return
	var room:= _room(center) - Vector2(MARGIN, MARGIN) * 2.0
	if room.x <= 0.0 or room.y <= 0.0:
		return
	var tallest:= 0.0
	var scale:= 1.0
	for child in center.get_children():
		if not child is Control or not (child as Control).visible:
			continue
		var need: Vector2 = (child as Control).get_combined_minimum_size()
		if need.x <= 0.0 or need.y <= 0.0:
			continue
		var fit_x:= minf(1.0, room.x / need.x)
		var fit_y:= minf(1.0, room.y / need.y)
		var s:= minf(fit_x, fit_y)
		if s < MIN_SCALE:
			# Too tall even when shrunk: keep it readable and let it scroll.
			s = fit_x
		scale = minf(scale, s)
		tallest = maxf(tallest, need.y)
	for child in center.get_children():
		if not child is Control:
			continue
		var c:= child as Control
		var want:= Vector2(scale, scale)
		if c.scale != want:
			c.scale = want
		var pivot:= c.get_combined_minimum_size() * 0.5
		if c.pivot_offset != pivot:
			c.pivot_offset = pivot
	var shown:= tallest * scale
	if shown > room.y + 0.5:
		_scrolled(center, shown + MARGIN * 2.0)
	elif center.get_parent() is ScrollContainer:
		center.custom_minimum_size.y = 0.0


func _scrolled(center: CenterContainer, height: float) -> void:
	var holder:= center.get_parent()
	if not holder is ScrollContainer:
		var scroll:= ScrollContainer.new()
		scroll.name = "PopupScroll"
		scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.mouse_filter = Control.MOUSE_FILTER_PASS
		scroll.z_index = center.z_index
		var index:= center.get_index()
		holder.add_child(scroll)
		holder.move_child(scroll, index)
		center.reparent(scroll, false)
		center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.resized.connect(_queue.bind(center))
	if absf(center.custom_minimum_size.y - height) > 0.5:
		center.custom_minimum_size.y = height
