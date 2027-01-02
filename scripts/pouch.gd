class_name Pouch
extends RefCounted











const Battle:= preload("res://scripts/battle.gd")
const LIMIT:= 3
const ALLY:= "ally"
const ENEMY:= "enemy"
const NONE:= ""









const ITEMS:= {

	"pc_bandage": { "grade": Grades.COMMON, "target": ALLY, "icon": "pouch_bandage", "heal": 8, "heal_pct": 20, "cure": ["bleed"] },
	"pc_jerky": { "grade": Grades.COMMON, "target": NONE, "icon": "pouch_jerky", "heal_all": 3, "heal_all_pct": 10 },
	"pc_splint": { "grade": Grades.COMMON, "target": ALLY, "icon": "pouch_splint", "block": 12 },
	"pc_knife": { "grade": Grades.COMMON, "target": ENEMY, "icon": "pouch_knife", "damage": 10, "damage_pct": 10 },
	"pc_stone": { "grade": Grades.COMMON, "target": ENEMY, "icon": "pouch_stone", "damage": 6, "damage_pct": 10, "knock": 4 },
	"pc_sand": { "grade": Grades.COMMON, "target": ENEMY, "icon": "pouch_sand", "weak": 2 },
	"pc_liquor": { "grade": Grades.COMMON, "target": ALLY, "icon": "pouch_liquor", "rally": 5 },
	# 毒消し草：味方 1人の毒を半分（切り上げ）消す
	"pc_antidote_herb": { "grade": Grades.COMMON, "target": ALLY, "icon": "pouch_antidote_herb", "cure_half": ["poison"], "heal": 6, "heal_pct": 15 },

	"pc_arrows": { "grade": Grades.GOOD, "target": NONE, "icon": "pouch_arrows", "arrows": 3 },
	"pc_tourniquet": { "grade": Grades.GOOD, "target": ALLY, "icon": "pouch_tourniquet", "cure": ["bleed"], "resolve": 1 },
	"pc_poultice": { "grade": Grades.GOOD, "target": ALLY, "icon": "pouch_poultice", "cure": ["poison"], "heal": 4, "heal_pct": 25 },
	# 傷薬：味方 1人の HP を大きく戻す（戦闘の外でも使える）
	"pc_salve": { "grade": Grades.GOOD, "target": ALLY, "icon": "pouch_salve", "heal": 16, "heal_pct": 40 },
	"pc_rivets": { "grade": Grades.GOOD, "target": ALLY, "icon": "pouch_rivets", "armor_mend": 10, "armor_mend_pct": 40 },
	"pc_whet": { "grade": Grades.GOOD, "target": ALLY, "icon": "pouch_whet", "armor_break": 1 },
	"pc_hook": { "grade": Grades.GOOD, "target": ENEMY, "icon": "pouch_hook", "pull": 1 },
	"pc_smoke": { "grade": Grades.GOOD, "target": NONE, "icon": "pouch_smoke", "dodge_all": 1 },
	"pc_bomb": { "grade": Grades.GOOD, "target": ENEMY, "icon": "pouch_bomb", "damage": 8, "side": 4, "powder": true, "burn": 4, "side_burn": 2 },
	"pc_shield": { "grade": Grades.GOOD, "target": ALLY, "icon": "pouch_shield", "block": 6, "cover": 1 },
	"pc_stakes": { "grade": Grades.GOOD, "target": NONE, "icon": "pouch_stakes", "fence": 10 },
	"pc_soot": { "grade": Grades.GOOD, "target": ALLY, "icon": "pouch_soot", "hide": 1 },

	"pc_salts": { "grade": Grades.FINE, "target": ALLY, "icon": "pouch_salts", "cure_all": 1 },
	# 解毒薬：味方全員の毒を全部消す
	"pc_antidote": { "grade": Grades.FINE, "target": NONE, "icon": "pouch_antidote", "cure_poison_all": 1 },
	"pc_whistle": { "grade": Grades.FINE, "target": NONE, "icon": "pouch_whistle", "draw": 2 },
	"pc_keg": { "grade": Grades.FINE, "target": ENEMY, "icon": "pouch_keg", "keg": 12, "keg_pct": 10 },
	"pc_net": { "grade": Grades.FINE, "target": ENEMY, "icon": "pouch_net", "bind": 1 },
	"pc_venom_jar": { "grade": Grades.FINE, "target": NONE, "icon": "pouch_venom_jar", "poison_all": 3 },
	"pc_mead": { "grade": Grades.FINE, "target": NONE, "icon": "pouch_mead", "energy": 2, "energy_debt": 1 },

	"pc_holy": { "grade": Grades.RARE, "target": ALLY, "icon": "pouch_holy", "heal": 12, "heal_pct": 50, "resolve": 2 },
	"pc_prayer": { "grade": Grades.RARE, "target": NONE, "icon": "pouch_prayer", "rise": 1 },
}


