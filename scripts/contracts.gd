class_name Contracts
extends RefCounted




















const SAFE:= 1
const NORMAL:= 2
const DANGEROUS:= 3
const MAX_TIER:= 5

const TOTAL_BATTLES:= 10


const REWARD_PERCENT:= { SAFE: 56, NORMAL: 96, DANGEROUS: 192 }

const MERIT:= { SAFE: 1, NORMAL: 3, DANGEROUS: 5 }

const HUMAN_SHARE:= 40

const WEAPON_FACTIONS:= ["human", "bandit", "north", "kingdom"]

const MAGIC_RARITY:= 3

const REVENANT_CHANCE:= 15

const SLOT_ORDER:= ["front", "mid", "back"]


const FIGHT_COUNTS:= [
	{ SAFE: [2, 3], NORMAL: [3, 4], DANGEROUS: [2, 3] },
	{ SAFE: [3, 3], NORMAL: [3, 4], DANGEROUS: [3, 3] },
	{ SAFE: [3, 4], NORMAL: [4, 5], DANGEROUS: [3, 4] },
]



static func act_of_tier(tier: int) -> int:
	return 0 if tier <= 2 else (1 if tier <= 4 else 2)



const FOUR_CHANCE:= 25
const FOUR_FROM_STAGE:= 2

const SWARM_CHANCE:= 15
const SWARM_FROM_STAGE:= 4
const SWARM_SIZE:= 5

const HUMAN_SWARM_NAME:= "contract.human_swarm_name"
const MONSTER_SWARMS:= {
	"greenskin": ["contract.monster_swarms.greenskin.0", "goblin"],
	"undead": ["contract.monster_swarms.undead.0", "skeleton"],
	"beast": ["contract.monster_swarms.beast.0", "wolf"],
	"bandit": ["contract.monster_swarms.bandit.0", "thug"],
	"north": ["contract.monster_swarms.north.0", "raider"],
	"cult": ["contract.monster_swarms.cult.0", "zealot"],
	"undead_corpses": ["contract.monster_swarms.undead_corpses.0", "rotting_corpse"],
}

const HUMAN_NAMES:= [
	"contract.human_names.0", "contract.human_names.1", "contract.human_names.2", "contract.human_names.3",
	"contract.human_names.4", "contract.human_names.5", "contract.human_names.6", "contract.human_names.7",
]

const FACTION_CONTRACT_NAMES:= {
	"bandit": ["contract.faction_contract_names.bandit.0", "contract.faction_contract_names.bandit.1", "contract.faction_contract_names.bandit.2"],
	"north": ["contract.faction_contract_names.north.0", "contract.faction_contract_names.north.1", "contract.faction_contract_names.north.2"],
	"cult": ["contract.faction_contract_names.cult.0", "contract.faction_contract_names.cult.1", "contract.faction_contract_names.cult.2"],
	"beast": ["contract.faction_contract_names.beast.0", "contract.faction_contract_names.beast.1", "contract.faction_contract_names.beast.2"],
	"greenskin": ["contract.faction_contract_names.greenskin.0", "contract.faction_contract_names.greenskin.1", "contract.faction_contract_names.greenskin.2"],
	"undead": ["contract.faction_contract_names.undead.0", "contract.faction_contract_names.undead.1", "contract.faction_contract_names.undead.2"],
	"kingdom": ["contract.faction_contract_names.kingdom.0", "contract.faction_contract_names.kingdom.1", "contract.faction_contract_names.kingdom.2"],
}

const MAGIC_CONTRACT_NAMES:= { "witch": "contract.magic_contract_names.witch", "necromancer": "contract.magic_contract_names.necromancer", "vampire": "contract.magic_contract_names.vampire" }



static func tier_for(stage: int) -> int:
	return clampi(stage / 2 + 1, 1, MAX_TIER)



static func stage_encounters(stage: int) -> Array:
	var tier:= tier_for(stage)
	var samples:= []
	for faction in [EnemyTypes.HUMAN] + available_factions(tier):
		samples.append(build(faction, [tier, tier, tier]))
	return samples





