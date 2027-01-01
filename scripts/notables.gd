class_name Notables
extends RefCounted
























































const IMAGE_SIZE:= Vector2(160, 192)


const FOES:= {
	"albrecht": { "name": "enemy.albrecht.name", "image": "res://images/albrecht.png", "about": "albrecht.about", "hint": "albrecht.hint",
		"counts": "albrecht.met.counts", "spared": "albrecht.met.spared" },
}

const CHANCE:= 20

const DRAGON_WEIGHT:= 3

const DRAGONS:= ["dr_wyvern", "dr_head", "dr_body", "dr_tail"]

const COLOR:= Color(1.0, 0.82, 0.35)

const NOTABLES:= {
	"siegbert": {
		"name": "ジークベルト", "title": "notable.siegbert.title", "line": "盾", "path": "shield", "tier": 4, "cost": 120,
		"picked": ["iron_wall", "sh_knock_down"], "technique": "stand", "perks": ["unyielding"],
		"card": "nb_challenge", "image": "res://images/notable_siegbert.png", "acts": [0, 1],
		"power": "notable.siegbert.power", "power_text": "notable.siegbert.power_text",

		"wage_percent": 200, "first_turn_cost": 1, "first_turn_cost_turns": 2, "front_guard": 4,
		"about": "notable.siegbert.about",
		"condition": "notable.siegbert.condition", "hint": "notable.siegbert.hint",
		"lines": { "hire": "notable.siegbert.lines.hire", "promote": "notable.siegbert.lines.promote",
			"ally_fall": "notable.siegbert.lines.ally_fall", "fall": "notable.siegbert.lines.fall" },
	},
	"ottmar": {
		"name": "オットマー", "title": "notable.ottmar.title", "line": "槍", "path": "spear", "tier": 3, "cost": 70,
		"picked": ["leg_sweep", "sp_chase"], "technique": "sp_chain_thrust", "perks": [],
		"card": "nb_watch", "image": "res://images/notable_ottmar.png",
		"power": "notable.ottmar.power", "power_text": "notable.ottmar.power_text",

		"rookie_merit": 3, "rookie_tier": 3, "damage_percent": 60,
		"about": "notable.ottmar.about",
		"condition": "notable.ottmar.condition", "hint": "notable.ottmar.hint",
		"lines": { "hire": "notable.ottmar.lines.hire", "promote": "notable.ottmar.lines.promote",
			"ally_fall": "notable.ottmar.lines.ally_fall", "fall": "notable.ottmar.lines.fall" },
	},
	"heinz": {
		"name": "ハインツ", "title": "notable.heinz.title", "line": "盾", "path": "sword", "tier": 2, "cost": 40,
		"picked": ["sw_cut_in", "sw_rend"], "technique": "", "perks": [],
		"card": "nb_dragon_sword", "image": "res://images/notable_heinz.png",
		"power": "notable.heinz.power", "power_text": "notable.heinz.power_text",

		"max_hp_percent": 70, "dragon_slayer": 1, "leader_proof": 2, "proven_damage_percent": 130, "unproven_damage_percent": 80,
		"about": "notable.heinz.about",
		"condition": "notable.heinz.condition", "hint": "notable.heinz.hint",
		"lines": { "hire": "notable.heinz.lines.hire", "promote": "notable.heinz.lines.promote",
			"ally_fall": "notable.heinz.lines.ally_fall", "fall": "notable.heinz.lines.fall",
			"fall_proven": "notable.heinz.lines.fall_proven" },
	},
	"ilse": {
		"name": "イルゼ", "title": "notable.ilse.title", "line": "槍", "path": "banner", "tier": 4, "cost": 130,
		"picked": ["command", "bn_drum"], "technique": "war_cry", "perks": ["standard"],
		"card": "nb_black_order", "image": "res://images/notable_ilse.png", "acts": [1, 2, 3], "needs": "black_banner",
		"power": "notable.ilse.power", "power_text": "notable.ilse.power_text",

		"faction_damage": { "human": 6, "bandit": 6, "black_banner": 6 }, "party_faction_damage": 3, "off_faction_percent": 70, "party_wage_discount": 30,
		"about": "notable.ilse.about",
		"condition": "notable.ilse.condition", "hint": "notable.ilse.hint",
		"lines": { "hire": "notable.ilse.lines.hire", "promote": "notable.ilse.lines.promote",
			"ally_fall": "notable.ilse.lines.ally_fall", "fall": "notable.ilse.lines.fall" },
	},
	"gunhild": {
		"name": "グンヒルド", "title": "notable.gunhild.title", "line": "盾", "path": "axe", "tier": 3, "cost": 90,
		"picked": ["smash", "crushing_blow"], "technique": "take_down", "perks": [],
		"card": "nb_grapple", "image": "res://images/notable_gunhild.png", "needs": "north",
		"power": "notable.gunhild.power", "power_text": "notable.gunhild.power_text",

		"sturdy": 3, "max_hp_percent": 150, "card_cost_plus": 1,
		"about": "notable.gunhild.about",
		"condition": "notable.gunhild.condition", "hint": "notable.gunhild.hint",
		"lines": { "hire": "notable.gunhild.lines.hire", "promote": "notable.gunhild.lines.promote", "ally_fall": "notable.gunhild.lines.ally_fall", "fall": "notable.gunhild.lines.fall" },
	},
	"wenzel": {
		"name": "ヴェンツェル", "title": "notable.wenzel.title", "line": "槍", "path": "", "tier": 1, "cost": 60,
		"picked": [], "technique": "", "perks": [],
		"card": "nb_appraise", "image": "res://images/notable_wenzel.png",
		"power": "notable.wenzel.power", "power_text": "notable.wenzel.power_text",

		"reward_percent": 50, "shop_discount": 30, "no_promote": 1, "wage_percent": 200, "max_hp_percent": 50,
		"base_cards": { "res://cards/brace.tres": 2 },
		"about": "notable.wenzel.about",
		"condition": "notable.wenzel.condition", "hint": "notable.wenzel.hint",
		"lines": { "hire": "notable.wenzel.lines.hire", "promote": "",
			"ally_fall": "notable.wenzel.lines.ally_fall", "fall": "notable.wenzel.lines.fall" },
	},
	"lutz": {
		"name": "ルッツ", "title": "notable.lutz.title", "line": "弓", "path": "shadow", "tier": 3, "cost": 0,
		"picked": ["sd_numbing", "blind"], "technique": "shadow_bind", "perks": [],
		"card": "nb_threat", "image": "res://images/notable_lutz.png", "needs": "debt",
		"power": "notable.lutz.power", "power_text": "notable.lutz.power_text",

		"debt_free_wage": 1, "debt_limit_times": 3, "lutz_debt_damage": 4, "profit_wage_percent": 300,
		"about": "notable.lutz.about",
		"condition": "notable.lutz.condition", "hint": "notable.lutz.hint",
		"lines": { "hire": "notable.lutz.lines.hire", "promote": "notable.lutz.lines.promote",
			"ally_fall": "notable.lutz.lines.ally_fall", "fall": "notable.lutz.lines.fall" },
	},
	"foundling": {
		"name": "拾われ子", "title": "", "line": "", "path": "", "tier": 1, "cost": 50,
		"picked": [], "technique": "", "perks": [],
		"card": "nb_mimic", "image": "res://images/notable_foundling.png", "needs": "foundling",
		"power": "notable.foundling.power", "power_text": "notable.foundling.power_text",

		"wage_percent": 50, "promote_merit_cut": 3, "max_hp_percent": 120,
		"about": "notable.foundling.about",
		"condition": "notable.foundling.condition", "hint": "notable.foundling.hint",
		"lines": { "hire": "notable.foundling.lines.hire", "promote": "notable.foundling.lines.promote",
			"ally_fall": "notable.foundling.lines.ally_fall", "fall": "notable.foundling.lines.fall" },
	},

	"ekkehard": {
		"name": "エッケハルト", "title": "notable.ekkehard.title", "line": "弓", "path": "bow", "tier": 4, "cost": 110,
		"picked": ["bw_longbow", "bw_draw_taut"], "technique": "sure_shot", "perks": ["hawk_eye"],
		"card": "nb_hundred_paces", "image": "res://images/notable_ekkehard.png", "acts": [1, 2, 3],
		"power": "notable.ekkehard.power", "power_text": "notable.ekkehard.power_text",

		"ranged_damage": 8, "max_hp_percent": 70, "base_cards": { "res://cards/shoot.tres": 1, "res://cards/poison_arrow.tres": 1 },
		"about": "notable.ekkehard.about",
		"condition": "notable.ekkehard.condition", "hint": "notable.ekkehard.hint",
		"lines": { "hire": "notable.ekkehard.lines.hire", "promote": "notable.ekkehard.lines.promote",
			"ally_fall": "notable.ekkehard.lines.ally_fall", "fall": "notable.ekkehard.lines.fall" },
	},
	"margarete": {
		"name": "マルガレーテ", "title": "notable.margarete.title", "line": "槍", "path": "", "tier": 1, "cost": 90,
		"picked": [], "technique": "", "perks": [],
		"card": "nb_stitch", "image": "res://images/notable_margarete.png",
		"power": "notable.margarete.power", "power_text": "notable.margarete.power_text",

		"heal_after_win": 25, "wage_tier": 4, "no_promote": 1, "max_hp_percent": 50, "promote_line_at": 5,
		"base_cards": { "res://cards/brace.tres": 2 },
		"about": "notable.margarete.about",
		"condition": "notable.margarete.condition", "hint": "notable.margarete.hint",
		"lines": { "hire": "notable.margarete.lines.hire", "promote": "notable.margarete.lines.promote",
			"ally_fall": "notable.margarete.lines.ally_fall", "fall": "notable.margarete.lines.fall" },
	},
	"bruno": {
		"name": "ブルーノ", "title": "notable.bruno.title", "line": "槍", "path": "lance", "tier": 3, "cost": 35,
		"picked": ["lc_hit_run", "lc_spur_on"], "technique": "lc_circle", "perks": [],
		"card": "nb_shaky_thrust", "image": "res://images/notable_bruno.png", "acts": [0],
		"power": "notable.bruno.power", "power_text": "notable.bruno.power_text",

		"flee_below": 50, "fled_strength": 5, "wage_tier": 1,
		"about": "notable.bruno.about",
		"condition": "notable.bruno.condition", "hint": "notable.bruno.hint",
		"lines": { "hire": "notable.bruno.lines.hire", "promote": "notable.bruno.lines.promote",
			"ally_fall": "notable.bruno.lines.ally_fall", "fall": "notable.bruno.lines.fall", "flee": "notable.bruno.lines.flee" },
	},
	"joachim": {
		"name": "ヨアヒム", "title": "notable.joachim.title", "line": "槍", "path": "spear", "tier": 3, "cost": 70,
		"picked": ["leg_sweep", "sp_skewer"], "technique": "sp_break_thrust", "perks": [],
		"card": "nb_grave", "image": "res://images/notable_joachim.png", "needs": "undead",
		"power": "notable.joachim.power", "power_text": "notable.joachim.power_text",

		"faction_damage": { "undead": 10 }, "ally_fall_strength": 5, "other_damage_percent": 80,
		"about": "notable.joachim.about",
		"condition": "notable.joachim.condition", "hint": "notable.joachim.hint",
		"lines": { "hire": "notable.joachim.lines.hire", "promote": "notable.joachim.lines.promote",
			"ally_fall": "notable.joachim.lines.ally_fall", "fall": "notable.joachim.lines.fall" },
	},
	"anselm": {
		"name": "アンゼルム", "title": "notable.anselm.title", "line": "盾", "path": "sword", "tier": 3, "cost": 80,
		"picked": ["sw_cut_in", "sw_rend"], "technique": "sw_mince", "perks": [],
		"card": "nb_breath", "image": "res://images/notable_anselm.png", "pair": "abel",
		"power": "notable.anselm.power", "power_text": "notable.anselm.power_text",

		"twin_combo": 1, "twin_damage_percent": 120, "twin_leave": 1,
		"about": "notable.anselm.about",
		"condition": "notable.anselm.condition", "hint": "notable.anselm.hint",
		"lines": { "hire": "notable.anselm.lines.hire", "promote": "notable.anselm.lines.promote",
			"ally_fall": "notable.anselm.lines.ally_fall", "fall": "notable.anselm.lines.fall" },
	},
	"abel": {
		"name": "アーベル", "title": "notable.abel.title", "line": "盾", "path": "axe", "tier": 3, "cost": 0,
		"picked": ["smash", "ax_strip"], "technique": "ax_whirl", "perks": [],
		"card": "nb_breath", "image": "res://images/notable_abel.png", "pair": "anselm", "needs": "pair",
		"power": "notable.abel.power", "power_text": "notable.abel.power_text",
		"twin_combo": 1, "twin_damage_percent": 120, "twin_leave": 1,
		"about": "notable.abel.about",
		"condition": "notable.abel.condition", "hint": "notable.abel.hint",
		"lines": { "hire": "notable.abel.lines.hire", "promote": "notable.abel.lines.promote",
			"ally_fall": "notable.abel.lines.ally_fall", "fall": "notable.abel.lines.fall" },
	},
	"dorothea": {
		"name": "ドロテア", "title": "notable.dorothea.title", "line": "弓", "path": "shadow", "tier": 2, "cost": 60,
		"picked": ["poison_bundle", "sd_numbing"], "technique": "", "perks": [],
		"card": "nb_low_song", "image": "res://images/notable_dorothea.png", "needs": "cult",
		"power": "notable.dorothea.power", "power_text": "notable.dorothea.power_text",

		"start_enemy_weak": 3, "start_enemy_frail": 2, "max_hp_percent": 50,
		"about": "notable.dorothea.about",
		"condition": "notable.dorothea.condition", "hint": "notable.dorothea.hint",
		"lines": { "hire": "notable.dorothea.lines.hire", "promote": "notable.dorothea.lines.promote",
			"ally_fall": "notable.dorothea.lines.ally_fall", "fall": "notable.dorothea.lines.fall" },
	},
	"reinhard": {
		"name": "ラインハルト", "title": "notable.reinhard.title", "line": "弓", "path": "sniper", "tier": 4, "cost": 110,
		"picked": ["mark", "sn_charged_shot"], "technique": "one_arrow", "perks": ["composure"],
		"card": "nb_name_arrow", "image": "res://images/notable_reinhard.png", "acts": [1, 2, 3],
		"power": "notable.reinhard.power", "power_text": "notable.reinhard.power_text",

		"first_attack_percent": 350, "later_attack_percent": 60,
		"about": "notable.reinhard.about",
		"condition": "notable.reinhard.condition", "hint": "notable.reinhard.hint",
		"lines": { "hire": "notable.reinhard.lines.hire", "promote": "notable.reinhard.lines.promote",
			"ally_fall": "notable.reinhard.lines.ally_fall", "fall": "notable.reinhard.lines.fall" },
	},
	"glick": {
		"name": "グリック", "title": "notable.glick.title", "line": "弓", "path": "shadow", "tier": 2, "cost": 30,
		"picked": ["blind", "poison_bundle"], "technique": "", "perks": [],
		"card": "nb_scavenged", "image": "res://images/notable_glick.png", "needs": "greenskin",
		"power": "notable.glick.power", "power_text": "notable.glick.power_text",

		"extra_loot_chance": 100, "max_hp_percent": 50, "wage_tier": 1,

		"cap_kin": "goblin",
		"about": "notable.glick.about",
		"condition": "notable.glick.condition", "hint": "notable.glick.hint",
		"lines": { "hire": "notable.glick.lines.hire", "promote": "notable.glick.lines.promote",
			"ally_fall": "notable.glick.lines.ally_fall", "fall": "notable.glick.lines.fall" },
	},


	"gottfried": {
		"name": "ゴットフリート", "title": "notable.gottfried.title", "line": "盾", "path": "sword", "tier": 4, "cost": 300,
		"picked": ["sw_cut_down", "riposte"], "technique": "coup_de_grace", "perks": ["sw_bare_edge"],
		"card": "nb_name_call", "image": "res://images/notable_gottfried.png", "needs": "gottfried",
		"power": "notable.gottfried.power", "power_text": "notable.gottfried.power_text",

		"solo_damage_percent": 200, "solo_hurt_cut": 40, "crowd_damage_percent": 70, "crowd_hurt_percent": 130,
		"about": "notable.gottfried.about",
		"condition": "notable.gottfried.condition", "hint": "notable.gottfried.hint",
		"lines": { "hire": "notable.gottfried.lines.hire", "promote": "notable.gottfried.lines.promote",
			"ally_fall": "notable.gottfried.lines.ally_fall", "fall": "notable.gottfried.lines.fall" },
	},

	"elsa": {
		"name": "エルザ", "title": "notable.elsa.title", "line": "工兵", "path": "en_trap", "tier": 3, "cost": 80,
		"picked": ["ent_jaws", "ent_snap_all"], "technique": "en_hunting_ground", "perks": ["en_sharp_teeth"],
		"card": "nb_trail", "image": "res://images/notable_elsa.png",
		"power": "notable.elsa.power", "power_text": "notable.elsa.power_text",
		"start_traps": 2, "trap_damage": 6, "max_hp_percent": 60, "no_attack_cards": 1,
		"about": "notable.elsa.about",
		"condition": "notable.elsa.condition", "hint": "notable.elsa.hint",
		"lines": { "hire": "notable.elsa.lines.hire", "promote": "notable.elsa.lines.promote",
			"ally_fall": "notable.elsa.lines.ally_fall", "fall": "notable.elsa.lines.fall" },
	},
	"klaus": {
		"name": "クラウス", "title": "notable.klaus.title", "line": "工兵", "path": "en_powder", "tier": 4, "cost": 120,
		"picked": ["enp_keg", "enp_chain"], "technique": "en_chain_blast", "perks": ["en_big_powder"],
		"card": "nb_secret_keg", "image": "res://images/notable_klaus.png", "acts": [1, 2, 3],
		"power": "notable.klaus.power", "power_text": "notable.klaus.power_text",
		"keg_percent": 160, "start_keg_card": 1, "keg_self_damage": 4,
		"about": "notable.klaus.about",
		"condition": "notable.klaus.condition", "hint": "notable.klaus.hint",
		"lines": { "hire": "notable.klaus.lines.hire", "promote": "notable.klaus.lines.promote",
			"ally_fall": "notable.klaus.lines.ally_fall", "fall": "notable.klaus.lines.fall" },
	},
	"nina": {
		"name": "ニーナ", "title": "notable.nina.title", "line": "ならず者", "path": "rg_dagger", "tier": 4, "cost": 130,
		"picked": ["rgd_one_stab", "rgd_twin_blades"], "technique": "rg_final_stab", "perks": ["dg_back"],
		"card": "nb_last_stab", "image": "res://images/notable_nina.png", "acts": [1, 2, 3],
		"power": "notable.nina.power", "power_text": "notable.nina.power_text",
		"start_hide": 2, "behind_percent": 170, "front_percent": 50, "unhidden_hurt_percent": 150,
		"about": "notable.nina.about",
		"condition": "notable.nina.condition", "hint": "notable.nina.hint",
		"lines": { "hire": "notable.nina.lines.hire", "promote": "notable.nina.lines.promote",
			"ally_fall": "notable.nina.lines.ally_fall", "fall": "notable.nina.lines.fall" },
	},
	"benno": {
		"name": "ベンノ", "title": "notable.benno.title", "line": "ならず者", "path": "rg_thief", "tier": 3, "cost": 40,
		"picked": ["rgt_skim", "rgt_x_grab"], "technique": "rg_snatch", "perks": ["rg_appraiser"],
		"card": "nb_pilfer", "image": "res://images/notable_benno.png",
		"power": "notable.benno.power", "power_text": "notable.benno.power_text",
		"battle_reward_percent": 20, "town_free_item": 1, "town_gold_loss_percent": 10,
		"about": "notable.benno.about",
		"condition": "notable.benno.condition", "hint": "notable.benno.hint",
		"lines": { "hire": "notable.benno.lines.hire", "promote": "notable.benno.lines.promote",
			"ally_fall": "notable.benno.lines.ally_fall", "fall": "notable.benno.lines.fall" },
	},


	"takaya": {
		"name": "タカヤ", "title": "notable.takaya.title", "line": "盾", "path": "axe", "tier": 3, "cost": 90, "cost_by_tier": { 4: 120 },
		"picked": ["smash", "ax_x_overhead"], "technique": "frenzy", "perks": [], "up_perks": ["adversity"],
		"card": "nb_the_game", "image": "res://images/notable_takaya.png", "acts": [1, 2],
		"power": "notable.takaya.power", "power_text": "notable.takaya.power_text",
		"own_kill_strength": 2, "others_kill_strength": 1,
		"about": "notable.takaya.about",
		"condition": "notable.takaya.condition", "hint": "notable.takaya.hint",
		"lines": { "hire": "notable.takaya.lines.hire", "promote": "notable.takaya.lines.promote",
			"ally_fall": "notable.takaya.lines.ally_fall", "fall": "notable.takaya.lines.fall" },
	},
	"raijin": {
		"name": "ライジン", "title": "notable.raijin.title", "line": "盾", "path": "sword", "tier": 3, "cost": 90, "cost_by_tier": { 4: 120 },
		"picked": ["riposte", "sw_parry_cut"], "technique": "return_cut", "perks": [], "up_perks": ["sw_read"],
		"card": "nb_thunder_back", "image": "res://images/notable_raijin.png", "acts": [1, 2],
		"power": "notable.raijin.power", "power_text": "notable.raijin.power_text",
		"solo_percent": 150, "start_parry": 1, "ally_block_percent": 50,
		"about": "notable.raijin.about",
		"condition": "notable.raijin.condition", "hint": "notable.raijin.hint",
		"lines": { "hire": "notable.raijin.lines.hire", "promote": "notable.raijin.lines.promote",
			"ally_fall": "notable.raijin.lines.ally_fall", "fall": "notable.raijin.lines.fall" },
	},
	"charles": {
		"name": "シャルル", "title": "notable.charles.title", "line": "槍", "path": "banner", "tier": 3, "cost": 100, "cost_by_tier": { 4: 130 },
		"picked": ["command", "bn_order"], "technique": "bn_rouse", "perks": [], "up_perks": ["tactics"],
		"card": "nb_talk_out", "image": "res://images/notable_charles.png", "acts": [1, 2],
		"power": "notable.charles.power", "power_text": "notable.charles.power_text",
		"start_draw": 2, "merit_cut_percent": 20, "wage_percent": 150,
		"about": "notable.charles.about",
		"condition": "notable.charles.condition", "hint": "notable.charles.hint",
		"lines": { "hire": "notable.charles.lines.hire", "promote": "notable.charles.lines.promote",
			"ally_fall": "notable.charles.lines.ally_fall", "fall": "notable.charles.lines.fall" },
	},
}



