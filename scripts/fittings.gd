class_name Fittings
extends RefCounted















const ATTACK:= "attack"
const BLOCK:= "block"
const ANY:= "any"

const COMMON:= "common"
const FINE:= "fine"
const RARE:= "rare"
const MASTER:= "master"



const GOOD:= Grades.GOOD

const GRADE_ORDER:= [MASTER, RARE, FINE, GOOD, COMMON]
const GRADE_NAMES:= { COMMON: "fitting.grade.common", GOOD: "fitting.grade.GOOD", FINE: "fitting.grade.fine", RARE: "fitting.grade.rare", MASTER: "fitting.grade.master" }

const SELL_PRICES:= Grades.MATERIAL_SELL_PRICES
const BUY_PRICES:= { COMMON: 35, GOOD: 50, FINE: 70, RARE: 140, MASTER: 200 }

const PRICE:= 35
const SELL_PRICE:= 20

const ICON_SIZE:= 48

const CARD_ICON_SIZE:= 34



static func grade_of(id: String) -> String:
	return FITTINGS.get(id, {}).get("grade", COMMON)



static func grade_name(id: String) -> String:
	return L.t(GRADE_NAMES[grade_of(id)])



static func sell_price(id: String) -> int:

	return Market.sell_price(Market.FITTING, id)



static func price(id: String) -> int:
	return BUY_PRICES[grade_of(id)]



static func is_junk(id: String) -> bool:
	return FITTINGS.get(id, {}).get("junk", false)

const SHOP_SIZE:= 2


# 効果が札の文・数字・言葉にもう出る仕込み（札の面に仕込みの文を書き足さない）
const SHOWN_ON_CARD:= ["rusty_nail", "sand_bag", "broken_mirror", "leather_sheath", "whetstone", "awl", "poison_vial", "fang", "barbed_head", "hook_rope", "heavy_chain", "long_shaft", "iron_studs",
	"thick_hide", "old_charm", "bear_pelt", "eagle_feather", "stag_antler", "goblin_dart", "bone_dust", "fire_liquor", "black_feather",
	"trap_spring", "hunter_whistle", "twin_head", "rough_grit", "leather_patch", "iron_core", "keepsake_cord",
	"troll_blood", "tactician_piece", "spider_silk", "strange_potion", "tallow_oil", "guardian_crest"]