static func available_factions(tier: int) -> Array:
	var factions:= []
	var open:= Records.open_factions()
	for faction in EnemyTypes.FACTION_NAMES:
		if faction == EnemyTypes.HUMAN or faction not in open:
			continue
		var fitting: Array = EnemyTypes.faction_pool(faction).filter(
			func(id): return EnemyTypes.TYPES[id]["tier"] in [tier, tier - 1])
		if fitting.size() >= 2:
			factions.append(faction)
	return factions



static func roll_faction(tier: int) -> String:
	var others:= available_factions(tier)
	if others.is_empty() or randi() % 100 < HUMAN_SHARE:
		return EnemyTypes.HUMAN
	return others.pick_random()



const HEAVY_LIMIT:= 2



static func heavy_kind(type_id: String) -> String:
	var type: Dictionary = EnemyTypes.TYPES[type_id]
	if type.get("traits", {}).get("sturdy", 0) > 0:
		return "sturdy"

	if EnemyTypes.winds_up(type_id):
		return "windup"
	return ""





static func build(faction: String, tiers: Array) -> Array:
	if faction == EnemyTypes.HUMAN:
		return _add_specialists(_soldiers(tiers))
	var picks:= []
	for want in tiers:
		var has_magic:= picks.any(func(id): return EnemyTypes.TYPES[id].get("magic", false))

		var has_solo:= picks.any(func(id): return EnemyTypes.TYPES[id].get("solo", false))
		var pick:= _pick_type(faction, want, "", has_magic, has_solo, picks)

		for attempt in 12:
			var kind:= heavy_kind(pick)
			if kind == "" or picks.filter(func(id): return heavy_kind(id) == kind).size() < HEAVY_LIMIT:
				break

			pick = _pick_type(faction, maxi(want - (attempt + 2) / 3, 1), "", has_magic, has_solo, picks)
		picks.append(pick)
	if not picks.any(func(id): return EnemyTypes.slot_of(id) == "front"):
		picks[0] = _pick_type(faction, tiers[0], "front", true)

	var ordered:= []
	for slot in SLOT_ORDER:
		for id in picks:
			if EnemyTypes.slot_of(id) == slot:
				ordered.append(id)
	return ordered




static func _pick_type(faction: String, want: int, slot: String, no_magic: bool, no_solo: bool = false, taken: Array = []) -> String:
	var pool: Array = EnemyTypes.faction_pool(faction).filter(func(id):
		return (slot == "" or EnemyTypes.slot_of(id) == slot) and not (no_magic and EnemyTypes.TYPES[id].get("magic", false)) \
		and not (no_solo and EnemyTypes.TYPES[id].get("solo", false)))

	var roomy: Array = pool.filter(func(id): return taken.count(id) < SAME_TYPE_LIMIT)
	if not roomy.is_empty():
		pool = roomy

	for distance in range(0, MAX_TIER):
		for tier in [want - distance, want + distance]:
			var fitting:= []
			for id in pool:
				if EnemyTypes.TYPES[id]["tier"] == tier:

					for n in (1 if EnemyTypes.rare_pick(id) else MAGIC_RARITY):
						fitting.append(id)
			if fitting.is_empty():
				continue

			var only_magic: bool = fitting.all(func(id): return EnemyTypes.TYPES[id].get("magic", false))
			if only_magic and randi() % (MAGIC_RARITY + 1) != 0:
				continue

			return _weighted(fitting, func(id): return id)
	return pool.pick_random()



static func base_reward(stage: int) -> int:
	return 50 + 2 * stage