const PRICES:= { Grades.COMMON: 25, Grades.GOOD: 40, Grades.FINE: 60, Grades.RARE: 100 }
const SELL_PERCENT:= 50


const WIN_CHANCE:= 10
const STRONG_CHANCE:= 20
const CHEST_CHANCE:= 10

const GRADE_ODDS:= [[60, 30, 10, 0], [40, 40, 20, 0], [30, 40, 25, 5]]
const GRADE_ORDER:= [Grades.COMMON, Grades.GOOD, Grades.FINE, Grades.RARE]


const SHOP_MIN:= 1
const SHOP_MAX:= 2
const COLOR:= Color(0.75, 0.9, 0.6)


static var drops_enabled:= true


static func is_item(id: String) -> bool:
	return ITEMS.has(id)


static func item_name(id: String) -> String:
	return L.t("pouch.%s.name" % id) if is_item(id) else ""


# 数値は「最大の何%（最低いくつ）」。base は最大 HP・最大の装甲など
static func amount(id: String, key: String, base: int) -> int:
	var info: Dictionary = ITEMS.get(id, {})
	var least: int = int(info.get(key, 0))
	var pct: int = int(info.get(key + "_pct", 0))
	return maxi(least, ceili(base * pct / 100.0)) if pct > 0 else least


static func text(id: String) -> String:
	return L.t("pouch.%s.text" % id) if is_item(id) else ""


static func grade(id: String) -> String:
	return String(ITEMS.get(id, {}).get("grade", Grades.COMMON))


static func target(id: String) -> String:
	return String(ITEMS.get(id, {}).get("target", NONE))



static func limit() -> int:
	return LIMIT + Supplies.stat("pouch_extra")


static func full() -> bool:
	return Run.pouch.size() >= limit()



static func gain(id: String) -> bool:
	if not is_item(id) or full():
		return false
	Run.pouch.append(id)
	return true



static func take(index: int) -> String:
	if index < 0 or index >= Run.pouch.size():
		return ""
	var id: String = Run.pouch[index]
	Run.pouch.remove_at(index)
	return id



static func roll(act: int = Run.act) -> String:
	var odds: Array = GRADE_ODDS[clampi(act, 0, GRADE_ODDS.size() - 1)]
	var pick:= randi() % 100
	var wanted: String = GRADE_ORDER[0]
	for i in odds.size():
		pick -= int(odds[i])
		if pick < 0:
			wanted = GRADE_ORDER[i]
			break
	var pool: Array = ITEMS.keys().filter(func(id): return grade(id) == wanted)
	return pool.pick_random() if not pool.is_empty() else ITEMS.keys().pick_random()




static func roll_win(boss: bool, strong: bool = false) -> String:
	if not drops_enabled or not Fittings.materials_enabled:
		return ""
	if not boss and randi() % 100 >= (STRONG_CHANCE if strong else WIN_CHANCE) + Backgrounds.party_best("pouch_chance"):
		return ""
	return roll()



static func roll_chest() -> String:
	if not drops_enabled or not Fittings.materials_enabled or randi() % 100 >= CHEST_CHANCE + Backgrounds.party_best("pouch_chance"):
		return ""
	return roll()




static func list_price(id: String) -> int:
	return int(PRICES.get(grade(id), 25))



