class_name WorldMap
extends RefCounted























const Battle:= preload("res://scripts/battle.gd")

const ROWS:= 14
const FIGHT:= "fight"
const ELITE:= "elite"
const SKIRMISH:= "skirmish"
const EVENT:= "event"
const TOWN:= "town"
const REST:= "rest"
const BOSS:= "boss"

const CHEST:= "chest"

const CHEST_COUNT:= 2
const CHEST_FROM_ROW:= 2

const COMBAT:= [FIGHT, ELITE, SKIRMISH, BOSS]
const KIND_NAMES:= { FIGHT: "map.kind_names.fight", ELITE: "map.kind_names.elite", SKIRMISH: "map.kind_names.skirmish", EVENT: "map.kind_names.event", TOWN: "map.kind_names.town", REST: "map.kind_names.rest", BOSS: "map.kind_names.boss", CHEST: "map.kind_names.chest" }

const KIND_TEXTS:= {
	FIGHT: "map.kind_texts.fight",
	ELITE: "map.kind_texts.elite",
	SKIRMISH: "map.kind_texts.skirmish",
	EVENT: "map.kind_texts.event",
	TOWN: "map.kind_texts.town",
	REST: "map.kind_texts.rest",
	BOSS: "map.kind_texts.boss",
	CHEST: "map.kind_texts.chest",
}

static func kind_name(kind: String) -> String:
	return L.t(KIND_NAMES[kind]) if KIND_NAMES.has(kind) else ""


static func kind_text(kind: String) -> String:
	return L.t(KIND_TEXTS[kind]) if KIND_TEXTS.has(kind) else ""



const KIND_MARKS:= { FIGHT: "戦", ELITE: "強", SKIRMISH: "小", EVENT: "？", TOWN: "町", REST: "休", BOSS: "決", CHEST: "箱" }
const KIND_COLORS:= {
	FIGHT: Color(0.8, 0.45, 0.4), ELITE: Color(0.95, 0.3, 0.3), SKIRMISH: Color(0.75, 0.6, 0.5),
	EVENT: Color(0.6, 0.75, 0.95), TOWN: Color(1.0, 0.85, 0.3), REST: Color(0.55, 0.85, 0.55), BOSS: Color(0.9, 0.25, 0.5),
	CHEST: Color(0.9, 0.7, 0.35),
}

const KIND_SKULLS:= { SKIRMISH: 1, FIGHT: 2, ELITE: 3 }

const ANY_WEIGHTS:= { FIGHT: 30, EVENT: 22, SKIRMISH: 12, ELITE: 10, REST: 10, TOWN: 10 }

const FIRST_WEIGHTS:= { FIGHT: 70, SKIRMISH: 30 }

const ELITE_FROM_ROW:= 3





const LANES:= 7

const LINK_WEIGHTS:= { 1: 15, 2: 50, 3: 35 }

const STRAIGHT_CHANCE:= 50

const MAX_LINKS:= 3

const MIN_STARTS:= 3

const MIN_ROW_SIZE:= 2
const MAX_ROW_SIZE:= 6

const MIN_FORKS:= 2

const CROSSROADS_MAX:= 3

const START_LANE:= 3


const MIN_TOWNS:= 5
const MAX_TOWNS:= 8

const TOWN_GROUPS:= 3

const TOWN_PARTS:= [[1, 4], [5, 8], [9, 12]]
const PART_TOWN_MAX:= 3



const PATH_TOWN_MAX:= 1
const PATH_TOWN_LOOSE:= 2
const TOWN_GAP:= 6

const PLACE_TRIES:= 24
const PLACE_STRICT_TRIES:= 14

const MIN_EVENTS:= 4

const MAX_EVENT_CHAIN:= 3

const MIN_COMBATS:= 3

const TIERS:= [[1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2], [3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4], [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5]]


const MAX_ENEMIES:= [[4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4], [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5]]

const ACTS:= 3
const ACT_NAMES:= ["map.act_names.0", "map.act_names.1", "map.act_names.2", "map.act_names.3"]

const TRUE_ROWS:= 7

const CALAMITY_FACTION_CHANCE:= 25

const REST_HEAL_PERCENT:= 30



static func rest_heal_percent() -> int:
	if Daily.rule("deep_drink"):
		return 100

	if Run.no_rest_heal:
		return 0



	return (REST_HEAL_PERCENT + Supplies.stat("rest_bonus_percent") + Supplies.party_stat("four_rest_bonus_percent") \
		+Vows.help_stat("rest_bonus_percent") + Equipment.party_stat("rest_heal_bonus")) / (2 if Run.rule(7) else 1)

const TRAIN_MERIT:= 3
const TRAIN_PERCENT:= 30

const TRIES:= 300




# クイックモード（T2.5）：地図2枚・各7マス（6段＋ボス）。中の番号は 1枚目 0・2枚目 2（決戦の地図）を使う
const QUICK_ROWS:= 6
const QUICK_TIERS:= { 0: [1, 2, 2, 2, 2, 2], 2: [3, 3, 4, 4, 4, 4] }
const QUICK_DEPTHS:= { 0: [2, 3, 4, 5, 6, 6], 2: [8, 9, 10, 11, 12, 12] }
# 段ごとの行き先の出やすさ。町は QUICK_TOWN_ROW の段かその次の段で、どの道でも必ず通る
const QUICK_WEIGHTS:= {
	0: [{ FIGHT: 50, SKIRMISH: 50 }, { FIGHT: 25, SKIRMISH: 15, EVENT: 50, CHEST: 10 }, { FIGHT: 35, SKIRMISH: 15, EVENT: 30, ELITE: 20 }, { FIGHT: 38, SKIRMISH: 12, EVENT: 25, ELITE: 25 }, { FIGHT: 22, SKIRMISH: 8, EVENT: 35, CHEST: 20, ELITE: 15 }, { REST: 1 }],
	2: [{ FIGHT: 80, SKIRMISH: 20 }, { FIGHT: 30, SKIRMISH: 10, EVENT: 40, CHEST: 20 }, { FIGHT: 40, SKIRMISH: 10, EVENT: 25, ELITE: 25 }, { FIGHT: 50, EVENT: 25, ELITE: 25 }, { FIGHT: 35, EVENT: 35, ELITE: 30 }, { REST: 1 }],
}
const QUICK_TOWN_ROW:= { 0: 2, 2: 3 }
# 1段の行き先の数の下限と、1本の道の戦闘の数（ボスを除く）
const QUICK_ROW_MIN:= 4
const QUICK_FIGHTS:= [2, 4]
const QUICK_TRIES:= 400
# 最初の段のドクロ2に、★2 の敵が混ざる割合（%）
const QUICK_FIRST_STRONG_CHANCE:= 25
const QUICK_REWARD_PERCENT:= 150
# 勝てば必ず落ちる装備と仕込みの格（並・良品・上質・名品・逸品の割合 %）。先の段ほど良くなる。ドクロ3は1段先の割合で引く
const QUICK_DROP_ODDS:= {
	0: [[40, 60, 0, 0, 0], [0, 70, 30, 0, 0], [0, 40, 60, 0, 0], [0, 15, 75, 10, 0], [0, 0, 80, 20, 0], [0, 0, 70, 30, 0]],
	2: [[0, 0, 65, 35, 0], [0, 0, 50, 45, 5], [0, 0, 35, 55, 10], [0, 0, 20, 65, 15], [0, 0, 0, 75, 25], [0, 0, 0, 65, 35]],
}


# 画面に出す「何枚目」の番号（0 から）
static func shown_act(act: int) -> int:
	return 1 if Run.quick and act == 2 else act


static func _quick_grade(act: int, row: int, elite: bool) -> String:
	var odds: Array = QUICK_DROP_ODDS[act][clampi(row + (1 if elite else 0), 0, QUICK_ROWS - 1)]
	var roll:= randi() % 100
	for i in odds.size():
		roll -= int(odds[i])
		if roll < 0:
			return Grades.ORDER[i]
	return Grades.COMMON


