class_name TopHeader
extends PanelContainer












const Battle:= preload("res://scripts/battle.gd")
const QuestMapPeek:= preload("res://scripts/quest_map_peek.gd")

const HEIGHT:= 32
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const RED:= Color(1.0, 0.5, 0.45)
const LIT_COLOR:= Color(1.0, 0.86, 0.45)
const BAND_COLOR:= Color(0.07, 0.08, 0.11, 0.94)
const REPAIR_LOW_COLOR:= Color(1.0, 0.68, 0.4)

const KINDS:= { "map": "header.kind.map", "camp": "header.kind.camp", "town": "header.kind.town", "rest": "header.kind.rest",
	"event": "header.kind.event", "shop": "header.kind.shop" }

const PARTY_HERE:= ["camp", "town"]
const SMALL_REASON:= "共通のヘッダーの帯の中（帯の高さ 45 に収める。押す所は帯の高さ）"
const GROUP:= &"top_header"


var host: Control

var here:= ""
var hover_sound: AudioStreamPlayer
var left_box: HBoxContainer
var center_box: HBoxContainer
var extra_box: HBoxContainer
var right_box: HBoxContainer

var gold_chip: HBoxContainer
var debt_label: Label
var wage_chip: HBoxContainer
var hp_chip: HBoxContainer
var quest_chip: HBoxContainer
var place_label: Label
var calamity_button: Button
var ledger_button: Button = null


func ledger_here() -> bool:
	return here in ["camp", "town", "rest", "shop"] and Admin.new_ui()
var deck_button: Button
var party_button: Button
var map_button: Button
var options_button: Button

var supply_strip: HFlowContainer
var _seen:= ""
var _wait:= 0.0



static func height() -> int:
	return UI.px(HEIGHT)



static func room(header: Control) -> int:
	if header == null or not is_instance_valid(header):
		return 0
	if header is TopHeader and (header as TopHeader).supply_strip != null and is_instance_valid((header as TopHeader).supply_strip):
		return int((header as TopHeader).supply_strip.offset_bottom) + 4
	return int(header.offset_bottom) + 4



static func attach(parent: Control, host_screen: Control, kind: String, hover: AudioStreamPlayer = null) -> TopHeader:
	if Battle.party.is_empty():
		return null
	var header:= TopHeader.new()
	header.name = "TopHeader"
	header.host = host_screen
	header.here = kind
	header.hover_sound = hover
	header.add_to_group(GROUP)
	var safe:= UI.safe_margins(parent.get_viewport())
	header.set_anchors_preset(Control.PRESET_TOP_WIDE)
	header.offset_left = safe.position.x
	header.offset_right = -safe.size.x
	header.offset_top = safe.position.y
	header.offset_bottom = safe.position.y + height()
	parent.add_child(header)
	header._build()
	header.refresh()

	if parent == host_screen and kind != "event":
		header._make_strip(parent)
	return header



const STRIP_SLOT:= 48
func _make_strip(parent: Control) -> void:
	if Run.supplies.is_empty() and not Omens.shown():
		return
	supply_strip = Supplies.row(24, STRIP_SLOT)
	supply_strip.name = "SupplyRow"
	supply_strip.alignment = FlowContainer.ALIGNMENT_BEGIN
	supply_strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	supply_strip.offset_left = offset_left + 8
	supply_strip.offset_right = offset_right - 8
	supply_strip.offset_top = offset_bottom + 4
	supply_strip.set_meta("seen", str(Run.supplies))
	parent.add_child(supply_strip)
	_size_strip()



func _size_strip() -> void:
	if supply_strip == null:
		return
	var width: float = get_viewport_rect().size.x + supply_strip.offset_right - supply_strip.offset_left
	var used:= 0.0
	var lines:= 1
	var tall:= float(STRIP_SLOT)
	for child in supply_strip.get_children():
		if (child as Node).is_queued_for_deletion():
			continue
		var w: float = (child as Control).get_combined_minimum_size().x
		tall = maxf(tall, (child as Control).get_combined_minimum_size().y)
		if used > 0.0 and used + w > width:
			lines += 1
			used = 0.0
		used += w + Supplies.SLOT_GAP
	supply_strip.offset_bottom = supply_strip.offset_top + lines * (int(tall) + Supplies.SLOT_GAP) - Supplies.SLOT_GAP



