extends Control

















const MOTIFS:= {
	"bb_scout_chief": "scout", "bb_bannerman": "banner", "bb_captain": "captain",
	"gs_wolf_master": "wolf", "gs_warchief": "warchief", "gs_warlord": "warlord",
	"ud_bell_ringer": "bell", "ud_acolyte": "acolyte", "ud_king": "king",
	"dr_priest": "priest", "dr_wyvern": "wyvern", "dr_body": "dragon", "dr_head": "dragon", "dr_tail": "dragon",
	"kg_marshal": "marshal", "sp_core": "heart",
}

const COLORS:= {
	"scout": Color(0.9, 0.38, 0.25), "banner": Color(0.9, 0.24, 0.2), "captain": Color(1.0, 0.42, 0.25),
	"wolf": Color(1.0, 0.82, 0.25), "warchief": Color(0.95, 0.4, 0.2), "warlord": Color(0.75, 0.95, 0.35),
	"bell": Color(0.72, 0.86, 0.98), "acolyte": Color(0.72, 0.42, 1.0), "king": Color(0.55, 0.95, 1.0),
	"priest": Color(1.0, 0.55, 0.2), "wyvern": Color(1.0, 0.72, 0.36), "dragon": Color(1.0, 0.45, 0.15),
	"marshal": Color(1.0, 0.85, 0.4), "mirror": Color(0.78, 0.86, 1.0), "heart": Color(1.0, 0.3, 0.35),
	"serpent": Color(0.98, 0.66, 0.2),
}

const SOUNDS:= {
	"scout": [["fx_arrow_rain", 0.75, 0.0], ["fx_bow", 0.6, 0.12]],
	"banner": [["fx_rally", 0.6, 0.0], ["fx_sweep", 0.55, 0.1]],
	"captain": [["fx_rally", 0.5, 0.0], ["heavy_attack", 0.7, 0.1], ["fx_slash", 0.6, 0.18]],
	"wolf": [["fx_weaken", 1.5, 0.0], ["fx_slash", 1.2, 0.1]],
	"warchief": [["heavy_attack", 0.65, 0.0], ["fx_bash", 0.6, 0.08]],
	"warlord": [["heavy_attack", 0.5, 0.0], ["fx_bash", 0.45, 0.1], ["fx_blast", 0.5, 0.2]],
	"bell": [["end_turn", 0.45, 0.0], ["end_turn", 0.38, 0.35]],
	"acolyte": [["debuff", 0.6, 0.0], ["fx_weaken", 0.7, 0.12]],
	"king": [["debuff", 0.45, 0.0], ["end_turn", 0.4, 0.15]],
	"priest": [["fx_blast", 0.7, 0.0], ["fx_keg", 0.6, 0.1]],
	"wyvern": [["fx_sweep", 0.6, 0.0], ["fx_sweep", 0.5, 0.15]],
	"dragon": [["defeat", 0.55, 0.0], ["fx_blast", 0.5, 0.12]],
	"marshal": [["fx_rally", 0.8, 0.0], ["fx_thrust", 0.6, 0.12]],
	"mirror": [["debuff", 0.9, 0.0], ["fx_guard", 1.3, 0.1]],
	"heart": [["hurt", 0.4, 0.0]],
}

const AURA_IDLE:= 0.26
const AURA_CHARGE:= 0.62
const AURA_ANGRY:= 0.4

const FINALE_BIG:= 1.5
const FINALE_SMALL:= 1.1
const FINALE_SLOW_SCALE:= 0.35
const FINALE_SLOW_SECONDS:= 0.45

const PHASE_SECONDS:= 1.0

const HEART_SLOW:= 1.3
const HEART_FAST:= 0.62
const HEART_SWELL:= 0.08

var battle: Control

var back: Control

var auras:= {}

var phased:= {}

var wound:= {}

var shapes: Array = []
var time:= 0.0

var finale_state:= {}

var heart_beat:= 0.0
var heart_level:= 0.0
var heart_reset:= false

static var log_names: Array = []



static func attach(host: Control) -> Control:
	if not Effects.card_fx_on() or host == null:
		return null
	var contract: Dictionary = host.contract
	if not (contract.get("boss", "") in ["van", "mid", "final"] or contract.get("gate", "") in ["kingdom", "mirror", "serpent"]):
		return null
	var layer: Control = load("res://scripts/boss_fx.gd").new()
	layer.battle = host
	host.add_child(layer)
	return layer



static func motif_for(enemy: Enemy, contract: Dictionary) -> String:
	if enemy == null:
		return ""
	if enemy.type_id == "sp_core":
		return "heart"
	if not enemy.is_leader:

		return "dragon" if enemy.type_id == "dr_head" and contract.get("boss", "") == "final" else ""
	match contract.get("gate", ""):
		"kingdom":
			return "marshal"
		"mirror":
			return "mirror"
		"serpent":
			return ""
	return MOTIFS.get(enemy.type_id, "")



static func intro_motif(kind: String, leader_type: String, gate: String) -> String:
	if gate == "kingdom":
		return "marshal"
	if gate == "mirror":
		return "mirror"
	if gate == "serpent":
		return "serpent"
	if kind == "dragon" and leader_type == "dr_body":
		return "dragon"
	return MOTIFS.get(leader_type, "")


static func title_text(motif: String) -> String:
	return L.t("bossfx.title." + motif) if motif != "" else ""


static func rank_text(rank: String) -> String:
	if rank in ["van", "mid", "final"]:
		return L.t("calamity.kind." + rank)
	return L.t("bossfx.rank.gate") if rank == "gate" else ""


static func color_of(motif: String) -> Color:
	return COLORS.get(motif, Color(1.0, 0.8, 0.5))


func _ready() -> void:
	name = "BossFx"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 46
	back = Control.new()
	back.name = "BossFxBack"
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.draw.connect(_draw_back)
	battle.add_child(back)
	var content: Control = battle.get("content")
	if content != null and content.get_parent() == battle:
		battle.move_child(back, content.get_index())


func _exit_tree() -> void:
	_end_slow()
	if is_instance_valid(back):
		back.queue_free()



static func _t(seconds: float) -> float:
	return Effects.t(seconds)


func _note(fx_name: String) -> void:
	log_names.append(fx_name)
	if log_names.size() > 30:
		log_names.pop_front()


func _sound(sound_name: String, pitch: float, delay: float = 0.0) -> void:
	var fx: Effects = battle.get("fx")
	if fx != null:
		fx.sound(sound_name, pitch, _t(delay))


