class_name FrontierMap
extends Control









signal picked(text: String)


const BASE:= Vector2(350, 470)
const BASE_WIDE:= Vector2(400, 470)

const LANDS:= ["act1", "act2", "act3", "edge"]

const BANDS:= { "edge": [62.0, 140.0], "act3": [140.0, 230.0], "act2": [230.0, 320.0], "act1": [320.0, 410.0] }


const CAPITAL:= Vector2(150, 438)
const WEST:= 18.0
const EAST:= 292.0

const RANGE_X:= [296.0, 344.0]
const PASS_Y:= [92.0, 118.0]

const PAPER:= Color(0.86, 0.78, 0.6)
const INK:= Color(0.32, 0.22, 0.13)
const INK_SOFT:= Color(0.32, 0.22, 0.13, 0.45)
const SEA:= Color(0.44, 0.55, 0.6, 0.55)
const LAND_TINTS:= { "act1": Color(0.62, 0.55, 0.3, 0.3), "act2": Color(0.55, 0.52, 0.45, 0.3),
	"act3": Color(0.78, 0.8, 0.84, 0.45), "edge": Color(0.3, 0.27, 0.27, 0.32) }
const FLAG_COLOR:= Color(0.75, 0.16, 0.12)
const EMPIRE_GOLD:= Color(0.8, 0.62, 0.2)

const TIER_PAPERS:= [Color(0.86, 0.78, 0.6), Color(0.88, 0.8, 0.6), Color(0.9, 0.82, 0.62), Color(0.91, 0.84, 0.66), Color(0.93, 0.86, 0.7)]
const TIER_FRAMES:= [Color(0.42, 0.3, 0.18), Color(0.5, 0.36, 0.2), Color(0.62, 0.46, 0.22), Color(0.74, 0.58, 0.26), Color(0.85, 0.7, 0.3)]

const FLAG_SECONDS:= 1.0
const FLAG_DELAY:= 0.5


var seen:= {}

var wide:= false

var clickable:= false

var flag_from:= -1
var flag_to:= -2
var flag_t:= 1.0
var paper:= PAPER
var frame:= TIER_FRAMES[0]
var tier:= 0
var _tween: Tween = null



static func for_narration(from: int, to: int) -> FrontierMap:
	var map:= FrontierMap.new()
	map.name = "FrontierMap"


	var known:= Records.map_seen()
	for key in ["act1", "act2", "act3", "sea"]:
		map.seen[key] = true
	map.seen["edge"] = known.get("edge", false) or to >= 3
	map.seen["edge_fog"] = not map.seen["edge"]
	map.seen["pass"] = known.get("pass", false)
	map.seen["crack"] = Records.serpent_met()
	map.flag_from = from
	map.flag_to = to
	map.flag_t = 0.0 if from != to else 1.0
	map.custom_minimum_size = BASE
	map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map.ready.connect(map._start_flag)
	return map



static func for_records(seen_map: Dictionary) -> FrontierMap:
	var map:= FrontierMap.new()
	map.name = "FrontierMap"
	map.seen = seen_map.duplicate()
	map.wide = true
	map.clickable = true
	map.custom_minimum_size = BASE_WIDE * 1.12
	map.mouse_filter = Control.MOUSE_FILTER_STOP
	return map



static func make_page(seen_map: Dictionary = {}) -> Control:
	if seen_map.is_empty():
		seen_map = Records.map_seen()
	var page:= HBoxContainer.new()
	page.name = "FrontierPage"
	page.add_theme_constant_override("separation", 24)
	var map:= for_records(seen_map)
	map.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	page.add_child(map)
	var side:= VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 14)
	page.add_child(side)
	var head:= UI.make_label(L.t("frontier.title"), 22)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	side.add_child(head)
	var note:= UI.make_label(L.t("frontier.page_note"), 15)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	side.add_child(note)
	var tip:= UI.make_label("", 18)
	tip.name = "FrontierTip"
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	side.add_child(tip)
	map.picked.connect(func(text: String): tip.text = text)
	return page



