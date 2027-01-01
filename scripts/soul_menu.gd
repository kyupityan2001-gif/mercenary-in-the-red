extends RefCounted





const BORDER:= Color(0.62, 0.85, 1.0)
const PANEL_WIDTH:= 640.0

const INFO_MAX_HEIGHT:= 150.0

const INFO_MAX_HEIGHT_STITCH:= 96.0



static func make_button(camp: Node) -> Button:
	if not DeadBand.active():
		return null
	var button: Button = camp._make_action(L.t("dead470.camp.button", { "n": Run.souls }), func(): open(camp), true)
	button.name = "SoulButton"

	button.tooltip_text = L.t("r489.camp.button_tip_bone" if DeadBand.bone_army() else "dead470.camp.button_tip")
	button.icon = Icons.texture("kin_necromancer")
	button.expand_icon = false
	button.add_theme_constant_override("icon_max_width", UI.px(24))

	if giant_hint_shown():
		var hint:= UI.make_label(L.t("r489.camp.giant_hint"), 12)
		hint.name = "GiantHint"
		hint.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
		hint.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		hint.add_theme_constant_override("outline_size", 4)
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hint.set_anchors_preset(Control.PRESET_CENTER_TOP)
		hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
		hint.position.y = -UI.px(10)
		button.add_child(hint)
		button.tooltip_text += "\n" \
		+L.t("r489.camp.giant_hint_tip")
	return button



static func giant_hint_shown() -> bool:
	var necro:= DeadBand.necromancer()
	return necro != null and DeadBand.bone_army() and DeadBand.giant_of() == null and DeadBand.stitch_ready() and not necro.history.get("giant_hint_seen", false)



static func refresh_button(camp: Node) -> void:
	var button:= camp.find_child("SoulButton", true, false) as Button
	if button != null:
		button.text = L.t("dead470.camp.button", { "n": Run.souls })



static func open(camp: Node, done: String = "") -> void:
	# 新しい画面：絵とアイコンで見せる（文字は少なく、詳しくはカーソルを合わせると出る）
	if CampPartyView.wanted(camp):
		_open_visual(camp, done)
		return
	_open_text(camp, done)


const VISUAL_WIDTH:= 900.0
const SOUL_COLOR:= Color(0.62, 0.9, 1.0)
# 魂の段階（10・20…80）ごとのアイコン
const TIER_ICONS:= ["hp", "deck", "skull", "deck", "kin_necromancer", "deck", "block", "bone_dust"]


