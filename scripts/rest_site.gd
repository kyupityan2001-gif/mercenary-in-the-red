class_name RestSite
extends RefCounted

const Battle:= preload("res://scripts/battle.gd")







const PICKS:= 2
const REST:= "rest"
const TRAIN:= "train"
const PRUNE:= "prune"
const TALK:= "talk"
const FORAGE:= "forage"
const MEND:= "mend"

const BONES:= "bones"

const CHOICES:= [REST, TRAIN, PRUNE, TALK, FORAGE, MEND]
const NAMES:= { REST: "rest.names.rest", TRAIN: "rest.names.train", PRUNE: "rest.names.prune", TALK: "rest.names.talk", FORAGE: "rest.names.forage", MEND: "rest.names.mend", BONES: "rest.names.bones" }
const ICONS:= { REST: "map_rest", TRAIN: "merit", PRUNE: "ui/card_remove", TALK: "rest_talk", FORAGE: "rest_forage", MEND: "rest_mend", BONES: "map_rest" }


const FORAGE_GOODS:= ["tr_herb", "tr_fur"]
const FORAGE_COUNT:= 2

const TALK_OFFERS:= 3

const MEND_OFFERS:= 3

const TALK_SKIP:= ["thrifty"]

const TALK_LINES:= [
	"rest.talk_lines.0", "rest.talk_lines.1", "rest.talk_lines.2", "rest.talk_lines.3", "rest.talk_lines.4",
	"rest.talk_lines.5", "rest.talk_lines.6", "rest.talk_lines.7", "rest.talk_lines.8", "rest.talk_lines.9",
	"rest.talk_lines.10", "rest.talk_lines.11", "rest.talk_lines.12", "rest.talk_lines.13", "rest.talk_lines.14",
]



static func here() -> Dictionary:
	return WorldMap.current()



static func done(node: Dictionary) -> Array:
	if node.has("rest_done"):
		return node["rest_done"]
	return ["old", "old"] if node.get("used", false) else []




# （前の難しさ 18 の「選べる物が1つ隠れる」は無くした。今は picks() が 1つになる）
static func hidden(_node: Dictionary) -> String:
	return ""


# 休息地で選べる数（難しさ 18 で 2つではなく 1つ）
static func picks() -> int:
	return 1 if Run.rule(18) else PICKS



static func shown(node: Dictionary = {}) -> Array:
	if node.is_empty():
		node = here()
	var gone:= hidden(node)
	return CHOICES.filter(func(id): return id != gone)



static func left(node: Dictionary) -> int:
	return maxi(picks() - done(node).size(), 0)



static func one_percent() -> int:
	return mini(WorldMap.rest_heal_percent() * 2, 100)



static func one_block(merc: Merc) -> String:
	if merc.undead:
		return L.t("rest.block.undead")
	if merc.hp >= merc.max_hp:
		return L.t("rest.block.full")
	return ""



static func mark(node: Dictionary, id: String) -> void:
	if not node.has("rest_done"):
		node["rest_done"] = done(node).duplicate()
	node["rest_done"].append(id)
	if left(node) <= 0:
		node["used"] = true



static func line(id: String) -> String:
	match id:
		REST:
			return L.t("rest.line.rest", { "percent": WorldMap.rest_heal_percent(), "one": one_percent() })
		TRAIN:
			return L.t("rest.line.train", { "amount": (WorldMap.TRAIN_MERIT + Supplies.stat("train_merit")) })
		PRUNE:
			return L.t("rest.line.prune")
		TALK:
			return L.t("rest.line.talk")
		FORAGE:
			return L.t("rest.line.forage")
		MEND:
			return L.t("rest.line.mend")
		BONES:
			return L.t("rest.line.bones")
	return ""



static func detail(id: String) -> String:
	match id:
		REST:
			return L.t("rest.detail.rest", { "percent": WorldMap.rest_heal_percent(), "one": one_percent() })
		TRAIN:
			return L.t("rest.detail.train", { "tenths": int(WorldMap.TRAIN_PERCENT / 10), "amount": WorldMap.TRAIN_MERIT, "amount5": WorldMap.TRAIN_MERIT, "bonus": L.t("rest.detail.train_bonus", { "amount": Supplies.stat("train_merit") }) if Supplies.stat("train_merit") > 0 else "" })
		PRUNE:
			return L.t("rest.detail.prune", { "min": Merc.MIN_CARDS })
		TALK:
			return L.t("rest.detail.talk", { "offers": TALK_OFFERS, "max": Traits.MAX_GOOD })
		FORAGE:
			return L.t("rest.detail.forage", { "count": FORAGE_COUNT })
		MEND:
			return L.t("rest.detail.mend", { "offers": MEND_OFFERS })
		BONES:
			return L.t("rest.detail.bones")
	return ""



