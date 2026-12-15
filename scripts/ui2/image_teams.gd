class_name ImageTeams
extends RefCounted
# 渡された画像（遠征の終わりの「デッキと装備」）から写した、傭兵ごとの札の並びと仕込み（data/ui2/image_teams.json）。
# 仮の団（MockTeams）・手で写した団（SampleTeams）を作るときに、この並びと仕込みに合わせる。

const PATH:= "res://data/ui2/image_teams.json"
const TECH:= "@tech"

static var _data: Dictionary = {}
static var skipped: Array = []


static func data() -> Dictionary:
	if _data.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_data = raw if raw is Dictionary else { "_": {} }
	return _data


static func has_team(team_id: String) -> bool:
	return data().has(team_id)


# 傭兵の札と仕込みを、画像の通りにする（その団・その傭兵の記録が無ければ何もしない）
static func apply(team_id: String, merc: Merc) -> bool:
	var entry: Dictionary = data().get(team_id, {}).get(merc.display_name, {})
	if entry.is_empty():
		return false
	_set_cards(merc, entry.get("cards", []), team_id)
	_set_fits(merc, entry.get("fit", {}), team_id)
	merc.hp = merc.max_hp
	return true


static func _tech_path(merc: Merc) -> String:
	if merc.technique == "" or merc.tier < Techniques.FIRST_TIER:
		return ""
	return Techniques.card_path(merc.technique, merc.technique_tier())


static func _set_cards(merc: Merc, ids: Array, team_id: String) -> void:
	merc.refresh_cards()
	var tech:= _tech_path(merc)
	var want: Array = []
	for one in ids:
		var id:= String(one)
		if id == TECH:
			continue
		var path:= Paths.card_path(Remake.current_id(id))
		if not ResourceLoader.exists(path):
			skipped.append("%s/%s: 札 %s が無い" % [team_id, merc.display_name, id])
			continue
		want.append(path)
	var have: Dictionary = merc.cards.duplicate()
	have.erase(tech)
	for path in want:
		if int(have.get(path, 0)) > 0:
			have[path] -= 1
		else:
			merc.learned.append(String(path).get_file().get_basename())
	for path in have:
		for n in int(have[path]):
			merc.pruned.append(path)
	merc.refresh_cards()


static func _set_fits(merc: Merc, fits: Dictionary, team_id: String) -> void:
	merc.fittings = {}
	for id in fits:
		var path:= _tech_path(merc) if String(id) == TECH else Paths.card_path(Remake.current_id(String(id)))
		if path == "" or not merc.cards.has(path):
			skipped.append("%s/%s: 仕込みの札 %s が団に無い" % [team_id, merc.display_name, id])
			continue
		var card:= load(path) as CardData
		var key:= Fittings.key_of(path)
		var list: Array = fits[id]
		for i in mini(list.size(), 2):
			var fit:= String(list[i])
			if not Fittings.FITTINGS.has(fit):
				skipped.append("%s/%s: 仕込み %s が無い" % [team_id, merc.display_name, fit])
				continue
			var why:= Fittings.blocked_reason(fit, card, [] if i == 0 else [String(list[0])])
			if why == "":
				why = Fittings.merc_blocked_reason(fit, merc)
			if why != "":
				skipped.append("%s/%s: %s に %s を付けられない（%s）" % [team_id, merc.display_name, card.shown_name(), fit, why])
				continue
			merc.fittings[key + ("" if i == 0 else Merc.SECOND_FITTING)] = fit
