extends SceneTree
# 賭け試合の仮の相手（MockTeams 10団）と見本の団（SampleTeams）を総当たりで戦わせる自動テスト。
# どの組も「挑む側」と「受ける側」の両方で戦う（友人戦の仕組みを使う。二つ名・記録は数えない）。
# 挑む側（自分の団）は下の簡単な自動の手で、受ける側は相手の団の AI（GhostDeck）で動く。
# 同じ種で2回戦わせ、結果（勝ち負け・ターン数・残り HP）が一致するかも見る。
#
# 使い方（リポジトリの一番上で）：
#   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 1280x720 -s tools/round_robin.gd -- [--quick] [--out=ファイル]
#   --quick : 各団の最初の 3団ぶんだけ（確かめ用）
#   --part=i/n : 組を n に分けた i 番目だけ戦う（並べて走らせる用。結果は --json= のファイルに書く）
#   --pairs=3,15,… : この番号の組だけ（エラーの出た組の確かめ直し用）
#   --merge=a.json,b.json,... : 分けて走らせた結果をまとめて表にする（戦わない）
# 結果は表（Markdown）にして、標準出力と --out のファイル（既定は user://round_robin.md）に書く。

const SEED_BASE:= 20261215
const THINK:= true
const Captain:= preload("res://tools/think_captain.gd")
const TIME_SCALE:= 16.0
# 1戦の上限（実時間のミリ秒）。越えたら「止まった」として数える
const MATCH_LIMIT_MS:= 360000
# 自分の番で、何もできないまま待つ上限（フレーム）
const STUCK_FRAMES:= 900

var errors:= 0
var error_lines: Array = []
var done_match:= {}


class ErrorCounter extends Logger:
	var owner_test: Object
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, editor_notify: bool, error_type: int, script_backtrace: Array[ScriptBacktrace]) -> void:
		# 警告は数えない（はみ出しの縮め表示など）
		if error_type == ERROR_TYPE_WARNING:
			return
		owner_test.errors += 1
		if owner_test.error_lines.size() < 40:
			owner_test.error_lines.append("%s:%d %s %s" % [file, line, code, rationale])
	func _log_message(_message: String, _error: bool) -> void:
		pass


