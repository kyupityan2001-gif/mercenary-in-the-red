class_name RecruitUI
extends Control
# 酒場（tavern2）の上に開く窓：酒場の改修／傭兵の勧誘（ロッテの口利き・自分で声をかける）／勧誘の演出／待機所。
# 1つの窓を作り直して使う（開いているのは1つだけ）。数字は ui_config、文は lang/ui2.csv（ui2.recruit.* など）。

const WOOD_STAR:= { 1: Color("#6b4a2c"), 2: Color("#6b4a2c"), 3: Color("#b9c0c8"), 4: Color("#d9a441"), 5: Color("#d9a441") }
const CARD_BG:= { 1: Color("#3b2b1e"), 2: Color("#3b2b1e"), 3: Color("#454545"), 4: Color("#4e3a1e"), 5: Color("#5a1c1c") }
const SIX_FRAME:= { "ilsa": Color("#6fae7a"), "wurm": Color("#9a9a9a"), "vil": Color("#f2efe6") }
const WAX:= { 1: Color("#6b4a2c"), 2: Color("#6b4a2c"), 3: Color("#b9c0c8"), 4: Color("#e0b84a"), 5: Color("#c0392b"), 6: Color("#6b4a2c") }
const SEATS:= [Vector2(150, 360), Vector2(780, 330), Vector2(330, 420)]
const SEAT_COLORS:= [Color("#3a4a6a"), Color("#5a3a3a"), Color("#3a5a3a")]
const LOTTE_FACE:= { 1: "smile", 2: "smile", 3: "smile", 4: "proud", 5: "surprised", 6: "worried" }

var tavern: Control
var mode:= ""
var line: Label
var speaker_tag: Label
var step:= 0
var steps: Array = []
var busy:= false
var locked_until:= 0.0
var shown: Dictionary = {}


static func open(host: Control, what: String) -> RecruitUI:
	var old:= host.get_node_or_null("RecruitUI")
	if old != null:
		# 名前がぶつからないよう、すぐ外してから消す
		host.remove_child(old)
		old.queue_free()
	var ui:= RecruitUI.new()
	ui.name = "RecruitUI"
	ui.tavern = host
	ui.mode = what
	ui.theme = host.theme
	host.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui._build()
	return ui


func _say(text: String) -> void:
	if tavern != null and tavern.has_method("say"):
		tavern.call("say", text)


func close() -> void:
	queue_free()
	if tavern != null and tavern.has_method("refresh_gold"):
		tavern.call("refresh_gold")


func _build() -> void:
	for child in get_children():
		# 名前がぶつからないよう、すぐ外してから消す
		remove_child(child)
		child.queue_free()
	match mode:
		"upgrade":
			_build_upgrade()
		"menu":
			_build_menu()
		"drink":
			_build_drink()
		"room":
			_build_room()
		"show":
			_build_show()
		"ten":
			_build_ten()


func _dim(alpha: float = 0.55) -> ColorRect:
	var dim:= ColorRect.new()
	dim.color = Color(0, 0, 0, alpha)
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return dim


func _back(parent: Control, x: float, y: float, action: Callable = Callable()) -> Button:
	var back:= UI2.button(L.t("ui2.recruit.back"), "gold", 17)
	back.name = "RecruitBack"
	back.pressed.connect(action if action.is_valid() else close)
	UI2.add(parent, back, x, y, 130, 40)
	return back


# ================================================================ 酒場の改修

func _build_upgrade() -> void:
	RecruitData._d()["upgrade_seen"] = true
	BetData.save()
	_dim()
	var win:= UI2.wood_frame(self, 110, 50, 1060, 560)
	UI2.add(win, UI2.label(L.t("ui2.upgrade.title"), 30, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true), 30, 18, 400, 44)
	var gold:= UI2.label(L.t("ui2.upgrade.gold", { "n": BetData.wallet() }), 22, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT, true)
	gold.name = "UpgradeGold"
	UI2.add(win, gold, 640, 22, 380, 36)
	_tavern_card(win, 24, 84)
	_upgrade_card(win, "vault", 360, 84)
	_upgrade_card(win, "room", 696, 84)
	_back(win, 1060 - 160, 560 - 56)


# 酒場の格：上げると、金庫と待機所をその格まで広げられる
func _tavern_card(win: Control, x: float, y: float) -> void:
	var card:= UI2.panel(Color(0.24, 0.16, 0.08, 0.95), UI2.GOLD, 2, 6)
	card.name = "Upgrade_tavern"
	UI2.add(win, card, x, y, 324, 400)
	UI2.add(card, UI2.label(L.t("ui2.upgrade.tavern"), 26, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true), 18, 14, 290, 36)
	var sub:= UI2.wrap_label(L.t("ui2.upgrade.tavern_sub"), 14, UI2.CREAM_DIM, 290)
	UI2.add(card, sub, 18, 50, 290, 40)
	var now:= BetData.tavern_lv()
	var top:= BetData.tavern_max_lv()
	var ry:= 96.0
	for level in Admin.cfg("tavern.levels", []):
		var lv:= int(level.get("lv", 1))
		var here:= lv == now
		var shut:= lv > top
		var row:= UI2.panel(Color(0.5, 0.36, 0.12, 0.55) if here else Color(1, 1, 1, 0.05), UI2.GOLD if here else Color(UI2.GOLD, 0.35), 2 if here else 1, 4)
		UI2.add(card, row, 18, ry, 288, 40)
		UI2.add(row, UI2.label(L.t("ui2.upgrade.tavern_lv", { "lv": lv, "name": String(level.get("name", "")) }), 18, UI2.CREAM if not shut and lv <= now + 1 else UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_LEFT, true), 12, 4, 180, 32)
		var mark:= L.t("ui2.upgrade.now") if here else (L.t("ui2.upgrade.soon") if shut else (L.t("ui2.upgrade.next") if lv == now + 1 else ""))
		if mark != "":
			UI2.add(row, UI2.label(mark, 14, UI2.GOLD_TEXT if not shut else UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT, true), 150, 8, 126, 24)
		ry += 50.0
	var next:= BetData.tavern_level_info(now + 1)
	var can_go:= not next.is_empty() and now + 1 <= top
	var buy:= UI2.button(L.t("ui2.upgrade.buy_tavern", { "n": int(next.get("price", 0)) }) if can_go else L.t("ui2.upgrade.max_tavern"), "red", 18)
	buy.name = "UpgradeBuy_tavern"
	UI2.add(card, buy, 18, 400 - 64, 288, 48)
	if not can_go:
		buy.disabled = true
	elif not RecruitData.can_pay(int(next.get("price", 0))):
		buy.modulate = Color(1, 1, 1, 0.5)
	buy.pressed.connect(func():
		if not can_go:
			return
		if not RecruitData.upgrade_tavern():
			Sfx.play("deny")
			_say(L.t("ui2.upgrade.short"))
			return
		Sfx.play("buy")
		_say(L.t("ui2.upgrade.done_tavern", { "name": String(BetData.tavern_level().get("name", "")) }))
		if tavern != null and tavern.has_method("_build"):
			tavern.call("_build")
		_build())