func set_tier(level: int) -> void:
	tier = maxi(level, 0)
	var i:= mini(tier, TIER_PAPERS.size() - 1)
	paper = TIER_PAPERS[i]
	frame = TIER_FRAMES[i]
	queue_redraw()



func finish() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	flag_t = 1.0
	queue_redraw()


func _start_flag() -> void:
	if flag_to < -1 or flag_t >= 1.0:
		return
	if not Effects.enabled:
		finish()
		return
	_tween = create_tween()
	_tween.tween_interval(FLAG_DELAY)
	_tween.tween_method(func(t: float):
		flag_t = t
		queue_redraw(), 0.0, 1.0, FLAG_SECONDS * Effects.speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)



func _scale() -> float:
	var base:= BASE_WIDE if wide else BASE
	return minf(size.x / base.x, size.y / base.y) if size.x > 0 and size.y > 0 else 1.0


func _p(x: float, y: float) -> Vector2:
	var base:= BASE_WIDE if wide else BASE
	var k:= _scale()
	var offset:= (size - base * k) / 2.0
	return offset + Vector2(x, y) * k



static func land_center(act: int) -> Vector2:
	if act < 0:
		return CAPITAL
	var key: String = LANDS[clampi(act, 0, LANDS.size() - 1)]
	var band: Array = BANDS[key]

	return Vector2(130.0 + clampi(act, 0, 3) * 22.0, (band[0] + band[1]) / 2.0)



func region_at(local: Vector2) -> String:
	var k:= _scale()
	if k <= 0.0:
		return ""
	var base:= BASE_WIDE if wide else BASE
	var at:= (local - (size - base * k) / 2.0) / k
	if at.y < BANDS["edge"][0] and at.x < RANGE_X[1]:
		return "sea"
	if wide and at.x > RANGE_X[1] + 2:
		return "empire"
	if at.x >= RANGE_X[0] - 14 and at.y >= PASS_Y[0] - 14 and at.y <= PASS_Y[1] + 14:
		return "pass"
	for key in LANDS:
		var band: Array = BANDS[key]
		if at.y >= band[0] and at.y < band[1] and at.x >= WEST and at.x <= EAST:
			return key
	return ""



func tip_of(key: String) -> String:
	if key == "":
		return ""
	if not seen.get(key, false):
		return L.t("frontier.tip.fog")
	return L.t("frontier.tip." + key)


func _gui_input(event: InputEvent) -> void:
	if not clickable:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var key:= region_at(event.position)
		if key != "":
			picked.emit(tip_of(key))
			accept_event()




