class_name Calamities
extends RefCounted














const MID_BATTLE:= 5
const FINAL_BATTLE:= 10

const MID_REWARD:= 120
const SECOND_REWARD_PERCENT:= 150
const MID_MERIT:= 6


const FINAL_REWARD:= 240
const FINAL_MERIT:= 8

const KINDS:= ["van", "mid", "final"]
const KIND_NAMES:= { "van": "calamity.kind.van", "mid": "calamity.kind.mid", "final": "calamity.kind.final" }

const CALAMITY_MONSTER_CHANCE:= 50




const CALAMITIES:= {
	"black_banner": {
		"name": "calamity.black_banner.name", "ready": true,
		"edict": "calamity.black_banner.edict",
		"omen": "calamity.black_banner.omen",
		"aftershock": "calamity.black_banner.aftershock",
		"story": "calamity.black_banner.story",
		"van": { "name": "calamity.black_banner.van.name", "encounter": ["bb_scout", "bb_scout", "bb_scout_chief"], "leader": 2 },
		"mid": { "name": "calamity.black_banner.mid.name", "encounter": ["bb_soldier", "bb_soldier", "bb_bannerman", "bb_crossbow"], "leader": 2 },
		"final": { "name": "calamity.black_banner.final.name", "encounter": ["bb_veteran", "bb_bannerman", "bb_captain", "bb_crossbow", "bb_crossbow"], "leader": 2 },
	},
	"green_tide": {
		"name": "calamity.green_tide.name", "ready": true, "monster_faction": "greenskin",
		"edict": "calamity.green_tide.edict",
		"omen": "calamity.green_tide.omen",
		"aftershock": "calamity.green_tide.aftershock",
		"story": "calamity.green_tide.story",
		"van": { "name": "calamity.green_tide.van.name", "encounter": ["gs_forest_wolf", "gs_forest_wolf", "gs_wolf_master"], "leader": 2 },
		"mid": { "name": "calamity.green_tide.mid.name", "encounter": ["gs_warchief", "gs_wolf_rider", "gs_wolf_rider", "gs_wolf_rider"], "leader": 0 },
		"final": { "name": "calamity.green_tide.final.name", "encounter": ["gs_berserker", "gs_berserker", "gs_warlord", "gs_wolf_rider", "gs_shaman"], "leader": 2 },
	},
	"dead_march": {
		"name": "calamity.dead_march.name", "ready": true, "monster_faction": "undead",
		"edict": "calamity.dead_march.edict",
		"omen": "calamity.dead_march.omen",
		"aftershock": "calamity.dead_march.aftershock",
		"story": "calamity.dead_march.story",
		"van": { "name": "calamity.dead_march.van.name", "encounter": ["ud_dug_corpse", "ud_dug_corpse", "ud_bell_ringer"], "leader": 2 },
		"mid": { "name": "calamity.dead_march.mid.name", "encounter": ["ud_corpse", "ud_corpse", "ud_archer", "ud_acolyte"], "leader": 3 },
		"final": { "name": "calamity.dead_march.final.name", "encounter": ["ud_headless", "ud_corpse", "ud_king", "ud_archer", "ud_archer"], "leader": 2 },
	},
	"dragon": {
		"name": "calamity.dragon.name", "ready": true,
		"edict": "calamity.dragon.edict",
		"omen": "calamity.dragon.omen",
		"aftershock": "calamity.dragon.aftershock",
		"story": "calamity.dragon.story",
		"van": { "name": "calamity.dragon.van.name", "encounter": ["dr_cultist", "dr_cultist", "dr_priest"], "leader": 2 },
		"mid": { "name": "calamity.dragon.mid.name", "encounter": ["dr_cultist", "dr_cultist", "dr_cultist", "dr_wyvern"], "leader": 3 },
		"final": { "name": "calamity.dragon.final.name", "encounter": ["dr_cultist", "dr_cultist", "dr_head", "dr_body", "dr_tail"], "leader": 3 },
	},
}



static func ready_ids() -> Array:
	var ids:= []
	for id in CALAMITIES:
		if CALAMITIES[id]["ready"]:
			ids.append(id)
	return ids




const WEIGHT_UNSEEN:= 4.0
const WEIGHT_UNBEATEN:= 2.0
const WEIGHT_BEATEN:= 1.0
const SAME_AS_LAST_RATE:= 0.5




static func roll() -> String:
	var open:= Records.open_calamities()
	var ids: Array = ready_ids().filter(func(id): return id in open)
	var fresh: Array = uncleared(ids)
	if not fresh.is_empty():
		ids = fresh
	if ids.size() <= 1 or Run.first_run:
		return ids.pick_random()
	var weights:= roll_weights(ids)
	var total:= 0.0
	for id in ids:
		total += weights[id]
	var at:= randf() * total
	for id in ids:
		at -= weights[id]
		if at < 0.0:
			return id
	return ids.back()




static func uncleared(ids: Array) -> Array:
	Records._ensure_loaded()
	var clears: Dictionary = Records.data.get("calamity_clears", {})
	if ready_ids().all(func(id): return int(clears.get(id, 0)) > 0):
		return ids
	return ids.filter(func(id): return int(clears.get(id, 0)) <= 0)



