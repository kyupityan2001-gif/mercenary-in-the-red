class_name Paths
extends RefCounted




















const PATH:= "path"
const CARD:= "card"
const TECHNIQUE:= "technique"
const PERK:= "perk"

const OFFER_COUNT:= 4



const OFFER_WEIGHT_NORMAL:= 3
const LINE_CARD_WEIGHT:= 1
const OFFER_WEIGHT_OLD:= {
	"rgv_boil_down": 2, "rgv_grip": 2, "rgv_burst_sac": 2,
	"sd_spread": 2, "sd_shadow_shot": 2, "sd_choke": 2,
	"sw_x_flurry": 2, "sw_cut_down": 2, "sw_read_cut": 2,
	"ax_behead": 2, "crushing_blow": 2, "ax_x_overhead": 2,
	"sh_over_shield": 2, "sh_knock_down": 2, "sh_x_guard": 2,
	"lc_split_line": 2, "lc_trample": 2, "lc_three_steps": 2,
	"sp_skewer": 2, "sp_disorder": 2, "sp_long_sweep": 2,
	"bn_all_out": 2, "bn_hold": 2, "bn_x_forward": 2,
	"bw_x_volley": 2, "bw_rain": 2, "bw_longbow": 2,
	"sn_charged_shot": 2, "bw_head": 2, "sn_x_hold": 2,
	"rgd_take_back": 2, "rgd_x_stab": 2, "rgd_wring": 2,
	"rgt_x_grab": 2, "rgt_trick": 2, "rgt_blind": 2,
	"ent_lure": 2, "ent_snap_all": 2, "ent_x_snares": 2,
	"enf_siege": 2, "enf_push": 2, "enf_sortie": 2,
	"enp_big_keg": 2, "enp_chain": 2, "enp_x_all": 2,
}

const TECHNIQUE_OFFER_COUNT:= 3

const BASE_CARDS:= {
	"shield": "sh_shield_hit", "sword": "sw_rend", "axe": "ax_strip",
	"lance": "lc_turn_back", "spear": "leg_sweep", "banner": "command",
	"shadow": "poison_bundle", "bow": "nock", "sniper": "mark",
	"rg_venom": "rgv_coated_blade", "rg_dagger": "rgd_seek_vitals", "rg_thief": "rgt_skim",
	"en_fort": "enf_raise", "en_trap": "ent_jaws", "en_powder": "enp_keg",
}

# 短剣（ならず者）の★1の札：「手を刺す」（弱体1）と「刺す」。道を選ぶと、それぞれ道の札に変わる
const LINE_ATTACK:= { "盾": "slash", "槍": "thrust", "弓": "poison_arrow", "ならず者": "rg_hamstring", "工兵": "en_hammer" }


const SECOND_CARDS:= {
	"shield": "ready", "sword": "sw_parry_cut", "axe": "ax_weapon_hit",
	"lance": "lc_dash_thrust", "spear": "sp_tip_thrust", "banner": "bn_shout",
	"shadow": "blind", "bow": "bw_draw_taut", "sniper": "strong_draw",
	"rg_venom": "rgv_vial_throw", "rg_dagger": "rgd_creep", "rg_thief": "rgt_frisk",
	"en_fort": "enf_mallet", "en_trap": "ent_drive", "en_powder": "enp_toss",
}

const LINE_ATTACK2:= { "盾": "slash", "槍": "thrust", "弓": "shoot", "ならず者": "rg_stab", "工兵": "en_hammer" }



static func base_card(path_id: String) -> String:
	return BASE_CARDS.get(path_id, "")



static func base_note(path_id: String) -> String:

	if path_id in DeadBand.PATH_IDS:
		var necro_pairs: Array = SWAP_OVERRIDE[path_id]
		return L.t("r487.path.base_note", { "from": _shown(necro_pairs[0][0]), "card": _shown(necro_pairs[0][1]), "from2": _shown(necro_pairs[1][0]), "card2": _shown(necro_pairs[1][1]) })
	var id:= base_card(path_id)
	if id == "" or not ResourceLoader.exists(card_path(id)):
		return ""
	var id2:= second_card(path_id)
	var name2: String = (load(card_path(id2)) as CardData).shown_name() if id2 != "" and ResourceLoader.exists(card_path(id2)) else ""

	if SWAP_OVERRIDE.has(path_id):
		var pairs: Array = SWAP_OVERRIDE[path_id]
		return L.t("path.base_note_fort", { "from": _shown(pairs[0][0]), "card": _shown(pairs[0][1]), "card2": _shown(pairs[1][1]), "card3": _shown(pairs[2][1]) })
	return L.t("path.base_note", { "card": (load(card_path(id)) as CardData).shown_name(), "card2": name2 })


static func _shown(id: String) -> String:
	return (load(card_path(id)) as CardData).shown_name() if ResourceLoader.exists(card_path(id)) else ""



static func second_card(path_id: String) -> String:
	return SECOND_CARDS.get(path_id, "")




static func is_base_card(path_id: String, id: String) -> bool:
	return id != "" and id in base_ids(path_id)




const SWAP_OVERRIDE:= {
	"en_fort": [["en_timber", "enf_raise"], ["en_hammer", "enf_mallet"], ["en_hammer", "enf_loophole"]],


	"necro": [["necro_bone_bolt", "necro_bone_order"], ["necro_shroud", "necro_rebuild"]],
	"necro_soul": [["necro_bone_bolt", "necro_reap"], ["necro_shroud", "necro_call"]],
}



