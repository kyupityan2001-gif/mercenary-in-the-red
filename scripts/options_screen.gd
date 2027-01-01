class_name OptionsScreen
extends RefCounted
# オプション（12/16 の作り直し・案2）。
# 箱の窓をやめ、上の帯（お金・日当・歯車）は残したまま、その下を団長のテントの中にする。
# タブ：音・画面・速さ・案内・台詞。値は「音量の四角」「言葉を並べて選ぶ」「◀ 値 ▶」の3種類だけ。
# 説明の文は画面に出さず、カーソルを合わせたときの説明へ。

const BACKGROUND:= "res://images/backgrounds/bg_interior.png"
const GOLD:= Color(1.0, 0.82, 0.36)
const GOLD_LINE:= Color(0.86, 0.68, 0.3, 0.85)
const INK:= Color(0.93, 0.89, 0.8)
const DIM:= Color(0.62, 0.58, 0.52)
const RED:= Color(0.95, 0.45, 0.38)
const TABS:= ["sound", "screen", "text", "speed", "guide", "lines", "code"]
const LEFT:= 48.0
const LABEL_W:= 250.0

static var last_tab:= 0


static func open(host: Control, hover_sound: AudioStreamPlayer, on_close: Callable = Callable()) -> ColorRect:
	# もう開いているときに歯車をもう一度押したら、閉じる
	var open_now:= host.get_node_or_null("OptionsMenu")
	if open_now != null and not open_now.is_queued_for_deletion():
		if open_now.has_meta("close"):
			(open_now.get_meta("close") as Callable).call()
		else:
			open_now.queue_free()
		return null
	Sfx.play("open")
	var overlay:= ColorRect.new()
	overlay.name = "OptionsMenu"
	overlay.color = Color(0, 0, 0, 0)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 60
	host.add_child(overlay)
	# 上の帯（TopHeader）は見せたまま、その下だけを覆う
	var header: Control = host.find_child("TopHeader", true, false) as Control
	if header == null:
		header = host.find_child("TopBar", true, false) as Control
	var top:= 0.0
	if header != null and header.is_visible_in_tree():
		top = header.get_global_rect().end.y
		header.z_index = maxi(header.z_index, 61)
	overlay.offset_top = top
	if hover_sound == null:
		hover_sound = UI.make_hover_sound()
		overlay.add_child(hover_sound)

	var back:= TextureRect.new()
	back.name = "Tent"
	back.texture = load(BACKGROUND)
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(back)
	# 左側を暗くして、字を読みやすくする
	var shade:= Control.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(shade)
	shade.draw.connect(func():
		var w:= shade.size.x
		var h:= shade.size.y
		shade.draw_rect(Rect2(0, 0, w, h), Color(0, 0, 0, 0.35))
		var steps:= 24
		for i in steps:
			var x0:= w * 0.62 * i / steps
			var alpha:= 0.5 * (1.0 - float(i) / steps)
			shade.draw_rect(Rect2(x0, 0, w * 0.62 / steps + 1, h), Color(0, 0, 0, alpha)))
	shade.resized.connect(shade.queue_redraw)

	var view: Vector2 = host.get_viewport_rect().size - Vector2(0, top)
	var title:= _text(L.t("ui.options.title"), 30, INK)
	UI.use_title_font(title)
	_place(overlay, title, LEFT, 14)

	var state:= { "tab": clampi(last_tab, 0, TABS.size() - 1) }
	var from_title: bool = _script_path(host).ends_with("title.gd")

	# 題の右：新UI と 旧UI の切り替え（目立つ金の枠）。切り替えは次の画面から効く（タイトルではすぐ）
	var ui_switch:= _link(L.t("ui.options.to_old_ui") if not Settings.old_ui else L.t("ui.options.to_new_ui"), 20, GOLD, hover_sound)
	_box(ui_switch, 18)
	ui_switch.name = "UiSwitch"
	ui_switch.tooltip_text = L.t("ui.options.ui_switch_tip")
	title.reset_size()
	_place(overlay, ui_switch, LEFT + title.size.x + 28, 12)
	var ui_note:= _text(L.t("ui.options.ui_switch_next"), 14, DIM)
	ui_note.visible = false
	_place(overlay, ui_note, LEFT + title.size.x + 28, 58)
	ui_switch.pressed.connect(func():
		Settings.old_ui = not Settings.old_ui
		Settings.save()
		ui_switch.text = L.t("ui.options.to_old_ui") if not Settings.old_ui else L.t("ui.options.to_new_ui")
		if from_title:
			host.get_tree().change_scene_to_file("res://title.tscn")
		else:
			ui_note.visible = true)

	# 右上：言語。上に小さく「言語 / Language」、下に大きく言語の名前を並べ、選んでいる方を金字＋金の下線
	if L.english_enabled():
		var lang_row:= HBoxContainer.new()
		lang_row.name = "LanguageRow"
		lang_row.add_theme_constant_override("separation", 26)
		for code in L.LANGS:
			var pick:= _link(L.t("ui.lang." + code), 24, INK, hover_sound)
			pick.name = "Language_" + code
			UI.use_title_font(pick)
			_mark(pick, code == L.lang)
			pick.pressed.connect(func(): OptionsMenu._switch_language(overlay, host, code, on_close))
			lang_row.add_child(pick)
		overlay.add_child(lang_row)
		lang_row.reset_size()
		var right_x:= view.x - 48.0
		lang_row.position = Vector2(right_x - lang_row.size.x, 46)
		var head:= _text(L.t("ui.options.language_head"), 14, DIM)
		overlay.add_child(head)
		head.reset_size()
		head.position = Vector2(right_x - head.size.x, 22)

	# タブ（野営の 団／装備／仕込み と同じ形）
	var tabs:= HBoxContainer.new()
	tabs.name = "OptionTabs"
	tabs.add_theme_constant_override("separation", 30)
	_place(overlay, tabs, LEFT, 62)
	var tab_line:= Control.new()
	tab_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(overlay, tab_line, LEFT - 4, 104, 600, 2)
	tab_line.draw.connect(func(): tab_line.draw_line(Vector2(0, 1), Vector2(600, 1), GOLD_LINE, 1.0))

	var pages:= Control.new()
	pages.name = "Pages"
	pages.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(overlay, pages, LEFT, 124, 780, maxf(view.y - 124 - 80, 200))
	var tab_buttons: Array = []
	for i in TABS.size():
		var tab:= _link(L.t("ui.options.tab." + TABS[i]), 24, INK, hover_sound)
		tab.name = "Tab_" + TABS[i]
		tabs.add_child(tab)
		tab_buttons.append(tab)
	var show_tab:= func(index: int) -> void:
		state["tab"] = index
		last_tab = index
		for i in tab_buttons.size():
			_mark(tab_buttons[i], i == index)
		for child in pages.get_children():
			pages.remove_child(child)
			child.queue_free()
		var box:= VBoxContainer.new()
		box.name = "Page_" + TABS[index]
		box.add_theme_constant_override("separation", 8)
		pages.add_child(box)
		_fill(TABS[index], box, host, hover_sound)
	for i in tab_buttons.size():
		tab_buttons[i].pressed.connect(func(): show_tab.call(i))
	show_tab.call(state["tab"])

	# 画面ごとの追加（戦闘の「記録」「退却」など）は、右の列に入る
	var extra:= VBoxContainer.new()
	extra.name = "Box"
	extra.add_theme_constant_override("separation", 8)
	_place(overlay, extra, minf(view.x - 420, 840), 118, 380, 0)

	# 下の左：用語・図鑑・操作、タイトルへ・あきらめる
	var foot:= HBoxContainer.new()
	foot.name = "FootLeft"
	foot.add_theme_constant_override("separation", 22)
	_place(overlay, foot, LEFT, view.y - 64)
	var glossary:= _link(L.t("ui.options.glossary_short"), 22, INK, hover_sound)
	_box(glossary)
	glossary.name = "GlossaryButton"
	glossary.pressed.connect(func(): Glossary.open(host, hover_sound))
	foot.add_child(glossary)
	if not from_title:
		var codex:= _link(L.t("ui.options.codex_short"), 22, INK, hover_sound)
		_box(codex)
		codex.name = "CodexButton"
		codex.pressed.connect(func(): OptionsMenu.Codex.open_overlay(host))
		foot.add_child(codex)
	if not Settings.touch_mode():
		var keys:= _link(L.t("ui.options.keys_short"), 22, INK, hover_sound)
		_box(keys)
		keys.name = "KeysButton"
		keys.pressed.connect(func(): Guide.open_keys(host, hover_sound))
		foot.add_child(keys)
	var gap:= Control.new()
	gap.custom_minimum_size.x = 8
	foot.add_child(gap)
	_add_exits(foot, overlay, host, hover_sound)
	# 下の左の列が「戻る」にかかるときは、間を詰めて小さくする
	var room: float = view.x - 290 - 16 - LEFT
	(func():
		await (Engine.get_main_loop() as SceneTree).process_frame
		if not is_instance_valid(foot):
			return
		var need: float = foot.get_combined_minimum_size().x
		if need > room:
			foot.add_theme_constant_override("separation", 8)
			need = foot.get_combined_minimum_size().x
			if need > room:
				foot.pivot_offset = Vector2(0, foot.size.y)
				foot.scale = Vector2.ONE * (room / need)).call()

	# 下の右：戻る（野営の「出発」と同じ形。上下に金の線）
	var close_box:= Control.new()
	close_box.name = "BackBox"
	_place(overlay, close_box, view.x - 290, view.y - 80, 250, 62)
	close_box.draw.connect(func():
		close_box.draw_line(Vector2(0, 2), Vector2(250, 2), GOLD_LINE, 1.5)
		close_box.draw_line(Vector2(0, 60), Vector2(250, 60), GOLD_LINE, 1.5))
	var close:= _link(L.t("ui.options.back"), 28, INK, hover_sound)
	_box(close)
	close.name = "CloseOptions"
	UI.use_title_font(close)
	close.custom_minimum_size = Vector2(250, 58)
	close.alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_box.add_child(close)
	close.position = Vector2(0, 2)
	var do_close:= func() -> void:
		if not is_instance_valid(overlay):
			return
		Settings.save()
		if header != null and is_instance_valid(header):
			header.z_index = 0
		overlay.queue_free()
		if on_close.is_valid():
			on_close.call()
	close.pressed.connect(do_close)
	overlay.set_meta("close", do_close)
	# Esc でも戻る
	var esc:= EscCloser.new()
	esc.on_escape = do_close
	overlay.add_child(esc)
	return overlay


