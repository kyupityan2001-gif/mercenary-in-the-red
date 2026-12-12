extends Control








signal finished


const BOSS_FX:= preload("res://scripts/boss_fx.gd")


const LINES:= {
	"black_banner": "intro.lines.black_banner",
	"green_tide": "intro.lines.green_tide",
	"dead_march": "intro.lines.dead_march",
	"dragon": "intro.lines.dragon",

	"kingdom": "intro.lines.kingdom",
	"mirror": "intro.lines.mirror",
	"serpent": "intro.lines.serpent",

	"bb_scout_chief": "intro.lines.bb_scout_chief",
	"bb_bannerman": "intro.lines.bb_bannerman",
	"gs_wolf_master": "intro.lines.gs_wolf_master",
	"gs_warchief": "intro.lines.gs_warchief",
	"ud_bell_ringer": "intro.lines.ud_bell_ringer",
	"ud_acolyte": "intro.lines.ud_acolyte",
	"dr_priest": "intro.lines.dr_priest",
	"dr_wyvern": "intro.lines.dr_wyvern",
}

const SKIES:= {
	"black_banner": [Color(0.16, 0.13, 0.12), Color(0.36, 0.3, 0.26)],
	"green_tide": [Color(0.07, 0.12, 0.08), Color(0.2, 0.26, 0.18)],
	"dead_march": [Color(0.08, 0.09, 0.12), Color(0.22, 0.25, 0.3)],
	"dragon": [Color(0.12, 0.08, 0.07), Color(0.42, 0.24, 0.16)],
	"kingdom": [Color(0.1, 0.11, 0.16), Color(0.32, 0.33, 0.42)],
	"mirror": [Color(0.12, 0.13, 0.16), Color(0.36, 0.38, 0.44)],
	"serpent": [Color(0.12, 0.1, 0.16), Color(0.62, 0.38, 0.26)],
}

const FULL_LENGTH:= 4.6
const FULL_PLATE:= 3.2
const SHORT_LENGTH:= 2.0
const SHORT_PLATE:= 1.0
const NAME_LENGTH:= 1.3

const TRICK_TOP:= 408.0

var host: Control
var kind:= ""

var mode:= "full"
var leader_name:= ""
var line:= ""
var leader_texture: Texture2D

var parts: Array = []
var names: PackedStringArray = []
var on_music: Callable = Callable()
var elapsed:= 0.0
var length:= FULL_LENGTH
var plate_at:= FULL_PLATE
var music_done:= false
var events_done:= {}
var name_label: Label
var line_label: Label

var trick_line:= ""
var trick_label: Label
var mirror_labels: Array = []



static var wait_for_click:= true
const CLICK_DELAY:= 0.5
const HINT_TEXT:= "intro.hint_text"

var holding:= false
var held_for:= 0.0
var leaving:= false
var skipped:= false
var hint_label: Label

var motif:= ""
var rank:= ""
var rank_label: Label



