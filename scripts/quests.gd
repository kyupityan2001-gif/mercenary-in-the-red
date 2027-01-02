class_name Quests
extends RefCounted












const Battle:= preload("res://scripts/battle.gd")

const BOUNTY:= "bounty"
const CAPTURE:= "capture"
const ESCORT:= "escort"
const COURIER:= "courier"
const HUNT:= "hunt"
const SCOUT:= "scout"
const DEFEND:= "defend"
const LEND:= "lend"
const RESCUE:= "rescue"
const DUEL:= "duel"
const RAID:= "raid"
const WITNESS:= "witness"
const WELL:= "well"
const GRAVE:= "grave"

const DIRTY:= [RAID, WITNESS, WELL, GRAVE]

const KINDS:= [BOUNTY, CAPTURE, ESCORT, COURIER, HUNT, SCOUT, DEFEND, LEND, RESCUE, DUEL, RAID, WITNESS, WELL, GRAVE]
const NAMES:= { BOUNTY: "quest.kind.bounty", CAPTURE: "quest.kind.capture", ESCORT: "quest.kind.escort", COURIER: "quest.kind.courier", HUNT: "quest.kind.hunt", SCOUT: "quest.kind.scout", DEFEND: "quest.kind.defend",
	LEND: "quest.kind.lend", RESCUE: "quest.kind.rescue", DUEL: "quest.kind.duel", RAID: "quest.kind.raid", WITNESS: "quest.kind.witness", WELL: "quest.kind.well", GRAVE: "quest.kind.grave" }

const ICONS:= { BOUNTY: "crown_bounty", CAPTURE: "quest_capture", ESCORT: "quest_escort", COURIER: "quest_courier", HUNT: "quest_hunt",
	SCOUT: "quest_scout", DEFEND: "quest_defend", LEND: "quest_lend", RESCUE: "quest_rescue", DUEL: "quest_duel",
	RAID: "quest_raid", WITNESS: "quest_witness", WELL: "quest_well", GRAVE: "quest_grave" }

const NODE_KINDS:= [BOUNTY, CAPTURE, DEFEND, RESCUE, SCOUT, WITNESS, WELL, GRAVE]

const REWARDS:= {


	BOUNTY: [56, 98, 140], CAPTURE: [84, 147, 210], ESCORT: [70, 105, 140], COURIER: [84, 126, 168], HUNT: [84, 126, 168],
	SCOUT: [56, 98, 140], DEFEND: [70, 105, 140], LEND: [56, 98, 140], RESCUE: [84, 126, 168],
	WITNESS: [175, 245, 315], WELL: [210, 280, 350], GRAVE: [175, 245, 315], RAID: [0, 0, 0], DUEL: [0, 0, 0],
}

const DEPOSIT_KINDS:= [COURIER, ESCORT, DEFEND, RESCUE]
const DEPOSIT_PERCENT:= 30

const HOLD_LIMIT:= 2
const TOWN_LIMIT:= 1
const TOWNS:= 2

const POSTER_COUNTS:= [1, 2, 3]

const WEIGHTS:= { BOUNTY: 4, CAPTURE: 2, ESCORT: 2, COURIER: 2, HUNT: 3, SCOUT: 2, DEFEND: 2, LEND: 2, RESCUE: 2 }

const TOWN_BONUS:= { "tr_fur": HUNT, "tr_cloth": COURIER, "tr_salt": ESCORT, "tr_wheat": DEFEND, "tr_scrap": LEND, "tr_ale": BOUNTY, "tr_herb": RESCUE }

const DUEL_CHANCE:= 25
const DIRTY_CHANCE:= 25

const HUNT_NEED:= [5, 7, 9]
const DEFEND_TURNS:= [4, 5, 6]
const ESCORT_HP:= [20, 30, 40]
const HOSTAGE_HP:= [15, 20, 25]

const LEND_BATTLES:= 2
# クイックモードは町から先の戦闘が少ないので、討伐の数と貸す戦闘を減らす
const QUICK_HUNT_NEED:= 4
const QUICK_LEND_BATTLES:= 1
const LEND_MERIT:= 3

const HOSTAGE_JOIN:= 30

const DUEL_PRIZES:= [30, 50, 80, 120, 200]
const DUEL_ACT_PERCENT:= [100, 150, 200]
const DUEL_WINS:= 5
# クイックモードは 3回目が決勝。何戦目かごとに、上の表の何戦目の強さ・賞金を使うか
const QUICK_DUEL_LEVELS:= [1, 2, 4]
# 町の一騎打ち 1〜5戦目の相手：HP・装甲・連撃の1発・通常・大技・守り（ブロック）
const DUEL_STATS:= [[38, 28, 4, 8, 14, 6], [75, 65, 8, 15, 28, 12], [170, 160, 17, 34, 64, 25], [270, 250, 27, 54, 100, 40], [400, 380, 40, 80, 150, 60]]
# 何戦目かの動きの並び
const DUEL_PATTERNS:= [
	["normal", "combo", "guard"],
	["normal", "guard", "windup", "big"],
	["combo", "guard", "windup", "big"],
	["normal", "combo", "guard_up", "windup", "big"],
	["combo", "normal", "windup", "big"],
]
const DUEL_COMBO_HITS:= 2
# 出来事の一騎打ちの相手の強さ（HP・攻撃）
const EVENT_DUEL_SCALE:= 1.5
const DUEL_FAME:= 10

const DUEL_TABLE:= [[-1, 1, 1.4, 1.0], [0, 1, 1.5, 1.0], [0, 1, 1.6, 1.0], [1, 2, 1.8, 1.3], [1, 2, 2.0, 1.5]]

const GOTTFRIED:= "duel_gottfried"

const RODERICH:= "duel_roderich"
const GOTTFRIED_NOTABLE:= "gottfried"

const GOTTFRIED_PARTING:= "quest.gottfried_parting"

const DUEL_REF_HP:= [16, 27, 32, 41, 58]
const DUEL_REF_HIT:= [5, 7, 10, 14, 18]

const DUEL_EPITHETS:= ["quest.duel_epithets.0", "quest.duel_epithets.1", "quest.duel_epithets.2", "quest.duel_epithets.3", "quest.duel_epithets.4", "quest.duel_epithets.5", "quest.duel_epithets.6", "quest.duel_epithets.7", "quest.duel_epithets.8", "quest.duel_epithets.9", "quest.duel_epithets.10", "quest.duel_epithets.11"]

const DUEL_EPITHET:= "duel_champion"
const DUEL_CUP:= "duel_cup"

const PARCEL:= "sealed_parcel"
const PARCEL_SLOTS:= 4

const BROKEN_PRICE:= 150
const GUARD_PRICE:= 180
const BROKEN_NAME:= "quest.broken_name"
const BROKEN_STEPS:= [
	"quest.broken_steps.0",
	"quest.broken_steps.1",
	"quest.broken_steps.2",
	"quest.broken_steps.3",
]

const HOSTAGE_TYPE:= "quest_hostage"
const PURSUER_TYPE:= "quest_pursuer"

const WHISPER:= "dead_whisper"

const WELL_EVENT:= "quest_well"

const COLOR:= Color(0.95, 0.68, 0.32)
const DIRTY_COLOR:= Color(0.9, 0.42, 0.42)

const BOOK:= "quest"
const BOOK_DEPOSIT:= "deposit"
const BOOK_DIRTY:= "dirty"
const BOOK_LOOT:= "loot"



static var enabled:= true




static func hunt_need() -> int:
	return QUICK_HUNT_NEED if Run.quick else HUNT_NEED[act_index()]


static func lend_battles() -> int:
	return QUICK_LEND_BATTLES if Run.quick else LEND_BATTLES


static func act_index() -> int:
	return clampi(Run.act, 0, 2)


static func reward_of(kind: String) -> int:
	if kind == BOUNTY:
		return Bounties.reward_now()
	return REWARDS.get(kind, [0, 0, 0])[act_index()]


# 前金は無し（12/17）：報酬は依頼をやり遂げたときに全部もらう
static func deposit_of(_kind: String, _reward: int) -> int:
	return 0


static func duel_wins_needed() -> int:
	return QUICK_DUEL_LEVELS.size() if Run.quick else DUEL_WINS


# 何戦目かを、強さの表の段に直す
static func duel_level(round_no: int) -> int:
	return QUICK_DUEL_LEVELS[clampi(round_no - 1, 0, QUICK_DUEL_LEVELS.size() - 1)] if Run.quick else round_no


static func duel_prize(wins_after: int) -> int:
	return DUEL_PRIZES[clampi(duel_level(wins_after) - 1, 0, DUEL_PRIZES.size() - 1)] * DUEL_ACT_PERCENT[act_index()] / 100


static func is_dirty(kind: String) -> bool:
	return kind in DIRTY


static func kind_name(kind: String) -> String:
	return L.t(NAMES[kind]) if NAMES.has(kind) else L.t("quest.kind.default")




static func named_line(kind: String, name: String) -> String:
	if NAMES.has(kind):
		for lang in L.LANGS:
			if name == L.text_in(lang, NAMES[kind]):
				return kind_name(kind)
	return L.t("quest.line.named", { "kind": kind_name(kind), "name": name })


static func color_of(kind: String) -> Color:
	return DIRTY_COLOR if is_dirty(kind) else COLOR





static func held() -> Array:
	return Run.quests


static func find(id: int) -> Dictionary:
	for entry in Run.quests:
		if int(entry.get("id", -1)) == id:
			return entry
	return {}


static func held_of(kind: String) -> Array:
	return Run.quests.filter(func(entry): return entry["kind"] == kind)



static func on_node(node: Dictionary) -> Dictionary:
	if node.is_empty() or Bounties.visited(node):
		return {}
	for entry in Run.quests:
		if int(entry.get("act", -1)) == Run.act and int(entry.get("row", -99)) == int(node.get("row", -1)) and int(entry.get("col", -99)) == int(node.get("col", -1)):
			return entry

		if entry["kind"] == COURIER and entry.get("dest", []) == [node.get("row", -1), node.get("col", -1)] and int(entry.get("act", -1)) == Run.act:
			return entry
	return {}





