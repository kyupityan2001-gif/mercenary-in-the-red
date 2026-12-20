class_name FriendData
extends RefCounted
# 友人戦（管理者モードだけの試作）のデータとコード。
# - 「団の写し」コード：自分の団の中身を、友人に渡せる文字にする。貼った側は、その団と戦える。
# - 「結果コード」：戦ったあとに出す。受け取った側は、結果の一覧で見られる（1段階目）。
# - 金も名声も出さない。団長名ごとの勝ち負けだけを残す。
#
# コードの形（サーバーができたら、短いコードに切り替えられるよう、頭の印で形を見分ける）
#   団の写し： MITR2F: ＋ 中身 ＋ . ＋ 確かめ用の数字（16進12桁）
#   結果　　： MITR2R: ＋ 中身 ＋ . ＋ 確かめ用の数字
#   中身は JSON（型を保つ形）を deflate で縮めて、URL で使える base64 にしたもの。
#   確かめ用の数字は、頭の印と中身から計算した SHA-256 の頭 6 バイト。1文字でも違えば読まない。

const PATH:= "user://admin_friend.dat"
const TEAM_HEAD:= "MITR2F:"
const RESULT_HEAD:= "MITR2R:"
# コードの版（中身の形を変えたら上げる）
const CODE_VERSION:= 1
const SALT:= "mitr-friend-v1:"

static var data:= {}
# 今戦っている（戦い終えた）相手。friend_screen と BetFight で受け渡す
static var foe:= {}
static var last_result:= {}


static func fresh() -> Dictionary:
	return { "records": {}, "results": [], "foes": [] }


static func ensure() -> void:
	if not data.is_empty():
		return
	data = fresh()
	if FileAccess.file_exists(PATH):
		var file:= FileAccess.open(PATH, FileAccess.READ)
		var loaded: Variant = file.get_var() if file != null else null
		if loaded is Dictionary:
			for key in loaded:
				data[key] = loaded[key]


static func save() -> void:
	var file:= FileAccess.open(PATH, FileAccess.WRITE)
	if file != null:
		file.store_var(data)


static func reset() -> void:
	data = fresh()
	foe = {}
	last_result = {}
	save()


# ---------------------------------------------------------------- コードの共通の作り

static func _pack(head: String, payload: Dictionary) -> String:
	var json:= JSON.stringify(JSON.from_native(payload))
	var raw:= json.to_utf8_buffer()
	var squeezed:= raw.compress(FileAccess.COMPRESSION_DEFLATE)
	var body:= Marshalls.raw_to_base64(squeezed).replace("+", "-").replace("/", "_").trim_suffix("=").trim_suffix("=")
	# 解いたときの大きさを先頭に付けておく（decompress に要る）
	body = "%d~%s" % [raw.size(), body]
	return head + body + "." + _check(head + body)


static func _check(text: String) -> String:
	var ctx:= HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update((SALT + text).to_utf8_buffer())
	return ctx.finish().slice(0, 6).hex_encode()


# 読めれば { "ok": true, "payload": {...} }、だめなら { "ok": false, "error": 文 }
static func _unpack(head: String, text: String) -> Dictionary:
	var code:= ""
	for part in text.split("\n"):
		code += part.strip_edges()
	code = code.replace(" ", "")
	var at:= code.find(head)
	if at < 0:
		return _fail("ui2.friend.error.not_code")
	code = code.substr(at)
	var dot:= code.rfind(".")
	if dot < 0:
		return _fail("ui2.friend.error.broken")
	var signed:= code.substr(0, dot)
	if code.substr(dot + 1).to_lower() != _check(signed):
		return _fail("ui2.friend.error.broken")
	var body:= signed.substr(head.length())
	var tilde:= body.find("~")
	if tilde < 0:
		return _fail("ui2.friend.error.broken")
	var size:= int(body.substr(0, tilde))
	var b64:= body.substr(tilde + 1).replace("-", "+").replace("_", "/")
	while b64.length() % 4 != 0:
		b64 += "="
	var squeezed:= Marshalls.base64_to_raw(b64)
	if squeezed.is_empty() or size <= 0 or size > 4 * 1024 * 1024:
		return _fail("ui2.friend.error.broken")
	var raw:= squeezed.decompress(size, FileAccess.COMPRESSION_DEFLATE)
	var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
	if parsed == null:
		return _fail("ui2.friend.error.broken")
	var payload: Variant = JSON.to_native(parsed)
	if not payload is Dictionary:
		return _fail("ui2.friend.error.broken")
	if int(payload.get("v", 0)) > CODE_VERSION:
		return _fail("ui2.friend.error.newer")
	return { "ok": true, "payload": payload }


