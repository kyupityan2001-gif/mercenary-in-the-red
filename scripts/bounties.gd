class_name Bounties
extends RefCounted










const Battle:= preload("res://scripts/battle.gd")


const REWARDS:= [56, 98, 140, 140]

const HOLD_LIMIT:= 2

const POSTER_COUNTS:= [1, 2]

const COLOR:= Color(0.95, 0.68, 0.32)

const ICON:= "crown_bounty"


const NAMES:= {
	"person": ["bounty.names.person.0", "bounty.names.person.1", "bounty.names.person.2", "bounty.names.person.3", "bounty.names.person.4", "bounty.names.person.5", "bounty.names.person.6",
		"bounty.names.person.7", "bounty.names.person.8", "bounty.names.person.9", "bounty.names.person.10", "bounty.names.person.11", "bounty.names.person.12", "bounty.names.person.13",
		"bounty.names.person.14", "bounty.names.person.15", "bounty.names.person.16", "bounty.names.person.17", "bounty.names.person.18", "bounty.names.person.19", "bounty.names.person.20",
		"bounty.names.person.21", "bounty.names.person.22", "bounty.names.person.23", "bounty.names.person.24", "bounty.names.person.25", "bounty.names.person.26", "bounty.names.person.27",
		"bounty.names.person.28", "bounty.names.person.29"],
	"greenskin": ["bounty.names.greenskin.0", "bounty.names.greenskin.1", "bounty.names.greenskin.2", "bounty.names.greenskin.3", "bounty.names.greenskin.4", "bounty.names.greenskin.5"],
	"beast": ["bounty.names.beast.0", "bounty.names.beast.1", "bounty.names.beast.2", "bounty.names.beast.3", "bounty.names.beast.4", "bounty.names.beast.5"],
	"undead": ["bounty.names.undead.0", "bounty.names.undead.1", "bounty.names.undead.2", "bounty.names.undead.3", "bounty.names.undead.4"],
}



static func name_kind(faction: String) -> String:
	match faction:
		"greenskin":
			return "greenskin"
		"beast":
			return "beast"
		"undead":
			return "undead"
	return "person"



static func reward_now() -> int:
	return REWARDS[clampi(Run.act, 0, REWARDS.size() - 1)]





static func reachable_from(node: Dictionary) -> Array:
	var found:= []
	if Run.map.is_empty() or node.is_empty():
		return found
	var frontier: Array = [node]
	while not frontier.is_empty():
		var one: Dictionary = frontier.pop_back()
		var row: int = one.get("row", 99)
		if row + 1 >= WorldMap.rows_count():
			continue
		for col in one.get("next", []):
			var next: Dictionary = Run.map["rows"][row + 1][col]
			if next not in found:
				found.append(next)
				frontier.append(next)
	return found



static func reachable_now() -> Array:
	if Run.map.is_empty():
		return []
	if Run.map_pos[0] < 0:
		var found:= []
		for node in Run.map["rows"][0]:
			found.append(node)
			for more in reachable_from(node):
				if more not in found:
					found.append(more)
		return found
	return reachable_from(WorldMap.current())



static func visited(node: Dictionary) -> bool:
	return [node.get("row", -1), node.get("col", -1)] in Run.map_path



static func of(contract: Dictionary) -> Dictionary:
	var bounty: Dictionary = contract.get("bounty", {})
	return bounty if bounty.get("state", "") == "open" else {}



static func on_node(node: Dictionary) -> Dictionary:
	if not node.has("contract") or visited(node):
		return {}
	return of(node["contract"])



static func held() -> Array:
	var found:= []
	for node in reachable_now():
		if not on_node(node).is_empty():
			found.append(node)
	return found



static func target_index(contract: Dictionary) -> int:
	if contract.has("boss") or contract.has("leader") or contract.has("mirror"):
		return -1
	var encounter: Array = contract.get("encounter", [])
	var taken: Array = [contract.get("elite", {}).get("index", -1), contract.get("revenant", {}).get("index", -1),
		contract.get("crowned", {}).get("index", -1)]
	for more: Dictionary in contract.get("elite_more", []):
		taken.append(more["index"])
	var best:= -1
	for i in encounter.size():
		if i in taken or not EnemyTypes.TYPES.has(encounter[i]) or not Crowns.eligible(encounter[i]):
			continue
		if best < 0 or EnemyTypes.TYPES[encounter[i]]["tier"] > EnemyTypes.TYPES[encounter[best]]["tier"]:
			best = i
	return best



static func targets_from(town: Dictionary) -> Array:
	return reachable_from(town).filter(func(node):
		return node.get("kind", "") in [WorldMap.FIGHT, WorldMap.ELITE, WorldMap.SKIRMISH] and node.has("contract") \
		and not node["contract"].has("bounty") and not visited(node) and not (Run.first_run and node["row"] < 3) \
		and target_index(node["contract"]) >= 0)



static func post(town: Dictionary) -> void:
	Quests.post(town)



