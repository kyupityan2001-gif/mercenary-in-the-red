class_name Supplies
extends RefCounted


































































const Battle:= preload("res://scripts/battle.gd")

const START:= "start"
const NORMAL:= "normal"
const RARE:= "rare"
const EPIC:= "epic"
const BOSS:= "boss"

const GUILD:= "guild"



const OLD:= "old"
const OLD_RELICS:= ["warm_stone", "old_medicine", "old_vault_key", "old_spyglass", "old_forge_ember", "old_signal_mirror",
	"old_signpost", "lullaby_flute", "rustless_sword", "spiral_shield"]

const BARROW:= "barrow"

const DUEL:= "duel"

const EVENT:= "event"

const CURSE:= "curse"
const CURSE_COLOR:= Color(0.62, 0.16, 0.2)



const ORIGIN:= "origin"
const ORIGIN_COLOR:= Color(0.36, 0.84, 0.78)

const OLD_CHEST_CHANCE:= 8
const OLD_TOWN_CHANCE:= 20



const RARITY_NAMES:= { START: "supply.rarity.start", NORMAL: "supply.rarity.normal", RARE: "supply.rarity.rare", EPIC: "supply.rarity.epic", BOSS: "supply.rarity.boss", GUILD: "supply.rarity.guild", OLD: "supply.rarity.old", DUEL: "supply.rarity.duel", CURSE: "supply.rarity.curse", BARROW: "supply.rarity.barrow", EVENT: "supply.rarity.rare", ORIGIN: "supply.rarity.origin" }
const RARITY_COLORS:= {
	START: Grades.COLORS[Grades.FINE], NORMAL: Grades.COLORS[Grades.COMMON], RARE: Grades.COLORS[Grades.FINE],
	EPIC: Grades.COLORS[Grades.RARE], BOSS: Grades.COLORS[Grades.MASTER], GUILD: Grades.COLORS[Grades.MASTER], OLD: Grades.COLORS[Grades.RELIC],
	DUEL: Grades.COLORS[Grades.MASTER], CURSE: CURSE_COLOR, BARROW: Grades.COLORS[Grades.RARE], EVENT: Grades.COLORS[Grades.FINE],
	ORIGIN: ORIGIN_COLOR,
}
const RARITY_SHAPES:= { START: "grade_fine", NORMAL: "grade_common", RARE: "grade_fine", EPIC: "grade_rare", BOSS: "grade_master", GUILD: "grade_master", OLD: "grade_relic", DUEL: "grade_master", CURSE: "grade_relic", BARROW: "grade_rare", EVENT: "grade_fine", ORIGIN: "grade_rare" }


const PLAIN_IDS:= ["company_banner", "cauldron", "ledger", "medicine_chest", "big_cart", "spare_tent", "gambling_tiles", "key_ring"]
const _RARITY_MARKS:= { START: "supply.mark.start", BOSS: "supply.mark.boss", GUILD: "supply.mark.guild", OLD: "supply.mark.old", DUEL: "supply.mark.duel", BARROW: "supply.mark.barrow", EVENT: "supply.mark.event" }



static func grade_text(rarity: String) -> String:
	return L.t(RARITY_NAMES[rarity]) + L.t(_RARITY_MARKS.get(rarity, ""))



static func grade_label(id: String) -> String:

	if is_curse(id):
		return L.t("supply.curse")
	if is_origin(id):
		return L.t("supply.origin_grade")
	return Grades.grade_name(Grades.of_supply(id)) + L.t(_RARITY_MARKS.get(SUPPLIES.get(id, {}).get("rarity", ""), ""))



static func grade_color(id: String) -> Color:
	if is_curse(id):
		return CURSE_COLOR
	if is_origin(id):
		return ORIGIN_COLOR
	return Grades.color(Grades.of_supply(id))



static func is_curse(id: String) -> bool:
	return SUPPLIES.get(id, {}).get("rarity", "") == CURSE



static func is_origin(id: String) -> bool:
	return SUPPLIES.get(id, {}).get("rarity", "") == ORIGIN

const RARITY_ORDER:= [START, NORMAL, RARE, EPIC, BOSS, GUILD, OLD, DUEL, CURSE, BARROW]




static func listed(id: String) -> bool:
	return SUPPLIES.get(id, {}).get("rarity", "") not in [OLD, BARROW, ORIGIN]



static func is_barrow(id: String) -> bool:
	return SUPPLIES.get(id, {}).get("rarity", "") == BARROW



static func is_relic(id: String) -> bool:
	return id in OLD_RELICS



static func relic_name(id: String) -> String:
	return Equipment.item_name(id) if Equipment.ITEMS.has(id) else supply_name(id)



# 道ごとの備品は、団にその道の傭兵がいる時だけ出す
static func path_ok(id: String) -> bool:
	var path: String = SUPPLIES.get(id, {}).get("for_path", "")
	return path == "" or Battle.party.any(func(merc): return merc != null and merc.path == path)


# その傭兵の道に効く備品の数値を足し合わせる（pt_damage・pt_block・pt_start_block）
static func path_stat(merc, key: String) -> int:
	if not enabled or merc == null or String(merc.get("path")) == "":
		return 0
	var total:= 0
	for id in Run.supplies:
		var one: Dictionary = SUPPLIES.get(id, {})
		if one.get("for_path", "") == merc.path:
			total += int(one.get(key, 0))
	return total


# その傭兵の道に効く備品の状態（pt_start・pt_hit）。{ 状態: 数 }
static func path_statuses(merc, key: String) -> Dictionary:
	var found:= {}
	if not enabled or merc == null or String(merc.get("path")) == "":
		return found
	for id in Run.supplies:
		var one: Dictionary = SUPPLIES.get(id, {})
		if one.get("for_path", "") == merc.path:
			for status in one.get(key, {}):
				found[status] = int(found.get(status, 0)) + int(one[key][status])
	return found


static func line_of(id: String) -> String:
	return SUPPLIES.get(id, {}).get("for_line", "")




static func favored_lines() -> Array:
	var lines:= []
	var gear: Array = Run.stash.duplicate()
	for merc in Battle.party:
		gear.append_array(merc.gear())
	for line in Run.supplies.map(func(id): return line_of(id)) + gear.map(func(id): return Equipment.line_of(id)):
		if line != "" and line not in lines and Records.line_open(line):
			lines.append(line)
	return lines




static func old_pool() -> Array:
	return []

const LICENSE:= "guild_license"


const LICENSE_PRICES:= [300, 500]

const GUILD_FEES:= [200, 350]




static func license_count() -> int:
	return Run.supplies.count(LICENSE)



static func license_price() -> int:
	# クイックモードは金の入りが少ないので、2枚目も 300 のまま
	if Run.quick:
		return LICENSE_PRICES[0]
	return LICENSE_PRICES[mini(license_count(), LICENSE_PRICES.size() - 1)]



static func guild_fee() -> int:
	return GUILD_FEES[mini(license_count(), GUILD_FEES.size() - 1)]



const CHEST_ODDS:= [[25, 35, 36, 4], [15, 30, 47, 8], [10, 20, 58, 12]]
const CHEST_GRADES:= [Grades.COMMON, Grades.GOOD, Grades.FINE, Grades.RARE]

const CHEST_GOLD:= 60

const BOSS_CHOICES:= 3

const WRIT:= "muster_writ"

const DAMAGE_CAP:= 50

const THORNS_BY_TIER:= [2, 3, 4, 5, 6]


const ONCE_STATS:= ["shuffle_draw", "rogue_hit_poison", "elite_gold"]

const CROWN_TAKER_LIMIT:= 5

