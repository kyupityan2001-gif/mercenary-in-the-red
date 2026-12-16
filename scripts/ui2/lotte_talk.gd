class_name LotteTalk
extends RefCounted
# 酒場のロッテの会話。台詞は、プレイヤーが実際にしたことから作る（作り話はしない）。
# - 「知らせ」：前回の遠征・賭け試合・友人戦のうち、まだロッテが話していないもの。押すたびに 1つずつ話す
# - 「世間話」：これまでの記録（遠征の回数・決戦を越えた回数・倒れた仲間の数など）と、店の段階のあいさつ。
#   条件に合うものだけを混ぜて、同じものが続かないように順に話す
# どの知らせを話したかは、賭け試合の記録（BetData.data["lotte_seen"]）に残す。

const SEEN_KEY:= "lotte_seen"
# 「傷だらけ」「長い遠征」と言えるくらいの数
const LONG_RUN_SECONDS:= 3600
const MANY_FALLEN:= 5
const MANY_RUNS:= 3
const VETERAN_BATTLES:= 8

# この画面で話す順番（知らせが先、そのあと世間話）
static var queue: Array = []
static var told_small: Array = []
static var clicks_in_row:= 0
static var stars_told:= false
# いま話しているのはだれか（"lotte" か "hans"）と、その表情
static var speaker:= "lotte"
static var face:= "normal"
# 世間話の中に、ハンスおやじがたまに顔を出す数（1回り分の世間話に 1つ）
const HANS_PER_ROUND:= 1


# 画面を開いたとき。最初のひとこと（知らせがあれば、その見出し）を返す
static func begin() -> String:
	speaker = "lotte"
	face = "normal"
	queue = []
	told_small = []
	clicks_in_row = 0
	var news:= _news_lines()
	if not news.is_empty():
		queue = news
		return _take()
	var greet:= _greet_line()
	told_small.append(greet)
	return greet


# ロッテ（または台詞の枠）を押したとき。次のひとことを返す
static func next() -> String:
	clicks_in_row += 1
	# 知らせを話し終えたあと、続けて何度も押すと、一度だけ帳簿の落書きに気づく
	if clicks_in_row >= 6 and not stars_told and queue.is_empty():
		stars_told = true
		speaker = "lotte"
		face = "normal"
		return L.t("lotte.hint.stars")
	if queue.is_empty():
		queue = _small_talk()
	if queue.is_empty():
		speaker = "lotte"
		return _greet_line()
	return _take()


static func _take() -> String:
	var entry: Dictionary = queue.pop_front()
	if entry.has("seen"):
		_mark_seen(String(entry["seen"][0]), String(entry["seen"][1]))
	speaker = String(entry.get("speaker", "lotte"))
	face = String(entry.get("face", "normal"))
	return String(entry["text"])


# ---------------------------------------------------------------- 知らせ

static func _seen() -> Dictionary:
	BetData.ensure()
	if not BetData.data.has(SEEN_KEY) or not BetData.data[SEEN_KEY] is Dictionary:
		BetData.data[SEEN_KEY] = {}
	return BetData.data[SEEN_KEY]


static func _is_new(kind: String, sign: String) -> bool:
	return sign != "" and String(_seen().get(kind, "")) != sign


static func _mark_seen(kind: String, sign: String) -> void:
	_seen()[kind] = sign
	BetData.save()


static func _news_lines() -> Array:
	var out: Array = []
	out.append_array(_run_news())
	out.append_array(_bet_news())
	out.append_array(_friend_news())
	return out


# 前回の遠征の記録（Records の history の先頭）
static func last_run() -> Dictionary:
	var history: Array = Records.data.get("history", [])
	return history[0] if not history.is_empty() and history[0] is Dictionary else {}


static func _run_sign() -> String:
	return str(int(Records.data.get("runs", 0))) if not last_run().is_empty() else ""


static func _run_news() -> Array:
	var run:= last_run()
	var sign:= _run_sign()
	if run.is_empty() or not _is_new("run", sign):
		return []
	var out: Array = []
	var fallen: Array = run.get("fallen", [])
	var cleared: bool = run.get("cleared", false)
	# 見出し：勝って全員そろって／勝ったが倒れた仲間がいる／負けた
	var head: String
	if cleared and fallen.is_empty():
		head = L.t("lotte.return.cleared_all")
	elif cleared:
		head = L.t("lotte.return.cleared")
	else:
		head = L.t("lotte.return.failed")
	out.append({ "text": head, "seen": ["run", sign] })
	out.append_array(_run_details(run))
	return out