static func swap_pairs(path_id: String, line: String) -> Array:
	if SWAP_OVERRIDE.has(path_id):
		return SWAP_OVERRIDE[path_id]
	if base_card(path_id) == "":
		return []
	return [[LINE_ATTACK.get(line, ""), base_card(path_id)], [LINE_ATTACK2.get(line, ""), second_card(path_id)]]



static func base_ids(path_id: String) -> Array:
	if SWAP_OVERRIDE.has(path_id):
		return SWAP_OVERRIDE[path_id].map(func(pair): return pair[1])
	return [base_card(path_id), second_card(path_id)].filter(func(id): return id != "")

const FIRST_JOB_TIER:= 3

const PATHS:= {
	"shield": {
		"line": "盾", "name": "path.shield.name", "text": "path.shield.text",
		"jobs": ["footman", "man_at_arms", "knight"],

		"cards": ["ready", "iron_wall", "sh_shield_hit", "sh_over_shield", "sh_knock_down", "sh_x_guard", "sh_entrust", "sh_gate", "sh_lend_shield", "sh_steady"],

		"techniques": ["sh_unmoving", "sh_iron_charge", "stand", "sh_cut_between", "sh_challenge", "shield_strike"],
		"perks": ["heavy_armor", "unyielding", "guardian", "sh_strike"],
		"trait": "shield_sense",
	},
	"sword": {
		"line": "盾", "name": "path.sword.name", "text": "path.sword.text",
		"jobs": ["swordsman", "greatswordsman", "sword_master"],

		"cards": ["sw_cut_in", "sw_rend", "sw_parry_stance", "sw_x_flurry", "sw_cut_down", "sw_read_cut", "double_slash", "sw_flow", "riposte", "sw_parry_cut"],

		"techniques": ["flurry", "sw_mince", "coup_de_grace", "sw_bare_cut", "return_cut", "sw_dancing_blade"],
		"perks": ["sw_bare_edge", "follow_up", "reckless_form", "sw_read"],
		"trait": "sw_parry_lore",
	},
	"spear": {
		"line": "槍", "name": "path.spear.name", "text": "path.spear.text",
		"jobs": ["spearman", "halberdier", "guard"],

		"cards": ["leg_sweep", "sp_hook_pull", "break_guard", "sp_skewer", "sp_disorder", "sp_long_sweep", "sp_thrust_away", "sp_chase", "sp_seam", "sp_meet_tip"],

		"techniques": ["sp_stir", "sp_hook_spear", "sp_break_thrust", "sp_chain_thrust", "pike_wall", "sp_throw"],
		"perks": ["long_shaft", "pierce", "sp_breaker"],
		"trait": "sp_break_lore",
	},
	"banner": {
		"line": "槍", "name": "path.banner.name", "text": "path.banner.text",
		"jobs": ["flag_bearer", "standard_bearer", "banner_lord"],

		"cards": ["bn_raise_flag", "command", "bn_drum", "bn_all_out", "bn_hold", "bn_x_forward", "bn_order", "bn_shout", "dispatch", "bn_pole_strike"],

		"techniques": ["bn_under_flag", "aegis", "war_cry", "command", "rally_flag", "bn_rouse"],
		"perks": ["standard", "tactics", "bn_under", "deft_command"],
		"trait": "raised_banner",
	},
	"bow": {
		"line": "弓", "name": "path.bow.name", "text": "path.bow.text",
		"jobs": ["archer", "crossbowman", "marksman"],

		"cards": ["nock", "bw_open_quiver", "bw_draw_taut", "bw_x_volley", "bw_rain", "bw_longbow", "volley", "quick_shot", "bw_follow", "bw_archer_guard"],

		"techniques": ["quick_draw", "rapid", "arrow_rain", "scatter_shot", "sure_shot", "bw_taut"],
		"perks": ["hawk_eye", "lb_quiver", "lb_rapid"],
		"trait": "long_range",
	},
	"shadow": {
		"line": "弓", "name": "path.shadow.name", "text": "path.shadow.text",
		"jobs": ["scout", "poisoner", "shadow_archer"],

		"cards": ["poison_bundle", "sd_numbing", "poison_mist", "sd_spread", "sd_shadow_shot", "sd_choke", "blind", "wink", "sd_melt", "sd_spread_wide"],

		"techniques": ["poison_rain", "shadow_veil", "pin_arrow", "shadow_bind", "shadow_run", "night_archer"],
		"perks": ["venom", "sleight", "sd_weak_spot", "foresight"],
		"trait": "poison_lore",
	},
	"axe": {
		"line": "盾", "name": "path.axe.name", "text": "path.axe.text",
		"jobs": ["axeman", "war_axeman", "berserker"],

		"cards": ["smash", "ax_strip", "war_cry", "ax_behead", "crushing_blow", "ax_x_overhead", "ax_reckless", "ax_sweep", "ax_weapon_hit", "ax_bind_wounds"],

		"techniques": ["shatter", "ax_skull_split", "frenzy", "take_down", "ax_berserk", "ax_whirl"],
		"perks": ["adversity", "blood_thirst", "pain_power"],
		"trait": "wild_blood",
	},
	"lance": {
		"line": "槍", "name": "path.lance.name", "text": "path.lance.text",
		"jobs": ["light_lancer", "charger", "lance_knight"],


		"cards": ["lc_spur_on", "lc_turn_back", "lc_brace_back", "lc_split_line", "lc_trample", "lc_three_steps", "lc_step_thrust", "lc_harass", "lc_hit_run", "lc_shoot_back"],

		"techniques": ["lc_long_charge", "lc_hoof_wave", "lc_runup", "lc_circle", "lc_scatter", "lc_hoof_strike"],
		"perks": ["momentum", "cv_gallop", "nimble_feet"],
		"trait": "cv_charge_lore",
	},
	"sniper": {
		"line": "弓", "name": "path.sniper.name", "text": "path.sniper.text",
		"jobs": ["lookout", "sniper", "magic_archer"],

		"cards": ["mark", "sn_see_vital", "steady_breath", "sn_charged_shot", "bw_head", "sn_x_hold", "strong_draw", "sn_finish", "size_up", "into_shade"],
		"techniques": ["killing_stance", "one_arrow", "head_hunt", "read_move", "ricochet", "vital_shot"],
		"perks": ["composure", "honed", "first_strike"],
		"trait": "ambush",
	},

	"rg_dagger": {
		"line": "ならず者", "name": "path.rg_dagger.name", "text": "path.rg_dagger.text",
		"flavor": "path.rg_dagger.flavor",
		"jobs": ["rg_knifer", "rg_assassin", "rg_headhunter"],


		"cards": ["rgd_creep", "rgd_seek_vitals", "rgd_blend", "rgd_take_back", "rgd_one_stab", "rgd_wring", "rgd_twin_blades", "rgd_low", "rgd_from_shadow", "rgd_return_edge"],

		"techniques": ["rg_backstab", "rg_shadow_hide", "rg_stabs", "rg_throat", "rg_vital_stab", "rg_final_stab"],
		"perks": ["dg_back", "dg_shadow_walk", "dg_blood"],
		"trait": "dg_back_lore",
	},
	"rg_venom": {
		"line": "ならず者", "name": "path.rg_venom.name", "text": "path.rg_venom.text",
		"flavor": "path.rg_venom.flavor",
		"jobs": ["rg_venom_mixer", "rg_venom_hand", "rg_venom_master"],

		"cards": ["rgv_coated_blade", "rgv_slowly", "rgv_vial_throw", "rgv_boil_down", "rgv_grip", "rgv_burst_sac", "rgv_numb_needle", "rgv_taste", "rgv_smoke_screen", "rgv_antidote"],

		"techniques": ["rg_corrode", "rg_venom_end", "rg_miasma_jar", "rg_contagion", "rg_venom_swamp", "rg_venom_veil", "rg_scent_mask"],
		"perks": ["rg_thick_venom", "rg_venom_body", "rg_venom_eye"],
		"trait": "rg_venom_craft",
	},
	"rg_thief": {
		"line": "ならず者", "name": "path.rg_thief.name", "text": "path.rg_thief.text",
		"flavor": "path.rg_thief.flavor",
		"jobs": ["rg_pickpocket", "rg_burglar", "rg_master_thief"],


		"cards": ["rgt_skim", "rgt_frisk", "rgt_ruse", "rgt_x_grab", "rgt_trick", "rgt_treasure", "rgt_lift_move", "rgt_reach", "rgt_appraise"],

		"techniques": ["rg_pickpocket", "rg_lift", "rg_switch", "rg_snatch", "rg_sleeve", "rg_scavenge"],
		"perks": ["rg_appraiser", "rg_quick", "rg_glib", "th_nose"],
		"trait": "rg_sticky",
	},

	"en_fort": {
		"line": "工兵", "name": "path.en_fort.name", "text": "path.en_fort.text",
		"flavor": "path.en_fort.flavor",
		"jobs": ["en_stake", "en_builder", "en_castellan"],


		"cards": ["enf_raise", "enf_abatis", "enf_order", "enf_siege", "enf_push", "enf_sortie", "enf_brace", "enf_loophole", "enf_tighten", "enf_tower"],

		"techniques": ["en_big_fence", "en_abatis_camp", "en_ballista", "en_catapult", "en_ram", "en_rampart"],
		"perks": ["en_quick_build", "en_sturdy_timber", "en_defender"],
		"trait": "en_install",
	},
	"en_trap": {
		"line": "工兵", "name": "path.en_trap.name", "text": "path.en_trap.text",
		"flavor": "path.en_trap.flavor",
		"jobs": ["en_trapper", "en_rigger", "en_huntmaster"],


		"cards": ["ent_jaws", "ent_pit", "ent_clapper", "ent_lure", "ent_snap_all", "ent_x_snares", "ent_drive", "ent_on_trap", "ent_needle", "ent_tend"],
		"techniques": ["en_hunting_ground", "en_bear_trap", "en_cornered", "en_trap_chain", "en_lure_in", "en_reset"],
		"perks": ["en_many_traps", "en_sharp_teeth", "en_lookout"],
		"trait": "en_trap_hand",
	},
	"en_powder": {
		"line": "工兵", "name": "path.en_powder.name", "text": "path.en_powder.text",
		"flavor": "path.en_powder.flavor",
		"jobs": ["en_powder_carrier", "en_blaster", "en_powder_master"],


		"cards": ["enp_keg", "enp_fuse", "enp_repack", "enp_big_keg", "enp_chain", "enp_x_all", "enp_bomb", "enp_fire_arrow", "enp_scatter", "enp_ready"],
		"techniques": ["en_demolish", "en_magazine", "en_scorch", "en_time_keg", "en_chain_blast"],
		"perks": ["en_fire_care", "en_big_powder", "en_packing"],
		"trait": "en_fuse_line",
	},







	"necro": {
		"line": "特殊", "special": true, "name": "r487.path.bone.name", "text": "r487.path.bone.text",
		"flavor": "special.path.necro.flavor",
		"base_jobs": ["nc_necromancer", "nc_adept"],

		"jobs": ["nc_corpse_master", "nc_bone_lord", "nc_undying_lord"],

		"cards": ["necro_dead_march", "necro_death_mark", "necro_grave_chill", "necro_deepen", "necro_dead_line", "necro_carve", "necro_final_curse", "necro_undying",

			"necro_bone_wall", "necro_whisper", "necro_soul_sip", "necro_corpse_storm", "necro_dead_king"],

		"techniques": ["necro_cling", "necro_mad_bone", "necro_beckon", "necro_veil", "necro_drain", "necro_bone_storm"],

		"perks": ["necro_bone_supply", "necro_dead_command", "necro_bone_bond", "necro_undying_oath"],
		"trait": "necro_bone_master",
	},

	"necro_soul": {
		"line": "特殊", "special": true, "name": "r487.path.soul.name", "text": "r487.path.soul.text",
		"flavor": "r487.path.soul.flavor",
		"base_jobs": ["nc_necromancer", "nc_adept"],

		"jobs": ["nc_soul_reaper", "nc_soul_devourer", "nc_hades_lord"],

		"cards": ["necro_corpse_mob", "necro_corpse_call", "necro_shave", "necro_corpse_gather", "necro_corpse_shield", "necro_corpse_puppet", "necro_rot_wall", "necro_corpse_chain",
			"necro_bone_spear", "necro_bone_blast", "necro_dead_shield", "necro_blood_altar", "necro_brand", "necro_soul_vessel", "necro_doom", "necro_soul_storm", "necro_hades_gate", "necro_soul_torrent",
			"necro_bone_wall", "necro_whisper", "necro_soul_sip", "necro_corpse_storm", "necro_dead_king"],

		"techniques": ["necro_last_cry", "necro_bone_bullet", "necro_reaper_scythe", "necro_death_chain", "necro_hades_avatar", "necro_bone_proxy"],

		"perks": ["necro_soul_hunger", "necro_corpse_pile", "necro_hades_toll", "necro_offering_rush"],

		"trait": "necro_soul_reaper",
	},


	"dragon": {
		"line": "特殊", "special": true, "name": "special.path.dragon.name", "text": "special.path.dragon.text",
		"flavor": "special.path.dragon.flavor",
		"base_jobs": ["drj_hatchling", "drj_whelp"],
		"jobs": ["drj_young", "drj_young_big", "drj_wyvern"],
		"cards": ["dr_bite", "dr_wing", "dr_scale", "dr_crush", "dr_venom_breath", "dr_scale_guard", "dr_fire_breath",
			"dr_fire_sweep", "dr_poison_spread", "dr_steel_stand", "dr_roar", "dr_sky_dive", "dr_inferno", "dr_rot_breath", "dr_steel_scales"],
		"techniques": [], "perks": [], "trait": "",
	},
}


