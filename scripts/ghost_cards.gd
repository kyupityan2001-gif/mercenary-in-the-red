class_name GhostCards
extends Control
# 相手の団（ゴースト）が札を引いて使う仕草（賭け試合・友人戦だけ。絵コンテ anim_board.png）。
#   ① 札を引く：右上の相手の山札から、札が1枚ずつ飛んできて、裏向きの手札（扇形）になる
#   ① 使う札を決める：使う札が手札から抜け出して傭兵の頭上へ飛び、小さくなって名札になる
#   ③ 予告が働く：名札が表向きの札に戻って大きくなり、使う傭兵が少し前に踏み出す。働いたら札は捨て札へ飛ぶ
# 札が名札に変わり、名札が札に戻る動きで、「手札のこの札が、この予告になった」を文字なしで見せる。
#
# 相手が団の写し（友人戦など）のときは、本当の山札・手札（GhostDeck）を持つ。手札は5枚引き、使わない札は裏向きのまま
# 右の「相手の手札」に置く（管理者モードでは、押すと中身と、AIが試した並びの上位3つが見られる）。
# 賭け試合の仮の相手（遠征の敵の型）は手札を持たないので、使う札の枚数だけ引く。
#
# 時間（秒）は演出の速さの設定（Settings.ghost_speed）と、③のあいだに画面を押したときの早送りで縮む。

const DRAW_TIME:= 0.08
const TAG_TIME:= 0.25
const SHOW_TIME:= 0.35
const SPEEDS:= [1.0, 0.6, 0.35]
const HURRY:= 0.25

const DetailPopup:= preload("res://scripts/detail_popup.gd")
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
# 敵 → 名札の並び（予告の順）
var tags:= {}
var hand_pile: Control
var held: Array = []
var deck_ref: GhostDeck = null
# ③ で表向きになっている札（敵 → 札）
var shown_now:= {}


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
	layer._make_divider()
	return layer


# 自分の団と相手の団のあいだの点線（毎フレーム、両端の傭兵・敵の位置に合わせる）
var divider: Control
var divider_x:= -1.0


func _make_divider() -> void:
	divider = Control.new()
	divider.name = "TeamDivider"
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.z_index = -39
	add_child(divider)
	divider.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	divider.draw.connect(func():
		if divider_x < 0.0:
			return
		var y:= 80.0
		var bottom:= get_viewport_rect().size.y * 0.655
		while y < bottom:
			divider.draw_line(Vector2(divider_x, y), Vector2(divider_x, minf(y + 8.0, bottom)), Color(0.98, 0.95, 0.88, 0.75), 2.0)
			y += 14.0)


func _process(_delta: float) -> void:
	if divider == null or battle == null:
		return
	var right:= -1.0
	var left:= 99999.0
	for view in battle.merc_views.values():
		if is_instance_valid(view) and view.is_visible_in_tree():
			right = maxf(right, view.get_global_rect().end.x)
	for view in battle.enemy_views:
		if is_instance_valid(view) and view.is_visible_in_tree():
			left = minf(left, view.get_global_rect().position.x)
	var x:= (right + left) / 2.0 - get_global_rect().position.x if right > 0.0 and left < 99999.0 else -1.0
	if absf(x - divider_x) > 0.5:
		divider_x = x
		divider.queue_redraw()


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
	hand_pile = Control.new()
	hand_pile.name = "GhostHand"
	hand_pile.size = Vector2(SMALL.x + 30, SMALL.y + 18)
	hand_pile.position = Vector2(view.x - SMALL.x - 34, 290)
	hand_pile.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(hand_pile)
	var hand_label:= _caption(L.t("ui2.ghost.hand"))
	hand_label.name = "HandLabel"
	hand_label.position = Vector2(0, SMALL.y * 0.7 + 2)
	hand_pile.add_child(hand_label)
	hand_pile.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_show_hand())


