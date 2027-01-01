class_name SmithyView
extends RefCounted







const Battle:= preload("res://scripts/battle.gd")

const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)
const ALERT_COLOR:= Color(1.0, 0.55, 0.4)
const PICKED_COLOR:= Color(0.36, 0.31, 0.2, 0.95)

const GRADE_ROWS:= [Grades.RARE, Grades.FINE, Grades.GOOD, Grades.COMMON]

const PICK_WIDTH:= 92

const BUTTON_WIDTH:= 230



static func picked_keys(camp) -> Array:
	var keep: Array = []
	for pick in camp.smith_picks:
		var one:= Smithy.entry(pick["key"])
		if not one.is_empty() and one["id"] == pick["id"]:
			keep.append(pick)
	camp.smith_picks = keep
	return keep.map(func(pick): return pick["key"])



static func chosen_family(camp, picked: Array) -> String:
	var family: String = camp.smith_family
	return family if family != "" and Smithy.family_counts(picked).has(family) else ""



static func pick_family(camp, family: String) -> void:
	if camp.smith_family == family:
		camp.smith_family = ""
		Sfx.play("toggle_off")
	else:
		camp.smith_family = family
		Sfx.play("toggle_on")
	camp._refresh_store()



static func reforge_ready(picked: Array) -> bool:
	if picked.size() != Smithy.NEED or picked[0]["grade"] not in Smithy.MATERIAL_GRADES:
		return false
	return not picked.any(func(one): return one["grade"] != picked[0]["grade"] or one["slot"] != picked[0]["slot"])



static func toggle(camp, key: String) -> void:
	for i in camp.smith_picks.size():
		if camp.smith_picks[i]["key"] == key:
			camp.smith_picks.remove_at(i)
			Sfx.play("toggle_off")
			camp._refresh_store()
			return
	if picked_keys(camp).size() >= Smithy.NEED:
		Sfx.play("deny")
		if camp.store_info != null:
			camp.store_info.text = L.t("smithy.full", { "n": Smithy.NEED })
		return
	var one:= Smithy.entry(key)
	if one.is_empty():
		return
	camp.smith_picks.append({ "key": key, "id": one["id"] })
	Sfx.play("toggle_on")
	camp._refresh_store()



static func fill(camp) -> void:
	var box: VBoxContainer = camp.store_box
	var keys:= picked_keys(camp)
	var intro:= UI.make_label(L.t("smithy.intro"), 14)
	intro.name = "SmithyIntro"
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(intro)
	if Vows.active("no_buy"):
		var vow:= UI.make_label(L.t("smithy.block.vow", { "vow": Vows.vow_name("poverty") }), 16)
		vow.name = "SmithyVow"
		vow.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		vow.add_theme_color_override("font_color", ALERT_COLOR)
		box.add_child(vow)
	var columns:= HBoxContainer.new()
	columns.name = "SmithyColumns"
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 16)
	box.add_child(columns)
	_fill_list(camp, columns, keys)
	_fill_plan(camp, columns, keys)



static func _fill_list(camp, columns: HBoxContainer, keys: Array) -> void:
	var all:= Smithy.materials()
	var stash_count:= all.filter(func(one): return one["where"] == "stash").size()
	var list: VBoxContainer = camp._make_gear_column(columns, L.t("smithy.list_head", { "stash": stash_count, "worn": all.size() - stash_count }), 1.0)
	list.get_parent().get_parent().name = "SmithyList"
	(list.get_parent() as ScrollContainer).name = "SmithyScroll"
	if all.is_empty():
		var none:= UI.make_label(L.t("smithy.none"), 15)
		none.name = "SmithyNone"
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		none.add_theme_color_override("font_color", SUB_COLOR)
		list.add_child(none)
		return
	var picked_grade:= ""
	if not keys.is_empty():
		picked_grade = Smithy.entry(keys[0]).get("grade", "")
	for grade in GRADE_ROWS:
		for slot in Equipment.SLOTS:
			var group: Array = all.filter(func(one): return one["grade"] == grade and one["slot"] == slot)
			if group.is_empty():
				continue
			var head:= UI.make_label(L.t("smithy.group", { "grade": Grades.grade_name(grade), "slot": Equipment.slot_name(slot), "n": group.size() })
				+(L.t("smithy.group_ready") if all.filter(func(one): return one["grade"] == grade).size() >= Smithy.NEED else ""), 16)
			head.name = "SmithyGroup_%s_%s" % [grade, slot]
			head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UI.fit_text(head, 16, 12)
			Grades.paint(head, grade)
			list.add_child(head)
			for one in group:
				list.add_child(_material_row(camp, one, one["key"] in keys, picked_grade != "" and grade != picked_grade))



