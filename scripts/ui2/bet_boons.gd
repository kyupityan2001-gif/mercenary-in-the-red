class_name BetBoons
extends RefCounted
# 賭け試合のごほうび（勝つたびに3つから1つ）。小強化は 1・2・4・5・7・8・10・11勝目、中強化は 3・6・9勝目、変化はどの勝ち数でも出る。
# 効くのはその賭け試合のあいだだけ。傭兵は毎試合「団の写し」から作り直すので、取ったごほうびは作り直すたびに順に当て直す。
# - ops（作り直す前の傭兵にする変更）：★上げ・技・札の出し入れ・道の鞍替え・鍛錬・悪い札を抜く
# - stats（試合の強さ）：HP・装甲・ダメージ・ブロック・毒・試合の始めの状態・引く枚数・コスト
# - 取ったときに一度だけ効くもの（回復・HPを半分）と、挑戦全体に効くもの（回復の上乗せ・配当・相手・備品・休み）
#
# target: one（1人）／one_path（道を持つ1人）／one_rb（ならず者か弓の1人）／all（全員）／two（2人）／one_rest（1人と残り全員）／team（団）

const BOONS:= {
	# ---------------- 小強化
	"s_patch": { "kind": "small", "title": "装甲の継ぎ当て", "target": "one", "text": "装甲 ＋8", "stats": { "armor": 8 } },
	"s_padded": { "kind": "small", "title": "厚手の胴着", "target": "one", "text": "最大HP ＋6（今のHPも増える）", "stats": { "max_hp": 6 }, "now_hp": 6 },
	"s_hone": { "kind": "small", "title": "研ぎ直し", "target": "one", "text": "攻撃カードのダメージ ＋2", "stats": { "boon_dmg": 2 } },
	"s_leather": { "kind": "small", "title": "盾の革張り", "target": "one", "text": "守りのカードのブロック ＋2", "stats": { "boon_block": 2 } },
	"s_poison": { "kind": "small", "title": "毒の継ぎ足し", "target": "one_rb", "text": "毒を付けるカードの毒 ＋1", "stats": { "poison_bonus": 1 } },
	"s_cheer": { "kind": "small", "title": "景気づけ", "target": "one", "text": "毎試合の始めに 筋力1", "start": { "strength": 1 } },
	"s_shoes": { "kind": "small", "title": "革底の靴", "target": "one", "text": "毎試合の始めに 回避1", "start": { "dodge": 1 } },
	"s_studs": { "kind": "small", "title": "鉄鋲の籠手", "target": "one", "text": "毎試合の始めに トゲ3", "start": { "thorns": 3 } },
	"s_stance": { "kind": "small", "title": "最初の構え", "target": "one", "text": "毎試合の最初の手番に ブロック ＋5", "stats": { "first_block": 5 } },
	"s_drill": { "kind": "small", "title": "居残り稽古", "target": "one", "text": "鍛錬1回ぶん（{drill}）", "op": "drill" },
	"s_lighten": { "kind": "small", "title": "荷を軽く", "target": "one", "text": "札を1枚抜く（{cards}）", "op": "prune", "n": 1 },
	"s_drink": { "kind": "small", "title": "気付けの一杯", "target": "all", "text": "すぐに最大HPと装甲の10% 回復", "heal": 10 },
	"s_rest": { "kind": "small", "title": "長めの休み", "target": "team", "text": "試合のあいだの回復 ＋5%", "recover": 5 },
	"s_wink": { "kind": "small", "title": "胴元の目こぼし", "target": "team", "text": "次の1勝の配当 ＋20%", "next_pay": 20 },
	# ---------------- 中強化
	"m_promote": { "kind": "medium", "title": "臨時の昇進", "target": "one", "text": "★が1つ上がる（{job}）", "op": "promote" },
	"m_tech": { "kind": "medium", "title": "技の手ほどき", "target": "one", "text": "必殺技「{tech}」を覚える", "op": "tech" },
	"m_secret": { "kind": "medium", "title": "道の奥義", "target": "one_path", "text": "その道のレアの札「{cards}」をデッキに入れる", "op": "rare" },
	"m_weapon": { "kind": "medium", "title": "得物の新調", "target": "one", "text": "攻撃カードのダメージ ＋4", "stats": { "boon_dmg": 4 } },
	"m_hone_all": { "kind": "medium", "title": "全員の研ぎ直し", "target": "all", "text": "攻撃カードのダメージ ＋2", "stats": { "boon_dmg": 2 } },
	"m_feast": { "kind": "medium", "title": "腹いっぱいの晩飯", "target": "all", "text": "最大HP ＋6", "stats": { "max_hp": 6 }, "now_hp": 6 },
	"m_armor2": { "kind": "medium", "title": "二人の鎧直し", "target": "two", "text": "装甲 ＋5 ずつ", "stats": { "armor": 5 } },
	"m_habit": { "kind": "medium", "title": "勝ち癖", "target": "all", "text": "毎試合の始めに 筋力2", "start": { "strength": 2 } },
	"m_eye": { "kind": "medium", "title": "早い目", "target": "one", "text": "毎試合の最初の手番に 1枚多く引く", "stats": { "first_draw": 1 } },
	"m_light": { "kind": "medium", "title": "軽い足取り", "target": "one", "text": "「{cards}」のコスト −1", "op": "cost_cut" },
	"m_trim": { "kind": "medium", "title": "札の削り込み", "target": "one", "text": "札を2枚抜く（{cards}）", "op": "prune", "n": 2 },
	"m_inn": { "kind": "medium", "title": "宿の一夜", "target": "all", "text": "HP・装甲をすぐ全部戻す", "heal": 100 },
	"m_advice": { "kind": "medium", "title": "古株の助言", "target": "team", "text": "試合のあいだの回復 ＋15%", "recover": 15 },
	"m_cleanse": { "kind": "medium", "title": "厄落とし", "target": "one", "text": "古傷・悪夢・怯えなど、悪い札を全部抜く", "op": "cleanse" },
	# ---------------- 変化
	"c_path": { "kind": "change", "title": "道の鞍替え", "target": "one_path", "text": "道が「{path}」に変わる（札も入れ替わる）", "op": "path" },
	"c_shuffle": { "kind": "change", "title": "札の総入れ替え", "target": "one_path", "text": "抜く：{cards}\n入れる：{adds}", "op": "shuffle" },
	"c_shieldless": { "kind": "change", "title": "盾を捨てる", "target": "one", "text": "装甲が0になる。攻撃カードのダメージ ＋30%", "stats": { "boon_dmg_percent": 30 }, "armor_zero": true },
	"c_bare": { "kind": "change", "title": "身ひとつ", "target": "one", "text": "装甲が0になる。毎試合の始めに 回避2", "start": { "dodge": 2 }, "armor_zero": true },
	"c_layer": { "kind": "change", "title": "鎧の重ね着", "target": "one", "text": "装甲 ＋20。毎手番 引く枚数 −1", "stats": { "armor": 20, "turn_draw": -1 } },
	"c_guard": { "kind": "change", "title": "守りに専念", "target": "one", "text": "攻撃の札が全部「盾受け」になる。毎試合の始めに 引き受け", "op": "guard", "start": { "taunt": 1 } },
	"c_poison": { "kind": "change", "title": "毒に鞍替え", "target": "one", "text": "攻撃カードに 毒2 が付く。ダメージ −2", "stats": { "attack_poison": 2, "boon_dmg": -2 } },
	"c_desperate": { "kind": "change", "title": "背水", "target": "one", "text": "最大HP −30%。毎試合の始めに 筋力2", "stats": { "max_hp_percent": -30 }, "start": { "strength": 2 } },
	"c_blood": { "kind": "change", "title": "血で払う", "target": "one_rest", "text": "{name}のHPが半分になる。残り全員 毎試合の始めに 筋力3", "half_hp": true, "rest_start": { "strength": 3 } },
	"c_bench": { "kind": "change", "title": "控えに回す", "target": "one_rest", "text": "{name}が次の1試合に出ない。残り全員の最大HP ＋15%", "bench": true, "rest_stats": { "max_hp_percent": 15 } },
	"c_relic": { "kind": "change", "title": "備品の取り替え", "target": "team", "text": "持っていく備品「{from}」を「{to}」に替える", "relic_swap": true },
	"c_double": { "kind": "change", "title": "積み増し", "target": "team", "text": "次の1勝の配当が2倍。次の相手は「格上」に限る", "next_pay": 100, "strong_only": true },
}

