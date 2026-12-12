class_name AdminPlay
extends RefCounted

# 管理者モードの戦役・賭け試合・斡旋の決まり（試作）。画面は admin_hub.gd。


# ---- 難易度ボーナス ----

static func campaign_bonus(band: Dictionary) -> float:
	return mini(int(band.get("difficulty", 0)), AdminConfig.DIFFICULTY_MAX) * AdminConfig.CAMPAIGN_BONUS_PER_LEVEL


static func bet_bonus(band: Dictionary) -> float:
	return mini(int(band.get("difficulty", 0)), AdminConfig.DIFFICULTY_MAX) * AdminConfig.BET_BONUS_PER_LEVEL


static func band_stars(band: Dictionary) -> String:
	var level:= mini(int(band.get("difficulty", 0)), AdminConfig.DIFFICULTY_MAX)
	return "★%d（戦役 HP+%d%% / 賭け試合 HP+%.1f%%）" % [level, int(campaign_bonus(band)), bet_bonus(band)]


static func band_mercs(band: Dictionary) -> Array:
	var list: Array = []
	for packed in band.get("members", []):
		list.append(SaveGame.unpack_merc(packed))
	return list


# ---- 斡旋（ガチャ）----

static func gacha_roll() -> Dictionary:
	if not AdminMeta.spend(AdminConfig.GACHA_COST):
		return {}
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash("gacha|%d" % AdminMeta.next_id())
	var total:= 0
	for rarity in AdminConfig.RARITIES:
		total += int(rarity["weight"])
	var roll:= rng.randi_range(1, total)
	var picked: String = AdminConfig.RARITIES[0]["id"]
	for rarity in AdminConfig.RARITIES:
		roll -= int(rarity["weight"])
		if roll <= 0:
			picked = rarity["id"]
			break
	var pool: Array = AdminConfig.GACHA_ITEMS.filter(func(item): return item["rarity"] == picked)
	if pool.is_empty():
		pool = AdminConfig.GACHA_ITEMS
	# 同じレア度の中でも出やすさ（weight、無ければ 1）がある。本物の魔法使いは伝説の中でも出にくい。
	var pool_total:= 0
	for one in pool:
		pool_total += int(one.get("weight", 1))
	var pick:= rng.randi_range(1, pool_total)
	var item: Dictionary = pool[0]
	for one in pool:
		pick -= int(one.get("weight", 1))
		if pick <= 0:
			item = one
			break
	AdminMeta.add_item(item["id"])
	return item


# ---- 戦役 ----

static func campaign_state(battle_id: String) -> Dictionary:
	AdminMeta.ensure()
	var all: Dictionary = AdminMeta.data["campaign"]
	if not all.has(battle_id):
		all[battle_id] = { "enemies": [], "cleared": false, "tries": 0 }
	return all[battle_id]


static func battle_info(battle_id: String) -> Dictionary:
	for battle in AdminConfig.CAMPAIGN_BATTLES:
		if battle["id"] == battle_id:
			return battle
	return {}


# 敵の今の HP と状態（前の戦いのダメージとデバフが残っている）。
static func enemy_now(battle_id: String) -> Array:
	var state:= campaign_state(battle_id)
	var info:= battle_info(battle_id)
	var list: Array = []
	for i in info["enemies"].size():
		var base: Dictionary = info["enemies"][i]
		var kept: Dictionary = state["enemies"][i] if i < state["enemies"].size() else {}
		list.append({ "name": base["name"], "hp": int(kept.get("hp", base["hp"])), "max": int(base["hp"]), "atk": int(base["atk"]),
			"block": int(base.get("block", 0)), "status": kept.get("status", {}), "carry": carry_rules(base) })
	return list


# デバフの引き継ぎの決まり（keep / half / clear）。敵ごとの "carry" が全体の決まりを上書きする。
static func carry_rules(enemy: Dictionary) -> Dictionary:
	var rules: Dictionary = AdminConfig.DEBUFF_CARRY.duplicate()
	for key in enemy.get("carry", {}):
		rules[key] = enemy["carry"][key]
	return rules