const FITTINGS:= {
	"whetstone": { "name": "fitting.whetstone.name", "kind": ATTACK, "grade": GOOD, "text": "fitting.whetstone.text" },
	"awl": { "name": "fitting.awl.name", "kind": ATTACK, "grade": RARE, "text": "fitting.awl.text" },
	"poison_vial": { "name": "fitting.poison_vial.name", "kind": ATTACK, "grade": GOOD, "text": "fitting.poison_vial.text" },
	"fang": { "name": "fitting.fang.name", "kind": ATTACK, "grade": GOOD, "multi": true, "text": "fitting.fang.text" },
	"barbed_head": { "name": "fitting.barbed_head.name", "kind": ATTACK, "text": "fitting.barbed_head.text" },
	"hook_rope": { "name": "fitting.hook_rope.name", "kind": ATTACK, "grade": FINE, "needs_target": true, "text": "fitting.hook_rope.text" },
	"heavy_chain": { "name": "fitting.heavy_chain.name", "kind": ATTACK, "text": "fitting.heavy_chain.text" },
	"long_shaft": { "name": "fitting.long_shaft.name", "kind": ATTACK, "grade": MASTER, "short_reach": true, "text": "fitting.long_shaft.text" },

	"iron_studs": { "name": "fitting.iron_studs.name", "kind": BLOCK, "text": "fitting.iron_studs.text" },
	"thick_hide": { "name": "fitting.thick_hide.name", "kind": BLOCK, "grade": GOOD, "text": "fitting.thick_hide.text" },
	# T2.4 で足した仕込み
	"rusty_nail": { "name": "fitting.rusty_nail.name", "kind": ATTACK, "grade": GOOD, "text": "fitting.rusty_nail.text" },
	"wrap_cloth": { "name": "fitting.wrap_cloth.name", "kind": BLOCK, "grade": GOOD, "text": "fitting.wrap_cloth.text" },
	"sand_bag": { "name": "fitting.sand_bag.name", "kind": ATTACK, "grade": FINE, "text": "fitting.sand_bag.text" },
	"broken_mirror": { "name": "fitting.broken_mirror.name", "kind": ATTACK, "grade": FINE, "text": "fitting.broken_mirror.text" },
	"leather_sheath": { "name": "fitting.leather_sheath.name", "kind": BLOCK, "grade": FINE, "text": "fitting.leather_sheath.text" },
	"fox_tail": { "name": "fitting.fox_tail.name", "kind": ANY, "grade": FINE, "text": "fitting.fox_tail.text" },
	"trapper_oil": { "name": "fitting.trapper_oil.name", "kind": ATTACK, "grade": FINE, "text": "fitting.trapper_oil.text" },
	"warrior_belt": { "name": "fitting.warrior_belt.name", "kind": ANY, "grade": RARE, "text": "fitting.warrior_belt.text" },
	"herb_pack": { "name": "fitting.herb_pack.name", "kind": BLOCK, "grade": RARE, "text": "fitting.herb_pack.text" },
	"thief_finger": { "name": "fitting.thief_finger.name", "kind": ATTACK, "grade": MASTER, "text": "fitting.thief_finger.text" },
	"old_charm": { "name": "fitting.old_charm.name", "kind": ANY, "grade": FINE, "text": "fitting.old_charm.text" },
	"banner_scrap": { "name": "fitting.banner_scrap.name", "kind": ANY, "grade": FINE, "text": "fitting.banner_scrap.text" },
	"strong_drink": { "name": "fitting.strong_drink.name", "kind": ANY, "grade": GOOD, "text": "fitting.strong_drink.text" },
	"tallow_oil": { "name": "fitting.tallow_oil.name", "kind": ANY, "grade": MASTER, "costly": true, "text": "fitting.tallow_oil.text" },

	"lead_weight": { "name": "fitting.lead_weight.name", "kind": ATTACK, "grade": FINE, "single": true, "text": "fitting.lead_weight.text" },

	"bear_pelt": { "name": "fitting.bear_pelt.name", "kind": BLOCK, "grade": GOOD, "text": "fitting.bear_pelt.text" },
	"eagle_feather": { "name": "fitting.eagle_feather.name", "kind": ATTACK, "grade": RARE, "multi": true, "text": "fitting.eagle_feather.text" },
	"spider_silk": { "name": "fitting.spider_silk.name", "kind": ANY, "grade": FINE, "x_only": true, "text": "fitting.spider_silk.text" },
	"stag_antler": { "name": "fitting.stag_antler.name", "kind": ATTACK, "grade": FINE, "needs_target": true, "text": "fitting.stag_antler.text" },
	"orc_warpaint": { "name": "fitting.orc_warpaint.name", "kind": ATTACK, "grade": RARE, "text": "fitting.orc_warpaint.text" },
	"goblin_dart": { "name": "fitting.goblin_dart.name", "kind": ATTACK, "text": "fitting.goblin_dart.text" },
	"troll_blood": { "name": "fitting.troll_blood.name", "kind": ANY, "grade": RARE, "exhaust_only": true, "text": "fitting.troll_blood.text" },
	"bone_dust": { "name": "fitting.bone_dust.name", "kind": ATTACK, "text": "fitting.bone_dust.text" },
	"barrow_silver": { "name": "fitting.barrow_silver.name", "kind": ANY, "grade": FINE, "junk": true, "text": "fitting.barrow_silver.text" },
	"strange_potion": { "name": "fitting.strange_potion.name", "kind": ANY, "grade": RARE, "x_only": true, "text": "fitting.strange_potion.text" },

	"horn_shard": { "name": "fitting.horn_shard.name", "kind": ANY, "grade": FINE, "text": "fitting.horn_shard.text" },
	"fire_liquor": { "name": "fitting.fire_liquor.name", "kind": ANY, "grade": RARE, "costly": true, "text": "fitting.fire_liquor.text" },

	"black_feather": { "name": "fitting.black_feather.name", "kind": ANY, "grade": GOOD, "costly": true, "text": "fitting.black_feather.text" },
	"lynx_whisker": { "name": "fitting.lynx_whisker.name", "kind": ATTACK, "grade": FINE, "text": "fitting.lynx_whisker.text" },
	"toad_fat": { "name": "fitting.toad_fat.name", "kind": ATTACK, "grade": FINE, "text": "fitting.toad_fat.text" },
	"trap_spring": { "name": "fitting.trap_spring.name", "kind": ATTACK, "grade": GOOD, "text": "fitting.trap_spring.text" },

	"cloth_grip": { "name": "fitting.cloth_grip.name", "kind": ATTACK, "grade": FINE, "text": "fitting.cloth_grip.text" },

	"weighted_head": { "name": "fitting.weighted_head.name", "kind": ATTACK, "text": "fitting.weighted_head.text" },
	"styptic_moss": { "name": "fitting.styptic_moss.name", "kind": BLOCK, "grade": GOOD, "text": "fitting.styptic_moss.text" },
	"clasp": { "name": "fitting.clasp.name", "kind": ANY, "grade": FINE, "text": "fitting.clasp.text" },
	"signal_ember": { "name": "fitting.signal_ember.name", "kind": ANY, "grade": RARE, "text": "fitting.signal_ember.text" },

	"hunter_whistle": { "name": "fitting.hunter_whistle.name", "kind": ATTACK, "grade": FINE, "text": "fitting.hunter_whistle.text" },
	"headhunter_cord": { "name": "fitting.headhunter_cord.name", "kind": ATTACK, "grade": FINE, "text": "fitting.headhunter_cord.text" },
	"twin_head": { "name": "fitting.twin_head.name", "kind": ATTACK, "grade": RARE, "single": true, "text": "fitting.twin_head.text" },
	"keepsake_cord": { "name": "fitting.keepsake_cord.name", "kind": ANY, "grade": RARE, "no_technique": true,
		"text": "fitting.keepsake_cord.text" },

	"burial_cloth": { "name": "fitting.burial_cloth.name", "kind": BLOCK, "grade": FINE, "barrow": true,
		"text": "fitting.burial_cloth.text" },
	"golden_clasp": { "name": "fitting.golden_clasp.name", "kind": ATTACK, "grade": GOOD, "barrow": true, "text": "fitting.golden_clasp.text" },
	"ancestor_shard": { "name": "fitting.ancestor_shard.name", "kind": ATTACK, "grade": RARE, "barrow": true, "text": "fitting.ancestor_shard.text" },

	"rough_grit": { "name": "fitting.rough_grit.name", "kind": ATTACK, "text": "fitting.rough_grit.text" },
	"leather_patch": { "name": "fitting.leather_patch.name", "kind": BLOCK, "text": "fitting.leather_patch.text" },
	"iron_core": { "name": "fitting.iron_core.name", "kind": ATTACK, "single": true, "text": "fitting.iron_core.text" },

	"bear_fat": { "name": "fitting.bear_fat.name", "kind": BLOCK, "grade": FINE, "text": "fitting.bear_fat.text" },

	"master_mark": { "name": "fitting.master_mark.name", "kind": ANY, "grade": MASTER, "text": "fitting.master_mark.text" },
	"dragonbone_pin": { "name": "fitting.dragonbone_pin.name", "kind": ANY, "grade": MASTER, "text": "fitting.dragonbone_pin.text" },
	"blood_oath": { "name": "fitting.blood_oath.name", "kind": ATTACK, "grade": MASTER, "text": "fitting.blood_oath.text" },
	# 使うと、次の自分のターンまで、自分と両隣への攻撃を引き受ける（1/1）
	"guardian_crest": { "name": "fitting.guardian_crest.name", "kind": BLOCK, "grade": RARE, "no_taunt": true, "text": "fitting.guardian_crest.text" },
	"veteran_sash": { "name": "fitting.veteran_sash.name", "kind": BLOCK, "grade": MASTER, "text": "fitting.veteran_sash.text" },
	"powder_pouch": { "name": "fitting.powder_pouch.name", "kind": ATTACK, "grade": MASTER, "needs_target": true, "text": "fitting.powder_pouch.text" },
	"tactician_piece": { "name": "fitting.tactician_piece.name", "kind": ANY, "grade": MASTER,
		"text": "fitting.tactician_piece.text" },
	"lord_seal": { "name": "fitting.lord_seal.name", "kind": ANY, "grade": MASTER, "text": "fitting.lord_seal.text" },
}



const ONCE_IDS:= ["signal_ember", "golden_clasp", "ancestor_shard", "dragonbone_pin", "lord_seal", "headhunter_cord", "tactician_piece"]

const CLASP_BOOK:= "other"



static func is_barrow(id: String) -> bool:
	return FITTINGS.get(id, {}).get("barrow", false)



static func circulates(id: String) -> bool:
	return FITTINGS.has(id) and not is_junk(id) and not is_barrow(id)


