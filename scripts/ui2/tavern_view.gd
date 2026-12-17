class_name TavernView
extends RefCounted
# 町の酒場（新しい画面）：上に客の噂、まん中に雇える傭兵の胸像、右に依頼の貼り紙、下の帯に選んだ傭兵の詳しいこと。
# 箱は使わず、背景の上に影つきの文字と細い金の線で見せる。

const GOLD:= Color(1.0, 0.82, 0.36)
const GOLD_LINE:= Color(0.86, 0.68, 0.3, 0.85)
const INK:= Color(0.95, 0.91, 0.82)
const DIM:= Color(0.7, 0.66, 0.58)
const PAPER:= Color(0.86, 0.78, 0.6)
const PAPER_INK:= Color(0.24, 0.17, 0.1)
const PIN:= Color(0.75, 0.16, 0.14)
const CUSTOMER:= "res://images/rg_vagrant.png"
const MUG:= "res://images/ui/tavern.png"
const POSTER_W:= 330.0
const BAND_H:= 150.0


static func fill(camp: Control) -> void:
	var view: Vector2 = camp.get_viewport_rect().size
	var w: float = view.x - 32.0
	var h: float = maxf(view.y - 150.0, 440.0)
	var canvas:= Control.new()
	canvas.name = "TavernCanvas"
	canvas.custom_minimum_size = Vector2(w, h)
	canvas.mouse_filter = Control.MOUSE_FILTER_PASS
	camp.store_box.add_child(canvas)
	var state:= { "pick": -1 }
	var band:= Control.new()
	band.name = "TavernBand"
	band.position = Vector2(0, h - BAND_H)
	band.size = Vector2(w, BAND_H)
	band.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas.add_child(band)
	var left_w: float = w - POSTER_W - 30.0
	_build_rumor(canvas, left_w)
	var show_band:= func(index: int) -> void:
		_fill_band(camp, band, index, w)
	_build_mercs(camp, canvas, left_w, h, state, show_band)
	_build_posters(camp, canvas, w, h)
	var line:= Control.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.position = Vector2(0, h - BAND_H - 6)
	line.size = Vector2(w, 2)
	line.draw.connect(func(): line.draw_line(Vector2(0, 1), Vector2(w * 0.7, 1), Color(GOLD_LINE.r, GOLD_LINE.g, GOLD_LINE.b, 0.4), 1.0))
	canvas.add_child(line)
	_fill_band(camp, band, -1, w)


