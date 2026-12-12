extends Control




const Ruins:= preload("res://scripts/ruins.gd")

signal closed

const SHOW_AT:= 0.5
const END_AT:= 1.4
const PANEL_WIDTH:= 600.0
const ART_SIZE:= Vector2(264, 198)

static var enabled:= true

var fragment:= ""
var t:= 0.0
var finished:= false
var _bell_done:= false
var _box: VBoxContainer
var _hint: Label


func setup(fragment_id: String) -> void:
	fragment = fragment_id


func _ready() -> void:
	name = "DigFind"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	z_index = 42
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.mark_modal(self)
	_box = VBoxContainer.new()
	_box.name = "DigFindBox"
	_box.add_theme_constant_override("separation", 8)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	var head:= UI.make_label(L.t("ruins.find.head"), 16)
	head.add_theme_color_override("font_color", Color(0.78, 0.8, 0.88))
	_box.add_child(head)
	var art:= TextureRect.new()
	art.name = "DigFindArt"
	art.texture = Ruins.fragment_art(fragment)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = ART_SIZE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(art)
	var title:= UI.make_title(Ruins.fragment_name(fragment), 28)
	title.name = "DigFindName"
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_box.add_child(title)
	var words:= UI.make_label(Ruins.fragment_text(fragment), 18)
	words.name = "DigFindText"
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_theme_color_override("font_color", Color(0.95, 0.93, 0.86))
	words.add_theme_font_override("font", UI.italic_font())
	_box.add_child(words)
	var count:= UI.make_label(Ruins.count_line(fragment), 15)
	count.name = "DigFindCount"
	count.add_theme_color_override("font_color", Ruins.paper(Ruins.fragment_site(fragment)))
	_box.add_child(count)
	_hint = UI.make_label(L.t("ruins.find.close"), 13)
	_hint.add_theme_color_override("font_color", Color(0.65, 0.68, 0.78))
	_hint.modulate.a = 0.0
	_box.add_child(_hint)
	_box.modulate.a = 0.0
	_place()


func _place() -> void:
	var width:= minf(size.x - 80.0, PANEL_WIDTH)
	_box.custom_minimum_size.x = width
	_box.size = Vector2(width, 0)
	var height:= _box.get_combined_minimum_size().y
	_box.position = Vector2((size.x - width) / 2.0, maxf((size.y - height) / 2.0, 20.0))


func _process(delta: float) -> void:
	if not finished:
		t += delta
	if not _bell_done and t >= SHOW_AT:
		_bell_done = true
		Sfx.play("bell")
	_box.modulate.a = clampf((t - 0.15) / (SHOW_AT - 0.15), 0.0, 1.0)
	_hint.modulate.a = clampf((t - END_AT + 0.3) / 0.3, 0.0, 1.0)
	if t >= END_AT:
		finished = true
	_place()
	queue_redraw()



func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.035, 0.96))
	if _box == null:
		return
	var rect:= Rect2(_box.position - Vector2(28, 22), _box.size + Vector2(56, 44))
	var a:= _box.modulate.a
	draw_rect(rect, Color(0.07, 0.06, 0.05, 0.9 * a))
	draw_rect(rect, Color(1.0, 0.82, 0.35, 0.9 * a), false, 3.0)
	draw_rect(rect.grow(-7), Color(1.0, 0.82, 0.35, 0.45 * a), false, 1.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		accept_event()
		skip()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and (event as InputEventKey).keycode in [KEY_ESCAPE, KEY_ENTER, KEY_SPACE]:
		get_viewport().set_input_as_handled()
		skip()



func skip() -> void:
	if not finished:
		_bell_done = true
		t = END_AT
		_process(0.0)
		return
	Sfx.play("close")
	closed.emit()
	queue_free()
