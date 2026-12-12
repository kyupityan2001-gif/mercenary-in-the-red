class_name LotteryFlip
extends Control



signal closed

const FLIP:= 0.5
const START:= 0.3
const CARD_SIZE:= Vector2(220, 320)
const GAP:= 36.0

static var enabled:= true

var mercs: Array = []
var t:= 0.0
var finished:= false
var _cards: Array = []
var _faces: Array = []
var _flipped:= 0
var _title: Label
var _hint: Label


func setup(party: Array) -> void:
	mercs = party.duplicate()


func _end_at() -> float:
	return START + FLIP * mercs.size() + 0.2


func _ready() -> void:
	name = "LotteryFlip"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 60
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.mark_modal(self)
	_title = UI.make_title(L.t("lottery.flip.title"), 30)
	_title.name = "LotteryTitle"
	add_child(_title)
	for i in mercs.size():
		var card:= PanelContainer.new()
		card.name = "LotteryCard%d" % i
		card.size = CARD_SIZE
		card.pivot_offset = CARD_SIZE / 2
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0.16, 0.12, 0.09)
		style.border_color = Color(1.0, 0.82, 0.35)
		style.set_border_width_all(3)
		style.set_corner_radius_all(12)
		style.set_content_margin_all(10)
		card.add_theme_stylebox_override("panel", style)
		add_child(card)
		_cards.append(card)

		var back:= UI.make_title("？", 96)
		back.name = "Back"
		back.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35, 0.8))
		back.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		card.add_child(back)

		var face:= VBoxContainer.new()
		face.name = "Face"
		face.visible = false
		face.add_theme_constant_override("separation", 2)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(face)
		_faces.append(face)
		var merc: Merc = mercs[i]
		var picture:= TextureRect.new()
		picture.texture = load(MercTypes.image_path(merc.type_id, merc.look))
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(0, 170)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.add_child(picture)
		var name_label:= UI.make_label(MercTypes.shown_name(merc.display_name), 20)
		name_label.name = "Name"
		name_label.custom_minimum_size.x = CARD_SIZE.x - 20
		UI.fit_text(name_label, 20, 14)
		face.add_child(name_label)
		var job:= UI.make_job_line(merc.job_name, merc.tier, 15, Color(0.9, 0.9, 0.85))
		face.add_child(job)
		var traits: PackedStringArray = []
		for id in merc.traits:
			traits.append(Traits.trait_name(id))
		var trait_label:= UI.make_label(L.t("lottery.flip.traits", { "list": L.t("lottery.sep").join(traits) }) if not traits.is_empty() else L.t("lottery.flip.no_traits"), 14)
		trait_label.name = "Traits"
		trait_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		trait_label.custom_minimum_size.x = CARD_SIZE.x - 20
		trait_label.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
		face.add_child(trait_label)
	_hint = UI.make_label(L.t("lottery.flip.skip"), 15)
	_hint.name = "LotteryHint"
	_hint.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	add_child(_hint)
	_place()


func _place() -> void:
	var total:= CARD_SIZE.x * _cards.size() + GAP * maxi(_cards.size() - 1, 0)
	var left:= (size.x - total) / 2
	var top:= (size.y - CARD_SIZE.y) / 2 + 10.0
	for i in _cards.size():
		(_cards[i] as Control).position = Vector2(left + i * (CARD_SIZE.x + GAP), top)
	_title.size = Vector2(size.x, 40)
	_title.position = Vector2(0, maxf(top - 70.0, 10.0))
	_hint.size = Vector2(size.x, 24)
	_hint.position = Vector2(0, minf(top + CARD_SIZE.y + 24.0, size.y - 30.0))
	_hint.text = L.t("lottery.flip.go") if finished else L.t("lottery.flip.skip")


func _process(delta: float) -> void:
	if not finished:
		t += delta
	for i in _cards.size():
		var start:= START + FLIP * i
		var card: Control = _cards[i]
		var phase:= clampf((t - start) / FLIP, 0.0, 1.0)

		card.scale.x = absf(cos(phase * PI)) if phase < 1.0 else 1.0
		var shown:= phase >= 0.5
		card.get_node("Back").visible = not shown
		(_faces[i] as Control).visible = shown
		if shown and _flipped <= i:
			_flipped = i + 1
			Sfx.play("flip")
	if t >= _end_at():
		finished = true
	_place()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.03, 0.05, 0.95))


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
		if _flipped < _cards.size():
			_flipped = _cards.size()
			Sfx.play("flip")
		t = _end_at()
		_process(0.0)
		return
	closed.emit()
	queue_free()