static func _text(text: String, size: int, color: Color) -> Label:
	var label:= OptionsScreen._text(text, size, color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


# 噂：左に客の小さな胸像とジョッキ、その上に小さく「酒場の客」。噂は白で2行まで
static func _build_rumor(canvas: Control, width: float) -> void:
	var bust:= TextureRect.new()
	bust.texture = load(CUSTOMER)
	bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bust.position = Vector2(0, 4)
	bust.size = Vector2(70, 80)
	canvas.add_child(bust)
	var mug:= TextureRect.new()
	mug.texture = load(MUG)
	mug.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mug.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mug.position = Vector2(56, 40)
	mug.size = Vector2(34, 34)
	canvas.add_child(mug)
	var who:= _text(L.t("camp.tavern.customer"), 14, DIM)
	who.position = Vector2(104, 0)
	canvas.add_child(who)
	var words:= RichTextLabel.new()
	words.name = "RumorText"
	words.bbcode_enabled = true
	words.scroll_active = false
	words.fit_content = false
	words.mouse_filter = Control.MOUSE_FILTER_PASS
	words.add_theme_font_size_override("normal_font_size", 17)
	words.add_theme_font_size_override("bold_font_size", 17)
	words.add_theme_color_override("default_color", Color.WHITE)
	words.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	words.add_theme_constant_override("outline_size", 4)
	words.position = Vector2(104, 22)
	words.size = Vector2(width - 104, 54)
	words.text = Rumors.rich(Rumors.hear())
	words.tooltip_text = L.t("camp.tavern.rumor_tip")
	canvas.add_child(words)


# 雇える傭兵：上に★と名前、胸像、足もとに値段。カーソルを合わせるか押すと下の帯に詳しく
static func _build_mercs(camp: Control, canvas: Control, width: float, height: float, state: Dictionary, show_band: Callable) -> void:
	var slots: Array = Tavern.slots()
	if slots.is_empty():
		return
	var step: float = width / slots.size()
	var top_y:= 92.0
	var room: float = height - BAND_H - top_y - 12.0
	var bust_h: float = clampf(room - 90.0, 120.0, 220.0)
	for i in slots.size():
		var slot: Dictionary = slots[i]
		var cx: float = step * (i + 0.5)
		var spot:= Control.new()
		spot.name = "TavernMerc_%d" % i
		spot.position = Vector2(cx - minf(step, 260.0) / 2, top_y)
		spot.size = Vector2(minf(step, 260.0), room)
		spot.mouse_filter = Control.MOUSE_FILTER_STOP
		spot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		canvas.add_child(spot)
		var sw: float = spot.size.x
		if slot.get("gone", false):
			var gone:= _text(L.t("camp.recruit.hired"), 18, DIM)
			gone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			gone.position = Vector2(0, room / 2 - 12)
			gone.size = Vector2(sw, 24)
			spot.add_child(gone)
			spot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			continue
		var merc: Merc = Tavern.merc_of(slot)
		var notable: bool = slot["kind"] == Tavern.NOTABLE
		var stars:= _text("★".repeat(merc.tier), 18, GOLD)
		stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stars.size = Vector2(sw, 22)
		spot.add_child(stars)
		var name_label:= _text(merc.called(), 24, GOLD if notable else INK)
		UI.use_title_font(name_label)
		name_label.add_theme_constant_override("outline_size", 5)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.clip_text = true
		name_label.position = Vector2(0, 20)
		name_label.size = Vector2(sw, 32)
		spot.add_child(name_label)
		var glow:= Control.new()
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.position = Vector2(0, 56)
		glow.size = Vector2(sw, bust_h)
		glow.visible = state["pick"] == i
		glow.draw.connect(func():
			for k in 6:
				glow.draw_circle(Vector2(sw / 2, bust_h - 6), sw * 0.42 - k * 6, Color(1, 0.8, 0.35, 0.05))
			glow.draw_line(Vector2(sw * 0.15, bust_h - 2), Vector2(sw * 0.85, bust_h - 2), Color(1, 0.8, 0.35, 0.5), 2.0))
		spot.add_child(glow)
		var bust:= TextureRect.new()
		bust.texture = merc.image
		bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bust.position = Vector2(0, 56)
		bust.size = Vector2(sw, bust_h)
		spot.add_child(bust)
		var cost: int = Tavern.hire_cost(slot)
		var price:= Icons.number("gold", L.t("camp.purse"), str(cost), "", 22, 20, Color(1, 0.55, 0.5) if cost > Run.gold else INK)
		price.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spot.add_child(price)
		price.reset_size()
		price.position = Vector2(sw / 2 - price.size.x / 2, 60 + bust_h)
		var index: int = i
		spot.mouse_entered.connect(func(): show_band.call(index))
		spot.mouse_exited.connect(func(): show_band.call(int(state["pick"])))
		spot.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				state["pick"] = index
				for other in canvas.get_children():
					if String(other.name).begins_with("TavernMerc_") and other.get_child_count() > 2:
						other.get_child(2).visible = other == spot
				Sfx.play("tab")
				show_band.call(index))


