extends Control
# 酒場（新）。管理者モードだけで開く。見本: ui_redesign/mockups/01_tavern_lv1〜4
# 絵は奥から「back」「受付嬢」「front」「light」の順に重ねる。段階（Lv1〜4）は酒場の強化の合計で決める。

var hover_sound: AudioStreamPlayer
var line_label: Label
var layers: Control
# 酒場のオーナー、ハンスおやじ。ハンスが話すときだけ、ロッテの横に出てくる
var hans: TextureRect
var lotte: TextureRect
var admin_note: Label


func _continue_expedition() -> void:
	Sfx.play("choice")
	match SaveGame.load_game():
		"camp":
			SceneSwap.go(get_tree(), UI.CAMP_SCENE)
		"map":
			SceneSwap.go(get_tree(), UI.MAP_SCENE)
		"event":
			Run.preview_event = false
			SceneSwap.go(get_tree(), UI.EVENT_SCENE)
		"battle":
			SceneSwap.go(get_tree(), UI.BATTLE_SCENE)
		_:
			SceneSwap.go(get_tree(), UI2.ORIGIN_SCENE)


func _ready() -> void:
	# 闘技場の試合から戻ったら、遠征のセーブの置き場所に戻す
	BetFight.use_expedition_paths()
	Daily.leave()
	Daily.send()
	PlayLog.flush()
	Music.play(self, "title")
	theme = UI.make_theme()
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build()


func _build() -> void:
	for child in get_children():
		if child != hover_sound:
			child.queue_free()
	var stage:= Control.new()
	stage.name = "Stage"
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_layers(stage)
	_build_top(stage)
	_build_menu(stage)
	# ロッテのひとこと。前回の遠征などの知らせがあれば、それから話す
	# （酒場にいるのは、ふだんはロッテだけ。ときどき 2人、ときどきハンスだけ）
	var greet:= LotteTalk.begin(String(Admin.cfg("tavern.cast", "")))
	# スタートから来たときは、ロッテのあいさつと酒場の案内から
	var arrived:= false
	if LotteTalk.arrival:
		LotteTalk.arrival = false
		LotteTalk.expedition_intro = true
		LotteTalk.cast = LotteTalk.CAST_LOTTE
		LotteTalk.speaker = "lotte"
		LotteTalk.face = "smile"
		greet = L.t("ui2.tavern.after_arrival")
		arrived = true
	line_label = UI2.dialog(stage, 32, 720 - 28 - 132, 1280 - 64, 132, L.t("ui2.speaker.receptionist"), greet, 20)
	line_label.name = "TavernLine"
	# ロッテと台詞の枠は、押すと次のひとことを話す
	var rect: Dictionary = Admin.cfg("tavern.receptionist_rect", { "x": 380, "y": 210, "w": 260, "h": 338 })
	_talk_spot(stage, "TalkLotte", float(rect["x"]), float(rect["y"]), float(rect["w"]), float(rect["h"]))
	if hans != null:
		_talk_spot(stage, "TalkHans", hans.position.x, hans.position.y, hans.size.x, hans.size.y)
	_talk_spot(stage, "TalkLine", 32, 720 - 28 - 132, 1280 - 64, 132)
	_show_speaker()
	_build_admin_tools(stage)
	# スタートから来たとき：ロッテが大きく出て案内し、最後に「遠征に出る」を光らせる
	# スタートからのロッテの案内は、1回見たら出さない
	if arrived and RecruitData.guide_seen("tavern_arrival"):
		arrived = false
	if arrived:
		RecruitData.see_guide("tavern_arrival")
		# 案内のあいだは、受付のロッテを隠す（2人並ばないように）
		if lotte != null:
			lotte.visible = false
		LotteGuide.show(self, Array(L.t("ui2.tavern.arrival").split("／")), find_child("Expedition", true, false), L.t("ui2.guide.press_expedition"),
			func(): _show_speaker())
	# お金の知らせ（遠征の稼ぎ・金庫からあふれた）と、途中で閉じた勧誘の続き（あいさつから）
	var paid:= int(RecruitData._d().get("expedition_paid", 0))
	if paid > 0:
		RecruitData._d().erase("expedition_paid")
		var detail:= String(RecruitData._d().get("expedition_detail", ""))
		RecruitData._d().erase("expedition_detail")
		BetData.save()
		say(L.t("ui2.recruit.expedition_paid", { "n": paid }) + ("\n" + L.t("ui2.pay.detail", { "list": detail }) if detail != "" else ""))
	if RecruitData.take_spilled():
		say(L.t("ui2.recruit.vault_full"))
	if not RecruitData.pending().is_empty():
		RecruitUI.open(self, "show")