static func refresh_all(node: Node) -> void:
	if node == null or not node.is_inside_tree():
		return
	for header in node.get_tree().get_nodes_in_group(GROUP):
		if header is TopHeader and is_instance_valid(header):
			(header as TopHeader).refresh()


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var style:= StyleBoxFlat.new()
	style.bg_color = BAND_COLOR
	style.border_color = Color(0.85, 0.72, 0.35, 0.55)
	style.border_width_bottom = 2
	style.content_margin_left = 8
	style.content_margin_right = 6
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	add_theme_stylebox_override("panel", style)
	clip_contents = true
	var row:= HBoxContainer.new()
	row.name = "HeaderRow"
	row.add_theme_constant_override("separation", 14)
	add_child(row)


	var squeeze:= Control.new()
	squeeze.name = "HeaderSqueeze"
	squeeze.clip_contents = true
	squeeze.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	squeeze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(squeeze)
	var front:= HBoxContainer.new()
	front.name = "HeaderFront"
	front.set_anchors_preset(Control.PRESET_FULL_RECT)
	front.add_theme_constant_override("separation", 14)
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	squeeze.add_child(front)
	left_box = HBoxContainer.new()
	left_box.name = "HeaderLeft"
	left_box.add_theme_constant_override("separation", 12)
	front.add_child(left_box)
	center_box = HBoxContainer.new()
	center_box.name = "HeaderCenter"
	center_box.add_theme_constant_override("separation", 12)
	center_box.alignment = BoxContainer.ALIGNMENT_CENTER
	center_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_box.custom_minimum_size.x = 160
	front.add_child(center_box)
	extra_box = HBoxContainer.new()
	extra_box.name = "HeaderExtra"
	extra_box.add_theme_constant_override("separation", 6)
	row.add_child(extra_box)
	right_box = HBoxContainer.new()
	right_box.name = "HeaderRight"
	right_box.add_theme_constant_override("separation", 4)
	row.add_child(right_box)

	gold_chip = Icons.number("gold", L.t("camp.purse"), "", "", 22, 16, GOLD_COLOR)
	gold_chip.name = "HeaderGold"
	gold_chip.set_meta("purse_note", L.t("header.gold_press"))
	_make_pressable(gold_chip, _open_ledger)
	left_box.add_child(gold_chip)
	debt_label = UI.make_label("", 13)
	debt_label.name = "HeaderDebt"
	debt_label.add_theme_color_override("font_color", Ledger.RED)
	debt_label.mouse_filter = Control.MOUSE_FILTER_STOP
	debt_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	debt_label.clip_text = true
	left_box.add_child(debt_label)
	wage_chip = Icons.number("wage", L.t("map_screen.wage"), "", "", 20, 14, Color(1.0, 0.75, 0.55))
	wage_chip.name = "HeaderWage"
	_make_pressable(wage_chip, _open_ledger)

	wage_chip.mouse_entered.connect(func(): if is_instance_valid(host): Guide.short_of_gold(host, Run.wages_due(), "camp"))
	left_box.add_child(wage_chip)
	hp_chip = Icons.number("hp", L.t("header.hp_title"), "", "", 20, 14)
	hp_chip.name = "HeaderHp"
	_make_pressable(hp_chip, open_party_view)
	left_box.add_child(hp_chip)
	quest_chip = Icons.number("party", L.t("header.quest_title"), "", "", 18, 14, Quests.COLOR)
	quest_chip.name = "HeaderQuests"
	_make_pressable(quest_chip, open_party_view)
	left_box.add_child(quest_chip)

	place_label = UI.make_label("", 15)
	place_label.name = "HeaderPlace"
	place_label.mouse_filter = Control.MOUSE_FILTER_STOP
	place_label.custom_minimum_size.x = 120
	place_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	place_label.size_flags_stretch_ratio = 0.01
	center_box.add_child(place_label)
	calamity_button = _make_button("HeaderCalamity", "", "res://images/ui/calamity.png", _open_calamity)
	calamity_button.flat = true
	center_box.add_child(calamity_button)
	# 12/16：野営では「緑肌 あと14」の代わりに「帳簿」（借金があるときは印に赤い丸）
	if ledger_here():
		ledger_button = _make_button("HeaderLedger", L.t("header.ledger"), Icons.texture("ledger"), _open_ledger)
		ledger_button.flat = true
		center_box.add_child(ledger_button)

	deck_button = _make_button("HeaderDeck", L.t("header.deck"), Icons.texture("deck"), open_deck_view)
	deck_button.tooltip_text = L.t("header.deck_tip")
	right_box.add_child(deck_button)
	party_button = _make_button("HeaderParty", "", Icons.texture("party"), open_party_view)
	right_box.add_child(party_button)
	map_button = _make_button("HeaderMap", L.t("header.map"), Icons.texture("strategist_map") if Icons.texture("strategist_map") != null else Icons.texture("map_fight"), open_map_view)
	right_box.add_child(map_button)
	options_button = _make_button("HeaderOptions", "", "res://images/ui/settings_cog.png", _open_options)
	options_button.tooltip_text = L.t("ui.options.open_button_tip")
	# スマホでも押しやすいよう、歯車は大きく・金色の枠で（帯の高さいっぱい、幅は広め）
	options_button.custom_minimum_size = Vector2(UI.px(64), UI.px(HEIGHT) + 6)
	options_button.size_flags_vertical = Control.SIZE_FILL
	options_button.add_theme_constant_override("icon_max_width", UI.px(30))
	options_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	OptionsMenu.paint_open_button(options_button, 2)
	right_box.add_child(options_button)

	if here in PARTY_HERE:
		_light(party_button, L.t("header.party_here_tip"))
	if here == "map":
		_light(map_button, L.t("header.map_here_tip"))
	elif Endless.active():
		map_button.disabled = true
		map_button.tooltip_text = L.t("header.map_none_tip")