# 逸品は店に並ばないので、ここで選ぶ
static func _quick_gear(grade: String) -> String:
	if grade == Grades.MASTER:
		var pool: Array = Equipment.ITEMS.keys().filter(func(id): return Grades.of_item(id) == grade and not Equipment.ITEMS[id].get("unique", false) \
			and Equipment.circulates(id) and not Equipment.line_closed(id) and not CursedBlade.is_blade(id))
		if not pool.is_empty():
			return pool.pick_random()
		grade = Grades.RARE
	return Market._roll(Market.GEAR, grade)


static func _quick_fitting(faction: String, grade: String) -> String:
	var pool: Array = Fittings.faction_pool(faction if Fittings.DROPS.has(faction) else "human", 5).filter(func(id): return id not in Fittings.MID_DROPS)
	return Fittings.pick_graded(grade, Fittings.DROPS.get(faction, []), pool)


static func tier_at(act: int, row: int) -> int:
	if Run.quick and QUICK_TIERS.has(act):
		return QUICK_TIERS[act][clampi(row, 0, QUICK_ROWS - 1)]
	return TIERS[clampi(act, 0, ACTS - 1)][clampi(row, 0, ROWS - 1)]


static func max_enemies_at(act: int, row: int) -> int:
	if Run.quick:
		return 3 if act == 0 and row == 0 else 4
	return MAX_ENEMIES[clampi(act, 0, ACTS - 1)][clampi(row, 0, ROWS - 1)]



static func depth_at(act: int, row: int) -> int:
	if Run.quick and QUICK_DEPTHS.has(act):
		return QUICK_DEPTHS[act][clampi(row, 0, QUICK_ROWS - 1)]
	return (act * ROWS + row) / 2



static func is_late(act: int) -> bool:
	return act >= 1





static func generate(act: int) -> Dictionary:

	Market.masterwork_seen = []
	if act == TrueCalamity.ACT:
		return _generate_true()
	if Run.quick:
		return _generate_quick(act)
	var map:= _generate_once(act)
	for attempt in TRIES:
		if problems(map).is_empty():
			break
		map = _generate_once(act)


	if act == 0 and Run.first_run:
		Guide.script_first_map(map)
	if Daily.rule("one_road"):
		map = _one_road(map, act)
	if Daily.rule("festival"):
		_add_festival(map)

	Market.place_license(map)

	Trade.stock_map(map)

	Consumables.stock_map(map)

	Omens.place(map)

	arm_elites(map, act)

	Relics.place_pending(map)
	return map




# デイリー「祭りの季節」：ほかのマスを出来事に変えて、約2倍にする。
# （重みを増やすだけだと、作り直しが増えて時間がかかり、出来事もあまり増えない）
# 出来事が続く数の上限・戦うマスの下限・1段が同じ種類だけにならないことは、いつもの地図と同じに守る
static func _add_festival(map: Dictionary) -> void:
	var rows: Array = map["rows"]
	var spots: Array = []
	var events:= 0
	for row in range(1, rows.size() - 1):
		for node in rows[row]:
			if node["kind"] == EVENT:
				events += 1
			elif node["kind"] in [FIGHT, SKIRMISH, ELITE, REST] and not node.get("pursuer", false):
				spots.append(node)
	spots.shuffle()
	var want: int = events * (Daily.num("festival_percent", 200) - 100) / 100
	for node in spots:
		if want <= 0:
			break
		var was: String = node["kind"]
		node["kind"] = EVENT
		if longest_chain(map, EVENT) > MAX_EVENT_CHAIN or combat_range(map)[0] < MIN_COMBATS or _all_same(rows[node["row"]]):
			node["kind"] = was
			continue
		node.erase("contract")
		want -= 1


# デイリー「一本道」：どの段も、進めるマスは 1つだけ。町・休息地・出来事・精鋭が 1つ以上ある道を選んで残す
static func _one_road(map: Dictionary, act: int) -> Dictionary:
	var best: Array = []
	var best_count:= -1
	for attempt in 400:
		if attempt > 0 and attempt % 40 == 0:
			map = _generate_once(act)
		var rows: Array = map["rows"]
		var node: Dictionary = rows[0].pick_random()
		var path: Array = [node]
		while not node["next"].is_empty():
			node = rows[int(node["row"]) + 1][node["next"].pick_random()]
			path.append(node)
		var kinds: Array = path.slice(1).map(func(one): return one["kind"])
		var count: int = [TOWN, REST, EVENT, ELITE].filter(func(kind): return kind in kinds).size()
		if count > best_count:
			best = path
			best_count = count
		if best_count == 4:
			break
	var lined: Array = []
	for one: Dictionary in best:
		one["col"] = 0
		one["lane"] = START_LANE
		one["next"] = [0] if int(one["row"]) < best.size() - 1 else []
		lined.append([one])
	map["rows"] = lined
	return map


const MASTERWORK_ELITE_CHANCES:= [3, 8, 8]



static func arm_elites(map: Dictionary, act: int) -> void:
	if act < 0 or act >= MASTERWORK_ELITE_CHANCES.size():
		return
	for nodes in map.get("rows", []):
		for node in nodes:
			if node.get("kind", "") != ELITE or not node.get("contract", {}).has("elite") or node.get("ruin", false) or node.get("barrow", false):
				continue
			if randi() % 100 >= int(MASTERWORK_ELITE_CHANCES[act]):
				continue
			var id:= Equipment.roll_unheld_masterwork(Battle.party, Market.masterwork_seen)
			if id == "":
				return
			node["contract"]["master_gear"] = id
			Market.masterwork_seen.append(id)

			MasterFoes.arm_contract(node["contract"])



static func chest_seen(node: Dictionary) -> bool:
	if not Supplies.SUPPLIES.has(String(node.get("chest_item", ""))):
		return false
	return Supplies.stat("see_contents") > 0 or (Equipment.party_stat("see_ahead") > 0 and int(node.get("row", -1)) <= int(Run.map_pos[0]) + Equipment.party_stat("see_ahead")) \
		or int(node.get("row", -1)) <= crone_row()



static func crone_row() -> int:
	return int(Run.crone_sight.get("row", -1)) if int(Run.crone_sight.get("act", -1)) == Run.act else -1



static func chest_seen_by() -> String:
	if Supplies.stat("see_contents") > 0:
		return L.t("map.signpost_name")
	return Equipment.item_name(Equipment.party_holder("see_ahead").gear_with("see_ahead")) if Equipment.party_stat("see_ahead") > 0 else L.t("event.crone.by")





static func apply_signpost() -> void:
	var guide:= Equipment.party_stat("see_ahead")
	if Run.map.is_empty() or (Supplies.stat("see_contents") <= 0 and guide <= 0 and crone_row() < 0):
		return
	var by_staff: bool = Supplies.stat("see_contents") <= 0
	var planned_ids:= []
	for nodes in Run.map.get("rows", []):
		for node in nodes:
			if int(node.get("row", -1)) <= int(Run.map_pos[0]) or node.get("used", false):
				continue
			var row_of:= int(node.get("row", -1))
			var by_crone: bool = by_staff and row_of > int(Run.map_pos[0]) + guide and row_of <= crone_row()
			if by_staff and row_of > int(Run.map_pos[0]) + guide and not by_crone:
				continue
			match node.get("kind", ""):
				EVENT:
					if not (node.get("plan") is Dictionary):
						var planned:= Events.plan(Battle.party, luck_of(node), planned_ids)
						if planned.is_empty():
							continue
						node["plan"] = planned
					planned_ids.append(node["plan"]["id"])
					if not (node.get("hint") is Dictionary) or not node["hint"].get("signpost", false):
						node["hint"] = Rumors.signpost_hint(node["plan"])
						if by_crone:
							node["hint"]["by"] = L.t("event.crone.by")
						elif by_staff:
							node["hint"]["by"] = Equipment.item_name(Equipment.party_holder("see_ahead").gear_with("see_ahead"))
				CHEST:
					if String(node.get("chest_item", "")) == "" or node["chest_item"] in Run.supplies:
						node["chest_item"] = Supplies.roll_chest(Run.act)





