extends SceneTree
# サーバー（server/）が団の写しを確かめるときに使う、ゲームの ID の一覧を書き出す。
# 札・装備・備品などを足したら、これを走らせて server/src/gamedata.json を作り直す：
#   godot --headless --path . -s tools/export_server_data.gd
func _initialize() -> void:
	var cards: Array = []
	for file in DirAccess.get_files_at("res://cards/"):
		var name:= String(file).trim_suffix(".remap")
		if name.ends_with(".tres"):
			cards.append(name.trim_suffix(".tres"))
	cards.sort()
	var data:= {
		"game": Transfer.game_version(),
		"types": _keys(MercTypes.TYPES),
		"equipment": _keys(Equipment.ITEMS),
		"supplies": _keys(Supplies.SUPPLIES),
		# 賭け試合・友人戦に持っていけない備品（遺物と呪い。BetData.is_match_supply と同じ決まり）
		"banned_supplies": _keys(Supplies.SUPPLIES).filter(func(id): return not BetData.is_match_supply(String(id))),
		"fittings": _keys(Fittings.FITTINGS),
		"epithets": _keys(Epithets.EPITHETS),
		"origins": _keys(Origins.ORIGINS),
		"cards": cards,
		# loss_cap は、2敗まで戦えた前の版（T2.0 より前）の成績も受け取れるように、2 より小さくしない
		"limits": {
			"members_max": 6, "tier_max": 5, "relic_max": int(BetData.cfg("relic_max", 3)),
			"owner_max": int(BetData.cfg("profile.owner_name_max", 10)), "hitokoto_max": int(BetData.cfg("profile.hitokoto_max", 16)),
			"team_name_max": BetData.TEAM_NAME_MAX, "win_cap": int(BetData.cfg("win_cap", 12)), "loss_cap": maxi(int(BetData.cfg("loss_cap", 3)), 2),
			"difficulty_max": Records.MAX_DIFFICULTY,
		},
	}
	var path:= ProjectSettings.globalize_path("res://server/src/gamedata.json")
	var file:= FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	print("WROTE ", path, " cards=", cards.size(), " types=", data["types"].size(), " equipment=", data["equipment"].size())
	quit()


func _keys(table: Dictionary) -> Array:
	var out: Array = table.keys()
	out.sort()
	return out