const SUPPLIES:= {

	"company_banner": { "name": "supply.company_banner.name", "rarity": NORMAL, "text": "supply.company_banner.text", "start_block_percent": 10 },
	"cauldron": { "name": "supply.cauldron.name", "rarity": NORMAL, "text": "supply.cauldron.text", "four_win_heal_percent": 5 },
	"ledger": { "name": "supply.ledger.name", "rarity": NORMAL, "text": "supply.ledger.text", "reward_percent": 20 },
	"medicine_chest": { "name": "supply.medicine_chest.name", "rarity": NORMAL, "text": "supply.medicine_chest.text", "visit_heal_percent": 3 },
	"wagon": { "name": "supply.wagon.name", "rarity": NORMAL, "text": "supply.wagon.text", "free_swaps": 1 },

	"big_cart": { "name": "supply.big_cart.name", "rarity": NORMAL, "text": "supply.big_cart.text", "cargo_room": 4 },
	"wooden_sword": { "name": "supply.wooden_sword.name", "rarity": NORMAL, "text": "supply.wooden_sword.text", "rookie_merit": 1 },
	"grindstone": { "name": "supply.grindstone.name", "rarity": NORMAL, "text": "supply.grindstone.text", "first_turn_damage_percent": 20 },
	"watch_horn": { "name": "supply.watch_horn.name", "rarity": NORMAL, "text": "supply.watch_horn.text", "first_turn_draw": 2 },




	"worn_manual": { "name": "supply.worn_manual.name", "rarity": NORMAL, "text": "supply.worn_manual.text", "shuffle_draw": 1 },
	"flint": { "name": "supply.flint.name", "rarity": NORMAL, "text": "supply.flint.text", "saved_energy_draw": 1 },
	"courier_horse": { "name": "supply.courier_horse.name", "rarity": RARE, "text": "supply.courier_horse.text", "third_card_draw": 1 },
	"watchtower": { "name": "supply.watchtower.name", "rarity": RARE, "text": "supply.watchtower.text", "keep_card": 1 },

	"old_survey": { "name": "supply.old_survey.name", "rarity": RARE, "text": "supply.old_survey.text", "map_shortcut": 1, "gain_shortcut": 2 },
	"big_pack": { "name": "supply.big_pack.name", "rarity": EPIC, "text": "supply.big_pack.text", "turn_draw": 1 },
	"drover_whip": { "name": "supply.drover_whip.name", "rarity": EPIC, "text": "supply.drover_whip.text", "turn_energy": 1, "front_turn_hp_loss_percent": 10 },
	"spare_tent": { "name": "supply.spare_tent.name", "rarity": NORMAL, "text": "supply.spare_tent.text", "rest_bonus_percent": 15 },

	"shield_rack": { "name": "supply.shield_rack.name", "rarity": NORMAL, "text": "supply.shield_rack.text", "shield_armor_percent": 20 },
	"spear_rack": { "name": "supply.spear_rack.name", "rarity": NORMAL, "text": "supply.spear_rack.text", "spear_damage_percent": 10 },

	# 道ごとの備品：その道の傭兵だけに効く（団にその道の傭兵がいないと、出てこない）
	"sup_path_shield": { "name": "supply.sup_path_shield.name", "rarity": RARE, "text": "supply.sup_path_shield.text", "for_path": "shield", "pt_block": 3 },
	"sup_path_sword": { "name": "supply.sup_path_sword.name", "rarity": RARE, "text": "supply.sup_path_sword.text", "for_path": "sword", "pt_damage": 2 },
	"sup_path_spear": { "name": "supply.sup_path_spear.name", "rarity": RARE, "text": "supply.sup_path_spear.text", "for_path": "spear", "pt_hit": { "vulnerable": 1 } },
	"sup_path_banner": { "name": "supply.sup_path_banner.name", "rarity": RARE, "text": "supply.sup_path_banner.text", "for_path": "banner", "pt_block": 2, "pt_start_block": 4 },
	"sup_path_bow": { "name": "supply.sup_path_bow.name", "rarity": RARE, "text": "supply.sup_path_bow.text", "for_path": "bow", "pt_hit": { "poison": 1 } },
	"sup_path_shadow": { "name": "supply.sup_path_shadow.name", "rarity": RARE, "text": "supply.sup_path_shadow.text", "for_path": "shadow", "pt_start": { "hide": 1 } },
	"sup_path_axe": { "name": "supply.sup_path_axe.name", "rarity": RARE, "text": "supply.sup_path_axe.text", "for_path": "axe", "pt_start": { "strength": 1 } },
	"sup_path_lance": { "name": "supply.sup_path_lance.name", "rarity": RARE, "text": "supply.sup_path_lance.text", "for_path": "lance", "pt_damage": 3 },
	"sup_path_sniper": { "name": "supply.sup_path_sniper.name", "rarity": RARE, "text": "supply.sup_path_sniper.text", "for_path": "sniper", "pt_start": { "concentration": 2 } },
	"sup_path_rg_dagger": { "name": "supply.sup_path_rg_dagger.name", "rarity": RARE, "text": "supply.sup_path_rg_dagger.text", "for_path": "rg_dagger", "pt_start": { "dodge": 2 } },
	"sup_path_rg_venom": { "name": "supply.sup_path_rg_venom.name", "rarity": RARE, "text": "supply.sup_path_rg_venom.text", "for_path": "rg_venom", "pt_hit": { "poison": 2 } },
	"sup_path_rg_thief": { "name": "supply.sup_path_rg_thief.name", "rarity": RARE, "text": "supply.sup_path_rg_thief.text", "for_path": "rg_thief", "pt_damage": 2, "pt_start": { "dodge": 1 } },
	"sup_path_en_fort": { "name": "supply.sup_path_en_fort.name", "rarity": RARE, "text": "supply.sup_path_en_fort.text", "for_path": "en_fort", "pt_start_block": 8 },
	"sup_path_en_trap": { "name": "supply.sup_path_en_trap.name", "rarity": RARE, "text": "supply.sup_path_en_trap.text", "for_path": "en_trap", "pt_hit": { "weak": 1 } },
	"sup_path_en_powder": { "name": "supply.sup_path_en_powder.name", "rarity": RARE, "text": "supply.sup_path_en_powder.text", "for_path": "en_powder", "pt_hit": { "burn": 2 } },
	"quiver_bundle": { "name": "supply.quiver_bundle.name", "rarity": NORMAL, "text": "supply.quiver_bundle.text", "bow_start_aim": 2 },
	"whetstone_box": { "name": "supply.whetstone_box.name", "rarity": NORMAL, "text": "supply.whetstone_box.text", "first_attack_break": 1 },
	"bandage_roll": { "name": "supply.bandage_roll.name", "rarity": NORMAL, "text": "supply.bandage_roll.text", "half_heal_percent": 10 },
	"scout_dog": { "name": "supply.scout_dog.name", "rarity": NORMAL, "text": "supply.scout_dog.text", "see_jackpot": 1 },
	"haggle_scale": { "name": "supply.haggle_scale.name", "rarity": EPIC, "text": "supply.haggle_scale.text", "shop_discount": 15 },
	"loot_sack": { "name": "supply.loot_sack.name", "rarity": RARE, "text": "supply.loot_sack.text", "loot_bonus": 15 },
	"iron_wedge": { "name": "supply.iron_wedge.name", "rarity": NORMAL, "text": "supply.iron_wedge.text", "front_no_knockback": 1 },
	"mail_scraps": { "name": "supply.mail_scraps.name", "rarity": NORMAL, "text": "supply.mail_scraps.text",
		"bare_block_percent": 10 },
	"gambling_tiles": { "name": "supply.gambling_tiles.name", "rarity": NORMAL, "text": "supply.gambling_tiles.text", "gamble_bonus": 10 },
	"key_ring": { "name": "supply.key_ring.name", "rarity": NORMAL, "text": "supply.key_ring.text", "chest_gold": 40 },

	"maul_head": { "name": "supply.maul_head.name", "rarity": NORMAL, "text": "supply.maul_head.text", "single_damage_percent": 20 },
	"thick_cloak": { "name": "supply.thick_cloak.name", "rarity": NORMAL, "text": "supply.thick_cloak.text", "sturdy_front": 1 },

	"banner_pole": { "name": "supply.banner_pole.name", "rarity": NORMAL, "text": "supply.banner_pole.text", "four_start_block": 3 },
	"stew_pot": { "name": "supply.stew_pot.name", "rarity": NORMAL, "text": "supply.stew_pot.text", "win_heal_percent": 5 },
	"long_tent": { "name": "supply.long_tent.name", "rarity": NORMAL, "text": "supply.long_tent.text", "four_rest_bonus_percent": 10 },

	"master_letter": { "name": "supply.master_letter.name", "rarity": NORMAL, "text": "supply.master_letter.text", "dojo_reroll": 1 },

	"capture_rope": { "name": "supply.capture_rope.name", "rarity": NORMAL, "text": "supply.capture_rope.text", "surrender_hp": 5,
		"flavor": "supply.capture_rope.flavor" },


	"first_spear_flag": { "name": "supply.first_spear_flag.name", "rarity": RARE, "text": "supply.first_spear_flag.text", "first_single_percent": 30 },
	"siege_lore": { "name": "supply.siege_lore.name", "rarity": RARE, "text": "supply.siege_lore.text", "heavy_ignore_sturdy": 1 },
	"layered_shield": { "name": "supply.layered_shield.name", "rarity": RARE, "text": "supply.layered_shield.text", "sturdy_all": 1 },

	"abatis": { "name": "supply.abatis.name", "rarity": RARE, "text": "supply.abatis.text", "front_thorns": 1 },
	"repeater_plan": { "name": "supply.repeater_plan.name", "rarity": RARE, "text": "supply.repeater_plan.text", "ranged_echo": 1 },
	"pike_bundle": { "name": "supply.pike_bundle.name", "rarity": RARE, "text": "supply.pike_bundle.text", "reach2_damage_percent": 20 },
	"battering_ram": { "name": "supply.battering_ram.name", "rarity": RARE, "text": "supply.battering_ram.text", "armored_damage_percent": 30 },
	"shadow_cloak": { "name": "supply.shadow_cloak.name", "rarity": RARE, "text": "supply.shadow_cloak.text", "rear_dodge": 1 },
	"fitting_kit": { "name": "supply.fitting_kit.name", "rarity": EPIC, "text": "supply.fitting_kit.text", "double_drop": 1 },
	"elite_necklace": { "name": "supply.elite_necklace.name", "rarity": RARE, "text": "supply.elite_necklace.text", "elite_damage_percent": 20, "elite_gold": 20 },
	"field_hospital": { "name": "supply.field_hospital.name", "rarity": RARE, "text": "supply.field_hospital.text", "win_heal_lowest_percent": 15 },
	"drill_manual": { "name": "supply.drill_manual.name", "rarity": RARE, "text": "supply.drill_manual.text", "promotion_discount": 1 },
	"veteran_oath": { "name": "supply.veteran_oath.name", "rarity": RARE, "text": "supply.veteran_oath.text", "veteran_block_percent": 10 },
	"spare_horse": { "name": "supply.spare_horse.name", "rarity": RARE, "text": "supply.spare_horse.text", "swap_card_discount": 1 },
	"war_drum": { "name": "supply.war_drum.name", "rarity": RARE, "text": "supply.war_drum.text", "drum_turns": 3 },
	"poison_cask": { "name": "supply.poison_cask.name", "rarity": RARE, "text": "supply.poison_cask.text", "poison_bonus": 1 },
	"funeral_bell": { "name": "supply.funeral_bell.name", "rarity": RARE, "text": "supply.funeral_bell.text", "fall_strength": 4 },
	"siege_shield": { "name": "supply.siege_shield.name", "rarity": RARE, "text": "supply.siege_shield.text", "front_turn_block_percent": 10 },
	"muster_notice": { "name": "supply.muster_notice.name", "rarity": RARE, "text": "supply.muster_notice.text",
		"hire_discount": 20, "free_reroll": 1 },
	"smith_tools": { "name": "supply.smith_tools.name", "rarity": RARE, "text": "supply.smith_tools.text", "armor_percent": 20 },
	"tactics_book": { "name": "supply.tactics_book.name", "rarity": RARE, "text": "supply.tactics_book.text", "first_shuffle_free": 1 },

	"duty_roster": { "name": "supply.duty_roster.name", "rarity": RARE, "text": "supply.duty_roster.text", "five_first_cost_cut": 1 },
	"matching_cloaks": { "name": "supply.matching_cloaks.name", "rarity": RARE, "text": "supply.matching_cloaks.text", "five_start_armor": 6 },
	"guild_ledger": { "name": "supply.guild_ledger.name", "rarity": RARE, "text": "supply.guild_ledger.text", "five_wage_discount": 15 },

	"regular_token": { "name": "supply.regular_token.name", "rarity": RARE, "text": "supply.regular_token.text", "tavern_reroll": 1 },
	"peddler_pass": { "name": "supply.peddler_pass.name", "rarity": RARE, "text": "supply.peddler_pass.text", "shop_reroll": 1 },

	"iron_collar": { "name": "supply.iron_collar.name", "rarity": RARE, "text": "supply.iron_collar.text", "captive_room": 1,
		"flavor": "supply.iron_collar.flavor" },
	"ransom_bond": { "name": "supply.ransom_bond.name", "rarity": RARE, "text": "supply.ransom_bond.text", "ransom_percent": 50,
		"flavor": "supply.ransom_bond.flavor" },

	"surgeon_saw": { "name": "supply.surgeon_saw.name", "rarity": EPIC, "text": "supply.surgeon_saw.text", "saw": 1 },

	"golden_cup": { "name": "supply.golden_cup.name", "rarity": EPIC, "text": "supply.golden_cup.text", "elite_merit": 1,
		"flavor": "supply.golden_cup.flavor" },
	"scout_report": { "name": "supply.scout_report.name", "rarity": EPIC, "text": "supply.scout_report.text", "start_vulnerable": 1 },
	"general_tent": { "name": "supply.general_tent.name", "rarity": EPIC, "text": "supply.general_tent.text", "first_turn_energy": 2 },
	"keepsake_box": { "name": "supply.keepsake_box.name", "rarity": EPIC, "text": "supply.keepsake_box.text", "keep_fittings": 1 },

	"unbeaten_shield": { "name": "supply.unbeaten_shield.name", "rarity": EPIC, "text": "supply.unbeaten_shield.text", "front_negate": 2 },
	"last_stand_banner": { "name": "supply.last_stand_banner.name", "rarity": EPIC, "text": "supply.last_stand_banner.text",
		"empty_slot_damage_percent": 20 },
	"piercing_head": { "name": "supply.piercing_head.name", "rarity": EPIC, "text": "supply.piercing_head.text", "turn_first_pierce": 1 },
	"veteran_pot": { "name": "supply.veteran_pot.name", "rarity": EPIC, "text": "supply.veteran_pot.text", "drill_merit_cut": 2, "drill_limit_bonus": 2 },
	"crown_taker": { "name": "supply.crown_taker.name", "rarity": EPIC, "text": "supply.crown_taker.text", "elite_kill_hp_percent": 5 },
	"tireless_donkey": { "name": "supply.tireless_donkey.name", "rarity": EPIC, "text": "supply.tireless_donkey.text", "redraw_fatigue": 1 },

	"first_cut_oath": { "name": "supply.first_cut_oath.name", "rarity": EPIC, "text": "supply.first_cut_oath.text",
		"first_attack_card_percent": 50 },
	"iron_discipline": { "name": "supply.iron_discipline.name", "rarity": EPIC, "text": "supply.iron_discipline.text", "sturdy_all": 5 },

	"command_drum": { "name": "supply.command_drum.name", "rarity": EPIC, "text": "supply.command_drum.text", "five_first_attack_damage": 5 },

	"head_bag": { "name": "supply.head_bag.name", "rarity": EPIC, "text": "supply.head_bag.text", "head_block": 2 },


	"unfallen_line": { "name": "supply.unfallen_line.name", "rarity": BOSS, "text": "supply.unfallen_line.text", "hurt_cut_percent": 25 },

	"generals_baton": { "name": "supply.generals_baton.name", "rarity": BOSS, "text": "supply.generals_baton.text", "baton": 1,
		"flavor": "supply.generals_baton.flavor" },

	"stolen_crown": { "name": "supply.stolen_crown.name", "rarity": BOSS, "text": "supply.stolen_crown.text", "stolen_crown": 1,
		"flavor": "supply.stolen_crown.flavor" },
	"enemy_head": { "name": "supply.enemy_head.name", "rarity": BOSS, "text": "supply.enemy_head.text", "human_start_weak": 2, "head_price": 500,
		"flavor": "supply.enemy_head.flavor" },
	"locked_chest": { "name": "supply.locked_chest.name", "rarity": BOSS, "text": "supply.locked_chest.text", "war_chest_wins": 4, "war_chest_wins_quick": 2, "war_chest_gold": 100,
		"flavor": "supply.locked_chest.flavor" },

	"war_purse": { "name": "supply.war_purse.name", "rarity": BOSS, "text": "supply.war_purse.text", "purse_price": 10, "purse_step": 10, "purse_uses": 2,
		"flavor": "supply.war_purse.flavor" },
	"saving_glass": { "name": "supply.saving_glass.name", "rarity": BOSS, "text": "supply.saving_glass.text", "energy_save": 999,
		"flavor": "supply.saving_glass.flavor" },

	"standing_orders": { "name": "supply.standing_orders.name", "rarity": BOSS, "text": "supply.standing_orders.text",
		"armor_percent": 50, "turn_armor_percent": 10 },
	"second_arrow": { "name": "supply.second_arrow.name", "rarity": BOSS, "text": "supply.second_arrow.text",
		"echo_first_card": 1 },
	"muster_writ": { "name": "supply.muster_writ.name", "rarity": BOSS, "text": "supply.muster_writ.text",
		"party": 1 },
	"captured_banner": { "name": "supply.captured_banner.name", "rarity": BOSS, "text": "supply.captured_banner.text", "turn_energy": 1 },
	"strategist_map": { "name": "supply.strategist_map.name", "rarity": BOSS, "text": "supply.strategist_map.text", "turn_draw": 1, "swap_free": 1 },
	"master_anvil": { "name": "supply.master_anvil.name", "rarity": BOSS, "text": "supply.master_anvil.text",
		"double_fit": 1, "gain_fittings": 2, "flavor": "supply.master_anvil.flavor" },
	"death_roll": { "name": "supply.death_roll.name", "rarity": BOSS, "text": "supply.death_roll.text",
		"damage_percent": 20, "fallen_damage_percent": 10 },
	"royal_charter": { "name": "supply.royal_charter.name", "rarity": BOSS, "text": "supply.royal_charter.text", "charter_wage_cut": 50, "shop_discount": 20 },

	"lord_purse": { "name": "supply.lord_purse.name", "rarity": START, "text": "supply.lord_purse.text", "reward_percent": 10 },
	"muster_call": { "name": "supply.muster_call.name", "rarity": START, "text": "supply.muster_call.text", "hire_discount": 10 },
	"armory_key": { "name": "supply.armory_key.name", "rarity": START, "text": "supply.armory_key.text", "gear_discount": 10 },
	"drill_whistle": { "name": "supply.drill_whistle.name", "rarity": START, "text": "supply.drill_whistle.text", "train_merit": 1 },
	"ration_cart": { "name": "supply.ration_cart.name", "rarity": START, "text": "supply.ration_cart.text", "wage_discount": 10 },
	"referral_letter": { "name": "supply.referral_letter.name", "rarity": START, "text": "supply.referral_letter.text", "reroll_discount": 50 },
	"master_blade": { "name": "supply.master_blade.name", "rarity": START, "text": "supply.master_blade.text", "loot_bonus": 15 },
	"advance_note": { "name": "supply.advance_note.name", "rarity": START, "text": "supply.advance_note.text" },

	"mender_box": { "name": "supply.mender_box.name", "rarity": START, "text": "supply.mender_box.text", "repair_discount": 20 },
	"lord_medkit": { "name": "supply.lord_medkit.name", "rarity": START, "text": "supply.lord_medkit.text", "pouch_extra": 1 },

	"guild_license": { "name": "supply.guild_license.name", "rarity": GUILD,

		"text": "supply.guild_license.text",
		"party": 1, "flavor": "supply.guild_license.flavor" },









	"warm_stone": { "name": "supply.warm_stone.name", "rarity": OLD, "text": "supply.warm_stone.text", "camp_full_restore": 1,
		"flavor": "supply.warm_stone.flavor" },
	"old_medicine": { "name": "supply.old_medicine.name", "rarity": OLD, "text": "supply.old_medicine.text",
		"fallen_return": 1, "flavor": "supply.old_medicine.flavor" },
	"old_vault_key": { "name": "supply.old_vault_key.name", "rarity": OLD, "text": "supply.old_vault_key.text", "no_wages": 1,
		"flavor": "supply.old_vault_key.flavor" },
	"old_spyglass": { "name": "supply.old_spyglass.name", "rarity": OLD, "text": "supply.old_spyglass.text",
		"all_ranged": 1, "flavor": "supply.old_spyglass.flavor" },
	"old_forge_ember": { "name": "supply.old_forge_ember.name", "rarity": OLD, "text": "supply.old_forge_ember.text",
		"forge": 1, "flavor": "supply.old_forge_ember.flavor" },
	"old_signal_mirror": { "name": "supply.old_signal_mirror.name", "rarity": OLD, "text": "supply.old_signal_mirror.text", "turn_energy": 2, "turn_draw": 2,
		"flavor": "supply.old_signal_mirror.flavor" },
	"old_signpost": { "name": "supply.old_signpost.name", "rarity": OLD, "text": "supply.old_signpost.text",
		"see_contents": 1, "reshape": 2, "flavor": "supply.old_signpost.flavor" },



	"duel_cup": { "name": "supply.duel_cup.name", "rarity": DUEL, "text": "supply.duel_cup.text",
		"solo_percent": 50, "flavor": "supply.duel_cup.flavor" },
	"dead_whisper": { "name": "supply.dead_whisper.name", "rarity": CURSE, "text": "supply.dead_whisper.text",
		"start_daze": 1, "flavor": "supply.dead_whisper.flavor" },
	"lullaby_flute": { "name": "supply.lullaby_flute.name", "rarity": OLD, "text": "supply.lullaby_flute.text", "first_turn_sleep": 1,
		"flavor": "supply.lullaby_flute.flavor" },



	"ancestor_flute": { "name": "supply.ancestor_flute.name", "rarity": BARROW, "grade": Grades.FINE, "text": "supply.ancestor_flute.text", "start_block_all": 4,
		"flavor": "supply.ancestor_flute.flavor" },
	"chieftain_horn": { "name": "supply.chieftain_horn.name", "rarity": BARROW, "grade": Grades.RARE, "text": "supply.chieftain_horn.text", "win_free_merit": 1,
		"flavor": "supply.chieftain_horn.flavor" },
	"gravekeeper_keys": { "name": "supply.gravekeeper_keys.name", "rarity": BARROW, "grade": Grades.RARE, "text": "supply.gravekeeper_keys.text", "undead_drop_double": 1,
		"flavor": "supply.gravekeeper_keys.flavor" },
	"martyr_tablet": { "name": "supply.martyr_tablet.name", "rarity": BARROW, "grade": Grades.MASTER, "text": "supply.martyr_tablet.text", "fall_strength": 3,
		"flavor": "supply.martyr_tablet.flavor" },












	"lockpick_ring": { "name": "supply.lockpick_ring.name", "rarity": NORMAL, "for_line": "ならず者", "text": "supply.lockpick_ring.text", "sticky_gold_percent": 100,
		"flavor": "supply.lockpick_ring.flavor" },
	"black_cloak": { "name": "supply.black_cloak.name", "rarity": RARE, "for_line": "ならず者", "text": "supply.black_cloak.text", "rogue_start_dodge": 1,
		"flavor": "supply.black_cloak.flavor" },
	"poison_pot": { "name": "supply.poison_pot.name", "rarity": RARE, "for_line": "ならず者", "text": "supply.poison_pot.text", "rogue_poison_bonus": 2,
		"flavor": "supply.poison_pot.flavor" },
	"thief_code": { "name": "supply.thief_code.name", "rarity": EPIC, "for_line": "ならず者",
		"text": "supply.thief_code.text",
		"sticky_gold_percent": 200, "extra_drop": 1, "shop_markup_percent": 25,
		"flavor": "supply.thief_code.flavor" },
	"venom_bracelet": { "name": "supply.venom_bracelet.name", "rarity": RARE, "for_line": "ならず者",
		"text": "supply.venom_bracelet.text",
		"rogue_hit_poison": 2, "rogue_turn_poison": 1, "flavor": "supply.venom_bracelet.flavor" },
	"light_shoes": { "name": "supply.light_shoes.name", "rarity": NORMAL, "for_line": "ならず者", "text": "supply.light_shoes.text", "flee_extra": 1,
		"flavor": "supply.light_shoes.flavor" },
	"whet_pouch": { "name": "supply.whet_pouch.name", "rarity": NORMAL, "for_line": "ならず者", "text": "supply.whet_pouch.text", "rogue_multi_first": 2,
		"flavor": "supply.whet_pouch.flavor" },
	"spare_timber": { "name": "supply.spare_timber.name", "rarity": NORMAL, "for_line": "工兵", "text": "supply.spare_timber.text", "start_fence_hp": 6,
		"flavor": "supply.spare_timber.flavor" },
	"trap_parts": { "name": "supply.trap_parts.name", "rarity": RARE, "for_line": "工兵", "text": "supply.trap_parts.text", "trap_damage_bonus": 3,
		"flavor": "supply.trap_parts.flavor" },
	"spare_powder": { "name": "supply.spare_powder.name", "rarity": RARE, "for_line": "工兵", "text": "supply.spare_powder.text", "barrel_percent_bonus": 30,
		"flavor": "supply.spare_powder.flavor" },
	"powder_cart": { "name": "supply.powder_cart.name", "rarity": EPIC, "for_line": "工兵",
		"text": "supply.powder_cart.text",
		"start_barrels": 10, "blast_backfire": 3, "flavor": "supply.powder_cart.flavor" },
	"castle_plans": { "name": "supply.castle_plans.name", "rarity": EPIC, "for_line": "工兵",
		"text": "supply.castle_plans.text",
		"fence_limit_bonus": 1, "fence_hp_percent": 50, "fenced_engineer_cut": 30, "flavor": "supply.castle_plans.flavor" },
	"rope_coil": { "name": "supply.rope_coil.name", "rarity": NORMAL, "for_line": "工兵", "text": "supply.rope_coil.text", "fence_draw": 1,
		"flavor": "supply.rope_coil.flavor" },

	"sp_golden_idol": { "name": "supply.sp_golden_idol.name", "rarity": EVENT, "text": "supply.sp_golden_idol.text", "reward_percent": 25, "flavor": "supply.sp_golden_idol.flavor" },
	"sp_red_mask": { "name": "supply.sp_red_mask.name", "rarity": EVENT, "text": "supply.sp_red_mask.text", "start_weak": 1, "flavor": "supply.sp_red_mask.flavor" },
	"sp_dried_mushroom": { "name": "supply.sp_dried_mushroom.name", "rarity": EVENT, "text": "supply.sp_dried_mushroom.text", "win_heal_lowest_percent": 5, "flavor": "supply.sp_dried_mushroom.flavor" },


	"origin_survivors": { "name": "supply.origin_survivors.name", "rarity": ORIGIN, "origin": "survivors", "text": "supply.origin_survivors.text", "flavor": "supply.origin_survivors.flavor" },
	"origin_militia": { "name": "supply.origin_militia.name", "rarity": ORIGIN, "origin": "militia", "text": "supply.origin_militia.text", "flavor": "supply.origin_militia.flavor" },
	"origin_archers": { "name": "supply.origin_archers.name", "rarity": ORIGIN, "origin": "archers", "text": "supply.origin_archers.text", "flavor": "supply.origin_archers.flavor" },
	"origin_lone_wolf": { "name": "supply.origin_lone_wolf.name", "rarity": ORIGIN, "origin": "lone_wolf", "text": "supply.origin_lone_wolf.text", "flavor": "supply.origin_lone_wolf.flavor" },
	"origin_thieves": { "name": "supply.origin_thieves.name", "rarity": ORIGIN, "origin": "thieves", "text": "supply.origin_thieves.text", "flavor": "supply.origin_thieves.flavor" },
	"origin_miners": { "name": "supply.origin_miners.name", "rarity": ORIGIN, "origin": "miners", "text": "supply.origin_miners.text", "flavor": "supply.origin_miners.flavor" },
	"origin_hand_picked": { "name": "supply.origin_hand_picked.name", "rarity": ORIGIN, "origin": "hand_picked", "text": "supply.origin_hand_picked.text", "flavor": "supply.origin_hand_picked.flavor" },
	"origin_lottery": { "name": "supply.origin_lottery.name", "rarity": ORIGIN, "origin": "lottery", "text": "supply.origin_lottery.text", "flavor": "supply.origin_lottery.flavor" },
	"origin_named_band": { "name": "supply.origin_named_band.name", "rarity": ORIGIN, "origin": "named_band", "text": "supply.origin_named_band.text", "flavor": "supply.origin_named_band.flavor" },
	"origin_greenskin": { "name": "supply.origin_greenskin.name", "rarity": ORIGIN, "origin": "greenskin", "text": "supply.origin_greenskin.text", "flavor": "supply.origin_greenskin.flavor" },
	"origin_deserters": { "name": "supply.origin_deserters.name", "rarity": ORIGIN, "origin": "deserters", "text": "supply.origin_deserters.text", "flavor": "supply.origin_deserters.flavor" },
	"origin_dead_band": { "name": "supply.origin_dead_band.name", "rarity": ORIGIN, "origin": "dead_band", "text": "supply.origin_dead_band.text", "flavor": "supply.origin_dead_band.flavor" },
	"origin_debtors": { "name": "supply.origin_debtors.name", "rarity": ORIGIN, "origin": "debtors", "text": "supply.origin_debtors.text", "flavor": "supply.origin_debtors.flavor" },
	"origin_heretics": { "name": "supply.origin_heretics.name", "rarity": ORIGIN, "origin": "heretics", "text": "supply.origin_heretics.text", "flavor": "supply.origin_heretics.flavor" },
	"origin_egg_bearers": { "name": "supply.origin_egg_bearers.name", "rarity": ORIGIN, "origin": "egg_bearers", "text": "supply.origin_egg_bearers.text", "flavor": "supply.origin_egg_bearers.flavor" },
	"origin_cursed_blade": { "name": "supply.origin_cursed_blade.name", "rarity": ORIGIN, "origin": "cursed_blade", "text": "supply.origin_cursed_blade.text", "flavor": "supply.origin_cursed_blade.flavor" },
}


