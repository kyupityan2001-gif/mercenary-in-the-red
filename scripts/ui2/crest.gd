class_name Crest
extends RefCounted
# 団長の紋章。形・模様・地の色2つ・印・印の色を組み合わせて作る。
# 紋章は辞書 { "shape", "pattern", "color", "color2", "symbol", "symbol_color" }（どれも番号）。

const SHAPES:= ["round", "heater", "spade", "banner", "lozenge", "square"]
const PATTERNS:= ["plain", "pale", "fess", "bend", "quarterly", "chevron", "cross", "saltire", "chief"]
const SYMBOLS:= ["none", "triangle", "star", "cross", "crown", "sword", "moon", "lozenge", "tower", "sun", "axe", "arrow"]
const COLORS:= ["#8e2a22", "#2b4a8a", "#2f6b3a", "#5b3a7a", "#8a6a20", "#22201e", "#d8d4c8", "#c46a1e"]
const SYMBOL_COLORS:= ["#e8c25a", "#ecebe6", "#1d1b19", "#b8322a", "#2b4a8a"]
const OUTLINE:= Color("#d9b35a")


# 前の紋章（色の番号だけ）からも作れるように
static func of_profile(profile: Dictionary) -> Dictionary:
	var crest: Variant = profile.get("crest")
	if crest is Dictionary and not (crest as Dictionary).is_empty():
		return normalized(crest)
	return normalized({ "shape": 0, "pattern": 0, "color": int(profile.get("emblem", 0)), "color2": 6, "symbol": 1, "symbol_color": 0 })


static func normalized(crest: Dictionary) -> Dictionary:
	return {
		"shape": clampi(int(crest.get("shape", 0)), 0, SHAPES.size() - 1),
		"pattern": clampi(int(crest.get("pattern", 0)), 0, PATTERNS.size() - 1),
		"color": clampi(int(crest.get("color", 0)), 0, COLORS.size() - 1),
		"color2": clampi(int(crest.get("color2", 6)), 0, COLORS.size() - 1),
		"symbol": clampi(int(crest.get("symbol", 1)), 0, SYMBOLS.size() - 1),
		"symbol_color": clampi(int(crest.get("symbol_color", 0)), 0, SYMBOL_COLORS.size() - 1),
	}


# 紋章を描く部品（中心 cx, cy・半径 r）
static func make(parent: Node, crest: Dictionary, cx: float, cy: float, r: float) -> Control:
	var node:= Control.new()
	node.name = "Crest"
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(parent, node, cx - r, cy - r, r * 2, r * 2)
	var shown:= normalized(crest)
	node.draw.connect(func(): draw(node, shown, Vector2(r, r), r))
	return node


static func draw(node: CanvasItem, crest: Dictionary, center: Vector2, r: float) -> void:
	var shape:= _scaled(_shape(SHAPES[crest["shape"]]), center, r)
	node.draw_colored_polygon(shape, Color(COLORS[crest["color"]]))
	for part in _pattern(PATTERNS[crest["pattern"]]):
		for piece in Geometry2D.intersect_polygons(shape, _scaled(part, center, r)):
			node.draw_colored_polygon(piece, Color(COLORS[crest["color2"]]))
	var ink:= Color(SYMBOL_COLORS[crest["symbol_color"]])
	for part in _symbol(SYMBOLS[crest["symbol"]]):
		var pts:= _scaled(part, center, r * 0.62)
		node.draw_colored_polygon(pts, ink)
		var ring:= pts.duplicate()
		ring.append(pts[0])
		node.draw_polyline(ring, Color(0, 0, 0, 0.45), maxf(r / 26.0, 1.0), true)
	var outline:= shape.duplicate()
	outline.append(shape[0])
	node.draw_polyline(outline, OUTLINE, maxf(r / 10.0, 1.5), true)


static func _scaled(points: PackedVector2Array, center: Vector2, r: float) -> PackedVector2Array:
	var out:= PackedVector2Array()
	for p in points:
		out.append(center + p * r)
	return out


static func _circle(radius: float, at: Vector2 = Vector2.ZERO, steps: int = 40) -> PackedVector2Array:
	var pts:= PackedVector2Array()
	for i in steps:
		pts.append(at + Vector2.from_angle(TAU * i / steps) * radius)
	return pts


static func _rect(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)])


static func _shape(id: String) -> PackedVector2Array:
	match id:
		"heater":
			var pts:= PackedVector2Array([Vector2(-0.85, -0.9), Vector2(0.85, -0.9), Vector2(0.85, 0.05)])
			for i in range(1, 12):
				var t:= i / 12.0
				pts.append(Vector2(0.85 * (1.0 - t) * (1.0 - t) + 0.55 * 2.0 * t * (1.0 - t), 0.05 * (1.0 - t) * (1.0 - t) + 0.75 * 2.0 * t * (1.0 - t) + 1.0 * t * t))
			pts.append(Vector2(0, 1))
			for i in range(11, 0, -1):
				var t:= i / 12.0
				pts.append(Vector2(-(0.85 * (1.0 - t) * (1.0 - t) + 0.55 * 2.0 * t * (1.0 - t)), 0.05 * (1.0 - t) * (1.0 - t) + 0.75 * 2.0 * t * (1.0 - t) + 1.0 * t * t))
			pts.append(Vector2(-0.85, 0.05))
			return pts
		"spade":
			var pts:= PackedVector2Array([Vector2(-0.8, -0.9), Vector2(0.8, -0.9), Vector2(0.8, 0.2)])
			for i in range(1, 16):
				pts.append(Vector2(0, 0.2) + Vector2.from_angle(PI * i / 16.0) * 0.8)
			pts.append(Vector2(-0.8, 0.2))
			return pts
		"banner":
			return PackedVector2Array([Vector2(-0.72, -0.95), Vector2(0.72, -0.95), Vector2(0.72, 0.95), Vector2(0, 0.55), Vector2(-0.72, 0.95)])
		"lozenge":
			return PackedVector2Array([Vector2(0, -1), Vector2(0.88, 0), Vector2(0, 1), Vector2(-0.88, 0)])
		"square":
			return _rect(-0.82, -0.82, 1.64, 1.64)
	return _circle(1.0)


