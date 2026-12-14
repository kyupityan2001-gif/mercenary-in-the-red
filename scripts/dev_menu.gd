class_name DevMenu
extends Control
const Battle:= preload("res://scripts/battle.gd")
# 開発者メニュー（管理者モード＝開発者モードのときだけ）。
# 不具合を探す・試すための道具をひとつの画面にまとめる。開くのは野営・地図・タイトルの「開発」から。
# - 出来事: 一覧から選んで起こす（下見／本番）。条件・層・出会った回数も見える。
# - 傭兵: 体力・戦功・昇格・札・傷をいじる。札の上限まで埋める（上限の不具合を試す）。
# - 遠征: 金・補給品・装備・部品を足す。災厄を変える・頭目の前へ飛ぶ（野営）。地図の自由移動（地図）。
# - 画面: 領主の支度・戦利品の天幕（野営）、試作の酒場・賭け試合・出自（タイトル）。
# - 点検: セーブ・引き継ぎコードの往復・翻訳の抜け・全カード・全出来事の文を確かめる。
# 管理者モードのあいだはセーブの置き場所が別なので、ここで何をしても通常の記録には触らない。

const TABS:= ["events", "mercs", "run", "screens", "check"]
const GOLD_STEP:= 1000
const MERIT_STEP:= 50
const LAYER_FILTERS:= [0, 1, 2, 3]
const ROW_FONT:= 15
const OK_COLOR:= Color(0.55, 0.9, 0.55)
const WARN_COLOR:= Color(1.0, 0.6, 0.5)
const SUB_COLOR:= Color(0.75, 0.78, 0.86)

var host: Node
var tab:= "events"
var content: VBoxContainer
var scroll: ScrollContainer
var status: Label
var tab_buttons:= {}
# 出来事の一覧の絞り込み
var event_word:= ""
var event_layer:= 0
var event_real:= false
var event_armed:= ""


# いま開いている画面（host）の上に開く。開発者モードでなければ何もしない。
static func open(p_host: Node) -> DevMenu:
	if not Dev.active():
		return null
	var old:= p_host.get_node_or_null("DevMenuLayer")
	if old != null:
		old.queue_free()
	var layer:= CanvasLayer.new()
	layer.name = "DevMenuLayer"
	layer.layer = 120
	p_host.add_child(layer)
	var menu:= DevMenu.new()
	menu.name = "DevMenu"
	menu.host = p_host
	layer.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu._build()
	return menu


# 「開発」ボタン（開発者モードのときだけ出す）。押すと開発者メニューを開く。
static func make_button(p_host: Node) -> Button:
	var button:= _plain_button(L.t("devmenu.open"))
	button.name = "DevMenuButton"
	button.add_theme_color_override("font_color", Dev.MARK_COLOR)
	button.pressed.connect(func(): DevMenu.open(p_host))
	return button


static func _plain_button(text: String) -> Button:
	var button:= Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 48)
	button.add_theme_font_size_override("font_size", UI.fs(ROW_FONT))
	button.focus_mode = Control.FOCUS_NONE
	return button


# 遠征の道具は野営と地図でだけ使う（タイトルでは前の遠征の団がメモリに残っていることがあるため）
func in_run() -> bool:
	return (at_camp() or at_map()) and not Battle.party.is_empty()


func at_camp() -> bool:
	return host != null and host.scene_file_path == UI.CAMP_SCENE


func at_map() -> bool:
	return host != null and host.scene_file_path == UI.MAP_SCENE


func at_title() -> bool:
	return host != null and host.scene_file_path == UI.TITLE_SCENE


func _build() -> void:
	theme = UI.make_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP
	var back:= ColorRect.new()
	back.color = Color(0.06, 0.07, 0.09, 1.0)
	add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin:= MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	margin.add_child(box)

	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	box.add_child(head)
	var title:= UI.make_label(L.t("devmenu.title"), 20)
	title.add_theme_color_override("font_color", Dev.MARK_COLOR)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_child(title)
	for id in TABS:
		var tab_button:= _plain_button(L.t("devmenu.tab." + id))
		tab_button.name = "Tab_" + id
		tab_button.toggle_mode = true
		tab_button.pressed.connect(_show_tab.bind(id))
		head.add_child(tab_button)
		tab_buttons[id] = tab_button
	var close:= _plain_button(L.t("devmenu.close"))
	close.name = "Close"
	close.pressed.connect(close_menu)
	head.add_child(close)

	status = UI.make_label("", 14)
	status.name = "Status"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_color_override("font_color", OK_COLOR)
	box.add_child(status)

	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 4)
	scroll.add_child(content)
	_show_tab("events" if in_run() else "check")


