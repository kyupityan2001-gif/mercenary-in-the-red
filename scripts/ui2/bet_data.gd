class_name BetData
extends RefCounted
# 酒場の賭け試合（管理者モードだけの試作）のデータと決まり。
# - 遠征を終えた団は、団の記録の「遠征の記録」（history）にある、生き残った傭兵の情報から作る。
# - 試合の相手・ごほうび・ランキングは、サーバーが無いので data/ui2/bet_mock.json の仮のもの。
# - どの団も出られるのは一度だけ。団長名とひとことは、出たときのものをその団に残す。
# - 数値は ui_config.json の bet から読む。

const PATH:= "user://admin_bet.dat"
# 写した団（仮の団・見本の団）の中身を直したら 1つ上げる（取り込み済みの団の備品・ひとことを直す）
const SAMPLE_REV:= 2
const MOCK_PATH:= "res://data/ui2/bet_mock.json"
const ORIGIN_SCREEN_PATH:= "res://data/ui2/origin_screen.json"
# ふさわしくない言葉（今は簡単な一覧で伏せ字にする）
const BANNED:= ["死ね", "殺す", "バカ", "ばか", "クソ", "くそ", "fuck", "shit", "kill yourself"]
const TEAM_NAMES:= ["灰色の狼", "鉄槌の兄弟", "緑の大口", "錆びた鍋", "夜明けの梟", "泥と麦", "赤い外套", "三本の槍", "古い樽", "風見の鶏"]

static var data:= {}
# 戦闘のあとに受付嬢が言う台詞（賭け試合の画面を開いたときに出す）
static var last_line:= ""


static func cfg(key: String, fallback: Variant = null) -> Variant:
	return Admin.cfg("bet." + key, fallback)


static func mock() -> Dictionary:
	return Admin.json(MOCK_PATH)


static func fresh() -> Dictionary:
	return {
		"profile": { "emblem": 0, "owner": L.t("ui2.bet.default_owner"), "hitokoto": L.t("ui2.bet.default_hitokoto") },
		"teams": {}, "wallet": int(cfg("start_gold", 420)), "best": 0, "tavern_upgrades": 0, "run": {}, "made": 0,
		# 傭兵の勧誘・待機所・酒場の改修（RecruitData）
		"vault_lv": 1, "room_lv": 1, "recruits": [], "recruit_count": 0, "lotte_day": {}, "recruit_seen": [], "upgrade_seen": false,
	}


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
	_clear_beta_entries()
	# 消した仮の団（data/ui2/mock_teams から外した団）を取り込んでいたら、自分の団からも外す
	var made_all: Dictionary = data.get("made_teams", {})
	for id in made_all.keys():
		var sample_id:= String(made_all[id].get("sample", ""))
		if String(id).begins_with("km") and sample_id.begins_with("m") and MockTeams.find(sample_id).is_empty():
			made_all.erase(id)
			data.get("teams", {}).erase(id)
	# 写した団の中身（備品・ひとこと）を直したら、取り込み済みの団も新しい中身にする
	for id in made_all.keys():
		var made_one: Dictionary = made_all[id]
		var sample_id:= String(made_one.get("sample", ""))
		if sample_id == "" or int(made_one.get("sample_rev", 0)) >= SAMPLE_REV:
			continue
		var source:= _spare_team(sample_id)
		if source.is_empty():
			continue
		made_one["supplies"] = Array(source.get("supplies", source.get("relics", []))).duplicate()
		made_one["origin"] = source.get("origin", made_one.get("origin", "survivors"))
		made_one["difficulty"] = int(source.get("difficulty", made_one.get("difficulty", 0)))
		made_one["sample_rev"] = SAMPLE_REV
		var state: Dictionary = data.get("teams", {}).get(id, {})
		state["hitokoto"] = source.get("hitokoto", state.get("hitokoto", ""))
		state["owner"] = source.get("owner", state.get("owner", ""))
		data["teams"][id] = state
	# 前に作った試し用の団にも、試しの備品を足す（1度だけ）
	for id in data.get("made_teams", {}):
		var made_one: Dictionary = data["made_teams"][id]
		if String(id).begins_with("m") and not made_one.get("test_supplies", false):
			_add_test_supplies(made_one, String(id))


static func save() -> void:
	var file:= FileAccess.open(PATH, FileAccess.WRITE)
	if file != null:
		file.store_var(data)


static func reset() -> void:
	data = fresh()
	save()


# T2.0（正式版）から：ベータ版で闘技場に出た団も、正式版ではまた出られる（1回だけ、最初の読み込みで出場の印を消す）
static func _clear_beta_entries() -> void:
	if not Transfer.is_v2() or bool(data.get("v2_entries_cleared", false)):
		return
	for id in data.get("teams", {}):
		var state = data["teams"][id]
		if state is Dictionary and state.get("entered", false):
			state["entered"] = false
			state["entered_beta"] = true
	data["used_prints"] = []
	data["v2_entries_cleared"] = true
	save()


# ---------------------------------------------------------------- 酒場の見た目の段階

static func tavern_upgrades() -> int:
	ensure()
	return int(data.get("tavern_upgrades", 0))


static func add_tavern_upgrades(n: int) -> void:
	ensure()
	data["tavern_upgrades"] = maxi(0, tavern_upgrades() + n)
	save()


# 酒場の格（Lv）。酒場の改修の画面で、お金を払って上げる（前のセーブは、改修の回数から決めた格を引き継ぐ）
static func tavern_lv() -> int:
	ensure()
	if not data.has("tavern_lv"):
		var from_count:= 1
		for level in Admin.cfg("tavern.levels", []):
			if tavern_upgrades() >= int(level.get("need_upgrades", 0)):
				from_count = int(level.get("lv", 1))
		data["tavern_lv"] = from_count
	return int(data["tavern_lv"])