static func _open_visual(camp: Node, done: String) -> void:
	if giant_hint_shown():
		DeadBand.necromancer().history["giant_hint_seen"] = true
		var hint:= camp.find_child("GiantHint", true, false)
		if hint != null:
			hint.queue_free()
	var box:= _overlay(camp, "SoulMenu")
	box.custom_minimum_size.x = VISUAL_WIDTH
	box.add_theme_constant_override("separation", 14)
	var necro:= DeadBand.necromancer()
	# 上：ネクロマンサーの絵 ＋ 魂の数と、次の段階までの棒 ＋ 段階のアイコン
	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 22)
	box.add_child(top)
	var face:= TextureRect.new()
	face.name = "SoulNecro"
	face.texture = necro.image if necro != null else Icons.texture("kin_necromancer")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(150, 170)
	top.add_child(face)
	var right:= VBoxContainer.new()
	right.add_theme_constant_override("separation", 10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(right)
	var count_row:= HBoxContainer.new()
	count_row.add_theme_constant_override("separation", 10)
	right.add_child(count_row)
	count_row.add_child(_icon("path_necro_soul", 46))
	var count:= UI.make_label(str(Run.souls), 44)
	count.name = "SoulLine"
	count.add_theme_color_override("font_color", SOUL_COLOR)
	count.tooltip_text = DeadBand.soul_line()
	count.mouse_filter = Control.MOUSE_FILTER_PASS
	count_row.add_child(count)
	# 次の段階までの棒
	var bar:= Control.new()
	bar.custom_minimum_size = Vector2(0, 14)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var into: float = 1.0 if Run.souls >= DeadBand.SOUL_TOP else float(Run.souls % DeadBand.SOUL_STEP) / DeadBand.SOUL_STEP
	bar.draw.connect(func():
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size), Color(1, 1, 1, 0.12))
		bar.draw_rect(Rect2(Vector2.ZERO, Vector2(bar.size.x * into, bar.size.y)), SOUL_COLOR))
	bar.tooltip_text = DeadBand.soul_line()
	right.add_child(bar)
	# 段階のアイコン（届いた段階は明るく。カーソルで中身）
	var track:= HBoxContainer.new()
	track.name = "SoulTiers"
	track.add_theme_constant_override("separation", 8)
	right.add_child(track)
	for i in DeadBand.SOUL_TIERS.size():
		var step: int = DeadBand.SOUL_TIERS[i]
		track.add_child(_tier_chip(step, TIER_ICONS[i] if i < TIER_ICONS.size() else "skull", Run.souls >= step))
	var tech:= DeadBand.tech_line(necro) if necro != null else ""
	if tech != "":
		face.tooltip_text = tech
	if done != "":
		var result:= UI.make_label(done, 16)
		result.name = "SoulDone"
		result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		result.custom_minimum_size.x = VISUAL_WIDTH
		result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		result.add_theme_color_override("font_color", BORDER)
		box.add_child(result)
	# 下：できること（絵の札。魂の数つき）
	var row:= HFlowContainer.new()
	row.name = "SoulActions"
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 12)
	box.add_child(row)
	var mend:= _tile("SoulMend", "hp", L.t("soul2.mend"), DeadBand.CAMP_COSTS["mend"], L.t("dead470.camp.mend", { "n": DeadBand.CAMP_COSTS["mend"] }), DeadBand.camp_ready("mend"), func(): _mend(camp))
	row.add_child(mend)
	var infuse:= _tile("SoulInfuse", "fitting", L.t("soul2.infuse"), DeadBand.CAMP_COSTS["infuse"], L.t("dead470.camp.infuse", { "n": DeadBand.CAMP_COSTS["infuse"] }), DeadBand.camp_ready("infuse"), func(): _pick(camp, "infuse"))
	row.add_child(infuse)
	var forge:= _tile("SoulForge", "master_anvil", L.t("soul2.forge"), DeadBand.CAMP_COSTS["forge"], L.t("dead470.camp.forge", { "n": DeadBand.CAMP_COSTS["forge"] }), DeadBand.camp_ready("forge"), func(): _pick(camp, "forge"))
	row.add_child(forge)
	if DeadBand.stitch_shown():
		var giant:= DeadBand.giant_of()
		var cost:= DeadBand.stitch_cost()
		var tip: String = L.t("r487.camp.stitch_max", { "max": DeadBand.GIANT_MAX }) if cost < 0 else (L.t("r487.camp.stitch", { "n": cost }) if giant == null else L.t("r487.camp.stitch_grow", { "n": cost, "size": DeadBand.giant_size(giant) + 1 }))
		var stitch:= _tile("SoulStitch", DeadBand.GIANT_IMAGE, L.t("soul2.stitch") if giant == null else L.t("soul2.stitch_grow", { "size": DeadBand.giant_size(giant) + 1 }), maxi(cost, 0), tip + "\n" + L.t("r487.camp.stitch_tip"), DeadBand.stitch_ready(), func(): _stitch_pick(camp, []))
		row.add_child(stitch)
		if giant != null:
			var mend_giant:= _tile("SoulMendGiant", DeadBand.GIANT_IMAGE, L.t("soul2.mend_giant"), DeadBand.giant_mend_cost(), L.t("r487.camp.mend_giant", { "n": DeadBand.giant_mend_cost() }), DeadBand.giant_mend_ready(), func(): _mend_giant(camp))
			row.add_child(mend_giant)
	var close: Button = camp._make_action(L.t("dead470.camp.close"), func(): _close(camp), true)
	close.name = "SoulClose"
	close.custom_minimum_size = Vector2(220, 52)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(close)


static func _icon(id: String, size: float) -> TextureRect:
	var icon:= TextureRect.new()
	icon.texture = load(id) if id.begins_with("res://") else Icons.texture(id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(size, size)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


# 段階のアイコン：丸い枠に絵、下に魂の数。届いていなければ暗く
static func _tier_chip(step: int, icon_id: String, on: bool) -> Control:
	var chip:= PanelContainer.new()
	chip.name = "SoulTier_%d" % step
	chip.tooltip_text = "%d: %s" % [step, DeadBand.tier_text(step)]
	chip.mouse_filter = Control.MOUSE_FILTER_PASS
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.24, 0.28) if on else Color(0.12, 0.12, 0.14)
	style.border_color = SOUL_COLOR if on else Color(0.35, 0.38, 0.42)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(4)
	chip.add_theme_stylebox_override("panel", style)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(column)
	var icon:= _icon(icon_id, 34)
	icon.modulate = Color.WHITE if on else Color(1, 1, 1, 0.3)
	column.add_child(icon)
	var number:= UI.make_label(str(step), 13)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.add_theme_color_override("font_color", SOUL_COLOR if on else Color(0.55, 0.55, 0.58))
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(number)
	return chip


