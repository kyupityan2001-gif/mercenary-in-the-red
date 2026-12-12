class_name Crowns
extends RefCounted










const ELITE_HP_PERCENT:= 150
const GIANT_HP_PERCENT:= 200

const TIER_TABLE:= [2, 3, 4, 5, 6]

const THICK_BY_TIER:= [2, 3, 4, 6, 8]

const CROWNS:= {
	"armored": { "name": "crown.armored.name", "text": "crown.armored.text" },
	"giant": { "name": "crown.giant.name", "text": "crown.giant.text" },
	"tenacious": { "name": "crown.tenacious.name", "text": "crown.tenacious.text" },
	"wary": { "name": "crown.wary.name", "text": "crown.wary.text" },
	"nimble": { "name": "crown.nimble.name", "text": "crown.nimble.text" },
	"unyielding": { "name": "crown.unyielding.name", "text": "crown.unyielding.text" },
	"frenzied": { "name": "crown.frenzied.name", "text": "crown.frenzied.text" },
	"venomous": { "name": "crown.venomous.name", "text": "crown.venomous.text" },
	"thorny": { "name": "crown.thorny.name", "text": "crown.thorny.text" },
	"sundering": { "name": "crown.sundering.name", "text": "crown.sundering.text" },
	"cunning": { "name": "crown.cunning.name", "text": "crown.cunning.text" },
	"sweeping": { "name": "crown.sweeping.name", "text": "crown.sweeping.text" },
	"flurry": { "name": "crown.flurry.name", "text": "crown.flurry.text" },
	"commanding": { "name": "crown.commanding.name", "text": "crown.commanding.text" },
	"vanguard": { "name": "crown.vanguard.name", "text": "crown.vanguard.text" },
	"bounty": { "name": "crown.bounty.name", "text": "crown.bounty.text" },
	"thick": { "name": "crown.thick.name", "text": "crown.thick.text" },


	"shield_split": { "name": "crown.shield_split.name", "text": "crown.shield_split.text" },

	"stunning": { "name": "crown.stunning.name", "text": "crown.stunning.text" },
}


const CONFLICTS:= [["thick", "armored"], ["thick", "giant"], ["armored", "giant"], ["nimble", "wary"], ["tenacious", "unyielding"], ["cunning", "sweeping"],
	["sundering", "shield_split"]]



static func eligible(type_id: String) -> bool:
	var type: Dictionary = EnemyTypes.TYPES[type_id]
	if type.get("magic", false) or type["tier"] <= 0 or type_id == "army_smith":
		return false
	return type["pattern"].any(func(action): return action.has("damage") and not action.has("repair"))



static func allowed(crown: String, type_id: String) -> bool:
	var type: Dictionary = EnemyTypes.TYPES[type_id]
	var traits: Dictionary = type.get("traits", {})
	var pattern: Array = type["pattern"]
	var ranged: bool = type.get("reach", 1) >= Reach.RANGED
	match crown:
		"armored":
			return type_id != "rusted_armor"
		"thick":
			return not traits.has("sturdy")
		"tenacious":
			return not traits.has("regen")
		"unyielding":
			return type_id != "rusted_armor" and not traits.has("rise")
		"venomous":
			return not pattern.any(func(action): return action.get("player_statuses", {}).has("poison") or action.get("all_statuses", {}).has("poison"))
		"thorny":
			return not ranged

		"sundering", "shield_split":
			return EnemyTypes.guard_breaks_in(pattern).is_empty()

		"stunning":
			return EnemyTypes.daze_enabled and pattern.any(func(action): return action.has("damage")) and not EnemyTypes.dazes_in(EnemyTypes.with_daze(type_id, pattern))
		"cunning":
			return not pattern.any(func(action): return action.get("target_back", false))
		"sweeping":
			return not ranged and not pattern.any(func(action): return action.has("damage_all"))
		"flurry":
			return not pattern.any(func(action): return action.get("hits", 1) > 1)
	return true



