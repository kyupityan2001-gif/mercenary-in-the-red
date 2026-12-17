class_name TownRooms
extends RefCounted
# 町の 治療・修練場（新しい画面）。箱を使わず、背景の上に胸像・文字・細い金の線で見せる。
# 左下に、その場所の人の胸像と名前（うすく）とセリフ。

const GOLD:= Color(1.0, 0.82, 0.36)
const GOLD_LINE:= Color(0.86, 0.68, 0.3, 0.85)
const INK:= Color(0.95, 0.91, 0.82)
const DIM:= Color(0.7, 0.66, 0.58)
const RED:= Color(0.85, 0.2, 0.18)
const GREEN:= Color(0.45, 0.85, 0.5)
const DOCTOR:= "res://images/town/keeper_heal.png"
const TEACHER:= "res://images/town/keeper_dojo.png"
const SMITH:= "res://images/town/keeper_smith.png"


static func _canvas(camp: Control, canvas_name: String) -> Control:
	var view: Vector2 = camp.get_viewport_rect().size
	var canvas:= Control.new()
	canvas.name = canvas_name
	canvas.custom_minimum_size = Vector2(view.x - 32.0, maxf(view.y - 150.0, 440.0))
	canvas.mouse_filter = Control.MOUSE_FILTER_PASS
	camp.store_box.add_child(canvas)
	return canvas


# 左下：人の胸像、うすく名前、セリフ（2行まで）
static func _speaker(canvas: Control, picture: String, who: String, lines: String) -> void:
	var h: float = canvas.custom_minimum_size.y
	var bust:= TextureRect.new()
	bust.texture = load(picture)
	bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bust.position = Vector2(10, h - 112)
	bust.size = Vector2(96, 112)
	canvas.add_child(bust)
	var name_label:= OptionsScreen._text(who, 15, DIM)
	name_label.position = Vector2(118, h - 104)
	canvas.add_child(name_label)
	var said:= OptionsScreen._text(L.t("camp.quote", { "text": lines }), 19, INK)
	said.position = Vector2(118, h - 80)
	said.size = Vector2(canvas.custom_minimum_size.x * 0.55, 70)
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	canvas.add_child(said)


# 金の線2本ではさんだ大きな押す所（右下・「戻る」の上）
static func _verb(canvas: Control, text: String, on_press: Callable, enabled: bool, at: Vector2, width: float = 280.0) -> Button:
	var box:= Control.new()
	box.position = at
	box.size = Vector2(width, 62)
	box.draw.connect(func():
		box.draw_line(Vector2(0, 2), Vector2(width, 2), GOLD_LINE, 1.5)
		box.draw_line(Vector2(0, 60), Vector2(width, 60), GOLD_LINE, 1.5))
	canvas.add_child(box)
	var button:= OptionsScreen._link(text, 26, INK if enabled else DIM, null)
	UI.use_title_font(button)
	button.custom_minimum_size = Vector2(width, 56)
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.position = Vector2(0, 3)
	button.disabled = not enabled
	button.pressed.connect(on_press)
	box.add_child(button)
	return button


# ---------------------------------------------------------------- 治療