const DROPS:= {
	"human": ["whetstone", "iron_studs", "banner_scrap", "lead_weight"],
	"bandit": ["poison_vial", "strong_drink", "barbed_head", "awl"],
	"beast": ["fang", "thick_hide"],
	"north": ["hook_rope", "banner_scrap", "strong_drink"],
	"greenskin": ["heavy_chain", "barbed_head", "lead_weight"],
	"cult": ["old_charm", "poison_vial"],
	"undead": ["old_charm", "heavy_chain"],
}

const TYPE_MATERIALS:= {
	"wolf": ["fang"], "dire_wolf": ["fang"],
	"boar": ["thick_hide"], "bison": ["thick_hide"], "resin_boar": ["thick_hide"],

	"bear": ["bear_fat"], "man_eater": ["bear_fat"],

	"great_eagle": ["leather_patch", "fang"],
	"giant_spider": ["spider_silk"],
	"great_stag": ["stag_antler"],
	"orc": ["orc_warpaint"], "orc_crusher": ["orc_warpaint"], "maul_orc": ["orc_warpaint"], "scrap_orc": ["orc_warpaint"],
	"goblin": ["goblin_dart"], "goblin_archer": ["goblin_dart"],
	"troll": ["troll_blood"],
	"skeleton": ["bone_dust"], "skeleton_archer": ["bone_dust"], "rotting_corpse": ["bone_dust"], "bone_heap": ["bone_dust"],
	"barrow_warrior": ["barrow_silver"], "barrow_lord": ["barrow_silver"], "rusted_armor": ["barrow_silver"],
	"witch": ["strange_potion"], "necromancer": ["strange_potion"], "vampire": ["strange_potion"],
	"wraith": ["heavy_chain", "old_charm"], "wailing_woman": ["heavy_chain", "old_charm"],

	"deserter": ["poison_vial", "strong_drink", "barbed_head", "awl", "fire_liquor"],
	"robber_knight": ["poison_vial", "strong_drink", "barbed_head", "awl", "fire_liquor"],



	"slinger": ["river_stone"], "porter": ["jerky"], "messenger": ["sealed_letter"],

	"dog_handler": ["studded_collar"], "trapper": ["trap_spring"], "poison_blade": ["poison_vial"],
	"noble_bandit": ["stolen_gem"],

	"wild_dog": ["wild_dog_hide"], "raven": ["leather_patch"], "badger": ["badger_fur"], "lynx": ["leather_patch", "fang"],
	"giant_toad": ["leather_patch", "thick_hide"], "sow": ["fang", "boar_hide"], "white_wolf": ["white_wolf_fur"], "old_wolf": ["old_wolf_fang"],

	"old_raven": ["black_feather"], "young_bear": ["bear_pelt"], "toad_lord": ["toad_fat"], "lynx_leader": ["lynx_whisker"], "snow_eagle": ["eagle_feather"],

	"young_rower": ["tr_cloth"], "net_thrower": ["fishing_net"],

	"goblin_firestarter": ["goblin_dart", "goblin_dart", "goblin_dart", "polished_stone"],

	"grave_dog": ["grave_ornament"], "hanged_ghost": ["rusty_key"],

	"singer_girl": ["old_charm"], "offering_bearer": ["silver_chalice"],
}

const EXTRA_GOODS:= {
	"wolf": ["wolf_fur"], "dire_wolf": ["wolf_fur"], "boar": ["boar_tusk"], "bison": ["boar_hide"], "great_stag": ["elk_antler"],
	"giant_spider": ["spider_reel"],
	"orc": ["orc_warpaint", "orc_warpaint", "human_trinket"], "goblin": ["goblin_dart", "goblin_dart", "polished_stone"],
	"goblin_archer": ["goblin_dart", "goblin_dart", "polished_stone"],
	"skeleton": ["bone_dust", "bone_dust", "grave_ring"], "barrow_lord": ["barrow_silver", "old_coin"],
}

const FACTION_GOODS:= {
	"north": ["silver_armlet", "amber"],
}

const FACTION_MATERIALS:= {


	"human": ["whetstone", "iron_studs", "banner_scrap", "lead_weight", "cloth_grip", "rough_grit", "leather_patch"],
	"kingdom": ["whetstone", "iron_studs", "banner_scrap", "lead_weight", "cloth_grip", "rough_grit", "leather_patch"],
	"bandit": ["poison_vial", "strong_drink", "barbed_head", "awl", "cloth_grip", "rough_grit", "leather_patch"],
	"north": ["hook_rope", "banner_scrap", "strong_drink", "horn_shard", "cloth_grip", "rough_grit", "iron_core"],
	"cult": ["old_charm", "poison_vial", "cloth_grip"],

	"beast": ["leather_patch", "fang", "thick_hide"],
	"greenskin": ["iron_core"],
	"undead": ["iron_core"],
}


const FILL_230:= {
	"greenskin": ["poison_vial"],
	"cult": ["bone_dust"],
	"undead": ["banner_scrap", "black_feather"],
}


const MID_DROPS:= ["long_shaft", "tallow_oil", "master_mark", "dragonbone_pin", "blood_oath", "veteran_sash", "powder_pouch", "tactician_piece", "lord_seal", "thief_finger"]


const NEW_FACTION_MATERIALS:= {
	"human": ["weighted_head", "styptic_moss", "clasp", "signal_ember", "wrap_cloth", "leather_sheath", "herb_pack", "guardian_crest"],
	"kingdom": ["weighted_head", "styptic_moss", "clasp", "signal_ember", "wrap_cloth", "leather_sheath", "guardian_crest"],
	"bandit": ["weighted_head", "styptic_moss", "rusty_nail", "sand_bag", "fox_tail"],
	"north": ["clasp", "signal_ember", "leather_sheath", "warrior_belt", "guardian_crest"],
	"beast": ["hunter_whistle", "headhunter_cord", "fox_tail", "trapper_oil"],
	"greenskin": ["hunter_whistle", "headhunter_cord", "sand_bag", "trapper_oil", "warrior_belt"],
	"undead": ["clasp", "rusty_nail", "broken_mirror"],
	"cult": ["broken_mirror", "herb_pack"],
}

const RARE_ANY:= ["twin_head", "keepsake_cord"]
const RARE_ANY_TIER:= 4



const DROP_LADDER:= [COMMON, GOOD, FINE, RARE, MASTER]

const DROP_ODDS:= {
	1: [[COMMON, 100]],
	2: [[COMMON, 60], [GOOD, 40]],
	3: [[GOOD, 60], [FINE, 40]],

	4: [[FINE, 97], [RARE, 3]],
	5: [[FINE, 85], [RARE, 15]],
}