# ---------------------------------------------------------------- 中身

static func _fill(tab: String, box: VBoxContainer, host: Control, hover: AudioStreamPlayer) -> void:
	match tab:
		"sound":
			_fill_sound(box, host, hover)
		"screen":
			_fill_screen(box, host, hover)
		"speed":
			_fill_speed(box, host, hover)
		"guide":
			_fill_guide(box, host, hover)
		"lines":
			_fill_lines(box, host, hover)
		"text":
			_fill_text(box, host, hover)
		"code":
			_fill_code(box, host, hover)


# コード：パスコードを入れると、条件をまとめて開放する（PassCodes）
static func _fill_code(box: VBoxContainer, _host: Control, hover: AudioStreamPlayer) -> void:
	var row:= _row(box, "code.label")
	var field:= LineEdit.new()
	field.name = "CodeField"
	field.custom_minimum_size = Vector2(240, 36)
	field.add_theme_font_size_override("font_size", 18)
	row.add_child(field)
	var enter:= _link(L.t("code.enter"), 17, INK, hover)
	enter.name = "CodeEnter"
	_box(enter)
	row.add_child(enter)
	var result:= _text("", 16, GOLD)
	result.name = "CodeResult"
	box.add_child(result)
	var send:= func(_t = ""):
		var key:= PassCodes.enter(field.text)
		result.text = L.t(key)
		result.add_theme_color_override("font_color", GOLD if key != "code.wrong" else Color(1.0, 0.5, 0.45))
		if key != "code.wrong":
			field.text = ""
			Sfx.play("open")
	enter.pressed.connect(send)
	field.text_submitted.connect(send)


