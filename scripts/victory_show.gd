extends RefCounted





# 光の筋を出す格（名品より上）
const SHINING:= [Grades.RARE, Grades.MASTER, Grades.RELIC]

const CARD_WIDTH:= 124.0
const CARD_HEIGHT:= 92.0
const CARD_GAP:= 10

const GOLD_COLOR:= Color(1.0, 0.8, 0.3)
const MERIT_COLOR:= Color(0.62, 0.8, 1.0)
const NOTE_COLOR:= Color(0.75, 0.85, 0.75)
const CARD_BG:= Color(0.121, 0.095, 0.074, 0.96)

const FALLEN_COLOR:= Color(0.62, 0.66, 0.74)




static func card(picture: Control, main_text: String, main_color: Color, sub_text: String, border: Color,
		glow: bool, tip: String, main_size: int = 22) -> VBoxContainer:
	var box:= VBoxContainer.new()
	box.name = "RewardCard"
	box.custom_minimum_size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.tooltip_text = tip
	box.pivot_offset = Vector2(CARD_WIDTH, CARD_HEIGHT) / 2.0
	var style:= StyleBoxFlat.new()
	style.bg_color = CARD_BG
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	if glow:
		style.shadow_color = Color(border, 0.55)
		style.shadow_size = 9
	box.set_meta("card_style", style)
	box.draw.connect(func(): box.draw_style_box(style, Rect2(Vector2.ZERO, box.size)))
	picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(picture)
	var main:= UI.make_label(main_text, main_size)
	main.name = "Main"
	main.add_theme_color_override("font_color", main_color)
	main.custom_minimum_size.x = CARD_WIDTH - 8
	main.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	UI.fit_text(main, main_size, maxi(main_size - 3, 11), true)
	main.max_lines_visible = 2
	main.add_theme_constant_override("line_spacing", -3)
	main.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(main)
	var sub:= UI.make_label(sub_text, 12)
	sub.name = "Sub"
	sub.add_theme_color_override("font_color", Color(0.78, 0.8, 0.86))
	sub.custom_minimum_size.x = CARD_WIDTH - 8
	# 長いときは2行に折り返す（「…」で切らない）
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.max_lines_visible = 2
	sub.add_theme_constant_override("line_spacing", -3)
	sub.clip_text = true
	UI.fit_text(sub, 12, 10, true)
	sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(sub)
	return box



static func icon(id: String, size: int = 34, shape: String = Icons.PLAIN, color: Color = Color.WHITE) -> Control:
	var chip:= Icons.chip(id, "", "", size, shape, color)
	chip.tooltip_text = ""
	return chip



static func gold_card(title: String, amount: int, tip: String = "") -> VBoxContainer:
	var made:= card(icon("gold", 34), L.t("victory.gold_value", { "amount": amount }), GOLD_COLOR, title, GOLD_COLOR, true, tip if tip != "" else L.t("victory.gold_tip", { "title": title, "amount": amount }), 24)
	made.set_meta("count_to", amount)
	return made



static func note_card(icon_id: String, title: String, text: String, border: Color = NOTE_COLOR) -> VBoxContainer:
	return card(icon(icon_id, 34), title, border, text, border, false, "%s\n%s" % [title, text], 16)



