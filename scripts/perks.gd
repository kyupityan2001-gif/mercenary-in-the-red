class_name Perks
extends RefCounted































const ONCE_STATS:= ["kill_energy", "kill_draw", "move_enemy_block", "move_enemy_damage", "tech_draw"]

const PERKS:= {

	"shield_sense": { "name": "perk.shield_sense.name", "text": "perk.shield_sense.text", "front_guard": 2, "tiers": { "front_guard": [2, 4, 6] } },
	"cut_in": { "name": "perk.cut_in.name", "text": "perk.cut_in.text", "front_enemy_damage": 3 },
	"spear_range": { "name": "perk.spear_range.name", "text": "perk.spear_range.text", "rear_damage": 2 },
	"raised_banner": { "name": "perk.raised_banner.name", "text": "perk.raised_banner.text", "neighbor_damage": 2, "tiers": { "neighbor_damage": [2, 3, 4] } },
	"long_range": { "name": "perk.long_range.name", "text": "perk.long_range.text", "back_damage": 2, "tiers": { "back_damage": [2, 2, 3] } },
	"poison_lore": { "name": "perk.poison_lore.name", "text": "perk.poison_lore.text", "poisoned_damage": 3, "tiers": { "poisoned_damage": [3, 4, 5] } },

	"sw_parry_lore": { "name": "perk.sw_parry_lore.name", "text": "perk.sw_parry_lore.text", "text5": "perk.sw_parry_lore.text5", "parry_draw": 1, "tiers": { "parry_draw": [1, 2, 2], "parry_regain": [0, 0, 2] } },
	"cv_charge_lore": { "name": "perk.cv_charge_lore.name", "text": "perk.cv_charge_lore.text", "charge_block": 2, "tiers": { "charge_block": [2, 3, 4] } },
	"sp_break_lore": { "name": "perk.sp_break_lore.name", "text": "perk.sp_break_lore.text", "shove_block": 3, "tiers": { "shove_block": [3, 5, 7] } },
	"dg_back_lore": { "name": "perk.dg_back_lore.name", "text": "perk.dg_back_lore.text", "behind_damage": 2, "tiers": { "behind_damage": [2, 3, 4] } },

	"sh_strike": { "name": "perk.sh_strike.name", "text": "perk.sh_strike.text", "knock_bonus": 1 },
	"sw_bare_edge": { "name": "perk.sw_bare_edge.name", "text": "perk.sw_bare_edge.text", "bare_damage": 2 },
	"sw_read": { "name": "perk.sw_read.name", "text": "perk.sw_read.text", "turn_parry": 3 },
	"cv_gallop": { "name": "perk.cv_gallop.name", "text": "perk.cv_gallop.text", "charge_plus": 1 },
	"sp_breaker": { "name": "perk.sp_breaker.name", "text": "perk.sp_breaker.text", "moved_enemy_damage": 6 },
	"bn_under": { "name": "perk.bn_under.name", "text": "perk.bn_under.text", "lasting_ally_damage": 1 },
	"sd_weak_spot": { "name": "perk.sd_weak_spot.name", "text": "perk.sd_weak_spot.text", "weak_damage": 4 },
	"lb_quiver": { "name": "perk.lb_quiver.name", "text": "perk.lb_quiver.text", "start_arrows": 3 },
	"lb_rapid": { "name": "perk.lb_rapid.name", "text": "perk.lb_rapid.text", "arrow_damage": 1 },
	"dg_back": { "name": "perk.dg_back.name", "text": "perk.dg_back.text", "behind_damage": 4 },
	"dg_shadow_walk": { "name": "perk.dg_shadow_walk.name", "text": "perk.dg_shadow_walk.text", "behind_shift": 1 },
	"dg_blood": { "name": "perk.dg_blood.name", "text": "perk.dg_blood.text", "bleed_damage": 3 },
	"th_nose": { "name": "perk.th_nose.name", "text": "perk.th_nose.text", "clue_cap": 7, "loot_cap": 12 },

	"heavy_armor": { "name": "perk.heavy_armor.name", "text": "perk.heavy_armor.text", "armor": 10 },
	"unyielding": { "name": "perk.unyielding.name", "text": "perk.unyielding.text", "turn_block": 4 },
	"guardian": { "name": "perk.guardian.name", "text": "perk.guardian.text", "ally_block": 4 },

	"brawn": { "name": "perk.brawn.name", "text": "perk.brawn.text", "damage": 3 },
	"follow_up": { "name": "perk.follow_up.name", "text": "perk.follow_up.text", "kill_energy": 1 },
	"reckless_form": { "name": "perk.reckless_form.name", "text": "perk.reckless_form.text", "armor_percent": 50, "damage": 6 },
	"victory_cry": { "name": "perk.victory_cry.name", "text": "perk.victory_cry.text", "kill_draw": 1 },

	"long_shaft": { "name": "perk.long_shaft.name", "text": "perk.long_shaft.text", "reach": 3 },
	"pierce": { "name": "perk.pierce.name", "text": "perk.pierce.text", "pierce_percent": 50 },
	"vanguard": { "name": "perk.vanguard.name", "text": "perk.vanguard.text", "first_turn_damage": 5 },

	"standard": { "name": "perk.standard.name", "text": "perk.standard.text", "start_allies_strength": 1 },
	"tactics": { "name": "perk.tactics.name", "text": "perk.tactics.text", "free_swap": 1 },
	"protector": { "name": "perk.protector.name", "text": "perk.protector.text", "ally_block": 4 },
	"deft_command": { "name": "perk.deft_command.name", "text": "perk.deft_command.text", "tech_draw": 1 },

	"hawk_eye": { "name": "perk.hawk_eye.name", "text": "perk.hawk_eye.text", "damage": 2 },
	"bodkin": { "name": "perk.bodkin.name", "text": "perk.bodkin.text", "pierce_percent": 100 },
	"one_shot": { "name": "perk.one_shot.name", "text": "perk.one_shot.text", "heavy_damage": 6 },

	"venom": { "name": "perk.venom.name", "text": "perk.venom.text", "poison_bonus": 2 },
	"sleight": { "name": "perk.sleight.name", "text": "perk.sleight.text", "first_card_discount": 1 },
	"weak_point": { "name": "perk.weak_point.name", "text": "perk.weak_point.text", "vulnerable_damage": 4 },
	"foresight": { "name": "perk.foresight.name", "text": "perk.foresight.text", "turn_draw": 1 },

	"wild_blood": { "name": "perk.wild_blood.name", "text": "perk.wild_blood.text", "wounded_damage": 2, "tiers": { "wounded_damage": [2, 3, 4] } },
	"adversity": { "name": "perk.adversity.name", "text": "perk.adversity.text", "low_hp_damage": 5 },
	"blood_thirst": { "name": "perk.blood_thirst.name", "text": "perk.blood_thirst.text", "kill_heal": 4 },
	"pain_power": { "name": "perk.pain_power.name", "text": "perk.pain_power.text", "hurt_strength": 1 },

	"mobility": { "name": "perk.mobility.name", "text": "perk.mobility.text", "move_enemy_block": 3 },
	"momentum": { "name": "perk.momentum.name", "text": "perk.momentum.text", "moved_damage": 4 },
	"pursuit": { "name": "perk.pursuit.name", "text": "perk.pursuit.text", "move_enemy_damage": 3 },
	"nimble_feet": { "name": "perk.nimble_feet.name", "text": "perk.nimble_feet.text", "own_swap_free": 1 },

	"ambush": { "name": "perk.ambush.name", "text": "perk.ambush.text", "start_focus": 6, "tiers": { "start_focus": [6, 9, 12] } },
	"composure": { "name": "perk.composure.name", "text": "perk.composure.text", "turn_focus": 4 },
	"honed": { "name": "perk.honed.name", "text": "perk.honed.text", "focus_plus": 2 },
	"first_strike": { "name": "perk.first_strike.name", "text": "perk.first_strike.text", "full_hp_damage": 6 },


	"rg_opening": { "name": "perk.rg_opening.name", "text": "perk.rg_opening.text", "moved_flinched_damage": 2 },
	"rg_many_hands": { "name": "perk.rg_many_hands.name", "text": "perk.rg_many_hands.text", "multi_first_damage": 2 },
	"rg_light": { "name": "perk.rg_light.name", "text": "perk.rg_light.text", "free_swap": 1 },
	"rg_vitals": { "name": "perk.rg_vitals.name", "text": "perk.rg_vitals.text", "vulnerable_damage": 3 },

	"rg_venom_craft": { "name": "perk.rg_venom_craft.name", "text": "perk.rg_venom_craft.text", "poison_bonus": 1, "tiers": { "poison_bonus": [1, 2, 2] } },
	"rg_thick_venom": { "name": "perk.rg_thick_venom.name", "text": "perk.rg_thick_venom.text", "poison_bonus": 2 },
	"rg_venom_body": { "name": "perk.rg_venom_body.name", "text": "perk.rg_venom_body.text", "poison_immune": 1 },
	"rg_venom_eye": { "name": "perk.rg_venom_eye.name", "text": "perk.rg_venom_eye.text", "poisoned_damage": 2 },


	"rg_sticky": { "name": "perk.rg_sticky.name", "text": "perk.rg_sticky.text", "start_loot": 1, "tiers": { "start_loot": [1, 2, 3] } },
	"rg_appraiser": { "name": "perk.rg_appraiser.name", "text": "perk.rg_appraiser.text", "loot_bonus": 15 },
	"rg_quick": { "name": "perk.rg_quick.name", "text": "perk.rg_quick.text", "start_dodge": 2 },
	"rg_glib": { "name": "perk.rg_glib.name", "text": "perk.rg_glib.text", "shop_discount": 20 },


	"en_install": { "name": "perk.en_install.name", "text": "perk.en_install.text", "fence_hp_percent": 30, "tiers": { "fence_hp_percent": [30, 40, 50] } },
	"en_quick_build": { "name": "perk.en_quick_build.name", "text": "perk.en_quick_build.text", "fence_cost_cut": 1 },
	"en_sturdy_timber": { "name": "perk.en_sturdy_timber.name", "text": "perk.en_sturdy_timber.text", "fence_sturdy": 1 },
	"en_defender": { "name": "perk.en_defender.name", "text": "perk.en_defender.text", "fence_turn_block": 2 },

	"en_trap_hand": { "name": "perk.en_trap_hand.name", "text": "perk.en_trap_hand.text", "trap_damage": 3, "tiers": { "trap_damage": [3, 4, 5] } },
	"en_many_traps": { "name": "perk.en_many_traps.name", "text": "perk.en_many_traps.text", "trap_limit": 2 },
	"en_sharp_teeth": { "name": "perk.en_sharp_teeth.name", "text": "perk.en_sharp_teeth.text", "trap_damage": 4 },
	"en_lookout": { "name": "perk.en_lookout.name", "text": "perk.en_lookout.text", "trap_draw": 1 },

	"en_fuse_line": { "name": "perk.en_fuse_line.name", "text": "perk.en_fuse_line.text", "barrel_damage": 3, "tiers": { "barrel_damage": [3, 4, 5] } },
	"en_fire_care": { "name": "perk.en_fire_care.name", "text": "perk.en_fire_care.text", "fire_safe": 1 },
	"en_big_powder": { "name": "perk.en_big_powder.name", "text": "perk.en_big_powder.text", "barrel_full_side": 1 },
	"en_packing": { "name": "perk.en_packing.name", "text": "perk.en_packing.text", "barrel_percent": 30 },


	"necro_bone_master": { "name": "perk.necro_bone_master.name", "text": "perk.necro_bone_master.text" },


	"necro_soul_reaper": { "name": "perk.necro_soul_reaper.name", "text": "perk.necro_soul_reaper.text" },


	"necro_bone_supply": { "name": "perk.necro_bone_supply.name", "text": "perk.necro_bone_supply.text" },
	"necro_dead_command": { "name": "perk.necro_dead_command.name", "text": "perk.necro_dead_command.text" },
	"necro_bone_bond": { "name": "perk.necro_bone_bond.name", "text": "perk.necro_bone_bond.text" },
	"necro_undying_oath": { "name": "perk.necro_undying_oath.name", "text": "perk.necro_undying_oath.text" },

	"necro_soul_hunger": { "name": "perk.necro_soul_hunger.name", "text": "perk.necro_soul_hunger.text" },
	"necro_corpse_pile": { "name": "perk.necro_corpse_pile.name", "text": "perk.necro_corpse_pile.text" },
	"necro_hades_toll": { "name": "perk.necro_hades_toll.name", "text": "perk.necro_hades_toll.text" },
	"necro_offering_rush": { "name": "perk.necro_offering_rush.name", "text": "perk.necro_offering_rush.text" },
}



