class_name Market
extends RefCounted

const Battle:= preload("res://scripts/battle.gd")








const GEAR:= "gear"
const FITTING:= "fitting"
const SUPPLY:= "supply"

const GOODS:= "goods"

const CONSUMABLE:= "consumable"
const KINDS:= [GEAR, FITTING, SUPPLY]
const KIND_NAMES:= { GEAR: "market.kind.gear", FITTING: "market.kind.fitting", SUPPLY: "market.kind.supply" }

const SHELF:= { GEAR: "shop", FITTING: "fit_shop", SUPPLY: "supply_shop" }

const STOCK:= { GEAR: 5, FITTING: 5, SUPPLY: 4 }



const GRADE_ODDS:= [[40, 30, 27, 3], [25, 25, 44, 6], [15, 20, 55, 10], [15, 20, 55, 10]]
const GRADES:= [Grades.COMMON, Grades.GOOD, Grades.FINE, Grades.RARE]

const BUY_PRICES:= {


	GEAR: { Grades.COMMON: 35, Grades.GOOD: 50, Grades.FINE: 70, Grades.RARE: 375, Grades.MASTER: 600, Grades.RELIC: 600 },
	FITTING: { Grades.COMMON: 35, Grades.GOOD: 50, Grades.FINE: 70, Grades.RARE: 375, Grades.MASTER: 600, Grades.RELIC: 600 },
	SUPPLY: { Grades.COMMON: 80, Grades.GOOD: 110, Grades.FINE: 140, Grades.RARE: 360, Grades.MASTER: 600, Grades.RELIC: 600 },
}

const SALE_COUNT:= 3
const SALE_PERCENT:= 40

const CAMP_SELL_PERCENT:= 60
const PREMIUM_PERCENT:= 150


const PREMIUMS:= {
	"weapon": { "name": "market.premium.weapon.name", "icon": "sword" },
	"armor": { "name": "market.premium.armor.name", "icon": "armor" },
	"beast": { "name": "market.premium.beast.name", "icon": "fang" },
	"human": { "name": "market.premium.human.name", "icon": "whetstone" },
	"monster": { "name": "market.premium.monster.name", "icon": "bone_dust" },
	"fine": { "name": "market.premium.fine.name", "icon": "grade_fine" },
}

const BEAST_MATERIALS:= ["fang", "thick_hide", "bear_pelt", "eagle_feather", "spider_silk", "stag_antler", "bear_fat"]
const MONSTER_MATERIALS:= ["orc_warpaint", "goblin_dart", "troll_blood", "bone_dust", "barrow_silver", "strange_potion", "old_charm"]



static func grade_of(kind: String, id: String) -> String:
	match kind:
		GEAR:
			return Grades.of_item(id)
		FITTING:
			return Grades.of_fitting(id)
		GOODS:
			return Goods.grade_of(id)
		CONSUMABLE:
			return Grades.COMMON
	return Grades.of_supply(id)



static func kind_name(kind: String) -> String:
	return L.t(KIND_NAMES.get(kind, ""))


static func premium_name(premium: String) -> String:
	return L.t(PREMIUMS.get(premium, {}).get("name", ""))


static func name_of(kind: String, id: String) -> String:
	match kind:
		GEAR:
			return Equipment.item_name(id)
		FITTING:
			return Fittings.fitting_name(id)
		GOODS:
			return Goods.good_name(id)
		CONSUMABLE:
			return Consumables.item_name(id)
	return Supplies.supply_name(id)



static func text_of(kind: String, id: String) -> String:
	match kind:
		GEAR:
			return Equipment.describe(id)
		FITTING:
			return Fittings.fitting_text(id)
		GOODS:
			return L.t("market.text.goods", { "text": Goods.text(id) })
		CONSUMABLE:
			return L.t("market.text.consumable", { "text": Consumables.text(id), "use": Consumables.use_line(id) })
	return Supplies.text_of(id)





