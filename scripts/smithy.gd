class_name Smithy
extends RefCounted














const Battle:= preload("res://scripts/battle.gd")

const REFORGE:= "reforge"
const COMBINE:= "combine"
const MODES:= [REFORGE, COMBINE]

const NEED:= 3

const MATERIAL_GRADES:= [Grades.COMMON, Grades.GOOD, Grades.FINE, Grades.RARE]

const NEXT:= { Grades.COMMON: Grades.GOOD, Grades.GOOD: Grades.FINE, Grades.FINE: Grades.RARE, Grades.RARE: Grades.MASTER }

const REFORGE_PRICES:= { Grades.COMMON: 5, Grades.GOOD: 8, Grades.FINE: 12, Grades.RARE: 20 }

const COMBINE_PERCENT:= 80
const COMBINE_MIN:= 10

const SMITHY_MARK:= "smithy"

const HEIR_FORGED:= "forged"

const FAMILIES:= {
	Equipment.WEAPON: ["sword", "spear", "bow", "axe", "mace", "dagger", "shield", "special"],
	Equipment.ARMOR: [Equipment.LIGHT, Equipment.MEDIUM, Equipment.HEAVY],
}





static func family_of(id: String) -> String:
	if not Equipment.ITEMS.has(id):
		return ""
	return Equipment.weight(id) if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR else Equipment.kind(id)



static func family_name(family: String) -> String:
	if family in FAMILIES[Equipment.ARMOR]:
		return L.t("smithy.family.%s" % family)
	return Equipment.kind_name(family, family)



static func family_counts(picked: Array, party: Array = Battle.party) -> Dictionary:
	var counts:= {}
	if picked.is_empty():
		return counts
	var found:= pool_for(REFORGE, picked, party)
	for family in FAMILIES.get(picked[0]["slot"], []):
		var n:= found.filter(func(id): return family_of(id) == family).size()
		if n > 0:
			counts[family] = n
	return counts





static func open_here() -> bool:
	return (Market.in_town() and Market.town_has("smith")) or rest_open()



static func rest_open() -> bool:
	return Run.endless_wave > 0 and Run.place == "camp" and bool(Run.camp_state.get(SMITHY_MARK, false))






static func materials(party: Array = Battle.party) -> Array:
	var list: Array = []
	for i in Run.stash.size():
		var id: String = Run.stash[i]
		if not usable_material(id):
			continue
		var heir:= Heirlooms.stash_index(i)
		list.append({ "key": "s%d" % i, "id": id, "grade": Grades.of_item(id), "slot": Equipment.ITEMS[id]["slot"], "where": "stash", "index": i, "merc": null,
			"label": Heirlooms.name_of(heir) if heir >= 0 else Equipment.item_name(id), "heir": heir >= 0 })
	for m in party.size():
		var merc: Merc = party[m]
		if merc == null or merc.escort or merc.is_dead():
			continue
		for slot in Equipment.SLOTS:
			var id:= merc.slot_item(slot)
			if id == "" or merc.gear_locked(slot) or not usable_material(id):
				continue
			var heir:= Heirlooms.of_merc(merc, slot)
			list.append({ "key": "m%d:%s" % [m, slot], "id": id, "grade": Grades.of_item(id), "slot": slot, "where": "merc", "index": -1, "merc": merc,
				"label": Heirlooms.merc_label(merc, slot), "heir": heir >= 0 })
	return list



static func usable_material(id: String) -> bool:
	if not Equipment.ITEMS.has(id) or Equipment.ITEMS[id].get("unique", false):
		return false
	return Grades.of_item(id) in MATERIAL_GRADES



static func entry(key: String, party: Array = Battle.party) -> Dictionary:
	for one in materials(party):
		if one["key"] == key:
			return one
	return {}



static func entries(keys: Array, party: Array = Battle.party) -> Array:
	var all:= materials(party)
	var found: Array = []
	for key in keys:
		for one in all:
			if one["key"] == key:
				found.append(one)
				break
	return found



static func grade_counts(party: Array = Battle.party) -> Dictionary:
	var counts:= {}
	for one in materials(party):
		counts[one["grade"]] = int(counts.get(one["grade"], 0)) + 1
	return counts



