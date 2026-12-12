class_name AdminHub
extends Control

# 管理者モードの新要素の画面（試作）。タイトルの「酒場と砦」「戦役」「賭け試合」「テスト用」から開く。
# 通常モードでは開けない（開いてもタイトルに戻る）。

const SCENE:= "res://scripts/admin/admin_hub.tscn"

static var start_tab:= "facilities"

const TABS:= [["facilities", "酒場と砦"], ["gacha", "酒場の斡旋"], ["campaign", "戦役"], ["bet", "賭け試合"], ["test", "テスト用"]]

const RED:= Color(1.0, 0.45, 0.4)

const GOLD:= Color(1.0, 0.85, 0.4)

var hover_sound: AudioStreamPlayer

var tab:= ""

var header_label: Label

var body: VBoxContainer

var scroll: ScrollContainer


var pick_band:= -1

var pick_retreat:= 30

var pick_helper:= -1

var pick_food:= ""

var pick_relics: Array = []

var last_result: Dictionary = {}


func _ready() -> void:
	if not AdminMode.on:
		SceneSwap.go(get_tree(), UI.TITLE_SCENE)
		return
	Records._ensure_loaded()
	AdminMeta.ensure()
	theme = UI.make_theme()
	add_child(UI.make_background(Scenery.for_screen("title")))
	var tint:= ColorRect.new()
	tint.color = Color(0.3, 0.0, 0.03, 0.55)
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)

	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	add_child(margin)
	UI.guard_screen(margin)
	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	root.add_child(top)
	var back:= UI.make_button("タイトルへ", hover_sound)
	back.pressed.connect(func(): SceneSwap.go(get_tree(), UI.TITLE_SCENE))
	top.add_child(back)
	var mark:= UI.make_label("管理者モード（試作）", 20)
	mark.add_theme_color_override("font_color", RED)
	top.add_child(mark)
	header_label = UI.make_label("", 16)
	header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header_label.add_theme_color_override("font_color", GOLD)
	top.add_child(header_label)

	var tabs:= HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 6)
	root.add_child(tabs)
	for entry in TABS:
		var button:= UI.make_button(entry[1], hover_sound)
		button.name = "Tab_" + entry[0]
		button.pressed.connect(func(): show_tab(entry[0]))
		tabs.add_child(button)

	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	scroll.add_child(body)
	show_tab(start_tab)


func show_tab(id: String) -> void:
	if tab != id:
		last_result = {}
	tab = id
	start_tab = id
	header_label.text = "名声 %d　砦の金庫 %d金" % [Records.fame(), AdminMeta.vault()]
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	match id:
		"facilities": _show_facilities()
		"gacha": _show_gacha()
		"campaign": _show_campaign()
		"bet": _show_bet()
		"test": _show_test()
	scroll.scroll_vertical = 0


# ---- 部品 ----

func _text(text: String, size: int = 15, color: Color = Color(0.92, 0.9, 0.86)) -> Label:
	var label:= UI.make_label(text, size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_color_override("font_color", color)
	body.add_child(label)
	return label


func _head(text: String) -> void:
	_text(text, 19, GOLD)


func _button(text: String, on_pressed: Callable, parent: Control = null, enabled: bool = true) -> Button:
	var button:= UI.make_button(text, hover_sound)
	button.disabled = not enabled
	button.pressed.connect(on_pressed)
	(parent if parent != null else body).add_child(button)
	return button


func _row() -> HFlowContainer:
	var row:= HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 4)
	body.add_child(row)
	return row


func _show_log(lines: Array, limit: int = 40) -> void:
	if lines.is_empty():
		return
	var shown: Array = lines.slice(maxi(lines.size() - limit, 0))
	_text("\n".join(shown), 13, Color(0.75, 0.78, 0.85))


func _band_line(band: Dictionary) -> String:
	var names: Array = []
	for packed in band["members"]:
		names.append(str(packed.get("display_name", packed.get("name", "?"))))
	return "%s　%s　出撃 %d/%d　残り %d人" % [band["name"], AdminPlay.band_stars(band), int(band["sorties"]), AdminConfig.SORTIES_PER_BAND, band["members"].size()]


# ---- 酒場と砦 ----