static func stock_town(node: Dictionary, act: int, taken: Array = []) -> void:
	var odds: Array = GRADE_ODDS[clampi(act, 0, GRADE_ODDS.size() - 1)]
	for kind in KINDS:
		var shelf:= []
		for attempt in 60:
			if shelf.size() >= STOCK[kind]:
				break
			var id:= _roll(kind, _roll_grade(odds))
			if id != "" and id not in shelf:
				shelf.append(id)

		if kind == SUPPLY:
			while shelf.size() < STOCK[kind]:
				shelf.append("")
				var spare:= _roll(FITTING, _roll_grade(odds))
				if spare != "":
					node[SHELF[FITTING]].append(spare)
		node[SHELF[kind]] = shelf

	var fewer: int = Origins.stat(Run.origin, "town_fewer", 0)
	for n in fewer:
		var kind: String = KINDS.pick_random()
		var shelf_now: Array = node[SHELF[kind]]
		var filled: Array = range(shelf_now.size()).filter(func(i): return shelf_now[i] != "")
		if not filled.is_empty():
			shelf_now[filled.pick_random()] = ""
	node["sales"] = _roll_sales(node)
	_place_old_relic(node)

	_place_masterwork(node, act, taken)
	var free: Array = PREMIUMS.keys().filter(func(id): return id not in taken)
	node["premium"] = (free if not free.is_empty() else PREMIUMS.keys()).pick_random()


static func _roll_grade(odds: Array) -> String:
	var roll:= randi() % 100
	for i in odds.size():
		roll -= odds[i]
		if roll < 0:
			return GRADES[i]
	return GRADES[0]



static func _roll(kind: String, grade: String) -> String:
	for step in range(GRADES.find(grade), -1, -1):
		var pool:= candidates(kind, GRADES[step])
		if not pool.is_empty():
			return pool.pick_random()
	return ""






static func candidates(kind: String, grade: String) -> Array:
	var pool:= []
	match kind:
		GEAR:
			for id in Equipment.ITEMS:
				var item: Dictionary = Equipment.ITEMS[id]
				if item.get("unique", false) or Grades.of_item(id) != grade or item["quality"] == Equipment.MASTERWORK:
					continue
				if item["quality"] == Equipment.RELIC and id not in Records.unlocked_relics():
					continue

				if not Equipment.circulates(id):
					continue

				if Equipment.line_closed(id):
					continue
				pool.append(id)
		FITTING:
			for id in Fittings.FITTINGS:
				if Fittings.grade_of(id) == grade and Fittings.circulates(id) and id not in Fittings.MID_DROPS:
					pool.append(id)
		SUPPLY:
			for id in Supplies.SUPPLIES:
				var rarity: String = Supplies.SUPPLIES[id]["rarity"]

				if rarity in [Supplies.START, Supplies.BOSS, Supplies.GUILD, Supplies.OLD, Supplies.DUEL, Supplies.CURSE, Supplies.BARROW, Supplies.ORIGIN] or Grades.of_supply(id) != grade:
					continue
				if id in Run.supplies or not Records.supply_open(id) or id == Supplies.WRIT or not Supplies.path_ok(id):
					continue
				pool.append(id)
	return pool



static func _roll_sales(node: Dictionary) -> Array:
	var sales:= []
	var kinds: Array = KINDS.duplicate()
	kinds.shuffle()
	for kind in kinds:
		var spots:= []
		for i in node[SHELF[kind]].size():
			if node[SHELF[kind]][i] != "":
				spots.append(i)
		if not spots.is_empty() and sales.size() < SALE_COUNT:
			sales.append([kind, spots.pick_random()])
	var rest:= []
	for kind in KINDS:
		for i in node[SHELF[kind]].size():
			if node[SHELF[kind]][i] != "" and not [kind, i] in sales:
				rest.append([kind, i])
	rest.shuffle()
	while sales.size() < SALE_COUNT and not rest.is_empty():
		sales.append(rest.pop_back())
	return sales



