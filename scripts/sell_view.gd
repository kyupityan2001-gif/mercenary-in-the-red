class_name SellView
extends RefCounted







const Battle:= preload("res://scripts/battle.gd")


const PRICE_COLOR:= Color(0.93, 0.93, 0.96)
const PREMIUM_COLOR:= Color(1.0, 0.85, 0.3)

const SMALL_FONT:= 14

const COLUMN_GAP:= 12


static var info: Label
static var hint:= Callable()

static var armed: Button




static func fill(camp, box: Control, info_label: Label, after: Callable, hint_call: Callable, fittings: bool = true) -> void:
	info = info_label
	hint = hint_call
	armed = null
	var columns:= HBoxContainer.new()
	columns.name = "SellColumns"
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", COLUMN_GAP)
	box.add_child(columns)
	# 野営の「荷物」では、売れるのは売るだけの品と交易品だけ（装備・使い切りの品は出さない）
	if not fittings:
		var only: Array = _column(camp, columns, "SellTrade", L.t("sell458.col.trade"))
		_fill_trade(camp, only[0], only[1], after)
		return
	var pack_count: int = Run.stash.size() + (Run.fittings.size() if fittings else 0) + Run.consumables.size() + (Run.pouch.size() if camp.shop_here() else 0)
	var left: Array = _column(camp, columns, "SellPack", L.t("sell458.col.pack", { "count": pack_count }))
	var middle: Array = _column(camp, columns, "SellTrade", L.t("sell458.col.trade"))
	var right: Array = _column(camp, columns, "SellWorn", L.t("sell458.col.worn"))
	_fill_pack(camp, left[1], after, fittings)
	_fill_trade(camp, middle[0], middle[1], after)
	_fill_worn(camp, right[1], after)



static func _column(camp, parent: Control, column_name: String, title: String) -> Array:
	var column:= VBoxContainer.new()
	column.name = column_name
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_stretch_ratio = 1.0
	column.custom_minimum_size.x = 0
	column.add_theme_constant_override("separation", 4)
	parent.add_child(column)
	var head:= HBoxContainer.new()
	head.name = "Head"
	head.add_theme_constant_override("separation", 6)
	column.add_child(head)
	var title_label: Label = camp._make_heading(title)
	title_label.add_theme_color_override("font_color", Color(0.9, 0.92, 1.0))
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.custom_minimum_size.x = 40
	title_label.clip_text = true
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.add_child(title_label)
	var scroll:= ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var inside:= VBoxContainer.new()
	inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inside.add_theme_constant_override("separation", 4)
	scroll.add_child(inside)
	return [head, inside]



static func _section(camp, box: Control, text: String, section_name: String = "") -> HFlowContainer:
	var row:= HFlowContainer.new()
	if section_name != "":
		row.name = section_name
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 2)
	box.add_child(row)
	var label: Label = camp._make_heading(text)
	label.add_theme_font_size_override("font_size", UI.fs(SMALL_FONT))
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	return row



static func _small_button(camp, row: Control, text: String, on_press: Callable, button_name: String = "") -> Button:
	var button: Button = camp._make_action(text, on_press, true)
	if button_name != "":
		button.name = button_name
	button.add_theme_font_size_override("font_size", UI.fs(SMALL_FONT))
	button.size_flags_horizontal = Control.SIZE_SHRINK_END
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.tooltip_text = text
	camp._set_coin(button, "gold")
	row.add_child(button)
	return button




static func _card(camp, box: Control, chip: Control, lines: Array, price: int, premium: bool, on_sell: Callable, detail: String, tail: Control = null, glow: bool = false) -> Button:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	if chip != null:
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(chip)
	var holder: Array = [null]
	var press:= func():
		var me: Button = holder[0]

		if Settings.touch_mode() and armed != me:
			_arm(camp, me, detail)
			return
		armed = null
		on_sell.call()
	var button: Button = camp._shop_card(lines, price, price, 0, true, press, 0, tail, true)
	holder[0] = button
	button.custom_minimum_size.x = 60
	row.add_child(button)

	var number:= button.find_child("PriceNumber", true, false) as Label
	if number != null:
		number.text = ("★ %d" % price) if premium else str(price)
		number.add_theme_color_override("font_color", PREMIUM_COLOR if premium else PRICE_COLOR)
	if glow:
		for state in ["normal", "hover", "pressed"]:
			button.add_theme_stylebox_override(state, camp._glow_style(camp.SALE_COLOR, state == "hover"))
	button.mouse_entered.connect(func(): _show(detail))
	button.mouse_exited.connect(func():
		if armed == null and hint.is_valid():
			hint.call())
	return button