static func set_tavern_lv(n: int) -> void:
	ensure()
	data["tavern_lv"] = clampi(n, 1, tavern_max_lv())
	save()


# 今上げられるいちばん上の格（ベータ版は tavern_upgrade.beta_max_lv まで）
static func tavern_max_lv() -> int:
	var top:= 1
	for level in Admin.cfg("tavern.levels", []):
		top = maxi(top, int(level.get("lv", 1)))
	return mini(top, int(Admin.cfg("tavern_upgrade.beta_max_lv", 3)))


static func tavern_level_info(at: int) -> Dictionary:
	for level in Admin.cfg("tavern.levels", []):
		if int(level.get("lv", 0)) == at:
			return level
	return {}


static func tavern_level() -> Dictionary:
	var info:= tavern_level_info(tavern_lv())
	return info if not info.is_empty() else { "lv": 1, "name": "", "need_upgrades": 0 }


# ---------------------------------------------------------------- 団長のプロフィール

static func profile() -> Dictionary:
	ensure()
	return data["profile"]


# 団の名前を変える（賭け試合に出たことのない団だけ）。変えられたら true
const TEAM_NAME_MAX:= 12


static func rename_team(id: String, name: String) -> bool:
	ensure()
	var state: Dictionary = data["teams"].get(id, {})
	if state.get("entered", false):
		return false
	var cleaned:= clean(name, TEAM_NAME_MAX)
	if cleaned == "":
		return false
	state["name"] = cleaned
	data["teams"][id] = state
	save()
	return true


static func set_profile(emblem: int, owner: String, hitokoto: String, crest: Dictionary = {}) -> void:
	ensure()
	data["profile"] = { "emblem": emblem, "owner": clean(owner, int(cfg("profile.owner_name_max", 10))),
		"hitokoto": clean(hitokoto, int(cfg("profile.hitokoto_max", 16))) }
	if not crest.is_empty():
		data["profile"]["crest"] = Crest.normalized(crest)
	data["profile_set"] = true
	save()


# 団長名・紋章・ひとことを、一度でも決めたか（前の版で団長名を変えていた人も、決めたことにする）
static func profile_set() -> bool:
	ensure()
	# スタートで名前だけ付けた人には、闘技場で紋章とひとことを決めてもらう
	return bool(data.get("profile_set", false)) or (not data.get("owner_named", false) and String(profile().get("owner", "")) != L.t("ui2.bet.default_owner"))


# 団長の名前を、自分で付けたか
static func owner_named() -> bool:
	ensure()
	return bool(data.get("owner_named", false)) or profile_set()


# 団長の名前だけを変える（紋章とひとことはそのまま）。自分の団に書いてある名前も合わせる
static func set_owner(owner: String) -> void:
	ensure()
	var was:= String(data["profile"].get("owner", ""))
	var now:= clean(owner, int(cfg("profile.owner_name_max", 10)))
	if now == "":
		return
	if not profile_set():
		data["owner_named"] = true
	data["profile"]["owner"] = now
	for id in data.get("teams", {}):
		var state: Dictionary = data["teams"][id]
		if String(state.get("owner", "")) == was:
			state["owner"] = now
	save()


static func emblem_color(index: int) -> Color:
	var colors: Array = cfg("profile.emblem_colors", ["#6b2a26"])
	return Color(String(colors[clampi(index, 0, colors.size() - 1)]))


# 長さをそろえ、ふさわしくない言葉を伏せ字にする
static func clean(text: String, limit: int) -> String:
	var out:= text.strip_edges().replace("\n", " ").left(limit)
	for word in BANNED:
		var at:= out.to_lower().find(word.to_lower())
		while at >= 0:
			out = out.substr(0, at) + L.t("ui2.bet.masked").repeat(word.length()) + out.substr(at + word.length())
			at = out.to_lower().find(word.to_lower())
	return out


# ---------------------------------------------------------------- 遠征を終えた団

# 出せる団の一覧（新しい順）。遠征の記録から作り、出場済みかどうかなどは data["teams"] に持つ。
static func teams() -> Array:
	ensure()
	Records._ensure_loaded()
	var list: Array = []
	var index:= 0
	for summary in Records.data.get("history", []):
		if not (summary is Dictionary) or (summary as Dictionary).get("survivors", []).is_empty():
			continue
		# クイックモードの団は、闘技場（賭け試合・友人戦）に出せない
		if summary.get("quick", false):
			continue
		var id:= team_id(summary)
		# 自分の団になれるのは、3枚目のラスボスまでたどり着いた団だけ（前に出場した団は残す）
		if not reached_final(summary) and not data["teams"].has(id):
			continue
		list.append(_team_view(id, summary, index))
		index += 1
	for id in data.get("made_teams", {}):
		list.append(_team_view(id, data["made_teams"][id], index))
		index += 1
	return list


# 3枚目の地図のラスボスまで行ったか（倒した・ラスボス戦で倒れた）
static func reached_final(summary: Dictionary) -> bool:
	if summary.get("cleared", false) or summary.get("serpent") is Dictionary:
		return true
	var at: Variant = summary.get("place_at", {})
	if not at is Dictionary or (at as Dictionary).is_empty():
		return false
	return int(at.get("act", 0)) >= 2 and int(at.get("row", -1)) >= int(at.get("rows", 99)) - 1


static func team_id(summary: Dictionary) -> String:
	var names: Array = summary.get("survivors", []).map(func(one): return String(one.get("name", "")))
	return "t%d" % hash([summary.get("origin", ""), summary.get("difficulty", 0), summary.get("ended", {}), summary.get("play_seconds", 0), names])


