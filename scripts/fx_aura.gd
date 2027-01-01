extends Control






const HIDE_ALPHA:= 0.5
const RAGE_COLOR:= Color(1.0, 0.22, 0.15)
const FOCUS_COLOR:= Color(0.6, 1.0, 0.75)

var is_hidden:= false
var rage:= false
var focus:= 0
var time:= 0.0
# ずっと動かすと重いので、変わった瞬間だけ動いて、あとは止まった絵で残す（1/2）
const SHOW:= 1.0
var left:= 0.0
var shown:= ""

var base_alpha:= 1.0


func _init() -> void:
	name = "FxAura"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	set_process(false)



func update_from(combatant: Combatant, body: CanvasItem, dead: bool) -> void:
	var on:= Effects.card_fx_on() and combatant is Merc and not dead
	var was_hidden:= is_hidden
	is_hidden = on and combatant.get_status("hide") > 0
	rage = on and combatant.get_status("berserk") > 0
	focus = combatant.get_status("concentration") if on else 0

	if is_hidden and not was_hidden:
		base_alpha = body.self_modulate.a
		body.self_modulate.a = base_alpha * HIDE_ALPHA
	elif was_hidden and not is_hidden:
		body.self_modulate.a = base_alpha
	var active:= is_hidden or rage or focus > 0
	visible = active
	var now_shown:= "%s%s%d" % [is_hidden, rage, focus]
	if active and now_shown != shown:
		left = SHOW
	shown = now_shown
	set_process(active and left > 0.0)
	queue_redraw()


func is_active() -> bool:
	return is_hidden or rage or focus > 0


func _process(delta: float) -> void:
	time += delta
	left -= delta
	if left <= 0.0:
		set_process(false)
	queue_redraw()


func _draw() -> void:
	var box:= Rect2(Vector2.ZERO, size)
	if is_hidden:

		for k in 2:
			var sway:= sin(time * 3.0 + k * 2.1) * 8.0
			draw_set_transform(Vector2(size.x * 0.5 + sway, size.y - 8.0), 0.0, Vector2(1.0, 0.3))
			draw_circle(Vector2.ZERO, size.x * (0.32 - 0.07 * k), Color(0.18, 0.1, 0.3, 0.32))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if rage:

		var beat:= 0.35 + 0.35 * (0.5 + 0.5 * sin(time * 7.0))
		draw_rect(box.grow(-2), Color(RAGE_COLOR, beat), false, 4.0)
	if focus > 0:

		var center:= size * 0.5
		var rings:= clampi(focus, 1, 4)
		var width:= maxf(3.2 - 0.5 * focus, 1.0)
		for k in rings:
			var r:= minf(size.x, size.y) * (0.22 + 0.07 * k)
			draw_arc(center, r, time * 0.6 + k, time * 0.6 + k + TAU * 0.8, 24, Color(FOCUS_COLOR, 0.55), width, true)
		var reach:= minf(size.x, size.y) * 0.5
		for k in 4:
			var way:= Vector2.RIGHT.rotated(PI * 0.5 * k + time * 0.6)
			draw_line(center + way * reach * 0.35, center + way * reach * 0.55, Color(FOCUS_COLOR, 0.6), width, true)