const FOUNDLING_BUILDS:= {
	"盾": { "path": "shield", "picked": ["iron_wall", "sh_shield_hit"], "technique": "stand" },
	"槍": { "path": "spear", "picked": ["leg_sweep", "sp_chase"], "technique": "sp_chain_thrust" },
	"弓": { "path": "bow", "picked": ["nock", "bw_longbow"], "technique": "sure_shot" },
}


const FRIEND_LINES:= [
	"notable.friend_lines.0",
	"notable.friend_lines.1",
	"notable.friend_lines.2",
	"notable.friend_lines.3",
	"notable.friend_lines.4",
	"notable.friend_lines.5",
]


static func has(id: String) -> bool:
	return NOTABLES.has(id)




static func rename_in(text: String, party = null) -> String:
	if text == "":
		return text

	var list: Array = party if party is Array else (load("res://scripts/battle.gd").party as Array)
	for merc in list:
		if not (merc is Merc) or not has(merc.notable) or merc.notable == "foundling":
			continue
		var before:= MercTypes.shown_name(String(NOTABLES[merc.notable]["name"]))
		var now:= MercTypes.shown_name(merc.display_name)
		if before == "" or before == now or not text.contains(before):
			continue

		if now.contains(before):
			var mark:= "\u0001"
			text = text.replace(now, mark).replace(before, mark).replace(mark, now)
		else:
			text = text.replace(before, now)
	return text