static func _team_view(id: String, summary: Dictionary, index: int) -> Dictionary:
	var state: Dictionary = data["teams"].get(id, {})
	var name: String = state.get("name", TEAM_NAMES[absi(hash(id)) % TEAM_NAMES.size()])
	# 試合に持っていけるのは備品だけ（遺物は強すぎるので持っていけない）。"relics" という名前のまま、中身は備品
	# 4枚目の地図まで行った団は、4枚目を終えたときの顔ぶれ・備品（記録が無い古い団は3枚目の終わりのまま）
	var late: Dictionary = summary.get("serpent") if summary.get("serpent") is Dictionary else {}
	var members: Array = late.get("survivors", summary.get("survivors", []))
	var supplies: Array = late.get("supplies", summary.get("supplies", []))
	var relics: Array = []
	for id_supply in supplies:
		if is_match_supply(String(id_supply)) and id_supply not in relics:
			relics.append(id_supply)
	var date: Dictionary = summary.get("date", summary.get("ended", {}))
	return {
		"id": id, "name": name, "origin": String(summary.get("origin", "survivors")), "difficulty": int(summary.get("difficulty", 0)),
		"members": members, "relics": relics, "supplies": supplies.duplicate(), "cleared": summary.get("cleared", false),
		"stats": { "kills": _kills(summary), "gold": int(summary.get("gold", 0)), "fallen": summary.get("fallen", []).size(), "date": date },
		"entered": state.get("entered", false), "result": state.get("result", {}),
		"owner": state.get("owner", ""), "hitokoto": state.get("hitokoto", ""), "emblem": int(state.get("emblem", -1)),
		"order": index,
	}


# 試合に持っていける備品か（呪い・遺物・出自だけの品・催しの品は持っていけない）
static func is_match_supply(id: String) -> bool:
	if not Supplies.SUPPLIES.has(id) or Supplies.is_curse(id) or id in Supplies.OLD_RELICS:
		return false
	# 持っていけないのは遺物（赤い、とても強い備品）だけ。催し・塚・決闘・出自・組合の品も持っていける（呪いは持っていかない）
	return String(Supplies.SUPPLIES[id].get("rarity", "")) != Supplies.OLD


# 相手の団が持ってくる備品を、適当に3つ選ぶ（同じ団ならいつも同じ3つ）。
# 団の持っていた備品から選び、足りなければ備品全体から足す。遺物は選ばない。
# 必ず持っていく備品（仕込みを2枚付けられる備品など）。持っているなら、試合に出す3つに必ず入れる
static func forced_relic(id: String) -> bool:
	return int(Supplies.SUPPLIES.get(id, {}).get("double_fit", 0)) > 0


# 選んだ備品に、必ず持っていく物を入れる（足りなければ、最後の1つと入れ替える）
static func with_forced(picked: Array, own: Array, count: int = 3) -> Array:
	var result: Array = picked.duplicate()
	for id in own:
		var text:= String(id)
		if forced_relic(text) and is_match_supply(text) and text not in result:
			if result.size() >= count:
				var drop_at:= -1
				for i in range(result.size() - 1, -1, -1):
					if not forced_relic(String(result[i])):
						drop_at = i
						break
				if drop_at < 0:
					continue
				result.remove_at(drop_at)
			result.insert(0, text)
	return result


static func pick_relics(key: String, own: Array, count: int = 3) -> Array:
	var pool: Array = []
	for id in own:
		var text:= String(id)
		if is_match_supply(text) and text not in pool:
			pool.append(text)
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash(key)
	# 必ず持っていく物を先に入れる
	var picked: Array = pool.filter(func(one): return forced_relic(String(one))).slice(0, count)
	pool = pool.filter(func(one): return one not in picked)
	while picked.size() < count and not pool.is_empty():
		picked.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	if picked.size() < count:
		var rest: Array = Supplies.SUPPLIES.keys().filter(func(id): return is_match_supply(String(id)) and String(id) not in picked)
		rest.sort()
		while picked.size() < count and not rest.is_empty():
			picked.append(rest.pop_at(rng.randi_range(0, rest.size() - 1)))
	return picked


static func _kills(summary: Dictionary) -> int:
	var stats: Variant = summary.get("stats", {})
	if stats is Dictionary and (stats as Dictionary).get("kills") is Dictionary:
		var total:= 0
		for value in (stats["kills"] as Dictionary).values():
			total += int(value) if (value is int or value is float) else 0
		if total > 0:
			return total
	return int(summary.get("squares", 0))


static func team(id: String) -> Dictionary:
	for one in teams():
		if one["id"] == id:
			return one
	return {}


# 傭兵の情報（記録の pack）から Merc を作り直す
static func merc_of(member: Dictionary) -> Merc:
	var pack: Dictionary = member.get("pack", {})
	if pack.is_empty() or not pack.has("type_id"):
		var merc:= Merc.new(String(member.get("type_id", "peasant")), String(member.get("name", "")))
		return merc
	var made:= SaveGame.unpack_merc(pack.duplicate(true))
	# 仮の団・手で写した団（遠征の記録ではない団）は仕込みの記録が無いので、★に見合う仕込みを付ける
	if not member.has("survived") and not member.get("fit_fixed", false):
		auto_fit(made)
	return made


