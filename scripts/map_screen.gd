extends Control





const Battle:= preload("res://scripts/battle.gd")
const Camp:= preload("res://scripts/camp.gd")
const QuestMapPeek:= preload("res://scripts/quest_map_peek.gd")
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)

const MESSAGE_START:= "map_screen.message_start"
const DIM:= 0.62



const ROW_STEP:= 236.0
var AREA:= Vector2(850, WorldMap.ROWS * ROW_STEP + 72.0)


var COL_STEP:= 222.0
var NODE_SIZE:= Vector2(200, 73)


const LANE_STEP:= 114.0
const LANE_NODE_SIZE:= Vector2(108, 86)
const LANE_PAD:= 12.0

var ICON_ON_TOP:= false

const SKULL_ROOM:= 24

const ICON_TOP:= 5

const SKULL_SIZE:= 18
var SKULL_LEFT:= 57.0

var ICON_WIDTH:= 44
const NODE_FONT:= 15
const NODE_FONT_MIN:= 11

const VIEW:= Vector2(860, 610)


const RIGHT_WIDTH:= 400.0

var hover_sound: AudioStreamPlayer

var picked: Array = []
var area: Control
var map_scroll: ScrollContainer

var info_box: VBoxContainer

var status_box: VBoxContainer
var message_label: Label

var node_buttons:= {}

var dev_free:= false

var rumor_marks: Array = []

var guide_slot: VBoxContainer
# 新しい画面：右下の「ここへ向かう」（行ける所を選んだときだけ）
var map_go: Button

var top_header: TopHeader



var view_only:= false

var supply_row: Control

var hovered: Array = []
const NEXT_GLOW:= Color(1.0, 0.86, 0.45)

const SHORTCUT_COLOR:= Color(0.55, 0.9, 0.85)

const QUEST_WAY_COLOR:= Color(0.85, 0.78, 0.6)

const MORE_MARK_ROOM:= 32.0

const MAP_BUTTON_HEIGHT:= 80.0

const MAP_SUPPLY_SLOT:= 48
const MAP_POUCH_SLOT:= 56


func _ready() -> void:
	if not view_only:
		Music.play(self, Music.for_map())
	if Run.map.is_empty():
		WorldMap.start_act(Run.act)
	if not view_only:
		Run.place = "map"
		PlayLog.begin()

		WorldMap.apply_signpost()

	# 上の余白は、いちばん上の丸（決戦）が光の輪ごと入る分を取る
	AREA.y = WorldMap.rows_count() * ROW_STEP + 156.0

	var most_cols:= WorldMap.LANES
	if not lane_map():
		most_cols = 1
		for map_row in Run.map["rows"]:
			most_cols = maxi(most_cols, map_row.size())

	if lane_map():
		COL_STEP = LANE_STEP
		NODE_SIZE = LANE_NODE_SIZE
		SKULL_LEFT = 0.0
		ICON_WIDTH = 26
		ICON_ON_TOP = true
	if Admin.new_ui():
		NODE_SIZE = Vector2(minf(NODE_SIZE.x, 132.0), 120.0)
	var need:= most_cols * COL_STEP + 60.0
	if lane_map():
		need = (most_cols - 1) * COL_STEP + NODE_SIZE.x + LANE_PAD * 2
	AREA.x = maxf(_map_view_width() - 14.0, need)
	if not view_only:
		SaveGame.save("map")

	Records.note_map_seen(Records.MAP_PLACES[clampi(Run.act, 0, 3)])
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	_build_ui()
	_refresh()
	if view_only:
		message_label.text = L.t("map_view.note")
	if LotteTalk.elder_intro and not view_only:
		LotteTalk.elder_intro = false
		# 古株の自己紹介も、1回見たら出さない
		if not RecruitData.guide_seen("elder_intro"):
			RecruitData.see_guide("elder_intro")
			_elder_intro.call_deferred()

	if Run.shortcut_note != "" and not view_only:
		message_label.text = Run.shortcut_note.replace("\n", L.t("map_screen.wide_space"))
		Run.shortcut_note = ""










const PIN_DOUBLE_MS:= 450

var hover_delay:= 0.25

var pinned: Array = []
var _last_press_key: Array = []
var _last_press_at:= -100000
var _hover_serial:= 0

var _peeking:= false


func press(node: Dictionary) -> void:
	var key:= [node["row"], node["col"]]
	var now:= Time.get_ticks_msec()
	var quick: bool = _last_press_key == key and now - _last_press_at <= PIN_DOUBLE_MS
	_last_press_key = key
	_last_press_at = now
	if pinned == key:


		if quick or picked == key:
			decide(node)
		else:
			unpin()
		return
	# 次に行けない奥のマス：1回押すと、そこまでの道順を光らせて中身を見せる。2回続けて押すとピン留め
	var reachable: bool = dev_free or WorldMap.can_go(node)
	if not reachable and not quick:
		_peek_far(node)
		return
	pin(node)
	if not reachable:
		show_route(node)


func _peek_far(node: Dictionary) -> void:
	if not pinned.is_empty():
		pinned = []
		picked = []
		if map_go != null:
			map_go.hide()
		_mark_picked()
	Sfx.play("select")
	_show_node(node)
	if show_route(node):
		message_label.text = L.t("map_pin.msg.route_peek")



func pin(node: Dictionary) -> void:
	var key:= [node["row"], node["col"]]
	pinned = key
	_peeking = false
	_hover_serial += 1
	var reachable: bool = dev_free or WorldMap.can_go(node)
	picked = key if reachable else []
	Sfx.play("select")
	_show_pinned(node)
	_mark_picked()
	if reachable:
		message_label.text = L.t("map_screen.msg.selected", { "kind": WorldMap.kind_name(node["kind"]) })
	elif WorldMap.can_shortcut(node):
		message_label.text = L.t("map_pin.msg.shortcut")
	else:
		message_label.text = L.t("map_pin.msg.look")

	if Settings.touch_mode():
		show_route(node)



func unpin() -> void:
	if pinned.is_empty():
		return
	pinned = []
	picked = []
	if map_go != null:
		map_go.hide()
	if Settings.touch_mode():
		clear_route()
	Sfx.play("close")
	_mark_picked()
	_show_resting()
	message_label.text = L.t(MESSAGE_START)



func decide(node: Dictionary) -> void:
	if view_only:
		return
	if not dev_free and not WorldMap.can_go(node):

		if WorldMap.can_shortcut(node):
			ask_shortcut(node)
			return
		go(node)
		return
	go(node)



func _show_pinned(node: Dictionary) -> void:
	_show_node(node)
	if Admin.new_ui():
		_show_go(node)
		return
	var bar:= HBoxContainer.new()
	bar.name = "PinBar"
	bar.add_theme_constant_override("separation", 6)
	var mark:= UI.make_label(L.t("map_pin.pinned"), 13)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	mark.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mark.add_theme_color_override("font_color", NEXT_GLOW)
	mark.tooltip_text = L.t("map_pin.pinned_tip")
	mark.mouse_filter = Control.MOUSE_FILTER_STOP
	mark.custom_minimum_size.x = 60
	mark.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	bar.add_child(mark)
	var reachable: bool = dev_free or WorldMap.can_go(node)
	if (reachable or WorldMap.can_shortcut(node)) and not view_only:
		var go_button:= UI.make_button(L.t("map_pin.go") if reachable else L.t("map_pin.go_shortcut"), hover_sound)
		go_button.name = "PinGo"
		go_button.add_theme_font_size_override("font_size", UI.fs(15))
		go_button.custom_minimum_size = Vector2(150, UI.PRESS_MIN)
		go_button.pressed.connect(decide.bind(node))
		bar.add_child(go_button)
	var close:= UI.make_button("×", hover_sound)
	close.name = "PinClose"
	close.tooltip_text = L.t("map_pin.close_tip")
	close.add_theme_font_size_override("font_size", UI.fs(18))
	close.custom_minimum_size = Vector2(UI.PRESS_MIN, UI.PRESS_MIN)
	close.pressed.connect(unpin)
	bar.add_child(close)
	info_box.add_child(bar)
	info_box.move_child(bar, 0)



func _mark_picked() -> void:
	area.queue_redraw()

	var node_keys: Array = node_buttons.keys()
	var node_values: Array = node_buttons.values()
	for i in node_keys.size():
		var node: Dictionary = node_keys[i]
		var button: Button = node_values[i]
		if is_instance_valid(button):

			var chosen: bool = pinned == [node["row"], node["col"]]
			var tint:= Color(1.2, 1.1, 0.8) if chosen else Color.WHITE
			button.modulate = Color(tint.r, tint.g, tint.b, 1.0 if chosen else button.modulate.a)
			var round: Control = button.get_node_or_null("Round")
			if round != null:
				round.set_meta("glow", chosen)
				round.queue_redraw()
			var name_label: Label = button.get_node_or_null("RoundName")
			if name_label != null:
				name_label.add_theme_color_override("font_color", GOLD_COLOR if chosen or rare_event(node) else Color(0.92, 0.88, 0.8))



func go(node: Dictionary, shortcut: bool = false) -> void:
	if view_only:
		return
	picked = []
	pinned = []
	Guide.did(self, "go")
	if not dev_free and not WorldMap.can_go(node) and not (shortcut and WorldMap.can_shortcut(node)):
		message_label.text = L.t("map_screen.msg.cannot_go")
		Sfx.play("deny")
		return
	if node["kind"] in WorldMap.COMBAT and not Run.can_pay_wages():
		Sfx.play("deny")
		message_label.text = L.t("map_screen.msg.short_wages", { "amount": (Run.wages_due() - Run.gold - Run.debt_limit()) })
		return
	var arrived:= WorldMap.arrive(node, dev_free, shortcut)

	Sfx.play("march")

	if arrived == "battle":
		var scene:= TrueCalamity.scene_before(Run.contract)
		if scene != "":
			TrueCalamity.start_scene(scene)
			arrived = "event"
	match arrived:
		"battle":
			SaveGame.save("departed")
			SceneSwap.go(get_tree(), UI.BATTLE_SCENE)
		"event":
			SaveGame.save("departed")
			SceneSwap.go(get_tree(), UI.EVENT_SCENE)
		"site":
			SaveGame.save("camp")
			SceneSwap.go(get_tree(), UI.CAMP_SCENE)
		"chest":

			SaveGame.save("map")
			SceneSwap.go(get_tree(), UI.CHEST_SCENE)
		"map":

			SaveGame.save("map")
			message_label.text = L.t("map_screen.msg.nothing")
			_refresh()



func pass_through(node: Dictionary) -> void:
	if not WorldMap.can_go(node) or node["kind"] not in WorldMap.COMBAT:
		return
	picked = []
	Run.map_pos = [node["row"], node["col"]]
	Run.map_path.append([node["row"], node["col"]])
	Run.squares += 1
	node["used"] = true
	Run.place = "map"
	Sfx.play("march")
	SaveGame.save("map")
	message_label.text = L.t("map_screen.msg.heretics_pass")
	_refresh()



func open_camp() -> void:

	Run.place = "site" if WorldMap.current().get("kind", "") in [WorldMap.TOWN, WorldMap.REST] and not Quests.barred(WorldMap.current()) else "camp"
	SaveGame.save("camp")
	SceneSwap.go(get_tree(), UI.CAMP_SCENE)





func node_lines(node: Dictionary, near: bool) -> PackedStringArray:
	var lines: PackedStringArray = []
	var kind: String = node["kind"]
	lines.append(WorldMap.describe(node))
	if kind in WorldMap.COMBAT:

		if kind != WorldMap.BOSS and node.get("contract", {}).get("skulls", 0) == Contracts.DANGEROUS:
			lines.append(L.t("map_screen.node.deadly"))

		var trait_entry: Array = Contracts.faction_trait(node.get("contract", {}).get("faction", "")) if kind != WorldMap.BOSS else []
		if not trait_entry.is_empty():
			lines.append(L.t("map_screen.node.faction", { "faction": EnemyTypes.faction_name(node["contract"]["faction"]), "trait": trait_entry[1] }))

		if kind != WorldMap.BOSS and Contracts.trade_drop_text(node.get("contract", {}).get("faction", "")) != "":
			lines.append(L.t("map_screen.node.trade", { "goods": Contracts.trade_drop_text(node["contract"]["faction"]) }))

		if kind != WorldMap.BOSS and FactionSpoils.line_of(node.get("contract", {}).get("faction", "")) != "":
			lines.append(FactionSpoils.line_of(node["contract"]["faction"]))
		if kind == WorldMap.BOSS or near:
			lines.append_array(Camp.contract_lines(WorldMap.contract_of(node)).slice(1))
		else:
			lines.append(L.t("map_screen.node.unseen"))

		if Omens.glows(node):
			lines.append(Omens.stir())
		return lines
	match kind:
		WorldMap.EVENT:
			lines.append(L.t("map_screen.node.event"))

			if not Rumors.mark(node).is_empty():
				lines.append(L.t("map_screen.node.mark", { "title": Rumors.mark_title(Rumors.mark(node)), "text": Rumors.mark(node)["text"] }))

		WorldMap.TOWN:
			lines.append(L.t("map_screen.node.town"))

			lines.append_array(Market.preview_lines(node))

			if node.get("old_relic", "") != "" and (node["old_relic"] in node.get(Market.SHELF[Market.GEAR], []) or node["old_relic"] in node.get(Market.SHELF[Market.SUPPLY], [])):
				lines.append(L.t("map_screen.node.old_item"))

			if Repair.site_line(Battle.party) != "":
				lines.append(Repair.site_line(Battle.party))
		WorldMap.CHEST:

			if WorldMap.chest_seen(node):
				lines.append(L.t("map_screen.node.chest_seen", { "by": WorldMap.chest_seen_by(), "supply": Supplies.supply_name(node["chest_item"]) }))
			else:
				lines.append(L.t("map_screen.node.chest"))

			if Omens.glows(node):
				lines.append(Omens.stir())
		WorldMap.REST:

			lines.append(L.t("map_screen.node.rest"))
			lines.append(L.t("map_screen.node.rest_rest", { "percent": WorldMap.rest_heal_percent() }))
			lines.append(L.t("map_screen.node.rest_train", { "amount": WorldMap.TRAIN_MERIT, "tenths": int(WorldMap.TRAIN_PERCENT / 10) }))
			lines.append(L.t("map_screen.node.rest_prune"))
			lines.append(L.t("map_screen.node.rest_talk"))
			lines.append(L.t("map_screen.node.rest_forage"))
			lines.append(L.t("map_screen.node.rest_mend"))

			if Repair.site_line(Battle.party) != "":
				lines.append(Repair.site_line(Battle.party))
	return lines