const ELITE_ROW:= 5

static var grade_drops_enabled:= true

const BAD_STATUSES:= ["weak", "frail", "vulnerable", "poison", "charm"]



static var goods_enabled:= true

static var materials_enabled:= true



static func materials_of(type_id: String) -> Array:
	var info: Dictionary = EnemyTypes.TYPES.get(type_id, {})
	if info.is_empty() or info.get("tier", 0) < 1 or not materials_enabled:
		return []
	var pool: Array = TYPE_MATERIALS[type_id].duplicate() if TYPE_MATERIALS.has(type_id) else FACTION_MATERIALS.get(info["faction"], []).duplicate()

	if not goods_enabled:
		return pool.filter(func(id): return not Goods.is_good(id))
	pool.append_array(EXTRA_GOODS.get(type_id, []))
	if not TYPE_MATERIALS.has(type_id):
		pool.append_array(FACTION_GOODS.get(info["faction"], []))

	if Trade.drops_enabled:
		pool.append_array(Trade.FACTION_DROPS.get(info["faction"], []))
	return pool





static func roll_material(type_id: String, elite: bool = false) -> String:
	var pool:= materials_of(type_id)
	if pool.is_empty():
		return ""
	var picked: String = pool.pick_random()
	if not grade_drops_enabled:
		return picked
	if sell_only(picked):
		return regrade_good(type_id, elite)
	if not FITTINGS.has(picked):
		return picked
	return regrade(type_id, elite)



static func regrade(type_id: String, elite: bool = false) -> String:
	var info: Dictionary = EnemyTypes.TYPES.get(type_id, {})
	if info.is_empty():
		return ""
	var row: int = drop_row(type_id, elite)
	return pick_graded(roll_grade(row), own_fittings(type_id), faction_pool(info.get("faction", ""), row))



static func drop_row(type_id: String, elite: bool = false) -> int:
	return ELITE_ROW if elite else clampi(int(EnemyTypes.TYPES.get(type_id, {}).get("tier", 1)), 1, 5)



static func own_fittings(type_id: String) -> Array:
	return TYPE_MATERIALS.get(type_id, []).filter(func(id): return FITTINGS.has(id) and not is_junk(id))





static func sell_only(id: String) -> bool:
	return Goods.is_good(id) or is_junk(id)



static func sell_grade(id: String) -> String:
	return Goods.grade_of(id) if Goods.is_good(id) else grade_of(id)



static func own_goods(type_id: String) -> Array:
	var ids:= []
	for id in TYPE_MATERIALS.get(type_id, []) + EXTRA_GOODS.get(type_id, []):
		if sell_only(id) and id not in ids:
			ids.append(id)
	return ids



static func faction_goods(faction: String) -> Array:
	var ids:= []
	for type_id in EnemyTypes.faction_pool(faction):
		for id in own_goods(type_id):
			if id not in ids:
				ids.append(id)
	for id in FACTION_GOODS.get(faction, []):
		if id not in ids:
			ids.append(id)
	return ids.filter(func(id): return not Goods.GOODS.get(id, {}).get("retired", false))




static func regrade_good(type_id: String, elite: bool = false) -> String:
	var info: Dictionary = EnemyTypes.TYPES.get(type_id, {})
	if info.is_empty():
		return ""
	var grade:= roll_grade(drop_row(type_id, elite))
	var picked: Array = goods_set(grade, own_goods(type_id), faction_goods(info.get("faction", "")))
	if not picked.is_empty():
		return picked.pick_random()
	var fitting:= regrade(type_id, elite)
	if fitting != "":
		return fitting
	var own:= own_goods(type_id)
	return own.pick_random() if not own.is_empty() else ""



static func goods_set(grade: String, own: Array, shared: Array) -> Array:
	for pool in [own, shared]:
		var found: Array = pool.filter(func(id): return sell_grade(id) == grade)
		if not found.is_empty():
			return found
	return []



static func roll_grade(row: int) -> String:
	var odds: Array = DROP_ODDS.get(clampi(row, 1, 5), DROP_ODDS[1])
	var roll:= randi() % 100
	for entry in odds:
		roll -= int(entry[1])
		if roll < 0:
			return entry[0]
	return odds[-1][0]




static func faction_pool(faction: String, row: int = 1) -> Array:
	var pool:= []
	for table in [FACTION_MATERIALS, DROPS, NEW_FACTION_MATERIALS, FILL_230]:
		for id in table.get(faction, []):
			if FITTINGS.has(id) and not is_junk(id) and id not in pool:
				pool.append(id)
	if row >= RARE_ANY_TIER:
		for id in RARE_ANY + MID_DROPS:
			if id not in pool:
				pool.append(id)
	return pool





static func pick_graded(grade: String, own: Array, shared: Array) -> String:
	var found:= graded_set(grade, own, shared)
	return found.pick_random() if not found.is_empty() else ""



static func graded_set(grade: String, own: Array, shared: Array) -> Array:
	for pool in [own, shared]:
		var found: Array = pool.filter(func(id): return grade_of(id) == grade)
		if not found.is_empty():
			return found

	var others: Array = shared.filter(func(id): return id not in MID_DROPS)
	var at:= DROP_LADDER.find(grade)
	for step in range(1, DROP_LADDER.size()):
		for near in [at - step, at + step]:
			if near < 0 or near >= DROP_LADDER.size():
				continue
			for pool in [own, others]:
				var close: Array = pool.filter(func(id): return grade_of(id) == DROP_LADDER[near])
				if not close.is_empty():
					return close
	return []




static func droppable_ids() -> Array:
	var ids:= {}
	for type_id in EnemyTypes.TYPES:
		var info: Dictionary = EnemyTypes.TYPES[type_id]
		if int(info.get("tier", 0)) < 1:
			continue
		var pool:= materials_of(type_id)
		var has_fitting:= pool.any(func(id): return FITTINGS.has(id) and not is_junk(id))
		var has_good:= pool.any(func(id): return sell_only(id))
		for row in [drop_row(type_id), ELITE_ROW]:
			for entry in DROP_ODDS[row]:
				if has_fitting:
					for id in graded_set(entry[0], own_fittings(type_id), faction_pool(info["faction"], row)):
						ids[id] = true
				if has_good:
					for id in goods_set(entry[0], own_goods(type_id), faction_goods(info["faction"])):
						ids[id] = true
	for faction in DROPS:
		for entry in DROP_ODDS[ELITE_ROW]:
			for id in graded_set(entry[0], DROPS[faction], faction_pool(faction, ELITE_ROW)):
				ids[id] = true
	for id in MID_DROPS:
		ids[id] = true
	return ids.keys()