func _upgrade_card(win: Control, kind: String, x: float, y: float) -> void:
	var card:= UI2.panel(Color(0.2, 0.15, 0.1, 0.9), Color(UI2.GOLD, 0.6), 1, 6)
	card.name = "Upgrade_" + kind
	UI2.add(win, card, x, y, 324, 400)
	UI2.add(card, UI2.label(L.t("ui2.upgrade." + kind), 26, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), 18, 14, 290, 36)
	UI2.add(card, UI2.wrap_label(L.t("ui2.upgrade.%s_sub" % kind), 14, UI2.CREAM_DIM, 290), 18, 50, 290, 40)
	var now:= RecruitData.lv(kind)
	var cap_lv:= BetData.tavern_lv()
	var ry:= 96.0
	for one in RecruitData.levels(kind):
		var lv:= int(one.get("lv", 1))
		var here:= lv == now
		var row:= UI2.panel(Color(0.5, 0.36, 0.12, 0.55) if here else Color(1, 1, 1, 0.05), UI2.GOLD if here else Color(UI2.GOLD, 0.35), 2 if here else 1, 4)
		UI2.add(card, row, 18, ry, 288, 40)
		var text:= L.t("ui2.upgrade.vault_lv", { "lv": lv, "n": _commas(int(one.get("cap", 0))) }) if kind == "vault" else L.t("ui2.upgrade.room_lv", { "lv": lv, "n": int(one.get("slots", 0)) })
		UI2.add(row, UI2.label(text, 17, UI2.CREAM if lv <= mini(now + 1, cap_lv) else UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_LEFT, true), 12, 4, 190, 32)
		var mark:= L.t("ui2.upgrade.now") if here else (L.t("ui2.upgrade.next") if lv == now + 1 and lv <= cap_lv else "")
		if mark != "":
			UI2.add(row, UI2.label(mark, 14, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT, true), 150, 8, 126, 24)
		ry += 50.0
	var next:= RecruitData.next_info(kind)
	var over:= RecruitData.over_tavern(kind)
	var label:= L.t("ui2.upgrade.max") if next.is_empty() else (L.t("ui2.upgrade.need_tavern", { "lv": int(next.get("lv", 0)) }) if over else L.t("ui2.upgrade.buy", { "n": int(next.get("price", 0)) }))
	var buy:= UI2.button(label, "gold", 17 if not over else 14)
	buy.name = "UpgradeBuy_" + kind
	UI2.add(card, buy, 18, 400 - 64, 288, 48)
	if next.is_empty() or over:
		buy.disabled = true
	elif not RecruitData.can_pay(int(next.get("price", 0))):
		buy.modulate = Color(1, 1, 1, 0.5)
	buy.pressed.connect(func():
		if next.is_empty() or over:
			return
		if not RecruitData.upgrade(kind):
			Sfx.play("deny")
			_say(L.t("ui2.upgrade.short"))
			return
		Sfx.play("buy")
		_say(L.t("ui2.upgrade.done_vault" if kind == "vault" else "ui2.upgrade.done_room"))
		_build())


static func _commas(n: int) -> String:
	var s:= str(n)
	var out:= ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return s + out


# ================================================================ 傭兵の勧誘（3つの入口）

func _build_menu() -> void:
	_dim(0.35)
	var m: Dictionary = Admin.cfg("tavern.menu", { "x": 930, "y": 84, "w": 326 })
	var x:= float(m["x"])
	var y:= float(m["y"])
	var w:= float(m["w"])
	var box:= UI2.panel(Color(0.08, 0.06, 0.05, 0.96), UI2.GOLD, 2, 6)
	UI2.add(self, box, x - 10, y - 6, w + 20, 330)
	UI2.add(box, UI2.label("◆ " + L.t("ui2.recruit.head"), 15, UI2.GOLD_TEXT), 14, 10, w, 24)
	var lotte:= _menu_item(box, "RecruitLotte", L.t("ui2.recruit.lotte"), L.t("ui2.recruit.lotte_price", { "n": int(RecruitData.cfg("recruit.lotte.price", 400)) }), 44, func(): _start("lotte"))
	UI2.add(lotte, UI2.label(L.t("ui2.recruit.lotte_left", { "n": RecruitData.lotte_left() }), 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT), w - 180, 34, 170, 16)
	_menu_item(box, "RecruitDrink", L.t("ui2.recruit.drink"), "", 116, func(): mode = "drink"; _build())
	_menu_item(box, "RecruitRoom", L.t("ui2.recruit.room"), L.t("ui2.room.count", { "n": RecruitData.room().size(), "cap": RecruitData.room_slots() }), 188, func(): mode = "room"; _build())
	_back(box, w + 20 - 150, 330 - 54)


