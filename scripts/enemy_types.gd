class_name EnemyTypes
extends RefCounted

















































const HUMAN:= "human"


const FACTION_NAMES:= {
	"human": "enemy.faction.human",
	"bandit": "enemy.faction.bandit",
	"north": "enemy.faction.north",
	"cult": "enemy.faction.cult",
	"beast": "enemy.faction.beast",
	"greenskin": "enemy.faction.greenskin",
	"undead": "enemy.faction.undead",
	"black_banner": "enemy.faction.black_banner",
	"dragon": "enemy.faction.dragon",
	"kingdom": "enemy.faction.kingdom",
	"serpent": "enemy.faction.serpent",
	"mirror": "enemy.faction.mirror",

	"quest": "enemy.faction.quest",

	"ruin": "enemy.faction.ruin",

	"empire": "enemy.faction.empire",
}

const EMPIRE:= "empire"

const HIDDEN_FACTIONS:= ["ruin"]


const TRUE_FACTIONS:= ["kingdom", "serpent"]

const UNLISTED_FACTIONS:= ["mirror"]

const TYPES:= {

	"peasant": {
		"name": "enemy.peasant.name", "faction": HUMAN, "tier": 1, "max_hp": 16,
		"image": "res://images/peasant.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 4 },
			{ "damage": 5 },
			{ "block": 4 },
		],
	},
	"watchman": {
		"name": "enemy.watchman.name", "faction": HUMAN, "tier": 1, "max_hp": 16, "reach": 2,
		"image": "res://images/watchman.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 4 },
			{ "block": 4 },
			{ "damage": 5 },
		],
	},
	"hunter": {
		"name": "enemy.hunter.name", "faction": HUMAN, "tier": 1, "max_hp": 12, "reach": Reach.RANGED,
		"image": "res://images/hunter.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 3 },
			{ "damage": 4, "target_back": true },
			{ "damage": 3 },
		],
	},

	"shieldbearer": {
		"name": "enemy.shieldbearer.name", "faction": HUMAN, "tier": 2, "max_hp": 27, "armor": 4,
		"image": "res://images/shieldbearer.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 5, "block": 5 },
			{ "block": 8 },
			{ "damage": 7 },
		],
	},
	"militia": {
		"name": "enemy.militia.name", "faction": HUMAN, "tier": 2, "max_hp": 26, "reach": 2,
		"image": "res://images/militia.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 6 },
			{ "block": 7 },
			{ "damage": 7 },
		],
	},
	"ranger": {
		"name": "enemy.ranger.name", "faction": HUMAN, "tier": 2, "max_hp": 20, "reach": Reach.RANGED,
		"image": "res://images/ranger.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 5 },
			{ "damage": 4, "player_statuses": { "weak": 1 } },
			{ "damage": 6, "target_back": true },
		],
	},

	"footman": {
		"name": "enemy.footman.name", "faction": HUMAN, "tier": 3, "max_hp": 32, "armor": 8,
		"image": "res://images/footman.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 7, "block": 6 },
			{ "damage": 10 },
			{ "block": 10 },
		],
	},
	"spearman": {
		"name": "enemy.spearman.name", "faction": HUMAN, "tier": 3, "max_hp": 32, "armor": 3, "reach": 2,
		"image": "res://images/spearman.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 8 },
			{ "damage": 6, "block": 5 },
			{ "damage": 9 },
		],
	},
	"archer": {
		"name": "enemy.archer.name", "faction": HUMAN, "tier": 3, "max_hp": 28, "reach": Reach.RANGED,
		"image": "res://images/archer.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 8 },
			{ "damage": 5, "player_statuses": { "vulnerable": 1 } },
			{ "damage": 9, "target_back": true },
		],
	},

	"man_at_arms": {
		"name": "enemy.man_at_arms.name", "faction": HUMAN, "tier": 4, "max_hp": 41, "armor": 12,

		"traits": { "purge_at": 5 },
		"image": "res://images/man_at_arms.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 10, "block": 6 },
			{ "block": 12 },
			{ "damage": 14 },
		],
	},
	"halberdier": {
		"name": "enemy.halberdier.name", "faction": HUMAN, "tier": 4, "max_hp": 43, "armor": 5, "reach": 2,
		"image": "res://images/halberdier.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 11, "armor_shave": true, "label": "enemy.halberdier.pattern.0.label" },
			{ "damage": 8, "player_statuses": { "vulnerable": 1 } },
			{ "damage": 6, "block": 8 },
		],
	},
	"crossbowman": {
		"name": "enemy.crossbowman.name", "faction": HUMAN, "tier": 4, "max_hp": 36, "reach": Reach.RANGED,
		"image": "res://images/crossbowman.png", "size": Vector2(150, 180),
		"pattern": [
			{ "block": 5 },
			{ "damage": 15, "shield_break": true, "label": "enemy.crossbowman.pattern.1.label" },
			{ "damage": 7, "target_back": true, "player_statuses": { "frail": 1 } },
		],
	},

	"knight": {
		"name": "enemy.knight.name", "faction": HUMAN, "tier": 5, "max_hp": 58, "armor": 16,
		"image": "res://images/knight.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 13, "block": 8 },
			{ "damage": 18 },
			{ "block": 14, "self_statuses": { "strength": 2 } },
		],
	},
	"guard": {
		"name": "enemy.guard.name", "faction": HUMAN, "tier": 5, "max_hp": 59, "armor": 7, "reach": 2,
		"image": "res://images/guard.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 12, "block": 6 },
			{ "allies_statuses": { "strength": 2 } },
			{ "damage": 16 },
		],
	},
	"marksman": {
		"name": "enemy.marksman.name", "faction": HUMAN, "tier": 5, "max_hp": 44, "reach": Reach.RANGED,
		"image": "res://images/marksman.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 14, "shield_break": true, "label": "enemy.marksman.pattern.0.label" },
			{ "damage": 10, "player_statuses": { "vulnerable": 1 } },
			{ "damage": 16, "target_back": true },
		],
	},

	"goblin": {
		"name": "enemy.goblin.name", "faction": "greenskin", "tier": 1, "slot": "front", "max_hp": 20,
		"image": "res://images/goblin.png", "size": Vector2(125, 150),
		"pattern": [
			{ "damage": 4, "player_statuses": { "poison": 3 } },
			{ "damage": 5 },
			{ "damage": 3, "player_statuses": { "weak": 1 } },
		],
	},
	"orc": {
		"name": "enemy.orc.name", "faction": "greenskin", "tier": 3, "slot": "front", "max_hp": 51, "armor": 6,
		"image": "res://images/orc.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 12, "armor_break": true },
			{ "damage": 8, "player_statuses": { "vulnerable": 1 } },
			{ "block": 8, "self_statuses": { "strength": 2 } },
		],
	},
	"skeleton": {
		"name": "enemy.skeleton.name", "faction": "undead", "tier": 2, "slot": "front", "max_hp": 26, "armor": 3,
		"image": "res://images/skeleton.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 6 },
			{ "block": 7 },
			{ "damage": 8 },
		],
	},
	"necromancer": {
		"name": "enemy.necromancer.name", "faction": "undead", "tier": 3, "slot": "back", "magic": true, "max_hp": 24, "reach": Reach.RANGED,
		"image": "res://images/necromancer.png", "size": Vector2(150, 180),
		"pattern": [
			{ "player_statuses": { "frail": 2 } },
			{ "damage": 4, "player_statuses": { "vulnerable": 1 } },
			{ "allies_statuses": { "strength": 1 } },
		],
	},

	"bb_soldier": {
		"name": "enemy.bb_soldier.name", "faction": "black_banner", "tier": 0, "max_hp": 36, "armor": 6,
		"image": "res://images/bb_soldier.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 9 },
			{ "damage": 6, "block": 6 },
			{ "damage": 11 },
		],
	},
	"bb_crossbow": {
		"name": "enemy.bb_crossbow.name", "faction": "black_banner", "tier": 0, "max_hp": 30, "reach": Reach.RANGED,
		"image": "res://images/bb_crossbow.png", "size": Vector2(150, 180),
		"pattern": [
			{ "block": 5 },
			{ "damage": 13 },
			{ "damage": 7, "target_back": true, "player_statuses": { "frail": 1 } },
		],
	},
	"bb_veteran": {
		"name": "enemy.bb_veteran.name", "faction": "black_banner", "tier": 0, "max_hp": 53, "armor": 10,
		"image": "res://images/bb_veteran.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 13, "block": 8 },
			{ "damage": 17 },
			{ "block": 12, "self_statuses": { "strength": 1 } },
		],
	},
	"bb_bannerman": {
		"name": "enemy.bb_bannerman.name", "faction": "black_banner", "tier": 0, "max_hp": 112, "reach": 2,
		"image": "res://images/bb_bannerman.png", "size": Vector2(165, 198),
		"pattern": [
			{ "allies_statuses": { "strength": 1 } },
			{ "damage": 16, "target_back": true, "armor_shave": true, "label": "enemy.bb_bannerman.pattern.1.label" },
			{ "damage": 11, "hits": 2 },
			{ "allies_block": 10 },
			{ "damage_all": 7, "label": "enemy.bb_bannerman.pattern.4.label" },
		],
	},
	"bb_captain": {
		"name": "enemy.bb_captain.name", "faction": "black_banner", "tier": 0, "max_hp": 103, "armor": 10, "reach": Reach.RANGED,
		"image": "res://images/bb_captain.png", "size": Vector2(165, 198),
		"pattern": [
			{ "allies_statuses": { "strength": 2 } },
			{ "damage": 14, "target_back": true, "shield_break": true, "player_statuses": { "vulnerable": 1 } },
			{ "allies_block": 10 },
			{ "damage_all": 8 },
		],
	},

	"gs_wolf_rider": {
		"name": "enemy.gs_wolf_rider.name", "faction": "greenskin", "tier": 0, "max_hp": 26, "reach": 2,
		"image": "res://images/gs_wolf_rider.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 6, "hits": 2 },
			{ "damage": 5, "player_statuses": { "poison": 3 } },
			{ "damage": 8, "target_back": true },
		],
	},
	"gs_berserker": {
		"name": "enemy.gs_berserker.name", "faction": "greenskin", "tier": 0, "max_hp": 55,
		"image": "res://images/gs_berserker.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 14, "armor_break": true },
			{ "self_statuses": { "strength": 2 } },
			{ "damage": 10, "hits": 2 },
		],
	},
	"gs_shaman": {

		"name": "enemy.gs_shaman.name", "faction": "greenskin", "tier": 0, "max_hp": 30, "reach": Reach.RANGED,
		"image": "res://images/gs_shaman.png", "size": Vector2(150, 180),
		"pattern": [
			{ "allies_statuses": { "strength": 1 }, "label": "enemy.gs_shaman.pattern.0.label" },
			{ "damage": 6, "player_statuses": { "weak": 2 }, "label": "enemy.gs_shaman.pattern.1.label" },
			{ "player_statuses": { "poison": 4 }, "label": "enemy.gs_shaman.pattern.2.label" },
		],
	},
	"gs_warchief": {
		"name": "enemy.gs_warchief.name", "faction": "greenskin", "tier": 0, "max_hp": 126, "armor": 13,
		"image": "res://images/gs_warchief.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 19, "target_back": true },
			{ "block": 13, "self_statuses": { "strength": 2 } },
			{ "damage": 14, "hits": 2 },
			{ "damage": 26, "armor_break": true, "player_statuses": { "vulnerable": 1 } },
			{ "damage_all": 9, "label": "enemy.gs_warchief.pattern.4.label" },
		],
	},
	"gs_warlord": {
		"name": "enemy.gs_warlord.name", "faction": "greenskin", "tier": 0, "max_hp": 141, "armor": 12, "reach": 2,
		"image": "res://images/gs_warlord.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 18, "shield_break": true, "label": "enemy.gs_warlord.pattern.0.label" },
			{ "damage_all": 7 },
			{ "block": 10, "self_statuses": { "strength": 3 } },
			{ "damage": 12, "hits": 2, "target_back": true },
		],
	},

	"ud_corpse": {
		"name": "enemy.ud_corpse.name", "faction": "undead", "tier": 0, "max_hp": 34,
		"image": "res://images/ud_corpse.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 8 },
			{ "damage": 6, "player_statuses": { "frail": 1 } },
			{ "block": 8 },
		],
	},
	"ud_archer": {
		"name": "enemy.ud_archer.name", "faction": "undead", "tier": 0, "max_hp": 24, "reach": Reach.RANGED,
		"image": "res://images/ud_archer.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 7 },
			{ "damage": 5, "player_statuses": { "vulnerable": 1 } },
			{ "damage": 9, "target_back": true },
		],
	},
	"ud_headless": {
		"name": "enemy.ud_headless.name", "faction": "undead", "tier": 0, "max_hp": 61, "armor": 12,
		"image": "res://images/ud_headless.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 16 },
			{ "block": 10 },
			{ "damage": 12, "player_statuses": { "weak": 1 } },
		],
	},
	"ud_acolyte": {
		"name": "enemy.ud_acolyte.name", "faction": "undead", "tier": 0, "max_hp": 96, "reach": Reach.RANGED,
		"image": "res://images/ud_acolyte.png", "size": Vector2(165, 198),
		"pattern": [
			{ "revive": true },
			{ "damage": 13, "target_back": true, "armor_shave": true, "player_statuses": { "frail": 2 }, "label": "enemy.ud_acolyte.pattern.1.label" },
			{ "allies_statuses": { "strength": 1 } },
			{ "all_statuses": { "poison": 3 } },
			{ "damage_all": 6, "label": "enemy.ud_acolyte.pattern.4.label" },
		],
	},
	"ud_king": {
		"name": "enemy.ud_king.name", "faction": "undead", "tier": 0, "max_hp": 124, "armor": 8, "reach": 2,
		"image": "res://images/ud_king.png", "size": Vector2(165, 198),
		"pattern": [
			{ "revive": true },
			{ "damage": 15, "target_back": true, "armor_break": true, "player_statuses": { "vulnerable": 1 } },
			{ "damage_all": 6 },
			{ "block": 12, "allies_statuses": { "strength": 2 } },
		],
	},

	"dr_cultist": {
		"name": "enemy.dr_cultist.name", "faction": "dragon", "tier": 0, "max_hp": 30,
		"image": "res://images/dr_cultist.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 7 },
			{ "block": 6 },
			{ "damage": 9 },
		],
	},
	"dr_wyvern": {
		"name": "enemy.dr_wyvern.name", "faction": "dragon", "tier": 0, "max_hp": 144, "reach": Reach.RANGED,
		"image": "res://images/dr_wyvern.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 18, "target_back": true, "shield_break": true, "label": "enemy.dr_wyvern.pattern.0.label" },
			{ "damage_all": 8 },
			{ "block": 16 },
			{ "damage": 13, "hits": 2 },
		],
	},
	"dr_head": {
		"name": "enemy.dr_head.name", "faction": "dragon", "immovable": true, "tier": 0, "max_hp": 70,
		"image": "res://images/dr_head.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 16 },
			{ "windup": true, "block": 8, "label": "enemy.dr_head.pattern.1.label" },
			{ "damage_all": 10, "label": "enemy.dr_head.pattern.2.label" },
			{ "damage": 12, "player_statuses": { "vulnerable": 1 } },
		],
	},
	"dr_body": {
		"name": "enemy.dr_body.name", "faction": "dragon", "immovable": true, "tier": 0, "max_hp": 106, "armor": 20, "reach": 2,
		"traits": { "sturdy": 8 },
		"image": "res://images/dr_body.png", "size": Vector2(165, 198),
		"pattern": [
			{ "allies_block": 8 },
			{ "damage_all": 5, "label": "enemy.dr_body.pattern.1.label" },
			{ "damage": 10, "target_back": true, "shield_break": true, "label": "enemy.dr_body.pattern.2.label" },
			{ "allies_block": 8 },
		],
	},
	"dr_tail": {
		"name": "enemy.dr_tail.name", "faction": "dragon", "immovable": true, "tier": 0, "max_hp": 60, "reach": Reach.RANGED,
		"image": "res://images/dr_tail.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 9 },
			{ "damage": 7, "player_statuses": { "weak": 1 } },
			{ "damage": 11 },
		],
	},


	"kg_footman": {
		"name": "enemy.kg_footman.name", "faction": "kingdom", "tier": 5, "slot": "front", "max_hp": 50, "armor": 22,
		"image": "res://images/kg_footman.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 12, "block": 8 },
			{ "neighbor_block": 10, "label": "enemy.kg_footman.pattern.1.label" },
			{ "damage": 16 },
		],
	},
	"kg_pikeman": {
		"name": "enemy.kg_pikeman.name", "faction": "kingdom", "tier": 5, "max_hp": 54, "armor": 8, "reach": 2,
		"image": "res://images/kg_pikeman.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 11, "sweep": true, "label": "enemy.kg_pikeman.pattern.0.label" },
			{ "damage": 15 },
			{ "damage": 8, "block": 8 },
		],
	},
	"kg_crossbow": {
		"name": "enemy.kg_crossbow.name", "faction": "kingdom", "tier": 5, "slot": "back", "max_hp": 40, "armor": 6, "reach": Reach.RANGED,
		"image": "res://images/kg_crossbow.png", "size": Vector2(160, 192),
		"pattern": [
			{ "windup": true, "label": "enemy.kg_crossbow.pattern.0.label" },
			{ "damage": 22, "shield_break": true, "label": "enemy.kg_crossbow.pattern.1.label" },
			{ "damage": 9, "target_back": true },
		],
	},
	"kg_knight": {
		"name": "enemy.kg_knight.name", "faction": "kingdom", "tier": 5, "slot": "front", "max_hp": 52, "armor": 20,
		"traits": { "sturdy": 4 },
		"image": "res://images/kg_knight.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 20, "label": "enemy.kg_knight.pattern.0.label" },
			{ "block": 12, "self_statuses": { "strength": 2 } },
			{ "damage": 14, "armor_break": true },
		],
	},
	"kg_drummer": {
		"name": "enemy.kg_drummer.name", "faction": "kingdom", "tier": 5, "slot": "back", "max_hp": 30, "reach": Reach.RANGED, "no_weapon": true,
		"image": "res://images/kg_drummer.png", "size": Vector2(150, 180),
		"pattern": [
			{ "allies_statuses": { "strength": 2 }, "label": "enemy.kg_drummer.pattern.0.label" },
			{ "damage": 5 },
			{ "allies_block": 6 },

			{ "tend": 10 },
		],
	},

	"kg_bannerman": {
		"name": "enemy.kg_bannerman.name", "faction": "kingdom", "tier": 0, "max_hp": 96, "armor": 10, "reach": 2,
		"image": "res://images/kg_bannerman.png", "size": Vector2(165, 198),
		"pattern": [
			{ "allies_statuses": { "strength": 1 }, "label": "enemy.kg_bannerman.pattern.0.label" },
			{ "allies_block": 12 },
			{ "damage": 16, "target_back": true, "armor_shave": true, "label": "enemy.kg_bannerman.pattern.2.label" },
			{ "damage_all": 7, "label": "enemy.kg_bannerman.pattern.3.label" },
		],
	},
	"kg_marshal": {
		"name": "enemy.kg_marshal.name", "faction": "kingdom", "tier": 0, "slot": "back", "max_hp": 150, "armor": 16, "reach": Reach.RANGED,
		"image": "res://images/kg_marshal.png", "size": Vector2(170, 204),
		"pattern": [
			{ "command": true, "label": "enemy.kg_marshal.pattern.0.label" },
			{ "allies_block": 10 },
			{ "damage": 14, "target_back": true, "shield_break": true, "label": "enemy.kg_marshal.pattern.2.label" },
			{ "command": true, "allies_statuses": { "strength": 1 }, "label": "enemy.kg_marshal.pattern.3.label" },
			{ "damage_all": 7, "label": "enemy.kg_marshal.pattern.4.label" },
		],
	},




	"im_knight": {
		"name": "enemy.im_knight.name", "faction": "empire", "tier": 0, "slot": "front", "max_hp": 70, "armor": 30, "plain_hp": true,
		"traits": { "veteran": true, "sturdy": 4, "riposte": 6 },
		"image": "res://images/im_knight.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 12, "hits": 2, "front_n": 2, "label": "enemy.im_knight.pattern.0.label" },
			{ "damage_all": 8, "block": 16 },
			{ "damage": 16, "hits": 3, "armor_break": true, "label": "enemy.im_knight.pattern.2.label" },
		],
	},
	"im_black_knight": {
		"name": "enemy.im_black_knight.name", "faction": "empire", "tier": 0, "slot": "front", "max_hp": 90, "armor": 40, "plain_hp": true,
		"traits": { "veteran": true, "sturdy": 5, "riposte": 8 },
		"image": "res://images/im_black_knight.png", "size": Vector2(178, 214),
		"pattern": [
			{ "damage": 14, "hits": 2, "front_n": 3, "label": "enemy.im_black_knight.pattern.0.label" },
			{ "damage_all": 10, "all_hits": 2, "self_statuses": { "strength": 3 } },
			{ "damage": 20, "hits": 3, "armor_break": true, "label": "enemy.im_black_knight.pattern.2.label" },
		],
	},
	"im_cuirassier": {
		"name": "enemy.im_cuirassier.name", "faction": "empire", "tier": 0, "slot": "front", "max_hp": 90, "armor": 24, "plain_hp": true, "immovable": true,
		"traits": { "veteran": true },
		"image": "res://images/im_cuirassier.png", "size": Vector2(175, 205),
		"pattern": [
			{ "damage_all": 18, "push_front": true, "label": "enemy.im_cuirassier.pattern.0.label" },
			{ "damage": 14, "hits": 2, "back_n": 2 },
			{ "damage_all": 12, "all_hits": 2 },
		],
	},
	"im_arbalest": {
		"name": "enemy.im_arbalest.name", "faction": "empire", "tier": 0, "slot": "back", "max_hp": 32, "armor": 10, "reach": Reach.RANGED, "plain_hp": true,
		"traits": { "veteran": true },
		"image": "res://images/im_arbalest.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 5, "hits": 6, "scatter": true, "label": "enemy.im_arbalest.pattern.0.label" },
			{ "damage": 8, "hits": 3, "back_n": 2 },
			{ "damage_all": 6, "all_hits": 2 },
		],
	},
	"im_artificer": {
		"name": "enemy.im_artificer.name", "faction": "empire", "tier": 0, "slot": "back", "max_hp": 40, "armor": 12, "reach": Reach.RANGED, "plain_hp": true,
		"traits": { "veteran": true },
		"image": "res://images/im_artificer.png", "size": Vector2(160, 192),
		"pattern": [
			{ "allies_armor": 12, "damage_all": 6, "label": "enemy.im_artificer.pattern.0.label" },
			{ "damage": 10, "hits": 4, "scatter": true, "label": "enemy.im_artificer.pattern.1.label" },
			{ "ally_armor": 30, "label": "enemy.im_artificer.pattern.2.label" },
		],
	},
	"im_eagle": {
		"name": "enemy.im_eagle.name", "faction": "empire", "tier": 0, "slot": "mid", "max_hp": 80, "armor": 16, "reach": 2, "plain_hp": true,
		"traits": { "veteran": true },
		"image": "res://images/im_eagle.png", "size": Vector2(165, 198),
		"pattern": [
			{ "allies_statuses": { "strength": 2 }, "damage_all": 8, "label": "enemy.im_eagle.pattern.0.label" },
			{ "allies_block": 12, "damage": 12, "hits": 2, "back_n": 2 },
			{ "damage_all": 10, "all_hits": 2 },
		],
	},

	"im_grandmaster": {
		"name": "enemy.im_grandmaster.name", "faction": "empire", "tier": 0, "slot": "back", "max_hp": 220, "armor": 40, "reach": Reach.RANGED, "plain_hp": true,
		"double_act": true,
		"traits": { "veteran": true, "sturdy": 6 },
		"image": "res://images/im_grandmaster.png", "size": Vector2(178, 214),
		"pattern": [
			{ "command_all": true, "damage_all": 14, "label": "enemy.im_grandmaster.pattern.0.label" },
			{ "damage_all": 10, "all_hits": 3 },
			{ "damage": 26, "hits": 2, "back_n": 2, "phase": true, "label": "enemy.im_grandmaster.pattern.2.label" },
		],
	},


	# 戦役の帝国兵（階級＋兵種。攻撃は 8×残り人数。戦役の敵_帝国兵.md）。horde は [人数, 1人ぶんのHP]。絵は仮
	"em_recruit_sword": {
		"name": "enemy.em_recruit_sword.name", "faction": "empire", "tier": 0, "slot": "front", "max_hp": 1000, "plain_hp": true, "campaign": true,
		"horde": [100, 10],
		"image": "res://images/bb_soldier.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 8 },
			{ "damage": 8, "block": 40 },
			{ "damage": 8 },
		],
	},
	"em_recruit_spear": {
		"name": "enemy.em_recruit_spear.name", "faction": "empire", "tier": 0, "slot": "mid", "max_hp": 1000, "reach": 2, "plain_hp": true, "campaign": true,
		"horde": [100, 10],
		"image": "res://images/kg_pikeman.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 8, "front_n": 2 },
			{ "damage": 8, "front_n": 2 },
		],
	},
	"em_recruit_bolt": {
		"name": "enemy.em_recruit_bolt.name", "faction": "empire", "tier": 0, "slot": "back", "max_hp": 1000, "reach": Reach.RANGED, "plain_hp": true, "campaign": true,
		"horde": [100, 10],
		"image": "res://images/bb_crossbow.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 8, "scatter": true },
			{ "damage": 8, "scatter": true },
		],
	},

	"mr_merc": {
		"name": "enemy.mr_merc.name", "faction": "mirror", "tier": 0, "max_hp": 40, "plain_hp": true,
		"image": "res://images/footman.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 10 },
			{ "block": 8 },
		],
	},



	"sp_tail": {

		"name": "enemy.sp_tail.name", "faction": "serpent", "immovable": true, "tier": 0, "slot": "front", "max_hp": 50, "armor": 6, "plain_hp": true, "no_weapon": true, "silences": true,
		"image": "res://images/sp_tail.png", "size": Vector2(170, 204),
		"pattern": [
			{ "damage": 12, "sweep": true, "knockback": true, "label": "enemy.sp_tail.pattern.0.label" },
			{ "player_statuses": { "weak": 2, "frail": 2 }, "label": "enemy.sp_tail.pattern.1.label" },
			{ "damage": 14 },
		],
	},
	"sp_heart": {

		"name": "enemy.sp_heart.name", "faction": "serpent", "immovable": true, "tier": 0, "max_hp": 80, "armor": 24, "reach": 2, "plain_hp": true, "no_weapon": true, "silences": true,
		"traits": { "sturdy": 6 },
		"image": "res://images/sp_heart.png", "size": Vector2(170, 204),
		"pattern": [
			{ "damage": 10, "hits": 2, "target_front": true, "label": "enemy.sp_heart.pattern.0.label" },
			{ "allies_block": 15, "label": "enemy.sp_heart.pattern.1.label" },
			{ "damage": 14, "armor_shave": true, "label": "enemy.sp_heart.pattern.2.label" },
		],
	},
	"sp_body": {
		"name": "enemy.sp_body.name", "faction": "serpent", "immovable": true, "tier": 0, "max_hp": 70, "armor": 20, "reach": Reach.RANGED, "plain_hp": true, "no_weapon": true, "silences": true,
		"traits": { "sturdy": 6 },
		"image": "res://images/sp_body.png", "size": Vector2(170, 204),
		"pattern": [
			{ "self_statuses": { "thorns": 5 }, "label": "enemy.sp_body.pattern.0.label" },
			{ "damage": 12 },
			{ "molt": 20, "label": "enemy.sp_body.pattern.2.label" },
		],
	},
	"sp_neck": {
		"name": "enemy.sp_neck.name", "faction": "serpent", "immovable": true, "tier": 0, "max_hp": 55, "reach": Reach.RANGED, "plain_hp": true, "no_weapon": true, "silences": true,
		"image": "res://images/sp_neck.png", "size": Vector2(170, 204),
		"pattern": [
			{ "damage": 16, "target_back": true, "label": "enemy.sp_neck.pattern.0.label" },
			{ "damage": 8, "fatigue": 2, "label": "enemy.sp_neck.pattern.1.label" },
			{ "damage": 12 },
		],
	},
	"sp_head": {
		"name": "enemy.sp_head.name", "faction": "serpent", "immovable": true, "tier": 0, "max_hp": 65, "reach": Reach.RANGED, "plain_hp": true, "no_weapon": true, "silences": true,
		"image": "res://images/sp_head.png", "size": Vector2(170, 204),
		"pattern": [
			{ "windup": true, "label": "enemy.sp_head.pattern.0.label" },
			{ "damage_all": 8, "all_statuses": { "poison": 8 }, "label": "enemy.sp_head.pattern.1.label" },
			{ "damage": 20, "armor_break": true, "label": "enemy.sp_head.pattern.2.label" },
		],
	},



	"sp_core": {
		"name": "enemy.sp_core.name", "faction": "serpent", "immovable": true, "double_act": true, "tier": 0, "max_hp": 240, "reach": Reach.RANGED, "plain_hp": true, "no_weapon": true,
		"image": "res://images/sp_core.png", "size": Vector2(220, 264),
		"pattern": [
			{ "damage": 12, "hits": 2, "armor_shave": true, "all_statuses": { "frail": 2, "poison": 4 }, "label": "enemy.sp_core.pattern.0.label" },
			{ "windup": true, "block": 20, "label": "enemy.sp_core.pattern.1.label" },
			{ "damage_all": 16, "label": "enemy.sp_core.pattern.2.label" },
			{ "damage": 12, "hits": 2, "block": 20, "target_back": true, "label": "enemy.sp_core.pattern.3.label" },
		],
	},


	"bb_scout": {
		"name": "enemy.bb_scout.name", "faction": "black_banner", "tier": 0, "max_hp": 22,
		"image": "res://images/bb_scout.png", "size": Vector2(150, 180),
		"pattern": [
			{ "block": 7 },
			{ "damage": 6, "target_back": true },
			{ "damage": 7 },
		],
	},
	"bb_scout_chief": {
		"name": "enemy.bb_scout_chief.name", "faction": "black_banner", "tier": 0, "max_hp": 44, "reach": Reach.RANGED,
		"image": "res://images/bb_scout_chief.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 8, "target_back": true, "shield_break": true, "label": "enemy.bb_scout_chief.pattern.0.label" },
			{ "block": 6 },
			{ "damage": 5, "hits": 2, "target_back": true },
			{ "damage_all": 4, "label": "enemy.bb_scout_chief.pattern.3.label" },
		],
	},

	"gs_forest_wolf": {
		"name": "enemy.gs_forest_wolf.name", "faction": "greenskin", "tier": 0, "max_hp": 20,
		"image": "res://images/gs_forest_wolf.png", "size": Vector2(150, 180),
		"traits": { "pack": 1 },
		"pattern": [
			{ "damage": 5 },
			{ "damage": 3, "hits": 2 },
			{ "damage": 6, "target_back": true },
		],
	},
	"gs_wolf_master": {
		"name": "enemy.gs_wolf_master.name", "faction": "greenskin", "tier": 0, "max_hp": 34, "reach": Reach.RANGED,
		"image": "res://images/gs_wolf_master.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 4, "player_statuses": { "poison": 3 } },
			{ "call": true },
			{ "allies_statuses": { "strength": 1 } },
			{ "damage": 5, "target_back": true, "shield_break": true, "label": "enemy.gs_wolf_master.pattern.3.label" },
			{ "damage_all": 3, "label": "enemy.gs_wolf_master.pattern.4.label" },
		],
	},

	"ud_dug_corpse": {
		"name": "enemy.ud_dug_corpse.name", "faction": "undead", "tier": 0, "max_hp": 22,
		"image": "res://images/ud_dug_corpse.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 6 },
			{ "damage": 5, "player_statuses": { "frail": 1 } },
			{ "block": 6 },
		],
	},
	"ud_bell_ringer": {
		"name": "enemy.ud_bell_ringer.name", "faction": "undead", "tier": 0, "max_hp": 46, "reach": 2,
		"image": "res://images/ud_bell_ringer.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 6, "daze": true, "label": "enemy.ud_bell_ringer.pattern.0.label" },
			{ "revive": true, "label": "enemy.ud_bell_ringer.pattern.1.label" },
			{ "damage": 8, "target_back": true, "shield_break": true, "label": "enemy.ud_bell_ringer.pattern.2.label" },
			{ "revive": true, "label": "enemy.ud_bell_ringer.pattern.3.label" },
			{ "damage_all": 3, "label": "enemy.ud_bell_ringer.pattern.4.label" },
		],
	},

	"dr_priest": {
		"name": "enemy.dr_priest.name", "faction": "dragon", "tier": 0, "max_hp": 42, "reach": Reach.RANGED,
		"image": "res://images/dr_priest.png", "size": Vector2(165, 198),
		"pattern": [
			{ "allies_statuses": { "strength": 1 } },
			{ "damage": 6, "target_back": true, "shield_break": true, "label": "enemy.dr_priest.pattern.1.label" },
			{ "allies_block": 6 },
			{ "damage": 5, "player_statuses": { "vulnerable": 1 } },
			{ "damage_all": 3, "label": "enemy.dr_priest.pattern.4.label" },
		],
	},




	"plate_knight": {
		"name": "enemy.plate_knight.name", "faction": HUMAN, "tier": 4, "slot": "front", "max_hp": 14, "armor": 30, "special": true, "solo": true, "plain_hp": true,
		"image": "res://images/plate_knight.png", "size": Vector2(160, 192),
		"pattern": [
			{ "windup": true, "label": "enemy.plate_knight.pattern.0.label" },
			{ "damage": 18, "label": "enemy.plate_knight.pattern.1.label" },
		],
	},
	"army_smith": {
		"name": "enemy.army_smith.name", "faction": HUMAN, "tier": 3, "slot": "back", "max_hp": 18, "special": true, "no_weapon": true,
		"image": "res://images/army_smith.png", "size": Vector2(150, 180),
		"pattern": [
			{ "repair": 30, "damage": 4 },
		],
	},
	"rusted_armor": {
		"name": "enemy.rusted_armor.name", "faction": "undead", "tier": 3, "slot": "front", "max_hp": 8, "armor": 26, "solo": true, "plain_hp": true,
		"image": "res://images/rusted_armor.png", "size": Vector2(150, 180),
		"traits": { "hollow": true },
		"pattern": [
			{ "damage": 7 },
			{ "damage": 7 },
			{ "block": 6 },
		],
	},
	"scrap_orc": {
		"name": "enemy.scrap_orc.name", "faction": "greenskin", "tier": 4, "slot": "front", "max_hp": 20, "armor": 22, "solo": true, "plain_hp": true,
		"image": "res://images/scrap_orc.png", "size": Vector2(150, 180),
		"traits": { "bare_rage": 4 },
		"pattern": [
			{ "damage": 9 },
			{ "damage": 6, "armor_shave": true, "label": "enemy.scrap_orc.pattern.1.label" },
		],
	},
	"resin_boar": {
		"name": "enemy.resin_boar.name", "faction": "beast", "tier": 4, "slot": "front", "max_hp": 26, "armor": 16, "solo": true, "plain_hp": true,
		"image": "res://images/resin_boar.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 8 },
			{ "damage": 6, "knockback": true, "label": "enemy.resin_boar.pattern.1.label" },
		],
	},




	"bison": {
		"name": "enemy.bison.name", "faction": "beast", "tier": 3, "slot": "front", "max_hp": 24,
		"traits": { "sturdy": 4 },
		"image": "res://images/bison.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 9, "daze": true, "label": "enemy.bison.pattern.0.label" },
			{ "damage": 6, "knockback": true, "label": "enemy.bison.pattern.1.label" },
			{ "damage_all": 4, "label": "enemy.bison.pattern.2.label" },
		],
	},
	"great_stag": {
		"name": "enemy.great_stag.name", "flinch_shift": 5, "faction": "beast", "tier": 3, "slot": "front", "max_hp": 26,
		"image": "res://images/great_stag.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 7 },
			{ "windup": true, "label": "enemy.great_stag.pattern.1.label" },
			{ "damage": 14, "knockback": true, "target_front": true, "label": "enemy.great_stag.pattern.2.label" },
		],
	},
	"bone_heap": {
		"name": "enemy.bone_heap.name", "faction": "undead", "tier": 4, "slot": "front", "max_hp": 30,
		"traits": { "sturdy": 5 },
		"image": "res://images/bone_heap.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 10 },
			{ "damage": 10 },
			{ "damage_all": 5, "label": "enemy.bone_heap.pattern.2.label" },
		],
	},
	"siege_bowman": {
		"name": "enemy.siege_bowman.name", "faction": HUMAN, "tier": 4, "slot": "back", "max_hp": 20, "reach": Reach.RANGED, "special": true, "no_weapon": true,
		"image": "res://images/siege_bowman.png", "size": Vector2(150, 180),
		"pattern": [
			{ "windup": true, "label": "enemy.siege_bowman.pattern.0.label" },
			{ "damage": 20, "shield_break": true, "target_tough": true, "label": "enemy.siege_bowman.pattern.1.label" },
			{ "block": 5 },
		],
	},
	"maul_orc": {
		"name": "enemy.maul_orc.name", "flinch_shift": 5, "faction": "greenskin", "tier": 4, "slot": "front", "max_hp": 34,
		"image": "res://images/maul_orc.png", "size": Vector2(155, 186),
		"pattern": [
			{ "damage": 8 },
			{ "windup": true, "label": "enemy.maul_orc.pattern.1.label" },
			{ "damage": 16, "shield_break": true, "label": "enemy.maul_orc.pattern.2.label" },
			{ "damage_all": 5, "label": "enemy.maul_orc.pattern.3.label" },
		],
	},
	"horn_blower": {
		"name": "enemy.horn_blower.name", "faction": "north", "tier": 3, "slot": "back", "max_hp": 18, "reach": Reach.RANGED,
		"image": "res://images/horn_blower.png", "size": Vector2(140, 168),
		"pattern": [
			{ "windup": true, "label": "enemy.horn_blower.pattern.0.label" },
			{ "allies_statuses": { "strength": 3 }, "label": "enemy.horn_blower.pattern.1.label" },
			{ "damage": 5, "daze": true, "label": "enemy.horn_blower.pattern.2.label" },
		],
	},
	"wolf": {
		"name": "enemy.wolf.name", "faction": "beast", "tier": 1, "slot": "front", "max_hp": 12,
		"traits": { "pack": 1, "coward": true },
		"image": "res://images/wolf.png", "size": Vector2(125, 150),
		"pattern": [
			{ "damage": 4 },
			{ "damage": 3, "hits": 2 },
			{ "damage": 5, "target_back": true },
		],
	},
	"boar": {
		"name": "enemy.boar.name", "faction": "beast", "tier": 2, "slot": "front", "max_hp": 28, "armor": 3,
		"image": "res://images/boar.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 6 },
			{ "damage": 7, "knockback": true },
			{ "block": 5 },
		],
	},
	"great_eagle": {
		"name": "enemy.great_eagle.name", "faction": "beast", "tier": 2, "slot": "back", "max_hp": 16, "reach": Reach.RANGED,
		"image": "res://images/great_eagle.png", "size": Vector2(125, 150),
		"pattern": [
			{ "damage": 5, "target_back": true },
			{ "damage": 4, "target_back": true, "player_statuses": { "vulnerable": 1 } },
			{ "block": 4, "label": "enemy.great_eagle.pattern.2.label" },
		],
	},
	"giant_spider": {
		"name": "enemy.giant_spider.name", "faction": "beast", "tier": 3, "slot": "mid", "max_hp": 30, "reach": 2,

		"traits": { "thorns": 3 },
		"image": "res://images/giant_spider.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 5, "player_statuses": { "poison": 4 } },
			{ "player_statuses": { "weak": 2, "frail": 1 }, "label": "enemy.giant_spider.pattern.1.label" },
			{ "damage": 7, "player_statuses": { "poison": 3 } },
		],
	},
	"dire_wolf": {
		"name": "enemy.dire_wolf.name", "faction": "beast", "tier": 3, "slot": "mid", "max_hp": 34, "reach": 2,
		"traits": { "pack": 2, "pack_with": ["wolf"] },
		"image": "res://images/dire_wolf.png", "size": Vector2(150, 180),
		"pattern": [
			{ "allies_statuses": { "strength": 1 }, "label": "enemy.dire_wolf.pattern.0.label" },
			{ "damage": 9, "target_back": true },
			{ "damage": 6, "hits": 2 },
		],
	},
	"bear": {
		"name": "enemy.bear.name", "faction": "beast", "tier": 4, "slot": "front", "max_hp": 57, "armor": 5,
		"traits": { "rage": true, "sturdy": 3 },
		"image": "res://images/bear.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 12 },
			{ "damage": 8, "hits": 2 },
			{ "block": 8 },
			{ "damage_all": 5, "label": "enemy.bear.pattern.3.label" },

			{ "lick": 6 },
		],
	},
	"man_eater": {
		"name": "enemy.man_eater.name", "faction": "beast", "tier": 5, "slot": "front", "max_hp": 80, "armor": 8,
		"traits": { "rage": true, "sturdy": 5 },
		"image": "res://images/man_eater.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 16 },
			{ "damage": 11, "hits": 2, "knockback": true },
			{ "damage_all": 8, "label": "enemy.man_eater.pattern.2.label" },
		],
	},

	"thug": {
		"name": "enemy.thug.name", "faction": "bandit", "tier": 1, "slot": "front", "max_hp": 14,
		"traits": { "coward": true },
		"image": "res://images/thug.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 4 },
			{ "damage": 5 },
			{ "damage": 3, "player_statuses": { "weak": 1 } },
		],
	},
	"thief": {
		"name": "enemy.thief.name", "faction": "bandit", "tier": 2, "slot": "mid", "max_hp": 18, "reach": 2,
		"image": "res://images/thief.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 3, "steal": 8 },
			{ "damage": 4, "steal": 8, "target_back": true },
			{ "flee": true },
		],
	},
	"brigand": {
		"name": "enemy.brigand.name", "faction": "bandit", "tier": 2, "slot": "front", "max_hp": 28,
		"image": "res://images/brigand.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 7 },
			{ "damage": 5, "block": 4 },
			{ "damage": 6, "player_statuses": { "vulnerable": 1 }, "label": "enemy.brigand.pattern.2.label" },
		],
	},
	"poacher": {
		"name": "enemy.poacher.name", "faction": "bandit", "tier": 3, "slot": "back", "max_hp": 24, "reach": Reach.RANGED,
		"image": "res://images/poacher.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 7 },
			{ "damage": 5, "player_statuses": { "poison": 3 } },
			{ "damage": 6, "target_back": true },
		],
	},
	"bandit_chief": {
		"name": "enemy.bandit_chief.name", "faction": "bandit", "tier": 3, "slot": "back", "max_hp": 36, "reach": 2,
		"image": "res://images/bandit_chief.png", "size": Vector2(150, 180),
		"pattern": [
			{ "allies_statuses": { "strength": 1 } },
			{ "damage": 9 },
			{ "allies_block": 5 },
		],
	},

	"debt_collector": {
		"name": "enemy.debt_collector.name", "faction": "bandit", "tier": 0, "slot": "back", "max_hp": 36, "reach": 2,
		"image": "res://images/bandit_chief.png", "size": Vector2(150, 180),
		"pattern": [
			{ "allies_statuses": { "strength": 1 }, "label": "enemy.debt_collector.pattern.0.label" },
			{ "allies_block": 6 },
			{ "damage": 8 },
		],
	},


	"albrecht": {
		"name": "enemy.albrecht.name", "faction": "bandit", "tier": 0, "slot": "back", "max_hp": 60, "armor": 460, "reach": 2, "special": true, "plain_hp": true,
		"traits": { "veteran": true, "sturdy": 12, "riposte": 10 },
		"image": "res://images/albrecht.png", "size": Vector2(190, 230),
		# 戦えばまず負ける強さ（戦わずに済ます道がある）：帝国騎士並みの技を3倍に。全体攻撃・前2体攻撃・複数回攻撃
		"pattern": [
			{ "damage_all": 27, "all_hits": 2, "allies_statuses": { "strength": 2 }, "label": "enemy.albrecht.pattern.0.label" },
			{ "damage": 39, "hits": 2, "front_n": 2, "label": "enemy.albrecht.pattern.1.label" },
			{ "damage_all": 24, "allies_block": 12, "block": 48, "label": "enemy.albrecht.pattern.2.label" },
			{ "damage": 48, "hits": 3, "armor_break": true, "interest": 30, "label": "enemy.albrecht.pattern.3.label" },
		],
	},
	"deserter": {
		"name": "enemy.deserter.name", "faction": "bandit", "tier": 4, "slot": "front", "max_hp": 44, "armor": 6,
		"image": "res://images/deserter.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 11, "block": 6 },
			{ "damage": 14 },
			{ "block": 12 },
		],
	},
	"robber_knight": {
		"name": "enemy.robber_knight.name", "faction": "bandit", "tier": 5, "slot": "front", "max_hp": 58, "armor": 14,
		"image": "res://images/robber_knight.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 15, "block": 8 },
			{ "damage": 18, "armor_break": true },
			{ "block": 12, "self_statuses": { "strength": 2 } },
		],
	},

	"raider": {
		"name": "enemy.raider.name", "faction": "north", "tier": 1, "slot": "front", "max_hp": 16,
		"image": "res://images/raider.png", "size": Vector2(135, 162),
		"pattern": [
			{ "damage": 5 },
			{ "damage": 4, "steal": 4 },
			{ "damage": 5 },
		],
	},
	"shield_warrior": {
		"name": "enemy.shield_warrior.name", "faction": "north", "tier": 2, "slot": "front", "max_hp": 27, "armor": 5,
		"image": "res://images/shield_warrior.png", "size": Vector2(150, 180),
		"pattern": [
			{ "neighbor_block": 6, "label": "enemy.shield_warrior.pattern.0.label" },
			{ "damage": 7 },
			{ "damage": 5, "block": 5 },
		],
	},
	"axe_thrower": {
		"name": "enemy.axe_thrower.name", "faction": "north", "tier": 2, "slot": "back", "max_hp": 20, "reach": Reach.RANGED,
		"image": "res://images/axe_thrower.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 6, "shield_break": true, "target_back": true },
			{ "block": 4 },
			{ "damage": 8, "shield_break": true },
		],
	},
	"bearskin": {
		"name": "enemy.bearskin.name", "faction": "north", "tier": 3, "slot": "front", "max_hp": 34,
		"traits": { "rage": true, "sturdy": 3 },
		"image": "res://images/bearskin.png", "size": Vector2(170, 204),
		"pattern": [
			{ "damage": 9, "daze": true, "label": "enemy.bearskin.pattern.0.label" },
			{ "damage": 6, "hits": 2 },
			{ "damage": 12, "shield_break": true, "label": "enemy.bearskin.pattern.2.label" },
		],
	},
	"skald": {
		"name": "enemy.skald.name", "faction": "north", "tier": 3, "slot": "back", "max_hp": 26, "reach": Reach.RANGED,
		"image": "res://images/skald.png", "size": Vector2(150, 180),
		"pattern": [
			{ "allies_statuses": { "strength": 1 }, "label": "enemy.skald.pattern.0.label" },
			{ "all_statuses": { "weak": 1 }, "label": "enemy.skald.pattern.1.label" },
			{ "damage": 6, "daze": true, "label": "enemy.skald.pattern.2.label" },
		],
	},
	"huscarl": {
		"name": "enemy.huscarl.name", "faction": "north", "tier": 4, "slot": "front", "max_hp": 47, "armor": 10,
		"image": "res://images/huscarl.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 12, "armor_shave": true, "label": "enemy.huscarl.pattern.0.label" },
			{ "neighbor_block": 10, "label": "enemy.huscarl.pattern.1.label" },
			{ "damage": 15 },
		],
	},
	"jarl": {
		"name": "enemy.jarl.name", "faction": "north", "tier": 5, "slot": "mid", "max_hp": 63, "armor": 12, "reach": 2,
		"image": "res://images/jarl.png", "size": Vector2(172, 206),
		"pattern": [
			{ "allies_statuses": { "strength": 2 } },
			{ "damage": 16, "armor_break": true },
			{ "allies_block": 10 },
			{ "damage": 12, "hits": 2 },
			{ "damage_all": 7, "label": "enemy.jarl.pattern.4.label" },
		],
	},

	"goblin_archer": {
		"name": "enemy.goblin_archer.name", "faction": "greenskin", "tier": 2, "slot": "back", "max_hp": 16, "reach": Reach.RANGED,
		"image": "res://images/goblin_archer.png", "size": Vector2(125, 150),
		"pattern": [
			{ "damage": 4, "target_back": true, "player_statuses": { "poison": 3 } },
			{ "damage": 5, "target_back": true },
			{ "block": 4 },
		],
	},
	"orc_crusher": {
		"name": "enemy.orc_crusher.name", "faction": "greenskin", "tier": 4, "slot": "front", "max_hp": 53, "armor": 10,
		"image": "res://images/orc_crusher.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 12, "armor_break": true },
			{ "block": 8, "self_statuses": { "strength": 1 } },
			{ "damage": 16, "armor_break": true, "daze": true, "label": "enemy.orc_crusher.pattern.2.label" },
			{ "damage_all": 6, "label": "enemy.orc_crusher.pattern.3.label" },
		],
	},
	"troll": {
		"name": "enemy.troll.name", "faction": "greenskin", "tier": 5, "slot": "front", "max_hp": 88, "armor": 8,
		"traits": { "regen": 5, "sturdy": 6, "spit_poison": true },
		"image": "res://images/troll.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 16, "armor_break": true, "daze": true, "label": "enemy.troll.pattern.0.label" },
			{ "damage": 12, "knockback": true },
			{ "block": 10 },
			{ "damage_all": 7, "label": "enemy.troll.pattern.3.label" },
		],
	},
	"rotting_corpse": {
		"name": "enemy.rotting_corpse.name", "faction": "undead", "tier": 1, "slot": "front", "max_hp": 18,
		"traits": { "rise": true },
		"image": "res://images/rotting_corpse.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 4 },
			{ "damage": 5 },
			{ "damage": 3, "player_statuses": { "frail": 1 } },
		],
	},
	"skeleton_archer": {
		"name": "enemy.skeleton_archer.name", "faction": "undead", "tier": 2, "slot": "back", "max_hp": 16, "reach": Reach.RANGED,
		"image": "res://images/skeleton_archer.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 5 },
			{ "damage": 4, "player_statuses": { "vulnerable": 1 } },
			{ "damage": 6, "target_back": true },
		],
	},
	"wraith": {
		"name": "enemy.wraith.name", "faction": "undead", "tier": 3, "slot": "mid", "max_hp": 26, "reach": 2,
		"image": "res://images/wraith.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 7, "phase": true },
			{ "damage": 5, "phase": true, "player_statuses": { "weak": 1 } },
			{ "block": 6 },
		],
	},
	"wailing_woman": {
		"name": "enemy.wailing_woman.name", "faction": "undead", "tier": 3, "slot": "back", "max_hp": 22, "reach": Reach.RANGED,
		"image": "res://images/wailing_woman.png", "size": Vector2(150, 180),
		"pattern": [
			{ "fatigue": 1 },
			{ "damage": 5, "player_statuses": { "frail": 1 }, "daze": true, "label": "enemy.wailing_woman.pattern.1.label" },
			{ "all_statuses": { "weak": 1 }, "label": "enemy.wailing_woman.pattern.2.label" },
		],
	},
	"barrow_warrior": {
		"name": "enemy.barrow_warrior.name", "faction": "undead", "tier": 4, "slot": "front", "max_hp": 49, "armor": 10,
		"traits": { "rise": true, "death": { "all_statuses": { "weak": 1 } } },
		"image": "res://images/barrow_warrior.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 12 },
			{ "damage": 9, "player_statuses": { "vulnerable": 1 } },
			{ "block": 10 },
		],
	},
	"barrow_lord": {
		"name": "enemy.barrow_lord.name", "faction": "undead", "tier": 5, "slot": "front", "max_hp": 60, "armor": 14, "reach": 2,
		"traits": { "death": { "all_statuses": { "frail": 2 } }, "sturdy": 5 },
		"image": "res://images/barrow_lord.png", "size": Vector2(165, 198),
		"pattern": [
			{ "damage": 16 },
			{ "revive": true },
			{ "damage": 11, "hits": 2 },
			{ "block": 12, "allies_statuses": { "strength": 1 } },
		],
	},
	"vampire": {
		"name": "enemy.vampire.name", "faction": "undead", "tier": 5, "slot": "mid", "max_hp": 76, "reach": 2,
		"magic": true, "traits": { "drain": true },
		"image": "res://images/vampire.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 14 },
			{ "player_statuses": { "charm": 2 }, "label": "enemy.vampire.pattern.1.label" },
			{ "damage": 10, "hits": 2 },
			{ "block": 10, "all_statuses": { "weak": 1 }, "label": "enemy.vampire.pattern.3.label" },
		],
	},

	"zealot": {
		"name": "enemy.zealot.name", "faction": "cult", "tier": 1, "slot": "front", "max_hp": 14,
		"image": "res://images/zealot.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 4 },
			{ "damage": 6 },
			{ "damage": 4, "player_statuses": { "frail": 1 } },
		],
	},
	"flagellant": {
		"name": "enemy.flagellant.name", "faction": "cult", "tier": 2, "slot": "front", "max_hp": 30,
		"traits": { "rage": true },
		"image": "res://images/flagellant.png", "size": Vector2(150, 180),
		"pattern": [
			{ "self_damage": 5, "self_statuses": { "strength": 2 }, "label": "enemy.flagellant.pattern.0.label" },
			{ "damage": 6 },
			{ "damage": 7 },
		],
	},
	"herb_woman": {
		"name": "enemy.herb_woman.name", "faction": "cult", "tier": 2, "slot": "back", "max_hp": 18, "reach": Reach.RANGED,
		"image": "res://images/herb_woman.png", "size": Vector2(150, 180),
		"pattern": [

			{ "tend": 8 },
			{ "damage": 3, "target_back": true, "player_statuses": { "poison": 4 } },
			{ "heal_ally": 8 },
		],
	},
	"altar_guard": {
		"name": "enemy.altar_guard.name", "faction": "cult", "tier": 3, "slot": "front", "max_hp": 38, "armor": 6,
		"image": "res://images/altar_guard.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 9 },
			{ "neighbor_block": 7 },
			{ "damage": 7, "player_statuses": { "vulnerable": 1 } },
		],
	},
	"witch": {
		"name": "enemy.witch.name", "faction": "cult", "tier": 4, "slot": "back", "max_hp": 34, "reach": Reach.RANGED,
		"magic": true,
		"image": "res://images/witch.png", "size": Vector2(150, 180),
		"pattern": [
			{ "fatigue": 1 },
			{ "all_statuses": { "frail": 1, "weak": 1 }, "label": "enemy.witch.pattern.1.label" },
			{ "damage": 6, "player_statuses": { "poison": 4 } },
			{ "heal_ally": 12 },
		],
	},
	"high_priest": {
		"name": "enemy.high_priest.name", "faction": "cult", "tier": 5, "slot": "mid", "max_hp": 66, "reach": 2,
		"traits": { "death": { "allies_statuses": { "strength": 3 } } },
		"image": "res://images/high_priest.png", "size": Vector2(160, 192),
		"pattern": [
			{ "allies_statuses": { "strength": 2 } },
			{ "damage": 14 },
			{ "heal_ally": 15 },
			{ "damage_all": 7, "label": "enemy.high_priest.pattern.3.label" },
		],
	},





	"conscript": {
		"name": "enemy.conscript.name", "faction": HUMAN, "tier": 1, "slot": "front", "max_hp": 14,
		"traits": { "pack": 1 },
		"gear": { "kind": "spear", "quality": "common" },
		"image": "res://images/conscript.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 3 },
			{ "damage": 4 },
			{ "block": 4 },
		],
	},
	"slinger": {
		"name": "enemy.slinger.name", "faction": HUMAN, "tier": 1, "slot": "back", "max_hp": 10, "reach": Reach.RANGED, "no_weapon": true,
		"image": "res://images/slinger.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 3, "target_back": true, "label": "enemy.slinger.pattern.0.label" },
			{ "damage": 3, "target_back": true },
			{ "block": 3 },
		],
	},
	"porter": {
		"name": "enemy.porter.name", "faction": HUMAN, "tier": 1, "slot": "mid", "max_hp": 16, "reach": 2, "no_weapon": true,
		"image": "res://images/porter.png", "size": Vector2(150, 180),
		"pattern": [
			{ "neighbor_block": 5, "label": "enemy.porter.pattern.0.label" },
			{ "allies_block": 3, "label": "enemy.porter.pattern.1.label" },
			{ "neighbor_block": 5, "label": "enemy.porter.pattern.2.label" },
		],
	},
	"messenger": {
		"name": "enemy.messenger.name", "faction": HUMAN, "tier": 2, "slot": "back", "max_hp": 18, "reach": Reach.RANGED, "no_weapon": true,
		"image": "res://images/messenger.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 4 },
			{ "call_type": "conscript", "label": "enemy.messenger.pattern.1.label" },
			{ "damage": 5, "target_back": true },
		],
	},
	"squire": {
		"name": "enemy.squire.name", "faction": HUMAN, "tier": 2, "slot": "mid", "max_hp": 24, "reach": 2,
		"gear": { "kind": "shield", "quality": "common" },
		"image": "res://images/squire.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 5 },
			{ "block": 6, "self_statuses": { "strength": 1 }, "label": "enemy.squire.pattern.1.label" },
			{ "damage": 6 },
		],
	},
	"mounted_scout": {
		"name": "enemy.mounted_scout.name", "faction": HUMAN, "tier": 3, "slot": "back", "max_hp": 26, "reach": Reach.RANGED,
		"gear": { "kind": "bow", "quality": "fine" },
		"image": "res://images/mounted_scout.png", "size": Vector2(150, 180),
		"pattern": [
			{ "self_statuses": { "dodge": 1 }, "damage": 6, "target_back": true, "label": "enemy.mounted_scout.pattern.0.label" },
			{ "damage": 8 },
			{ "damage": 6, "target_back": true },
		],
	},
	"field_captain": {
		"name": "enemy.field_captain.name", "faction": HUMAN, "tier": 4, "slot": "back", "max_hp": 28, "reach": Reach.RANGED,
		"gear": { "kind": "sword", "quality": "fine" },
		"image": "res://images/field_captain.png", "size": Vector2(150, 180),
		"pattern": [
			{ "allies_statuses": { "strength": 1 }, "label": "enemy.field_captain.pattern.0.label" },
			{ "damage": 8, "target_back": true },
			{ "allies_statuses": { "strength": 1 }, "block": 4, "label": "enemy.field_captain.pattern.2.label" },
		],
	},
	"rival_captain": {
		"name": "enemy.rival_captain.name", "faction": HUMAN, "tier": 5, "slot": "back", "max_hp": 50, "armor": 8, "reach": Reach.RANGED,
		"gear": { "quality": "rare" }, "gold_drop": [10, 20],
		"image": "res://images/rival_captain.png", "size": Vector2(160, 192),
		"pattern": [
			{ "allies_block": 8, "allies_statuses": { "strength": 1 }, "label": "enemy.rival_captain.pattern.0.label" },
			{ "damage": 15, "target_back": true },
			{ "damage": 10, "hits": 2 },
			{ "damage_all": 6, "label": "enemy.rival_captain.pattern.3.label" },
		],
	},

	"bandit_lookout": {
		"name": "enemy.bandit_lookout.name", "faction": "bandit", "tier": 1, "slot": "back", "max_hp": 10, "reach": Reach.RANGED, "no_weapon": true,
		"gold_drop": [3, 6],
		"image": "res://images/bandit_lookout.png", "size": Vector2(150, 180),
		"pattern": [
			{ "allies_statuses": { "strength": 1 }, "label": "enemy.bandit_lookout.pattern.0.label" },
			{ "damage": 3, "target_back": true },
			{ "damage": 3 },
		],
	},
	"lackey": {
		"name": "enemy.lackey.name", "faction": "bandit", "tier": 1, "slot": "front", "max_hp": 14,
		"gold_drop": [3, 6],
		"image": "res://images/lackey.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 3, "player_statuses": { "weak": 1 }, "label": "enemy.lackey.pattern.0.label" },
			{ "damage": 4 },
			{ "damage": 4 },
		],
	},
	"dog_handler": {
		"name": "enemy.dog_handler.name", "faction": "bandit", "tier": 1, "slot": "mid", "max_hp": 14, "reach": 2, "no_weapon": true,
		"gold_drop": [3, 6],
		"image": "res://images/dog_handler.png", "size": Vector2(150, 180),
		"pattern": [
			{ "call_type": "wild_dog", "label": "enemy.dog_handler.pattern.0.label" },
			{ "damage": 4 },
			{ "damage": 5 },
		],
	},
	"trapper": {

		"name": "enemy.trapper.name", "faction": "bandit", "tier": 2, "slot": "back", "max_hp": 18, "reach": Reach.RANGED, "no_weapon": true,
		"gold_drop": [3, 6],
		"image": "res://images/trapper.png", "size": Vector2(150, 180),
		"pattern": [
			{ "fatigue": 1, "damage": 3, "label": "enemy.trapper.pattern.0.label" },
			{ "damage": 5, "target_back": true },
			{ "fatigue": 1, "label": "enemy.trapper.pattern.2.label" },
		],
	},
	"poison_blade": {
		"name": "enemy.poison_blade.name", "faction": "bandit", "tier": 2, "slot": "mid", "max_hp": 20, "reach": 2, "no_weapon": true,
		"gold_drop": [3, 6],
		"image": "res://images/poison_blade.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 4, "player_statuses": { "poison": 4 } },
			{ "damage": 5 },
			{ "damage": 3, "target_back": true, "player_statuses": { "poison": 3 } },
		],
	},
	"machete": {
		"name": "enemy.machete.name", "flinch_shift": -5, "faction": "bandit", "tier": 3, "slot": "front", "max_hp": 34,
		"gear": { "kind": "axe", "quality": "fine" }, "gold_drop": [4, 8],
		"image": "res://images/machete.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 7 },
			{ "windup": true, "label": "enemy.machete.pattern.1.label" },
			{ "damage": 15, "shield_break": true, "label": "enemy.machete.pattern.2.label" },
		],
	},
	"bouncer": {
		"name": "enemy.bouncer.name", "faction": "bandit", "tier": 4, "slot": "front", "max_hp": 44, "armor": 6,
		"traits": { "sturdy": 1 },
		"gear": { "slot": "armor", "quality": "fine" }, "gold_drop": [5, 10],
		"image": "res://images/bouncer.png", "size": Vector2(155, 186),
		"pattern": [
			{ "damage": 11, "armor_shave": true, "label": "enemy.bouncer.pattern.0.label" },
			{ "neighbor_block": 10, "label": "enemy.bouncer.pattern.1.label" },
			{ "damage": 9, "block": 6 },
		],
	},
	"noble_bandit": {
		"name": "enemy.noble_bandit.name", "faction": "bandit", "tier": 5, "slot": "back", "max_hp": 50, "reach": Reach.RANGED, "no_weapon": true,
		"gold_drop": [20, 35],
		"image": "res://images/noble_bandit.png", "size": Vector2(160, 192),
		"pattern": [
			{ "tend": 12 },
			{ "damage": 12, "target_back": true },
			{ "allies_block": 8 },
			{ "damage_all": 6, "label": "enemy.noble_bandit.pattern.3.label" },
		],
	},

	"wild_dog": {
		"name": "enemy.wild_dog.name", "faction": "beast", "tier": 1, "slot": "front", "max_hp": 10,
		"traits": { "pack": 1 },
		"image": "res://images/wild_dog.png", "size": Vector2(115, 138),
		"pattern": [
			{ "damage": 3 },
			{ "damage": 2, "hits": 2 },
			{ "damage": 4 },
		],
	},
	"raven": {
		"name": "enemy.raven.name", "faction": "beast", "tier": 1, "slot": "back", "max_hp": 8, "reach": Reach.RANGED,
		"image": "res://images/raven.png", "size": Vector2(110, 132),
		"pattern": [
			{ "damage": 3, "target_back": true, "player_statuses": { "weak": 1 }, "label": "enemy.raven.pattern.0.label" },
			{ "damage": 3, "target_back": true },
			{ "block": 3, "label": "enemy.raven.pattern.2.label" },
		],
	},
	"badger": {
		"name": "enemy.badger.name", "faction": "beast", "tier": 1, "slot": "front", "max_hp": 14,

		"traits": { "sturdy": 1, "thorns": 2 },
		"image": "res://images/badger.png", "size": Vector2(120, 144),
		"pattern": [
			{ "damage": 4 },
			{ "damage": 3, "block": 4 },
			{ "damage": 5 },
		],
	},
	"lynx": {
		"name": "enemy.lynx.name", "faction": "beast", "tier": 2, "slot": "mid", "max_hp": 20, "reach": 2,
		"image": "res://images/lynx.png", "size": Vector2(125, 150),
		"pattern": [
			{ "self_statuses": { "dodge": 1 }, "damage": 5, "label": "enemy.lynx.pattern.0.label" },
			{ "damage": 3, "hits": 2 },
			{ "damage": 6, "target_back": true },
		],
	},
	"giant_toad": {

		"name": "enemy.giant_toad.name", "faction": "beast", "tier": 2, "slot": "mid", "max_hp": 26, "reach": 2,
		"image": "res://images/giant_toad.png", "size": Vector2(130, 156),
		"pattern": [
			{ "self_statuses": { "thorns": 3 }, "label": "enemy.giant_toad.pattern.0.label" },
			{ "damage": 4, "player_statuses": { "poison": 4 } },
			{ "damage": 5 },
		],
	},

	"old_raven": {
		"name": "enemy.old_raven.name", "faction": "beast", "tier": 2, "slot": "back", "max_hp": 15, "reach": Reach.RANGED,
		"image": "res://images/old_raven.png", "size": Vector2(120, 144),
		"pattern": [
			{ "damage": 4, "target_back": true, "player_statuses": { "weak": 1 }, "label": "enemy.old_raven.pattern.0.label" },
			{ "call_type": "raven", "label": "enemy.old_raven.pattern.1.label" },
			{ "damage": 5, "target_back": true },
			{ "block": 4, "label": "enemy.old_raven.pattern.3.label" },
		],
	},
	"young_bear": {
		"name": "enemy.young_bear.name", "faction": "beast", "tier": 2, "slot": "front", "max_hp": 30, "armor": 2,
		"traits": { "sturdy": 1 },
		"image": "res://images/young_bear.png", "size": Vector2(140, 168),
		"pattern": [
			{ "damage": 9, "label": "enemy.young_bear.pattern.0.label" },
			{ "damage": 4, "hits": 2 },
			{ "block": 6 },

			{ "lick": 6 },
		],
	},
	"toad_lord": {
		"name": "enemy.toad_lord.name", "faction": "beast", "tier": 3, "slot": "mid", "max_hp": 42, "reach": 2,
		"image": "res://images/toad_lord.png", "size": Vector2(155, 186),
		"pattern": [
			{ "damage_all": 3, "all_statuses": { "poison": 3 }, "label": "enemy.toad_lord.pattern.0.label" },
			{ "damage": 8, "target_back": true, "label": "enemy.toad_lord.pattern.1.label" },
			{ "self_statuses": { "thorns": 3 }, "label": "enemy.toad_lord.pattern.2.label" },
		],
	},
	"lynx_leader": {
		"name": "enemy.lynx_leader.name", "faction": "beast", "tier": 3, "slot": "mid", "max_hp": 32, "reach": 2,
		"image": "res://images/lynx_leader.png", "size": Vector2(140, 168),
		"pattern": [
			{ "self_statuses": { "dodge": 1 }, "damage": 7, "label": "enemy.lynx_leader.pattern.0.label" },
			{ "damage": 9, "target_back": true, "label": "enemy.lynx_leader.pattern.1.label" },
			{ "damage": 4, "hits": 2 },
		],
	},
	"snow_eagle": {
		"name": "enemy.snow_eagle.name", "faction": "beast", "tier": 4, "slot": "back", "max_hp": 40, "reach": Reach.RANGED,
		"image": "res://images/snow_eagle.png", "size": Vector2(145, 174),
		"pattern": [
			{ "damage": 6, "hits": 2, "target_back": true, "label": "enemy.snow_eagle.pattern.0.label" },
			{ "self_statuses": { "dodge": 1 }, "damage": 7, "target_back": true, "label": "enemy.snow_eagle.pattern.1.label" },
			{ "block": 8, "label": "enemy.snow_eagle.pattern.2.label" },
		],
	},
	"sow": {

		"name": "enemy.sow.name", "faction": "beast", "tier": 3, "slot": "front", "max_hp": 36, "armor": 3,
		"traits": { "rage": true },
		"image": "res://images/sow.png", "size": Vector2(155, 186),
		"pattern": [
			{ "damage": 8 },
			{ "call_type": "boar", "label": "enemy.sow.pattern.1.label" },
			{ "damage": 7, "knockback": true, "label": "enemy.sow.pattern.2.label" },
		],
	},
	"white_wolf": {

		"name": "enemy.white_wolf.name", "faction": "beast", "tier": 4, "slot": "mid", "max_hp": 40, "reach": 2,
		"traits": { "pack": 2, "pack_with": ["wolf", "dire_wolf"] },
		"image": "res://images/white_wolf.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 10 },
			{ "self_statuses": { "dodge": 1 }, "allies_statuses": { "strength": 1 }, "label": "enemy.white_wolf.pattern.1.label" },
			{ "damage": 7, "hits": 2, "target_back": true },
		],
	},
	"old_wolf": {
		"name": "enemy.old_wolf.name", "faction": "beast", "tier": 5, "slot": "front", "max_hp": 64, "armor": 4,
		"traits": { "sturdy": 2 },
		"image": "res://images/old_wolf.png", "size": Vector2(165, 198),
		"pattern": [
			{ "call_type": "wolf", "call_count": 2, "label": "enemy.old_wolf.pattern.0.label" },
			{ "damage_all": 8, "label": "enemy.old_wolf.pattern.1.label" },
			{ "damage": 16 },
			{ "damage": 10, "hits": 2 },
		],
	},

	"young_rower": {
		"name": "enemy.young_rower.name", "faction": "north", "tier": 1, "slot": "front", "max_hp": 14,
		"traits": { "death": { "allies_statuses": { "strength": 1 } } },
		"image": "res://images/young_rower.png", "size": Vector2(140, 168),
		"pattern": [
			{ "damage": 4 },
			{ "damage": 3, "block": 3 },
			{ "damage": 5 },
		],
	},
	"net_thrower": {

		"name": "enemy.net_thrower.name", "faction": "north", "tier": 2, "slot": "mid", "max_hp": 22, "reach": 2,
		"image": "res://images/net_thrower.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 3, "player_statuses": { "weak": 2 }, "label": "enemy.net_thrower.pattern.0.label" },
			{ "damage": 6 },
			{ "damage": 4, "player_statuses": { "frail": 1 } },
		],
	},

	"goblin_firestarter": {
		"name": "enemy.goblin_firestarter.name", "faction": "greenskin", "tier": 1, "slot": "back", "max_hp": 10, "reach": Reach.RANGED, "no_weapon": true,
		"image": "res://images/goblin_firestarter.png", "size": Vector2(125, 150),
		"pattern": [
			{ "damage_all": 2, "label": "enemy.goblin_firestarter.pattern.0.label" },
			{ "damage": 4, "target_back": true },
			{ "block": 3 },
		],
	},
	"young_orc": {
		"name": "enemy.young_orc.name", "faction": "greenskin", "tier": 2, "slot": "front", "max_hp": 26,
		"traits": { "rage": true },
		"gear": { "slot": "armor", "quality": "common" },
		"image": "res://images/young_orc.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 6 },
			{ "damage": 5, "block": 4 },
			{ "damage": 7 },
		],
	},

	"grave_dog": {
		"name": "enemy.grave_dog.name", "faction": "undead", "tier": 1, "slot": "front", "max_hp": 10,
		"traits": { "pack": 1, "rise": true },
		"image": "res://images/grave_dog.png", "size": Vector2(115, 138),
		"pattern": [
			{ "damage": 3 },
			{ "damage": 2, "hits": 2 },
			{ "damage": 4 },
		],
	},
	"hanged_ghost": {
		"name": "enemy.hanged_ghost.name", "faction": "undead", "tier": 2, "slot": "back", "max_hp": 16, "reach": Reach.RANGED, "no_weapon": true,
		"image": "res://images/hanged_ghost.png", "size": Vector2(150, 180),
		"pattern": [
			{ "fatigue": 1, "label": "enemy.hanged_ghost.pattern.0.label" },
			{ "damage": 4, "target_back": true },
			{ "fatigue": 1, "player_statuses": { "weak": 1 } },
		],
	},

	"singer_girl": {
		"name": "enemy.singer_girl.name", "faction": "cult", "tier": 1, "slot": "back", "max_hp": 10, "reach": Reach.RANGED, "no_weapon": true,
		"image": "res://images/singer_girl.png", "size": Vector2(140, 168),
		"pattern": [
			{ "heal_ally": 5, "label": "enemy.singer_girl.pattern.0.label" },
			{ "damage": 3, "target_back": true },
			{ "heal_ally": 5, "label": "enemy.singer_girl.pattern.2.label" },
		],
	},
	"offering_bearer": {
		"name": "enemy.offering_bearer.name", "faction": "cult", "tier": 2, "slot": "mid", "max_hp": 22, "reach": 2,
		"traits": { "death": { "allies_statuses": { "strength": 2 } } },
		"image": "res://images/offering_bearer.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 5 },
			{ "block": 6 },
			{ "damage": 6 },
		],
	},


	"quest_hostage": {
		"name": "enemy.quest_hostage.name", "faction": "quest", "tier": 0, "slot": "mid", "max_hp": 20, "no_weapon": true, "special": true,
		"image": "res://images/quest_hostage.png", "size": Vector2(140, 168),
		"pattern": [
			{ "label": "enemy.quest_hostage.pattern.0.label" },
		],
	},

	"quest_pursuer": {
		"name": "enemy.quest_pursuer.name", "faction": "quest", "tier": 0, "slot": "mid", "max_hp": 30, "reach": 2, "no_weapon": true, "special": true,
		"image": "res://images/rg_assassin.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 9, "target_back": true, "label": "enemy.quest_pursuer.pattern.0.label" },
			{ "damage": 5, "hits": 2 },
			{ "block": 8, "label": "enemy.quest_pursuer.pattern.2.label" },
		],
	},


	"egg_thief": {
		"name": "enemy.egg_thief.name", "faction": "quest", "tier": 0, "slot": "back", "max_hp": 16, "no_weapon": true, "special": true,
		"image": "res://images/egg_thief.png", "size": Vector2(150, 180),
		"pattern": [
			{ "label": "enemy.egg_thief.pattern.0.label" },
			{ "label": "enemy.egg_thief.pattern.1.label" },
		],
	},
	"egg_drake": {
		"name": "enemy.egg_drake.name", "faction": "quest", "tier": 0, "slot": "back", "max_hp": 20, "no_weapon": true, "special": true,
		"image": "res://images/egg_drake.png", "size": Vector2(150, 180),
		"pattern": [
			{ "label": "enemy.egg_thief.pattern.0.label" },
			{ "label": "enemy.egg_thief.pattern.1.label" },
		],
	},

	"duel_gottfried": {
		"name": "enemy.duel_gottfried.name", "faction": "quest", "tier": 0, "slot": "front", "max_hp": 60, "armor": 10, "no_weapon": true, "special": true,
		"image": "res://images/notable_gottfried.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 14, "block": 8 },
			{ "damage": 9, "hits": 2, "label": "enemy.duel_gottfried.pattern.1.label" },
			{ "block": 12, "self_statuses": { "strength": 2 }, "label": "enemy.duel_gottfried.pattern.2.label" },
			{ "damage": 20, "label": "enemy.duel_gottfried.pattern.3.label" },
		],
	},

	"duel_roderich": {
		"name": "enemy.duel_roderich.name", "faction": "quest", "tier": 0, "slot": "front", "max_hp": 64, "armor": 8, "no_weapon": true, "special": true,
		"image": "res://images/duel_roderich.png", "size": Vector2(160, 192),
		"pattern": [
			{ "damage": 16 },
			{ "block": 14, "label": "enemy.duel_roderich.pattern.1.label" },
			{ "damage": 8, "hits": 2, "label": "enemy.duel_roderich.pattern.2.label" },
			{ "damage": 22, "label": "enemy.duel_roderich.pattern.3.label" },
		],
	},


	"bw_golden_corpse": {
		"name": "enemy.bw_golden_corpse.name", "faction": "undead", "tier": 0, "slot": "mid", "max_hp": 44, "armor": 18, "reach": 2, "plain_hp": true, "no_weapon": true, "special": true,
		"image": "res://images/bw_golden_corpse.png", "size": Vector2(165, 198),
		"pattern": [
			{ "allies_block": 8, "label": "enemy.bw_golden_corpse.pattern.0.label" },
			{ "damage": 14, "armor_break": true, "label": "enemy.bw_golden_corpse.pattern.1.label" },
			{ "damage_all": 4, "all_statuses": { "weak": 1 }, "label": "enemy.bw_golden_corpse.pattern.2.label" },
		],
	},
	"bw_martyr": {
		"name": "enemy.bw_martyr.name", "faction": "undead", "tier": 0, "slot": "front", "max_hp": 24, "armor": 4, "plain_hp": true, "no_weapon": true, "special": true, "martyr": true,
		"image": "res://images/bw_martyr.png", "size": Vector2(150, 180),
		"pattern": [
			{ "damage": 8 },
			{ "damage": 5, "hits": 2, "label": "enemy.bw_martyr.pattern.1.label" },
		],
	},

	"ru_gatekeeper": {
		"name": "enemy.ru_gatekeeper.name", "faction": "ruin", "tier": 0, "slot": "mid", "max_hp": 50, "armor": 26, "reach": 2, "plain_hp": true, "no_weapon": true, "special": true,
		"image": "res://images/ru_gatekeeper.png", "size": Vector2(175, 210),
		"pattern": [
			{ "damage": 12 },
			{ "windup": true, "block": 10, "label": "enemy.ru_gatekeeper.pattern.1.label" },
			{ "damage_all": 11, "label": "enemy.ru_gatekeeper.pattern.2.label" },
		],
	},
	"ru_stone_sentry": {
		"name": "enemy.ru_stone_sentry.name", "faction": "ruin", "tier": 0, "slot": "front", "max_hp": 30, "armor": 14, "plain_hp": true, "no_weapon": true, "special": true,
		"traits": { "sturdy": 4 },
		"image": "res://images/ru_stone_sentry.png", "size": Vector2(155, 186),
		"pattern": [
			{ "damage": 9 },
			{ "damage": 7, "shield_break": true, "label": "enemy.ru_stone_sentry.pattern.1.label" },
		],
	},
	"ru_gear_ballista": {
		"name": "enemy.ru_gear_ballista.name", "faction": "ruin", "tier": 0, "slot": "back", "max_hp": 26, "armor": 8, "reach": Reach.RANGED, "plain_hp": true, "no_weapon": true, "special": true,
		"immovable": true,
		"image": "res://images/ru_gear_ballista.png", "size": Vector2(155, 150),
		"pattern": [
			{ "damage_all": 5, "label": "enemy.ru_gear_ballista.pattern.0.label" },
			{ "damage": 10, "target_back": true, "label": "enemy.ru_gear_ballista.pattern.1.label" },
		],
	},
}


