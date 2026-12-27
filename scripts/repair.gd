class_name Repair

















const PRICE_BY_ACT:= [1, 2, 3, 3]

const CAMP_PERCENT:= 50


const AUTO_KEY:= "auto_repair"

const DUE_KEY:= "repair_due"



const PRICE_PER_ARMOR:= 1


static func unit() -> int:
	return PRICE_PER_ARMOR



static func price_for(amount: int) -> int:

	return Quests.town_price(maxi(amount, 0) * unit())



static func unit_text() -> String:

	if Origins.stat(Run.origin, "repair_half") > 0:
		return L.t("repair.unit_half", { "n": unit() })
	return L.t("repair.unit", { "n": unit() })



static func full_here() -> bool:
	return Run.place == "site" and WorldMap.current().get("kind", "") in [WorldMap.TOWN, WorldMap.REST]



static func price_of(merc: Merc, amount: int) -> int:
	var gear_part:= mini(amount, merc.worn_lost())
	var gear_price:= price_for(gear_part)
	if Equipment.stat(merc.armor_item, "repair_half") > 0:
		gear_price = (gear_price + 1) / 2
	return origin_half(gear_price + price_for(amount - gear_part))




static func origin_half(price: int) -> int:
	if Origins.stat(Run.origin, "repair_half") > 0:
		price = (price + 1) / 2
	var cut: int = mini(Supplies.stat("repair_discount"), 100)
	if cut > 0 and price > 0:
		price = (price * (100 - cut) + 99) / 100
	return price



static func camp_cap(merc: Merc) -> int:
	return (merc.max_armor() * CAMP_PERCENT + 99) / 100



static func room(merc: Merc, full: bool) -> int:
	if merc.is_dead():
		return 0
	var lost:= merc.lost_armor()
	if full:
		return lost
	return clampi(mini(camp_cap(merc) - merc.armor_mended, pool_left()), 0, lost)


# 野営で直せる量は、団でまとめて1回ぶん（着いたときの各自の「減っている装甲」と「最大装甲の50%」の少ない方の合計）。
# 前は傭兵ごとの上限だけで、削れた防具を無傷の傭兵に付け替えると、その傭兵の上限でまた直せた（何回でも直せた）
const POOL_KEY:= "repair_pool"


static func pool_left() -> int:
	if not Run.camp_state.has(POOL_KEY):
		var total:= 0
		for merc in load("res://scripts/battle.gd").party:
			if merc != null and not merc.is_dead():
				total += clampi(camp_cap(merc) - merc.armor_mended, 0, merc.lost_armor())
		Run.camp_state[POOL_KEY] = total
	return maxi(int(Run.camp_state[POOL_KEY]), 0)


static func use_pool(amount: int) -> void:
	Run.camp_state[POOL_KEY] = pool_left() - amount



static func block_reason() -> String:

	if Run.endless_wave > 0 and not Run.endless_rest:
		return L.t("endless.repair_block")
	if Vows.active("no_buy"):
		return L.t("repair.block.vow")
	return ""



static func budget(no_debt: bool = false) -> int:
	if no_debt or Vows.active("no_debt") or not Run.debt_enabled:
		return maxi(Run.gold, 0)
	return maxi(Run.gold + Run.debt_limit(), 0)



static func plan(mercs: Array, full: bool, money: int = -1) -> Array:
	var order: Array = mercs.filter(func(merc: Merc) -> bool: return room(merc, full) > 0)
	order.sort_custom(func(a: Merc, b: Merc) -> bool:
		return a.lost_armor() * maxi(b.max_armor(), 1) > b.lost_armor() * maxi(a.max_armor(), 1))
	var steps:= []
	var pool_used:= 0
	for merc: Merc in order:
		var amount:= room(merc, full)
		if not full:
			amount = mini(amount, pool_left() - pool_used)
		if amount <= 0:
			continue
		steps.append({ "merc": merc, "amount": amount, "price": price_of(merc, amount) })
		pool_used += amount
	if money < 0 or total(steps) <= money:
		return steps
	return share(steps, money)


