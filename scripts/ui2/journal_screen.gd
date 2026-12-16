extends "res://scripts/event.gd"
# 出来事の画面を「団長の日誌」の見開きで出す（管理者モードだけの見た目）。
# 文・選択肢・条件・効果・選んだあとの処理は event.gd のものをそのまま使い、見た目だけ差し替える。
# - 書き込み（選択肢）を1回押すと赤丸が付き、もう一度押すと決まる。
# - 選んだあとの結果は、同じ右ページの選択肢の下に書き足す。

const ART:= "res://images/ui2/event_lord/"
# 出来事ごとの挿絵（今は徴税吏の1枚だけ。ほかは枠と名前だけ）
const SKETCHES:= { "tax": "sketch_road_checkpoint.png" }
const PAPER_INK:= Color("#3a2a1e")
const PAPER_DIM:= Color("#7a6650")
const RED_INK:= Color("#b8423a")
const BLUE_TAG:= Color("#2f4f7a")
const KANJI:= ["〇", "一", "二", "三", "四", "五", "六", "七", "八", "九"]

var marked:= -1
var decided:= false
var rows_box: VBoxContainer
var page_scroll: ScrollContainer
var pick_layer: Control


func _build_ui() -> void:
	if is_scene():
		super()
		return
	theme = UI.make_theme()
	var back:= ColorRect.new()
	back.color = Color("#2a1a12")
	add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI2.full_picture(self, ART + "journal_book.png")

	# 上の帯（題と所持金）
	var bar:= Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(self, bar, 0, 0, 1280, 52)
	bar.draw.connect(func():
		var colors:= PackedColorArray([Color(0.05, 0.03, 0.02, 0.92), Color(0.05, 0.03, 0.02, 0.92), Color(0.05, 0.03, 0.02, 0.55), Color(0.05, 0.03, 0.02, 0.55)])
		bar.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(1280, 0), Vector2(1280, 52), Vector2(0, 52)]), colors))
	UI2.add(self, UI2.label(L.t("ui2.journal.title"), 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), 32, 6, 300, 40)
	gold_label = Icons.number("gold", L.t("event.ui.gold"), "", "", 22, 20, GOLD_COLOR)
	gold_label.alignment = BoxContainer.ALIGNMENT_END
	UI2.add(self, gold_label, 960, 8, 240, 36)
	if not Run.preview_event:
		var options_button:= OptionsMenu.make_open_button(hover_sound)
		options_button.pressed.connect(func(): OptionsMenu.open(self, hover_sound))
		UI2.add(self, options_button, 1280 - 8 - UI.PRESS_MIN, 4, UI.PRESS_MIN, UI.PRESS_MIN)
	# event.gd が使う、見せない部品
	party_row = HFlowContainer.new()
	party_row.visible = false
	add_child(party_row)

	_left_page()
	_right_page()


# ---------------------------------------------------------------- 左のページ