static func plan(contract: Dictionary, enemies: Array, calamity: String) -> Dictionary:
	var leader: Enemy = null
	for enemy in enemies:
		if enemy.is_leader:
			leader = enemy
	var gate: String = contract.get("gate", "")
	var boss: String = contract.get("boss", "")
	if gate in ["kingdom", "mirror", "serpent"]:
		var info:= { "kind": gate, "full": true, "key": "gate_" + gate }
		info["rank"] = "gate"
		info["motif"] = BOSS_FX.intro_motif(gate, leader.type_id if leader != null else "", gate)
		if gate == "serpent":
			info["name"] = L.t("intro.serpent")
		elif gate == "mirror":
			info["name"] = L.t("intro.mirror")
			info["names"] = Run.mirror.get("members", []).map(func(member): return str(member.get("name", "")))
		else:
			info["name"] = leader.display_name if leader != null else L.t("intro.marshal")
		if leader != null and gate != "serpent":
			info["image"] = EnemyTypes.TYPES.get(leader.type_id, {}).get("image", "")
			info["trick"] = BossTricks.heading_line(leader.trick, leader.trick_light, leader.trick_keeper_name)

			if leader.counter != "":
				info["trick"] = "%s\n%s" % [info["trick"], BossTricks.counter_heading(leader.counter, leader.counter_light)]
		return info
	if boss not in ["van", "mid", "final"] or leader == null or not Calamities.CALAMITIES.has(calamity):
		return {}
	var info:= { "kind": calamity, "full": boss == "final", "key": leader.type_id, "name": leader.display_name,
		"image": EnemyTypes.TYPES.get(leader.type_id, {}).get("image", ""), "line_key": calamity if boss == "final" else leader.type_id }
	info["rank"] = boss
	info["motif"] = BOSS_FX.intro_motif(calamity, leader.type_id, "")

	if calamity == "dragon" and boss == "final":
		info["name"] = L.t("intro.old_dragon")
		info["parts"] = ["dr_tail", "dr_body", "dr_head"].map(func(id): return EnemyTypes.TYPES.get(id, {}).get("image", ""))
	info["trick"] = BossTricks.heading_line(leader.trick, leader.trick_light, leader.trick_keeper_name)

	if leader.counter != "":
		info["trick"] = "%s\n%s" % [info["trick"], BossTricks.counter_heading(leader.counter, leader.counter_light)] if info["trick"] != "" else BossTricks.counter_heading(leader.counter, leader.counter_light)
	return info



func setup(info: Dictionary, seen_before: bool) -> void:
	kind = info["kind"]
	leader_name = info.get("name", "")
	line = L.t(LINES.get(info.get("line_key", kind), LINES.get(kind, "")))
	trick_line = info.get("trick", "")
	var image: String = info.get("image", "")
	if image != "" and ResourceLoader.exists(image):
		leader_texture = load(image)
	for path in info.get("parts", []):
		if path != "" and ResourceLoader.exists(path):
			parts.append(load(path))
	names = PackedStringArray(info.get("names", []))
	motif = info.get("motif", "")
	rank = info.get("rank", "")
	mode = "full" if info.get("full", false) else "short"
	if seen_before and not Settings.boss_intro_always:
		mode = "name"
	var speed: float = maxf(Effects.speed, 0.1)
	length = (FULL_LENGTH if mode == "full" else (SHORT_LENGTH if mode == "short" else NAME_LENGTH)) * speed
	plate_at = (FULL_PLATE if mode == "full" else (SHORT_PLATE if mode == "short" else 0.0)) * speed


func _ready() -> void:
	name = "BossIntro"

	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2.ZERO
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 45
	focus_mode = Control.FOCUS_ALL
	name_label = UI.make_title(leader_name, 56)
	name_label.name = "BossName"
	name_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.6))
	name_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	name_label.add_theme_constant_override("outline_size", 10)
	name_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	name_label.offset_top = 240
	name_label.offset_bottom = -380
	name_label.modulate.a = 0.0
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(name_label)
	line_label = UI.make_label(L.t("intro.line", { "line": line }) if line != "" else "", 22)
	line_label.name = "BossLine"
	line_label.add_theme_color_override("font_color", Color(0.9, 0.88, 0.82))
	line_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	line_label.add_theme_constant_override("outline_size", 6)
	line_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	line_label.offset_top = 330
	line_label.offset_bottom = -330
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.offset_left = 160
	line_label.offset_right = -160
	line_label.modulate.a = 0.0
	line_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line_label)

	trick_label = UI.make_label(trick_line, 20)
	trick_label.name = "BossTrick"
	trick_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.45))
	trick_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	trick_label.add_theme_constant_override("outline_size", 6)
	trick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	trick_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trick_label.position = Vector2(120, TRICK_TOP)
	trick_label.size = Vector2(size.x - 240, 60 if trick_line.count("\n") == 0 else 90)
	trick_label.modulate.a = 0.0
	trick_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trick_label.visible = trick_line != ""
	add_child(trick_label)

	var rank_parts: PackedStringArray = []
	for part in [BOSS_FX.rank_text(rank), BOSS_FX.title_text(motif)]:
		if part != "":
			rank_parts.append(part)
	rank_label = UI.make_label("　―　".join(rank_parts), 22)
	rank_label.name = "BossRank"
	rank_label.add_theme_color_override("font_color", BOSS_FX.color_of(motif).lerp(Color(1.0, 0.92, 0.75), 0.55))
	rank_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	rank_label.add_theme_constant_override("outline_size", 6)
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_label.position = Vector2(0, 198)
	rank_label.size = Vector2(size.x, 32)
	rank_label.modulate.a = 0.0
	rank_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rank_label.visible = not rank_parts.is_empty()
	add_child(rank_label)

	for i in names.size():
		var label:= UI.make_label(names[i], 24)
		label.add_theme_color_override("font_color", Color(0.8, 0.85, 0.95))
		label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
		label.add_theme_constant_override("outline_size", 6)
		label.position = Vector2(_member_x(i) - 120, 470)
		label.size = Vector2(240, 36)
		label.modulate.a = 0.0
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)
		mirror_labels.append(label)

	hint_label = UI.make_label(L.t(HINT_TEXT), 18)
	hint_label.name = "BossIntroHint"
	hint_label.add_theme_color_override("font_color", Color(0.92, 0.9, 0.84))
	hint_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	hint_label.add_theme_constant_override("outline_size", 5)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.position = Vector2(0, size.y - 64)
	hint_label.size = Vector2(size.x, 30)
	hint_label.modulate.a = 0.0
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint_label)
	if mode == "name":
		_switch_music()