static func buy_price(id: String) -> int:
	return Run.with_credit(Run.shop_markup(Daily.haggled(list_price(id) * (100 + Run.town_markup()) / 100, "pouch", id)))



static func sell_price(id: String) -> int:
	return Run.sell_cut(list_price(id) * SELL_PERCENT / 100 * (100 - mini(Run.town_markup(), 100)) / 100)



static func ensure(node: Dictionary, act: int = Run.act) -> void:
	if node.get("kind", "") != WorldMap.TOWN or node.has("pouch"):
		return
	var shelf: Array = []
	if drops_enabled:
		var count:= randi_range(SHOP_MIN, SHOP_MAX)

		for n in count:
			var id:= roll(act)
			var tries:= 0
			while id in shelf and tries < 20:
				id = roll(act)
				tries += 1
			if id in shelf:
				var rest: Array = ITEMS.keys().filter(func(k): return not k in shelf)
				if rest.is_empty():
					break
				id = rest.pick_random()
			shelf.append(id)
	node["pouch"] = shelf


static func town_shelf(node: Dictionary) -> Array:
	return node.get("pouch", [])



static func buy_block(node: Dictionary, index: int) -> String:
	var shelf:= town_shelf(node)
	if index < 0 or index >= shelf.size():
		return L.t("consumable.block.sold_out")
	if full():
		return L.t("pouch.block.full")
	if Vows.active("no_buy"):
		return L.t("trade.block.vow")
	if not Run.can_afford(buy_price(String(shelf[index]))):
		return L.t("trade.block.gold")
	return ""



static func buy(node: Dictionary, index: int) -> bool:
	if buy_block(node, index) != "":
		return false
	var shelf:= town_shelf(node)
	var id: String = shelf[index]
	Run.spend(Consumables.BOOK_BUY, buy_price(id))
	shelf.remove_at(index)
	gain(id)
	Sfx.play("buy")
	return true



static func sell(index: int) -> bool:
	if index < 0 or index >= Run.pouch.size():
		return false
	var id:= take(index)
	var price:= sell_price(id)
	Tally.note_sale(item_name(id), price)
	Run.earn(Consumables.BOOK_SELL, price)
	Sfx.play("sell")
	return true





static func color(id: String) -> Color:
	return Grades.COLORS.get(grade(id), COLOR)



static func chip(id: String, size: int = 24, dim: bool = false) -> Control:
	var lines: PackedStringArray = [text(id), L.t("pouch.chip.use"), L.t("pouch.chip.price", { "price": list_price(id) * SELL_PERCENT / 100 })]
	var icon:= Icons.chip(String(ITEMS[id]["icon"]), L.t("pouch.chip.title", { "grade": Grades.grade_name(grade(id)), "name": item_name(id) }), "\n".join(lines), size,
		Grades.SHAPES.get(grade(id), Grades.SHAPES[Grades.COMMON]), color(id))
	if dim:
		icon.modulate = Color(1, 1, 1, 0.55)
	return icon





const SLOT:= 80


static func row(size: int = 22, dim: bool = true, on_press: Callable = Callable(), slot_px: int = SLOT) -> HBoxContainer:
	var box:= HBoxContainer.new()
	box.name = "PouchRow"
	box.add_theme_constant_override("separation", 4)
	box.set_meta("slot_px", slot_px)
	fill_row(box, size, dim, on_press)
	return box


static func fill_row(box: BoxContainer, size: int = 22, dim: bool = true, on_press: Callable = Callable()) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	var px: int = int(box.get_meta("slot_px", SLOT))
	size = px
	var label:= UI.make_label(L.t("pouch.label"), 15)
	label.add_theme_color_override("font_color", COLOR.darkened(0.1) if not dim else COLOR.darkened(0.35))
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_STOP
	label.tooltip_text = L.t("pouch.tip_out")
	box.add_child(label)
	for i in limit():
		if i < Run.pouch.size():
			var icon:= chip(Run.pouch[i], size, dim)
			icon.custom_minimum_size = Vector2(px, px)
			icon.name = "Pouch%d" % i
			if on_press.is_valid():
				icon.mouse_filter = Control.MOUSE_FILTER_STOP
				icon.gui_input.connect(func(event: InputEvent):

					if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
						on_press.call(i))
			box.add_child(icon)
		else:
			box.add_child(_empty_slot(size))
	box.visible = not Run.pouch.is_empty()