func _left_page() -> void:
	var day:= WorldMap.story_day() if not Run.map.is_empty() else 1
	var place:= WorldMap.place_text() if not Run.map.is_empty() else ""
	var head:= L.t("ui2.journal.day", { "n": day }) + (L.t("ui2.journal.place", { "place": place }) if place != "" else "")
	UI2.add(self, _ink(head, 14, PAPER_DIM, true), 112, 112, 470, 24)
	var frame:= Panel.new()
	frame.name = "Sketch"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", UI2.box_style(Color(1, 1, 1, 0.0), PAPER_INK, 2, 0, 0))
	UI2.add(self, frame, 112, 150, 470, 360)
	var id: String = context["id"]
	if SKETCHES.has(id):
		var sketch:= UI2.picture(ART + SKETCHES[id], TextureRect.STRETCH_KEEP_ASPECT_COVERED)
		frame.add_child(sketch)
		sketch.clip_contents = true
		UI2.place(sketch, 2, 2, 466, 356)
		frame.clip_contents = true
	else:
		var foes:= context.has("ambush") or context.has("foe")
		var art_path:= "" if foes else Events.picture_path(id)
		var faint:= _ink(Events.event_name(id), 30, Color(PAPER_DIM, 0.35 if art_path == "" else 0.8), true)
		faint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI2.add(frame, faint, 0, 14 if foes or art_path != "" else 0, 470, 48 if foes or art_path != "" else 360)
		# 出来事の挿絵（元の出来事の画面と同じ絵）を枠に入れる
		if art_path != "":
			var art:= UI2.picture(art_path, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
			art.name = "EventArt"
			UI2.add(frame, art, 8, 70, 454, 280)
		# 敵の顔ぶれ（待ち伏せ・一騎打ち）は、挿絵の枠の中に出す
		if foes:
			var view: Control = Icons.contract_view(context["ambush"], 76, true) if context.has("ambush") else Icons.enemy_tile(context["foe"], true, false, false, "", 120)
			# 収まらないときは、枠の中で縦に送って見る
			var scroll:= ScrollContainer.new()
			scroll.name = "FoeView"
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			UI2.add(frame, scroll, 6, 62, 458, 292)
			var holder:= CenterContainer.new()
			holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
			scroll.add_child(holder)
			view.custom_minimum_size.x = 440
			holder.add_child(view)
	var caption_key:= "ui2.journal.caption.%s" % id
	var caption:= L.t(caption_key)
	if caption != caption_key and caption != "":
		var caption_label:= _ink(caption, 15, PAPER_DIM, true)
		caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI2.add(self, caption_label, 112, 524, 470, 28)
	var page:= day * 2 + 8
	UI2.add(self, _ink(_kanji(page), 14, PAPER_DIM, true), 112, 648, 80, 24)
	var right_no:= _ink(_kanji(page + 1), 14, PAPER_DIM, true)
	right_no.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI2.add(self, right_no, 1080, 648, 80, 24)


static func _kanji(n: int) -> String:
	if n < 10:
		return KANJI[n]
	if n < 100:
		var tens:= n / 10
		var ones:= n % 10
		return ("" if tens == 1 else KANJI[tens]) + "十" + ("" if ones == 0 else KANJI[ones])
	return str(n)


func _ink(text: String, size: int, color: Color = PAPER_INK, mincho: bool = false) -> Label:
	var label:= UI2.label(text, size, color, HORIZONTAL_ALIGNMENT_LEFT, mincho)
	label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	return label


# ---------------------------------------------------------------- 右のページ

func _right_page() -> void:
	page_scroll = ScrollContainer.new()
	page_scroll.name = "RightPage"
	page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(self, page_scroll, 690, 108, 476, 496)
	var column:= VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 6)
	page_scroll.add_child(column)
	main_box = column

	var title:= _ink(Events.event_name(context["id"]), 34, PAPER_INK, true)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	title.custom_minimum_size.x = 420
	title.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(title)
	title_label = title
	column.add_child(_rule(470, PAPER_INK, 1.5))
	text_label = _ink(Events.text(context), 18, PAPER_INK, true)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	text_label.add_theme_constant_override("line_spacing", 6)
	# 右上のしおりに掛からない幅
	text_label.custom_minimum_size.x = 420
	text_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(text_label)

	var head:= Control.new()
	head.custom_minimum_size = Vector2(470, 26)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(head)
	UI2.add(head, _ink(L.t("ui2.journal.what"), 13, PAPER_DIM, true), 0, 6, 200, 20)
	var money:= _ink(L.t("ui2.journal.money"), 13, PAPER_DIM, true)
	money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI2.add(head, money, 330, 6, 140, 20)

	rows_box = VBoxContainer.new()
	rows_box.name = "Ledger"
	rows_box.add_theme_constant_override("separation", 0)
	column.add_child(rows_box)
	# event.gd が並べ替え・隠しに使う。中身は _fill_choices で作る
	choice_row = HFlowContainer.new()
	choice_row.visible = false
	add_child(choice_row)

	notice_label = _ink("", 14, RED_INK, true)
	notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice_label.custom_minimum_size.x = 460
	notice_label.hide()
	column.add_child(notice_label)

	result_label = _ink("", 17, PAPER_INK, true)
	result_label.name = "ResultLines"
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_label.custom_minimum_size.x = 460
	result_label.add_theme_constant_override("line_spacing", 4)
	result_label.hide()
	column.add_child(result_label)

	gained_row = HFlowContainer.new()
	gained_row.name = "GainedFittings"
	gained_row.add_theme_constant_override("h_separation", 12)
	gained_row.hide()
	column.add_child(gained_row)

	continue_button = UI2.button(L.t("event.ui.back_to_camp") if Run.preview_event else L.t("event.ui.to_battle"), "red", 18)
	continue_button.name = "ContinueButton"
	continue_button.custom_minimum_size = Vector2(240, 48)
	continue_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	continue_button.pressed.connect(_leave)
	continue_button.hide()
	column.add_child(continue_button)

	var hint:= _ink(L.t("ui2.journal.hint"), 12, PAPER_DIM, true)
	hint.name = "Hint"
	UI2.add(self, hint, 690, 612, 470, 20)

	_build_pick_layer()
	_fill_choices()


