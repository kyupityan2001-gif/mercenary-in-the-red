class_name UI
extends RefCounted


const BACKGROUND_COLOR:= Color(0.137, 0.108, 0.084)

const PANEL_COLOR:= Color(0.18, 0.141, 0.11, 0.82)

const PANEL_ALPHA:= 0.82
const BUTTON_ALPHA:= 0.9

const TEXT_SHADOW:= Color(0, 0, 0, 0.7)
const TITLE_SCENE:= "res://title.tscn"
const BATTLE_SCENE:= "res://main.tscn"
const CODEX_SCENE:= "res://codex.tscn"
const CAMP_SCENE:= "res://camp.tscn"
const EVENT_SCENE:= "res://event.tscn"
const SETUP_SCENE:= "res://setup.tscn"
const RECORDS_SCENE:= "res://records.tscn"

const BASE_SCENE:= "res://base.tscn"
const MAP_SCENE:= "res://map.tscn"
const CHEST_SCENE:= "res://chest.tscn"




const FONT_MIN:= 18
const PRESS_MIN:= 64

const SMALL_OK:= &"small_ok"


const CARD_FACE:= &"card_face"

const FONT_SCALE:= 1.4
const FONT_ADD_MAX:= 9.0

const ICON_SCALE:= 1.4

static var raw_depth:= 0



static func fs(n) -> int:
	var size:= int(n)
	if raw_depth > 0 or size <= 0:
		return size
	return maxi(FONT_MIN, roundi(minf(size * FONT_SCALE, size + FONT_ADD_MAX)))



static func px(n) -> int:
	if raw_depth > 0:
		return int(n)
	return roundi(float(n) * ICON_SCALE)



static func press_size(control: Control) -> void:
	control.custom_minimum_size = Vector2(maxf(control.custom_minimum_size.x, PRESS_MIN), maxf(control.custom_minimum_size.y, PRESS_MIN))



static func safe_margins(viewport: Viewport) -> Rect2:
	var margins:= Rect2()
	if viewport == null or not OS.has_feature("mobile"):
		return margins
	var safe:= DisplayServer.get_display_safe_area()
	var screen:= DisplayServer.screen_get_size()
	if safe.size.x <= 0 or screen.x <= 0:
		return margins
	var view:= viewport.get_visible_rect().size
	var ratio:= view.x / float(screen.x)
	margins.position = Vector2(safe.position.x, safe.position.y) * ratio
	margins.size = Vector2(screen.x - safe.end.x, screen.y - safe.end.y) * ratio
	return margins



const STAR_COLORS:= {
	1: Color(0.8, 0.5, 0.26), 2: Color(0.76, 0.79, 0.85), 3: Color(1.0, 0.82, 0.2),
	4: Color(0.88, 0.98, 0.95), 5: Color(0.62, 0.92, 1.0),
}

const STAR_OUTLINES:= {
	2: Color(0.3, 0.33, 0.4), 3: Color(0.6, 0.36, 0.02), 4: Color(0.25, 0.62, 0.6, 0.95), 5: Color(0.12, 0.42, 1.0, 0.95),
}



static func make_stars(tier: int, font_size: int = 13) -> Label:
	var label:= Label.new()
	label.text = "★".repeat(tier)
	label.add_theme_font_size_override("font_size", fs(font_size) + (1 if tier >= 4 else 0) + (1 if tier >= 5 else 0))
	label.add_theme_color_override("font_color", STAR_COLORS.get(tier, Color(0.75, 0.8, 0.9)))
	if STAR_OUTLINES.has(tier):
		label.add_theme_constant_override("outline_size", [0, 0, 1, 2, 4, 5][tier])
		label.add_theme_color_override("font_outline_color", STAR_OUTLINES[tier])
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label



static func make_job_line(job_name: String, tier: int, font_size: int = 13, text_color: Color = Color(0.75, 0.8, 0.9)) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if job_name != "":
		var job:= make_label(job_name, font_size)
		job.add_theme_color_override("font_color", text_color)
		job.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(job)
	if tier > 0:
		row.add_child(make_stars(tier, font_size))
	return row


static func make_label(text: String, font_size: int = 20) -> Label:
	var label:= Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", fs(font_size))
	return label






static func fit_text(label: Label, base_size: int, min_size: int, wrap: bool = false) -> Label:
	base_size = fs(base_size)
	min_size = mini(fs(min_size), base_size)
	label.set_meta("fit_sizes", Vector3i(base_size, min_size, 1 if wrap else 0))
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_size_override("font_size", base_size)
	label.resized.connect(func(): _fit_now(label))
	label.draw.connect(func():
		if str(label.get_meta("fit_text", "")) != label.text:
			_fit_now.call_deferred(label))
	return label


# 画面の横幅からはみ出さないように、文字の幅を広い順に削る。
# outer は画面全体を覆う一番外側のコンテナ。中身の最小幅が画面より広いと、
# 右端のボタン（地図を開く・次のターンへ など）が画面の外に押し出されるため。
# groups は [Label か Button の配列, その組で削ってよい一番狭い幅] の配列。
# 前の組から順に削り、足りなければ次の組を削る（同じものを、もっと狭い幅でもう一度並べてもよい）。
# 削った文字は「…」になる。全文はツールチップで読めるようにしておくこと。
# 毎回いったん元の幅に戻してから削るので、場所が空けば元の幅に戻る。
static func fit_to_screen(outer: Control, groups: Array) -> void:
	if not is_instance_valid(outer) or not outer.is_inside_tree():
		return
	var reset: Array[Control] = []
	var shown_groups: Array = []
	for group in groups:
		var shown: Array[Control] = []
		for one in group[0]:
			if (one is Label or one is Button) and is_instance_valid(one):
				var control: Control = one
				if control not in reset:
					control.custom_minimum_size.x = _natural_width(control)
					reset.append(control)
				if control.is_visible_in_tree():
					shown.append(control)
		shown_groups.append([shown, float(group[1])])
	var room:= outer.get_viewport_rect().size.x
	for pair in shown_groups:
		var shown: Array[Control] = pair[0]
		var narrowest: float = pair[1]
		for _step in 32:
			var over:= outer.get_combined_minimum_size().x - room
			if over <= 0.5:
				return
			var widest: Control = null
			for control in shown:
				if control.custom_minimum_size.x > narrowest and (widest == null or control.custom_minimum_size.x > widest.custom_minimum_size.x):
					widest = control
			if widest == null:
				break
			widest.custom_minimum_size.x = maxf(narrowest, widest.custom_minimum_size.x - ceilf(over))
			if widest is Button:
				var button: Button = widest
				button.clip_text = true
				button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				if button.tooltip_text == "" or button.tooltip_text == str(button.get_meta("fit_tip", "")):
					button.tooltip_text = button.text
					button.set_meta("fit_tip", button.text)


# 最後の安全網。outer（画面全体を覆うコンテナ）の中身が画面より広くなってしまったら、
# 画面全体を縮めて収める。右端のボタンが画面の外に出て進めなくなることを、どんな表示でも防ぐ。
# ふだんは fit_to_screen で文字を縮めて収まるので、これが効くのは想定外のときだけ。
static func guard_screen(outer: Control) -> void:
	if not is_instance_valid(outer) or outer.has_meta("screen_guard"):
		return
	var check:= func(): _apply_guard.call_deferred(outer)
	outer.set_meta("screen_guard", check)
	outer.minimum_size_changed.connect(check)
	outer.resized.connect(check)
	var viewport:= outer.get_viewport()
	if viewport != null:
		viewport.size_changed.connect(check)
		outer.tree_exiting.connect(func():
			if is_instance_valid(viewport) and viewport.size_changed.is_connected(check):
				viewport.size_changed.disconnect(check))
	check.call()


