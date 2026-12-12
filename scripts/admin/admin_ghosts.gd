class_name AdminGhosts
extends RefCounted

# 賭け試合（非同期対戦）の相手の取得と、結果の送信。
# 今はサーバーが無いので、ローカルで仮想の相手を作る（LocalSource）。
# 後でサーバーとつなぐときは、同じ 2つの関数を持つオブジェクトを `source` に入れ替えるだけでよい:
#   fetch_choices(wins: int, count: int, seed_value: int, gate: bool) -> Array  （相手のデータの配列）
#   submit_result(record: Dictionary) -> void
#
# 相手のデータ（ゴースト）は、そのまま送受信できる形（Dictionary・文字列・数だけ）:
#   { "name", "strength"（AdminConfig.BET_STRENGTHS の id）, "difficulty", "wins",
#     "members": [{ "name", "hp", "cards": [札のパス, ...] }] }

static var source: Object = null


static func get_source() -> Object:
	if source == null:
		source = LocalSource.new()
	return source


static func fetch_choices(wins: int, count: int, seed_value: int, gate: bool) -> Array:
	return get_source().fetch_choices(wins, count, seed_value, gate)


static func submit_result(record: Dictionary) -> void:
	get_source().submit_result(record)


static func strength_info(id: String) -> Dictionary:
	for info in AdminConfig.BET_STRENGTHS:
		if info["id"] == id:
			return info
	return AdminConfig.BET_STRENGTHS[2]



class LocalSource extends RefCounted:
	const NAMES:= ["灰色狼の団", "赤錆の槍衆", "夜明けの弓組", "沼地の毒手", "鉄の盃の兄弟", "三本楡の自警団", "黒い帆の雇われ"]

	func fetch_choices(wins: int, count: int, seed_value: int, gate: bool) -> Array:
		var rng:= RandomNumberGenerator.new()
		rng.seed = seed_value
		# 特別な出自（くじ引き・選んで組む団）は、全体の乱数を触るので使わない。
		var origins: Array = Origins.ORIGINS.keys().filter(func(id): return not Origins.is_pick(id) and not Origins.is_named_pick(id) and not Origins.is_lottery(id))
		origins.sort()
		var choices: Array = []
		for i in count:

			var low:= 2 if gate else 0
			var strength: Dictionary = AdminConfig.BET_STRENGTHS[rng.randi_range(low, AdminConfig.BET_STRENGTHS.size() - 1)]
			var origin: String = origins[rng.randi_range(0, origins.size() - 1)]
			var difficulty:= clampi(wins + rng.randi_range(0, 4), 0, AdminConfig.DIFFICULTY_MAX)
			var members: Array = []
			for merc in Origins.make_party(origin):
				var paths: Array = []
				for path in merc.cards:
					for n in int(merc.cards[path]):
						paths.append(path)
				var hp:= int(round(merc.max_hp * float(strength["mult"]) * (1.0 + wins * 0.08)))
				members.append({ "name": merc.display_name, "hp": hp, "cards": paths })
			choices.append({ "name": NAMES[rng.randi_range(0, NAMES.size() - 1)], "strength": strength["id"], "difficulty": difficulty,
				"wins": wins, "members": members })
		return choices

	func submit_result(record: Dictionary) -> void:
		# サーバーにつなぐまでは、ローカルの記録に残すだけ。
		AdminMeta.ensure()
		var best: Array = AdminMeta.data["bet_best"]
		best.append(record)
		best.sort_custom(func(a, b): return int(a.get("earn", 0)) > int(b.get("earn", 0)))
		if best.size() > 20:
			best.resize(20)
		AdminMeta.save()
