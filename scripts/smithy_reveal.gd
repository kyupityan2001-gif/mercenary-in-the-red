class_name SmithyReveal
extends Control





const Battle:= preload("res://scripts/battle.gd")
const VictoryShow:= preload("res://scripts/victory_show.gd")

signal closed


const HITS:= [0.25, 0.5, 0.75]
const BURST_AT:= 0.85
const TEXT_AT:= 1.25
const END_AT:= 2.0

const SHORT_SPEED:= 2.4

var made:= ""
var materials: Array = []

var t:= 0.0
var speed:= 1.0
var finished:= false
var _hits_done:= 0
var _burst_done:= false
var _material_views: Array = []
var _chip: Control
var _text_box: VBoxContainer
var _hint: Label
var _shake:= 0.0


func setup(made_id: String, material_ids: Array) -> void:
	made = made_id
	materials = material_ids.duplicate()


func grade() -> String:
	return Grades.of_item(made)


func master() -> bool:
	return grade() == Grades.MASTER


func _ready() -> void:
	name = "SmithyReveal"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 60
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.mark_modal(self)
	speed = 1.0 if Settings.card_fx else SHORT_SPEED
	for id in materials:
		var view:= Grades.item_chip(id, 88)
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(view)
		_material_views.append(view)
	_chip = Grades.item_chip(made, 132)
	_chip.name = "SmithyMade"
	_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip.pivot_offset = Vector2(66, 66)
	_chip.visible = false
	add_child(_chip)
	_text_box = VBoxContainer.new()
	_text_box.name = "SmithyMadeText"
	_text_box.add_theme_constant_override("separation", 4)
	_text_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text_box.modulate.a = 0.0
	add_child(_text_box)
	var title:= UI.make_label(Equipment.item_name(made), 32)
	title.name = "SmithyMadeName"
	Grades.paint(title, grade())
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_constant_override("outline_size", 6)
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_text_box.add_child(title)
	var kind:= UI.make_label(L.t("smithy.reveal.kind", { "grade": Grades.grade_name(grade()), "slot": Equipment.slot_name(Equipment.ITEMS[made]["slot"]), "tag": Equipment.wield_tag(made) if Equipment.ITEMS[made]["slot"] == Equipment.WEAPON else Equipment.weight_tag(made) }), 18)
	kind.name = "SmithyMadeKind"
	Grades.paint(kind, grade())
	_text_box.add_child(kind)
	var text:= UI.make_label(L.t("item.sep.list").join(Equipment.effects(made, true)), 17)
	text.name = "SmithyMadeText"
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_color_override("font_color", Color(0.92, 0.93, 0.96))
	_text_box.add_child(text)
	var who:= _who_line()
	if who != "":
		var who_label:= UI.make_label(who, 15)
		who_label.name = "SmithyMadeWho"
		who_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		who_label.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
		_text_box.add_child(who_label)
	_hint = UI.make_label(L.t("smithy.reveal.close"), 15)
	_hint.name = "SmithyRevealHint"
	_hint.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	_hint.modulate.a = 0.0
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)
	Sfx.play("open")
	_place()



func _who_line() -> String:
	var names: PackedStringArray = []
	for merc in Battle.party:
		if merc is Merc and not merc.is_dead() and not merc.escort and merc.can_wear(made):
			names.append(MercTypes.shown_name(merc.display_name))
	return L.t("smithy.reveal.who", { "names": L.t("item.sep.list").join(names) }) if not names.is_empty() else L.t("smithy.reveal.stash")


func _center() -> Vector2:
	return size / 2 + Vector2(0, -80)



func _place() -> void:
	var center:= _center()
	var gather:= clampf(t / BURST_AT, 0.0, 1.0)

	var ease_in:= pow(gather, 2.4)
	for i in _material_views.size():
		var view: Control = _material_views[i]
		var start:= center + Vector2((i - (_material_views.size() - 1) / 2.0) * 240.0, 40.0)
		var at:= start.lerp(center, ease_in)

		at.y -= sin(fmod(t, 0.25) / 0.25 * PI) * 10.0 * (1.0 - ease_in * 0.6) if t < BURST_AT else 0.0
		view.position = at - view.size / 2 + Vector2(VisualRng.rng.randf_range(-_shake, _shake), VisualRng.rng.randf_range(-_shake, _shake))
		view.modulate.a = 1.0 - clampf((t - BURST_AT + 0.1) / 0.1, 0.0, 1.0)
		view.scale = Vector2.ONE * (1.0 - 0.4 * ease_in)
		view.pivot_offset = view.size / 2
	_chip.position = center - _chip.size / 2
	var width:= minf(size.x - 64.0, 720.0)
	_text_box.size = Vector2(width, 0)
	_text_box.position = Vector2((size.x - width) / 2, center.y + 84)
	for child in _text_box.get_children():
		(child as Control).custom_minimum_size.x = width
	_hint.size = Vector2(size.x, 24)

	_hint.position = Vector2(0, minf(_text_box.position.y + _text_box.size.y + 18.0, size.y - 34.0))