static func _fail(key: String) -> Dictionary:
	return { "ok": false, "error": L.t(key) }


# ---------------------------------------------------------------- 団の写し

# 団の写しを作る。団の強さに関わるもの（傭兵の pack：札・装備・仕込み・特性・★・★4と★5で選んだ効果）は全部入れる。
static func _keeps_own_words(team_view: Dictionary) -> bool:
	return team_view.get("mock", false) or String(team_view.get("id", "")).begins_with("sample_")


static func team_code(team_view: Dictionary, relics: Array) -> String:
	var prof:= BetData.profile()
	var members: Array = []
	for member in team_view.get("members", []):
		var merc:= BetData.merc_of(member)
		members.append({ "name": merc.called(), "type_id": merc.type_id, "tier": merc.tier, "pack": SaveGame.pack_merc(merc) })
	var payload:= {
		"v": CODE_VERSION, "game": Transfer.game_version(),
		"team": {
			"name": String(team_view.get("name", "")), "origin": String(team_view.get("origin", "survivors")), "difficulty": int(team_view.get("difficulty", 0)),
			# 仮の対戦相手（MockTeams）と見本の団（SampleTeams）は、その団の団長名とひとことのまま
			"owner": String(team_view.get("owner", "")) if _keeps_own_words(team_view) else String(prof.get("owner", "")),
			"hitokoto": String(team_view.get("hitokoto", "")) if _keeps_own_words(team_view) else String(prof.get("hitokoto", "")),
			"emblem": int(prof.get("emblem", 0)), "crest": Crest.of_profile(prof),
			# 賭け試合で稼いだ額（相手として出るときの格の目安）
			"earned": int(team_view.get("earned", Dictionary(team_view.get("result", {})).get("gold", 0))),
			"veteran": int(team_view.get("veteran", 0)),
			"members": members, # 備品：渡す人が選んだ3つ（空なら、その団の備品から決まった選び方で）
			"relics": relics.slice(0, int(BetData.cfg("relic_max", 3))) if not relics.is_empty() else BetData.pick_relics(String(team_view.get("id", team_view.get("name", ""))), Array(team_view.get("relics", [])) + Array(team_view.get("supplies", [])), int(BetData.cfg("relic_max", 3))),
		},
	}
	return _pack(TEAM_HEAD, payload)


# 団の写しを読む。{ ok, team, replaced（札が置き換わったか）, error }
static func read_team(text: String) -> Dictionary:
	var result:= _unpack(TEAM_HEAD, text)
	if not result["ok"]:
		return result
	var payload: Dictionary = result["payload"]
	var team: Variant = payload.get("team")
	if not team is Dictionary or not (team.get("members") is Array) or (team["members"] as Array).is_empty():
		return _fail("ui2.friend.error.broken")
	var replaced:= false
	var members: Array = []
	for member in team["members"]:
		if not member is Dictionary or not (member.get("pack") is Dictionary) or not MercTypes.TYPES.has(String(member["pack"].get("type_id", ""))):
			return _fail("ui2.friend.error.broken")
		if _cards_changed(member["pack"]):
			replaced = true
		members.append(member)
	var relics: Array = Array(team.get("relics", [])).filter(func(id): return BetData.is_match_supply(String(id)))
	var view:= {
		"id": "f" + _check(text).substr(0, 8), "name": clean(String(team.get("name", "")), 16), "origin": String(team.get("origin", "survivors")),
		"difficulty": int(team.get("difficulty", 0)), "members": members, "relics": relics.slice(0, 3),
		"owner": clean(String(team.get("owner", "")), int(BetData.cfg("profile.owner_name_max", 10))),
		"hitokoto": clean(String(team.get("hitokoto", "")), int(BetData.cfg("profile.hitokoto_max", 16))),
		"emblem": int(team.get("emblem", 0)), "crest": Crest.normalized(team["crest"]) if team.get("crest") is Dictionary else {}, "stats": {}, "game": String(payload.get("game", "")),
		"veteran": clampi(int(team.get("veteran", 0)), 0, int(BetData.cfg("veteran_max", 20))),
	}
	return { "ok": true, "team": view, "replaced": replaced }


static func clean(text: String, limit: int) -> String:
	return BetData.clean(text, limit)


# 版が違って、無くなった・名前の変わった札があるか（読み込むときに、近い札へ置き換わる）
static func _cards_changed(pack: Dictionary) -> bool:
	for key in ["picked_cards", "learned"]:
		for id in pack.get(key, []):
			if Remake.current_id(String(id)) != String(id):
				return true
	for key in ["innate_cards", "pruned"]:
		for card_path in pack.get(key, []):
			if not ResourceLoader.exists(String(card_path)):
				return true
	return false


