class_name LotteGuide
extends RefCounted
# 酒場の中の案内。画面を少し暗くして、左にロッテを大きく出し、下の台詞の枠で話す（押すたびに次）。
# 話し終えたら、押してほしいボタンを金の枠で光らせ、「ここを押してね」と示す。
# 台詞の頭に「laugh|」のように書くと、その表情で話す（smile・laugh・normal など）。

const DELAY_MS:= 400


static func show(host: Control, lines: Array, target: Control = null, point_text: String = "", on_done: Callable = Callable()) -> Control:
	var left: Array = lines.duplicate()
	if left.is_empty():
		return null
	var layer:= Control.new()
	layer.name = "LotteGuide"
	layer.z_index = 60
	host.add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim:= ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	layer.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var face:= UI2.picture(UI2.ART + "lotte/lotte_smile.png")
	UI2.add(layer, face, 40, 250, 260, 338)
	# 下の台詞の枠の裏を塗りつぶす（後ろの画面の台詞が透けないように）
	var backing:= ColorRect.new()
	backing.color = Color(0.07, 0.05, 0.04, 1.0)
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(layer, backing, 34, 720 - 26 - 132, 1280 - 68, 128)
	var said:= UI2.dialog(layer, 32, 720 - 28 - 132, 1280 - 64, 132, L.t("ui2.speaker.receptionist"), "", 20)
	# 連打で読み飛ばさないよう、台詞が出てから少しのあいだは押しても進まない
	var gate:= { "ready_at": 0 }
	var show_next:= func() -> void:
		gate["ready_at"] = Time.get_ticks_msec() + DELAY_MS
		var line:= String(left.pop_front())
		var mood:= "laugh" if left.is_empty() else "smile"
		if line.contains("|") and line.find("|") < 10:
			mood = line.get_slice("|", 0)
			line = line.substr(line.find("|") + 1)
		var path:= UI2.ART + "lotte/lotte_%s.png" % mood
		face.texture = load(path) if ResourceLoader.exists(path) else load(UI2.ART + "lotte/lotte_smile.png")
		said.text = UI2.lines(line)
	show_next.call()
	dim.gui_input.connect(func(event: InputEvent):
		var tapped: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventScreenTouch and event.pressed)
		if not tapped or Time.get_ticks_msec() < int(gate["ready_at"]):
			return
		Sfx.play("tab")
		if left.is_empty():
			layer.queue_free()
			if target != null and is_instance_valid(target):
				point_at(host, target, point_text)
			if on_done.is_valid():
				on_done.call()
			return
		show_next.call())
	return layer


# ボタンを金の枠で囲んで、ゆっくり光らせる。横に「ここを押してね」。ボタンが押されるか、画面が変わると消える
const COVERS:= ["DailyBoard", "NameWindow", "RecruitUI"]


static func point_at(host: Control, target: Control, text: String = "") -> Control:
	var mark:= Control.new()
	mark.name = "LotteGuidePoint"
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.top_level = true
	mark.z_index = 55
	host.add_child(mark)
	# text が "-" なら、字は出さずに枠だけ光らせる（押す物でない所を指すとき）
	var label:= UI2.label("" if text == "-" else (text if text != "" else L.t("ui2.guide.press_here")), 20, Color(1, 0.9, 0.5))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 7)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	mark.add_child(label)
	var follow:= func() -> void:
		# 指すボタンが隠れた・押せなくなった（戦闘が終わったなど）ときは、光も隠す
		var usable: bool = is_instance_valid(target) and target.is_visible_in_tree() and not (target is BaseButton and (target as BaseButton).disabled)
		# 上に別の画面（掲示板・名前の小窓・勧誘）が開いているあいだも隠す。閉じれば、また光る
		if usable:
			for cover in COVERS:
				var over:= host.get_node_or_null(cover)
				if over != null and not over.is_queued_for_deletion() and not over.is_ancestor_of(target):
					usable = false
		# ほかの画面や小窓が上に重なっているあいだも隠す（どの画面でも）
		if usable and Guide.covered(target):
			usable = false
		mark.visible = usable
		if not usable:
			return
		var r: Rect2 = target.get_global_rect()
		mark.global_position = r.position - Vector2(8, 8)
		mark.size = r.size + Vector2(16, 16)
		label.size = Vector2(300, 26)
		# 下の方のボタンは、上に書く（ほかの物に重ならないように）。それ以外は左に
		# 左に場所が無い（画面の左端の）ボタンは、右から指す
		mark.set_meta("right", r.position.x < 360)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if mark.get_meta("right") else HORIZONTAL_ALIGNMENT_RIGHT
		if r.position.y > mark.get_viewport_rect().size.y * 0.7:
			label.position = Vector2(mark.size.x - 300, -32)
		elif mark.get_meta("right"):
			label.position = Vector2(mark.size.x + 52, mark.size.y / 2 - 13)
		else:
			label.position = Vector2(-352, mark.size.y / 2 - 13)
		mark.queue_redraw()
	follow.call()
	mark.draw.connect(func():
		var t:= Time.get_ticks_msec() / 1000.0
		var glow:= 0.5 + 0.5 * sin(t * 5.0)
		var r:= Rect2(Vector2.ZERO, mark.size)
		# 中を淡く金色で満たして、ボタンそのものを明るく見せる
		mark.draw_rect(r, Color(1, 0.82, 0.3, 0.12 + 0.18 * glow))
		# 外へ広がる光の輪（太く、何重にも）
		for k in 6:
			mark.draw_rect(r.grow(4 + k * 4 + glow * 4), Color(1, 0.78, 0.25, (0.38 - k * 0.06) * (0.5 + 0.5 * glow)), false, 4.0)
		mark.draw_rect(r, Color(1, 0.92, 0.5, 0.85 + 0.15 * glow), false, 5.0)
		# 外へ広がって消える波紋
		var wave:= fmod(t, 1.2) / 1.2
		mark.draw_rect(r.grow(6 + wave * 26), Color(1, 0.9, 0.5, 0.7 * (1.0 - wave)), false, 3.0)
		if text == "-":
			return
		# 左から指す大きな三角（前後に動く）。左端のボタンは右から
		var side:= -1.0 if bool(mark.get_meta("right", false)) else 1.0
		var tip:= Vector2(-10 - 12 * glow, mark.size.y / 2) if side > 0 else Vector2(mark.size.x + 10 + 12 * glow, mark.size.y / 2)
		var back:= Vector2(-28 * side, 0)
		mark.draw_colored_polygon(PackedVector2Array([tip, tip + back + Vector2(0, -17), tip + back + Vector2(0, 17)]), Color(1, 0.86, 0.4))
		mark.draw_polyline(PackedVector2Array([tip, tip + back + Vector2(0, -17), tip + back + Vector2(0, 17), tip]), Color(0.3, 0.18, 0.05), 2.0))
	var timer:= Timer.new()
	timer.wait_time = 0.05
	timer.autostart = true
	timer.timeout.connect(follow)
	mark.add_child(timer)
	if target is BaseButton:
		(target as BaseButton).pressed.connect(func():
			if is_instance_valid(mark):
				mark.queue_free(), CONNECT_ONE_SHOT)
	return mark
