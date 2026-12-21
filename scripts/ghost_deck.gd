class_name GhostDeck
extends RefCounted
# 相手の団（ゴースト）の山札・手札・エネルギー（賭け試合・友人戦）。指示文の段階1。
#   ① 自分の番の前に、相手は山札から手札（5枚）を引き、エネルギーを3にして、使う札と順番を決める
#      使う札のエネルギーは、決めた時点で使ったことにする
#   ② 自分の番：決めた札が予告として見える
#   ③ 相手の番：決めた札が順番どおりに働き、捨て札へ（【消える】札は廃棄へ）。使わなかった手札は ③ の終わりに捨て札へ
# 団の全員の札を1つの山札にして、戦闘の種付きの乱数（BattleSeed）で混ぜる。
# 引く・混ぜ直す・疲労・エネルギーの基本は、自分の団と同じ処理（battle.gd の ghost_draw → _draw_cards_inner）を使う。
#
# 札が働くときの中身は、今は札から作った行動（Mirror.action_from）。自分の団とまったく同じ計算で使う仕組み（3-1）は、まだ。

# 試す並びの数の上限（超えたら、点の高い途中経過だけ残して先を試す）
const SEARCH_LIMIT:= 2000
const BEAM:= 64

# 点数の重み（設定データ bet.ghost_ai で上書きできる）
# 攻撃を多めに（damage を上げ、block を下げる）。soft：柔らかい相手を狙う強さ
const WEIGHTS:= {
	"damage": 1.4, "kill": 16.0, "block": 0.9, "status": 2.0, "buff": 2.5,
	"draw": 3.0, "energy": 4.0, "self_hp_floor": 0.3, "soft": 1.0,
	# 同じ者が2枚目・3枚目の攻撃の札を使うときの減点（札の点数×spread×重なった枚数）。一人を倒されると攻撃がまとめて消えないよう、攻撃する者をばらけさせる
	"spread": 0.35,
}

var battle: Node
var piles:= CardPiles.new()
var owners: Array = []
# この番に使う札（予告の順）: [{ "card": CardInstance, "slot": 手札の何枚目 }]
var plan: Array = []
# AIが試した並びの上位3つ（管理者モード用）
var top: Array = []
var planned_energy:= 0
var next_bonus_energy:= 0
var next_extra_draw:= 0
var turns:= 0
# 毎ターン引いた枚数と、引くはずだった枚数（基本5枚＋前の番の「札を引く」札の分）。確かめ用
var drawn_log: Array = []
var wanted_log: Array = []
var weights:= WEIGHTS.duplicate()
# 敵 → その傭兵そのもの（札の数字を、自分の団と同じ計算で出すために使う。戦場には出ない）
var shadows:= {}
# 場に出ている続く効果の札
var lasting_pile: Array = []
# 次の番の手札に入る矢: [{ "owner": 敵, "statuses": {} }]
var next_arrows: Array = []
const ARROW_CARD:= "res://cards/rm_arrow.tres"
const MAX_HAND:= 9
# 装備の技（1戦闘に1回・エナジー無し）。使った技: 敵 → [装備の欄]
var skills_used:= {}
# この番に試す装備の技（手札の後ろに並べて、札と同じように選ぶ）
var skill_options: Array = []


# members: 鏡の団の並び（"deck" に札のパスの並び）。enemies: 戦場の敵（同じ順）
static func make(host: Node, members: Array, enemies: Array) -> GhostDeck:
	var deck:= GhostDeck.new()
	deck.battle = host
	var custom: Variant = BetData.cfg("ghost_ai", {})
	if custom is Dictionary:
		for key in custom:
			if deck.weights.has(key):
				deck.weights[key] = float(custom[key])
	for i in mini(members.size(), enemies.size()):
		deck.owners.append(enemies[i])
		var pack: Variant = members[i].get("pack", {})
		var shadow: Merc = SaveGame.unpack_merc(pack.duplicate(true)) if pack is Dictionary and not pack.is_empty() else null
		if shadow != null:
			deck.shadows[enemies[i]] = shadow
		# 仕込みは自分の団と同じく、同じ札の1枚目に付いている
		var fitted_once:= {}
		for card_path in members[i].get("deck", []):
			if ResourceLoader.exists(String(card_path)):
				var data:= load(String(card_path)) as CardData
				if shadow != null and not fitted_once.has(card_path):
					fitted_once[card_path] = true
					data = shadow.card_data(String(card_path))
				var instance:= CardInstance.new(data)
				instance.foe = enemies[i]
				deck.piles.draw_pile.append(instance)
	BattleSeed.shuffle(deck.piles.draw_pile)
	return deck


