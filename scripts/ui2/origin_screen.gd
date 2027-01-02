extends "res://scripts/setup.gd"
# 出自を選ぶ画面の新しい見た目（管理者モードだけの試作）。
# 選ぶ・難しさ・出発・選び抜き・名のある者・くじ・誓い・助けなどの仕組みは setup.gd のものをそのまま使い、
# 見た目（_build_ui と _refresh まわり）だけを差し替える。
# 顔ぶれ・所持金・決まりの正本は origins.gd。data/ui2/origin_screen.json は旗の色・場面の絵・短い文だけを持つ。

const SCREEN_PATH:= "res://data/ui2/origin_screen.json"

var scene_art: TextureRect
var narration_label: Label
var narration_band: Control
var list_layer: Control
var roster_layer: Control
var level_label: Label
var other_button: Button
var list_top:= 0
var shown_ids: Array = []


var mode_buttons: Array = []
var mode_note: Label


func set_quick(on: bool) -> void:
	quick = on
	Sfx.play("tab")
	_refresh_mode()
	_refresh()


func _refresh_mode() -> void:
	for i in mode_buttons.size():
		var chosen: bool = (i == 1) == quick
		mode_buttons[i].text = ("● " if chosen else "") + L.t(["quick.normal", "quick.name"][i])
		mode_buttons[i].modulate = Color.WHITE if chosen else Color(1, 1, 1, 0.55)
	mode_note.text = L.t("quick.note" if quick else "quick.normal_note")


# 横に長い画面（スマホなど）では、1280 より広い分を右の一覧と下の名簿に回す
var extra_w:= 0.0
var list_drag_from:= -1.0
var list_drag_moved:= false


