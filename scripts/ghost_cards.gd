class_name GhostCards
extends Control
# 相手の団（ゴースト）が札を引いて使う仕草（賭け試合・友人戦だけ。絵コンテ anim_board.png）。
#   ① 札を引く：右上の相手の山札から、札が1枚ずつ飛んできて、裏向きの手札（扇形）になる
#   ① 使う札を決める：使う札が手札から抜け出して傭兵の頭上へ飛び、小さくなって名札になる
#   ③ 予告が働く：名札が表向きの札に戻って大きくなり、使う傭兵が少し前に踏み出す。働いたら札は捨て札へ飛ぶ
# 札が名札に変わり、名札が札に戻る動きで、「手札のこの札が、この予告になった」を文字なしで見せる。
#
# 今の相手は、札から行動を作った仮のゴースト（Mirror）で、本当の山札・手札はまだ持っていない。
# そのため、引くのは「この番に使う札」の枚数だけ（使わない札を見せると、無い手札をあるように見せてしまう）。
# 本当の手札を持つゴーストができたら、deal に手札を渡せば、使わない札は裏向きのまま扇に残る。
#
# 時間（秒）は演出の速さの設定（Settings.ghost_speed）と、③のあいだに画面を押したときの早送りで縮む。

const DRAW_TIME:= 0.08
const TAG_TIME:= 0.25
const SHOW_TIME:= 0.35
const SPEEDS:= [1.0, 0.6, 0.35]
const HURRY:= 0.25

const BACK:= Color("#2c2140")
const BACK_RIM:= Color("#c8a050")
const TAG_BG:= Color("#f3ead8")
const TAG_INK:= Color("#3a2a1e")
const STRIPE_ATTACK:= Color("#a8322a")
const STRIPE_GUARD:= Color("#2f5a9a")
const STRIPE_KEG:= Color("#e0782a")
const STRIPE_OTHER:= Color("#3a7a4a")
const SMALL:= Vector2(34, 48)
const BIG_RATIO:= 0.55

var battle: Node
var deck_pile: Control
var discard_pile: Control
var discard_count:= 0
var hurried:= false
# 敵 → 名札
var tags:= {}


static func speed() -> float:
	return SPEEDS[clampi(Settings.ghost_speed, 0, SPEEDS.size() - 1)]


func _time(base: float) -> float:
	return base * speed() * (HURRY if hurried else 1.0)


static func make(host: Node) -> GhostCards:
	var layer:= GhostCards.new()
	layer.name = "GhostCards"
	layer.battle = host
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.z_index = 40
	host.add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer._make_piles()
	return layer


func _make_piles() -> void:
	var view:= get_viewport_rect().size
	deck_pile = _back_card(SMALL)
	deck_pile.name = "GhostDeck"
	add_child(deck_pile)
	deck_pile.position = Vector2(view.x - SMALL.x - 10, 150)
	var deck_label:= _caption(L.t("ui2.ghost.deck"))
	deck_label.position = Vector2(-12, SMALL.y)
	deck_pile.add_child(deck_label)
	discard_pile = _back_card(SMALL)
	discard_pile.name = "GhostDiscard"
	discard_pile.modulate = Color(1, 1, 1, 0.55)
	add_child(discard_pile)
	discard_pile.position = Vector2(view.x - SMALL.x - 10, 220)
	var discard_label:= _caption(L.t("ui2.ghost.discard"))
	discard_label.name = "DiscardLabel"
	discard_label.position = Vector2(-12, SMALL.y)
	discard_pile.add_child(discard_label)


func _caption(text: String) -> Label:
	var label:= Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("outline_size", 4)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.custom_minimum_size.x = SMALL.x + 24
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


# 裏向きの札（紫の地に金の縁と丸）
func _back_card(card_size: Vector2) -> Control:
	var card:= Control.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.size = card_size
	card.pivot_offset = card_size / 2.0
	card.draw.connect(func():
		var rect:= Rect2(Vector2.ZERO, card.size)
		card.draw_rect(rect, BACK)
		card.draw_rect(rect.grow(-2), BACK_RIM, false, 1.5)
		card.draw_arc(card.size / 2.0, minf(card.size.x, card.size.y) * 0.22, 0, TAU, 20, BACK_RIM, 1.5, true))
	return card


# ------------------------------------------------------------ ① 札を引いて、使う札を名札にする