static func path_name(id: String) -> String:
	return L.t(info(id)["name"]) if not info(id).is_empty() else ""



static func info(id: String) -> Dictionary:
	return PATHS.get(id, {})



static func is_special(id: String) -> bool:
	return bool(info(id).get("special", false))



static func plain_ids() -> Array:
	return PATHS.keys().filter(func(id): return not is_special(id))



static func special_path_of(merc: Merc) -> String:
	if merc == null:
		return ""
	if DeadBand.is_necromancer(merc):

		return merc.path if merc.path in DeadBand.PATH_IDS else DeadBand.PATH_ID
	if DragonEgg.is_dragon(merc):
		return DragonEgg.PATH_ID
	var from_job:= path_of_job(merc.type_id)
	return from_job if is_special(from_job) else ""



static func path_text(id: String) -> String:
	return L.t(info(id).get("text", ""))



# 昇進の道選び用の 1行の説明
static func path_short(id: String) -> String:
	var key:= "path.%s.short" % id
	var text:= L.t(key)
	return path_text(id) if text == key or text == "" else text



static func path_flavor(id: String) -> String:
	return L.t(PATHS.get(id, {}).get("flavor", ""))



static func step_name(step: String) -> String:
	return L.t(STEP_NAMES.get(step, ""))


static func step_note(step: String) -> String:
	return L.t(STEP_NOTES.get(step, ""))