# 文字の大きさ：全体・UI・カード・上の列・下側・オプション（いまの大きさが 100%、大きくだけできる）
static func _fill_text(box: VBoxContainer, host: Control, hover: AudioStreamPlayer) -> void:
	var names: Array = Settings.TEXT_STEPS.map(func(p): return "%d%%" % p)
	for area in Settings.TEXT_AREAS:
		var now: int = Settings.TEXT_STEPS.find(int(Settings.text_scale.get(area, 100)))
		var key: String = area
		_cycle_row(box, "ui.options.text." + area, names, maxi(now, 0), func(i):
			Settings.text_scale[key] = int(Settings.TEXT_STEPS[i])
			Settings.save()
			TextScale.refresh_all(), hover, "ui.options.text." + area + "_tip")
	_more_link(box, "ui.options.text.reset", func():
		for area in Settings.TEXT_AREAS:
			Settings.text_scale[area] = 100
		Settings.save()
		for child in box.get_children():
			box.remove_child(child)
			child.queue_free()
		_fill_text(box, host, hover)
		TextScale.refresh_all(), hover)
	# 使っている字の名前（タイトル画面からここへ移した）
	_space(box)
	var credit:= _text(UI.font_credit(), 14, DIM)
	credit.name = "FontCredit"
	credit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	credit.custom_minimum_size.x = 760
	box.add_child(credit)


