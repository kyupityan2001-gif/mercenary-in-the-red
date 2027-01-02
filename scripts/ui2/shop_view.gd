class_name ShopView
extends RefCounted
# 町の店（新しい画面）：棚3段（上＝装備、中＝仕込み、下＝備品・交易品・道具など）。
# 品の下に名前（格の色）と種類・値段。押すと右に説明と「買う 値段」。左上に店の主人の胸像とひとこと。

const GOLD:= Color(1.0, 0.82, 0.36)
const GOLD_LINE:= Color(0.86, 0.68, 0.3, 0.85)
const INK:= Color(0.95, 0.91, 0.82)
const DIM:= Color(0.7, 0.66, 0.58)
const SALE:= Color(1.0, 0.6, 0.25)
const DEBT:= Color(1.0, 0.36, 0.3)
const GREEN:= Color(0.5, 0.85, 0.55)
const WOOD:= Color(0.38, 0.25, 0.15)
const KEEPER:= "res://images/porter.png"
const PANEL_W:= 330.0
const PER_SHELF:= 6

static var picked_key:= ""
# 同じ品を素早く2回押したら買う（指で触るときは double_click が来ないことがあるので、自分で数える）
static var tap_key:= ""
static var tap_ms:= -10000
const DOUBLE_TAP_MS:= 450


static func _double_tap(key: String, event: InputEventMouseButton) -> bool:
	var now:= Time.get_ticks_msec()
	var hit: bool = event.double_click or (key == tap_key and now - tap_ms <= DOUBLE_TAP_MS)
	# 買ったあとは数え直す（3回目の押しで、もう1つ買わないように）
	tap_key = "" if hit else key
	tap_ms = -10000 if hit else now
	return hit
static var pages:= [0, 0, 0]


# どちらの店か："arms" 武具屋（武器・鎧）／"goods" よろず屋（仕込み・備品・道具・交易品）
static var section:= "arms"


# 武具屋は武器の棚と鎧の棚、よろず屋は仕込みの棚と、そのほかの棚
static func _section_rows(rows: Array, selling: bool) -> Array:
	var gear: Array = rows[0]
	if section == "arms":
		if selling:
			return [gear]
		var weapons: Array = gear.filter(func(entry): return String(entry.get("badge", "")) != Equipment.slot_name(Equipment.ARMOR))
		var armors: Array = gear.filter(func(entry): return String(entry.get("badge", "")) == Equipment.slot_name(Equipment.ARMOR))
		return [weapons, armors]
	# よろず屋は、備品（と道具・交易品）の棚を上、仕込みの棚を下
	return [rows[2], rows[1]]


static func fill(camp: Control, selling: bool = false) -> void:
	var view: Vector2 = camp.get_viewport_rect().size
	var w: float = view.x - 32.0
	var h: float = maxf(view.y - 150.0, 440.0)
	var canvas:= Control.new()
	canvas.name = "ShopCanvas"
	canvas.custom_minimum_size = Vector2(w, h)
	canvas.mouse_filter = Control.MOUSE_FILTER_PASS
	camp.store_box.add_child(canvas)
	var shelves: Array = _section_rows(_sell_shelves(camp) if selling else _shelves(camp), selling)
	var panel:= Control.new()
	panel.name = "ShopInfo"
	panel.position = Vector2(w - PANEL_W - 14, 0)
	panel.size = Vector2(PANEL_W, h - 70)
	canvas.add_child(panel)
	var keeper_h:= 72.0
	if selling:
		_build_wants(canvas)
	else:
		_build_keeper(canvas, w - PANEL_W - 44.0)
	var area_w: float = w - PANEL_W - 44.0
	var shelf_h: float = (h - keeper_h - 8.0) / 3.0
	if shelves.size() < 3:
		shelf_h = (h - keeper_h - 8.0) / 2.0
	var all: Array = []
	for row in shelves.size():
		for entry in shelves[row]:
			all.append(entry)
	var chosen: Dictionary = {}
	for entry in all:
		if entry["key"] == picked_key:
			chosen = entry
	var tiles: Array = []
	var show:= func(entry: Dictionary) -> void:
		picked_key = entry["key"]
		for tile in tiles:
			tile.get_meta("glow").visible = tile.get_meta("key") == picked_key
		_fill_info(camp, panel, entry)
	# 1品1行の横長（仕込みの一覧と同じ）：棚ごとに見出し、収まらなければ縦に送る
	var scroll:= ScrollContainer.new()
	scroll.name = "ShopList"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.position = Vector2(0, keeper_h + 4)
	scroll.size = Vector2(area_w, h - keeper_h - 12)
	canvas.add_child(scroll)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	column.custom_minimum_size.x = area_w - 14
	scroll.add_child(column)
	var heads: Array = _section_heads(selling)
	for row in shelves.size():
		var list: Array = shelves[row]
		if list.is_empty():
			if selling and row == 0:
				column.add_child(OptionsScreen._text(L.t("sell458.pack_none"), 15, DIM))
			continue
		if row < heads.size():
			var head:= OptionsScreen._text(String(heads[row]), 15, GOLD)
			UI.use_title_font(head)
			column.add_child(head)
		for entry in list:
			var line:= _list_row(entry, area_w - 14, show)
			column.add_child(line)
			tiles.append(line)
	if chosen.is_empty() and not all.is_empty():
		chosen = all[0]
	if not chosen.is_empty():
		show.call(chosen)
	else:
		# 品が1つも無くても、「買う／売る」の切り替えは出す
		_add_toggle(camp, panel)


static func _add_toggle(camp: Control, panel: Control) -> void:
	panel.add_child(GameFrame.board(Rect2(-12, -8, PANEL_W + 24, 56)))
	var toggle:= HBoxContainer.new()
	toggle.add_theme_constant_override("separation", 36)
	toggle.position = Vector2(10, 2)
	toggle.size.y = 40
	panel.add_child(toggle)
	toggle.draw.connect(func(): GameFrame.draw_dividers(toggle, toggle.get_children(), 6.0, 2.0))
	for side in [["buy", "camp.store.buy"], ["sell", "camp.store.sell"]]:
		var to: String = side[0]
		var pick:= OptionsScreen._link(L.t(String(side[1])), 24, INK, null)
		pick.name = "Shop_" + to
		UI.use_title_font(pick)
		OptionsScreen._mark(pick, camp.store_tab == to)
		pick.pressed.connect(func():
			Sfx.play("tab")
			camp.store_tab = to
			camp._refresh_store())
		toggle.add_child(pick)


