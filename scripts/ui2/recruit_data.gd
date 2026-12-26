class_name RecruitData
extends RefCounted
# 傭兵の勧誘（ロッテの口利き・一杯おごる）、待機所、酒場の改修（金庫・待機所）の記録と計算。
# 記録は BetData.data（admin_bet.dat）に一緒に置く（引き継ぎコードでそのまま運べる）。数字は ui_config の recruit / tavern_upgrade / expedition_pay。

const PATH:= "res://data/ui2/recruits.json"
const JOBS:= ["盾", "槍", "弓", "斥候", "技師", "魔法"]

static var _all: Array = []


# ---------------------------------------------------------------- 名簿

static func all() -> Array:
	if _all.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if raw is Dictionary:
			_all = Array(raw.get("recruits", []))
	return _all


static func person(id: String) -> Dictionary:
	for one in all():
		if String(one.get("id", "")) == id:
			return one
	return {}


static func art(id: String) -> String:
	return "res://images/recruits/%s.png" % id


static func stand_art(id: String) -> String:
	var path:= "res://images/recruits/stand/%s.png" % id
	return path if ResourceLoader.exists(path) else art(id)


# ---------------------------------------------------------------- 記録

static func _d() -> Dictionary:
	BetData.ensure()
	var d: Dictionary = BetData.data
	for key in ["vault_lv", "room_lv"]:
		if not d.has(key):
			d[key] = 1
	if not d.get("recruits") is Array:
		d["recruits"] = []
	if not d.has("recruit_count"):
		d["recruit_count"] = 0
	if not d.get("lotte_day") is Dictionary:
		d["lotte_day"] = {}
	if not d.get("recruit_seen") is Array:
		d["recruit_seen"] = []
	if not d.has("upgrade_seen"):
		d["upgrade_seen"] = false
	return d


static func cfg(dotted: String, fallback: Variant = null) -> Variant:
	return Admin.cfg(dotted, fallback)


static func room() -> Array:
	return _d()["recruits"]


static func has(id: String) -> bool:
	return room().any(func(one): return String(one.get("id", "")) == id)


# ---------------------------------------------------------------- 金庫と待機所（酒場の改修）

static func beta_max_lv() -> int:
	return int(cfg("tavern_upgrade.beta_max_lv", 3))


static func levels(kind: String) -> Array:
	var list: Array = Array(cfg("tavern_upgrade." + kind, []))
	if Transfer.game_version().begins_with("B") or Transfer.is_v2():
		list = list.filter(func(one): return int(one.get("lv", 1)) <= beta_max_lv())
	return list


static func lv(kind: String) -> int:
	return int(_d().get("vault_lv" if kind == "vault" else "room_lv", 1))


static func level_info(kind: String, at: int) -> Dictionary:
	for one in levels(kind):
		if int(one.get("lv", 0)) == at:
			return one
	return {}


static func next_info(kind: String) -> Dictionary:
	return level_info(kind, lv(kind) + 1)


static func vault_cap() -> int:
	return int(level_info("vault", lv("vault")).get("cap", 1000))


static func room_slots() -> int:
	return int(level_info("room", lv("room")).get("slots", 5))


static func room_free() -> int:
	return maxi(room_slots() - room().size(), 0)


# 金庫・待機所は、酒場の格より上には広げられない
static func over_tavern(kind: String) -> bool:
	var next:= next_info(kind)
	return not next.is_empty() and int(next.get("lv", 0)) > BetData.tavern_lv()


# 酒場の格を上げる（足りなければ false）
static func upgrade_tavern() -> bool:
	var at:= BetData.tavern_lv()
	var next:= BetData.tavern_level_info(at + 1)
	if next.is_empty() or at + 1 > BetData.tavern_max_lv() or not can_pay(int(next.get("price", 0))):
		return false
	pay(int(next.get("price", 0)))
	BetData.set_tavern_lv(at + 1)
	return true


# 広げる（足りなければ false）
static func upgrade(kind: String) -> bool:
	var next:= next_info(kind)
	if next.is_empty() or over_tavern(kind) or not can_pay(int(next.get("price", 0))):
		return false
	pay(int(next.get("price", 0)))
	_d()["vault_lv" if kind == "vault" else "room_lv"] = int(next["lv"])
	var more:= int(cfg("tavern_upgrade.add_tavern_upgrades_per_buy", 1))
	if more > 0:
		BetData.add_tavern_upgrades(more)
	BetData.save()
	return true


