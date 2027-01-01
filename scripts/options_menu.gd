class_name OptionsMenu
extends RefCounted





const Battle:= preload("res://scripts/battle.gd")
const Codex:= preload("res://scripts/codex.gd")
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)
const WARN_COLOR:= Color(1.0, 0.5, 0.45)




static func give_up_summary() -> Dictionary:
	var survivors:= []
	for merc: Merc in Battle.party:
		survivors.append({
			"name": merc.called(), "job": merc.job_name, "tier": merc.tier, "path": Paths.path_name(merc.path),
			"survived": merc.battles_survived, "line": merc.line(), "about": merc.about(), "epithet": merc.epithet,
			"path_id": merc.path, "type_id": merc.type_id, "pack": SaveGame.pack_merc(merc) })
	var fallen_list:= []
	for entry in Run.fallen_log:
		var listed: Dictionary = entry.duplicate(true)
		listed.erase("pack")
		listed["heir"] = Heirlooms.fallen_note(str(entry.get("name", "")))
		fallen_list.append(listed)
	return {
		"origin": Run.origin, "calamity": Run.calamity, "difficulty": Run.difficulty,
		"cleared": false, "abandoned": true, "battle": Battle.stage + 1, "gold": Run.gold,
		"beat_mid": Run.beat_mid, "beat_second": Run.beat_second, "ever_debt": Run.ever_debt,
		"place": WorldMap.place_text() if not Run.map.is_empty() else "",
		"survivors": survivors, "fallen": fallen_list,
		"vows": Run.vows.duplicate(), "broken_vows": Run.broken_vows.duplicate(), "helps": Run.helps.duplicate(), "hidden": Run.hidden_facts(),
		"supplies": Run.supplies.duplicate(),
		"squares": Run.squares, "elites": Run.elites_slain, "gear_fame": Run.gear_fame, "named": Run.named.duplicate(),
		"deeds": Deeds.top(),
		"journey": RunEnd.journey_entries(Battle.party),

		"stats": Tally.top(),

		"play_seconds": int(Run.play_seconds),

		"fled": Run.flees, "trade_profit": Trade.profit(),

		"captured": Run.captures, "spared": Run.spared, "mercy_fame": Run.mercy_fame,

		"dirty": Run.dirty_done.duplicate(true), "quest_fame": Run.quest_fame, "duel_best": Run.duel_best,

		"fame_bet": Run.fame_bet, "fame_bet_bonus": Run.fame_bet_bonus,
	}



static var given_up_goals: PackedStringArray = []




static func give_up() -> PackedStringArray:

	if Endless.active():
		given_up_goals = PackedStringArray()
		return Endless.finish(Battle.party)

	var summary:= give_up_summary()
	var notices: PackedStringArray
	if Run.serpent:
		summary["gates"] = Run.gate_wins.duplicate()
		summary["mirror"] = Mirror.heading() if not Run.mirror.is_empty() else ""
		notices = Records.finish_serpent(summary)
	else:
		notices = Records.finish_run(summary)
	SaveGame.erase()
	Records.keep_backup()
	# 遠征をあきらめたときも、タイトル画面に戻ったら引き継ぎコードの案内を出す
	StorageCheck.nudge_pending = true
	given_up_goals = Records.next_goals(summary)
	return notices



static func fame_lines() -> PackedStringArray:
	var got: Dictionary = Records.last_fame
	var lines: PackedStringArray = []
	if got.is_empty():
		return lines
	var parts: PackedStringArray = []
	for part in got["parts"]:
		parts.append(L.t("options.fame.part", { "name": part[0], "points": part[1] }))
	lines.append(L.t("options.fame.total", { "total": got["total"], "parts": L.t("options.sep.list").join(parts) if not parts.is_empty() else L.t("options.fame.no_progress") }))
	for unlocked in got["unlocked"]:
		lines.append(L.t("options.fame.unlocked", { "what": unlocked }))
	var now:= Records.fame_progress(got["after"])
	if now[1] > 0:
		lines.append(L.t("options.fame.level_next", { "level": got["level_after"], "left": now[1] - now[0], "next": Records.fame_unlock_text(got["level_after"] + 1).split(":")[0] }))
	else:
		lines.append(L.t("options.fame.level_all", { "level": got["level_after"] }))
	return lines




