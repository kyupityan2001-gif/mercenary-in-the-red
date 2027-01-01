extends Control






const GOLD:= Color(1.0, 0.85, 0.3)
const LINE_DIM:= Color(0.4, 0.42, 0.5, 0.55)
const LINE_LIT:= Color(0.55, 1.0, 0.6)
const RING:= Color(1.0, 0.82, 0.35)

const MAP_SIZE:= Vector2(520, 540)
const ICON:= 24.0
const PAD:= Vector2(34, 22)


var info: Dictionary = {}

var spots: Array = []

var lit_edges: Array = []
var _time:= 0.0



static func open(host: Node, quest: Dictionary, hover_sound: AudioStreamPlayer = null) -> Control:
	var veil:= ColorRect.new()
	veil.name = "QuestMapPeek"
	veil.color = Color(0, 0, 0, 0.72)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.z_index = 80

	veil.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			veil.queue_free())
	host.add_child(veil)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.add_child(center)
	var panel:= PanelContainer.new()
	panel.name = "PeekPanel"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.147, 0.115, 0.09)
	style.border_color = Quests.color_of(quest.get("kind", ""))
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	box.add_child(head)
	var title_text: String = Quests.named_line(quest.get("kind", ""), quest.get("name", ""))
	var title:= UI.make_label(title_text, 18)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.custom_minimum_size.x = MAP_SIZE.x - UI.PRESS_MIN - 8
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.tooltip_text = title_text
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	title.add_theme_color_override("font_color", Quests.color_of(quest.get("kind", "")))
	head.add_child(title)
	var close:= UI.make_button("✕", hover_sound) if hover_sound != null else Button.new()
	if close.text == "":
		close.text = "✕"
	close.name = "PeekClose"
	close.focus_mode = Control.FOCUS_NONE
	close.custom_minimum_size = Vector2(UI.PRESS_MIN, UI.PRESS_MIN)
	close.add_theme_font_size_override("font_size", UI.fs(18))
	close.pressed.connect(veil.queue_free)
	head.add_child(close)
	var peek = load("res://scripts/quest_map_peek.gd").new()
	peek.name = "PeekMap"
	peek.info = quest
	peek.custom_minimum_size = MAP_SIZE
	peek.mouse_filter = Control.MOUSE_FILTER_STOP
	peek.setup()
	box.add_child(peek)
	var note:= L.t("quest.map.legend") if not peek.spots.is_empty() else L.t("quest.map.no_spot")
	if peek.spots.any(func(spot): return Quests.needs_way(spot)):
		note += "\n" + L.t("quest.map.no_line", { "count": Run.shortcuts })
	var legend:= UI.make_label(note, 13)
	legend.name = "PeekNote"
	legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.custom_minimum_size.x = MAP_SIZE.x
	legend.add_theme_color_override("font_color", Color(0.8, 0.82, 0.88))
	box.add_child(legend)
	UI.mark_modal(veil)
	Sfx.play("open")
	return veil



func setup() -> void:
	spots = Quests.map_spots(info)
	lit_edges = []
	if Run.map.is_empty() or spots.is_empty():
		return
	var here:= WorldMap.current()
	var starts: Array = [here] if not here.is_empty() else Run.map["rows"][0].duplicate()

	var from_set: Array = starts.duplicate()
	for start in starts:
		for one in Bounties.reachable_from(start):
			if one not in from_set:
				from_set.append(one)
	var rows: Array = Run.map["rows"]
	var reach_memo:= {}
	for spot in spots:
		if spot not in from_set:
			continue
		for row in rows.size():
			for node in rows[row]:
				if node not in from_set:
					continue
				for target in _next_of(node):
					if target == spot or _reaches(target, spot, reach_memo):
						var pair:= _edge_key(node, target)
						if pair not in lit_edges:
							lit_edges.append(pair)


func _next_of(node: Dictionary) -> Array:
	var rows: Array = Run.map["rows"]
	var row: int = int(node["row"])
	if row >= rows.size():
		return []
	if row == rows.size() - 1:
		return [Run.map["boss"]]
	var found:= []
	for col in node.get("next", []):
		found.append(rows[row + 1][col])
	return found