func _menu_item(box: Control, item_name: String, text: String, side: String, y: float, action: Callable) -> Button:
	var b:= UI2.button("", "ghost", 17)
	b.name = item_name
	UI2.add(box, b, 10, y, box.size.x - 20, 58)
	UI2.add(b, UI2.label(text, 18, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), 14, 8, 220, 28)
	if side != "":
		UI2.add(b, UI2.label(side, 16, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT, true), b.size.x - 170, 8, 156, 26)
	for child in b.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.pressed.connect(action)
	return b


# 支払いと抽選（止まる理由があれば、ロッテが言って終わる）
func _start(kind: String, force_star: int = 0, force_id: String = "") -> void:
	var price:= int(RecruitData.cfg("recruit.%s.price" % kind, 400 if kind == "lotte" else 50))
	var got:= RecruitData.begin(kind, force_star, force_id)
	if got.has("error"):
		Sfx.play("deny")
		match String(got["error"]):
			"day":
				_say(L.t("ui2.recruit.err_day"))
			"gold":
				_say(L.t("ui2.recruit.err_gold", { "n": price }))
			"room":
				_say(L.t("ui2.recruit.err_room"))
		return
	Sfx.play("buy")
	mode = "show"
	_build()


# ================================================================ 自分で声をかける（席を選ぶ）

func _build_drink() -> void:
	_dim(0.25)
	UI2.add(self, UI2.label(L.t("ui2.recruit.pick_seat"), 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 70, 900, 34)
	for i in SEATS.size():
		var seat: Vector2 = SEATS[i]
		var guest:= Control.new()
		guest.name = "Seat%d" % i
		guest.mouse_filter = Control.MOUSE_FILTER_STOP
		guest.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		UI2.add(self, guest, seat.x, seat.y, 120, 150)
		var color: Color = SEAT_COLORS[i]
		guest.draw.connect(func():
			# フードの客の影絵（色だけ席ごとに変える）
			guest.draw_circle(Vector2(60, 46), 34, color)
			guest.draw_colored_polygon(PackedVector2Array([Vector2(14, 150), Vector2(30, 76), Vector2(90, 76), Vector2(106, 150)]), color)
			guest.draw_circle(Vector2(60, 52), 20, color.darkened(0.55))
			guest.draw_arc(Vector2(60, 46), 36, 0, TAU, 32, Color(UI2.GOLD, 0.7), 2.0))
		var buy:= UI2.button(L.t("ui2.recruit.buy_drink", { "n": int(RecruitData.cfg("recruit.drink.price", 50)) }), "gold", 15)
		buy.name = "BuyDrink%d" % i
		UI2.add(self, buy, seat.x - 30, seat.y + 156, 180, 38)
		if not RecruitData.can_pay(int(RecruitData.cfg("recruit.drink.price", 50))):
			buy.modulate = Color(1, 1, 1, 0.5)
		var at:= i
		buy.pressed.connect(func():
			shown["seat"] = at
			_start("drink"))
	# 全員に酒をふるまう（10連）
	var ten_price:= int(RecruitData.cfg("recruit.drink.price", 50)) * RecruitData.TEN
	var ten:= UI2.button(L.t("ui2.recruit.treat_all", { "n": ten_price }), "red", 15)
	ten.name = "TreatAll"
	UI2.add(self, ten, 470, 620, 280, 40)
	if not RecruitData.can_pay(ten_price):
		ten.modulate = Color(1, 1, 1, 0.5)
	ten.pressed.connect(func():
		var got:= RecruitData.begin_ten()
		if got.has("error"):
			Sfx.play("deny")
			_say(L.t("ui2.recruit.err_room") if String(got["error"]) == "room" else L.t("ui2.recruit.err_gold", { "n": ten_price }))
			return
		Sfx.play("buy")
		ten_chosen = []
		mode = "ten"
		_build())
	_back(self, 760, 620)
	if not RecruitData.ten_pending().is_empty():
		mode = "ten"
		_build.call_deferred()


# ================================================================ 全員に酒をふるまう（10連）の結果：入れる人を選ぶ

var ten_chosen: Array = []

func _build_ten() -> void:
	var ids:= RecruitData.ten_pending()
	if ids.is_empty():
		mode = "drink"
		_build()
		return
	_dim(0.8)
	var free:= RecruitData.room_free()
	ten_chosen = ten_chosen.filter(func(id): return id in ids)
	UI2.add(self, UI2.label(L.t("ui2.recruit.ten_head"), 26, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 16, 1280, 38)
	UI2.add(self, UI2.label(L.t("ui2.recruit.ten_pick", { "n": ten_chosen.size(), "free": free }), 17, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER), 0, 56, 1280, 26)
	var card_w:= 300.0 * 0.5
	var gap:= 16.0
	var left:= (1280.0 - (card_w * 5 + gap * 4)) / 2.0
	for i in ids.size():
		var id: String = ids[i]
		var who:= RecruitData.person(id)
		if who.is_empty():
			continue
		var card:= card_for(who, 0.5)
		card.name = "TenCard%d" % i
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var picked: bool = id in ten_chosen
		if picked:
			var glow:= UI2.panel(Color(0, 0, 0, 0), UI2.GOLD, 4, 8)
			glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(glow)
			glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			var mark:= UI2.label(L.t("ui2.recruit.ten_mark"), 15, Color.BLACK, HORIZONTAL_ALIGNMENT_CENTER)
			var tag:= UI2.panel(UI2.GOLD, UI2.GOLD, 1, 4)
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			UI2.add(card, tag, 8, 8, 70, 24)
			UI2.add(tag, mark, 0, 1, 70, 22)
		else:
			card.modulate = Color(0.75, 0.75, 0.75)
		card.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				if id in ten_chosen:
					ten_chosen.erase(id)
				elif ten_chosen.size() < RecruitData.room_slots():
					ten_chosen.append(id)
				else:
					Sfx.play("deny")
					return
				Sfx.play("tab")
				_build())
		UI2.add(self, card, left + (i % 5) * (card_w + gap), 90 + (i / 5) * 264, card_w, 250)
	var done:= UI2.button(L.t("ui2.recruit.ten_done", { "n": ten_chosen.size() }), "red", 17)
	done.name = "TenDone"
	UI2.add(self, done, 440, 650, 400, 52)
	done.pressed.connect(func():
		var finish:= func():
			RecruitData.finish_ten(ten_chosen.duplicate())
			Sfx.play("buy" if not ten_chosen.is_empty() else "tab")
			_say(L.t("ui2.recruit.ten_said", { "n": ten_chosen.size() }))
			ten_chosen = []
			mode = "drink"
			_build()
		var short:= ten_chosen.size() - RecruitData.room_free()
		if short > 0:
			_open_swap(short, finish)
		else:
			finish.call())


# ================================================================ 勧誘の演出

func _build_show() -> void:
	var p:= RecruitData.pending()
	if p.is_empty():
		close()
		return
	shown = p.duplicate()
	var who:= RecruitData.person(String(p["id"]))
	var star:= int(p["star"])
	var first_time:= not RecruitData.seen(String(p["id"]))
	steps = []
	if not p.get("greet_only", false):
		steps.append(_step_hint.bind(p))
		steps.append(_step_reveal.bind(p, who))
	steps.append(_step_greet.bind(p, who))
	# 演出を最後まで見ないで閉じたら、次は「あいさつ」から
	RecruitData._d()["recruit_pending"]["greet_only"] = true
	BetData.save()
	step = 0
	# ★5・★6 は、はじめて見るときだけ早送りできない
	shown["no_skip"] = star >= 5 and first_time
	var catcher:= _dim(0.78)
	catcher.name = "ShowCatcher"
	catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	catcher.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_advance())
	var stage:= Control.new()
	stage.name = "ShowStage"
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line = UI2.dialog(self, 32, 720 - 28 - 132, 1280 - 64, 132, L.t("ui2.speaker.receptionist"), "", 20)
	line.name = "ShowLine"
	var tag: Variant = line.get_meta("speaker_label", null)
	speaker_tag = tag if tag is Label else null
	_run_step()