func _play_motif_sounds(motif: String) -> void:
	for one in SOUNDS.get(motif, []):
		_sound(one[0], one[1], one[2])


func _shake(power: float, seconds: float = 0.25) -> void:
	var fx: Effects = battle.get("fx")
	if fx != null:
		fx.shake(power, seconds)


func _add(shape: Dictionary) -> void:
	shape["age"] = -_t(float(shape.get("delay", 0.0)))
	shape["life"] = _t(float(shape.get("life", 0.6)))
	shapes.append(shape)


func _view(enemy: Enemy) -> CombatantView:
	if enemy == null or not battle.enemies.has(enemy):
		return null
	var view: CombatantView = battle._view_of(enemy)
	return view if is_instance_valid(view) and view.body != null else null



func _merc_area() -> Rect2:
	var area:= Rect2()
	for merc in battle._living_mercs():
		var view: CombatantView = battle._view_of(merc)
		if view == null or not is_instance_valid(view) or view.body == null:
			continue
		var rect: Rect2 = view.body.get_global_rect()
		area = rect if area.size == Vector2.ZERO else area.merge(rect)
	if area.size == Vector2.ZERO:
		area = Rect2(size.x * 0.1, size.y * 0.3, size.x * 0.35, size.y * 0.35)
	return area




func _process(delta: float) -> void:
	time += delta
	if not Effects.card_fx_on():
		return
	_tick_auras()
	_tick_phase()
	_tick_heart(delta)
	for i in range(shapes.size() - 1, -1, -1):
		shapes[i]["age"] += delta
		if shapes[i]["age"] >= shapes[i]["life"]:
			shapes.remove_at(i)
	if not finale_state.is_empty():
		_tick_finale(delta)
	# 動く物があるあいだだけ描き直す（ずっと描き直すと重い。1/2）。最後の1回は、消えた跡を消すため
	var busy:= not shapes.is_empty() or not finale_state.is_empty()
	if busy or was_busy:
		queue_redraw()
		if is_instance_valid(back):
			back.queue_redraw()
	was_busy = busy


var was_busy:= false
const AURA_SHOW:= 1.2


# ボスの後ろの光：ため始めた・怒った などの変わり目だけ動いて、あとは止まった絵で残す
func _aura_moves(aura: Control, enemy: Enemy) -> bool:
	if String(aura.get_meta("motif", "")) == "heart" or float(aura.get_meta("fade", 1.0)) < 1.0:
		return true
	var state:= "%s%s" % [enemy.winding() or wound.has(enemy), phased.has(enemy)]
	if state != String(aura.get_meta("state", "")):
		aura.set_meta("state", state)
		aura.set_meta("until", time + AURA_SHOW)
	return time < float(aura.get_meta("until", 0.0))



func _tick_auras() -> void:
	for enemy in battle.enemies:
		if auras.has(enemy) or enemy.is_dead():
			continue
		var motif:= motif_for(enemy, battle.contract)
		if motif == "" or (motif == "dragon" and enemy.type_id != "dr_body"):
			continue
		var view:= _view(enemy)
		if view == null:
			continue
		var aura:= Control.new()
		aura.name = "BossAura"
		aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
		aura.show_behind_parent = true
		aura.set_meta("motif", motif)
		aura.set_meta("fade", 1.0)
		aura.draw.connect(_draw_aura.bind(aura, enemy))
		view.body.add_child(aura)
		auras[enemy] = aura
	for enemy in auras.keys():
		var aura: Control = auras[enemy]
		if not is_instance_valid(aura):
			auras.erase(enemy)
			continue
		if enemy.is_dead() or not battle.enemies.has(enemy):
			var fade: float = aura.get_meta("fade", 1.0) - get_process_delta_time() / maxf(_t(0.6), 0.05)
			aura.set_meta("fade", fade)
			if fade <= 0.0:
				aura.queue_free()
				auras.erase(enemy)
				continue
		if _aura_moves(aura, enemy):
			aura.queue_redraw()



func _draw_aura(aura: Control, enemy: Enemy) -> void:
	var body:= aura.get_parent() as Control
	if body == null:
		return
	var motif: String = aura.get_meta("motif", "")
	var c:= body.size / 2.0
	var r:= maxf(body.size.x, body.size.y) * 0.42
	var charging: bool = not enemy.is_dead() and (enemy.winding() or wound.has(enemy))
	var angry: bool = phased.has(enemy)
	var a:= AURA_IDLE
	var heat:= 0.0
	if angry:
		a = AURA_ANGRY
		heat = 0.45
	if charging:
		a = AURA_CHARGE + 0.12 * sin(time * 7.0)
		heat = 1.0
	if motif == "heart":
		a = 0.3 + 0.5 * heart_level
		heat = heart_level
	a *= float(aura.get_meta("fade", 1.0))
	var speed:= 1.0 + (0.8 if angry else 0.0) + (1.2 if charging else 0.0)
	draw_motif(aura, motif, c, r, time * speed, a, color_of(motif), heat)

	if charging:
		var col:= color_of(motif)
		for i in 12:
			var f:= fmod(time * 0.9 + i / 12.0, 1.0)
			var dir:= Vector2.RIGHT.rotated(TAU * i / 12.0 + 0.3 * sin(i))
			var at:= c + dir * r * (1.7 - 1.15 * f)
			aura.draw_circle(at, 3.5 + 2.0 * f, Color(col.r, col.g, col.b, 0.8 * f))
			aura.draw_line(at, at + dir * 14.0, Color(col.r, col.g, col.b, 0.35 * f), 2.0, true)