static var enabled:= true



static func has(id: String) -> bool:
	return enabled and id in Run.supplies



static func count(id: String) -> int:
	return Run.supplies.count(id) if enabled else 0



static func stat(key: String) -> int:
	if not enabled:
		return 0
	var total:= 0
	for id in Run.supplies:
		total += SUPPLIES.get(id, {}).get(key, 0)
	return total



static func holder(key: String) -> String:
	if not enabled:
		return ""
	for id in Run.supplies:
		if SUPPLIES.get(id, {}).has(key):
			return id
	return ""



static func part(value: int, percent: int) -> int:
	if percent <= 0:
		return 0
	return maxi((value * percent + 50) / 100, 1)


static func supply_name(id: String) -> String:
	return L.t(SUPPLIES.get(id, {}).get("name", ""))



static func flavor(id: String) -> String:
	return L.t(SUPPLIES.get(id, {}).get("flavor", ""))




static func text_of(id: String) -> String:
	var text: String = L.t(SUPPLIES[id]["text"], { "wins": chest_wins_needed() } if id == "locked_chest" else {})
	if SUPPLIES[id].get("party", 0) > 0:
		text = fix_cap(text)
	# クイックでは魂がたまるのが早い（DeadBand.soul_gain）
	if id == "origin_dead_band" and Run.quick:
		text += L.t("supply.origin_dead_band.quick", { "n": DeadBand.QUICK_SOUL_TIMES })
	return text



