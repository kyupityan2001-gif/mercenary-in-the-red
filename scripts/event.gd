extends Control




const Battle:= preload("res://scripts/battle.gd")
const DetailPopup:= preload("res://scripts/detail_popup.gd")

const MercPick:= preload("res://scripts/merc_pick.gd")
const COST_COLOR:= Color(1.0, 0.5, 0.45)
const REWARD_COLOR:= Color(0.55, 0.9, 0.55)
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)

const RESULT_COLOR:= Color(1.0, 0.92, 0.7)

const PAIR_RATIO:= 0.8
const MAGIC_COLOR:= Color(0.72, 0.5, 0.95)
const CHOICE_SIZE:= Vector2(380, 150)


var context:= {}

var hover_sound: AudioStreamPlayer
var gold_label: HBoxContainer

var party_row: HFlowContainer
var text_label: Label
var choice_row: HFlowContainer
var result_label: Label

var gained_row: HFlowContainer
var continue_button: Button

var pick_box: VBoxContainer
var picking:= -1

var head_row: Control

var notice_label: Label


var main_box: VBoxContainer
var margin_box: MarginContainer

var top_header: TopHeader
var picture_rect: TextureRect
var title_label: Label
var choice_scroll: ScrollContainer
var fit_step:= 0

var fit_done:= false

var side_view: Control


func _ready() -> void:
	context = Run.pending_event

	Music.play(self, Music.for_map() if is_scene() else Music.for_event_id(context.get("id", "")))
	if context.is_empty():

		_leave.call_deferred()
		return
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	_build_ui()

	if context.has("done_text"):
		_show_done.call_deferred()
		return
	if context.get("id", "") != "collector" and not Run.preview_event and not is_scene():
		Guide.notice(self, "event")
	_refresh_status()



func is_scene() -> bool:
	return context.get("scene", false)



func choose(index: int) -> void:
	if is_scene():
		Sfx.play("choice")
		_leave()
		return
	var choice: Dictionary = Events.EVENTS[context["id"]]["choices"][index]
	var reason:= Events.blocked_reason(choice, context)
	if reason != "":

		if picking >= 0:
			cancel_pick()
			_fill_choices()
			if notice_label != null:
				notice_label.text = reason
				notice_label.show()
		return
	if notice_label != null:
		notice_label.hide()
	Guide.did(self, "choose")

	if choice.has("pick") and (context.get("p") == null or (choice["pick"].get("two", false) and context.get("q") == null)):
		_open_pick(index)
		return

	if choice.has("card_pick") and context.get("card") == null:
		_open_card_pick(index)
		return

	var lines: PackedStringArray = []

	var leaving: bool = choice["effects"].is_empty() and not context.get("dealt", []).is_empty()
	if not leaving:
		lines.append(L.t("event.ui.chose", { "name": Events.choice_name(choice, context) }))
	lines.append_array(Events.costs(choice, context))
	var fittings_before: Array = Run.fittings.duplicate()
	var gained_before:= _held_now()
	var cards_before:= _cards_now()
	var stash_before: Array = Run.stash.duplicate()
	var supplies_before: int = Run.supplies.size()
	var notes:= Events.apply(choice, context)

	if choice.get("memory", false) and not Run.preview_event:
		Hearth.note_choice(String(context.get("id", "")), Battle.party)

	Sfx.play("choice")
	if Run.supplies.size() > supplies_before:
		Sfx.play_later("supply", 0.25)
	_show_gained(gained_before)
	_show_changed_cards(cards_before)

	if not Run.preview_event:
		Records.note_event(context["id"])
	if notes.is_empty():
		lines.append_array(Events.rewards(choice, context))
	else:
		lines.append_array(notes)

	lines.append_array(Equipment.new_skill_notes(stash_before))

	if choice["effects"].is_empty() and (not Events.leave_bonus(choice, context) or not context.get("dealt", []).is_empty()):
		lines.append_array(Events.leave_lines(context))

	if choice.get("again", false) and not context.get("battle", false):
		text_label.text = "\n".join(lines)

		context.erase("p")
		context.erase("card")


		picking = -1
		pick_box.hide()
		choice_row.show()
		if head_row != null:
			_show_head()
		_fill_choices()
		_refresh_status()
		_save_now()
		return
	result_label.text = "\n".join(lines)
	# 選んだ結果をすぐ書き残す。ブラウザを更新しても、選び直しはできない。
	context["done_text"] = result_label.text
	_save_now()
	_show_done()


# 選んだ後の今を途中セーブに書く（出来事の画面はこの続きから開き直す）。
func _save_now() -> void:
	if Run.preview_event or is_scene():
		return
	SaveGame.save("departed")


# 選び終えた結果と「先へ」を見せる。読み込み直したときも、ここから続く。
func _show_done() -> void:
	result_label.text = String(context.get("done_text", ""))
	choice_row.hide()

	if head_row != null:
		_show_head()
	if not Run.preview_event:
		continue_button.text = L.t("event.ui.to_battle") if context.get("battle", false) else L.t("event.ui.move_on")
	result_label.show()
	continue_button.show()
	_refresh_status()
	_check_overflow()
	_fit_result()





func _fit_result() -> void:
	for step in 5:
		if not is_inside_tree():
			return
		await get_tree().process_frame
		if not is_inside_tree() or not is_instance_valid(continue_button) or not continue_button.is_visible_in_tree():
			return
		if continue_button.get_global_rect().end.y <= get_viewport_rect().size.y - 4.0:
			return
		match step:
			0:
				if side_view != null:
					side_view.hide()
			1:
				if picture_rect != null:
					picture_rect.hide()
			2:
				text_label.add_theme_font_size_override("font_size", UI.fs(18))
				result_label.add_theme_font_size_override("font_size", UI.fs(18))
				text_label.custom_minimum_size.y = 0
			3:
				text_label.hide()



func _held_now() -> Dictionary:
	return { "fitting": Run.fittings.duplicate(), "item": Run.stash.duplicate(), "supply": Run.supplies.duplicate(),
		"consumable": Run.consumables.duplicate(), "goods": Run.goods.duplicate() }




func _show_gained(before: Dictionary) -> void:
	for child in gained_row.get_children():
		gained_row.remove_child(child)
		child.queue_free()
	var now:= _held_now()
	for kind in ["fitting", "item", "supply", "consumable", "goods"]:
		var left: Array = (before.get(kind, []) as Array).duplicate()
		for id in now[kind]:
			if id in left:
				left.erase(id)
			elif not (id is String):
				continue
			else:
				gained_row.add_child(_gained_tile(kind, id))
	gained_row.visible = gained_row.get_child_count() > 0


func _gained_tile(kind: String, id: String) -> Control:
	match kind:
		"fitting", "item", "supply":
			return Grades.tile(kind, id, 16, Fittings.ICON_SIZE)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var chip: Control = Consumables.chip(id, Fittings.ICON_SIZE) if kind == "consumable" else Goods.chip(id, Fittings.ICON_SIZE)
	row.add_child(chip)
	var label:= UI.make_label(Consumables.item_name(id) if kind == "consumable" else Goods.good_name(id), 16)
	label.add_theme_color_override("font_color", RESULT_COLOR)
	row.add_child(label)
	return row



