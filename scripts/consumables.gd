class_name Consumables
extends RefCounted

const Battle:= preload("res://scripts/battle.gd")
















const TAVERN:= "tavern"
const SHOP:= "shop"
const DOJO:= "dojo"
const RECRUIT:= "recruit"

const PROMOTE:= "promote"
const PLACE_NAMES:= { TAVERN: "consumable.place.tavern", SHOP: "consumable.place.shop", DOJO: "consumable.place.dojo", RECRUIT: "consumable.place.recruit",
	PROMOTE: "consumable.place.promote" }


const ITEMS:= {
	"cs_patron_tip": { "name": "consumable.cs_patron_tip.name", "use": TAVERN, "price": 50, "towns": ["tr_ale", "tr_salt"],
		"text": "consumable.cs_patron_tip.text",
		"flavor": "consumable.cs_patron_tip.flavor" },
	"cs_peddler_tally": { "name": "consumable.cs_peddler_tally.name", "use": SHOP, "price": 50, "towns": ["tr_cloth", "tr_wheat"],
		"text": "consumable.cs_peddler_tally.text",
		"flavor": "consumable.cs_peddler_tally.flavor" },
	"cs_lesson_fee": { "name": "consumable.cs_lesson_fee.name", "use": DOJO, "price": 50, "towns": ["tr_scrap", "tr_herb"],
		"text": "consumable.cs_lesson_fee.text",
		"flavor": "consumable.cs_lesson_fee.flavor" },
	"cs_muster_bill": { "name": "consumable.cs_muster_bill.name", "use": RECRUIT, "price": 50, "towns": ["tr_fur", "tr_wheat"],
		"text": "consumable.cs_muster_bill.text",
		"flavor": "consumable.cs_muster_bill.flavor" },

	"cs_tactics_note": { "name": "consumable.cs_tactics_note.name", "use": PROMOTE, "price": 50, "towns": ["tr_scrap", "tr_fur"],
		"text": "consumable.cs_tactics_note.text",
		"flavor": "consumable.cs_tactics_note.flavor" },

	"carved_stone": { "name": "consumable.carved_stone.name", "use": "", "price": 0, "towns": [], "special": true,
		"text": "consumable.carved_stone.text",
		"flavor": "consumable.carved_stone.flavor" },
}

const STONE:= "carved_stone"
const STONE_PRICES:= [60, 60, 80, 80]



static func circulates(id: String) -> bool:
	return ITEMS.has(id) and not ITEMS[id].get("special", false)

const SUPPLY_STATS:= { TAVERN: "tavern_reroll", SHOP: "shop_reroll", DOJO: "dojo_reroll" }

const KIND_ODDS:= [25, 50, 25]
const STOCK_MIN:= 1
const STOCK_MAX:= 2

const FIT_CHANCE:= 70

const SELL_PERCENT:= 50

const CHEST_CHANCE:= 25

const DROP_CHANCE:= 12

const BOOK_BUY:= "shop"
const BOOK_SELL:= "goods"

const COLOR:= Color(0.95, 0.75, 0.5)


static var drops_enabled:= true


static func is_item(id: String) -> bool:
	return ITEMS.has(id)


static func item_name(id: String) -> String:
	return L.t(ITEMS.get(id, {}).get("name", ""))


static func text(id: String) -> String:
	return L.t(ITEMS.get(id, {}).get("text", ""))


static func flavor(id: String) -> String:
	return L.t(ITEMS.get(id, {}).get("flavor", ""))



static func place_name(place: String) -> String:
	# 新しい画面では野営で人を雇えないので、募兵の触れ書きは町の酒場で使う
	if place == RECRUIT and Admin.new_ui():
		return L.t(PLACE_NAMES[TAVERN])
	return L.t(PLACE_NAMES.get(place, ""))


static func use_place(id: String) -> String:
	return ITEMS.get(id, {}).get("use", "")



static func item_for(place: String) -> String:
	for id in ITEMS:
		if ITEMS[id]["use"] == place:
			return id
	return ""



static func count(id: String) -> int:
	return Run.consumables.count(id)