func hold_at() -> float:
	return plate_at + 0.35 * maxf(Effects.speed, 0.1) * 2.2



func _hold() -> void:
	holding = true
	held_for = 0.0
	elapsed = maxf(elapsed, hold_at())
	_switch_music()


func _member_x(i: int) -> float:
	return 1280.0 * (i + 1) / (names.size() + 1)



func _switch_music() -> void:
	if music_done:
		return
	music_done = true
	if on_music.is_valid():
		on_music.call()



func _once(key: String, at: float) -> bool:
	if events_done.has(key) or elapsed < at * maxf(Effects.speed, 0.1):
		return false
	events_done[key] = true
	return true


func _sound(sound_name: String, pitch: float = 1.0) -> void:
	if host != null and host.has_method("_play_sound"):
		host._play_sound(sound_name, pitch)


func _shake(power: float) -> void:
	if host != null and host.get("fx") != null:
		host.fx.shake(power)


func _process(delta: float) -> void:
	var speed: float = maxf(Effects.speed, 0.1)

	if holding and not leaving:
		held_for += delta
		hint_label.modulate.a = 0.35 if held_for < CLICK_DELAY else 0.7 + 0.3 * sin(held_for * 3.0)
		return
	elapsed += delta
	if wait_for_click and not leaving and not holding and elapsed >= hold_at():
		elapsed = hold_at()
		_hold()
	if leaving:
		hint_label.modulate.a = 0.0

	if mode != "name" and not skipped:
		_cues(speed)

	if elapsed >= plate_at * 0.6:
		_switch_music()

	var plate_t:= elapsed - plate_at
	var fade_in:= 0.35 * speed
	name_label.modulate.a = clampf(plate_t / fade_in, 0.0, 1.0)
	line_label.modulate.a = clampf((plate_t - fade_in * 0.6) / fade_in, 0.0, 1.0)
	trick_label.modulate.a = clampf((plate_t - fade_in * 1.2) / fade_in, 0.0, 1.0)
	if rank_label != null:
		rank_label.modulate.a = clampf((plate_t + fade_in * 0.3) / fade_in, 0.0, 1.0)
	for i in mirror_labels.size():
		var at: float = (0.5 + 0.35 * i) * speed
		(mirror_labels[i] as Label).modulate.a = clampf((elapsed - at) / (0.3 * speed), 0.0, 1.0) * (1.0 - clampf(plate_t / fade_in, 0.0, 0.6))
	var out_t:= 0.3 * speed
	if elapsed > length - out_t and (leaving or not wait_for_click):
		modulate.a = clampf((length - elapsed) / out_t, 0.0, 1.0)
	queue_redraw()
	if elapsed >= length and (leaving or not wait_for_click):
		_finish()



