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
const POWDER_KILLS:= 2
const TRAP_KILLS:= 5
const POISON_KILLS:= 3
const STEALS:= 10
const STUNS:= 10
const SHIELD_GIVEN:= 40
const SCARRED_DAMAGE:= 200
const REVIVES:= 3
const FOUNDER_MAPS:= 2
const CHEAP_MAPS:= 1
const RALLIES:= 10
const STRONG_ARM_HIT:= 30
# 地図を越えたときに見るもの
const MAP_EPITHETS:= ["founder", "cheap"]


static var enabled:= true

# 条件を同時に満たしたときは、この並びで先のもの（珍しいもの）が付く
const EPITHETS:= {
	# 出来事で付くもの
	"foundling": { "name": "epithet.foundling.name", "how": "epithet.foundling.how" },
	"oath_heir": { "name": "epithet.oath_heir.name", "how": "epithet.oath_heir.how" },
	"half_twin": { "name": "epithet.half_twin.name", "how": "epithet.half_twin.how" },
	# 特定の敵を倒すもの
	"dragon_slayer": { "name": "epithet.dragon_slayer.name", "how": "epithet.dragon_slayer.how" },
	"serpent_slayer": { "name": "epithet.serpent_slayer.name", "how": "epithet.serpent_slayer.how" },
	"head_taker": { "name": "epithet.head_taker.name", "how": "epithet.head_taker.how" },
	"debt_dodger": { "name": "epithet.debt_dodger.name", "how": "epithet.debt_dodger.how" },
	"witch_hunter": { "name": "epithet.witch_hunter.name", "how": "epithet.witch_hunter.how" },
	"beast_slayer": { "name": "epithet.beast_slayer.name", "how": "epithet.beast_slayer.how" },
	# 1回の戦闘で決まるもの
	"powder": { "name": "epithet.powder.name", "how": "epithet.powder.how" },
	"strong_arm": { "name": "epithet.strong_arm.name", "how": "epithet.strong_arm.how" },
	"quick": { "name": "epithet.quick.name", "how": "epithet.quick.how" },
	"avenger": { "name": "epithet.avenger.name", "how": "epithet.avenger.how" },
	"undying": { "name": "epithet.undying.name", "how": "epithet.undying.how" },
	"tenacious": { "name": "epithet.tenacious.name", "how": "epithet.tenacious.how" },
	"shield": { "name": "epithet.shield.name", "how": "epithet.shield.how" },
	"iron_wall": { "name": "epithet.iron_wall.name", "how": "epithet.iron_wall.how" },
	"patient": { "name": "epithet.patient.name", "how": "epithet.patient.how" },
	"mourner": { "name": "epithet.mourner.name", "how": "epithet.mourner.how" },
	# 累計で決まるもの
	"hundred": { "name": "epithet.hundred.name", "how": "epithet.hundred.how" },
	"trapper": { "name": "epithet.trapper.name", "how": "epithet.trapper.how" },
	"poisoner": { "name": "epithet.poisoner.name", "how": "epithet.poisoner.how" },
	"light_fingers": { "name": "epithet.light_fingers.name", "how": "epithet.light_fingers.how" },
	"binder": { "name": "epithet.binder.name", "how": "epithet.binder.how" },
	"rallier": { "name": "epithet.rallier.name", "how": "epithet.rallier.how" },
	"seven_falls": { "name": "epithet.seven_falls.name", "how": "epithet.seven_falls.how" },
	"scarred": { "name": "epithet.scarred.name", "how": "epithet.scarred.how" },
	"first_spear": { "name": "epithet.first_spear.name", "how": "epithet.first_spear.how" },
	# 生き延びて決まるもの
	"unscathed": { "name": "epithet.unscathed.name", "how": "epithet.unscathed.how" },
	"penniless": { "name": "epithet.penniless.name", "how": "epithet.penniless.how" },
	"rearguard": { "name": "epithet.rearguard.name", "how": "epithet.rearguard.how" },
	"founder": { "name": "epithet.founder.name", "how": "epithet.founder.how" },
	"cheap": { "name": "epithet.cheap.name", "how": "epithet.cheap.how" },
	"old_hand": { "name": "epithet.old_hand.name", "how": "epithet.old_hand.how" },
	# 町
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
		"powder": int(deed.get("powder_best", 0)) >= POWDER_KILLS,
		"strong_arm": int(deed.get("best_hit", 0)) >= STRONG_ARM_HIT,
		"shield": int(deed.get("shield_given", 0)) >= SHIELD_GIVEN,
		"patient": deed.get("fatigue_started", false),
		"trapper": EpithetDeeds.count(merc, "trap_kills") >= TRAP_KILLS,
		"poisoner": EpithetDeeds.count(merc, "poison_kills") >= POISON_KILLS,
		"light_fingers": EpithetDeeds.count(merc, "steals") >= STEALS,
		"binder": EpithetDeeds.count(merc, "stuns") >= STUNS,
		"rallier": EpithetDeeds.count(merc, "rallies") >= RALLIES,
		"seven_falls": EpithetDeeds.count(merc, "revives") >= REVIVES,
		"scarred": EpithetDeeds.count(merc, "hp_taken") >= SCARRED_DAMAGE,
	}

	for id in EPITHETS:
		if met.get(id, false) and id not in taken:
			return id
	return ""




# 地図を越えたとき（古参の・安上がりの）。越えた数を足し、付いた二つ名を返す（付かなければ ""）
static func cross_map(merc: Merc) -> String:
	if merc.is_dead():
		return ""
	merc.add_history("ep_maps", 1)
	if not enabled or merc.epithet != "" or Notables.has(merc.notable):
		return ""
	var maps: int = int(merc.history.get("ep_maps", 0))
	var met:= {
		"founder": int(merc.history.get("ep_founder", 0)) > 0 and maps >= FOUNDER_MAPS,
		"cheap": merc.tier <= merc.started_tier and maps >= CHEAP_MAPS,
	}
	var taken_now:= taken(merc)
	for id in EPITHETS:
		if met.get(id, false) and id not in taken_now:
			merc.set_epithet(id)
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