# 矢を作る（次の番の手札に入る）
func queue_arrows(owner: Object, count: int, statuses: Dictionary) -> void:
	for i in count:
		next_arrows.append({ "owner": owner, "statuses": statuses })


func _arrow_data(statuses: Dictionary) -> CardData:
	var base:= load(ARROW_CARD) as CardData
	if statuses.is_empty():
		return base
	var data:= base.duplicate() as CardData
	data.source_path = ARROW_CARD
	var more:= data.enemy_statuses.duplicate()
	for id in statuses:
		more[id] = int(more.get(id, 0)) + int(statuses[id])
	data.enemy_statuses = more
	return data


func owner_of(instance: CardInstance) -> Object:
	return instance.foe


func _alive(owner: Object) -> bool:
	return owner != null and not owner.is_dead()


# ① 手札を引いて、使う札と順番を決める。foes: 自分の団（狙われる側）の生きている傭兵
func begin_turn(foes: Array) -> void:
	turns += 1
	# 倒れた傭兵の札は、使う者がいないので山から抜く（疲労は残す）
	for list in [piles.draw_pile, piles.discard_pile, piles.hand]:
		for instance in list.duplicate():
			if instance.foe != null and not _alive(instance.foe):
				list.erase(instance)
	var before:= piles.hand.size()
	var wanted: int = battle.base_hand_size() + next_extra_draw + battle.foe_turn_draw()
	battle.ghost_draw(piles, wanted)
	drawn_log.append(piles.hand.size() - before)
	# 矢（前の番に作った矢・速射の続く効果）を手札に足す。手札が一杯なら捨て札へ（自分の団と同じ）
	for entry in battle.ghost_lasting_live():
		if entry["card"].lasting_turn_arrows > 0:
			queue_arrows(entry["owner"], entry["card"].lasting_turn_arrows, {})
	for entry in next_arrows:
		if entry["owner"] != null and not entry["owner"].is_dead():
			var arrow:= CardInstance.new(_arrow_data(entry["statuses"]))
			arrow.foe = entry["owner"]
			if piles.hand.size() >= MAX_HAND:
				piles.discard_pile.append(arrow)
			else:
				piles.hand.append(arrow)
	next_arrows = []
	wanted_log.append(wanted)
	piles.energy = battle.base_energy() + next_bonus_energy + battle.foe_turn_energy()
	next_extra_draw = 0
	next_bonus_energy = 0
	_choose(foes)
	# 使う札のエネルギーは、①で決めた時点で使ったことにする
	planned_energy = piles.energy
	var cut:= 0
	var cut_owner: Object = null
	for play in plan:
		var cost:= _cost(play["card"].data, piles.energy)
		if cut > 0 and owner_of(play["card"]) != cut_owner and cost > 0 and not play["card"].data.cost_x:
			cost -= mini(cut, cost)
			cut = 0
		piles.energy -= cost
		if play["card"].data.next_other_cost_cut > 0:
			cut = play["card"].data.next_other_cost_cut
			cut_owner = owner_of(play["card"])
	piles.energy = maxi(piles.energy, 0)


func _usable(instance: CardInstance) -> bool:
	var owner:= owner_of(instance)
	if instance.data == null or instance.data.unplayable or not _alive(owner):
		return false
	if owner.flinched or ("hostage" in owner and owner.hostage) or ("asleep" in owner and owner.asleep):
		return false
	return true


# X の札は、残りのエネルギーを全部使う（自分の団と同じ）
func _cost(card: CardData, left: int) -> int:
	return left if card.cost < 0 or card.cost_x else card.cost


