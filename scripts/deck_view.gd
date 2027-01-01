class_name DeckView
extends RefCounted








const Battle:= preload("res://scripts/battle.gd")


# 1人の持ち札は9枚まで：横に9枚並ぶ大きさ（読める字にする）
const RATIO:= 0.76

const FITTED_MARK_SIZE:= 34
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)

const BY_OWNER:= "owner"
const BY_DAMAGE:= "damage"
const BY_BLOCK:= "block"
const BY_COST:= "cost"
const BY_KIND:= "kind"
const SORTS:= { BY_OWNER: "deck.sorts.owner", BY_DAMAGE: "deck.sorts.damage", BY_BLOCK: "deck.sorts.block", BY_COST: "deck.sorts.cost", BY_KIND: "deck.sorts.kind" }

const KIND_NAMES:= { CardView.ATTACK: "deck.kind_names.attack", CardView.DEFENSE: "deck.kind_names.defense", CardView.EFFECT: "deck.kind_names.effect", CardView.USELESS: "deck.kind_names.useless" }
const KIND_ORDER:= [CardView.ATTACK, CardView.DEFENSE, CardView.EFFECT, CardView.USELESS]



static func total(party: Array) -> int:
	var count:= 0
	for merc in party:
		for path in merc.cards:
			count += merc.cards[path]
	return count




static func entries(merc: Merc) -> Array:
	var list:= []
	for path in merc.cards:
		var plain:= load(path) as CardData
		var fitted: CardData = merc.card_data(path)
		var left: int = merc.cards[path]
		if fitted != null and fitted.fitting != "":
			list.append([fitted, 1])
			left -= 1

		var kept_names: Array = merc.keepsake_names(path).slice(0, maxi(left, 0))
		if left - kept_names.size() > 0:
			list.append([plain, left - kept_names.size()])
		for from_name in kept_names:
			list.append([Merc.as_keepsake(plain, from_name), 1])
	return list




static func all_entries(party: Array) -> Array:
	var list:= []
	for merc: Merc in party:
		for entry in entries(merc):
			var card: CardData = entry[0]
			var one_hit: int = merc.card_damage(card) + merc.weapon_stat("damage") + merc.bonus_damage if card.damage > 0 else 0
			var block_base: int = CardView.block_of(card)
			list.append({ "card": card, "merc": merc, "count": entry[1], "kind": CardView.kind_of(card),
				"hit": one_hit, "damage": one_hit * maxi(card.hits, 1),
				"block": card.scaled(block_base, merc.card_tier()) + merc.weapon_stat("block") if block_base > 0 else 0, "cost": card.cost })
	return list



static func kind_counts(party: Array) -> Dictionary:
	var counts:= {}
	for kind in KIND_ORDER:
		counts[kind] = 0
	for entry in all_entries(party):
		counts[entry["kind"]] += entry["count"]
	return counts



static func kind_text(party: Array) -> String:
	var counts:= kind_counts(party)
	var parts: PackedStringArray = []
	for kind in KIND_ORDER:
		if counts[kind] > 0 or kind != CardView.USELESS:
			parts.append(L.t("deck.kind_count", { "t": L.t(KIND_NAMES[kind]), "counts": counts[kind] }))
	return L.t("deck.kind_sep").join(parts)



const KIND_ICONS:= { CardView.ATTACK: "fit_attack", CardView.DEFENSE: "fit_block", CardView.EFFECT: "card_other", CardView.USELESS: "card_other" }



static func fitted_count(party: Array) -> int:
	var count:= 0
	for entry in all_entries(party):
		if (entry["card"] as CardData).fitting != "":
			count += entry["count"]
	return count




static func kind_row(party: Array, icon_size: int = 22, font_size: int = 18, color: Color = GOLD_COLOR) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.name = "Kinds"
	row.add_theme_constant_override("separation", 14)
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var counts:= kind_counts(party)
	for kind in KIND_ORDER:
		if counts[kind] > 0 or kind != CardView.USELESS:
			row.add_child(Icons.number(KIND_ICONS[kind], L.t("deck.kind_cards", { "t": L.t(KIND_NAMES[kind]) }), L.t("deck.kind_count", { "t": L.t(KIND_NAMES[kind]), "counts": counts[kind] }), "", icon_size, font_size, color))
	var fitted:= fitted_count(party)
	if fitted > 0:
		var fit:= Icons.number("fitting", L.t("deck.fitted"), L.t("deck.fitted_count", { "fitted": fitted }), L.t("deck.fitted_tip"), icon_size, font_size, color)
		fit.name = "Fitted"
		row.add_child(fit)
	return row



static func sorted_entries(party: Array, mode: String) -> Array:
	var list:= all_entries(party)
	for i in list.size():
		list[i]["index"] = i
	var key:= func(entry: Dictionary) -> int:
		match mode:
			BY_DAMAGE:
				return -entry["damage"]
			BY_BLOCK:
				return -entry["block"]
			BY_COST:
				return entry["cost"]
			BY_KIND:
				return KIND_ORDER.find(entry["kind"])
		return 0
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ka: int = key.call(a)
		var kb: int = key.call(b)
		return ka < kb if ka != kb else a["index"] < b["index"])
	return list