# 下の帯：名前（名のある傭兵は金字）／職★・HP・装甲・日当／素質ごとに印＋1行／山札／装備とひとこと／右下「雇う 値段」
static func _fill_band(camp: Control, band: Control, index: int, width: float) -> void:
	for child in band.get_children():
		band.remove_child(child)
		child.queue_free()
	var slots: Array = Tavern.slots()
	if index < 0 or index >= slots.size() or slots[index].get("gone", false):
		return
	var slot: Dictionary = slots[index]
	var merc: Merc = Tavern.merc_of(slot)
	var name_row:= HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 14)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(name_row)
	var name_label:= _text(merc.called(), 28, INK)
	UI.use_title_font(name_label)
	name_row.add_child(name_label)
	if slot["kind"] == Tavern.NOTABLE:
		var tag:= _text(L.t("camp.tavern.notable_tag"), 18, GOLD)
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		name_row.add_child(tag)
	var stats:= HBoxContainer.new()
	stats.add_theme_constant_override("separation", 14)
	stats.position = Vector2(0, 42)
	band.add_child(stats)
	stats.add_child(UI.make_job_line(merc.job_name, merc.tier, 17, DIM))
	stats.add_child(Icons.number("hp", "HP", "%d/%d" % [merc.max_hp, merc.max_hp], "", 20, 18))
	stats.add_child(Icons.number("armor", L.t("camp.stat.armor"), str(merc.starting_armor()), "", 20, 18))
	stats.add_child(_text(L.t("camp.tavern.wage_n", { "n": merc.wage() }), 17, INK))
	var trait_y:= 72.0
	for id in merc.traits.slice(0, 2):
		var line:= HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		line.position = Vector2(0, trait_y)
		band.add_child(line)
		for chip in Traits.chips([id], 20):
			line.add_child(chip)
		line.add_child(_text(Traits.trait_name(id), 16, INK))
		var about:= _text(Traits.trait_text(id), 14, DIM)
		about.clip_text = true
		about.custom_minimum_size.x = 260
		about.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(about)
		trait_y += 30
	# 山札：全部のカードを重ねずに小さく並べる（2段まで）、横に枚数
	var deck_x: float = width * 0.36
	var list: Array = []
	for path in merc.cards:
		for k in int(merc.cards[path]):
			list.append(path)
	var ratio: float = 0.3 if list.size() <= 12 else 0.24
	var card_size: Vector2 = CardView.SIZE * ratio
	var per_row: int = maxi(ceili(list.size() / 2.0), 1) if list.size() > 6 else list.size()
	for k in list.size():
		var small:= CardView.make_small(load(list[k]) as CardData, merc.tier, ratio)
		small.mouse_filter = Control.MOUSE_FILTER_PASS
		small.tooltip_text = (load(list[k]) as CardData).shown_name() + "\n" + (load(list[k]) as CardData).describe_for_tier(merc.tier)
		small.position = Vector2(deck_x + (k % per_row) * (card_size.x + 3), 4 + (k / per_row) * (card_size.y + 3))
		band.add_child(small)
	var count:= _text(str(merc.card_count()), 20, INK)
	count.position = Vector2(deck_x + per_row * (card_size.x + 3) + 6, 4)
	band.add_child(count)
	# 装備とひとこと
	var gear_x: float = width * 0.36 + 8 * (CardView.SIZE.x * 0.3 + 3) + 30
	var gear_y:= 10.0
	for slot_name in [Equipment.WEAPON, Equipment.ARMOR]:
		var id: String = merc.slot_item(slot_name)
		if id == "":
			continue
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.position = Vector2(gear_x, gear_y)
		row.tooltip_text = Equipment.describe(id)
		band.add_child(row)
		var icon:= TextureRect.new()
		icon.texture = Equipment.icon(id)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.custom_minimum_size = Vector2(26, 26)
		row.add_child(icon)
		row.add_child(_text(Equipment.item_name(id), 17, INK))
		gear_y += 34
	var quote: String = Notables.line_of(merc, "hire") if slot["kind"] == Tavern.NOTABLE else ""
	if quote != "":
		var said:= _text(L.t("camp.quote", { "text": quote }), 15, DIM)
		said.position = Vector2(gear_x, gear_y + 6)
		said.size = Vector2(width * 0.38 - 300, 40)
		said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		said.clip_text = true
		band.add_child(said)
	# 右下「雇う 値段」（金の線ではさむ）
	var cost: int = Tavern.hire_cost(slot)
	var reason: String = Tavern.block_reason(slot)
	var box:= Control.new()
	box.position = Vector2(width - 600, BAND_H - 62)
	box.size = Vector2(280, 62)
	box.draw.connect(func():
		box.draw_line(Vector2(0, 2), Vector2(280, 2), GOLD_LINE, 1.5)
		box.draw_line(Vector2(0, 60), Vector2(280, 60), GOLD_LINE, 1.5))
	band.add_child(box)
	var hire:= OptionsScreen._link(L.t("camp.tavern.hire_n", { "n": cost }), 26, INK if reason == "" else DIM, null)
	hire.name = "TavernHire"
	UI.use_title_font(hire)
	hire.custom_minimum_size = Vector2(280, 56)
	hire.alignment = HORIZONTAL_ALIGNMENT_CENTER
	hire.disabled = reason != ""
	hire.tooltip_text = reason
	hire.position = Vector2(0, 3)
	hire.pressed.connect(func(): camp.hire_tavern(index))
	box.add_child(hire)