# 手札から、エネルギーの範囲で使える札の組を全部試し、点の一番高い組を選ぶ
func _choose(foes: Array) -> void:
	plan = []
	top = []
	skill_options = _skill_options()
	var hand: Array = piles.hand.duplicate()
	hand.append_array(skill_options)
	var usable: Array = []
	for i in hand.size():
		if _usable(hand[i]):
			usable.append(i)
	var values:= {}
	for i in usable:
		values[i] = _value(hand[i], foes)
	var results: Array = []
	# X の札は1組に1枚まで。並びの最後に使い、残ったエネルギーが X になる（点数は組が決まってから数える）
	# 「次にほかの者が使う札が安くなる」札（号令一下）は、組の中のほかの者の札を1枚安くする（並びの先頭に使う）
	var frontier: Array = [{ "picked": [], "left": piles.energy, "score": 0.0, "next": 0, "x": -1, "cut": 0, "cut_owner": null, "cut_done": false }]
	var tried:= 0
	while not frontier.is_empty():
		var grown: Array = []
		for state in frontier:
			results.append(state)
			for k in range(int(state["next"]), usable.size()):
				var index: int = usable[k]
				var card: CardData = hand[index].data
				if card.cost_x:
					if int(state["x"]) >= 0:
						continue
					var with_x: Array = state["picked"].duplicate()
					with_x.append(index)
					grown.append({ "picked": with_x, "left": int(state["left"]), "score": float(state["score"]), "next": k + 1, "x": index,
						"cut": state["cut"], "cut_owner": state["cut_owner"], "cut_done": state["cut_done"] })
					tried += 1
					continue
				var cost:= _cost(card, int(state["left"]))
				var owner:= owner_of(hand[index])
				var cut: int = int(state["cut"])
				var cut_owner: Object = state["cut_owner"]
				var cut_done: bool = state["cut_done"]
				# 先に選んだ号令一下で、この札が安くなる
				if cut > 0 and not cut_done and cut_owner != owner and cost > 0:
					cost -= mini(cut, cost)
					cut_done = true
				if cost > int(state["left"]) or (card.cost < 0 and int(state["left"]) <= 0):
					continue
				var refund:= 0
				if card.next_other_cost_cut > 0 and cut == 0:
					cut = card.next_other_cost_cut
					cut_owner = owner
					# 先に選んだ札（ほかの者の、一番高い札）が安くなる
					var dearest:= 0
					for i in state["picked"]:
						if owner_of(hand[i]) != owner and not hand[i].data.cost_x:
							dearest = maxi(dearest, hand[i].data.cost)
					if dearest > 0:
						refund = mini(cut, dearest)
						cut_done = true
				var gain: float = float(values[index])
				if card.damage > 0 and gain > 0.0:
					var same:= 0
					for i in state["picked"]:
						if owner_of(hand[i]) == owner and hand[i].data.damage > 0:
							same += 1
					gain -= minf(gain * float(weights.get("spread", 0.35)) * same, gain * 0.9)
				var picked: Array = state["picked"].duplicate()
				picked.append(index)
				grown.append({ "picked": picked, "left": int(state["left"]) - cost + refund, "score": float(state["score"]) + gain, "next": k + 1, "x": state["x"],
					"cut": cut, "cut_owner": cut_owner, "cut_done": cut_done })
				tried += 1
		if tried > SEARCH_LIMIT and grown.size() > BEAM:
			grown.sort_custom(func(a, b): return a["score"] > b["score"])
			grown = grown.slice(0, BEAM)
		frontier = grown
	for state in results:
		if int(state["x"]) >= 0:
			var left:= int(state["left"])
			state["score"] = float(state["score"]) + (_value(hand[int(state["x"])], foes, left) if left > 0 else -1000.0)
	results.sort_custom(func(a, b): return a["score"] > b["score"] if a["score"] != b["score"] else a["picked"].size() < b["picked"].size())
	for state in results.slice(0, 3):
		top.append({ "names": state["picked"].map(func(i): return hand[i].data.shown_name()), "score": snappedf(float(state["score"]), 0.1) })
	if results.is_empty() or float(results[0]["score"]) <= 0.0:
		return
	var chosen: Array = results[0]["picked"].duplicate()
	var lead_bonus: bool = battle != null and battle.has_method("_foe_stat") and (battle._foe_stat("first_attack_card_percent") > 0 or battle._foe_stat("first_single_percent") > 0 or battle._foe_stat("five_first_attack_damage") > 0)
	chosen.sort_custom(func(a, b):
		var ra:= _order_rank(hand[a].data)
		var rb:= _order_rank(hand[b].data)
		if ra != rb:
			return ra < rb
		# 最初の攻撃が強くなる後備品があるときは、いちばん大きい攻撃を最初に使う
		if ra == 2 and lead_bonus:
			var da:= _attack_size(hand[a])
			var db:= _attack_size(hand[b])
			if da != db:
				return da > db
		return a < b)
	var x_left:= int(results[0]["left"])
	for index in chosen:
		var entry:= { "slot": index, "card": hand[index] }
		if hand[index].data.cost_x:
			entry["x"] = x_left
		plan.append(entry)