func _show_facilities() -> void:
	for group in [["tavern", "酒場（遠征の選択肢が増える。強さは上げない）"], ["fort", "傭兵団の砦（戦役でだけ効く）"]]:
		_head(group[1])
		for id in AdminConfig.FACILITIES:
			var info: Dictionary = AdminConfig.FACILITIES[id]
			if info["group"] != group[0]:
				continue
			var row:= _row()
			var reason:= AdminMeta.can_build(id)
			var label:= "%s　開放: 名声 %d　建設: %d金" % [info["name"], int(info["fame"]), int(info["cost"])]
			if AdminMeta.built(id):
				label = "%s（建設済み）" % info["name"]
			_button(label if reason == "" or AdminMeta.built(id) else "%s　— %s" % [label, reason], func():
				AdminMeta.build(id)
				show_tab(tab), row, reason == "")
			var note:= UI.make_label(info["text"], 13)
			note.add_theme_color_override("font_color", Color(0.75, 0.78, 0.85))
			row.add_child(note)


# ---- 斡旋 ----

func _show_gacha() -> void:
	_head("酒場の斡旋（戦役でだけ使える、使い切りの助っ人・装備・設備）")
	var rates: Array = []
	for rarity in AdminConfig.RARITIES:
		rates.append("%s %d" % [rarity["name"], int(rarity["weight"])])
	_text("出やすさ: " + "、".join(rates))
	_button("斡旋を頼む（%d金）" % AdminConfig.GACHA_COST, func():
		last_result = { "gacha": AdminPlay.gacha_roll() }
		show_tab(tab), null, AdminMeta.vault() >= AdminConfig.GACHA_COST)
	if last_result.has("gacha") and not last_result["gacha"].is_empty():
		var item: Dictionary = last_result["gacha"]
		_text("【%s】%s が来た！（砦の倉庫に入れた）" % [AdminMeta.rarity_name(item["rarity"]), item["name"]], 18, RED)
	_head("砦の倉庫")
	if AdminMeta.storage().is_empty():
		_text("まだ何もない。")
	for item_id in AdminMeta.storage():
		var item:= AdminMeta.item_info(item_id)
		_text("・【%s】%s　%s" % [AdminMeta.rarity_name(item.get("rarity", "")), item.get("name", item_id), _item_text(item)])


func _item_text(item: Dictionary) -> String:
	match item.get("kind", ""):
		"unit": return "助っ人（HP %d・攻撃 %d）%s" % [int(item["hp"]), int(item["atk"]), "　" + str(item["text"]) if item.has("text") else ""]
		"gear": return "装備（団の最大HP +%d%%）" % int(item["hp_percent"])
		"device": return "設備（戦いの始めに敵全員に %d）" % int(item["damage"])
	return ""


func _carry_text(rules: Dictionary) -> String:
	var names:= { "poison": "毒", "weak": "弱体", "vuln": "脆弱", "bleed": "出血", "burn": "火傷" }
	var words:= { "keep": "残る", "half": "半分", "clear": "消える" }
	var parts: Array = []
	for key in names:
		parts.append("%s:%s" % [names[key], words.get(rules.get(key, "clear"), "?")])
	return " ".join(parts)


# ---- 戦役 ----

