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
# 選べる札：木の札に、はっきりした枠を付ける（選んでいる物は金の太い枠）
static func _chip(button: Button, margin_x: int = 14, on: bool = false) -> Button:
	OptionsScreen._box(button, margin_x)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var style = button.get_theme_stylebox(state)
		if style is StyleBoxFlat:
			var framed: StyleBoxFlat = (style as StyleBoxFlat).duplicate()
			framed.border_color = GOLD if on else (Color(0.85, 0.68, 0.38, 0.9) if state != "disabled" else Color(0.5, 0.42, 0.3, 0.6))
			framed.set_border_width_all(3 if on else 2)
			framed.set_corner_radius_all(4)
			button.add_theme_stylebox_override(state, framed)
	return button


static func _verb(canvas: Control, text: String, on_press: Callable, enabled: bool, at: Vector2, width: float = 280.0) -> Button:
	var box:= Control.new()
	box.position = at
	box.size = Vector2(width, 62)
	# 押せる行は、上下の線だけでなく四方を枠で囲む
	box.draw.connect(func():
		var frame:= StyleBoxFlat.new()
		frame.bg_color = Color(0.12, 0.09, 0.06, 0.75)
		frame.border_color = GOLD_LINE if enabled else Color(GOLD_LINE, 0.4)
		frame.set_border_width_all(2)
		frame.set_corner_radius_all(6)
		box.draw_style_box(frame, Rect2(Vector2(0, 1), Vector2(width, 60))))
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
	var body_h: float = clampf(h - 320.0, 110.0, 210.0)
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
		# 今のHP／最大HPを数字でも出す
		var hp_label:= OptionsScreen._text(L.t("camp.heal.hp_now", { "hp": merc.hp, "max": merc.max_hp }), 17, INK if merc.hp >= merc.max_hp else Color(1, 0.7, 0.6))
		hp_label.name = "HealHp_%d" % i
		hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hp_label.position = Vector2(cx - step / 2, 64 + body_h)
		hp_label.size = Vector2(step, 24)
		canvas.add_child(hp_label)
		var price: int = Run.heal_price(merc)
		if price <= 0 or merc.undead:
			continue
		var who: Merc = merc
		var heal:= OptionsScreen._link(L.t("camp.heal.verb"), 22, INK if Run.can_afford(price) and not vowed else DIM, null)
		heal.name = "Heal_%d" % i
		UI.use_title_font(heal)
		_chip(heal)
		heal.disabled = vowed or not Run.can_afford(price)
		heal.tooltip_text = L.t("camp.heal.oath") if vowed else ("" if Run.can_afford(price) else L.t("camp.heal.poor"))
		heal.pressed.connect(func():
			Run.heal_in_town([who])
			Sfx.play("heal")
			camp._refresh_store())
		canvas.add_child(heal)
		heal.reset_size()
		heal.position = Vector2(cx - heal.size.x / 2, 94 + body_h)
		var money:= Icons.number("gold", L.t("camp.purse"), str(price), "", 18, 17, GOLD)
		money.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas.add_child(money)
		money.reset_size()
		money.position = Vector2(cx - money.size.x / 2, 138 + body_h)
	# 借りの印（ある時だけ、小さく）
	var bonded: Array = party.filter(func(merc): return merc.bonds > 0)
	var bond_y: float = 170.0 + body_h
	for merc: Merc in bonded:
		var who: Merc = merc
		var pay:= OptionsScreen._link(L.t("camp.bond.pay", { "called": merc.called(), "count": merc.bonds, "n": Run.BOND_PRICE }), 15, INK, null)
		_chip(pay, 10)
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
		_chip(change, 10)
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
		_chip(learn)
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
# 左：溶かす（いらない装備を選んで地金にする）。右：打つ（格と打ち方を選ぶと候補が3つ。1つ選ぶ）。
# 選んでいる物は camp のメタに持つ（smith_melt・smith_grade・smith_way・smith_family）