func _process(delta: float) -> void:
	if not finished:
		t += delta * speed
	_shake = maxf(0.0, _shake - delta * 40.0)
	while _hits_done < HITS.size() and t >= HITS[_hits_done]:
		Sfx.play("anvil_last" if _hits_done == HITS.size() - 1 else "anvil")
		_shake = 6.0 if _hits_done == HITS.size() - 1 else 3.0
		_hits_done += 1
	if not _burst_done and t >= BURST_AT:
		_burst_done = true
		_chip.visible = true
		Sfx.play("forge_fanfare" if master() else "forge_done")
		if master() and Settings.card_fx:
			VictoryShow.confetti(self, _center())
	if _burst_done:
		var pop:= clampf((t - BURST_AT) / 0.25, 0.0, 1.0)
		_chip.scale = Vector2.ONE * (0.3 + 0.9 * pop if pop < 1.0 else 1.2 - 0.2 * clampf((t - BURST_AT - 0.25) / 0.2, 0.0, 1.0))
	_text_box.modulate.a = clampf((t - TEXT_AT) / 0.3, 0.0, 1.0)
	_hint.modulate.a = clampf((t - END_AT + 0.2) / 0.2, 0.0, 1.0)
	if t >= END_AT:
		finished = true
	_place()
	queue_redraw()



func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.93 * clampf(t / 0.2 + 0.4, 0.0, 1.0)))
	var center:= _center()
	var color:= Grades.color(grade())
	var big:= 1.6 if master() else 1.0

	var font:= get_theme_default_font()
	for i in HITS.size():
		var since_hit: float = t - HITS[i]
		if since_hit >= 0.0 and since_hit < 0.22:
			var word: String = L.t("smithy.reveal.clang_last" if i == HITS.size() - 1 else "smithy.reveal.clang")
			var word_size:= 40 if i == HITS.size() - 1 else 30
			var fade:= 1.0 - since_hit / 0.22
			var at:= center + Vector2(-100 + (i - 1) * 160, -90 - since_hit * 60.0)
			draw_string_outline(font, at, word, HORIZONTAL_ALIGNMENT_CENTER, 200, word_size, 6, Color(0, 0, 0, fade))
			draw_string(font, at, word, HORIZONTAL_ALIGNMENT_CENTER, 200, word_size, Color(1.0, 0.85, 0.45, fade))

	if t < BURST_AT:
		for hit in HITS:
			var since: float = t - hit
			if since >= 0.0 and since < 0.15:
				var spark:= 1.0 - since / 0.15
				draw_circle(center, 26.0 + 30.0 * (1.0 - spark), Color(1.0, 0.85, 0.5, 0.5 * spark))
				for n in 8:
					var angle: float = TAU * n / 8.0 + hit * 3.0
					draw_line(center + Vector2.from_angle(angle) * 20.0, center + Vector2.from_angle(angle) * (40.0 + 40.0 * (1.0 - spark)), Color(1.0, 0.9, 0.6, spark), 2.0)
		return
	var since_burst:= t - BURST_AT

	if since_burst < 0.5:
		var ring:= since_burst / 0.5
		draw_arc(center, (60.0 + 360.0 * ring) * big, 0, TAU, 64, Color(1, 1, 1, 0.8 * (1.0 - ring)), 6.0 * (1.0 - ring) + 1.0, true)
		draw_circle(center, (90.0 + 120.0 * ring) * big, Color(color, 0.55 * (1.0 - ring)))

	var glow:= clampf(since_burst / 0.2, 0.0, 1.0)
	for layer in 4:
		draw_circle(center, (150.0 - layer * 30.0) * big, Color(color, 0.08 * glow))
	var rays:= 16 if master() else 10
	for n in rays:
		var angle: float = TAU * n / rays + t * 0.35
		var reach: float = (240.0 + 40.0 * sin(t * 3.0 + n)) * big
		var points:= PackedVector2Array([center + Vector2.from_angle(angle - 0.05) * 70.0, center + Vector2.from_angle(angle) * reach, center + Vector2.from_angle(angle + 0.05) * 70.0])
		draw_colored_polygon(points, Color(color, 0.18 * glow))

	if _text_box.modulate.a > 0.0:
		var box:= Rect2(_text_box.position - Vector2(16, 8), _text_box.size + Vector2(32, 16))
		var under:= StyleBoxFlat.new()
		under.bg_color = Color(0.06, 0.06, 0.09, 0.88 * _text_box.modulate.a)
		under.border_color = Color(color, 0.7 * _text_box.modulate.a)
		under.set_border_width_all(2)
		under.set_corner_radius_all(10)
		draw_style_box(under, box)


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

		_hits_done = HITS.size()
		t = END_AT
		_process(0.0)
		return
	Sfx.play("close")
	closed.emit()
	queue_free()