func _land_at() -> float:
	if kind == "dragon" and not parts.is_empty() and mode == "full":
		return 1.4 + 0.45 * 2 + 0.4
	if kind == "serpent":
		return 1.3
	var start: float = 0.4 if mode == "short" else { "black_banner": 1.7, "kingdom": 2.0, "green_tide": 1.4, "dead_march": 1.3, "dragon": 1.5, "mirror": 1.8 }.get(kind, 1.5)
	return start + 0.6



func _cues(speed: float) -> void:

	if motif != "" and _once("land", _land_at()):
		_shake(14.0 if mode == "full" else 9.0)
		for one in BOSS_FX.SOUNDS.get(motif, []).slice(0, 2):
			_sound(one[0], one[1])
	match kind:
		"black_banner", "kingdom":

			for i in (6 if mode == "full" else 3):
				if _once("drum%d" % i, 0.15 + i * (0.4 if kind == "black_banner" else 0.3)):
					_sound("fx_bash", 0.6 if kind == "black_banner" else 0.8)
		"green_tide":
			if _once("rumble", 0.1):
				_shake(4.0)
			if mode == "full" and _once("horn", 1.0):
				_sound("buff", 0.6)
			if mode == "full" and _once("slam", 2.2):
				_sound("heavy_attack", 0.7)
				_shake(16.0)
		"dead_march":
			for i in (2 if mode == "full" else 1):
				if _once("bell%d" % i, 0.1 + i * 1.1):
					_sound("end_turn", 0.5)
		"dragon":
			if _once("crumble", 0.1):
				_sound("heavy_attack", 0.5)
				_shake(6.0)
			if mode == "full" and _once("roar", 1.3):
				_sound("defeat", 0.6)
				_shake(14.0)
		"mirror":
			if _once("mist", 0.2):
				_sound("debuff", 0.7)
		"serpent":
			for i in 3:
				if _once("quake%d" % i, 0.2 + i * 0.9):
					_sound("heavy_attack", 0.45)
					_shake(8.0 + i * 3.0)


func _gui_input(event: InputEvent) -> void:

	if event is InputEventMouseButton:
		accept_event()
		if UI.is_advance_press(event):
			advance()


func _unhandled_key_input(event: InputEvent) -> void:
	if UI.is_advance_press(event):
		get_viewport().set_input_as_handled()
		advance()



func advance() -> void:
	if not wait_for_click:
		_finish()
		return
	if leaving:
		return
	if not holding:
		skipped = true
		elapsed = maxf(elapsed, hold_at())
		_process(0.0)
		queue_redraw()
		return
	if held_for < CLICK_DELAY:
		return
	leaving = true
	elapsed = maxf(elapsed, length - 0.3 * maxf(Effects.speed, 0.1))


func _finish() -> void:
	if is_queued_for_deletion():
		return
	_switch_music()
	finished.emit()
	queue_free()




