extends Control





const ART:= Vector2(400.0, 300.0)
const HEAD:= Color("#1d1f24")
const HEAD_LIGHT:= Color("#2b2e35")
const JAW:= Color("#24262b")
const SCALE_EDGE:= Color("#3d4048")
const RIM:= Color("#eaa860")
const RIM_DIM:= Color("#8a6236")
const BELLY:= Color("#4a4032")
const BELLY_LINE:= Color("#2a241c")
const TOOTH:= Color("#dcd2b6")
const MOUTH:= Color("#4a1012")
const THROAT:= Color("#140405")
const TONGUE:= Color("#9a2e36")
const EYE:= Color(0.98, 0.66, 0.2)
const EYE_GLOW:= Color(1.0, 0.5, 0.15)


var piece:= ""
var time:= 0.0


static func make(piece_name: String, kind: String, piece_size: Vector2, hinge: Vector2) -> Control:
	var node: Control = load("res://scripts/swallow_head.gd").new()
	node.name = piece_name
	node.piece = kind
	node.size = piece_size
	node.pivot_offset = hinge
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func _ready() -> void:
	set_process(piece in ["maw", "eye"])


func _process(delta: float) -> void:
	time += delta
	queue_redraw()



func _p(x: float, y: float) -> Vector2:
	return Vector2(x * size.x / ART.x, y * size.y / ART.y)


func _pts(list: Array) -> PackedVector2Array:
	var out:= PackedVector2Array()
	for one: Vector2 in list:
		out.append(_p(one.x, one.y))
	return out


func _k() -> float:
	return size.y / ART.y


func _draw() -> void:
	match piece:
		"upper":
			_draw_upper()
		"lower":
			_draw_lower()
		"maw":
			_draw_maw()
		"eye":
			_draw_eye()


func _draw_upper() -> void:
	var k:= _k()
	var top:= [Vector2(4, 150), Vector2(10, 138), Vector2(34, 124), Vector2(76, 112), Vector2(126, 98), Vector2(176, 80),
		Vector2(218, 62), Vector2(262, 46), Vector2(310, 33), Vector2(360, 25), Vector2(412, 20)]
	var skull:= top.duplicate()
	skull.append_array([Vector2(412, 160), Vector2(340, 157), Vector2(318, 152), Vector2(240, 150), Vector2(140, 150), Vector2(60, 150), Vector2(20, 152)])

	for i in 15:
		var x:= 26.0 + i * 19.0
		var len:= 12.0 + (i % 2) * 4.0
		draw_colored_polygon(_pts([Vector2(x - 5, 149), Vector2(x + 5, 149), Vector2(x + 1, 149 + len)]), TOOTH)
	for fang_x in [48.0, 92.0]:
		draw_colored_polygon(_pts([Vector2(fang_x - 8, 148), Vector2(fang_x + 8, 148), Vector2(fang_x + 4, 172), Vector2(fang_x - 1, 186)]), TOOTH)
	draw_colored_polygon(_pts(skull), HEAD)

	draw_colored_polygon(_pts([Vector2(20, 136), Vector2(120, 104), Vector2(210, 74), Vector2(214, 90), Vector2(120, 120), Vector2(30, 146)]), HEAD_LIGHT)

	for row in 4:
		for i in 9:
			var x:= 120.0 + i * 34.0 + (row % 2) * 17.0
			var y:= 66.0 + row * 22.0 - (x - 120.0) * 0.12
			if y < 30.0 + (412.0 - x) * 0.09 or y > 142.0:
				continue
			draw_arc(_p(x, y), 13.0 * k, PI * 0.15, PI * 0.85, 8, SCALE_EDGE, maxf(2.0 * k, 1.0), true)

	for spike in [[300.0, 34.0], [338.0, 28.0], [376.0, 23.0]]:
		var sx: float = spike[0]
		var sy: float = spike[1]
		var tri:= _pts([Vector2(sx - 16, sy + 2), Vector2(sx + 34, sy - 26), Vector2(sx + 14, sy + 2)])
		draw_colored_polygon(tri, Color("#15171b"))
		draw_polyline(tri, RIM_DIM, maxf(2.0 * k, 1.0), true)

	draw_colored_polygon(_pts([Vector2(206, 86), Vector2(262, 66), Vector2(300, 72), Vector2(292, 82), Vector2(244, 94)]), Color("#0f1013"))

	draw_set_transform(_p(30, 132), -0.35, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, 6.0 * k, Color("#07080a"))
	draw_set_transform(Vector2.ZERO)

	draw_polyline(_pts(top), RIM, maxf(4.0 * k, 1.5), true)
	draw_polyline(_pts([Vector2(20, 152), Vector2(140, 150), Vector2(318, 152)]), Color("#0b0b0d"), maxf(3.0 * k, 1.0), true)


