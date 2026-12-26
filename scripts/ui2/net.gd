class_name Net
extends RefCounted
# サーバー（server/ の Cloudflare Workers）とのやりとり。ランキングと団の共有。
# - サーバーの URL は ui_config.json の net.url。空なら使わない（今までどおり、仮の相手と仮のランキング）
# - つながらないとき・失敗したときも、今までどおりに戻る（ゲームは止めない）
# - 遊ぶ人は匿名の番号と鍵（user://net_player.dat）。最初に使うときにサーバーからもらう

const PLAYER_PATH:= "user://net_player.dat"
const POOL_PATH:= "user://net_pool.dat"
const TIMEOUT:= 10.0
# 相手の候補として手元に置いておく団の数
const POOL_SIZE:= 12

# サーバーからもらった相手の団（id → 団の写しの view）。挑戦の途中で読み直しても同じ相手にするため保存する
static var pool:= {}
static var pool_loaded:= false
# ランキング（"this_week"／"last_week" → ゲームの並びの形の行）
static var ranking_cache:= {}
# 最後に失敗した理由（画面に出す用）
static var last_error:= ""


# 自動テスト用：空でなければ、設定の URL の代わりにこれを使う
static var url_override:= ""


static func url() -> String:
	if url_override != "":
		return url_override
	return String(Admin.cfg("net.url", "")).strip_edges().trim_suffix("/")


static func enabled() -> bool:
	return url() != ""


# ---------------------------------------------------------------- 通信の土台

# { ok, status, data }。失敗しても止まらない
static func request(method: int, path: String, body: Variant = null, with_key: bool = true) -> Dictionary:
	if not enabled():
		return _failed("off")
	var tree:= Engine.get_main_loop() as SceneTree
	if tree == null:
		return _failed("no_tree")
	var headers:= PackedStringArray(["Content-Type: application/json"])
	if with_key:
		var key:= await _key()
		if key == "":
			return _failed(last_error if last_error != "" else "auth")
		headers.append("Authorization: Bearer " + key)
	var http:= HTTPRequest.new()
	http.timeout = TIMEOUT
	tree.root.add_child(http)
	var text:= JSON.stringify(body) if body != null else ""
	var err:= http.request(url() + path, headers, method, text)
	if err != OK:
		http.queue_free()
		return _failed("request")
	var result: Array = await http.request_completed
	http.queue_free()
	var status:= int(result[1])
	var parsed: Variant = JSON.parse_string((result[3] as PackedByteArray).get_string_from_utf8()) if int(result[0]) == HTTPRequest.RESULT_SUCCESS else null
	if int(result[0]) != HTTPRequest.RESULT_SUCCESS:
		return _failed("network")
	var data: Dictionary = parsed if parsed is Dictionary else {}
	if status < 200 or status >= 300:
		last_error = String(data.get("error", "http_%d" % status))
		return { "ok": false, "status": status, "data": data }
	last_error = ""
	return { "ok": true, "status": status, "data": data }


static func _failed(reason: String) -> Dictionary:
	last_error = reason
	return { "ok": false, "status": 0, "data": {} }


# 匿名の番号と鍵（なければサーバーからもらう）
static func _key() -> String:
	var saved: Variant = _read(PLAYER_PATH)
	if saved is Dictionary and String(saved.get("id", "")) != "" and String(saved.get("url", "")) == url():
		return "%s.%s" % [saved["id"], saved["token"]]
	var made:= await request(HTTPClient.METHOD_POST, "/v1/players", null, false)
	if not made["ok"]:
		return ""
	var player: Dictionary = made["data"]
	_write(PLAYER_PATH, { "id": player.get("id", ""), "token": player.get("token", ""), "url": url() })
	return "%s.%s" % [player.get("id", ""), player.get("token", "")]


