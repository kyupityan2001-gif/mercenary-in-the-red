extends Control







signal finished


const SHOW_FOR:= 5.0

const WENT_FOR:= 2.5

const CARD_SIZE:= Vector2(760, 300)
const PORTRAIT:= 180.0
const GOLD_COLOR:= Color(1.0, 0.85, 0.35)
const SUB_COLOR:= Color(0.82, 0.8, 0.74)
const BUBBLE_COLOR:= Color(0.96, 0.91, 0.8)
const BUBBLE_TEXT:= Color(0.16, 0.12, 0.08)

static var enabled:= true


var entries: Array = []

var index:= 0
var t:= 0.0
var on_done:= Callable()
var _done:= false
var card: PanelContainer
var portrait: TextureRect
var name_label: Label
var job_label: Label
var path_label: Label
var line_label: Label
var count_label: Label
var went_label: Label
var skip_button: Button



static func then(host: Node, action: Callable) -> void:
	var list:= Records.take_farewells()
	if list.is_empty() or not enabled or host == null or not host.is_inside_tree():
		action.call()
		return
	var scene: Node = host.get_tree().current_scene if host.get_tree().current_scene != null else host
	var layer:= CanvasLayer.new()
	layer.name = "FarewellLayer"
	layer.layer = 60
	scene.add_child(layer)
	var view = load("res://scripts/farewell_view.gd").new()
	view.setup(list, action)
	layer.add_child(view)


func setup(list: Array, done: Callable = Callable()) -> void:
	entries = list
	on_done = done


func _ready() -> void:
	name = "FarewellView"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.mark_modal(self)
	_build()
	_show(0)
	Sfx.play("open")


func _build() -> void:
	theme = UI.make_theme()
	var back:= ColorRect.new()
	back.color = Color(0.06, 0.045, 0.035, 1.0)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)

	var glow:= TextureRect.new()
	glow.texture = load("res://images/base/hearth_fire.png")
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	glow.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	glow.offset_left = -90
	glow.offset_right = 90
	glow.offset_top = -170
	glow.offset_bottom = -10
	glow.modulate = Color(1, 1, 1, 0.35)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var box:= VBoxContainer.new()
	box.name = "FarewellBox"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(box)
	var title:= UI.make_title(L.t("r495.bye.title"), 28)
	title.name = "FarewellTitle"
	title.add_theme_color_override("font_color", Color(1.0, 0.78, 0.45))
	box.add_child(title)
	count_label = UI.make_label("", 15)
	count_label.name = "FarewellCount"
	count_label.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(count_label)
	# 押せば次へ進むことを、小さく書いておく
	var click_hint:= UI.make_label(L.t("narration.click"), 13)
	click_hint.name = "FarewellClickHint"
	click_hint.add_theme_color_override("font_color", SUB_COLOR)
	click_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(click_hint)

	card = PanelContainer.new()
	card.name = "FarewellCard"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.11, 0.09, 0.96)
	style.border_color = Color(0.75, 0.55, 0.32)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(18)
	card.add_theme_stylebox_override("panel", style)
	card.custom_minimum_size = CARD_SIZE
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(card)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	portrait = TextureRect.new()
	portrait.name = "FarewellPortrait"
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(PORTRAIT, PORTRAIT)
	portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)
	var words:= VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 4)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(words)
	var text_width:= CARD_SIZE.x - PORTRAIT - 20 - 36
	name_label = UI.make_label("", 24)
	name_label.name = "FarewellName"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.custom_minimum_size.x = text_width
	name_label.add_theme_color_override("font_color", GOLD_COLOR)
	words.add_child(name_label)
	job_label = UI.make_label("", 16)
	job_label.name = "FarewellJob"
	job_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(job_label)
	path_label = UI.make_label("", 15)
	path_label.name = "FarewellPath"
	path_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	path_label.add_theme_color_override("font_color", SUB_COLOR)
	words.add_child(path_label)

	var bubble:= PanelContainer.new()
	bubble.name = "FarewellBubble"
	var bubble_style:= StyleBoxFlat.new()
	bubble_style.bg_color = BUBBLE_COLOR
	bubble_style.border_color = Color(0.45, 0.33, 0.2)
	bubble_style.set_border_width_all(2)
	bubble_style.set_corner_radius_all(14)
	bubble_style.set_content_margin_all(12)
	bubble.add_theme_stylebox_override("panel", bubble_style)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(bubble)
	line_label = UI.make_label("", 19)
	line_label.name = "FarewellLine"
	line_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.custom_minimum_size.x = text_width - 28
	line_label.max_lines_visible = 4
	line_label.add_theme_color_override("font_color", BUBBLE_TEXT)
	bubble.add_child(line_label)

	went_label = UI.make_title("", 26)
	went_label.name = "FarewellWent"
	went_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.45))
	went_label.custom_minimum_size = Vector2(CARD_SIZE.x, 0)
	went_label.visible = false
	box.add_child(went_label)
	var hover_sound:= UI.make_hover_sound()
	add_child(hover_sound)
	skip_button = UI.make_button(L.t("r495.bye.skip"), hover_sound)
	skip_button.name = "FarewellSkip"
	skip_button.custom_minimum_size = Vector2(240, UI.PRESS_MIN)
	skip_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	skip_button.pressed.connect(finish)
	box.add_child(skip_button)



func _show(i: int) -> void:
	index = i
	t = 0.0
	if index >= entries.size():
		card.visible = false
		count_label.visible = false
		skip_button.visible = false
		went_label.text = L.t("r495.bye.went", { "n": entries.size() })
		went_label.visible = true
		return
	var entry: Dictionary = entries[index]
	var pack: Dictionary = entry.get("pack", {})
	var merc:= SaveGame.unpack_merc(pack)
	portrait.texture = merc.image
	portrait.modulate = merc.portrait_tint()
	name_label.text = Hearth.called(entry)
	job_label.text = L.t("r495.card.job", { "stars": "★".repeat(Hearth.tier_of(entry)), "job": merc.job_name })
	path_label.text = L.t("r495.card.path", { "path": Paths.path_name(merc.path) }) if merc.path != "" else ""
	path_label.visible = merc.path != ""
	var line:= String(entry.get("farewell", ""))
	line_label.text = line if line != "" else Hearth.farewell_line(entry, true)
	count_label.text = L.t("r495.page", { "n": index + 1, "all": entries.size() })
	card.modulate.a = 0.0
	create_tween().tween_property(card, "modulate:a", 1.0, 0.3)



func advance() -> void:
	if _done:
		return
	if index >= entries.size():
		finish()
		return
	Sfx.play("choice")
	_show(index + 1)


func _process(delta: float) -> void:
	t += delta
	if t >= (WENT_FOR if index >= entries.size() else SHOW_FOR):
		advance()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		advance()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		advance()



func finish() -> void:
	if _done:
		return
	_done = true
	set_process(false)
	finished.emit()
	var action:= on_done
	var layer:= get_parent() if get_parent() is CanvasLayer else self
	layer.queue_free()
	if action.is_valid():
		action.call()