static func fill_smith(camp: Control) -> void:
	var canvas:= _canvas(camp, "SmithCanvas")
	var w: float = canvas.custom_minimum_size.x
	var h: float = canvas.custom_minimum_size.y
	var party: Array = load("res://scripts/battle.gd").party
	var half: float = w * 0.5
	# ── 左：溶かす
	var melt_head:= OptionsScreen._text(L.t("smithy2.melt_head"), 24, GOLD)
	UI.use_title_font(melt_head)
	melt_head.position = Vector2(4, 0)
	canvas.add_child(melt_head)
	var melt_sub:= OptionsScreen._text(L.t("smithy2.melt_sub"), 16, INK)
	melt_sub.position = Vector2(4, 34)
	canvas.add_child(melt_sub)
	var all: Array = Smithy.melt_list(party)
	var chosen_key: String = String(camp.get_meta("smith_melt", ""))
	if not all.any(func(one): return one["key"] == chosen_key):
		chosen_key = ""
	if all.is_empty():
		var none:= OptionsScreen._text(L.t("smithy2.melt_none"), 16, DIM)
		none.position = Vector2(4, 70)
		canvas.add_child(none)
	var scroll:= ScrollContainer.new()
	scroll.position = Vector2(0, 62)
	scroll.size = Vector2(half - 20, h - 62 - 190)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	canvas.add_child(scroll)
	var flow:= HFlowContainer.new()
	flow.custom_minimum_size.x = half - 34
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	scroll.add_child(flow)
	for grade in [Grades.MASTER, Grades.RARE, Grades.FINE, Grades.GOOD, Grades.COMMON]:
		for one in all.filter(func(x): return x["grade"] == grade):
			flow.add_child(_melt_tile(camp, one, 64.0, one["key"] == chosen_key))
	# 選んだ物と「溶かす」
	var pick_y: float = h - 182
	if chosen_key != "":
		var one: Dictionary = all.filter(func(x): return x["key"] == chosen_key)[0]
		var line:= OptionsScreen._text(L.t("smithy2.melt_pick", { "name": String(one["label"]), "n": Smithy.bullion_of(one["id"]) }), 16, INK)
		line.position = Vector2(4, pick_y)
		line.size = Vector2(half - 20, 24)
		line.clip_text = true
		canvas.add_child(line)
		if one["where"] == "merc":
			var worn:= OptionsScreen._text(L.t("smithy2.melt_worn", { "name": String(one.get("merc_name", "")) }), 14, Color(1, 0.65, 0.5))
			worn.position = Vector2(4, pick_y + 24)
			canvas.add_child(worn)
	var melt_button:= _verb(canvas, L.t("smithy2.melt_button"), func():
		var gain:= Smithy.melt(String(camp.get_meta("smith_melt", "")), party)
		if gain > 0:
			Sfx.play("forge" if ResourceLoader.exists("res://sounds/forge.ogg") else "buy")
			camp.set_meta("smith_melt", "")
			camp._refresh_store(), chosen_key != "", Vector2(4, pick_y + 50), 240.0)
	melt_button.name = "SmithMelt"
	# ── 右：地金と、打つ
	var rx: float = half + 20
	var rw: float = w - rx - 4
	var bullion_row:= HBoxContainer.new()
	bullion_row.add_theme_constant_override("separation", 14)
	bullion_row.position = Vector2(rx, 0)
	canvas.add_child(bullion_row)
	var bullion_label:= OptionsScreen._text(L.t("smithy2.bullion", { "n": Run.bullion }), 24, GOLD)
	UI.use_title_font(bullion_label)
	bullion_label.name = "SmithBullion"
	# 地金のアイコン＋「地金 N」
	var bullion_icon:= TextureRect.new()
	bullion_icon.name = "SmithBullionIcon"
	bullion_icon.texture = Icons.texture("bullion")
	bullion_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bullion_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bullion_icon.custom_minimum_size = Vector2(40, 40)
	bullion_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bullion_row.add_child(bullion_icon)
	bullion_row.add_theme_constant_override("separation", 8)
	bullion_row.add_child(bullion_label)
	if Market.in_town() and Run.bullion > 0:
		var sell:= OptionsScreen._link(L.t("smithy2.sell_one", { "gold": Smithy.BULLION_SELL }), 15, INK, null)
		_chip(sell, 8)
		sell.name = "SmithSellBullion"
		sell.pressed.connect(func():
			if Smithy.sell_bullion(1) > 0:
				Sfx.play("buy")
				camp._refresh_store())
		bullion_row.add_child(sell)
	var forge_head:= OptionsScreen._text(L.t("smithy2.forge_head"), 24, GOLD)
	UI.use_title_font(forge_head)
	forge_head.position = Vector2(rx, 44)
	canvas.add_child(forge_head)
	if Smithy.forged_here():
		var done:= OptionsScreen._text(L.t("smithy2.block.done_here"), 17, DIM)
		done.position = Vector2(rx, 84)
		canvas.add_child(done)
	else:
		_forge_panel(camp, canvas, party, rx, 84.0, rw, h)
	# 鍛冶屋の主人（左下）
	var bust:= TextureRect.new()
	bust.texture = load(SMITH)
	bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bust.position = Vector2(half - 250, h - 112)
	bust.size = Vector2(90, 110)
	canvas.add_child(bust)
	var said:= OptionsScreen._text(L.t("camp.quote", { "text": L.t("smithy2.keeper_line") }), 16, INK)
	said.position = Vector2(half - 150, h - 90)
	said.size = Vector2(300, 60)
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	canvas.add_child(said)


