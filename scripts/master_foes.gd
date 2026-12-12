class_name MasterFoes
extends RefCounted









const HP_SCALE:= 1.3
const HIT_SCALE:= 1.3
const ARMOR_PERCENT:= 30
const LATE_SCALE:= 1.3

const TECH_TURN:= 2

const GOLD:= Color(1.0, 0.82, 0.3)

const SCALED_KEYS:= ["damage", "block", "allies_block", "heal_all", "poison_spread"]








const TECHS:= {
	"unbroken_plate": { "action": { "self_repair": true, "self_statuses": { "brace": 1 } } },
	"dragon_scale": { "action": { "block": 20, "self_statuses": { "thorns": 3 } } },
	"headsman_axe": { "action": { "damage": 24, "execute_double": true } },
	"kings_bow": { "action": { "damage": 10, "hits": 2, "target_back": true } },
	"giant_spear": { "action": { "damage": 16, "sweep": true, "ignore_sturdy": true } },
	"thief_cloak": { "action": { "self_statuses": { "dodge": 2 } } },
	"veteran_shield": { "action": { "allies_block": 15 } },
	"nameless_blade": { "action": { "damage": 6, "hits": 3 } },
	"ambush_dagger": { "action": { "damage": 18, "pierce": true } },
	"castle_mallet": { "action": { "smash_fences": true }, "fallback": { "damage": 18, "target_front": true } },
	"unfallen_banner": { "action": { "allies_cleanse": ["weak", "vulnerable"], "allies_statuses": { "strength": 2 } } },
	"charge_lance": { "action": { "damage": 20, "rush_front": true, "target_front": true } },
	"siege_crossbow": { "action": { "damage": 25, "pierce": true } },
	"viper_fang": { "action": { "poison_spread": 5 } },
	"mirror_mail": { "action": { "block": 15, "provoke": "one" } },
	"spiral_shield": { "action": { "block": 25, "melee_reflect": 50 } },
	"rustless_sword": { "action": { "damage": 14, "hits": 2, "phase": true } },
	"martyr_mail": { "action": { "heal_all": 15 } },
	"earth_splitter": { "action": { "damage": 20, "sweep": true, "armor_break": true } },
	"ram_head": { "action": { "damage": 22, "target_front": true, "fence_break": true } },

	"wp_moon_bow": { "action": { "damage": 7, "hits": 3 } },
	"wp_night_shriek": { "action": { "damage": 12, "player_statuses": { "bleed": 4 } } },
	"wp_master_square": { "action": { "block": 20 } },
	"ar_night_wind": { "action": { "self_statuses": { "dodge": 2 } } },
	"ar_old_warrior": { "action": { "self_statuses": { "brace": 1, "strength": 2 } } },
}



static func has_tech(id: String) -> bool:
	return TECHS.has(id)



static func tech_name(id: String) -> String:
	return L.t("mf.%s.name" % id) if TECHS.has(id) else ""



static func tech_on(act: int) -> bool:
	return act >= 1



static func scale_for(act: int) -> float:
	return LATE_SCALE if act >= 2 else 1.0



static func tech_action(id: String, act: int, fences: int = 0) -> Dictionary:
	if not TECHS.has(id):
		return {}
	var info: Dictionary = TECHS[id]
	var action: Dictionary = (info["fallback"] if info.has("fallback") and info["action"].get("smash_fences", false) and fences <= 0 else info["action"]).duplicate(true)
	var scale:= scale_for(act)
	for key in SCALED_KEYS:
		if action.has(key):
			action[key] = maxi(roundi(int(action[key]) * scale), 1)
	action["label"] = "mf.%s.name" % id
	action["master"] = id
	return action



static func tech_text(id: String, act: int) -> String:
	if not TECHS.has(id):
		return ""
	var nums:= {}
	var info: Dictionary = TECHS[id]
	for source in [info.get("fallback", {}), info["action"]]:
		for key in SCALED_KEYS:
			if source.has(key):
				nums[key] = maxi(roundi(int(source[key]) * scale_for(act)), 1)
	return L.t("mf.%s.text" % id, nums)



static func tip(id: String, act: int) -> String:
	if not tech_on(act) or not TECHS.has(id):
		return L.t("mf.tip_plain", { "item": Equipment.item_name(id) })
	return L.t("mf.tip", { "item": Equipment.item_name(id), "tech": tech_name(id), "turn": TECH_TURN, "text": tech_text(id, act) })



static func banner_text(id: String) -> String:
	return L.t("mf.banner", { "item": Equipment.item_name(id), "tech": tech_name(id) })



static func setup(enemy: Enemy, act: int, armor_on: bool = true) -> void:
	var id:= enemy.master_gear
	if id == "" or not Equipment.ITEMS.has(id):
		return
	enemy.max_hp = maxi(ceili(enemy.max_hp * HP_SCALE - 0.001), 1)
	enemy.hp = enemy.max_hp
	if not tech_on(act):
		return
	if Equipment.ITEMS[id]["slot"] == Equipment.WEAPON:
		var scaled:= []
		for action: Dictionary in enemy.pattern:
			var copy:= action.duplicate(true)
			for key in Enemy.HIT_KEYS:
				if copy.has(key):
					copy[key] = Enemy.power_scaled(int(copy[key]), HIT_SCALE)
			scaled.append(copy)
		enemy.pattern = scaled
	elif armor_on:
		var extra:= maxi(enemy.max_hp * ARMOR_PERCENT / 100, 1)
		enemy.armor += extra
		enemy.base_armor += extra
	if TECHS.has(id):
		enemy.master_tech = { "id": id }



static func arm_contract(contract: Dictionary) -> void:
	var elite: Dictionary = contract.get("elite", {})
	if elite.is_empty() or elite.get("master_crown", false):
		return
	var encounter: Array = contract.get("encounter", [])
	var index:= int(elite.get("index", -1))
	if index < 0 or index >= encounter.size():
		return
	var crowns: Array = elite.get("crowns", [])
	var more:= extra_crown(String(encounter[index]), crowns)
	if more != "":
		crowns.append(more)
		elite["crowns"] = crowns
	elite["master_crown"] = true



static func extra_crown(type_id: String, crowns: Array) -> String:
	var pool: Array = Crowns.CROWNS.keys().filter(func(id): return id not in crowns and Crowns.allowed(id, type_id) and Records.crown_open(id) \
		and not Crowns.CONFLICTS.any(func(pair): return id in pair and (pair[0] in crowns or pair[1] in crowns)))
	return pool.pick_random() if not pool.is_empty() else ""
