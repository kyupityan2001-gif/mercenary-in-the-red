class_name Relics
extends RefCounted














const Battle:= preload("res://scripts/battle.gd")



const ANCIENT_CHANCE:= 40
const ANCIENT_ACTS:= [1, 2]

const ANCIENT_FLAVOR:= "relic.ancient_flavor"

const STONE_FOUND:= "relic.stone_found"


const DEALER_CHANCE:= 45

const DEALER_PRICES:= [150, 150, 200, 200]
const DEALER_NAME:= "relic.dealer_name"
const DEALER_GREETING:= "relic.dealer_greeting"
const DEALER_READ:= "relic.dealer_read"
const DEALER_SOLD:= "relic.dealer_sold"

const BOOK_SELL:= "goods"


const RUIN_NAME:= "relic.ruin_name"
const RUIN_TIP:= "relic.ruin_tip"

const RUIN_ROSTER:= ["ru_stone_sentry", "ru_gatekeeper", "ru_gear_ballista"]
const RUIN_LEADER:= 1

const RUIN_POWER:= 1.3
const RUIN_CROWNS:= 2

const RUIN_GOLD:= [200, 200, 300, 300]
const RUIN_CHOICES:= 2

const RUIN_ROWS:= [2, 9]
const RUIN_PRIZE_TITLE:= "relic.ruin_prize_title"
const RUIN_TYPES:= ["ru_gatekeeper", "ru_stone_sentry", "ru_gear_ballista"]



const RESHAPE_KINDS:= [WorldMap.FIGHT, WorldMap.ELITE, WorldMap.SKIRMISH, WorldMap.EVENT, WorldMap.TOWN, WorldMap.REST, WorldMap.CHEST]


const COLOR:= Color(0.92, 0.36, 0.3)





static func owned() -> Array:
	var have:= []
	for id in Supplies.OLD_RELICS:
		if id in Run.supplies or id in Run.stash or Battle.party.any(func(merc): return id in merc.gear()):
			have.append(id)
	return have



static func offers(count: int = RUIN_CHOICES) -> Array:
	var have:= owned()
	var pool: Array = Supplies.OLD_RELICS.filter(func(id): return id not in have)
	pool.shuffle()
	return pool.slice(0, count).map(func(id): return { "kind": "relic", "id": id })



static func gain(id: String) -> String:
	if Equipment.ITEMS.has(id):
		Run.stash.append(id)
		Records.note_relic(id)
	else:
		Supplies.gain(id)
	Records.note_old_relic(id)
	forge_all()
	return Supplies.relic_name(id)



static func text_of(id: String) -> String:
	if Equipment.ITEMS.has(id):
		return L.t("battle.sep.comma").join(Equipment.effects(id))
	return L.t(Supplies.SUPPLIES.get(id, {}).get("text", ""))


static func flavor_of(id: String) -> String:
	return Equipment.flavor(id) if Equipment.ITEMS.has(id) else Supplies.flavor(id)





static func restore_at_camp(party: Array) -> int:
	if Supplies.stat("camp_full_restore") <= 0:
		return 0
	var restored:= 0
	for merc in party:
		if merc == null or merc.is_dead():
			continue
		var before: Array = [merc.hp, merc.armor_lost, merc.armor_wear]
		if not merc.undead:
			merc.hp = merc.max_hp

		merc.armor_lost = 0
		merc.armor_wear = 0
		if before != [merc.hp, merc.armor_lost, merc.armor_wear]:
			restored += 1
	return restored






static func forge_all() -> int:
	if Supplies.stat("forge") <= 0:
		return 0
	var done:= {}
	for id in Run.forged:
		done[id] = int(done.get(id, 0)) + 1
	var count:= 0

	for merc in Battle.party:
		for slot in Equipment.SLOTS:
			var id: String = merc.slot_item(slot)
			if id == "" or merc.gear_locked(slot) or Equipment.bound(id):
				continue
			if int(done.get(id, 0)) > 0:
				done[id] = int(done[id]) - 1
				continue
			if Heirlooms.of_merc(merc, slot) >= 0 or Equipment.is_barrow(id):
				continue
			var up:= Equipment.forged(id)
			if up == "":
				continue
			if merc.can_wear(up):
				merc.equip(up, merc.armor_wear if slot == Equipment.ARMOR else 0)
			else:
				# 上の等級になって、この傭兵には装備できなくなったら、外して荷物に入れる
				merc.unequip(slot)
				Repair.stash_put(up)
			Records.note_relic(up)
			Run.forged.append(up)
			count += 1
	for i in Run.stash.size():
		var id: String = Run.stash[i]
		if int(done.get(id, 0)) > 0:
			done[id] = int(done[id]) - 1
			continue
		if Heirlooms.stash_index(i) >= 0 or Equipment.is_barrow(id):
			continue
		var up:= Equipment.forged(id)
		if up == "":
			continue

		Repair.stash_take(i)
		Run.stash[i] = up
		Records.note_relic(up)
		Run.forged.append(up)
		count += 1
	return count





