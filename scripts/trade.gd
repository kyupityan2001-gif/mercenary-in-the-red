class_name Trade
extends RefCounted













const BUY:= "buy"
const DROP:= "drop"



const GOODS:= {
	"tr_salt": { "name": "trade.tr_salt.name", "price": 20, "town": "trade.tr_salt.town", "wants": ["tr_wheat", "tr_fur", "tr_ale"],
		"text": "trade.tr_salt.text" },
	"tr_wheat": { "name": "trade.tr_wheat.name", "price": 20, "town": "trade.tr_wheat.town", "wants": ["tr_salt", "tr_scrap", "tr_cloth"],
		"text": "trade.tr_wheat.text" },
	"tr_fur": { "name": "trade.tr_fur.name", "price": 30, "town": "trade.tr_fur.town", "wants": ["tr_salt", "tr_ale", "tr_scrap"],
		"text": "trade.tr_fur.text" },
	"tr_scrap": { "name": "trade.tr_scrap.name", "price": 25, "town": "trade.tr_scrap.town", "wants": ["tr_ale", "tr_wheat", "tr_herb"],
		"text": "trade.tr_scrap.text" },
	"tr_ale": { "name": "trade.tr_ale.name", "price": 30, "town": "trade.tr_ale.town", "wants": ["tr_wheat", "tr_cloth", "tr_herb"],
		"text": "trade.tr_ale.text" },
	"tr_herb": { "name": "trade.tr_herb.name", "price": 35, "town": "trade.tr_herb.town", "wants": ["tr_cloth", "tr_scrap", "tr_salt"],
		"text": "trade.tr_herb.text" },
	"tr_cloth": { "name": "trade.tr_cloth.name", "price": 40, "town": "trade.tr_cloth.town", "wants": ["tr_fur", "tr_salt", "tr_ale"],
		"text": "trade.tr_cloth.text" },
}

const WANT_RATES:= [150, 175, 200]


const RATE_SPREAD:= 25

const RATE_STEP:= 5

const LATER_MAP_PERCENT:= 110

const CARGO_LIMIT:= 6

const CAMP_PERCENT:= 60

const FACTION_DROPS:= {
	"beast": ["tr_fur"],
	"human": ["tr_wheat", "tr_scrap"],
	"bandit": ["tr_ale", "tr_salt"],
	"north": ["tr_cloth", "tr_ale"],
	"greenskin": ["tr_scrap"],
	"cult": ["tr_herb"],
}

const BOOK:= "trade"

const COLOR:= Color(0.55, 0.85, 0.75)

const MEDAL_PROFIT:= 300


static var drops_enabled:= true



static func is_trade(id: String) -> bool:
	return GOODS.has(id)


static func good_name(id: String) -> String:

	if id == Quests.PARCEL:
		return L.t("trade.parcel")
	return L.t(GOODS.get(id, {}).get("name", ""))


static func base_price(id: String) -> int:
	return Run.quick_cost(int(GOODS.get(id, {}).get("price", 0)))


static func text(id: String) -> String:
	return L.t(GOODS.get(id, {}).get("text", ""))



static func home_town(id: String) -> String:
	return L.t(GOODS.get(id, {}).get("town", ""))



static func shown_town(text: String) -> String:
	for id in GOODS:
		var key: String = GOODS[id]["town"]
		for code in L.LANGS:
			if text != "" and L.text_in(code, key) == text:
				return L.t(key)
	return text



static func buyer_towns(id: String) -> PackedStringArray:
	var names: PackedStringArray = []
	for other in GOODS:
		if id in GOODS[other]["wants"]:
			names.append(L.t(GOODS[other]["town"]))
	return names





# 買う前に分かるように：この交易品を高く買う町。今の地図のこの先にあれば「Nマス先」も添える
static func buyer_line(id: String) -> String:
	var names: PackedStringArray = []
	var nearest:= -1
	if not Run.map.is_empty() and Run.map.has("rows"):
		var here: int = int(Run.map_pos[0]) if Run.map_pos.size() > 0 else -1
		for row in Run.map["rows"]:
			for node in row:
				if node.get("kind", "") != WorldMap.TOWN or not wants_of(node).has(id):
					continue
				var steps: int = int(node.get("row", 0)) - here
				if steps > 0:
					if town_name(node) not in names:
						names.append(town_name(node))
					nearest = steps if nearest < 0 else mini(nearest, steps)
	if names.is_empty():
		return L.t("trade.buyer_line", { "towns": L.t("fitting.sep.dot").join(buyer_towns(id)) })
	return L.t("trade.buyer_line", { "towns": L.t("fitting.sep.dot").join(names) }) + L.t("trade.buyer_ahead", { "n": nearest })