static func _read(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file:= FileAccess.open(path, FileAccess.READ)
	return file.get_var() if file != null else null


static func _write(path: String, value: Variant) -> void:
	var file:= FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_var(value)


# サーバーとつながっているか（鍵なしで /v1/health を聞く）。"off"（使わない設定）／"ok"／"ng"
static func ping() -> String:
	if not enabled():
		return "off"
	var answer:= await request(HTTPClient.METHOD_GET, "/v1/health", null, false)
	return "ok" if answer["ok"] and answer["data"].get("ok", false) else "ng"


# ---------------------------------------------------------------- 団の共有

# 団の写しのコードをサーバーに上げる。{ ok, id, error }
static func upload_team(code: String) -> Dictionary:
	var answer:= await request(HTTPClient.METHOD_POST, "/v1/teams", { "code": code })
	return { "ok": answer["ok"], "id": String(answer["data"].get("id", "")), "error": last_error }


# ベータ版だけ：「傭兵団をサーバーに登録する」。団を上げ、高めのランダムな稼ぎでランキングにも載る。{ ok, id, earned, error }
static func list_team(code: String, profile: Dictionary) -> Dictionary:
	var answer:= await request(HTTPClient.METHOD_POST, "/v1/teams", { "code": code, "listed": true, "crest": crest_text(Crest.of_profile(profile)) })
	return { "ok": answer["ok"], "id": String(answer["data"].get("id", "")), "earned": int(answer["data"].get("earned", 0)), "error": last_error }


static func is_beta() -> bool:
	return Transfer.game_version().begins_with("B")


# 相手の候補を取り寄せて、手元の候補（pool）に入れる。my_power は自分の団の★の合計
static func refresh_pool(my_power: int) -> bool:
	var answer:= await request(HTTPClient.METHOD_GET, "/v1/opponents?n=%d&power=%d&game=%s" % [POOL_SIZE, my_power, Transfer.game_version().uri_encode()])
	if not answer["ok"]:
		return false
	var fresh:= {}
	for one in answer["data"].get("teams", []):
		if not one is Dictionary:
			continue
		var read:= FriendData.read_team(String(one.get("code", "")))
		if not read.get("ok", false):
			continue
		var view: Dictionary = read["team"]
		view["id"] = "n" + String(one.get("id", ""))
		view["net_id"] = String(one.get("id", ""))
		view["power"] = int(one.get("power", 0))
		view["earned"] = int(one.get("earned", view.get("earned", 0)))
		fresh[view["id"]] = view
	if fresh.is_empty():
		return false
	pool = fresh
	pool_loaded = true
	_write(POOL_PATH, { "url": url(), "teams": pool })
	return true


static func pool_teams() -> Array:
	_load_pool()
	return pool.values()


static func find(id: String) -> Dictionary:
	_load_pool()
	return pool.get(id, {})


static func _load_pool() -> void:
	if pool_loaded:
		return
	pool_loaded = true
	# 別のサーバー（URL が変わった・試しのサーバー）から取り寄せた候補は使わない
	var saved: Variant = _read(POOL_PATH)
	pool = Dictionary(saved.get("teams", {})) if saved is Dictionary and String(saved.get("url", "")) == url() and url() != "" else {}


# 団の★の合計（強さの目安。サーバーの power と同じ数え方）
static func power_of(team_view: Dictionary) -> int:
	var total:= 0
	for member in team_view.get("members", []):
		total += int(member.get("tier", 1))
	return total


# 自分の団と比べた相手の強さ（賭け試合の配当の倍率に使う）
static func strength_against(mine: int, theirs: int) -> String:
	var diff:= theirs - mine
	if diff <= -3:
		return "weak"
	if diff <= -1:
		return "slightly_weak"
	if diff == 0:
		return "even"
	if diff <= 2:
		return "slightly_strong"
	return "strong"


# ---------------------------------------------------------------- 賭け試合とランキング

# 挑戦を始めたことをサーバーに知らせて、種をもらう。{ ok, run_id, seed }
# 紋章 ⇔ 「0,1,2,6,1,0」の形（サーバーに置くとき）
const CREST_KEYS:= ["shape", "pattern", "color", "color2", "symbol", "symbol_color"]


static func crest_text(crest: Dictionary) -> String:
	return ",".join(CREST_KEYS.map(func(key): return str(int(crest.get(key, 0)))))


static func crest_of_text(text: String) -> Dictionary:
	var parts:= text.split(",")
	if parts.size() != CREST_KEYS.size():
		return {}
	var crest:= {}
	for i in CREST_KEYS.size():
		crest[CREST_KEYS[i]] = int(parts[i])
	return Crest.normalized(crest)


static func bet_start(team_view: Dictionary, profile: Dictionary) -> Dictionary:
	var answer:= await request(HTTPClient.METHOD_POST, "/v1/bet/start", {
		"team_id": String(team_view.get("id", "")), "team_name": String(team_view.get("name", "")),
		"owner": String(profile.get("owner", "")), "hitokoto": String(profile.get("hitokoto", "")),
		"origin": String(team_view.get("origin", "")), "game": Transfer.game_version(), "crest": crest_text(Crest.of_profile(profile)) })
	return { "ok": answer["ok"], "run_id": String(answer["data"].get("run_id", "")), "seed": int(answer["data"].get("seed", 0)), "challenger_no": int(answer["data"].get("challenger_no", 0)) }


static func bet_finish(run_id: String, wins: int, losses: int, gold: int, retired: bool, moves: Array) -> Dictionary:
	var answer:= await request(HTTPClient.METHOD_POST, "/v1/bet/finish", {
		"run_id": run_id, "wins": wins, "losses": losses, "gold": gold, "retired": retired, "moves": moves })
	return { "ok": answer["ok"], "counted": bool(answer["data"].get("counted", false)) }


# ランキングを取り寄せて、ゲームの並びの形（[順位, 団, 団長, 出自, "勝-負", 稼ぎ, ひとこと]）で覚える
# ランキングの団の写しのコード（押されたときだけ取り寄せる）。取れなければ ""
static func team_code(team_id: String) -> String:
	if team_id == "":
		return ""
	var answer:= await request(HTTPClient.METHOD_GET, "/v1/teams/%s/code" % team_id, null, false)
	return String(answer["data"].get("code", "")) if answer["ok"] and answer["data"] is Dictionary else ""


static func fetch_ranking(week: String) -> bool:
	var answer:= await request(HTTPClient.METHOD_GET, "/v1/ranking?week=%s&game=%s" % ["last" if week == "last_week" else "this", Transfer.game_version().uri_encode()], null, false)
	if not answer["ok"]:
		return false
	var rows: Array = []
	for one in answer["data"].get("rows", []):
		if one is Dictionary:
			rows.append([int(one.get("rank", 0)), String(one.get("team_name", "")), String(one.get("owner", "")), String(one.get("origin", "")),
				"%d-%d" % [int(one.get("wins", 0)), int(one.get("losses", 0))], int(one.get("gold", 0)), String(one.get("hitokoto", "")),
				"", String(one.get("team_id", "") if one.get("team_id") != null else ""), crest_of_text(String(one.get("crest", "") if one.get("crest") != null else ""))])
	ranking_cache[week] = rows
	return true


# ---------------------------------------------------------------- デイリーチャレンジ

static func daily_start(profile: Dictionary) -> Dictionary:
	var answer:= await request(HTTPClient.METHOD_POST, "/v1/daily/start", { "game": Transfer.game_version(), "owner": String(profile.get("owner", "")),
		"team_name": "", "crest": crest_text(Crest.of_profile(profile)) })
	var data: Dictionary = answer["data"]
	return { "ok": answer["ok"], "error": last_error, "run_id": String(data.get("run_id", "")), "seed": int(data.get("seed", 0)), "day": String(data.get("day", "")) }


static func daily_finish(run_id: String, facts: Dictionary, log: Array) -> Dictionary:
	var body:= facts.duplicate()
	body["run_id"] = run_id
	body["moves"] = log
	return await request(HTTPClient.METHOD_POST, "/v1/daily/finish", body)


# { ok, day, rows: [{ rank, owner, team_name, crest, score, cleared }], total, me }
static func daily_ranking(yesterday: bool) -> Dictionary:
	var answer:= await request(HTTPClient.METHOD_GET, "/v1/daily/ranking?day=%s&game=%s" % ["yesterday" if yesterday else "today", Transfer.game_version().uri_encode()])
	var data: Dictionary = answer["data"]
	return { "ok": answer["ok"], "day": String(data.get("day", "")), "rows": Array(data.get("rows", [])), "total": int(data.get("total", 0)),
		"me": data["me"] if data.get("me") is Dictionary else {} }