static func post(town: Dictionary) -> void:
	if town.has("posters") or town.get("kind", "") != WorldMap.TOWN:
		return
	var posters:= []
	var count: int = POSTER_COUNTS.pick_random()
	var used_names:= _used_names()

	if Run.duel_next or randi() % 100 < DUEL_CHANCE:
		posters.append(_duel_poster(used_names))
		Run.duel_next = false

	if randi() % 100 < DIRTY_CHANCE and posters.size() < count:
		var dirty_kinds: Array = DIRTY.duplicate()
		dirty_kinds.shuffle()
		for kind in dirty_kinds:
			var poster:= _make_poster(kind, town, used_names)
			if not poster.is_empty():
				posters.append(poster)
				break

	count = maxi(count, posters.size() + 1)

	var kinds: Array = []
	for kind in WEIGHTS:
		var weight: int = WEIGHTS[kind]
		if TOWN_BONUS.get(Trade.local_good(town), "") == kind:
			weight += 2
		for n in weight:
			kinds.append(kind)
	kinds.shuffle()
	# 護衛と貸すはいつでも作れるので、先の短いクイックモードではこの2つに偏る。ほかが作れないときだけ出す
	if Run.quick:
		kinds = kinds.filter(func(kind): return kind not in [LEND, ESCORT]) + [LEND, ESCORT]
	var tried: Array = []
	for kind in kinds:
		if posters.size() >= count:
			break
		if kind in tried:
			continue
		tried.append(kind)
		var poster:= _make_poster(kind, town, used_names)
		if not poster.is_empty():
			posters.append(poster)

	Relics.maybe_ancient(town, posters, used_names)

	for poster in posters:
		poster["flavor"] = randi() % maxi(FLAVORS.get(poster["kind"], []).size(), 1)
	town["posters"] = posters



static func posters(town: Dictionary) -> Array:
	var list: Array = town.get("posters", [])
	for poster in list:
		if not poster.has("kind"):
			poster["kind"] = BOUNTY
	return list


static func _used_names() -> Array:
	var names:= []
	for row in Run.map.get("rows", []):
		for node in row:
			for poster in node.get("posters", []):
				names.append(poster.get("name", ""))
	return names



static func in_time_from(town: Dictionary) -> Array:
	return Bounties.reachable_from(town).filter(func(node): return _towns_between(town, node) <= TOWNS - 1)



static func free_fights(town: Dictionary) -> Array:
	return in_time_from(town).filter(func(node):
		return node.get("kind", "") in [WorldMap.FIGHT, WorldMap.ELITE, WorldMap.SKIRMISH] and node.has("contract") \
		and not _contract_taken(node["contract"]) and not Bounties.visited(node) and not (Run.first_run and node["row"] < 3) \
		and not node.get("pursuer", false))


static func _contract_taken(contract: Dictionary) -> bool:
	for key in ["bounty", "defend", "rescue", "witness", "grave"]:
		if contract.has(key):
			return true
	return false



static func free_events(town: Dictionary) -> Array:
	return in_time_from(town).filter(func(node):
		return node.get("kind", "") == WorldMap.EVENT and not node.has("quest") and not Bounties.visited(node))



static func towns_ahead(town: Dictionary) -> Array:
	var found:= []
	for node in Bounties.reachable_from(town):
		if node.get("kind", "") == WorldMap.TOWN and node != town and _towns_between(town, node) <= 1:
			found.append(node)
	return found



static func _towns_between(from: Dictionary, to: Dictionary) -> int:
	var best:= 99
	var frontier: Array = [[from, 0]]
	var seen:= {}
	while not frontier.is_empty():
		var pair: Array = frontier.pop_back()
		var one: Dictionary = pair[0]
		var row: int = one.get("row", 99)
		if row + 1 >= WorldMap.rows_count():
			continue
		for col in one.get("next", []):
			var next: Dictionary = Run.map["rows"][row + 1][col]
			if next == to:
				best = mini(best, pair[1])
				continue
			var passed: int = pair[1] + (1 if next.get("kind", "") == WorldMap.TOWN else 0)
			var key:= "%d_%d" % [next["row"], next["col"]]
			if seen.get(key, 99) <= passed:
				continue
			seen[key] = passed
			frontier.append([next, passed])
	return best



# この先の 1本の道で、その勢力をいちばん多く倒せる数
static func _most_foes(node: Dictionary, faction: String, memo: Dictionary) -> int:
	var row: int = int(node.get("row", 0)) + 1
	if row >= WorldMap.rows_count():
		return 0
	var top:= 0
	for col in node.get("next", []):
		if not memo.has([row, col]):
			var one:= WorldMap.node_at(row, col)
			var here: int = one["contract"]["encounter"].size() if one.has("contract") and one["contract"].get("faction", "") == faction else 0
			memo[[row, col]] = here + _most_foes(one, faction, memo)
		top = maxi(top, memo[[row, col]])
	return top


# この先、ボスの前に必ず通る戦闘の数
static func _least_fights(node: Dictionary) -> int:
	var row: int = int(node.get("row", 0)) + 1
	if row >= WorldMap.rows_count() or node.get("next", []).is_empty():
		return 0
	var least:= 99
	for col in node["next"]:
		var one:= WorldMap.node_at(row, col)
		least = mini(least, (1 if one.has("contract") else 0) + _least_fights(one))
	return least


static func hunt_factions(town: Dictionary) -> Array:
	if Run.quick:
		return EnemyTypes.FACTION_NAMES.keys().filter(func(faction): return _most_foes(town, faction, {}) >= hunt_need())
	var counts:= {}
	for node in in_time_from(town):
		if node.get("kind", "") in [WorldMap.FIGHT, WorldMap.ELITE, WorldMap.SKIRMISH] and node.has("contract") and not Bounties.visited(node):
			var faction: String = node["contract"].get("faction", "")
			counts[faction] = int(counts.get(faction, 0)) + 1
	return counts.keys().filter(func(faction): return counts[faction] >= 2 and EnemyTypes.FACTION_NAMES.has(faction))



static func _make_poster(kind: String, town: Dictionary, used_names: Array) -> Dictionary:
	var reward:= reward_of(kind)
	var poster:= { "kind": kind, "reward": reward, "deposit": deposit_of(kind, reward), "taken": false, "name": kind_name(kind) }
	match kind:
		BOUNTY, CAPTURE:
			var targets: Array = free_fights(town).filter(func(node): return Bounties.target_index(node["contract"]) >= 0 \
		and (kind == BOUNTY or node["contract"].get("faction", "") in Surrender.FACTIONS))
			if targets.is_empty():
				return {}
			var node: Dictionary = targets.pick_random()
			var faction: String = node["contract"].get("faction", "")

			var pool: Array = Bounties.NAMES[Bounties.name_kind(faction)].filter(func(one): return one not in used_names and L.t(one) not in used_names)
			if pool.is_empty():
				pool = Bounties.NAMES[Bounties.name_kind(faction)].duplicate()
			var picked: String = L.t(pool.pick_random())
			used_names.append(picked)
			poster["name"] = picked if kind == BOUNTY else L.t("bounty.wanted_prefix") + picked
			_aim(poster, node)
		DEFEND, RESCUE, WITNESS, GRAVE:
			var targets: Array = free_fights(town)
			if kind == RESCUE:
				targets = targets.filter(func(node): return node["contract"].get("faction", "") in ["human", "bandit", "north", "cult", "greenskin"])
			if kind == WITNESS:
				targets = targets.filter(func(node): return node["contract"].get("faction", "") in Surrender.FACTIONS and _witness_index(node["contract"]) >= 0)
			if kind == GRAVE:

				targets = targets.filter(func(node): return int(node["row"]) >= int(town.get("row", 0)) + 2)
			if targets.is_empty():
				return {}
			_aim(poster, targets.pick_random())
			if kind == DEFEND:
				poster["turns"] = DEFEND_TURNS[act_index()]
			if kind == RESCUE:
				poster["hp"] = HOSTAGE_HP[act_index()]
		SCOUT, WELL:
			var events: Array = free_events(town)
			if events.is_empty():
				return {}
			_aim(poster, events.pick_random())
		COURIER:
			var towns: Array = towns_ahead(town)
			if towns.is_empty():
				return {}
			var dest: Dictionary = towns.pick_random()
			poster["dest"] = [dest["row"], dest["col"]]
			poster["dest_name"] = Trade.town_name(dest)
		HUNT:
			var factions: Array = hunt_factions(town)
			if factions.is_empty():
				return {}
			poster["faction"] = factions.pick_random()
			poster["need"] = hunt_need()
			poster["name"] = L.t("quest.hunt_name", { "faction": EnemyTypes.faction_name(poster["faction"]) })
		ESCORT:
			poster["hp"] = ESCORT_HP[act_index()]
		LEND:
			# 次の戦闘がボスになる道があるなら、1人欠けたまま挑むことになるので出さない
			if Run.quick and _least_fights(town) < lend_battles():
				return {}
		RAID:
			if towns_ahead(town).is_empty() and not Bounties.reachable_from(town).any(func(node): return node.get("kind", "") == WorldMap.TOWN):
				return {}
	return poster


static func _aim(poster: Dictionary, node: Dictionary) -> void:
	poster["row"] = node["row"]
	poster["col"] = node["col"]
	poster["faction"] = node.get("contract", {}).get("faction", "")



static func node_of(poster: Dictionary) -> Dictionary:
	if not poster.has("row"):
		return {}
	return WorldMap.node_at(int(poster["row"]), int(poster["col"]))



static func _duel_poster(used_names: Array) -> Dictionary:
	var round_no: int = Run.duel_wins + 1
	var poster:= { "kind": DUEL, "reward": 0, "deposit": 0, "taken": false, "name": kind_name(DUEL), "round": round_no }
	if round_no >= duel_wins_needed():
		poster["foe_type"] = fifth_foe()
		poster["foe_name"] = EnemyTypes.type_name(poster["foe_type"])
		poster["foe_epithet"] = ""
		poster["line"] = "盾"
	else:
		var names: Array = MercTypes.NAMES.filter(func(one): return one not in used_names)
		poster["foe_name"] = names.pick_random() if not names.is_empty() else MercTypes.NAMES.pick_random()
		poster["foe_epithet"] = DUEL_EPITHETS.pick_random()
		poster["line"] = MercTypes.BASE_LINES.pick_random()
	return poster