func _stage() -> Control:
	return get_node("ShowStage")


func _clear_stage() -> void:
	for child in _stage().get_children():
		child.queue_free()


func _advance() -> void:
	if busy:
		# ★5・★6 のはじめての見せ場（出た瞬間）だけは早送りできない
		if (shown.get("no_skip", false) and step == steps.size() - 2) or Time.get_ticks_msec() < locked_until:
			return
		busy = false
	if step >= steps.size() - 1:
		return
	step += 1
	_run_step()


func _run_step() -> void:
	var call: Callable = steps[step]
	call.call()


func _set_line(who: String, text: String) -> void:
	if speaker_tag != null:
		speaker_tag.text = who
		# 名札は名前の長さに合わせて広げる
		var plate:= speaker_tag.get_parent() as Control
		if plate != null and plate != line:
			var want:= maxf(speaker_tag.get_minimum_size().x + 36.0, 120.0)
			plate.size.x = want
			speaker_tag.size.x = want
	line.text = UI2.lines(text)


func _lotte_face(face: String) -> void:
	var old:= _stage().get_node_or_null("LotteFace")
	if old != null:
		old.queue_free()
	var pic:= UI2.picture(UI2.ART + "lotte/lotte_%s.png" % face)
	pic.name = "LotteFace"
	UI2.add(_stage(), pic, 1030, 330, 220, 290)


