class_name Epithets
extends RefCounted

const Battle:= preload("res://scripts/battle.gd")
















const UNDYING_HP:= 3
const HUNDRED_KILLS:= 20
const IRON_WALL_PREVENTED:= 50
const QUICK_KILLS:= 2
const UNSCATHED_BATTLES:= 3
const OLD_HAND_BATTLES:= 8
const WITNESS_DEATHS:= 3
const FIRST_SPEAR_BATTLES:= 3
const REARGUARD_BATTLES:= 5
const PENNILESS_BATTLES:= 3
const DRAGONS:= ["dr_body", "dr_wyvern"]
const BEARS:= ["bear", "man_eater"]


static var enabled:= true

const EPITHETS:= {

	"foundling": { "name": "epithet.foundling.name", "how": "epithet.foundling.how" },

	"oath_heir": { "name": "epithet.oath_heir.name", "how": "epithet.oath_heir.how" },

	"half_twin": { "name": "epithet.half_twin.name", "how": "epithet.half_twin.how" },
	"dragon_slayer": { "name": "epithet.dragon_slayer.name", "how": "epithet.dragon_slayer.how" },
	"head_taker": { "name": "epithet.head_taker.name", "how": "epithet.head_taker.how" },

	"debt_dodger": { "name": "epithet.debt_dodger.name", "how": "epithet.debt_dodger.how" },
	"undying": { "name": "epithet.undying.name", "how": "epithet.undying.how" },
	"hundred": { "name": "epithet.hundred.name", "how": "epithet.hundred.how" },
	"iron_wall": { "name": "epithet.iron_wall.name", "how": "epithet.iron_wall.how" },
	"avenger": { "name": "epithet.avenger.name", "how": "epithet.avenger.how" },

	"serpent_slayer": { "name": "epithet.serpent_slayer.name", "how": "epithet.serpent_slayer.how" },
	"tenacious": { "name": "epithet.tenacious.name", "how": "epithet.tenacious.how" },

	"mourner": { "name": "epithet.mourner.name", "how": "epithet.mourner.how" },
	"witch_hunter": { "name": "epithet.witch_hunter.name", "how": "epithet.witch_hunter.how" },
	"beast_slayer": { "name": "epithet.beast_slayer.name", "how": "epithet.beast_slayer.how" },
	"quick": { "name": "epithet.quick.name", "how": "epithet.quick.how" },
	"first_spear": { "name": "epithet.first_spear.name", "how": "epithet.first_spear.how" },
	"unscathed": { "name": "epithet.unscathed.name", "how": "epithet.unscathed.how" },
	"penniless": { "name": "epithet.penniless.name", "how": "epithet.penniless.how" },
	"rearguard": { "name": "epithet.rearguard.name", "how": "epithet.rearguard.how" },
	"old_hand": { "name": "epithet.old_hand.name", "how": "epithet.old_hand.how" },

	"duel_champion": { "name": "epithet.duel_champion.name", "how": "epithet.duel_champion.how" },
}




static func earned(merc: Merc, deed: Dictionary, last_one: bool, taken: Array = []) -> String:
	if not enabled:
		return ""
	var kills: Array = deed.get("kills", [])
	var met:= {
		"dragon_slayer": kills.any(func(id): return id in DRAGONS),
		"head_taker": deed.get("leader", false) and not kills.any(func(id): return id in DRAGONS),
		"undying": merc.hp <= UNDYING_HP,
		"hundred": merc.kills >= HUNDRED_KILLS,
		"iron_wall": merc.prevented >= IRON_WALL_PREVENTED,
		"avenger": deed.get("avenged", false),
		"tenacious": last_one,
		"witch_hunter": kills.any(func(id): return EnemyTypes.TYPES.get(id, {}).get("magic", false)),
		"beast_slayer": kills.any(func(id): return id in BEARS),
		"quick": deed.get("best_turn", 0) >= QUICK_KILLS,
		"unscathed": merc.unhurt_streak >= UNSCATHED_BATTLES,
		"old_hand": merc.battles_survived >= OLD_HAND_BATTLES,
		"debt_dodger": deed.get("collector", false),
		"mourner": deed.get("witnessed", 0) >= WITNESS_DEATHS,
		"first_spear": merc.first_kills >= FIRST_SPEAR_BATTLES,
		"penniless": merc.broke_streak >= PENNILESS_BATTLES,
		"rearguard": merc.rear_streak >= REARGUARD_BATTLES,
	}

	for id in EPITHETS:
		if met.get(id, false) and id not in taken:
			return id
	return ""




static func taken(merc: Merc) -> Array:
	var ids:= []
	for other in Battle.party:
		if other != merc and not other.is_dead() and other.epithet != "":
			ids.append(other.epithet)
	for entry in Run.fallen_log:
		if entry.get("epithet", "") != "":
			ids.append(entry["epithet"])
	return ids




static func epithet_name(id: String) -> String:
	return L.t(EPITHETS.get(id, {}).get("name", ""))



static func epithet_how(id: String) -> String:
	return L.t(EPITHETS.get(id, {}).get("how", ""))



static func describe(id: String) -> String:
	if not EPITHETS.has(id):
		return ""
	return L.t("epithet.describe", { "name": epithet_name(id), "how": epithet_how(id) })