static func block(id: String, node: Dictionary = {}) -> String:
	if node.is_empty():
		node = here()

	if id != BONES and id == hidden(node):
		return L.t("rest.block.hidden")
	if id in done(node):
		return L.t("rest.block.done")
	if left(node) <= 0:
		return L.t("rest.block.picked", { "picks": picks() })
	var party: Array = Battle.party
	match id:
		REST:
			if Vows.active("no_rest"):
				return L.t("rest.block.no_rest")
			if not party.any(func(merc): return not merc.undead and merc.hp < merc.max_hp):
				return L.t("rest.block.no_hurt")
		TRAIN:
			if not party.any(func(merc): return not merc.undead):
				return L.t("rest.block.no_train")
		PRUNE:
			if not party.any(func(merc): return prune_block(merc) == ""):
				return L.t("rest.block.no_prune")
		TALK:
			if not party.any(func(merc): return talk_block(merc) == ""):
				return L.t("rest.block.no_talk")
		MEND:
			if mend_targets().all(func(entry): return entry["block"] != ""):
				return L.t("rest.block.no_mend")
		BONES:
			if bone_target() == null:
				return L.t("rest.block.no_bones")
	return ""



static func prune_block(merc: Merc) -> String:
	if merc.card_count() <= Merc.MIN_CARDS:
		return L.t("rest.block.few_cards", { "count": merc.card_count() })
	if not merc.cards.keys().any(func(path): return merc.can_prune(path)):
		return L.t("rest.block.no_removable")
	return ""



static func train_block(merc: Merc) -> String:
	return L.t("rest.block.skeleton") if merc.undead else ""



static func bone_target() -> Merc:
	var target: Merc = null
	for merc in Battle.party:
		if merc.undead and merc.hp < merc.max_hp and (target == null or merc.max_hp - merc.hp > target.max_hp - target.hp):
			target = merc
	return target





static func bad_traits(merc: Merc) -> Array:
	return merc.traits.filter(func(id): return Traits.TRAITS.has(id) and not Traits.TRAITS[id]["good"])


static func good_count(merc: Merc) -> int:
	return merc.traits.filter(func(id): return Traits.TRAITS.has(id) and Traits.TRAITS[id]["good"]).size()



static func talk_block(merc: Merc) -> String:
	if Notables.has(merc.notable):
		return L.t("rest.block.notable")
	if not bad_traits(merc).is_empty():
		return ""
	if good_count(merc) >= Traits.MAX_GOOD:
		return L.t("rest.block.max_good", { "max": Traits.MAX_GOOD })
	if talk_pool(merc).is_empty():
		return L.t("rest.block.no_trait")
	return ""



static func talk_pool(merc: Merc) -> Array:
	return Traits.TRAITS.keys().filter(func(id): return Traits.TRAITS[id]["good"] and id not in TALK_SKIP and Traits.fits(id, merc.traits))



static func talk_offers(merc: Merc, node: Dictionary = {}) -> Array:
	if node.is_empty():
		node = here()
	if not node.has("talk_offers"):
		node["talk_offers"] = {}
	var key: String = merc.display_name
	var offers: Array = node["talk_offers"].get(key, []).filter(func(id): return id in talk_pool(merc))
	if offers.is_empty():
		var pool:= talk_pool(merc)
		pool.shuffle()
		offers = pool.slice(0, TALK_OFFERS)
		node["talk_offers"][key] = offers
	return offers




static func talk(merc: Merc, trait_id: String, node: Dictionary = {}) -> String:
	if talk_block(merc) != "":
		return ""
	var wage_before: int = merc.trait_stat("wage")
	var result:= ""
	if not bad_traits(merc).is_empty():
		if trait_id not in bad_traits(merc):
			return ""
		merc.remove_trait(trait_id)
		result = L.t("rest.talk.bad_gone", { "name": Traits.trait_name(trait_id) })
	else:
		if trait_id not in talk_offers(merc, node):
			return ""
		merc.set_trait(trait_id)
		result = L.t("rest.talk.good_added", { "name": Traits.trait_name(trait_id) })
	merc.bonus_wage += wage_before - merc.trait_stat("wage")
	var said: String = L.t(TALK_LINES.pick_random(), { "name": MercTypes.shown_name(merc.display_name) })
	return "%s%s" % [said, result]