func _draw() -> void:
	var k:= _scale()
	var base:= BASE_WIDE if wide else BASE
	var font:= get_theme_default_font()

	var edge:= PackedVector2Array()
	var steps:= 40
	for i in steps:
		var t:= float(i) / steps
		edge.append(_p(4 + (base.x - 8) * t, 4 + _wob(i, 2.5)))
	for i in steps:
		var t:= float(i) / steps
		edge.append(_p(base.x - 4 + _wob(i + 50, 2.5), 4 + (base.y - 8) * t))
	for i in steps:
		var t:= float(i) / steps
		edge.append(_p(base.x - 4 - (base.x - 8) * t, base.y - 4 + _wob(i + 100, 2.5)))
	for i in steps:
		var t:= float(i) / steps
		edge.append(_p(4 + _wob(i + 150, 2.5), base.y - 4 - (base.y - 8) * t))
	draw_colored_polygon(edge, paper)

	for i in 9:
		draw_circle(_p(30 + fmod(i * 97.0, base.x - 60), 40 + fmod(i * 53.0, base.y - 80)), (14 + (i % 3) * 9) * k, Color(0.55, 0.4, 0.2, 0.05))
	var closed:= edge.duplicate()
	closed.append(edge[0])
	draw_polyline(closed, frame, 3.0 * k, true)
	draw_polyline(_inset(closed, 6.0 * k), Color(frame, 0.5), 1.0 * k, true)

	if seen.get("sea", false):
		var sea:= PackedVector2Array([_p(10, 10), _p(RANGE_X[1], 10)])
		for i in range(12, -1, -1):
			sea.append(_p(10.0 + (RANGE_X[1] - 10.0) * i / 12.0, BANDS["edge"][0] - 6 + _wob(i + 7, 4.0)))
		draw_colored_polygon(sea, SEA)
		for row in 2:
			for i in 6:
				var c:= _p(30 + i * 48 + row * 22, 24 + row * 16)
				draw_arc(c, 6 * k, PI * 1.1, PI * 1.9, 6, Color(INK, 0.55), 1.2 * k)
		_label(font, L.t("frontier.sea"), _p(150, 30), 13, k)

	for key in LANDS:
		if not seen.get(key, false):
			continue
		var band: Array = BANDS[key]
		var shape:= PackedVector2Array()
		for i in 9:
			shape.append(_p(WEST + (EAST - WEST) * i / 8.0 + _wob(i + band[0], 3.0), band[0] + 2 + _wob(i + band[0] * 3, 3.0)))
		for i in range(8, -1, -1):
			shape.append(_p(WEST + (EAST - WEST) * i / 8.0 + _wob(i + band[1], 3.0), band[1] - 2 + _wob(i + band[1] * 3, 3.0)))
		draw_colored_polygon(shape, LAND_TINTS[key])
		var line:= shape.duplicate()
		line.append(shape[0])
		draw_polyline(line, INK_SOFT, 1.0 * k, true)
		_draw_land_marks(key, band, k)
		if key == "edge":
			_label(font, L.t("frontier.edge"), _p(96, band[0] + 22), 14, k)


	if seen.get("edge_fog", false):
		var fog_band: Array = BANDS["edge"]
		var fog:= PackedVector2Array()
		for i in 9:
			fog.append(_p(WEST + (EAST - WEST) * i / 8.0 + _wob(i + fog_band[0], 3.0), fog_band[0] + 2 + _wob(i + fog_band[0] * 3, 3.0)))
		for i in range(8, -1, -1):
			fog.append(_p(WEST + (EAST - WEST) * i / 8.0 + _wob(i + fog_band[1], 3.0), fog_band[1] - 2 + _wob(i + fog_band[1] * 3, 3.0)))
		draw_colored_polygon(fog, Color(0.62, 0.55, 0.4, 0.12))

	if seen.get("act1", false):
		_draw_capital(font, _p(CAPITAL.x, CAPITAL.y), k)

	var walked: Array = []
	for i in LANDS.size():
		if seen.get(LANDS[i], false):
			walked.append(i)
	var prev:= Vector2(-1, -1)
	if seen.get("act1", false):
		prev = land_center(-1)
	var road_end:= Vector2(-1, -1)
	var road_from:= Vector2(-1, -1)
	for i in walked:
		var here:= land_center(i)
		if prev.x >= 0 and (i == 0 or seen.get(LANDS[i - 1], false)):
			_dotted(_p(prev.x, prev.y), _p(here.x, here.y), k)
			road_from = prev
			road_end = here
		prev = here

	if road_end.x >= 0:
		_draw_road_arrow(_p(road_from.x, road_from.y), _p(road_end.x, road_end.y), k)

	if not wide or not walked.is_empty():
		_draw_range(k)

	if not wide or not walked.is_empty():
		_draw_fort(_p(RANGE_X[0] - 4, PASS_Y[1] - 4), k)

	if seen.get("pass", false):
		draw_line(_p(EAST - 6, (PASS_Y[0] + PASS_Y[1]) / 2), _p(RANGE_X[1] + (8 if wide else 0), (PASS_Y[0] + PASS_Y[1]) / 2), INK_SOFT, 1.5 * k, true)

	if wide and seen.get("empire", false):
		_draw_empire(font, k)

	if flag_to >= -1:
		var a:= land_center(flag_from)
		var b:= land_center(flag_to)
		var at:= a.lerp(b, clampf(flag_t, 0.0, 1.0))
		_draw_flag(_p(at.x, at.y), k)