static func grade_odds_text(row: int) -> String:
	var parts: PackedStringArray = []
	for entry in DROP_ODDS.get(clampi(row, 1, 5), DROP_ODDS[1]):
		var percent: int = int(entry[1])
		var grade_word:= L.t(GRADE_NAMES[entry[0]])
		parts.append(grade_word if percent >= 100 else L.t("fitting.odds.part", { "grade": grade_word, "part": L.t("item.tenths", { "n": (percent + 5) / 10, "p": percent }) if percent >= 10 and percent % 10 == 0 else L.t("item.percent", { "p": percent }) }))
	return L.t("fitting.sep.dot").join(parts)



static func grade_from_text(id: String) -> String:
	if is_junk(id) or not FITTINGS.has(id):
		return ""
	match grade_of(id):
		COMMON:
			return L.t("fitting.from.common")
		GOOD:
			return L.t("fitting.from.good")
		FINE:
			return L.t("fitting.from.fine")
		RARE:
			return L.t("fitting.from.rare")
	return L.t("fitting.from.master")



static func grades_line(grades: Array, font_size: int = 14) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.name = "MapFitGrades"
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.tooltip_text = L.t("fitting.grades_tip")
	var icon:= Icons.chip("fitting", L.t("fitting.word"), "", font_size + 6)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var head:= UI.make_label(L.t("fitting.grades_head"), font_size)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(head)
	for i in grades.size():
		var label:= UI.make_label(L.t(GRADE_NAMES.get(grades[i], "")) + (L.t("fitting.sep.dot") if i < grades.size() - 1 else ""), font_size)
		label.add_theme_color_override("font_color", Grades.color(grades[i]))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(label)
	return row



static func contract_grades(contract: Dictionary) -> Array:
	var grades:= []
	var ids: Array = contract.get("drops", {}).values()
	if contract.get("fitting", "") != "":
		ids.append(contract["fitting"])
	for id in ids:
		if FITTINGS.has(id) and not is_junk(id) and grade_of(id) not in grades:
			grades.append(grade_of(id))
	grades.sort_custom(func(a, b): return DROP_LADDER.find(a) < DROP_LADDER.find(b))
	return grades



static func droppers(id: String) -> PackedStringArray:
	var names: PackedStringArray = []
	for type_id in TYPE_MATERIALS:
		if id in TYPE_MATERIALS[type_id] and EnemyTypes.type_name(type_id) not in names:
			names.append(EnemyTypes.type_name(type_id))
	for faction in FACTION_MATERIALS:
		if id in FACTION_MATERIALS[faction] and faction != "kingdom":
			names.append(L.t("fitting.dropper.unarmed", { "faction": EnemyTypes.faction_name(faction) }))

	for table in [NEW_FACTION_MATERIALS, FILL_230]:
		for faction in table:
			var who:= L.t("fitting.dropper.unarmed", { "faction": EnemyTypes.faction_name(faction) })
			if id in table[faction] and faction != "kingdom" and who not in names:
				names.append(who)
	if id in RARE_ANY:
		names.append(L.t("fitting.dropper.rare_any", { "n": RARE_ANY_TIER }))
	if id in MID_DROPS:
		names.append(L.t("fitting.dropper.mid"))
	return names


static func fitting_name(id: String) -> String:
	return L.t(FITTINGS.get(id, {}).get("name", ""))



static func fitting_text(id: String) -> String:
	return L.t(FITTINGS.get(id, {}).get("text", ""))



static func describe(id: String) -> String:
	if Admin.new_ui() and FITTINGS.has(id):
		return fitting_text(id).replace(L.t("fitting.each_time"), "")
	return L.t("fitting.describe", { "name": fitting_name(id), "text": fitting_text(id) }) if FITTINGS.has(id) else ""




static func blocked_reason(id: String, card: CardData, on: Array = []) -> String:
	var info: Dictionary = FITTINGS[id]
	if info.get("junk", false):
		return L.t("fitting.block.junk")

	if Vows.active("no_fit"):
		return L.t("fitting.block.vow")
	if card.unplayable:
		return L.t("fitting.block.unplayable")
	if info.get("ranged", false) and card.reach < Reach.RANGED:
		return L.t("fitting.block.ranged")
	match info["kind"]:
		ATTACK:
			if card.damage <= 0:
				return L.t("fitting.block.damage")
		BLOCK:
			if CardView.block_of(card) <= 0:
				return L.t("fitting.block.block")
	if info.get("needs_target", false) and not card.needs_target():
		return L.t("fitting.block.target")
	if info.get("short_reach", false) and (not card.needs_target() or card.reach >= Reach.RANGED):
		return L.t("fitting.block.short_reach")

	if info.get("single", false) and is_multi(card):
		return L.t("fitting.block.single")
	if info.get("multi", false) and not is_multi(card):
		return L.t("fitting.block.multi")
	if info.get("x_only", false) and not card.cost_x:
		return L.t("fitting.block.x")
	if info.get("exhaust_only", false) and not card.exhaust:
		return L.t("fitting.block.exhaust")
	if info.get("costly", false) and card.cost < 1:
		return L.t("fitting.block.costly")

	if info.get("no_taunt", false) and card.taunt:
		return L.t("fitting.block.taunt")
	if info.get("no_technique", false) and card.technique:
		return L.t("fitting.block.technique")


	if pin_blocked(id, card, on):
		return L.t("fitting.block.pin")
	return ""


const PIN:= "dragonbone_pin"




static func pin_blocked(id: String, card: CardData, on: Array = []) -> bool:
	var after:= card
	for other in on:
		if other != "" and FITTINGS.has(other) and not other in ids_on(after):
			after = applied(after, other)
	if id != PIN and not PIN in ids_on(after):
		return false
	after = applied(after, id)
	return after.exhaust or after.lasting



static func text_on(card: CardData, id: String) -> String:
	var text:= fitting_text(id)
	if id == PIN and card != null and (card.exhaust or card.lasting):
		text += L.t("fitting.pin_dead")
	return text



const X_HIT_KINDS:= ["hits", "storm", "hits1", "scatter", "stab"]
static func is_multi(card: CardData) -> bool:
	if card.damage <= 0:
		return false
	return card.hits >= 2 or (card.cost_x and card.x_kind in X_HIT_KINDS)



