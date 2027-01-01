class_name Effects
extends Control










static var rng:= RandomNumberGenerator.new()

static var enabled:= true

static var speed:= 1.0

static var shake_enabled:= true


static var card_fx:= true

const BEHIND_COLOR:= Color(1.0, 0.82, 0.28)
const BEHIND_NUMBER_PLUS:= 16

const SLASH:= "slash"
const BASH:= "bash"
const THRUST:= "thrust"
const SWEEP:= "sweep"
const SHOOT:= "shoot"
const RAIN:= "rain"
const GUARD:= "guard"
const POISON:= "poison"
const RALLY:= "rally"
const WEAKEN:= "weaken"
const STYLES:= [SLASH, BASH, THRUST, SWEEP, SHOOT, RAIN, GUARD, POISON, RALLY, WEAKEN]

const STYLE_SOUNDS:= {
	SLASH: "fx_slash", BASH: "fx_bash", THRUST: "fx_thrust", SWEEP: "fx_sweep", SHOOT: "fx_arrow_hit",
	RAIN: "fx_arrow_rain", GUARD: "fx_guard", POISON: "poison", RALLY: "fx_rally", WEAKEN: "fx_weaken",
}

const TIER_COLORS:= [
	Color(0.9, 0.9, 0.9), Color(0.9, 0.9, 0.9), Color(0.82, 0.9, 1.0), Color(1.0, 0.8, 0.6),
	Color(0.9, 0.95, 1.0), Color(1.0, 0.88, 0.4)]

const TECHNIQUE_COLOR:= Color(1.0, 0.6, 0.95)
const FIRE_COLOR:= Color(1.0, 0.5, 0.15)

const SPECIAL_ALIASES:= {
	"frenzy": "flurry", "take_down": "mighty", "blood_oath": "lion",
	"scatter": "whirl", "first_spear": "skewer", "lure": "shadow_bind",
	"killing_stance": "vital", "one_arrow": "sure_shot", "head_hunt": "sure_shot",
}
const GUARD_COLOR:= Color(0.5, 0.75, 1.0)
const ARMOR_COLOR:= Color(0.82, 0.84, 0.88)
const POISON_COLOR:= Color(0.5, 0.9, 0.35)
const RALLY_COLOR:= Color(1.0, 0.9, 0.5)
const WEAKEN_COLOR:= Color(0.45, 0.3, 0.6)

const STRONG:= 0.55


var shapes: Array = []
var shake_left:= 0.0

var shake_length:= 0.22
var shake_power:= 0.0

var float_spots: Array = []

var on_behind: Callable


var ceiling: Callable


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE



static func t(seconds: float) -> float:
	return seconds * speed



static func power_of(dealt: int, max_hp: int) -> float:
	return clampf(dealt / maxf(max_hp * 0.4, 1.0), 0.0, 1.0)









func attack(style: String, attacker: CombatantView, results: Array, options: Dictionary = {}) -> void:
	if not enabled or results.is_empty():
		return
	var tier: int = options.get("tier", 0)
	var technique: bool = options.get("technique", false)
	var color: Color = options.get("color", TECHNIQUE_COLOR if technique else TIER_COLORS[clampi(tier, 0, 5)])
	var direction:= 1.0 if attacker.combatant is Merc else -1.0
	var strongest:= 0.0
	for result in results:
		strongest = maxf(strongest, power_of(result["dealt"], result["max_hp"]))

	var stop:= (0.05 + 0.06 * strongest) * (1.6 if technique else 1.0)
	var ranged:= style in [SHOOT, RAIN]

	if not options.get("no_lunge", false):
		attacker.lunge(direction, 10.0 if ranged else 26.0 + 10.0 * strongest, t(stop))
	var from:= attacker.body.get_global_rect().get_center()
	var delay: float = options.get("lead", 0.07)
	for i in results.size():
		var result: Dictionary = results[i]

		result["first"] = i == 0
		result["index"] = i
		var view: CombatantView = result["view"]
		var strength:= power_of(result["dealt"], result["max_hp"])
		var to:= view.body.get_global_rect().get_center()
		_impact_shapes(style, from, to, color, strength, tier, t(delay), direction)
		var tween:= create_tween()
		tween.tween_interval(t(delay + (0.16 if ranged else 0.0)))
		tween.tween_callback(_land.bind(view, result, direction, strength))

		if i + 1 < results.size():
			delay += 0.05 if options.get("together", false) else (0.07 if results[i + 1]["view"] != view else 0.16)
	if strongest >= STRONG or technique:
		var shake_tween:= create_tween()
		shake_tween.tween_interval(t(0.07))
		shake_tween.tween_callback(shake.bind((4.0 + 8.0 * strongest) * (1.5 if technique else 1.0)))



func _land(view: CombatantView, result: Dictionary, direction: float, strength: float) -> void:
	if not is_instance_valid(view):
		return
	var center:= view.body.get_global_rect().get_center()


	var body_rect:= view.body.get_global_rect()
	var top:= Vector2(center.x, body_rect.position.y + body_rect.size.y * NUMBER_DEPTH)
	if result["stopped"]:
		view.recoil(direction, 4.0)
		_burst("spark", center, Color(1.0, 0.95, 0.7), 6, 26.0, 0.25)
	else:
		view.recoil(direction, 8.0 + 14.0 * strength)
		if card_fx:

			_add({ "kind": "glow", "to": center, "radius": maxf(body_rect.size.x, body_rect.size.y) * 0.38, "color": Color(1.0, 1.0, 0.92, 0.16 + 0.2 * strength), "life": 0.14 })
			_add({ "kind": "ring", "to": center, "radius": 40.0 + 60.0 * strength, "color": Color(1.0, 0.95, 0.75), "width": 5.0 + 4.0 * strength, "life": 0.22 })
			_burst("spark", center, Color(1.0, 0.9, 0.55), 6 + int(10.0 * strength), 45.0 + 70.0 * strength, 0.3)

		var behind_big: bool = result.get("behind", false) and card_fx
		var level:= big_level(int(result["dealt"]), int(result["max_hp"])) if card_fx and direction > 0.0 else 0
		if level > 0:
			_big_hit(view, top, int(result["dealt"]), level)
		else:
			float_text(top, str(result["dealt"]), Color(1.0, 0.85, 0.3).lerp(Color(1.0, 0.3, 0.2), strength), int(22 + 22 * strength) + (BEHIND_NUMBER_PLUS if behind_big else 0), behind_big)
	if result.get("behind", false) and card_fx:
		behind_strike(view)

	var below:= top + Vector2(0, 26.0 if not result["stopped"] else 0.0)
	if result.get("blocked", 0) > 0:
		float_text(below, L.t("fx.block_minus", { "result": result["blocked"] }), GUARD_COLOR, 18)
		below += Vector2(0, 22.0)
	if result.get("absorbed", 0) > 0:
		float_text(below, L.t("fx.armor_minus", { "result": result["absorbed"] }), ARMOR_COLOR, 18)
	elif result["stopped"] and result.get("blocked", 0) <= 0:
		float_text(top, L.t("fx.blocked"), GUARD_COLOR, 18)
	if result.get("broke", false):
		_burst("shard", center, GUARD_COLOR, 9, 44.0, 0.4)

	if card_fx:
		_land_tricks(view, result, direction)



# ---------------------------------------------------------------- 毒・出血・炎上・回復（1/1）

const GORE_COLOR:= Color(0.86, 0.08, 0.12)
const HEAL_COLOR:= Color(0.45, 1.0, 0.55)


# 数字が大きいほど派手に（0〜1）
static func _heavy(n: int, max_hp: int) -> float:
	return clampf(maxf(n / 30.0, n / maxf(max_hp * 0.35, 1.0)), 0.15, 1.0)


# 毒で HP が減る：緑の霧に包まれ、泡が湧いて、しずくが垂れる
func poison_tick(view: CombatantView, n: int, text: String) -> void:
	if not enabled or view == null or not is_instance_valid(view):
		return
	var rect:= view.body.get_global_rect()
	var heavy:= _heavy(n, view.combatant.max_hp)
	if not card_fx:
		poison([view])
		float_text(Vector2(rect.get_center().x, rect.position.y), text, POISON_COLOR, 26)
		return
	var c:= rect.get_center()
	for k in 3:
		_add({ "kind": "glow", "to": c + Vector2(rng.randf_range(-24.0, 24.0), 20.0 - 26.0 * k), "radius": rect.size.x * (0.42 + 0.14 * heavy), "color": Color(0.28, 0.75, 0.15, 0.24 + 0.12 * heavy), "life": 0.8, "delay": t(0.08 * k) })
	for k in int(9 + 14 * heavy):
		var x:= rect.position.x + rect.size.x * rng.randf_range(0.08, 0.92)
		var y:= rect.end.y - rect.size.y * rng.randf_range(0.0, 0.55)
		_add({ "kind": "bubble", "from": Vector2(x, y), "to": Vector2(x + rng.randf_range(-14.0, 14.0), y - rng.randf_range(60.0, 130.0)), "size": rng.randf_range(5.0, 9.0 + 7.0 * heavy),
			"color": POISON_COLOR.lerp(Color(0.8, 1.0, 0.3), rng.randf()), "life": rng.randf_range(0.6, 1.0), "delay": t(rng.randf_range(0.0, 0.3)) })
	for k in 5:
		var x:= rect.position.x + rect.size.x * (0.14 + 0.18 * k)
		_add({ "kind": "drop", "from": Vector2(x, rect.position.y + 20.0), "to": Vector2(x, rect.end.y), "color": POISON_COLOR.darkened(0.15), "life": 0.65, "delay": t(0.06 * k) })
	_add({ "kind": "pool", "to": Vector2(c.x, rect.end.y - 4.0), "radius": 34.0 + 30.0 * heavy, "color": Color(0.35, 0.8, 0.2, 0.55), "life": 1.0, "delay": t(0.2) })
	_tint(view, Color(0.55, 1.5, 0.45), 0.45)
	_big_number(Vector2(c.x, rect.position.y + rect.size.y * 0.35), text, Color(0.62, 1.0, 0.35), int(28 + 26 * heavy), 1 if heavy < 0.6 else 2)
	if heavy >= 0.5:
		shake(4.0 + 6.0 * heavy, 0.18)


# 出血している相手に当てた：傷口から血がしぶく
func bleed_hit(view: CombatantView, n: int, text: String, side: float = 1.0) -> void:
	if not enabled or view == null or not is_instance_valid(view):
		return
	var rect:= view.body.get_global_rect()
	var c:= rect.get_center()
	if not card_fx:
		float_text(c + Vector2(30, -10), text, GORE_COLOR.lightened(0.3), 20)
		return
	var heavy:= _heavy(n, view.combatant.max_hp)
	var d:= t(0.1)
	var wound:= c + Vector2(rng.randf_range(-10.0, 10.0), rng.randf_range(-20.0, 6.0))
	_slash(wound, -0.7 * side + rng.randf_range(-0.2, 0.2), 150.0 + 90.0 * heavy, GORE_COLOR, 18.0 + 10.0 * heavy, 0.4, d)
	_slash(wound, -0.7 * side, 90.0 + 60.0 * heavy, Color(1.0, 0.75, 0.75), 4.0, 0.2, d)
	for k in int(24 + 34 * heavy):
		var way:= Vector2(side * rng.randf_range(40.0, 330.0) + rng.randf_range(-90.0, 60.0), -rng.randf_range(60.0, 330.0)) * (0.75 + 0.45 * heavy)
		_add({ "kind": "blood", "from": wound, "vel": way, "size": rng.randf_range(4.0, 9.0 + 6.0 * heavy), "color": GORE_COLOR.darkened(rng.randf_range(0.0, 0.3)), "life": rng.randf_range(0.6, 1.0), "delay": d })
	_add({ "kind": "pool", "to": Vector2(c.x + 12.0 * side, rect.end.y - 3.0), "radius": 26.0 + 34.0 * heavy, "color": Color(0.6, 0.03, 0.06, 0.75), "life": 1.3, "delay": d + t(0.25) })
	_add({ "kind": "glow", "to": wound, "radius": 46.0 + 34.0 * heavy, "color": Color(1.0, 0.08, 0.08, 0.45), "life": 0.35, "delay": d })
	var later:= create_tween()
	later.tween_interval(d)
	later.tween_callback(func():
		if is_instance_valid(view):
			float_text(view.body.get_global_rect().get_center() + Vector2(26.0 * side, 96.0), text, Color(1.0, 0.4, 0.4), int(22 + 12 * heavy), true))
	sound("fx_slash", 0.78, d)
	if heavy >= 0.5:
		_shake_at(d, 4.0 + 6.0 * heavy, 0.16)


# 炎上で焼かれる
func burn_tick(view: CombatantView, n: int) -> void:
	if not enabled or view == null or not is_instance_valid(view):
		return
	var rect:= view.body.get_global_rect()
	if not card_fx:
		float_text(rect.get_center() - Vector2(0, 30), str(n), FIRE_COLOR, 24)
		return
	var heavy:= _heavy(n, view.combatant.max_hp)
	flames(rect, int(9 + 10 * heavy), 46.0 + 40.0 * heavy)
	_tint(view, Color(1.7, 0.85, 0.4), 0.4)
	_big_number(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.35), str(n), Color(1.0, 0.6, 0.15), int(26 + 24 * heavy), 1)


func flames(rect: Rect2, count: int, tall: float, delay: float = 0.0) -> void:
	for k in count:
		var x:= rect.position.x + rect.size.x * (k + 0.5) / count
		_add({ "kind": "flame", "from": Vector2(x, rect.end.y - rng.randf_range(0.0, rect.size.y * 0.35)), "size": tall * rng.randf_range(0.7, 1.2), "color": FIRE_COLOR.lerp(Color(1.0, 0.25, 0.05), rng.randf()), "life": rng.randf_range(0.45, 0.75), "delay": delay + t(rng.randf_range(0.0, 0.2)) })
	_burst("spark", rect.get_center(), Color(1.0, 0.75, 0.3), count, 90.0, 0.6, delay)
	_add({ "kind": "glow", "to": rect.get_center(), "radius": rect.size.x * 0.55, "color": Color(1.0, 0.45, 0.1, 0.35), "life": 0.5, "delay": delay })


# 回復：足もとから光の柱が立ち、緑の十字が舞い上がる
func heal(view: CombatantView, n: int) -> void:
	if not enabled or n <= 0 or view == null or not is_instance_valid(view):
		return
	var rect:= view.body.get_global_rect()
	var c:= rect.get_center()
	if card_fx:
		var heavy:= _heavy(n, view.combatant.max_hp)
		for k in 7:
			var x:= rect.position.x + rect.size.x * (k + 0.5) / 7.0
			_add({ "kind": "line", "from": Vector2(x, rect.end.y), "to": Vector2(x, rect.position.y - 20.0 - 16.0 * (k % 3)), "color": Color(HEAL_COLOR, 0.55), "width": 9.0, "life": 0.6, "delay": t(0.03 * k) })
		for k in int(6 + 8 * heavy):
			var at:= Vector2(rect.position.x + rect.size.x * rng.randf_range(0.05, 0.95), rect.end.y - rng.randf_range(0.0, 50.0))
			_add({ "kind": "plus", "from": at, "to": at - Vector2(rng.randf_range(-12.0, 12.0), rng.randf_range(80.0, 150.0)), "size": rng.randf_range(5.0, 10.0), "color": HEAL_COLOR, "life": rng.randf_range(0.7, 1.1), "delay": t(rng.randf_range(0.0, 0.25)) })
		_add({ "kind": "glow", "to": c, "radius": rect.size.x * 0.55, "color": Color(HEAL_COLOR, 0.28), "life": 0.6 })
		_add({ "kind": "ring", "to": Vector2(c.x, rect.end.y - 10.0), "radius": 90.0, "color": HEAL_COLOR, "width": 5.0, "life": 0.5 })
		_tint(view, Color(0.8, 1.5, 0.9), 0.4)
	float_text(c - Vector2(0, 24), "+%d" % n, HEAL_COLOR, 30, true)


# 弱体が付いた瞬間（毒は poison_tick・poison、ほかの弱体は weaken の印がある）
func status_hit(view: CombatantView, id: String) -> void:
	if not card_fx_on() or view == null or not is_instance_valid(view):
		return
	var rect:= view.body.get_global_rect()
	var c:= rect.get_center()
	match id:
		"bleed":
			for k in 9:
				_add({ "kind": "blood", "from": c, "vel": Vector2(rng.randf_range(-150.0, 150.0), -rng.randf_range(40.0, 210.0)), "size": rng.randf_range(3.0, 6.0), "color": GORE_COLOR, "life": 0.55, "delay": t(0.1) })
			_slash(c, -0.7, 90.0, GORE_COLOR, 8.0, 0.25, t(0.08))
		"burn":
			flames(rect, 7, 44.0, t(0.1))
		"vulnerable":
			_burst("shard", c, Color(1.0, 0.72, 0.35), 10, 70.0, 0.45, t(0.1))
			for k in 3:
				_slash(c + Vector2(-14.0 + 14.0 * k, 0), 1.1 + 0.5 * k, 60.0, Color(1.0, 0.8, 0.5), 3.0, 0.4, t(0.1))


# 体の色を一瞬変える
func _tint(view: CombatantView, color: Color, seconds: float) -> void:
	view.body.modulate = color
	view.create_tween().tween_property(view.body, "modulate", Color.WHITE, t(seconds))


# ---------------------------------------------------------------- 見せ場

# 遠征でいちばん大きい一撃が出た
func best_blow(amount: int, delay: float = 0.0) -> void:
	if not card_fx_on():
		return
	var later:= create_tween()
	later.tween_interval(t(delay))
	later.tween_callback(func():
		banner(L.t("fx.best_blow", { "n": amount }), Color(1.0, 0.9, 0.45), 44, 0.1, 0.8)
		sound("fx_bell", 1.25))


# 最後の敵を倒した：光の筋が広がり、ほんの少しゆっくりになる
func last_blow(view: CombatantView, delay: float = 0.0) -> void:
	if not card_fx_on() or view == null or not is_instance_valid(view):
		return
	var c:= view.body.get_global_rect().get_center()
	var d:= t(delay)
	for k in 18:
		_add({ "kind": "ray", "to": c, "way": Vector2.RIGHT.rotated(TAU * k / 18.0 + rng.randf_range(-0.08, 0.08)), "radius": rng.randf_range(260.0, 460.0), "width": 26.0, "color": Color(1.0, 0.9, 0.55, 0.8), "life": 0.55, "delay": d })
	_flash_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.98, 0.9, 0.4), 0.22, d)
	var later:= create_tween()
	later.tween_interval(d)
	later.tween_callback(func(): slow(0.3, 0.45))


# 少しのあいだ、全体をゆっくりにする（早送り・再生中・ほかのスローのあいだはしない）
static func slow(scale: float, seconds: float) -> void:
	if not enabled or speed < 1.0 or Engine.time_scale < 0.99 and not is_equal_approx(Engine.time_scale, HIT_STOP_SCALE) or Engine.time_scale > 1.01:
		return
	var tree:= Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	Engine.time_scale = scale
	slow_now = scale
	tree.create_timer(seconds, true, false, true).timeout.connect(Effects.slow_end)


static var slow_now:= 0.0


static func slow_end() -> void:
	if slow_now > 0.0 and is_equal_approx(Engine.time_scale, slow_now):
		Engine.time_scale = 1.0
	slow_now = 0.0


# ---------------------------------------------------------------- 大きいダメージ（味方の攻撃だけ）

# 大きさの段（0〜3）。数字そのものの大きさか、相手の最大 HP に対する大きさの、どちらかで決まる
static func big_level(dealt: int, max_hp: int) -> int:
	var part:= dealt / maxf(max_hp, 1.0)
	if dealt >= 120 or (dealt >= 50 and part >= 0.9):
		return 3
	if dealt >= 60 or (dealt >= 25 and part >= 0.6):
		return 2
	if dealt >= 35 or (dealt >= 14 and part >= 0.4):
		return 1
	return 0


const BIG_COLORS:= [Color.WHITE, Color(1.0, 0.72, 0.25), Color(1.0, 0.48, 0.18), Color(1.0, 0.92, 0.45)]
var big_sound_at:= 0


func _big_hit(view: CombatantView, top: Vector2, dealt: int, level: int) -> void:
	var c:= view.body.get_global_rect().get_center()
	var color: Color = BIG_COLORS[level]
	_big_number(top, str(dealt), color, [0, 44, 60, 84][level], level)
	_add({ "kind": "ring", "to": c, "radius": [0.0, 90.0, 150.0, 240.0][level], "color": color, "width": 6.0 + 4.0 * level, "life": 0.3 + 0.08 * level })
	if level >= 2:
		for k in 8 + 6 * (level - 1):
			var way:= Vector2.RIGHT.rotated(TAU * k / (8.0 + 6.0 * (level - 1)) + rng.randf_range(-0.1, 0.1))
			_add({ "kind": "line", "from": c + way * 40.0, "to": c + way * (130.0 + 90.0 * (level - 1)), "color": color, "width": 5.0, "life": 0.3 })
		_burst("shard", c, color, 8 * level, 120.0, 0.5)
	if level >= 3:
		_flash_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.97, 0.85, 0.35), 0.16)
	shake([0.0, 6.0, 11.0, 18.0][level], [0.0, 0.16, 0.24, 0.36][level])
	hit_stop([0.0, 0.03, 0.06, 0.11][level])
	# 続けて当たるときに、重い音が重なりすぎないように
	if Time.get_ticks_msec() - big_sound_at > 120:
		big_sound_at = Time.get_ticks_msec()
		sound("fx_slam_wall_%d" % level, 1.05 - 0.1 * level)


# 大きい数字：ふくらんで出て、少し止まってから上へ消える
func _big_number(at: Vector2, text: String, color: Color, font_size: int, level: int) -> void:
	var label:= UI.make_label(text, font_size)
	label.name = "BigNumber"
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.25, 0.03, 0.0) if level >= 2 else Color(0.05, 0.05, 0.08))
	label.add_theme_constant_override("outline_size", 8 + 3 * level)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_label(label)
	label.reset_size()
	label.pivot_offset = label.size / 2
	label.position = Vector2(clampf(at.x - label.size.x / 2 + rng.randf_range(-10.0, 10.0), 4.0, maxf(size.x, 1280.0) - label.size.x - 4.0), maxf(at.y - label.size.y * 0.8, 60.0))
	label.scale = Vector2.ONE * (1.5 + 0.35 * level)
	label.rotation = rng.randf_range(-0.07, 0.07)
	var tween:= create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, t(0.14)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(t(0.22 + 0.12 * level))
	tween.tween_property(label, "position:y", label.position.y - 40.0, t(0.3))
	tween.parallel().tween_property(label, "modulate:a", 0.0, t(0.3))
	tween.tween_callback(label.queue_free)


# 当たった瞬間だけ、ほんの少し止める。早送り・再生中・ほかのスローのあいだは止めない
static func hit_stop(seconds: float) -> void:
	if not enabled or speed < 1.0 or seconds <= 0.0 or not is_equal_approx(Engine.time_scale, 1.0):
		return
	var tree:= Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	Engine.time_scale = HIT_STOP_SCALE
	tree.create_timer(seconds, true, false, true).timeout.connect(Effects.hit_stop_end)


const HIT_STOP_SCALE:= 0.06


static func hit_stop_end() -> void:
	if is_equal_approx(Engine.time_scale, HIT_STOP_SCALE):
		Engine.time_scale = 1.0


# 1枚で2体以上倒した
func multi_kill(count: int, all: bool, delay: float = 0.0) -> void:
	if not card_fx_on():
		return
	var tween:= create_tween()
	tween.tween_interval(t(delay))
	tween.tween_callback(func():
		banner(L.t("fx.wipe_out") if all else L.t("fx.multi_kill", { "n": count }), Color(1.0, 0.85, 0.3), 62 if all else 46 + 4 * mini(count, 4), 0.1, 0.55)
		sound("fx_slam_wall_3" if all else "fx_slam_wall_2", 0.85)
		shake(12.0 if all else 8.0, 0.25))


func _land_tricks(view: CombatantView, result: Dictionary, direction: float) -> void:
	var small: bool = not result.get("first", true)
	if result.get("assassin", false):
		trick("assassin", view, { "word": not result.get("behind", false) })
	if result.get("shatter", false):
		trick("armor_shatter", view, { "small": small })
	if result.get("pierce", false) and result["dealt"] > 0 and direction > 0.0:
		trick("pierce", view, { "small": small, "side": direction })
	if result.get("bare", false) and result["dealt"] > 0:
		trick("bare_slash", view, { "small": small, "n": int(result.get("index", 0)) })
	if result.get("crumble", false):
		trick("crumble", view)
	if result.get("guard_stop", false):
		trick("block_stop", view)



func _impact_shapes(style: String, from: Vector2, to: Vector2, color: Color, strength: float, tier: int,
		delay: float, direction: float) -> void:

	var width:= 4.0 + 6.0 * strength + 1.2 * tier
	var reach:= 46.0 + 30.0 * strength + 5.0 * tier
	match style:
		SLASH:
			_add({ "kind": "arc", "to": to, "radius": reach, "color": color, "width": width, "life": 0.22, "delay": delay,
				"spin": direction })
			if tier >= 4:
				_add({ "kind": "arc", "to": to, "radius": reach * 0.7, "color": color.lightened(0.4), "width": width * 0.5,
					"life": 0.22, "delay": delay + t(0.03), "spin": -direction })
		BASH:
			_add({ "kind": "ring", "to": to, "radius": reach, "color": color, "width": width, "life": 0.28, "delay": delay })
			_add({ "kind": "ring", "to": to, "radius": reach * 0.55, "color": color.darkened(0.2), "width": width * 0.6,
				"life": 0.22, "delay": delay + t(0.04) })
		THRUST:
			_add({ "kind": "line", "from": to - Vector2(direction * (reach + 60.0), 0), "to": to + Vector2(direction * reach * 0.7, 0),
				"color": color, "width": width * 0.8, "life": 0.2, "delay": delay })
		SWEEP:
			_add({ "kind": "line", "from": to - Vector2(direction * 70.0, 14.0), "to": to + Vector2(direction * 70.0, 6.0),
				"color": color, "width": width, "life": 0.24, "delay": delay })
		SHOOT:
			_add({ "kind": "arrow", "from": from, "to": to, "color": color, "width": 3.0 + 0.5 * tier, "life": 0.16,
				"delay": delay, "arc": 60.0 })
		RAIN:
			for n in 3 + tier / 2:
				var offset:= Vector2(rng.randf_range(-34.0, 34.0), rng.randf_range(-16.0, 16.0))
				_add({ "kind": "arrow", "from": to + offset + Vector2(-direction * 90.0, -260.0), "to": to + offset,
					"color": color, "width": 3.0, "life": 0.16, "delay": delay + t(0.03 * n), "arc": 0.0 })
		_:
			_add({ "kind": "ring", "to": to, "radius": reach, "color": color, "width": width, "life": 0.25, "delay": delay })
	if tier >= 5:
		_burst("spark", to, color, 8, reach, 0.3, delay)





func guard(views: Array, color: Color = GUARD_COLOR, big: bool = false) -> void:
	if not enabled:
		return
	for view: CombatantView in views:
		_add({ "kind": "shield", "to": view.body.get_global_rect().get_center(), "radius": 56.0 if big else 40.0,
			"color": color, "width": 5.0 if big else 3.5, "life": 0.45 })
		if card_fx:
			var at:= view.body.get_global_rect().get_center()
			_add({ "kind": "ring", "to": at, "radius": 96.0 if big else 72.0, "color": color.lightened(0.3), "width": 4.0, "life": 0.4, "delay": t(0.08) })
			for n in 8:
				var way:= Vector2.RIGHT.rotated(TAU * n / 8.0 + 0.2)
				_add({ "kind": "star", "from": at + way * 34.0, "to": at + way * (84.0 if big else 64.0), "size": 6.0, "color": color.lightened(0.5), "life": 0.45, "delay": t(0.1) })



func rally(views: Array, color: Color = RALLY_COLOR) -> void:
	if not enabled:
		return
	for view: CombatantView in views:
		var rect:= view.body.get_global_rect()
		for n in 5:
			var x:= rect.position.x + rect.size.x * (0.15 + 0.175 * n)
			_add({ "kind": "line", "from": Vector2(x, rect.end.y), "to": Vector2(x, rect.end.y - 70.0 - 20.0 * (n % 2)),
				"color": color, "width": 3.0, "life": 0.5, "delay": t(0.04 * n) })



func weaken(views: Array, delay: float = 0.0) -> void:
	if not enabled:
		return
	for view: CombatantView in views:
		var rect:= view.body.get_global_rect()
		_add({ "kind": "mark", "from": Vector2(rect.get_center().x, rect.position.y - 50.0),
			"to": Vector2(rect.get_center().x, rect.position.y + 10.0), "color": WEAKEN_COLOR, "life": 0.45, "delay": t(delay) })



func poison(views: Array, delay: float = 0.0) -> void:
	if not enabled:
		return
	for view: CombatantView in views:
		var rect:= view.body.get_global_rect()
		for n in 4:
			var x:= rect.position.x + rect.size.x * (0.2 + 0.2 * n)
			_add({ "kind": "drop", "from": Vector2(x, rect.position.y + 10.0 + 8.0 * (n % 2)),
				"to": Vector2(x, rect.position.y + 70.0), "color": POISON_COLOR, "life": 0.5, "delay": t(delay + 0.05 * n) })
		_add({ "kind": "glow", "to": rect.get_center(), "radius": 46.0, "color": Color(POISON_COLOR, 0.35), "life": 0.5,
			"delay": t(delay) })
		if card_fx:
			for n in 8:
				var from:= rect.get_center() + Vector2(rng.randf_range(-34.0, 34.0), rng.randf_range(-10.0, 40.0))
				_add({ "kind": "bubble", "from": from, "to": from - Vector2(0, rng.randf_range(40.0, 90.0)), "size": rng.randf_range(4.0, 9.0), "color": POISON_COLOR, "life": 0.6, "delay": t(delay + 0.03 * n) })



func gather(view: CombatantView, color: Color) -> void:
	if not enabled:
		return
	var center:= view.body.get_global_rect().get_center()
	_add({ "kind": "ring", "to": center, "radius": 70.0, "color": color, "width": 4.0, "life": 0.5, "shrink": true })
	_add({ "kind": "glow", "to": center, "radius": 40.0, "color": Color(color, 0.5), "life": 0.6, "delay": t(0.2) })



func wave(from_view: CombatantView, views: Array, color: Color) -> void:
	if not enabled or views.is_empty():
		return
	var from:= from_view.body.get_global_rect().get_center()
	var far: Vector2 = views[-1].body.get_global_rect().get_center()
	for n in 3:
		_add({ "kind": "line", "from": from + Vector2(0, -24.0 + 24.0 * n), "to": Vector2(far.x - 60.0, far.y - 24.0 + 24.0 * n),
			"color": color.lightened(0.15 * n), "width": 16.0 - 4.0 * n, "life": 0.4, "delay": t(0.03 * n) })
	shake(9.0)





const NUMBER_DEPTH:= 0.4