# 攻撃の札の大きさ（1回の数値×回数、全体攻撃も含む）
func _attack_size(instance: CardInstance) -> int:
	var card:= instance.data
	return card.damage * maxi(card.hits, 1) * (2 if card.target_all else 1)


# 働く順番：強化 → 弱らせる → 攻撃 → 守り（強化の後の攻撃は、強化が入った数字になる）
func _order_rank(card: CardData) -> int:
	if card.cost_x:
		return 9
	# コスト0の持続の札（陣太鼓など）は、いちばん先に場に出す（あとの札がその効果を受けられる）
	if card.lasting and card.cost == 0:
		return -3
	if card.next_other_cost_cut > 0:
		return -1
	# 持続の札（攻撃を強くする・受けるダメージを減らすなど）と、この番の攻撃を強くする札は、攻撃より先に
	if card.lasting and card.damage <= 0:
		return -2
	var buffs_attack: bool = card.turn_buff_damage > 0 or ("next_attack_all" in card and card.next_attack_all > 0)
	if card.damage <= 0 and buffs_attack:
		return 0
	if card.damage <= 0 and (not card.allies_statuses.is_empty() or not card.self_statuses.is_empty()) and card.block + card.block_self + card.block_all + card.block_front == 0:
		return 0
	if card.damage <= 0 and (not card.enemy_statuses.is_empty() or not card.all_enemy_statuses.is_empty()):
		return 1
	if card.damage > 0:
		return 2
	return 3