static func trait_of(path_id: String) -> String:
	return info(path_id).get("trait", "")


static func card_path(card_id: String) -> String:

	if card_id.begins_with("test_"):
		return "res://tests/cards/%s.tres" % card_id
	return "res://cards/%s.tres" % card_id



static func for_line(line: String) -> Array:
	var ids:= []
	for id in PATHS:
		if PATHS[id]["line"] == line:
			ids.append(id)
	return ids



static func path_of_job(type_id: String) -> String:

	for id in PATHS:
		if type_id in PATHS[id]["jobs"] or type_id in PATHS[id].get("base_jobs", []):
			return id
	return ""



static func job(path_id: String, line: String, tier: int) -> String:

	if not MercTypes.LINES.has(line) and info(path_id).is_empty() and not for_line(line).is_empty():
		path_id = for_line(line)[0]
	if tier < FIRST_JOB_TIER and info(path_id).has("base_jobs"):
		return info(path_id)["base_jobs"][clampi(tier, 1, 2) - 1]
	if tier < FIRST_JOB_TIER or info(path_id).is_empty():
		return MercTypes.LINES[line][clampi(tier, 1, 2) - 1]
	return info(path_id)["jobs"][mini(tier, 5) - FIRST_JOB_TIER]



static func cards_due(tier: int) -> int:
	return [0, 0, 1, 1, 2, 3][clampi(tier, 0, 5)]


static func perks_due(tier: int) -> int:
	return [0, 0, 0, 0, 1, 2][clampi(tier, 0, 5)]