static func _forge_panel(camp: Control, canvas: Control, party: Array, x: float, y: float, w: float, h: float) -> void:
	var offers: Array = Smithy.pending.get("offers", [])
	if not offers.is_empty():
		# 候補3つ：押すと、それを打つ。「やめる」で地金は減らない
		var grade: String = Smithy.pending["grade"]
		var cost:= Smithy.forge_cost(grade, Smithy.pending["family"])
		var head:= OptionsScreen._text(L.t("smithy2.offers_head", { "n": cost }), 16, INK)
		head.position = Vector2(x, y)
		canvas.add_child(head)
		var cell_w: float = minf((w - 10.0 * (offers.size() - 1)) / offers.size(), 300.0)
		for i in offers.size():
			var id: String = offers[i]
			var card:= _offer_card(id, cell_w)
			card.position = Vector2(x + i * (cell_w + 10), y + 30)
			canvas.add_child(card)
			var take:= OptionsScreen._link(L.t("smithy2.take"), 18, GOLD, null)
			_chip(take, 8)
			take.name = "SmithTake_%d" % i
			take.custom_minimum_size = Vector2(cell_w, 40)
			take.alignment = HORIZONTAL_ALIGNMENT_CENTER
			take.position = Vector2(x + i * (cell_w + 10), y + 30 + OFFER_H + 8)
			take.pressed.connect(func():
				if Smithy.take(id):
					Sfx.play("forge" if ResourceLoader.exists("res://sounds/forge.ogg") else "buy")
					camp._refresh_store())
			canvas.add_child(take)
		var stop:= OptionsScreen._link(L.t("smithy2.cancel"), 16, DIM, null)
		_chip(stop, 8)
		stop.name = "SmithCancel"
		stop.position = Vector2(x, y + 30 + OFFER_H + 56)
		stop.pressed.connect(func():
			Smithy.cancel()
			camp._refresh_store())
		canvas.add_child(stop)
		return
	# 1. 格を選ぶ
	var grade_now: String = String(camp.get_meta("smith_grade", Grades.COMMON))
	var step1:= OptionsScreen._text(L.t("smithy2.step_grade"), 17, INK)
	step1.position = Vector2(x, y)
	canvas.add_child(step1)
	var grades_row:= HBoxContainer.new()
	grades_row.add_theme_constant_override("separation", 6)
	grades_row.position = Vector2(x, y + 24)
	canvas.add_child(grades_row)
	for grade in Smithy.FORGE_GRADES:
		var pick:= OptionsScreen._link(Grades.grade_name(grade), 20, Grades.color(grade) if grade == grade_now else DIM, null)
		_chip(pick, 8, grade == grade_now)
		pick.name = "SmithGrade_" + grade
		if grade == grade_now:
			pick.add_theme_color_override("font_color", Grades.color(grade).lightened(0.2))
		pick.pressed.connect(func():
			camp.set_meta("smith_grade", grade)
			camp.set_meta("smith_family", "")
			camp._refresh_store())
		grades_row.add_child(pick)
	# 2. 打ち方：ランダム／系統を選ぶ
	var step2:= OptionsScreen._text(L.t("smithy2.step_way"), 17, INK)
	step2.position = Vector2(x, y + 76)
	canvas.add_child(step2)
	var random_reason:= Smithy.forge_block(grade_now, "", party)
	var random_button:= _verb(canvas, L.t("smithy2.way_random", { "n": Smithy.forge_cost(grade_now, "") }), func():
		Smithy.offer(grade_now, "", party)
		Sfx.play("tab")
		camp._refresh_store(), random_reason == "", Vector2(x, y + 98), minf(w, 420.0))
	random_button.name = "SmithRandom"
	random_button.add_theme_font_size_override("font_size", 20)
	random_button.tooltip_text = random_reason if random_reason != "" else L.t("smithy2.way_random_tip")
	var family_cost:= Smithy.forge_cost(grade_now, "weapon")
	var fam_head:= OptionsScreen._text(L.t("smithy2.way_family", { "n": family_cost }), 17, INK if Run.bullion >= family_cost else DIM)
	fam_head.position = Vector2(x, y + 172)
	canvas.add_child(fam_head)
	var fam_flow:= HFlowContainer.new()
	fam_flow.add_theme_constant_override("h_separation", 6)
	fam_flow.add_theme_constant_override("v_separation", 6)
	fam_flow.position = Vector2(x, y + 200)
	fam_flow.size = Vector2(w, 90)
	canvas.add_child(fam_flow)
	for family in Smithy.forge_families(grade_now, party):
		var reason:= Smithy.forge_block(grade_now, family, party)
		var pick:= OptionsScreen._link(Smithy.family_name(family), 18, INK if reason == "" else DIM, null)
		_chip(pick, 8)
		pick.name = "SmithFamily_" + family
		pick.disabled = reason != ""
		pick.tooltip_text = reason
		pick.pressed.connect(func():
			Smithy.offer(grade_now, family, party)
			Sfx.play("tab")
			camp._refresh_store())
		fam_flow.add_child(pick)