func _check_overflow() -> void:
	if Battle.party.size() <= Run.max_party():
		pick_box.hide()
		continue_button.show()
		return
	continue_button.hide()
	for child in pick_box.get_children():
		pick_box.remove_child(child)
		child.queue_free()
	pick_box.add_child(_make_line(L.t("event.ui.over_cap", { "max": Run.max_party(), "n": Battle.party.size() - Run.max_party() }), 20, GOLD_COLOR))
	var row:= HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	pick_box.add_child(_pick_scroll("PickScroll", row))

	for merc in Battle.party:

		var button:= MercPick.card(merc, self, hover_sound, { "reason": L.t("merc_pick.keystone") if merc.keystone else "", "name": "LetGo_%d" % Battle.party.find(merc) })
		if hover_sound != null:
			button.mouse_entered.connect(hover_sound.play)
		button.pressed.connect(let_go.bind(merc))
		row.add_child(button)
	pick_box.show()



func let_go(merc: Merc) -> void:
	if merc.keystone or Battle.party.size() <= Run.max_party():
		return

	for gear in merc.unequip_all():
		Repair.stash_put(gear, merc.last_wear if Equipment.ITEMS[gear]["slot"] == Equipment.ARMOR else 0)
	Tally.note_left(merc)
	Battle.party.erase(merc)
	result_label.text += "\n" + L.t("event.ui.let_go", { "name": MercTypes.shown_name(merc.display_name) })
	_refresh_status()
	_check_overflow()



func walk_away() -> void:
	Sfx.play("choice")
	if notice_label != null:
		notice_label.hide()
	result_label.text = L.t("event.ui.stuck_leave_note")
	choice_row.hide()
	pick_box.hide()
	if head_row != null:
		_show_head()
	if not Run.preview_event:
		continue_button.text = L.t("event.ui.move_on")
	result_label.show()
	continue_button.show()
	_refresh_status()



func _open_pick(index: int) -> void:
	picking = index
	context.erase("p")
	context.erase("q")
	context.erase("f")
	choice_row.hide()

	if picture_rect != null:
		picture_rect.hide()
	_fill_pick()
	pick_box.show()
	_fit_pick_rows()


func _fill_pick() -> void:
	for child in pick_box.get_children():
		pick_box.remove_child(child)
		child.queue_free()
	var choice: Dictionary = Events.EVENTS[context["id"]]["choices"][picking]
	var two: bool = choice.get("pick", {}).get("two", false)
	pick_box.add_child(_make_line(L.t("event.ui.pick_two" if two else "event.ui.pick_who", { "name": Events.choice_name(choice, context) }), 22, Color.WHITE))

	var refused: Array = Events.refusers(choice, context)
	if not refused.is_empty():
		pick_box.add_child(_make_line(L.t("event.ui.refused", { "list": L.t("event.sep.list").join(refused) }), 15, GOLD_COLOR))

	var no_card: Array = Events.no_card_mercs(choice, context).map(func(merc): return MercTypes.shown_name(merc.display_name))
	if not no_card.is_empty():
		pick_box.add_child(_make_line(L.t("event.ui.no_card_mercs", { "list": L.t("event.sep.list").join(no_card) }), 15, SUB_COLOR))

	if choice.get("pick_fallen", false):
		pick_box.add_child(_make_line(L.t("event.ui.pick_fallen"), 15, SUB_COLOR))
		var fallen_row:= HBoxContainer.new()
		fallen_row.alignment = BoxContainer.ALIGNMENT_CENTER
		fallen_row.add_theme_constant_override("separation", 10)
		pick_box.add_child(fallen_row)
		for index in Events.revivable():
			var record: Dictionary = Run.fallen_log[index]
			var fallen_button:= UI.make_button("%s\n%s %s" % [record["name"], record["job"], "★".repeat(record["tier"])], hover_sound)
			fallen_button.custom_minimum_size = Vector2(170, 60)
			fallen_button.pressed.connect(pick_fallen.bind(index))
			if context.get("f") == index:
				fallen_button.add_theme_color_override("font_color", GOLD_COLOR)
			fallen_row.add_child(fallen_button)
		pick_box.add_child(_make_line(L.t("event.ui.pick_hp"), 15, SUB_COLOR))

	var row:= HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 10)
	row.add_theme_constant_override("v_separation", 8)

	pick_box.add_child(_pick_scroll("PickScroll", row))

	for merc in pickable(choice):
		var lines:= []

		var chance_line:= _pick_chance(choice, merc)
		if chance_line != "":
			lines.append([chance_line, GOLD_COLOR])

		var merit_line:= merit_pick_line(choice, merc)
		if merit_line != "":
			lines.append([merit_line, REWARD_COLOR if merit_promotes(choice, merc) else SUB_COLOR])
		var button:= MercPick.card(merc, self, hover_sound, { "lines": lines, "selected": context.get("p") == merc or context.get("q") == merc,
			"name": ("PickMerit_%d" if merit_line != "" else "PickMerc_%d") % Battle.party.find(merc) })
		if hover_sound != null:
			button.mouse_entered.connect(hover_sound.play)
		button.pressed.connect(pick_merc.bind(merc))
		row.add_child(button)

	if context.get("p") != null:
		pick_box.add_child(_pick_lines(choice, 17))
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	pick_box.add_child(buttons)
	var confirm:= UI.make_button(L.t("event.ui.confirm"), hover_sound)
	confirm.custom_minimum_size = Vector2(200, 50)
	confirm.disabled = context.get("p") == null or (two and context.get("q") == null) or (choice.get("pick_fallen", false) and context.get("f") == null)
	confirm.pressed.connect(func():
		pick_box.hide()
		choose(picking))
	buttons.add_child(confirm)
	var back:= UI.make_button(L.t("event.ui.back"), hover_sound)
	back.custom_minimum_size = Vector2(200, 50)
	back.pressed.connect(cancel_pick)
	buttons.add_child(back)



func pickable(choice: Dictionary) -> Array:
	return Events.pick_pool(choice, context)




static func merit_gain(choice: Dictionary) -> int:
	var gain:= 0
	for effect in choice.get("effects", []):
		if effect["type"] == "merit" and effect.get("who", "") in ["p", "q"]:
			gain += int(effect.get("amount", 0))
	return gain



static func merit_pick_line(choice: Dictionary, merc: Merc) -> String:
	var gain:= merit_gain(choice)
	if gain <= 0:
		return ""
	if merc.undead:
		return L.t("event.ui.merit_undead")
	var need:= merc.merit_needed()
	if need <= 0:
		return L.t("event.ui.merit_top", { "now": merc.merit, "gain": gain })
	return L.t("event.ui.merit_promote" if merc.merit + gain >= need else "event.ui.merit_line", { "now": merc.merit, "need": need, "gain": gain, "after": merc.merit + gain })



static func merit_promotes(choice: Dictionary, merc: Merc) -> bool:
	var gain:= merit_gain(choice)
	return gain > 0 and not merc.undead and merc.merit_needed() > 0 and merc.merit + gain >= merc.merit_needed()


func _pick_chance(choice: Dictionary, merc: Merc) -> String:
	var before = context.get("p")
	context["p"] = merc
	var text:= ""
	for effect in choice["effects"]:
		match effect["type"]:
			"contest":
				text = L.t("event.ui.win_chance", { "n": Events.pct_from(Events.contest_chance(merc), effect, context) })
			"brawl":
				text = L.t("event.ui.win_chance", { "n": Events.pct_from(Events.brawl_chance(merc), effect, context) })
			"mine":
				if not effect.get("sure", false):
					text = L.t("event.ui.lost_chance", { "n": Events.mine_loss(merc) })
	if before == null:
		context.erase("p")
	else:
		context["p"] = before
	return text