# ★に見合う数の仕込み（★3で1つ、★4で2つ、★5で3つ）を、コストの高い札から付ける。
# 名前と職を種にした乱数なので、同じ傭兵にはいつも同じ仕込みが付く
static func auto_fit(merc: Merc) -> void:
	if merc == null or not merc.fittings.is_empty():
		return
	var count:= clampi(int(merc.tier) - 2, 0, 3)
	if count <= 0:
		return
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash(["fit", merc.type_id, merc.display_name])
	var pool: Array = Fittings.FITTINGS.keys().filter(func(id): return Fittings.circulates(id) and Fittings.grade_of(id) in [Fittings.COMMON, Fittings.GOOD, Fittings.FINE] and id != "keepsake_cord")
	pool.sort()
	var paths: Array = merc.cards.keys().filter(func(path): return ResourceLoader.exists(String(path)))
	paths.sort_custom(func(a, b):
		var ca: int = (load(String(a)) as CardData).cost
		var cb: int = (load(String(b)) as CardData).cost
		return ca > cb if ca != cb else String(a) < String(b))
	for path in paths:
		if count <= 0:
			break
		var card:= load(String(path)) as CardData
		if card == null or card.unplayable:
			continue
		var order: Array = pool.duplicate()
		for i in range(order.size() - 1, 0, -1):
			var j:= rng.randi_range(0, i)
			var held = order[i]
			order[i] = order[j]
			order[j] = held
		for id in order:
			if Fittings.blocked_reason(id, card) == "" and Fittings.merc_blocked_reason(id, merc) == "":
				merc.fittings[Fittings.key_of(String(path))] = id
				count -= 1
				break


# 管理者用：試し用の団を作る（遠征の記録がまだ無いときのため）
# 手で写した団（SampleTeams：おねがいドラゴン・チームゴスヴィン・狂戦士タカヤ）を、押すたびにこの順で1つずつ自分の団にする
static func make_test_team() -> void:
	ensure()
	var samples: Array = SampleTeams.list()
	var made_count:= int(data.get("made", 0))
	var sample: Dictionary = samples[made_count % samples.size()]
	var made: Dictionary = data.get("made_teams", {})
	var id:= "m%d" % made_count
	var supplies: Array = sample.get("relics", []).duplicate()
	made[id] = { "origin": sample.get("origin", "survivors"), "difficulty": int(sample.get("difficulty", 0)), "survivors": sample.get("members", []).duplicate(true),
		"supplies": supplies, "gold": 300, "fallen": [], "ended": Records.today(), "squares": 40 + randi() % 120, "cleared": true, "sample": sample.get("id", "") }
	_add_test_supplies(made[id], id)
	data["made_teams"] = made
	# 団の名前・団長名・ひとことも、写した団のものにする
	var state: Dictionary = data["teams"].get(id, {})
	state["name"] = sample.get("name", "")
	state["owner"] = sample.get("owner", "")
	state["hitokoto"] = sample.get("hitokoto", "")
	data["teams"][id] = state
	data["made"] = made_count + 1
	save()


# 試し用の団の備品に、試合に持っていける備品を 10 個ほど足す（団ごとの乱数。同じ団ならいつも同じ）
const TEST_SUPPLY_COUNT:= 10


static func _add_test_supplies(made_one: Dictionary, id: String) -> void:
	var have: Array = Array(made_one.get("supplies", [])).duplicate()
	var pool: Array = Supplies.SUPPLIES.keys().filter(func(one): return is_match_supply(String(one)) and one not in have)
	pool.sort()
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash("test_supplies_" + id)
	for i in TEST_SUPPLY_COUNT:
		if pool.is_empty():
			break
		have.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	made_one["supplies"] = have
	made_one["test_supplies"] = true


# 仮の傭兵団（data/ui2/mock_teams の団と、手で写した団）を、自分が試合に出せる団に加える。
# 加えた団の id を返す（もう加えてあれば、その id）
static func adopt_team(view: Dictionary) -> String:
	ensure()
	var id:= "k" + String(view.get("id", ""))
	var made: Dictionary = data.get("made_teams", {})
	if not made.has(id):
		made[id] = { "origin": view.get("origin", "survivors"), "difficulty": int(view.get("difficulty", 0)), "survivors": view.get("members", []).duplicate(true),
			"supplies": Array(view.get("supplies", view.get("relics", []))).duplicate(), "sample_rev": SAMPLE_REV, "gold": 0, "fallen": [], "ended": Records.today(), "squares": 0, "cleared": true, "sample": view.get("id", "") }
		data["made_teams"] = made
		var state: Dictionary = data["teams"].get(id, {})
		state["name"] = view.get("name", "")
		state["owner"] = view.get("owner", "")
		state["hitokoto"] = view.get("hitokoto", "")
		data["teams"][id] = state
		save()
	return id


static func _spare_team(sample_id: String) -> Dictionary:
	for view in spare_teams():
		if String(view.get("id", "")) == sample_id:
			return view
	return {}


# 選べる仮の傭兵団の一覧
static func spare_teams() -> Array:
	return MockTeams.all() + SampleTeams.list()


static func _type_of_portrait(portrait: String) -> String:
	for type_id in UI2.PORTRAIT_OF:
		if UI2.PORTRAIT_OF[type_id] == portrait:
			return type_id
	return { "k_footman": "footman", "k_spearman": "militia", "k_archer": "ranger", "goblin_s": "shieldbearer", "goblin_p": "militia",
		"goblin_b": "ranger", "orc": "footman", "skel_s": "shieldbearer", "skel_p": "militia", "necro": "watchman", "singer": "hunter",
		"heretic": "watchman", "cursed": "footman" }.get(portrait, "peasant")


# ---------------------------------------------------------------- 挑戦（12戦）

static func wallet() -> int:
	ensure()
	if Dev.active():
		return Run.DEV_GOLD
	return int(data.get("wallet", 0))


static func run() -> Dictionary:
	ensure()
	return data.get("run", {})


static func in_run() -> bool:
	return not run().is_empty()


static func can_enter(team_view: Dictionary) -> String:
	if team_view.is_empty():
		return "none"
	# ベータ版は、一度挑んだ団でも何度でも挑める
	if team_view.get("entered", false) and cfg("one_entry_per_team", true) and not Net.is_beta():
		return "used"
	# 全く同じ顔ぶれ（傭兵・カード・装備・仕込み）と備品の団は、2回は挑めない（写しや引き継ぎで増やしても同じ）
	if fingerprint(team_view) in Array(data.get("used_prints", [])):
		return "same"
	# 一度 12勝した日は、その日はもう挑めない
	if String(data.get("twelve_day", "")) == Time.get_date_string_from_system():
		return "today_done"
	if wallet() < int(cfg("entry_fee", 100)):
		return "gold"
	return ""