static func fill_heal(camp: Control) -> void:
	var canvas:= _canvas(camp, "HealCanvas")
	var w: float = canvas.custom_minimum_size.x
	var h: float = canvas.custom_minimum_size.y
	var party: Array = load("res://scripts/battle.gd").party
	var vowed: bool = Vows.active("no_heal")
	var count: int = maxi(party.size(), 1)
	var step: float = w / maxf(count, 4)
	var left: float = (w - step * count) / 2.0
	var body_h: float = clampf(h - 300.0, 120.0, 220.0)
	for i in party.size():
		var merc: Merc = party[i]
		var cx: float = left + step * (i + 0.5)
		var name_label:= OptionsScreen._text(merc.called(), 22, INK)
		UI.use_title_font(name_label)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.clip_text = true
		name_label.position = Vector2(cx - step / 2, 10)
		name_label.size = Vector2(step, 30)
		canvas.add_child(name_label)
		var art:= TextureRect.new()
		art.texture = merc.image
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.position = Vector2(cx - step / 2, 46)
		art.size = Vector2(step, body_h)
		canvas.add_child(art)
		# HPの帯：減った分を緑の枠で
		var bar_w: float = minf(step - 30, 140)
		var bar:= Control.new()
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.position = Vector2(cx - bar_w / 2, 54 + body_h)
		bar.size = Vector2(bar_w, 10)
		var ratio: float = clampf(float(merc.hp) / maxf(merc.max_hp, 1), 0, 1)
		bar.draw.connect(func():
			bar.draw_rect(Rect2(0, 0, bar_w * ratio, 8), RED)
			if ratio < 1.0:
				bar.draw_rect(Rect2(bar_w * ratio, 0, bar_w * (1.0 - ratio), 8), GREEN, false, 1.5))
		canvas.add_child(bar)
		bar.tooltip_text = "HP %d / %d" % [merc.hp, merc.max_hp]
		var price: int = Run.heal_price(merc)
		if price <= 0 or merc.undead:
			continue
		var who: Merc = merc
		var heal:= OptionsScreen._link(L.t("camp.heal.verb"), 22, INK if Run.can_afford(price) and not vowed else DIM, null)
		heal.name = "Heal_%d" % i
		UI.use_title_font(heal)
		OptionsScreen._box(heal)
		heal.disabled = vowed or not Run.can_afford(price)
		heal.tooltip_text = L.t("camp.heal.oath") if vowed else ("" if Run.can_afford(price) else L.t("camp.heal.poor"))
		heal.pressed.connect(func():
			Run.heal_in_town([who])
			Sfx.play("heal")
			camp._refresh_store())
		canvas.add_child(heal)
		heal.reset_size()
		heal.position = Vector2(cx - heal.size.x / 2, 74 + body_h)
		var money:= Icons.number("gold", L.t("camp.purse"), str(price), "", 18, 17, GOLD)
		money.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas.add_child(money)
		money.reset_size()
		money.position = Vector2(cx - money.size.x / 2, 118 + body_h)
	# 借りの印（ある時だけ、小さく）
	var bonded: Array = party.filter(func(merc): return merc.bonds > 0)
	var bond_y: float = 150.0 + body_h
	for merc: Merc in bonded:
		var who: Merc = merc
		var pay:= OptionsScreen._link(L.t("camp.bond.pay", { "called": merc.called(), "count": merc.bonds, "n": Run.BOND_PRICE }), 15, INK, null)
		OptionsScreen._box(pay, 10)
		pay.disabled = not Run.can_afford(Run.BOND_PRICE)
		pay.pressed.connect(func():
			if who.bonds > 0 and Run.can_afford(Run.BOND_PRICE):
				Run.spend("loan", Run.BOND_PRICE)
				who.bonds -= 1
				who.refresh_cards()
				Sfx.play("buy")
				camp._refresh_store())
		pay.position = Vector2(20, bond_y)
		canvas.add_child(pay)
		bond_y += 36
	var lines: String = L.t("camp.heal.doctor_line", { "unit": Run.heal_unit() })
	if Run.gold < 0:
		lines = L.t("camp.heal.doctor_debt")
	if vowed:
		lines = L.t("camp.heal.oath")
	_speaker(canvas, DOCTOR, L.t("camp.heal.doctor"), lines)
	var all_price: int = Run.heal_all_price(party)
	if all_price > 0:
		var all:= _verb(canvas, L.t("camp.heal.all_n", { "n": all_price }), func():
			Run.heal_in_town(party)
			Sfx.play("heal")
			camp._refresh_store(), Run.can_afford(all_price) and not vowed, Vector2(w - 300, h - 140))
		all.name = "HealAll"


# ---------------------------------------------------------------- 修練場

static func fill_dojo(camp: Control) -> void:
	var canvas:= _canvas(camp, "DojoCanvas")
	var w: float = canvas.custom_minimum_size.x
	var h: float = canvas.custom_minimum_size.y
	var state: Dictionary = Lessons.here()
	var left: int = Lessons.uses_left(state)
	var remain:= OptionsScreen._text(L.t("camp.dojo.left", { "n": left }), 22, GOLD if left > 0 else DIM)
	UI.use_title_font(remain)
	remain.tooltip_text = L.t("camp.dojo.head", { "left": left, "max": Lessons.MAX_PER_MERC, "rare": Lessons.RARE_TIER })
	remain.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas.add_child(remain)
	remain.reset_size()
	remain.position = Vector2(w - remain.size.x - 10, 4)
	# 道替え（数が残っているときだけ、小さく）
	var change_left: int = Lessons.changes_left(state)
	if change_left > 0:
		var change:= OptionsScreen._link(L.t("camp.change.button"), 15, INK, null)
		OptionsScreen._box(change, 10)
		change.tooltip_text = L.t("camp.change.button_tip", { "path": Lessons.CHANGE_PATH_PRICE, "n": Lessons.CHANGE_PER_TOWN })
		change.pressed.connect(func(): camp.open_job_change(null))
		canvas.add_child(change)
		change.position = Vector2(4, 4)
	var cards: Array = state.get("cards", [])
	var count: int = maxi(cards.size(), 1)
	var ratio:= 1.2
	var card_w: float = CardView.SIZE.x * ratio
	var gap: float = minf(70.0, (w - card_w * count) / maxf(count + 1, 1))
	var total: float = card_w * count + gap * (count - 1)
	var x0: float = (w - total) / 2.0
	for i in cards.size():
		var id: String = cards[i]
		if id == "":
			continue
		var data: CardData = Lessons.card(id)
		var x: float = x0 + i * (card_w + gap)
		var face:= CardView.make_small(data, 1, ratio)
		face.position = Vector2(x, 50)
		face.tooltip_text = "%s　%s\n%s" % [Grades.grade_name(Lessons.grade_of(id)), data.shown_name(), data.describe_for_tier(1)]
		face.mouse_filter = Control.MOUSE_FILTER_PASS
		canvas.add_child(face)
		var learn:= OptionsScreen._link(L.t("camp.dojo.learn"), 24, INK if left > 0 else DIM, null)
		learn.name = "Dojo_%d" % i
		OptionsScreen._box(learn)
		learn.custom_minimum_size = Vector2(150, 50)
		learn.alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.use_title_font(learn)
		learn.disabled = left <= 0
		var index: int = i
		learn.pressed.connect(func(): camp.open_dojo(index))
		canvas.add_child(learn)
		learn.reset_size()
		learn.position = Vector2(x + card_w / 2 - learn.size.x / 2, 60 + CardView.SIZE.y * ratio)
	_speaker(canvas, TEACHER, L.t("camp.dojo.teacher"), L.t("camp.dojo.teacher_line"))


