extends SceneTree
# 戦績のページ（server/src/stats.html）で使う、ID → 日本語の名前の一覧を書き出す。札・装備・敵などを足したら走らせる：
#   godot --headless --path . -s tools/export_stat_names.gd
func _initialize() -> void:
	Settings.load_and_apply()
	L.set_lang("ja", self)
	await process_frame
	var out:= { "origins": {}, "calamities": {}, "foes": {}, "jobs": {}, "paths": {}, "techs": {}, "items": {}, "supplies": {}, "cards": {}, "fits": {}, "perks": {} }
	for id in Origins.ORIGINS: out["origins"][id] = Origins.origin_name(id)
	for id in Calamities.CALAMITIES: out["calamities"][id] = Calamities.calamity_name(id)
	for id in EnemyTypes.TYPES: out["foes"][id] = EnemyTypes.type_name(id)
	for id in MercTypes.TYPES: out["jobs"][id] = MercTypes.job_name(id)
	for id in Paths.PATHS: out["paths"][id] = Paths.path_name(id)
	for id in Techniques.TECHNIQUES: out["techs"][id] = Techniques.technique_name(id)
	for id in Equipment.ITEMS: out["items"][id] = Equipment.item_name(id)
	for id in Supplies.SUPPLIES: out["supplies"][id] = Supplies.supply_name(id)
	for id in Fittings.FITTINGS: out["fits"][id] = Fittings.fitting_name(id)
	for id in Perks.PERKS: out["perks"][id] = Perks.perk_name(id)
	for file in DirAccess.get_files_at("res://cards/"):
		var name:= String(file).trim_suffix(".remap")
		if name.ends_with(".tres"):
			var card:= load("res://cards/" + name) as CardData
			if card != null: out["cards"][name.trim_suffix(".tres")] = card.shown_name()
	var file:= FileAccess.open(ProjectSettings.globalize_path("res://server/src/names.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(out))
	file.close()
	print("WROTE ", out.keys().map(func(k): return "%s=%d" % [k, out[k].size()]))
	quit()
