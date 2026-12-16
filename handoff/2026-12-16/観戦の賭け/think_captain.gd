extends RefCounted
# 試し用：自分の団（傭兵の側）を、相手の AI（GhostDeck）と同じ考え方で動かす。
# 番の始めに、手札からエネルギーの範囲で使える札の組を全部試し（多ければ上位だけ残す）、点の一番高い組を選ぶ。
# 点の付け方は GhostDeck._value と同じ重み・同じ考え方（ダメージ・倒せるか・柔らかい相手・守りは受けそうな分まで・状態異常・引く・エネルギー）。
# 相手の予告は見ない（受けそうなダメージは、相手の山札の平均から見積もる。GhostDeck と同じ）。

const SEARCH_LIMIT:= 2000
const BEAM:= 64

static var plan_turn:= -1
static var plan: Array = []
static var orderer: GhostDeck = null


static func _w(battle: Node, key: String) -> float:
	if battle.ghost_deck != null:
		return float(battle.ghost_deck.weights.get(key, GhostDeck.WEIGHTS[key]))
	return float(GhostDeck.WEIGHTS[key])


# 相手の団が次の番に出しそうなダメージの合計（相手の山札の平均から。GhostDeck の ghost_threat_total と同じ考え方）
static func _foe_threat_total(battle: Node) -> float:
	var deck: GhostDeck = battle.ghost_deck
	if deck == null:
		return 6.0 * battle._living_mercs().size()
	var all_cards: Array = deck.piles.draw_pile + deck.piles.hand + deck.piles.discard_pile
	var attacks:= 0
	var total:= 0.0
	for instance in all_cards:
		var card: CardData = instance.data
		var owner = instance.foe
		if card == null or owner == null or owner.is_dead() or card.unplayable:
			continue
		if card.damage > 0:
			attacks += 1
			var each: int = battle.ghost_card_number({ "enemy": owner, "data": card })
			if each < 0:
				each = card.damage
			total += float(each * maxi(card.hits, 1)) * (float(battle._living_mercs().size()) * 0.6 if card.target_all else 1.0)
	if attacks == 0 or all_cards.is_empty():
		return 0.0
	var share:= float(attacks) / float(all_cards.size())
	var expected: float = minf(5.0 * share, 3.0)
	return total / float(attacks) * expected


# その傭兵が次の番に受けそうなダメージ（先頭・挑発ほど多い。GhostDeck と同じ重み）
static func _threat(battle: Node, merc: Merc, total: float) -> float:
	var line: Array = battle._living_mercs()
	if line.is_empty() or merc not in line:
		return 0.0
	if line.size() == 1:
		return total
	var sum:= 0.0
	var mine:= 0.0
	for one in line:
		var w:= 1.0
		if one == line[0]:
			w += 1.5
		if one.get_status("taunt") > 0:
			w += 3.0
		w += clampf(1.0 - float(one.hp) / maxf(float(one.max_hp), 1.0), 0.0, 1.0)
		sum += w
		if one == merc:
			mine = w
	return total * mine / maxf(sum, 0.001)


static func _per_hit(battle: Node, card: CardData, user: Merc) -> int:
	return battle._card_base_damage(card, user) + user.get_status("strength")


static func _value(battle: Node, instance: CardInstance, total_threat: float) -> float:
	var card: CardData = instance.data
	var user: Merc = instance.owner
	var foes: Array = battle._living_enemies()
	var targets:= maxi(foes.size(), 1)
	if card.hp_cost > 0 and user.hp - card.hp_cost < user.max_hp * _w(battle, "self_hp_floor"):
		return -1000.0
	var score:= 0.0
	if card.lasting:
		score += 4.0 * _w(battle, "buff")
	var weakest:= 99999
	for foe in foes:
		weakest = mini(weakest, int(foe.hp) + int(foe.block))
	if card.damage > 0:
		var per: int = _per_hit(battle, card, user)
		var hit: int = per * maxi(card.hits, 1)
		if card.target_all:
			score += hit * targets * _w(battle, "damage")
		else:
			score += hit * _w(battle, "damage")
			if hit >= weakest:
				score += _w(battle, "kill")
			var soft:= 0.0
			var pool: Array = battle._card_pool(card, user, battle._card_reach(card, user)) if card.needs_target() else foes
			for foe in pool:
				var through:= maxf(float(hit) - float(foe.block) - float(foe.armor), 0.0)
				soft = maxf(soft, through * 0.5 + minf(through / maxf(float(foe.hp), 1.0), 1.0) * 8.0)
			score += soft * _w(battle, "soft")
	var need: float = maxf(_threat(battle, user, total_threat) - float(user.block), 0.0)
	var danger: float = 1.0 + (1.0 - clampf(float(user.hp) / maxf(float(user.max_hp), 1.0), 0.0, 1.0))
	var own_block:= card.block + card.block_self
	if own_block > 0:
		var amount: int = battle._block_amount(user, own_block, card)
		score += minf(float(amount), need) * _w(battle, "block") * danger
	if card.block_all > 0 or card.block_front > 0:
		var shared:= 0.0
		for ally in battle._living_mercs():
			var a_need: float = maxf(_threat(battle, ally, total_threat) - float(ally.block), 0.0)
			var a_danger: float = 1.0 + (1.0 - clampf(float(ally.hp) / maxf(float(ally.max_hp), 1.0), 0.0, 1.0))
			var base:= card.block_all if card.block_all > 0 else card.block_front
			shared += minf(float(battle._block_amount(user, base, card)), a_need) * a_danger
			if card.block_all <= 0:
				break
		score += shared * _w(battle, "block")
	for id in card.enemy_statuses:
		score += int(card.enemy_statuses[id]) * _w(battle, "status")
	for id in card.all_enemy_statuses:
		score += int(card.all_enemy_statuses[id]) * targets * _w(battle, "status")
	for id in card.self_statuses:
		score += int(card.self_statuses[id]) * _w(battle, "buff")
	for id in card.allies_statuses:
		score += int(card.allies_statuses[id]) * _w(battle, "buff") * battle._living_mercs().size()
	score += (card.draw + card.once_draw) * _w(battle, "draw")
	score += (card.energy_gain + card.next_energy) * _w(battle, "energy")
	# 数字の無い札（樽・罠・柵など）にも少し点を付ける（何もしないよりは使う）
	if score == 0.0 and not card.unplayable:
		score = 1.0
	return score