func float_text(at: Vector2, text: String, color: Color, font_size: int, long: bool = false) -> void:
	if not enabled:
		return
	var label:= UI.make_label(text, font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_label(label)
	label.reset_size()
	label.position = at - Vector2(label.size.x / 2, label.size.y) + Vector2(rng.randf_range(-12.0, 12.0), 0)


	label.position.x = clampf(label.position.x, 4.0, maxf(size.x, 1280.0) - label.size.x - 4.0)
	var now:= Time.get_ticks_msec()
	float_spots = float_spots.filter(func(spot): return now - int(spot[0]) < 600 and is_instance_valid(spot[2]))
	var moved:= true
	while moved:
		moved = false
		for spot in float_spots:
			var taken: Rect2 = spot[1]
			if taken.intersects(Rect2(label.position, label.size).grow(-2)):
				label.position.y = taken.position.y - label.size.y - 2.0
				moved = true

	var top_y:= 4.0
	if ceiling.is_valid():
		top_y = maxf(float(ceiling.call()), 4.0)
	if label.position.y < top_y:
		label.position.y = maxf(at.y + 8.0, top_y)
	float_spots.append([now, Rect2(label.position, label.size), label])
	var tween:= create_tween()

	var rise:= clampf(label.position.y - top_y, 0.0, 46.0)

	tween.tween_property(label, "position:y", label.position.y - rise, t(0.95 if long else 0.7)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.parallel().tween_property(label, "modulate:a", 0.0, t(0.3)).set_delay(t(0.65 if long else 0.4))
	tween.tween_callback(label.queue_free)



func shout(at: Vector2, text: String) -> void:
	if not enabled:
		return
	var label:= UI.make_label(text, 24)
	label.name = "Shout"
	label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	label.add_theme_constant_override("outline_size", 8)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_label(label)
	label.reset_size()
	label.position = Vector2(clampf(at.x - label.size.x / 2, 4.0, size.x - label.size.x - 4.0), maxf(at.y - label.size.y, 4.0))
	label.scale = Vector2(0.6, 0.6)
	label.pivot_offset = label.size / 2
	var tween:= create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, t(0.12)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(t(0.8))
	tween.tween_property(label, "modulate:a", 0.0, t(0.25))
	tween.tween_callback(label.queue_free)




func banner(text: String, color: Color, font_size: int = 40, y: float = 0.36, hold: float = 0.6) -> void:
	if not enabled:
		return
	var label:= UI.make_label(text, font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	label.add_theme_constant_override("outline_size", 10)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_label(label)
	label.reset_size()
	label.position = Vector2((size.x - label.size.x) / 2 - 40.0, size.y * y)
	label.modulate.a = 0.0
	var tween:= create_tween()
	tween.tween_property(label, "modulate:a", 1.0, t(0.12))
	tween.parallel().tween_property(label, "position:x", (size.x - label.size.x) / 2, t(0.12))
	tween.tween_interval(t(hold))
	tween.tween_property(label, "modulate:a", 0.0, t(0.25))
	tween.tween_callback(label.queue_free)





func card_fly(from: Vector2, to_view: CombatantView, color: Color) -> void:
	if not enabled:
		return
	_ghost(from, to_view.body.get_global_rect().get_center(), color, 0.18)



func discard(centers: Array, to: Vector2) -> void:
	if not enabled:
		return
	for i in centers.size():
		_ghost(centers[i], to, Color(0.5, 0.52, 0.6), 0.22, 0.02 * i)



func _ghost(from: Vector2, to: Vector2, color: Color, seconds: float, delay: float = 0.0) -> void:
	var ghost:= Panel.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(color, 0.35)
	style.border_color = color
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	ghost.add_theme_stylebox_override("panel", style)
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.size = CardView.SIZE * 0.6
	ghost.pivot_offset = ghost.size / 2
	ghost.position = from - ghost.size / 2
	add_child(ghost)
	var tween:= create_tween()
	tween.tween_interval(t(delay))
	tween.tween_property(ghost, "position", to - ghost.size / 2, t(seconds)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(ghost, "scale", Vector2(0.25, 0.25), t(seconds))
	tween.parallel().tween_property(ghost, "modulate:a", 0.2, t(seconds))
	tween.tween_callback(ghost.queue_free)



func slide_in(buttons: Array) -> void:
	if not enabled:
		return
	for i in buttons.size():
		var button: Control = buttons[i]
		button.modulate.a = 0.0
		var tween:= button.create_tween()

		tween.tween_interval(0.02 + t(0.03 * i))
		tween.tween_callback(func(): button.position.x -= 220.0)
		tween.tween_property(button, "position:x", 220.0, t(0.16)).as_relative().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

		tween.parallel().tween_property(button, "modulate:a", 1.0, t(0.12))


		tween.tween_callback(func():
			if is_instance_valid(button) and button.get_parent() is Container:
				(button.get_parent() as Container).queue_sort())



func tear_card(rect: Rect2) -> void:
	if not enabled:
		return
	for side in [-1.0, 1.0]:
		_add({ "kind": "tear_half", "rect": rect, "side": side, "color": Color(0.86, 0.8, 0.68), "life": 0.45 })
	_add({ "kind": "tear_line", "rect": rect, "color": Color(0.95, 0.22, 0.18), "life": 0.3 })

	sound("fx_card", 0.7)



static func tear_points(rect: Rect2, side: float) -> PackedVector2Array:
	var points:= PackedVector2Array()
	var mid:= rect.position.x + rect.size.x * 0.5
	var steps:= 9
	var edge:= rect.position.x if side < 0.0 else rect.end.x
	points.append(Vector2(edge, rect.position.y))
	for i in steps + 1:
		points.append(Vector2(mid + (10.0 if i % 2 == 0 else -10.0), rect.position.y + rect.size.y * float(i) / steps))
	points.append(Vector2(edge, rect.end.y))
	return points





func special(id: String, user: CombatantView, enemy_views: Array, ally_views: Array) -> bool:
	if not enabled:
		return false
	id = SPECIAL_ALIASES.get(id, id)
	var color:= TECHNIQUE_COLOR
	var front: Vector2 = enemy_views[0].body.get_global_rect().get_center() if not enemy_views.is_empty() else size / 2
	match id:
		"mighty":

			_add({ "kind": "line", "from": Vector2(front.x + 30.0, 0), "to": Vector2(front.x - 30.0, size.y * 0.66),
				"color": Color.WHITE, "width": 22.0, "life": 0.4 })
			_add({ "kind": "line", "from": Vector2(front.x + 30.0, 0), "to": Vector2(front.x - 30.0, size.y * 0.66),
				"color": color, "width": 44.0, "life": 0.3, "delay": t(0.04) })
			shake(18.0)
		"stand":

			var feet:= user.body.get_global_rect()
			for n in 7:
				_add({ "kind": "line", "from": Vector2(feet.get_center().x, feet.end.y),
					"to": Vector2(feet.get_center().x + (n - 3) * 26.0, feet.end.y + 26.0 + 6.0 * (n % 2)),
					"color": RALLY_COLOR, "width": 4.0, "life": 0.7, "delay": t(0.03 * n) })
			for n in 3:
				_add({ "kind": "shield", "to": feet.get_center() + Vector2(14.0 * n, 0), "radius": 60.0 + 8.0 * n,
					"color": GUARD_COLOR.lightened(0.15 * n), "width": 6.0, "life": 0.7, "delay": t(0.08 * n) })
		"rally":

			var middle:= Vector2.ZERO
			for view: CombatantView in ally_views:
				middle += view.body.get_global_rect().get_center() / ally_views.size()
			_add({ "kind": "ring", "to": middle, "radius": 420.0, "color": RALLY_COLOR, "width": 10.0, "life": 0.8 })
			_add({ "kind": "glow", "to": middle, "radius": 300.0, "color": Color(RALLY_COLOR, 0.18), "life": 0.8 })
			rally(ally_views)
		"skewer":

			var start:= user.body.get_global_rect().get_center()
			_add({ "kind": "line", "from": start, "to": Vector2(size.x + 40.0, front.y), "color": Color.WHITE, "width": 12.0, "life": 0.4 })
			_add({ "kind": "line", "from": start, "to": Vector2(size.x + 40.0, front.y), "color": color, "width": 26.0, "life": 0.3,
				"delay": t(0.05) })
			shake(14.0)
		"pike_wall":

			var lead: Rect2 = ally_views[0].body.get_global_rect() if not ally_views.is_empty() else user.body.get_global_rect()
			for n in 6:
				_add({ "kind": "tip", "to": Vector2(lead.end.x + 34.0, lead.position.y + 14.0 + n * (lead.size.y - 20.0) / 5.0),
					"color": Color(0.85, 0.9, 1.0), "life": 0.8, "delay": t(0.04 * n) })
			guard(ally_views)
		"vital":

			_add({ "kind": "ring", "to": front, "radius": 150.0, "color": color, "width": 6.0, "life": 0.35, "shrink": true })
			_add({ "kind": "glow", "to": front, "radius": 30.0, "color": Color.WHITE, "life": 0.3, "delay": t(0.3) })
			_burst("spark", front, Color.WHITE, 12, 90.0, 0.35, t(0.3))
		"arrow_rain":

			for wave_index in 2:
				for n in 26:
					var x:= size.x * 0.5 + rng.randf_range(0.0, size.x * 0.5)
					var y:= rng.randf_range(size.y * 0.2, size.y * 0.58)
					_add({ "kind": "arrow", "from": Vector2(x - 120.0, y - 320.0), "to": Vector2(x, y), "color": color, "width": 3.0,
						"life": 0.18, "delay": t(0.35 * wave_index + 0.012 * n), "arc": 0.0 })
			shake(10.0)
		"sure_shot":

			_add({ "kind": "arrow", "from": user.body.get_global_rect().get_center(), "to": front, "color": Color.WHITE, "width": 5.0,
				"life": 0.5, "arc": 20.0 })
			_add({ "kind": "ring", "to": front, "radius": 120.0, "color": color, "width": 8.0, "life": 0.5, "delay": t(0.5) })
			var tween:= create_tween()
			tween.tween_interval(t(0.5))
			tween.tween_callback(shake.bind(16.0))
		"cover_fire":

			for view: CombatantView in enemy_views:
				_impact_shapes(RAIN, Vector2.ZERO, view.body.get_global_rect().get_center(), color, 0.6, 5, 0.0, 1.0)
			guard(ally_views, GUARD_COLOR, true)
		"shield_wall":

			guard(ally_views, GUARD_COLOR, true)
			for view: CombatantView in ally_views:
				_burst("spark", view.body.get_global_rect().get_center(), Color(1.0, 0.95, 0.7), 8, 60.0, 0.4, t(0.15))
		"flurry":

			for n in 6:
				_add({ "kind": "arc", "to": front + Vector2(rng.randf_range(-20.0, 20.0), rng.randf_range(-24.0, 24.0)), "radius": 70.0 + 8.0 * n,
					"color": Color.WHITE if n % 2 == 0 else color, "width": 8.0, "life": 0.22, "delay": t(0.07 * n),
					"spin": 1.0 if n % 2 == 0 else -1.0 })
			shake(12.0)
		"lion":

			rally([user], Color(1.0, 0.35, 0.25))
			_add({ "kind": "ring", "to": user.body.get_global_rect().get_center(), "radius": 120.0, "color": Color(1.0, 0.35, 0.25),
				"width": 8.0, "life": 0.5 })
			shake(10.0)
		"whirl":

			var middle:= Vector2.ZERO
			for view: CombatantView in enemy_views:
				middle += view.body.get_global_rect().get_center() / enemy_views.size()
			for n in 2:
				_add({ "kind": "ring", "to": middle, "radius": 300.0, "color": Color.WHITE if n == 0 else color, "width": 12.0,
					"life": 0.4, "delay": t(0.25 * n) })
			shake(14.0)
		"signal":

			rally(ally_views)
			var from:= user.body.get_global_rect().get_center()
			_add({ "kind": "line", "from": from, "to": Vector2(size.x, from.y), "color": RALLY_COLOR, "width": 10.0, "life": 0.5 })
		"aegis":

			for n in 3:
				for view: CombatantView in ally_views.slice(0, 1):
					_add({ "kind": "shield", "to": view.body.get_global_rect().get_center(), "radius": 50.0 + 14.0 * n,
						"color": GUARD_COLOR.lightened(0.2 * n), "width": 6.0, "life": 0.7, "delay": t(0.1 * n) })
		"rapid":

			for n in 3:
				_add({ "kind": "arrow", "from": user.body.get_global_rect().get_center(), "to": front, "color": Color.WHITE,
					"width": 4.0, "life": 0.2, "delay": t(0.12 * n), "arc": 30.0 - 15.0 * n })
			_burst("spark", front, color, 10, 70.0, 0.3, t(0.4))
		"poison_rain":

			poison(enemy_views)
			for view: CombatantView in enemy_views:
				_add({ "kind": "glow", "to": view.body.get_global_rect().get_center(), "radius": 80.0,
					"color": Color(POISON_COLOR, 0.3), "life": 0.9 })
		"shadow_bind":

			weaken(enemy_views)
			_add({ "kind": "ring", "to": front, "radius": 110.0, "color": WEAKEN_COLOR.lightened(0.3), "width": 6.0, "life": 0.4,
				"shrink": true })
			_burst("spark", front, WEAKEN_COLOR.lightened(0.4), 10, 80.0, 0.35, t(0.35))
		_:
			return false
	return true




const DUST_COLOR:= Color(0.7, 0.57, 0.4, 0.55)
const CLOD_COLOR:= Color(0.6, 0.46, 0.3)
const STREAK_COLOR:= Color(1.0, 0.96, 0.86, 0.9)
const AFTERIMAGE_COLOR:= Color(1.0, 0.82, 0.55, 0.5)




static func charge_times(steps: int, runup: bool) -> Dictionary:
	return { "crouch": 0.18 if runup else 0.08, "dash": 0.2 + 0.035 * clampi(steps, 0, 5), "hold": 0.07, "back": 0.26 }



static func charge_hit_time(steps: int, runup: bool) -> float:
	var times:= charge_times(steps, runup)
	return t(times["crouch"] + times["dash"])






func charge(view: CombatantView, start_offset: float, contact_x: float, steps: int, runup: bool) -> float:
	if not enabled or not is_instance_valid(view):
		return 0.0
	var times:= charge_times(steps, runup)
	var crouch:= t(times["crouch"])
	var dash:= t(times["dash"])
	var hold:= t(times["hold"])
	var back:= t(times["back"])
	var body: TextureRect = view.body
	var tween:= view._begin_motion()
	var rest: Vector2 = view.rest_position
	var rest_rect:= body.get_global_rect()
	var start_x: float = rest.x + start_offset

	var hit_x: float = rest.x + 36.0
	if contact_x >= 0.0:
		hit_x = rest.x + (contact_x - rest_rect.end.x) + rest_rect.size.x * 0.18
	hit_x = maxf(hit_x, start_x + 40.0)
	var power:= clampf(0.35 + 0.13 * steps, 0.35, 1.0)
	body.pivot_offset = Vector2(rest_rect.size.x / 2.0, rest_rect.size.y)
	body.position.x = start_x
	var feet_y: float = rest_rect.end.y - 4.0
	var global_shift: float = rest_rect.position.x - rest.x

	var mounted: bool = view.combatant is Merc and view.combatant.type_id in MercTypes.MOUNTED
	var crouch_scale:= Vector2(1.04, 0.94) if mounted else Vector2(1.1, 0.84)
	var dash_scale:= Vector2(1.07, 0.95) if mounted else Vector2(1.16, 0.86)
	var hit_scale:= Vector2(0.97, 1.03) if mounted else Vector2(0.92, 1.08)

	tween.tween_property(body, "scale", crouch_scale, crouch).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(body, "rotation", -0.08 if mounted else -0.06, crouch)
	if runup:
		var heel:= Vector2(start_x + global_shift + rest_rect.size.x * 0.3, feet_y)
		for n in 4:
			_add({ "kind": "dust", "to": heel + Vector2(-14.0 * n, rng.randf_range(-4.0, 2.0)), "radius": 12.0 + 4.0 * n,
				"color": DUST_COLOR, "life": 0.4, "delay": t(0.02 * n) })
		_clods(heel, -1.0, 5, 0.55, 0.0)

	tween.tween_property(body, "position:x", hit_x, dash).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(body, "scale", dash_scale, dash)
	tween.parallel().tween_property(body, "rotation", 0.07 if mounted else 0.13, dash * 0.5)
	if mounted:

		var bounds:= 2 + clampi(steps, 0, 2)
		var hop:= rest_rect.size.y * 0.05
		var gallop:= func(p: float) -> void:
			if is_instance_valid(body):
				body.position.y = rest.y - absf(sin(p * PI * bounds)) * hop
		tween.parallel().tween_method(gallop, 0.0, 1.0, dash)

	tween.tween_property(body, "scale", hit_scale, hold * 0.5)
	tween.parallel().tween_property(body, "rotation", -0.04, hold * 0.5)
	tween.tween_interval(hold * 0.5)
	tween.tween_property(body, "position:x", rest.x, back).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.parallel().tween_property(body, "scale", Vector2.ONE, back)
	tween.parallel().tween_property(body, "rotation", 0.0, back)

	var from_g: float = start_x + global_shift
	var to_g: float = hit_x + global_shift
	var length: float = to_g - from_g
	var puffs:= 6 + 2 * clampi(steps, 0, 5)
	for n in puffs:
		var f:= float(n + 1) / puffs
		var x:= from_g + rest_rect.size.x * 0.5 + length * f
		_add({ "kind": "dust", "to": Vector2(x - rest_rect.size.x * 0.25, feet_y + rng.randf_range(-3.0, 3.0)),
			"radius": 10.0 + 10.0 * power * f, "color": DUST_COLOR, "life": 0.45 + 0.1 * power, "delay": crouch + dash * sqrt(f) })
	var streaks:= 4 + 2 * clampi(steps, 0, 4)
	for n in streaks:
		var f:= 0.25 + 0.75 * float(n) / streaks
		var head_x:= from_g + length * f + rest_rect.size.x * 0.35
		var y:= rest_rect.position.y + rest_rect.size.y * rng.randf_range(0.15, 0.85)
		_add({ "kind": "streak", "from": Vector2(head_x - 80.0 - 70.0 * power, y), "to": Vector2(head_x, y),
			"color": STREAK_COLOR, "width": rng.randf_range(2.5, 4.5), "life": 0.24, "delay": crouch + dash * sqrt(f) })

	var images:= 2 if steps <= 1 else 3
	for n in images:
		var f:= 0.35 + 0.55 * float(n) / maxf(images - 1, 1)
		var at_x:= from_g + length * f * f
		_add({ "kind": "after", "texture": body.texture, "flip": body.flip_h,
			"rect": _fit_rect(body.texture, Rect2(Vector2(at_x, rest_rect.position.y + rest_rect.size.y * 0.1), rest_rect.size * Vector2(1.12, 0.9))),
			"color": AFTERIMAGE_COLOR, "life": 0.22, "delay": crouch + dash * f })

	if contact_x >= 0.0:
		var hit:= Vector2(contact_x, rest_rect.position.y + rest_rect.size.y * 0.55)
		var hit_tween:= create_tween()
		hit_tween.tween_interval(crouch + dash)
		hit_tween.tween_callback(_charge_impact.bind(hit, Vector2(contact_x, feet_y), power))
	return crouch + dash



func _charge_impact(hit: Vector2, ground: Vector2, power: float) -> void:
	_add({ "kind": "glow", "to": hit, "radius": 26.0 + 20.0 * power, "color": Color(1.0, 0.97, 0.85, 0.75), "life": 0.16 })
	_add({ "kind": "ring", "to": hit, "radius": 60.0 + 50.0 * power, "color": Color(1.0, 0.85, 0.5), "width": 6.0, "life": 0.24 })
	_burst("spark", hit, Color(1.0, 0.9, 0.55), 10 + int(8 * power), 50.0 + 40.0 * power, 0.28)
	_clods(ground.lerp(hit, 0.4), 1.0, 7 + int(7 * power), 0.5 + 0.3 * power, 0.0)
	for n in 3:
		_add({ "kind": "dust", "to": ground + Vector2(-20.0 + 20.0 * n, 0), "radius": 18.0 + 8.0 * power, "color": DUST_COLOR,
			"life": 0.5 })
	shake(6.0 + 8.0 * power)



func _clods(at: Vector2, side: float, count: int, life: float, delay: float) -> void:
	for n in count:
		_add({ "kind": "clod", "from": at + Vector2(rng.randf_range(-8.0, 8.0), 0),
			"vel": Vector2(side * rng.randf_range(60.0, 260.0), -rng.randf_range(160.0, 340.0)), "size": rng.randf_range(6.0, 11.0),
			"color": CLOD_COLOR.lightened(rng.randf_range(0.0, 0.25)), "life": life, "delay": delay })



static func _fit_rect(texture: Texture2D, box: Rect2) -> Rect2:
	if texture == null or texture.get_width() <= 0 or texture.get_height() <= 0:
		return box
	var ratio:= minf(box.size.x / texture.get_width(), box.size.y / texture.get_height())
	var fitted:= Vector2(texture.get_width(), texture.get_height()) * ratio
	return Rect2(box.position + (box.size - fitted) / 2.0, fitted)





func shake(power: float, seconds: float = 0.22) -> void:
	if not enabled or not shake_enabled:
		return
	shake_power = maxf(shake_power, power)
	shake_left = maxf(shake_left, t(seconds))
	shake_length = maxf(t(seconds), 0.01)
	set_process(true)



func _exit_tree() -> void:
	if shake_power > 0.0:
		get_viewport().canvas_transform = Transform2D.IDENTITY




func _add(shape: Dictionary) -> void:
	shape["age"] = -float(shape.get("delay", 0.0))
	shape["life"] = t(shape["life"])
	shapes.append(shape)
	set_process(true)



func _burst(kind: String, center: Vector2, color: Color, count: int, distance: float, life: float, delay: float = 0.0) -> void:
	for n in count:
		var direction:= Vector2.RIGHT.rotated(TAU * n / count + rng.randf_range(-0.3, 0.3))
		_add({ "kind": kind, "from": center + direction * 8.0, "to": center + direction * distance * rng.randf_range(0.6, 1.0),
			"color": color, "width": 3.0, "size": 9.0, "life": life, "delay": delay })


func _process(delta: float) -> void:
	for i in range(shapes.size() - 1, -1, -1):
		shapes[i]["age"] += delta
		if shapes[i]["age"] >= shapes[i]["life"]:
			shapes.remove_at(i)

	if shake_left > 0.0:
		shake_left -= delta
		var strength:= shake_power * clampf(shake_left / shake_length, 0.0, 1.0)
		get_viewport().canvas_transform = Transform2D(0.0, Vector2(rng.randf_range(-strength, strength), rng.randf_range(-strength, strength)))
	elif shake_power > 0.0:
		get_viewport().canvas_transform = Transform2D.IDENTITY
		shake_power = 0.0
	queue_redraw()
	if shapes.is_empty() and shake_left <= 0.0 and shake_power <= 0.0:
		set_process(false)







static var overlap_style:= "now"

var body_rects: Callable
const OVERLAP_SMALL_SCALE:= 0.7
const OVERLAP_SMALL_ALPHA:= 0.7
const OVERLAP_FADE_ALPHA:= 0.35



func _add_label(label: Control) -> void:
	add_child(label)
	if overlap_style == "behind":
		label.z_index = 1



static func _shape_anchor(shape: Dictionary):
	for key in ["to", "at", "center", "from"]:
		if shape.get(key) is Vector2:
			return shape[key]
	if shape.get("rect") is Rect2:
		return (shape["rect"] as Rect2).get_center()
	return null


func _draw() -> void:
	var bodies: Array = body_rects.call() if overlap_style == "fade" and body_rects.is_valid() else []
	for shape in shapes:
		if shape["age"] < 0.0:
			continue

		var p: float = clampf(shape["age"] / maxf(shape["life"], 0.001), 0.0, 1.0)
		var color: Color = shape["color"]
		color.a *= 1.0 - p * p

		var anchor = _shape_anchor(shape) if overlap_style in ["small", "fade"] and shape["kind"] != "dim" else null
		var scaled:= false
		if anchor != null and overlap_style == "small":
			color.a *= OVERLAP_SMALL_ALPHA
			draw_set_transform(anchor * (1.0 - OVERLAP_SMALL_SCALE), 0.0, Vector2.ONE * OVERLAP_SMALL_SCALE)
			scaled = true
		elif anchor != null and overlap_style == "fade":
			for rect in bodies:
				if (rect as Rect2).has_point(anchor):
					color.a *= OVERLAP_FADE_ALPHA
					break
		_draw_one(shape, p, color)
		if scaled:
			draw_set_transform(Vector2.ZERO)


func _draw_one(shape: Dictionary, p: float, color: Color) -> void:
	var width: float = shape.get("width", 3.0)
	match shape["kind"]:
		"arc":

			var spin: float = shape["spin"]
			var start:= -PI * 0.75 if spin > 0 else -PI * 0.25
			var sweep:= PI * 0.9 * minf(p * 2.2, 1.0) * spin
			draw_arc(shape["to"], shape["radius"], start, start + sweep, 20, color, width * (1.0 - 0.5 * p), true)
		"ring":
			var radius: float = shape["radius"] * ((1.0 - p) if shape.get("shrink", false) else (0.3 + 0.7 * p))
			draw_arc(shape["to"], maxf(radius, 1.0), 0.0, TAU, 32, color, width * (1.0 - 0.6 * p), true)
		"line":
			var from: Vector2 = shape["from"]
			var to: Vector2 = shape["to"]
			var head:= from.lerp(to, minf(p * 2.5, 1.0))
			var tail:= from.lerp(to, clampf(p * 2.5 - 0.9, 0.0, 1.0))
			draw_line(tail, head, color, width * (1.0 - 0.4 * p), true)
		"arrow":

			var q:= minf(p * 1.25, 1.0)
			var from: Vector2 = shape["from"]
			var to: Vector2 = shape["to"]
			var lift:= Vector2(0, -shape.get("arc", 0.0))
			var at:= from.lerp(to, q) + lift * 4.0 * q * (1.0 - q)
			var before:= from.lerp(to, maxf(q - 0.12, 0.0)) + lift * 4.0 * maxf(q - 0.12, 0.0) * (1.0 - maxf(q - 0.12, 0.0))
			draw_line(before, at, Color(shape["color"], 1.0 if q < 1.0 else 1.0 - p), width, true)
			var direction:= (at - before).normalized()
			draw_colored_polygon(PackedVector2Array([at + direction * 8.0, at + direction.orthogonal() * 4.0,
				at - direction.orthogonal() * 4.0]), Color(0.95, 0.95, 0.95, 1.0 - p * p))
		"drop":
			var at: Vector2 = shape["from"].lerp(shape["to"], p * p)
			draw_circle(at, 5.0 * (1.0 - 0.4 * p), color)
		"mark":

			var at: Vector2 = shape["from"].lerp(shape["to"], minf(p * 2.0, 1.0))
			draw_colored_polygon(PackedVector2Array([at + Vector2(-16, -22), at + Vector2(16, -22), at + Vector2(0, 8)]), color)
			draw_polyline(PackedVector2Array([at + Vector2(-16, -22), at + Vector2(16, -22), at + Vector2(0, 8),
				at + Vector2(-16, -22)]), Color(0.9, 0.8, 1.0, color.a), 2.0, true)
		"shield":

			var r: float = shape["radius"] * (0.8 + 0.3 * p)
			var c: Vector2 = shape["to"]
			var outline:= PackedVector2Array([c + Vector2(-r * 0.75, -r), c + Vector2(r * 0.75, -r), c + Vector2(r * 0.75, r * 0.2),
				c + Vector2(0, r), c + Vector2(-r * 0.75, r * 0.2), c + Vector2(-r * 0.75, -r)])
			draw_colored_polygon(outline, Color(color, color.a * 0.22))
			draw_polyline(outline, color, width, true)
		"spark", "shard":
			var at: Vector2 = shape["from"].lerp(shape["to"], 1.0 - (1.0 - p) * (1.0 - p))
			if shape["kind"] == "spark":
				draw_line(at, at + (shape["to"] - shape["from"]).normalized() * 9.0, color, width, true)
			else:
				draw_rect(Rect2(at - Vector2(4, 4), Vector2(8, 8)), color)
		"glow":
			draw_circle(shape["to"], shape["radius"] * (0.6 + 0.5 * p), color)
		"tip":

			var at: Vector2 = shape["to"] + Vector2(-30.0 * (1.0 - minf(p * 4.0, 1.0)), 0)
			draw_colored_polygon(PackedVector2Array([at + Vector2(26, 0), at + Vector2(-8, -7), at + Vector2(-8, 7)]), color)
			draw_line(at + Vector2(-8, 0), at + Vector2(-40, 0), Color(0.55, 0.4, 0.25, color.a), 4.0)
		"dust":

			var r: float = shape["radius"] * (0.5 + 0.8 * p)
			draw_set_transform(shape["to"] + Vector2(0, -r * 0.2), 0.0, Vector2(1.6, 0.6))
			draw_circle(Vector2.ZERO, r, Color(color, color.a * 0.8))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"streak":

			var tail: Vector2 = shape["from"].lerp(shape["to"], p)
			draw_line(tail, shape["to"], color, width * (1.0 - 0.5 * p), true)
		"after":

			var rect: Rect2 = shape["rect"]
			if shape.get("flip", false):
				rect = Rect2(rect.position + Vector2(rect.size.x, 0), Vector2(-rect.size.x, rect.size.y))
			if shape["texture"] != null:
				draw_texture_rect(shape["texture"], rect, false, Color(color, color.a * (1.0 - p)))
		"blood":
			# 血のしずく：飛んで落ちる。進む向きに尾を引く
			var bt: float = shape["age"]
			var bv: Vector2 = shape["vel"] + Vector2(0, 760.0 * bt)
			var bp: Vector2 = shape["from"] + shape["vel"] * bt + Vector2(0, 380.0 * bt * bt)
			var bs: float = shape["size"] * (1.0 - 0.5 * p)
			draw_line(bp, bp - bv.normalized() * bs * 2.6, color, bs * 0.9, true)
			draw_circle(bp, bs * 0.75, color)
			draw_circle(bp - Vector2(bs, bs) * 0.2, bs * 0.25, Color(1.0, 0.7, 0.7, color.a * 0.7))
		"pool":
			# 足もとに広がって消える、たまり
			var grow: float = minf(p * 4.0, 1.0)
			draw_set_transform(shape["to"], 0.0, Vector2(1.0, 0.28))
			draw_circle(Vector2.ZERO, shape["radius"] * grow, color)
			draw_circle(Vector2(shape["radius"] * 0.9, shape["radius"] * 0.5) * grow, shape["radius"] * 0.28 * grow, color)
			draw_circle(Vector2(-shape["radius"] * 0.95, -shape["radius"] * 0.3) * grow, shape["radius"] * 0.2 * grow, color)
			draw_set_transform(Vector2.ZERO)
		"bubble":
			# 泡：ゆれながら上がり、最後にはじける
			var up: Vector2 = shape["from"].lerp(shape["to"], p) + Vector2(sin(p * 9.0 + shape["size"]) * 6.0, 0)
			var r0: float = shape["size"] * (0.6 + 0.6 * p)
			if p < 0.86:
				draw_circle(up, r0, Color(color, color.a * 0.4))
				draw_arc(up, r0, 0.0, TAU, 18, color, 2.0, true)
				draw_arc(up, r0 * 0.6, PI * 1.05, PI * 1.45, 6, Color(1, 1, 1, color.a * 0.9), 2.0, true)
			else:
				for k in 6:
					var way:= Vector2.RIGHT.rotated(TAU * k / 6.0)
					draw_line(up + way * r0, up + way * r0 * 1.6, Color(shape["color"], 0.9), 2.0, true)
		"flame":
			# 炎の舌：ゆれながら伸びて消える
			var fa: Vector2 = shape["from"]
			var tall: float = shape["size"] * (0.5 + 1.1 * sin(minf(p * 1.3, 1.0) * PI))
			var wide: float = shape["size"] * 0.3 * (1.0 - 0.5 * p)
			var tip_at:= fa + Vector2(sin(p * 12.0 + shape["size"]) * 9.0, -tall - 24.0 * p)
			draw_colored_polygon(PackedVector2Array([fa + Vector2(-wide, 0), tip_at, fa + Vector2(wide, 0), fa + Vector2(0, wide * 0.7)]), color)
			draw_colored_polygon(PackedVector2Array([fa + Vector2(-wide * 0.5, 0), tip_at.lerp(fa, 0.4), fa + Vector2(wide * 0.5, 0), fa + Vector2(0, wide * 0.4)]), Color(1.0, 0.95, 0.55, color.a))
		"plus":
			var pc: Vector2 = shape["from"].lerp(shape["to"], 1.0 - (1.0 - p) * (1.0 - p))
			var arm: float = shape["size"]
			for row in [[Color(0.02, 0.2, 0.08, color.a * 0.6), 9.0, arm + 2.0], [color, 5.0, arm]]:
				draw_line(pc - Vector2(row[2], 0), pc + Vector2(row[2], 0), row[0], row[1])
				draw_line(pc - Vector2(0, row[2]), pc + Vector2(0, row[2]), row[0], row[1])
		"ray":
			# 中心から伸びる光の筋（だんだん細く）
			var out_at: Vector2 = shape["to"] + shape["way"] * shape["radius"] * (0.3 + 0.9 * p)
			var side_way: Vector2 = (shape["way"] as Vector2).orthogonal() * width * (1.0 - p)
			draw_colored_polygon(PackedVector2Array([shape["to"] + side_way * 0.3, out_at, shape["to"] - side_way * 0.3 + Vector2(0.1, 0.1)]), color)
		"clod":

			var time: float = shape["age"]
			var at: Vector2 = shape["from"] + shape["vel"] * time + Vector2(0, 900.0) * time * time * 0.5
			var s: float = shape["size"]
			draw_rect(Rect2(at - Vector2(s, s) * 0.5, Vector2(s, s * 0.8)), Color(shape["color"], 1.0 - p * p))
			draw_rect(Rect2(at - Vector2(s, s) * 0.5, Vector2(s, s * 0.8)), Color(0.18, 0.12, 0.08, 1.0 - p * p), false, 1.5)
		"tear_half":

			var rect: Rect2 = shape["rect"]
			var side: float = shape["side"]
			var pivot:= Vector2(rect.get_center().x, rect.end.y)
			var move:= Vector2(side * 46.0 * p, 30.0 * p * p)
			var turn:= side * 0.35 * p
			var pts:= Effects.tear_points(rect, side)
			var moved:= PackedVector2Array()
			for point in pts:
				moved.append(pivot + (point - pivot).rotated(turn) + move)
			draw_colored_polygon(moved, Color(color, color.a * 0.95))
			moved.append(moved[0])
			draw_polyline(moved, Color(0.3, 0.1, 0.08, color.a), 2.0, true)
		"tear_line":
			var rect2: Rect2 = shape["rect"]
			var line_pts:= Effects.tear_points(rect2, 1.0).slice(1, -1)
			draw_polyline(line_pts, color, 5.0 * (1.0 - p) + 1.0, true)
		_:

			_draw_trick(shape, p, color)







const BEHIND_TIME:= 0.6



func behind_strike(view: CombatantView) -> void:
	if not enabled or not card_fx or not is_instance_valid(view):
		return
	var rect:= view.body.get_global_rect()
	var label:= UI.make_label(L.t("fx.behind"), 40)
	label.name = "BehindStrike"
	label.add_theme_color_override("font_color", BEHIND_COLOR)
	label.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02))
	label.add_theme_constant_override("outline_size", 10)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_label(label)
	label.reset_size()
	label.position = Vector2(clampf(rect.get_center().x - label.size.x / 2, 4.0, maxf(size.x, 1280.0) - label.size.x - 4.0),
		maxf(rect.position.y - label.size.y - 84.0, 4.0))
	label.pivot_offset = label.size / 2
	label.scale = Vector2(1.6, 1.6)
	label.rotation = -0.08
	var tween:= create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, t(0.1)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(t(0.3))
	tween.tween_property(label, "modulate:a", 0.0, t(BEHIND_TIME - 0.4))
	tween.tween_callback(label.queue_free)

	var center:= rect.get_center()
	_add({ "kind": "line", "from": center + Vector2(34, -40), "to": center + Vector2(-30, 36), "color": BEHIND_COLOR, "width": 7.0, "life": 0.3 })
	_add({ "kind": "line", "from": center + Vector2(34, -40), "to": center + Vector2(-30, 36), "color": Color(1, 1, 0.92), "width": 2.5, "life": 0.22 })
	_burst("spark", center, BEHIND_COLOR, 8, 40.0, 0.3)
	shake(5.0, 0.1)
	if on_behind.is_valid():
		on_behind.call(view)















const TRICK_MAX:= 0.6

const TRICKS:= {
	"knock_stars": 0.5, "knock_burst": 0.5, "block_stop": 0.4, "parry": 0.4, "bare_slash": 0.6, "armor_shatter": 0.55,
	"rage": 0.5, "moved": 0.45, "flag": 0.6, "command": 0.55, "poison_smoke": 0.55, "poison_bubbles": 0.5,
	"arrow_line": 0.25, "arrow_rain": 0.55, "focus": 0.45, "pierce": 0.5, "poison_swell": 0.5, "venom_pop": 0.45,
	"hide": 0.45, "assassin": 0.55, "crumble": 0.6, "coins": 0.55, "clue": 0.45, "fence_stake": 0.45, "fence_gold": 0.45,
	"siege_ballista": 0.4, "siege_catapult": 0.55, "siege_ram": 0.4, "trap_snap": 0.4, "trap_pit": 0.5, "trap_smoke": 0.55,
	"keg_blast": 0.55, "lasting_glow": 0.4,

	"overflow_cut": 0.4,

	"c_sh_over_shield": 0.5, "c_sh_knock_down": 0.5, "c_sh_x_guard": 0.6, "c_sh_unmoving": 0.5, "c_sh_iron_charge": 0.5,
	"c_stand": 0.55, "c_sh_cut_between": 0.4, "c_sh_challenge": 0.55, "c_shield_strike": 0.55, "c_shr_unbroken": 0.55,
	"c_shr_proxy_vow": 0.6, "c_shr_heavy_shield": 0.55,
	"c_sw_x_flurry": 0.6, "c_sw_cut_down": 0.4, "c_sw_read_cut": 0.5, "c_flurry": 0.4, "c_sw_mince": 0.5, "c_coup_de_grace": 0.6,
	"c_sw_bare_cut": 0.45, "c_return_cut": 0.45, "c_sw_dancing_blade": 0.55, "c_swr_mastery": 0.4, "c_swr_demon": 0.45, "c_swr_flowing": 0.6,
	"c_ax_behead": 0.45, "c_crushing_blow": 0.5, "c_ax_x_overhead": 0.6, "c_shatter": 0.55, "c_ax_skull_split": 0.5, "c_frenzy": 0.4,
	"c_take_down": 0.5, "c_ax_berserk": 0.55, "c_ax_whirl": 0.55, "c_axr_split": 0.5, "c_axr_blood_mad": 0.6, "c_axr_blade_eater": 0.35,
	"c_lc_split_line": 0.5, "c_lc_trample": 0.6, "c_lc_three_steps": 0.6, "c_lc_long_charge": 0.6, "c_lc_hoof_wave": 0.6, "c_lc_runup": 0.6,
	"c_lc_circle": 0.5, "c_lc_scatter": 0.5, "c_lc_hoof_strike": 0.5, "c_lcr_first_glory": 0.55, "c_lcr_maneuver": 0.4, "c_lcr_rut": 0.6,
	"c_sp_skewer": 0.3, "c_sp_disorder": 0.5, "c_sp_long_sweep": 0.35, "c_sp_stir": 0.55, "c_sp_hook_spear": 0.5, "c_sp_break_thrust": 0.35,
	"c_pike_wall": 0.6, "c_sp_chain_thrust": 0.55, "c_sp_ready_thrust": 0.55, "c_sp_throw": 0.55, "c_spr_disarray": 0.45, "c_spr_breach": 0.6, "c_spr_forest": 0.6,
	"c_spr_disarray_ping": 0.3,

	"c_bn_all_out": 0.55, "c_bn_hold": 0.5, "c_bn_x_forward": 0.55, "c_bn_under_flag": 0.6, "c_aegis": 0.5, "c_war_cry": 0.5,
	"c_command": 0.45, "c_rally_flag": 0.55, "c_bn_rouse": 0.55, "c_bnr_unfallen": 0.6, "c_bnr_sharp_order": 0.45, "c_bnr_last_flag": 0.55,
	"c_sd_spread": 0.5, "c_sd_shadow_shot": 0.5, "c_sd_choke": 0.55, "c_poison_rain": 0.55, "c_shadow_veil": 0.55, "c_pin_arrow": 0.4,
	"c_shadow_bind": 0.5, "c_shadow_run": 0.45, "c_night_archer": 0.5, "c_sdr_miasma_arrow": 0.5, "c_sdr_eclipse": 0.5, "c_sdr_night_hunter": 0.55,
	"c_bw_x_volley": 0.55, "c_bw_rain": 0.55, "c_bw_longbow": 0.55, "c_quick_draw": 0.45, "c_rapid": 0.45, "c_arrow_rain": 0.55,
	"c_scatter_shot": 0.45, "c_sure_shot": 0.5, "c_bw_taut": 0.5, "c_bwr_quiver": 0.45, "c_bwr_sky": 0.55, "c_bwr_thousandth": 0.6,
	"c_sn_charged_shot": 0.5, "c_bw_head": 0.5, "c_sn_x_hold": 0.55, "c_killing_stance": 0.45, "c_read_move": 0.45, "c_one_arrow": 0.55,
	"c_ricochet": 0.5, "c_vital_shot": 0.45, "c_head_hunt": 0.5, "c_snr_sight": 0.45, "c_snr_last": 0.6, "c_snr_hawk": 0.5,
	"c_rgv_boil_down": 0.5, "c_rgv_grip": 0.5, "c_rgv_burst_sac": 0.45, "c_rg_corrode": 0.5, "c_rg_venom_end": 0.55, "c_rg_miasma_jar": 0.55,
	"c_rg_contagion": 0.5, "c_rg_venom_swamp": 0.55, "c_rg_venom_veil": 0.5, "c_rg_scent_mask": 0.5, "c_rgvr_snake": 0.55, "c_rgvr_venom_cloak": 0.5,
	"c_rgv_x_venom": 0.55,

	"c_rgd_take_back": 0.5, "c_rgd_one_stab": 0.6, "c_rgd_wring": 0.5, "c_rg_backstab": 0.45, "c_rg_shadow_hide": 0.5, "c_rg_stabs": 0.4,
	"c_rg_throat": 0.45, "c_rg_vital_stab": 0.45, "c_rg_final_stab": 0.6, "c_rgdr_blind_walk": 0.5, "c_rgdr_blade_dance": 0.5, "c_rgdr_shadow_lord": 0.55,
	"c_rgt_x_grab": 0.55, "c_rgt_trick": 0.5, "c_rgt_blind": 0.5, "c_rg_pickpocket": 0.4, "c_rg_lift": 0.5, "c_rg_switch": 0.35,
	"c_rg_snatch": 0.4, "c_rg_confuse": 0.45, "c_rg_smoke_bomb": 0.55, "c_rgtr_sense": 0.4, "c_rgtr_sweep": 0.55, "c_rgtr_shadow_hand": 0.5,

	"c_rgt_treasure": 0.45, "c_rg_sleeve": 0.45, "c_rg_scavenge": 0.5, "c_rgtr_mirror": 0.45,
	"c_enf_siege": 0.55, "c_enf_push": 0.5, "c_enf_sortie": 0.5, "c_en_big_fence": 0.5, "c_en_abatis_camp": 0.55, "c_en_ballista": 0.55,
	"c_en_catapult": 0.55, "c_en_ram": 0.55, "c_en_rampart": 0.45, "c_enfr_fortress": 0.5, "c_enfr_master": 0.5, "c_enfr_overnight": 0.5,
	"c_ent_lure": 0.5, "c_ent_snap_all": 0.4, "c_ent_x_snares": 0.55, "c_en_bear_trap": 0.45, "c_en_hunting_ground": 0.55, "c_en_lure_in": 0.5,
	"c_en_cornered": 0.55, "c_en_trap_chain": 0.45, "c_en_reset": 0.4, "c_entr_master": 0.5, "c_entr_lord": 0.5, "c_entr_net": 0.5,
	"c_enp_big_keg": 0.55, "c_enp_chain": 0.55, "c_enp_x_all": 0.55, "c_en_time_keg": 0.5, "c_en_magazine": 0.45, "c_en_fuse": 0.55,
	"c_en_chain_blast": 0.45, "c_en_demolish": 0.45, "c_en_scorch": 0.55, "c_enpr_child": 0.45, "c_enpr_chain": 0.45, "c_enpr_big": 0.6,

	"c_necro_bone_bolt": 0.45, "c_necro_hex": 0.5, "c_necro_shroud": 0.5, "c_necro_bone_burst": 0.5, "c_necro_bone_wall": 0.5,
	"c_necro_whisper": 0.6, "c_necro_soul_sip": 0.6, "c_necro_corpse_storm": 0.6, "c_necro_dead_king": 0.6,
	"c_necro_dead_march": 0.55, "c_necro_death_mark": 0.45, "c_necro_grave_chill": 0.6, "c_necro_deepen": 0.5, "c_necro_dead_line": 0.5,
	"c_necro_carve": 0.45, "c_necro_final_curse": 0.55, "c_necro_undying": 0.5, "c_necro_bone_order": 0.5, "c_necro_rebuild": 0.5,
	"c_necro_shave": 0.55, "c_necro_corpse_gather": 0.5, "c_necro_corpse_shield": 0.5, "c_necro_corpse_puppet": 0.55,
	"c_necro_rot_wall": 0.5, "c_necro_corpse_chain": 0.6, "c_necro_reap": 0.5, "c_necro_bone_spear": 0.45, "c_necro_bone_blast": 0.6, "c_necro_dead_shield": 0.55,
	"c_necro_blood_altar": 0.5, "c_necro_brand": 0.45, "c_necro_soul_vessel": 0.45, "c_necro_doom": 0.6, "c_necro_soul_storm": 0.6,
	"c_necro_hades_gate": 0.6, "c_necro_soul_torrent": 0.5,
	"c_necro_knight_shield": 0.55, "c_necro_knight_charge": 0.5, "c_necro_knight_guard": 0.5,
	"c_necro_cling": 0.5, "c_necro_mad_bone": 0.5, "c_necro_beckon": 0.55, "c_necro_veil": 0.5, "c_necro_drain": 0.55, "c_necro_bone_storm": 0.55,
	"c_necro_strangle": 0.45,
	"c_necro_last_cry": 0.55, "c_necro_bone_bullet": 0.4, "c_necro_reaper_scythe": 0.55, "c_necro_death_chain": 0.45, "c_necro_hades_avatar": 0.6,
	"c_necro_bone_proxy": 0.45,
	"c_necro_r_legion": 0.6, "c_necro_r_fusion": 0.6, "c_necro_r_march_song": 0.55, "c_necro_r_copies": 0.55, "c_necro_r_rebirth": 0.6,
	"c_necro_r_doom_bell": 0.6, "c_necro_r_soul_scale": 0.55, "c_necro_r_possess": 0.45, "c_necro_r_kingdom": 0.6, "c_necro_r_death_dance": 0.6,

	"necro_crumble": 0.45, "necro_corpse_rise": 0.55, "necro_soul_gain": 0.5, "necro_soul_spend": 0.45, "necro_rise": 0.5,
	"necro_altar": 0.6, "necro_brand_burst": 0.5, "necro_bell_tick": 0.45, "necro_bell_toll": 0.6, "necro_undying_saved": 0.5,
	"necro_cling_tick": 0.4, "necro_kingdom_rise": 0.55,
}
const KNOCK_COLOR:= Color(1.0, 0.9, 0.35)
const PARRY_COLOR:= Color(0.55, 0.8, 1.0)
const SHADOW_COLOR:= Color(0.25, 0.15, 0.4, 0.6)
const COIN_COLOR:= Color(1.0, 0.82, 0.25)
const TRAP_SMOKE_COLOR:= Color(0.62, 0.35, 0.85, 0.5)
const EMBER_COLOR:= Color(1.0, 0.72, 0.25)

const KEG_CHAIN_GAP:= 0.12


static var trick_log: Array = []

var on_sound: Callable

var keg_chain_at:= -100000
var keg_chain_n:= 0



static func card_fx_on() -> bool:
	return enabled and card_fx



func _rect_of(at) -> Rect2:
	if at is CombatantView:
		return (at as CombatantView).body.get_global_rect() if is_instance_valid(at) else Rect2()
	if at is Control:
		return (at as Control).get_global_rect() if is_instance_valid(at) else Rect2()
	if at is Rect2:
		return at
	if at is Vector2:
		return Rect2(at - Vector2(30, 30), Vector2(60, 60))
	return Rect2()



func sound(sound_name: String, pitch: float = 1.0, delay: float = 0.0) -> void:
	if not on_sound.is_valid():
		return
	if delay <= 0.0:
		on_sound.call(sound_name, pitch)
		return
	var tween:= create_tween()
	tween.tween_interval(delay)
	tween.tween_callback(func():
		if on_sound.is_valid():
			on_sound.call(sound_name, pitch))



func _flash_rect(rect: Rect2, color: Color, life: float = 0.3, delay: float = 0.0) -> void:
	_add({ "kind": "flash", "rect": rect.grow(4), "color": color, "life": life, "delay": delay })



func _pop_ring(at: Vector2, color: Color, radius: float = 26.0, delay: float = 0.0, life: float = 0.3) -> void:
	_add({ "kind": "ring", "to": at, "radius": radius, "color": color, "width": 4.0, "life": life, "delay": delay })




func trick(kind: String, at, opts: Dictionary = {}) -> bool:
	if not card_fx_on() or not TRICKS.has(kind):
		return false
	var d:= t(float(opts.get("delay", 0.0)))
	var small: bool = opts.get("small", false)
	var views: Array = at if at is Array else [at]
	views = views.filter(func(one): return one != null and (not (one is Object) or is_instance_valid(one)))
	if views.is_empty():
		return false
	var rect:= _rect_of(views[0])
	var c:= rect.get_center()
	var feet:= Vector2(c.x, rect.end.y - 6.0)
	var head:= Vector2(c.x, rect.position.y + 6.0)
	match kind:
		"knock_stars":

			_add({ "kind": "orbit", "to": head + Vector2(0, -6), "count": clampi(int(opts.get("n", 1)), 1, 6), "radius": 30.0,
				"color": KNOCK_COLOR, "life": 0.5, "delay": d })
		"knock_burst":

			for n in 6:
				var way:= Vector2.RIGHT.rotated(TAU * n / 6.0 - PI / 2)
				_add({ "kind": "star", "from": head, "to": head + way * 70.0, "size": 9.0, "color": KNOCK_COLOR, "life": 0.45, "delay": d })
			_add({ "kind": "ring", "to": head, "radius": 60.0, "color": KNOCK_COLOR, "width": 5.0, "life": 0.3, "delay": d })
			_flash_rect(rect, Color(1, 1, 0.8, 0.35), 0.2, d)
			sound("fx_bash", 0.62, d)
			shake(5.0, 0.12)
		"block_stop":

			_add({ "kind": "shield", "to": c, "radius": 52.0, "color": Color(0.85, 0.92, 1.0), "width": 5.0, "life": 0.35, "delay": d })
			_flash_rect(rect, Color(0.7, 0.85, 1.0, 0.4), 0.22, d)
			_burst("spark", c + Vector2(rect.size.x * 0.3, 0), Color(1, 1, 0.85), 6, 36.0, 0.25, d)
			sound("fx_guard", 1.35, d)
		"parry":

			var foe_rect:= _rect_of(opts["to"]) if opts.has("to") else rect
			var meet:= c.lerp(foe_rect.get_center(), 0.35)
			_burst("spark", meet, Color(1, 1, 0.85), 10, 46.0, 0.3, d)
			_add({ "kind": "arc", "to": meet, "radius": 34.0, "color": PARRY_COLOR, "width": 5.0, "life": 0.25, "delay": d, "spin": 1.0 })
			_add({ "kind": "glow", "to": meet, "radius": 12.0, "color": Color(1, 1, 1, 0.8), "life": 0.15, "delay": d })
			sound("fx_guard", 1.9, d)
		"bare_slash":

			var i:= int(opts.get("n", 0))
			var shift:= Vector2(-8.0 + 7.0 * (i % 4), -12.0 + 9.0 * (i % 3))
			_add({ "kind": "line", "from": c + shift + Vector2(-36, -30), "to": c + shift + Vector2(34, 30), "color": Color(1, 0.95, 0.9, 0.9),
				"width": 2.0 if small else 3.5, "life": 0.6, "delay": d })
		"armor_shatter":

			var badge:= Vector2(rect.end.x - 14.0, rect.position.y + 12.0)
			_burst("shard", badge, ARMOR_COLOR, 6 if small else 12, 60.0, 0.45, d)
			_clods(badge, 1.0, 3 if small else 6, 0.5, d)
			_add({ "kind": "ring", "to": badge, "radius": 40.0, "color": ARMOR_COLOR, "width": 4.0, "life": 0.25, "delay": d })
			if not small:
				sound("armor_hit", 0.62, d)
				shake(5.0, 0.12)
		"rage":

			_flash_rect(rect, Color(1.0, 0.2, 0.15, 0.4), 0.35, d)
			_add({ "kind": "ring", "to": c, "radius": 80.0, "color": Color(1.0, 0.3, 0.2), "width": 6.0, "life": 0.4, "delay": d })
		"moved":

			var side:= float(opts.get("side", 1.0))
			for n in 3:
				_add({ "kind": "dust", "to": feet + Vector2(side * (-10.0 - 14.0 * n), 0), "radius": 12.0 + 4.0 * n, "color": DUST_COLOR,
					"life": 0.4, "delay": d + t(0.02 * n) })
			_add({ "kind": "chevron", "to": Vector2(c.x, rect.end.y + 14.0), "side": side, "color": Color(1.0, 0.85, 0.45), "life": 0.4, "delay": d })
		"flag":

			_add({ "kind": "flag", "to": Vector2(rect.position.x + rect.size.x * 0.2, rect.end.y - 4.0), "height": rect.size.y * 0.95,
				"color": Color(0.85, 0.2, 0.18), "life": 0.6, "delay": d })
			sound("fx_rally", 1.15, d)
		"command":

			var sorted:= views.duplicate()
			sorted.sort_custom(func(a, b): return _rect_of(a).position.x < _rect_of(b).position.x)
			for i in sorted.size():
				var r:= _rect_of(sorted[i])
				_flash_rect(r, Color(1.0, 0.92, 0.5, 0.45), 0.25, d + t(0.06 * mini(i, 4)))
				_pop_ring(r.get_center(), RALLY_COLOR, 50.0, d + t(0.06 * mini(i, 4)), 0.25)
		"poison_smoke":

			for n in 4:
				_add({ "kind": "puff", "to": c + Vector2(-24.0 + 16.0 * n, 10.0), "radius": 14.0 + 3.0 * n, "rise": 50.0,
					"color": Color(POISON_COLOR, 0.45), "life": 0.5, "delay": d + t(0.015 * n) })
		"poison_bubbles":

			for n in 5:
				var spot:= c + Vector2(-30.0 + 15.0 * n, 18.0 - 10.0 * (n % 2))
				_add({ "kind": "bubble", "to": spot, "radius": 7.0 + 2.0 * (n % 3), "color": POISON_COLOR, "life": 0.4, "delay": d + t(0.02 * n) })
		"overflow_cut":

			var next_rect:= _rect_of(opts["to"]) if opts.has("to") else rect
			_add({ "kind": "streak", "from": c, "to": next_rect.get_center(), "color": BLADE_COLOR, "width": 4.0, "life": 0.22, "delay": d })
			_slash(next_rect.get_center(), 0.6, 120.0, BLADE_COLOR, 6.0, 0.25, d + t(0.12))
		"arrow_line":

			var to_rect:= _rect_of(opts["to"]) if opts.has("to") else rect
			_add({ "kind": "streak", "from": c, "to": to_rect.get_center(), "color": Color(1.0, 0.97, 0.85), "width": 2.0, "life": 0.2, "delay": d })
		"arrow_rain":

			for v in views:
				var r:= _rect_of(v)
				for n in 4:
					var off:= Vector2(rng.randf_range(-30.0, 30.0), rng.randf_range(-10.0, 18.0))
					_add({ "kind": "arrow", "from": r.get_center() + off + Vector2(-70.0, -300.0), "to": r.get_center() + off, "color": Color(0.95, 0.9, 0.8),
						"width": 2.5, "life": 0.22, "delay": d + t(0.05 * n + rng.randf_range(0.0, 0.06)) })
		"focus":

			_add({ "kind": "ring", "to": c, "radius": 90.0, "color": Color(0.6, 1.0, 0.75), "width": 3.0, "life": 0.4, "delay": d, "shrink": true })
		"pierce":

			var way:= float(opts.get("side", 1.0))
			_add({ "kind": "line", "from": c - Vector2(way * 160.0, 0), "to": c + Vector2(way * 260.0, 0), "color": Color(1, 1, 0.92), "width": 3.0 if small else 6.0,
				"life": 0.3, "delay": d })
			_add({ "kind": "line", "from": c - Vector2(way * 160.0, 0), "to": c + Vector2(way * 260.0, 0), "color": Color(0.6, 1.0, 0.85, 0.6),
				"width": 8.0 if small else 16.0, "life": 0.25, "delay": d + t(0.03) })
			if not small:
				_add({ "kind": "glow", "to": c + Vector2(way * 40.0, 0), "radius": 22.0, "color": Color(1, 1, 1, 0.7), "life": 0.2, "delay": d + t(0.12) })
				sound("fx_bash", 0.55, d + t(0.12))
		"poison_swell":

			var badge:= Vector2(c.x, rect.end.y - 18.0)
			for n in 2:
				_add({ "kind": "drop_icon", "to": badge, "size": 14.0 + 10.0 * n, "color": POISON_COLOR, "life": 0.3, "delay": d + t(0.17 * n) })
				_add({ "kind": "ring", "to": badge, "radius": 40.0 + 14.0 * n, "color": POISON_COLOR, "width": 4.0, "life": 0.3, "delay": d + t(0.17 * n) })
		"venom_pop":

			for v in views:
				var r:= _rect_of(v)
				_burst("bubble_pop", r.get_center(), POISON_COLOR, 8, 50.0, 0.35, d)
				_add({ "kind": "glow", "to": r.get_center(), "radius": 30.0, "color": Color(POISON_COLOR, 0.5), "life": 0.3, "delay": d })
			sound("poison", 0.8, d)
		"hide":

			for n in 3:
				_add({ "kind": "puff", "to": c + Vector2(-20.0 + 20.0 * n, 20.0), "radius": 20.0, "rise": 20.0, "color": SHADOW_COLOR,
					"life": 0.4, "delay": d + t(0.03 * n) })
		"assassin":

			_add({ "kind": "dim", "color": Color(0, 0, 0.04, 0.4), "life": 0.3, "delay": d })
			_add({ "kind": "line", "from": c + Vector2(60, -70), "to": c + Vector2(-56, 64), "color": Color(1, 1, 1), "width": 5.0, "life": 0.4, "delay": d + t(0.05) })
			_add({ "kind": "line", "from": c + Vector2(60, -70), "to": c + Vector2(-56, 64), "color": Color(0.8, 0.85, 1.0, 0.5), "width": 14.0, "life": 0.3, "delay": d + t(0.05) })
			if opts.get("word", false):
				_word(rect, L.t("fx.assassinate"), Color(0.92, 0.92, 1.0), d)
		"crumble":

			_add({ "kind": "line", "from": c + Vector2(-50, -46), "to": c + Vector2(48, 44), "color": Color(1, 1, 1, 0.95), "width": 3.0, "life": 0.6, "delay": d })
			for n in 10:
				_add({ "kind": "clod", "from": Vector2(rect.position.x + rect.size.x * rng.randf_range(0.15, 0.85), rect.position.y + rect.size.y * rng.randf_range(0.2, 0.7)),
					"vel": Vector2(rng.randf_range(-40.0, 40.0), rng.randf_range(-60.0, 10.0)), "size": rng.randf_range(6.0, 12.0),
					"color": Color(0.45, 0.42, 0.45), "life": 0.4, "delay": d + t(0.1 + 0.01 * n) })
			_add({ "kind": "dust", "to": feet, "radius": 26.0, "color": DUST_COLOR, "life": 0.4, "delay": d + t(0.18) })
		"coins":

			var to_rect:= _rect_of(opts["to"]) if opts.has("to") else rect
			for n in 5:
				_add({ "kind": "coin", "from": c + Vector2(rng.randf_range(-16.0, 16.0), 0), "to": to_rect.get_center() + Vector2(rng.randf_range(-10.0, 10.0), -10.0),
					"lift": 90.0 + 12.0 * n, "color": COIN_COLOR, "life": 0.35, "delay": d + t(0.04 * n) })
			sound("ui_coin", 1.2, d + t(0.35))
		"clue":

			_burst("spark", head, COIN_COLOR, 8, 34.0, 0.35, d)
			_add({ "kind": "star", "from": head, "to": head + Vector2(0, -24), "size": 10.0, "color": COIN_COLOR, "life": 0.4, "delay": d })
		"fence_stake":

			for n in 4:
				var x:= rect.position.x + rect.size.x * (0.15 + 0.23 * n)
				_add({ "kind": "stake", "to": Vector2(x, rect.end.y), "height": rect.size.y * 0.85, "color": Color(0.62, 0.45, 0.28), "life": 0.3, "delay": d + t(0.04 * n) })
				_add({ "kind": "dust", "to": Vector2(x, rect.end.y), "radius": 10.0, "color": DUST_COLOR, "life": 0.3, "delay": d + t(0.04 * n + 0.08) })
		"fence_gold":

			_flash_rect(rect, Color(1.0, 0.85, 0.3, 0.55), 0.4, d)
			_burst("spark", rect.get_center(), COIN_COLOR, 8, 40.0, 0.35, d)
		"siege_ballista":

			var to_rect:= _rect_of(opts["to"]) if opts.has("to") else rect
			_add({ "kind": "arrow", "from": c, "to": to_rect.get_center(), "color": Color(0.85, 0.7, 0.45), "width": 7.0, "life": 0.2, "delay": d, "arc": 14.0 })
			_burst("spark", to_rect.get_center(), Color(1, 0.9, 0.6), 8, 44.0, 0.2, d + t(0.18))
		"siege_catapult":

			var to_rect:= _rect_of(opts["to"]) if opts.has("to") else rect
			_add({ "kind": "coin", "from": c + Vector2(0, -30), "to": to_rect.get_center(), "lift": 220.0, "color": Color(0.55, 0.52, 0.5), "size": 14.0, "life": 0.35, "delay": d })
			_clods(Vector2(to_rect.get_center().x, to_rect.end.y - 8.0), 1.0, 7, 0.25, d + t(0.3))
			var later:= create_tween()
			later.tween_interval(d + t(0.3))
			later.tween_callback(shake.bind(9.0, 0.15))
		"siege_ram":

			var to_rect:= _rect_of(opts["to"]) if opts.has("to") else rect
			var hit:= Vector2(to_rect.position.x, to_rect.get_center().y)
			_add({ "kind": "ring", "to": hit, "radius": 80.0, "color": Color(1.0, 0.85, 0.55), "width": 8.0, "life": 0.3, "delay": d })
			_clods(Vector2(hit.x, to_rect.end.y - 8.0), 1.0, 8, 0.4, d)
			shake(11.0, 0.18)
		"trap_snap":

			_add({ "kind": "jaw", "to": feet, "color": Color(0.75, 0.75, 0.8), "life": 0.35, "delay": d })
			_burst("spark", feet, Color(1, 0.95, 0.8), 6, 30.0, 0.25, d + t(0.08))
		"trap_pit":

			_add({ "kind": "pit", "to": feet, "radius": rect.size.x * 0.42, "color": Color(0.1, 0.07, 0.05, 0.8), "life": 0.5, "delay": d })
			_clods(feet + Vector2(0, -6), -1.0, 4, 0.35, d)
			_clods(feet + Vector2(0, -6), 1.0, 4, 0.35, d)
		"trap_smoke":

			for n in 5:
				_add({ "kind": "puff", "to": feet + Vector2(-30.0 + 15.0 * n, -10.0), "radius": 16.0, "rise": 60.0, "color": TRAP_SMOKE_COLOR,
					"life": 0.5, "delay": d + t(0.01 * n) })
		"keg_blast":

			var now:= Time.get_ticks_msec()
			keg_chain_n = keg_chain_n + 1 if now - keg_chain_at < 80 else 0
			keg_chain_at = now
			d += t(KEG_CHAIN_GAP * mini(keg_chain_n, 4))
			_add({ "kind": "keg", "to": c + Vector2(0, rect.size.y * 0.15), "size": 16.0, "color": Color(0.55, 0.35, 0.2), "life": 0.12, "delay": d })
			var bang:= d + t(0.1)
			_add({ "kind": "glow", "to": c, "radius": 60.0, "color": Color(1.0, 0.97, 0.8, 0.85), "life": 0.18, "delay": bang })
			_add({ "kind": "ring", "to": c, "radius": 110.0, "color": FIRE_COLOR, "width": 10.0, "life": 0.35, "delay": bang })
			_burst("spark", c, EMBER_COLOR, 18, 120.0, 0.42, bang)
			_clods(feet, 1.0, 4, 0.4, bang)
			_clods(feet, -1.0, 4, 0.4, bang)
			for side_view in opts.get("sides", []):
				if side_view == null or (side_view is Object and not is_instance_valid(side_view)):
					continue
				var to:= _rect_of(side_view).get_center()
				_add({ "kind": "line", "from": c, "to": to, "color": Color(FIRE_COLOR, 0.8), "width": 14.0, "life": 0.3, "delay": bang + t(0.04) })
				_add({ "kind": "glow", "to": to, "radius": 34.0, "color": Color(EMBER_COLOR, 0.55), "life": 0.3, "delay": bang + t(0.1) })
			var boom:= create_tween()
			boom.tween_interval(bang)
			boom.tween_callback(shake.bind(14.0, 0.25))
		"lasting_glow":

			_add({ "kind": "glow", "to": c, "radius": 14.0, "color": Color(RALLY_COLOR, 0.6), "life": 0.35, "delay": d })
			_pop_ring(c, RALLY_COLOR, 22.0, d, 0.3)
		_:

			_card_trick(kind, views, opts, d)
	trick_log.append(kind)
	if trick_log.size() > 40:
		trick_log.pop_front()
	return true











const STEEL_COLOR:= Color(0.78, 0.84, 0.95)
const BLOOD_COLOR:= Color(0.88, 0.12, 0.1)
const WATER_COLOR:= Color(0.45, 0.78, 1.0)
const BLADE_COLOR:= Color(1.0, 1.0, 0.94)
const HOOF_COLOR:= Color(0.32, 0.22, 0.14, 0.9)
const CHALLENGE_COLOR:= Color(1.0, 0.25, 0.2)



func _views_in(opts: Dictionary, key: String, fallback: Array) -> Array:
	var got = opts.get(key, null)
	var list: Array = got if got is Array and not (got as Array).is_empty() else fallback
	return list.filter(func(one): return one != null and (not (one is Object) or is_instance_valid(one)) and _rect_of(one).size != Vector2.ZERO)



func _shake_at(delay: float, power: float, seconds: float = 0.15) -> void:
	if delay <= 0.0:
		shake(power, seconds)
		return
	var later:= create_tween()
	later.tween_interval(delay)
	later.tween_callback(shake.bind(power, seconds))



func _slash(at: Vector2, angle: float, length: float, color: Color, width: float, life: float, delay: float) -> void:
	var way:= Vector2.RIGHT.rotated(angle) * length * 0.5
	_add({ "kind": "line", "from": at - way, "to": at + way, "color": color, "width": width, "life": life, "delay": delay })



func _beside(view, allies: Array) -> Array:
	var x:= _rect_of(view).get_center().x
	var left = null
	var right = null
	for one in allies:
		if one == view:
			continue
		var ox:= _rect_of(one).get_center().x
		if ox < x and (left == null or ox > _rect_of(left).get_center().x):
			left = one
		elif ox > x and (right == null or ox < _rect_of(right).get_center().x):
			right = one
	return [left, right].filter(func(one): return one != null)


func _card_trick(kind: String, views: Array, opts: Dictionary, d: float) -> void:
	var u:= _rect_of(views[0])
	var uc:= u.get_center()
	var to_view = opts.get("to", null)
	var tr:= _rect_of(to_view) if to_view != null and (not (to_view is Object) or is_instance_valid(to_view)) else Rect2()
	if tr.size == Vector2.ZERO:
		tr = u
		to_view = views[0]
	var tc:= tr.get_center()
	var side:= 1.0 if tc.x >= uc.x else -1.0
	var top:= Vector2(tc.x, tr.position.y)
	var feet:= Vector2(tc.x, tr.end.y - 6.0)
	var uhead:= Vector2(uc.x, u.position.y)
	var ufeet:= Vector2(uc.x, u.end.y - 6.0)
	var targets:= _views_in(opts, "targets", [to_view])
	var foes:= _views_in(opts, "foes", targets)
	var allies:= _views_in(opts, "allies", [views[0]])
	var moved:= _views_in(opts, "moved", targets)
	var n:= clampi(int(opts.get("n", 1)), 1, 8)
	var steps:= clampi(int(opts.get("steps", 0)), 0, 6)
	match kind:

		"c_sh_over_shield":

			_add({ "kind": "shield", "to": uc + Vector2(side * 30.0, 0), "radius": 46.0, "color": STEEL_COLOR, "width": 5.0, "life": 0.3, "delay": d })
			_add({ "kind": "line", "from": uc, "to": tc, "color": Color(GUARD_COLOR, 0.85), "width": 12.0, "life": 0.25, "delay": d + t(0.08) })
			_add({ "kind": "shield", "to": tc, "radius": 34.0, "color": GUARD_COLOR, "width": 4.0, "life": 0.25, "delay": d + t(0.16) })
			_add({ "kind": "ring", "to": tc, "radius": 64.0, "color": GUARD_COLOR, "width": 7.0, "life": 0.3, "delay": d + t(0.2) })
			_burst("spark", tc, STEEL_COLOR, 8, 46.0, 0.25, d + t(0.2))
			sound("fx_bash", 0.68, d + t(0.2))
			_shake_at(d + t(0.2), 6.0, 0.12)
		"c_sh_knock_down":

			_add({ "kind": "ring", "to": tc, "radius": 54.0, "color": KNOCK_COLOR, "width": 6.0, "life": 0.25, "delay": d })
			_flash_rect(tr, Color(1, 1, 0.8, 0.35), 0.2, d)
			for i in 3:
				_add({ "kind": "star", "from": tc, "to": top + Vector2(-26.0 + 26.0 * i, -26.0 - 8.0 * (i % 2)), "size": 9.0, "color": KNOCK_COLOR,
					"life": 0.35, "delay": d + t(0.05 + 0.04 * i) })
			sound("fx_bash", 0.58, d)
			_shake_at(d, 5.0, 0.12)
		"c_sh_x_guard":

			for i in mini(allies.size(), 5):
				var r:= _rect_of(allies[i])
				_add({ "kind": "shield", "to": r.get_center() + Vector2(r.size.x * 0.25, 0), "radius": 38.0 + 4.0 * n, "color": GUARD_COLOR,
					"width": 2.5 + 1.2 * n, "life": 0.4, "delay": d + t(0.05 * i) })
			sound("fx_guard", 1.0, d)
		"c_sh_unmoving":

			_add({ "kind": "crack", "to": ufeet, "radius": 70.0, "flat": 0.3, "color": Color(0.35, 0.27, 0.2, 0.9), "life": 0.5, "delay": d })
			_add({ "kind": "ripple", "to": ufeet, "radius": 80.0, "color": STEEL_COLOR, "width": 2.0, "life": 0.4, "delay": d })
			_flash_rect(u, Color(0.7, 0.8, 0.95, 0.3), 0.25, d)
			sound("fx_guard", 0.7, d)
			_shake_at(d, 3.0, 0.1)
		"c_sh_iron_charge":

			_flash_rect(u, Color(0.7, 0.75, 0.85, 0.45), 0.25, d)
			for k in 3:
				_add({ "kind": "streak", "from": uc + Vector2(-side * 90.0, -22.0 + 22.0 * k), "to": uc + Vector2(side * 20.0, -22.0 + 22.0 * k),
					"color": STEEL_COLOR, "width": 3.0, "life": 0.25, "delay": d })
			_add({ "kind": "line", "from": uc, "to": tc, "color": STEEL_COLOR, "width": 14.0, "life": 0.25, "delay": d + t(0.08) })
			_add({ "kind": "shield", "to": tc, "radius": 44.0, "color": GUARD_COLOR, "width": 4.0, "life": 0.3, "delay": d + t(0.18) })
			_add({ "kind": "ring", "to": tc, "radius": 72.0, "color": ARMOR_COLOR, "width": 8.0, "life": 0.3, "delay": d + t(0.18) })
			sound("fx_bash", 0.62, d + t(0.18))
			_shake_at(d + t(0.18), 7.0, 0.14)
		"c_stand":

			_add({ "kind": "glow", "to": uc, "radius": 50.0, "color": Color(GUARD_COLOR, 0.3), "life": 0.35, "delay": d })
			_add({ "kind": "shield", "to": uc, "radius": 60.0, "color": GUARD_COLOR, "width": 5.0, "life": 0.45, "delay": d })
			for other in _beside(views[0], allies):
				var oc:= _rect_of(other).get_center()
				_add({ "kind": "line", "from": uc, "to": oc, "color": Color(0.75, 0.9, 1.0, 0.8), "width": 6.0, "life": 0.4, "delay": d + t(0.08) })
				_add({ "kind": "shield", "to": oc, "radius": 34.0, "color": GUARD_COLOR, "width": 3.0, "life": 0.35, "delay": d + t(0.18) })
			sound("fx_guard", 0.85, d)
		"c_sh_cut_between":

			for k in 3:
				_add({ "kind": "streak", "from": uc + Vector2(-side * 90.0, -20.0 + 20.0 * k), "to": uc, "color": STEEL_COLOR, "width": 3.0, "life": 0.25, "delay": d })
			var front:= uc + Vector2(side * 40.0, 0)
			_add({ "kind": "shield", "to": front, "radius": 48.0, "color": Color(0.85, 0.92, 1.0), "width": 5.0, "life": 0.3, "delay": d + t(0.1) })
			_burst("spark", front, BLADE_COLOR, 8, 40.0, 0.25, d + t(0.1))
			sound("fx_guard", 1.3, d + t(0.1))
		"c_sh_challenge":

			_add({ "kind": "exclaim", "to": uhead + Vector2(0, -44.0), "size": 32.0, "color": CHALLENGE_COLOR, "life": 0.55, "delay": d })
			for i in mini(foes.size(), 6):
				var fc:= _rect_of(foes[i]).get_center()
				_add({ "kind": "streak", "from": fc, "to": uc, "color": Color(CHALLENGE_COLOR, 0.7), "width": 3.0, "life": 0.35, "delay": d + t(0.03 * i) })
			sound("fx_rally", 0.8, d)
		"c_shield_strike":

			_add({ "kind": "line", "from": tc + Vector2(-side * 70.0, -6.0), "to": tc + Vector2(side * 70.0, 6.0), "color": BLADE_COLOR, "width": 8.0, "life": 0.25, "delay": d })
			_add({ "kind": "line", "from": tc + Vector2(-side * 70.0, -6.0), "to": tc + Vector2(side * 70.0, 6.0), "color": Color(GUARD_COLOR, 0.4), "width": 18.0, "life": 0.2, "delay": d })
			_add({ "kind": "orbit", "to": top + Vector2(0, -6.0), "count": 2, "radius": 26.0, "color": KNOCK_COLOR, "life": 0.45, "delay": d + t(0.08) })
			sound("fx_bash", 0.9, d)
		"c_shr_unbroken":

			var wall_at:= Vector2(uc.x + side * (u.size.x * 0.5 + 8.0), u.end.y)
			_add({ "kind": "wall", "to": wall_at, "width": 26.0, "height": u.size.y * 0.9, "color": Color(0.58, 0.55, 0.52, 0.9), "life": 0.55, "delay": d })
			_clods(wall_at, side, 5, 0.4, d + t(0.05))
			_add({ "kind": "dust", "to": wall_at, "radius": 18.0, "color": DUST_COLOR, "life": 0.4, "delay": d + t(0.05) })
			sound("fx_bash", 0.55, d)
			_shake_at(d, 4.0, 0.12)
		"c_shr_proxy_vow":

			var pair:= _beside(views[0], allies)
			_add({ "kind": "glow", "to": uc, "radius": 22.0, "color": Color(COIN_COLOR, 0.5), "life": 0.4, "delay": d })
			for i in pair.size():
				var oc:= _rect_of(pair[i]).get_center()
				_add({ "kind": "line", "from": uc, "to": oc, "color": COIN_COLOR, "width": 3.0, "life": 0.5, "delay": d + t(0.05 * i) })
				_add({ "kind": "glow", "to": oc, "radius": 16.0, "color": Color(COIN_COLOR, 0.5), "life": 0.35, "delay": d + t(0.2) })
			if pair.is_empty():
				_pop_ring(uc, COIN_COLOR, 50.0, d, 0.4)
			sound("fx_rally", 1.2, d)
		"c_shr_heavy_shield":

			_add({ "kind": "line", "from": uhead + Vector2(0, -90.0), "to": uc, "color": STEEL_COLOR, "width": 10.0, "life": 0.12, "delay": d })
			_add({ "kind": "shield", "to": uc, "radius": 56.0, "color": STEEL_COLOR, "width": 6.0, "life": 0.35, "delay": d + t(0.08) })
			_clods(ufeet, 1.0, 4, 0.35, d + t(0.1))
			_clods(ufeet, -1.0, 4, 0.35, d + t(0.1))
			_add({ "kind": "orbit", "to": uhead + Vector2(0, -10.0), "count": 2, "radius": 24.0, "color": KNOCK_COLOR, "life": 0.4, "delay": d + t(0.12) })
			sound("fx_bash", 0.5, d + t(0.1))
			_shake_at(d + t(0.1), 5.0, 0.12)

		"c_sw_x_flurry":

			var cuts:= mini(n, 5)
			for i in cuts:
				_slash(tc, -0.9 + 0.38 * i, 110.0, BLADE_COLOR, 4.0, 0.25, d + t(0.05 * i))
				if i < 3:
					sound("fx_slash", 1.1 + 0.06 * i, d + t(0.05 * i))
			if n >= 3:
				_slash(tc, 0.75, 180.0, Color(1.0, 0.95, 0.7), 10.0, 0.3, d + t(0.05 * cuts))
				_burst("spark", tc, Color(1.0, 0.95, 0.7), 8, 50.0, 0.25, d + t(0.05 * cuts))
		"c_sw_cut_down":

			_slash(tc, 0.85, 210.0, BLADE_COLOR, 9.0, 0.3, d)
			_slash(tc, 0.85, 210.0, Color(1, 1, 1, 0.3), 22.0, 0.25, d)
			if opts.get("bare", false):
				_flash_rect(tr, Color(1.0, 0.15, 0.1, 0.45), 0.3, d + t(0.05))
				_burst("spark", tc, BLOOD_COLOR, 8, 50.0, 0.3, d + t(0.05))
			sound("fx_slash", 0.8, d)
		"c_sw_read_cut":

			var meet:= uc.lerp(tc, 0.4)
			_burst("spark", meet, BLADE_COLOR, 8, 40.0, 0.25, d)
			_add({ "kind": "arc", "to": meet, "radius": 30.0, "color": PARRY_COLOR, "width": 5.0, "life": 0.22, "delay": d, "spin": 1.0 })
			sound("fx_guard", 1.9, d)
			_slash(tc, -0.7, 130.0, BLADE_COLOR, 5.0, 0.25, d + t(0.14))
			_slash(tc, 0.7, 130.0, BLADE_COLOR, 5.0, 0.25, d + t(0.24))
			sound("fx_slash", 1.1, d + t(0.14))
			sound("fx_slash", 1.2, d + t(0.24))
		"c_flurry":

			for i in 4:
				var off:= Vector2(rng.randf_range(-12.0, 12.0), rng.randf_range(-12.0, 12.0))
				_slash(tc + off, rng.randf_range(-1.2, 1.2), 100.0, BLADE_COLOR, 3.5, 0.2, d + t(0.05 * i))
				if i < 3:
					sound("fx_slash", 1.15 + 0.08 * i, d + t(0.05 * i))
		"c_sw_mince":

			for i in 7:
				var off:= Vector2(rng.randf_range(-26.0, 26.0), rng.randf_range(-26.0, 26.0))
				_slash(tc + off, rng.randf_range(-1.4, 1.4), 60.0, BLADE_COLOR, 2.0, 0.22, d + t(0.04 * i))
				_burst("spark", tc + off, BLOOD_COLOR, 3, 30.0, 0.22, d + t(0.04 * i))
			sound("fx_slash", 1.3, d)
		"c_coup_de_grace":

			_add({ "kind": "glow", "to": uc + Vector2(side * 30.0, -20.0), "radius": 10.0, "color": Color(1, 1, 1, 0.9), "life": 0.15, "delay": d })
			_add({ "kind": "line", "from": Vector2(tc.x, tr.position.y - 30.0), "to": Vector2(tc.x, tr.end.y + 20.0), "color": BLADE_COLOR, "width": 6.0, "life": 0.35, "delay": d + t(0.16) })
			_add({ "kind": "line", "from": Vector2(tc.x, tr.position.y - 30.0), "to": Vector2(tc.x, tr.end.y + 20.0), "color": Color(0.85, 0.9, 1.0, 0.4), "width": 16.0, "life": 0.3, "delay": d + t(0.16) })
			sound("fx_slash", 0.7, d + t(0.16))
			if opts.get("killed", false):
				_add({ "kind": "split", "rect": tr, "color": Color(0.9, 0.9, 0.95), "life": 0.35, "delay": d + t(0.24) })
				_burst("shard", tc, Color(0.75, 0.75, 0.8), 8, 50.0, 0.35, d + t(0.24))
		"c_sw_bare_cut":

			for i in 3:
				var y:= -28.0 + 28.0 * i
				_add({ "kind": "line", "from": tc + Vector2(-side * 60.0, y - 8.0), "to": tc + Vector2(side * 60.0, y + 10.0), "color": Color(1.0, 0.95, 0.85),
					"width": 2.0, "life": 0.3, "delay": d + t(0.05 * i) })
			_burst("spark", tc, BLADE_COLOR, 6, 30.0, 0.2, d + t(0.1))
			sound("fx_slash", 1.35, d)
		"c_return_cut":

			_add({ "kind": "ring", "to": uc, "radius": 70.0, "color": PARRY_COLOR, "width": 5.0, "life": 0.4, "delay": d })
			_add({ "kind": "arc", "to": uc + Vector2(side * 30.0, 0), "radius": 50.0, "color": PARRY_COLOR, "width": 6.0, "life": 0.3, "delay": d + t(0.05), "spin": side })
			sound("fx_guard", 1.6, d)
		"c_sw_dancing_blade":

			_add({ "kind": "blades", "to": uc, "count": 4, "radius": 62.0, "color": Color(0.85, 0.92, 1.0), "life": 0.55, "delay": d })
			sound("fx_slash", 1.4, d)
		"c_swr_mastery":

			var edge:= uc + Vector2(side * 34.0, -12.0)
			_add({ "kind": "glow", "to": edge, "radius": 24.0, "color": Color(1, 1, 1, 0.8), "life": 0.3, "delay": d })
			_burst("spark", edge, BLADE_COLOR, 8, 36.0, 0.3, d)
			_slash(tc, 0.6, 150.0, BLADE_COLOR, 6.0, 0.25, d + t(0.1))
			sound("fx_slash", 1.5, d)
		"c_swr_demon":

			var eyes:= uc + Vector2(0, -u.size.y * 0.22)
			for k in 2:
				_add({ "kind": "glow", "to": eyes + Vector2(-9.0 + 18.0 * k, 0), "radius": 6.0, "color": Color(1.0, 0.1, 0.05, 0.95), "life": 0.45, "delay": d })
			_add({ "kind": "ring", "to": uc, "radius": 60.0, "color": BLOOD_COLOR, "width": 4.0, "life": 0.35, "delay": d })
			_flash_rect(u, Color(0.8, 0.0, 0.0, 0.3), 0.3, d)
			sound("fx_rally", 0.6, d)
		"c_swr_flowing":

			for k in 3:
				_add({ "kind": "ripple", "to": ufeet, "radius": 40.0 + 18.0 * k, "color": WATER_COLOR, "width": 2.0, "life": 0.45, "delay": d + t(0.07 * k) })
			sound("fx_guard", 1.5, d)

		"c_ax_behead":

			_add({ "kind": "glow", "to": top + Vector2(-side * 40.0, -50.0), "radius": 10.0, "color": Color(1, 1, 1, 0.9), "life": 0.12, "delay": d })
			_add({ "kind": "arc", "to": tc + Vector2(0, -10.0), "radius": 90.0, "color": BLADE_COLOR, "width": 9.0, "life": 0.3, "delay": d + t(0.06), "spin": side })
			if opts.get("bare", false):
				_flash_rect(tr, Color(1.0, 0.15, 0.1, 0.45), 0.3, d + t(0.12))
				sound("fx_bash", 0.55, d + t(0.12))
				_shake_at(d + t(0.12), 7.0, 0.14)
			sound("fx_slash", 0.75, d + t(0.06))
		"c_crushing_blow":

			_add({ "kind": "line", "from": top + Vector2(0, -120.0), "to": tc + Vector2(0, 20.0), "color": BLADE_COLOR, "width": 12.0, "life": 0.2, "delay": d })
			_add({ "kind": "ripple", "to": feet, "radius": 70.0, "color": Color(0.5, 0.4, 0.3, 0.8), "width": 3.0, "life": 0.35, "delay": d + t(0.1) })
			_clods(feet, 1.0, 5, 0.4, d + t(0.1))
			_clods(feet, -1.0, 5, 0.4, d + t(0.1))
			if opts.get("windup", false):
				_burst("shard", top + Vector2(0, -30.0), Color(1.0, 0.6, 0.2), 8, 50.0, 0.35, d + t(0.1))
			sound("fx_bash", 0.55, d + t(0.1))
			_shake_at(d + t(0.1), 9.0, 0.18)
		"c_ax_x_overhead":

			var hold:= clampf(0.06 * n, 0.06, 0.24)
			_add({ "kind": "glow", "to": uc + Vector2(0, -u.size.y * 0.4), "radius": 16.0 + 4.0 * mini(n, 5), "color": Color(1.0, 0.9, 0.6, 0.8), "life": hold + 0.06, "delay": d })
			_add({ "kind": "line", "from": top + Vector2(0, -130.0), "to": tc + Vector2(0, 30.0), "color": BLADE_COLOR, "width": 10.0 + 2.0 * mini(n, 4), "life": 0.25, "delay": d + t(hold) })
			if n >= 3:
				_burst("shard", tc, GUARD_COLOR, 8, 50.0, 0.3, d + t(hold + 0.05))
				_burst("shard", tc + Vector2(10, 0), ARMOR_COLOR, 8, 50.0, 0.3, d + t(hold + 0.05))
			sound("fx_bash", 0.6, d + t(hold))
			_shake_at(d + t(hold), 6.0 + 2.0 * mini(n, 4), 0.15)
		"c_shatter":

			var badge:= Vector2(tr.end.x - 14.0, tr.position.y + 12.0)
			_add({ "kind": "crack", "to": badge, "radius": 30.0, "color": ARMOR_COLOR, "life": 0.3, "delay": d })
			_burst("shard", badge, ARMOR_COLOR, 10, 60.0, 0.4, d + t(0.12))
			sound("armor_hit", 0.7, d + t(0.12))
		"c_ax_skull_split":

			_add({ "kind": "line", "from": top + Vector2(0, -110.0), "to": top + Vector2(0, 40.0), "color": BLADE_COLOR, "width": 9.0, "life": 0.25, "delay": d })
			sound("fx_slash", 0.8, d)
			if opts.get("broke", false):
				_add({ "kind": "orbit", "to": top + Vector2(0, -6.0), "count": 3, "radius": 28.0, "color": KNOCK_COLOR, "life": 0.4, "delay": d + t(0.1) })
				sound("fx_bash", 0.62, d + t(0.1))
		"c_frenzy":

			var w:= 4.0 + 10.0 * clampf(float(opts.get("hurt", 0.0)), 0.0, 1.0)
			_flash_rect(u, Color(1.0, 0.15, 0.1, 0.35), 0.18, d)
			_flash_rect(u, Color(1.0, 0.15, 0.1, 0.35), 0.18, d + t(0.2))
			for i in 3:
				_add({ "kind": "arc", "to": tc, "radius": 60.0 + 10.0 * i, "color": Color(1.0, 0.4, 0.32), "width": w, "life": 0.22, "delay": d + t(0.08 * i),
					"spin": 1.0 if i % 2 == 0 else -1.0 })
		"c_take_down":

			_burst("spark", uc, BLOOD_COLOR, 12, 60.0, 0.35, d)
			_add({ "kind": "line", "from": uc, "to": tc, "color": BLOOD_COLOR, "width": 16.0, "life": 0.25, "delay": d + t(0.1) })
			_add({ "kind": "ring", "to": tc, "radius": 70.0, "color": BLOOD_COLOR, "width": 8.0, "life": 0.3, "delay": d + t(0.18) })
			sound("fx_bash", 0.55, d + t(0.18))
			_shake_at(d + t(0.18), 7.0, 0.14)
		"c_ax_berserk":

			_add({ "kind": "ring", "to": uc, "radius": 90.0, "color": Color(1.0, 0.25, 0.15), "width": 7.0, "life": 0.4, "delay": d })
			_flash_rect(u, Color(1.0, 0.15, 0.1, 0.45), 0.35, d)
			for k in 4:
				_add({ "kind": "puff", "to": uc + Vector2(-30.0 + 20.0 * k, u.size.y * 0.3), "radius": 16.0, "rise": 60.0, "color": Color(1.0, 0.35, 0.1, 0.45),
					"life": 0.45, "delay": d + t(0.02 * k) })
			sound("fx_rally", 0.55, d)
		"c_ax_whirl":

			var left:= tc.x
			var right:= tc.x
			for one in targets:
				left = minf(left, _rect_of(one).position.x)
				right = maxf(right, _rect_of(one).end.x)
			_add({ "kind": "ripple", "to": Vector2((left + right) * 0.5, tc.y + 20.0), "radius": (right - left) * 0.55 + 20.0, "color": BLADE_COLOR, "width": 3.0, "life": 0.35, "delay": d })
			for i in mini(targets.size(), 5):
				var oc:= _rect_of(targets[i]).get_center()
				_add({ "kind": "arc", "to": oc, "radius": 70.0, "color": BLADE_COLOR, "width": 7.0, "life": 0.25, "delay": d + t(0.05 * i), "spin": 1.0 })
				_burst("shard", oc, Color(0.7, 0.7, 0.75), 4, 40.0, 0.3, d + t(0.05 * i))
			sound("fx_sweep", 0.8, d)
		"c_axr_split":

			_add({ "kind": "dim", "color": Color(0, 0, 0.04, 0.45), "life": 0.3, "delay": d })
			_add({ "kind": "line", "from": Vector2(tc.x, tr.position.y - 60.0), "to": Vector2(tc.x, tr.end.y + 30.0), "color": BLADE_COLOR, "width": 6.0, "life": 0.35, "delay": d + t(0.06) })
			_add({ "kind": "line", "from": Vector2(tc.x, tr.position.y - 60.0), "to": Vector2(tc.x, tr.end.y + 30.0), "color": Color(0.8, 0.85, 1.0, 0.45), "width": 18.0, "life": 0.3, "delay": d + t(0.06) })
			_burst("shard", tc, GUARD_COLOR, 6, 50.0, 0.35, d + t(0.12))
			_burst("shard", tc, ARMOR_COLOR, 6, 50.0, 0.35, d + t(0.12))
			sound("fx_slash", 0.6, d + t(0.06))
		"c_axr_blood_mad":

			for k in 5:
				_add({ "kind": "puff", "to": uc + Vector2(-32.0 + 16.0 * k, 10.0), "radius": 18.0, "rise": 40.0, "color": Color(0.8, 0.05, 0.05, 0.35),
					"life": 0.5, "delay": d + t(0.02 * k) })
			_flash_rect(u, Color(0.7, 0.0, 0.0, 0.3), 0.35, d)
			sound("fx_rally", 0.5, d)
		"c_axr_blade_eater":

			_burst("shard", tc + Vector2(-side * 18.0, -10.0), Color(0.75, 0.75, 0.8), 7, 40.0, 0.35, d)
			_burst("spark", tc, BLADE_COLOR, 5, 30.0, 0.25, d)
			sound("armor_hit", 1.3, d)

		"c_lc_split_line":

			_add({ "kind": "ring", "to": tc, "radius": 80.0, "color": BLADE_COLOR, "width": 8.0, "life": 0.3, "delay": d })
			if foes.size() >= 2:
				var a:= _rect_of(foes[0]).get_center()
				var b:= _rect_of(foes[foes.size() - 1]).get_center()
				_add({ "kind": "coin", "from": a, "to": b, "lift": 90.0, "color": Color(1.0, 0.85, 0.45), "size": 10.0, "life": 0.4, "delay": d + t(0.08) })
				_add({ "kind": "coin", "from": b, "to": a, "lift": -70.0, "color": Color(1.0, 0.85, 0.45), "size": 10.0, "life": 0.4, "delay": d + t(0.08) })
			_shake_at(d, 6.0, 0.12)
		"c_lc_trample":

			for i in mini(moved.size(), 5):
				var r:= _rect_of(moved[i])
				var foot:= Vector2(r.get_center().x, r.end.y - 6.0)
				for k in 2:
					_add({ "kind": "hoof", "to": foot + Vector2(-16.0 + 32.0 * k, -4.0 * k), "size": 10.0, "color": HOOF_COLOR, "life": 0.3, "delay": d + t(0.06 * i + 0.03 * k) })
				_add({ "kind": "dust", "to": foot, "radius": 16.0, "color": DUST_COLOR, "life": 0.3, "delay": d + t(0.06 * i) })
		"c_lc_three_steps":

			for k in clampi(steps, 1, 3):
				_add({ "kind": "hoof", "to": ufeet - Vector2(side * 30.0 * (k + 1), 0), "size": 10.0, "color": HOOF_COLOR, "life": 0.3, "delay": d + t(0.08 * k) })
				sound("fx_hooves", 1.0 + 0.05 * k, d + t(0.08 * k))
			if steps >= 3:
				_add({ "kind": "glow", "to": tc - Vector2(side * tr.size.x * 0.4, 0), "radius": 16.0, "color": Color(COIN_COLOR, 0.9), "life": 0.25, "delay": d + t(0.24) })
				_add({ "kind": "orbit", "to": top + Vector2(0, -6.0), "count": 3, "radius": 28.0, "color": KNOCK_COLOR, "life": 0.35, "delay": d + t(0.24) })
		"c_lc_long_charge":

			for k in 2 + mini(steps, 4):
				_add({ "kind": "dust", "to": ufeet - Vector2(side * 28.0 * k, 0), "radius": 14.0, "color": DUST_COLOR, "life": 0.4, "delay": d + t(0.03 * k) })
			for i in mini(targets.size(), 5):
				_add({ "kind": "ring", "to": _rect_of(targets[i]).get_center(), "radius": 50.0 + 10.0 * mini(steps, 4), "color": BLADE_COLOR, "width": 6.0,
					"life": 0.3, "delay": d + t(0.05 * i) })
		"c_lc_hoof_wave":

			var hit:= targets if targets.size() > 1 else foes
			for i in mini(hit.size(), 5):
				var r:= _rect_of(hit[i])
				_add({ "kind": "dust", "to": Vector2(r.get_center().x, r.end.y - 6.0), "radius": 14.0, "color": DUST_COLOR, "life": 0.3, "delay": d + t(0.07 * i) })
				_add({ "kind": "chevron", "to": Vector2(r.get_center().x, r.position.y - 12.0), "side": 1.0, "color": Color(1.0, 0.85, 0.45), "life": 0.3, "delay": d + t(0.07 * i) })
				_add({ "kind": "hoof", "to": Vector2(r.get_center().x, r.end.y - 4.0), "size": 10.0, "color": HOOF_COLOR, "life": 0.3, "delay": d + t(0.07 * i) })
		"c_lc_runup":

			_clods(ufeet, -side, 4, 0.35, d)
			for k in 3:
				_add({ "kind": "dust", "to": ufeet - Vector2(side * (20.0 + 18.0 * k), 0), "radius": 14.0, "color": DUST_COLOR, "life": 0.4, "delay": d + t(0.03 * k) })
			for k in clampi(n, 1, 4):
				_add({ "kind": "chevron", "to": Vector2(uc.x - side * 24.0 + side * 14.0 * k, u.end.y + 14.0), "side": side, "color": COIN_COLOR, "life": 0.45, "delay": d + t(0.05 * k) })
		"c_lc_circle":

			_add({ "kind": "arc", "to": uc + Vector2(-side * 20.0, 0), "radius": 60.0, "color": Color(0.9, 0.9, 0.8), "width": 5.0, "life": 0.35, "delay": d, "spin": -side })
			_add({ "kind": "shield", "to": uc, "radius": 46.0, "color": GUARD_COLOR, "width": 4.0, "life": 0.35, "delay": d + t(0.15) })
			_add({ "kind": "dust", "to": ufeet, "radius": 16.0, "color": DUST_COLOR, "life": 0.35, "delay": d })
		"c_lc_scatter":

			for i in mini(targets.size(), 4):
				var r:= _rect_of(targets[i])
				var foot:= Vector2(r.get_center().x, r.end.y - 6.0)
				_clods(foot, side, 5, 0.35, d + t(0.04 * i))
				for k in 3:
					_add({ "kind": "dust", "to": foot - Vector2(side * 18.0 * k, 0), "radius": 12.0 + 3.0 * k, "color": DUST_COLOR, "life": 0.3, "delay": d + t(0.04 * i + 0.03 * k) })
				_add({ "kind": "chevron", "to": Vector2(r.get_center().x, r.end.y + 14.0), "side": side, "color": Color(1.0, 0.85, 0.45), "life": 0.35, "delay": d + t(0.04 * i) })
		"c_lc_hoof_strike":

			var marks:= clampi(moved.size() if opts.has("moved") else n, 1, 5)
			for k in marks:
				_add({ "kind": "hoof", "to": tc + Vector2(rng.randf_range(-26.0, 26.0), rng.randf_range(-20.0, 26.0)), "size": 13.0, "color": HOOF_COLOR, "life": 0.3, "delay": d + t(0.04 * k) })
			_add({ "kind": "ring", "to": tc, "radius": 70.0, "color": BLADE_COLOR, "width": 7.0, "life": 0.25, "delay": d + t(0.04 * marks) })
			sound("fx_bash", 0.7, d + t(0.04 * marks))
		"c_lcr_first_glory":

			var tip:= uc + Vector2(side * u.size.x * 0.45, -u.size.y * 0.25)
			_add({ "kind": "glow", "to": tip, "radius": 14.0, "color": Color(COIN_COLOR, 0.85), "life": 0.55, "delay": d })
			_add({ "kind": "star", "from": tip, "to": tip + Vector2(0, -24.0), "size": 10.0, "color": COIN_COLOR, "life": 0.5, "delay": d })
			_pop_ring(tip, COIN_COLOR, 34.0, d, 0.35)
			sound("fx_rally", 1.3, d)
		"c_lcr_maneuver":

			for k in 4:
				_add({ "kind": "streak", "from": uc + Vector2(side * 60.0, -24.0 + 16.0 * k), "to": uc + Vector2(-side * 50.0, -24.0 + 16.0 * k), "color": BLADE_COLOR,
					"width": 3.0, "life": 0.3, "delay": d + t(0.03 * k) })
			_add({ "kind": "dust", "to": ufeet - Vector2(side * 30.0, 0), "radius": 16.0, "color": DUST_COLOR, "life": 0.3, "delay": d })
		"c_lcr_rut":

			for i in mini(moved.size(), 5):
				var r:= _rect_of(moved[i])
				var foot:= Vector2(r.get_center().x, r.end.y - 4.0)
				for k in 2:
					_add({ "kind": "line", "from": foot + Vector2(-46.0, -3.0 + 8.0 * k), "to": foot + Vector2(46.0, -3.0 + 8.0 * k), "color": HOOF_COLOR, "width": 4.0,
						"life": 0.4, "delay": d + t(0.04 * i) })

		"c_sp_skewer":

			var combo: bool = opts.get("combo", false)
			var color:= Color(1.0, 0.3, 0.22) if combo else BLADE_COLOR
			_add({ "kind": "line", "from": uc + Vector2(side * u.size.x * 0.4, 0), "to": tc + Vector2(side * tr.size.x * 0.9, 0), "color": color,
				"width": 14.0 if combo else 7.0, "life": 0.3, "delay": d })
			_burst("spark", tc, color, 8, 40.0, 0.25, d + t(0.05))
			sound("fx_thrust", 0.75 if combo else 0.9, d)
		"c_sp_disorder":

			var thrusts:= clampi(moved.size() if opts.has("moved") else n, 1, 6)
			for k in thrusts:
				var y:= -30.0 + 12.0 * k
				_add({ "kind": "line", "from": tc + Vector2(-side * 50.0, y), "to": tc + Vector2(side * 30.0, y), "color": BLADE_COLOR, "width": 3.0, "life": 0.22, "delay": d + t(0.05 * k) })
			sound("fx_thrust", 1.2, d)
		"c_sp_long_sweep":

			var swept:= targets.slice(0, 2)
			var left:= tc.x - 60.0
			var right:= tc.x + 60.0
			for one in swept:
				left = minf(left, _rect_of(one).position.x - 20.0)
				right = maxf(right, _rect_of(one).end.x + 20.0)
			_add({ "kind": "line", "from": Vector2(left, tc.y - 16.0), "to": Vector2(right, tc.y + 12.0), "color": BLADE_COLOR, "width": 10.0, "life": 0.3, "delay": d })
			_add({ "kind": "line", "from": Vector2(left, tc.y - 16.0), "to": Vector2(right, tc.y + 12.0), "color": Color(1, 1, 1, 0.3), "width": 24.0, "life": 0.25, "delay": d })
			for one in swept:
				_burst("spark", _rect_of(one).get_center(), BLADE_COLOR, 5, 34.0, 0.25, d + t(0.08))
			sound("fx_sweep", 0.85, d)
		"c_sp_stir":

			var pair:= targets if targets.size() >= 2 else foes
			var a:= tc
			var b:= tc + Vector2(side * 140.0, 0)
			if pair.size() >= 2:
				a = _rect_of(pair[0]).get_center()
				b = _rect_of(pair[1]).get_center()
			_add({ "kind": "coin", "from": a, "to": b, "lift": 50.0, "color": Color(1.0, 0.85, 0.45), "size": 8.0, "life": 0.35, "delay": d })
			_add({ "kind": "coin", "from": b, "to": a, "lift": -50.0, "color": Color(1.0, 0.85, 0.45), "size": 8.0, "life": 0.35, "delay": d })
			_burst("spark", a, BLADE_COLOR, 6, 34.0, 0.25, d + t(0.3))
			_burst("spark", b, BLADE_COLOR, 6, 34.0, 0.25, d + t(0.3))
			sound("fx_thrust", 1.1, d + t(0.3))
		"c_sp_hook_spear":

			_add({ "kind": "line", "from": uc, "to": tc, "color": Color(0.8, 0.75, 0.65), "width": 4.0, "life": 0.22, "delay": d })
			_add({ "kind": "chevron", "to": tc + Vector2(0, -tr.size.y * 0.5 - 12.0), "side": -side, "color": Color(1.0, 0.85, 0.45), "life": 0.3, "delay": d + t(0.12) })
			var front:= _rect_of(foes[0]).get_center() if not foes.is_empty() else uc
			_add({ "kind": "streak", "from": tc, "to": front, "color": BLADE_COLOR, "width": 3.0, "life": 0.3, "delay": d + t(0.2) })
			sound("fx_thrust", 0.8, d)
		"c_sp_break_thrust":

			var forked: bool = to_view in moved and opts.has("moved")
			for y in ([-18.0, 18.0] if forked else [0.0]):
				_add({ "kind": "line", "from": uc + Vector2(side * u.size.x * 0.4, 0), "to": tc + Vector2(side * 40.0, y), "color": BLADE_COLOR, "width": 5.0, "life": 0.25, "delay": d })
			_burst("spark", tc, BLADE_COLOR, 6, 34.0, 0.25, d + t(0.05))
			sound("fx_thrust", 1.0, d)
		"c_sp_chain_thrust":

			var chain:= moved.duplicate()
			chain.sort_custom(func(a, b): return _rect_of(a).position.x < _rect_of(b).position.x)
			var from:= uc
			for i in mini(chain.size(), 5):
				var oc:= _rect_of(chain[i]).get_center()
				_add({ "kind": "line", "from": from, "to": oc, "color": BLADE_COLOR, "width": 4.0, "life": 0.3, "delay": d + t(0.06 * i) })
				_burst("spark", oc, BLADE_COLOR, 4, 30.0, 0.25, d + t(0.06 * i + 0.04))
				from = oc
			sound("fx_thrust", 1.05, d)
		"c_pike_wall":

			for k in 5:
				var at:= Vector2(uc.x + side * u.size.x * 0.45, u.position.y + u.size.y * (0.15 + 0.17 * k))
				_add({ "kind": "tip", "to": at, "color": Color(0.88, 0.88, 0.92), "life": 0.4, "delay": d + t(0.04 * k) })
			sound("fx_guard", 1.1, d)
		"c_sp_ready_thrust":

			_add({ "kind": "glow", "to": uc + Vector2(side * 30.0, 0), "radius": 12.0, "color": Color(1, 1, 1, 0.85), "life": 0.15, "delay": d })
			_add({ "kind": "line", "from": uc + Vector2(side * u.size.x * 0.4, 0), "to": tc + Vector2(side * 30.0, 0), "color": BLADE_COLOR, "width": 7.0, "life": 0.25, "delay": d + t(0.12) })
			if opts.get("windup", false):
				_burst("shard", top + Vector2(0, -30.0), Color(1.0, 0.6, 0.2), 8, 50.0, 0.35, d + t(0.18))
			sound("fx_thrust", 0.85, d + t(0.12))
		"c_spr_disarray":

			_pop_ring(uc, COIN_COLOR, 40.0, d, 0.3)
			for i in mini(foes.size(), 6):
				var r:= _rect_of(foes[i])
				_burst("spark", Vector2(r.get_center().x, r.end.y - 6.0), Color(1.0, 0.9, 0.6), 4, 24.0, 0.3, d + t(0.03 * i))
		"c_spr_disarray_ping":
			_burst("spark", feet if to_view != views[0] else ufeet, Color(1.0, 0.9, 0.6), 5, 26.0, 0.3, d)
		"c_spr_breach":

			for i in mini(moved.size(), 5):
				_add({ "kind": "crack", "to": _rect_of(moved[i]).get_center(), "radius": 34.0, "color": Color(1.0, 0.85, 0.6), "life": 0.4, "delay": d + t(0.04 * i) })
			sound("armor_hit", 1.2, d)
		"c_spr_forest":

			for i in mini(allies.size(), 5):
				var r:= _rect_of(allies[i])
				for k in 3:
					_add({ "kind": "tip", "to": Vector2(r.end.x - 6.0, r.position.y + r.size.y * (0.25 + 0.22 * k)), "color": Color(0.35, 0.35, 0.42, 0.75), "life": 0.4,
						"delay": d + t(0.04 * i) })
			sound("fx_guard", 0.9, d)
		_:

			_card_trick_6_10(kind, views, opts, d)





const BANNER_COLOR:= Color(0.85, 0.2, 0.18)
const NIGHT_COLOR:= Color(0.12, 0.08, 0.2, 0.75)
const AIM_COLOR:= Color(0.6, 1.0, 0.75)
const SHAFT_COLOR:= Color(0.95, 0.9, 0.8)


func _card_trick_6_10(kind: String, views: Array, opts: Dictionary, d: float) -> void:
	var u:= _rect_of(views[0])
	var uc:= u.get_center()
	var to_view = opts.get("to", null)
	var tr:= _rect_of(to_view) if to_view != null and (not (to_view is Object) or is_instance_valid(to_view)) else Rect2()
	if tr.size == Vector2.ZERO:
		tr = u
		to_view = views[0]
	var tc:= tr.get_center()
	var side:= 1.0 if tc.x >= uc.x else -1.0
	var top:= Vector2(tc.x, tr.position.y)
	var feet:= Vector2(tc.x, tr.end.y - 6.0)
	var ufeet:= Vector2(uc.x, u.end.y - 6.0)
	var targets:= _views_in(opts, "targets", [to_view])
	var foes:= _views_in(opts, "foes", targets)
	var allies:= _views_in(opts, "allies", [views[0]])
	var poisoned:= _views_in(opts, "poisoned", targets)
	var picked:= _views_in(opts, "ally", [views[0]])
	var ar:= _rect_of(picked[0]) if not picked.is_empty() else u
	var n:= clampi(int(opts.get("n", 1)), 1, 8)
	var killed: bool = opts.get("killed", false)

	var row:= allies.duplicate()
	row.sort_custom(func(a, b): return _rect_of(a).position.x < _rect_of(b).position.x)
	match kind:

		"c_bn_all_out":

			_add({ "kind": "flag", "to": Vector2(u.position.x + u.size.x * 0.2, u.end.y - 4.0), "height": u.size.y * 1.15, "color": BANNER_COLOR, "life": 0.5, "delay": d })
			for i in mini(row.size(), 5):
				var r:= _rect_of(row[i])
				_flash_rect(r, Color(1.0, 0.92, 0.5, 0.45), 0.25, d + t(0.06 * i))
				_pop_ring(r.get_center(), RALLY_COLOR, 56.0, d + t(0.06 * i), 0.25)
			sound("fx_rally", 0.9, d)
		"c_bn_hold":

			_add({ "kind": "cloth", "to": ar.get_center() + Vector2(ar.size.x * 0.3, 0), "width": ar.size.x * 0.55, "height": ar.size.y * 0.7, "color": BANNER_COLOR,
				"life": 0.5, "delay": d })
			_add({ "kind": "shield", "to": ar.get_center() + Vector2(ar.size.x * 0.3, 0), "radius": 44.0, "color": GUARD_COLOR, "width": 4.0, "life": 0.4, "delay": d + t(0.1) })
			sound("fx_guard", 0.9, d)
		"c_bn_x_forward":

			for i in mini(row.size(), 5):
				var r:= _rect_of(row[i])
				var foot:= Vector2(r.get_center().x, r.end.y - 6.0)
				_add({ "kind": "chevron", "to": Vector2(foot.x + 14.0, r.end.y + 14.0), "side": 1.0, "color": RALLY_COLOR, "life": 0.35, "delay": d + t(0.04 * i) })
				_add({ "kind": "dust", "to": foot - Vector2(16.0, 0), "radius": 14.0, "color": DUST_COLOR, "life": 0.35, "delay": d + t(0.04 * i) })
			for k in clampi(n, 1, 5):
				_pop_ring(uc, Color(0.85, 0.55, 0.3), 40.0 + 8.0 * k, d + t(0.07 * k), 0.25)
				sound("fx_bash", 0.45, d + t(0.07 * k))
		"c_bn_under_flag":

			_add({ "kind": "flag", "to": Vector2(u.position.x + u.size.x * 0.15, u.end.y), "height": u.size.y * 1.35, "color": BANNER_COLOR, "life": 0.6, "delay": d })
			_add({ "kind": "dust", "to": Vector2(u.position.x + u.size.x * 0.15, u.end.y - 4.0), "radius": 14.0, "color": DUST_COLOR, "life": 0.35, "delay": d + t(0.08) })
			_add({ "kind": "glow", "to": uc, "radius": 40.0, "color": Color(RALLY_COLOR, 0.25), "life": 0.45, "delay": d + t(0.1) })
		"c_aegis":

			_add({ "kind": "veil", "rect": ar.grow(6.0), "color": Color(BANNER_COLOR, 0.45), "life": 0.45, "delay": d })
			_add({ "kind": "shield", "to": ar.get_center(), "radius": 50.0, "color": GUARD_COLOR, "width": 4.0, "life": 0.35, "delay": d + t(0.15) })
			sound("fx_guard", 1.05, d + t(0.15))
		"c_war_cry":

			for i in mini(row.size(), 5):
				var r:= _rect_of(row[i])
				var head:= Vector2(r.get_center().x, r.position.y - 10.0)
				for k in 2:
					_add({ "kind": "ripple", "to": head, "radius": 60.0, "color": Color(1.0, 0.85, 0.45), "width": 2.0, "life": 0.3, "delay": d + t(0.03 * i + 0.08 * k) })
			sound("fx_rally", 0.75, d)
		"c_command":

			_add({ "kind": "line", "from": ar.position + Vector2(0, ar.size.y), "to": ar.position + Vector2(ar.size.x, 0), "color": Color(1.0, 0.95, 0.7), "width": 5.0,
				"life": 0.3, "delay": d })
			_add({ "kind": "ring", "to": ar.position + Vector2(10.0, 10.0), "radius": 30.0, "color": RALLY_COLOR, "width": 4.0, "life": 0.3, "delay": d + t(0.12), "shrink": true })
			_add({ "kind": "chevron", "to": ar.position + Vector2(10.0, 34.0), "side": 1.0, "color": RALLY_COLOR, "life": 0.25, "delay": d + t(0.18) })
		"c_rally_flag":

			_add({ "kind": "flag", "to": Vector2(ar.position.x + ar.size.x * 0.2, ar.end.y - 4.0), "height": ar.size.y * 0.95, "color": BANNER_COLOR, "life": 0.55, "delay": d })
			_add({ "kind": "glow", "to": ar.get_center(), "radius": 26.0, "color": Color(1.0, 1.0, 0.85, 0.6), "life": 0.3, "delay": d + t(0.2) })
			_pop_ring(ar.get_center(), Color(1.0, 0.95, 0.7), 60.0, d + t(0.2), 0.3)
			sound("fx_rally", 1.2, d + t(0.2))
		"c_bn_rouse":

			for i in mini(row.size(), 5):
				var r:= _rect_of(row[i])
				_add({ "kind": "ripple", "to": Vector2(r.get_center().x, r.end.y - 4.0), "radius": r.size.x * 0.6, "color": COIN_COLOR, "width": 3.0, "life": 0.4,
					"delay": d + t(0.03 * i) })
				_burst("spark", Vector2(r.get_center().x, r.end.y - 8.0), COIN_COLOR, 4, 26.0, 0.3, d + t(0.03 * i))
			sound("fx_rally", 1.0, d)
		"c_bnr_unfallen":

			var pole:= Vector2(u.position.x + u.size.x * 0.15, u.end.y)
			_add({ "kind": "flag", "to": pole, "height": u.size.y * 1.4, "color": Color(0.9, 0.7, 0.2), "life": 0.6, "delay": d })
			_add({ "kind": "stake", "to": pole, "height": 24.0, "color": Color(0.55, 0.4, 0.25), "life": 0.3, "delay": d })
			_clods(pole, -1.0, 3, 0.35, d + t(0.05))
			_clods(pole, 1.0, 3, 0.35, d + t(0.05))
			sound("fx_bash", 0.6, d + t(0.05))
		"c_bnr_sharp_order":

			var other: Rect2 = ar
			if picked.is_empty() or picked[0] == views[0]:
				for one in row:
					if one != views[0]:
						other = _rect_of(one)
						break
			_add({ "kind": "coin", "from": uc + Vector2(0, -u.size.y * 0.3), "to": other.get_center(), "lift": 60.0, "color": RALLY_COLOR, "size": 8.0, "life": 0.3, "delay": d })
			_flash_rect(other, Color(1.0, 0.92, 0.5, 0.45), 0.2, d + t(0.25))
			sound("fx_rally", 1.35, d + t(0.25))
		"c_bnr_last_flag":

			_add({ "kind": "spiral", "to": ar.get_center(), "width": ar.size.x * 0.6, "height": ar.size.y * 0.8, "color": BANNER_COLOR, "life": 0.5, "delay": d })
			_add({ "kind": "glow", "to": ar.get_center(), "radius": 30.0, "color": Color(1.0, 0.9, 0.6, 0.35), "life": 0.4, "delay": d + t(0.12) })
			sound("fx_rally", 0.85, d)

		"c_sd_spread":

			for i in mini(poisoned.size(), 5):
				var r:= _rect_of(poisoned[i])
				var badge:= Vector2(r.get_center().x, r.end.y - 18.0)
				for k in 5:
					var to:= r.position + Vector2(r.size.x * (0.15 + 0.17 * k), r.size.y * (0.12 + 0.1 * (k % 3)))
					_add({ "kind": "line", "from": badge, "to": to, "color": Color(POISON_COLOR, 0.85), "width": 2.5, "life": 0.3, "delay": d + t(0.03 * i + 0.02 * k) })
				_flash_rect(r, Color(POISON_COLOR, 0.25), 0.3, d + t(0.12))
			sound("poison", 1.1, d)
		"c_sd_shadow_shot":

			for k in 3:
				_add({ "kind": "puff", "to": uc + Vector2(-20.0 + 20.0 * k, 16.0), "radius": 18.0, "rise": 16.0, "color": SHADOW_COLOR, "life": 0.3, "delay": d + t(0.02 * k) })
			_add({ "kind": "arrow", "from": uc, "to": tc, "color": SHAFT_COLOR, "width": 3.0, "life": 0.2, "delay": d + t(0.1) })
			if opts.get("hidden", false):
				for k in 3:
					_add({ "kind": "puff", "to": uc + Vector2(-20.0 + 20.0 * k, 16.0), "radius": 20.0, "rise": 10.0, "color": SHADOW_COLOR, "life": 0.2, "delay": d + t(0.3) })
		"c_sd_choke":

			_add({ "kind": "spiral", "to": tc, "width": tr.size.x * 0.75, "height": tr.size.y * 0.85, "color": Color(0.3, 0.75, 0.25), "life": 0.5, "delay": d })
			_flash_rect(tr, Color(POISON_COLOR, 0.3), 0.25, d + t(0.25))
			sound("poison", 0.7, d + t(0.2))
		"c_poison_rain":

			for i in mini(foes.size(), 5):
				var r:= _rect_of(foes[i])
				for k in 4:
					var at:= r.get_center() + Vector2(-27.0 + 18.0 * k, -10.0 + 8.0 * (k % 2))
					_add({ "kind": "drop", "from": at - Vector2(0, 220.0), "to": at, "color": POISON_COLOR, "life": 0.3, "delay": d + t(0.03 * i + 0.04 * k) })
			sound("poison", 1.3, d + t(0.2))
		"c_shadow_veil":

			var left:= tr.position.x
			var right:= tr.end.x
			var ceil:= tr.position.y
			var floor_y:= tr.end.y
			for one in foes:
				var r:= _rect_of(one)
				left = minf(left, r.position.x)
				right = maxf(right, r.end.x)
				ceil = minf(ceil, r.position.y)
				floor_y = maxf(floor_y, r.end.y)
			_add({ "kind": "veil", "rect": Rect2(Vector2(left - 10.0, ceil - 20.0), Vector2(right - left + 20.0, floor_y - ceil + 26.0)), "color": Color(0.35, 0.7, 0.3, 0.35),
				"life": 0.55, "delay": d })
			sound("poison", 0.9, d)
		"c_pin_arrow":

			_add({ "kind": "arrow", "from": uc, "to": feet, "color": SHAFT_COLOR, "width": 3.0, "life": 0.2, "delay": d, "arc": 20.0 })
			_add({ "kind": "ripple", "to": feet, "radius": 40.0, "color": Color(0.9, 0.85, 0.7), "width": 2.0, "life": 0.2, "delay": d + t(0.18) })
			_burst("spark", feet, Color(1, 0.95, 0.8), 5, 24.0, 0.2, d + t(0.18))
		"c_shadow_bind":

			_add({ "kind": "pit", "to": feet, "radius": tr.size.x * 0.45, "color": NIGHT_COLOR, "life": 0.5, "delay": d })
			for k in 4:
				var x:= tr.position.x + tr.size.x * (0.2 + 0.2 * k)
				_add({ "kind": "line", "from": Vector2(x, tr.position.y + tr.size.y * 0.3), "to": Vector2(x + (k - 1.5) * 10.0, tr.end.y), "color": Color(0.3, 0.2, 0.45, 0.9),
					"width": 2.5, "life": 0.3, "delay": d + t(0.1 + 0.03 * k) })
		"c_shadow_run":

			_add({ "kind": "flash", "rect": u.grow(4.0), "color": NIGHT_COLOR, "life": 0.3, "delay": d })
			for k in 4:
				_add({ "kind": "streak", "from": uc + Vector2(-60.0, -24.0 + 16.0 * k), "to": uc + Vector2(60.0, -24.0 + 16.0 * k), "color": Color(0.35, 0.25, 0.5, 0.8),
					"width": 4.0, "life": 0.25, "delay": d + t(0.03 * k) })
			_add({ "kind": "puff", "to": ufeet, "radius": 20.0, "rise": 14.0, "color": SHADOW_COLOR, "life": 0.3, "delay": d + t(0.12) })
		"c_night_archer":

			_add({ "kind": "dim", "color": Color(0, 0, 0.06, 0.35), "life": 0.45, "delay": d })
			for k in 3:
				var off:= Vector2(0, -16.0 + 16.0 * k)
				_add({ "kind": "arrow", "from": uc + off, "to": tc + off * 0.5, "color": Color(0.75, 0.7, 0.95), "width": 2.5, "life": 0.2, "delay": d + t(0.12 + 0.05 * k) })
		"c_sdr_miasma_arrow":

			_burst("bubble_pop", tc, POISON_COLOR, 6, 30.0, 0.25, d)
			for one in foes.slice(0, 5):
				if one == to_view:
					continue
				_add({ "kind": "coin", "from": tc, "to": _rect_of(one).get_center(), "lift": 50.0, "color": POISON_COLOR, "size": 5.0, "life": 0.3, "delay": d + t(0.15) })
		"c_sdr_eclipse":

			for i in mini(poisoned.size(), 5):
				var r:= _rect_of(poisoned[i])
				_add({ "kind": "pit", "to": Vector2(r.get_center().x, r.end.y - 6.0), "radius": r.size.x * 0.5, "color": NIGHT_COLOR, "life": 0.4, "delay": d + t(0.02 * i) })
				_add({ "kind": "puff", "to": Vector2(r.get_center().x, r.end.y - 10.0), "radius": 16.0, "rise": 30.0, "color": SHADOW_COLOR, "life": 0.35, "delay": d + t(0.02 * i + 0.05) })
		"c_sdr_night_hunter":

			_add({ "kind": "flash", "rect": u.grow(4.0), "color": Color(0.05, 0.03, 0.1, 0.35), "life": 0.5, "delay": d })
			var eye:= Vector2(uc.x, u.position.y + u.size.y * 0.28)
			for k in 2:
				_add({ "kind": "glow", "to": eye + Vector2(-9.0 + 18.0 * k, 0), "radius": 4.5, "color": Color(1.0, 0.95, 0.4), "life": 0.45, "delay": d + t(0.08) })
			_add({ "kind": "streak", "from": eye - Vector2(30.0, 0), "to": eye + Vector2(30.0, 0), "color": Color(1.0, 0.95, 0.5, 0.5), "width": 2.0, "life": 0.3, "delay": d + t(0.08) })

		"c_bw_x_volley":

			for k in n:
				var off:= Vector2(0, -24.0 + 7.0 * (k % 7))
				_add({ "kind": "arrow", "from": uc + off * 0.4, "to": tc + off, "color": SHAFT_COLOR, "width": 2.5, "life": 0.2, "delay": d + t(0.045 * k) })
			sound("fx_bow", 1.2, d)
		"c_bw_rain":

			for wave in 2:
				for i in mini(foes.size(), 5):
					var r:= _rect_of(foes[i])
					for k in 3:
						var at:= r.get_center() + Vector2(-24.0 + 24.0 * k, -6.0 + 10.0 * (k % 2))
						_add({ "kind": "arrow", "from": at + Vector2(-60.0, -280.0), "to": at, "color": SHAFT_COLOR, "width": 2.5, "life": 0.2, "delay": d + t(0.2 * wave + 0.02 * i + 0.03 * k) })
		"c_bw_longbow":

			for k in clampi(n, 1, 3):
				_add({ "kind": "ring", "to": uc, "radius": 70.0 - 14.0 * k, "color": AIM_COLOR, "width": 3.0, "life": 0.2, "delay": d + t(0.06 * k), "shrink": true })
			_add({ "kind": "arrow", "from": uc, "to": tc, "color": Color(0.85, 0.7, 0.45), "width": 7.0, "life": 0.2, "delay": d + t(0.25) })
			_burst("spark", tc, Color(1, 0.95, 0.8), 8, 44.0, 0.2, d + t(0.35))
			sound("fx_bash", 0.7, d + t(0.35))
		"c_quick_draw":

			var hand:= Vector2(maxf(size.x, 1280.0) * 0.5, maxf(size.y, 720.0) - 70.0)
			for k in 3:
				var to:= hand + Vector2(-60.0 + 60.0 * k, absf(k - 1.0) * 10.0)
				_add({ "kind": "arrow", "from": uc, "to": to, "color": SHAFT_COLOR, "width": 3.0, "life": 0.3, "delay": d + t(0.05 * k), "arc": 50.0 })
			sound("fx_card", 1.2, d)
		"c_rapid":

			var quiver:= Vector2(u.position.x + u.size.x * 0.25, u.position.y + u.size.y * 0.35)
			_add({ "kind": "glow", "to": quiver, "radius": 14.0, "color": Color(1.0, 0.95, 0.7, 0.8), "life": 0.4, "delay": d })
			_pop_ring(quiver, COIN_COLOR, 34.0, d, 0.3)
			for k in 3:
				_add({ "kind": "line", "from": quiver + Vector2(-6.0 + 6.0 * k, 10.0), "to": quiver + Vector2(-10.0 + 10.0 * k, -26.0), "color": SHAFT_COLOR, "width": 2.0, "life": 0.35, "delay": d + t(0.04 * k) })
		"c_arrow_rain":

			_add({ "kind": "dim", "color": Color(0, 0, 0.05, 0.25), "life": 0.5, "delay": d })
			for k in 8:
				var x:= tc.x + rng.randf_range(-260.0, 260.0)
				var at:= Vector2(x, tc.y + rng.randf_range(-20.0, 40.0))
				_add({ "kind": "arrow", "from": at + Vector2(-50.0, -260.0), "to": at, "color": Color(0.9, 0.88, 0.8, 0.7), "width": 2.0, "life": 0.2, "delay": d + t(0.04 * k) })
		"c_scatter_shot":

			var hit:= foes if foes.size() > 1 else targets
			for i in mini(hit.size(), 5):
				_add({ "kind": "arrow", "from": uc, "to": _rect_of(hit[i]).get_center() + Vector2(0, -10.0 + 8.0 * i), "color": SHAFT_COLOR, "width": 2.5, "life": 0.22,
					"delay": d + t(0.04 * i), "arc": 10.0 + 12.0 * (i % 3) })
		"c_sure_shot":

			_add({ "kind": "reticle", "to": tc, "radius": 30.0, "color": AIM_COLOR, "life": 0.35, "delay": d })
			_add({ "kind": "line", "from": uc, "to": tc, "color": BLADE_COLOR, "width": 4.0, "life": 0.2, "delay": d + t(0.28) })
			_add({ "kind": "glow", "to": tc, "radius": 16.0, "color": Color(1, 1, 1, 0.7), "life": 0.15, "delay": d + t(0.33) })
		"c_bw_taut":

			var bow:= Vector2(u.end.x - u.size.x * 0.2, uc.y)
			_add({ "kind": "line", "from": bow + Vector2(0, -u.size.y * 0.35), "to": bow + Vector2(0, u.size.y * 0.3), "color": Color(0.7, 1.0, 0.9), "width": 3.0, "life": 0.5, "delay": d })
			_add({ "kind": "glow", "to": bow, "radius": 10.0, "color": Color(0.7, 1.0, 0.9, 0.6), "life": 0.45, "delay": d + t(0.05) })
			sound("fx_bow", 1.5, d)
		"c_bwr_quiver":

			_add({ "kind": "streak", "from": uc, "to": tc, "color": Color(COIN_COLOR, 0.8), "width": 6.0, "life": 0.3, "delay": d })
			_add({ "kind": "arrow", "from": uc, "to": tc, "color": SHAFT_COLOR, "width": 3.0, "life": 0.2, "delay": d })
			_burst("spark", tc, COIN_COLOR, 6, 30.0, 0.25, d + t(0.2))
		"c_bwr_sky":

			for i in mini(foes.size(), 5):
				var r:= _rect_of(foes[i])
				_add({ "kind": "flash", "rect": r, "color": Color(0.05, 0.05, 0.1, 0.4), "life": 0.4, "delay": d + t(0.02 * i) })
				for k in 3:
					var at:= r.get_center() + Vector2(-20.0 + 20.0 * k, 4.0 * k)
					_add({ "kind": "arrow", "from": at + Vector2(-60.0, -260.0), "to": at, "color": Color(0.25, 0.22, 0.3), "width": 3.0, "life": 0.22, "delay": d + t(0.12 + 0.03 * k + 0.02 * i) })
		"c_bwr_thousandth":

			for k in 8:
				var from:= uc + Vector2.RIGHT.rotated(TAU * k / 8.0) * 90.0
				_add({ "kind": "star", "from": from, "to": uc, "size": 6.0, "color": COIN_COLOR, "life": 0.25, "delay": d + t(0.02 * k) })
			_add({ "kind": "glow", "to": uc, "radius": 18.0, "color": Color(1.0, 0.95, 0.7, 0.8), "life": 0.15, "delay": d + t(0.25) })
			_add({ "kind": "arrow", "from": uc, "to": tc, "color": COIN_COLOR, "width": 9.0, "life": 0.2, "delay": d + t(0.32) })
			_add({ "kind": "ring", "to": tc, "radius": 70.0, "color": COIN_COLOR, "width": 6.0, "life": 0.18, "delay": d + t(0.42) })
			sound("fx_bash", 0.6, d + t(0.42))
			_shake_at(d + t(0.42), 5.0, 0.12)

		"c_sn_charged_shot":

			_add({ "kind": "reticle", "to": tc, "radius": 34.0, "color": AIM_COLOR, "life": 0.35, "delay": d })
			_add({ "kind": "reticle", "to": tc, "radius": 20.0, "color": Color(1.0, 1.0, 0.7), "life": 0.3, "delay": d + t(0.06) })
			_add({ "kind": "line", "from": uc, "to": tc, "color": BLADE_COLOR, "width": 6.0, "life": 0.18, "delay": d + t(0.3) })
			sound("fx_bash", 0.7, d + t(0.35))
		"c_bw_head":

			var head:= Vector2(tc.x, tr.position.y + tr.size.y * 0.22)
			_add({ "kind": "reticle", "to": head, "radius": 22.0, "color": Color(1.0, 0.4, 0.3), "life": 0.3, "delay": d })
			_add({ "kind": "line", "from": Vector2(uc.x, head.y), "to": head + Vector2(side * 200.0, 0), "color": Color(1, 1, 0.92), "width": 5.0, "life": 0.22, "delay": d + t(0.25) })
			_add({ "kind": "line", "from": Vector2(uc.x, head.y), "to": head + Vector2(side * 200.0, 0), "color": Color(0.6, 1.0, 0.85, 0.5), "width": 14.0, "life": 0.2, "delay": d + t(0.28) })
		"c_sn_x_hold":

			_add({ "kind": "flash", "rect": u.grow(30.0), "color": Color(0.1, 0.15, 0.2, 0.3), "life": 0.5, "delay": d })
			for k in clampi(n, 1, 5):
				_add({ "kind": "ring", "to": uc, "radius": 80.0 - 8.0 * k, "color": AIM_COLOR, "width": 2.5, "life": 0.3, "delay": d + t(0.05 * k), "shrink": true })
		"c_killing_stance":

			_add({ "kind": "reticle", "to": uc, "radius": 40.0, "color": AIM_COLOR, "life": 0.45, "delay": d })
			sound("fx_guard", 1.4, d)
		"c_read_move":

			_add({ "kind": "line", "from": tc, "to": uc, "color": Color(1.0, 0.4, 0.3, 0.45), "width": 3.0, "life": 0.3, "delay": d })
			_add({ "kind": "streak", "from": uc + Vector2(0, -10.0), "to": uc + Vector2(-side * 40.0, -10.0), "color": Color(0.8, 0.9, 1.0, 0.7), "width": 4.0, "life": 0.2, "delay": d + t(0.2) })
			_add({ "kind": "flash", "rect": u, "color": Color(0.7, 0.9, 1.0, 0.3), "life": 0.2, "delay": d + t(0.2) })
		"c_one_arrow":

			_add({ "kind": "ring", "to": uc, "radius": 50.0, "color": AIM_COLOR, "width": 2.0, "life": 0.25, "delay": d, "shrink": true })
			_add({ "kind": "line", "from": uc, "to": tc + Vector2(side * 220.0, 0), "color": Color(1, 1, 0.92), "width": 4.0, "life": 0.22, "delay": d + t(0.22) })
			_add({ "kind": "glow", "to": tc, "radius": 20.0, "color": Color(1, 1, 1, 0.7), "life": 0.15, "delay": d + t(0.38) })
			sound("fx_bash", 0.55, d + t(0.38))
		"c_ricochet":

			var behind_at:= tc + Vector2(side * 150.0, -30.0)
			for one in foes:
				var oc:= _rect_of(one).get_center()
				if (oc.x - tc.x) * side > 20.0:
					behind_at = oc
					break
			_add({ "kind": "line", "from": uc, "to": tc, "color": BLADE_COLOR, "width": 3.5, "life": 0.2, "delay": d })
			_add({ "kind": "arrow", "from": tc, "to": behind_at, "color": SHAFT_COLOR, "width": 3.0, "life": 0.2, "delay": d + t(0.15), "arc": 40.0 })
			_burst("spark", tc, Color(1, 0.95, 0.8), 5, 26.0, 0.2, d + t(0.12))
			_burst("spark", behind_at, Color(1, 0.95, 0.8), 5, 26.0, 0.2, d + t(0.3))
		"c_vital_shot":

			_add({ "kind": "reticle", "to": tc, "radius": 26.0, "color": Color(1.0, 0.25, 0.2), "life": 0.4, "delay": d })
			_add({ "kind": "flash", "rect": tr, "color": Color(1.0, 0.2, 0.15, 0.2), "life": 0.3, "delay": d + t(0.1) })
		"c_head_hunt":

			_add({ "kind": "reticle", "to": tc, "radius": 32.0, "color": COIN_COLOR, "life": 0.35, "delay": d })
			if killed:
				_burst("spark", tc, COIN_COLOR, 12, 70.0, 0.3, d + t(0.2))
				_pop_ring(tc, COIN_COLOR, 70.0, d + t(0.2), 0.3)
		"c_snr_sight":

			var eye:= Vector2(uc.x, u.position.y + u.size.y * 0.28)
			_add({ "kind": "glow", "to": eye, "radius": 7.0, "color": Color(0.7, 1.0, 0.9, 0.85), "life": 0.4, "delay": d })
			_add({ "kind": "streak", "from": eye, "to": eye + Vector2(side * 200.0, 0), "color": Color(0.7, 1.0, 0.9, 0.45), "width": 3.0, "life": 0.3, "delay": d + t(0.1) })
		"c_snr_last":

			_add({ "kind": "dim", "color": Color(0, 0, 0.03, 0.55), "life": 0.55, "delay": d })
			_add({ "kind": "line", "from": uc, "to": tc + Vector2(side * 300.0, 0), "color": Color(1, 1, 0.95), "width": 6.0, "life": 0.3, "delay": d + t(0.25) })
			_add({ "kind": "line", "from": uc, "to": tc + Vector2(side * 300.0, 0), "color": Color(0.7, 0.95, 1.0, 0.45), "width": 20.0, "life": 0.25, "delay": d + t(0.28) })
			sound("fx_bash", 0.5, d + t(0.3))
			_shake_at(d + t(0.3), 6.0, 0.12)
		"c_snr_hawk":

			for k in 6:
				var from:= uc + Vector2(side * rng.randf_range(80.0, 200.0), rng.randf_range(-90.0, 40.0))
				_add({ "kind": "star", "from": from, "to": uc + Vector2(0, -u.size.y * 0.3), "size": 6.0, "color": Color(1.0, 0.95, 0.75), "life": 0.3, "delay": d + t(0.03 * k) })
			_pop_ring(uc + Vector2(0, -u.size.y * 0.3), Color(1.0, 0.95, 0.75), 30.0, d + t(0.25), 0.25)

		"c_rgv_boil_down":

			var badge:= Vector2(tc.x, tr.end.y - 18.0)
			for k in 5:
				_add({ "kind": "bubble", "to": badge + Vector2(-24.0 + 12.0 * k, -4.0 * (k % 2)), "radius": 6.0 + 2.0 * (k % 3), "color": POISON_COLOR, "life": 0.35, "delay": d + t(0.03 * k) })
			_add({ "kind": "drop_icon", "to": badge, "size": 26.0, "color": POISON_COLOR, "life": 0.3, "delay": d + t(0.18) })
			sound("poison", 0.6, d)
		"c_rgv_grip":

			_add({ "kind": "glow", "to": uc + Vector2(side * u.size.x * 0.35, 0), "radius": 14.0, "color": Color(POISON_COLOR, 0.8), "life": 0.2, "delay": d })
			_add({ "kind": "coin", "from": uc + Vector2(side * u.size.x * 0.35, 0), "to": tc, "lift": 20.0, "color": POISON_COLOR, "size": 10.0, "life": 0.2, "delay": d + t(0.1) })
			_add({ "kind": "ring", "to": tc, "radius": 50.0, "color": POISON_COLOR, "width": 6.0, "life": 0.25, "delay": d + t(0.25), "shrink": true })
			_burst("bubble_pop", tc, POISON_COLOR, 10, 60.0, 0.25, d + t(0.25))
			sound("fx_bash", 0.75, d + t(0.25))
		"c_rgv_burst_sac":

			for i in mini(foes.size(), 5):
				_add({ "kind": "ring", "to": _rect_of(foes[i]).get_center(), "radius": 60.0, "color": POISON_COLOR, "width": 5.0, "life": 0.35, "delay": d })
				_burst("bubble_pop", _rect_of(foes[i]).get_center(), POISON_COLOR, 6, 40.0, 0.3, d + t(0.05))
		"c_rg_corrode":

			_add({ "kind": "flash", "rect": tr, "color": Color(POISON_COLOR, 0.35), "life": 0.4, "delay": d })
			for k in 5:
				var at:= Vector2(tr.position.x + tr.size.x * (0.15 + 0.17 * k), tr.end.y - 10.0)
				_add({ "kind": "drop", "from": at, "to": at + Vector2(0, 30.0 + 6.0 * (k % 2)), "color": Color(0.4, 0.75, 0.25), "life": 0.35, "delay": d + t(0.03 * k) })
		"c_rg_venom_end":

			_flash_rect(tr, Color(POISON_COLOR, 0.4), 0.3, d)
			if killed:
				for k in 8:
					_add({ "kind": "clod", "from": Vector2(tr.position.x + tr.size.x * rng.randf_range(0.15, 0.85), tr.position.y + tr.size.y * rng.randf_range(0.2, 0.7)),
						"vel": Vector2(rng.randf_range(-40.0, 40.0), rng.randf_range(-60.0, 10.0)), "size": rng.randf_range(6.0, 11.0),
						"color": Color(0.35, 0.6, 0.25), "life": 0.35, "delay": d + t(0.1 + 0.01 * k) })
			else:
				_burst("bubble_pop", tc, POISON_COLOR, 6, 36.0, 0.3, d + t(0.1))
		"c_rg_miasma_jar":

			var jar:= tc + Vector2(0, -tr.size.y * 0.6)
			_burst("shard", jar, Color(0.55, 0.4, 0.25), 8, 40.0, 0.3, d)
			for i in mini(foes.size(), 5):
				var r:= _rect_of(foes[i])
				for k in 2:
					_add({ "kind": "puff", "to": r.get_center() + Vector2(-14.0 + 28.0 * k, 10.0), "radius": 18.0, "rise": 30.0, "color": Color(POISON_COLOR, 0.4), "life": 0.35,
						"delay": d + t(0.1 + 0.02 * i) })
			sound("armor_hit", 1.4, d)
		"c_rg_contagion":

			_burst("bubble_pop", tc, POISON_COLOR, 6, 30.0, 0.25, d)
			for one in foes.slice(0, 5):
				if one == to_view:
					continue
				for k in 2:
					_add({ "kind": "coin", "from": tc, "to": _rect_of(one).get_center() + Vector2(-8.0 + 16.0 * k, 0), "lift": 60.0 + 20.0 * k, "color": POISON_COLOR, "size": 4.0,
						"life": 0.3, "delay": d + t(0.1 + 0.03 * k) })
		"c_rg_venom_swamp":

			for i in mini(foes.size(), 5):
				var r:= _rect_of(foes[i])
				var foot:= Vector2(r.get_center().x, r.end.y - 4.0)
				_add({ "kind": "pit", "to": foot, "radius": r.size.x * 0.55, "color": Color(0.25, 0.45, 0.15, 0.6), "life": 0.4, "delay": d + t(0.03 * i) })
				_add({ "kind": "bubble", "to": foot + Vector2(-10.0, -4.0), "radius": 6.0, "color": POISON_COLOR, "life": 0.3, "delay": d + t(0.1 + 0.03 * i) })
		"c_rg_venom_veil":

			for k in 5:
				_add({ "kind": "puff", "to": uc + Vector2(-34.0 + 17.0 * k, 14.0 - 10.0 * (k % 2)), "radius": 20.0, "rise": 18.0, "color": Color(0.45, 0.8, 0.35, 0.4), "life": 0.45,
					"delay": d + t(0.01 * k) })
		"c_rg_scent_mask":

			for i in mini(row.size(), 5):
				var r:= _rect_of(row[i])
				for k in 2:
					_add({ "kind": "streak", "from": r.get_center() + Vector2(-50.0, -20.0 + 30.0 * k), "to": r.get_center() + Vector2(50.0, -26.0 + 30.0 * k),
						"color": Color(0.85, 0.85, 0.8, 0.45), "width": 6.0, "life": 0.33, "delay": d + t(0.03 * i + 0.04 * k) })
		"c_rgvr_snake":

			_add({ "kind": "snake", "from": uc, "to": tc, "color": Color(0.4, 0.9, 0.3), "life": 0.3, "delay": d })
			_add({ "kind": "ring", "to": tc, "radius": 40.0, "color": POISON_COLOR, "width": 5.0, "life": 0.2, "delay": d + t(0.25) })
			for k in 3:
				_add({ "kind": "drop_icon", "to": Vector2(tc.x, tr.end.y - 18.0), "size": 12.0 + 6.0 * k, "color": POISON_COLOR, "life": 0.12, "delay": d + t(0.28 + 0.07 * k) })
			sound("poison", 0.9, d + t(0.25))
		"c_rgvr_venom_cloak":

			_add({ "kind": "spiral", "to": uc, "width": u.size.x * 0.75, "height": u.size.y * 0.9, "color": Color(0.45, 0.9, 0.35, 0.8), "life": 0.5, "delay": d })
			_add({ "kind": "glow", "to": uc, "radius": 40.0, "color": Color(POISON_COLOR, 0.2), "life": 0.45, "delay": d })
		"c_rgv_x_venom":

			var aims:= foes if n >= 3 and foes.size() > 1 else [to_view]
			for k in mini(n, 5):
				var aim: Rect2 = _rect_of(aims[k % aims.size()])
				_add({ "kind": "coin", "from": uc, "to": aim.get_center(), "lift": 80.0, "color": Color(0.5, 0.85, 0.4), "size": 7.0, "life": 0.22, "delay": d + t(0.04 * k) })
				_burst("bubble_pop", aim.get_center(), POISON_COLOR, 5, 30.0, 0.15, d + t(0.04 * k + 0.22))
			sound("poison", 1.0, d + t(0.25))
		_:

			_card_trick_11_15(kind, views, opts, d)






const WOOD_COLOR:= Color(0.62, 0.45, 0.28)
const STONE_COLOR:= Color(0.6, 0.57, 0.54)
const KEG_COLOR:= Color(0.55, 0.35, 0.2)
const SNARE_COLOR:= Color(0.78, 0.78, 0.84)
const POWDER_SMOKE_COLOR:= Color(0.55, 0.53, 0.5, 0.55)
const WHITE_SMOKE_COLOR:= Color(0.95, 0.95, 0.92, 0.5)



func _fence_rects(opts: Dictionary, row: Array, fallback: Rect2) -> Array:
	var rects:= []
	for one in _views_in(opts, "fences", []):
		rects.append(_rect_of(one))
	if rects.is_empty():
		var front: Rect2 = _rect_of(row[row.size() - 1]) if not row.is_empty() else fallback
		rects.append(Rect2(Vector2(front.end.x + 8.0, front.position.y + front.size.y * 0.3), Vector2(44.0, front.size.y * 0.7)))
	return rects


func _card_trick_11_15(kind: String, views: Array, opts: Dictionary, d: float) -> void:
	var u:= _rect_of(views[0])
	var uc:= u.get_center()
	var to_view = opts.get("to", null)
	var tr:= _rect_of(to_view) if to_view != null and (not (to_view is Object) or is_instance_valid(to_view)) else Rect2()
	if tr.size == Vector2.ZERO:
		tr = u
		to_view = views[0]
	var tc:= tr.get_center()
	var side:= 1.0 if tc.x >= uc.x else -1.0
	var top:= Vector2(tc.x, tr.position.y)
	var feet:= Vector2(tc.x, tr.end.y - 6.0)
	var uhead:= Vector2(uc.x, u.position.y)
	var ufeet:= Vector2(uc.x, u.end.y - 6.0)
	var targets:= _views_in(opts, "targets", [to_view])
	var foes:= _views_in(opts, "foes", targets)
	var allies:= _views_in(opts, "allies", [views[0]])
	var trapped:= _views_in(opts, "trapped", targets)
	var kegs:= _views_in(opts, "kegs", targets)
	var n:= clampi(int(opts.get("n", 1)), 1, 8)
	var killed: bool = opts.get("killed", false)
	var broke: bool = opts.get("broke", false)
	var row:= allies.duplicate()
	row.sort_custom(func(a, b): return _rect_of(a).position.x < _rect_of(b).position.x)

	var behind:= tc + Vector2(side * tr.size.x * 0.6, 0)
	match kind:

		"c_rgd_take_back":

			for k in 3:
				_add({ "kind": "puff", "to": uc + Vector2(-18.0 + 18.0 * k, 16.0), "radius": 16.0, "rise": 18.0, "color": SHADOW_COLOR, "life": 0.3, "delay": d })
			for k in 2:
				_add({ "kind": "puff", "to": behind + Vector2(-10.0 + 20.0 * k, 16.0), "radius": 14.0, "rise": 14.0, "color": SHADOW_COLOR, "life": 0.25, "delay": d + t(0.1) })
			_slash(tc, PI * 0.78, tr.size.x * 1.1, BLADE_COLOR, 4.0, 0.3, d + t(0.18))
			_add({ "kind": "glow", "to": tc, "radius": 16.0, "color": Color(1, 1, 1, 0.7), "life": 0.15, "delay": d + t(0.18) })
			sound("fx_slash", 1.15, d + t(0.18))
		"c_rgd_one_stab":

			_add({ "kind": "line", "from": uc + Vector2(side * u.size.x * 0.3, 0), "to": tc + Vector2(side * tr.size.x * 0.3, 0), "color": BLADE_COLOR, "width": 2.5,
				"life": 0.22, "delay": d })
			_add({ "kind": "glow", "to": tc, "radius": 12.0, "color": Color(1, 1, 1, 0.8), "life": 0.15, "delay": d + t(0.1) })
			sound("fx_thrust", 1.3, d + t(0.1))
			if killed:
				for k in 3:
					_add({ "kind": "puff", "to": uc + Vector2(-20.0 + 20.0 * k, 18.0), "radius": 18.0, "rise": 22.0, "color": SHADOW_COLOR, "life": 0.3,
						"delay": d + t(0.2 + 0.03 * k) })
		"c_rgd_wring":

			var badge:= Vector2(tc.x, tr.end.y - 18.0)
			_add({ "kind": "drop_icon", "to": badge, "size": 18.0, "color": BLOOD_COLOR, "life": 0.25, "delay": d })
			_add({ "kind": "ring", "to": badge, "radius": 36.0, "color": BLOOD_COLOR, "width": 4.0, "life": 0.25, "delay": d, "shrink": true })
			for k in 6:
				var way:= Vector2.UP.rotated(-0.9 + 0.36 * k)
				_add({ "kind": "drop", "from": badge, "to": badge + way * rng.randf_range(40.0, 70.0), "color": BLOOD_COLOR, "life": 0.25, "delay": d + t(0.2 + 0.01 * k) })
			sound("fx_slash", 0.8, d + t(0.2))
		"c_rg_backstab":

			_add({ "kind": "line", "from": behind + Vector2(side * 30.0, -6.0), "to": tc - Vector2(side * tr.size.x * 0.9, 6.0), "color": BLADE_COLOR, "width": 3.5,
				"life": 0.25, "delay": d })
			_add({ "kind": "line", "from": behind + Vector2(side * 30.0, -6.0), "to": tc - Vector2(side * tr.size.x * 1.6, 6.0), "color": Color(0.85, 0.9, 1.0, 0.5),
				"width": 1.5, "life": 0.35, "delay": d + t(0.1) })
			_burst("spark", tc, BLOOD_COLOR, 6, 34.0, 0.25, d + t(0.12))
			sound("fx_thrust", 0.85, d + t(0.1))
		"c_rg_shadow_hide":

			for k in 3:
				_add({ "kind": "puff", "to": uc + Vector2(-20.0 + 20.0 * k, 20.0), "radius": 20.0, "rise": 24.0, "color": SHADOW_COLOR, "life": 0.4, "delay": d + t(0.02 * k) })
			for k in 2:
				var shift:= Vector2((-1.0 if k == 0 else 1.0) * 26.0, -4.0)
				_add({ "kind": "flash", "rect": Rect2(u.position + shift, u.size), "color": Color(0.4, 0.3, 0.6, 0.35), "life": 0.35, "delay": d + t(0.1 + 0.05 * k) })
		"c_rg_stabs":

			for k in 6:
				var aim:= tc + Vector2(rng.randf_range(-16.0, 16.0), -24.0 + 10.0 * k)
				_add({ "kind": "line", "from": aim - Vector2(side * 50.0, 4.0), "to": aim + Vector2(side * 14.0, 0), "color": BLADE_COLOR, "width": 2.5 if k > 0 else 3.5,
					"life": 0.14, "delay": d + t(0.05 * k) })
			_burst("spark", tc, BLOOD_COLOR, 8, 40.0, 0.2, d + t(0.2))
			sound("fx_thrust", 1.4, d)
			sound("fx_thrust", 1.55, d + t(0.12))
		"c_rg_throat":

			_slash(Vector2(tc.x, tr.position.y + tr.size.y * 0.3), 0.0, tr.size.x * 1.2, BLADE_COLOR, 4.0, 0.25, d)
			var badge:= Vector2(tc.x, tr.end.y - 18.0)
			for k in 2:
				_add({ "kind": "drop_icon", "to": badge, "size": 14.0 + 10.0 * k, "color": BLOOD_COLOR, "life": 0.25, "delay": d + t(0.1 + 0.1 * k) })
			sound("fx_slash", 1.25, d)
		"c_rg_vital_stab":

			var spot:= tc + Vector2(side * -6.0, -tr.size.y * 0.12)
			_add({ "kind": "reticle", "to": spot, "radius": 12.0, "color": Color(1.0, 0.35, 0.3), "life": 0.25, "delay": d })
			_add({ "kind": "line", "from": spot - Vector2(side * 90.0, 0), "to": spot + Vector2(side * 110.0, 0), "color": BLADE_COLOR, "width": 2.5, "life": 0.25, "delay": d + t(0.2) })
			sound("fx_thrust", 1.2, d + t(0.2))
		"c_rg_final_stab":

			_add({ "kind": "dim", "color": Color(0, 0, 0.05, 0.35), "life": 0.3, "delay": d })
			_add({ "kind": "line", "from": tc - Vector2(side * 120.0, 0), "to": tc + Vector2(side * 40.0, 0), "color": Color(1, 1, 1), "width": 2.0, "life": 0.25, "delay": d + t(0.2) })
			_add({ "kind": "glow", "to": tc, "radius": 10.0, "color": Color(1, 1, 1, 0.9), "life": 0.15, "delay": d + t(0.25) })
			sound("fx_thrust", 0.7, d + t(0.2))
			if killed:
				_add({ "kind": "flash", "rect": tr, "color": Color(0.1, 0.1, 0.15, 0.4), "life": 0.25, "delay": d + t(0.3) })
				for k in 8:
					_add({ "kind": "clod", "from": Vector2(tr.position.x + tr.size.x * rng.randf_range(0.15, 0.85), tr.position.y + tr.size.y * rng.randf_range(0.3, 0.8)),
						"vel": Vector2(rng.randf_range(-20.0, 20.0), rng.randf_range(-20.0, 10.0)), "size": rng.randf_range(5.0, 9.0),
						"color": Color(0.4, 0.38, 0.42), "life": 0.28, "delay": d + t(0.3) })
		"c_rgdr_blind_walk":

			_add({ "kind": "line", "from": ufeet, "to": ufeet + Vector2(-side * 170.0, 6.0), "color": Color(0.12, 0.08, 0.2, 0.7), "width": 16.0, "life": 0.5, "delay": d })
			_add({ "kind": "puff", "to": ufeet + Vector2(0, -10.0), "radius": 18.0, "rise": 16.0, "color": SHADOW_COLOR, "life": 0.4, "delay": d })
		"c_rgdr_blade_dance":

			_add({ "kind": "blades", "to": uc, "count": 4, "radius": u.size.x * 0.6, "color": BLADE_COLOR, "life": 0.5, "delay": d })
			_slash(tc, -PI * 0.2, tr.size.x * 0.8, BLADE_COLOR, 3.0, 0.25, d + t(0.25))
			sound("fx_slash", 1.4, d + t(0.25))
		"c_rgdr_shadow_lord":

			_add({ "kind": "ripple", "to": ufeet, "radius": 80.0, "color": Color(0.35, 0.25, 0.55), "width": 3.0, "life": 0.35, "delay": d })
			for k in 2:
				var shift:= Vector2((-1.0 if k == 0 else 1.0) * 30.0, 0)
				_add({ "kind": "flash", "rect": Rect2(u.position + shift, u.size), "color": Color(0.3, 0.2, 0.5, 0.35), "life": 0.35, "delay": d + t(0.1 + 0.08 * k) })
			for k in 3:
				_add({ "kind": "puff", "to": ufeet + Vector2(-24.0 + 24.0 * k, -6.0), "radius": 16.0, "rise": 30.0, "color": SHADOW_COLOR, "life": 0.4, "delay": d + t(0.1) })

		"c_rgt_x_grab":

			for k in mini(n, 6):
				_add({ "kind": "coin", "from": tc + Vector2(rng.randf_range(-16.0, 16.0), 0), "to": uc + Vector2(rng.randf_range(-12.0, 12.0), -10.0),
					"lift": 80.0 + 12.0 * k, "color": COIN_COLOR, "life": 0.3, "delay": d + t(0.045 * k) })
			_burst("spark", tc, COIN_COLOR, 6, 30.0, 0.25, d)
			sound("ui_coin", 1.1, d + t(0.3))
		"c_rgt_trick":

			var card:= Rect2(uc + Vector2(side * 20.0, -30.0), Vector2(26.0, 36.0))
			_add({ "kind": "flash", "rect": card, "color": Color(1.0, 0.95, 0.8, 0.8), "life": 0.15, "delay": d })
			_add({ "kind": "puff", "to": card.get_center(), "radius": 14.0, "rise": 10.0, "color": WHITE_SMOKE_COLOR, "life": 0.2, "delay": d + t(0.1) })
			var back:= Rect2(behind + Vector2(side * 10.0 - 13.0, -48.0), Vector2(26.0, 36.0))
			_add({ "kind": "flash", "rect": back, "color": Color(1.0, 0.95, 0.8, 0.8), "life": 0.2, "delay": d + t(0.18) })
			_add({ "kind": "line", "from": back.get_center(), "to": tc, "color": Color(1.0, 0.95, 0.8), "width": 4.0, "life": 0.2, "delay": d + t(0.25) })
			_burst("spark", tc, Color(1, 0.95, 0.8), 6, 34.0, 0.2, d + t(0.3))
			sound("fx_card", 1.3, d)
			sound("fx_bash", 1.1, d + t(0.3))
		"c_rgt_blind":

			for k in 5:
				_add({ "kind": "puff", "to": top + Vector2(-30.0 + 15.0 * k, 24.0 + 6.0 * (k % 2)), "radius": 14.0, "rise": 16.0, "color": WHITE_SMOKE_COLOR, "life": 0.35,
					"delay": d + t(0.02 * k) })
			_add({ "kind": "mark", "from": top + Vector2(0, -60.0), "to": top + Vector2(0, -14.0), "color": Color(WEAKEN_COLOR, 0.9), "life": 0.35, "delay": d + t(0.12) })
		"c_rg_pickpocket":

			_add({ "kind": "streak", "from": uc, "to": tc, "color": Color(1.0, 0.9, 0.7, 0.8), "width": 4.0, "life": 0.15, "delay": d })
			_add({ "kind": "coin", "from": tc, "to": uc, "lift": 40.0, "color": COIN_COLOR, "size": 7.0, "life": 0.25, "delay": d + t(0.15) })
			_burst("spark", tc, COIN_COLOR, 4, 22.0, 0.2, d + t(0.12))
			sound("ui_coin", 1.4, d + t(0.4))
		"c_rg_lift":

			_add({ "kind": "ring", "to": top + Vector2(0, 18.0), "radius": 24.0, "color": Color(1.0, 0.6, 0.3), "width": 3.0, "life": 0.2, "delay": d, "shrink": true })
			_add({ "kind": "star", "from": top + Vector2(0, 18.0), "to": uhead + Vector2(0, 14.0), "size": 10.0, "color": Color(1.0, 0.6, 0.3), "life": 0.3, "delay": d + t(0.1) })
			_flash_rect(u, Color(1.0, 0.7, 0.35, 0.35), 0.2, d + t(0.3))
		"c_rg_switch":

			var a:= uc + Vector2(-24.0, -u.size.y * 0.55)
			var b:= uc + Vector2(24.0, -u.size.y * 0.55)
			_add({ "kind": "coin", "from": a, "to": b, "lift": 30.0, "color": Color(1.0, 0.95, 0.8), "size": 9.0, "life": 0.3, "delay": d })
			_add({ "kind": "coin", "from": b, "to": a, "lift": -30.0, "color": Color(0.8, 0.9, 1.0), "size": 9.0, "life": 0.3, "delay": d })
			_add({ "kind": "arc", "to": uc + Vector2(0, -u.size.y * 0.55), "radius": 30.0, "color": Color(1.0, 0.95, 0.8), "width": 3.0, "life": 0.3, "delay": d, "spin": 1.0 })
			sound("fx_card", 1.1, d)
		"c_rg_snatch":

			_slash(tc, PI * 0.25, tr.size.x * 0.6, BLADE_COLOR, 3.0, 0.2, d)
			_add({ "kind": "coin", "from": tc, "to": uc, "lift": 50.0, "color": COIN_COLOR, "size": 5.0, "life": 0.28, "delay": d + t(0.1) })
		"c_rg_confuse":

			_add({ "kind": "qmark", "to": top + Vector2(0, -26.0), "size": 26.0, "color": Color(1.0, 0.95, 0.6), "life": 0.45, "delay": d })
			_add({ "kind": "mark", "from": top + Vector2(28.0, -50.0), "to": top + Vector2(28.0, -10.0), "color": Color(WEAKEN_COLOR, 0.9), "life": 0.3, "delay": d + t(0.12) })
		"c_rg_smoke_bomb":

			for i in mini(row.size(), 5):
				var r:= _rect_of(row[i])
				for k in 3:
					_add({ "kind": "puff", "to": r.get_center() + Vector2(-24.0 + 24.0 * k, 10.0 - 8.0 * (k % 2)), "radius": 22.0, "rise": 20.0, "color": WHITE_SMOKE_COLOR,
						"life": 0.45, "delay": d + t(0.02 * i) })
			sound("fx_sweep", 0.7, d)
		"c_rgtr_sense":

			var card:= Rect2(uhead + Vector2(-13.0, -50.0), Vector2(26.0, 36.0))
			_add({ "kind": "flash", "rect": card, "color": Color(1.0, 0.9, 0.5, 0.8), "life": 0.3, "delay": d })
			_burst("spark", card.get_center(), COIN_COLOR, 6, 30.0, 0.25, d + t(0.15))
			_add({ "kind": "star", "from": card.get_center(), "to": card.get_center() + Vector2(0, -24.0), "size": 9.0, "color": COIN_COLOR, "life": 0.3, "delay": d })
		"c_rgtr_sweep":

			var from_all:= foes if not foes.is_empty() else [to_view]
			for k in 8:
				var r:= _rect_of(from_all[k % from_all.size()])
				_add({ "kind": "coin", "from": r.get_center(), "to": uc + Vector2(rng.randf_range(-14.0, 14.0), -8.0), "lift": 70.0 + 8.0 * k, "color": COIN_COLOR,
					"life": 0.3, "delay": d + t(0.03 * k) })
			sound("ui_coin", 0.95, d + t(0.35))
		"c_rgt_treasure":

			_add({ "kind": "ring", "to": tc, "radius": 22.0, "color": COIN_COLOR, "width": 3.0, "life": 0.25, "delay": d, "shrink": true })
			_add({ "kind": "star", "from": tc, "to": uhead + Vector2(0, 10.0), "size": 9.0, "color": COIN_COLOR, "life": 0.3, "delay": d + t(0.12) })
			_burst("spark", tc, COIN_COLOR, 5, 26.0, 0.2, d)
		"c_rg_sleeve":

			var sleeve:= Rect2(uc + Vector2(side * 18.0, -26.0), Vector2(24.0, 32.0))
			_add({ "kind": "flash", "rect": sleeve, "color": Color(0.85, 0.9, 1.0, 0.8), "life": 0.25, "delay": d })
			_add({ "kind": "star", "from": sleeve.get_center(), "to": sleeve.get_center() + Vector2(0, -30.0), "size": 8.0, "color": Color(0.85, 0.9, 1.0), "life": 0.3, "delay": d + t(0.1) })
			sound("fx_card", 1.2, d)
		"c_rg_scavenge":

			_slash(tc, PI * 0.3, tr.size.x * 0.6, BLADE_COLOR, 3.0, 0.2, d)
			for k in 3:
				_add({ "kind": "coin", "from": tc + Vector2(-12.0 + 12.0 * k, 10.0), "to": uc, "lift": 40.0 + 10.0 * k, "color": COIN_COLOR, "size": 5.0, "life": 0.25, "delay": d + t(0.15 + 0.04 * k) })
		"c_rgtr_mirror":

			var glass:= Rect2(uc + Vector2(side * 30.0 - 12.0, -40.0), Vector2(24.0, 44.0))
			_add({ "kind": "flash", "rect": glass, "color": Color(0.8, 0.9, 1.0, 0.85), "life": 0.3, "delay": d })
			_add({ "kind": "line", "from": glass.get_center(), "to": glass.get_center() + Vector2(side * 40.0, -20.0), "color": Color(0.9, 0.95, 1.0), "width": 3.0, "life": 0.2, "delay": d + t(0.15) })
		"c_rgtr_shadow_hand":

			for k in 3:
				var off:= Vector2(-14.0 + 14.0 * k, 0)
				_add({ "kind": "line", "from": top + off * 1.6 + Vector2(0, -40.0), "to": tc + off * 0.5, "color": Color(0.1, 0.06, 0.15, 0.8), "width": 6.0, "life": 0.25, "delay": d })
			_add({ "kind": "coin", "from": tc, "to": uc, "lift": 50.0, "color": COIN_COLOR, "size": 6.0, "life": 0.25, "delay": d + t(0.22) })

		"c_enf_siege":

			for i in mini(row.size(), 5):
				var r:= _rect_of(row[i])
				for k in 2:
					var x:= r.end.x - 4.0 + 10.0 * k
					_add({ "kind": "stake", "to": Vector2(x, r.end.y), "height": r.size.y * 0.55, "color": WOOD_COLOR, "life": 0.3, "delay": d + t(0.04 * i) })
				_add({ "kind": "shield", "to": r.get_center(), "radius": 40.0, "color": GUARD_COLOR, "width": 3.0, "life": 0.25, "delay": d + t(0.12 + 0.04 * i) })
			sound("fx_guard", 0.85, d)
		"c_enf_push":

			var fence: Rect2 = _fence_rects(opts, row, u)[0]
			for k in 3:
				_add({ "kind": "stake", "to": Vector2(fence.position.x + 8.0 + 14.0 * k, fence.end.y), "height": fence.size.y * 0.8, "color": WOOD_COLOR, "life": 0.2, "delay": d })
			_add({ "kind": "streak", "from": fence.get_center(), "to": tc - Vector2(side * tr.size.x * 0.5, 0), "color": Color(WOOD_COLOR, 0.8), "width": 18.0, "life": 0.2, "delay": d + t(0.08) })
			_add({ "kind": "ring", "to": tc - Vector2(side * tr.size.x * 0.4, 0), "radius": 60.0, "color": Color(1.0, 0.85, 0.55), "width": 6.0, "life": 0.25, "delay": d + t(0.22) })
			_clods(Vector2(tc.x, tr.end.y - 8.0), side, 5, 0.25, d + t(0.22))
			sound("fx_bash", 0.6, d + t(0.22))
			_shake_at(d + t(0.22), 6.0, 0.12)
		"c_enf_sortie":

			var fence: Rect2 = _fence_rects(opts, row, u)[0]
			var mid:= fence.get_center()
			_add({ "kind": "stake", "to": Vector2(mid.x - 14.0, fence.end.y), "height": fence.size.y * 0.8, "color": WOOD_COLOR, "life": 0.3, "delay": d })
			_add({ "kind": "stake", "to": Vector2(mid.x + 14.0, fence.end.y), "height": fence.size.y * 0.8, "color": WOOD_COLOR, "life": 0.3, "delay": d })
			_add({ "kind": "streak", "from": uc, "to": tc, "color": STREAK_COLOR, "width": 5.0, "life": 0.2, "delay": d + t(0.1) })
			_slash(tc, PI * 0.7, tr.size.x, BLADE_COLOR, 4.0, 0.25, d + t(0.25))
			sound("fx_slash", 0.95, d + t(0.25))
		"c_en_big_fence":

			var fence: Rect2 = _fence_rects(opts, row, u)[0]
			for k in 5:
				var x:= fence.get_center().x - 32.0 + 16.0 * k
				_add({ "kind": "stake", "to": Vector2(x, fence.end.y), "height": fence.size.y * 1.1, "color": WOOD_COLOR, "life": 0.35, "delay": d + t(0.03 * k) })
				_add({ "kind": "dust", "to": Vector2(x, fence.end.y), "radius": 12.0, "color": DUST_COLOR, "life": 0.3, "delay": d + t(0.03 * k + 0.08) })
			sound("fx_bash", 0.5, d + t(0.1))
			_shake_at(d + t(0.1), 5.0, 0.12)
		"c_en_abatis_camp":

			var fence: Rect2 = _fence_rects(opts, row, u)[0]
			for k in 4:
				_add({ "kind": "tip", "to": Vector2(fence.end.x + 6.0, fence.position.y + fence.size.y * (0.15 + 0.22 * k)), "color": Color(0.5, 0.36, 0.2), "life": 0.4,
					"delay": d + t(0.04 * k) })
			_burst("shard", Vector2(fence.end.x, fence.get_center().y), Color(0.5, 0.36, 0.2), 5, 30.0, 0.3, d + t(0.15))
			sound("fx_thrust", 0.8, d)
		"c_en_ballista", "c_en_catapult", "c_en_ram":

			var spot:= uc + Vector2(side * u.size.x * 0.55, u.size.y * 0.15)
			for k in 6:
				var from:= spot + Vector2.RIGHT.rotated(TAU * k / 6.0) * 70.0
				_add({ "kind": "shard", "from": from, "to": spot, "color": WOOD_COLOR, "life": 0.2, "delay": d + t(0.02 * k) })
			_add({ "kind": "gear", "to": spot, "radius": 16.0, "color": STONE_COLOR, "life": 0.3, "delay": d + t(0.12) })
			sound("armor_hit", 1.3, d + t(0.12))
			if kind == "c_en_ballista":
				_add({ "kind": "arrow", "from": spot, "to": tc, "color": Color(0.85, 0.7, 0.45), "width": 7.0, "life": 0.2, "delay": d + t(0.3), "arc": 14.0 })
				_burst("spark", tc, Color(1, 0.9, 0.6), 6, 40.0, 0.15, d + t(0.4))
			elif kind == "c_en_catapult":
				_add({ "kind": "coin", "from": spot + Vector2(0, -30.0), "to": tc, "lift": 160.0, "color": STONE_COLOR, "size": 13.0, "life": 0.28, "delay": d + t(0.25) })
				_clods(Vector2(tc.x, tr.end.y - 8.0), side, 5, 0.2, d + t(0.35))
			else:
				_add({ "kind": "streak", "from": spot, "to": tc - Vector2(side * tr.size.x * 0.5, 0), "color": Color(WOOD_COLOR, 0.85), "width": 20.0, "life": 0.18, "delay": d + t(0.25) })
				_add({ "kind": "ring", "to": tc - Vector2(side * tr.size.x * 0.45, 0), "radius": 70.0, "color": Color(1.0, 0.85, 0.55), "width": 7.0, "life": 0.2, "delay": d + t(0.3) })
				_shake_at(d + t(0.3), 9.0, 0.15)
		"c_en_rampart":

			var fence: Rect2 = _fence_rects(opts, row, u)[0]
			var base:= Vector2(fence.get_center().x, fence.end.y)
			_add({ "kind": "wall", "to": base, "width": fence.size.x + 30.0, "height": fence.size.y * 0.35, "color": Color(0.5, 0.38, 0.25, 0.9), "life": 0.4, "delay": d })
			_clods(base, -1.0, 3, 0.3, d)
			_clods(base, 1.0, 3, 0.3, d)
			_add({ "kind": "star", "from": fence.get_center(), "to": fence.get_center() + Vector2(0, -50.0), "size": 9.0, "color": Color(0.6, 1.0, 0.6), "life": 0.3, "delay": d + t(0.15) })
			sound("fx_fence", 0.8, d)
		"c_enfr_fortress":

			var fence: Rect2 = _fence_rects(opts, row, u)[0]
			_add({ "kind": "wall", "to": Vector2(fence.get_center().x, fence.end.y), "width": fence.size.x + 20.0, "height": fence.size.y * 1.15, "color": Color(STONE_COLOR, 0.85),
				"life": 0.5, "delay": d })
			_add({ "kind": "dust", "to": Vector2(fence.get_center().x, fence.end.y), "radius": 22.0, "color": DUST_COLOR, "life": 0.35, "delay": d + t(0.1) })
			sound("armor_hit", 0.6, d + t(0.1))
			_shake_at(d + t(0.1), 4.0, 0.12)
		"c_enfr_master":

			_add({ "kind": "gear", "to": uc + Vector2(side * u.size.x * 0.3, -u.size.y * 0.3), "radius": 18.0, "color": COIN_COLOR, "life": 0.5, "delay": d })
			_add({ "kind": "gear", "to": uc + Vector2(side * u.size.x * 0.3 + 22.0, -u.size.y * 0.3 + 18.0), "radius": 11.0, "color": COIN_COLOR, "life": 0.45, "delay": d + t(0.05) })
			_flash_rect(u, Color(1.0, 0.85, 0.4, 0.25), 0.3, d)
		"c_enfr_overnight":

			var fence: Rect2 = _fence_rects(opts, row, u)[0]
			var first: Rect2 = tr
			if not foes.is_empty():
				var line:= foes.duplicate()
				line.sort_custom(func(a, b): return _rect_of(a).position.x * side < _rect_of(b).position.x * side)
				first = _rect_of(line[0])
			for k in 4:
				_add({ "kind": "coin", "from": fence.get_center() + Vector2(0, -10.0 + 8.0 * k), "to": first.get_center() + Vector2(rng.randf_range(-12.0, 12.0), rng.randf_range(-16.0, 16.0)),
					"lift": 50.0 + 15.0 * k, "color": WOOD_COLOR, "size": 5.0, "life": 0.25, "delay": d + t(0.04 * k) })
			_burst("shard", first.get_center(), WOOD_COLOR, 6, 34.0, 0.2, d + t(0.3))
			sound("fx_bash", 0.95, d + t(0.3))

		"c_ent_lure":

			_add({ "kind": "line", "from": uc, "to": tc, "color": Color(0.95, 0.95, 1.0, 0.55), "width": 1.5, "life": 0.35, "delay": d })
			_add({ "kind": "chevron", "to": Vector2(tc.x, tr.end.y + 14.0), "side": -side, "color": Color(1.0, 0.85, 0.45), "life": 0.3, "delay": d + t(0.12) })
			for k in 3:
				_add({ "kind": "dust", "to": feet + Vector2(side * (10.0 + 14.0 * k), 0), "radius": 12.0 + 3.0 * k, "color": DUST_COLOR, "life": 0.3, "delay": d + t(0.15 + 0.02 * k) })
		"c_ent_snap_all":

			for i in mini(trapped.size(), 5):
				var r:= _rect_of(trapped[i])
				var foot:= Vector2(r.get_center().x, r.end.y - 6.0)
				_add({ "kind": "jaw", "to": foot, "color": SNARE_COLOR, "life": 0.35, "delay": d })
				_burst("spark", foot, Color(1, 0.95, 0.8), 6, 30.0, 0.25, d + t(0.08))
			sound("armor_hit", 1.5, d + t(0.08))
		"c_ent_x_snares":

			var spots:= foes if not foes.is_empty() else [to_view]
			for k in mini(n, 6):
				var r:= _rect_of(spots[k % spots.size()])
				var foot:= Vector2(r.get_center().x + floorf(float(k) / spots.size()) * 14.0, r.end.y - 4.0)
				_add({ "kind": "pit", "to": foot, "radius": 16.0, "color": Color(0.15, 0.1, 0.06, 0.7), "life": 0.3, "delay": d + t(0.05 * k) })
				_pop_ring(foot, SNARE_COLOR, 20.0, d + t(0.05 * k), 0.25)
			sound("fx_card", 0.8, d)
		"c_en_bear_trap":

			_add({ "kind": "jaw", "to": feet, "color": SNARE_COLOR, "life": 0.35, "delay": d })
			_burst("shard", feet + Vector2(0, -20.0), STEEL_COLOR, 6, 36.0, 0.25, d + t(0.08))
			_add({ "kind": "mark", "from": top + Vector2(0, -50.0), "to": top + Vector2(0, -10.0), "color": Color(WEAKEN_COLOR, 0.9), "life": 0.3, "delay": d + t(0.12) })
			sound("armor_hit", 1.1, d + t(0.08))
		"c_en_hunting_ground":

			var all:= foes if not foes.is_empty() else [to_view]
			var span:= _rect_of(all[0])
			for one in all:
				span = span.merge(_rect_of(one))
			_add({ "kind": "ripple", "to": Vector2(span.get_center().x, span.end.y - 4.0), "radius": span.size.x * 0.6, "color": Color(0.9, 0.7, 0.35), "width": 3.0,
				"life": 0.5, "delay": d })
			for i in mini(all.size(), 5):
				var r:= _rect_of(all[i])
				_add({ "kind": "bubble", "to": Vector2(r.get_center().x, r.end.y - 10.0), "radius": 6.0, "color": POISON_COLOR, "life": 0.3, "delay": d + t(0.15 + 0.02 * i) })
		"c_en_lure_in":

			_add({ "kind": "line", "from": uc + Vector2(side * u.size.x * 0.4, 0), "to": tc, "color": Color(0.7, 0.6, 0.45), "width": 3.0, "life": 0.25, "delay": d })
			_add({ "kind": "chevron", "to": Vector2(tc.x, tr.end.y + 14.0), "side": -side, "color": Color(1.0, 0.85, 0.45), "life": 0.3, "delay": d + t(0.15) })
			_add({ "kind": "pit", "to": feet, "radius": tr.size.x * 0.35, "color": Color(0.12, 0.08, 0.05, 0.7), "life": 0.3, "delay": d + t(0.2) })
			_clods(feet, -side, 3, 0.25, d + t(0.2))
		"c_en_cornered":

			var pair:= targets if targets.size() >= 2 else foes
			var a:= tc
			var b:= tc + Vector2(side * 140.0, 0)
			if pair.size() >= 2:
				a = _rect_of(pair[0]).get_center()
				b = _rect_of(pair[1]).get_center()
			_add({ "kind": "coin", "from": a, "to": b, "lift": 50.0, "color": Color(0.9, 0.75, 0.45), "size": 8.0, "life": 0.3, "delay": d })
			_add({ "kind": "coin", "from": b, "to": a, "lift": -50.0, "color": Color(0.9, 0.75, 0.45), "size": 8.0, "life": 0.3, "delay": d })
			_add({ "kind": "ring", "to": a.lerp(b, 0.5), "radius": a.distance_to(b) * 0.5 + 60.0, "color": Color(0.7, 0.55, 0.35), "width": 6.0, "life": 0.25,
				"delay": d + t(0.28), "shrink": true })
			sound("fx_sweep", 0.85, d + t(0.28))
		"c_en_trap_chain":

			_burst("spark", feet, Color(1, 0.95, 0.7), 6, 26.0, 0.2, d)
			for one in _beside(to_view, foes):
				var r:= _rect_of(one)
				_add({ "kind": "line", "from": feet, "to": Vector2(r.get_center().x, r.end.y - 6.0), "color": Color(1.0, 0.9, 0.4), "width": 3.0, "life": 0.25, "delay": d + t(0.08) })
				_burst("spark", Vector2(r.get_center().x, r.end.y - 6.0), Color(1, 0.95, 0.7), 5, 24.0, 0.2, d + t(0.25))
		"c_en_reset":

			_add({ "kind": "ring", "to": feet, "radius": 50.0, "color": SNARE_COLOR, "width": 4.0, "life": 0.25, "delay": d, "shrink": true })
			_add({ "kind": "jaw", "to": feet, "color": Color(SNARE_COLOR, 0.7), "life": 0.2, "delay": d + t(0.2) })
			_add({ "kind": "glow", "to": feet, "radius": 14.0, "color": Color(1.0, 1.0, 0.8, 0.6), "life": 0.2, "delay": d + t(0.2) })
		"c_entr_master":

			_add({ "kind": "pit", "to": feet, "radius": 18.0, "color": Color(0.15, 0.1, 0.06, 0.7), "life": 0.3, "delay": d })
			_pop_ring(feet, SNARE_COLOR, 22.0, d, 0.25)
			for one in _beside(to_view, foes):
				var r:= _rect_of(one)
				var foot:= Vector2(r.get_center().x, r.end.y - 4.0)
				_add({ "kind": "pit", "to": foot, "radius": 18.0, "color": Color(0.15, 0.1, 0.06, 0.6), "life": 0.3, "delay": d + t(0.18) })
				_pop_ring(foot, COIN_COLOR, 22.0, d + t(0.18), 0.25)
		"c_entr_lord":

			_add({ "kind": "mark", "from": uc + Vector2(0, -u.size.y * 0.5), "to": top + Vector2(-16.0, -10.0), "color": Color(WEAKEN_COLOR, 0.9), "life": 0.3, "delay": d })
			_add({ "kind": "mark", "from": uc + Vector2(0, -u.size.y * 0.5), "to": top + Vector2(16.0, -10.0), "color": Color(POISON_COLOR, 0.9), "life": 0.3, "delay": d + t(0.12) })
			_pop_ring(top, COIN_COLOR, 30.0, d + t(0.25), 0.25)
		"c_entr_net":

			_add({ "kind": "net", "rect": tr.grow(8.0), "color": Color(0.85, 0.8, 0.65), "life": 0.5, "delay": d })
			sound("fx_sweep", 1.2, d)

		"c_enp_big_keg":

			_add({ "kind": "coin", "from": uc + Vector2(0, u.size.y * 0.3), "to": Vector2(tc.x, tr.end.y - 20.0), "lift": 10.0, "color": KEG_COLOR, "size": 16.0, "life": 0.25, "delay": d })
			_add({ "kind": "keg", "to": Vector2(tc.x, tr.end.y - 20.0), "size": 14.0, "color": KEG_COLOR, "life": 0.25, "delay": d + t(0.25) })
			_clods(Vector2(tc.x, tr.end.y - 6.0), side, 3, 0.25, d + t(0.25))
			if broke:
				_burst("shard", Vector2(tr.end.x - 14.0, tr.position.y + 12.0), ARMOR_COLOR, 8, 50.0, 0.3, d + t(0.25))
			sound("fx_bash", 0.55, d + t(0.25))
		"c_enp_chain":

			var line:= kegs.duplicate()
			line.sort_custom(func(a, b): return _rect_of(a).position.x < _rect_of(b).position.x)
			for i in mini(line.size(), 4):
				var r:= _rect_of(line[i])
				_add({ "kind": "glow", "to": r.get_center(), "radius": 34.0, "color": Color(1.0, 0.9, 0.6, 0.7), "life": 0.18, "delay": d + t(0.07 * i) })
				_add({ "kind": "ring", "to": r.get_center(), "radius": 60.0, "color": FIRE_COLOR, "width": 6.0, "life": 0.22, "delay": d + t(0.07 * i) })
			for i in mini(foes.size(), 5):
				var r:= _rect_of(foes[i])
				_burst("spark", Vector2(r.get_center().x, r.position.y), EMBER_COLOR, 5, 40.0, 0.25, d + t(0.3))
		"c_enp_x_all":

			_add({ "kind": "coin", "from": uc + Vector2(0, -20.0), "to": tc, "lift": 110.0, "color": KEG_COLOR, "size": 12.0, "life": 0.22, "delay": d })
			_add({ "kind": "glow", "to": tc, "radius": 70.0, "color": Color(1.0, 0.97, 0.8, 0.8), "life": 0.2, "delay": d + t(0.22) })
			_add({ "kind": "ring", "to": tc, "radius": 120.0 + 10.0 * mini(n, 4), "color": FIRE_COLOR, "width": 10.0, "life": 0.3, "delay": d + t(0.22) })
			_burst("spark", tc, EMBER_COLOR, 14, 110.0, 0.3, d + t(0.22))
			for k in 2:
				_add({ "kind": "puff", "to": uc + Vector2(-10.0 + 20.0 * k, 0), "radius": 12.0, "rise": 30.0, "color": POWDER_SMOKE_COLOR, "life": 0.3, "delay": d + t(0.25) })
			sound("fx_bash", 0.45, d + t(0.22))
			_shake_at(d + t(0.22), 11.0, 0.2)
		"c_en_time_keg":

			_add({ "kind": "keg", "to": Vector2(tc.x, tr.end.y - 20.0), "size": 12.0, "color": KEG_COLOR, "life": 0.25, "delay": d })
			_add({ "kind": "hourglass", "to": top + Vector2(0, -20.0), "size": 16.0, "color": Color(1.0, 0.45, 0.3), "life": 0.5, "delay": d })
			sound("fx_card", 0.7, d)
		"c_en_magazine":

			var aims:= foes if not foes.is_empty() else [to_view]
			for k in 3:
				var r:= _rect_of(aims[k % aims.size()])
				_add({ "kind": "coin", "from": uc + Vector2(0, -20.0), "to": Vector2(r.get_center().x + 10.0 * floorf(float(k) / aims.size()), r.end.y - 20.0), "lift": 120.0 + 20.0 * k,
					"color": KEG_COLOR, "size": 10.0, "life": 0.3, "delay": d + t(0.06 * k) })
			sound("fx_card", 0.6, d)
		"c_en_fuse":

			var line:= kegs.duplicate() if kegs.size() >= 2 else foes.duplicate()
			line.sort_custom(func(a, b): return _rect_of(a).position.x < _rect_of(b).position.x)
			_add({ "kind": "glow", "to": uc + Vector2(side * u.size.x * 0.3, 0), "radius": 10.0, "color": Color(EMBER_COLOR, 0.8), "life": 0.3, "delay": d })
			for i in mini(line.size() - 1, 4):
				var a:= _rect_of(line[i])
				var b:= _rect_of(line[i + 1])
				var pa:= Vector2(a.get_center().x, a.end.y - 14.0)
				var pb:= Vector2(b.get_center().x, b.end.y - 14.0)
				_add({ "kind": "line", "from": pa, "to": pb, "color": Color(0.55, 0.4, 0.25), "width": 3.0, "life": 0.4, "delay": d + t(0.05 * i) })
				_add({ "kind": "spark", "from": pa, "to": pb, "color": EMBER_COLOR, "width": 3.0, "life": 0.3, "delay": d + t(0.1 + 0.05 * i) })
		"c_en_chain_blast":

			_add({ "kind": "glow", "to": tc, "radius": 40.0, "color": Color(1.0, 0.9, 0.6, 0.7), "life": 0.2, "delay": d })
			_burst("spark", tc, EMBER_COLOR, 8, 50.0, 0.25, d)
			for one in _beside(to_view, foes):
				var r:= _rect_of(one)
				_add({ "kind": "coin", "from": tc, "to": Vector2(r.get_center().x, r.end.y - 20.0), "lift": 90.0, "color": KEG_COLOR, "size": 9.0, "life": 0.3, "delay": d + t(0.12) })
			sound("fx_bash", 0.7, d)
		"c_en_demolish":

			_add({ "kind": "dim", "color": Color(1.0, 0.97, 0.88, 0.55), "life": 0.2, "delay": d })
			_add({ "kind": "glow", "to": tc, "radius": 80.0, "color": Color(1.0, 0.97, 0.8, 0.85), "life": 0.22, "delay": d })
			_add({ "kind": "ring", "to": tc, "radius": 160.0, "color": FIRE_COLOR, "width": 12.0, "life": 0.35, "delay": d + t(0.05) })
			_burst("spark", tc, EMBER_COLOR, 18, 140.0, 0.4, d + t(0.05))
			_clods(Vector2(tc.x, tr.end.y - 6.0), 1.0, 5, 0.4, d + t(0.05))
			_clods(Vector2(tc.x, tr.end.y - 6.0), -1.0, 5, 0.4, d + t(0.05))
			sound("fx_bash", 0.4, d)
			_shake_at(d, 14.0, 0.25)
		"c_en_scorch":

			for i in mini(foes.size(), 5):
				var r:= _rect_of(foes[i])
				for k in 3:
					_add({ "kind": "puff", "to": Vector2(r.position.x + r.size.x * (0.2 + 0.3 * k), r.end.y - 8.0), "radius": 12.0, "rise": 40.0,
						"color": Color(FIRE_COLOR, 0.6), "life": 0.4, "delay": d + t(0.03 * i) })
			for i in mini(kegs.size(), 4):
				_add({ "kind": "glow", "to": _rect_of(kegs[i]).get_center(), "radius": 30.0, "color": Color(1.0, 0.9, 0.6, 0.6), "life": 0.2, "delay": d + t(0.3) })
			sound("fx_sweep", 0.6, d)
		"c_enpr_child":

			var hand:= uc + Vector2(side * u.size.x * 0.3, 0)
			_add({ "kind": "glow", "to": hand, "radius": 12.0, "color": Color(EMBER_COLOR, 0.8), "life": 0.45, "delay": d })
			_burst("spark", hand, EMBER_COLOR, 8, 34.0, 0.3, d)
			for i in mini(kegs.size(), 4):
				var r:= _rect_of(kegs[i])
				_pop_ring(Vector2(r.get_center().x, r.end.y - 20.0), EMBER_COLOR, 24.0, d + t(0.15), 0.3)
		"c_enpr_chain":

			_add({ "kind": "puff", "to": Vector2(tc.x, tr.end.y - 16.0), "radius": 18.0, "rise": 30.0, "color": Color(FIRE_COLOR, 0.6), "life": 0.3, "delay": d })
			_add({ "kind": "keg", "to": Vector2(tc.x, tr.end.y - 20.0), "size": 12.0, "color": KEG_COLOR, "life": 0.25, "delay": d + t(0.2) })
			_burst("spark", Vector2(tc.x, tr.end.y - 20.0), EMBER_COLOR, 6, 30.0, 0.25, d + t(0.2))
		"c_enpr_big":

			_add({ "kind": "dim", "color": Color(1.0, 1.0, 0.95, 0.7), "life": 0.22, "delay": d })
			_add({ "kind": "ring", "to": tc, "radius": 200.0, "color": FIRE_COLOR, "width": 14.0, "life": 0.35, "delay": d })
			_burst("spark", tc, EMBER_COLOR, 20, 170.0, 0.4, d)
			for k in 6:
				_add({ "kind": "puff", "to": tc + Vector2(-75.0 + 30.0 * k, 10.0 - 12.0 * (k % 2)), "radius": 26.0, "rise": 40.0, "color": POWDER_SMOKE_COLOR, "life": 0.5,
					"delay": d + t(0.1) })
			sound("fx_bash", 0.35, d)
			_shake_at(d, 18.0, 0.3)
		_:

			NecroFx.card_trick(self, kind, views, opts, d)



func _word(rect: Rect2, text: String, color: Color, delay: float) -> void:
	var label:= UI.make_label(text, 34)
	label.name = "TrickWord"
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.1))
	label.add_theme_constant_override("outline_size", 10)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_label(label)
	label.reset_size()
	label.position = Vector2(clampf(rect.get_center().x - label.size.x / 2, 4.0, maxf(size.x, 1280.0) - label.size.x - 4.0),
		maxf(rect.position.y - label.size.y - 40.0, 4.0))
	label.pivot_offset = label.size / 2
	label.scale = Vector2(1.5, 1.5)
	label.modulate.a = 0.0
	var tween:= create_tween()
	tween.tween_interval(maxf(delay, 0.001))
	tween.tween_property(label, "modulate:a", 1.0, 0.01)
	tween.tween_property(label, "scale", Vector2.ONE, t(0.1)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(t(0.25))
	tween.tween_property(label, "modulate:a", 0.0, t(0.2))
	tween.tween_callback(label.queue_free)



func _draw_trick(shape: Dictionary, p: float, color: Color) -> bool:
	match shape["kind"]:
		"flash":
			draw_rect(shape["rect"], Color(color, color.a * (1.0 - p)))
		"dim":
			draw_rect(Rect2(Vector2(-40, -40), Vector2(maxf(size.x, 1280.0), maxf(size.y, 720.0)) + Vector2(80, 80)), color)
		"orbit":
			var n: int = shape["count"]
			for i in n:
				var angle: float = TAU * i / n + p * TAU * 0.8
				var at: Vector2 = shape["to"] + Vector2(cos(angle) * shape["radius"], sin(angle) * shape["radius"] * 0.35)
				_star(at, 7.0, color)
		"star":
			var at: Vector2 = shape["from"].lerp(shape["to"], 1.0 - (1.0 - p) * (1.0 - p))
			_star(at, shape["size"] * (1.0 - 0.4 * p), color)
		"chevron":

			var s:= 10.0 * (0.6 + 0.8 * minf(p * 3.0, 1.0))
			var side: float = shape["side"]
			var at: Vector2 = shape["to"]
			for k in 2:
				var o:= at + Vector2(side * (k * 10.0 - 5.0), 0)
				draw_polyline(PackedVector2Array([o + Vector2(-side * s * 0.5, -s * 0.6), o + Vector2(side * s * 0.5, 0), o + Vector2(-side * s * 0.5, s * 0.6)]), color, 4.0, true)
		"flag":

			var base: Vector2 = shape["to"]
			var h: float = shape["height"] * minf(p * 4.0, 1.0)
			var top:= base - Vector2(0, h)
			draw_line(base, top, Color(0.45, 0.32, 0.2, color.a), 4.0, true)
			var cloth:= PackedVector2Array()
			var bottom:= PackedVector2Array()
			for k in 7:
				var x:= float(k) * 9.0
				var wave:= sin(p * 18.0 + k * 0.9) * (2.0 + k * 0.9)
				cloth.append(top + Vector2(-x, 4.0 + wave))
				bottom.append(top + Vector2(-x, 34.0 + wave))
			bottom.reverse()
			draw_colored_polygon(cloth + bottom, color)
		"puff":
			var r: float = shape["radius"] * (0.6 + 0.7 * p)
			draw_circle(shape["to"] - Vector2(0, shape["rise"] * p), r, Color(color, color.a * 0.8))
		"bubble":

			var at: Vector2 = shape["to"] - Vector2(0, 20.0 * p)
			if p < 0.7:
				draw_circle(at, shape["radius"] * (0.5 + p), Color(color, 0.7))
				draw_arc(at, shape["radius"] * (0.5 + p), 0.0, TAU, 16, Color(0.85, 1.0, 0.8, 0.9), 1.5, true)
			else:
				draw_arc(at, shape["radius"] * (1.2 + (p - 0.7) * 3.0), 0.0, TAU, 16, Color(color, 1.0 - p), 2.0, true)
		"bubble_pop":
			var at: Vector2 = shape["from"].lerp(shape["to"], 1.0 - (1.0 - p) * (1.0 - p))
			draw_arc(at, 4.0 + 5.0 * p, 0.0, TAU, 12, color, 2.0, true)
		"drop_icon":
			var s: float = shape["size"] * (1.0 + 0.3 * sin(p * PI))
			var at: Vector2 = shape["to"]
			draw_circle(at + Vector2(0, s * 0.25), s * 0.55, color)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-s * 0.48, s * 0.1), at + Vector2(0, -s * 0.8), at + Vector2(s * 0.48, s * 0.1)]), color)
		"coin":

			var q:= minf(p * 1.15, 1.0)
			var at: Vector2 = shape["from"].lerp(shape["to"], q) + Vector2(0, -shape["lift"] * 4.0 * q * (1.0 - q))
			var s: float = shape.get("size", 6.0)
			draw_circle(at, s, color)
			draw_arc(at, s, 0.0, TAU, 12, Color(0.3, 0.2, 0.05, color.a), 1.5, true)
		"stake":

			var rise:= minf(p * 3.0, 1.0)
			var base: Vector2 = shape["to"]
			var h: float = shape["height"] * rise
			draw_rect(Rect2(base + Vector2(-5, -h), Vector2(10, h)), color)
			draw_colored_polygon(PackedVector2Array([base + Vector2(-5, -h), base + Vector2(0, -h - 10), base + Vector2(5, -h)]), color.lightened(0.2))
		"jaw":

			var close:= minf(p * 4.0, 1.0)
			var at: Vector2 = shape["to"]
			for side in [-1.0, 1.0]:
				var x: float = at.x + side * (34.0 * (1.0 - close) + 4.0)
				var pts:= PackedVector2Array()
				for k in 5:
					pts.append(Vector2(x, at.y - 24.0 + k * 12.0))
					pts.append(Vector2(x - side * 10.0, at.y - 18.0 + k * 12.0))
				draw_polyline(pts, color, 3.0, true)
		"pit":
			var r: float = shape["radius"] * minf(p * 3.0, 1.0)
			draw_set_transform(shape["to"], 0.0, Vector2(1.0, 0.3))
			draw_circle(Vector2.ZERO, maxf(r, 1.0), color)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"keg":

			var s: float = shape["size"] * (1.0 + 1.2 * p)
			draw_rect(Rect2(shape["to"] - Vector2(s * 0.7, s), Vector2(s * 1.4, s * 2.0)), Color(color, 1.0 - p * 0.5))
			draw_rect(Rect2(shape["to"] - Vector2(s * 0.7, s), Vector2(s * 1.4, s * 2.0)), Color(1.0, 0.6, 0.2, 1.0 - p * 0.5), false, 2.0)

		"crack":

			var at: Vector2 = shape["to"]
			var r: float = shape["radius"] * minf(p * 3.0, 1.0)
			var flat: float = shape.get("flat", 1.0)
			for k in 7:
				var angle:= TAU * k / 7.0 + 0.4
				var bend:= 0.35 if k % 2 == 0 else -0.3
				var mid:= at + Vector2(cos(angle), sin(angle) * flat) * r * 0.5
				var end:= at + Vector2(cos(angle + bend), sin(angle + bend) * flat) * r
				draw_polyline(PackedVector2Array([at, mid, end]), color, 2.5, true)
		"wall":

			var base: Vector2 = shape["to"]
			var w: float = shape["width"]
			var h: float = shape["height"] * minf(p * 4.0, 1.0)
			var box:= Rect2(base + Vector2(-w * 0.5, -h), Vector2(w, h))
			draw_rect(box, color)
			var seam:= Color(0.25, 0.22, 0.2, color.a)
			var y:= box.end.y - 18.0
			while y > box.position.y:
				draw_line(Vector2(box.position.x, y), Vector2(box.end.x, y), seam, 1.5)
				y -= 18.0
			draw_rect(box, seam, false, 2.0)
		"hoof":

			var at: Vector2 = shape["to"]
			var s: float = shape.get("size", 10.0) * (0.7 + 0.3 * minf(p * 4.0, 1.0))
			draw_set_transform(at, 0.0, Vector2(1.0, 0.55))
			draw_arc(Vector2.ZERO, s, PI * 0.05, PI * 0.95, 12, color, 4.0, true)
			draw_arc(Vector2.ZERO, s, PI * 1.15, PI * 1.85, 8, Color(color, color.a * 0.5), 2.0, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"exclaim":

			var at: Vector2 = shape["to"]
			var s: float = shape.get("size", 30.0) * (0.6 + 0.5 * minf(p * 5.0, 1.0))
			var outline:= Color(0.15, 0.02, 0.02, color.a)
			var bar:= PackedVector2Array([at + Vector2(-s * 0.18, -s), at + Vector2(s * 0.18, -s), at + Vector2(s * 0.09, s * 0.25), at + Vector2(-s * 0.09, s * 0.25)])
			draw_colored_polygon(bar, color)
			draw_polyline(bar + PackedVector2Array([bar[0]]), outline, 2.0, true)
			draw_circle(at + Vector2(0, s * 0.55), s * 0.15, color)
		"blades":

			var n: int = shape["count"]
			var r: float = shape["radius"]
			for i in n:
				var angle: float = TAU * i / n + p * TAU * 1.2
				var at: Vector2 = shape["to"] + Vector2(cos(angle) * r, sin(angle) * r * 0.45)
				var way:= Vector2(-sin(angle), cos(angle) * 0.45).normalized()
				draw_line(at - way * 14.0, at + way * 14.0, color, 3.5, true)
		"ripple":

			var r: float = shape["radius"] * (0.35 + 0.65 * p)
			draw_set_transform(shape["to"], 0.0, Vector2(1.0, 0.32))
			draw_arc(Vector2.ZERO, maxf(r, 1.0), 0.0, TAU, 32, color, shape.get("width", 3.0) * 2.0, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"split":

			var rect: Rect2 = shape["rect"]
			var gap:= 18.0 * p
			var half:= Vector2(rect.size.x * 0.5, rect.size.y)
			draw_rect(Rect2(rect.position - Vector2(gap, -gap * 0.6), half), Color(color, color.a * 0.35))
			draw_rect(Rect2(rect.position + Vector2(half.x + gap, gap * 0.6), half), Color(color, color.a * 0.35))
			draw_line(Vector2(rect.get_center().x, rect.position.y - 10.0), Vector2(rect.get_center().x, rect.end.y + 10.0), Color(1, 1, 1, color.a), 3.0, true)

		"reticle":

			var at: Vector2 = shape["to"]
			var r: float = shape["radius"] * (1.0 + 0.9 * (1.0 - minf(p * 3.0, 1.0)))
			draw_arc(at, r, 0.0, TAU, 32, color, 2.5, true)
			for k in 4:
				var way:= Vector2.RIGHT.rotated(PI * 0.5 * k)
				draw_line(at + way * (r - 8.0), at + way * (r + 12.0), color, 2.5, true)
			draw_circle(at, 3.0, color)
		"spiral":

			var at: Vector2 = shape["to"]
			var w: float = shape["width"] * 0.5 * (1.0 - 0.3 * minf(p * 2.0, 1.0))
			var h: float = shape["height"]
			var grow:= minf(p * 3.0, 1.0)
			var pts:= PackedVector2Array()
			var steps:= int(36 * grow) + 2
			for k in steps:
				var q:= float(k) / 36.0
				var angle:= q * TAU * 3.0 + p * 4.0
				pts.append(at + Vector2(cos(angle) * w, -h * 0.5 + h * q + sin(angle) * 6.0))
			draw_polyline(pts, color, 4.0, true)
		"veil":

			var rect: Rect2 = shape["rect"]
			var h:= rect.size.y * minf(p * 3.0, 1.0)
			draw_rect(Rect2(rect.position, Vector2(rect.size.x, h)), color)
			var x:= rect.position.x + 14.0
			while x < rect.end.x:
				draw_line(Vector2(x, rect.position.y), Vector2(x, rect.position.y + h), Color(color.lightened(0.3), color.a * 0.8), 1.5)
				x += 22.0
		"snake":

			var from: Vector2 = shape["from"]
			var to: Vector2 = shape["to"]
			var head:= minf(p * 1.6, 1.0)
			var normal:= (to - from).normalized().orthogonal()
			var pts:= PackedVector2Array()
			for k in 17:
				var q:= maxf(head - 0.45, 0.0) + (head - maxf(head - 0.45, 0.0)) * k / 16.0
				pts.append(from.lerp(to, q) + normal * sin(q * 18.0) * 12.0 * (1.0 - q * 0.5))
			draw_polyline(pts, color, 5.0, true)
			draw_circle(pts[pts.size() - 1], 6.0, color)
		"cloth":

			var at: Vector2 = shape["to"]
			var w: float = maxf(shape["width"] * minf(p * 3.5, 1.0), 6.0)
			var h: float = shape["height"]
			var upper:= PackedVector2Array()
			var lower:= PackedVector2Array()
			for k in 8:
				var x:= -w * 0.5 + w * k / 7.0
				var wave:= sin(p * 16.0 + k * 0.8) * 4.0
				upper.append(at + Vector2(x, -h * 0.5 + wave * 0.3))
				lower.append(at + Vector2(x, h * 0.5 + wave))
			lower.reverse()
			draw_colored_polygon(upper + lower, Color(color, color.a * 0.75))
			draw_line(at + Vector2(-w * 0.5 - 6.0, -h * 0.5), at + Vector2(w * 0.5 + 6.0, -h * 0.5), Color(0.45, 0.32, 0.2, color.a), 4.0, true)

		"qmark":

			var at: Vector2 = shape["to"]
			var s: float = shape.get("size", 24.0) * (0.6 + 0.5 * minf(p * 5.0, 1.0))
			var outline:= Color(0.1, 0.08, 0.02, color.a)
			for pass_n in 2:
				var c: Color = outline if pass_n == 0 else color
				var w:= 7.0 if pass_n == 0 else 4.0
				draw_arc(at + Vector2(0, -s * 0.45), s * 0.35, PI * 1.05, PI * 2.35, 14, c, w, true)
				draw_line(at + Vector2(s * 0.12, -s * 0.18), at + Vector2(0, s * 0.12), c, w, true)
				draw_circle(at + Vector2(0, s * 0.42), w * 0.65, c)
		"gear":

			var at: Vector2 = shape["to"]
			var r: float = shape["radius"]
			var spin:= p * TAU * 0.6
			draw_arc(at, r, 0.0, TAU, 24, color, 4.0, true)
			draw_circle(at, r * 0.3, color)
			for k in 8:
				var way:= Vector2.RIGHT.rotated(spin + TAU * k / 8.0)
				draw_line(at + way * r, at + way * (r + 6.0), color, 5.0, true)
		"net":

			var rect: Rect2 = shape["rect"]
			var drop:= minf(p * 3.0, 1.0)
			var box:= Rect2(rect.position + Vector2(0, -60.0 * (1.0 - drop)), rect.size)
			var x:= box.position.x
			while x <= box.end.x + 0.5:
				draw_line(Vector2(x, box.position.y), Vector2(x, box.end.y), color, 2.0, true)
				x += 18.0
			var y:= box.position.y
			while y <= box.end.y + 0.5:
				var sag:= PackedVector2Array()
				for k in 9:
					var q:= k / 8.0
					sag.append(Vector2(box.position.x + box.size.x * q, y + sin(q * PI) * 6.0))
				draw_polyline(sag, color, 2.0, true)
				y += 18.0
		"hourglass":

			var at: Vector2 = shape["to"]
			var s: float = shape["size"]
			var frame:= Color(0.95, 0.9, 0.8, color.a)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-s * 0.6, -s), at + Vector2(s * 0.6, -s), at]), Color(color, color.a * (1.0 - p * 0.6)))
			draw_colored_polygon(PackedVector2Array([at, at + Vector2(s * 0.6, s), at + Vector2(-s * 0.6, s)]), Color(color, color.a * (0.3 + p * 0.6)))
			draw_polyline(PackedVector2Array([at + Vector2(-s * 0.6, -s), at + Vector2(s * 0.6, -s), at + Vector2(-s * 0.6, s), at + Vector2(s * 0.6, s),
				at + Vector2(-s * 0.6, -s)]), frame, 2.0, true)
		_:

			if String(shape["kind"]).begins_with("nf_"):
				return NecroFx.draw_shape(self, shape, p, color)

			return LastingFx.draw_shape(self, shape, p, color)
	return true