# 団の中身の指紋：名前や順番ではなく、傭兵ごとの中身（職・★・カード・装備・仕込み）と備品で決める
static func fingerprint(team_view: Dictionary) -> String:
	var members: Array = []
	for member in team_view.get("members", []):
		var one: Dictionary = (member as Dictionary).duplicate(true) if member is Dictionary else {}
		for skip in ["name", "hp", "lost", "armor", "id", "n", "merit", "epithet", "epithets", "kills", "deeds"]:
			one.erase(skip)
		members.append(var_to_str(one))
	members.sort()
	var supplies: Array = (Array(team_view.get("relics", [])) + Array(team_view.get("supplies", []))).map(func(id): return str(id))
	supplies.sort()
	return str(hash(var_to_str([members, supplies])))


# 参加する。参加料を払い、団長名とひとことをその団に残す。
static func enter(team_view: Dictionary, relics: Array) -> bool:
	if can_enter(team_view) != "":
		return false
	data["wallet"] = wallet() - int(cfg("entry_fee", 100))
	var prints: Array = Array(data.get("used_prints", []))
	prints.append(fingerprint(team_view))
	data["used_prints"] = prints
	var prof:= profile()
	var net_id:= String(data["teams"].get(team_view["id"], {}).get("net_id", ""))
	data["teams"][team_view["id"]] = { "net_id": net_id, "entered": true, "name": team_view["name"], "owner": prof["owner"], "hitokoto": prof["hitokoto"],
		"emblem": prof["emblem"], "result": {} }
	relics = with_forced(relics, Array(team_view.get("relics", [])) + Array(team_view.get("supplies", [])), int(cfg("relic_max", 3)))
	data["run"] = { "team": team_view["id"], "relics": relics.slice(0, int(cfg("relic_max", 3))), "results": [], "earned": 0,
		"boons": [], "phase": "opponent", "offer_seed": randi(), "chosen": 1, "hp": {} }
	save()
	# サーバーを使うときは、相手の候補を取り寄せ、挑戦を知らせて種をもらう（待たずに進む。だめなら今までどおり）
	if Net.enabled():
		_net_enter.bind(team_view).call_deferred()
	return true


static func _net_enter(team_view: Dictionary) -> void:
	await Net.refresh_pool(Net.power_of(team_view))
	# 賭け試合に出た団は、自動で掲示板に貼る（ほかの人の相手に出る。稼ぎの順に強い相手として出る）
	var local_id:= String(team_view.get("id", ""))
	var state: Dictionary = data["teams"].get(local_id, {})
	if String(state.get("net_id", "")) == "" and not team_view.get("mock", false) and not data.get("made_teams", {}).has(local_id):
		var code:= FriendData.team_code(team_view, Array(run().get("relics", [])))
		var posted:= await Net.upload_team(code)
		if posted["ok"] and posted["id"] != "":
			state["net_id"] = posted["id"]
			data["teams"][local_id] = state
			save()
	var sent:= team_view.duplicate()
	if String(state.get("net_id", "")) != "":
		sent["id"] = state["net_id"]
	var started:= await Net.bet_start(sent, profile())
	if started["ok"] and int(started.get("challenger_no", 0)) > 0 and not data.has("challenger_no"):
		data["challenger_no"] = int(started["challenger_no"])
		save()
	if started["ok"] and in_run() and String(run().get("team", "")) == local_id:
		run()["net"] = { "run_id": started["run_id"], "seed": started["seed"] }
		save()


static func wins() -> int:
	return run().get("results", []).filter(func(r): return r).size()


static func losses() -> int:
	return run().get("results", []).filter(func(r): return not r).size()


static func finished() -> bool:
	return wins() >= int(cfg("win_cap", 12)) or losses() >= int(cfg("loss_cap", 3))


# 次の相手の候補（自分に近い2団）。張り紙の配当は、この試合に勝ったときの額（payout）で、相手によらず同じ。


static func opponents() -> Array:
	var all: Array = mock_offers()
	var shown: Array = []
	var top:= -1
	var low:= -1
	for one in all:
		var e:= int((one as Dictionary).get("earned", 0))
		top = e if top < 0 else maxi(top, e)
		low = e if low < 0 else mini(low, e)
	for one in all:
		var opp: Dictionary = (one as Dictionary).duplicate(true)
		var pay:= payout("even", wins() + 1)
		# 順位が上の団（稼いだ額が多いほう）は、配当を少しだけ高く（bet.payout.higher_rank_mult）
		if top > low and int(opp.get("earned", 0)) == top:
			pay = _rounded(pay * float(cfg("payout.higher_rank_mult", 1.2)))
		opp["pay"] = BetBoons.pay_with_boons(pay)
		# NPC の団は印を付け、難易度ボーナスを何試合目かで決める
		if is_npc_name(String(opp.get("team", "")), String(opp.get("owner", ""))):
			opp["npc"] = true
			opp["difficulty"] = npc_difficulty(run().get("results", []).size() + 1, String(opp.get("mock_id", "")))
			if run().get("results", []).size() < NPC_EARLY_FIGHTS:
				var weak:= offer_team(String(opp.get("mock_id", "")))
				if not weak.is_empty():
					opp["members"] = weak.get("members", []).map(func(m): return String(m.get("type_id", "")))
		shown.append(opp)
	return shown