static func tag(id: String) -> String:
	var info: Dictionary = FITTINGS.get(id, {})
	if info.is_empty() or info.get("junk", false):
		return ""
	var key:= "any"
	if info.get("multi", false):
		key = "multi"
	elif info.get("single", false):
		key = "single"
	elif info.get("ranged", false):
		key = "ranged"
	elif info.get("x_only", false):
		key = "x"
	elif info.get("exhaust_only", false):
		key = "exhaust"
	elif info["kind"] == ATTACK:
		key = "attack"
	elif info["kind"] == BLOCK:
		key = "block"
	return L.t("fitting.tag." + key)



static func after_fit(merc: Merc, card_path: String, id: String) -> void:
	if id == "keepsake_cord" and merc != null and merc.cards.has(card_path):
		# 写しは、仕込みが無いだけで同じカード：元のカードが【天賦】なら、写しも【天賦】
		if merc.innate_cards.count(card_path) > 0:
			merc.innate_cards.append(card_path)
		# 写しは「覚えたカード」として残す。持ち札を作り直したとき（出来事でカードを覚えたときなど）に消えないように
		var card_id:= card_path.get_file().get_basename()
		if Paths.card_path(card_id) == card_path:
			merc.learned.append(card_id)
			merc.refresh_cards()
		else:
			merc.cards[card_path] = int(merc.cards[card_path]) + 1


# 傭兵によって付けられないとき、その理由（付けられるなら ""）。
# 形見の紐は持ち札を1枚増やすので、持ち札が上限のときは付けられない。
static func merc_blocked_reason(id: String, merc: Merc) -> String:
	if id == "keepsake_cord" and merc != null and merc.card_count() >= Merc.CARD_LIMIT:
		return L.t("fitting.block.deck_full", { "limit": Merc.CARD_LIMIT })
	return ""



static func drop_name(id: String) -> String:
	if Trade.is_trade(id):
		return Trade.good_name(id)
	return Goods.good_name(id) if Goods.is_good(id) else fitting_name(id)


static func drop_grade_name(id: String) -> String:
	if Trade.is_trade(id):
		return L.t("fitting.trade_goods")
	return Goods.grade_name(id) if Goods.is_good(id) else grade_name(id)


static func drop_text(id: String) -> String:
	if Trade.is_trade(id):
		return L.t("fitting.drop_text.trade", { "text": Trade.text(id) })
	return L.t("fitting.drop_text.goods", { "text": Goods.text(id) }) if Goods.is_good(id) else fitting_text(id)





static func drop_short(id: String) -> String:
	if Trade.is_trade(id):
		return L.t("fitting.drop_short.trade", { "name": Trade.good_name(id), "price": Trade.range_text(id) })
	if Goods.is_good(id):
		return L.t("fitting.drop_short.goods", { "name": Goods.good_name(id), "grade": Goods.grade_name(id), "price": Market.town_price(Market.GOODS, id) })
	return L.t("fitting.drop_short.fitting", { "name": fitting_name(id), "grade": grade_name(id), "price": Market.town_price(Market.FITTING, id) })



static func drop_line(id: String) -> String:
	return L.t("fitting.drop_line", { "text": drop_short(id) })


static func drop_chip(id: String, size: int = 20) -> Control:
	if Trade.is_trade(id):
		return Trade.chip(id, size)
	return Goods.chip(id, size) if Goods.is_good(id) else chip(id, size)





static func roll_drop(faction: String, row: int = ELITE_ROW) -> String:
	var own: Array = DROPS.get(faction, DROPS["human"])
	if not grade_drops_enabled:
		return own.pick_random()
	var picked:= pick_graded(roll_grade(row), own, faction_pool(faction if DROPS.has(faction) else "human", row))
	return picked if picked != "" else own.pick_random()



static func roll_shop() -> Array:
	var pool:= []
	for faction in ["human"] + Records.open_factions():
		for id in DROPS.get(faction, []):
			if id not in pool:
				pool.append(id)
	pool.shuffle()
	return pool.slice(0, SHOP_SIZE)



static func key_of(card_path: String) -> String:
	var base:= card_path.get_file().get_basename()
	if base.begins_with("tech_"):
		return base.left(base.rfind("_"))
	return base