static func _place_old_relic(node: Dictionary) -> void:
	var gear: Array = Equipment.old_gear()
	var supplies: Array = Supplies.old_pool()
	if gear.is_empty() and supplies.is_empty():
		return
	if randi() % 100 >= Supplies.OLD_TOWN_CHANCE:
		return
	var id: String = (gear + supplies).pick_random()
	if id in gear:
		node[SHELF[GEAR]].append(id)
	else:
		node[SHELF[SUPPLY]].append(id)
	node["old_relic"] = id




const MASTERWORK_TOWN_CHANCE:= 8



static func _place_masterwork(node: Dictionary, act: int, _taken: Array) -> void:
	if act < 1 or randi() % 100 >= MASTERWORK_TOWN_CHANCE:
		return
	var id:= Equipment.roll_unheld_masterwork(Battle.party, masterwork_seen)
	if id == "":
		return
	node[SHELF[GEAR]].append(id)
	node["masterwork"] = id
	masterwork_seen.append(id)



static var masterwork_seen: Array = []



static func junk_price(node: Dictionary = {}) -> int:
	if node.is_empty():
		node = town()
	var price: int = Omens.JUNK_PRICE * (100 - mini(discount(SUPPLY), 100)) * (100 + int(node.get("markup", 0))) / 10000
	price = price * Origins.stat(Run.origin, "buy_percent", 100) / 100

	price = price * (100 + Supplies.stat("shop_markup_percent")) / 100
	return Run.with_credit(Run.quick_cost(Run.shop_markup(price)))



static func buy_junk() -> String:
	var node:= town()
	if node.is_empty() or not Omens.has_junk(node) or Vows.active("no_buy"):
		return ""
	var price:= junk_price(node)
	if not Run.can_afford(price):
		return ""
	Run.spend("shop", price)
	node["junk_sold"] = true
	Sfx.play("buy")
	return Omens.gain("shop")



static func head_price() -> int:
	return int(Supplies.SUPPLIES["enemy_head"]["head_price"])



static func sell_head() -> int:
	if not Supplies.has("enemy_head") or town().is_empty():
		return 0
	var price:= head_price()
	Run.earn("head", price)
	Supplies.give_up("enemy_head")
	return price




static func place_license(map: Dictionary) -> void:
	for nodes in map.get("rows", []):
		for node in nodes:
			if node.get("kind", "") == WorldMap.TOWN:
				stock_license(node)



static func stock_license(node: Dictionary) -> void:
	if node.get("license", false) or not node.has(SHELF[SUPPLY]):
		return
	node[SHELF[SUPPLY]].append(Supplies.LICENSE)
	node["license"] = true



static func sells_license(node: Dictionary) -> bool:
	return Supplies.LICENSE in node.get(SHELF[SUPPLY], []) and Supplies.license_open()




static func enter_town(node: Dictionary) -> void:
	stock_license(node)

	Trade.ensure(node)

	Consumables.ensure(node)

	Pouch.ensure(node)
	var shelf: Array = node.get(SHELF[SUPPLY], [])
	for i in shelf.size():
		if shelf[i] == Supplies.LICENSE:
			if not Supplies.license_open():
				shelf[i] = ""
		elif shelf[i] != "" and shelf[i] in Run.supplies:
			shelf[i] = ""

	Tavern.enter(node)

	Bounties.post(node)

	node["tavern_first"] = true

	Lessons.dojo(node)

	Surrender.redeem()

	FactionSpoils.redeem()

	Relics.on_enter_town(node)

	benno_in_town(node)




static var benno_last:= {}





