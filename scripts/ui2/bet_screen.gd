extends Control
# 酒場の賭け試合（管理者モードだけの試作）。見本: ui_redesign/mockups/03_bet_1〜7
# 1つのシーンで、ページ（団を選ぶ・次の相手を選ぶ・ごほうびを選ぶ・試合場・結果）を切り替える。
# プロフィール・団の詳細・ランキングは、上に重ねる小窓で開く。
# 画面はどれも同じ作り：木の枠、金の鋲、札の形の見出し。真ん中に大きな板、左下に受付嬢、
# その右に会話枠、下に帯、右の列に団の情報。

const ORIGIN_SCREEN:= "res://data/ui2/origin_screen.json"

var hover_sound: AudioStreamPlayer
var page:= "lounge"
var stage: Control
var overlay: Control

# 団を選ぶページ
var team_list: Array = []
var team_at:= 0
var chosen_team:= ""
var chosen_relics: Array = []
var relics_filled_for:= ""

# 控え室
var chosen_offer:= 1
var said:= ""


func _ready() -> void:
	# 闘技場の試合から戻ったら、遠征のセーブの置き場所に戻す
	BetFight.use_expedition_paths()
	Music.play(self, "title")
	theme = UI.make_theme()
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	BetData.ensure()
	said = BetData.last_line
	BetData.last_line = ""
	if BetData.in_run():
		var phase:= String(BetData.run().get("phase", "opponent"))
		page = { "opponent": "opponent", "boon": "boon", "done": "result", "arena": "arena" }.get(phase, "opponent")
	show_page(page)
	_start_rank_refresh.call_deferred()
	# 試合の途中で再読み込みした：そのまま試合の続きへ（記録した手を打ち直して、直前の所に戻る）
	if page == "arena" and BetFight.is_live():
		_resume_fight.call_deferred()
	else:
		_arrival_sound()
		_first_arena_guide.call_deferred()


# 闘技場に初めて入ったとき：まず団長名と紋章を決めてもらう。そのあと、ロッテが決まりの違いと備品の数を案内する（「闘技場のきまり」を光らせる）
func _first_arena_guide() -> void:
	if page != "lounge":
		return
	if not BetData.profile_set():
		var edit: Control = find_child("EditProfile", true, false)
		LotteGuide.show(self, Array(L.t("ui2.guide.arena_profile").split("／")), edit, L.t("ui2.guide.arena_profile_point"), open_profile)
		return
	var seen: Dictionary = RecruitData._d().get("guides_seen", {})
	if bool(seen.get("arena", false)):
		return
	seen["arena"] = true
	RecruitData._d()["guides_seen"] = seen
	BetData.save()
	var rules: Control = find_child("RulesButton", true, false)
	LotteGuide.show(self, Array(L.t("ui2.guide.first_arena").split("／")), rules, "")


# 試合から戻ったとき：勝ちは賞金の金貨の音（ボーナスがあれば重ねて）、負けは沈んだ音。旅の終わりは拍手
func _arrival_sound() -> void:
	if said == "" or not BetData.in_run():
		return
	var results: Array = BetData.run().get("results", [])
	if page == "result":
		Sfx.play("honor_fanfare" if BetData.wins() >= int(BetData.cfg("win_cap", 12)) else "bell")
		Sfx.play_later("applause", 0.6)
	elif not results.is_empty() and bool(results[-1]):
		Sfx.play("bet_coins")
		if BetData.run().has("bonus"):
			Sfx.play_later("chest", 1.2)


func _resume_fight() -> void:
	if not BetFight.start(BetData.run().get("opponent", {}), get_tree()):
		BetFight.end_live()


func show_page(name_of_page: String) -> void:
	page = name_of_page
	for child in get_children():
		if child != hover_sound:
			child.queue_free()
	stage = Control.new()
	stage.name = "Stage"
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	match page:
		"lounge":
			_build_lounge()
		"party":
			_build_party()
		"mine":
			_build_mine()
		"opponent":
			_build_opponent()
		"boon":
			_build_boon()
		"arena":
			_build_arena()
		"result":
			_build_result()


# ================================================================ 0. 控え室の入口：賭け試合か友人戦かを選ぶ

