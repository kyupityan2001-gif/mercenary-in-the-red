class_name Daily
extends RefCounted
# デイリーチャレンジ：毎日1つ、全員が同じシード・同じ団で出る通常の長さの遠征。その日だけの特殊ルールが 1〜3個付く。
# - 遊んでいるあいだの印は Run.daily（空ならデイリーではない）。途中セーブに入る。
# - セーブ・戦闘のシード・手の記録・団の記録は別のファイル（enter / leave）。酒場とタイトルに戻ったら必ず元へ戻す。
# - 今日の分の進み具合（番号・シード・成果・送ったか）は STATE_PATH。
# - 数字は ui_config.json の "daily"。

const Battle:= preload("res://scripts/battle.gd")
const STATE_PATH:= "user://daily_state.dat"
const PATHS:= {
	"save": "user://daily_savegame.dat",
	"seed": "user://daily_battle_seed.dat",
	"moves": "user://daily_battle_moves.dat",
	"records": "user://daily_records.dat",
}
const ORIGIN_IDS:= ["survivors", "militia", "archers", "lone_wolf", "thieves", "miners"]

# 特殊ルールと種類。種類が 1つでも同じものは、同じ日に出ない（並び順は変えない。変えると同じシードで別のルールになる）
const RULES:= [
	["stagger", ["line"]], ["reversed", ["line"]], ["free_swap", ["line"]],
	["drowsy", ["turn"]], ["use_up", ["turn"]],
	["hot_blood", ["power"]], ["poison_bog", ["power"]], ["mourning", ["power"]], ["last_stand", ["power", "hp"]],
	["deep_drink", ["hp"]], ["blood_pay", ["hp"]],
	["night_raid", ["foe"]], ["horde", ["foe"]], ["crowned", ["foe", "map", "gear"]],
	["heirloom", ["gear"]], ["loot_only", ["card", "gear"]],
	["face_down", ["card"]], ["foreign", ["card"]], ["twin", ["card", "growth"]],
	["early", ["growth"]], ["day_labor", ["growth", "party"]],
	["motley", ["party"]], ["named_tavern", ["party"]],
	["deep_red", ["gold"]], ["split", ["gold"]], ["haggle", ["gold"]],
	["shortcuts", ["map"]], ["one_road", ["map"]], ["fog", ["map"]], ["festival", ["map"]],
]


static func cfg(key: String, fallback: Variant) -> Variant:
	return Admin.cfg("daily." + key, fallback)


static func num(key: String, fallback: int) -> int:
	return int(cfg(key, fallback))


static func on() -> bool:
	return not Run.daily.is_empty()


static func rule(id: String) -> bool:
	return not Run.daily.is_empty() and id in Run.daily.get("rules", [])


static func rule_name(id: String) -> String:
	return L.t("daily.rule.%s.name" % id)


static func rule_text(id: String) -> String:
	return L.t("daily.rule.%s.text" % id)


# ---------------------------------------------------------------- その日の中身（シードから決まる）

static func rules_of(day_seed: int) -> Array:
	var rng:= RandomNumberGenerator.new()
	rng.seed = hash([day_seed, "rules"])
	var count:= rng.randi_range(1, 3)
	var pool: Array = RULES.duplicate()
	var picked: Array = []
	while picked.size() < count and not pool.is_empty():
		var one: Array = pool[rng.randi_range(0, pool.size() - 1)]
		picked.append(one[0])
		pool = pool.filter(func(other): return not other[1].any(func(kind): return kind in one[1]))
	return picked


static func origin_of(day_seed: int) -> String:
	if "motley" in rules_of(day_seed):
		return "survivors"
	return ORIGIN_IDS[absi(hash([day_seed, "origin"])) % ORIGIN_IDS.size()]


# ---------------------------------------------------------------- 記録とセーブを分ける

static var using:= false


static func enter() -> void:
	if using:
		return
	BetFight.use_expedition_paths()
	using = true
	var known: Dictionary = Guide.data().duplicate(true)
	SaveGame.path = PATHS["save"]
	BattleSeed.path = PATHS["seed"]
	BattleSeed.moves_path = PATHS["moves"]
	Records.path = PATHS["records"]
	Records.load_records()
	_share_guide(known)