# 道具袋の枠（賭け試合・友人戦では使わない）に、山札・捨て札・手札を横に並べる
func dock_later(frame_of: Callable) -> void:
	for i in 3:
		await get_tree().process_frame
	var frame: Control = frame_of.call()
	if frame == null or not is_instance_valid(frame) or not frame.is_visible_in_tree():
		return
	var rect:= frame.get_global_rect()
	rect.position -= get_global_rect().position
	var step:= 76.0
	var left:= rect.position.x + (rect.size.x - (step * 2.0 + SMALL.x + 30.0)) / 2.0
	var top:= rect.position.y + maxf(1.0, (rect.size.y - SMALL.y - 14.0) / 2.0)
	deck_pile.position = Vector2(left, top)
	discard_pile.position = Vector2(left + step, top)
	hand_pile.position = Vector2(left + step * 2.0, top)
	for card in held:
		if is_instance_valid(card):
			card.position = hand_pile.position + Vector2(held.find(card) * 5.0, 0)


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
func deal(plays: Array, deck: GhostDeck = null) -> void:
	hurried = false
	deck_ref = deck
	_clear_tags()
	var count:= plays.size()
	if deck != null:
		count = deck.piles.hand.size()
		_update_counts()
	if count == 0:
		return
	var view:= get_viewport_rect().size
	var fan_center:= Vector2(view.x * 0.62, 205)
	var fan: Array = []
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
	var used_slots: Array = []
	for i in plays.size():
		var play: Dictionary = plays[i]
		var slot: int = int(play.get("slot", i))
		used_slots.append(slot)
		var card: Control
		if play.get("gear", false) or slot >= fan.size():
			# 装備の技：手札からではなく、その者の足もとから出る
			card = _back_card(SMALL)
			add_child(card)
			var owner_view: Control = battle._view_of(play["enemy"]) if battle.has_method("_view_of") else null
			card.position = (owner_view.get_global_rect().get_center() - get_global_rect().position - SMALL / 2.0) if owner_view != null else deck_pile.position
		else:
			card = fan[clampi(slot, 0, fan.size() - 1)]
		var tag:= _make_tag(play, i + 1)
		add_child(tag)
		var stacked: Array = tags.get(play["enemy"], [])
		var spot:= _row_spot(tag) if _hidden() else _tag_spot(play["enemy"], tag)
		if _hidden():
			pass
		elif _name_line(play["enemy"]) != null:
			# 見本の並び：名札は名前のすぐ上に、下から積む。前の名札は1段ずつ上へ（①が上、②が下の順のまま）
			for old in stacked:
				if is_instance_valid(old):
					create_tween().tween_property(old, "position:y", old.position.y - tag.size.y - 2.0, _time(TAG_TIME) * 0.5)
		else:
			spot += Vector2(0, stacked.reduce(func(total, one): return total + one.size.y + 2.0, 0.0))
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
		stacked.append(tag)
		tags[play["enemy"]] = stacked
		row_order.append(tag)
		if not _hidden():
			_make_room(play["enemy"])
	# 使わない札は、裏向きのまま「相手の手札」へ
	for i in fan.size():
		if i in used_slots:
			continue
		var card: Control = fan[i]
		held.append(card)
		var goal:= hand_pile.position + Vector2((held.size() - 1) * 5.0, 0)
		var tween:= create_tween().set_parallel()
		tween.tween_property(card, "position", goal, _time(TAG_TIME)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(card, "rotation", 0.0, _time(TAG_TIME))
		tween.tween_property(card, "scale", Vector2(0.7, 0.7), _time(TAG_TIME))
	_update_counts()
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
			_hover_off()
			# 右クリック：その札の数字がどういう計算でそうなっているか
			if event.button_index == MOUSE_BUTTON_RIGHT and battle != null and battle.has_method("ghost_card_breakdown"):
				var why: String = battle.ghost_card_breakdown(play)
				if why != "":
					var shown_card:= _card_of(play)
					tag.set_meta("detail", { "kind": "info", "title": L.t("ui2.ghost.breakdown_title", { "name": shown_card.shown_name() if shown_card != null else "" }), "text": why })
					load("res://scripts/detail_popup.gd").open(tag)
					tag.accept_event()
					return
			# 誰が使うかを伏せているときは、その札だけを大きく見せる
			if _hidden():
				_peek(tag)
				return
			_open_intents(play.get("enemy")))
	# PC：カーソルを合わせると、その札をふつうの大きさで出す（離すと消える）
	tag.mouse_entered.connect(_hover_on.bind(tag))
	tag.mouse_exited.connect(_hover_off)
	return tag


