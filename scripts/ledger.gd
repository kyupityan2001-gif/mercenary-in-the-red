class_name Ledger
extends RefCounted






const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)
const RED:= Color(1.0, 0.45, 0.4)
const GREEN:= Color(0.55, 0.9, 0.55)

const BAR_WIDTH:= 80.0
const NAME_WIDTH:= 190.0



static func set_gold(row: HBoxContainer, value: int = Run.gold) -> void:
	var label:= row.get_child(1) as Label
	label.text = Run.gold_text(value)
	label.add_theme_color_override("font_color", RED if value < 0 else GOLD_COLOR)

	row.tooltip_text = purse_tip(value, row.get_meta("purse_note", ""))
	(row.get_child(0) as Control).tooltip_text = row.tooltip_text




static func purse_tip(value: int = Run.gold, note: String = "") -> String:
	var lines: PackedStringArray = [L.t("ledger.purse", { "gold": Run.gold_text(value) })]
	if Vows.active("no_debt") or Run.debt_limit() <= 0:
		lines.append(limit_text())
		lines.append(L.t("ledger.can_use", { "amount": maxi(value, 0) }))
	else:
		lines.append(L.t("ledger.limit_plain", { "limit": Run.debt_limit() }))
		var room:= value + Run.debt_limit()
		lines.append(L.t("ledger.room", { "room": room }) if room > 0 else L.t("ledger.no_more_credit"))

		if Run.wages_due() > 0:
			lines.append(depart_line())
	if note != "":
		lines.append(note)
	return "\n" \
		.join(lines)





static func debt_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	if Run.gold >= 0 and Run.over_limit_after_depart() <= 0:
		return lines
	if Run.interest_due() > 0:
		lines.append(L.t("ledger.interest", { "amount": Run.interest_due() }))
	if Run.collector_off == Run.act:
		lines.append(L.t("ledger.no_collector_here"))
	elif Run.collector_on_depart():
		lines.append(L.t("ledger.collector_coming"))
	elif Run.wages_due() > 0 and Run.debt_limit() > 0:
		lines.append(depart_line())
	else:
		lines.append(L.t("ledger.credit_left", { "amount": Run.credit_left() }))
	return lines




static func depart_line(short:= false) -> String:
	var after:= Run.gold_after_depart()
	var paid: String = L.t("ledger.depart_paid", { "wage": Run.wages_due() }) if Run.interest_due() <= 0 else L.t("ledger.depart_paid_interest", { "wage": Run.wages_due(), "interest": Run.interest_due() })
	var over:= Run.over_limit_after_depart()
	var tail:= "_short" if short else ""
	if over > 0:
		return L.t("ledger.depart_over" + tail, { "gold": Run.gold_text(after), "paid": paid, "over": over })
	if after <= -Run.debt_limit():
		return L.t("ledger.depart_at_limit" + tail, { "gold": Run.gold_text(after), "paid": paid })
	return L.t("ledger.depart_room" + tail, { "gold": Run.gold_text(after), "paid": paid, "left": after + Run.debt_limit() })



static func debt_help() -> String:
	return L.t("ledger.debt_help", { "limit": Run.debt_limit(), "percent": Run.INTEREST_PERCENT, "minimum": Run.INTEREST_MIN, "credit": Run.CREDIT_PERCENT })



static func limit_text() -> String:
	if Vows.active("no_debt"):
		return L.t("ledger.no_debt_oath")
	if Run.debt_limit() <= 0:
		return L.t("ledger.no_debt")
	return L.t("ledger.limit", { "limit": Run.debt_limit() })



static func limit_label(font_size: int = 12) -> RichTextLabel:
	var label:= Icons.rich_label(limit_text(), font_size, Color(0.75, 0.75, 0.8), false, font_size + 2)
	label.name = "DebtLimit"
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_STOP
	label.tooltip_text = debt_help()
	return label