# 札1枚の点数（今の盤面で、だいたいどれだけ得か）
func _value(instance: CardInstance, foes: Array, x:= -1) -> float:
	var card:= instance.data
	var owner:= owner_of(instance)
	if card.hp_cost > 0 and owner.hp - card.hp_cost < owner.max_hp * float(weights["self_hp_floor"]):
		return -1000.0
	var action:= card_action(owner, card, x)
	# 条件つきの札は、条件が満たせる相手がいれば、その分も数える（一番よくなる相手で見る）
	if card.cond != "" and action.has("damage") and battle.has_method("_ghost_card_aim"):
		var best:= action
		var best_hit:= float(int(action["damage"]) * int(action.get("hits", 1)))
		for foe in battle.ghost_pool(owner, card):
			var aimed: Dictionary = battle._ghost_card_aim(owner, action, foe)
			var hit: float = int(aimed["damage"]) * int(aimed.get("hits", 1)) * float(battle.ghost_factor)
			if hit > best_hit:
				best_hit = hit
				best = aimed
				best["damage"] = int(round(hit / maxi(int(aimed.get("hits", 1)), 1)))
		battle.ghost_factor = 1.0
		action = best
	var score:= 0.0
	var targets:= maxi(foes.size(), 1)
	# 続く効果の札：場に残る間ずっと効くので、先の番の分も見込む（同じ札がもう場にあれば低く）
	if card.lasting:
		var already:= lasting_pile.any(func(one): return one.data.card_name == card.card_name)
		var lasting_score:= 4.0 * float(weights["buff"])
		lasting_score += (card.lasting_turn_block_self + card.lasting_turn_block_all * _living_owners()) * float(weights["block"]) * 2.0
		lasting_score += (card.lasting_team_attack + card.lasting_drum) * 3.0 * float(weights["damage"])
		score += lasting_score * (0.2 if already else 1.0)
	# 樽・罠・柵・矢（置く物）：だいたいの見込み
	var shadow: Merc = shadows.get(owner)
	if shadow != null:
		var kegs:= maxi(card.barrel_count, 1) if card.barrel_damage > 0 else card.barrel_random
		score += (shadow.card_value(card, card.barrel_damage) + shadow.card_value(card, card.barrel_random_damage)) * kegs * 0.8 * float(weights["damage"])
		if card.places_trap():
			score += (shadow.card_value(card, card.trap_damage) * 0.6 + card.trap_statuses.size() * 2.0) * maxi(card.trap_count, 1) * float(weights["damage"])
		score += mini(shadow.card_value(card, card.fence_hp), 6 * targets) * float(weights["block"])
		score += shadow.card_value(card, card.fence_heal) * 0.5 * float(weights["block"])
		score += card.make_arrows * 2.0 * float(weights["damage"])
		if card.detonate > 0:
			var lit:= 0
			for foe in foes:
				if not foe.barrel.is_empty():
					lit += int(foe.barrel["damage"])
			score += lit * float(weights["damage"]) - (4.0 if lit == 0 else 0.0)
		score += (card.turn_buff_damage * 2.0) * float(weights["damage"])
	var weakest:= 99999
	for foe in foes:
		weakest = mini(weakest, int(foe.hp) + int(foe.block))
	# 札の本当の数字（筋力・職・装備・仕込み・備品を入れたもの）。予告と同じ計算
	var real_number:= -1
	if card.damage > 0 and battle != null and battle.has_method("ghost_card_number"):
		real_number = battle.ghost_card_number({ "enemy": owner, "data": card })
	if action.has("damage"):
		var per_hit: int = maxi(int(action["damage"]), real_number)
		var hit: int = per_hit * int(action.get("hits", 1))
		score += hit * float(weights["damage"])
		if hit >= weakest:
			score += float(weights["kill"])
		# 届く相手に柔らかい相手（ブロック・装甲で止まらず、HP を大きく削れる相手）がいれば上乗せ
		var soft_bonus:= 0.0
		for foe in (battle.ghost_pool(owner, card) if battle != null and battle.has_method("ghost_pool") else foes):
			var through:= maxf(float(hit) - float(foe.block) - float(foe.armor), 0.0)
			soft_bonus = maxf(soft_bonus, through * 0.5 + minf(through / maxf(float(foe.hp), 1.0), 1.0) * 8.0)
		score += soft_bonus * float(weights["soft"])
	if action.has("damage_all"):
		var each_all: int = maxi(real_number * maxi(card.hits, 1), int(action["damage_all"])) if real_number > 0 else int(action["damage_all"])
		score += each_all * targets * float(weights["damage"])
	# 守りは、次の番に受けそうなダメージ（自分の団の山札の平均から見積もる）までを数える。HP が減っているほど守りを重く
	var threat_me: float = battle.ghost_threat(owner) if battle != null and battle.has_method("ghost_threat") else 6.0 * targets
	var need: float = maxf(threat_me - float(owner.block), 0.0)
	var danger: float = 1.0 + (1.0 - clampf(float(owner.hp) / maxf(float(owner.max_hp), 1.0), 0.0, 1.0))
	if action.has("block"):
		score += minf(float(action["block"]), need) * float(weights["block"]) * danger
	if action.has("allies_block"):
		var shared:= 0.0
		for ally in owners:
			if _alive(ally):
				var ally_need: float = maxf((battle.ghost_threat(ally) if battle != null and battle.has_method("ghost_threat") else 6.0) - float(ally.block), 0.0)
				var ally_danger: float = 1.0 + (1.0 - clampf(float(ally.hp) / maxf(float(ally.max_hp), 1.0), 0.0, 1.0))
				shared += minf(float(action["allies_block"]), ally_need) * ally_danger
		score += shared * float(weights["block"])
	# 装備の技（1戦闘に1回）：守りの技は、危ないときまで取っておく。そのほかの効果も、中身で点を付ける
	if instance.has_meta("gear_slot") and card.has_meta("gear_skill"):
		score += _skill_extra_value(card.get_meta("gear_skill"), owner, foes, need, danger)
		if card.damage <= 0:
			score *= 1.0 if need >= 10.0 or danger >= 1.5 else 0.25
			score -= 2.0
	for id in action.get("player_statuses", {}):
		score += int(action["player_statuses"][id]) * float(weights["status"])
	for id in action.get("all_statuses", {}):
		score += int(action["all_statuses"][id]) * targets * float(weights["status"])
	for key in ["self_statuses", "allies_statuses"]:
		for id in action.get(key, {}):
			score += int(action[key][id]) * float(weights["buff"]) * (_living_owners() if key == "allies_statuses" else 1)
	# 札を引く・エネルギーを増やす札は、次の番に増える分を前払いで見込む
	score += (card.draw + card.once_draw) * float(weights["draw"])
	score += (card.energy_gain + card.next_energy) * float(weights["energy"])
	return score