static func town_block() -> String:
	if Run.broken_deals >= 3:
		return L.t("quest.block.no_deals", { "name": L.t(BROKEN_NAME) })
	if Market.town().get("quest_ban", false):
		return L.t("quest.block.no_deals_broken")
	return ""



static func block_reason(town: Dictionary, index: int, merc: Merc = null) -> String:
	var list:= posters(town)
	if index < 0 or index >= list.size():
		return L.t("quest.block.no_poster")
	var poster: Dictionary = list[index]
	if poster.get("taken", false):
		return L.t("quest.block.taken")
	if Run.broken_deals >= 3 or town.get("quest_ban", false):
		return L.t("quest.block.no_deals", { "name": L.t(BROKEN_NAME) })
	var kind: String = poster["kind"]
	if is_dirty(kind) and Vows.active("no_buy"):
		return L.t("quest.block.vow_poverty")
	if kind == DUEL:
		if town.get("duel_done", false):
			return L.t("quest.block.dueled")
		if Battle.party.filter(func(one): return not one.is_dead()).is_empty():
			return L.t("quest.block.no_fighter")
		return ""
	if int(town.get("quest_taken", 1 if town.get("bounty_taken", false) else 0)) >= TOWN_LIMIT:
		return L.t("quest.block.town_limit", { "count": TOWN_LIMIT })
	if held().size() >= HOLD_LIMIT:
		return L.t("quest.block.hold_limit", { "count": HOLD_LIMIT })
	if poster.has("row"):
		var node:= node_of(poster)

		if node.is_empty() or Bounties.visited(node) or passed(node):
			return L.t("quest.block.unreachable")
		if node.has("contract") and _contract_taken(node["contract"]):
			return L.t("quest.block.has_job")
		if node.has("quest"):
			return L.t("quest.block.has_job")
	match kind:
		COURIER:
			if Trade.room() < PARCEL_SLOTS:
				return L.t("quest.block.cargo", { "count": PARCEL_SLOTS })
			var dest:= WorldMap.node_at(int(poster["dest"][0]), int(poster["dest"][1]))
			if dest.is_empty() or Bounties.visited(dest) or passed(dest):
				return L.t("quest.block.dest_unreachable")
		LEND:
			if Battle.party.size() < 3:
				return L.t("quest.block.too_few")
			if merc != null and (merc.keystone or merc.is_dead()):
				return L.t("quest.block.cant_lend")
	return ""



static func accept(town: Dictionary, index: int, merc: Merc = null) -> bool:
	if block_reason(town, index, merc) != "":
		return false
	var poster: Dictionary = posters(town)[index]
	var kind: String = poster["kind"]
	if kind == DUEL:
		return false
	if kind == LEND and merc == null:
		return false
	Run.quest_seq += 1
	var entry:= { "id": Run.quest_seq, "kind": kind, "name": poster["name"], "reward": poster["reward"], "deposit": poster.get("deposit", 0),
		"towns": TOWNS, "act": Run.act, "faction": poster.get("faction", ""), "state": "open" }
	entry["flavor"] = int(poster.get("flavor", 0))
	if poster.has("row"):
		entry["row"] = poster["row"]
		entry["col"] = poster["col"]

	if poster.get("ancient", false):
		entry["ancient"] = true
	var node:= node_of(poster)
	match kind:
		BOUNTY, CAPTURE:
			if not Bounties.apply_to(node["contract"], poster):
				return false
			node["contract"]["bounty"]["quest"] = entry["id"]
			if kind == CAPTURE:
				node["contract"]["bounty"]["capture"] = true
		DEFEND:
			entry["turns"] = poster.get("turns", DEFEND_TURNS[act_index()])
			_add_defender(node)
			node["contract"]["defend"] = { "id": entry["id"], "turns": entry["turns"] }
		RESCUE:
			entry["hp"] = poster.get("hp", HOSTAGE_HP[act_index()])
			_add_hostage(node["contract"], entry["hp"])
			node["contract"]["rescue"] = { "id": entry["id"], "hp": entry["hp"] }
		WITNESS:
			var at:= _witness_index(node["contract"])
			if at < 0:
				return false
			var names: Array = MercTypes.NAMES.duplicate()
			entry["target"] = L.t("quest.witness_name", { "name": MercTypes.shown_name(names.pick_random()) })
			node["contract"]["witness"] = { "id": entry["id"], "index": at, "name": entry["target"] }
		GRAVE:
			_make_barrow(node)
			node["contract"]["grave"] = { "id": entry["id"] }
		SCOUT, WELL:
			node["quest"] = { "id": entry["id"], "kind": kind }
		COURIER:
			entry["dest"] = poster["dest"]
			entry["dest_name"] = poster.get("dest_name", "")
			entry["parcel"] = "held"
		HUNT:
			entry["need"] = poster["need"]
			entry["count"] = 0
		ESCORT:
			entry["hp"] = poster.get("hp", ESCORT_HP[act_index()])
		LEND:
			entry["merc"] = merc.display_name
			entry["pack"] = SaveGame.pack_merc(merc)
			entry["battles"] = lend_battles()
			Battle.party.erase(merc)
		RAID:
			entry["from"] = [town.get("row", -1), town.get("col", -1)]
	Run.quests.append(entry)
	poster["taken"] = true
	town["quest_taken"] = int(town.get("quest_taken", 1 if town.get("bounty_taken", false) else 0)) + 1
	if entry["deposit"] > 0:
		Run.earn(BOOK_DEPOSIT, entry["deposit"])
	Records.note_quest(kind, false)
	return true



static func _witness_index(contract: Dictionary) -> int:
	return Bounties.target_index(contract)



static func _add_defender(node: Dictionary) -> void:
	var contract: Dictionary = node["contract"]
	var encounter: Array = contract["encounter"]
	if encounter.size() >= WorldMap.max_enemies_at(Run.act, int(node["row"])):
		return
	var faction: String = contract.get("faction", "")
	var tier: int = WorldMap.tier_at(Run.act, int(node["row"]))
	var pool: Array = EnemyTypes.faction_pool(faction).filter(func(id):
		return int(EnemyTypes.TYPES[id]["tier"]) == tier and EnemyTypes.slot_of(id) != "front" and not EnemyTypes.TYPES[id].get("magic", false) \
		and not EnemyTypes.TYPES[id].get("solo", false) and encounter.count(id) < Contracts.SAME_TYPE_LIMIT)
	if pool.is_empty():
		pool = EnemyTypes.faction_pool(faction).filter(func(id): return int(EnemyTypes.TYPES[id]["tier"]) <= tier and not EnemyTypes.TYPES[id].get("magic", false))
	if pool.is_empty():
		return
	encounter.append(pool.pick_random())



static func _add_hostage(contract: Dictionary, hp: int) -> void:
	var encounter: Array = contract["encounter"]
	if encounter.size() < 2:
		var faction: String = contract.get("faction", "")
		var pool: Array = EnemyTypes.faction_pool(faction).filter(func(id): return int(EnemyTypes.TYPES[id]["tier"]) <= int(EnemyTypes.TYPES[encounter[0]]["tier"]) \
		and not EnemyTypes.TYPES[id].get("magic", false))
		if not pool.is_empty():
			encounter.append(pool.pick_random())
	insert_enemy(contract, 1, HOSTAGE_TYPE)



static func insert_enemy(contract: Dictionary, at: int, type_id: String) -> void:
	var encounter: Array = contract["encounter"]
	at = clampi(at, 0, encounter.size())
	encounter.insert(at, type_id)
	for key in ["weapons", "drops"]:
		if contract.has(key):
			var moved:= {}
			for index in contract[key]:
				moved[int(index) + (1 if int(index) >= at else 0)] = contract[key][index]
			contract[key] = moved
	for key in ["elite", "crowned", "revenant", "bounty", "witness"]:
		if contract.has(key) and int(contract[key].get("index", -1)) >= at:
			contract[key]["index"] = int(contract[key]["index"]) + 1
	for more: Dictionary in contract.get("elite_more", []):
		if int(more["index"]) >= at:
			more["index"] = int(more["index"]) + 1
	if contract.has("leader") and int(contract["leader"]) >= at:
		contract["leader"] = int(contract["leader"]) + 1




static func _make_barrow(node: Dictionary) -> void:
	var row: int = int(node["row"])
	var tier:= WorldMap.tier_at(Run.act, row)
	var encounter: Array = barrow_roster(tier, WorldMap.max_enemies_at(Run.act, row))
	var contract:= Contracts.make_at(L.t("quest.barrow"), encounter, Contracts.DANGEROUS, tier, WorldMap.depth_at(Run.act, row), WorldMap.is_late(Run.act))
	contract["leader"] = encounter.find(BARROW_LEADER)
	contract["barrow"] = { "tier": tier }
	contract["no_surrender"] = true
	contract["step"] = node["contract"].get("step", row + 1)
	node["contract"] = contract
	node["barrow"] = true



const BARROW_LEADER:= "bw_golden_corpse"
const BARROW_MARTYR:= "bw_martyr"
const BARROW_TYPES:= [BARROW_LEADER, BARROW_MARTYR]
static func barrow_roster(tier: int, max_enemies: int) -> Array:
	var encounter: Array = [BARROW_MARTYR, BARROW_MARTYR, BARROW_LEADER]
	var pool: Array = EnemyTypes.faction_pool("undead").filter(func(id):
		var type: Dictionary = EnemyTypes.TYPES[id]
		return EnemyTypes.slot_of(id) == "back" and not type.get("special", false) and not type.get("solo", false) and not type.get("magic", false))
	var close: Array = pool.filter(func(id): return int(EnemyTypes.TYPES[id]["tier"]) == tier)
	if close.is_empty():
		var below: Array = pool.filter(func(id): return int(EnemyTypes.TYPES[id]["tier"]) < tier)
		close = below if not below.is_empty() else pool
	var backs: int = 2 if maxi(max_enemies, 4) >= 5 and randi() % 2 == 0 else 1
	for n in backs:
		if not close.is_empty():
			encounter.append(close.pick_random())
	return encounter





static func duel_tier(round_no: int, merc_tier: int) -> int:
	var row: Array = DUEL_TABLE[clampi(duel_level(round_no) - 1, 0, DUEL_TABLE.size() - 1)]
	return clampi(merc_tier + int(row[0]), 1, Contracts.MAX_TIER)