static func _generate_true() -> Dictionary:
	var act:= TrueCalamity.ACT
	var plan:= [[FIGHT], [TOWN, CHEST, EVENT], [ELITE], [BOSS], [TOWN, REST, EVENT], [BOSS], [REST]]
	var gates:= { 3: "kingdom", 5: "mirror" }
	var rows:= []
	for row in plan.size():
		var nodes:= []
		for col in plan[row].size():
			var node:= { "row": row, "col": col, "kind": plan[row][col], "next": [], "used": false }

			if row + 1 < plan.size():
				node["next"] = range(plan[row + 1].size())
			var tier:= tier_at(act, row)
			match node["kind"]:
				FIGHT, ELITE:
					node["contract"] = Contracts.make_fight(tier, KIND_SKULLS[node["kind"]], depth_at(act, row), max_enemies_at(act, row),
						false, true, "kingdom", 3)

					Contracts.add_crowned(node["contract"])
					node["contract"]["step"] = row + 1
				TOWN:

					var taken_premiums: Array = nodes.filter(func(one): return one.has("premium")).map(func(one): return one["premium"])
					Market.stock_town(node, act, taken_premiums)

					Tavern.stock(node, act, nodes.filter(func(one): return one.get("notable", "") != "").map(func(one): return one["notable"]))
				BOSS:
					node["gate"] = gates[row]
			nodes.append(node)
		rows.append(nodes)
	var true_map:= { "act": act, "rows": rows,
		"boss": { "row": plan.size(), "col": 0, "kind": BOSS, "next": [], "used": false, "gate": "serpent" } }

	Market.place_license(true_map)
	Trade.stock_map(true_map)
	Consumables.stock_map(true_map)
	return true_map



# クイックモードの地図：段の中身は決まっていて、並びとつながりだけが毎回変わる
static func _generate_quick(act: int) -> Dictionary:
	Contracts.reset_seen()
	var rows:= _quick_rows(act)
	for attempt in QUICK_TRIES:
		if _quick_ok({ "act": act, "rows": rows }):
			break
		rows = _quick_rows(act)

	var premiums:= []
	var notables:= []
	for row in rows.size():
		var factions:= []
		for node in rows[row]:
			var tier:= tier_at(act, row)
			if node["kind"] in COMBAT:
				var faction:= _roll_faction(tier)
				for attempt in 6:
					if faction not in factions:
						break
					faction = _roll_faction(tier)
				factions.append(faction)
				node["contract"] = Contracts.make_fight(tier, KIND_SKULLS[node["kind"]], depth_at(act, row), max_enemies_at(act, row),
					is_late(act), is_late(act), faction, shown_act(act) + 1, false, 0, Contracts.early_grace(act, row))
				# いちばん最初のドクロ2は、準備なしで挑むので、★2 はたまにしか混ぜない
				if act == 0 and row == 0 and node["kind"] == FIGHT and randi() % 100 >= QUICK_FIRST_STRONG_CHANCE:
					node["contract"] = _soften(node["contract"], faction, act, row)
			elif node["kind"] == TOWN:
				Market.stock_town(node, act, premiums)
				premiums.append(node["premium"])
				Tavern.stock(node, act, notables)
				if node["notable"] != "":
					notables.append(node["notable"])

	# 追っ手のいる出自：1枚に 1組だけ来る
	if Origins.stat(Run.origin, "pursuers", 0) > 0:
		var chased: Array = []
		for nodes in rows.slice(1):
			chased.append_array(nodes.filter(func(node): return node["kind"] == FIGHT))
		if not chased.is_empty():
			var node: Dictionary = chased.pick_random()
			node["contract"] = pursuer_contract(act, node["row"])
			node["pursuer"] = true

	for nodes in rows:
		for node in nodes:
			if not node.has("contract"):
				continue
			var contract: Dictionary = node["contract"]
			contract["step"] = int(node["row"]) + 1
			contract["reward"] = int(contract.get("reward", 0)) * QUICK_REWARD_PERCENT / 100
			# 短い分、勝てば仕込みが必ず 1つ手に入る
			if String(contract.get("fitting", "")) == "":
				contract["fitting"] = _quick_fitting(String(contract.get("faction", "human")), _quick_grade(act, int(node["row"]), node["kind"] == ELITE))
			# さらに、装備と仕込みを 1つずつ多く落とす（戦闘の数が少なく、鍛冶に溶かす分も足りないため）
			contract["quick_gear"] = _quick_gear(_quick_grade(act, int(node["row"]), node["kind"] == ELITE))
			contract["quick_fitting"] = _quick_fitting(String(contract.get("faction", "human")), _quick_grade(act, int(node["row"]), node["kind"] == ELITE))

	var map:= { "act": act, "rows": rows,
		"boss": { "row": rows.size(), "col": 0, "lane": START_LANE, "kind": BOSS, "next": [], "used": false } }
	Market.place_license(map)
	Trade.stock_map(map)
	Consumables.stock_map(map)
	arm_elites(map, act)
	Relics.place_pending(map)
	return map


# 形は通常の地図と同じ作り方（7列・枝分かれ）で、下の 6段だけを使う
static func _quick_rows(act: int) -> Array:
	var rows: Array = _grid(false).slice(0, QUICK_ROWS)
	for node in rows[-1]:
		node["next"] = []
	for row in rows.size():
		for node in rows[row]:
			node["kind"] = _quick_kind(QUICK_WEIGHTS[act][row])

	# 町：左か右のどちらかの側は早い段、反対の側は次の段。早い段で町を通らない道は、次の段が必ず町
	var at: int = QUICK_TOWN_ROW[act]
	var early: Array = rows[at]
	var cut: int = early.size() / 2 + randi() % (1 + early.size() % 2)
	var left: bool = randi() % 2 == 0
	for i in early.size():
		if (i < cut) == left:
			early[i]["kind"] = TOWN
	for node in early:
		if node["kind"] != TOWN:
			for col in node["next"]:
				rows[at + 1][col]["kind"] = TOWN
	return rows


# 同じ勢力の ★1 だけの組に替える（名前・報酬の決まりはそのまま）
static func _soften(contract: Dictionary, faction: String, act: int, row: int) -> Dictionary:
	for attempt in 12:
		if contract["encounter"].all(func(id): return EnemyTypes.TYPES[id]["tier"] <= 1):
			break
		var tiers:= []
		tiers.resize(contract["encounter"].size())
		tiers.fill(1)
		contract = Contracts.make_at(contract["name"], Contracts.build(faction, tiers), Contracts.NORMAL, tier_at(act, row), depth_at(act, row), is_late(act))
	return contract


static func _quick_kind(weights: Dictionary) -> String:
	var total:= 0
	for kind in weights:
		total += int(weights[kind])
	var roll:= randi() % total
	for kind in weights:
		roll -= int(weights[kind])
		if roll < 0:
			return kind
	return FIGHT


static func _quick_ok(map: Dictionary) -> bool:
	var rows: Array = map["rows"]
	# 1枚目の最初の段は、ドクロ1（弱い敵）が 2つ以上、ドクロ2も 1つ以上ある
	if int(map["act"]) == 0:
		var weak: int = rows[0].filter(func(node): return node["kind"] == SKIRMISH).size()
		if weak < 2 or weak == rows[0].size():
			return false
	var chests:= 0
	for row in rows.size():
		var nodes: Array = rows[row]
		if row < rows.size() - 1 and nodes.size() < QUICK_ROW_MIN:
			return false
		# 最初の段と休息地のほかは、同じ種類だけの段を作らない
		if row > 0 and row < rows.size() - 1 and _all_same(nodes):
			return false
		chests += nodes.filter(func(node): return node["kind"] == CHEST).size()
	if chests < 1 or chests > 2:
		return false
	var fights:= combat_range(map)
	return fights[0] >= QUICK_FIGHTS[0] and fights[1] <= QUICK_FIGHTS[1] \
		and fewest_on_path(map, ELITE) == 0 and most_on_path(map, ELITE) >= 1



