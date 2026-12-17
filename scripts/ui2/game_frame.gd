class_name GameFrame
extends RefCounted
# このゲームの絵と同じ作りの囲い：濃い茶の太い輪郭＋平らな木の色＋右側に少し濃い帯＋上に細い明るい筋＋四隅の釘。
# 町の吊り看板と同じ考え方。押せる所（ボタン・札）の囲いに使う。

const OUTLINE:= Color(0.13, 0.08, 0.05)
const WOOD:= Color(0.33, 0.22, 0.13)
const WOOD_DARK:= Color(0.27, 0.18, 0.1)
const WOOD_LIT:= Color(0.44, 0.3, 0.17)
const HILITE:= Color(0.62, 0.46, 0.28, 0.55)
const NAIL:= Color(0.62, 0.58, 0.52)
const GOLD:= Color(1.0, 0.82, 0.36)


# 札（大きめの囲い）を描く。lit = カーソルが乗っている、dim = 選べない
static func draw_plank(ci: CanvasItem, rect: Rect2, lit: bool = false, dim: bool = false, nails: bool = true) -> void:
	var fill: Color = WOOD_LIT if lit else WOOD
	if dim:
		fill = fill.darkened(0.35)
	var shadow:= StyleBoxFlat.new()
	shadow.bg_color = Color(0, 0, 0, 0.45)
	shadow.set_corner_radius_all(8)
	ci.draw_style_box(shadow, Rect2(rect.position + Vector2(5, 7), rect.size))
	var board:= StyleBoxFlat.new()
	board.bg_color = fill
	board.border_color = GOLD if lit else OUTLINE
	board.set_border_width_all(3)
	board.set_corner_radius_all(8)
	ci.draw_style_box(board, rect)
	# 右側の少し濃い帯（看板と同じ）
	var strip_w: float = minf(rect.size.x * 0.12, 26.0)
	ci.draw_rect(Rect2(rect.end.x - strip_w - 5, rect.position.y + 5, strip_w, rect.size.y - 10), Color(WOOD_DARK, 0.85 if not dim else 0.5))
	# 上の明るい筋
	ci.draw_line(rect.position + Vector2(10, 6), Vector2(rect.end.x - strip_w - 10, rect.position.y + 6), HILITE, 2.0)
	if nails:
		for c in [rect.position + Vector2(12, 12), Vector2(rect.end.x - 12, rect.position.y + 12), Vector2(rect.position.x + 12, rect.end.y - 12), rect.end - Vector2(12, 12)]:
			ci.draw_circle(c, 4.0, OUTLINE)
			ci.draw_circle(c - Vector2(1, 1), 2.2, NAIL)


# ボタン用（小さな木の札）。hover で金の縁
static func button_style(state: String, accent: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var box:= StyleBoxFlat.new()
	box.bg_color = WOOD_LIT if state == "hover" else (WOOD_DARK if state == "pressed" else WOOD)
	box.border_color = GOLD if state == "hover" else (accent if accent.a > 0 else OUTLINE)
	box.set_border_width_all(2)
	box.border_width_bottom = 4
	box.set_corner_radius_all(6)
	box.shadow_color = Color(0, 0, 0, 0.4)
	box.shadow_size = 3
	box.shadow_offset = Vector2(2, 3)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 4
	box.content_margin_bottom = 6
	return box


# 木の枠で囲った暗い板（団の画面の帯・タブと同じ）：板の縁、内側は暗い板、細い金の線、四隅の釘
static func draw_board(ci: CanvasItem, rect: Rect2) -> void:
	draw_plank(ci, rect, false, false, false)
	var inner:= rect.grow(-8)
	ci.draw_rect(inner, Color(0.09, 0.065, 0.045, 0.96))
	ci.draw_rect(inner, Color(0.86, 0.68, 0.3, 0.55), false, 1.5)
	for c in [rect.position + Vector2(5, 5), Vector2(rect.end.x - 5, rect.position.y + 5), Vector2(rect.position.x + 5, rect.end.y - 5), rect.end - Vector2(5, 5)]:
		ci.draw_circle(c, 3.4, Color(0.12, 0.08, 0.05))
		ci.draw_circle(c - Vector2(1, 1), 1.9, Color(0.72, 0.66, 0.55))


# 後ろに敷く枠の部品（rect は親の中の位置）
static func board(rect: Rect2) -> Control:
	var back:= Control.new()
	back.name = "BoardFrame"
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.position = rect.position
	back.size = rect.size
	back.draw.connect(func(): draw_board(back, Rect2(Vector2.ZERO, back.size)))
	return back


# 横に並んだ選択肢のあいだに金の縦線（境目をはっきり）
static func draw_dividers(box: Control, items: Array, top: float = 6.0, bottom_pad: float = 6.0) -> void:
	for k in range(1, items.size()):
		var a: Control = items[k - 1]
		var b: Control = items[k]
		if not (a.visible and b.visible):
			continue
		var x: float = (a.position.x + a.size.x + b.position.x) / 2.0
		box.draw_line(Vector2(x, top), Vector2(x, box.size.y - bottom_pad), Color(0.86, 0.68, 0.3, 0.75), 1.5)