static func _apply_guard(outer: Control) -> void:
	if not is_instance_valid(outer) or not outer.is_inside_tree():
		return
	var screen:= outer.get_viewport_rect().size
	var need:= outer.get_combined_minimum_size()
	var shrink:= 1.0
	if need.x > screen.x + 0.5:
		shrink = screen.x / need.x
	var right:= screen.x / shrink - screen.x
	var bottom:= screen.y / shrink - screen.y
	if is_equal_approx(outer.scale.x, shrink) and is_equal_approx(outer.offset_right, right) and is_equal_approx(outer.offset_bottom, bottom):
		return
	if shrink < 1.0 and OS.has_environment("WIDE_DBG"):
		var at: Control = outer
		var path:= ""
		while at != null:
			path += " > %s(%s %d)" % [at.name, at.get_class(), int(at.get_combined_minimum_size().x)]
			var best: Control = null
			for c in at.get_children():
				if c is Control and c.visible and (best == null or c.get_combined_minimum_size().x > best.get_combined_minimum_size().x): best = c
			at = best
		printerr("WIDE ", path)
	if shrink < 1.0:
		push_warning("画面からはみ出したので縮めて表示: %s (必要な幅 %d)" % [outer.get_path(), int(need.x)])
	outer.pivot_offset = Vector2.ZERO
	outer.scale = Vector2(shrink, shrink)
	outer.offset_left = 0.0
	outer.offset_top = 0.0
	outer.offset_right = right
	outer.offset_bottom = bottom


static func _natural_width(control: Control) -> float:
	if control.has_meta("fit_natural"):
		return float(control.get_meta("fit_natural"))
	if control is Button:

		var button: Button = control
		if not button.has_meta("fit_base_min"):
			button.set_meta("fit_base_min", button.custom_minimum_size.x)
		button.clip_text = false
		button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		button.custom_minimum_size.x = float(button.get_meta("fit_base_min"))
		if button.has_meta("fit_tip") and button.tooltip_text == str(button.get_meta("fit_tip")):
			button.tooltip_text = ""
			button.remove_meta("fit_tip")
		return button.get_combined_minimum_size().x
	var label: Label = control
	var font_size:= label.get_theme_font_size("font_size")
	if label.has_meta("fit_sizes"):
		font_size = (label.get_meta("fit_sizes") as Vector3i).x
	return _widest_line(label.text, label.get_theme_font("font"), font_size) + 2.0




const FIT_CHANGE_LIMIT:= 4
const FIT_CHANGE_FRAMES:= 30

static func _may_change(node: Control, key: String, text: String) -> bool:
	var frame:= Engine.get_process_frames()
	var seen: Array = node.get_meta(key, ["", 0, frame])
	if seen[0] != text or frame - int(seen[2]) > FIT_CHANGE_FRAMES:
		seen = [text, 0, frame]
	if seen[1] >= FIT_CHANGE_LIMIT:
		return false
	seen[1] += 1
	node.set_meta(key, seen)
	return true


# 1行の文が欄より長くて端が切れるとき、入るまで字を小さくする（10 か、もとの半分まで）。
# clip_text か「…」で切る設定の Label すべてに、Hotkeys が付ける
const CLIP_MIN:= 10

# 字を書ける幅（枠の左右の余白を引いたあと）
static func _text_room(label: Label) -> float:
	var style:= label.get_theme_stylebox("normal")
	return label.size.x - (style.get_minimum_size().x if style != null else 0.0)


static func watch_clipped(label: Label) -> void:
	if label.has_meta("clip_watch") or label.has_meta("fit_sizes"):
		return
	# 折り返す文は、行の数に決まりがあるとき（図鑑の名前は2行まで、など）だけ見る
	if label.autowrap_mode != TextServer.AUTOWRAP_OFF:
		if label.max_lines_visible <= 0:
			return
	elif not (label.clip_text or label.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING):
		return
	label.set_meta("clip_watch", true)
	label.resized.connect(func(): _shrink_clipped(label))
	label.draw.connect(func():
		if str(label.get_meta("clip_text", "")) != label.text:
			_shrink_clipped.call_deferred(label))
	_shrink_clipped(label)


static func _shrink_clipped(label: Label) -> void:
	if not is_instance_valid(label) or label.size.x <= 4.0 or label.has_meta("fit_sizes"):
		return
	label.set_meta("clip_text", label.text)
	var now: int = label.get_theme_font_size("font_size")
	var base: int = int(label.get_meta("clip_base", now))
	# ほかの所が字の大きさを変えたら、それをもとの大きさにする
	if now != int(label.get_meta("clip_set", now)):
		base = now
	var font: Font = label.get_theme_font("font")
	var lowest: int = mini(base, maxi(CLIP_MIN, roundi(base * 0.5)))
	var want:= base
	if label.autowrap_mode != TextServer.AUTOWRAP_OFF:
		var room: float = _text_room(label)
		lowest = mini(base, maxi(12, lowest))
		while want > lowest and roundi(font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, room, want).y / font.get_height(want)) > label.max_lines_visible:
			want -= 1
		lowest = want
	while want > lowest:
		var widest:= 0.0
		for line in label.text.split("\n"):
			widest = maxf(widest, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, want).x)
		if widest <= _text_room(label) + 1.0:
			break
		want -= 1
		# いちばん小さくしても入らない長い文は、縮めずに元の大きさで「…」にする
		if want == lowest and _widest_line(label.text, font, want) > _text_room(label) + 1.0:
			want = base
			break
	label.set_meta("clip_base", base)
	label.set_meta("clip_set", want)
	if want != now:
		label.add_theme_font_size_override("font_size", want)


static func _fit_now(label: Label) -> void:
	if not is_instance_valid(label) or not label.has_meta("fit_sizes"):
		return
	label.set_meta("fit_text", label.text)
	var width:= _text_room(label)
	if width <= 4.0:
		return
	var sizes: Vector3i = label.get_meta("fit_sizes")
	var font:= label.get_theme_font("font")

	if sizes.z == 1:

		var whole: String = label.text
		if label.has_meta("fit_shown") and label.text == str(label.get_meta("fit_shown")):
			whole = str(label.get_meta("fit_whole", label.text))
		label.set_meta("fit_whole", whole)


		var split:= whole.replace("　", "\n") if whole.contains("　") else _soft_split(label, whole)
		if split != whole and not whole.contains("\n"):
			var shown:= whole if _widest_line(whole, font, sizes.y) <= width else split
			if shown != label.text and _may_change(label, "fit_changes", whole):
				label.text = shown
			label.set_meta("fit_shown", label.text)
			label.set_meta("fit_text", label.text)
	var size:= sizes.x
	while size > sizes.y and _widest_line(label.text, font, size) > width:
		size -= 1
	var wrap:= sizes.z == 1 and _widest_line(label.text, font, size) > width
	# それでも入らないとき（英語の長い名前など）は、「…」で切る前に、もう少し小さくする
	var lowest: int = maxi(CLIP_MIN, roundi(sizes.x * 0.5))
	if not wrap:
		while size > lowest and _widest_line(label.text, font, size) > width:
			size -= 1
		if _widest_line(label.text, font, size) > width:
			size = sizes.y
	elif label.max_lines_visible > 0:
		while size > lowest and font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, width, size).y > font.get_height(size) * label.max_lines_visible + 1.0:
			size -= 1
	var mode:= TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	if (label.autowrap_mode != mode or label.get_theme_font_size("font_size") != size) and not _may_change(label, "fit_changes", label.text):
		return
	if label.autowrap_mode != mode:
		label.autowrap_mode = mode
		label.clip_text = not wrap

		label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING if wrap else TextServer.OVERRUN_TRIM_ELLIPSIS
	if label.get_theme_font_size("font_size") != size:
		label.add_theme_font_size_override("font_size", size)



static func _soft_split(label: Label, whole: String) -> String:
	if not label.has_meta("fit_soft_break") or whole.length() < 4:
		return whole
	var marks: String = str(label.get_meta("fit_soft_break"))
	var best:= -1
	for i in range(1, whole.length() - 2):
		if marks.contains(whole[i]) and (best < 0 or absf(i + 0.5 - whole.length() / 2.0) < absf(best + 0.5 - whole.length() / 2.0)):
			best = i

	if best < 0:
		for i in range(1, whole.length() - 2):
			if _is_katakana(whole[i + 1]) and not _is_katakana(whole[i]) and (best < 0 or absf(i + 0.5 - whole.length() / 2.0) < absf(best + 0.5 - whole.length() / 2.0)):
				best = i
	if best < 0:
		return whole
	return whole.substr(0, best + 1) + "\n" + whole.substr(best + 1)