static func next_step(merc: Merc) -> String:
	if merc.tier < 2 or DragonEgg.is_dragon(merc):
		return ""

	if DeadBand.is_knight(merc) or DeadBand.is_giant(merc):
		return ""

	if DeadBand.is_kind_bone(merc):
		return ""

	if merc.path == "":
		return PATH
	var no_cards: bool = Daily.rule("loot_only")
	if merc.picked_cards.size() < 1 and not no_cards:
		return CARD
	if merc.tier >= Techniques.FIRST_TIER and merc.technique == "":
		return TECHNIQUE
	for tier in [4, 5]:
		if merc.tier >= tier and merc.picked_cards.size() < cards_due(tier) and not no_cards:
			return CARD
		if merc.tier >= tier and merc.perks.size() < perks_due(tier):
			return PERK
	return ""



const STEP_NAMES:= { PATH: "path.step_name.path", CARD: "path.step_name.card", TECHNIQUE: "path.step_name.technique", PERK: "path.step_name.perk" }
const STEP_NOTES:= {
	PATH: "path.step_note.path",
	CARD: "path.step_note.card",
	TECHNIQUE: "path.step_note.technique",
	PERK: "path.step_note.perk",
}




static func plan(merc: Merc) -> Array:
	var steps:= []
	if merc.tier < 2:
		return steps
	steps.append({ "step": PATH, "tier": 2, "done": merc.path != "" })
	steps.append({ "step": CARD, "tier": 2, "done": merc.picked_cards.size() >= 1 or Daily.rule("loot_only") })
	if merc.tier >= Techniques.FIRST_TIER:
		steps.append({ "step": TECHNIQUE, "tier": Techniques.FIRST_TIER, "done": merc.technique != "" })
	for tier in [4, 5]:
		if merc.tier >= tier:
			steps.append({ "step": CARD, "tier": tier, "done": merc.picked_cards.size() >= cards_due(tier) or Daily.rule("loot_only") })
			steps.append({ "step": PERK, "tier": tier, "done": merc.perks.size() >= perks_due(tier) })
	return steps



static func pending_text(merc: Merc) -> String:
	var names: PackedStringArray = []
	for entry in plan(merc):
		if not entry["done"]:
			names.append(L.t("path.pending_one", { "step": step_name(entry["step"]), "tier": entry["tier"] }))
	return L.t("card.join").join(names)



static func steps_text(next_tier: int, has_path: bool) -> String:
	var parts: PackedStringArray = []
	match next_tier:
		2:
			if not has_path:
				parts.append(L.t("path.steps.path"))
			parts.append(L.t("path.steps.card"))
		3:
			parts.append(L.t("path.steps.technique"))
		4:
			parts.append(L.t("path.steps.card"))
			parts.append(L.t("path.steps.perk"))
		5:
			parts.append(L.t("path.steps.card"))
			parts.append(L.t("path.steps.perk_last"))
	return " → ".join(parts)






# 道（職の昇進先）の選べない選択肢：難しさ 3 で 3つのうち 1つ、難しさ 13 で 2つが灰色になる。
# どれが選べるかは、傭兵ごとに並びを決めて覚える（選び直しても変わらない）
static func locked_paths(merc: Merc, options: Array) -> Array:
	var open_count: int = 1 if Run.rule(13) else (2 if Run.rule(3) else options.size())
	if options.size() <= open_count:
		return []
	var order: Array = Array(merc.offers.get("path_order", []))
	if order.size() != options.size() or not options.all(func(id): return id in order):
		order = options.duplicate()
		order.shuffle()
		merc.offers["path_order"] = order
	return order.slice(open_count)


static func choices(merc: Merc, step: String) -> Array:
	return _choices(merc, step)


static func _choices(merc: Merc, step: String) -> Array:
	match step:
		PATH:

			if DeadBand.is_necromancer(merc):
				return DeadBand.PATH_IDS.duplicate()
			return for_line(merc.line())
		TECHNIQUE:
			return technique_offer(merc)
		PERK:
			return perk_offer(merc)
		CARD:
			return card_offer(merc, merc.path)
	return []




static func perk_offer(merc: Merc) -> Array:
	var pool: Array = info(merc.path)["perks"].filter(func(id): return id not in merc.perks)
	var count: int = 3 if merc.perks.is_empty() else 2
	if pool.size() <= count:
		return pool
	var key:= "perk:%s:%d" % [merc.path, merc.perks.size()]
	if not merc.offers.has(key):
		var picked: Array = pool.duplicate()
		picked.shuffle()

		merc.offers[key] = pool.filter(func(id): return id in picked.slice(0, count))
	return merc.offers[key]