# 酒場・タイトルに戻ったとき。ふつうの遠征のセーブと団の記録に戻す
static func leave() -> void:
	if not using:
		return
	if Run.play_clock_on:
		keep_clock(true)
	using = false
	Run.daily = {}
	var known: Dictionary = Guide.data().duplicate(true)
	Admin._use_paths(Admin.ADMIN_PATHS if Admin.on else Admin.NORMAL_PATHS)
	if _share_guide(known):
		Records.save_records()


# もう見た案内は、ふつうの遠征とデイリーのどちらで見ても、2度は出さない。増えたら true
static func _share_guide(known: Dictionary) -> bool:
	var notes:= Guide.data()
	var grew:= false
	# 「案内をもう一度見る」を後に押した方が正しい
	var resets:= int(known.get("resets", 0)) - int(notes.get("resets", 0))
	if resets < 0:
		return false
	if resets > 0:
		notes["seen"] = []
		notes["hints"] = []
		notes["resets"] = int(known["resets"])
		grew = true
	for key in ["seen", "hints"]:
		for id in known.get(key, []):
			if id not in notes[key]:
				notes[key].append(id)
				grew = true
	return grew


# 全員が同じ「全部開放ずみ」の記録から始める（普通の記録から写すのは、もう見た案内だけ）
static func _fresh_records() -> void:
	var known: Dictionary = Guide.data().duplicate(true)
	Records.data = Records.fresh()
	_share_guide(known)
	Records.unlock_everything()
	# 0 だと、はじめての人用の地図になる
	Records.data["runs"] = 1
	Records.save_records()


# ---------------------------------------------------------------- 今日の分の進み具合

static func state() -> Dictionary:
	var saved: Variant = Vault.read(STATE_PATH) if FileAccess.file_exists(STATE_PATH) else null
	return saved if saved is Dictionary else {}


static func save_state(value: Dictionary) -> void:
	Vault.write(STATE_PATH, value, 1)


# 途中のデイリーがあるか（始めた日の翌日の終わりまで続けられる）
static func can_continue() -> bool:
	var now:= state()
	return not now.is_empty() and not now.get("finished", false) and FileAccess.file_exists(PATHS["save"]) and String(now.get("day", "")) >= jst_day(-1)


static func jst_day(add: int = 0) -> String:
	return Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) + 9 * 3600 + add * 86400)


# ---------------------------------------------------------------- 始める・続ける

# 遠征を作る（画面は変えない。テストからも使う）
static func begin(info: Dictionary) -> void:
	var day_seed:= int(info.get("seed", 1))
	enter()
	_fresh_records()
	var rules: Array = info.get("rules", rules_of(day_seed))
	var origin_id: String = String(info.get("origin", origin_of(day_seed)))
	pending = { "day": String(info.get("day", "")), "seed": day_seed, "run_id": String(info.get("run_id", "")), "rules": rules,
		"saves": 0, "save_mark": 0, "log": [], "fights": 0, "hire": {} }
	Origins.picks = []
	Origins.named_picks = []
	Wager.pending = ""
	save_state({ "day": pending["day"], "seed": day_seed, "run_id": pending["run_id"], "origin": origin_id, "rules": rules, "finished": false, "sent": false })
	seed(day_seed)
	Battle.new_run(origin_id, num("difficulty", 0))


static func resume(tree: SceneTree) -> bool:
	enter()
	var phase:= SaveGame.load_game()
	var scene: String = { "camp": UI.CAMP_SCENE, "map": UI.MAP_SCENE, "event": UI.EVENT_SCENE, "battle": UI.BATTLE_SCENE }.get(phase, "")
	if scene == "":
		leave()
		return false
	restore_clock()
	Run.preview_event = false
	SceneSwap.go(tree, scene)
	return true


# 次の Battle.new_run が使う、その日の中身
static var pending:= {}


static func take_pending() -> Dictionary:
	var taken:= pending
	pending = {}
	return taken


# 遠征を作り終えたあと（最初の団と所持金に、その日のルールをかける）
static func after_new_run() -> void:
	if rule("deep_red"):
		Run.set_purse(-num("deep_red_debt", 150))
	if rule("one_road"):
		Run.set_purse(Run.gold + num("one_road_gold", 100))
	if rule("heirloom"):
		for merc in Battle.party:
			_give_heirloom(merc)
	if rule("shortcuts"):
		Run.shortcuts = maxi(Run.shortcuts, 1)