static func _arm(camp, button: Button, detail: String) -> void:
	if armed != null and is_instance_valid(armed):
		armed.remove_theme_stylebox_override("normal")
	armed = button
	var style: StyleBoxFlat = camp._glow_style(camp.GOLD_COLOR, true)
	button.add_theme_stylebox_override("normal", style)
	_show(detail + "\n" + L.t("sell458.touch_again"))


static func _show(text: String) -> void:
	if info != null and is_instance_valid(info):
		info.text = text



static func detail_text(kind: String, id: String, price: int, extra: String = "") -> String:
	var lines: PackedStringArray = [L.t("camp.store.info", { "grade": Grades.grade_name(Market.grade_of(kind, id)), "name": Market.name_of(kind, id), "text": Market.text_of(kind, id) })]
	if extra != "":
		lines.append(extra)
	lines.append(price_line(kind, id, price))
	return "\n".join(lines)



static func price_line(kind: String, id: String, price: int) -> String:
	if Market.is_premium(kind, id):
		return L.t("sell458.info.premium", { "base": Market.town_price(kind, id), "price": price })
	if not Market.in_town() and not Market.merchant_open():
		return L.t("sell458.info.camp", { "price": price, "town": Market.town_price(kind, id) })
	return L.t("sell458.info.plain", { "price": price })




static func _fill_pack(camp, box: Control, after: Callable, fittings: bool) -> void:
	var any:= false

	if camp.merchant_here() and Supplies.has("enemy_head"):
		any = true
		var head_button:= _card(camp, box, Supplies.chip("enemy_head", 30), [[Supplies.supply_name("enemy_head"), Grades.color(Grades.MASTER)]],
			Market.head_price(), false, camp.ask_sell_head, Supplies.text_of("enemy_head"))
		head_button.get_parent().name = "SellHead"
		head_button.name = "SellHeadButton"


	var sellable: Array = range(Run.stash.size()).filter(func(i): return not Equipment.bound(Run.stash[i]))
	if not sellable.is_empty():
		any = true
		_section(camp, box, L.t("sell458.sec.gear", { "count": sellable.size() }), "GearHead")
		var order: Array = sellable
		order.sort_custom(func(a, b):
			var grade_a: int = Grades.ORDER.find(Grades.of_item(Run.stash[a]))
			var grade_b: int = Grades.ORDER.find(Grades.of_item(Run.stash[b]))
			return grade_a > grade_b if grade_a != grade_b else a < b)
		for i in order:
			var id: String = Run.stash[i]
			var heir_at:= Heirlooms.stash_index(i)
			var price:= Repair.stash_sell_price(i)
			var worn:= Repair.stash_armor_text(i)
			var shown: String = Heirlooms.name_of(heir_at) if heir_at >= 0 else Equipment.item_name(id)
			var button:= _card(camp, box, Grades.item_chip(id, 30), _gear_lines(id, shown, worn), price, Market.is_premium(Market.GEAR, id), func():
				camp.sell(i)
				after.call(), detail_text(Market.GEAR, id, price, worn))
			button.name = "SellGear_%d" % i

	if fittings and not Run.fittings.is_empty():
		any = true
		camp.sort_fittings()
		var fit_head:= _section(camp, box, L.t("sell458.sec.fit", { "count": Run.fittings.size() }), "FitHead")
		for grade in [Fittings.COMMON, Fittings.GOOD, Fittings.FINE]:
			var same: Array = Run.fittings.filter(func(one): return Fittings.grade_of(one) == grade)
			if same.is_empty():
				continue
			var worth: int = same.reduce(func(sum, one): return sum + Fittings.sell_price(one), 0)
			_small_button(camp, fit_head, L.t("sell458.bulk", { "grade": L.t(Fittings.GRADE_NAMES[grade]), "worth": worth }), camp.ask_sell_fittings.bind(grade), "SellGrade_%s" % grade)
		for i in Run.fittings.size():
			var id: String = Run.fittings[i]
			var chip:= HBoxContainer.new()
			chip.add_theme_constant_override("separation", 2)
			chip.add_child(Fittings.chip(id, 26))
			chip.add_child(Fittings.fit_row(id, 14))
			var price:= Fittings.sell_price(id)
			var button:= _card(camp, box, chip, [[Fittings.fitting_name(id), Grades.color(Fittings.grade_of(id))]], price, Market.is_premium(Market.FITTING, id), func():
				camp.sell_fitting(i)
				after.call(), detail_text(Market.FITTING, id, price))
			button.name = "SellFit_%d" % i

	if not Run.consumables.is_empty():
		any = true
		_section(camp, box, L.t("sell458.sec.items", { "count": Run.consumables.size() }), "ItemHead")
		for stack in Consumables.stacks():
			var item_id: String = stack[0]
			var price:= Consumables.sell_price(item_id)
			var button:= _card(camp, box, Consumables.chip(item_id, 26), [[L.t("sell458.stack", { "name": Consumables.item_name(item_id), "n": stack[1] }), Consumables.COLOR]], price, false, func():
				Consumables.sell(item_id)
				after.call(), detail_text(Market.CONSUMABLE, item_id, price))
			button.name = "SellItem_%s" % item_id

	if camp.shop_here() and not Run.pouch.is_empty():
		any = true
		_section(camp, box, L.t("camp.sell.pouch_head", { "count": Run.pouch.size(), "limit": Pouch.limit() }), "PouchHead")
		for i in Run.pouch.size():
			var id: String = Run.pouch[i]
			var price:= Pouch.sell_price(id)
			var button:= _card(camp, box, Pouch.chip(id, 26), [[Pouch.item_name(id), Grades.color(Pouch.grade(id))]], price, false, func():
				Pouch.sell(i)
				after.call(), L.t("camp.store.info", { "grade": Grades.grade_name(Pouch.grade(id)), "name": Pouch.item_name(id), "text": Pouch.text(id) }) + "\n" + L.t("sell458.info.plain", { "price": price }))
			button.get_parent().name = "SellPouch%d" % i
			button.name = "SellPouchButton%d" % i
	if not any:
		box.add_child(_none_line(camp, L.t("sell458.pack_none")))