# 依頼の貼り紙：紙に赤いピン、少し傾ける。名前・場所・報酬。カーソルで浮いて光り、押すと大きく出す
static func _build_posters(camp: Control, canvas: Control, width: float, height: float) -> void:
	var town: Dictionary = Market.shop_node()
	Quests.post(town)
	var list: Array = Quests.posters(town)
	var x: float = width - POSTER_W
	var y:= 4.0
	var gap: float = minf(132.0, (height - BAND_H - 10.0) / maxf(list.size(), 1))
	for i in mini(list.size(), 3):
		var poster: Dictionary = list[i]
		var reason: String = Quests.block_reason(town, i)
		var taken: bool = poster.get("taken", false)
		var paper:= Control.new()
		paper.name = "Poster_%d" % i
		paper.position = Vector2(x, y + i * gap)
		paper.size = Vector2(POSTER_W, 118)
		paper.pivot_offset = paper.size / 2
		paper.rotation = deg_to_rad([-1.6, 1.2, -0.8][i % 3])
		paper.mouse_filter = Control.MOUSE_FILTER_STOP
		paper.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		paper.tooltip_text = Quests.poster_detail(town, poster) + (("\n" + L.t("camp.quests.cant", { "reason": reason })) if reason != "" and not taken else "")
		var lit:= { "on": false }
		paper.draw.connect(func():
			if lit["on"]:
				paper.draw_rect(Rect2(-6, -6, POSTER_W + 12, 130), Color(1, 0.8, 0.35, 0.22))
			paper.draw_rect(Rect2(4, 6, POSTER_W, 118), Color(0, 0, 0, 0.35))
			paper.draw_rect(Rect2(0, 0, POSTER_W, 118), PAPER)
			paper.draw_circle(Vector2(POSTER_W / 2, 10), 7, PIN)
			paper.draw_arc(Vector2(POSTER_W / 2, 10), 7, 0, TAU, 16, Color(0.3, 0.05, 0.05), 1.5, true))
		canvas.add_child(paper)
		var kind: String = poster["kind"]
		var title: String = poster["name"] if kind in [Quests.BOUNTY, Quests.CAPTURE, Quests.HUNT] else Quests.kind_name(kind)
		var head:= _text(title, 22, PAPER_INK)
		head.add_theme_constant_override("outline_size", 0)
		UI.use_title_font(head)
		head.position = Vector2(16, 20)
		head.size = Vector2(POSTER_W - 32, 30)
		head.clip_text = true
		paper.add_child(head)
		var where:= Icons.rich_label(Quests.poster_line(town, poster), 15, PAPER_INK, false)
		where.mouse_filter = Control.MOUSE_FILTER_IGNORE
		where.position = Vector2(16, 54)
		where.size = Vector2(POSTER_W - 32, 56)
		if where is RichTextLabel:
			(where as RichTextLabel).add_theme_constant_override("outline_size", 0)
		paper.add_child(where)
		if taken or reason != "":
			paper.modulate = Color(0.55, 0.52, 0.48)
		var index: int = i
		paper.mouse_entered.connect(func():
			lit["on"] = true
			paper.position.y -= 4
			paper.queue_redraw())
		paper.mouse_exited.connect(func():
			lit["on"] = false
			paper.position.y += 4
			paper.queue_redraw())
		paper.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				PosterView.open(camp, town, index))


