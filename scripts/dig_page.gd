extends VBoxContainer







const Ruins:= preload("res://scripts/ruins.gd")
const GOLD:= Color(1.0, 0.85, 0.3)
const SUB:= Color(0.75, 0.8, 0.9)
const DIM:= Color(0.5, 0.52, 0.58)
const LEFT_WIDTH:= 300.0
const FRAG_SIZE:= Vector2(112, 118)

var hover_sound: AudioStreamPlayer
var selected:= ""
var picked_fragment:= ""
var _stock: Label
var _list: VBoxContainer
var _sites_head: Label
var _right: VBoxContainer


static func make_page(hover: AudioStreamPlayer = null) -> Control:
	var page = load("res://scripts/dig_page.gd").new()
	page.hover_sound = hover
	return page


func _ready() -> void:
	name = "DigPage"
	add_theme_constant_override("separation", 8)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	selected = Ruins.party()
	if selected == "":
		for id in Ruins.site_ids():
			if Ruins.site_open(id) and Ruins.dug(id) < Ruins.count(id):
				selected = id
				break
	if selected == "":
		selected = Ruins.site_ids()[0]

	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	add_child(top)
	var heading:= UI.make_label(Renown.heading(), 18)
	heading.name = "DigHeading"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	heading.add_theme_color_override("font_color", Renown.color().lightened(0.25))
	top.add_child(heading)
	_stock = UI.make_label("", 20)
	_stock.name = "DigStock"
	_stock.add_theme_color_override("font_color", GOLD)
	top.add_child(_stock)
	var note:= UI.make_label(L.t("ruins.stock_note"), 13)
	note.name = "DigStockNote"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	note.add_theme_color_override("font_color", DIM)
	top.add_child(note)

	var body:= HBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(body)
	var left:= VBoxContainer.new()
	left.custom_minimum_size.x = LEFT_WIDTH
	left.add_theme_constant_override("separation", 6)
	body.add_child(left)
	_sites_head = UI.make_label("", 16)
	_sites_head.name = "DigSitesHead"
	_sites_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_sites_head.add_theme_color_override("font_color", SUB)
	left.add_child(_sites_head)
	var list_scroll:= ScrollContainer.new()
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(list_scroll)
	_list = VBoxContainer.new()
	_list.name = "DigSites"
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	list_scroll.add_child(_list)
	var right_scroll:= ScrollContainer.new()
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(right_scroll)
	_right = VBoxContainer.new()
	_right.name = "DigSite"
	_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right.add_theme_constant_override("separation", 6)
	right_scroll.add_child(_right)
	refresh()



func refresh() -> void:
	_stock.text = L.t("ruins.stock", { "stock": Ruins.stock() })
	_sites_head.text = L.t("ruins.sites_head", { "n": Ruins.total_dug(), "all": Ruins.total() })
	for child in _list.get_children():
		child.queue_free()
	for id in Ruins.site_ids():
		_list.add_child(_site_button(id))
	for child in _right.get_children():
		child.queue_free()
	_build_site(selected)


func _site_button(id: String) -> Button:
	var open:= Ruins.site_open(id)
	var button:= Button.new()
	button.name = "Site_" + id
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", UI.fs(15))
	button.custom_minimum_size = Vector2(0, 50 if not open else 38)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.toggle_mode = true
	button.button_pressed = id == selected
	var args:= { "site": Ruins.site_name(id), "n": Ruins.dug(id), "all": Ruins.count(id), "need": Ruins.need_text(id) }
	if not open:
		button.text = L.t("ruins.site_line_locked", args)
		button.icon = load(Ruins.LOCK_ICON) if ResourceLoader.exists(Ruins.LOCK_ICON) else null
		button.add_theme_color_override("font_color", DIM)
	elif Ruins.party() == id:
		button.text = L.t("ruins.site_line_party", args)
		button.add_theme_color_override("font_color", GOLD)
	else:
		button.text = L.t("ruins.site_line", args)
		if Ruins.dug(id) >= Ruins.count(id):
			button.add_theme_color_override("font_color", Color(0.7, 0.9, 0.7))
	if hover_sound != null:
		button.mouse_entered.connect(hover_sound.play)
	button.pressed.connect(func():
		selected = id
		picked_fragment = ""
		refresh())
	return button



