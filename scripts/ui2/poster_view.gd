class_name PosterView
extends RefCounted
# 酒場の依頼の貼り紙を、真ん中に大きく出す画面。掲示板に貼られた紙の雰囲気で。
# style: 0 = 古い羊皮紙（破れた縁・蝋の留め）／ 1 = 手配書（二重の枠・四隅の釘・受付の判）／ 2 = 掲示板（木の板に貼った紙）

const INK:= Color(0.22, 0.14, 0.08)
const INK_SOFT:= Color(0.38, 0.27, 0.17)
const RED_INK:= Color(0.62, 0.14, 0.1)
const GOLD:= Color(1.0, 0.82, 0.36)

static var style:= 2  # 12/17：C（掲示板）に決まり


static func _ink(text: String, size: int, color: Color = INK, title: bool = false) -> Label:
	var label:= Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 0)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_meta(UI.SMALL_OK, "貼り紙の文字")
	if title:
		UI.use_title_font(label)
	return label


# 依頼の詳しい文から、名前と「次の戦闘…報酬」の行（上に出す）を除く
static func _body_lines(town: Dictionary, poster: Dictionary, title: String) -> PackedStringArray:
	var lines: PackedStringArray = Quests.poster_detail(town, poster).split("\n")
	var out: PackedStringArray = []
	for k in lines.size():
		var one: String = lines[k].strip_edges()
		if one == "" or one == title or one.ends_with("「%s」" % title) or (k <= 1 and one.contains(L.t("camp.quests.reward_word"))):
			continue
		out.append(one)
	return out