# ① 前ぶれ（ロッテの紹介状の封蝋／一杯おごったときの飲みっぷり）
func _step_hint(p: Dictionary) -> void:
	_clear_stage()
	var star:= int(p["star"])
	var hint:= int(p.get("hint", star))
	if star == 6:
		hint = 1
	var kind:= String(p.get("kind", "lotte"))
	if kind == "lotte":
		_lotte_face("smile")
		_set_line(L.t("ui2.speaker.receptionist"), L.t("ui2.recruit.lotte_go") if hint >= 3 else L.t("ui2.recruit.lotte_low"))
		var letter:= _letter(hint)
		UI2.add(_stage(), letter, 520, 300, 240, 160)
		var open_b:= UI2.button(L.t("ui2.recruit.letter"), "gold", 17)
		open_b.name = "OpenLetter"
		UI2.add(_stage(), open_b, 540, 476, 200, 44)
		open_b.pressed.connect(_advance)
		if hint < star and star < 6:
			busy = true
			var tween:= letter.create_tween()
			tween.tween_interval(1.1)
			tween.tween_callback(func():
				_set_wax(letter, star)
				Sfx.play("bell")
				_set_line(L.t("ui2.speaker.receptionist"), L.t("ui2.recruit.lotte_shake"))
				busy = false)
		elif star == 5:
			_shake(letter)
			_set_line(L.t("ui2.speaker.receptionist"), L.t("ui2.recruit.lotte_shake"))
	else:
		var seat: Vector2 = SEATS[int(shown.get("seat", 0))]
		var mug:= _mug()
		UI2.add(_stage(), mug, 640, seat.y + 40, 40, 44)
		var slide:= mug.create_tween()
		slide.tween_property(mug, "position", Vector2(seat.x + 40, seat.y + 40), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		var key:= "ui2.recruit.hint_drink_%d" % mini(maxi(hint, 1) if hint != 2 else 1, 5)
		_set_line(L.t("ui2.recruit.patron"), L.t(key))
		if hint < star and star < 6:
			busy = true
			slide.tween_interval(1.0)
			slide.tween_callback(func():
				Sfx.play("bell")
				_set_line(L.t("ui2.recruit.patron"), L.t("ui2.recruit.hint_change") + "\n" + L.t("ui2.recruit.hint_drink_%d" % mini(star, 5)))
				busy = false)


func _letter(hint: int) -> Control:
	var letter:= Control.new()
	letter.name = "Letter"
	letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	letter.set_meta("wax", WAX.get(hint, WAX[1]))
	letter.draw.connect(func():
		letter.draw_rect(Rect2(0, 0, 240, 160), Color("#efe3c8"))
		letter.draw_rect(Rect2(0, 0, 240, 160), Color("#7a6550"), false, 3.0)
		letter.draw_polyline(PackedVector2Array([Vector2(0, 0), Vector2(120, 86), Vector2(240, 0)]), Color("#7a6550"), 3.0)
		letter.draw_circle(Vector2(120, 86), 24, letter.get_meta("wax"))
		letter.draw_circle(Vector2(120, 86), 15, Color(letter.get_meta("wax")).darkened(0.25)))
	return letter


func _set_wax(letter: Control, star: int) -> void:
	letter.set_meta("wax", WAX.get(star, WAX[1]))
	letter.queue_redraw()
	_shake(letter)


func _shake(node: Control) -> void:
	var base:= node.position
	var t:= node.create_tween().set_loops(4)
	t.tween_property(node, "position", base + Vector2(4, 0), 0.04)
	t.tween_property(node, "position", base - Vector2(4, 0), 0.04)
	t.tween_property(node, "position", base, 0.04)


func _mug() -> Control:
	var mug:= Control.new()
	mug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mug.draw.connect(func():
		mug.draw_rect(Rect2(2, 8, 28, 34), Color("#c8a060"))
		mug.draw_rect(Rect2(2, 2, 28, 10), Color("#f4efe0"))
		mug.draw_arc(Vector2(32, 24), 8, -PI / 2, PI / 2, 12, Color("#c8a060"), 4.0))
	return mug


# ② 出た瞬間（★ごとに違う）
func _step_reveal(p: Dictionary, who: Dictionary) -> void:
	_clear_stage()
	var star:= int(p["star"])
	var kind:= String(p.get("kind", "lotte"))
	var id:= String(who.get("id", ""))
	busy = true
	locked_until = Time.get_ticks_msec() + 600
	if star >= 6:
		_reveal_six(who, kind)
		return
	if star == 5:
		_reveal_five(who, kind)
		return
	# ★1〜4：木・銀・金の枠のカード。右に種族・職と名前
	var card:= _card(who, 1.0)
	card.position = Vector2(300, 60)
	card.modulate.a = 0.0
	_stage().add_child(card)
	var appear:= card.create_tween()
	appear.tween_property(card, "modulate:a", 1.0, 0.35)
	if star == 4:
		_rays(Color(1, 0.85, 0.4, 0.22))
		_specks(Color("#e8c25a"), 26, 9.0)
		Sfx.play("bet_win")
	elif star == 3:
		_specks(Color("#dfe6ee"), 16, 5.0)
		Sfx.play("bell")
	else:
		_specks(Color(0.75, 0.68, 0.55, 0.6), 10, 4.0)
	UI2.add(_stage(), UI2.label(L.t("ui2.recruit.race_job", { "race": who.get("race", ""), "job": who.get("job", "") }), 20, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), 680, 170, 500, 30)
	var name_label:= UI2.label(String(who.get("name", "")), 42, Color("#f3ead8") if star < 4 else UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	UI2.add(_stage(), name_label, 680, 206, 560, 60)
	_lotte_face(LOTTE_FACE.get(star, "smile"))
	if kind == "lotte":
		_set_line(L.t("ui2.speaker.receptionist"), L.t("ui2.recruit.say_%d" % (1 if star <= 2 else star)))
	else:
		_set_line(String(who.get("name", "")), String(who.get("pitch", "")))
	appear.tween_callback(func(): busy = false)


# ★1〜★4 のカード（待機所でも使う）
static func card_for(who: Dictionary, scale_by: float) -> Control:
	var star:= int(who.get("star", 1))
	var w:= 300.0 * scale_by
	var small:= scale_by < 0.8
	var h:= 420.0 * scale_by + (40.0 if small else 0.0)
	var frame: Color = SIX_FRAME.get(String(who.get("id", "")), WOOD_STAR.get(mini(star, 5), WOOD_STAR[1]))
	var card:= UI2.panel(CARD_BG.get(mini(star, 5), CARD_BG[1]), frame, maxi(int(4 * scale_by), 2), int(10 * scale_by))
	card.name = "RecruitCard"
	card.size = Vector2(w, h)
	card.custom_minimum_size = Vector2(w, h)
	var pic:= UI2.picture(RecruitData.art(String(who.get("id", ""))))
	UI2.add(card, pic, 10 * scale_by, 10 * scale_by, w - 20 * scale_by, 340 * scale_by)
	var stars:= UI2.label("★".repeat(star), int(26 * scale_by) if not small else 14, UI2.GOLD_TEXT if star >= 3 else Color(0.75, 0.62, 0.4), HORIZONTAL_ALIGNMENT_CENTER, true)
	UI2.add(card, stars, 0, 336 * scale_by, w, 34 * scale_by)
	if small:
		# 待機所の小さなカード：名前（長ければ「…」）と、種族・職
		var name_label:= UI2.label(String(who.get("name", "")), 14, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true)
		name_label.clip_text = true
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		UI2.add(card, name_label, 6, h - 44, w - 12, 22)
		UI2.add(card, UI2.label(L.t("ui2.recruit.race_job", { "race": who.get("race", ""), "job": who.get("job", "") }), 12, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER), 0, h - 22, w, 18)
	for child in card.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	return card


func _card(who: Dictionary, scale_by: float) -> Control:
	return card_for(who, scale_by)


func _rays(color: Color) -> void:
	var rays:= Control.new()
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.pivot_offset = Vector2(450, 270)
	_stage().add_child(rays)
	rays.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rays.draw.connect(func():
		for i in 14:
			var a:= TAU * i / 14.0
			var c:= Vector2(450, 270)
			rays.draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a - 0.08) * 1200, c + Vector2.from_angle(a + 0.08) * 1200]), color))
	_stage().move_child(rays, 0)
	rays.create_tween().set_loops().tween_property(rays, "rotation", TAU, 40.0).from(0.0)