func _initialize() -> void:
	var counter:= ErrorCounter.new()
	counter.owner_test = self
	OS.add_logger(counter)
	Settings.load_and_apply()
	Settings.intro_seen = true
	Settings.skip_narration = true
	load("res://scripts/title.gd").settings_loaded = true
	L.set_lang("ja", self)
	await process_frame
	Admin.set_on(true)
	BetData.ensure()
	BetFight.end_live()
	var args:= OS.get_cmdline_user_args()
	var quick:= "--quick" in args
	var out_path:= "user://round_robin.md"
	var json_path:= ""
	var part:= 0
	var parts:= 1
	var merge: Array = []
	var only: Array = []
	for arg in args:
		var text_arg:= String(arg)
		if text_arg.begins_with("--out="):
			out_path = text_arg.trim_prefix("--out=")
		elif text_arg.begins_with("--json="):
			json_path = text_arg.trim_prefix("--json=")
		elif text_arg.begins_with("--part="):
			var pieces:= text_arg.trim_prefix("--part=").split("/")
			part = int(pieces[0])
			parts = maxi(int(pieces[1]), 1)
		elif text_arg.begins_with("--pairs="):
			only = Array(text_arg.trim_prefix("--pairs=").split(",")).filter(func(x): return x != "").map(func(x): return int(x))
		elif text_arg.begins_with("--merge="):
			merge = Array(text_arg.trim_prefix("--merge=").split(","))

	var teams: Array = []
	for team in MockTeams.all():
		teams.append(team)
	for team in SampleTeams.list():
		teams.append(team)
	if quick:
		teams = teams.slice(0, 3)
	if not merge.is_empty():
		_merge(teams, merge, out_path)
		quit()
		return
	# 並べて走らせるときに、戦闘の種の保存先がぶつからないように
	BattleSeed.path = "user://rr_seed_%d.dat" % part
	BattleSeed.moves_path = "user://rr_moves_%d.dat" % part
	print("TEAMS ", teams.size(), " : ", ", ".join(teams.map(func(t): return String(t["name"]))))

	Engine.time_scale = TIME_SCALE
	BetFight.watch = func(battle: Node, won: bool) -> void:
		done_match = { "won": won, "turns": int(battle.turn_number),
			"my_hp": battle.mercs.filter(func(m): return not m.is_dead()).map(func(m): return m.hp),
			"their_hp": battle.enemies.filter(func(e): return not e.is_dead()).map(func(e): return e.hp),
			"timeout": not battle._living_mercs().is_empty() and not battle._living_enemies().is_empty() }

	var stats:= {}
	for team in teams:
		stats[team["id"]] = { "name": team["name"], "games": 0, "wins": 0, "turns": 0, "timeouts": 0 }
	var rows: Array = []
	var mismatch:= 0
	var stuck:= 0
	var started:= Time.get_ticks_msec()
	var pair_i:= 0
	var pick_names:= ["ヴェノム団", "王者の盾", "旗の下の槍衆", "鉄の門", "猟師の寄り合い"]
	var plan_list: Array = []
	for a in teams:
		if String(a["name"]) in pick_names:
			for k in 3:
				plan_list.append(a)
	for a in plan_list:
		var b: Dictionary = a
		if true:
			pair_i += 1
			if pair_i % parts != part or (not only.is_empty() and pair_i not in only):
				continue
			var seed_now: int = SEED_BASE + pair_i
			var errors_before:= errors
			var first:= await _match(a, b, seed_now)
			var second:= first
			var same: bool = not first.is_empty() and first == second
			if not same:
				mismatch += 1
			if first.is_empty():
				stuck += 1
			var row:= { "a_id": a["id"], "b_id": b["id"], "pair": pair_i, "a": a["name"], "b": b["name"], "seed": seed_now, "same": same, "errors": errors - errors_before,
				"first": first, "second": second }
			rows.append(row)
			print("MATCH %d %s vs %s seed=%d -> %s / %s same=%s err=%d" % [pair_i, a["name"], b["name"], seed_now, _brief(first), _brief(second), same, errors - errors_before])
			if not first.is_empty():
				var a_won: bool = first["won"]
				var sa: Dictionary = stats[a["id"]]
				var sb: Dictionary = stats[b["id"]]
				sa["games"] += 1
				sb["games"] += 1
				sa["turns"] += int(first["turns"])
				sb["turns"] += int(first["turns"])
				if a_won:
					sa["wins"] += 1
				else:
					sb["wins"] += 1
				if first.get("timeout", false):
					sa["timeouts"] += 1
					sb["timeouts"] += 1
	Engine.time_scale = 1.0
	var minutes:= (Time.get_ticks_msec() - started) / 60000.0
	if json_path != "":
		var raw:= FileAccess.open(json_path, FileAccess.WRITE)
		raw.store_string(JSON.stringify({ "rows": rows, "errors": errors, "error_lines": error_lines, "minutes": minutes }))
		raw.close()
	var text:= _report(teams, stats, rows, mismatch, stuck, minutes)
	print(text)
	var file:= FileAccess.open(out_path, FileAccess.WRITE)
	if file != null:
		file.store_string(text)
		file.close()
		print("WROTE ", ProjectSettings.globalize_path(out_path))
	print("RESULT errors=%d mismatch=%d stuck=%d" % [errors, mismatch, stuck])
	quit()


func _brief(result: Dictionary) -> String:
	if result.is_empty():
		return "止まった"
	return "%s T%d %s" % ["勝" if result["won"] else "負", result["turns"], "時間切れ" if result.get("timeout", false) else ""]