const BAD_CARDS:= ["wounds", "nightmares", "burdens", "dreads"]
const SHIELD_BLOCK:= "shield_block"
const RB_LINES:= ["ならず者", "弓"]


# ================================================================ 傭兵を作る（試合ごと）

# 賭け試合の i 番目の傭兵：団の写しから作り、ごほうびの変更 → 試合の強さ（HP・装甲の倍率と難しさ）→ ごほうびの強さ、の順に当てる
static func run_merc(i: int, member: Dictionary, difficulty: int, boons: Array = BetData.run().get("boons", [])) -> Merc:
	var merc:= BetData.merc_of(member)
	for boon in boons:
		if _hits(boon, i):
			_apply_op(merc, boon)
	BetFight.boost(merc, difficulty)
	merc.boon = {}
	for boon in boons:
		var info: Dictionary = BOONS.get(String(boon.get("id", "")), {})
		if _hits(boon, i):
			_add_stats(merc, info.get("stats", {}), info.get("start", {}))
			if info.get("op", "") == "cost_cut":
				var cuts: Array = merc.boon.get("cost_cut", [])
				cuts.append_array(boon.get("cards", []))
				merc.boon["cost_cut"] = cuts
		elif _rest_hit(boon, i):
			_add_stats(merc, info.get("rest_stats", {}), info.get("rest_start", {}))
	# 装甲が0になるもの（ほかの装甲の上乗せのあとで）
	for boon in boons:
		if _hits(boon, i) and BOONS.get(String(boon.get("id", "")), {}).get("armor_zero", false):
			merc.bonus_armor -= merc.max_armor()
	return merc