func _reaches(from: Dictionary, target: Dictionary, memo: Dictionary) -> bool:
	var key:= "%d_%d" % [int(from["row"]), int(from["col"])]
	if not memo.has(key):
		memo[key] = Bounties.reachable_from(from)
	return target in memo[key]


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()



func spot_center(node: Dictionary) -> Vector2:
	var count_rows: int = WorldMap.rows_count()
	var row: int = mini(int(node["row"]), count_rows)
	var step_y: float = (size.y - PAD.y * 2) / float(maxi(count_rows, 1))
	var y: float = size.y - PAD.y - row * step_y
	var width: float = size.x - PAD.x * 2
	if row >= count_rows:
		return Vector2(size.x / 2, y)
	if node.has("lane"):
		return Vector2(PAD.x + width * float(int(node["lane"])) / float(WorldMap.LANES - 1), y)
	var count: int = Run.map["rows"][row].size()
	return Vector2(size.x / 2 + (int(node["col"]) - (count - 1) / 2.0) * minf(width / maxf(count - 1, 1), 90.0), y)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.09, 0.12), true)
	if Run.map.is_empty():
		return
	var rows: Array = Run.map["rows"]
	var here:= WorldMap.current()

	for row in rows.size():
		for node in rows[row]:
			for target in _next_of(node):
				var walked: bool = Bounties.visited(node) and Bounties.visited(target)
				var lit: bool = _edge_key(node, target) in lit_edges
				var color: Color = LINE_LIT if lit else (GOLD if walked else LINE_DIM)
				draw_line(spot_center(node), spot_center(target), color, 3.5 if lit or walked else 1.5, true)

	var all_nodes: Array = []
	for row in rows.size():
		all_nodes.append_array(rows[row])
	all_nodes.append(Run.map["boss"])
	var pulse: float = 0.5 + 0.5 * sin(_time * 3.0)
	for node in all_nodes:
		var at:= spot_center(node)
		var is_spot: bool = node in spots
		if is_spot:

			draw_circle(at, ICON * 0.9 + 4.0 * pulse, Color(RING, 0.18 + 0.2 * pulse))
			draw_arc(at, ICON * 0.8 + 4.0 * pulse, 0.0, TAU, 40, Color(RING, 0.7 + 0.3 * pulse), 3.0, true)
		var texture:= Icons.texture("map_" + String(node.get("kind", "")))
		var gone: bool = (Bounties.visited(node) or Quests.passed(node)) and node != here
		var tint:= Color(1, 1, 1, 0.35) if gone and not is_spot else Color.WHITE

		draw_circle(at, ICON * 0.62, Color(0.08, 0.09, 0.12))
		if texture != null:
			draw_texture_rect(texture, Rect2(at - Vector2(ICON, ICON) / 2, Vector2(ICON, ICON)), false, tint)
		else:
			draw_circle(at, ICON / 3, tint)
		if node == here:
			draw_arc(at, ICON * 0.72, 0.0, TAU, 32, GOLD, 3.0, true)

	var font:= get_theme_default_font()
	var font_size:= UI.fs(13)
	if not here.is_empty():
		_draw_tag(font, font_size, spot_center(here), L.t("quest.map.here"), GOLD)
	for i in spots.size():
		var word:= L.t("quest.map.dest") if (i > 0 or info.get("kind", "") == Quests.COURIER) else L.t("quest.map.target")
		_draw_tag(font, font_size, spot_center(spots[i]), word, RING)



func _draw_tag(font: Font, font_size: int, at: Vector2, text: String, color: Color) -> void:
	var text_size:= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var pos:= at + Vector2(ICON * 0.8 + 4, text_size.y * 0.3)
	if pos.x + text_size.x > size.x - 2:
		pos.x = at.x - ICON * 0.8 - 4 - text_size.x
	var back:= Rect2(pos + Vector2(-3, -text_size.y * 0.8), text_size + Vector2(6, 2))
	draw_rect(back, Color(0, 0, 0, 0.65), true)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


static func _edge_key(a: Dictionary, b: Dictionary) -> String:
	return "%d_%d>%d_%d" % [int(a.get("row", -1)), int(a.get("col", 0)), int(b.get("row", -1)), int(b.get("col", 0))]