func _star(at: Vector2, r: float, color: Color) -> void:
	var pts:= PackedVector2Array()
	for k in 10:
		var rr:= r if k % 2 == 0 else r * 0.45
		pts.append(at + Vector2.UP.rotated(TAU * k / 10.0) * rr)
	draw_colored_polygon(pts, color)



# ---- 専用の演出がないカード用の、種類ごとの派手な演出（flourish）----
const FLOURISH_GOLD:= Color(1.0, 0.86, 0.45)
const FLOURISH_HEAL:= Color(0.55, 1.0, 0.6)
const FLOURISH_DRAW:= Color(0.75, 0.9, 1.0)
const FLOURISH_ENERGY:= Color(1.0, 0.75, 0.25)
const FLOURISH_MOVE:= Color(0.95, 0.95, 0.85)
const FLOURISH_DEBUFF:= Color(0.62, 0.42, 0.9)


func _soft_flash(rect: Rect2, color: Color, life: float = 0.2, delay: float = 0.0) -> void:
	_add({ "kind": "glow", "to": rect.get_center(), "radius": maxf(rect.size.x, rect.size.y) * 0.42, "color": Color(color, color.a * 0.8), "life": life, "delay": delay })


static func flourish_power(card: CardData) -> int:
	if card == null:
		return 0
	var dmg:= card.damage * maxi(card.hits, 1)
	var score:= card.cost * 2 + dmg / 4 + (card.block + card.block_all * 2 + card.block_front) / 4
	if card.target_all or card.front_count > 0:
		score += 2
	if card.technique:
		score += 3
	return 2 if score >= 8 else (1 if score >= 4 else 0)