static func _is_katakana(one: String) -> bool:
	var code:= one.unicode_at(0)
	return code >= 12448 and code <= 12543




static func fit_button(button: Button, base_size: int, min_size: int, wrap: bool = false) -> Button:
	base_size = fs(base_size)
	min_size = mini(fs(min_size), base_size)
	button.set_meta("fit_button", Vector2i(base_size, min_size))
	button.set_meta("fit_wrap", wrap)
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.add_theme_font_size_override("font_size", base_size)
	button.resized.connect(func(): _fit_button_now(button))
	button.draw.connect(func():
		if str(button.get_meta("fit_text", "")) != button.text:
			_fit_button_now.call_deferred(button))
	return button



static func fit_button_parts(button: Button, first: String, second: String, base_size: int, min_size: int, short_first: String = "") -> Button:
	button.set_meta("fit_parts", PackedStringArray([first, second, short_first if short_first != "" else first]))
	button.text = L.t("ui.parts_join", { "first": first, "second": second })
	fit_button(button, base_size, min_size)
	button.add_theme_constant_override("line_spacing", -3)
	return button


static func _fit_button_now(button: Button) -> void:
	if not is_instance_valid(button) or not button.has_meta("fit_button"):
		return
	button.set_meta("fit_text", button.text)
	var room:= button.size.x
	if room <= 8.0:
		return
	var style:= button.get_theme_stylebox("normal")
	if style != null:
		room -= style.get_margin(SIDE_LEFT) + style.get_margin(SIDE_RIGHT)
	if button.icon != null:
		var icon_width:= float(button.icon.get_width())
		var limit:= button.get_theme_constant("icon_max_width")
		if limit > 0:
			icon_width = minf(icon_width, limit)
		if button.expand_icon:
			icon_width = minf(icon_width, button.size.y)
		room -= icon_width + button.get_theme_constant("h_separation")
	var sizes: Vector2i = button.get_meta("fit_button")
	var font:= button.get_theme_font("font")

	if button.has_meta("fit_parts"):
		var parts: PackedStringArray = button.get_meta("fit_parts")
		var one:= L.t("ui.parts_join", { "first": parts[0], "second": parts[1] })
		var shown:= one
		if _widest_line(one, font, sizes.y) > room:

			var head: String = parts[0] if parts.size() < 3 or _widest_line(parts[0], font, sizes.y) <= room else parts[2]
			shown = "%s\n%s" % [head, parts[1]]
		if shown != button.text:
			if not _may_change(button, "fit_changes", one):
				return
			button.text = shown
			button.set_meta("fit_text", shown)
	var size:= sizes.x
	while size > sizes.y and _widest_line(button.text, font, size) > room:
		size -= 1
	var wrap: bool = button.get_meta("fit_wrap", false) and _widest_line(button.text, font, size) > room
	var mode:= TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	var changing: bool = button.get_theme_font_size("font_size") != size or (button.get_meta("fit_wrap", false) and button.autowrap_mode != mode)
	if changing and not _may_change(button, "fit_changes", button.text):
		return
	if button.get_theme_font_size("font_size") != size:
		button.add_theme_font_size_override("font_size", size)

	if button.get_meta("fit_wrap", false):
		if button.autowrap_mode != mode:
			button.autowrap_mode = mode
			button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING if wrap else TextServer.OVERRUN_TRIM_ELLIPSIS
			button.clip_text = not wrap
			button.add_theme_constant_override("line_spacing", -4 if wrap else 0)






static func avoid_orphan(label: Label, min_size: int = 0, drop: int = 2) -> Label:
	if label.has_meta("orphan_drop"):
		return label
	if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.set_meta("orphan_drop", Vector2i(fs(min_size) if min_size > 0 else 0, drop))
	label.set_meta("orphan_floor", 11 if raw_depth > 0 else FONT_MIN)
	label.resized.connect(func(): _orphan_now(label))
	label.draw.connect(func():
		if str(label.get_meta("orphan_text", "")) != label.text:
			_orphan_now.call_deferred(label))
	return label


static func _orphan_now(label: Label) -> void:
	if not is_instance_valid(label) or not label.has_meta("orphan_drop"):
		return
	label.set_meta("orphan_text", label.text)
	if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
		return

	if label.has_meta("fit_sizes"):
		return
	var width:= label.size.x
	var style:= label.get_theme_stylebox("normal")
	if style != null:
		width -= style.get_minimum_size().x
	if width <= 4.0 or label.text.length() < 4:
		return
	var current:= label.get_theme_font_size("font_size")
	var base: int = label.get_meta("orphan_base", current)
	if current != int(label.get_meta("orphan_set", -1)):
		base = current
		label.set_meta("orphan_base", base)
	var limits: Vector2i = label.get_meta("orphan_drop")

	var floor_size: int = label.get_meta("orphan_floor", FONT_MIN)
	var lowest: int = maxi(limits.x, mini(base, floor_size)) if limits.x > 0 else maxi(base - limits.y, mini(base, floor_size))
	var font:= label.get_theme_font("font")
	var size:= base
	if _has_short_line(label.text, font, base, width):
		for smaller in range(base - 1, lowest - 1, -1):
			if not _has_short_line(label.text, font, smaller, width):
				size = smaller
				break
	if current != size and not _may_change(label, "orphan_changes", label.text):
		return
	label.set_meta("orphan_set", size)
	if current != size:
		label.add_theme_font_size_override("font_size", size)



static func avoid_orphan_button(button: Button) -> Button:
	if button.has_meta("orphan_button"):
		return button
	button.set_meta("orphan_button", true)
	button.set_meta("orphan_floor", 11 if raw_depth > 0 else FONT_MIN)
	button.resized.connect(func(): _orphan_button_now(button))
	button.draw.connect(func():
		if str(button.get_meta("orphan_text", "")) != button.text:
			_orphan_button_now.call_deferred(button))
	return button


static func _orphan_button_now(button: Button) -> void:
	if not is_instance_valid(button):
		return
	button.set_meta("orphan_text", button.text)
	if button.autowrap_mode == TextServer.AUTOWRAP_OFF or button.has_meta("fit_button"):
		return
	if button.text.length() < 4:
		return
	var room:= button.size.x
	var style:= button.get_theme_stylebox("normal")
	if style != null:
		room -= style.get_margin(SIDE_LEFT) + style.get_margin(SIDE_RIGHT)
	if button.icon != null:
		var icon_width:= float(button.icon.get_width())
		var limit:= button.get_theme_constant("icon_max_width")
		if limit > 0:
			icon_width = minf(icon_width, limit)
		room -= icon_width + button.get_theme_constant("h_separation")
	if room <= 8.0:
		return
	var current:= button.get_theme_font_size("font_size")
	var base: int = button.get_meta("orphan_base", current)
	if current != int(button.get_meta("orphan_set", -1)):
		base = current
		button.set_meta("orphan_base", base)
	var font:= button.get_theme_font("font")
	var size:= base
	if _has_short_line(button.text, font, base, room):
		for smaller in range(base - 1, maxi(base - 2, mini(base, int(button.get_meta("orphan_floor", FONT_MIN)))) - 1, -1):
			if not _has_short_line(button.text, font, smaller, room):
				size = smaller
				break
	if current != size and not _may_change(button, "orphan_changes", button.text):
		return
	button.set_meta("orphan_set", size)
	if current != size:
		button.add_theme_font_size_override("font_size", size)



static func _has_short_line(text: String, font: Font, size: int, width: float) -> bool:
	for part in text.split("\n"):
		if part.length() < 4:
			continue
		var para:= TextParagraph.new()
		para.add_string(part, font, size)
		para.width = width
		para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		if para.get_line_count() < 2:
			continue
		var last_range:= para.get_line_range(para.get_line_count() - 1)
		var last:= part.substr(last_range.x, last_range.y - last_range.x).strip_edges()
		var count:= 0
		for ch in last:
			if not ch in "、。，．）」』】〕・…！？!?)]":
				count += 1
		if count <= 3:
			return true
	return false