func _wob(i: float, amount: float) -> float:
	return sin(i * 12.9898 + 4.1) * amount * 0.6 + sin(i * 3.7 + 1.3) * amount * 0.4


func _inset(points: PackedVector2Array, by: float) -> PackedVector2Array:
	var center:= Vector2.ZERO
	for one in points:
		center += one
	center /= maxf(points.size(), 1)
	var out:= PackedVector2Array()
	for one in points:
		out.append(one + (center - one).normalized() * by)
	return out


func _label(font: Font, text: String, at: Vector2, font_size: int, k: float) -> void:
	if font == null:
		return
	var px:= maxi(int(font_size * k), 9)
	var width:= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(font, at - Vector2(width / 2.0, -px * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, INK)


func _dotted(a: Vector2, b: Vector2, k: float) -> void:
	var length:= a.distance_to(b)
	var count:= int(length / (7.0 * k))
	for i in count:
		if i % 2 == 0:
			draw_line(a.lerp(b, float(i) / count), a.lerp(b, float(i + 1) / count), Color(FLAG_COLOR, 0.75), 1.8 * k, true)



func _draw_land_marks(key: String, band: Array, k: float) -> void:
	var mid: float = (band[0] + band[1]) / 2.0
	match key:
		"act1":
			for i in 5:
				var c:= _p(42 + i * 50 + (i % 2) * 12, mid - 16 + (i % 3) * 14)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -9) * k, c + Vector2(-6, 4) * k, c + Vector2(6, 4) * k]), Color(0.3, 0.38, 0.2, 0.7))
				draw_line(c + Vector2(0, 4) * k, c + Vector2(0, 8) * k, INK_SOFT, 1.5 * k)
		"act2":
			for i in 4:
				var c:= _p(52 + i * 62 + (i % 2) * 10, mid - 8 + (i % 2) * 18)
				draw_arc(c, 8 * k, PI, TAU, 8, INK_SOFT, 1.6 * k)
				draw_line(c + Vector2(-9, 0) * k, c + Vector2(9, 0) * k, INK_SOFT, 1.2 * k)
		"act3":
			for i in 4:
				var c:= _p(50 + i * 64 + (i % 2) * 8, mid - 10 + (i % 2) * 20)
				for j in 2:
					draw_line(c + Vector2(-4 + j * 8, -8) * k, c + Vector2(-4 + j * 8, 4) * k, INK_SOFT, 2.0 * k)
				draw_line(c + Vector2(-7, -9) * k, c + Vector2(7, -9) * k, INK_SOFT, 2.0 * k)
		"edge":
			if not seen.get("crack", Records.serpent_met()):
				return
			var crack:= PackedVector2Array()
			for i in 7:
				crack.append(_p(150 + i * 18, mid + 14 + (6 if i % 2 == 0 else -6)))
			draw_polyline(crack, Color(0.2, 0.12, 0.1, 0.75), 2.0 * k, true)



func _draw_range(k: float) -> void:
	var y:= 470.0 - 26.0
	var i:= 0
	while y > 50.0:
		if y > PASS_Y[0] - 4 and y < PASS_Y[1] + 4:
			y -= 10.0
			continue
		var tall:= 10.0 + (470.0 - y) / 470.0 * 14.0
		for col in 2:
			var x: float = RANGE_X[0] + 10 + col * 22 + (6 if i % 2 == 1 else 0)
			var c:= _p(x, y)
			var top:= c + Vector2(0, -tall) * k
			draw_colored_polygon(PackedVector2Array([top, c + Vector2(-tall * 0.7, 0) * k, c + Vector2(tall * 0.7, 0) * k]), Color(0.5, 0.43, 0.36, 0.55))
			draw_polyline(PackedVector2Array([c + Vector2(-tall * 0.7, 0) * k, top, c + Vector2(tall * 0.7, 0) * k]), INK, 1.3 * k, true)

			if y < 240.0:
				draw_colored_polygon(PackedVector2Array([top, top + Vector2(-tall * 0.25, tall * 0.35) * k, top + Vector2(tall * 0.25, tall * 0.35) * k]), Color(0.96, 0.96, 0.98, 0.9))
		y -= 24.0
		i += 1