func _talk_spot(stage: Control, spot_name: String, x: float, y: float, w: float, h: float) -> void:
	var spot:= Button.new()
	spot.name = spot_name
	spot.flat = true
	spot.focus_mode = Control.FOCUS_NONE
	spot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	spot.set_meta(UI.SMALL_OK, "ロッテと話す（押す場所だけ）")
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		spot.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	spot.pressed.connect(_talk)
	UI2.add(stage, spot, x, y, w, h)


# ロッテのひとことを出す（勧誘・改修の窓から使う）
func say(text: String) -> void:
	if line_label != null:
		LotteTalk.speaker = "lotte"
		line_label.text = UI2.lines(text)
		_show_speaker()


func refresh_gold() -> void:
	var gold:= find_child("Gold", true, false) as Label
	if gold != null:
		gold.text = L.t("ui2.tavern.gold", { "n": BetData.wallet() })


func _talk() -> void:
	Sfx.play("tab")
	if not LotteTalk.arrival_lines.is_empty():
		LotteTalk.speaker = "lotte"
		LotteTalk.face = "smile"
		line_label.text = UI2.lines(String(LotteTalk.arrival_lines.pop_front()))
		_show_speaker()
		return
	line_label.text = UI2.lines(LotteTalk.next())
	_show_speaker()


# 話し手に合わせて、名札と絵（だれがいるか・表情）を変える
func _show_speaker() -> void:
	var is_hans:= LotteTalk.speaker == "hans"
	var tag: Variant = line_label.get_meta("speaker_label", null)
	if tag is Label:
		(tag as Label).text = L.t("ui2.speaker.hans" if is_hans else "ui2.speaker.receptionist")
	var cast:= LotteTalk.cast
	if lotte != null:
		lotte.visible = cast != LotteTalk.CAST_HANS
		# ロッテが話すときだけ表情を変える（ハンスが話す間は、さっきの顔のまま）
		if not is_hans:
			_set_face(lotte, "lotte/lotte_%s.png" % LotteTalk.face, "lotte/lotte_normal.png")
	if hans != null:
		hans.visible = cast != LotteTalk.CAST_LOTTE
		# ハンスだけの日は、ロッテの場所に立つ
		var rect: Dictionary = Admin.cfg("tavern.receptionist_rect", { "x": 380, "y": 210, "w": 260, "h": 338 }) if cast == LotteTalk.CAST_HANS else Admin.cfg("tavern.hans_rect", HANS_RECT)
		UI2.place(hans, float(rect["x"]), float(rect["y"]), float(rect["w"]), float(rect["h"]))
		var spot: Control = find_child("TalkHans", true, false)
		if spot != null:
			spot.visible = hans.visible
			UI2.place(spot, float(rect["x"]), float(rect["y"]), float(rect["w"]), float(rect["h"]))
		if is_hans:
			_set_face(hans, "hans/hans_%s.png" % LotteTalk.face, "hans/hans_normal.png")


func _set_face(picture: TextureRect, path: String, fallback: String) -> void:
	var full:= UI2.ART + path
	picture.texture = load(full) if ResourceLoader.exists(full) else load(UI2.ART + fallback)