static func _pattern(id: String) -> Array:
	match id:
		"pale":
			return [_rect(0, -2, 2, 4)]
		"fess":
			return [_rect(-2, 0, 4, 2)]
		"bend":
			return [PackedVector2Array([Vector2(-2, -2), Vector2(2, -2), Vector2(2, 2)])]
		"quarterly":
			return [_rect(0, -2, 2, 2), _rect(-2, 0, 2, 2)]
		"chevron":
			return [PackedVector2Array([Vector2(-2, 1.0), Vector2(0, -0.05), Vector2(2, 1.0), Vector2(2, 1.45), Vector2(0, 0.4), Vector2(-2, 1.45)])]
		"cross":
			return [_rect(-0.2, -2, 0.4, 4), _rect(-2, -0.2, 4, 0.4)]
		"saltire":
			return [PackedVector2Array([Vector2(-2, -1.72), Vector2(-1.72, -2), Vector2(2, 1.72), Vector2(1.72, 2)]),
				PackedVector2Array([Vector2(1.72, -2), Vector2(2, -1.72), Vector2(-1.72, 2), Vector2(-2, 1.72)])]
		"chief":
			return [_rect(-2, -2, 4, 1.62)]
	return []


static func _symbol(id: String) -> Array:
	match id:
		"triangle":
			return [PackedVector2Array([Vector2(0, -0.6), Vector2(0.6, 0.45), Vector2(-0.6, 0.45)])]
		"star":
			var pts:= PackedVector2Array()
			for i in 10:
				pts.append(Vector2.from_angle(-PI / 2.0 + PI * i / 5.0) * (0.7 if i % 2 == 0 else 0.3))
			return [pts]
		"cross":
			return [PackedVector2Array([Vector2(-0.17, -0.7), Vector2(0.17, -0.7), Vector2(0.17, -0.17), Vector2(0.7, -0.17), Vector2(0.7, 0.17), Vector2(0.17, 0.17),
				Vector2(0.17, 0.7), Vector2(-0.17, 0.7), Vector2(-0.17, 0.17), Vector2(-0.7, 0.17), Vector2(-0.7, -0.17), Vector2(-0.17, -0.17)])]
		"crown":
			return [PackedVector2Array([Vector2(-0.65, 0.45), Vector2(-0.65, -0.35), Vector2(-0.33, 0.0), Vector2(0, -0.55), Vector2(0.33, 0.0), Vector2(0.65, -0.35), Vector2(0.65, 0.45)])]
		"sword":
			return [PackedVector2Array([Vector2(0, -0.85), Vector2(0.09, -0.7), Vector2(0.09, 0.25), Vector2(0.38, 0.25), Vector2(0.38, 0.38), Vector2(0.09, 0.38),
				Vector2(0.09, 0.8), Vector2(-0.09, 0.8), Vector2(-0.09, 0.38), Vector2(-0.38, 0.38), Vector2(-0.38, 0.25), Vector2(-0.09, 0.25), Vector2(-0.09, -0.7)])]
		"moon":
			var cut:= Geometry2D.clip_polygons(_circle(0.62), _circle(0.52, Vector2(0.28, -0.12)))
			return cut if not cut.is_empty() else [_circle(0.5)]
		"lozenge":
			return [PackedVector2Array([Vector2(0, -0.7), Vector2(0.45, 0), Vector2(0, 0.7), Vector2(-0.45, 0)])]
		"tower":
			return [PackedVector2Array([Vector2(-0.45, 0.65), Vector2(-0.45, -0.62), Vector2(-0.26, -0.62), Vector2(-0.26, -0.45), Vector2(-0.09, -0.45), Vector2(-0.09, -0.62),
				Vector2(0.09, -0.62), Vector2(0.09, -0.45), Vector2(0.26, -0.45), Vector2(0.26, -0.62), Vector2(0.45, -0.62), Vector2(0.45, 0.65)])]
		"sun":
			var parts: Array = [_circle(0.32, Vector2.ZERO, 24)]
			for i in 8:
				var a:= TAU * i / 8.0
				parts.append(PackedVector2Array([Vector2.from_angle(a - 0.22) * 0.4, Vector2.from_angle(a) * 0.75, Vector2.from_angle(a + 0.22) * 0.4]))
			return parts
		"axe":
			return [_rect(-0.07, -0.78, 0.14, 1.56), PackedVector2Array([Vector2(0.07, -0.62), Vector2(0.4, -0.82), Vector2(0.6, -0.55), Vector2(0.66, -0.28),
				Vector2(0.6, -0.02), Vector2(0.4, 0.22), Vector2(0.07, 0.02)])]
		"arrow":
			return [_rect(-0.06, -0.35, 0.12, 1.1), PackedVector2Array([Vector2(0, -0.8), Vector2(0.3, -0.35), Vector2(-0.3, -0.35)]),
				PackedVector2Array([Vector2(-0.06, 0.5), Vector2(-0.3, 0.8), Vector2(-0.3, 0.6), Vector2(-0.06, 0.35)]),
				PackedVector2Array([Vector2(0.06, 0.5), Vector2(0.3, 0.8), Vector2(0.3, 0.6), Vector2(0.06, 0.35)])]
	return []