# 前回の遠征について、本当にあったことだけを話す
static func _run_details(run: Dictionary) -> Array:
	var out: Array = []
	var cleared: bool = run.get("cleared", false)
	var calamity:= Calamities.calamity_name(String(run.get("calamity", "")))
	if cleared and calamity != "":
		if int(run.get("difficulty", 0)) > 0:
			out.append(_line("lotte.run.cleared_hard", { "calamity": calamity, "level": int(run.get("difficulty", 0)) }))
		else:
			out.append(_line("lotte.run.cleared", { "calamity": calamity }))
	elif not cleared:
		var where: String = String(run.get("place", ""))
		if run.get("beat_mid", false):
			out.append(_line("lotte.run.failed_after_mid", { "n": int(run.get("battle", 0)) }))
		elif where != "":
			out.append(_line("lotte.run.failed_at", { "place": where, "n": int(run.get("battle", 0)) }))
		else:
			out.append(_line("lotte.run.failed_battle", { "n": int(run.get("battle", 0)) }))
	# 倒れた仲間（最初の1人は名前と場所、2人目からは人数）
	var fallen: Array = run.get("fallen", [])
	if not fallen.is_empty():
		var first: Dictionary = fallen[0]
		var land: String = String(first.get("land", first.get("place", "")))
		if fallen.size() == 1:
			out.append(_line("lotte.run.fallen_one" if land == "" else "lotte.run.fallen_one_at", { "name": String(first.get("name", "")), "place": land }))
		else:
			out.append(_line("lotte.run.fallen_many", { "name": String(first.get("name", "")), "n": fallen.size() - 1 }))
	# この遠征で付いた二つ名
	var named: Array = run.get("named", [])
	if not named.is_empty():
		out.append(_line("lotte.run.named", { "called": String(named[0]) }))
	# いちばん重い一撃
	var blow: Dictionary = Dictionary(run.get("stats", {})).get("blow", {})
	if int(blow.get("amount", 0)) > 0:
		out.append(_line("lotte.run.blow", { "who": String(blow.get("called", blow.get("merc", ""))), "amount": int(blow["amount"]), "foe": String(blow.get("foe", "")) }))
	# 長く戦い抜いた傭兵
	var veteran:= {}
	for one in run.get("survivors", []):
		if one is Dictionary and int(one.get("survived", 0)) >= VETERAN_BATTLES and int(one.get("survived", 0)) > int(veteran.get("survived", 0)):
			veteran = one
	if not veteran.is_empty():
		out.append(_line("lotte.run.veteran", { "name": String(veteran.get("name", "")), "n": int(veteran["survived"]) }))
	# 長い遠征
	if int(run.get("play_seconds", 0)) >= LONG_RUN_SECONDS:
		out.append(_line("lotte.run.long", { "h": int(run["play_seconds"]) / 3600 }))
	return out


# 賭け試合（最後に終えた挑戦。続いているなら、その途中の数）
static func _bet_news() -> Array:
	BetData.ensure()
	var last: Dictionary = BetData.data.get("last_bet", {})
	if last.is_empty():
		return []
	var sign:= str(int(last.get("n", 0)))
	if not _is_new("bet", sign):
		return []
	var key:= "lotte.news.bet_zero" if int(last.get("w", 0)) == 0 else ("lotte.news.bet_max" if int(last.get("w", 0)) >= int(BetData.cfg("win_cap", 12)) else "lotte.news.bet")
	var entry:= _line(key, { "team": String(last.get("team", "")), "wins": int(last.get("w", 0)), "losses": int(last.get("l", 0)), "gold": int(last.get("gold", 0)) })
	entry["seen"] = ["bet", sign]
	return [entry]


# 友人戦（最後の1戦）
static func _friend_news() -> Array:
	FriendData.ensure()
	var last: Dictionary = FriendData.data.get("last_fight", {})
	if last.is_empty():
		return []
	var sign:= str(int(last.get("n", 0)))
	if not _is_new("friend", sign):
		return []
	var entry:= _line("lotte.news.friend_won" if last.get("won", false) else "lotte.news.friend_lost", { "foe": String(last.get("foe", "")), "turns": int(last.get("turns", 0)) })
	entry["seen"] = ["friend", sign]
	return [entry]


# ---------------------------------------------------------------- 世間話