# 装備の技の特別な効果の点数（自分の団の技と同じ中身を、今の盤面で）
func _skill_extra_value(skill: Dictionary, owner: Object, foes: Array, need: float, danger: float) -> float:
	var v:= 0.0
	if skill.get("armor_lock_turn", false):
		v += minf(need, float(owner.armor)) * 0.8 * danger
	if skill.get("reflect", false):
		v += need * 0.6
	if skill.get("decoy", false):
		# 硬い者が身代わりになるほど得（柔らかい味方の分を受ける）
		var tough: float = float(owner.hp + owner.block + owner.armor)
		v += minf(need + 6.0, tough * 0.2) * float(weights["block"])
	if skill.get("cleanse_all", false) or skill.has("cleanse"):
		var bad:= 0
		for ally in owners:
			if _alive(ally):
				for id in ["vulnerable", "weak", "frail", "poison", "bleed", "bind", "dull", "daze"]:
					bad += int(ally.get_status(id))
		v += bad * 1.5
	if int(skill.get("fence", 0)) > 0 or int(skill.get("rebuild_fence", 0)) > 0:
		v += minf(float(skill.get("fence", skill.get("rebuild_fence", 15))) * float(skill.get("fence_count", 1)), need + 6.0) * float(weights["block"])
	if skill.get("pull", false):
		v += 3.0
	if skill.get("halve_guard", false):
		var best:= 0
		for foe in foes:
			best = maxi(best, (int(foe.armor) + int(foe.block)) / 2)
		v += best * 0.5
	if skill.get("poison_double", false):
		for foe in foes:
			v += float(foe.get_status("poison")) * 1.2
	if int(skill.get("draw", 0)) > 0:
		v += int(skill["draw"]) * float(weights["draw"])
	# 掴み取る：いちばん怖い傭兵を次のターン気絶させる（気絶できる相手がいれば）
	if skill.get("flinch", false):
		var best_threat:= 0.0
		for foe in foes:
			if battle != null and battle.has_method("_can_daze") and foe is Merc and battle._can_daze(foe):
				best_threat = maxf(best_threat, float(foe.tier) * 1.5)
		v += 2.0 + best_threat * 0.4
	if skill.has("desperate"):
		v += float(int(skill["desperate"][0]) if owner.hp * 2 <= owner.max_hp else int(skill["desperate"][1])) * float(weights["buff"]) * 2.0
	if skill.has("low_hp_statuses") and owner.hp * 2 <= owner.max_hp:
		v += 8.0
	return v


func _living_owners() -> int:
	return owners.filter(func(owner): return _alive(owner)).size()


# その敵がこの番に使う行動の並び（予告の順）
# この者の最初の札が、コスト0の持続の札か（そういう者は敵の番でいちばん先に動く）
func leads(enemy: Object) -> bool:
	for play in plan:
		var instance: CardInstance = play["card"]
		if owner_of(instance) == enemy:
			return instance.data.lasting and instance.data.cost == 0 and not instance.data.cost_x
	return false


func actions_for(enemy: Object) -> Array:
	var list: Array = []
	for play in plan:
		var instance: CardInstance = play["card"]
		if owner_of(instance) != enemy:
			continue
		var card:= instance.data
		var action:= card_action(enemy, card, int(play.get("x", -1)))
		# 札を引く・エネルギーを増やすだけの札は、守りに置き換えず「次の番の支度」として働く
		if card.damage <= 0 and card.block + card.block_self + card.block_all + card.block_front == 0 and (card.draw + card.once_draw + card.energy_gain + card.next_energy) > 0 \
				and not action.has("player_statuses") and not action.has("self_statuses") and not action.has("allies_statuses") and not action.has("all_statuses"):
			action = { "label": card.shown_name(), "card": card.resource_path if card.resource_path != "" else card.source_path, "ghost_prep": true }
		action["ghost_slot"] = int(play["slot"])
		list.append(action)
	return list