const OPEN_BUTTON_COLOR:= Color(0.52, 0.34, 0.11)
const OPEN_BUTTON_BORDER:= Color(0.96, 0.78, 0.36)
# 歯車（オプション）のボタンの大きさ。スマホでも押しやすいよう、ほかのボタンより大きめ
const OPEN_SIZE:= 80
# 右上の歯車（いつも同じ場所）のために空ける幅
const OPEN_ROOM:= 96

# 右上の行のいちばん右に入れる、歯車のぶんの空き
static func corner_room() -> Control:
	var room:= Control.new()
	room.name = "CornerRoom"
	room.custom_minimum_size.x = OPEN_ROOM - 24
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return room


static func make_open_button(hover_sound: AudioStreamPlayer) -> Button:
	var button:= Button.new()
	button.name = "OptionsButton"

	button.text = ""
	button.icon = load("res://images/ui/settings_cog.png")
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", UI.fs(16))
	button.custom_minimum_size = Vector2(OPEN_SIZE, OPEN_SIZE)
	button.tooltip_text = L.t("ui.options.open_button_tip")
	if hover_sound != null:
		button.mouse_entered.connect(hover_sound.play)
	paint_open_button(button)
	return button


# 歯車のボタンの色と枠（金色の枠）
static func paint_open_button(button: Button, margin:= 8) -> void:
	for state in [["normal", 1.0], ["hover", 1.25], ["pressed", 0.8], ["focus", 1.0]]:
		var style:= StyleBoxFlat.new()
		style.bg_color = OPEN_BUTTON_COLOR * state[1] if state[0] != "focus" else Color(0, 0, 0, 0)
		style.bg_color.a = 1.0 if state[0] != "focus" else 0.0
		style.border_color = OPEN_BUTTON_BORDER
		style.set_border_width_all(2 if state[0] != "focus" else 0)
		style.set_corner_radius_all(6)
		style.set_content_margin_all(margin)
		button.add_theme_stylebox_override(state[0], style)
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(state, Color(1.0, 0.95, 0.82))




static var last_tab:= 0


static func open(host: Control, hover_sound: AudioStreamPlayer, on_close: Callable = Callable()) -> ColorRect:
	return OptionsScreen.open(host, hover_sound, on_close)