const REPLACED:= {
	"brawn": "sw_bare_edge", "victory_cry": "sw_read", "pursuit": "cv_gallop", "vanguard": "sp_breaker", "protector": "bn_under",
	"weak_point": "sd_weak_spot", "bodkin": "lb_quiver", "one_shot": "lb_rapid",
	"rg_many_hands": "dg_back", "rg_light": "dg_shadow_walk", "rg_vitals": "dg_blood",
}


static func perk_name(id: String) -> String:
	return L.t(PERKS[id]["name"])



static func tiered(id: String) -> bool:
	return PERKS.get(id, {}).has("tiers")



static func value(id: String, key: String, tier: int = 3) -> int:
	var info: Dictionary = PERKS.get(id, {})
	if info.has("tiers") and info["tiers"].has(key):
		return int(info["tiers"][key][clampi(tier, 3, 5) - 3])
	return int(info.get(key, 0))



static func has_stat(id: String, key: String) -> bool:
	var info: Dictionary = PERKS.get(id, {})
	return info.has(key) or (info.has("tiers") and info["tiers"].has(key))



static func _args(id: String, tier: int) -> Dictionary:
	var info: Dictionary = PERKS.get(id, {})
	if not info.has("tiers"):
		return {}
	var keys: Array = info["tiers"].keys()
	var args:= { "n": value(id, keys[0], tier) }
	if keys.size() > 1:
		args["m"] = value(id, keys[1], tier)
	return args