func _specks(color: Color, count: int, size: float) -> void:
	for i in count:
		var s:= ColorRect.new()
		s.color = color
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.size = Vector2(size, size * 0.6)
		s.position = Vector2(randf_range(80, 1180), randf_range(-60, 60))
		_stage().add_child(s)
		var fall:= s.create_tween()
		fall.tween_property(s, "position:y", randf_range(380, 640), randf_range(1.6, 3.2)).set_trans(Tween.TRANS_SINE)
		fall.parallel().tween_property(s, "modulate:a", 0.0, 3.2)


# ★5：画面が暗くなり、上から光。本人が酒場の真ん中に立つ。名前は章題のように大きく
func _reveal_five(who: Dictionary, kind: String) -> void:
	var dark:= ColorRect.new()
	dark.color = Color(0, 0, 0, 0.0)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage().add_child(dark)
	dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var beam:= ColorRect.new()
	beam.color = Color(1, 0.86, 0.5, 0.0)
	beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(_stage(), beam, 330, 0, 300, 620)
	var person:= UI2.picture(RecruitData.art(String(who.get("id", ""))))
	person.modulate.a = 0.0
	UI2.add(_stage(), person, 250, 60, 460, 560)
	var seq:= dark.create_tween()
	seq.tween_property(dark, "color:a", 0.75, 0.6)
	seq.tween_callback(func(): Sfx.play("bell"))
	seq.tween_property(beam, "color:a", 0.32, 0.5)
	seq.tween_interval(0.5)
	seq.tween_property(person, "modulate:a", 1.0, 0.6)
	seq.tween_callback(func():
		Sfx.play("applause")
		_specks(Color("#ffd27a"), 34, 7.0)
		dark.color = Color(0.1, 0.05, 0.0, 0.35))
	seq.tween_callback(func(): _chapter_title(who, L.t("ui2.recruit.legend")))
	seq.tween_callback(func():
		_lotte_face(LOTTE_FACE[5])
		if kind == "lotte":
			_set_line(L.t("ui2.speaker.receptionist"), L.t("ui2.recruit.say_5"))
		else:
			_set_line(String(who.get("name", "")), String(who.get("pitch", "")))
		busy = false)


func _chapter_title(who: Dictionary, over: String) -> void:
	var star:= int(who.get("star", 5))
	UI2.add(_stage(), UI2.label(over, 20, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true), 760, 120, 480, 30)
	var title:= UI2.label(String(who.get("name", "")), 44, Color("#f3ead8"), HORIZONTAL_ALIGNMENT_LEFT, true)
	title.add_theme_constant_override("outline_size", 6)
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	UI2.add(_stage(), title, 760, 152, 500, 64)
	var rule:= ColorRect.new()
	rule.color = Color(UI2.GOLD, 0.8)
	UI2.add(_stage(), rule, 760, 222, 460, 2)
	UI2.add(_stage(), UI2.label("★".repeat(star) + "　" + L.t("ui2.recruit.race_job", { "race": who.get("race", ""), "job": who.get("job", "") }), 15, UI2.GOLD_TEXT), 760, 230, 480, 24)


# ★6：いつもの演出が始まるが、カードは出ない。酒場の中でその人だけのふしぎが起き、本人が立ち姿で立つ
func _reveal_six(who: Dictionary, kind: String) -> void:
	var id:= String(who.get("id", ""))
	_set_line("", L.t("ui2.recruit.hush"))
	var tint:= ColorRect.new()
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tint.color = Color(0, 0, 0, 0.0)
	_stage().add_child(tint)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var seq:= tint.create_tween()
	seq.tween_property(tint, "color:a", 0.55, 1.0)
	seq.tween_interval(0.8)
	seq.tween_callback(_six_effect.bind(id, tint))
	seq.tween_interval(2.4)
	seq.tween_callback(func():
		var stand:= UI2.picture(RecruitData.stand_art(id))
		stand.modulate.a = 0.0
		UI2.add(_stage(), stand, 330, 20, 300, 640)
		stand.create_tween().tween_property(stand, "modulate:a", 1.0, 0.8)
		Sfx.play("applause")
		_chapter_title(who, ""))
	seq.tween_interval(0.9)
	seq.tween_callback(func():
		_lotte_face(LOTTE_FACE[6])
		if kind == "lotte":
			_set_line(L.t("ui2.speaker.receptionist"), L.t("ui2.recruit.say_6"))
		else:
			_set_line(String(who.get("name", "")), String(who.get("pitch", "")))
		busy = false)