static func full_name(id: String) -> String:

	if id == "foundling":
		return L.t("notable.full_name.foundling", { "name": MercTypes.shown_name(foundling_name()) }) if foundling_name() != "" else MercTypes.shown_name(NOTABLES[id]["name"])

	if has(id) and NOTABLES[id].has("pair") and NOTABLES[id].get("needs", "") != "pair":
		return L.t("notable.full_name.pair", { "title": L.t(NOTABLES[id]["title"]), "name": MercTypes.shown_name(NOTABLES[id]["name"]),
			"pair": MercTypes.shown_name(NOTABLES[NOTABLES[id]["pair"]]["name"]) })
	return L.t("notable.called", { "title": L.t(NOTABLES[id]["title"]), "name": MercTypes.shown_name(NOTABLES[id]["name"]) }) if has(id) else ""



static func foundling_name() -> String:
	return String(Records.notable_data().get("foundling", {}).get("name", ""))


static func foundling_line() -> String:
	var line:= String(Records.notable_data().get("foundling", {}).get("line", ""))
	return line if FOUNDLING_BUILDS.has(line) else ""



static func stat(merc: Merc, key: String, fallback: int = 0) -> int:
	if merc == null or not has(merc.notable):
		return fallback

	if key == "max_hp_percent" and merc.proven:
		return fallback
	return NOTABLES[merc.notable].get(key, fallback)