func _build_lounge() -> void:
	_wood_backdrop()
	# 控え室は右の列が無いので、板を画面の幅いっぱいに
	var board:= UI2.wood_frame(stage, 16, 16, 1248, 458, Color("#c9a06a"))
	board.draw.connect(func():
		var rng:= RandomNumberGenerator.new()
		rng.seed = 7
		for i in 1200:
			var p:= Vector2(rng.randf() * 1232, rng.randf() * 442)
			board.draw_circle(p, rng.randf_range(0.8, 2.2), Color(0.45, 0.3, 0.15, rng.randf_range(0.08, 0.25))))
	UI2.plaque(stage, L.t("ui2.bet.prep"), 640, 28, 280, 34, 17)
	# サーバーとつながっているか（右上）
	var net_mark:= UI2.label(L.t("ui2.net.checking"), 13, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	net_mark.name = "NetStatus"
	UI2.add(stage, net_mark, 226, 30, 264, 24)
	_show_net_status.call_deferred(net_mark)
	# 右上は歯車の場所
	_rules_button(980, 24, 196)
	var choices:= [
		["LoungeMine", L.t("ui2.lounge.mine"), L.t("ui2.lounge.mine_about"), func():
			mine_relics = []
			show_page("mine")],
		["LoungeBet", L.t("ui2.lounge.bet"), L.t("ui2.lounge.bet_about", { "fee": BetData.cfg("entry_fee", 100) }), func(): show_page("party")],
		["LoungeFriend", L.t("ui2.friend.title"), L.t("ui2.lounge.friend_about"), func(): SceneSwap.go(get_tree(), UI2.FRIEND_SCENE)],
	]
	for i in choices.size():
		var one: Array = choices[i]
		var x:= 64.0 + i * 396.0
		var sheet:= _poster_frame(board, x, 66, 340, 350, [-2.0, 1.0, -1.0][i], false)
		UI2.add(sheet, UI2.label(String(one[1]), 28, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER, true), 10, 40, 320, 44)
		var about:= UI2.wrap_label(String(one[2]), 16, UI2.INK, 290)
		about.name = String(one[0]) + "About"
		UI2.add(sheet, about, 25, 100, 290, 160)
		# 点線の下：試合での HP・装甲の倍率（賭け試合は両方の団 2倍、友人戦は相手の団だけ 3倍）
		var rule:= ""
		if String(one[0]) == "LoungeBet":
			rule = L.t("ui2.lounge.friend_mult", { "hp": BetFight.hp_mult(), "armor": BetFight.armor_mult(), "foe_hp": BetFight.foe_hp_mult(), "foe_armor": BetFight.foe_armor_mult(), "foe_dmg": BetData.cfg("foe_damage_multiplier", 2) })
		elif String(one[0]) == "LoungeFriend":
			rule = L.t("ui2.lounge.friend_mult", { "hp": BetFight.hp_mult(), "armor": BetFight.armor_mult(), "foe_hp": BetFight.friend_hp_mult(), "foe_armor": BetFight.friend_armor_mult(), "foe_dmg": BetData.cfg("friend_damage_multiplier", 2) })
		if rule != "":
			var note:= UI2.wrap_label(rule, 14, Color(UI2.INK, 0.85), 290)
			note.name = String(one[0]) + "Rule"
			note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UI2.add(sheet, note, 25, 220, 290, 44)
		UI2.hit_area(board, x, 66, 340, 350, one[3]).name = String(one[0]) + "Sheet"
		var go:= UI2.button(L.t("ui2.lounge.go"), "red", 18)
		go.name = String(one[0])
		go.pressed.connect(one[3])
		UI2.add(sheet, go, 70, 284, 200, 46)
	_receptionist_and_line(said if said != "" else L.t("ui2.lounge.line"), 1006)
	said = ""
	_back_button(L.t("ui2.bet.back"), func(): SceneSwap.go(get_tree(), UI2.TAVERN_SCENE)).name = "LoungeBack"


func _show_net_status(mark: Label) -> void:
	var state:= await Net.ping()
	if not is_instance_valid(mark):
		return
	mark.text = L.t("ui2.net.status_" + state)
	mark.add_theme_color_override("font_color", Color("#8fd17a") if state == "ok" else (Color("#e08a7a") if state == "ng" else UI2.CREAM_DIM))
	mark.tooltip_text = L.t("ui2.net.status_tip", { "url": Net.url() }) if Net.enabled() else ""


# ================================================================ 0b. 自分の団：これまでの団を見て、共有コード（友人戦で使う写し）を作る

var mine_team:= ""
var mine_relics: Array = []
var mine_at:= 0


func _build_mine() -> void:
	_wood_backdrop()
	var list:= BetData.teams()
	if mine_team == "" or not list.any(func(t): return t["id"] == mine_team):
		mine_team = list[0]["id"] if not list.is_empty() else ""
		mine_relics = []
	var board:= _board(Color("#e9dcc0"))
	board.draw.connect(func():
		for i in 40:
			board.draw_line(Vector2(i * 23.0, 0), Vector2(i * 23.0, 442), Color(0.55, 0.42, 0.28, 0.12), 2.0))
	UI2.plaque(stage, L.t("ui2.lounge.mine"), 16 + 461, 28, 300, 34, 17)
	if list.is_empty():
		var none:= UI2.wrap_label(L.t("ui2.friend.no_teams"), 20, UI2.INK, 600)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI2.add(board, none, 153, 170, 600, 100)
	else:
		_team_list(board, list, 44, "mine")
	_receptionist_and_line(said if said != "" else L.t("ui2.lounge.mine_line"))
	said = ""
	_back_button(L.t("ui2.lounge.back"), func(): show_page("lounge")).name = "MineBack"
	_mine_column(BetData.team(mine_team) if mine_team != "" else {})


# 団の名前の下の行：「出自：〇〇」と、右端に難しさボーナスの札（難しさは左の一覧の札で分かるので、ここには書かない）
func _origin_line(face: Control, team_view: Dictionary) -> void:
	var row:= HBoxContainer.new()
	row.name = "OriginLine"
	row.add_theme_constant_override("separation", 8)
	var origin_label:= UI2.label(L.t("ui2.bet.origin_of", { "name": Origins.origin_name(team_view["origin"]) }), 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER)
	origin_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	origin_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(origin_label)
	var badge:= UI2.difficulty_bonus_badge(int(team_view.get("difficulty", 0)), 12)
	if badge != null:
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(badge)
	UI2.add(face, row, 10, 65, 280, 22)


# 右の列：選んだ団の顔ぶれ、備品の空き（3つ）、共有コード
func _mine_column(team_view: Dictionary) -> void:
	var face:= _right_column(L.t("ui2.lounge.share_head"))
	if team_view.is_empty():
		return
	UI2.add(face, UI2.label(team_view["name"], 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 37, 300, 30)
	_origin_line(face, team_view)
	var y:= _member_rows(face, team_view, 91, false)
	var relic_max:= int(BetData.cfg("relic_max", 3))
	var relics: Array = Array(team_view.get("relics", [])).filter(func(id): return BetData.is_match_supply(String(id)))
	mine_relics = mine_relics.filter(func(id): return id in relics)
	var forced_mine:= BetData.with_forced(mine_relics, relics, int(BetData.cfg("relic_max", 3)))
	mine_relics.clear()
	mine_relics.append_array(forced_mine)
	UI2.add(face, UI2.label(L.t("ui2.bet.relics_head", { "n": mine_relics.size(), "max": relic_max }), 15, UI2.GOLD_TEXT), 10, y + 2, 280, 22)
	y += 28
	y = _relic_slots(face, mine_relics, y)
	if relics.is_empty():
		UI2.add(face, UI2.label(L.t("ui2.bet.no_relics"), 13, UI2.CREAM_DIM), 14, y, 270, 22)
	_relic_picker(face, relics, mine_relics, y, 566, "mine")
	# 共有コード：押すとコピー。友人は友人戦の「団の写しを貼る」で使う
	var code:= FriendData.team_code(team_view, mine_relics)
	var code_button:= UI2.button("", "parchment", 13)
	code_button.name = "ShareCode"
	code_button.tooltip_text = L.t("ui2.lounge.code_tip")
	UI2.add(face, code_button, 10, 574, 280, 40)
	var shown:= UI2.label(L.t("ui2.lounge.code_short", { "code": code.left(18), "n": code.length() }), 12, UI2.INK)
	shown.clip_text = true
	UI2.add(code_button, shown, 8, 9, 264, 22)
	var copy:= UI2.button(L.t("ui2.lounge.copy_code"), "red", 18 if not Net.enabled() else 14)
	copy.name = "CopyShareCode"
	UI2.add(face, copy, 10, 620, 280 if not Net.enabled() else 136, 50)
	# サーバーを使うときは「掲示板に貼る」：ほかの人の賭け試合の相手に出るようになる
	# ベータ版では「傭兵団をサーバーに登録する」：相手に出るうえ、高めの稼ぎでランキングにも載る
	if Net.enabled():
		var beta:= Net.is_beta()
		var post:= UI2.button(L.t("ui2.lounge.list_team" if beta else "ui2.lounge.post_team").replace("\\n", "\n"), "dark", 13 if beta else 15)
		post.name = "PostTeam"
		post.tooltip_text = L.t("ui2.lounge.list_tip" if beta else "ui2.lounge.post_tip")
		UI2.add(face, post, 154, 620, 136, 50)
		# 1つの団は一度だけ登録できる
		var team_key:= String(team_view.get("id", ""))
		if beta and team_key in Array(BetData.data.get("listed_teams", [])):
			post.text = L.t("ui2.lounge.listed_done").replace("\\n", "\n")
			post.disabled = true
		post.pressed.connect(func():
			post.disabled = true
			Sfx.play("choice")
			var answer: Dictionary
			if beta:
				answer = await Net.list_team(code, BetData.profile())
			else:
				answer = await Net.upload_team(code)
			post.disabled = false
			if beta and (answer["ok"] or String(answer["error"]) == "already_listed"):
				var done_list: Array = BetData.data.get("listed_teams", [])
				if team_key not in done_list:
					done_list.append(team_key)
				BetData.data["listed_teams"] = done_list
				BetData.save()
				post.text = L.t("ui2.lounge.listed_done").replace("\\n", "\n")
				post.disabled = true
			var line:= stage.find_child("BetLine", true, false) as Label
			if line != null:
				var why:= String(answer["error"])
				var done:= L.t("ui2.lounge.listed", { "n": int(answer.get("earned", 0)) }) if beta else L.t("ui2.lounge.posted")
				line.text = UI2.lines(done if answer["ok"] else L.t("ui2.lounge.post_failed", { "why": L.t("ui2.net.error." + why) if L.has("ui2.net.error." + why) else why })))
	var do_copy:= func():
		Transfer.copy_text(code)
		Sfx.play("choice")
		var line:= stage.find_child("BetLine", true, false) as Label
		if line != null:
			line.text = UI2.lines(L.t("ui2.lounge.copied", { "n": code.length() }))
	code_button.pressed.connect(do_copy)
	copy.pressed.connect(do_copy)


# ================================================================ 共通の作り

func _wood_backdrop() -> void:
	var back:= ColorRect.new()
	back.color = Color("#3b2618")
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.draw.connect(func():
		for i in 18:
			var x:= i * 72.0 + 10.0
			back.draw_line(Vector2(x, 0), Vector2(x, 720), Color(0, 0, 0, 0.18), 2.0)
			back.draw_line(Vector2(x + 3, 0), Vector2(x + 3, 720), Color(1, 0.8, 0.5, 0.04), 1.0))


# 大きな板（左上）。inner は板の中の色。返すのは板の中の面（座標は板の左上から）
func _board(inner: Color) -> Panel:
	return UI2.wood_frame(stage, 16, 16, 922, 458, inner)


func _right_column(title: String) -> Panel:
	var face:= UI2.wood_frame(stage, 948, 16, 316, 690, UI2.DARK2)
	# 右上は歯車の場所なので、題は左へ寄せる
	UI2.plaque(stage, title, 948 + 122, 26, 200, 34, 17)
	return face


func _receptionist_and_line(text: String, width: float = 680.0) -> Label:
	UI2.receptionist_bust(stage, 16, 486, 232, 220)
	var box_x:= 258.0
	var line:= UI2.dialog(stage, box_x, 494, width, 100, L.t("ui2.speaker.bookie"), text, 19)
	line.name = "BetLine"
	return line


# ================================================================ 闘技場のきまり（闘技場だけのルールの一覧）

const RULE_COUNT:= 6


func _rules_button(x: float, y: float, w: float) -> Button:
	var open:= UI2.button(L.t("ui2.bet.rules_button"), "dark", 15)
	open.name = "RulesButton"
	open.pressed.connect(func():
		Sfx.play("tab")
		_open_rules())
	UI2.add(stage, open, x, y, w, 34)
	return open


func _open_rules() -> void:
	var cover:= ColorRect.new()
	cover.name = "RulesCover"
	cover.color = Color(0, 0, 0, 0.6)
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	stage.add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.z_index = 20
	cover.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed:
			cover.queue_free())
	var sheet:= UI2.gold_double(cover, 200, 40, 880, 640, Color(0.1, 0.07, 0.05, 1.0))
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	UI2.plaque(sheet, L.t("ui2.bet.rules_title"), 440, 16, 300, 36, 18)
	var args:= { "fee": BetData.cfg("entry_fee", 100), "loss": BetData.cfg("loss_cap", 3), "win": BetData.cfg("win_cap", 12),
		"hp": BetFight.hp_mult(), "foe": BetFight.foe_hp_mult(), "foe_armor": BetFight.foe_armor_mult(), "dmg": BetData.cfg("foe_damage_multiplier", 2), "relics": BetData.cfg("relic_max", 3), "turns": BetFight.turn_limit() }
	var list:= VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	for i in RULE_COUNT:
		var line:= UI2.wrap_label("・" + L.t("ui2.bet.rules.%d" % (i + 1), args), 17, UI2.CREAM, 800)
		list.add_child(line)
	UI2.add(sheet, list, 40, 70, 800, 500)
	var close:= UI2.button(L.t("ui2.bet.rules_close"), "red", 17)
	close.name = "RulesClose"
	close.pressed.connect(func():
		Sfx.play("tab")
		cover.queue_free())
	UI2.add(sheet, close, 340, 576, 200, 46)


# 戻るボタン：どのページでも同じ場所（左下、受付嬢の絵の下の方）・同じ形。決めるボタンは右下の赤
func _back_button(text: String, action: Callable) -> Button:
	return UI2.top_back(stage, text, action)


func _bottom_band() -> Panel:
	return UI2.wood_frame(stage, 258, 604, 680, 102, UI2.DARK2)


func _team_color(origin: String) -> Color:
	for one in Admin.json(ORIGIN_SCREEN).get("origins", []):
		if one.get("origin", "") == origin:
			return Color(String(one.get("banner_color", "#6b2a26")))
	return Color("#6b2a26")


func _origin_members(origin: String) -> Array:
	for one in Admin.json(ORIGIN_SCREEN).get("origins", []):
		if one.get("origin", "") == origin:
			return one.get("members", [])
	return []


func _stars(tier: int) -> String:
	return "★".repeat(clampi(tier, 1, 5))


# 団の顔ぶれ（顔の小さな絵を横に並べる）
func _portrait_row(parent: Node, keys: Array, cx: float, y: float, size: float, gap: float = 4.0) -> void:
	var total:= keys.size() * size + maxf(keys.size() - 1, 0) * gap
	var x:= cx - total / 2.0
	for key in keys:
		UI2.add(parent, UI2.portrait(String(key), size), x, y, size, size)
		x += size + gap


func _member_keys(team_view: Dictionary) -> Array:
	var keys: Array = []
	for member in team_view.get("members", []):
		var pack: Dictionary = member.get("pack", {})
		keys.append(UI2.portrait_key(String(member.get("type_id", pack.get("type_id", ""))), String(pack.get("kin", ""))))
	return keys


# 右の列の傭兵の行（顔・名前・兵種・★・HP）。hp_bar のときは HP の棒を出す。
func _member_rows(face: Panel, team_view: Dictionary, top: float, hp_bar: bool, highlight: Array = []) -> float:
	var y:= top
	var members: Array = team_view.get("members", [])
	var row_h:= 52.0 if members.size() <= 5 else maxf(40.0, 280.0 / members.size())
	var mult:= BetFight.hp_mult()
	var recovered:= BetData.take_recovered() if hp_bar else 0
	for i in members.size():
		var member: Dictionary = members[i]
		# 試合での強さ（HP・装甲の倍率と、団の難しさの上乗せ。挑戦中は取ったごほうびも）
		var merc:= BetBoons.run_merc(i, member, int(team_view.get("difficulty", 0))) if hp_bar and BetData.in_run() else BetData.merc_of(member)
		if not (hp_bar and BetData.in_run()):
			BetFight.boost(merc, int(team_view.get("difficulty", 0)))
		var lit:= i in highlight
		var row:= UI2.panel(Color(1, 0.9, 0.7, 0.07) if not lit else Color(0.5, 0.38, 0.12, 0.45), UI2.GOLD if lit else Color(UI2.GOLD, 0.25), 2 if lit else 1, 4)
		row.name = "Member%d" % i
		UI2.add(face, row, 10, y, 280, row_h - 4)
		var size:= row_h - 10
		UI2.add(row, UI2.merc_face(merc, size), 4, 3, size, size)
		var name_label:= UI2.label(MercTypes.shown_name(merc.display_name), 16, UI2.CREAM)
		UI2.add(row, name_label, size + 12, 2, 120, 22)
		# 骸骨は「農民兵」などの元の職でなく、骸骨として書く（記録の画面と同じ）
		var job_text:= RunEnd.kin_job_of(merc)
		if job_text == "":
			job_text = merc.job_name
		var job:= UI2.label(job_text if hp_bar else "%s・HP %d" % [job_text, merc.max_hp], 13, UI2.CREAM_DIM)
		UI2.add(row, job, size + 12 + (name_label.get_minimum_size().x + 8 if hp_bar else 0), 4 if hp_bar else 24, 140, 18 if hp_bar else 18)
		var stars:= UI2.label(_stars(merc.tier), 14, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
		UI2.add(row, stars, 180, 2, 92, 20)
		if lit:
			var mark:= UI2.panel(Color("#3a7a4a"), UI2.GOLD, 1, 3)
			UI2.add(row, mark, 218, -6, 50, 20)
			UI2.add(mark, UI2.label(L.t("ui2.bet.target"), 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), 0, 0, 50, 20)
		if hp_bar:
			# 持ち越した今の HP と装甲（HP の最大は HP 倍率をかけたあと）
			var now:= BetData.member_state(i, merc.max_hp, merc.max_armor())
			_meter(row, size + 12, 26, 112, 8, int(now["hp"]), int(now["max_hp"]), Color("#c8463a"))
			UI2.add(row, UI2.label("%d/%d" % [now["hp"], now["max_hp"]], 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT), 196, 20, 76, 16)
			if int(now["max_armor"]) > 0:
				_meter(row, size + 12, 37, 112, 5, int(now["armor"]), int(now["max_armor"]), Color("#6a8ab0"))
				UI2.add(row, UI2.label(L.t("ui2.bet.armor_n", { "a": now["armor"], "max": now["max_armor"] }), 11, Color("#9ab4d0"), HORIZONTAL_ALIGNMENT_RIGHT), 176, 33, 96, 14)
			if recovered > 0:
				_flash_recovered(row, size + 12, 20, recovered)
		y += row_h
	return y


func _meter(parent: Node, x: float, y: float, w: float, h: float, value: int, top: int, color: Color) -> void:
	var bar:= UI2.panel(Color("#1a1210"), Color(UI2.GOLD, 0.3), 1, 2)
	UI2.add(parent, bar, x, y, w, h)
	UI2.add(bar, UI2.panel(color, Color.TRANSPARENT, 0, 2), 0, 0, w * clampf(float(value) / maxf(top, 1), 0.0, 1.0), h)


# 試合のあとに回復した分を「＋25%」として一瞬見せる
func _flash_recovered(parent: Node, x: float, y: float, percent: int) -> void:
	var note:= UI2.label(L.t("ui2.bet.recovered", { "n": percent }), 14, Color("#8ee07a"), HORIZONTAL_ALIGNMENT_LEFT, true)
	note.name = "Recovered"
	note.add_theme_constant_override("outline_size", 4)
	note.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	note.z_index = 5
	UI2.add(parent, note, x + 30, y, 80, 18)
	var fade:= note.create_tween()
	fade.tween_interval(1.4)
	fade.tween_property(note, "modulate:a", 0.0, 0.6)
	fade.tween_callback(note.queue_free)


func _relic_name(id: String) -> String:
	return Supplies.relic_name(id) if id != "" else ""


# 備品の印：備品のアイコン（カーソルで説明、右クリックで詳しい説明）
func _relic_dot(parent: Node, id: String, x: float, y: float, r: float = 8.0) -> void:
	if not Supplies.SUPPLIES.has(id):
		return
	var chip:= Supplies.chip(id, int(r * 2.4))
	chip.name = "Supply_%s" % id
	chip.set_meta(UI.TIP_INSTANT, true)
	parent.add_child(chip)
	chip.position = Vector2(x - r * 0.2, y - r * 0.2)


# ================================================================ 1. 出す団を選ぶ

func _build_party() -> void:
	_wood_backdrop()
	team_list = BetData.teams()
	if chosen_team == "" or not team_list.any(func(t): return t["id"] == chosen_team):
		var open:= team_list.filter(func(t): return not t["entered"] or Net.is_beta())
		chosen_team = open[0]["id"] if not open.is_empty() else (team_list[0]["id"] if not team_list.is_empty() else "")
		chosen_relics = []
	var board:= _board(Color("#e9dcc0"))
	board.draw.connect(func():
		for i in 40:
			board.draw_line(Vector2(i * 23.0, 0), Vector2(i * 23.0, 442), Color(0.55, 0.42, 0.28, 0.12), 2.0))
	_captain_tag(board)
	UI2.plaque(stage, L.t("ui2.bet.pick_team"), 16 + 461, 28, 300, 34, 17)
	if team_list.is_empty():
		var none:= UI2.wrap_label(L.t("ui2.bet.no_team"), 20, UI2.INK, 600)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI2.add(board, none, 153, 170, 600, 100)
	else:
		_team_list(board, team_list, 70, "party")
	var spare:= UI2.button(L.t("ui2.bet.spare_pick"), "gold", 15)
	spare.name = "SparePick"
	spare.pressed.connect(open_spare_teams)
	UI2.add(board, spare, 640, 18, 250, 40)
	_receptionist_and_line(said if said != "" else L.t("ui2.bet.line_party", { "fee": BetData.cfg("entry_fee", 100) }))
	_back_button(L.t("ui2.lounge.back"), func(): show_page("lounge")).name = "PartyBack"
	_party_band()
	_party_column()
	_admin_strip([[L.t("ui2.admin.make_team"), func():
		BetData.make_test_team()
		show_page("party")], [L.t("ui2.admin.reset_bet"), func():
		BetData.reset()
		chosen_team = ""
		show_page("party")]])


func _captain_tag(board: Panel) -> void:
	var prof:= BetData.profile()
	var tag:= UI2.panel(Color(UI2.DARK, 0.92), UI2.GOLD, 1, 4)
	tag.name = "CaptainTag"
	# 左上は「戻る」ボタンの場所なので、団長の札は並べ替えのタブの右へ
	UI2.add(board, tag, 340, 60, 232, 46)
	Crest.make(tag, Crest.of_profile(prof), 22, 25, 17)
	UI2.add(tag, UI2.label(L.t("ui2.bet.owner_head", { "name": prof["owner"] }), 15, UI2.CREAM), 44, 3, 170, 22)
	UI2.add(tag, UI2.label("「%s」" % prof["hitokoto"], 12, UI2.CREAM_DIM), 44, 25, 170, 20)
	UI2.add(tag, UI2.label("✎", 16, UI2.GOLD_TEXT), 210, 4, 20, 20)
	UI2.hit_area(tag, 0, 0, 232, 50, open_profile).name = "EditProfile"


# 団の一覧（1団1行）。並べ方のタブ・成功した遠征の数・行（色の帯・名前と出自・顔・難しさ・賭け試合の成績・遠征を終えた日）
var team_sort:= "new"
var team_scroll:= 0


# 太字に見せる（同じ色の細い縁）
func _bold(label: Label, color: Color) -> Label:
	label.add_theme_constant_override("outline_size", 1)
	label.add_theme_color_override("font_outline_color", color)
	return label


# 一覧の顔のための傭兵（作り直しは重いので、中身が同じなら使い回す）
static var _merc_cache:= {}


func _cached_merc(member: Dictionary) -> Merc:
	var key:= hash(member.get("pack", member))
	if not _merc_cache.has(key):
		_merc_cache[key] = BetData.merc_of(member)
	return _merc_cache[key]


# 団の名前を変える小さな窓
func open_rename(team_view: Dictionary, back_page: String) -> void:
	var win:= _open_overlay(380, 230, 520, 250, L.t("ui2.teams.rename_head"))
	var edit:= LineEdit.new()
	edit.name = "RenameEdit"
	edit.text = String(team_view.get("name", ""))
	edit.max_length = BetData.TEAM_NAME_MAX
	_style_edit(edit)
	UI2.add(win, edit, 30, 70, 460, 46)
	var count:= UI2.label("", 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	UI2.add(win, count, 290, 120, 200, 20)
	var refresh:= func(_t = ""):
		count.text = L.t("ui2.bet.count_chars", { "n": edit.text.length(), "max": BetData.TEAM_NAME_MAX })
	edit.text_changed.connect(refresh)
	refresh.call()
	UI2.add(win, UI2.label(L.t("ui2.teams.rename_note"), 12, UI2.CREAM_DIM), 30, 124, 260, 20)
	var cancel:= UI2.button(L.t("ui2.bet.cancel"), "dark", 16)
	cancel.pressed.connect(close_overlay)
	UI2.add(win, cancel, 60, 176, 180, 48)
	var save:= UI2.button(L.t("ui2.bet.save"), "red", 16)
	save.name = "RenameSave"
	var do_save:= func(_t = ""):
		if BetData.rename_team(String(team_view["id"]), edit.text):
			Sfx.play("choice")
			close_overlay()
			show_page(back_page)
		else:
			Sfx.play("deny")
	save.pressed.connect(do_save)
	edit.text_submitted.connect(do_save)
	UI2.add(win, save, 280, 176, 180, 48)
	edit.grab_focus.call_deferred()


func _sorted_teams(list: Array) -> Array:
	var sorted:= list.duplicate()
	match team_sort:
		"level":
			sorted.sort_custom(func(a, b): return int(a["difficulty"]) > int(b["difficulty"]) or (int(a["difficulty"]) == int(b["difficulty"]) and int(a.get("order", 0)) < int(b.get("order", 0))))
		"wins":
			sorted.sort_custom(func(a, b):
				var wa:= int(Dictionary(a.get("result", {})).get("w", -1))
				var wb:= int(Dictionary(b.get("result", {})).get("w", -1))
				return wa > wb or (wa == wb and int(a.get("order", 0)) < int(b.get("order", 0))))
	return sorted


func _team_list(board: Panel, list: Array, top: float, for_page: String) -> void:
	var x:= 18.0
	for key in ["new", "level", "wins"]:
		var tab:= UI2.button(L.t("ui2.teams.sort_" + key), "dark" if team_sort == key else "parchment", 14)
		tab.name = "Sort_" + key
		tab.custom_minimum_size = Vector2(0, 30)
		tab.pressed.connect(func():
			Sfx.play("tab")
			team_sort = key
			team_scroll = 0
			show_page(for_page))
		UI2.add(board, tab, x, top, 0, 30)
		x += tab.get_minimum_size().x + 8.0
	var count:= _bold(UI2.label(L.t("ui2.teams.count", { "n": list.size() }), 15, UI2.INK, HORIZONTAL_ALIGNMENT_RIGHT), UI2.INK)
	UI2.add(board, count, 560, top + 4, 330, 24)
	var scroll:= ScrollContainer.new()
	scroll.name = "TeamListScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(board, scroll, 8, top + 38, 890, 442 - top - 46)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.custom_minimum_size.x = 870
	scroll.add_child(box)
	var picked_id:= mine_team if for_page == "mine" else chosen_team
	var picked_row: Control = null
	for team_view in _sorted_teams(list):
		var row:= _team_row(team_view, team_view["id"] == picked_id, for_page, scroll)
		box.add_child(row)
		if team_view["id"] == picked_id:
			picked_row = row
	var keep:= team_scroll
	team_scroll = 0
	# 選び直したときはスクロールの位置を残す。はじめて開いたときは、選んでいる団が見えるように
	var settle:= func():
		await get_tree().process_frame
		if not is_instance_valid(scroll):
			return
		if keep > 0:
			scroll.scroll_vertical = keep
		elif picked_row != null and is_instance_valid(picked_row):
			scroll.ensure_control_visible(picked_row)
	settle.call()


func _team_row(team_view: Dictionary, picked: bool, for_page: String, scroll: ScrollContainer) -> Control:
	var w:= 866.0
	var h:= 54.0
	var used: bool = team_view["entered"] and for_page == "party" and not Net.is_beta()
	var row:= Button.new()
	row.name = "TeamRow_%s" % team_view["id"]
	row.flat = true
	row.focus_mode = Control.FOCUS_NONE
	row.custom_minimum_size = Vector2(w, h)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		row.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var color:= _team_color(String(team_view["origin"]))
	row.draw.connect(func():
		var hover:= row.is_hovered()
		row.draw_rect(Rect2(Vector2(2, 2), Vector2(w - 2, h - 2)), Color(0, 0, 0, 0.12), true)
		row.draw_rect(Rect2(Vector2.ZERO, Vector2(w - 2, h - 2)), Color("#f6eedc") if not used else Color("#ddd3bf"), true)
		row.draw_rect(Rect2(Vector2.ZERO, Vector2(9, h - 2)), color, true)
		if picked:
			row.draw_rect(Rect2(Vector2(1, 1), Vector2(w - 4, h - 4)), UI2.GOLD, false, 3.0)
		elif hover:
			row.draw_rect(Rect2(Vector2(1, 1), Vector2(w - 4, h - 4)), Color(UI2.GOLD, 0.6), false, 2.0)
		else:
			row.draw_rect(Rect2(Vector2.ZERO, Vector2(w - 2, h - 2)), Color(UI2.INK_DIM, 0.35), false, 1.0))
	row.mouse_entered.connect(func():
		hover_sound.play()
		row.queue_redraw())
	row.mouse_exited.connect(row.queue_redraw)
	var ink:= UI2.INK if not used else UI2.INK_DIM
	var name_label:= _bold(UI2.label(String(team_view["name"]), 19, ink, HORIZONTAL_ALIGNMENT_LEFT), ink)
	name_label.clip_text = true
	UI2.add(row, name_label, 22, 2, 270, 28)
	UI2.add(row, UI2.label(L.t("ui2.bet.origin_of", { "name": Origins.origin_name(String(team_view["origin"])) }), 12, UI2.INK_DIM), 22, 30, 270, 18)
	var members: Array = Array(team_view.get("members", [])).slice(0, 6)
	var face:= 40.0 if members.size() <= 5 else 32.0
	for k in members.size():
		UI2.add(row, UI2.merc_face(_cached_merc(members[k]), face), 300.0 + k * (face + 4.0), (h - face) / 2.0 - 1.0, face, face)
	var badge:= UI2.panel(Color("#2a1a10"), Color(UI2.GOLD, 0.5), 1, 4)
	UI2.add(row, badge, 522, 9, 92, 34)
	UI2.add(badge, _bold(UI2.label(L.t("ui2.teams.level", { "n": team_view["difficulty"] }), 15, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER), UI2.GOLD_TEXT), 0, 5, 92, 24)
	var result: Dictionary = team_view.get("result", {})
	# 出場済みの団は、今週のランキングでの順位も（ランキングは一定時間ごとに取り寄せ直す）
	var head_text:= L.t("ui2.teams.bet_head")
	if not result.is_empty() and int(result.get("gold", 0)) > 0:
		head_text += "　" + L.t("ui2.teams.week_rank", { "n": _week_place(int(result["gold"])) })
	UI2.add(row, UI2.label(head_text, 11, UI2.INK_DIM if result.is_empty() else Color("#8a6a1a")), 630, 5, 150, 16)
	var result_text:= L.t("ui2.teams.not_yet")
	if not result.is_empty():
		var champion: bool = int(result.get("w", 0)) >= int(BetData.cfg("win_cap", 12))
		result_text = L.t("ui2.teams.result_champion" if champion else "ui2.teams.result", { "w": result["w"], "l": result["l"], "gold": result["gold"] })
	elif used:
		result_text = L.t("ui2.bet.used")
	var result_color: Color = ink if not result.is_empty() else UI2.INK_DIM
	UI2.add(row, _bold(UI2.label(result_text, 15, result_color, HORIZONTAL_ALIGNMENT_LEFT), result_color) if not result.is_empty() else UI2.label(result_text, 15, result_color), 630, 22, 140, 24)
	var date: Dictionary = Dictionary(team_view.get("stats", {})).get("date", {}) if team_view.get("stats") is Dictionary else {}
	if date.has("month"):
		UI2.add(row, UI2.label(L.t("ui2.teams.ended", { "m": int(date["month"]), "d": int(date.get("day", 1)) }), 12, UI2.INK_DIM, HORIZONTAL_ALIGNMENT_RIGHT), 700, 18, 154, 18)
	if picked:
		var tag:= UI2.panel(UI2.GOLD, Color.TRANSPARENT, 0, 8)
		UI2.add(row, tag, 770, -2, 72, 18)
		UI2.add(tag, UI2.label(L.t("ui2.teams.picked"), 11, Color("#2a1a10"), HORIZONTAL_ALIGNMENT_CENTER, true), 0, 0, 72, 18)
	elif used:
		UI2.add(row, UI2.label(L.t("ui2.bet.used"), 12, Color("#b8322a"), HORIZONTAL_ALIGNMENT_RIGHT, true), 700, 0, 154, 18)
	for child in row.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 名前の横の「✎」：賭け試合に出たことのない団だけ、名前を変えられる
	var pen:= UI2.button("", "ghost", 14)
	pen.name = "RenameTeam"
	var pen_mark:= UI2.label("✎", 16, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER)
	pen_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(pen, pen_mark, 0, 1, 28, 24)
	pen.custom_minimum_size = Vector2(28, 26)
	pen.focus_mode = Control.FOCUS_NONE
	var renamable: bool = not bool(team_view.get("entered", false))
	pen.disabled = not renamable
	pen.tooltip_text = L.t("ui2.teams.rename_tip" if renamable else "ui2.teams.rename_locked")
	pen.set_meta(UI.TIP_INSTANT, true)
	pen.pressed.connect(func():
		team_scroll = scroll.scroll_vertical
		open_rename(team_view, for_page))
	var name_font:= name_label.get_theme_font("font")
	var name_w: float = name_font.get_string_size(name_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_label.get_theme_font_size("font_size")).x if name_font != null else 200.0
	UI2.add(row, pen, minf(22.0 + name_w + 8.0, 262.0), 4, 28, 26)
	if not renamable:
		pen.modulate = Color(1, 1, 1, 0.45)
	row.tooltip_text = L.t("ui2.teams.row_tip")
	row.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			open_detail(team_view))
	row.pressed.connect(func():
		if used:
			Sfx.play("deny")
			return
		team_scroll = scroll.scroll_vertical
		Sfx.play("tab")
		if for_page == "mine":
			mine_team = team_view["id"]
			mine_relics = []
		else:
			chosen_team = team_view["id"]
			chosen_relics = []
		show_page(for_page))
	return row


func _banner(board: Panel, team_view: Dictionary, x: float, y: float, for_page: String = "party") -> void:
	var picked: bool = team_view["id"] == (mine_team if for_page == "mine" else chosen_team)
	# 自分の団のページでは、賭け試合に出た団も選べる（共有コードはいつでも作れる）
	var used: bool = team_view["entered"] and for_page == "party" and not Net.is_beta()
	var w:= 236.0
	var h:= 340.0
	var color:= _team_color(team_view["origin"])
	if used:
		color = color.darkened(0.45)
	var node:= Control.new()
	node.name = "Banner_%s" % team_view["id"]
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(board, node, x, y, w, h)
	node.draw.connect(func():
		var notch:= 34.0
		var pts:= PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(w / 2.0, h - notch), Vector2(0, h)])
		if picked:
			var glow:= PackedVector2Array([Vector2(-6, -6), Vector2(w + 6, -6), Vector2(w + 6, h + 8), Vector2(w / 2.0, h - notch + 8), Vector2(-6, h + 8)])
			node.draw_colored_polygon(glow, Color(UI2.GOLD, 0.55))
		node.draw_colored_polygon(pts, color)
		var closed:= pts.duplicate()
		closed.append(pts[0])
		node.draw_polyline(closed, UI2.GOLD if picked else Color(UI2.GOLD, 0.5), 3.0 if picked else 2.0, true)
		var inner:= PackedVector2Array([Vector2(10, 10), Vector2(w - 10, 10), Vector2(w - 10, h - 14), Vector2(w / 2.0, h - notch - 6), Vector2(10, h - 14), Vector2(10, 10)])
		node.draw_polyline(inner, Color(UI2.GOLD, 0.35), 1.0, true))
	var state: Dictionary = BetData.data["teams"].get(team_view["id"], {})
	UI2.emblem(node, BetData.emblem_color(int(state.get("emblem", BetData.profile()["emblem"]))), w / 2.0, 52, 26)
	var name_label:= UI2.label(team_view["name"], 24, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true)
	UI2.add(node, name_label, 6, 88, w - 12, 36)
	UI2.add(node, UI2.label(L.t("ui2.bet.origin_of", { "name": Origins.origin_name(team_view["origin"]) }), 13, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER), 6, 122, w - 12, 20)
	var keys:= _member_keys(team_view)
	_portrait_row(node, keys.slice(0, 6), w / 2.0, 150, 34 if keys.size() <= 5 else 30, 3)
	UI2.add(node, UI2.label(L.t("ui2.bet.finished_short", { "n": team_view["difficulty"] }), 14, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER), 6, 204, w - 12, 22)
	var result: Dictionary = team_view.get("result", {})
	var result_text:= L.t("ui2.bet.result_none") if result.is_empty() else L.t("ui2.bet.result_line", { "w": result["w"], "l": result["l"], "gold": result["gold"] })
	if used and result.is_empty():
		result_text = L.t("ui2.bet.used")
	UI2.add(node, UI2.label(result_text, 13, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER), 6, 228, w - 12, 20)
	var detail:= UI2.button(L.t("ui2.bet.detail"), "gold", 14)
	detail.name = "Detail"
	detail.custom_minimum_size = Vector2(124, 32)
	detail.pressed.connect(open_detail.bind(team_view))
	UI2.add(node, detail, w / 2.0 - 62, 258, 124, 32)
	if used:
		UI2.stamp(node, L.t("ui2.bet.used"), Color("#c0392b"), w / 2.0, 140, 170, 56, -14, 26)
	else:
		var pick:= UI2.hit_area(node, 0, 0, w, 250, func():
			if for_page == "mine":
				mine_team = team_view["id"]
				mine_relics = []
				Sfx.play("tab")
				show_page("mine")
				return
			chosen_team = team_view["id"]
			chosen_relics = []
			show_page("party"))
		pick.name = "PickTeam"
		node.move_child(pick, 0)