func _build_ui() -> void:
	theme = UI.make_theme()
	add_child(UI.make_background(Scenery.for_screen("map")))

	top_header = null if view_only else TopHeader.attach(self, self, "map", hover_sound)
	var margin:= MarginContainer.new()

	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	if top_header != null:
		margin.add_theme_constant_override("margin_top", TopHeader.room(top_header) + 2)
	add_child(margin)
	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	root.add_child(top)

	var options_button:= OptionsMenu.make_open_button(hover_sound)
	options_button.pressed.connect(open_options)
	top.add_child(options_button)
	var heading:= UI.make_label(L.t("map_screen.heading", { "place": WorldMap.place_text(), "boss": Calamities.preview_name(WorldMap.contract_of(Run.map["boss"])) }), 24)

	if Run.act == TrueCalamity.ACT:
		heading.text = L.t("map_screen.heading_true", { "place": WorldMap.place_text(), "name": TrueCalamity.gate_name("serpent") })
		heading.tooltip_text = L.t(TrueCalamity.MAP_TEXT)
		heading.mouse_filter = Control.MOUSE_FILTER_STOP
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	heading.custom_minimum_size.x = 120
	if heading.tooltip_text == "":
		heading.tooltip_text = heading.text
		heading.mouse_filter = Control.MOUSE_FILTER_STOP
	UI.fit_text(heading, 24, 16)
	top.add_child(heading)

	if Run.shortcuts > 0:
		var way:= Icons.number("shortcut", L.t("glossary.shortcut.name"), L.t("map_screen.shortcut_count", { "count": Run.shortcuts, "max": WorldMap.SHORTCUT_MAX }),
			L.t("glossary.shortcut.text", { "max": WorldMap.SHORTCUT_MAX }), 24, 16, SHORTCUT_COLOR)
		way.name = "ShortcutMark"
		top.add_child(way)

	var wager_chip:= Wager.make_chip(self)
	if wager_chip != null:
		top.add_child(wager_chip)


	# 開発者メニュー（管理者モードのときだけ。スマホでも出す）
	if Dev.active():
		top.add_child(DevMenu.make_button(self))
	if Dev.available() and not Settings.touch_mode():
		var free_box:= CheckBox.new()
		free_box.text = L.t("map_screen.dev_jump")
		free_box.add_theme_font_size_override("font_size", UI.fs(14))
		free_box.toggled.connect(func(on: bool): dev_free = on)
		top.add_child(free_box)

	top.add_child(Guide.help_button(self, "map"))

	if top_header != null:
		root.remove_child(top)
		options_button.queue_free()
		heading.queue_free()
		for extra in top.get_children():
			if extra == options_button or extra == heading:
				continue
			top.remove_child(extra)
			top_header.add_extra(extra)
		top.queue_free()

	var columns:= HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	root.add_child(columns)


	map_scroll = ScrollContainer.new()
	map_scroll.custom_minimum_size = Vector2(0, 0)
	map_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO

	map_scroll.gui_input.connect(_on_map_drag)
	columns.add_child(map_scroll)
	area = Control.new()
	area.custom_minimum_size = AREA
	area.draw.connect(_draw_lines)
	map_scroll.add_child(area)

	_add_east_range()
	_scroll_to_here.call_deferred()
	for row in Run.map["rows"]:
		for node in row:
			_add_node_button(node)
	_add_node_button(Run.map["boss"])


	var right:= VBoxContainer.new()
	right.name = "RightColumn"
	right.custom_minimum_size.x = RIGHT_WIDTH
	right.add_theme_constant_override("separation", 6)
	columns.add_child(right)
	status_box = _make_status_panel(right)
	info_box = _make_info_panel(right)
	guide_slot = VBoxContainer.new()
	guide_slot.name = "GuideSlot"
	right.add_child(guide_slot)


	var book_row:= HBoxContainer.new()
	book_row.name = "MapButtons"
	book_row.add_theme_constant_override("separation", 6)
	right.add_child(book_row)
	var camp_button:= UI.make_button({ WorldMap.TOWN: L.t("map.button.back_town"), WorldMap.REST: L.t("map.button.back_rest") }.get(
		WorldMap.current().get("kind", ""), L.t("map.button.camp")), hover_sound)
	camp_button.name = "CampButton"
	camp_button.custom_minimum_size = Vector2(0, MAP_BUTTON_HEIGHT)
	camp_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	camp_button.size_flags_stretch_ratio = 1.5
	camp_button.tooltip_text = { WorldMap.TOWN: L.t("map_screen.back_town"), WorldMap.REST: L.t("map_screen.back_rest") }.get(WorldMap.current().get("kind", ""), L.t("map_screen.open_camp"))
	camp_button.pressed.connect(queue_free if view_only else open_camp)

	camp_button.icon = { WorldMap.TOWN: Icons.texture("map_town"), WorldMap.REST: Icons.texture("map_rest") }.get(
		WorldMap.current().get("kind", ""), load("res://images/ui/camp.png"))
	camp_button.add_theme_constant_override("icon_max_width", 34)
	if view_only:
		camp_button.text = L.t("map_view.back")
		camp_button.tooltip_text = L.t("map_view.back_tip")
		camp_button.icon = null
	UI.fit_button(camp_button, 17, 13)
	book_row.add_child(camp_button)

	var deck_button:= UI.make_button(L.t("map.button.deck"), hover_sound)
	deck_button.name = "DeckButton"
	deck_button.custom_minimum_size = Vector2(0, MAP_BUTTON_HEIGHT)
	deck_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deck_button.icon = Icons.texture("deck")
	deck_button.add_theme_constant_override("icon_max_width", 30)
	deck_button.tooltip_text = L.t("map_screen.deck")
	deck_button.pressed.connect(open_deck)
	book_row.add_child(deck_button)

	if top_header != null:
		deck_button.hide()

	var ledger_button:= UI.make_button(L.t("map.button.ledger"), hover_sound)
	ledger_button.name = "LedgerButton"
	ledger_button.custom_minimum_size = Vector2(0, MAP_BUTTON_HEIGHT)
	ledger_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ledger_button.icon = load("res://images/ui/ledger_book.png")
	ledger_button.add_theme_constant_override("icon_max_width", 30)
	ledger_button.tooltip_text = L.t("map_screen.ledger")
	ledger_button.pressed.connect(open_ledger)
	book_row.add_child(ledger_button)

	message_label = UI.make_label(L.t(MESSAGE_START), 16)
	if Admin.new_ui():
		_restyle_right(right, book_row, camp_button, deck_button, ledger_button)

	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.custom_minimum_size.x = 200
	message_label.mouse_filter = Control.MOUSE_FILTER_PASS
	message_label.add_theme_color_override("font_color", GOLD_COLOR)
	root.add_child(message_label)
	if Admin.new_ui():
		message_label.modulate.a = 0.0
		message_label.custom_minimum_size.y = 0
		message_label.max_lines_visible = 1



const EAST_RANGE_WIDTH:= 200.0
const EAST_RANGE_ALPHA:= 0.8


func _add_east_range() -> void:
	var art:= Scenery.east_range(Run.act)
	if art == null:
		return
	var range_view:= TextureRect.new()
	range_view.name = "EastRange"
	range_view.texture = art
	range_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	range_view.stretch_mode = TextureRect.STRETCH_SCALE
	range_view.position = Vector2(AREA.x - EAST_RANGE_WIDTH, 0)
	range_view.size = Vector2(EAST_RANGE_WIDTH, AREA.y)
	range_view.modulate.a = EAST_RANGE_ALPHA

	range_view.show_behind_parent = true
	range_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(range_view)




static func open_view(host: Control, top: int = 0) -> Control:
	var old:= host.get_node_or_null("MapView")
	if old != null:
		old.queue_free()
		return null
	var view = load(UI.MAP_SCENE).instantiate()
	view.name = "MapView"
	view.view_only = true
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.offset_top = top
	view.z_index = 40
	host.add_child(view)
	return view


func open_options() -> Control:
	return OptionsMenu.open(self, hover_sound)



func _unhandled_key_input(event: InputEvent) -> void:

	if view_only and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and route.is_empty():
		queue_free()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and not route.is_empty():
		clear_route()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		Glossary.open(self, hover_sound)
		get_viewport().set_input_as_handled()



func open_ledger() -> Control:
	return Ledger.open(self, hover_sound)



func open_deck() -> Control:
	return DeckView.open(self, hover_sound)



func _make_status_panel(parent: Control) -> VBoxContainer:
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.set_corner_radius_all(10)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)
	return box



func _fill_status() -> void:
	supply_row = null
	for child in status_box.get_children():
		child.queue_free()




	var short: bool = not Run.can_pay_wages()
	var left_after: int = Run.gold - Run.interest_due() - Run.wages_due()
	var top:= HBoxContainer.new()
	top.name = "MoneyRow"
	top.add_theme_constant_override("separation", 8)
	status_box.add_child(top)
	var gold_button:= Button.new()
	gold_button.name = "GoldButton"
	gold_button.focus_mode = Control.FOCUS_NONE
	gold_button.icon = Icons.texture("gold")
	gold_button.expand_icon = false
	gold_button.add_theme_constant_override("icon_max_width", UI.px(22))
	gold_button.text = Run.gold_text(Run.gold)
	gold_button.add_theme_font_size_override("font_size", UI.fs(20))
	gold_button.add_theme_color_override("font_color", Ledger.RED if Run.gold < 0 else GOLD_COLOR)
	gold_button.tooltip_text = Ledger.purse_tip(Run.gold) + "\n" + (L.t("map_screen.cant_pay") if short else L.t("map_screen.after_pay", { "gold": Run.gold_text(left_after), "debt": L.t("map_screen.in_debt") if left_after < 0 else "" })) + "\n" + L.t("map.status.gold_press")
	gold_button.pressed.connect(open_ledger)
	gold_button.mouse_entered.connect(hover_sound.play)
	top.add_child(gold_button)
	var wage_button:= Button.new()
	wage_button.name = "WageButton"
	wage_button.focus_mode = Control.FOCUS_NONE
	wage_button.icon = Icons.texture("wage")
	wage_button.add_theme_constant_override("icon_max_width", UI.px(20))
	wage_button.text = L.t("map.status.wage", { "n": Run.wages_due() })
	wage_button.add_theme_font_size_override("font_size", UI.fs(15))
	wage_button.add_theme_color_override("font_color", Color(1.0, 0.5, 0.45) if short else Color(1.0, 0.75, 0.55))
	wage_button.tooltip_text = L.t("map_screen.wages_tip", { "lines": "\n".join(Run.wage_lines(Battle.party)) })
	wage_button.pressed.connect(open_ledger)

	wage_button.mouse_entered.connect(func(): Guide.short_of_gold(self, Run.wages_due(), "camp"))
	top.add_child(wage_button)
	var party_button:= Button.new()
	party_button.name = "PartyButton"
	party_button.focus_mode = Control.FOCUS_NONE
	party_button.icon = Icons.texture("party")
	party_button.add_theme_constant_override("icon_max_width", UI.px(20))
	party_button.text = "%d / %d" % [Battle.party.size(), Run.max_party()]
	party_button.add_theme_font_size_override("font_size", UI.fs(15))

	var hurt: bool = Battle.party.any(func(merc): return merc.hp * 2 <= merc.max_hp)
	party_button.add_theme_color_override("font_color", Color(1.0, 0.55, 0.45) if hurt else Color.WHITE)
	party_button.tooltip_text = L.t("map.status.party_tip")
	party_button.pressed.connect(open_party_panel)
	party_button.mouse_entered.connect(hover_sound.play)
	top.add_child(party_button)
	if not Quests.held().is_empty():
		var quest_button:= Button.new()
		quest_button.name = "QuestButton"
		quest_button.focus_mode = Control.FOCUS_NONE
		quest_button.icon = Icons.texture(Quests.ICONS[Quests.held()[0]["kind"]])
		quest_button.add_theme_constant_override("icon_max_width", UI.px(18))
		quest_button.text = str(Quests.held().size())
		quest_button.add_theme_font_size_override("font_size", UI.fs(15))
		quest_button.add_theme_color_override("font_color", Quests.COLOR)
		quest_button.tooltip_text = L.t("map.status.quest_tip")
		quest_button.pressed.connect(open_party_panel)
		top.add_child(quest_button)

	if top_header != null:
		status_box.remove_child(top)
		top.queue_free()


	if top_header != null and top_header.supply_strip != null:
		supply_row = top_header.supply_strip
	elif not Run.supplies.is_empty() or Omens.shown():

		supply_row = Supplies.row(18, MAP_SUPPLY_SLOT)
		supply_row.name = "SupplyRow"
		status_box.add_child(supply_row)

	if not Run.pouch.is_empty():
		status_box.add_child(Pouch.row(18, true, Callable(), MAP_POUCH_SLOT))

	var filled:= status_box.get_children().any(func(child): return not child.is_queued_for_deletion())
	(status_box.get_parent() as Control).visible = filled