static func benno_in_town(node: Dictionary) -> void:
	if node.get("benno_done", false):
		return
	var thief: Merc = null
	for merc in Battle.party:
		if merc != null and not merc.is_dead() and (Notables.stat(merc, "town_free_item") > 0 or Notables.stat(merc, "town_gold_loss_percent") > 0):
			thief = merc
			break
	if thief == null:
		return
	node["benno_done"] = true
	benno_last = { "lost": 0, "took": [] }
	var lines: PackedStringArray = []
	var loss_percent:= Notables.stat(thief, "town_gold_loss_percent")
	if loss_percent > 0 and Run.gold > 0:
		var lost: int = maxi(Run.gold * loss_percent / 100, 1)
		Run.spend("other", lost)
		benno_last["lost"] = lost
		lines.append(L.t("n410.benno.town_loss", { "name": thief.called(), "gold": lost }))
	for i in Notables.stat(thief, "town_free_item"):
		var pick_kind:= ""
		var pick_index:= -1
		var pick_price:= 0
		for kind in KINDS:
			var goods: Array = node.get(SHELF[kind], [])
			for j in goods.size():
				var id: String = goods[j]
				if id == "" or (kind == SUPPLY and id == Supplies.LICENSE):
					continue
				var price:= list_price(kind, id)
				if pick_index < 0 or price < pick_price:
					pick_kind = kind
					pick_index = j
					pick_price = price
		if pick_index < 0:
			break
		var shelf_goods: Array = node[SHELF[pick_kind]]
		var got: String = shelf_goods[pick_index]
		match pick_kind:
			GEAR:
				Run.stash.append(got)
			FITTING:
				Run.fittings.append(got)
				Records.note_fitting(got)
			SUPPLY:
				Supplies.gain(got)
		shelf_goods[pick_index] = ""
		benno_last["took"].append([pick_kind, got])
		lines.append(L.t("n410.benno.town_take", { "name": thief.called(), "item": name_of(pick_kind, got) }))
	if not lines.is_empty():
		var note:= "\n".join(lines)
		Run.ransom_note = note if Run.ransom_note == "" else Run.ransom_note + "\n" + note





static func in_town() -> bool:
	return Run.place == "site" and not Run.map.is_empty() and WorldMap.current().get("kind", "") == WorldMap.TOWN



# 難しさ 19：町には鍛冶屋か修練場のどちらか一方しか無い。無い方を町ごとに決めて持つ（"dojo"・"smith"・""）
static func town_lacks(node: Dictionary) -> String:
	if node.get("kind", "") != WorldMap.TOWN or not Run.rule(19):
		return ""
	if not node.has("lacks"):
		node["lacks"] = ["dojo", "smith"].pick_random()
	return String(node["lacks"])


static func town_has(place: String, node: Dictionary = town()) -> bool:
	return town_lacks(node) != place


static func town() -> Dictionary:
	return WorldMap.current() if in_town() else {}



static func shelf(kind: String) -> Array:
	return shop_node().get(SHELF[kind], [])





const MERCHANT_MARK:= "merchant"

const MERCHANT_ODDS:= [[10, [15, 20, 55, 10]], [20, [10, 15, 60, 15]], [35, [5, 10, 60, 25]], [9999, [0, 5, 60, 35]]]



static func merchant_open() -> bool:
	return Run.endless_wave > 0 and Run.place == "camp" and Run.camp_state.get(MERCHANT_MARK, {}) is Dictionary \
		and not (Run.camp_state.get(MERCHANT_MARK, {}) as Dictionary).is_empty()



static func shop_node() -> Dictionary:
	if in_town():
		return town()
	return Run.camp_state[MERCHANT_MARK] if merchant_open() else {}



static func merchant_odds(wave: int) -> Array:
	for line in MERCHANT_ODDS:
		if wave <= int(line[0]):
			return line[1]
	return MERCHANT_ODDS[-1][1]



static func stock_merchant(wave: int) -> Dictionary:
	var node:= { SHELF[GEAR]: [], SHELF[FITTING]: [], SHELF[SUPPLY]: [], "wave": wave }
	var odds:= merchant_odds(wave)
	for kind in KINDS:
		var shelf_now:= []
		for attempt in 60:
			if shelf_now.size() >= STOCK[kind]:
				break
			var id:= _roll(kind, _roll_grade(odds))
			if id != "" and id not in shelf_now:
				shelf_now.append(id)
		node[SHELF[kind]] = shelf_now
	node["sales"] = _roll_sales(node)
	_place_masterwork(node, 3, [])
	return node


