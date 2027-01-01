extends RefCounted







const GOLD:= Color(1.0, 0.85, 0.4)
const SUB:= Color(0.75, 0.8, 0.9)
const RED:= Color(1.0, 0.45, 0.4)
const GOOD:= Color(0.6, 0.95, 0.6)
const FACE:= 56

const WIDTH:= 290

const POPUP_WIDTH:= 820

const DECK_WIDTH:= 290

static var popup: Control = null
static var popup_owner: Control = null





static func card(merc: Merc, host: Control, hover: AudioStreamPlayer = null, opts: Dictionary = {}) -> Button:
	var width: int = int(opts.get("width", WIDTH))
	var reason: String = String(opts.get("reason", ""))
	var selected: bool = opts.get("selected", false)
	var button:= Button.new()
	button.name = String(opts.get("name", "MercPick"))
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = reason != ""
	button.set_meta("pick_merc", merc)
	button.set_meta("merc_pick_card", true)

	if not Settings.touch_mode():
		button.set_meta("detail", { "kind": "combatant", "who": merc })
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.border_color = Color(0.35, 0.37, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	var lit:= style.duplicate() as StyleBoxFlat
	lit.bg_color = Color(GOLD, 0.16)
	lit.border_color = GOLD
	lit.set_border_width_all(3)
	for state in ["normal", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, lit if selected else style)
	button.add_theme_stylebox_override("hover", lit)
	button.add_theme_stylebox_override("hover_pressed", lit)
	if reason != "":
		button.modulate = Color(1, 1, 1, 0.5)
	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 6)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(margin)
	button.clip_contents = true

	var vertical: bool = opts.get("vertical", false)
	var line: BoxContainer = VBoxContainer.new() if vertical else HBoxContainer.new()
	line.add_theme_constant_override("separation", 2 if vertical else 8)
	margin.add_child(line)
	var face:= TextureRect.new()
	face.texture = merc.image
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(UI.px(FACE), UI.px(FACE)) if not vertical else Vector2(0, UI.px(44))
	face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	face.modulate = merc.portrait_tint()
	line.add_child(face)
	var text_width: float = width - 12.0 - (0.0 if vertical else UI.px(FACE) + 8.0)
	var right:= VBoxContainer.new()
	right.add_theme_constant_override("separation", 1)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.custom_minimum_size.x = text_width
	line.add_child(right)

	var name_label:= _label(merc.called(), 15, GOLD if selected or merc.keystone else Color.WHITE, text_width)
	name_label.name = "PickName"
	right.add_child(name_label)

	var job:= HFlowContainer.new()
	job.add_theme_constant_override("h_separation", 4)
	job.add_theme_constant_override("v_separation", 0)
	job.add_child(_label(merc.job_name, 12, SUB, 0.0))
	job.add_child(UI.make_stars(merc.tier, 12))
	right.add_child(job)

	right.add_child(_label(line_text(merc), 12, SUB, text_width))

	var stats:= HFlowContainer.new()
	stats.add_theme_constant_override("h_separation", 6)
	stats.add_theme_constant_override("v_separation", 0)
	right.add_child(stats)
	stats.add_child(Icons.number("hp", "HP", "%d / %d" % [merc.hp, merc.max_hp], "", 16, 12, RED if merc.hp * 2 <= merc.max_hp else Color.WHITE))
	for slot in Equipment.SLOTS:
		var slot_id:= merc.slot_item(slot)
		var gear:= TextureRect.new()
		gear.name = "PickGear_" + slot
		gear.texture = Equipment.icon(slot_id) if slot_id != "" else Icons.texture("slot_armor" if slot == Equipment.ARMOR else "slot_weapon")
		gear.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gear.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gear.custom_minimum_size = Vector2(UI.px(20), UI.px(20))
		if slot_id == "":
			gear.modulate = Color(1, 1, 1, 0.35)
		stats.add_child(gear)

	var marks: Array = []
	if merc.crown != "":
		marks.append(Crowns.ally_chip(merc.crown, merc.tier, 16))
	marks.append_array(Traits.chips(merc.traits, 16))
	if not marks.is_empty():
		var marks_row:= Icons.row(marks)
		marks_row.name = "PickTraits"
		marks_row.alignment = FlowContainer.ALIGNMENT_BEGIN
		right.add_child(marks_row)

	for extra in opts.get("lines", []):
		if String(extra[0]) != "":
			right.add_child(_label(String(extra[0]), 12, extra[1] if extra.size() > 1 else SUB, text_width))
	if reason != "":
		var why:= _label(reason, 12, RED, text_width)
		why.name = "PickReason"
		right.add_child(why)

	_quiet(margin)
	var fit:= func() -> void:
		if is_instance_valid(button) and is_instance_valid(margin):
			button.custom_minimum_size = Vector2(width, margin.get_combined_minimum_size().y)
	margin.minimum_size_changed.connect(fit)
	fit.call()
	attach(button, merc, host, hover, String(opts.get("tip_extra", "")))
	return button