func pick_merc(merc: Merc) -> void:

	var two: bool = picking >= 0 and Events.EVENTS[context["id"]]["choices"][picking].get("pick", {}).get("two", false)
	if two and context.get("p") != null and context.get("p") != merc:
		context["q"] = merc
	elif two and context.get("p") == merc:
		context.erase("p")
		context.erase("q")
	else:
		context["p"] = merc
	_fill_pick()



func pick_fallen(index: int) -> void:
	context["f"] = index
	_fill_pick()



func cancel_pick() -> void:
	context.erase("p")
	context.erase("q")
	context.erase("f")
	context.erase("card")
	context.erase("transform_from")
	context.erase("transform_offer")
	picking = -1
	pick_box.hide()
	choice_row.show()
	if head_row != null:
		_show_head()







const CARD_PICK_MIN:= 0.5
const CARD_PICK_MAX:= 1.0
const CARD_PICK_GAP:= Vector2(8, 6)

const CARD_NAME_HEIGHT:= 28.0

var card_pick_ratio:= 0.0
var card_pick_room:= Vector2.ZERO



static func fit_card_ratio(n: int, room: Vector2) -> float:
	if n <= 0 or room.x <= 0.0 or room.y <= 0.0:
		return CARD_PICK_MIN
	var ratio:= CARD_PICK_MAX
	while ratio > CARD_PICK_MIN:
		var width:= CardView.SIZE.x * ratio
		var columns:= maxi(1, floori((room.x + CARD_PICK_GAP.x) / (width + CARD_PICK_GAP.x)))
		var rows:= ceili(float(n) / columns)
		if rows * (CardView.SIZE.y * ratio + CARD_NAME_HEIGHT) + (rows - 1) * CARD_PICK_GAP.y <= room.y:
			return ratio
		ratio -= 0.02
	return CARD_PICK_MIN


func _open_card_pick(index: int) -> void:
	picking = index
	context.erase("card")
	context.erase("transform_from")
	context.erase("transform_offer")
	choice_row.hide()
	if head_row != null:
		head_row.hide()
	_fill_card_pick()
	pick_box.show()


func _fill_card_pick() -> void:
	for child in pick_box.get_children():
		pick_box.remove_child(child)
		child.queue_free()
	var choice: Dictionary = Events.EVENTS[context["id"]]["choices"][picking]

	var pick_head:= HBoxContainer.new()
	pick_head.name = "CardPickHead"
	pick_head.add_theme_constant_override("separation", 12)
	pick_box.add_child(pick_head)
	var pick_title:= _make_line(L.t("e313.ui.pick_card", { "name": Events.choice_name(choice, context) }) if not context.has("transform_offer") else L.t("e313.ui.pick_transform", { "card": Ev313.entry_name(context["transform_from"]) }), 22, Color.WHITE)
	pick_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pick_title.custom_minimum_size.x = 300
	pick_head.add_child(pick_title)
	var deck_button:= UI.make_button(L.t("map_screen.deck"), hover_sound)
	deck_button.name = "ChoiceDeck"
	deck_button.icon = Icons.texture("deck")
	deck_button.add_theme_constant_override("icon_max_width", 24)
	deck_button.add_theme_font_size_override("font_size", UI.fs(15))
	deck_button.tooltip_text = L.t("deck.choice_tip")
	deck_button.pressed.connect(func(): DeckView.open(self, hover_sound, DeckView.BY_OWNER, context.get("p") if context.get("p") is Merc else null))
	pick_head.add_child(deck_button)
	var flow:= HFlowContainer.new()
	flow.name = "CardPickFlow"
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", int(CARD_PICK_GAP.x))
	flow.add_theme_constant_override("v_separation", int(CARD_PICK_GAP.y))
	pick_box.add_child(_pick_scroll("CardPickScroll", flow))
	var chosen = context.get("card")
	var entries: Array = Ev313.card_entries(choice, context).filter(func(entry): return Ev313.entry_card(entry) != null)

	var room:= card_pick_room
	if room.x <= 0.0:
		var view:= get_viewport_rect().size
		room = Vector2(view.x - 48.0, view.y - 330.0)
	card_pick_ratio = fit_card_ratio(entries.size(), room)
	var card_size: Vector2 = CardView.SIZE * card_pick_ratio
	for entry in entries:
		var card:= Ev313.entry_card(entry)
		var merc: Merc = entry["merc"]

		var button:= UI.make_button("", hover_sound)
		button.name = "CardPick_%d" % flow.get_child_count()
		button.custom_minimum_size = card_size + Vector2(0, CARD_NAME_HEIGHT)
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = "%s（%s）\n%s" % [card.shown_name(), MercTypes.shown_name(merc.display_name), card.describe_for_tier(merc.card_tier())]
		var picked: bool = chosen != null and chosen == entry
		var frame:= StyleBoxFlat.new()
		frame.bg_color = Color(1, 1, 1, 0.0)
		frame.set_corner_radius_all(6)
		frame.set_expand_margin_all(3)
		var hover:= frame.duplicate() as StyleBoxFlat
		hover.bg_color = Color(1, 1, 1, 0.12)
		if picked:
			for box in [frame, hover]:
				box.border_color = GOLD_COLOR
				box.set_border_width_all(3)
		for state in ["normal", "pressed", "disabled", "focus"]:
			button.add_theme_stylebox_override(state, frame if state != "focus" else StyleBoxEmpty.new())
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("hover_pressed", hover)
		button.pressed.connect(pick_card.bind(entry))
		flow.add_child(button)
		var column:= VBoxContainer.new()
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		column.add_theme_constant_override("separation", 0)
		button.add_child(column)
		var small:= CardView.make_small(card, merc.card_tier(), card_pick_ratio)
		small.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		column.add_child(small)
		var owner_label:= UI.make_label(MercTypes.shown_name(merc.display_name), 13)
		owner_label.name = "CardOwner"
		owner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		owner_label.custom_minimum_size = Vector2(card_size.x, CARD_NAME_HEIGHT)
		owner_label.clip_text = true
		owner_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		owner_label.add_theme_color_override("font_color", GOLD_COLOR if picked else SUB_COLOR)
		column.add_child(owner_label)
		if picked:
			small.modulate = Color(1.15, 1.1, 0.8)

		for node in column.find_children("*", "Control", true, false) + [column]:
			node.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var lines:= _pick_lines(choice, 16) if chosen != null else Control.new()
	lines.custom_minimum_size.y = maxf(lines.custom_minimum_size.y, 30.0)
	pick_box.add_child(lines)
	_refit_cards.call_deferred()
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	pick_box.add_child(buttons)
	var confirm:= UI.make_button(L.t("event.ui.confirm"), hover_sound)
	confirm.name = "CardPickConfirm"
	confirm.custom_minimum_size = Vector2(200, 46)
	confirm.disabled = chosen == null
	confirm.pressed.connect(func():
		# 荷を改められる（カードを変える）：変えるカードを選んだら、同じ道のカード3枚から変える先を選ぶ
		if String(choice.get("card_pick", {}).get("rule", "")) == "transform" and not context.has("transform_offer") and context.get("card") != null:
			var from: Dictionary = context["card"]
			var offer:= Ev313.transform_offer(from["merc"], 3)
			if not offer.is_empty():
				context["transform_from"] = from
				context["transform_offer"] = offer
				context.erase("card")
				_fill_card_pick()
				return
		pick_box.hide()
		if head_row != null:
			_show_head()
		choose(picking))
	buttons.add_child(confirm)

	if not Events.EVENTS[context["id"]].get("no_escape", false) or Events.EVENTS[context["id"]]["choices"].size() > 1:
		var back:= UI.make_button(L.t("event.ui.back"), hover_sound)
		back.custom_minimum_size = Vector2(200, 46)
		back.pressed.connect(cancel_pick)
		buttons.add_child(back)