func _hover_on(tag: Control) -> void:
	_hover_off()
	if not is_instance_valid(tag) or not tag.is_visible_in_tree():
		return
	_hover_show(tag.get_meta("play"), tag.get_global_rect())


# 予告の数字にカーソルが乗ったとき：その敵の k 枚目の札を出す
func hover_intent(enemy: Object, k: int, anchor: Control) -> void:
	_hover_off()
	var list: Array = tags.get(enemy, [])
	if k < 0 or k >= list.size() or not is_instance_valid(list[k]) or not is_instance_valid(anchor):
		return
	_hover_show(list[k].get_meta("play"), anchor.get_global_rect(), true)
	# 札を出しているあいだは、数字の説明の小窓を出さない（札にかぶるので。札に全部書いてある）
	if anchor.tooltip_text != "":
		anchor.set_meta("tip_kept", anchor.tooltip_text)
		anchor.tooltip_text = ""
	hover_anchor = anchor


var hover_anchor: Control = null


func hover_clear() -> void:
	_hover_off()
	if hover_anchor != null and is_instance_valid(hover_anchor) and hover_anchor.has_meta("tip_kept"):
		hover_anchor.tooltip_text = String(hover_anchor.get_meta("tip_kept"))
		hover_anchor.remove_meta("tip_kept")
	hover_anchor = null


# beside: 数字の横に出す（数字の下には説明の小窓が出るので、かぶらないように）
func _hover_show(play: Dictionary, rect: Rect2, beside: bool = false) -> void:
	var enemy: Object = play.get("enemy")
	var shown:= _face_card(play, int(enemy.tier) if enemy != null and "tier" in enemy else 1)
	shown.name = "GhostHover"
	shown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shown.z_index = 60
	var ratio:= 1.0 / BIG_RATIO
	shown.scale = Vector2(ratio, ratio)
	add_child(shown)
	var view:= get_viewport_rect().size
	var full:= shown.size * ratio
	var pos:= Vector2(rect.position.x + rect.size.x / 2.0 - full.x / 2.0, rect.end.y + 8)
	if beside:
		pos = Vector2(rect.position.x - full.x - 10, maxf(rect.position.y, 80.0))
		if pos.x < 8:
			pos.x = rect.end.x + 10
	elif pos.y + full.y > view.y - 8:
		pos.y = rect.position.y - full.y - 8
	pos.x = clampf(pos.x, 8, view.x - full.x - 8)
	pos.y = clampf(pos.y, 8, view.y - full.y - 8)
	shown.global_position = pos


func _hover_off() -> void:
	var old:= get_node_or_null("GhostHover")
	if old != null:
		remove_child(old)
		old.queue_free()


static func _order_mark(order: int) -> String:
	return ["①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧", "⑨"][clampi(order - 1, 0, 8)]


func _card_of(play: Dictionary) -> CardData:
	if play.get("data") is CardData:
		return play["data"]
	var card_path:= String(play.get("card", ""))
	if card_path != "" and ResourceLoader.exists(card_path):
		return load(card_path) as CardData
	return null


func _name_of(play: Dictionary, card: CardData) -> String:
	if play.get("gear", false):
		return String(play.get("label", ""))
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
# ------------------------------------------------------------ 誰が使うかを伏せる（賭け試合・友人戦）

# 名札を置いた順（札の列の順）
var row_order: Array = []
const ROW_TOP:= 92.0
const ROW_STEP:= 25.0


func _hidden() -> bool:
	return battle != null and battle.has_method("ghost_owner_hidden") and battle.ghost_owner_hidden()