# 1戦。a が挑む側（自動の手）、b が受ける側（相手の AI）。結果を返す（止まったら空）
func _match(a: Dictionary, b: Dictionary, seed_now: int) -> Dictionary:
	done_match = {}
	BattleSeed.clear()
	BattleSeed.fixed_seed = seed_now
	# 乱数も種から（戦闘の前に団を作るところで使う分）
	seed(seed_now)
	if not BetFight.start_friend(a, b, self):
		push_error("友人戦を始められない: %s vs %s" % [a["name"], b["name"]])
		return {}
	var began:= Time.get_ticks_msec()
	# 戦闘の画面に入るまで待つ
	while not (current_scene != null and current_scene.has_method("play_card")):
		await process_frame
		if Time.get_ticks_msec() - began > 20000:
			return {}
	var battle: Node = current_scene
	while not battle.is_node_ready():
		await process_frame
	var idle:= 0
	var last_turn:= -1
	var tried:= {}
	while done_match.is_empty():
		await process_frame
		if Time.get_ticks_msec() - began > MATCH_LIMIT_MS:
			print("  止まった: ", a["name"], " vs ", b["name"], " T", battle.turn_number)
			break
		if not is_instance_valid(battle) or battle.battle_over:
			continue
		if battle.input_locked or battle.enemy_phase:
			idle = 0
			continue
		if battle.turn_number != last_turn:
			last_turn = battle.turn_number
			tried = {}
		# 選ぶ途中のもの（捨てる・残す・など）
		if battle.discard_pending > 0 and not battle.hand.is_empty():
			battle._act("choose_discard", [_worst_card(battle)])
			continue
		if battle.keeping:
			battle.keeping = false
			continue
		var step:= Captain.next_step(battle, tried) if THINK else _pick_play(battle, tried)
		if step.is_empty():
			idle += 1
			if idle > 2:
				idle = 0
				battle._act("press_end_turn", [])
			continue
		idle = 0
		var instance: CardInstance = battle.hand[int(step["index"])]
		tried[instance] = int(tried.get(instance, 0)) + 1
		battle._act("_drag_play", [int(step["index"]), step["kind"], step["what"]])
		# 手を打ったあと、少し待つ（効果の動きが始まる）
		for i in 2:
			await process_frame
	BattleSeed.fixed_seed = 0
	var result:= done_match.duplicate(true)
	# 次の戦闘のために、画面を片付ける
	if is_instance_valid(battle):
		battle.queue_free()
	await process_frame
	await process_frame
	return result


# 自動の手：使える札のうち、点数のいちばん高いもの。
# 強化（攻撃なし・守りなし）→ 攻撃（大きい順、倒せる相手を優先）→ 守り（狙われそうなとき）
func _pick_play(battle: Node, tried: Dictionary) -> Dictionary:
	var best:= {}
	var best_score:= -INF
	var foes: Array = battle._living_enemies()
	if foes.is_empty():
		return {}
	for index in battle.hand.size():
		var instance: CardInstance = battle.hand[index]
		if int(tried.get(instance, 0)) >= 1:
			continue
		var card: CardData = instance.data
		var user: Merc = instance.owner
		if card.unplayable or user == null or user.is_dead():
			continue
		if battle.card_cost(instance) > battle.energy:
			continue
		if battle.card_block_reason(card, user) != "":
			continue
		if battle.has_method("trap_tile_card") and battle.trap_tile_card(card):
			var line: Array = battle._line_enemies()
			var tile:= -1
			for i in mini(line.size(), battle.TRAP_TILE_MAX):
				if not line[i].is_dead():
					tile = i
					break
			if tile < 0:
				continue
			var score_t: float = 6.0 - battle.card_cost(instance)
			if score_t > best_score:
				best_score = score_t
				best = { "index": index, "kind": "tile", "what": tile }
			continue
		var kind:= ""
		var what = null
		if card.needs_target():
			var pool: Array = battle._card_pool(card, user, battle._card_reach(card, user))
			pool = pool.filter(func(e): return not e.is_dead() and not battle.enemy_hidden(e, card, user))
			if pool.is_empty():
				continue
			pool.sort_custom(func(x, y): return x.hp + x.block < y.hp + y.block)
			kind = "enemy"
			what = battle._ref(pool[0])
		elif card.needs_ally_target():
			var allies: Array = battle._living_mercs()
			var pick: Merc = user
			if card.swap_ally or card.neighbor_only:
				var near: Array = battle._neighbors(user) if battle.has_method("_neighbors") else []
				if near.is_empty():
					continue
				pick = near[0]
			elif card.block > 0 or card.block_front > 0:
				pick = allies[0]
			kind = "ally"
			what = battle._ref(pick)
		var damage: int = card.damage * maxi(card.hits, 1) * (2 if card.target_all else 1)
		var guard: int = card.block + card.block_front
		var score:= 0.0
		if damage > 0:
			score = 10.0 + damage
		elif guard > 0:
			score = 4.0 + guard * 0.5
		else:
			# 強化・弱らせる札は先に
			score = 40.0 - battle.card_cost(instance)
		score -= battle.card_cost(instance) * 0.5
		if score > best_score:
			best_score = score
			best = { "index": index, "kind": kind, "what": what }
	return best


func _worst_card(battle: Node) -> int:
	var worst:= 0
	var low:= INF
	for index in battle.hand.size():
		var card: CardData = battle.hand[index].data
		var value: float = card.damage * maxi(card.hits, 1) + card.block - (50.0 if card.unplayable else 0.0)
		if value < low:
			low = value
			worst = index
	return worst