func pick_card(entry: Dictionary) -> void:
	context["card"] = entry
	_fill_card_pick()



func _pick_scroll(scroll_name: String, content: Control) -> ScrollContainer:
	var scroll:= ScrollContainer.new()
	scroll.name = scroll_name
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	return scroll



func _pick_lines(choice: Dictionary, font_size: int) -> Control:
	var flow:= HFlowContainer.new()
	flow.name = "PickLines"
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 28)
	flow.add_theme_constant_override("v_separation", 0)
	for line in Events.costs(choice, context):
		flow.add_child(_pick_line(line, font_size, COST_COLOR))
	for line in Events.rewards(choice, context):
		flow.add_child(_pick_line(line, font_size, REWARD_COLOR))
	return flow


func _pick_line(text: String, font_size: int, color: Color) -> Control:
	var line:= _make_line(text, font_size, color)
	# 枠の内側の幅まで（画面の幅で取ると、枠より広くなって、全体が右へずれる）
	var room: float = get_viewport_rect().size.x - 64.0
	if pick_box != null and is_instance_valid(pick_box) and pick_box.get_parent() is Control and (pick_box.get_parent() as Control).size.x > 100.0:
		room = minf(room, (pick_box.get_parent() as Control).size.x - 24.0)

	if line is Label:
		line.autowrap_mode = TextServer.AUTOWRAP_OFF
		var width: float = line.get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.get_theme_font_size("font_size")).x
		if width > room:
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			line.custom_minimum_size.x = room
	elif line is Control:

		line.custom_minimum_size.x = room
	return line



func _refit_cards() -> void:
	for frame in 2:
		await get_tree().process_frame
	if not is_instance_valid(pick_box) or not pick_box.is_visible_in_tree():
		return
	var scroll: Control = pick_box.find_child("CardPickScroll", false, false)
	var flow: Control = pick_box.find_child("CardPickFlow", true, false)
	if scroll == null or flow == null or scroll.size.y <= 0.0:
		return
	# 広さは画面の大きさまで（中身で広がった大きさを測ると、カードが大きくなり続ける）
	var view:= get_viewport_rect().size
	var room:= Vector2(minf(scroll.size.x, view.x - 48.0), minf(scroll.size.y, view.y - 200.0))
	# 小さくするときだけ作り直す（選ぶたびにカードが大きくなって、はみ出さないように）
	var fitted:= fit_card_ratio(flow.get_child_count(), room)
	if fitted < card_pick_ratio - 0.001:
		card_pick_room = room
		_fill_card_pick()



func _fit_pick_rows() -> void:
	for frame in 2:
		await get_tree().process_frame
	if not is_instance_valid(pick_box) or not pick_box.is_visible_in_tree() or head_row == null or not head_row.visible:
		return
	var scroll: ScrollContainer = pick_box.find_child("PickScroll", false, false)
	if scroll != null and scroll.get_child_count() > 0 and (scroll.get_child(0) as Control).get_combined_minimum_size().y > scroll.size.y + 1.0:
		head_row.hide()



func _show_head() -> void:
	head_row.show()
	if picture_rect != null:
		picture_rect.visible = fit_step < 3



func _leave() -> void:
	Run.pending_event = {}

	if context.get("battle", false):
		if Run.preview_event:
			Run.contract = {}
		else:
			Run.camp_state = {}
			Run.place = "battle"
			SaveGame.save("departed")
			SceneSwap.go(get_tree(), UI.BATTLE_SCENE)
			return

	if not Run.preview_event:
		Run.place = "map"

		if Battle.party.any(func(merc): return merc.free_promotions > 0 and merc.can_promote()):
			Run.place = "camp"
			SaveGame.save("camp")
			SceneSwap.go(get_tree(), UI.CAMP_SCENE)
			return
	SceneSwap.go(get_tree(), UI.CAMP_SCENE if Run.preview_event else UI.MAP_SCENE)




func _build_ui() -> void:
	theme = UI.make_theme()
	# 場面（大地の果て・3枚目の決戦の前）に専用の背景があれば、それを使う
	var scene_bg: String = "bg_scene_" + String(context.get("id", "")) if is_scene() else ""
	add_child(UI.make_background(scene_bg if Scenery.exists(scene_bg) else Scenery.for_screen("event")))

	top_header = TopHeader.attach(self, self, "event", hover_sound)

	var margin:= MarginContainer.new()

	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	if top_header != null:
		margin.add_theme_constant_override("margin_top", TopHeader.room(top_header) + 4)
	add_child(margin)
	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 18)
	margin.add_child(root)
	main_box = root
	margin_box = margin


	var top:= HBoxContainer.new()
	root.add_child(top)
	party_row = HFlowContainer.new()
	party_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	party_row.add_theme_constant_override("h_separation", 18)
	top.add_child(party_row)
	gold_label = Icons.number("gold", L.t("event.ui.gold"), "", "", 28, 26, GOLD_COLOR)
	top.add_child(gold_label)

	if top_header != null:
		top.remove_child(gold_label)
		gold_label.queue_free()
		gold_label = top_header.gold_chip
		top_header.add_extra(Guide.help_button(self, "event"))

	elif not Run.preview_event:
		var options_button:= OptionsMenu.make_open_button(hover_sound)
		options_button.pressed.connect(func(): OptionsMenu.open(self, hover_sound))
		top.add_child(options_button)

	if top_header == null:
		top.add_child(Guide.help_button(self, "event"))


	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 20)
	root.add_child(head)
	head_row = head
	var picture_path:= "" if is_scene() else Events.picture_path(context["id"])
	if picture_path != "":
		var picture:= TextureRect.new()
		picture.name = "EventPicture"
		picture.texture = load(picture_path)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(540, 203)

		if context.has("id") and Events.EVENTS.has(context["id"]) and shown_order().size() > 3:
			picture.custom_minimum_size = Vector2(400, 150)
		picture.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		head.add_child(picture)
		picture_rect = picture
	var info:= VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 10)
	head.add_child(info)
	var title:= UI.make_title(TrueCalamity.scene_title(context["id"]) if is_scene() else Events.event_name(context["id"]), 40)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(title)
	title_label = title
	if is_scene():
		_build_scene(root, info)
		return

	if Events.EVENTS[context["id"]].get("jackpot", false) or Events.EVENTS[context["id"]].get("shrine", false):
		title.add_theme_color_override("font_color", GOLD_COLOR)
		title.add_theme_constant_override("outline_size", 6)
		title.add_theme_color_override("font_outline_color", Color(0.5, 0.3, 0.0))

	if Events.EVENTS[context["id"]].get("magic", false):
		title.add_theme_color_override("font_color", MAGIC_COLOR)
		title.add_theme_constant_override("outline_size", 6)
		title.add_theme_color_override("font_outline_color", Color(0.12, 0.04, 0.2))
		info.add_child(_make_line(L.t("event.ui.magic"), 16, MAGIC_COLOR))
	text_label = UI.make_label(Events.text(context), 20 if picture_path != "" else 22)
	text_label.custom_minimum_size.y = 110

	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(text_label)

	if context.has("ambush"):
		text_label.custom_minimum_size.y = 60
		var ambush_row:= HBoxContainer.new()
		ambush_row.alignment = BoxContainer.ALIGNMENT_CENTER

		var ambush_view:= Icons.contract_view(context["ambush"], 80, true)
		ambush_view.custom_minimum_size.x = 640
		ambush_row.add_child(ambush_view)
		info.add_child(ambush_row)
		side_view = ambush_row

	if context.has("foe"):
		text_label.custom_minimum_size.y = 70
		var foe_row:= HBoxContainer.new()
		foe_row.alignment = BoxContainer.ALIGNMENT_CENTER
		foe_row.add_child(Icons.enemy_tile(context["foe"], true, false, false, "", 110))
		info.add_child(foe_row)
		side_view = foe_row


	notice_label = UI.make_label("", 16)
	notice_label.add_theme_color_override("font_color", GOLD_COLOR)
	notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notice_label.hide()
	root.add_child(notice_label)
	choice_row = HFlowContainer.new()
	choice_row.alignment = FlowContainer.ALIGNMENT_CENTER
	choice_row.add_theme_constant_override("h_separation", 12)
	choice_row.add_theme_constant_override("v_separation", 8)

	choice_scroll = ScrollContainer.new()
	choice_scroll.name = "ChoiceScroll"
	choice_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choice_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(choice_scroll)
	choice_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice_scroll.add_child(choice_row)
	pick_box = VBoxContainer.new()
	pick_box.name = "PickBox"
	pick_box.add_theme_constant_override("separation", 8)


	pick_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pick_box.hide()
	root.add_child(pick_box)

	choice_row.visibility_changed.connect(func(): choice_scroll.visible = choice_row.visible)
	_fill_choices()


	result_label = UI.make_label("", 20)
	result_label.custom_minimum_size.y = CHOICE_SIZE.y

	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result_label.hide()

	result_label.name = "ResultLines"
	result_label.custom_minimum_size.y = 0
	result_label.add_theme_color_override("font_color", RESULT_COLOR)
	info.add_child(result_label)

	gained_row = HFlowContainer.new()
	gained_row.name = "GainedFittings"
	gained_row.alignment = FlowContainer.ALIGNMENT_CENTER
	gained_row.add_theme_constant_override("h_separation", 18)
	gained_row.hide()
	root.add_child(gained_row)
	continue_button = UI.make_button(L.t("event.ui.back_to_camp") if Run.preview_event else L.t("event.ui.to_battle"), hover_sound)
	continue_button.custom_minimum_size = Vector2(240, UI.PRESS_MIN)
	continue_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	continue_button.pressed.connect(_leave)
	continue_button.hide()
	root.add_child(continue_button)