func _show_campaign() -> void:
	if not AdminMeta.campaign_open():
		_head("戦役（まだ開いていない）")
		_text("遠征（地図3まで）をクリアすると開く。テスト用のタブで、クリアした団を作ることもできる。")
		return
	if not AdminMeta.data.get("campaign_seen", false):
		AdminMeta.data["campaign_seen"] = true
		AdminMeta.save()
	_text("「%s」" % AdminConfig.CAMPAIGN_INTRO, 18, RED)

	if not last_result.is_empty() and last_result.has("outcome"):
		_head("前の戦いの結果: %s（%dターン）" % [{ "win": "勝利", "lose": "全滅", "retreat": "撤退", "timeout": "撤退" }.get(last_result["outcome"], "?"), int(last_result["turns"])])
		if last_result["helper"] != "":
			_text("助っ人枠: " + last_result["helper"])
		if not last_result["fallen"].is_empty():
			_text("倒れた傭兵: " + "、".join(last_result["fallen"]), 15, RED)
		if last_result.get("food", "") != "":
			_text("料理: " + last_result["food"])
		if last_result["reward"] != "":
			_text("報酬: " + last_result["reward"], 15, GOLD)
		if last_result.get("broken", "") != "":
			_text("防衛に失敗し、砦の「%s」が壊れた（建て直すまで効かない）" % last_result["broken"], 15, RED)
		_show_log(last_result["log"])

	_head("出撃する団")
	var row:= _row()
	for band in AdminMeta.bands():
		var usable: bool = int(band["sorties"]) < AdminConfig.SORTIES_PER_BAND and not band["members"].is_empty()
		var button:= _button(("▶ " if pick_band == int(band["id"]) else "") + _band_line(band), func():
			pick_band = int(band["id"])
			show_tab(tab), row, usable)
		button.custom_minimum_size.x = 600
	_head("撤退の目安（団の残りHP）")
	row = _row()
	for percent in AdminConfig.RETREAT_CHOICES:
		_button(("▶ " if pick_retreat == percent else "") + ("撤退しない" if percent == 0 else "%d%%未満で撤退" % percent), func():
			pick_retreat = percent
			show_tab(tab), row)
	_head("助っ人枠（倉庫から 1つ・使い切り）")
	row = _row()
	_button(("▶ " if pick_helper < 0 else "") + "使わない", func():
		pick_helper = -1
		show_tab(tab), row)
	for i in AdminMeta.storage().size():
		var item:= AdminMeta.item_info(AdminMeta.storage()[i])
		_button(("▶ " if pick_helper == i else "") + str(item.get("name", "?")), func():
			pick_helper = i
			show_tab(tab), row)

	if AdminMeta.built("kitchen"):
		_head("厨房の料理（その 1戦だけ）")
		row = _row()
		_button(("▶ " if pick_food == "" else "") + "食べない", func():
			pick_food = ""
			show_tab(tab), row)
		for food in AdminConfig.FOODS:
			_button(("▶ " if pick_food == food["id"] else "") + "%s（%s）" % [food["name"], food["text"]], func():
				pick_food = food["id"]
				show_tab(tab), row)

	_head("戦いの一覧（好きな戦いから始められる）")
	for battle in AdminConfig.CAMPAIGN_BATTLES:
		var state:= AdminPlay.campaign_state(battle["id"])
		var enemies: Array = []
		for enemy in AdminPlay.enemy_now(battle["id"]):
			var status:= ""
			if not enemy["status"].is_empty():
				status = " " + str(enemy["status"])
			enemies.append("%s 残りHP %d/%d%s" % [enemy["name"], maxi(int(enemy["hp"]), 0), int(enemy["max"]), status])
		_text("■ %s%s%s　— %s" % [battle["name"], "【防衛戦】" if battle.get("defense", false) else "", "（勝利済み）" if state["cleared"] else "", battle["cond"]], 16)
		if battle.has("lord_troops"):
			_text("　先に戦う: " + "、".join(battle["lord_troops"].map(func(t): return t["name"])), 13)
		_text("　敵: " + "、".join(enemies), 13)
		for enemy in AdminPlay.enemy_now(battle["id"]):
			_text("　　%s のデバフの引き継ぎ: %s" % [enemy["name"], _carry_text(enemy["carry"])], 12, Color(0.7, 0.74, 0.8))
		_button("　この戦いに出撃する", func():
			last_result = AdminPlay.run_campaign(battle["id"], pick_band, pick_retreat, pick_helper, pick_food)
			pick_helper = -1
			show_tab(tab), null, pick_band >= 0 and not state["cleared"])


# ---- 賭け試合 ----