static func on_sale(node: Dictionary, kind: String, index: int) -> bool:
	return [kind, index] in node.get("sales", [])



static func list_price(kind: String, id: String) -> int:

	if kind == SUPPLY and id == Supplies.LICENSE:
		return Supplies.license_price()
	return BUY_PRICES[kind][grade_of(kind, id)]




static func buy_price(kind: String, index: int) -> int:
	var goods:= shelf(kind)
	if index < 0 or index >= goods.size() or goods[index] == "":
		return 0
	var price: int = list_price(kind, goods[index])
	if on_sale(shop_node(), kind, index):
		price = price * (100 - SALE_PERCENT) / 100
	price = price * (100 - mini(discount(kind), 100)) * (100 + Run.town_markup()) / 10000

	price = price * Origins.stat(Run.origin, "buy_percent", 100) / 100
	price = Daily.haggled(price, kind, goods[index])
	price = Run.shop_markup(price)
	# 組合の許し状は、クイックモードでも 300 のまま
	if goods[index] != Supplies.LICENSE:
		price = Run.quick_cost(price, 0 if kind == SUPPLY else sell_price(kind, goods[index]))
	return Run.with_credit(price)



static func discount(kind: String) -> int:

	return Supplies.stat("shop_discount") + (Supplies.stat("gear_discount") if kind == GEAR else 0) + Notables.party_stat(Battle.party, "shop_discount") + glib_discount()



static func glib_discount() -> int:
	var best:= 0
	for merc in Battle.party:
		if not merc.is_dead():
			best = maxi(best, merc.perk_stat("shop_discount"))
	return best



static func buy(kind: String, index: int) -> bool:
	var goods:= shelf(kind)
	if Vows.active("no_buy") or index < 0 or index >= goods.size() or goods[index] == "":
		return false

	if goods[index] == Supplies.LICENSE and not Supplies.license_open():
		return false
	var price:= buy_price(kind, index)
	if not Run.can_afford(price):
		return false
	var id: String = goods[index]
	Run.spend("shop", price)
	match kind:
		GEAR:
			Run.stash.append(id)
		FITTING:
			Run.fittings.append(id)
			Records.note_fitting(id)
		SUPPLY:
			Supplies.gain(id)
	goods[index] = ""

	Sfx.play("buy")
	return true




const PILFER_PER_TOWN:= 2

const WANTED_TOWNS:= 2

const PILFER_GRADES:= [Grades.COMMON, Grades.GOOD, Grades.FINE, Grades.RARE, Grades.MASTER]



static func pilfer_origin() -> bool:
	return Origins.stat(Run.origin, "pilfer") > 0



static func pilfer_tier() -> int:
	var best:= 0
	for merc in Battle.party:
		if not merc.is_dead() and merc.line() == Battle.ROGUE_LINE:
			best = maxi(best, merc.tier)
	return best



static func pilfer_cap() -> String:
	var tier:= pilfer_tier()
	return PILFER_GRADES[clampi(tier - 1, 0, PILFER_GRADES.size() - 1)] if tier > 0 else ""



static func pilfered() -> int:
	return int(town().get("pilfered", 0))



static func can_pilfer(kind: String, index: int) -> bool:

	if not pilfer_origin() or not in_town() or pilfered() >= PILFER_PER_TOWN or pilfer_cap() == "" or Vows.active("no_buy"):
		return false
	var goods:= shelf(kind)
	if index < 0 or index >= goods.size() or goods[index] == "":
		return false

	if kind == SUPPLY and goods[index] == Supplies.LICENSE:
		return false
	var grade:= grade_of(kind, goods[index])
	return Grades.ORDER.find(grade) >= 0 and Grades.ORDER.find(grade) <= Grades.ORDER.find(pilfer_cap())



static func pilfer_wanted_next() -> bool:
	return pilfered() >= 1