static func food_info(id: String) -> Dictionary:
	for food in AdminConfig.FOODS:
		if food["id"] == id:
			return food
	return {}


# 戦役の 1回の戦い。helper_index は倉庫の何番目を助っ人枠で使うか（-1 なら使わない）。
# food_id は厨房の料理（厨房が無い・空なら無し）。
static func run_campaign(battle_id: String, band_id: int, retreat_percent: int, helper_index: int, food_id: String = "") -> Dictionary:
	var info:= battle_info(battle_id)
	var band:= AdminMeta.band(band_id)
	if info.is_empty() or band.is_empty() or int(band["sorties"]) >= AdminConfig.SORTIES_PER_BAND or band["members"].is_empty():
		return {}
	var state:= campaign_state(battle_id)
	state["tries"] = int(state["tries"]) + 1
	var sim:= AdminSim.new()
	var hp_percent:= 100.0 + campaign_bonus(band) + (10.0 if AdminMeta.built("barracks") else 0.0)
	var helper:= AdminMeta.item_info(AdminMeta.take_item(helper_index)) if helper_index >= 0 else {}
	if helper.get("kind", "") == "gear":
		hp_percent += float(helper["hp_percent"])
	var food:= food_info(food_id) if AdminMeta.built("kitchen") else {}
	hp_percent += float(food.get("hp_percent", 0))

	var lords: Array = []
	for troop in info.get("lord_troops", []):
		lords.append(sim.add_unit(0, troop["name"], int(troop["hp"]), [], int(troop["atk"]), int(troop.get("block", 0))))
	var band_units: Array = []
	var mercs:= band_mercs(band)
	for merc in mercs:
		var unit:= sim.add_unit(0, merc.display_name, int(round(merc.max_hp * hp_percent / 100.0)), AdminSim.deck_of_merc(merc), AdminConfig.AI_BASIC_ATTACK)
		band_units.append(unit)
	var helper_unit:= {}
	if helper.get("kind", "") == "unit":
		helper_unit = sim.add_unit(0, "助っ人: " + helper["name"], int(helper["hp"]), [], int(helper["atk"]))
		for key in ["fizzle", "blast"]:
			if helper.has(key):
				helper_unit[key] = helper[key]
		band_units.append(helper_unit)
	if not lords.is_empty():
		for unit in band_units:
			sim.add_reserve(unit)

	var foes: Array = []
	for enemy in enemy_now(battle_id):
		if int(enemy["hp"]) <= 0:
			continue
		var unit:= sim.add_unit(1, enemy["name"], int(enemy["max"]), [], int(enemy["atk"]), int(enemy["block"]))
		unit["hp"] = int(enemy["hp"])
		for key in enemy["status"]:
			unit[key] = int(enemy["status"][key])
		foes.append(unit)
	for unit in band_units:
		if AdminMeta.built("walls"):
			unit["block"] = 10
		if AdminMeta.built("training"):
			unit["str"] = 1
		unit["block"] = int(unit["block"]) + int(food.get("block", 0))
		unit["str"] = int(unit["str"]) + int(food.get("strength", 0))
	if not food.is_empty():
		sim.log_lines.append("[0] 厨房の料理: %s（%s）" % [food["name"], food["text"]])
	# 助っ人の特技: 即死・同士討ち（戦いの始めに効く）
	if int(helper.get("kill", 0)) > 0:
		var living_foes: Array = foes.filter(func(f): return int(f["hp"]) > 0)
		living_foes.sort_custom(func(a, b): return int(a["hp"]) > int(b["hp"]))
		for victim in living_foes.slice(0, int(helper["kill"])):
			victim["hp"] = 0
			sim.log_lines.append("[0] %s が %s を問答無用で仕留めた！" % [helper["name"], victim["name"]])
	if int(helper.get("confuse", 0)) > 0:
		for foe in foes:
			foe["confused"] = int(helper["confuse"])
		sim.log_lines.append("[0] %s の術で、敵が惑わされた（%dターン）" % [helper["name"], int(helper["confuse"])])
	if AdminMeta.built("watchtower"):
		for foe in foes:
			foe["weak"] = int(foe["weak"]) + 2
	if helper.get("kind", "") == "device":
		for foe in foes:
			foe["hp"] = maxi(int(foe["hp"]) - int(helper["damage"]), 1)
		sim.log_lines.append("[0] %s で敵全員に %d" % [helper["name"], int(helper["damage"])])

	var seed_value:= hash("campaign|%s|%d|%d" % [battle_id, band_id, int(state["tries"])])
	var result:= sim.run(seed_value, { "max_turns": AdminConfig.CAMPAIGN_MAX_TURNS, "retreat_percent": retreat_percent,
		"block_per_turn": [3 if AdminMeta.built("smithy") else 0, 0] })


	var kept: Array = []
	var enemy_index:= 0
	for enemy in enemy_now(battle_id):
		if int(enemy["hp"]) <= 0:
			kept.append({ "hp": 0, "status": {} })
			continue
		var unit: Dictionary = foes[enemy_index]
		enemy_index += 1
		var status:= {}
		for key in AdminSim.STATUS_KEYS:
			var rule: String = enemy["carry"].get(key, "clear")
			var value: int = int(unit[key])
			if rule == "half":
				value = value / 2
			elif rule == "clear":
				value = 0
			if value > 0:
				status[key] = value
		kept.append({ "hp": maxi(int(unit["hp"]), 0), "status": status })
	state["enemies"] = kept

	# 倒れた傭兵は、死亡か引退（仮にランダム）。団から外れる。
	var fate_rng:= RandomNumberGenerator.new()
	fate_rng.seed = seed_value + 1
	var death_percent:= AdminConfig.FALLEN_DEATH_PERCENT_MEMORIAL if AdminMeta.built("memorial") else AdminConfig.FALLEN_DEATH_PERCENT
	var fallen: PackedStringArray = []
	var survivors: Array = []
	for i in mercs.size():
		var unit: Dictionary = band_units[i]
		if int(unit["hp"]) <= 0:
			var fate:= "死亡" if fate_rng.randi_range(1, 100) <= death_percent else "引退"
			fallen.append("%s（%s）" % [mercs[i].display_name, fate])
			band["lost"].append({ "name": mercs[i].display_name, "fate": fate })
		else:
			survivors.append(band["members"][i])
	band["members"] = survivors
	band["sorties"] = int(band["sorties"]) + 1

	# 防衛戦に負けると、砦の施設が壊れることがある（建て直すまで効かない）。
	var broken:= ""
	if info.get("defense", false) and result["outcome"] == "lose" and fate_rng.randi_range(1, 100) <= AdminConfig.DEFENSE_BREAK_PERCENT:
		var fort: Array = AdminMeta.data["built"].filter(func(id): return AdminConfig.FACILITIES[id]["group"] == "fort")
		if not fort.is_empty():
			var lost_id: String = fort[fate_rng.randi_range(0, fort.size() - 1)]
			AdminMeta.data["built"].erase(lost_id)
			broken = AdminConfig.FACILITIES[lost_id]["name"]

	var reward:= ""
	if result["outcome"] == "win":
		state["cleared"] = true
		Records.add_fame([["戦役: %s" % info["name"], int(info["reward_fame"])]])
		Records.save_records()
		AdminMeta.earn(int(info["reward_gold"]))
		reward = "名声 +%d、金庫 +%d" % [int(info["reward_fame"]), int(info["reward_gold"])]
	AdminMeta.save()
	return { "outcome": result["outcome"], "turns": result["turns"], "log": result["log"], "fallen": fallen, "reward": reward,
		"helper": helper.get("name", ""), "broken": broken, "food": food.get("name", "") }