static func reshape_left() -> int:
	if Supplies.stat("reshape") <= 0 or Run.map.is_empty():
		return 0
	return maxi(Supplies.stat("reshape") - int(Run.map.get("reshaped", 0)), 0)



static func can_reshape(node: Dictionary) -> bool:
	if reshape_left() <= 0 or node.is_empty() or Run.act >= TrueCalamity.ACT:
		return false
	var row: int = int(node.get("row", -1))
	if node.get("kind", "") == WorldMap.BOSS or row >= WorldMap.ROWS - 1 or row <= int(Run.map_pos[0]):
		return false
	if node.get("used", false) or node.get("ruin", false) or node.get("barrow", false) or node.has("quest") or node.get("omen", false):
		return false
	if node.has("contract") and Quests._contract_taken(node["contract"]):
		return false
	return true



static func reshape(node: Dictionary, kind: String) -> bool:
	if not can_reshape(node) or kind not in RESHAPE_KINDS or kind == node.get("kind", ""):
		return false
	if kind == WorldMap.ELITE and int(node["row"]) < WorldMap.ELITE_FROM_ROW:
		return false
	refill(node, kind)
	Run.map["reshaped"] = int(Run.map.get("reshaped", 0)) + 1
	return true



static func refill(node: Dictionary, kind: String) -> void:
	for key in ["contract", "plan", "hint", "chest_item", "pursuer", "posters", "tavern", "trade", "items", "shop", "fit_shop", "supply_shop", "sales", "premium", "notable", "notable_hint", "dojo"]:
		node.erase(key)
	node["kind"] = kind
	var row: int = int(node["row"])
	if kind in WorldMap.COMBAT:
		var tier:= WorldMap.tier_at(Run.act, row)
		node["contract"] = Contracts.make_fight(tier, WorldMap.KIND_SKULLS[kind], WorldMap.depth_at(Run.act, row), WorldMap.max_enemies_at(Run.act, row),
			WorldMap.is_late(Run.act), WorldMap.is_late(Run.act), "", Run.act + 1, false, 0, Contracts.early_grace(Run.act, row))
		node["contract"]["step"] = row + 1
	elif kind == WorldMap.TOWN:
		Market.stock_town(node, Run.act)
		Tavern.stock(node, Run.act, [])
		Market.stock_license(node)
		Trade.ensure(node)
		Consumables.ensure(node)
	elif kind == WorldMap.CHEST:
		node["chest_item"] = Supplies.roll_chest(Run.act) if Supplies.stat("see_contents") > 0 else ""





static func maybe_ancient(town: Dictionary, posters: Array, used_names: Array) -> void:
	if Run.act not in ANCIENT_ACTS or Run.ancient_state in ["posted", "none"]:
		return
	if Run.ancient_state == "":
		Run.ancient_state = "pending" if randi() % 100 < ANCIENT_CHANCE else "none"
	if Run.ancient_state != "pending" or posters.size() >= 3:
		return
	var poster: Dictionary = Quests._make_poster(Quests.SCOUT, town, used_names)
	if poster.is_empty():
		return
	poster["ancient"] = true
	posters.append(poster)
	Run.ancient_state = "posted"



static func on_scout_done(entry: Dictionary) -> String:
	if not entry.get("ancient", false):
		return ""
	Consumables.gain(Consumables.STONE)
	return L.t(STONE_FOUND)





static func on_enter_town(node: Dictionary) -> void:
	if node.get("dealer_rolled", false) or Consumables.count(Consumables.STONE) <= 0:
		return
	node["dealer_rolled"] = true
	node["dealer"] = randi() % 100 < DEALER_CHANCE



static func dealer_here() -> bool:
	if not Market.in_town():
		return false
	var town:= Market.town()
	return town.get("dealer", false) and not town.get("dealer_done", false) and Consumables.count(Consumables.STONE) > 0


static func dealer_price() -> int:
	return DEALER_PRICES[clampi(Run.act, 0, DEALER_PRICES.size() - 1)]