# ---------------------------------------------------------------- お金（酒場の所持金）

static func can_pay(n: int) -> bool:
	return BetData.wallet() >= n


static func pay(n: int) -> void:
	_d()["wallet"] = maxi(BetData.wallet() - n, 0)
	BetData.save()


# 所持金を増やす（金庫の上限で止める）。入りきらなかった分を返す
static func gain(n: int) -> int:
	var d:= _d()
	var room_left:= maxi(vault_cap() - BetData.wallet(), 0)
	var put:= mini(maxi(n, 0), room_left)
	d["wallet"] = BetData.wallet() + put
	var lost:= maxi(n, 0) - put
	if lost > 0:
		d["vault_spilled"] = true
	BetData.save()
	return lost


# 金庫からあふれたことを一度だけ知らせる（ロッテが言う）
static func take_spilled() -> bool:
	var d:= _d()
	if d.get("vault_spilled", false):
		d.erase("vault_spilled")
		BetData.save()
		return true
	return false


# 遠征から戻ったときの金。踏破したときの額は難しさで決まる（0 で clear_min、20 で clear_max、あいだは比例）。
# 途中で終わったときは、どこまで進んだか（歩いたマス・精鋭・中ボス・二番目のボス）の割合だけもらえる。
# 内訳は expedition_detail に残し、酒場でロッテが伝える
static func clear_pay(difficulty: int) -> int:
	return _between("clear_min", 1000, "clear_max", 3000, difficulty)


static func final_pay(difficulty: int) -> int:
	return _between("final_min", 750, "final_max", 2500, difficulty)


static func serpent_pay(difficulty: int, slain: bool) -> int:
	if slain:
		return _between("serpent_min", 500, "serpent_max", 1000, difficulty)
	return _between("serpent_lost_min", 250, "serpent_lost_max", 500, difficulty)


static func _between(lo_key: String, lo: int, hi_key: String, hi: int, difficulty: int) -> int:
	var c: Dictionary = cfg("expedition_pay", {})
	var a:= int(c.get(lo_key, lo))
	var b:= int(c.get(hi_key, hi))
	var top:= maxi(int(c.get("top_difficulty", 20)), 1)
	return a + (b - a) * clampi(difficulty, 0, top) / top


static func expedition_pay(summary: Dictionary) -> int:
	var c: Dictionary = cfg("expedition_pay", {})
	var difficulty:= maxi(int(summary.get("difficulty", summary.get("level", 0))), 0)
	var parts: Array = []
	var percent:= 0
	last_pay_marks = []
	# クイックモードは短いので、額を減らす（quick_percent）。その分、1マスの達成度は大きく数える
	var quick:= bool(summary.get("quick", false))
	var share:= int(c.get("quick_percent", 40)) if quick else 100
	if summary.get("cleared", false):
		_mark("spoil_trophy", "", L.t("ui2.pay.cleared"))
		var paid:= clear_pay(difficulty) * share / 100
		# デイリーチャレンジの踏破は、決まった額
		if Daily.on():
			paid = Daily.num("clear_gold", 2000)
		_give(paid, [L.t("ui2.pay.cleared")])
		return paid
	if summary.get("at_final", false):
		_mark("map_boss", "", L.t("ui2.pay.at_final"))
		var paid:= final_pay(difficulty) * share / 100
		_give(paid, [L.t("ui2.pay.at_final")])
		return paid
	var squares:= int(summary.get("squares", 0))
	if squares > 0:
		percent += squares * int(c.get("percent_per_square", 1)) * (3 if quick else 1)
		parts.append(L.t("ui2.pay.squares", { "n": squares }))
		_mark("map_fight", str(squares), parts[-1])
	var elites:= int(summary.get("elites", 0))
	if elites > 0:
		percent += elites * int(c.get("percent_per_elite", 2))
		parts.append(L.t("ui2.pay.elites", { "n": elites }))
		_mark("map_elite", str(elites), parts[-1])
	if summary.get("beat_mid", false):
		percent += int(c.get("percent_beat_mid", 15))
		parts.append(L.t("ui2.pay.beat_mid"))
		_mark("map_boss", "1", parts[-1])
	if summary.get("beat_second", false):
		percent += int(c.get("percent_beat_second", 20))
		parts.append(L.t("ui2.pay.beat_second"))
		_mark("map_boss", "2", parts[-1])
	percent = mini(percent, int(c.get("percent_cap_unfinished", 90)))
	parts.append(L.t("ui2.pay.progress", { "n": percent }))
	_mark("", "%d%%" % percent, parts[-1])
	# 途中で終わったとき：最後のボスまで行けたときの額の、達成度の割合
	var total:= final_pay(difficulty) * percent / 100 * share / 100
	_give(total, parts)
	return total