static func applied(card: CardData, id: String) -> CardData:
	if id == "" or not FITTINGS.has(id):
		return card
	var copy:= card.duplicate() as CardData

	copy.fitting = card.fitting if card.fitting != "" else id
	if card.fitting != "":
		copy.fitting2 = id
	copy.source_path = card.resource_path if card.resource_path != "" else card.source_path
	copy.enemy_statuses = card.enemy_statuses.duplicate()
	copy.hit_statuses = card.hit_statuses.duplicate()
	copy.guard_statuses = card.guard_statuses.duplicate()
	copy.fit_flat = card.fit_flat.duplicate()

	match id:
		"whetstone":
			copy.armor_break = true

		"awl":
			copy.pierce_first = true
		"poison_vial":
			copy.hit_statuses["poison"] = copy.hit_statuses.get("poison", 0) + 2
			_flat(copy, "hit_statuses:poison", 2)

		"fang":
			copy.fit_hits += 1
			copy.hits += 1
		"barbed_head":

			copy.enemy_statuses["bleed"] = copy.enemy_statuses.get("bleed", 0) + 2

		"hook_rope":
			copy.pull_front = true
		"heavy_chain":
			copy.enemy_statuses["weak"] = copy.enemy_statuses.get("weak", 0) + 1
		"long_shaft":
			copy.reach = 2 if card.reach <= 1 else Reach.RANGED

		"iron_studs":
			copy.self_statuses = card.self_statuses.duplicate()
			copy.self_statuses["thorns"] = copy.self_statuses.get("thorns", 0) + 2
			_flat(copy, "self_statuses:thorns", 2)
		"thick_hide":
			copy.lasting_block_percent = 50

		"old_charm":
			copy.innate = true

		"banner_scrap":
			copy.combo_draw += 1


		"rusty_nail":
			# 1回だけ当たる攻撃なら出血 4、何度も当たるなら 2（1回ごと）
			copy.enemy_statuses = card.enemy_statuses.duplicate()
			copy.enemy_statuses["bleed"] = int(copy.enemy_statuses.get("bleed", 0)) + (4 if card.hits <= 1 else 2)
		"sand_bag":
			copy.enemy_statuses = card.enemy_statuses.duplicate()
			copy.enemy_statuses["weak"] = int(copy.enemy_statuses.get("weak", 0)) + 1
		"broken_mirror":
			copy.enemy_statuses = card.enemy_statuses.duplicate()
			copy.enemy_statuses["vulnerable"] = int(copy.enemy_statuses.get("vulnerable", 0)) + 1
		"leather_sheath":
			copy.self_statuses = card.self_statuses.duplicate()
			copy.self_statuses["parrying"] = int(copy.self_statuses.get("parrying", 0)) + 4
		"wrap_cloth":
			copy.fit_share_low_percent += 50
		"fox_tail":
			copy.fit_swaps += 1
		"trapper_oil":
			copy.fit_trap_percent = maxi(copy.fit_trap_percent, 150)
		"warrior_belt":
			copy.fit_strength_turn += 3
		"herb_pack":
			copy.heal_percent += 10
		"thief_finger":
			copy.kill_gold += 20
			copy.kill_steal_loot += 3
		"strong_drink":
			copy.heal_percent += 5
			copy.heal_min = maxi(copy.heal_min, 3)
		"tallow_oil":
			copy.cost_cut += 1

		"lead_weight":
			copy.force_flinch = true
			copy.enemy_statuses = card.enemy_statuses.duplicate()
			copy.enemy_statuses["vulnerable"] = int(copy.enemy_statuses.get("vulnerable", 0)) + 1


		"bear_pelt":
			copy.block_all += 3
			copy.fit_block_all += 3


		"eagle_feather":
			copy.fit_hits += 1
			copy.hits += 1
			copy.fit_damage += 1

		"spider_silk":
			copy.x_plus += 1
		"stag_antler":
			copy.push_one = true

		"orc_warpaint":
			copy.power_damage = 150
		"goblin_dart":
			# 並の吹き矢は毒 1。良品の「毒の小瓶」（毒 2）と差をつける
			copy.hit_statuses["poison"] = copy.hit_statuses.get("poison", 0) + 1
			_flat(copy, "hit_statuses:poison", 1)


		"troll_blood":
			copy.exhaust = false
		"bone_dust":
			copy.enemy_statuses["frail"] = copy.enemy_statuses.get("frail", 0) + 1



		"strange_potion":
			copy.x_plus_once += 2
			copy.x_once_turn = true
		"horn_shard":
			copy.once_draw += 2
		"fire_liquor":
			copy.energy_gain += 1
			copy.exhaust = true



		"black_feather":
			copy.draw += 1

		"lynx_whisker":
			copy.first_card_percent = 150

		"toad_fat":
			copy.poison_burst += 1


		"trap_spring":
			copy.shield_break = true

		"weighted_head":
			copy.far_bonus += 3

		"styptic_moss":
			copy.self_cure = card.self_cure.duplicate()
			for cure_id in ["poison", "weak"]:
				if cure_id not in copy.self_cure:
					copy.self_cure.append(cure_id)
			copy.fit_block += 3
		"clasp":
			copy.retain = true
		"signal_ember":
			copy.ember_cut += 1


		"hunter_whistle":
			copy.self_statuses = card.self_statuses.duplicate()
			copy.self_statuses["aim"] = copy.self_statuses.get("aim", 0) + 4
			_flat(copy, "self_statuses:aim", 4)

		"headhunter_cord":
			copy.fit_kill_draw += 2


		"twin_head":
			copy.hits = maxi(copy.hits, 1) + 1
			copy.twin_half = true

		"keepsake_cord":
			pass


		"burial_cloth":
			copy.self_cure = ["all"]

		"golden_clasp":
			copy.fit_kill_draw += 1
		"ancestor_shard":
			copy.fit_kill_block += 5


		"rough_grit":
			copy.fit_damage += 3
		"leather_patch":
			copy.fit_block += 4

		"iron_core":
			copy.fit_damage += 4

		"bear_fat":
			copy.power_block = 150


		"master_mark":
			copy.fit_power = 200
			copy.exhaust = true
		"dragonbone_pin":
			copy.return_once = true
			copy.return_cost_cut = 1
		"blood_oath":
			copy.oath_percent += 50
			copy.exhaust = true
		"veteran_sash":
			copy.sash_block = true
		"guardian_crest":
			copy.taunt = true
		"powder_pouch":
			copy.target_all = true
			copy.wide_percent = 50
		"tactician_piece":
			copy.fit_twice = true
		"lord_seal":
			copy.seal_cut += 1
	return copy



static func _flat(copy: CardData, key: String, n: int) -> void:
	copy.fit_flat[key] = int(copy.fit_flat.get(key, 0)) + n



static func ids_on(card: CardData) -> Array:
	return [card.fitting, card.fitting2].filter(func(id): return id != "" and FITTINGS.has(id))