# 鍛冶屋で何か打てるか（地金があり、この町ではまだ打っていない）。打てるなら 1
static func sets(party: Array = Battle.party) -> int:
	return 1 if Run.bullion >= 1 and not forged_here() else 0





static func result_grade(mode: String, grade: String) -> String:
	if grade not in MATERIAL_GRADES:
		return ""
	return grade if mode == REFORGE else String(NEXT.get(grade, ""))






static func pool(mode: String, grade: String, slot: String = "", avoid: Array = [], party: Array = Battle.party, family: String = "") -> Array:
	var target:= result_grade(mode, grade)
	if target == "":
		return []
	if target == Grades.MASTER:
		var held: Array = Run.stash.duplicate()
		for merc in party:
			if merc != null:
				held.append_array(merc.gear())
		return Equipment.masterworks().filter(func(id): return id not in held and (slot == "" or Equipment.ITEMS[id]["slot"] == slot) and Equipment.party_can_wear(id, party))
	var unlocked: Array = Records.unlocked_relics()
	var found: Array = []
	for id in Equipment.ITEMS:
		var item: Dictionary = Equipment.ITEMS[id]
		if item.get("unique", false) or item["quality"] == Equipment.MASTERWORK or Grades.of_item(id) != target:
			continue
		if slot != "" and item["slot"] != slot:
			continue
		if family != "" and family_of(id) != family:
			continue
		if not Equipment.circulates(id) or Equipment.line_closed(id) or id in avoid:
			continue
		if item["quality"] == Equipment.RELIC and id not in unlocked:
			continue
		if not Equipment.party_can_wear(id, party):
			continue
		found.append(id)
	return found



static func pool_for(mode: String, picked: Array, party: Array = Battle.party, family: String = "") -> Array:
	if picked.is_empty():
		return []
	var grade: String = picked[0]["grade"]
	if mode == REFORGE:
		return pool(mode, grade, picked[0]["slot"], picked.map(func(one): return one["id"]), party, family)
	return pool(mode, grade, "", [], party)





static func base_price(mode: String, picked: Array) -> int:
	if picked.is_empty():
		return 0
	var grade: String = picked[0]["grade"]
	if mode == REFORGE:
		return int(REFORGE_PRICES.get(grade, 0))
	var target:= result_grade(COMBINE, grade)
	if target == "":
		return 0
	return maxi(COMBINE_MIN, (int(Market.BUY_PRICES[Market.GEAR][target]) - material_worth(picked)) * COMBINE_PERCENT / 100)



static func material_worth(picked: Array) -> int:
	var total:= 0
	for one in picked:
		total += int(Grades.SELL_PRICES[Grades.of_item(one["id"])])
	return total



static func price(mode: String, picked: Array) -> int:
	var amount:= base_price(mode, picked)
	amount = amount * (100 + Run.town_markup()) / 100
	return Run.with_credit(Run.quick_cost(Run.shop_markup(amount)))



static func breakdown(mode: String, picked: Array) -> String:
	if picked.is_empty():
		return ""
	var grade: String = picked[0]["grade"]
	var final:= price(mode, picked)
	var text:= ""
	if mode == REFORGE:
		text = L.t("smithy.breakdown.reforge", { "grade": Grades.grade_name(grade), "gold": base_price(mode, picked) })
	else:
		var target:= result_grade(COMBINE, grade)
		text = L.t("smithy.breakdown.combine", { "grade": Grades.grade_name(target), "buy": Market.BUY_PRICES[Market.GEAR][target],
			"sell": material_worth(picked), "rate": Equipment._tenths(COMBINE_PERCENT), "gold": base_price(mode, picked) })
	if final != base_price(mode, picked):
		text += L.t("smithy.breakdown.marked", { "gold": final })
	return text