static func _fill_sound(box: VBoxContainer, host: Control, hover: AudioStreamPlayer) -> void:
	_volume_row(box, "ui.options.row.master", "master_volume", hover)
	_volume_row(box, "ui.options.row.sfx", "volume", hover)
	_volume_row(box, "ui.options.row.music", "music_volume", hover)
	_space(box)
	_choice_row(box, "ui.options.row.hit_sound", ["ui.options.sfx_recorded", "ui.options.sfx_synth"], 0 if Settings.sfx_recorded else 1,
		func(i): Settings.sfx_recorded = i == 0, hover, "ui.options.sfx_source_tip")
	_choice_row(box, "ui.options.row.unfocused", ["ui.options.word.show", "ui.options.word.hide"], 1 if Settings.mute_unfocused else 0,
		func(i): Settings.mute_unfocused = i == 1, hover)
	_more_link(box, "ui.options.sound_bench_link", func(): HitSounds.open_bench(host, hover), hover)

static func _fill_screen(box: VBoxContainer, host: Control, hover: AudioStreamPlayer) -> void:
	# 画面のタブは全部プルダウン
	var web:= OS.has_feature("web")
	var sizes: Array = Settings.window_choices()
	var size_names: Array = sizes.map(func(i): return L.t("ui.options.window_fit") if Settings.WINDOW_SIZES[i] == Vector2i.ZERO else Settings.WINDOW_SIZE_NAMES[i])
	_dropdown_row(box, "ui.options.web_size" if web else "ui.options.window_size", size_names, maxi(sizes.find(Settings.web_size if web else Settings.window_size), 0),
		func(i):
			if web:
				Settings.web_size = sizes[i]
			else:
				Settings.window_size = sizes[i], "ui.options.web_size_tip" if web else "")
	var shapes: Array = Array(Settings.SCREEN_SHAPE_KEYS).map(func(key): return L.t("ui.options.shape." + key))
	_dropdown_row(box, "ui.options.screen_shape", shapes, Settings.screen_shape, func(i): Settings.screen_shape = i, "ui.options.screen_shape_tip")
	var scales: Array = Array(Settings.GAME_SCALES)
	_dropdown_row(box, "ui.options.row.scale", scales.map(func(p): return "%d%%" % p), maxi(scales.find(Settings.game_scale), 0),
		func(i): Settings.game_scale = scales[i], "ui.options.game_scale_tip")
	var do_dont: Array = [L.t("ui.options.word.do"), L.t("ui.options.word.dont")]
	var show_hide: Array = [L.t("ui.options.word.show"), L.t("ui.options.word.hide")]
	if not web:
		_dropdown_row(box, "ui.options.row.fullscreen", do_dont, 0 if Settings.fullscreen else 1, func(i): Settings.fullscreen = i == 0)
	_space(box)
	for entry in [["ui.options.row.shake", "screen_shake", do_dont, ""], ["ui.options.row.background_motion", "background_motion", show_hide, ""],
			["ui.options.row.card_fx", "card_fx", show_hide, ""], ["ui.options.row.light_mode", "light_mode", do_dont, "ui.options.light_mode"]]:
		var key: String = entry[1]
		_dropdown_row(box, String(entry[0]), entry[2], 0 if OptionsMenu._setting(key) else 1, func(i): OptionsMenu._set_setting(key, i == 0), String(entry[3]))
	if L.lang == L.SOURCE:
		var fonts: Array = UI.TITLE_FONTS.keys()
		var picker: OptionButton = _dropdown_row(box, "ui.options.row.title_font", fonts.map(func(id): return L.t("font." + id)), maxi(fonts.find(UI.title_choice), 0),
			func(i): UI.set_title_choice(fonts[i], box.get_tree()))
		picker.add_theme_font_override("font", UI.title_font(UI.title_choice))
		picker.item_selected.connect(func(i): picker.add_theme_font_override("font", UI.title_font(fonts[i])))