static func _widest_line(text: String, font: Font, size: int) -> float:
	var widest:= 0.0
	for line in text.split("\n"):
		widest = maxf(widest, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
	return widest




static func glue(text: String) -> String:
	var before:= RegEx.create_from_string(" (?=[0-9０-９/／＋−+\\-%％])")
	var after:= RegEx.create_from_string("(?<=[0-9０-９/／]) ")
	return after.sub(before.sub(text, " ", true), " ", true)








const BODY_FONTS:= {
	"notosansjp": { "name": "Noto Sans JP", "author": "Adobe、Google", "file": "res://fonts/notosansjp/NotoSansJP-wght.ttf", "weight": 500, "top": -1, "bottom": -2 },
}

const TITLE_FONTS:= {
	"shipporimincho": { "name": "しっぽり明朝", "author": "FONTDASU", "file": "res://fonts/shipporimincho/ShipporiMincho-Bold.ttf", "weight": 0 },
	"zenantique": { "name": "Zen Antique", "author": "Yoshimichi Ohira", "file": "res://fonts/zenantique/ZenAntique-Regular.ttf", "weight": 0 },
	"kaiseitokumin": { "name": "解星 特ミン", "author": "Font-Kai", "file": "res://fonts/kaiseitokumin/KaiseiTokumin-Bold.ttf", "weight": 0 },
}
const TITLE_DEFAULT:= "shipporimincho"

const EN_TITLE_FONT:= { "id": "cinzel", "name": "Cinzel", "author": "Natanael Gama", "file": "res://fonts/cinzel/Cinzel-wght.ttf", "weight": 700 }
const SYMBOL_FONT:= "res://fonts/notosanssymbols2/NotoSansSymbols2-Regular.ttf"
const SYMBOL_FONT_INFO:= { "name": "Noto Sans Symbols 2", "author": "Google" }
# 韓国語のための字（ハングルだけを抜き出した Noto Sans KR）。本文の字にない字をこれで出す。
const HANGUL_FONT:= "res://fonts/notosanskr/NotoSansKR-Hangul.ttf"
const HANGUL_FONT_INFO:= { "name": "Noto Sans KR", "author": "Adobe、Google" }
# 中国語（簡体字）のための字（よく使う字だけを抜き出した Noto Sans SC）。中国語ではこれを本文の字の先頭にする。
const HAN_SC_FONT:= "res://fonts/notosanssc/NotoSansSC-Subset.ttf"
const HAN_SC_FONT_INFO:= { "name": "Noto Sans SC", "author": "Adobe、Google" }
# ブラウザ版では韓国語・中国語の字を後から読み込む（LangPack）。それまでは言葉の名前の字だけを持つ小さな字を使う。
const HANGUL_NAMES_FONT:= "res://fonts/langnames/NotoSansKR-Names.ttf"
const HAN_SC_NAMES_FONT:= "res://fonts/langnames/NotoSansSC-Names.ttf"


static func _hangul_file() -> Font:
	return load(HANGUL_FONT) if ResourceLoader.exists(HANGUL_FONT) else load(HANGUL_NAMES_FONT)


static func _han_sc_file() -> Font:
	return load(HAN_SC_FONT) if ResourceLoader.exists(HAN_SC_FONT) else load(HAN_SC_NAMES_FONT)


# 韓国語・中国語の字を読み込んだあとに呼ぶ。作ってある字の後ろ盾を、本物の字に差し替える。
static func lang_fonts_loaded() -> void:
	var key:= "body_" + body_choice
	if not _font_cache.has(key):
		return
	var main: FontVariation = _font_cache[key]
	var second: FontVariation = _font_cache[key + "_second"]
	var hangul: FontVariation = _font_cache[key + "_hangul"]
	# 差し替える前の字は捨てずに持っておく（描きかけの文字がまだ指していることがある）。
	for font in [main.base_font, second.base_font, hangul.base_font]:
		if font != null and not _retired_fonts.has(font):
			_retired_fonts.append(font)
	hangul.base_font = _hangul_file()
	var body_file: Font = load(BODY_FONTS[body_choice]["file"])
	main.base_font = _han_sc_file() if L.lang == "zh" else body_file
	second.base_font = body_file if L.lang == "zh" else _han_sc_file()
	# 字の高さ合わせは、差し替えが落ち着いた次の場面で行う。
	_match_fallback_metrics.call_deferred(main, second)
	_match_fallback_metrics.call_deferred(main, hangul)


static var _retired_fonts: Array = []

const TITLE_GROUP:= "title_font"

static var body_choice:= "notosansjp"
static var title_choice:= TITLE_DEFAULT
static var _font_cache:= {}


static func _load_font(info: Dictionary, fallback: Font) -> Font:
	var file: Font = load(info["file"])
	var font:= FontVariation.new()
	font.base_font = file
	if info["weight"] > 0:
		font.variation_opentype = { TextServerManager.get_primary_interface().name_to_tag("wght"): info["weight"] }
	font.spacing_top = info.get("top", 0)
	font.spacing_bottom = info.get("bottom", 0)

	if fallback != null:
		font.fallbacks = [fallback]
	return font



static func body_font() -> Font:
	var key:= "body_" + body_choice
	if not _font_cache.has(key):

		var symbols:= FontVariation.new()
		symbols.base_font = load(SYMBOL_FONT)

		symbols.spacing_top = BODY_FONTS[body_choice].get("top", 0)
		symbols.spacing_bottom = BODY_FONTS[body_choice].get("bottom", 0)
		var hangul:= FontVariation.new()
		hangul.base_font = _hangul_file()
		hangul.spacing_top = symbols.spacing_top
		hangul.spacing_bottom = symbols.spacing_bottom
		hangul.fallbacks = [symbols]
		var han:= FontVariation.new()
		han.base_font = _han_sc_file()
		han.variation_opentype = { TextServerManager.get_primary_interface().name_to_tag("wght"): BODY_FONTS[body_choice]["weight"] }
		han.spacing_top = symbols.spacing_top
		han.spacing_bottom = symbols.spacing_bottom
		han.fallbacks = [hangul]
		_font_cache[key] = _load_font(BODY_FONTS[body_choice], han)
		_font_cache[key + "_second"] = han
		_font_cache[key + "_hangul"] = hangul
		_match_fallback_metrics(_font_cache[key], han)
		_match_fallback_metrics(_font_cache[key], hangul)
		_match_fallback_metrics(_font_cache[key], symbols)
		apply_lang_font()
	return _font_cache[key]



# 中国語では簡体字の字を先に、日本語の字をそのあとに使う（同じ漢字でも字の形が中国語のものになる）。
static func apply_lang_font() -> void:
	var key:= "body_" + body_choice
	if not _font_cache.has(key):
		return
	var main: FontVariation = _font_cache[key]
	var second: FontVariation = _font_cache[key + "_second"]
	var body_file: Font = load(BODY_FONTS[body_choice]["file"])
	var sc_file: Font = _han_sc_file()
	var want_main: Font = sc_file if L.lang == "zh" else body_file
	if main.base_font == want_main:
		return
	main.base_font = want_main
	second.base_font = body_file if L.lang == "zh" else sc_file
	_match_fallback_metrics(main, second)






static func _match_fallback_metrics(main: Font, fallback: Font) -> void:
	var server:= TextServerManager.get_primary_interface()
	var main_rids: Array = main.get_rids()
	var fallback_rids: Array = fallback.get_rids()
	if main_rids.is_empty() or fallback_rids.is_empty():
		return
	for size in range(6, 129):
		server.font_set_ascent(fallback_rids[0], size, server.font_get_ascent(main_rids[0], size))
		server.font_set_descent(fallback_rids[0], size, server.font_get_descent(main_rids[0], size))




static func title_font(id: String = "") -> Font:
	# 題字の字はどれもハングルや簡体字を持たないので、韓国語と中国語では本文の字を太くして使う。
	if id == "" and (L.lang == "ko" or L.lang == "zh"):
		var ko_key:= "title_%s_%s" % [L.lang, body_choice]
		if not _font_cache.has(ko_key):
			var bold:= FontVariation.new()
			bold.base_font = body_font()
			bold.variation_embolden = 0.6
			_font_cache[ko_key] = bold
		return _font_cache[ko_key]

	if (id == "" and L.lang == "en") or id == EN_TITLE_FONT["id"]:
		var en_key:= "title_en_%s" % body_choice
		if not _font_cache.has(en_key):
			_font_cache[en_key] = _load_font(EN_TITLE_FONT, body_font())
		return _font_cache[en_key]
	if id == "" or not TITLE_FONTS.has(id):
		id = title_choice
	var key:= "title_%s_%s" % [id, body_choice]
	if not _font_cache.has(key):
		_font_cache[key] = _load_font(TITLE_FONTS[id], body_font())
	return _font_cache[key]



static func make_title(text: String, font_size: int) -> Label:
	var label:= make_label(text, font_size)
	use_title_font(label)
	return label



static func use_title_font(control: Control) -> void:
	control.add_theme_font_override("font", title_font())
	control.add_to_group(TITLE_GROUP)



static func set_title_choice(id: String, tree: SceneTree = null) -> void:
	if not TITLE_FONTS.has(id):
		return
	title_choice = id
	Settings.title_font = id
	refresh_title_fonts(tree)



static func refresh_title_fonts(tree: SceneTree = null) -> void:
	if tree == null:
		tree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	for node in tree.get_nodes_in_group(TITLE_GROUP):
		if node is Control:
			node.add_theme_font_override("font", title_font())




static func font_credit() -> String:
	var titles: PackedStringArray = []
	for id in TITLE_FONTS:
		titles.append(_credit_item(id, TITLE_FONTS[id]))
	titles.append(_credit_item(EN_TITLE_FONT["id"], EN_TITLE_FONT))
	# 作者が同じ字はまとめて「Noto Sans JP、Noto Sans KR、Noto Sans SC（Adobe、Google）」のように短く書く
	var body: Dictionary = BODY_FONTS[body_choice]
	var same: PackedStringArray = [body["name"]]
	for info in [HANGUL_FONT_INFO, HAN_SC_FONT_INFO]:
		if info["author"] == body["author"]:
			same.append(info["name"])
	var symbols:= _credit_item("", SYMBOL_FONT_INFO)
	for info in [HANGUL_FONT_INFO, HAN_SC_FONT_INFO]:
		if info["author"] != body["author"]:
			symbols += L.t("ui.credit.sep") + _credit_item("", info)
	return L.t("ui.credit.text", { "body": _credit_item("", { "name": L.t("ui.credit.sep").join(same), "author": body["author"] }), "symbols": symbols,
		"titles": L.t("ui.credit.sep").join(titles) })



static func _credit_item(id: String, info: Dictionary) -> String:
	var font_name: String = info["name"]
	if id != "" and L.has("font." + id):
		font_name = L.t("font." + id)

	return L.t("ui.credit.item", { "name": font_name, "author": str(info["author"]).replace("、", L.t("ui.credit.sep")) })






const GAME_VERSION:= 15

const GAME_VERSION_LABEL:= "13"



# GitHub のページ（作者とテスターが使う、いちばん新しいブラウザ版）で動いているか。そこではベータ版として「B2.6」と出す
static var _beta_site:= -1


static func on_beta_site() -> bool:
	if _beta_site < 0:
		_beta_site = 0
		if OS.has_feature("web"):
			var host = JavaScriptBridge.eval("window.location.hostname", true)
			_beta_site = 1 if host is String and String(host).ends_with(".github.io") else 0
	return _beta_site == 1


# 画面に出す版の名前。中の版（Transfer.game_version）は T のまま（B にすると、順位や出場の決まりまで変わるため）
static func version_name() -> String:
	var value:= String(ProjectSettings.get_setting("application/config/version", ""))
	if value == "":
		return GAME_VERSION_LABEL
	return "B" + value.substr(1) if value.begins_with("T") and on_beta_site() else value



static func numbered_version() -> bool:
	var value:= version_name()
	return value != "" and value.substr(0, 1).is_valid_int()



static func version_short() -> String:
	if not numbered_version():
		return version_name()
	return "v" + version_name()



static func version_title() -> String:
	return L.t("ui.title.version", { "version": version_name() }) + build_stamp()


# 書き出した日時（tools/build_web.sh が build_stamp.txt に書く）。どの書き出しが動いているか確かめるため
static func build_stamp() -> String:
	var file:= FileAccess.open("res://build_stamp.txt", FileAccess.READ)
	if file == null:
		return ""
	var stamp:= file.get_as_text().strip_edges()
	return "（%s）" % stamp if stamp != "" else ""




const TOOLTIP_MAX_RATIO:= 0.4

const BRIEF_GROUP:= &"brief_tooltips"



const TIP_WAIT:= 0
const TIP_NOW:= 1
const TIP_RIGHT_ONLY:= 2
const TIP_MODE_KEYS:= ["ui.options.tip_mode.wait", "ui.options.tip_mode.now", "ui.options.tip_mode.right"]

const TIP_DELAY:= 0.6
# この印のある部品は、設定にかかわらずカーソルを合わせてすぐ説明を出す
const TIP_INSTANT:= &"tip_instant"
# 下線のある言葉の印（Glossary.underline が付ける）。これだけが、乗せた瞬間に説明を出す
const TIP_UNDERLINED:= &"tip_underlined"


static func tip_underlined(control: Variant) -> bool:
	if not (control is Control) or not is_instance_valid(control):
		return false
	# 文の中の用語に下線がある物は、その用語の上でだけ説明を返す
	return control.has_meta(TIP_UNDERLINED) or (control is RichTextLabel and control.tooltip_text == "")

static var tips_hushed:= false
# 固定した説明が開いている間は true。ほかの説明は出さない（scripts/tip_stack.gd）
static var tips_locked:= false

static var last_mouse_motion:= 0

static var shift_down:= false

static var mouse_at:= Vector2(-10000, -10000)



const CUSTOM_TIP_GROUP:= &"custom_tooltips"


static func custom_tip_open(tree: SceneTree) -> bool:
	if tree == null:
		return false
	for node in tree.get_nodes_in_group(CUSTOM_TIP_GROUP):
		if node is CanvasItem and (node as CanvasItem).is_visible_in_tree():
			return true
	return false



# 説明を持つ物の上に入った時刻。物の上にいる間は動かしても進み、別の物へ移ると数え直す（hotkeys.gd が書く）
static var hover_source: Control = null
static var hover_since:= 0


static func set_hover(source: Control) -> void:
	if not is_instance_valid(hover_source):
		hover_source = null
	if source != hover_source:
		hover_source = source
		hover_since = Time.get_ticks_msec()


# 説明が出るまでの進み（0〜1）。説明を持つ物が分からない時は、カーソルが止まっている時間で数える
static func hover_part() -> float:
	var since: int = hover_since if is_instance_valid(hover_source) else last_mouse_motion
	return clampf((Time.get_ticks_msec() - since) / (TIP_DELAY * 1000.0), 0.0, 1.0)


# 説明を出してよいか。target を渡した時、まだその物で数え始めていなければ、止まっている時間で見る
static func cursor_rested(target: Variant = null) -> bool:
	if target != null and target != hover_source:
		return Time.get_ticks_msec() - last_mouse_motion >= int(TIP_DELAY * 1000.0)
	return hover_part() >= 1.0



static func tip_is_name_only(control: Control) -> bool:
	if not (control is BaseButton):
		return false
	return not (control is Button) or (control as Button).text.strip_edges() == ""




# 先頭にこの印がある説明は、カーソルでも本文を全部出す（用語・右クリックの案内だけ外す）
const FULL_TIP:= "\u2060"


static func brief_text(text: String) -> String:
	if text.begins_with(FULL_TIP):
		var whole: PackedStringArray = []
		for line in text.trim_prefix(FULL_TIP).split("\n"):
			if line.begins_with(L.t("ui.brief.terms_head")):
				break
			if line.strip_edges() == "" or line.begins_with(L.t("ui.brief.right_click_head")):
				continue
			whole.append(line)
		return "\n".join(whole)
	var kept: PackedStringArray = []
	for line in text.split("\n" \
		):
		if line.begins_with(L.t("ui.brief.terms_head")):
			break
		if line.strip_edges() == "" or line.begins_with(L.t("ui.brief.right_click_head")):
			continue
		if kept.size() == 1:
			var end:= line.find(L.t("ui.brief.sentence_end"))
			line = line.substr(0, end + 1) if end >= 0 else line
		kept.append(line)
		if kept.size() >= 2:
			break
	return "\n" \
		.join(kept)


# デメリットの文は、「悪い点:」と書かずに色で示す。文を見えない印で挟んでおき、出すときに朱色にする
const BAD_OPEN:= "\u2062"
const BAD_CLOSE:= "\u2063"
const BAD_COLOR:= Color(1.0, 0.48, 0.4)
# 紙の色の上（濃い字の画面）で使う色
const BAD_COLOR_DARK:= Color(0.66, 0.13, 0.08)


static func bad(text: String) -> String:
	return BAD_OPEN + text + BAD_CLOSE


# 印を取る（色を付けられない、カーソルを合わせたときの説明に使う）
static func strip_bad(text: String) -> String:
	return text.replace(BAD_OPEN, "").replace(BAD_CLOSE, "")


# 印を色のタグに替える（bbcode の文に使う）
static func tint_bad(text: String, color: Color = BAD_COLOR) -> String:
	if not text.contains(BAD_OPEN):
		return text.replace(BAD_CLOSE, "")
	var opened: int = text.count(BAD_OPEN) - text.count(BAD_CLOSE)
	return text.replace(BAD_OPEN, "[color=#%s]" % color.to_html(false)).replace(BAD_CLOSE, "[/color]") + "[/color]".repeat(maxi(opened, 0))


static func show_bad(node: Control) -> void:
	if node is RichTextLabel:
		var rich:= node as RichTextLabel
		if rich.bbcode_enabled and rich.text.contains(BAD_OPEN):
			rich.text = tint_bad(rich.text, _bad_on(rich.get_theme_color("default_color")))
	elif node is Label and (node as Label).text.contains(BAD_OPEN):
		watch_bad(node)


static func _bad_on(ink: Color) -> Color:
	return BAD_COLOR if ink.get_luminance() >= 0.45 else BAD_COLOR_DARK


# ふつうの文字（Label）は一部だけ色を変えられないので、同じ字の RichTextLabel を重ねて見せる
static func watch_bad(label: Label) -> void:
	if label.has_meta("bad_watch"):
		return
	label.set_meta("bad_watch", true)
	label.draw.connect(func(): _sync_bad.call_deferred(label.get_instance_id()))
	_sync_bad(label.get_instance_id())


static func _sync_bad(id: int) -> void:
	var label:= instance_from_id(id) as Label
	if label == null or not is_instance_valid(label):
		return
	var over:= label.get_node_or_null("BadTint") as RichTextLabel
	# 「…」で切れている文は、重ねるとずれるので、そのまま出す
	var cut: bool = label.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING and label.get_visible_line_count() < label.get_line_count()
	if not label.text.contains(BAD_OPEN) or cut:
		if over != null:
			over.queue_free()
			label.self_modulate.a = 1.0
		return
	if over == null:
		over = RichTextLabel.new()
		over.name = "BadTint"
		over.bbcode_enabled = true
		over.scroll_active = false
		over.mouse_filter = Control.MOUSE_FILTER_IGNORE
		over.set_meta(SMALL_OK, "下の Label と同じ大きさ")
		over.set_anchors_preset(Control.PRESET_FULL_RECT)
		label.add_child(over)
	var ink: Color = label.get_theme_color("font_color")
	var key:= [label.text, ink, label.get_theme_font_size("font_size"), label.autowrap_mode]
	if over.get_meta("key", []) == key:
		return
	over.set_meta("key", key)
	over.autowrap_mode = label.autowrap_mode
	over.horizontal_alignment = label.horizontal_alignment
	over.vertical_alignment = label.vertical_alignment
	over.add_theme_font_override("normal_font", label.get_theme_font("font"))
	over.add_theme_font_size_override("normal_font_size", key[2])
	over.add_theme_color_override("default_color", ink)
	over.add_theme_constant_override("line_separation", label.get_theme_constant("line_spacing"))
	over.text = tint_bad(label.text.replace("[", "[lb]"), _bad_on(ink))
	label.self_modulate.a = 0.0


static func fit_tooltip(node: Node) -> void:
	if not (node is Label) or (node as Label).theme_type_variation != &"TooltipLabel":
		return
	var label:= node as Label

	if not Settings.card_detail and label.text != "" and label.is_inside_tree() and label.get_tree().get_first_node_in_group(BRIEF_GROUP) != null:
		label.text = brief_text(label.text)

	else:
		label.text = Merc.with_fall_table(label.text)

	if not label.has_meta("flavor_lines"):
		var parts:= split_flavor(label.text)
		label.set_meta("flavor_lines", parts[1])
		if not (parts[1] as PackedStringArray).is_empty():
			label.text = parts[0]
	var limit:= 1280.0 * TOOLTIP_MAX_RATIO
	if label.is_inside_tree():
		limit = label.get_tree().root.get_visible_rect().size.x * TOOLTIP_MAX_RATIO
	var font:= label.get_theme_font("font")
	var font_size:= label.get_theme_font_size("font_size")
	var widest:= 0.0
	for one in label.text.split("\n"):
		widest = maxf(widest, font.get_string_size(one, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	if widest > limit:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = limit
	_tooltip_flavor(label, minf(widest, limit), limit)
	show_bad(label)




static func _tooltip_flavor(label: Label, main_width: float, limit: float) -> void:
	var lines: PackedStringArray = label.get_meta("flavor_lines", PackedStringArray())
	if lines.is_empty():
		return
	var font:= label.get_theme_font("font")
	var font_size:= label.get_theme_font_size("font_size")
	var flavor_size:= maxi(font_size - 1, FONT_MIN)
	var flavor_text:= "\n".join(lines)
	var flavor_widest:= 0.0
	for one in lines:
		flavor_widest = maxf(flavor_widest, font.get_string_size(one, HORIZONTAL_ALIGNMENT_LEFT, -1, flavor_size).x)
	var width:= minf(maxf(main_width, flavor_widest + 6), limit)
	var spacing:= label.get_theme_constant("line_spacing")
	var main_height:= 0.0
	if label.text != "":
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		main_height = _text_height(label.text, font, font_size, width, spacing)
	var flavor_height:= _text_height(flavor_text, italic_font(font), flavor_size, width, spacing) + 2
	var gap:= FLAVOR_GAP if label.text != "" else 0.0
	label.custom_minimum_size = Vector2(width, main_height + gap + flavor_height)
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var old:= label.get_node_or_null("TooltipFlavor")
	if old != null:
		label.remove_child(old)
		old.queue_free()
	var box:= Control.new()
	box.name = "TooltipFlavor"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.position = Vector2(0, main_height)
	box.size = Vector2(width, gap + flavor_height)
	label.add_child(box)
	if gap > 0.0:
		var rule:= ColorRect.new()
		rule.name = "FlavorRule"
		rule.color = FLAVOR_RULE_COLOR
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rule.position = Vector2(0, gap * 0.5 - 1)
		rule.size = Vector2(width, 1)
		box.add_child(rule)
	var note:= Label.new()
	note.name = "FlavorText"
	note.text = flavor_text
	note.theme_type_variation = &"FlavorTooltipLabel"
	style_flavor(note)
	note.add_theme_font_size_override("font_size", flavor_size)
	note.add_theme_constant_override("line_spacing", spacing)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.position = Vector2(0, gap)
	note.size = Vector2(width, flavor_height)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(note)



static func _text_height(text: String, font: Font, font_size: int, width: float, spacing: int) -> float:
	var total:= 0.0
	var count:= 0
	for one in text.split("\n"):
		var paragraph:= TextParagraph.new()
		paragraph.add_string(one if one != "" else " ", font, font_size)
		paragraph.width = width
		paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		for n in paragraph.get_line_count():
			total += paragraph.get_line_size(n).y
			count += 1
	return total + spacing * maxi(count - 1, 0)






const ADVANCE_KEYS:= [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]


static func is_advance_press(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var button:= event as InputEventMouseButton
		return button.pressed and button.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]
	if event is InputEventKey:
		var key:= event as InputEventKey
		return key.pressed and not key.echo and key.keycode in ADVANCE_KEYS
	return false





const FLAVOR_COLOR:= Color(0.93, 0.87, 0.72)

const FLAVOR_EMBOLDEN:= 0.45
const FLAVOR_RULE_COLOR:= Color(0.5, 0.47, 0.4, 0.85)
const FLAVOR_GAP:= 12.0

const ITALIC_SLANT:= 0.2
static var _italic_cache:= {}



static func is_flavor_line(line: String) -> bool:
	var one:= line.strip_edges()
	if one.length() > 2 and one.begins_with("「") and one.ends_with("」"):
		return true

	return L.spaced() and one.length() > 2 and one.begins_with("\"") and one.ends_with("\"")



static func is_flavor_note(line: String) -> bool:
	var one:= line.strip_edges()
	return (one.begins_with("（") and one.ends_with("読める）")) or (L.lang == "en" and one.begins_with("(readable")) \
		or (L.lang == "ko" and one.begins_with("(") and one.ends_with("읽을 수 있다)")) \
		or (L.lang == "zh" and one.begins_with("（") and one.ends_with("可读）"))



static func all_flavor(text: String) -> bool:
	var any:= false
	for line in text.split("\n"):
		if line.strip_edges() == "":
			continue
		if not (is_flavor_line(line) or is_flavor_note(line)):
			return false
		any = any or is_flavor_line(line)
	return any



static func split_flavor(text: String) -> Array:
	var main: PackedStringArray = []
	var flavor: PackedStringArray = []
	for line in text.split("\n"):
		if is_flavor_line(line) or (not flavor.is_empty() and is_flavor_note(line)):
			flavor.append(line.strip_edges())
		else:
			main.append(line)
	if flavor.is_empty():
		return [text, flavor]
	while not main.is_empty() and main[main.size() - 1].strip_edges() == "":
		main.remove_at(main.size() - 1)
	return ["\n".join(main), flavor]



static func italic_font(base: Font = null) -> Font:
	var font: Font = base if base != null else body_font()
	if _italic_cache.has(font):
		return _italic_cache[font]
	var slanted:= FontVariation.new()
	slanted.base_font = font
	slanted.variation_transform = Transform2D(Vector2(1, ITALIC_SLANT), Vector2(0, 1), Vector2.ZERO)
	slanted.variation_embolden = FLAVOR_EMBOLDEN
	_italic_cache[font] = slanted
	return slanted



static func style_flavor(label: Label, font_size: int = -1) -> void:
	label.add_theme_font_override("font", italic_font())
	label.add_theme_color_override("font_color", FLAVOR_COLOR)
	if font_size > 0:
		label.add_theme_font_size_override("font_size", fs(font_size))



static func make_flavor_box(lines: PackedStringArray, font_size: int = 15, width: float = 0.0, with_rule: bool = true) -> VBoxContainer:
	if lines.is_empty():
		return null
	var box:= VBoxContainer.new()
	box.name = "FlavorBox"
	box.add_theme_constant_override("separation", 6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if width > 0.0:
		box.custom_minimum_size.x = width
	if with_rule:
		var rule:= ColorRect.new()
		rule.name = "FlavorRule"
		rule.color = FLAVOR_RULE_COLOR
		rule.custom_minimum_size = Vector2(0, 1)
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(rule)
	var note:= make_label("\n".join(lines), font_size)
	note.name = "FlavorText"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if width > 0.0:
		note.custom_minimum_size.x = width
	style_flavor(note)
	box.add_child(note)
	return box


static func make_theme() -> Theme:
	var theme:= Theme.new()
	theme.default_font = body_font()
	theme.default_font_size = fs(20)


	var tip:= StyleBoxFlat.new()
	tip.bg_color = Color(0.05, 0.055, 0.08, 1.0)
	tip.border_color = Color(0.85, 0.72, 0.35)
	tip.set_border_width_all(2)
	tip.set_corner_radius_all(6)
	tip.content_margin_left = 12
	tip.content_margin_right = 12
	tip.content_margin_top = 8
	tip.content_margin_bottom = 8
	tip.shadow_color = Color(0, 0, 0, 0.6)
	tip.shadow_size = 8
	theme.set_stylebox("panel", "TooltipPanel", tip)
	theme.set_font_size("font_size", "TooltipLabel", fs(16))
	theme.set_color("font_color", "TooltipLabel", Color(0.96, 0.96, 0.92))
	theme.set_constant("line_spacing", "TooltipLabel", 3)
	_see_through_styles(theme)

	for tab_type in ["TabContainer", "TabBar"]:
		for style_name in ["tab_selected", "tab_unselected", "tab_hovered", "tab_disabled"]:
			var tab_style: StyleBox = theme.get_stylebox(style_name, tab_type) if theme.has_stylebox(style_name, tab_type) else ThemeDB.get_default_theme().get_stylebox(style_name, tab_type)
			if tab_style == null:
				continue
			var tab_copy:= tab_style.duplicate() as StyleBox
			tab_copy.content_margin_top = 14
			tab_copy.content_margin_bottom = 14
			tab_copy.content_margin_left = 18
			tab_copy.content_margin_right = 18
			theme.set_stylebox(style_name, tab_type, tab_copy)

	for type in ["Label", "RichTextLabel"]:
		theme.set_color("font_shadow_color", type, TEXT_SHADOW)
		theme.set_constant("shadow_offset_x", type, 1)
		theme.set_constant("shadow_offset_y", type, 1)
	return theme




static func text_band(alpha: float = 0.5) -> StyleBoxFlat:
	var band:= StyleBoxFlat.new()
	band.bg_color = Color(0.02, 0.02, 0.04, alpha)
	band.set_corner_radius_all(6)
	band.content_margin_left = 8
	band.content_margin_right = 8
	band.content_margin_top = 2
	band.content_margin_bottom = 2
	return band




static func _see_through_styles(theme: Theme) -> void:
	var base:= ThemeDB.get_default_theme()
	var types:= { "Button": BUTTON_ALPHA, "OptionButton": BUTTON_ALPHA, "MenuButton": BUTTON_ALPHA,
		"Panel": PANEL_ALPHA, "PanelContainer": PANEL_ALPHA, "ProgressBar": PANEL_ALPHA,
		"TabContainer": 0.9, "TabBar": BUTTON_ALPHA, "ItemList": PANEL_ALPHA, "LineEdit": BUTTON_ALPHA }
	for type in types:
		for style_name in base.get_stylebox_list(type):
			var style:= base.get_stylebox(style_name, type) as StyleBoxFlat
			if style == null or style.bg_color.a <= 0.0 or style.bg_color.a >= 1.0 or not style.draw_center:
				continue
			var copy:= style.duplicate() as StyleBoxFlat
			var seen:= BACKGROUND_COLOR.lerp(Color(style.bg_color, 1.0), style.bg_color.a)
			copy.bg_color = Color(seen, maxf(types[type], style.bg_color.a))
			theme.set_stylebox(style_name, type, copy)




static func make_background(scenery: String = "") -> ColorRect:
	var background:= ColorRect.new()
	background.name = "Background"
	background.color = BACKGROUND_COLOR
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	if scenery != "":
		Scenery.dress(background, scenery)
	return background



static func make_button(text: String, hover_sound: AudioStreamPlayer) -> Button:
	var button:= Button.new()
	button.text = text
	button.mouse_entered.connect(hover_sound.play)
	return button


static func make_hover_sound() -> AudioStreamPlayer:
	var sound:= AudioStreamPlayer.new()
	sound.stream = load("res://sounds/hover.wav")
	sound.max_polyphony = 4
	sound.bus = Settings.SFX_BUS
	return sound




const ROW_HEAD_COLOR:= Color(1.0, 0.85, 0.48)
const ROW_SUB_COLOR:= Color(0.8, 0.84, 0.92)








static func icon_rows(rows: Array, width: float = 0.0, font_size: int = 15, icon_size: int = 26) -> VBoxContainer:
	var box:= VBoxContainer.new()
	box.name = "IconRows"
	box.add_theme_constant_override("separation", 6)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if width > 0.0:
		box.custom_minimum_size.x = width
	var first:= true
	for row in rows:
		if row.has("section"):
			var head:= make_label(String(row["section"]), font_size + 1)
			head.name = "RowSection"
			head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			head.add_theme_color_override("font_color", ROW_HEAD_COLOR)
			if width > 0.0:
				head.custom_minimum_size.x = width
			if not first:
				var gap:= Control.new()
				gap.custom_minimum_size.y = 2
				gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
				box.add_child(gap)
			box.add_child(head)
			first = false
			continue
		box.add_child(icon_row(row, width, font_size, icon_size))
		first = false
	return box



static func icon_row(row: Dictionary, width: float = 0.0, font_size: int = 15, icon_size: int = 26) -> HBoxContainer:
	var line:= HBoxContainer.new()
	line.name = "IconRow"
	line.add_theme_constant_override("separation", 8)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.mouse_filter = Control.MOUSE_FILTER_PASS
	var title: String = String(row.get("name", ""))
	var text: String = String(row.get("text", ""))
	var tip: String = String(row.get("tip", ""))
	if tip == "":
		tip = title if text == "" else ("%s\n%s" % [title, text] if title != "" else text)
	line.tooltip_text = tip
	var icon = row.get("icon", "")
	var mark: Control = null
	if icon is Control:
		mark = icon
	elif String(icon) != "":
		mark = Icons.chip(String(icon), title if title != "" else text, tip if tip != title else "", icon_size,
			String(row.get("shape", Icons.PLAIN)), row.get("shape_color", Color.WHITE))
	else:
		mark = Control.new()
	mark.custom_minimum_size = Vector2(maxf(mark.custom_minimum_size.x, px(icon_size)), maxf(mark.custom_minimum_size.y, px(icon_size)))
	mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	if mark.mouse_filter == Control.MOUSE_FILTER_STOP:
		mark.mouse_filter = Control.MOUSE_FILTER_PASS
	line.add_child(mark)
	var words:= VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var text_width: float = width - px(icon_size) - 8.0 if width > 0.0 else 0.0
	var value: String = String(row.get("value", ""))
	if value != "":
		text_width -= 90.0
	line.add_child(words)
	if title != "":
		var name_label:= make_label(title, font_size + 1)
		name_label.name = "RowName"
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_label.add_theme_color_override("font_color", row.get("color", Color.WHITE))
		if text_width > 0.0:
			name_label.custom_minimum_size.x = text_width
		words.add_child(name_label)
	if text != "":
		var body: Control
		if row.get("linked", false):
			# 文の中の用語に下線を付け、乗せると説明が出る（説明の窓の中の行）
			var linked: RichTextLabel = load("res://scripts/detail_popup.gd").linked_text(glue(text), font_size - (1 if title != "" else 0))
			linked.add_theme_color_override("default_color", ROW_SUB_COLOR if title != "" else row.get("color", Color.WHITE))
			body = linked
			line.tooltip_text = ""
		elif Icons.has_gold(text) or text.contains(Icons.SKULL_MARK):
			var rich_text:= Icons.rich_label(glue(text), font_size - (1 if title != "" else 0), ROW_SUB_COLOR if title != "" else Color.WHITE, false)
			body = rich_text
		else:
			var plain:= make_label(glue(text), font_size - (1 if title != "" else 0))
			plain.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			plain.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			plain.add_theme_color_override("font_color", ROW_SUB_COLOR if title != "" else row.get("color", Color.WHITE))
			body = plain
		body.name = "RowText"
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.mouse_filter = Control.MOUSE_FILTER_PASS if row.get("linked", false) else Control.MOUSE_FILTER_IGNORE
		if text_width > 0.0:
			body.custom_minimum_size.x = text_width
		words.add_child(body)
	if value != "":
		var number:= make_label(value, font_size + 1)
		number.name = "RowValue"
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		number.custom_minimum_size.x = 86
		number.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		number.add_theme_color_override("font_color", row.get("value_color", Color.WHITE))
		line.add_child(number)
	return line



static func ui_icon(picture: String, icon_size: int = 26) -> TextureRect:
	var rect:= TextureRect.new()
	var path:= "res://images/ui/%s.png" % picture
	if ResourceLoader.exists(path):
		rect.texture = load(path)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(px(icon_size), px(icon_size))
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect







const MODAL_GROUP:= "auto_modal"



static func mark_modal(node: Node) -> Node:
	if node != null and is_instance_valid(node):
		node.add_to_group(MODAL_GROUP)
	return node



static func open_modal(host: Node) -> Node:
	if host == null or not is_instance_valid(host):
		return null
	for child in host.get_children():
		if child.is_in_group(MODAL_GROUP) and not child.is_queued_for_deletion() and (not child is CanvasItem or (child as CanvasItem).visible):
			return child
	return null



static func open_modal_count(host: Node) -> int:
	if host == null or not is_instance_valid(host):
		return 0
	return host.get_children().filter(func(child): return child.is_in_group(MODAL_GROUP) and not child.is_queued_for_deletion() \
		and (not child is CanvasItem or (child as CanvasItem).visible)).size()



static func waiting_modals(host: Node) -> int:
	return (host.get_meta("modal_queue", []) as Array).size() if host != null and is_instance_valid(host) else 0



static func when_free(host: Node, opener: Callable) -> void:
	var queue: Array = host.get_meta("modal_queue", [])
	if open_modal(host) == null and queue.is_empty():
		opener.call()
		raise_by_z(host)
		return
	queue.append(opener)
	host.set_meta("modal_queue", queue)
	_watch(host)



static func _watch(host: Node) -> void:
	var host_id:= host.get_instance_id()
	var blocker:= open_modal(host)
	if blocker == null:
		_pump_later(host_id)
		return
	if blocker.has_meta("modal_watched"):
		return
	blocker.set_meta("modal_watched", true)

	var blocker_id:= blocker.get_instance_id()
	var again:= func():
		var still:= instance_from_id(blocker_id)
		if still != null and still.has_meta("modal_watched"):
			still.remove_meta("modal_watched")
		_pump_later(host_id)
	blocker.tree_exited.connect(again, CONNECT_ONE_SHOT)
	if blocker is CanvasItem:
		(blocker as CanvasItem).visibility_changed.connect(func():
			var still:= instance_from_id(blocker_id) as CanvasItem
			if still != null and not still.visible and still.has_meta("modal_watched"):
				if still.tree_exited.is_connected(again):
					still.tree_exited.disconnect(again)
				again.call(), CONNECT_ONE_SHOT)


static func _pump_later(host_id: int) -> void:
	(func():
		var host:= instance_from_id(host_id) as Node
		if host != null:
			UI._pump(host)).call_deferred()



static func _pump(host: Node) -> void:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return
	var queue: Array = host.get_meta("modal_queue", [])
	while not queue.is_empty():
		if open_modal(host) != null:
			_watch(host)
			return
		var opener: Callable = queue.pop_front()
		host.set_meta("modal_queue", queue)
		if opener.is_valid():
			opener.call()
		raise_by_z(host)



static func raise_by_z(host: Node) -> void:
	if host == null or not is_instance_valid(host):
		return
	var popups: Array = host.get_children().filter(func(child): return child is CanvasItem and (child as CanvasItem).z_index > 0 and not child.is_queued_for_deletion())
	popups.sort_custom(func(a, b): return a.z_index < b.z_index or (a.z_index == b.z_index and a.get_index() < b.get_index()))
	for popup in popups:
		host.move_child(popup, -1)





static func wrap_wide_labels(root: Node) -> void:
	for node in root.find_children("*", "", true, false):
		if not (node is Label or node is RichTextLabel):
			continue
		var parent:= node.get_parent()
		if not (parent is VBoxContainer):
			continue
		var text: String = (node as RichTextLabel).get_parsed_text() if node is RichTextLabel else (node as Label).text
		if text.length() <= 12:
			continue
		if node is Label:
			var label:= node as Label
			if label.autowrap_mode != TextServer.AUTOWRAP_OFF or label.clip_text or label.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
				continue
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		else:
			var rich:= node as RichTextLabel
			if rich.autowrap_mode != TextServer.AUTOWRAP_OFF:
				continue
			rich.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		(node as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var above:= parent
		while above != null and above != root:
			if above.get_parent() is HBoxContainer:
				(above as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
				if (above as Control).custom_minimum_size.x < 160.0:
					(above as Control).custom_minimum_size.x = 160.0
				break
			above = above.get_parent()