static func draw_motif(ci: CanvasItem, motif: String, c: Vector2, r: float, t: float, a: float, col: Color, heat: float = 0.0) -> void:
	if a <= 0.01 or motif == "":
		return
	a = clampf(a, 0.0, 1.0)
	var glow:= Color(col.r, col.g, col.b, a)
	var dark:= Color(0.05, 0.04, 0.04, minf(a * 1.6, 0.85))

	var back_col:= col.lerp(Color(1.0, 0.2, 0.12), heat * 0.5)
	for i in 4:
		ci.draw_circle(c, r * (0.5 + i * 0.17), Color(back_col.r, back_col.g, back_col.b, a * (0.05 + 0.05 * heat)))
	match motif:
		"scout":
			for s in [-1.0, 1.0]:
				var base: Vector2 = c + Vector2(s * r * 0.75, r * 0.95)
				var tip: Vector2 = c + Vector2(-s * r * 0.6, -r * 1.1)
				ci.draw_line(base, tip, Color(0.35, 0.26, 0.18, a), 4.0, true)
				var p0: Vector2 = tip.lerp(base, 0.06)
				var p2: Vector2 = tip.lerp(base, 0.24)
				var p1: Vector2 = p0.lerp(p2, 0.4) + Vector2(s * r * 0.45, sin(t * 6.0 + s) * r * 0.07)
				ci.draw_colored_polygon(PackedVector2Array([p0, p1, p2]), dark)
				ci.draw_polyline(PackedVector2Array([p0, p1, p2]), glow, 2.0, true)
				ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, -12), tip + Vector2(-5, 2), tip + Vector2(5, 2)]), Color(0.8, 0.82, 0.86, a))
		"banner", "captain":
			var pole_x:= c.x + r * (0.6 if motif == "banner" else 0.85)
			var top:= c.y - r * 1.15
			ci.draw_line(Vector2(pole_x, c.y + r), Vector2(pole_x, top - 10), Color(0.3, 0.22, 0.15, a), 5.0, true)
			var w:= r * (1.15 if motif == "banner" else 0.8)
			var h:= r * (0.85 if motif == "banner" else 0.6)
			var upper:= PackedVector2Array()
			var lower:= PackedVector2Array()
			for i in 9:
				var f:= i / 8.0
				var wave:= sin(t * 3.0 - i * 0.7) * r * 0.06 * f
				upper.append(Vector2(pole_x - w * f, top + wave))
				lower.append(Vector2(pole_x - w * f, top + h + wave))
			var cloth:= PackedVector2Array(upper)

			cloth.append(Vector2(pole_x - w * 0.82, top + h * 0.5 + sin(t * 3.0 - 5.6) * r * 0.05))
			lower.reverse()
			cloth.append_array(lower)
			ci.draw_colored_polygon(cloth, dark)
			ci.draw_polyline(cloth + PackedVector2Array([cloth[0]]), glow, 2.5, true)

			ci.draw_line(Vector2(pole_x - w * 0.15, top + h * 0.15), Vector2(pole_x - w * 0.6, top + h * 0.85), Color(0.75, 0.12, 0.1, a), 6.0, true)
			if motif == "captain":

				for s in [-1.0, 1.0]:
					var hilt: Vector2 = c + Vector2(s * r * 0.75, r * 0.85)
					var point: Vector2 = c + Vector2(-s * r * 0.7, -r * 0.95)
					ci.draw_line(hilt, point, Color(0.8, 0.84, 0.92, a), 7.0, true)
					ci.draw_line(hilt, point, Color(1, 1, 1, a * 0.6), 2.0, true)
					var guard_at: Vector2 = hilt.lerp(point, 0.12)
					var across: Vector2 = (point - hilt).normalized().orthogonal() * r * 0.16
					ci.draw_line(guard_at - across, guard_at + across, glow, 5.0, true)
		"wolf":
			for i in 5:
				var x:= c.x + (i - 2) * r * 0.42
				ci.draw_circle(Vector2(x, c.y + r * 0.6 + (i % 2) * 10.0), r * 0.38, Color(0.02, 0.04, 0.02, a * 0.5))
			var eyes:= [Vector2(-1.05, -0.35), Vector2(1.0, -0.15), Vector2(-0.8, 0.5), Vector2(0.9, 0.62), Vector2(0.0, -1.0)]
			for i in eyes.size():
				var blink:= clampf(sin(t * 1.3 + i * 2.1) * 4.0 + 3.0, 0.0, 1.0)
				var at: Vector2 = c + eyes[i] * r
				for s in [-1.0, 1.0]:
					var e: Vector2 = at + Vector2(s * 9.0, 0)
					var almond:= PackedVector2Array([e + Vector2(-6, 1), e + Vector2(0, -3.0 * blink), e + Vector2(6, -1), e + Vector2(0, 2.5 * blink)])
					if blink > 0.1:
						ci.draw_circle(e, 8.0, Color(col.r, col.g, col.b, a * 0.25))
						ci.draw_colored_polygon(almond, Color(col.r, col.g, col.b, a * 1.4))
		"warchief", "warlord":
			var bone:= Color(0.9, 0.86, 0.72, a)
			if motif == "warlord":

				for s in [-1.0, 1.0]:
					var pts:= PackedVector2Array()
					for i in 12:
						var f:= i / 11.0
						pts.append(c + Vector2(s * r * (0.25 + 1.0 * f), -r * (0.55 + 0.7 * f * f) + r * 0.25 * sin(f * PI)))
					for i in pts.size() - 1:
						ci.draw_line(pts[i], pts[i + 1], bone, 14.0 * (1.0 - i / 12.0) + 2.0, true)

				for i in 5:
					var from:= c + Vector2((i - 2) * r * 0.3, r * 0.95)
					var pts2:= PackedVector2Array([from])
					for k in 4:
						pts2.append(pts2[-1] + Vector2((i - 2) * r * 0.18 + sin(i * 3.0 + k) * 12.0, 6.0 + k * 2.0))
					ci.draw_polyline(pts2, Color(col.r, col.g, col.b, a * 0.8), 2.5, true)
			else:

				for s in [-1.0, 1.0]:
					var pts:= PackedVector2Array()
					for i in 10:
						var f:= i / 9.0
						pts.append(c + Vector2(s * r * (0.95 - 0.35 * f), r * (0.9 - 1.5 * f)) + Vector2(s * r * 0.25 * sin(f * PI), 0))
					for i in pts.size() - 1:
						ci.draw_line(pts[i], pts[i + 1], bone, 12.0 * (1.0 - i / 10.0) + 2.0, true)
				for i in 3:
					var y:= c.y - r * 0.85 + i * 16.0
					ci.draw_line(Vector2(c.x - r * 0.55, y), Vector2(c.x + r * 0.55, y - 20.0), Color(0.8, 0.15, 0.1, a), 6.0, true)
		"bell":
			var hang:= c + Vector2(0, -r * 1.25)
			var swing:= sin(t * 2.0) * 0.28
			var shape:= [Vector2(-0.16, 0.0), Vector2(0.16, 0.0), Vector2(0.22, 0.28), Vector2(0.36, 0.5), Vector2(-0.36, 0.5), Vector2(-0.22, 0.28)]
			var pts:= PackedVector2Array()
			for p: Vector2 in shape:
				pts.append(hang + (p * r).rotated(swing))
			ci.draw_line(hang + Vector2(0, -20), hang, Color(0.4, 0.35, 0.3, a), 3.0)
			ci.draw_colored_polygon(pts, Color(0.18, 0.2, 0.22, minf(a * 1.8, 0.9)))
			ci.draw_polyline(pts + PackedVector2Array([pts[0]]), glow, 2.5, true)

			for k in 2:
				var f:= fmod(t * 0.5 + k * 0.5, 1.0)
				ci.draw_arc(hang + Vector2(0, r * 0.3), r * (0.3 + 1.4 * f), 0.0, TAU, 40, Color(col.r, col.g, col.b, a * (1.0 - f) * 0.9), 2.5, true)
		"acolyte":
			ci.draw_arc(c, r * 1.05, 0.0, TAU, 56, glow, 2.5, true)
			ci.draw_arc(c, r * 0.9, 0.0, TAU, 56, Color(col.r, col.g, col.b, a * 0.6), 1.5, true)
			var star:= PackedVector2Array()
			for i in 5:
				star.append(c + Vector2.UP.rotated(t * 0.4 + TAU * (i * 2 % 5) / 5.0) * r * 0.9)
			star.append(star[0])
			ci.draw_polyline(star, Color(col.r, col.g, col.b, a * 0.8), 2.0, true)
			for i in 16:
				var d:= Vector2.RIGHT.rotated(-t * 0.25 + TAU * i / 16.0)
				ci.draw_line(c + d * r * 0.92, c + d * r * 1.03, glow, 3.0)
		"king":

			var crown_c:= c + Vector2(0, -r * 1.1)
			var crown:= PackedVector2Array()
			for i in 9:
				var f:= i / 8.0
				crown.append(crown_c + Vector2((f - 0.5) * r * 0.9, -(r * 0.28 if i % 2 == 0 else r * 0.08)))
			crown.append(crown_c + Vector2(r * 0.45, r * 0.12))
			crown.append(crown_c + Vector2(-r * 0.45, r * 0.12))
			ci.draw_colored_polygon(crown, Color(col.r, col.g, col.b, a * 0.35))
			ci.draw_polyline(crown + PackedVector2Array([crown[0]]), glow, 2.5, true)
			for i in 6:
				var ang:= t * 0.9 + TAU * i / 6.0
				for k in 4:
					var at:= c + Vector2(cos(ang - k * 0.12) * r * 1.1, sin(ang - k * 0.12) * r * 0.5)
					ci.draw_circle(at, 6.0 - k * 1.2, Color(col.r, col.g, col.b, a * (1.0 - k * 0.25)))
		"priest":
			ci.draw_arc(c, r * 0.95, 0.0, TAU, 48, glow, 2.5, true)
			var tri:= PackedVector2Array()
			for i in 3:
				tri.append(c + Vector2.DOWN.rotated(TAU * i / 3.0 + t * 0.2) * r * 0.95)
			tri.append(tri[0])
			ci.draw_polyline(tri, Color(col.r, col.g, col.b, a * 0.8), 2.0, true)
			for i in 10:
				var d:= Vector2.RIGHT.rotated(TAU * i / 10.0 + t * 0.15)
				var len:= r * (0.25 + 0.12 * sin(t * 9.0 + i * 1.7))
				var base:= c + d * r * 0.95
				ci.draw_colored_polygon(PackedVector2Array([base + d.orthogonal() * 9.0, base + d * len, base - d.orthogonal() * 9.0]),
					Color(1.0, 0.45 + 0.2 * sin(t * 7.0 + i), 0.1, a))
		"wyvern", "dragon":
			var flap:= sin(t * (2.2 if motif == "wyvern" else 1.2)) * 0.22
			var span:= r * (1.25 if motif == "wyvern" else 1.6)
			for s in [-1.0, 1.0]:
				var shoulder: Vector2 = c + Vector2(s * r * 0.12, -r * 0.35)
				var tips:= PackedVector2Array()
				for k in 4:
					tips.append(shoulder + Vector2(s * span * (0.55 + k * 0.17), -span * (0.75 - k * 0.22) * (1.0 - flap)))
				var wing:= PackedVector2Array([shoulder])

				for k in 4:
					wing.append(tips[k])
					if k < 3:
						wing.append(((tips[k] + tips[k + 1]) * 0.5).lerp(shoulder, 0.28))
				wing.append(shoulder.lerp(tips[3], 0.45) + Vector2(0, r * 0.25))
				wing.append(shoulder + Vector2(0, r * 0.3))
				ci.draw_colored_polygon(wing, Color(0.12, 0.07, 0.06, minf(a * 1.6, 0.85)))
				for k in 4:
					ci.draw_line(shoulder, tips[k], Color(col.r, col.g, col.b, a * 0.9), 2.0, true)
			if motif == "dragon":

				for i in 16:
					var x:= c.x + (fmod(i * 0.618, 1.0) - 0.5) * r * 2.4
					var y:= c.y + r - fmod(t * (50.0 + (i % 3) * 18.0) + i * 41.0, r * 2.4)
					ci.draw_circle(Vector2(x + sin(t * 2.0 + i) * 6.0, y), 2.5 + (i % 3), Color(1.0, 0.55 + 0.1 * (i % 3), 0.15, a))
		"marshal":
			for i in 14:
				var d:= Vector2.RIGHT.rotated(TAU * i / 14.0 + t * 0.1)
				ci.draw_line(c + d * r * 0.75, c + d * r * (1.25 + 0.08 * sin(t * 3.0 + i)), Color(col.r, col.g, col.b, a * 0.7), 3.0, true)
			var flag:= Rect2(c.x - r * 0.95, c.y - r * 1.15, r * 0.5, r * 0.7)
			ci.draw_line(Vector2(flag.position.x, flag.position.y), Vector2(flag.position.x, c.y + r), Color(0.4, 0.32, 0.2, a), 4.0)
			ci.draw_rect(flag, Color(0.18, 0.27, 0.6, minf(a * 1.6, 0.85)))
			ci.draw_rect(flag, glow, false, 2.0)
		"mirror":
			for i in 7:
				var ang:= t * 0.6 + TAU * i / 7.0
				var at:= c + Vector2(cos(ang) * r * 1.1, sin(ang) * r * 0.75)
				var s:= 10.0 + 4.0 * sin(t * 3.0 + i)
				var dia:= PackedVector2Array([at + Vector2(0, -s * 1.6), at + Vector2(s, 0), at + Vector2(0, s * 1.6), at + Vector2(-s, 0)])
				ci.draw_colored_polygon(dia, Color(col.r, col.g, col.b, a * 0.45))
				ci.draw_polyline(dia + PackedVector2Array([dia[0]]), glow, 1.5, true)
		"heart":

			for i in 3:
				ci.draw_circle(c, r * (0.75 + 0.25 * heat + i * 0.2), Color(0.85, 0.08, 0.12, 0.1 + 0.16 * heat))
			for i in 8:
				var d:= Vector2.RIGHT.rotated(TAU * i / 8.0 + 0.2)
				var pts:= PackedVector2Array()
				for k in 6:
					pts.append(c + d * r * (0.55 + k * 0.17) + d.orthogonal() * sin(k * 1.3 + i) * 8.0)
				ci.draw_polyline(pts, Color(0.75, 0.08, 0.12, a * 0.9), 4.0 - heat, true)
		"serpent":
			for i in 3:
				ci.draw_arc(c, r * (0.8 + i * 0.25), PI * 0.1, PI * 0.9, 24, Color(col.r, col.g, col.b, a * 0.6), 3.0, true)

	if heat > 0.0:
		var pulse:= 0.5 + 0.5 * sin(t * 6.0)
		ci.draw_arc(c, r * (1.15 + 0.08 * pulse), 0.0, TAU, 48, Color(1.0, 0.25, 0.15, a * heat * 0.5 * pulse), 3.0, true)