const ALWAYS_OPEN:= ["helm_split", "crushing_blow", "single_thrust", "strong_draw", "hold_breath",

	"ready", "hold_out", "riposte", "fighting_spirit", "blood_scent", "gauge", "dispatch", "advance", "ride_through", "spur", "nock", "wink", "shrewd", "size_up",

	"sh_lend_shield", "sh_push_back", "sh_gate", "sw_cut_in", "sw_opening", "sw_mercy", "sp_seam", "sp_shake", "sp_skewer",
	"bn_wave", "bn_order", "bn_hold", "bw_heavy", "bw_seam", "bw_one_kill", "sd_numbing", "sd_coat", "sd_spread",
	"ax_strip", "ax_to_bone", "ax_behead", "lc_drive", "lc_hook", "lc_trample", "sn_judge", "sn_mark", "sn_vital",

	"sw_relay", "bn_all_ready",

	"sw_light_cut", "sw_armor_gap", "sw_cut_down",

	"rgd_twin_blades", "rgd_backstab_art", "rgd_from_shadow", "rgv_coated_blade", "rgv_numb_needle", "rgv_slowly",
	"rgt_skim", "rgt_trip", "rgt_scram",

	"rgd_creep", "rgd_blend", "rgd_one_stab",

	"bw_longbow", "bw_follow", "bw_head", "rgt_frisk",

	"enf_raise", "enf_loophole", "enf_brace", "ent_jaws", "ent_clapper", "ent_on_trap",
	"enp_keg", "enp_fuse", "enp_bomb",

	"sw_x_flurry", "ax_x_overhead", "sp_x_storm", "bw_x_volley", "sd_x_scatter", "sh_x_guard", "bn_x_forward", "lc_x_charge", "sn_x_hold",
	"rgd_x_stab", "rgv_x_venom", "rgt_x_grab", "enf_x_rush", "ent_x_snares", "enp_x_all",

	"enf_ballista", "enf_catapult", "enf_ram", "enf_prepared", "enf_reload", "enf_tighten", "enf_all_night", "enf_volley", "enf_quick_load",

	"rgv_pass_venom", "rgd_gouge", "ax_split_open",
]

const SIEGE_TECHNIQUES:= ["en_ballista", "en_catapult", "en_ram"]


const SIEGE_GROW_CARDS:= ["enf_reload", "enf_volley"]

const SIEGE_ONLY_CARDS:= ["enf_reload", "enf_volley", "enfc_archers", "enfc_battery", "enfc_split", "enfr_master"]
const SIEGE_GROW_PERCENT:= 50



static func has_siege(merc) -> bool:
	return merc != null and merc.technique in SIEGE_TECHNIQUES



static func siege_fit(merc, id: String) -> bool:
	return id not in SIEGE_ONLY_CARDS or has_siege(merc)


const LINE_CARDS:= {


	"盾": ["cm_brace_up", "cm_shoulder", "cm_finish", "cm_back_to_back", "cm_pommel", "cm_breath", "cm_kick_off", "hold_out", "blood_scent", "cm_roll_call"],

	"槍": ["cm_haft_guard", "cm_sweep_legs", "cm_align_points", "cm_final_thrust", "cm_close_ranks", "cm_call_out", "cm_plant_spear", "cm_upthrust", "cm_spear_hedge", "sp_close_in", "cm_roll_call"],

	"弓": ["cm_loose", "cm_fletch", "cm_weak_spot", "cm_from_cover", "cm_harass", "cm_cover_arrow", "cm_quiver", "cm_pin_down", "cm_volley_all", "cm_pick_arrows", "cm_roll_call"],


	"ならず者": ["rgc_slip_through", "rgc_sweep_feet", "rgc_pebble", "rgc_watch_gap", "rgc_brawl", "rgc_sand", "rgc_human_shield", "rgc_no_miss", "rgc_reset", "rgc_tuck", "rgc_sort"],


	"工兵": ["enc_stake", "enc_rope", "enc_measure", "enc_sandbag", "enc_pick", "enc_mend", "enc_clear", "enc_lasso", "enc_blueprint"],
}


const BIG_CARDS:= ["sh_gate", "sw_mercy", "ax_behead", "sp_skewer", "bn_hold", "lc_trample", "bw_one_kill", "sd_spread", "sn_vital", "cm_upthrust"]

static var rare_rolls:= true



static func common_line(card) -> String:
	var id: String = card if card is String else (card.source_path if card.source_path != "" else card.resource_path).get_file().get_basename()
	for line in LINE_CARDS:
		if id in LINE_CARDS[line]:
			return line
	return ""



static func common_label(card) -> String:
	var line:= common_line(card)
	if line != "" and every_line(card):
		return L.t("path.common_every")
	return L.t("path.common_line", { "line": MercTypes.line_name(line) }) if line != "" else ""



static func every_line(card) -> bool:
	var id: String = card if card is String else (card.source_path if card.source_path != "" else card.resource_path).get_file().get_basename()

	return MercTypes.BASE_LINES.all(func(line): return id in LINE_CARDS.get(line, []))

const EARLY_CARDS:= ["shadow_blend", "into_shade", "armor_piercer"]




static func ordered_cards(path_id: String) -> Array:
	var cards: Array = info(path_id)["cards"].filter(func(id): return id not in ALWAYS_OPEN)
	return cards.filter(func(id): return id in EARLY_CARDS) + cards.filter(func(id): return id not in EARLY_CARDS)



static func always_open_of(path_id: String) -> Array:
	return info(path_id)["cards"].filter(func(id): return id in ALWAYS_OPEN)



static func open_cards(path_id: String) -> Array:

	if is_special(path_id):
		return info(path_id)["cards"].duplicate()
	return ordered_cards(path_id).slice(0, Records.path_cards_open(path_id)) + always_open_of(path_id)



static func shown_cards(path_id: String) -> Array:
	var open_now: Array = open_cards(path_id)
	var list: Array = []
	for id in open_now:
		list.append([id, true])
	for id in ordered_cards(path_id):
		if id not in open_now:
			list.append([id, false])
	return list



static func offer_count() -> int:
	return maxi(OFFER_COUNT - (1 if Run.rule(7) else 0), 1)