static func duel_type(poster: Dictionary, merc_tier: int) -> String:
	if int(poster.get("round", 1)) >= duel_wins_needed():
		return poster.get("foe_type", GOTTFRIED)
	return MercTypes.LINES[poster.get("line", "盾")][duel_tier(int(poster.get("round", 1)), merc_tier) - 1]



static func duel_foe_line(poster: Dictionary, merc_tier: int = 0) -> String:
	var round_no: int = int(poster.get("round", 1))
	var job: String = L.t("quest.duel.swordmaster") if round_no >= duel_wins_needed() else (EnemyTypes.type_name(duel_type(poster, merc_tier)) if merc_tier > 0 else L.t("quest.duel.line_soldier", { "line": MercTypes.line_name(poster.get("line", "盾")) }))
	var called: String = MercTypes.shown_name(poster.get("foe_name", "")) if poster.get("foe_epithet", "") == "" else L.t("quest.duel.called", { "epithet": L.shown(poster["foe_epithet"]), "name": MercTypes.shown_name(poster.get("foe_name", "")) })
	return L.t("quest.duel.foe_line", { "round": round_no, "name": called, "job": job })



static func fifth_foe() -> String:
	return RODERICH if Battle.party.any(func(merc): return merc.notable == GOTTFRIED_NOTABLE) else GOTTFRIED



static func start_duel(town: Dictionary, index: int, merc: Merc) -> bool:
	if block_reason(town, index) != "" or merc == null or merc.is_dead() or merc not in Battle.party:
		return false
	var poster: Dictionary = posters(town)[index]
	if poster["kind"] != DUEL:
		return false
	var round_no: int = int(poster.get("round", 1))
	var row: Array = DUEL_TABLE[clampi(duel_level(round_no) - 1, 0, DUEL_TABLE.size() - 1)]
	var tier:= duel_tier(round_no, merc.tier)
	var scale: float = float(row[2]) * (float(row[3]) if merc.tier >= Contracts.MAX_TIER and int(row[0]) > 0 else 1.0)
	var type_id:= duel_type(poster, merc.tier)
	var crowns: Array = Crowns.roll(type_id, int(row[1])) if int(row[1]) > 0 else []
	# 一騎打ちに「賞金首」の冠は合わないので、出たら引き直す
	for k in 8:
		if not crowns.has("bounty"):
			break
		crowns = Crowns.roll(type_id, int(row[1]))
	crowns.erase("bounty")
	var called: String = MercTypes.shown_name(poster.get("foe_name", "")) if poster.get("foe_epithet", "") == "" else "%s%s" % [L.shown(poster["foe_epithet"]), MercTypes.shown_name(poster["foe_name"])]
	poster["taken"] = true
	town["duel_done"] = true
	Run.duelist = Battle.party.find(merc)
	Run.contract = { "name": L.t("quest.duel.contract"), "faction": EnemyTypes.TYPES[type_id]["faction"], "encounter": [type_id], "skulls": Contracts.NORMAL,
		"reward": 0, "merit": 0, "weapons": {}, "drops": {}, "duel": true,
		"town_duel": { "round": round_no, "tier": tier, "crowns": crowns, "scale": scale, "name": called, "wrath": round_no >= duel_wins_needed(), "foe_type": type_id,
			"town": [town.get("row", -1), town.get("col", -1)], "line": duel_foe_line(poster, merc.tier) } }
	Run.camp_state = {}
	Run.place = "battle"
	Records.note_quest(DUEL, false)
	return true



static func setup_duel_foe(enemy: Enemy, info: Dictionary) -> void:
	var tier: int = int(info.get("tier", enemy.tier))
	enemy.tier = tier
	enemy.display_name = str(info.get("name", enemy.display_name))
	# 町の一騎打ち：何戦目かで決まった強さ（HP・装甲）と、連撃→通常→溜め→大技 の決まった動き
	var round_no: int = clampi(duel_level(int(info.get("round", 1))), 1, DUEL_STATS.size())
	var stats: Array = DUEL_STATS[round_no - 1]
	enemy.max_hp = int(stats[0])
	enemy.hp = enemy.max_hp
	enemy.armor = int(stats[1])
	enemy.base_armor = enemy.armor
	# 何戦目かで動きの並びを少しずつ変える（5戦目は 連撃→通常→溜め→大技）
	var acts:= {
		"combo": { "damage": int(stats[2]), "hits": DUEL_COMBO_HITS, "label": "quest.duel.act.combo" },
		"normal": { "damage": int(stats[3]) },
		"windup": { "windup": true, "label": "enemy.act.gather_label" },
		"big": { "damage": int(stats[4]), "label": "quest.duel.act.big" },
		"guard": { "block": int(stats[5]), "label": "quest.duel.act.guard" },
		"guard_up": { "block": int(stats[5]), "self_statuses": { "strength": 2 }, "label": "quest.duel.act.guard_up" },
	}
	enemy.pattern = []
	for key in DUEL_PATTERNS[round_no - 1]:
		enemy.pattern.append(Dictionary(acts[key]).duplicate(true))
	if not info.get("crowns", []).is_empty():
		enemy.give_crowns(info["crowns"])
	enemy.no_surrender = true
	if info.get("wrath", false):
		enemy.counter = "wrath"
		enemy.counter_light = true



static func finish_duel(info: Dictionary, merc: Merc, won: bool) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not won:
		lines.append(L.t("quest.duel.lost", { "name": MercTypes.shown_name(merc.display_name) }))
		Run.duel_wins = 0
		Run.duel_next = false
		return lines
	Run.duel_wins += 1
	Run.duel_best = maxi(Run.duel_best, Run.duel_wins)
	Records.note_duel_streak(Run.duel_wins)
	var prize:= duel_prize(Run.duel_wins)
	Run.earn(BOOK, prize)
	if not merc.undead:
		merc.merit += 1
	Records.note_quest(DUEL, true)
	lines.append(L.t("quest.duel.won", { "wins": Run.duel_wins, "need": duel_wins_needed(), "prize": prize, "name": MercTypes.shown_name(merc.display_name) }))

	lines.append(L.t("quest.duel.shortcut", { "text": WorldMap.gain_shortcut() }))
	if Run.duel_wins >= duel_wins_needed():

		Run.quest_prizes = duel_prize_offers()
		Run.quest_prize_title = L.t("quest.duel.prize_title")

		if not Notables.has(merc.notable) and merc.epithet == "":
			var plain:= merc.display_name
			merc.set_epithet(DUEL_EPITHET)
			lines.append(L.t("quest.duel.epithet", { "plain": MercTypes.shown_name(plain), "called": merc.called() }))
			lines.append_array(Records.note_epithet(DUEL_EPITHET))
		Run.quest_fame += DUEL_FAME
		Deeds.note(Deeds.DUEL, merc, str(info.get("name", "")))
		lines.append(L.t("quest.duel.five", { "n": duel_wins_needed(), "fame": DUEL_FAME }))

		if info.get("foe_type", GOTTFRIED) == GOTTFRIED:
			Records.note_gottfried_beaten()
			Run.gottfried_now = true
			lines.append(L.t("quest.duel.gottfried", { "line": L.t(GOTTFRIED_PARTING) }))
		Run.duel_wins = 0
		Run.duel_next = false
	else:
		Run.duel_next = true
		if Run.quick and _next_duel_here(info.get("town", [-1, -1])):
			lines.append(L.t("quest.duel.next_here"))
		else:
			lines.append(L.t("quest.duel.next"))
	return lines



# クイックモードは町が少ないので、勝てば同じ町ですぐ次の相手に挑める（貼り紙を次の相手に替える）
static func _next_duel_here(at: Array) -> bool:
	var town:= WorldMap.node_at(int(at[0]), int(at[1]))
	var list: Array = town.get("posters", [])
	for i in list.size():
		if list[i].get("kind", "") == DUEL:
			list[i] = _duel_poster(_used_names())
			town["duel_done"] = false
			return true
	return false


static func duel_prize_offers() -> Array:
	var offers:= []
	if DUEL_CUP not in Run.supplies:
		offers.append({ "kind": "supply", "id": DUEL_CUP })
	var pool:= []
	for id in Equipment.ITEMS:
		if Equipment.ITEMS[id]["quality"] == Equipment.MASTERWORK and not Equipment.ITEMS[id].get("unique", false) and not Equipment.line_closed(id):
			pool.append({ "kind": "gear", "id": id })
	for id in Supplies.of_rarity(Supplies.BOSS):
		if id != Supplies.WRIT and id not in Run.supplies:
			pool.append({ "kind": "supply", "id": id })
	pool.shuffle()
	for offer in pool:
		if offers.size() >= 3:
			break
		offers.append(offer)
	return offers





const GRAVE_GRADES:= [Grades.FINE, Grades.RARE, Grades.RARE, Grades.RARE]
const GRAVE_MASTER_CHANCE:= 20
static func grave_prize_offers() -> Array:
	var act:= clampi(Run.act, 0, GRAVE_GRADES.size() - 1)
	var grade: String = GRAVE_GRADES[act]
	var offers:= []
	if act >= 2 and randi() % 100 < GRAVE_MASTER_CHANCE:
		var masters: Array = rare_barrow_pool().filter(func(offer): return offer["grade"] == Grades.MASTER)
		if not masters.is_empty():
			offers.append(masters.pick_random())
	var at: int = Grades.ORDER.find(grade)
	while offers.size() < 3 and at >= 0:
		var pool: Array = rare_barrow_pool().filter(func(offer): return offer["grade"] == Grades.ORDER[at] and not offers.any(func(one): return one["id"] == offer["id"]))
		pool.shuffle()
		for offer in pool:
			if offers.size() >= 3:
				break
			offers.append(offer)
		at -= 1
	return offers.map(func(offer): return { "kind": offer["kind"], "id": offer["id"] })



static func rare_barrow_pool() -> Array:
	var pool:= []
	for id in Equipment.barrow_items():
		if Equipment.is_barrow_rare(id) and id not in Run.grave_taken:
			pool.append({ "kind": "gear", "id": id, "grade": Grades.of_item(id) })
	for id in Supplies.of_rarity(Supplies.BARROW):
		if id not in Run.grave_taken and id not in Run.supplies:
			pool.append({ "kind": "supply", "id": id, "grade": Grades.of_supply(id) })
	for id in Fittings.FITTINGS:
		if Fittings.is_barrow(id) and id not in Run.grave_taken:
			pool.append({ "kind": "fitting", "id": id, "grade": Fittings.grade_of(id) })
	return pool