func add_extra(node: Control) -> Control:
	if node == null:
		return null
	extra_box.add_child(node)
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if node is BaseButton:
		node.set_meta(UI.SMALL_OK, SMALL_REASON)
		node.custom_minimum_size = Vector2(maxf(node.custom_minimum_size.x, height() - 4), height() - 4)
		if node is Button:
			var button:= node as Button
			button.add_theme_font_size_override("font_size", maxi(UI.FONT_MIN, mini(button.get_theme_font_size("font_size"), UI.fs(14))))

			if button.text.length() > 4:
				if button.tooltip_text == "":
					button.tooltip_text = button.text
				button.clip_text = true
				button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				button.custom_minimum_size.x = UI.px(90)
	for inner in node.find_children("*", "BaseButton", true, false):
		inner.set_meta(UI.SMALL_OK, SMALL_REASON)
	return node



func refresh() -> void:
	if gold_chip == null:
		return
	Ledger.set_gold(gold_chip)

	var debt:= Ledger.debt_lines()
	debt_label.visible = not debt.is_empty()
	if not debt.is_empty():

		var first: String = debt[0]
		if first == Ledger.depart_line():
			first = Ledger.depart_line(true)
		debt_label.text = first
		debt_label.tooltip_text = "\n".join(debt) + "\n\n" + Ledger.debt_help()
		debt_label.custom_minimum_size.x = minf(debt_label.get_theme_font("font").get_string_size(first, HORIZONTAL_ALIGNMENT_LEFT, -1, debt_label.get_theme_font_size("font_size")).x + 2.0, 250.0)

	var short: bool = not Run.can_pay_wages()
	var left_after: int = Run.gold - Run.interest_due() - Run.wages_due()
	var wage_label:= wage_chip.get_child(1) as Label
	wage_label.text = L.t("header.wage", { "n": Run.wages_due() })
	wage_label.add_theme_color_override("font_color", RED if short else Color(1.0, 0.75, 0.55))
	wage_chip.tooltip_text = L.t("map_screen.wages_tip", { "lines": "\n".join(Run.wage_lines(Battle.party)) }) + "\n\n" + (L.t("map_screen.cant_pay") if short else
		L.t("map_screen.after_pay", { "gold": Run.gold_text(left_after), "debt": L.t("map_screen.in_debt") if left_after < 0 else "" }))
	wage_chip.visible = not Endless.active()

	var hp:= 0
	var hp_max:= 0
	for merc in Battle.party:
		hp += merc.hp
		hp_max += merc.max_hp
	var hurt: bool = Battle.party.any(func(merc): return merc.hp * 2 <= merc.max_hp)
	var hp_label:= hp_chip.get_child(1) as Label
	hp_label.text = "%d / %d" % [hp, hp_max]
	hp_label.add_theme_color_override("font_color", RED if hurt else Color.WHITE)
	var hp_lines: PackedStringArray = [L.t("header.hp_tip")]
	for merc in Battle.party:
		hp_lines.append("%s　%d / %d" % [MercTypes.shown_name(merc.display_name), merc.hp, merc.max_hp])
	hp_chip.tooltip_text = "\n".join(hp_lines)

	var held: Array = Quests.held()
	quest_chip.visible = not held.is_empty() and here not in PARTY_HERE
	if quest_chip.visible:
		(quest_chip.get_child(1) as Label).text = L.t("header.quests", { "n": held.size() })
		quest_chip.tooltip_text = L.t("header.quest_tip", { "n": held.size() })

	var kind_key: String = "header.kind.town" if here == "shop" and Admin.new_ui() else KINDS.get(here, "header.kind.camp")
	var place:= L.t("header.place", { "kind": L.t(kind_key), "place": WorldMap.place_text() if not Run.map.is_empty() else "" })
	if Endless.active():
		place = Endless.title()
	if Run.difficulty > 0:
		place += L.t("header.hardship", { "level": Run.difficulty })
	# 場所が狭いと後ろが「…」で切れるので、先頭に付ける
	if Run.quick:
		# 「野営」「地図」の言葉は画面を見れば分かるので、狭いこの欄では省く
		place = L.t("quick.tag") + (WorldMap.place_text() if not Run.map.is_empty() else place) + (L.t("header.hardship", { "level": Run.difficulty }) if Run.difficulty > 0 else "")
	place_label.text = place
	place_label.tooltip_text = place
	UI.fit_text(place_label, 15, 13)

	calamity_button.visible = not Endless.active() and Run.calamity != "" and not ledger_here()
	if ledger_button != null:
		var dot:= ledger_button.get_node_or_null("DebtDot")
		if Run.gold < 0 and dot == null:
			dot = Control.new()
			dot.name = "DebtDot"
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.position = Vector2(14, 2)
			dot.draw.connect(func(): dot.draw_circle(Vector2(5, 5), 5, RED))
			ledger_button.add_child(dot)
		elif Run.gold >= 0 and dot != null:
			dot.queue_free()
	if calamity_button.visible:
		calamity_button.text = calamity_short()
		calamity_button.tooltip_text = "%s\n%s\n%s" % [Calamities.calamity_name(Run.calamity), calamity_countdown(), L.t("camp.calamity_tip") if _can_open_calamity() else ""]
		calamity_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _can_open_calamity() else Control.CURSOR_ARROW

	party_button.text = L.t("header.party", { "n": Battle.party.size(), "max": Run.max_party() })
	if here not in PARTY_HERE:
		party_button.tooltip_text = L.t("header.party_tip")
	if supply_strip != null and is_instance_valid(supply_strip) and supply_strip.get_meta("seen", "") != str(Run.supplies):
		supply_strip.set_meta("seen", str(Run.supplies))
		Supplies.fill_row(supply_strip, 24)
		_size_strip()
	_seen = _state_key()