func _build_ui() -> void:
	theme = UI.make_theme()
	extra_w = maxf(get_viewport_rect().size.x - 1280.0, 0.0)
	var back_color:= ColorRect.new()
	back_color.color = UI2.DARK
	add_child(back_color)
	back_color.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scene_art = UI2.full_picture(self, "")
	scene_art.name = "OriginScene"

	# 左上の語り
	narration_band = Control.new()
	narration_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(self, narration_band, 0, 70, 760 + extra_w * 0.5, 160)
	narration_band.draw.connect(func():
		var w:= narration_band.size.x
		var h:= narration_band.size.y
		var colors:= PackedColorArray([Color(UI2.DARK, 0.72), Color(UI2.DARK, 0.0), Color(UI2.DARK, 0.0), Color(UI2.DARK, 0.72)])
		narration_band.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]), colors))
	narration_label = UI2.label("", 20, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true)
	narration_label.name = "Narration"
	narration_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	narration_label.add_theme_constant_override("line_spacing", 8)
	narration_label.add_theme_constant_override("outline_size", 6)
	narration_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	UI2.add(self, narration_label, 40, 84, 680 + extra_w * 0.5, 140)

	# 上の帯
	var top:= Control.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top_w:= 1280.0 + extra_w
	UI2.add(self, top, 0, 0, top_w, 56)
	top.draw.connect(func():
		var colors:= PackedColorArray([Color(UI2.DARK, 0.95), Color(UI2.DARK, 0.95), Color(UI2.DARK, 0.6), Color(UI2.DARK, 0.6)])
		top.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(top_w, 0), Vector2(top_w, 56), Vector2(0, 56)]), colors))
	# 左上は「戻る」ボタン（酒場の「◀ タイトルへ」と同じ場所）。見出しはその右に
	var back:= UI2.top_back(self, L.t("ui2.bet.back"), func(): SceneSwap.go(get_tree(), UI2.TAVERN_SCENE))
	back.name = "BackToTavern"
	var title_x: float = UI2.TOP_BACK_POS.x + back.get_combined_minimum_size().x + 20.0
	var title:= UI2.label(L.t("ui2.origin.title"), 24, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true)
	UI2.add(self, title, title_x, 8, 200, 40)
	UI2.add(self, UI2.label(L.t("ui2.origin.sub"), 15, UI2.CREAM_DIM), title_x + title.get_minimum_size().x + 14, 14, 200, 32)
	other_button = UI2.button(L.t("ui2.origin.other"), "ghost", 15)
	other_button.name = "OtherSettings"
	other_button.pressed.connect(open_other)
	# 歯車（オプション）はいちばん右。その左に「そのほかの設定」
	UI2.add(self, other_button, 1280 + extra_w - 8 - OptionsMenu.OPEN_SIZE - 14 - 190, 12, 190, 36)

	# 右の一覧
	var rect: Dictionary = Admin.cfg("origin_screen.list_rect", { "x": 930, "y": 72, "w": 326 })
	var list_x: float = float(rect.get("x", 930)) + extra_w
	var list_w: float = float(rect.get("w", 326))
	var column:= UI2.panel(Color(0.08, 0.06, 0.05, 0.82), Color(UI2.GOLD, 0.25), 1, 6)
	UI2.add(self, column, list_x - 12, 64, list_w + 24, 646)
	list_layer = Control.new()
	list_layer.name = "OriginList"
	UI2.add(self, list_layer, list_x, 64, list_w, 500)
	list_layer.gui_input.connect(_on_list_wheel)

	# 難しさ：選んだ段階で足されるものを、難しさの欄のすぐ上にいつも出す
	# （名簿の紙のすぐ上に、暗い帯で読みやすく）
	var effect_band:= UI2.panel(Color(0.08, 0.06, 0.05, 0.85), Color(UI2.GOLD, 0.45), 1, 6)
	effect_band.name = "DifficultyEffectBand"
	UI2.add(self, effect_band, 32, 474, 868 + extra_w, 50)
	level_effect = UI2.label("", 15, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	level_effect.name = "DifficultyEffect"
	level_effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	level_effect.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UI2.add(effect_band, level_effect, 14, 2, 840 + extra_w, 46)
	# 難しさ 0・1 は、誰向けかを札で（右端）
	level_audience = PanelContainer.new()
	level_audience.name = "DifficultyAudience"
	var aud_style:= UI2.box_style(Color("#d9a441"), Color.TRANSPARENT, 0, 6, 0)
	aud_style.content_margin_left = 12
	aud_style.content_margin_right = 12
	level_audience.add_theme_stylebox_override("panel", aud_style)
	level_audience_label = UI2.label("", 15, Color("#2a1a10"), HORIZONTAL_ALIGNMENT_CENTER, true)
	level_audience.add_child(level_audience_label)
	effect_band.add_child(level_audience)
	# 難しさを変える所は、名簿の紙の上（団の名前の右上）に置く。選ぶと、すぐ上の帯に中身が出るので目を動かさずに済む
	var lx:= 32.0 + 560.0 + extra_w
	var ly:= 528.0 + 4.0
	var level_box:= UI2.panel(Color(0.06, 0.05, 0.04, 0.9), Color(UI2.GOLD, 0.45), 1, 4)
	level_box.name = "DifficultyBox"
	level_box.z_index = 5
	UI2.add(self, level_box, lx, ly, 232, 34)
	var level_word:= UI2.label(L.t("ui2.origin.hardship"), 15, UI2.CREAM_DIM)
	level_word.name = "DifficultyWord"
	level_word.z_index = 5
	UI2.add(self, level_word, lx + 10, ly + 2, 60, 32)
	# 難しさの中身：この段階で足されるものと、それまでの積み重ね
	var hardship_rules:= UI2.button(L.t("ui2.origin.hardship_rules"), "ghost", 13)
	hardship_rules.name = "HardshipRules"
	hardship_rules.tooltip_text = L.t("ui2.origin.hardship_rules_tip")
	hardship_rules.pressed.connect(open_rules)
	hardship_rules.z_index = 5
	UI2.add(self, hardship_rules, lx + 148, ly + 4, 78, 28)
	lower_button = UI2.button("◀", "ghost", 16)
	lower_button.name = "LowerDifficulty"
	lower_button.z_index = 5
	lower_button.pressed.connect(change_difficulty.bind(-1))
	UI2.add(self, lower_button, lx + 60, ly + 2, 28, 32)
	level_label = UI2.label("0", 18, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	level_label.name = "DifficultyLevel"
	level_label.z_index = 5
	level_label.mouse_filter = Control.MOUSE_FILTER_PASS
	UI2.add(self, level_label, lx + 88, ly + 2, 30, 32)
	raise_button = UI2.button("▶", "ghost", 16)
	raise_button.name = "RaiseDifficulty"
	raise_button.z_index = 5
	raise_button.pressed.connect(change_difficulty.bind(1))
	UI2.add(self, raise_button, lx + 118, ly + 2, 28, 32)

	# ふつうの遠征か、クイックモードか（はじめての人には出さない。案内がふつうの地図で作ってあるため）
	var from_title:= Run.quick_wish
	Run.quick_wish = false
	if not Guide.first_time():
		quick = from_title or bool(Records.data.get("last_quick", false))
		mode_buttons = []
		for i in 2:
			var mode:= UI2.button("", "ghost", 15)
			mode.name = ["ModeNormal", "ModeQuick"][i]
			mode.pressed.connect(set_quick.bind(i == 1))
			UI2.add(self, mode, list_x + i * (list_w + 8) / 2.0, 576, (list_w - 8) / 2.0, 38)
			mode_buttons.append(mode)
		mode_note = UI2.label("", 13, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER)
		mode_note.name = "ModeNote"
		UI2.add(self, mode_note, list_x, 616, list_w, 26)
		_refresh_mode()

	depart_button = UI2.button(L.t("ui2.origin.depart"), "red", 20)
	depart_button.name = "DepartButton"
	depart_button.pressed.connect(depart)
	UI2.add(self, depart_button, list_x, 646, list_w, 52)

	# 下の名簿
	roster_layer = Control.new()
	roster_layer.name = "Roster"
	var roster: Dictionary = Admin.cfg("origin_screen.roster_rect", { "x": 32, "y": 476, "w": 868, "h": 216 })
	UI2.add(self, roster_layer, float(roster.get("x", 32)), float(roster.get("y", 476)), float(roster.get("w", 868)) + extra_w, float(roster.get("h", 216)))


# ---------------------------------------------------------------- 表示用のデータ

	# 難しさを変える所は名簿の紙の上に重ねてあるので、押せるよう紙より手前（あと）に置き直す
	for node_name in ["DifficultyBox", "DifficultyWord", "HardshipRules", "LowerDifficulty", "DifficultyLevel", "RaiseDifficulty"]:
		var node:= get_node_or_null(node_name)
		if node != null:
			move_child(node, -1)
	_lotte_intro.call_deferred()

func _screen_info(id: String) -> Dictionary:
	for one in Admin.json(SCREEN_PATH).get("origins", []):
		if String(one.get("origin", "")) == id:
			return one
	return {}


# 一覧に出す出自（setup.gd と同じ決まりで、引退した出自と、買えない系統の出自は出さない）
func _list_ids() -> Array:
	var ids: Array = []
	for id in Origins.ORIGINS:
		if Origins.is_retired(id):
			continue
		if not Origins.is_unlocked(id) and Origins.line_of(id) != "" and Origins.price(id) <= 0:
			continue
		ids.append(id)
	return ids


func _narration_text(id: String) -> String:
	var key:= "narration.origins.%s" % id
	var text:= L.t(key)
	if text == key or text == "":
		text = Origins.origin_flavor(id)
	return UI2.lines(text)


func _summary_text(id: String, info: Dictionary) -> String:
	if L.lang == "ja" and info.has("summary_lines_ja"):
		return "\n".join(PackedStringArray(info["summary_lines_ja"]))
	return Origins.origin_text(id)


func _rule_text(id: String, info: Dictionary) -> String:
	if L.lang == "ja" and info.has("rule_short_ja"):
		return String(info["rule_short_ja"])
	var rule:= Origins.origin_rule(id)
	return L.t("setup.rule", { "rule": rule }) if rule != "" else ""


# ---------------------------------------------------------------- 書き直し（setup.gd の _refresh などの代わり）

func _refresh() -> void:
	shown_ids = _list_ids()
	var at:= shown_ids.find(origin)
	var rows:= int(Admin.cfg("origin_screen.list_visible_rows", 9))
	if at >= 0 and (at < list_top or at >= list_top + rows):
		list_top = at - rows / 2
	list_top = clampi(list_top, 0, maxi(shown_ids.size() - rows, 0))
	_draw_list()
	_refresh_detail()
	_refresh_icons()


func _refresh_detail() -> void:
	var info:= _screen_info(origin)
	var path:= UI2.ART + "origins/" + String(info.get("scene", "origin_%s.png" % origin))
	scene_art.texture = load(path) if ResourceLoader.exists(path) else null
	narration_label.text = _narration_text(origin)


func _refresh_flavor() -> void:
	pass


func _refresh_milestone() -> void:
	pass


func _refresh_help_note() -> void:
	for name_of in ["vows_button", "helps_button", "bet_button", "hearth_button", "help_note"]:
		var node: Variant = get(name_of)
		if node != null and not is_instance_valid(node):
			set(name_of, null)
	super()
	if other_button != null:
		var count:= vows.size() + helps.size() + (1 if bet != "" else 0)
		other_button.text = L.t("ui2.origin.other") + ("（%d）" % count if count > 0 else "")


func _draw_list() -> void:
	for child in list_layer.get_children():
		child.queue_free()
	var rows:= int(Admin.cfg("origin_screen.list_visible_rows", 9))
	var open_count:= shown_ids.filter(func(id): return Origins.is_unlocked(id)).size()
	UI2.add(list_layer, UI2.label(L.t("ui2.origin.list_head"), 15, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true), 0, 4, 100, 26)
	UI2.add(list_layer, UI2.label(L.t("ui2.origin.count", { "n": open_count, "all": shown_ids.size() }), 14, UI2.CREAM_DIM), 60, 4, 120, 26)
	for i in mini(rows, shown_ids.size() - list_top):
		var id: String = shown_ids[list_top + i]
		_list_row(id, 34 + i * 50)
	var above:= list_top
	var below:= shown_ids.size() - list_top - rows
	var more: PackedStringArray = []
	if above > 0:
		more.append(L.t("ui2.origin.more_up", { "n": above }))
	if below > 0:
		more.append(L.t("ui2.origin.more_down", { "n": below }))
	var more_label:= UI2.label("　".join(more), 13, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER)
	more_label.name = "MoreRows"
	UI2.add(list_layer, more_label, 0, 34 + rows * 50 - 2, list_x_width(), 22)
	if above > 0:
		var up:= UI2.hit_area(list_layer, 0, 34 + rows * 50 - 4, list_x_width() / 2, 26, _scroll_list.bind(-1))
		up.name = "ListUp"
	if below > 0:
		var down:= UI2.hit_area(list_layer, list_x_width() / 2, 34 + rows * 50 - 4, list_x_width() / 2, 26, _scroll_list.bind(1))
		down.name = "ListDown"


func list_x_width() -> float:
	return list_layer.size.x


func _list_row(id: String, y: float) -> void:
	var w:= list_x_width()
	var unlocked:= Origins.is_unlocked(id)
	var chosen:= id == origin
	var info:= _screen_info(id)
	var row:= UI2.panel(UI2.RED if chosen else Color(0.05, 0.04, 0.04, 0.88), UI2.GOLD if chosen else Color(UI2.GOLD, 0.15), 1, 2)
	row.name = "Row_" + id
	UI2.add(list_layer, row, 0, y, w, 44)
	if chosen:
		var lines:= Control.new()
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI2.add(row, lines, 0, 0, w, 44)
		lines.draw.connect(func():
			lines.draw_line(Vector2(0, 0.5), Vector2(w, 0.5), UI2.GOLD_TEXT, 2.0)
			lines.draw_line(Vector2(0, 43.5), Vector2(w, 43.5), UI2.GOLD_TEXT, 2.0))
	var color:= Color(String(info.get("banner_color", "#5a4a3a"))) if unlocked else Color(0.3, 0.28, 0.26)
	var mark:= Control.new()
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(row, mark, 14, 8, 18, 28)
	mark.draw.connect(func():
		var shape:= PackedVector2Array([Vector2(0, 0), Vector2(18, 0), Vector2(18, 28), Vector2(9, 21), Vector2(0, 28)])
		mark.draw_colored_polygon(shape, color)
		var edge:= shape.duplicate()
		edge.append(Vector2(0, 0))
		mark.draw_polyline(edge, Color(UI2.GOLD, 0.8), 1.5))
	# 開いていない出自も、名前は出す（灰色で、選べないことが分かるように）
	var text:= Origins.origin_name(id)
	if unlocked and Origins.is_trial(id):
		text += L.t("setup.trial_mark")
	var name_label:= UI2.label(text, 17, UI2.CREAM if unlocked else Color(UI2.CREAM_DIM, 0.55), HORIZONTAL_ALIGNMENT_LEFT, true)
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UI2.add(row, name_label, 44, 6, w - 90, 32)
	if chosen:
		UI2.add(row, UI2.label("◀", 16, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER), w - 40, 6, 24, 32)
	if not unlocked:
		var lock:= Control.new()
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI2.add(row, lock, w - 36, 10, 20, 24)
		lock.draw.connect(func():
			lock.draw_arc(Vector2(10, 10), 6, PI, TAU, 12, Color(UI2.CREAM_DIM, 0.9), 2.5)
			lock.draw_line(Vector2(4, 10), Vector2(4, 12), Color(UI2.CREAM_DIM, 0.9), 2.5)
			lock.draw_line(Vector2(16, 10), Vector2(16, 12), Color(UI2.CREAM_DIM, 0.9), 2.5)
			lock.draw_rect(Rect2(1, 12, 18, 12), Color(UI2.CREAM_DIM, 0.9)))
		var hidden:= Origins.is_hidden(id)
		row.tooltip_text = Origins.unlock_text(id) if not hidden else L.t("setup.hidden_origin", { "text": Origins.unlock_text(id) })
	else:
		row.tooltip_text = UI.glue("%s\n%s" % [Origins.origin_name(id), Origins.origin_text(id)])
	var hit:= UI2.hit_area(row, 0, 0, w, 44, _press_row.bind(id))
	hit.name = "Pick_" + id
	hit.tooltip_text = row.tooltip_text


func _press_row(id: String) -> void:
	if Origins.is_unlocked(id):
		Sfx.play("tab")
		select_origin(id)
		return
	# 開いていない出自：どんな団かは見せる（出発はできない）。開け方を語りの場所に出し、買えるなら買う小窓を開く
	Sfx.play("tab")
	origin = id
	_refresh()
	narration_label.text = UI.glue(L.t("setup.unlock_condition", { "text": Origins.unlock_text(id).replace("\n", " ") }))
	if Origins.price(id) > 0 and not Records.all_open() and Records.buy_origin_block(id) == "":
		open_buy(id)


func _scroll_list(step: int) -> void:
	var rows:= int(Admin.cfg("origin_screen.list_visible_rows", 9))
	list_top = clampi(list_top + step * 3, 0, maxi(shown_ids.size() - rows, 0))
	_draw_list()


# 一覧の上で指やマウスを上下に引っぱると 1行ずつ流れる（行ボタンの上からでも効くよう画面全体で拾う）
func _input(event: InputEvent) -> void:
	if list_layer == null or not is_instance_valid(list_layer):
		return
	var row_h: float = 50.0
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if event.pressed:
			if not list_layer.get_global_rect().has_point(event.position):
				return
			list_drag_from = event.position.y
			list_drag_moved = false
		else:
			list_drag_from = -1.0
			if list_drag_moved:
				list_drag_moved = false
				get_viewport().set_input_as_handled()
	elif (event is InputEventScreenDrag or (event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0)) and list_drag_from >= 0.0:
		var moved: float = list_drag_from - event.position.y
		if absf(moved) >= row_h:
			var rows:= int(Admin.cfg("origin_screen.list_visible_rows", 9))
			list_top = clampi(list_top + (1 if moved > 0 else -1), 0, maxi(shown_ids.size() - rows, 0))
			list_drag_from = event.position.y
			list_drag_moved = true
			_draw_list()


func _on_list_wheel(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_scroll_list(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_scroll_list(1)



# 下の名簿（名前・説明・決まり・所持金・上限と、最初の顔ぶれ）
func _refresh_icons() -> void:
	if roster_layer == null:
		return
	for child in roster_layer.get_children():
		child.queue_free()
	var w:= roster_layer.size.x
	var h:= roster_layer.size.y
	var paper:= Control.new()
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(roster_layer, paper, 0, 0, w, h)
	paper.draw.connect(func():
		# 右上が焼け焦げた羊皮紙
		var shape:= PackedVector2Array([Vector2(0, 0), Vector2(w - 72, 0), Vector2(w - 58, 12), Vector2(w - 40, 2), Vector2(w - 26, 8), Vector2(w - 18, 6), Vector2(w, 34), Vector2(w, h), Vector2(0, h)])
		paper.draw_colored_polygon(shape, UI2.PARCHMENT)
		var edge:= shape.duplicate()
		edge.append(Vector2(0, 0))
		paper.draw_polyline(edge, UI2.INK_DIM, 3.0)
		paper.draw_polyline(PackedVector2Array([Vector2(w - 72, 0), Vector2(w - 58, 12), Vector2(w - 40, 2), Vector2(w - 26, 8), Vector2(w - 18, 6), Vector2(w, 34)]), UI2.INK, 4.0)
		var x:= 456.0
		var y:= 24.0
		while y < h - 24:
			paper.draw_line(Vector2(x, y), Vector2(x, y + 6), Color(UI2.INK_DIM, 0.7), 1.5)
			y += 12)
	var chosen: Dictionary = Origins.ORIGINS[origin]
	var info:= _screen_info(origin)
	var name_text:= Origins.origin_name(origin) + (L.t("setup.trial_mark") if Origins.is_trial(origin) else "")
	var name_label:= UI2.label(name_text, 30, UI2.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	name_label.name = "OriginName"
	name_label.clip_text = true
	UI2.add(roster_layer, name_label, 28, 12, 420, 44)
	var summary:= UI2.label(UI.glue(_summary_text(origin, info)), 14, UI2.INK)
	summary.name = "OriginSummary"
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.max_lines_visible = 2
	UI2.add(roster_layer, summary, 28, 54, 420, 44)
	var rule:= _rule_text(origin, info)
	if rule != "":
		var band:= UI2.panel(Color(UI2.PARCHMENT_DARK, 0.9))
		UI2.add(roster_layer, band, 28, 102, 410, 30)
		UI2.add(roster_layer, UI2.panel(UI2.RED.darkened(0.2)), 28, 102, 4, 30)
		var rule_label:= UI2.label(rule, 14, UI2.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
		rule_label.name = "OriginRule"
		rule_label.clip_text = true
		rule_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		rule_label.tooltip_text = UI.glue(Origins.origin_rule(origin))
		rule_label.mouse_filter = Control.MOUSE_FILTER_PASS
		UI2.add(roster_layer, rule_label, 42, 102, 392, 30)
	var front: int = Origins.front_party(origin)
	var gold:= int(chosen["gold"]) / 2 if difficulty >= 9 else int(chosen["gold"])
	var cap_text:= str(front) if front == chosen["max_party"] else "%d → %d" % [front, mini(front + 2, Origins.party_cap(origin))]
	UI2.add(roster_layer, UI2.label(L.t("ui2.origin.gold"), 14, UI2.INK), 28, 142, 60, 30)
	UI2.add(roster_layer, UI2.label(str(gold), 20, UI2.GOLD_DIM, HORIZONTAL_ALIGNMENT_LEFT, true), 80, 138, 60, 34)
	UI2.add(roster_layer, UI2.label(L.t("ui2.origin.cap"), 14, UI2.INK), 130, 142, 70, 30)
	UI2.add(roster_layer, UI2.label(cap_text, 18, UI2.INK, HORIZONTAL_ALIGNMENT_LEFT, true), 200, 139, 100, 34)

	var picking:= Origins.is_pick(origin)
	var naming:= Origins.is_named_pick(origin)
	var drawing:= Origins.is_lottery(origin)
	depart_button.disabled = (picking and not picks_ready()) or (naming and not named_ready())
	depart_button.tooltip_text = (L.t("setup.named.need") if naming else L.t("setup.pick.need")) if depart_button.disabled else ""
	# まだ開いていない出自は見るだけ（出発できない）
	var locked_now:= not Origins.is_unlocked(origin)
	depart_button.text = L.t("ui2.origin.depart_locked") if locked_now else L.t("ui2.origin.depart")
	if locked_now:
		depart_button.disabled = true
		depart_button.tooltip_text = Origins.unlock_text(origin)

	var tiles: Array = []
	if picking:
		for i in picks.size():
			var job: String = picks[i] if picks[i] in Origins.pickable_jobs() else ""
			if job == "":
				tiles.append({ "key": "unknown", "name": L.t("ui2.origin.choose"), "line": L.t("ui2.origin.pick_free"), "press": open_pick.bind(i), "mark": "?" })
			else:
				tiles.append({ "key": UI2.portrait_key(job), "merc": _face_merc(job), "name": MercTypes.job_name(job), "line": _pick_line(job), "press": open_pick.bind(i) })
	elif naming:
		if Origins.named_short() > 0:
			var short:= UI2.label(L.t("setup.named.short", { "n": Origins.named_short() }), 15, UI2.RED)
			short.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			UI2.add(roster_layer, short, 480, 70, 360, 80)
		else:
			for i in named.size():
				var nid: String = named[i] if named[i] in Origins.named_choices() else ""
				if nid == "":
					tiles.append({ "key": "unknown", "name": L.t("ui2.origin.choose"), "line": "", "press": open_named.bind(i), "mark": "?" })
				else:
					var nline: String = Notables.NOTABLES[nid]["line"] if nid != "foundling" else (Notables.foundling_line() if Notables.foundling_line() != "" else "盾")
					tiles.append({ "key": UI2.LINE_FALLBACK.get(nline, "unknown"), "name": Notables.full_name(nid), "line": MercTypes.job_name(Paths.job("", nline, 1)), "press": open_named.bind(i), "tip": Notables.describe_power(nid) })
	elif drawing:
		for i in Origins.PICK_COUNT:
			tiles.append({ "key": "unknown", "name": L.t("ui2.origin.lottery"), "line": "", "mark": "?", "tip": L.t("setup.lottery.tip") })
	else:
		for i in chosen["party"].size():
			var type_id: String = Origins.start_type(chosen["party"][i])
			var saved: int = Origins.start_merit(chosen["party"][i], quick)
			var type: Dictionary = MercTypes.TYPES[type_id]
			var kin: String = chosen.get("kins", [])[i] if i < chosen.get("kins", []).size() else ""
			var background: String = Origins.START_BACKGROUNDS.get(origin, [])[i] if i < Origins.START_BACKGROUNDS.get(origin, []).size() else ""
			var hp: int = type["max_hp"] * Merc.kin_hp_percent(kin) / 100 + Backgrounds.stat(background, "max_hp")
			var key:= "cursed" if origin == "cursed_blade" and i == 0 else UI2.portrait_key(type_id, kin)
			tiles.append({ "key": key, "merc": _face_merc(type_id, kin) if key != "cursed" else null, "name": MercTypes.job_name(type_id), "line": L.t("ui2.origin.member_star", { "tier": MercTypes.TYPES[chosen["party"][i]]["tier"] }) if saved > 0 else L.t("ui2.origin.member_short", { "tier": type["tier"], "hp": hp }),
				"tip": L.t("ui2.origin.member_star_tip") if saved > 0 else (Backgrounds.background_name(background) if background != "" else "") })
	_draw_tiles(tiles)
	# 羊皮紙の上の字は縁取りなし（明るい紙の上で太って見えるため）
	for label in roster_layer.find_children("*", "Label", true, false):
		label.add_theme_constant_override("outline_size", 0)
		label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	if level_label != null:
		_refresh_level()


# 顔を描くための傭兵（その職のふつうの見た目）
func _face_merc(type_id: String, kin: String = "") -> Merc:
	if not MercTypes.TYPES.has(type_id):
		return null
	var merc:= Merc.new(type_id, "")
	if kin != "":
		merc.set_kin(kin)
	return merc


func _draw_tiles(tiles: Array) -> void:
	if tiles.is_empty():
		return
	var area_x:= 470.0
	var area_w:= roster_layer.size.x - area_x - 16
	var step:= area_w / tiles.size()
	var face:= minf(72.0, step - 18)
	for i in tiles.size():
		var tile: Dictionary = tiles[i]
		var cx:= area_x + step * (i + 0.5)
		var top:= 44.0
		# 傭兵の顔は、ゲームの中で使う傭兵の絵（戦闘と同じ絵）から
		var picture: Control = UI2.merc_face(tile["merc"], face) if tile.get("merc") is Merc else UI2.portrait(String(tile["key"]), face, String(tile["key"]) != "unknown")
		UI2.add(roster_layer, picture, cx - face / 2, top, face, face)
		if tile.has("mark"):
			var r:= face * 0.15
			var badge:= Control.new()
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			UI2.add(roster_layer, badge, cx + face * 0.5 - r * 1.6, top + face - r * 1.6, r * 2, r * 2)
			badge.draw.connect(func():
				badge.draw_circle(Vector2(r, r), r, UI2.PARCHMENT)
				badge.draw_arc(Vector2(r, r), r, 0, TAU, 24, UI2.INK, 2.0))
			UI2.add(badge, UI2.label(String(tile["mark"]), int(r * 1.3), UI2.INK, HORIZONTAL_ALIGNMENT_CENTER, true), 0, -2, r * 2, r * 2)
		var name_label:= UI2.label(String(tile["name"]), 15 if face >= 70 else 13, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		name_label.clip_text = true
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		UI2.add(roster_layer, name_label, cx - step / 2 + 2, top + face + 4, step - 4, 26)
		var line_label:= UI2.label(String(tile.get("line", "")), 12, UI2.INK_DIM, HORIZONTAL_ALIGNMENT_CENTER)
		line_label.clip_text = true
		line_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		UI2.add(roster_layer, line_label, cx - step / 2 + 2, top + face + 30, step - 4, 22)
		var tip:= String(tile.get("tip", ""))
		if tile.has("press"):
			var hit:= UI2.hit_area(roster_layer, cx - step / 2 + 4, top - 4, step - 8, face + 56, tile["press"])
			hit.name = "RosterSlot_%d" % i
			hit.tooltip_text = tip
		elif tip != "":
			picture.mouse_filter = Control.MOUSE_FILTER_PASS
			picture.tooltip_text = UI.glue(tip)


var level_effect: Label
var level_audience: PanelContainer
var level_audience_label: Label


func _refresh_level() -> void:
	level_label.text = str(difficulty)
	if level_audience != null:
		var who:= L.t("ui2.origin.audience_%d" % difficulty) if difficulty <= 1 else ""
		level_audience.visible = who != ""
		level_audience_label.text = who
		level_audience.reset_size()
		level_audience.position = Vector2(868 + extra_w - 12 - level_audience.size.x, (50 - level_audience.size.y) / 2.0)
		level_effect.size.x = 840 - (level_audience.size.x + 16 if who != "" else 0)
	if level_effect != null:
		if difficulty <= 0:
			level_effect.text = L.t("ui2.origin.level_effect_0")
		else:
			level_effect.text = L.t("ui2.origin.level_effect", { "n": difficulty, "rule": L.t(Run.DIFFICULTY_RULES[difficulty]), "more": difficulty - 1 if difficulty > 1 else 0 }) \
				+ (L.t("ui2.origin.level_effect_more", { "n": difficulty - 1 }) if difficulty > 1 else "")
	lower_button.disabled = difficulty <= 0
	raise_button.disabled = difficulty >= Records.selectable_difficulty()
	var milestone: bool = Run.is_milestone(difficulty)
	level_label.add_theme_color_override("font_color", Run.MILESTONE_COLORS[Run.MILESTONES[difficulty]].lightened(0.15) if milestone else UI2.GOLD_TEXT)
	level_label.tooltip_text = rules_text(difficulty)
	if difficulty <= Records.FREE_DIFFICULTY:
		level_label.tooltip_text = L.t("setup.audience.%d" % difficulty) + "\n" + level_label.tooltip_text


# ---------------------------------------------------------------- そのほかの設定

func open_other() -> void:
	var box:= _open_popup("OtherPopup", L.t("ui2.origin.other_head"), "")
	var level_line:= UI.make_label(L.t("setup.difficulty", { "level": difficulty }) + "　" + (L.t("setup.standard") if difficulty == 0 else L.t("setup.added_rule", { "rule": L.t(Run.DIFFICULTY_RULES[difficulty]) })), 16)
	level_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	level_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	level_line.custom_minimum_size.x = 800
	box.add_child(level_line)
	if difficulty > 1:
		var rules:= _make_popup_button("RulesButton", open_rules)
		rules.text = L.t("setup.earlier_rules", { "count": maxi(difficulty - 1, 0) })
		box.add_child(rules)
	if Records.selectable_difficulty() < Records.MAX_DIFFICULTY:
		var next_line:= UI.make_label(L.t("setup.next_level", { "level": Records.selectable_difficulty(), "next": Records.selectable_difficulty() + 1 }), 14)
		next_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		next_line.add_theme_color_override("font_color", SUB_COLOR)
		box.add_child(next_line)
	var gap:= Control.new()
	gap.custom_minimum_size.y = 8
	box.add_child(gap)
	if Records.vows_open():
		vows_button = _make_popup_button("VowsButton", open_vows)
		box.add_child(vows_button)
	helps_button = _make_popup_button("HelpsButton", open_helps)
	box.add_child(helps_button)
	if Wager.shown():
		bet_button = _make_popup_button("BetButton", open_bet)
		box.add_child(bet_button)
	if HEARTH_PICK and not Records.hearth_entries().is_empty():
		hearth_button = _make_popup_button("HearthButton", open_hearth_pick)
		box.add_child(hearth_button)
	help_note = UI.make_label("", 14)
	help_note.name = "FameNote"
	help_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	help_note.add_theme_color_override("font_color", GOLD_COLOR)
	box.add_child(help_note)
	var possible:= UI.make_label(_possible_text(), 14)
	possible.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	possible.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	possible.custom_minimum_size.x = 800
	possible.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(possible)
	_refresh_help_note()


# まだ開いていない出自では出発しない（見るだけ）
func depart() -> void:
	if not Origins.is_unlocked(origin):
		return
	super.depart()


# スタートから来て、はじめて「遠征に出る」を押したとき：ロッテが下の台詞の枠で話す（押すたびに次、最後で閉じる）
func _lotte_intro() -> void:
	if not LotteTalk.expedition_intro:
		return
	LotteTalk.expedition_intro = false
	LotteTalk.elder_intro = true
	# 団選びのロッテの案内も、1回見たら出さない
	if RecruitData.guide_seen("origin_arrival"):
		return
	RecruitData.see_guide("origin_arrival")
	LotteGuide.show(self, Array(L.t("ui2.origin.arrival").split("／")), depart_button, L.t("ui2.guide.press_depart"))