# 札の列：相手の団の上に、使う順に左から並べる（その者の頭の上には置かない）
func _row_spot(tag: Control) -> Vector2:
	var view:= get_viewport_rect().size
	var left:= view.x
	for enemy in tags.keys() + ([] if battle == null else Array(battle.enemies)):
		var enemy_view: Control = battle._view_of(enemy) if battle != null and battle.has_method("_view_of") and is_instance_valid(enemy) else null
		if enemy_view != null and enemy_view.is_visible_in_tree():
			left = minf(left, enemy_view.get_global_rect().position.x)
	if left >= view.x:
		left = view.x * 0.5
	var right:= view.x - 8.0
	var x:= left + 4.0
	var y:= ROW_TOP
	for old in row_order:
		if not is_instance_valid(old):
			continue
		var gp: Vector2 = old.position + get_global_rect().position
		var end_x: float = gp.x + old.size.x + 6.0
		if absf(gp.y - y) < 1.0:
			x = maxf(x, end_x)
		elif gp.y > y:
			y = gp.y
			x = end_x
	if x + tag.size.x > right:
		x = left + 4.0
		y += ROW_STEP
	return Vector2(x, y) - get_global_rect().position


func _tag_spot(enemy: Object, tag: Control) -> Vector2:
	var enemy_view: Control = battle._view_of(enemy) if battle.has_method("_view_of") else null
	if enemy_view == null:
		return Vector2(600, 90)
	var name_line:= _name_line(enemy)
	if name_line != null:
		var name_rect:= name_line.get_global_rect()
		var spot:= Vector2(name_rect.get_center().x - tag.size.x / 2.0, name_rect.position.y - tag.size.y - 2.0)
		spot.x = clampf(spot.x, 4.0, get_viewport_rect().size.x - tag.size.x - 4.0)
		return spot - get_global_rect().position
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


# 見本の並び（賭け試合・友人戦）の名前の段。あれば名札はその上に置く
func _name_line(enemy: Object) -> Control:
	var enemy_view: Control = battle._view_of(enemy) if battle.has_method("_view_of") else null
	if enemy_view == null or not ("stacked" in enemy_view) or not enemy_view.stacked:
		return null
	return enemy_view.find_child("StackName", true, false) as Control


# 予告が消えた（怯み・倒れたなど）札は、名札に線を引いて暗くする
func sync() -> void:
	for enemy in tags.keys():
		var gone: bool = enemy.is_dead() or enemy.flinched or ("asleep" in enemy and enemy.asleep) or ("pinned" in enemy and enemy.pinned)
		for tag in tags[enemy]:
			# 消えた名札（配り直しの途中など）は飛ばす
			if is_instance_valid(tag):
				_strike(tag, gone)


func _strike(tag: Control, gone: bool) -> void:
		if not is_instance_valid(tag) or not tag.has_meta("text"):
			return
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


# 名札の高さぶん、その者の予告の数字を上へずらす（名札と数字が重ならないように）
func _make_room(enemy: Object) -> void:
	var view: Control = battle._view_of(enemy) if battle.has_method("_view_of") else null
	if view == null or not view.has_method("set_tag_space"):
		return
	var height:= 0.0
	for tag in tags.get(enemy, []):
		if is_instance_valid(tag):
			height += tag.size.y + 2.0
	view.set_tag_space(height)


func _clear_tags() -> void:
	_hover_off()
	for enemy in tags.keys():
		var view: Control = battle._view_of(enemy) if battle.has_method("_view_of") and is_instance_valid(enemy) else null
		if view != null and view.has_method("set_tag_space"):
			view.set_tag_space(0.0)
	for list in tags.values():
		for tag in list:
			if is_instance_valid(tag):
				tag.queue_free()
	tags = {}
	row_order = []


# ------------------------------------------------------------ ③ 予告が働く

# 名札が表向きの札に戻って大きくなり、使う傭兵が少し前に踏み出す
func reveal(enemy: Object) -> void:
	var list: Array = tags.get(enemy, [])
	if list.is_empty():
		return
	var popped: Variant = list.pop_front()
	if not is_instance_valid(popped):
		return
	var tag: Control = popped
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
	shown_now[enemy] = shown