static var focus: Merc = null


static func open(host: Control, hover_sound: AudioStreamPlayer = null, mode: String = BY_OWNER, focus_merc: Merc = null) -> ColorRect:
	focus = focus_merc
	Sfx.play("open")
	var overlay:= ColorRect.new()
	overlay.name = "DeckView"
	overlay.color = UI.BACKGROUND_COLOR
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 40
	host.add_child(overlay)
	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	overlay.add_child(margin)
	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 18)
	root.add_child(head)
	head.add_child(UI.make_label(L.t("deck.title"), 28))
	head.add_child(Icons.number("deck", L.t("deck.count_title"), L.t("deck.total", { "total": total(Battle.party) }), L.t("deck.count_tip"), 26, 22))

	head.add_child(kind_row(Battle.party))

	var space:= Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(space)
	var close:= Button.new()
	close.name = "Close"
	close.text = L.t("deck.back")
	if hover_sound != null:
		close.mouse_entered.connect(hover_sound.play)
	close.pressed.connect(overlay.queue_free)
	head.add_child(close)

	var sort_row:= HBoxContainer.new()
	sort_row.name = "Sorts"
	sort_row.add_theme_constant_override("separation", 6)
	root.add_child(sort_row)
	var sort_title:= UI.make_label(L.t("deck.sort_label"), 15)
	sort_title.add_theme_color_override("font_color", SUB_COLOR)
	sort_row.add_child(sort_title)
	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var box:= VBoxContainer.new()
	box.name = "Cards"
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	scroll.add_child(box)
	var buttons:= {}
	for id in SORTS:
		var button:= Button.new()
		button.name = "Sort_" + id
		button.text = L.t(SORTS[id])
		button.add_theme_font_size_override("font_size", UI.fs(15))
		button.focus_mode = Control.FOCUS_NONE
		if hover_sound != null:
			button.mouse_entered.connect(hover_sound.play)
		button.pressed.connect(func(): fill(overlay, box, buttons, id))
		sort_row.add_child(button)
		buttons[id] = button
	var note:= UI.make_label(Settings.guide_t("deck.note"), 13)
	note.add_theme_color_override("font_color", SUB_COLOR)

	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 160
	sort_row.add_child(note)
	root.add_child(scroll)
	fill(overlay, box, buttons, mode)
	return overlay



static func fill(overlay: Control, box: VBoxContainer, buttons: Dictionary, mode: String) -> void:
	_hide_zoom(overlay)
	overlay.set_meta("mode", mode)
	for id in buttons:
		buttons[id].add_theme_color_override("font_color", GOLD_COLOR if id == mode else Color.WHITE)
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()

	var jobs: Array = []
	if mode == BY_OWNER:

		var owners: Array = Battle.party.duplicate()
		if focus != null and focus in owners:
			owners.erase(focus)
			owners.push_front(focus)
		for merc: Merc in owners:


			var title:= HFlowContainer.new()
			title.add_theme_constant_override("h_separation", 10)
			box.add_child(title)
			var face:= TextureRect.new()
			face.texture = merc.image
			face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			face.custom_minimum_size = Vector2(44, 52)
			title.add_child(face)
			var who:= UI.make_label(merc.called(), 20)
			who.add_theme_color_override("font_color", GOLD_COLOR)
			title.add_child(who)
			if merc == focus:
				var focus_mark:= UI.make_label(L.t("deck.focus_mark"), 15)
				focus_mark.name = "FocusMark"
				focus_mark.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
				title.add_child(focus_mark)

			if merc.path != "":
				title.add_child(Paths.chip(merc.path, 24))
			title.add_child(UI.make_job_line(merc.job_name, merc.tier, 15))
			var mine: Array = all_entries([merc])
			var count:= 0
			for entry in mine:
				count += entry["count"]
			var count_label:= UI.make_label(L.t("deck.copies", { "count": count }), 15)
			count_label.add_theme_color_override("font_color", SUB_COLOR)
			title.add_child(count_label)
			var merc_kinds:= kind_row([merc], 18, 14, SUB_COLOR)
			merc_kinds.add_theme_constant_override("separation", 10)
			title.add_child(merc_kinds)
			var cards:= _make_flow()
			box.add_child(cards)
			for entry in mine:
				jobs.append([cards, entry, false])
		_build_cards(overlay, jobs)
		return

	var list:= sorted_entries(Battle.party, mode)
	var flow: HFlowContainer = null
	var last_kind:= ""
	for entry in list:
		if flow == null or (mode == BY_KIND and entry["kind"] != last_kind):
			if mode == BY_KIND:
				var heading:= UI.make_label(L.t("deck.kind_heading", { "t": L.t(KIND_NAMES[entry["kind"]]), "kind_counts": kind_counts(Battle.party)[entry["kind"]] }), 18)
				heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				heading.add_theme_color_override("font_color", GOLD_COLOR)
				box.add_child(heading)
			flow = _make_flow()
			box.add_child(flow)
			last_kind = entry["kind"]
		jobs.append([flow, entry, true])
	_build_cards(overlay, jobs)