static func stacks(ids: Array = Run.consumables) -> Array:
	var result:= []
	for id in ITEMS:
		if ids.count(id) > 0:
			result.append([id, ids.count(id)])
	return result



static func gain(id: String, from_text: String = "") -> String:
	if not is_item(id):
		return ""
	Run.consumables.append(id)
	Records.note_fitting(id)
	return L.t("consumable.gain", { "name": item_name(id), "from": L.t("trade.gain.from", { "from": from_text }) if from_text != "" else "" })



static func spend(id: String) -> bool:
	if count(id) <= 0:
		return false
	Run.consumables.erase(id)
	return true



static func roll() -> String:
	return ITEMS.keys().filter(func(id): return circulates(id)).pick_random()



static func roll_chest() -> String:
	if not drops_enabled or not Fittings.materials_enabled or randi() % 100 >= CHEST_CHANCE:
		return ""
	var id:= roll()
	gain(id)
	return id



static func roll_drop(from_text: String) -> String:
	if not drops_enabled or not Fittings.materials_enabled or randi() % 100 >= DROP_CHANCE:
		return ""
	return gain(roll(), from_text)




static func list_price(id: String) -> int:
	return int(ITEMS.get(id, {}).get("price", 50))



static func buy_price(id: String) -> int:
	var price: int = Daily.haggled(list_price(id) * (100 + Run.town_markup()) / 100, "item", id)
	return Run.with_credit(Run.shop_markup(price))



static func town_price(id: String) -> int:
	if id == STONE:
		return STONE_PRICES[clampi(Run.act, 0, STONE_PRICES.size() - 1)]
	return list_price(id) * SELL_PERCENT / 100



static func sell_price(id: String) -> int:
	var price:= town_price(id)

	if not Market.in_town() and not Market.merchant_open():
		return Run.sell_cut((price * Market.CAMP_SELL_PERCENT + 50) / 100)
	return Run.sell_cut(price * (100 - mini(Run.town_markup(), 100)) / 100)





static func stock_map(map: Dictionary) -> void:
	var towns:= []
	for nodes in map.get("rows", []):
		for node in nodes:
			if node.get("kind", "") == WorldMap.TOWN:
				towns.append(node)
	for node in towns:
		node["items"] = {}
		var kinds: int = _roll_kinds()
		for n in kinds:
			_add_kind(node)

	if towns.size() < 2:
		return
	for id in ITEMS:
		if not circulates(id) or towns.any(func(node): return node["items"].has(id)):
			continue
		var room: Array = towns.filter(func(node): return node["items"].size() < 2)
		if room.is_empty():

			for node in towns:
				var doubled: Array = node["items"].keys().filter(func(other): return towns.filter(func(other_town): return other_town["items"].has(other)).size() > 1)
				if not doubled.is_empty():
					node["items"].erase(doubled[0])
					node["items"][id] = randi_range(STOCK_MIN, STOCK_MAX)
					break
			continue
		var fitting: Array = room.filter(func(node): return Trade.local_good(node) in ITEMS[id]["towns"])
		var town: Dictionary = (fitting if not fitting.is_empty() else room).pick_random()
		town["items"][id] = randi_range(STOCK_MIN, STOCK_MAX)



static func ensure(node: Dictionary) -> void:
	if node.get("kind", "") != WorldMap.TOWN or node.has("items"):
		return
	node["items"] = {}
	for n in _roll_kinds():
		_add_kind(node)


static func _roll_kinds() -> int:
	var roll:= randi() % 100
	for i in KIND_ODDS.size():
		roll -= KIND_ODDS[i]
		if roll < 0:
			return i
	return 0



static func _add_kind(node: Dictionary) -> void:
	var free: Array = ITEMS.keys().filter(func(id): return circulates(id) and not node["items"].has(id))
	if free.is_empty():
		return
	var fitting: Array = free.filter(func(id): return Trade.local_good(node) in ITEMS[id]["towns"])
	var id: String = fitting.pick_random() if not fitting.is_empty() and randi() % 100 < FIT_CHANCE else free.pick_random()
	node["items"][id] = randi_range(STOCK_MIN, STOCK_MAX)