static func rows_count() -> int:
	return ROWS if Run.map.is_empty() else Run.map["rows"].size()



const SHAPE_TRIES:= 400

static var shape_tries:= 0

const STRICT_SHAPES:= 3

const GOOD_TWO_SHARE:= 0.08


static func _generate_once(act: int) -> Dictionary:

	Contracts.reset_seen()
	var map:= {}

	var best:= {}
	var best_two:= INF
	var found_ok:= 0
	for attempt in SHAPE_TRIES:
		map = _shape_once(act)
		shape_tries = attempt + 1
		if _shape_problems(map).is_empty():
			var two:= two_town_share(map)
			if two < best_two:
				best = map
				best_two = two
			found_ok += 1
			if two <= GOOD_TWO_SHARE or found_ok >= STRICT_SHAPES:
				break
	if not best.is_empty():
		map = best
	_fill(map)
	return map



static func two_town_share(map: Dictionary) -> float:
	var counts: Array = town_path_counts(map)
	return counts[2] / maxf(counts[0] + counts[1] + counts[2], 1.0)



static func starts_at_town(act: int) -> bool:
	return act >= 1 and act < ACTS



static func _shape_once(act: int) -> Dictionary:

	var crossroads:= -1
	var rows:= _grid(starts_at_town(act), crossroads)

	for row in ROWS:
		for attempt in 20:
			for node in rows[row]:
				node["kind"] = _roll_kind(row)

				if act == 0 and row == 1 and Run.first_run:
					node["kind"] = FIGHT
			if row == 0 or row == ROWS - 1 or rows[row].size() < 2 or not _all_same(rows[row]):
				break

	if starts_at_town(act):
		rows[0][0]["kind"] = TOWN


	if act == 0:
		var fights: Array = rows[0].filter(func(node): return node["kind"] != SKIRMISH)
		fights.shuffle()
		while not _has_first_skirmish(rows) and not fights.is_empty():
			fights.pop_back()["kind"] = SKIRMISH

	var chest_rows: Array = range(CHEST_FROM_ROW, ROWS - 1).filter(func(row): return row != crossroads)
	chest_rows.shuffle()
	var placed:= []
	for row in chest_rows:
		if placed.size() < CHEST_COUNT and not placed.any(func(other): return absi(other - row) <= 1):
			placed.append(row)
			rows[row].pick_random()["kind"] = CHEST
	var map:= { "act": act, "rows": rows, "boss": { "row": ROWS, "col": 0, "lane": START_LANE, "kind": BOSS, "next": [], "used": false } }
	_place_towns(map)
	return map




static func _grid(town_start: bool, crossroads: int = -1) -> Array:

	var lanes_by_row:= []
	var edges:= []
	if town_start:
		lanes_by_row.append([START_LANE])
	else:
		var pool: Array = range(LANES)
		pool.shuffle()
		var starts: Array = pool.slice(0, randi_range(MIN_STARTS, row_cap(0, crossroads)))
		starts.sort()
		lanes_by_row.append(starts)
	for row in ROWS - 1:

		var step: Array = _row_links(lanes_by_row[row], town_start and row == 0, row_cap(row + 1, crossroads), fork_need(row, crossroads))
		edges.append(step[0])
		lanes_by_row.append(step[1])

	var rows:= []
	for row in ROWS:
		var nodes:= []
		for lane in lanes_by_row[row]:
			nodes.append({ "row": row, "col": nodes.size(), "lane": lane, "kind": "", "next": [], "used": false })
		rows.append(nodes)
	for row in ROWS - 1:
		for node in rows[row]:
			for to_lane in edges[row].get(node["lane"], []):
				for target in rows[row + 1]:
					if target["lane"] == to_lane:
						node["next"].append(target["col"])
			node["next"].sort()
	return rows





static func _row_links(lanes: Array, from_town: bool, most: int = MAX_ROW_SIZE, need_forks: int = MIN_FORKS) -> Array:
	if from_town:
		var lane: int = lanes[0]
		return [{ lane: [lane - 1, lane, lane + 1] }, [lane - 1, lane, lane + 1]]
	var best:= []
	for attempt in 80:
		var out:= {}
		var cells:= {}
		var forks:= 0
		var right_end:= 0

		var squeeze: float = clampf(float(lanes.size() + 1 - most) / 3.0 + attempt / 40.0, 0.0, 1.0)

		var mirror:= randi() % 2 == 0
		var order: Array = lanes.map(func(lane): return LANES - 1 - lane) if mirror else lanes.duplicate()
		order.sort()
		for lane in order:
			var low: int = maxi(lane - 1, right_end)
			var high: int = mini(lane + 1, LANES - 1)
			var want: int = _roll_links()
			if randf() < squeeze:
				want = mini(want, 2 if forks < need_forks else 1)
			want = mini(want, high - low + 1)
			var first: int = randi_range(low, high - want + 1)
			if randf() < squeeze:
				first = low
			elif want == 1 and randi() % 100 < STRAIGHT_CHANCE:
				first = lane
			var targets: Array = range(first, first + want)
			right_end = targets[-1]
			forks += 1 if want >= 2 else 0
			if mirror:
				targets = targets.map(func(to): return LANES - 1 - to)
				targets.sort()
			out[LANES - 1 - lane if mirror else lane] = targets
			for to in targets:
				cells[to] = true
		var next: Array = cells.keys()
		next.sort()
		best = [out, next]
		if next.size() >= MIN_ROW_SIZE and next.size() <= most and forks >= mini(need_forks, lanes.size()):
			break
	return best



static func fork_need(row: int, crossroads: int) -> int:
	return 1 if row_cap(row + 1, crossroads) < MAX_ROW_SIZE else MIN_FORKS



static func row_cap(row: int, crossroads: int) -> int:
	if crossroads < 0 or row > crossroads:
		return MAX_ROW_SIZE
	return mini(MAX_ROW_SIZE, CROSSROADS_MAX + crossroads - row)



static func _roll_links() -> int:
	var total:= 0
	for count in LINK_WEIGHTS:
		total += int(LINK_WEIGHTS[count])
	var roll:= randi() % total
	for count in LINK_WEIGHTS:
		roll -= int(LINK_WEIGHTS[count])
		if roll < 0:
			return int(count)
	return 1





static func _place_towns(map: Dictionary) -> void:
	var rows: Array = map["rows"]
	var act: int = map["act"]
	var first_row:= 2 if starts_at_town(act) or (act == 0 and Run.first_run) else 1

	var spots:= []
	for row in range(first_row, ROWS - 1):
		for node in rows[row]:
			if node["kind"] != CHEST:
				spots.append(node)
	var before:= spots.map(func(node): return node["kind"])
	var reach:= _reach_table(map)
	var through:= _through_table(map)

	var best_kinds:= []
	var best_two:= INF
	for attempt in PLACE_TRIES:
		var strict: bool = attempt < PLACE_STRICT_TRIES
		for i in spots.size():
			spots[i]["kind"] = before[i]
		var towns:= []

		var groups: Array = range(TOWN_GROUPS)
		groups.shuffle()
		var parts: Array = range(TOWN_PARTS.size())
		parts.shuffle()
		for i in parts.size():
			var part: Array = TOWN_PARTS[parts[i]]
			var group: int = groups[i % groups.size()]
			var pick:= _town_spot(spots.filter(func(node): return node["row"] >= part[0] and node["row"] <= part[1] and town_group(int(node["lane"])) == group), towns, reach, rows, strict)
			if not pick.is_empty():
				pick["kind"] = TOWN
				towns.append(pick)

		for guard in MAX_TOWNS:
			var bare:= _bare_path(map)
			if bare.is_empty() or towns.size() >= MAX_TOWNS:
				break
			var bare_keys:= {}
			for node in bare:
				bare_keys[node_key(node)] = true
			var pick:= _town_spot(spots.filter(func(node): return bare_keys.has(node_key(node))), towns, reach, rows, strict, through)
			if pick.is_empty():
				break
			pick["kind"] = TOWN
			towns.append(pick)

		if strict and towns.size() < MIN_TOWNS:
			continue

		for guard in MAX_TOWNS:
			if towns.size() >= MIN_TOWNS or strict:
				break
			var pick:= _town_spot(spots, towns, reach, rows, false)
			if pick.is_empty():
				break
			pick["kind"] = TOWN
			towns.append(pick)
		if _town_problems(map).is_empty():
			if strict:
				return
			var two:= two_town_share(map)
			if two < best_two:
				best_two = two
				best_kinds = spots.map(func(node): return node["kind"])
	if not best_kinds.is_empty():
		for i in spots.size():
			spots[i]["kind"] = best_kinds[i]



