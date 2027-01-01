extends Control






signal closed


const AREA:= Vector2(1280, 720)

const SEATS:= [Vector2(50, 150), Vector2(222, 112), Vector2(420, 112), Vector2(594, 150),
	Vector2(50, 474), Vector2(222, 500), Vector2(420, 500), Vector2(594, 474)]
const SEAT_SIZE:= Vector2(164, 170)
const PORTRAIT:= 88.0

const FIRE_RECT:= Rect2(280, 286, 240, 200)

const CARD_RECT:= Rect2(784, 92, 480, 616)
const SUB_COLOR:= Color(0.82, 0.8, 0.74)
const GOLD_COLOR:= Color(1.0, 0.85, 0.35)
const WARM_COLOR:= Color(1.0, 0.72, 0.4)
const BUBBLE_COLOR:= Color(0.96, 0.91, 0.8)
const BUBBLE_TEXT:= Color(0.16, 0.12, 0.08)

var hover_sound: AudioStreamPlayer

var sort:= "new"
var page:= 0

var selected:= ""

var talk_at:= {}

var entries: Array = []
var area: Control
var seat_box: Control
var sub_label: Label
var page_label: Label
var prev_button: Button
var next_button: Button
var sort_buttons:= {}
var card_panel: PanelContainer
var card_box: VBoxContainer
var bubble_panel: PanelContainer
var bubble: Label

var talk_button: Button
var drink_button: Button
var duo_buttons: Array = []


func _ready() -> void:
	name = "HearthView"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if hover_sound == null:
		hover_sound = UI.make_hover_sound()
		add_child(hover_sound)
	_build()
	refresh()


func _build() -> void:
	theme = UI.make_theme()
	var back:= ColorRect.new()
	back.color = Color(0.07, 0.055, 0.045)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	area = Control.new()
	area.name = "HearthArea"
	area.custom_minimum_size = AREA
	area.size = AREA
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(area)

	var fire:= TextureRect.new()
	fire.name = "Fire"
	fire.texture = load("res://images/base/hearth_fire.png")
	fire.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fire.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fire.position = FIRE_RECT.position
	fire.size = FIRE_RECT.size
	fire.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(fire)
	seat_box = Control.new()
	seat_box.name = "Seats"
	seat_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(seat_box)

	var title:= UI.make_title(L.t("r495.hearth.name"), 28)
	title.name = "HearthTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.position = Vector2(20, 8)
	area.add_child(title)
	sub_label = UI.make_label("", 14)
	sub_label.name = "HearthSub"
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sub_label.position = Vector2(22, 58)
	sub_label.size = Vector2(740, 0)
	sub_label.add_theme_color_override("font_color", SUB_COLOR)
	area.add_child(sub_label)
	var sorts:= HBoxContainer.new()
	sorts.name = "HearthSorts"
	sorts.add_theme_constant_override("separation", 6)
	# 題の長さに合わせて、そのすぐ右に置く（英語は題が長い）
	title.reset_size()
	sorts.position = Vector2(maxf(244.0, 20.0 + title.get_combined_minimum_size().x + 16.0), 6)
	area.add_child(sorts)
	for how in Hearth.SORTS:
		var button:= UI.make_button(L.t("r495.sort." + how), hover_sound)
		button.name = "Sort_" + how
		button.custom_minimum_size = Vector2(0, UI.PRESS_MIN - 8)
		button.add_theme_font_size_override("font_size", UI.fs(14))
		button.pressed.connect(set_sort.bind(how))
		sorts.add_child(button)
		sort_buttons[how] = button
	var pager:= HBoxContainer.new()
	pager.name = "HearthPager"
	pager.add_theme_constant_override("separation", 4)
	pager.position = Vector2(784, 6)
	area.add_child(pager)
	prev_button = UI.make_button("◀", hover_sound)
	prev_button.name = "PagePrev"
	prev_button.custom_minimum_size = Vector2(UI.PRESS_MIN, UI.PRESS_MIN - 8)
	prev_button.pressed.connect(turn.bind(-1))
	pager.add_child(prev_button)
	page_label = UI.make_label("", 15)
	page_label.name = "PageLabel"
	page_label.custom_minimum_size.x = 80
	pager.add_child(page_label)
	next_button = UI.make_button("▶", hover_sound)
	next_button.name = "PageNext"
	next_button.custom_minimum_size = Vector2(UI.PRESS_MIN, UI.PRESS_MIN - 8)
	next_button.pressed.connect(turn.bind(1))
	pager.add_child(next_button)
	var leave:= UI.make_button(L.t("r495.back"), hover_sound)
	leave.name = "HearthBack"
	leave.custom_minimum_size = Vector2(178, UI.PRESS_MIN - 8)
	leave.add_theme_font_size_override("font_size", UI.fs(18))
	# めくるボタン（784〜1000）と歯車（1192〜）のあいだに入れる
	leave.position = Vector2(1006, 6)
	leave.pressed.connect(func(): closed.emit())
	UI.fit_button(leave, 18, 12)
	area.add_child(leave)

	card_panel = PanelContainer.new()
	card_panel.name = "HearthCard"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.11, 0.09, 0.96)
	style.border_color = Color(0.75, 0.55, 0.32)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(14)
	card_panel.add_theme_stylebox_override("panel", style)
	card_panel.position = CARD_RECT.position
	card_panel.size = CARD_RECT.size
	card_panel.custom_minimum_size = CARD_RECT.size
	area.add_child(card_panel)
	card_box = VBoxContainer.new()
	card_box.name = "CardBox"
	card_box.add_theme_constant_override("separation", 6)
	card_panel.add_child(card_box)