static func town_stock(node: Dictionary) -> Dictionary:
	return node.get("items", {})



static func preview_line(node: Dictionary) -> String:
	if not node.has("items"):
		return ""
	var names: PackedStringArray = []
	for id in ITEMS:
		if town_stock(node).has(id):
			names.append(item_name(id))
	return L.t("consumable.preview", { "names": L.t("fitting.sep.dot").join(names) if not names.is_empty() else L.t("trade.codex.none") })



static func buy_block(id: String) -> String:
	var node:= Market.town()
	if not town_stock(node).has(id):
		return L.t("consumable.block.none")
	if int(town_stock(node)[id]) <= 0:
		return L.t("consumable.block.sold_out")
	if Vows.active("no_buy"):
		return L.t("trade.block.vow")
	if not Run.can_afford(buy_price(id)):
		return L.t("trade.block.gold")
	return ""



static func buy(id: String) -> bool:
	if buy_block(id) != "":
		return false
	var node:= Market.town()
	Run.spend(BOOK_BUY, buy_price(id))
	node["items"][id] = int(node["items"][id]) - 1
	gain(id)
	Sfx.play("buy")
	return true



static func sell(id: String) -> bool:
	if count(id) <= 0:
		return false
	var price:= sell_price(id)
	Run.consumables.erase(id)
	Tally.note_sale(item_name(id), price)
	Run.earn(BOOK_SELL, price)
	Sfx.play("sell")
	return true



static func worth() -> int:
	return Run.consumables.reduce(func(sum, id): return sum + sell_price(id), 0)





static func free_left(place: String) -> int:
	if not SUPPLY_STATS.has(place) or Supplies.stat(SUPPLY_STATS[place]) <= 0:
		return 0
	var node:= Market.town()
	if node.is_empty():
		return 0
	return 0 if node.get("rerolled", {}).get(place, false) else Supplies.stat(SUPPLY_STATS[place])



static func has_supply(place: String) -> bool:
	return SUPPLY_STATS.has(place) and Supplies.stat(SUPPLY_STATS[place]) > 0



static func supply_of(place: String) -> String:
	return Supplies.holder(SUPPLY_STATS.get(place, "")) if SUPPLY_STATS.has(place) else ""



static func reroll_block(place: String) -> String:
	var node:= Market.town()
	if place == RECRUIT:
		return L.t("consumable.reroll.first_camp") if Run.first_camp else ""
	if node.is_empty():
		return L.t("consumable.reroll.not_town")
	if place == DOJO and Lessons.uses_left(Lessons.dojo(node)) <= 0:
		return L.t("consumable.reroll.dojo_done")
	return ""



static func use_free(place: String) -> bool:
	if free_left(place) <= 0 or reroll_block(place) != "":
		return false
	var node:= Market.town()
	if not node.has("rerolled"):
		node["rerolled"] = {}
	node["rerolled"][place] = true
	reroll(place, node)
	Sfx.play("reroll")
	return true




static func use_tactics(merc: Merc, step: String) -> bool:
	var id:= item_for(PROMOTE)
	if count(id) <= 0 or merc == null or merc.path == "":
		return false
	var done:= false
	match step:
		Paths.TECHNIQUE:
			done = Paths.reroll_technique(merc)
		Paths.CARD:
			done = Paths.reroll_cards(merc)
	if not done:
		return false
	spend(id)
	Sfx.play("reroll")
	return true



static func use_item(place: String) -> bool:
	var id:= item_for(place)
	if place == RECRUIT or count(id) <= 0 or reroll_block(place) != "":
		return false
	spend(id)
	reroll(place, Market.town())
	Sfx.play("reroll")
	return true



static func reroll(place: String, node: Dictionary) -> void:
	match place:
		TAVERN:
			reroll_tavern(node)
		SHOP:
			reroll_shop(node)
		DOJO:
			reroll_dojo(node)