func _rule(width: float, color: Color, thick: float) -> Control:
	var line:= Control.new()
	line.custom_minimum_size = Vector2(width, 6)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.draw.connect(func(): line.draw_line(Vector2(0, 3), Vector2(width, 3), color, thick))
	return line


# 傭兵やカードを選ぶ欄は、帳面の上に重ねた小窓で出す
func _build_pick_layer() -> void:
	pick_layer = ColorRect.new()
	pick_layer.name = "PickLayer"
	(pick_layer as ColorRect).color = Color(0, 0, 0, 0.72)
	pick_layer.z_index = 20
	pick_layer.visible = false
	add_child(pick_layer)
	pick_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel:= UI2.gold_double(pick_layer, 60, 70, 1160, 620, Color(0.12, 0.09, 0.07, 0.97))
	pick_box = VBoxContainer.new()
	pick_box.name = "PickBox"
	pick_box.add_theme_constant_override("separation", 8)
	pick_box.hide()
	UI2.add(panel, pick_box, 20, 16, 1120, 588)
	pick_box.visibility_changed.connect(func(): pick_layer.visible = pick_box.visible)


# ---------------------------------------------------------------- 帳簿の書き込み（選択肢）

func _fill_choices() -> void:
	if rows_box == null:
		super()
		return
	for child in rows_box.get_children():
		rows_box.remove_child(child)
		child.queue_free()
	var choices: Array = Events.EVENTS[context["id"]]["choices"]
	var order:= shown_order()
	var number:= 1
	for i in order:
		rows_box.add_child(_ledger_row(choices[i], i, number))
		number += 1
	if order.all(func(i): return Events.blocked_reason(choices[i], context) != ""):
		var away:= UI2.button(L.t("event.leave"), "parchment", 16)
		away.name = "StuckLeave"
		away.custom_minimum_size = Vector2(240, 44)
		away.pressed.connect(walk_away)
		rows_box.add_child(away)


func _fit_choices() -> void:
	pass


func _fit_result() -> void:
	pass


