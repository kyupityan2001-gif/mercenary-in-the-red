class_name FoeMood
extends Control
# 敵が次に何をしようとしているかを、体のまわりの様子で見せる（数字や説明は予告の印のまま。ここは見た目だけ）。
# - charge：力をためている（光の粒が体へ吸い込まれ、足もとの輪が縮み、体が熱く明滅する）
# - unleash：ためた力を、いま放とうとしている（赤い炎が噴き上がる）
# - heal：回復しようとしている（緑の光と、立ちのぼる十字）
# - buff：自分や仲間を強くしようとしている（金色の山形が立ちのぼる）
# - call：仲間を呼ぼうとしている（頭から輪が広がる）
# - curse：弱らせる術だけを掛けようとしている（紫のもやが渦を巻く）
# ずっと動かすと、画面全体を描き直し続けて重い（1/2）。出た瞬間だけ SHOW 秒動いて、あとは止まった絵で残す。
# 予告の印から決めるので、予告が隠れる場面では何も出ない。「カードの演出」を切ると出ない。

const HEAL_ICONS:= ["intent_heal", "intent_tend", "intent_lick"]
const COLORS:= {
	"charge": Color(1.0, 0.62, 0.15), "unleash": Color(1.0, 0.25, 0.12), "heal": Color(0.4, 1.0, 0.5),
	"buff": Color(1.0, 0.82, 0.3), "call": Color(1.0, 0.9, 0.6), "curse": Color(0.72, 0.4, 1.0),
}
const FRAME:= 1.0 / 30.0
const SHOW:= 1.0

var kind:= ""
var time:= 0.0
var wait:= 0.0
var left:= 0.0
var power:= 1.0
var back: Control


func _init() -> void:
	name = "FoeMood"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# 体の後ろに描く分（光・炎）
	back = Control.new()
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.show_behind_parent = true
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.draw.connect(_draw_back)
	set_process(false)


# 予告の印（parts）から、見せる様子を決める。大事な順（ため → 放つ → 回復 → 呼ぶ → 強化 → 弱らせる）
static func kind_of(enemy: Enemy, parts: Array) -> String:
	if enemy == null or enemy.is_dead() or parts.is_empty():
		return ""
	var attacks:= false
	var buffs:= false
	var curses:= false
	var heals:= false
	var calls:= false
	for part in parts:
		# 闘技場の相手（札を何枚も使う）は、様子を1つに決められないので出さない
		if part.has("act") or part.has("master"):
			return ""
		if part.get("windup", false):
			return "charge"
		var icon:= String(part.get("icon", ""))
		if icon in ["intent_attack", "intent_attack_all"]:
			attacks = true
		elif icon in HEAL_ICONS:
			heals = true
		elif icon == "intent_revive":
			calls = true
		elif icon == "intent_allies" or String(part.get("before", "")) in ["intent_self", "intent_allies"]:
			buffs = true
		elif icon in CombatantView.STATUS_BAD:
			curses = true
	if attacks and not enemy.flinched and enemy.just_wound():
		return "unleash"
	if heals:
		return "heal"
	if calls:
		return "call"
	if buffs:
		return "buff"
	return "curse" if curses and not attacks else ""


func show_kind(next: String, strong: float = 1.0) -> void:
	power = strong
	if next == kind:
		return
	kind = next
	visible = kind != ""
	back.visible = visible
	left = SHOW
	wait = 0.0
	set_process(visible)
	queue_redraw()
	back.queue_redraw()
	if kind == "":
		var body:= get_parent() as CanvasItem
		if body != null:
			body.self_modulate = Color(1, 1, 1, body.self_modulate.a)


func _process(delta: float) -> void:
	time += delta
	left -= delta
	if left <= 0.0:
		set_process(false)
		_rest()
		return
	wait -= delta
	if wait > 0.0:
		return
	wait = FRAME
	var body:= get_parent() as CanvasItem
	if body != null and kind in ["charge", "unleash"]:
		# 体が熱く明滅する（放つ直前は、速く赤く）
		var beat:= 0.5 + 0.5 * sin(time * (5.0 if kind == "charge" else 11.0))
		var warm:= Color(1.0 + 0.35 * beat, 1.0 + 0.12 * beat, 1.0 - 0.15 * beat) if kind == "charge" else Color(1.0 + 0.5 * beat, 1.0 - 0.12 * beat, 1.0 - 0.18 * beat)
		body.self_modulate = Color(warm, body.self_modulate.a)
	queue_redraw()
	back.queue_redraw()


# 動き終わり：体の色だけを、ためは橙・放つ直前は赤に残す。線は少し薄くして、体や数字のじゃまをしない
func _rest() -> void:
	var body:= get_parent() as CanvasItem
	if body != null and kind in ["charge", "unleash"]:
		body.self_modulate = Color(Color(1.2, 1.06, 0.92) if kind == "charge" else Color(1.35, 0.92, 0.88), body.self_modulate.a)
	queue_redraw()
	back.queue_redraw()


func _color(alpha: float) -> Color:
	return Color(COLORS.get(kind, Color.WHITE), alpha)