func _tick_phase() -> void:
	if battle.battle_over:
		return
	for enemy in battle.enemies:
		if phased.has(enemy) or enemy.is_dead() or enemy.hp * 2 >= enemy.max_hp:
			continue
		var motif:= motif_for(enemy, battle.contract)
		if motif == "" or motif == "heart" or (motif == "dragon" and enemy.type_id != "dr_body"):
			continue
		phased[enemy] = true
		_phase(enemy, motif)


func _phase(enemy: Enemy, motif: String) -> void:
	var view:= _view(enemy)
	if view == null:
		return
	_note("phase:" + motif)
	var rect: Rect2 = view.body.get_global_rect()
	var col:= color_of(motif)
	var big: bool = battle.contract.get("boss", "") == "final" or battle.contract.get("gate", "") != ""

	if Effects.speed > 0.25:
		_add({ "kind": "spot", "front": true, "rect": rect, "life": PHASE_SECONDS * (1.2 if big else 1.0), "alpha": 0.5 if big else 0.4 })
		_add({ "kind": "motif_big", "front": false, "motif": motif, "rect": rect, "life": PHASE_SECONDS * 1.1, "color": col })
	for i in 3:
		_add({ "kind": "ring", "front": false, "at": rect.get_center(), "r0": rect.size.x * 0.4, "r1": rect.size.x * (1.6 + i * 0.5),
			"color": col.lerp(Color(1, 0.25, 0.15), 0.4), "width": 5.0 - i, "life": 0.7, "delay": i * 0.12 })
	var fx: Effects = battle.get("fx")
	if fx != null:
		fx.banner(L.t("bossfx.phase." + motif, { "name": enemy.display_name }), col.lerp(Color.WHITE, 0.25), 34 if big else 30, 0.63, 0.8)
	_shake(12.0 if big else 8.0, 0.35)
	_play_motif_sounds(motif)