static func _make_plan(battle: Node) -> void:
	plan = []
	if orderer == null:
		orderer = GhostDeck.new()
	var total_threat:= _foe_threat_total(battle)
	var usable: Array = []
	var values:= {}
	for i in battle.hand.size():
		var instance: CardInstance = battle.hand[i]
		var card: CardData = instance.data
		var user: Merc = instance.owner
		if card == null or card.unplayable or user == null or user.is_dead():
			continue
		if battle.card_block_reason(card, user) != "":
			continue
		if card.needs_target():
			var pool: Array = battle._card_pool(card, user, battle._card_reach(card, user))
			if pool.filter(func(e): return not e.is_dead() and not battle.enemy_hidden(e, card, user)).is_empty():
				continue
		usable.append(i)
		values[i] = _value(battle, instance, total_threat)
	var frontier: Array = [{ "picked": [], "left": int(battle.energy), "score": 0.0, "next": 0 }]
	var results: Array = []
	var tried:= 0
	while not frontier.is_empty():
		var grown: Array = []
		for state in frontier:
			results.append(state)
			for k in range(int(state["next"]), usable.size()):
				var index: int = usable[k]
				var cost: int = battle.card_cost(battle.hand[index])
				if cost < 0:
					cost = int(state["left"])
				if cost > int(state["left"]):
					continue
				var picked: Array = state["picked"].duplicate()
				picked.append(index)
				grown.append({ "picked": picked, "left": int(state["left"]) - cost, "score": float(state["score"]) + float(values[index]), "next": k + 1 })
				tried += 1
		if tried > SEARCH_LIMIT and grown.size() > BEAM:
			grown.sort_custom(func(a, b): return a["score"] > b["score"])
			grown = grown.slice(0, BEAM)
		frontier = grown
	results.sort_custom(func(a, b): return a["score"] > b["score"] if a["score"] != b["score"] else a["picked"].size() < b["picked"].size())
	if results.is_empty() or float(results[0]["score"]) <= 0.0:
		return
	var chosen: Array = results[0]["picked"].duplicate()
	chosen.sort_custom(func(a, b):
		var ra:= orderer._order_rank(battle.hand[a].data)
		var rb:= orderer._order_rank(battle.hand[b].data)
		return ra < rb if ra != rb else a < b)
	for index in chosen:
		plan.append(battle.hand[index])


# 狙う相手：倒せる相手を優先、次にいちばん多く通る相手（GhostDeck の狙いと同じ考え方）
static func _aim(battle: Node, card: CardData, user: Merc) -> Object:
	var pool: Array = battle._card_pool(card, user, battle._card_reach(card, user))
	pool = pool.filter(func(e): return not e.is_dead() and not battle.enemy_hidden(e, card, user))
	if pool.is_empty():
		return null
	var hit: int = _per_hit(battle, card, user) * maxi(card.hits, 1)
	var best: Object = null
	var best_score:= -INF
	for foe in pool:
		var through:= maxf(float(hit) - float(foe.block) - float(foe.armor), 0.0)
		var s:= through + (1000.0 if through >= float(foe.hp) else 0.0) - float(foe.hp) * 0.01
		if s > best_score:
			best_score = s
			best = foe
	return best


static func next_step(battle: Node, tried: Dictionary) -> Dictionary:
	if plan_turn != int(battle.turn_number):
		plan_turn = int(battle.turn_number)
		_make_plan(battle)
	while not plan.is_empty():
		var instance: CardInstance = plan[0]
		var index: int = battle.hand.find(instance)
		if index < 0 or int(tried.get(instance, 0)) >= 1:
			plan.pop_front()
			continue
		var card: CardData = instance.data
		var user: Merc = instance.owner
		if user == null or user.is_dead() or battle.card_cost(instance) > battle.energy or battle.card_block_reason(card, user) != "":
			plan.pop_front()
			continue
		plan.pop_front()
		if battle.has_method("trap_tile_card") and battle.trap_tile_card(card):
			var line: Array = battle._line_enemies()
			for i in mini(line.size(), battle.TRAP_TILE_MAX):
				if not line[i].is_dead():
					return { "index": index, "kind": "tile", "what": i }
			continue
		if card.needs_target():
			var foe:= _aim(battle, card, user)
			if foe == null:
				continue
			return { "index": index, "kind": "enemy", "what": battle._ref(foe) }
		if card.needs_ally_target():
			var allies: Array = battle._living_mercs()
			var pick: Merc = user
			if card.swap_ally or card.neighbor_only:
				var near: Array = battle._neighbors(user) if battle.has_method("_neighbors") else []
				if near.is_empty():
					continue
				pick = near[0]
			elif card.block > 0 or card.block_front > 0:
				var total:= _foe_threat_total(battle)
				var most:= -1.0
				for ally in allies:
					var need: float = _threat(battle, ally, total) - float(ally.block)
					if need > most:
						most = need
						pick = ally
			return { "index": index, "kind": "ally", "what": battle._ref(pick) }
		return { "index": index, "kind": "", "what": null }
	return {}