# 右の説明が枠からはみ出すなら、語りを消し、それでも長ければ効果の字を小さくする
static func _fit_info(column: VBoxContainer, text: RichTextLabel, room: float) -> void:
	for step in 8:
		if not is_instance_valid(column) or not column.is_inside_tree():
			return
		await column.get_tree().process_frame
		if not is_instance_valid(column) or column.get_combined_minimum_size().y <= room:
			return
		var flavor:= column.get_node_or_null("Flavor") as Control
		if flavor != null and flavor.visible:
			flavor.visible = false
			continue
		var size_now: int = text.get_theme_font_size("normal_font_size")
		if size_now <= 14:
			return
		text.set_meta(UI.SMALL_OK, "長い説明を枠に収める")
		text.add_theme_font_size_override("normal_font_size", size_now - 1)


# 効果の文が行の枠に収まるまで字を小さくし、上下の真ん中に置く（描いた高さで見る）
static func _fit_effect(effect: RichTextLabel, row_h: float, x: float) -> void:
	for step in 10:
		if not is_instance_valid(effect) or not effect.is_inside_tree():
			return
		await effect.get_tree().process_frame
		if not is_instance_valid(effect):
			return
		var size_now: int = effect.get_theme_font_size("normal_font_size")
		var tall: float = effect.get_content_height()
		if tall <= row_h - 6 or size_now <= 10:
			effect.position = Vector2(x, maxf((row_h - tall) / 2.0, 2.0))
			return
		effect.add_theme_font_size_override("normal_font_size", size_now - 1)


# 棚の見出し
static func _section_heads(selling: bool) -> Array:
	if section == "arms":
		return [L.t("camp.shop.head_gear")] if selling else [Equipment.slot_name(Equipment.WEAPON), Equipment.slot_name(Equipment.ARMOR)]
	return [L.t("camp.shop.head_other"), L.t("camp.shop.tag_fitting")]


# 1品の横長の行：格の色の枠のアイコン・何の品かの札・名前・効果の文（全部）・値段
static func _list_row(entry: Dictionary, width: float, show: Callable) -> Control:
	var row_h:= 50.0
	var line:= Control.new()
	line.name = "Shelf_" + String(entry["key"])
	line.custom_minimum_size = Vector2(width, row_h)
	line.mouse_filter = Control.MOUSE_FILTER_STOP
	line.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	line.set_meta("key", entry["key"])
	var grade_color: Color = entry["color"]
	var lit:= { "hover": false }
	var glow:= Control.new()
	glow.visible = false
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(glow)
	line.set_meta("glow", glow)
	line.draw.connect(func():
		var picked: bool = glow.visible
		line.draw_rect(Rect2(0, 0, width, row_h), Color(0, 0, 0, 0.6) if not lit["hover"] else Color(0.12, 0.09, 0.05, 0.75))
		line.draw_rect(Rect2(0, 0, width, row_h), GOLD if picked else Color(1, 1, 1, 0.12), false, 2.0 if picked else 1.0)
		line.draw_rect(Rect2(5, 7, 36, 36), Color(grade_color.darkened(0.55), 0.95))
		line.draw_rect(Rect2(5, 7, 36, 36), grade_color, false, 2.0))
	glow.visibility_changed.connect(line.queue_redraw)
	var art: Control = entry["art"].call(30)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = Vector2(8, 10)
	line.add_child(art)
	# 何の品かは、横の［工兵］［短剣］［軽］などの札で分かる（武器・鎧の札は出さない）
	var x:= 52.0
	var badge_text: String = ""
	# 格の色を明るくして、暗い板の上でも読みやすく
	var name_color: Color = grade_color.lightened(0.5) if grade_color.get_luminance() < 0.75 else grade_color
	var name_label:= OptionsScreen._text(String(entry["name"]), 17, name_color)
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.position = Vector2(x, 13)
	name_label.size = Vector2(190, 24)
	line.add_child(name_label)
	x += 198.0
	var tag_text: String = String(entry.get("tag", ""))
	if tag_text != "" and tag_text != badge_text:
		var tag:= OptionsScreen._text(tag_text, 15, Color(0.95, 0.84, 0.6))
		tag.position = Vector2(x, 13)
		line.add_child(tag)
	x += 86.0
	# 効果の文（全部。長ければ小さく2行）
	var text: String = String(entry.get("power", ""))
	# 同じ文が2度出ないように、まとまりごとに1度だけ
	var parts: Array = []
	for piece in String(entry.get("text", "")).replace("\n", "　").split("　", false):
		var clean: String = piece.strip_edges()
		if clean != "" and not parts.has(clean) and not parts.any(func(seen): return seen.contains(clean)):
			parts.append(clean)
	# 「団に、この武器を持てる人がいない」は、色を変えて短く
	var nobody_line: String = L.t("item.wield.party_none")
	var nobody: bool = parts.has(nobody_line)
	parts.erase(nobody_line)
	var body: String = "　".join(PackedStringArray(parts))
	if text.begins_with("［") and text.find("］") > 0 and text.find("］") < 8:
		text = text.substr(text.find("］") + 1).strip_edges()
	var tag_prefix: String = String(entry.get("tag", "")).strip_edges()
	# 英語などでは、文のほうの札が［］ではなく [] になっている
	for prefix in [tag_prefix, tag_prefix.replace("［", "[").replace("］", "]")]:
		if prefix != "" and body.begins_with(prefix):
			body = body.substr(prefix.length()).strip_edges()
		if prefix != "" and text.begins_with(prefix):
			text = text.substr(prefix.length()).strip_edges()
	if text != "" and body != "":
		text += "　" + body
	elif text == "":
		text = body
	var price_w:= 96.0
	if nobody:
		text += ("　" if text != "" else "") + "[color=#b0a898]" + L.t("camp.shop.nobody_short") + "[/color]"
	var effect_w: float = width - x - price_w - 8
	# 1行に収まらなければ字を小さくして2行（それでも長ければ、さらに小さく）
	var plain_len: int = RegEx.create_from_string("\\[[^\\]]*\\]").sub(text, "", true).length()
	var font_size:= 15
	while font_size > 11 and plain_len * font_size * 1.0 > effect_w * (1.0 if font_size >= 15 else 2.0):
		font_size -= 1
	var effect:= _rich(_armor_icons(text), font_size, INK)
	effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect.size = Vector2(effect_w, row_h - 4)
	effect.position = Vector2(x, 14 if font_size >= 15 else 5)
	line.add_child(effect)
	_fit_effect.call_deferred(effect, row_h, x)
	# 値段
	var price: int = entry["price"]
	var wanted: bool = entry.get("wanted", false)
	var price_color: Color = GOLD if wanted else (DEBT if price > Run.gold and not entry.has("verb") else (SALE if entry.get("sale", false) else INK))
	var money:= Icons.number("gold", L.t("camp.purse"), str(price), "", 18, 18, price_color)
	money.mouse_filter = Control.MOUSE_FILTER_IGNORE
	money.alignment = BoxContainer.ALIGNMENT_END
	money.position = Vector2(width - price_w - 6, 0)
	money.size = Vector2(price_w, row_h - 4)
	line.add_child(money)
	if not entry["can"]:
		art.modulate = Color(0.6, 0.6, 0.6)
		name_label.modulate = Color(1, 1, 1, 0.6)
	line.mouse_entered.connect(func():
		lit["hover"] = true
		line.queue_redraw())
	line.mouse_exited.connect(func():
		lit["hover"] = false
		line.queue_redraw())
	line.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			Sfx.play("tab")
			show.call(entry)
			if _double_tap(String(entry["key"]), event) and entry["can"]:
				(entry["buy"] as Callable).call())
	return line