static func line_text(merc: Merc) -> String:
	var line_name:= MercTypes.line_name(merc.line())
	if merc.path == "":
		return L.t("merc_pick.line_only", { "line": line_name })
	return L.t("merc_pick.line_path", { "line": line_name, "path": Paths.path_name(merc.path) })



static func attach(target: Control, merc: Merc, host: Control, hover: AudioStreamPlayer = null, tip_extra: String = "") -> void:
	target.set_meta("pick_merc", merc)
	target.tooltip_text = ""
	target.mouse_entered.connect(func():
		if not Settings.touch_mode() and is_instance_valid(target):
			open_popup(target, merc, host, hover, false, tip_extra))
	target.mouse_exited.connect(func():
		if popup_owner == target and popup != null and is_instance_valid(popup) and not popup.get_meta("pinned", false):
			close_popup())
	target.tree_exiting.connect(func():
		if popup_owner == target:
			close_popup())
	target.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
			target.accept_event()
			if Settings.touch_mode():
				open_popup(target, merc, host, hover, true, tip_extra)
			else:
				open_deck(merc, host, hover))



static func open_deck(merc: Merc, host: Control, hover: AudioStreamPlayer = null) -> Control:
	close_popup()
	if host == null or not is_instance_valid(host):
		return null
	var view:= DeckView.open(host, hover, DeckView.BY_OWNER, merc)
	view.z_index = 95
	view.set_meta("merc_pick_deck", true)
	UI.mark_modal(view)
	return view


static func close_popup() -> void:
	if popup != null and is_instance_valid(popup):
		if popup.has_meta("catcher"):
			var catcher: Node = popup.get_meta("catcher")
			if is_instance_valid(catcher):
				catcher.queue_free()
		popup.queue_free()
	popup = null
	popup_owner = null



static func open_popup(target: Control, merc: Merc, host: Control, hover: AudioStreamPlayer = null, pinned: bool = false, tip_extra: String = "") -> Control:
	close_popup()
	if host == null or not is_instance_valid(host) or not target.is_inside_tree():
		return null
	var panel:= PanelContainer.new()
	panel.name = "MercPickPopup"
	panel.top_level = true
	panel.z_index = 96
	panel.add_to_group(UI.CUSTOM_TIP_GROUP)
	panel.set_meta("pinned", pinned)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP if pinned else Control.MOUSE_FILTER_IGNORE
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.118, 0.092, 0.072, 0.97)
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	var box:= fill(merc, POPUP_WIDTH - 20, tip_extra)
	panel.add_child(box)
	if pinned:
		var see:= UI.make_button(L.t("merc_pick.see_cards"), hover)
		see.name = "MercPickSeeCards"
		see.custom_minimum_size = Vector2(220, UI.PRESS_MIN)
		see.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		see.pressed.connect(func(): open_deck(merc, host, hover))
		box.add_child(see)

		var catcher:= Control.new()
		catcher.name = "MercPickCatcher"
		catcher.top_level = true
		catcher.z_index = 95
		catcher.mouse_filter = Control.MOUSE_FILTER_STOP
		catcher.position = Vector2.ZERO
		catcher.size = host.get_viewport_rect().size
		catcher.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
				close_popup())
		host.add_child(catcher)
		panel.set_meta("catcher", catcher)
	else:
		_quiet(panel)

		var hint_text:= Settings.guide_t("merc_pick.hint", {}, host)
		if hint_text != "":
			var hint:= _label(hint_text, 12, SUB, POPUP_WIDTH - 20)
			hint.name = "MercPickHint"
			box.add_child(hint)
	host.add_child(panel)
	popup = panel
	popup_owner = target
	var place:= func() -> void:
		if is_instance_valid(panel) and is_instance_valid(target) and target.is_inside_tree():
			_place(panel, target)
	panel.resized.connect(place)
	panel.reset_size()
	place.call()
	return panel