const ADDED_111:= ["conscript", "slinger", "porter", "messenger", "squire", "mounted_scout", "field_captain", "rival_captain",
	"bandit_lookout", "lackey", "dog_handler", "trapper", "poison_blade", "machete", "bouncer", "noble_bandit",
	"wild_dog", "raven", "badger", "lynx", "giant_toad", "sow", "white_wolf", "old_wolf",
	"young_rower", "net_thrower", "goblin_firestarter", "young_orc", "grave_dog", "hanged_ghost", "singer_girl", "offering_bearer"]

const HUMAN_EXTRAS:= {
	1: { "front": "conscript", "mid": "porter", "back": "slinger" },
	2: { "mid": "squire", "back": "messenger" },
	3: { "back": "mounted_scout" },
	4: { "back": "field_captain" },
	5: { "back": "rival_captain" },
}





const GUARD_BREAKS:= { "shield_break": "enemy.guard_break.shield_break", "armor_break": "enemy.guard_break.armor_break", "armor_shave": "enemy.guard_break.armor_shave", "phase": "enemy.guard_break.phase" }

const BREAK_MULTIPLIER:= 1.5

const ARMOR_BREAK_MULTIPLIER:= 1.5

const SHAVE_PERCENT:= 30



static func shave_amount(action: Dictionary) -> int:
	return maxi(roundi(int(action.get("damage", 0)) * SHAVE_PERCENT / 100.0), 1)