# 左上（備品の下）：店の主人の小さな胸像と「店の主人」、ひとこと1行
static func _build_keeper(canvas: Control, width: float = 860.0) -> void:
	canvas.add_child(GameFrame.board(Rect2(-8, -6, width + 16, 66)))
	var bust:= TextureRect.new()
	bust.texture = load("res://images/town/keeper_%s.png" % ("arms" if section == "arms" else "goods"))
	bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bust.size = Vector2(52, 52)
	bust.position = Vector2(4, 0)
	canvas.add_child(bust)
	var who:= OptionsScreen._text(L.t("camp.shop.keeper_arms" if section == "arms" else "camp.shop.keeper_goods"), 13, DIM)
	who.position = Vector2(66, 0)
	canvas.add_child(who)
	var lines: Array = L.t("camp.shop.keeper_lines" if section == "arms" else "camp.shop.goods_lines").split("|")
	var seed_index: int = absi(hash(str(Run.map_pos) + str(Run.act))) % maxi(lines.size(), 1)
	var said:= OptionsScreen._text(L.t("camp.quote", { "text": String(lines[seed_index]) }), 17, INK)
	said.position = Vector2(66, 20)
	canvas.add_child(said)


static func _tile(entry: Dictionary, step: float, shelf_h: float, show: Callable) -> Control:
	var tile:= Control.new()
	tile.name = "Shelf_" + String(entry["key"])
	tile.size = Vector2(step, shelf_h)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tile.tooltip_text = String(entry["name"])
	tile.set_meta("key", entry["key"])
	var art_size: float = clampf(shelf_h * 0.42, 40.0, 84.0)
	var glow:= Control.new()
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.visible = false
	glow.size = tile.size
	glow.draw.connect(func():
		for k in 5:
			glow.draw_circle(Vector2(step / 2, shelf_h * 0.46 - art_size / 2), art_size * 0.75 - k * 6, Color(1, 0.8, 0.35, 0.07)))
	tile.add_child(glow)
	tile.set_meta("glow", glow)
	# 格の色で囲った四角いアイコン枠（背景の色でもレア度が分かる）
	var grade_color: Color = entry["color"]
	var box_size: float = art_size + 14.0
	var box:= Panel.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.position = Vector2(step / 2 - box_size / 2, shelf_h * 0.46 - art_size - 2 - 7)
	box.size = Vector2(box_size, box_size)
	var box_style:= StyleBoxFlat.new()
	box_style.bg_color = Color(grade_color.darkened(0.55), 0.92)
	box_style.border_color = grade_color.darkened(0.1)
	box_style.set_border_width_all(3)
	box_style.set_corner_radius_all(8)
	box_style.shadow_color = Color(0, 0, 0, 0.45)
	box_style.shadow_size = 4
	box_style.shadow_offset = Vector2(0, 3)
	box.add_theme_stylebox_override("panel", box_style)
	tile.add_child(box)
	var shine:= Control.new()
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shine.size = box.size
	shine.draw.connect(func():
		shine.draw_rect(Rect2(5, 5, box_size - 10, box_size * 0.38), Color(1, 1, 1, 0.07)))
	box.add_child(shine)
	var art: Control = entry["art"].call(int(art_size))
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = Vector2(step / 2 - art_size / 2, shelf_h * 0.46 - art_size - 2)
	tile.add_child(art)
	# 左上の札：何の品か（武器・鎧・仕込み・備品・道具など）
	var badge_text: String = String(entry.get("badge", ""))
	if badge_text == "" and String(entry.get("tag", "")) in [L.t("camp.shop.tag_supply"), L.t("camp.shop.tag_trade"), L.t("camp.shop.tag_item"), L.t("camp.shop.tag_pouch"), L.t("camp.shop.tag_fitting")]:
		badge_text = String(entry["tag"])
	if badge_text != "":
		var badge:= PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var badge_style:= StyleBoxFlat.new()
		badge_style.bg_color = Color(0.1, 0.07, 0.05, 0.95)
		badge_style.border_color = grade_color
		badge_style.set_border_width_all(2)
		badge_style.set_corner_radius_all(5)
		badge_style.content_margin_left = 5
		badge_style.content_margin_right = 5
		badge.add_theme_stylebox_override("panel", badge_style)
		var badge_label:= OptionsScreen._text(badge_text, 12, INK)
		badge.add_child(badge_label)
		tile.add_child(badge)
		badge.position = box.position + Vector2(-10, -8)
	# 名前の下：ひと目で分かる効果のひとこと
	var brief: String = String(entry.get("power", ""))
	if brief == "":
		brief = String(entry.get("text", "")).get_slice("\n", 0)
	# 絵や色の記号は外す（[弓] などの文字の札は残す）。先頭が札と同じなら省く
	brief = RegEx.create_from_string("\\[img[^\\]]*\\][^\\[]*\\[/img\\]").sub(brief, "", true)
	brief = RegEx.create_from_string("\\[/?(color|b|i|u|url|font_size)[^\\]]*\\]").sub(brief, "", true).strip_edges()
	var tag_text: String = String(entry.get("tag", "")).strip_edges()
	if tag_text != "" and brief.begins_with(tag_text):
		brief = brief.substr(tag_text.length()).strip_edges()
	tile.set_meta("brief", brief)
	var name_label:= OptionsScreen._text(String(entry["name"]), 15, entry["color"])
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	name_label.position = Vector2(2, shelf_h * 0.46 + 12)
	name_label.size = Vector2(step - 4, 20)
	tile.add_child(name_label)
	var line:= HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 8)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.position = Vector2(0, shelf_h * 0.46 + 34)
	line.size = Vector2(step, 22)
	tile.add_child(line)
	if String(entry["tag"]) != "":
		line.add_child(OptionsScreen._text(String(entry["tag"]), 13, DIM))
	var price: int = entry["price"]
	var wanted: bool = entry.get("wanted", false)
	var price_color: Color = GOLD if wanted else (DEBT if price > Run.gold and not entry.has("verb") else (SALE if entry.get("sale", false) else INK))
	var money:= Icons.number("gold", L.t("camp.purse"), str(price), "", 20 if wanted else 16, 19 if wanted else 15, price_color)
	money.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(money)
	if wanted:
		line.add_child(OptionsScreen._text("▲", 16, GOLD))
		var halo:= Control.new()
		halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		halo.show_behind_parent = true
		halo.size = Vector2(step, 22)
		halo.draw.connect(func(): halo.draw_rect(Rect2(step * 0.2, 0, step * 0.6, 22), Color(1, 0.8, 0.35, 0.14)))
		line.add_child(halo)
		halo.top_level = false
	if String(entry.get("worn_by", "")) != "":
		var by:= OptionsScreen._text(String(entry["worn_by"]), 12, DIM)
		by.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		by.position = Vector2(0, shelf_h * 0.46 - art_size - 28)
		by.size = Vector2(step, 16)
		tile.add_child(by)
	if brief != "":
		var brief_label:= OptionsScreen._text(brief, 12, Color(0.85, 0.82, 0.72))
		brief_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		brief_label.clip_text = true
		brief_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		brief_label.position = Vector2(2, shelf_h * 0.46 + 56)
		brief_label.size = Vector2(step - 4, 16)
		brief_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(brief_label)
		tile.tooltip_text = String(entry["name"]) + "\n" + brief
	if not entry["can"]:
		art.modulate = Color(0.6, 0.6, 0.6)
	tile.mouse_entered.connect(func(): art.modulate = Color(1.15, 1.1, 0.95) if entry["can"] else Color(0.7, 0.7, 0.7))
	tile.mouse_exited.connect(func(): art.modulate = Color.WHITE if entry["can"] else Color(0.6, 0.6, 0.6))
	tile.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			Sfx.play("tab")
			show.call(entry)
			if _double_tap(String(entry["key"]), event) and entry["can"]:
				(entry["buy"] as Callable).call())
	return tile