func _build_site(id: String) -> void:
	var open:= Ruins.site_open(id)
	var n:= Ruins.chapter(id)
	var title:= UI.make_label(L.t("ruins.chapter_head", { "n": n, "site": Ruins.site_name(id), "title": Ruins.chapter_title(id) }) if open and Ruins.dug(id) > 0
		else L.t("ruins.chapter_head_locked", { "n": n, "site": Ruins.site_name(id) }), 20)
	title.name = "DigTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_color_override("font_color", Ruins.paper(id))
	_right.add_child(title)
	if not open:
		var locked:= _text(L.t("ruins.locked_note", { "need": Ruins.need_text(id) }), 15, DIM)
		locked.name = "DigLocked"
		_right.add_child(locked)
		return
	if Ruins.dug(id) > 0:
		_right.add_child(_text(L.t("ruins.teller", { "who": Ruins.teller(id) }), 14, SUB))

	var layers:= VBoxContainer.new()
	layers.name = "DigLayers"
	layers.add_theme_constant_override("separation", 3)
	_right.add_child(layers)
	var done:= Ruins.dug(id)
	var digging:= Ruins.party() == id
	for layer in range(1, Ruins.count(id) + 1):
		layers.add_child(_layer_row(id, layer, done, digging))
	if done >= Ruins.count(id):
		_right.add_child(_text(L.t("ruins.layer.all_done"), 14, Color(0.7, 0.9, 0.7)))

	_right.add_child(_text(L.t("ruins.frags_head"), 15, SUB))
	var frags:= HFlowContainer.new()
	frags.name = "DigFragments"
	frags.add_theme_constant_override("h_separation", 8)
	frags.add_theme_constant_override("v_separation", 8)
	_right.add_child(frags)
	for layer in range(1, Ruins.count(id) + 1):
		frags.add_child(_fragment_button(Ruins.fragment_id(id, layer)))
	var read:= _text("", 16, Color(0.95, 0.93, 0.86))
	read.name = "DigRead"
	if picked_fragment != "" and Ruins.fragment_found(picked_fragment):
		read.text = "%s\n%s" % [Ruins.fragment_name(picked_fragment), Ruins.fragment_text(picked_fragment)]
	elif done > 0:
		read.text = L.t("ruins.frag_pick")
		read.add_theme_color_override("font_color", DIM)
	_right.add_child(read)



func _layer_row(id: String, layer: int, done: int, digging: bool) -> PanelContainer:
	var row:= PanelContainer.new()
	row.name = "Layer_%d" % layer
	var style:= StyleBoxFlat.new()
	var depth:= float(layer - 1) / 4.0
	style.bg_color = Color(0.36, 0.27, 0.18).lerp(Color(0.12, 0.09, 0.07), depth)
	style.bg_color.a = 0.9
	style.set_corner_radius_all(4)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	row.add_theme_stylebox_override("panel", style)
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	row.add_child(line)
	var number:= UI.make_label(L.t("ruins.layer", { "n": layer }), 15)
	number.custom_minimum_size.x = 56
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	number.add_theme_color_override("font_color", SUB)
	line.add_child(number)
	var status:= UI.make_label("", 15)
	status.name = "Status"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(status)
	if layer <= done:
		status.text = L.t("ruins.layer.done", { "name": Ruins.fragment_name(Ruins.fragment_id(id, layer)) })
		status.add_theme_color_override("font_color", Color(0.9, 0.86, 0.72))
	elif layer == done + 1 and digging:
		status.text = L.t("ruins.layer.digging")
		status.add_theme_color_override("font_color", GOLD)
	elif layer == done + 1:
		var why:= Ruins.send_block(id)
		var send:= Button.new()
		send.name = "SendParty"
		send.text = L.t("ruins.layer.send", { "cost": Ruins.next_cost(id) })
		send.add_theme_font_size_override("font_size", UI.fs(15))
		send.disabled = why != ""
		if hover_sound != null:
			send.mouse_entered.connect(hover_sound.play)
		send.pressed.connect(func():
			if Ruins.send(id):
				Sfx.play("click")
				refresh())
		line.add_child(send)
		line.move_child(send, 1)
		if why == "busy":
			status.text = L.t("ruins.layer.busy", { "site": Ruins.site_name(Ruins.party()) })
		elif why == "short":
			status.text = L.t("ruins.layer.short", { "cost": Ruins.next_cost(id) })
		status.add_theme_color_override("font_color", DIM)
	else:
		status.text = L.t("ruins.layer.deep")
		status.add_theme_color_override("font_color", DIM)
	return row