static func party_max(party: Array, key: String) -> int:
	var best:= 0
	for merc in party:
		if merc != null and not merc.is_dead():
			best = maxi(best, stat(merc, key))
	return best



static func party_stat(party: Array, key: String) -> int:
	var total:= 0
	for merc in party:
		if merc != null and not merc.is_dead():
			total += stat(merc, key)
	return total



static func holder_name(party: Array, key: String) -> String:
	for merc in party:
		if merc != null and not merc.is_dead() and stat(merc, key) != 0:
			return merc.called()
	return ""



static func damage_against(merc: Merc, enemy: Enemy) -> int:
	if merc == null or not has(merc.notable) or enemy == null:
		return 0
	return NOTABLES[merc.notable].get("faction_damage", {}).get(enemy.faction, 0)



static func describe_power(id: String) -> String:
	return "%s: %s" % [L.t(NOTABLES[id]["power"]), L.t(NOTABLES[id]["power_text"])] if has(id) else ""


static func card_path(id: String) -> String:
	return "res://cards/%s.tres" % NOTABLES[id]["card"] if has(id) else ""



static func image_path(id: String, fallback: String = "") -> String:
	var path: String = NOTABLES.get(id, {}).get("image", "")
	return path if path != "" and ResourceLoader.exists(path) else fallback