static func open(camp: Control, town: Dictionary, index: int) -> void:
	var list: Array = Quests.posters(town)
	if index >= list.size():
		return
	var poster: Dictionary = list[index]
	var kind: String = poster["kind"]
	var title: String = poster["name"] if kind in [Quests.BOUNTY, Quests.CAPTURE, Quests.HUNT] else Quests.kind_name(kind)
	var layer:= Control.new()
	layer.name = "PosterView"
	layer.z_index = 40
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	camp.store_overlay.add_child(layer)
	for place_back in camp.store_overlay.get_children():
		if place_back.has_meta("place_back"):
			place_back.hide()
			var back_node: Control = place_back
			layer.tree_exiting.connect(func():
				if is_instance_valid(back_node):
					back_node.show())
	var shade:= ColorRect.new()
	shade.color = Color(0, 0, 0, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(shade)
	var view: Vector2 = camp.get_viewport_rect().size
	var pw:= 560.0
	var ph:= 470.0
	var center:= Vector2(view.x / 2, view.y / 2 - 10)
	if style == 2:
		_board(layer, center, Vector2(pw + 220, ph + 110))
	var paper:= Control.new()
	paper.size = Vector2(pw, ph)
	paper.position = center - paper.size / 2
	paper.pivot_offset = paper.size / 2
	paper.rotation = deg_to_rad([0.0, -1.0, 1.4][style])
	paper.draw.connect(func(): _draw_paper(paper, pw, ph))
	layer.add_child(paper)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	column.position = Vector2(46, 50 if style != 1 else 58)
	column.size = Vector2(pw - 92, ph - 100)
	paper.add_child(column)
	var head:= _ink(L.t("poster.head"), 18 if style != 1 else 26, RED_INK, true)
	if style == 1:
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(head)
	var name_label:= _ink(title, 36, INK, true)
	if style == 1:
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(name_label)
	var rule:= Control.new()
	rule.custom_minimum_size = Vector2(pw - 92, 10)
	rule.draw.connect(func():
		rule.draw_line(Vector2(0, 5), Vector2(pw - 92, 5), Color(INK_SOFT, 0.7), 1.5)
		if style == 1:
			rule.draw_line(Vector2(0, 9), Vector2(pw - 92, 9), Color(INK_SOFT, 0.5), 1.0))
	column.add_child(rule)
	var where:= Icons.rich_label(Quests.poster_line(town, poster), 20, INK, style == 1)
	where.custom_minimum_size.x = pw - 92
	where.add_theme_constant_override("outline_size", 0)
	where.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	column.add_child(where)
	var gap:= Control.new()
	gap.custom_minimum_size.y = 8
	column.add_child(gap)
	for line in _body_lines(town, poster, title):
		var quote: bool = line.begins_with("「")
		var body:= _ink(line, 17, INK_SOFT if quote else INK)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.custom_minimum_size.x = pw - 92
		if quote:
			body.add_theme_font_size_override("font_size", 16)
		column.add_child(body)
	if style == 1:
		var stamp:= Control.new()
		stamp.position = Vector2(pw - 150, ph - 140)
		stamp.size = Vector2(110, 110)
		stamp.pivot_offset = Vector2(55, 55)
		stamp.rotation = deg_to_rad(-14)
		stamp.draw.connect(func():
			stamp.draw_arc(Vector2(55, 55), 50, 0, TAU, 48, Color(RED_INK, 0.75), 3.0, true)
			stamp.draw_arc(Vector2(55, 55), 43, 0, TAU, 48, Color(RED_INK, 0.55), 1.5, true))
		var word:= _ink(L.t("poster.stamp"), 22, Color(RED_INK, 0.8), true)
		word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		word.size = Vector2(110, 110)
		stamp.add_child(word)
		paper.add_child(stamp)
	# 受ける・戻る
	var reason: String = Quests.block_reason(town, index)
	var buttons:= HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 40)
	layer.add_child(buttons)
	var take:= OptionsScreen._link(L.t("camp.quests.take"), 26, GOLD if reason == "" else Color(0.6, 0.6, 0.6), null)
	OptionsScreen._box(take)
	UI.use_title_font(take)
	take.disabled = reason != "" or poster.get("taken", false)
	take.tooltip_text = reason
	take.pressed.connect(func():
		layer.queue_free()
		camp.accept_bounty(index))
	buttons.add_child(take)
	# 地図で見る（依頼の場所に印がある時だけ）
	if not poster.get("taken", false) and not Quests.map_spots(poster).is_empty():
		var look:= OptionsScreen._link(L.t("quest.map.button_short"), 22, Color(0.95, 0.91, 0.82), null)
		look.name = "PosterMap"
		OptionsScreen._box(look)
		UI.use_title_font(look)
		look.tooltip_text = L.t("quest.map.button_tip")
		look.pressed.connect(func(): load("res://scripts/quest_map_peek.gd").open(camp, poster, null))
		buttons.add_child(look)
	var back:= OptionsScreen._link(L.t("ui.options.back"), 22, Color(0.95, 0.91, 0.82), null)
	OptionsScreen._box(back)
	UI.use_title_font(back)
	back.pressed.connect(func(): layer.queue_free())
	buttons.add_child(back)
	buttons.reset_size()
	buttons.position = Vector2(view.x - buttons.size.x - 60, view.y - 80)
	# 受けられない理由は、ボタンの左に文字で出す（ボタンの説明だけでは気付けない）
	if reason != "" and not poster.get("taken", false):
		var why:= OptionsScreen._text(L.t("camp.quests.cant", { "reason": reason }), 18, Color(1.0, 0.68, 0.55))
		why.name = "PosterWhy"
		why.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		why.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		why.position = Vector2(60, view.y - 72)
		why.size = Vector2(buttons.position.x - 60 - 24, 48)
		layer.add_child(why)
	layer.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			layer.queue_free())