# 大蛇の遠征の終わり（踏破の稼ぎに上乗せ。討てなくても少し入る）
static func serpent_reward(summary: Dictionary) -> int:
	var slain: bool = summary.get("serpent_slain", false)
	last_pay_marks = []
	_mark("skull" if slain else "map_boss", "", L.t("ui2.pay.serpent" if slain else "ui2.pay.serpent_lost"))
	var total:= serpent_pay(maxi(int(summary.get("difficulty", summary.get("level", 0))), 0), slain)
	_give(total, [L.t("ui2.pay.serpent" if slain else "ui2.pay.serpent_lost")])
	return total


# 直前に払った分の内訳（結果画面に出す）。marks はアイコンと数の組
static var last_pay_detail:= ""
static var last_pay_marks: Array = []


static func _mark(icon: String, short: String, title: String) -> void:
	last_pay_marks.append({ "icon": icon, "n": short, "title": title })


static func _give(total: int, parts: Array) -> void:
	last_pay_detail = L.t("ui2.pay.join").join(parts)
	gain(total)
	var d:= _d()
	d["expedition_paid"] = int(d.get("expedition_paid", 0)) + total
	var before:= String(d.get("expedition_detail", ""))
	d["expedition_detail"] = (before + L.t("ui2.pay.join") if before != "" else "") + L.t("ui2.pay.join").join(parts)
	BetData.save()


# ---------------------------------------------------------------- ロッテの口利き（1日 N 回）

static func _today() -> String:
	if String(cfg("recruit.lotte.day_reset", "date")) == "expedition":
		return "run%d" % int(Records.data.get("runs", 0)) if Records.data is Dictionary else "run0"
	var t:= Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [t["year"], t["month"], t["day"]]


static func lotte_left() -> int:
	var day: Dictionary = _d()["lotte_day"]
	var used:= int(day.get("used", 0)) if String(day.get("day", "")) == _today() else 0
	return maxi(int(cfg("recruit.lotte.per_day", 3)) - used, 0)


static func _use_lotte() -> void:
	var d:= _d()
	var day: Dictionary = d["lotte_day"]
	if String(day.get("day", "")) != _today():
		day = { "day": _today(), "used": 0 }
	day["used"] = int(day.get("used", 0)) + 1
	d["lotte_day"] = day


# ---------------------------------------------------------------- 抽選

static func roll_star(odds: Dictionary) -> int:
	var total:= 0.0
	for k in odds:
		total += float(odds[k])
	var r:= randf() * total
	for k in odds:
		r -= float(odds[k])
		if r < 0.0:
			return int(k)
	return int(odds.keys().back())


static func roll_person(star: int) -> Dictionary:
	var pool: Array = all().filter(func(p): return int(p["star"]) == star and not has(String(p["id"])))
	if pool.is_empty() or not bool(cfg("recruit.no_duplicates", true)):
		pool = all().filter(func(p): return int(p["star"]) == star)
	return pool.pick_random() if not pool.is_empty() else {}


# 前ぶれ：★4 以上のときだけ、hint_upgrade_chance の確率で「一つ下」から始めて途中で格上げ
static func hint_start(star: int) -> int:
	if star >= 4 and randf() < float(cfg("recruit.hint_upgrade_chance", 0.25)):
		return star - 1
	return star