static func perk_text(id: String, tier: int = 0) -> String:
	var text:= L.t(PERKS[id]["text"], _args(id, tier if tier > 0 else 3))

	if tiered(id) and PERKS[id].has("text5") and tier >= 5:
		text += L.t(PERKS[id]["text5"])
	return text



static func tier_line(id: String) -> String:
	if not tiered(id):
		return ""
	var key: String = PERKS[id]["tiers"].keys()[0]
	return L.t("perk.tier_line", { "a": value(id, key, 3), "b": value(id, key, 4), "c": value(id, key, 5) })



static func describe(id: String, tier: int = 0) -> String:
	var text:= "%s: %s" % [perk_name(id), perk_text(id, tier)]
	if tier <= 0 and tiered(id):
		text += L.t("perk.tier_paren", { "line": tier_line(id) })
	return text




static func stat(ids: Array, key: String, fallback: int = 0, tier: int = 3) -> int:
	var total:= 0
	var found:= false
	for id in ids:
		if has_stat(id, key):
			total += value(id, key, tier)
			found = true
	return total if found else fallback




static func chip(id: String, size: int = 20, from_path: bool = false, tier: int = 0) -> Control:
	var title: String = L.t("perk.chip_path", { "name": perk_name(id) }) if from_path else perk_name(id)
	var icon:= Icons.chip("perk_" + id, title, perk_text(id, tier), size, Icons.PLAIN,
		Color(1.0, 0.85, 0.3) if from_path else Color(1.0, 0.65, 0.95))
	if tiered(id):
		icon.set_meta("detail", { "kind": "info", "title": title, "text": perk_text(id, tier), "icon": "perk_" + id,
			"tier_table": tier_table(id), "owner_tier": tier, "tier_note": L.t("perk.tier_table_note") })
	return icon


# ★ごとの数字の表（カードの詳細と同じ形）。道の特性は★3 で付くので、★1・★2 は「—」
static func tier_table(id: String) -> Dictionary:
	if not tiered(id):
		return {}
	var rows: Array = []
	for key in PERKS[id]["tiers"]:
		var values: Array = []
		for t in range(1, 6):
			values.append(str(value(id, key, t)) if t >= 3 else "—")
		rows.append([L.t("perk.stat." + String(key)) if L.has("perk.stat." + String(key)) else perk_name(id), values])
	return { "rows": rows }
