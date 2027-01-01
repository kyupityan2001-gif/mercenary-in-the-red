extends Control
# 友人戦（管理者モードだけの試作）。酒場の賭け試合の横から開く。
# ページ：
#   home   … 自分の団の写しコードを作る／友人の団の写しを貼る／結果コードを貼る／団長ごとの戦績と、受け取った結果
#   foe    … 友人の団の中身（「デッキと装備」と同じ形）を見て、自分の団を選んで戦う
#   result … 戦ったあと。勝ち負けと結果コード
# 決まりは賭け試合と同じ（HP 倍率・備品3つまで・起き上がり耐性・ターンの上限）。金も名声も出さない。

const BG:= Color(0.1, 0.075, 0.06)
const SUB:= Color(0.75, 0.8, 0.9)
const WARN:= Color(1.0, 0.55, 0.45)
const GOOD:= Color(0.6, 0.95, 0.6)
const SHEET_SIZE:= Vector2(1240, 440)

var hover_sound: AudioStreamPlayer
var page:= "home"
var stage: Control
var teams: Array = []
var chosen:= 0
var message: Label
var replaced:= false


func _ready() -> void:
	# 闘技場の試合から戻ったら、遠征のセーブの置き場所に戻す
	BetFight.use_expedition_paths()
	Music.play(self, "title")
	theme = UI.make_theme()
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	BetData.ensure()
	FriendData.ensure()
	teams = BetData.teams()
	# 戦ったあとに戻ってきたら、戦った自分の団を選んだままにする
	var mine_id:= String(FriendData.data.get("mine", {}).get("id", ""))
	for i in teams.size():
		if String(teams[i].get("id", "")) == mine_id:
			chosen = i
	if BetData.last_line != "" and not FriendData.last_result.is_empty():
		page = "result"
	elif not FriendData.foe.is_empty():
		page = "foe"
	show_page(page)