static func _hits(boon: Dictionary, i: int) -> bool:
	return i in Array(boon.get("targets", []))


static func _rest_hit(boon: Dictionary, i: int) -> bool:
	return String(BOONS.get(String(boon.get("id", "")), {}).get("target", "")) == "one_rest" and not _hits(boon, i)


static func _add_stats(merc: Merc, stats: Dictionary, start: Dictionary) -> void:
	for key in stats:
		var n:= int(stats[key])
		match key:
			"max_hp":
				merc.bonus_max_hp += n
				merc.max_hp = merc.type_max_hp() + merc.bonus_max_hp
			"max_hp_percent":
				merc.bonus_max_hp += int(round(merc.max_hp * n / 100.0))
				merc.max_hp = maxi(merc.type_max_hp() + merc.bonus_max_hp, 1)
			"armor":
				merc.bonus_armor += n
			_:
				merc.boon[key] = int(merc.boon.get(key, 0)) + n
	var statuses: Dictionary = merc.boon.get("start", {})
	for id in start:
		statuses[id] = int(statuses.get(id, 0)) + int(start[id])
	if not statuses.is_empty():
		merc.boon["start"] = statuses


static func _apply_op(merc: Merc, boon: Dictionary) -> void:
	var info: Dictionary = BOONS.get(String(boon.get("id", "")), {})
	match String(info.get("op", "")):
		"promote":
			var next:= merc.next_type()
			if next != "" and MercTypes.TYPES.has(next):
				merc._apply_type(next)
		"tech", "rare":
			for id in boon.get("adds", []):
				merc.learned.append(String(id))
			merc.refresh_cards()
		"prune":
			for card_path in boon.get("cards", []):
				merc.pruned.append(String(card_path))
			merc.refresh_cards()
		"shuffle":
			for card_path in boon.get("cards", []):
				merc.pruned.append(String(card_path))
			for id in boon.get("adds", []):
				merc.learned.append(String(id))
			merc.refresh_cards()
		"path":
			if String(boon.get("path", "")) != "":
				merc.change_path(String(boon["path"]))
		"drill":
			var kind:= String(boon.get("drill", "arm"))
			var gain:= merc.drill_gain(kind)
			merc.drills.append(kind)
			if kind == "body":
				merc.add_max_hp(gain)
			elif kind == "armor":
				merc.bonus_armor += gain
		"cleanse":
			for key in BAD_CARDS:
				merc.set(key, 0)
			merc.junk = {}
			merc.refresh_cards()
		"guard":
			var count:= 0
			for card_path in _attack_cards(merc):
				for n in int(merc.cards[card_path]):
					merc.pruned.append(card_path)
					count += 1
			for n in count:
				merc.learned.append(SHIELD_BLOCK)
			merc.refresh_cards()


