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
	return Market.in_town() or rest_open()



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



static func sets(party: Array = Battle.party) -> int:
	var total:= 0
	var counts:= grade_counts(party)
	for grade in counts:
		total += int(counts[grade]) / NEED
	return total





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
	return Run.with_credit(Run.shop_markup(amount))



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
	return L.t("smithy.preview", { "n": count }) if count > 0 else ""