func _draw_lower() -> void:
	var k:= _k()
	var jaw:= [Vector2(14, 154), Vector2(60, 156), Vector2(140, 160), Vector2(220, 164), Vector2(318, 156), Vector2(412, 164),
		Vector2(412, 268), Vector2(340, 254), Vector2(262, 230), Vector2(182, 210), Vector2(102, 192), Vector2(40, 178), Vector2(16, 166)]

	for i in 14:
		var x:= 34.0 + i * 19.0
		var y:= 156.0 + x * 0.02
		draw_colored_polygon(_pts([Vector2(x - 5, y + 1), Vector2(x + 5, y + 1), Vector2(x, y - 11 - (i % 2) * 3)]), TOOTH)
	draw_colored_polygon(_pts([Vector2(64, 158), Vector2(78, 158), Vector2(70, 132)]), TOOTH)
	draw_colored_polygon(_pts(jaw), JAW)

	var belly:= [Vector2(40, 178), Vector2(102, 192), Vector2(182, 210), Vector2(262, 230), Vector2(340, 254), Vector2(412, 268),
		Vector2(412, 248), Vector2(340, 234), Vector2(262, 212), Vector2(182, 194), Vector2(102, 178), Vector2(46, 168)]
	draw_colored_polygon(_pts(belly), BELLY)
	for i in 10:
		var x:= 70.0 + i * 34.0
		var y0:= 172.0 + (x - 40.0) * 0.24
		draw_line(_p(x, y0), _p(x + 6, y0 + 22), BELLY_LINE, maxf(2.5 * k, 1.0), true)
	draw_polyline(_pts(jaw.slice(6, 13)), RIM_DIM, maxf(3.0 * k, 1.0), true)


func _draw_maw() -> void:
	var k:= _k()

	draw_colored_polygon(_pts([Vector2(8, 150), Vector2(160, 120), Vector2(318, 104), Vector2(410, 150), Vector2(318, 200), Vector2(160, 182)]), MOUTH)
	for ring in 4:
		draw_circle(_p(338, 152), (44.0 - ring * 9.0) * k, Color(THROAT.r, THROAT.g, THROAT.b, 0.45 + ring * 0.15))

	for i in 5:
		var x:= 120.0 + i * 40.0
		draw_arc(_p(x, 152), (26.0 + i * 4.0) * k, -PI * 0.45, PI * 0.45, 10, Color(0.2, 0.04, 0.05, 0.7), maxf(3.0 * k, 1.0), true)

	var tongue:= PackedVector2Array()
	for i in 12:
		var f:= i / 11.0
		var x:= lerpf(322.0, 70.0, f)
		tongue.append(_p(x, 156.0 + sin(time * 9.0 + f * 6.0) * 7.0 * f))
	draw_polyline(tongue, TONGUE, maxf(8.0 * k, 2.0), true)
	var tip:= tongue[tongue.size() - 1]
	var wag:= sin(time * 14.0) * 4.0 * k
	draw_line(tip, tip + Vector2(-20.0 * k, -9.0 * k + wag), TONGUE, maxf(5.0 * k, 1.5), true)
	draw_line(tip, tip + Vector2(-20.0 * k, 9.0 * k + wag), TONGUE, maxf(5.0 * k, 1.5), true)


func _draw_eye() -> void:
	var k:= _k()
	var at:= _p(254, 98)
	var w:= 24.0 * k
	var h:= 11.0 * k
	for ring in 5:
		var grow:= 1.2 + ring * 0.3
		draw_set_transform(at, -0.18, Vector2(1.0, 0.55))
		draw_circle(Vector2.ZERO, w * grow, Color(EYE_GLOW.r, EYE_GLOW.g, EYE_GLOW.b, 0.06))
	draw_set_transform(at, -0.18, Vector2.ONE)
	var almond:= PackedVector2Array()
	for i in 24:
		var a:= TAU * i / 24.0
		almond.append(Vector2(cos(a) * w, sin(a) * h))
	draw_colored_polygon(almond, EYE)
	var slit:= PackedVector2Array()
	var narrow:= 0.16 + 0.04 * sin(time * 2.0)
	for i in 16:
		var a:= TAU * i / 16.0
		slit.append(Vector2(cos(a) * w * narrow, sin(a) * h * 0.95))
	draw_colored_polygon(slit, Color(0.08, 0.06, 0.04))
	draw_polyline(almond + PackedVector2Array([almond[0]]), Color(0.06, 0.05, 0.04), maxf(2.0 * k, 1.0), true)
	draw_set_transform(Vector2.ZERO)