# 前の作り（箱の窓）。今は使っていない
static func open_classic(host: Control, hover_sound: AudioStreamPlayer, on_close: Callable = Callable()) -> ColorRect:
	Sfx.play("open")
	var overlay:= ColorRect.new()
	overlay.name = "OptionsMenu"
	overlay.color = Color(0, 0, 0, 0.8)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 60
	host.add_child(overlay)

	if hover_sound == null:
		hover_sound = UI.make_hover_sound()
		overlay.add_child(hover_sound)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Color(0.6, 0.6, 0.7)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 8)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var outer:= VBoxContainer.new()
	outer.name = "Outer"
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)
	outer.add_child(UI.make_label(L.t("ui.options.title"), 28))


	var tabs:= HBoxContainer.new()
	tabs.name = "OptionTabs"
	tabs.add_theme_constant_override("separation", 8)
	outer.add_child(tabs)
	var scroll:= ScrollContainer.new()
	scroll.name = "Scroll"

	var view_size: Vector2 = host.get_viewport_rect().size if host.is_inside_tree() else Vector2(1280, 720)
	scroll.custom_minimum_size = Vector2(minf(760.0, view_size.x * 0.8), maxf(300.0, view_size.y - 250.0))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var pages:= VBoxContainer.new()
	pages.name = "Pages"
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(pages)
	pages.add_child(box)
	var detail:= VBoxContainer.new()
	detail.name = "DetailBox"
	detail.add_theme_constant_override("separation", 8)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages.add_child(detail)
	var tab_buttons: Array[Button] = []
	for tab_index in 2:
		var tab:= UI.make_button(L.t(["ui.options.tab_basic", "ui.options.tab_detail"][tab_index]), hover_sound)
		tab.name = ["TabBasic", "TabDetail"][tab_index]
		tab.toggle_mode = true
		tab.custom_minimum_size.x = 160
		tabs.add_child(tab)
		tab_buttons.append(tab)
	var show_tab:= func(tab_index: int):
		last_tab = tab_index
		box.visible = tab_index == 0
		detail.visible = tab_index == 1
		for i in tab_buttons.size():
			tab_buttons[i].set_pressed_no_signal(i == tab_index)
		scroll.scroll_vertical = 0
	for tab_index in tab_buttons.size():
		tab_buttons[tab_index].pressed.connect(func(): show_tab.call(tab_index))
	show_tab.call(last_tab)
	var from_title: bool = host.get_script() != null and String(host.get_script().resource_path).ends_with("title.gd")


	if not from_title:
		add_language_row(box, hover_sound, func(code: String): _switch_language(overlay, host, code, on_close))

		if language_note_pending:
			language_note_pending = false
			var later:= UI.make_label(L.t("ui.options.language_later"), 14)
			later.name = "LanguageLater"
			later.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			later.custom_minimum_size.x = 460
			later.add_theme_color_override("font_color", GOLD_COLOR)
			box.add_child(later)


	for entry in [["ui.options.master_volume", "master_volume"], ["ui.options.sfx_volume", "volume"], ["ui.options.music_volume", "music_volume"]]:
		var row:= _make_row(box, L.t(entry[0]))
		var slider:= HSlider.new()
		slider.min_value = 0
		slider.max_value = 100
		slider.step = 5
		slider.custom_minimum_size.x = 260
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.set_value_no_signal(_setting(entry[1]))
		row.add_child(slider)
		var value_label:= UI.make_label(str(_setting(entry[1])))
		value_label.custom_minimum_size.x = 48
		row.add_child(value_label)
		slider.value_changed.connect(func(value: float):
			_set_setting(entry[1], int(value))
			Settings.apply()
			value_label.text = str(int(value))
			if entry[1] == "volume" and hover_sound != null:
				hover_sound.play())

	var source_row:= HitSounds.add_source_row(detail, hover_sound)
	var bench_button:= UI.make_button(L.t("ui.options.sound_bench"), hover_sound)
	bench_button.name = "SoundBenchButton"
	bench_button.add_theme_font_size_override("font_size", UI.fs(15))
	bench_button.tooltip_text = L.t("ui.options.sound_bench_tip")
	bench_button.pressed.connect(func(): HitSounds.open_bench(host, hover_sound))
	source_row.add_child(bench_button)


	var web:= OS.has_feature("web")
	var size_row:= _make_row(box, L.t("ui.options.web_size" if web else "ui.options.window_size"))
	var size_pick:= OptionButton.new()
	size_pick.name = "WindowSize"

	for size_index in Settings.window_choices():
		var size_name: String = Settings.WINDOW_SIZE_NAMES[size_index]
		if Settings.WINDOW_SIZES[size_index] == Vector2i.ZERO:
			size_name = L.t("ui.options.window_fit")
		size_pick.add_item(size_name, size_index)
	size_pick.select(maxi(size_pick.get_item_index(Settings.web_size if web else Settings.window_size), 0))
	if web:
		size_pick.tooltip_text = L.t("ui.options.web_size_tip")
	size_pick.item_selected.connect(func(index: int):
		if web:
			Settings.web_size = size_pick.get_item_id(index)
			Settings.apply()
			Settings.save()
			return
		Settings.window_size = size_pick.get_item_id(index)
		Settings.apply())
	size_row.add_child(size_pick)

	# 画面の形（スマホ・タブレットでどう見えるかも試せる）
	var shape_row:= _make_row(box, L.t("ui.options.screen_shape"))
	var shape_pick:= OptionButton.new()
	shape_pick.name = "ScreenShape"
	for i in Settings.SCREEN_SHAPE_KEYS.size():
		shape_pick.add_item(L.t("ui.options.shape." + Settings.SCREEN_SHAPE_KEYS[i]), i)
	shape_pick.select(Settings.screen_shape)
	shape_pick.tooltip_text = L.t("ui.options.screen_shape_tip")
	shape_pick.item_selected.connect(func(index: int):
		Settings.screen_shape = shape_pick.get_item_id(index)
		Settings.apply()
		Settings.save())
	shape_row.add_child(shape_pick)

	var scale_row:= _make_row(box, L.t("ui.options.game_scale"))
	var scale_pick:= OptionButton.new()
	scale_pick.name = "GameScale"
	for percent in Settings.GAME_SCALES:
		scale_pick.add_item("%d%%" % percent, percent)
	scale_pick.select(maxi(scale_pick.get_item_index(Settings.game_scale), 0))
	scale_pick.tooltip_text = L.t("ui.options.game_scale_tip")
	scale_pick.item_selected.connect(func(index: int):
		Settings.game_scale = scale_pick.get_item_id(index)
		Settings.apply()
		Settings.save())
	scale_row.add_child(scale_pick)
	for entry in [["ui.options.fullscreen_long", "fullscreen", true], ["ui.options.fast", "fast_effects", true], ["ui.options.light_mode", "light_mode", true], ["ui.options.very_fast", "very_fast", true], ["ui.options.mute_unfocused", "mute_unfocused"], ["ui.options.shake", "screen_shake"], ["ui.options.card_fx", "card_fx"], ["ui.options.background_motion", "background_motion"], ["ui.options.card_detail", "card_detail"], ["ui.options.card_terms", "card_term_notes"], ["ui.options.confirm_end_turn", "confirm_end_turn"], ["ui.options.skip_narration", "skip_narration"], ["ui.options.skip_merc_lines", "skip_merc_lines"], ["ui.options.shouts", "shouts"], ["ui.options.boss_intro", "boss_intro_always"], ["ui.options.auto_repair", "auto_repair"]]:
		var row:= _make_row(box if entry.size() > 2 else detail, L.t(entry[0]))
		var check:= CheckButton.new()
		check.set_pressed_no_signal(_setting(entry[1]))
		check.toggled.connect(func(pressed: bool):
			_set_setting(entry[1], pressed)
			Settings.apply())
		row.add_child(check)
		if entry[1] == "fullscreen" and OS.has_feature("web"):
			row.visible = false

	var chatter_row:= _make_row(detail, L.t("ui.options.battle_lines"))
	chatter_row.add_child(make_chatter_pick())

	# 相手の札の演出の速さ（賭け試合・友人戦。管理者モードだけ）
	if Admin.on:
		var ghost_row:= _make_row(detail, L.t("ui2.ghost.speed"))
		var ghost_pick:= OptionButton.new()
		ghost_pick.name = "GhostSpeed"
		for index in 3:
			ghost_pick.add_item(L.t("ui2.ghost.speed.%d" % index), index)
		ghost_pick.select(clampi(Settings.ghost_speed, 0, 2))
		ghost_pick.add_theme_font_size_override("font_size", UI.fs(16))
		ghost_pick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ghost_pick.item_selected.connect(func(index: int):
			Settings.ghost_speed = index
			Settings.save())
		ghost_row.add_child(ghost_pick)

	var tip_row:= _make_row(detail, L.t("ui.options.tip_mode"))
	tip_row.add_child(make_tip_pick())


	if not from_title:

		add_title_font_row(detail, hover_sound)
		add_guide_rows(box, host, hover_sound)

	var glossary_button:= UI.make_button(L.t("ui.options.glossary"), hover_sound)
	glossary_button.name = "GlossaryButton"
	glossary_button.add_theme_font_size_override("font_size", UI.fs(15))
	glossary_button.pressed.connect(func(): Glossary.open(host, hover_sound))
	box.add_child(glossary_button)

	var codex_button:= UI.make_button(L.t("ui.options.codex"), hover_sound)
	codex_button.name = "CodexButton"
	codex_button.add_theme_font_size_override("font_size", UI.fs(15))
	codex_button.pressed.connect(func(): Codex.open_overlay(host))
	codex_button.visible = not (host.get_script() != null and String(host.get_script().resource_path).ends_with("title.gd"))
	box.add_child(codex_button)

	if Dev.available():
		var unlock_button:= UI.make_button(L.t("ui.options.dev_unlock"), hover_sound)
		unlock_button.name = "UnlockAll"
		unlock_button.add_theme_font_size_override("font_size", UI.fs(15))
		unlock_button.pressed.connect(func():
			Records.unlock_everything()
			unlock_button.text = L.t("ui.options.dev_unlocked"))
		detail.add_child(unlock_button)

	var note:= UI.make_label(L.t("ui.options.give_up_note"), 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 460
	note.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(note)
	var give_up_button:= UI.make_button(L.t("ui.options.give_up"), hover_sound)
	give_up_button.name = "GiveUp"
	give_up_button.add_theme_font_size_override("font_size", UI.fs(16))
	give_up_button.add_theme_color_override("font_color", WARN_COLOR)
	box.add_child(give_up_button)

	var host_path: String = String(host.get_script().resource_path) if host.get_script() != null else ""
	var in_run: bool = not host_path.ends_with("title.gd")
	# 酒場まわりの画面（ui2）は遠征の外なので「遠征をあきらめる」は出さない
	var expedition: bool = in_run and not host_path.contains("/ui2/")
	note.visible = expedition
	give_up_button.visible = expedition
	# 酒場の賭け試合の挑戦（12勝か3敗まで）をここで終える。試合の途中なら、その試合も終わる
	var bet_fight_now: bool = host.get("contract") is Dictionary and (host.get("contract") as Dictionary).has("bet2") and not bool((host.get("contract") as Dictionary)["bet2"].get("friend", false))
	if BetData.in_run() and (host_path.ends_with("bet_screen.gd") or bet_fight_now):
		var quit_note:= UI.make_label(L.t("ui.options.quit_bet_note", { "w": BetData.wins(), "l": BetData.losses(), "gold": int(BetData.run().get("earned", 0)) }), 14)
		quit_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		quit_note.custom_minimum_size.x = 460
		quit_note.add_theme_color_override("font_color", SUB_COLOR)
		box.add_child(quit_note)
		var quit_button:= UI.make_button(L.t("ui.options.quit_bet"), hover_sound)
		quit_button.name = "QuitBet"
		quit_button.add_theme_font_size_override("font_size", UI.fs(16))
		quit_button.add_theme_color_override("font_color", WARN_COLOR)
		box.add_child(quit_button)
		var asked:= { "yes": false }
		quit_button.pressed.connect(func():
			if not asked["yes"]:
				asked["yes"] = true
				quit_button.text = L.t("ui.options.quit_bet_confirm")
				return
			Settings.save()
			overlay.queue_free()
			BetFight.quit_challenge(host))
	# 酒場の賭け試合（友人戦も）の戦闘中は、あきらめる＝その試合の負け
	var bet_battle: bool = host.get("contract") is Dictionary and (host.get("contract") as Dictionary).has("bet2") and not bool(host.get("battle_over"))
	if bet_battle:
		note.text = L.t("ui.options.give_up_bet_note")
		give_up_button.text = L.t("ui.options.give_up_bet")
	var state:= { "asked": false }
	give_up_button.pressed.connect(func():
		if not state["asked"]:
			state["asked"] = true
			give_up_button.text = L.t("ui.options.give_up_bet_confirm" if bet_battle else "ui.options.give_up_confirm")
			return
		Settings.save()
		if bet_battle:
			overlay.queue_free()
			if host.has_method("give_up_bet"):
				host.give_up_bet()
			return
		show_given_up(overlay, give_up()))

	var title_gap:= Control.new()
	title_gap.name = "ToTitleGap"
	title_gap.custom_minimum_size.y = 14
	box.add_child(title_gap)
	var title_line:= HSeparator.new()
	box.add_child(title_line)
	var title_button:= UI.make_button(L.t("ui.options.to_title"), hover_sound)
	title_button.name = "ToTitle"
	title_button.add_theme_font_size_override("font_size", UI.fs(16))
	title_button.tooltip_text = L.t("ui.options.to_title_tip")
	title_button.pressed.connect(func():
		Settings.save()
		SceneSwap.go(host.get_tree(), UI.TITLE_SCENE))
	box.add_child(title_button)
	# 新しい画面：遠征の途中でも酒場（闘技場）へ行ける。遠征はここでセーブして、酒場の「遠征の続きへ」で戻る
	var scene_file: String = String(host.get_tree().current_scene.scene_file_path) if host.get_tree().current_scene != null else ""
	var phase:= "camp" if scene_file == UI.CAMP_SCENE else ("map" if scene_file == UI.MAP_SCENE else "")
	if Admin.new_ui() and in_run and phase != "":
		var tavern_button:= UI.make_button(L.t("ui.options.to_tavern"), hover_sound)
		tavern_button.name = "ToTavern"
		tavern_button.add_theme_font_size_override("font_size", UI.fs(16))
		tavern_button.tooltip_text = L.t("ui.options.to_tavern_tip")
		tavern_button.pressed.connect(func():
			Settings.save()
			SaveGame.save(phase)
			SceneSwap.go(host.get_tree(), UI2.TAVERN_SCENE))
		box.add_child(tavern_button)
		box.move_child(tavern_button, title_button.get_index())
	title_button.visible = in_run
	title_gap.visible = in_run
	title_line.visible = in_run
	var close_button:= UI.make_button(L.t("ui.options.close"), hover_sound)
	close_button.custom_minimum_size = Vector2(200, UI.PRESS_MIN)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.pressed.connect(func():
		Settings.save()
		overlay.queue_free()
		if on_close.is_valid():
			on_close.call())
	outer.add_child(close_button)
	return overlay




static func show_given_up(overlay: Control, notices: PackedStringArray) -> Control:
	for child in overlay.get_children():
		overlay.remove_child(child)
		child.queue_free()
	var heads: PackedStringArray = []
	if Endless.active():

		var host_now:= overlay.get_parent()
		if host_now != null:
			host_now.set_process_input(false)
			host_now.set_process_unhandled_input(false)
			host_now.set_process_unhandled_key_input(false)
		return RunEnd.open(overlay, { "kind": "endless", "title": Endless.end_title(), "heads": Endless.end_heads(), "survivors": Battle.party.duplicate(),
			"notices": notices, "keep": false })
	if not Run.map.is_empty():
		heads.append(L.t("options.given_up.head", { "day": WorldMap.story_day(), "land": WorldMap.story_land() }))

	var host:= overlay.get_parent()
	if host != null:
		host.set_process_input(false)
		host.set_process_unhandled_input(false)
		host.set_process_unhandled_key_input(false)
	var goals_text:= ""
	if not given_up_goals.is_empty():
		goals_text = L.t("options.given_up.goals") + L.t("options.given_up.goal_sep").join(given_up_goals)
	return RunEnd.open(overlay, { "kind": "abandoned", "title": L.t("options.given_up.title"), "heads": heads, "survivors": Battle.party.duplicate(),
		"notices": notices, "goals_text": goals_text, "keep": true })





const GUIDE_TEXT_KEYS:= ["ui.options.guide_text.always", "ui.options.guide_text.first", "ui.options.guide_text.never"]

static func add_guide_rows(box: VBoxContainer, host: Control, hover_sound: AudioStreamPlayer) -> void:
	var row:= _make_row(box, L.t("ui.options.show_guide"))
	var check:= CheckButton.new()
	check.name = "ShowGuide"
	check.tooltip_text = L.t("ui.options.show_guide_tip")
	check.set_pressed_no_signal(Settings.show_guide)
	check.toggled.connect(func(pressed: bool):
		Settings.show_guide = pressed
		Settings.save())
	row.add_child(check)
	var reset_button:= UI.make_button(L.t("ui.options.reset_guide"), hover_sound)
	reset_button.name = "ResetGuide"
	reset_button.add_theme_font_size_override("font_size", UI.fs(15))
	reset_button.tooltip_text = L.t("ui.options.reset_guide_tip")
	reset_button.pressed.connect(func():
		Guide.reset()
		reset_button.text = L.t("ui.options.reset_guide_done"))
	row.add_child(reset_button)

	var text_row:= _make_row(box, L.t("ui.options.guide_text"))
	text_row.name = "GuideTextRow"
	var text_pick:= OptionButton.new()
	text_pick.name = "GuideTextMode"
	for index in GUIDE_TEXT_KEYS.size():
		text_pick.add_item(L.t(GUIDE_TEXT_KEYS[index]), index)
	text_pick.select(clampi(Settings.guide_text, 0, GUIDE_TEXT_KEYS.size() - 1))
	text_pick.tooltip_text = L.t("ui.options.guide_text_tip")
	text_pick.add_theme_font_size_override("font_size", UI.fs(16))
	text_pick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_pick.item_selected.connect(func(index: int):
		Settings.guide_text = text_pick.get_item_id(index)
		Settings.save())
	text_row.add_child(text_pick)
	var again:= UI.make_button(L.t("ui.options.guide_text_again"), hover_sound)
	again.name = "ResetGuideText"
	again.add_theme_font_size_override("font_size", UI.fs(15))
	again.tooltip_text = L.t("ui.options.guide_text_again_tip")
	again.pressed.connect(func():
		Settings.reset_guide_text()
		again.text = L.t("ui.options.reset_guide_done"))
	text_row.add_child(again)
	var keys_button:= UI.make_button(L.t("ui.options.keys"), hover_sound)
	keys_button.name = "KeysButton"
	keys_button.add_theme_font_size_override("font_size", UI.fs(15))
	keys_button.pressed.connect(func(): Guide.open_keys(host, hover_sound))
	box.add_child(keys_button)

	keys_button.visible = not Settings.touch_mode()




static func add_title_font_row(box: VBoxContainer, hover_sound: AudioStreamPlayer) -> HBoxContainer:
	var row:= _make_row(box, L.t("ui.options.title_font"))
	row.name = "TitleFontRow"

	row.visible = L.lang == L.SOURCE
	var group:= ButtonGroup.new()
	for id in UI.TITLE_FONTS:
		var button:= UI.make_button(L.t("font." + id), hover_sound)
		button.name = "TitleFont_" + id
		button.toggle_mode = true
		button.button_group = group
		button.custom_minimum_size = Vector2(100, 40)
		button.add_theme_font_override("font", UI.title_font(id))
		button.add_theme_font_size_override("font_size", UI.fs(18))
		button.tooltip_text = L.t("ui.options.title_font_tip", { "font": UI._credit_item(id, UI.TITLE_FONTS[id]) })

		button.add_theme_color_override("font_pressed_color", GOLD_COLOR)
		button.add_theme_color_override("font_hover_pressed_color", GOLD_COLOR)
		button.set_pressed_no_signal(id == UI.title_choice)
		button.toggled.connect(func(pressed: bool):
			if pressed:
				UI.set_title_choice(id, box.get_tree())
				Settings.save())
		row.add_child(button)
	return row



static var language_note_pending:= false




static func add_language_row(box: VBoxContainer, hover_sound: AudioStreamPlayer, on_pick: Callable) -> HBoxContainer:
	var row:= _make_row(box, L.t("ui.options.language"))
	row.name = "LanguageRow"

	row.visible = L.english_enabled()
	var group:= ButtonGroup.new()
	for code in L.LANGS:
		var button:= UI.make_button(L.t("ui.lang." + code), hover_sound)
		button.name = "Language_" + code
		button.toggle_mode = true
		button.button_group = group
		button.custom_minimum_size = Vector2(110, 40)
		button.add_theme_font_size_override("font_size", UI.fs(18))
		button.tooltip_text = L.t("ui.options.language_tip")
		button.add_theme_color_override("font_pressed_color", GOLD_COLOR)
		button.add_theme_color_override("font_hover_pressed_color", GOLD_COLOR)
		button.set_pressed_no_signal(code == L.lang)
		button.toggled.connect(func(pressed: bool):
			if pressed:
				on_pick.call(code))
		row.add_child(button)
	return row




static func _switch_language(overlay: Control, host: Control, code: String, on_close: Callable) -> void:
	if code == L.lang:
		return
	var tree:= host.get_tree()
	if not await LangPack.ensure_with_cover(code, host):
		return
	L.set_lang(code, tree)
	Settings.save()
	var script_path: String = String(host.get_script().resource_path) if host.get_script() != null else ""
	# スタート画面：文字を全部入れ替えるため、開き直してからオプションをもう一度開く
	if host == tree.current_scene and script_path.ends_with("title.gd"):
		host.get_script().reopen_options = true
		tree.reload_current_scene()
		return
	if host == tree.current_scene and (script_path.ends_with("camp.gd") or script_path.ends_with("map_screen.gd")):
		tree.reload_current_scene()
		await tree.process_frame
		await tree.process_frame
		if tree.current_scene != null:
			open(tree.current_scene, null)
		return
	language_note_pending = true
	overlay.queue_free()
	open(host, null, on_close)



static func make_chatter_pick() -> OptionButton:
	var pick:= OptionButton.new()
	pick.name = "BattleLines"
	for index in Chatter.LEVELS.size():
		pick.add_item(L.t("ui.options.battle_lines." + Chatter.LEVELS[index]), index)
	pick.select(Chatter.level())
	pick.tooltip_text = L.t("ui.options.battle_lines_tip")
	pick.add_theme_font_size_override("font_size", UI.fs(16))
	pick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pick.item_selected.connect(func(index: int):
		Settings.battle_lines = pick.get_item_id(index)
		Settings.save())
	return pick



static func make_tip_pick() -> OptionButton:
	var pick:= OptionButton.new()
	pick.name = "TipMode"
	for index in UI.TIP_MODE_KEYS.size():
		pick.add_item(L.t(UI.TIP_MODE_KEYS[index]), index)
	pick.select(clampi(Settings.tip_mode, 0, UI.TIP_MODE_KEYS.size() - 1))
	pick.tooltip_text = L.t("ui.options.tip_mode_tip")
	pick.add_theme_font_size_override("font_size", UI.fs(16))
	pick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pick.item_selected.connect(func(index: int):
		Settings.tip_mode = pick.get_item_id(index)
		Settings.save())
	return pick


static func _make_row(box: VBoxContainer, text: String) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var label:= UI.make_label(text)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.custom_minimum_size.x = 190
	row.add_child(label)
	return row


static func _setting(key: String):
	match key:
		"volume":
			return Settings.volume
		"music_volume":
			return Settings.music_volume
		"fast_effects":
			return Settings.fast_effects
		"light_mode":
			return Settings.light_mode
		"card_formula":
			return Settings.card_formula
		"screen_shake":
			return Settings.screen_shake
		"card_fx":
			return Settings.card_fx
		"background_motion":
			return Settings.background_motion
		"card_detail":
			return Settings.card_detail
		"card_term_notes":
			return Settings.card_term_notes
		"confirm_end_turn":
			return Settings.confirm_end_turn
		"very_fast":
			return Settings.very_fast
		"mute_unfocused":
			return Settings.mute_unfocused
		"master_volume":
			return Settings.master_volume
		"skip_narration":
			return Settings.skip_narration
		"skip_merc_lines":
			return Settings.skip_merc_lines
		"shouts":
			return Settings.shouts
		"boss_intro_always":
			return Settings.boss_intro_always
		"auto_repair":
			return Settings.auto_repair
		"fullscreen":
			return Settings.fullscreen
	return 0


static func _set_setting(key: String, value) -> void:
	match key:
		"volume":
			Settings.volume = value
		"music_volume":
			Settings.music_volume = value
		"fast_effects":
			Settings.fast_effects = value
		"light_mode":
			Settings.light_mode = value
		"card_formula":
			Settings.card_formula = value
		"screen_shake":
			Settings.screen_shake = value
		"card_fx":
			Settings.card_fx = value
		"background_motion":
			Settings.background_motion = value
		"card_detail":
			Settings.card_detail = value
		"card_term_notes":
			Settings.card_term_notes = value
		"confirm_end_turn":
			Settings.confirm_end_turn = value
		"very_fast":
			Settings.very_fast = value
		"mute_unfocused":
			Settings.mute_unfocused = value
		"master_volume":
			Settings.master_volume = value
		"skip_narration":
			Settings.skip_narration = value
		"skip_merc_lines":
			Settings.skip_merc_lines = value
		"shouts":
			Settings.shouts = value
		"boss_intro_always":
			Settings.boss_intro_always = value
		"auto_repair":
			Settings.auto_repair = value
		"fullscreen":
			Settings.fullscreen = value