static func _give_heirloom(merc: Merc) -> void:
	var pool: Array = []
	for id in Equipment.ITEMS:
		var item: Dictionary = Equipment.ITEMS[id]
		if Grades.of_item(id) != Grades.RARE or item.get("unique", false) or not Equipment.circulates(id) or Equipment.line_closed(id):
			continue
		if merc.slot_item(item["slot"]) == "" and merc.can_equip(id):
			pool.append(id)
	if not pool.is_empty():
		merc.equip(pool.pick_random())


# 「寄せ集めの団」：★1の傭兵5人。同じ職は 2人まで
static func motley_party() -> Array[Merc]:
	var jobs: Array = Origins.PICK_JOBS + Origins.PICK_JOBS
	jobs.shuffle()
	var names: Array = MercTypes.NAMES.duplicate()
	names.shuffle()
	var party: Array[Merc] = []
	for i in num("motley_size", 5):
		var merc:= Merc.new(jobs[i], names[i])
		if Traits.enabled:
			merc.set_traits(Traits.roll_many())
		merc.set_background(Backgrounds.roll())
		merc.set_look(MercTypes.roll_look())
		party.append(merc)
	return party


# ---------------------------------------------------------------- 乱数をそろえる

static func _spot() -> Array:
	return [Run.act, Run.map_pos[0] if not Run.map_pos.is_empty() else -1, Run.map_pos[1] if Run.map_pos.size() > 1 else 0]


static func seed_of(what: String, more: Array = []) -> int:
	return hash([int(Run.daily.get("seed", 0)), what] + more)


static func reseed(what: String, more: Array = []) -> void:
	if on():
		seed(seed_of(what, more))


static func reseed_here(what: String) -> void:
	reseed(what, _spot())


# セーブのあと：そのマスで何回目のセーブか、から決める。中身が変わらないセーブ（読み直しただけ）は数えない
static func count_save(mark: int) -> void:
	var here:= str(_spot())
	if String(Run.daily.get("save_at", "")) != here:
		Run.daily["save_at"] = here
		Run.daily["saves"] = 0
		Run.daily["save_mark"] = 0
	if int(Run.daily["save_mark"]) == mark:
		return
	Run.daily["save_mark"] = mark
	Run.daily["saves"] = int(Run.daily["saves"]) + 1


static func reseed_after_save(phase: String) -> void:
	reseed("save", _spot() + [phase, int(Run.daily.get("saves", 0))])


# ---------------------------------------------------------------- 戦いのあと

static func note_battle() -> void:
	if not on():
		return
	Run.daily["fights"] = int(Run.daily.get("fights", 0)) + 1
	var log: Array = Run.daily.get("log", [])
	log.append(_spot() + [BattleSeed.moves.duplicate(true)])
	Run.daily["log"] = log


# 勝ったあとの、その日のルールの戦利品。結果の頁に出す行を返す
static func after_win(elites: int, boss: bool) -> PackedStringArray:
	var lines: PackedStringArray = []
	if rule("crowned") and elites > 0:
		_gain_gear(Grades.RARE, "crowned", lines)
	if rule("loot_only"):
		var supply:= Market._roll(Market.SUPPLY, Grades.FINE) if randi() % 2 == 0 else ""
		if supply != "":
			Supplies.gain(supply)
			lines.append(L.t("daily.gain", { "rule": rule_name("loot_only"), "name": Supplies.supply_name(supply) }))
		else:
			_gain_gear(Grades.FINE, "loot_only", lines)
	if rule("day_labor"):
		_day_labor(lines)
	return lines


static func _gain_gear(grade: String, id: String, lines: PackedStringArray) -> void:
	var gear:= Equipment.roll_graded(grade)
	if gear == "":
		return
	Run.stash.append(gear)
	lines.append(L.t("daily.gain", { "rule": rule_name(id), "name": Equipment.item_name(gear) }))