# 技の札を除く、ダメージのある札
static func _attack_cards(merc: Merc) -> Array:
	var list: Array = []
	for card_path in merc.cards:
		if String(card_path).contains("/tech_") or not ResourceLoader.exists(card_path):
			continue
		if (load(card_path) as CardData).damage > 0:
			list.append(card_path)
	return list


# ================================================================ 候補を作る

# 今の勝ちのごほうびの候補（3つ）。小強化／中強化のどちらかと、変化。対象と中身（抜く札など）もここで決めて、文に入れる
static func offers(team_view: Dictionary) -> Array:
	var state:= BetData.run()
	var medium:= BetData.boon_medium_now()
	var members: Array = team_view.get("members", [])
	var difficulty:= int(team_view.get("difficulty", 0))
	var mercs: Array = []
	for i in members.size():
		mercs.append(run_merc(i, members[i], difficulty))
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash([int(state.get("offer_seed", 0)), BetData.wins()])
	var main_pool: Array = BOONS.keys().filter(func(id): return BOONS[id]["kind"] == ("medium" if medium else "small"))
	var change_pool: Array = BOONS.keys().filter(func(id): return BOONS[id]["kind"] == "change")
	# 3つのうち2つは強化、1つは変化（変化が作れなければ強化）
	var kinds: Array = [main_pool, main_pool, change_pool]
	var made: Array = []
	var used: Array = []
	for pool in kinds:
		var tries: Array = pool.filter(func(id): return id not in used)
		while not tries.is_empty():
			var id: String = tries.pop_at(rng.randi_range(0, tries.size() - 1))
			var one:= _make(id, mercs, members, rng)
			if not one.is_empty():
				made.append(one)
				used.append(id)
				break
	# 足りなければ、残りの強化から埋める
	var rest: Array = main_pool.filter(func(id): return id not in used)
	while made.size() < 3 and not rest.is_empty():
		var id: String = rest.pop_at(rng.randi_range(0, rest.size() - 1))
		var one:= _make(id, mercs, members, rng)
		if not one.is_empty():
			made.append(one)
	# 並びも乱数で（変化がいつも右にならないように）
	for k in range(made.size() - 1, 0, -1):
		var j:= rng.randi_range(0, k)
		var swap: Variant = made[k]
		made[k] = made[j]
		made[j] = swap
	return made


# 1人に効くごほうびか（受け取るときに、誰に効かせるかを選べる）
static func choosable(id: String) -> bool:
	return String(BOONS.get(id, {}).get("target", "")) in ["one", "one_path", "one_rb", "one_rest"]


# そのごほうびを受け取れる傭兵（団の顔ぶれの番号）
static func candidates(id: String, team_view: Dictionary) -> Array:
	var members: Array = team_view.get("members", [])
	var difficulty:= int(team_view.get("difficulty", 0))
	var list: Array = []
	for i in members.size():
		if _fits(id, run_merc(i, members[i], difficulty)):
			list.append(i)
	return list


# 選んだ傭兵に合わせて、ごほうびの中身を作り直す（抜く札・覚える技なども、その傭兵のものになる）
static func remake_for(boon: Dictionary, team_view: Dictionary, chosen: int) -> Dictionary:
	var members: Array = team_view.get("members", [])
	var difficulty:= int(team_view.get("difficulty", 0))
	var mercs: Array = []
	for i in members.size():
		mercs.append(run_merc(i, members[i], difficulty))
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash([int(BetData.run().get("offer_seed", 0)), BetData.wins(), String(boon.get("id", "")), chosen])
	var made:= _make(String(boon.get("id", "")), mercs, members, rng, chosen)
	return made if not made.is_empty() else boon