func _draw_fort(at: Vector2, k: float) -> void:
	draw_rect(Rect2(at + Vector2(-8, -10) * k, Vector2(16, 10) * k), Color(0.3, 0.24, 0.2, 0.9))
	for i in 3:
		draw_rect(Rect2(at + Vector2(-8 + i * 6, -13) * k, Vector2(4, 3) * k), Color(0.3, 0.24, 0.2, 0.9))
	draw_line(at + Vector2(0, -13) * k, at + Vector2(0, -24) * k, INK, 1.2 * k)
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, -24) * k, at + Vector2(8, -21) * k, at + Vector2(0, -18) * k]), FLAG_COLOR)



func _draw_empire(font: Font, k: float) -> void:
	var x: float = (RANGE_X[1] + BASE_WIDE.x) / 2.0 + 2
	var text:= L.t("frontier.empire")
	var px:= maxi(int(16 * k), 10)
	for i in text.length():
		if font != null:
			var ch:= text.substr(i, 1)
			var w:= font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			draw_string(font, _p(x, 170 + i * 22) - Vector2(w / 2.0, 0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0.15, 0.12, 0.1))

	var c:= _p(x, 120)
	var shield:= PackedVector2Array([c + Vector2(-13, -14) * k, c + Vector2(13, -14) * k, c + Vector2(13, 2) * k, c + Vector2(0, 16) * k, c + Vector2(-13, 2) * k])
	draw_colored_polygon(shield, Color(0.1, 0.09, 0.09))
	var outline:= shield.duplicate()
	outline.append(shield[0])
	draw_polyline(outline, EMPIRE_GOLD, 1.5 * k, true)
	var wing:= PackedVector2Array([c + Vector2(0, -6) * k, c + Vector2(-10, -10) * k, c + Vector2(-8, -2) * k, c + Vector2(-3, 0) * k, c + Vector2(0, 8) * k,
		c + Vector2(3, 0) * k, c + Vector2(8, -2) * k, c + Vector2(10, -10) * k])
	draw_colored_polygon(wing, EMPIRE_GOLD)



func _draw_capital(font: Font, at: Vector2, k: float) -> void:
	var ink:= Color(INK, 0.85)
	for i in 3:
		var c:= at + Vector2(-16 + i * 11, 4) * k
		draw_rect(Rect2(c + Vector2(-4, -6) * k, Vector2(8, 6) * k), ink)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -6) * k, c + Vector2(0, -11) * k, c + Vector2(5, -6) * k]), ink)
	draw_rect(Rect2(at + Vector2(16, -12) * k, Vector2(7, 16) * k), ink)
	for i in 2:
		draw_rect(Rect2(at + Vector2(15 + i * 6, -15) * k, Vector2(3, 3) * k), ink)
	draw_line(at + Vector2(-24, 4) * k, at + Vector2(28, 4) * k, INK_SOFT, 1.2 * k)
	_label(font, L.t("frontier.capital"), at + Vector2(62, 0) * k, 14, k)



func _draw_road_arrow(from: Vector2, to: Vector2, k: float) -> void:
	var dir:= (to - from).normalized()
	var side:= Vector2(-dir.y, dir.x)
	var tip:= to + dir * 6 * k
	draw_colored_polygon(PackedVector2Array([tip, tip - dir * 11 * k + side * 6 * k, tip - dir * 11 * k - side * 6 * k]), Color(FLAG_COLOR, 0.85))


func _draw_flag(at: Vector2, k: float) -> void:
	draw_circle(at, 3.0 * k, INK)
	draw_line(at, at + Vector2(0, -22) * k, INK, 2.0 * k, true)
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, -22) * k, at + Vector2(14, -18) * k, at + Vector2(0, -13) * k]), FLAG_COLOR)