func on_action(enemy: Enemy, action: Dictionary) -> void:
	if not Effects.card_fx_on():
		return
	var motif:= motif_for(enemy, battle.contract)
	if motif == "" or motif == "serpent":
		return
	var view:= _view(enemy)
	if action.get("windup", false):
		wound[enemy] = true
		if view != null:
			var rect: Rect2 = view.body.get_global_rect()
			_note("windup:" + motif)
			_add({ "kind": "gather", "front": false, "at": rect.get_center(), "r": maxf(rect.size.x, rect.size.y), "color": color_of(motif), "life": 0.8 })
			_sound("buff", 0.5)
			_sound("fx_guard", 0.55, 0.2)
		return
	var hits: bool = action.has("damage") or action.has("damage_all")
	var big: bool = hits and wound.has(enemy)
	wound.erase(enemy)
	if hits and action.has("damage_all"):
		big = true
	if not big or view == null:
		return
	_release(enemy, motif, view.body.get_global_rect())


func _release(enemy: Enemy, motif: String, from: Rect2) -> void:
	_note("release:" + motif)
	var area:= _merc_area()
	var col:= color_of(motif)
	_add({ "kind": "release", "front": false, "motif": motif, "from": from.get_center(), "area": area, "color": col,
		"life": 0.75, "seed": VisualRng.rng.randi() % 1000 })

	_add({ "kind": "ring", "front": false, "at": from.get_center(), "r0": from.size.x * 0.3, "r1": from.size.x * 1.3, "color": col, "width": 6.0, "life": 0.35 })
	_shake(10.0 if motif in ["warchief", "warlord", "dragon", "captain"] else 6.0, 0.3)
	_play_motif_sounds(motif)




func _tick_heart(delta: float) -> void:
	if not battle.get("belly"):
		return
	var core: Enemy = null
	for enemy in battle.enemies:
		if enemy.type_id == "sp_core":
			core = enemy
	var view:= _view(core)
	var wall:= battle.get_node_or_null("BellyBackground") as CanvasItem
	if core == null or view == null or core.is_dead():
		heart_level = 0.0
		if not heart_reset:
			heart_reset = true
			if view != null:
				view.body.scale = Vector2.ONE
			if wall != null:
				wall.modulate = Color.WHITE
		return
	var ratio:= clampf(float(core.hp) / maxf(core.max_hp, 1.0), 0.0, 1.0)
	var period:= lerpf(HEART_FAST, HEART_SLOW, ratio)
	var before:= heart_beat
	heart_beat = fmod(heart_beat + delta / period, 1.0)
	if heart_beat < before:

		var rect: Rect2 = view.body.get_global_rect()
		_add({ "kind": "ring", "front": false, "at": rect.get_center(), "r0": rect.size.x * 0.45, "r1": rect.size.x * 2.6,
			"color": Color(0.85, 0.15, 0.2), "width": 4.0, "life": period * 0.9, "soft": true })

	var p:= heart_beat * period
	var k:= exp(-p * 14.0) + 0.6 * (exp(-(p - 0.2) * 14.0) if p >= 0.2 else 0.0)
	heart_level = clampf(k, 0.0, 1.0)
	var body:= view.body
	body.pivot_offset = body.size / 2.0
	body.scale = Vector2.ONE * (1.0 + HEART_SWELL * heart_level)
	heart_reset = false
	if wall != null:
		wall.modulate = Color.WHITE.lerp(Color(1.16, 0.84, 0.86), heart_level * 0.7)





