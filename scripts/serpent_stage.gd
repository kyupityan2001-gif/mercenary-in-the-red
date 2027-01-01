extends Control












const BIG:= "res://images/serpent/sp_big.png"
const FAR:= "res://images/serpent/sp_far_coils.png"
const FRONT:= "res://images/serpent/sp_front_coil.png"

const BIG_W:= 2800.0
const BIG_H:= 440.0
const GROUND_V:= 420.0
const TAIL_RUN:= 1500.0
const SLOT_U:= 200.0
const HEAD_OVER:= 300.0

const PARTS:= ["sp_tail", "sp_heart", "sp_body", "sp_neck", "sp_head"]

const EYE_COLOR:= Color(0.98, 0.66, 0.2)
const EYE_GLOW:= Color(1.0, 0.7, 0.3)

const EYES:= [Vector3(2432, 210, 42)]

const BLINK_EVERY:= Vector2(5.0, 10.0)
const BLINK_SECONDS:= 0.3

const TOP_LIMIT:= 50.0

const HEIGHT_TIMES:= 1.9

const BREATH_SECONDS:= 4.0
const BREATH_AMOUNT:= 0.022

const FLOW_SPEED:= 14.0

const DUST_EVERY:= Vector2(5.0, 9.0)

const PAN_SECONDS:= 2.0
const PAN_SHORT_SECONDS:= 1.0
const PAN_ZOOM:= 2.3

const BIG_HIT_SHAKE:= 7.0
const BIG_HIT_DAMAGE:= 16

const FLOW_SHADER:= "\nshader_type canvas_item;\nuniform float speed = 14.0;\nuniform vec2 cell = vec2(26.0, 14.0);\nuniform float strength = 0.32;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tvec2 px = UV * vec2(1280.0, 720.0);\n\tpx.x += TIME * speed;\n\tvec2 g = px / cell;\n\tfloat row = floor(g.y);\n\tg.x += 0.5 * mod(row, 2.0);\n\tvec2 f = fract(g) - vec2(0.5, 0.0);\n\tfloat d = length(f * vec2(1.0, 1.7));\n\tfloat l = 1.0 - smoothstep(0.0, 0.1, abs(d - 0.5));\n\tc.rgb *= 1.0 - strength * l;\n\tCOLOR = c;\n}\n"




















var battle: Control
var far: TextureRect
var dust: Control

var earth: TextureRect

var ground_y:= 326.0

var blink_at:= 7.0
var blink:= 0.0
var body_layer: Control
var front: TextureRect

var slices:= {}
var eye: Control

var eye_open:= 0.0
var breath:= 1.0
var clock:= 0.0
var dust_at:= 6.0
var puffs: Array = []

var panning:= false
var pan_tween: Tween = null
var pan_block: Control = null

var hidden_parts: Array = []


func _ready() -> void:
	name = "SerpentStage"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	far = _layer("FarCoils", FAR)
	if far != null and Scenery.moving():
		var material:= ShaderMaterial.new()
		var shader:= Shader.new()
		shader.code = FLOW_SHADER
		material.shader = shader
		material.set_shader_parameter("speed", FLOW_SPEED)
		far.material = material
	dust = Control.new()
	dust.name = "Dust"
	dust.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dust.draw.connect(_draw_dust)
	add_child(dust)
	earth = TextureRect.new()
	earth.name = "Earth"
	var gradient:= Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.05, 0.3, 1.0])
	gradient.colors = PackedColorArray([Color("#5a4636"), Color("#3e3128"), Color("#2a221b"), Color("#110e0b")])
	var fill:= GradientTexture2D.new()
	fill.gradient = gradient
	fill.fill_from = Vector2(0, 0)
	fill.fill_to = Vector2(0, 1)
	fill.width = 4
	fill.height = 128
	earth.texture = fill
	earth.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	earth.stretch_mode = TextureRect.STRETCH_SCALE
	earth.mouse_filter = Control.MOUSE_FILTER_IGNORE
	earth.visible = false
	add_child(earth)

	move_child(earth, dust.get_index())
	body_layer = Control.new()
	body_layer.name = "BigBody"
	body_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body_layer)
	var big: Texture2D = load(BIG) if ResourceLoader.exists(BIG) else null
	if big != null:
		var unit:= big.get_width() / BIG_W
		for i in PARTS.size():
			_slice(PARTS[i], big, Rect2((TAIL_RUN + i * SLOT_U) * unit, 0, SLOT_U * unit, BIG_H * unit))
		_slice("tail_run", big, Rect2(0, 0, TAIL_RUN * unit, BIG_H * unit))
		_slice("head_over", big, Rect2((TAIL_RUN + PARTS.size() * SLOT_U) * unit, 0, HEAD_OVER * unit, BIG_H * unit))
		eye = Control.new()
		eye.name = "Eye"
		eye.mouse_filter = Control.MOUSE_FILTER_IGNORE
		eye.draw.connect(_draw_eye)
		slices["sp_head"].add_child(eye)
	front = _layer("FrontCoil", FRONT)
	dust_at = VisualRng.rng.randf_range(DUST_EVERY.x, DUST_EVERY.y)
	_place()


