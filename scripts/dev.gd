class_name Dev
extends RefCounted








static var build_override:= -1



static func available() -> bool:
	if build_override >= 0:
		return build_override == 1


	return OS.has_feature("editor") or tester() or Settings.dev_mode


# タイトルの版の表示を続けて 5回押したとき。この起動のあいだ、開発者モードを選べるようにする。
static func unlock_tester() -> void:
	_tester = 1


# テスター用。書き出した版でも、起動の仕方で開発者（デバッグ）モードを選べるようにする。
#   ブラウザ版: アドレスの末尾に ?debug を付けて開く（例: index.html?debug）
#   PC 版: 起動の引数に --debug を付ける
static var _tester:= -1


static func tester() -> bool:
	if _tester < 0:
		var on:= OS.get_cmdline_user_args().has("--debug") or OS.get_cmdline_args().has("--debug")
		if not on and OS.has_feature("web"):
			# ブラウザからは数（1.0 / 0.0）で返ってくる。
			var found = JavaScriptBridge.eval("new URLSearchParams(window.location.search).has('debug') ? 1 : 0", true)
			on = (found is float or found is int) and found > 0.5
		_tester = 1 if on else 0
		if on:
			print("Debug mode is available (tester start).")
	return _tester == 1



static func active() -> bool:
	return available() and (Settings.dev_mode or Run.dev_run)



static func set_mode(on: bool) -> void:
	if not available():
		return
	# 開発者モードは管理者モードと同じ。管理者モードの側から切り替える（セーブの置き場所も変わる）
	if Admin.on != on and not Admin.syncing:
		Admin.set_on(on)
		return
	Settings.dev_mode = on
	Settings.save()
	if on:
		Records.unlock_everything()
	else:
		Records.drop_dev_changes()



static func free_merit() -> bool:
	return active()





# 開発者コマンド専用のタブ。押すと一覧が開き、閉じるまで開いたまま（押すたびに効く）。
# entries: [[文字, Callable], ...]。Callable が無い（null）ものは見出しになる。
static func make_fold(entries: Array, font_size: int = 14) -> Button:
	var toggle:= Button.new()
	toggle.name = "DevFold"
	toggle.text = L.t("dev.fold")
	toggle.tooltip_text = L.t("dev.fold_tip")
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.toggle_mode = true
	toggle.add_theme_font_size_override("font_size", UI.fs(font_size))
	toggle.add_theme_color_override("font_color", MARK_COLOR)
	toggle.add_theme_color_override("font_pressed_color", MARK_COLOR)

	var panel:= PanelContainer.new()
	panel.name = "DevTab"
	panel.top_level = true
	panel.z_index = 3000
	panel.visible = false
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _panel_style())
	var outer:= VBoxContainer.new()
	outer.add_theme_constant_override("separation", 4)
	panel.add_child(outer)
	var head_row:= HBoxContainer.new()
	outer.add_child(head_row)
	var head:= UI.make_label(L.t("dev.tab.title"), 16)
	head.add_theme_color_override("font_color", MARK_COLOR)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_row.add_child(head)
	var close:= Button.new()
	close.text = "✕"
	close.focus_mode = Control.FOCUS_NONE
	close.tooltip_text = L.t("dev.tab.close")
	close.pressed.connect(func():
		toggle.button_pressed = false)
	head_row.add_child(close)
	var note:= UI.make_label(L.t("dev.tab.note"), 12)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 300
	outer.add_child(note)
	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	var last_label:= UI.make_label("", 12)
	last_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	last_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	last_label.custom_minimum_size.x = 300
	outer.add_child(last_label)
	for entry in entries:
		if entry.size() < 2 or entry[1] == null:
			var section:= UI.make_label(String(entry[0]), 13)
			section.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			section.add_theme_color_override("font_color", MARK_COLOR.darkened(0.15))
			box.add_child(section)
			continue
		var button:= Button.new()
		button.text = entry[0]
		button.name = "Dev_%d" % box.get_child_count()
		button.focus_mode = Control.FOCUS_NONE
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", UI.fs(14))
		var action: Callable = entry[1]
		var count:= [0]
		button.pressed.connect(func():
			# 一覧は閉じない。続けて押せば、そのたびに効く。
			count[0] += 1
			last_label.text = L.t("dev.tab.done", { "name": String(entry[0]), "n": count[0] })
			action.call())
		box.add_child(button)
	toggle.add_child(panel)
	var place:= func():
		var rect:= toggle.get_global_rect()
		var view: Vector2 = toggle.get_viewport_rect().size
		var want: Vector2 = outer.get_combined_minimum_size() + Vector2(16, 16)
		want.x = maxf(want.x, box.get_combined_minimum_size().x + 30.0)
		var height: float = minf(box.get_combined_minimum_size().y + outer.get_combined_minimum_size().y + 24.0, view.y * 0.8)
		panel.size = Vector2(want.x, height)
		var x: float = clampf(rect.position.x + rect.size.x - want.x, 0.0, maxf(view.x - want.x, 0.0))
		var y: float = rect.position.y + rect.size.y + 2.0
		if y + height > view.y:
			y = maxf(view.y - height, 0.0)
		panel.global_position = Vector2(x, y)
	toggle.toggled.connect(func(on: bool):
		tab_open = on
		panel.visible = on
		if on:
			place.call.call_deferred())
	# 巻き戻しなどで画面を開き直しても、タブは開いたままにする。
	if tab_open:
		toggle.ready.connect(func():
			await toggle.get_tree().process_frame
			if is_instance_valid(toggle) and tab_open:
				toggle.button_pressed = true
				panel.visible = true
				place.call())
	return toggle


