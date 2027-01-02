class_name LordScreen
extends Control
# 領主の支度（机の上の品と札）と、中ボス・決戦の戦利品（頭目の天幕）。管理者モードだけの見た目。
# 選べる中身と、選んだときに起きることは今のまま（camp.gd の choose_provision を呼ぶ）。
# - 品か札を1回押すと、その品が持ち上がって光り、札の縁が金色になる。もう一度押すと決まる。

const ART:= "res://images/ui2/event_lord/"
const Battle:= preload("res://scripts/battle.gd")
const CENTERS:= [260.0, 640.0, 1020.0]
const LORD_PICTURES:= { "gold": "item_purse", "recruit": "item_scroll", "gear": "item_key" }
const SPOIL_PICTURES:= { "captured_banner": "spoil_captured_banner", "locked_chest": "spoil_locked_chest", "strategist_map": "spoil_strategist_map" }

const INK:= Color("#3a2a1e")
const INK_DIM:= Color("#6a5848")
const GOLD_INK:= Color("#a8781a")
const GREEN_INK:= Color("#2f7a3a")
const BLUE_INK:= Color("#2f4f8a")
const GRAY_INK:= Color("#7a7068")
const RED_INK:= Color("#a8322a")
const TAG_PAPER:= Color("#f4ead6")

var camp: Node
var offers: Array = []
var spoils:= false
var chosen:= -1
var items: Array = []
var tags: Array = []
var notes: Array = []


# camp.gd から開く。いちばん上に重ねて出す。
static func open(camp_node: Node) -> void:
	var old:= camp_node.get_node_or_null("LordLayer")
	if old != null:
		old.queue_free()
	var layer:= CanvasLayer.new()
	layer.name = "LordLayer"
	layer.layer = 40
	camp_node.add_child(layer)
	# 余った所は暗く塗る（画面の形が 16:9 でないとき）
	var shade:= ColorRect.new()
	shade.color = UI2.DARK
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var screen:= LordScreen.new()
	screen.name = "LordScreen"
	screen.camp = camp_node
	layer.add_child(screen)
	screen._build()
	screen._fit()
	screen.get_viewport().size_changed.connect(screen._fit)


# 1280×720 の板として作り、窓の大きさ・形に合わせて縮めて真ん中に置く（全画面の切り替えでもずれない）
func _fit() -> void:
	if not is_inside_tree():
		return
	var view:= get_viewport_rect().size
	var by:= minf(view.x / 1280.0, view.y / 720.0)
	size = Vector2(1280, 720)
	scale = Vector2(by, by)
	position = (view - Vector2(1280, 720) * by) / 2.0


func _build() -> void:
	theme = UI.make_theme()
	offers = Run.provisions.duplicate()
	spoils = not offers.is_empty() and offers[0].has("drop")
	mouse_filter = Control.MOUSE_FILTER_STOP
	var back:= ColorRect.new()
	back.color = UI2.DARK
	add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if spoils:
		UI2.full_picture(self, ART + "spoils_tent_bg.png")
	else:
		UI2.full_picture(self, ART + "lord_hall_bg.png")
		UI2.add(self, UI2.picture(ART + "guard.png", TextureRect.STRETCH_SCALE), 60, 90, 210, 452)
		var right_guard:= UI2.picture(ART + "guard_b.png", TextureRect.STRETCH_SCALE)
		right_guard.flip_h = true
		UI2.add(self, right_guard, 1280 - 60 - 210, 90, 210, 452)
		UI2.add(self, UI2.picture(ART + "lord.png", TextureRect.STRETCH_SCALE), 490, 58, 300, 390)
		UI2.full_picture(self, ART + "lord_desk_front.png")
	_top_bar()
	for i in mini(offers.size(), CENTERS.size()):
		_offer(i)
	_dialog()