static func town_group(lane: int) -> int:
	var side: int = LANES / TOWN_GROUPS
	if lane < side:
		return 0
	if lane >= LANES - side:
		return 2
	return 1




static func _town_spot(candidates: Array, towns: Array, reach: Dictionary, rows: Array, strict: bool = true, through: Dictionary = {}) -> Dictionary:
	var pool: Array = candidates.filter(func(node):
		if node["kind"] == TOWN:
			return false
		for town in towns:
			if _linked(reach, town, node) and (strict or absi(int(town["row"]) - int(node["row"])) < TOWN_GAP):
				return false
		var part:= _part_of(int(node["row"]))
		if part >= 0 and towns.filter(func(town): return _part_of(int(town["row"])) == part).size() >= PART_TOWN_MAX:
			return false
		var row_nodes: Array = rows[node["row"]]
		if row_nodes.size() >= 2 and row_nodes.all(func(other): return other["col"] == node["col"] or other["kind"] == TOWN):
			return false
		return true)
	if pool.is_empty():
		return {}
	var apart: Array = pool.filter(func(node): return not towns.any(func(town): return _linked(reach, town, node)))
	var choice: Array = apart if not apart.is_empty() else pool

	if not through.is_empty():
		var most:= 0.0
		for node in choice:
			most = maxf(most, float(through.get(node_key(node), 0.0)))
		choice = choice.filter(func(node): return float(through.get(node_key(node), 0.0)) >= most * 0.7)
	return choice.pick_random()



static func _through_table(map: Dictionary) -> Dictionary:
	var rows: Array = map["rows"]
	var down:= {}
	for row in rows.size():
		for node in rows[row]:
			var key:= node_key(node)
			if row == 0:
				down[key] = 1.0
			for col in node["next"]:
				var next_key:= (row + 1) * 100 + int(col)
				down[next_key] = float(down.get(next_key, 0.0)) + float(down[key])
	var up:= {}
	var table:= {}
	for row in range(rows.size() - 1, -1, -1):
		for node in rows[row]:
			var key:= node_key(node)
			var ways:= 1.0 if row == rows.size() - 1 else 0.0
			for col in node["next"]:
				ways += float(up[(row + 1) * 100 + int(col)])
			up[key] = ways
			table[key] = ways * float(down.get(key, 0.0))
	return table



static func town_path_counts(map: Dictionary) -> Array:
	var rows: Array = map["rows"]

	var counts:= {}
	for row in rows.size():
		for node in rows[row]:
			var here: Array = [1.0, 0.0, 0.0] if row == 0 else counts.get(node_key(node), [0.0, 0.0, 0.0])
			if node["kind"] == TOWN and row > 0:
				here = [0.0, here[0], here[1] + here[2]]
			counts[node_key(node)] = here
			if row + 1 < rows.size():
				for col in node["next"]:
					var key:= node_key(rows[row + 1][col])
					var sum: Array = counts.get(key, [0.0, 0.0, 0.0])
					counts[key] = [sum[0] + here[0], sum[1] + here[1], sum[2] + here[2]]
	var total:= [0.0, 0.0, 0.0]
	for node in rows[-1]:
		var c: Array = counts[node_key(node)]
		for i in 3:
			total[i] += c[i]
	return total



static func _part_of(row: int) -> int:
	for i in TOWN_PARTS.size():
		if row >= TOWN_PARTS[i][0] and row <= TOWN_PARTS[i][1]:
			return i
	return -1



static func node_key(node: Dictionary) -> int:
	return int(node.get("row", -1)) * 100 + int(node.get("col", 0))



static func _reach_table(map: Dictionary) -> Dictionary:
	var rows: Array = map["rows"]
	var table:= {}
	for row in range(rows.size() - 1, -1, -1):
		for node in rows[row]:
			var found:= {}
			if row + 1 < rows.size():
				for col in node["next"]:
					var next_key:= node_key(rows[row + 1][col])
					found[next_key] = true
					for more in table[next_key]:
						found[more] = true
			table[node_key(node)] = found
	return table



static func _linked(reach: Dictionary, a: Dictionary, b: Dictionary) -> bool:
	return reach[node_key(a)].has(node_key(b)) or reach[node_key(b)].has(node_key(a))



static func _bare_path(map: Dictionary) -> Array:
	var rows: Array = map["rows"]
	var skip_start:= starts_at_town(int(map["act"]))

	var ok:= {}
	var step:= {}
	for row in range(rows.size() - 1, -1, -1):
		for node in rows[row]:
			var bare: bool = node["kind"] != TOWN or (skip_start and row == 0)
			if not bare:
				continue
			if row == rows.size() - 1:
				ok[node_key(node)] = true
				continue

			var nexts:= []
			var next_row: Array = rows[row + 1]
			for col in node["next"]:
				if ok.has((row + 1) * 100 + int(col)):
					nexts.append(next_row[col])
			if not nexts.is_empty():
				ok[node_key(node)] = true
				step[node_key(node)] = nexts.pick_random()
	var starts: Array = rows[0].filter(func(node): return ok.has(node_key(node)))
	if starts.is_empty():
		return []
	var path:= []
	var here: Dictionary = starts.pick_random()
	while true:
		path.append(here)
		if not step.has(node_key(here)):
			break
		here = step[node_key(here)]
	return path


static func _roll_kind(row: int) -> String:
	if row == 0:
		return _weighted(FIRST_WEIGHTS, row)

	if row == ROWS - 1:
		return REST
	if Daily.rule("crowned"):
		var weights: Dictionary = ANY_WEIGHTS.duplicate()
		weights[ELITE] = Daily.num("crowned_weight", 20)
		return _weighted(weights, row)
	return _weighted(ANY_WEIGHTS, row)



static func _weighted(weights: Dictionary, row: int) -> String:
	var pool:= []
	for kind in weights:
		if kind == ELITE and row < ELITE_FROM_ROW:
			continue

		if kind == TOWN:
			continue
		for n in weights[kind]:
			pool.append(kind)
	return pool.pick_random()


static func _all_same(nodes: Array) -> bool:
	return nodes.all(func(node): return node["kind"] == nodes[0]["kind"])



static func _fill(map: Dictionary) -> void:
	var act: int = map["act"]

	var taken_premiums:= []

	var taken_notables:= []
	for row in ROWS:
		var used_factions:= []
		for node in map["rows"][row]:
			var tier:= tier_at(act, row)
			if node["kind"] in COMBAT:

				var faction:= _roll_faction(tier)
				for attempt in 6:
					if faction not in used_factions:
						break
					faction = _roll_faction(tier)
				used_factions.append(faction)
				node["contract"] = Contracts.make_fight(tier, KIND_SKULLS[node["kind"]], depth_at(act, row),
					max_enemies_at(act, row), is_late(act), is_late(act), faction, act + (2 if KIND_SKULLS[node["kind"]] == Contracts.DANGEROUS else 1), false, 0, Contracts.early_grace(act, row))

				node["contract"]["step"] = row + 1
			elif node["kind"] == TOWN:

				Market.stock_town(node, act, taken_premiums)
				taken_premiums.append(node["premium"])
				Tavern.stock(node, act, taken_notables)
				if node["notable"] != "":
					taken_notables.append(node["notable"])

		part_skulls(map["rows"][row], act, row)

	var pursuers: int = Origins.stat(Run.origin, "pursuers", 0)
	if pursuers > 0 and act < ACTS:
		var fights:= []
		for row in range(1, ROWS - 1):
			for node in map["rows"][row]:
				if node["kind"] == FIGHT:
					fights.append(node)
		fights.shuffle()
		for node in fights.slice(0, pursuers):
			node["contract"] = pursuer_contract(act, node["row"])
			node["contract"]["step"] = node["row"] + 1
			node["pursuer"] = true

	if act == CROWNED_ACT:
		for row in range(CROWNED_FROM_ROW, ROWS):
			for node in map["rows"][row]:
				if node.has("contract"):
					Contracts.add_crowned(node["contract"])




