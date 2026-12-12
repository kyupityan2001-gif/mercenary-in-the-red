class_name EnemyFlavor
extends RefCounted





const TEXTS:= {

	"conscript": "enemy_flavor.texts.conscript",
	"slinger": "enemy_flavor.texts.slinger",
	"porter": "enemy_flavor.texts.porter",
	"messenger": "enemy_flavor.texts.messenger",
	"squire": "enemy_flavor.texts.squire",
	"mounted_scout": "enemy_flavor.texts.mounted_scout",
	"field_captain": "enemy_flavor.texts.field_captain",
	"rival_captain": "enemy_flavor.texts.rival_captain",
	"bandit_lookout": "enemy_flavor.texts.bandit_lookout",
	"lackey": "enemy_flavor.texts.lackey",
	"dog_handler": "enemy_flavor.texts.dog_handler",
	"trapper": "enemy_flavor.texts.trapper",
	"poison_blade": "enemy_flavor.texts.poison_blade",
	"machete": "enemy_flavor.texts.machete",
	"bouncer": "enemy_flavor.texts.bouncer",
	"noble_bandit": "enemy_flavor.texts.noble_bandit",
	"wild_dog": "enemy_flavor.texts.wild_dog",
	"raven": "enemy_flavor.texts.raven",
	"badger": "enemy_flavor.texts.badger",
	"lynx": "enemy_flavor.texts.lynx",
	"giant_toad": "enemy_flavor.texts.giant_toad",
	"sow": "enemy_flavor.texts.sow",
	"white_wolf": "enemy_flavor.texts.white_wolf",
	"old_wolf": "enemy_flavor.texts.old_wolf",
	"young_rower": "enemy_flavor.texts.young_rower",
	"net_thrower": "enemy_flavor.texts.net_thrower",
	"goblin_firestarter": "enemy_flavor.texts.goblin_firestarter",
	"young_orc": "enemy_flavor.texts.young_orc",
	"grave_dog": "enemy_flavor.texts.grave_dog",
	"hanged_ghost": "enemy_flavor.texts.hanged_ghost",
	"singer_girl": "enemy_flavor.texts.singer_girl",
	"offering_bearer": "enemy_flavor.texts.offering_bearer",

	"peasant": "enemy_flavor.texts.peasant",
	"watchman": "enemy_flavor.texts.watchman",
	"hunter": "enemy_flavor.texts.hunter",
	"shieldbearer": "enemy_flavor.texts.shieldbearer",
	"militia": "enemy_flavor.texts.militia",
	"ranger": "enemy_flavor.texts.ranger",
	"footman": "enemy_flavor.texts.footman",
	"spearman": "enemy_flavor.texts.spearman",
	"archer": "enemy_flavor.texts.archer",
	"man_at_arms": "enemy_flavor.texts.man_at_arms",
	"halberdier": "enemy_flavor.texts.halberdier",
	"crossbowman": "enemy_flavor.texts.crossbowman",
	"knight": "enemy_flavor.texts.knight",
	"guard": "enemy_flavor.texts.guard",
	"marksman": "enemy_flavor.texts.marksman",
	"plate_knight": "enemy_flavor.texts.plate_knight",
	"army_smith": "enemy_flavor.texts.army_smith",
	"siege_bowman": "enemy_flavor.texts.siege_bowman",


	"thug": "enemy_flavor.texts.thug",
	"thief": "enemy_flavor.texts.thief",
	"brigand": "enemy_flavor.texts.brigand",
	"poacher": "enemy_flavor.texts.poacher",
	"bandit_chief": "enemy_flavor.texts.bandit_chief",
	"debt_collector": "enemy_flavor.texts.debt_collector",
	"albrecht": "enemy_flavor.texts.albrecht",
	"deserter": "enemy_flavor.texts.deserter",
	"robber_knight": "enemy_flavor.texts.robber_knight",


	"raider": "enemy_flavor.texts.raider",
	"shield_warrior": "enemy_flavor.texts.shield_warrior",
	"axe_thrower": "enemy_flavor.texts.axe_thrower",
	"bearskin": "enemy_flavor.texts.bearskin",
	"skald": "enemy_flavor.texts.skald",
	"horn_blower": "enemy_flavor.texts.horn_blower",
	"huscarl": "enemy_flavor.texts.huscarl",
	"jarl": "enemy_flavor.texts.jarl",


	"zealot": "enemy_flavor.texts.zealot",
	"flagellant": "enemy_flavor.texts.flagellant",
	"herb_woman": "enemy_flavor.texts.herb_woman",
	"altar_guard": "enemy_flavor.texts.altar_guard",
	"witch": "enemy_flavor.texts.witch",
	"high_priest": "enemy_flavor.texts.high_priest",


	"wolf": "enemy_flavor.texts.wolf",
	"boar": "enemy_flavor.texts.boar",
	"great_eagle": "enemy_flavor.texts.great_eagle",
	"giant_spider": "enemy_flavor.texts.giant_spider",
	"dire_wolf": "enemy_flavor.texts.dire_wolf",
	"bison": "enemy_flavor.texts.bison",
	"great_stag": "enemy_flavor.texts.great_stag",
	"resin_boar": "enemy_flavor.texts.resin_boar",
	"bear": "enemy_flavor.texts.bear",
	"man_eater": "enemy_flavor.texts.man_eater",


	"goblin": "enemy_flavor.texts.goblin",
	"goblin_archer": "enemy_flavor.texts.goblin_archer",
	"orc": "enemy_flavor.texts.orc",
	"scrap_orc": "enemy_flavor.texts.scrap_orc",
	"maul_orc": "enemy_flavor.texts.maul_orc",
	"orc_crusher": "enemy_flavor.texts.orc_crusher",
	"troll": "enemy_flavor.texts.troll",


	"rotting_corpse": "enemy_flavor.texts.rotting_corpse",
	"skeleton": "enemy_flavor.texts.skeleton",
	"skeleton_archer": "enemy_flavor.texts.skeleton_archer",
	"necromancer": "enemy_flavor.texts.necromancer",
	"wraith": "enemy_flavor.texts.wraith",
	"wailing_woman": "enemy_flavor.texts.wailing_woman",
	"rusted_armor": "enemy_flavor.texts.rusted_armor",
	"bone_heap": "enemy_flavor.texts.bone_heap",
	"barrow_warrior": "enemy_flavor.texts.barrow_warrior",
	"barrow_lord": "enemy_flavor.texts.barrow_lord",
	"vampire": "enemy_flavor.texts.vampire",


	"bb_scout": "enemy_flavor.texts.bb_scout",
	"bb_scout_chief": "enemy_flavor.texts.bb_scout_chief",
	"bb_soldier": "enemy_flavor.texts.bb_soldier",
	"bb_crossbow": "enemy_flavor.texts.bb_crossbow",
	"bb_veteran": "enemy_flavor.texts.bb_veteran",
	"bb_bannerman": "enemy_flavor.texts.bb_bannerman",
	"bb_captain": "enemy_flavor.texts.bb_captain",


	"gs_forest_wolf": "enemy_flavor.texts.gs_forest_wolf",
	"gs_wolf_master": "enemy_flavor.texts.gs_wolf_master",
	"gs_wolf_rider": "enemy_flavor.texts.gs_wolf_rider",
	"gs_berserker": "enemy_flavor.texts.gs_berserker",
	"gs_shaman": "enemy_flavor.texts.gs_shaman",
	"gs_warchief": "enemy_flavor.texts.gs_warchief",
	"gs_warlord": "enemy_flavor.texts.gs_warlord",


	"ud_dug_corpse": "enemy_flavor.texts.ud_dug_corpse",
	"ud_bell_ringer": "enemy_flavor.texts.ud_bell_ringer",
	"ud_corpse": "enemy_flavor.texts.ud_corpse",
	"ud_archer": "enemy_flavor.texts.ud_archer",
	"ud_headless": "enemy_flavor.texts.ud_headless",
	"ud_acolyte": "enemy_flavor.texts.ud_acolyte",
	"ud_king": "enemy_flavor.texts.ud_king",


	"dr_cultist": "enemy_flavor.texts.dr_cultist",
	"dr_priest": "enemy_flavor.texts.dr_priest",
	"dr_wyvern": "enemy_flavor.texts.dr_wyvern",
	"dr_head": "enemy_flavor.texts.dr_head",
	"dr_body": "enemy_flavor.texts.dr_body",
	"dr_tail": "enemy_flavor.texts.dr_tail",


	"kg_footman": "enemy_flavor.texts.kg_footman",
	"kg_pikeman": "enemy_flavor.texts.kg_pikeman",
	"kg_crossbow": "enemy_flavor.texts.kg_crossbow",
	"kg_knight": "enemy_flavor.texts.kg_knight",
	"kg_drummer": "enemy_flavor.texts.kg_drummer",
	"kg_bannerman": "enemy_flavor.texts.kg_bannerman",
	"kg_marshal": "enemy_flavor.texts.kg_marshal",

	"im_knight": "empire.flavor.im_knight.1", "im_black_knight": "empire.flavor.im_black_knight.1", "im_cuirassier": "empire.flavor.im_cuirassier.1",
	"im_arbalest": "empire.flavor.im_arbalest.1", "im_artificer": "empire.flavor.im_artificer.1", "im_eagle": "empire.flavor.im_eagle.1",
	"im_grandmaster": "empire.flavor.im_grandmaster.1",


	"sp_tail": "enemy_flavor.texts.sp_tail",
	"sp_heart": "enemy_flavor.texts.sp_heart",
	"sp_body": "enemy_flavor.texts.sp_body",
	"sp_neck": "enemy_flavor.texts.sp_neck",
	"sp_core": "enemy_flavor.texts.sp_core",
	"sp_head": "enemy_flavor.texts.sp_head",

	"quest_hostage": "enemy_flavor.texts.quest_hostage",
	"quest_pursuer": "enemy_flavor.texts.quest_pursuer",
	"egg_thief": "enemy_flavor.texts.egg_thief",
	"egg_drake": "enemy_flavor.texts.egg_drake",
	"duel_gottfried": "enemy_flavor.texts.duel_gottfried",
	"duel_roderich": "enemy_flavor.texts.duel_roderich",
	"bw_golden_corpse": "enemy_flavor.texts.bw_golden_corpse",
	"bw_martyr": "enemy_flavor.texts.bw_martyr",
	"ru_gatekeeper": "enemy_flavor.texts.ru_gatekeeper",
	"ru_stone_sentry": "enemy_flavor.texts.ru_stone_sentry",
	"ru_gear_ballista": "enemy_flavor.texts.ru_gear_ballista",

	"old_raven": "enemy_flavor.texts.old_raven",
	"young_bear": "enemy_flavor.texts.young_bear",
	"toad_lord": "enemy_flavor.texts.toad_lord",
	"lynx_leader": "enemy_flavor.texts.lynx_leader",
	"snow_eagle": "enemy_flavor.texts.snow_eagle",
}