func _party_band() -> void:
	var band:= _bottom_band()
	var fee:= int(BetData.cfg("entry_fee", 100))
	var cols:= [[L.t("ui2.bet.fee"), fee], [L.t("ui2.bet.wallet"), BetData.wallet()],
		[L.t("ui2.bet.my_best"), int(BetData.data.get("best", 0))]]
	for i in cols.size():
		var x:= 18.0 + i * 160.0
		UI2.add(band, UI2.label(cols[i][0], 13, UI2.CREAM_DIM), x, 8, 140, 20)
		UI2.add(band, _gold_amount(int(cols[i][1]), 24), x, 30, 150, 40)
		if i > 0:
			var sep:= UI2.panel(Color(UI2.GOLD, 0.25), Color.TRANSPARENT, 0, 0)
			UI2.add(band, sep, x - 14, 12, 1, 60)
	var rank:= UI2.button("", "gold", 17)
	rank.name = "RankingButton"
	UI2.add(band, rank, 500, 6, 152, 74)
	UI2.add(rank, UI2.label(L.t("ui2.bet.ranking"), 18, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER), 0, 6, 152, 30)
	var top: Array = BetData.ranking("this_week")
	UI2.add(rank, UI2.label(L.t("ui2.bet.top_week", { "gold": top[0][5] if not top.is_empty() else 0 }), 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER), 0, 40, 152, 22)
	rank.pressed.connect(open_ranking)