func refresh() -> void:
	entries = Hearth.sorted(Records.hearth_entries(), sort)
	var pages:= maxi(1, ceili(entries.size() / float(SEATS.size())))
	page = clampi(page, 0, pages - 1)
	var away:= Records.guard_away_count()
	if entries.is_empty():
		sub_label.text = L.t("r495.hearth.none")
	elif away > 0:
		sub_label.text = L.t("r495.hearth.sub_away", { "n": entries.size(), "away": away })
	else:
		sub_label.text = L.t("r495.hearth.sub", { "n": entries.size() })
	page_label.text = L.t("r495.page", { "n": page + 1, "all": pages })
	prev_button.disabled = page <= 0
	next_button.disabled = page >= pages - 1
	for how in sort_buttons:
		var on: bool = how == sort
		for state in ["font_color", "font_hover_color", "font_focus_color"]:
			if on:
				sort_buttons[how].add_theme_color_override(state, GOLD_COLOR)
			else:
				sort_buttons[how].remove_theme_color_override(state)
	if selected == "" or not entries.any(func(entry): return String(entry.get("gid", "")) == selected):
		var shown:= page_entries()
		selected = String(shown[0].get("gid", "")) if not shown.is_empty() else ""
	_fill_seats()
	_fill_card()



func page_entries() -> Array:
	return entries.slice(page * SEATS.size(), (page + 1) * SEATS.size())


func set_sort(how: String) -> void:
	if how == sort:
		return
	sort = how
	page = 0
	selected = ""
	refresh()


func turn(step: int) -> void:
	page += step
	selected = ""
	refresh()


func select(gid: String) -> void:
	selected = gid
	_fill_seats()
	_fill_card()


func entry_of(gid: String) -> Dictionary:
	for entry in entries:
		if String(entry.get("gid", "")) == gid:
			return entry
	return {}


func _fill_seats() -> void:
	for child in seat_box.get_children():
		seat_box.remove_child(child)
		child.queue_free()

	var name_counts:= {}
	for entry in entries:
		var plain:= Hearth.plain_name(entry)
		name_counts[plain] = int(name_counts.get(plain, 0)) + 1
	var shown:= page_entries()
	for i in shown.size():
		var entry: Dictionary = shown[i]
		seat_box.add_child(_make_seat(entry, SEATS[i], int(name_counts.get(Hearth.plain_name(entry), 0)) > 1))


