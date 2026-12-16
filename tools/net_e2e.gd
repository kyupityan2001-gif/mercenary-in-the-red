extends SceneTree
# サーバーとゲームをつないで確かめる（server/README.md の「つないで確かめる」）。
# 先に server/ で手元のサーバーを 127.0.0.1:8799 で動かしておく。手元の記録（user://）の賭け試合のデータを書き換えるので、試し用の環境で走らせる。
func wait_ms(ms):
	var t = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < ms:
		await process_frame
func _initialize():
	Settings.load_and_apply()
	Settings.intro_seen = true
	load("res://scripts/title.gd").settings_loaded = true
	L.set_lang("ja", self)
	await process_frame
	Admin.set_on(true)
	Net.url_override = "http://127.0.0.1:8799"
	var ok:= true
	# 人A：見本の団・仮の団を貼る
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Net.PLAYER_PATH))
	var posted:= 0
	for view in SampleTeams.list() + MockTeams.all().slice(0, 6):
		var code:= FriendData.team_code(view, [])
		var up:= await Net.upload_team(code)
		print("UPLOAD ", view["name"], " -> ", up)
		if up["ok"]:
			posted += 1
	ok = ok and posted == 10
	# 人B：相手を取り寄せる
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Net.PLAYER_PATH))
	BetData.ensure()
	BetData.data["run"] = {}
	BetData.data["wallet"] = 1000
	var mine: Dictionary = BetData.teams()[0]
	BetData.data["teams"].erase(mine["id"])
	print("MINE ", mine["name"], " power ", Net.power_of(mine))
	ok = ok and BetData.enter(mine, [])
	await wait_ms(3000)
	print("POOL ", Net.pool_teams().map(func(v): return [v["name"], Net.power_of(v)]))
	print("NET RUN ", BetData.run().get("net"))
	ok = ok and Net.pool_teams().size() >= 3 and int(Dictionary(BetData.run().get("net", {})).get("seed", 0)) > 0
	var offers:= BetData.opponents()
	print("OFFERS ", offers.map(func(o): return [o["team"], o["strength"], o["mock_id"], o.get("net", false)]))
	ok = ok and offers.size() == 3 and offers.all(func(o): return o.get("net", false))
	# 1試合だけ始めて、種がサーバーの種から決まるか
	var started:= BetFight.start(offers[0], self)
	await wait_ms(4000)
	print("BATTLE started=", started, " scene=", current_scene.name if current_scene else "", " seed=", BattleSeed.base_seed, " foes=", current_scene.enemies.size() if current_scene and "enemies" in current_scene else -1)
	ok = ok and started and BattleSeed.base_seed == 1 + (hash([int(BetData.run()["net"]["seed"]), 0]) & 0x7ffffffe)
	# 結果を書いて挑戦を終え、サーバーに送る
	BetFight.watch = func(_b, _w): pass
	BetData.note_result(true, 40)
	BetData.note_result(false, 0)
	BetData.note_result(false, 0)
	BetData.note_result(false, 0)
	BetData.run()["net_moves"] = [{ "seed": 1, "moves": [["play_card", [0]]], "won": true }]
	var closed:= BetData.close_run()
	print("CLOSED ", closed)
	await wait_ms(2000)
	print("LAST ERROR '", Net.last_error, "'")
	ok = ok and Net.last_error == ""
	var got:= await Net.fetch_ranking("this_week")
	print("RANK fetched=", got, " rows=", BetData.ranking("this_week"))
	ok = ok and got
	print("RESULT ", ok)
	quit()