func _six_effect(id: String, tint: ColorRect) -> void:
	_set_line("", L.t("ui2.recruit.six_%s" % id))
	if id == "vil":
		Sfx.play("bell")
		var arrow:= Control.new()
		arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI2.add(_stage(), arrow, 120, 120, 200, 120)
		arrow.draw.connect(_draw_target.bind(arrow))
	elif id == "ilsa":
		tint.color = Color(0.1, 0.4, 0.2, 0.5)
		_specks(Color("#7fdc9a"), 30, 8.0)
	else:
		tint.color = Color(0.5, 0.2, 0.0, 0.45)
		var shadow:= ColorRect.new()
		shadow.color = Color(0, 0, 0, 0.6)
		shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI2.add(_stage(), shadow, -400, 120, 380, 90)
		shadow.create_tween().tween_property(shadow, "position:x", 1400.0, 2.2)


func _draw_target(arrow: Control) -> void:
	arrow.draw_circle(Vector2(60, 60), 50, Color("#c8463a"))
	arrow.draw_circle(Vector2(60, 60), 32, Color("#efe3c8"))
	arrow.draw_circle(Vector2(60, 60), 14, Color("#c8463a"))
	arrow.draw_line(Vector2(60, 60), Vector2(190, 20), Color("#5a3a22"), 4.0)
	arrow.draw_line(Vector2(178, 14), Vector2(196, 22), Color("#d8d4c8"), 4.0)


# ③ 本人のあいさつ。左に本人の絵（★6 は立ち姿）、話し手は本人。「待機所に入れる」（一杯おごったときは「やめておく」も）
func _step_greet(p: Dictionary, who: Dictionary) -> void:
	_clear_stage()
	busy = false
	var star:= int(p["star"])
	var id:= String(who.get("id", ""))
	var pic:= UI2.picture(RecruitData.stand_art(id) if star >= 6 else RecruitData.art(id))
	UI2.add(_stage(), pic, 60, 40 if star >= 6 else 150, 300 if star >= 6 else 360, 520 if star >= 6 else 420)
	_lotte_face(LOTTE_FACE.get(star, "smile"))
	_chapter_title(who, L.t("ui2.recruit.legend") if star >= 5 else "")
	_set_line(String(who.get("name", "")), String(who.get("greet", "")))
	var accept:= UI2.button(L.t("ui2.recruit.to_room"), "red", 19)
	accept.name = "RecruitAccept"
	UI2.add(_stage(), accept, 760, 440, 260, 52)
	accept.pressed.connect(func():
		var done:= func():
			RecruitData.accept()
			Sfx.play("hire")
			mode = "room"
			_build()
		if RecruitData.room_free() <= 0:
			_open_swap(1, done)
		else:
			done.call())
	if String(p.get("kind", "")) == "drink":
		var decline:= UI2.button(L.t("ui2.recruit.decline"), "ghost", 16)
		decline.name = "RecruitDecline"
		UI2.add(_stage(), decline, 1030, 446, 160, 42)
		decline.pressed.connect(func():
			RecruitData.decline()
			close())


# ================================================================ 待機所がいっぱいのとき：帰ってもらう人を選んで入れ替える

func _open_swap(need: int, then: Callable) -> void:
	var old:= get_node_or_null("SwapSheet")
	if old != null:
		remove_child(old)
		old.queue_free()
	var sheet:= ColorRect.new()
	sheet.name = "SwapSheet"
	sheet.color = Color(0.06, 0.04, 0.03, 0.97)
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(sheet)
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var marked: Array = []
	var redraw: Dictionary = {}
	redraw["go"] = func():
		for child in sheet.get_children():
			sheet.remove_child(child)
			child.queue_free()
		UI2.add(sheet, UI2.label(L.t("ui2.recruit.swap_head"), 24, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 16, 1280, 36)
		UI2.add(sheet, UI2.label(L.t("ui2.recruit.swap_pick", { "need": need, "n": marked.size() }), 17, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER), 0, 54, 1280, 26)
		var scroll:= ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		UI2.add(sheet, scroll, 60, 90, 1160, 540)
		var grid:= GridContainer.new()
		grid.columns = 7
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 12)
		scroll.add_child(grid)
		var list: Array = RecruitData.room().duplicate()
		list.sort_custom(func(a, b): return int(RecruitData.person(String(a["id"])).get("star", 0)) < int(RecruitData.person(String(b["id"])).get("star", 0)))
		for one in list:
			var who:= RecruitData.person(String(one["id"]))
			if who.is_empty():
				continue
			var n:= int(one["n"])
			var card:= card_for(who, 0.5)
			card.name = "SwapCard%d" % n
			card.mouse_filter = Control.MOUSE_FILTER_STOP
			card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			if n in marked:
				card.modulate = Color(1, 0.6, 0.6)
				var tag:= UI2.panel(Color("#c0392b"), Color("#c0392b"), 1, 4)
				tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
				UI2.add(card, tag, 8, 8, 80, 24)
				UI2.add(tag, UI2.label(L.t("ui2.recruit.swap_mark"), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), 0, 1, 80, 22)
			card.gui_input.connect(func(event: InputEvent):
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					if n in marked:
						marked.erase(n)
					elif marked.size() < need:
						marked.append(n)
					else:
						Sfx.play("deny")
						return
					Sfx.play("tab")
					redraw["go"].call())
			grid.add_child(card)
		var ok:= UI2.button(L.t("ui2.recruit.swap_ok", { "n": marked.size() }), "red", 17)
		ok.name = "SwapOk"
		ok.disabled = marked.size() < need
		if ok.disabled:
			ok.modulate = Color(1, 1, 1, 0.5)
		UI2.add(sheet, ok, 420, 650, 340, 52)
		ok.pressed.connect(func():
			if marked.size() < need:
				return
			for n in marked:
				RecruitData.dismiss(n)
			remove_child(sheet)
			sheet.queue_free()
			then.call())
		var cancel:= UI2.button(L.t("ui2.recruit.swap_cancel"), "ghost", 16)
		cancel.name = "SwapCancel"
		UI2.add(sheet, cancel, 780, 656, 180, 42)
		cancel.pressed.connect(func():
			remove_child(sheet)
			sheet.queue_free())
	redraw["go"].call()