static func _empty_slot(size: int) -> Control:
	var slot:= EmptySlot.new()
	slot.name = "PouchEmpty"
	slot.custom_minimum_size = Vector2(size, size)
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slot.mouse_filter = Control.MOUSE_FILTER_STOP
	slot.tooltip_text = L.t("pouch.empty")
	return slot




static func offer(host: Control, id: String, done: Callable = Callable()) -> bool:
	if gain(id):
		return true
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return false


	# 灰色の窓ではなく、ほかの画面と同じ板で出す
	var dialog:= ColorRect.new()
	dialog.name = "PouchFull"
	dialog.color = Color(0, 0, 0, 0.72)
	dialog.set_anchors_preset(Control.PRESET_FULL_RECT)
	dialog.z_index = 90
	UI.mark_modal(dialog)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dialog.add_child(center)
	var panel:= PanelContainer.new()
	var board:= StyleBoxFlat.new()
	board.bg_color = Color(0.13, 0.11, 0.09)
	board.border_color = Color(0.85, 0.66, 0.3)
	board.set_border_width_all(2)
	board.set_corner_radius_all(10)
	board.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", board)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(760, 0)
	panel.add_child(box)
	var title:= UI.make_label(L.t("pouch.full.title"), 24)
	UI.use_title_font(title)
	box.add_child(title)
	var head:= UI.make_label(L.t("pouch.full.new_head"), 15)
	head.add_theme_color_override("font_color", COLOR)
	box.add_child(head)
	box.add_child(_item_line(id, 36))
	var mid:= UI.make_label(L.t("pouch.full.held_head", { "n": limit() }), 15)
	mid.add_theme_color_override("font_color", COLOR)
	box.add_child(mid)
	var cards:= HBoxContainer.new()
	cards.add_theme_constant_override("separation", 8)
	box.add_child(cards)
	var finish:= func(taken: bool):
		dialog.queue_free()
		if done.is_valid():
			done.call(taken)
	for i in Run.pouch.size():
		var at:= i
		var held: String = Run.pouch[i]
		var card:= PanelContainer.new()
		card.name = "PouchCard%d" % i
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 0)
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0.1, 0.12, 0.1, 0.9)
		style.border_color = color(held)
		style.set_border_width_all(2)
		style.set_corner_radius_all(6)
		style.set_content_margin_all(8)
		card.add_theme_stylebox_override("panel", style)
		var inner:= VBoxContainer.new()
		inner.add_theme_constant_override("separation", 6)
		card.add_child(inner)
		inner.add_child(_item_line(held, 30, true))
		var spacer:= Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		inner.add_child(spacer)
		if usable_outside(held):
			var use_button:= Button.new()
			use_button.name = "Use"
			var patient:= outside_target(held)
			use_button.text = L.t("pouch.full.use", { "who": MercTypes.shown_name(patient.display_name) }) if patient != null else L.t("pouch.full.use_none")
			if patient != null and String(ITEMS[held].get("target", NONE)) == NONE:
				use_button.text = L.t("pouch.full.use_all")
			use_button.tooltip_text = L.t("pouch.full.use_tip")
			use_button.focus_mode = Control.FOCUS_NONE
			use_button.add_theme_font_size_override("font_size", UI.fs(16))
			OptionsScreen._box(use_button)
			use_button.disabled = patient == null
			use_button.pressed.connect(func():
				if at < Run.pouch.size() and Run.pouch[at] == held:
					use_outside(at)
					gain(id)
				finish.call(true))
			inner.add_child(use_button)
		var swap_button:= Button.new()
		swap_button.name = "Swap"
		swap_button.text = L.t("pouch.full.swap")
		swap_button.focus_mode = Control.FOCUS_NONE
		swap_button.add_theme_font_size_override("font_size", UI.fs(16))
		OptionsScreen._box(swap_button)
		swap_button.pressed.connect(func():
			if at < Run.pouch.size():
				Run.pouch[at] = id
			finish.call(true))
		inner.add_child(swap_button)
		cards.add_child(card)
	var give_up:= Button.new()
	give_up.name = "GiveUp"
	give_up.text = L.t("pouch.full.give_up")
	give_up.focus_mode = Control.FOCUS_NONE
	give_up.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	give_up.custom_minimum_size = Vector2(200, 42)
	give_up.add_theme_font_size_override("font_size", UI.fs(16))
	OptionsScreen._box(give_up)
	give_up.pressed.connect(func(): finish.call(false))
	box.add_child(give_up)
	host.add_child(dialog)
	return false