static func guard_break_of(action: Dictionary) -> String:
	for key in GUARD_BREAKS:
		if action.get(key, false):
			return key
	return ""



static func guard_breaks_in(pattern: Array) -> Array:
	var found:= []
	for action: Dictionary in pattern:
		var key:= guard_break_of(action)
		if key != "" and key not in found:
			found.append(key)
	return found



static func one_guard_break(pattern: Array) -> Array:
	var kept:= ""
	var fixed:= []
	for action: Dictionary in pattern:
		var copy:= action.duplicate(true)
		for key in GUARD_BREAKS:
			if copy.get(key, false):
				if kept == "":
					kept = key
				elif key != kept:
					copy.erase(key)
		fixed.append(copy)
	return fixed



static func with_shield_split(pattern: Array) -> Array:
	if not guard_breaks_in(pattern).is_empty():
		return pattern
	var best:= -1
	for i in pattern.size():
		var action: Dictionary = pattern[i]
		if action.has("damage") and not action.has("repair") and (best < 0 or int(action["damage"]) * int(action.get("hits", 1)) > int(pattern[best]["damage"]) * int(pattern[best].get("hits", 1))):
			best = i
	if best < 0:
		return pattern
	var copy:= pattern.map(func(action): return action.duplicate(true))
	copy[best]["shield_break"] = true
	return copy





