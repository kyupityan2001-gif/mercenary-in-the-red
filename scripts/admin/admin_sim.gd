class_name AdminSim
extends RefCounted

# 管理者モードの戦役・賭け試合で使う、自動で進む戦いの計算（試作）。
#
# - 描画とは切り離した計算だけのクラス。同じシード・同じ入力なら、必ず同じ結果になる。
#   乱数はシード付きの RandomNumberGenerator だけを使う（randomize() も時刻も使わない）。
# - ゴーストのAI: 傭兵ごとに毎ターン 1つ行動する。自分の札から枚数に応じた確率で候補を 2枚選び、
#   使った結果を試して、点数の高いほうを使う。行動順は決めてあり、前の行動の結果を見て次が選ぶ。
#   効果のない使い方はしない（点数が上がらない使い方は選ばない）。ドローの札は「味方全体への筋力バフ」
#   （重ねがけ上限あり）に置き換える。攻撃先は予告しない。相手の手札や山札は見ない。
#
# 部隊（unit）は Dictionary:
#   name, side(0/1), hp, max, block, str, poison, weak, vuln, bleed, burn,
#   deck(札の配列のインデックス。-1 なら札を持たない単純な部隊), atk, block_gain(毎ターン得るブロック)

const STATUS_KEYS:= ["poison", "weak", "vuln", "bleed", "burn"]

var rng:= RandomNumberGenerator.new()

var units: Array = []

var decks: Array = []

var side_buff:= [0, 0]

var reserve: Array = []

var log_lines: PackedStringArray = []

var turn:= 0

var options:= {}


# ---- 札 ----

static func card_from_data(data: CardData) -> Dictionary:
	if data == null:
		return {}
	var card:= { "name": data.card_name, "damage": data.damage, "hits": maxi(data.hits, 1), "all": data.target_all,
		"block": data.block + data.block_self, "block_all": data.block_all, "heal": data.heal_ally + data.heal_owner,
		"draw": data.draw + data.tier_draw + data.once_draw + data.kill_draw }
	for key in ["poison", "weak", "bleed", "burn"]:
		card["e_" + key] = int(data.enemy_statuses.get(key, 0)) + int(data.all_enemy_statuses.get(key, 0))
	card["e_vuln"] = int(data.enemy_statuses.get("vulnerable", 0)) + int(data.all_enemy_statuses.get("vulnerable", 0))
	card["all_status"] = not data.all_enemy_statuses.is_empty()
	card["str"] = int(data.self_statuses.get("strength", 0)) + int(data.allies_statuses.get("strength", 0))
	# 毒3倍（相手の毒を、上限つきで増やす）。毒が無い相手には効かない。
	card["e_ptriple"] = int(data.poison_triple)
	return card


static func card_useful(card: Dictionary) -> bool:
	if card.is_empty():
		return false
	for key in ["damage", "block", "block_all", "heal", "draw", "e_poison", "e_weak", "e_vuln", "e_bleed", "e_burn", "e_ptriple", "str"]:
		if int(card.get(key, 0)) > 0:
			return true
	return false


# 傭兵 1人の札（枚数ぶん重ねる）。意味のない札は外す。
static func deck_of_merc(merc: Merc) -> Array:
	var deck: Array = []
	for path in merc.cards:
		var card:= card_from_data(merc.card_data(path))
		if not card_useful(card):
			continue
		for i in int(merc.cards[path]):
			deck.append(card)
	return deck


static func deck_of_paths(paths: Array) -> Array:
	var deck: Array = []
	for path in paths:
		if ResourceLoader.exists(path):
			var card:= card_from_data(load(path) as CardData)
			if card_useful(card):
				deck.append(card)
	return deck


# ---- 部隊を置く ----

func add_unit(side: int, unit_name: String, hp: int, deck: Array = [], atk: int = 0, block_gain: int = 0) -> Dictionary:
	var deck_index:= -1
	if not deck.is_empty():
		decks.append(deck)
		deck_index = decks.size() - 1
	var unit:= { "name": unit_name, "side": side, "hp": maxi(hp, 1), "max": maxi(hp, 1), "block": 0, "str": 0,
		"poison": 0, "weak": 0, "vuln": 0, "bleed": 0, "burn": 0, "deck": deck_index, "atk": atk, "block_gain": block_gain,
		"confused": 0, "policy": "balanced" }
	units.append(unit)
	return unit