func _layer(layer_name: String, path: String) -> TextureRect:
	if not ResourceLoader.exists(path):
		return null
	var picture:= TextureRect.new()
	picture.name = layer_name
	picture.texture = load(path)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(picture)
	return picture


func _slice(id: String, big: Texture2D, region: Rect2) -> void:
	var atlas:= AtlasTexture.new()
	atlas.atlas = big
	atlas.region = region
	var piece:= TextureRect.new()
	piece.name = "Slice_" + id
	piece.texture = atlas
	piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	piece.stretch_mode = TextureRect.STRETCH_SCALE
	piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piece.visible = false
	body_layer.add_child(piece)
	slices[id] = piece



func part_views() -> Dictionary:
	var out:= {}
	if battle == null:
		return out
	for view in battle.enemy_views:
		if is_instance_valid(view) and view.combatant != null and view.combatant.type_id in PARTS:
			out[view.combatant.type_id] = view
	return out


func _process(delta: float) -> void:
	clock += delta
	if Scenery.moving():
		breath = 1.0 + BREATH_AMOUNT * sin(clock * TAU / BREATH_SECONDS)
		if front != null:
			front.pivot_offset = Vector2(640, 720)
			front.scale = Vector2.ONE * (1.0 + BREATH_AMOUNT * 0.4 * sin(clock * TAU / BREATH_SECONDS + 1.6))
		_tick_dust(delta)
		_tick_blink(delta)
	_place()



func _place() -> void:
	var views:= part_views()
	if views.is_empty() or battle == null:
		for piece in slices.values():
			piece.visible = false
		return
	var origin: Vector2 = battle.get_global_rect().position
	var stride:= 0.0
	var ground:= 0.0
	var art_height:= 0.0
	for id in views:
		var view: CombatantView = views[id]
		if view.art_zone == null or view.art_zone.size.x <= 0.0:
			continue
		if not view.has_meta("big_serpent"):
			view.use_big_art()
		stride = view.art_zone.size.x
		ground = view.art_zone.get_global_rect().end.y - origin.y
		art_height = view.art_zone.size.y
	if stride <= 0.0:
		return
	var k:= stride / SLOT_U
	var ky:= minf(k, minf(art_height * HEIGHT_TIMES, ground - TOP_LIMIT) / GROUND_V)
	var top:= ground - GROUND_V * ky

	if earth != null:
		var screen: Vector2 = battle.size if battle.size.x > 0 else Vector2(1280, 720)
		var earth_top:= ground - 6.0 * ky
		earth.position = Vector2(-40, earth_top)
		earth.size = Vector2(screen.x + 80, maxf(screen.y - earth_top + 40, 0.0))
		earth.visible = true
		ground_y = earth_top + 4.0
	for i in PARTS.size():
		var id: String = PARTS[i]
		var piece: TextureRect = slices.get(id)
		if piece == null:
			continue
		var view: CombatantView = views.get(id)
		if view == null or not view.visible:
			piece.visible = false
			continue
		var center: float = view.body.get_global_rect().get_center().x - origin.x
		piece.position = Vector2(center - stride / 2.0, top)
		piece.size = Vector2(stride, BIG_H * ky)
		piece.modulate = view.modulate * view.body.modulate
		piece.visible = true
		if id == "sp_tail" and slices.has("tail_run"):
			var tail: TextureRect = slices["tail_run"]
			tail.size = Vector2(TAIL_RUN * k, BIG_H * ky)
			tail.position = Vector2(piece.position.x - tail.size.x, top)
			tail.modulate = piece.modulate
			tail.visible = true
		if id == "sp_head" and slices.has("head_over"):
			var over: TextureRect = slices["head_over"]
			over.size = Vector2(HEAD_OVER * k, BIG_H * ky)
			over.position = Vector2(piece.position.x + stride, top)
			over.modulate = piece.modulate
			over.visible = true
		if id == "sp_head" and eye != null:

			eye.position = Vector2.ZERO
			eye.size = Vector2.ZERO
			eye.set_meta("k", k)
			eye.set_meta("ky", ky)
			eye.queue_redraw()
	for piece in slices.values():
		if piece.visible:
			piece.pivot_offset = Vector2(piece.size.x / 2.0, piece.size.y)
			piece.scale = Vector2(1.0, breath)