# 相手の格（配当の倍率にも使う）：相手の稼いだ額と、自分の今回の稼ぎを比べる。
# 差が「幅」（bet.rank_band：自分の稼ぎの rank_band_percent%、少なくとも rank_band_min 金）以上なら格上／格下、
# 幅の 1/3 を超えればやや格上／やや格下、それより近ければ同格
static func rank_against(mine: int, theirs: int) -> String:
	var band:= maxf(float(cfg("rank_band_min", 100)), mine * float(cfg("rank_band_percent", 30)) / 100.0)
	var diff:= float(theirs - mine)
	if diff <= -band:
		return "weak"
	if diff < -band / 3.0:
		return "slightly_weak"
	if diff <= band / 3.0:
		return "even"
	if diff < band:
		return "slightly_strong"
	return "strong"


static func earned_now() -> int:
	return int(run().get("earned", 0))


# 相手の候補：仮の対戦相手（MockTeams）から、自分の稼ぎに近い2団。勝ち数と試合の数を種にする。
# 王者の盾は候補に出さない（ランキング1位の仮想の相手）。
static func mock_offers() -> Array:
	var online:= _net_offers()
	if not online.is_empty():
		return online
	var teams: Array = MockTeams.all().filter(func(view): return not view.get("champion", false))
	if teams.is_empty():
		return mock().get("opponents", [])
	var offers: Array = []
	for view in _nearest(teams, "mock"):
		offers.append(_offer_of(view, false))
	return offers


# サーバーから取り寄せた相手の候補から、自分の稼ぎに近い2団（2団そろわなければ空：仮の相手に戻る）
static func _net_offers() -> Array:
	if not Net.enabled():
		return []
	# 手元の NPC も候補に入れる（正式版のサーバーには NPC がいないので、遊ぶ人が少ないうちは NPC と当たる。
	# 遊ぶ人が 1人増えるごとに、NPC を 1つずつ減らす）
	var pool: Array = Net.pool_teams()
	var have: Dictionary = {}
	for view in pool:
		have[String(view.get("name", ""))] = true
	for view in MockTeams.all():
		if not view.get("champion", false) and not have.has(String(view.get("name", ""))):
			pool.append(view)
	var teams:= _thin_dummies(pool)
	if teams.size() < 2:
		return []
	var offers: Array = []
	for view in _nearest(teams, "net"):
		offers.append(_offer_of(view, true))
	return offers


# 仮の対戦相手（NPC）か：サーバーに種まきした仮のAIの団と、手元の見本の団（名前で見分ける）
static var _npc_names:= {}


# 見本の団は、遊ぶ人も自分の団として選べる（名前は同じ）。団長の名前まで同じときだけ NPC とみなす
static func is_npc_name(team_name: String, owner: String = "") -> bool:
	if _npc_names.is_empty():
		for view in MockTeams.all() + SampleTeams.list():
			_npc_names[String(view.get("name", ""))] = String(view.get("owner", ""))
	if not _npc_names.has(team_name):
		return false
	return owner == "" or String(_npc_names[team_name]) == owner


# NPC の難易度ボーナス：何試合目かで決める（1〜3: 0、4〜6: 5〜10、7〜9: 10〜15、10〜12: 15〜20）
# NPCの難易度ボーナス（3試合ずつ）：1〜3戦目は0、4〜6戦目は0〜5、7〜9戦目は10〜15、10〜12戦目は15〜20
const NPC_HARDSHIP:= [[0, 0], [0, 5], [10, 15], [15, 20]]
# 1〜3戦目のNPCは★4の団にする
const NPC_EARLY_TIER:= 4
const NPC_EARLY_FIGHTS:= 3


# NPCの団を★tier までに下げた写し（札・道の効果・仕込みも★に見合う数まで減らす。持てない装備は外す）
static func weakened_team(view: Dictionary, tier: int) -> Dictionary:
	var copy:= view.duplicate(true)
	var members: Array = []
	for member in copy.get("members", []):
		var merc:= merc_of(member)
		if merc.tier > tier:
			_lower_tier(merc, tier)
			member["pack"] = SaveGame.pack_merc(merc)
			member["tier"] = merc.tier
			member["type_id"] = merc.type_id
			member["fit_fixed"] = true
		members.append(member)
	copy["members"] = members
	return copy


static func _lower_tier(merc: Merc, tier: int) -> void:
	var path_id:= merc.effective_path()
	var job:= Paths.job(path_id, merc.line(), tier)
	if job == "" or not MercTypes.TYPES.has(job):
		return
	merc._apply_type(job)
	merc.hp = merc.max_hp
	if merc.picked_cards.size() > Paths.cards_due(tier):
		merc.picked_cards = merc.picked_cards.slice(0, Paths.cards_due(tier))
	if merc.perks.size() > Paths.perks_due(tier):
		merc.perks = merc.perks.slice(0, Paths.perks_due(tier))
	if merc.technique != "" and tier < Techniques.FIRST_TIER:
		merc.technique = ""
	for slot in [Equipment.WEAPON, Equipment.ARMOR]:
		var gear:= merc.slot_item(slot)
		if gear != "" and not merc.can_wear(gear):
			merc.unequip(slot)
	merc.refresh_cards()
	# 仕込みは、外れた札に付いていた分だけ外す（残った札の仕込みはそのまま）
	var alive:= {}
	for card_path in merc.cards:
		alive[Fittings.key_of(String(card_path))] = true
	for key in merc.fittings.keys():
		if not alive.has(String(key).trim_suffix(Merc.SECOND_FITTING)):
			merc.fittings.erase(key)


static func npc_difficulty(fight_no: int, team_id: String) -> int:
	var band: Array = NPC_HARDSHIP[clampi((fight_no - 1) / 3, 0, NPC_HARDSHIP.size() - 1)]
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash([String(run().get("team", "")), team_id, fight_no, "npc"])
	return rng.randi_range(int(band[0]), int(band[1]))