static func block_reason(mode: String, keys: Array, party: Array = Battle.party, family: String = "") -> String:
	if not open_here():
		return L.t("smithy.block.closed")
	if Vows.active("no_buy"):
		return L.t("smithy.block.vow", { "vow": Vows.vow_name("poverty") })
	var unique: Array = []
	for key in keys:
		if key in unique:
			return L.t("smithy.block.twice")
		unique.append(key)
	var picked:= entries(keys, party)

	if not picked.is_empty() and picked.any(func(one): return one["grade"] != picked[0]["grade"]):
		return L.t("smithy.block.grades")
	if picked.size() < NEED:
		return L.t("smithy.block.more", { "n": NEED - picked.size() })
	if picked.size() > NEED:
		return L.t("smithy.block.too_many", { "n": NEED })
	var grade: String = picked[0]["grade"]
	if grade not in MATERIAL_GRADES:
		return L.t("smithy.block.top")
	if mode == REFORGE and picked.any(func(one): return one["slot"] != picked[0]["slot"]):
		return L.t("smithy.block.mixed")
	if mode == COMBINE and grade == Grades.RARE and Run.smith_master:
		return L.t("smithy.block.master_done")
	if pool_for(mode, picked, party).is_empty():
		if mode == COMBINE and grade == Grades.RARE:
			return L.t("smithy.block.no_master")
		if mode == REFORGE:
			return L.t("smithy.block.no_pool_slot", { "grade": Grades.grade_name(grade), "slot": Equipment.slot_name(picked[0]["slot"]) })
		return L.t("smithy.block.no_pool", { "grade": Grades.grade_name(result_grade(mode, grade)) })
	var cost:= price(mode, picked)
	if not Run.can_afford(cost):
		return L.t("smithy.block.gold", { "gold": cost })
	if mode == REFORGE:
		if family == "":
			return L.t("smithy.block.family")
		if not family_counts(picked, party).has(family):
			return L.t("smithy.block.no_family", { "grade": Grades.grade_name(grade), "family": family_name(family) })
	return ""



static func plan_line(mode: String, keys: Array, party: Array = Battle.party, family: String = "") -> String:
	var picked:= entries(keys, party)
	if picked.size() != NEED:
		return ""
	var grade: String = picked[0]["grade"]
	if picked.any(func(one): return one["grade"] != grade) or result_grade(mode, grade) == "":
		return ""
	if mode == REFORGE:
		if picked.any(func(one): return one["slot"] != picked[0]["slot"]):
			return ""
		var slot_name:= Equipment.slot_name(picked[0]["slot"])
		if family == "" or not family_counts(picked, party).has(family):
			return L.t("smithy.plan.reforge_unchosen", { "grade": Grades.grade_name(grade), "slot": slot_name, "gold": price(mode, picked) })
		return L.t("smithy.plan.reforge", { "grade": Grades.grade_name(grade), "slot": slot_name, "family": family_name(family), "gold": price(mode, picked) })
	return L.t("smithy.plan.combine", { "grade": Grades.grade_name(grade), "next": Grades.grade_name(result_grade(mode, grade)), "gold": price(mode, picked) })





static func forge(mode: String, keys: Array, party: Array = Battle.party, family: String = "") -> String:
	if block_reason(mode, keys, party, family) != "":
		return ""
	var picked:= entries(keys, party)
	var cost:= price(mode, picked)
	var made: String = pool_for(mode, picked, party, family if mode == REFORGE else "").pick_random()

	for one in picked:
		if one["where"] != "merc":
			continue
		var merc: Merc = one["merc"]
		var heir:= Heirlooms.of_merc(merc, one["slot"])
		if heir >= 0:
			Run.heirlooms[heir]["state"] = HEIR_FORGED
		merc.set_heir(one["slot"], -1)
		merc.unequip(one["slot"])

	var stash_spots: Array = picked.filter(func(one): return one["where"] == "stash").map(func(one): return int(one["index"]))
	stash_spots.sort()
	stash_spots.reverse()
	for i in stash_spots:
		var heir:= Heirlooms.stash_index(i)
		if heir >= 0:
			Run.heirlooms[heir]["state"] = HEIR_FORGED
		Repair.stash_take(i)
		Run.stash.remove_at(i)
	Run.spend("smith", cost)
	Run.stash.append(made)
	Records.note_relic(made)
	if mode == COMBINE and Grades.of_item(made) == Grades.MASTER:
		Run.smith_master = true
	return made





static func preview_line(party: Array = Battle.party) -> String:
	var count:= sets(party)
	return L.t("smithy2.preview", { "n": Run.bullion }) if count > 0 else ""