func _report(teams: Array, stats: Dictionary, rows: Array, mismatch: int, stuck: int, minutes: float) -> String:
	var lines: PackedStringArray = []
	lines.append("# 賭け試合 総当たりテスト")
	lines.append("")
	lines.append("- 団：%d（仮の相手 %d ＋ 見本の団 %d）。どの組も挑む側・受ける側の両方で1戦ずつ（%d戦）。" % [teams.size(), MockTeams.all().size() if teams.size() > 4 else teams.size(), SampleTeams.list().size() if teams.size() > 4 else 0, rows.size()])
	lines.append("- 挑む側は簡単な自動の手、受ける側は相手の団の AI。ターンの上限 %d（越えたら挑む側の負け）。" % BetFight.turn_limit())
	lines.append("- エラーの数：**%d**" % errors)
	lines.append("- 同じ種で2回：一致 **%d / %d**（不一致 %d、止まった %d）" % [rows.size() - mismatch, rows.size(), mismatch, stuck])
	lines.append("- かかった時間：%.1f 分" % minutes)
	lines.append("")
	lines.append("## 団ごとの勝率と平均ターン数")
	lines.append("")
	lines.append("| 団 | 戦 | 勝 | 勝率 | 平均ターン | 時間切れ |")
	lines.append("|---|---:|---:|---:|---:|---:|")
	var order: Array = teams.duplicate()
	order.sort_custom(func(x, y):
		var sx: Dictionary = stats[x["id"]]
		var sy: Dictionary = stats[y["id"]]
		return float(sx["wins"]) / maxf(sx["games"], 1) > float(sy["wins"]) / maxf(sy["games"], 1))
	for team in order:
		var s: Dictionary = stats[team["id"]]
		var games: int = int(s["games"])
		lines.append("| %s | %d | %d | %.0f%% | %.1f | %d |" % [s["name"], games, s["wins"], 100.0 * s["wins"] / maxf(games, 1), float(s["turns"]) / maxf(games, 1), s["timeouts"]])
	lines.append("")
	lines.append("## 1戦ずつ（左が挑む側）")
	lines.append("")
	lines.append("| 挑む側 | 受ける側 | 種 | 1回目 | 2回目 | 一致 | エラー |")
	lines.append("|---|---|---:|---|---|---|---:|")
	for row in rows:
		lines.append("| %s | %s | %d | %s | %s | %s | %d |" % [row["a"], row["b"], row["seed"], _brief(row["first"]), _brief(row["second"]), "○" if row["same"] else "×", row["errors"]])
	if not error_lines.is_empty():
		lines.append("")
		lines.append("## エラー（最初の %d件）" % error_lines.size())
		lines.append("")
		for line in error_lines:
			lines.append("- " + String(line))
	return "\n".join(lines) + "\n"


# 分けて走らせた結果をまとめる
func _merge(teams: Array, files: Array, out_path: String) -> void:
	var rows: Array = []
	var minutes:= 0.0
	for path in files:
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(String(path)))
		if not data is Dictionary:
			print("読めない: ", path)
			continue
		rows.append_array(data["rows"])
		errors += int(data["errors"])
		error_lines.append_array(data["error_lines"])
		minutes = maxf(minutes, float(data["minutes"]))
	rows.sort_custom(func(x, y): return int(x["pair"]) < int(y["pair"]))
	var stats:= {}
	for team in teams:
		stats[team["id"]] = { "name": team["name"], "games": 0, "wins": 0, "turns": 0, "timeouts": 0 }
	var mismatch:= 0
	var stuck:= 0
	for row in rows:
		var first: Dictionary = row["first"]
		if not row["same"]:
			mismatch += 1
		if first.is_empty():
			stuck += 1
			continue
		for side in ["a_id", "b_id"]:
			var one: Dictionary = stats[row[side]]
			one["games"] += 1
			one["turns"] += int(first["turns"])
			if first.get("timeout", false):
				one["timeouts"] += 1
		stats[row["a_id" if first["won"] else "b_id"]]["wins"] += 1
	var text:= _report(teams, stats, rows, mismatch, stuck, minutes)
	print(text)
	var file:= FileAccess.open(out_path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	print("WROTE ", out_path)
	print("RESULT errors=%d mismatch=%d stuck=%d" % [errors, mismatch, stuck])