static func _gear_lines(id: String, shown: String, note: String = "") -> Array:
	var color: Color = Grades.color(Grades.of_item(id))
	var second:= Equipment.short_effect(id).replace("　", " ")
	if note != "":
		second = note + "  " + second
	return [[shown, color], [second, color.lerp(Color(0.75, 0.8, 0.9), 0.35)]]


static func _none_line(camp, text: String) -> Label:
	var label: Label = camp._make_heading(text)
	label.add_theme_font_size_override("font_size", UI.fs(SMALL_FONT))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 60
	return label




static func _fill_trade(camp, head: Control, box: Control, after: Callable) -> void:

	if not Run.cargo.is_empty() or not Run.goods.is_empty():
		_small_button(camp, head, L.t("camp.sell_all", { "worth": Goods.worth() + Trade.worth() }), func():
			Goods.sell_all()
			Trade.sell_all()
			after.call(), "SellAllGoods")
	var cargo_head:= _section(camp, box, L.t("camp.trade.cargo_col", { "used": Trade.used(), "capacity": Trade.capacity() }), "CargoHead")
	(cargo_head.get_child(0) as Label).add_theme_color_override("font_color", Trade.COLOR)
	if Run.cargo.is_empty():
		box.add_child(_none_line(camp, L.t("sell458.no_cargo")))
	var town: Dictionary = Market.town()
	for stack in Trade.stacks():
		var entry: Dictionary = stack[0]
		var id: String = entry["id"]
		var price:= Trade.sell_price(entry)
		var why:= Trade.price_short(entry)
		var tail: Label = null
		if why != "":
			tail = camp._shop_label(why, camp.SHOP_SUB_FONT, camp.SALE_COLOR)
			tail.name = "CargoWhy"
			tail.size_flags_horizontal = Control.SIZE_SHRINK_END
			tail.clip_text = false
			tail.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		var wanted: bool = not town.is_empty() and Trade.wants_of(town).has(id)
		var detail:= L.t("camp.trade.cargo_info", { "good": Trade.good_name(id), "home": Trade.home_town(id), "towns": L.t("camp.trade.town_sep").join(Trade.buyer_towns(id)), "text": Trade.text(id) }) \
		+"\n" + Trade.origin_line(entry) + ("　" + Trade.price_note(entry).replace("\n", "　") if Trade.price_note(entry) != "" else "")
		var button:= _card(camp, box, Trade.chip(id, 30, entry), [[L.t("sell458.stack", { "name": Trade.good_name(id), "n": stack[1] }), Trade.COLOR]], price, false, func():
			Trade.sell(Run.cargo.find(entry))
			after.call(), detail, null, wanted)
		button.name = "SellCargo"

		if tail != null:
			var line:= button.find_child("Line0", true, false) as Control
			if line != null:
				line.get_parent().add_child(tail)

	if not Run.goods.is_empty():
		var goods_box:= VBoxContainer.new()
		goods_box.name = "GoodsBox"
		goods_box.add_theme_constant_override("separation", 4)
		box.add_child(goods_box)
		_section(camp, goods_box, L.t("sell458.sec.goods", { "count": Run.goods.size() }), "GoodsHead")
		for stack in Goods.stacks(Run.goods):
			var good_id: String = stack[0]
			var price:= Market.sell_price(Market.GOODS, good_id)
			var button:= _card(camp, goods_box, Goods.chip(good_id, 26), [[L.t("sell458.stack", { "name": Goods.good_name(good_id), "n": stack[1] }), Grades.color(Goods.grade_of(good_id))]],
				price, Market.is_premium(Market.GOODS, good_id), func():
					Goods.sell(Run.goods.find(good_id))
					after.call(), detail_text(Market.GOODS, good_id, price))
			button.name = "SellGoods_%s" % good_id