func _top_bar() -> void:
	var bar:= Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(self, bar, 0, 0, 1280, 52)
	bar.draw.connect(func():
		var colors:= PackedColorArray([Color(UI2.DARK, 0.92), Color(UI2.DARK, 0.92), Color(UI2.DARK, 0.6), Color(UI2.DARK, 0.6)])
		bar.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(1280, 0), Vector2(1280, 52), Vector2(0, 52)]), colors))
	var heading:= L.t("ui2.lord.title")
	var sub:= L.t("ui2.lord.sub")
	if spoils:
		heading = L.t("camp.calamity.final_spoils") if offers[0].get("final", false) else L.t("ui2.lord.spoils_title")
		sub = L.t("ui2.lord.spoils_sub")
	var title:= UI2.label(heading, 22, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true)
	UI2.add(self, title, 32, 6, 400, 40)
	UI2.add(self, UI2.label(sub, 14, UI2.CREAM_DIM), 32 + title.get_minimum_size().x + 28, 10, 500, 32)
	if not spoils:
		UI2.add(self, UI2.label(L.t("ui2.lord.gold", { "n": Run.gold }), 17, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT), 680, 8, 340, 36)
	# デッキを見る（選ぶ前に、今の札を確かめられるように）
	var deck:= UI2.button(L.t("header.deck"), "dark", 17)
	deck.name = "LordDeck"
	deck.icon = Icons.texture("deck")
	deck.expand_icon = false
	deck.add_theme_constant_override("icon_max_width", 26)
	deck.pressed.connect(func(): DeckView.open(self, null))
	UI2.add(self, deck, 1280 - 16 - OptionsMenu.OPEN_SIZE - 150, 14, 150, 52)
	# 右上の歯車（オプション）
	var cog:= OptionsMenu.make_open_button(null)
	cog.name = "OptionsButton"
	cog.pressed.connect(func(): OptionsMenu.open(self, null))
	UI2.add(self, cog, 1280 - 8 - OptionsMenu.OPEN_SIZE, 8, OptionsMenu.OPEN_SIZE, OptionsMenu.OPEN_SIZE)


# ---------------------------------------------------------------- 品と札

func _offer(i: int) -> void:
	var offer: Dictionary = offers[i]
	var cx: float = CENTERS[i]
	var bottom:= 432.0 if spoils else 376.0
	var scale:= 1.2 if spoils else 0.9
	var tex:= _picture(offer)
	var size:= Vector2(240, 170) * scale
	if tex != null and not (tex.resource_path.begins_with(ART)):
		size = Vector2(110, 110)
	# 品の下の布（領主の支度だけ。天幕は敷物が絵に入っている）
	if not spoils:
		var cloth:= Control.new()
		cloth.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI2.add(self, cloth, cx - 150, bottom - 14, 300, 34)
		cloth.draw.connect(func():
			var points:= PackedVector2Array()
			for k in 40:
				var a:= TAU * k / 40.0
				points.append(Vector2(150 + cos(a) * 150, 17 + sin(a) * 17))
			cloth.draw_colored_polygon(points, Color("#f3ecdc"))
			points.append(points[0])
			cloth.draw_polyline(points, Color("#3a2a1e"), 2.0))
	var holder:= Control.new()
	holder.name = "Item%d" % i
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(self, holder, cx - size.x / 2, bottom - size.y, size.x, size.y)
	var glow:= Control.new()
	glow.name = "Glow"
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.visible = false
	UI2.add(holder, glow, -40, -30, size.x + 80, size.y + 60)
	glow.draw.connect(func():
		var c:= Vector2(glow.size.x / 2, glow.size.y / 2)
		for k in 6:
			glow.draw_circle(c, (glow.size.y / 2) * (1.0 - k * 0.14), Color(1.0, 0.88, 0.45, 0.08)))
	var pic:= TextureRect.new()
	pic.texture = tex
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(holder, pic, 0, 0, size.x, size.y)
	items.append(holder)
	UI2.hit_area(self, cx - 150, bottom - size.y, 300, size.y, _press.bind(i))

	var tag_w:= 368.0 if spoils else 340.0
	var tag_h:= 112.0 if spoils else 160.0
	# 戦利品の札は、下の台詞の名札にも「もう一度押して決定」にもかぶらない高さに置く
	var top:= 428.0 if spoils else 404.0
	if not spoils:
		# 机の縁から2本の紐で下げる
		var strings:= Control.new()
		strings.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI2.add(self, strings, cx - tag_w / 2, 388, tag_w, top - 388 + 12)
		strings.draw.connect(func():
			for x in [tag_w * 0.3, tag_w * 0.7]:
				strings.draw_line(Vector2(x, 0), Vector2(x, strings.size.y), Color("#3a2a1e"), 2.0)
				strings.draw_circle(Vector2(x, strings.size.y - 2), 4, Color("#6a4a2a")))
	var tag:= Panel.new()
	tag.name = "Tag%d" % i
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(self, tag, cx - tag_w / 2, top, tag_w, tag_h)
	tags.append(tag)
	_paint_tag(i, false)
	if spoils:
		_spoil_text(tag, offer, tag_w)
	else:
		_lord_text(tag, offer, tag_w)
	_grow_tag.call_deferred(tag)
	# 札そのものを押せるようにする（中の文のアイコンに説明を出すため、上に押す板を重ねない）
	tag.mouse_filter = Control.MOUSE_FILTER_STOP
	tag.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tag.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_press(i))
	var note:= UI2.panel(Color("#e8b84a"), Color("#8a5a1a"), 1, 12)
	note.name = "Again%d" % i
	note.visible = false
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var note_h:= 25.0 if spoils else 28.0
	UI2.add(self, note, cx - 90, top + tag_h + (1.0 if spoils else -14.0), 180, note_h)
	UI2.add(note, UI2.label(L.t("ui2.lord.again"), 13, INK, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 0, 180, note_h)
	notes.append(note)


# 文が札に入りきらないときは、札を上へ伸ばす（下には台詞と「もう一度押して決定」があるので、下へははみ出さない）
func _grow_tag(tag: Panel) -> void:
	await get_tree().process_frame
	if not is_instance_valid(tag):
		return
	for column in tag.get_children():
		if column is VBoxContainer:
			var more: float = column.position.y + column.get_combined_minimum_size().y + 8.0 - tag.size.y
			if more > 0.0:
				tag.position.y -= more
				tag.size.y += more


func _picture(offer: Dictionary) -> Texture2D:
	if offer.has("drop"):
		var id: String = offer["drop"]
		if SPOIL_PICTURES.has(id):
			return load(ART + SPOIL_PICTURES[id] + ".png")
		var icon:= Icons.texture(id)
		return icon if icon != null else load(ART + "item_scroll.png")
	var key: String = offer.get("id", "")
	if LORD_PICTURES.has(key):
		return load(ART + LORD_PICTURES[key] + ".png")
	var supply_picture:= Provisions.picture(key)
	return supply_picture if supply_picture != null else load(ART + "item_scroll.png")


func _paint_tag(i: int, lit: bool) -> void:
	var style:= UI2.box_style(TAG_PAPER, Color("#e8b84a") if lit else Color("#b8a888"), 5 if lit else 2, 4, 8)
	style.shadow_color = Color(0, 0, 0, 0.3)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 3)
	(tags[i] as Panel).add_theme_stylebox_override("panel", style)