static func _make(id: String, mercs: Array, members: Array, rng: RandomNumberGenerator, forced:= -1) -> Dictionary:
	var info: Dictionary = BOONS[id]
	var target:= String(info["target"])
	var alive: Array = range(mercs.size())
	var pick:= func(cands: Array) -> int:
		return int(cands[rng.randi_range(0, cands.size() - 1)]) if not cands.is_empty() else -1
	var one:= { "id": id, "kind": info["kind"], "title": info["title"] }
	var targets: Array = []
	var words:= {}
	match target:
		"all", "team":
			targets = alive.duplicate() if target == "all" else []
		"two":
			if alive.size() < 2:
				return {}
			var pool:= alive.duplicate()
			targets = [pool.pop_at(rng.randi_range(0, pool.size() - 1)), pool.pop_at(rng.randi_range(0, pool.size() - 1))]
		_:
			var cands: Array = alive.filter(func(i): return _fits(id, mercs[i]))
			if target == "one_rest" and alive.size() < 2:
				return {}
			var i: int = forced if forced in cands else pick.call(cands)
			if i < 0:
				return {}
			targets = [i]
	# 中身を決める
	var merc: Merc = mercs[targets[0]] if not targets.is_empty() else null
	match String(info.get("op", "")):
		"drill":
			var kind: String = ["body", "arm", "armor"][rng.randi_range(0, 2)]
			one["drill"] = kind
			words["drill"] = L.t(Merc.DRILLS[kind]["name"])
		"prune":
			var cards:= _prune_picks(merc, int(info.get("n", 1)))
			if cards.size() < int(info.get("n", 1)):
				return {}
			one["cards"] = cards
			words["cards"] = _names(cards)
		"promote":
			var next:= merc.next_type()
			words["job"] = "★%d %s" % [merc.tier + 1, L.t(MercTypes.TYPES[next]["name"])]
		"tech":
			var cands: Array = Techniques.for_line(merc.line()).filter(func(t): return t != merc.technique and ResourceLoader.exists(Techniques.card_path(t, maxi(merc.tier, Techniques.FIRST_TIER))))
			var t: String = cands[rng.randi_range(0, cands.size() - 1)]
			one["adds"] = ["tech_%s_%d" % [t, clampi(merc.tier, Techniques.FIRST_TIER, Techniques.LAST_TIER)]]
			words["tech"] = Techniques.technique_name(t)
		"rare":
			var rares: Array = _rares_for(merc)
			var r: String = rares[rng.randi_range(0, rares.size() - 1)]
			one["adds"] = [r]
			words["cards"] = _names([Paths.card_path(r)])
		"cost_cut":
			var card_path:= _costliest(merc)
			one["cards"] = [card_path]
			words["cards"] = _names([card_path])
		"path":
			var others: Array = Paths.for_line(merc.line()).filter(func(p): return p != merc.effective_path())
			var p: String = others[rng.randi_range(0, others.size() - 1)]
			one["path"] = p
			words["path"] = Paths.path_name(p)
		"shuffle":
			var cards:= _prune_picks(merc, 3)
			var pool: Array = Paths.ordered_cards(merc.effective_path()).filter(func(c): return ResourceLoader.exists(Paths.card_path(c)))
			if cards.size() < 3 or pool.is_empty():
				return {}
			var adds: Array = []
			for n in 3:
				adds.append(pool[rng.randi_range(0, pool.size() - 1)])
			one["cards"] = cards
			one["adds"] = adds
			words["cards"] = _names(cards)
			words["adds"] = _names(adds.map(func(c): return Paths.card_path(c)))
	if info.get("relic_swap", false):
		var relics: Array = BetData.run().get("relics", [])
		if relics.is_empty():
			return {}
		var from: String = relics[rng.randi_range(0, relics.size() - 1)]
		var pool: Array = []
		for m in mercs:
			for r in MockTeams.LINE_RELICS.get(m.line(), []):
				if BetData.is_match_supply(r) and r not in relics and r not in pool:
					pool.append(r)
		if pool.is_empty():
			return {}
		var to: String = pool[rng.randi_range(0, pool.size() - 1)]
		one["from"] = from
		one["to"] = to
		words["from"] = Supplies.relic_name(from)
		words["to"] = Supplies.relic_name(to)
	if not targets.is_empty() and target != "all":
		words["name"] = MercTypes.shown_name(mercs[targets[0]].display_name)
	one["targets"] = targets
	one["text"] = String(info["text"]).format(words, "{_}")
	match target:
		"all":
			one["target"] = "全員"
		"team":
			one["target"] = "団"
		"two":
			one["target"] = "・".join(targets.map(func(i): return MercTypes.shown_name(mercs[i].display_name)))
		"one_rest":
			one["target"] = "%sと残り全員" % words.get("name", "")
		_:
			one["target"] = words.get("name", "")
	return one


