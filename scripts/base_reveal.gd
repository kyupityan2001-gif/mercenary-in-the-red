extends Control





const BaseCamp:= preload("res://scripts/base_camp.gd")
const BaseScreen:= preload("res://scripts/base_screen.gd")

signal closed


const SHOW_FOR:= 4.5
const ROSE_SHOW_FOR:= 6.5

const LINES_MAX:= 4

const FIELD_SCALE:= 0.5

var news:= { "changes": [], "rose_from": -1 }
var t:= 0.0
var _closed:= false


func setup(p_news: Dictionary) -> void:
	news = p_news


func rose() -> bool:
	return int(news.get("rose_from", -1)) >= 0


func _ready() -> void:
	name = "BaseReveal"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 45
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.mark_modal(self)
	var shade:= ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.05, 0.95)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var box:= VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(box)
	var heading:= UI.make_title(L.t("base.reveal.rose", { "stage": BaseCamp.stage_name() }) if rose() else L.t("base.reveal.head"), 40 if rose() else 28)
	heading.name = "RevealHeading"
	heading.add_theme_color_override("font_color", Color(1.0, 0.86, 0.4) if rose() else Color.WHITE)
	heading.add_theme_color_override("font_shadow_color", Color(0.16, 0.1, 0.05))
	heading.add_theme_constant_override("shadow_outline_size", 6)
	box.add_child(heading)
	if rose():
		var sub:= UI.make_label(L.t("base.reveal.rose_sub", { "before": BaseCamp.stage_name(int(news["rose_from"])), "stage": BaseCamp.stage_name() }), 16)
		sub.name = "RevealSub"
		sub.add_theme_color_override("font_color", Color(0.9, 0.85, 0.7))
		box.add_child(sub)

	var glow:= []
	for one in news.get("changes", []):
		if one["building"] not in glow:
			glow.append(one["building"])
	var frame:= Control.new()
	frame.name = "RevealFrame"
	frame.custom_minimum_size = BaseScreen.FIELD * FIELD_SCALE
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(frame)
	var backdrop:= TextureRect.new()
	backdrop.texture = load(BaseCamp.background_path())
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.size = BaseScreen.FIELD * FIELD_SCALE
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(backdrop)
	var field:= BaseScreen.make_field(null, Callable(), glow)
	field.scale = Vector2(FIELD_SCALE, FIELD_SCALE)
	frame.add_child(field)

	var lines: PackedStringArray = []
	var all: Array = news.get("changes", [])
	for i in mini(all.size(), LINES_MAX):
		lines.append(all[i]["text"])
	if all.size() > LINES_MAX:
		lines.append(L.t("base.reveal.more", { "n": all.size() - LINES_MAX }))
	var text:= UI.make_label("\n".join(lines), 17)
	text.name = "RevealLines"
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = BaseScreen.FIELD.x * FIELD_SCALE
	box.add_child(text)

	if Settings.guide_long("base.reveal.hint"):
		var hint:= UI.make_label(L.t("base.reveal.hint"), 13)
		hint.name = "RevealHint"
		hint.add_theme_color_override("font_color", Color(0.65, 0.65, 0.7))
		box.add_child(hint)
	if rose():
		Sfx.play("bell")
		Sfx.play("honor_fanfare")
	else:
		Sfx.play("open")


func _process(delta: float) -> void:
	t += delta
	if t >= (ROSE_SHOW_FOR if rose() else SHOW_FOR):
		finish()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		accept_event()
		finish()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		finish()


func finish() -> void:
	if _closed:
		return
	_closed = true
	Sfx.play("close")
	closed.emit()
	queue_free()