func finale(won: bool) -> void:
	if not won or not Effects.card_fx_on() or not finale_state.is_empty():
		return
	var leader: Enemy = null
	for enemy in battle.enemies:
		if (enemy.is_leader or enemy.type_id == "sp_core") and enemy.is_dead():
			leader = enemy
	var motif:= motif_for(leader, battle.contract) if leader != null else ""
	if leader == null or motif == "":
		return
	var view:= _view(leader)
	if view == null:
		return
	var rect: Rect2 = view.body.get_global_rect()
	var col:= color_of(motif)
	var big: bool = battle.contract.get("boss", "") == "final" or battle.contract.get("gate", "") != "" or motif == "heart"
	_note("finale:" + motif)

	var rects: Array = [rect]
	if motif == "dragon":
		for enemy in battle.enemies:
			if enemy.type_id in ["dr_head", "dr_tail"] and _view(enemy) != null:
				rects.append(_view(enemy).body.get_global_rect())
	for one: Rect2 in rects:
		_shards(one, col, 26 if big else 16)
	_play_motif_sounds(motif)
	_sound("fx_blast", 0.45, 0.05)
	_shake(16.0 if big else 10.0, 0.45)
	if Effects.speed <= 0.25:
		return
	var length:= (FINALE_BIG if big else FINALE_SMALL) * (1.0 if Effects.speed >= 1.0 else 0.5)
	var name_text: String = leader.display_name
	if motif == "heart":
		name_text = L.t("intro.serpent")
	elif motif == "dragon":
		name_text = L.t("intro.old_dragon")
	finale_state = { "left": length, "length": length, "rect": rect, "color": col, "big": big, "motif": motif, "hidden": [] }

	for key in ["result_overlay", "narration"]:
		var node = battle.get(key)
		if node is CanvasItem and is_instance_valid(node) and node.visible:
			node.modulate.a = 0.0
			finale_state["hidden"].append(node)
	mouse_filter = Control.MOUSE_FILTER_STOP
	battle.move_child(self, -1)
	_add({ "kind": "flash", "front": true, "life": 0.3, "color": Color(1, 0.97, 0.88) })
	_add({ "kind": "rays", "front": true, "rect": rect, "color": col, "life": length })

	var band:= Control.new()
	band.name = "BossFinaleBand"
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.position = Vector2(0, size.y * 0.7)
	band.size = Vector2(size.x, 112)
	var title:= UI.make_label(L.t("bossfx.finale.heart") if motif == "heart" else L.t("bossfx.finale.slain", { "name": name_text }), 40 if big else 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.62))
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	title.add_theme_constant_override("outline_size", 10)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.position = Vector2(0, 4)
	title.size = Vector2(size.x, 62)
	band.add_child(title)
	var sub:= UI.make_label(title_text(motif), 20)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", col.lerp(Color.WHITE, 0.4))
	sub.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	sub.add_theme_constant_override("outline_size", 6)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub.visible = sub.text != ""
	sub.position = Vector2(0, 72)
	sub.size = Vector2(size.x, 30)
	band.add_child(sub)
	band.modulate.a = 0.0
	add_child(band)
	finale_state["band"] = band

	if is_equal_approx(Engine.time_scale, 1.0) and not battle.get("slow_motion_on"):
		Engine.time_scale = FINALE_SLOW_SCALE
		finale_state["slow"] = true
		var timer:= get_tree().create_timer(FINALE_SLOW_SECONDS * (1.0 if Effects.speed >= 1.0 else 0.5), true, false, true)
		timer.timeout.connect(_end_slow)


func _end_slow() -> void:
	if finale_state.get("slow", false):
		finale_state["slow"] = false
		Engine.time_scale = 1.0



func _shards(rect: Rect2, col: Color, count: int) -> void:
	for i in count:
		var side:= VisualRng.rng.randf() * TAU
		var dir:= Vector2.RIGHT.rotated(side)
		var at:= rect.get_center() + Vector2(dir.x * rect.size.x * 0.5, dir.y * rect.size.y * 0.5)
		_add({ "kind": "shard", "front": true, "at": at, "vel": dir * VisualRng.rng.randf_range(160.0, 360.0) + Vector2(0, -120.0),
			"size": VisualRng.rng.randf_range(5.0, 11.0), "spin": VisualRng.rng.randf_range(-8.0, 8.0),
			"color": col.lerp(Color(0.95, 0.92, 0.85), VisualRng.rng.randf() * 0.6), "life": VisualRng.rng.randf_range(0.7, 1.1) })


func _tick_finale(delta: float) -> void:

	var real:= delta / maxf(Engine.time_scale, 0.05)
	finale_state["left"] = float(finale_state["left"]) - real
	var band: Control = finale_state.get("band")
	var done:= float(finale_state["length"]) - float(finale_state["left"])
	if is_instance_valid(band):
		band.modulate.a = clampf((done - 0.15) / 0.25, 0.0, 1.0) * clampf(float(finale_state["left"]) / 0.25, 0.0, 1.0)
	if float(finale_state["left"]) <= 0.0:
		_end_finale()


func _end_finale() -> void:
	if finale_state.is_empty():
		return
	_end_slow()
	for node in finale_state.get("hidden", []):
		if is_instance_valid(node):
			var tween:= (node as CanvasItem).create_tween()
			tween.tween_property(node, "modulate:a", 1.0, _t(0.25))
	var band: Control = finale_state.get("band")
	if is_instance_valid(band):
		band.queue_free()
	finale_state = {}
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	for i in range(shapes.size() - 1, -1, -1):
		if shapes[i]["kind"] in ["rays", "flash"]:
			shapes.remove_at(i)


func _gui_input(event: InputEvent) -> void:
	if finale_state.is_empty():
		return
	if event is InputEventMouseButton:
		accept_event()
		if UI.is_advance_press(event):
			_end_finale()


func _unhandled_key_input(event: InputEvent) -> void:
	if not finale_state.is_empty() and UI.is_advance_press(event):
		get_viewport().set_input_as_handled()
		_end_finale()



func finale_running() -> bool:
	return not finale_state.is_empty()




func _draw() -> void:

	if not finale_state.is_empty():
		var done:= float(finale_state["length"]) - float(finale_state["left"])
		var a:= clampf(done / 0.2, 0.0, 1.0) * clampf(float(finale_state["left"]) / 0.3, 0.0, 1.0) * (0.62 if finale_state["big"] else 0.5)
		_spot(self, finale_state["rect"], a)
		var band: Control = finale_state.get("band")
		if is_instance_valid(band) and band.modulate.a > 0.0:
			var strip:= Rect2(band.position, band.size)
			draw_rect(strip, Color(0, 0, 0, 0.6 * band.modulate.a))
			var line_col:= Color(finale_state["color"].r, finale_state["color"].g, finale_state["color"].b, 0.9 * band.modulate.a)
			draw_line(strip.position + Vector2(size.x * 0.2, 0), strip.position + Vector2(size.x * 0.8, 0), line_col, 2.0)
			draw_line(Vector2(size.x * 0.2, strip.end.y), Vector2(size.x * 0.8, strip.end.y), line_col, 2.0)
	for shape in shapes:
		if shape.get("front", false) and shape["age"] >= 0.0:
			_draw_shape(self, shape)