func _party_column() -> void:
	var face:= _right_column(L.t("ui2.bet.picked_team"))
	var team_view:= BetData.team(chosen_team) if chosen_team != "" else {}
	if team_view.is_empty():
		return
	UI2.add(face, UI2.label(team_view["name"], 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 37, 300, 30)
	_origin_line(face, team_view)
	var y:= _member_rows(face, team_view, 91, false)
	var relic_max:= int(BetData.cfg("relic_max", 3))
	var relics: Array = team_view["relics"]
	# はじめてこの団を選んだときだけ、先頭から3つを入れておく（全部外しても入れ直さない）
	if relics_filled_for != chosen_team:
		relics_filled_for = chosen_team
		if chosen_relics.is_empty():
			chosen_relics = relics.slice(0, relic_max)
		# 仕込みを2枚付けられる備品などは、必ず持っていく
		var forced:= BetData.with_forced(chosen_relics, relics, relic_max)
		chosen_relics.clear()
		chosen_relics.append_array(forced)
	UI2.add(face, UI2.label(L.t("ui2.bet.relics_head", { "n": chosen_relics.size(), "max": relic_max }), 15, UI2.GOLD_TEXT), 10, y + 2, 280, 22)
	y += 28
	y = _relic_slots(face, chosen_relics, y)
	if relics.is_empty():
		UI2.add(face, UI2.label(L.t("ui2.bet.no_relics"), 13, UI2.CREAM_DIM), 14, y, 270, 22)
		y += 26
	_relic_picker(face, relics, chosen_relics, y, 584, "party")
	var note:= UI2.wrap_label(L.t("ui2.bet.relics_note"), 11, UI2.CREAM_DIM, 290)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI2.add(face, note, 5, 586, 290, 30)
	_enter_button(face, team_view, 10, 618, 280, 50)


# 持っていく備品の空きの枠（選んだ備品が左から入る）。次の y を返す
func _relic_slots(face: Panel, picked: Array, y: float) -> float:
	var relic_max:= int(BetData.cfg("relic_max", 3))
	for i in relic_max:
		var slot:= UI2.panel(Color(0, 0, 0, 0.35), Color(UI2.GOLD, 0.7 if i < picked.size() else 0.3), 1, 4)
		slot.name = "RelicSlot%d" % i
		UI2.add(face, slot, 10 + i * 96, y, 88, 40)
		if i < picked.size():
			slot.set_meta(UI.TIP_INSTANT, true)
			slot.tooltip_text = Relics.text_of(String(picked[i]))
			_relic_dot(slot, String(picked[i]), 6, 6, 11)
			# 名前は切らずに2行まで折り返す
			var tag:= UI2.wrap_label(_relic_name(String(picked[i])), 11, UI2.CREAM, 48)
			tag.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY if L.lang == L.SOURCE else TextServer.AUTOWRAP_WORD_SMART
			tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			tag.add_theme_constant_override("line_spacing", -2)
			UI2.add(slot, tag, 39, 1, 48, 38)
		else:
			UI2.add(slot, UI2.label(L.t("ui2.lounge.empty_slot"), 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER), 0, 10, 88, 20)
	return y + 48


# 備品の候補（多いときはスクロール）。picked に選んだ備品が入る。押すたびにページを作り直す（スクロールの位置は残す）
var relic_scroll:= 0


# 備品の一覧の並べ方（手に入れた順／格の高い順／名前順）。選んだ並べ方は画面を開き直しても残す
const RELIC_SORTS:= ["got", "grade", "name"]
var relic_sort:= "got"


func _sorted_relics(relics: Array) -> Array:
	var list:= relics.duplicate()
	match relic_sort:
		"grade":
			var got:= relics.duplicate()
			list.sort_custom(func(a, b):
				var ga:= Grades.ORDER.find(Grades.of_supply(String(a)))
				var gb:= Grades.ORDER.find(Grades.of_supply(String(b)))
				return ga > gb if ga != gb else got.find(a) < got.find(b))
		"name":
			list.sort_custom(func(a, b): return _relic_name(String(a)) < _relic_name(String(b)))
	return list


func _relic_picker(face: Panel, relics: Array, picked: Array, top: float, bottom: float, page_name: String) -> void:
	var relic_max:= int(BetData.cfg("relic_max", 3))
	# 並べ方の切り替え（一覧の上に小さく）
	if relics.size() > 1:
		var sort_x:= 10.0
		for mode in RELIC_SORTS:
			var sort_button:= UI2.button(L.t("ui2.bet.relic_sort_" + mode), "ghost" if mode != relic_sort else "dark", 12)
			sort_button.name = "RelicSort_" + mode
			var sort_w:= 92.0
			UI2.add(face, sort_button, sort_x, top, sort_w, 22)
			sort_x += sort_w + 4
			sort_button.pressed.connect(func():
				if relic_sort == mode:
					return
				relic_sort = mode
				relic_scroll = 0
				Sfx.play("toggle_on")
				show_page(page_name))
		top += 26
	relics = _sorted_relics(relics)
	var scroll:= ScrollContainer.new()
	scroll.name = "RelicScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(face, scroll, 10, top, 286, maxf(bottom - top, 40.0))
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.custom_minimum_size.x = 272
	scroll.add_child(box)
	for id in relics:
		var on: bool = id in picked
		var row:= UI2.button("", "ghost", 14)
		row.name = "Relic_%s" % id
		row.set_meta(UI.TIP_INSTANT, true)
		row.custom_minimum_size = Vector2(272, 28)
		box.add_child(row)
		UI2.add(row, UI2.label("☑" if on else "☐", 18, UI2.GOLD_TEXT if on else UI2.CREAM_DIM), 8, 2, 22, 24)
		_relic_dot(row, id, 34, 6)
		UI2.add(row, UI2.label(_relic_name(id), 14, UI2.CREAM if on else UI2.CREAM_DIM), 58, 3, 200, 22)
		row.tooltip_text = Relics.text_of(id)
		if BetData.forced_relic(id):
			row.tooltip_text = Relics.text_of(id) + "\n" + L.t("ui2.bet.relic_forced")
		row.pressed.connect(func():
			if id in picked and BetData.forced_relic(id):
				# 必ず持っていく備品は外せない
				Sfx.play("deny")
				return
			if id in picked:
				picked.erase(id)
				Sfx.play("toggle_off")
			elif picked.size() < relic_max:
				picked.append(id)
				Sfx.play("toggle_on")
			else:
				Sfx.play("deny")
			relic_scroll = scroll.scroll_vertical
			show_page(page_name))
	var keep:= relic_scroll
	relic_scroll = 0
	(func(): if is_instance_valid(scroll): scroll.scroll_vertical = keep).call_deferred()


func _enter_button(parent: Node, team_view: Dictionary, x: float, y: float, w: float, h: float) -> Button:
	var enter:= UI2.button(L.t("ui2.bet.enter", { "fee": BetData.cfg("entry_fee", 100) }), "red", 19)
	# 参加料の「金」は金貨の印（文字のすぐ右に、ボタンの真ん中に並べる）
	var words:= enter.text
	enter.text = ""
	var line:= HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.add_theme_constant_override("separation", 6)
	var word_label:= UI2.label(words, 19, Color.WHITE)
	word_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(word_label)
	var coin:= UI2.picture(GOLD_ICON)
	coin.custom_minimum_size = Vector2(22, 22)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(coin)
	enter.add_child(line)
	enter.name = "EnterButton"
	var block:= BetData.can_enter(team_view)
	enter.disabled = block != ""
	if block == "gold":
		enter.tooltip_text = L.t("ui2.bet.short_gold")
	elif block == "same":
		enter.tooltip_text = L.t("ui2.bet.same_team")
	elif block == "today_done":
		enter.tooltip_text = L.t("ui2.bet.today_done")
		# 押せない理由をボタンの上に書く（指で遊ぶ人にも分かるように）
		word_label.text = L.t("ui2.bet.today_done_short")
		coin.visible = false
	enter.pressed.connect(func():
		# 団長名と紋章を決める前なら、先に決めてもらう（ランキングに出るので）
		if not BetData.profile_set():
			open_profile()
			return
		if BetData.enter(team_view, chosen_relics):
			Sfx.play("buy")
			chosen_offer = 1
			show_page("opponent"))
	UI2.add(parent, enter, x, y, w, h)
	return enter


# ================================================================ 2. 団長のプロフィール

func open_profile() -> void:
	var prof:= BetData.profile().duplicate()
	var win:= _open_overlay(140, 34, 1000, 652, L.t("ui2.bet.profile_head"))
	var crest:= Crest.of_profile(prof)
	var owner_max:= int(BetData.cfg("profile.owner_name_max", 10))
	var word_max:= int(BetData.cfg("profile.hitokoto_max", 16))
	var owner_edit:= LineEdit.new()
	var word_edit:= LineEdit.new()
	var preview_box:= Control.new()
	# あとで中身を入れる呼び出し（ラムダは作ったときの変数を写すので、辞書に入れて差し替える）
	var hooks:= { "refresh": func(): pass }
	var refresh_preview:= func(): hooks["refresh"].call()
	# 紋章：形・模様・地の色・模様の色・印・印の色を ◀ ▶ で選んで組み合わせる
	UI2.add(win, UI2.label(L.t("ui2.bet.emblem"), 16, UI2.GOLD_TEXT), 30, 50, 200, 24)
	var big:= Control.new()
	big.name = "CrestPreview"
	big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(win, big, 30, 82, 128, 128)
	big.draw.connect(func():
		big.draw_circle(Vector2(64, 64), 64, Color(0, 0, 0, 0.25))
		Crest.draw(big, crest, Vector2(64, 64), 56))
	var rows:= [["shape", Crest.SHAPES.size()], ["pattern", Crest.PATTERNS.size()], ["color", Crest.COLORS.size()],
		["color2", Crest.COLORS.size()], ["symbol", Crest.SYMBOLS.size()], ["symbol_color", Crest.SYMBOL_COLORS.size()]]
	var value_labels:= {}
	var swatches:= {}
	var name_of:= func(key: String) -> String:
		match key:
			"shape":
				return L.t("crest.shape." + Crest.SHAPES[crest["shape"]])
			"pattern":
				return L.t("crest.pattern." + Crest.PATTERNS[crest["pattern"]])
			"symbol":
				return L.t("crest.symbol." + Crest.SYMBOLS[crest["symbol"]])
		return ""
	var redraw_crest:= func():
		for key in value_labels:
			(value_labels[key] as Label).text = name_of.call(key)
		for key in swatches:
			var list: Array = Crest.SYMBOL_COLORS if key == "symbol_color" else Crest.COLORS
			(swatches[key] as ColorRect).color = Color(list[crest[key]])
		big.queue_redraw()
		refresh_preview.call()
	for k in rows.size():
		var key: String = rows[k][0]
		var count: int = rows[k][1]
		var y:= 74.0 + k * 34.0
		UI2.add(win, UI2.label(L.t("crest.row." + key), 14, UI2.CREAM_DIM), 176, y + 6, 96, 22)
		for dir in [-1, 1]:
			var step:= UI2.button("◀" if dir < 0 else "▶", "ghost", 13)
			step.name = "Crest_%s_%s" % [key, "prev" if dir < 0 else "next"]
			step.custom_minimum_size = Vector2(32, 30)
			step.pressed.connect(func():
				crest[key] = posmod(int(crest[key]) + dir, count)
				Sfx.play("tab")
				redraw_crest.call())
			UI2.add(win, step, 272 if dir < 0 else 430, y, 32, 30)
		if key in ["color", "color2", "symbol_color"]:
			var swatch:= ColorRect.new()
			swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
			UI2.add(win, swatch, 312, y + 4, 110, 22)
			swatches[key] = swatch
		else:
			var value:= UI2.label("", 14, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
			UI2.add(win, value, 308, y + 5, 118, 22)
			value_labels[key] = value
	var dice:= UI2.button(L.t("crest.random"), "ghost", 13)
	dice.name = "CrestRandom"
	dice.custom_minimum_size = Vector2(0, 30)
	dice.pressed.connect(func():
		crest = Crest.normalized({ "shape": randi() % Crest.SHAPES.size(), "pattern": randi() % Crest.PATTERNS.size(), "color": randi() % Crest.COLORS.size(),
			"color2": randi() % Crest.COLORS.size(), "symbol": randi() % Crest.SYMBOLS.size(), "symbol_color": randi() % Crest.SYMBOL_COLORS.size() })
		Sfx.play("flip")
		redraw_crest.call())
	UI2.add(win, dice, 44, 220, 100, 30)
	# 団長名・ひとこと
	UI2.add(win, UI2.label(L.t("ui2.bet.owner_name"), 16, UI2.GOLD_TEXT), 30, 288, 200, 24)
	var owner_count:= UI2.label("", 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	UI2.add(win, owner_count, 280, 290, 190, 20)
	owner_edit.name = "OwnerEdit"
	owner_edit.text = prof["owner"]
	owner_edit.max_length = owner_max
	_style_edit(owner_edit)
	UI2.add(win, owner_edit, 30, 312, 440, 42)
	# おまかせ：団長名・ひとことを、用意した中から選んで入れる
	var owner_dice:= UI2.button(L.t("crest.random"), "ghost", 13)
	owner_dice.name = "OwnerRandom"
	owner_dice.pressed.connect(func():
		var pool:= L.t("ui2.bet.random_owners").split("|")
		owner_edit.text = pool[randi() % pool.size()].left(owner_max)
		Sfx.play("flip")
		refresh_preview.call())
	UI2.add(win, owner_dice, 160, 286, 90, 26)
	UI2.add(win, UI2.label(L.t("ui2.bet.hitokoto"), 16, UI2.GOLD_TEXT), 30, 366, 200, 24)
	var word_count:= UI2.label("", 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	UI2.add(win, word_count, 280, 368, 190, 20)
	word_edit.name = "HitokotoEdit"
	word_edit.text = prof["hitokoto"]
	word_edit.max_length = word_max
	_style_edit(word_edit)
	UI2.add(win, word_edit, 30, 390, 440, 42)
	var word_dice:= UI2.button(L.t("crest.random"), "ghost", 13)
	word_dice.name = "HitokotoRandom"
	word_dice.pressed.connect(func():
		var pool:= L.t("ui2.bet.random_words").split("|")
		var pick: String = pool[randi() % pool.size()]
		while pool.size() > 1 and pick == word_edit.text:
			pick = pool[randi() % pool.size()]
		word_edit.text = pick.left(word_max)
		Sfx.play("flip")
		refresh_preview.call())
	UI2.add(win, word_dice, 160, 364, 90, 26)
	UI2.add(win, UI2.label(L.t("ui2.bet.examples"), 13, UI2.CREAM_DIM), 30, 442, 300, 20)
	var examples:= L.t("ui2.bet.examples_list").split("|")
	for i in examples.size():
		var ex:= UI2.button(examples[i], "ghost", 14)
		ex.name = "Example%d" % i
		ex.alignment = HORIZONTAL_ALIGNMENT_LEFT
		ex.pressed.connect(func():
			word_edit.text = examples[i].left(word_max)
			refresh_preview.call())
		UI2.add(win, ex, 30, 466 + i * 36, 440, 32)
	UI2.add(win, UI2.label(L.t("ui2.bet.mask_note"), 12, UI2.CREAM_DIM), 30, 580, 440, 20)
	# 右：相手の張り紙での見え方
	UI2.add(win, UI2.label(L.t("ui2.bet.preview"), 16, UI2.GOLD_TEXT), 520, 50, 300, 24)
	UI2.add(win, preview_box, 0, 0, 1000, 652)
	preview_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hooks["refresh"] = func():
		owner_count.text = L.t("ui2.bet.count_chars", { "n": owner_edit.text.length(), "max": owner_max })
		word_count.text = L.t("ui2.bet.count_chars", { "n": word_edit.text.length(), "max": word_max })
		for child in preview_box.get_children():
			child.queue_free()
		var team_view:= BetData.team(chosen_team) if chosen_team != "" else {}
		var poster_data:= { "team": team_view.get("name", "—"), "owner": BetData.clean(owner_edit.text, owner_max),
			"hitokoto": BetData.clean(word_edit.text, word_max), "difficulty": team_view.get("difficulty", 0), "strength": "even",
			"keys": _member_keys(team_view) }
		var poster:= _poster(preview_box, poster_data, 600, 84, 280, 340, 3.0, false, true)
		Crest.make(poster, crest, 42, 296, 24)
	owner_edit.text_changed.connect(func(_t): refresh_preview.call())
	word_edit.text_changed.connect(func(_t): refresh_preview.call())
	redraw_crest.call()
	var note:= UI2.wrap_label("%s\n%s" % [L.t("ui2.bet.profile_note"), L.t("ui2.bet.profile_note2")], 12, UI2.CREAM_DIM, 420)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI2.add(win, note, 540, 470, 420, 40)
	var cancel:= UI2.button(L.t("ui2.bet.cancel"), "dark", 17)
	cancel.name = "ProfileCancel"
	cancel.pressed.connect(close_overlay)
	UI2.add(win, cancel, 560, 572, 180, 50)
	var save:= UI2.button(L.t("ui2.bet.save"), "red", 17)
	save.name = "ProfileSave"
	save.pressed.connect(func():
		BetData.set_profile(int(crest["color"]), owner_edit.text, word_edit.text, crest)
		close_overlay()
		show_page(page)
		# 初めて決めたあとは、闘技場のきまりの案内へ
		_first_arena_guide.call_deferred())
	UI2.add(win, save, 760, 572, 200, 50)


func _style_edit(edit: LineEdit) -> void:
	edit.add_theme_font_size_override("font_size", 19)
	edit.set_meta(UI.SMALL_OK, "プロフィールの入力")
	edit.add_theme_stylebox_override("normal", UI2.box_style(UI2.PARCHMENT, UI2.GOLD, 2, 3, 10))
	edit.add_theme_stylebox_override("focus", UI2.box_style(UI2.PARCHMENT, UI2.GOLD_TEXT, 2, 3, 10))
	edit.add_theme_color_override("font_color", UI2.INK)
	edit.add_theme_color_override("caret_color", UI2.INK)


# ================================================================ 3. 団の詳細

func open_detail(team_view: Dictionary, can_enter: bool = true) -> void:
	var win:= _open_overlay(16, 12, 1248, 696, L.t("ui2.bet.team_detail"))
	# 団の名前は上に1行で、その下に団長・成績などを1行で（重ならないように）
	var title:= UI2.label(team_view.get("name", ""), 28, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true)
	title.clip_text = true
	UI2.add(win, title, 24, 40, 760, 40)
	var result: Dictionary = team_view.get("result", {})
	var result_text:= L.t("ui2.bet.result_none") if result.is_empty() and not team_view.get("entered", false) else (L.t("ui2.bet.used") if result.is_empty() else L.t("ui2.bet.result_line", { "w": result["w"], "l": result["l"], "gold": result["gold"] }))
	var stats: Dictionary = team_view.get("stats", {})
	var date: Dictionary = stats.get("date", {})
	var parts:= [result_text, "%s %s" % [L.t("ui2.bet.stat_kills"), stats.get("kills", 0)], "%s %s" % [L.t("ui2.bet.stat_gold"), L.t("ui2.bet.gold_n", { "n": stats.get("gold", 0) })],
		"%s %s" % [L.t("ui2.bet.stat_fallen"), L.t("ui2.bet.people", { "n": stats.get("fallen", 0) })]]
	if not date.is_empty():
		parts.append(L.t("ui2.bet.date", { "m": date.get("month", "-"), "d": date.get("day", "-") }))
	var owner:= String(team_view.get("owner", ""))
	if owner != "":
		parts.push_front(L.t("ui2.friend.owner_line", { "owner": owner, "hitokoto": team_view.get("hitokoto", "") }))
	var info:= UI2.label("　｜　".join(parts), 14, UI2.CREAM_DIM)
	info.clip_text = true
	info.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UI2.add(win, info, 26, 80, 1196, 24)
	# 団の中身は「デッキと装備」と同じ形（1人1行で、装備と札が見える）
	var mercs: Array = []
	for member in team_view.get("members", []):
		mercs.append(BetData.merc_of(member))
	var scroll:= ScrollContainer.new()
	scroll.name = "MemberScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(win, scroll, 12, 108, 1224, 512)
	var sheet:= RunEnd.team_sheet(mercs, team_view.get("relics", []).slice(0, 3), String(team_view.get("origin", "survivors")), int(team_view.get("difficulty", 0)), self, UI2.GOLD_TEXT)
	sheet.name = "TeamSheet"
	sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(sheet)
	UI2.add(win, UI2.label(L.t("ui2.bet.sheet_note", { "n": BetFight.hp_mult(), "a": BetFight.armor_mult() }), 13, UI2.CREAM_DIM), 24, 636, 800, 22)
	if can_enter and team_view.has("id") and BetData.team(team_view["id"]).size() > 0:
		_enter_button(win, team_view, 916, 626, 316, 52)


func _detail_row(merc: Merc, popup: Panel, popup_label: Label) -> Control:
	var row:= PanelContainer.new()
	row.add_theme_stylebox_override("panel", UI2.box_style(Color(1, 0.9, 0.7, 0.06), Color(UI2.GOLD, 0.3), 1, 4, 6))
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	row.add_child(line)
	var who:= Control.new()
	who.custom_minimum_size = Vector2(170, 66)
	line.add_child(who)
	UI2.add(who, UI2.portrait(UI2.merc_portrait_key(merc), 54), 0, 6, 54, 54)
	UI2.add(who, UI2.label(MercTypes.shown_name(merc.display_name), 17, UI2.CREAM), 62, 0, 110, 24)
	UI2.add(who, UI2.label("%s　%s" % [merc.job_name, _stars(merc.tier)], 13, UI2.CREAM_DIM), 62, 24, 120, 20)
	var mult:= BetFight.hp_mult()
	UI2.add(who, UI2.label(L.t("ui2.bet.hp_armor", { "hp": merc.max_hp * mult, "armor": merc.max_armor() * BetFight.armor_mult() }), 12, UI2.CREAM_DIM), 62, 44, 120, 20)
	var cards:= HFlowContainer.new()
	cards.add_theme_constant_override("h_separation", 6)
	cards.add_theme_constant_override("v_separation", 6)
	cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(cards)
	for card_path in merc.cards:
		var fitting:= merc.fitting_on(card_path)
		var data:= load(card_path) as CardData
		if data == null:
			continue
		for copy in int(merc.cards[card_path]):
			var fitted: bool = copy == 0 and fitting != ""
			var tile:= UI2.button("", "parchment", 14)
			tile.custom_minimum_size = Vector2(98, 52 if fitted else 40)
			if fitted:
				tile.add_theme_stylebox_override("normal", UI2.box_style(UI2.PARCHMENT, UI2.GOLD, 3, 4, 4))
				tile.add_theme_stylebox_override("hover", UI2.box_style(UI2.PARCHMENT.lightened(0.1), UI2.GOLD_TEXT, 3, 4, 4))
			var name_label:= UI2.label(data.shown_name(), 13, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER)
			name_label.clip_text = true
			UI2.add(tile, name_label, 2, 2, 94, 22 if fitted else 36)
			tile.tooltip_text = UI.glue(data.shown_name())
			if fitted:
				var chip:= UI2.panel(Color("#6a4a1a"), UI2.GOLD, 1, 6)
				UI2.add(tile, chip, 6, 26, 86, 20)
				var chip_text:= UI2.label("＋" + Fittings.fitting_name(fitting), 11, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
				chip_text.clip_text = true
				UI2.add(chip, chip_text, 2, 0, 82, 20)
				tile.pressed.connect(func():
					popup_label.text = "%s ＋ %s\n%s" % [data.shown_name(), Fittings.fitting_name(fitting), Fittings.describe(fitting)]
					var at: Vector2 = tile.get_global_rect().position - (popup.get_parent() as Control).get_global_rect().position
					popup.size = Vector2(384, 80)
					popup.position = Vector2(clampf(at.x, 10, 800), clampf(at.y + 56, 60, 580))
					popup.visible = true)
			cards.add_child(tile)
	return row


# ================================================================ 4. ランキング

func open_ranking(week: String = "this_week") -> void:
	var win:= _open_overlay(130, 20, 1020, 680, L.t("ui2.bet.rank_head"))
	for i in 2:
		var key: String = ["this_week", "last_week"][i]
		var tab:= UI2.button(L.t("ui2.bet.this_week" if i == 0 else "ui2.bet.last_week"), "gold" if key != week else "dark", 16)
		tab.name = "Tab_%s" % key
		if key == week:
			tab.add_theme_stylebox_override("normal", UI2.box_style(Color("#e0a83a"), UI2.GOLD, 2, 16, 6))
			tab.add_theme_color_override("font_color", UI2.INK)
		else:
			tab.add_theme_stylebox_override("normal", UI2.box_style(UI2.DARK, UI2.GOLD, 2, 16, 6))
		tab.pressed.connect(func():
			close_overlay()
			open_ranking(key))
		UI2.add(win, tab, 28 + i * 110, 48, 100, 36)
	var span: Array = BetData.week_span(week)
	var note:= UI2.label(L.t("ui2.bet.rank_note", { "from": span[0], "to": span[1] }), 16, UI2.CREAM)
	note.name = "RankSpan"
	UI2.add(win, note, 268, 54, 560, 24)
	var cols:= L.t("ui2.bet.rank_cols").split("|")
	var col_x:= [30, 116, 486, 666, 820]
	for i in cols.size():
		UI2.add(win, UI2.label(cols[i], 12, UI2.CREAM_DIM), col_x[i], 94, 200, 18)
	var rows:= BetData.ranking(week)
	# サーバーを使うときは、まだ取り寄せていない週を取り寄せて、開き直す
	if Net.enabled() and not Net.ranking_cache.has(week) and not ranking_asked.has(week):
		ranking_asked[week] = true
		_fetch_ranking.call_deferred(week)
	# 上位から（サーバーは 300位まで）。下へスクロールして見る。自分の行は下に固定
	var mine:= _my_rank_row(rows)
	var list_h:= 430.0 if not mine.is_empty() else 510.0
	var scroll:= ScrollContainer.new()
	scroll.name = "RankScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(win, scroll, 0, 114, 1000, list_h)
	var holder:= Control.new()
	holder.name = "RankRows"
	holder.custom_minimum_size = Vector2(990, rows.size() * 54.0)
	scroll.add_child(holder)
	var y:= 0.0
	for row in rows:
		_rank_row(holder, row, y, false)
		y += 54
	if not mine.is_empty():
		_rank_row(win, mine, 114 + list_h + 12, true)
	UI2.add(win, UI2.label(L.t("ui2.bet.rank_click"), 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER), 0, 640, 1000, 20)


# 仮の傭兵団から、自分の団を選ぶ（選んだ団は、遠征の記録の団と同じく「出す団」の一覧に並ぶ）
func open_spare_teams() -> void:
	var win:= _open_overlay(130, 20, 1020, 680, L.t("ui2.bet.spare_head"))
	UI2.add(win, UI2.label(L.t("ui2.bet.spare_note"), 13, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER), 0, 52, 1020, 22)
	var teams:= BetData.spare_teams()
	var have: Dictionary = BetData.data.get("made_teams", {})
	for i in teams.size():
		var view: Dictionary = teams[i]
		var col:= i % 2
		var row:= i / 2
		var x:= 24.0 + col * 492.0
		var y:= 82.0 + row * 82.0
		var card:= UI2.panel(Color(UI2.DARK, 0.9), Color(UI2.GOLD, 0.5), 1, 4)
		card.name = "Spare%d" % i
		UI2.add(win, card, x, y, 480, 76)
		UI2.add(card, UI2.label(String(view.get("name", "")), 16, UI2.CREAM), 10, 4, 300, 24)
		var sub:= L.t("ui2.bet.owner", { "name": view.get("owner", "") })
		UI2.add(card, UI2.label(sub, 12, UI2.CREAM_DIM), 10, 28, 300, 18)
		_portrait_row(card, view.get("members", []).map(func(m): return UI2.portrait_key(String(m.get("type_id", "")))), 150, 46, 26, 3)
		var taken: bool = have.has("k" + String(view.get("id", "")))
		var pick:= UI2.button(L.t("ui2.bet.spare_taken" if taken else "ui2.bet.spare_take"), "dark" if taken else "red", 14)
		pick.name = "SpareTake%d" % i
		pick.pressed.connect(func():
			var id:= BetData.adopt_team(view)
			Sfx.play("hire")
			chosen_team = id
			chosen_relics = []
			var listed:= BetData.teams()
			for k in listed.size():
				if listed[k]["id"] == id:
					team_at = maxi(k - 1, 0)
			close_overlay()
			show_page("party"))
		UI2.add(card, pick, 350, 18, 118, 40)


func _my_rank_row(rows: Array = []) -> Array:
	var best:= 0
	var best_team: Dictionary = {}
	for one in BetData.teams():
		var result: Dictionary = one.get("result", {})
		if not result.is_empty() and int(result["gold"]) >= best:
			best = int(result["gold"])
			best_team = one
	if best_team.is_empty():
		return []
	var result: Dictionary = best_team["result"]
	# 自分の順位：自分より稼いだ行の数 ＋1
	var place:= 1
	for row in rows:
		if int(row[5]) > best:
			place += 1
	var prof:= BetData.profile()
	var me:= String(prof.get("owner", ""))
	me = "%s（%s）" % [me, L.t("ui2.bet.you")] if me != "" else L.t("ui2.bet.you")
	return [place, best_team["name"], me, best_team["origin"], "%d-%d" % [result["w"], result["l"]], best, String(prof.get("hitokoto", "")), best_team["id"], "", Crest.of_profile(prof)]


var ranking_asked:= {}


func _fetch_ranking(week: String) -> void:
	if await Net.fetch_ranking(week) and is_inside_tree() and find_child("RankRow*", true, false) != null:
		open_ranking(week)


func _rank_row(win: Control, row: Array, y: float, mine: bool) -> void:
	var panel:= UI2.panel(Color(1, 0.9, 0.7, 0.07) if not mine else Color(0.45, 0.33, 0.1, 0.5), UI2.GOLD if mine else Color(UI2.GOLD, 0.25), 2 if mine else 1, 4)
	panel.name = "RankRow%d" % int(row[0])
	UI2.add(win, panel, 20, y, 960, 48)
	var rank:= int(row[0])
	var rank_color: Color = { 1: Color("#e8b84a"), 2: Color("#c8ccd4"), 3: Color("#c87a3a") }.get(rank, UI2.CREAM_DIM)
	UI2.add(panel, UI2.label(str(rank), 22 if rank <= 3 else 18, rank_color, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 4, 60, 40)
	# 団の紋章（サーバーの記録に無ければ、団の名前から決まった紋章）
	var crest: Dictionary = row[9] if row.size() > 9 and row[9] is Dictionary and not (row[9] as Dictionary).is_empty() else _name_crest(String(row[1]))
	Crest.make(panel, crest, 80, 24, 18)
	# NPC の団は、名前の前に灰色の「NPC」の札（遊ぶ人の団とすぐ見分けられるように）
	var name_x:= 106.0
	if BetData.is_npc_name(String(row[1]), String(row[2])):
		var npc_tag:= UI2.panel(Color("#5a6b7a"), Color("#2a3540"), 1, 6)
		npc_tag.name = "NpcTag"
		UI2.add(panel, npc_tag, 106, 4, 44, 20)
		UI2.add(npc_tag, UI2.label("NPC", 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 0, 44, 20)
		name_x = 156.0
	UI2.add(panel, UI2.label(String(row[1]), 17, UI2.CREAM), name_x, 2, 456 - name_x, 24)
	var who:= L.t("ui2.bet.rank_player", { "name": row[2] }) + ("　「%s」" % row[6] if String(row[6]) != "" else "")
	UI2.add(panel, UI2.label(who, 12, UI2.CREAM_DIM), 106, 24, 360, 20)
	UI2.add(panel, UI2.label(Origins.origin_name(String(row[3])), 14, UI2.CREAM), 466, 12, 170, 24)
	var wl:= String(row[4]).split("-")
	UI2.add(panel, UI2.label(L.t("ui2.bet.wins_losses", { "w": wl[0], "l": wl[1] if wl.size() > 1 else "0" }), 14, UI2.CREAM), 646, 12, 150, 24)
	UI2.add(panel, UI2.label("%s 金" % _commas(int(row[5])) if L.lang == "ja" else L.t("ui2.bet.gold_n", { "n": _commas(int(row[5])) }), 20, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT), 760, 6, 180, 36)
	UI2.hit_area(panel, 0, 0, 960, 48, func():
		if row.size() > 7 and String(row[7]) != "":
			open_detail(BetData.team(String(row[7])))
		else:
			_open_net_rank_team(row))


# サーバーのランキングの団：その団の写しのコードを取り寄せて、その中身で見せる（取れなければ仮の顔ぶれ）
func _open_net_rank_team(row: Array) -> void:
	var code:= ""
	if row.size() > 8 and String(row[8]) != "":
		code = await Net.team_code(String(row[8]))
	if is_inside_tree():
		open_detail(_net_rank_team(row, code))


func _net_rank_team(row: Array, code: String = "") -> Dictionary:
	if code != "":
		var read:= FriendData.read_team(code)
		if read.get("ok", false):
			var view: Dictionary = read["team"]
			var wl:= String(row[4]).split("-")
			view["entered"] = true
			view["result"] = { "w": int(wl[0]), "l": int(wl[1]) if wl.size() > 1 else 0, "gold": int(row[5]) }
			if not view.has("stats"):
				view["stats"] = { "kills": 0, "gold": 0, "fallen": 0, "date": {} }
			return view
	return _mock_team(row)


func _name_crest(name: String) -> Dictionary:
	var h:= absi(hash(name))
	return Crest.normalized({ "shape": h % Crest.SHAPES.size(), "pattern": (h / 7) % Crest.PATTERNS.size(), "color": (h / 63) % Crest.COLORS.size(),
		"color2": (h / 511) % Crest.COLORS.size(), "symbol": 1 + (h / 4093) % (Crest.SYMBOLS.size() - 1), "symbol_color": (h / 49999) % Crest.SYMBOL_COLORS.size() })


# 金額を「数＋金貨の印」で
const GOLD_ICON:= "res://images/icons/gold.png"


func _gold_amount(n: int, size: int) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var number:= UI2.label(str(n), size, UI2.GOLD_TEXT)
	number.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(number)
	var coin:= UI2.picture(GOLD_ICON)
	coin.custom_minimum_size = Vector2(size, size)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(coin)
	return row


# 今週のランキングでの順位（その稼ぎより多く稼いだ団の数 ＋1）
func _week_place(gold: int) -> int:
	var place:= 1
	for row in BetData.ranking("this_week"):
		if int(row[5]) > gold:
			place += 1
	return place


# ランキングを一定時間ごとに取り寄せ直す（自分の団の順位も新しくなる）
const RANK_REFRESH_SECONDS:= 300.0


func _start_rank_refresh() -> void:
	if not Net.enabled():
		return
	_refresh_rank_now()
	var timer:= Timer.new()
	timer.name = "RankRefresh"
	timer.wait_time = RANK_REFRESH_SECONDS
	timer.autostart = true
	add_child(timer)
	timer.timeout.connect(_refresh_rank_now)


func _refresh_rank_now() -> void:
	if await Net.fetch_ranking("this_week") and is_inside_tree() and page in ["party", "mine"] and (overlay == null or not is_instance_valid(overlay)):
		show_page(page)


func _commas(n: int) -> String:
	var s:= str(n)
	var out:= ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return s + out


# 仮のランキングの団（顔ぶれは出自の最初の顔ぶれで作る）
func _mock_team(row: Array) -> Dictionary:
	var members: Array = []
	for one in _origin_members(String(row[3])):
		var type_id:= BetData._type_of_portrait(String(one.get("portrait", "peasant")))
		var merc:= Merc.new(type_id if MercTypes.TYPES.has(type_id) else "peasant", "")
		members.append({ "name": merc.called(), "type_id": merc.type_id, "pack": SaveGame.pack_merc(merc) })
	var wl:= String(row[4]).split("-")
	return { "name": row[1], "origin": row[3], "difficulty": 10, "members": members, "relics": BetData.pick_relics(String(row[1]), []),
		"entered": true, "result": { "w": int(wl[0]), "l": int(wl[1]) if wl.size() > 1 else 0, "gold": int(row[5]) },
		"stats": { "kills": 0, "gold": 0, "fallen": 0, "date": {} } }


# ================================================================ 5. 控え室：次の相手を選ぶ

func _current_team() -> Dictionary:
	return BetData.team(String(BetData.run().get("team", "")))


func _build_opponent() -> void:
	_wood_backdrop()
	var board:= _board(Color("#c9a06a"))
	_cork(board)
	UI2.plaque(stage, L.t("ui2.bet.pick_opp"), 16 + 461, 28, 280, 34, 17)
	_rules_button(724, 26, 196)
	# 酒場へ戻れる（挑戦はそのまま。次に闘技場へ入ると、この続きから）
	_back_button(L.t("ui2.bet.back"), func(): SceneSwap.go(get_tree(), UI2.TAVERN_SCENE)).name = "OpponentBack"
	var opps:= BetData.opponents()
	chosen_offer = clampi(chosen_offer, 0, opps.size() - 1)
	for i in opps.size():
		var opp: Dictionary = opps[i]
		var keys: Array = opp.get("members", []).map(func(m): return UI2.portrait_key(String(m)))
		var poster_data:= { "team": opp.get("team", ""), "owner": opp.get("owner", ""), "hitokoto": opp.get("hitokoto", ""),
			"difficulty": opp.get("difficulty", 0), "strength": opp.get("strength", "even"), "keys": keys, "pay": opp.get("pay", 0), "rank": opp.get("rank_badge", ""),
			"earned": opp.get("earned", 0), "npc": opp.get("npc", false) }
		var left:= 30.0 + maxf(888.0 - 296.0 * opps.size(), 0.0) / 2.0
		var poster:= _poster(board, poster_data, left + i * 296, 58, 262, 370, [-2.5, 2.0, -1.5][i % 3], i == chosen_offer, false)
		UI2.hit_area(poster, 0, 0, 262, 370, func():
			if chosen_offer != i:
				Sfx.play("flip")
			chosen_offer = i
			show_page("opponent")).name = "Offer%d" % i
	var opp_now: Dictionary = opps[chosen_offer]
	var word:= L.t("ui2.bet.word_" + String(opp_now.get("strength", "even")))
	var line:= said if said != "" else L.t("ui2.bet.line_opp", { "team": opp_now.get("team", ""), "word": word, "pay": opp_now.get("pay", 0) })
	if said == "" and BetData.run().get("results", []).is_empty():
		line = L.t("ui2.bet.line_cheer_first") + "\n" + line
	said = ""
	_receptionist_and_line(line)
	_record_band()
	var face:= _own_column(L.t("ui2.bet.my_team"), [])
	var fight:= UI2.button(L.t("ui2.bet.fight"), "red", 19)
	fight.name = "FightButton"
	fight.pressed.connect(func():
		BetData.run()["opponent"] = opp_now
		BetData.run()["phase"] = "arena"
		BetData.save()
		Sfx.play("march")
		show_page("arena"))
	UI2.add(face, fight, 10, 618, 280, 50)


func _cork(board: Panel) -> void:
	board.draw.connect(func():
		var rng:= RandomNumberGenerator.new()
		rng.seed = 7
		for i in 900:
			var p:= Vector2(rng.randf() * 906, rng.randf() * 442)
			board.draw_circle(p, rng.randf_range(0.8, 2.2), Color(0.45, 0.3, 0.15, rng.randf_range(0.08, 0.25))))


# 張り紙（相手の団・プロフィールの見え方）
func _poster(parent: Node, info: Dictionary, x: float, y: float, w: float, h: float, angle: float, lit: bool, small: bool) -> Control:
	var node:= Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(parent, node, x, y, w, h)
	node.pivot_offset = Vector2(w / 2.0, 20)
	node.rotation_degrees = angle
	node.draw.connect(func():
		if lit:
			node.draw_rect(Rect2(Vector2(-7, -7), Vector2(w + 14, h + 14)), Color(UI2.GOLD, 0.45), true)
			node.draw_rect(Rect2(Vector2(-4, -4), Vector2(w + 8, h + 8)), UI2.GOLD_TEXT, false, 3.0)
		node.draw_rect(Rect2(Vector2(3, 4), Vector2(w, h)), Color(0, 0, 0, 0.22), true)
		node.draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), UI2.PARCHMENT, true)
		node.draw_rect(Rect2(Vector2(6, 6), Vector2(w - 12, h - 12)), Color(UI2.INK_DIM, 0.25), false, 1.0)
		node.draw_circle(Vector2(w / 2.0, 12), 6, Color("#b8322a"))
		node.draw_circle(Vector2(w / 2.0 - 1.5, 10.5), 2, Color(1, 1, 1, 0.5))
		var dash_y:= 186.0 if not small else 176.0
		var dx:= 20.0
		while dx < w - 20:
			node.draw_line(Vector2(dx, dash_y), Vector2(dx + 6, dash_y), Color(UI2.INK_DIM, 0.6), 1.0)
			dx += 11.0)
	UI2.add(node, UI2.label(String(info.get("team", "")), 22, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER, true), 8, 26, w - 16, 34)
	# NPC の団は、右上に「NPC」の札
	if info.get("npc", false):
		var npc_tag:= UI2.panel(Color("#5a6b7a"), Color("#2a3540"), 1, 8)
		UI2.add(node, npc_tag, w - 62, 8, 52, 22)
		UI2.add(npc_tag, UI2.label("NPC", 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 0, 52, 22)
	UI2.add(node, UI2.label(L.t("ui2.bet.owner", { "name": info.get("owner", "") }), 14, UI2.INK_DIM.darkened(0.2), HORIZONTAL_ALIGNMENT_CENTER), 8, 60, w - 16, 22)
	var word:= UI2.label("「%s」" % info.get("hitokoto", ""), 13, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER)
	word.clip_text = true
	UI2.add(node, word, 8, 82, w - 16, 22)
	var keys: Array = info.get("keys", [])
	_portrait_row(node, keys.slice(0, 6), w / 2.0, 116, 46 if keys.size() <= 4 else 38, 3)
	UI2.add(node, UI2.label(L.t("ui2.bet.team_hardship"), 14, UI2.INK_DIM.darkened(0.2)), 20, 192, 120, 24)
	UI2.add(node, UI2.label(str(info.get("difficulty", 0)), 18, UI2.INK, HORIZONTAL_ALIGNMENT_RIGHT), w - 80, 190, 60, 26)
	var row_y:= 216.0
	if info.has("earned"):
		UI2.add(node, UI2.label(L.t("ui2.bet.their_earned"), 14, UI2.INK_DIM.darkened(0.2)), 20, row_y, 120, 24)
		UI2.add(node, UI2.label(L.t("ui2.bet.gold_n", { "n": info["earned"] }), 18, UI2.INK, HORIZONTAL_ALIGNMENT_RIGHT), w - 130, row_y - 2, 110, 26)
		row_y += 26.0
	if info.has("pay"):
		UI2.add(node, UI2.label(L.t("ui2.bet.payout"), 14, UI2.INK_DIM.darkened(0.2)), 20, row_y, 120, 24)
		var pay:= UI2.label(L.t("ui2.bet.gold_n", { "n": info["pay"] }), 22, Color("#a8781a"), HORIZONTAL_ALIGNMENT_RIGHT)
		UI2.add(node, pay, w - 130, row_y - 6, 110, 32)
	if String(info.get("rank", "")) != "":
		var badge:= UI2.panel(Color("#e0b84a"), Color("#8a6a1a"), 1, 10)
		UI2.add(node, badge, 26, 270, 110, 24)
		UI2.add(badge, UI2.label(L.t("ui2.bet.rank_mark", { "text": info["rank"] }), 12, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER), 0, 0, 110, 24)
	var strength:= String(info.get("strength", "even"))
	UI2.stamp(node, L.t("ui2.bet." + strength), UI2.STRENGTH_COLORS.get(strength, UI2.GOLD), w / 2.0, h - 54 if not small else h - 48, 136, 54, -10, 28)
	return node


func _record_band() -> void:
	var band:= _bottom_band()
	UI2.add(band, UI2.label(L.t("ui2.bet.record"), 15, UI2.GOLD_TEXT), 16, 10, 80, 24)
	# 今回の稼ぎ（相手の格は、これと相手の稼いだ額で決まる）
	var earned_label:= UI2.label(L.t("ui2.bet.my_earned", { "n": BetData.earned_now() }), 12, UI2.CREAM_DIM)
	earned_label.name = "EarnedNow"
	UI2.add(band, earned_label, 16, 36, 84, 20)
	var results: Array = BetData.run().get("results", [])
	UI2.record_dots(band, 100, 14, results, int(BetData.cfg("win_cap", 12)), 40.0, 12.0)
	UI2.add(band, UI2.label(L.t("ui2.bet.lives"), 13, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER), 592, 8, 60, 18)
	var lives:= Control.new()
	lives.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(band, lives, 592, 30, 60, 30)
	var cap:= int(BetData.cfg("loss_cap", 3))
	var left:= cap - BetData.losses()
	lives.draw.connect(func():
		for i in cap:
			var c:= Vector2(10 + i * 20, 14)
			var pts:= PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, 0), c + Vector2(0, 10), c + Vector2(-7, 0)])
			lives.draw_colored_polygon(pts, Color("#d8463a") if i < left else Color("#4a3a30")))


# 右の列（自分の団）。備品と、この試合で得た強化を出す。
func _own_column(title: String, highlight: Array) -> Panel:
	var face:= _right_column(title)
	var team_view:= _current_team()
	if team_view.is_empty():
		return face
	UI2.add(face, UI2.label(team_view["name"], 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 37, 300, 30)
	UI2.add(face, UI2.label("%s　%s" % [L.t("ui2.bet.origin_of", { "name": Origins.origin_name(team_view["origin"]) }), "%s %d" % [L.t("ui2.origin.hardship"), team_view["difficulty"]]], 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER), 0, 67, 300, 18)
	var y:= _member_rows(face, team_view, 91, true, highlight)
	UI2.add(face, UI2.label(L.t("ui2.bet.relics"), 15, UI2.GOLD_TEXT), 10, y, 200, 22)
	# 自分の団の詳しい中身（装備・札・仕込み）
	var look:= UI2.button(L.t("ui2.bet.detail"), "gold", 13)
	look.name = "OwnDetail"
	look.pressed.connect(func():
		var shown:= team_view.duplicate()
		shown["relics"] = BetData.run().get("relics", [])
		open_detail(shown, false))
	UI2.add(face, look, 176, y - 4, 124, 30)
	y += 26
	var relics: Array = BetData.run().get("relics", [])
	for i in relics.size():
		var tile:= UI2.panel(Color(1, 0.9, 0.7, 0.06), Color(UI2.GOLD, 0.35), 1, 4)
		UI2.add(face, tile, 10 + i * 94, y, 88, 52)
		_relic_dot(tile, relics[i], 34, 6, 10)
		var name_label:= UI2.label(_relic_name(relics[i]), 11, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER)
		name_label.clip_text = true
		UI2.add(tile, name_label, 2, 28, 84, 20)
	if not relics.is_empty():
		y += 58
	UI2.add(face, UI2.label(L.t("ui2.bet.boons_got"), 15, UI2.GOLD_TEXT), 10, y, 280, 22)
	y += 24
	var boons: Array = BetData.run().get("boons", [])
	if boons.is_empty():
		UI2.add(face, UI2.label(L.t("ui2.bet.boon_none"), 13, UI2.CREAM_DIM), 16, y, 270, 20)
	for boon in boons.slice(maxi(0, boons.size() - 4)):
		var text:= "・%s：%s" % [L.t("ui2.bet.boon_" + String(boon.get("kind", "small"))), boon.get("title", "")]
		var row:= UI2.label(text, 13, UI2.CREAM)
		row.clip_text = true
		UI2.add(face, row, 14, y, 276, 20)
		y += 20
	return face


# ================================================================ 6. 控え室：ごほうびを選ぶ

func _build_boon() -> void:
	_wood_backdrop()
	var board:= _board(Color("#c9a06a"))
	_cork(board)
	UI2.plaque(stage, L.t("ui2.bet.pick_boon"), 16 + 461, 28, 280, 34, 17)
	var offers:= _boons_for_team()
	chosen_offer = clampi(chosen_offer, 0, offers.size() - 1)
	for i in offers.size():
		var poster:= _boon_poster(board, offers[i], 30 + i * 296, 58, 262, 370, [-2.0, 1.5, -1.0][i % 3], i == chosen_offer)
		UI2.hit_area(poster, 0, 0, 262, 370, func():
			if chosen_offer != i:
				Sfx.play("flip")
			chosen_offer = i
			show_page("boon")).name = "Boon%d" % i
	var medium:= BetData.boon_medium_now()
	_receptionist_and_line(L.t("ui2.bet.line_boon_medium" if medium else "ui2.bet.line_boon_small", { "n": BetData.wins() }))
	_record_band()
	var face:= _own_column(L.t("ui2.bet.my_team"), offers[chosen_offer].get("targets", []) if not offers.is_empty() else [])
	var take:= UI2.button(L.t("ui2.bet.choose"), "red", 19)
	take.name = "TakeBoon"
	take.pressed.connect(func():
		if offers.is_empty():
			chosen_offer = 1
			show_page("opponent")
			return
		var boon: Dictionary = offers[chosen_offer].duplicate()
		# 1人に効くごほうびは、受け取れる者が2人以上いれば、誰に効かせるかを選ぶ
		var id:= String(boon.get("id", ""))
		if BetData.in_run() and BetBoons.choosable(id):
			var cands:= BetBoons.candidates(id, _current_team())
			if cands.size() > 1:
				_pick_boon_merc(boon, cands)
				return
		_take_boon_now(boon))
	UI2.add(face, take, 10, 618, 280, 50)
	# 飛ばす：次の試合の配当を上乗せ
	var skip:= UI2.button(L.t("ui2.bet.skip_boon", { "n": int(BetData.cfg("skip_boon_pay_percent", 10)) }), "dark", 15)
	skip.name = "SkipBoon"
	skip.pressed.connect(func():
		Sfx.play("coin" if ResourceLoader.exists("res://sounds/coin.ogg") else "tab")
		BetData.skip_boon()
		chosen_offer = 1
		show_page("opponent"))
	UI2.add(face, skip, 10, 574, 280, 38)


func _take_boon_now(boon: Dictionary) -> void:
	# 画面用の顔・絵の鍵は残さない（誰に効くか targets は残す）
	boon.erase("faces")
	boon.erase("keys")
	boon.erase("was")
	BetData.take_boon(boon)
	Sfx.play("supply_rare")
	chosen_offer = 1
	show_page("opponent")


# ごほうびを誰に効かせるか選ぶ板
func _pick_boon_merc(boon: Dictionary, cands: Array) -> void:
	var team_view:= _current_team()
	var members: Array = team_view.get("members", [])
	var layer:= Control.new()
	layer.name = "BoonPick"
	layer.z_index = 50
	UI2.add(stage, layer, 0, 0, 1280, 720)
	var dim:= ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	UI2.add(layer, dim, 0, 0, 1280, 720)
	var w:= maxf(420.0, cands.size() * 150.0 + 40.0)
	var x0:= 640.0 - w / 2.0
	var board:= UI2.panel(UI2.PARCHMENT, UI2.GOLD, 2, 10)
	UI2.add(layer, board, x0, 140, w, 420)
	UI2.add(board, UI2.label(L.t("ui2.bet.boon_pick_who", { "title": String(boon.get("title", "")) }), 20, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER), 10, 16, w - 20, 30)
	var x:= 20.0 + (w - 40.0 - cands.size() * 150.0) / 2.0
	for i in cands:
		var merc:= BetBoons.run_merc(int(i), members[int(i)], int(team_view.get("difficulty", 0)))
		var made:= BetBoons.remake_for(boon, team_view, int(i))
		UI2.add(board, UI2.merc_face(merc, 84), x + 33, 62, 84, 84)
		UI2.add(board, UI2.label(MercTypes.shown_name(merc.display_name), 16, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER), x, 150, 150, 24)
		var what:= UI2.wrap_label(String(made.get("text", "")), 12, UI2.INK_DIM, 140)
		what.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI2.add(board, what, x + 5, 176, 140, 140)
		var pick:= UI2.button(L.t("ui2.bet.boon_pick_this"), "red", 15)
		pick.name = "BoonPick%d" % int(i)
		UI2.add(board, pick, x + 15, 326, 120, 40)
		pick.pressed.connect(func():
			layer.queue_free()
			_take_boon_now(made.duplicate()))
		x += 150.0
	var back:= UI2.button(L.t("ui2.bet.boon_pick_back"), "dark", 14)
	UI2.add(board, back, w - 110, 380, 100, 30)
	back.pressed.connect(layer.queue_free)


# 仮のごほうびの「対象」を、自分の団の顔ぶれに当てはめる
func _boons_for_team() -> Array:
	var team_view:= _current_team()
	if BetData.in_run():
		var made:= BetBoons.offers(team_view)
		var members_now: Array = team_view.get("members", [])
		for one in made:
			var mercs_now: Array = []
			for j in members_now.size():
				mercs_now.append(BetBoons.run_merc(j, members_now[j], int(team_view.get("difficulty", 0))))
			one["faces"] = Array(one.get("targets", [])).map(func(j): return mercs_now[j])
			one["keys"] = Array(one.get("targets", [])).map(func(j): return UI2.merc_portrait_key(mercs_now[j]))
			one["was"] = _boon_was_lines(String(one.get("text", "")), one.get("targets", []), mercs_now)
		return made
	var members: Array = team_view.get("members", [])
	var mercs: Array = members.map(func(m): return BetData.merc_of(m))
	# 試合での強さ（右の列と同じ数）
	for merc in mercs:
		BetFight.boost(merc, int(team_view.get("difficulty", 0)))
	var offers: Array = []
	var i:= 0
	for boon in BetData.boon_offers():
		var one: Dictionary = (boon as Dictionary).duplicate()
		var targets: Array = []
		var target_text:= String(one.get("target", ""))
		if target_text.contains("盾") or target_text.contains("全員"):
			for j in mercs.size():
				if mercs[j].line() == "盾":
					targets.append(j)
		if targets.is_empty() and not mercs.is_empty():
			var j:= (i + 1) % mercs.size()
			targets = [j]
			var old_name:= target_text
			var new_name:= MercTypes.shown_name(mercs[j].display_name)
			one["text"] = String(one.get("text", "")).replace(old_name, new_name)
			one["target"] = new_name
		one["targets"] = targets
		one["keys"] = targets.map(func(j): return UI2.merc_portrait_key(mercs[j]))
		# 顔はゲームの中の顔（右の列と同じ絵）
		one["faces"] = targets.map(func(j): return mercs[j])
		one["was"] = _boon_was_lines(String(one.get("text", "")), targets, mercs)
		offers.append(one)
		i += 1
	return offers


# 「装甲 ＋3」のような数の強化なら、元の数と強化後の数（今の試合の最大の値）を下に書く
const BOON_STATS:= { "装甲": "max_armor", "HP": "max_hp" }


func _boon_was_lines(text: String, targets: Array, mercs: Array) -> Array:
	var found:= RegEx.create_from_string("(装甲|HP)\\s*[＋+]\\s*(\\d+)").search(text)
	if found == null:
		return []
	var stat:= found.get_string(1)
	var add:= int(found.get_string(2))
	var lines: Array = []
	for j in targets:
		var merc: Merc = mercs[j]
		var now:= BetData.member_state(int(j), merc.max_hp, merc.max_armor())
		var before:= int(now[BOON_STATS[stat]])
		var line:= L.t("ui2.bet.boon_was", { "stat": stat, "a": before, "b": before + add })
		if targets.size() > 1:
			line = "%s　%s" % [MercTypes.shown_name(merc.display_name), line]
		lines.append(line)
	return lines


func _boon_poster(parent: Node, boon: Dictionary, x: float, y: float, w: float, h: float, angle: float, lit: bool) -> Control:
	var node:= _poster_frame(parent, x, y, w, h, angle, lit)
	var kind:= String(boon.get("kind", "small"))
	var tag:= UI2.panel(UI2.BOON_COLORS.get(kind, UI2.GOLD), Color.TRANSPARENT, 0, 12)
	UI2.add(node, tag, w / 2.0 - 50, 30, 100, 28)
	UI2.add(tag, UI2.label(L.t("ui2.bet.boon_" + kind), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), 0, 0, 100, 28)
	UI2.add(node, UI2.label(String(boon.get("title", "")), 26, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER, true), 8, 66, w - 16, 40)
	var faces: Array = Array(boon.get("faces", [])).slice(0, 4)
	if faces.is_empty():
		_portrait_row(node, boon.get("keys", []).slice(0, 4), w / 2.0, 118, 60, 6)
	else:
		var face_x:= w / 2.0 - (faces.size() * 60 + (faces.size() - 1) * 6) / 2.0
		for merc in faces:
			UI2.add(node, UI2.merc_face(merc, 60), face_x, 118, 60, 60)
			face_x += 66
	var text:= UI2.wrap_label("%s\n%s" % [boon.get("target", ""), boon.get("text", "")], 16, UI2.INK, w - 40)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI2.add(node, text, 20, 214, w - 40, 96)
	var was: Array = boon.get("was", [])
	if not was.is_empty():
		var was_label:= UI2.wrap_label("\n".join(was.slice(0, 4)), 14, UI2.INK_DIM, w - 40)
		was_label.name = "BoonWas"
		was_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI2.add(node, was_label, 20, 270, w - 40, 70)
	UI2.add(node, UI2.label(L.t("ui2.bet.boon_only_this"), 12, UI2.INK_DIM, HORIZONTAL_ALIGNMENT_CENTER), 8, h - 40, w - 16, 20)
	return node


func _poster_frame(parent: Node, x: float, y: float, w: float, h: float, angle: float, lit: bool) -> Control:
	var node:= Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(parent, node, x, y, w, h)
	node.pivot_offset = Vector2(w / 2.0, 20)
	node.rotation_degrees = angle
	node.draw.connect(func():
		if lit:
			node.draw_rect(Rect2(Vector2(-7, -7), Vector2(w + 14, h + 14)), Color(UI2.GOLD, 0.45), true)
			node.draw_rect(Rect2(Vector2(-4, -4), Vector2(w + 8, h + 8)), UI2.GOLD_TEXT, false, 3.0)
		node.draw_rect(Rect2(Vector2(3, 4), Vector2(w, h)), Color(0, 0, 0, 0.22), true)
		node.draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), UI2.PARCHMENT, true)
		node.draw_rect(Rect2(Vector2(6, 6), Vector2(w - 12, h - 12)), Color(UI2.INK_DIM, 0.25), false, 1.0)
		node.draw_circle(Vector2(w / 2.0, 12), 6, Color("#b8322a"))
		var dx:= 20.0
		while dx < w - 20:
			node.draw_line(Vector2(dx, 196), Vector2(dx + 6, 196), Color(UI2.INK_DIM, 0.6), 1.0)
			dx += 11.0)
	return node


# ================================================================ 7. 試合場

func _build_arena() -> void:
	var wins:= BetData.wins()
	var stage_info:= BetData.arena_stage(wins)
	UI2.full_picture(stage, UI2.ART + "arena/%s.png" % stage_info.get("bg", "arena_stage1")).name = "ArenaBg"
	_arena_bar(stage)
	var opp: Dictionary = BetData.run().get("opponent", {})
	var panel:= UI2.gold_double(stage, 340, 250, 600, 230, Color(0.1, 0.07, 0.05, 0.9))
	panel.name = "ArenaPanel"
	UI2.add(panel, UI2.label(String(opp.get("team", "")), 28, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 18, 600, 40)
	UI2.add(panel, UI2.label(L.t("ui2.bet.owner", { "name": opp.get("owner", "") }) + "　" + L.t("ui2.bet.payout") + " " + L.t("ui2.bet.gold_n", { "n": opp.get("pay", 0) }), 15, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER), 0, 58, 600, 24)
	_portrait_row(panel, opp.get("members", []).map(func(m): return UI2.portrait_key(String(m))), 300, 88, 52, 6)
	var fight:= UI2.button(L.t("ui2.bet.fight_now"), "red", 19)
	fight.name = "StartFight"
	fight.pressed.connect(func():
		if not BetFight.start(opp, get_tree()):
			fight.disabled = true)
	UI2.add(panel, fight, 190, 158, 220, 52)
	_admin_strip([[L.t("ui2.admin.win"), _admin_result.bind(true)], [L.t("ui2.admin.lose"), _admin_result.bind(false)]], 640)


func _arena_bar(parent: Node) -> void:
	var bar:= Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(parent, bar, 0, 0, 1280, 52)
	bar.draw.connect(func():
		bar.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(1280, 0), Vector2(1280, 52), Vector2(0, 52)]),
			PackedColorArray([Color("#1e2a3a"), Color("#1e2a3a").lightened(0.15), Color("#2e4a6a"), Color("#2e4a6a")])))
	UI2.add(parent, UI2.label(L.t("ui2.bet.title"), 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), 32, 6, 260, 40)
	UI2.add(parent, UI2.label(L.t("ui2.bet.nth", { "n": BetData.run().get("results", []).size() + 1 }), 16, UI2.GOLD_TEXT), 210, 8, 120, 36)
	UI2.add(parent, UI2.label(L.t("ui2.bet.record"), 13, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT), 748, 14, 110, 24)
	UI2.record_dots(parent, 874, 15, BetData.run().get("results", []), int(BetData.cfg("win_cap", 12)), 24.0, 9.0, false)


