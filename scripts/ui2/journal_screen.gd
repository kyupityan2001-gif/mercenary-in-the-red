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
const GREEN_INK:= Color("#2f7a3a")
const BLUE_TAG:= Color("#2f4f7a")
const KANJI:= ["〇", "一", "二", "三", "四", "五", "六", "七", "八", "九"]

var marked:= -1
var decided:= false
var rows_box: Container
var ledger_cols: Array = []
var ledger_scroll: ScrollContainer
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
	UI2.full_picture(self, ART + "journal_book_worn.png")

	# 上の帯：ほかの画面と同じ、いつも出ている帯（所持金・日当・HP・地図・デッキ・団・歯車・備品）
	top_header = TopHeader.attach(self, self, "event", hover_sound)
	if top_header == null:
		_plain_bar()
	else:
		gold_label = Icons.number("gold", L.t("event.ui.gold"), "", "", 22, 20, GOLD_COLOR)
		gold_label.visible = false
		add_child(gold_label)
	# event.gd が使う、見せない部品
	party_row = HFlowContainer.new()
	party_row.visible = false
	add_child(party_row)

	_left_page()
	_right_page()
	if top_header != null:
		_fit_book_under_header()


# 帯が無いとき（準備の画面から見るだけのとき）の、題と所持金の帯
func _plain_bar() -> void:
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
		UI2.add(self, options_button, 1280 - 8 - OptionsMenu.OPEN_SIZE, 4, OptionsMenu.OPEN_SIZE, OptionsMenu.OPEN_SIZE)


# 本（見開き）を、帯の下に収まるよう少し縮めて下げる
const BOOK_TOP:= 55.0


func _fit_book_under_header() -> void:
	var book:= Control.new()
	book.name = "Book"
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.size = Vector2(1280, 720)
	var moving: Array = []
	for child in get_children():
		if child == top_header or child is ColorRect and child.get_index() == 0 or child == gold_label or child == choice_row or child == party_row:
			continue
		if child is CanvasItem:
			moving.append(child)
	add_child(book)
	move_child(book, 1)
	for child in moving:
		child.reparent(book, false)
	var top:= float(TopHeader.room(top_header))
	var room:= get_viewport_rect().size
	var scale_by:= minf((room.y - top) / (720.0 - BOOK_TOP), room.x / 1280.0)
	book.scale = Vector2(scale_by, scale_by)
	book.position = Vector2((room.x - 1280.0 * scale_by) / 2.0, top - BOOK_TOP * scale_by)


# ---------------------------------------------------------------- 左のページ

# 挿絵は 640×240。枠も同じ形にして、空いたぶんは選択肢に回す
const FRAME_H:= 250.0
const FRAME_ART_H:= 184.0
const LEDGER_LOW:= 420.0
const PAGE_TOP:= 108.0

var ledger_y:= LEDGER_LOW
var ledger_head: Label