# 「日雇いの団」：5戦した傭兵は去り、新しい1人をただで雇える
static func _day_labor(lines: PackedStringArray) -> void:
	for merc: Merc in Battle.party.duplicate():
		if merc.is_dead() or merc.escort:
			continue
		merc.history["daily_fights"] = int(merc.history.get("daily_fights", 0)) + 1
		if int(merc.history["daily_fights"]) < num("day_labor_fights", 5):
			continue
		for id in merc.unequip_all():
			if id != "":
				Repair.stash_put(id, merc.last_wear if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR else 0)
		for key in merc.fittings:
			Run.fittings.append(merc.fittings[key])
		merc.fittings = {}
		Tally.note_left(merc)
		Battle.party.erase(merc)
		Run.eligible.erase(merc)
		lines.append(L.t("daily.left", { "name": MercTypes.shown_name(merc.display_name) }))
	var taken: Array = Battle.party.map(func(one): return one.display_name)
	var fresh:= MercTypes.make_recruit(taken, Tavern.base_tier(Run.act), "", false)
	if fresh != null:
		Run.daily["hire"] = SaveGame.pack_merc(fresh)


static func hire_offer() -> Merc:
	var packed: Dictionary = Run.daily.get("hire", {}) if on() else {}
	return SaveGame.unpack_merc(packed) if not packed.is_empty() else null


static func answer_hire(yes: bool) -> void:
	var merc:= hire_offer()
	Run.daily["hire"] = {}
	if merc == null or not yes:
		return
	merc.history["joined"] = WorldMap.story_where()
	Battle.party.append(merc)
	Tally.enroll([merc], false)


# 選んだカードのうち、裏向きで見せるもの（「伏せ札」）
static func hidden_choices(merc: Merc, options: Array) -> Array:
	if not rule("face_down") or options.size() <= 2:
		return []
	var rng:= RandomNumberGenerator.new()
	rng.seed = seed_of("face_down", [merc.display_name, options])
	var pool: Array = options.duplicate()
	var hidden: Array = []
	for i in mini(num("face_down_hidden", 2), pool.size() - 1):
		hidden.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return hidden


# 「よそ者の技」：カードの選択肢の1枚を、別の系統の道のカードにする
static func mix_foreign(merc: Merc, offer: Array) -> void:
	if not rule("foreign") or offer.is_empty():
		return
	var pool: Array = []
	for path_id in Paths.PATHS:
		if Paths.is_special(path_id) or String(Paths.PATHS[path_id]["line"]) == merc.line():
			continue
		for id in Paths.open_cards(path_id):
			if id not in pool and id not in offer and id not in merc.picked_cards and _anyone_can_use(id):
				pool.append(id)
	if not pool.is_empty():
		offer[0] = pool.pick_random()


# その系統の仕組み（攻城兵器・骸骨など）が無いと使えないカードは出さない
static func _anyone_can_use(id: String) -> bool:
	if id in Paths.SIEGE_ONLY_CARDS or not ResourceLoader.exists(Paths.card_path(id)):
		return false
	var card:= load(Paths.card_path(id)) as CardData
	return card != null and not card.siege_card() and card.soul_cost <= 0 and not card.bone_cost and not card.bone_wall and card.necro_trick == "" and card.kin_trick == "" \
		and not card.fence_up and card.axis != "works" and card.role != "link"


# 「言い値の市」：店の品1つずつに、半額か2倍。同じ町の同じ品は、出入りしても変わらない
static func haggled(price: int, kind: String, id: String) -> int:
	if not rule("haggle"):
		return price
	return maxi(price / 2, 1) if absi(seed_of("haggle", _spot() + [kind, id])) % 2 == 0 else price * 2


# ---------------------------------------------------------------- 終わり（決算）

static func facts_of(summary: Dictionary) -> Dictionary:
	var cleared:= bool(summary.get("cleared", false))
	return { "squares": int(summary.get("squares", 0)), "elites": int(summary.get("elites", 0)), "boss1": bool(summary.get("beat_mid", false)), "boss2": bool(summary.get("beat_second", false)),
		"cleared": cleared, "survivors": Array(summary.get("survivors", [])).size() if cleared else 0, "gold": int(summary.get("gold", 0)) if cleared else 0, "battles": int(Run.daily.get("fights", 0)), "play_seconds": int(summary.get("play_seconds", Run.play_seconds)) }