func _draw() -> void:
	var w:= size.x
	var h:= size.y
	var speed: float = maxf(Effects.speed, 0.1)
	var t:= elapsed / speed
	var colors: Array = SKIES.get(kind, [Color(0.1, 0.1, 0.12), Color(0.3, 0.3, 0.34)])
	var horizon:= h * 0.62

	for i in 12:
		var band:= float(i) / 12.0
		draw_rect(Rect2(0, horizon * band, w, horizon / 12.0 + 1), colors[0].lerp(colors[1], band))
	draw_rect(Rect2(0, horizon, w, h - horizon), colors[0].darkened(0.3))
	if mode != "name":

		var wide_shift:= Vector2(maxf((w - 1280.0) / 2.0, 0.0), 0.0)
		draw_set_transform(wide_shift)
		match kind:
			"black_banner":
				_draw_banners(t, horizon, Color(0.06, 0.05, 0.05), Color(0.2, 0.16, 0.12), false)
			"kingdom":
				_draw_banners(t, horizon, Color(0.2, 0.3, 0.6), Color(0.85, 0.7, 0.3), true)
				_draw_ranks(t, horizon)
			"green_tide":
				_draw_forest(t, horizon)
			"dead_march":
				_draw_fog(t, horizon)
			"dragon":
				_draw_shadow_sky(t, horizon)
			"mirror":
				_draw_fog(t, horizon)
				_draw_mirror_shades(t, horizon)
			"serpent":
				_draw_serpent(t, horizon)

		if motif != "" and kind != "serpent":
			var land:= _land_at()
			var appear:= clampf((t - (land - 0.6)) / 0.6, 0.0, 1.0)
			var big_one: bool = kind == "dragon" and not parts.is_empty() and mode == "full"
			var center:= Vector2(640, horizon - (130.0 if big_one else 100.0))
			var motif_r:= 250.0 if big_one else (175.0 if mode == "full" else 150.0)
			BOSS_FX.draw_motif(self, motif, center, motif_r, t, 0.8 * appear, BOSS_FX.color_of(motif), 0.3)
			var lt:= t - land
			if lt >= 0.0 and lt < 0.7:
				var col:= BOSS_FX.color_of(motif)
				for ring in 2:
					var f:= clampf((lt - ring * 0.12) / 0.55, 0.0, 1.0)
					draw_arc(center, motif_r * (0.6 + 1.3 * f), 0.0, TAU, 64, Color(col.r, col.g, col.b, 0.8 * (1.0 - f)), 6.0 - ring * 2.0, true)
		_draw_leader(t, horizon)
		draw_set_transform(Vector2.ZERO)

		var bars:= 58.0 * clampf(t / 0.4, 0.0, 1.0)
		draw_rect(Rect2(0, 0, w, bars), Color(0, 0, 0, 0.92))
		draw_rect(Rect2(0, h - bars, w, bars), Color(0, 0, 0, 0.92))

	var plate_t:= (elapsed - plate_at) / speed
	if plate_t > 0.0:
		var a:= clampf(plate_t / 0.35, 0.0, 1.0) * 0.75
		draw_rect(Rect2(0, 230, w, 170), Color(0, 0, 0, a))

		if trick_line != "":
			draw_rect(Rect2(0, 400, w, 52 if trick_line.count("\n") == 0 else 84), Color(0, 0, 0, a * 0.8))
		draw_line(Vector2(w * 0.2, 232), Vector2(w * 0.8, 232), Color(0.85, 0.7, 0.4, a), 2.0)
		draw_line(Vector2(w * 0.2, 398), Vector2(w * 0.8, 398), Color(0.85, 0.7, 0.4, a), 2.0)

		if rank_label != null and rank_label.visible:
			draw_rect(Rect2(w * 0.25, 198, w * 0.5, 32), Color(0, 0, 0, a * 0.7))
		if mode != "name" and plate_t < 0.3:
			draw_rect(Rect2(0, 0, w, h), Color(1.0, 0.97, 0.88, 0.32 * (1.0 - plate_t / 0.3)))
		var sweep:= (plate_t - 0.15) / 0.6
		if sweep > 0.0 and sweep < 1.0:
			var sx:= lerpf(-160.0, w + 160.0, sweep)
			draw_colored_polygon(PackedVector2Array([Vector2(sx, 232), Vector2(sx + 70, 232), Vector2(sx + 10, 398), Vector2(sx - 60, 398)]),
				Color(1.0, 0.9, 0.6, 0.16 * sin(sweep * PI)))

	if not holding and not leaving:
		draw_string(get_theme_default_font(), Vector2(w - 260, h - 20), L.t("intro.skip"), HORIZONTAL_ALIGNMENT_RIGHT, 240, 14, Color(1, 1, 1, 0.45))