static func _item_line(id: String, size: int, stacked: bool = false) -> Control:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var icon:= chip(id, size)
	icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(icon)
	var name_label:= UI.make_label(item_name(id), 16)
	name_label.add_theme_color_override("font_color", color(id))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var effect:= UI.make_label(text(id), 14)
	effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	effect.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	effect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	effect.custom_minimum_size.x = 120
	if stacked:
		var col:= VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_child(name_label)
		col.add_child(effect)
		row.add_child(col)
	else:
		name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		effect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(name_label)
		row.add_child(effect)
	return row




const OUTSIDE_USABLE:= ["pc_bandage", "pc_jerky", "pc_poultice", "pc_holy", "pc_salve"]


static func usable_outside(id: String) -> bool:
	return id in OUTSIDE_USABLE



static func outside_target(id: String) -> Merc:
	var best: Merc = null
	for merc: Merc in Battle.party:
		if merc.hp <= 0 or merc.hp >= merc.max_hp:
			continue
		if best == null or merc.hp * best.max_hp < best.hp * merc.max_hp:
			best = merc
	return best



static func use_outside(index: int) -> bool:
	if index < 0 or index >= Run.pouch.size() or not usable_outside(Run.pouch[index]):
		return false
	var id: String = Run.pouch[index]
	var info: Dictionary = ITEMS[id]
	var who:= outside_target(id)
	if who == null:
		return false
	take(index)
	if info.has("heal_all"):
		for merc: Merc in Battle.party:
			if merc.hp > 0:
				merc.hp = mini(merc.hp + amount(id, "heal_all", merc.max_hp), merc.max_hp)
	if info.has("heal"):
		who.hp = mini(who.hp + amount(id, "heal", who.max_hp), who.max_hp)
	return true


static func ask_drop(host: Control, index: int, done: Callable = Callable()) -> void:
	if index < 0 or index >= Run.pouch.size() or host == null:
		return
	var id: String = Run.pouch[index]
	var dialog:= ConfirmationDialog.new()
	dialog.title = item_name(id)
	dialog.dialog_text = L.t("pouch.drop.text", { "name": item_name(id), "text": text(id) })
	dialog.dialog_autowrap = true
	dialog.min_size = Vector2i(460, 0)
	dialog.get_ok_button().text = L.t("pouch.drop.yes")
	dialog.get_cancel_button().text = L.t("pouch.drop.no")
	if Market.in_town():
		dialog.add_button(L.t("pouch.drop.sell", { "price": sell_price(id) }), true, "sell")
		dialog.custom_action.connect(func(_action: StringName):
			sell(index)
			dialog.queue_free()
			if done.is_valid():
				done.call())
	dialog.confirmed.connect(func():
		take(index)
		dialog.queue_free()
		if done.is_valid():
			done.call())
	dialog.canceled.connect(dialog.queue_free)
	host.add_child(dialog)
	dialog.popup_centered()



class EmptySlot extends Control:
	const LINE:= Color(0.5, 0.58, 0.48, 0.85)
	func _draw() -> void:
		draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), Color(0.08, 0.1, 0.08, 0.45))
		var corners:= [Vector2(3, 3), Vector2(size.x - 3, 3), Vector2(size.x - 3, size.y - 3), Vector2(3, size.y - 3)]
		for i in 4:
			draw_dashed_line(corners[i], corners[(i + 1) % 4], LINE, 2.0, 8.0)