static func _material_row(camp, one: Dictionary, picked: bool, other_grade: bool) -> Control:
	var panel:= PanelContainer.new()
	panel.name = "SmithyRow_%s" % one["key"].replace(":", "_")
	var style:= StyleBoxFlat.new()
	style.bg_color = PICKED_COLOR if picked else Color(0.14, 0.11, 0.086, 0.6)
	style.border_color = GOLD_COLOR if picked else Color(0.3, 0.32, 0.4)
	style.set_border_width_all(2 if picked else 1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 4
	style.content_margin_right = 6
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	panel.add_theme_stylebox_override("panel", style)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)
	var pick: Button = camp._make_action(L.t("smithy.unpick") if picked else L.t("smithy.pick"), toggle.bind(camp, one["key"]), true)
	pick.name = "SmithyPick_%s" % one["key"].replace(":", "_")
	pick.custom_minimum_size.x = PICK_WIDTH
	if picked:
		pick.add_theme_color_override("font_color", GOLD_COLOR)
	row.add_child(pick)
	row.add_child(Grades.item_chip(one["id"], 28))
	var text: String = one["label"]
	if one["where"] == "merc":
		text += L.t("smithy.worn_by", { "name": MercTypes.shown_name((one["merc"] as Merc).display_name) })
	var name_label:= UI.make_label(text, 15)
	name_label.name = "SmithyName"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.custom_minimum_size.x = 60
	UI.fit_text(name_label, 15, 12, true)
	name_label.mouse_filter = Control.MOUSE_FILTER_STOP
	Grades.paint(name_label, one["grade"])
	if other_grade:
		name_label.modulate = Color(1, 1, 1, 0.55)
	var id: String = one["id"]
	name_label.mouse_entered.connect(func():
		camp.store_info.text = L.t("camp.store.info", { "grade": Grades.grade_name(Grades.of_item(id)), "name": Equipment.item_name(id), "text": Equipment.describe(id) }))
	name_label.mouse_exited.connect(camp._store_hint)
	row.add_child(name_label)
	if one["heir"]:
		var heir_mark:= UI.make_label(L.t("smithy.heir_mark"), 13)
		heir_mark.add_theme_color_override("font_color", SUB_COLOR)
		heir_mark.tooltip_text = L.t("smithy.heir_tip")
		heir_mark.mouse_filter = Control.MOUSE_FILTER_STOP
		row.add_child(heir_mark)
	return panel