static func text_with_flavor(id: String) -> String:
	var text:= text_of(id)

	if SUPPLIES.get(id, {}).get("loot_bonus", 0) > 0:
		text += "\n" + L.t("supply.loot_rise_line")
	return text + ("\n" + L.t("item.quoted", { "text": flavor(id) }) if flavor(id) != "" else "")



static func describe(id: String) -> String:
	return L.t("supply.describe", { "name": supply_name(id), "grade": grade_label(id), "text": text_of(id) })



static func of_rarity(rarity: String) -> Array:
	return SUPPLIES.keys().filter(func(id): return SUPPLIES[id]["rarity"] == rarity)



static func gain(id: String) -> void:
	if not SUPPLIES.has(id):
		return
	Run.supplies.append(id)
	Tally.note_supply()

	if is_curse(id):
		Records.note_hint("curse")
	Records.note_supply(id)
	for n in SUPPLIES[id].get("gain_fittings", 0):
		var pool: Array = Fittings.roll_shop()
		if not pool.is_empty():
			Run.fittings.append(pool[0])
			Records.note_fitting(pool[0])

	if SUPPLIES[id].get("stolen_crown", 0) > 0:
		Run.crown_offers = Crowns.roll_ally()

	# 手に入れたその場で、抜け道をもらう（古い測量図など）
	if SUPPLIES[id].get("gain_shortcut", 0) > 0:
		WorldMap.gain_shortcut(int(SUPPLIES[id]["gain_shortcut"]))

	if id == WRIT:
		Run.camp_state["free_rerolls"] = Run.camp_state.get("free_rerolls", 0) + 1

		Run.writ_offers = roll_writ_recruits().map(func(merc): return SaveGame.pack_merc(merc))