# 金が足りないとき：1人につぎ込まず、減りの大きい者から順に 1ずつ、全員に配って直す（steps は減りの大きい順）
static func share(steps: Array, money: int) -> Array:
	var given: Array = steps.map(func(_step): return 0)
	var open: Array = range(steps.size())
	var left:= money
	while not open.is_empty():
		var low: int = open[0]
		for i in open:
			if int(given[i]) < int(given[low]):
				low = i
		var who: Merc = steps[low]["merc"]
		var more: int = price_of(who, int(given[low]) + 1) - price_of(who, int(given[low]))
		if more > left:
			open.erase(low)
			continue
		left -= more
		given[low] += 1
		if int(given[low]) >= int(steps[low]["amount"]):
			open.erase(low)
	var out:= []
	for i in steps.size():
		if int(given[i]) > 0:
			out.append({ "merc": steps[i]["merc"], "amount": int(given[i]), "price": price_of(steps[i]["merc"], int(given[i])) })
	return out



static func total(steps: Array) -> int:
	var sum:= 0
	for step in steps:
		sum += int(step["price"])
	return sum



static func needed(mercs: Array, full: bool) -> int:
	return total(plan(mercs, full))



static func affordable(mercs: Array, full: bool, no_debt: bool = false) -> Array:
	return plan(mercs, full, budget(no_debt))



static func repair(mercs: Array, full: bool = full_here(), no_debt: bool = false) -> int:
	if block_reason() != "":
		return 0
	var steps:= affordable(mercs, full, no_debt)
	var paid:= total(steps)
	if steps.is_empty():
		return 0
	Run.spend("repair", paid)
	for step in steps:
		var merc: Merc = step["merc"]
		merc.change_lost(-int(step["amount"]))
		# 戦闘の外では、今の装甲の数（ゲージ・表示に使う）も直したぶん戻す
		merc.armor = merc.armor_now()
		if not full:
			merc.armor_mended += int(step["amount"])
			use_pool(int(step["amount"]))
	return paid



static func note_stay(full: bool) -> void:
	Run.camp_state[DUE_KEY] = full



static func due() -> bool:
	return Run.camp_state.has(DUE_KEY)




static func auto_depart(mercs: Array) -> int:
	if not due():
		return 0
	var full: bool = bool(Run.camp_state[DUE_KEY])
	Run.camp_state.erase(DUE_KEY)
	if not Settings.auto_repair or Run.gold <= 0 or block_reason() != "":
		return 0
	return repair(mercs, full, true)




static func depart_price(mercs: Array, spare: int = 0) -> int:
	if not due() or not Settings.auto_repair or block_reason() != "":
		return 0
	var money:= Run.gold - spare
	if money <= 0:
		return 0
	return total(plan(mercs, bool(Run.camp_state[DUE_KEY]), money))



static func step_line(step: Dictionary) -> String:
	var merc: Merc = step["merc"]
	return L.t("repair.step", { "name": MercTypes.shown_name(merc.display_name), "from": merc.armor_now(), "to": merc.armor_now() + int(step["amount"]), "price": int(step["price"]) })



static func tip_text(mercs: Array, full: bool) -> String:
	var lines: PackedStringArray = []
	var reason:= block_reason()
	if reason != "":
		lines.append(reason)
	var steps:= affordable(mercs, full)
	for step in steps:
		lines.append(step_line(step))
	var whole:= needed(mercs, full)
	if Run.gold >= 0 and Run.borrows(total(steps)):
		lines.append(L.t("repair.tip.debt"))
	if total(steps) < whole:
		lines.append(L.t("repair.tip.short", { "n": whole }))
	if not full:
		lines.append(L.t("repair.tip.camp_cap", { "n": CAMP_PERCENT }))
	lines.append(L.t("repair.tip.unit", { "unit": unit_text(), "map": WorldMap.shown_act(Run.act) + 1 }))
	return "\n".join(lines)



static func merc_tip(merc: Merc, full: bool) -> String:
	var lines: PackedStringArray = [L.t("repair.merc.now", { "now": merc.armor_now(), "max": merc.max_armor() })]

	if merc.armor_item != "" and merc.gear_armor() > 0:
		lines.append(L.t("repair.merc.split", { "name": Equipment.item_name(merc.armor_item), "gear": merc.gear_armor() - merc.worn_lost(), "gear_max": merc.gear_armor(),
			"innate": merc.innate_armor() - merc.innate_lost(), "innate_max": merc.innate_armor() }))
	if merc.lost_armor() <= 0:
		lines.append(L.t("repair.full"))
	elif room(merc, full) <= 0:
		lines.append(L.t("repair.merc.capped"))
	else:
		var steps:= plan([merc], full)
		lines.append(L.t("repair.merc.press", { "step": step_line(steps[0]) }))
		if not full:
			lines.append(L.t("repair.merc.camp_cap", { "n": CAMP_PERCENT }))
	lines.append(L.t("repair.merc.unit", { "unit": unit_text() }))
	return "\n".join(lines)