# できることの札：絵・短い名前・要る魂。押せないときは暗く。詳しくはカーソルで
static func _tile(node_name: String, icon_id: String, title: String, cost: int, tip: String, ready: bool, on_press: Callable) -> Button:
	var tile:= Button.new()
	tile.name = node_name
	tile.custom_minimum_size = Vector2(160, 170)
	tile.focus_mode = Control.FOCUS_NONE
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tile.tooltip_text = tip
	tile.disabled = not ready
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0.13, 0.17, 0.2) if state != "hover" else Color(0.18, 0.26, 0.3)
		style.border_color = SOUL_COLOR if state != "disabled" else Color(0.3, 0.32, 0.36)
		style.set_border_width_all(2)
		style.set_corner_radius_all(10)
		tile.add_theme_stylebox_override(state, style)
	tile.pressed.connect(on_press)
	var column:= VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(column)
	var icon:= _icon(icon_id, 72)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(icon)
	var name_label:= UI.make_label(title, 18)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(name_label)
	var cost_row:= HBoxContainer.new()
	cost_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cost_row.add_theme_constant_override("separation", 4)
	cost_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(cost_row)
	cost_row.add_child(_icon("path_necro_soul", 20))
	var cost_label:= UI.make_label(str(cost), 18)
	cost_label.add_theme_color_override("font_color", SOUL_COLOR)
	cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_row.add_child(cost_label)
	if not ready:
		column.modulate = Color(1, 1, 1, 0.4)
	return tile


static func _open_text(camp: Node, done: String = "") -> void:

	if giant_hint_shown():
		DeadBand.necromancer().history["giant_hint_seen"] = true
		var hint:= camp.find_child("GiantHint", true, false)
		if hint != null:
			hint.queue_free()
	var box:= _overlay(camp, "SoulMenu")
	box.add_child(_label(L.t("dead470.camp.title"), 24))
	var soul:= _label(DeadBand.soul_line(), 18)
	soul.name = "SoulLine"
	soul.add_theme_color_override("font_color", BORDER)
	box.add_child(soul)

	var rows: PackedStringArray = DeadBand.tier_lines()
	if rows.is_empty():
		rows.append(L.t("dead470.soul.none"))
	var tech:= DeadBand.tech_line(DeadBand.necromancer())
	if tech != "":
		rows.append(tech)
	var info:= _label("\n" \
		.join(rows), 14)
	info.name = "SoulInfo"
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info.custom_minimum_size.x = PANEL_WIDTH - 16.0
	var scroll:= ScrollContainer.new()
	scroll.name = "SoulInfoScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var info_max: float = INFO_MAX_HEIGHT_STITCH if DeadBand.stitch_shown() else INFO_MAX_HEIGHT
	scroll.custom_minimum_size = Vector2(PANEL_WIDTH, minf(float(rows.size() + (1 if tech != "" else 0)) * UI.fs(14) * 1.5, info_max))
	scroll.add_child(info)
	box.add_child(scroll)
	var note:= _label(L.t("dead470.camp.note"), 14)
	note.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	box.add_child(note)
	if done != "":
		var result:= _label(done, 16)
		result.name = "SoulDone"
		result.add_theme_color_override("font_color", BORDER)
		box.add_child(result)
	var mend: Button = camp._make_action(L.t("dead470.camp.mend", { "n": DeadBand.CAMP_COSTS["mend"] }), func(): _mend(camp), DeadBand.camp_ready("mend"))
	mend.name = "SoulMend"

	var giant_now:= DeadBand.giant_of() if DeadBand.stitch_shown() else null
	if giant_now != null:
		var pair:= HBoxContainer.new()
		pair.name = "SoulMendRow"
		pair.add_theme_constant_override("separation", 8)
		mend.tooltip_text = mend.text
		mend.text = L.t("r487.camp.mend_short", { "n": DeadBand.CAMP_COSTS["mend"] })
		var mend_giant: Button = camp._make_action(L.t("r487.camp.mend_giant_short", { "n": DeadBand.giant_mend_cost() }), func(): _mend_giant(camp), DeadBand.giant_mend_ready())
		mend_giant.name = "SoulMendGiant"
		mend_giant.tooltip_text = L.t("r487.camp.mend_giant", { "n": DeadBand.giant_mend_cost() })
		for button in [mend, mend_giant]:
			button.custom_minimum_size.x = (PANEL_WIDTH - 8.0) / 2.0
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pair.add_child(button)
		box.add_child(pair)
	else:
		box.add_child(mend)
	var infuse: Button = camp._make_action(L.t("dead470.camp.infuse", { "n": DeadBand.CAMP_COSTS["infuse"] }), func(): _pick(camp, "infuse"), DeadBand.camp_ready("infuse"))
	infuse.name = "SoulInfuse"
	box.add_child(infuse)
	var forge: Button = camp._make_action(L.t("dead470.camp.forge", { "n": DeadBand.CAMP_COSTS["forge"] }), func(): _pick(camp, "forge"), DeadBand.camp_ready("forge"))
	forge.name = "SoulForge"
	box.add_child(forge)

	if DeadBand.stitch_shown():
		var giant:= DeadBand.giant_of()
		var stitch_text: String
		if DeadBand.stitch_cost() < 0:
			stitch_text = L.t("r487.camp.stitch_max", { "max": DeadBand.GIANT_MAX })
		elif giant == null:
			stitch_text = L.t("r487.camp.stitch", { "n": DeadBand.stitch_cost() })
		else:
			stitch_text = L.t("r487.camp.stitch_grow", { "n": DeadBand.stitch_cost(), "size": DeadBand.giant_size(giant) + 1 })
		var stitch: Button = camp._make_action(stitch_text, func(): _stitch_pick(camp, []), DeadBand.stitch_ready())
		stitch.name = "SoulStitch"
		stitch.tooltip_text = L.t("r487.camp.stitch_tip")
		box.add_child(stitch)
	var close: Button = camp._make_action(L.t("dead470.camp.close"), func(): _close(camp), true)
	close.name = "SoulClose"
	box.add_child(close)