func _make_seat(entry: Dictionary, at: Vector2, twin_name: bool) -> Control:
	var gid:= String(entry.get("gid", ""))
	var button:= Button.new()
	button.name = "Seat_" + gid
	button.position = at
	button.size = SEAT_SIZE
	button.custom_minimum_size = SEAT_SIZE
	button.focus_mode = Control.FOCUS_NONE
	var empty:= StyleBoxEmpty.new()
	for state in ["pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(state, empty)
	var normal:= StyleBoxFlat.new()
	normal.bg_color = Color(1.0, 0.75, 0.4, 0.16) if gid == selected else Color(0, 0, 0, 0)
	normal.border_color = WARM_COLOR
	normal.set_border_width_all(2 if gid == selected else 0)
	normal.set_corner_radius_all(10)
	button.add_theme_stylebox_override("normal", normal)
	var hover:= normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(1.0, 0.85, 0.55, 0.18)
	button.add_theme_stylebox_override("hover", hover)
	button.mouse_entered.connect(hover_sound.play)
	button.pressed.connect(select.bind(gid))
	var merc:= SaveGame.unpack_merc(entry["pack"])
	var portrait:= TextureRect.new()
	portrait.name = "Portrait"
	portrait.texture = merc.image
	portrait.modulate = merc.portrait_tint()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.position = Vector2((SEAT_SIZE.x - PORTRAIT) / 2.0, 2)
	portrait.size = Vector2(PORTRAIT, PORTRAIT)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(portrait)
	var words:= VBoxContainer.new()
	words.add_theme_constant_override("separation", -2)
	words.position = Vector2(0, PORTRAIT + 2)
	words.size = Vector2(SEAT_SIZE.x, SEAT_SIZE.y - PORTRAIT - 2)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(words)

	var epithet:= String(entry["pack"].get("epithet", ""))
	var seat_text:= Hearth.called(entry)
	if epithet != "" and Epithets.EPITHETS.has(epithet) and epithet != "half_twin":
		seat_text = "%s\n%s" % [Epithets.epithet_name(epithet), Hearth.plain_name(entry)]
	var name_label:= UI.make_label(seat_text, 13)
	name_label.name = "SeatName"
	name_label.custom_minimum_size.x = SEAT_SIZE.x
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.add_theme_constant_override("outline_size", 5)
	name_label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03))
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(name_label)
	if twin_name:
		var mark:= UI.make_label(Hearth.run_mark(entry), 11)
		mark.name = "SeatRun"
		mark.custom_minimum_size.x = SEAT_SIZE.x
		mark.clip_text = true
		mark.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		mark.add_theme_color_override("font_color", SUB_COLOR)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.set_meta(UI.SMALL_OK, "炉端の席の見分けの小さな字")
		words.add_child(mark)
	button.tooltip_text = "%s　%s" % [Hearth.called(entry), "★".repeat(Hearth.tier_of(entry))]
	return button



