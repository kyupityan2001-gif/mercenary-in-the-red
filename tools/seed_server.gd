extends SceneTree
# サーバーに、仮の対戦相手（MockTeams）と見本の団（SampleTeams）を貼る（遊ぶ人の団がそろうまでの相手）。
#   godot --headless --path . -s tools/seed_server.gd -- --url=https://mercenary-server.<名前>.workers.dev
# 貼った団は「種まき用の匿名の人」（この機械の user://net_player.dat）のものになる。
func _initialize() -> void:
	L.set_lang("ja", self)
	await process_frame
	var url:= ""
	for arg in OS.get_cmdline_user_args():
		if String(arg).begins_with("--url="):
			url = String(arg).trim_prefix("--url=")
	if url == "":
		print("--url= が要る")
		quit(1)
		return
	Net.url_override = url
	BetData.ensure()
	var ok:= 0
	for view in MockTeams.all() + SampleTeams.list():
		var answer:= await Net.upload_team(FriendData.team_code(view, []))
		print("POST ", view["name"], " -> ", answer)
		if answer["ok"]:
			ok += 1
	print("RESULT posted=", ok)
	quit()