static func chip(id: String, size: int = 20) -> Control:

	return Icons.chip("notable", L.t("notable.chip_title", { "power": L.t(NOTABLES[id]["power"]) }), L.t(NOTABLES[id]["power_text"]), size, Icons.PLAIN, COLOR)





static func make(id: String) -> Merc:
	var info: Dictionary = NOTABLES[id]
	var line: String = info["line"]
	var path: String = info["path"]
	var picked: Array = info["picked"]
	var technique: String = info["technique"]
	var merc_name: String = info["name"]
	if id == "foundling":
		line = foundling_line() if foundling_line() != "" else "盾"

		var build: Dictionary = FOUNDLING_BUILDS[line]
		if int(info["tier"]) >= 2:
			path = build["path"]
			picked = build["picked"]
			technique = build["technique"] if int(info["tier"]) >= Techniques.FIRST_TIER else ""
		merc_name = foundling_name() if foundling_name() != "" else info["name"]
	var merc:= Merc.new(Paths.job(path, line, info["tier"]), merc_name)
	merc.notable = id
	merc.path = path
	merc.picked_cards = picked.duplicate()
	merc.technique = technique
	merc.perks = info["perks"].duplicate()
	if id == "foundling":

		merc.epithet = "foundling"
		merc.foundling = true
	if info.get("max_hp", 0) != 0:
		merc.bonus_max_hp += info["max_hp"]

	merc.rebuild()
	merc.hp = merc.max_hp
	merc.started_tier = merc.tier
	merc.history["hp"] = merc.max_hp
	return merc