func _build_scene(root: VBoxContainer, info: VBoxContainer) -> void:
	text_label = UI.make_label("\n".join(TrueCalamity.scene_lines(context["id"])), 20)
	text_label.name = "SceneText"
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_constant_override("line_spacing", 6)

	var band:= UI.text_band(0.62)
	band.content_margin_left = 22
	band.content_margin_right = 22
	band.content_margin_top = 14
	band.content_margin_bottom = 14
	text_label.add_theme_stylebox_override("normal", band)
	text_label.custom_minimum_size.x = 1180
	text_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var scroll:= ScrollContainer.new()
	scroll.name = "SceneScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var holder:= CenterContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_child(text_label)
	scroll.add_child(holder)
	info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_BEGIN
	head_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info.add_child(scroll)

	_fit_scene_text.call_deferred(scroll)
	choice_row = HFlowContainer.new()
	choice_row.alignment = FlowContainer.ALIGNMENT_CENTER
	root.add_child(choice_row)
	var button:= UI.make_button("", hover_sound)
	button.name = "SceneChoice"
	button.custom_minimum_size = Vector2(320, 64)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(choose.bind(0))

	var column:= VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(column)
	var label:= UI.make_label(TrueCalamity.scene_choice(context["id"]), 22)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(label)
	var note:= UI.make_label(L.t("true.scene.to_battle"), 13)
	note.name = "SceneNote"
	note.add_theme_color_override("font_color", SUB_COLOR)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(note)
	choice_row.add_child(button)

	pick_box = VBoxContainer.new()
	pick_box.hide()
	root.add_child(pick_box)
	result_label = UI.make_label("", 20)
	result_label.hide()
	root.add_child(result_label)
	gained_row = HFlowContainer.new()
	gained_row.hide()
	root.add_child(gained_row)
	continue_button = UI.make_button(L.t("event.ui.to_battle"), hover_sound)
	continue_button.hide()
	root.add_child(continue_button)



func _fit_scene_text(scroll: ScrollContainer) -> void:
	for size in [20, 19, 18, 17, 16]:
		if not is_instance_valid(scroll) or not is_instance_valid(text_label):
			return
		text_label.add_theme_font_size_override("font_size", UI.fs(size))
		text_label.add_theme_constant_override("line_spacing", 6 if size >= 19 else 2)
		await get_tree().process_frame
		if not is_instance_valid(scroll) or not is_instance_valid(text_label):
			return
		if text_label.get_combined_minimum_size().y <= scroll.size.y + 1:
			return



func _fill_choices() -> void:
	for child in choice_row.get_children():
		choice_row.remove_child(child)
		child.queue_free()
	var choices: Array = Events.EVENTS[context["id"]]["choices"]
	for i in shown_order():
		choice_row.add_child(_make_choice_button(choices[i], i))

	if not is_scene() and shown_order().all(func(i): return Events.blocked_reason(choices[i], context) != ""):
		var away:= UI.make_button(L.t("event.leave"), hover_sound)
		away.name = "StuckLeave"
		away.custom_minimum_size = CHOICE_SIZE
		away.focus_mode = Control.FOCUS_NONE
		away.pressed.connect(walk_away)
		choice_row.add_child(away)
	_fit_choices()




func shown_order() -> Array:
	var choices: Array = Events.EVENTS[context["id"]]["choices"]
	var plain: Array = range(choices.size()).filter(func(i): return not choices[i].has("needs") and not Events.is_hidden(choices[i], context))
	var helped: Array = range(choices.size()).filter(func(i): return choices[i].has("needs") and not Events.is_hidden(choices[i], context))
	if not plain.is_empty() and Events.is_safe(choices[plain[-1]]):
		return plain.slice(0, plain.size() - 1) + helped + [plain[-1]]
	return plain + helped



func choices_fit() -> bool:
	if not is_instance_valid(choice_row) or not choice_row.is_inside_tree():
		return true
	var bottom:= get_viewport_rect().size.y - 2.0
	if choice_scroll != null:
		bottom = minf(bottom, choice_scroll.get_global_rect().end.y + 1.0)
		if choice_row.get_combined_minimum_size().y > choice_scroll.size.y or choice_row.size.y > choice_scroll.size.y:
			return false
	for button in choice_row.get_children():
		if button is Control and button.visible and button.get_global_rect().end.y > bottom:
			return false
	return true







const FIT_STEPS:= 8

func _fit_choices() -> void:
	fit_done = false
	await _fit_loop()
	fit_done = true


func _fit_loop() -> void:
	while true:

		var fits:= true
		for check in 2:
			for frame in 3:
				await get_tree().process_frame
			if not is_instance_valid(choice_row) or not choice_row.is_inside_tree() or not choice_row.visible:
				return
			fits = fits and choices_fit()
		if fits or fit_step >= FIT_STEPS:
			return
		fit_step += 1
		_tighten(fit_step)