# 右：名前（格の色）／格・種類／強さ／効果の文／フレーバー／線の下に傭兵ごとの変化／「買う 値段」
static func _fill_info(camp: Control, panel: Control, entry: Dictionary) -> void:
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()
	# 枠：買う/売る、品の説明、下の「買う」
	_add_toggle(camp, panel)
	panel.add_child(GameFrame.board(Rect2(-12, 54, PANEL_W + 24, panel.size.y - 54 - 80)))
	panel.add_child(GameFrame.board(Rect2(-12, panel.size.y - 74, PANEL_W + 24, 78)))
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	column.position = Vector2(4, 66)
	column.size = Vector2(PANEL_W - 8, panel.size.y - 150)
	panel.add_child(column)
	var title:= OptionsScreen._text(String(entry["name"]), 26, entry["color"])
	UI.use_title_font(title)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size.x = PANEL_W
	column.add_child(title)
	if String(entry.get("kind_line", "")) != "":
		column.add_child(OptionsScreen._text(String(entry["kind_line"]), 16, DIM))
	if String(entry.get("power", "")) != "":
		var power:= _rich(String(entry["power"]), 22, INK)
		power.custom_minimum_size = Vector2(PANEL_W, 28)
		column.add_child(power)
	var full: String = String(entry["text"])
	var skill_line: String = String(entry.get("skill", ""))
	if skill_line != "":
		# 右の説明では、技は名前だけでなく中身まで出す（名前だけの方は消す）
		var name_only: String = String(entry.get("skill_name", ""))
		var sep: String = L.t("item.sep.list")
		full = full.replace(name_only + sep, "").replace(sep + name_only, "").replace(name_only, "").strip_edges()
		full += ("\n" if full != "" else "") + skill_line
	var text:= Icons.rich_label(full, 16, INK, false)
	text.custom_minimum_size.x = PANEL_W
	column.add_child(text)
	if entry.get("wanted", false):
		column.add_child(OptionsScreen._text(L.t("camp.shop.wanted_line"), 16, GOLD))
	if String(entry.get("flavor", "")) != "":
		var flavor:= OptionsScreen._text(String(entry["flavor"]), 14, DIM)
		flavor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		flavor.custom_minimum_size.x = PANEL_W
		flavor.max_lines_visible = 2
		flavor.name = "Flavor"
		column.add_child(flavor)
	_fit_info.call_deferred(column, text, column.size.y)
	var who: Array = entry.get("who", [])
	if String(entry.get("where", "")) != "":
		who = [[String(entry["where"]), DIM]] + who
	if not who.is_empty():
		var line:= Control.new()
		line.custom_minimum_size = Vector2(PANEL_W, 8)
		line.draw.connect(func(): line.draw_line(Vector2(0, 4), Vector2(PANEL_W, 4), GOLD_LINE, 1.0))
		column.add_child(line)
		for row in who.slice(0, 5):
			var row_text: String = String(row[0])
			var who_row:= HBoxContainer.new()
			who_row.custom_minimum_size = Vector2(PANEL_W, 24)
			column.add_child(who_row)
			var parts: PackedStringArray = row_text.split("　", false, 1)
			var who_name:= OptionsScreen._text(parts[0], 17, INK if row[1] != DIM else DIM)
			who_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			who_row.add_child(who_name)
			if parts.size() > 1:
				var value:= _rich("[right]%s[/right]" % _armor_icons(parts[1]), 17, row[1])
				value.custom_minimum_size.x = 150
				who_row.add_child(value)
	# 下：「買う 値段」（金の線ではさむ）
	var box:= Control.new()
	box.position = Vector2(0, panel.size.y - 66)
	box.size = Vector2(PANEL_W, 62)
	box.draw.connect(func():
		box.draw_line(Vector2(0, 2), Vector2(PANEL_W, 2), GOLD_LINE, 1.5)
		box.draw_line(Vector2(0, 60), Vector2(PANEL_W, 60), GOLD_LINE, 1.5))
	panel.add_child(box)
	var price: int = entry["price"]
	var verb:= OptionsScreen._link(L.t(String(entry.get("verb", "camp.shop.buy_n")), { "n": price }), 26, INK if entry["can"] else DIM, null)
	verb.name = "ShopBuy"
	UI.use_title_font(verb)
	verb.custom_minimum_size = Vector2(PANEL_W, 56)
	verb.alignment = HORIZONTAL_ALIGNMENT_CENTER
	verb.position = Vector2(0, 3)
	verb.disabled = not entry["can"]
	verb.tooltip_text = String(entry.get("why", ""))
	if price > Run.gold and not entry.has("verb"):
		verb.add_theme_color_override("font_color", DEBT)
	verb.pressed.connect(func(): (entry["buy"] as Callable).call())
	box.add_child(verb)
	if entry.has("pilfer"):
		var lift:= OptionsScreen._link(L.t("camp.store.pilfer"), 16, Color(0.8, 0.6, 1.0), null)
		OptionsScreen._box(lift)
		lift.tooltip_text = L.t("camp.store.pilfer_tip_wanted" if Market.pilfer_wanted_next() else "camp.store.pilfer_tip", { "towns": Market.WANTED_TOWNS })
		lift.position = Vector2(0, panel.size.y - 104)
		lift.pressed.connect(entry["pilfer"])
		panel.add_child(lift)