func _rich(text: String, size: int, width: float) -> RichTextLabel:
	var label:= RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# アイコンにカーソルを合わせると説明（[hint]）が出るように、マウスは通しつつ受ける
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	label.add_theme_font_size_override("normal_font_size", size)
	label.add_theme_font_size_override("bold_font_size", size)
	label.add_theme_color_override("default_color", INK)
	label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	label.add_theme_constant_override("line_separation", 2)
	label.custom_minimum_size.x = width
	label.text = text
	label.set_meta(UI.SMALL_OK, "酒場まわりの新しい画面（見本の大きさに合わせる）")
	return label


# 説明の行を縦に積む箱（折り返した行の高さに合わせて下へずれる）
func _column(tag: Panel, y: float, width: float) -> VBoxContainer:
	var column:= VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 1)
	UI2.add(tag, column, 12, y, width - 24, 0)
	return column


static func _c(color: Color, text: String) -> String:
	return "[color=#%s]%s[/color]" % [color.to_html(false), text]


func _heading(tag: Panel, text: String, size: int, width: float, y: float) -> void:
	var name_label:= UI2.label(text, size, INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	name_label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	UI2.add(tag, name_label, 0, y, width, size + 12)
	var line:= Control.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(tag, line, 40, y + size + 14, width - 80, 2)
	line.draw.connect(func(): line.draw_line(Vector2(0, 0), Vector2(width - 80, 0), Color(INK_DIM, 0.6), 1.0))


# 札の説明（領主の支度）。provisions.gd の rewards と costs を1行ずつ。色分けする語は色を変える。
# もらえる物は、アイコンで見せられるものはすべてアイコンを添える（金・装備・戦功・最大HP・道具袋の品）
func _lord_text(tag: Panel, offer: Dictionary, width: float) -> void:
	var info: Dictionary = Provisions.PROVISIONS[offer["id"]]
	_heading(tag, L.t(info["name"]), 24, width, 8)
	var lines: Array = []
	for line in Provisions.costs(offer):
		lines.append(_c(RED_INK, line))
	if info.has("gold"):
		lines.append(_img(Icons.texture("gold")) + L.t("ui2.lord.gold_line", { "n": _c(GOLD_INK, "＋%d" % int(info["gold"])) }))
	if offer.has("recruit"):
		var merc: Merc = offer["recruit"]
		lines.append(L.t("ui2.lord.recruit", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name, "tier": merc.tier }))
		lines.append(_c(GREEN_INK, L.t("ui2.lord.joins")))
		if not merc.traits.is_empty():
			lines.append(_c(GRAY_INK, L.t("ui2.lord.traits", { "traits": Traits.names(merc.traits) })))
	if offer.has("item"):
		lines.append(_hint(Equipment.describe(offer["item"]), _img(Equipment.icon(offer["item"]), 26) + L.t("ui2.lord.item", { "name": _c(BLUE_INK, Equipment.item_name(offer["item"])) })))
		lines.append(_gear_line(String(offer["item"])))
	if offer.has("target"):
		lines.append(_img(Icons.texture("merit")) + L.t("provision.merit", { "name": MercTypes.shown_name(offer["target"].display_name), "job": offer["target"].job_name, "n": info["merit"] }))
	if info.has("max_hp"):
		lines.append(_img(Icons.texture("hp")) + L.t("provision.max_hp", { "n": info["max_hp"] }))
	if info.has("pouch"):
		var counts:= {}
		for id in info["pouch"]:
			counts[id] = int(counts.get(id, 0)) + 1
		var parts: Array = []
		for id in counts:
			parts.append(_hint(Pouch.item_name(String(id)) + "\n" + Pouch.text(String(id)), _img(Icons.texture(String(Pouch.ITEMS.get(String(id), {}).get("icon", id))), 24) + Pouch.item_name(String(id)) + (L.t("provision.pouch_times", { "n": counts[id] }) if int(counts[id]) > 1 else "")))
		lines.append(L.t("ui2.lord.pouch_line", { "list": "　".join(PackedStringArray(parts)) }))
	# ほかの行（口利きなど）はそのまま出す
	var done_keys:= [L.t("provision.gold", { "n": info.get("gold", 0) })]
	for line in Provisions.rewards(offer):
		if line in done_keys:
			continue
		if offer.has("recruit") and line.begins_with(MercTypes.shown_name(offer["recruit"].display_name)):
			continue
		if offer.has("item") and line.contains(Equipment.item_name(offer["item"])):
			continue
		if offer.has("target") and line == L.t("provision.merit", { "name": MercTypes.shown_name(offer["target"].display_name), "job": offer["target"].job_name, "n": info["merit"] }):
			continue
		if info.has("max_hp") and line == L.t("provision.max_hp", { "n": info["max_hp"] }):
			continue
		if info.has("pouch") and line == L.t("provision.pouch", { "list": L.t("item.sep.list").join(PackedStringArray(Provisions._pouch_counts(info["pouch"]))) }):
			continue
		lines.append(line)
	var column:= _column(tag, 54, width)
	for k in mini(lines.size(), 3):
		column.add_child(_rich(lines[k], 16 if k == 0 else 14, width - 24))