static func sell_stone() -> String:
	if not dealer_here():
		return ""
	Consumables.spend(Consumables.STONE)
	Run.earn(BOOK_SELL, dealer_price())
	Market.town()["dealer_done"] = true
	return L.t("relic.sold", { "text": L.t(DEALER_SOLD), "n": dealer_price() })



static func read_stone() -> String:
	if not dealer_here():
		return ""
	Consumables.spend(Consumables.STONE)
	Market.town()["dealer_done"] = true
	var node:= place_ruin_ahead()
	if node.is_empty():
		Run.ruin_next = true
		return L.t(DEALER_READ) + "\n" + L.t("relic.read.next_map")
	return L.t(DEALER_READ) + "\n" + L.t("relic.read.placed", { "n": int(node["row"]) + 1 })





static func place_ruin_ahead() -> Dictionary:
	if Run.map.is_empty() or Run.act >= TrueCalamity.ACT or Run.ruin_done:
		return {}
	var pool: Array = Bounties.reachable_now().filter(func(node): return _ruin_ok(node))
	if pool.is_empty():
		return {}
	var node: Dictionary = pool.pick_random()
	make_ruin(node)
	return node


static func _ruin_ok(node: Dictionary) -> bool:
	if node.get("kind", "") not in [WorldMap.FIGHT, WorldMap.ELITE, WorldMap.SKIRMISH, WorldMap.EVENT]:
		return false
	if int(node.get("row", -1)) >= WorldMap.ROWS - 1 or node.get("used", false) or node.get("ruin", false) or node.get("barrow", false):
		return false
	if node.has("quest") or node.get("omen", false) or (node.has("contract") and Quests._contract_taken(node["contract"])):
		return false
	return not (Run.first_run and int(node.get("row", 0)) < 3)



static func place_pending(map: Dictionary) -> void:
	if not Run.ruin_next or int(map.get("act", 0)) >= TrueCalamity.ACT:
		return
	var pool:= []
	for row in range(RUIN_ROWS[0], mini(RUIN_ROWS[1] + 1, map.get("rows", []).size())):
		for node in map["rows"][row]:
			if _ruin_ok(node):
				pool.append(node)
	if pool.is_empty():
		return
	var saved_act:= Run.act
	Run.act = int(map.get("act", Run.act))
	make_ruin(pool.pick_random())
	Run.act = saved_act
	Run.ruin_next = false



static func make_ruin(node: Dictionary) -> void:
	for key in ["plan", "hint", "pursuer"]:
		node.erase(key)
	node["kind"] = WorldMap.ELITE
	node["ruin"] = true
	node["contract"] = ruin_contract(int(node["row"]))



static func ruin_contract(row: int) -> Dictionary:
	var tier:= WorldMap.tier_at(Run.act, row)
	var contract:= Contracts.make_at(L.t(RUIN_NAME), RUIN_ROSTER.duplicate(), Contracts.DANGEROUS, tier, WorldMap.depth_at(Run.act, row), WorldMap.is_late(Run.act))
	contract["faction"] = "ruin"
	contract["leader"] = RUIN_LEADER
	contract["ruin"] = { "tier": tier }
	contract["no_surrender"] = true
	contract["weapons"] = {}
	contract["drops"] = {}
	contract["step"] = row + 1
	return contract



static func setup_guardian(enemy: Enemy, tier: int) -> void:
	Quests.scale_pursuer(enemy, tier)
	enemy.apply_power(RUIN_POWER, RUIN_POWER)
	enemy.no_surrender = true
	if enemy.is_leader:
		var crowns:= Crowns.roll(enemy.type_id, RUIN_CROWNS)
		if not crowns.is_empty():
			enemy.give_crowns(crowns)
			Records.note_crowns(crowns)



static func after_ruin(contract: Dictionary, won: bool) -> PackedStringArray:
	var lines: PackedStringArray = []
	Run.ruin_done = true
	if not won:
		lines.append(L.t("relic.after.lost"))
		return lines
	var gold: int = RUIN_GOLD[clampi(Run.act, 0, RUIN_GOLD.size() - 1)]
	Run.earn("other", gold)
	lines.append(L.t("relic.after.won", { "n": gold }))
	var picks:= offers()
	if not picks.is_empty():
		Run.quest_prizes = picks
		Run.quest_prize_title = L.t(RUIN_PRIZE_TITLE)
		lines.append(L.t("relic.after.pick", { "n": picks.size() }))
	lines.append(L.t("relic.after.gone"))
	return lines