const WEB_CARDS_PER_FRAME:= 4

static func _build_cards(overlay: Control, jobs: Array) -> void:
	var generation:= int(overlay.get_meta("fill_generation", 0)) + 1
	overlay.set_meta("fill_generation", generation)
	var per_frame: int = WEB_CARDS_PER_FRAME if OS.has_feature("web") else jobs.size()
	var at:= 0
	while at < jobs.size():
		if at > 0:
			await overlay.get_tree().process_frame
			if not is_instance_valid(overlay) or overlay.is_queued_for_deletion() or int(overlay.get_meta("fill_generation", 0)) != generation:
				return
		for i in per_frame:
			if at >= jobs.size():
				break
			var job: Array = jobs[at]
			at += 1
			if is_instance_valid(job[0]):
				(job[0] as Control).add_child(_make_card(overlay, job[1], job[2]))


static func _make_flow() -> HFlowContainer:
	var flow:= HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	return flow




static func fitted_chip(id: String) -> Control:
	UI.raw_depth += 1
	var mark:= Fittings.chip(id, FITTED_MARK_SIZE)
	UI.raw_depth -= 1
	return mark



static func _make_card(overlay: Control, entry: Dictionary, with_owner: bool) -> Control:
	var card: CardData = entry["card"]
	var merc: Merc = entry["merc"]
	var shown_damage: int = entry["hit"] if card.damage > 0 else -1
	var shown_block:= func(base: int) -> int: return card.scaled(base, merc.card_tier()) + merc.weapon_stat("block")
	var small:= CardView.make_small(card, merc.card_tier(), RATIO, shown_damage, shown_block)
	small.mouse_filter = Control.MOUSE_FILTER_STOP
	CardView.add_crown_mark(small, merc, card)

	small.tooltip_text = ""
	small.mouse_entered.connect(_show_zoom.bind(overlay, small, card, merc.tier, shown_damage, shown_block))
	small.mouse_exited.connect(_hide_zoom.bind(overlay))


	if card.fitting != "":
		var mark:= fitted_chip(card.fitting)
		mark.name = "FittedMark"
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE

		mark.position = Vector2(2, CardView.SIZE.y * RATIO - FITTED_MARK_SIZE - 2)
		small.add_child(mark)

		if card.fitting2 != "":
			var mark2:= fitted_chip(card.fitting2)
			mark2.name = "FittedMark2"
			mark2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mark2.position = Vector2(4 + FITTED_MARK_SIZE, CardView.SIZE.y * RATIO - FITTED_MARK_SIZE - 2)
			small.add_child(mark2)

		for corner_name in ["FittingChip", "FittingChip2"]:
			var corner:= small.find_child(corner_name, true, false)
			if corner != null:
				corner.hide()
	if entry["count"] > 1:
		var times:= UI.make_label("×%d" % entry["count"], 16)
		times.add_theme_color_override("font_color", GOLD_COLOR)
		times.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
		times.add_theme_constant_override("outline_size", 5)
		times.mouse_filter = Control.MOUSE_FILTER_IGNORE
		times.position = CardView.SIZE * RATIO - Vector2(34, 26)
		small.add_child(times)
	if not with_owner:
		return small
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	column.add_child(small)
	var owner_label:= UI.make_label(MercTypes.shown_name(merc.display_name), 12)
	owner_label.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	owner_label.custom_minimum_size.x = CardView.SIZE.x * RATIO
	owner_label.clip_text = true
	column.add_child(owner_label)
	return column



static func _show_zoom(overlay: Control, small: Control, card: CardData, tier: int, shown_damage: int, shown_block: Callable) -> void:
	_hide_zoom(overlay)
	if not is_instance_valid(overlay) or not is_instance_valid(small):
		return
	var zoom:= CardView.make(card, tier, "", shown_damage, shown_block)
	zoom.name = "Zoom"
	zoom.set_meta("deck_zoom", true)
	zoom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zoom.z_index = 5
	zoom.add_to_group(UI.CUSTOM_TIP_GROUP)
	overlay.add_child(zoom)
	zoom.size = CardView.SIZE


	var caption_height:= CardView.add_origin_caption(zoom, card)
	var rect:= small.get_global_rect()
	var screen:= overlay.get_viewport_rect().size
	var spot:= Vector2(rect.end.x + 8, rect.position.y)
	if spot.x + CardView.SIZE.x > screen.x:
		spot.x = rect.position.x - CardView.SIZE.x - 8
	spot.y = clampf(spot.y, 4.0, maxf(screen.y - CardView.SIZE.y - caption_height - 4.0, 4.0))
	zoom.global_position = spot


static func _hide_zoom(overlay: Control) -> void:
	if not is_instance_valid(overlay):
		return


	for zoom in overlay.get_children():
		if zoom.has_meta("deck_zoom") and not zoom.is_queued_for_deletion():
			(zoom as CanvasItem).hide()
			zoom.queue_free()