func _draw_banners(t: float, horizon: float, cloth: Color, trim: Color, neat: bool) -> void:
	var count:= 9
	for i in count:
		var appear:= 0.2 + i * (0.12 if neat else 0.22)
		if mode == "short":
			appear = 0.1 + i * 0.08
		var k:= clampf((t - appear) / 0.3, 0.0, 1.0)
		if k <= 0.0:
			continue
		var x:= 1280.0 * (i + 1) / (count + 1)
		var tall:= 150.0 if neat else 120.0 + 30.0 * sin(i * 1.7)
		var top:= horizon - tall * k
		draw_line(Vector2(x, horizon), Vector2(x, top), Color(0.25, 0.2, 0.15), 4.0)
		var wave:= sin(t * 3.0 + i) * 6.0
		var flag:= PackedVector2Array([Vector2(x, top), Vector2(x + 46, top + 6 + wave), Vector2(x + 44, top + 40 + wave), Vector2(x, top + 34)])
		draw_colored_polygon(flag, cloth)
		draw_polyline(flag + PackedVector2Array([flag[0]]), trim, 2.0)



func _draw_ranks(t: float, horizon: float) -> void:
	var part:= clampf((t - 1.6) / 0.8, 0.0, 1.0) * 220.0
	for side in [-1, 1]:
		for i in 7:
			var x: float = 640.0 + side * (40.0 + i * 34.0 + part)
			draw_rect(Rect2(x - 10, horizon + 6, 20, 46), Color(0.16, 0.2, 0.32))
			draw_circle(Vector2(x, horizon + 2), 9.0, Color(0.6, 0.62, 0.68))



func _draw_forest(t: float, horizon: float) -> void:
	for i in 14:
		var x:= i * 96.0 + 20.0
		var sway:= sin(t * 9.0 + i) * (6.0 if t < 2.4 else 2.0)
		var tree:= PackedVector2Array([Vector2(x - 40, horizon), Vector2(x + sway, horizon - 170 - (i % 3) * 30), Vector2(x + 40, horizon)])
		draw_colored_polygon(tree, Color(0.05, 0.1, 0.06))
	var count:= int(clampf((t - 0.3) / 0.12, 0.0, 16.0))
	for i in count:
		var x:= 80.0 + fmod(i * 173.0, 1120.0)
		var y:= horizon + 20 + (i % 4) * 14
		draw_circle(Vector2(x, y), 16.0, Color(0.03, 0.05, 0.03))
		draw_circle(Vector2(x - 5, y - 3), 2.5, Color(0.95, 0.75, 0.2))
		draw_circle(Vector2(x + 5, y - 3), 2.5, Color(0.95, 0.75, 0.2))



func _draw_fog(t: float, horizon: float) -> void:
	for i in 5:
		var x:= fmod(t * (40.0 + i * 15.0) + i * 260.0, 1600.0) - 300.0
		draw_rect(Rect2(x, horizon - 30 + i * 16, 520, 40), Color(0.8, 0.85, 0.9, 0.08))
	if kind == "dead_march" and mode == "full":
		for i in 10:
			var k:= clampf((t - 0.6 - i * 0.08) / 0.5, 0.0, 1.0)
			if k <= 0.0:
				continue
			var x:= 90.0 + i * 118.0
			var base:= horizon + 60 + (i % 3) * 30
			draw_line(Vector2(x, base), Vector2(x + 6, base - 50 * k), Color(0.75, 0.72, 0.62), 5.0)
			for f in 3:
				draw_line(Vector2(x + 6, base - 50 * k), Vector2(x + 6 + (f - 1) * 8, base - 50 * k - 14 * k), Color(0.75, 0.72, 0.62), 3.0)



func _draw_shadow_sky(t: float, horizon: float) -> void:

	var hills:= PackedVector2Array([Vector2(0, horizon), Vector2(180, horizon - 160), Vector2(380, horizon - 80), Vector2(640, horizon - 260),
		Vector2(900, horizon - 110), Vector2(1100, horizon - 190), Vector2(1280, horizon - 60), Vector2(1280, horizon)])
	draw_colored_polygon(hills, Color(0.14, 0.1, 0.09))
	var dark:= clampf((t - 0.4) / 1.2, 0.0, 1.0) * (0.55 if mode == "full" else 0.3)
	draw_rect(Rect2(0, 0, 1280, horizon), Color(0, 0, 0, dark))