# ---- 賭け試合 ----

static func bet() -> Dictionary:
	AdminMeta.ensure()
	return AdminMeta.data["bet"]


static func bet_active() -> bool:
	return bet().get("active", false)


static func bet_start(band_id: int, relics: Array) -> bool:
	if bet_active() or AdminMeta.band(band_id).is_empty() or AdminMeta.band(band_id)["members"].is_empty():
		return false
	if not AdminMeta.spend(AdminConfig.BET_FEE):
		return false
	AdminMeta.data["bet"] = { "active": true, "band": band_id, "wins": 0, "losses": 0, "earn": 0,
		"relics": relics.slice(0, AdminConfig.BET_RELIC_LIMIT), "upgrades": [], "pending": [], "reverse": false,
		"seed": hash("bet|%d" % AdminMeta.next_id()), "last_log": [] }
	AdminMeta.save()
	return true


static func gate_match() -> bool:
	return int(bet()["wins"]) in AdminConfig.BET_GATE_WINS


static func bet_choices() -> Array:
	var state:= bet()
	return AdminGhosts.fetch_choices(int(state["wins"]), AdminConfig.BET_CHOICES,
		hash("%d|%d|%d" % [int(state["seed"]), int(state["wins"]), int(state["losses"])]), gate_match())


static func relic_info(id: String) -> Dictionary:
	for relic in AdminConfig.BET_RELICS:
		if relic["id"] == id:
			return relic
	return {}