static func take_prize(index: int) -> String:
	if index < 0 or index >= Run.quest_prizes.size():
		return ""
	var offer: Dictionary = Run.quest_prizes[index]
	var text:= ""
	match offer["kind"]:
		"supply":
			Supplies.gain(offer["id"])
			text = Supplies.supply_name(offer["id"])

		"fitting":
			Run.fittings.append(offer["id"])
			Records.note_fitting(offer["id"])
			text = Fittings.fitting_name(offer["id"])

		"relic":
			text = Relics.gain(offer["id"])
		_:
			Run.stash.append(offer["id"])
			Records.note_relic(offer["id"])
			text = Equipment.item_name(offer["id"])

	if Equipment.is_barrow_rare(offer["id"]) or Supplies.is_barrow(offer["id"]) or Fittings.is_barrow(offer["id"]):
		Run.grave_taken.append(offer["id"])

	Relics.forge_all()
	Run.quest_prizes = []
	Run.quest_prize_title = ""
	return text





static func complete(entry: Dictionary, extra: int = 0) -> String:
	Run.quests.erase(entry)
	var pay: int = maxi(int(entry.get("reward", 0)) - int(entry.get("deposit", 0)), 0) + extra
	if pay > 0:
		Run.earn(BOOK_DIRTY if is_dirty(entry["kind"]) else BOOK, pay)
	Records.note_quest(entry["kind"], true)
	if is_dirty(entry["kind"]):
		note_dirty(entry["kind"], str(entry.get("town_name", "")))
	var text:= L.t("quest.done", { "name": entry["name"] })
	if pay > 0:
		text = L.t("quest.done_rest" if entry.get("deposit", 0) > 0 else "quest.done_pay", { "name": entry["name"], "pay": pay })

	if entry["kind"] in SHORTCUT_KINDS:
		text += L.t("quest.with_shortcut", { "text": WorldMap.gain_shortcut() })
	return text



const SHORTCUT_KINDS:= [COURIER, ESCORT]



static func fail(entry: Dictionary, why: String) -> String:
	Run.quests.erase(entry)
	_unhook(entry)
	return L.t("quest.failed", { "name": entry["name"], "why": why })



static func note_dirty(kind: String, town_name: String = "") -> void:
	if not Run.dirty_done.any(func(one): return one.get("kind", "") == kind):
		Run.dirty_done.append({ "kind": kind, "town": town_name })



static func _unhook(entry: Dictionary) -> void:
	var node:= {}
	if entry.has("row") and int(entry.get("act", -1)) == Run.act:
		node = WorldMap.node_at(int(entry["row"]), int(entry["col"]))
	if node.is_empty():
		return
	var contract: Dictionary = node.get("contract", {})
	if contract.get("bounty", {}).get("quest", -1) == entry["id"]:
		contract["bounty"]["state"] = "missed"
	for key in ["defend", "rescue", "witness", "grave"]:
		if contract.get(key, {}).get("id", -1) == entry["id"]:
			contract.erase(key)
			if key == "rescue":
				var at: int = contract["encounter"].find(HOSTAGE_TYPE)
				if at >= 0:
					_remove_enemy(contract, at)
	if node.get("quest", {}).get("id", -1) == entry["id"]:
		node.erase("quest")



static func _remove_enemy(contract: Dictionary, at: int) -> void:
	var encounter: Array = contract["encounter"]
	encounter.remove_at(at)
	for key in ["weapons", "drops"]:
		if contract.has(key):
			var moved:= {}
			for index in contract[key]:
				if int(index) == at:
					continue
				moved[int(index) - (1 if int(index) > at else 0)] = contract[key][index]
			contract[key] = moved
	for key in ["elite", "crowned", "revenant", "bounty", "witness"]:
		if contract.has(key) and int(contract[key].get("index", -1)) > at:
			contract[key]["index"] = int(contract[key]["index"]) - 1
	for more: Dictionary in contract.get("elite_more", []):
		if int(more["index"]) > at:
			more["index"] = int(more["index"]) - 1





# 「口約束を破った団」は無くした：依頼を自分からやめても罰は無い
static func counts_as_broken(entry: Dictionary) -> bool:
	return false



static func cancel_text(entry: Dictionary) -> String:
	var lines:= [L.t("quest.cancel.ask", { "name": entry["name"] })]
	if counts_as_broken(entry):
		var next: int = Run.broken_deals + 1
		lines.append(L.t("quest.cancel.deposit", { "name": L.t(BROKEN_NAME), "count": next }))
		lines.append(L.t("quest.cancel.step", { "count": next, "penalty": L.t(BROKEN_STEPS[mini(next, BROKEN_STEPS.size()) - 1]) }))
	elif entry["kind"] == LEND:
		lines.append(L.t("quest.cancel.lend", { "name": MercTypes.shown_name(entry.get("merc", "")) }))
	elif is_dirty(entry["kind"]) and entry.get("started", false):
		lines.append(L.t("quest.cancel.started"))
	else:
		lines.append(L.t("quest.cancel.no_deposit"))
	return "\n".join(lines)



static func cancel(id: int) -> String:
	var entry:= find(id)
	if entry.is_empty():
		return ""
	var text:= L.t("quest.cancel.done", { "name": entry["name"] })
	if entry["kind"] == LEND:

		entry["battles"] = 0
		entry["cancelled"] = true
		_unhook(entry)
		return text + L.t("quest.cancel.lend_back", { "name": MercTypes.shown_name(entry.get("merc", "")) })
	Run.quests.erase(entry)
	_unhook(entry)
	if entry["kind"] == COURIER:
		_drop_parcel(entry)
	if counts_as_broken(entry):
		Run.broken_deals += 1
		if Run.broken_deals == 1:
			Run.quest_ban_left += 2
		text += L.t("quest.cancel.broken", { "name": L.t(BROKEN_NAME), "count": Run.broken_deals, "penalty": L.t(BROKEN_STEPS[mini(Run.broken_deals, BROKEN_STEPS.size()) - 1]) })
	return text






static func arrive_town(node: Dictionary) -> Dictionary:
	var lines: PackedStringArray = []

	for entry in held_of(COURIER):
		if entry.get("dest", []) == [node.get("row", -1), node.get("col", -1)] and int(entry.get("act", -1)) == Run.act:
			if parcel_held(entry):
				_drop_parcel(entry)
				entry["town_name"] = Trade.town_name(node)
				lines.append(complete(entry))
			else:
				lines.append(fail(entry, L.t("quest.fail.parcel")))

	for entry in Run.quests.duplicate():
		if entry["kind"] in [LEND, RAID] or entry.get("state", "") == "captured":
			continue
		entry["towns"] = int(entry.get("towns", TOWNS)) - 1
		if entry["towns"] <= 0:
			if entry["kind"] == COURIER:
				_drop_parcel(entry)
			Run.quests.erase(entry)
			_unhook(entry)
			lines.append(L.t("quest.expired", { "name": entry["name"] }))

	if Run.quest_ban_left > 0:
		node["quest_ban"] = true
		Run.quest_ban_left -= 1

	if Run.pursuer_towns > 0:
		Run.pursuer_towns -= 1

	var wanted_fight:= false
	if Run.wanted_towns > 0:
		Run.wanted_towns -= 1
		wanted_fight = true
		if Run.wanted_towns == 0:
			lines.append(L.t("quest.wanted.last"))
	_add_note(lines)

	for entry in held_of(RAID):
		if entry.get("from", []) != [node.get("row", -1), node.get("col", -1)]:
			entry["started"] = true
			entry["town_name"] = Trade.town_name(node)
			Run.guard_towns = TOWNS
			node["raid"] = entry["id"]
			return guard_contract(node, true)

	if Run.guard_towns > 0:
		Run.guard_towns -= 1
		node["guard_markup"] = GUARD_PRICE
		return guard_contract(node, false)
	if wanted_fight or Run.broken_deals >= 4:
		return guard_contract(node, false)
	return {}


static func _add_note(lines: PackedStringArray) -> void:
	if lines.is_empty():
		return
	Run.quest_note = "\n".join(lines) if Run.quest_note == "" else Run.quest_note + "\n" + "\n".join(lines)



static func guard_contract(node: Dictionary, raid: bool) -> Dictionary:
	var row: int = clampi(int(node.get("row", 0)), 0, WorldMap.ROWS - 1)
	var tier:= WorldMap.tier_at(Run.act, row)
	var contract:= Contracts.make_fight(tier, Contracts.DANGEROUS, WorldMap.depth_at(Run.act, row), WorldMap.max_enemies_at(Run.act, row),
		false, WorldMap.is_late(Run.act), "human", Run.act + 1, true)
	contract["name"] = L.t("quest.town_guard")
	contract["reward"] = 0
	contract["merit"] = 0
	contract["weapons"] = {}
	contract["drops"] = {}
	contract.erase("fitting")
	contract["no_surrender"] = true
	contract["step"] = row + 1
	contract["town_guard"] = { "row": node.get("row", -1), "col": node.get("col", -1), "raid": raid }
	return contract



static func price_percent() -> int:
	if not Market.in_town():
		return 100
	var percent:= 100
	if Run.broken_deals >= 2:
		percent = BROKEN_PRICE
	percent = maxi(percent, int(Market.town().get("guard_markup", 100)))
	return percent



static func town_price(price: int) -> int:
	var percent:= price_percent()
	return (price * percent + 99) / 100 if percent != 100 else price



static func barred(node: Dictionary) -> bool:
	return node.get("barred", false)





static func arrive_fight(node: Dictionary) -> void:
	var contract: Dictionary = node.get("contract", {})
	if contract.has("witness"):
		var entry:= find(int(contract["witness"]["id"]))
		if not entry.is_empty():
			entry["started"] = true
			Run.pursuer_towns = TOWNS