static func roll(stage: int) -> Array:
	var tier:= tier_for(stage)

	var factions:= [roll_faction(tier), roll_faction(tier), roll_faction(tier)]
	var others:= available_factions(tier)

	var calamity: Dictionary = Calamities.CALAMITIES.get(Run.calamity, {})
	var prefer: String = calamity.get("monster_faction", "")
	if prefer in others and randi() % 100 < Calamities.CALAMITY_MONSTER_CHANCE:
		factions[1] = prefer
	if factions[0] == factions[1] and factions[1] == factions[2] and not others.is_empty():
		var different: Array = ([EnemyTypes.HUMAN] + others).filter(func(faction): return faction != factions[0])
		factions[[0, 2].pick_random()] = different.pick_random()

	var safe_tiers:= [tier, tier]
	if tier > 1 and randi() % 2 == 0:
		safe_tiers = [tier - 1, tier - 1, tier - 1]
	var normal_tiers:= [tier, tier, tier]
	var dangerous_tiers:= [tier, tier, tier]
	if tier < MAX_TIER:
		dangerous_tiers[randi() % 3] = tier + 1
	else:
		normal_tiers[randi() % 3] = tier - 1

	var four_tiers:= [tier, tier, tier - 1, tier - 1]
	var can_four:= stage >= FOUR_FROM_STAGE and tier > 1
	if can_four and randi() % 100 < FOUR_CHANCE:
		normal_tiers = four_tiers
	if can_four and randi() % 100 < FOUR_CHANCE:
		dangerous_tiers = four_tiers

	var names:= HUMAN_NAMES.duplicate()
	names.shuffle()
	var offers:= []
	var tier_lists:= [safe_tiers, normal_tiers, dangerous_tiers]
	for k in 3:
		offers.append(make(_contract_name(factions[k], names[k]), build(factions[k], tier_lists[k]), k + 1, stage))

	if stage >= SWARM_FROM_STAGE and tier > 1 and randi() % 100 < SWARM_CHANCE:
		offers[1] = make_swarm(stage, prefer)

	var used:= []
	for offer in offers:
		if offer["faction"] == "undead" and randi() % 100 < REVENANT_CHANCE:
			add_revenant(offer, tier, used)
	return offers




static func add_revenant(contract: Dictionary, tier: int, used: Array = []) -> bool:
	var grave:= Records.pick_grave(tier, used)
	var fronts:= []
	for i in contract["encounter"].size():
		if EnemyTypes.slot_of(contract["encounter"][i]) == "front":
			fronts.append(i)
	if grave.is_empty() or fronts.is_empty() or contract["faction"] != "undead" or contract.has("revenant"):
		return false
	used.append(grave)
	contract["revenant"] = grave.duplicate()
	contract["revenant"]["index"] = fronts.pick_random()
	return true



static func _contract_name(faction: String, human_name: String) -> String:
	if faction == EnemyTypes.HUMAN or not FACTION_CONTRACT_NAMES.has(faction):
		return human_name
	return FACTION_CONTRACT_NAMES[faction].pick_random()




static func make_swarm(stage: int, prefer: String = "") -> Dictionary:
	return make_swarm_at(tier_for(stage), stage, stage + 1 >= Equipment.RELIC_FIRST_BATTLE, prefer)



static func make_swarm_at(tier: int, depth: int, late: bool, prefer: String = "") -> Dictionary:

	var kinds: Array = MONSTER_SWARMS.keys().filter(func(kind):
		var type: Dictionary = EnemyTypes.TYPES.get(MONSTER_SWARMS[kind][1], {})
		return not type.is_empty() and type["tier"] < tier and type["faction"] in Records.open_factions())
	kinds.append(EnemyTypes.HUMAN)
	var kind: String = kinds.pick_random()
	if prefer in kinds and randi() % 2 == 0:
		kind = prefer
	var swarm_name:= HUMAN_SWARM_NAME
	var encounter:= []
	if MONSTER_SWARMS.has(kind):
		swarm_name = MONSTER_SWARMS[kind][0]
		for i in SWARM_SIZE:
			encounter.append(MONSTER_SWARMS[kind][1])
	else:
		var weaker:= []
		for i in SWARM_SIZE:
			weaker.append(tier - 1)
		encounter = _soldiers(weaker, true)
	var contract:= make_at(swarm_name, encounter, NORMAL, tier, depth, late)
	contract["swarm"] = true
	return contract