static func upgrade_info(id: String) -> Dictionary:
	for upgrade in AdminConfig.BET_UPGRADES:
		if upgrade["id"] == id:
			return upgrade
	return {}


static func bet_fight(ghost: Dictionary) -> Dictionary:
	var state:= bet()
	var band:= AdminMeta.band(int(state["band"]))
	var sim:= AdminSim.new()
	var hp_percent:= 100.0 + bet_bonus(band)
	var start_str:= 0
	var start_block:= 0
	var regen:= 0
	var start_poison:= 0
	var start_weak:= 0
	for id in state["relics"]:
		var relic:= relic_info(id)
		start_str += int(relic.get("strength", 0))
		start_block += int(relic.get("block", 0))
		regen += int(relic.get("regen", 0))
		start_poison += int(relic.get("start_poison", 0))
		start_weak += int(relic.get("start_weak", 0))
	var swaps:= 0
	for id in state["upgrades"]:
		var upgrade:= upgrade_info(id)
		hp_percent += float(upgrade.get("hp_percent", 0))
		start_str += int(upgrade.get("strength", 0))
		start_block += int(upgrade.get("block", 0))
		if upgrade.has("swap_card"):
			swaps += 1

	var mine: Array = []
	var mercs:= band_mercs(band)
	if state.get("reverse", false):
		mercs.reverse()
	for i in mercs.size():
		var merc: Merc = mercs[i]
		var deck:= AdminSim.deck_of_merc(merc)

		for s in swaps:
			if i == s % maxi(mercs.size(), 1) and not deck.is_empty():
				deck[0] = AdminSim.card_from_data(load(upgrade_info("swap")["swap_card"]) as CardData)
		var hp:= int(round(merc.max_hp * hp_percent / 100.0 * AdminConfig.BET_HP_MULT))
		var unit:= sim.add_unit(0, merc.display_name, hp, deck, AdminConfig.AI_BASIC_ATTACK)
		unit["str"] = start_str
		unit["block"] = start_block
		mine.append(unit)
	var ghost_bonus:= 100.0 + mini(int(ghost.get("difficulty", 0)), AdminConfig.DIFFICULTY_MAX) * AdminConfig.BET_BONUS_PER_LEVEL
	for member in ghost["members"]:
		var hp:= int(round(int(member["hp"]) * ghost_bonus / 100.0 * AdminConfig.BET_HP_MULT))
		var unit:= sim.add_unit(1, "相手の" + str(member["name"]), hp, AdminSim.deck_of_paths(member["cards"]), AdminConfig.AI_BASIC_ATTACK)
		unit["policy"] = str(ghost.get("policy", "balanced"))
		unit["poison"] = start_poison
		unit["weak"] = start_weak
	var seed_value:= hash("%d|fight|%d|%d" % [int(state["seed"]), int(state["wins"]), int(state["losses"])])
	var result:= sim.run(seed_value, { "max_turns": AdminConfig.BET_MAX_TURNS, "regen": [regen, 0] })
	var won: bool = result["outcome"] == "win"

	if result["outcome"] == "timeout":
		won = _total_hp(sim, 0) > _total_hp(sim, 1)
	var pay:= 0
	if won:
		pay = ghost_pay(ghost)
		state["wins"] = int(state["wins"]) + 1
		state["earn"] = int(state["earn"]) + pay
	else:
		state["losses"] = int(state["losses"]) + 1
	state["last_log"] = Array(result["log"]).slice(maxi(result["log"].size() - 60, 0))
	var finished:= int(state["wins"]) >= AdminConfig.BET_MAX_WINS or int(state["losses"]) >= AdminConfig.BET_MAX_LOSSES
	if won and not finished:
		state["pending"] = _upgrade_choices(state)
	if finished:
		_bet_finish(state)
	AdminMeta.save()
	return { "won": won, "pay": pay, "finished": finished, "log": result["log"], "turns": result["turns"] }