static func roll_weights(ids: Array) -> Dictionary:
	Records._ensure_loaded()
	var met:= {}
	var history: Array = Records.data.get("history", [])

	var last: String = String(history[0].get("calamity", "")) if not history.is_empty() and history[0] is Dictionary else ""
	for entry in history:
		if entry is Dictionary:
			met[String(entry.get("calamity", ""))] = true
	var clears: Dictionary = Records.data.get("calamity_clears", {})
	var weights:= {}
	for id in ids:
		var weight:= WEIGHT_UNSEEN
		if int(clears.get(id, 0)) > 0:
			weight = WEIGHT_BEATEN
		elif met.has(id):
			weight = WEIGHT_UNBEATEN
		if id == last and ids.size() > 1:
			weight *= SAME_AS_LAST_RATE
		weights[id] = weight
	return weights




static func boss_kind(stage: int) -> String:
	if stage + 1 == MID_BATTLE:
		return "mid"
	if stage + 1 == FINAL_BATTLE:
		return "final"
	return ""


static func is_boss(stage: int) -> bool:
	return boss_kind(stage) != ""




static func boss_contract(calamity_id: String, kind: String) -> Dictionary:
	var boss: Dictionary = CALAMITIES[calamity_id][kind]
	var reward:= 0
	if kind == "van":

		reward = 0 if Run.advance_taken else MID_REWARD
	elif kind == "mid":
		reward = MID_REWARD * SECOND_REWARD_PERCENT / 100
	elif kind == "final":
		reward = FINAL_REWARD

	var fitting:= ""
	if kind == "van":
		fitting = Run.mid_fitting
	elif kind == "mid":
		fitting = Fittings.MID_DROPS.filter(func(id): return id != Run.mid_fitting).pick_random()
	return {

		"name": L.t("calamity.boss_name", { "kind": kind_name(kind), "name": L.t(boss["name"]) }),
		"encounter": boss["encounter"],
		"skulls": 3,
		"reward": reward,
		"merit": FINAL_MERIT if kind == "final" else MID_MERIT,
		"weapons": {},
		"boss": kind,
		"leader": boss["leader"],

		"loot": { "van": Run.van_loot, "mid": Run.mid_loot }.get(kind, ""),
		"fitting": fitting,
	}





static func final_spoils(party: Array) -> Dictionary:
	var held:= Run.stash.duplicate()
	var fitted:= Run.fittings.duplicate()
	for merc in party:
		held.append_array(merc.gear())
		fitted.append_array(merc.fittings.values())
	var gear_pool: Array = Equipment.masterworks().filter(func(id): return id not in held)
	var fit_pool: Array = Fittings.MID_DROPS.filter(func(id): return id != Run.mid_fitting and id not in fitted)
	if fit_pool.is_empty():
		fit_pool = Fittings.MID_DROPS.filter(func(id): return id != Run.mid_fitting)
	var spoils:= { "gear": gear_pool.pick_random() if not gear_pool.is_empty() else "", "fitting": fit_pool.pick_random() if not fit_pool.is_empty() else "" }
	if spoils["gear"] != "":
		Run.stash.append(spoils["gear"])
	if spoils["fitting"] != "":
		Run.fittings.append(spoils["fitting"])
		Records.note_fitting(spoils["fitting"])
	return spoils



const UNKNOWN_NAME:= "calamity.unknown_name"
const UNKNOWN_HINT:= "calamity.unknown_hint"



const UNSEEN_LINE:= "calamity.unseen_line"




static func leader_known(contract: Dictionary) -> bool:
	if not contract.has("boss") or contract.get("open", false) or contract.get("gate", "") != "" or not contract.has("encounter"):
		return true
	var leader: int = contract.get("leader", 0)
	if leader < 0 or leader >= contract["encounter"].size():
		return true
	return Records.boss_known(contract["encounter"][leader])




static func preview_name(contract: Dictionary) -> String:

	if not contract.has("boss") or contract.get("open", false) or contract.get("gate", "") == "serpent" or Records.boss_known(contract["encounter"][contract.get("leader", 0)]):
		return contract["name"]
	return L.t("calamity.boss_name", { "kind": kind_name(contract["boss"]) if KIND_NAMES.has(contract["boss"]) else L.t("calamity.gate"), "name": L.t(UNKNOWN_NAME) })



static func appears_in(type_id: String) -> PackedStringArray:
	var lines: PackedStringArray = []
	for id in CALAMITIES:
		for kind in KINDS:
			if type_id in CALAMITIES[id][kind]["encounter"]:
				lines.append(L.t("calamity.appears_in." + kind, { "name": calamity_name(id) }))
	return lines



static func calamity_name(id: String, fallback: String = "") -> String:
	return L.t(CALAMITIES[id]["name"]) if CALAMITIES.has(id) else fallback



static func calamity_text(id: String, field: String) -> String:
	return L.t(CALAMITIES[id][field]) if CALAMITIES.has(id) else ""



static func shown(id: String) -> Dictionary:
	var copy: Dictionary = CALAMITIES.get(id, {}).duplicate(true)
	for field in ["name", "edict", "omen", "aftershock", "story"]:
		if copy.has(field):
			copy[field] = L.t(copy[field])
	for kind in KINDS:
		if copy.has(kind) and copy[kind].has("name"):
			copy[kind]["name"] = L.t(copy[kind]["name"])
	return copy



static func kind_name(kind: String) -> String:
	return L.t(KIND_NAMES[kind]) if KIND_NAMES.has(kind) else ""