func _fragment_button(fragment: String) -> Button:
	var found:= Ruins.fragment_found(fragment)
	var button:= Button.new()
	button.name = "Frag_" + fragment
	button.custom_minimum_size = FRAG_SIZE
	button.toggle_mode = true
	button.button_pressed = fragment == picked_fragment
	button.disabled = not found
	var box:= VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 4
	box.offset_right = -4
	box.offset_top = 4
	box.offset_bottom = -4
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(box)
	if found:
		var art:= TextureRect.new()
		art.texture = Ruins.fragment_art(fragment)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(0, 72)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(art)
		var label:= UI.make_label(Ruins.fragment_name(fragment), 13)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(label)
		if hover_sound != null:
			button.mouse_entered.connect(hover_sound.play)
		button.pressed.connect(func():
			picked_fragment = fragment
			refresh())
	else:
		var mark:= UI.make_label(L.t("ruins.frag_unknown"), 40)
		mark.size_flags_vertical = Control.SIZE_EXPAND_FILL
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mark.add_theme_color_override("font_color", DIM)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(mark)
	return button


func _text(text: String, font_size: int, color: Color) -> Label:
	var label:= UI.make_label(text, font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_color_override("font_color", color)
	return label





static func make_story() -> Control:
	var scroll:= ScrollContainer.new()
	scroll.name = "OldStory"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var box:= VBoxContainer.new()
	box.name = "OldStoryText"
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)
	var whole:= Ruins.all_dug()
	var head:= UI.make_label(L.t("ruins.story.head", { "n": Ruins.total_dug(), "all": Ruins.total() }), 20)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_theme_color_override("font_color", GOLD)
	box.add_child(head)
	var note:= UI.make_label(L.t("ruins.story.whole") if whole else L.t("ruins.story.note"), 14)
	note.name = "OldStoryNote"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", SUB)
	box.add_child(note)
	for id in Ruins.site_ids():
		var n:= Ruins.chapter(id)
		var chapter_head:= UI.make_title(L.t("ruins.chapter_head", { "n": n, "site": Ruins.site_name(id), "title": Ruins.chapter_title(id) }) if Ruins.dug(id) > 0
			else L.t("ruins.story.chapter_unknown", { "n": n }), 20)
		chapter_head.name = "StoryChapter_%d" % n
		chapter_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		chapter_head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		chapter_head.add_theme_color_override("font_color", Ruins.paper(id) if Ruins.dug(id) > 0 else DIM)
		box.add_child(chapter_head)
		if Ruins.dug(id) == 0:
			continue
		var teller:= UI.make_label(L.t("ruins.teller", { "who": Ruins.teller(id) }), 14)
		teller.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		teller.add_theme_color_override("font_color", SUB)
		box.add_child(teller)
		for layer in range(1, Ruins.count(id) + 1):
			var fragment:= Ruins.fragment_id(id, layer)
			var row:= HBoxContainer.new()
			row.name = "StoryFrag_" + fragment
			row.add_theme_constant_override("separation", 12)
			box.add_child(row)
			if not Ruins.fragment_found(fragment):
				var missing:= UI.make_label(L.t("ruins.story.missing"), 15)
				missing.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				missing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				missing.add_theme_color_override("font_color", DIM)
				row.add_child(missing)
				continue
			var art:= TextureRect.new()
			art.texture = Ruins.fragment_art(fragment)
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			art.custom_minimum_size = Vector2(80, 60)
			row.add_child(art)
			var words:= VBoxContainer.new()
			words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			words.add_theme_constant_override("separation", 0)
			row.add_child(words)
			var name_label:= UI.make_label(Ruins.fragment_name(fragment), 14)
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			name_label.add_theme_color_override("font_color", GOLD)
			words.add_child(name_label)
			var text:= UI.make_label(Ruins.fragment_text(fragment), 16)
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			text.add_theme_color_override("font_color", Color(0.95, 0.93, 0.86))
			words.add_child(text)
	return scroll