static var origin_enabled:= true



static func origin_supply(origin: String) -> String:
	var id:= "origin_" + origin
	return id if SUPPLIES.has(id) and is_origin(id) else ""




static func ensure_origin_supply() -> void:
	if not origin_enabled:
		return
	var want:= origin_supply(Run.origin)
	for id in Run.supplies.duplicate():
		if is_origin(id) and id != want:
			Run.supplies.erase(id)
	if want != "" and want not in Run.supplies:
		Run.supplies.insert(0, want)





static func writ_hire_tier() -> int:
	if Vows.stat("max_recruit_tier", 99) <= 1:
		return 1
	return 2 if Run.act <= 1 else 3



static func writ_hire_open() -> bool:
	return not Vows.active("no_refill")



static func writ_offer_line() -> String:
	return L.t("supply.writ_offer", { "n": writ_hire_tier() }) if writ_hire_open() else ""




static func roll_writ_recruits() -> Array:
	if not writ_hire_open() or not enabled:
		return []
	var tier:= writ_hire_tier()
	var taken: Array = Battle.party.map(func(merc): return merc.display_name)
	var result: Array = []
	for line in ["盾", "槍", "弓"]:
		var use_line: String = Run.vow_line if Vows.active("one_line") and Run.vow_line != "" else line
		var merc: Merc
		if Origins.ORIGINS.get(Run.origin, {}).get("undead", false):
			merc = Merc.new(MercTypes.LINES[use_line][tier - 1], MercTypes.kin_name("skeleton", taken))
			merc.set_background(Backgrounds.roll())
			merc.set_kin("skeleton")
			merc.undead = true
			Paths.randomize(merc)
		else:
			merc = MercTypes.make_recruit(taken, tier, use_line)
		taken.append(merc.display_name)
		result.append(merc)
	return result