static func _melt_tile(camp: Control, one: Dictionary, size: float, chosen: bool) -> Control:
	var cell:= Control.new()
	cell.custom_minimum_size = Vector2(size, size)
	cell.mouse_filter = Control.MOUSE_FILTER_STOP
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	cell.tooltip_text = "%s（%s）\n%s\n%s" % [String(one["label"]), Grades.grade_name(one["grade"]), Equipment.describe(one["id"]), L.t("smithy2.melt_gain", { "n": Smithy.bullion_of(one["id"]) })]
	var color: Color = Grades.color(one["grade"])
	cell.draw.connect(func():
		var box:= StyleBoxFlat.new()
		box.bg_color = Color(0.1, 0.09, 0.1, 0.9)
		box.border_color = GOLD if chosen else color.darkened(0.2)
		box.set_border_width_all(3 if chosen else 2)
		box.set_corner_radius_all(6)
		if chosen:
			box.shadow_color = Color(1, 0.8, 0.3, 0.45)
			box.shadow_size = 6
		cell.draw_style_box(box, Rect2(Vector2.ZERO, cell.size)))
	var icon:= TextureRect.new()
	icon.texture = Equipment.icon(one["id"])
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(8, 6)
	icon.size = Vector2(size - 16, size - 20)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(icon)
	var gain:= OptionsScreen._text("+%d" % Smithy.bullion_of(one["id"]), 15, GOLD)
	gain.position = Vector2(size - 26, size - 18)
	gain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(gain)
	if one["where"] == "merc":
		var worn:= OptionsScreen._text("●", 11, Color(1, 0.6, 0.45))
		worn.position = Vector2(4, size - 18)
		worn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(worn)
	var key: String = one["key"]
	cell.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			camp.set_meta("smith_melt", "" if chosen else key)
			Sfx.play("toggle_on")
			camp._refresh_store())
	return cell