# 体の後ろ：ぼんやりした光と、炎
func _draw_back() -> void:
	if kind == "":
		return
	var s:= back.size
	var middle:= Vector2(s.x * 0.5, s.y * 0.55)
	var reach:= minf(s.x, s.y)
	var beat:= 0.5 + 0.5 * sin(time * (5.0 if kind != "unleash" else 11.0))
	for k in 3:
		back.draw_circle(middle, reach * (0.64 - 0.14 * k) * (0.94 + 0.1 * beat), _color((0.05 + 0.035 * beat) * power))
	if kind in ["charge", "unleash"]:
		var tongues:= 9 if kind == "charge" else 13
		for k in tongues:
			var at:= (k + 0.5) / tongues
			var flick:= 0.55 + 0.45 * sin(time * (6.0 if kind == "charge" else 12.0) + k * 1.9)
			var tall:= s.y * (0.34 if kind == "charge" else 0.62) * flick * (1.0 - absf(at - 0.5) * 0.9) * power
			var x:= s.x * (0.02 + 0.96 * at)
			var foot:= s.y * 0.98
			var wide:= s.x * 0.085
			var tip:= Vector2(x + sin(time * 4.0 + k) * 6.0, foot - s.y * 0.35 - tall)
			back.draw_colored_polygon(PackedVector2Array([Vector2(x - wide, foot), tip, Vector2(x + wide, foot)]), _color(0.3))
			back.draw_colored_polygon(PackedVector2Array([Vector2(x - wide * 0.5, foot), tip.lerp(Vector2(x, foot), 0.35), Vector2(x + wide * 0.5, foot)]), Color(1.0, 0.92, 0.5, 0.3))


# 体の手前：粒・輪・印
func _draw() -> void:
	if kind == "":
		return
	var s:= size
	var middle:= Vector2(s.x * 0.5, s.y * 0.55)
	var reach:= minf(s.x, s.y)
	match kind:
		"charge":
			for k in 16:
				var go:= fposmod(time * 0.85 + k * 0.381, 1.0)
				var way:= Vector2.RIGHT.rotated(k * 2.399 + 0.3 * time)
				var far:= reach * (0.85 * (1.0 - go) + 0.1)
				var here:= middle + way * far
				draw_line(here, here + way * (16.0 * (1.0 - go) + 3.0), _color(0.95 * minf(go * 3.0, 1.0)), 3.0, true)
			for k in 2:
				var go:= fposmod(time * 0.8 + k * 0.5, 1.0)
				draw_set_transform(Vector2(s.x * 0.5, s.y * 0.97), 0.0, Vector2(1.0, 0.3))
				draw_arc(Vector2.ZERO, reach * (0.75 * (1.0 - go) + 0.08), 0.0, TAU, 28, _color(0.85 * go), 4.0, true)
				draw_set_transform(Vector2.ZERO)
		"unleash":
			for k in 14:
				var go:= fposmod(time * 1.5 + k * 0.271, 1.0)
				var x:= s.x * fposmod(k * 0.377, 1.0)
				var here:= Vector2(x + sin(time * 5.0 + k) * 5.0, s.y * (1.0 - 1.1 * go))
				draw_circle(here, 3.6 * (1.0 - go) + 1.0, Color(1.0, 0.75, 0.3, 0.95 * (1.0 - go)))
		"heal":
			for k in 7:
				var go:= fposmod(time * 0.55 + k * 0.311, 1.0)
				var here:= Vector2(s.x * (0.1 + 0.8 * fposmod(k * 0.43, 1.0)) + sin(time * 2.0 + k) * 4.0, s.y * (0.95 - 0.95 * go))
				var arm:= 5.0 + 3.0 * (k % 3)
				var tint:= _color(sin(go * PI))
				var rim:= Color(0.02, 0.18, 0.06, 0.55 * sin(go * PI))
				draw_line(here - Vector2(arm + 1.5, 0), here + Vector2(arm + 1.5, 0), rim, 7.0)
				draw_line(here - Vector2(0, arm + 1.5), here + Vector2(0, arm + 1.5), rim, 7.0)
				draw_line(here - Vector2(arm, 0), here + Vector2(arm, 0), tint, 4.0)
				draw_line(here - Vector2(0, arm), here + Vector2(0, arm), tint, 4.0)
		"buff":
			for k in 5:
				var go:= fposmod(time * 0.6 + k * 0.2, 1.0)
				var here:= Vector2(s.x * [0.5, 0.16, 0.84, 0.32, 0.68][k], s.y * (0.95 - 0.85 * go))
				var tint:= _color(sin(go * PI))
				for row in 2:
					var at:= here + Vector2(0, 9.0 * row)
					draw_polyline(PackedVector2Array([at + Vector2(-9, 7), at, at + Vector2(9, 7)]), Color(0.2, 0.12, 0.0, 0.5 * sin(go * PI)), 7.0, true)
					draw_polyline(PackedVector2Array([at + Vector2(-9, 7), at, at + Vector2(9, 7)]), tint, 4.0, true)
		"call":
			var mouth:= Vector2(s.x * 0.5, s.y * 0.22)
			for k in 3:
				var go:= fposmod(time * 0.7 + k / 3.0, 1.0)
				for side in [0.0, PI]:
					draw_arc(mouth, reach * (0.15 + 0.5 * go), side - 0.55, side + 0.55, 12, _color(0.9 * (1.0 - go)), 4.0, true)
		"curse":
			for k in 9:
				var turn:= time * 1.6 + k * TAU / 9.0
				var lift:= 0.5 + 0.5 * sin(time * 1.1 + k * 1.3)
				draw_set_transform(Vector2(s.x * 0.5, s.y * (0.35 + 0.5 * lift)), 0.0, Vector2(1.0, 0.35))
				draw_circle(Vector2.RIGHT.rotated(turn) * reach * 0.52, 7.0, _color(0.5))
				draw_set_transform(Vector2.ZERO)