func open_party_panel() -> Control:

	return TopHeader.open_party(self, hover_sound, TopHeader.room(top_header))



func rare_event(node: Dictionary) -> bool:
	return node.get("kind", "") == WorldMap.EVENT and Supplies.stat("see_jackpot") > 0 and WorldMap.is_lucky(node)



func lane_map() -> bool:
	return not Run.map.is_empty() and not Run.map["rows"].is_empty() and not Run.map["rows"][0].is_empty() and Run.map["rows"][0][0].has("lane")



func node_center(node: Dictionary) -> Vector2:
	var row: int = node["row"]
	var y: float = AREA.y - NODE_SIZE.y / 2 - 4 - row * ROW_STEP
	if node.has("lane"):
		return Vector2(AREA.x / 2 + (int(node["lane"]) - (WorldMap.LANES - 1) / 2.0) * COL_STEP, y)
	var count: int = 1 if row >= WorldMap.rows_count() else Run.map["rows"][row].size()
	return Vector2(AREA.x / 2 + (node["col"] - (count - 1) / 2.0) * COL_STEP, y)




func _fit_node_text(button: Button) -> void:
	var room: float = NODE_SIZE.x - ICON_WIDTH - 22.0
	if ICON_ON_TOP:
		room = NODE_SIZE.x - 10.0
	var font: Font = button.get_theme_font("font")
	var lines: PackedStringArray = button.text.split("\n")

	button.clip_text = true
	var widest:= func(at: int) -> float:
		var most:= 0.0
		for line in lines:
			most = maxf(most, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, at).x)
		return most
	var size:= UI.fs(NODE_FONT)
	while size > UI.fs(NODE_FONT_MIN) and widest.call(size) > room:
		size -= 1
	button.add_theme_font_size_override("font_size", size)
	if font.get_string_size(lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= room:
		return
	if lines.size() == 1 and lines[0].contains(" "):

		var words: PackedStringArray = lines[0].split(" ")
		var half: int = ceili(words.size() / 2.0)
		var top:= " ".join(words.slice(0, half))
		var bottom:= " ".join(words.slice(half))
		if font.get_string_size(top, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= room and font.get_string_size(bottom, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= room:
			button.text = top + "\n" + bottom
			return
	var cut: String = lines[0]
	while cut.length() > 1 and font.get_string_size(cut + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		cut = cut.left(cut.length() - 1)
	lines[0] = cut.strip_edges() + "…"
	button.text = "\n".join(lines)


# 霧の中のマス：形と場所だけ。押しても中身は出ない
func _add_fog_button(node: Dictionary) -> void:
	var button:= UI.make_button("？", hover_sound)
	button.name = "FogNode"
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = true
	button.custom_minimum_size = NODE_SIZE
	button.size = NODE_SIZE
	button.position = node_center(node) - NODE_SIZE / 2
	button.add_theme_font_size_override("font_size", UI.fs(30))
	button.modulate = Color(1, 1, 1, 0.7)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.draw.connect(func():
		button.draw_circle(NODE_SIZE / 2, 30, Color(0.1, 0.09, 0.09, 0.9))
		button.draw_arc(NODE_SIZE / 2, 30, 0, TAU, 40, Color(0.6, 0.57, 0.5), 2.0, true))
	area.add_child(button)
	button.set_meta("node_tip", "")
	button.set_meta("name_line", "？")
	node_buttons[node] = button


func _add_node_button(node: Dictionary) -> void:
	if WorldMap.fogged(node):
		_add_fog_button(node)
		return
	var kind: String = node["kind"]
	var button:= UI.make_button("", hover_sound)
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = NODE_SIZE
	button.size = NODE_SIZE
	button.position = node_center(node) - NODE_SIZE / 2
	button.add_theme_font_size_override("font_size", UI.fs(NODE_FONT))


	button.add_theme_constant_override("icon_max_width", ICON_WIDTH)

	var kind_icon: TextureRect = null
	if ICON_ON_TOP:
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		kind_icon = TextureRect.new()
		kind_icon.name = "KindIcon"
		kind_icon.texture = Icons.texture("map_" + kind)
		kind_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		kind_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		kind_icon.size = Vector2(ICON_WIDTH, ICON_WIDTH)
		kind_icon.position = Vector2((NODE_SIZE.x - ICON_WIDTH) / 2.0, ICON_TOP)
		kind_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		button.icon = Icons.texture("map_" + kind)
	var text: String = WorldMap.kind_name(kind)
	var about: String = WorldMap.kind_name(kind)

	if kind == WorldMap.TOWN and node.has("trade"):
		text = Trade.town_name(node)
		about = "%s\n%s" % [text, "\n".join(Trade.preview_lines(node))]

		if Consumables.preview_line(node) != "":
			about += "\n" + Consumables.preview_line(node)
		if Admin.new_ui():
			about = "%s\n%s" % [text, "\n".join(town_brief(node))]

	if kind == WorldMap.EVENT and int(node.get("row", -1)) > int(Run.map_pos[0]):
		var event_hint:= Ev313.map_hint(node, Battle.party)
		if event_hint != "":
			about += "\n" + event_hint
	if kind == WorldMap.BOSS:
		text = WorldMap.boss_label(node)
		about = text

		var boss_tricks:= BossTricks.preview_text(WorldMap.contract_of(node))
		if boss_tricks != "":
			about += "\n" + boss_tricks
	elif kind in WorldMap.COMBAT:
		var contract: Dictionary = node["contract"]



		var head: String = L.t(Relics.RUIN_NAME) if node.get("ruin", false) else (L.t("map_screen.barrow") if node.get("barrow", false) else EnemyTypes.faction_name(contract["faction"]))
		text = "%s%s\n%s" % [head, " ✝" if contract.has("revenant") else "",
			L.t("map_screen.wide_space").repeat(contract["skulls"] + 1)]

		if ICON_ON_TOP:
			text = text.get_slice("\n", 0)
		if node.get("ruin", false):
			about = "%s\n%s" % [L.t(Relics.RUIN_NAME), L.t(Relics.RUIN_TIP)]
		var skull_row:= Icons.skulls(contract["skulls"], SKULL_SIZE)
		skull_row.alignment = BoxContainer.ALIGNMENT_CENTER
		skull_row.set_anchors_preset(Control.PRESET_FULL_RECT)
		skull_row.offset_left = SKULL_LEFT
		skull_row.offset_top = NODE_SIZE.y - SKULL_ROOM - 2 if ICON_ON_TOP else NODE_SIZE.y / 2 - 1
		skull_row.offset_bottom = -5
		button.add_child(skull_row)

		var trait_entry: Array = Contracts.faction_trait(contract.get("faction", "")) if kind != WorldMap.BOSS else []
		if not trait_entry.is_empty():

			var trait_mark:= Icons.chip(trait_entry[0], L.t("map_screen.faction_trait"), trait_entry[1] + (L.t("map_screen.trade_part") + Contracts.trade_drop_text(contract.get("faction", "")) if Contracts.trade_drop_text(contract.get("faction", "")) != "" else "")
				+("\n" + FactionSpoils.line_of(contract.get("faction", "")) if FactionSpoils.line_of(contract.get("faction", "")) != "" else ""), 20)
			trait_mark.name = "FactionTrait"
			trait_mark.position = Vector2(NODE_SIZE.x - 25, NODE_SIZE.y - 25)
			button.add_child(trait_mark)
			about += "\n%s" % trait_entry[1]

			if FactionSpoils.line_of(contract.get("faction", "")) != "":
				about += L.t("map_screen.win_part") + FactionSpoils.line_of(contract["faction"])
	button.text = text
	button.set_meta("name_line", text.split("\n")[0])

	if kind in [WorldMap.TOWN, WorldMap.REST] and Repair.site_line(Battle.party) != "":
		about += "\n" + Repair.site_line(Battle.party)

	button.tooltip_text = about.strip_edges()

	if kind in WorldMap.COMBAT and kind != WorldMap.BOSS and Contracts.grace_line(Run.act, int(node.get("row", -1))) != "":
		button.tooltip_text += "\n" + Contracts.grace_line(Run.act, int(node["row"]))

	if WorldMap.can_shortcut(node):
		button.tooltip_text += "\n" + L.t("map_screen.shortcut_node", { "left": WorldMap.shortcuts_after() })
	for warn in Quests.lost_by(node):
		button.tooltip_text += "\n" + warn

	for warn in Quests.need_way_by(node):
		button.tooltip_text += "\n" + warn

	var omen_glow: Panel = null
	if Omens.glows(node):
		omen_glow = Omens.glow_panel()
		omen_glow.name = "OmenGlow_%d_%d" % [node["row"], node["col"]]
		omen_glow.position = button.position - Vector2(5, 5)
		omen_glow.size = NODE_SIZE + Vector2(10, 10)
		var omen_chip:= Omens.chip(22)
		omen_chip.position = Vector2(-9, -9)
		button.add_child(omen_chip)
		button.tooltip_text = "%s\n\n%s" % [Omens.stir(), button.tooltip_text]

	var quest:= Quests.on_node(node)
	var bounty:= Bounties.on_node(node)
	var bounty_mark: Control = null
	if not quest.is_empty():

		bounty_mark = Icons.chip(Quests.ICONS[quest["kind"]], Quests.kind_name(quest["kind"]), Quests.node_tip(quest), 28)
		bounty_mark.name = "BountyMark"
		bounty_mark.position = button.position + Vector2(-12, NODE_SIZE.y - 22)
		bounty_mark.z_index = 1
		button.tooltip_text = "%s\n\n%s" % [Quests.line_of(quest), button.tooltip_text]
	elif not bounty.is_empty():
		bounty_mark = Icons.chip(Bounties.ICON, L.t("map_screen.bounty", { "name": bounty["name"] }), L.t("map_screen.bounty_tip", { "reward": bounty["reward"] }), 28)
		bounty_mark.name = "BountyMark"
		bounty_mark.position = button.position + Vector2(-12, NODE_SIZE.y - 22)
		bounty_mark.z_index = 1
		button.tooltip_text = L.t("map_screen.bounty_node", { "name": bounty["name"], "reward": bounty["reward"], "tip": button.tooltip_text })

	if kind == WorldMap.TOWN and Quests.guards_waiting(node):
		button.tooltip_text = L.t("map_screen.guards_node", { "tip": button.tooltip_text })

	if rare_event(node):
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color", "icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_disabled_color"]:
			button.add_theme_color_override(state, GOLD_COLOR)
		if kind_icon != null:
			kind_icon.modulate = GOLD_COLOR


	var hint:= Rumors.mark(node)
	if not hint.is_empty():

		var marks:= PanelContainer.new()
		marks.name = "RumorMarks_%d_%d" % [node["row"], node["col"]]
		var back:= StyleBoxFlat.new()
		back.bg_color = Color(0.098, 0.077, 0.06)
		back.border_color = Rumors.HINT_COLOR
		back.set_border_width_all(1)
		back.set_corner_radius_all(15)
		back.content_margin_left = 5
		back.content_margin_right = 5
		back.content_margin_top = 2
		back.content_margin_bottom = 2
		marks.add_theme_stylebox_override("panel", back)
		marks.mouse_filter = Control.MOUSE_FILTER_PASS
		marks.tooltip_text = L.t("map_screen.rumor_mark", { "title": Rumors.mark_title(hint), "text": hint["text"] })
		var chip_row:= HBoxContainer.new()
		chip_row.add_theme_constant_override("separation", 3)
		chip_row.mouse_filter = Control.MOUSE_FILTER_PASS
		marks.add_child(chip_row)
		var chips:= Rumors.mark_chips(hint, 24)
		for chip in chips:
			chip_row.add_child(chip)
		marks.position = button.position + Vector2(NODE_SIZE.x - 6 - 27 * chips.size() - 10, -16)
		marks.z_index = 1
		rumor_marks.append(marks)
		button.tooltip_text = L.t("map_screen.rumor_node", { "title": Rumors.mark_title(hint), "text": hint["text"], "tip": button.tooltip_text })

	if kind in WorldMap.COMBAT and String(node.get("contract", {}).get("master_gear", "")) != "" and int(node.get("row", -1)) >= int(Run.map_pos[0]):
		var master_id: String = node["contract"]["master_gear"]
		var master_mark:= Grades.item_chip(master_id, 22)
		master_mark.name = "MasterGearMark"
		master_mark.tooltip_text = L.t("map_screen.master_mark", { "item_name": Equipment.item_name(master_id) })
		master_mark.position = Vector2(15 if Omens.glows(node) else -9, -9)
		button.add_child(master_mark)

	button.set_meta("node_tip", button.tooltip_text)
	button.tooltip_text = ""
	for child in button.get_children():
		if child is Control:
			_delay_tip(child, button)
	if bounty_mark != null:
		_delay_tip(bounty_mark, button)
	if kind_icon != null:
		button.add_child(kind_icon)
		button.move_child(kind_icon, 0)
	if not hint.is_empty():
		_delay_tip(rumor_marks[-1], button)
	button.pressed.connect(press.bind(node))

	button.gui_input.connect(_on_node_gui_input.bind(node))
	button.mouse_entered.connect(_on_node_hovered.bind(node))
	button.mouse_exited.connect(_on_node_unhovered.bind(node))
	if omen_glow != null and not Admin.new_ui():
		area.add_child(omen_glow)
	area.add_child(button)

	if lane_map():
		_fit_node_text(button)
	if bounty_mark != null:
		area.add_child(bounty_mark)

	if node["kind"] == WorldMap.CHEST and not node.get("used", false) and WorldMap.chest_seen(node):
		var inside:= Supplies.chip(node["chest_item"], 24)
		inside.name = "ChestInside_%d_%d" % [node["row"], node["col"]]
		inside.position = button.position + Vector2(NODE_SIZE.x - 20, -12)
		inside.z_index = 1
		_delay_tip(inside, button)
		area.add_child(inside)
	if not hint.is_empty():
		area.add_child(rumor_marks[-1])
	node_buttons[node] = button
	if Admin.new_ui():
		_round_node(button, node)




func _on_node_hovered(node: Dictionary) -> void:
	hovered = [node["row"], node["col"]]
	area.queue_redraw()

	_hover_serial += 1
	if not pinned.is_empty():
		return
	var serial:= _hover_serial
	if hover_delay > 0.0:
		await get_tree().create_timer(hover_delay).timeout
	if serial != _hover_serial or not is_inside_tree() or not pinned.is_empty() or hovered != [node["row"], node["col"]]:
		return
	_peeking = true
	_show_node(node)
	if picked != hovered:
		var peek:= UI.make_label(L.t("map_screen.peek"), 12)
		peek.name = "PeekLine"
		peek.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		peek.add_theme_color_override("font_color", SUB_COLOR)
		info_box.add_child(peek)
		info_box.move_child(peek, 0)


func _on_node_unhovered(node: Dictionary) -> void:
	if hovered == [node["row"], node["col"]]:
		hovered = []
		_hover_serial += 1
		area.queue_redraw()
		if _peeking and pinned.is_empty():
			_peeking = false
			_show_resting()



func _show_resting() -> void:
	_show_resting_inner()
	# デイリー：その日のルールを、右の説明の下に出しておく
	for rule_id in Run.daily.get("rules", []) if pinned.is_empty() else []:
		_add_info_text(Daily.rule_name(rule_id), 16, GOLD_COLOR)
		_add_info_text(Daily.rule_text(rule_id), 14, Color.WHITE)


func _show_resting_inner() -> void:
	if not pinned.is_empty():
		for one in node_buttons:
			if [one["row"], one["col"]] == pinned:
				_show_pinned(one)
				return
	var current:= WorldMap.current()
	if current.is_empty():
		_clear_info()
		_add_legend()

		if Run.act == TrueCalamity.ACT:
			_add_info_text(L.t(TrueCalamity.MAP_TEXT))
			if not Run.mirror.is_empty():
				_add_info_text(L.t("map_screen.mirror", { "heading": Mirror.heading() }))
	else:
		_show_node(current)






const ROUTE_COLOR:= Color(0.55, 1.0, 0.6)

var route:= {}


static func route_key(node: Dictionary) -> String:
	return "%d,%d" % [int(node["row"]), int(node["col"])]


func _route_node(key: String) -> Dictionary:
	var parts:= key.split(",")
	return WorldMap.node_at(int(parts[0]), int(parts[1]))


func _on_node_gui_input(event: InputEvent, node: Dictionary) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		get_viewport().set_input_as_handled()
		if not route.is_empty() and route["target"] == route_key(node):
			clear_route()
		else:
			show_route(node)



func _input(event: InputEvent) -> void:
	if route.is_empty() or not (event is InputEventMouseButton) or not event.pressed:
		return


	if Settings.touch_mode():
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		clear_route()
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		for button in node_buttons.values():
			if is_instance_valid(button) and button.is_visible_in_tree() and button.get_global_rect().has_point(event.position):
				return
		clear_route()



func _reaches(one: Dictionary, target: Dictionary, memo: Dictionary) -> bool:
	var key:= route_key(one)
	if memo.has(key):
		return memo[key]
	var ok: bool = key == route_key(target)
	if not ok and int(one["row"]) < int(target["row"]):
		for next in next_of(one):
			if _reaches(next, target, memo):
				ok = true
	memo[key] = ok
	return ok



func _collect_route(from_nodes: Array, target: Dictionary) -> Dictionary:
	var goal:= route_key(target)
	var memo:= {}
	var nodes:= {}
	var edges:= []
	var stack:= []
	for one in from_nodes:
		if _reaches(one, target, memo):
			nodes[route_key(one)] = true
			stack.append(one)
	while not stack.is_empty():
		var one: Dictionary = stack.pop_back()
		if route_key(one) == goal:
			continue
		for next in next_of(one):
			if _reaches(next, target, memo):
				edges.append([route_key(one), route_key(next)])
				if not nodes.has(route_key(next)):
					nodes[route_key(next)] = true
					stack.append(next)
	return { "nodes": nodes, "edges": edges }



func show_route(target: Dictionary) -> bool:
	route = {}
	var current:= WorldMap.current()
	var firsts:= WorldMap.options()
	var ways:= WorldMap.shortcut_options()
	var found:= _collect_route(firsts, target)
	var by_way:= false

	if found["nodes"].is_empty() and Run.shortcuts > 0:
		found = _collect_route(ways, target)
		by_way = not found["nodes"].is_empty()
	if found["nodes"].is_empty():
		Sfx.play("deny")
		var line:= L.t("map_screen.route.none")
		if Run.shortcuts > 0:
			line += L.t("map_screen.route.none_way", { "count": Run.shortcuts })
		message_label.text = line
		_apply_route_tint()
		area.queue_redraw()
		return false
	var edges: Array = found["edges"]
	var way_edges:= []
	if not current.is_empty():
		for key in found["nodes"].keys():
			var spot:= _route_node(key)
			if by_way and spot in ways:
				way_edges.append([route_key(current), key])
			elif not by_way and spot in firsts:
				edges.append([route_key(current), key])
		found["nodes"][route_key(current)] = true
	route = { "target": route_key(target), "nodes": found["nodes"], "edges": edges, "way_edges": way_edges }
	Sfx.play("select")
	message_label.text = L.t("map_screen.route.way" if by_way else ("map_screen.route.shown_touch" if Settings.touch_mode() else "map_screen.route.shown"), { "kind": WorldMap.kind_name(target["kind"]), "count": Run.shortcuts })
	_apply_route_tint()
	area.queue_redraw()
	return true


func clear_route() -> void:
	if route.is_empty():
		return
	route = {}
	message_label.text = L.t(MESSAGE_START)
	_apply_route_tint()
	area.queue_redraw()



func _apply_route_tint() -> void:
	var node_keys: Array = node_buttons.keys()
	var node_values: Array = node_buttons.values()
	for i in node_keys.size():
		var button: Button = node_values[i]
		if not is_instance_valid(button):
			continue
		var dark: bool = not route.is_empty() and not route["nodes"].has(route_key(node_keys[i]))
		button.self_modulate = Color(0.42, 0.42, 0.48) if dark else Color.WHITE
		for child in button.get_children():
			if child is CanvasItem:
				child.modulate = Color(0.42, 0.42, 0.48, child.modulate.a) if dark else Color(1, 1, 1, child.modulate.a)




const TIP_WIDTH:= 420.0
var tip_bubble: PanelContainer = null
var tip_owner: Control = null
var tip_serial:= 0



func _delay_tip(control: Control, button: Control) -> void:
	if control.tooltip_text == "":
		return
	control.set_meta("map_tip", control.tooltip_text)
	control.tooltip_text = ""
	if control.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		control.mouse_filter = Control.MOUSE_FILTER_PASS
	control.mouse_entered.connect(_tip_wait.bind(control, button))
	control.mouse_exited.connect(_tip_hide.bind(control))


func _tip_wait(control: Control, button: Control) -> void:

	if Settings.tip_mode == UI.TIP_RIGHT_ONLY:
		return
	tip_owner = control
	tip_serial += 1
	var mine:= tip_serial

	# 下線のある言葉は乗せた瞬間に、ほかはその物の上に少しいてから出す。固定した説明が開いている間は待つ
	while mine == tip_serial and (UI.tips_locked or not (UI.cursor_rested(control) or (UI.tip_underlined(control) and not Settings.touch_mode()))):
		await get_tree().process_frame
	if mine == tip_serial and tip_owner == control and is_instance_valid(control) and is_instance_valid(button) and control.is_visible_in_tree():
		show_tip(control, button)


func _tip_hide(control: Control) -> void:
	if tip_owner != control:
		return
	tip_owner = null
	tip_serial += 1
	if tip_bubble != null and is_instance_valid(tip_bubble):
		tip_bubble.queue_free()
	tip_bubble = null



func show_tip(control: Control, button: Control) -> void:
	if tip_bubble != null and is_instance_valid(tip_bubble):
		tip_bubble.queue_free()
	tip_bubble = PanelContainer.new()

	tip_bubble.add_to_group(UI.CUSTOM_TIP_GROUP)
	tip_bubble.name = "MarkTip"
	tip_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tip_bubble.top_level = true
	tip_bubble.z_index = 40
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.1, 0.95)
	style.border_color = Color(0.6, 0.55, 0.42)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(6)
	tip_bubble.add_theme_stylebox_override("panel", style)
	var label:= UI.make_label(String(control.get_meta("map_tip", "")), 13)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var font: Font = label.get_theme_font("font")
	var widest:= 0.0
	for line in label.text.split("\n"):
		widest = maxf(widest, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(13)).x)
	label.custom_minimum_size.x = minf(widest + 2.0, TIP_WIDTH)
	tip_bubble.add_child(label)
	add_child(tip_bubble)
	tip_bubble.reset_size()
	var mark: Rect2 = control.get_global_rect()
	var card: Rect2 = button.get_global_rect()
	var screen: Vector2 = get_viewport_rect().size
	var above: bool = mark.get_center().y <= card.get_center().y

	var top: float = minf(card.position.y, mark.position.y)
	var bottom: float = maxf(card.end.y, mark.end.y)
	var room: float = ROW_STEP - NODE_SIZE.y - maxf(card.position.y - top, bottom - card.end.y) - 6.0
	if tip_bubble.get_combined_minimum_size().y > room and label.text.contains("\n"):
		label.text = label.text.get_slice("\n", 0)
		label.custom_minimum_size.x = minf(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(13)).x + 2.0, TIP_WIDTH)
		tip_bubble.reset_size()

	if tip_bubble.get_combined_minimum_size().y > room:
		var wide_view: Rect2 = map_scroll.get_global_rect() if map_scroll != null else Rect2(Vector2.ZERO, get_viewport_rect().size)
		var line_w: float = font.get_string_size(label.text.get_slice("\n", 0), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(13)).x + 2.0
		label.text = label.text.get_slice("\n", 0)
		label.custom_minimum_size.x = minf(line_w, wide_view.size.x - 24.0)
		tip_bubble.reset_size()
	var bubble_size: Vector2 = tip_bubble.get_combined_minimum_size()
	var y: float = top - bubble_size.y - 3.0 if above else bottom + 3.0
	if y < 0.0:
		y = bottom + 3.0
	elif y + bubble_size.y > screen.y:
		y = top - bubble_size.y - 3.0

	var view: Rect2 = map_scroll.get_global_rect() if map_scroll != null else Rect2(Vector2.ZERO, screen)
	var x: float = clampf(mark.position.x, view.position.x + 4.0, maxf(view.end.x - bubble_size.x - 14.0, view.position.x + 4.0))

	var spots: Array = [Vector2(x, y), Vector2(x, top - bubble_size.y - 3.0 if y > top else bottom + 3.0),
		Vector2(card.end.x + 4.0, card.position.y), Vector2(card.position.x - bubble_size.x - 4.0, card.position.y)]
	var best: Vector2 = spots[0]
	var best_hits:= 1 << 20
	for spot in spots:
		var rect:= Rect2(spot, bubble_size)
		if rect.position.y < 0.0 or rect.end.y > screen.y or rect.position.x < view.position.x or rect.end.x > view.end.x:
			continue
		var hits:= 0
		for other in node_buttons.values():
			if other != button and is_instance_valid(other) and (other as Control).is_visible_in_tree() and (other as Control).get_global_rect().grow(-2).intersects(rect):
				hits += 1
		if hits < best_hits:
			best_hits = hits
			best = spot
		if hits == 0:
			break
	tip_bubble.global_position = best



func next_of(node: Dictionary) -> Array:
	var rows: Array = Run.map["rows"]
	var row: int = node["row"]
	if row >= rows.size():
		return []
	if row == rows.size() - 1:
		return [Run.map["boss"]]
	var result:= []
	for col in node["next"]:
		result.append(rows[row + 1][col])
	return result



func glow_source() -> Dictionary:
	var spot: Array = hovered if not hovered.is_empty() else pinned
	if spot.is_empty():
		return {}
	for node in node_buttons:
		if [node["row"], node["col"]] == spot:
			return node
	return {}




func _show_node(node: Dictionary) -> void:
	_show_node_body(node)

	if Relics.can_reshape(node):
		var reshape_button:= UI.make_button(L.t("map_screen.reshape", { "left": Relics.reshape_left() }), hover_sound)
		reshape_button.name = "ReshapeButton"
		reshape_button.add_theme_font_size_override("font_size", UI.fs(14))
		reshape_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		reshape_button.tooltip_text = L.t("map_screen.reshape_tip", { "count": Supplies.stat("reshape") })
		reshape_button.pressed.connect(open_reshape.bind(node))
		info_box.add_child(reshape_button)



var reshape_overlay: ColorRect
func open_reshape(node: Dictionary) -> void:
	if view_only:
		return
	close_reshape()
	reshape_overlay = ColorRect.new()
	reshape_overlay.name = "ReshapePopup"
	reshape_overlay.color = Color(0, 0, 0, 0.7)
	reshape_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	reshape_overlay.z_index = 50
	reshape_overlay.gui_input.connect(func(event): if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: close_reshape())
	add_child(reshape_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reshape_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.border_color = Relics.COLOR
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head:= UI.make_label(L.t("map_screen.reshape_head", { "left": Relics.reshape_left() }), 18)
	box.add_child(head)
	var row:= HFlowContainer.new()
	row.custom_minimum_size.x = 640
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	box.add_child(row)
	for kind in Relics.RESHAPE_KINDS:
		var button:= UI.make_button(WorldMap.kind_name(kind), hover_sound)
		button.name = "Reshape_%s" % kind
		button.icon = Icons.texture("map_" + kind)
		button.add_theme_constant_override("icon_max_width", 28)
		button.custom_minimum_size = Vector2(150, 44)
		button.disabled = kind == node.get("kind", "") or (kind == WorldMap.ELITE and int(node["row"]) < WorldMap.ELITE_FROM_ROW)
		button.tooltip_text = WorldMap.kind_text(kind)
		button.pressed.connect(reshape_node.bind(node, kind))
		row.add_child(button)
	var cancel:= UI.make_button(L.t("map_screen.cancel"), hover_sound)
	cancel.name = "ReshapeCancel"
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_END
	cancel.pressed.connect(close_reshape)
	box.add_child(cancel)


func close_reshape() -> void:
	if reshape_overlay != null and is_instance_valid(reshape_overlay):
		reshape_overlay.queue_free()
	reshape_overlay = null



func reshape_node(node: Dictionary, kind: String) -> void:
	close_reshape()
	if not Relics.reshape(node, kind):
		Sfx.play("deny")
		return
	Sfx.play("choice")
	WorldMap.apply_signpost()
	SaveGame.save("map")
	message_label.text = L.t("map_screen.msg.reshaped", { "kind": WorldMap.kind_name(kind) })
	picked = []

	get_tree().reload_current_scene()


func _show_node_body(node: Dictionary) -> void:
	_show_node_inner(node)
	_fit_info.call_deferred()





func _fit_info() -> void:
	if info_box == null or not is_instance_valid(info_box) or not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree() or not is_instance_valid(info_box):
		return
	var scroll:= info_box.get_parent() as ScrollContainer
	if scroll == null:
		return
	for part_name in ["KindLine", "EnemyKindsLine", "UnseenLine"]:
		if info_box.get_combined_minimum_size().y <= scroll.get_parent().size.y + 1.0:
			return
		var part:= info_box.find_child(part_name, false, false) as Control
		if part != null:
			part.hide()
			if not is_inside_tree():
				return
			await get_tree().process_frame
			if not is_inside_tree() or not is_instance_valid(info_box):
				return



func _info_has_text(text: String) -> bool:
	for part in info_box.find_children("*", "", true, false):
		if part.is_queued_for_deletion():
			continue
		var shown:= ""
		if part is Label:
			shown = (part as Label).text
		elif part is RichTextLabel:
			shown = (part as RichTextLabel).get_parsed_text()
		if shown.contains(text):
			return true
	return false


func _show_node_inner(node: Dictionary) -> void:
	_clear_info()
	if WorldMap.fogged(node):
		_add_info_text("？", 30, Color.WHITE)
		return
	var kind: String = node["kind"]
	var near:= WorldMap.can_go(node)
	# 12/16：町・村の説明は「名物」と「欲しいもの」の2つだけ
	if kind == WorldMap.TOWN and node.has("trade") and Admin.new_ui():
		_town_info(node)
		_add_route_lines(node)
		return
	if kind == WorldMap.REST and Admin.new_ui():
		_rest_info(node)
		_add_route_lines(node)
		return
	if kind not in WorldMap.COMBAT:

		var shown:= node_lines(node, near)
		if rare_event(node):

			info_box.add_child(Icons.line(Icons.chip("map_" + kind, WorldMap.kind_name(kind), "", 30), shown[0], 14, GOLD_COLOR))
			_add_info_text("\n".join(shown.slice(1)), 14, Color.WHITE)
			_add_route_lines(node)
			return
		info_box.add_child(Icons.line(Icons.chip("map_" + kind, WorldMap.kind_name(kind), "", 30), "\n".join(shown), 14))
		_add_route_lines(node)
		return
	var contract:= WorldMap.contract_of(node)


	var title:= Icons.line(Icons.chip("map_" + kind, WorldMap.kind_name(kind), WorldMap.kind_text(kind), 26),
		"%s %s" % [Calamities.preview_name(contract), "☠".repeat(contract["skulls"])] if kind == WorldMap.BOSS else (WorldMap.describe(node).get_slice(L.t("map.describe.revenant"), 0) if near else WorldMap.describe(node)), 16)

	var faction: String = String(contract.get("faction", ""))
	if Admin.new_ui() and kind != WorldMap.BOSS and not Contracts.faction_trait(faction).is_empty():
		var whole: String = WorldMap.describe(node).get_slice(L.t("map.describe.revenant"), 0) if near else WorldMap.describe(node)
		if EnemyTypes.faction_name(faction) in whole:
			title.free()
			title = _faction_title(kind, whole, faction)
	title.name = "MapNodeTitle"
	info_box.add_child(title)
	if kind == WorldMap.BOSS or near:
		info_box.add_child(Icons.contract_view(contract, _tile_width(contract["encounter"].size()), true))

	if kind == WorldMap.BOSS:
		info_box.add_child(BossTricks.preview_box(contract, 13))
	elif not near:

		var unseen:= Icons.line(Icons.chip("map_event", L.t("map_screen.lineup"), "", 18),
			L.t("map_screen.lineup_unseen"), 13, SUB_COLOR)
		unseen.name = "UnseenLine"
		info_box.add_child(unseen)

		var master_id: String = String(contract.get("master_gear", ""))
		if master_id != "":
			info_box.add_child(Icons.short_line(Grades.item_chip(master_id, 20), L.t("icons.win_prefix") + L.t("icons.win_master"),
				L.t("icons.win_master_tip", { "item_name": Equipment.item_name(master_id), "effects": L.t("icons.sep").join(Equipment.effects(master_id)) }), 13, Grades.color(Grades.MASTER), "MasterLine"))

	if kind != WorldMap.BOSS and Contracts.grace_line(Run.act, int(node.get("row", -1))) != "":
		var grace_label:= UI.make_label(Contracts.grace_line(Run.act, int(node["row"])), 13)
		grace_label.name = "GraceLine"
		grace_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		grace_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		grace_label.add_theme_color_override("font_color", SUB_COLOR)
		info_box.add_child(grace_label)

	var trait_entry: Array = Contracts.faction_trait(contract.get("faction", "")) if kind != WorldMap.BOSS else []
	if not trait_entry.is_empty():
		var trait_line:= Icons.line(Icons.chip(trait_entry[0], L.t("map_screen.faction_trait"), "", 20), L.t("map_screen.faction_line", { "faction": EnemyTypes.faction_name(contract["faction"]), "trait": trait_entry[1], "trade": L.t("map_screen.wide_space") + Contracts.trade_drop_text(contract["faction"]) if Contracts.trade_drop_text(contract["faction"]) != "" else "" }), 13, GOLD_COLOR)
		trait_line.name = "FactionTraitLine"

		trait_line.mouse_filter = Control.MOUSE_FILTER_STOP
		if Admin.new_ui():
			trait_line.queue_free()
			_faction_block(contract["faction"], trait_entry[1])
		else:
			info_box.add_child(trait_line)

		var kind_ids: Array = contract.get("encounter", [])
		if kind_ids.is_empty():
			kind_ids = EnemyTypes.faction_pool(contract["faction"])
		var common: Array = EnemyTypes.common_kinds(kind_ids)
		if not common.is_empty():
			var kind_names:= PackedStringArray(common.map(func(kind): return EnemyTypes.kind_name(kind)))
			var kind_lines:= PackedStringArray(common.map(func(kind): return L.t("enemy.kind.line", { "name": EnemyTypes.kind_name(kind), "text": EnemyTypes.kind_text(kind) })))
			var kind_line:= Icons.short_line(Icons.chip("skull", Glossary.shown_word("敵の型"), "", 20), L.t("enemy.kind.common", { "kinds": L.t("enemy.sep.dot").join(kind_names) }),
				"\n" \
		.join(kind_lines), 13, CombatantView.KIND_COLOR, "EnemyKindsLine")
			# 敵の型の行（「群れが多い」など）は出さない
			kind_line.queue_free()

		var spoil_faction: String = contract["faction"]
		# 代金が「48＋45（解体）」に出ている時は、同じ事をくり返さない
		var guess: Dictionary = FactionSpoils.estimate(contract) if near and Admin.new_ui() else {}
		if FactionSpoils.line_of(spoil_faction) != "" and int(guess.get("butcher", 0)) + int(guess.get("trophy", 0)) + int(guess.get("grave", 0)) <= 0:
			var spoil_line:= Icons.line(Icons.chip(FactionSpoils.ICONS[spoil_faction], FactionSpoils.spoil_name(spoil_faction), FactionSpoils.detail(spoil_faction), 20),
				L.t("map_screen.win_prefix") + FactionSpoils.line_of(spoil_faction), 13, GOLD_COLOR)
			spoil_line.name = "FactionSpoilLine"
			spoil_line.tooltip_text = FactionSpoils.detail(spoil_faction)
			info_box.add_child(spoil_line)
	if node.get("pursuer", false):
		_add_info_text(L.t("map_screen.pursuer"), 14, GOLD_COLOR)

	var quest:= Quests.on_node(node)
	var bounty:= Bounties.on_node(node)
	if not quest.is_empty():
		var quest_line:= Icons.line(Icons.chip(Quests.ICONS[quest["kind"]], Quests.kind_name(quest["kind"]), "", 20), Quests.line_of(quest), 14, Quests.color_of(quest["kind"]))
		quest_line.name = "BountyLine"
		quest_line.tooltip_text = Quests.node_tip(quest)
		info_box.add_child(quest_line)
	elif not bounty.is_empty():
		var bounty_line:= Icons.line(Icons.chip(Bounties.ICON, L.t("map_screen.bounty_word"), "", 20), Bounties.line_of(bounty), 14, Bounties.COLOR)
		bounty_line.name = "BountyLine"
		info_box.add_child(bounty_line)

	if node.get("kind", "") == WorldMap.TOWN and Quests.guards_waiting(node):
		_add_info_text(L.t("map_screen.guards_waiting"), 14, Quests.DIRTY_COLOR)
	if node.get("kind", "") == WorldMap.TOWN and Quests.barred(node):
		_add_info_text(L.t("map_screen.town_barred"), 14, Quests.DIRTY_COLOR)

	_add_route_lines(node)
	if Omens.glows(node):
		var stir:= Icons.line(Omens.chip(20), Omens.stir(), 14, Omens.COLOR)
		stir.name = "OmenLine"
		info_box.add_child(stir)

	if near and kind != WorldMap.BOSS and contract.get("faction", "") == "cult" and Origins.stat(Run.origin, "cult_pass", 0) > 0:
		var pass_button:= UI.make_button(L.t("map_screen.pass"), hover_sound)
		pass_button.name = "CultPass"
		pass_button.add_theme_font_size_override("font_size", UI.fs(14))
		pass_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pass_button.pressed.connect(pass_through.bind(node))
		info_box.add_child(pass_button)





func _add_route_lines(node: Dictionary) -> void:

	for warn in Quests.lost_by(node):
		var warn_line:= Icons.line(Icons.chip("quest_courier", L.t("map_screen.quest_lost_word"), "", 18), warn, 13, Quests.DIRTY_COLOR)
		warn_line.name = "QuestLostLine"
		info_box.add_child(warn_line)

	for warn in Quests.need_way_by(node):
		var way_warn:= Icons.line(Icons.chip("quest_courier", L.t("map_screen.quest_lost_word"), "", 18), warn, 13, QUEST_WAY_COLOR)
		way_warn.name = "QuestWayLine"
		info_box.add_child(way_warn)

	if WorldMap.can_shortcut(node):
		var way_line:= Icons.line(Icons.chip("shortcut", L.t("glossary.shortcut.name"), "", 20), L.t("map_screen.shortcut_node", { "left": WorldMap.shortcuts_after() }), 13, SHORTCUT_COLOR)
		way_line.name = "ShortcutLine"
		way_line.tooltip_text = L.t("glossary.shortcut.text", { "max": WorldMap.SHORTCUT_MAX })
		info_box.add_child(way_line)



func _tile_width(count: int) -> int:
	var room: float = info_box.get_parent().size.x - 14.0 if info_box != null and info_box.get_parent().size.x > 100.0 else 340.0
	return clampi(floori((room - 4.0 * (count - 1)) / maxi(count, 1)), 52, 112)


func _clear_info() -> void:
	for child in info_box.get_children():
		info_box.remove_child(child)
		child.queue_free()


func _add_info_text(text: String, font_size: int = 14, color: Color = Color.WHITE) -> void:
	var label:= UI.make_label(text, font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	info_box.add_child(label)



func _make_info_panel(parent: Control) -> VBoxContainer:
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.set_corner_radius_all(10)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)


	var stack:= Control.new()
	stack.clip_contents = true
	panel.add_child(stack)
	var scroll:= ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stack.add_child(scroll)
	var box:= VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)
	var mark:= UI.make_label(L.t("map_screen.more"), 12)
	mark.name = "MoreMark"
	mark.add_theme_color_override("font_color", GOLD_COLOR)
	mark.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	mark.grow_horizontal = Control.GROW_DIRECTION_BOTH
	mark.grow_vertical = Control.GROW_DIRECTION_BEGIN
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.hide()
	stack.add_child(mark)
	var bar:= scroll.get_v_scroll_bar()
	var refresh:= func():


		var more: bool = box.get_combined_minimum_size().y > stack.size.y + 1.0
		scroll.offset_bottom = -MORE_MARK_ROOM if more else 0.0
		mark.visible = more and scroll.scroll_vertical < bar.max_value - bar.page - 4.0
	bar.changed.connect(refresh)
	box.minimum_size_changed.connect(refresh)
	stack.resized.connect(refresh)
	bar.value_changed.connect(func(_value): refresh.call())
	return box



func _draw_lines() -> void:
	if Admin.new_ui():
		_draw_round_lines()
		return
	var rows: Array = Run.map["rows"]
	var options:= WorldMap.options()
	var current:= WorldMap.current()

	var source:= glow_source()
	var glowing: Array = next_of(source) if not source.is_empty() else []
	for target in glowing:
		for grow in [7.0, 4.0]:
			var halo:= Rect2(node_center(target) - NODE_SIZE / 2 - Vector2(grow, grow), NODE_SIZE + Vector2(grow, grow) * 2)
			area.draw_rect(halo, Color(NEXT_GLOW, 0.22), true)

	for target in WorldMap.shortcut_options():
		for grow in [8.0, 4.0]:
			var halo:= Rect2(node_center(target) - NODE_SIZE / 2 - Vector2(grow, grow), NODE_SIZE + Vector2(grow, grow) * 2)
			area.draw_rect(halo, Color(SHORTCUT_COLOR, 0.16), true)

	var on_route: bool = not route.is_empty()
	if on_route:
		for key in route["nodes"]:
			var spot: Dictionary = _route_node(key)
			if spot.is_empty():
				continue
			var halo:= Rect2(node_center(spot) - NODE_SIZE / 2 - Vector2(6, 6), NODE_SIZE + Vector2(12, 12))
			area.draw_rect(halo, Color(ROUTE_COLOR, 0.1), true)
			area.draw_rect(halo, Color(ROUTE_COLOR, 0.85), false, 3.0)

		for pair in route["way_edges"]:
			var a: Dictionary = _route_node(pair[0])
			var b: Dictionary = _route_node(pair[1])
			if not a.is_empty() and not b.is_empty():
				area.draw_dashed_line(node_center(a) + Vector2(0, -NODE_SIZE.y / 2 - 3), node_center(b) + Vector2(0, NODE_SIZE.y / 2 + 3), SHORTCUT_COLOR, 4.0, 10.0, true)
	for row in rows.size():
		for node in rows[row]:
			var targets:= []
			if row == rows.size() - 1:
				targets.append(Run.map["boss"])
			else:
				for col in node["next"]:
					targets.append(rows[row + 1][col])
			for target in targets:
				var walked: bool = [node["row"], node["col"]] in Run.map_path and [target["row"], target["col"]] in Run.map_path
				var open: bool = node == current and target in options
				var color:= GOLD_COLOR if walked else (Color(0.8, 0.9, 1.0) if open else Color(0.4, 0.42, 0.5))

				var lit: bool = not source.is_empty() and node == source and target in glowing
				if lit and not walked:
					color = NEXT_GLOW

				if on_route:
					lit = [route_key(node), route_key(target)] in route["edges"]
					open = false
					if lit:
						color = ROUTE_COLOR
					elif not walked:
						color = Color(color, 0.25)


				var shift: float = clampf((node_center(target).x - node_center(node).x) * 0.22, -NODE_SIZE.x / 2 + 14, NODE_SIZE.x / 2 - 14)
				var from:= node_center(node) + Vector2(shift, -NODE_SIZE.y / 2 - 3)
				var to:= node_center(target) + Vector2(-shift, NODE_SIZE.y / 2 + 3)
				area.draw_line(from, to, color, 4.0 if walked or open or lit else 2.0, true)
				area.draw_circle(from, 4.0, color)
				area.draw_circle(to, 4.0, color)




func _map_view_width() -> float:
	var view_x: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	return view_x - 32.0 - 12.0 - RIGHT_WIDTH



var _drag_from:= Vector2.ZERO
var _drag_scroll:= Vector2.ZERO
var _dragging:= false
const DRAG_START:= 12.0

func _on_map_drag(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag_from = event.global_position
			_drag_scroll = Vector2(map_scroll.scroll_horizontal, map_scroll.scroll_vertical)
			_dragging = false
		else:

			if not _dragging and not pinned.is_empty():
				unpin()
			_dragging = false
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		var moved: Vector2 = event.global_position - _drag_from
		if _dragging or moved.length() > DRAG_START:
			_dragging = true
			map_scroll.scroll_horizontal = int(_drag_scroll.x - moved.x)
			map_scroll.scroll_vertical = int(_drag_scroll.y - moved.y)


func _scroll_to_here() -> void:
	var here:= WorldMap.current()
	var focus:= Vector2(AREA.x / 2, AREA.y) if here.is_empty() else node_center(here) - Vector2(0, ROW_STEP * 0.8)
	var window: Vector2 = map_scroll.size if map_scroll.size.x > 10.0 else Vector2(_map_view_width(), 600.0)
	map_scroll.scroll_horizontal = int(focus.x - window.x / 2)
	map_scroll.scroll_vertical = int(focus.y - window.y / 2)


func _refresh() -> void:
	_fill_status()

	Guide.watch_map(self)
	var options:= WorldMap.options()
	var way_options:= WorldMap.shortcut_options()
	var current:= WorldMap.current()
	for node in node_buttons:
		var button: Button = node_buttons[node]
		var color: Color = WorldMap.KIND_COLORS[node["kind"]]
		var visited: bool = [node["row"], node["col"]] in Run.map_path
		var open: bool = node in options
		if Admin.new_ui():
			_tint_round(button, node, open, visited, not open and node in way_options, node == current)
			continue

		var by_way: bool = not open and node in way_options
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(color, 0.35 if open else (0.26 if by_way else 0.18))
		style.border_color = GOLD_COLOR if node == current else (Color.WHITE if open else (SHORTCUT_COLOR if by_way else color))
		style.set_border_width_all(4 if node == current else (3 if open else (2 if by_way else 1)))
		style.set_corner_radius_all(8)

		if ICON_ON_TOP:
			style.content_margin_left = 4
			style.content_margin_right = 4

			style.content_margin_top = 4 if node == current else ICON_TOP + ICON_WIDTH + 1
			if button.get_node_or_null("KindIcon") != null:
				button.get_node("KindIcon").visible = node != current
			style.content_margin_bottom = 4 if node == current or button.get_node_or_null("Skulls") == null else SKULL_ROOM
		for state in ["normal", "hover", "pressed"]:
			button.add_theme_stylebox_override(state, style)
		button.add_theme_color_override("font_color", GOLD_COLOR if rare_event(node) else Color.WHITE)

		button.modulate.a = 1.0 if open or visited or by_way else DIM
		if node == current:
			button.text = String(button.get_meta("name_line", button.text.split("\n")[0])) + L.t("map_screen.here_short" if lane_map() else "map_screen.here")
			if lane_map():
				_fit_node_text(button)

			var here_skulls:= button.get_node_or_null("Skulls")
			if here_skulls != null:
				here_skulls.hide()

			var here_trait:= button.get_node_or_null("FactionTrait")
			if here_trait != null and lane_map():
				here_trait.hide()
	area.queue_redraw()

	if current.is_empty():
		_show_resting()
	else:
		_show_node(current)




var shortcut_confirm: ColorRect



func ask_shortcut(node: Dictionary) -> void:
	close_shortcut()
	Sfx.play("open")
	picked = [node["row"], node["col"]]
	pinned = picked.duplicate()
	_show_pinned(node)
	_mark_picked()
	shortcut_confirm = ColorRect.new()
	shortcut_confirm.name = "ShortcutConfirm"
	shortcut_confirm.color = Color(0, 0, 0, 0.7)
	shortcut_confirm.set_anchors_preset(Control.PRESET_FULL_RECT)
	shortcut_confirm.z_index = 55
	add_child(shortcut_confirm)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shortcut_confirm.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = SHORTCUT_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(Icons.line(Icons.chip("shortcut", L.t("glossary.shortcut.name"), "", 32), L.t("map_screen.shortcut_head", { "left": Run.shortcuts }), 24, SHORTCUT_COLOR))
	var body:= UI.make_label(L.t("map_screen.shortcut_body", { "place": WorldMap.describe(node), "now": Run.shortcuts, "after": WorldMap.shortcuts_after() }), 16)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 560
	box.add_child(body)
	for warn in Quests.lost_by(node):
		var warn_label:= UI.make_label(warn, 15)
		warn_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warn_label.custom_minimum_size.x = 560
		warn_label.add_theme_color_override("font_color", Quests.DIRTY_COLOR)
		box.add_child(warn_label)
	for warn in Quests.need_way_by(node):
		var way_label:= UI.make_label(warn, 15)
		way_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		way_label.custom_minimum_size.x = 560
		way_label.add_theme_color_override("font_color", QUEST_WAY_COLOR)
		box.add_child(way_label)
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	box.add_child(buttons)
	var no:= UI.make_button(L.t("map_screen.cancel"), hover_sound)
	no.name = "ShortcutNo"
	no.custom_minimum_size = Vector2(180, 46)
	no.pressed.connect(close_shortcut)
	buttons.add_child(no)
	var yes:= UI.make_button(L.t("map_screen.shortcut_yes"), hover_sound)
	yes.name = "ShortcutYes"
	yes.custom_minimum_size = Vector2(220, 46)
	yes.pressed.connect(take_shortcut.bind(node))
	buttons.add_child(yes)



func take_shortcut(node: Dictionary) -> void:
	close_shortcut()
	go(node, true)


func close_shortcut() -> void:
	if shortcut_confirm != null and is_instance_valid(shortcut_confirm):
		shortcut_confirm.queue_free()
	shortcut_confirm = null




var quest_confirm: ColorRect



func ask_cancel_quest(id: int) -> void:
	if view_only:
		return
	var entry:= Quests.find(id)
	if entry.is_empty():
		return
	close_cancel_quest()
	Sfx.play("open")
	quest_confirm = ColorRect.new()
	quest_confirm.name = "QuestCancelConfirm"
	quest_confirm.color = Color(0, 0, 0, 0.75)
	quest_confirm.set_anchors_preset(Control.PRESET_FULL_RECT)
	quest_confirm.z_index = 55
	add_child(quest_confirm)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	quest_confirm.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Quests.DIRTY_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var head:= UI.make_label(L.t("map_screen.cancel_quest"), 24)
	head.add_theme_color_override("font_color", Quests.DIRTY_COLOR)
	box.add_child(head)
	var body:= UI.make_label(Quests.cancel_text(entry), 16)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 600
	box.add_child(body)
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	box.add_child(buttons)
	var no:= UI.make_button(L.t("map_screen.keep_quest"), hover_sound)
	no.custom_minimum_size = Vector2(180, 46)
	no.pressed.connect(close_cancel_quest)
	buttons.add_child(no)
	var yes:= UI.make_button(L.t("map_screen.drop_quest"), hover_sound)
	yes.name = "QuestCancelYes"
	yes.custom_minimum_size = Vector2(180, 46)
	yes.pressed.connect(cancel_quest.bind(id))
	buttons.add_child(yes)


func close_cancel_quest() -> void:
	if quest_confirm != null and is_instance_valid(quest_confirm):
		quest_confirm.queue_free()
	quest_confirm = null


func cancel_quest(id: int) -> void:
	close_cancel_quest()
	var text:= Quests.cancel(id)
	if text == "":
		return
	Sfx.play("close")
	SaveGame.save("map")

	get_tree().reload_current_scene()


# いちばん下（今いる所から近い）の、ドクロ1つの戦いのマス
func _easiest_node_button() -> Control:
	# 今すぐ進めるマスの中から、ドクロのいちばん少ないマスを選ぶ（台詞の枠に隠れないマスを先に）
	var best: Control = null
	var best_score:= 1 << 30
	for node in node_buttons:
		var button: Control = node_buttons[node]
		if not is_instance_valid(button) or not button.is_visible_in_tree() or not WorldMap.can_go(node):
			continue
		var skulls: int = int(node.get("contract", {}).get("skulls", 0))
		if skulls <= 0:
			continue
		var score: int = skulls * 10
		if button.get_global_rect().end.y > get_viewport_rect().size.y - 170.0:
			score += 5
		if score < best_score:
			best_score = score
			best = button
	return best


# 最初の地図で、古株がロッテから案内を引き継ぐ
func _elder_intro() -> void:
	var lines_left: Array = Array(L.t("map_screen.elder_intro").split("／"))
	var layer:= Control.new()
	layer.name = "ElderIntro"
	layer.z_index = 90
	var hidden_guide: Array = []
	var hide_guide:= func() -> void:
		for name in [Guide.BUBBLE, Guide.GLOW, Guide.HINT]:
			var node:= find_child(name, true, false)
			if node is CanvasItem and node.visible:
				node.hide()
				hidden_guide.append(node)
	get_tree().process_frame.connect(hide_guide)
	add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim:= ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	layer.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var face:= TextureRect.new()
	face.texture = load(Guide.PICTURE)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(layer, face, 40, 270, 270, 324)
	var said:= UI2.dialog(layer, 32, 720 - 28 - 132, 1280 - 64, 132, L.t(Guide.SPEAKER), String(lines_left.pop_front()), 20)
	var skull_hold:= {}
	dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			Sfx.play("tab")
			if lines_left.is_empty():
				get_tree().process_frame.disconnect(hide_guide)
				for node in hidden_guide:
					if is_instance_valid(node):
						node.show()
				layer.queue_free()
				return
			if is_instance_valid(skull_hold.get("mark")):
				skull_hold["mark"].queue_free()
			var next_line:= String(lines_left.pop_front())
			said.text = UI2.lines(next_line)
			# 説明の途中では光らせない（マスを光らせるのは、古株の話が終わってからの案内）
			pass)


# 町・村の説明（12/16）：名物（ここで安く買える物）と、欲しいもの（ここが高く買う物）
static func town_brief(node: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var local:= Trade.local_good(node)
	if local != "":
		lines.append(L.t("map_screen.town.specialty_line", { "name": Trade.good_name(local), "price": Trade.base_price(local) }))
	# 町にある施設（難しさ 19 では鍛冶屋か修練場のどちらかが無い）
	var places: PackedStringArray = []
	for one in [["tavern", "camp.store.tavern"], ["arms", "camp.street.arms"], ["goods", "camp.street.goods"], ["heal", "camp.store.heal"], ["dojo", "camp.store.dojo"], ["smith", "camp.store.smith"]]:
		if Market.town_lacks(node) != one[0]:
			places.append(L.t(one[1]))
	lines.append(L.t("map_screen.town.places_line", { "names": L.t("fitting.sep.dot").join(places) }))
	var wanted:= town_wants(node)
	if not wanted.is_empty():
		lines.append(L.t("map_screen.town.wants_line", { "names": L.t("fitting.sep.dot").join(wanted) }))
	return lines


static func town_wants(node: Dictionary) -> PackedStringArray:
	var wanted: PackedStringArray = []
	for id in Trade.wants_of(node):
		wanted.append(Trade.good_name(id))
	if node.has("premium"):
		wanted.append(Market.premium_name(node["premium"]))
	return wanted


func _town_info(node: Dictionary) -> void:
	var head:= Icons.line(Icons.chip("map_town", WorldMap.kind_name(WorldMap.TOWN), "", 30), Trade.town_name(node), 20)
	head.name = "TownTitle"
	info_box.add_child(head)
	var grid:= GridContainer.new()
	grid.name = "TownTrade"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 10)
	info_box.add_child(grid)
	var local:= Trade.local_good(node)
	if local != "":
		var key:= UI.make_label(L.t("map_screen.town.specialty"), 17)
		key.add_theme_color_override("font_color", GOLD_COLOR)
		grid.add_child(key)
		var value:= HBoxContainer.new()
		value.add_theme_constant_override("separation", 8)
		value.add_child(UI.make_label(Trade.good_name(local), 18))
		value.add_child(Icons.number("gold", L.t("camp.purse"), str(Trade.base_price(local)), "", 18, 16, Color.WHITE))
		grid.add_child(value)
	var wanted:= town_wants(node)
	if not wanted.is_empty():
		var key:= UI.make_label(L.t("map_screen.town.wants"), 17)
		key.add_theme_color_override("font_color", GOLD_COLOR)
		grid.add_child(key)
		var value:= VBoxContainer.new()
		value.add_theme_constant_override("separation", 2)
		var names:= UI.make_label(L.t("fitting.sep.dot").join(wanted), 18)
		names.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		names.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		names.custom_minimum_size.x = 230
		value.add_child(names)
		var note:= UI.make_label(L.t("map_screen.town.sells_high"), 14)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		note.add_theme_color_override("font_color", SUB_COLOR)
		value.add_child(note)
		grid.add_child(value)



# ---------------------------------------------------------------- 新しい画面：丸い印の地図
# 行き先は暗い丸＋細い輪の中にアイコン、下に危なさのどくろ札と名前。今いる所は金の輪＋「今ここ」。道は点線

const ROUND_R:= 30.0
const FACTION_FACES:= { "human": "kg_footman", "kingdom": "kg_footman", "bandit": "brigand", "north": "huscarl", "cult": "dr_cultist",
	"beast": "wolf", "greenskin": "orc", "undead": "skeleton", "black_banner": "bb_soldier", "dragon": "dr_wyvern", "serpent": "sp_head", "mirror": "mr_merc" }
const SKULL_COLORS:= [Color(0.95, 0.93, 0.88), Color(0.95, 0.93, 0.88), Color(1.0, 0.62, 0.25), Color(0.95, 0.3, 0.25)]


func round_center(node: Dictionary) -> Vector2:
	return node_center(node) + Vector2(0, -NODE_SIZE.y / 2 + 4 + ROUND_R)


static func faction_face(faction: String) -> Texture2D:
	var id: String = FACTION_FACES.get(faction, "")
	if id == "" or not EnemyTypes.TYPES.has(id):
		return null
	return load(EnemyTypes.TYPES[id]["image"])


func _skull_count(node: Dictionary) -> int:
	return int(node.get("contract", {}).get("skulls", 0)) if node["kind"] in WorldMap.COMBAT else 0


func _round_node(button: Button, node: Dictionary) -> void:
	var name_line: String = String(button.get_meta("name_line", button.text.split("\n")[0]))
	button.text = ""
	button.icon = null
	button.flat = true
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	for old_name in ["KindIcon", "Skulls", "FactionTrait"]:
		var old: Node = button.get_node_or_null(old_name)
		if old != null:
			old.queue_free()
	for child in button.get_children():
		if child is HBoxContainer and child.name.begins_with("@"):
			child.queue_free()
	var kind: String = node["kind"]
	var skulls: int = _skull_count(node)
	var round:= Control.new()
	round.name = "Round"
	round.mouse_filter = Control.MOUSE_FILTER_IGNORE
	round.position = Vector2(NODE_SIZE.x / 2 - ROUND_R, 4)
	round.size = Vector2(ROUND_R * 2, ROUND_R * 2)
	round.set_meta("ring", Color(0.6, 0.56, 0.5))
	round.set_meta("glow", false)
	round.draw.connect(func():
		var c:= Vector2(ROUND_R, ROUND_R)
		var ring: Color = round.get_meta("ring")
		if skulls >= 3:
			for k in 3:
				round.draw_circle(c, ROUND_R + 9 - k * 3, Color(0.9, 0.2, 0.15, 0.12))
		var chosen: bool = round.get_meta("glow")
		if chosen:
			# 選んでいるマス：太い金の光の輪と、外側の二重線
			for k in 6:
				round.draw_circle(c, ROUND_R + 24 - k * 4, Color(1, 0.8, 0.3, 0.16))
			round.draw_arc(c, ROUND_R + 9, 0, TAU, 64, Color(1, 0.86, 0.4), 3.0, true)
		round.draw_circle(c, ROUND_R, Color(0.11, 0.09, 0.08, 0.96))
		round.draw_arc(c, ROUND_R - 1, 0, TAU, 48, Color(1, 0.86, 0.42) if chosen else ring, 4.5 if chosen else 2.5, true))
	button.add_child(round)
	button.move_child(round, 0)
	var face: Texture2D = null
	if kind in WorldMap.COMBAT and kind != WorldMap.BOSS:
		face = faction_face(String(node.get("contract", {}).get("faction", "")))
	if face != null:
		var clip:= Control.new()
		clip.clip_contents = true
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip.position = Vector2(ROUND_R * 0.32, ROUND_R * 0.3)
		clip.size = Vector2(ROUND_R * 1.36, ROUND_R * 1.4)
		round.add_child(clip)
		var pic:= TextureRect.new()
		pic.texture = face
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.position = Vector2(-ROUND_R * 0.4, -ROUND_R * 0.12)
		pic.size = Vector2(ROUND_R * 2.16, ROUND_R * 2.3)
		clip.add_child(pic)
	else:
		var icon:= TextureRect.new()
		icon.texture = Icons.texture("map_" + kind)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(ROUND_R * 0.42, ROUND_R * 0.42)
		icon.size = Vector2(ROUND_R * 1.16, ROUND_R * 1.16)
		if rare_event(node):
			icon.modulate = GOLD_COLOR
		round.add_child(icon)
	var label_y: float = 8 + ROUND_R * 2
	if skulls > 0:
		var plate:= PanelContainer.new()
		plate.name = "SkullPlate"
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tint: Color = SKULL_COLORS[clampi(skulls, 0, 3)]
		var box:= StyleBoxFlat.new()
		box.bg_color = Color(0.1, 0.08, 0.07, 0.95)
		box.border_color = tint
		box.set_border_width_all(1)
		box.set_corner_radius_all(9)
		box.content_margin_left = 6
		box.content_margin_right = 6
		plate.add_theme_stylebox_override("panel", box)
		var row:= Icons.skulls(skulls, 16)
		row.modulate = tint
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.add_child(row)
		button.add_child(plate)
		plate.reset_size()
		plate.position = Vector2(NODE_SIZE.x / 2 - plate.size.x / 2, ROUND_R * 2 - 4)
		label_y = ROUND_R * 2 + plate.size.y - 2
	var name_label:= Label.new()
	name_label.name = "RoundName"
	name_label.text = name_line
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	name_label.add_theme_font_size_override("font_size", 16)
	name_label.add_theme_color_override("font_color", GOLD_COLOR if rare_event(node) else Color(0.92, 0.88, 0.8))
	name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	name_label.add_theme_constant_override("outline_size", 4)
	UI.use_title_font(name_label)
	name_label.position = Vector2(-10, label_y)
	name_label.size = Vector2(NODE_SIZE.x + 20, 24)
	button.add_child(name_label)
	var here:= Label.new()
	here.name = "HereMark"
	here.text = L.t("map_screen.here_word")
	here.visible = false
	here.mouse_filter = Control.MOUSE_FILTER_IGNORE
	here.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	here.add_theme_font_size_override("font_size", 15)
	here.add_theme_color_override("font_color", GOLD_COLOR)
	here.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	here.add_theme_constant_override("outline_size", 4)
	# 道の点線が字に重なるので、黒い下地を敷く
	var plate:= StyleBoxFlat.new()
	plate.bg_color = Color(0.06, 0.05, 0.04, 0.92)
	plate.set_corner_radius_all(6)
	here.add_theme_stylebox_override("normal", plate)
	here.position = Vector2(NODE_SIZE.x / 2 - 34, -20)
	here.size = Vector2(68, 22)
	button.add_child(here)
	button.mouse_entered.connect(func(): name_label.add_theme_color_override("font_color", GOLD_COLOR))
	button.mouse_exited.connect(func(): name_label.add_theme_color_override("font_color", GOLD_COLOR if rare_event(node) or pinned == [node["row"], node["col"]] else Color(0.92, 0.88, 0.8)))


# 今選べる行き先の印は、ゆっくり少しだけ大きくなったり戻ったりをくり返す
const PULSE_SIZE:= 1.09
const PULSE_LOOPS:= 4
const PULSE_TIME:= 0.75

func _pulse(round: Control, on: bool) -> void:
	var old = round.get_meta("pulse") if round.has_meta("pulse") else null
	var running: bool = old is Tween and old.is_valid()
	on = on and CardView.motion_on()
	if on == running:
		return
	if running:
		old.kill()
		round.scale = Vector2.ONE
		return
	round.pivot_offset = round.size / 2.0
	# 数回だけ伸び縮みして止まる（ずっと動かすと、止まっている画面でも描き直しが続いて重くなる）
	var tween:= round.create_tween().set_loops(PULSE_LOOPS)
	tween.tween_property(round, "scale", Vector2.ONE * PULSE_SIZE, PULSE_TIME).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(round, "scale", Vector2.ONE, PULSE_TIME).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	round.set_meta("pulse", tween)


# 何も選んでいない時の右の欄：この地図に出ている印の一覧
const LEGEND_KINDS:= [WorldMap.FIGHT, WorldMap.SKIRMISH, WorldMap.ELITE, WorldMap.EVENT, WorldMap.REST, WorldMap.CHEST]

func _add_legend() -> void:
	if not Admin.new_ui():
		return
	var title:= UI.make_label(L.t("map_screen.legend_marks"), 20)
	UI.use_title_font(title)
	title.name = "LegendTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_color_override("font_color", GOLD_COLOR)
	info_box.add_child(title)
	info_box.add_child(_info_rule())
	var seen:= {}
	for node in node_buttons:
		var combat: bool = node["kind"] in WorldMap.COMBAT
		if node["kind"] == WorldMap.BOSS or WorldMap.fogged(node):
			continue
		var faction: String = String(node.get("contract", {}).get("faction", "")) if combat else ""
		var key: String = faction if faction != "" else String(node["kind"])
		if not seen.has(key):
			seen[key] = [faction_face(faction) if faction != "" else Icons.texture("map_" + key), EnemyTypes.faction_name(faction) if faction != "" else WorldMap.kind_name(key), faction != ""]
	var keys: Array = seen.keys()
	keys.sort_custom(func(a, b): return seen[a][2] and not seen[b][2])
	for key in keys:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var pic:= TextureRect.new()
		pic.texture = seen[key][0]
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(34, 34)
		row.add_child(pic)
		row.add_child(UI.make_label(seen[key][1], 17))
		info_box.add_child(row)
	info_box.add_child(_info_rule())
	var strong:= Icons.skull_label(L.t("map_screen.legend_skull"), 16)
	strong.name = "LegendSkull"
	info_box.add_child(strong)


func _tint_round(button: Button, node: Dictionary, open: bool, visited: bool, by_way: bool, is_current: bool) -> void:
	var round: Control = button.get_node_or_null("Round")
	if round == null:
		return
	var skulls: int = _skull_count(node)
	var ring:= Color(0.55, 0.52, 0.47)
	if is_current:
		ring = GOLD_COLOR
	elif skulls >= 3:
		ring = SKULL_COLORS[3]
	elif open:
		ring = Color(0.98, 0.94, 0.85)
	elif by_way:
		ring = SHORTCUT_COLOR
	round.set_meta("ring", ring)
	round.set_meta("glow", pinned == [node["row"], node["col"]])
	round.queue_redraw()
	_pulse(round, open and not is_current and not view_only)
	var here: Control = button.get_node_or_null("HereMark")
	if here != null:
		here.visible = is_current
	var name_label: Label = button.get_node_or_null("RoundName")
	if name_label != null:
		name_label.add_theme_color_override("font_color", GOLD_COLOR if pinned == [node["row"], node["col"]] or rare_event(node) else Color(0.92, 0.88, 0.8))
		# 名前は、今選べる所だけに出す。先の印は右の「印の見方」か、乗せて確かめる
		name_label.visible = open or by_way or is_current or not node["kind"] in LEGEND_KINDS or Settings.touch_mode()
	button.modulate.a = 1.0 if open or visited or by_way or is_current else (DIM if skulls < 1 else maxf(DIM, 0.7))


func _draw_round_lines() -> void:
	var rows: Array = Run.map["rows"]
	var options:= WorldMap.options()
	var current:= WorldMap.current()
	var faint:= Color(0.86, 0.8, 0.68, 0.8)
	# 段と段の間に、ごくうすい金の横線（地図の幅だけ）
	for row in rows.size():
		if rows[row].is_empty():
			continue
		var y: float = node_center(rows[row][0]).y - NODE_SIZE.y / 2 - (ROW_STEP - NODE_SIZE.y) / 2
		area.draw_line(Vector2(20, y), Vector2(AREA.x - 20, y), Color(GOLD_COLOR, 0.1), 1.0)
	for row in rows.size():
		for node in rows[row]:
			var targets:= []
			if row == rows.size() - 1:
				targets.append(Run.map["boss"])
			else:
				for col in node["next"]:
					targets.append(rows[row + 1][col])
			for target in targets:
				var walked: bool = [node["row"], node["col"]] in Run.map_path and [target["row"], target["col"]] in Run.map_path
				var open: bool = node == current and target in options
				var on_route: bool = not route.is_empty() and [route_key(node), route_key(target)] in route["edges"]
				var color: Color = Color(1.0, 0.86, 0.42) if open or on_route else (Color(GOLD_COLOR, 0.7) if walked else faint)
				var from: Vector2 = round_center(node) + Vector2(0, -ROUND_R - 4)
				var to: Vector2 = node_center(target) + Vector2(0, NODE_SIZE.y / 2 + 2)
				# 1点に集まらないように、端を少しずつ横へずらす（合流・分かれ道が自然に見える）
				var dx: float = to.x - from.x
				from.x += clampf(dx * 0.12, -14.0, 14.0)
				to.x -= clampf(dx * 0.2, -26.0, 26.0)
				# 黒い下地の上に、太い実線（行ける道は明るく太く）
				var width: float = 5.0 if open or on_route else 3.5
				area.draw_dashed_line(from, to, Color(0, 0, 0, 0.75), width + 4.0, 12.0, true)
				area.draw_dashed_line(from, to, color, width, 12.0, true)
				area.draw_circle(from, width * 0.9, color)



# 新しい画面：右の欄は箱をやめ、うすい金の縦線で区切って後ろを暗く。下に「ここへ向かう」と戻るボタン
func _restyle_right(right: VBoxContainer, book_row: HBoxContainer, camp_button: Button, deck_button: Button, ledger_button: Button) -> void:
	for panel in right.get_children():
		if panel is PanelContainer:
			var empty:= StyleBoxEmpty.new()
			empty.set_content_margin_all(8)
			empty.content_margin_left = 20
			panel.add_theme_stylebox_override("panel", empty)
	right.draw.connect(func():
		var h: float = right.size.y
		for k in 12:
			right.draw_rect(Rect2(k * right.size.x / 12.0, 0, right.size.x / 12.0 + 1, h), Color(0, 0, 0, 0.18 + k * 0.035))
		right.draw_line(Vector2(2, 8), Vector2(2, h - 8), Color(GOLD_COLOR, 0.45), 1.0))
	right.resized.connect(right.queue_redraw)
	deck_button.hide()
	ledger_button.hide()
	book_row.remove_child(camp_button)
	var column:= VBoxContainer.new()
	column.name = "MapBottom"
	column.add_theme_constant_override("separation", 12)
	right.add_child(column)
	right.move_child(column, right.get_child_count() - 1)
	map_go = Button.new()
	map_go.name = "MapGo"
	map_go.text = L.t("map_pin.go")
	map_go.focus_mode = Control.FOCUS_NONE
	map_go.custom_minimum_size = Vector2(0, 62)
	map_go.add_theme_font_size_override("font_size", 28)
	UI.use_title_font(map_go)
	map_go.add_theme_color_override("font_color", Color.WHITE)
	map_go.add_theme_color_override("font_hover_color", Color.WHITE)
	map_go.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0, 0.9))
	map_go.add_theme_constant_override("outline_size", 5)
	for state in ["normal", "hover", "pressed", "focus"]:
		var box:= StyleBoxFlat.new()
		box.bg_color = Color(0.72, 0.5, 0.16) if state != "hover" else Color(0.82, 0.6, 0.2)
		box.bg_color = box.bg_color.darkened(0.15) if state == "pressed" else box.bg_color
		box.border_color = Color(1.0, 0.86, 0.45)
		box.set_border_width_all(3)
		box.set_corner_radius_all(8)
		box.shadow_color = Color(1, 0.78, 0.3, 0.35)
		box.shadow_size = 8
		map_go.add_theme_stylebox_override(state, box)
	map_go.hide()
	column.add_child(map_go)
	camp_button.icon = null
	camp_button.custom_minimum_size = Vector2(0, 52)
	camp_button.add_theme_font_size_override("font_size", 22)
	UI.use_title_font(camp_button)
	for state in ["normal", "hover", "pressed", "focus"]:
		camp_button.add_theme_stylebox_override(state, GameFrame.button_style(state if state != "focus" else "normal"))
	column.add_child(camp_button)
	book_row.hide()