const WORN_PRICE_FLOOR:= 30



static func _occurrence(index: int) -> int:
	var id: String = Run.stash[index]
	var count:= 0
	for i in index:
		if Run.stash[i] == id:
			count += 1
	return count



static func stash_wear(index: int) -> int:
	if index < 0 or index >= Run.stash.size():
		return 0
	var records: Array = Run.stash_wear.get(Run.stash[index], [])
	var at:= _occurrence(index)
	return int(records[at]) if at < records.size() else 0



static func stash_take(index: int) -> int:
	if index < 0 or index >= Run.stash.size():
		return 0
	var id: String = Run.stash[index]
	var records: Array = Run.stash_wear.get(id, [])
	var at:= _occurrence(index)
	if at >= records.size():
		return 0
	var wear:= int(records[at])
	records.remove_at(at)
	if records.is_empty():
		Run.stash_wear.erase(id)
	return wear



static func stash_put(id: String, wear: int = 0) -> void:
	if id == "":
		return
	if wear <= 0 or not Equipment.ITEMS.has(id) or Equipment.ITEMS[id]["slot"] != Equipment.ARMOR:
		Run.stash.append(id)
		return
	var records: Array = Run.stash_wear.get(id, [])
	var seen:= 0
	var at:= -1
	for i in Run.stash.size():
		if Run.stash[i] == id:
			if seen == records.size():
				at = i
				break
			seen += 1
	if at >= 0:
		Run.stash.insert(at, id)
	else:
		Run.stash.append(id)
	records.append(mini(wear, Equipment.stat(id, "armor")))
	Run.stash_wear[id] = records



static func wear_reconcile() -> void:
	for id in Run.stash_wear.keys():
		var count:= Run.stash.count(id)
		var records: Array = Run.stash_wear[id]
		if records.size() > count:
			records.resize(count)
		if records.is_empty():
			Run.stash_wear.erase(id)



static func worn_price(price: int, now: int, top: int) -> int:
	if top <= 0 or now >= top:
		return price
	return maxi(price * maxi(now, 0) / top, (price * WORN_PRICE_FLOOR + 99) / 100)



static func stash_sell_price(index: int) -> int:
	var id: String = Run.stash[index]
	var top:= Equipment.stat(id, "armor")
	return worn_price(Equipment.sell_price(id), top - stash_wear(index), top)



static func merc_sell_price(merc: Merc, slot: String) -> int:
	var id:= merc.slot_item(slot)
	if id == "":
		return 0
	if slot != Equipment.ARMOR:
		return Equipment.sell_price(id)
	var top:= merc.gear_armor()
	return worn_price(Equipment.sell_price(id), top - merc.worn_lost(), top)



static func stash_armor_text(index: int) -> String:
	var wear:= stash_wear(index)
	if wear <= 0:
		return ""
	var top:= Equipment.stat(Run.stash[index], "armor")
	return L.t("repair.stash_armor", { "now": top - wear, "max": top })



static func stash_price(index: int) -> int:
	var price:= price_for(stash_wear(index))
	if Equipment.stat(Run.stash[index], "repair_half") > 0:
		price = (price + 1) / 2
	return origin_half(price)



static func stash_block(index: int) -> String:
	if block_reason() != "":
		return block_reason()
	if stash_wear(index) <= 0:
		return L.t("repair.full")
	if not full_here():
		return L.t("repair.stash_where")
	if not Run.can_afford(stash_price(index)):
		return L.t("repair.no_gold")
	return ""



static func repair_stash(index: int) -> int:
	if stash_block(index) != "":
		return 0
	var price:= stash_price(index)
	var id: String = Run.stash[index]
	stash_take(index)

	Run.stash.remove_at(index)
	Run.stash.append(id)
	Run.spend("repair", price)
	return price



static func site_line(party: Array) -> String:
	var need:= needed(party, true)
	return L.t("repair.site", { "n": need }) if need > 0 else ""