const TEXTS_2:= {

	"peasant": "enemy_flavor.texts_2.peasant",
	"watchman": "enemy_flavor.texts_2.watchman",
	"hunter": "enemy_flavor.texts_2.hunter",
	"shieldbearer": "enemy_flavor.texts_2.shieldbearer",
	"militia": "enemy_flavor.texts_2.militia",
	"ranger": "enemy_flavor.texts_2.ranger",
	"footman": "enemy_flavor.texts_2.footman",
	"spearman": "enemy_flavor.texts_2.spearman",
	"archer": "enemy_flavor.texts_2.archer",
	"man_at_arms": "enemy_flavor.texts_2.man_at_arms",
	"halberdier": "enemy_flavor.texts_2.halberdier",
	"crossbowman": "enemy_flavor.texts_2.crossbowman",
	"knight": "enemy_flavor.texts_2.knight",
	"guard": "enemy_flavor.texts_2.guard",
	"marksman": "enemy_flavor.texts_2.marksman",
	"plate_knight": "enemy_flavor.texts_2.plate_knight",
	"army_smith": "enemy_flavor.texts_2.army_smith",
	"siege_bowman": "enemy_flavor.texts_2.siege_bowman",

	"thug": "enemy_flavor.texts_2.thug",
	"thief": "enemy_flavor.texts_2.thief",
	"brigand": "enemy_flavor.texts_2.brigand",
	"poacher": "enemy_flavor.texts_2.poacher",
	"bandit_chief": "enemy_flavor.texts_2.bandit_chief",
	"debt_collector": "enemy_flavor.texts_2.debt_collector",
	"albrecht": "enemy_flavor.texts_2.albrecht",
	"deserter": "enemy_flavor.texts_2.deserter",
	"robber_knight": "enemy_flavor.texts_2.robber_knight",

	"raider": "enemy_flavor.texts_2.raider",
	"shield_warrior": "enemy_flavor.texts_2.shield_warrior",
	"axe_thrower": "enemy_flavor.texts_2.axe_thrower",
	"bearskin": "enemy_flavor.texts_2.bearskin",
	"skald": "enemy_flavor.texts_2.skald",
	"horn_blower": "enemy_flavor.texts_2.horn_blower",
	"huscarl": "enemy_flavor.texts_2.huscarl",
	"jarl": "enemy_flavor.texts_2.jarl",

	"zealot": "enemy_flavor.texts_2.zealot",
	"flagellant": "enemy_flavor.texts_2.flagellant",
	"herb_woman": "enemy_flavor.texts_2.herb_woman",
	"altar_guard": "enemy_flavor.texts_2.altar_guard",
	"witch": "enemy_flavor.texts_2.witch",
	"high_priest": "enemy_flavor.texts_2.high_priest",

	"wolf": "enemy_flavor.texts_2.wolf",
	"boar": "enemy_flavor.texts_2.boar",
	"great_eagle": "enemy_flavor.texts_2.great_eagle",
	"giant_spider": "enemy_flavor.texts_2.giant_spider",
	"dire_wolf": "enemy_flavor.texts_2.dire_wolf",
	"bison": "enemy_flavor.texts_2.bison",
	"great_stag": "enemy_flavor.texts_2.great_stag",
	"resin_boar": "enemy_flavor.texts_2.resin_boar",
	"bear": "enemy_flavor.texts_2.bear",
	"man_eater": "enemy_flavor.texts_2.man_eater",

	"goblin": "enemy_flavor.texts_2.goblin",
	"goblin_archer": "enemy_flavor.texts_2.goblin_archer",
	"orc": "enemy_flavor.texts_2.orc",
	"scrap_orc": "enemy_flavor.texts_2.scrap_orc",
	"maul_orc": "enemy_flavor.texts_2.maul_orc",
	"orc_crusher": "enemy_flavor.texts_2.orc_crusher",
	"troll": "enemy_flavor.texts_2.troll",

	"rotting_corpse": "enemy_flavor.texts_2.rotting_corpse",
	"skeleton": "enemy_flavor.texts_2.skeleton",
	"skeleton_archer": "enemy_flavor.texts_2.skeleton_archer",
	"necromancer": "enemy_flavor.texts_2.necromancer",
	"wraith": "enemy_flavor.texts_2.wraith",
	"wailing_woman": "enemy_flavor.texts_2.wailing_woman",
	"rusted_armor": "enemy_flavor.texts_2.rusted_armor",
	"bone_heap": "enemy_flavor.texts_2.bone_heap",
	"barrow_warrior": "enemy_flavor.texts_2.barrow_warrior",
	"barrow_lord": "enemy_flavor.texts_2.barrow_lord",
	"vampire": "enemy_flavor.texts_2.vampire",

	"bb_scout": "enemy_flavor.texts_2.bb_scout",
	"bb_scout_chief": "enemy_flavor.texts_2.bb_scout_chief",
	"bb_soldier": "enemy_flavor.texts_2.bb_soldier",
	"bb_crossbow": "enemy_flavor.texts_2.bb_crossbow",
	"bb_veteran": "enemy_flavor.texts_2.bb_veteran",
	"bb_bannerman": "enemy_flavor.texts_2.bb_bannerman",
	"bb_captain": "enemy_flavor.texts_2.bb_captain",

	"gs_forest_wolf": "enemy_flavor.texts_2.gs_forest_wolf",
	"gs_wolf_master": "enemy_flavor.texts_2.gs_wolf_master",
	"gs_wolf_rider": "enemy_flavor.texts_2.gs_wolf_rider",
	"gs_berserker": "enemy_flavor.texts_2.gs_berserker",
	"gs_shaman": "enemy_flavor.texts_2.gs_shaman",
	"gs_warchief": "enemy_flavor.texts_2.gs_warchief",
	"gs_warlord": "enemy_flavor.texts_2.gs_warlord",

	"ud_dug_corpse": "enemy_flavor.texts_2.ud_dug_corpse",
	"ud_bell_ringer": "enemy_flavor.texts_2.ud_bell_ringer",
	"ud_corpse": "enemy_flavor.texts_2.ud_corpse",
	"ud_archer": "enemy_flavor.texts_2.ud_archer",
	"ud_headless": "enemy_flavor.texts_2.ud_headless",
	"ud_acolyte": "enemy_flavor.texts_2.ud_acolyte",
	"ud_king": "enemy_flavor.texts_2.ud_king",

	"dr_cultist": "enemy_flavor.texts_2.dr_cultist",
	"dr_priest": "enemy_flavor.texts_2.dr_priest",
	"dr_wyvern": "enemy_flavor.texts_2.dr_wyvern",
	"dr_head": "enemy_flavor.texts_2.dr_head",
	"dr_body": "enemy_flavor.texts_2.dr_body",
	"dr_tail": "enemy_flavor.texts_2.dr_tail",

	"kg_footman": "enemy_flavor.texts_2.kg_footman",
	"kg_pikeman": "enemy_flavor.texts_2.kg_pikeman",
	"kg_crossbow": "enemy_flavor.texts_2.kg_crossbow",
	"kg_knight": "enemy_flavor.texts_2.kg_knight",
	"kg_drummer": "enemy_flavor.texts_2.kg_drummer",
	"kg_bannerman": "enemy_flavor.texts_2.kg_bannerman",
	"kg_marshal": "enemy_flavor.texts_2.kg_marshal",
	"im_knight": "empire.flavor.im_knight.2", "im_black_knight": "empire.flavor.im_black_knight.2", "im_cuirassier": "empire.flavor.im_cuirassier.2",
	"im_arbalest": "empire.flavor.im_arbalest.2", "im_artificer": "empire.flavor.im_artificer.2", "im_eagle": "empire.flavor.im_eagle.2",
	"im_grandmaster": "empire.flavor.im_grandmaster.2",

	"sp_tail": "enemy_flavor.texts_2.sp_tail",
	"sp_heart": "enemy_flavor.texts_2.sp_heart",
	"sp_body": "enemy_flavor.texts_2.sp_body",
	"sp_neck": "enemy_flavor.texts_2.sp_neck",
	"sp_head": "enemy_flavor.texts_2.sp_head",
	"sp_core": "enemy_flavor.texts_2.sp_core",
	"quest_hostage": "enemy_flavor.texts_2.quest_hostage",
	"quest_pursuer": "enemy_flavor.texts_2.quest_pursuer",
	"egg_thief": "enemy_flavor.texts_2.egg_thief",
	"egg_drake": "enemy_flavor.texts_2.egg_drake",
	"duel_gottfried": "enemy_flavor.texts_2.duel_gottfried",
	"duel_roderich": "enemy_flavor.texts_2.duel_roderich",
	"bw_golden_corpse": "enemy_flavor.texts_2.bw_golden_corpse",
	"bw_martyr": "enemy_flavor.texts_2.bw_martyr",
	"ru_gatekeeper": "enemy_flavor.texts_2.ru_gatekeeper",
	"ru_stone_sentry": "enemy_flavor.texts_2.ru_stone_sentry",
	"ru_gear_ballista": "enemy_flavor.texts_2.ru_gear_ballista",

	"old_raven": "enemy_flavor.texts_2.old_raven",
	"young_bear": "enemy_flavor.texts_2.young_bear",
	"toad_lord": "enemy_flavor.texts_2.toad_lord",
	"lynx_leader": "enemy_flavor.texts_2.lynx_leader",
	"snow_eagle": "enemy_flavor.texts_2.snow_eagle",
}