# 酒場の顔ぶれを、名のある傭兵も含めて全部入れ替える。新しい顔ぶれにも、ふだんと同じ割合で別の名のある傭兵が来る
static func reroll_tavern(node: Dictionary) -> void:
	var before: Array = node.get("tavern", []).filter(func(slot): return slot["kind"] == Tavern.NOTABLE).map(func(slot): return slot.get("id", ""))
	# ほかの町にいる名のある傭兵とも、かぶらせない
	var taken: Array = before.duplicate()
	for row in Run.map.get("rows", []):
		for one in row:
			if String(one.get("notable", "")) != "":
				taken.append(one["notable"])
	node["notable_skip"] = before
	node["name_skip"] = node.get("tavern", []).map(func(slot): return slot.get("pack", {}).get("name", ""))
	Tavern.stock(node, Run.act, taken)
	node["tavern"] = Tavern.roll(node, Run.act)
	node.erase("notable_skip")
	node.erase("name_skip")
	for slot in node["tavern"]:
		if slot["kind"] == Tavern.NOTABLE:
			Records.note_notable(slot["id"], "met")
		elif slot["kind"] == Tavern.FRIEND:
			Run.friends_seen.append(slot["key"])




static func reroll_shop(node: Dictionary) -> void:
	var premium = node.get("premium", "")
	var had_license: bool = node.get("license", false) and Supplies.LICENSE in node.get(Market.SHELF[Market.SUPPLY], [])
	var relic: String = node.get("old_relic", "")
	var relic_kept: bool = relic != "" and (relic in node.get(Market.SHELF[Market.GEAR], []) or relic in node.get(Market.SHELF[Market.SUPPLY], []))
	node.erase("old_relic")

	var master: String = node.get("masterwork", "")
	var master_kept: bool = master != "" and master in node.get(Market.SHELF[Market.GEAR], [])
	node.erase("masterwork")
	Market.stock_town(node, Run.act)
	if node.has("masterwork"):
		node[Market.SHELF[Market.GEAR]].erase(node["masterwork"])
		node.erase("masterwork")
	if master_kept:
		node[Market.SHELF[Market.GEAR]].append(master)
		node["masterwork"] = master
	if premium != "":
		node["premium"] = premium

	if node.has("old_relic"):
		for kind in [Market.GEAR, Market.SUPPLY]:
			node[Market.SHELF[kind]].erase(node["old_relic"])
		node.erase("old_relic")
	if relic_kept:
		node[Market.SHELF[Market.GEAR if Equipment.ITEMS.has(relic) else Market.SUPPLY]].append(relic)
		node["old_relic"] = relic
	node["license"] = false
	if had_license:
		Market.stock_license(node)
	if node.has("trade"):
		var good: String = node["trade"].get("good", "")
		if Trade.GOODS.has(good):
			var pool: Array = Trade.GOODS[good]["wants"].duplicate()
			pool.shuffle()
			var wants:= {}
			for want in pool.slice(0, 1 + randi() % 2):
				wants[want] = Trade.WANT_RATES.pick_random()
			node["trade"]["wants"] = wants
			Trade.roll_rates(node)



static func reroll_dojo(node: Dictionary) -> void:
	var state:= Lessons.dojo(node)
	var now: Array = state.get("cards", []).filter(func(id): return id != "")
	var cards: Array = Lessons.roll(Lessons.DOJO_SIZE, "", now)
	if cards.size() < Lessons.DOJO_SIZE:
		cards = Lessons.roll(Lessons.DOJO_SIZE)
	state["cards"] = cards



# 新しい画面：町の酒場で募兵の触れ書きを使う。候補を入れ替え、新しい候補にはみな良い素質を付ける
static func use_muster_at_tavern() -> bool:
	var id:= item_for(RECRUIT)
	var node:= Market.town()
	if count(id) <= 0 or node.is_empty():
		return false
	spend(id)
	reroll_tavern(node)
	for slot in node.get("tavern", []):
		if slot is Dictionary and not slot.is_empty() and slot.get("kind", "") == Tavern.ACE and slot.has("pack"):
			var merc:= SaveGame.unpack_merc(slot["pack"])
			if Traits.enabled and not merc.traits.any(func(t): return Traits.TRAITS.has(t) and Traits.TRAITS[t]["good"]):
				var pool: Array = Traits.TRAITS.keys().filter(func(t): return Traits.TRAITS[t]["good"] and Traits.fits(t, merc.traits))
				if not pool.is_empty():
					merc.set_traits(merc.traits + [pool.pick_random()])
					slot["pack"] = SaveGame.pack_merc(merc)
	Sfx.play("reroll")
	return true