# 決算の内訳：[[名前, 額], …]（サーバーと同じ計算。順位に使うのはサーバーの額）
static func score_rows(facts: Dictionary) -> Array:
	var rows: Array = []
	var add:= func(key: String, count: int, amount: int) -> void:
		if amount != 0:
			rows.append([L.t("daily.score." + key, { "n": count }), amount])
	add.call("squares", int(facts["squares"]), int(facts["squares"]) * num("points.square", 10))
	add.call("elites", int(facts["elites"]), int(facts["elites"]) * num("points.elite", 30))
	add.call("boss1", 1, num("points.boss1", 100) if facts["boss1"] else 0)
	add.call("boss2", 1, num("points.boss2", 200) if facts["boss2"] else 0)
	add.call("boss3", 1, num("points.boss3", 400) if facts["cleared"] else 0)
	if facts["cleared"]:
		add.call("survivors", int(facts["survivors"]), int(facts["survivors"]) * num("points.survivor", 50))
		add.call("gold", 1, int(facts["gold"]))
		add.call("time", 1, early_bonus(int(facts.get("play_seconds", num("points.time_limit_seconds", 10800)))))
	return rows


# 早帰り：3時間より1分早いごとに 2、上限 240
static func early_bonus(seconds: int) -> int:
	return clampi(floori((num("points.time_limit_seconds", 10800) - seconds) / 60.0) * num("points.time_per_minute", 2), 0, num("points.time_max", 240))


# 時間の見せ方（1:52 = 1時間52分）
static func clock_text(seconds: int) -> String:
	return "%d:%02d" % [seconds / 3600, seconds / 60 % 60]


# 遊んだ時間の控え。途中セーブは戦闘の中では書かれないので、別に残して、途中でやめても巻き戻らないようにする
const CLOCK_PATH:= "user://daily_clock.dat"
static var _clock_kept:= 0.0


static func keep_clock(force: bool = false) -> void:
	if not on() or (not force and Run.play_seconds - _clock_kept < 5.0 and Run.play_seconds >= _clock_kept):
		return
	_clock_kept = Run.play_seconds
	Vault.write(CLOCK_PATH, { "at": [Run.daily.get("day", ""), Run.daily.get("seed", 0), Run.daily.get("run_id", "")], "seconds": Run.play_seconds })


static func restore_clock() -> void:
	var kept: Variant = Vault.read(CLOCK_PATH) if FileAccess.file_exists(CLOCK_PATH) else null
	if kept is Dictionary and kept.get("at") == [Run.daily.get("day", ""), Run.daily.get("seed", 0), Run.daily.get("run_id", "")]:
		Run.play_seconds = maxf(Run.play_seconds, float(kept.get("seconds", 0.0)))


static func total(rows: Array) -> int:
	return rows.reduce(func(sum, row): return sum + int(row[1]), 0)


# 遠征が終わったとき（Records.finish_run から）。普通の記録は動かさず、成果を残して順位に送る
static func finish(summary: Dictionary) -> void:
	var facts:= facts_of(summary)
	var now:= state()
	now["finished"] = true
	now["facts"] = facts
	now["score"] = total(score_rows(facts))
	now["log"] = Run.daily.get("log", [])
	# 開発者モードで遊んだ分は順位に送らない
	now["sent"] = Dev.active() or String(now.get("run_id", "")) == ""
	save_state(now)
	send.call_deferred()


static var sending:= false


# まだ送っていない成果を送る（終わったとき・酒場に戻ったとき・掲示板を開いたとき）
static func send() -> void:
	var now:= state()
	if sending or now.is_empty() or not now.get("finished", false) or now.get("sent", false):
		return
	sending = true
	var answer:= await Net.daily_finish(String(now["run_id"]), now.get("facts", {}), now.get("log", []))
	sending = false
	# つながらなかっただけなら、次の機会に送り直す。断られたもの（期限切れなど）は、もう送らない
	if not answer["ok"] and (int(answer["status"]) == 0 or int(answer["status"]) == 429 or int(answer["status"]) >= 500):
		return
	var after:= state()
	if String(after.get("run_id", "")) != String(now["run_id"]):
		return
	after["sent"] = true
	after.erase("log")
	save_state(after)