static func with_shield_split_all(pattern: Array) -> Array:
	if not guard_breaks_in(pattern).is_empty():
		return pattern
	var copy: Array = pattern.map(func(action): return action.duplicate(true))
	for action: Dictionary in copy:

		if action.has("damage") or action.has("damage_all"):
			action["shield_break"] = true
	return copy



static func breaks_guard(type_id: String) -> bool:
	return not guard_breaks_in(TYPES.get(type_id, {}).get("pattern", [])).is_empty()







static var daze_enabled:= true

const DAZE_BOSSES:= ["kg_marshal", "sp_head", "sp_core"]




static func with_daze(type_id: String, pattern: Array) -> Array:
	var copy: Array = pattern.map(func(action): return action.duplicate(true))
	if not daze_enabled:
		for action: Dictionary in copy:
			action.erase("daze")
		return copy
	for i in copy.size():
		if copy[i].get("windup", false) and copy.size() > 1:
			var next: Dictionary = copy[(i + 1) % copy.size()]
			if next.has("damage") and not next.get("windup", false):
				next["daze"] = true
	if type_id in DAZE_BOSSES or type_id in boss_leaders():
		copy = daze_strongest(copy)
	return copy




static func daze_strongest(pattern: Array) -> Array:
	if not daze_enabled or pattern.any(func(action): return action.get("daze", false)):
		return pattern
	var best:= -1
	for i in pattern.size():
		var action: Dictionary = pattern[i]
		if action.has("damage") and not action.has("repair") and (best < 0 or int(action["damage"]) * int(action.get("hits", 1)) > int(pattern[best]["damage"]) * int(pattern[best].get("hits", 1))):
			best = i
	if best < 0:
		return pattern
	var copy: Array = pattern.map(func(action): return action.duplicate(true))
	copy[best]["daze"] = true

	copy[best]["crown_daze"] = true
	return copy