# ---------------------------------------------------------------- 戦う

# 相手の団を、鏡の団（札から行動を作った敵）として出すための並び。HP は試合で倍にするので、ここでは元の最大 HP。
static func mirror_members(team_view: Dictionary) -> Array:
	var list: Array = []
	for member in team_view.get("members", []).slice(0, Mirror.MAX_MEMBERS):
		var one:= Mirror.member_from(member, true)
		var merc:= BetData.merc_of(member)
		one["max_hp"] = maxi(merc.max_hp, 1)
		# 装甲も、自分の団と同じ数え方（生まれつき＋鎧など）
		one["armor"] = merc.max_armor()
		# 本当の山札（相手は、ここから手札を引いて使う）
		var deck: Array = []
		for card_path in merc.cards:
			for n in int(merc.cards[card_path]):
				deck.append(String(card_path))
		one["deck"] = deck
		# 札の数字を自分の団と同じ計算で出すための、傭兵そのもの
		one["pack"] = SaveGame.pack_merc(merc)
		list.append(one)
	return list


static func captain_key(team_view: Dictionary) -> String:
	var owner:= String(team_view.get("owner", ""))
	return owner if owner != "" else String(team_view.get("name", "?"))


# 戦い終えたとき：団長名ごとの勝ち負けを残し、結果コードの中身を用意する
static func note_fight(mine: Dictionary, theirs: Dictionary, won: bool, turns: int, my_hp: Array, their_hp: Array) -> Dictionary:
	ensure()
	var key:= captain_key(theirs)
	var record: Dictionary = data["records"].get(key, { "w": 0, "l": 0 })
	record["w"] = int(record["w"]) + (1 if won else 0)
	record["l"] = int(record["l"]) + (0 if won else 1)
	data["records"][key] = record
	# ロッテが話す「この前の友人戦」（n は何戦目か）
	var last_n: int = int(Dictionary(data.get("last_fight", {})).get("n", 0)) + 1
	data["last_fight"] = { "foe": String(theirs.get("name", "")), "won": won, "turns": turns, "n": last_n }
	save()
	var prof:= BetData.profile()
	last_result = {
		"v": CODE_VERSION, "game": Transfer.game_version(), "date": Records.today(),
		"a": { "name": String(mine.get("name", "")), "owner": String(prof.get("owner", "")), "hp": my_hp },
		"b": { "name": String(theirs.get("name", "")), "owner": String(theirs.get("owner", "")), "hp": their_hp },
		"winner": "a" if won else "b", "turns": turns,
	}
	return last_result


static func record_line(key: String) -> String:
	ensure()
	var record: Dictionary = data["records"].get(key, {})
	if record.is_empty():
		return ""
	return L.t("ui2.friend.record", { "owner": key, "w": record["w"], "l": record["l"] })


static func result_code(result: Dictionary) -> String:
	return _pack(RESULT_HEAD, result)


# 結果コードを読んで、一覧に足す
static func read_result(text: String) -> Dictionary:
	var result:= _unpack(RESULT_HEAD, text)
	if not result["ok"]:
		return result
	var payload: Dictionary = result["payload"]
	if not payload.get("a") is Dictionary or not payload.get("b") is Dictionary:
		return _fail("ui2.friend.error.broken")
	ensure()
	var list: Array = data["results"]
	var same:= list.any(func(one): return one == payload)
	if not same:
		list.push_front(payload)
		data["results"] = list.slice(0, 50)
		save()
	return { "ok": true, "result": payload }


# 結果1件の文：「〇〇の団（団長）○ － × △△の団（団長）　12ターン」
static func result_line(result: Dictionary) -> String:
	var a: Dictionary = result.get("a", {})
	var b: Dictionary = result.get("b", {})
	var a_won:= String(result.get("winner", "")) == "a"
	return L.t("ui2.friend.result_line", { "a": a.get("name", ""), "a_owner": a.get("owner", ""), "b": b.get("name", ""), "b_owner": b.get("owner", ""),
		"a_mark": "○" if a_won else "×", "b_mark": "×" if a_won else "○", "turns": int(result.get("turns", 0)),
		"a_hp": _hp_sum(a.get("hp", [])), "b_hp": _hp_sum(b.get("hp", [])) })


static func _hp_sum(list: Variant) -> int:
	var total:= 0
	if list is Array:
		for one in list:
			total += maxi(int(one), 0)
	return total