# ---------------------------------------------------------------- 品の一覧

static func _chip_art(maker: Callable) -> Callable:
	return func(size: int) -> Control:
		var made: Control = maker.call(size)
		# 枠なしで絵だけ（見本どおり）
		var pic = made.get("picture")
		if pic is Texture2D:
			made.queue_free()
			var art:= TextureRect.new()
			art.texture = pic
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			art.size = Vector2(size, size)
			return art
		made.custom_minimum_size = Vector2(size, size)
		made.size = Vector2(size, size)
		return made


static func _texture_art(texture: Texture2D) -> Callable:
	return func(size: int) -> Control:
		var art:= TextureRect.new()
		art.texture = texture
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.size = Vector2(size, size)
		return art


# 古い作りの行（交易品・道具・道具袋・くず）を見えない所で作って、その「買う」ボタンを押す
static func _legacy_buy(camp: Control, make_row: Callable) -> Callable:
	return func():
		var holder:= VBoxContainer.new()
		holder.visible = false
		camp.add_child(holder)
		make_row.call(holder)
		var buttons: Array = holder.find_children("*", "Button", true, false)
		if not buttons.is_empty():
			(buttons[0] as Button).pressed.emit()
		if is_instance_valid(holder):
			holder.queue_free()


static func _shelves(camp: Control) -> Array:
	var town: Dictionary = Market.shop_node()
	var no_buy: bool = Vows.active("no_buy")
	var gear: Array = []
	var fits: Array = []
	var misc: Array = []
	for kind in [Market.GEAR, Market.FITTING, Market.SUPPLY]:
		var goods: Array = Market.shelf(kind)
		for i in goods.size():
			var id: String = goods[i]
			if id == "":
				continue
			var price: int = Market.buy_price(kind, i)
			var grade: String = Market.grade_of(kind, id)
			var entry:= {
				"key": "%s_%d" % [kind, i], "name": Market.name_of(kind, id), "color": Grades.color(grade),
				"price": price, "sale": Market.on_sale(town, kind, i), "can": Run.can_afford(price) and not no_buy,
				"text": Market.text_of(kind, id), "why": L.t("camp.store.cant_buy") if no_buy else "",
			}
			var index: int = i
			var kind_name: String = kind
			if kind == Market.GEAR:
				entry["art"] = _texture_art(Equipment.icon(id))
				entry["tag"] = _gear_tag(id)
				entry["kind_line"] = "%s　%s" % [Grades.grade_name(grade), _gear_kind(id)]
				var is_armor: bool = Equipment.ITEMS[id]["slot"] == Equipment.ARMOR
				entry["badge"] = Equipment.slot_name(Equipment.ARMOR if is_armor else Equipment.WEAPON)
				entry["power"] = _gear_power(id) if is_armor else ""
				entry["text"] = _armor_text(id) if is_armor else _weapon_text(id)
				entry["skill"] = _skill_line(id)
				entry["skill_name"] = _skill_name(id)
				entry["flavor"] = Equipment.flavor(id)
				entry["who"] = _gear_who(id)
				entry["buy"] = func(): camp._ask_buy_gear(index)
				gear.append(entry)
			elif kind == Market.FITTING:
				entry["art"] = _chip_art(func(size: int): return Fittings.chip(id, size))
				var fit_kind: String = str(Fittings.FITTINGS.get(id, {}).get("kind", ""))
				entry["tag"] = L.t("camp.shop.fit_attack") if fit_kind == Fittings.ATTACK else (L.t("camp.shop.fit_block") if fit_kind == Fittings.BLOCK else L.t("camp.shop.tag_fitting"))
				entry["kind_line"] = Grades.grade_name(grade) + "　" + L.t("camp.shop.tag_fitting")
				entry["badge"] = L.t("camp.shop.tag_fitting")
				entry["buy"] = func(): camp._buy_in_store(kind_name, index)
				fits.append(entry)
			else:
				entry["art"] = _chip_art(func(size: int): return Supplies.chip(id, size))
				entry["tag"] = L.t("camp.shop.tag_supply")
				entry["kind_line"] = L.t("camp.shop.tag_supply")
				entry["buy"] = func(): camp._buy_in_store(kind_name, index)
				# 傭兵組合の許し状は、よろず屋のいちばん上に置く
				if id == "guild_license":
					misc.push_front(entry)
				else:
					misc.append(entry)
			if Market.can_pilfer(kind, i):
				entry["pilfer"] = func(): camp._pilfer_in_store(kind_name, index)
	var good: String = Trade.local_good(town)
	if good != "":
		var trade_price: int = Trade.buy_price(town)
		var block: String = Trade.buy_block()
		misc.append({ "key": "trade", "name": Trade.good_name(good), "color": Trade.COLOR, "price": trade_price, "can": block == "",
			"text": Trade.buyer_line(good), "why": block, "tag": L.t("camp.shop.tag_trade"), "kind_line": L.t("camp.shop.tag_trade"),
			"art": _chip_art(func(size: int): return Trade.chip(good, size)), "buy": func(): camp._buy_trade() })
	for item_id in Consumables.ITEMS:
		if not Consumables.town_stock(town).has(item_id):
			continue
		var item_price: int = Consumables.buy_price(item_id)
		var item_block: String = Consumables.buy_block(item_id)
		var item: String = item_id
		misc.append({ "key": "item_" + item_id, "name": Consumables.item_name(item_id), "color": Consumables.COLOR, "price": item_price,
			"can": item_block == "", "text": Consumables.text(item_id), "why": item_block, "tag": L.t("camp.shop.tag_item"),
			"kind_line": L.t("camp.shop.tag_item"), "art": _chip_art(func(size: int): return Consumables.chip(item, size)),
			"buy": func():
				if not Consumables.buy(item):
					Sfx.play("deny")
				camp._refresh_store()
				camp._refresh() })
	# 兆しの品（がらくた）：町に1つだけ。買うと兆しが重なる
	if Omens.has_junk(town):
		var junk_price: int = Market.junk_price(town)
		var junk_block: String = L.t("trade.block.vow") if Vows.active("no_buy") else ("" if Run.can_afford(junk_price) else L.t("trade.block.gold"))
		misc.append({ "key": "omen_junk", "name": Omens.junk_name(town), "color": Omens.COLOR, "price": junk_price,
			"can": junk_block == "", "text": L.t("camp.store.junk_info", { "name": Omens.junk_name(town), "stir": Omens.stir() }), "why": junk_block,
			"tag": L.t("camp.shop.tag_omen"), "kind_line": L.t("camp.shop.tag_omen"),
			"art": _chip_art(func(size: int): return Icons.chip(Omens.JUNK_ICON, Omens.junk_name(town), "", size)),
			"buy": func(): camp._buy_junk() })
	var pouch_shelf: Array = Pouch.town_shelf(town)
	for k in pouch_shelf.size():
		var pid: String = pouch_shelf[k]
		var pouch_price: int = Pouch.buy_price(pid)
		var pouch_block: String = Pouch.buy_block(town, k)
		var pouch_index: int = k
		misc.append({ "key": "pouch_%d" % k, "name": Pouch.item_name(pid), "color": Pouch.color(pid), "price": pouch_price,
			"can": pouch_block == "", "text": Pouch.text(pid), "why": pouch_block, "tag": L.t("camp.shop.tag_pouch"),
			"kind_line": L.t("camp.shop.tag_pouch"), "art": _chip_art(func(size: int): return Pouch.chip(pid, size)),
			"buy": func():
				# 隠したボタンを押す作り（_legacy_buy）は、指で触る遊び方では「1度目は構えるだけ」になって買えなかったので、直接買う
				if not Pouch.buy(town, pouch_index):
					Sfx.play("deny")
				camp._refresh_store()
				camp._refresh() })
	return [gear, fits, misc]