static func pilfer(kind: String, index: int) -> bool:
	if not can_pilfer(kind, index):
		return false
	var goods:= shelf(kind)
	var id: String = goods[index]
	match kind:
		GEAR:
			Run.stash.append(id)
		FITTING:
			Run.fittings.append(id)
			Records.note_fitting(id)
		SUPPLY:
			Supplies.gain(id)
	goods[index] = ""
	town()["pilfered"] = pilfered() + 1
	if pilfered() >= 2:
		Run.wanted_towns = WANTED_TOWNS
	Sfx.play("buy")
	return true





static func matches(premium: String, kind: String, id: String) -> bool:
	if kind == SUPPLY or kind == CONSUMABLE:
		return false

	if kind == GOODS:
		match premium:
			"beast", "monster", "human":
				return Goods.GOODS[id]["side"] == premium
			"fine":
				return Grades.ORDER.find(Goods.grade_of(id)) >= Grades.ORDER.find(Grades.FINE)
		return false
	match premium:
		"weapon":
			return kind == GEAR and Equipment.ITEMS[id]["slot"] != Equipment.ARMOR
		"armor":
			return kind == GEAR and Equipment.ITEMS[id]["slot"] == Equipment.ARMOR
		"beast":
			return kind == FITTING and id in BEAST_MATERIALS
		"monster":
			return kind == FITTING and id in MONSTER_MATERIALS
		"human":
			return kind == FITTING and id not in BEAST_MATERIALS and id not in MONSTER_MATERIALS
		"fine":
			return Grades.ORDER.find(grade_of(kind, id)) >= Grades.ORDER.find(Grades.FINE)
	return false



static func is_premium(kind: String, id: String) -> bool:
	return in_town() and matches(town().get("premium", ""), kind, id)



static func town_price(kind: String, id: String) -> int:
	if kind == GOODS:
		return Goods.town_price(id)
	if kind == CONSUMABLE:
		return Consumables.town_price(id)

	if kind == FITTING:
		return Grades.MATERIAL_SELL_PRICES[grade_of(kind, id)]
	return Grades.SELL_PRICES[grade_of(kind, id)]




static func sell_price(kind: String, id: String) -> int:
	if kind == CONSUMABLE:
		return Consumables.sell_price(id)
	var price:= town_price(kind, id)

	if not in_town() and not merchant_open():
		return Run.sell_cut((price * CAMP_SELL_PERCENT + 50) / 100)
	if is_premium(kind, id):
		price = price * PREMIUM_PERCENT / 100


	var sell_bonus:= town_sell_bonus()
	if sell_bonus > 0:
		price = price * (100 + sell_bonus) / 100
	return Run.sell_cut(price * (100 - mini(Run.town_markup(), 100)) / 100)




static func town_sell_bonus() -> int:
	return Equipment.party_stat("town_sell_percent") + Backgrounds.party_best("town_sell_percent")



static func preview_lines(node: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	if node.has("premium"):
		lines.append(L.t("market.preview.premium", { "name": premium_name(node["premium"]) }))

	lines.append_array(Trade.preview_lines(node))

	if Consumables.preview_line(node) != "":
		lines.append(Consumables.preview_line(node))
	var counts:= {}
	for sale in node.get("sales", []):
		counts[sale[0]] = counts.get(sale[0], 0) + 1
	var parts: PackedStringArray = []
	for kind in KINDS:
		if counts.has(kind):
			parts.append(L.t("market.preview.sale_part", { "kind": kind_name(kind), "n": counts[kind] }))
	if not parts.is_empty():
		lines.append(L.t("market.preview.sale", { "part": Equipment._tenths(SALE_PERCENT), "kinds": L.t("item.sep.list").join(parts) }))

	if Smithy.preview_line() != "":
		lines.append(Smithy.preview_line())

	if Omens.has_junk(node):
		lines.append(L.t("market.preview.junk", { "stir": Omens.stir() }))


	lines.append_array(Tavern.preview_lines(node))
	return lines