static func arrive_event(node: Dictionary) -> String:
	var mark: Dictionary = node.get("quest", {})
	if mark.is_empty():
		return ""
	var entry:= find(int(mark.get("id", -1)))
	node.erase("quest")
	if entry.is_empty():
		return ""
	if entry["kind"] == SCOUT:
		var lines: PackedStringArray = [complete(entry)]
		var rumor:= Rumors.hear(node)
		if not rumor.is_empty():
			lines.append(L.t("quest.scout_rumor", { "text": Rumors.plain(rumor) }))

		var stone:= Relics.on_scout_done(entry)
		if stone != "":
			lines.append(stone)
		_add_note(lines)
		return ""
	if entry["kind"] == WELL:
		entry["started"] = true
		return WELL_EVENT
	return ""



static func poison_well() -> PackedStringArray:
	var lines: PackedStringArray = []
	for entry in held_of(WELL):
		if entry.get("started", false):
			lines.append(complete(entry))
	for merc in Battle.party:
		if not merc.undead:
			merc.nightmares += 1
			merc.refresh_cards()
	lines.append(L.t("quest.well_nightmare"))
	return lines





static func escort_for(contract: Dictionary) -> Dictionary:
	if contract.get("duel", false):
		return {}
	for entry in held_of(ESCORT):
		if not entry.get("done_battle", false):
			return entry
	return {}



static func make_client(entry: Dictionary) -> Merc:
	var client:= Merc.new("peasant", L.t("quest.client_name"))
	client.display_name = L.t("quest.client_name")
	client.escort = true
	client.max_hp = int(entry.get("hp", ESCORT_HP[0]))
	client.hp = client.max_hp
	client.armor = 0
	client.cards = {}
	return client



static func pursuer_joins(contract: Dictionary) -> bool:
	return Run.pursuer_towns > 0 and not contract.get("duel", false) and not contract.has("boss") and not contract.has("gate") \
		and not contract.has("witness") and not contract.has("town_guard") and not contract.has("leader")



static func scale_pursuer(enemy: Enemy, tier: int) -> void:
	tier = clampi(tier, 1, Contracts.MAX_TIER)
	enemy.tier = tier
	enemy.apply_power(DUEL_REF_HP[tier - 1] / float(DUEL_REF_HP[2]), DUEL_REF_HIT[tier - 1] / float(DUEL_REF_HIT[2]))




static func place_after_battle(contract: Dictionary, won: bool) -> String:
	if contract.has("town_duel"):
		return "site"
	var guard: Dictionary = contract.get("town_guard", {})
	if not guard.is_empty() and won and not guard.get("raid", false):
		var town:= WorldMap.node_at(int(guard.get("row", -1)), int(guard.get("col", -1)))
		if not town.is_empty() and not barred(town):
			Market.enter_town(town)
			return "site"
	return "camp"