static func fill(merc: Merc, width: float, tip_extra: String = "") -> VBoxContainer:
	var box:= VBoxContainer.new()
	box.name = "MercPickBox"
	box.custom_minimum_size.x = width
	box.add_theme_constant_override("separation", 3)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	var title:= UI.make_label(merc.called(), 17)
	title.add_theme_color_override("font_color", GOLD)
	head.add_child(title)
	var job:= UI.make_job_line(merc.job_name, merc.tier, 13, SUB)
	head.add_child(job)
	var numbers:= HFlowContainer.new()
	numbers.add_theme_constant_override("h_separation", 12)
	box.add_child(numbers)
	numbers.add_child(_label(line_text(merc), 13, SUB, 0.0))
	numbers.add_child(Icons.number("hp", "HP", "%d / %d" % [merc.hp, merc.max_hp], "", 16, 13))
	if merc.max_armor() > 0:
		numbers.add_child(Icons.number("armor", L.t("map_screen.armor"), merc.armor_text(), "", 16, 13))
	numbers.add_child(Icons.number("wage", L.t("map_screen.wage"), str(merc.wage()), "", 16, 13, GOLD))
	if tip_extra != "":
		box.add_child(_label(tip_extra, 13, GOOD, width))
	var columns:= HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	box.add_child(columns)
	var deck_width: float = minf(DECK_WIDTH, width * 0.4)
	var left_width: float = width - deck_width - 14.0
	var left:= VBoxContainer.new()
	left.add_theme_constant_override("separation", 2)
	left.custom_minimum_size.x = left_width
	columns.add_child(left)

	for row in Icons.merc_lines(merc, 18, 12):
		left.add_child(row)

		for text in row.find_children("*", "", true, false):
			if (text is Label and (text as Label).autowrap_mode != TextServer.AUTOWRAP_OFF) or text is RichTextLabel:
				(text as Control).custom_minimum_size.x = maxf((text as Control).custom_minimum_size.x, left_width - UI.px(18) - 8.0)
	var right:= VBoxContainer.new()
	right.name = "MercPickRight"
	right.add_theme_constant_override("separation", 1)
	right.custom_minimum_size.x = deck_width
	columns.add_child(right)
	if merc.technique_card() != null:
		right.add_child(_label(L.t("camp.technique_line", { "card": merc.technique_card().shown_name() }), 13, SUB, deck_width))

	var deck_title:= _label(L.t("merc_pick.deck_title", { "count": merc.card_count(), "limit": Merc.CARD_LIMIT }), 13, GOLD, deck_width)
	deck_title.name = "MercPickDeckTitle"
	right.add_child(deck_title)
	var deck:= VBoxContainer.new()
	deck.name = "MercPickDeck"
	deck.add_theme_constant_override("separation", 0)
	right.add_child(deck)
	for entry in deck_entries(merc):
		deck.add_child(_label(entry[0], 13, entry[1], deck_width))
	return box



static func deck_entries(merc: Merc) -> Array:
	var made:= []
	for path in merc.cards:
		var data:= load(path) as CardData
		if data == null:
			continue
		var text:= L.t("merc_pick.card", { "mark": L.t("merc_pick.signature") if data.technique else "", "card": data.shown_name(), "cost": data.cost_text() })
		if int(merc.cards[path]) > 1:
			text += L.t("merc_pick.count", { "n": merc.cards[path] })
		var fitted: PackedStringArray = []
		for fitting_id in [merc.fitting_on(path), merc.second_fitting_on(path)]:
			if fitting_id != "":
				fitted.append(Fittings.fitting_name(fitting_id))
		if not fitted.is_empty():
			text += L.t("merc_pick.fitted", { "list": L.t("camp.sep").join(fitted) })
		var color:= Color.WHITE
		if path in [Merc.WOUND_CARD, Merc.NIGHTMARE_CARD, Merc.BURDEN_CARD]:
			color = RED
		elif not fitted.is_empty():
			color = GOOD
		elif data.technique:
			color = GOLD
		made.append([text, color])
	return made



static func _place(panel: Control, target: Control) -> void:
	var view: Vector2 = panel.get_viewport_rect().size
	var rect:= target.get_global_rect()
	var need:= panel.get_combined_minimum_size()
	panel.size = need
	var room_y: float = view.y - 16.0
	var shrink: float = minf(1.0, room_y / maxf(need.y, 1.0))
	panel.scale = Vector2(shrink, shrink)
	var shown:= need * shrink
	var x: float = rect.end.x + 6.0
	var y: float = clampf(rect.position.y, 8.0, maxf(view.y - shown.y - 8.0, 8.0))
	if x + shown.x > view.x - 8.0:
		x = rect.position.x - shown.x - 6.0
	if x < 8.0:

		x = clampf(rect.get_center().x - shown.x / 2.0, 8.0, maxf(view.x - shown.x - 8.0, 8.0))
		if rect.end.y + 6.0 + shown.y <= view.y - 8.0:
			y = rect.end.y + 6.0
		elif rect.position.y - 6.0 - shown.y >= 8.0:
			y = rect.position.y - 6.0 - shown.y
	panel.global_position = Vector2(x, y)



static func _quiet(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
			(child as Control).tooltip_text = ""
			if child.has_meta("detail"):
				child.remove_meta("detail")
		_quiet(child)


static func _label(text: String, font_size: int, color: Color, width: float) -> Label:
	var label:= UI.make_label(text, font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if width > 0.0:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = width
	return label