static func dazes_in(pattern: Array) -> bool:
	return pattern.any(func(action): return action.get("daze", false) and action.has("damage"))






static func describe_action(
		action: Dictionary, damage: int = -1, reach: int = 1, target_name: String = "") -> PackedStringArray:
	var lines: PackedStringArray = []
	var reach_note:= L.t("enemy.act.reach_note", { "reach": Reach.label(reach) }) if Reach.label(reach) != "" else ""
	if action.get("flee", false):
		lines.append(L.t("enemy.act.flee"))

	if action.get("watching", false):
		lines.append(L.t("enemy.act.watching"))
	if action.get("breath", false):
		lines.append(L.t("enemy.act.breath"))
	if action.get("windup", false):
		lines.append(L.t("enemy.act.windup"))
	if action.get("wait", false):
		lines.append(L.t("enemy.act.wait"))
	if action.has("repair"):
		lines.append(L.t("enemy.act.repair", { "n": action["repair"] }))
	if action.has("self_damage"):
		lines.append(L.t("enemy.act.self_damage", { "n": action["self_damage"] }))
	if action.has("damage"):
		var amount: int = damage if damage >= 0 else action["damage"]

		var times:= " × %d" % action["hits"] if action.get("hits", 1) > 1 else ""
		lines.append(L.t("enemy.act.attack", { "n": amount, "times": times, "reach": reach_note }))

		if action.get("armor_break", false):
			lines.append(L.t("enemy.act.armor_break"))
		if action.get("phase", false):
			lines.append(L.t("enemy.act.phase"))

		if action.get("shield_break", false):
			lines.append(L.t("enemy.act.shield_break"))
		if action.get("armor_shave", false):
			lines.append(L.t("enemy.act.armor_shave", { "n": shave_amount(action) }))
		if action.has("steal"):
			lines.append(L.t("enemy.act.steal", { "n": action["steal"] }))
		if action.has("interest"):
			lines.append(L.t("albrecht.act.interest", { "n": action["interest"] }))
		if action.get("knockback", false):
			lines.append(L.t("enemy.act.knockback"))
		if action.get("sweep", false):
			lines.append(L.t("enemy.act.sweep"))

		if action.get("daze", false):
			lines.append(L.t("enemy.act.daze"))
		if action.get("target_back", false):
			lines.append(L.t("enemy.act.target_back"))

		if spread_kind(action) != "":
			lines.append(L.t("empire.act.spread", { "aim": spread_word(action) }))

		reach_note = ""
	if action.has("damage_all"):
		lines.append(L.t("enemy.act.damage_all", { "n": action["damage_all"] }) + (" × %d" % int(action["all_hits"]) if int(action.get("all_hits", 1)) > 1 else ""))

		if action.get("shield_break", false) and not action.has("damage"):
			lines.append(L.t("enemy.act.shield_break"))

	if action.get("push_front", false):
		lines.append(L.t("empire.act.push_front"))
	if action.has("allies_armor"):
		lines.append(L.t("empire.act.allies_armor", { "n": action["allies_armor"] }))
	if action.has("ally_armor"):
		lines.append(L.t("empire.act.ally_armor", { "n": action["ally_armor"] }))
	if action.get("command_all", false):
		lines.append(L.t("empire.act.command_all"))
	if action.has("block"):
		lines.append(L.t("enemy.act.block", { "n": action["block"] }))
	if action.has("allies_block"):
		lines.append(L.t("enemy.act.allies_block", { "n": action["allies_block"] }))
	for id in action.get("player_statuses", {}):
		lines.append(L.t("enemy.act.player_status", { "status": Status.display_name(id), "n": action["player_statuses"][id], "reach": reach_note }))
		reach_note = ""
	for id in action.get("all_statuses", {}):
		lines.append(L.t("enemy.act.all_status", { "status": Status.display_name(id), "n": action["all_statuses"][id] }))
	for id in action.get("self_statuses", {}):
		lines.append(L.t("enemy.act.self_status", { "status": Status.display_name(id), "n": action["self_statuses"][id] }))
	for id in action.get("allies_statuses", {}):
		lines.append(L.t("enemy.act.allies_status", { "status": Status.display_name(id), "n": action["allies_statuses"][id] }))
	if action.get("revive", false):
		lines.append(L.t("enemy.act.revive"))
	if action.get("call", false):
		lines.append(L.t("enemy.act.call"))

	if action.has("call_type"):
		lines.append(L.t("enemy.act.call_type", { "name": type_name(action["call_type"], L.t("enemy.act.ally")), "times": " ×%d" % action["call_count"] if action.get("call_count", 1) > 1 else "" }))
	if action.has("heal_ally"):
		lines.append(L.t("enemy.act.heal_ally", { "n": action["heal_ally"] }))

	if action.has("tend"):
		lines.append(L.t("enemy.act.tend", { "n": action["tend"] }))
	if action.get("purge", false):
		lines.append(L.t("enemy.act.purge"))
	if action.has("lick"):
		lines.append(L.t("enemy.act.lick", { "n": action["lick"], "cut": LICK_POISON_CUT }))
	if action.has("fatigue"):
		lines.append(L.t("enemy.act.fatigue", { "n": action["fatigue"] }))
	if action.has("neighbor_block"):
		lines.append(L.t("enemy.act.neighbor_block", { "n": action["neighbor_block"] }))
	if action.get("command", false):
		lines.append(L.t("enemy.act.command"))

	if action.has("provoke"):
		lines.append(L.t("enemy.act.provoke_all" if action["provoke"] == "all" else "enemy.act.provoke"))

	if action.get("snipe", false):
		lines.append(L.t("enemy.act.snipe"))
	if action.get("shake", false):
		lines.append(L.t("enemy.act.shake"))
	if action.get("break_line", false):
		lines.append(L.t("enemy.act.break_line"))
	if action.has("molt"):
		lines.append(L.t("enemy.act.molt", { "n": action["molt"] }))
	if action.has("label"):
		lines.append(L.t("enemy.act.label", { "label": action_label(action) }))
	if target_name != "" and targets_merc(action):
		lines.append(L.t("enemy.act.target", { "name": target_name }))
	return lines



