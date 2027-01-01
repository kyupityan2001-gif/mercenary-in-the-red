class_name RestPickView
extends RefCounted
# 休息地の「語らう・削る・鍛える・休む・手入れ」で選ぶ画面（新しい画面）。
# 箱をやめ、胸像や候補を直接並べ、効果は最初から全部出す（「…」で切らない）。間にうすい金の縦線。

const WIDTH:= 1160.0
const GOLD:= Color(1.0, 0.82, 0.36)
const GOLD_LINE:= Color(0.86, 0.68, 0.3, 0.55)
const INK:= Color(0.95, 0.91, 0.82)
const DIM:= Color(0.7, 0.66, 0.58)
const RED:= Color(0.95, 0.4, 0.35)
const GREEN:= Color(0.5, 0.85, 0.55)


static func _flat(button: Button) -> void:
	button.flat = true
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())


static func _label(text: String, size: int, color: Color) -> Label:
	var label:= OptionsScreen._text(text, size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


# 傭兵：★／名前（上）、胸像、足もとに職（うすく）、その下にこの札で何が起きるか（全部）
static func merc_tile(camp: Control, merc: Merc, line: String, reason: String, on_pick: Callable, extra: Control) -> Button:
	var party: Array = load("res://scripts/battle.gd").party
	var width: float = WIDTH / maxf(party.size(), 4)
	var card:= Button.new()
	card.name = "RestMerc_%d" % party.find(merc)
	_flat(card)
	card.focus_mode = Control.FOCUS_NONE
	card.disabled = reason != ""
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.custom_minimum_size = Vector2(width, 430)
	card.pressed.connect(on_pick)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.position = Vector2(8, 0)
	column.size = Vector2(width - 16, 430)
	card.add_child(column)
	column.add_child(_label("★".repeat(merc.tier), 18, GOLD))
	var name_label:= _label(merc.called(), 22, INK)
	UI.use_title_font(name_label)
	column.add_child(name_label)
	var glow:= Control.new()
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var big_extra: bool = extra != null and extra.has_meta("big_extra")
	glow.custom_minimum_size = Vector2(width - 16, 110 if big_extra else 170)
	var lit:= { "on": false }
	glow.draw.connect(func():
		if lit["on"]:
			for k in 5:
				glow.draw_circle(Vector2((width - 16) / 2, glow.size.y - 10), (width - 16) * 0.42 - k * 6, Color(1, 0.8, 0.35, 0.06)))
	column.add_child(glow)
	var face:= TextureRect.new()
	face.texture = merc.image
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glow.add_child(face)
	column.add_child(_label(merc.job_name, 15, DIM))
	if extra != null:
		extra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(extra)
	elif line != "":
		column.add_child(_label(line, 15, INK))
	if reason != "":
		column.add_child(_label(reason, 14, RED))
		card.modulate = Color(1, 1, 1, 0.5)
	card.mouse_entered.connect(func():
		lit["on"] = true
		glow.queue_redraw()
		name_label.add_theme_color_override("font_color", GOLD))
	card.mouse_exited.connect(func():
		lit["on"] = false
		glow.queue_redraw()
		name_label.add_theme_color_override("font_color", INK))
	card.draw.connect(func():
		if card.get_index() > 0:
			card.draw_line(Vector2(0, 20), Vector2(0, 410), GOLD_LINE, 1.0))
	return card


# 候補（語らうの素質・手入れの装備など）：絵を大きく、名前、効果は全部
static func option_tile(camp: Control, icon: Control, title: String, text: String, color: Color, on_pick: Callable, width: int, reason: String) -> Button:
	var w: float = maxf(width, WIDTH / 3.0 - 10)
	var tile:= Button.new()
	_flat(tile)
	tile.focus_mode = Control.FOCUS_NONE
	tile.disabled = reason != ""
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tile.custom_minimum_size = Vector2(w, 330)
	tile.pressed.connect(on_pick)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.position = Vector2(12, 0)
	column.size = Vector2(w - 24, 330)
	tile.add_child(column)
	var holder:= CenterContainer.new()
	holder.custom_minimum_size = Vector2(w - 24, 130)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(holder)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in icon.find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.scale = Vector2(2.4, 2.4) if icon.size.x < 50 else Vector2.ONE
	holder.add_child(icon)
	var name_label:= _label(title, 22, color)
	UI.use_title_font(name_label)
	column.add_child(name_label)
	var body:= Icons.rich_label(text, 16, INK if reason == "" else RED, true)
	body.text = UI.tint_bad(body.text)
	body.custom_minimum_size.x = w - 24
	column.add_child(body)
	if reason != "":
		column.add_child(_label(reason, 14, RED))
		tile.modulate = Color(1, 1, 1, 0.5)
	tile.mouse_entered.connect(func(): name_label.add_theme_color_override("font_color", GOLD))
	tile.mouse_exited.connect(func(): name_label.add_theme_color_override("font_color", color))
	tile.draw.connect(func():
		if tile.get_index() > 0:
			tile.draw_line(Vector2(0, 20), Vector2(0, 310), GOLD_LINE, 1.0))
	return tile


# 足もとに出す、その札で何が起きるか
static func extra_for(camp: Control, kind: String, merc: Merc) -> Control:
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	match kind:
		RestSite.TALK:
			var bad: Array = RestSite.bad_traits(merc)
			var row:= HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 6)
			box.add_child(row)
			if not bad.is_empty():
				for chip in Traits.chips([bad[0]], 24):
					row.add_child(chip)
				row.add_child(OptionsScreen._text(Traits.trait_name(bad[0]), 18, INK))
				box.add_child(_label(L.t("camp.rest.talk_drop"), 17, RED))
			else:
				row.add_child(OptionsScreen._text("＋", 20, GREEN))
				row.add_child(OptionsScreen._text(L.t("camp.rest.talk_good"), 18, INK))
				box.add_child(_label(L.t("camp.rest.talk_add"), 17, GREEN))
		RestSite.TRAIN:
			var gain: int = camp.train_merit(merc)
			var row:= HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 6)
			box.add_child(row)
			var medal:= TextureRect.new()
			medal.texture = Icons.texture("merit")
			medal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			medal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			medal.custom_minimum_size = Vector2(18, 22)
			row.add_child(medal)
			# 団の画面と同じ「今 → 鍛えたあと ／ 昇進（★5 は鍛錬）に要る数」
			var need: int = merc.merit_goal()
			row.add_child(OptionsScreen._text("%d → %d ／ %d" % [merc.merit, merc.merit + gain, need] if need > 0 else "+%d" % gain, 17, INK))
			if need > 0:
				var after_left: int = need - merc.merit - gain
				box.add_child(_label(L.t("camp.rest.train_ready") if after_left <= 0 else L.t("camp.rest.train_left", { "n": after_left }), 16, GOLD if after_left <= 0 else DIM))
			for id in merc.traits:
				var line:= HBoxContainer.new()
				line.alignment = BoxContainer.ALIGNMENT_CENTER
				line.add_theme_constant_override("separation", 4)
				for chip in Traits.chips([id], 16):
					line.add_child(chip)
				line.add_child(OptionsScreen._text(Traits.trait_name(id), 14, INK))
				box.add_child(line)
		RestSite.PRUNE:
			# 持ち札を大きめに並べる（枚数が多いときだけ少し小さく）
			box.set_meta("big_extra", true)
			var count:= 0
			for path in merc.cards:
				count += int(merc.cards[path])
			var grid:= GridContainer.new()
			grid.columns = 3 if count <= 6 else 4
			grid.add_theme_constant_override("h_separation", 5)
			grid.add_theme_constant_override("v_separation", 5)
			var holder:= CenterContainer.new()
			holder.add_child(grid)
			box.add_child(holder)
			var ratio: float = 0.42 if count <= 6 else (0.34 if count <= 8 else 0.28)
			for path in merc.cards:
				for k in int(merc.cards[path]):
					grid.add_child(CardView.make_small(load(path) as CardData, merc.tier, ratio))
		_:
			return null
	return box