# 押した貼り紙を真ん中に大きく出し、後ろを暗く。右下に「受ける」「戻る」
static func _open_poster(camp: Control, town: Dictionary, index: int) -> void:
	var list: Array = Quests.posters(town)
	if index >= list.size():
		return
	var poster: Dictionary = list[index]
	var layer:= Control.new()
	layer.name = "PosterView"
	layer.z_index = 40
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	camp.store_overlay.add_child(layer)
	var shade:= ColorRect.new()
	shade.color = Color(0, 0, 0, 0.7)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(shade)
	var view: Vector2 = camp.get_viewport_rect().size
	var paper:= Control.new()
	var pw:= 620.0
	var ph:= 400.0
	paper.position = Vector2((view.x - pw) / 2, (view.y - ph) / 2 - 20)
	paper.size = Vector2(pw, ph)
	paper.draw.connect(func():
		paper.draw_rect(Rect2(6, 8, pw, ph), Color(0, 0, 0, 0.4))
		paper.draw_rect(Rect2(0, 0, pw, ph), PAPER)
		paper.draw_circle(Vector2(pw / 2, 14), 9, PIN))
	layer.add_child(paper)
	var kind: String = poster["kind"]
	var kind_label:= _text(Quests.kind_name(kind), 18, PIN)
	kind_label.add_theme_constant_override("outline_size", 0)
	kind_label.position = Vector2(30, 30)
	paper.add_child(kind_label)
	var title:= _text(poster.get("name", Quests.kind_name(kind)), 34, PAPER_INK)
	title.add_theme_constant_override("outline_size", 0)
	UI.use_title_font(title)
	title.position = Vector2(30, 56)
	paper.add_child(title)
	var where:= Icons.rich_label(Quests.poster_line(Market.shop_node(), poster), 18, PAPER_INK, false)
	where.position = Vector2(30, 108)
	where.size = Vector2(pw - 60, 30)
	paper.add_child(where)
	var detail:= _text(Quests.poster_detail(town, poster), 17, PAPER_INK)
	detail.add_theme_constant_override("outline_size", 0)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.position = Vector2(30, 150)
	detail.size = Vector2(pw - 60, ph - 170)
	paper.add_child(detail)
	var reason: String = Quests.block_reason(town, index)
	var buttons:= HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 40)
	layer.add_child(buttons)
	var take:= OptionsScreen._link(L.t("camp.quests.take"), 26, GOLD if reason == "" else DIM, null)
	OptionsScreen._box(take)
	UI.use_title_font(take)
	take.disabled = reason != "" or poster.get("taken", false)
	take.tooltip_text = reason
	take.pressed.connect(func():
		layer.queue_free()
		camp.accept_bounty(index))
	buttons.add_child(take)
	var back:= OptionsScreen._link(L.t("ui.options.back"), 22, INK, null)
	OptionsScreen._box(back)
	UI.use_title_font(back)
	back.pressed.connect(func(): layer.queue_free())
	buttons.add_child(back)
	buttons.reset_size()
	buttons.position = Vector2(view.x - buttons.size.x - 60, view.y - 80)
	layer.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			layer.queue_free())