static func action_label(action: Dictionary) -> String:
	var label:= String(action.get("label", ""))
	return L.t(label) if L.has(label) else label



static func type_name(type_id: String, fallback: String = "") -> String:
	return L.t(TYPES[type_id]["name"]) if TYPES.has(type_id) else fallback



static func faction_name(faction: String, fallback: String = "") -> String:
	return L.t(FACTION_NAMES[faction]) if FACTION_NAMES.has(faction) else fallback





const FRONT_BLOCK:= { 1: 10, 2: 12, 3: 15, 4: 20, 5: 25 }

const MINION_FRONT_TIER:= [2, 4, 5, 5]
const MINION_FRONT_PERCENT:= 150






static func guarded_pattern(type_id: String, pattern: Array) -> Array:



	var guarded:= _front_guard(type_id, with_cover(type_id, with_daze(type_id, with_windup(type_id, shaped_pattern(type_id, pattern)))))
	if not Enemy.power_enabled or not spaces_blocks(type_id):
		return guarded
	return spaced_blocks(guarded)





const BLOCK_KEEPERS:= ["plate_knight", "rusted_armor", "resin_boar", "bone_heap", "bouncer", "kg_footman"]

const BLOCK_GAP:= 3



static func spaces_blocks(type_id: String) -> bool:
	var type: Dictionary = TYPES.get(type_id, {})

	if type.is_empty() or type_id in BLOCK_KEEPERS or type["faction"] in ["serpent", "mirror", EMPIRE] or type_id in boss_leaders():
		return false

	if type_id == "albrecht":
		return false

	if type["tier"] <= 0 and slot_of(type_id) == "front":
		return false
	return true



static func keeps_blocking(type_id: String) -> bool:
	var type: Dictionary = TYPES.get(type_id, {})
	if type.is_empty() or not pattern_blocks(type["pattern"]):
		return false
	return type_id in BLOCK_KEEPERS or (type["tier"] <= 0 and slot_of(type_id) == "front")



static func pattern_blocks(pattern: Array) -> bool:
	return pattern.any(func(action): return int(action.get("block", 0)) > 0)



static func _block_only(action: Dictionary) -> bool:
	for key in action:
		if key not in ["block", "label"]:
			return false
	return true





static func spaced_blocks(pattern: Array) -> Array:
	if pattern.is_empty() or not pattern_blocks(pattern):
		return pattern



	var has_guard: bool = pattern.any(func(action): return _block_only(action) and int(action.get("block", 0)) > 0)
	var biggest:= 0
	var split: Array = []
	for action: Dictionary in pattern:
		var copy: Dictionary = action.duplicate(true)
		if int(copy.get("block", 0)) > 0 and not _block_only(copy) and (copy.has("damage") or copy.has("damage_all") or has_guard):
			biggest = maxi(biggest, int(copy["block"]))
			copy.erase("block")
		split.append(copy)
	if not has_guard and biggest > 0:
		split.append({ "block": biggest })
	pattern = split

	var filler:= {}
	for want_damage in [true, false]:
		for action: Dictionary in pattern:
			if filler.is_empty() and not action.get("windup", false) and action.has("damage") == want_damage and not _block_only(action):
				filler = action.duplicate(true)
				filler.erase("block")
	if filler.size() == 1 and filler.has("label"):
		filler = {}
	var out: Array = []
	var last:= -BLOCK_GAP

	var rounds:= BLOCK_GAP if pattern.size() < BLOCK_GAP * 2 else 1
	for round_index in rounds:
		for source: Dictionary in pattern:
			var action:= source.duplicate(true)
			if int(action.get("block", 0)) > 0 and out.size() - last < BLOCK_GAP:
				if _block_only(action) and not filler.is_empty():
					while out.size() - last < BLOCK_GAP and not (not out.is_empty() and out[-1].get("windup", false)):
						out.append(filler.duplicate(true))
				else:
					action.erase("block")
					if action.is_empty() or (action.size() == 1 and action.has("label")):
						action = filler.duplicate(true) if not filler.is_empty() else source.duplicate(true)
			if int(action.get("block", 0)) > 0:
				last = out.size()
			out.append(action)

	var first:= -1
	for i in out.size():
		if int(out[i].get("block", 0)) > 0:
			first = i
			break
	if first >= 0 and last >= 0 and out.size() - last + first < BLOCK_GAP and not filler.is_empty():
		while out.size() - last + first < BLOCK_GAP:
			out.append(filler.duplicate(true))

	if rounds > 1:
		var one:= out.size() / rounds
		if out.size() % rounds == 0 and _blocks_ok(out.slice(0, one)) and out.slice(0, one) == out.slice(one, one * 2):
			return out.slice(0, one)
	return out



static func _blocks_ok(pattern: Array) -> bool:
	var marks: Array = []
	for i in pattern.size():
		if int(pattern[i].get("block", 0)) > 0:
			marks.append(i)
	if marks.size() <= 1:
		return marks.is_empty() or pattern.size() >= BLOCK_GAP
	for k in marks.size():
		var gap: int = (marks[(k + 1) % marks.size()] - marks[k] + pattern.size()) % pattern.size()
		if gap < BLOCK_GAP:
			return false
	return true


static func _front_guard(type_id: String, pattern: Array) -> Array:
	var type: Dictionary = TYPES.get(type_id, {})
	if not Enemy.power_enabled or type.is_empty() or slot_of(type_id) != "front" or type["faction"] in ["serpent", "mirror", EMPIRE] \
		or type_id in boss_leaders():
		return pattern
	var tier: int = type["tier"]
	var target: int = FRONT_BLOCK[clampi(tier, 1, 5)]
	if tier <= 0:
		target = FRONT_BLOCK[MINION_FRONT_TIER[clampi(Run.act, 0, MINION_FRONT_TIER.size() - 1)]] * MINION_FRONT_PERCENT / 100
	var base: int = maxi(ceili(target / float(Enemy.power_for(tier, false)[0]) - 0.001), 1)
	var guarded: Array = pattern.map(func(action): return action.duplicate(true))
	var needed: int = (guarded.size() + 1) / 2


	if spaces_blocks(type_id):
		var guards:= []
		for i in guarded.size():
			if _block_only(guarded[i]):
				guards.append(i)
		if not guards.is_empty():
			for i in guards:
				guarded[i]["block"] = maxi(int(guarded[i]["block"]), base)
			return guarded

		guarded.append({ "block": base })
		return guarded

	var picks: Array = []
	for want_block in [true, false]:
		for i in guarded.size():
			if picks.size() < needed and guarded[i].has("damage") and guarded[i].has("block") == want_block and i not in picks:
				picks.append(i)
	for i in picks:
		guarded[i]["block"] = maxi(int(guarded[i].get("block", 0)), base)
	return guarded



static func boss_leaders() -> Array:
	var ids:= []
	for calamity_id in Calamities.CALAMITIES:
		for kind in ["van", "mid", "final"]:
			var fight: Dictionary = Calamities.CALAMITIES[calamity_id].get(kind, {})
			if fight.has("encounter"):
				ids.append(fight["encounter"][fight["leader"]])
	return ids



static func reaches_around(type_id: String) -> bool:
	return TYPES.get(type_id, {}).get("pattern", []).any(func(action): return action.get("target_back", false) or action.has("damage_all"))



static func targets_merc(action: Dictionary) -> bool:
	return action.has("damage") or not action.get("player_statuses", {}).is_empty()



static func spread_kind(action: Dictionary) -> String:
	if not action.has("damage"):
		return ""
	if int(action.get("front_n", 0)) > 0:
		return "front"
	if int(action.get("back_n", 0)) > 0:
		return "back"
	if action.get("scatter", false):
		return "scatter"
	return ""



static func spread_word(action: Dictionary) -> String:
	match spread_kind(action):
		"front":
			return L.t("empire.aim.front", { "n": int(action["front_n"]) })
		"back":
			return L.t("empire.aim.back", { "n": int(action["back_n"]) })
		"scatter":
			return L.t("empire.aim.scatter")
	return ""



static func spread_group(action: Dictionary, living: Array) -> Array:
	match spread_kind(action):
		"front":
			return living.slice(0, int(action["front_n"]))
		"back":
			return living.slice(maxi(living.size() - int(action["back_n"]), 0))
	return []



static func statuses_in_pattern(pattern: Array) -> Array:
	var ids:= []
	for action in pattern:
		for key in ["player_statuses", "all_statuses", "self_statuses", "allies_statuses"]:
			for id in action.get(key, {}):
				if id not in ids:
					ids.append(id)

		if action.get("daze", false) and "daze" not in ids:
			ids.append("daze")
	return ids