# そのごほうびを、この傭兵に出せるか
static func _fits(id: String, merc: Merc) -> bool:
	match id:
		"s_poison":
			return merc.line() in RB_LINES
		"m_promote":
			var next:= merc.next_type()
			return next != "" and MercTypes.TYPES.has(next) and not merc.undead
		"m_tech":
			return not Techniques.for_line(merc.line()).filter(func(t): return t != merc.technique and ResourceLoader.exists(Techniques.card_path(t, maxi(merc.tier, Techniques.FIRST_TIER)))).is_empty()
		"m_secret":
			return merc.effective_path() != "" and not _rares_for(merc).is_empty()
		"m_cleanse":
			return BAD_CARDS.any(func(key): return int(merc.get(key)) > 0) or not merc.junk.is_empty()
		"m_light":
			return _costliest(merc) != ""
		"s_lighten":
			return merc.card_count() >= 7
		"m_trim":
			return merc.card_count() >= 8
		"c_path":
			return merc.effective_path() != "" and Paths.for_line(merc.line()).size() > 1 and not Paths.is_special(merc.effective_path())
		"c_shuffle":
			return merc.effective_path() != "" and merc.card_count() >= 7
		"c_shieldless", "c_bare":
			return merc.max_armor() > 0
		"c_guard":
			return not _attack_cards(merc).is_empty()
		"c_poison":
			return not _attack_cards(merc).is_empty()
	return true


static func _rares_for(merc: Merc) -> Array:
	var held: Array = merc.cards.keys()
	return Remake.rares_of(merc.effective_path()).filter(func(r): return ResourceLoader.exists(Paths.card_path(r)) and Paths.card_path(r) not in held)


# 抜く札：技の札と悪い札は抜かない。枚数の多い札（基本の札）から
static func _prune_picks(merc: Merc, n: int) -> Array:
	var counts:= {}
	for card_path in merc.cards:
		if String(card_path).contains("/tech_") or not ResourceLoader.exists(card_path):
			continue
		var card:= load(card_path) as CardData
		if card_path in [Merc.WOUND_CARD, Merc.NIGHTMARE_CARD, Merc.BURDEN_CARD, Merc.DREAD_CARD, Merc.BOND_CARD] or card.burden or card.dread or card.junk != "":
			continue
		counts[card_path] = int(merc.cards[card_path])
	var picks: Array = []
	while picks.size() < n and not counts.is_empty():
		var best: String = ""
		for card_path in counts:
			if best == "" or int(counts[card_path]) > int(counts[best]):
				best = card_path
		picks.append(best)
		counts[best] = int(counts[best]) - 1
		if int(counts[best]) <= 0:
			counts.erase(best)
	return picks


# いちばん重い札（コスト 2 以上、技の札でもよい）
static func _costliest(merc: Merc) -> String:
	var best:= ""
	var best_cost:= 1
	for card_path in merc.cards:
		if not ResourceLoader.exists(card_path):
			continue
		var card:= load(card_path) as CardData
		if not card.cost_x and card.cost > best_cost:
			best = card_path
			best_cost = card.cost
	return best