static func stock(node: Dictionary, taken: Array = []) -> void:
	var free: Array = GOODS.keys().filter(func(id): return id not in taken)
	var good: String = (free if not free.is_empty() else GOODS.keys()).pick_random()
	var pool: Array = GOODS[good]["wants"].duplicate()
	pool.shuffle()
	var wants:= {}
	for id in pool.slice(0, 1 + randi() % 2):
		wants[id] = WANT_RATES.pick_random()
	node["trade"] = { "good": good, "wants": wants }
	roll_rates(node)



static func ensure(node: Dictionary) -> void:
	if node.get("kind", "") == WorldMap.TOWN and not node.has("trade"):
		stock(node)
	elif node.has("trade") and not node["trade"].has("rates"):
		roll_rates(node)



static func roll_rates(node: Dictionary) -> void:
	var trade: Dictionary = node["trade"]
	var rates:= {}
	var steps: int = RATE_SPREAD / RATE_STEP
	for id in GOODS:
		if trade.get("wants", {}).has(id):
			continue
		var top: int = 0 if id == trade.get("good", "") else steps
		rates[id] = 100 + RATE_STEP * randi_range(-steps, top)
	trade["rates"] = rates



static func rate_of(node: Dictionary, id: String) -> int:
	var trade: Dictionary = node.get("trade", {})
	if trade.get("wants", {}).has(id):
		return int(trade["wants"][id])
	return int(trade.get("rates", {}).get(id, 100))



static func price_range(id: String) -> Array:
	var base:= base_price(id)
	return [(base * (100 - RATE_SPREAD) + 50) / 100, (base * (100 + RATE_SPREAD) + 50) / 100]



static func range_text(id: String) -> String:
	var span:= price_range(id)
	return L.t("trade.range", { "low": span[0], "high": span[1] })



static func stock_map(map: Dictionary) -> void:
	var taken:= []
	for nodes in map.get("rows", []):
		for node in nodes:
			if node.get("kind", "") == WorldMap.TOWN:
				stock(node, taken)
				taken.append(node["trade"]["good"])



static func town_name(node: Dictionary) -> String:
	var good: String = node.get("trade", {}).get("good", "")
	return home_town(good) if good != "" else WorldMap.kind_name(WorldMap.TOWN)



static func local_good(node: Dictionary) -> String:
	return node.get("trade", {}).get("good", "")



static func wants_of(node: Dictionary) -> Dictionary:
	return node.get("trade", {}).get("wants", {})



