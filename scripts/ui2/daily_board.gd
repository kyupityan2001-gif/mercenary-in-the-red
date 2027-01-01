class_name DailyBoard
extends Control
# 酒場の掲示板：デイリーチャレンジ。日付・最初の団・特殊ルール・順位と、ボタン1つ（出発／続ける）だけを出す

var tavern: Control
var info: Dictionary = {}
var phase:= "loading"
var yesterday:= false
var rank_box: Control
var left_box: Control


static func open(host: Control) -> DailyBoard:
	var old:= host.get_node_or_null("DailyBoard")
	if old != null:
		host.remove_child(old)
		old.queue_free()
	var board:= DailyBoard.new()
	board.name = "DailyBoard"
	board.tavern = host
	board.theme = host.theme
	host.add_child(board)
	board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board._build()
	board._load()
	return board


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade:= ColorRect.new()
	shade.color = Color(0.05, 0.03, 0.02, 0.82)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI2.wood_frame(self, 60, 66, 1160, 630)
	UI2.plaque(self, L.t("daily.title"), 640, 50, 360, 40, 20)
	left_box = Control.new()
	left_box.name = "DailyToday"
	UI2.add(self, left_box, 90, 104, 600, 570)
	rank_box = Control.new()
	rank_box.name = "DailyRanking"
	UI2.add(self, rank_box, 720, 104, 470, 570)
	UI2.top_back(self, L.t("ui2.bet.back"), queue_free).name = "DailyBack"


func _load() -> void:
	_draw_left()
	_draw_ranking({})
	await Daily.send()
	if not is_inside_tree():
		return
	# 昨日の分が途中なら、それを先に続けられる
	if Daily.can_continue():
		info = Daily.state()
		phase = "resume"
	else:
		var answer:= await Net.daily_start(BetData.profile())
		if not is_inside_tree():
			return
		if answer["ok"]:
			info = { "day": answer["day"], "seed": answer["seed"], "run_id": answer["run_id"] }
			# 今日の分はもう終わっていて、結果がまだ届いていない
			var kept:= Daily.state()
			phase = "finished" if String(kept.get("run_id", "")) == String(info["run_id"]) and kept.get("finished", false) else "ready"
		elif answer["error"] == "finished":
			info = { "day": answer["day"], "seed": answer["seed"] }
			phase = "finished"
		else:
			info = {}
			phase = "offline"
	_draw_left()
	_load_ranking()


func _load_ranking() -> void:
	var answer:= await Net.daily_ranking(yesterday)
	if is_inside_tree():
		_draw_ranking(answer)


func _clear(box: Control) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()