static func _names(card_paths: Array) -> String:
	var names: Array = []
	for card_path in card_paths:
		if ResourceLoader.exists(String(card_path)):
			names.append((load(String(card_path)) as CardData).shown_name())
	return "・".join(names)


# ================================================================ 取ったとき

# 取ったときに一度だけ効くもの（回復・HP を半分）と、挑戦全体に効くもの
static func on_take(boon: Dictionary, team_view: Dictionary) -> void:
	var state:= BetData.run()
	var info: Dictionary = BOONS.get(String(boon.get("id", "")), {})
	var members: Array = team_view.get("members", [])
	var difficulty:= int(team_view.get("difficulty", 0))
	var saved: Dictionary = state.get("hp", {})
	# 今の HP を足す／戻す（最大値はごほうびを入れたあとの値で見る）
	var after: Array = BetData.run().get("boons", []) + [boon]
	for i in Array(boon.get("targets", [])):
		if not saved.has(i):
			continue
		var merc:= run_merc(int(i), members[int(i)], difficulty, after)
		var one: Dictionary = saved[i]
		one["max_hp"] = merc.max_hp
		one["max_armor"] = merc.max_armor()
		if int(info.get("now_hp", 0)) > 0 and int(one.get("hp", 0)) > 0:
			one["hp"] = mini(int(one.get("hp", 0)) + int(info["now_hp"]), merc.max_hp)
		if int(info.get("heal", 0)) > 0:
			var share:= int(info["heal"])
			one["hp"] = mini(int(one.get("hp", 0)) + ceili(merc.max_hp * share / 100.0), merc.max_hp)
			one["armor"] = mini(int(one.get("armor", 0)) + ceili(merc.max_armor() * share / 100.0), merc.max_armor())
		if info.get("half_hp", false):
			one["hp"] = maxi(int(one.get("hp", merc.max_hp)) / 2, 1)
	# 半分にする相手が、まだ一度も試合をしていない（HP の記録が無い）とき
	if info.get("half_hp", false) and not Array(boon.get("targets", [])).is_empty():
		var i: int = int(boon["targets"][0])
		if not saved.has(i):
			var merc:= run_merc(i, members[i], difficulty, after)
			saved[i] = { "hp": maxi(merc.max_hp / 2, 1), "armor": merc.max_armor(), "max_hp": merc.max_hp, "max_armor": merc.max_armor() }
			state["hp"] = saved
	if int(info.get("recover", 0)) > 0:
		state["recover_bonus"] = int(state.get("recover_bonus", 0)) + int(info["recover"])
	if int(info.get("next_pay", 0)) > 0:
		state["next_pay"] = int(state.get("next_pay", 0)) + int(info["next_pay"])
	if info.get("strong_only", false):
		state["strong_only"] = true
	if info.get("bench", false) and not Array(boon.get("targets", [])).is_empty():
		state["bench"] = int(boon["targets"][0])
	if info.get("relic_swap", false):
		var relics: Array = state.get("relics", [])
		var at:= relics.find(String(boon.get("from", "")))
		if at >= 0:
			relics[at] = String(boon.get("to", ""))


# 次の試合の配当（取ったごほうびの上乗せ込み）
static func pay_with_boons(pay: int) -> int:
	var extra:= int(BetData.run().get("next_pay", 0))
	if extra <= 0:
		return pay
	var unit:= maxi(int(BetData.cfg("payout.round_to", 5)), 1)
	return int(roundf(pay * (100 + extra) / 100.0 / unit)) * unit


# 勝ったら、次の1勝のぶんの上乗せと「格上だけ」を消す
static func after_win() -> void:
	BetData.run().erase("next_pay")
	BetData.run().erase("strong_only")


# 試合の手番に引く枚数の上乗せ（自分の団の傭兵のごほうびの合計）
static func draw_bonus(mercs: Array, turn_number: int) -> int:
	var total:= 0
	for merc in mercs:
		if merc is Merc and not merc.is_dead():
			total += int(merc.boon.get("turn_draw", 0))
			if turn_number == 1:
				total += int(merc.boon.get("first_draw", 0))
	return total