static func preview_lines(node: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	if local_good(node) == "":
		return lines
	lines.append(L.t("trade.preview.cheap", { "name": good_name(local_good(node)), "price": base_price(local_good(node)) }))
	var wanted: PackedStringArray = []
	for id in wants_of(node):
		wanted.append(L.t("trade.preview.rate", { "name": good_name(id), "rate": rate_text(int(wants_of(node)[id])) }))
	if not wanted.is_empty():
		lines.append(L.t("trade.preview.dear", { "names": L.t("fitting.sep.dot").join(wanted) }))
	return lines



static func rate_text(percent: int) -> String:
	return ("%.2f" % (percent / 100.0)).trim_suffix("0").trim_suffix(".0") if percent % 100 != 0 else str(percent / 100)





static func buy_price(node: Dictionary = {}) -> int:
	if node.is_empty():
		node = Market.town()
	var id:= local_good(node)
	if id == "":
		return 0
	var price: int = base_price(id) * (100 + int(node.get("markup", 0))) / 100
	return Run.with_credit(Run.shop_markup(price))



static func sell_percent(entry: Dictionary) -> int:
	if not Market.in_town():
		return CAMP_PERCENT
	var node:= Market.town()
	var percent: int = rate_of(node, entry.get("id", ""))
	if int(entry.get("act", Run.act)) < Run.act:
		percent = maxi(percent, LATER_MAP_PERCENT)
	return percent



static func sell_price(entry: Dictionary) -> int:
	var price: int = (base_price(entry.get("id", "")) * sell_percent(entry) + 50) / 100
	if Market.in_town():

		var bonus:= Market.town_sell_bonus()
		if bonus > 0:
			price = price * (100 + bonus) / 100
		price = price * (100 - mini(Run.town_markup(), 100)) / 100
	return Run.sell_cut(price)



static func price_note(entry: Dictionary) -> String:
	var note:= _price_note(entry)

	if Market.in_town() and Market.town_sell_bonus() > 0:
		var bonus_line:= L.t("trade.note.sell_bonus", { "n": Market.town_sell_bonus() })
		note = bonus_line if note == "" else note + "\n" \
		+bonus_line
	return note


static func _price_note(entry: Dictionary) -> String:
	if not Market.in_town():
		return L.t("trade.note.camp", { "part": Equipment._tenths(CAMP_PERCENT) })
	var node:= Market.town()
	var wanted: int = int(wants_of(node).get(entry.get("id", ""), 0))
	var later: bool = int(entry.get("act", Run.act)) < Run.act
	if wanted > 0 and wanted >= LATER_MAP_PERCENT:
		return L.t("trade.note.wanted", { "rate": rate_text(wanted) })
	if later:
		if rate_of(node, entry.get("id", "")) < LATER_MAP_PERCENT:
			return L.t("trade.note.later", { "n": LATER_MAP_PERCENT - 100 })
	var rate:= rate_of(node, entry.get("id", ""))
	if rate != 100:
		return L.t("trade.note.rate", { "rate": rate_text(rate) })
	return ""



static func price_short(entry: Dictionary) -> String:
	if not Market.in_town():
		return ""
	var node:= Market.town()
	var wanted: int = int(wants_of(node).get(entry.get("id", ""), 0))
	if wanted > 0 and wanted >= LATER_MAP_PERCENT:
		return L.t("trade.short.wanted", { "rate": rate_text(wanted) })
	if int(entry.get("act", Run.act)) < Run.act and rate_of(node, entry.get("id", "")) < LATER_MAP_PERCENT:
		return L.t("trade.short.later", { "n": LATER_MAP_PERCENT - 100 })
	var rate:= rate_of(node, entry.get("id", ""))
	if rate > 100:
		return L.t("trade.short.rate", { "rate": rate_text(rate) })
	return ""



static func origin_line(entry: Dictionary) -> String:
	return L.t("trade.origin.dropped" if entry.get("how", BUY) == DROP else "trade.origin.bought", { "map": WorldMap.act_name(int(entry.get("act", 0))) })





static func capacity() -> int:
	return CARGO_LIMIT + Supplies.stat("cargo_room")


static func room() -> int:
	return capacity() - used()



static func used() -> int:
	return Run.cargo.size() + Quests.parcel_slots() + DragonEgg.cargo_slots()



static func buy_block() -> String:
	var node:= Market.town()
	if local_good(node) == "":
		return L.t("trade.block.none")
	if Vows.active("no_buy"):
		return L.t("trade.block.vow")
	if room() <= 0:
		return L.t("trade.block.full", { "now": used(), "of": capacity() })
	if not Run.can_afford(buy_price(node)):
		return L.t("trade.block.gold")
	return ""



static func buy() -> bool:
	if buy_block() != "":
		return false
	var node:= Market.town()
	var price:= buy_price(node)
	Run.spend(BOOK, price)
	Run.cargo.append({ "id": local_good(node), "act": Run.act, "how": BUY })
	Records.note_fitting(local_good(node))
	Sfx.play("buy")
	return true



static func sell(index: int) -> bool:
	if index < 0 or index >= Run.cargo.size():
		return false
	var entry: Dictionary = Run.cargo[index]
	var price:= sell_price(entry)
	Run.cargo.remove_at(index)
	Tally.note_sale(good_name(entry["id"]), price)
	Run.earn(BOOK, price)
	Sfx.play("sell")
	return true



static func sell_all() -> int:
	var count:= Run.cargo.size()
	while not Run.cargo.is_empty():
		sell(0)
	return count



static func worth() -> int:
	return Run.cargo.reduce(func(sum, entry): return sum + sell_price(entry), 0)



static func gain_drop(id: String, from_text: String = "") -> String:
	var entry:= { "id": id, "act": Run.act, "how": DROP }
	Records.note_fitting(id)
	var tail:= L.t("trade.gain.from", { "from": from_text }) if from_text != "" else ""
	if room() <= 0:
		Run.cargo_waiting.append(entry)
		return L.t("trade.gain.full", { "name": good_name(id), "from": tail })
	Run.cargo.append(entry)
	return L.t("trade.gain", { "name": good_name(id), "from": tail })



static func settle_waiting(replace: int) -> void:
	if Run.cargo_waiting.is_empty():
		return
	var entry: Dictionary = Run.cargo_waiting.pop_front()
	if replace >= 0 and replace < Run.cargo.size():
		Run.cargo[replace] = entry
	elif replace >= 0 and room() > 0:
		Run.cargo.append(entry)




static func settle_waiting_sell(replace: int) -> void:
	if Run.cargo_waiting.is_empty():
		return
	var entry: Dictionary = Run.cargo_waiting.pop_front()
	var sold: Dictionary = entry
	if replace >= 0 and replace < Run.cargo.size():
		sold = Run.cargo[replace]
		Run.cargo[replace] = entry
	var price:= sell_price(sold)
	Tally.note_sale(good_name(sold["id"]), price)
	Run.earn(BOOK, price)
	Sfx.play("sell")



static func auto_settle() -> void:
	while not Run.cargo_waiting.is_empty():
		var entry: Dictionary = Run.cargo_waiting[0]
		if room() > 0:
			settle_waiting(Run.cargo.size())
			continue
		var cheapest:= 0
		for i in Run.cargo.size():
			if base_price(Run.cargo[i]["id"]) < base_price(Run.cargo[cheapest]["id"]):
				cheapest = i
		settle_waiting(cheapest if not Run.cargo.is_empty() and base_price(entry["id"]) > base_price(Run.cargo[cheapest]["id"]) else -1)



static func steal_one() -> Dictionary:

	var parcel:= Quests.steal_parcel()
	if not parcel.is_empty():
		return parcel
	if Run.cargo.is_empty():
		return {}
	var best:= 0
	for i in Run.cargo.size():
		if base_price(Run.cargo[i]["id"]) > base_price(Run.cargo[best]["id"]):
			best = i
	var entry: Dictionary = Run.cargo[best]
	Run.cargo.remove_at(best)
	return entry



static func profit() -> int:
	var page: Dictionary = Run.books.get("run", {})
	return int(page.get("in_" + BOOK, 0)) - int(page.get("out_" + BOOK, 0))



static func stacks() -> Array:
	var groups:= {}
	var order:= []
	for i in Run.cargo.size():
		var entry: Dictionary = Run.cargo[i]
		var key:= "%s/%d" % [entry["id"], int(entry.get("act", 0))]
		if not groups.has(key):
			groups[key] = [entry, 0, i]
			order.append(key)
		groups[key][1] += 1
	var result: Array = order.map(func(key): return groups[key])
	result.sort_custom(func(a, b): return base_price(a[0]["id"]) > base_price(b[0]["id"]))
	return result





static func chip(id: String, size: int = 20, entry: Dictionary = {}) -> Control:
	var lines: PackedStringArray = [L.t("trade.chip.home", { "town": home_town(id), "price": base_price(id) })]
	if not buyer_towns(id).is_empty():
		lines.append(L.t("trade.chip.buyers", { "towns": L.t("fitting.sep.dot").join(buyer_towns(id)) }))
	if not entry.is_empty():
		lines.append(origin_line(entry))

	lines.append(L.t("item.quoted", { "text": text(id) }))
	return Icons.chip(id, L.t("trade.chip.title", { "name": good_name(id) }), "\n".join(lines), size, Grades.SHAPES[Grades.COMMON], COLOR)



static func codex_entries() -> Array:
	var entries:= []
	for id in GOODS:
		var droppers: PackedStringArray = []
		for faction in FACTION_DROPS:
			if id in FACTION_DROPS[faction]:
				droppers.append(EnemyTypes.faction_name(faction, faction))
		entries.append({ "id": id, "name": good_name(id),
			"summary": L.t("trade.codex.summary", { "town": home_town(id), "price": base_price(id) }),
			"plain": L.t("trade.codex.plain", { "text": text(id), "town": home_town(id), "price": base_price(id), "buyers": L.t("fitting.sep.dot").join(buyer_towns(id)), "range": range_text(id),
				"spread": RATE_SPREAD, "droppers": L.t("fitting.sep.dot").join(droppers) if not droppers.is_empty() else L.t("trade.codex.none"), "limit": CARGO_LIMIT }) })
	return entries