# プルダウン（暗い地に金の細い枠）。選ぶとすぐ反映して保存
static func _dropdown_row(box: VBoxContainer, label_key: String, names: Array, chosen: int, on_pick: Callable, tip_key: String = "") -> OptionButton:
	var row:= _row(box, label_key, tip_key)
	var pick:= OptionButton.new()
	pick.name = "Dropdown"
	pick.focus_mode = Control.FOCUS_NONE
	pick.fit_to_longest_item = true
	pick.custom_minimum_size = Vector2(260, 38)
	pick.set_meta(UI.SMALL_OK, "オプションのプルダウン")
	pick.add_theme_font_size_override("font_size", 19)
	pick.add_theme_color_override("font_color", INK)
	pick.add_theme_color_override("font_hover_color", GOLD)
	for state in ["normal", "hover", "pressed", "focus"]:
		var frame: StyleBoxFlat = GameFrame.button_style(state if state != "focus" else "normal")
		frame.content_margin_left = 12
		frame.content_margin_right = 10
		frame.content_margin_top = 3
		frame.content_margin_bottom = 5
		pick.add_theme_stylebox_override(state, frame)
	for name in names:
		pick.add_item(String(name))
	pick.select(clampi(chosen, 0, maxi(names.size() - 1, 0)))
	var popup:= pick.get_popup()
	popup.add_theme_font_size_override("font_size", 19)
	pick.item_selected.connect(func(i: int):
		on_pick.call(i)
		Settings.apply()
		Settings.save())
	row.add_child(pick)
	return pick

static func _fill_speed(box: VBoxContainer, host: Control, hover: AudioStreamPlayer) -> void:
	_choice_row(box, "ui.options.row.effects", ["ui.options.word.normal", "ui.options.word.fast", "ui.options.word.very_fast"],
		2 if Settings.very_fast else (1 if Settings.fast_effects else 0),
		func(i):
			Settings.fast_effects = i == 1
			Settings.very_fast = i == 2, hover)
	_choice_row(box, "ui.options.row.ghost_speed", ["ui.options.word.normal", "ui.options.word.fast", "ui.options.word.very_fast"],
		clampi(Settings.ghost_speed, 0, 2), func(i): Settings.ghost_speed = i, hover)
	_choice_row(box, "ui.options.row.boss_intro", ["ui.options.word.first_only", "ui.options.word.every_time"], 1 if Settings.boss_intro_always else 0,
		func(i): Settings.boss_intro_always = i == 1, hover)
	_space(box)
	_toggle_row(box, "ui.options.row.confirm_end_turn", "confirm_end_turn", ["ui.options.word.do", "ui.options.word.dont"], hover)
	_toggle_row(box, "ui.options.row.auto_repair", "auto_repair", ["ui.options.word.do", "ui.options.word.dont"], hover)

static func _fill_guide(box: VBoxContainer, host: Control, hover: AudioStreamPlayer) -> void:
	_choice_row(box, "ui.options.row.guide", ["ui.options.word.show", "ui.options.word.hide"], 0 if Settings.show_guide else 1,
		func(i): Settings.show_guide = i == 0, hover, "ui.options.show_guide_tip")
	_choice_row(box, "ui.options.row.guide_text", ["ui.options.word.always", "ui.options.word.first_only", "ui.options.word.hide"],
		clampi(Settings.guide_text, 0, 2), func(i): Settings.guide_text = i, hover, "ui.options.guide_text_tip")
	_choice_row(box, "ui.options.row.tip_mode", ["ui.options.word.wait", "ui.options.word.now", "ui.options.word.right_click"],
		clampi(Settings.tip_mode, 0, 2), func(i): Settings.tip_mode = i, hover, "ui.options.tip_mode_tip")
	_space(box)
	_toggle_row(box, "ui.options.row.card_detail", "card_detail", ["ui.options.word.show", "ui.options.word.hide"], hover)
	_toggle_row(box, "ui.options.row.card_terms", "card_term_notes", ["ui.options.word.show", "ui.options.word.hide"], hover)
	_toggle_row(box, "ui.options.row.card_formula", "card_formula", ["ui.options.word.show", "ui.options.word.hide"], hover, "ui.options.card_formula_tip")
	var again:= _more_link(box, "ui.options.reset_guide_link", Callable(), hover)
	again.pressed.connect(func():
		Guide.reset()
		Settings.reset_guide_text()
		Settings.save()
		again.text = L.t("ui.options.reset_guide_done"))