func _ledger_row(choice: Dictionary, index: int, number: int) -> Control:
	var reason:= Events.blocked_reason(choice, context)
	var money:= _money(choice)
	var sub:= _sub_text(choice, money)
	if reason != "":
		sub = L.t("event.ui.blocked", { "why": reason })
	# 「出入り」の欄に入るのは、短いもの（金・割合・戦闘）だけ。長い書き込みは、左の説明の下に折り返して書く
	var short_other: bool = money["kind"] == "other" and _text_width(String(money["text"]), 13) <= 122.0 * 2.0 - 20.0
	var other:= String(money["text"]) if money["kind"] == "other" and not short_other else ""
	var right_text:= "" if other != "" else String(money["text"])
	var tag_text:= _needs_tag(choice)
	var tag_w:= minf(_text_width(tag_text, 12) + 22, 150) if tag_text != "" else 0.0
	var sub_w:= 312.0
	var sub_lines:= _lines_for(sub, 13, sub_w)
	var other_w:= 440.0
	var other_lines:= _lines_for(other, 13, other_w) if other != "" else 0
	var tag_y:= 38.0 + sub_lines * 20.0 + 2.0
	var other_y:= tag_y + (26.0 if tag_text != "" else 0.0)
	var height:= maxf(66.0, other_y + other_lines * 20.0 + 8.0)
	var row:= Control.new()
	row.name = "Entry%d" % index
	row.custom_minimum_size = Vector2(470, height)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lit:= index == marked
	row.draw.connect(func():
		row.draw_line(Vector2(0, height - 1), Vector2(470, height - 1), Color("#b8c4cc"), 1.5)
		row.draw_line(Vector2(342, 0), Vector2(342, minf(height, 66.0) if other != "" else height), Color(RED_INK, 0.45), 1.5)
		if lit:
			# 赤インクの手書き風の丸
			var points:= PackedVector2Array()
			var half:= height / 2.0
			for k in 49:
				var a:= -PI * 0.95 + TAU * 1.04 * k / 48.0
				var wobble:= sin(a * 3.0) * 2.5
				points.append(Vector2(234 + cos(a) * (234 + wobble), half + sin(a) * (half + 2.0 + wobble * 0.6)))
			row.draw_polyline(points, Color(RED_INK, 0.85), 3.0, true))
	var name_label:= _ink("%d. %s" % [number, Events.choice_name(choice, context)], 19, PAPER_INK, true)
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UI2.add(row, name_label, 10, 6, 326, 30)
	var sub_label:= _ink(sub, 13, PAPER_DIM)
	sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI2.add(row, sub_label, 30, 38, sub_w, sub_lines * 20.0 + 2.0)
	if tag_text != "":
		var tag:= PanelContainer.new()
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style:= UI2.box_style(Color("#dfe6ee"), BLUE_TAG, 1, 9, 0)
		style.content_margin_left = 10
		style.content_margin_right = 10
		tag.add_theme_stylebox_override("panel", style)
		tag.add_child(_ink(tag_text, 12, BLUE_TAG))
		UI2.add(row, tag, 30, tag_y, tag_w, 22)
	if other != "":
		var other_label:= _ink(other, 13, money["color"], true)
		other_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UI2.add(row, other_label, 30, other_y, other_w, other_lines * 20.0 + 2.0)
	if right_text != "":
		var money_label:= _ink(right_text, 17 if money["kind"] != "other" else 13, money["color"], true)
		money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		money_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if money["kind"] == "battle":
			var cross:= _ink("✕", 26, PAPER_INK, true)
			UI2.add(row, cross, 364, 12, 36, 40)
			UI2.add(row, money_label, 400, 12, 64, 40)
		else:
			UI2.add(row, money_label, 346, 8, 122, 50)
	if reason != "":
		row.modulate.a = 0.45
	elif not decided:
		var hit:= UI2.hit_area(row, 0, 0, 470, height, _press_entry.bind(index))
		hit.name = "Press"
	return row


# 折り返したときの行数（だいたい）
func _lines_for(text: String, size: int, width: float) -> int:
	if text == "":
		return 1
	var count:= 0
	for line in text.split("\n"):
		count += maxi(1, ceili(_text_width(line, size) / maxf(width - 8.0, 1.0)))
	return count

func _text_width(text: String, size: int) -> float:
	var font:= get_theme_default_font()
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x if font != null else text.length() * size