func _fill_card() -> void:
	for child in card_box.get_children():
		card_box.remove_child(child)
		child.queue_free()
	duo_buttons = []
	talk_button = null
	drink_button = null
	var entry:= entry_of(selected)
	card_panel.visible = not entry.is_empty()
	if entry.is_empty():
		return
	var pack: Dictionary = entry["pack"]
	var merc:= SaveGame.unpack_merc(pack)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	card_box.add_child(head)
	var portrait:= TextureRect.new()
	portrait.texture = merc.image
	portrait.modulate = merc.portrait_tint()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(80, 80)
	head.add_child(portrait)
	var head_words:= VBoxContainer.new()
	head_words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_words.add_theme_constant_override("separation", 0)
	head.add_child(head_words)
	var name_label:= UI.make_label(Hearth.called(entry), 18)
	name_label.name = "CardName"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.custom_minimum_size.x = 300
	name_label.add_theme_color_override("font_color", GOLD_COLOR)
	head_words.add_child(name_label)
	var job:= UI.make_label(L.t("r495.card.job", { "stars": "★".repeat(Hearth.tier_of(entry)), "job": merc.job_name }), 14)
	job.name = "CardJob"
	job.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head_words.add_child(job)
	if merc.path != "":
		var path_label:= UI.make_label(L.t("r495.card.path", { "path": Paths.path_name(merc.path) }), 14)
		path_label.name = "CardPath"
		path_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		path_label.add_theme_color_override("font_color", SUB_COLOR)
		head_words.add_child(path_label)
	var runs_head:= UI.make_label(L.t("r495.card.runs"), 14)
	runs_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	runs_head.add_theme_color_override("font_color", WARM_COLOR)
	card_box.add_child(runs_head)
	var runs:= UI.make_label("\n".join(Hearth.runs_of(entry).map(func(run): return "・" + Hearth.run_line(run))), 14)
	runs.name = "CardRuns"
	runs.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	runs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	runs.custom_minimum_size.x = CARD_RECT.size.x - 40
	runs.max_lines_visible = 3
	card_box.add_child(runs)
	var stats:= UI.make_label(L.t("r495.card.stats", { "kills": Hearth.kills_of(entry), "survived": Hearth.survived_of(entry) }), 14)
	stats.name = "CardStats"
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	stats.add_theme_color_override("font_color", SUB_COLOR)
	card_box.add_child(stats)

	var farewell:= String(entry.get("farewell", ""))
	if farewell != "":
		var farewell_head:= UI.make_label(L.t("r495.card.farewell"), 14)
		farewell_head.name = "CardFarewellHead"
		farewell_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		farewell_head.add_theme_color_override("font_color", WARM_COLOR)
		card_box.add_child(farewell_head)
		var farewell_label:= UI.make_label(L.t("r495.card.farewell_line", { "line": farewell }), 14)
		farewell_label.name = "CardFarewell"
		farewell_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		farewell_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		farewell_label.custom_minimum_size.x = CARD_RECT.size.x - 40
		farewell_label.max_lines_visible = 3
		farewell_label.add_theme_color_override("font_color", BUBBLE_COLOR)
		card_box.add_child(farewell_label)
	var buttons:= HFlowContainer.new()
	buttons.name = "CardButtons"
	buttons.add_theme_constant_override("h_separation", 8)
	buttons.add_theme_constant_override("v_separation", 6)
	card_box.add_child(buttons)
	talk_button = _card_button("TalkButton", L.t("r495.talk"), talk.bind(selected))
	buttons.add_child(talk_button)
	drink_button = _card_button("DrinkButton", L.t("r495.drink_again") if entry.get("treated", false) else L.t("r495.drink"), drink.bind(selected))
	buttons.add_child(drink_button)

	for other in Hearth.comrades(entry, entries).slice(0, 2):
		var duo:= _card_button("DuoButton", L.t("r495.duo", { "name": Hearth.plain_name(other) }), talk_with.bind(selected, String(other.get("gid", ""))))
		buttons.add_child(duo)
		duo_buttons.append(duo)

	bubble_panel = PanelContainer.new()
	bubble_panel.name = "Bubble"
	var bubble_style:= StyleBoxFlat.new()
	bubble_style.bg_color = BUBBLE_COLOR
	bubble_style.border_color = Color(0.45, 0.33, 0.2)
	bubble_style.set_border_width_all(2)
	bubble_style.set_corner_radius_all(14)
	bubble_style.set_content_margin_all(12)
	bubble_panel.add_theme_stylebox_override("panel", bubble_style)
	bubble_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bubble_panel.visible = false
	card_box.add_child(bubble_panel)
	var scroll:= ScrollContainer.new()
	scroll.name = "BubbleScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(CARD_RECT.size.x - 56, 120)
	bubble_panel.add_child(scroll)
	bubble = UI.make_label("", 15)
	bubble.name = "BubbleText"
	bubble.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.custom_minimum_size.x = CARD_RECT.size.x - 70
	bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bubble.add_theme_color_override("font_color", BUBBLE_TEXT)
	scroll.add_child(bubble)


func _card_button(button_name: String, text: String, on_press: Callable) -> Button:
	var button:= UI.make_button(text, hover_sound)
	button.name = button_name
	button.custom_minimum_size = Vector2(130, UI.PRESS_MIN)
	button.add_theme_font_size_override("font_size", UI.fs(15))
	button.pressed.connect(on_press)
	return button


func _say(text: String) -> void:
	if bubble == null:
		return
	bubble.text = text
	bubble_panel.visible = text != ""
	var scroll:= bubble_panel.get_node_or_null("BubbleScroll") as ScrollContainer
	if scroll != null:
		scroll.scroll_vertical = 0



func talk(gid: String) -> void:
	var entry:= entry_of(gid)
	if entry.is_empty():
		return
	var lines:= Hearth.stories(entry)
	if lines.is_empty():
		return
	var at: int = int(talk_at.get(gid, 0)) % lines.size()
	talk_at[gid] = at + 1
	Sfx.play("choice")
	_say(lines[at])



func drink(gid: String) -> void:
	var entry:= entry_of(gid)
	if entry.is_empty():
		return
	Sfx.play("choice")
	_say(Hearth.drink_story(entry))
	if not entry.get("treated", false):
		Records.note_guard_treated(gid)
		if drink_button != null:
			drink_button.text = L.t("r495.drink_again")



func talk_with(gid: String, other_gid: String) -> void:
	var entry:= entry_of(gid)
	var other:= entry_of(other_gid)
	if entry.is_empty() or other.is_empty():
		return
	Sfx.play("choice")
	_say(Hearth.duo_lines(entry, other))