const ACT3_BOOST_ACT:= 2
const ACT3_BOOST_SKIP:= ["no_promote", "rookie_tier"]



static func arrival_tier(id: String, act: int) -> int:
	var info: Dictionary = NOTABLES[id]
	var tier:= int(info["tier"])
	if act != ACT3_BOOST_ACT or tier != 3 or id == "foundling":
		return tier
	for key in ACT3_BOOST_SKIP:
		if info.has(key):
			return tier
	return maxi(tier, Tavern.ace_tier(act))




static func make_for_act(id: String, act: int) -> Merc:
	var merc:= make(id)
	var target:= arrival_tier(id, act)
	while merc.tier < target and merc.next_type() != "":
		merc._apply_type(merc.next_type())
	if merc.tier > int(NOTABLES[id]["tier"]):
		Paths.randomize(merc)

		if NOTABLES[id].has("up_perks"):
			merc.perks = NOTABLES[id]["up_perks"].duplicate()
		merc.hp = merc.max_hp
		merc.started_tier = merc.tier
		merc.history["hp"] = merc.max_hp
	return merc



static func arrival_cost(id: String, tier: int) -> int:
	var info: Dictionary = NOTABLES[id]
	var base_tier:= int(info["tier"])
	var cost: int = info["cost"]

	if info.get("cost_by_tier", {}).has(tier):
		return int(info["cost_by_tier"][tier])
	if tier > base_tier:
		cost += MercTypes.HIRE_COSTS[tier] - MercTypes.HIRE_COSTS[base_tier]
	return cost