func show_page(name_of_page: String) -> void:
	page = name_of_page
	for child in get_children():
		if child != hover_sound:
			child.queue_free()
	var back:= ColorRect.new()
	back.color = BG
	add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var art:= UI2.picture(UI2.ART + "tavern/tavern_lv2_back.png", TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	art.modulate = Color(1, 1, 1, 0.18)
	add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage = Control.new()
	stage.name = "Stage"
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_top_bar()
	match page:
		"home":
			_build_home()
		"foe":
			_build_foe()
		"result":
			_build_result()


func _top_bar() -> void:
	var title:= UI2.label(L.t("ui2.friend.title"), 26, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	title.name = "FriendTitle"
	# 幅は字のぶんだけ（戻るボタンを題のすぐ右に置くため）
	UI2.add(stage, title, 24, 8)
	# 戻るボタンは、酒場の「◀ タイトルへ」と同じ左上に
	var back:= UI2.top_back(stage, L.t("ui2.friend.to_tavern") if page == "home" else L.t("ui2.friend.to_home"), func():
		if page == "home":
			SceneSwap.go(get_tree(), UI2.BET_SCENE)
		else:
			FriendData.foe = {}
			FriendData.last_result = {}
			BetData.last_line = ""
			show_page("home"))
	back.name = "Back"
	# 題が長い言葉（英語）では、題の右へずらす
	back.position.x = maxf(back.position.x, 24.0 + title.get_combined_minimum_size().x + 16.0)


func _note(text: String, size: int = 15, color: Color = SUB, width: float = 560) -> Label:
	var label:= UI2.wrap_label(text, size, color, width)
	return label


func _button(text: String, action: Callable, kind: String = "dark") -> Button:
	var button:= UI2.button(text, kind, 16)
	button.custom_minimum_size = Vector2(0, 46)
	button.mouse_entered.connect(hover_sound.play)
	button.pressed.connect(action)
	return button


# ================================================================ home

func _build_home() -> void:
	# 左：自分の団の写しを渡す
	var left:= VBoxContainer.new()
	left.name = "MineColumn"
	left.add_theme_constant_override("separation", 8)
	UI2.add(stage, left, 24, 64, 600, 640)
	left.add_child(UI2.label("◆ " + L.t("ui2.friend.give_head"), 18, UI2.GOLD_TEXT))
	left.add_child(_note(L.t("ui2.friend.give_about")))
	var list:= _team_picker(380.0)
	left.add_child(list)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	left.add_child(row)
	var copy:= _button(L.t("ui2.friend.copy_team"), _copy_team, "red")
	copy.name = "CopyTeam"
	row.add_child(copy)
	var see:= _button(L.t("ui2.friend.see_mine"), func(): _open_sheet(_mine()))
	see.name = "SeeMine"
	row.add_child(see)

	# 右：友人の団と戦う／結果
	var right:= VBoxContainer.new()
	right.name = "FriendColumn"
	right.add_theme_constant_override("separation", 8)
	UI2.add(stage, right, 656, 64, 600, 640)
	right.add_child(UI2.label("◆ " + L.t("ui2.friend.fight_head"), 18, UI2.GOLD_TEXT))
	right.add_child(_note(L.t("ui2.friend.fight_about")))
	var paste:= _button(L.t("ui2.friend.paste_team"), _paste_team, "red")
	paste.name = "PasteTeam"
	right.add_child(paste)
	for sample in SampleTeams.list():
		var try:= _button(L.t("ui2.friend.sample.fight", { "name": sample.get("name", "") }), func():
			FriendData.foe = SampleTeams.list().filter(func(one): return one["id"] == sample["id"])[0]
			replaced = false
			Sfx.play("open")
			show_page("foe"))
		try.name = "Sample_" + String(sample["id"])
		right.add_child(try)
	message = _note("", 15, SUB)
	message.name = "Message"
	right.add_child(message)
	right.add_child(UI2.label("◆ " + L.t("ui2.friend.records_head"), 18, UI2.GOLD_TEXT))
	var records: Dictionary = FriendData.data.get("records", {})
	if records.is_empty():
		right.add_child(_note(L.t("ui2.friend.no_records"), 14))
	for key in records.keys().slice(0, 6):
		right.add_child(_note(FriendData.record_line(key), 15, UI2.CREAM))
	right.add_child(UI2.label("◆ " + L.t("ui2.friend.results_head"), 18, UI2.GOLD_TEXT))
	var read:= _button(L.t("ui2.friend.paste_result"), _paste_result)
	read.name = "PasteResult"
	right.add_child(read)
	var results: Array = FriendData.data.get("results", [])
	if results.is_empty():
		right.add_child(_note(L.t("ui2.friend.no_results"), 14))
	for one in results.slice(0, 5):
		right.add_child(_note(FriendData.result_line(one), 14, UI2.CREAM))


# 自分の団の一覧（押して選ぶ）
func _team_picker(height: float) -> Control:
	var scroll:= ScrollContainer.new()
	scroll.name = "TeamScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, height)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	if teams.is_empty():
		box.add_child(_note(L.t("ui2.friend.no_teams"), 14))
		return scroll
	chosen = clampi(chosen, 0, teams.size() - 1)
	for i in teams.size():
		var one: Dictionary = teams[i]
		var text:= L.t("ui2.friend.team_row", { "name": one.get("name", ""), "origin": Origins.origin_name(String(one.get("origin", "survivors"))),
			"level": int(one.get("difficulty", 0)), "count": one.get("members", []).size() })
		var button:= UI2.button(("▶ " if i == chosen else "　 ") + text, "parchment" if i == chosen else "dark", 15)
		button.name = "Team%d" % i
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, 40)
		button.mouse_entered.connect(hover_sound.play)
		button.pressed.connect(func():
			chosen = i
			Sfx.play("tab")
			show_page(page))
		box.add_child(button)
	return scroll


func _mine() -> Dictionary:
	return teams[chosen] if chosen >= 0 and chosen < teams.size() else {}


func _copy_team() -> void:
	var mine:= _mine()
	if mine.is_empty():
		Sfx.play("deny")
		return
	var code:= FriendData.team_code(mine, mine.get("relics", []))
	Transfer.copy_text(code)
	Sfx.play("choice")
	var column:= stage.find_child("MineColumn", true, false)
	if column != null:
		var done:= _note(L.t("ui2.friend.copied", { "n": code.length() }), 15, GOOD)
		done.name = "CopiedNote"
		column.add_child(done)


func _paste_team() -> void:
	if OS.has_feature("web") and message != null:
		message.text = L.t("transfer.web.box_opened")
	Transfer.paste_text(func(text: String):
		if not is_instance_valid(self):
			return
		read_team_code(text))


func read_team_code(text: String) -> bool:
	var result:= FriendData.read_team(text)
	if not result["ok"]:
		if message != null and is_instance_valid(message):
			message.add_theme_color_override("font_color", WARN)
			message.text = String(result["error"])
		Sfx.play("deny")
		return false
	FriendData.foe = result["team"]
	replaced = bool(result.get("replaced", false))
	Sfx.play("open")
	show_page("foe")
	return true


func _paste_result() -> void:
	Transfer.paste_text(func(text: String):
		if not is_instance_valid(self):
			return
		var result:= FriendData.read_result(text)
		if not result["ok"]:
			if message != null and is_instance_valid(message):
				message.add_theme_color_override("font_color", WARN)
				message.text = String(result["error"])
			Sfx.play("deny")
			return
		Sfx.play("choice")
		show_page("home"))


# ================================================================ foe

func _build_foe() -> void:
	var foe:= FriendData.foe
	var back: Control = stage.find_child("Back", true, false)
	var head_x: float = maxf(340.0, back.position.x + back.get_combined_minimum_size().x + 18.0) if back != null else 340.0
	var head:= L.t("ui2.friend.foe_head", { "owner": foe.get("owner", ""), "name": foe.get("name", "") })
	UI2.add(stage, UI2.label(head, 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), head_x, 10, 1060 - head_x, 36)
	var sub:= "「%s」" % foe.get("hitokoto", "") if String(foe.get("hitokoto", "")) != "" else ""
	var record:= FriendData.record_line(FriendData.captain_key(foe))
	if record != "":
		sub += ("　" if sub != "" else "") + record
	if replaced:
		sub += ("　" if sub != "" else "") + L.t("ui2.friend.replaced")
	var sub_label:= UI2.label(sub, 14, WARN if replaced else SUB)
	sub_label.name = "FoeSub"
	UI2.add(stage, sub_label, 24, 50, 1230, 24)
	var scroll:= ScrollContainer.new()
	scroll.name = "FoeScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(stage, scroll, 20, 78, SHEET_SIZE.x, SHEET_SIZE.y)
	var sheet:= RunEnd.team_sheet(_mercs_of(foe), foe.get("relics", []), String(foe.get("origin", "survivors")), int(foe.get("difficulty", 0)), self, WARN, 320.0)
	sheet.name = "FoeSheet"
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(sheet)

	# 下：自分の団を選んで戦う
	UI2.add(stage, UI2.label("◆ " + L.t("ui2.friend.pick_mine"), 17, UI2.GOLD_TEXT), 24, 526, 600, 26)
	var picker:= _team_picker(140.0)
	UI2.add(stage, picker, 24, 556, 760, 150)
	var fight:= _button(L.t("ui2.friend.fight"), _fight, "red")
	fight.name = "Fight"
	UI2.add(stage, fight, 810, 556, 446, 56)
	var see:= _button(L.t("ui2.friend.see_mine"), func(): _open_sheet(_mine()))
	see.name = "SeeMine"
	UI2.add(stage, see, 810, 620, 446, 46)
	UI2.add(stage, _note(L.t("ui2.friend.rules", { "n": BetFight.hp_mult(), "a": BetFight.armor_mult(), "turns": BetFight.turn_limit() }), 12, SUB, 446), 810, 672, 446, 40)


func _mercs_of(team_view: Dictionary) -> Array:
	var list: Array = []
	for member in team_view.get("members", []):
		list.append(BetData.merc_of(member))
	return list


func _fight() -> void:
	var mine:= _mine()
	if mine.is_empty() or FriendData.foe.is_empty():
		Sfx.play("deny")
		return
	Sfx.play("choice")
	FriendData.last_result = {}
	BetData.last_line = ""
	BetFight.start_friend(mine, FriendData.foe, get_tree())


# 団の中身を大きく見る（自分の団）
func _open_sheet(team_view: Dictionary) -> void:
	if team_view.is_empty():
		Sfx.play("deny")
		return
	Sfx.play("open")
	var shade:= ColorRect.new()
	shade.name = "SheetOverlay"
	shade.color = Color(0, 0, 0, 0.75)
	UI.mark_modal(shade)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var head:= UI2.label("%s　%s" % [team_view.get("name", ""), L.t("ui2.friend.close_hint")], 20, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true)
	UI2.add(shade, head, 24, 40, 1200, 32)
	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(shade, scroll, 20, 80, 1240, 600)
	var sheet:= RunEnd.team_sheet(_mercs_of(team_view), team_view.get("relics", []).slice(0, 3), String(team_view.get("origin", "survivors")), int(team_view.get("difficulty", 0)), self, UI2.GOLD_TEXT)
	sheet.name = "MineSheet"
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(sheet)
	shade.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			Sfx.play("close")
			shade.queue_free())