func _draw_mirror_shades(t: float, horizon: float) -> void:
	for i in names.size():
		var k:= clampf((t - 0.5 - 0.35 * i) / 0.3, 0.0, 1.0)
		if k <= 0.0:
			continue
		var x:= _member_x(i)
		draw_rect(Rect2(x - 18, horizon - 90, 36, 90), Color(0.5, 0.55, 0.65, 0.45 * k))
		draw_circle(Vector2(x, horizon - 104), 16.0, Color(0.5, 0.55, 0.65, 0.45 * k))



func _draw_serpent(t: float, horizon: float) -> void:
	var rise:= clampf((t - 0.3) / 1.0, 0.0, 1.0)
	var points:= PackedVector2Array()
	for i in 65:
		var x:= i * 20.0
		points.append(Vector2(x, horizon + 40 - rise * (60 + 50 * sin(x / 160.0 - t * 2.2))))
	var body:= points.duplicate()
	body.append(Vector2(1280, 720))
	body.append(Vector2(0, 720))
	draw_colored_polygon(body, Color(0.2, 0.23, 0.17))

	draw_polyline(points, Color(0.92, 0.66, 0.38, 0.9 * rise), 3.0)

	for row in 3:
		for i in 22:
			var x:= fmod(i * 64.0 + t * 260.0 + row * 32.0, 1344.0) - 32.0
			var y:= horizon + 70 + row * 40 - rise * (30 + 40 * sin(x / 160.0 - t * 2.2))
			draw_arc(Vector2(x, y), 22.0, PI * 0.1, PI * 0.9, 8, Color(0.09, 0.09, 0.07, 0.8 * rise), 3.0)



func _draw_leader(t: float, horizon: float) -> void:
	if kind == "dragon" and not parts.is_empty() and mode == "full":
		for i in parts.size():
			var k:= clampf((t - 1.4 - i * 0.45) / 0.4, 0.0, 1.0)
			if k <= 0.0:
				continue
			var tex: Texture2D = parts[i]
			var scale:= 300.0 / maxf(tex.get_height(), 1.0)
			var tex_size:= tex.get_size() * scale
			var x: float = [880.0, 640.0, 400.0][i]
			draw_texture_rect(tex, Rect2(Vector2(x - tex_size.x / 2, horizon + 40 - tex_size.y), tex_size), false, Color(1, 1, 1, k))
		return
	if leader_texture == null or kind == "serpent":
		return
	var start: float = 0.4 if mode == "short" else { "black_banner": 1.7, "kingdom": 2.0, "green_tide": 1.4, "dead_march": 1.3, "dragon": 1.5, "mirror": 1.8 }.get(kind, 1.5)
	var k:= clampf((t - start) / 0.6, 0.0, 1.0)
	if k <= 0.0:
		return
	var scale:= 300.0 / maxf(leader_texture.get_height(), 1.0)
	var tex_size:= leader_texture.get_size() * scale
	var y:= horizon + 50 - tex_size.y
	var tint:= Color(1, 1, 1, k)
	match kind:
		"dead_march":

			y += (1.0 - k) * 140.0
		"black_banner", "kingdom":

			var grow:= 0.7 + 0.3 * k
			tex_size *= grow
			y = horizon + 50 - tex_size.y
	draw_texture_rect(leader_texture, Rect2(Vector2(640 - tex_size.x / 2, y), tex_size), false, tint)

	if kind == "dead_march" and mode == "full" and t > start + 0.7:
		var glow:= clampf((t - start - 0.7) / 0.3, 0.0, 1.0)
		draw_circle(Vector2(640 - 14, y + tex_size.y * 0.2), 5.0, Color(0.5, 0.9, 1.0, glow))
		draw_circle(Vector2(640 + 14, y + tex_size.y * 0.2), 5.0, Color(0.5, 0.9, 1.0, glow))