static func available(id: String, act: int, with_debt: bool = true) -> bool:
	if not has(id) or id in Run.notables_hired or Records.notable_down(id):
		return false
	var info: Dictionary = NOTABLES[id]
	if info.has("acts") and act not in info["acts"]:
		return false


	if int(info["tier"]) < Tavern.base_tier(act):
		return false
	match info.get("needs", ""):
		"black_banner":
			return Records.data.get("calamity_clears", {}).get("black_banner", 0) > 0
		"north":
			return "north" in Records.open_factions()
		"debt":
			return with_debt and Run.gold < 0
		"foundling":
			return foundling_line() != ""

		"undead", "cult", "greenskin":
			return info["needs"] in Records.open_factions()

		"pair":
			return false

		"gottfried":
			return Records.gottfried_beaten() and not Run.gottfried_now
	return true



static func candidates(act: int, with_debt: bool = true) -> Array:
	return NOTABLES.keys().filter(func(id): return available(id, act, with_debt))



static func pick(pool: Array) -> String:
	if pool.is_empty():
		return ""
	var weighted:= []
	for id in pool:
		for i in (DRAGON_WEIGHT if id == "heinz" and Run.calamity == "dragon" else 1):
			weighted.append(id)
	return weighted.pick_random()





static var last_line: Array = []

const PANEL_NAME:= "MercLine"
const LINE_SECONDS:= 4.5



static func line_of(merc: Merc, kind: String) -> String:
	if merc == null or not has(merc.notable):
		return ""
	var lines: Dictionary = NOTABLES[merc.notable]["lines"]
	if kind == "fall" and merc.proven and lines.has("fall_proven"):
		return L.t(lines["fall_proven"])
	return L.t(lines.get(kind, ""))



static func speak(host: Control, merc: Merc, kind: String) -> bool:
	var text:= line_of(merc, kind)
	if text == "":
		return false
	say(host, merc.image, merc.called(), text)
	return true




static func say(host: Control, picture: Texture2D, speaker: String, text: String) -> void:
	if text == "" or Settings.skip_merc_lines:
		return

	text = rename_in(text)
	last_line = [speaker, text]

	if host == null or not host.is_inside_tree() or not Effects.enabled:
		return
	var shown:= 0
	for child in host.get_children():
		if String(child.name).begins_with(PANEL_NAME) and not child.is_queued_for_deletion():
			shown += 1
	var panel:= PanelContainer.new()
	panel.name = PANEL_NAME
	panel.z_index = 80
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.088, 0.069, 0.054, 0.94)
	style.border_color = COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	if picture != null:
		var face:= TextureRect.new()
		face.texture = picture
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(60, 72)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(face)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(column)
	var name_label:= UI.make_label(speaker, 14)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.add_theme_color_override("font_color", COLOR)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(name_label)
	var text_label:= UI.make_label(L.t("notable.quote", { "text": text }), 17)
	UI.style_flavor(text_label)
	text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.custom_minimum_size.x = 400
	text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(text_label)
	host.add_child(panel)

	panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.position = Vector2(12, host.size.y - 12 - 96 * (shown + 1))
	panel.modulate.a = 0.0
	var tween:= panel.create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.25)
	tween.tween_interval(LINE_SECONDS)
	tween.tween_property(panel, "modulate:a", 0.0, 0.5)
	tween.tween_callback(panel.queue_free)






