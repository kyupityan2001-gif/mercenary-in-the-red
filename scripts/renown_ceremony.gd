class_name RenownCeremony
extends Control





const VictoryShow:= preload("res://scripts/victory_show.gd")

signal closed


const LAND_AT:= 1.0
const WRITE_FROM:= 1.1
const WRITE_TO:= 1.9
const HONOR_AT:= 2.0
const END_AT:= 2.9
const GODS_END_AT:= 3.8

const COVER_SIZE:= Vector2(210, 276)

static var enabled:= true

var rank:= "known"
var t:= 0.0
var finished:= false
var _bell_done:= false
var _cheer_done:= false
var _confetti_done:= false
var _cover: TextureRect
var _heading: Label
var _who: Label
var _words: Label
var _hint: Label


func setup(rank_id: String) -> void:
	rank = rank_id


func gods() -> bool:
	return rank == "gods"


func end_at() -> float:
	return GODS_END_AT if gods() else END_AT


func _ready() -> void:
	name = "RenownCeremony"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	z_index = 45
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.mark_modal(self)
	_cover = TextureRect.new()
	_cover.name = "CeremonyCover"
	_cover.texture = Renown.cover(rank)
	_cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cover.size = COVER_SIZE
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cover)
	_heading = UI.make_title(Renown.heading(rank), 40)
	_heading.name = "CeremonyHeading"
	_heading.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	_heading.add_theme_constant_override("outline_size", 6)
	_heading.add_theme_color_override("font_outline_color", Color(0.1, 0.06, 0.02))
	_heading.visible_ratio = 0.0
	add_child(_heading)
	_who = UI.make_label(L.t("renown.honor.from", { "who": Renown.honorer(rank) }), 18)
	_who.name = "CeremonyWho"
	_who.add_theme_color_override("font_color", Color(0.78, 0.8, 0.88))
	_who.modulate.a = 0.0
	add_child(_who)
	_words = UI.make_label(Renown.honor_words(rank), 19)
	_words.name = "CeremonyWords"
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.add_theme_color_override("font_color", Color(0.95, 0.93, 0.86))
	_words.add_theme_font_override("font", UI.italic_font())
	_words.modulate.a = 0.0
	add_child(_words)
	_hint = UI.make_label(L.t("renown.ceremony.close"), 14)
	_hint.name = "CeremonyHint"
	_hint.add_theme_color_override("font_color", Color(0.65, 0.68, 0.78))
	_hint.modulate.a = 0.0
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)
	if gods():
		Sfx.play("honor_fanfare")
	_place()



func _cover_rest() -> Vector2:
	return Vector2((size.x - COVER_SIZE.x) / 2, maxf(size.y * 0.08, 24.0))


func _place() -> void:
	var rest:= _cover_rest()
	var fall:= clampf(t / LAND_AT, 0.0, 1.0)

	var eased:= 1.0 - pow(1.0 - fall, 3.0)
	_cover.position = Vector2(rest.x, lerpf(-COVER_SIZE.y - 40.0, rest.y, eased))
	_cover.modulate.a = clampf(fall * 2.0, 0.0, 1.0)
	var width:= minf(size.x - 64.0, 860.0)
	var y:= rest.y + COVER_SIZE.y + 18.0
	for label in [_heading, _who, _words]:
		label.custom_minimum_size.x = width
		label.size = Vector2(width, 0)
		label.position = Vector2((size.x - width) / 2, y)
		y += label.get_combined_minimum_size().y + (6.0 if label == _heading else 4.0)
	_hint.size = Vector2(size.x, 22)
	_hint.position = Vector2(0, minf(y + 14.0, size.y - 30.0))


func _process(delta: float) -> void:
	if not finished:
		t += delta
	if not _bell_done and t >= LAND_AT:
		_bell_done = true
		Sfx.play("bell")
	if gods() and not _confetti_done and t >= LAND_AT:
		_confetti_done = true
		if Settings.card_fx:
			VictoryShow.confetti(self, _cover_rest() + COVER_SIZE / 2)
	if not _cheer_done and t >= HONOR_AT:
		_cheer_done = true
		Sfx.play("applause")
	_heading.visible_ratio = clampf((t - WRITE_FROM) / (WRITE_TO - WRITE_FROM), 0.0, 1.0)
	_who.modulate.a = clampf((t - HONOR_AT) / 0.3, 0.0, 1.0)
	_words.modulate.a = clampf((t - HONOR_AT - 0.15) / 0.35, 0.0, 1.0)
	_hint.modulate.a = clampf((t - end_at() + 0.3) / 0.3, 0.0, 1.0)
	if t >= end_at():
		finished = true
	_place()
	queue_redraw()



func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.025, 0.04, 0.97))
	var accent:= Renown.color(rank)
	var floor_y:= size.y * 0.86
	draw_rect(Rect2(0, floor_y, size.x, size.y - floor_y), Color(0.06, 0.05, 0.05))
	draw_line(Vector2(0, floor_y), Vector2(size.x, floor_y), Color(accent, 0.25), 2.0)

	for side in [-1, 1]:
		for n in 3:
			var x: float = size.x / 2 + side * (size.x * (0.2 + 0.11 * n))
			var w: float = 34.0 - n * 7.0
			var shade: float = 0.13 - n * 0.03
			draw_rect(Rect2(x - w / 2, size.y * 0.04, w, floor_y - size.y * 0.04), Color(shade, shade * 0.95, shade * 0.9))
			draw_rect(Rect2(x - w / 2 - 6, size.y * 0.04, w + 12, 12), Color(shade + 0.04, shade + 0.03, shade + 0.02))
			draw_rect(Rect2(x - w / 2 - 6, floor_y - 12, w + 12, 12), Color(shade + 0.04, shade + 0.03, shade + 0.02))

	var center:= _cover_rest() + COVER_SIZE / 2
	var beam:= PackedVector2Array([Vector2(center.x - 60, 0), Vector2(center.x + 60, 0), Vector2(center.x + 230, floor_y), Vector2(center.x - 230, floor_y)])
	draw_colored_polygon(beam, Color(accent, 0.06 + 0.04 * clampf(t / LAND_AT, 0.0, 1.0)))
	var glow:= clampf((t - LAND_AT + 0.2) / 0.4, 0.0, 1.0)
	if gods():

		for layer in 5:
			draw_circle(center, 260.0 - layer * 40.0, Color(1.0, 0.96, 0.8, 0.05 * glow))
		for n in 18:
			var angle: float = TAU * n / 18.0 + t * 0.25
			var reach: float = 340.0 + 30.0 * sin(t * 2.0 + n)
			draw_colored_polygon(PackedVector2Array([center + Vector2.from_angle(angle - 0.04) * 120.0, center + Vector2.from_angle(angle) * reach,
				center + Vector2.from_angle(angle + 0.04) * 120.0]), Color(1.0, 0.95, 0.75, 0.12 * glow))
	else:
		for layer in 3:
			draw_circle(center, 190.0 - layer * 40.0, Color(accent, 0.05 * glow))

	var since:= t - LAND_AT
	if since >= 0.0 and since < 0.5:
		var ring:= since / 0.5
		draw_arc(center, 150.0 + 200.0 * ring, 0, TAU, 64, Color(accent, 0.7 * (1.0 - ring)), 4.0 * (1.0 - ring) + 1.0, true)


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
		_cheer_done = true
		_confetti_done = true
		t = end_at()
		_process(0.0)
		return
	Sfx.play("close")
	closed.emit()
	queue_free()