static func _gear_tag(id: String) -> String:
	if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR:
		var weight: String = Equipment.weight_name(id)
		return "［%s］" % weight if weight != "" else ""
	var line: String = Equipment.wield_line(id)
	return "［%s］" % MercTypes.line_name(line) if line != "" else ""


static func _gear_kind(id: String) -> String:
	if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR:
		var weight: String = Equipment.weight_name(id)
		return L.t("camp.shop.armor_kind", { "weight": weight }) if weight != "" else Equipment.slot_name(Equipment.ARMOR)
	return Equipment.slot_name(Equipment.WEAPON)


# 武器の強さ・追加の効果・デメリット（1行目の強さは short_effect で出すので、2行目から後ろを足す）
static func _weapon_text(id: String) -> String:
	var lines: PackedStringArray = [Equipment.short_effect(id).replace("　", " ")]
	lines.append_array(Equipment.describe(id).split("\n").slice(1))
	return "\n".join(lines)


# 鎧の追加の効果とデメリット（装甲の数字は強さの行に出すので、ここでは省く）
static func _armor_text(id: String) -> String:
	return Equipment.describe_armor(id).trim_prefix(L.t("item.short2.armor", { "n": Equipment.ITEMS[id].get("armor", 0) })).trim_prefix(L.t("item.sep.list")).strip_edges()