func flourish(card: CardData, style: String, user_view, opts: Dictionary) -> void:
	if not card_fx_on() or card == null or user_view == null or not is_instance_valid(user_view):
		return
	var power:= flourish_power(card)
	var d:= t(float(opts.get("delay", 0.0)))
	var u:= _rect_of(user_view)
	if u.size == Vector2.ZERO:
		return
	var uc:= u.get_center()
	var targets:= _views_in(opts, "targets", [])
	var allies:= _views_in(opts, "allies", [user_view])
	var foes:= _views_in(opts, "foes", targets)
	var scale:= 1.0 + 0.35 * power
	var before:= shapes.size()

	# 攻撃：武器の振り方ごとに、当たった所へ大きな形
	if card.damage > 0 and not targets.is_empty():
		for i in targets.size():
			var r:= _rect_of(targets[i])
			var c:= r.get_center()
			var dd:= d + t(0.05 * i)
			match style:
				SLASH:
					var ang:= -0.75 + rng.randf_range(-0.15, 0.15)
					_slash(c, ang, 150.0 * scale, Color.WHITE, 10.0 * scale, 0.28, dd)
					_slash(c, ang, 170.0 * scale, FLOURISH_GOLD, 18.0 * scale, 0.22, dd + t(0.03))
					if power >= 1:
						_slash(c, ang + 1.35, 130.0 * scale, Color.WHITE, 8.0 * scale, 0.26, dd + t(0.08))
					_burst("spark", c, FLOURISH_GOLD, 8 + 4 * power, 70.0 * scale, 0.35, dd)
				THRUST:
					var side:= 1.0 if c.x >= uc.x else -1.0
					for k in 3 + power:
						var y:= c.y - 24.0 + 16.0 * k
						_add({ "kind": "streak", "from": Vector2(c.x - side * 200.0 * scale, y), "to": Vector2(c.x + side * 20.0, y),
							"color": Color.WHITE if k % 2 == 0 else FLOURISH_GOLD, "width": 5.0, "life": 0.22, "delay": dd + t(0.02 * k) })
					_add({ "kind": "ring", "to": c, "radius": 50.0 * scale, "color": Color.WHITE, "width": 6.0, "life": 0.3, "delay": dd + t(0.06) })
					for k in 6 + 2 * power:
						var way:= Vector2(side, 0).rotated(rng.randf_range(-0.6, 0.6))
						_add({ "kind": "spark", "from": c, "to": c + way * rng.randf_range(60.0, 110.0) * scale, "color": FLOURISH_GOLD,
							"width": 3.0, "life": 0.3, "delay": dd + t(0.06) })
				BASH:
					var feet:= Vector2(c.x, r.end.y - 6.0)
					_add({ "kind": "ring", "to": c, "radius": 80.0 * scale, "color": Color.WHITE, "width": 10.0, "life": 0.32, "delay": dd })
					_add({ "kind": "ripple", "to": feet, "radius": 110.0 * scale, "color": FLOURISH_GOLD, "width": 4.0, "life": 0.45, "delay": dd })
					_add({ "kind": "crack", "to": feet, "radius": 70.0 * scale, "flat": 0.35, "color": Color(0.95, 0.85, 0.6), "life": 0.5, "delay": dd })
					_clods(feet, 1.0, 5 + 3 * power, 0.6, dd)
					_soft_flash(r, Color(1, 1, 0.85, 0.4), 0.18, dd)
				SWEEP:
					_add({ "kind": "arc", "to": c, "radius": 90.0 * scale, "spin": 1.0, "color": Color.WHITE, "width": 12.0 * scale, "life": 0.3, "delay": dd })
					_add({ "kind": "arc", "to": c, "radius": 110.0 * scale, "spin": 1.0, "color": FLOURISH_GOLD, "width": 6.0, "life": 0.34, "delay": dd + t(0.03) })
					_burst("spark", c, FLOURISH_GOLD, 6 + 3 * power, 60.0 * scale, 0.3, dd)
				SHOOT, RAIN:
					_add({ "kind": "ring", "to": c, "radius": 44.0 * scale, "color": Color.WHITE, "width": 5.0, "life": 0.26, "delay": dd })
					_add({ "kind": "reticle", "to": c, "radius": 40.0 * scale, "color": Color(1.0, 0.5, 0.4), "life": 0.35, "delay": dd })
					_burst("spark", c, Color.WHITE, 6 + 3 * power, 55.0 * scale, 0.28, dd)
				_:
					_burst("spark", c, FLOURISH_GOLD, 8, 60.0 * scale, 0.3, dd)
			_soft_flash(r, Color(1, 1, 0.9, 0.45), 0.16, dd)
			if card.armor_break or card.strip_block or card.piercing or card.ignore_block:
				_burst("shard", c, ARMOR_COLOR, 10, 90.0, 0.45, dd + t(0.04))
		if power >= 2:
			_add({ "kind": "dim", "color": Color(1.0, 0.95, 0.8, 0.18), "life": 0.16, "delay": d })
			_shake_at(d, 9.0, 0.2)
		elif power == 1:
			_shake_at(d, 4.0, 0.12)

	# 動かす：押す・引く・入れ替え
	if card.push_back or card.pull_front or card.push_one or card.pull_one or card.swap_ally:
		var who:= targets if not targets.is_empty() else foes.slice(0, 1)
		for v in who:
			var r:= _rect_of(v)
			var side:= -1.0 if card.pull_front or card.pull_one else 1.0
			for k in 3:
				_add({ "kind": "chevron", "to": r.get_center() + Vector2(side * (30.0 + 26.0 * k), 0), "side": side, "color": FLOURISH_MOVE,
					"life": 0.4, "delay": d + t(0.06 * k) })
			_add({ "kind": "dust", "to": Vector2(r.get_center().x, r.end.y - 4.0), "radius": 30.0, "color": Color(0.7, 0.6, 0.45, 0.6), "life": 0.45, "delay": d })
	if card.self_front or card.self_back or card.step_forward:
		_add({ "kind": "dust", "to": Vector2(uc.x, u.end.y - 4.0), "radius": 34.0, "color": Color(0.7, 0.6, 0.45, 0.6), "life": 0.45, "delay": d })
		_burst("spark", Vector2(uc.x, u.end.y - 10.0), FLOURISH_MOVE, 6, 50.0, 0.3, d)

	# 守り：盾が開いて光る
	var guarded:= []
	if card.block_all > 0:
		guarded = allies
	elif card.block > 0 or card.block_self > 0:
		guarded = [user_view]
	if card.block_front > 0 and not allies.is_empty():
		guarded = guarded + [allies[0]] if not guarded.has(allies[0]) else guarded
	for i in guarded.size():
		var r:= _rect_of(guarded[i])
		var c:= r.get_center()
		var dd:= d + t(0.05 * i)
		_add({ "kind": "shield", "to": c, "radius": 95.0 * scale, "color": GUARD_COLOR.lightened(0.2), "width": 9.0, "life": 0.6, "delay": dd })
		_add({ "kind": "shield", "to": c, "radius": 70.0 * scale, "color": Color.WHITE, "width": 4.0, "life": 0.45, "delay": dd + t(0.06) })
		_soft_flash(r, Color(0.6, 0.8, 1.0, 0.4), 0.25, dd)
		_add({ "kind": "ring", "to": c, "radius": 90.0 * scale, "color": Color.WHITE, "width": 4.0, "life": 0.35, "delay": dd })
		for k in 10 + 3 * power:
			var way:= Vector2.UP.rotated(rng.randf_range(-1.4, 1.4))
			_add({ "kind": "star", "from": c, "to": c + way * rng.randf_range(90.0, 150.0), "size": 11.0, "color": GUARD_COLOR.lightened(0.4),
				"life": 0.45, "delay": dd + t(0.04) })

	# 味方を強くする：足もとから金の光が立ちのぼる
	if not card.allies_statuses.is_empty() or (not card.self_statuses.is_empty() and card.damage <= 0 and guarded.is_empty()):
		var lifted:= allies if not card.allies_statuses.is_empty() else [user_view]
		for i in lifted.size():
			var r:= _rect_of(lifted[i])
			var feet:= Vector2(r.get_center().x, r.end.y - 6.0)
			var dd:= d + t(0.04 * i)
			_add({ "kind": "ripple", "to": feet, "radius": 100.0, "color": RALLY_COLOR, "width": 5.0, "life": 0.55, "delay": dd })
			_soft_flash(r, Color(1.0, 0.9, 0.5, 0.3), 0.3, dd)
			_burst("star", r.get_center(), RALLY_COLOR, 6, 90.0, 0.5, dd + t(0.1))
			for k in 10 + 3 * power:
				var x:= feet.x + rng.randf_range(-r.size.x * 0.45, r.size.x * 0.45)
				_add({ "kind": "streak", "from": Vector2(x, feet.y), "to": Vector2(x, feet.y - rng.randf_range(120.0, 220.0)), "color": RALLY_COLOR if k % 3 else Color.WHITE,
					"width": 5.0, "life": 0.5, "delay": dd + t(0.03 * k) })

	# 弱らせる：紫のうずと、落ちる滴
	var debuffs:= card.enemy_statuses.duplicate()
	debuffs.merge(card.all_enemy_statuses)
	if not debuffs.is_empty() and not debuffs.has("poison"):
		var hit:= foes if not card.all_enemy_statuses.is_empty() else (targets if not targets.is_empty() else foes.slice(0, 1))
		for i in hit.size():
			var r:= _rect_of(hit[i])
			var dd:= d + t(0.15 + 0.04 * i)
			_add({ "kind": "spiral", "to": r.get_center(), "width": r.size.x * 0.8, "height": r.size.y * 0.9, "color": FLOURISH_DEBUFF, "life": 0.6, "delay": dd })
			_soft_flash(r, Color(0.5, 0.3, 0.8, 0.35), 0.3, dd)
			_burst("star", r.get_center(), FLOURISH_DEBUFF.lightened(0.3), 6, 80.0, 0.45, dd + t(0.1))
			for k in 4:
				_add({ "kind": "drop", "from": Vector2(r.get_center().x - 30.0 + 20.0 * k, r.position.y), "to": Vector2(r.get_center().x - 30.0 + 20.0 * k, r.end.y),
					"color": FLOURISH_DEBUFF, "life": 0.5, "delay": dd + t(0.05 * k) })

	# 治す・清める：白緑の光と星
	if card.heal_owner > 0 or card.heal_ally > 0 or card.cleanse > 0 or not card.cure.is_empty():
		var healed: Array = opts.get("ally", [user_view]) if card.heal_ally > 0 else [user_view]
		for v in healed:
			var r:= _rect_of(v)
			var c:= r.get_center()
			_add({ "kind": "glow", "to": c, "radius": 90.0, "color": Color(FLOURISH_HEAL, 0.45), "life": 0.6, "delay": d })
			_soft_flash(r, Color(0.7, 1.0, 0.7, 0.4), 0.3, d)
			_add({ "kind": "ring", "to": c, "radius": 100.0, "color": Color.WHITE, "width": 5.0, "life": 0.4, "delay": d })
			for k in 14:
				var x:= c.x + rng.randf_range(-40.0, 40.0)
				_add({ "kind": "star", "from": Vector2(x, r.end.y - 10.0), "to": Vector2(x, r.position.y - 60.0), "size": 11.0, "color": FLOURISH_HEAL if k % 2 else Color.WHITE,
					"life": 0.6, "delay": d + t(0.04 * k) })

	# 引く・エナジー：手札のほうへ光が飛ぶ
	var gives_cards:= card.draw + card.once_draw + card.tier_draw > 0
	var gives_energy:= card.energy_gain + card.next_energy > 0
	if gives_cards or gives_energy:
		var hand:= Vector2(size.x * 0.5, size.y - 60.0)
		var col:= FLOURISH_ENERGY if gives_energy else FLOURISH_DRAW
		var n:= clampi(card.draw + card.once_draw + card.energy_gain + card.next_energy + card.tier_draw, 1, 4)
		for k in 6 + 3 * n:
			var start:= uc + Vector2(rng.randf_range(-20.0, 20.0), rng.randf_range(-30.0, 10.0))
			_add({ "kind": "star", "from": start, "to": hand + Vector2(rng.randf_range(-160.0, 160.0), 0), "size": 11.0, "color": col,
				"life": 0.55, "delay": d + t(0.04 * k) })
		_add({ "kind": "ring", "to": uc, "radius": 100.0, "color": col, "width": 7.0, "life": 0.4, "delay": d })
		_add({ "kind": "glow", "to": uc, "radius": 70.0, "color": Color(col, 0.35), "life": 0.4, "delay": d })
		_soft_flash(u, Color(col, 0.35), 0.25, d)

	# どれにも当たらないカード：使った傭兵のまわりに金の輪と星
	if shapes.size() == before:
		_add({ "kind": "ring", "to": uc, "radius": 110.0, "color": FLOURISH_GOLD, "width": 8.0, "life": 0.45, "delay": d })
		_add({ "kind": "glow", "to": uc, "radius": 70.0, "color": Color(FLOURISH_GOLD, 0.35), "life": 0.4, "delay": d })
		_soft_flash(u, Color(1.0, 0.9, 0.6, 0.35), 0.25, d)
		_burst("spark", uc, FLOURISH_GOLD, 14, 110.0, 0.45, d)
		for k in 8:
			var way:= Vector2.UP.rotated(TAU * k / 8.0)
			_add({ "kind": "star", "from": uc, "to": uc + way * 110.0, "size": 11.0, "color": FLOURISH_GOLD, "life": 0.45, "delay": d + t(0.03) })


