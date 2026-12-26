class_name Events
extends RefCounted

const BattleScene:= preload("res://scripts/battle.gd")


























































const JACKPOT_CHANCE:= 15
const JACKPOT_LIMIT:= 3

const SAFE_GOLD:= 30
const SAFE_HP_PERCENT:= 10


const BIG_LIMIT:= 2
const LESSONS:= ["lesson_stance", "lesson_stand", "lesson_cry", "lesson_read", "lesson_reckless", "lesson_command"]


const COLLECTOR_TYPE:= "albrecht"
const COLLECTOR_HP:= 60
const COLLECTOR_HP_PER_TIER:= 36
const COLLECTOR_AGAIN_HP_PERCENT:= 20
const COLLECTOR_GUARDS_MAX:= 4

const EVENTS:= {


	"collector": {
		"name": "event.collector.name", "special": true, "no_escape": true, "collector": true,
		"text": "event.collector.text",
		"choices": [
			{ "name": "event.collector.choices.0.name", "effects": [{ "type": "seize" }] },
			{ "name": "event.collector.choices.1.name", "pick": { "not_keystone": true, "pays_debt": true }, "effects": [{ "type": "hand_over", "who": "p" }] },
			{ "name": "event.collector.choices.2.name", "effects": [{ "type": "battle", "key": "collector_fight" }] },
		],
	},

	"loan_due": {
		"name": "event.loan_due.name", "special": true, "no_escape": true, "loan_collector": true,
		"text": "event.loan_due.text",
		"choices": [
			{ "name": "event.loan_due.choices.0.name", "effects": [{ "type": "battle", "key": "loan_fight" }] },
		],
	},

	"quest_well": {
		"name": "event.quest_well.name", "special": true, "no_escape": true,
		"text": "event.quest_well.text",
		"choices": [
			{ "name": "event.quest_well.choices.0.name", "effects": [{ "type": "quest_well" }] },
		],
	},

	"smith_master": {
		"name": "event.smith_master.name", "jackpot": true, "give": true,
		"text": "event.smith_master.text",
		"choices": [
			{ "name": "event.smith_master.choices.0.name", "pick": {}, "effects": [{ "type": "gold", "amount": -50 }, { "type": "damage", "amount": 2, "who": "p" }] },
			{ "name": "event.smith_master.choices.1.name", "pick": {}, "effects": [{ "type": "lose_item" }, { "type": "damage", "amount": 2, "who": "p" }] },
			{ "name": "event.smith_master.choices.2.name", "pick": {}, "effects": [{ "type": "gold", "amount": -50 }, { "type": "armor", "amount": 6, "who": "p" }] },
			{ "name": "event.smith_master.choices.3.name", "pick": {}, "effects": [{ "type": "lose_item" }, { "type": "armor", "amount": 6, "who": "p" }] },
			{ "name": "event.smith_master.choices.4.name", "pick": {}, "effects": [{ "type": "gold", "amount": -50 }, { "type": "max_hp", "amount": 10, "who": "p" }] },
			{ "name": "event.smith_master.choices.5.name", "pick": {}, "effects": [{ "type": "lose_item" }, { "type": "max_hp", "amount": 10, "who": "p" }] },
			{ "name": "event.smith_master.choices.6.name", "safe": true, "effects": [] },
		],
	},
	"buried_chest": {
		"name": "event.buried_chest.name", "jackpot": true, "fines": true, "fits": true,
		"text": "event.buried_chest.text",
		"choices": [
			{ "name": "event.buried_chest.choices.0.name", "effects": [{ "type": "next_fatigue", "amount": 2 }, { "type": "gold", "amount": 120 }] },
			{ "name": "event.buried_chest.choices.1.name", "effects": [{ "type": "next_fatigue", "amount": 2 }, { "type": "item", "key": "fine1" }] },
			{ "name": "event.buried_chest.choices.2.name", "effects": [{ "type": "next_fatigue", "amount": 2 }, { "type": "item", "key": "fine2" }] },
			{ "name": "event.buried_chest.choices.3.name", "effects": [{ "type": "next_fatigue", "amount": 2 }, { "type": "item", "key": "fine3" }] },
			{ "name": "event.buried_chest.choices.4.name", "effects": [{ "type": "next_fatigue", "amount": 2 }, { "type": "fittings" }] },
			{ "name": "event.buried_chest.choices.5.name", "safe": true, "effects": [] },
		],
	},
	"feast": {
		"name": "event.feast.name", "jackpot": true,
		"text": "event.feast.text",
		"choices": [
			{ "name": "event.feast.choices.0.name", "effects": [{ "type": "next_statuses", "statuses": { "weak": 1 } }, { "type": "heal_full", "who": "all" }, { "type": "merit", "amount": 1, "who": "all" }] },
			{ "name": "event.feast.choices.1.name", "effects": [{ "type": "gold", "amount": -40, "scale": [{ "traits": ["glutton"], "percent": 200 }] }, { "type": "heal_full", "who": "all" }, { "type": "merit", "amount": 1, "who": "all" }] },
			{ "name": "event.feast.choices.2.name", "safe": true, "effects": [] },

			{ "name": "event.feast.choices.3.name", "needs": { "traits": ["drunk"] }, "effects": [{ "type": "afflict", "who": "h", "statuses": { "weak": 1 }, "battles": 1 }, { "type": "merit", "amount": 2, "who": "h" }, { "type": "gold", "amount": 30 }] },
		],
	},
	"armorer": {
		"name": "event.armorer.name", "jackpot": true, "wares": true, "give": "fine",
		"text": "event.armorer.text",
		"choices": [
			{ "name": "event.armorer.choices.0.name", "effects": [{ "type": "gold", "amount": -90 }, { "type": "item", "key": "ware1" }] },
			{ "name": "event.armorer.choices.1.name", "effects": [{ "type": "gold", "amount": -90 }, { "type": "item", "key": "ware2" }] },
			{ "name": "event.armorer.choices.2.name", "effects": [{ "type": "gold", "amount": -90 }, { "type": "item", "key": "ware3" }] },
			{ "name": "event.armorer.choices.3.name", "effects": [{ "type": "lose_item" }, { "type": "item", "key": "ware1" }] },
			{ "name": "event.armorer.choices.4.name", "effects": [{ "type": "lose_item" }, { "type": "item", "key": "ware2" }] },
			{ "name": "event.armorer.choices.5.name", "effects": [{ "type": "lose_item" }, { "type": "item", "key": "ware3" }] },
			{ "name": "event.armorer.choices.6.name", "safe": true, "effects": [] },
		],
	},
	"sword_master": {
		"name": "event.sword_master.name", "jackpot": true, "lessons": true,
		"text": "event.sword_master.text",
		"choices": [
			{ "name": "event.sword_master.choices.0.name", "pick": {}, "effects": [{ "type": "gold", "amount": -60 }, { "type": "teach", "key": "lesson1", "who": "p" }] },
			{ "name": "event.sword_master.choices.1.name", "pick": {}, "effects": [{ "type": "gold", "amount": -60 }, { "type": "teach", "key": "lesson2", "who": "p" }] },
			{ "name": "event.sword_master.choices.2.name", "pick": {}, "effects": [{ "type": "gold", "amount": -60 }, { "type": "teach", "key": "lesson3", "who": "p" }] },
			{ "name": "event.sword_master.choices.3.name", "pick": {}, "effects": [{ "type": "scar", "who": "p" }, { "type": "teach", "key": "lesson1", "who": "p" }] },
			{ "name": "event.sword_master.choices.4.name", "pick": {}, "effects": [{ "type": "scar", "who": "p" }, { "type": "teach", "key": "lesson2", "who": "p" }] },
			{ "name": "event.sword_master.choices.5.name", "pick": {}, "effects": [{ "type": "scar", "who": "p" }, { "type": "teach", "key": "lesson3", "who": "p" }] },
			{ "name": "event.sword_master.choices.6.name", "safe": true, "effects": [] },
		],
	},

	"duel": {
		"name": "event.duel.name", "layer": 2, "big": true, "foe": true,
		"text": "event.duel.text",
		"choices": [
			{ "name": "event.duel.choices.0.name", "pick": { "living": true, "refuse": ["coward"] }, "effects": [{ "type": "duel", "who": "p" }] },
			{ "name": "event.duel.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"necromancer_deal": {
		"name": "event.necromancer_deal.name", "layer": 3, "big": true, "once": true, "magic": true, "necro": true, "condition": "fallen_room",
		"text": "event.necromancer_deal.text",
		"choices": [
			{ "name": "event.necromancer_deal.choices.0.name", "pick_fallen": true, "pick": { "living": true },
				"effects": [{ "type": "max_hp_percent", "amount": -30, "who": "p" }, { "type": "revive" }] },
			{ "name": "event.necromancer_deal.choices.1.name", "effects": [{ "type": "battle", "key": "necro" }] },
			{ "name": "event.necromancer_deal.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"rumor": {
		"name": "event.rumor.name", "layer": 1, "big": true, "once": true, "rumor": true, "condition": "rumor",
		"text": "event.rumor.text",
		"choices": [
			{ "name": "event.rumor.choices.0.name", "effects": [{ "type": "change_calamity" }, { "type": "gold", "amount": 80 }] },
			{ "name": "event.rumor.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"witch_potion": {
		"name": "event.witch_potion.name", "layer": 2, "big": true, "magic": true, "condition": "below5",
		"text": "event.witch_potion.text",
		"choices": [
			{ "name": "event.witch_potion.choices.0.name", "pick": { "max_tier": 4, "living": true }, "effects": [{ "type": "gold", "amount": -30 },
				{ "type": "gamble", "chance": 60, "win": [{ "type": "promote", "who": "p" }], "lose": [{ "type": "bad_trait", "who": "p" }], "odds": [{ "traits": ["sickly"], "plus": -20, "who": "p" }] }] },
			{ "name": "event.witch_potion.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"drifters": {
		"name": "event.drifters.name", "layer": 2, "big": true, "drifters": true, "joins": true,
		"text": "event.drifters.text",
		"choices": [
			{ "name": "event.drifters.choices.0.name", "hide_room": 2, "effects": [{ "type": "wage_double", "amount": 3 }, { "type": "join_all" }] },
			{ "name": "event.drifters.choices.1.name", "effects": [{ "type": "hire", "key": 0 }] },
			{ "name": "event.drifters.choices.2.name", "effects": [{ "type": "hire", "key": 1 }] },
			{ "name": "event.drifters.choices.3.name", "effects": [{ "type": "hire", "key": 2 }] },
			{ "name": "event.drifters.choices.4.name", "safe": true, "effects": [] },
		],
	},
	"ambush": {
		"name": "event.ambush.name", "big": true, "ambush": true,
		"text": "event.ambush.text",
		"choices": [
			{ "name": "event.ambush.choices.0.name", "effects": [{ "type": "next_statuses", "statuses": { "vulnerable": 1 } }, { "type": "battle", "key": "ambush" }] },
			{ "name": "event.ambush.choices.1.name", "safe": true, "effects": [{ "type": "gold", "amount": -25 }] },
			{ "name": "event.ambush.choices.2.name", "effects": [{ "type": "gamble", "chance": 60, "win": [], "lose": [{ "type": "lose_stash", "amount": 2 }] }] },

			{ "name": "event.ambush.choices.3.name", "needs": { "traits": ["sharp_eyed"] }, "effects": [{ "type": "battle", "key": "ambush" }] },
			{ "name": "event.ambush.choices.4.name", "needs": { "traits": ["rearguard"] }, "effects": [{ "type": "pass", "text": "event.ambush.choices.4.effects.0.text" }] },
		],
	},
	"desertion": {
		"name": "event.desertion.name", "big": true, "condition": "can_desert", "a": "leaver",
		"text": "event.desertion.text",
		"choices": [
			{ "name": "event.desertion.choices.0.name", "effects": [{ "type": "gold", "amount": -40 }, { "type": "wage", "amount": 2, "who": "a" }, { "type": "stay", "who": "a" }] },
			{ "name": "event.desertion.choices.1.name", "effects": [{ "type": "tier_gold", "amount": 15, "who": "a" }, { "type": "leave", "who": "a" }] },
			{ "name": "event.desertion.choices.2.name", "safe": true, "effects": [{ "type": "hp_percent", "amount": -10, "who": "all" }, { "type": "stay", "who": "a" }] },

			{ "name": "event.desertion.choices.3.name", "needs": { "traits": ["lonely"], "who": "a" }, "effects": [{ "type": "stay", "who": "a" }] },
		],
	},

	"battlefield": {
		"name": "event.battlefield.name", "layer": 1, "item": "fine", "fines": true,
		"text": "event.battlefield.text",
		"choices": [
			{ "name": "event.battlefield.choices.0.name", "effects": [{ "type": "item" }, { "type": "hp_percent", "amount": -30, "who": "front" }] },
			{ "name": "event.battlefield.choices.1.name", "effects": [] },

			{ "name": "event.battlefield.choices.2.name", "needs": { "traits": ["greedy"] }, "effects": [{ "type": "item" }, { "type": "item", "key": "fine1" }, { "type": "hp_percent", "amount": -30, "who": "front" }, { "type": "next_fatigue", "amount": 2 }] },
		],
	},
	"deserter": {
		"name": "event.deserter.name", "layer": 1, "recruit": "above", "joins": true,
		"text": "event.deserter.text",
		"choices": [
			{ "name": "event.deserter.choices.0.name", "effects": [{ "type": "recruit" }] },
			{ "name": "event.deserter.choices.1.name", "effects": [{ "type": "gold", "amount": 80 }] },
			{ "name": "event.deserter.choices.2.name", "effects": [] },
		],
	},
	"raise": {
		"name": "event.raise.name", "layer": 2, "condition": "tier3", "a": "highest",
		"text": "event.raise.text",
		"choices": [
			{ "name": "event.raise.choices.0.name", "effects": [
				{ "type": "wage", "amount": 5, "who": "a", "scale": [{ "traits": ["greedy"], "percent": 160, "who": "a" }] }, { "type": "max_hp_percent", "amount": 20, "who": "a" }] },
			{ "name": "event.raise.choices.1.name", "safe": true, "effects": [{ "type": "afflict", "who": "a", "statuses": { "weak": 1 }, "battles": 1 }] },
		],
	},
	"plague": {
		"name": "event.plague.name", "layer": 2,
		"text": "event.plague.text",
		"choices": [
			{ "name": "event.plague.choices.0.name", "memory": true, "effects": [
				{ "type": "next_statuses", "statuses": { "poison": 4 } }, { "type": "gold", "amount": 100 }] },
			{ "name": "event.plague.choices.1.name", "effects": [] },

			{ "name": "event.plague.choices.2.name", "needs": { "traits": ["iron_stomach", "tough"] }, "effects": [{ "type": "afflict", "who": "h", "statuses": { "weak": 1 }, "battles": 1 }, { "type": "gold", "amount": 100 }] },
		],
	},
	"apothecary": {
		"name": "event.apothecary.name", "a": "random",
		"text": "event.apothecary.text",
		"choices": [
			{ "name": "event.apothecary.choices.0.name", "effects": [
				{ "type": "max_hp_percent", "amount": -20, "who": "a" }, { "type": "damage", "amount": 3, "who": "a" }] },
			{ "name": "event.apothecary.choices.1.name", "effects": [] },

			{ "name": "event.apothecary.choices.2.name", "needs": { "backgrounds": ["peddler"] }, "effects": [{ "type": "max_hp_percent", "amount": -10, "who": "a" }, { "type": "damage", "amount": 3, "who": "a" }] },
		],
	},
	"veteran": {
		"name": "event.veteran.name", "layer": 1, "condition": "below5", "a": "lowest",
		"text": "event.veteran.text",
		"choices": [
			{ "name": "event.veteran.choices.0.name", "effects": [
				{ "type": "gold", "amount": -40 }, { "type": "promote", "who": "a" }] },
			{ "name": "event.veteran.choices.1.name", "effects": [] },
		],
	},
	"heavy_loot": {
		"name": "event.heavy_loot.name",
		"text": "event.heavy_loot.text",
		"choices": [
			{ "name": "event.heavy_loot.choices.0.name", "effects": [
				{ "type": "next_fatigue", "amount": 3 }, { "type": "win_gold", "amount": 120 }] },
			{ "name": "event.heavy_loot.choices.1.name", "effects": [] },

			{ "name": "event.heavy_loot.choices.2.name", "needs": { "traits": ["big_boned", "tough"] }, "effects": [{ "type": "next_fatigue", "amount": 1 }, { "type": "win_gold", "amount": 120 }] },
		],
	},
	"dice": {
		"name": "event.dice.name", "layer": 1,
		"text": "event.dice.text",
		"choices": [
			{ "name": "event.dice.choices.0.name", "effects": [{ "type": "bet", "chance": 50, "odds": [{ "traits": ["sharp_eyed"], "plus": 15 }] }] },
			{ "name": "event.dice.choices.1.name", "effects": [] },
		],
	},
	"wounded_knight": {
		"name": "event.wounded_knight.name", "layer": 2, "item": "fine_armor", "knight": true, "joins": true,
		"text": "event.wounded_knight.text",
		"choices": [
			{ "name": "event.wounded_knight.choices.0.name", "memory": true, "effects": [{ "type": "gold", "amount": -40 }, { "type": "item" }] },
			{ "name": "event.wounded_knight.choices.1.name", "effects": [{ "type": "recruit", "key": "knight" }] },
			{ "name": "event.wounded_knight.choices.2.name", "effects": [] },
		],
	},
	"cliff": {
		"name": "event.cliff.name",
		"text": "event.cliff.text",
		"choices": [
			{ "name": "event.cliff.choices.0.name", "memory": true, "effects": [{ "type": "hp_percent", "amount": -20, "who": "all", "scale": [{ "traits": ["clumsy"], "percent": 150 }] }, { "type": "skip_wages", "amount": 2 }] },
			{ "name": "event.cliff.choices.1.name", "effects": [] },

			{ "name": "event.cliff.choices.2.name", "needs": { "traits": ["nimble"] }, "effects": [{ "type": "hp_percent", "amount": -10, "who": "all" }, { "type": "skip_wages", "amount": 2 }] },
		],
	},

	"eve": {
		"name": "event.eve.name", "layer": 3,
		"text": "event.eve.text",
		"choices": [
			{ "name": "event.eve.choices.0.name", "memory": true, "effects": [{ "type": "next_fatigue", "amount": 1 }, { "type": "merit", "amount": 2, "who": "all" }, { "type": "dread", "traits": ["coward"] }] },
			{ "name": "event.eve.choices.1.name", "effects": [{ "type": "hp_percent", "amount": 30, "who": "all" }] },

			{ "name": "event.eve.choices.2.name", "safe": true, "effects": [{ "type": "night_watch" }] },

			{ "name": "event.eve.choices.3.name", "needs": { "backgrounds": ["performer"] }, "effects": [{ "type": "hp_percent", "amount": 20, "who": "all" }, { "type": "merit", "amount": 1, "who": "all" }] },
		],
	},
	"refugees": {
		"name": "event.refugees.name", "layer": 3, "recruit": 4, "joins": true,
		"text": "event.refugees.text",
		"choices": [
			{ "name": "event.refugees.choices.0.name", "memory": true, "effects": [{ "type": "next_statuses", "statuses": { "vulnerable": 1 } }, { "type": "gold", "amount": 150 }] },
			{ "name": "event.refugees.choices.1.name", "effects": [{ "type": "recruit" }] },
			{ "name": "event.refugees.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"camp_ruins": {
		"name": "event.camp_ruins.name", "layer": 3, "item": "fine", "fits": 1,
		"text": "event.camp_ruins.text",
		"choices": [
			{ "name": "event.camp_ruins.choices.0.name", "effects": [{ "type": "item" }, { "type": "fittings" },
				{ "type": "gamble", "chance": 70, "win": [], "lose": [{ "type": "hp_percent", "amount": -20, "who": "all" }], "odds": [{ "traits": ["careful"], "plus": 20 }] }] },
			{ "name": "event.camp_ruins.choices.1.name", "effects": [{ "type": "merit", "amount": 1, "who": "all" }] },
			{ "name": "event.camp_ruins.choices.2.name", "safe": true, "effects": [] },
		],
	},



	"parcel_1": {
		"name": "event.parcel_1.name", "layer": 1, "chain": "parcel", "step": 1,
		"text": "event.parcel_1.text",
		"choices": [
			{ "name": "event.parcel_1.choices.0.name", "effects": [{ "type": "chain_start", "layer": 2, "next": "parcel_2", "note": "event.parcel_1.choices.0.effects.0.note" }] },
			{ "name": "event.parcel_1.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"parcel_2": {
		"name": "event.parcel_2.name", "layer": 2, "chain": "parcel", "step": 2, "relic": true,
		"text": "event.parcel_2.text",
		"choices": [
			{ "name": "event.parcel_2.choices.0.name", "effects": [{ "type": "gold", "amount": 150 }] },
			{ "name": "event.parcel_2.choices.1.name", "effects": [{ "type": "gamble", "chance": 50, "win": [{ "type": "item", "key": "relic" }], "lose": [{ "type": "gold", "amount": 20 }] }] },
			{ "name": "event.parcel_2.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"avenge_1": {
		"name": "event.avenge_1.name", "layer": 1, "chain": "avenge", "step": 1, "recruit": 1,
		"text": "event.avenge_1.text",
		"choices": [
			{ "name": "event.avenge_1.choices.0.name", "memory": true, "effects": [{ "type": "recruit", "if_room": true },
				{ "type": "chain_start", "layer": 2, "next": "avenge_2", "note": "event.avenge_1.choices.0.effects.1.note" }] },
			{ "name": "event.avenge_1.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"avenge_2": {
		"name": "event.avenge_2.name", "layer": 2, "chain": "avenge", "step": 2, "avenge": true,
		"text": "event.avenge_2.text",
		"choices": [
			{ "name": "event.avenge_2.choices.0.name", "effects": [{ "type": "battle", "key": "avenge" }] },
			{ "name": "event.avenge_2.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"orphan_1": {
		"name": "event.orphan_1.name", "layer": 1, "chain": "orphan", "step": 1, "joins": true,
		"text": "event.orphan_1.text",
		"choices": [
			{ "name": "event.orphan_1.choices.0.name", "memory": true, "effects": [{ "type": "orphan" },
				{ "type": "chain_start", "layer": 2, "next": "orphan_2", "note": "event.orphan_1.choices.0.effects.1.note" }] },
			{ "name": "event.orphan_1.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"orphan_2": {
		"name": "event.orphan_2.name", "layer": 2, "chain": "orphan", "step": 2, "kids": true,
		"text": "event.orphan_2.text",
		"choices": [
			{ "name": "event.orphan_2.choices.0.name", "effects": [{ "type": "recruit", "key": "kid1" }, { "type": "chain_next", "layer": 3, "next": "orphan_3", "note": "event.orphan_2.choices.0.effects.1.note" }] },
			{ "name": "event.orphan_2.choices.1.name", "effects": [{ "type": "recruit", "key": "kid2" }, { "type": "chain_next", "layer": 3, "next": "orphan_3", "note": "event.orphan_2.choices.1.effects.1.note" }] },
			{ "name": "event.orphan_2.choices.2.name", "effects": [{ "type": "recruit", "key": "kid3" }, { "type": "chain_next", "layer": 3, "next": "orphan_3", "note": "event.orphan_2.choices.2.effects.1.note" }] },
			{ "name": "event.orphan_2.choices.3.name", "safe": true, "effects": [{ "type": "gold", "amount": 60 }] },
		],
	},
	"orphan_3": {
		"name": "event.orphan_3.name", "layer": 3, "chain": "orphan", "step": 3, "condition": "foundling", "a": "foundling",
		"text": "event.orphan_3.text",
		"choices": [
			{ "name": "event.orphan_3.choices.0.name", "safe": true, "effects": [{ "type": "promote", "who": "a" }, { "type": "epithet", "who": "a", "id": "foundling" }] },
		],
	},

	"poach": {
		"name": "event.poach.name", "layer": 1, "condition": "can_desert", "a": "leaver",
		"text": "event.poach.text",
		"choices": [
			{ "name": "event.poach.choices.0.name", "effects": [{ "type": "tier_gold", "amount": 50, "who": "a" }, { "type": "leave", "who": "a" }] },
			{ "name": "event.poach.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"broken_wagon": {
		"name": "event.broken_wagon.name", "layer": 1, "fits": 1, "common": true,
		"text": "event.broken_wagon.text",
		"choices": [
			{ "name": "event.broken_wagon.choices.0.name", "effects": [{ "type": "next_fatigue", "amount": 1 }, { "type": "fittings" }, { "type": "consumable", "id": "cs_peddler_tally" }] },
			{ "name": "event.broken_wagon.choices.1.name", "effects": [{ "type": "town_markup", "amount": 30 }, { "type": "gold", "amount": 70 }, { "type": "item", "key": "common" }] },
			{ "name": "event.broken_wagon.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"old_armory": {
		"name": "event.old_armory.name", "layer": 1, "fines": true, "guards": true,
		"text": "event.old_armory.text",
		"choices": [
			{ "name": "event.old_armory.choices.0.name", "effects": [{ "type": "gamble", "chance": 60, "odds": [{ "backgrounds": ["convict"], "plus": 20 }],
				"win": [{ "type": "item", "key": "fine1" }, { "type": "item", "key": "fine2" }], "lose": [{ "type": "battle", "key": "guards" }] }] },
			{ "name": "event.old_armory.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"arm_wrestle": {
		"name": "event.arm_wrestle.name", "layer": 1,
		"text": "event.arm_wrestle.text",
		"choices": [
			{ "name": "event.arm_wrestle.choices.0.name", "pick": { "living": true }, "effects": [{ "type": "contest", "who": "p", "gold": 80, "hp_percent": 30, "odds": [{ "traits": ["strong"], "set": 100, "who": "p" }] }] },
			{ "name": "event.arm_wrestle.choices.1.name", "safe": true, "effects": [] },
		],
	},

	"confessor": {
		"name": "event.confessor.name", "layer": 2, "condition": "has_bad_trait",
		"text": "event.confessor.text",
		"choices": [
			{ "name": "event.confessor.choices.0.name", "pick": { "bad_trait": true }, "effects": [{ "type": "gold", "amount": -60 }, { "type": "remove_bad_trait", "who": "p" }] },
			{ "name": "event.confessor.choices.1.name", "pick": { "bad_trait": true }, "effects": [{ "type": "max_hp_percent", "amount": -10, "who": "p" }, { "type": "remove_bad_trait", "who": "p" }] },
			{ "name": "event.confessor.choices.2.name", "safe": true, "effects": [] },

			{ "name": "event.confessor.choices.3.name", "needs": { "backgrounds": ["monk"] }, "pick": { "bad_trait": true }, "effects": [{ "type": "gold", "amount": -20 }, { "type": "remove_bad_trait", "who": "p" }] },
		],
	},
	"fever": {
		"name": "event.fever.name", "layer": 2, "condition": "can_desert", "a": "leaver",
		"text": "event.fever.text",
		"choices": [
			{ "name": "event.fever.choices.0.name", "effects": [{ "type": "afflict", "who": "a", "statuses": { "weak": 2 }, "battles": 2, "fever": true }] },
			{ "name": "event.fever.choices.1.name", "safe": true, "effects": [{ "type": "gold", "amount": -30 }] },
			{ "name": "event.fever.choices.2.name", "effects": [{ "type": "leave", "who": "a" }, { "type": "gold", "amount": 40 }] },
		],
	},
	"tax": {
		"name": "event.tax.name", "layer": 2, "taxmen": true,
		"text": "event.tax.text",
		"choices": [
			{ "name": "event.tax.choices.0.name", "effects": [{ "type": "gold_percent", "amount": -30 }, { "type": "pass", "text": "event.tax.choices.0.effects.1.text" }] },
			{ "name": "event.tax.choices.1.name", "effects": [{ "type": "battle", "key": "taxmen" }] },
			{ "name": "event.tax.choices.2.name", "safe": true, "effects": [{ "type": "gold", "amount": -25 }] },

			{ "name": "event.tax.choices.3.name", "needs": { "backgrounds": ["guardsman"] }, "effects": [{ "type": "gold_percent", "amount": -15 }, { "type": "pass", "text": "event.tax.choices.0.effects.1.text" }] },
		],
	},
	"unfitter": {
		"name": "event.unfitter.name", "layer": 2, "condition": "has_fitted",
		"text": "event.unfitter.text",
		"choices": [
			{ "name": "event.unfitter.choices.0.name", "again": true, "pick": { "fitted": true }, "effects": [{ "type": "gold", "amount": -30 }, { "type": "unfit", "who": "p" }] },
			{ "name": "event.unfitter.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"feud": {
		"name": "event.feud.name", "layer": 2, "condition": "two_mercs", "a": "random", "b": "random",
		"text": "event.feud.text",
		"choices": [
			{ "name": "event.feud.choices.0.name", "effects": [{ "type": "wage", "amount": 3, "who": "b" }, { "type": "damage", "amount": 2, "who": "a" }] },
			{ "name": "event.feud.choices.1.name", "effects": [{ "type": "wage", "amount": 3, "who": "a" }, { "type": "damage", "amount": 2, "who": "b" }] },
			{ "name": "event.feud.choices.2.name", "safe": true, "effects": [{ "type": "afflict", "who": "a", "statuses": { "weak": 1 }, "battles": 1 },
				{ "type": "afflict", "who": "b", "statuses": { "weak": 1 }, "battles": 1 }] },
		],
	},

	"clue": {
		"name": "event.clue.name", "layer": 3,
		"text": "event.clue.text",
		"choices": [
			{ "name": "event.clue.choices.0.name", "effects": [{ "type": "gold", "amount": -100 }, { "type": "final_vulnerable", "amount": 2 }] },
			{ "name": "event.clue.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"last_muster": {
		"name": "event.last_muster.name", "layer": 3, "muster": true, "joins": true,
		"text": "event.last_muster.text",
		"choices": [
			{ "name": "event.last_muster.choices.0.name", "effects": [{ "type": "recruit", "key": "muster" }] },
			{ "name": "event.last_muster.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"graves": {
		"name": "event.graves.name", "layer": 3, "condition": "has_fallen", "item": "fine",
		"text": "event.graves.text",
		"choices": [
			{ "name": "event.graves.choices.0.name", "memory": true, "effects": [{ "type": "merit_per_fallen", "max": 3 }] },
			{ "name": "event.graves.choices.1.name", "effects": [{ "type": "next_statuses", "statuses": { "weak": 1 } }, { "type": "item" }] },
			{ "name": "event.graves.choices.2.name", "safe": true, "effects": [] },

			{ "name": "event.graves.choices.3.name", "needs": { "backgrounds": ["gravedigger"] }, "effects": [{ "type": "next_fatigue", "amount": 1 }, { "type": "item" }] },
		],
	},

	"late_bloomer": {
		"name": "event.late_bloomer.name", "condition": "few_traits", "a": "few_traits", "bloom": true,
		"text": "event.late_bloomer.text",
		"choices": [
			{ "name": "event.late_bloomer.choices.0.name", "effects": [{ "type": "wage", "amount": 2, "who": "a" }, { "type": "give_trait", "who": "a", "key": "bloom" }] },
			{ "name": "event.late_bloomer.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"barter": {
		"name": "event.barter.name", "condition": "barter", "barter": true,
		"text": "event.barter.text",
		"choices": [
			{ "name": "event.barter.choices.0.name", "effects": [{ "type": "swap_supply", "key": "s1" }] },
			{ "name": "event.barter.choices.1.name", "effects": [{ "type": "swap_supply", "key": "s2" }] },
			{ "name": "event.barter.choices.2.name", "safe": true, "effects": [] },
		],
	},


	"surplus": {
		"name": "event.surplus.name", "layer": 1, "condition": "offer", "offer": { "n1": "normal", "r1": "rare" },
		"text": "event.surplus.text",
		"choices": [
			{ "name": "event.surplus.choices.0.name", "effects": [{ "type": "gold", "amount": -60, "scale": [{ "traits": ["thrifty"], "percent": 80 }] }, { "type": "supply", "key": "n1" }] },
			{ "name": "event.surplus.choices.1.name", "effects": [{ "type": "gold", "amount": -100, "scale": [{ "traits": ["thrifty"], "percent": 80 }] }, { "type": "supply", "key": "r1" }] },
			{ "name": "event.surplus.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"cursed_banner": {
		"name": "event.cursed_banner.name", "condition": "offer", "offer": { "n1": "normal" },
		"text": "event.cursed_banner.text",
		"choices": [
			{ "name": "event.cursed_banner.choices.0.name", "effects": [{ "type": "next_statuses", "statuses": { "weak": 1 } }, { "type": "supply", "key": "n1" }] },
			{ "name": "event.cursed_banner.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"sutler": {
		"name": "event.sutler.name", "condition": "offer", "offer": { "n1": "normal", "n2": "normal" },
		"text": "event.sutler.text",
		"choices": [
			{ "name": "event.sutler.choices.0.name", "effects": [{ "type": "lose_items", "amount": 2 }, { "type": "supply", "key": "n1" }] },
			{ "name": "event.sutler.choices.1.name", "effects": [{ "type": "lose_items", "amount": 2 }, { "type": "supply", "key": "n2" }] },
			{ "name": "event.sutler.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"gambling_den": {
		"name": "event.gambling_den.name", "layer": 2, "condition": "offer", "offer": { "r1": "rare" }, "stake": true,
		"text": "event.gambling_den.text",
		"choices": [
			{ "name": "event.gambling_den.choices.0.name", "effects": [{ "type": "gold", "amount": -70 }, { "type": "gamble", "chance": 50, "win": [{ "type": "supply", "key": "r1" }], "lose": [], "odds": [{ "traits": ["sharp_eyed"], "plus": 15 }] }] },
			{ "name": "event.gambling_den.choices.1.name", "effects": [{ "type": "gamble", "chance": 50, "win": [{ "type": "supply", "key": "r1" }], "lose": [{ "type": "lose_supply", "key": "stake" }], "odds": [{ "traits": ["sharp_eyed"], "plus": 15 }] }] },
			{ "name": "event.gambling_den.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"envoy": {
		"name": "event.envoy.name", "layer": 2, "condition": "offer", "offer": { "r1": "rare" }, "envoy": true,
		"text": "event.envoy.text",
		"choices": [
			{ "name": "event.envoy.choices.0.name", "effects": [{ "type": "battle", "key": "envoy" }] },
			{ "name": "event.envoy.choices.1.name", "safe": true, "effects": [] },
		],
	},
	"barrow": {
		"name": "event.barrow.name", "layer": 3, "condition": "offer", "offer": { "e1": "epic" },
		"text": "event.barrow.text",
		"choices": [
			{ "name": "event.barrow.choices.0.name", "pick": { "living": true }, "effects": [{ "type": "scar", "who": "p" }, { "type": "hp_percent", "amount": -20, "who": "all" }, { "type": "supply", "key": "e1" }] },
			{ "name": "event.barrow.choices.1.name", "safe": true, "effects": [] },

			{ "name": "event.barrow.choices.2.name", "needs": { "backgrounds": ["gravedigger"] }, "effects": [{ "type": "scar", "who": "h" }, { "type": "supply", "key": "e1" }] },
		],
	},



	"guild_head": {
		"name": "event.guild_head.name", "layer": 2, "and_later": true, "condition": "guild_room", "a": "highest_leaver", "pledges": true,
		"text": "event.guild_head.text",
		"choices": [
			{ "name": "event.guild_head.choices.0.name", "effects": [{ "type": "gold", "amount": -200, "guild_fee": true }, { "type": "party_room" }] },
			{ "name": "event.guild_head.choices.1.name", "effects": [{ "type": "pledge", "key": "pledge1" }, { "type": "party_room" }] },
			{ "name": "event.guild_head.choices.2.name", "hide_unless": "pledge2", "effects": [{ "type": "pledge", "key": "pledge2" }, { "type": "party_room" }] },
			{ "name": "event.guild_head.choices.3.name", "hide_unless": "pledge3", "effects": [{ "type": "pledge", "key": "pledge3" }, { "type": "party_room" }] },
			{ "name": "event.guild_head.choices.4.name", "effects": [{ "type": "leave", "who": "a" }, { "type": "gold", "amount": 150 }, { "type": "party_room" }] },
			{ "name": "event.guild_head.choices.5.name", "safe": true, "effects": [] },
		],
	},


	"sword_drifter": {
		"name": "event.sword_drifter.name", "layer": 2, "and_later": true, "taught": { "taught1": "fine" },
		"text": "event.sword_drifter.text",
		"choices": [
			{ "name": "event.sword_drifter.choices.0.name", "pick": { "taught": "taught1" }, "effects": [{ "type": "gold", "amount": -60 }, { "type": "teach", "key": "taught1", "who": "p" }] },
			{ "name": "event.sword_drifter.choices.1.name", "pick": { "taught": "taught1", "living": true }, "effects": [{ "type": "hp_percent", "amount": -20, "who": "p" }, { "type": "teach", "key": "taught1", "who": "p" }] },
			{ "name": "event.sword_drifter.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"old_archer": {
		"name": "event.old_archer.name", "layer": 2, "and_later": true, "condition": "bow", "taught": { "taught1": "rare", "taught2": "fine" },
		"text": "event.old_archer.text",
		"choices": [
			{ "name": "event.old_archer.choices.0.name", "pick": { "taught": "taught1", "line": "弓" }, "effects": [{ "type": "afflict", "who": "p", "statuses": { "weak": 1 }, "battles": 2 }, { "type": "teach", "key": "taught1", "who": "p" }] },
			{ "name": "event.old_archer.choices.1.name", "pick": { "taught": "taught2" }, "effects": [{ "type": "gold", "amount": -100 }, { "type": "teach", "key": "taught2", "who": "p" }] },
			{ "name": "event.old_archer.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"abbey_manual": {
		"name": "event.abbey_manual.name", "layer": 2, "and_later": true, "taught": { "taught1": "any", "taught2": "any" },
		"text": "event.abbey_manual.text",
		"choices": [
			{ "name": "event.abbey_manual.choices.0.name", "pick": { "taught": "taught1" }, "effects": [{ "type": "gold", "amount": -120, "scale": [{ "backgrounds": ["monk"], "percent": 50 }] }, { "type": "teach", "key": "taught1", "who": "p" }] },
			{ "name": "event.abbey_manual.choices.1.name", "pick": { "taught": "taught2" }, "effects": [{ "type": "gold", "amount": -120, "scale": [{ "backgrounds": ["monk"], "percent": 50 }] }, { "type": "teach", "key": "taught2", "who": "p" }] },
			{ "name": "event.abbey_manual.choices.2.name", "safe": true, "effects": [] },
		],
	},
	"brawl_master": {
		"name": "event.brawl_master.name", "layer": 2, "and_later": true, "taught": { "taught1": "low" },
		"text": "event.brawl_master.text",
		"choices": [
			{ "name": "event.brawl_master.choices.0.name", "pick": { "taught": "taught1", "living": true }, "effects": [{ "type": "brawl", "who": "p", "key": "taught1", "gold": 20, "hp_percent": 15,
				"odds": [{ "traits": ["strong"], "plus": 15, "who": "p" }] }] },
			{ "name": "event.brawl_master.choices.1.name", "safe": true, "effects": [] },
		],
	},


	"smith_all_in": {
		"name": "event.smith_all_in.name",
		"text": "event.smith_all_in.text",
		"choices": [
			{ "name": "event.smith_all_in.choices.0.name", "effects": [{ "type": "forge", "share": 100, "slot": "weapon" }] },
			{ "name": "event.smith_all_in.choices.1.name", "effects": [{ "type": "forge", "share": 100, "slot": "armor" }] },
			{ "name": "event.smith_all_in.choices.2.name", "hide_broke": true, "effects": [{ "type": "forge", "share": 50, "slot": "weapon" }] },
			{ "name": "event.smith_all_in.choices.3.name", "hide_broke": true, "effects": [{ "type": "forge", "share": 50, "slot": "armor" }] },
			{ "name": "event.smith_all_in.choices.4.name", "safe": true, "effects": [] },

			{ "name": "event.smith_all_in.choices.5.name", "needs": { "traits": ["thrifty"] }, "effects": [{ "type": "forge", "share": 100, "slot": "weapon", "haggle": true }] },
			{ "name": "event.smith_all_in.choices.6.name", "needs": { "traits": ["thrifty"] }, "effects": [{ "type": "forge", "share": 100, "slot": "armor", "haggle": true }] },
		],
	},

	"blood_pact": {
		"name": "event.blood_pact.name", "layer": 2, "and_later": true, "magic": true,
		"text": "event.blood_pact.text",
		"choices": [
			{ "name": "event.blood_pact.choices.0.name", "pick": { "living": true, "risable": true }, "effects": [{ "type": "scar", "amount": 2, "who": "p" }, { "type": "rise", "who": "p" }] },
			{ "name": "event.blood_pact.choices.1.name", "pick": { "living": true }, "effects": [{ "type": "scar", "who": "p" }, { "type": "merit", "amount": 5, "who": "p" }] },
			{ "name": "event.blood_pact.choices.2.name", "safe": true, "effects": [] },
		],
	},

	"night_whisper": {
		"name": "event.night_whisper.name", "layer": 2, "and_later": true, "condition": "offer", "offer": { "e1": "epic", "e2": "epic", "e3": "epic" },
		"text": "event.night_whisper.text",
		"choices": [
			{ "name": "event.night_whisper.choices.0.name", "effects": [{ "type": "nightmare_all" }, { "type": "supply", "key": "e1" }] },
			{ "name": "event.night_whisper.choices.1.name", "effects": [{ "type": "nightmare_all" }, { "type": "supply", "key": "e2" }] },
			{ "name": "event.night_whisper.choices.2.name", "effects": [{ "type": "nightmare_all" }, { "type": "supply", "key": "e3" }] },
			{ "name": "event.night_whisper.choices.3.name", "safe": true, "effects": [] },
		],
	},


	"high_stakes": {
		"name": "event.high_stakes.name",
		"text": "event.high_stakes.text",
		"choices": [
			{ "name": "event.high_stakes.choices.0.name", "effects": [{ "type": "wager", "share": 50, "chance": 50 }] },
			{ "name": "event.high_stakes.choices.1.name", "needs": { "min_tier": 3 }, "effects": [{ "type": "wager", "share": 50, "chance": 70, "lose_all": true,
				"odds": [{ "traits": ["sharp_eyed"], "plus": 15 }] }] },
			{ "name": "event.high_stakes.choices.2.name", "safe": true, "effects": [] },
			{ "name": "event.high_stakes.choices.3.name", "needs": { "traits": ["greedy"] }, "effects": [{ "type": "wager", "share": 100, "chance": 50 }] },
		],
	},

	"debt_bond": {
		"name": "event.debt_bond.name", "a": "random", "b": "random", "flat_gold": true,
		"text": "event.debt_bond.text",
		"choices": [
			{ "name": "event.debt_bond.choices.0.name", "effects": [{ "type": "gold", "amount": 300 }, { "type": "bonds" }] },
			{ "name": "event.debt_bond.choices.1.name", "safe": true, "effects": [] },
		],
	},


	"old_mine": {
		"name": "event.old_mine.name", "layer": 2, "and_later": true, "mine": true,
		"text": "event.old_mine.text",
		"choices": [
			{ "name": "event.old_mine.choices.0.name", "pick": { "living": true, "not_keystone": true, "refuse": ["coward"] }, "effects": [{ "type": "mine", "key": "m1", "who": "p" }] },
			{ "name": "event.old_mine.choices.1.name", "pick": { "living": true, "not_keystone": true, "refuse": ["coward"] }, "effects": [{ "type": "mine", "key": "m2", "who": "p" }] },
			{ "name": "event.old_mine.choices.2.name", "pick": { "living": true, "not_keystone": true, "refuse": ["coward"] }, "effects": [{ "type": "mine", "key": "m3", "who": "p" }] },
			{ "name": "event.old_mine.choices.3.name", "safe": true, "effects": [] },
			{ "name": "event.old_mine.choices.4.name", "needs": { "traits": ["careful"] }, "effects": [{ "type": "mine", "key": "m_low", "who": "h", "sure": true }] },
		],
	},

	"cursed_armor": {
		"name": "event.cursed_armor.name", "cursed": true,
		"text": "event.cursed_armor.text",
		"choices": [
			{ "name": "event.cursed_armor.choices.0.name", "pick": { "living": true }, "effects": [{ "type": "item", "key": "cursed" }, { "type": "burden", "who": "p" }] },
			{ "name": "event.cursed_armor.choices.1.name", "safe": true, "effects": [] },
		],
	},


	"comrades_oath": {
		"name": "event.comrades_oath.name", "layer": 1, "and_later": true, "once": true, "condition": "oath_pair",
		"text": "event.comrades_oath.text",
		"choices": [
			{ "name": "event.comrades_oath.choices.0.name", "memory": true, "pick": { "living": true, "two": true, "refuse": ["lone"] }, "effects": [{ "type": "oath", "who": "p" }] },
			{ "name": "event.comrades_oath.choices.1.name", "safe": true, "effects": [] },
		],
	},

	"fever_draught": {
		"name": "event.fever_draught.name", "condition": "not_cured",
		"text": "event.fever_draught.text",
		"choices": [
			{ "name": "event.fever_draught.choices.0.name", "effects": [{ "type": "fever_draught", "amount": 30 }] },
			{ "name": "event.fever_draught.choices.1.name", "safe": true, "effects": [] },
		],
	},

	"crossroads_crone": {
		"name": "event.crossroads_crone.name", "magic": true,
		"text": "event.crossroads_crone.text",
		"choices": [
			{ "name": "event.crossroads_crone.choices.0.name", "effects": [{ "type": "crone_wager" }] },
			{ "name": "event.crossroads_crone.choices.1.name", "effects": [{ "type": "crone_sight", "amount": 3 }] },
			{ "name": "event.crossroads_crone.choices.2.name", "safe": true, "effects": [] },
		],
	},

	"path_hunter": {
		"name": "event.path_hunter.name",
		"text": "event.path_hunter.text",
		"choices": [
			{ "name": "event.path_hunter.choices.0.name", "effects": [{ "type": "gold", "amount": -30 }, { "type": "shortcut", "amount": 1 }] },
			{ "name": "event.path_hunter.choices.1.name", "effects": [{ "type": "hp_percent", "amount": -10, "who": "all" }, { "type": "shortcut", "amount": 1 }] },
			{ "name": "event.path_hunter.choices.2.name", "safe": true, "effects": [] },
			{ "name": "event.path_hunter.choices.3.name", "needs": { "backgrounds": ["hunter"] }, "effects": [{ "type": "shortcut", "amount": 1 }] },
		],
	},



	"ev_battlefield_dead": {
		"name": "event.ev_battlefield_dead.name", "v313": true, "layer": 1, "repeat_ok": true,
		"text": "event.ev_battlefield_dead.text",
		"choices": [
			{ "name": "event.ev_battlefield_dead.choices.0.name", "again": true, "effects": [{ "type": "scavenge" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_village_priest": {
		"name": "event.ev_village_priest.name", "v313": true, "layer": 1,
		"text": "event.ev_village_priest.text",
		"choices": [
			{ "name": "event.ev_village_priest.choices.0.name", "effects": [{ "type": "gold", "amount": -20 }, { "type": "hp_percent", "amount": 25, "who": "all" }] },
			{ "name": "event.ev_village_priest.choices.1.name", "card_pick": { "from": "party", "rule": "remove" }, "effects": [{ "type": "gold", "amount": -20 }, { "type": "card_remove" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_old_forge": {
		"name": "event.ev_old_forge.name", "v313": true, "layer": 1,
		"text": "event.ev_old_forge.text",
		"choices": [

			{ "name": "event.ev_old_forge.choices.0.name", "pick": { "living": true }, "effects": [{ "type": "hp_percent", "amount": -20, "who": "p" }, { "type": "fit_random", "grade": "fine", "count": 2 }] },
			{ "name": "event.ev_old_forge.choices.1.name", "card_pick": { "from": "party", "rule": "fit_rare" }, "effects": [{ "type": "hp_percent", "amount": -15, "who": "all" }, { "type": "fit_card", "grade": "rare" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_farm_welcome": {
		"name": "event.ev_farm_welcome.name", "v313": true, "layer": 1, "a": "random", "offer": { "r1": "rare" },
		"text": "event.ev_farm_welcome.text",
		"choices": [
			{ "name": "event.ev_farm_welcome.choices.0.name", "effects": [{ "type": "hp_percent", "amount": 33, "who": "all" }] },
			{ "name": "event.ev_farm_welcome.choices.1.name", "pick": { "living": true }, "effects": [{ "type": "max_hp_percent", "amount": 8, "who": "p" }] },
			{ "name": "event.ev_farm_welcome.choices.2.name", "effects": [{ "type": "supply", "key": "r1" }, { "type": "junk", "id": "nightmare", "who": "a" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_golden_idol": {
		"name": "event.ev_golden_idol.name", "v313": true, "layer": 1, "a": "random", "fixed": { "idol": "sp_golden_idol" },
		"text": "event.ev_golden_idol.text",
		"choices": [
			{ "name": "event.ev_golden_idol.choices.0.name", "effects": [{ "type": "supply", "key": "idol" }, { "type": "junk", "id": "junk_shackle", "who": "a" }] },
			{ "name": "event.ev_golden_idol.choices.1.name", "effects": [{ "type": "supply", "key": "idol" }, { "type": "hp_percent", "amount": -15, "who": "all" }] },
			{ "name": "event.ev_golden_idol.choices.2.name", "effects": [{ "type": "supply", "key": "idol" }, { "type": "armor_cut", "amount": 50, "who": "front" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_too_good": {
		"name": "event.ev_too_good.name", "v313": true, "layer": 1, "a": "random",
		"text": "event.ev_too_good.text",
		"choices": [
			{ "name": "event.ev_too_good.choices.0.name", "effects": [{ "type": "gold", "amount": 150 }, { "type": "junk", "id": "junk_doubt", "who": "a" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_mushrooms": {
		"name": "event.ev_mushrooms.name", "v313": true, "layer": 1, "a": "random",
		"text": "event.ev_mushrooms.text",
		"choices": [
			{ "name": "event.ev_mushrooms.choices.0.name", "effects": [{ "type": "hp_percent", "amount": 25, "who": "all" }, { "type": "junk", "id": "junk_parasite", "who": "a" }] },
			{ "name": "event.ev_mushrooms.choices.1.name", "effects": [{ "type": "battle", "key": "beasts" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_volunteers": {
		"name": "event.ev_volunteers.name", "v313": true, "layer": 1, "joins": true,
		"text": "event.ev_volunteers.text",
		"choices": [
			{ "name": "event.ev_volunteers.choices.0.name", "effects": [{ "type": "recruit", "key": "vol1" }] },
			{ "name": "event.ev_volunteers.choices.1.name", "effects": [{ "type": "recruit", "key": "vol2" }] },
			{ "name": "event.ev_volunteers.choices.2.name", "effects": [{ "type": "recruit", "key": "vol3" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_master_camp": {
		"name": "event.ev_master_camp.name", "v313": true, "layer": 1,
		"text": "event.ev_master_camp.text",
		"choices": [
			{ "name": "event.ev_master_camp.choices.0.name", "pick": { "living": true, "e313": "path" }, "card_pick": { "from": "offer", "offer": 3 },
				"effects": [{ "type": "card_learn" }, { "type": "hp_percent", "amount": -10, "who": "p" }] },

			{ "name": "event.ev_master_camp.choices.1.name", "pick": { "living": true }, "effects": [{ "type": "merit", "amount": 3, "who": "p" }, { "type": "hp_percent", "amount": -15, "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_checkpoint": {
		"name": "event.ev_checkpoint.name", "v313": true, "layer": 1, "no_escape": true,
		"text": "event.ev_checkpoint.text",
		"choices": [
			{ "name": "event.ev_checkpoint.choices.0.name", "card_pick": { "from": "party", "rule": "remove" }, "effects": [{ "type": "card_remove" }] },
			{ "name": "event.ev_checkpoint.choices.1.name", "card_pick": { "from": "party", "rule": "transform" }, "effects": [{ "type": "card_transform" }] },
			{ "name": "event.ev_checkpoint.choices.2.name", "hide_unless": "give_fit", "effects": [{ "type": "give_fit" }] },
		],
	},

	"ev_blood_changer": {
		"name": "event.ev_blood_changer.name", "v313": true, "layer": 2, "repeat_ok": true,
		"text": "event.ev_blood_changer.text",
		"choices": [
			{ "name": "event.ev_blood_changer.choices.0.name", "again": true, "pick": { "living": true, "e313": "blood" }, "effects": [{ "type": "blood_pay" }, { "type": "gold", "amount": 110 }] },
			{ "name": "event.ev_blood_changer.choices.1.name", "again": true, "pick": { "living": true, "e313": "blood" }, "effects": [{ "type": "blood_pay" }, { "type": "consumable_random" }] },
			{ "name": "event.ev_blood_changer.choices.2.name", "again": true, "pick": { "living": true, "e313": "blood" }, "card_pick": { "from": "offer", "offer": 3 },
				"effects": [{ "type": "blood_pay" }, { "type": "card_learn" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_old_beggar": {
		"name": "event.ev_old_beggar.name", "v313": true, "layer": 2,
		"text": "event.ev_old_beggar.text",
		"choices": [
			{ "name": "event.ev_old_beggar.choices.0.name", "card_pick": { "from": "party", "rule": "remove" }, "effects": [{ "type": "gold", "amount": -75 }, { "type": "card_remove" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_fallen_merchant": {
		"name": "event.ev_fallen_merchant.name", "v313": true, "layer": 2, "a": "random", "offer": { "r1": "rare" },
		"text": "event.ev_fallen_merchant.text",
		"choices": [
			{ "name": "event.ev_fallen_merchant.choices.0.name", "memory": true, "effects": [{ "type": "gold", "amount": -85 }, { "type": "supply", "key": "r1" }] },
			{ "name": "event.ev_fallen_merchant.choices.1.name", "effects": [{ "type": "supply", "key": "r1" }, { "type": "junk", "id": "nightmare", "who": "a" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_masked_bandits": {
		"name": "event.ev_masked_bandits.name", "v313": true, "layer": 2, "no_escape": true,
		"text": "event.ev_masked_bandits.text",
		"choices": [
			{ "name": "event.ev_masked_bandits.choices.0.name", "effects": [{ "type": "half_gold" }] },
			{ "name": "event.ev_masked_bandits.choices.1.name", "effects": [{ "type": "battle", "key": "masked" }] },
		],
	},
	"ev_arena": {
		"name": "event.ev_arena.name", "v313": true, "layer": 2,
		"text": "event.ev_arena.text",
		"choices": [
			{ "name": "event.ev_arena.choices.0.name", "pick": { "living": true }, "effects": [{ "type": "gold", "amount": -50 }, { "type": "arena", "round": 1 }] },
			{ "name": "event.ev_arena.choices.1.name", "pick": { "living": true }, "effects": [{ "type": "gold", "amount": -50 }, { "type": "arena", "round": 2 }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_lord_library": {
		"name": "event.ev_lord_library.name", "v313": true, "layer": 2,
		"text": "event.ev_lord_library.text",
		"choices": [
			{ "name": "event.ev_lord_library.choices.0.name", "pick": { "living": true, "e313": "path" }, "card_pick": { "from": "offer", "offer": 0 },
				"effects": [{ "type": "gold", "amount": -60 }, { "type": "card_learn", "all": true }] },
			{ "name": "event.ev_lord_library.choices.1.name", "effects": [{ "type": "hp_percent", "amount": 33, "who": "all" }] },

			{ "name": "event.ev_lord_library.choices.2.name", "card_pick": { "from": "party", "rule": "copy" }, "effects": [{ "type": "gold", "amount": -60 }, { "type": "card_copy" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_field_artisan": {
		"name": "event.ev_field_artisan.name", "v313": true, "layer": 2,
		"text": "event.ev_field_artisan.text",
		"choices": [

			{ "name": "event.ev_field_artisan.choices.0.name", "effects": [{ "type": "gold", "amount": -75 }, { "type": "fit_random", "grade": "fine", "count": 2 }] },
			{ "name": "event.ev_field_artisan.choices.1.name", "card_pick": { "from": "party", "rule": "fit_rare" }, "effects": [{ "type": "gold", "amount": -110 }, { "type": "fit_card", "grade": "rare" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_joust_bet": {
		"name": "event.ev_joust_bet.name", "v313": true, "layer": 2,
		"text": "event.ev_joust_bet.text",
		"choices": [
			{ "name": "event.ev_joust_bet.choices.0.name", "effects": [{ "type": "gold", "amount": -50 }, { "type": "gamble", "chance": 70, "win": [{ "type": "gold", "amount": 100 }], "lose": [] }] },
			{ "name": "event.ev_joust_bet.choices.1.name", "effects": [{ "type": "gold", "amount": -50 }, { "type": "gamble", "chance": 30, "win": [{ "type": "gold", "amount": 250 }], "lose": [] }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_training_hall": {
		"name": "event.ev_training_hall.name", "v313": true, "layer": 2,
		"text": "event.ev_training_hall.text",
		"choices": [

			{ "name": "event.ev_training_hall.choices.0.name", "effects": [{ "type": "gold", "amount": -25, "per_head": true }, { "type": "merit", "amount": 2, "who": "all" }] },
			{ "name": "event.ev_training_hall.choices.1.name", "pick": { "living": true }, "effects": [{ "type": "gold", "amount": -80 }, { "type": "merit", "amount": 4, "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_armor_reforge": {
		"name": "event.ev_armor_reforge.name", "v313": true, "layer": 2,
		"text": "event.ev_armor_reforge.text",
		"choices": [
			{ "name": "event.ev_armor_reforge.choices.0.name", "pick": { "e313": "armored" }, "effects": [{ "type": "gold", "amount": -100 }, { "type": "armor_boost", "amount": 20, "who": "p" }] },

			{ "name": "event.ev_armor_reforge.choices.1.name", "effects": [{ "type": "gold", "amount": -120 }, { "type": "item", "key": "new_armor" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_bandit_hoard": {
		"name": "event.ev_bandit_hoard.name", "v313": true, "layer": 2, "fixed": { "dagger": "wp_rust_dagger" },
		"text": "event.ev_bandit_hoard.text",
		"choices": [
			{ "name": "event.ev_bandit_hoard.choices.0.name", "effects": [{ "type": "gold", "amount": 120 }] },
			{ "name": "event.ev_bandit_hoard.choices.1.name", "pick": { "living": true }, "effects": [{ "type": "hp_percent", "amount": -20, "who": "p" }, { "type": "item", "key": "dagger" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},

	"ev_old_god": {
		"name": "event.ev_old_god.name", "v313": true, "layer": 3,
		"text": "event.ev_old_god.text",
		"choices": [
			{ "name": "event.ev_old_god.choices.0.name", "pick": { "living": true, "max_tier": 4 }, "effects": [{ "type": "promote", "who": "p" }, { "type": "junk", "id": "nightmare", "amount": 2, "who": "p" }] },
			{ "name": "event.ev_old_god.choices.1.name", "pick": { "living": true, "max_tier": 4 }, "effects": [{ "type": "promote", "who": "p" }, { "type": "junk", "id": "junk_parasite", "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_curse_tattoo": {
		"name": "event.ev_curse_tattoo.name", "v313": true, "layer": 3, "magic": true,
		"text": "event.ev_curse_tattoo.text",
		"choices": [
			{ "name": "event.ev_curse_tattoo.choices.0.name", "pick": { "e313": "good_room" }, "effects": [{ "type": "good_traits", "amount": 2, "who": "p" }, { "type": "junk", "id": "junk_curse_tattoo", "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_dead_sword": {
		"name": "event.ev_dead_sword.name", "v313": true, "layer": 3,
		"text": "event.ev_dead_sword.text",
		"choices": [
			{ "name": "event.ev_dead_sword.choices.0.name", "pick": { "living": true }, "effects": [{ "type": "item", "key": "sword" }, { "type": "junk", "id": "junk_dead_voice", "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_fort_forge": {
		"name": "event.ev_fort_forge.name", "v313": true, "layer": 3,
		"text": "event.ev_fort_forge.text",
		"choices": [
			{ "name": "event.ev_fort_forge.choices.0.name", "effects": [{ "type": "armor_boost", "amount": 20, "who": "all" }, { "type": "junk", "id": "burden", "who": "all" }] },
			{ "name": "event.ev_fort_forge.choices.1.name", "effects": [{ "type": "armor_boost", "amount": 20, "who": "all" }, { "type": "junk", "id": "junk_pain", "who": "all" }] },

			{ "name": "event.ev_fort_forge.choices.2.name", "card_pick": { "from": "party", "rule": "fit_rare" }, "effects": [{ "type": "hp_percent", "amount": -15, "who": "all" }, { "type": "fit_card", "grade": "rare" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	# 人が加わる出来事（各層に2つずつ）
	"ev_lost_hunter": {
		"name": "event.ev_lost_hunter.name", "v313": true, "layer": 1, "joins": true, "recruit": 1,
		"text": "event.ev_lost_hunter.text",
		"choices": [
			{ "name": "event.ev_lost_hunter.choices.0.name", "effects": [{ "type": "recruit" }] },
			{ "name": "event.ev_lost_hunter.choices.1.name", "effects": [{ "type": "gold", "amount": 30 }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_debtor": {
		"name": "event.ev_debtor.name", "v313": true, "layer": 1, "joins": true, "recruit": "above",
		"text": "event.ev_debtor.text",
		"choices": [
			{ "name": "event.ev_debtor.choices.0.name", "effects": [{ "type": "gold", "amount": -40 }, { "type": "recruit" }] },
			{ "name": "event.ev_debtor.choices.1.name", "effects": [{ "type": "gold", "amount": 60 }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_disbanded": {
		"name": "event.ev_disbanded.name", "v313": true, "layer": 2, "joins": true, "recruit": "above",
		"text": "event.ev_disbanded.text",
		"choices": [
			{ "name": "event.ev_disbanded.choices.0.name", "effects": [{ "type": "recruit" }] },
			{ "name": "event.ev_disbanded.choices.1.name", "effects": [{ "type": "gold", "amount": -20 }, { "type": "merit", "amount": 1, "who": "all" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_village_guard": {
		"name": "event.ev_village_guard.name", "v313": true, "layer": 2, "joins": true, "recruit": "above",
		"text": "event.ev_village_guard.text",
		"choices": [
			{ "name": "event.ev_village_guard.choices.0.name", "effects": [{ "type": "recruit" }] },
			{ "name": "event.ev_village_guard.choices.1.name", "effects": [{ "type": "gold", "amount": -30 }, { "type": "merit", "amount": 1, "who": "all" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_old_veteran": {
		"name": "event.ev_old_veteran.name", "v313": true, "layer": 3, "joins": true, "recruit": 4,
		"text": "event.ev_old_veteran.text",
		"choices": [
			{ "name": "event.ev_old_veteran.choices.0.name", "effects": [{ "type": "recruit" }] },
			{ "name": "event.ev_old_veteran.choices.1.name", "effects": [{ "type": "merit", "amount": 2, "who": "all" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_captive_merc": {
		"name": "event.ev_captive_merc.name", "v313": true, "layer": 3, "joins": true, "recruit": 4,
		"text": "event.ev_captive_merc.text",
		"choices": [
			{ "name": "event.ev_captive_merc.choices.0.name", "effects": [{ "type": "recruit" }] },
			{ "name": "event.ev_captive_merc.choices.1.name", "effects": [{ "type": "gold", "amount": 120 }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_forlorn_hope": {
		"name": "event.ev_forlorn_hope.name", "v313": true, "layer": 3, "joins": true,
		"text": "event.ev_forlorn_hope.text",
		"choices": [
			{ "name": "event.ev_forlorn_hope.choices.0.name", "effects": [{ "type": "recruit_all", "keys": ["hope1", "hope2"] }, { "type": "junk", "id": "dread", "who": "all" }] },
			{ "name": "event.ev_forlorn_hope.choices.1.name", "effects": [{ "type": "recruit_all", "keys": ["hope1", "hope2"] }, { "type": "junk", "id": "junk_doubt", "who": "all" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_snow_march": {
		"name": "event.ev_snow_march.name", "v313": true, "layer": 3,
		"text": "event.ev_snow_march.text",
		"choices": [
			{ "name": "event.ev_snow_march.choices.0.name", "memory": true, "effects": [{ "type": "fittings" }, { "type": "hp_percent", "amount": -20, "who": "all" }, { "type": "armor_cut", "amount": 30, "who": "all" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_frozen_corpse": {
		"name": "event.ev_frozen_corpse.name", "v313": true, "layer": 3,
		"text": "event.ev_frozen_corpse.text",
		"choices": [
			{ "name": "event.ev_frozen_corpse.choices.0.name", "pick": { "living": true }, "effects": [{ "type": "item", "key": "armor" }, { "type": "junk", "id": "junk_frozen_fingers", "who": "p" }] },
			{ "name": "event.ev_frozen_corpse.choices.1.name", "pick": { "living": true }, "effects": [{ "type": "item", "key": "armor" }, { "type": "junk", "id": "junk_sinking_heart", "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_fall": {
		"name": "event.ev_fall.name", "v313": true, "layer": 3, "no_escape": true,
		"text": "event.ev_fall.text",
		"choices": [

			{ "name": "event.ev_fall.choices.0.name", "card_pick": { "from": "fall" }, "effects": [{ "type": "card_remove", "lose": true }, { "type": "gold", "amount": 125 }] },
		],
	},
	"ev_hermit_wishes": {
		"name": "event.ev_hermit_wishes.name", "v313": true, "layer": 3, "magic": true,
		"text": "event.ev_hermit_wishes.text",
		"choices": [
			{ "name": "event.ev_hermit_wishes.choices.0.name", "effects": [{ "type": "battle", "key": "hermit" }] },
			{ "name": "event.ev_hermit_wishes.choices.1.name", "effects": [{ "type": "merit", "amount": 5, "who": "all" }, { "type": "no_rest_heal" }] },
			{ "name": "event.ev_hermit_wishes.choices.2.name", "effects": [{ "type": "gold", "amount": 500 }, { "type": "junk", "id": "junk_sinking_heart", "who": "all" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_blood_drinkers": {
		"name": "event.ev_blood_drinkers.name", "v313": true, "layer": 3, "magic": true,
		"text": "event.ev_blood_drinkers.text",
		"choices": [
			{ "name": "event.ev_blood_drinkers.choices.0.name", "pick": { "living": true, "e313": "base_attack" }, "effects": [{ "type": "blood_sip", "who": "p" }, { "type": "max_hp_percent", "amount": -30, "who": "p" }, { "type": "merit", "amount": 3, "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_ghost_council": {
		"name": "event.ev_ghost_council.name", "v313": true, "layer": 3, "magic": true,
		"text": "event.ev_ghost_council.text",
		"choices": [
			{ "name": "event.ev_ghost_council.choices.0.name", "pick": { "living": true }, "effects": [{ "type": "learn_n", "id": "ev_mist_body", "amount": 3, "who": "p" }, { "type": "max_hp_percent", "amount": -50, "who": "p" }, { "type": "merit", "amount": 3, "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_stone_face": {
		"name": "event.ev_stone_face.name", "v313": true, "layer": 3,
		"text": "event.ev_stone_face.text",
		"choices": [
			{ "name": "event.ev_stone_face.choices.0.name", "effects": [{ "type": "heal_full", "who": "all" }, { "type": "armor_full", "who": "all" }, { "type": "max_hp_percent", "amount": -10, "who": "all" }] },

			{ "name": "event.ev_stone_face.choices.1.name", "pick": { "e313": "good_room" }, "effects": [{ "type": "good_traits", "amount": 1, "who": "p" }, { "type": "max_hp_percent", "amount": -10, "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_red_mask_tomb": {
		"name": "event.ev_red_mask_tomb.name", "v313": true, "layer": 3, "fixed": { "mask": "sp_red_mask" },
		"text": "event.ev_red_mask_tomb.text",
		"choices": [
			{ "name": "event.ev_red_mask_tomb.choices.0.name", "needs_supply": "sp_red_mask", "effects": [{ "type": "gold", "amount": 222 }] },
			{ "name": "event.ev_red_mask_tomb.choices.1.name", "lacks_supply": "sp_red_mask", "effects": [{ "type": "gold_all" }, { "type": "supply", "key": "mask" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"ev_idol_priest": {
		"name": "event.ev_idol_priest.name", "v313": true, "layer": 3, "fixed": { "idol": "sp_golden_idol" },
		"text": "event.ev_idol_priest.text",
		"choices": [
			{ "name": "event.ev_idol_priest.choices.0.name", "effects": [{ "type": "give_supply", "key": "idol" }, { "type": "supply", "key": "e1" }] },
			{ "name": "event.ev_idol_priest.choices.1.name", "effects": [{ "type": "give_supply", "key": "idol" }, { "type": "gold", "amount": 333 }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},


	"nb_heinz": {
		"name": "event.nb_heinz.name", "notable": "heinz",
		"text": "event.nb_heinz.text",
		"choices": [
			{ "name": "event.nb_heinz.choices.0.name", "effects": [{ "type": "item", "key": "nb_item" }, { "type": "merit", "amount": 4, "who": "a" }] },
			{ "name": "event.nb_heinz.choices.1.name", "card_pick": { "from": "party", "rule": "fit_rare" }, "effects": [{ "type": "fit_card", "grade": "rare" }, { "type": "hp", "amount": 8, "who": "all" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"nb_ilse": {
		"name": "event.nb_ilse.name", "notable": "ilse",
		"text": "event.nb_ilse.text",
		"choices": [
			{ "name": "event.nb_ilse.choices.0.name", "pick": { "living": true, "e313": "good_room_plain" }, "effects": [{ "type": "good_traits", "amount": 1, "who": "p" }, { "type": "merit", "amount": 4, "who": "a" }] },
			{ "name": "event.nb_ilse.choices.1.name", "effects": [{ "type": "battle", "key": "nb_fight" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"nb_siegbert": {
		"name": "event.nb_siegbert.name", "notable": "siegbert",
		"text": "event.nb_siegbert.text",
		"choices": [
			{ "name": "event.nb_siegbert.choices.0.name", "card_pick": { "from": "party", "rule": "fit_rare" }, "effects": [{ "type": "fit_card", "grade": "rare" }, { "type": "n444_sober" }] },
			{ "name": "event.nb_siegbert.choices.1.name", "effects": [{ "type": "item", "key": "nb_item" }, { "type": "merit", "amount": 3, "who": "a" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"nb_glick": {
		"name": "event.nb_glick.name", "notable": "glick",
		"text": "event.nb_glick.text",
		"choices": [
			{ "name": "event.nb_glick.choices.0.name", "effects": [{ "type": "hp", "amount": -6, "who": "all" }, { "type": "fittings" }, { "type": "item", "key": "nb_item" }] },
			{ "name": "event.nb_glick.choices.1.name", "pick": { "living": true, "e313": "good_room_plain" }, "effects": [{ "type": "good_traits", "amount": 1, "who": "p" }, { "type": "merit", "amount": 4, "who": "a" }, { "type": "pass", "text": "event.nb_glick.said" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"nb_dorothea": {
		"name": "event.nb_dorothea.name", "notable": "dorothea",
		"text": "event.nb_dorothea.text",
		"choices": [
			{ "name": "event.nb_dorothea.choices.0.name", "card_pick": { "from": "party", "rule": "fit_rare" }, "effects": [{ "type": "n444_dig", "mode": "gift" }, { "type": "fit_card", "grade": "rare" }, { "type": "merit", "amount": 4, "who": "a" }] },
			{ "name": "event.nb_dorothea.choices.1.name", "pick": { "living": true, "e313": "good_room_plain" }, "effects": [{ "type": "remove_bad_trait", "who": "all" }, { "type": "hp", "amount": 10, "who": "all" }, { "type": "good_traits", "amount": 1, "who": "p" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"nb_joachim": {
		"name": "event.nb_joachim.name", "notable": "joachim",
		"text": "event.nb_joachim.text",
		"choices": [
			{ "name": "event.nb_joachim.choices.0.name", "effects": [{ "type": "n444_dig", "mode": "advance" }, { "type": "item", "key": "nb_item" }] },
			{ "name": "event.nb_joachim.choices.1.name", "effects": [{ "type": "remove_bad_trait", "who": "all" }, { "type": "merit", "amount": 2, "who": "all" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"nb_gottfried": {
		"name": "event.nb_gottfried.name", "notable": "gottfried",
		"text": "event.nb_gottfried.text",
		"choices": [
			{ "name": "event.nb_gottfried.choices.0.name", "effects": [{ "type": "n444_duel" }] },
			{ "name": "event.nb_gottfried.choices.1.name", "card_pick": { "from": "party", "rule": "remove" }, "effects": [{ "type": "card_remove" }, { "type": "merit", "amount": 2, "who": "all" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"nb_foundling": {
		"name": "event.nb_foundling.name", "notable": "foundling",
		"text": "event.nb_foundling.text",
		"choices": [
			{ "name": "event.nb_foundling.choices.0.name", "effects": [{ "type": "n444_pouch" }, { "type": "merit", "amount": 4, "who": "a" }] },
			{ "name": "event.nb_foundling.choices.1.name", "pick": { "living": true, "e313": "good_room_plain" }, "effects": [{ "type": "good_traits", "amount": 1, "who": "p" }, { "type": "hp", "amount": 8, "who": "all" }, { "type": "pass", "text": "event.nb_foundling.said" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},

	"shrine_monk": {
		"name": "event.shrine_monk.name", "shrine": true,
		"text": "event.shrine_monk.text",
		"choices": [
			{ "name": "event.shrine_monk.choices.0.name", "card_pick": { "from": "party", "rule": "remove" }, "effects": [{ "type": "card_remove", "hp_percent": 10 }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"shrine_smith": {
		"name": "event.shrine_smith.name", "shrine": true,
		"text": "event.shrine_smith.text",
		"choices": [
			{ "name": "event.shrine_smith.choices.0.name", "effects": [{ "type": "repair_half" }] },

			{ "name": "event.shrine_smith.choices.1.name", "effects": [{ "type": "gold", "amount": -60 }, { "type": "item", "key": "smith_item" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"shrine_spring": {
		"name": "event.shrine_spring.name", "shrine": true,
		"text": "event.shrine_spring.text",
		"choices": [
			{ "name": "event.shrine_spring.choices.0.name", "effects": [{ "type": "cleanse_junk" }] },

			{ "name": "event.shrine_spring.choices.1.name", "card_pick": { "from": "party", "rule": "remove" }, "effects": [{ "type": "card_remove", "hp_percent": 5 }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"shrine_fire": {
		"name": "event.shrine_fire.name", "shrine": true,
		"text": "event.shrine_fire.text",
		"choices": [
			{ "name": "event.shrine_fire.choices.0.name", "card_pick": { "from": "party", "rule": "transform" }, "effects": [{ "type": "card_transform" }] },

			{ "name": "event.shrine_fire.choices.1.name", "card_pick": { "from": "party", "rule": "innate" }, "effects": [{ "type": "card_innate" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"shrine_copyist": {
		"name": "event.shrine_copyist.name", "shrine": true,
		"text": "event.shrine_copyist.text",
		"choices": [
			{ "name": "event.shrine_copyist.choices.0.name", "card_pick": { "from": "party", "rule": "copy" }, "effects": [{ "type": "card_copy" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"shrine_charm": {
		"name": "event.shrine_charm.name", "shrine": true,
		"text": "event.shrine_charm.text",
		"choices": [
			{ "name": "event.shrine_charm.choices.0.name", "card_pick": { "from": "party", "rule": "innate" }, "effects": [{ "type": "card_innate" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"shrine_offering": {
		"name": "event.shrine_offering.name", "shrine": true,
		"text": "event.shrine_offering.text",
		"choices": [
			{ "name": "event.shrine_offering.choices.0.name", "card_pick": { "from": "party", "rule": "offering" }, "effects": [{ "type": "card_offer" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"shrine_letter": {
		"name": "event.shrine_letter.name", "shrine": true,
		"text": "event.shrine_letter.text",
		"choices": [
			{ "name": "event.shrine_letter.choices.0.name", "pick": { "living": true, "e313": "heir_tech" }, "effects": [{ "type": "max_hp_percent", "amount": -10, "who": "p" }, { "type": "letter" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
	"shrine_gold": {
		"name": "event.shrine_gold.name", "shrine": true, "a": "random",
		"text": "event.shrine_gold.text",
		"choices": [
			{ "name": "event.shrine_gold.choices.0.name", "effects": [{ "type": "gold", "amount": 50 }] },
			{ "name": "event.shrine_gold.choices.1.name", "effects": [{ "type": "gold", "amount": 150 }, { "type": "junk", "id": "nightmare", "who": "a" }] },
			{ "name": "event.leave", "safe": true, "effects": [] },
		],
	},
}





static func _condition_met(event_id: String, party: Array) -> bool:
	var tiers:= {}
	var has_bow:= false
	for merc in party:
		tiers[merc.tier] = true
		has_bow = has_bow or merc.line() == "弓"
	match EVENTS[event_id].get("condition", ""):
		"tier3":
			return tiers.keys().max() >= 3
		"two_tiers":
			return tiers.size() >= 2
		"bow":
			return has_bow
		"below5":
			return tiers.keys().min() < Contracts.MAX_TIER
		"fallen_room":
			return not revivable().is_empty() and party.size() < Run.max_party()
		"rumor":

			return Run.act == 0 and not other_calamities().is_empty()
		"can_desert":
			return party.size() >= 2 and not _leavers(party).is_empty()
	return _more_condition(event_id, party)



static var forced_luck:= -1





static func picture_path(event_id: String) -> String:

	if EVENTS.get(event_id, {}).has("notable"):
		var face:= Notables.image_path(String(EVENTS[event_id]["notable"]))
		if face != "":
			return face
	var names:= [event_id, "layer_%d" % clampi(int(EVENTS.get(event_id, {}).get("layer", 1)), 1, 3)]
	for file_name in names:
		for ext in ["png", "svg"]:
			var path:= "res://images/events/%s.%s" % [file_name, ext]
			if ResourceLoader.exists(path):
				return path
	return ""



static func jackpot_open() -> bool:
	return Run.act not in Run.jackpot_acts and not Ev313.shrine_pool(BattleScene.party).is_empty()



static func _take_shrine(party: Array, lucky: bool) -> String:
	var pool:= Ev313.shrine_pool(party)
	if pool.is_empty():
		return ""
	var shrine: String = pool.pick_random()
	Ev313.note_shrine(shrine)
	Run.seen_events.append(shrine)
	if lucky:
		Run.jackpots.append(shrine)
		Run.jackpot_acts.append(Run.act)
	return shrine




static func pick(party: Array, stage: int) -> Dictionary:
	if party.is_empty():
		return {}

	var continued:= chain_event(party)
	if continued != "":
		return make(continued, party, stage)


	var luck: int = forced_luck if forced_luck >= 0 else randi() % 100
	forced_luck = -1

	# 団に空きがあるときは、人が加わる出来事が起こりやすい（JOIN_CHANCE%）
	var joiner:= _pick_joiner(_available(party), party)
	if joiner != "":
		_commit(joiner)
		return make(joiner, party, stage)

	if luck < JACKPOT_CHANCE and jackpot_open():
		var lucky_shrine:= _take_shrine(party, true)
		if lucky_shrine != "":
			return make(lucky_shrine, party, stage)
	if randi() % 100 < Ev313.SHRINE_CHANCE:
		var shrine:= _take_shrine(party, false)
		if shrine != "":
			return make(shrine, party, stage)

	var available:= _available(party)
	if available.is_empty():
		var spare:= _take_shrine(party, false)
		return make(spare, party, stage) if spare != "" else {}
	var chosen: String = available.pick_random()
	_commit(chosen)
	return make(chosen, party, stage)



# 団の人数が上限に達していないとき、人が加わる出来事を選ぶ割合（%）
const JOIN_CHANCE:= 75


# 人が加わる出来事か（加わる選択肢がある）
static func gives_person(event_id: String) -> bool:
	var event: Dictionary = EVENTS.get(event_id, {})
	if event.get("joins", false) or event.has("recruit"):
		return true
	for choice in event.get("choices", []):
		for effect in choice.get("effects", []):
			if String(effect.get("type", "")) == "recruit":
				return true
	return false


# 空きがあれば JOIN_CHANCE% で、人が加わる出来事の中から選ぶ（無ければ ""）
static func _pick_joiner(available: Array, party: Array) -> String:
	if room_left(party) <= 0 or randi() % 100 >= JOIN_CHANCE:
		return ""
	var joiners: Array = available.filter(func(event_id): return gives_person(event_id))
	return joiners.pick_random() if not joiners.is_empty() else ""


static func _available(party: Array) -> Array:

	var big_open: bool = Run.big_acts.count(Run.act) < BIG_LIMIT
	var available:= []
	for event_id in EVENTS:

		if EVENTS[event_id].has("notable"):
			if event_id not in Run.seen_events and NotableScenes.event_open(event_id, party):
				for n in NotableScenes.EVENT_WEIGHT:
					available.append(event_id)
			continue
		if not in_pool(event_id):
			continue

		if event_id in Run.seen_events:
			continue
		if _condition_met(event_id, party) and not EVENTS[event_id].get("jackpot", false) \
		and event_id not in Run.once_events \
		and (big_open or not EVENTS[event_id].get("big", false)):

			if EVENTS[event_id].get("joins", false) and room_left(party) <= 0:
				continue
			available.append(event_id)
	return available



static func _commit(event_id: String) -> void:
	Run.seen_events.append(event_id)
	NotableScenes.note_event(event_id)
	if EVENTS[event_id].get("big", false):
		Run.big_acts.append(Run.act)
	if EVENTS[event_id].get("once", false):
		Run.once_events.append(event_id)









static func plan(party: Array, luck: int, exclude: Array = []) -> Dictionary:
	if party.is_empty():
		return {}

	if not Run.chain.is_empty() and Run.chain.get("layer", 0) == layer():
		var next: String = Run.chain.get("next", "")
		if EVENTS.has(next) and not Ev313.retired(next) and _condition_met(next, party):
			return { "id": next, "jackpot": false, "chain": true }

	if luck < JACKPOT_CHANCE and jackpot_open():
		var lucky: Array = Ev313.shrine_pool(party)
		var fresh_lucky: Array = lucky.filter(func(event_id): return event_id not in exclude)
		if not lucky.is_empty():
			return { "id": (fresh_lucky if not fresh_lucky.is_empty() else lucky).pick_random(), "jackpot": true, "chain": false }
	var available:= _available(party)
	var fresh: Array = available.filter(func(event_id): return event_id not in exclude)
	if fresh.is_empty():
		fresh = available
	var joiner:= _pick_joiner(fresh, party)
	if joiner != "":
		return { "id": joiner, "jackpot": false, "chain": false }
	if fresh.is_empty():
		var shrines: Array = Ev313.shrine_pool(party)
		return { "id": shrines.pick_random(), "jackpot": false, "chain": false } if not shrines.is_empty() else {}
	return { "id": fresh.pick_random(), "jackpot": false, "chain": false }



static func plan_valid(planned: Dictionary, party: Array) -> bool:
	var event_id: String = planned.get("id", "")
	if not EVENTS.has(event_id) or party.is_empty():
		return false
	if planned.get("chain", false):
		return not Run.chain.is_empty() and Run.chain.get("layer", 0) == layer() and Run.chain.get("next", "") == event_id \
		and _condition_met(event_id, party)
	if planned.get("jackpot", false):
		return Ev313.is_shrine(event_id) and event_id in Ev313.shrine_pool(party) and jackpot_open()
	if Ev313.is_shrine(event_id):
		return event_id in Ev313.shrine_pool(party)
	return event_id in _available(party)





static func pick_planned(planned: Dictionary, party: Array, stage: int) -> Dictionary:
	if party.is_empty():
		return {}
	var event_id: String = planned.get("id", "")

	if not Run.chain.is_empty() and Run.chain.get("layer", 0) == layer():
		return pick(party, stage)
	if plan_valid(planned, party) and not planned.get("chain", false):
		if Ev313.is_shrine(event_id):
			Ev313.note_shrine(event_id)
			Run.seen_events.append(event_id)
			if planned.get("jackpot", false):
				Run.jackpots.append(event_id)
				Run.jackpot_acts.append(Run.act)
		else:
			_commit(event_id)
		return make(event_id, party, stage)

	var wanted: String = Rumors.event_kinds(event_id)[0] if EVENTS.has(event_id) else ""
	var same: Array = _available(party).filter(func(other): return Rumors.event_kinds(other)[0] == wanted)
	if not same.is_empty():
		var replaced: String = same.pick_random()
		_commit(replaced)
		return make(replaced, party, stage)
	forced_luck = 99
	return pick(party, stage)



static func make(event_id: String, party: Array, stage: int) -> Dictionary:
	var event: Dictionary = EVENTS[event_id]
	var tier:= Contracts.tier_for(stage)
	var context:= { "id": event_id, "party": party }
	if event.has("a"):
		context["a"] = _pick_merc(event["a"], party, null)
	if event.has("b"):
		context["b"] = _pick_merc(event["b"], party, context.get("a"))
	if event.has("item"):
		context["item"] = Equipment.roll_slot(Equipment.ARMOR, tier) if event["item"] == "armor" \
		else Equipment.roll_one(tier, Equipment.FINE_CHANCE)

	if event.get("fines", false):
		var fine_items:= []
		for attempt in 30:
			var fine: String = Equipment.roll_quality(Equipment.FINE)
			if fine not in fine_items and fine_items.size() < 3:
				fine_items.append(fine)
		for i in 3:
			context["fine%d" % (i + 1)] = fine_items[i % fine_items.size()]
	if event.get("fits", false):
		context["fits"] = Fittings.roll_shop().slice(0, event["fits"] if event["fits"] is int else Fittings.SHOP_SIZE)
	if event.has("give"):
		context["give"] = give_for(event_id, party)

	if event.get("wares", false):
		var wares: Array = Equipment.masterworks()
		wares.shuffle()

		var old_wares: Array = Equipment.old_gear()
		if not old_wares.is_empty() and randi() % 2 == 0:
			wares[randi() % 3] = old_wares.pick_random()
		for i in 3:
			context["ware%d" % (i + 1)] = wares[i]
	if event.get("lessons", false):
		var lessons: Array = LESSONS.duplicate()
		lessons.shuffle()
		for i in 3:
			context["lesson%d" % (i + 1)] = lessons[i]

	if event.has("taught"):
		var taken:= []
		for key in event["taught"]:
			var grade:= ""
			match String(event["taught"][key]):
				"fine":
					grade = Lessons.FINE
				"rare":
					grade = Lessons.RARE
				"low":
					grade = [Lessons.COMMON, Lessons.FINE].pick_random()
			var got: Array = Lessons.roll(1, grade, taken)
			context[key] = got[0] if not got.is_empty() else ""
			taken.append(context[key])

	if event.get("necro", false):
		var necro: Dictionary = Contracts.make_at(Contracts.MAGIC_CONTRACT_NAMES["necromancer"], ["skeleton", "skeleton", "necromancer"], Contracts.NORMAL, tier, 0, false)
		necro["reward"] = 60
		necro["fitting"] = Fittings.roll_drop("undead")
		context["necro"] = necro

	if event.get("rumor", false):
		context["rumor"] = other_calamities().pick_random()

	if event.get("drifters", false):
		var taken_names: Array = party.map(func(merc): return merc.display_name)
		var drifters:= []
		for line in _drifter_lines():
			var drifter: Merc = MercTypes.make_recruit(taken_names, maxi(tier - 1, 1), line)
			taken_names.append(drifter.display_name)
			drifters.append(drifter)
		context["drifters"] = drifters

	if event.get("ambush", false):
		var row: int = clampi(Run.map_pos[0], 0, WorldMap.ROWS - 1)
		var depth: int = WorldMap.depth_at(Run.act, row)
		var fight: Dictionary = Contracts.make_fight(tier, Contracts.DANGEROUS, depth, WorldMap.max_enemies_at(Run.act, row), false,
			WorldMap.is_late(Run.act), "bandit", 0, true)
		fight["name"] = L.t("event.fight.ambush")
		fight["reward"] = Contracts.base_reward(depth) * Contracts.REWARD_PERCENT[Contracts.NORMAL] * 150 / 10000
		context["ambush"] = fight

	if event.get("foe", false):
		context["foe"] = duel_foe(tier)
	if event.has("recruit"):
		var taken:= []
		for merc in party:
			taken.append(merc.display_name)

		context["recruit"] = Vows.make_recruit(taken, mini(tier + 1, Contracts.MAX_TIER) if event["recruit"] is String else event["recruit"])
	_make_more(event, context, party, tier)

	NotableScenes.make(event, context, party, tier)

	Ev313.make(event, context, party, tier)
	return context



static func give_for(event_id: String, party: Array) -> String:
	return cheapest_item(party, [Equipment.FINE, Equipment.RELIC] if EVENTS[event_id]["give"] is String else [])




static func cheapest_item(party: Array, qualities: Array = []) -> String:
	var fits:= func(id: String) -> bool: return qualities.is_empty() or Equipment.ITEMS[id]["quality"] in qualities

	var pool: Array = Run.stash.filter(func(id): return not Equipment.bound(id) and fits.call(id))
	if pool.is_empty():
		for merc in party:
			for gear_id in merc.gear():
				if not Equipment.ITEMS[gear_id].get("unique", false) and fits.call(gear_id):
					pool.append(gear_id)
	var best:= ""
	for id in pool:
		if best == "" or Equipment.ITEMS[id]["price"] < Equipment.ITEMS[best]["price"]:
			best = id
	return best



static func _drifter_lines() -> Array:
	var lines: Array = MercTypes.open_lines()
	if lines.size() <= 3:
		return lines
	lines.shuffle()
	return lines.slice(0, 3)



static func duel_foe(tier: int) -> String:
	var foe_tier: int = mini(tier + 1, Contracts.MAX_TIER)
	var pool:= []
	for line in MercTypes.BASE_LINES:
		pool.append(MercTypes.LINES[line][foe_tier - 1])
	if "north" in Records.open_factions():
		pool.append_array(EnemyTypes.faction_pool("north").filter(func(id): return EnemyTypes.TYPES[id]["tier"] == foe_tier))
	return pool.pick_random()



static func duel_contract(foe: String) -> Dictionary:
	return { "name": L.t("event.fight.duel"), "faction": EnemyTypes.TYPES[foe]["faction"], "encounter": [foe], "skulls": Contracts.NORMAL,
		"reward": 0, "merit": 0, "weapons": {}, "duel": true }



static func is_safe(choice: Dictionary) -> bool:
	return choice.get("safe", false) or choice["effects"].is_empty()



static func safe_problems(event_id: String) -> PackedStringArray:
	var found: PackedStringArray = []

	if EVENTS[event_id].get("no_escape", false):
		return found
	var safe_choices: Array = EVENTS[event_id]["choices"].filter(func(choice): return is_safe(choice))
	if safe_choices.is_empty():
		found.append("逃げ道が無い")
	for choice in safe_choices:
		var losses:= 0
		for effect in choice["effects"]:
			var amount: int = effect.get("amount", 0)
			match effect["type"]:
				"gamble":
					found.append("逃げ道に確率が絡む")
				"gold":
					losses += 1 if amount < 0 else 0
					if amount < -SAFE_GOLD:
						found.append("逃げ道で失う金が多い")
				"hp_percent":
					losses += 1 if amount < 0 else 0
					if amount < -SAFE_HP_PERCENT:
						found.append("逃げ道で失う HP が多い")
				"next_fatigue":
					losses += 1
					if amount > 1:
						found.append("逃げ道の疲労が多い")
				"hp", "max_hp", "wage", "next_statuses", "lose_item", "die", "leave", "bad_trait", "scar", "duel", "battle", "join_all", "hire", "wage_double", "lose_stash", "max_hp_percent", "revive", "change_calamity", "bet", "orphan", "town_markup", "contest", "gold_percent", "lose_supply", "lose_items", "swap_supply":
					if is_cost(effect) or effect["type"] in ["lose_item", "die", "leave", "bad_trait", "scar", "duel", "battle", "join_all", "hire", "wage_double", "lose_stash", "max_hp_percent", "revive", "change_calamity", "bet", "orphan", "town_markup", "contest", "gold_percent", "lose_supply", "lose_items", "swap_supply"]:
						found.append("逃げ道で起きてはいけないこと: %s" % effect["type"])
		if losses > 1:
			found.append("逃げ道で失うものが2つ以上")
		if choice.has("pick"):
			found.append("逃げ道で傭兵を選ばせる")
	return found



static func other_calamities() -> Array:
	var open: Array = Records.open_calamities()

	return Calamities.uncleared(Calamities.ready_ids().filter(func(id): return id in open and id != Run.calamity))



static func revivable() -> Array:
	var found:= []
	for index in Run.fallen_log.size():
		var pack: Dictionary = Run.fallen_log[index].get("pack", {})
		if not pack.is_empty() and not pack.get("undead", false) and not pack.get("keystone", false):
			found.append(index)
	return found



static func make_undead(record: Dictionary) -> Merc:
	var merc: Merc = SaveGame.unpack_merc(record["pack"])
	merc.undead = true

	merc.armor_lost = 0
	merc.armor_wear = 0
	merc.armor_mended = 0
	var cut_before: int = merc.gear_hp_cut()
	merc.weapon = ""
	merc.armor_item = ""
	merc.refit_max_hp(cut_before)
	merc.fittings = {}
	merc.merit = 0
	merc.free_promotions = 0
	merc.add_max_hp(merc.max_hp * 70 / 100 - merc.max_hp)
	merc.hp = merc.max_hp
	return merc



static func _leavers(party: Array) -> Array:
	return party.filter(func(merc): return not merc.keystone and not merc.undead)



static func _pick_merc(rule: String, party: Array, other: Merc) -> Merc:
	var candidates:= party.filter(func(merc): return merc != other)
	if candidates.is_empty():
		candidates = party
	match rule:
		"front":
			return party[0]
		"leaver":
			return _leavers(party).pick_random()
		"few_traits":
			var growing: Array = party.filter(func(merc): return merc.traits.size() < 3)
			return growing.pick_random() if not growing.is_empty() else null
		"foundling":
			var found: Array = party.filter(func(merc): return merc.foundling)
			return found[0] if not found.is_empty() else null
		"highest_leaver":

			var leavers:= _leavers(party)
			if leavers.is_empty():
				return null
			var top: Merc = leavers[0]
			for merc in leavers:
				if merc.tier > top.tier:
					top = merc
			return top
		"highest":
			var best: Merc = candidates[0]
			for merc in candidates:
				if merc.tier > best.tier:
					best = merc
			return best
		"lowest":
			var best: Merc = candidates[0]
			for merc in candidates:
				if merc.tier < best.tier:
					best = merc
			return best
	return candidates.pick_random()






const CLUE_SERPENT_TEXT:= "event.clue_serpent_text"


static func text(context: Dictionary) -> String:
	var result: String = L.t(EVENTS[context["id"]]["text"])
	if context["id"] == "clue" and Records.serpent_open():
		result = L.t(CLUE_SERPENT_TEXT)

	if context["id"] == "collector" and context.get("collector_again", false):
		result = L.t("event.collector.text_again")
	# 前の遠征で倒れた者の形見なら、その名前で語る
	if context["id"] == "shrine_letter" and String(context.get("heir", {}).get("name", "")) != "":
		result = L.t("event.shrine_letter.text_known", { "name": MercTypes.shown_name(context["heir"]["name"]) })
	result = fill_names(result, context)
	for key in ["a", "b", "recruit"]:
		if context.has(key):
			result = result.replace("{%s}" % key, _merc_name(context[key]))
	if context.has("rumor"):
		result = result.replace("{rumor}", Calamities.calamity_name(context["rumor"]))
	if context.has("foe"):
		var foe: Dictionary = EnemyTypes.TYPES[context["foe"]]
		result = result.replace("{foe}", "%s ★%d" % [EnemyTypes.type_name(context["foe"]), foe["tier"]])
	return result



static func event_name(event_id: String) -> String:
	return L.t(EVENTS[event_id]["name"]) if EVENTS.has(event_id) else ""



static func event_text(event_id: String) -> String:
	return L.t(EVENTS[event_id]["text"]) if EVENTS.has(event_id) else ""



static func choice_name(choice: Dictionary, context: Dictionary) -> String:
	_bind(choice, context)
	var result: String = L.t(choice["name"])
	result = fill_names(result, context)
	for key in context:
		if key.begins_with("ware"):
			result = result.replace("{%s}" % key, Equipment.item_name(context[key]))
		elif key.begins_with("taught"):
			result = result.replace("{%s}" % key, Lessons.card_name(context[key]) if context[key] != "" else L.t("event.word.taught"))
		elif key.begins_with("lesson"):
			result = result.replace("{%s}" % key, lesson_card(context[key]).shown_name())
		elif key == "drifters":
			for i in context[key].size():
				result = result.replace("{d%d}" % (i + 1), MercTypes.shown_name(context[key][i].display_name))
		elif key.begins_with("pledge"):
			result = result.replace("{%s}" % key, pledge_name(context[key]) if context[key] != "" else L.t("event.word.pledge_any"))

	result = result.replace("{guild_fee}", str(guild_fee()))

	return result.replace("{a}", L.t("event.word.top_merc"))


static func lesson_card(card_id: String) -> CardData:
	return load(Paths.card_path(card_id)) as CardData


static func _merc_name(merc: Merc) -> String:
	return L.t("event.merc_name", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name })



static func _who_name(effect: Dictionary, context: Dictionary) -> String:
	match effect.get("who", ""):
		"all":
			return L.t("event.who.all")
		"front":
			return L.t("event.who.front", { "name": _merc_name(context["party"][0]) })

	if context.get(effect["who"]) == null:
		return L.t("event.who.picked")
	return _merc_name(context[effect["who"]])



static func costs(choice: Dictionary, context: Dictionary) -> PackedStringArray:
	_bind(choice, context)
	var lines: PackedStringArray = []
	for effect in choice["effects"]:
		var amount: int = scaled_amount(effect, context)
		var before:= lines.size()
		lines.append_array(_more_costs(effect, context))
		lines.append_array(_cost_line(effect, context, amount))

		var scaled_by:= thanks(scale_of(effect, context)[1])
		if scaled_by != "" and lines.size() > before:
			lines[lines.size() - 1] += scaled_by
	return lines


static func _cost_line(effect: Dictionary, context: Dictionary, amount: int) -> PackedStringArray:
	var lines: PackedStringArray = []
	if true:
		match effect["type"]:
			"gamble":

				if effect["lose"].any(func(inner): return is_cost(inner)):
					lines.append(L.t("event.fx.chance", { "n": pct_text(effect, context, true), "text": L.t("event.sep.list").join(effect_lines(effect["lose"], context)) }) + odds_note(effect, context))
			"promote":
				pass
			"max_hp_percent":
				if amount < 0:
					lines.append(L.t("event.fx.max_hp_percent_down", { "who": _who_name(effect, context), "n": -amount }))
			"bad_trait":
				lines.append(L.t("event.fx.bad_trait", { "who": _who_name(effect, context) }))
			"wage_double":
				lines.append(L.tn("event.fx.wage_double", amount))
			"hire":
				lines.append(L.t("event.fx.gold_down", { "n": hire_price(context["drifters"][effect["key"]]) }))
			"lose_stash":
				lines.append(L.t("event.fx.lose_stash", { "n": amount }))
			"hp_percent":
				if amount < 0:
					lines.append(L.t("event.fx.hp_percent_down", { "who": _who_name(effect, context), "n": -amount }))
			"leave":
				lines.append(L.t("event.fx.leave", { "who": _who_name(effect, context) }))
			"gold":
				if amount < 0:
					lines.append(L.t("event.fx.gold_down", { "n": -amount }))
			"buy_item":
				lines.append(L.t("event.fx.gold_down", { "n": item_price(context) }))
			"hp":
				if amount < 0:
					lines.append(L.t("event.fx.hp_down", { "who": _who_name(effect, context), "n": -amount }))
			"max_hp":
				if amount < 0:
					lines.append(L.t("event.fx.max_hp_down", { "who": _who_name(effect, context), "n": -amount }))
			"wage":
				if amount > 0:
					lines.append(L.t("event.fx.wage_up", { "who": _who_name(effect, context), "n": amount }))
			"next_statuses":
				for status_id in effect["statuses"]:
					lines.append(L.t("event.fx.next_statuses", { "status": Status.display_name(status_id), "n": effect["statuses"][status_id] }))
			"next_fatigue":
				lines.append(L.t("event.fx.next_fatigue", { "n": amount }))
			"lose_item":
				lines.append(L.t("event.fx.give_item", { "item": Equipment.item_name(context["give"]) }) if context.get("give", "") != "" else L.t("event.fx.give_any"))
			"duel":
				lines.append(L.t("event.fx.duel", { "who": _who_name(effect, context) }))
			"scar":
				if int(effect.get("amount", 1)) > 1:
					lines.append(L.t("event.fx.scar_n", { "who": _who_name(effect, context), "n": int(effect["amount"]) }))
				else:
					lines.append(L.t("event.fx.scar", { "who": _who_name(effect, context) }))
	return lines



static func rewards(choice: Dictionary, context: Dictionary) -> PackedStringArray:
	_bind(choice, context)
	var lines: PackedStringArray = []
	for effect in choice["effects"]:
		lines.append_array(_reward_lines(effect, context))

	if leave_bonus(choice, context):
		lines.append_array(_reward_lines(LEAVE_MERIT_EFFECT, context))
	return lines



const LEAVE_MERIT_EFFECT:= { "type": "merit", "amount": 1, "who": "all" }


static func leave_bonus(choice: Dictionary, context: Dictionary) -> bool:
	var event: Dictionary = EVENTS.get(context.get("id", ""), {})
	return str(choice.get("name", "")) == "event.leave" and choice.get("safe", false) and choice["effects"].is_empty() \
		and (event.get("v313", false) or event.get("shrine", false) or event.has("notable"))


static func _reward_lines(effect: Dictionary, context: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var amount: int = scaled_amount(effect, context)
	lines.append_array(_more_rewards(effect, context))
	match effect["type"]:
		"gold":
			if amount > 0:
				lines.append(L.t("event.fx.gold_up", { "n": amount }))
		"hp":
			if amount > 0:
				lines.append(L.t("event.fx.hp_up", { "who": _who_name(effect, context), "n": amount }))
		"merit":
			lines.append(L.t("event.fx.merit", { "who": _who_name(effect, context), "n": amount }))
		"item", "buy_item":
			var got: String = context[effect.get("key", "item")]
			lines.append(item_gain_line(got))
		"heal_full":
			lines.append(L.t("event.fx.heal_full", { "who": _who_name(effect, context) }))
		"duel":
			var duelist = context.get(effect["who"])
			lines.append(L.t("event.fx.duel_win_fine") if duelist != null and duelist.tier >= Contracts.MAX_TIER
				else L.t("event.fx.duel_win"))
		"teach":
			if context.get(effect["key"], "") == "":
				lines.append(L.t("event.fx.teach_any"))
			else:
				var lesson:= lesson_card(context[effect["key"]])
				lines.append(L.t("event.fx.teach", { "who": _who_name(effect, context), "card": lesson.shown_name(), "cost": lesson.cost,
					"text": lesson.describe_for_tier(0).replace("\n", L.t("event.sep.list")) }))
		"armor":
			lines.append(L.t("event.fx.armor", { "who": _who_name(effect, context), "n": amount }))
		"fittings":
			lines.append(L.t("event.fx.fittings", { "list": L.t("event.sep.list").join(context["fits"].map(func(id): return Fittings.fitting_name(id))) }))
		"recruit":
			var recruit: Merc = context[effect.get("key", "recruit")]
			lines.append(L.t("event.fx.recruit", { "name": _merc_name(recruit), "stars": "★".repeat(recruit.tier), "about": recruit.about(), "wage": recruit.wage(),
				"hp": L.t("event.fx.recruit_hp", { "hp": recruit.hp, "max": recruit.max_hp }) if recruit.hp < recruit.max_hp else "",
				"room": L.t("event.fx.if_room") if effect.get("if_room", false) else "" }))
		"max_hp":
			if amount > 0:
				lines.append(L.t("event.fx.max_hp_up", { "who": _who_name(effect, context), "n": amount }))
		"damage":
			lines.append(L.t("event.fx.damage", { "who": _who_name(effect, context), "n": amount }))
		"reward_percent":
			lines.append(L.t("event.fx.reward_percent", { "n": amount }))
		"win_gold":
			lines.append(L.t("event.fx.win_gold", { "n": amount }))
		"skip_wages":
			lines.append(L.t("event.fx.skip_wages_n", { "n": amount }) if amount > 1 else L.t("event.fx.skip_wages"))
		"gamble":

			var win:= effect_lines(effect["win"], context)
			lines.append(L.t("event.fx.chance", { "n": pct_text(effect, context), "text": L.t("event.sep.list").join(win) if not win.is_empty() else L.t("event.fx.lose_nothing") }) + odds_note(effect, context))
			if not effect["lose"].any(func(inner): return is_cost(inner)):
				var lose:= effect_lines(effect["lose"], context)
				lines.append(L.t("event.fx.chance", { "n": pct_text(effect, context, true), "text": L.t("event.sep.list").join(lose) if not lose.is_empty() else L.t("event.fx.gain_nothing") }))
		"promote":
			lines.append(L.t("event.fx.promote", { "who": _who_name(effect, context) }))
		"join_all":
			for drifter in context["drifters"]:
				lines.append(_drifter_line(drifter))
			if context["party"].size() + context["drifters"].size() > Run.max_party():
				lines.append(L.t("event.fx.over_cap", { "n": Run.max_party() }))
		"hire":
			lines.append(_drifter_line(context["drifters"][effect["key"]]))
		"battle":
			var fight: Dictionary = context[effect["key"]]
			if not fight.get("collector", false):
				lines.append(L.t("event.fx.battle", { "foes": Contracts.describe_encounter(fight["encounter"]) }))

			if int(fight.get("reward", 0)) > 0 or fight.get("fitting", "") != "":
				lines.append(L.t("event.fx.battle_gold", { "n": fight["reward"],
				"fitting": L.t("event.fx.battle_fitting", { "name": Fittings.fitting_name(fight["fitting"]) }) if fight.get("fitting", "") != "" else "" }))
		"hp_percent":
			if amount > 0:
				lines.append(L.t("event.fx.hp_percent_up", { "who": _who_name(effect, context), "n": amount }))
		"stay":
			lines.append(L.t("event.fx.stay", { "who": _who_name(effect, context) }))
		"change_calamity":
			lines.append(L.t("event.fx.change_calamity", { "name": Calamities.calamity_name(context["rumor"]) }))
		"revive":
			var back: String = L.t("event.fx.revive_any")
			if context.get("f") != null:
				back = L.t("event.merc_name", { "name": Run.fallen_log[context["f"]]["name"], "job": Run.fallen_log[context["f"]]["job"] })
			lines.append(L.t("event.fx.revive", { "who": back }))
		"tier_gold":
			lines.append(L.t("event.fx.tier_gold", { "n": _tier_gold(effect, context) }))
	return lines




static func item_gain_line(item: String) -> String:
	return L.t("event.fx.item", { "item": Equipment.item_name(item), "effects": L.t("event.sep.list").join(Equipment.effects(item)) })


static func effect_lines(effects: Array, context: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	for effect in effects:
		lines.append_array(costs({ "effects": [effect] }, context))
		lines.append_array(_reward_lines(effect, context))
	return lines



static func _drifter_line(merc: Merc) -> String:
	return L.t("event.fx.drifter", { "name": _merc_name(merc), "stars": "★".repeat(merc.tier), "about": merc.about(), "wage": merc.wage() })



static func hire_price(merc: Merc) -> int:
	var price: int = Run.hire_markup(MercTypes.HIRE_COSTS[merc.tier] * Traits.hire_percent(merc.traits) / 100)
	return Run.quick_cost(price * Origins.stat(Run.origin, "bow_hire_percent", 100) / 100 if merc.line() == "弓" else price)



static func _tier_gold(effect: Dictionary, context: Dictionary) -> int:
	var total:= 0
	for merc in _targets(effect, context):
		total += merc.tier * effect["amount"]
	return total



static func add_bad_trait(merc: Merc) -> String:
	var bad_count: int = merc.traits.filter(func(id): return not Traits.TRAITS[id]["good"]).size()
	if bad_count >= Traits.MAX_BAD:
		merc.add_max_hp(-4)
		return L.t("event.note.max_hp_cut", { "name": MercTypes.shown_name(merc.display_name) })
	var swapped:= ""
	if merc.traits.size() >= 3:
		var goods: Array = merc.traits.filter(func(id): return Traits.TRAITS[id]["good"])
		swapped = goods.pick_random()
		merc.remove_trait(swapped)
	var pool: Array = Traits.TRAITS.keys().filter(func(id): return not Traits.TRAITS[id]["good"] and Traits.fits(id, merc.traits))
	if pool.is_empty():
		merc.add_max_hp(-4)
		return L.t("event.note.max_hp_cut", { "name": MercTypes.shown_name(merc.display_name) })
	var gained: String = pool.pick_random()
	merc.set_trait(gained)
	return L.t("event.note.bad_trait", { "name": MercTypes.shown_name(merc.display_name), "trait": Traits.trait_name(gained),
		"swap": L.t("event.note.bad_trait_swap", { "trait": Traits.trait_name(swapped) }) if swapped != "" else "" })



static func item_price(context: Dictionary) -> int:
	return Run.quick_cost(Equipment.ITEMS[context["item"]]["price"] / 2)




static func taught_pick_ok(rules: Dictionary, merc: Merc, context: Dictionary) -> bool:
	if rules.get("living", false) and merc.undead:
		return false
	if rules.has("line") and merc.line() != rules["line"]:
		return false
	if rules.has("taught"):
		var id: String = context.get(rules["taught"], "")
		return id != "" and Lessons.learn_block(merc, id) == ""
	return true



const BRAWL_CHANCES:= { 1: 60, 2: 68, 3: 76, 4: 84, 5: 90 }


static func brawl_chance(merc: Merc) -> int:
	return BRAWL_CHANCES.get(clampi(merc.tier, 1, 5), 60) if merc != null else 60


static func blocked_reason(choice: Dictionary, context: Dictionary) -> String:

	if is_hidden(choice, context) and not choice.has("hide_unless"):
		return L.t("event.block.hidden")
	_bind(choice, context)

	var rules: Dictionary = choice.get("pick", {})
	if (rules.has("taught") or rules.has("line")) and not context["party"].any(func(merc): return taught_pick_ok(rules, merc, context)):
		return L.t("event.block.no_line", { "line": MercTypes.line_name(rules["line"]) }) if rules.has("line") and not context["party"].any(func(merc): return merc.line() == rules["line"]) else L.t("event.block.no_learner")

	if choice.has("pick") and pick_pool(choice, context, false).size() < (2 if choice["pick"].get("two", false) else 1):
		return L.t("event.block.no_one")

	var no_card:= Ev313.card_block(choice, context)
	if no_card != "":
		return no_card
	var gold_needed:= 0
	for effect in choice["effects"]:
		var more:= _more_blocked(effect, context)
		if more != "":
			return more
		match effect["type"]:
			"gold":
				gold_needed += maxi(-scaled_amount(effect, context), 0)
			"buy_item":
				gold_needed += item_price(context)
			"recruit":
				if effect.get("if_room", false):
					continue
				if context["party"].size() + Quests.lent_count() >= Run.max_party():
					return L.t("event.block.full")
				if Vows.join_block(context[effect.get("key", "recruit")]) != "":
					return Vows.join_block(context[effect.get("key", "recruit")])
			"lose_item":
				if context.get("give", "") == "":
					return L.t("event.block.no_give")
			"item":
				if effect.get("key", "") in context.get("sold", []):
					return L.t("event.block.sold")
			"revive":
				if revivable().is_empty():
					return L.t("event.block.no_revive")
				if context["party"].size() + Quests.lent_count() >= Run.max_party():
					return L.t("event.block.full")
			"hire":
				var drifter: Merc = context["drifters"][effect["key"]]
				gold_needed += hire_price(drifter)
				if context["party"].size() + Quests.lent_count() >= Run.max_party():
					return L.t("event.block.full")
				if Vows.join_block(drifter) != "":
					return Vows.join_block(drifter)
			"join_all":
				for drifter in context["drifters"]:
					if Vows.join_block(drifter) != "":
						return Vows.join_block(drifter)
			"lose_stash", "gamble":
				var risky: Array = effect.get("lose", []) + [effect]
				if risky.any(func(inner): return inner["type"] == "lose_stash") and Run.stash.is_empty() and Run.fittings.is_empty():
					return L.t("event.block.empty_stash")

	if gold_needed > 0 and not Run.can_afford(gold_needed) and not is_safe(choice):
		return L.t("event.block.no_gold")
	return ""



static func gold_needed(choice: Dictionary, context: Dictionary) -> int:
	_bind(choice, context)
	var total:= 0
	for effect in choice["effects"]:
		match effect["type"]:
			"gold":
				total += maxi(-scaled_amount(effect, context), 0)
			"buy_item":
				total += item_price(context)
			"hire":
				total += hire_price(context["drifters"][effect["key"]])
	return total





static func apply(choice: Dictionary, context: Dictionary) -> PackedStringArray:
	_bind(choice, context)
	var notes: PackedStringArray = []

	if choice.get("again", false):
		context["dealt"] = context.get("dealt", []) + [choice_name(choice, context)]

	Run.money_kind = "event"
	for effect in choice["effects"]:
		_apply_effect(effect, context, notes)

	if leave_bonus(choice, context):
		_apply_effect(LEAVE_MERIT_EFFECT, context, notes)
	Run.money_kind = ""

	if choice.get("again", false):
		for effect in choice["effects"]:
			if effect["type"] == "item":
				context["sold"] = context.get("sold", []) + [effect["key"]]
		if EVENTS[context["id"]].has("give"):
			context["give"] = give_for(context["id"], context["party"])
	return notes




static func leave_lines(context: Dictionary) -> PackedStringArray:
	var dealt: Array = context.get("dealt", [])
	if dealt.is_empty():
		return PackedStringArray([L.t("event.note.nothing")])
	var event: Dictionary = EVENTS.get(context.get("id", ""), {})
	var shop: bool = event.has("wares") or event.has("offer")
	return PackedStringArray([L.t("event.note.done_shopping" if shop else "event.note.done_business"), L.t("event.note.dealt", { "list": L.t("event.sep.list").join(dealt) })])


static func _targets(effect: Dictionary, context: Dictionary) -> Array:
	match effect.get("who", ""):
		"all":
			return context["party"]
		"front":
			return [context["party"][0]]

	return [context[effect["who"]]] if context.get(effect["who"]) != null else []


static func _apply_effect(effect: Dictionary, context: Dictionary, notes: PackedStringArray) -> void:
	var amount: int = scaled_amount(effect, context)
	if _apply_more(effect, context, notes):
		return
	match effect["type"]:
		"gold":

			if amount >= 0:
				Run.gold += amount
			else:
				Run.charge("event", -amount)
		"hp":
			for merc in _targets(effect, context):

				if merc.undead and amount > 0:
					continue

				merc.hp = clampi(merc.hp + amount, 1, merc.max_hp)
		"merit":
			for merc in _targets(effect, context):
				if not merc.undead:
					merc.merit += amount
		"item":
			Run.stash.append(context[effect.get("key", "item")])
		"heal_full":
			for merc in _targets(effect, context):
				if not merc.undead:
					merc.hp = merc.max_hp
		"armor":
			for merc in _targets(effect, context):
				merc.bonus_armor += amount
		"promote":
			for merc in _targets(effect, context):
				if merc.tier < Contracts.MAX_TIER:
					merc.free_promotions += 1
		"bad_trait":
			for merc in _targets(effect, context):
				notes.append(add_bad_trait(merc))
		"wage_double":
			Run.wage_double_left += amount
		"join_all":
			for drifter in context["drifters"]:
				drifter.history["joined"] = WorldMap.story_where() if not Run.map.is_empty() else ""
				context["party"].append(drifter)
		"hire":
			var hired: Merc = context["drifters"][effect["key"]]
			Run.gold -= hire_price(hired)
			hired.history["joined"] = WorldMap.story_where() if not Run.map.is_empty() else ""
			context["party"].append(hired)
		"battle":
			Run.contract = context[effect["key"]]
			context["battle"] = true
		"lose_stash":
			var lost: PackedStringArray = []
			for n in amount:
				var pool:= []
				for id in Run.stash:
					if Equipment.ITEMS[id]["quality"] <= Equipment.FINE and not Equipment.bound(id):
						pool.append(["item", id])
				for id in Run.fittings:
					pool.append(["fitting", id])
				if pool.is_empty():
					break
				var gone: Array = pool.pick_random()
				if gone[0] == "item":
					Run.stash.erase(gone[1])
					lost.append(Equipment.item_name(gone[1]))
				else:
					Run.fittings.erase(gone[1])
					lost.append(L.t("event.note.lost_fitting", { "name": Fittings.fitting_name(gone[1]) }))
			notes.append(L.t("event.note.lost", { "list": L.t("event.sep.list").join(lost) }) if not lost.is_empty() else L.t("event.note.lost_none"))
		"hp_percent":
			for merc in _targets(effect, context):
				if merc.undead and amount > 0:
					continue
				merc.hp = clampi(merc.hp + merc.max_hp * amount / 100, mini(merc.hp, 1), merc.max_hp)
		"stay":
			pass
		"change_calamity":


			if Origins.fixed_calamity(Run.origin) != "":
				notes.append(L.t("egg.calamity_fixed"))
			else:
				Run.calamity = context["rumor"]
				notes.append(L.t("event.note.calamity_changed", { "name": Calamities.calamity_name(Run.calamity) }))
		"max_hp_percent":
			for merc in _targets(effect, context):
				merc.add_max_hp(merc.max_hp * amount / 100)
		"revive":

			var index: int = context["f"] if context.get("f") != null else revivable()[0]
			var returned:= make_undead(Run.fallen_log[index])
			Run.fallen_log.remove_at(index)
			context["party"].append(returned)
			notes.append(L.t("event.note.revived", { "name": _merc_name(returned) }))
		"tier_gold":
			Run.gold += _tier_gold(effect, context)
		"leave":
			for merc in _targets(effect, context):

				for left_gear in merc.unequip_all():
					Repair.stash_put(left_gear, merc.last_wear if Equipment.ITEMS[left_gear]["slot"] == Equipment.ARMOR else 0)
				Tally.note_left(merc)
				context["party"].erase(merc)
				notes.append(L.t("event.note.left", { "name": _merc_name(merc) }))
		"duel":
			for merc in _targets(effect, context):
				Run.duelist = context["party"].find(merc)
				Run.contract = duel_contract(context["foe"])
				context["battle"] = true
				notes.append(L.t("event.note.duel", { "name": _merc_name(merc) }))
		"teach":
			for merc in _targets(effect, context):

				if String(effect["key"]).begins_with("taught") and (context.get(effect["key"], "") == "" or Lessons.learn_block(merc, context[effect["key"]]) != ""):
					continue
				merc.learned.append(context[effect["key"]])
				merc.refresh_cards()
		"scar":
			for merc in _targets(effect, context):
				merc.wounds += int(effect.get("amount", 1))
				merc.refresh_cards()
		"fittings":
			for id in context["fits"]:
				Run.fittings.append(id)
				Records.note_fitting(id)

			if Fittings.notice_for(context["fits"]) != "":
				notes.append(Fittings.notice_for(context["fits"]))
		"lose_item":

			var given: String = context.get("give", "")
			if given in Run.stash:
				Run.stash.erase(given)
			else:
				for merc in context["party"]:
					if _take_from_merc(merc, given):
						break
		"buy_item":
			Run.gold -= item_price(context)
			Run.stash.append(context["item"])
		"recruit":
			var joining: Merc = context[effect.get("key", "recruit")]
			if context["party"].size() < Run.max_party() and Vows.join_block(joining) == "":
				joining.history["joined"] = WorldMap.story_where() if not Run.map.is_empty() else ""
				context["party"].append(joining)
		"max_hp":
			for merc in _targets(effect, context):
				merc.add_max_hp(amount)
		"wage":
			for merc in _targets(effect, context):
				merc.bonus_wage += amount
		"damage":
			for merc in _targets(effect, context):
				merc.bonus_damage += amount
		"next_statuses":
			for status_id in effect["statuses"]:
				Run.next_statuses[status_id] = Run.next_statuses.get(status_id, 0) + effect["statuses"][status_id]
		"next_fatigue":
			Run.next_fatigue += amount
		"reward_percent":
			Run.reward_percent += amount
		"win_gold":
			Run.win_gold += amount
		"skip_wages":
			Run.skip_wages = true
			Run.skip_wages_left = maxi(amount, 1)
		"gamble":
			var won: bool = randi() % 100 < chance_of(effect, context)
			var outcome: Array = effect["win"] if won else effect["lose"]

			var gained:= effect_lines(outcome, context)

			notes.append(L.t("event.note.gamble", { "result": L.t("event.note.won") if won else L.t("event.note.lost_roll"),
				"text": L.t("event.sep.list").join(gained) if not gained.is_empty() else (L.t("event.note.won_nothing_lost") if won else L.t("event.note.lost_nothing_gained")) }))
			for inner in outcome:
				_apply_effect(inner, context, notes)





static func is_cost(effect: Dictionary) -> bool:
	if _more_is_cost(effect):
		return true
	var amount: int = effect.get("amount", 0)
	match effect["type"]:
		"gold", "hp", "max_hp":
			return amount < 0
		"wage":
			return amount > 0
		"buy_item", "next_statuses", "next_fatigue", "lose_item", "scar", "duel", "bad_trait", "wage_double", "hire", "lose_stash", "leave":
			return true
		"hp_percent", "max_hp_percent":
			return amount < 0
	return false



static func is_reward(effect: Dictionary) -> bool:
	if _more_is_reward(effect):
		return true
	var amount: int = effect.get("amount", 0)
	match effect["type"]:
		"gold", "hp", "max_hp":
			return amount > 0
		"merit", "item", "buy_item", "recruit", "damage", "reward_percent", "win_gold", "skip_wages", "heal_full", "armor", "fittings", "teach", "duel", "promote", "join_all", "hire", "battle", "stay", "tier_gold", "revive", "change_calamity":
			return true
		"gamble":
			var win_pays: bool = effect["win"].any(func(inner): return is_reward(inner))
			var lose_pays: bool = effect["lose"].any(func(inner): return is_reward(inner))
			return win_pays
	return false
















const ANY_GOLD_PERCENT:= [100, 150, 200]

const CONTEST_LOW:= [15, 40]
const CONTEST_HIGH:= [30, 80]

const FEVER_TRAIT:= "tough"
const FEVER_HP:= 4



static func layer() -> int:

	return mini(Run.act + 1, 3)



static func in_layer(event_id: String) -> bool:
	var where: int = EVENTS[event_id].get("layer", 0)

	return where == 0 or where == layer() or (EVENTS[event_id].get("and_later", false) and layer() >= where)



static func guild_fee() -> int:
	return Run.with_credit(Run.quick_cost(Run.shop_markup(Supplies.guild_fee())))



static func scaled_amount(effect: Dictionary, context: Dictionary) -> int:
	var amount: int = effect.get("amount", 0)

	if effect.get("guild_fee", false):
		return -guild_fee()
	if effect["type"] in ["gold", "win_gold"] and context.has("id"):
		var event: Dictionary = EVENTS[context["id"]]

		if event.get("layer", 0) == 0 and (event.get("shrine", false) or not event.get("jackpot", false)) and not event.get("flat_gold", false):
			amount = amount * ANY_GOLD_PERCENT[clampi(Run.act, 0, ANY_GOLD_PERCENT.size() - 1)] / 100

		if effect.get("per_head", false):
			amount *= maxi(context.get("party", []).size(), 1)

	var percent: int = scale_of(effect, context)[0]
	amount = amount * percent / 100 if percent != 100 else amount
	# クイックモード：出来事で払う金も半額（借金の返済・取り立ては、そのまま）
	if effect["type"] == "gold" and amount < 0 and String(context.get("id", "")) not in ["loan_due", "collector"]:
		return -Run.quick_cost(-amount)
	return amount



static func lapse_chain() -> void:
	if not Run.chain.is_empty() and Run.chain["layer"] < layer():
		Run.chain = {}
		Run.orphan = false



static func chain_event(party: Array) -> String:
	lapse_chain()
	if Run.chain.is_empty() or Run.chain["layer"] != layer():
		return ""
	var next: String = Run.chain["next"]
	Run.chain = {}

	Run.orphan = false

	return next if EVENTS.has(next) and not Ev313.retired(next) and _condition_met(next, party) else ""



static func chain_text() -> String:
	if Run.chain.is_empty():
		return ""
	var note: String = Run.chain.get("note", "")
	return L.t("event.chain_text", { "note": L.t(note) if L.has(note) else note, "map": WorldMap.act_name(Run.chain["layer"] - 1) })



static func in_pool(event_id: String) -> bool:
	var event: Dictionary = EVENTS[event_id]

	if event.get("special", false) or not in_layer(event_id):
		return false

	if not event.get("v313", false):
		return false
	if event.has("chain"):

		return event.get("step", 1) == 1 and Run.chain.is_empty() and event["chain"] not in Run.chains_done
	return true




static func seize_plan(party: Array) -> Array:
	var pool:= []
	for id in Run.stash:
		if Equipment.bound(id):
			continue
		pool.append({ "from": "stash", "id": id, "name": Equipment.item_name(id), "price": Equipment.sell_price(id) })
	for id in Run.fittings:
		pool.append({ "from": "fitting", "id": id, "name": Fittings.fitting_name(id), "price": Fittings.sell_price(id) })
	for merc in party:
		for gear_id in merc.gear():
			if not Equipment.ITEMS[gear_id].get("unique", false):
				pool.append({ "from": "merc", "id": gear_id, "name": L.t("event.seize.carried", { "item": Equipment.item_name(gear_id), "name": MercTypes.shown_name(merc.display_name) }),
					"price": Equipment.sell_price(gear_id), "merc": merc })
	pool.sort_custom(func(a, b): return a["price"] > b["price"])
	var plan:= []
	var left: int = Run.debt()
	for entry in pool:
		if left < Run.debt_limit():
			break
		plan.append(entry)
		left -= entry["price"]
	return plan



static func seize_enough(party: Array) -> bool:
	var left: int = Run.debt()
	for entry in seize_plan(party):
		left -= entry["price"]
	return left < Run.debt_limit()



static func contest_chance(merc: Merc) -> int:
	var span: int = CONTEST_HIGH[0] - CONTEST_LOW[0]
	return clampi(CONTEST_LOW[1] + (merc.max_hp - CONTEST_LOW[0]) * (CONTEST_HIGH[1] - CONTEST_LOW[1]) / span, CONTEST_LOW[1], CONTEST_HIGH[1])




static func chance_of(effect: Dictionary, context: Dictionary = {}) -> int:
	return odds_shift(effect, context, base_chance(effect))[0]



static func base_chance(effect: Dictionary) -> int:
	return mini(effect.get("chance", 0) + Supplies.stat("gamble_bonus"), 100)


static func tradable_supplies(rarities: Array = [Supplies.NORMAL, Supplies.RARE, Supplies.EPIC]) -> Array:
	return Run.supplies.filter(func(id): return Supplies.SUPPLIES.get(id, {}).get("rarity", "") in rarities)



static func free_supplies(rarity: String, taken: Array = []) -> Array:
	return Supplies.of_rarity(rarity).filter(func(id): return id not in Run.supplies and id not in taken and Records.supply_open(id) and Supplies.path_ok(id))





static func choice_goods(choice: Dictionary, context: Dictionary) -> Dictionary:
	var goods:= { "give": [], "get": [] }
	_collect_goods(choice.get("effects", []), context, goods)
	return goods


static func _collect_goods(effects: Array, context: Dictionary, goods: Dictionary) -> void:
	for effect in effects:
		var key:= str(effect.get("key", ""))
		match effect["type"]:
			"lose_item":
				if str(context.get("give", "")) != "":
					goods["give"].append(["item", context["give"]])
			"lose_items":
				var party: Array = context.get("party", [])
				for id in giveable_items(party).slice(0, effect.get("amount", 1)):
					goods["give"].append(["item", id])
			"swap_supply":
				if str(context.get("give_supply", "")) != "":
					goods["give"].append(["supply", context["give_supply"]])
				if str(context.get(key, "")) != "":
					goods["get"].append(["supply", context[key]])
			"lose_supply", "give_supply":
				if str(context.get(key, "")) != "":
					goods["give"].append(["supply", context[key]])
			"pledge":
				var pledged: String = str(context.get(key, ""))
				if pledged != "":
					goods["give"].append(["item" if pledged.begins_with("gear:") else "supply", pledged.get_slice(":", 1)])
			"supply":
				if str(context.get(key, "")) != "" and Supplies.SUPPLIES.has(context[key]):
					goods["get"].append(["supply", context[key]])
			"item", "mine":
				if str(context.get(key, "")) != "" and Equipment.ITEMS.has(context[key]):
					goods["get"].append(["item", context[key]])
			"gamble":
				_collect_goods(effect.get("win", []), context, goods)
				_collect_goods(effect.get("lose", []), context, goods)


static func giveable_items(party: Array) -> Array:
	var pool: Array = Run.stash.filter(func(id): return not Equipment.bound(id))
	for merc in party:
		for gear_id in merc.gear():
			if not Equipment.ITEMS[gear_id].get("unique", false):
				pool.append(gear_id)
	pool.sort_custom(func(a, b): return Equipment.ITEMS[a]["price"] < Equipment.ITEMS[b]["price"])
	return pool



static func _reroll_traits(merc: Merc, good: bool, count: int) -> void:
	for id in merc.traits.duplicate():
		merc.remove_trait(id)
	if not Traits.enabled:
		return
	for n in count:
		var pool: Array = Traits.TRAITS.keys().filter(func(id): return Traits.TRAITS[id]["good"] == good and Traits.fits(id, merc.traits))
		if not pool.is_empty():
			merc.set_trait(pool.pick_random())



static func _more_condition(event_id: String, party: Array) -> bool:
	var event: Dictionary = EVENTS[event_id]

	if (event.get("v313", false) or event.get("shrine", false)) and not Ev313.condition(event_id, party):
		return false
	match event.get("condition", ""):
		"has_bad_trait":
			return party.any(func(merc): return merc.traits.any(func(id): return not Traits.TRAITS[id]["good"]))
		"has_fitted":
			return party.any(func(merc): return not merc.fitted_cards().is_empty())
		"has_fallen":
			return not Run.fallen_log.is_empty()
		"oath_pair":

			return party.filter(func(merc): return not merc.undead and "lone" not in merc.traits and merc.oath_mate == "").size() >= 2
		"not_cured":

			return not Run.no_poison
		"two_mercs":
			return party.size() >= 2
		"few_traits":
			return Traits.enabled and party.any(func(merc): return merc.traits.size() < 3)
		"foundling":
			return party.any(func(merc): return merc.foundling)
		"barter":
			return tradable_supplies().any(func(id): return free_supplies(Supplies.SUPPLIES[id]["rarity"]).size() >= 2)
		"guild_room":

			return Supplies.license_open()
		"offer":

			var need:= {}
			for key in event.get("offer", {}):
				need[event["offer"][key]] = need.get(event["offer"][key], 0) + 1
			for rarity in need:
				if free_supplies(rarity).size() < need[rarity]:
					return false
	return true



static func _make_more(event: Dictionary, context: Dictionary, party: Array, tier: int) -> void:
	var taken: Array = party.map(func(merc): return merc.display_name)
	var row: int = clampi(Run.map_pos[0], 0, WorldMap.ROWS - 1)
	var depth: int = WorldMap.depth_at(Run.act, row)
	var cap: int = WorldMap.max_enemies_at(Run.act, row)
	var late: bool = WorldMap.is_late(Run.act)
	match event.get("item", ""):
		"fine":
			context["item"] = Equipment.roll_quality(Equipment.FINE)
		"fine_armor":
			context["item"] = Equipment.ITEMS.keys().filter(func(id): return Equipment.ITEMS[id]["slot"] == Equipment.ARMOR \
		and Equipment.ITEMS[id]["quality"] == Equipment.FINE and not Equipment.ITEMS[id].get("unique", false) and Equipment.circulates(id) and not Equipment.line_closed(id)).pick_random()
	if event.get("common", false):
		context["common"] = Equipment.roll_quality(Equipment.COMMON)

	if event.get("mine", false):
		var found:= []
		for attempt in 30:
			var one: String = Equipment.roll_graded(Grades.RARE)
			if one != "" and one not in found:
				found.append(one)
			if found.size() >= 3:
				break
		for i in 3:
			context["m%d" % (i + 1)] = found[i % found.size()] if not found.is_empty() else Equipment.roll_quality(Equipment.FINE)
		context["m_low"] = Equipment.roll_graded(Grades.FINE)

	if event.get("cursed", false):
		context["cursed"] = Equipment.roll_graded(Grades.RARE, Equipment.ARMOR)
	if event.get("relic", false):
		var relic: String = Equipment.roll_relic()
		context["relic"] = relic if relic != "" else Equipment.roll_quality(Equipment.FINE)

	if event.get("knight", false):
		var knight: Merc = MercTypes.make_recruit(taken, 3, "盾", false)
		knight.hp = maxi(knight.max_hp / 2, 1)
		context["knight"] = knight

	if event.get("muster", false):
		var soldier: Merc = MercTypes.make_recruit(taken, 3, "", false)
		_reroll_traits(soldier, false, 2)
		context["muster"] = soldier

	if event.get("kids", false):
		var number:= 1
		for line in MercTypes.BASE_LINES:
			var kid: Merc = MercTypes.make_recruit(taken, 2, line, false)
			_reroll_traits(kid, true, 2)
			kid.foundling = true
			context["kid%d" % number] = kid
			number += 1

	var offered:= []
	for key in event.get("offer", {}):
		var pool: Array = free_supplies(event["offer"][key], offered)
		context[key] = pool.pick_random() if not pool.is_empty() else ""
		offered.append(context[key])

	if event.get("pledges", false):
		var pledges: Array = pledge_candidates(party)
		for i in 3:
			context["pledge%d" % (i + 1)] = pledges[i] if i < pledges.size() else ""
	if event.get("stake", false):
		var stakes: Array = tradable_supplies([Supplies.NORMAL])
		context["stake"] = stakes.pick_random() if not stakes.is_empty() else ""
	if event.get("barter", false):
		var givable: Array = tradable_supplies().filter(func(id): return free_supplies(Supplies.SUPPLIES[id]["rarity"]).size() >= 2)
		context["give_supply"] = givable.pick_random() if not givable.is_empty() else ""
		var others: Array = free_supplies(Supplies.SUPPLIES[context["give_supply"]]["rarity"]) if context["give_supply"] != "" else ["", ""]
		others.shuffle()
		context["s1"] = others[0]
		context["s2"] = others[1]

	if event.get("guards", false):
		var guards: Dictionary = Contracts.make_fight(tier, Contracts.NORMAL, depth, cap, false, false, EnemyTypes.HUMAN, 0, true)
		guards["name"] = L.t("event.fight.armory_guards")
		guards["loot"] = Equipment.roll_quality(Equipment.FINE)
		context["guards"] = guards
	if event.get("taxmen", false):
		var taxmen: Dictionary = Contracts.make_fight(tier, Contracts.NORMAL, depth, cap, false, false, EnemyTypes.HUMAN, 0, true)
		taxmen["name"] = L.t("event.fight.taxmen")
		taxmen["reward"] = taxmen["reward"] / 2
		context["taxmen"] = taxmen
	if event.get("envoy", false):
		var target: Dictionary = Contracts.make_fight(tier, Contracts.DANGEROUS, depth, cap, false, late, "", mini(Run.act + 1, 3), true)
		target["name"] = L.t("event.fight.envoy")
		target["supply"] = context.get("r1", "")
		context["envoy"] = target
	if event.get("avenge", false):
		var chief: Dictionary = Contracts.make_fight(tier, Contracts.DANGEROUS, depth, 3, false, late, "bandit", 2, true)
		chief["name"] = L.t("event.fight.bandit_chief")
		chief["reward"] = 120
		chief["loot"] = Equipment.roll_quality(Equipment.FINE)
		chief["bonus_merit"] = 2
		context["avenge"] = chief



	if event.get("collector", false):
		var heavies: Dictionary = Contracts.make_fight(tier, Contracts.DANGEROUS, depth, 3, false, true, "bandit", 0, true)
		heavies["name"] = L.t("event.fight.collector")
		if heavies["encounter"].size() < COLLECTOR_GUARDS_MAX:
			heavies["encounter"].append(Contracts.build("bandit", [tier])[0])
		heavies["encounter"].append(COLLECTOR_TYPE)
		heavies["leader"] = heavies["encounter"].size() - 1
		var visit: int = maxi(Run.collector_visits, 1)
		heavies["collector_visit"] = visit
		heavies["leader_hp"] = ((COLLECTOR_HP + COLLECTOR_HP_PER_TIER * tier) * (100 + COLLECTOR_AGAIN_HP_PERCENT * (visit - 1)) + 99) / 100
		context["collector_again"] = visit >= 2
		heavies["reward"] = 0
		heavies["fitting"] = ""
		heavies["collector"] = true
		heavies["open"] = true
		context["collector_fight"] = heavies

	if event.get("loan_collector", false):
		var lenders: Dictionary = Contracts.make_fight(tier, Contracts.DANGEROUS, depth, 3, false, late, "bandit", 0, true)
		lenders["name"] = L.t("event.fight.lenders")
		lenders["encounter"].append("debt_collector")
		lenders["leader"] = lenders["encounter"].size() - 1
		lenders["leader_hp"] = 20 + 16 * tier
		lenders["reward"] = 0
		lenders["fitting"] = ""
		lenders["loan_collector"] = true
		lenders["open"] = true
		context["loan_fight"] = lenders

	if event.get("bloom", false) and context.get("a") != null:
		var blooms: Array = Traits.TRAITS.keys().filter(func(id): return Traits.TRAITS[id]["good"] and Traits.fits(id, context["a"].traits))
		context["bloom"] = blooms.pick_random() if not blooms.is_empty() else ""



static func fill_names(source: String, context: Dictionary) -> String:
	var result:= source
	for key in context:
		var value = context[key]
		if value is Merc:
			result = result.replace("{%s}" % key, _merc_name(value) if key in ["a", "b", "recruit", "muster"] else MercTypes.shown_name(value.display_name))
		elif value is String and Supplies.SUPPLIES.has(value):
			result = result.replace("{%s}" % key, Supplies.supply_name(value))

	return Notables.rename_in(result.replace("{calamity}", Calamities.calamity_name(Run.calamity)))



static func first_bad_trait(merc: Merc) -> String:
	for id in merc.traits:
		if not Traits.TRAITS[id]["good"]:
			return id
	return ""




static func pledge_candidates(party: Array) -> Array:
	var found:= []
	for id in giveable_items(party):
		if Grades.of_item(id) in [Grades.RARE, Grades.MASTER, Grades.RELIC] and "gear:" + id not in found:
			found.append("gear:" + id)
	for id in Run.supplies:
		if Grades.of_supply(id) in [Grades.RARE, Grades.MASTER, Grades.RELIC] and not Supplies.SUPPLIES.get(id, {}).has("party") and "supply:" + id not in found:
			found.append("supply:" + id)
	return found



static func pledge_name(entry: String) -> String:
	var id:= entry.get_slice(":", 1)
	if entry.begins_with("gear:"):
		return L.t("event.pledge.gear", { "grade": Grades.grade_name(Grades.of_item(id)), "name": Equipment.item_name(id) })
	return L.t("event.pledge.supply", { "grade": Grades.grade_name(Grades.of_supply(id)), "name": Supplies.supply_name(id) })



static func _more_costs(effect: Dictionary, context: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = _costs_261(effect, context)
	lines.append_array(Ev313.costs(effect, context))
	var amount: int = effect.get("amount", 0)
	match effect["type"]:
		"quest_well":

			lines.append(L.t("event.fx.quest_well"))
		"brawl":
			var fighter = context.get(effect["who"])
			if fighter != null:
				lines.append(L.t("event.fx.brawl_lose", { "n": pct_from(brawl_chance(fighter), effect, context, true), "name": _merc_name(fighter), "hp": effect["hp_percent"] }))
			else:
				lines.append(L.t("event.fx.brawl_lose_any", { "hp": effect["hp_percent"] }))
		"pledge":
			var pledged: String = context.get(effect["key"], "")
			lines.append(L.t("event.fx.pledge", { "item": pledge_name(pledged) if pledged != "" else L.t("event.word.pledge_any") }))
		"afflict":
			for status_id in effect["statuses"]:
				lines.append(L.tn("event.fx.afflict", effect.get("battles", 1), { "who": _who_name(effect, context),
					"status": Status.display_name(status_id), "amount": effect["statuses"][status_id] }))
		"bet":
			lines.append(L.t("event.fx.bet_lose", { "n": pct_text(effect, context, true), "gold": Run.gold / 2 }))
		"orphan":
			lines.append(L.t("event.fx.orphan"))
		"town_markup":
			lines.append(L.t("event.fx.town_markup", { "n": amount }))
		"contest":
			var contestant = context.get(effect["who"])
			if contestant != null:
				lines.append(L.t("event.fx.contest_lose", { "n": pct_from(contest_chance(contestant), effect, context, true), "name": _merc_name(contestant), "hp": effect["hp_percent"] }))
			else:
				lines.append(L.t("event.fx.contest_lose_any", { "hp": effect["hp_percent"] }))
		"gold_percent":
			if amount < 0:
				lines.append(L.t("event.fx.gold_percent", { "n": -amount, "gold": Run.gold * -amount / 100 }))
		"lose_supply":
			lines.append(L.t("event.fx.lose_supply", { "name": Supplies.supply_name(context.get(effect["key"], "")) }))
		"swap_supply":
			lines.append(L.t("event.fx.give_supply", { "name": Supplies.supply_name(context.get("give_supply", "")) }))
		"seize":
			var plan:= seize_plan(context["party"])
			if not plan.is_empty():
				lines.append(L.t("event.fx.seize", { "list": L.t("event.sep.list").join(plan.map(func(entry): return L.t("event.fx.seize_item", { "name": entry["name"], "price": entry["price"] }))) }))
		"hand_over":
			var leaver = context.get(effect["who"])
			lines.append(L.t("event.fx.hand_over", { "name": _merc_name(leaver) if leaver != null else L.t("event.who.picked") }))
		"lose_items":
			var given: Array = giveable_items(context["party"]).slice(0, amount)
			lines.append(L.t("event.fx.lose_items", { "n": amount, "list": L.t("event.fx.lose_items_list", { "list": L.t("event.sep.list").join(given.map(func(id): return Equipment.item_name(id))) }) if given.size() >= amount else "" }))
	return lines



static func _more_rewards(effect: Dictionary, context: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = _rewards_261(effect, context)
	lines.append_array(NotableScenes.rewards(effect, context))
	lines.append_array(Ev313.rewards(effect, context))
	var amount: int = effect.get("amount", 0)
	match effect["type"]:
		"quest_well":

			lines.append(L.t("event.fx.quest_well_gold", { "n": Quests.reward_of(Quests.WELL) }))
		"brawl":
			var winner = context.get(effect["who"])
			var taught: String = context.get(effect["key"], "")
			var name_text: String = Lessons.card_name(taught) if taught != "" else L.t("event.word.taught")
			lines.append(L.t("event.fx.brawl_win", { "n": pct_from(brawl_chance(winner), effect, context), "card": name_text, "gold": effect["gold"] }) + odds_note(effect, context) if winner != null
				else L.t("event.fx.brawl_win_any", { "card": name_text, "gold": effect["gold"], "n": BRAWL_CHANCES[1] }))
		"party_room":
			lines.append(L.t("event.fx.party_room", { "from": Run.max_party(), "to": mini(Run.max_party() + 1, Run.full_party()) }))
		"consumable":

			lines.append(L.t("event.fx.consumable", { "name": Consumables.item_name(effect["id"]), "place": Consumables.place_name(Consumables.use_place(effect["id"])) }))
		"afflict":
			if effect.get("fever", false):
				lines.append(L.tn("event.fx.fever", effect.get("battles", 1), { "trait": Traits.trait_name(FEVER_TRAIT) }))
		"bet":
			lines.append(L.t("event.fx.bet_win", { "n": pct_text(effect, context), "gold": Run.gold / 2 * 2 }) + odds_note(effect, context))
		"chain_start", "chain_next":
			lines.append(L.t("event.fx.chain", { "map": WorldMap.act_name(effect["layer"] - 1) }))
		"epithet":
			lines.append(L.t("event.fx.epithet", { "who": _who_name(effect, context), "name": Epithets.epithet_name(effect["id"]) }))
		"merit_per_fallen":
			lines.append(L.t("event.fx.merit_per_fallen", { "n": mini(Run.fallen_log.size(), effect["max"]), "max": effect["max"] }))
		"contest":
			var contestant = context.get(effect["who"])
			lines.append(L.t("event.fx.contest_win", { "n": pct_from(contest_chance(contestant), effect, context), "gold": effect["gold"] }) + odds_note(effect, context) if contestant != null
				else L.t("event.fx.contest_win_any", { "gold": effect["gold"] }))
		"remove_bad_trait":

			if effect.get("who", "") == "all":
				lines.append(L.t("n444.fx.remove_bad_all"))
				return lines
			var sinner = context.get(effect["who"])
			lines.append(L.t("event.fx.remove_bad_trait", { "name": _merc_name(sinner), "trait": Traits.trait_name(first_bad_trait(sinner)) }) if sinner != null
				else L.t("event.fx.remove_bad_trait_any"))
		"unfit":
			var owner = context.get(effect["who"])
			if owner != null and not owner.fitted_cards().is_empty():
				var pair: Array = owner.fitted_cards()[0]
				lines.append(L.t("event.fx.unfit", { "name": _merc_name(owner), "card": pair[0], "fitting": Fittings.fitting_name(pair[1]) }))
			else:
				lines.append(L.t("event.fx.unfit_any"))
		"seize":
			var seized:= 0
			for entry in seize_plan(context["party"]):
				seized += entry["price"]
			if seized > 0:
				lines.append(L.t("event.fx.seize_debt", { "from": Run.debt(), "to": maxi(Run.debt() - seized, 0), "limit": Run.debt_limit() }))
		"hand_over":
			var worker = context.get(effect["who"])
			lines.append(L.t("event.fx.hand_over_debt", { "n": worker.tier * Run.HANDOVER_GOLD, "from": Run.debt(), "to": maxi(Run.debt() - worker.tier * Run.HANDOVER_GOLD, 0) }) if worker != null
				else L.t("event.fx.hand_over_any", { "n": Run.HANDOVER_GOLD }))
		"final_vulnerable":
			lines.append(L.t("event.fx.final_vulnerable", { "n": amount }))
		"night_watch":

			lines.append(L.t("event.fx.night_watch", { "n": NIGHT_WATCH_BLOCK_PERCENT }))
		"give_trait":
			var trait_id: String = context.get(effect["key"], "")
			if trait_id != "":
				lines.append(L.t("event.fx.give_trait", { "who": _who_name(effect, context), "trait": Traits.trait_name(trait_id), "text": Traits.trait_text(trait_id) }))
		"supply", "swap_supply":
			var supply_id: String = context.get(effect["key"], "")
			if supply_id != "":
				lines.append(supply_gain_line(supply_id))
		"pass":
			lines.append(L.t(effect.get("text", "")))
		"max_hp_percent":
			if amount > 0:
				lines.append(L.t("event.fx.max_hp_percent_up", { "who": _who_name(effect, context), "n": amount }))
		"battle":

			var fight: Dictionary = context[effect["key"]]
			if fight.get("collector", false):
				lines.append(L.t("event.fx.collector_win_all", { "gold": 300 }))

			if fight.get("loot", "") != "":
				lines.append(L.t("event.fx.win_loot", { "item": Equipment.item_name(fight["loot"]) }))
			if fight.get("supply", "") != "":
				lines.append(L.t("event.fx.win_supply", { "name": Supplies.supply_name(fight["supply"]) }))
			if fight.get("bonus_merit", 0) > 0:
				lines.append(L.t("event.fx.win_merit", { "n": fight["bonus_merit"] }))

			if int(fight.get("notable_merit", 0)) > 0:
				lines.append(L.t("n444.fx.win_notable_merit", { "name": NotableScenes.short_name(String(fight.get("merit_notable", "")), context.get("party", [])), "n": int(fight["notable_merit"]) }))
	return lines



static func supply_gain_line(supply_id: String) -> String:
	return L.t("event.fx.supply", { "name": Supplies.supply_name(supply_id), "grade": Supplies.grade_label(supply_id), "text": Supplies.text_of(supply_id) })



static func _more_blocked(effect: Dictionary, context: Dictionary) -> String:
	var blocked_444:= NotableScenes.blocked(effect, context)
	if blocked_444 != "":
		return blocked_444
	var blocked_313:= Ev313.blocked(effect, context)
	if blocked_313 != "":
		return blocked_313
	match effect["type"]:
		"pledge":
			if context.get(effect["key"], "") == "":
				return L.t("event.block.no_pledge")
		"party_room":
			if not Supplies.license_open():
				return L.t("event.block.party_cap")
		"leave":

			if effect.get("who", "") == "a" and context.get("a") == null:
				return L.t("event.block.no_lend")
			if context["party"].size() <= 1:
				return L.t("event.block.alone")
		"bet", "wager":
			if Run.gold < 20:
				return L.t("event.block.bet_gold")
		"gold_percent":

			if effect.get("amount", 0) < 0 and Run.gold <= 0:
				return L.t("event.block.no_purse")
		"seize":
			if not seize_enough(context["party"]):
				return L.t("event.block.seize_short")
		"hand_over":
			if context["party"].size() <= 1:
				return L.t("event.block.alone")
			if context["party"].all(func(merc): return merc.keystone):
				return L.t("event.block.no_hand_over")
			if context.get("collector_fight", {}).size() > 0 and not context["party"].any(func(merc): return not merc.keystone and Run.debt() - merc.tier * Run.HANDOVER_GOLD < Run.debt_limit()):
				return L.t("event.block.hand_over_short")
		"supply", "swap_supply":
			if context.get(effect["key"], "") == "" or (effect["type"] == "swap_supply" and context.get("give_supply", "") == ""):
				return L.t("event.block.no_supply")
			if effect["key"] in context.get("sold", []):
				return L.t("event.block.sold")
		"lose_items":
			if giveable_items(context["party"]).size() < effect["amount"]:
				return L.t("event.block.lose_items", { "n": effect["amount"] })
		"gamble":
			for inner in effect["lose"]:
				if inner["type"] == "lose_supply" and context.get(inner["key"], "") == "":
					return L.t("event.block.no_stake")
			for inner in effect["win"]:
				if inner["type"] == "supply" and context.get(inner["key"], "") == "":
					return L.t("event.block.no_supply")
	return ""



static func _apply_more(effect: Dictionary, context: Dictionary, notes: PackedStringArray) -> bool:
	if _apply_261(effect, context, notes):
		return true
	if NotableScenes.apply(effect, context, notes):
		return true
	if Ev313.apply(effect, context, notes):
		return true
	var amount: int = effect.get("amount", 0)
	match effect["type"]:
		"quest_well":

			notes.append_array(Quests.poison_well())
		"pledge":

			var pledged: String = context.get(effect["key"], "")
			var pledged_id:= pledged.get_slice(":", 1)
			if pledged.begins_with("gear:"):
				if pledged_id in Run.stash:
					Run.stash.erase(pledged_id)
				else:
					for merc in context["party"]:
						if _take_from_merc(merc, pledged_id):
							break
			elif pledged.begins_with("supply:"):
				Run.supplies.erase(pledged_id)
			if pledged != "":
				notes.append(L.t("event.note.pledged", { "item": pledge_name(pledged) }))
		"consumable":

			Consumables.gain(effect["id"])
			notes.append(L.t("event.note.consumable", { "name": Consumables.item_name(effect["id"]) }))
		"party_room":

			if Supplies.license_open():
				Supplies.gain(Supplies.LICENSE)
				notes.append(L.t("event.note.party_room", { "n": Run.max_party() }))
		"afflict":
			for merc in _targets(effect, context):
				merc.afflictions.append({ "statuses": effect["statuses"].duplicate(), "battles": effect.get("battles", 1), "fever": effect.get("fever", false) })
		"bet":
			var stake: int = Run.gold / 2
			if randi() % 100 < chance_of(effect, context):
				Run.gold += stake * 2
				notes.append(L.t("event.note.bet_won", { "n": stake * 2 }))
			else:
				Run.gold -= stake
				notes.append(L.t("event.note.bet_lost", { "n": stake }))
		"chain_start", "chain_next":
			var chain_id: String = EVENTS[context["id"]]["chain"]
			Run.chain = { "id": chain_id, "layer": effect["layer"], "next": effect["next"], "note": effect.get("note", "") }
			if chain_id not in Run.chains_done:
				Run.chains_done.append(chain_id)
		"orphan":
			Run.orphan = true
		"epithet":
			for merc in _targets(effect, context):
				merc.set_epithet(effect["id"])

				if effect["id"] == "foundling":
					Records.note_foundling(merc.display_name, merc.line())
		"merit_per_fallen":
			for merc in context["party"]:
				if not merc.undead:
					merc.merit += mini(Run.fallen_log.size(), effect["max"])
		"town_markup":
			Run.markup_pending = amount
		"brawl":
			for merc in _targets(effect, context):
				var taught: String = context.get(effect["key"], "")
				if randi() % 100 < odds_shift(effect, context, brawl_chance(merc))[0]:
					Run.earn("event", effect["gold"])
					if taught != "" and Lessons.learn_block(merc, taught) == "":
						Lessons.teach(merc, taught)
					notes.append(L.t("event.note.brawl_won", { "name": _merc_name(merc), "card": Lessons.card_name(taught), "gold": effect["gold"] }))
				else:
					merc.hp = clampi(merc.hp - merc.max_hp * effect["hp_percent"] / 100, mini(merc.hp, 1), merc.max_hp)
					notes.append(L.t("event.note.lost_fight", { "name": _merc_name(merc), "n": effect["hp_percent"] }))
		"contest":
			for merc in _targets(effect, context):
				if randi() % 100 < odds_shift(effect, context, contest_chance(merc))[0]:
					Run.gold += effect["gold"]
					notes.append(L.t("event.note.contest_won", { "name": _merc_name(merc), "gold": effect["gold"] }))
				else:
					merc.hp = clampi(merc.hp - merc.max_hp * effect["hp_percent"] / 100, mini(merc.hp, 1), merc.max_hp)
					notes.append(L.t("event.note.lost_fight", { "name": _merc_name(merc), "n": effect["hp_percent"] }))
		"remove_bad_trait":
			for merc in _targets(effect, context):
				var bad:= first_bad_trait(merc)
				if bad != "":
					merc.remove_trait(bad)
					notes.append(L.t("event.note.bad_trait_gone", { "name": _merc_name(merc), "trait": Traits.trait_name(bad) }))
		"gold_percent":
			if Run.gold > 0:
				Run.gold += Run.gold * amount / 100
		"seize":

			var taken: PackedStringArray = []
			for entry in seize_plan(context["party"]):
				match entry["from"]:
					"stash":
						Run.stash.erase(entry["id"])
					"fitting":
						Run.fittings.erase(entry["id"])
					_:
						_take_from_merc(entry["merc"], entry["id"])
				Run.gold += entry["price"]
				taken.append(entry["name"])
			notes.append(L.t("event.note.seized", { "list": L.t("event.sep.list").join(taken), "n": Run.debt() }))
		"hand_over":
			for merc in _targets(effect, context):
				for kept_gear in merc.unequip_all():
					Repair.stash_put(kept_gear, merc.last_wear if Equipment.ITEMS[kept_gear]["slot"] == Equipment.ARMOR else 0)
				Tally.note_left(merc)
				context["party"].erase(merc)
				Run.eligible.erase(merc)
				Run.gold += merc.tier * Run.HANDOVER_GOLD
				notes.append(L.t("event.note.handed_over", { "name": _merc_name(merc), "gold": merc.tier * Run.HANDOVER_GOLD, "n": Run.debt() }))
		"unfit":
			for merc in _targets(effect, context):
				for key in merc.fittings.keys():
					Run.fittings.append(merc.fittings[key])
					notes.append(L.t("event.note.unfit", { "name": _merc_name(merc), "fitting": Fittings.fitting_name(merc.fittings[key]) }))
					merc.fittings.erase(key)
					break
		"final_vulnerable":
			Run.final_vulnerable = maxi(Run.final_vulnerable, amount)
		"give_trait":
			for merc in _targets(effect, context):
				if context.get(effect["key"], "") != "":
					merc.set_trait(context[effect["key"]])
		"supply":
			if context.get(effect["key"], "") != "":
				Supplies.gain(context[effect["key"]])
				context["sold"] = context.get("sold", []) + [effect["key"]]
		"swap_supply":
			Run.supplies.erase(context["give_supply"])
			Supplies.gain(context[effect["key"]])
		"lose_supply":
			Run.supplies.erase(context.get(effect["key"], ""))
		"lose_items":
			for id in giveable_items(context["party"]).slice(0, amount):
				if id in Run.stash:
					Run.stash.erase(id)
				else:
					for merc in context["party"]:
						if _take_from_merc(merc, id):
							break
		"pass":
			pass
		"night_watch":

			Run.night_watch = true
			notes.append(L.t("event.note.night_watch"))
			notes.append(L.t("event.fx.night_watch", { "n": NIGHT_WATCH_BLOCK_PERCENT }))
		_:
			return false
	return true



const NIGHT_WATCH_BLOCK_PERCENT:= 15



static func _take_from_merc(merc: Merc, id: String) -> bool:
	if id == "" or not Equipment.ITEMS.has(id):
		return false
	var slot: String = Equipment.ITEMS[id]["slot"]
	if merc.slot_item(slot) != id or merc.gear_locked(slot) or Equipment.bound(id):
		return false
	merc.unequip(slot)
	return true



static func _more_is_cost(effect: Dictionary) -> bool:
	if _is_cost_261(effect):
		return true
	if Ev313.is_cost(effect):
		return true
	if effect["type"] in ["quest_well", "afflict", "bet", "orphan", "town_markup", "contest", "brawl", "lose_supply", "lose_items", "swap_supply", "seize", "hand_over", "pledge"]:
		return true
	return effect["type"] == "gold_percent" and effect.get("amount", 0) < 0


static func _more_is_reward(effect: Dictionary) -> bool:
	if _is_reward_261(effect):
		return true
	if NotableScenes.is_reward(effect):
		return true
	if Ev313.is_reward(effect):
		return true
	if effect["type"] in ["quest_well", "bet", "chain_start", "chain_next", "epithet", "merit_per_fallen", "contest", "brawl", "remove_bad_trait", "unfit",
			"final_vulnerable", "give_trait", "supply", "swap_supply", "pass", "seize", "hand_over", "party_room", "night_watch"]:
		return true
	if effect["type"] == "afflict":
		return effect.get("fever", false)
	return effect["type"] == "max_hp_percent" and effect.get("amount", 0) > 0











static func _has_need(merc: Merc, rule: Dictionary) -> bool:
	if merc == null or merc.undead:
		return false
	for id in rule.get("traits", []):
		if id in merc.traits:
			return true
	if merc.background != "" and merc.background in rule.get("backgrounds", []):
		return true
	return rule.has("min_tier") and merc.tier >= int(rule["min_tier"])



static func _rule_merc(rule: Dictionary, context: Dictionary) -> Merc:
	var who: String = str(rule.get("who", ""))
	var pool: Array = [context.get(who)] if who != "" else context.get("party", [])
	for merc in pool:
		if merc is Merc and _has_need(merc, rule):
			return merc
	return null



static func _need_word(merc: Merc, rule: Dictionary) -> String:
	for id in rule.get("traits", []):
		if id in merc.traits:
			return Traits.trait_name(id)
	if merc.background in rule.get("backgrounds", []):
		return Backgrounds.background_name(merc.background)
	return "★%d" % merc.tier



static func thanks_one(merc: Merc, rule: Dictionary) -> String:
	return L.t("event.fx.thanks_one", { "name": MercTypes.shown_name(merc.display_name), "why": _need_word(merc, rule) })



static func thanks(notes: Array) -> String:
	return L.t("event.fx.thanks", { "list": L.t("event.sep.list").join(notes) }) if not notes.is_empty() else ""



static func helper_for(choice: Dictionary, context: Dictionary) -> Merc:
	var needs: Dictionary = choice.get("needs", {})
	return null if needs.is_empty() else _rule_merc(needs, context)



static func _bind(choice: Dictionary, context: Dictionary) -> void:
	if choice.has("needs"):
		context["h"] = helper_for(choice, context)



static func helper_note(choice: Dictionary, context: Dictionary) -> String:
	var helper:= helper_for(choice, context)
	return thanks([thanks_one(helper, choice["needs"])]) if helper != null else ""



static func is_hidden(choice: Dictionary, context: Dictionary) -> bool:
	if choice.has("hide_unless") and str(context.get(choice["hide_unless"], "")) == "":
		return true

	if choice.has("needs_supply") and choice["needs_supply"] not in Run.supplies:
		return true
	if choice.has("lacks_supply") and choice["lacks_supply"] in Run.supplies:
		return true
	if choice.has("needs") and helper_for(choice, context) == null:
		return true
	if choice.get("hide_broke", false) and Run.gold <= 0:
		return true
	return choice.has("hide_room") and room_left(context.get("party", [])) < int(choice["hide_room"])



static func room_left(party: Array) -> int:
	return Run.max_party() - party.size() - Quests.lent_count()



static func odds_shift(effect: Dictionary, context: Dictionary, base: int) -> Array:
	var final:= base
	var notes:= []
	for rule in effect.get("odds", []):
		var merc:= _rule_merc(rule, context)
		if merc == null:
			continue
		final = int(rule["set"]) if rule.has("set") else final + int(rule.get("plus", 0))
		notes.append(thanks_one(merc, rule))
	return [clampi(final, 0, 100), notes]



static func pct_from(base: int, effect: Dictionary, context: Dictionary, lose: bool = false) -> String:
	var final: int = odds_shift(effect, context, base)[0]
	var shown_base:= 100 - base if lose else base
	var shown_final:= 100 - final if lose else final
	return str(shown_final) if shown_base == shown_final else "%d%% → %d" % [shown_base, shown_final]


static func pct_text(effect: Dictionary, context: Dictionary, lose: bool = false) -> String:
	return pct_from(base_chance(effect), effect, context, lose)



static func odds_note(effect: Dictionary, context: Dictionary) -> String:
	return thanks(odds_shift(effect, context, 50)[1])



static func scale_of(effect: Dictionary, context: Dictionary) -> Array:
	var percent:= 100
	var notes:= []
	for rule in effect.get("scale", []):
		var merc:= _rule_merc(rule, context)
		if merc != null:
			percent = percent * int(rule["percent"]) / 100
			notes.append(thanks_one(merc, rule))
	return [percent, notes]





static func pick_pool(choice: Dictionary, context: Dictionary, with_cards: bool = true) -> Array:
	var rules: Dictionary = choice.get("pick", {})
	return context.get("party", []).filter(func(merc): return merc.tier <= rules.get("max_tier", 5) and not (rules.get("living", false) and merc.undead) \
		and not (rules.get("bad_trait", false) and first_bad_trait(merc) == "") \
		and not (rules.get("fitted", false) and merc.fitted_cards().is_empty()) \
		and not (rules.get("not_keystone", false) and merc.keystone) \
		and not (rules.get("pays_debt", false) and Run.debt() - merc.tier * Run.HANDOVER_GOLD >= Run.debt_limit()) \
		and not rules.get("refuse", []).any(func(id): return id in merc.traits) \
		and not (rules.get("risable", false) and merc.merit_needed() <= 0 and not merc.drilling()) \
		and not (rules.get("two", false) and merc.oath_mate != "") \
		and taught_pick_ok(rules, merc, context) and Ev313.pick_ok(rules, merc, context) \
		and (not with_cards or Ev313.card_pick_ok(choice, merc, context)))



static func no_card_mercs(choice: Dictionary, context: Dictionary) -> Array:
	var ok:= pick_pool(choice, context)
	return pick_pool(choice, context, false).filter(func(merc): return merc not in ok)



static func refusers(choice: Dictionary, context: Dictionary) -> Array:
	var found:= []
	for merc in context.get("party", []):
		for id in choice.get("pick", {}).get("refuse", []):
			if id in merc.traits and not merc.undead:
				found.append(L.t("event.ui.refuser", { "name": MercTypes.shown_name(merc.display_name), "trait": Traits.trait_name(id) }))
	return found





static func forge_paid(effect: Dictionary) -> int:
	return maxi(Run.gold, 0) * int(effect.get("share", 100)) / 100



static func forge_count(effect: Dictionary) -> int:
	var paid:= forge_paid(effect)
	return paid * 125 / 100 if effect.get("haggle", false) else paid



const FORGE_STEPS:= [[100, Grades.GOOD], [250, Grades.FINE], [500, Grades.RARE]]
const FORGE_MASTER_CHANCE:= 10


static func forge_grade(count: int) -> String:
	for step in FORGE_STEPS:
		if count < step[0]:
			return step[1]
	return Grades.RARE



const MINE_LOSS:= { 1: 70, 2: 55, 3: 40, 4: 25, 5: 10 }
const MINE_STURDY:= ["tough", "big_boned"]
const MINE_STURDY_CUT:= 20


static func mine_base(merc: Merc) -> int:
	return MINE_LOSS.get(clampi(merc.tier, 1, 5), 70)


static func mine_loss(merc: Merc) -> int:
	var loss:= mine_base(merc)
	if MINE_STURDY.any(func(id): return id in merc.traits):
		loss = maxi(loss - MINE_STURDY_CUT, 0)
	return loss



static func lose_in_mine(merc: Merc, context: Dictionary) -> PackedStringArray:
	var notes: PackedStringArray = []
	var where_text: String = WorldMap.place_text() if not Run.map.is_empty() else ""
	Tally.entry(merc)
	Run.note_heir(merc)
	if Notables.has(merc.notable) and merc.notable not in Run.notables_fallen:
		Run.notables_fallen.append(merc.notable)
		Records.note_notable(merc.notable, "fallen")
	Run.fallen_log.append({
		"name": merc.called(), "job": merc.job_name, "tier": merc.tier, "path": Paths.path_name(merc.path), "epithet": merc.epithet,
		"merc": merc.display_name, "survived": merc.battles_survived, "battle": BattleScene.stage + 1, "about": merc.about(),
		"journey": merc.journey_entry(), "place": where_text,
		"land": WorldMap.story_land(true) if not Run.map.is_empty() else "", "day": WorldMap.story_day(),
		"type_id": merc.type_id, "line": merc.line(), "look": merc.look, "technique": merc.technique if merc.tier >= Techniques.FIRST_TIER else "", "killer": MINE_KILLER, "keepsake": "",
		"kin": merc.kin, "image": merc._image_file(), "kin_job": RunEnd.kin_job_of(merc),

		"guard_id": String(merc.old_guard.get("gid", "")) })
	context["party"].erase(merc)
	Run.eligible.erase(merc)
	notes.append(L.t("event.note.mine_lost", { "name": _merc_name(merc) }))
	var kept:= oath_fall(merc, context["party"])
	if kept != "":
		notes.append(kept)
	return notes



const MINE_KILLER:= "mine"

const OATH_STRENGTH:= 3



static func oath_fall(gone: Merc, pool: Array) -> String:
	if gone == null or gone.oath_mate == "":
		return ""
	for merc in pool:
		if merc == gone or not (merc is Merc) or merc.is_dead() or merc.display_name != gone.oath_mate or merc.oath_mate != gone.display_name:
			continue
		gone.oath_mate = ""
		merc.oath_mate = ""
		if merc.merit_needed() > 0:
			merc.free_promotions += 1
		else:
			merc.oath_strength += OATH_STRENGTH
		merc.set_epithet("oath_heir")
		return L.t("event.note.oath_kept", { "name": MercTypes.shown_name(merc.display_name), "fallen": MercTypes.shown_name(gone.display_name) })
	return ""



static func oath_combo(user: Merc, mercs: Array) -> bool:
	if user == null or user.oath_mate == "":
		return false
	for merc in mercs:
		if merc != user and merc is Merc and not merc.is_dead() and merc.display_name == user.oath_mate \
		and ("teamwork" in user.traits or "teamwork" in merc.traits):
			return true
	return false



const BOND_THRIFTY:= { "traits": ["thrifty"] }


static func bond_takers(context: Dictionary) -> Array:
	var takers:= []
	for key in ["a", "b"]:
		var merc = context.get(key)
		if merc is Merc and merc not in takers:
			takers.append(merc)
	if _rule_merc(BOND_THRIFTY, context) != null:
		takers = takers.slice(0, 1)
	return takers



const DRAUGHT_SPARED:= "iron_stomach"
const DRAUGHT_FRAIL:= "sickly"
const DRAUGHT_FRAIL_PERCENT:= 50

const WHISPER_FRAIL:= ["coward", "squeamish"]


static func draught_percent(merc: Merc, base: int) -> int:
	if DRAUGHT_SPARED in merc.traits:
		return 0
	return DRAUGHT_FRAIL_PERCENT if DRAUGHT_FRAIL in merc.traits else base



static func _costs_261(effect: Dictionary, context: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	match effect["type"]:
		"forge":
			lines.append(L.t("event.fx.forge_all" if int(effect.get("share", 100)) >= 100 else "event.fx.forge_half", { "n": forge_paid(effect) }))
		"nightmare_all":
			lines.append(L.t("event.fx.quest_well"))
			for merc in context.get("party", []):
				for id in WHISPER_FRAIL:
					if id in merc.traits:
						lines.append(L.t("event.fx.nightmare_more", { "name": MercTypes.shown_name(merc.display_name), "trait": Traits.trait_name(id) }))
						break
		"wager":
			var stake: int = maxi(Run.gold, 0) * int(effect.get("share", 50)) / 100
			lines.append(L.t("event.fx.wager_lose_all" if effect.get("lose_all", false) else "event.fx.wager_lose", { "n": pct_text(effect, context, true), "gold": maxi(Run.gold, 0) if effect.get("lose_all", false) else stake }))
		"bonds":
			var takers:= bond_takers(context)
			var thrifty:= _rule_merc(BOND_THRIFTY, context)
			lines.append(L.t("event.fx.bonds", { "who": L.t("event.sep.list").join(takers.map(func(merc): return _merc_name(merc))), "n": Run.BOND_PRICE })
				+(thanks([thanks_one(thrifty, BOND_THRIFTY)]) if thrifty != null else ""))
		"mine":
			if effect.get("sure", false):
				pass
			elif context.get(effect["who"]) is Merc:
				var digger: Merc = context[effect["who"]]
				var note:= thanks([thanks_one(digger, { "traits": MINE_STURDY })]) if mine_loss(digger) != mine_base(digger) else ""
				var shown:= str(mine_loss(digger)) if note == "" else "%d%% → %d" % [mine_base(digger), mine_loss(digger)]
				lines.append(L.t("event.fx.mine_lose", { "n": shown, "name": _merc_name(digger) }) + note)
			else:
				lines.append(L.t("event.fx.mine_lose_any"))
		"burden":
			var bearer = context.get(effect["who"])
			if not (bearer is Merc and "strong" in bearer.traits):
				lines.append(L.t("event.fx.burden", { "who": _who_name(effect, context) }))
		"fever_draught":
			var base: int = effect.get("amount", 30)
			lines.append(L.t("event.fx.draught", { "n": base }))
			for merc in context.get("party", []):
				if merc.undead:
					continue
				var pct:= draught_percent(merc, base)
				if pct != base:
					var trait_id: String = DRAUGHT_SPARED if pct == 0 else DRAUGHT_FRAIL
					lines.append(L.t("event.fx.draught_spared" if pct == 0 else "event.fx.draught_frail", { "name": MercTypes.shown_name(merc.display_name), "trait": Traits.trait_name(trait_id), "n": pct }))
		"crone_wager":
			lines.append(L.t("event.fx.crone_harder"))
		"dread":
			for merc in context.get("party", []):
				for id in effect.get("traits", []):
					if id in merc.traits and not merc.undead:
						lines.append(L.t("event.fx.dread", { "name": MercTypes.shown_name(merc.display_name), "trait": Traits.trait_name(id) }))
						break
	return lines



static func _rewards_261(effect: Dictionary, context: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	match effect["type"]:
		"forge":
			var count:= forge_count(effect)
			var grade:= forge_grade(count)
			lines.append(L.t("event.fx.forge_get", { "grade": Grades.grade_name(grade), "slot": Equipment.slot_name(effect.get("slot", Equipment.WEAPON)),
				"more": L.t("event.fx.forge_master", { "grade": Grades.grade_name(Grades.MASTER), "n": FORGE_MASTER_CHANCE }) if count >= FORGE_STEPS[-1][0] else "" }))
			if effect.get("haggle", false):
				lines.append(L.t("event.fx.forge_haggle", { "n": count }))
		"rise":
			lines.append(L.t("event.fx.rise", { "who": _who_name(effect, context) }))
		"wager":
			var stake: int = maxi(Run.gold, 0) * int(effect.get("share", 50)) / 100
			lines.append(L.t("event.fx.wager_win", { "n": pct_text(effect, context), "gold": stake }) + odds_note(effect, context))
		"mine":
			var found: String = str(context.get(effect.get("key", ""), ""))
			if found != "" and Equipment.ITEMS.has(found):
				lines.append(L.t("event.fx.mine_sure" if effect.get("sure", false) else "event.fx.mine_win", { "item": Equipment.item_name(found), "grade": Grades.grade_name(Grades.of_item(found)) }))
		"burden":
			var bearer = context.get(effect["who"])
			if bearer is Merc and "strong" in bearer.traits:
				lines.append(L.t("event.fx.burden_none", { "who": _merc_name(bearer) }) + thanks([thanks_one(bearer, { "traits": ["strong"] })]))
		"oath":
			var first = context.get("p")
			var second = context.get("q")
			var heir: String = Epithets.epithet_name("oath_heir")
			if first is Merc and second is Merc:
				lines.append(L.t("event.fx.oath", { "a": _merc_name(first), "b": _merc_name(second), "n": OATH_STRENGTH, "epithet": heir }))
				for merc in [first, second]:
					if "teamwork" in merc.traits:
						lines.append(L.t("event.fx.oath_combo") + thanks([thanks_one(merc, { "traits": ["teamwork"] })]))
						break
			else:
				lines.append(L.t("event.fx.oath_any", { "n": OATH_STRENGTH, "epithet": heir }))
		"fever_draught":
			lines.append(L.t("event.fx.no_poison"))
		"crone_wager":
			lines.append(L.t("event.fx.crone_double"))
		"crone_sight":
			lines.append(L.t("event.fx.crone_sight", { "n": effect.get("amount", 3) }))
		"shortcut":

			lines.append(L.t("event.fx.shortcut") if Run.shortcuts < WorldMap.SHORTCUT_MAX else L.t("event.fx.shortcut_full", { "max": WorldMap.SHORTCUT_MAX }))
	return lines



static func _apply_261(effect: Dictionary, context: Dictionary, notes: PackedStringArray) -> bool:
	match effect["type"]:
		"shortcut":
			notes.append(WorldMap.gain_shortcut(int(effect.get("amount", 1))))
		"forge":
			var count:= forge_count(effect)
			var grade:= forge_grade(count)
			if count >= FORGE_STEPS[-1][0] and randi() % 100 < FORGE_MASTER_CHANCE:
				grade = Grades.MASTER
			Run.charge("event", forge_paid(effect))
			var made: String = Equipment.roll_graded(grade, effect.get("slot", Equipment.WEAPON))
			if made != "":
				Run.stash.append(made)
				notes.append(L.t("event.note.forged", { "item": Equipment.item_name(made), "grade": Grades.grade_name(Grades.of_item(made)) }))
		"rise":
			for merc in _targets(effect, context):
				if merc.merit_needed() > 0:
					merc.free_promotions += 1
					notes.append(L.t("event.note.rise", { "name": _merc_name(merc) }))
				elif merc.drilling():
					var gain: int = merc.drill_merit()
					merc.merit += gain
					notes.append(L.t("event.note.rise_drill", { "name": _merc_name(merc), "n": gain }))
		"nightmare_all":
			for merc in context["party"]:
				merc.nightmares += 2 if WHISPER_FRAIL.any(func(id): return id in merc.traits) else 1
				merc.refresh_cards()
			notes.append(L.t("event.note.nightmares"))
		"wager":
			var stake: int = maxi(Run.gold, 0) * int(effect.get("share", 50)) / 100
			if randi() % 100 < chance_of(effect, context):
				Run.gold += stake
				notes.append(L.t("event.note.bet_won", { "n": stake }))
			else:
				var lost: int = maxi(Run.gold, 0) if effect.get("lose_all", false) else stake
				Run.gold -= lost
				notes.append(L.t("event.note.bet_lost", { "n": lost }))
		"bonds":
			var takers:= bond_takers(context)
			for merc in takers:
				merc.bonds += 1
				merc.refresh_cards()
			notes.append(L.t("event.note.bonds", { "who": L.t("event.sep.list").join(takers.map(func(merc): return MercTypes.shown_name(merc.display_name))) }))
		"mine":
			for merc in _targets(effect, context):
				var found: String = str(context.get(effect.get("key", ""), ""))
				if not effect.get("sure", false) and randi() % 100 < mine_loss(merc):
					notes.append_array(lose_in_mine(merc, context))
				elif found != "":
					Run.stash.append(found)
					notes.append(L.t("event.note.mine_back", { "name": _merc_name(merc), "item": Equipment.item_name(found) }))
		"burden":
			for merc in _targets(effect, context):
				if "strong" in merc.traits:
					notes.append(L.t("event.note.burden_none", { "name": _merc_name(merc) }))
				else:
					merc.burdens += 1
					merc.refresh_cards()
		"oath":
			var first = context.get("p")
			var second = context.get("q")
			if first is Merc and second is Merc and first != second:
				first.oath_mate = second.display_name
				second.oath_mate = first.display_name
				notes.append(L.t("event.note.oath", { "a": _merc_name(first), "b": _merc_name(second) }))
		"fever_draught":
			Run.no_poison = true
			for merc in context["party"]:
				var pct:= draught_percent(merc, effect.get("amount", 30))
				if pct > 0 and not merc.undead:
					merc.hp = clampi(merc.hp - merc.max_hp * pct / 100, mini(merc.hp, 1), merc.max_hp)
			notes.append(L.t("event.note.draught"))
		"crone_wager":
			Run.crone_wager = true
			notes.append(L.t("event.note.crone_wager"))
		"crone_sight":
			Run.crone_sight = { "act": Run.act, "row": int(Run.map_pos[0]) + int(effect.get("amount", 3)) }
			notes.append(L.t("event.note.crone_sight"))
		"dread":
			for merc in context["party"]:
				if not merc.undead and effect.get("traits", []).any(func(id): return id in merc.traits):
					merc.dreads += 1
					merc.refresh_cards()
		_:
			return false
	return true



const COSTS_261:= ["forge", "nightmare_all", "wager", "bonds", "burden", "fever_draught", "crone_wager", "dread"]
const REWARDS_261:= ["forge", "rise", "wager", "oath", "fever_draught", "crone_wager", "crone_sight", "shortcut"]


static func _is_cost_261(effect: Dictionary) -> bool:
	return effect["type"] in COSTS_261 or (effect["type"] == "mine" and not effect.get("sure", false))


static func _is_reward_261(effect: Dictionary) -> bool:
	return effect["type"] in REWARDS_261 or effect["type"] == "mine"



static func mine_lines(item: String) -> Array:
	var values:= { "item": Equipment.item_name(item), "grade": Grades.grade_name(Grades.of_item(item)) }
	return [L.t("event.fx.mine_win", values), L.t("event.fx.mine_sure", values)]









static var _thing_names:= {}
static var _thing_names_lang:= ""

static var _thing_loose: Array = []


static func _build_thing_names() -> void:
	if _thing_names_lang == L.lang and not _thing_names.is_empty():
		return
	_thing_names = {}
	_thing_loose = []
	_thing_names_lang = L.lang

	for key in L.keys():
		var k:= str(key)
		if k.begins_with("card.") and k.ends_with(".name") and k.count(".") == 2:
			var card_id:= k.substr(5, k.length() - 10)
			if card_id != "" and ResourceLoader.exists(Paths.card_path(card_id)):
				var shown:= L.t(k)
				if shown != "" and not _thing_names.has(shown):
					_thing_names[shown] = ["card", card_id]
	var loose:= {}
	for pair in [["goods", Goods.GOODS.keys()], ["pouch", Pouch.ITEMS.keys()], ["consumable", Consumables.ITEMS.keys()],
			["fitting", Fittings.FITTINGS.keys()], ["supply", Supplies.SUPPLIES.keys()], ["item", Equipment.ITEMS.keys()]]:
		for id in pair[1]:
			var shown:= thing_name(pair[0], str(id))
			if shown.length() >= 2:
				_thing_names[shown] = [pair[0], str(id)]
				loose[shown] = true
	_thing_loose = loose.keys()
	_thing_loose.sort_custom(func(a, b): return a.length() > b.length())



static func thing_name(kind: String, id: String) -> String:
	match kind:
		"item":
			return Equipment.item_name(id)
		"fitting":
			return Fittings.fitting_name(id)
		"supply":
			return Supplies.supply_name(id)
		"consumable":
			return Consumables.item_name(id)
		"pouch":
			return Pouch.item_name(id)
		"goods":
			return Goods.good_name(id)
		"card":
			var card:= thing_card(id)
			return card.shown_name() if card != null else id
	return id


static func thing_card(id: String) -> CardData:
	var path:= Paths.card_path(id)
	return load(path) as CardData if ResourceLoader.exists(path) else null



static func things_in(line: String) -> Array:
	_build_thing_names()
	var found: Array = []
	var spots: Array = []
	var scratch:= line

	var at:= 0
	while true:
		var open:= line.find("「", at)
		if open < 0:
			break
		var close:= line.find("」", open + 1)
		if close < 0:
			break
		var shown:= line.substr(open + 1, close - open - 1)
		if _thing_names.has(shown):
			spots.append([open, _thing_names[shown]])
			scratch = scratch.substr(0, open) + "＿".repeat(close - open + 1) + scratch.substr(close + 1)
		at = close + 1

	for shown in _thing_loose:
		var spot:= scratch.find(shown)
		while spot >= 0:
			spots.append([spot, _thing_names[shown]])
			scratch = scratch.substr(0, spot) + "＿".repeat(shown.length()) + scratch.substr(spot + shown.length())
			spot = scratch.find(shown, spot + shown.length())
	spots.sort_custom(func(a, b): return a[0] < b[0])
	for spot in spots:
		if not found.any(func(e): return e[0] == spot[1][0] and e[1] == spot[1][1]):
			found.append(spot[1])
	return found




static func trim_thing_notes(line: String, things: Array) -> String:
	var out:= line
	for thing in things:
		var shown:= thing_name(thing[0], thing[1])
		if thing[0] == "supply":
			var effect_text:= ": " + Supplies.text_of(thing[1])
			if out.contains(effect_text):
				out = out.replace(effect_text, "")
		var spot:= out.find(shown)
		while spot >= 0:
			var end:= spot + shown.length()
			if end < out.length() and out[end] == "」":
				end += 1
			var open:= -1
			for k in range(end, mini(end + 9, out.length())):
				if out[k] == "（":
					open = k
					break
				if out[k] in ["、", "。", "「", "）", ":", "："]:
					break
			if open >= 0:
				var depth:= 0
				var close:= -1
				for k in range(open, out.length()):
					if out[k] == "（":
						depth += 1
					elif out[k] == "）":
						depth -= 1
						if depth == 0:
							close = k
							break
				if close > open:
					var inside:= out.substr(open + 1, close - open - 1)
					if not inside.contains("日当"):
						out = out.substr(0, open) + out.substr(close + 1)
			spot = out.find(shown, spot + shown.length())
	return out
