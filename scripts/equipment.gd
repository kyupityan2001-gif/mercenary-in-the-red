class_name Equipment
extends RefCounted
const Battle:= preload("res://scripts/battle.gd")












const WEAPON:= "weapon"
const ARMOR:= "armor"

const COMMON:= 1
const FINE:= 2

const RELIC:= 3

const MASTERWORK:= 4



const QUALITY_NAMES:= { COMMON: "item.quality.COMMON", FINE: "item.quality.FINE", RELIC: "item.quality.RELIC", MASTERWORK: "item.quality.MASTERWORK" }

const PLAIN_IDS:= ["iron_sword", "iron_shield", "iron_spear", "hunting_bow", "hand_axe", "war_hammer", "dagger", "leather_armor", "ar_padded_coat", "ar_rusty_mail"]
const SLOT_NAMES:= { WEAPON: "item.slot.weapon", ARMOR: "item.slot.armor" }

const SLOTS:= [WEAPON, ARMOR]

const SHOP_SIZE:= 5

const FINE_CHANCE:= 40

const ITEMS:= {

	"iron_sword": { "name": "item.iron_sword.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": COMMON, "price": 25, "damage": 3, "gear_cond": "full_hp", "cond_damage": 2 },
	"iron_shield": { "name": "item.iron_shield.name", "slot": WEAPON, "kind": "shield", "line": "盾", "quality": COMMON, "price": 25, "block": 3, "combo_block": 2 },
	"steel_sword": { "name": "item.steel_sword.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "gear_cond": "wounded", "cond_damage": 3 },
	"tower_shield": { "name": "item.tower_shield.name", "slot": WEAPON, "kind": "shield", "line": "盾", "quality": COMMON, "grade": "good", "price": 40, "block": 4, "block_card_armor": 2, "per_turn": 2 },
	"iron_spear": { "name": "item.iron_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": COMMON, "price": 25, "damage": 3, "gear_cond": "moved", "cond_damage": 2 },
	"steel_spear": { "name": "item.steel_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "gear_cond": "armored", "cond_damage": 2 },
	"guard_spear": { "name": "item.guard_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": FINE, "price": 60,
		"damage": 5, "guard_on_hit": 2 },
	"hunting_bow": { "name": "item.hunting_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": COMMON, "price": 25, "damage": 3, "gear_cond": "rearmost", "cond_damage": 2 },
	"longbow": { "name": "item.longbow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "first_strike": 3, "perk_text": "item.longbow.perk_text" },
	"poison_quiver": { "name": "item.poison_quiver.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": FINE, "price": 60,
		"damage": 5, "arrow_poison": 1, "perk_text": "item.poison_quiver.perk_text" },

	"hand_axe": { "name": "item.hand_axe.name", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": COMMON, "price": 25, "damage": 3, "gear_cond": "own_moved", "cond_damage": 2 },
	"double_axe": { "name": "item.double_axe.name", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "single_hit_percent": 25, "perk_text": "item.double_axe.perk_text" },
	"war_hammer": { "name": "item.war_hammer.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": COMMON, "price": 25, "damage": 3, "gear_cond": "flinched", "cond_damage": 3 },
	"iron_maul": { "name": "item.iron_maul.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "armor_break": 1, "perk_text": "item.iron_maul.perk_text" },
	"dagger": { "name": "item.dagger.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": COMMON, "price": 25, "damage": 3, "gear_cond": "behind", "cond_damage": 2 },
	"stiletto": { "name": "item.stiletto.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "gear_cond": "poison", "cond_damage": 3 },
	"gate_breaker": { "name": "item.gate_breaker.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": RELIC, "price": 150, "damage": 6, "late": true,
		"skill": { "name": "item.gate_breaker.skill.name", "target": "front", "damage": 14, "ignore_sturdy": true } },
	"twin_fangs": { "name": "item.twin_fangs.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": RELIC, "price": 150, "damage": 6, "late": true,
		"skill": { "name": "item.twin_fangs.skill.name", "target": "any", "damage": 4, "hits": 3 } },

	"leather_armor": { "name": "item.leather_armor.name", "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 16 },
	"mail": { "name": "item.mail.name", "slot": ARMOR, "weight": "medium", "quality": COMMON, "price": 40, "armor": 28, "fatigue": 1 },
	"plate": { "name": "item.plate.name", "slot": ARMOR, "weight": "heavy", "quality": FINE, "price": 70, "armor": 40, "fatigue": 2 },
	"light_mail": { "name": "item.light_mail.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 20 },
	"helm_and_leather": { "name": "item.helm_and_leather.name", "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 60, "armor": 20,
		"immune": ["vulnerable"] },
	"spiked_cuirass": { "name": "item.spiked_cuirass.name", "retired": 418, "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 60, "armor": 24, "fatigue": 1,
		"start_statuses": { "thorns": 1 } },
	"fur_cloak": { "name": "item.fur_cloak.name", "slot": ARMOR, "weight": "light", "quality": FINE, "price": 60, "armor": 16,
		"immune": ["poison"] },

	# 毒除けの防具：受ける毒を半分に（poison_resist は割合）
	"ar_herb_leather": { "name": "item.ar_herb_leather.name", "slot": ARMOR, "weight": "light", "quality": COMMON, "grade": "good", "price": 40, "armor": 14,
		"poison_resist": 50, "flavor": "item.ar_herb_leather.flavor" },
	"ar_plague_mail": { "name": "item.ar_plague_mail.name", "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 60, "armor": 24, "fatigue": 1,
		"poison_resist": 50, "flavor": "item.ar_plague_mail.flavor" },

	# 番の終わりに、着ている傭兵の毒を減らす（turn_poison_cut）
	"ar_antidote_vest": { "name": "item.ar_antidote_vest.name", "slot": ARMOR, "weight": "light", "quality": COMMON, "grade": "good", "price": 40, "armor": 12,
		"turn_poison_cut": 2, "flavor": "item.ar_antidote_vest.flavor" },
	"ar_physician_robe": { "name": "item.ar_physician_robe.name", "slot": ARMOR, "weight": "light", "quality": FINE, "price": 60, "armor": 16,
		"turn_poison_cut": 3, "flavor": "item.ar_physician_robe.flavor" },

	"studded_leather": { "name": "item.studded_leather.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 8, "sturdy": 1 },
	"scale_armor": { "name": "item.scale_armor.name", "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 16, "sturdy": 2 },
	"giant_cuirass": { "name": "item.giant_cuirass.name", "slot": ARMOR, "weight": "heavy", "quality": RELIC, "price": 150, "armor": 20, "sturdy": 3, "late": true,
		"skill": { "name": "item.giant_cuirass.skill.name", "self_statuses": { "brace": 1 } } },
	"unbroken_plate": { "name": "item.unbroken_plate.name", "slot": ARMOR, "weight": "heavy", "quality": MASTERWORK, "price": 90, "armor": 24, "sturdy": 4,
		"skill": { "name": "item.unbroken_plate.skill.name", "armor_lock_turn": true },
		"flavor": "item.unbroken_plate.flavor" },






	"war_axe": { "name": "item.war_axe.name", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": RELIC, "price": 150, "damage": 6,
		"skill": { "name": "item.war_axe.skill.name", "target": "front", "damage": 12, "enemy_statuses": { "vulnerable": 2 } } },
	"wall_shield": { "name": "item.wall_shield.name", "slot": WEAPON, "kind": "shield", "line": "盾", "quality": RELIC, "price": 150, "block": 6,
		"skill": { "name": "item.wall_shield.skill.name", "block_all": 6 } },
	"spiked_shield": { "name": "item.spiked_shield.name", "retired": 418, "slot": WEAPON, "kind": "shield", "line": "盾", "quality": RELIC, "price": 150, "block": 6,
		"skill": { "name": "item.spiked_shield.skill.name", "block_self": 10, "self_statuses": { "thorns": 2 } } },
	"javelins": { "name": "item.javelins.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": RELIC, "price": 150, "damage": 6,
		"skill": { "name": "item.javelins.skill.name", "target": "any", "damage": 8 } },
	"hook_spear": { "name": "item.hook_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": RELIC, "price": 150, "damage": 6,
		"skill": { "name": "item.hook_spear.skill.name", "pull": true } },
	"war_banner": { "name": "item.war_banner.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": RELIC, "price": 150, "damage": 6,
		"skill": { "name": "item.war_banner.skill.name", "allies_statuses": { "strength": 1 }, "auto": true } },
	"great_bow": { "name": "item.great_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": RELIC, "price": 150, "damage": 6,
		"skill": { "name": "item.great_bow.skill.name", "target": "any", "damage": 10 } },
	"fire_arrows": { "name": "item.fire_arrows.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": RELIC, "price": 150, "damage": 6,
		"skill": { "name": "item.fire_arrows.skill.name", "target": "all", "damage": 5 } },
	"poison_jar": { "name": "item.poison_jar.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": RELIC, "price": 150, "damage": 6,
		"skill": { "name": "item.poison_jar.skill.name", "target": "any", "enemy_statuses": { "poison": 5 } } },




	"dragon_scale": { "name": "item.dragon_scale.name", "slot": ARMOR, "weight": "heavy", "quality": MASTERWORK, "price": 90, "armor": 32, "immune": ["poison"],
		"skill": { "name": "item.dragon_scale.skill.name", "target": "all", "damage": 8, "enemy_statuses": { "poison": 2 }, "scaled": true },
		"flavor": "item.dragon_scale.flavor" },
	"headsman_axe": { "name": "item.headsman_axe.name", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": MASTERWORK, "price": 90, "damage": 7, "kill_energy": 1,
		"skill": { "name": "item.headsman_axe.skill.name", "target": "any", "damage": 16, "scaled": true, "execute_percent": 30, "execute_no_boss": true },
		"flavor": "item.headsman_axe.flavor" },
	"kings_bow": { "name": "item.kings_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": MASTERWORK, "price": 90, "damage": 7,
		"start_statuses": { "aim": 4 }, "skill": { "name": "item.kings_bow.skill.name", "target": "any", "damage": 14, "scaled": true, "aim_double": true },
		"flavor": "item.kings_bow.flavor" },
	"giant_spear": { "name": "item.giant_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": MASTERWORK, "price": 90, "damage": 7, "reach_bonus": 1,
		"skill": { "name": "item.giant_spear.skill.name", "target": "any", "damage": 12, "scaled": true, "max_hp_percent_damage": 10 },
		"flavor": "item.giant_spear.flavor" },
	"thief_cloak": { "name": "item.thief_cloak.name", "slot": ARMOR, "weight": "light", "quality": MASTERWORK, "price": 90, "armor": 12, "first_turn_statuses": { "dodge": 2 }, "other_turn_statuses": { "dodge": 1 },
		"skill": { "name": "item.thief_cloak.skill.name", "self_statuses": { "hide": 1, "dodge": 2 } },
		"flavor": "item.thief_cloak.flavor" },

	"veteran_shield": { "name": "item.veteran_shield.name", "slot": WEAPON, "kind": "shield", "line": "盾", "quality": MASTERWORK, "price": 90, "block": 7,
		"skill": { "name": "item.veteran_shield.skill.name", "block_all": 8, "decoy": true },
		"flavor": "item.veteran_shield.flavor" },








	"nameless_blade": { "name": "item.nameless_blade.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": MASTERWORK, "price": 90, "damage": 7,
		"kill_energy_cap": 2, "perk_text": "item.nameless_blade.perk_text",
		"skill": { "name": "item.nameless_blade.skill.name", "target": "any", "damage": 6, "hits": 3, "scaled": true },
		"flavor": "item.nameless_blade.flavor" },
	"ambush_dagger": { "name": "item.ambush_dagger.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": MASTERWORK, "price": 90, "damage": 7, "opens_with": "ならず者",
		"always_behind": 1, "perk_text": "item.ambush_dagger.perk_text",
		"skill": { "name": "item.ambush_dagger.skill.name", "target": "any", "damage": 18, "pierce": true, "scaled": true },
		"flavor": "item.ambush_dagger.flavor" },
	"castle_mallet": { "name": "item.castle_mallet.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": MASTERWORK, "price": 90, "damage": 7, "opens_with": "工兵",
		"work_double": 1, "perk_text": "item.castle_mallet.perk_text",
		"skill": { "name": "item.castle_mallet.skill.name", "rebuild_fence": 15, "scaled": true },
		"flavor": "item.castle_mallet.flavor" },
	"unfallen_banner": { "name": "item.unfallen_banner.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": MASTERWORK, "price": 90, "damage": 7,
		"unfallen": 1, "perk_text": "item.unfallen_banner.perk_text",
		"skill": { "name": "item.unfallen_banner.skill.name", "cleanse": ["weak", "vulnerable"] },
		"flavor": "item.unfallen_banner.flavor" },
	"charge_lance": { "name": "item.charge_lance.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": MASTERWORK, "price": 90, "damage": 7,
		"charge_double": 1, "perk_text": "item.charge_lance.perk_text",
		"skill": { "name": "item.charge_lance.skill.name", "target": "any", "damage": 20, "rush_front": true, "scaled": true },
		"flavor": "item.charge_lance.flavor" },
	"siege_crossbow": { "name": "item.siege_crossbow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": MASTERWORK, "price": 90, "damage": 7,
		"armor_break": 1, "perk_text": "item.siege_crossbow.perk_text",
		"skill": { "name": "item.siege_crossbow.skill.name", "target": "any", "damage": 25, "pierce": true, "scaled": true },
		"flavor": "item.siege_crossbow.flavor" },
	"viper_fang": { "name": "item.viper_fang.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": MASTERWORK, "price": 90, "damage": 7, "opens_with": "ならず者",
		"lasting_poison": 1, "perk_text": "item.viper_fang.perk_text",
		"skill": { "name": "item.viper_fang.skill.name", "poison_double": true },
		"flavor": "item.viper_fang.flavor" },
	"mirror_mail": { "name": "item.mirror_mail.name", "slot": ARMOR, "weight": "medium", "quality": MASTERWORK, "price": 90, "armor": 28,
		"mirror_status": 1, "perk_text": "item.mirror_mail.perk_text",
		"skill": { "name": "item.mirror_mail.skill.name", "decoy": true },
		"flavor": "item.mirror_mail.flavor" },





	"spiral_shield": { "name": "item.spiral_shield.name", "slot": WEAPON, "kind": "shield", "line": "盾", "quality": MASTERWORK, "price": 90, "block": 7, "keep_block": 1, "old": true, "anyone": true,
		"flavor": "item.spiral_shield.flavor" },
	"rustless_sword": { "name": "item.rustless_sword.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": MASTERWORK, "price": 90, "damage": 7, "ignore_sturdy": 1, "pierce_all": 1, "old": true, "anyone": true,
		"flavor": "item.rustless_sword.flavor" },







	"throwing_knives": { "name": "item.throwing_knives.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": FINE, "price": 60, "damage": 5, "any_reach": 1, "perk_text": "item.throwing_knives.perk_text", "opens_with": "ならず者", "flavor": "item.throwing_knives.flavor" },
	"sword_cane": { "name": "item.sword_cane.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": RELIC, "price": 150, "damage": 6, "opens_with": "ならず者",
		"line_text": "item.sword_cane.line_text", "flavor": "item.sword_cane.flavor",
		"skill": { "name": "item.sword_cane.skill.name", "target": "any", "damage": 10, "behind_double": true } },

	"wp_rust_dagger": { "name": "item.wp_rust_dagger.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": FINE, "price": 60, "damage": 5, "bleed_on_hit": 2, "perk_text": "item.wp_rust_dagger.perk_text", "event": true, "flavor": "item.wp_rust_dagger.flavor" },
	"bloody_dagger": { "name": "item.bloody_dagger.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": RELIC, "price": 150, "damage": 6, "opens_with": "ならず者",
		"behind_percent": 50, "hurt_percent": 25, "line_text": "item.bloody_dagger.line_text",
		"drawback": "item.bloody_dagger.drawback", "flavor": "item.bloody_dagger.flavor" },
	"sapper_hammer": { "name": "item.sapper_hammer.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "opens_with": "工兵", "flavor": "item.sapper_hammer.flavor" },
	"siege_pick": { "name": "item.siege_pick.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": RELIC, "price": 150, "damage": 6, "opens_with": "工兵",
		"armor_break": 1, "line_text": "item.siege_pick.line_text", "flavor": "item.siege_pick.flavor",
		"skill": { "name": "item.siege_pick.skill.name", "fence": 15 } },
	"iron_bear_trap": { "name": "item.iron_bear_trap.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": RELIC, "price": 150, "damage": 6, "opens_with": "工兵",
		"trap_times": 2, "max_hp_cut": 20, "line_text": "item.iron_bear_trap.line_text",
		"drawback": "item.iron_bear_trap.drawback", "flavor": "item.iron_bear_trap.flavor" },
	"survey_staff": { "name": "item.survey_staff.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "opens_with": "工兵", "flavor": "item.survey_staff.flavor" },



	"team_sword": { "name": "item.team_sword.name", "retired": 418, "slot": WEAPON, "kind": "sword", "line": "盾", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "combo", "cond_damage": 3, "added": 181,
		"flavor": "item.team_sword.flavor" },
	"chase_spear": { "name": "item.chase_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": FINE, "price": 60, "damage": 5, "move_draw": 1, "perk_text": "item.chase_spear.perk_text", "added": 181,
		"flavor": "item.chase_spear.flavor" },
	"banner_spear": { "name": "item.banner_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "five", "cond_damage": 3, "added": 181,
		"flavor": "item.banner_spear.flavor" },
	"hunter_shortbow": { "name": "item.hunter_shortbow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": COMMON, "price": 25, "damage": 3, "added": 181,
		"flavor": "item.hunter_shortbow.flavor", "gear_cond": "hidden", "cond_damage": 2 },
	"ambush_bow": { "name": "item.ambush_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "hidden", "cond_damage": 4, "added": 181,
		"flavor": "item.ambush_bow.flavor" },
	"chipped_axe": { "name": "item.chipped_axe.name", "retired": 418, "slot": WEAPON, "kind": "axe", "line": "盾", "quality": COMMON, "price": 25, "damage": 3, "added": 181,
		"flavor": "item.chipped_axe.flavor" },
	"stone_maul": { "name": "item.stone_maul.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "flinched", "cond_damage": 5, "added": 181,
		"flavor": "item.stone_maul.flavor" },
	"venom_dagger": { "name": "item.venom_dagger.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "poison", "cond_damage": 3, "added": 181,
		"flavor": "item.venom_dagger.flavor" },
	"comrade_shield": { "name": "item.comrade_shield.name", "slot": WEAPON, "kind": "shield", "line": "盾", "quality": FINE, "price": 60, "block": 5, "four_neighbor_block": 2, "added": 181,
		"perk_text": "item.comrade_shield.perk_text",
		"flavor": "item.comrade_shield.flavor" },
	"backstab_dagger": { "name": "item.backstab_dagger.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": FINE, "price": 60, "damage": 5, "behind_draw": 1, "perk_text": "item.backstab_dagger.perk_text", "opens_with": "ならず者", "added": 185,
		"flavor": "item.backstab_dagger.flavor" },
	"boar_spear": { "name": "item.boar_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": COMMON, "price": 25, "damage": 3, "added": 185,
		"flavor": "item.boar_spear.flavor", "gear_cond": "beast", "cond_damage": 3 },
	"knight_awl": { "name": "item.knight_awl.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": FINE, "price": 60, "damage": 5, "armor_break": 1, "perk_text": "item.knight_awl.perk_text", "added": 185,
		"flavor": "item.knight_awl.flavor" },
	"rope_maul": { "name": "item.rope_maul.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "winding", "cond_damage": 4, "added": 185,
		"flavor": "item.rope_maul.flavor" },
	"repeater": { "name": "item.repeater.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": FINE, "price": 60, "damage": 5, "multi_hit_bonus": 1, "added": 185,
		"perk_text": "item.repeater.perk_text",
		"flavor": "item.repeater.flavor" },
	"first_spear": { "name": "item.first_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "first_turn", "cond_damage": 5, "added": 185,
		"flavor": "item.first_spear.flavor" },
	"night_sword": { "name": "item.night_sword.name", "retired": 418, "slot": WEAPON, "kind": "sword", "line": "盾", "quality": COMMON, "price": 25, "damage": 3, "added": 185,
		"flavor": "item.night_sword.flavor" },
	"guard_knife": { "name": "item.guard_knife.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": COMMON, "price": 25, "damage": 3, "added": 185,
		"flavor": "item.guard_knife.flavor", "guard_on_hit": 2, "every_hit": true },







	"cursed_sword": { "name": "item.cursed_sword.name", "retired": 418, "slot": WEAPON, "kind": "sword", "line": "盾", "quality": FINE, "price": 60, "damage": 5, "bonus_damage": 3, "turn_end_hp_loss": 2, "no_enemy": true, "added": 182,
		"drawback": "item.cursed_sword.drawback",
		"flavor": "item.cursed_sword.flavor" },
	"heavy_maul": { "name": "item.heavy_maul.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": FINE, "price": 60, "damage": 5, "bonus_damage": 3, "swap_cost": 1, "no_enemy": true, "added": 182,
		"drawback": "item.heavy_maul.drawback",
		"flavor": "item.heavy_maul.flavor" },
	"berserker_axe": { "name": "item.berserker_axe.name", "retired": 418, "slot": WEAPON, "kind": "axe", "line": "盾", "quality": FINE, "price": 60, "damage": 5, "bonus_damage": 3, "no_block_cards": 1, "no_enemy": true, "added": 182,
		"drawback": "item.berserker_axe.drawback",
		"flavor": "item.berserker_axe.flavor" },
	"cracked_blade": { "name": "item.cracked_blade.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": FINE, "price": 60, "damage": 5, "first_strike": 6, "perk_text": "item.cracked_blade.perk_text", "no_enemy": true, "added": 182,
		"flavor": "item.cracked_blade.flavor" },
	"layered_plate": { "name": "item.layered_plate.name", "slot": ARMOR, "weight": "heavy", "quality": FINE, "price": 70, "armor": 60, "fatigue": 3, "swap_cost": 1, "no_enemy": true, "added": 182,
		"drawback": "item.layered_plate.drawback",
		"flavor": "item.layered_plate.flavor" },
	"gaudy_armor": { "name": "item.gaudy_armor.name", "retired": 418, "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 36, "always_taunt": 1, "no_enemy": true, "added": 182,
		"drawback": "item.gaudy_armor.drawback",
		"flavor": "item.gaudy_armor.flavor" },
	"vampire_blade": { "name": "item.vampire_blade.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": FINE, "price": 60, "damage": 5, "lifesteal_percent": 10, "no_enemy": true, "added": 185,
		"perk_text": "item.vampire_blade.perk_text",
		"flavor": "item.vampire_blade.flavor" },
	"wrath_axe": { "name": "item.wrath_axe.name", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": FINE, "price": 60, "damage": 5, "hit_strength": 1, "hit_strength_cap": 5, "no_enemy": true, "added": 185,
		"perk_text": "item.wrath_axe.perk_text",
		"flavor": "item.wrath_axe.flavor" },
	"light_bow": { "name": "item.light_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": FINE, "price": 60, "damage": 5, "arrow_damage": 1, "perk_text": "item.light_bow.perk_text", "no_enemy": true, "added": 185,
		"flavor": "item.light_bow.flavor" },
	"chain_shield": { "name": "item.chain_shield.name", "retired": 418, "slot": WEAPON, "kind": "shield", "line": "盾", "quality": COMMON, "grade": "good", "price": 40, "block": 4, "no_enemy": true, "added": 185,
		"flavor": "item.chain_shield.flavor" },
	"long_spear": { "name": "item.long_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": FINE, "price": 60, "damage": 5, "reach_bonus": 1, "front_half": 1, "no_enemy": true, "added": 185,
		"drawback": "item.long_spear.drawback",
		"flavor": "item.long_spear.flavor" },
	"borrowed_blade": { "name": "item.borrowed_blade.name", "retired": 418, "slot": WEAPON, "kind": "sword", "line": "盾", "quality": FINE, "price": 60, "damage": 5, "bonus_damage": 3, "battle_rent": 5, "no_enemy": true, "added": 185,
		"drawback": "item.borrowed_blade.drawback",
		"flavor": "item.borrowed_blade.flavor" },
	"old_banner_spear": { "name": "item.old_banner_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": FINE, "price": 60, "damage": 5, "start_allies_strength": 1, "no_enemy": true, "added": 185,
		"perk_text": "item.old_banner_spear.perk_text",
		"flavor": "item.old_banner_spear.flavor" },
	"heavy_cloak": { "name": "item.heavy_cloak.name", "retired": 418, "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 24, "sturdy": 2, "fatigue": 1, "no_enemy": true, "added": 185,
		"drawback": "item.heavy_cloak.drawback",
		"flavor": "item.heavy_cloak.flavor" },
	"patron_armor": { "name": "item.patron_armor.name", "slot": ARMOR, "weight": "heavy", "quality": FINE, "price": 70, "armor": 32, "start_block": 6, "wage_percent": 50, "no_enemy": true, "added": 185,
		"perk_text": "item.patron_armor.perk_text", "drawback": "item.patron_armor.drawback",
		"flavor": "item.patron_armor.flavor" },
	"sacrifice_amulet": { "name": "item.sacrifice_amulet.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "fallen_strength": 3, "max_hp_cut": 15, "no_enemy": true, "added": 185,
		"perk_text": "item.sacrifice_amulet.perk_text", "drawback": "item.sacrifice_amulet.drawback",
		"flavor": "item.sacrifice_amulet.flavor" },







	"lender_maul": { "name": "item.lender_maul.name", "slot": WEAPON, "kind": "special", "line": "", "quality": FINE, "price": 60, "kill_gold": [8, 12, 16], "no_enemy": true, "added": 184,
		"perk_text": "item.lender_maul.perk_text",
		"flavor": "item.lender_maul.flavor" },
	"butcher_knife": { "name": "item.butcher_knife.name", "slot": WEAPON, "kind": "special", "line": "", "quality": COMMON, "price": 25, "beast_drop": 1, "no_enemy": true, "added": 184,
		"perk_text": "item.butcher_knife.perk_text",
		"flavor": "item.butcher_knife.flavor" },
	"beggar_staff": { "name": "item.beggar_staff.name", "slot": WEAPON, "kind": "special", "line": "", "quality": COMMON, "price": 25, "no_wage": 1, "no_enemy": true, "added": 184,
		"perk_text": "item.beggar_staff.perk_text",
		"flavor": "item.beggar_staff.flavor" },
	"drill_sword": { "name": "item.drill_sword.name", "slot": WEAPON, "kind": "special", "line": "", "quality": FINE, "price": 60, "win_young_merit": 1, "no_enemy": true, "added": 184,
		"perk_text": "item.drill_sword.perk_text",
		"flavor": "item.drill_sword.flavor" },
	"pilgrim_staff": { "name": "item.pilgrim_staff.name", "slot": WEAPON, "kind": "special", "line": "", "quality": FINE, "price": 60, "win_heal_percent": 3, "no_enemy": true, "added": 184,
		"perk_text": "item.pilgrim_staff.perk_text",
		"flavor": "item.pilgrim_staff.flavor" },
	"appraiser_dagger": { "name": "item.appraiser_dagger.name", "slot": WEAPON, "kind": "special", "line": "", "quality": FINE, "price": 60, "appraise_percent": 30, "no_enemy": true, "added": 184,
		"perk_text": "item.appraiser_dagger.perk_text",
		"flavor": "item.appraiser_dagger.flavor" },
	"bard_bow": { "name": "item.bard_bow.name", "slot": WEAPON, "kind": "special", "line": "", "quality": FINE, "price": 60, "elite_fame": 3, "no_enemy": true, "added": 184,
		"perk_text": "item.bard_bow.perk_text",
		"flavor": "item.bard_bow.flavor" },
	"gambler_dagger": { "name": "item.gambler_dagger.name", "slot": WEAPON, "kind": "special", "line": "", "quality": COMMON, "price": 25, "gamble_gold": [15, 5], "no_enemy": true, "added": 184,
		"perk_text": "item.gambler_dagger.perk_text",
		"flavor": "item.gambler_dagger.flavor" },
	"changer_scale": { "name": "item.changer_scale.name", "slot": WEAPON, "kind": "special", "line": "", "quality": FINE, "price": 60, "town_sell_percent": 10, "no_enemy": true, "added": 185,
		"perk_text": "item.changer_scale.perk_text",
		"flavor": "item.changer_scale.flavor" },
	"recruit_drum": { "name": "item.recruit_drum.name", "slot": WEAPON, "kind": "special", "line": "", "quality": FINE, "price": 60, "recruit_extra": 1, "no_enemy": true, "added": 185,
		"perk_text": "item.recruit_drum.perk_text",
		"flavor": "item.recruit_drum.flavor" },
	"grave_spade": { "name": "item.grave_spade.name", "slot": WEAPON, "kind": "special", "line": "", "quality": COMMON, "price": 25, "kill_gold_chance": 20, "kill_gold_steps": [10, 15, 20], "no_enemy": true, "added": 185,
		"perk_text": "item.grave_spade.perk_text",
		"flavor": "item.grave_spade.flavor" },
	"apothecary_knife": { "name": "item.apothecary_knife.name", "slot": WEAPON, "kind": "special", "line": "", "quality": COMMON, "price": 25, "rest_heal_bonus": 10, "no_enemy": true, "added": 185,
		"perk_text": "item.apothecary_knife.perk_text",
		"flavor": "item.apothecary_knife.flavor" },
	"guide_staff": { "name": "item.guide_staff.name", "slot": WEAPON, "kind": "special", "line": "", "quality": FINE, "price": 60, "see_ahead": 2, "no_enemy": true, "added": 185,
		"perk_text": "item.guide_staff.perk_text",
		"flavor": "item.guide_staff.flavor" },
	"whet_blade": { "name": "item.whet_blade.name", "slot": WEAPON, "kind": "special", "line": "", "quality": FINE, "price": 60, "loot_bonus_percent": 10, "no_enemy": true, "added": 185,
		"perk_text": "item.whet_blade.perk_text",
		"flavor": "item.whet_blade.flavor" },










	"decoy_mail": { "name": "item.decoy_mail.name", "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 20, "shatter_block_all": 5, "added": 207, "since": 207,
		"flavor": "item.decoy_mail.flavor" },
	"wrath_corselet": { "name": "item.wrath_corselet.name", "retired": 418, "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 16, "shatter_strength": 3, "added": 207, "since": 207,
		"flavor": "item.wrath_corselet.flavor" },
	"runner_leather": { "name": "item.runner_leather.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 12, "shatter_retreat": 1, "added": 207, "since": 207,
		"flavor": "item.runner_leather.flavor" },
	"smoke_padding": { "name": "item.smoke_padding.name", "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 16, "shatter_weak_all": 2, "added": 207, "since": 207,
		"flavor": "item.smoke_padding.flavor" },
	"patched_armor": { "name": "item.patched_armor.name", "slot": ARMOR, "weight": "medium", "quality": COMMON, "price": 25, "armor": 12, "turn_armor_regen": 2, "since": 207,
		"flavor": "item.patched_armor.flavor" },
	"smith_apron": { "name": "item.smith_apron.name", "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 16, "block_card_armor": 2, "added": 207, "since": 207,
		"flavor": "item.smith_apron.flavor" },
	"mossy_armor": { "name": "item.mossy_armor.name", "retired": 418, "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 20, "kill_armor": 3, "added": 207, "since": 207,
		"flavor": "item.mossy_armor.flavor" },
	"vanguard_plate": { "name": "item.vanguard_plate.name", "slot": ARMOR, "weight": "heavy", "quality": FINE, "price": 70, "armor": 16, "front_armor": 12, "front_sturdy": 1, "added": 207, "since": 207,
		"flavor": "item.vanguard_plate.flavor" },
	"rearguard_cloak": { "name": "item.rearguard_cloak.name", "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 8, "rear_block": 4, "added": 207, "since": 207,
		"flavor": "item.rearguard_cloak.flavor" },
	"middle_lamellar": { "name": "item.middle_lamellar.name", "slot": ARMOR, "weight": "medium", "quality": COMMON, "price": 25, "armor": 16, "middle_block": 4, "added": 207, "since": 207,
		"flavor": "item.middle_lamellar.flavor" },
	"bearer_pauldron": { "name": "item.bearer_pauldron.name", "slot": ARMOR, "weight": "heavy", "quality": FINE, "price": 70, "armor": 16, "guard_share": 20, "added": 207, "since": 207,
		"flavor": "item.bearer_pauldron.flavor" },
	"padded_jack": { "name": "item.padded_jack.name", "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 12, "melee_cut": 20, "added": 207, "since": 207,
		"flavor": "item.padded_jack.flavor" },
	"great_cloak": { "name": "item.great_cloak.name", "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 12, "ranged_cut": 20, "added": 207, "since": 207,
		"flavor": "item.great_cloak.flavor" },
	"reinforced_armor": { "name": "item.reinforced_armor.name", "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 20, "no_break": 1, "since": 207,
		"flavor": "item.reinforced_armor.flavor" },
	"thick_leather": { "name": "item.thick_leather.name", "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 16, "melee_cut": 20, "immune": ["poison"], "added": 207, "since": 207,
		"flavor": "item.thick_leather.flavor" },
	"iron_helm": { "name": "item.iron_helm.name", "retired": 418, "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 12, "immune": ["daze"], "since": 207,
		"flavor": "item.iron_helm.flavor" },
	"bloody_vest": { "name": "item.bloody_vest.name", "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 12, "wounded_armor": 16, "added": 207, "since": 207,
		"flavor": "item.bloody_vest.flavor" },
	"matched_garb": { "name": "item.matched_garb.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 16, "four_block": 6, "added": 207, "since": 207,
		"flavor": "item.matched_garb.flavor" },
	"combo_gauntlet": { "name": "item.combo_gauntlet.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 12, "combo_block": 2, "added": 207, "since": 207,
		"flavor": "item.combo_gauntlet.flavor" },
	"light_breastplate": { "name": "item.light_breastplate.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 12, "swap_block": 4, "added": 207, "since": 207,
		"flavor": "item.light_breastplate.flavor" },
	"travel_cloak": { "name": "item.travel_cloak.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 8, "rest_heal_bonus": 10, "added": 207, "since": 207,
		"perk_text": "item.travel_cloak.perk_text",
		"flavor": "item.travel_cloak.flavor" },
	"old_clothes": { "name": "item.old_clothes.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 4, "wage_percent": -25, "added": 207, "since": 207,
		"perk_text": "item.old_clothes.perk_text",
		"flavor": "item.old_clothes.flavor" },
	"merchant_coat": { "name": "item.merchant_coat.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 8, "town_sell_percent": 5, "added": 207, "since": 207,
		"perk_text": "item.merchant_coat.perk_text",
		"flavor": "item.merchant_coat.flavor" },
	"cursed_chain": { "name": "item.cursed_chain.name", "retired": 418, "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 36, "sturdy": 2, "turn_end_hp_loss": 1, "no_enemy": true, "added": 207, "since": 207,
		"drawback": "item.cursed_chain.drawback",
		"flavor": "item.cursed_chain.flavor" },
	"vain_armor": { "name": "item.vain_armor.name", "slot": ARMOR, "weight": "heavy", "quality": FINE, "price": 70, "armor": 44, "wage_percent": 50, "no_enemy": true, "added": 207, "since": 207,
		"drawback": "item.vain_armor.drawback",
		"flavor": "item.vain_armor.flavor" },
	"thorn_cloak": { "name": "item.thorn_cloak.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 8, "start_statuses": { "thorns": 3 }, "swap_cost": 1, "no_enemy": true, "added": 207, "since": 207,
		"drawback": "item.thorn_cloak.drawback",
		"flavor": "item.thorn_cloak.flavor" },
	"bear_cloak": { "name": "item.bear_cloak.name", "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 28, "immune": ["poison", "weak"], "fatigue": 1, "ranged_damage_cut": 2,
		"no_enemy": true, "added": 207, "since": 207,
		"drawback": "item.bear_cloak.drawback",
		"flavor": "item.bear_cloak.flavor" },


	"blunt_sword": { "name": "item.blunt_sword.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": COMMON, "price": 25, "damage": 3, "added": 212,
		"flavor": "item.blunt_sword.flavor", "guard_on_hit": 1, "every_hit": true },
	"cudgel": { "name": "item.cudgel.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "added": 212,
		"flavor": "item.cudgel.flavor", "gear_cond": "winding", "cond_damage": 3 },




	"bronze_sword": { "name": "item.bronze_sword.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": COMMON, "price": 25, "damage": 3, "barrow": true, "added": 213,
		"flavor": "item.bronze_sword.flavor", "gear_cond": "block", "cond_damage": 2 },
	"grave_dagger": { "name": "item.grave_dagger.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": COMMON, "price": 25, "damage": 3, "barrow": true, "added": 213,
		"flavor": "item.grave_dagger.flavor", "gear_cond": "fallen", "cond_damage": 5 },
	"rusted_axe": { "name": "item.rusted_axe.name", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": COMMON, "price": 25, "damage": 3, "barrow": true, "added": 213,
		"flavor": "item.rusted_axe.flavor", "gear_cond": "weak", "cond_damage": 2 },
	"bone_bow": { "name": "item.bone_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": COMMON, "price": 25, "damage": 3, "barrow": true, "added": 213,
		"flavor": "item.bone_bow.flavor", "poison_on_hit": 1, "every_hit": true },
	"heavy_hauberk": { "name": "item.heavy_hauberk.name", "slot": ARMOR, "weight": "heavy", "quality": COMMON, "price": 25, "armor": 20, "swap_cost": 1, "no_enemy": true, "barrow": true, "added": 213,
		"drawback": "item.heavy_hauberk.drawback",
		"flavor": "item.heavy_hauberk.flavor" },
	"chieftain_spear": { "name": "item.chieftain_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "fallen", "cond_damage": 5, "barrow": true, "added": 213,
		"flavor": "item.chieftain_spear.flavor" },
	"barrow_shield": { "name": "item.barrow_shield.name", "slot": WEAPON, "kind": "shield", "line": "盾", "quality": FINE, "price": 60, "block": 5, "fallen_block_all": 12, "barrow": true, "added": 213,
		"perk_text": "item.barrow_shield.perk_text",
		"flavor": "item.barrow_shield.flavor" },
	"death_shroud": { "name": "item.death_shroud.name", "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 4, "last_stand": 1, "no_enemy": true, "barrow": true, "added": 213,
		"perk_text": "item.death_shroud.perk_text",
		"flavor": "item.death_shroud.flavor" },



	"ancient_king_sword": { "name": "item.ancient_king_sword.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": RELIC, "price": 150, "damage": 6, "barrow": true, "barrow_rare": true, "no_enemy": true, "added": 225,
		"skill": { "name": "item.ancient_king_sword.skill.name", "allies_statuses": { "strength": 1 }, "block_all": 6 },
		"flavor": "item.ancient_king_sword.flavor" },
	"bone_greatbow": { "name": "item.bone_greatbow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": RELIC, "price": 150, "damage": 6, "barrow": true, "barrow_rare": true, "no_enemy": true, "added": 225,
		"skill": { "name": "item.bone_greatbow.skill.name", "target": "all", "enemy_statuses": { "frail": 2 } },
		"flavor": "item.bone_greatbow.flavor" },
	"golden_mask": { "name": "item.golden_mask.name", "slot": ARMOR, "weight": "light", "quality": RELIC, "price": 150, "armor": 16, "immune": ["daze"], "awe_weak": 1, "barrow": true, "barrow_rare": true, "no_enemy": true, "added": 225,
		"perk_text": "item.golden_mask.perk_text",
		"flavor": "item.golden_mask.flavor" },
	"martyr_mail": { "name": "item.martyr_mail.name", "slot": ARMOR, "weight": "medium", "quality": MASTERWORK, "price": 90, "armor": 32, "fallen_armor": 16, "barrow": true, "barrow_rare": true, "no_enemy": true, "added": 225,
		"perk_text": "item.martyr_mail.perk_text",
		"skill": { "name": "item.martyr_mail.skill.name", "self_statuses": { "brace": 1 }, "fallen_block_all": 4 },
		"flavor": "item.martyr_mail.flavor" },









	"keep_mail": { "name": "item.keep_mail.name", "slot": ARMOR, "weight": "medium", "quality": RELIC, "price": 150, "armor": 28, "always_open": true, "added": 237, "since": 237,
		"skill": { "name": "item.keep_mail.skill.name", "block_all": 10 },
		"flavor": "item.keep_mail.flavor" },
	"hunter_leather": { "name": "item.hunter_leather.name", "slot": ARMOR, "weight": "light", "quality": RELIC, "price": 150, "armor": 16, "first_turn_statuses": { "dodge": 1 }, "always_open": true, "added": 237, "since": 237,
		"skill": { "name": "item.hunter_leather.skill.name", "self_statuses": { "hide": 1 }, "neighbor_statuses": { "hide": 1 } },
		"flavor": "item.hunter_leather.flavor" },
	"monk_robe": { "name": "item.monk_robe.name", "slot": ARMOR, "weight": "light", "quality": RELIC, "price": 150, "armor": 12, "immune": ["poison"], "always_open": true, "added": 237, "since": 237,
		"skill": { "name": "item.monk_robe.skill.name", "cleanse_all": true },
		"flavor": "item.monk_robe.flavor" },
	"knight_plate": { "name": "item.knight_plate.name", "slot": ARMOR, "weight": "heavy", "quality": RELIC, "price": 150, "armor": 36, "swap_cost": 1, "no_enemy": true, "always_open": true, "added": 237, "since": 237,
		"drawback": "item.knight_plate.drawback",
		"skill": { "name": "item.knight_plate.skill.name", "decoy": true },
		"flavor": "item.knight_plate.flavor" },
	"scarred_cuirass": { "name": "item.scarred_cuirass.name", "retired": 418, "slot": ARMOR, "weight": "medium", "quality": RELIC, "price": 150, "armor": 20, "always_open": true, "added": 237, "since": 237,
		"skill": { "name": "item.scarred_cuirass.skill.name", "desperate": [3, 1] },
		"flavor": "item.scarred_cuirass.flavor" },
	"spiked_pauldron": { "name": "item.spiked_pauldron.name", "slot": ARMOR, "weight": "medium", "quality": RELIC, "price": 150, "armor": 16, "start_statuses": { "thorns": 2 }, "always_open": true, "added": 237, "since": 237,
		"skill": { "name": "item.spiked_pauldron.skill.name", "reflect": true },
		"flavor": "item.spiked_pauldron.flavor" },
	"captain_cloak": { "name": "item.captain_cloak.name", "slot": ARMOR, "weight": "light", "quality": RELIC, "price": 150, "armor": 12, "always_open": true, "added": 237, "since": 237,
		"skill": { "name": "item.captain_cloak.skill.name", "draw": 2 },
		"flavor": "item.captain_cloak.flavor" },
	"iron_gauntlet": { "name": "item.iron_gauntlet.name", "slot": ARMOR, "weight": "medium", "quality": RELIC, "price": 150, "armor": 16, "immune": ["daze"], "always_open": true, "added": 237, "since": 237,
		"skill": { "name": "item.iron_gauntlet.skill.name", "target": "any", "flinch": true },
		"flavor": "item.iron_gauntlet.flavor" },

	"quilted_jack": { "name": "item.quilted_jack.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 14, "start_block": 3, "since": 237,
		"flavor": "item.quilted_jack.flavor" },

	"stud_jerkin": { "name": "item.stud_jerkin.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 16, "start_statuses": { "thorns": 1 }, "added": 237, "since": 237,
		"flavor": "item.stud_jerkin.flavor" },
	"snow_cloak": { "name": "item.snow_cloak.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 10, "snow_armor": 10, "added": 237, "since": 237,
		"flavor": "item.snow_cloak.flavor" },
	"old_hauberk": { "name": "item.old_hauberk.name", "slot": ARMOR, "weight": "medium", "quality": COMMON, "price": 25, "armor": 20, "repair_half": 1, "since": 237,
		"flavor": "item.old_hauberk.flavor" },
	"leather_cap": { "name": "item.leather_cap.name", "slot": ARMOR, "weight": "light", "quality": COMMON, "price": 25, "armor": 8, "daze_ward": 1, "since": 237,
		"flavor": "item.leather_cap.flavor" },

	"scale_cuirass": { "name": "item.scale_cuirass.name", "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 24, "ranged_flat": 2, "added": 237, "since": 237,
		"flavor": "item.scale_cuirass.flavor" },
	"captain_cuirass": { "name": "item.captain_cuirass.name", "retired": 418, "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 70, "armor": 24, "four_armor": 8, "added": 237, "since": 237,
		"flavor": "item.captain_cuirass.flavor" },
	"black_leather": { "name": "item.black_leather.name", "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 16, "first_turn_statuses": { "hide": 1 }, "added": 237, "since": 237,
		"flavor": "item.black_leather.flavor" },
	"layered_tunic": { "name": "item.layered_tunic.name", "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 20, "half_armor_block": 6, "added": 237, "since": 237,
		"flavor": "item.layered_tunic.flavor" },
	"pilgrim_robe": { "name": "item.pilgrim_robe.name", "retired": 418, "slot": ARMOR, "weight": "light", "quality": FINE, "price": 70, "armor": 12, "heal_percent": 150, "added": 237, "since": 237,
		"flavor": "item.pilgrim_robe.flavor" },





	"pole_spear": { "name": "item.pole_spear.name", "retired": 418, "slot": WEAPON, "kind": "spear", "line": "槍", "quality": COMMON, "price": 25, "damage": 3, "added": 370,
		"flavor": "item.pole_spear.flavor" },
	"bamboo_spear": { "name": "item.bamboo_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": COMMON, "price": 25, "damage": 3, "added": 370,
		"flavor": "item.bamboo_spear.flavor", "gear_cond": "five", "cond_damage": 2 },
	"hooked_pike": { "name": "item.hooked_pike.name", "retired": 418, "slot": WEAPON, "kind": "spear", "line": "槍", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "own_moved", "cond_damage": 3, "added": 370,
		"flavor": "item.hooked_pike.flavor" },
	"split_axe": { "name": "item.split_axe.name", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": FINE, "price": 60, "damage": 5, "break_draw": 1, "perk_text": "item.split_axe.perk_text", "added": 370,
		"flavor": "item.split_axe.flavor" },
	"layered_axe": { "name": "item.layered_axe.name", "retired": 418, "slot": WEAPON, "kind": "axe", "line": "盾", "quality": FINE, "price": 60, "damage": 5, "dull_plus": 1, "perk_text": "item.layered_axe.perk_text", "added": 370,
		"flavor": "item.layered_axe.flavor" },
	"armor_splitter": { "name": "item.armor_splitter.name", "retired": 418, "slot": WEAPON, "kind": "axe", "line": "盾", "quality": RELIC, "price": 150, "damage": 6, "added": 370,
		"skill": { "name": "item.armor_splitter.skill.name", "target": "any", "halve_guard": true },
		"flavor": "item.armor_splitter.flavor" },
	"earth_splitter": { "name": "item.earth_splitter.name", "retired": 418, "slot": WEAPON, "kind": "axe", "line": "盾", "quality": MASTERWORK, "price": 90, "damage": 7, "added": 370,
		"skill": { "name": "item.earth_splitter.skill.name", "target": "front2", "damage": 20, "break_double": true },
		"flavor": "item.earth_splitter.flavor" },
	"wood_shield": { "name": "item.wood_shield.name", "retired": 418, "slot": WEAPON, "kind": "shield", "line": "盾", "quality": COMMON, "price": 25, "block": 3, "added": 370,
		"flavor": "item.wood_shield.flavor" },
	"round_shield": { "name": "item.round_shield.name", "retired": 418, "slot": WEAPON, "kind": "shield", "line": "盾", "quality": COMMON, "price": 25, "block": 3, "added": 370,
		"flavor": "item.round_shield.flavor" },
	"boss_shield": { "name": "item.boss_shield.name", "slot": WEAPON, "kind": "shield", "line": "盾", "quality": FINE, "price": 60, "block": 5, "front_knock": 1, "perk_text": "item.boss_shield.perk_text", "added": 370,
		"flavor": "item.boss_shield.flavor" },
	"captain_sword": { "name": "item.captain_sword.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": RELIC, "price": 150, "damage": 6, "added": 370,
		"skill": { "name": "item.captain_sword.skill.name", "target": "any", "damage": 4, "hits": 4, "bare_plus": 3 },
		"flavor": "item.captain_sword.flavor" },
	"mallet": { "name": "item.mallet.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": COMMON, "price": 25, "damage": 3, "added": 370,
		"flavor": "item.mallet.flavor", "gear_cond": "first_turn", "cond_damage": 2 },
	"carpenter_hammer": { "name": "item.carpenter_hammer.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": COMMON, "price": 25, "damage": 3, "added": 370,
		"flavor": "item.carpenter_hammer.flavor", "fence_plus": 3, "perk_text": "item.carpenter_hammer.perk_text" },
	"ram_head": { "name": "item.ram_head.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": MASTERWORK, "price": 90, "damage": 7, "opens_with": "工兵", "added": 370,
		"skill": { "name": "item.ram_head.skill.name", "fence": 20, "siege_up": 1 },
		"flavor": "item.ram_head.flavor" },








	"wp_village_bow": { "name": "item.wp_village_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": COMMON, "price": 25, "damage": 3, "added": 418, "since": 418,
		"flavor": "item.wp_village_bow.flavor", "gear_cond": "combo", "cond_damage": 2 },
	"wp_rusty_knife": { "name": "item.wp_rusty_knife.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": COMMON, "price": 25, "damage": 3, "added": 418, "since": 418,
		"flavor": "item.wp_rusty_knife.flavor", "bleed_on_hit": 1, "every_hit": true, "perk_text": "item.wp_rusty_knife.perk_text" },
	"wp_wolf_spear": { "name": "item.wp_wolf_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "bleed_on_hit": 1,
		"perk_text": "item.wp_wolf_spear.perk_text", "added": 418, "since": 418, "flavor": "item.wp_wolf_spear.flavor" },
	"wp_rider_spear": { "name": "item.wp_rider_spear.name", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "gear_cond": "charged", "cond_damage": 2,
		"added": 418, "since": 418, "flavor": "item.wp_rider_spear.flavor" },
	"wp_hunter_bow": { "name": "item.wp_hunter_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "gear_cond": "hidden", "cond_damage": 2,
		"added": 418, "since": 418, "flavor": "item.wp_hunter_bow.flavor" },
	"wp_small_crossbow": { "name": "item.wp_small_crossbow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "first_strike": 3,
		"perk_text": "item.wp_small_crossbow.perk_text", "added": 418, "since": 418, "flavor": "item.wp_small_crossbow.flavor" },
	"wp_skinning_knife": { "name": "item.wp_skinning_knife.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "kill_gold_flat": 3,
		"perk_text": "item.wp_skinning_knife.perk_text", "added": 418, "since": 418, "flavor": "item.wp_skinning_knife.flavor" },
	"wp_venom_needle": { "name": "item.wp_venom_needle.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": COMMON, "grade": "good", "price": 40, "damage": 4, "poison_on_hit": 1,
		"added": 418, "since": 418, "flavor": "item.wp_venom_needle.flavor" },
	"wp_far_bow": { "name": "item.wp_far_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "rearmost", "cond_damage": 3,
		"added": 418, "since": 418, "flavor": "item.wp_far_bow.flavor" },
	"wp_black_quiver": { "name": "item.wp_black_quiver.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": FINE, "price": 60, "damage": 5, "gear_cond": "weak", "cond_damage": 3,
		"added": 418, "since": 418, "flavor": "item.wp_black_quiver.flavor" },
	"wp_seam_knife": { "name": "item.wp_seam_knife.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": FINE, "price": 60, "damage": 5, "hidden_bind": 1, "opens_with": "ならず者",
		"perk_text": "item.wp_seam_knife.perk_text", "added": 418, "since": 418, "flavor": "item.wp_seam_knife.flavor" },
	"wp_twin_knives": { "name": "item.wp_twin_knives.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": FINE, "price": 60, "damage": 5, "multi_hit_bonus": 1,
		"perk_text": "item.repeater.perk_text", "added": 418, "since": 418, "flavor": "item.wp_twin_knives.flavor" },
	"wp_flint_hammer": { "name": "item.wp_flint_hammer.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": FINE, "price": 60, "damage": 5, "barrel_plus": 3, "opens_with": "工兵",
		"perk_text": "item.wp_flint_hammer.perk_text", "added": 418, "since": 418, "flavor": "item.wp_flint_hammer.flavor" },
	"wp_trapper_hatchet": { "name": "item.wp_trapper_hatchet.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": FINE, "price": 60, "damage": 5, "trap_plus": 3, "opens_with": "工兵",
		"perk_text": "item.wp_trapper_hatchet.perk_text", "added": 418, "since": 418, "flavor": "item.wp_trapper_hatchet.flavor" },
	"wp_builder_mallet": { "name": "item.wp_builder_mallet.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": FINE, "price": 60, "damage": 5, "fence_plus": 5, "opens_with": "工兵",
		"perk_text": "item.wp_builder_mallet.perk_text", "added": 418, "since": 418, "flavor": "item.wp_builder_mallet.flavor" },
	"wp_moon_bow": { "name": "item.wp_moon_bow.name", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": MASTERWORK, "price": 90, "damage": 7, "hidden_arrow": 2,
		"perk_text": "item.wp_moon_bow.perk_text", "added": 418, "since": 418,
		"skill": { "name": "item.wp_moon_bow.skill.name", "target": "any", "damage": 7, "hits": 3, "self_statuses": { "hide": 1 } },
		"flavor": "item.wp_moon_bow.flavor" },
	"wp_night_shriek": { "name": "item.wp_night_shriek.name", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": MASTERWORK, "price": 90, "damage": 7, "behind_kill_hide": 1, "opens_with": "ならず者",
		"perk_text": "item.wp_night_shriek.perk_text", "added": 418, "since": 418,
		"skill": { "name": "item.wp_night_shriek.skill.name", "target": "any", "damage": 12, "enemy_statuses": { "bleed": 4 } },
		"flavor": "item.wp_night_shriek.flavor" },
	"wp_master_square": { "name": "item.wp_master_square.name", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": MASTERWORK, "price": 90, "damage": 7, "work_percent": 30, "opens_with": "工兵",
		"perk_text": "item.wp_master_square.perk_text", "added": 418, "since": 418,
		"skill": { "name": "item.wp_master_square.skill.name", "fence": 15, "fence_count": 2 },
		"flavor": "item.wp_master_square.flavor" },
	"ar_padded_coat": { "name": "item.ar_padded_coat.name", "slot": ARMOR, "weight": "medium", "quality": COMMON, "price": 25, "armor": 20, "added": 418, "since": 418,
		"flavor": "item.ar_padded_coat.flavor" },
	"ar_rusty_mail": { "name": "item.ar_rusty_mail.name", "slot": ARMOR, "weight": "heavy", "quality": COMMON, "price": 25, "armor": 28, "added": 418, "since": 418,
		"flavor": "item.ar_rusty_mail.flavor" },
	"ar_rivet_plate": { "name": "item.ar_rivet_plate.name", "slot": ARMOR, "weight": "heavy", "quality": COMMON, "price": 40, "armor": 30, "card_block_plus": 1,
		"perk_text": "item.ar_rivet_plate.perk_text", "added": 418, "since": 418, "flavor": "item.ar_rivet_plate.flavor" },
	"ar_soldier_plate": { "name": "item.ar_soldier_plate.name", "slot": ARMOR, "weight": "heavy", "quality": COMMON, "price": 40, "armor": 30, "first_hit_cut": 3,
		"perk_text": "item.ar_soldier_plate.perk_text", "added": 418, "since": 418, "flavor": "item.ar_soldier_plate.flavor" },
	"ar_tarred_mail": { "name": "item.ar_tarred_mail.name", "slot": ARMOR, "weight": "heavy", "quality": COMMON, "price": 40, "armor": 30, "no_break": 1,
		"added": 418, "since": 418, "flavor": "item.ar_tarred_mail.flavor" },
	"ar_castellan_plate": { "name": "item.ar_castellan_plate.name", "slot": ARMOR, "weight": "heavy", "quality": RELIC, "price": 150, "armor": 30, "always_open": true, "added": 418, "since": 418,
		"skill": { "name": "item.ar_castellan_plate.skill.name", "block_all": 8 },
		"flavor": "item.ar_castellan_plate.flavor" },
	"ar_night_wind": { "name": "item.ar_night_wind.name", "slot": ARMOR, "weight": "light", "quality": MASTERWORK, "price": 90, "armor": 12, "first_turn_statuses": { "dodge": 1 }, "hidden_half": 1,
		"perk_text": "item.ar_night_wind.perk_text", "added": 418, "since": 418, "skill": { "name": "item.ar_night_wind.skill.name", "self_statuses": { "hide": 1 }, "next_attack_double": true },
		"flavor": "item.ar_night_wind.flavor" },
	"ar_old_warrior": { "name": "item.ar_old_warrior.name", "slot": ARMOR, "weight": "medium", "quality": MASTERWORK, "price": 90, "armor": 28, "wounded_half": 1,
		"perk_text": "item.ar_old_warrior.perk_text", "added": 418, "since": 418, "skill": { "name": "item.ar_old_warrior.skill.name", "low_hp_statuses": { "brace": 1, "strength": 3 }, "else_block_self": 10 },
		"flavor": "item.ar_old_warrior.flavor" },




	"lone_gear": { "name": "item.lone_gear.name", "slot": ARMOR, "weight": "medium", "quality": FINE, "price": 0, "unique": true, "keystone_only": true, "armor": 40 },

	"lone_blade": { "name": "item.lone_blade.name", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": FINE, "price": 0, "unique": true, "keystone_only": true, "damage": 4, "lone_damage": 3,
		"flavor": "item.lone_blade.flavor" },

	"cb1_sword": { "name": "blade.item", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 3 },
	"cb1_spear": { "name": "blade.item", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 3 },
	"cb1_bow": { "name": "blade.item", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 3 },
	"cb1_axe": { "name": "blade.item", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 3 },
	"cb1_dagger": { "name": "blade.item", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 3 },
	"cb1_mace": { "name": "blade.item", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 3 },
	"cb2_sword": { "name": "blade.item", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 5,
		"skill": { "name": "blade.skill.2", "target": "any", "damage": 8, "enemy_statuses": { "bleed": 2 } } },
	"cb2_spear": { "name": "blade.item", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 5,
		"skill": { "name": "blade.skill.2", "target": "any", "damage": 8, "enemy_statuses": { "bleed": 2 } } },
	"cb2_bow": { "name": "blade.item", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 5,
		"skill": { "name": "blade.skill.2", "target": "any", "damage": 8, "enemy_statuses": { "bleed": 2 } } },
	"cb2_axe": { "name": "blade.item", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 5,
		"skill": { "name": "blade.skill.2", "target": "any", "damage": 8, "enemy_statuses": { "bleed": 2 } } },
	"cb2_dagger": { "name": "blade.item", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 5,
		"skill": { "name": "blade.skill.2", "target": "any", "damage": 8, "enemy_statuses": { "bleed": 2 } } },
	"cb2_mace": { "name": "blade.item", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": COMMON, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 5,
		"skill": { "name": "blade.skill.2", "target": "any", "damage": 8, "enemy_statuses": { "bleed": 2 } } },
	"cb3_sword": { "name": "blade.item", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": FINE, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 7, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.3", "target": "any", "damage": 12, "enemy_statuses": { "bleed": 3, "weak": 1 } } },
	"cb3_spear": { "name": "blade.item", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": FINE, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 7, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.3", "target": "any", "damage": 12, "enemy_statuses": { "bleed": 3, "weak": 1 } } },
	"cb3_bow": { "name": "blade.item", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": FINE, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 7, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.3", "target": "any", "damage": 12, "enemy_statuses": { "bleed": 3, "weak": 1 } } },
	"cb3_axe": { "name": "blade.item", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": FINE, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 7, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.3", "target": "any", "damage": 12, "enemy_statuses": { "bleed": 3, "weak": 1 } } },
	"cb3_dagger": { "name": "blade.item", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": FINE, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 7, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.3", "target": "any", "damage": 12, "enemy_statuses": { "bleed": 3, "weak": 1 } } },
	"cb3_mace": { "name": "blade.item", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": FINE, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 7, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.3", "target": "any", "damage": 12, "enemy_statuses": { "bleed": 3, "weak": 1 } } },
	"cb4_sword": { "name": "blade.item", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": RELIC, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 10, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.4", "target": "any", "damage": 18, "pierce": true } },
	"cb4_spear": { "name": "blade.item", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": RELIC, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 10, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.4", "target": "any", "damage": 18, "pierce": true } },
	"cb4_bow": { "name": "blade.item", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": RELIC, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 10, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.4", "target": "any", "damage": 18, "pierce": true } },
	"cb4_axe": { "name": "blade.item", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": RELIC, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 10, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.4", "target": "any", "damage": 18, "pierce": true } },
	"cb4_dagger": { "name": "blade.item", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": RELIC, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 10, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.4", "target": "any", "damage": 18, "pierce": true } },
	"cb4_mace": { "name": "blade.item", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": RELIC, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 10, "guard_on_hit": 2,
		"skill": { "name": "blade.skill.4", "target": "any", "damage": 18, "pierce": true } },
	"cb5_sword": { "name": "blade.item", "slot": WEAPON, "kind": "sword", "line": "盾", "quality": MASTERWORK, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 14, "guard_on_hit": 2, "kill_energy": 1, "demon_half": 1,
		"skill": { "name": "blade.skill.5", "target": "all", "damage": 14 } },
	"cb5_spear": { "name": "blade.item", "slot": WEAPON, "kind": "spear", "line": "槍", "quality": MASTERWORK, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 14, "guard_on_hit": 2, "kill_energy": 1, "demon_half": 1,
		"skill": { "name": "blade.skill.5", "target": "all", "damage": 14 } },
	"cb5_bow": { "name": "blade.item", "slot": WEAPON, "kind": "bow", "line": "弓", "quality": MASTERWORK, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 14, "guard_on_hit": 2, "kill_energy": 1, "demon_half": 1,
		"skill": { "name": "blade.skill.5", "target": "all", "damage": 14 } },
	"cb5_axe": { "name": "blade.item", "slot": WEAPON, "kind": "axe", "line": "盾", "quality": MASTERWORK, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 14, "guard_on_hit": 2, "kill_energy": 1, "demon_half": 1,
		"skill": { "name": "blade.skill.5", "target": "all", "damage": 14 } },
	"cb5_dagger": { "name": "blade.item", "slot": WEAPON, "kind": "dagger", "line": "ならず者", "quality": MASTERWORK, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 14, "guard_on_hit": 2, "kill_energy": 1, "demon_half": 1,
		"skill": { "name": "blade.skill.5", "target": "all", "damage": 14 } },
	"cb5_mace": { "name": "blade.item", "slot": WEAPON, "kind": "mace", "line": "工兵", "quality": MASTERWORK, "price": 0, "unique": true, "cursed": true, "no_enemy": true, "event": true, "damage": 14, "guard_on_hit": 2, "kill_energy": 1, "demon_half": 1,
		"skill": { "name": "blade.skill.5", "target": "all", "damage": 14 } },
}








const KIND_NAMES:= { "sword": "item.kind_name.sword", "spear": "item.kind_name.spear", "bow": "item.kind_name.bow", "axe": "item.kind_name.axe", "mace": "item.kind_name.mace", "dagger": "item.kind_name.dagger", "shield": "item.kind_name.shield", "special": "item.kind_name.special" }


const KIND_BONUS:= 2
# 武器種の「得意」は無くした（武器それぞれの固有効果に置き換え）
const KIND_SPECIALTY:= false

const SPECIAL:= "special"
const KIND_TEXTS:= {
	"sword": "item.kind_text.sword",
	"spear": "item.kind_text.spear",
	"bow": "item.kind_text.bow",
	"axe": "item.kind_text.axe",
	"mace": "item.kind_text.mace",
	"dagger": "item.kind_text.dagger",
	"shield": "item.kind_text.shield",
}

const FACTION_KINDS:= { "north": ["axe", "mace"], "greenskin": ["axe", "mace"], "bandit": ["dagger"] }



static func kind(id: String) -> String:
	return ITEMS.get(id, {}).get("kind", "") if id != "" else ""




static func enemy_grade(type_id: String, elite: bool = false) -> String:
	return Fittings.roll_grade(Fittings.drop_row(type_id, elite))




static func roll_graded(grade: String, slot: String = "", line: String = "", faction: String = "") -> String:
	var ladder: Array = Grades.ORDER.filter(func(one): return one != Grades.RELIC)
	var at:= maxi(ladder.find(grade), 0)
	var tries:= [at]
	for step in range(1, ladder.size()):
		for one in [at - step, at + step]:
			if one >= 0 and one < ladder.size():
				tries.append(one)
	var liked: Array = FACTION_KINDS.get(faction, [])

	var unlocked: Array = Records.unlocked_relics()
	var buckets:= {}
	for id in ITEMS:
		var item: Dictionary = ITEMS[id]
		if item.get("unique", false) or item.get("no_enemy", false) or (slot != "" and item["slot"] != slot) or not circulates(id) or line_closed(id):
			continue
		if item["quality"] == RELIC and id not in unlocked:
			continue
		var grade_of:= Grades.of_item(id)
		if not buckets.has(grade_of):
			buckets[grade_of] = []
		buckets[grade_of].append(id)
	for index: int in tries:
		var found: Array = buckets.get(ladder[index], [])
		if found.is_empty():
			continue
		var favored: Array = found.filter(func(id): return (line != "" and ITEMS[id].get("line", "") == line) or (not liked.is_empty() and ITEMS[id].get("kind", "") in liked))
		if not favored.is_empty() and (line != "" or randi() % 2 == 0):
			return favored.pick_random()
		return found.pick_random()
	return ""



static func roll_faction_weapon(faction: String, tier: int) -> String:
	var quality:= COMMON
	if tier > 1 and randi() % 100 < FINE_CHANCE:
		quality = FINE
	var liked: Array = FACTION_KINDS.get(faction, [])
	var candidates: Array = ITEMS.keys().filter(func(id): return ITEMS[id]["slot"] == WEAPON and ITEMS[id]["quality"] == quality \
		and not ITEMS[id].get("unique", false) and not line_closed(id) and not ITEMS[id].get("no_enemy", false) and circulates(id) and (liked.is_empty() or randi() % 2 == 0 or ITEMS[id].get("kind", "") in liked))
	if not liked.is_empty() and randi() % 2 == 0:
		var favored: Array = candidates.filter(func(id): return ITEMS[id].get("kind", "") in liked)
		if not favored.is_empty():
			return favored.pick_random()
	return candidates.pick_random() if not candidates.is_empty() else roll_slot(WEAPON, tier, true)



static func line_of(id: String) -> String:
	return ITEMS.get(id, {}).get("opens_with", "") if id != "" else ""





static func line_closed(id: String) -> bool:
	if line_of(id) != "" and not Records.line_open(line_of(id)):
		return true
	return wield_line(id) != "" and not Records.line_open(wield_line(id))



static func unlockable_relic(id: String) -> bool:


	return ITEMS[id]["quality"] == RELIC and not ITEMS[id].get("unique", false) and line_of(id) == "" and not is_barrow(id) and not ITEMS[id].get("always_open", false) and not retired(id)



static func stat(id: String, key: String) -> int:
	if id == "":
		return 0

	if key in CursedBlade.SEALED_STATS and CursedBlade.is_blade(id) and CursedBlade.sealed():
		return 0
	return ITEMS[id].get(key, 0)




const ICON_DIR:= "res://images/items/"
const DEFAULT_ICON:= "res://images/ui/gear.png"



static func icon(id: String) -> Texture2D:

	if CursedBlade.is_blade(id):
		var blade_path: String = CursedBlade.icon_path(id)
		if ResourceLoader.exists(blade_path):
			return load(blade_path)
	for extension in ["png", "svg"]:
		var path:= "%s%s.%s" % [ICON_DIR, id, extension]
		if id != "" and ResourceLoader.exists(path):
			return load(path)
	return load(DEFAULT_ICON)


static func item_name(id: String) -> String:

	if CursedBlade.is_blade(id):
		return CursedBlade.blade_name(id)
	return L.t(ITEMS[id]["name"]) if id != "" else L.t("item.none")



static func slot_name(slot: String) -> String:
	return L.t(SLOT_NAMES.get(slot, ""))


static func kind_name(kind_id: String, fallback: String = "") -> String:
	return L.t(KIND_NAMES[kind_id]) if KIND_NAMES.has(kind_id) else fallback



static func slot_icon(id: String) -> String:
	return "slot_armor" if id != "" and ITEMS[id]["slot"] == ARMOR else "slot_weapon"



const LIGHT:= "light"
const MEDIUM:= "medium"
const HEAVY:= "heavy"
const WEIGHTS:= [LIGHT, MEDIUM, HEAVY]

const LINE_WEIGHT:= { "盾": HEAVY, "槍": MEDIUM, "工兵": MEDIUM, "弓": LIGHT, "ならず者": LIGHT }



static func weight(id: String) -> String:
	if not ITEMS.has(id) or ITEMS[id].get("slot", "") != ARMOR:
		return ""
	return ITEMS[id].get("weight", LIGHT)



static func weight_name(id: String) -> String:
	return L.t("item.weight.%s" % weight(id)) if weight(id) != "" else ""


static func weight_tag(id: String) -> String:
	return L.t("item.weight.tag", { "w": weight_name(id) }) if weight(id) != "" else ""




const KIND_LINE:= { "sword": "盾", "shield": "盾", "axe": "盾", "spear": "槍", "bow": "弓", "dagger": "ならず者", "mace": "工兵" }



static func wield_line(id: String) -> String:
	if not ITEMS.has(id) or ITEMS[id].get("slot", "") != WEAPON:
		return ""

	if ITEMS[id].get("anyone", false):
		return ""
	return KIND_LINE.get(ITEMS[id].get("kind", ""), "")



static func wield_tag(id: String) -> String:

	if ITEMS.get(id, {}).get("anyone", false):
		return L.t("item.wield.tag", { "line": L.t("item.wield.anyone_tag") })
	if kind(id) == SPECIAL:
		return L.t("item.wield.tag", { "line": kind_name(SPECIAL) })
	return L.t("item.wield.tag", { "line": MercTypes.line_name(wield_line(id)) }) if wield_line(id) != "" else ""



static func wield_block_text(id: String) -> String:
	return L.t("item.wield.only", { "line": MercTypes.line_name(wield_line(id)) })



static func wear_block_text(id: String) -> String:
	return wield_block_text(id) if wield_line(id) != "" else weight_block_text(id)



static func party_can_wear(id: String, party: Array = Battle.party) -> bool:
	return party.any(func(merc): return merc is Merc and not merc.is_dead() and not merc.escort and merc.can_wear(id))



static func line_can_wear(line: String, id: String) -> bool:
	if wield_line(id) != "":
		return wield_line(id) == line
	if weight(id) == "":
		return true
	var top: String = LINE_WEIGHT.get(line, HEAVY)
	return WEIGHTS.find(weight(id)) <= WEIGHTS.find(top)



static func weight_block_text(id: String) -> String:
	return L.t("item.weight.only_%s" % weight(id))



static func short_effect(id: String) -> String:
	if id == "":
		return ""
	var item: Dictionary = ITEMS[id]
	var parts: PackedStringArray = []

	if item.get("slot", "") == ARMOR:
		parts.append(weight_tag(id))
	if item.get("damage", 0) > 0:
		parts.append(L.t("item.short.damage", { "n": item["damage"] }))
	if item.has("block"):
		parts.append(L.t("item.short.block", { "n": item["block"] }))
	if item.has("armor"):
		parts.append(L.t("item.short.armor", { "n": item["armor"] }))
	if item.get("sturdy", 0) > 0:
		parts.append(L.t("item.short.sturdy", { "n": item["sturdy"] }))

	if item.get("trap_times", 0) > 1:
		parts.append(L.t("item.short.trap", { "n": item["trap_times"] }))

	if item.has("since"):
		var main: PackedStringArray = armor_effects(id)
		for status_id in item.get("immune", []):
			main.append(L.t("item.fx.immune", { "status": Status.display_name(status_id) }))
		if item.has("perk_text"):
			main.append(perk_line(id))
		if main.is_empty() and (item.has("start_statuses") or item.has("first_turn_statuses")):
			main.append_array(effects(id, false).slice(1))

		if main.is_empty() and item.has("skill"):
			main.append(L.t("item.fx.skill", { "text": L.t(item["skill"]["name"]) }))
		if not main.is_empty():
			parts.append(main[0])

	var shown: Array = Array(effects(id)).filter(func(one): return (wield_line(id) == "" or one != wield_block_text(id)) and one != L.t("item.fx.special"))
	if parts.is_empty() and not shown.is_empty():
		parts.append(shown[0])

	if wield_tag(id) != "":
		parts.insert(0, wield_tag(id))
	return L.t("item.sep.wide").join(parts)



static func sell_price(id: String) -> int:

	return Market.sell_price(Market.GEAR, id)



static func flavor(id: String) -> String:
	return L.t(ITEMS.get(id, {}).get("flavor", "")) if id != "" else ""



static func describe_with_flavor(id: String) -> String:
	return describe(id) + ("\n" + L.t("item.quoted", { "text": flavor(id) }) if flavor(id) != "" else "")



static func describe(id: String) -> String:
	if Admin.new_ui() and ITEMS.get(id, {}).get("slot", "") == WEAPON:
		return describe_weapon(id)
	if Admin.new_ui() and ITEMS.get(id, {}).get("slot", "") == ARMOR:
		return describe_armor(id)
	var item: Dictionary = ITEMS[id]
	var kind:= L.t("item.describe.kind", { "grade": Grades.grade_name(Grades.of_item(id)), "slot": slot_name(item["slot"]) })
	return L.t("item.describe.line", { "kind": kind, "effects": L.t("item.sep.list").join(effects(id, false)) }) + ("\n" + drawback_text(id) if drawback_text(id) != "" else "")



# 説明の1つ：技は名前だけ「技【身代わり】」、（★で伸びる）（★で増減）は消す
static func _short_line(id: String, line: String) -> String:
	var item: Dictionary = ITEMS[id]
	if item.has("skill") and line == L.t("item.fx.skill", { "text": skill_text(id) }):
		return L.t("item.short2.skill", { "name": L.t(item["skill"]["name"]) })
	return line.replace(L.t("item.skill.scaled"), "").replace(L.t("item.scaled_short"), "")


# 鎧の説明（短く）：格・「中の鎧は、〜の系統だけ」を消し、装甲を先頭に。悪い点は同じ行に
static func describe_armor(id: String) -> String:
	var parts: PackedStringArray = []
	var drop: String = weight_block_text(id) if weight(id) != "" and weight(id) != LIGHT else "~"
	for line in effects(id, false):
		if line == L.t("item.fx.weight", { "w": weight_name(id), "who": weight_block_text(id) }) or line == drop:
			continue
		if line == L.t("item.fx.armor", { "n": ITEMS[id].get("armor", 0) }):
			line = L.t("item.short2.armor", { "n": ITEMS[id].get("armor", 0) })
		parts.append(_short_line(id, line))
	var text: String = L.t("item.sep.list").join(parts)
	if ITEMS[id].has("drawback"):
		text += L.t("item.sep.list") + L.t("item.short2.drawback", { "text": L.t(ITEMS[id]["drawback"]) })
	if weight(id) != "" and weight(id) != LIGHT and not party_can_wear(id):
		text += "\n" + weight_block_text(id)
	return text


# 武器の説明（短く）：先頭に「【斧】 ダメージ ＋1」。格・得意・系統だけが持てる・（★で伸びる）は出さない
static func describe_weapon(id: String) -> String:
	var item: Dictionary = ITEMS[id]
	var kind_id: String = item.get("kind", "")
	var head: String = ""
	if KIND_NAMES.has(kind_id):
		if kind_id == "shield" and item.has("block"):
			head = L.t("item.short2.block", { "kind": kind_name(kind_id), "n": item["block"] })
		elif item.get("damage", 0) > 0:
			head = L.t("item.short2.damage", { "kind": kind_name(kind_id), "n": item["damage"] })
	var drop: Array = [L.t("item.fx.special"), wield_block_text(id)]
	if item.get("damage", 0) > 0 and KIND_NAMES.has(kind_id):
		drop.append(L.t("item.fx.kind_damage", { "kind": kind_name(kind_id), "n": item["damage"] }))
	if item.has("block"):
		drop.append(L.t("item.fx.shield_block" if kind_id == "shield" else "item.fx.block", { "n": item["block"] }))
	if KIND_SPECIALTY and KIND_TEXTS.has(kind_id):
		drop.append(L.t(KIND_TEXTS[kind_id], { "n": KIND_BONUS }))
	var blade_lines: PackedStringArray = CursedBlade.detail_lines(id) if CursedBlade.is_blade(id) else PackedStringArray()
	var rest: PackedStringArray = []
	if CursedBlade.is_blade(id):
		var at: int = CursedBlade.stage_of_id(id)
		rest.append(L.t("item.short2.curse", { "n": at, "stage": CursedBlade.stage_name(at), "drain": int(CursedBlade.STAGES[at - 1]["drain"]) }))
	for line in effects(id, false):
		if line in drop or line in blade_lines and not line.begins_with(L.t("blade.perk.demon").get_slice(":", 0)):
			continue
		rest.append(_short_line(id, line))
	if head == "" and not rest.is_empty():
		head = rest[0]
		rest.remove_at(0)
	var text: String = head
	if not rest.is_empty():
		text += "\n" + L.t("item.sep.list").join(rest)
	if not party_can_wear(id):
		text += "\n" + L.t("item.wield.party_none")
	return text + ("\n" + drawback_text(id) if drawback_text(id) != "" else "")


static func effects(id: String, with_drawback: bool = true) -> PackedStringArray:
	var item: Dictionary = ITEMS[id]
	var parts: PackedStringArray = []

	if CursedBlade.is_blade(id):
		parts.append_array(CursedBlade.detail_lines(id))


	var kind_id: String = item.get("kind", "")
	if item.get("damage", 0) > 0:
		if KIND_NAMES.has(kind_id):
			parts.append(L.t("item.fx.kind_damage", { "kind": kind_name(kind_id), "n": item["damage"] }))
		else:
			parts.append(L.t("item.fx.damage", { "n": item["damage"] }))
	if item.has("block"):
		parts.append(L.t("item.fx.shield_block" if kind_id == "shield" else "item.fx.block", { "n": item["block"] }))
	if KIND_SPECIALTY and KIND_TEXTS.has(kind_id) and item.get("slot", "") == WEAPON:
		parts.append(L.t(KIND_TEXTS[kind_id], { "n": KIND_BONUS }))
	if kind_id == SPECIAL:
		parts.append(L.t("item.fx.special"))
	if item.has("bonus_damage"):
		parts.append(L.t("item.fx.bonus_damage", { "n": item["bonus_damage"] }))
	var every: bool = item.get("every_hit", false)
	if item.has("poison_on_hit"):
		parts.append(L.t("item.fx.poison_each_hit", { "n": item["poison_on_hit"] }) if every else L.t("item.fx.poison_on_hit", { "n": item["poison_on_hit"] }) + L.t(ONCE_NOTE))
	if item.has("guard_on_hit"):
		parts.append(L.t("item.fx.guard_each_hit", { "n": item["guard_on_hit"] }) if every else L.t("item.fx.guard_on_hit", { "n": item["guard_on_hit"] }) + L.t(ONCE_NOTE))
	if item.has("armor"):
		parts.append(L.t("item.fx.armor", { "n": item["armor"] }))

	if weight(id) != "" and weight(id) != LIGHT:
		parts.append(L.t("item.fx.weight", { "w": weight_name(id), "who": weight_block_text(id) }))
	if wield_line(id) != "":
		parts.append(wield_block_text(id))
	elif item.get("anyone", false):
		parts.append(L.t("item.wield.anyone"))
	if item.get("sturdy", 0) > 0:
		parts.append(L.t("item.fx.sturdy", { "n": item["sturdy"] }))

	if item.get("fatigue", 0) > 0 and not item.has("drawback"):
		parts.append(L.tn("item.fx.fatigue", item["fatigue"]))
	for status_id in item.get("immune", []):
		parts.append(L.t("item.fx.immune", { "status": Status.display_name(status_id) }))
	for status_id in item.get("start_statuses", {}):
		parts.append(L.t("item.fx.start_status", { "status": Status.display_name(status_id), "n": item["start_statuses"][status_id] }))
	for status_id in item.get("turn_statuses", {}):
		parts.append(L.t("item.fx.turn_status", { "status": Status.display_name(status_id), "n": item["turn_statuses"][status_id] }))

	for status_id in item.get("first_turn_statuses", {}):
		parts.append(L.t("item.fx.first_turn_status", { "status": Status.display_name(status_id), "n": item["first_turn_statuses"][status_id] }))

	for status_id in item.get("other_turn_statuses", {}):
		parts.append(L.t("item.fx.other_turn_status", { "status": Status.display_name(status_id), "n": item["other_turn_statuses"][status_id] }))

	if item.has("lone_damage"):
		parts.append(L.t("item.fx.lone_damage", { "n": item["lone_damage"] }))
	if item.has("kill_energy"):
		parts.append(L.t("item.fx.kill_energy", { "n": item["kill_energy"] }))
	if item.has("reach_bonus"):
		parts.append(L.t("item.fx.reach", { "n": item["reach_bonus"] }))
	if item.has("start_block_all"):
		parts.append(L.t("item.fx.start_block_all", { "n": item["start_block_all"] }))
	if item.get("pierce_all", 0) > 0:
		parts.append(L.t("item.fx.pierce_all"))
	elif item.get("ignore_sturdy", 0) > 0:
		parts.append(L.t("item.fx.ignore_sturdy"))
	if item.get("keep_block", 0) > 0:
		parts.append(L.t("item.fx.keep_block"))
	if item.has("skill"):
		parts.append(L.t("item.fx.skill", { "text": skill_text(id) }))

	parts.append_array(armor_effects(id))

	if cond_line(id) != "":
		parts.append(cond_line(id))
	if item.has("perk_text"):
		parts.append(perk_line(id))

	if item.has("line_text"):
		parts.append(once_mark(id, L.t(item["line_text"])))
	if item.has("drawback") and with_drawback:
		parts.append(drawback_text(id))
	return parts



static func armor_effects(id: String) -> PackedStringArray:
	var item: Dictionary = ITEMS[id]
	var parts: PackedStringArray = []
	if item.has("poison_resist"):
		parts.append(L.t("item.armor.poison_resist", { "n": item["poison_resist"] }))
	if item.has("turn_poison_cut"):
		parts.append(L.t("item.armor.turn_poison_cut", { "n": item["turn_poison_cut"] }))
	if item.has("shatter_block_all"):
		parts.append(L.t("item.armor.shatter_block_all", { "n": item["shatter_block_all"] }))
	if item.has("shatter_strength"):
		parts.append(L.t("item.armor.shatter_strength", { "n": item["shatter_strength"] }))
	if item.has("shatter_retreat"):
		parts.append(L.t("item.armor.shatter_retreat", { "n": item["shatter_retreat"] }))
	if item.has("shatter_weak_all"):
		parts.append(L.t("item.armor.shatter_weak_all", { "n": item["shatter_weak_all"] }))
	if item.has("turn_armor_regen"):
		parts.append(L.t("item.armor.turn_armor_regen", { "n": item["turn_armor_regen"] }))
	if item.has("block_card_armor"):
		parts.append(L.t("item.armor.block_card_armor_twice" if int(item.get("per_turn", 1)) == 2 else "item.armor.block_card_armor", { "n": item["block_card_armor"] }))
	if item.has("kill_armor"):
		parts.append(L.t("item.armor.kill_armor", { "n": item["kill_armor"] }))
	if item.has("front_armor"):
		parts.append(L.t("item.armor.front_armor", { "n": item["front_armor"], "sturdy": item.get("front_sturdy", 0) }))
	if item.has("gear_rear_dodge"):
		parts.append(L.t("item.armor.rear_dodge", { "n": item["gear_rear_dodge"] }))

	if item.has("rear_block"):
		parts.append(L.t("item.armor.rear_block", { "n": item["rear_block"] }))
	if item.has("middle_block"):
		parts.append(L.t("item.armor.middle_block", { "n": item["middle_block"] }))
	if item.has("guard_share"):
		parts.append(L.t("item.armor.guard_share", { "part": _tenths(item["guard_share"]) }))
	if item.has("melee_cut"):
		parts.append(L.t("item.armor.melee_cut", { "part": _tenths(item["melee_cut"]) }))
	if item.has("ranged_cut"):
		parts.append(L.t("item.armor.ranged_cut", { "part": _tenths(item["ranged_cut"]) }))
	if item.get("no_break", 0) > 0:
		parts.append(L.t("item.armor.no_break"))
	if item.has("wounded_armor"):
		parts.append(L.t("item.armor.wounded_armor", { "n": item["wounded_armor"] }))
	if item.has("four_block"):
		parts.append(L.t("item.armor.four_block", { "n": item["four_block"] }))
	if item.has("combo_block"):
		parts.append(L.t("item.armor.combo_block", { "n": item["combo_block"] }) + L.t(ONCE_NOTE))
	if item.has("swap_block"):
		parts.append(L.t("item.armor.swap_block", { "n": item["swap_block"] }) + L.t(ONCE_NOTE))

	if item.has("start_block") and not item.has("perk_text"):
		parts.append(L.t("item.armor.start_block", { "n": item["start_block"] }))
	if item.has("snow_armor"):
		parts.append(L.t("item.armor.snow_armor", { "n": item["snow_armor"] }))
	if item.has("repair_half"):
		parts.append(L.t("item.armor.repair_half"))
	if item.has("daze_ward"):
		parts.append(L.t("item.armor.daze_ward"))
	if item.has("ranged_flat"):
		parts.append(L.t("item.armor.ranged_flat", { "n": item["ranged_flat"] }))
	if item.has("four_armor"):
		parts.append(L.t("item.armor.four_armor", { "n": item["four_armor"] }))
	if item.has("half_armor_block"):
		parts.append(L.t("item.armor.half_armor_block", { "n": item["half_armor_block"] }))
	if item.has("heal_percent"):
		parts.append(L.t("item.armor.heal_percent", { "times": ("%.1f" % (item["heal_percent"] / 100.0)).trim_suffix(".0") }))
	return parts




const ONCE_NOTE:= "item.once_note"


const ONCE_STATS:= ["poison_on_hit", "guard_on_hit", "swap_block", "combo_block", "block_card_armor", "kill_armor", "four_neighbor_block",
	"lifesteal_percent", "kill_gold", "gamble_gold", "kill_gold_chance", "elite_fame", "flee_strike", "kill_energy",

	"arrow_poison", "bleed_on_hit", "move_draw", "behind_draw",

	"break_draw", "front_knock",

	"kill_gold_flat", "hidden_bind", "behind_kill_hide"]




static func once_mark(id: String, text: String) -> String:
	if id == "" or text.contains(L.t("item.once_word")) or ITEMS[id].get("every_hit", false) or not ONCE_STATS.any(func(key): return ITEMS[id].has(key)):
		return text
	return text + L.t(ONCE_NOTE)



static func perk_line(id: String) -> String:
	return once_mark(id, L.t(ITEMS[id].get("perk_text", "")))



static func _tenths(percent: int) -> String:
	return L.t("item.tenths", { "n": percent / 10, "p": percent }) if percent % 10 == 0 else L.t("item.percent", { "p": percent })



static func reach_cut(id: String, ranged: bool) -> int:
	return stat(id, "ranged_cut" if ranged else "melee_cut")



static func drawback_text(id: String) -> String:
	return L.t("item.drawback", { "text": L.t(ITEMS[id]["drawback"]) }) if id != "" and ITEMS[id].has("drawback") else ""



static func roll_one(tier: int, fine_chance: int) -> String:
	var quality:= COMMON
	if tier > 1 and randi() % 100 < fine_chance:
		quality = FINE
	var candidates:= []
	for id in ITEMS:
		if ITEMS[id]["quality"] == quality and not ITEMS[id].get("unique", false) and not line_closed(id) and circulates(id):
			candidates.append(id)
	return candidates.pick_random()




static func roll_shop(tier: int, late: bool = false) -> Array:
	var shop:= []
	while shop.size() < SHOP_SIZE:
		var id:= roll_one(tier, FINE_CHANCE)
		if id not in shop:
			shop.append(id)
	if relic_shows_up(late) and roll_relic() != "":
		shop[SHOP_SIZE - 1] = roll_relic()
	return shop



static func roll_weapon(line: String, tier: int) -> String:
	var quality:= COMMON
	if tier > 1 and randi() % 100 < FINE_CHANCE:
		quality = FINE
	var candidates:= []
	for id in ITEMS:
		var item: Dictionary = ITEMS[id]
		if item["slot"] == WEAPON and item["line"] == line and item["quality"] == quality and not line_closed(id) and not item.get("no_enemy", false) and circulates(id):
			candidates.append(id)

	if candidates.is_empty():
		var kind: String = HitSounds.LINE_WEAPONS.get(line, "")
		for id in ITEMS:
			if ITEMS[id]["slot"] == WEAPON and ITEMS[id]["quality"] == quality and (kind == "" or ITEMS[id].get("kind", "") == kind) and not line_closed(id) and not ITEMS[id].get("no_enemy", false) and circulates(id):
				candidates.append(id)
	if candidates.is_empty():
		for id in ITEMS:
			if ITEMS[id]["slot"] == WEAPON and ITEMS[id]["quality"] == quality and not line_closed(id) and not ITEMS[id].get("no_enemy", false) and circulates(id):
				candidates.append(id)
	return candidates.pick_random()




static func roll_wish(wish: Dictionary) -> String:
	var quality: int = { "common": COMMON, "fine": FINE, "rare": RELIC }.get(wish.get("quality", "common"), COMMON)
	var candidates: Array = ITEMS.keys().filter(func(id):
		var item: Dictionary = ITEMS[id]
		if item.get("unique", false) or item["quality"] != quality or line_closed(id) or item.get("no_enemy", false) or not circulates(id):
			return false
		if quality == RELIC and id not in Records.unlocked_relics():
			return false
		if wish.get("slot", "") == ARMOR:
			return item["slot"] == ARMOR
		if wish.has("kind"):
			return item["slot"] == WEAPON and item.get("kind", "") == wish["kind"]
		return true)
	if candidates.is_empty() and quality == RELIC:
		var lower:= wish.duplicate()
		lower["quality"] = "fine"
		return roll_wish(lower) if wish.has("kind") or wish.has("slot") else roll_quality(FINE)
	return candidates.pick_random() if not candidates.is_empty() else ""




static func roll_slot(slot: String, tier: int, for_enemy: bool = false) -> String:
	var quality:= COMMON
	if tier > 1 and randi() % 100 < FINE_CHANCE:
		quality = FINE
	var candidates:= []
	for id in ITEMS:
		if ITEMS[id]["slot"] == slot and ITEMS[id]["quality"] == quality and not ITEMS[id].get("unique", false) and not line_closed(id) and circulates(id) \
		and not (for_enemy and ITEMS[id].get("no_enemy", false)):
			candidates.append(id)
	return candidates.pick_random()



static func roll_quality(quality: int) -> String:
	var candidates:= []
	for id in ITEMS:
		if ITEMS[id]["quality"] == quality and not ITEMS[id].get("unique", false) and not line_closed(id) and circulates(id):
			candidates.append(id)
	return candidates.pick_random()





static func plain_provision(id: String) -> bool:
	var info: Dictionary = ITEMS[id]
	return info["quality"] in [COMMON, FINE] and not info.has("added") and not info.has("drawback") \
		and not info.get("unique", false) and not info.get("old", false) and not info.has("opens_with") \
		and not info.has("skill") and not info.has("gear_cond") and not info.has("perk_text") and (circulates(id) or retired(id)) and not line_closed(id)




static func roll_provision(quality: int, party: Array = []) -> String:
	var candidates:= ITEMS.keys().filter(func(id): return ITEMS[id]["quality"] == quality and plain_provision(id))
	var usable:= candidates.filter(func(id): return party.any(func(merc): return merc is Merc and merc.can_equip(id)))
	return usable.pick_random() if not usable.is_empty() else candidates.pick_random()



static func skill(id: String) -> Dictionary:
	if id == "" or (CursedBlade.is_blade(id) and CursedBlade.sealed()):
		return {}
	return ITEMS[id].get("skill", {})



# カーソルを合わせたときの短い説明：技の名前と（）の補足を外して、効果だけ
# foe：相手の団（賭け試合・友人戦）が使うときの説明（効き方がちがう技がある）
static func skill_brief(id: String, foe: bool = false) -> String:
	var info:= skill(id)
	if info.is_empty():
		return ""
	var text:= skill_text(id, foe).trim_prefix(L.t(info["name"]) + ": ").trim_prefix(L.t(info["name"]) + ":")
	# （）の補足は消すが、数字の入ったもの（「HP 32」「3回」など）は残す
	var paren:= RegEx.create_from_string("（[^（）]*）|\\s*\\([^()]*\\)")
	var digit:= RegEx.create_from_string("[0-9０-９]")
	for _i in 3:
		var found:= paren.search_all(text)
		for i in range(found.size() - 1, -1, -1):
			var m: RegExMatch = found[i]
			if digit.search(m.get_string()) == null:
				text = text.substr(0, m.get_start()) + text.substr(m.get_end())
	return text.strip_edges()


static func skill_text(id: String, foe: bool = false) -> String:
	var info:= skill(id)
	if info.is_empty():
		return ""
	var parts: PackedStringArray = []
	var whom: String = L.t({ "front": "item.skill.whom.front", "any": "item.skill.whom.any", "all": "item.skill.whom.all", "front2": "item.skill.whom.front2" }.get(info.get("target", ""), ""))
	if info.has("damage"):
		parts.append(L.t("item.skill.damage" if whom != "" else "item.skill.damage_plain", { "whom": whom, "n": info["damage"],
			"hits": L.t("item.skill.hits", { "n": info["hits"] }) if info.get("hits", 1) > 1 else "",
			"sturdy": L.t("item.skill.ignore_sturdy") if info.get("ignore_sturdy", false) else "" }))
	for status_id in info.get("enemy_statuses", {}):
		var status_args:= { "whom": whom, "status": Status.display_name(status_id), "n": info["enemy_statuses"][status_id] }
		parts.append(L.t("item.skill.status" if info.has("damage") or whom == "" else "item.skill.status_to", status_args))
	if info.has("block_self"):
		parts.append(L.t("item.skill.block_self", { "n": info["block_self"] }))
	if info.has("block_all"):
		parts.append(L.t("item.skill.block_all", { "n": info["block_all"] }))
	for status_id in info.get("self_statuses", {}):
		parts.append(L.t("item.skill.status", { "status": Status.display_name(status_id), "n": info["self_statuses"][status_id] }))
	for status_id in info.get("allies_statuses", {}):
		parts.append(L.t("item.skill.allies_status", { "status": Status.display_name(status_id), "n": info["allies_statuses"][status_id] }))
	if info.get("pull", false):
		parts.append(L.t("item.skill.pull"))

	for status_id in info.get("neighbor_statuses", {}):
		parts.append(L.t("item.skill.neighbor_status", { "status": Status.display_name(status_id), "n": info["neighbor_statuses"][status_id] }))
	if info.get("cleanse_all", false):
		parts.append(L.t("item.skill.cleanse_all"))
	if info.get("decoy", false):
		parts.append(L.t("item.skill.decoy"))
	if info.has("desperate"):
		parts.append(L.t("item.skill.desperate", { "n": info["desperate"][0], "else": info["desperate"][1] }))
	if info.get("reflect", false):
		parts.append(L.t("item.skill.reflect"))
	if info.has("draw"):
		parts.append(L.tn("item.skill.draw", info["draw"]))
	if info.get("flinch", false):
		# 相手の団が使うと、狙った傭兵を次のターン気絶させる
		parts.append(L.t("item.skill.flinch_foe" if foe else "item.skill.flinch"))

	if info.get("pierce", false):
		parts.append(L.t("item.skill.pierce"))
	if info.get("rush_front", false):
		parts.insert(0, L.t("item.skill.rush_front"))
	if info.has("rebuild_fence"):
		parts.append(L.t("item.skill.rebuild_fence", { "n": info["rebuild_fence"] }))
	if info.has("cleanse"):
		parts.append(L.t("item.skill.cleanse", { "statuses": L.t("item.sep.dot").join(PackedStringArray(info["cleanse"].map(func(one): return Status.display_name(one)))) }))
	if info.get("poison_double", false):
		parts.append(L.t("item.skill.poison_double"))

	if info.get("bare_plus", 0) > 0:
		parts.append(L.t("item.skill.bare_plus", { "n": info["bare_plus"] }))
	if info.get("break_double", false):
		parts.append(L.t("item.skill.break_double"))
	if info.get("halve_guard", false):
		parts.append(L.t("item.skill.halve_guard", { "whom": whom }))
	if info.get("scaled", false) and not parts.is_empty():
		parts[parts.size() - 1] += L.t("item.skill.scaled")

	if info.get("aim_double", false):
		parts.append(L.t("item.skill.aim_double"))
	if int(info.get("max_hp_percent_damage", 0)) > 0:
		parts.append(L.t("item.skill.max_hp_percent", { "n": _tenths_ja(int(info["max_hp_percent_damage"])) }))
	if int(info.get("execute_percent", 0)) > 0:
		parts.append(L.t("item.skill.execute_no_boss" if info.get("execute_no_boss", false) else "item.skill.execute", { "n": _tenths_ja(int(info["execute_percent"])) }))
	if info.get("armor_lock_turn", false):
		parts.append(L.t("item.skill.armor_lock"))
	if int(info.get("fallen_block_all", 0)) > 0:
		parts.append(L.t("item.skill.fallen_block_all", { "n": info["fallen_block_all"] }))
	if info.get("next_attack_double", false):
		parts.append(L.t("item.skill.next_double"))
	if info.has("low_hp_statuses"):
		var low_parts: PackedStringArray = []
		for status_id in info["low_hp_statuses"]:
			low_parts.append(L.t("item.skill.status", { "status": Status.display_name(status_id), "n": info["low_hp_statuses"][status_id] }))
		parts.append(L.t("item.skill.low_hp", { "statuses": L.t("item.sep.dot").join(low_parts), "n": info.get("else_block_self", 0) }))

	if info.has("fence"):

		if int(info.get("fence_count", 1)) > 1:
			parts.append(L.t("item.skill.fences", { "n": info["fence"], "count": info["fence_count"] }))
		else:
			parts.append(L.t("item.skill.fence", { "n": info["fence"] }))
	if info.get("siege_up", 0) > 0:
		parts.append(L.t("item.skill.siege_up"))

	if info.get("auto", false):
		return L.t("item.skill.line_auto", { "name": L.t(info["name"]), "text": L.t("item.sep.list").join(parts) })
	return L.t("item.skill.line", { "name": L.t(info["name"]), "text": L.t("item.sep.list").join(parts) })




static func _tenths_ja(percent: int) -> int:
	return percent / 10


static func skill_name(id: String) -> String:
	return L.t(skill(id).get("name", ""))



static func auto_skill(id: String) -> bool:
	return skill(id).get("auto", false)



static func skill_note(id: String) -> String:
	var info:= skill(id)
	if info.is_empty():
		return ""
	if info.get("auto", false):
		return L.t("item.skill.note_auto", { "name": L.t(info["name"]) })
	return L.t("item.skill.note", { "name": L.t(info["name"]) })



static func new_skill_notes(before: Array) -> PackedStringArray:
	var left: Array = before.duplicate()
	var lines: PackedStringArray = []
	for id in Run.stash:
		if id in left:
			left.erase(id)
		elif skill_note(id) != "":
			lines.append(L.t("item.skill.new_note", { "item": item_name(id), "note": skill_note(id) }))
	return lines




const RELIC_FIRST_BATTLE:= 7
const RELIC_CHANCE:= 20



static func roll_relic(line: String = "") -> String:

	var unlocked: Array = Records.unlocked_relics().filter(func(id): return ITEMS.has(id) and not retired(id) and not line_closed(id))
	var matching:= unlocked.filter(func(id): return ITEMS[id].get("line", "") == line)
	if not matching.is_empty():
		return matching.pick_random()
	return unlocked.pick_random() if not unlocked.is_empty() else ""



static func roll_mid_loot() -> String:
	var relic:= roll_relic()
	return relic if relic != "" else roll_quality(FINE)



static func relic_shows_up(late: bool) -> bool:
	return late and randi() % 100 < RELIC_CHANCE



static func masterworks() -> Array:


	return ITEMS.keys().filter(func(id): return ITEMS[id]["quality"] == MASTERWORK and not ITEMS[id].get("old", false) and not ITEMS[id].get("unique", false) and not is_barrow(id) and not line_closed(id) and not retired(id))



static func roll_unheld_masterwork(party: Array, avoid: Array = []) -> String:
	var held: Array = Run.stash.duplicate()
	for merc in party:
		if merc != null:
			held.append_array(merc.gear())
	var pool: Array = masterworks().filter(func(id): return id not in held)
	var fresh: Array = pool.filter(func(id): return id not in avoid)
	if not fresh.is_empty():
		pool = fresh
	return pool.pick_random() if not pool.is_empty() else ""




static func old_gear() -> Array:
	return []



static func old_items() -> Array:
	return ITEMS.keys().filter(func(id): return ITEMS[id].get("old", false))





const BARROW_FINE_CHANCE:= 30
const BARROW_ENEMY_CHANCE:= 50

const BARROW_GROUP:= "塚の品"



static func is_barrow(id: String) -> bool:
	return ITEMS.get(id, {}).get("barrow", false)



static func bound(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id].get("unique", false)



static func keystone_only(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id].get("keystone_only", false)



static func circulates(id: String) -> bool:
	return not is_barrow(id) and not ITEMS.get(id, {}).get("old", false) and not ITEMS.get(id, {}).get("event", false) and not retired(id)




static func retired(id: String) -> bool:
	return int(ITEMS.get(id, {}).get("retired", 0)) > 0



static func barrow_items() -> Array:
	return ITEMS.keys().filter(func(id): return is_barrow(id))



static func is_barrow_rare(id: String) -> bool:
	return ITEMS.get(id, {}).get("barrow_rare", false)



static func roll_barrow(for_enemy: bool = false) -> String:
	var quality:= FINE if randi() % 100 < BARROW_FINE_CHANCE else COMMON
	var common_pool: Array = barrow_items().filter(func(id): return not is_barrow_rare(id) and not line_closed(id))
	var pool: Array = common_pool.filter(func(id): return ITEMS[id]["quality"] == quality and not (for_enemy and (ITEMS[id].get("no_enemy", false) or ITEMS[id]["slot"] != WEAPON)))
	if pool.is_empty():
		pool = common_pool.filter(func(id): return not (for_enemy and (ITEMS[id].get("no_enemy", false) or ITEMS[id]["slot"] != WEAPON)))
	return pool.pick_random()






static func forged(id: String) -> String:
	if not ITEMS.has(id):
		return ""
	var item: Dictionary = ITEMS[id]
	if item.get("unique", false) or item.get("old", false):
		return ""
	var grade:= Grades.of_item(id)
	var next_grade: String = { Grades.COMMON: Grades.GOOD, Grades.GOOD: Grades.FINE, Grades.FINE: Grades.RARE, Grades.RARE: Grades.MASTER }.get(grade, "")
	if next_grade == "":
		return ""
	var pool: Array = ITEMS.keys().filter(func(other):
		var info: Dictionary = ITEMS[other]
		return Grades.of_item(other) == next_grade and info["slot"] == item["slot"] and not info.get("unique", false) and not info.get("old", false) \
		and not is_barrow(other) and not line_closed(other) and not info.has("drawback"))
	if pool.is_empty():
		return ""
	var same_kind: Array = pool.filter(func(other): return ITEMS[other].get("kind", "") == item.get("kind", ""))
	if not same_kind.is_empty():
		pool = same_kind
	if next_grade == Grades.RARE:
		var opened: Array = pool.filter(func(other): return other in Records.unlocked_relics())
		if not opened.is_empty():
			pool = opened
	return pool.pick_random()





const GEAR_COND_WORDS:= {
	"combo": ["item.cond.combo.0", "item.cond.combo.1"], "moved": ["item.cond.moved.0", "item.cond.moved.1"], "five": ["item.cond.five.0", "item.cond.five.1"],
	"weak": ["item.cond.weak.0", "item.cond.weak.1"], "hidden": ["item.cond.hidden.0", "item.cond.hidden.1"],
	"wounded": ["item.cond.wounded.0", "item.cond.wounded.1"], "flinched": ["item.cond.flinched.0", "item.cond.flinched.1"], "poison": ["item.cond.poison.0", "item.cond.poison.1"],
	"behind": ["item.cond.behind.0", "item.cond.behind.1"], "beast": ["item.cond.beast.0", "item.cond.beast.1"], "armored": ["item.cond.armored.0", "item.cond.armored.1"],
	"winding": ["item.cond.winding.0", "item.cond.winding.1"], "first_turn": ["item.cond.first_turn.0", "item.cond.first_turn.1"], "full_hp": ["item.cond.full_hp.0", "item.cond.full_hp.1"],
	"block": ["item.cond.block.0", "item.cond.block.1"],

	"fallen": ["item.cond.fallen.0", "item.cond.fallen.1"],

	"own_moved": ["item.cond.own_moved.0", "item.cond.own_moved.1"],

	"charged": ["item.cond.charged.0", "item.cond.charged.1"], "rearmost": ["item.cond.rearmost.0", "item.cond.rearmost.1"],
}

const GEAR_TARGET_CONDS:= ["moved", "weak", "poison", "flinched", "winding", "beast", "armored", "full_hp", "own_moved", "rearmost"]



static func cond_line(id: String) -> String:
	if id == "" or not ITEMS.get(id, {}).has("gear_cond"):
		return ""
	var item: Dictionary = ITEMS[id]
	return L.t("item.cond_line", { "cond": L.t(GEAR_COND_WORDS[item["gear_cond"]][0]), "n": item.get("cond_damage", 0) })



static func party_stat(key: String, party: Array = []) -> int:
	var best:= 0
	for merc in (party if not party.is_empty() else Battle.party):
		if merc != null and not merc.is_dead():
			best = maxi(best, merc.gear_stat(key))
	return best



static func party_holder(key: String, party: Array = []) -> Merc:
	for merc in (party if not party.is_empty() else Battle.party):
		if merc != null and not merc.is_dead() and merc.gear_stat(key) != 0:
			return merc
	return null



static func grade_up(id: String) -> String:
	if not ITEMS.has(id):
		return ""
	var item: Dictionary = ITEMS[id]
	var next: int = { COMMON: FINE, FINE: RELIC }.get(item["quality"], -1)
	if next < 0:
		return ""
	var pool: Array = ITEMS.keys().filter(func(other):
		var info: Dictionary = ITEMS[other]
		if info["quality"] != next or info["slot"] != item["slot"] or info.get("unique", false) or line_closed(other) or info.get("old", false) or not circulates(other):
			return false
		if next == RELIC and other not in Records.unlocked_relics():
			return false
		return item["slot"] == ARMOR or info.get("kind", "") == item.get("kind", ""))
	return pool.pick_random() if not pool.is_empty() else ""