func _draw_eye() -> void:
	if eye_open <= 0.01:
		return
	var open:= eye_open * (1.0 - blink)
	if open <= 0.01:
		return
	var k: float = eye.get_meta("k", 0.6)
	var ky: float = eye.get_meta("ky", k)
	for spot: Vector3 in EYES:
		var at:= Vector2((spot.x - TAIL_RUN - 4 * SLOT_U) * k, spot.y * ky)
		var w:= spot.z * k
		var h:= spot.z * 0.55 * k * open

		for ring in 5:
			var grow:= 1.15 + ring * 0.22
			var halo:= PackedVector2Array()
			for i in 24:
				var a:= TAU * i / 24.0
				halo.append(at + Vector2(cos(a) * w * grow, sin(a) * (spot.z * 0.55 * k) * (grow + 0.5)))
			eye.draw_colored_polygon(halo, Color(EYE_GLOW.r, EYE_GLOW.g, EYE_GLOW.b, 0.055 * open))
		var almond:= PackedVector2Array()
		for i in 24:
			var a:= TAU * i / 24.0
			almond.append(at + Vector2(cos(a) * w, sin(a) * h))
		eye.draw_colored_polygon(almond, EYE_COLOR)
		var slit:= PackedVector2Array()
		for i in 16:
			var a:= TAU * i / 16.0
			slit.append(at + Vector2(cos(a) * w * 0.18, sin(a) * h * 0.92))
		eye.draw_colored_polygon(slit, Color(0.1, 0.08, 0.06))
		eye.draw_polyline(almond + PackedVector2Array([almond[0]]), Color(0.1, 0.08, 0.06), 2.0)



func _tick_blink(delta: float) -> void:
	if eye == null or panning or eye_open < 0.99:
		return
	if blink_at > 0.0:
		blink_at -= delta
		if blink_at <= 0.0:
			blink = 0.0
		return
	blink_at -= delta
	var t:= -blink_at / BLINK_SECONDS
	blink = sin(clampf(t, 0.0, 1.0) * PI)
	if t >= 1.0:
		blink = 0.0
		blink_at = VisualRng.rng.randf_range(BLINK_EVERY.x, BLINK_EVERY.y)
	eye.queue_redraw()




func _tick_dust(delta: float) -> void:
	dust_at -= delta
	if dust_at <= 0.0:
		dust_at = VisualRng.rng.randf_range(DUST_EVERY.x, DUST_EVERY.y)
		var at:= Vector2(VisualRng.rng.randf_range(80, 1200), ground_y + VisualRng.rng.randf_range(-4, 6))
		for i in 6:
			puffs.append({ "at": at + Vector2(VisualRng.rng.randf_range(-40, 40), VisualRng.rng.randf_range(-6, 4)), "age": -i * 0.12, "size": VisualRng.rng.randf_range(14, 26) })

		if far != null:
			var tween:= far.create_tween()
			tween.tween_property(far, "position:y", -5.0, 0.8).set_trans(Tween.TRANS_SINE)
			tween.tween_property(far, "position:y", 0.0, 1.4).set_trans(Tween.TRANS_SINE)
	if puffs.is_empty():
		return
	for puff in puffs:
		puff["age"] += delta
	puffs = puffs.filter(func(puff): return puff["age"] < 2.2)
	dust.queue_redraw()


func _draw_dust() -> void:
	for puff in puffs:
		var age: float = puff["age"]
		if age < 0.0:
			continue
		var f:= age / 2.2
		var r: float = puff["size"] * (0.6 + f * 1.6)
		dust.draw_circle(puff["at"] - Vector2(0, f * 18.0), r, Color(0.52, 0.45, 0.36, 0.38 * (1.0 - f)))