static func make_fight(tier: int, skulls: int, depth: int, max_enemies: int = SWARM_SIZE, swarms: bool = false,
		late: bool = false, faction: String = "", crowns: int = 0, legacy: bool = false, min_count: int = 0, grace: bool = false) -> Dictionary:

	if faction == "":
		faction = roll_faction(tier)
	if skulls == NORMAL and swarms and tier > 1 and randi() % 100 < SWARM_CHANCE:
		return make_swarm_at(tier, depth, late, faction)




	var above: int = mini(tier + 1, MAX_TIER)
	var below: int = maxi(tier - 1, 1)
	var tiers:= [above, tier, tier]
	var four: bool = max_enemies >= 4 and tier > 1 and randi() % 100 < FOUR_CHANCE
	if legacy:

		match skulls:
			SAFE:
				tiers = [tier, below] if randi() % 2 == 0 else [tier, tier, below]
			DANGEROUS:
				tiers = [above, tier, tier, tier] if four else [above, tier, tier]
			_:
				if four:
					tiers = [tier, tier, below, below]
	else:


		var span: Array = FIGHT_COUNTS[act_of_tier(tier)][skulls]
		var count: int = randi_range(span[0], span[1])

		count = maxi(count, min_count)
		var total: int = count + (1 if skulls == DANGEROUS else 0)
		total = mini(total, maxi(max_enemies, 2))
		tiers = [] if skulls == SAFE else [above]
		while tiers.size() < total - (1 if skulls == SAFE else 0):
			tiers.append(tier)
		if skulls == SAFE:
			tiers.append(below)

		if Run.rule(15) and not grace and skulls != SAFE and tiers.size() < SWARM_SIZE:
			tiers.append(tier)
		if Daily.rule("horde"):
			tiers.append(tier)
	var encounter:= build(faction, tiers)

	if skulls == DANGEROUS or (skulls == NORMAL and randi() % 100 < REACHER_NORMAL_CHANCE):
		encounter = ensure_reacher(faction, encounter)

	var want_breaker: bool = skulls == DANGEROUS or (skulls == NORMAL and randi() % 100 < BREAKER_NORMAL_CHANCE)
	if want_breaker:
		encounter = ensure_breaker(faction, encounter)
	var contract:= make_at(_contract_name(faction, HUMAN_NAMES.pick_random()), encounter, skulls, tier, depth, late)

	if faction == "undead" and randi() % 100 < REVENANT_CHANCE:
		add_revenant(contract, tier)


	var crown_count: int = (crowns if crowns > 0 else (2 if late else 1)) + Run.extra_crowns()
	# 3枚目の地図（いちばん上の段）は格上の敵がいないので、格上の代わりに王冠の精鋭を入れる。☠3は精鋭2体（難しさに関係なく）
	var no_above: bool = tier >= MAX_TIER and not legacy
	if skulls == DANGEROUS:
		add_elite(contract, crown_count)
		if Run.rule(16) or no_above:
			add_elite(contract, crown_count)

		if not contract["encounter"].any(func(id): return EnemyTypes.breaks_guard(id)):
			give_shield_split(contract)

		contract["fitting"] = Fittings.roll_drop(faction)
	elif skulls == NORMAL and no_above and not contract.get("swarm", false):
		# ☠2：格上の1体の代わりに、王冠1個の精鋭
		add_elite(contract, 1 + Run.extra_crowns())
	elif skulls == NORMAL and Run.rule(12) and not grace and not contract.get("swarm", false) and randi() % 100 < Run.NORMAL_ELITE_CHANCE:
		add_elite(contract, crown_count)
	return contract



const GRACE_ROWS:= 4



static func early_grace(act: int, row: int) -> bool:
	return act == 0 and row >= 0 and row < GRACE_ROWS



static func grace_line(act: int, row: int) -> String:
	return L.t("map_screen.early_grace") if early_grace(act, row) and Run.rule(12) else ""



const FACTION_TRAITS:= {
	"human": ["slot_weapon", "contract.faction_trait.human.1"],
	"bandit": ["gold", "contract.faction_trait.bandit.1"],
	"beast": ["fitting", "contract.faction_trait.beast.1"],
	"north": ["foreign_cloth", "contract.faction_trait.north.1"],
	"greenskin": ["fitting", "contract.faction_trait.greenskin.1"],
	"undead": ["faction_undead", "contract.faction_trait.undead.1"],
	"cult": ["fitting", "contract.faction_trait.cult.1"],
}