# 札1枚が働くときの中身。狙い・状態異常の形は札から作り、ダメージとブロックの数字は、
# 自分の団が使うときと同じ計算（battle.gd の ghost_damage・ghost_block）で出す
func card_action(enemy: Object, card: CardData, x:= -1) -> Dictionary:
	var shadow: Merc = shadows.get(enemy)
	var path:= card.resource_path if card.resource_path != "" else card.source_path
	# X の札は、X を決めた札の写しにしてから数字を出す（自分の団と同じ _x_card）
	if card.cost_x and x >= 0 and shadow != null and battle != null:
		card = battle._x_card(card, shadow, x)
	var action:= Mirror.action_from(card, int(enemy.tier))
	action["card"] = path
	# 仕込みの付いた札そのもの（当たるとき・働くときは、これを使う）
	action["card_data"] = card
	# 数字のない札（続く効果・樽・罠・柵・矢など）は、その効果だけ働く（鏡の団の「数字のない札は守り」に置き換えない）
	if card.damage <= 0 and card.block + card.block_self + card.block_all + card.block_front == 0 \
			and not action.has("player_statuses") and not action.has("self_statuses") and not action.has("allies_statuses") and not action.has("all_statuses"):
		return { "label": card.shown_name(), "card": path, "ghost_prep": true, "card_data": card }
	if card.cost_x == false and x >= 0:
		action["ghost_x"] = x
	if shadow == null or battle == null:
		return action
	var amount: int = battle.ghost_damage(enemy, shadow, card)
	# 貫く札はブロックも装甲も無視（自分の団と同じ）、ブロック無視の札はブロックだけ無視
	if action.has("shield_break") and (card.piercing or card.ignore_block) and not card.shield_break:
		action.erase("shield_break")
	if card.ignore_block and not card.piercing:
		action["phase"] = true
	if card.piercing:
		action["ghost_pierce"] = true
	if action.has("damage"):
		action["damage"] = amount
	elif action.has("damage_all"):
		action["damage_all"] = amount * maxi(card.hits, 1)
	for key in ["block", "allies_block"]:
		if action.has(key):
			action[key] = battle.ghost_block(enemy, shadow, card, key == "allies_block")
	return action


# この番に使う札が、すべて手札の中にあるか（確かめ用）
func plan_in_hand() -> bool:
	return plan.all(func(play): return play["card"].has_meta("gear_slot") or piles.hand.has(play["card"]))


# ③ 札が働いたとき：使った札は捨て札へ（【消える】札は廃棄へ）。引く札・エネルギーの札は、次の番に効く
func played(action: Dictionary) -> void:
	var slot:= int(action.get("ghost_slot", -1))
	var instance: CardInstance = null
	for play in plan:
		if int(play["slot"]) == slot:
			instance = play["card"]
	if instance != null and instance.has_meta("gear_slot"):
		var used: Array = skills_used.get(instance.foe, [])
		used.append(String(instance.get_meta("gear_slot")))
		skills_used[instance.foe] = used
		return
	if instance == null or not piles.hand.has(instance):
		return
	var card:= instance.data
	next_extra_draw += card.draw + card.once_draw
	next_bonus_energy += card.energy_gain + card.next_energy
	piles.hand.erase(instance)
	# 続く効果の札は、場に残って働き続ける（自分の団と同じ。捨て札には行かない）
	if card.lasting and battle != null and instance.foe != null and not instance.foe.is_dead():
		lasting_pile.append(instance)
		battle.ghost_lasting_add(instance.foe, card)
		return
	if card.exhaust:
		piles.exhaust_pile.append(instance)
	else:
		piles.discard_pile.append(instance)