func _tighten(step: int) -> void:
	match step:
		1:
			if main_box != null:
				main_box.add_theme_constant_override("separation", 8)
			if margin_box != null:
				margin_box.add_theme_constant_override("margin_top", 12 + TopHeader.room(top_header))
				margin_box.add_theme_constant_override("margin_bottom", 12)
			choice_row.add_theme_constant_override("v_separation", 6)
			if text_label != null:
				text_label.custom_minimum_size.y = 0
			if title_label != null:
				title_label.add_theme_font_size_override("font_size", UI.fs(30))
			for button in choice_row.get_children():
				if button is Control and button.has_meta("floor_height"):
					button.set_meta("floor_height", 0.0)
					button.custom_minimum_size.y = 0
					for column in button.get_children():
						if column is Control:
							column.minimum_size_changed.emit()
		2:
			if picture_rect != null:
				picture_rect.custom_minimum_size = Vector2(300, 113)
		3:
			if picture_rect != null:
				picture_rect.hide()

			if side_view != null and head_row != null and side_view.get_parent() != head_row:
				side_view.reparent(head_row, false)
				head_row.move_child(side_view, 0)
				side_view.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		4:
			if text_label != null:
				text_label.add_theme_font_size_override("font_size", UI.fs(14))
		7, 8:
			var lines:= 2 if step == 7 else 1
			for node in choice_row.find_children("*", "Label", true, false):
				if node.has_meta("effect_full"):
					node.text = _two_lines(str(node.get_meta("effect_full")), node.get_theme_font_size("font_size"), float(node.get_meta("effect_width")), lines)
					node.max_lines_visible = lines
		_:
			for node in choice_row.find_children("*", "", true, false):

				if node is Label and node.get_theme_font_size("font_size") > UI.FONT_MIN:
					node.add_theme_font_size_override("font_size", maxi(node.get_theme_font_size("font_size") - 2, UI.FONT_MIN))
				elif node is RichTextLabel and node.get_theme_font_size("normal_font_size") > UI.FONT_MIN:
					node.add_theme_font_size_override("normal_font_size", maxi(node.get_theme_font_size("normal_font_size") - 2, UI.FONT_MIN))



func choice_width(count: int) -> float:
	if count <= 3:
		return CHOICE_SIZE.x
	var columns:= 4 if count == 4 or count > 6 else 3

	var room:= 1216.0
	if is_inside_tree():
		room = get_viewport_rect().size.x - 64.0
	return minf(CHOICE_SIZE.x, floorf((room - 12.0 * (columns - 1)) / columns) - 1.0)



func _make_choice_button(choice: Dictionary, index: int) -> Button:
	var button:= UI.make_button("", hover_sound)

	var count: int = shown_order().size()
	var many: bool = count > 3
	button.custom_minimum_size = Vector2(choice_width(count), 124.0 if many else CHOICE_SIZE.y)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(choose.bind(index))
	var reason:= Events.blocked_reason(choice, context)
	button.disabled = reason != ""

	var column:= VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 6
	column.offset_right = -6
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 2 if many else 4)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(column)


	button.set_meta("floor_height", button.custom_minimum_size.y)
	column.minimum_size_changed.connect(func():
		if is_instance_valid(button) and is_instance_valid(column):
			button.custom_minimum_size.y = maxf(float(button.get_meta("floor_height", 0.0)), column.get_combined_minimum_size().y + 12.0))
	column.add_child(_make_line(Events.choice_name(choice, context), 19 if many else 22, Color.WHITE))

	var helped_by:= Events.helper_note(choice, context)
	if helped_by != "":
		column.add_child(_make_line(helped_by, 13, GOLD_COLOR))

	var goods: Dictionary = Events.choice_goods(choice, context)
	if not goods["give"].is_empty():
		column.add_child(_make_goods_row(goods, button.custom_minimum_size.x - 12.0, many))


	var got: Array = [] if not goods["give"].is_empty() else _plain_gets(choice)
	if not got.is_empty():
		column.add_child(_make_goods_row({ "give": [], "get": got }, button.custom_minimum_size.x - 12.0, many))

	var carded: Array = got if goods["give"].is_empty() else goods["get"]
	for line in Events.costs(choice, context):
		if _shown_as_card(line, goods["give"]):
			continue
		column.add_child(_make_thing_line(line, 15, COST_COLOR, button.custom_minimum_size.x - 12.0))
	for line in Events.rewards(choice, context):
		if _shown_as_card(line, carded):
			continue

		column.add_child(_make_thing_line(line, 15, Grades.color(Grades.find_in(line)) if Grades.find_in(line) != "" else REWARD_COLOR, button.custom_minimum_size.x - 12.0))
	if choice["effects"].is_empty() and not Events.leave_bonus(choice, context):
		column.add_child(_make_line(L.t("event.ui.nothing"), 15, SUB_COLOR))
	if choice.has("pick"):
		column.add_child(_make_line(L.t("event.ui.pick_one"), 13, SUB_COLOR))
	if reason != "":
		column.add_child(_make_line(L.t("event.ui.blocked", { "why": reason }), 15, GOLD_COLOR))
		column.modulate.a = 0.6
	elif Run.borrows(Events.gold_needed(choice, context)):

		column.add_child(_make_line(L.t("event.ui.debt_warning"), 14, COST_COLOR))
	return button



func _plain_gets(choice: Dictionary) -> Array:
	var got: Array = []
	for effect in choice.get("effects", []):
		var key: String = str(effect.get("key", "item" if effect["type"] in ["item", "buy_item"] else ""))
		var id: String = str(context.get(key, "")) if key != "" else ""
		if id == "":
			continue
		if effect["type"] in ["item", "buy_item"] and Equipment.ITEMS.has(id):
			got.append(["item", id])
		elif effect["type"] == "mine" and Equipment.ITEMS.has(id):
			got.append(["item", id])
		elif effect["type"] == "supply" and Supplies.SUPPLIES.has(id):
			got.append(["supply", id])
	return got



func _shown_as_card(line: String, got: Array) -> bool:
	for entry in got:

		if entry[0] == "item" and (line == Events.item_gain_line(entry[1]) or line == L.t("event.fx.give_item", { "item": Equipment.item_name(entry[1]) }) or (entry[0] == "item" and Equipment.ITEMS.has(entry[1]) and line in Events.mine_lines(entry[1]))):
			return true
		if entry[0] == "supply" and (line == Events.supply_gain_line(entry[1]) or line == L.t("event.fx.give_supply", { "name": Supplies.supply_name(entry[1]) })):
			return true
	return false




func _make_goods_row(goods: Dictionary, width: float, compact: bool) -> Control:
	var row:= HBoxContainer.new()
	row.name = "GoodsRow"
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if goods["give"].is_empty():
		row.add_child(_make_goods_side(L.t("event.ui.get"), goods["get"], width, REWARD_COLOR, compact))
		return row
	var both: bool = not goods["get"].is_empty()

	if both:
		var stack:= VBoxContainer.new()
		stack.name = "GoodsRow"
		stack.add_theme_constant_override("separation", 2)
		stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.free()
		stack.add_child(_make_goods_side(L.t("event.ui.give"), goods["give"], width, COST_COLOR, compact))
		stack.add_child(_make_goods_side(L.t("event.ui.get"), goods["get"], width, REWARD_COLOR, compact))
		return stack
	var arrow_width:= 18.0
	var side_width: float = (width - arrow_width - 8.0) / 2.0 if both else width
	row.add_child(_make_goods_side(L.t("event.ui.give"), goods["give"], side_width, COST_COLOR, compact))
	if both:
		var arrow:= UI.make_label("→", 16)
		arrow.custom_minimum_size.x = arrow_width
		arrow.add_theme_color_override("font_color", SUB_COLOR)
		arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(arrow)
		row.add_child(_make_goods_side(L.t("event.ui.get"), goods["get"], side_width, REWARD_COLOR, compact))
	return row



