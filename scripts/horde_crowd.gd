class_name HordeCrowd
extends Control
# 戦役の群れ（1つの枠に大勢いる敵）の絵。小さい兵を何列も並べ、倒れた分だけ吹き飛ばして消す。

const MOST:= 40
const PER_ROW:= 8
const FLY_SECONDS:= 0.75
const COUNT_COLOR:= Color(1.0, 0.93, 0.7)

var who: Enemy
var room:= 120.0
var left:= 0
# 立っている者の番号（後ろの列から描く）と、吹き飛んでいる者 [番号, 経った秒, 横の勢い, 縦の勢い, 回り]
var standing: Array = []
var flying: Array = []
var fall_order: Array = []
# 「−12」の数と、経った秒
var lost_now:= 0
var lost_age:= 9.0


func setup(enemy: Enemy, width: float) -> void:
	who = enemy
	room = width
	left = enemy.horde_left()
	name = "HordeCrowd"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var most:= mini(enemy.horde_size, MOST)
	# 倒れる順番：ばらばらに、ただし最後の1人は前の列の真ん中に残す
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash(enemy.type_id)
	fall_order = range(most)
	for i in range(most - 1, 0, -1):
		var j:= rng.randi_range(0, i)
		var kept: int = fall_order[i]
		fall_order[i] = fall_order[j]
		fall_order[j] = kept
	var last:= mini(PER_ROW / 2, most - 1)
	fall_order.erase(last)
	fall_order.append(last)
	standing = fall_order.slice(most - _figures(left))
	set_process(false)


func _figures(people: int) -> int:
	return ceili(people * mini(who.horde_size, MOST) / float(who.horde_size)) if people > 0 else 0


func show_left(now: int) -> void:
	if now == left:
		return
	var down:= left - now
	left = now
	var want:= _figures(now)
	var most:= mini(who.horde_size, MOST)
	if want < standing.size() and Effects.enabled:
		for one in fall_order.slice(most - standing.size(), most - want):
			flying.append([one, -randf() * 0.18, randf_range(40.0, 150.0), randf_range(-260.0, -120.0), randf_range(2.0, 7.0)])
	standing = fall_order.slice(most - want)
	if down > 0:
		lost_now = down if lost_age > 0.5 else lost_now + down
		lost_age = 0.0
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	lost_age += delta
	for one in flying:
		one[1] += delta
	flying = flying.filter(func(one): return one[1] < FLY_SECONDS)
	if flying.is_empty() and lost_age > 1.2:
		set_process(false)
	queue_redraw()


# 番号の者の足もとの場所と、絵の高さ。0番の列がいちばん手前
func _spot(index: int) -> Array:
	var row:= index / PER_ROW
	var at:= index % PER_ROW
	var rows:= ceili(mini(who.horde_size, MOST) / float(PER_ROW))
	var depth:= row / float(maxi(rows - 1, 1))
	var height:= size.y * lerpf(0.5, 0.36, depth)
	var wide:= room * lerpf(0.86, 0.72, depth)
	var step:= wide / PER_ROW
	var x:= size.x / 2.0 - wide / 2.0 + step * (at + 0.5 + (0.25 if row % 2 == 1 else -0.25))
	var y:= size.y - size.y * 0.5 * depth
	return [Vector2(x, y), height]


func _draw() -> void:
	if who == null or who.image == null:
		return
	var picture: Texture2D = who.image
	var ratio:= picture.get_width() / float(picture.get_height())
	var order: Array = standing.duplicate()
	order.sort_custom(func(a, b): return a > b)
	for index in order:
		var spot: Array = _spot(index)
		var h: float = spot[1]
		var shade:= lerpf(1.0, 0.62, (index / PER_ROW) / 5.0)
		draw_texture_rect(picture, Rect2(spot[0] - Vector2(h * ratio / 2.0, h), Vector2(h * ratio, h)), false, Color(shade, shade, shade))
	for one in flying:
		var spot: Array = _spot(one[0])
		var t: float = maxf(one[1], 0.0)
		var h: float = spot[1]
		var at: Vector2 = spot[0] + Vector2(one[2] * t, one[3] * t + 420.0 * t * t) - Vector2(0, h / 2.0)
		draw_set_transform(at, one[4] * t, Vector2.ONE)
		draw_texture_rect(picture, Rect2(Vector2(-h * ratio / 2.0, -h / 2.0), Vector2(h * ratio, h)), false, Color(1, 1, 1, 1.0 - t / FLY_SECONDS))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var font:= UI.body_font()
	if font == null:
		return
	if left > 0:
		_words(font, "×%d" % left, UI.fs(24), Vector2(size.x / 2.0 + room * 0.46, size.y * 0.24), COUNT_COLOR, 1.0)
	if lost_age < 1.2 and lost_now > 0:
		_words(font, "−%d" % lost_now, UI.fs(30), Vector2(size.x / 2.0 + room * 0.2, size.y * 0.45 - lost_age * 30.0), Color(1.0, 0.55, 0.35), clampf(2.4 - lost_age * 2.0, 0.0, 1.0))


# 右端をそろえて書く（明るい字なので、暗い縁を付ける）
func _words(font: Font, text: String, font_size: int, right: Vector2, color: Color, alpha: float) -> void:
	var from:= right - Vector2(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x, 0)
	draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 8, Color(0.08, 0.05, 0.03, alpha))
	draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(color, alpha))