func _show_go(node: Dictionary) -> void:
	if map_go == null or view_only:
		return
	var reachable: bool = dev_free or WorldMap.can_go(node)
	map_go.visible = reachable or WorldMap.can_shortcut(node)
	map_go.text = L.t("map_pin.go") if reachable else L.t("map_pin.go_shortcut")
	for connection in map_go.pressed.get_connections():
		map_go.pressed.disconnect(connection["callable"])
	map_go.pressed.connect(decide.bind(node))
	# 初めての遠征の最初の一歩：「ここへ向かう」を金の枠で光らせる
	if is_instance_valid(go_glow):
		go_glow.queue_free()
	if map_go.visible and Guide.active() and not Run.map.is_empty() and int(Run.map_pos[0]) < 0 and not Records.data.get("history", []).size() > 0:
		go_glow = LotteGuide.point_at(self, map_go)


var go_glow: Control = null


# 新しい画面：勢力の性質を1行、その下に「落とす物」と印（1つずつ小さな四角で囲む）。上下にうすい金の線
# 題名：「戦闘（獣 ☠☠）」の「獣」に下線を引き、乗せると勢力の性質が出る
func _faction_title(kind: String, whole: String, faction: String) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon:= Icons.chip("map_" + kind, WorldMap.kind_name(kind), WorldMap.kind_text(kind), 26)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var gap:= Control.new()
	gap.custom_minimum_size.x = 6
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(gap)
	var word: String = EnemyTypes.faction_name(faction)
	var at:= whole.find(word)
	for part in [whole.substr(0, at), word, whole.substr(at + word.length())]:
		if part == "":
			continue
		var piece: Control = Icons.skull_label(part, 16)
		piece.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if part == word:
			piece.name = "FactionWord"
			piece.mouse_filter = Control.MOUSE_FILTER_STOP
			piece.mouse_default_cursor_shape = Control.CURSOR_HELP
			piece.tooltip_text = word + "\n" + L.t("map_screen.faction_sentence", { "faction": word, "trait": Contracts.faction_trait(faction)[1] })
			(piece as Label).add_theme_color_override("font_color", GOLD_COLOR)
			Glossary.underline(piece)
		row.add_child(piece)
	return row