static func posters(town: Dictionary) -> Array:
	return Quests.posters(town)



static func node_of(poster: Dictionary) -> Dictionary:
	return WorldMap.node_at(poster["row"], poster["col"])



static func block_reason(town: Dictionary, index: int) -> String:
	return Quests.block_reason(town, index)



static func accept(town: Dictionary, index: int) -> bool:
	return Quests.accept(town, index)



static func apply_to(contract: Dictionary, poster: Dictionary) -> bool:
	var index:= target_index(contract)
	if index < 0:
		return false
	var encounter: Array = contract["encounter"]
	var top:= 0
	for i in encounter.size():
		if i != index:
			top = maxi(top, int(EnemyTypes.TYPES[encounter[i]]["tier"]))
	var want: int = mini(top + 1, Contracts.MAX_TIER)
	var now_id: String = encounter[index]
	if int(EnemyTypes.TYPES[now_id]["tier"]) < want:
		var pool: Array = EnemyTypes.faction_pool(EnemyTypes.TYPES[now_id]["faction"]).filter(func(id):
			var type: Dictionary = EnemyTypes.TYPES[id]
			return int(type["tier"]) == want and EnemyTypes.slot_of(id) == EnemyTypes.slot_of(now_id) and Crowns.eligible(id) \
		and not type.get("solo", false) and not type.get("special", false) and encounter.count(id) < Contracts.SAME_TYPE_LIMIT)
		if not pool.is_empty():
			var stronger: String = pool.pick_random()
			encounter[index] = stronger
			var weapons: Dictionary = contract.get("weapons", {})
			if weapons.has(index) and not Contracts.can_carry(stronger):
				weapons.erase(index)
			var drops: Dictionary = contract.get("drops", {})
			if not weapons.has(index):
				var material:= Fittings.roll_material(stronger)
				if material != "":
					drops[index] = material
				else:
					drops.erase(index)
	contract["bounty"] = { "name": poster["name"], "reward": poster["reward"], "index": index, "state": "open" }
	return true



static func enemy_name(bounty: Dictionary) -> String:
	return bounty["name"]



static func line_of(bounty: Dictionary) -> String:
	if bounty.get("capture", false):
		return L.t("bounty.line.capture", { "name": bounty["name"], "n": bounty["reward"] })
	return L.t("bounty.line.bounty", { "name": bounty["name"], "n": bounty["reward"] })



static func distance(town: Dictionary, poster: Dictionary) -> int:
	return int(poster["row"]) - int(town.get("row", 0))





static func settle(contract: Dictionary, enemies: Array) -> PackedStringArray:
	var lines: PackedStringArray = []
	var bounty:= of(contract)
	if bounty.is_empty():
		return lines
	var index: int = bounty["index"]
	var target = enemies[index] if index < enemies.size() else null
	var entry:= Quests.find(int(bounty.get("quest", -1)))

	if bounty.get("capture", false):
		if target != null and target.surrendered:
			bounty["state"] = "surrendered"
			lines.append(L.t("bounty.result.surrendered_quick" if Run.quick else "bounty.result.surrendered", { "name": bounty["name"].trim_prefix(L.t("bounty.wanted_prefix")) }))
		elif target != null and target.is_dead() and not target.fled:
			bounty["state"] = "done"
			if not entry.is_empty():
				Run.quests.erase(entry)
				Records.note_quest(Quests.CAPTURE, true)
			var half: int = int(bounty["reward"]) / 2
			Run.earn(Quests.BOOK, half)
			lines.append(L.t("bounty.result.killed_wanted", { "name": bounty["name"], "n": half }))
		else:
			bounty["state"] = "missed"
			if not entry.is_empty():
				lines.append(Quests.fail(entry, L.t("bounty.result.got_away_reason")))
		return lines

	if target != null and ((target.is_dead() and not target.fled) or target.surrendered):
		if not entry.is_empty():
			Run.quests.erase(entry)
			Records.note_quest(Quests.BOUNTY, true)
		bounty["state"] = "done"
		Run.earn("bounty", bounty["reward"])
		lines.append(L.t("bounty.result.taken_surrendered" if target.surrendered else "bounty.result.taken_killed", { "name": bounty["name"], "n": bounty["reward"] }))
		lines.append_array(Records.note_bounty(bounty["name"]))
	else:
		bounty["state"] = "missed"
		if not entry.is_empty():
			Run.quests.erase(entry)
		lines.append(L.t("bounty.result.fled", { "name": bounty["name"] }))
	return lines



static func miss(contract: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var bounty:= of(contract)
	if bounty.is_empty():
		return lines
	bounty["state"] = "missed"
	var entry:= Quests.find(int(bounty.get("quest", -1)))
	if not entry.is_empty():
		Run.quests.erase(entry)
	lines.append(L.t("bounty.result.missed_wanted" if bounty.get("capture", false) else "bounty.result.missed", { "name": bounty["name"] }))
	return lines