# 「出入り」の欄に書くもの
func _money(choice: Dictionary) -> Dictionary:
	var gold_change:= 0
	var percent:= 0
	var battle:= false
	for effect in choice.get("effects", []):
		match String(effect.get("type", "")):
			"gold":
				gold_change += Events.scaled_amount(effect, context)
			"gold_percent":
				percent += int(effect.get("amount", 0))
			"buy_item":
				gold_change -= Events.item_price(context)
			"hire":
				if context.has("drifters") and effect.has("key"):
					gold_change -= Events.hire_price(context["drifters"][effect["key"]])
			"battle":
				battle = true
	if battle:
		return { "kind": "battle", "text": L.t("ui2.journal.battle"), "color": PAPER_INK }
	if percent != 0:
		return { "kind": "gold", "text": L.t("ui2.journal.percent", { "sign": "−" if percent < 0 else "＋", "n": absi(percent) }), "color": RED_INK if percent < 0 else PAPER_INK }
	if gold_change != 0:
		return { "kind": "gold", "text": L.t("ui2.journal.gold", { "sign": "−" if gold_change < 0 else "＋", "n": absi(gold_change) }), "color": RED_INK if gold_change < 0 else PAPER_INK }
	var lines: PackedStringArray = Events.costs(choice, context)
	if not lines.is_empty():
		return { "kind": "other", "text": lines[0], "color": RED_INK }
	lines = Events.rewards(choice, context)
	if not lines.is_empty():
		return { "kind": "other", "text": lines[0], "color": PAPER_INK }
	return { "kind": "other", "text": "", "color": PAPER_INK }


# 名前の下に書く、小さな結果の説明（「出入り」に書いた金の行は除く）
func _sub_text(choice: Dictionary, money: Dictionary) -> String:
	var parts: PackedStringArray = []
	var skip: bool = money["kind"] == "other"
	for line in Array(Events.costs(choice, context)) + Array(Events.rewards(choice, context)):
		if skip and line == money["text"]:
			skip = false
			continue
		if money["kind"] != "other" and _is_money_line(line):
			continue
		parts.append(line)
	if choice.get("effects", []).is_empty() and not Events.leave_bonus(choice, context):
		parts.append(L.t("event.ui.nothing"))
	if choice.has("pick"):
		parts.append(L.t("event.ui.pick_one"))
	if parts.is_empty():
		return ""
	return L.t("event.sep.list").join(parts)


static func _is_money_line(line: String) -> bool:
	for key in ["event.fx.gold_down", "event.fx.gold_up", "event.fx.gold_percent", "event.fx.battle"]:
		var head:= L.t(key).split("{")[0]
		if head != "" and line.begins_with(head):
			return true
	return false


# 経歴などの条件が要る選択肢に付ける小さな札
func _needs_tag(choice: Dictionary) -> String:
	if not choice.has("needs"):
		return ""
	var needs: Dictionary = choice["needs"]
	if needs.has("backgrounds") and not (needs["backgrounds"] as Array).is_empty():
		return L.t("ui2.journal.needs_background", { "name": Backgrounds.background_name(String(needs["backgrounds"][0])) })
	var note:= Events.helper_note(choice, context)
	return note.strip_edges().trim_prefix("（").trim_suffix("）")


func _press_entry(index: int) -> void:
	if decided:
		return
	if marked == index:
		marked = -1
		choose(index)
		return
	marked = index
	Sfx.play("tab")
	_fill_choices()


func choose(index: int) -> void:
	super(index)
	if rows_box != null and result_label.visible:
		decided = true
		marked = index
		_fill_choices()


# 選んだあと：選択肢はそのまま残し、結果をその下に書き足す
func _show_done() -> void:
	super()
	if rows_box == null:
		return
	choice_row.hide()
	decided = true
	_fill_choices()
	var hint:= get_node_or_null("Hint")
	if hint != null:
		hint.visible = false
	await get_tree().process_frame
	if is_instance_valid(page_scroll):
		page_scroll.scroll_vertical = int(page_scroll.get_v_scroll_bar().max_value)


func _show_head() -> void:
	if head_row != null:
		super()