func _faction_block(faction: String, _trait_text: String) -> void:
	info_box.add_child(_info_rule())
	var drops: Array = Trade.FACTION_DROPS.get(faction, []) if Trade.drops_enabled else []
	if not drops.is_empty():
		var row:= HBoxContainer.new()
		row.name = "FactionDrops"
		row.add_theme_constant_override("separation", 8)
		info_box.add_child(row)
		var head:= UI.make_label(L.t("map_screen.drops_head"), 20)
		head.add_theme_color_override("font_color", Color(0.95, 0.91, 0.82))
		head.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(head)
		for id in drops:
			var frame:= PanelContainer.new()
			var box:= StyleBoxFlat.new()
			box.bg_color = Color(0.08, 0.07, 0.06, 0.95)
			box.border_color = Color(GOLD_COLOR, 0.85)
			box.set_border_width_all(1)
			box.set_corner_radius_all(3)
			box.set_content_margin_all(3)
			frame.add_theme_stylebox_override("panel", box)
			frame.tooltip_text = Trade.good_name(id)
			frame.add_child(Trade.chip(id, 30))
			row.add_child(frame)
	info_box.add_child(_info_rule())


func _info_rule() -> Control:
	var rule:= Control.new()
	rule.custom_minimum_size = Vector2(0, 6)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.draw.connect(func(): rule.draw_line(Vector2(0, 3), Vector2(rule.size.x, 3), Color(GOLD_COLOR, 0.35), 1.0))
	return rule