# 仕込んでも中身が何も変わらない（もともと同じ効果を持つカード）か
static func wasted(base: CardData, card: CardData) -> bool:
	# 全部の当たりが【貫通】のカードに「最初の1発だけ貫通」を足しても変わらない
	if card.pierce_first and not base.pierce_first and (base.piercing or base.guard_proof):
		return true
	for info in card.get_property_list():
		if info["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and String(info["name"]) not in ["fitting", "fitting2", "source_path"] \
				and card.get(info["name"]) != base.get(info["name"]):
			return false
	return true


static func label_for(card: CardData, which: Array) -> String:
	var names: Array = ids_on(card).filter(func(id): return id in which).map(func(id): return L.t("item.quoted", { "text": fitting_name(id) }))
	if names.is_empty():
		names = ids_on(card).map(func(id): return L.t("item.quoted", { "text": fitting_name(id) }))
	return L.t("fitting.label_for", { "names": ("" if not L.spaced() else " ").join(names) })



static func total_lines(card: CardData, tier: int = 1) -> PackedStringArray:
	if card.source_path == "" or not ResourceLoader.exists(card.source_path):
		return PackedStringArray()
	var base:= load(card.source_path) as CardData
	if base == null:
		return PackedStringArray()
	return diff_lines(base, card, tier)



static func diff_lines(base: CardData, card: CardData, tier: int = 1) -> PackedStringArray:
	var lines: PackedStringArray = []
	var whom:= { "hit_statuses": "fitting.total.whom.hit", "enemy_statuses": "fitting.total.whom.hit", "guard_statuses": "fitting.total.whom.guard", "self_statuses": "fitting.total.whom.self" }
	for field in whom:
		var now: Dictionary = card.get(field)
		var was: Dictionary = base.get(field)
		for id in now:
			var gained: int = card.st(field, id, tier) - (base.st(field, id, tier) if was.has(id) else 0)
			if gained > 0:
				lines.append(L.t("fitting.total.status", { "whom": L.t(whom[field]), "status": Status.display_name(id), "n": gained }))
	var numbers:= ["draw", "once_draw", "cost_cut", "heal_owner", "guard_sturdy", "cleanse", "clear_fatigue", "energy_gain",

		"combo_draw", "fatigue_block", "heal_wounded", "far_bonus", "ember_cut", "fit_kill_draw", "kill_merit", "fit_gold", "fit_kill_block",

		"fit_damage", "fit_block", "oath_percent", "tactic_skip", "seal_cut", "discard_pick", "poison_burst",

		"hits", "x_plus", "block_all", "heal_percent",

		"x_plus_once"]
	for field in numbers:
		var gained: int = int(card.get(field)) - int(base.get(field))
		if gained > 0:
			lines.append(L.tn("fitting.total.%s" % field, gained))
	var flags:= ["armor_break", "piercing", "pull_one", "push_one", "ignore_sturdy", "ignore_dodge", "exhaust",
		"mark_moved", "guard_halve_poison", "retain", "twin_hit", "keepsake",

		"return_once", "sash_block", "target_all", "taunt",

		"innate", "shield_break", "pull_front", "force_flinch", "fit_twice",

		"pierce_first", "twin_half"]
	for field in flags:
		if card.get(field) and not base.get(field):
			lines.append(L.t("fitting.total.%s" % field))
	if card.finisher_percent > base.finisher_percent:
		lines.append(L.t("fitting.total.finisher", { "times": str(card.finisher_percent / 100.0) }))
	if card.lasting_block_percent > base.lasting_block_percent:
		lines.append(L.t("fitting.total.lasting", { "n": card.lasting_block_percent }))
	if card.fit_power > base.fit_power:
		lines.append(L.t("fitting.total.power", { "times": str(card.fit_power / 100.0) }))
	if card.guard_cure.size() > base.guard_cure.size():
		lines.append(L.t("fitting.total.cure", { "statuses": L.t("fitting.sep.and").join(card.guard_cure.filter(func(id): return id not in base.guard_cure).map(func(id): return Status.display_name(id))) }))
	if card.flinch_percent > base.flinch_percent:
		lines.append(L.t("fitting.total.flinch"))

	if base.exhaust and not card.exhaust:
		lines.append(L.t("fitting.total.no_exhaust"))
	if card.power_damage > base.power_damage:
		lines.append(L.t("fitting.total.power_damage", { "times": str(card.power_damage / 100.0) }))
	if card.power_block > base.power_block:
		lines.append(L.t("fitting.total.power_block", { "times": str(card.power_block / 100.0) }))
	if card.first_card_percent > base.first_card_percent:
		lines.append(L.t("fitting.total.first_card", { "times": str(card.first_card_percent / 100.0) }))
	if card.self_cure.size() > base.self_cure.size():
		lines.append(L.t("fitting.total.self_cure_all") if "all" in card.self_cure else L.t("fitting.total.self_cure", { "statuses": L.t("fitting.sep.and").join(card.self_cure.filter(func(id): return id not in base.self_cure).map(func(id): return Status.display_name(id))) }))
	if card.reach != base.reach:
		lines.append(L.t("fitting.total.reach", { "reach": L.t("fitting.total.ranged") if card.reach >= Reach.RANGED else str(card.reach) }))
	return lines



static func chip(id: String, size: int = 20) -> Control:

	return Icons.chip(id, L.t("fitting.chip_title", { "grade": grade_name(id), "name": fitting_name(id) }), L.t("fitting.chip_text", { "text": fitting_text(id), "fit": fit_text(id), "price": sell_price(id) }), size,
		Grades.SHAPES[grade_of(id)], Grades.color(grade_of(id)))




static func fit_marks(id: String) -> Array:
	var info: Dictionary = FITTINGS.get(id, {})
	if info.is_empty() or info.get("junk", false):
		return []
	var marks:= []
	match info["kind"]:
		ATTACK:
			marks.append(["fit_attack", L.t("fitting.mark.attack")])
		BLOCK:
			marks.append(["fit_block", L.t("fitting.mark.block")])
		_:
			marks.append(["fit_any", L.t("fitting.mark.any")])
	if info.get("ranged", false):
		marks.append(["card_ranged", L.t("fitting.mark.ranged")])
	if info.get("short_reach", false):
		marks.append(["card_reach1", L.t("fitting.mark.short_reach")])
	if info.get("single", false):
		marks.append(["card_single_hit", L.t("fitting.mark.single")])

	if info.get("multi", false):
		marks.append(["crown_flurry", L.t("fitting.mark.multi")])
	if info.get("x_only", false):
		marks.append(["energy", L.t("fitting.mark.x")])
	if info.get("exhaust_only", false):
		marks.append(["card_exhaust", L.t("fitting.mark.exhaust")])
	if info.get("needs_target", false):
		marks.append(["card_single_target", L.t("fitting.mark.target")])
	if info.get("costly", false):
		marks.append(["energy", L.t("fitting.mark.costly")])
	return marks



static func fit_text(id: String) -> String:
	var marks:= fit_marks(id)
	if marks.is_empty():
		return L.t("fitting.mark.junk")

	return tag(id) + " " + L.t("fitting.sep.sentence").join(marks.map(func(mark): return mark[1]))



static func fit_row(id: String, size: int = 18) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.name = "FitMarks"
	row.add_theme_constant_override("separation", 1)
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.tooltip_text = fit_text(id)
	for mark in fit_marks(id):
		var icon:= Icons.chip(mark[0], mark[1], "", size)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	return row





static func new_flags() -> Array:
	var left:= {}
	for id in Run.fittings_seen:
		left[id] = int(left.get(id, 0)) + 1
	var flags: Array = []
	for id in Run.fittings:
		var known: int = int(left.get(id, 0))
		flags.append(known <= 0)
		if known > 0:
			left[id] = known - 1
	return flags



static func new_count() -> int:
	return new_flags().count(true)



static func mark_seen() -> void:
	Run.fittings_seen = Run.fittings.duplicate()



static func notice_for(ids: Array) -> String:
	var names: PackedStringArray = []
	for id in ids:
		if FITTINGS.has(id) and not is_junk(id):
			names.append(fitting_name(id))
	if names.is_empty():
		return ""
	if names.size() == 1:
		return L.t("fit.notice.one", { "name": names[0] })
	return L.t("fit.notice.many", { "n": names.size(), "names": L.t("card.dot").join(names) })



static func gained_notice(before: Array) -> String:
	var left:= {}
	for id in before:
		left[id] = int(left.get(id, 0)) + 1
	var gained: Array = []
	for id in Run.fittings:
		var had: int = int(left.get(id, 0))
		if had > 0:
			left[id] = had - 1
		else:
			gained.append(id)
	return notice_for(gained)