# 打つ候補の札：絵・名前・格・効果
const OFFER_H:= 276.0


# 説明が札に収まるまで、字を少しずつ小さくする（切らない）
static func _shrink_to_fit(text: RichTextLabel) -> void:
	for i in 2:
		if not is_instance_valid(text) or not text.is_inside_tree():
			return
		await text.get_tree().process_frame
	if not is_instance_valid(text) or not text.is_inside_tree():
		return
	var size:= text.get_theme_font_size("normal_font_size")
	while size > 10 and text.get_content_height() > text.size.y:
		size -= 1
		text.add_theme_font_size_override("normal_font_size", size)


static func _offer_card(id: String, width: float) -> Control:
	var card:= PanelContainer.new()
	card.custom_minimum_size = Vector2(width, OFFER_H)
	card.size = Vector2(width, OFFER_H)
	card.clip_contents = true
	var box:= StyleBoxFlat.new()
	box.bg_color = Color(0.1, 0.085, 0.07, 0.95)
	box.border_color = Grades.color(Grades.of_item(id))
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(6)
	card.add_theme_stylebox_override("panel", box)
	# 技は名前だけでなく、何をする技かも出す（打つ前に確かめられるように）
	var skill_line:= _skill_line(id)
	card.tooltip_text = Equipment.item_name(id) + "\n" + Equipment.describe(id) + ("\n" + skill_line if skill_line != "" else "")
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(column)
	var icon:= TextureRect.new()
	icon.texture = Equipment.icon(id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(0, 56)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(icon)
	var name_label:= OptionsScreen._text(Equipment.item_name(id), 16, Grades.color(Grades.of_item(id)).lightened(0.25))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	column.add_child(name_label)
	var fam:= OptionsScreen._text("%s　%s" % [Grades.grade_name(Grades.of_item(id)), Smithy.family_name(Smithy.family_of(id))], 12, DIM)
	fam.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(fam)
	var effect:= RichTextLabel.new()
	effect.bbcode_enabled = true
	effect.fit_content = true
	effect.scroll_active = false
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect.add_theme_font_size_override("normal_font_size", 12)
	effect.custom_minimum_size = Vector2(width - 12, 0)
	effect.fit_content = false
	effect.clip_contents = true
	effect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# 1行に1つずつ。技は、名前だけの「技【名前】」をやめて、中身つきの行にまとめる（同じことを2回書かない）
	var item: Dictionary = Equipment.ITEMS[id]
	var only_name:= L.t("item.short2.skill", { "name": L.t(String(Equipment.skill(id).get("name", ""))) })
	var lines: PackedStringArray = []
	if item.get("slot", "") == Equipment.ARMOR:
		lines.append(L.t("item.short2.armor", { "n": int(item.get("armor", 0)) }))
		lines.append_array(Equipment.armor_notes(id))
	else:
		lines = Equipment.describe(id).split("\n")
	if skill_line != "":
		var kept: PackedStringArray = []
		for one in lines:
			if one == only_name or (one.begins_with(L.t("smithy2.skill_mark")) and one.contains(only_name)):
				continue
			kept.append(one.replace(L.t("item.sep.list") + only_name, ""))
		lines = kept
		lines.insert(mini(1, lines.size()), skill_line)
	effect.text = UI.tint_bad(ShopView.stat_icons("\n".join(lines), 16))
	effect.add_theme_font_size_override("normal_font_size", 15)
	_shrink_to_fit.call_deferred(effect)
	column.add_child(effect)
	return card


static func _skill_line(id: String) -> String:
	var info:= Equipment.skill(id)
	if info.is_empty():
		return ""
	return L.t("smithy2.skill_line", { "text": Equipment.skill_text(id) })