static func codex_entries() -> Array:
	var made:= []
	for id in Notables.NOTABLES:
		var info: Dictionary = Notables.NOTABLES[id]

		if info.get("needs", "") == "pair":
			continue
		var counts:= Records.notable_counts(id)
		var card:= load(Notables.card_path(id)) as CardData
		var path_id: String = info["path"]
		var line: String = info["line"]
		if id == "foundling":
			line = Notables.foundling_line() if Notables.foundling_line() != "" else "盾"
			path_id = Notables.FOUNDLING_BUILDS[line]["path"]
		var job_id:= Paths.job(path_id, line, info["tier"])
		var job: Dictionary = MercTypes.TYPES[job_id]
		var shape: String = L.t("notable.codex.shape" if path_id != "" else "notable.codex.shape_no_path",
			{ "job": MercTypes.job_name(job_id), "stars": "★".repeat(info["tier"]), "path": Paths.path_name(path_id) })
		if id == "foundling":
			shape = L.t("notable.codex.shape_foundling")

		var act3_tier:= arrival_tier(id, ACT3_BOOST_ACT)
		if act3_tier > int(info["tier"]):
			shape += L.t("notable.codex.shape_act3", { "stars": "★".repeat(act3_tier) })
		var cost_text: String = str(info["cost"]) if info["cost"] > 0 else L.t("notable.codex.no_cost")

		if info.get("cost_by_tier", {}).has(act3_tier) and act3_tier > int(info["tier"]):
			cost_text = L.t("r502.codex.cost_up", { "cost": info["cost"], "stars": "★".repeat(act3_tier), "up": info["cost_by_tier"][act3_tier] })
		var lines: PackedStringArray = [L.t(info["about"]), "",
			L.t("notable.codex.condition", { "text": L.t(info["condition"]) }),
			L.t("notable.codex.shape_line", { "shape": shape }),
			L.t("notable.codex.cost_line", { "cost": cost_text }),
			L.t("notable.codex.power_line", { "power": L.t(info["power"]), "text": L.t(info["power_text"]) }),
			L.t("notable.codex.card_line", { "card": card.shown_name(), "cost": card.cost, "text": card.describe_for_tier(info["tier"]).replace("\n", L.t("battle.sep.comma")) }),
			"", L.t("notable.quote", { "text": L.t(info["lines"]["hire"]) })]
		made.append({
			"group": "名のある傭兵", "name": Notables.full_name(id), "tier": 0, "max_hp": 0,
			"image": Notables.image_path(id, job["image"]), "size": Notables.IMAGE_SIZE, "pattern": [],
			"known": Records.notable_known(id), "hint": L.t(info["hint"]), "notable": id,
			"summary": L.t("notable.codex.summary", { "hired": counts["hired"], "fallen": counts["fallen"], "status": Notables.status_text(id) }),
			"plain": "\n".join(lines),

			"tabs": [{ "title": L.t("notable.codex.tab_person"), "text": "%s\n\n%s" % [L.t(info["about"]), "\n".join(info["lines"].values().map(func(said): return L.t("notable.quote", { "text": L.t(said) })))] },


				{ "title": L.t("notable.codex.tab_power"), "rows": [
					{ "icon": Notables.chip(id, 30), "name": L.t("notable.codex.power_name", { "power": L.t(info["power"]) }), "text": L.t(info["power_text"]), "color": Color(1.0, 0.85, 0.3) },
					{ "icon": "map_town", "name": L.t("notable.codex.condition_name"), "text": L.t(info["condition"]) },
					{ "icon": UI.make_stars(maxi(int(info["tier"]), 1), 12), "name": L.t("notable.codex.shape_name"), "text": shape },
					{ "icon": "gold", "name": L.t("notable.codex.cost_name"), "text": cost_text }],
					"card_groups": [{ "title": L.t("notable.codex.card_title", { "card": card.shown_name(), "cost": card.cost }), "cards": [{ "path": Notables.card_path(id), "tier": info["tier"] }] }] }],
		})
	return made



static func status_text(id: String) -> String:
	if Records.notable_down(id):
		return L.t("notable.status.down")
	return L.t("notable.status.open")