static func _fill_lines(box: VBoxContainer, host: Control, hover: AudioStreamPlayer) -> void:
	_choice_row(box, "ui.options.row.narration", ["ui.options.word.show", "ui.options.word.hide"], 1 if Settings.skip_narration else 0,
		func(i): Settings.skip_narration = i == 1, hover)
	_choice_row(box, "ui.options.row.merc_lines", ["ui.options.word.show", "ui.options.word.hide"], 1 if Settings.skip_merc_lines else 0,
		func(i): Settings.skip_merc_lines = i == 1, hover)
	_toggle_row(box, "ui.options.row.shouts", "shouts", ["ui.options.word.show", "ui.options.word.hide"], hover)
	_choice_row(box, "ui.options.row.battle_lines", ["ui.options.word.more", "ui.options.word.normal", "ui.options.word.less", "ui.options.word.none"],
		Chatter.level(), func(i): Settings.battle_lines = i, hover, "ui.options.battle_lines_tip")




# 下の左の「タイトルへ」「あきらめる」（2度押しで確かめる）
static func _add_exits(foot: HBoxContainer, overlay: Control, host: Control, hover: AudioStreamPlayer) -> void:
	var host_path:= _script_path(host)
	var in_run: bool = not host_path.ends_with("title.gd")
	if not in_run:
		# スタート画面：記録をすべて消す（3度押しで確かめる。中身はスタート画面の処理）
		if host.has_method("_on_erase_pressed"):
			var erase:= _link(L.t("ui.options.erase"), 19, RED, hover)
			_box(erase)
			erase.name = "EraseRecords"
			erase.pressed.connect(func():
				host._on_erase_pressed()
				erase.text = String(host.erase_button.text))
			foot.add_child(erase)
		return
	var to_title:= _link(L.t("ui.options.to_title_short"), 19, DIM, hover)
	_box(to_title)
	to_title.name = "ToTitle"
	to_title.tooltip_text = L.t("ui.options.to_title_tip")
	_twice(to_title, L.t("ui.options.to_title_confirm"), func():
		Settings.save()
		SceneSwap.go(host.get_tree(), UI.TITLE_SCENE))
	foot.add_child(to_title)
	var expedition: bool = not host_path.contains("/ui2/")
	var contract: Variant = host.get("contract")
	var bet_battle: bool = contract is Dictionary and (contract as Dictionary).has("bet2") and not bool(host.get("battle_over"))
	if expedition or bet_battle:
		var give_up:= _link(L.t("ui.options.give_up_short_bet" if bet_battle else "ui.options.give_up_short"), 19, RED, hover)
		_box(give_up)
		give_up.name = "GiveUp"
		give_up.tooltip_text = L.t("ui.options.give_up_bet_note" if bet_battle else "ui.options.give_up_note")
		_twice(give_up, L.t("ui.options.give_up_bet_confirm" if bet_battle else "ui.options.give_up_confirm"), func():
			Settings.save()
			if bet_battle:
				overlay.queue_free()
				if host.has_method("give_up_bet"):
					host.give_up_bet()
				return
			OptionsMenu.show_given_up(overlay, OptionsMenu.give_up()))
		foot.add_child(give_up)
	# 賭け試合の挑戦（12勝か3敗まで）をここで終える
	var bet_fight_now: bool = contract is Dictionary and (contract as Dictionary).has("bet2") and not bool((contract as Dictionary)["bet2"].get("friend", false))
	if BetData.in_run() and (host_path.ends_with("bet_screen.gd") or bet_fight_now):
		var quit:= _link(L.t("ui.options.quit_bet"), 19, RED, hover)
		_box(quit)
		quit.name = "QuitBet"
		quit.tooltip_text = L.t("ui.options.quit_bet_note", { "w": BetData.wins(), "l": BetData.losses(), "gold": int(BetData.run().get("earned", 0)) })
		_twice(quit, L.t("ui.options.quit_bet_confirm"), func():
			Settings.save()
			overlay.queue_free()
			BetFight.quit_challenge(host))
		foot.add_child(quit)
	if Dev.available():
		var unlock:= _link(L.t("ui.options.dev_unlock_short"), 19, DIM, hover)
		_box(unlock)
		unlock.name = "UnlockAll"
		unlock.pressed.connect(func():
			Records.unlock_everything()
			unlock.text = L.t("ui.options.dev_unlocked"))
		# 開発者の「すべて解放」は、下の列ではなく右の列に置く（下の列のボタンと重ならないように）
		var side: Node = overlay.find_child("Box", true, false)
		(side if side != null else foot).add_child(unlock)


static func _twice(button: Button, ask: String, then: Callable) -> void:
	var asked:= { "yes": false }
	button.pressed.connect(func():
		if not asked["yes"]:
			asked["yes"] = true
			button.text = ask
			return
		then.call())