# 野草と獲物。手に入れた物を 1行にまとめる（積み荷がいっぱいなら、そのことを 1度だけ添える）。
static func forage() -> String:
	var names: PackedStringArray = []
	var waiting_before: int = Run.cargo_waiting.size()
	# 薬草と毛皮を1つずつ（運で偏らないように）
	for i in FORAGE_COUNT:
		var id: String = FORAGE_GOODS[i % FORAGE_GOODS.size()]
		Trade.gain_drop(id)
		names.append(Trade.good_name(id))
	var text:= L.t("camp.report.forage", { "goods": L.t("rest.forage.join").join(names) })
	if Run.cargo_waiting.size() > waiting_before:
		text += L.t("rest.forage.full")
	return text





static func kind_name(id: String) -> String:
	if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR:
		return L.t("rest.kind.armor")
	return Equipment.kind_name(Equipment.kind(id), L.t("rest.kind.weapon"))



static func mend_pool(id: String) -> Array:
	var item: Dictionary = Equipment.ITEMS[id]
	return Equipment.ITEMS.keys().filter(func(other):
		var info: Dictionary = Equipment.ITEMS[other]
		if info["quality"] != Equipment.FINE or info["slot"] != item["slot"] or info.get("unique", false) or info.get("old", false) or Equipment.line_closed(other) or not Equipment.circulates(other):
			return false
		return item["slot"] == Equipment.ARMOR or (item.get("kind", "") != "" and info.get("kind", "") == item.get("kind", "")))



static func mend_offers(id: String, node: Dictionary = {}) -> Array:
	if node.is_empty():
		node = here()
	if not node.has("mend_offers"):
		node["mend_offers"] = {}
	if not node["mend_offers"].has(id):
		var pool:= mend_pool(id)
		pool.shuffle()
		node["mend_offers"][id] = pool.slice(0, MEND_OFFERS)
	return node["mend_offers"][id]



static func mend_item_block(id: String, heir: bool, locked: bool = false) -> String:
	if heir:
		return L.t("rest.mend.heirloom")
	if locked or Equipment.ITEMS[id].get("unique", false):
		return L.t("rest.mend.signature")
	if Equipment.ITEMS[id]["quality"] != Equipment.COMMON:
		return L.t("rest.mend.common_good")
	if mend_pool(id).is_empty():
		return L.t("rest.mend.no_fine")
	return ""




static func mend_targets() -> Array:
	var list:= []

	for merc in Battle.party:
		for slot in Equipment.SLOTS:
			var held:= merc.slot_item(slot)
			if held != "":
				list.append({ "id": held, "merc": merc, "index": -1, "slot": slot,
					"block": mend_item_block(held, Heirlooms.of_merc(merc, slot) >= 0, merc.gear_locked(slot)) })
	for i in Run.stash.size():
		list.append({ "id": Run.stash[i], "merc": null, "index": i, "block": mend_item_block(Run.stash[i], Heirlooms.stash_index(i) >= 0) })
	# 手入れできる物を先に（できない物は後ろへ。元の順は保つ）
	return list.filter(func(one): return one["block"] == "") + list.filter(func(one): return one["block"] != "")



static func mend(entry: Dictionary, new_id: String, node: Dictionary = {}) -> bool:
	var id: String = entry.get("id", "")
	if id == "" or new_id not in mend_offers(id, node):
		return false
	var merc: Merc = entry.get("merc")
	if merc != null:
		var slot: String = Equipment.ITEMS[id]["slot"]
		if merc not in Battle.party or merc.slot_item(slot) != id or mend_item_block(id, Heirlooms.of_merc(merc, slot) >= 0, merc.gear_locked(slot)) != "":
			return false

		merc.set_heir(slot, -1)
		if merc.can_wear(new_id):
			merc.equip(new_id)
		else:
			# 打ち直して重さ（武器なら種類）が変わり、この傭兵には装備できなくなったら、外して荷物に入れる
			merc.unequip(slot)
			Repair.stash_put(new_id)
	else:
		var index: int = entry.get("index", -1)
		if index < 0 or index >= Run.stash.size() or Run.stash[index] != id or mend_item_block(id, Heirlooms.stash_index(index) >= 0) != "":
			return false
		Repair.stash_take(index)
		Run.stash[index] = new_id
	Records.note_relic(new_id)
	return true