static func roll(type_id: String, count: int) -> Array:
	var picked:= []

	var pool: Array = CROWNS.keys().filter(func(id): return allowed(id, type_id) and Records.crown_open(id))
	pool.shuffle()
	for id in pool:
		if picked.size() >= count:
			break
		if not CONFLICTS.any(func(pair): return id in pair and (pair[0] in picked or pair[1] in picked)):
			picked.append(id)
	return picked



static func roll_plain(type_id: String) -> Array:
	var pool: Array = CROWNS.keys().filter(func(id): return id != "giant" and allowed(id, type_id) and Records.crown_open(id))
	return [pool.pick_random()] if not pool.is_empty() else []





const ALLY_CROWNS:= ["armored", "giant", "tenacious", "wary", "nimble", "unyielding", "frenzied", "venomous", "thorny", "sundering",
	"sweeping", "flurry", "commanding", "shield_split", "thick", "stunning"]

const ALLY_OFFERS:= 3

const ALLY_COLOR:= Color(0.55, 0.8, 1.0)



static func roll_ally() -> Array:
	var pool: Array = ALLY_CROWNS.duplicate()
	pool.shuffle()
	return pool.slice(0, ALLY_OFFERS)



static func ally_text(crown: String, tier: int = 0) -> String:
	if not CROWNS.has(crown):
		return ""
	var n:= 0
	match crown:
		"venomous":
			n = ally_venom(tier) if tier > 0 else 0
		"thorny":
			n = by_tier(tier) if tier > 0 else 0
		"thick":
			n = THICK_BY_TIER[clampi(tier, 1, THICK_BY_TIER.size()) - 1] if tier > 0 else 0
	if n > 0:
		return L.t("crown.ally.%s.tier_text" % crown, { "n": n })
	return L.t("crown.ally.%s.text" % crown)



static func ally_chip(crown: String, tier: int, size: int = 20) -> Control:
	var chip:= Icons.chip("crown_" + crown, L.t("crown.ally.chip_title", { "name": crown_name(crown) }), ally_text(crown, tier), size, Icons.ROUND, ALLY_COLOR)
	chip.name = "AllyCrown"
	return chip



static func prefix(crowns: Array) -> String:
	return L.t("crown.sep").join(crowns.map(func(id): return crown_name(id)))



static func crown_name(id: String) -> String:
	return L.t(CROWNS[id]["name"]) if CROWNS.has(id) else ""



static func elite_name(type_id: String, crowns: Array) -> String:
	return L.t("crown.elite_name", { "crowns": prefix(crowns), "name": EnemyTypes.type_name(type_id) })



static func elite_hp(base_hp: int, crowns: Array) -> int:
	return roundi(base_hp * (GIANT_HP_PERCENT if "giant" in crowns else ELITE_HP_PERCENT) / 100.0)



static func by_tier(tier: int) -> int:
	return TIER_TABLE[clampi(tier, 1, TIER_TABLE.size()) - 1]



const ALLY_VENOM_TABLE:= [2, 2, 3, 4, 5]


static func ally_venom(tier: int) -> int:
	return ALLY_VENOM_TABLE[clampi(tier, 1, ALLY_VENOM_TABLE.size()) - 1]



const ENEMY_VENOM_TABLE:= [2, 2, 3, 4, 5]


static func enemy_venom(tier: int) -> int:
	return ENEMY_VENOM_TABLE[clampi(tier, 1, ENEMY_VENOM_TABLE.size()) - 1]



static func armor_bonus(max_hp: int) -> int:
	return maxi(roundi(max_hp * 0.4), 1)



static func describe(crown: String, tier: int) -> String:
	var text: String = L.t(CROWNS[crown]["text"])
	if crown == "venomous":
		text = L.t("crown.venomous.tier_text", { "n": enemy_venom(tier) })
	elif crown == "thorny":
		text = L.t("crown.thorny.tier_text", { "n": by_tier(tier) })
	return text



static func chips(crowns: Array, tier: int, size: int = 20) -> Array:
	var made:= []
	for id in crowns:
		made.append(Icons.chip("crown_" + id, L.t("crown.chip_title", { "name": crown_name(id) }), describe(id, tier), size, Icons.ROUND, Color(1.0, 0.82, 0.3)))
	return made