# 先に戦う部隊（領主の兵など）が全員倒れたら、reserve の部隊が加わる。
func add_reserve(unit: Dictionary) -> void:
	units.erase(unit)
	reserve.append(unit)


func living(side: int) -> Array:
	return units.filter(func(unit): return unit["side"] == side and unit["hp"] > 0)


# ---- 1回の戦い ----

# options: max_turns, retreat_percent(side 0 の残りHPの割合がこれを下回ったら撤退), regen[side],
#          block_per_turn[side]
func run(seed_value: int, opts: Dictionary = {}) -> Dictionary:
	rng.seed = seed_value
	options = opts
	var max_turns: int = opts.get("max_turns", 30)
	var start_total:= _side_hp(0) + _reserve_hp()
	var outcome:= "timeout"
	for t in range(1, max_turns + 1):
		turn = t
		for side in [0, 1]:
			_start_side_turn(side)
			for unit in units.duplicate():
				if unit["side"] != side or unit["hp"] <= 0:
					continue
				_act(unit)
				if _check_reserve():
					pass
				if living(1 - side).is_empty() and (side == 1 or reserve.is_empty()):
					break
			_end_side_turn(side)
			if living(1).is_empty():
				outcome = "win"
				break
			_check_reserve()
			if living(0).is_empty():
				outcome = "lose"
				break
		if outcome != "timeout":
			break
		var percent: int = opts.get("retreat_percent", 0)
		if percent > 0 and start_total > 0 and (_side_hp(0) + _reserve_hp()) * 100 < start_total * percent:
			outcome = "retreat"
			_log("団の残りが少なくなったので撤退した。")
			break
	if outcome == "timeout":
		_log("%dターンで決着がつかず、撤退した。" % max_turns)
	return { "outcome": outcome, "turns": turn, "log": log_lines, "units": units }


func _side_hp(side: int) -> int:
	var total:= 0
	for unit in living(side):
		total += int(unit["hp"])
	return total


func _reserve_hp() -> int:
	var total:= 0
	for unit in reserve:
		total += int(unit["hp"])
	return total


func _check_reserve() -> bool:
	if reserve.is_empty() or not living(0).is_empty():
		return false
	_log("領主の兵が崩れた。傭兵団が引き継ぐ！")
	units.append_array(reserve)
	reserve.clear()
	return true


func _start_side_turn(side: int) -> void:
	for unit in living(side):
		unit["block"] = int(unit["block_gain"]) + int(options.get("block_per_turn", [0, 0])[side])
		for key in ["poison", "bleed", "burn"]:
			if int(unit[key]) > 0:
				unit["hp"] = int(unit["hp"]) - int(unit[key])
				if key != "bleed":
					unit[key] = int(unit[key]) - 1
				if unit["hp"] <= 0:
					_log("%s は %s で倒れた。" % [unit["name"], { "poison": "毒", "bleed": "出血", "burn": "火傷" }[key]])
					break
	var regen: int = options.get("regen", [0, 0])[side]
	if regen > 0 and not living(side).is_empty():
		var weakest: Dictionary = _weakest(living(side))
		weakest["hp"] = mini(int(weakest["max"]), int(weakest["hp"]) + regen)


func _end_side_turn(side: int) -> void:
	for unit in living(side):
		for key in ["weak", "vuln", "confused"]:
			unit[key] = maxi(int(unit[key]) - 1, 0)


func _weakest(list: Array) -> Dictionary:
	var best: Dictionary = list[0]
	for unit in list:
		if float(unit["hp"]) / float(unit["max"]) < float(best["hp"]) / float(best["max"]):
			best = unit
	return best


# ---- 行動 ----