static func faction_trait(faction: String) -> Array:
	var entry: Array = FACTION_TRAITS.get(faction, [])
	return [entry[0], L.t(entry[1])] if entry.size() >= 2 else entry



static func trade_drop_text(faction: String) -> String:
	var ids: Array = Trade.FACTION_DROPS.get(faction, [])
	return L.t("contract.trade_drop", { "goods": L.t("contract.sep.goods").join(ids.map(func(id): return Trade.good_name(id))) }) if not ids.is_empty() and Trade.drops_enabled else ""



const REACHER_NORMAL_CHANCE:= 50




static func ensure_reacher(faction: String, encounter: Array) -> Array:
	if encounter.any(func(id): return EnemyTypes.reaches_around(id)) or encounter.size() < 2:
		return encounter
	var pool: Array = EnemyTypes.faction_pool(faction).filter(func(id): return EnemyTypes.reaches_around(id) \
		and not EnemyTypes.TYPES[id].get("magic", false) and not EnemyTypes.TYPES[id].get("solo", false) and not EnemyTypes.TYPES[id].get("special", false))
	if pool.is_empty():
		return encounter
	var index: int = encounter.size() - 1
	var want: int = EnemyTypes.TYPES[encounter[index]]["tier"]
	var best:= ""
	for distance in 3:
		var near: Array = pool.filter(func(id): return absi(EnemyTypes.TYPES[id]["tier"] - want) == distance)
		if not near.is_empty():
			best = near.pick_random()
			break
	if best == "":
		return encounter
	var changed:= encounter.duplicate()
	changed[index] = best
	if not changed.any(func(id): return EnemyTypes.slot_of(id) == "front"):
		return encounter

	var ordered:= []
	for slot in SLOT_ORDER:
		for id in changed:
			if EnemyTypes.slot_of(id) == slot:
				ordered.append(id)
	return ordered



const BREAKER_NORMAL_CHANCE:= 50





static func ensure_breaker(faction: String, encounter: Array) -> Array:
	if encounter.any(func(id): return EnemyTypes.breaks_guard(id)) or encounter.size() < 2:
		return encounter
	var pool: Array = EnemyTypes.faction_pool(faction).filter(func(id): return EnemyTypes.breaks_guard(id) \
		and not EnemyTypes.TYPES[id].get("magic", false) and not EnemyTypes.TYPES[id].get("solo", false) and not EnemyTypes.TYPES[id].get("special", false))
	if pool.is_empty():
		return encounter
	var had_reacher: bool = encounter.any(func(id): return EnemyTypes.reaches_around(id))
	for index in range(encounter.size() - 1, 0, -1):
		var want: int = EnemyTypes.TYPES[encounter[index]]["tier"]

		var near: Array = pool.filter(func(id): return EnemyTypes.TYPES[id]["tier"] == want)
		if near.is_empty():
			continue
		var changed:= encounter.duplicate()
		changed[index] = near.pick_random()
		if not changed.any(func(id): return EnemyTypes.slot_of(id) == "front"):
			continue
		if had_reacher and not changed.any(func(id): return EnemyTypes.reaches_around(id)):
			continue
		var ordered:= []
		for slot in SLOT_ORDER:
			for id in changed:
				if EnemyTypes.slot_of(id) == slot:
					ordered.append(id)
		return ordered
	return encounter




static func give_shield_split(contract: Dictionary) -> void:
	var elite: Dictionary = contract.get("elite", {})
	if elite.is_empty():
		return
	var type_id: String = contract["encounter"][elite["index"]]
	var crowns: Array = elite["crowns"]
	if "shield_split" in crowns or not Crowns.allowed("shield_split", type_id):
		return

	var swap: int = crowns.find("sundering")
	if swap < 0:
		swap = crowns.size() - 1
	if swap < 0:
		crowns.append("shield_split")
	else:
		crowns[swap] = "shield_split"