# plays: [{ "enemy": Enemy, "card": 札のパス（無ければ ""）, "label": 名前 }, ...]（予告の順）
func deal(plays: Array) -> void:
	hurried = false
	_clear_tags()
	if plays.is_empty():
		return
	var view:= get_viewport_rect().size
	var fan_center:= Vector2(view.x * 0.62, 205)
	var fan: Array = []
	var count:= plays.size()
	# 山札から1枚ずつ、裏向きの扇へ
	for i in count:
		var card:= _back_card(SMALL)
		add_child(card)
		card.position = deck_pile.position
		var spread:= (i - (count - 1) / 2.0)
		var goal:= fan_center + Vector2(spread * (SMALL.x * 0.75), absf(spread) * 4.0) - SMALL / 2.0
		var tween:= create_tween().set_parallel()
		tween.tween_property(card, "position", goal, _time(DRAW_TIME) * 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(card, "rotation", deg_to_rad(spread * 7.0), _time(DRAW_TIME) * 2.0)
		Sfx.play("draw")
		fan.append(card)
		await get_tree().create_timer(_time(DRAW_TIME)).timeout
	await get_tree().create_timer(_time(DRAW_TIME) * 2.0).timeout
	# 使う札が抜け出して頭上へ飛び、小さくなって名札になる
	for i in count:
		var play: Dictionary = plays[i]
		var card: Control = fan[i]
		var tag:= _make_tag(play, i + 1)
		add_child(tag)
		var spot:= _tag_spot(play["enemy"], tag)
		tag.position = spot
		tag.modulate.a = 0.0
		var tween:= create_tween().set_parallel()
		tween.tween_property(card, "position", spot + (tag.size - SMALL) / 2.0, _time(TAG_TIME)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(card, "rotation", 0.0, _time(TAG_TIME))
		tween.tween_property(card, "scale", Vector2(0.5, 0.5), _time(TAG_TIME))
		await tween.finished
		card.queue_free()
		var show:= create_tween()
		show.tween_property(tag, "modulate:a", 1.0, _time(TAG_TIME) * 0.4)
		tags[play["enemy"]] = tag
	sync()


func _make_tag(play: Dictionary, order: int) -> PanelContainer:
	var tag:= PanelContainer.new()
	tag.name = "GhostTag%d" % order
	tag.mouse_filter = Control.MOUSE_FILTER_STOP
	var style:= StyleBoxFlat.new()
	style.bg_color = TAG_BG
	style.border_color = Color(0.25, 0.18, 0.12)
	style.set_border_width_all(1)
	style.border_width_left = 6
	style.set_corner_radius_all(3)
	style.content_margin_left = 9
	style.content_margin_right = 6
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	var card:= _card_of(play)
	style.border_color = _stripe(card)
	tag.add_theme_stylebox_override("panel", style)
	var label:= Label.new()
	label.text = "%s %s" % [_order_mark(order), _name_of(play, card)]
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", TAG_INK)
	tag.add_child(label)
	tag.set_meta("play", play)
	tag.set_meta("text", label)
	tag.size = tag.get_combined_minimum_size()
	tag.pivot_offset = tag.size / 2.0
	# 名札を押すと、ふつうの大きさの札を出して中身を読めるようにする
	tag.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_peek(tag))
	return tag


static func _order_mark(order: int) -> String:
	return ["①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧", "⑨"][clampi(order - 1, 0, 8)]


func _card_of(play: Dictionary) -> CardData:
	var card_path:= String(play.get("card", ""))
	if card_path != "" and ResourceLoader.exists(card_path):
		return load(card_path) as CardData
	return null


func _name_of(play: Dictionary, card: CardData) -> String:
	return card.shown_name() if card != null else String(play.get("label", "?"))


func _stripe(card: CardData) -> Color:
	if card == null:
		return STRIPE_OTHER
	if card.resource_path.contains("keg") or card.resource_path.contains("barrel"):
		return STRIPE_KEG
	if card.damage > 0:
		return STRIPE_ATTACK
	if card.block + card.block_self + card.block_front + card.block_all > 0:
		return STRIPE_GUARD
	return STRIPE_OTHER


# 名札を置く場所：その敵の予告のすぐ下
func _tag_spot(enemy: Object, tag: Control) -> Vector2:
	var enemy_view: Control = battle._view_of(enemy) if battle.has_method("_view_of") else null
	if enemy_view == null:
		return Vector2(600, 90)
	var anchor: Control = enemy_view.intent_box if enemy_view.intent_box != null and enemy_view.intent_box.visible else enemy_view.body
	var rect:= anchor.get_global_rect()
	# 狙う相手の名前（→〇〇）の行があれば、その下まで下げる
	var aim: Control = enemy_view.intent_label if "intent_label" in enemy_view else null
	if aim != null and is_instance_valid(aim) and aim.is_visible_in_tree() and aim.text != "":
		rect = rect.merge(aim.get_global_rect())
	# 予告のすぐ下（頭の上）。上に置くと、予告の数字や画面の上の帯と重なるため
	var at:= Vector2(rect.get_center().x - tag.size.x / 2.0, rect.end.y + 1.0)
	var view:= get_viewport_rect().size
	at.x = clampf(at.x, 4.0, view.x - tag.size.x - 4.0)
	at.y = maxf(at.y, 72.0)
	return at - get_global_rect().position


# 予告が消えた（怯み・倒れたなど）札は、名札に線を引いて暗くする
func sync() -> void:
	for enemy in tags.keys():
		var tag: Control = tags[enemy]
		if not is_instance_valid(tag):
			tags.erase(enemy)
			continue
		var gone: bool = enemy.is_dead() or enemy.flinched or ("asleep" in enemy and enemy.asleep)
		var label: Label = tag.get_meta("text")
		if gone and not tag.has_meta("struck"):
			tag.set_meta("struck", true)
			tag.modulate = Color(0.55, 0.55, 0.55, 0.85)
			var line:= Control.new()
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			line.set_anchors_preset(Control.PRESET_FULL_RECT)
			line.draw.connect(func(): line.draw_line(Vector2(2, line.size.y / 2.0), Vector2(line.size.x - 2, line.size.y / 2.0), Color(0.6, 0.1, 0.1), 2.0))
			label.add_child(line)
			line.size = label.size


func _clear_tags() -> void:
	for tag in tags.values():
		if is_instance_valid(tag):
			tag.queue_free()
	tags = {}


# ------------------------------------------------------------ ③ 予告が働く

# 名札が表向きの札に戻って大きくなり、使う傭兵が少し前に踏み出す
func reveal(enemy: Object) -> void:
	if not tags.has(enemy) or not is_instance_valid(tags[enemy]):
		return
	var tag: Control = tags[enemy]
	tags.erase(enemy)
	if tag.has_meta("struck"):
		tag.queue_free()
		return
	var play: Dictionary = tag.get_meta("play")
	var shown:= _face_card(play, int(enemy.tier) if "tier" in enemy else 1)
	add_child(shown)
	shown.pivot_offset = shown.size / 2.0
	shown.position = tag.position + (tag.size - shown.size) / 2.0
	shown.scale = Vector2(0.3, 0.3)
	tag.queue_free()
	var goal:= shown.position + Vector2(0, -shown.size.y * 0.15)
	goal.y = maxf(goal.y, 70.0)
	var grow:= create_tween().set_parallel()
	grow.tween_property(shown, "scale", Vector2.ONE, _time(SHOW_TIME) * 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	grow.tween_property(shown, "position", goal, _time(SHOW_TIME) * 0.5)
	_step_forward(enemy)
	await get_tree().create_timer(_time(SHOW_TIME)).timeout
	shown.set_meta("done", true)
	tags[enemy] = shown


# 働いたあと：札は捨て札へ飛ぶ
func discard(enemy: Object) -> void:
	if not tags.has(enemy) or not is_instance_valid(tags[enemy]):
		return
	var shown: Control = tags[enemy]
	tags.erase(enemy)
	if not shown.has_meta("done"):
		shown.queue_free()
		return
	var fly:= create_tween().set_parallel()
	fly.tween_property(shown, "position", discard_pile.position + (SMALL - shown.size) / 2.0, _time(SHOW_TIME) * 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fly.tween_property(shown, "scale", SMALL / shown.size, _time(SHOW_TIME) * 0.6)
	fly.chain().tween_callback(func():
		shown.queue_free()
		discard_count += 1
		discard_pile.modulate.a = 1.0
		var label: Label = discard_pile.get_node_or_null("DiscardLabel")
		if label != null:
			label.text = "%s %d" % [L.t("ui2.ghost.discard"), discard_count])


func _face_card(play: Dictionary, tier: int) -> Control:
	var card:= _card_of(play)
	if card != null:
		var small:= CardView.make_small(card, tier, BIG_RATIO)
		small.mouse_filter = Control.MOUSE_FILTER_IGNORE
		small.size = CardView.SIZE * BIG_RATIO
		return small
	var plain:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = TAG_BG
	style.border_color = STRIPE_ATTACK
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	plain.add_theme_stylebox_override("panel", style)
	var label:= Label.new()
	label.text = String(play.get("label", "?"))
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", TAG_INK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.custom_minimum_size = CardView.SIZE * BIG_RATIO - Vector2(16, 16)
	plain.add_child(label)
	plain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plain.size = CardView.SIZE * BIG_RATIO
	return plain


func _step_forward(enemy: Object) -> void:
	var enemy_view: Control = battle._view_of(enemy) if battle.has_method("_view_of") else null
	if enemy_view == null or enemy_view.body == null:
		return
	var body: Control = enemy_view.body
	var from:= body.position
	var step:= create_tween()
	step.tween_property(body, "position:x", from.x - 14.0, _time(SHOW_TIME) * 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	step.tween_property(body, "position:x", from.x, _time(SHOW_TIME) * 0.4)


# 名札を押したとき：ふつうの大きさの札を出す（もう一度押すと消える）
func _peek(tag: Control) -> void:
	var old:= get_node_or_null("GhostPeek")
	if old != null:
		old.queue_free()
		return
	var play: Dictionary = tag.get_meta("play")
	var enemy: Object = play.get("enemy")
	var shown:= _face_card(play, int(enemy.tier) if enemy != null and "tier" in enemy else 1)
	shown.name = "GhostPeek"
	shown.scale = Vector2(1.0 / BIG_RATIO * 0.8, 1.0 / BIG_RATIO * 0.8)
	add_child(shown)
	var view:= get_viewport_rect().size
	shown.position = Vector2(clampf(tag.position.x, 8, view.x - shown.size.x * shown.scale.x - 8), tag.position.y + tag.size.y + 6)
	shown.mouse_filter = Control.MOUSE_FILTER_STOP
	shown.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			shown.queue_free())


# ③ のあいだに画面を押したら、残りの演出を早送りする
func hurry() -> void:
	hurried = true


func phase_over() -> void:
	hurried = false