func _admin_result(won: bool) -> void:
	var opp: Dictionary = BetData.run().get("opponent", {})
	BetFight.after_fight(won, int(opp.get("pay", 0)))
	said = BetData.last_line
	BetData.last_line = ""
	_ready_page_from_phase()


func _ready_page_from_phase() -> void:
	var phase:= String(BetData.run().get("phase", "opponent"))
	chosen_offer = 1
	show_page({ "opponent": "opponent", "boon": "boon", "done": "result", "arena": "arena" }.get(phase, "opponent"))


# ================================================================ 結果

func _build_result() -> void:
	_wood_backdrop()
	var board:= _board(Color("#e9dcc0"))
	UI2.plaque(stage, L.t("ui2.bet.result_head"), 16 + 461, 28, 280, 34, 17)
	var w:= BetData.wins()
	var l:= BetData.losses()
	var gold:= int(BetData.run().get("earned", 0))
	UI2.add(board, UI2.label(L.t("ui2.bet.result_body", { "w": w, "l": l, "gold": gold }), 26, UI2.INK, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 62, 906, 40)
	UI2.record_dots(board, 213, 104, BetData.run().get("results", []), int(BetData.cfg("win_cap", 12)), 40.0, 13.0)
	_result_details(board)
	var line:= L.t("ui2.bet.line_result_win") if w >= int(BetData.cfg("win_cap", 12)) else L.t("ui2.bet.line_result_end", { "w": w, "l": l, "gold": gold })
	if BetData.run().get("quit", false):
		line = L.t("ui2.bet.line_quit", { "w": w, "l": l, "gold": gold })
	_receptionist_and_line(line)
	_record_band()
	_own_column(L.t("ui2.bet.my_team"), [])
	# 遠征の終わりと同じ「詳しい結果」（成績・デッキと装備など）
	var more:= UI2.button(L.t("ui2.bet.result_more"), "dark", 17)
	more.name = "ResultMore"
	more.pressed.connect(_open_full_result)
	UI2.add(stage, more, 948 + 18, 584, 280, 46)
	var back:= UI2.button(L.t("ui2.bet.result_back"), "red", 19)
	back.name = "ResultBack"
	back.pressed.connect(func():
		BetData.close_run()
		show_page("lounge"))
	UI2.add(stage, back, 948 + 18, 640, 280, 50)


var full_result: Control = null


func _open_full_result() -> void:
	if full_result != null and is_instance_valid(full_result):
		return
	Sfx.play("open")
	var state:= BetData.run()
	var team_view:= _current_team()
	var members: Array = team_view.get("members", [])
	var mercs: Array = []
	for i in members.size():
		mercs.append(BetBoons.run_merc(i, members[i], int(team_view.get("difficulty", 0))))
	var w:= BetData.wins()
	var l:= BetData.losses()
	var gold:= int(state.get("earned", 0))
	var survivors: Array = mercs.map(func(merc): return { "name": merc.display_name, "epithet": merc.epithet, "notable": merc.notable, "type_id": merc.type_id,
		"tier": merc.tier, "look": merc.look, "kin": merc.kin, "battles": 0 })
	var notices: Array = []
	for one in state.get("log", []):
		notices.append(L.t("run_end.bullet") + L.t("ui2.bet.full_fight", { "n": int(one.get("n", 0)), "team": String(one.get("team", "")),
			"result": L.t("ui2.bet.res_win") if one.get("won", false) else L.t("ui2.bet.res_lose"), "turns": int(one.get("turns", 0)), "pay": int(one.get("pay", 0)) }))
	var tally: Dictionary = Dictionary(state.get("tally", {})).duplicate(true)
	var view:= { "version": RunEnd.VIEW_VERSION, "kind": "clear" if w >= int(BetData.cfg("win_cap", 12)) else "wipe",
		"title": L.t("ui2.bet.full_title", { "w": w, "l": l }),
		"heads": [L.t("ui2.bet.full_head", { "team": String(team_view.get("name", "")), "w": w, "l": l })],
		"pay": { "n": gold, "marks": [{ "icon": "spoil_trophy", "n": str(w), "title": L.t("ui2.bet.res_win") }, { "icon": "skull", "n": str(l), "title": L.t("ui2.bet.res_lose") }],
			"text": L.t("ui2.bet.result_body", { "w": w, "l": l, "gold": gold }) },
		"closing": [], "epithets": [], "survivors": survivors, "fallen": [], "journey": [], "heir_lines": [],
		"stats": { "tally": tally, "fallen": 0, "squares": 0, "elites": 0, "loot": { "gear": 0, "material": 0 }, "ever_debt": false,
			"books": { "in_gear": 0, "in_material": 0, "out_interest": 0 } },
		"play_seconds": float(state.get("play_seconds", 0.0)),
		"ledger": { "book": {}, "start": 0, "gold": gold, "debt": 0, "omen_extra": 0 },
		"fame": {}, "notices": notices, "reveals": [], "goals_text": "", "goals_at": RunEnd.FAME,
		"kit": RunEnd.capture_kit(mercs) }
	full_result = RunEnd.open_view(self, view, { "single": true, "back_text": L.t("ui2.bet.full_close"), "on_back": func():
		if full_result != null and is_instance_valid(full_result):
			full_result.queue_free()
		full_result = null })
	full_result.z_index = 80


# リザルトの中身：左に試合ごとの記録（相手・勝ち負け・手番・配当）、右に傭兵ごとの合計（与えた・受けた・倒した・防いだ）
func _result_details(board: Control) -> void:
	var log: Array = BetData.run().get("log", [])
	var left:= UI2.panel(Color(0, 0, 0, 0.06), Color(UI2.INK_DIM, 0.4), 1, 6)
	UI2.add(board, left, 16, 150, 430, 268)
	UI2.add(left, UI2.label(L.t("ui2.bet.res_fights"), 15, UI2.INK, HORIZONTAL_ALIGNMENT_LEFT, true), 10, 4, 300, 22)
	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(left, scroll, 6, 30, 418, 232)
	var rows:= VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	rows.custom_minimum_size.x = 404
	scroll.add_child(rows)
	if log.is_empty():
		rows.add_child(UI2.label(L.t("ui2.bet.res_none"), 13, UI2.INK_DIM))
	for one in log:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var mark:= UI2.label(L.t("ui2.bet.res_win") if one.get("won", false) else L.t("ui2.bet.res_lose"), 14, Color("#2f6b3a") if one.get("won", false) else Color("#a8322a"), HORIZONTAL_ALIGNMENT_CENTER, true)
		mark.custom_minimum_size.x = 34
		var n:= UI2.label("%d" % int(one.get("n", 0)), 13, UI2.INK_DIM, HORIZONTAL_ALIGNMENT_RIGHT)
		n.custom_minimum_size.x = 22
		var name_label:= UI2.label(String(one.get("team", "")), 14, UI2.INK)
		name_label.custom_minimum_size.x = 190
		name_label.clip_text = true
		var turns:= UI2.label(L.t("ui2.bet.res_turns", { "n": int(one.get("turns", 0)) }), 13, UI2.INK_DIM)
		turns.custom_minimum_size.x = 64
		var pay:= UI2.label("+%d" % int(one.get("pay", 0)) if int(one.get("pay", 0)) > 0 else "—", 14, Color("#8a6a1a"), HORIZONTAL_ALIGNMENT_RIGHT)
		pay.custom_minimum_size.x = 50
		for part in [n, mark, name_label, turns, pay]:
			row.add_child(part)
		rows.add_child(row)
	# 傭兵ごとの合計
	var totals:= {}
	for one in log:
		var mercs: Dictionary = one.get("mercs", {})
		for key in mercs:
			var t: Dictionary = totals.get(key, { "dealt": 0, "taken": 0, "kills": 0, "guard": 0, "type_id": mercs[key].get("type_id", "") })
			for stat in ["dealt", "taken", "kills", "guard"]:
				t[stat] = int(t[stat]) + int(mercs[key].get(stat, 0))
			totals[key] = t
	var right:= UI2.panel(Color(0, 0, 0, 0.06), Color(UI2.INK_DIM, 0.4), 1, 6)
	UI2.add(board, right, 460, 150, 430, 268)
	UI2.add(right, UI2.label(L.t("ui2.bet.res_mercs"), 15, UI2.INK, HORIZONTAL_ALIGNMENT_LEFT, true), 10, 4, 200, 22)
	var heads:= L.t("ui2.bet.res_cols").split("|")
	var col_x:= [190, 250, 310, 370]
	for i in heads.size():
		UI2.add(right, UI2.label(heads[i], 12, UI2.INK_DIM, HORIZONTAL_ALIGNMENT_RIGHT), col_x[i] - 10, 8, 56, 18)
	var names: Array = totals.keys()
	names.sort_custom(func(a, b): return int(totals[a]["dealt"]) > int(totals[b]["dealt"]))
	var y:= 32.0
	for i in names.size():
		var t: Dictionary = totals[names[i]]
		var top:= i == 0 and int(t["dealt"]) > 0
		UI2.add(right, UI2.label(("★ " if top else "") + MercTypes.shown_name(String(names[i])), 14, Color("#8a6a1a") if top else UI2.INK, HORIZONTAL_ALIGNMENT_LEFT, top), 12, y, 170, 22)
		var values:= [t["dealt"], t["taken"], t["kills"], t["guard"]]
		for k in values.size():
			UI2.add(right, UI2.label(str(int(values[k])), 14, UI2.INK, HORIZONTAL_ALIGNMENT_RIGHT), col_x[k] - 10, y, 56, 22)
		y += 26.0
	if names.is_empty():
		UI2.add(right, UI2.label(L.t("ui2.bet.res_none"), 13, UI2.INK_DIM), 12, 34, 300, 20)


# ================================================================ 小窓・管理者用

func _open_overlay(x: float, y: float, w: float, h: float, title: String) -> Panel:
	close_overlay()
	Sfx.play("open")
	overlay = Control.new()
	overlay.name = "Overlay"
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim:= ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	overlay.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed:
			close_overlay())
	var face:= UI2.wood_frame(overlay, x, y, w, h, UI2.DARK2)
	face.mouse_filter = Control.MOUSE_FILTER_STOP
	UI2.plaque(overlay, title, x + w / 2.0, y + 10, 260, 34, 17)
	var close:= UI2.button(L.t("ui2.bet.close"), "gold", 20)
	close.name = "CloseOverlay"
	close.pressed.connect(close_overlay)
	UI2.add(face, close, w - 76, 10, 52, 44)
	return face