static func add_elite(contract: Dictionary, crown_count: int) -> void:
	var encounter: Array = contract["encounter"]
	var taken: Array = [contract.get("elite", {}).get("index", -1)]
	for more: Dictionary in contract.get("elite_more", []):
		taken.append(more["index"])
	var best:= -1
	for i in encounter.size():
		if Crowns.eligible(encounter[i]) and i != contract.get("revenant", {}).get("index", -1) and i not in taken \
		and (best < 0 or EnemyTypes.TYPES[encounter[i]]["tier"] > EnemyTypes.TYPES[encounter[best]]["tier"]):
			best = i
	if best < 0:
		return
	var picked:= { "index": best, "crowns": Crowns.roll(encounter[best], crown_count) }
	if contract.has("elite"):
		var more: Array = contract.get("elite_more", [])
		more.append(picked)
		contract["elite_more"] = more
	else:
		contract["elite"] = picked
	regrade_drop(contract, best)





static func add_crowned(contract: Dictionary) -> void:
	if contract.has("boss") or contract.has("crowned"):
		return
	var encounter: Array = contract["encounter"]
	var taken: Array = [contract.get("elite", {}).get("index", -1), contract.get("revenant", {}).get("index", -1)]
	for more: Dictionary in contract.get("elite_more", []):
		taken.append(more["index"])
	var candidates:= []
	for i in encounter.size():
		if i not in taken and Crowns.eligible(encounter[i]):
			candidates.append(i)
	candidates.shuffle()
	for i in candidates:
		var crowns:= Crowns.roll_plain(encounter[i])
		if not crowns.is_empty():
			contract["crowned"] = { "index": i, "crowns": crowns }
			regrade_drop(contract, i)
			return



static func regrade_drop(contract: Dictionary, index: int) -> void:
	var drops: Dictionary = contract.get("drops", {})
	var now: String = drops.get(index, "")
	if now == "" or not Fittings.FITTINGS.has(now) or Fittings.is_junk(now) or not Fittings.grade_drops_enabled:
		return
	var picked:= Fittings.regrade(contract["encounter"][index], true)
	if picked != "":
		drops[index] = picked



static func make(contract_name: String, encounter: Array, skulls: int, stage: int) -> Dictionary:
	return make_at(contract_name, encounter, skulls, tier_for(stage), stage, stage + 1 >= Equipment.RELIC_FIRST_BATTLE)



static func make_at(contract_name: String, encounter: Array, skulls: int, tier: int, depth: int, late: bool) -> Dictionary:

	for type_id in encounter:
		if MAGIC_CONTRACT_NAMES.has(type_id):
			contract_name = MAGIC_CONTRACT_NAMES[type_id]
	var gear:= _roll_weapons(encounter, skulls, tier, late)
	note_seen(encounter)
	return {

		"name": L.t(contract_name) if L.has(contract_name) else contract_name,
		"faction": EnemyTypes.TYPES[encounter[0]]["faction"],
		"encounter": encounter,
		"skulls": skulls,

		"reward": base_reward(depth) * REWARD_PERCENT[skulls] / 100 * (Run.REWARD_BY_FACTION.get(EnemyTypes.TYPES[encounter[0]]["faction"], 100) if Fittings.materials_enabled and Fittings.goods_enabled else 100) / 100,
		"merit": MERIT[skulls],
		"weapons": gear,
		"drops": roll_drops(encounter, gear),
	}




static func roll_drops(encounter: Array, gear: Dictionary = {}) -> Dictionary:
	var drops:= {}
	for i in encounter.size():
		if gear.has(i):
			continue
		var id:= Fittings.roll_material(encounter[i])
		if id != "":
			drops[i] = id
	return drops



const NORMAL_WEAPON_CHANCE:= 30

const HARD_WEAPON_CHANCE:= 60



static func normal_weapon_chance() -> int:
	return NORMAL_WEAPON_CHANCE







const SAFE_GEAR_CHANCE:= 40
const SECOND_GEAR_CHANCE:= 40
const ARMOR_GEAR_CHANCE:= 33

const GEAR_CARRIERS:= ["orc", "orc_crusher", "skeleton", "skeleton_archer", "barrow_warrior", "barrow_lord", "young_orc"]



static func can_carry(type_id: String) -> bool:
	var info: Dictionary = EnemyTypes.TYPES[type_id]
	if info.get("no_weapon", false) or info.get("magic", false):
		return false
	return info["faction"] in WEAPON_FACTIONS or type_id in GEAR_CARRIERS or info["faction"] == "cult"


