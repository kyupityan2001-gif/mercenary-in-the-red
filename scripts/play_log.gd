class_name PlayLog
extends RefCounted
# 遠征の戦績をサーバーに送る（作者が、クリア率や負けた所を見て調整するため。作者の決定 2026-12-31）。
# - つながる人は自動で送る。つながらないときは手元にためて、次の機会に送る（ゲームは止めない）
# - 通常とクイックの遠征だけ。デイリー・闘技場・開発者モードは送らない
# - 始めたとき（state=start）と終わったとき（state=end）に送る。続けて大蛇に挑んだら、同じ番号で送り直す
# - 前から手元に残っている記録（past）も、一度だけまとめて送る

const PATH:= "user://play_log.dat"
const QUEUE_MAX:= 80
const SEND_MAX:= 20

static var _kept: Dictionary = {}
static var _busy:= false


static func usable() -> bool:
	# 開発中のテストの記録を、本番に混ぜない（自動テストは Net.url_override を使う）
	return Net.enabled() and (Net.url_override != "" or not OS.has_feature("editor"))


# 公開した日時（同じ版の中で強さを変えた前後を比べるため）
static func build() -> String:
	return FileAccess.get_file_as_string("res://build_stamp.txt").strip_edges() if FileAccess.file_exists("res://build_stamp.txt") else ""


static func _ensure() -> void:
	if not _kept.is_empty():
		return
	var saved: Variant = Net._read(PATH)
	_kept = saved if saved is Dictionary else {}
	if not _kept.get("queue") is Array:
		_kept["queue"] = []


# 遠征の地図に出たとき：まだ番号が無ければ付けて、始めたことを送る
static func begin() -> void:
	if Run.play_key != "" or Daily.on() or Run.dev_run or Dev.active():
		return
	Run.play_key = _new_key()
	_add({ "id": Run.play_key, "state": "start", "game": Transfer.game_version(), "build": build(), "origin": Run.origin, "calamity": Run.calamity,
		"difficulty": Run.difficulty, "quick": Run.quick, "at": int(Time.get_unix_time_from_system()) })


static func hp_of(mercs: Array) -> Array:
	var out:= [0, 0]
	for merc in mercs:
		if merc is Merc and not merc.escort:
			out[0] += maxi(merc.hp, 0)
			out[1] += merc.max_hp
	return out


# 1戦ごと：[地図, 段, 相手, 頭目の種類, ドクロ, ターン, 始めのHP%, 失ったHP%, 倒れた人数, 勝ったか, 精鋭か, 団の人数]
static func note_battle(battle: Node, won: bool) -> void:
	if Run.play_key == "" or Run.contract.has("bet2") or Daily.on():
		return
	var top: int = maxi(int(battle.play_hp_start[1]), 1)
	var lost: int = int(battle.play_hp_start[0]) - int(hp_of(battle.mercs)[0])
	Run.play_battles.append([Run.act, int(Run.map_pos[0]) if not Run.map_pos.is_empty() else -1, Array(battle.encounter).duplicate(),
		String(battle.contract.get("boss", "")), int(battle.contract.get("skulls", 0)), int(battle.turn_number),
		int(battle.play_hp_start[0]) * 100 / top, lost * 100 / top, int(battle.play_dead), won,
		not Dictionary(battle.contract.get("elite", {})).is_empty(), battle.mercs.size()])


# 遠征が終わったとき（Records.finish_run・_finish_quick・finish_serpent から）
static func finish(summary: Dictionary, fallen_log: Array = []) -> void:
	if summary.is_empty() or Daily.on() or Run.dev_run or Dev.active():
		return
	if String(summary.get("play_key", "")) == "":
		summary["play_key"] = Run.play_key if Run.play_key != "" else _new_key()
	if String(summary.get("game", "")) == "":
		summary["game"] = Transfer.game_version()
		summary["build"] = build()
	# 続けて大蛇に挑んだときは、4枚目の分まで入れ直す
	if Run.play_key == String(summary["play_key"]):
		summary["play_battles"] = Run.play_battles.duplicate(true)
	_add(item_of(summary, fallen_log))