func _make_goods_side(title: String, list: Array, width: float, color: Color, compact: bool) -> Control:
	var side:= VBoxContainer.new()
	side.custom_minimum_size.x = width
	side.add_theme_constant_override("separation", 2)
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head:= UI.make_label(title, 12)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_theme_color_override("font_color", color)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.add_child(head)
	for entry in list:
		side.add_child(_make_good_card(entry[0], entry[1], width, compact))
	return side



func _make_good_card(kind: String, id: String, width: float, compact: bool) -> Control:
	var card:= PanelContainer.new()
	card.name = "Good_" + id
	card.custom_minimum_size.x = width
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.08, 0.75)
	style.set_corner_radius_all(4)
	style.content_margin_left = 4
	style.content_margin_right = 4
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	card.add_theme_stylebox_override("panel", style)
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	var grade:= Grades.COMMON
	var title:= ""
	var effect:= ""
	var chip: Control
	var icon_size:= 26 if compact else 30
	match kind:
		"item":
			grade = Grades.of_item(id)
			title = Equipment.item_name(id)
			effect = Equipment.short_effect(id)
			chip = Grades.item_chip(id, icon_size)
			card.tooltip_text = L.t("event.ui.card_tip", { "name": title, "grade": Grades.grade_name(grade), "text": Equipment.describe_with_flavor(id) })
		"fitting":
			grade = Grades.of_fitting(id)
			title = Fittings.fitting_name(id)
			effect = Fittings.fitting_text(id)
			chip = Fittings.chip(id, icon_size)
			card.tooltip_text = L.t("event.ui.card_tip", { "name": title, "grade": Grades.grade_name(grade), "text": Fittings.fitting_text(id) + "\n" + Fittings.fit_text(id) })
		_:
			grade = Grades.of_supply(id)
			title = Supplies.supply_name(id)
			effect = Supplies.text_of(id)
			chip = Supplies.chip(id, icon_size)
			card.tooltip_text = L.t("event.ui.supply_tip", { "name": title, "grade": Grades.grade_name(grade), "text": Supplies.text_with_flavor(id) })

	make_tappable(chip)
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 4)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(line)
	line.add_child(chip)

	var text_width: float = maxf(width - UI.px(icon_size) - 16.0, 40.0)
	var texts:= VBoxContainer.new()
	texts.custom_minimum_size.x = text_width
	texts.add_theme_constant_override("separation", -2)
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(texts)

	var effect_full:= effect
	effect = _two_lines(effect, UI.fs(11), text_width, EFFECT_LINES)
	for part in [[title, 14 if not compact else 13, Grades.color(grade)], [effect, 12 if not compact else 11, Color(0.82, 0.85, 0.92)]]:
		var label:= UI.make_label(part[0], part[1])
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.custom_minimum_size.x = text_width


		UI.fit_text(label, part[1], maxi(part[1] - 2, 11), part[0] == effect)
		if part[0] == effect:
			label.max_lines_visible = EFFECT_LINES

			label.set_meta("effect_full", effect_full)
			label.set_meta("effect_width", text_width)
		label.add_theme_color_override("font_color", part[2])
		label.add_theme_constant_override("line_spacing", -2 if part[0] == effect else 0)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		texts.add_child(label)
	return card






const EFFECT_LINES:= 4
const NO_LINE_HEAD:= "、。，．）」』】・ー…"