# ---------------------------------------------------------------- 行の作り

static func _row(box: VBoxContainer, label_key: String, tip_key: String = "") -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.custom_minimum_size.y = 38
	box.add_child(row)
	var label:= _text(L.t(label_key), 21, INK)
	label.custom_minimum_size.x = LABEL_W
	if tip_key != "":
		label.tooltip_text = L.t(tip_key)
		label.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(label)
	return row


static func _space(box: VBoxContainer) -> void:
	var gap:= Control.new()
	gap.custom_minimum_size.y = 6
	box.add_child(gap)


# 言葉を横に並べて選ぶ。選んでいる方は金字＋金の下線
static func _choice_row(box: VBoxContainer, label_key: String, words: Array, chosen: int, on_pick: Callable, hover: AudioStreamPlayer, tip_key: String = "") -> HBoxContainer:
	var row:= _row(box, label_key, tip_key)
	var list:= HBoxContainer.new()
	list.add_theme_constant_override("separation", 28)
	row.add_child(list)
	var buttons: Array = []
	for i in words.size():
		var word:= _link(L.t(words[i]), 20, INK, hover)
		word.name = "Pick_%d" % i
		list.add_child(word)
		buttons.append(word)
	var show:= func(index: int) -> void:
		for i in buttons.size():
			_mark(buttons[i], i == index)
	for i in buttons.size():
		buttons[i].pressed.connect(func():
			on_pick.call(i)
			show.call(i)
			Settings.apply()
			Settings.save())
	show.call(chosen)
	return row


static func _toggle_row(box: VBoxContainer, label_key: String, key: String, words: Array, hover: AudioStreamPlayer, tip_key: String = "") -> HBoxContainer:
	return _choice_row(box, label_key, words, 0 if OptionsMenu._setting(key) else 1, func(i): OptionsMenu._set_setting(key, i == 0), hover, tip_key)


# ◀ 値 ▶ で切り替える
static func _cycle_row(box: VBoxContainer, label_key: String, names: Array, chosen: int, on_pick: Callable, hover: AudioStreamPlayer, tip_key: String = "") -> HBoxContainer:
	var row:= _row(box, label_key, tip_key)
	var state:= { "i": clampi(chosen, 0, maxi(names.size() - 1, 0)) }
	var left:= _link("◀", 20, GOLD, hover)
	var value:= _text(String(names[state["i"]]) if not names.is_empty() else "", 20, INK)
	value.custom_minimum_size.x = 130
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var right:= _link("▶", 20, GOLD, hover)
	row.add_child(left)
	row.add_child(value)
	row.add_child(right)
	var step:= func(by: int) -> void:
		if names.is_empty():
			return
		state["i"] = posmod(int(state["i"]) + by, names.size())
		value.text = String(names[state["i"]])
		on_pick.call(state["i"])
		Settings.apply()
		Settings.save()
	left.pressed.connect(func(): step.call(-1))
	right.pressed.connect(func(): step.call(1))
	return row


# 音量：金の四角10個（1つ=10）＋数字。押した所まで埋まる
static func _volume_row(box: VBoxContainer, label_key: String, key: String, hover: AudioStreamPlayer) -> HBoxContainer:
	var row:= _row(box, label_key)
	var bar:= Control.new()
	bar.name = "Volume_" + key
	bar.custom_minimum_size = Vector2(230, 32)
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	bar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.add_child(bar)
	var number:= _text(str(OptionsMenu._setting(key)), 20, INK)
	number.custom_minimum_size.x = 40
	row.add_child(number)
	bar.draw.connect(func():
		var level: int = int(OptionsMenu._setting(key))
		for i in 10:
			var filled: bool = level >= (i + 1) * 10
			var rect:= Rect2(i * 23.0, 8, 16, 16)
			bar.draw_rect(rect, GOLD if filled else Color(0.3, 0.27, 0.22, 0.9)))
	bar.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var step: int = clampi(int(event.position.x / 23.0) + 1, 0, 10)
			var now: int = int(OptionsMenu._setting(key))
			# いちばん左の1つ目をもう一度押すと 0
			var value: int = 0 if step == 1 and now == 10 else step * 10
			OptionsMenu._set_setting(key, value)
			Settings.apply()
			Settings.save()
			number.text = str(value)
			bar.queue_redraw()
			if key == "volume" and hover != null:
				hover.play())
	return row