func _act(unit: Dictionary) -> void:
	var foes:= living(1 - int(unit["side"]))
	if foes.is_empty():
		return
	# 同士討ち: 惑わされた部隊は、自分の味方を殴る。
	if int(unit.get("confused", 0)) > 0:
		var mates: Array = living(int(unit["side"])).filter(func(other): return other != unit)
		if not mates.is_empty():
			var mate: Dictionary = mates[rng.randi_range(0, mates.size() - 1)]
			var hurt:= _hit(unit, mate, maxi(int(unit["atk"]), AdminConfig.AI_BASIC_ATTACK), 1)
			_log("%s は惑わされ、味方の %s を殴った（%d）" % [unit["name"], mate["name"], hurt])
			return
	if unit.get("fizzle", false):
		_log("%s は呪文を唱えた……が、何も起きない。" % unit["name"])
		return
	if int(unit.get("blast", 0)) > 0:
		var notes: PackedStringArray = []
		for foe in foes:
			notes.append("%s に %d" % [foe["name"], _hit(unit, foe, int(unit["blast"]), 1)])
		_log("%s の炎（%s）" % [unit["name"], "、".join(notes)])
		return
	if int(unit["deck"]) < 0:

		var target: Dictionary = foes[rng.randi_range(0, foes.size() - 1)]
		var dealt:= _hit(unit, target, int(unit["atk"]), 1)
		_log("%s の攻撃 → %s に %d" % [unit["name"], target["name"], dealt])
		return
	var choice:= choose(unit)
	if choice.is_empty():
		# 点数の上がる札が無いときは、基本の攻撃。
		var target: Dictionary = _best_basic_target(unit, foes)
		var dealt:= _hit(unit, target, AdminConfig.AI_BASIC_ATTACK, 1)
		_log("%s の基本の攻撃 → %s に %d" % [unit["name"], target["name"], dealt])
		return
	_apply(unit, choice["card"], choice["target"], true)


# 基本の攻撃の狙い: 見えている守り（ブロック）を差し引いて、いちばん削れる相手。
func _best_basic_target(unit: Dictionary, foes: Array) -> Dictionary:
	var best: Dictionary = foes[0]
	var best_gain:= -INF
	var before:= _score(int(unit["side"]), unit["policy"])
	for foe in foes:
		var saved:= _snapshot()
		_hit(unit, foe, AdminConfig.AI_BASIC_ATTACK, 1)
		var gain:= _score(int(unit["side"]), unit["policy"]) - before
		_restore(saved)
		if gain > best_gain:
			best_gain = gain
			best = foe
	return best


# AI: 札の候補を 2枚（枚数に応じた確率で）選び、試した結果の点数が高いほうを返す。
# 点数が上がらない使い方は選ばない（候補が両方だめなら、ほかの札から点数の上がるものを探す）。
func choose(unit: Dictionary) -> Dictionary:
	var deck: Array = decks[int(unit["deck"])]
	if deck.is_empty():
		return {}
	var picks: Array = []
	var first:= rng.randi_range(0, deck.size() - 1)
	picks.append(first)
	if deck.size() > 1:
		var second:= rng.randi_range(0, deck.size() - 2)
		if second >= first:
			second += 1
		picks.append(second)
	var best:= _best_of(unit, picks.map(func(i): return deck[i]))
	if best.is_empty():
		best = _best_of(unit, deck)
	return best


func _best_of(unit: Dictionary, cards: Array) -> Dictionary:
	var best:= {}
	var best_gain:= 0.0
	var before:= _score(int(unit["side"]), unit["policy"])
	for card in cards:
		var targets: Array = [null]
		if int(card.get("damage", 0)) > 0 or _has_enemy_status(card):
			if not card.get("all", false) and not card.get("all_status", false):
				targets = living(1 - int(unit["side"]))
		for target in targets:
			var saved:= _snapshot()
			_apply(unit, card, target, false)
			var gain:= _score(int(unit["side"]), unit["policy"]) - before
			_restore(saved)
			if gain > best_gain + 0.001:
				best_gain = gain
				best = { "card": card, "target": target }
	return best


func _has_enemy_status(card: Dictionary) -> bool:
	for key in ["e_poison", "e_weak", "e_vuln", "e_bleed", "e_burn", "e_ptriple"]:
		if int(card.get(key, 0)) > 0:
			return true
	return false


# 局面の点数（side から見て）。policy は登録者が選んだ方針（AdminConfig.AI_POLICIES）。
# 毒・火傷はこの先のダメージの見込み（n + (n-1) + … 、相手の残りHPまで）で数える。
func _score(side: int, policy: String = "balanced") -> float:
	var weights: Dictionary = AdminConfig.AI_POLICIES.get(policy, AdminConfig.AI_POLICIES["balanced"])
	var own:= float(weights["own"])
	var foe:= float(weights["foe"])
	var total:= 0.0
	for unit in units:
		var alive: bool = int(unit["hp"]) > 0
		if unit["side"] == side:
			if alive:
				total += own * (float(unit["hp"]) + 0.6 * float(unit["block"])) + 4.0 * float(unit["str"])
		else:
			if alive:
				var hp:= float(unit["hp"])
				var poison:= float(unit["poison"])
				var burn:= float(unit["burn"])
				var later:= minf(poison * (poison + 1.0) / 2.0, hp) * 0.8 + minf(burn * (burn + 1.0) / 2.0, hp) * 0.6
				later += minf(3.0 * float(unit["bleed"]), hp) * 0.8
				total -= foe * (hp + 0.5 * float(unit["block"]))
				total += foe * later
				total += 3.0 * float(unit["weak"]) + 2.0 * float(unit["vuln"]) + 5.0 * float(unit.get("confused", 0))
			else:
				total += foe * 25.0
	total += 3.0 * float(side_buff[side])
	return total