func _draw_back() -> void:
	for shape in shapes:
		if not shape.get("front", false) and shape["age"] >= 0.0:
			_draw_shape(back, shape)



func _spot(ci: CanvasItem, rect: Rect2, a: float) -> void:
	if a <= 0.0:
		return
	var hole:= rect.grow(24.0)
	var w:= size.x
	var h:= size.y
	var col:= Color(0, 0, 0, a)
	ci.draw_rect(Rect2(0, 0, w, maxf(hole.position.y, 0.0)), col)
	ci.draw_rect(Rect2(0, hole.end.y, w, maxf(h - hole.end.y, 0.0)), col)
	ci.draw_rect(Rect2(0, hole.position.y, maxf(hole.position.x, 0.0), hole.size.y), col)
	ci.draw_rect(Rect2(hole.end.x, hole.position.y, maxf(w - hole.end.x, 0.0), hole.size.y), col)
	for i in 4:
		ci.draw_rect(hole.grow(-i * 6.0), Color(0, 0, 0, a * (0.35 - i * 0.08)), false, 6.0)


func _draw_shape(ci: CanvasItem, shape: Dictionary) -> void:
	var p: float = clampf(shape["age"] / maxf(shape["life"], 0.001), 0.0, 1.0)
	var col: Color = shape.get("color", Color.WHITE)
	match shape["kind"]:
		"ring":
			var r: float = lerpf(shape["r0"], shape["r1"], 1.0 - (1.0 - p) * (1.0 - p))
			var fade:= (1.0 - p) * (0.35 if shape.get("soft", false) else 0.9)
			ci.draw_arc(shape["at"], r, 0.0, TAU, 64, Color(col.r, col.g, col.b, fade), float(shape.get("width", 4.0)) * (1.0 - 0.5 * p), true)
		"spot":
			var a: float = float(shape.get("alpha", 0.4)) * minf(p * 6.0, 1.0) * (1.0 - p * p)
			_spot(ci, shape["rect"], a)
		"motif_big":
			var rect: Rect2 = shape["rect"]
			var grow:= 1.0 + 0.5 * (1.0 - (1.0 - p) * (1.0 - p))
			draw_motif(ci, shape["motif"], rect.get_center(), maxf(rect.size.x, rect.size.y) * 0.5 * grow, time * 2.0, 0.9 * (1.0 - p), col, 1.0)
		"gather":
			var at: Vector2 = shape["at"]
			var r: float = shape["r"]
			for i in 16:
				var dir:= Vector2.RIGHT.rotated(TAU * i / 16.0)
				var f:= clampf(p * 1.4 - (i % 4) * 0.08, 0.0, 1.0)
				var pos:= at + dir * r * (1.6 - 1.1 * f)
				ci.draw_line(pos, pos + dir * 26.0 * (1.0 - f), Color(col.r, col.g, col.b, 0.85 * (1.0 - p)), 3.0, true)
			ci.draw_arc(at, r * (1.3 - 0.7 * p), 0.0, TAU, 48, Color(col.r, col.g, col.b, 0.6 * p * (1.0 - p) * 4.0), 3.0, true)
		"flash":
			ci.draw_rect(Rect2(Vector2.ZERO, size), Color(col.r, col.g, col.b, 0.55 * (1.0 - p)))
		"rays":
			var rect: Rect2 = shape["rect"]
			var c:= rect.get_center()
			var r0:= maxf(rect.size.x, rect.size.y) * 0.62
			var a:= minf(p * 8.0, 1.0) * (1.0 - p)
			for i in 18:
				var ang:= TAU * i / 18.0 + time * 0.3
				var d:= Vector2.RIGHT.rotated(ang)
				var len:= r0 + 220.0 + 80.0 * sin(i * 2.3)
				var wid:= 0.05 + 0.03 * sin(i * 1.7)
				ci.draw_colored_polygon(PackedVector2Array([c + d * r0, c + Vector2.RIGHT.rotated(ang + wid) * len, c + Vector2.RIGHT.rotated(ang - wid) * len]),
					Color(col.r, col.g, col.b, 0.35 * a))
			ci.draw_arc(c, r0, 0.0, TAU, 64, Color(1, 0.95, 0.85, 0.7 * a), 3.0, true)
		"shard":
			var tt: float = shape["age"]
			var at: Vector2 = shape["at"] + shape["vel"] * tt + Vector2(0, 700.0) * tt * tt * 0.5
			var s: float = shape["size"]
			var rot: float = shape["spin"] * tt
			var pts:= PackedVector2Array([at + Vector2(-s, -s * 0.4).rotated(rot), at + Vector2(s * 0.6, -s * 0.7).rotated(rot),
				at + Vector2(s, s * 0.5).rotated(rot), at + Vector2(-s * 0.3, s * 0.8).rotated(rot)])
			ci.draw_colored_polygon(pts, Color(col.r, col.g, col.b, 1.0 - p * p))
		"release":
			_draw_release(ci, shape, p)