# 仮の対戦相手（サーバーに種まきした仮のAIの団。名前で見分ける）は、遊ぶ人の団が増えるほど減らす。
# 取り寄せた候補のうち、遊ぶ人の団の数だけ仮の団を外す（遊ぶ人が仮の団より多くなれば、仮の団は出ない）
static func _thin_dummies(teams: Array) -> Array:
	var is_dummy:= func(view) -> bool: return is_npc_name(String(view.get("name", "")), String(view.get("owner", "")))
	var humans: Array = teams.filter(func(view): return not is_dummy.call(view))
	var dummies: Array = teams.filter(func(view): return is_dummy.call(view))
	# 遊ぶ人 1人（同じ団長の団はまとめて 1人と数える）につき、仮の団を 1つ減らす
	var players: Dictionary = {}
	for view in humans:
		var who:= String(view.get("owner", ""))
		players[who if who != "" else String(view.get("name", ""))] = true
	var keep:= maxi(dummies.size() - players.size(), 0)
	# 2団そろわないときだけ、足りない分を仮の団で埋める
	keep = maxi(keep, OFFER_COUNT - humans.size())
	keep = mini(keep, dummies.size())
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash([String(run().get("team", "")), "thin"])
	var order: Array = dummies.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var j:= rng.randi_range(0, i)
		var tmp = order[i]
		order[i] = order[j]
		order[j] = tmp
	return humans + order.slice(0, clampi(keep, 0, order.size()))


# 稼いだ額が自分に近い順に2団（同じくらいの近さなら種で並べ替える）。数が足りなければ同じ団を重ねない。
const OFFER_COUNT:= 2


static func _nearest(teams: Array, salt: String) -> Array:
	var mine:= earned_now()
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash([wins(), run().get("results", []).size(), String(run().get("team", "")), salt])
	var keyed: Array = []
	for view in teams:
		keyed.append({ "view": view, "gap": absi(int(view.get("earned", 0)) - mine), "tie": rng.randi() })
	keyed.sort_custom(func(x, y): return x["gap"] < y["gap"] or (x["gap"] == y["gap"] and x["tie"] < y["tie"]))
	var picked: Array = []
	for one in keyed.slice(0, OFFER_COUNT):
		picked.append(one["view"])
	return picked


static func _offer_of(view: Dictionary, net: bool) -> Dictionary:
	var offer:= { "team": view["name"], "owner": view["owner"], "hitokoto": view["hitokoto"], "strength": rank_against(earned_now(), int(view.get("earned", 0))),
		"earned": int(view.get("earned", 0)), "difficulty": view["difficulty"], "members": view["members"].map(func(m): return String(m["type_id"])), "mock_id": view["id"] }
	if net:
		offer["net"] = true
	return offer


# 相手の団（仮の相手か、サーバーから取り寄せた団）
static func offer_team(id: String) -> Dictionary:
	var view:= MockTeams.find(id)
	if view.is_empty():
		view = Net.find(id)
	# 挑戦の1〜3戦目に当たるNPCは★4の団（張り紙・団の詳細・試合のどれでも同じ）
	if not view.is_empty() and not run().is_empty() and run().get("results", []).size() < NPC_EARLY_FIGHTS \
			and is_npc_name(String(view.get("name", "")), String(view.get("owner", ""))):
		var key:= "%s:%d" % [id, NPC_EARLY_TIER]
		if not _weak_cache.has(key):
			_weak_cache[key] = weakened_team(view, NPC_EARLY_TIER)
		return _weak_cache[key]
	return view


static var _weak_cache:= {}


# n勝目に勝ったときの配当 ＝（base ＋ step×n）× 相手の強さの倍率。round_to 金単位で丸める。
static func payout(strength: String, win_number: int) -> int:
	var base:= float(cfg("payout.base", 30))
	var step:= float(cfg("payout.step", 10))
	var mult:= float(cfg("multipliers." + strength, cfg("payout.strength_mult." + strength, 1.0)))
	var unit:= maxi(int(cfg("payout.round_to", 5)), 1)
	var raw:= (base + step * win_number) * mult
	return int(roundf(raw / unit)) * unit


static func _rounded(raw: float) -> int:
	var unit:= maxi(int(cfg("payout.round_to", 5)), 1)
	return int(roundf(raw / unit)) * unit


# ---------------------------------------------------------------- 試合と試合のあいだ（HP・装甲の持ち越し）

# 傭兵 i の今の HP と装甲（まだ戦っていなければ満タン）。max_hp は HP 倍率をかけたあとの値。
static func member_state(i: int, max_hp: int, max_armor: int) -> Dictionary:
	var saved: Dictionary = run().get("hp", {}).get(i, {})
	var hp:= max_hp
	var armor:= max_armor
	if not saved.is_empty():
		if cfg("between_matches.carry_hp", true):
			hp = clampi(int(saved.get("hp", max_hp)), 0, max_hp)
		if cfg("between_matches.carry_armor", true):
			armor = clampi(int(saved.get("armor", max_armor)), 0, max_armor)
	return { "hp": hp, "armor": armor, "max_hp": max_hp, "max_armor": max_armor }


# 試合が終わったときの顔ぶれの HP と装甲を残す（list の順は団の顔ぶれの順）
static func store_party(list: Array) -> void:
	var saved:= {}
	for i in list.size():
		saved[i] = list[i]
	run()["hp"] = saved
	save()