static func good_recruit(taken: Array) -> Merc:
	var merc: Merc
	for attempt in 40:
		merc = MercTypes.make_recruit(taken)
		if not Traits.enabled or merc.traits.any(func(id): return Traits.TRAITS.has(id) and Traits.TRAITS[id]["good"]):
			return merc

	var pool: Array = Traits.TRAITS.keys().filter(func(id): return Traits.TRAITS[id]["good"] and Traits.fits(id, merc.traits))
	if not pool.is_empty():
		merc.set_traits(merc.traits + [pool.pick_random()])
	return merc



static func has_good_trait(merc: Merc) -> bool:
	return merc.traits.any(func(id): return Traits.TRAITS.has(id) and Traits.TRAITS[id]["good"])





static func use_line(id: String) -> String:
	return L.t("consumable.use_line", { "place": place_name(use_place(id)) })



static func chip(id: String, size: int = 20) -> Control:
	var lines: PackedStringArray = [text(id), use_line(id), L.t("consumable.chip.price", { "price": town_price(id) })]

	if not circulates(id):
		lines = [text(id), L.t("consumable.chip.stone_price", { "price": town_price(id) })]
	if flavor(id) != "":
		lines.append(L.t("item.quoted", { "text": flavor(id) }))
	return Icons.chip(id, L.t("consumable.chip.title", { "grade": Grades.grade_name(Grades.COMMON), "name": item_name(id) }), "\n".join(lines), size,
		Grades.SHAPES[Grades.COMMON], COLOR)



static func row(size: int = 24) -> HBoxContainer:
	var flow:= HBoxContainer.new()
	flow.name = "ItemRow"

	flow.add_theme_constant_override("separation", 6)
	fill_row(flow, size)
	return flow


static func fill_row(flow: BoxContainer, size: int = 24) -> void:
	for child in flow.get_children():
		flow.remove_child(child)
		child.queue_free()
	for stack in stacks():
		var icon:= chip(stack[0], size)
		icon.name = stack[0]
		if stack[1] > 1:
			var badge:= Label.new()
			badge.name = "CountBadge"
			badge.text = "×%d" % stack[1]
			badge.add_theme_font_size_override("font_size", UI.fs(maxi(roundi(size * 0.5), 10)))
			badge.add_theme_color_override("font_color", COLOR.lightened(0.3))
			badge.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03))
			badge.add_theme_constant_override("outline_size", 4)
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			badge.position = Vector2(size * 0.45, size * 0.5)
			icon.add_child(badge)
		flow.add_child(icon)
	flow.visible = not Run.consumables.is_empty()



static func codex_entries() -> Array:
	var entries:= []
	for id in ITEMS:

		if not circulates(id):
			entries.append({ "id": id, "name": item_name(id), "summary": L.t("consumable.codex.stone_summary"),
				"plain": L.t("consumable.codex.stone_plain", { "text": text(id), "a": STONE_PRICES[1], "b": STONE_PRICES[2], "flavor": "\n\n" + L.t("item.quoted", { "text": flavor(id) }) if flavor(id) != "" else "" }) })
			continue
		var towns: PackedStringArray = []
		for good in ITEMS[id]["towns"]:
			towns.append(Trade.home_town(good))
		entries.append({ "id": id, "name": item_name(id),
			"summary": L.t("consumable.codex.summary", { "place": place_name(use_place(id)), "price": list_price(id) }),
			"plain": L.t("consumable.codex.plain", { "text": text(id), "use": use_line(id), "towns": L.t("fitting.sep.dot").join(towns), "price": town_price(id),
				"flavor": "\n\n" + L.t("item.quoted", { "text": flavor(id) }) if flavor(id) != "" else "" }) })
	return entries