# ================================================================ 待機所

var room_sort:= "star"
var room_job:= ""
var room_pick:= -1


func _build_room() -> void:
	_dim()
	var win:= UI2.wood_frame(self, 40, 24, 1200, 640)
	UI2.add(win, UI2.label(L.t("ui2.room.title"), 32, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true), 30, 14, 200, 46)
	UI2.add(win, UI2.label(L.t("ui2.room.count", { "n": RecruitData.room().size(), "cap": RecruitData.room_slots() }), 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), 200, 22, 160, 34)
	UI2.add(win, UI2.label(L.t("ui2.room.wip"), 15, UI2.CREAM_DIM), 360, 30, 300, 24)
	UI2.add(win, UI2.label(L.t("ui2.room.sort"), 16, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT), 650, 26, 80, 26)
	var sx:= 740.0
	for key in ["star", "job", "order"]:
		var b:= UI2.button(L.t("ui2.room.sort_" + key), "gold" if key == room_sort else "ghost", 15)
		b.name = "RoomSort_" + key
		UI2.add(win, b, sx, 20, 130, 36)
		b.pressed.connect(func(): room_sort = key; _build())
		sx += 138
	var fx:= 30.0
	for job in [""] + RecruitData.JOBS:
		var label_text: String = L.t("ui2.room.all") if job == "" else String(job)
		var f:= UI2.button(label_text, "gold" if job == room_job else "ghost", 15)
		f.name = "RoomJob_" + (job if job != "" else "all")
		var fw:= 80.0 if job == "" else 64.0
		UI2.add(win, f, fx, 66, fw, 32)
		f.pressed.connect(func(): room_job = job; _build())
		fx += fw + 8
	var list: Array = RecruitData.room().duplicate()
	if room_job != "":
		list = list.filter(func(one): return String(RecruitData.person(String(one["id"])).get("job", "")) == room_job)
	list.sort_custom(_room_less)
	var scroll:= ScrollContainer.new()
	scroll.name = "RoomScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(win, scroll, 24, 108, 1152, 466)
	var grid:= GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)
	if list.is_empty():
		grid.add_child(UI2.label(L.t("ui2.room.empty"), 18, UI2.CREAM_DIM))
	for one in list:
		var who:= RecruitData.person(String(one["id"]))
		if who.is_empty():
			continue
		var card:= card_for(who, 0.58)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var n:= int(one["n"])
		card.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_open_person(n))
		grid.add_child(card)
	_back(win, 1200 - 160, 640 - 56, close)


func _room_less(a: Dictionary, b: Dictionary) -> bool:
	var pa:= RecruitData.person(String(a["id"]))
	var pb:= RecruitData.person(String(b["id"]))
	if room_sort == "star" and int(pa.get("star", 0)) != int(pb.get("star", 0)):
		return int(pa.get("star", 0)) > int(pb.get("star", 0))
	if room_sort == "job":
		var ja:= RecruitData.JOBS.find(String(pa.get("job", "")))
		var jb:= RecruitData.JOBS.find(String(pb.get("job", "")))
		if ja != jb:
			return ja < jb
	return int(a["n"]) < int(b["n"])


# カードを押したとき：大きな絵と説明、「帰ってもらう」
func _open_person(n: int) -> void:
	var entry: Dictionary = {}
	for one in RecruitData.room():
		if int(one["n"]) == n:
			entry = one
	if entry.is_empty():
		return
	var who:= RecruitData.person(String(entry["id"]))
	var sheet:= ColorRect.new()
	sheet.name = "PersonSheet"
	sheet.color = Color(0, 0, 0, 0.6)
	add_child(sheet)
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			sheet.queue_free())
	var win:= UI2.wood_frame(sheet, 240, 90, 800, 520)
	var star:= int(who.get("star", 1))
	UI2.add(win, UI2.picture(RecruitData.stand_art(String(who["id"])) if star >= 6 else RecruitData.art(String(who["id"]))), 24, 24, 300, 470)
	UI2.add(win, UI2.label("★".repeat(star) + "　" + L.t("ui2.recruit.race_job", { "race": who.get("race", ""), "job": who.get("job", "") }), 16, UI2.GOLD_TEXT), 350, 40, 420, 24)
	UI2.add(win, UI2.label(String(who.get("name", "")), 30, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), 350, 70, 430, 44)
	var text:= UI2.label(String(who.get("line", "")), 17, UI2.CREAM)
	text.name = "PersonLine"
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# 名前のすぐ下から上詰めで書く（下の「帰ってもらう」と重ねない）
	text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	text.clip_text = true
	UI2.add(win, text, 350, 130, 420, 280)
	var bye:= UI2.button(L.t("ui2.room.dismiss"), "ghost", 16)
	bye.name = "Dismiss"
	UI2.add(win, bye, 350, 430, 220, 44)
	var asked:= { "yes": false }
	bye.pressed.connect(func():
		if not asked["yes"]:
			asked["yes"] = true
			bye.text = L.t("ui2.room.dismiss_confirm")
			bye.custom_minimum_size.x = 420
			bye.size.x = 420
			return
		RecruitData.dismiss(n)
		sheet.queue_free()
		_build())