func _state_key() -> String:
	var hp:= 0
	for merc in Battle.party:
		hp += merc.hp * 1000 + merc.max_hp
	return "%d|%d|%d|%d|%s|%d|%d|%d|%s" % [Run.gold, Run.wages_due(), hp, Battle.party.size(), str(Run.map_pos), Quests.held().size(), Run.difficulty, Run.interest_due(), str(Run.supplies)]


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.2
	if is_visible_in_tree() and _state_key() != _seen:
		refresh()





static func calamity_short() -> String:
	var whole: String = Calamities.calamity_name(Run.calamity)
	var head: String = whole.get_slice(L.t("camp.calamity_cut"), 0) if whole.contains(L.t("camp.calamity_cut")) else whole
	# 英語は語順が違うので、切り出さずに短い名前を使う
	if L.lang == "en":
		head = { "black_banner": "Black Banner", "green_tide": "Greenskins", "dead_march": "The Dead", "dragon": "Dragon" }.get(Run.calamity, whole)
	var left:= WorldMap.rows_to_boss()
	return L.t("camp.calamity_short_next", { "name": head }) if left <= 1 else L.t("camp.calamity_short", { "name": head, "left": left })


static func calamity_countdown() -> String:
	var boss: String = WorldMap.boss_label()
	var left:= WorldMap.rows_to_boss()
	return L.t("camp.boss_next", { "boss": boss }) if left <= 1 else L.t("camp.boss_left", { "boss": boss, "left": left })