static func after_battle(contract: Dictionary, info: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var won: bool = info.get("won", false)

	var escort:= find(int(info.get("escort_id", -1)))
	if not escort.is_empty():
		var client = info.get("client")
		if won and client != null and not client.is_dead():
			lines.append(complete(escort))
		else:
			lines.append(fail(escort, L.t("quest.fail.client_fell") if client != null and client.is_dead() else L.t("quest.fail.client_lost")))

	if contract.has("defend"):
		var defend:= find(int(contract["defend"]["id"]))
		if not defend.is_empty():
			lines.append(complete(defend) if won else fail(defend, L.t("quest.fail.no_hold")))

	if contract.has("rescue"):
		var rescue:= find(int(contract["rescue"]["id"]))
		if not rescue.is_empty():
			if won and info.get("hostage_alive", false):
				lines.append(complete(rescue))
				lines.append_array(_hostage_joins())
			else:
				lines.append(fail(rescue, L.t("quest.fail.hostage_fell") if not info.get("hostage_alive", false) else L.t("quest.fail.no_rescue")))

	if contract.has("witness"):
		var witness:= find(int(contract["witness"]["id"]))
		if not witness.is_empty():
			lines.append(complete(witness) if won and info.get("witness_dead", false) else fail(witness, L.t("quest.fail.witness_fled")))

	if contract.has("ruin"):
		lines.append_array(Relics.after_ruin(contract, won))

	if contract.has("grave"):
		var grave:= find(int(contract["grave"]["id"]))
		if not grave.is_empty():
			if won:
				lines.append(complete(grave))
				Run.quest_prizes = grave_prize_offers()
				Run.quest_prize_title = L.t("quest.barrow_prize_title")
				lines.append(L.t("quest.barrow_prize"))
				if WHISPER not in Run.supplies:
					Supplies.gain(WHISPER)
					lines.append(L.t("quest.barrow_curse", { "name": Supplies.supply_name(WHISPER) }))
			else:
				lines.append(fail(grave, L.t("quest.fail.barrow_retreat")))

	var guard: Dictionary = contract.get("town_guard", {})
	if not guard.is_empty():
		var town:= WorldMap.node_at(int(guard.get("row", -1)), int(guard.get("col", -1)))
		if guard.get("raid", false):
			var raid:= find(int(town.get("raid", -1)))
			town["barred"] = true
			if not raid.is_empty():
				if won:
					lines.append_array(loot_town(town))
					lines.append(complete(raid))
				else:
					lines.append(fail(raid, L.t("quest.fail.guards")))
		elif not won:
			town["barred"] = true
			lines.append(L.t("quest.guards_barred", { "town": Trade.town_name(town) }))

	for entry in held_of(HUNT):
		var gained:= 0
		for enemy in info.get("defeated", []):
			if enemy.faction == entry.get("faction", "") and not enemy.fled and not enemy.surrendered and not enemy.hostage:
				gained += 1
		if gained > 0:
			entry["count"] = int(entry.get("count", 0)) + gained
			if int(entry["count"]) >= int(entry.get("need", 99)):
				lines.append(complete(entry))
			else:
				lines.append(L.t("quest.hunt_progress", { "name": entry["name"], "count": entry["count"], "need": entry["need"] }))

	for entry in held_of(COURIER):
		if entry.get("parcel", "") == "stolen":
			lines.append(fail(entry, L.t("quest.fail.parcel_stolen")))

	if not contract.get("duel", false):
		for entry in held_of(LEND):
			entry["battles"] = maxi(int(entry.get("battles", 0)) - 1, 0)
	return lines



# 直前の戦いで、助けた人質が団に入ったときの傭兵（勝利の画面が札を出すのに使う）
static var joined_hostage: Merc = null


static func _hostage_joins() -> PackedStringArray:
	var lines: PackedStringArray = []
	if randi() % 100 >= HOSTAGE_JOIN:
		return lines
	if Battle.party.size() + lent_count() >= Run.max_party():
		lines.append(L.t("quest.hostage_full"))
		return lines
	var taken:= Battle.party.map(func(one): return one.display_name)
	var names: Array = MercTypes.NAMES.filter(func(one): return one not in taken)
	var merc:= Merc.new(MercTypes.LINES[MercTypes.BASE_LINES.pick_random()][0], names.pick_random() if not names.is_empty() else MercTypes.NAMES.pick_random())
	var good: Array = Traits.TRAITS.keys().filter(func(id): return Traits.TRAITS[id]["good"])
	if not good.is_empty():
		merc.set_trait(good.pick_random())
	merc.set_look(MercTypes.roll_look())
	merc.history["joined"] = L.t("quest.hostage_joined_at", { "where": (WorldMap.story_where() if not Run.map.is_empty() else "") })
	Battle.party.append(merc)
	joined_hostage = merc
	Records.note_merc(merc)
	lines.append(L.t("quest.hostage_joined", { "name": MercTypes.shown_name(merc.display_name) }))
	return lines



static func loot_town(town: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var worth:= 0
	var taken: PackedStringArray = []
	for kind in [Market.GEAR, Market.FITTING, Market.SUPPLY]:
		var shelf: Array = town.get(Market.SHELF[kind], [])
		var order:= []
		for i in shelf.size():
			if shelf[i] != "" and shelf[i] != Supplies.LICENSE:
				order.append(i)
		order.sort_custom(func(a, b): return Market.list_price(kind, shelf[a]) > Market.list_price(kind, shelf[b]))
		for n in order.size():
			if n % 2 != 0:
				continue
			var id: String = shelf[order[n]]
			if kind == Market.SUPPLY and id in Run.supplies:
				continue
			worth += Market.list_price(kind, id)
			match kind:
				Market.GEAR:
					Run.stash.append(id)
					taken.append(Equipment.item_name(id))
				Market.FITTING:
					Run.fittings.append(id)
					Records.note_fitting(id)
					taken.append(Fittings.fitting_name(id))
				Market.SUPPLY:
					Supplies.gain(id)
					taken.append(Supplies.supply_name(id))
			shelf[order[n]] = ""
	var items: Dictionary = town.get("items", {})
	for id in items.keys():
		var left: int = int(items[id])
		var grab: int = (left + 1) / 2
		for n in grab:
			Consumables.gain(id)
			worth += Consumables.list_price(id)
		items[id] = left - grab
		if grab > 0:
			taken.append("%s ×%d" % [Consumables.item_name(id), grab])
	var good:= Trade.local_good(town)
	if good != "":
		var loads: int = maxi(Trade.room() / 2, 0)
		for n in loads:
			Run.cargo.append({ "id": good, "act": Run.act, "how": Trade.DROP })
			worth += Trade.base_price(good)
		if loads > 0:
			taken.append("%s ×%d" % [Trade.good_name(good), loads])
	if worth > 0:
		Run.book_only(BOOK_LOOT, worth)
	lines.append(L.t("quest.raid_loot", { "worth": worth, "list": L.t("quest.sep.list").join(taken) if not taken.is_empty() else L.t("quest.raid_nothing") }))
	return lines




static func parcel_held(entry: Dictionary) -> bool:
	return entry.get("parcel", "") == "held"



static func parcel_slots() -> int:
	var used:= 0
	for entry in held_of(COURIER):
		if parcel_held(entry):
			used += PARCEL_SLOTS
	return used


static func _drop_parcel(entry: Dictionary) -> void:
	entry["parcel"] = "gone"



static func steal_parcel() -> Dictionary:
	for entry in held_of(COURIER):
		if parcel_held(entry):
			entry["parcel"] = "stolen"
			return { "id": PARCEL, "quest": entry["id"] }
	return {}



static func parcel_back(taken: Dictionary) -> void:
	var entry:= find(int(taken.get("quest", -1)))
	if not entry.is_empty() and entry.get("parcel", "") == "stolen":
		entry["parcel"] = "held"






static func check_routes() -> PackedStringArray:
	var lines: PackedStringArray = []
	for entry in Run.quests.duplicate():
		var target:= target_of(entry)
		if target.is_empty() or target == WorldMap.current() or not passed(target):
			continue
		if entry["kind"] == COURIER:
			_drop_parcel(entry)
		Run.quests.erase(entry)
		_unhook(entry)
		lines.append(L.t("quest.no_road", { "name": entry["name"] }))
	return lines




static func target_of(entry: Dictionary) -> Dictionary:
	if int(entry.get("act", -1)) != Run.act or entry.get("state", "") == "captured" or Run.map.is_empty():
		return {}
	var node:= {}
	if entry["kind"] == COURIER:
		var dest: Array = entry.get("dest", [])
		if dest.size() >= 2:
			node = WorldMap.node_at(int(dest[0]), int(dest[1]))
	elif entry.has("row") and entry["kind"] != RAID:
		node = WorldMap.node_at(int(entry["row"]), int(entry["col"]))
	if node.is_empty() or Bounties.visited(node):
		return {}
	return node




static func passed(node: Dictionary, from: Dictionary = {}) -> bool:
	if node.is_empty() or Run.map.is_empty():
		return false
	var here_node: Dictionary = from if not from.is_empty() else WorldMap.current()
	if here_node.is_empty():
		return false
	return int(node.get("row", -1)) <= int(here_node.get("row", -1)) and node != here_node



static func lost_by(node: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	if node.is_empty() or int(node.get("row", -1)) >= WorldMap.rows_count():
		return lines
	for entry in Run.quests:
		var target:= target_of(entry)
		if not target.is_empty() and target != node and passed(target, node):
			lines.append(L.t("quest.lost_by", { "name": entry["name"] }))
	return lines




static func need_way_by(node: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	if node.is_empty() or int(node.get("row", -1)) >= WorldMap.rows_count():
		return lines
	var ahead:= Bounties.reachable_from(node)
	for entry in Run.quests:
		var target:= target_of(entry)
		if not target.is_empty() and target != node and not passed(target, node) and target not in ahead:
			lines.append(L.t("quest.need_way", { "name": entry["name"], "count": Run.shortcuts }))
	return lines



static func needs_way(node: Dictionary) -> bool:
	return not node.is_empty() and not Bounties.visited(node) and not passed(node) and node not in Bounties.reachable_now()



static func side_word(node: Dictionary) -> String:
	var row: int = int(node.get("row", -1))
	if Run.map.is_empty() or row < 0 or row >= WorldMap.rows_count():
		return ""
	var nodes: Array = Run.map["rows"][row]
	if nodes.size() <= 1 or node not in nodes:
		return ""
	var order: Array = nodes.duplicate()
	order.sort_custom(func(a, b): return int(a.get("lane", a.get("col", 0))) < int(b.get("lane", b.get("col", 0))))
	var at: float = float(order.find(node)) / float(order.size() - 1)
	if at < 0.34:
		return L.t("quest.side.left")
	if at > 0.66:
		return L.t("quest.side.right")
	return L.t("quest.side.middle")



static func map_spots(info: Dictionary) -> Array:
	var spots:= []
	if Run.map.is_empty() or int(info.get("act", Run.act)) != Run.act:
		return spots
	if info.has("row") and info.get("kind", "") != RAID:
		var node:= WorldMap.node_at(int(info["row"]), int(info["col"]))
		if not node.is_empty():
			spots.append(node)
	var dest: Array = info.get("dest", [])
	if dest.size() >= 2:
		var town:= WorldMap.node_at(int(dest[0]), int(dest[1]))
		if not town.is_empty() and town not in spots:
			spots.append(town)
	return spots





static func return_lent() -> PackedStringArray:
	var lines: PackedStringArray = []
	for entry in held_of(LEND):
		if int(entry.get("battles", 0)) > 0:
			continue
		var merc:= SaveGame.unpack_merc(entry.get("pack", {}))
		Battle.party.append(merc)
		if entry.get("cancelled", false):
			Run.quests.erase(entry)
			lines.append(L.t("quest.lend.back_cancel", { "name": MercTypes.shown_name(merc.display_name) }))
			continue
		if not merc.undead:
			merc.merit += LEND_MERIT
		lines.append(complete(entry))
		lines.append(L.t("quest.lend.back", { "name": MercTypes.shown_name(merc.display_name), "amount": LEND_MERIT }))
	return lines



static func lent_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	for entry in held_of(LEND):
		lines.append(L.tn("quest.lend.line", int(entry.get("battles", 0)), { "name": MercTypes.shown_name(entry.get("merc", "")), "count": int(entry.get("battles", 0)) }))
	return lines



static func lent_count() -> int:
	return held_of(LEND).size()





static func line_of(entry: Dictionary) -> String:
	var kind: String = entry["kind"]
	var parts:= [named_line(kind, entry["name"]) if kind != BOUNTY else L.t("quest.line.bounty", { "name": entry["name"] })]
	match kind:
		HUNT:
			parts.append(L.t("quest.line.count", { "count": int(entry.get("count", 0)), "need": int(entry.get("need", 0)) }))
		LEND:
			parts.append(L.tn("quest.line.battles", int(entry.get("battles", 0)), { "count": int(entry.get("battles", 0)) }))
		COURIER:
			parts.append(L.t("quest.line.dest", { "town": entry.get("dest_name", "") }))
			if entry.get("parcel", "") == "stolen":
				parts.append(L.t("quest.line.stolen"))
	if entry.get("state", "") == "captured":
		parts.append(L.t("quest.line.captive"))
	elif kind not in [LEND, RAID]:
		parts.append(L.tn("quest.line.towns", int(entry.get("towns", TOWNS)), { "count": int(entry.get("towns", TOWNS)) }))
	return L.t("quest.sep.wide").join(parts)




static func detail(entry: Dictionary) -> String:
	var lines:= [line_of(entry), goal_text(entry["kind"], entry)]
	if int(entry.get("deposit", 0)) > 0:
		lines.append(L.t("quest.detail.deposit", { "deposit": entry["deposit"], "rest": int(entry["reward"]) - int(entry["deposit"]) }))
	elif int(entry.get("reward", 0)) > 0:
		lines.append(L.t("quest.detail.reward", { "reward": int(entry["reward"]) }))

	if entry["kind"] in SHORTCUT_KINDS:
		lines.append(L.t("quest.detail.shortcut"))
	if penalty_text(entry["kind"]) != "":
		lines.append(L.t("quest.detail.penalty") + penalty_text(entry["kind"]))
	if entry["kind"] not in [LEND, RAID]:
		lines.append(L.tn("quest.detail.deadline", int(entry.get("towns", TOWNS)), { "count": int(entry.get("towns", TOWNS)) }))
	if flavor_of(entry) != "":
		lines.append(flavor_of(entry))
	return "\n".join(lines)






const HOSTAGE_RULE:= "quest.hostage_rule"


const FLAVORS:= {
	BOUNTY: ["quest.flavors.bounty.0", "quest.flavors.bounty.1",
		"quest.flavors.bounty.2", "quest.flavors.bounty.3"],
	CAPTURE: ["quest.flavors.capture.0", "quest.flavors.capture.1",
		"quest.flavors.capture.2", "quest.flavors.capture.3"],
	ESCORT: ["quest.flavors.escort.0", "quest.flavors.escort.1",
		"quest.flavors.escort.2", "quest.flavors.escort.3"],
	COURIER: ["quest.flavors.courier.0", "quest.flavors.courier.1",
		"quest.flavors.courier.2", "quest.flavors.courier.3"],
	HUNT: ["quest.flavors.hunt.0", "quest.flavors.hunt.1",
		"quest.flavors.hunt.2", "quest.flavors.hunt.3"],
	SCOUT: ["quest.flavors.scout.0", "quest.flavors.scout.1",
		"quest.flavors.scout.2", "quest.flavors.scout.3"],
	DEFEND: ["quest.flavors.defend.0", "quest.flavors.defend.1",
		"quest.flavors.defend.2", "quest.flavors.defend.3"],
	LEND: ["quest.flavors.lend.0", "quest.flavors.lend.1",
		"quest.flavors.lend.2", "quest.flavors.lend.3"],
	RESCUE: ["quest.flavors.rescue.0", "quest.flavors.rescue.1",
		"quest.flavors.rescue.2", "quest.flavors.rescue.3"],
	DUEL: ["quest.flavors.duel.0", "quest.flavors.duel.1",
		"quest.flavors.duel.2", "quest.flavors.duel.3"],
	RAID: ["quest.flavors.raid.0", "quest.flavors.raid.1",
		"quest.flavors.raid.2", "quest.flavors.raid.3"],
	WITNESS: ["quest.flavors.witness.0", "quest.flavors.witness.1",
		"quest.flavors.witness.2", "quest.flavors.witness.3"],
	WELL: ["quest.flavors.well.0", "quest.flavors.well.1",
		"quest.flavors.well.2", "quest.flavors.well.3"],
	GRAVE: ["quest.flavors.grave.0", "quest.flavors.grave.1",
		"quest.flavors.grave.2", "quest.flavors.grave.3"],
}




# 人ではない賞金首（獣・緑肌・死者）のひとこと。人の言い方（男・首・顔）にしない
const BOUNTY_FLAVORS:= {
	"beast": ["quest.flavors.bounty_beast.0", "quest.flavors.bounty_beast.1", "quest.flavors.bounty_beast.2", "quest.flavors.bounty_beast.3"],
	"greenskin": ["quest.flavors.bounty_greenskin.0", "quest.flavors.bounty_greenskin.1", "quest.flavors.bounty_greenskin.2", "quest.flavors.bounty_greenskin.3"],
	"undead": ["quest.flavors.bounty_undead.0", "quest.flavors.bounty_undead.1", "quest.flavors.bounty_undead.2", "quest.flavors.bounty_undead.3"],
}


# 名前から、どの種類の賞金首かを決める（前に貼られた依頼にも効く）
static func bounty_kind(shown: String) -> String:
	for kind in BOUNTY_FLAVORS:
		if Bounties.NAMES[kind].any(func(one): return L.t(one) == shown or one == shown):
			return kind
	return "person"


static func flavor_of(info: Dictionary) -> String:
	var pool: Array = FLAVORS.get(info.get("kind", ""), [])
	if info.get("kind", "") == BOUNTY:
		pool = BOUNTY_FLAVORS.get(bounty_kind(String(info.get("name", ""))), pool)
	if pool.is_empty():
		return ""
	var index: int = int(info["flavor"]) if info.has("flavor") else absi(String(info.get("name", "")).hash())
	return L.t("quest.flavor", { "text": L.t(pool[index % pool.size()]) })



static func goal_text(kind: String, info: Dictionary = {}) -> String:
	match kind:
		BOUNTY:
			return L.t("quest.goal.bounty", { "name": info.get("name", "") })
		CAPTURE:
			return L.t("quest.goal.capture_quick" if Run.quick else "quest.goal.capture")
		ESCORT:
			return L.t("quest.goal.escort")
		COURIER:
			return L.t("quest.goal.courier", { "town": info.get("dest_name", L.t("quest.some_town")) })
		HUNT:
			return L.t("quest.goal.hunt", { "faction": EnemyTypes.faction_name(info.get("faction", ""), L.t("quest.some_faction")), "count": int(info.get("need", hunt_need())) })
		SCOUT:
			return L.t("quest.goal.scout")
		DEFEND:
			return L.t("quest.goal.defend", { "turns": int(info.get("turns", DEFEND_TURNS[act_index()])) })
		LEND:
			return L.t("quest.goal.lend", { "battles": lend_battles() })
		RESCUE:
			return L.t("quest.goal.rescue")
		DUEL:
			return L.t("quest.goal.duel")
		RAID:
			return L.t("quest.goal.raid")
		WITNESS:
			return L.t("quest.goal.witness")
		WELL:
			return L.t("quest.goal.well")
		GRAVE:
			return L.t("quest.goal.grave")
	return ""



static func penalty_text(kind: String) -> String:
	match kind:
		RAID:
			return L.t("quest.penalty.raid")
		WITNESS:
			return L.t("quest.penalty.witness")
		WELL:
			return L.t("quest.penalty.well")
		GRAVE:
			# 祟りの備品は、受ける前に効果も分かるように
			return L.t("quest.penalty.grave") + L.t("quest.penalty.effect", { "text": Supplies.text_of(WHISPER) })
	return ""



static func rule_text(kind: String, info: Dictionary = {}) -> String:
	match kind:
		BOUNTY:
			return L.t("quest.rule.bounty")
		CAPTURE:
			return L.t("quest.rule.capture_quick" if Run.quick else "quest.rule.capture")
		ESCORT:
			return L.t("quest.rule.escort", { "hp": int(info.get("hp", ESCORT_HP[act_index()])) })
		COURIER:
			return L.t("quest.rule.courier", { "slots": PARCEL_SLOTS, "town": info.get("dest_name", L.t("quest.some_town")) })
		HUNT:
			return L.t("quest.rule.hunt", { "faction": EnemyTypes.faction_name(info.get("faction", ""), L.t("quest.some_faction")), "count": int(info.get("need", hunt_need())) })
		SCOUT:
			return L.t("quest.rule.scout")
		DEFEND:
			return L.t("quest.rule.defend", { "turns": int(info.get("turns", DEFEND_TURNS[act_index()])) })
		LEND:
			return L.t("quest.rule.lend", { "battles": lend_battles(), "amount": LEND_MERIT })
		RESCUE:
			return L.t("quest.rule.rescue", { "hp": int(info.get("hp", HOSTAGE_HP[act_index()])) })
		DUEL:
			return L.t("quest.rule.duel")
		RAID:
			return L.t("quest.rule.raid")
		WITNESS:
			return L.t("quest.rule.witness", { "reward": reward_of(WITNESS) })
		WELL:
			return L.t("quest.rule.well", { "reward": reward_of(WELL) })
		GRAVE:
			return L.t("quest.rule.grave", { "reward": reward_of(GRAVE) })
	return ""



static func poster_line(town: Dictionary, poster: Dictionary) -> String:
	if poster["kind"] == DUEL:
		return poster_where(town, poster)
	var where:= poster_where(town, poster)
	var pay:= poster_pay(poster)
	return L.t("quest.poster.line", { "where": where, "pay": pay }) if where != "" else pay


# 貼り紙の「どこで・何を」だけ（報酬は poster_pay）
static func poster_where(town: Dictionary, poster: Dictionary) -> String:
	var kind: String = poster["kind"]
	var where:= ""
	var node:= node_of(poster)
	if not node.is_empty():
		var skulls: int = node.get("contract", {}).get("skulls", 0)

		var side:= side_word(node)
		where = L.t("quest.poster.where_side" if side != "" else "quest.poster.where", { "steps": int(poster["row"]) - int(town.get("row", 0)), "side": side,
			"kind": L.t("quest.barrow") if node.get("barrow", false) else WorldMap.kind_name(node.get("kind", "")), "skulls": "☠".repeat(skulls) })
	match kind:
		COURIER:
			where = L.t("quest.line.dest", { "town": poster.get("dest_name", "") })
		HUNT:
			where = L.t("quest.poster.count", { "count": int(poster.get("need", 0)) })
		ESCORT:
			where = L.t("quest.poster.next_battle")
		LEND:
			where = L.t("quest.poster.lend", { "battles": lend_battles() })
		RAID:
			where = L.t("quest.poster.next_town")
		DUEL:
			return L.t("quest.poster.duel", { "line": duel_foe_line(poster), "wins": int(poster.get("round", 1)) - 1, "need": duel_wins_needed() })

	if where != "" and map_spots(poster).any(func(spot): return needs_way(spot)):
		where += L.t("quest.poster.need_way")
	return where


# 貼り紙の報酬の文
static func poster_pay(poster: Dictionary) -> String:
	var pay:= L.t("quest.poster.reward", { "gold": int(poster["reward"]) }) if int(poster["reward"]) > 0 else L.t("quest.poster.half_shop")
	if poster["kind"] in SHORTCUT_KINDS:
		pay += L.t("quest.poster.shortcut")
	if int(poster.get("deposit", 0)) > 0:
		pay += L.t("quest.poster.deposit", { "gold": int(poster["deposit"]) })
	return pay



static func poster_detail(town: Dictionary, poster: Dictionary) -> String:
	var kind: String = poster["kind"]
	var lines:= [named_line(kind, poster["name"]) if kind != DUEL else kind_name(DUEL)]
	lines.append(poster_line(town, poster))

	lines.append(goal_text(kind, poster))

	if map_spots(poster).any(func(spot): return needs_way(spot)):
		lines.append(L.t("quest.poster.need_way_note", { "count": Run.shortcuts }))
	if kind == DUEL:
		lines.append(L.t("quest.poster.duel_note"))
	if is_dirty(kind):
		lines.append(L.t("quest.poster.dirty", { "penalty": penalty_text(kind) }))
	if false and kind in DEPOSIT_KINDS:
		var next: int = Run.broken_deals + 1
		lines.append(L.t("quest.poster.deposit_note", { "deposit": int(poster.get("deposit", 0)), "name": L.t(BROKEN_NAME), "count": next, "penalty": L.t(BROKEN_STEPS[mini(next, BROKEN_STEPS.size()) - 1]) }))
	if kind not in [LEND, RAID, DUEL]:
		lines.append(L.t("quest.poster.deadline", { "count": TOWNS }))

	lines.append(L.t("quest.flavor", { "text": L.t(Relics.ANCIENT_FLAVOR) }) if poster.get("ancient", false) else flavor_of(poster))
	return "\n".join(lines).strip_edges()



static func badges() -> Array:
	var found:= []
	if Run.broken_deals > 0:
		var now: PackedStringArray = []
		for i in mini(Run.broken_deals, BROKEN_STEPS.size()):
			now.append(L.t("quest.bullet") + L.t(BROKEN_STEPS[i]) + (L.tn("quest.badge.ban_left", Run.quest_ban_left, { "count": Run.quest_ban_left }) if i == 0 and Run.quest_ban_left > 0 else ""))
		var next_text: String = L.t("quest.badge.next") + L.t(BROKEN_STEPS[Run.broken_deals]) if Run.broken_deals < BROKEN_STEPS.size() else L.t("quest.badge.worst")
		found.append([L.t("quest.badge.broken", { "name": L.t(BROKEN_NAME), "count": Run.broken_deals }), L.t("quest.badge.broken_tip", { "name": L.t(BROKEN_NAME), "count": Run.broken_deals, "list": "\n".join(now), "next": next_text })])
	if Run.guard_towns > 0:
		found.append([L.tn("quest.badge.guards", Run.guard_towns, { "count": Run.guard_towns }), L.tn("quest.badge.guards_tip", Run.guard_towns, { "count": Run.guard_towns })])
	if Run.pursuer_towns > 0:
		found.append([L.tn("quest.badge.pursuers", Run.pursuer_towns, { "count": Run.pursuer_towns }), L.tn("quest.badge.pursuers_tip", Run.pursuer_towns, { "count": Run.pursuer_towns })])

	if Run.wanted_towns > 0:
		found.append([L.tn("quest.badge.wanted", Run.wanted_towns, { "count": Run.wanted_towns }), L.tn("quest.badge.wanted_tip", Run.wanted_towns, { "count": Run.wanted_towns })])
	if Run.duel_wins > 0:
		found.append([L.t("quest.badge.streak", { "wins": Run.duel_wins }), L.t("quest.badge.streak_tip", { "wins": Run.duel_wins, "need": duel_wins_needed(), "note": L.t("quest.badge.streak_next") if Run.duel_next else "" })])
	return found



static func node_tip(entry: Dictionary) -> String:
	return "%s\n%s" % [line_of(entry), goal_text(entry["kind"], entry)] + ("\n" + flavor_of(entry) if flavor_of(entry) != "" else "")



static func guards_waiting(node: Dictionary) -> bool:
	if node.get("kind", "") != WorldMap.TOWN or Bounties.visited(node):
		return false
	if held_of(RAID).any(func(entry): return entry.get("from", []) != [node.get("row", -1), node.get("col", -1)]):
		return true
	return Run.guard_towns > 0 or Run.wanted_towns > 0 or Run.broken_deals >= 4