# 勧誘を決める（払う・抽選・すぐ保存）。kind は "lotte" か "drink"。止まる理由があれば { "error": ... }
static func begin(kind: String, force_star: int = 0, force_id: String = "") -> Dictionary:
	var price:= int(cfg("recruit.%s.price" % kind, 400 if kind == "lotte" else 50))
	if kind == "lotte" and lotte_left() <= 0 and force_star == 0:
		return { "error": "day" }
	if not can_pay(price) and force_star == 0:
		return { "error": "gold" }
	if force_star == 0:
		pay(price)
		if kind == "lotte":
			_use_lotte()
	var star:= force_star if force_star > 0 else roll_star(Dictionary(cfg("recruit.%s.odds" % kind, {})))
	var who:= person(force_id) if force_id != "" else roll_person(star)
	if who.is_empty():
		return { "error": "none" }
	var d:= _d()
	var pending:= { "kind": kind, "id": String(who["id"]), "star": int(who["star"]), "hint": hint_start(int(who["star"])) }
	d["recruit_pending"] = pending
	BetData.save()
	return pending


# 全員に酒をふるまう（10連）：10人分の値段を払って、10人を一度に引く。すぐ保存（選ぶ前に閉じても残る）
const TEN:= 10

static func begin_ten() -> Dictionary:
	var price:= int(cfg("recruit.drink.price", 50)) * TEN
	if not can_pay(price):
		return { "error": "gold" }
	pay(price)
	var odds: Dictionary = Dictionary(cfg("recruit.drink.odds", {}))
	var got: Array = []
	var taken: Array = []
	for i in TEN:
		var who:= {}
		for tries in 8:
			who = roll_person(roll_star(odds))
			if not who.is_empty() and String(who["id"]) not in taken:
				break
		if who.is_empty():
			continue
		taken.append(String(who["id"]))
		got.append(String(who["id"]))
		_seen(String(who["id"]))
	_d()["recruit_ten"] = got
	BetData.save()
	return { "ids": got }


static func ten_pending() -> Array:
	var t: Variant = _d().get("recruit_ten")
	return t if t is Array else []


# 選んだ人を待機所に入れて、10連を終える（選ばなかった人は帰る）
static func finish_ten(chosen: Array) -> void:
	var d:= _d()
	for id in chosen:
		if room_free() <= 0:
			break
		d["recruit_count"] = int(d.get("recruit_count", 0)) + 1
		d["recruits"].append({ "id": String(id), "n": int(d["recruit_count"]) })
	d.erase("recruit_ten")
	BetData.save()


static func pending() -> Dictionary:
	var p: Variant = _d().get("recruit_pending")
	return p if p is Dictionary else {}


# 待機所に入れる（決まった勧誘を終える）
static func accept() -> void:
	var p:= pending()
	if p.is_empty():
		return
	var d:= _d()
	d["recruit_count"] = int(d.get("recruit_count", 0)) + 1
	d["recruits"].append({ "id": String(p["id"]), "n": int(d["recruit_count"]) })
	_seen(String(p["id"]))
	d.erase("recruit_pending")
	BetData.save()


# やめておく（一杯おごったときだけ。お金は戻らない）
static func decline() -> void:
	var p:= pending()
	if not p.is_empty():
		_seen(String(p["id"]))
	_d().erase("recruit_pending")
	BetData.save()


static func _seen(id: String) -> void:
	var seen: Array = _d()["recruit_seen"]
	if id not in seen:
		seen.append(id)


static func seen(id: String) -> bool:
	return id in _d()["recruit_seen"]


# ロッテの案内・酒場へ入る語りなど、1回見たら出さないもの（オプションの「案内を最初から」で出し直す）
static func guide_seen(key: String) -> bool:
	var seen_map = _d().get("guides_seen", {})
	return seen_map is Dictionary and bool(seen_map.get(key, false))


static func see_guide(key: String) -> void:
	var seen_map = _d().get("guides_seen", {})
	if not seen_map is Dictionary:
		seen_map = {}
	seen_map[key] = true
	_d()["guides_seen"] = seen_map
	BetData.save()


static func reset_guides() -> void:
	_d()["guides_seen"] = {}
	BetData.save()


static func dismiss(n: int) -> void:
	var list: Array = room()
	for i in list.size():
		if int(list[i].get("n", -1)) == n:
			list.remove_at(i)
			break
	BetData.save()


# 確かめ用：N 回まわして ★ごとの数を返す
static func simulate(kind: String, times: int) -> Dictionary:
	var counts:= {}
	var odds: Dictionary = cfg("recruit.%s.odds" % kind, {})
	for i in times:
		var s:= roll_star(odds)
		counts[s] = int(counts.get(s, 0)) + 1
	return counts