func _can_open_calamity() -> bool:

	return is_instance_valid(host) and host.has_method("_open_calamity") and here in PARTY_HERE


func _open_calamity() -> void:
	if _can_open_calamity():
		host._open_calamity(false)




func _make_button(node_name: String, text: String, icon_source, on_press: Callable) -> Button:
	var button:= Button.new()
	button.name = node_name
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.set_meta(UI.SMALL_OK, SMALL_REASON)
	button.custom_minimum_size = Vector2(0, height() - 4)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", UI.fs(13))
	button.add_theme_constant_override("icon_max_width", UI.px(18))
	button.add_theme_constant_override("h_separation", 4)
	var texture: Texture2D = load(icon_source) if icon_source is String else icon_source
	if texture != null:
		button.icon = texture
	if hover_sound != null:
		button.mouse_entered.connect(hover_sound.play)
	button.pressed.connect(on_press)
	return button



static func _make_pressable_static(chip: Control, on_press: Callable) -> void:
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	chip.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			on_press.call())


func _make_pressable(chip: Control, on_press: Callable) -> void:
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	chip.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			on_press.call())



func _light(button: Button, tip: String) -> void:
	button.disabled = true
	button.tooltip_text = tip
	button.add_theme_color_override("font_disabled_color", LIT_COLOR)
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.36, 0.31, 0.2)
	style.border_color = LIT_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	button.add_theme_stylebox_override("disabled", style)


func _open_ledger() -> void:
	if is_instance_valid(host):
		Ledger.open(host, hover_sound)


func _open_options() -> void:
	if not is_instance_valid(host):
		return
	if host.has_method("open_options"):
		host.open_options()
	else:
		OptionsMenu.open(host, hover_sound)





const VIEWS:= ["DeckView", "PartyPanel", "MapPeek", "MapView"]



func _close_views(keep: String = "") -> bool:
	var closed:= false
	for view_name in VIEWS:
		var old:= host.get_node_or_null(view_name)
		if old != null and view_name != keep:
			host.remove_child(old)
			old.queue_free()
			closed = true
	return closed



func _toggle(view_name: String) -> bool:
	if not is_instance_valid(host):
		return true
	var open_now:= host.get_node_or_null(view_name) != null
	_close_views()
	if open_now:
		Sfx.play("close")
	return open_now



func open_deck_view() -> void:
	if _toggle("DeckView"):
		return
	var overlay:= DeckView.open(host, hover_sound)
	overlay.offset_top = room(self)


func open_party_view() -> void:
	if not _toggle("PartyPanel"):
		open_party(host, hover_sound, room(self))


func open_map_view() -> void:

	# 野営・町・休息地では、「地図を開く」と同じく行き先を選ぶ画面へ進む。
	if here != "map" and is_instance_valid(host) and host.has_method("header_open_map") and host.get_node_or_null("MapView") == null:
		host.header_open_map()
		return
	if here != "map" and not _toggle("MapView") and is_instance_valid(host):
		load("res://scripts/map_screen.gd").open_view(host, room(self))