static func _fill_plan(camp, columns: HBoxContainer, keys: Array) -> void:
	var outer:= VBoxContainer.new()
	outer.name = "SmithyPlan"
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.size_flags_stretch_ratio = 1.0
	columns.add_child(outer)
	var scroll:= ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var panel:= PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	scroll.add_child(panel)
	var plan:= VBoxContainer.new()
	plan.add_theme_constant_override("separation", 3)
	panel.add_child(plan)
	var picked:= Smithy.entries(keys)
	var head_row:= HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 8)
	plan.add_child(head_row)

	var picks_row:= HBoxContainer.new()
	picks_row.add_theme_constant_override("separation", 8)
	plan.add_child(picks_row)
	var picks_box:= VBoxContainer.new()
	picks_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picks_box.add_theme_constant_override("separation", 3)
	picks_row.add_child(picks_box)
	var head:= UI.make_label(L.t("smithy.picked_head", { "n": picked.size(), "need": Smithy.NEED }), 17)
	head.name = "SmithyPickedHead"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_theme_color_override("font_color", GOLD_COLOR if picked.size() == Smithy.NEED else SUB_COLOR)
	head_row.add_child(head)
	var clear: Button = camp._make_action(L.t("smithy.clear"), func():
		camp.smith_picks.clear()
		camp.smith_family = ""
		Sfx.play("toggle_off")
		camp._refresh_store(), not picked.is_empty())
	clear.name = "SmithyClear"

	clear.custom_minimum_size.y = 30
	clear.add_theme_font_size_override("font_size", UI.fs(14))
	clear.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	picks_row.add_child(clear)
	for i in Smithy.NEED:
		var line:= HBoxContainer.new()
		line.add_theme_constant_override("separation", 6)
		line.custom_minimum_size.y = 26
		picks_box.add_child(line)
		var number:= UI.make_label("%d." % (i + 1), 15)
		number.add_theme_color_override("font_color", SUB_COLOR)
		number.custom_minimum_size.x = 22
		line.add_child(number)
		if i >= picked.size():
			var empty:= UI.make_label(L.t("smithy.slot_empty"), 15)
			empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			empty.add_theme_color_override("font_color", Color(0.55, 0.58, 0.66))
			line.add_child(empty)
			continue
		var one: Dictionary = picked[i]
		line.add_child(Grades.item_chip(one["id"], 26))
		var text: String = L.t("smithy.slot_line", { "name": one["label"], "grade": Grades.grade_name(one["grade"]), "slot": Equipment.slot_name(one["slot"]) })
		if one["where"] == "merc":
			text += L.t("smithy.worn_by", { "name": MercTypes.shown_name((one["merc"] as Merc).display_name) })
		var label:= UI.make_label(text, 15)
		label.name = "SmithySlot%d" % i
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.custom_minimum_size.x = 60
		UI.fit_text(label, 15, 11, true)
		Grades.paint(label, one["grade"])
		line.add_child(label)
	plan.add_child(HSeparator.new())
	var family:= chosen_family(camp, picked)
	if reforge_ready(picked):
		_family_row(camp, plan, picked, family)

	var modes_row:= HBoxContainer.new()
	modes_row.name = "SmithyModes"
	modes_row.add_theme_constant_override("separation", 12)
	plan.add_child(modes_row)
	for mode in Smithy.MODES:
		var block:= VBoxContainer.new()
		block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		block.add_theme_constant_override("separation", 4)
		modes_row.add_child(block)
		_mode_block(camp, block, mode, keys, picked, family)
	var master_note:= UI.make_label(L.t("smithy.master_done_note") if Run.smith_master else L.t("smithy.master_note"), 14)
	master_note.name = "SmithyMasterNote"

	master_note.visible = picked.is_empty() or picked[0]["grade"] == Grades.RARE
	master_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	master_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	master_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	master_note.add_theme_color_override("font_color", SUB_COLOR)
	plan.add_child(master_note)



static func _mode_block(camp, plan: VBoxContainer, mode: String, keys: Array, picked: Array, family: String = "") -> void:
	var title:= UI.make_label(L.t("smithy.%s.title" % mode), 18)

	title.visible = picked.size() < Smithy.NEED
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_color_override("font_color", GOLD_COLOR)
	plan.add_child(title)

	var sub:= UI.make_label(L.t("smithy.%s.sub" % mode), 14)
	sub.visible = picked.size() < Smithy.NEED
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub.add_theme_color_override("font_color", SUB_COLOR)
	plan.add_child(sub)
	var reason:= Smithy.block_reason(mode, keys, Battle.party, family)
	var line_text:= Smithy.plan_line(mode, keys, Battle.party, family)
	var line:= UI.make_label(line_text if line_text != "" else reason, 16)
	line.name = "SmithyLine_%s" % mode
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_theme_color_override("font_color", GOLD_COLOR if reason == "" else (ALERT_COLOR if line_text == "" else Color(1, 0.9, 0.7)))
	plan.add_child(line)

	if line_text != "" and reason != "":
		var why:= UI.make_label(reason, 15)
		why.name = "SmithyWhy_%s" % mode
		why.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		why.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		why.add_theme_color_override("font_color", ALERT_COLOR)
		plan.add_child(why)
	if mode == Smithy.COMBINE and line_text != "":
		var parts:= UI.make_label(Smithy.breakdown(mode, picked), 14)
		parts.name = "SmithyBreakdown"
		parts.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		parts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		parts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		parts.add_theme_color_override("font_color", SUB_COLOR)
		plan.add_child(parts)
	var holder:= CenterContainer.new()
	plan.add_child(holder)
	var button: Button = camp._make_action(L.t("smithy.%s.button" % mode), ask.bind(camp, mode), reason == "")
	button.name = "Smithy_%s" % mode
	button.custom_minimum_size = Vector2(BUTTON_WIDTH, 40)
	button.add_theme_font_size_override("font_size", UI.fs(18))
	camp._set_button_icon(button, "ui/smithy", 26)
	if reason != "":
		button.tooltip_text = reason
	holder.add_child(button)