func close_menu() -> void:
	var layer:= get_parent()
	if layer is CanvasLayer:
		layer.queue_free()
	else:
		queue_free()


func say(text: String, ok:= true) -> void:
	status.text = text
	status.add_theme_color_override("font_color", OK_COLOR if ok else WARN_COLOR)


func _show_tab(id: String) -> void:
	tab = id
	event_armed = ""
	for key in tab_buttons:
		tab_buttons[key].set_pressed_no_signal(key == id)
	for child in content.get_children():
		child.queue_free()
	match id:
		"events":
			_fill_events()
		"mercs":
			_fill_mercs()
		"run":
			_fill_run()
		"screens":
			_fill_screens()
		"check":
			_fill_check()
	scroll.scroll_vertical = 0


func _redo() -> void:
	var keep:= scroll.scroll_vertical
	_show_tab(tab)
	await get_tree().process_frame
	scroll.scroll_vertical = keep


func _row() -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	content.add_child(row)
	return row


func _text(parent: Node, text: String, color:= Color(1, 1, 1), expand:= false) -> Label:
	var label:= UI.make_label(text, ROW_FONT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	if expand:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	return label


func _head(text: String) -> void:
	var label:= _text(content, text, Dev.MARK_COLOR)
	label.add_theme_font_size_override("font_size", UI.fs(16))


func _note(text: String) -> void:
	_text(content, text, SUB_COLOR)


func _act(parent: Node, text: String, action: Callable) -> Button:
	var button:= _plain_button(text)
	button.pressed.connect(action)
	parent.add_child(button)
	return button


# ---------------------------------------------------------------- 出来事

func _fill_events() -> void:
	if not in_run():
		_note(L.t("devmenu.need_run"))
		return
	_note(L.t("devmenu.events.about"))
	var tools:= _row()
	var filter:= LineEdit.new()
	filter.name = "EventFilter"
	filter.placeholder_text = L.t("dev.picker.filter")
	filter.text = event_word
	filter.custom_minimum_size = Vector2(260, 44)
	filter.text_submitted.connect(func(word: String):
		event_word = word
		_redo())
	tools.add_child(filter)
	_act(tools, L.t("devmenu.events.search"), func():
		event_word = filter.text
		_redo())
	for layer in LAYER_FILTERS:
		var layer_button:= _act(tools, L.t("devmenu.events.all") if layer == 0 else L.t("devmenu.events.layer", { "n": layer }), func():
			event_layer = layer
			_redo())
		layer_button.toggle_mode = true
		layer_button.set_pressed_no_signal(event_layer == layer)
	var real_box:= CheckButton.new()
	real_box.name = "RealEvent"
	real_box.text = L.t("devmenu.events.real")
	real_box.button_pressed = event_real
	real_box.add_theme_font_size_override("font_size", UI.fs(ROW_FONT))
	real_box.toggled.connect(func(on: bool): event_real = on)
	tools.add_child(real_box)

	var shown:= 0
	var word:= event_word.strip_edges().to_lower()
	for id in Events.EVENTS:
		var event: Dictionary = Events.EVENTS[id]
		var layer: int = int(event.get("layer", 0))
		if event_layer != 0 and layer != event_layer:
			continue
		var event_name:= Events.event_name(id)
		if word != "" and not (event_name.to_lower().contains(word) or String(id).to_lower().contains(word)):
			continue
		shown += 1
		var met:= Events._condition_met(id, Battle.party)
		var row:= _row()
		row.name = "Event_" + id
		var marks: PackedStringArray = []
		marks.append(L.t("devmenu.events.layer", { "n": layer }) if layer > 0 else L.t("devmenu.events.no_layer"))
		if event.has("chain"):
			marks.append(L.t("devmenu.events.chain", { "chain": event["chain"], "step": event.get("step", 1) }))
		if event.get("once", false):
			marks.append(L.t("devmenu.events.once"))
		if id in Run.seen_events:
			marks.append(L.t("devmenu.events.seen"))
		_text(row, "%s　(%s)\n%s" % [event_name, id, " / ".join(marks)], Color(1, 1, 1), true)
		var mark:= _text(row, L.t("devmenu.events.met") if met else L.t("devmenu.events.unmet"), OK_COLOR if met else WARN_COLOR)
		mark.autowrap_mode = TextServer.AUTOWRAP_OFF
		mark.custom_minimum_size.x = 130
		var fire:= _act(row, L.t("devmenu.events.fire") if met else L.t("devmenu.events.fire_anyway"), fire_event.bind(id))
		fire.custom_minimum_size.x = 170
	if shown == 0:
		_note(L.t("devmenu.events.none"))


# 出来事を起こす。条件を満たしていないものは、2回押したときだけ起こす（作れずに止まることがあるため）。
func fire_event(id: String) -> void:
	if not Events.EVENTS.has(id):
		return
	if not Events._condition_met(id, Battle.party) and event_armed != id:
		event_armed = id
		say(L.t("devmenu.events.unmet_warn", { "name": Events.event_name(id) }), false)
		return
	event_armed = ""
	var context:= Events.make(id, Battle.party, Battle.stage)
	if context.is_empty():
		say(L.t("devmenu.events.failed", { "name": Events.event_name(id) }), false)
		return
	Run.pending_event = context
	Run.preview_event = not event_real
	if event_real:
		# 本番: 地図で出来事に着いたときと同じ。記録に残り、途中セーブも書く。戦いのある出来事は戦闘へ進む
		Run.camp_state = {}
		Run.place = "event"
		SaveGame.save("departed")
	SceneSwap.go(get_tree(), UI.EVENT_SCENE)


# ---------------------------------------------------------------- 傭兵

func _fill_mercs() -> void:
	if not in_run():
		_note(L.t("devmenu.need_run"))
		return
	_note(L.t("devmenu.mercs.about"))
	for merc in Battle.party:
		var m: Merc = merc
		var row:= _row()
		row.name = "Merc_" + m.display_name
		_text(row, L.t("devmenu.mercs.line", { "name": m.called(), "tier": "★".repeat(m.tier), "hp": m.hp, "max": m.max_hp,
			"merit": m.merit, "cards": m.card_count(), "limit": Merc.CARD_LIMIT, "wounds": m.wounds }), Color(1, 1, 1), true)
		var buttons:= _row()
		_act(buttons, L.t("devmenu.mercs.heal"), func():
			m.hp = m.max_hp
			_changed(L.t("devmenu.mercs.healed", { "name": m.called() })))
		_act(buttons, L.t("devmenu.mercs.hp1"), func():
			m.hp = 1
			_changed(L.t("devmenu.mercs.set_hp1", { "name": m.called() })))
		_act(buttons, L.t("devmenu.mercs.merit", { "n": MERIT_STEP }), func():
			m.merit += MERIT_STEP
			_changed(L.t("devmenu.mercs.merit_done", { "name": m.called(), "n": m.merit })))
		_act(buttons, L.t("devmenu.mercs.promote"), func():
			m.free_promotions += 1
			_changed(L.t("devmenu.mercs.promote_done", { "name": m.called() })))
		_act(buttons, L.t("devmenu.mercs.card"), func():
			Dev.picker(self, L.t("dev.camp.card_for", { "name": m.called() }), Dev.card_items(), func(card_id: String):
				Lessons.teach(m, card_id)
				_changed(L.t("devmenu.mercs.card_done", { "name": m.called(), "n": m.card_count() }))))
		_act(buttons, L.t("devmenu.mercs.fill", { "n": Merc.CARD_LIMIT }), func():
			var added:= fill_cards(m)
			_changed(L.t("devmenu.mercs.fill_done", { "name": m.called(), "added": added, "n": m.card_count() })))
		_act(buttons, L.t("devmenu.mercs.cure"), func():
			m.wounds = 0
			m.nightmares = 0
			m.afflictions = []
			_changed(L.t("devmenu.mercs.cured", { "name": m.called() })))


# 札を上限まで埋める（上限ちょうどの状態で、形見の紐や写本などを試すため）。足した枚数を返す。
static func fill_cards(merc: Merc) -> int:
	var added:= 0
	var basic:= merc.cards.keys()
	if basic.is_empty():
		return 0
	while merc.card_count() < Merc.CARD_LIMIT and added < Merc.CARD_LIMIT:
		var path: String = basic[added % basic.size()]
		var card:= load(path) as CardData
		if card == null:
			break
		merc.learned.append(path.get_file().get_basename())
		merc.refresh_cards()
		added += 1
	return added


func _changed(text: String) -> void:
	say(text)
	if host != null and host.has_method("_refresh"):
		host.call("_refresh")
	_redo()


# ---------------------------------------------------------------- 遠征

func _fill_run() -> void:
	if not in_run():
		_note(L.t("devmenu.need_run"))
		return
	_text(content, L.t("devmenu.run.state", { "gold": Run.gold, "act": Run.act + 1, "stage": Battle.stage, "place": Run.place,
		"calamity": Calamities.calamity_name(Run.calamity) }))
	_head(L.t("devmenu.run.items"))
	var row:= _row()
	_act(row, L.t("devmenu.run.gold", { "n": GOLD_STEP }), func():
		Run.gold += GOLD_STEP
		_changed(L.t("devmenu.run.gold_done", { "n": Run.gold })))
	_act(row, L.t("devmenu.run.gold0"), func():
		Run.gold = 0
		_changed(L.t("devmenu.run.gold_done", { "n": Run.gold })))
	_act(row, L.t("dev.camp.supply"), func():
		Dev.picker(self, L.t("dev.camp.supply"), Dev.supply_items(), func(id: String):
			Supplies.gain(id)
			_changed(L.t("dev.picker.added", { "name": Supplies.supply_name(id) }))))
	_act(row, L.t("dev.camp.gear"), func():
		Dev.picker(self, L.t("dev.camp.gear"), Dev.gear_items(), func(id: String):
			Run.stash.append(id)
			_changed(L.t("dev.picker.added", { "name": Equipment.item_name(id) }))))
	_act(row, L.t("devmenu.run.fitting"), func():
		Dev.picker(self, L.t("devmenu.run.fitting"), fitting_items(), func(id: String):
			Run.fittings.append(id)
			_changed(L.t("dev.picker.added", { "name": Fittings.fitting_name(id) }))))

	if at_camp() and not Endless.active():
		_head(L.t("devmenu.run.jump"))
		var jumps:= _row()
		_act(jumps, L.t("dev.camp.calamity"), func(): _camp_call("_dev_next_calamity", []))
		_act(jumps, L.t("dev.camp.van"), func(): _camp_call("_dev_go_to_boss", ["van"]))
		_act(jumps, L.t("dev.camp.mid"), func(): _camp_call("_dev_go_to_boss", ["mid"]))
		_act(jumps, L.t("dev.camp.final"), func(): _camp_call("_dev_go_to_boss", ["final"]))
		_act(jumps, L.t("dev.camp.true"), func(): _camp_call("_dev_go_to_true", []))
	if at_map():
		_head(L.t("devmenu.run.map"))
		var free:= CheckButton.new()
		free.name = "MapFree"
		free.text = L.t("map_screen.dev_jump")
		free.button_pressed = bool(host.get("dev_free"))
		free.add_theme_font_size_override("font_size", UI.fs(ROW_FONT))
		free.toggled.connect(func(on: bool):
			host.set("dev_free", on)
			if host.has_method("_refresh"):
				host.call("_refresh")
			say(L.t("devmenu.run.map_free_on") if on else L.t("devmenu.run.map_free_off")))
		content.add_child(free)
	_head(L.t("devmenu.run.save_head"))
	var saves:= _row()
	_act(saves, L.t("devmenu.run.save_now"), func():
		SaveGame.save(save_phase())
		say(L.t("devmenu.run.saved", { "phase": save_phase() })))


func _camp_call(method: String, args: Array) -> void:
	if host == null or not host.has_method(method):
		return
	close_menu()
	host.callv(method, args)


# 今の場所に合う途中セーブの区切り
func save_phase() -> String:
	if at_camp():
		return "camp"
	if Run.place == "event" or Run.place == "battle":
		return "departed"
	return "map" if at_map() else "camp"


static func fitting_items() -> Array:
	var items: Array = []
	for id in Fittings.FITTINGS:
		items.append([id, Fittings.fitting_name(id)])
	items.sort_custom(func(a, b): return String(a[1]) < String(b[1]))
	return items


# ---------------------------------------------------------------- 画面

func _fill_screens() -> void:
	if at_camp():
		_head(L.t("devmenu.screens.camp"))
		var row:= _row()
		_act(row, L.t("devmenu.screens.provisions"), func():
			Run.provisions = Provisions.roll(Battle.party)
			close_menu()
			LordScreen.open(host))
		_act(row, L.t("devmenu.screens.spoils"), func():
			Run.provisions = Supplies.roll_boss_offers().map(func(id): return { "drop": id })
			if Run.provisions.is_empty():
				say(L.t("devmenu.screens.no_spoils"), false)
				return
			close_menu()
			LordScreen.open(host))
		_note(L.t("devmenu.screens.camp_note"))
	if at_title():
		_head(L.t("devmenu.screens.title"))
		var row2:= _row()
		_act(row2, L.t("devmenu.screens.tavern"), func(): SceneSwap.go(get_tree(), UI2.TAVERN_SCENE))
		_act(row2, L.t("devmenu.screens.bet"), func(): SceneSwap.go(get_tree(), UI2.BET_SCENE))
		_act(row2, L.t("devmenu.screens.origin"), func(): SceneSwap.go(get_tree(), UI2.ORIGIN_SCENE))
	if not at_camp() and not at_title():
		_note(L.t("devmenu.screens.where"))


# ---------------------------------------------------------------- 点検

func _fill_check() -> void:
	_note(L.t("devmenu.check.about"))
	var row:= _row()
	_act(row, L.t("devmenu.check.transfer"), func(): say_lines(check_transfer()))
	_act(row, L.t("devmenu.check.lang"), func(): say_lines(check_lang()))
	_act(row, L.t("devmenu.check.cards"), func(): say_lines(check_cards()))
	_act(row, L.t("devmenu.check.events"), func(): say_lines(check_event_texts()))
	_act(row, L.t("devmenu.check.save"), func(): say_lines(check_save()))
	_head(L.t("devmenu.check.result"))
	var result:= _text(content, "", Color(1, 1, 1))
	result.name = "CheckResult"


# 点検の結果を下の欄に出す。1行目が OK/NG のまとめ。
func say_lines(result: Dictionary) -> void:
	var ok: bool = result.get("ok", false)
	say(String(result.get("summary", "")), ok)
	var label:= content.get_node_or_null("CheckResult") as Label
	if label != null:
		label.text = "\n".join(result.get("lines", []))


# 引き継ぎコードを作って読み戻し、記録が同じに戻るかを確かめる
static func check_transfer() -> Dictionary:
	var code:= Transfer.make_code()
	var result:= Transfer.decode(code)
	if not result.get("ok", false):
		return { "ok": false, "summary": L.t("devmenu.check.transfer_ng"), "lines": [String(result.get("error", ""))] }
	var payload: Dictionary = result["payload"]
	var same:= var_to_str(payload.get("records")) == var_to_str(Vault.read(Records.path))
	var lines: Array = [L.t("devmenu.check.transfer_len", { "n": code.length() }), L.t("devmenu.check.transfer_same") if same else L.t("devmenu.check.transfer_diff")]
	return { "ok": same, "summary": L.t("devmenu.check.transfer_ok") if same else L.t("devmenu.check.transfer_ng"), "lines": lines }


# 文に出したのに訳が無かった名前（この起動のあいだに見つかったもの）
static func check_lang() -> Dictionary:
	var keys: Array = L.unknown.keys()
	keys.sort()
	if keys.is_empty():
		return { "ok": true, "summary": L.t("devmenu.check.lang_ok"), "lines": [] }
	return { "ok": false, "summary": L.t("devmenu.check.lang_ng", { "n": keys.size() }), "lines": keys.slice(0, 60) }


# 全カードを読み込み、名前と説明が出るかを確かめる
static func check_cards() -> Dictionary:
	var bad: Array = []
	var count:= 0
	for item in Dev.card_items():
		count += 1
		var card:= load(Paths.card_path(item[0])) as CardData
		if card == null:
			bad.append("%s: load" % item[0])
			continue
		var shown:= card.shown_name()
		if shown == "" or shown.begins_with("card."):
			bad.append("%s: name" % item[0])
	return { "ok": bad.is_empty(), "summary": L.t("devmenu.check.cards_result", { "n": count, "bad": bad.size() }), "lines": bad }


# 全出来事の名前・本文・選択肢の文に訳があるかを確かめる（今の言語で）
static func check_event_texts() -> Dictionary:
	var bad: Array = []
	for id in Events.EVENTS:
		var event: Dictionary = Events.EVENTS[id]
		var keys: Array = [event.get("name", ""), event.get("text", "")]
		for choice in event.get("choices", []):
			keys.append(choice.get("name", ""))
		for key in keys:
			if String(key) != "" and not L.has(String(key)):
				bad.append("%s: %s" % [id, key])
	return { "ok": bad.is_empty(), "summary": L.t("devmenu.check.events_result", { "n": Events.EVENTS.size(), "bad": bad.size() }), "lines": bad.slice(0, 60) }


# 途中セーブの中身（今の場所・段・大きさ）
static func check_save() -> Dictionary:
	var lines: Array = [L.t("devmenu.check.save_path", { "path": SaveGame.path })]
	var exists:= FileAccess.file_exists(SaveGame.path)
	if exists:
		var file:= FileAccess.open(SaveGame.path, FileAccess.READ)
		if file != null:
			lines.append(L.t("devmenu.check.save_size", { "n": file.get_length() }))
			file.close()
	lines.append(L.t("devmenu.check.save_admin") if Admin.on else L.t("devmenu.check.save_normal"))
	return { "ok": exists, "summary": L.t("devmenu.check.save_ok") if exists else L.t("devmenu.check.save_none"), "lines": lines }