static func _roll_weapons(encounter: Array, skulls: int, tier: int, late: bool) -> Dictionary:
	var count:= 0
	match skulls:
		SAFE:
			count = 1 if randi() % 100 < SAFE_GEAR_CHANCE else 0
		NORMAL:
			count = 2 if randi() % 100 < SECOND_GEAR_CHANCE else 1
		DANGEROUS:
			count = 2
	var holders:= []
	for i in encounter.size():
		if can_carry(encounter[i]):
			holders.append(i)
	holders.shuffle()

	if skulls == DANGEROUS:
		holders.sort_custom(func(a, b): return EnemyTypes.TYPES[encounter[a]]["tier"] > EnemyTypes.TYPES[encounter[b]]["tier"])
	var gear:= {}
	for index: int in holders.slice(0, count):

		var line:= MercTypes.line_of(encounter[index]) if EnemyTypes.TYPES[encounter[index]]["faction"] == "human" and MercTypes.TYPES.has(encounter[index]) else ""

		var wish: Dictionary = EnemyTypes.TYPES[encounter[index]].get("gear", {})
		if not wish.is_empty() and Equipment.roll_wish(wish) != "":

			gear[index] = Equipment.roll_wish(wish)
		elif skulls == DANGEROUS and gear.is_empty() and Equipment.relic_shows_up(late) and Equipment.roll_relic(line) != "":
			gear[index] = Equipment.roll_relic(line)
		elif EnemyTypes.TYPES[encounter[index]]["faction"] == "undead" and randi() % 100 < Equipment.BARROW_ENEMY_CHANCE:

			gear[index] = Equipment.roll_barrow(true)
		else:


			var grade:= Equipment.enemy_grade(encounter[index])
			if randi() % 100 < ARMOR_GEAR_CHANCE:
				gear[index] = Equipment.roll_graded(grade, Equipment.ARMOR)
			else:

				gear[index] = Equipment.roll_graded(grade, Equipment.WEAPON, line, EnemyTypes.TYPES[encounter[index]]["faction"])
			if gear[index] == "":
				gear[index] = Equipment.roll_slot(Equipment.WEAPON, tier, true)
	return gear






const PLATE_KNIGHT_CHANCE:= 20
const ARMY_SMITH_CHANCE:= 20
const SIEGE_BOWMAN_CHANCE:= 20
static func _add_specialists(encounter: Array) -> Array:
	if encounter.size() < 2:
		return encounter
	if EnemyTypes.TYPES[encounter[0]]["tier"] == EnemyTypes.TYPES["plate_knight"]["tier"] and randi() % 100 < PLATE_KNIGHT_CHANCE:
		encounter[0] = "plate_knight"
	var last: int = encounter.size() - 1
	var armored: bool = encounter.slice(0, last).any(func(id): return EnemyTypes.armor_of(id) > 0)

	var top_alone: bool = not encounter.slice(0, last).any(func(id): return EnemyTypes.TYPES[id]["tier"] >= EnemyTypes.TYPES[encounter[last]]["tier"])
	if armored and not top_alone and EnemyTypes.TYPES[encounter[last]]["tier"] == EnemyTypes.TYPES["army_smith"]["tier"] and randi() % 100 < ARMY_SMITH_CHANCE:
		encounter[last] = "army_smith"

	if EnemyTypes.TYPES[encounter[last]]["tier"] == EnemyTypes.TYPES["siege_bowman"]["tier"] and EnemyTypes.slot_of(encounter[last]) == "back" \
		and randi() % 100 < SIEGE_BOWMAN_CHANCE:
		encounter[last] = "siege_bowman"
	return encounter