static func _skill_name(id: String) -> String:
	return "" if Equipment.skill(id).is_empty() else L.t("item.short2.skill", { "name": L.t(Equipment.ITEMS[id]["skill"]["name"]) })


# 右の説明に出す、技の中身
static func _skill_line(id: String) -> String:
	if Equipment.skill(id).is_empty():
		return ""
	return L.t("item.fx.skill", { "text": Equipment.skill_text(id) })


# 強さの行：装甲は印＋数字
static func _gear_power(id: String) -> String:
	var item: Dictionary = Equipment.ITEMS[id]
	if item["slot"] == Equipment.ARMOR:
		return "[img=22]%s[/img] %d" % [Icons.texture("armor").resource_path, int(item.get("armor", 0))]
	return Equipment.short_effect(id).replace("　", " ")


# 付けられる傭兵ごとの変化（良くなる人は緑、変わらない人はうすく）
static func _gear_who(id: String) -> Array:
	var rows: Array = []
	var camp_script = load("res://scripts/camp.gd")
	for merc: Merc in load("res://scripts/battle.gd").party:
		if merc.is_dead() or merc.escort or not merc.can_equip(id):
			continue
		var gain: int = camp_script.gear_gain(merc, id)
		var key: String = camp_script.gear_key(id)
		var old: String = merc.slot_item(Equipment.ITEMS[id]["slot"])
		var text: String = "%s　%s → %s" % [merc.called(), camp_script.gear_value_text(old, key), L.t("camp.buy.short_%s" % key, { "n": Equipment.stat(id, key) })]
		rows.append([text, GREEN if gain > 0 else DIM])
	return rows


# ---------------------------------------------------------------- 売る

static func _build_wants(canvas: Control) -> void:
	var town: Dictionary = Market.shop_node()
	var want: String = Market.premium_name(town.get("premium", "fine"))
	var line:= OptionsScreen._text(L.t("camp.shop.wants", { "what": want }), 22, GOLD)
	UI.use_title_font(line)
	line.position = Vector2(4, 14)
	canvas.add_child(line)


static func _pager(camp: Control, canvas: Control, row: int, page: int, count: int, at: Vector2) -> void:
	var box:= HBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.position = at
	canvas.add_child(box)
	var left:= OptionsScreen._link("◀", 16, GOLD, null)
	left.disabled = page <= 0
	left.pressed.connect(func():
		pages[row] = page - 1
		camp._refresh_store())
	box.add_child(left)
	box.add_child(OptionsScreen._text("%d / %d" % [page + 1, count], 15, INK))
	var right:= OptionsScreen._link("▶", 16, GOLD, null)
	right.disabled = page >= count - 1
	right.pressed.connect(func():
		pages[row] = page + 1
		camp._refresh_store())
	box.add_child(right)


static func _sell_entry(key: String, name: String, color: Color, price: int, text: String, art: Callable, on_sell: Callable, tag: String = "", wanted: bool = false) -> Dictionary:
	return { "key": key, "name": name, "color": color, "price": price, "can": true, "text": text, "tag": tag, "art": art,
		"buy": on_sell, "verb": "camp.shop.sell_n", "wanted": wanted, "kind_line": tag }