func _snapshot() -> Array:
	var copy: Array = []
	for unit in units:
		copy.append(unit.duplicate())
	return [copy, side_buff.duplicate()]


func _restore(saved: Array) -> void:
	for i in units.size():
		var kept: Dictionary = saved[0][i]
		for key in kept:
			units[i][key] = kept[key]
	side_buff = saved[1]


func _apply(unit: Dictionary, card: Dictionary, target, real: bool) -> void:
	var side: int = unit["side"]
	var foes:= living(1 - side)
	var allies:= living(side)
	var notes: PackedStringArray = []
	if int(card.get("damage", 0)) > 0 and not foes.is_empty():
		var hit_list: Array = foes if card.get("all", false) else [target if target != null else foes[0]]
		for foe in hit_list:
			var dealt:= _hit(unit, foe, int(card["damage"]), int(card.get("hits", 1)))
			notes.append("%s に %d" % [foe["name"], dealt])
	if int(card.get("block", 0)) > 0:
		unit["block"] = int(unit["block"]) + int(card["block"])
		notes.append("ブロック %d" % int(card["block"]))
	if int(card.get("block_all", 0)) > 0:
		for ally in allies:
			ally["block"] = int(ally["block"]) + int(card["block_all"])
		notes.append("味方全員にブロック %d" % int(card["block_all"]))
	if int(card.get("heal", 0)) > 0 and not allies.is_empty():
		var weakest:= _weakest(allies)
		weakest["hp"] = mini(int(weakest["max"]), int(weakest["hp"]) + int(card["heal"]))
		notes.append("%s を %d 回復" % [weakest["name"], int(card["heal"])])
	if int(card.get("str", 0)) > 0:
		unit["str"] = int(unit["str"]) + int(card["str"])
		notes.append("筋力 +%d" % int(card["str"]))

	if int(card.get("draw", 0)) > 0 and side_buff[side] < AdminConfig.AI_STRENGTH_BUFF_CAP:
		var add:= mini(AdminConfig.AI_DRAW_BUFF, AdminConfig.AI_STRENGTH_BUFF_CAP - side_buff[side])
		side_buff[side] += add
		for ally in allies:
			ally["str"] = int(ally["str"]) + add
		notes.append("味方全体の筋力 +%d（ドローの代わり）" % add)
	if _has_enemy_status(card) and not foes.is_empty():
		var status_list: Array = foes if (card.get("all", false) or card.get("all_status", false)) else [target if target != null else foes[0]]
		for foe in status_list:
			for key in ["poison", "weak", "vuln", "bleed", "burn"]:
				foe[key] = int(foe[key]) + int(card.get("e_" + key, 0))
			# 毒3倍: 今の毒を 3倍に（増える量は札の上限まで）。毒が無ければ何も起きない。
			if int(card.get("e_ptriple", 0)) > 0 and int(foe["poison"]) > 0:
				foe["poison"] = int(foe["poison"]) + mini(int(foe["poison"]) * 2, int(card["e_ptriple"]))
		notes.append("状態異常")
	if real:
		_log("%s「%s」%s" % [unit["name"], card.get("name", "?"), "（" + "、".join(notes) + "）" if not notes.is_empty() else ""])


func _hit(attacker: Dictionary, target: Dictionary, base: int, hits: int) -> int:
	var total:= 0
	for i in hits:
		if int(target["hp"]) <= 0:
			break
		var amount:= float(base + int(attacker["str"]))
		if int(attacker["weak"]) > 0:
			amount *= 0.75
		if int(target["vuln"]) > 0:
			amount *= 1.5
		var damage:= maxi(int(amount), 0)
		var blocked:= mini(int(target["block"]), damage)
		target["block"] = int(target["block"]) - blocked
		damage -= blocked
		target["hp"] = int(target["hp"]) - damage
		total += damage
	return total


func _log(text: String) -> void:
	if log_lines.size() < 400:
		log_lines.append("[%d] %s" % [turn, text])