static func item_of(summary: Dictionary, fallen_log: Array = []) -> Dictionary:
	var place: Dictionary = summary.get("place_at") if summary.get("place_at") is Dictionary else {}
	var serpent: Dictionary = summary.get("serpent") if summary.get("serpent") is Dictionary else {}
	var team: Array = []
	for one in summary.get("survivors", []):
		if one is Dictionary:
			team.append(_member(one, one.get("pack") if one.get("pack") is Dictionary else {}))
	var fallen: Array = summary.get("fallen", []) if summary.get("fallen") is Array else []
	var last_battle:= 0
	for one in fallen:
		last_battle = maxi(last_battle, int(one.get("battle", 0)))
	for i in fallen.size():
		var one: Dictionary = fallen[i]
		var pack: Dictionary = {}
		if i < fallen_log.size() and fallen_log[i].get("pack") is Dictionary and String(fallen_log[i].get("name", "")) == String(one.get("name", "")):
			pack = fallen_log[i]["pack"]
		var member:= _member(one, pack)
		member["dead"] = true
		member["by"] = String(one.get("killer", ""))
		# 全滅した戦いで倒れた者は、最後の顔ぶれに数える
		member["last"] = team.is_empty() and int(one.get("battle", 0)) == last_battle
		team.append(member)
	return { "id": String(summary.get("play_key", "")), "state": "end", "game": String(summary.get("game", "")), "build": String(summary.get("build", "")),
		"origin": String(summary.get("origin", "")), "calamity": String(summary.get("calamity", "")), "difficulty": int(summary.get("difficulty", 0)),
		"quick": bool(summary.get("quick", false)), "cleared": bool(summary.get("cleared", false)), "abandoned": bool(summary.get("abandoned", false)),
		"serpent": -1 if serpent.is_empty() else (1 if serpent.get("slain", false) else 0),
		"act": int(place.get("act", -1)), "row": int(place.get("row", -1)), "rows": int(place.get("rows", 0)),
		"squares": int(summary.get("squares", 0)), "elites": int(summary.get("elites", 0)),
		"beat_mid": bool(summary.get("beat_mid", false)), "beat_second": bool(summary.get("beat_second", false)),
		"gold": int(summary.get("gold", 0)), "seconds": int(summary.get("play_seconds", 0)), "at": Records._ended_key(summary),
		"foes": Array(summary.get("last_foes", [])), "boss": String(summary.get("last_boss", "")),
		"team": team, "supplies": Array(summary.get("supplies", [])), "vows": Array(summary.get("vows", [])),
		"battles": Array(summary.get("play_battles", [])) }


static func _member(one: Dictionary, pack: Dictionary) -> Dictionary:
	var type_id:= String(one.get("type_id", ""))
	var path:= String(one.get("path_id", pack.get("path", "")))
	if path == "" and type_id != "":
		path = Paths.path_of_job(type_id)
	return { "name": String(one.get("name", "")), "type": type_id, "tier": int(one.get("tier", 1)), "path": path,
		"tech": String(pack.get("technique", one.get("technique", ""))) if int(one.get("tier", 1)) >= Techniques.FIRST_TIER else "",
		"weapon": String(pack.get("weapon", "")), "armor": String(pack.get("armor_item", "")),
		"cards": Array(pack.get("picked_cards", [])) + Array(pack.get("learned", [])),
		"perks": Array(pack.get("perks", [])), "fits": Dictionary(pack.get("fittings", {})).values().filter(func(id): return String(id) != "") }


# 前から手元にある記録を、一度だけまとめて積む（版が分からないので game は空のまま）
static func add_past() -> void:
	_ensure()
	if _kept.get("past_done", false):
		return
	_kept["past_done"] = true
	Records._ensure_loaded()
	for list in [Records.data.get("history", []), Records.data.get("quick_history", [])]:
		if not list is Array:
			continue
		for one in list:
			if not one is Dictionary or String(one.get("play_key", "")) != "":
				continue
			var item:= item_of(one)
			item["id"] = "past-" + str([item["at"], item["origin"], item["calamity"], item["difficulty"], item["squares"], item["gold"], item["seconds"], item["team"]]).sha256_text().left(32)
			item["past"] = true
			_kept["queue"].append(item)
	_save()


static func _new_key() -> String:
	return Crypto.new().generate_random_bytes(16).hex_encode()


static func _add(item: Dictionary) -> void:
	if not usable():
		return
	_ensure()
	var queue: Array = _kept["queue"]
	# 同じ遠征の前の分（始めた知らせなど）は、新しい分で置き換える
	queue = queue.filter(func(one): return String(one.get("id", "")) != String(item["id"]))
	queue.append(item)
	_kept["queue"] = queue.slice(maxi(queue.size() - QUEUE_MAX, 0))
	_save()
	flush()


static func _save() -> void:
	Net._write(PATH, _kept)


# たまっている分を送る（酒場・タイトルに来たとき、始まり・終わりに）
static func flush() -> void:
	if _busy or not usable():
		return
	_busy = true
	add_past()
	while not _kept["queue"].is_empty():
		var part: Array = _kept["queue"].slice(0, SEND_MAX)
		var answer:= await Net.request(HTTPClient.METHOD_POST, "/v1/plays", { "owner": String(BetData.profile().get("owner", "")), "items": part })
		# 中身がおかしくて断られた分だけは捨てる。つながらない・混んでいる・まだ受け口が無いときは、次の機会に送り直す
		if not answer["ok"] and int(answer["status"]) != 400:
			break
		var sent:= part.map(func(one): return var_to_str(one))
		_kept["queue"] = _kept["queue"].filter(func(one): return var_to_str(one) not in sent)
		_save()
	_busy = false