const TEXTS_3:= {

	"peasant": "enemy_flavor.texts_3.peasant",
	"watchman": "enemy_flavor.texts_3.watchman",
	"hunter": "enemy_flavor.texts_3.hunter",
	"shieldbearer": "enemy_flavor.texts_3.shieldbearer",
	"militia": "enemy_flavor.texts_3.militia",
	"ranger": "enemy_flavor.texts_3.ranger",
	"footman": "enemy_flavor.texts_3.footman",
	"spearman": "enemy_flavor.texts_3.spearman",
	"archer": "enemy_flavor.texts_3.archer",
	"man_at_arms": "enemy_flavor.texts_3.man_at_arms",
	"halberdier": "enemy_flavor.texts_3.halberdier",
	"crossbowman": "enemy_flavor.texts_3.crossbowman",
	"knight": "enemy_flavor.texts_3.knight",
	"guard": "enemy_flavor.texts_3.guard",
	"marksman": "enemy_flavor.texts_3.marksman",
	"plate_knight": "enemy_flavor.texts_3.plate_knight",
	"army_smith": "enemy_flavor.texts_3.army_smith",
	"siege_bowman": "enemy_flavor.texts_3.siege_bowman",

	"thug": "enemy_flavor.texts_3.thug",
	"thief": "enemy_flavor.texts_3.thief",
	"brigand": "enemy_flavor.texts_3.brigand",
	"poacher": "enemy_flavor.texts_3.poacher",
	"bandit_chief": "enemy_flavor.texts_3.bandit_chief",
	"debt_collector": "enemy_flavor.texts_3.debt_collector",
	"albrecht": "enemy_flavor.texts_3.albrecht",
	"deserter": "enemy_flavor.texts_3.deserter",
	"robber_knight": "enemy_flavor.texts_3.robber_knight",

	"raider": "enemy_flavor.texts_3.raider",
	"shield_warrior": "enemy_flavor.texts_3.shield_warrior",
	"axe_thrower": "enemy_flavor.texts_3.axe_thrower",
	"bearskin": "enemy_flavor.texts_3.bearskin",
	"skald": "enemy_flavor.texts_3.skald",
	"horn_blower": "enemy_flavor.texts_3.horn_blower",
	"huscarl": "enemy_flavor.texts_3.huscarl",
	"jarl": "enemy_flavor.texts_3.jarl",

	"zealot": "enemy_flavor.texts_3.zealot",
	"flagellant": "enemy_flavor.texts_3.flagellant",
	"herb_woman": "enemy_flavor.texts_3.herb_woman",
	"altar_guard": "enemy_flavor.texts_3.altar_guard",
	"witch": "enemy_flavor.texts_3.witch",
	"high_priest": "enemy_flavor.texts_3.high_priest",

	"wolf": "enemy_flavor.texts_3.wolf",
	"boar": "enemy_flavor.texts_3.boar",
	"great_eagle": "enemy_flavor.texts_3.great_eagle",
	"giant_spider": "enemy_flavor.texts_3.giant_spider",
	"dire_wolf": "enemy_flavor.texts_3.dire_wolf",
	"bison": "enemy_flavor.texts_3.bison",
	"great_stag": "enemy_flavor.texts_3.great_stag",
	"resin_boar": "enemy_flavor.texts_3.resin_boar",
	"bear": "enemy_flavor.texts_3.bear",
	"man_eater": "enemy_flavor.texts_3.man_eater",

	"goblin": "enemy_flavor.texts_3.goblin",
	"goblin_archer": "enemy_flavor.texts_3.goblin_archer",
	"orc": "enemy_flavor.texts_3.orc",
	"scrap_orc": "enemy_flavor.texts_3.scrap_orc",
	"maul_orc": "enemy_flavor.texts_3.maul_orc",
	"orc_crusher": "enemy_flavor.texts_3.orc_crusher",
	"troll": "enemy_flavor.texts_3.troll",

	"rotting_corpse": "enemy_flavor.texts_3.rotting_corpse",
	"skeleton": "enemy_flavor.texts_3.skeleton",
	"skeleton_archer": "enemy_flavor.texts_3.skeleton_archer",
	"necromancer": "enemy_flavor.texts_3.necromancer",
	"wraith": "enemy_flavor.texts_3.wraith",
	"wailing_woman": "enemy_flavor.texts_3.wailing_woman",
	"rusted_armor": "enemy_flavor.texts_3.rusted_armor",
	"bone_heap": "enemy_flavor.texts_3.bone_heap",
	"barrow_warrior": "enemy_flavor.texts_3.barrow_warrior",
	"barrow_lord": "enemy_flavor.texts_3.barrow_lord",
	"vampire": "enemy_flavor.texts_3.vampire",

	"bb_scout": "enemy_flavor.texts_3.bb_scout",
	"bb_scout_chief": "enemy_flavor.texts_3.bb_scout_chief",
	"bb_soldier": "enemy_flavor.texts_3.bb_soldier",
	"bb_crossbow": "enemy_flavor.texts_3.bb_crossbow",
	"bb_veteran": "enemy_flavor.texts_3.bb_veteran",
	"bb_bannerman": "enemy_flavor.texts_3.bb_bannerman",
	"bb_captain": "enemy_flavor.texts_3.bb_captain",

	"gs_forest_wolf": "enemy_flavor.texts_3.gs_forest_wolf",
	"gs_wolf_master": "enemy_flavor.texts_3.gs_wolf_master",
	"gs_wolf_rider": "enemy_flavor.texts_3.gs_wolf_rider",
	"gs_berserker": "enemy_flavor.texts_3.gs_berserker",
	"gs_shaman": "enemy_flavor.texts_3.gs_shaman",
	"gs_warchief": "enemy_flavor.texts_3.gs_warchief",
	"gs_warlord": "enemy_flavor.texts_3.gs_warlord",

	"ud_dug_corpse": "enemy_flavor.texts_3.ud_dug_corpse",
	"ud_bell_ringer": "enemy_flavor.texts_3.ud_bell_ringer",
	"ud_corpse": "enemy_flavor.texts_3.ud_corpse",
	"ud_archer": "enemy_flavor.texts_3.ud_archer",
	"ud_headless": "enemy_flavor.texts_3.ud_headless",
	"ud_acolyte": "enemy_flavor.texts_3.ud_acolyte",
	"ud_king": "enemy_flavor.texts_3.ud_king",

	"dr_cultist": "enemy_flavor.texts_3.dr_cultist",
	"dr_priest": "enemy_flavor.texts_3.dr_priest",
	"dr_wyvern": "enemy_flavor.texts_3.dr_wyvern",
	"dr_head": "enemy_flavor.texts_3.dr_head",
	"dr_body": "enemy_flavor.texts_3.dr_body",
	"dr_tail": "enemy_flavor.texts_3.dr_tail",

	"kg_footman": "enemy_flavor.texts_3.kg_footman",
	"kg_pikeman": "enemy_flavor.texts_3.kg_pikeman",
	"kg_crossbow": "enemy_flavor.texts_3.kg_crossbow",
	"kg_knight": "enemy_flavor.texts_3.kg_knight",
	"kg_drummer": "enemy_flavor.texts_3.kg_drummer",
	"kg_bannerman": "enemy_flavor.texts_3.kg_bannerman",
	"kg_marshal": "enemy_flavor.texts_3.kg_marshal",
	"im_knight": "empire.flavor.im_knight.3", "im_black_knight": "empire.flavor.im_black_knight.3", "im_cuirassier": "empire.flavor.im_cuirassier.3",
	"im_arbalest": "empire.flavor.im_arbalest.3", "im_artificer": "empire.flavor.im_artificer.3", "im_eagle": "empire.flavor.im_eagle.3",
	"im_grandmaster": "empire.flavor.im_grandmaster.3",

	"sp_tail": "enemy_flavor.texts_3.sp_tail",
	"sp_heart": "enemy_flavor.texts_3.sp_heart",
	"sp_body": "enemy_flavor.texts_3.sp_body",
	"sp_neck": "enemy_flavor.texts_3.sp_neck",
	"sp_head": "enemy_flavor.texts_3.sp_head",
	"sp_core": "enemy_flavor.texts_3.sp_core",
	"quest_hostage": "enemy_flavor.texts_3.quest_hostage",
	"quest_pursuer": "enemy_flavor.texts_3.quest_pursuer",
	"egg_thief": "enemy_flavor.texts_3.egg_thief",
	"egg_drake": "enemy_flavor.texts_3.egg_drake",
	"duel_gottfried": "enemy_flavor.texts_3.duel_gottfried",
	"duel_roderich": "enemy_flavor.texts_3.duel_roderich",
	"bw_golden_corpse": "enemy_flavor.texts_3.bw_golden_corpse",
	"bw_martyr": "enemy_flavor.texts_3.bw_martyr",
	"ru_gatekeeper": "enemy_flavor.texts_3.ru_gatekeeper",
	"ru_stone_sentry": "enemy_flavor.texts_3.ru_stone_sentry",
	"ru_gear_ballista": "enemy_flavor.texts_3.ru_gear_ballista",

	"old_raven": "enemy_flavor.texts_3.old_raven",
	"young_bear": "enemy_flavor.texts_3.young_bear",
	"toad_lord": "enemy_flavor.texts_3.toad_lord",
	"lynx_leader": "enemy_flavor.texts_3.lynx_leader",
	"snow_eagle": "enemy_flavor.texts_3.snow_eagle",
}