func _draw_release(ci: CanvasItem, shape: Dictionary, p: float) -> void:
	var col: Color = shape["color"]
	var from: Vector2 = shape["from"]
	var area: Rect2 = shape["area"]
	var a:= minf(p * 6.0, 1.0) * (1.0 - p * p)
	var ground:= area.end.y - 6.0
	var sd: int = shape.get("seed", 0)
	match shape["motif"]:
		"scout", "marshal":

			for i in 10:
				var f:= clampf(p * 2.0 - (i % 5) * 0.12, 0.0, 1.0)
				var x:= area.position.x + fmod((i + sd) * 0.618, 1.0) * area.size.x
				var to:= Vector2(x, ground - (i % 3) * 12.0)
				var start:= to + Vector2(140, -area.size.y - 120)
				var head:= start.lerp(to, f)
				var line_col:= Color(0.15, 0.12, 0.1, a) if shape["motif"] == "scout" else Color(col.r, col.g, col.b, a)
				ci.draw_line(head - (to - start).normalized() * 46.0, head, line_col, 3.0, true)
				if f >= 1.0:
					ci.draw_line(to + Vector2(-8, 0), to + Vector2(8, 0), Color(col.r, col.g, col.b, a), 2.0)
		"banner", "captain":

			var c:= Vector2(area.get_center().x, area.end.y + area.size.y * 0.6)
			var r:= area.size.y * 1.4
			var sweep:= lerpf(-0.15, -PI + 0.15, minf(p * 1.6, 1.0))
			ci.draw_arc(c, r, -0.15, sweep, 40, Color(0.06, 0.05, 0.05, a * 0.85), area.size.y * 0.35, true)
			ci.draw_arc(c, r + area.size.y * 0.18, -0.15, sweep, 40, Color(col.r, col.g, col.b, a), 4.0, true)
			if shape["motif"] == "captain":
				for s in [-1.0, 1.0]:
					var f:= clampf(p * 2.5 - 0.3, 0.0, 1.0)
					var o:= area.get_center()
					var d:= Vector2(s * area.size.x * 0.5, -area.size.y * 0.5)
					ci.draw_line(o + d, o + d.lerp(-d, f), Color(1, 0.95, 0.85, a), 6.0, true)
		"wolf":

			for i in 3:
				var f:= clampf(p * 3.0 - i * 0.2, 0.0, 1.0)
				var o:= area.get_center() + Vector2((i - 1) * 40.0, 0)
				var s:= o + Vector2(area.size.x * 0.35, -area.size.y * 0.45)
				var e:= o + Vector2(-area.size.x * 0.35, area.size.y * 0.45)
				ci.draw_line(s, s.lerp(e, f), Color(col.r, col.g, col.b, a), 10.0 - i * 2.0, true)
				ci.draw_line(s, s.lerp(e, f), Color(0.9, 0.15, 0.1, a * 0.7), 3.0, true)
		"warchief", "warlord", "dragon_slam":

			var start:= Vector2(from.x, ground)
			for i in 4:
				var pts:= PackedVector2Array([start])
				var f:= minf(p * 2.0, 1.0)
				for k in 10:
					var x:= lerpf(start.x, area.position.x - 20.0, (k + 1) / 10.0 * f)
					pts.append(Vector2(x, ground + (i - 1.5) * 8.0 + sin(k * 2.7 + i * 1.3 + sd) * 10.0))
				ci.draw_polyline(pts, Color(col.r, col.g, col.b, a), 4.0 - i * 0.6, true)
			ci.draw_rect(Rect2(area.position.x - 30, ground - 10, area.size.x + 60, 20), Color(0.5, 0.42, 0.32, a * 0.4))
		"bell":
			for k in 3:
				var f:= clampf(p * 1.5 - k * 0.2, 0.0, 1.0)
				ci.draw_arc(from, lerpf(30.0, from.distance_to(area.position) + 200.0, f), PI * 0.55, PI * 1.45, 48,
					Color(col.r, col.g, col.b, a * (1.0 - f)), 6.0, true)
		"acolyte", "king":

			var c:= Vector2(area.get_center().x, ground)
			var rx:= area.size.x * 0.6
			ci.draw_set_transform(c, 0.0, Vector2(1.0, 0.28))
			ci.draw_arc(Vector2.ZERO, rx, 0.0, TAU, 56, Color(col.r, col.g, col.b, a), 6.0, true)
			ci.draw_arc(Vector2.ZERO, rx * 0.8, 0.0, TAU, 56, Color(col.r, col.g, col.b, a * 0.6), 3.0, true)
			for i in 5:
				var d:= Vector2.RIGHT.rotated(time * 1.5 + TAU * i / 5.0)
				ci.draw_line(d * rx * 0.8, d.rotated(TAU * 2.0 / 5.0) * rx * 0.8, Color(col.r, col.g, col.b, a * 0.7), 3.0, true)
			ci.draw_set_transform(Vector2.ZERO)
			if shape["motif"] == "king":
				for i in 7:
					var x:= area.position.x + area.size.x * (i + 0.5) / 7.0
					var up:= 60.0 * minf(p * 2.5, 1.0)
					var base:= Vector2(x, ground + 6)
					ci.draw_line(base, base + Vector2(4, -up), Color(0.75, 0.9, 0.95, a), 5.0, true)
					for f in 3:
						ci.draw_line(base + Vector2(4, -up), base + Vector2(4 + (f - 1) * 8, -up - 14), Color(0.75, 0.9, 0.95, a), 3.0, true)
		"priest":

			for i in 3:
				var x:= area.position.x + area.size.x * (i + 0.5) / 3.0
				var hgt:= area.size.y * 1.2 * minf(p * 3.0, 1.0)
				for k in 5:
					var w:= 36.0 - k * 6.0
					var flick:= sin(time * 18.0 + i * 2.0 + k) * 6.0
					ci.draw_colored_polygon(PackedVector2Array([Vector2(x - w, ground), Vector2(x + flick, ground - hgt * (1.0 - k * 0.12)), Vector2(x + w, ground)]),
						Color(1.0, 0.35 + k * 0.12, 0.1, a * 0.4))
		"wyvern":

			for i in 7:
				var f:= clampf(p * 1.8 - i * 0.06, 0.0, 1.0)
				var y:= area.position.y + area.size.y * (i + 0.5) / 7.0
				var x0:= from.x - 40.0
				var x:= lerpf(x0, area.position.x - 60.0, f)
				ci.draw_line(Vector2(x + 120, y - 10), Vector2(x, y), Color(col.r, col.g, col.b, a * 0.8), 3.0, true)
		"dragon":

			var tip:= from.lerp(Vector2(area.position.x - 40.0, area.get_center().y), minf(p * 2.2, 1.0))
			var spread:= area.size.y * 0.55 * minf(p * 2.2, 1.0)
			for k in 4:
				var s:= spread * (1.0 - k * 0.2)
				ci.draw_colored_polygon(PackedVector2Array([from + Vector2(0, -12), tip + Vector2(0, -s), tip + Vector2(0, s), from + Vector2(0, 12)]),
					Color(1.0, 0.3 + k * 0.15, 0.08, a * 0.32))
		"mirror":
			for i in 12:
				var f:= clampf(p * 1.8 - (i % 4) * 0.1, 0.0, 1.0)
				var to:= area.position + Vector2(fmod((i + sd) * 0.618, 1.0) * area.size.x, fmod((i + sd) * 0.414, 1.0) * area.size.y)
				var at:= from.lerp(to, f)
				ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -12), at + Vector2(6, 0), at + Vector2(0, 12), at + Vector2(-6, 0)]), Color(col.r, col.g, col.b, a))