static func listed(type_id: String) -> bool:
	# 戦役の敵は、戦役が遊べるようになるまで図鑑に出さない
	if TYPES[type_id].get("campaign", false):
		return false
	if TYPES[type_id]["faction"] in UNLISTED_FACTIONS:
		return false

	if TYPES[type_id]["faction"] == "serpent" and not Records.serpent_met():
		return false
	return TYPES[type_id]["faction"] not in TRUE_FACTIONS or Records.serpent_open()


static func mixes_factions(encounter: Array) -> bool:
	var factions:= {}
	for type_id in encounter:

		if TYPES[type_id]["faction"] == "quest":
			continue
		factions[TYPES[type_id]["faction"]] = true
	return factions.size() > 1





const PROVOKE_NEAR_TYPES:= ["shieldbearer", "shield_warrior", "man_at_arms", "huscarl", "rusted_armor", "altar_guard", "barrow_warrior", "scrap_orc", "bison"]

const PROVOKE_ALL_TYPES:= ["knight", "troll", "bone_heap"]

const HIDE_TYPES:= ["ranger", "archer", "crossbowman", "poacher", "skeleton_archer", "trapper"]
const DODGE_TYPES:= ["marksman", "axe_thrower", "goblin_archer"]

const COVER_DODGE:= 1

static var cover_enabled:= true



static func cover_action(type_id: String) -> Dictionary:
	if int(TYPES.get(type_id, {}).get("tier", 0)) < 2:
		return {}
	if type_id in PROVOKE_ALL_TYPES:
		return { "provoke": "all" }
	if type_id in PROVOKE_NEAR_TYPES:
		return { "provoke": "near" }
	if type_id in HIDE_TYPES:
		return { "self_statuses": { "hide": 1 } }
	if type_id in DODGE_TYPES:
		return { "self_statuses": { "dodge": COVER_DODGE } }
	return {}




static func with_cover(type_id: String, pattern: Array) -> Array:
	var extra:= cover_action(type_id)
	if extra.is_empty() or not cover_enabled or not Enemy.power_enabled or pattern.is_empty() \
		or pattern.any(func(action): return action.get("windup", false) or action.has("provoke")):
		return pattern
	var copy: Array = pattern.map(func(action): return action.duplicate(true))
	while copy.size() < 2:
		copy.append(copy[0].duplicate(true))
	copy.insert(1, extra.duplicate(true))
	return copy




const FRONT_STURDY_BY_TIER:= [0, 0, 1, 1, 2, 2]

const FRONT_STURDY_SKIP:= ["brigand", "machete"]




static func front_sturdy(type_id: String) -> int:

	if not TYPES.has(type_id) or not Enemy.power_enabled:
		return 0
	var type: Dictionary = TYPES[type_id]
	var tier: int = type.get("tier", 0)
	if tier <= 0 or type.get("traits", {}).get("sturdy", 0) > 0 or slot_of(type_id) != "front" or type_id in FRONT_STURDY_SKIP:
		return 0
	if type.get("faction", "") in TRUE_FACTIONS or type.get("faction", "") == "mirror":
		return 0
	for action: Dictionary in type["pattern"]:
		if action.get("self_statuses", {}).has("dodge") or action.get("self_statuses", {}).has("hide"):
			return 0
	return FRONT_STURDY_BY_TIER[clampi(tier, 0, FRONT_STURDY_BY_TIER.size() - 1)]



# 毒への備え（敵）：
# - poison_resist: 受ける毒を n% 減らす（毒に強い）
# - guard_cleanse: 守る行動（ブロック）のときに、自分の毒を n% 消す（100 で全部）
const POISON_GUARD:= {
	# 毒に強い（皮の厚い獣・毒を持つ獣・大柄な緑肌・北の大男・毒使い）
	"giant_spider": { "poison_resist": 50 }, "giant_toad": { "poison_resist": 50 }, "toad_lord": { "poison_resist": 50 },
	"bear": { "poison_resist": 50 }, "man_eater": { "poison_resist": 50 }, "resin_boar": { "poison_resist": 50 }, "bison": { "poison_resist": 50 },
	"orc": { "poison_resist": 50 }, "scrap_orc": { "poison_resist": 50 }, "maul_orc": { "poison_resist": 50 }, "orc_crusher": { "poison_resist": 50 }, "troll": { "poison_resist": 50 },
	"bearskin": { "poison_resist": 50 }, "huscarl": { "poison_resist": 50 }, "jarl": { "poison_resist": 50 },
	"poison_blade": { "poison_resist": 50 }, "poacher": { "poison_resist": 50 }, "herb_woman": { "poison_resist": 50 },
	# 守りながら毒を半分抜く（盾を持つ兵）
	"shieldbearer": { "guard_cleanse": 50 }, "man_at_arms": { "guard_cleanse": 50 }, "halberdier": { "guard_cleanse": 50 },
	"shield_warrior": { "guard_cleanse": 50 }, "brigand": { "guard_cleanse": 50 }, "bouncer": { "guard_cleanse": 50 },
	"bb_soldier": { "guard_cleanse": 50 }, "kg_footman": { "guard_cleanse": 50 }, "squire": { "guard_cleanse": 50 },
	# 守りながら毒を全部抜く（手当ての心得のある騎士・古参）
	"knight": { "guard_cleanse": 100 }, "guard": { "guard_cleanse": 100 }, "field_captain": { "guard_cleanse": 100 },
	"kg_knight": { "guard_cleanse": 100 }, "im_knight": { "guard_cleanse": 100 }, "robber_knight": { "guard_cleanse": 100 }, "bb_veteran": { "guard_cleanse": 100 },
}


# 単体攻撃が生きる敵：殻（弱い一撃は 25% しか通らない。強い一撃で割れる）と散り身（範囲・巻き込みは半分）
const SINGLE_GIMMICKS:= {
	"badger": { "shell": 7 }, "rotting_corpse": { "shell": 8 },
	"giant_toad": { "shell": 12 }, "young_bear": { "shell": 12 }, "skeleton": { "shell": 12 },
	"bison": { "shell": 16 }, "toad_lord": { "shell": 16 }, "sow": { "shell": 16 }, "great_stag": { "shell": 16 },
	"bone_heap": { "shell": 20 }, "bear": { "shell": 20 }, "maul_orc": { "shell": 20 },
	"troll": { "shell": 24 },
	"raven": { "scatter": true }, "wild_dog": { "scatter": true }, "wolf": { "scatter": true }, "grave_dog": { "scatter": true },
	"slinger": { "scatter": true }, "bandit_lookout": { "scatter": true },
	"old_raven": { "scatter": true }, "lynx": { "scatter": true }, "thief": { "scatter": true }, "messenger": { "scatter": true },
	"net_thrower": { "scatter": true },
	"lynx_leader": { "scatter": true }, "dire_wolf": { "scatter": true }, "poacher": { "scatter": true },
	"white_wolf": { "scatter": true },
}


static func traits_of(type_id: String) -> Dictionary:
	var traits: Dictionary = TYPES.get(type_id, {}).get("traits", {})
	var extra:= front_sturdy(type_id)
	if extra <= 0 and not POISON_GUARD.has(type_id) and not SINGLE_GIMMICKS.has(type_id):
		return traits
	traits = traits.duplicate()
	traits.merge(SINGLE_GIMMICKS.get(type_id, {}))
	if extra > 0:
		traits["sturdy"] = extra
	traits.merge(POISON_GUARD.get(type_id, {}))
	return traits


static func slot_of(type_id: String) -> String:
	var type: Dictionary = TYPES[type_id]
	if type.has("slot"):
		return type["slot"]
	var reach: int = type.get("reach", 1)
	return "back" if reach >= Reach.RANGED else ("mid" if reach >= 2 else "front")



static func faction_pool(faction: String) -> Array:
	var ids:= []
	for id in TYPES:
		if TYPES[id]["faction"] == faction and TYPES[id]["tier"] >= 1:
			ids.append(id)
	return ids




const DOUBLE_ACT_LINE:= "enemy.double_act_line"


static func double_act_line(type_id: String) -> String:
	return L.t(DOUBLE_ACT_LINE) if TYPES.get(type_id, {}).get("double_act", false) else ""


const IMMOVABLE_LINE:= "enemy.immovable_line"
static func immovable_line(type_id: String) -> String:
	return L.t(IMMOVABLE_LINE) if TYPES.get(type_id, {}).get("immovable", false) else ""



const LICK_POISON_CUT:= 3
const SPIT_POISON_AT:= 6
const SPIT_POISON_TIMES:= 2