static func _veil(host: Control, veil_name: String, hover: AudioStreamPlayer, top: int = 0) -> ColorRect:
	var veil:= ColorRect.new()
	veil.name = veil_name
	veil.color = Color(0, 0, 0, 0.72)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.offset_top = top
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.z_index = 40
	veil.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			veil.queue_free())
	host.add_child(veil)
	var close:= Button.new()
	close.name = "Close"
	close.text = L.t("deck.back")
	close.focus_mode = Control.FOCUS_NONE
	close.add_theme_font_size_override("font_size", UI.fs(16))
	if hover != null:
		close.mouse_entered.connect(hover.play)
	close.pressed.connect(veil.queue_free)
	close.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	close.offset_top = 16
	close.offset_right = -16
	veil.add_child(close)
	Sfx.play("open")
	return veil



static func _panel(veil: Control, width: float) -> VBoxContainer:
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_top = UI.PRESS_MIN + 20
	center.offset_bottom = -12
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.add_child(center)
	var panel:= PanelContainer.new()
	panel.name = "Panel"
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.118, 0.092, 0.072, 0.98)
	style.border_color = Color(0.85, 0.72, 0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size.x = width
	center.add_child(panel)
	var outer:= VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	panel.add_child(outer)
	return outer





static func _party_card(merc: Merc, host: Control = null, hover: AudioStreamPlayer = null, veil: Control = null) -> Control:
	var card:= PanelContainer.new()
	card.name = "PartyCard"

	if not Settings.touch_mode():
		card.set_meta("detail", { "kind": "combatant", "who": merc })
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11, 0.95)
	style.border_color = GOLD_COLOR if merc.keystone else Color(0.35, 0.37, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(6)
	card.add_theme_stylebox_override("panel", style)
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	card.add_child(line)
	var face:= TextureRect.new()
	face.texture = merc.image
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(UI.px(64), UI.px(64))
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(face)
	var right:= VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 2)
	line.add_child(right)

	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	right.add_child(head)
	var name_label:= UI.make_label((L.t("camp.keystone_tag") if merc.keystone else "") + merc.called(), 17)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if merc.keystone:
		name_label.add_theme_color_override("font_color", GOLD_COLOR)
	head.add_child(name_label)
	head.add_child(UI.make_job_line(merc.job_name, merc.tier, 14, SUB_COLOR))

	var marks:= Icons.merc_marks(merc, 20)
	var mood_word:= Chatter.word_chip(merc, 13)
	if mood_word != null:
		marks.append(mood_word)
	if not marks.is_empty():
		var marks_row:= Icons.row(marks)
		marks_row.alignment = FlowContainer.ALIGNMENT_BEGIN
		right.add_child(marks_row)

	var numbers:= HFlowContainer.new()
	numbers.add_theme_constant_override("h_separation", 14)
	right.add_child(numbers)
	numbers.add_child(Icons.number("hp", "HP", "%d / %d" % [merc.hp, merc.max_hp], "", 18, 15, RED if merc.hp * 2 <= merc.max_hp else Color.WHITE))
	if merc.max_armor() > 0:
		numbers.add_child(Icons.number("armor", L.t("map_screen.armor"), merc.armor_text(), L.t("map_screen.armor_tip", { "now": merc.armor_now(), "max": merc.max_armor() }), 18, 15,
			REPAIR_LOW_COLOR if merc.lost_armor() > 0 else Color.WHITE))
	numbers.add_child(Icons.number("wage", L.t("map_screen.wage"), str(merc.wage()), L.t("map_screen.wage_tip"), 18, 15, GOLD_COLOR))
	var deck_chip:= Icons.number("deck", L.t("camp.stat.cards"), L.t("camp.stat.card_count", { "count": merc.card_count(), "limit": Merc.CARD_LIMIT }), L.t("camp.stat.cards_tip", { "limit": Merc.CARD_LIMIT }), 18, 15)
	numbers.add_child(deck_chip)

	if host != null:
		deck_chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for part in [deck_chip] + deck_chip.get_children():
			(part as Control).tooltip_text = L.t("camp.stat.cards_tip", { "limit": Merc.CARD_LIMIT }) + "\n" + L.t("header.party_deck_tip")
		_make_pressable_static(deck_chip, func():
			var top: float = veil.offset_top if veil != null else 0.0
			if veil != null:
				veil.queue_free()
			var view:= DeckView.open(host, hover, DeckView.BY_OWNER, merc)
			view.offset_top = top)

	var gear:= HFlowContainer.new()
	gear.add_theme_constant_override("h_separation", 14)
	right.add_child(gear)
	for slot in Equipment.SLOTS:
		var slot_id:= merc.slot_item(slot)
		var chip:= HBoxContainer.new()
		chip.add_theme_constant_override("separation", 4)
		chip.mouse_filter = Control.MOUSE_FILTER_STOP
		var icon:= TextureRect.new()
		icon.texture = Equipment.icon(slot_id) if slot_id != "" else Icons.texture("slot_armor" if slot == Equipment.ARMOR else "slot_weapon")
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(UI.px(22), UI.px(22))
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(icon)
		var gear_label:= UI.make_label(Heirlooms.merc_label(merc, slot) if slot_id != "" else L.t("camp.slot_none." + slot), 15)
		gear_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if slot_id != "":
			Grades.paint(gear_label, Grades.of_item(slot_id))
			chip.tooltip_text = "%s\n%s" % [Heirlooms.merc_label(merc, slot), Equipment.describe(slot_id)]
		else:
			gear_label.add_theme_color_override("font_color", SUB_COLOR)
		chip.add_child(gear_label)
		gear.add_child(chip)
	if merc.technique_card() != null:
		var tech:= UI.make_label(L.t("camp.technique_line", { "card": merc.technique_card().shown_name() }), 15)
		tech.add_theme_color_override("font_color", SUB_COLOR)
		gear.add_child(tech)
	return card