static func _family_row(camp, plan: VBoxContainer, picked: Array, family: String) -> void:
	var grade_name:= Grades.grade_name(picked[0]["grade"])

	var flow:= HFlowContainer.new()
	flow.name = "SmithyFamilies"
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation", 4)
	flow.add_theme_constant_override("v_separation", 4)
	plan.add_child(flow)
	var counts:= Smithy.family_counts(picked)
	for one_family: String in counts:
		var n: int = counts[one_family]
		var button: Button = camp._make_action(L.t("smithy.family_button", { "family": Smithy.family_name(one_family), "n": n }), pick_family.bind(camp, one_family), true)
		button.name = "SmithyFamily_%s" % one_family
		button.custom_minimum_size = Vector2(0, 30)
		button.add_theme_font_size_override("font_size", UI.fs(14))
		button.tooltip_text = L.t("smithy.family_tip", { "grade": grade_name, "family": Smithy.family_name(one_family), "n": n })

		var chosen: bool = one_family == family
		var style:= StyleBoxFlat.new()
		style.bg_color = PICKED_COLOR if chosen else Color(0.18, 0.141, 0.11, 0.95)
		style.border_color = GOLD_COLOR if chosen else Color(0.36, 0.38, 0.46)
		style.set_border_width_all(2 if chosen else 1)
		style.set_corner_radius_all(5)
		style.content_margin_left = 6
		style.content_margin_right = 6
		style.content_margin_top = 2
		style.content_margin_bottom = 2
		var hover: StyleBoxFlat = style.duplicate()
		hover.border_color = GOLD_COLOR
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_stylebox_override("pressed", style)
		button.add_theme_stylebox_override("hover", hover)
		if chosen:
			button.add_theme_color_override("font_color", GOLD_COLOR)
			button.add_theme_color_override("font_hover_color", GOLD_COLOR)
		flow.add_child(button)



static func ask(camp, mode: String) -> void:
	var keys:= picked_keys(camp)
	var picked:= Smithy.entries(keys)
	var family:= chosen_family(camp, picked) if mode == Smithy.REFORGE else ""
	var reason:= Smithy.block_reason(mode, keys, Battle.party, family)
	if reason != "":
		Sfx.play("deny")
		return

	var lines: Array = [Smithy.plan_line(mode, keys, Battle.party, family), L.t("smithy.ask.materials")]
	for one in picked:
		lines.append(L.t("smithy.ask.material_line", { "name": one["label"] }))
	for one in picked:
		if one["where"] == "merc":
			lines.append(L.t("smithy.ask.unequip", { "name": MercTypes.shown_name((one["merc"] as Merc).display_name), "item": one["label"] }))
		if one["heir"]:
			lines.append(L.t("smithy.ask.heir", { "item": one["label"] }))
	if Run.borrows(Smithy.price(mode, picked)):
		lines.append(L.t("smithy.ask.debt"))
	camp.ask_confirm(L.t("smithy.ask.title.%s" % mode), lines, L.t("smithy.ask.yes"), func(): forge_now(camp, mode))



static func forge_now(camp, mode: String) -> String:
	var keys:= picked_keys(camp)
	var picked:= Smithy.entries(keys)
	var icons: Array = picked.map(func(one): return one["id"])
	var family:= chosen_family(camp, picked) if mode == Smithy.REFORGE else ""
	var made:= Smithy.forge(mode, keys, Battle.party, family)
	if made == "":
		Sfx.play("deny")
		return ""
	# 押した瞬間に書き残す。結果を見てから更新しても、合成はなかったことにならない。
	SaveGame.save("camp")
	camp.smith_picks.clear()
	camp._refresh_store()
	camp._refresh()
	var reveal:= SmithyReveal.new()
	reveal.setup(made, icons)
	camp.add_child(reveal)
	camp.smith_reveal = reveal
	return made