static func describe_traits(traits: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	if traits.get("sturdy", 0) > 0:
		lines.append(L.t("enemy.trait.sturdy", { "n": traits["sturdy"] }))
	if traits.has("pack"):
		lines.append(L.t("enemy.trait.pack", { "n": traits["pack"] }))
	if traits.get("rise", false):
		lines.append(L.t("enemy.trait.rise"))
	if traits.has("regen"):
		lines.append(L.t("enemy.trait.regen", { "n": traits["regen"] }))
	if traits.get("rage", false):
		lines.append(L.t("enemy.trait.rage"))
	if traits.has("death"):
		var parts: PackedStringArray = []
		for id in traits["death"].get("all_statuses", {}):
			parts.append(L.t("enemy.trait.death_all", { "status": Status.display_name(id), "n": traits["death"]["all_statuses"][id] }))
		for id in traits["death"].get("allies_statuses", {}):
			parts.append(L.t("enemy.trait.death_allies", { "status": Status.display_name(id), "n": traits["death"]["allies_statuses"][id] }))
		lines.append(L.t("enemy.trait.death", { "parts": L.t("enemy.sep.list").join(parts) }))
	if traits.get("coward", false):
		lines.append(L.t("enemy.trait.coward"))
	if traits.get("drain", false):
		lines.append(L.t("enemy.trait.drain"))
	if traits.get("hollow", false):
		lines.append(L.t("enemy.trait.hollow"))
	if traits.has("bare_rage"):
		lines.append(L.t("enemy.trait.bare_rage", { "n": traits["bare_rage"] }))

	if traits.has("purge_at"):
		lines.append(L.t("enemy.trait.purge_at", { "n": traits["purge_at"] }))
	if traits.get("spit_poison", false):
		lines.append(L.t("enemy.trait.spit_poison", { "n": SPIT_POISON_AT, "times": SPIT_POISON_TIMES }))

	if int(traits.get("thorns", 0)) > 0:
		lines.append(L.t("enemy.trait.thorns", { "n": traits["thorns"] }))

	if traits.get("veteran", false):
		lines.append(L.t("empire.trait.veteran"))
	if int(traits.get("riposte", 0)) > 0:
		lines.append(L.t("empire.trait.riposte", { "n": traits["riposte"] }))
	if int(traits.get("poison_resist", 0)) > 0:
		lines.append(L.t("enemy.trait.poison_resist", { "n": traits["poison_resist"] }))
	if int(traits.get("guard_cleanse", 0)) >= 100:
		lines.append(L.t("enemy.trait.guard_cleanse_all"))
	elif int(traits.get("guard_cleanse", 0)) > 0:
		lines.append(L.t("enemy.trait.guard_cleanse", { "n": traits["guard_cleanse"] }))
	return lines



static func trait_names(traits: Dictionary) -> PackedStringArray:
	var names: PackedStringArray = []
	for key in ["pack", "rise", "regen", "rage", "death", "coward", "drain", "hollow", "bare_rage", "sturdy", "purge_at", "spit_poison", "veteran", "riposte", "poison_resist", "guard_cleanse"]:
		if traits.has(key):
			names.append(L.t("enemy.trait_name." + key))
	return names





static func armor_of(type_id: String) -> int:
	return TYPES.get(type_id, {}).get("armor", 0)






const WINDUP_ADDED:= [
	"goblin", "flagellant",
	"bb_bannerman", "bb_captain", "gs_warchief", "gs_warlord", "ud_acolyte", "ud_king", "dr_wyvern", "dr_body",
	"bb_scout_chief", "gs_wolf_master", "ud_bell_ringer", "dr_priest", "kg_marshal", "kg_bannerman",
	"duel_gottfried", "duel_roderich", "bw_golden_corpse",
	"orc", "bearskin", "young_bear", "sow", "brigand",
	"conscript", "lackey", "rotting_corpse", "raider",
]
const WINDUP_ADDED_PERCENT:= 150



static func winds_up(type_id: String) -> bool:
	return type_id in WINDUP_ADDED or TYPES.get(type_id, {}).get("pattern", []).any(func(action): return action.get("windup", false))



static func with_windup(type_id: String, pattern: Array) -> Array:
	if type_id not in WINDUP_ADDED or not Enemy.power_enabled or pattern.any(func(action): return action.get("windup", false)):
		return pattern
	var best:= -1
	var best_score:= 0.0
	for i in pattern.size():
		var action: Dictionary = pattern[i]
		if action.has("repair") or not (action.has("damage") or action.has("damage_all")):
			continue
		var score: float = int(action.get("damage", 0)) * int(action.get("hits", 1)) + int(action.get("damage_all", 0)) * 2.5
		if best < 0 or score > best_score:
			best = i
			best_score = score
	if best < 0:
		return pattern
	var copy: Array = pattern.map(func(action): return action.duplicate(true))
	for key in Enemy.HIT_KEYS:
		if copy[best].has(key):
			copy[best][key] = maxi(roundi(int(copy[best][key]) * WINDUP_ADDED_PERCENT / 100.0), 1)
	copy.insert(best, { "windup": true, "label": "enemy.act.gather_label" })
	return copy





const SHAPE_HEAVY_ARMOR:= 0.6
const SHAPE_HEAVY_HARD:= 1.25
const SHAPE_HEAVY_HIT:= 0.8
const SHAPE_BIG_ARMOR:= 0.4
const SHAPE_NORMAL_ARMOR:= 0.35
const SHAPE_BEAST_ARMOR:= 0.15
const SHAPE_LIGHT_ARMOR:= 0.1
static var _shape_cache:= {}



static func shape_armor_ratio(type_id: String) -> float:
	var kinds: Array = kinds_of(type_id)
	if "heavy" in kinds or "shield" in kinds:
		return SHAPE_HEAVY_ARMOR
	if "big" in kinds:
		return SHAPE_BIG_ARMOR
	if "quick" in kinds or "swarm" in kinds:
		return SHAPE_LIGHT_ARMOR
	return SHAPE_BEAST_ARMOR if TYPES.get(type_id, {}).get("faction", "") == "beast" else SHAPE_NORMAL_ARMOR



static func reshapes(type_id: String) -> bool:

	return TYPES.has(type_id) and type_id != Quests.HOSTAGE_TYPE and int(TYPES[type_id].get("max_hp", 0)) > 0 and not TYPES[type_id].get("plain_hp", false)



static func shaped(type_id: String) -> Dictionary:
	if _shape_cache.has(type_id):
		return _shape_cache[type_id]
	var type: Dictionary = TYPES.get(type_id, {})
	var result:= { "max_hp": int(type.get("max_hp", 0)), "armor": int(type.get("armor", 0)), "hit": 1.0 }
	if reshapes(type_id):
		var hard: int = int(type.get("max_hp", 0)) + int(type.get("armor", 0))
		var kinds: Array = kinds_of(type_id)
		if "heavy" in kinds or "shield" in kinds:
			hard = roundi(hard * SHAPE_HEAVY_HARD)
			result["hit"] = SHAPE_HEAVY_HIT
		var armor: int = roundi(hard * shape_armor_ratio(type_id))
		result["armor"] = armor
		result["max_hp"] = maxi(hard - armor, 1)
	_shape_cache[type_id] = result
	return result




static func shaped_pattern(type_id: String, pattern: Array) -> Array:
	if not Enemy.armor_enabled or float(shaped(type_id)["hit"]) == 1.0:
		return pattern
	var softer:= []
	for action: Dictionary in pattern:
		var copy:= action.duplicate(true)
		for key in Enemy.HIT_KEYS:
			if copy.has(key):
				copy[key] = Enemy.power_scaled(int(copy[key]), float(shaped(type_id)["hit"]))
		softer.append(copy)
	return softer


static func shown_hp(type_id: String) -> int:
	if not Enemy.armor_enabled:
		return int(TYPES.get(type_id, {}).get("max_hp", 0)) + hp_cut(type_id)
	return int(shaped(type_id)["max_hp"])


static func shown_armor(type_id: String) -> int:
	return int(shaped(type_id)["armor"]) if Enemy.armor_enabled else 0


static func hp_cut(type_id: String) -> int:
	return 0 if TYPES.get(type_id, {}).get("plain_hp", false) else armor_of(type_id) * 3 / 4



static func trait_entries(traits: Dictionary) -> Array:
	var entries:= []
	for key in ["sturdy", "pack", "rise", "regen", "rage", "death", "coward", "drain", "hollow", "bare_rage", "purge_at", "spit_poison", "veteran", "riposte", "poison_resist", "guard_cleanse"]:
		if traits.has(key):
			var line: String = describe_traits({ key: traits[key] })[0]
			entries.append([key, line.get_slice(": ", 0), line.get_slice(": ", 1)])
	return entries







static func intent_parts(action: Dictionary) -> Array:
	var parts:= []

	if action.get("watching", false):
		parts.append({ "icon": "intent_wait", "value": "", "title": L.t("enemy.act.watching"), "text": L.t("enemy.intent.watching_text") })
	if action.get("breath", false):
		parts.append({ "icon": "intent_wait", "value": "", "title": L.t("enemy.act.breath"), "text": L.t("enemy.intent.breath_text") })
	if action.get("windup", false):
		parts.append({ "icon": "intent_wait", "value": "", "title": L.t("enemy.intent.windup"), "text": L.t("enemy.intent.windup_text") })
	if action.get("wait", false):
		parts.append({ "icon": "intent_wait", "value": "", "title": L.t("enemy.act.wait"), "text": L.t("enemy.intent.wait_text") })
	if action.has("repair"):
		parts.append({ "icon": "intent_repair", "value": str(action["repair"]), "title": L.t("enemy.act.repair", { "n": action["repair"] }),
			"text": L.t("enemy.intent.repair_text") })
	if action.get("flee", false):
		parts.append({ "icon": "intent_flee", "value": "", "title": L.t("enemy.act.flee"), "text": L.t("enemy.intent.flee_text") })
	if action.has("self_damage"):
		parts.append({ "icon": "intent_self_damage", "value": "-%d" % action["self_damage"], "title": L.t("enemy.act.self_damage", { "n": action["self_damage"] }),
			"text": L.t("enemy.intent.self_damage_text") })
	if action.has("damage"):
		var hits: int = action.get("hits", 1)
		parts.append({ "icon": "intent_attack", "value": "%d ×%d" % [action["damage"], hits] if hits > 1 else str(action["damage"]),
			"title": L.t("enemy.act.attack", { "n": action["damage"], "times": " × %d" % hits if hits > 1 else "", "reach": "" }),
			"text": L.t("enemy.intent.attack_text") })
		if action.get("armor_break", false):
			parts.append({ "icon": "intent_armor_break", "value": "", "title": L.t("enemy.act.armor_break"), "text": L.t("enemy.intent.armor_break_text") })
		if action.get("phase", false):
			parts.append({ "icon": "intent_phase", "value": "", "title": L.t("enemy.act.phase"), "text": L.t("enemy.intent.phase_text") })

		if action.get("shield_break", false):
			parts.append({ "icon": "intent_shield_break", "value": "", "title": L.t("enemy.act.shield_break"),
				"text": L.t("enemy.intent.shield_break_text") })
		if action.get("armor_shave", false):
			var shave:= shave_amount(action)
			parts.append({ "icon": "intent_armor_shave", "value": "-%d" % shave, "title": L.t("enemy.act.armor_shave", { "n": shave }),
				"text": L.t("enemy.intent.armor_shave_text", { "n": shave }) })
		if action.has("steal"):
			parts.append({ "icon": "intent_steal", "value": str(action["steal"]), "title": L.t("enemy.act.steal", { "n": action["steal"] }),
				"text": L.t("enemy.intent.steal_text") })

		if action.has("interest"):
			parts.append({ "icon": "intent_steal", "value": "+%d" % int(action["interest"]), "title": L.t("albrecht.act.interest", { "n": action["interest"] }),
				"text": L.t("albrecht.intent.interest_text", { "n": action["interest"] }) })

		if action.get("daze", false):

			if action.get("crown_daze", false):
				parts.append({ "icon": "crown_stunning", "value": "", "title": L.t("enemy.act.crown_daze"),
					"text": L.t("enemy.intent.crown_daze_text") })
			else:
				parts.append({ "icon": "daze", "value": "", "title": L.t("enemy.act.daze"),
					"text": L.t("enemy.intent.daze_text") })
		if action.get("target_back", false):
			parts.append({ "icon": "intent_back", "value": "", "title": L.t("enemy.act.target_back"), "text": L.t("enemy.intent.target_back_text") })
		if action.get("knockback", false):
			parts.append({ "icon": "intent_knockback", "value": "", "title": L.t("enemy.act.knockback"), "text": L.t("enemy.intent.knockback_text") })
			if action.get("sweep", false):
				parts.append({ "icon": "intent_attack_all", "value": "", "title": L.t("enemy.act.sweep"), "text": L.t("enemy.intent.sweep_text") })
	if action.has("damage_all"):

		var all_hits: int = int(action.get("all_hits", 1))
		parts.append({ "icon": "intent_attack_all", "value": "%d ×%d" % [action["damage_all"], all_hits] if all_hits > 1 else str(action["damage_all"]),
			"title": L.t("enemy.act.damage_all", { "n": action["damage_all"] }) + (" × %d" % all_hits if all_hits > 1 else ""),
			"text": L.t("enemy.intent.damage_all_text") })

		if action.get("shield_break", false) and not action.has("damage"):
			parts.append({ "icon": "intent_shield_break", "value": "", "title": L.t("enemy.act.shield_break"),
				"text": L.t("enemy.intent.shield_break_text") })
	if action.has("block"):
		parts.append({ "icon": "intent_block", "value": str(action["block"]), "title": L.t("enemy.act.block", { "n": action["block"] }), "text": L.t("enemy.intent.block_text") })
	if action.has("allies_block"):
		parts.append({ "icon": "intent_block_all", "value": str(action["allies_block"]), "title": L.t("enemy.act.allies_block", { "n": action["allies_block"] }),
			"text": L.t("enemy.intent.allies_block_text") })
	for entry in [["player_statuses", "", "enemy.act.player_status", "%d"], ["all_statuses", "intent_all", "enemy.act.all_status", "%d"],
			["self_statuses", "intent_self", "enemy.act.self_status", "+%d"], ["allies_statuses", "intent_allies", "enemy.act.allies_status", "+%d"]]:
		for id in action.get(entry[0], {}):
			var amount: int = action[entry[0]][id]
			parts.append({ "icon": id, "before": entry[1], "value": entry[3] % amount, "title": L.t(entry[2], { "status": Status.display_name(id), "n": amount, "reach": "" }),
				"text": Status.text_for(id, entry[0] in ["self_statuses", "allies_statuses"]) })
	if action.get("revive", false):
		parts.append({ "icon": "intent_revive", "value": "", "title": L.t("enemy.act.revive"), "text": L.t("enemy.intent.revive_text") })
	if action.get("call", false):
		parts.append({ "icon": "intent_revive", "value": "", "title": L.t("enemy.act.call"), "text": L.t("enemy.intent.call_text") })
	if action.has("call_type"):
		var called_name: String = type_name(action["call_type"], L.t("enemy.act.ally"))
		var called_count: int = action.get("call_count", 1)
		parts.append({ "icon": "intent_revive", "value": "×%d" % called_count if called_count > 1 else "", "title": L.t("enemy.act.call_type", { "name": called_name, "times": "" }),
			"text": L.tn("enemy.intent.call_type_text", called_count, { "name": called_name }) })
	if action.has("heal_ally"):
		parts.append({ "icon": "intent_heal", "value": str(action["heal_ally"]), "title": L.t("enemy.act.heal_ally", { "n": action["heal_ally"] }),
			"text": L.t("enemy.intent.heal_ally_text") })

	if action.has("tend"):
		parts.append({ "icon": "intent_tend", "value": str(action["tend"]), "title": L.t("enemy.act.tend", { "n": action["tend"] }),
			"text": L.t("enemy.intent.tend_text") })
	if action.get("purge", false):
		parts.append({ "icon": "intent_purge", "value": "", "title": L.t("enemy.act.purge"), "text": L.t("enemy.intent.purge_text") })
	if action.has("lick"):
		parts.append({ "icon": "intent_lick", "value": str(action["lick"]), "title": L.t("enemy.act.lick", { "n": action["lick"], "cut": LICK_POISON_CUT }),
			"text": L.t("enemy.intent.lick_text", { "cut": LICK_POISON_CUT }) })
	if action.has("fatigue"):
		parts.append({ "icon": "intent_fatigue", "value": str(action["fatigue"]), "title": L.t("enemy.act.fatigue", { "n": action["fatigue"] }),
			"text": L.t("enemy.intent.fatigue_text") })
	if action.has("neighbor_block"):
		parts.append({ "icon": "intent_neighbor_block", "value": str(action["neighbor_block"]), "title": L.t("enemy.act.neighbor_block", { "n": action["neighbor_block"] }),
			"text": L.t("enemy.intent.neighbor_block_text") })
	if action.has("molt"):
		parts.append({ "icon": "intent_repair", "value": "%d%%" % action["molt"], "title": L.t("enemy.act.molt", { "n": action["molt"] }),
			"text": L.t("enemy.intent.molt_text", { "n": action["molt"] }) })

	if action.get("snipe", false):
		parts.append({ "icon": "trick_snipe", "value": "", "title": L.t("enemy.act.snipe"),
			"text": L.t("enemy.intent.snipe_text") })
	if action.get("shake", false):
		parts.append({ "icon": "trick_shake", "value": "", "title": L.t("enemy.intent.shake"),
			"text": L.t("enemy.intent.shake_text") })
	if action.get("break_line", false):
		parts.append({ "icon": "trick_break_line", "value": "", "title": L.t("enemy.intent.break_line"),
			"text": L.t("enemy.intent.break_line_text") })
	if action.get("command", false):
		parts.append({ "icon": "intent_allies", "value": "", "title": L.t("enemy.intent.command"), "text": L.t("enemy.intent.command_text") })

	if spread_kind(action) != "" and action.has("damage"):
		parts.append({ "icon": "intent_attack_all", "value": "", "title": spread_word(action), "text": L.t("empire.intent.spread_text." + spread_kind(action), { "n": int(action.get("front_n", action.get("back_n", 0))) }) })
	if action.get("push_front", false):
		parts.append({ "icon": "intent_knockback", "value": "", "title": L.t("empire.act.push_front"), "text": L.t("empire.intent.push_front_text") })
	if action.has("allies_armor"):
		parts.append({ "icon": "intent_repair", "value": str(action["allies_armor"]), "title": L.t("empire.act.allies_armor", { "n": action["allies_armor"] }), "text": L.t("empire.intent.allies_armor_text") })
	if action.has("ally_armor"):
		parts.append({ "icon": "intent_repair", "value": str(action["ally_armor"]), "title": L.t("empire.act.ally_armor", { "n": action["ally_armor"] }), "text": L.t("empire.intent.ally_armor_text") })
	if action.get("command_all", false):
		parts.append({ "icon": "intent_allies", "value": "", "title": L.t("empire.act.command_all"), "text": L.t("empire.intent.command_all_text") })

	if action.has("provoke"):
		var everyone: bool = action["provoke"] == "all"
		parts.append({ "icon": "provoke_all" if everyone else "provoke", "value": "", "title": L.t("enemy.act.provoke_all" if everyone else "enemy.act.provoke"),
			"text": L.t("enemy.intent.provoke_all_text" if everyone else "enemy.intent.provoke_text") })
	if action.has("label"):
		parts.append({ "label": L.t("enemy.act.label", { "label": action_label(action) }) })
	return parts




const KINDS:= ["summoner", "singer", "command", "regen", "thorns", "quick", "heavy", "shield", "big", "swarm"]

const KIND_LIMIT:= 2

const KIND_OVERRIDES:= {
	"witch": ["singer"], "wailing_woman": ["singer"], "skald": ["singer", "command"], "singer_girl": ["singer"],
}
static var _kind_cache:= {}
static var _tier_hp:= {}



static func kinds_of(type_id: String) -> Array:
	if _kind_cache.has(type_id):
		return _kind_cache[type_id]
	var type: Dictionary = TYPES.get(type_id, {})
	var found: Array = []
	if type.has("kinds"):
		found = type["kinds"].duplicate()
	elif KIND_OVERRIDES.has(type_id):
		found = KIND_OVERRIDES[type_id].duplicate()
	elif not type.is_empty():
		found = _guess_kinds(type_id, type)
	_kind_cache[type_id] = found
	return found


static func _guess_kinds(type_id: String, type: Dictionary) -> Array:
	var pattern: Array = type.get("pattern", [])
	var traits: Dictionary = traits_of(type_id)
	var has:= {}
	var damage_sum:= 0
	var block_sum:= 0
	var status_only:= 0
	for action in pattern:
		var hit: int = int(action.get("damage", 0)) + int(action.get("damage_all", 0))
		damage_sum += hit * int(action.get("hits", 1))
		block_sum += int(action.get("block", 0)) + int(action.get("allies_block", 0)) + int(action.get("neighbor_block", 0))
		if action.has("call_type") or action.get("revive", false):
			has["summoner"] = true
		if action.has("tend"):
			has["regen"] = true
		if action.has("allies_statuses") or action.has("command") or action.has("heal_ally") or action.has("allies_block"):
			has["command"] = true
		var selfs: Dictionary = action.get("self_statuses", {})
		if selfs.has("thorns"):
			has["thorns"] = true
		if selfs.has("dodge") or selfs.has("hide"):
			has["quick"] = true
		if action.get("windup", false):
			has["big"] = true
		if action.get("silences", false) or action.get("player_statuses", {}).has("charm"):
			has["singer"] = true
		if hit <= 0 and (not action.get("player_statuses", {}).is_empty() or not action.get("all_statuses", {}).is_empty()):
			status_only += 1
	if type.get("magic", false) or status_only >= 2:
		has["singer"] = true
	if traits.get("regen", 0) > 0 or traits.get("rise", false) or traits.get("drain", false):
		has["regen"] = true
	if traits.get("thorns", 0) > 0:
		has["thorns"] = true
	if int(type.get("armor", 0)) >= 4 or traits.get("sturdy", 0) > 0 and int(type.get("armor", 0)) > 0:
		has["heavy"] = true
	elif traits.get("sturdy", 0) >= 4:
		has["heavy"] = true
	if block_sum > 0 and block_sum * 10 >= damage_sum * 6 or type_id in PROVOKE_NEAR_TYPES:
		has["shield"] = true
	var tier: int = int(type.get("tier", 0))
	if tier >= 1 and int(type.get("max_hp", 0)) >= 2 * _tier_median_hp(tier):
		has["big"] = true
	if traits.has("pack"):
		has["swarm"] = true
	var found: Array = []
	for kind in KINDS:
		if has.get(kind, false) and found.size() < KIND_LIMIT:
			found.append(kind)
	if found.is_empty():

		found.append("swarm" if tier <= 0 or int(type.get("max_hp", 0)) * 10 < _tier_median_hp(tier) * 13 else "big")
	return found



static func _tier_median_hp(tier: int) -> int:
	if _tier_hp.has(tier):
		return _tier_hp[tier]
	var hps: Array = []
	for id in TYPES:
		if int(TYPES[id].get("tier", 0)) == tier and not TYPES[id].get("special", false):
			hps.append(int(TYPES[id].get("max_hp", 0)))
	hps.sort()
	_tier_hp[tier] = hps[hps.size() / 2] if not hps.is_empty() else 1
	return _tier_hp[tier]


static func kind_name(kind: String) -> String:
	return L.t("enemy.kind.%s.name" % kind)


static func kind_text(kind: String) -> String:
	return L.t("enemy.kind.%s.text" % kind)



static func kinds_text(type_id: String) -> String:
	return L.t("enemy.sep.dot").join(PackedStringArray(kinds_of(type_id).map(func(kind): return kind_name(kind))))



static func kinds_tip(type_id: String) -> String:
	return "\n".join(PackedStringArray(kinds_of(type_id).map(func(kind): return L.t("enemy.kind.line", { "name": kind_name(kind), "text": kind_text(kind) }))))



static func rare_pick(type_id: String) -> bool:
	return TYPES.get(type_id, {}).get("magic", false) or "singer" in kinds_of(type_id)



static func common_kinds(type_ids: Array, max_count: int = 2) -> Array:
	var counts:= {}
	for id in type_ids:
		for kind in kinds_of(id):
			counts[kind] = int(counts.get(kind, 0)) + 1
	var order: Array = counts.keys()
	order.sort_custom(func(a, b): return counts[a] > counts[b] if counts[a] != counts[b] else KINDS.find(a) < KINDS.find(b))
	return order.slice(0, max_count)