static func card_offer(merc: Merc, path_id: String) -> Array:
	var key:= "%s:%d" % [path_id, merc.picked_cards.size()]


	if path_id in DeadBand.PATH_IDS:
		if not merc.offers.has(key):
			var necro_pool: Array = open_cards(path_id).filter(func(id): return id not in merc.picked_cards and not is_base_card(path_id, id))
			necro_pool.shuffle()
			var necro_offer: Array = necro_pool.slice(0, offer_count())

			if rare_rolls:
				Remake.roll_rares(merc, path_id, necro_offer)
			merc.offers[key] = necro_offer
		return merc.offers[key]
	if not merc.offers.has(key):

		var pool: Array = open_cards(path_id).filter(func(id): return id not in merc.picked_cards and not is_base_card(path_id, id))

		if path_id == "en_fort" and has_siege(merc):
			pool.append_array(SIEGE_GROW_CARDS.filter(func(id): return id not in merc.picked_cards and id not in pool))
		pool.shuffle()

		for id in LINE_CARDS.get(PATHS[path_id]["line"], []):
			if id not in merc.picked_cards and id not in pool:
				pool.append(id)


		var combo:= Remake.combo_offer(merc, path_id)

		combo = combo.filter(func(id): return not is_base_card(path_id, id))
		pool = pool.filter(func(id): return id not in combo)

		var deck:= Remake.party_cards()
		var offer: Array = []
		# 難しさ7から、カードの選択肢が1つ減る（系統どうしで組むカードは減らさない）
		for i in offer_count() - combo.size():
			if not pool.is_empty():
				offer.append(_weighted_pop(pool, deck))

		_siege_offer_bias(merc, path_id, offer)

		if rare_rolls:
			Remake.roll_rares(merc, path_id, offer)
		offer.append_array(combo)
		Daily.mix_foreign(merc, offer)
		merc.offers[key] = offer
	return merc.offers[key]




static func _weighted_pop(pool: Array, deck: Array = []) -> String:
	var weights: Array = []
	var total:= 0
	for id in pool:
		var weight:= offer_weight(id)
		if not deck.is_empty() and weight == OFFER_WEIGHT_NORMAL and ResourceLoader.exists(card_path(id)):
			weight *= Remake.combo_weight(load(card_path(id)) as CardData, deck)
		weights.append(weight)
		total += weight
	var roll:= randi() % maxi(total, 1)
	for i in pool.size():
		roll -= weights[i]
		if roll < 0:
			var id: String = pool[i]
			pool.remove_at(i)
			return id
	return pool.pop_back()



static func offer_weight(id: String) -> int:
	if common_line(id) != "" and not PATHS.values().any(func(path): return id in path["cards"]):
		return LINE_CARD_WEIGHT
	return OFFER_WEIGHT_NORMAL



static func _siege_offer_bias(merc: Merc, path_id: String, offer: Array) -> bool:
	if offer.is_empty() or path_id != "en_fort" or not has_siege(merc):
		return false
	if offer.any(func(id): return id in SIEGE_GROW_CARDS):
		return false
	var grow: Array = SIEGE_GROW_CARDS.filter(func(id): return id not in merc.picked_cards)
	if grow.is_empty() or randi() % 100 >= SIEGE_GROW_PERCENT:
		return false
	offer[offer.size() - 1] = grow.pick_random()
	return true




static func technique_offer(merc: Merc) -> Array:
	var pool: Array = info(merc.path)["techniques"]
	if pool.size() <= TECHNIQUE_OFFER_COUNT:
		return pool.duplicate()
	var key:= "tech:%s" % merc.path
	# 途中のデータで、選択に出さなくなった技が候補に残っていたら外す（足りない分は下で足す）
	if merc.offers.has(key):
		merc.offers[key] = merc.offers[key].filter(func(id): return id in pool)
	if not merc.offers.has(key):
		var picked: Array = pool.duplicate()
		picked.shuffle()

		_siege_first(picked)
		merc.offers[key] = pool.filter(func(id): return id in picked.slice(0, TECHNIQUE_OFFER_COUNT))
	elif merc.offers[key].size() < TECHNIQUE_OFFER_COUNT:

		var more: Array = pool.filter(func(id): return id not in merc.offers[key])
		more.shuffle()
		var now: Array = merc.offers[key] + more.slice(0, TECHNIQUE_OFFER_COUNT - merc.offers[key].size())
		merc.offers[key] = pool.filter(func(id): return id in now)
	elif merc.offers[key].size() > TECHNIQUE_OFFER_COUNT:

		var kept: Array = merc.offers[key].slice(0, TECHNIQUE_OFFER_COUNT)
		var siege_in: Array = merc.offers[key].filter(func(id): return id in SIEGE_TECHNIQUES)
		if not siege_in.is_empty() and not kept.any(func(id): return id in SIEGE_TECHNIQUES):
			kept[TECHNIQUE_OFFER_COUNT - 1] = siege_in[0]
		merc.offers[key] = pool.filter(func(id): return id in kept)
	return merc.offers[key]



static func _siege_first(picked: Array) -> void:
	var sieges: Array = picked.filter(func(id): return id in SIEGE_TECHNIQUES)
	if sieges.is_empty() or picked.slice(0, TECHNIQUE_OFFER_COUNT).any(func(id): return id in SIEGE_TECHNIQUES):
		return
	var one: String = sieges.pick_random()
	picked.erase(one)
	picked.insert(TECHNIQUE_OFFER_COUNT - 1, one)



static func reroll_technique(merc: Merc) -> bool:
	var pool: Array = info(merc.path)["techniques"]
	if pool.size() <= TECHNIQUE_OFFER_COUNT:
		return false
	var now: Array = technique_offer(merc)
	var unseen: Array = pool.filter(func(id): return id not in now)
	var first: String = unseen.pick_random()
	var rest: Array = pool.filter(func(id): return id != first)
	rest.shuffle()
	var picked: Array = [first] + rest
	_siege_first(picked)
	picked = picked.slice(0, TECHNIQUE_OFFER_COUNT)
	merc.offers["tech:%s" % merc.path] = pool.filter(func(id): return id in picked)
	return true