# 新しい画面：休息地を選んだときの右の欄。名前／今ここ か 何マス先／6つの札（印・名前・効果1行）
func _rest_info(node: Dictionary) -> void:
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	info_box.add_child(head)
	var icon:= TextureRect.new()
	icon.texture = Icons.texture("map_rest")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(40, 40)
	head.add_child(icon)
	var title:= UI.make_label(WorldMap.kind_name(WorldMap.REST), 26)
	UI.use_title_font(title)
	head.add_child(title)
	var here: bool = node == WorldMap.current()
	var steps: int = int(node.get("row", 0)) - int(Run.map_pos[0]) if not Run.map_pos.is_empty() else 0
	var sub_text: String = L.t("map_screen.rest_here", { "n": RestSite.picks() }) if here else L.t("map_screen.rest_ahead", { "n": maxi(steps, 1), "picks": RestSite.picks() })
	var sub:= UI.make_label(sub_text, 16)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sub.add_theme_color_override("font_color", GOLD_COLOR)
	info_box.add_child(sub)
	info_box.add_child(_info_rule())
	for id in RestSite.CHOICES:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_theme_constant_override("margin_top", 0)
		info_box.add_child(row)
		var mark:= TextureRect.new()
		var path: String = RestSite.ICONS[id]
		mark.texture = load("res://images/%s.png" % path) if path.contains("/") else Icons.texture(path)
		mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mark.custom_minimum_size = Vector2(30, 30)
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(mark)
		var words:= VBoxContainer.new()
		words.add_theme_constant_override("separation", 0)
		row.add_child(words)
		var name_label:= UI.make_label(L.t(RestSite.NAMES[id]), 17)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		words.add_child(name_label)
		var line_text: String = RestSite.line(id)
		if id == RestSite.FORAGE:
			line_text = L.t("camp.rest.forage_icons", { "herb": "[img=18]%s[/img]" % Icons.texture("tr_herb").resource_path, "fur": "[img=18]%s[/img]" % Icons.texture("tr_fur").resource_path, "n": RestSite.FORAGE_COUNT })
		var effect:= RichTextLabel.new()
		effect.bbcode_enabled = true
		effect.fit_content = true
		effect.scroll_active = false
		# 長い言葉では2行に折り返す（右で切れていた）
		effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if L.spaced() else TextServer.AUTOWRAP_OFF
		effect.custom_minimum_size.x = 300
		effect.add_theme_font_size_override("normal_font_size", 14)
		effect.add_theme_color_override("default_color", Color(0.78, 0.74, 0.66))
		effect.text = line_text
		words.add_child(effect)