static func open_party(host: Control, hover: AudioStreamPlayer = null, top: int = 0) -> Control:
	var old:= host.get_node_or_null("PartyPanel")
	if old != null:
		old.queue_free()
		return null
	var veil:= _veil(host, "PartyPanel", hover, top)
	var view: Vector2 = host.get_viewport_rect().size
	var outer:= _panel(veil, minf(view.x * 0.9, 1180.0))
	var head:= UI.make_label(L.t("map.party.title", { "n": Battle.party.size(), "max": Run.max_party() }), 22)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_theme_color_override("font_color", GOLD_COLOR)
	outer.add_child(head)
	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = maxf(view.y - top - UI.PRESS_MIN - 120.0, 240.0)
	outer.add_child(scroll)
	var box:= VBoxContainer.new()
	box.name = "PartyBox"
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)

	var short: bool = not Run.can_pay_wages()
	var left_after: int = Run.gold - Run.interest_due() - Run.wages_due()
	var after:= UI.make_label(L.t("map_screen.cant_pay") if short else L.t("map_screen.after_pay", { "gold": Run.gold_text(left_after), "debt": L.t("map_screen.in_debt") if left_after < 0 else "" }), 15)
	after.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	after.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	after.add_theme_color_override("font_color", RED if short or left_after < 0 else Color(0.6, 0.95, 0.6))
	after.visible = not Endless.active()
	box.add_child(after)
	var debt_line:= HFlowContainer.new()
	debt_line.add_theme_constant_override("h_separation", 12)
	box.add_child(debt_line)
	var debt_row:= Ledger.debt_row(15)
	if debt_row != null:
		debt_line.add_child(debt_row)

	var repair_need:= Repair.needed(Battle.party, true)
	if repair_need > 0:
		var repair_label:= Icons.rich_label(L.t("map_screen.repair", { "amount": repair_need }), 15, REPAIR_LOW_COLOR, false, 17)
		repair_label.name = "RepairLine"
		repair_label.mouse_filter = Control.MOUSE_FILTER_STOP
		repair_label.tooltip_text = L.t("map_screen.repair_tip", { "unit": Repair.unit_text(), "act": WorldMap.shown_act(Run.act) + 1 })
		box.add_child(repair_label)

	# 傭兵は 2列に並べて、全員が一目で見えるように
	var members:= GridContainer.new()
	members.name = "PartyRows"
	members.columns = 2 if Battle.party.size() > 1 else 1
	members.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	members.add_theme_constant_override("h_separation", 8)
	members.add_theme_constant_override("v_separation", 6)
	box.add_child(members)
	for merc in Battle.party:
		var one: Control = _party_card(merc, host, hover, veil)
		one.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		members.add_child(one)

	var can_cancel: bool = host.has_method("ask_cancel_quest") and host.has_method("open_party_panel")
	for entry in Quests.held():
		var quest_row:= HBoxContainer.new()
		quest_row.name = "QuestLine_%d" % int(entry["id"])
		quest_row.add_theme_constant_override("separation", 8)
		quest_row.add_child(Icons.chip(Quests.ICONS[entry["kind"]], Quests.kind_name(entry["kind"]), Quests.detail(entry), 18))
		var quest_label:= UI.make_label(Quests.line_of(entry), 15)
		quest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		quest_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		quest_label.custom_minimum_size.x = 200
		quest_label.mouse_filter = Control.MOUSE_FILTER_STOP
		quest_label.tooltip_text = Quests.detail(entry)
		quest_label.add_theme_color_override("font_color", Quests.color_of(entry["kind"]))

		if not Quests.map_spots(entry).is_empty():
			quest_label.tooltip_text += "\n" + L.t("quest.map.row_tip")
			quest_label.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			quest_label.gui_input.connect(func(event: InputEvent):
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					QuestMapPeek.open(host, entry, hover))
		quest_row.add_child(quest_label)
		if can_cancel and not entry.get("cancelled", false):
			var quit:= UI.make_button(L.t("map_screen.cancel"), hover)
			quit.name = "QuestCancel_%d" % int(entry["id"])
			quit.add_theme_font_size_override("font_size", UI.fs(14))
			quit.custom_minimum_size = Vector2(110, UI.PRESS_MIN)
			quit.tooltip_text = Quests.cancel_text(entry)
			quit.pressed.connect(func():
				veil.queue_free()
				host.ask_cancel_quest(int(entry["id"])))
			quest_row.add_child(quit)
		box.add_child(quest_row)
	for badge in Quests.badges():
		var badge_label:= UI.make_label("◆ " + badge[0], 15)
		badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		badge_label.mouse_filter = Control.MOUSE_FILTER_STOP
		badge_label.tooltip_text = badge[1]
		badge_label.add_theme_color_override("font_color", Quests.DIRTY_COLOR)
		box.add_child(badge_label)

	if Events.chain_text() != "":
		var chain_label:= UI.make_label(L.t("map_screen.promise") + Events.chain_text(), 15)
		chain_label.name = "ChainLine"
		chain_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		chain_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		chain_label.add_theme_color_override("font_color", GOLD_COLOR)
		box.add_child(chain_label)

	if Run.treasure_shown():
		var clue_label:= UI.make_label(Run.treasure_line(), 15)
		clue_label.name = "TreasureClues"
		clue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		clue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		clue_label.add_theme_color_override("font_color", GOLD_COLOR)
		clue_label.tooltip_text = L.t("pr.ui.clues_tip")
		clue_label.mouse_filter = Control.MOUSE_FILTER_STOP
		box.add_child(clue_label)
	UI.mark_modal(veil)
	return veil