func on_action(enemy: Enemy, action: Dictionary) -> void:
	if not is_big_action(enemy, action) or battle == null or battle.fx == null:
		return
	battle.fx.shake(BIG_HIT_SHAKE, 0.35)


static func is_big_action(enemy: Enemy, action: Dictionary) -> bool:
	if enemy == null or enemy.type_id not in PARTS:
		return false
	if action.has("damage_all") or action.get("sweep", false):
		return true
	return int(action.get("damage", 0)) * int(action.get("hits", 1)) >= BIG_HIT_DAMAGE






func play_intro(short: bool) -> void:
	if not Effects.enabled or not is_inside_tree() or battle == null:
		eye_open = 1.0
		return
	var back:= get_parent() as Control
	if back == null:
		eye_open = 1.0
		return
	panning = true
	eye_open = 0.0

	pan_block = Control.new()
	pan_block.name = "SerpentPan"
	pan_block.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pan_block.mouse_filter = Control.MOUSE_FILTER_STOP
	pan_block.z_index = 44
	battle.add_child(pan_block)
	pan_block.gui_input.connect(func(event: InputEvent):
		if UI.is_advance_press(event):
			skip_intro())

	hidden_parts.clear()
	for child in battle.get_children():
		if child is CanvasItem and child != back and child != pan_block and child != battle.fx and child.visible and child.name != "BossIntro":
			hidden_parts.append(child)
	var hidden: Array = hidden_parts
	for part in hidden:
		if is_instance_valid(part):
			part.set_meta("pan_alpha", part.modulate.a)
			part.modulate.a = 0.0
	var screen: Vector2 = battle.size if battle.size.x > 0 else Vector2(1280, 720)
	var window:= screen / PAN_ZOOM

	var y0:= clampf(minf(_serpent_middle_y() - window.y * 0.5, ground_y + window.y * 0.22 - window.y), 0.0, screen.y - window.y)
	back.scale = Vector2.ONE * PAN_ZOOM
	back.position = -Vector2(0.0, y0) * PAN_ZOOM
	var seconds:= Effects.t(PAN_SHORT_SECONDS if short else PAN_SECONDS)
	pan_tween = create_tween()
	pan_tween.tween_property(back, "position:x", -(screen.x - window.x) * PAN_ZOOM, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	pan_tween.tween_callback(func():
		if battle.fx != null:
			battle.fx.shake(4.0)
		if battle.has_method("_play_sound"):
			battle._play_sound("heavy_attack", 0.45))
	pan_tween.tween_method(func(value: float):
		eye_open = value
		if eye != null:
			eye.queue_redraw(), 0.0, 1.0, Effects.t(0.35))
	pan_tween.tween_interval(Effects.t(0.25))

	pan_tween.tween_property(back, "scale", Vector2.ONE, Effects.t(0.45)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	pan_tween.parallel().tween_property(back, "position", Vector2.ZERO, Effects.t(0.45)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for part in hidden:
		if is_instance_valid(part):
			pan_tween.parallel().tween_property(part, "modulate:a", float(part.get_meta("pan_alpha", 1.0)), Effects.t(0.45))
	await pan_tween.finished
	_end_intro()



func skip_intro() -> void:
	if pan_tween != null and pan_tween.is_valid() and pan_tween.is_running():
		pan_tween.custom_step(60.0)


func _end_intro() -> void:
	panning = false
	pan_tween = null
	eye_open = 1.0
	var back:= get_parent() as Control
	if back != null:
		back.scale = Vector2.ONE
		back.position = Vector2.ZERO
	for part in hidden_parts:
		if is_instance_valid(part):
			part.modulate.a = float(part.get_meta("pan_alpha", 1.0))
			part.remove_meta("pan_alpha")
	hidden_parts.clear()
	if is_instance_valid(pan_block):
		pan_block.queue_free()
	pan_block = null



func _serpent_middle_y() -> float:
	var piece: TextureRect = slices.get("sp_heart")
	if piece == null or not piece.visible:
		return 220.0
	return piece.position.y + piece.size.y * 0.5


func _exit_tree() -> void:

	if panning:
		var back:= get_parent() as Control
		if back != null:
			back.scale = Vector2.ONE
			back.position = Vector2.ZERO