static func _soldiers(tiers: Array, allow_same: bool = false) -> Array:
	var lines: Array = MercTypes.BASE_LINES.map(func(line): return MercTypes.LINES[line])
	var picks:= []
	var counts:= {}
	for i in tiers.size():


		var choices: Array = range(2 if i == 0 else 3)
		if not allow_same:
			var open: Array = choices.filter(func(n): return counts.get(lines[n][tiers[i] - 1], 0) < SAME_TYPE_LIMIT)
			if not open.is_empty():
				choices = open
		var line: int = _weighted(choices, func(n): return lines[n][tiers[i] - 1])
		counts[lines[line][tiers[i] - 1]] = counts.get(lines[line][tiers[i] - 1], 0) + 1
		picks.append([line, tiers[i]])
	picks.sort_custom(func(a, b): return a[0] < b[0])
	var encounter:= []
	var slots:= ["front", "mid", "back"]
	for pick in picks:
		var id: String = lines[pick[0]][pick[1] - 1]

		var extra: String = EnemyTypes.HUMAN_EXTRAS.get(pick[1], {}).get(slots[pick[0]], "")
		if extra != "" and (allow_same or encounter.count(extra) < SAME_TYPE_LIMIT) and randi() % 100 < _extra_chance(id, extra):
			id = extra
		encounter.append(id)
	return encounter



const SAME_TYPE_LIMIT:= 2

const HUMAN_EXTRA_CHANCE:= 40

static var seen:= {}


static func reset_seen() -> void:
	seen = {}



static func note_seen(encounter: Array) -> void:
	for id in encounter:
		seen[id] = seen.get(id, 0) + 1



static func _weight(id: String) -> float:
	return 1.0 / (1.0 + seen.get(id, 0))



static func _weighted(items: Array, id_of: Callable):
	var total:= 0.0
	for item in items:
		total += _weight(id_of.call(item))
	var roll:= randf() * total
	for item in items:
		roll -= _weight(id_of.call(item))
		if roll <= 0.0:
			return item
	return items[-1]



static func _extra_chance(base_id: String, extra_id: String) -> int:
	var base_w:= _weight(base_id)
	var extra_w:= _weight(extra_id)
	return clampi(int(HUMAN_EXTRA_CHANCE * extra_w * 2.0 / (base_w + extra_w)), 10, 80)





static func describe_encounter(encounter: Array, leader: int = -1) -> String:
	var parts: PackedStringArray = []
	var i:= 0
	while i < encounter.size():
		var type: Dictionary = EnemyTypes.TYPES[encounter[i]]
		var mark:= L.t("contract.leader_mark") if i == leader else ""

		var count:= 1
		while i != leader and i + count < encounter.size() and encounter[i + count] == encounter[i] and i + count != leader:
			count += 1

		if type.get("magic", false):
			mark += "✦"
		parts.append("%s%s%s%s" % [mark, L.t(type["name"]), "★%d" % type["tier"] if type["tier"] > 0 else "",
			" ×%d" % count if count > 1 else ""])
		i += count
	return " → ".join(parts)



static func describe_weapons(contract: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var weapons: Dictionary = contract.get("weapons", {})
	for index in weapons:
		lines.append(L.t("contract.weapon_line", { "foe": EnemyTypes.type_name(contract["encounter"][index]), "item": Equipment.item_name(weapons[index]) }))
	return lines




static func crone_raise(contract: Dictionary) -> void:
	contract["reward"] = int(contract.get("reward", 0)) * 2
	contract["merit"] = int(contract.get("merit", MERIT[NORMAL])) * 2
	contract["crone"] = true
	if contract.has("boss") or not contract.has("encounter"):
		return
	var encounter: Array = contract["encounter"]
	var leader: int = int(contract.get("leader", -1))
	for i in encounter.size():
		var type: Dictionary = EnemyTypes.TYPES.get(encounter[i], {})
		if i == leader or type.is_empty() or int(type.get("tier", 1)) >= MAX_TIER or type.get("special", false):
			continue
		var faction: String = type.get("faction", "")
		if EnemyTypes.faction_pool(faction).is_empty():
			continue
		var raised:= _pick_type(faction, int(type["tier"]) + 1, EnemyTypes.slot_of(encounter[i]), true)
		if raised != "" and int(EnemyTypes.TYPES.get(raised, {}).get("tier", 0)) > int(type["tier"]):
			encounter[i] = raised
	contract["drops"] = roll_drops(encounter, contract.get("weapons", {}))