static func roll_chest(act: int) -> String:

	var old:= old_pool()
	if not old.is_empty() and randi() % 100 < OLD_CHEST_CHANCE:
		return old.pick_random()
	var odds: Array = CHEST_ODDS[clampi(act, 0, CHEST_ODDS.size() - 1)]
	var roll:= randi() % 100
	var picked:= 0
	while picked < odds.size() - 1 and roll >= odds[picked]:
		roll -= odds[picked]
		picked += 1

	for distance in CHEST_GRADES.size():
		for index in [picked + distance, picked - distance]:
			if index < 0 or index >= CHEST_GRADES.size():
				continue

			var pool: Array = SUPPLIES.keys().filter(func(id): return SUPPLIES[id]["rarity"] in [NORMAL, RARE, EPIC] and Grades.of_supply(id) == CHEST_GRADES[index] \
		and id not in Run.supplies and Records.supply_open(id) and path_ok(id))
			if not pool.is_empty():
				return pool.pick_random()
	return ""



static func open_chest(act: int, preset: String = "") -> String:

	var id:= preset if preset != "" and preset not in Run.supplies and SUPPLIES.has(preset) else roll_chest(act)

	Run.earn("chest", stat("chest_gold"))
	if id == "":
		Run.earn("chest", CHEST_GOLD)
	else:
		gain(id)
	return id



# 「5人まで」と書いた文を、この出自の団の上限に直す（上限が 6人の出自がある）
static func fix_cap(text: String) -> String:
	var cap:= Origins.party_cap(Run.origin)
	return text if cap == Run.MAX_PARTY else text.replace(L.t("supply.cap_word", { "n": Run.MAX_PARTY }), L.t("supply.cap_word", { "n": cap }))


static func writ_open() -> bool:
	return Run.supplies.count(WRIT) < 2 and Origins.front_party(Run.origin) + Run.supplies.count(WRIT) < Origins.party_cap(Run.origin) \
		and Origins.front_party(Run.origin) + Run.supplies.count(WRIT) + Run.supplies.count(LICENSE) < Origins.party_cap(Run.origin)




static func license_open() -> bool:
	return Run.max_party() < Run.full_party()





static func roll_boss_offers(no_writ: bool = false) -> Array:

	var pool: Array = of_rarity(BOSS).filter(func(id): return id != WRIT and id not in Run.supplies and id not in Run.spent_supplies)

	pool.append_array(old_pool())
	pool.shuffle()
	var offers:= []
	if writ_open() and not no_writ:
		offers.append(WRIT)
	offers.append_array(pool.slice(0, BOSS_CHOICES - offers.size()))
	return offers





static var fallen_now:= 0



static var battle_turn:= 0
static var turn_cards:= 0

static var spent_now: Array = []

const COUNTING:= ["war_drum", "courier_horse"]



static func count_of(id: String) -> Array:
	if battle_turn <= 0:
		return []
	match id:
		"war_drum":
			var every: int = int(SUPPLIES[id]["drum_turns"])
			return [((battle_turn - 1) % every) + 1, every]
		"courier_horse":
			return [mini(turn_cards, 3), 3]
	return []