static func _sell_shelves(camp: Control) -> Array:
	var after: Callable = camp._refresh_store
	var party: Array = load("res://scripts/battle.gd").party
	var gear: Array = []
	var fits: Array = []
	var misc: Array = []
	for i in Run.stash.size():
		var id: String = Run.stash[i]
		if Equipment.bound(id):
			continue
		var heir_at: int = Heirlooms.stash_index(i)
		var shown: String = Heirlooms.name_of(heir_at) if heir_at >= 0 else Equipment.item_name(id)
		var index: int = i
		var entry:= _sell_entry("sg_%d" % i, shown, Grades.color(Grades.of_item(id)), Repair.stash_sell_price(i), _weapon_text(id) if Equipment.ITEMS[id]["slot"] != Equipment.ARMOR else "",
			_texture_art(Equipment.icon(id)), func():
				camp.sell(index)
				after.call(), _gear_tag(id), Market.is_premium(Market.GEAR, id))
		entry["kind_line"] = "%s　%s" % [Grades.grade_name(Grades.of_item(id)), _gear_kind(id)]
		if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR:
			entry["power"] = _gear_power(id)
			entry["text"] = _armor_text(id)
		entry["skill"] = _skill_line(id)
		entry["skill_name"] = _skill_name(id)
		entry["where"] = L.t("camp.shop.in_stash")
		entry["who"] = _gear_who(id)
		gear.append(entry)
	for merc: Merc in party:
		for slot in Equipment.SLOTS:
			var id: String = merc.slot_item(slot)
			if id == "" or merc.gear_locked(slot) or Equipment.bound(id):
				continue
			var price: int = Repair.merc_sell_price(merc, slot)
			var shown: String = Heirlooms.merc_label(merc, slot)
			var who_merc: Merc = merc
			var which: String = slot
			var entry:= _sell_entry("sw_%d_%s" % [party.find(merc), slot], shown, Grades.color(Grades.of_item(id)), price, _weapon_text(id) if Equipment.ITEMS[id]["slot"] != Equipment.ARMOR else "",
				_texture_art(Equipment.icon(id)), func():
					camp.ask_confirm(L.t("camp.sell.worn_ask", { "name": MercTypes.shown_name(who_merc.display_name), "slot": Equipment.slot_name(which) }),
						[L.t("camp.heir.sell_item", { "item": shown }), L.t("camp.heir.sell_price", { "price": price }), L.t("camp.sold_gone")], L.t("camp.sell.worn_yes"), func():
							camp.sell_equipped(who_merc, which)
							after.call()), _gear_tag(id), Market.is_premium(Market.GEAR, id))
			entry["worn_by"] = merc.called()
			entry["where"] = L.t("camp.shop.worn_by", { "name": merc.called() })
			entry["kind_line"] = "%s　%s" % [Grades.grade_name(Grades.of_item(id)), _gear_kind(id)]
			if slot == Equipment.ARMOR:
				entry["power"] = _gear_power(id)
				entry["text"] = _armor_text(id)
			entry["skill"] = _skill_line(id)
			entry["skill_name"] = _skill_name(id)
			gear.append(entry)
	for i in Run.fittings.size():
		var id: String = Run.fittings[i]
		var index: int = i
		fits.append(_sell_entry("sf_%d" % i, Fittings.fitting_name(id), Grades.color(Fittings.grade_of(id)), Fittings.sell_price(id), Fittings.fit_text(id),
			_chip_art(func(size: int): return Fittings.chip(id, size)), func():
				camp.sell_fitting(index)
				after.call(), L.t("camp.shop.tag_fitting"), Market.is_premium(Market.FITTING, id)))
	if camp.merchant_here() and Supplies.has("enemy_head"):
		misc.append(_sell_entry("head", Supplies.supply_name("enemy_head"), Grades.color(Grades.MASTER), Market.head_price(), Supplies.text_of("enemy_head"),
			_chip_art(func(size: int): return Supplies.chip("enemy_head", size)), camp.ask_sell_head, L.t("camp.shop.tag_supply")))
	var town: Dictionary = Market.town()
	for stack in Trade.stacks():
		var cargo: Dictionary = stack[0]
		var good: String = cargo["id"]
		var wanted: bool = not town.is_empty() and Trade.wants_of(town).has(good)
		misc.append(_sell_entry("sc_" + good + str(Run.cargo.find(cargo)), L.t("sell458.stack", { "name": Trade.good_name(good), "n": stack[1] }), Trade.COLOR, Trade.sell_price(cargo),
			Trade.text(good) + "\n" + Trade.origin_line(cargo), _chip_art(func(size: int): return Trade.chip(good, size, cargo)), func():
				Trade.sell(Run.cargo.find(cargo))
				after.call(), L.t("camp.shop.tag_trade"), wanted))
	for stack in Goods.stacks(Run.goods):
		var good_id: String = stack[0]
		misc.append(_sell_entry("sgd_" + good_id, L.t("sell458.stack", { "name": Goods.good_name(good_id), "n": stack[1] }), Grades.color(Goods.grade_of(good_id)),
			Market.sell_price(Market.GOODS, good_id), Market.text_of(Market.GOODS, good_id),
			_chip_art(func(size: int): return Goods.chip(good_id, size)), func():
				Goods.sell(Run.goods.find(good_id))
				after.call(), L.t("camp.shop.tag_goods"), Market.is_premium(Market.GOODS, good_id)))
	for stack in Consumables.stacks():
		var item_id: String = stack[0]
		misc.append(_sell_entry("si_" + item_id, L.t("sell458.stack", { "name": Consumables.item_name(item_id), "n": stack[1] }), Consumables.COLOR,
			Consumables.sell_price(item_id), Consumables.text(item_id), _chip_art(func(size: int): return Consumables.chip(item_id, size)), func():
				Consumables.sell(item_id)
				after.call(), L.t("camp.shop.tag_item")))
	if camp.shop_here():
		for i in Run.pouch.size():
			var pid: String = Run.pouch[i]
			var index: int = i
			misc.append(_sell_entry("sp_%d" % i, Pouch.item_name(pid), Grades.color(Pouch.grade(pid)), Pouch.sell_price(pid), Pouch.text(pid),
				_chip_art(func(size: int): return Pouch.chip(pid, size)), func():
					Pouch.sell(index)
					after.call(), L.t("camp.shop.tag_pouch")))
	return [gear, fits, misc]


static func _rich(text: String, size: int, color: Color) -> RichTextLabel:
	var label:= RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("normal_font_size", size)
	label.add_theme_color_override("default_color", color)
	label.text = text
	return label


# 「装甲 12」「装甲12」を装甲の印＋数字に
static func _armor_icons(text: String) -> String:
	return stat_icons(text)


# 「ダメージ ＋2」「ブロック ＋1」「装甲 40」を、アイコン＋数字に（剣・盾・鎧の印）
static func stat_icons(text: String, size: int = 18) -> String:
	text = UI.tint_bad(text)
	var pairs: Array = [
		[L.t("item.short.damage", { "n": "" }).strip_edges(), "intent_attack"],
		[L.t("camp.gear.damage_n", { "n": "" }).strip_edges(), "intent_attack"],
		[L.t("item.short.block", { "n": "" }).strip_edges(), "block"],
		[L.t("camp.gear.block_n", { "n": "" }).strip_edges(), "block"],
	]
	for pair in pairs:
		var word: String = String(pair[0])
		if word == "":
			continue
		# 「ダメージ ＋」→ 印＋「＋」（符号は残す）
		var sign: String = word.right(1)
		var head: String = word.left(word.length() - 1).strip_edges()
		text = text.replace(head + " " + sign, "[img=%d]%s[/img]%s" % [size, Icons.texture(pair[1]).resource_path, sign])
		text = text.replace(head + sign, "[img=%d]%s[/img]%s" % [size, Icons.texture(pair[1]).resource_path, sign])
	var armor_word: String = L.t("camp.stat.armor")
	text = text.replace(armor_word + " ", "[img=%d]%s[/img]" % [size, Icons.texture("armor").resource_path])
	# 「金 ＋8」「金 10」→ 金貨の印＋数字（「金貨」「金色」などはそのまま）
	var gold_re:= RegEx.create_from_string("金\\s?(?=[＋+−\\-]?[0-9０-９])")
	text = gold_re.sub(text, "[img=%d]%s[/img]" % [size, Icons.texture("gold").resource_path], true)
	return text