static func debt_row(font_size: int = 12) -> Label:
	var lines:= debt_lines()
	if lines.is_empty():
		return null
	var label:= UI.make_label(L.t("ledger.sep.wide").join(lines), font_size)
	label.add_theme_color_override("font_color", RED)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.mouse_filter = Control.MOUSE_FILTER_STOP
	label.tooltip_text = debt_help()
	return label



static func lines(scope: String, title: String) -> PackedStringArray:
	var page: Dictionary = Run.books.get(scope, {})
	var totals:= Run.book_totals(scope)
	var result: PackedStringArray = []
	result.append("—— %s ——" % title)
	for side in [[L.t("ledger.income"), "in_", Run.INCOME_KINDS, totals[0]], [L.t("ledger.expenses"), "out_", Run.EXPENSE_KINDS, totals[1]]]:
		var parts: PackedStringArray = []
		for kind in side[2]:
			if page.get(side[1] + kind, 0) > 0:
				parts.append("%s %d" % [L.t(side[2][kind]), page[side[1] + kind]])
		result.append("%s %d%s" % [side[0], side[3], L.t("ledger.parts", { "list": L.t("ledger.sep.list").join(parts) }) if not parts.is_empty() else ""])
	var net: int = totals[0] - totals[1]
	result.append(L.t("ledger.net_line", { "sign": L.t("ledger.plus") if net >= 0 else "−", "amount": absi(net), "word": L.t("ledger.in_black") if net >= 0 else L.t("ledger.in_red") }))

	var sold: int = int(page.get("in_" + Trade.BOOK, 0))
	var bought: int = int(page.get("out_" + Trade.BOOK, 0))
	if sold > 0 or bought > 0:
		result.append(L.t("ledger.trade_line", { "sign": L.t("ledger.plus") if sold >= bought else "−", "amount": absi(sold - bought), "sold": sold, "bought": bought }))
	return result



static func open(host: Control, hover_sound: AudioStreamPlayer, last_only: bool = false) -> ColorRect:
	Sfx.play("open")
	var overlay:= ColorRect.new()
	overlay.name = "Ledger"
	overlay.color = Color(0, 0, 0, 0.8)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 58
	UI.mark_modal(overlay)
	host.add_child(overlay)
	if hover_sound == null:
		hover_sound = UI.make_hover_sound()
		overlay.add_child(hover_sound)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UI.make_label(L.t("ledger.title_last") if last_only else L.t("ledger.title"), 28))
	var columns:= HBoxContainer.new()
	columns.add_theme_constant_override("separation", 36)
	box.add_child(columns)
	if last_only:
		columns.add_child(_make_page("last", L.t("ledger.page_last", { "act": WorldMap.act_name(Run.books.get("last_act", 0)) })))
	else:
		columns.add_child(_make_page("act", L.t("ledger.page_now", { "act": WorldMap.act_name(Run.act) })))
		columns.add_child(_make_page("run", L.t("ledger.page_run")))

	var purse:= UI.make_label(L.t("ledger.purse_line", { "gold": Run.gold_text(), "debt": L.t("ledger.purse_debt", { "lines": L.t("ledger.sep.wide").join(debt_lines()) }) if Run.gold < 0 else "" }), 16)
	purse.add_theme_color_override("font_color", RED if Run.gold < 0 else GOLD_COLOR)
	purse.mouse_filter = Control.MOUSE_FILTER_STOP
	purse.tooltip_text = "%s\n\n%s" \

		%[purse_tip(), debt_help()]

	var purse_row:= HBoxContainer.new()
	purse_row.alignment = BoxContainer.ALIGNMENT_CENTER
	purse_row.add_theme_constant_override("separation", 4)
	purse_row.add_child(Icons.chip("gold", L.t("ledger.purse_word"), "", 20))
	purse_row.add_child(purse)
	box.add_child(purse_row)
	# 借金の限度（いくらまで赤字でいられるか）
	var limit_row:= CenterContainer.new()
	var limit:= limit_label(16)
	limit.add_theme_color_override("default_color", Color(0.95, 0.75, 0.55))
	limit_row.add_child(limit)
	box.add_child(limit_row)
	var close:= UI.make_button(L.t("ledger.close"), hover_sound)
	close.custom_minimum_size = Vector2(200, 46)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(overlay.queue_free)
	box.add_child(close)

	fit_rows.call_deferred(panel, maxf(host.get_viewport_rect().size.y, 720.0) - 24.0)
	return overlay