static func count_hot(id: String) -> bool:
	var count:= count_of(id)
	return not count.is_empty() and count[0] >= count[1]



static func counts_in_battle() -> bool:
	for id in COUNTING:
		if id in Run.supplies:
			return true
	return false



static func death_roll_percent(extra: int = -1) -> int:
	if stat("damage_percent") <= 0:
		return 0
	return mini(stat("damage_percent") + stat("fallen_damage_percent") * fallen_total(extra), DAMAGE_CAP)



static func fallen_total(extra: int = -1) -> int:
	return Run.fallen_log.size() + (fallen_now if extra < 0 else extra)



static func percent_words(percent: int) -> String:
	if percent % 10 == 0:
		return L.t("item.tenths", { "n": percent / 10, "p": percent })
	if percent % 5 == 0:
		return L.t("supply.pct.tenths_half", { "n": percent / 10, "m": percent % 10, "p": percent }) if percent >= 10 else L.t("supply.pct.half", { "m": percent % 10, "p": percent })
	return L.t("item.percent", { "p": percent })



static func now_line(id: String) -> String:
	match id:
		"death_roll":
			var percent:= death_roll_percent()
			return L.t("supply.now.death_roll", { "part": percent_words(percent), "n": fallen_total(), "cap": L.t("supply.now.cap") if percent >= DAMAGE_CAP else "" })
		"last_stand_banner":
			var empty: int = maxi(Run.max_party() - Battle.party.size(), 0)
			if empty <= 0:
				return L.t("supply.now.banner_full")
			return L.t("supply.now.banner", { "part": percent_words(SUPPLIES[id]["empty_slot_damage_percent"] * empty), "n": empty })
		"war_drum":
			var every: int = int(SUPPLIES[id]["drum_turns"])
			var drum:= count_of(id)
			if drum.is_empty():
				return L.t("supply.now.drum_idle", { "a": every, "b": every * 2, "c": every * 3 })
			if drum[0] >= drum[1]:
				return L.t("supply.now.drum_hot", { "now": drum[0], "of": drum[1] })
			return L.t("supply.now.drum", { "now": drum[0], "of": drum[1], "wait": drum[1] - drum[0], "turn": battle_turn + drum[1] - drum[0] })
		"courier_horse":
			var horse:= count_of(id)
			if horse.is_empty():
				return L.t("supply.now.horse_idle")
			if horse[0] >= horse[1]:
				return L.t("supply.now.horse_hot")
			return L.t("supply.now.horse", { "now": horse[0], "left": 3 - horse[0] })
		"crown_taker":
			var counted: PackedStringArray = []
			for merc in Battle.party:
				if merc.history.get("crown_hp", 0) > 0:
					counted.append(L.t("supply.now.crown_one", { "name": MercTypes.shown_name(merc.display_name), "now": merc.history["crown_hp"], "of": CROWN_TAKER_LIMIT }))
			return L.t("supply.now.line", { "text": L.t("item.sep.list").join(counted) if not counted.is_empty() else L.t("supply.now.crown_none", { "n": CROWN_TAKER_LIMIT }) })

		"head_bag":
			return L.t("supply.now.head_bag", { "n": Run.head_bag_heads, "block": head_bag_block() })

		"locked_chest":
			return L.t("supply.now.war_chest", { "now": mini(Run.war_chest_wins, chest_wins_needed()), "of": chest_wins_needed() })

		"stolen_crown":
			var wearer:= crown_wearer()
			if wearer != null:
				return L.t("supply.now.crown_worn", { "name": MercTypes.shown_name(wearer.display_name), "crown": Crowns.crown_name(wearer.crown) })
			return L.t("supply.now.crown_waiting") if not Run.crown_offers.is_empty() else L.t("supply.now.crown_lost")
	return ""



static func now_badge(id: String) -> String:
	match id:
		"death_roll":
			return L.t("supply.badge.cap") if death_roll_percent() >= DAMAGE_CAP else L.t("supply.badge.plus", { "part": percent_words(death_roll_percent()) })
		"last_stand_banner":
			var empty: int = maxi(Run.max_party() - Battle.party.size(), 0)
			return L.t("supply.badge.plus", { "part": percent_words(SUPPLIES[id]["empty_slot_damage_percent"] * empty) }) if empty > 0 else ""
		"war_drum", "courier_horse":

			var count:= count_of(id)
			return L.t("supply.badge.count", { "now": count[0], "of": count[1] }) if not count.is_empty() else ""
		"locked_chest":
			return L.t("supply.badge.count", { "now": mini(Run.war_chest_wins, chest_wins_needed()), "of": chest_wins_needed() })

		"head_bag":
			return L.t("supply.badge.heads", { "n": Run.head_bag_heads })
	return ""



static func head_bag_block() -> int:
	return stat("head_block") * Run.head_bag_heads



static func counts_as_head(enemy, boss_fight: bool) -> bool:
	return enemy.is_elite() or (boss_fight and enemy.is_leader)



static func chest_wins_needed() -> int:
	return int(SUPPLIES["locked_chest"]["war_chest_wins_quick" if Run.quick else "war_chest_wins"])



static func crown_wearer() -> Merc:
	for merc in Battle.party:
		if merc.crown != "" and not merc.is_dead():
			return merc
	return null



static func give_up(id: String) -> void:
	if id in Run.supplies:
		Run.supplies.erase(id)
	if id not in Run.spent_supplies:
		Run.spent_supplies.append(id)



static func party_count() -> int:
	return Battle.party.filter(func(merc): return not merc.is_dead()).size()



static func needed_count(id: String) -> int:
	var need:= 0
	for key in SUPPLIES.get(id, {}):
		if String(key).begins_with("four_"):
			need = maxi(need, 4)
		elif String(key).begins_with("five_"):
			need = maxi(need, 5)
	return need



static func party_stat(key: String, count: int = -1) -> int:
	var need:= 5 if key.begins_with("five_") else 4
	return stat(key) if (count if count >= 0 else party_count()) >= need else 0



static func chip(id: String, size: int = 22) -> Control:
	var info: Dictionary = SUPPLIES[id]
	var text:= text_with_flavor(id)

	if id in Run.supplies and now_line(id) != "":
		text = text_of(id) + "\n" + now_line(id) + ("\n" + L.t("item.quoted", { "text": flavor(id) }) if flavor(id) != "" else "")
	var made:= Icons.chip(id, L.t("supply.chip_title", { "grade": grade_label(id), "name": L.t(info["name"]) }), text, size,
		RARITY_SHAPES[CURSE] if is_curse(id) else (RARITY_SHAPES[ORIGIN] if is_origin(id) else Grades.SHAPES[Grades.of_supply(id)]), grade_color(id))
	# 傭兵の★（段階）で数字が変わる備品は、詳細に★ごとの表を出す
	if info.has("front_thorns"):
		made.set_meta("detail", { "kind": "info", "title": L.t(info["name"]), "text": L.t("supply.%s.text_short" % id) if L.has("supply.%s.text_short" % id) else text, "icon": id,
			"tier_table": { "rows": [[L.t("status.thorns.name"), THORNS_BY_TIER.map(func(n): return str(n))]] }, "tier_note": L.t("supply.tier_table_note") })
	# 備品は、カーソルでも効果の文を全部出す（用語の説明は出さない）
	for node in [made] + made.find_children("*", "Control", true, false):
		if node is Control and (node as Control).tooltip_text != "":
			(node as Control).tooltip_text = UI.FULL_TIP + (node as Control).tooltip_text
	return made







const SLOT:= 64
const SLOT_GAP:= 6

const SHOW_ALL:= true


static func row(size: int = 22, slot_px: int = SLOT) -> HFlowContainer:
	var flow:= HFlowContainer.new()
	flow.name = "SupplyRow"
	flow.set_meta("slot_px", slot_px)
	flow.add_theme_constant_override("h_separation", SLOT_GAP)
	flow.add_theme_constant_override("v_separation", SLOT_GAP)
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fill_row(flow, size)
	flow.resized.connect(func(): _fit_one_line.call_deferred(flow))
	return flow