static func part_skulls(nodes: Array, act: int, row: int) -> void:
	var most:= 0
	for node in nodes:
		if node["kind"] == SKIRMISH and node.has("contract"):
			most = maxi(most, node["contract"]["encounter"].size())
	if most == 0:
		return
	var tier:= tier_at(act, row)
	for node in nodes:
		if node["kind"] != FIGHT or not node.has("contract") or node["contract"]["encounter"].size() > most:
			continue
		var step = node["contract"].get("step", row + 1)
		node["contract"] = Contracts.make_fight(tier, KIND_SKULLS[FIGHT], depth_at(act, row), max_enemies_at(act, row),
			is_late(act), is_late(act), String(node["contract"]["faction"]), act + 1, false, most + 1, Contracts.early_grace(act, row))
		node["contract"]["step"] = step



const CROWNED_ACT:= 2
const CROWNED_FROM_ROW:= 7



static func pursuer_contract(act: int, row: int) -> Dictionary:
	var rosters:= [["kg_footman", "kg_crossbow"], ["kg_footman", "kg_pikeman", "kg_crossbow"], ["kg_knight", "kg_footman", "kg_pikeman", "kg_crossbow"]]
	var encounter: Array = rosters[clampi(act, 0, rosters.size() - 1)]
	var contract:= Contracts.make_at(L.t("map.pursuer_contract"), encounter.duplicate(), Contracts.DANGEROUS, tier_at(act, row), depth_at(act, row), is_late(act))
	contract["pursuer"] = true
	contract["weapons"] = {}
	return contract



static func _roll_faction(tier: int) -> String:
	var prefer: String = Calamities.CALAMITIES.get(Run.calamity, {}).get("monster_faction", "")
	if prefer in Contracts.available_factions(tier) and randi() % 100 < CALAMITY_FACTION_CHANCE:
		return prefer
	return Contracts.roll_faction(tier)





static func problems(map: Dictionary) -> PackedStringArray:
	var found: PackedStringArray = _shape_problems(map)
	if not found.is_empty():
		return found
	for row in ROWS:
		var nodes: Array = map["rows"][row]
		for node in nodes:
			if node["kind"] in COMBAT and not node.has("contract"):
				found.append("戦うものに中身がない")

		var scripted: bool = row == 1 and int(map.get("act", -1)) == 0 and Run.first_run
		if row > 0 and row < ROWS - 1 and nodes.size() >= 2 and _all_same(nodes) and not _differ(nodes) and not scripted:
			found.append("%d段目: 全部同じ" % (row + 1))
	return found



static func _shape_problems(map: Dictionary) -> PackedStringArray:
	var found: PackedStringArray = []
	var rows: Array = map["rows"]
	if rows.size() != ROWS:
		found.append("段の数が違う")
		return found
	var town_start:= starts_at_town(int(map.get("act", -1)))
	var events:= 0
	var chests:= 0
	for row in ROWS:
		var nodes: Array = rows[row]

		if row == 0 and town_start:
			if nodes.size() != 1 or nodes[0]["kind"] != TOWN:
				found.append("1段目は町 1つだけ")
		elif nodes.size() < (MIN_STARTS if row == 0 else MIN_ROW_SIZE) or nodes.size() > MAX_ROW_SIZE:
			found.append("%d段目: 行き先の数" % (row + 1))
		for node in nodes:
			var kind: String = node["kind"]
			events += 1 if kind == EVENT else 0
			chests += 1 if kind == CHEST else 0
			if kind == CHEST and (row < CHEST_FROM_ROW or row == ROWS - 1):
				found.append("宝箱の段が違う")
			if row == 0 and not town_start and kind not in [FIGHT, SKIRMISH]:
				found.append("1段目は戦うものだけ")
			if row == ROWS - 1 and kind != REST:
				found.append("ボスの手前は休息地だけ")
			if kind == ELITE and row < ELITE_FROM_ROW:
				found.append("強敵が早すぎる")

		if row > 0 and row < ROWS - 1 and nodes.size() >= 2 and _all_same(nodes) and nodes[0]["kind"] not in COMBAT:
			found.append("%d段目: 全部同じ" % (row + 1))


		if row < ROWS - 1:
			var reached:= {}
			var links:= []
			var forks:= 0
			for node in nodes:
				forks += 1 if node["next"].size() >= 2 else 0
				if node["next"].size() < 1 or node["next"].size() > MAX_LINKS:
					found.append("%d段目: 線の数" % (row + 1))
				for col in node["next"]:
					reached[col] = true
					var to_lane: int = int(rows[row + 1][col].get("lane", col))
					if absi(to_lane - int(node.get("lane", node["col"]))) > 1:
						found.append("%d段目: 線が 2列以上とぶ" % (row + 1))
					links.append([int(node.get("lane", node["col"])), to_lane])
			if forks < mini(fork_need(row, int(map.get("crossroads", -1))), nodes.size()):
				found.append("%d段目: 分かれ道が少ない" % (row + 1))
			if reached.size() != rows[row + 1].size():
				found.append("%d段目: たどり着けない行き先がある" % (row + 2))
			for a in links:
				for b in links:
					if a[0] < b[0] and a[1] > b[1]:
						found.append("%d段目: 線が交差する" % (row + 1))
	if int(map.get("act", -1)) == 0 and not _has_first_skirmish(rows):
		found.append("1枚目の 1段目に小競り合いが足りない")
	found.append_array(_town_problems(map))
	if events < MIN_EVENTS:
		found.append("出来事の数 %d" % events)
	if chests != CHEST_COUNT:
		found.append("宝箱の数 %d" % chests)
	if longest_chain(map, CHEST) > 1:
		found.append("宝箱が続く道がある")
	if longest_chain(map, EVENT) > MAX_EVENT_CHAIN:
		found.append("出来事が %d つ続く道がある" % longest_chain(map, EVENT))
	if found.is_empty() and combat_range(map)[0] < MIN_COMBATS:
		found.append("戦うものが少なすぎる道がある")
	if found.is_empty() and fewest_on_path(map, ELITE) > 0:
		found.append("強敵を避けて通れる道がない")
	return found



static func _town_problems(map: Dictionary) -> PackedStringArray:
	var found: PackedStringArray = []
	var rows: Array = map["rows"]
	var town_start:= starts_at_town(int(map.get("act", -1)))
	var towns:= []
	for row in range(1, rows.size()):
		for node in rows[row]:
			if node["kind"] == TOWN:
				towns.append(node)
	if towns.size() < MIN_TOWNS or towns.size() > MAX_TOWNS:
		found.append("町の数 %d" % towns.size())

	for group in TOWN_GROUPS:
		if not towns.any(func(node): return town_group(int(node.get("lane", node["col"]))) == group):
			found.append("列のまとまり %d に町が無い" % group)
	for part in TOWN_PARTS:
		var count: int = towns.filter(func(node): return node["row"] >= part[0] and node["row"] <= part[1]).size()
		if count < 1 or count > PART_TOWN_MAX:
			found.append("%d〜%d段目の町 %d" % [part[0] + 1, part[1] + 1, count])
	var start_extra:= 1 if town_start else 0
	if fewest_on_path(map, TOWN) - start_extra < 1:
		found.append("町を 1つも踏めない道がある")

	if most_on_path(map, TOWN) - start_extra > PATH_TOWN_LOOSE:
		found.append("1本の道で町が多すぎる")
	if closest_on_path(map, TOWN, 1) < TOWN_GAP:
		found.append("1本の道で町が近すぎる")
	return found