# 働いたあと：札は捨て札へ飛ぶ
func discard(enemy: Object) -> void:
	if not shown_now.has(enemy) or not is_instance_valid(shown_now[enemy]):
		return
	var shown: Control = shown_now[enemy]
	shown_now.erase(enemy)
	if not shown.has_meta("done"):
		shown.queue_free()
		return
	var fly:= create_tween().set_parallel()
	fly.tween_property(shown, "position", discard_pile.position + (SMALL - shown.size) / 2.0, _time(SHOW_TIME) * 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fly.tween_property(shown, "scale", SMALL / shown.size, _time(SHOW_TIME) * 0.6)
	fly.chain().tween_callback(func():
		shown.queue_free()
		discard_count += 1
		_update_counts())


static var game_theme: Theme = null


func _face_card(play: Dictionary, tier: int) -> Control:
	var card:= _card_of(play)
	if card != null:
		# 札の攻撃の数字は、予告の数字と同じ（筋力・仕込みなどを入れた数字）
		var shown: int = battle.ghost_card_number(play) if battle != null and battle.has_method("ghost_card_number") else -1
		var small:= CardView.make_small(card, tier, BIG_RATIO, shown)
		# どこに置かれても（予告の詳しい画面など）、手札の札と同じゲームの字で
		if game_theme == null:
			game_theme = UI.make_theme()
		small.theme = game_theme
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


# ③ の終わり：使わなかった手札も捨て札へ
func end_turn(deck: GhostDeck = null) -> void:
	_clear_tags()
	for card in held:
		if not is_instance_valid(card):
			continue
		var fly:= create_tween().set_parallel()
		fly.tween_property(card, "position", discard_pile.position, _time(DRAW_TIME) * 3.0)
		fly.tween_property(card, "scale", Vector2.ONE, _time(DRAW_TIME) * 3.0)
		fly.chain().tween_callback(card.queue_free)
	held = []
	if deck != null:
		deck_ref = deck
	_update_counts()


# 山札・捨て札・手札の枚数
func _update_counts() -> void:
	if deck_ref != null:
		discard_count = deck_ref.piles.discard_pile.size()
	var deck_label: Label = deck_pile.get_child(0) if deck_pile.get_child_count() > 0 else null
	if deck_label != null and deck_ref != null:
		deck_label.text = "%s %d" % [L.t("ui2.ghost.deck"), deck_ref.piles.draw_pile.size()]
	discard_pile.modulate.a = 1.0 if discard_count > 0 else 0.55
	var label: Label = discard_pile.get_node_or_null("DiscardLabel")
	if label != null:
		label.text = "%s %d" % [L.t("ui2.ghost.discard"), discard_count]
	var hand_label: Label = hand_pile.get_node_or_null("HandLabel") if hand_pile != null else null
	if hand_label != null:
		hand_label.text = "%s %d" % [L.t("ui2.ghost.hand"), held.size()]
	if hand_pile != null:
		hand_pile.visible = deck_ref != null


# 相手の手札を押したとき。ふつうは枚数だけ。管理者モードでは、手札・山札・捨て札の中身と、AIが試した並びの上位3つ
func _show_hand() -> void:
	var old:= get_node_or_null("GhostHandList")
	if old != null:
		old.queue_free()
		return
	if deck_ref == null:
		return
	var lines: PackedStringArray = []
	if not Admin.on:
		lines.append(L.t("ui2.ghost.hand_hidden", { "n": held.size() }))
	else:
		lines.append(L.t("ui2.ghost.admin_head", { "energy": deck_ref.planned_energy, "deck": deck_ref.piles.draw_pile.size(), "discard": deck_ref.piles.discard_pile.size(), "exhaust": deck_ref.piles.exhaust_pile.size(), "reshuffles": deck_ref.piles.reshuffles, "fatigue": deck_ref.fatigue_count(),
			"turn": deck_ref.turns, "drawn": deck_ref.drawn_log.back() if not deck_ref.drawn_log.is_empty() else 0, "base": battle.base_hand_size() if battle.has_method("base_hand_size") else 5 }))
		for line in deck_ref.hand_lines():
			lines.append("%s %s（%s）" % ["▶" if line["used"] else "・", line["name"], line["owner"]])
		lines.append(L.t("ui2.ghost.admin_top"))
		for i in deck_ref.top.size():
			var one: Dictionary = deck_ref.top[i]
			lines.append("%d. %s　%s" % [i + 1, "＋".join(PackedStringArray(one["names"])) if not one["names"].is_empty() else L.t("ui2.ghost.idle"), str(one["score"])])
		if not deck_ref.lasting_pile.is_empty():
			lines.append(L.t("ui2.ghost.admin_lasting", { "list": "、".join(PackedStringArray(deck_ref.pile_names(deck_ref.lasting_pile))) }))
		lines.append(L.t("ui2.ghost.admin_discard", { "list": "、".join(PackedStringArray(deck_ref.pile_names(deck_ref.piles.discard_pile))) }))
		var draw_names: Array = deck_ref.pile_names(deck_ref.piles.draw_pile)
		draw_names.sort()
		lines.append(L.t("ui2.ghost.admin_draw", { "list": "、".join(PackedStringArray(draw_names)) }))
	var panel:= PanelContainer.new()
	panel.name = "GhostHandList"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.08, 0.12, 0.95)
	style.border_color = BACK_RIM
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	var label:= Label.new()
	label.text = "\n".join(lines)
	label.add_theme_font_size_override("font_size", 14)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 380
	panel.add_child(label)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			panel.queue_free())
	add_child(panel)
	panel.size = panel.get_combined_minimum_size()
	var view:= get_viewport_rect().size
	panel.position = Vector2(view.x - panel.size.x - 60, 150)