static func _fit_one_line(flow: HFlowContainer) -> void:
	var px: int = int(flow.get_meta("slot_px", SLOT)) if is_instance_valid(flow) else SLOT
	if not is_instance_valid(flow) or flow.size.x < px:
		return
	var items: Array = flow.get_children().filter(func(child): return child.name != "SupplyMore" and not child.is_queued_for_deletion())
	var more: Control = flow.get_node_or_null("SupplyMore")

	if SHOW_ALL:
		for item in items:
			(item as Control).visible = true
		if more != null:
			more.visible = false
		return
	var room:= flow.size.x
	var used:= 0.0
	var shown:= 0
	var widths: Array = items.map(func(child): return (child as Control).get_combined_minimum_size().x + SLOT_GAP)
	var total:= 0.0
	for w in widths:
		total += w
	var fits_all:= total - SLOT_GAP <= room + 0.5
	var kept: Array = []
	for i in items.size():
		var keep: bool = fits_all or used + widths[i] + px <= room + 0.5
		if keep:
			used += widths[i]
			kept.append(i)
			shown += 1
		if (items[i] as Control).visible != keep:
			(items[i] as Control).visible = keep
	var hidden:= items.size() - shown
	if hidden <= 0:
		if more != null:
			more.visible = false
		return
	if more == null:
		var button:= Button.new()
		button.name = "SupplyMore"
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(px, px)
		if px < UI.PRESS_MIN:
			button.set_meta(UI.SMALL_OK, "戦闘の備品の列（小さめの枠。押すと全部の一覧）")
		button.add_theme_font_size_override("font_size", UI.fs(18) if px >= SLOT else UI.FONT_MIN)
		button.tooltip_text = L.t("supply.row.more_tip")
		button.pressed.connect(func(): open_all(flow))
		flow.add_child(button)
		more = button
	more.visible = true
	(more as Button).text = L.t("supply.row.more", { "n": hidden })

	while not kept.is_empty() and used + (more as Control).get_combined_minimum_size().x > room + 0.5:
		var last: int = kept.pop_back()
		(items[last] as Control).visible = false
		used -= widths[last]
		hidden += 1
		(more as Button).text = L.t("supply.row.more", { "n": hidden })
	flow.move_child(more, flow.get_child_count() - 1)



static func open_all(flow: Control) -> void:
	var host: Node = flow.get_tree().current_scene if flow.is_inside_tree() else null
	if host == null or not (host is Control):
		return
	var old:= host.get_node_or_null("SupplyAll")
	if old != null:
		old.queue_free()
		return
	var veil:= ColorRect.new()
	veil.name = "SupplyAll"
	veil.color = Color(0, 0, 0, 0.55)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.z_index = 60
	veil.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			veil.queue_free())
	host.add_child(veil)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.095, 0.074, 0.058, 0.97)
	style.border_color = Color(0.85, 0.72, 0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	var view: Vector2 = veil.get_viewport_rect().size
	panel.custom_minimum_size.x = minf(view.x * 0.8, 980.0)
	veil.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head:= UI.make_label(L.t("supply.row.all_title", { "n": Run.supplies.size() }), 22)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(head)
	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = minf(view.y * 0.7, 520.0)
	box.add_child(scroll)


	var list:= VBoxContainer.new()
	list.name = "SupplyList"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	var all:= HFlowContainer.new()
	fill_row(all)
	for icon in all.get_children():
		all.remove_child(icon)
		var line:= HBoxContainer.new()
		line.add_theme_constant_override("separation", 12)
		list.add_child(line)
		(icon as Control).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		line.add_child(icon)
		var words:= String((icon as Control).tooltip_text)
		if words != "":
			var text:= UI.make_label(words, 16)
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			text.custom_minimum_size.x = 200
			line.add_child(text)
	all.free()
	var close:= Button.new()
	close.text = L.t("supply.row.all_close")
	close.custom_minimum_size = Vector2(200, UI.PRESS_MIN)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(veil.queue_free)
	box.add_child(close)
	panel.reset_size()
	panel.position = ((view - panel.get_combined_minimum_size()) / 2.0).floor()



static func fill_row(flow: HFlowContainer, size: int = 22) -> void:
	for child in flow.get_children():
		flow.remove_child(child)
		child.queue_free()

	var px: int = int(flow.get_meta("slot_px", SLOT))

	if flow.has_meta("one_line_width"):
		var count:= Run.supplies.filter(func(one): return SUPPLIES.has(one)).size() + (1 if Omens.shown() else 0)
		if count > 0:

			var room_each: float = (float(flow.get_meta("one_line_width")) + SLOT_GAP) / count - SLOT_GAP
			px = clampi(int(room_each / UI.px(100) * 100.0), 20, px)
	size = px
	for id in Run.supplies:
		if not SUPPLIES.has(id):
			continue
		var icon:= chip(id, size)
		icon.custom_minimum_size = Vector2(px, px)
		icon.name = id

		if needed_count(id) > 0 and party_count() < needed_count(id):
			icon.modulate = Color(1, 1, 1, 0.4)
			icon.tooltip_text += "\n" + L.t("supply.row.short", { "n": needed_count(id) })

		if id == "stolen_crown" and Run.crown_offers.is_empty() and crown_wearer() == null:
			icon.modulate = Color(1, 1, 1, 0.35)
		if SUPPLIES[id].has("saw") and Run.saw_used:
			icon.modulate = Color(1, 1, 1, 0.35)
			icon.tooltip_text += "\n" + L.t("supply.row.used")

		if id in spent_now:
			icon.modulate = Color(1, 1, 1, 0.5)
			icon.tooltip_text += "\n" + L.t("supply.row.spent")

		var badge_text:= now_badge(id)
		if badge_text != "":
			var badge:= Label.new()
			badge.name = "NowBadge"
			badge.text = badge_text

			badge.add_theme_font_size_override("font_size", 22 if (id in COUNTING or id == "locked_chest") and px >= SLOT else UI.FONT_MIN)
			badge.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35))
			badge.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03))

			if count_hot(id):
				badge.name = "NowBadgeHot"
				badge.add_theme_color_override("font_color", Color(0.55, 1.0, 0.5))
				badge.add_theme_color_override("font_outline_color", Color(0.05, 0.25, 0.05))
				badge.add_theme_constant_override("outline_size", 6)
				icon.modulate = Color(1.25, 1.25, 1.1)
			badge.add_theme_constant_override("outline_size", 4)
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE

			icon.add_child(badge)
			badge.reset_size()
			badge.position = Vector2(maxf(px - badge.get_combined_minimum_size().x - 2.0, 0.0), px - badge.get_combined_minimum_size().y + 2.0)
			flow.add_child(icon)
			continue
		flow.add_child(icon)

	if Omens.shown():
		flow.add_child(Omens.badge(26 if px >= SLOT else 18))


	if flow.has_meta("min_slots"):
		var slots:= mini(int(flow.get_meta("min_slots")), Run.supplies.size())
		flow.custom_minimum_size.x = maxf(slots * (px + SLOT_GAP) - SLOT_GAP, 0.0)

	if flow.name == "SupplyRow":
		_fit_one_line.call_deferred(flow)



static func flash(flow: HFlowContainer, id: String) -> void:
	if flow == null or id == "" or not Effects.enabled:
		return
	for icon in flow.get_children():
		if icon.name == id or String(icon.name).begins_with(id):
			icon.pivot_offset = icon.size / 2
			var tween:= icon.create_tween()
			tween.tween_property(icon, "scale", Vector2(1.6, 1.6), 0.12)
			tween.tween_property(icon, "scale", Vector2.ONE, 0.25)
			return