# ================================================================ 溶かして打つ（新しい鍛冶屋）
# 溶かす：いらない装備を 1つ溶かすと地金になる（無料・何回でも）。遺物と専用の物は溶かせない。
# 打つ：格と打ち方（ランダム／系統を選ぶ）を選ぶと候補が 3つ出て、1つ選ぶ。町 1回につき 1度だけ。
# 選ばずにやめれば、地金は減らず、打った回数にも数えない。

const BULLION_FROM:= { Grades.COMMON: 1, Grades.GOOD: 2, Grades.FINE: 4, Grades.RARE: 8, Grades.MASTER: 16 }
const COST_RANDOM:= { Grades.COMMON: 1, Grades.GOOD: 2, Grades.FINE: 4, Grades.RARE: 8, Grades.MASTER: 16 }
const COST_FAMILY:= { Grades.COMMON: 2, Grades.GOOD: 4, Grades.FINE: 8, Grades.RARE: 12, Grades.MASTER: 20 }
const FORGE_GRADES:= [Grades.COMMON, Grades.GOOD, Grades.FINE, Grades.RARE, Grades.MASTER]
const BULLION_SELL:= 8
const OFFERS:= 3

# いま見せている候補（打つのを決めるまで地金は減らない）
static var pending: Dictionary = {}


static func meltable(id: String) -> bool:
	if not Equipment.ITEMS.has(id) or Equipment.ITEMS[id].get("unique", false):
		return false
	return BULLION_FROM.has(Grades.of_item(id))


static func bullion_of(id: String) -> int:
	return int(BULLION_FROM.get(Grades.of_item(id), 0))


# 溶かせる物の一覧（荷物と、傭兵が身に付けている物）
static func melt_list(party: Array = Battle.party) -> Array:
	var list: Array = []
	for i in Run.stash.size():
		var id: String = Run.stash[i]
		if not meltable(id):
			continue
		var heir:= Heirlooms.stash_index(i)
		list.append({ "key": "s%d" % i, "id": id, "grade": Grades.of_item(id), "slot": Equipment.ITEMS[id]["slot"], "where": "stash", "index": i, "merc": null,
			"label": Heirlooms.name_of(heir) if heir >= 0 else Equipment.item_name(id), "heir": heir >= 0 })
	for m in party.size():
		var merc: Merc = party[m]
		if merc == null or merc.escort or merc.is_dead():
			continue
		for slot in Equipment.SLOTS:
			var id:= merc.slot_item(slot)
			if id == "" or merc.gear_locked(slot) or not meltable(id):
				continue
			var heir:= Heirlooms.of_merc(merc, slot)
			list.append({ "key": "m%d:%s" % [m, slot], "id": id, "grade": Grades.of_item(id), "slot": slot, "where": "merc", "index": -1, "merc": merc,
				"merc_name": MercTypes.shown_name(merc.display_name), "label": Heirlooms.merc_label(merc, slot), "heir": heir >= 0 })
	return list


# 1つ溶かす。出た地金の数を返す（溶かせなければ 0）
static func melt(key: String, party: Array = Battle.party) -> int:
	if not open_here():
		return 0
	var one: Dictionary = {}
	for entry_one in melt_list(party):
		if entry_one["key"] == key:
			one = entry_one
			break
	if one.is_empty():
		return 0
	var gain:= bullion_of(one["id"])
	if one["where"] == "merc":
		var merc: Merc = one["merc"]
		var heir:= Heirlooms.of_merc(merc, one["slot"])
		if heir >= 0:
			Run.heirlooms[heir]["state"] = HEIR_FORGED
		merc.set_heir(one["slot"], -1)
		merc.unequip(one["slot"])
	else:
		var i: int = one["index"]
		var heir:= Heirlooms.stash_index(i)
		if heir >= 0:
			Run.heirlooms[heir]["state"] = HEIR_FORGED
		Repair.stash_take(i)
		Run.stash.remove_at(i)
	Run.bullion += gain
	pending = {}
	return gain


# この町（休息地）の印。1度打ったら、ここではもう打てない
static func place_key() -> String:
	if rest_open():
		return "rest:%d" % Run.endless_wave
	return "%d:%s" % [Run.act, str(Run.map_pos)]