const CROWNS:= {
	"armored": "enemy_flavor.crowns.armored",
	"giant": "enemy_flavor.crowns.giant",
	"tenacious": "enemy_flavor.crowns.tenacious",
	"wary": "enemy_flavor.crowns.wary",
	"nimble": "enemy_flavor.crowns.nimble",
	"unyielding": "enemy_flavor.crowns.unyielding",
	"frenzied": "enemy_flavor.crowns.frenzied",
	"venomous": "enemy_flavor.crowns.venomous",
	"thorny": "enemy_flavor.crowns.thorny",
	"sundering": "enemy_flavor.crowns.sundering",
	"cunning": "enemy_flavor.crowns.cunning",
	"sweeping": "enemy_flavor.crowns.sweeping",
	"flurry": "enemy_flavor.crowns.flurry",
	"commanding": "enemy_flavor.crowns.commanding",
	"vanguard": "enemy_flavor.crowns.vanguard",
	"bounty": "enemy_flavor.crowns.bounty",
	"thick": "enemy_flavor.crowns.thick",

	"shield_split": "enemy_flavor.crowns.shield_split",
	"stunning": "enemy_flavor.crowns.stunning",
}




const MIRROR_TEXT:= "enemy_flavor.mirror_text"


static func text(type_id: String) -> String:
	if type_id == Mirror.TYPE_ID:
		return L.t(MIRROR_TEXT)
	return _t(TEXTS.get(type_id, ""))