static func _more_link(box: VBoxContainer, key: String, on_press: Callable, hover: AudioStreamPlayer) -> Button:
	var holder:= HBoxContainer.new()
	box.add_child(holder)
	var gap:= Control.new()
	gap.custom_minimum_size.x = LABEL_W + 12
	holder.add_child(gap)
	var link:= _link(L.t(key), 17, INK, hover)
	_box(link, 12)
	if on_press.is_valid():
		link.pressed.connect(on_press)
	holder.add_child(link)
	return link


# ---------------------------------------------------------------- 部品

static func _text(text: String, size: int, color: Color) -> Label:
	var label:= Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_meta(UI.SMALL_OK, "オプション（見本の大きさに合わせる）")
	return label


# 箱の無い、字だけのボタン（影つき）
static func _link(text: String, size: int, color: Color, hover: AudioStreamPlayer) -> Button:
	var button:= Button.new()
	button.text = text
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.set_meta(UI.SMALL_OK, "オプション（見本の大きさに合わせる）")
	button.add_theme_font_size_override("font_size", size)
	for state in ["font_color", "font_focus_color", "font_pressed_color"]:
		button.add_theme_color_override(state, color)
	button.add_theme_color_override("font_hover_color", GOLD)
	button.add_theme_color_override("font_hover_pressed_color", GOLD)
	button.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	button.add_theme_constant_override("outline_size", 3)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var empty:= StyleBoxEmpty.new()
		empty.content_margin_left = 0
		empty.content_margin_right = 0
		empty.content_margin_top = 2
		empty.content_margin_bottom = 4
		button.add_theme_stylebox_override(state, empty)
	if hover != null:
		button.mouse_entered.connect(hover.play)
	button.set_meta("base_color", color)
	# 決定・やめる・売るなどの操作は、どの画面でも囲いを付ける（字だけだと押せる所か分かりにくい）
	if is_action_text(text):
		_box(button)
	return button


const ACTION_WORDS:= ["決定", "やめる", "売る", "買う", "付ける", "外す", "使う", "直す", "閉じる", "出発", "選ぶ", "選び直す", "これにする", "雇う",
	"戻す", "捨てる", "受け取る", "もらう", "はい", "いいえ", "進む", "続ける", "学ぶ", "覚える", "決める", "取る", "置く", "渡す", "預ける", "引き出す",
	"Sell", "Buy", "Cancel", "Confirm", "Close", "Attach", "Equip", "Use", "Take", "Back"]


static func is_action_text(text: String) -> bool:
	var t:= text.strip_edges()
	if t == "":
		return false
	for word in ACTION_WORDS:
		if t.contains(word):
			return true
	return false


# 選択肢のボタンに囲いを付ける（押せる所が一目で分かるように）
static func _box(button: Button, margin_x: int = 14) -> Button:
	# このゲームの絵と同じ作りの、小さな木の札（濃い茶の輪郭・下だけ厚い縁）
	button.flat = false
	var base: Color = button.get_meta("base_color", INK)
	var accent: Color = Color(base.r, base.g, base.b, 0.9) if base == RED else Color(0, 0, 0, 0)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box: StyleBoxFlat = GameFrame.button_style(state if state != "focus" else "normal", accent)
		box.content_margin_left = margin_x
		box.content_margin_right = margin_x
		if state == "disabled":
			box.bg_color = box.bg_color.darkened(0.35)
		button.add_theme_stylebox_override(state, box)
	return button


# 選んでいるものは金字＋金の下線
static func _mark(button: Button, on: bool) -> void:
	var color: Color = GOLD if on else button.get_meta("base_color", INK)
	if not on and color == GOLD:
		color = INK
	for state in ["font_color", "font_focus_color", "font_pressed_color"]:
		button.add_theme_color_override(state, color)
	button.set_meta("marked", on)
	if not button.has_meta("underline_hooked"):
		button.set_meta("underline_hooked", true)
		button.draw.connect(func():
			if button.get_meta("marked", false):
				button.draw_line(Vector2(0, button.size.y - 1), Vector2(button.size.x, button.size.y - 1), GOLD, 2.0))
	button.queue_redraw()


static func _place(parent: Control, node: Control, x: float, y: float, w: float = -1, h: float = -1) -> void:
	parent.add_child(node)
	node.position = Vector2(x, y)
	if w > 0 or h > 0:
		node.size = Vector2(w if w > 0 else node.size.x, h if h > 0 else node.size.y)


static func _script_path(host: Node) -> String:
	return String(host.get_script().resource_path) if host != null and host.get_script() != null else ""