func _show_bet() -> void:
	var state:= AdminPlay.bet()
	if not last_result.is_empty() and last_result.has("won"):
		_head("前の試合: %s%s" % ["勝ち" if last_result["won"] else "負け", "（+%d金）" % int(last_result["pay"]) if last_result["won"] else ""])
	if not AdminPlay.bet_active():
		_head("賭け試合（参加費 %d金・%d勝か %d敗で終わり）" % [AdminConfig.BET_FEE, AdminConfig.BET_MAX_WINS, AdminConfig.BET_MAX_LOSSES])
		_text("道具袋は使わない。レリックは始める前に %dつまで選び、12戦の間は変えられない。対戦中は両者の HP が %.0f倍。" % [AdminConfig.BET_RELIC_LIMIT, AdminConfig.BET_HP_MULT])
		_head("出る団")
		var row:= _row()
		for band in AdminMeta.bands():
			var button:= _button(("▶ " if pick_band == int(band["id"]) else "") + _band_line(band), func():
				pick_band = int(band["id"])
				show_tab(tab), row, not band["members"].is_empty())
			button.custom_minimum_size.x = 600
		_head("レリック（%d/%d）" % [pick_relics.size(), AdminConfig.BET_RELIC_LIMIT])
		row = _row()
		for relic in AdminConfig.BET_RELICS:
			var chosen: bool = relic["id"] in pick_relics
			_button(("▶ " if chosen else "") + "%s（%s）" % [relic["name"], relic["text"]], func():
				if chosen:
					pick_relics.erase(relic["id"])
				elif pick_relics.size() < AdminConfig.BET_RELIC_LIMIT:
					pick_relics.append(relic["id"])
				show_tab(tab), row)
		_button("参加する（%d金）" % AdminConfig.BET_FEE, func():
			AdminPlay.bet_start(pick_band, pick_relics)
			last_result = {}
			show_tab(tab), null, pick_band >= 0 and AdminMeta.vault() >= AdminConfig.BET_FEE)
		_show_ranking()
		if not state.get("last_log", []).is_empty():
			_head("最後の試合の記録")
			_show_log(state["last_log"])
		return

	var band:= AdminMeta.band(int(state["band"]))
	_head("%s　%d勝 %d敗　稼ぎ %d金" % [band.get("name", "?"), int(state["wins"]), int(state["losses"]), int(state["earn"])])
	_text("レリック: " + "、".join(state["relics"].map(func(id): return AdminPlay.relic_info(id).get("name", id))))
	_text("強化: " + ("、".join(state["upgrades"].map(func(id): return AdminPlay.upgrade_info(id).get("name", id))) if not state["upgrades"].is_empty() else "なし") + ("（行動の順番: 逆）" if state.get("reverse", false) else ""))
	if not state["pending"].is_empty():
		_head("勝った！強化か変化を 1つ選ぶ")
		for id in state["pending"]:
			_button(AdminPlay.upgrade_info(id)["name"], func():
				AdminPlay.bet_pick_upgrade(id)
				show_tab(tab))
	else:
		_head("%d勝目をかけた試合の相手を選ぶ%s" % [int(state["wins"]) + 1, "（ふつう以上の相手だけ）" if AdminPlay.gate_match() else ""])
		for ghost in AdminPlay.bet_choices():
			var strength:= AdminGhosts.strength_info(ghost["strength"])
			var policy: Dictionary = AdminConfig.AI_POLICIES.get(str(ghost.get("policy", "balanced")), {})
			_button("%s【%s】難度%d　%d人　方針: %s　勝てば約%d金" % [ghost["name"], "格上・ランキング上位" if ghost.get("ranked", false) else strength["name"],
				int(ghost["difficulty"]), ghost["members"].size(), policy.get("name", "?"), AdminPlay.ghost_pay(ghost)], func():
				last_result = AdminPlay.bet_fight(ghost)
				show_tab(tab))
	if not state.get("last_log", []).is_empty():
		_head("最後の試合の記録")
		_show_log(state["last_log"])


func _show_ranking() -> void:
	_head("ランキング（12戦の 1回分の最高の稼ぎ）")
	var rank:= 1
	for entry in AdminPlay.ranking().slice(0, 10):
		var title:= AdminPlay.rank_title(rank)
		_text("%d位%s　%s　%d金%s" % [rank, "【%s】" % title if title != "" else "", entry.get("name", "?"), int(entry.get("earn", 0)), "（仮想の団）" if entry.get("ghost", false) else "（%d勝%d敗）" % [int(entry.get("wins", 0)), int(entry.get("losses", 0))]])
		rank += 1


# ---- テスト用 ----

func _show_test() -> void:
	_head("テスト用（管理者モードだけ）")
	_text("遠征のクリアには時間がかかるので、試すための近道。")
	_button("砦の金庫 +1000金", func():
		AdminMeta.earn(1000)
		show_tab(tab))
	_button("名声 +100", func():
		Records.add_fame([["テスト", 100]])
		Records.save_records()
		show_tab(tab))
	for level in [0, 10, 20]:
		_button("遠征をクリアした団を作る（難易度 %d）" % level, func():
			var party:= Origins.make_party(Origins.DEFAULT)
			AdminMeta.record_band(party, level, Origins.DEFAULT, 0)
			show_tab(tab))
	_button("管理者モードのデータを消す（通常のセーブには触らない）", func():
		AdminMeta.data = AdminMeta.fresh()
		AdminMeta.save()
		show_tab(tab))
	_head("クリアした団")
	for band in AdminMeta.bands():
		_text(_band_line(band))
		if not band["lost"].is_empty():
			_text("　去った傭兵: " + "、".join(band["lost"].map(func(l): return "%s（%s）" % [l["name"], l["fate"]])), 13)