static func span_of(map: Dictionary) -> int:
	var rows: Array = map["rows"]
	if rows.is_empty() or not rows[0][0].has("lane"):
		return 0
	var reach:= _reach_table(map)
	var by_key:= {}
	for nodes in rows:
		for node in nodes:
			by_key[node_key(node)] = node
	var widest:= 0
	for start in rows[1 if starts_at_town(int(map.get("act", -1))) else 0]:
		var low: int = start["lane"]
		var high: int = start["lane"]
		for key in reach[node_key(start)]:
			low = mini(low, by_key[key]["lane"])
			high = maxi(high, by_key[key]["lane"])
		widest = maxi(widest, high - low)
	return widest



static func most_on_path(map: Dictionary, kind: String) -> int:
	var rows: Array = map["rows"]
	var most:= {}
	for row in range(rows.size() - 1, -1, -1):
		var here:= {}
		for node in rows[row]:
			var ahead:= 0
			if row < rows.size() - 1:
				for col in node["next"]:
					ahead = maxi(ahead, most[col])
			here[node["col"]] = ahead + (1 if node["kind"] == kind else 0)
		most = here
	return most.values().max()



static func closest_on_path(map: Dictionary, kind: String, from_row: int = 0) -> int:
	var rows: Array = map["rows"]

	var nearest:= {}
	var closest:= 99
	for row in range(rows.size() - 1, -1, -1):
		var here:= {}
		for node in rows[row]:
			var ahead:= 99
			if row < rows.size() - 1:
				for col in node["next"]:
					var next: Dictionary = rows[row + 1][col]
					ahead = mini(ahead, 1 if next["kind"] == kind else (nearest[col] + 1 if nearest[col] < 99 else 99))
			if node["kind"] == kind and row >= from_row:
				closest = mini(closest, ahead)
			here[node["col"]] = ahead
		nearest = here
	return closest



const FIRST_SKIRMISHES:= 3



static func _has_first_skirmish(rows: Array) -> bool:
	var count: int = rows[0].filter(func(node): return node["kind"] == SKIRMISH).size()
	return count >= mini(FIRST_SKIRMISHES, rows[0].size())



static func fewest_on_path(map: Dictionary, kind: String) -> int:
	var rows: Array = map["rows"]
	var least:= {}
	for row in range(rows.size() - 1, -1, -1):
		var here:= {}
		for node in rows[row]:
			var ahead:= 0
			if row < rows.size() - 1:
				ahead = 99
				for col in node["next"]:
					ahead = mini(ahead, least[col])
			here[node["col"]] = ahead + (1 if node["kind"] == kind else 0)
		least = here
	return least.values().min()



static func longest_chain(map: Dictionary, kind: String) -> int:
	var rows: Array = map["rows"]
	var longest:= 0

	var run:= {}
	for row in range(ROWS - 1, -1, -1):
		var here:= {}
		for node in rows[row]:
			var length:= 0
			if node["kind"] == kind:
				length = 1
				for col in node["next"]:
					length = maxi(length, 1 + run.get(col, 0))
			here[node["col"]] = length
			longest = maxi(longest, length)
		run = here
	return longest



static func _differ(nodes: Array) -> bool:
	if nodes[0]["kind"] not in COMBAT:
		return false
	for node in nodes:
		if node["contract"]["encounter"] != nodes[0]["contract"]["encounter"]:
			return true
	return false



static func combat_range(map: Dictionary) -> Array:
	var rows: Array = map["rows"]

	var low:= {}
	var high:= {}
	for row in range(rows.size() - 1, -1, -1):
		var next_low:= {}
		var next_high:= {}
		for node in rows[row]:
			var here:= 1 if node["kind"] in COMBAT else 0
			var best_low:= 0
			var best_high:= 0
			if row < rows.size() - 1:
				best_low = 99
				for col in node["next"]:
					best_low = mini(best_low, low[col])
					best_high = maxi(best_high, high[col])
			next_low[node["col"]] = here + best_low
			next_high[node["col"]] = here + best_high
		low = next_low
		high = next_high
	return [low.values().min(), high.values().max()]





static func start_act(act: int) -> void:

	Run.turn_page()
	Run.act = act

	Events.lapse_chain()
	Daily.reseed("map", [act])
	Run.map = generate(act)
	Run.map_pos = [-1, 0]
	Run.map_path = []

	var notes: PackedStringArray = []
	if Supplies.stat("map_shortcut") > 0:
		notes.append(L.t("shortcut.from", { "from": Supplies.supply_name(SURVEY), "text": gain_shortcut(Supplies.stat("map_shortcut")) }))
	var guide:= shortcut_guide()
	if guide != null:
		notes.append(L.t("shortcut.from", { "from": L.t("shortcut.from_background", { "name": MercTypes.shown_name(guide.display_name), "background": Backgrounds.background_name(guide.background) }), "text": gain_shortcut() }))
	Run.shortcut_note = "\n".join(notes)





const SHORTCUT_MAX:= 3

const SURVEY:= "old_survey"
const SHORTCUT_BACKGROUNDS:= ["courier"]



static func gain_shortcut(count: int = 1) -> String:
	if Daily.rule("one_road"):
		return L.t("daily.no_shortcut")
	if Run.shortcuts >= SHORTCUT_MAX:
		return L.t("shortcut.full", { "max": SHORTCUT_MAX })
	Run.shortcuts = mini(Run.shortcuts + count, SHORTCUT_MAX)
	return L.t("shortcut.gained", { "count": Run.shortcuts })



static func shortcut_guide() -> Merc:
	for merc in Battle.party:
		if merc is Merc and not merc.undead and merc.background in SHORTCUT_BACKGROUNDS:
			return merc
	return null



static func shortcut_options() -> Array:
	if Run.map.is_empty() or Run.shortcuts <= 0:
		return []
	var row: int = Run.map_pos[0]
	if row < 0 or row >= rows_count() - 1:
		return []
	var linked:= options()
	return Run.map["rows"][row + 1].filter(func(node): return node not in linked)


# 抜け道を 1回使ったあとの残り（デイリー「抜け道だらけ」では減らない）
static func shortcuts_after() -> int:
	return maxi(Run.shortcuts, 1) if Daily.rule("shortcuts") else Run.shortcuts - 1


# デイリー「霧の道」：今選べる段より先は、マスの中身が見えない（ボスは見せる）
static func fogged(node: Dictionary) -> bool:
	return Daily.rule("fog") and node.get("kind", "") != BOSS and int(node.get("row", -1)) > int(Run.map_pos[0]) + 1


static func can_shortcut(node: Dictionary) -> bool:
	return node in shortcut_options()


static func node_at(row: int, col: int) -> Dictionary:
	if Run.map.is_empty():
		return {}
	if row >= rows_count():
		return Run.map["boss"]
	if row < 0 or col < 0 or col >= Run.map["rows"][row].size():
		return {}
	return Run.map["rows"][row][col]



static func current() -> Dictionary:
	return node_at(Run.map_pos[0], Run.map_pos[1]) if Run.map_pos[0] >= 0 else {}



static func options() -> Array:
	if Run.map.is_empty():
		return []
	var row: int = Run.map_pos[0]
	if row < 0:
		return Run.map["rows"][0].duplicate()
	if row >= rows_count():
		return []
	if row == rows_count() - 1:
		return [Run.map["boss"]]
	var found:= []
	for col in current()["next"]:
		found.append(Run.map["rows"][row + 1][col])
	return found


static func can_go(node: Dictionary) -> bool:
	return node in options()




static func luck_of(node: Dictionary) -> int:
	if not node.has("luck"):
		node["luck"] = randi() % 100
	return node["luck"]



static func is_lucky(node: Dictionary) -> bool:
	var chained: bool = not Run.chain.is_empty() and Run.chain.get("layer", 0) == Events.layer()
	return luck_of(node) < Events.JACKPOT_CHANCE and Events.jackpot_open() and not chained


static func contract_of(node: Dictionary) -> Dictionary:
	if node["kind"] == BOSS:

		if node.get("gate", "") != "":
			return TrueCalamity.gate_contract(node["gate"])
		return Calamities.boss_contract(Run.calamity, boss_kind(Run.act))
	return node.get("contract", {})