# 名品・逸品：札の後ろで光の筋がゆっくり回り、粒が舞う
static func rays(box: Control, color: Color, strong: bool) -> Node2D:
	# 札は VBox なので、並びに入らない Node2D で描く
	var shine:= Node2D.new()
	shine.name = "RareRays"
	shine.show_behind_parent = true
	shine.set_meta("born", Time.get_ticks_msec())
	shine.draw.connect(func():
		var age: float = (Time.get_ticks_msec() - int(shine.get_meta("born"))) / 1000.0
		var c:= box.size / 2.0
		var beat:= 0.5 + 0.5 * sin(age * 3.0)
		var long: float = (118.0 if strong else 92.0) * (1.0 + 0.5 * maxf(0.5 - age, 0.0))
		for k in (14 if strong else 10):
			var way:= Vector2.RIGHT.rotated(TAU * k / (14.0 if strong else 10.0) + age * 0.5)
			var tip:= c + way * long * (1.0 if k % 2 == 0 else 0.78)
			var side:= way.orthogonal() * 9.0
			shine.draw_colored_polygon(PackedVector2Array([c + side, tip, c - side]), Color(color, 0.22 + 0.16 * beat))
		for k in (16 if strong else 9):
			var go:= fposmod(age * 0.45 + k * 0.381, 1.0)
			var at:= c + Vector2(cos(k * 2.4) * (40.0 + 30.0 * go), 44.0 - 110.0 * go)
			var r:= 3.4 * sin(go * PI)
			shine.draw_line(at - Vector2(r * 2.0, 0), at + Vector2(r * 2.0, 0), Color(1, 1, 0.85, 0.9), 1.6)
			shine.draw_line(at - Vector2(0, r * 2.0), at + Vector2(0, r * 2.0), Color(1, 1, 0.85, 0.9), 1.6))
	var clock:= Timer.new()
	clock.wait_time = 1.0 / 30.0
	clock.autostart = true
	clock.timeout.connect(shine.queue_redraw)
	shine.add_child(clock)
	box.add_child(shine, false, Node.INTERNAL_MODE_BACK)
	return shine



static func title_glow(label: Control) -> Control:
	var glow:= Control.new()
	glow.name = "TitleGlow"
	glow.show_behind_parent = true
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.draw.connect(func():
		var center:= glow.size / 2.0
		var radius:= Vector2(maxf(glow.size.x * 0.18, 150.0), maxf(glow.size.y * 0.75, 44.0))
		for step in 16:
			var t:= 1.0 - step / 16.0
			var points:= PackedVector2Array()
			for n in 40:
				var angle:= TAU * n / 40.0
				points.append(center + Vector2(cos(angle) * radius.x * t, sin(angle) * radius.y * t))
			glow.draw_colored_polygon(points, Color(1.0, 0.74, 0.28, 0.032)))
	label.add_child(glow)
	return glow



static func confetti(host: Control, at: Vector2) -> Array:
	var made:= []
	var coins:= CPUParticles2D.new()
	coins.name = "ConfettiCoins"
	coins.position = at
	coins.amount = 26
	coins.one_shot = true
	coins.explosiveness = 0.85
	coins.lifetime = 2.4
	coins.texture = Icons.texture("gold")
	coins.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	coins.emission_rect_extents = Vector2(160, 10)
	coins.direction = Vector2(0, -1)
	coins.spread = 55.0
	coins.initial_velocity_min = 260.0
	coins.initial_velocity_max = 430.0
	coins.gravity = Vector2(0, 620)
	coins.angular_velocity_min = -360.0
	coins.angular_velocity_max = 360.0
	var coin_size: float = coins.texture.get_size().x if coins.texture != null else 64.0
	coins.scale_amount_min = 16.0 / coin_size
	coins.scale_amount_max = 24.0 / coin_size
	var fade:= Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.75, Color(1, 1, 1, 1))
	coins.color_ramp = fade
	host.add_child(coins)
	made.append(coins)
	var embers:= CPUParticles2D.new()
	embers.name = "ConfettiEmbers"
	embers.position = at
	embers.amount = 60
	embers.one_shot = true
	embers.explosiveness = 0.7
	embers.lifetime = 2.0
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(220, 24)
	embers.direction = Vector2(0, -1)
	embers.spread = 80.0
	embers.initial_velocity_min = 60.0
	embers.initial_velocity_max = 220.0
	embers.gravity = Vector2(0, -40)
	embers.damping_min = 20.0
	embers.damping_max = 50.0
	embers.scale_amount_min = 3.0
	embers.scale_amount_max = 6.0
	var fire:= Gradient.new()
	fire.set_color(0, Color(1.0, 0.95, 0.6, 1.0))
	fire.set_color(1, Color(0.9, 0.25, 0.05, 0.0))
	fire.add_point(0.4, Color(1.0, 0.6, 0.15, 0.9))
	embers.color_ramp = fire
	host.add_child(embers)
	made.append(embers)
	for one in made:
		one.emitting = true
	return made