static func _draw_paper(paper: Control, w: float, h: float) -> void:
	var rng:= RandomNumberGenerator.new()
	rng.seed = 7
	match style:
		0:
			# 古い羊皮紙：縁がぎざぎざに破れ、端ほど焼けて濃い。上に赤い蝋の留め
			var pts:= PackedVector2Array()
			var steps:= 18
			for k in steps:
				pts.append(Vector2(w * k / steps, rng.randf_range(0, 7)))
			for k in steps:
				pts.append(Vector2(w - rng.randf_range(0, 7), h * k / steps))
			for k in steps:
				pts.append(Vector2(w - w * k / steps, h - rng.randf_range(0, 8)))
			for k in steps:
				pts.append(Vector2(rng.randf_range(0, 7), h - h * k / steps))
			var shadow:= PackedVector2Array()
			for p in pts:
				shadow.append(p + Vector2(8, 10))
			paper.draw_colored_polygon(shadow, Color(0, 0, 0, 0.45))
			paper.draw_colored_polygon(pts, Color(0.87, 0.78, 0.6))
			for k in 6:
				var inset: float = 6 + k * 5
				paper.draw_rect(Rect2(inset, inset, w - inset * 2, h - inset * 2), Color(0.55, 0.38, 0.18, 0.05), false, 6.0)
			paper.draw_circle(Vector2(w * 0.78, h * 0.72), 50, Color(0.6, 0.45, 0.25, 0.08))
			paper.draw_circle(Vector2(w / 2, 18), 16, Color(0.55, 0.08, 0.06))
			paper.draw_circle(Vector2(w / 2 - 3, 15), 9, Color(0.72, 0.16, 0.12))
		1:
			# 手配書：白っぽい紙に二重の枠、四隅に釘
			paper.draw_rect(Rect2(8, 10, w, h), Color(0, 0, 0, 0.45))
			paper.draw_rect(Rect2(0, 0, w, h), Color(0.92, 0.87, 0.74))
			paper.draw_rect(Rect2(16, 16, w - 32, h - 32), Color(INK_SOFT, 0.8), false, 2.5)
			paper.draw_rect(Rect2(22, 22, w - 44, h - 44), Color(INK_SOFT, 0.5), false, 1.0)
			for c in [Vector2(12, 12), Vector2(w - 12, 12), Vector2(12, h - 12), Vector2(w - 12, h - 12)]:
				paper.draw_circle(c, 6, Color(0.25, 0.22, 0.2))
				paper.draw_circle(c - Vector2(1.5, 1.5), 2.5, Color(0.6, 0.58, 0.55))
		_:
			# 掲示板の紙：やや黄ばんだ紙、上の両端を赤い画鋲で留め、下の角が少しめくれる
			paper.draw_rect(Rect2(6, 9, w, h), Color(0, 0, 0, 0.5))
			paper.draw_rect(Rect2(0, 0, w, h), Color(0.89, 0.82, 0.66))
			paper.draw_rect(Rect2(0, 0, w, 26), Color(0.8, 0.7, 0.5, 0.35))
			var curl:= PackedVector2Array([Vector2(w - 34, h), Vector2(w, h - 34), Vector2(w, h)])
			paper.draw_colored_polygon(curl, Color(0.18, 0.12, 0.08))
			paper.draw_colored_polygon(PackedVector2Array([Vector2(w - 34, h), Vector2(w, h - 34), Vector2(w - 30, h - 30)]), Color(0.78, 0.68, 0.5))
			for c in [Vector2(34, 22), Vector2(w - 34, 22)]:
				paper.draw_circle(c + Vector2(2, 3), 9, Color(0, 0, 0, 0.35))
				paper.draw_circle(c, 9, Color(0.72, 0.14, 0.12))
				paper.draw_circle(c - Vector2(3, 3), 3, Color(1, 0.6, 0.55))


# 掲示板：木の板（横板と枠）に、ほかの古い紙が少し見える
static func _board(layer: Control, center: Vector2, size: Vector2) -> void:
	var board:= Control.new()
	board.size = size
	board.position = center - size / 2
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(func():
		board.draw_rect(Rect2(10, 14, size.x, size.y), Color(0, 0, 0, 0.5))
		board.draw_rect(Rect2(0, 0, size.x, size.y), Color(0.33, 0.21, 0.12))
		var plank: float = size.y / 6.0
		for k in 6:
			var tone: float = 0.02 * (k % 2)
			board.draw_rect(Rect2(14, 14 + k * (plank - 4.6), size.x - 28, plank - 6), Color(0.42 + tone, 0.28 + tone, 0.16))
			board.draw_line(Vector2(14, 14 + k * (plank - 4.6)), Vector2(size.x - 14, 14 + k * (plank - 4.6)), Color(0.2, 0.12, 0.06), 2.0)
		board.draw_rect(Rect2(0, 0, size.x, size.y), Color(0.22, 0.13, 0.07), false, 14.0)
		for scrap in [[Vector2(40, 60), Vector2(120, 150), -6.0], [Vector2(size.x - 150, size.y - 200), Vector2(110, 140), 5.0], [Vector2(size.x - 130, 40), Vector2(96, 90), 8.0]]:
			board.draw_set_transform(scrap[0] + scrap[1] / 2, deg_to_rad(scrap[2]), Vector2.ONE)
			board.draw_rect(Rect2(-scrap[1] / 2, scrap[1]), Color(0.75, 0.68, 0.52, 0.55))
			board.draw_circle(Vector2(0, -scrap[1].y / 2 + 10), 5, Color(0.4, 0.38, 0.35))
			board.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE))
	layer.add_child(board)
