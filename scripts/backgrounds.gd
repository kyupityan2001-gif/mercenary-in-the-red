class_name Backgrounds
extends RefCounted
const Battle:= preload("res://scripts/battle.gd")



















static var enabled:= true

const BACKGROUNDS:= {
	"farmer": { "name": "background.farmer.name", "card": "bg_hoe", "text": "background.farmer.text", "max_hp": 3 },

	"hunter": { "name": "background.hunter.name", "card": "bg_trap", "text": "background.hunter.text", "faction_damage": { "beast": 2 } },
	"woodcutter": { "name": "background.woodcutter.name", "card": "bg_chop", "text": "background.woodcutter.text", "armor": 2 },
	"smith": { "name": "background.smith.name", "card": "bg_whet", "text": "background.smith.text", "weapon_damage": 1 },
	"fisher": { "name": "background.fisher.name", "card": "bg_net", "text": "background.fisher.text", "pouch_chance": 10 },
	"gravedigger": { "name": "background.gravedigger.name", "card": "bg_dirt", "text": "background.gravedigger.text", "faction_damage": { "undead": 2 } },
	"deserter": { "name": "background.deserter.name", "card": "bg_flee", "text": "background.deserter.text", "merit": 1, "wage": 2 },
	"noble": { "name": "background.noble.name", "card": "bg_fencing", "text": "background.noble.text", "gear": true, "wage": 3 },
	"performer": { "name": "background.performer.name", "card": "bg_distract", "text": "background.performer.text", "town_sell_percent": 5 },
	"monk": { "name": "background.monk.name", "card": "bg_prayer", "text": "background.monk.text", "magic_damage": 2 },
	"convict": { "name": "background.convict.name", "card": "bg_ambush", "text": "background.convict.text", "hire_percent": -15 },
	"merc_child": { "name": "background.merc_child.name", "card": "", "text": "background.merc_child.text", "merit": 1 },

	"miner": { "name": "background.miner.name", "card": "bg_pick", "text": "background.miner.text", "max_hp": 2 },
	"guardsman": { "name": "background.guardsman.name", "card": "bg_halt", "text": "background.guardsman.text", "armor": 2 },
	"peddler": { "name": "background.peddler.name", "card": "bg_salve", "text": "background.peddler.text", "self_win_heal": 2 },
	"shepherd": { "name": "background.shepherd.name", "card": "bg_whistle", "text": "background.shepherd.text", "beast_block": 4 },
	"sailor": { "name": "background.sailor.name", "card": "bg_rope", "text": "background.sailor.text", "max_hp": 2 },
	"cook": { "name": "background.cook.name", "card": "bg_meal", "text": "background.cook.text", "win_heal": 1 },

	"courier": { "name": "background.courier.name", "card": "bg_courier", "text": "background.courier.text" },
}


const MAGIC_BOSSES:= ["ud_acolyte", "ud_king"]



static func party_best(key: String) -> int:
	var best:= 0
	for merc in Battle.party:
		if not merc.is_dead():
			best = maxi(best, stat(merc.background, key))
	return best



static func roll() -> String:
	return BACKGROUNDS.keys().pick_random() if enabled else ""



static func stat(id: String, key: String) -> int:
	return BACKGROUNDS.get(id, {}).get(key, 0)


static func background_name(id: String) -> String:
	return L.t(BACKGROUNDS.get(id, {}).get("name", ""))



static func background_text(id: String) -> String:
	return L.t(BACKGROUNDS.get(id, {}).get("text", ""))



static func card_path(id: String) -> String:
	var card: String = BACKGROUNDS.get(id, {}).get("card", "")
	return "res://cards/%s.tres" % card if card != "" else ""



static func is_magic_user(type_id: String) -> bool:
	return EnemyTypes.TYPES.get(type_id, {}).get("magic", false) or type_id in MAGIC_BOSSES



static func damage_against(id: String, enemy: Enemy) -> int:
	var info: Dictionary = BACKGROUNDS.get(id, {})
	var bonus: int = info.get("faction_damage", {}).get(enemy.faction, 0)
	if is_magic_user(enemy.type_id):
		bonus += info.get("magic_damage", 0)
	return bonus



static func describe(id: String, tier: int = 1) -> String:
	if not BACKGROUNDS.has(id):
		return ""
	var info: Dictionary = BACKGROUNDS[id]
	var parts: PackedStringArray = []
	if info["card"] != "":
		var card:= load(card_path(id)) as CardData
		parts.append(L.t("background.describe.card", { "card": card.shown_name(), "cost": card.cost, "text": card.describe_for_tier(tier).replace("\n", L.t("battle.sep.comma")) }))
	if info["text"] != "":
		parts.append(L.t(info["text"]))
	return "%s: %s" % [background_name(id), L.t("background.describe.sep").join(parts)]