# 試合のあとの回復。result は "win"・"loss"・"forfeit"。
# 回復の割合は bet.heal_on_win / heal_on_loss / heal_on_forfeit（最大値に対する割合）。最大値は超えない。
static func recover_between(result: String = "win") -> void:
	var state:= run()
	var saved: Dictionary = state.get("hp", {})
	var share:= float(cfg("heal_on_" + result, 0.0))
	# ごほうび「長めの休み」「古株の助言」：回復の上乗せ（降参は回復なしのまま）
	if result != "forfeit":
		share += int(state.get("recover_bonus", 0)) / 100.0
	for i in saved:
		var one: Dictionary = saved[i]
		var max_hp:= int(one.get("max_hp", 0))
		var max_armor:= int(one.get("max_armor", 0))
		var hp:= int(one.get("hp", max_hp))
		if share > 0.0 and (hp > 0 or cfg("between_matches.fallen_merc_returns", true)):
			one["hp"] = mini(hp + ceili(max_hp * share), max_hp)
		one["armor"] = mini(int(one.get("armor", max_armor)) + ceili(max_armor * share), max_armor)
	state["recovered"] = roundi(share * 100.0)
	save()


# 「＋25%」を一度だけ見せるための印を取る
static func take_recovered() -> int:
	var percent:= int(run().get("recovered", 0))
	run().erase("recovered")
	return percent


# ごほうびの候補（3つ）。3・6・9勝目は中強化か変化、ほかの勝ちは小強化か変化。
static func boon_offers() -> Array:
	var medium: bool = wins() in cfg("boon_medium_at_wins", [])
	var pool: Array = []
	for one in mock().get("boons", []):
		var kind:= String(one.get("kind", "small"))
		if kind == "change" or (kind == "medium") == medium:
			pool.append(one)
	# 仮のごほうびが足りないときは、同じ種類の形を少し変えて埋める
	var base: Array = pool.duplicate()
	while pool.size() < 3 and not base.is_empty():
		pool.append(base[pool.size() % base.size()])
	return pool.slice(0, 3)


static func boon_medium_now() -> bool:
	return wins() in cfg("boon_medium_at_wins", [])


# 試合の結果を記録する。勝てば配当をもらい、ごほうびを選ぶ番になる。
static func note_result(won: bool, pay: int) -> void:
	var state:= run()
	state["results"].append(won)
	state.erase("bonus")
	if won:
		# 12勝したら、別に twelve_win_bonus 金
		if wins() >= int(cfg("win_cap", 12)):
			data["twelve_day"] = Time.get_date_string_from_system()
			var bonus:= int(cfg("payout.twelve_win_bonus", 200))
			state["bonus"] = bonus
			pay += bonus
		state["earned"] = int(state.get("earned", 0)) + pay
		# 所持金は金庫の上限まで（あふれた分は入らない。ロッテが一度だけ言う）
		RecruitData.gain(pay)
		BetBoons.after_win()
	state["phase"] = "done" if finished() else ("boon" if won else "opponent")
	state["offer_seed"] = randi()
	save()


static func take_boon(boon: Dictionary) -> void:
	var state:= run()
	BetBoons.on_take(boon, team(String(state.get("team", ""))))
	state["boons"].append(boon)
	state["phase"] = "opponent"
	save()


# ごほうびを取らずに飛ばす：次の試合の配当が bet.skip_boon_pay_percent%（ふつう10%）増える
static func skip_boon() -> void:
	var state:= run()
	state["next_pay"] = int(state.get("next_pay", 0)) + int(cfg("skip_boon_pay_percent", 10))
	state["phase"] = "opponent"
	save()


# 挑戦を終える。結果を団に残し、自分の最高を更新する。
static func close_run() -> Dictionary:
	var state:= run()
	var result:= { "w": wins(), "l": losses(), "gold": int(state.get("earned", 0)) }
	# サーバーに結果を送る（種と手の記録も。待たずに進む）
	var net_run: Dictionary = state.get("net", {})
	if Net.enabled() and String(net_run.get("run_id", "")) != "":
		Net.bet_finish.bind(String(net_run["run_id"]), int(result["w"]), int(result["l"]), int(result["gold"]), not finished(), Array(state.get("net_moves", []))).call_deferred()
	if data["teams"].has(state.get("team", "")):
		data["teams"][state["team"]]["result"] = result
	data["best"] = maxi(int(data.get("best", 0)), result["gold"])
	# ロッテが話す「この前の賭け試合」（n は何回目の挑戦か）
	var last_n: int = int(Dictionary(data.get("last_bet", {})).get("n", 0)) + 1
	data["last_bet"] = { "team": String(team(String(state.get("team", ""))).get("name", "")), "w": result["w"], "l": result["l"], "gold": result["gold"], "n": last_n }
	data["run"] = {}
	save()
	return result


static func arena_stage(wins_now: int) -> Dictionary:
	for stage in cfg("arena_stages", []):
		if wins_now >= int(stage.get("wins_from", 0)) and wins_now <= int(stage.get("wins_to", 99)):
			return stage
	var stages: Array = cfg("arena_stages", [{ "bg": "arena_stage1" }])
	return stages[stages.size() - 1]


# その週の集計の始めと終わり（遊ぶ人の端末の時刻で「12/28 9:00」の形）。サーバーの週は月曜 0時（UTC）で変わる（server の weekKey）
static func week_span(week: String, now: int = int(Time.get_unix_time_from_system())) -> Array:
	var days: int = now / 86400
	# 1970年1月1日は木曜
	var monday: int = days - (days + 3) % 7 - (7 if week == "last_week" else 0)
	var shift: int = int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	return [monday, monday + 7].map(func(day):
		var at:= Time.get_datetime_dict_from_unix_time(day * 86400 + shift)
		return "%d/%d %d:%02d" % [at["month"], at["day"], at["hour"], at["minute"]])


static func ranking(week: String) -> Array:
	# サーバーを使うときは、取り寄せたランキング（取り寄せる前・失敗したときは仮のもの）
	if Net.enabled() and Net.ranking_cache.has(week):
		return Array(Net.ranking_cache[week]).duplicate(true)
	var rows: Array = mock().get("ranking", []).duplicate(true)
	if week == "last_week":
		rows.reverse()
		for i in rows.size():
			rows[i][0] = i + 1
	return rows