static func _two_lines(text: String, font_size: int, width: float, max_lines: int = 2) -> String:
	var font:= UI.body_font()
	var lines: Array[String] = []
	var current:= ""
	var cut:= false
	var paragraphs:= text.split("\n")

	var by_words:= L.spaced()
	for p in paragraphs.size():
		var pieces: Array = Array(paragraphs[p].split(" ")).map(func(word): return word + " ") if by_words else Array(paragraphs[p].split(""))
		if by_words and not pieces.is_empty():
			pieces[-1] = String(pieces[-1]).trim_suffix(" ")
		for ch in pieces:
			var next: String = current + ch
			if current != "" and font.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width and not NO_LINE_HEAD.contains(ch):
				lines.append(current.strip_edges(false, true))
				current = ch.strip_edges(true, false) if by_words else ch.strip_edges()
				if lines.size() >= max_lines:
					cut = true
					break
			else:
				current = next
		if cut:
			break
		if current != "" or p < paragraphs.size() - 1:
			lines.append(current.strip_edges(false, true))
			current = ""
			if lines.size() >= max_lines and p < paragraphs.size() - 1:
				cut = true
				break
	if current != "" and not cut:
		lines.append(current)
	if lines.size() > max_lines:
		lines.resize(max_lines)
		cut = true
	if cut:
		var last:= lines[-1]
		while last.length() > 1 and font.get_string_size(last + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
			last = last.substr(0, last.length() - 1)
		lines[-1] = last.strip_edges(false, true) + "…"
	elif not by_words and lines.size() >= 2 and lines[-1].length() <= 2 and lines[-2].length() > 6:

		var k:= lines[-2].length() - 3
		while k > 1 and "0123456789０１２３４５６７８９ ＋−+-%.".contains(lines[-2][k - 1]):
			k -= 1
		lines[-1] = (lines[-2].substr(k) + lines[-1]).strip_edges(true, false)
		lines[-2] = lines[-2].substr(0, k).strip_edges(false, true)
	return "\n".join(lines)





const THING_ICON:= 28
const THING_CARD_RATIO:= 0.2


static var thing_icons_on:= true

func _make_thing_line(text: String, font_size: int, color: Color, width: float) -> Control:
	var things: Array = Events.things_in(text)
	if things.is_empty() or not thing_icons_on:
		return _make_line(text, font_size, color)
	var row:= HBoxContainer.new()
	row.name = "ThingLine"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icons:= HBoxContainer.new()
	icons.name = "ThingIcons"
	icons.add_theme_constant_override("separation", 2)
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icons)
	var used:= 0.0
	for thing in things.slice(0, 3):
		var icon:= thing_icon(thing[0], thing[1])
		icons.add_child(icon)
		used += icon.custom_minimum_size.x + 2.0
	var label:= _make_line(Events.trim_thing_notes(text, things), font_size, color)

	label.custom_minimum_size.x = maxf(width - used - 6.0, 60.0)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if label is Label:
		(label as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	elif label is RichTextLabel:
		(label as RichTextLabel).fit_content = true
	row.add_child(label)
	return row




func thing_icon(kind: String, id: String) -> Control:
	var icon: Control
	match kind:
		"item":
			icon = Grades.item_chip(id, THING_ICON)
		"fitting":
			icon = Fittings.chip(id, THING_ICON)
		"supply":
			icon = Supplies.chip(id, THING_ICON)
		"consumable":
			icon = Consumables.chip(id, THING_ICON)
		"pouch":
			icon = Pouch.chip(id, THING_ICON)
		"goods":
			icon = Goods.chip(id, THING_ICON)
		_:
			var card:= Events.thing_card(id)
			icon = CardView.make_small(card, 1, THING_CARD_RATIO)
			for child in icon.find_children("*", "Control", true, false):
				(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE

				if child.has_meta("detail"):
					child.remove_meta("detail")
			icon.set_meta("detail", { "kind": "card", "card": card, "tier": 1 })
			var text:= card.shown_extra() if card.shown_extra() != "" else card.describe_for_tier(1)
			icon.tooltip_text = "%s\n%s" % [card.shown_name(), text]
	icon.name = "Thing_" + id
	make_tappable(icon)
	return icon



static func make_tappable(icon: Control) -> void:
	icon.mouse_filter = Control.MOUSE_FILTER_STOP
	icon.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	icon.set_meta("touch_own", true)
	icon.gui_input.connect(func(event: InputEvent) -> void:
		if not (event is InputEventMouseButton) or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
			return
		var press:= event as InputEventMouseButton
		icon.accept_event()
		if press.pressed:
			icon.set_meta("press_at", press.global_position)
		elif icon.has_meta("press_at") and press.global_position.distance_to(icon.get_meta("press_at")) <= 20.0:
			icon.remove_meta("press_at")
			if icon.has_meta("detail"):
				DetailPopup.open(icon))



func _make_line(text: String, font_size: int, color: Color) -> Control:
	if Icons.has_gold(text):
		return Icons.rich_label(text, font_size, color)
	var label:= UI.make_label(text, font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing", 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label



func _refresh_status() -> void:
	Ledger.set_gold(gold_label)

	Guide.watch_common(self)
	for child in party_row.get_children():
		child.queue_free()
	for merc in Battle.party:
		var one:= HBoxContainer.new()
		one.add_theme_constant_override("separation", 5)
		party_row.add_child(one)

		var name_label:= UI.make_label(MercTypes.shown_name(merc.display_name), 15)
		name_label.tooltip_text = L.t("event.merc_name", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name })
		name_label.mouse_filter = Control.MOUSE_FILTER_PASS
		name_label.add_theme_color_override("font_color", SUB_COLOR)
		one.add_child(name_label)
		one.add_child(UI.make_stars(merc.tier, 13))
		one.add_child(Icons.number("hp", "HP", "%d / %d" % [merc.hp, merc.max_hp], "", 16, 15))





func _cards_now() -> Dictionary:
	var all:= {}
	for merc in Battle.party:
		var mine:= {}
		for path in merc.cards:
			var card: CardData = merc.card_data(path)
			mine[path] = [int(merc.cards[path]), _card_sign(card), card]
		all[merc.get_instance_id()] = mine
	return all


static func _card_sign(card: CardData) -> String:
	return "%s|%s|%s|%d|%d|%d" % [card.resource_path, card.fitting, card.fitting2, card.cost, card.damage, card.block]



static func changed_cards(before: Dictionary, after: Dictionary, party: Array) -> Array:
	var found:= []
	for merc in party:
		var key: int = merc.get_instance_id()
		var was: Dictionary = before.get(key, {})
		var now: Dictionary = after.get(key, {})
		var gone:= []
		var added:= []
		for path in now:
			if was.has(path):
				if was[path][1] != now[path][1]:
					found.append([merc, was[path][2], now[path][2]])
				elif now[path][0] > was[path][0]:
					added.append(now[path][2])
				elif now[path][0] < was[path][0]:
					gone.append(was[path][2])
			else:
				added.append(now[path][2])
		for path in was:
			if not now.has(path):
				gone.append(was[path][2])

		for i in maxi(gone.size(), added.size()):
			found.append([merc, gone[i] if i < gone.size() else null, added[i] if i < added.size() else null])
	return found


func _show_changed_cards(before: Dictionary) -> void:

	var party: Array = Battle.party.filter(func(merc): return before.has(merc.get_instance_id()))
	for change in changed_cards(before, _cards_now(), party):
		gained_row.add_child(_changed_tile(change[0], change[1], change[2]))
	gained_row.visible = gained_row.get_child_count() > 0



func _changed_tile(merc: Merc, was: CardData, now: CardData) -> Control:
	var shown: CardData = now if now != null else was
	var tile:= Button.new()
	tile.name = "ChangedCard"
	tile.flat = false
	tile.focus_mode = Control.FOCUS_NONE
	tile.text = L.t("event.ui.changed_card", { "name": MercTypes.shown_name(merc.display_name), "card": shown.shown_name() })
	tile.add_theme_font_size_override("font_size", UI.fs(16))
	tile.add_theme_color_override("font_color", RESULT_COLOR)
	tile.mouse_entered.connect(_show_card_pair.bind(tile, merc, was, now))
	tile.mouse_exited.connect(_hide_card_pair)
	tile.pressed.connect(func():
		if find_child("CardPair", false, false) != null:
			_hide_card_pair()
		else:
			_show_card_pair(tile, merc, was, now))
	return tile


func _show_card_pair(tile: Control, merc: Merc, was: CardData, now: CardData) -> void:
	_hide_card_pair()
	if not is_instance_valid(tile) or not tile.is_inside_tree():
		return
	var panel:= PanelContainer.new()
	panel.name = "CardPair"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 30
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.065, 0.06, 0.96)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	row.add_child(_pair_side(L.t("event.ui.card_before"), was, merc))
	var arrow:= UI.make_label("→", 34)
	arrow.add_theme_color_override("font_color", GOLD_COLOR)
	arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(arrow)
	row.add_child(_pair_side(L.t("event.ui.card_after"), now, merc))

	if now != null:
		var new_fits:= []
		for id in [now.fitting, now.fitting2]:
			if id != "" and (was == null or not id in [was.fitting, was.fitting2]):
				new_fits.append(id)
		if not new_fits.is_empty():
			var outer:= VBoxContainer.new()
			outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			outer.add_theme_constant_override("separation", 6)
			panel.remove_child(row)
			outer.add_child(row)
			for id in new_fits:
				var line:= HBoxContainer.new()
				line.add_theme_constant_override("separation", 6)
				line.mouse_filter = Control.MOUSE_FILTER_IGNORE
				line.add_child(Fittings.chip(id, 28))
				var about:= UI.make_label(L.t("event.ui.fit_added", { "name": Fittings.fitting_name(id), "text": Fittings.text_on(now, id) }), 15)
				about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				about.custom_minimum_size.x = CardView.SIZE.x * PAIR_RATIO * 2.0
				about.add_theme_color_override("font_color", RESULT_COLOR)
				line.add_child(about)
				outer.add_child(line)
			panel.add_child(outer)
	add_child(panel)
	panel.reset_size()
	var size_now:= panel.get_combined_minimum_size()
	var screen:= get_viewport_rect().size
	var rect:= tile.get_global_rect()
	var spot:= Vector2(rect.get_center().x - size_now.x / 2.0, rect.position.y - size_now.y - 8.0)
	if spot.y < 4.0:
		spot.y = rect.end.y + 8.0
	spot.x = clampf(spot.x, 4.0, maxf(screen.x - size_now.x - 4.0, 4.0))
	spot.y = clampf(spot.y, 4.0, maxf(screen.y - size_now.y - 4.0, 4.0))
	panel.global_position = spot


func _pair_side(caption: String, card: CardData, merc: Merc) -> Control:
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head:= UI.make_label(caption, 18)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", GOLD_COLOR)
	column.add_child(head)
	if card == null:
		var none:= UI.make_label(L.t("event.ui.card_none"), 18)
		none.custom_minimum_size = CardView.SIZE * PAIR_RATIO
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		column.add_child(none)
		return column
	var small:= CardView.make_small(card, merc.card_tier(), PAIR_RATIO)
	small.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(small)
	return column


func _hide_card_pair() -> void:
	var old:= find_child("CardPair", false, false)
	if old != null:
		remove_child(old)
		old.queue_free()