# 倒したときの、気持ちいい止め（どのカードでも）
func kill_pop(view, delay: float = 0.0) -> void:
	if not card_fx_on() or view == null or not is_instance_valid(view):
		return
	var r:= _rect_of(view)
	if r.size == Vector2.ZERO:
		return
	var c:= r.get_center()
	var d:= t(delay)
	_add({ "kind": "ring", "to": c, "radius": 140.0, "color": Color.WHITE, "width": 10.0, "life": 0.35, "delay": d })
	_add({ "kind": "ring", "to": c, "radius": 190.0, "color": FLOURISH_GOLD, "width": 5.0, "life": 0.5, "delay": d + t(0.05) })
	_add({ "kind": "glow", "to": c, "radius": maxf(r.size.x, r.size.y) * 0.5, "color": Color(1.0, 0.95, 0.8, 0.45), "life": 0.2, "delay": d })
	for k in 12:
		var way:= Vector2.RIGHT.rotated(TAU * k / 12.0 + rng.randf_range(-0.15, 0.15))
		_add({ "kind": "star", "from": c, "to": c + way * rng.randf_range(110.0, 170.0), "size": 10.0, "color": FLOURISH_GOLD if k % 2 else Color.WHITE,
			"life": 0.55, "delay": d })
	_burst("spark", c, Color(1.0, 0.9, 0.6), 14, 150.0, 0.45, d)
	for k in 10:
		_add({ "kind": "ray", "to": c, "way": Vector2.RIGHT.rotated(TAU * k / 10.0 + 0.15), "radius": rng.randf_range(130.0, 210.0), "width": 16.0, "color": Color(1.0, 0.86, 0.45, 0.7), "life": 0.4, "delay": d })
	_burst("shard", c, Color(0.95, 0.9, 0.8), 10, 130.0, 0.55, d)
	_shake_at(d, 7.0, 0.16)