# ================================================================ result

func _build_result() -> void:
	var result:= FriendData.last_result
	var won:= String(result.get("winner", "")) == "a"
	var big:= UI2.label(BetData.last_line, 34, UI2.GOLD_TEXT if won else UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true)
	big.name = "ResultHead"
	UI2.add(stage, big, 140, 120, 1000, 60)
	UI2.add(stage, UI2.label(FriendData.result_line(result), 18, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER), 140, 200, 1000, 30)
	UI2.add(stage, UI2.label(FriendData.record_line(FriendData.captain_key(FriendData.foe)), 16, SUB, HORIZONTAL_ALIGNMENT_CENTER), 140, 240, 1000, 28)
	UI2.add(stage, UI2.label(L.t("ui2.friend.result_about"), 14, SUB, HORIZONTAL_ALIGNMENT_CENTER), 140, 300, 1000, 26)
	var copy:= _button(L.t("ui2.friend.copy_result"), func():
		var code:= FriendData.result_code(result)
		Transfer.copy_text(code)
		Sfx.play("choice"), "red")
	copy.name = "CopyResult"
	UI2.add(stage, copy, 440, 340, 400, 56)
	var again:= _button(L.t("ui2.friend.again"), func():
		BetData.last_line = ""
		FriendData.last_result = {}
		show_page("foe"))
	again.name = "Again"
	UI2.add(stage, again, 440, 410, 400, 48)
	var home:= _button(L.t("ui2.friend.to_home"), func():
		BetData.last_line = ""
		FriendData.last_result = {}
		FriendData.foe = {}
		show_page("home"))
	home.name = "Home"
	UI2.add(stage, home, 440, 468, 400, 48)