# ---------------------------------------------------------------- 鍛冶屋
# 左：荷物の装備を等級の段で（3つ以上ある段は金の枠）。まん中：金床と材料の丸3つ。右：「鍛え直す」「合わせる」

static func fill_smith(camp: Control) -> void:
	var canvas:= _canvas(camp, "SmithCanvas")
	var w: float = canvas.custom_minimum_size.x
	var h: float = canvas.custom_minimum_size.y
	var keys: Array = SmithyView.picked_keys(camp)
	var picked: Array = Smithy.entries(keys)
	var all: Array = Smithy.materials()
	if all.is_empty():
		var none:= OptionsScreen._text(L.t("smithy.none"), 17, DIM)
		none.position = Vector2(10, 10)
		canvas.add_child(none)
	var y:= 0.0
	var tile:= 72.0
	for grade in SmithyView.GRADE_ROWS:
		var group: Array = all.filter(func(one): return one["grade"] == grade)
		if group.is_empty():
			continue
		var ready: bool = group.size() >= Smithy.NEED
		var head:= HBoxContainer.new()
		head.add_theme_constant_override("separation", 20)
		head.position = Vector2(4, y)
		canvas.add_child(head)
		var grade_label:= OptionsScreen._text(Grades.grade_name(grade), 20, Grades.color(grade))
		UI.use_title_font(grade_label)
		head.add_child(grade_label)
		head.add_child(OptionsScreen._text(L.t("camp.smith.ready") if ready else "%d / %d" % [group.size(), Smithy.NEED], 17, GOLD if ready else DIM))
		y += 32
		var x:= 4.0
		for one in group:
			if x + tile > w * 0.5:
				x = 4.0
				y += tile + 10
			var chosen: bool = one["key"] in keys
			var cell:= _smith_tile(camp, one, tile, ready, chosen)
			cell.position = Vector2(x, y)
			canvas.add_child(cell)
			x += tile + 12
		y += tile + 18
	# まん中：金床と丸3つ
	var mid: float = w * 0.62
	var anvil:= TextureRect.new()
	anvil.texture = load("res://images/icons/master_anvil.png")
	anvil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	anvil.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	anvil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anvil.position = Vector2(mid - 90, 40)
	anvil.size = Vector2(180, 150)
	canvas.add_child(anvil)
	for k in Smithy.NEED:
		var c:= Vector2(mid - 110 + k * 110, 250)
		var ring:= Control.new()
		ring.position = c - Vector2(42, 42)
		ring.size = Vector2(84, 84)
		var filled: bool = k < picked.size()
		ring.draw.connect(func():
			ring.draw_circle(Vector2(42, 42), 40, Color(0.08, 0.06, 0.05, 0.85))
			ring.draw_arc(Vector2(42, 42), 40, 0, TAU, 40, GOLD if filled else Color(INK.r, INK.g, INK.b, 0.35), 2.5, true))
		canvas.add_child(ring)
		if filled:
			var one: Dictionary = picked[k]
			var icon:= TextureRect.new()
			icon.texture = Equipment.icon(one["id"])
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.position = Vector2(14, 14)
			icon.size = Vector2(56, 56)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ring.add_child(icon)
			ring.mouse_filter = Control.MOUSE_FILTER_STOP
			ring.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			ring.tooltip_text = Equipment.item_name(one["id"])
			var key: String = one["key"]
			ring.gui_input.connect(func(event: InputEvent):
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					SmithyView.toggle(camp, key))
	# 鍛冶屋の主人（金床の下）
	var smith_bust:= TextureRect.new()
	smith_bust.texture = load(SMITH)
	smith_bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	smith_bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	smith_bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	smith_bust.position = Vector2(mid - 230, h - 120)
	smith_bust.size = Vector2(100, 118)
	canvas.add_child(smith_bust)
	var smith_who:= OptionsScreen._text(L.t("camp.smith.keeper"), 15, DIM)
	smith_who.position = Vector2(mid - 120, h - 108)
	canvas.add_child(smith_who)
	var smith_said:= OptionsScreen._text(L.t("camp.quote", { "text": L.t("camp.smith.keeper_line") }), 17, INK)
	smith_said.position = Vector2(mid - 120, h - 84)
	smith_said.size = Vector2(minf(w * 0.4, 520), 60)
	smith_said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	canvas.add_child(smith_said)
	var count:= OptionsScreen._text("%d / %d" % [picked.size(), Smithy.NEED], 22, GOLD if picked.size() >= Smithy.NEED else INK)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count.position = Vector2(mid - 60, 300)
	count.size = Vector2(120, 30)
	canvas.add_child(count)
	# 右：2つの仕方
	var family: String = SmithyView.chosen_family(camp, picked)
	var bx: float = w - 300.0
	var by:= 60.0
	for mode in Smithy.MODES:
		var reason: String = Smithy.block_reason(mode, keys, load("res://scripts/battle.gd").party, family if mode == Smithy.REFORGE else "")
		var ok: bool = reason == ""
		var button:= _verb(canvas, L.t("smithy.%s.button" % mode), SmithyView.ask.bind(camp, mode), ok, Vector2(bx, by))
		button.name = "Smith_" + mode
		if ok:
			button.add_theme_color_override("font_color", GOLD)
			var lit: Control = button.get_parent()
			lit.draw.connect(func(): lit.draw_rect(Rect2(0, 4, 280, 54), Color(1, 0.78, 0.3, 0.16)))
		button.tooltip_text = (Smithy.plan_line(mode, keys, load("res://scripts/battle.gd").party, family) + "\n" if picked.size() >= Smithy.NEED else "") + L.t("smithy.%s.sub" % mode) + ("\n" + reason if reason != "" and picked.size() >= Smithy.NEED else "")
		var sub:= OptionsScreen._text(L.t("camp.smith.%s_line" % mode), 15, DIM)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.position = Vector2(bx, by + 66)
		sub.size = Vector2(280, 22)
		canvas.add_child(sub)
		by += 130
	# 武器と防具がまざった時だけ：鍛え直す種類を選ぶ
	var counts: Dictionary = Smithy.family_counts(picked)
	if picked.size() >= Smithy.NEED and counts.size() > 1:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.position = Vector2(bx, by)
		canvas.add_child(row)
		for one_family in counts:
			var pick:= OptionsScreen._link(L.t("smithy.family_button", { "family": Smithy.family_name(one_family), "n": counts[one_family] }), 14, GOLD if one_family == family else INK, null)
			OptionsScreen._box(pick, 8)
			pick.pressed.connect(SmithyView.pick_family.bind(camp, one_family))
			row.add_child(pick)