# 文の中に入れる小さなアイコン
# カーソルを合わせると出る説明を付ける
static func _hint(tip: String, body: String) -> String:
	return "[hint=\"%s\"]%s[/hint]" % [UI.strip_bad(tip).replace("[", "［").replace("]", "］").replace("\"", "”"), body]


static func _img(texture: Texture2D, size: int = 22) -> String:
	if texture == null or texture.resource_path == "":
		return ""
	return "[img=%dx%d]%s[/img] " % [size, size, texture.resource_path]


# 札の説明（頭目の備品）
func _spoil_text(tag: Panel, offer: Dictionary, width: float) -> void:
	var id: String = offer["drop"]
	var info: Dictionary = Supplies.SUPPLIES[id]
	var name_text:= L.t(info["name"])
	# 名前と格の札を横に並べて、まん中にそろえる
	var head:= HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 10)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(tag, head, 0, 2, width, 34)
	var name_label:= UI2.label(name_text, 22, INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	name_label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	head.add_child(name_label)
	var grade:= Supplies.grade_label(id).split("・")[0].split(" · ")[0].split("·")[0]
	var grade_box:= PanelContainer.new()
	grade_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grade_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var grade_style:= UI2.box_style(Supplies.grade_color(id).darkened(0.3), Color.TRANSPARENT, 0, 9, 0)
	grade_style.content_margin_left = 9
	grade_style.content_margin_right = 9
	grade_box.add_theme_stylebox_override("panel", grade_style)
	head.add_child(grade_box)
	var grade_label:= UI2.label(grade, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	grade_box.add_child(grade_label)
	var line:= Control.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI2.add(tag, line, 40, 38, width - 80, 2)
	line.draw.connect(func(): line.draw_line(Vector2(0, 0), Vector2(width - 80, 0), Color(INK_DIM, 0.6), 1.0))
	var text: String = Supplies.text_of(id)
	if id == Supplies.WRIT:
		text = Supplies.fix_cap(L.t("camp.provisions.writ_line")) + ("\n" + Supplies.writ_offer_line() if Supplies.writ_offer_line() != "" else "")
	var column:= _column(tag, 42, width)
	var rows:= text.split("\n")
	for k in mini(rows.size(), 2):
		column.add_child(_rich(_color_words(rows[k]), 15 if k == 0 else 14, width - 24))


# 金額・エナジーは濃い金、カードを引くなどは青
static func _color_words(text: String) -> String:
	var out:= text
	var gold:= RegEx.create_from_string("(金\\s*[＋+−-]?\\s*[0-9,]+|[＋+−-]?[0-9,]+\\s*金|エナジー\\s*[＋+]?\\s*[0-9]*|[0-9]+\\s*gold|energy\\s*\\+?[0-9]*)")
	out = gold.sub(out, "[color=#%s]$1[/color]" % GOLD_INK.to_html(false), true)
	var blue:= RegEx.create_from_string("(カードを\\s*[0-9]+\\s*枚[^、。]*引く|[0-9]+\\s*枚多く引く|draw [0-9]+ (more )?cards?)")
	out = blue.sub(out, "[color=#%s]$1[/color]" % BLUE_INK.to_html(false), true)
	return out


# ---------------------------------------------------------------- 台詞

func _dialog() -> void:
	if spoils:
		var talker:= _top_merc()
		var speaker:= L.t("ui2.lord.merc_tag", { "name": MercTypes.shown_name(talker.display_name), "job": talker.job_name }) if talker != null else L.t("ui2.lord.band")
		UI2.dialog(self, 32, 584, 1216, 122, speaker, L.t("ui2.lord.spoils_line"), 23)
	else:
		UI2.dialog(self, 32, 580, 1216, 126, L.t("ui2.lord.speaker"), L.t("ui2.lord.line"), 23, Color("#2f5a3a"), Color("#f0d890"))


static func _top_merc() -> Merc:
	var best: Merc = null
	for merc in Battle.party:
		if merc.is_dead():
			continue
		if best == null or merc.tier > best.tier:
			best = merc
	return best


# ---------------------------------------------------------------- 操作

func _press(i: int) -> void:
	if i == chosen:
		_decide(i)
		return
	chosen = i
	Sfx.play("tab")
	for k in items.size():
		var lit:= k == i
		var holder: Control = items[k]
		var base_y: float = holder.get_meta("base_y", holder.position.y)
		holder.set_meta("base_y", base_y)
		holder.position.y = base_y - (12.0 if lit else 0.0)
		holder.get_node("Glow").visible = lit
		_paint_tag(k, lit)
		(notes[k] as Control).visible = lit


func _decide(i: int) -> void:
	var layer:= get_parent()
	if camp != null and camp.has_method("choose_provision"):
		camp.choose_provision(i)
	if layer != null:
		layer.queue_free()


# 支度の装備は短く：鎧なら「中鎧・(装甲の絵)装甲28」だけ。ほかは、持てる系統と疲労の話を省く
static func _gear_line(id: String) -> String:
	var item: Dictionary = Equipment.ITEMS[id]
	if item.has("armor"):
		var head:= L.t("ui2.lord.armor_weight", { "w": Equipment.weight_name(id) }) if Equipment.weight(id) != "" else ""
		return head + _img(Icons.texture("armor")) + L.t("item.fx.armor", { "n": item["armor"] })
	var skip: Array = []
	if Equipment.wield_line(id) != "":
		skip.append(Equipment.wield_block_text(id))
	if Equipment.weight(id) != "":
		skip.append(L.t("item.fx.weight", { "w": Equipment.weight_name(id), "who": Equipment.weight_block_text(id) }))
	if int(item.get("fatigue", 0)) > 0:
		skip.append(UI.bad(L.tn("item.fx.fatigue", item["fatigue"])))
	var kept: Array = []
	for part in Equipment.effects(id):
		if not part in skip:
			kept.append(part)
	return L.t("item.sep.list").join(PackedStringArray(kept))