func _draw_left() -> void:
	_clear(left_box)
	rank_box.visible = phase != "offline"
	if phase in ["loading", "offline"]:
		var word:= UI2.label(L.t("daily.loading" if phase == "loading" else "daily.offline"), 20, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER)
		word.name = "DailyState"
		if phase == "loading":
			UI2.add(left_box, word, 0, 240, 600, 40)
			return
		# つながらないとき：板の真ん中に一言と、もう一度試すボタンだけ
		UI2.add(left_box, word, 0, 200, 1100, 40)
		var again:= UI2.button(L.t("daily.retry"), "gold", 20)
		again.name = "DailyRetry"
		again.pressed.connect(func():
			Sfx.play("tab")
			phase = "loading"
			_load())
		UI2.add(left_box, again, 430, 262, 240, 52)
		return
	var day_seed:= int(info["seed"])
	var origin_id: String = String(info.get("origin", Daily.origin_of(day_seed)))
	var rules: Array = Daily.live_rules(info.get("rules", Daily.rules_of(day_seed)))
	var parts:= String(info["day"]).split("-")
	var date_text: String = L.t("daily.date", { "m": int(parts[1]), "d": int(parts[2]) }) if parts.size() == 3 else ""
	var date:= UI2.label(date_text, 26, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	date.name = "DailyDate"
	UI2.add(left_box, date, 0, 0, 200, 40)
	UI2.add(left_box, UI2.label(Origins.origin_name(origin_id), 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), 200, 2, 400, 36)
	var party:= _preview(day_seed, origin_id, rules)
	for i in party.size():
		var merc: Merc = party[i]
		var x:= i * 118.0
		UI2.add(left_box, UI2.merc_face(merc, 78), x + 16, 50, 78, 78)
		var job:= UI2.label("%s ★%d" % [merc.job_name, merc.tier], 14, UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		UI.fit_text(job, 14, 10)
		UI2.add(left_box, job, x, 130, 110, 24)
	for i in rules.size():
		var y:= 172.0 + i * 104.0
		var card:= UI2.panel(Color(0.12, 0.08, 0.05, 0.9), Color(UI2.GOLD, 0.55), 1, 6)
		card.name = "DailyRule_" + String(rules[i])
		UI2.add(left_box, card, 0, y, 600, 94)
		UI2.add(card, UI2.label(Daily.rule_name(rules[i]), 20, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true), 18, 8, 560, 30)
		var text:= UI2.wrap_label(Daily.rule_text(rules[i]), 16, UI2.CREAM, 564)
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		UI2.add(card, text, 18, 40, 564, 50)
	if phase == "finished":
		return
	var go:= UI2.button(L.t("daily.resume" if phase == "resume" else "daily.depart"), "red", 22)
	go.name = "DailyGo"
	go.pressed.connect(_go.bind(go))
	UI2.add(left_box, go, 120, 506, 360, 58)


# 最初の団の顔ぶれ（出発したときと同じシードから作って見せる）
func _preview(day_seed: int, origin_id: String, rules: Array) -> Array:
	seed(day_seed)
	var party: Array = Daily.motley_party() if "motley" in rules else Origins.make_party(origin_id)
	randomize()
	return party


func _go(button: Button) -> void:
	button.disabled = true
	Sfx.play("choice")
	if phase == "resume":
		if not Daily.resume(get_tree()):
			button.disabled = false
		return
	Daily.begin(info)
	SceneSwap.go(get_tree(), UI.CAMP_SCENE)


func _draw_ranking(answer: Dictionary) -> void:
	_clear(rank_box)
	for i in 2:
		var on: bool = (i == 1) == yesterday
		var tab:= UI2.button(L.t(["daily.today", "daily.yesterday"][i]), "ghost", 16)
		tab.name = ["RankToday", "RankYesterday"][i]
		tab.modulate = Color.WHITE if on else Color(1, 1, 1, 0.5)
		tab.pressed.connect(func():
			yesterday = i == 1
			Sfx.play("tab")
			_draw_ranking({})
			_load_ranking())
		UI2.add(rank_box, tab, i * 120, 0, 112, 36)
	var me: Dictionary = answer.get("me", {})
	if not answer.is_empty() and me.get("counted", false):
		var mine:= UI2.label(L.t("daily.my_rank", { "n": int(me["rank"]), "all": int(answer["total"]) }) + ("　" + Daily.clock_text(int(me["play_seconds"])) if me.get("play_seconds") != null else ""), 17, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT, true)
		mine.name = "MyRank"
		UI2.add(rank_box, mine, 236, 2, 234, 34)
	elif not yesterday and phase == "finished":
		# まだ順位に出ていない（送信中など）：自分の決算だけ見せる
		var score:= int(Daily.state().get("score", int(me.get("score", 0))))
		var mine:= UI2.label(L.t("daily.my_score", { "n": score }), 18, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT, true)
		mine.name = "MyScore"
		UI2.add(rank_box, mine, 240, 2, 230, 34)
	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UI2.add(rank_box, scroll, 0, 48, 470, 520)
	var list:= VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	var rows: Array = answer.get("rows", [])
	if rows.is_empty():
		var none:= UI2.label(L.t("ui2.bet.res_none") if not answer.is_empty() else "…", 20, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER)
		none.custom_minimum_size = Vector2(456, 80)
		list.add_child(none)
		return
	for row: Dictionary in rows:
		var line:= Control.new()
		line.custom_minimum_size = Vector2(456, 40)
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		list.add_child(line)
		UI2.add(line, UI2.panel(Color(0.12, 0.08, 0.05, 0.85), Color(UI2.GOLD, 0.2), 1, 4), 0, 0, 456, 40)
		UI2.add(line, UI2.label(str(int(row.get("rank", 0))), 18, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT, true), 4, 2, 46, 36)
		var crest:= Net.crest_of_text(String(row.get("crest", "")))
		if not crest.is_empty():
			Crest.make(line, crest, 76, 20, 15)
		var owner_name:= UI2.label(String(row.get("owner", "")), 17, UI2.CREAM)
		owner_name.clip_text = true
		UI2.add(line, owner_name, 104, 2, 196, 36)
		if row.get("play_seconds") != null:
			UI2.add(line, UI2.label(Daily.clock_text(int(row["play_seconds"])), 16, UI2.CREAM_DIM, HORIZONTAL_ALIGNMENT_RIGHT), 384, 2, 60, 36)
		UI2.add(line, UI2.label(str(int(row.get("score", 0))), 18, UI2.CREAM, HORIZONTAL_ALIGNMENT_RIGHT, true), 290, 2, 90, 36)