static func _pick(camp: Node, kind: String) -> void:
	var box:= _overlay(camp, "SoulPick")
	box.add_child(_label(L.t("dead470.camp.pick_" + kind), 24))

	var list:= _pick_row()
	var scroll:= ScrollContainer.new()
	scroll.name = "SoulBones"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(list)
	box.add_child(scroll)
	for bone in DeadBand.skeletons():
		var usable: bool = kind != "forge" or DeadBand.can_forge(bone)
		var row: Button = MercPick.card(bone, camp, camp.hover_sound, { "name": "SoulBone", "width": PICK_WIDTH, "reason": "" if usable else L.t("r488.cant_forge") })
		row.pressed.connect(func(): _use(camp, kind, bone))
		list.add_child(row)
	_fit_scroll(camp, scroll, list)
	box.add_child(camp._make_action(L.t("dead470.camp.back"), func(): open(camp), true))


static func _mend(camp: Node) -> void:
	if not DeadBand.camp_ready("mend"):
		return
	DeadBand.spend(DeadBand.CAMP_COSTS["mend"])
	var count:= DeadBand.mend_all()
	_after(camp, L.t("dead470.camp.done_mend", { "n": count }))


static func _use(camp: Node, kind: String, bone: Merc) -> void:
	var name:= MercTypes.shown_name(bone.display_name)
	match kind:
		"infuse":
			if not DeadBand.can_spend(DeadBand.CAMP_COSTS["infuse"]):
				return
			var done: Array = DeadBand.infuse(bone)
			if done.is_empty():
				_after(camp, L.t("dead470.camp.done_infuse_none", { "name": name }))
				return
			DeadBand.spend(DeadBand.CAMP_COSTS["infuse"])
			var cards:= PackedStringArray(done.map(func(pair): return L.t("dead470.camp.fit_pair", { "card": pair[0], "fitting": pair[1] })))
			_after(camp, L.t("dead470.camp.done_infuse", { "name": name, "cards": L.t("battle.sep.comma").join(cards) }))
		"forge":
			if not DeadBand.can_spend(DeadBand.CAMP_COSTS["forge"]) or not DeadBand.forge(bone):
				return
			DeadBand.spend(DeadBand.CAMP_COSTS["forge"])
			_after(camp, L.t("dead470.camp.done_forge", { "name": name, "tier": bone.tier }))