func close_overlay() -> void:
	if overlay != null and is_instance_valid(overlay):
		Sfx.play("close")
		overlay.queue_free()
	overlay = null


func _admin_strip(entries: Array, y: float = 0.0) -> void:
	# 管理者のコマンドは管理者モードだけ（ベータ版の通常モードでも画面は使える）
	if not Admin.on:
		return
	var box:= HBoxContainer.new()
	box.name = "AdminStrip"
	box.add_theme_constant_override("separation", 6)
	# 左上の「戻る」ボタンと重ならないよう、右へずらす
	UI2.add(stage, box, 300 if y == 0.0 else 24, y, 0, 0)
	var tag:= UI2.label(L.t("ui2.admin.tools"), 12, Color(1, 0.7, 0.4))
	box.add_child(tag)
	for entry in entries:
		var b:= UI2.button(entry[0], "ghost", 12)
		b.custom_minimum_size = Vector2(0, 26)
		b.pressed.connect(entry[1])
		box.add_child(b)


# ---------------------------------------------------------------- 確かめ用（管理者の道具と、画面の撮影で使う）

func admin_make_team() -> void:
	BetData.make_test_team()
	show_page("party")


func admin_reset() -> void:
	BetData.reset()
	chosen_team = ""
	show_page("party")


func admin_enter() -> void:
	var team_view:= BetData.team(chosen_team)
	if BetData.enter(team_view, chosen_relics):
		show_page("opponent")