static func _fill_worn(camp, box: Control, after: Callable) -> void:
	var any:= false
	for merc: Merc in Battle.party:
		var slots: Array = Equipment.SLOTS.filter(func(slot): return merc.slot_item(slot) != "" and not merc.gear_locked(slot) and not Equipment.bound(merc.slot_item(slot)))
		if slots.is_empty():
			continue
		any = true
		var who:= HBoxContainer.new()
		who.name = "Worn_%d" % Battle.party.find(merc)
		who.add_theme_constant_override("separation", 4)
		box.add_child(who)
		var face:= TextureRect.new()
		face.texture = merc.image
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(24, 24)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		who.add_child(face)
		var name_label: Label = camp._make_heading(MercTypes.shown_name(merc.display_name))
		name_label.add_theme_font_size_override("font_size", UI.fs(SMALL_FONT))
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.custom_minimum_size.x = 40
		name_label.clip_text = true
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		who.add_child(name_label)
		for slot in slots:
			var id: String = merc.slot_item(slot)
			var price:= Repair.merc_sell_price(merc, slot)
			var worn_note:= L.t("camp.sell.armor_value", { "now": merc.gear_armor() - merc.worn_lost(), "max": merc.gear_armor() }) if slot == Equipment.ARMOR and merc.worn_lost() > 0 else ""
			var shown: String = Heirlooms.merc_label(merc, slot)
			var button:= _card(camp, box, Grades.item_chip(id, 30), _gear_lines(id, shown, worn_note), price, Market.is_premium(Market.GEAR, id), func():

				camp.ask_confirm(L.t("camp.sell.worn_ask", { "name": MercTypes.shown_name(merc.display_name), "slot": Equipment.slot_name(slot) }), [L.t("camp.heir.sell_item", { "item": shown }), L.t("camp.heir.sell_price", { "price": price }),
					L.t("camp.sold_gone")], L.t("camp.sell.worn_yes"), func():
						camp.sell_equipped(merc, slot)
						after.call()), detail_text(Market.GEAR, id, price, worn_note))
			button.name = "SellWorn_%d_%s" % [Battle.party.find(merc), slot]
	if not any:
		box.add_child(_none_line(camp, L.t("sell458.worn_none")))