static func boss_label(node: Dictionary = {}) -> String:
	if node.is_empty() and not Run.map.is_empty():
		node = Run.map["boss"]
	if node.get("gate", "") != "":
		return TrueCalamity.gate_name(node["gate"])
	return Calamities.kind_name(boss_kind(Run.act))








static func arrive(node: Dictionary, force: bool = false, shortcut: bool = false) -> String:
	var by_shortcut: bool = shortcut and not force and not can_go(node) and can_shortcut(node)
	if node.is_empty() or not (force or can_go(node) or by_shortcut):
		return ""
	var combat: bool = node["kind"] in COMBAT
	if combat and not Run.can_pay_wages():
		return ""
	if by_shortcut:
		Run.shortcuts = shortcuts_after()
	Run.map_pos = [node["row"], node["col"]]
	Run.map_path.append([node["row"], node["col"]])
	Daily.reseed_here("arrive")
	Run.squares += 1
	Tally.note_visit(node["kind"])

	var route_lines:= Quests.check_routes()
	if not route_lines.is_empty():
		Run.quest_note = "\n".join(route_lines) if Run.quest_note == "" else Run.quest_note + "\n" + "\n".join(route_lines)
	if combat:
		if Run.wages_prepaid:
			Run.wages_prepaid = false
		else:
			Run.pay_wages()

		Run.repaired_on_depart = Repair.auto_depart(Battle.party)

		Guide.settle_fights(node)
		Run.contract = contract_of(node)

		if Run.crone_wager and not Run.contract.is_empty():
			Run.crone_wager = false
			Run.contract = Run.contract.duplicate(true)
			Contracts.crone_raise(Run.contract)

		Quests.arrive_fight(node)

		Run.camp_state = {}
		Run.place = "battle"
		return "battle"

	Run.repaired_on_depart = Repair.auto_depart(Battle.party)

	if node["kind"] in [EVENT, CHEST, TOWN] and Supplies.stat("visit_heal_percent") > 0:
		for merc in Battle.party:
			Run.heal_percent(merc, Supplies.stat("visit_heal_percent"))
	if node["kind"] == EVENT:

		var tier:= tier_at(Run.act, node["row"])
		Events.forced_luck = luck_of(node)

		var well:= Quests.arrive_event(node)
		if well != "":
			Run.pending_event = Events.make(well, Battle.party, (tier - 1) * 2)

		elif node.has("plan"):
			Run.pending_event = Events.pick_planned(node["plan"], Battle.party, (tier - 1) * 2)
		else:
			Run.pending_event = Events.pick(Battle.party, (tier - 1) * 2)
		Events.forced_luck = -1

		node.erase("hint")
		node.erase("plan")
		Run.preview_event = false
		Run.place = "event" if not Run.pending_event.is_empty() else "map"
		return Run.place
	if node["kind"] == CHEST:


		Run.chest_pouch = ""
		Run.chest_found = Supplies.open_chest(Run.act, String(node.get("chest_item", "")))

		Run.chest_omen = Omens.gain("chest") if node.get("omen", false) and not node.get("used", false) else ""

		Run.chest_consumable = ""
		Run.chest_way = ""
		if not node.get("used", false):
			# 宝箱からは、使い切りの品か道具袋の品のどちらか1つと、抜け道1つが必ず出る
			if randi() % 2 == 0:
				Run.chest_pouch = Pouch.roll(Run.act)
			else:
				Run.chest_consumable = Consumables.roll()
				Consumables.gain(Run.chest_consumable)
			Run.chest_way = L.t("event.fx.shortcut") if Run.shortcuts < SHORTCUT_MAX else L.t("event.fx.shortcut_full", { "max": SHORTCUT_MAX })
			if Daily.rule("one_road"):
				Run.chest_way = ""
			gain_shortcut()
		node["used"] = true
		Run.place = "map"
		return "chest"

	if node["kind"] == TOWN and Run.markup_pending > 0:
		node["markup"] = Run.markup_pending
		Run.markup_pending = 0

	if node["kind"] == TOWN:
		var guard:= Quests.arrive_town(node)
		if not guard.is_empty():
			Run.contract = guard
			Run.camp_state = {}
			Run.place = "battle"
			return "battle"

	if node["kind"] == TOWN:
		Market.enter_town(node)
	Run.place = "site"
	return "site"




static func act_name(act: int) -> String:
	return L.t(ACT_NAMES[clampi(shown_act(act), 0, ACT_NAMES.size() - 1)])



static func boss_kind(act: int) -> String:
	return Calamities.KINDS[clampi(act, 0, ACTS - 1)]



static func place_text() -> String:
	var row: int = Run.map_pos[0]
	if row < 0:
		return L.t("map.place.entrance", { "act": act_name(Run.act) })
	if row >= rows_count():
		return L.t("map.place.end", { "act": act_name(Run.act) })

	return L.t("map.place.row", { "act": act_name(Run.act), "row": row + 1, "rows": rows_count() + 1 })



static func place_at() -> Dictionary:
	if Run.map.is_empty():
		return {}
	return { "act": Run.act, "row": int(Run.map_pos[0]), "rows": rows_count() }



static func place_text_at(at: Dictionary) -> String:
	var act:= int(at.get("act", 0))
	var row:= int(at.get("row", -1))
	var rows:= int(at.get("rows", ROWS))
	if row < 0:
		return L.t("map.place.entrance", { "act": act_name(act) })
	if row >= rows:
		return L.t("map.place.end", { "act": act_name(act) })
	return L.t("map.place.row", { "act": act_name(act), "row": row + 1, "rows": rows + 1 })




const STORY_LANDS:= ["map.story_lands.0", "map.story_lands.1", "map.story_lands.2", "map.story_lands.3"]



static func story_day() -> int:
	if Run.map.is_empty():
		return 1
	var row: int = Run.map_pos[0]
	var here: int = rows_count() + 1 if row >= rows_count() else row + 1
	return maxi(shown_act(clampi(Run.act, 0, STORY_LANDS.size() - 1)) * ((QUICK_ROWS if Run.quick else ROWS) + 1) + maxi(here, 0), 1)



static func story_land(boss: bool = false) -> String:
	var land: String = L.t(STORY_LANDS[clampi(Run.act, 0, STORY_LANDS.size() - 1)])
	if not boss or Run.map.is_empty() or Run.map_pos[0] < rows_count():
		return land
	if Run.act >= ACTS:
		return L.t("map.story.boss", { "boss": boss_label() })
	var kind:= boss_kind(Run.act)
	var boss_info: Dictionary = Calamities.CALAMITIES.get(Run.calamity, {}).get(kind, {})
	return L.t("map.story.boss_named", { "kind": Calamities.kind_name(kind), "name": L.t(boss_info["name"]) }) if boss_info.has("name") else land



static func story_where(boss: bool = false) -> String:
	return L.t("map.story.where", { "land": story_land(boss), "day": story_day() })



static func rows_to_boss() -> int:
	return rows_count() - Run.map_pos[0]



static func describe(node: Dictionary) -> String:
	var kind: String = node["kind"]
	if kind == BOSS:
		return contract_of(node)["name"]
	if kind in COMBAT:
		var contract: Dictionary = node["contract"]

		if node.get("ruin", false):
			return L.t("map.describe.ruin", { "name": L.t(Relics.RUIN_NAME), "skulls": "☠".repeat(contract["skulls"]) })
		if node.get("barrow", false):
			return L.t("map.describe.barrow", { "skulls": "☠".repeat(contract["skulls"]) })
		var mark:= L.t("map.describe.revenant") if contract.has("revenant") else ""
		return L.t("map.describe.fight", { "kind": kind_name(kind), "faction": EnemyTypes.faction_name(contract["faction"]), "skulls": "☠".repeat(contract["skulls"]), "mark": mark })

	if kind == TOWN and node.has("trade"):
		return Trade.town_name(node)
	return kind_name(kind)