static func _small_talk() -> Array:
	var pool: Array = []
	var runs:= int(Records.data.get("runs", 0))
	var clears:= int(Records.data.get("clears", 0))
	if runs == 0:
		pool.append(_line("lotte.talk.no_run", {}))
	if runs >= MANY_RUNS:
		pool.append(_line("lotte.talk.runs", { "n": runs }))
	if runs > 0 and clears == 0:
		pool.append(_line("lotte.talk.no_clear", {}))
	if clears > 0:
		pool.append(_line("lotte.talk.clears", { "n": clears }))
	if int(Records.data.get("best_difficulty", -1)) > 0:
		pool.append(_line("lotte.talk.best_difficulty", { "level": int(Records.data["best_difficulty"]) }))
	if int(Records.data.get("fallen", 0)) >= MANY_FALLEN:
		pool.append(_line("lotte.talk.fallen_total", { "n": int(Records.data["fallen"]) }))
	var epithets: Array = Dictionary(Records.data.get("codex", {})).get("epithets", [])
	if epithets.size() >= 3:
		pool.append(_line("lotte.talk.epithets", { "n": epithets.size(), "all": Epithets.EPITHETS.size() }))
	# 前回の遠征（知らせを話したあとも、思い出話として）
	var run:= last_run()
	if not run.is_empty() and not _is_new("run", _run_sign()):
		var details:= _run_details(run)
		if not details.is_empty():
			pool.append(details.pick_random())
	BetData.ensure()
	if BetData.in_run() and BetData.wins() + BetData.losses() > 0:
		pool.append(_line("lotte.talk.bet_running", { "wins": BetData.wins(), "losses": BetData.losses() }))
	if int(BetData.data.get("best", 0)) > 0:
		pool.append(_line("lotte.talk.bet_best", { "gold": int(BetData.data["best"]) }))
	pool.append(_line("lotte.talk.wallet", { "gold": BetData.wallet() }))
	# 店の段階のあいさつ
	var lv:= clampi(int(BetData.tavern_level().get("lv", 1)), 1, 4)
	for key in _greet_keys(lv):
		pool.append({ "text": L.t(key) })
	# 直前に話したものは後ろへ
	pool.shuffle()
	var fresh: Array = pool.filter(func(e): return String(e["text"]) not in told_small)
	if fresh.is_empty():
		told_small = []
		fresh = pool
	for entry in fresh:
		told_small.append(String(entry["text"]))
	# ハンスおやじは、ときどきだけ（1回りに 1つ、真ん中あたりに）
	var hans:= _hans_lines()
	hans.shuffle()
	for i in mini(HANS_PER_ROUND, hans.size()):
		fresh.insert(clampi(fresh.size() / 2 + i, 0, fresh.size()), hans[i])
	return fresh


# ---------------------------------------------------------------- ハンスおやじ
# 酒場のオーナー。帳簿と取り立てはロッテ任せ。話すのは、本当にあったことか、自分の昔話・店の話だけ

static func _hans_lines() -> Array:
	var out: Array = []
	out.append(_hans("hans.talk.drink", "smile", {}))
	out.append(_hans("hans.talk.wanderer", "normal", {}))
	out.append(_hans("hans.talk.red", "sweat", {}))
	var run:= last_run()
	if not run.is_empty():
		var fallen: Array = run.get("fallen", [])
		if not fallen.is_empty():
			out.append(_hans("hans.talk.fallen", "sad", { "name": String(Dictionary(fallen[0]).get("name", "")) }))
		var calamity:= Calamities.calamity_name(String(run.get("calamity", "")))
		if run.get("cleared", false) and calamity != "":
			out.append(_hans("hans.talk.cleared", "smile", { "calamity": calamity }))
		elif not run.get("cleared", false):
			out.append(_hans("hans.talk.failed", "normal", {}))
	var runs:= int(Records.data.get("runs", 0))
	if runs >= MANY_RUNS:
		out.append(_hans("hans.talk.runs", "smile", { "n": runs }))
	if int(BetData.data.get("best", 0)) > 0:
		out.append(_hans("hans.talk.bet", "sweat", { "gold": int(BetData.data["best"]) }))
	return out


static func _hans(key: String, hans_face: String, args: Dictionary) -> Dictionary:
	return { "text": L.t(key, args), "speaker": "hans", "face": hans_face }


static func _greet_line() -> String:
	speaker = "lotte"
	face = "normal"
	var lv:= clampi(int(BetData.tavern_level().get("lv", 1)), 1, 4)
	return L.t(_greet_keys(lv).pick_random())


# 店の段階のあいさつ。いまの様子と食い違うもの（お金があるのに「赤字」など）は出さない
const POOR_GOLD:= 300


static func _greet_keys(lv: int) -> Array:
	var keys: Array = []
	for i in 3:
		var key:= "lotte.greet.lv%d.%d" % [lv, i]
		if key == "lotte.greet.lv2.2" and BetData.wallet() >= POOR_GOLD:
			continue
		keys.append(key)
	return keys


static func _line(key: String, args: Dictionary) -> Dictionary:
	return { "text": L.t(key, args) }