static var tab_open:= false



static func picker(host: Node, title: String, items: Array, on_pick: Callable) -> PopupPanel:
	var popup:= PopupPanel.new()
	popup.name = "DevPicker"
	popup.add_theme_stylebox_override("panel", _panel_style())
	var box:= VBoxContainer.new()
	box.custom_minimum_size = Vector2(460, 470)
	box.add_theme_constant_override("separation", 4)
	popup.add_child(box)
	var head:= UI.make_label(title, 17)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(head)
	var filter:= LineEdit.new()
	filter.name = "Filter"
	filter.placeholder_text = L.t("dev.picker.filter")
	box.add_child(filter)
	var list:= ItemList.new()
	list.name = "List"
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(list)
	var note:= UI.make_label(L.t("dev.picker.hint"), 13)
	note.name = "Note"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.custom_minimum_size.x = 440
	note.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	box.add_child(note)
	var fill:= func(word: String):
		list.clear()
		for item in items:
			var shown:= "%s　(%s)" % [item[1], item[0]]
			if word == "" or shown.to_lower().contains(word.to_lower()):
				var at:= list.add_item(shown)
				list.set_item_metadata(at, item)
	fill.call("")
	filter.text_changed.connect(func(word: String): fill.call(word))
	list.item_activated.connect(func(at: int):
		var item: Array = list.get_item_metadata(at)
		on_pick.call(item[0])
		note.text = L.t("dev.picker.added", { "name": item[1] }))
	list.item_clicked.connect(func(at: int, _pos: Vector2, button: int):
		if button != MOUSE_BUTTON_LEFT:
			return
		var item: Array = list.get_item_metadata(at)
		on_pick.call(item[0])
		note.text = L.t("dev.picker.added", { "name": item[1] }))
	host.add_child(popup)
	popup.popup_centered(Vector2i(480, 500))
	filter.grab_focus.call_deferred()
	return popup



static func card_items() -> Array:
	var items: Array = []
	for file_name in DirAccess.get_files_at("res://cards"):
		var id:= file_name.trim_suffix(".remap").trim_suffix(".import")
		if id.get_extension() != "tres":
			continue
		id = id.get_basename()
		var data:= load(Paths.card_path(id)) as CardData
		if data != null and not items.any(func(one): return one[0] == id):
			items.append([id, data.shown_name()])
	items.sort_custom(func(a, b): return String(a[1]) < String(b[1]))
	return items



static func gear_items() -> Array:
	var items: Array = []
	for id in Equipment.ITEMS:
		items.append([id, Equipment.item_name(id)])
	return items



static func supply_items() -> Array:
	var items: Array = []
	for id in Supplies.SUPPLIES:
		items.append([id, Supplies.supply_name(id)])
	return items



const MARK_COLOR:= Color(1.0, 0.62, 0.3)



static func _panel_style() -> StyleBoxFlat:
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.147, 0.115, 0.09, 0.97)
	style.border_color = MARK_COLOR
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	return style