static func forged_here() -> bool:
	return Run.smith_forged != "" and Run.smith_forged == place_key()


static func forge_cost(grade: String, family: String = "") -> int:
	return int((COST_FAMILY if family != "" else COST_RANDOM).get(grade, 0))


# その格・系統で打てる物（団のだれかが身に付けられる物だけ）
static func forge_pool(grade: String, family: String = "", party: Array = Battle.party) -> Array:
	if grade == Grades.MASTER:
		var held: Array = Run.stash.duplicate()
		for merc in party:
			if merc != null:
				held.append_array(merc.gear())
		return Equipment.masterworks().filter(func(id): return id not in held and Equipment.party_can_wear(id, party) and (family == "" or family_of(id) == family))
	var unlocked: Array = Records.unlocked_relics()
	var found: Array = []
	for id in Equipment.ITEMS:
		var item: Dictionary = Equipment.ITEMS[id]
		if item.get("unique", false) or item["quality"] == Equipment.MASTERWORK or Grades.of_item(id) != grade:
			continue
		if family != "" and family_of(id) != family:
			continue
		if not Equipment.circulates(id) or Equipment.line_closed(id):
			continue
		if item["quality"] == Equipment.RELIC and id not in unlocked:
			continue
		if not Equipment.party_can_wear(id, party):
			continue
		found.append(id)
	return found


# 系統を選ぶときに出す系統（その格で 1つでも打てる物がある系統）
static func forge_families(grade: String, party: Array = Battle.party) -> Array:
	var all:= forge_pool(grade, "", party)
	var list: Array = []
	for slot in [Equipment.WEAPON, Equipment.ARMOR]:
		for family in FAMILIES[slot]:
			if all.any(func(id): return family_of(id) == family):
				list.append(family)
	return list


static func forge_block(grade: String, family: String = "", party: Array = Battle.party) -> String:
	if not open_here():
		return L.t("smithy.block.closed")
	if forged_here():
		return L.t("smithy2.block.done_here")
	if Run.bullion < forge_cost(grade, family):
		return L.t("smithy2.block.bullion", { "n": forge_cost(grade, family) })
	if forge_pool(grade, family, party).is_empty():
		return L.t("smithy2.block.no_pool")
	return ""


# 候補を 3つ出す（ランダムは、なるべく違う系統から）。地金はまだ減らない
static func offer(grade: String, family: String = "", party: Array = Battle.party) -> Array:
	if forge_block(grade, family, party) != "":
		return []
	var pool_list:= forge_pool(grade, family, party)
	pool_list.shuffle()
	var picks: Array = []
	if family == "":
		var used_families: Array = []
		for id in pool_list:
			if picks.size() >= OFFERS:
				break
			if family_of(id) in used_families:
				continue
			used_families.append(family_of(id))
			picks.append(id)
	for id in pool_list:
		if picks.size() >= OFFERS:
			break
		if id not in picks:
			picks.append(id)
	pending = { "grade": grade, "family": family, "offers": picks }
	return picks


# 候補から 1つ選んで打つ。地金を払い、この町ではもう打てない
static func take(id: String) -> bool:
	if pending.is_empty() or id not in pending.get("offers", []):
		return false
	var cost:= forge_cost(pending["grade"], pending["family"])
	if Run.bullion < cost or forged_here():
		return false
	Run.bullion -= cost
	Run.smith_forged = place_key()
	Run.stash.append(id)
	Records.note_relic(id)
	pending = {}
	return true


static func cancel() -> void:
	pending = {}


# 地金を店で売る（1つ 8）
# 地金1つの売値（町の外、野営では Market.CAMP_SELL_PERCENT% になる）
static func bullion_price() -> int:
	return BULLION_SELL if Market.in_town() else maxi((BULLION_SELL * Market.CAMP_SELL_PERCENT + 50) / 100, 1)


static func sell_bullion(n: int = 1) -> int:
	n = mini(n, Run.bullion)
	if n <= 0:
		return 0
	var price:= bullion_price()
	Run.bullion -= n
	Run.earn("goods", n * price)
	return n * price