static func _smith_tile(camp: Control, one: Dictionary, size: float, ready: bool, chosen: bool) -> Control:
	var cell:= Control.new()
	cell.size = Vector2(size, size)
	cell.mouse_filter = Control.MOUSE_FILTER_STOP
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	cell.tooltip_text = Equipment.item_name(one["id"]) + "\n" + Equipment.describe(one["id"]) + ("\n" + L.t("camp.shop.worn_by", { "name": String(one.get("merc_name", "")) }) if one.get("where", "") != "stash" and String(one.get("merc_name", "")) != "" else "")
	cell.draw.connect(func():
		var box:= StyleBoxFlat.new()
		box.bg_color = Color(0.1, 0.09, 0.1, 0.9)
		box.border_color = GOLD if ready else Color(0.5, 0.5, 0.55)
		box.set_border_width_all(2)
		box.set_corner_radius_all(6)
		if ready:
			box.shadow_color = Color(1, 0.8, 0.3, 0.35)
			box.shadow_size = 6
		cell.draw_style_box(box, Rect2(Vector2.ZERO, cell.size)))
	var icon:= TextureRect.new()
	icon.texture = Equipment.icon(one["id"])
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(8, 8)
	icon.size = Vector2(size - 16, size - 16)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if chosen:
		icon.modulate = Color(0.4, 0.4, 0.4)
	cell.add_child(icon)
	var key: String = one["key"]
	cell.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			SmithyView.toggle(camp, key))
	return cell