static func reroll_cards(merc: Merc) -> bool:
	var key:= "%s:%d" % [merc.path, merc.picked_cards.size()]
	var now: Array = card_offer(merc, merc.path)

	if merc.path in DeadBand.PATH_IDS:
		var necro_fresh: Array = open_cards(merc.path).filter(func(id): return id not in merc.picked_cards and id not in now and not is_base_card(merc.path, id))
		if necro_fresh.is_empty():
			return false
		necro_fresh.shuffle()
		var necro_offer: Array = necro_fresh.slice(0, OFFER_COUNT)
		var necro_old: Array = now.duplicate()
		necro_old.shuffle()
		while necro_offer.size() < OFFER_COUNT and not necro_old.is_empty():
			necro_offer.append(necro_old.pop_back())
		merc.offers[key] = necro_offer
		return true
	var pool: Array = open_cards(merc.path).filter(func(id): return id not in merc.picked_cards and not is_base_card(merc.path, id))
	for id in LINE_CARDS.get(PATHS[merc.path]["line"], []):
		if id not in merc.picked_cards and id not in pool:
			pool.append(id)
	var fresh: Array = pool.filter(func(id): return id not in now)
	if fresh.is_empty():
		return false
	fresh.shuffle()

	var combo: Array = Remake.combo_offer(merc, merc.path).filter(func(id): return not is_base_card(merc.path, id))
	var slots:= OFFER_COUNT - combo.size()
	var offer: Array = fresh.filter(func(id): return id not in combo).slice(0, slots)

	var old: Array = now.filter(func(id): return id not in combo and id not in Remake.offer_combos(merc.path))
	old.shuffle()
	while offer.size() < slots and not old.is_empty():
		offer.append(old.pop_back())
	offer.append_array(combo)
	merc.offers[key] = offer
	return true





static func preroll(merc: Merc) -> void:
	if merc.path != "" and merc.technique == "" and merc.tier + 1 >= Techniques.FIRST_TIER:
		technique_offer(merc)
	if cards_due(merc.tier + 1) <= merc.picked_cards.size():
		return

	for path_id in ([merc.path] if merc.path != "" else (DeadBand.PATH_IDS if DeadBand.is_necromancer(merc) else for_line(merc.line()))):
		card_offer(merc, path_id)



static func apply(merc: Merc, step: String, choice: String) -> void:
	match step:
		PATH:
			merc.set_path(choice)
		CARD:
			merc.picked_cards.append(choice)
			merc.refresh_cards()
		TECHNIQUE:
			merc.learn(choice)
		PERK:
			merc.perks.append(choice)



static func randomize(merc: Merc) -> void:

	var rolls_before:= rare_rolls
	rare_rolls = false
	var step:= next_step(merc)
	while step != "":
		apply(merc, step, choices(merc, step).pick_random())
		step = next_step(merc)
	rare_rolls = rolls_before
	merc.offers.clear()



static func chip(id: String, size: int = 20) -> Control:
	return Icons.chip("path_" + id, path_name(id), path_text(id), size, Icons.SQUARE, Color(1.0, 0.65, 0.95))




static func merc_chip(merc: Merc, size: int = 20) -> Control:
	var icon: Control = chip(merc.path, size)
	if icon is Icons.Chip:
		icon.tip_maker = func() -> String: return merc_tip(merc, battle_of(icon))
		icon.tooltip_text = merc_tip(merc)
	return icon



static func merc_tip(merc: Merc, battle: Node = null) -> String:
	var lines: PackedStringArray = []
	if merc.path != "":
		lines.append(path_name(merc.path))
		lines.append(path_text(merc.path))
	lines.append_array(innate_lines(merc, battle))

	lines.append(L.t("cap.merc_line", { "count": merc.card_count(), "limit": Merc.CARD_LIMIT }))
	return "\n".join(lines)



static func battle_of(node: Node) -> Node:
	if node == null or not is_instance_valid(node) or not node.is_inside_tree():
		return null
	var scene: Node = node.get_tree().current_scene
	return scene if scene != null and scene.has_method("rogue_swap_left") else null




static func innate_lines(merc: Merc, battle: Node = null) -> PackedStringArray:
	var lines: PackedStringArray = []
	if merc == null:
		return lines
	if merc.line() == "ならず者":
		var nimble:= L.t("path.innate.nimble")
		if battle != null and battle.has_method("rogue_swap_left") and merc in battle.mercs:
			nimble += L.t("path.innate.nimble_left" if battle.rogue_swap_left(merc) else "path.innate.nimble_used")
		lines.append(nimble)
	if merc.path == "axe":
		lines.append(L.t("path.innate.splitter"))

	if merc.path == "rg_dagger":
		var assassin:= L.t("path.innate.assassinate")
		if battle != null and battle.has_method("assassin_left") and merc in battle.mercs:
			assassin += L.t("path.innate.nimble_left" if battle.assassin_left(merc) else "path.innate.nimble_used")
		lines.append(assassin)

	if merc.path == "rg_thief":
		var loot_line:= Run.loot_line()
		if battle != null and battle.has_method("loot_cap") and int(battle.get("path_loot_battle")) >= battle.loot_cap():
			loot_line += L.t("r493.ui.full_battle")
		lines.append(loot_line)
		lines.append(Run.treasure_line())
	for id in merc.all_perks():
		if Perks.PERKS.has(id):
			lines.append(Perks.describe(id, merc.tier))
	return lines