static func open_map(host: Control, hover: AudioStreamPlayer = null, top: int = 0) -> Control:
	var old:= host.get_node_or_null("MapPeek")
	if old != null:
		old.queue_free()
		return null
	if Run.map.is_empty():
		return null
	var veil:= _veil(host, "MapPeek", hover, top)
	var outer:= _panel(veil, QuestMapPeek.MAP_SIZE.x)
	var title:= UI.make_label(L.t("header.map_peek.title", { "place": WorldMap.place_text() }), 18)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_color_override("font_color", GOLD_COLOR)
	outer.add_child(title)
	var peek = QuestMapPeek.new()
	peek.name = "PeekMap"
	peek.info = {}
	var view: Vector2 = host.get_viewport_rect().size
	peek.custom_minimum_size = Vector2(QuestMapPeek.MAP_SIZE.x, minf(QuestMapPeek.MAP_SIZE.y, view.y - top - UI.PRESS_MIN - 150.0))
	peek.mouse_filter = Control.MOUSE_FILTER_STOP
	peek.setup()
	outer.add_child(peek)
	var note:= UI.make_label(L.t("header.map_peek.note"), 13)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = QuestMapPeek.MAP_SIZE.x
	note.add_theme_color_override("font_color", SUB_COLOR)
	outer.add_child(note)
	UI.mark_modal(veil)
	return veil