# ③ の終わり：使わなかった手札（予告が消えた札も）を捨て札へ
func end_turn() -> void:
	if battle != null and battle.has_method("foe_end_turn"):
		battle.foe_end_turn(piles.energy)
	# 相手の備品「物見の塔」など（手札を1枚保留）：使わなかった札のうち、いちばん重い札を手札に残す
	var keep_n: int = int(battle.call("_foe_stat", "keep_card")) if battle != null and battle.has_method("_foe_stat") else 0
	var kept: Array = []
	if keep_n > 0:
		var left: Array = piles.hand.filter(func(one): return not one.data.unplayable)
		left.sort_custom(func(a, b): return a.data.cost > b.data.cost)
		kept = left.slice(0, keep_n)
	for instance in piles.hand:
		if instance in kept:
			continue
		piles.discard_pile.append(instance)
	piles.hand.clear()
	piles.hand.append_array(kept)
	plan = []


func hand_lines() -> Array:
	var lines: Array = []
	for instance in piles.hand:
		var used:= plan.any(func(play): return play["card"] == instance)
		var owner:= owner_of(instance)
		lines.append({ "name": instance.data.shown_name(), "owner": String(owner.display_name) if owner != null else "", "used": used })
	return lines


func pile_names(list: Array) -> Array:
	return list.map(func(instance): return instance.data.shown_name())


func fatigue_count() -> int:
	return battle.fatigue_share(null, piles).x



# ── 装備の技 ─────────────────────────────────────────────
# 相手の傭兵が持つ装備の技を、コスト0の札にして選べるようにする（自分の団と同じく、1戦闘に1回ずつ）。
# 働くのは、ダメージ・回数・狙い（先頭／誰でも／全員）・貫通・ブロック（自分／全員）・状態異常（相手／自分／味方）。
# それ以外の特別な働き（怯ませる・守り半減・柵・引き寄せなど）は、まだ働かない。
func _skill_options() -> Array:
	var list: Array = []
	for owner in owners:
		if not _alive(owner) or not shadows.has(owner):
			continue
		var shadow: Merc = shadows[owner]
		for slot in Equipment.SLOTS:
			if String(slot) in skills_used.get(owner, []):
				continue
			var skill:= Equipment.skill(shadow.slot_item(slot))
			if skill.is_empty() or skill.get("auto", false):
				continue
			if owner.get_status("daze") > 0:
				continue
			var data:= skill_card(shadow, skill)
			if data == null:
				continue
			var instance:= CardInstance.new(data)
			instance.foe = owner
			instance.set_meta("gear_slot", String(slot))
			if _usable(instance):
				list.append(instance)
	return list


# 装備の技を札の形にする。働かせられる中身が無ければ null
func skill_card(shadow: Merc, skill: Dictionary) -> CardData:
	var data:= CardData.new()
	data.card_name = L.t(String(skill.get("name", "")))
	data.cost = 0
	data.fixed_numbers = true
	var base:= func(key: String) -> int: return battle._skill_base(shadow, skill, key) if battle != null else int(skill.get(key, 0))
	var useful:= false
	if int(skill.get("damage", 0)) > 0:
		data.damage = base.call("damage")
		data.hits = maxi(int(skill.get("hits", 1)), 1)
		data.piercing = skill.get("pierce", false)
		match String(skill.get("target", "")):
			"all":
				data.target_all = true
			"any":
				data.reach = Reach.RANGED
		useful = true
	if int(skill.get("block_self", 0)) > 0:
		data.block_self = base.call("block_self")
		useful = true
	if int(skill.get("block_all", 0)) > 0:
		data.block_all = base.call("block_all")
		useful = true
	for pair in [["enemy_statuses", "enemy_statuses"], ["self_statuses", "self_statuses"], ["allies_statuses", "allies_statuses"]]:
		var given: Dictionary = skill.get(pair[0], {})
		if not given.is_empty():
			data.set(pair[1], given.duplicate())
			useful = true
	# ダメージ・ブロック・状態のほかの効果（不壊・身代わり・棘の返し・柵・引き倒し・状態を消すなど）も働く
	for key in ["armor_lock_turn", "reflect", "decoy", "cleanse_all", "cleanse", "fence", "rebuild_fence", "pull", "halve_guard", "poison_double",
			"draw", "flinch", "desperate", "low_hp_statuses", "neighbor_statuses", "fallen_block_all"]:
		if skill.has(key) and skill[key]:
			useful = true
	data.set_meta("gear_skill", skill)
	return data if useful else null