static func note_text(type_id: String, step: int) -> String:
	match step:
		2:
			return _t(TEXTS_2.get(type_id, ""))
		3:
			return _t(TEXTS_3.get(type_id, ""))
	return text(type_id)




static func note_steps(type_id: String) -> Array:
	if not EnemyTypes.TYPES.has(type_id):
		return [5, 15]

	if EnemyTypes.TYPES[type_id]["faction"] in EnemyTypes.TRUE_FACTIONS or EnemyTypes.TYPES[type_id]["faction"] == EnemyTypes.EMPIRE or type_id in ["dr_head", "dr_body", "dr_tail"]:
		return [1, 3]
	for calamity in Calamities.CALAMITIES.values():
		for kind in ["van", "mid", "final"]:
			if calamity[kind]["encounter"][calamity[kind]["leader"]] == type_id:
				return [1, 3]
	for prefix in ["bb_", "gs_", "ud_", "dr_"]:
		if type_id.begins_with(prefix):
			return [3, 8]
	return [5, 15]



static func open_step(type_id: String, kills: int) -> int:
	var steps:= note_steps(type_id)
	return 3 if kills >= steps[1] else (2 if kills >= steps[0] else 1)



static func crown_text(crown_id: String) -> String:
	return _t(CROWNS.get(crown_id, ""))



static func _t(key: String) -> String:
	return L.t(key) if key != "" else ""