func _left_page() -> void:
	var day:= WorldMap.story_day() if not Run.map.is_empty() else 1
	var place:= WorldMap.place_text() if not Run.map.is_empty() else ""
	var head:= L.t("ui2.journal.day", { "n": day }) + (L.t("ui2.journal.place", { "place": place }) if place != "" else "")
	UI2.add(self, _ink(head, 14, PAPER_DIM, true), 112, 112, 470, 24)
	var frame:= Panel.new()
	frame.name = "Sketch"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", UI2.box_style(Color(1, 1, 1, 0.0), PAPER_INK, 2, 0, 0))
	var frame_h:= FRAME_H
	UI2.add(self, frame, 112, 140, 470, frame_h)
	var id: String = context["id"]
	if SKETCHES.has(id):
		var sketch:= UI2.picture(ART + SKETCHES[id], TextureRect.STRETCH_KEEP_ASPECT_COVERED)
		frame.add_child(sketch)
		sketch.clip_contents = true
		UI2.place(sketch, 2, 2, 466, FRAME_H - 4)
		frame.clip_contents = true
	else:
		var foes:= context.has("ambush") or context.has("foe")
		var art_path:= "" if foes else Events.picture_path(id)
		var faint:= _ink(Events.event_name(id), 30, Color(PAPER_DIM, 0.35 if art_path == "" else 0.8), true)
		faint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# 題は右のページにあるので、挿絵があるときは書かない
		faint.visible = art_path == ""
		UI2.add(frame, faint, 0, 8 if foes else 0, 470, 44 if foes else FRAME_H)
		# 出来事の挿絵（元の出来事の画面と同じ絵）を枠に入れる
		if art_path != "":
			var art:= UI2.picture(art_path, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
			art.name = "EventArt"
			frame_h = FRAME_ART_H
			frame.custom_minimum_size.y = frame_h
			frame.size.y = frame_h
			ledger_y = 140.0 + frame_h + 34.0
			UI2.add(frame, art, 6, 6, 458, frame_h - 12)
		# 敵の顔ぶれ（待ち伏せ・一騎打ち）は、挿絵の枠の中に出す
		if foes:
			var view: Control = Icons.contract_view(context["ambush"], 76, true) if context.has("ambush") else Icons.enemy_tile(context["foe"], true, false, false, "", 120)
			# 収まらないときは、枠の中で縦に送って見る
			var scroll:= ScrollContainer.new()
			scroll.name = "FoeView"
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			UI2.add(frame, scroll, 6, 50, 458, FRAME_H - 56)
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
		UI2.add(frame, caption_label, 0, frame_h - 26, 470, 24)
	var page:= day * 2 + 8
	UI2.add(self, _ink(_kanji(page), 14, PAPER_DIM, true), 112, 648, 80, 24)
	var right_no:= _ink(_kanji(page + 1), 14, PAPER_DIM, true)
	right_no.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI2.add(self, right_no, 1080, 648, 80, 24)


static func _kanji(n: int) -> String:
	if L.lang in ["en", "ko"]:
		return str(n)
	if n < 10:
		return KANJI[n]
	if n < 100:
		var tens:= n / 10
		var ones:= n % 10
		return ("" if tens == 1 else KANJI[tens]) + "十" + ("" if ones == 0 else KANJI[ones])
	return str(n)


func _ink(text: String, size: int, color: Color = PAPER_INK, mincho: bool = false) -> Label:
	# 英語の題字の字体は全部大文字なので、本文には使わない（題だけ）
	if L.lang == "en" and size < 24:
		mincho = false
	var label:= UI2.label(text, size, color, HORIZONTAL_ALIGNMENT_LEFT, mincho)
	label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	return label


# ---------------------------------------------------------------- 右のページ

func _right_page() -> void:
	page_scroll = ScrollContainer.new()
	page_scroll.name = "RightPage"
	page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(self, page_scroll, 690, PAGE_TOP, 476, LEDGER_LOW - 12.0 - PAGE_TOP)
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
	var rule:= _rule(470, PAPER_INK, 1.5)
	column.add_child(rule)
	text_label = _ink(Events.text(context), 18, PAPER_INK, true)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	text_label.add_theme_constant_override("line_spacing", 6)
	# 右上のしおりに掛からない幅
	text_label.custom_minimum_size.x = 420
	text_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(text_label)

	# 選択肢と報酬は、見開きの下の段に左右2列で書く（左のページ→右のページの順）
	ledger_head = _ink(L.t("ui2.journal.what"), 16, PAPER_DIM, true)
	ledger_head.name = "LedgerHead"
	UI2.add(self, ledger_head, 112, ledger_y - 26, 300, 24)
	ledger_scroll = ScrollContainer.new()
	ledger_scroll.name = "LedgerScroll"
	ledger_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(self, ledger_scroll, 112, ledger_y, 1060, 644 - ledger_y)
	rows_box = HBoxContainer.new()
	rows_box.name = "Ledger"
	rows_box.add_theme_constant_override("separation", 108)
	ledger_scroll.add_child(rows_box)
	for k in 2:
		var col:= VBoxContainer.new()
		col.name = "LedgerCol%d" % k
		col.add_theme_constant_override("separation", 0)
		col.custom_minimum_size.x = 470
		rows_box.add_child(col)
		ledger_cols.append(col)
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


	_build_pick_layer()
	_fill_choices()
	page_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_fit_page.call_deferred()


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
	for col in ledger_cols:
		for child in col.get_children():
			col.remove_child(child)
			child.queue_free()
	var choices: Array = Events.EVENTS[context["id"]]["choices"]
	var order:= shown_order()
	var number:= 1
	var left_count: int = ceili(order.size() / 2.0)
	for i in order:
		ledger_cols[0 if number <= left_count else 1].add_child(_ledger_row(choices[i], i, number))
		number += 1
	if order.all(func(i): return Events.blocked_reason(choices[i], context) != ""):
		var away:= UI2.button(L.t("event.leave"), "parchment", 16)
		away.name = "StuckLeave"
		away.custom_minimum_size = Vector2(240, 44)
		away.pressed.connect(walk_away)
		ledger_cols[1].add_child(away)


func _fit_choices() -> void:
	pass


# スクロールさせずに1ページに収める：はみ出すときは、本文・題の字を少しずつ小さくする
func _fit_page() -> void:
	# 文字の大きさ（オプション）が変わっていても収まるように、今の大きさから少しずつ縮める
	for step in 12:
		await get_tree().process_frame
		await get_tree().process_frame
		if not is_instance_valid(main_box) or decided:
			return
		if main_box.get_combined_minimum_size().y <= page_scroll.size.y:
			_raise_ledger()
			return
		var text_size: int = text_label.get_theme_font_size("font_size")
		var title_size: int = title_label.get_theme_font_size("font_size")
		if text_size > 13:
			text_label.add_theme_font_size_override("font_size", text_size - 2)
			text_label.add_theme_constant_override("line_spacing", 2)
		elif title_size > 20:
			title_label.add_theme_font_size_override("font_size", title_size - 3)
			main_box.add_theme_constant_override("separation", 2)
		else:
			page_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
			return


# 選択肢の段を、本文のすぐ下まで上げる（絵の下より上へは行かない）
func _raise_ledger() -> void:
	var y: float = clampf(PAGE_TOP + main_box.get_combined_minimum_size().y + 18.0, ledger_y, LEDGER_LOW)
	page_scroll.size.y = y - 10.0 - PAGE_TOP
	ledger_scroll.position.y = y
	ledger_scroll.size.y = 644 - y
	ledger_head.position.y = y - 26.0


func _fit_result() -> void:
	pass


func _ledger_row(choice: Dictionary, index: int, number: int) -> Control:
	# 選択肢の名前と、その下に「何が起こるか」だけを書く（失うものは赤、得るものは緑。品やカードはアイコン・小さな札で）
	IconText.learn_context(context)
	var reason:= Events.blocked_reason(choice, context)
	var costs: PackedStringArray = Events.costs(choice, context)
	var gains: PackedStringArray = Events.rewards(choice, context)
	var notes: PackedStringArray = []
	if choice.get("effects", []).is_empty() and not Events.leave_bonus(choice, context) and costs.is_empty() and gains.is_empty():
		notes.append(L.t("event.ui.nothing"))
	if choice.has("pick"):
		notes.append(L.t("event.ui.pick_one"))
	var lines: Array = []
	if reason != "":
		lines.append([L.t("event.ui.blocked", { "why": reason }), PAPER_DIM])
	else:
		for line in costs:
			lines.append([line, RED_INK])
		for line in gains:
			lines.append([line, GREEN_INK])
		for line in notes:
			lines.append([line, PAPER_DIM])
	var row:= MarginContainer.new()
	row.name = "Entry%d" % index
	row.custom_minimum_size = Vector2(470, 52)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("margin_left", 10)
	row.add_theme_constant_override("margin_right", 10)
	row.add_theme_constant_override("margin_top", 4)
	row.add_theme_constant_override("margin_bottom", 5)
	var lit:= index == marked
	row.resized.connect(row.queue_redraw)
	row.draw.connect(func():
		var height:= row.size.y
		row.draw_line(Vector2(0, height - 1), Vector2(470, height - 1), Color("#b8c4cc"), 1.5)
		if lit:
			# 赤インクの手書き風の丸
			var points:= PackedVector2Array()
			var half:= height / 2.0
			for k in 49:
				var a:= -PI * 0.95 + TAU * 1.04 * k / 48.0
				var wobble:= sin(a * 3.0) * 2.5
				points.append(Vector2(234 + cos(a) * (234 + wobble), half + sin(a) * (half + 2.0 + wobble * 0.6)))
			row.draw_polyline(points, Color(RED_INK, 0.85), 3.0, true))
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(box)
	var name_label:= _ink("%d. %s" % [number, Events.choice_name(choice, context)], 20, PAPER_INK, true)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.custom_minimum_size = Vector2(440, 28)
	box.add_child(name_label)
	for line in lines:
		var rich:= IconText.label(String(line[0]), 16, line[1], 430, true)
		# 文の上では、アイコンにカーソルを合わせると説明が出る（押せば、この選択肢を選ぶ）
		rich.mouse_filter = Control.MOUSE_FILTER_STOP
		rich.tooltip_text = ""
		rich.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if reason == "" and not decided:
			rich.gui_input.connect(func(event: InputEvent):
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					_press_entry(index))
		var holder:= MarginContainer.new()
		holder.add_theme_constant_override("margin_left", 20)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(rich)
		box.add_child(holder)
	var tag_text:= _needs_tag(choice)
	if tag_text != "":
		var tag:= PanelContainer.new()
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var style:= UI2.box_style(Color("#dfe6ee"), BLUE_TAG, 1, 9, 0)
		style.content_margin_left = 10
		style.content_margin_right = 10
		tag.add_theme_stylebox_override("panel", style)
		tag.add_child(_ink(tag_text, 12, BLUE_TAG))
		var tag_holder:= MarginContainer.new()
		tag_holder.add_theme_constant_override("margin_left", 20)
		tag_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag_holder.add_child(tag)
		box.add_child(tag_holder)
	if reason != "":
		row.modulate.a = 0.45
	elif not decided:
		var hit:= Button.new()
		hit.name = "Press"
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			hit.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		hit.pressed.connect(_press_entry.bind(index))
		row.add_child(hit)
		# 押すボタンは文の後ろに置く（文のアイコンにカーソルが届くように）
		row.move_child(hit, 0)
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


var _cost_lines: PackedStringArray = []
var _gain_lines: PackedStringArray = []


func choose(index: int) -> void:
	# 物語の場面（最後のボスの前など）は選択肢が無い：そのまま先へ（もとの出来事の画面と同じ）
	if is_scene() or not Events.EVENTS.has(context.get("id", "")):
		super(index)
		return
	var choices: Array = Events.EVENTS[context["id"]]["choices"]
	if index >= 0 and index < choices.size():
		_cost_lines = Events.costs(choices[index], context)
		_gain_lines = Events.rewards(choices[index], context)
	super(index)
	if rows_box != null and result_label.visible:
		decided = true
		marked = index
		_fill_choices()


# 結果の文の色：失うものは赤、得るものは緑（選んだ、の行などは黒のまま）
const LOSS_WORDS:= ["失", "減", "−", "払", "傷", "疲", "奪われ", "倒れ", "去っ", "離れ", "渡し", "壊れ", "呪"]
const GAIN_WORDS:= ["得", "＋", "回復", "増え", "加わ", "仲間", "もらっ", "手に入", "上が", "覚え"]


func _result_bbcode(text: String, size: int) -> String:
	var out: PackedStringArray = []
	var first:= true
	var all_lines: Array = Array(text.split("\n"))
	for line in all_lines:
		# 選ぶ前の「こうなる」の文は、あとに「こうなった」の文があれば省く（同じことを2度書かない）
		if line in _cost_lines or line in _gain_lines:
			var head: String = String(line).left(mini(10, String(line).length()))
			if all_lines.any(func(other): return other != line and other.begins_with(head)):
				continue
		var color:= PAPER_INK
		if line in _cost_lines or IconText.mentions_curse(line):
			color = RED_INK
		elif line in _gain_lines:
			color = GREEN_INK
		elif not first:
			if LOSS_WORDS.any(func(word): return line.contains(word)):
				color = RED_INK
			elif GAIN_WORDS.any(func(word): return line.contains(word)):
				color = GREEN_INK
		first = false
		out.append("[color=#%s]%s[/color]" % [color.to_html(false), IconText.bbcode(line, size)])
	return "\n".join(out)


# 選んだあと：ページをめくって、次のページに結果だけを書く（スクロールしない）
func _show_done() -> void:
	super()
	if rows_box == null:
		return
	choice_row.hide()
	decided = true
	var hint:= get_node_or_null("Hint")
	if hint != null:
		hint.visible = false
	_turn_page()


func _turn_page() -> void:
	# 前のページ（本文と選択肢）を消す。題・結果・得た物・進むボタンは残す
	text_label.hide()
	rows_box.hide()
	ledger_scroll.hide()
	if ledger_head != null:
		ledger_head.hide()
	page_scroll.size.y = 496
	for child in main_box.get_children():
		if child.has_meta("journal_head") or child.has_meta("journal_rule2"):
			child.hide()
	# 結果の文も、品やカードはアイコン・小さな札で書く
	if result_label.visible and result_label.text != "":
		IconText.learn_context(context)
		var rich:= IconText.label(result_label.text, 17, PAPER_INK, 460)
		rich.text = _result_bbcode(result_label.text, 17)
		rich.name = "ResultRich"
		rich.tooltip_text = ""   # 説明は、文の中の下線の名前に乗せた時だけ
		rich.add_theme_constant_override("line_separation", 6)
		main_box.add_child(rich)
		main_box.move_child(rich, result_label.get_index())
		result_label.hide()
	# 得た物の横に「を手に入れた。」（緑）
	if gained_row.visible and gained_row.get_child_count() > 0 and gained_row.get_node_or_null("GotLine") == null:
		var got:= _ink(L.t("ui2.journal.got"), 17, GREEN_INK, true)
		got.name = "GotLine"
		var at:= 0
		for child in gained_row.get_children():
			if not child is BaseButton:
				at = child.get_index() + 1
		gained_row.add_child(got)
		gained_row.move_child(got, at)
	# めくる音と、右のページが横から入ってくる動き
	Sfx.play("tab")
	page_scroll.scroll_vertical = 0
	page_scroll.modulate.a = 0.0
	page_scroll.position.x += 40.0
	var tween:= page_scroll.create_tween().set_parallel()
	tween.tween_property(page_scroll, "modulate:a", 1.0, 0.25)
	tween.tween_property(page_scroll, "position:x", page_scroll.position.x - 40.0, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _show_head() -> void:
	if head_row != null:
		super()