static func _make_page(scope: String, title: String, two_columns: bool = false, given = null) -> VBoxContainer:
	var page: Dictionary = given if given is Dictionary else Run.books.get(scope, {})
	var totals:= page_totals(page)
	var outer:= VBoxContainer.new()
	outer.add_theme_constant_override("separation", 4)
	outer.custom_minimum_size.x = 360
	var head:= UI.make_label(title, 18)
	head.add_theme_color_override("font_color", GOLD_COLOR)
	outer.add_child(head)
	var rows_scroll:= ScrollContainer.new()
	rows_scroll.name = "LedgerRows"
	rows_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	rows_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(rows_scroll)
	var sides_box: BoxContainer = HBoxContainer.new() if two_columns else VBoxContainer.new()
	sides_box.add_theme_constant_override("separation", 28 if two_columns else 4)
	sides_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_scroll.add_child(sides_box)
	var column: VBoxContainer = outer
	var longest:= 1
	for key in page:
		longest = maxi(longest, page[key])
	for side in [[L.t("ledger.income"), "in_", Run.INCOME_KINDS, GREEN, totals[0], L.t("ledger.plus")], [L.t("ledger.expenses"), "out_", Run.EXPENSE_KINDS, RED, totals[1], "−"]]:
		column = VBoxContainer.new()
		column.add_theme_constant_override("separation", 4)
		column.custom_minimum_size.x = 360
		sides_box.add_child(column)

		var side_row:= HBoxContainer.new()
		side_row.name = "Side_" + String(side[1]).trim_suffix("_")
		side_row.add_theme_constant_override("separation", 6)
		column.add_child(side_row)
		var side_label:= Icons.number("gold", side[0], side[0], "", 18, 16, side[3])
		side_label.alignment = BoxContainer.ALIGNMENT_BEGIN
		side_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		side_row.add_child(side_label)
		var side_total:= UI.make_label("%s%d" % [side[5] if side[4] > 0 else "", side[4]], 17)
		side_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		side_total.add_theme_color_override("font_color", side[3])
		side_row.add_child(side_total)
		var grid:= GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 0 if two_columns else 2)
		var rows:= 0
		for kind in side[2]:
			var amount: int = page.get(side[1] + kind, 0)
			if amount <= 0:
				continue
			rows += 1
			grid.add_child(Icons.chip(kind_icon(side[1], kind), L.t(side[2][kind]), "", 18))
			var name_label:= UI.make_label(L.t(side[2][kind]), 14)
			name_label.custom_minimum_size.x = NAME_WIDTH
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			name_label.add_theme_color_override("font_color", SUB_COLOR)
			UI.fit_text(name_label, 14, 11)
			grid.add_child(name_label)
			var track:= Control.new()
			track.custom_minimum_size = Vector2(BAR_WIDTH, 12)
			track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			grid.add_child(track)
			var back:= ColorRect.new()
			back.color = Color(1, 1, 1, 0.06)
			back.size = Vector2(BAR_WIDTH, 12)
			track.add_child(back)
			var bar:= ColorRect.new()
			bar.color = Color(side[3], 0.8)
			bar.size = Vector2(maxf(BAR_WIDTH * amount / longest, 2.0), 12)
			track.add_child(bar)
			var number:= UI.make_label("%s%d" % [side[5], amount], 14)
			number.custom_minimum_size.x = 48
			number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			number.add_theme_color_override("font_color", side[3])
			grid.add_child(number)
		if rows > 0:
			var indent:= MarginContainer.new()
			indent.add_theme_constant_override("margin_left", 14)
			indent.add_child(grid)
			column.add_child(indent)
		else:
			grid.free()
			var none:= UI.make_label(L.t("ledger.none_yet"), 13)
			none.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			none.add_theme_color_override("font_color", Color(SUB_COLOR, 0.6))
			column.add_child(none)
	column = outer
	var rule:= ColorRect.new()
	rule.color = Color(GOLD_COLOR, 0.35)
	rule.custom_minimum_size = Vector2(0, 1)
	column.add_child(rule)
	var net: int = totals[0] - totals[1]
	var net_label:= UI.make_label(L.t("ledger.net_big", { "sign": L.t("ledger.plus") if net >= 0 else "−", "amount": absi(net) }), 18)
	net_label.name = "Net"
	net_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	net_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	net_label.add_theme_color_override("font_color", Color.WHITE if net >= 0 else RED)
	var net_row:= HBoxContainer.new()
	net_row.add_theme_constant_override("separation", 4)
	net_row.add_child(Icons.chip("gold", L.t("ledger.net_word"), "", 20))
	net_row.add_child(net_label)
	net_row.add_child(_balance_badge(net >= 0))
	column.add_child(net_row)

	var sold: int = int(page.get("in_" + Trade.BOOK, 0))
	var bought: int = int(page.get("out_" + Trade.BOOK, 0))
	if sold > 0 or bought > 0:
		var trade_label:= UI.make_label(L.t("ledger.trade_big", { "sign": L.t("ledger.plus") if sold >= bought else "−", "amount": absi(sold - bought) }), 15)
		trade_label.name = "TradeProfit"
		trade_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		trade_label.add_theme_color_override("font_color", Trade.COLOR)
		column.add_child(trade_label)
	return column