static func _mend_giant(camp: Node) -> void:
	var giant:= DeadBand.giant_of()
	if giant == null or not DeadBand.mend_giant():
		return
	_after(camp, L.t("r487.camp.done_mend_giant", { "name": MercTypes.shown_name(giant.display_name) }))



static func _stitch_pick(camp: Node, chosen: Array) -> void:
	var need:= DeadBand.stitch_need()
	var box:= _overlay(camp, "SoulStitchPick")
	box.add_child(_label(L.t("r487.camp.stitch_title"), 24))
	var note:= _label(L.t("r487.camp.pick_bones", { "n": need }), 15)
	note.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	box.add_child(note)

	var list:= _pick_row()
	var scroll:= ScrollContainer.new()
	scroll.name = "StitchBones"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var bones: Array = DeadBand.stitch_materials()
	scroll.add_child(list)
	box.add_child(scroll)
	for bone in bones:
		var picked: bool = bone in chosen
		var row: Button = MercPick.card(bone, camp, camp.hover_sound, { "name": "StitchBone", "selected": picked, "width": PICK_WIDTH })
		row.pressed.connect(func(): _stitch_pick(camp, _toggled(chosen, bone, need)))
		list.add_child(row)
	_fit_scroll(camp, scroll, list)
	var go: Button = camp._make_action(L.t("r487.camp.next"), func(): _stitch_cards(camp, chosen, []), chosen.size() == need)
	go.name = "StitchNext"
	box.add_child(go)
	box.add_child(camp._make_action(L.t("dead470.camp.back"), func(): open(camp), true))



static func _stitch_cards(camp: Node, materials: Array, picked: Array) -> void:
	var pool: Array = DeadBand.stitch_card_pool(materials)
	var want: int = mini(DeadBand.stitch_pick(), pool.size())
	var giant:= DeadBand.giant_of()
	var box:= _overlay(camp, "SoulStitchCards")
	box.add_child(_label(L.t("r487.camp.stitch_title"), 24))
	var note:= _label(L.t("r487.camp.pick_cards", { "n": want, "done": picked.size() }), 15)
	note.name = "StitchCardsNote"
	note.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	box.add_child(note)

	var preview:= _label(_stitch_preview(materials, giant), 15)
	preview.name = "StitchPreview"
	preview.add_theme_color_override("font_color", BORDER)
	box.add_child(preview)

	var grid:= GridContainer.new()
	grid.columns = STITCH_CARD_COLUMNS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var scroll:= ScrollContainer.new()
	scroll.name = "StitchCardList"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(grid)
	box.add_child(scroll)
	var shown_tier: int = maxi(giant.tier + 1 if giant != null else 1, 1)
	for i in pool.size():
		var card:= load(pool[i]) as CardData
		var on: bool = i in picked
		var row:= _card_button(card, shown_tier, on)
		row.name = "StitchCard"
		row.pressed.connect(func(): _stitch_cards(camp, materials, _toggled(picked, i, want)))
		if camp.hover_sound != null:
			row.mouse_entered.connect(camp.hover_sound.play)
		grid.add_child(row)
	_fit_scroll(camp, scroll, grid)
	var go: Button = camp._make_action(L.t("r487.camp.stitch_go", { "n": DeadBand.stitch_cost() }), func(): _stitch_done(camp, materials, picked.map(func(i): return pool[i])), picked.size() == want)
	go.name = "StitchGo"
	box.add_child(go)
	box.add_child(camp._make_action(L.t("dead470.camp.back"), func(): _stitch_pick(camp, materials), true))



static func _toggled(list: Array, one, limit: int) -> Array:
	var next: Array = list.duplicate()
	if one in next:
		next.erase(one)
	elif next.size() < limit:
		next.append(one)
	return next



static func _stitch_preview(materials: Array, giant: Merc) -> String:
	var size: int = DeadBand.giant_size(giant) + 1 if giant != null else 1
	var top:= 0
	var hp:= 0
	for bone in materials:
		top = maxi(top, bone.tier)
		hp += bone.max_hp - int(bone.history.get("soul_hp", 0)) - int(bone.history.get("lord_hp", 0))
	var tier: int = mini((giant.tier if giant != null else top) + 1, DeadBand.MAX_TIER)
	if giant != null:
		hp += giant.max_hp - int(giant.history.get("soul_hp", 0)) - int(giant.history.get("lord_hp", 0))
	return L.t("r487.camp.preview", { "size": size, "tier": tier, "hp": hp, "splash": DeadBand.GIANT_SPLASH[size - 1] / 10, "cards": DeadBand.GIANT_CARDS[size - 1] })