func admin_win() -> void:
	_admin_result(true)


func admin_lose() -> void:
	_admin_result(false)


func admin_fight() -> void:
	BetData.run()["opponent"] = BetData.opponents()[chosen_offer]
	BetData.run()["phase"] = "arena"
	show_page("arena")


func admin_take_boon() -> void:
	var take:= find_child("TakeBoon", true, false) as Button
	if take != null:
		take.pressed.emit()


func admin_detail_first() -> void:
	var all:= BetData.teams()
	if not all.is_empty():
		open_detail(all[0])


func admin_start() -> void:
	var start:= find_child("StartFight", true, false) as Button
	if start != null:
		start.pressed.emit()


# 管理者用（確かめ用）：団の HP を半分・装甲を 0 にし、最後の1人を倒れたことにする
func admin_hurt() -> void:
	var team_view:= BetData.team(String(BetData.run().get("team", "")))
	var mult:= BetFight.hp_mult()
	var states: Array = []
	var members: Array = team_view.get("members", [])
	for i in members.size():
		var merc:= BetData.merc_of(members[i])
		var max_hp:= merc.max_hp * mult
		states.append({ "hp": 0 if i == members.size() - 1 else max_hp / 2, "armor": 0, "max_hp": max_hp, "max_armor": merc.max_armor() * BetFight.armor_mult() })
	BetData.store_party(states)
	show_page(page)