static func fit_rows(whole: Control, room: float) -> void:
	if not is_instance_valid(whole):
		return
	var scrolls: Array = whole.find_children("LedgerRows", "ScrollContainer", true, false)
	var over: float = whole.get_combined_minimum_size().y - room
	if over <= 0.0:
		return
	for scroll in scrolls:
		var full: float = (scroll.get_child(0) as Control).get_combined_minimum_size().y
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		scroll.custom_minimum_size.y = maxf(80.0, full - over)



static func _balance_badge(black: bool) -> PanelContainer:
	var badge:= PanelContainer.new()
	badge.name = "BalanceBadge"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(GREEN if black else RED, 0.25)
	style.border_color = GREEN if black else RED
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 8
	style.content_margin_right = 8
	badge.add_theme_stylebox_override("panel", style)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var word:= UI.make_label(L.t("ledger.in_black") if black else L.t("ledger.in_red"), 15)
	word.add_theme_color_override("font_color", GREEN if black else RED)
	badge.add_child(word)
	return badge



const KIND_ICONS:= {
	"in_contract": "map_fight", "in_gear": "slot_weapon", "in_material": "fang", "in_goods": "loot_sack", "in_plunder": "intent_steal",
	"in_bounty": "crown_bounty", "in_quest": "quest_courier", "in_deposit": "quest_courier", "in_dirty": "quest_raid", "in_loot": "loot_sack",
	"in_ransom": "sur_ransom", "in_trophy": "spoil_trophy", "in_grave": "spoil_grave", "in_event": "map_event", "in_chest": "map_chest",
	"out_wage": "wage", "out_hire": "sur_hire", "out_shop": "map_town", "out_heal": "intent_heal", "out_repair": "intent_repair", "out_event": "map_event",
	"in_head": "enemy_head", "in_war_chest": "locked_chest", "out_momentum": "war_purse",
}
static func kind_icon(prefix: String, kind: String) -> String:
	var id: String = KIND_ICONS.get(prefix + kind, "gold")
	return id if Icons.texture(id) != null else "gold"



static func show_last(host: Control, hover_sound: AudioStreamPlayer) -> ColorRect:
	if not Run.books.get("show_last", false):
		return null
	Run.books["show_last"] = false
	return open(host, hover_sound, true)






static func page_totals(page: Dictionary) -> Array:
	var totals:= [0, 0]
	for key in page:
		totals[0 if String(key).begins_with("in_") else 1] += page[key]
	return totals