# 勝ったときの稼ぎ（賭け金に対する倍率は相手の強さから決まる）。
static func ghost_pay(ghost: Dictionary) -> int:
	var rate: float = float(ghost.get("pay", AdminGhosts.strength_info(ghost["strength"])["pay"]))
	return int(round(AdminConfig.BET_WIN_BASE * rate))


static func _total_hp(sim: AdminSim, side: int) -> int:
	var total:= 0
	for unit in sim.living(side):
		total += int(unit["hp"])
	return total


# 3・6・9勝目のあとは「中強化か変化」、それ以外は「小強化か変化」。
static func _upgrade_choices(state: Dictionary) -> Array:
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash("%d|up|%d" % [int(state["seed"]), int(state["wins"])])
	var tier:= "medium" if int(state["wins"]) in [3, 6, 9] else "small"
	var pool: Array = AdminConfig.BET_UPGRADES.filter(func(u): return u["tier"] == tier or u["tier"] == "change")
	var picks: Array = []
	while picks.size() < mini(3, pool.size()):
		var one: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
		if one["id"] not in picks:
			picks.append(one["id"])
	return picks


static func bet_pick_upgrade(id: String) -> void:
	var state:= bet()
	if id not in state["pending"]:
		return
	state["pending"] = []
	var upgrade:= upgrade_info(id)
	if upgrade.get("reverse_order", false):
		state["reverse"] = not state.get("reverse", false)
	else:
		state["upgrades"].append(id)
	AdminMeta.save()


static func _bet_finish(state: Dictionary) -> void:
	state["active"] = false
	state["pending"] = []
	AdminMeta.earn(int(state["earn"]))
	var band:= AdminMeta.band(int(state["band"]))
	AdminGhosts.submit_result({ "name": band.get("name", "?"), "earn": int(state["earn"]), "wins": int(state["wins"]),
		"losses": int(state["losses"]) })


static func ranking() -> Array:
	AdminMeta.ensure()
	var list: Array = [AdminConfig.BET_TOP_GHOST.duplicate()]
	list[0]["ghost"] = true
	list.append_array(AdminMeta.data["bet_best"])
	list.sort_custom(func(a, b): return int(a.get("earn", 0)) > int(b.get("earn", 0)))
	return list


# 順位の称号（仮）。無ければ空。
static func rank_title(rank: int) -> String:
	for pair in AdminConfig.BET_TITLES:
		if rank <= int(pair[0]):
			return str(pair[1])
	return ""