# 名札・敵の上側を押したとき：その敵が使う札をまとめて詳細に出す
func _open_intents(enemy: Object) -> void:
	if enemy == null or battle == null or not battle.has_method("_view_of"):
		return
	var view: Control = battle._view_of(enemy)
	if view != null and "upper_detail" in view and view.upper_detail != null:
		DetailPopup.open(view.upper_detail)


# 詳細の左に並べる、その敵の札（予告の順）
func faces_of(enemy: Object, total: float = 270.0, most: float = 132.0) -> Control:
	var list: Array = tags.get(enemy, [])
	if list.is_empty():
		return null
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12 if most > 132.0 else 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gap: float = 12.0 if most > 132.0 else 6.0
	var each: float = minf(most, (total - gap * (list.size() - 1)) / list.size())
	for tag in list:
		if not is_instance_valid(tag):
			continue
		var face:= _face_card(tag.get_meta("play"), int(enemy.tier) if "tier" in enemy else 1)
		var ratio: float = each / maxf(face.size.x, 1.0)
		var holder:= Control.new()
		holder.custom_minimum_size = face.size * ratio
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.scale = Vector2(ratio, ratio)
		holder.add_child(face)
		# 大きく出すとき（予告の詳しい画面）は、札の下に仕込みの名前と効果を書く
		var card:= _card_of(tag.get_meta("play"))
		var fits: Array = [] if card == null or most <= 132.0 else [card.fitting, card.fitting2].filter(func(id): return String(id) != "" and Fittings.FITTINGS.has(String(id)))
		if fits.is_empty():
			row.add_child(holder)
			continue
		var column:= VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_theme_constant_override("separation", 4)
		column.add_child(holder)
		for id in fits:
			var head:= Label.new()
			head.text = L.t("popup.fitting_head", { "name": Fittings.fitting_name(String(id)) })
			head.add_theme_font_size_override("font_size", 15)
			head.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
			head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			head.custom_minimum_size.x = holder.custom_minimum_size.x
			column.add_child(head)
			var body:= Label.new()
			body.text = Fittings.text_on(card, String(id))
			body.add_theme_font_size_override("font_size", 13)
			body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			body.custom_minimum_size.x = holder.custom_minimum_size.x
			column.add_child(body)
		row.add_child(column)
	return row


func lines_of(enemy: Object) -> Array:
	var lines: Array = []
	var order:= 0
	for tag in tags.get(enemy, []):
		order += 1
		if not is_instance_valid(tag):
			continue
		var play: Dictionary = tag.get_meta("play")
		var card:= _card_of(play)
		var name_text:= _name_of(play, card)
		var about:= ""
		if card != null:
			about = card.get_description(card.scaled(card.damage, int(enemy.tier) if "tier" in enemy else 1), func(base: int) -> int: return card.scaled(base, int(enemy.tier) if "tier" in enemy else 1), int(enemy.tier) if "tier" in enemy else 1)
		lines.append("%s %s%s" % [_order_mark(int(tag.name.trim_prefix("GhostTag")) if tag.name.begins_with("GhostTag") else order), name_text, ("\n　" + about.replace("\n", "\n　")) if about != "" else ""])
	return lines