static func _stitch_done(camp: Node, materials: Array, picked: Array) -> void:
	var giant:= DeadBand.stitch(materials, picked)
	if giant == null:
		open(camp)
		return
	_after(camp, L.t("r487.camp.done_stitch", { "size": DeadBand.giant_size(giant), "tier": giant.tier, "hp": giant.max_hp }))



static func _after(camp: Node, done: String) -> void:
	Sfx.play("open")
	camp._refresh()
	refresh_button(camp)
	open(camp, done)


static func _close(camp: Node) -> void:
	camp.close_confirm()
	refresh_button(camp)



static func _overlay(camp: Node, node_name: String) -> VBoxContainer:
	camp.close_confirm()
	var overlay:= ColorRect.new()
	overlay.name = node_name
	overlay.color = Color(0, 0, 0, 0.75)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 55
	UI.mark_modal(overlay)
	camp.add_child(overlay)
	camp.confirm_overlay = overlay
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.114, 0.09, 0.07)
	style.border_color = BORDER
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size.x = PANEL_WIDTH
	panel.add_child(box)
	return box


static func _label(text: String, size: int) -> Label:
	var label:= UI.make_label(text, size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = PANEL_WIDTH
	return label



const MercPick:= preload("res://scripts/merc_pick.gd")
const PICK_WIDTH:= 300
const STITCH_CARD_RATIO:= 0.6
const STITCH_CARD_COLUMNS:= 5



static func _pick_row() -> HFlowContainer:
	var row:= HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	row.custom_minimum_size.x = PANEL_WIDTH - 16.0
	return row



static func _fit_scroll(camp: Node, scroll: ScrollContainer, inner: Control) -> void:
	inner.reset_size()
	var view_h: float = camp.get_viewport().get_visible_rect().size.y if camp.is_inside_tree() else 720.0
	var need: float = inner.get_combined_minimum_size().y

	if inner is HFlowContainer and inner.get_child_count() > 0:
		var per_row: int = maxi(int((PANEL_WIDTH - 8.0) / (PICK_WIDTH + 8.0)), 1)
		var row_h: float = (inner.get_child(0) as Control).get_combined_minimum_size().y
		var rows: int = ceili(inner.get_child_count() / float(per_row))
		need = rows * row_h + (rows - 1) * 8.0
	scroll.custom_minimum_size = Vector2(PANEL_WIDTH, minf(need, maxf(view_h - 330.0, 160.0)))

	if camp.is_inside_tree() and not scroll.has_meta("fit_again"):
		scroll.set_meta("fit_again", true)
		var refs:= [weakref(camp), weakref(scroll), weakref(inner)]
		camp.get_tree().process_frame.connect(func():
			var again_camp = refs[0].get_ref()
			var again_scroll = refs[1].get_ref()
			var again_inner = refs[2].get_ref()
			if again_camp != null and again_scroll != null and again_inner != null:
				_fit_scroll(again_camp, again_scroll, again_inner), CONNECT_ONE_SHOT)



static func _card_button(card: CardData, tier: int, on: bool) -> Button:
	var button:= Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = CardView.SIZE * STITCH_CARD_RATIO + Vector2(8, 8)
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.85, 0.3, 0.18) if on else Color(0, 0, 0, 0)
	style.border_color = Color(1.0, 0.85, 0.3) if on else Color(0.3, 0.32, 0.38)
	style.set_border_width_all(3 if on else 1)
	style.set_corner_radius_all(8)
	var lit:= style.duplicate() as StyleBoxFlat
	lit.border_color = Color(1.0, 0.85, 0.3)
	lit.set_border_width_all(3)
	for state in ["normal", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(state, style)
	button.add_theme_stylebox_override("hover", lit)
	button.add_theme_stylebox_override("hover_pressed", lit)
	var small:= CardView.make_small(card, tier, STITCH_CARD_RATIO)
	small.position = Vector2(4, 4)
	for child in small.find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(small)
	if on:
		var mark:= UI.make_label("✔", 30)
		mark.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		mark.add_theme_color_override("font_outline_color", Color.BLACK)
		mark.add_theme_constant_override("outline_size", 8)
		mark.position = Vector2(button.custom_minimum_size.x - 34, button.custom_minimum_size.y - 48)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(mark)
	button.tooltip_text = "%s\n%s" % [card.shown_name(), card.describe_for_tier(tier)]
	return button