func _build_layers(stage: Control) -> void:
	layers = Control.new()
	layers.name = "Layers"
	layers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(layers)
	layers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lv:= int(BetData.tavern_level().get("lv", 1))
	var base:= UI2.ART + "tavern/tavern_lv%d_" % lv
	UI2.full_picture(layers, base + "back.png").name = "Back"
	var rect: Dictionary = Admin.cfg("tavern.receptionist_rect", { "x": 380, "y": 210, "w": 260, "h": 338 })
	var lady:= UI2.picture(UI2.ART + "receptionist/receptionist.png", TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	lady.name = "Receptionist"
	lotte = lady
	UI2.add(layers, lady, float(rect["x"]), float(rect["y"]), float(rect["w"]), float(rect["h"]))
	var hans_rect: Dictionary = Admin.cfg("tavern.hans_rect", HANS_RECT)
	hans = UI2.picture(UI2.ART + "hans/hans_normal.png", TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	hans.name = "Hans"
	hans.visible = false
	UI2.add(layers, hans, float(hans_rect["x"]), float(hans_rect["y"]), float(hans_rect["w"]), float(hans_rect["h"]))
	UI2.full_picture(layers, base + "front.png").name = "Front"
	UI2.full_picture(layers, base + "light.png").name = "Light"


func _build_top(stage: Control) -> void:
	var bar:= Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(stage, bar, 0, 0, 1280, 56)
	bar.draw.connect(func():
		bar.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(1280, 0), Vector2(1280, 56), Vector2(0, 56)]),
			PackedColorArray([Color(0.08, 0.05, 0.03, 0.92), Color(0.08, 0.05, 0.03, 0.92), Color(0.08, 0.05, 0.03, 0.0), Color(0.08, 0.05, 0.03, 0.0)])))
	var title:= UI2.label(L.t("ui2.tavern.title"), 24, CREAM_TITLE, HORIZONTAL_ALIGNMENT_LEFT, true)
	title.name = "TavernTitle"
	UI2.add(stage, title, 32, 8, 200, 40)
	# 団長の名前（押すと変えられる）
	var chief:= UI2.button(_chief_text(), "ghost", 16)
	chief.name = "ChiefName"
	chief.pressed.connect(func():
		NameWindow.open(self, true).decided.connect(func():
			chief.text = _chief_text()))
	UI2.add(stage, chief, 560, 10, 270, 36)
	var gold:= UI2.label(L.t("ui2.tavern.gold", { "n": BetData.wallet() }), 18, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
	gold.name = "Gold"
	UI2.add(stage, gold, 844, 8, 260, 40)
	var fame:= UI2.label(L.t("ui2.tavern.fame", { "n": Renown.points() }), 18, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	fame.name = "Fame"
	fame.clip_text = true
	UI2.add(stage, fame, 1120, 8, 68, 40)

# 名前をまだ決めていない人は「団長」だけ（「団長 団長」にしない）
func _chief_text() -> String:
	var owner_name:= String(BetData.profile().get("owner", ""))
	return L.t("name.chief", { "name": "" if owner_name in ["団長", "Captain", "단장", "团长"] or owner_name == L.t("name.chief", { "name": "" }).replace("✎", "").replace("　", "").strip_edges() else owner_name })


const CREAM_TITLE:= Color("#f3ead8")
# ハンスの立つ場所（ロッテの右、カウンターの後ろ）
const HANS_RECT:= { "x": 566, "y": 200, "w": 258, "h": 336 }


func _build_menu(stage: Control) -> void:
	var m: Dictionary = Admin.cfg("tavern.menu", { "x": 930, "y": 84, "w": 326 })
	var x:= float(m["x"])
	var y:= float(m["y"])
	var w:= float(m["w"])
	var head1:= UI2.label(L.t("ui2.tavern.group_desk"), 14, UI2.GOLD_TEXT)
	head1.text = "◆ " + head1.text
	UI2.add(stage, head1, x, y + 2, w, 24)
	# 遠征の途中なら「遠征の続きへ」（途中のセーブから戻る）。闘技場に寄っても遠征は消えない
	if SaveGame.exists():
		_menu_button(stage, "Expedition", L.t("ui2.tavern.continue_expedition"), x, y + 38, w, 52, false, _continue_expedition)
	else:
		_menu_button(stage, "Expedition", L.t("ui2.tavern.expedition"), x, y + 38, w, 52, false, _go.bind(UI2.ORIGIN_SCENE))
	# 戦役（まだ遊べない。押せない札だけ出す）
	var campaign:= _menu_button(stage, "Campaign", L.t("ui2.tavern.campaign"), x, y + 96, w, 44, false, func(): pass)
	campaign.disabled = true
	campaign.mouse_default_cursor_shape = Control.CURSOR_ARROW
	campaign.modulate = Color(1, 1, 1, 0.45)
	var soon_mark:= UI2.label(L.t("ui2.tavern.campaign_soon"), 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT, true)
	soon_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(campaign, soon_mark, w - 134, 12, 120, 20)
	# 字の長い言葉では「戦役」と重なるので、左へ寄せて右に空ける
	if L.spaced():
		campaign.alignment = HORIZONTAL_ALIGNMENT_LEFT
		campaign.text = "    " + campaign.text
	y += 50
	_menu_button(stage, "Hire", L.t("ui2.tavern.recruit"), x, y + 96, w, 48, false, func(): _first_time_inside("hire", func(): RecruitUI.open(self, "menu")))
	var head2:= UI2.label("◆ " + L.t("ui2.tavern.group_rooms"), 14, UI2.GOLD_TEXT)
	UI2.add(stage, head2, x, y + 156, w, 24)
	# 施設：掲示板・酒場の賭け試合・酒場の改修・砦へ（4つ入るよう、間隔を少し詰める）
	_menu_button(stage, "Board", L.t("ui2.tavern.board"), x, y + 186, w, 44, false, func(): DailyBoard.open(self))
	# 酒場の賭け試合（控え室で、賭け試合か友人戦を選ぶ）は、酒場が Lv2（bet.open_at_tavern_lv）になってから開く
	# ベータ版では、新しい要素を試せるように最初から開く（ui_config の beta.bet_open_from_start）
	var open:= int(BetData.tavern_level().get("lv", 1)) >= int(BetData.cfg("open_at_tavern_lv", 2)) or (not Admin.on and Admin.new_ui() and bool(Admin.cfg("beta.bet_open_from_start", true)))
	var bet:= _menu_button(stage, "Bet", L.t("ui2.bet.title"), x, y + 236, w, 44, false, func(): _go(UI2.BET_SCENE) if open else _locked)
	if not open:
		bet.modulate = Color(1, 1, 1, 0.5)
	var upgrade:= _menu_button(stage, "Upgrade", L.t("ui2.tavern.upgrade"), x, y + 286, w, 44, false, func(): _first_time_inside("upgrade", func(): RecruitUI.open(self, "upgrade")))
	if not bool(RecruitData._d().get("upgrade_seen", false)):
		var new_mark:= UI2.label(L.t("ui2.tavern.new_mark"), 12, Color(1.0, 0.55, 0.3), HORIZONTAL_ALIGNMENT_RIGHT, true)
		new_mark.name = "UpgradeNew"
		new_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI2.add(upgrade, new_mark, w - 70, 12, 56, 20)
	_menu_button(stage, "Fort", L.t("ui2.tavern.fort"), x, y + 336, w, 44, false, func():
		load("res://scripts/base_screen.gd").back_scene = UI2.TAVERN_SCENE
		_first_time("fort", _go.bind(UI.BASE_SCENE)))


func _menu_button(stage: Control, button_name: String, text: String, x: float, y: float, w: float, h: float, strong: bool, action: Callable) -> Button:
	if strong:
		var red:= UI2.panel(UI2.RED, UI2.RED_LIGHT, 0, 0)
		UI2.add(stage, red, x, y, w, h)
		red.draw.connect(func():
			red.draw_line(Vector2(0, 0.5), Vector2(w, 0.5), Color(UI2.GOLD, 0.8), 1.0)
			red.draw_line(Vector2(0, h - 0.5), Vector2(w, h - 0.5), Color(UI2.GOLD, 0.8), 1.0))
	else:
		UI2.band(stage, x, y, w, h, 0.45, 0.92)
	var button:= Button.new()
	button.name = button_name
	button.text = text
	# flat だと hover の枠が描かれないので、flat にしない（ふだんの見た目は空の枠）
	button.flat = false
	button.focus_mode = Control.FOCUS_NONE
	button.set_meta(UI.SMALL_OK, "酒場のメニュー（見本の高さ）")
	button.add_theme_font_size_override("font_size", 20)
	for state in ["normal", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	# カーソルが触れている項目は、明るい帯と金の太い枠・金の字で分かるように
	var hover:= UI2.box_style(Color(1, 0.85, 0.5, 0.28) if not strong else Color(1, 0.9, 0.6, 0.22), UI2.GOLD, 2, 0, 0)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", UI2.box_style(Color(1, 0.85, 0.5, 0.4), UI2.GOLD, 2, 0, 0))
	for state in ["font_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color.WHITE if strong else UI2.CREAM)
	button.add_theme_color_override("font_hover_color", Color.WHITE if strong else UI2.GOLD_TEXT)
	button.mouse_entered.connect(hover_sound.play)
	button.pressed.connect(action)
	UI2.add(stage, button, x, y, w, h)
	return button


# はじめて押したときだけ、ロッテが短く案内してから開く（2回目からはすぐ開く）
func _first_time(key: String, then: Callable) -> void:
	var seen: Dictionary = RecruitData._d().get("guides_seen", {})
	if bool(seen.get(key, false)):
		then.call()
		return
	seen[key] = true
	RecruitData._d()["guides_seen"] = seen
	BetData.save()
	if lotte != null:
		lotte.visible = false
	LotteGuide.show(self, Array(L.t("ui2.guide.first_" + key).split("／")), null, "", func():
		_show_speaker()
		then.call())


# 先に画面を開いてから、はじめての時だけロッテが短く案内する（勧誘・改修）
func _first_time_inside(key: String, then: Callable) -> void:
	then.call()
	var seen: Dictionary = RecruitData._d().get("guides_seen", {})
	if bool(seen.get(key, false)):
		return
	seen[key] = true
	RecruitData._d()["guides_seen"] = seen
	BetData.save()
	await get_tree().process_frame
	if is_inside_tree():
		LotteGuide.show(self, Array(L.t("ui2.guide.first_" + key).split("／")), null, "")


func _go(scene: String) -> void:
	SceneSwap.go(get_tree(), scene)


func _locked() -> void:
	line_label.text = UI2.lines(L.t("ui2.tavern.locked", { "lv": int(BetData.cfg("open_at_tavern_lv", 2)) }))


func _soon() -> void:
	line_label.text = UI2.lines(L.t("ui2.tavern.soon"))


# 管理者用の小さな道具（酒場の強化を変えて、見た目の段階を確かめる）
func _build_admin_tools(stage: Control) -> void:
	if not Admin.on:
		return
	var box:= HBoxContainer.new()
	box.name = "AdminTools"
	box.add_theme_constant_override("separation", 6)
	var title:= stage.find_child("TavernTitle", true, false) as Label
	var left:= 32.0 + (title.get_minimum_size().x if title != null else 80.0) + 20.0
	UI2.add(stage, box, maxf(left, 120.0), 10, 0, 0)
	var back:= UI2.button(L.t("ui2.tavern.title_back"), "ghost", 13)
	back.name = "ToTitle"
	back.custom_minimum_size = Vector2(0, 34)
	back.pressed.connect(_go.bind(UI.TITLE_SCENE))
	box.add_child(back)
	for pair in [["−", -1], ["＋", 1]]:
		var step:= UI2.button(pair[0], "ghost", 13)
		step.custom_minimum_size = Vector2(34, 34)
		step.tooltip_text = L.t("ui2.admin.upgrade_plus" if pair[1] > 0 else "ui2.admin.upgrade_minus")
		step.pressed.connect(func():
			BetData.set_tavern_lv(BetData.tavern_lv() + int(pair[1]))
			_build())
		box.add_child(step)
	# 勧誘の確かめ：好きな★の演出を出す／1万回まわす
	for star in [1, 3, 4, 5, 6]:
		var force:= UI2.button("★%d" % star, "ghost", 12)
		force.name = "ForceStar%d" % star
		force.custom_minimum_size = Vector2(38, 34)
		force.pressed.connect(func():
			var ui:= RecruitUI.open(self, "menu")
			var id:= ""
			if star == 6:
				var sixes: Array = ["vil", "ilsa", "wurm"]
				id = sixes[int(RecruitData._d().get("six_turn", 0)) % 3]
				RecruitData._d()["six_turn"] = int(RecruitData._d().get("six_turn", 0)) + 1
			ui._start("lotte" if star >= 4 else "drink", star, id))
		box.add_child(force)
	var sim:= UI2.button(L.t("ui2.admin.recruit_sim"), "ghost", 12)
	sim.name = "RecruitSim"
	sim.custom_minimum_size = Vector2(0, 34)
	sim.pressed.connect(func():
		var a:= RecruitData.simulate("lotte", 10000)
		var b:= RecruitData.simulate("drink", 10000)
		say("ロッテ: %s\n一杯: %s" % [str(a), str(b)]))
	box.add_child(sim)
	var level:= BetData.tavern_level()
	admin_note = UI2.label(L.t("ui2.admin.upgrades", { "n": BetData.tavern_upgrades(), "lv": int(level.get("lv", 1)), "name": level.get("name", "") }), 13, Color(1, 0.75, 0.45))
	box.add_child(admin_note)
