extends SceneTree
# 文字の重なり・切れを探す：画面をでたらめに押して回り、見つけたら「OV …」と書いて絵を残す（1/2）。
# 使い方: OVOUT=<絵の置き場所> TOUR=town|rest|title|spoils|lord BOT_SEED=1 xvfb-run -a godot --path . --rendering-method gl_compatibility -s tools/check_overlap.gd
const Battle:= preload("res://scripts/battle.gd")
const BAD_WORDS:= ["帳簿", "デッキ", "地図", "?", "？", "タイトル", "解雇", "売", "消す", "旧UI", "新UI", "English", "한국어", "简体", "日本語", "図鑑", "用語", "操作", "帳簿", "ロック解除", "開発者", "酒場へ", "Discord", "全画面", "記録", "聴き比べ", "やり直"]
const GOOD_WORDS:= ["次へ", "進む", "受け取る", "決定", "出発", "野営へ", "地図へ", "先へ", "続ける", "閉じる", "取らない", "選ばない", "起こさない", "雇わない", "立ち去る", "去る", "OK", "はい", "分かった", "わかった", "戻る", "やめる", "見送る", "そのまま", "休む", "これにする", "選ぶ", "捨てて入れ替える", "あきらめる", "使う"]
var origin:= ""
var log_lines: PackedStringArray = []
var last_scene:= ""
var scene_since:= 0
var scenes_seen: Dictionary = {}
var battles:= 0
var clicks:= 0

func say(t): printerr("BOT ", origin, " ", t)

func _initialize() -> void:
	process_frame.connect(ov_tick)
	load("res://scripts/ui2/net.gd").url_override = "http://127.0.0.1:9"; 
	Settings.load_and_apply()
	Settings.intro_seen = true
	Settings.skip_narration = true
	Settings.show_guide = false
	Settings.fast_effects = true
	Settings.confirm_end_turn = false
	load("res://scripts/title.gd").settings_loaded = true
	L.set_lang("ja", self)
	Engine.time_scale = 6.0
	await process_frame
	if OS.get_environment("TOUR") != "":
		await tour(OS.get_environment("TOUR")); quit(); return
	var list: Array = OS.get_environment("BOT_ORIGINS").split(",")
	var minutes:= float(OS.get_environment("BOT_MIN")) if OS.get_environment("BOT_MIN") != "" else 4.0
	Records._ensure_loaded()
	Records.data["bought_origins"] = Origins.ORIGINS.keys()
	for id in list:
		origin = id
		battles = 0; clicks = 0; scenes_seen = {}
		await run_one(id, minutes)
	for i in 120: await process_frame
	quit()

var run_statics: Array = []
var bad: Dictionary = {}
func shot(p) -> void:
	if DisplayServer.get_name() == "headless": return
	root.get_viewport().get_texture().get_image().save_png(p)

func flat(v, depth:= 0):
	if v is Object:
		if v is Merc: return "merc:" + v.display_name
		if v is Resource and v.resource_path != "": return v.resource_path
		return "obj"
	if v is Array:
		return "[" + ",".join(v.map(func(x): return str(flat(x, depth + 1)))) + "]"
	if v is Dictionary:
		var ks: Array = v.keys(); ks.sort_custom(func(a, b): return str(a) < str(b))
		return "{" + ",".join(ks.map(func(k): return str(k) + ":" + str(flat(v[k], depth + 1)))) + "}"
	if v is float and v == floorf(v): return str(int(v))
	return str(v)

func merc_state(m) -> Dictionary:
	var d:= {}
	for info in m.get_property_list():
		if info["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE: d[info["name"]] = flat(m.get(info["name"]))
	return d

func run_state() -> Dictionary:
	var g = load("res://scripts/run.gd"); var d:= {}
	if run_statics.is_empty():
		var rx:= RegEx.create_from_string("(?m)^static var (\\w+)")
		for m in rx.search_all(FileAccess.get_file_as_string("res://scripts/run.gd")): run_statics.append(m.get_string(1))
	for k in run_statics: d[k] = flat(g.get(k))
	return d

func note(kind: String, text: String) -> void:
	var key:= kind + "|" + text.left(90)
	bad[key] = int(bad.get(key, 0)) + 1
	if bad[key] == 1: say("CHECK " + kind + " " + text.left(400))

var saves:= 0
var seen_party:= 0
var last_press:= ""
# 今の野営を保存して読み込み、中身が同じかを照合する
func save_check(phase: String) -> void:
	for m in Run.eligible:
		if Battle.party.find(m) < 0: say("STALE %s hp %d dead %s party %s place %s" % [m.display_name, m.hp, m.is_dead(), Battle.party.map(func(x): return x.display_name), Run.place])
	var before:= run_state(); var mercs: Array = Battle.party.map(func(m): return merc_state(m))
	SaveGame.save(phase)
	var where: String = SaveGame.load_game()
	saves += 1
	if where == "": note("SAVE", "load_game returned empty in " + phase); return
	var after:= run_state()
	for k in before:
		if k in ["loot_faction", "shortcut_note"]: continue
		if before[k] != after[k]: note("SAVE_RUN", k + " : " + before[k].left(120) + " => " + after[k].left(120))
	if Battle.party.size() != mercs.size(): note("SAVE_PARTY", "%d => %d" % [mercs.size(), Battle.party.size()]); return
	for i in mercs.size():
		var now:= merc_state(Battle.party[i])
		for k in mercs[i]:
			# armor は戦闘中の値。野営の画面が開くときに armor_now() から入れ直す
			if k in ["armor", "battle_armor_top", "last_absorbed", "prevented", "hurt", "hp_hits", "struck_full", "statuses", "block", "poison_from", "slain_by", "fell_from"]: continue
			if k == "history" and mercs[i][k] != now[k]:
				var a: Array = Array(String(mercs[i][k]).split(",")); var z: Array = Array(String(now[k]).split(",")); note("SAVE_HIST", str(a.filter(func(q): return q not in z)) + " => " + str(z.filter(func(q): return q not in a))); continue
			if mercs[i][k] != now[k]: note("SAVE_MERC", k + " : " + String(mercs[i][k]).left(120) + " => " + String(now[k]).left(120))

# いつでも成り立つはずのこと
func sane(where: String) -> void:
	for m in Battle.party:
		if m.hp > m.max_hp: note("SANE", "%s hp>max %d/%d %s" % [where, m.hp, m.max_hp, m.type_id])
		if m.max_hp <= 0: note("SANE", "%s max_hp<=0 %s" % [where, m.type_id])
		if m.armor > m.max_armor(): note("SANE", "%s armor>max %d/%d %s %s" % [where, m.armor, m.max_armor(), m.type_id, m.armor_item])
		if m.armor_now() < 0: note("SANE", "%s armor<0" % where)
		if m.merit < 0: note("SANE", "%s merit<0" % where)
		if m.card_count() > Merc.CARD_LIMIT and not m.escort: note("SANE", "%s cards %d %s" % [where, m.card_count(), m.type_id])
		for p in m.cards:
			if not ResourceLoader.exists(String(p)): note("SANE", "%s no card %s" % [where, p])
		for f in m.fittings:
			if not Fittings.FITTINGS.has(String(m.fittings[f])) and String(m.fittings[f]) != "": note("SANE", "fitting " + str(m.fittings[f]))
	if Battle.party.size() > Run.max_party(): note("SANE", "%s party %d > %d" % [where, Battle.party.size(), Run.max_party()])
	for f in Run.fittings:
		if not Fittings.FITTINGS.has(f) : note("SANE", "stash fitting " + str(f))
	for f in Run.stash:
		if not Equipment.ITEMS.has(f): note("SANE", "stash item " + str(f))

func run_one(id: String, minutes: float) -> void:
	if OS.get_environment("BOT_RULES") != "":
		Daily.begin({ "seed": int(OS.get_environment("BOT_SEED")) if OS.get_environment("BOT_SEED") != "" else 777, "day": "2027-01-02", "rules": Array(OS.get_environment("BOT_RULES").split(",")), "origin": id })
	else:
		seed(hash([id, OS.get_environment("BOT_SEED")]))
		if OS.get_environment("BOT_UNLOCK") != "": Records.unlock_everything()
		Battle.new_run(id, int(OS.get_environment("BOT_DIFF")) if OS.get_environment("BOT_DIFF") != "" else 0, [], [], OS.get_environment("BOT_QUICK") != "")
	if OS.get_environment("BOT_ACT3") != "" or OS.get_environment("BOT_ENDLESS") != "":
		var big: Array[Merc] = []
		for k in 5: big.append(Merc.new(MercTypes.LINES[MercTypes.LINES.keys()[k]][4], "古参%d" % k))
		Battle.party = big; Run.gold = 800; Run.act = 2; Run.provisions = []
		if OS.get_environment("BOT_ACT3") != "": TrueCalamity.begin(true)
		else: Endless.start(); Run.act = TrueCalamity.ACT
		Run.place = "camp"
	change_scene_to_file("res://camp.tscn")
	var start:= Time.get_ticks_msec()
	scene_since = start
	last_scene = ""
	while Time.get_ticks_msec() - start < minutes * 60000.0:
		for i in 4:
			await process_frame
			if Battle.party.size() != seen_party:
				say("PARTY %d -> %d scene %s place %s names %s leave %s gold %d last %s" % [seen_party, Battle.party.size(), current_scene.scene_file_path if current_scene else "-", Run.place, Battle.party.map(func(m): return m.display_name), Run.wage_leave_names, Run.gold, last_press]); seen_party = Battle.party.size()
		var sc = current_scene
		if sc == null:
			continue
		var name:= String(sc.get_script().resource_path.get_file()) if sc.get_script() else String(sc.name)
		if name != last_scene:
			scenes_seen[name] = int(scenes_seen.get(name, 0)) + 1
			last_scene = name
			scene_since = Time.get_ticks_msec()
		if Time.get_ticks_msec() - scene_since > (240000 if name == "battle.gd" else 60000):
			say("STUCK in " + name)
			if name == "battle.gd":
				say("  locked=%s acting_enemy=%s acting_merc=%s over=%s discard_pending=%s enemy_phase=%s turn=%d" % [sc.get("input_locked"), sc.get("acting_enemy"), sc.get("acting_merc"), sc.battle_over, sc.get("discard_pending"), sc.get("enemy_phase"), sc.turn_number])
				for i in sc.hand.size():
					var inst = sc.hand[i]
					say("  hand %d %s owner=%s cost=%d block=[%s]" % [i, inst.data.resource_path.get_file(), inst.owner.display_name if inst.owner else "-", sc.card_cost(inst), sc.card_block_reason(inst.data, inst.owner) if inst.owner else ""])
				say("  msg=" + String(sc.message_label.text) if sc.get("message_label") else "")
				var t0 = sc.turn_number
				sc.end_turn()
				for i in 600: await process_frame
				say("  forced end_turn: turn %d -> %d" % [t0, sc.turn_number])
				for n in root.find_children("*", "Control", true, false):
					if n.is_visible_in_tree() and (n as CanvasItem).z_index >= 50 and n is Control and (n as Control).size.x > 300:
						say("  overlay " + str(n.get_path()) + " z=" + str(n.z_index))
			shot(OS.get_environment("OVOUT") + "/stuck_%s.png" % id)
			break
		if name == "battle.gd" and not sc.battle_over:
			for m in sc.mercs:
				if m.hp > 0:
					if not m.has_meta("bot_hp"):
						m.set_meta("bot_hp", true)
						m.add_max_hp(400)
					m.hp = m.max_hp
		if name == "battle.gd":
			if sc.battle_over:
				if sc.get("run_over") and (sc.get("cleared") or String(sc.result_label.text).contains("退け")):
					say("CLEARED act=%d battles=%d result=%s" % [Run.act, battles, String(sc.result_label.text)])
					shot(OS.get_environment("OVOUT") + "/clear_%s.png" % origin)
					break
				if sc.get("run_over"):
					say("RUN OVER after battles=%d result=%s" % [battles, String(sc.result_label.text)])
					var alive = sc.mercs.filter(func(m): return not m.is_dead()).map(func(m): return "%s %d/%d" % [m.display_name, m.hp, m.max_hp])
					say("mercs alive=" + str(alive) + " all=" + str(sc.mercs.map(func(m): return "%s %d/%d key=%s" % [m.display_name, m.hp, m.max_hp, m.keystone])))
					shot(OS.get_environment("OVOUT") + "/over_%s.png" % origin)
					for e in sc.battle_log.entries.slice(-25):
						say("  LOG " + str(e))
					break
				await press_some(sc)
			else:
				await play_battle(sc)
			continue
		if name == "map_screen.gd" and not has_popup(sc):
			var here:= WorldMap.current()
			var nexts: Array = sc.next_of(here) if not here.is_empty() else []
			if here.is_empty():
				nexts = Run.map["rows"][0]
			nexts = nexts.filter(func(n): return WorldMap.can_go(n))
			if nexts.is_empty():
				await press_some(sc)
			else:
				var n = nexts[randi() % nexts.size()]
				say("map act%d -> %s row %s" % [Run.act, String(n.get("kind", "")), str(n.get("row", -1))])
				sc.go(n)
				for i in 20: await process_frame
			continue
		if name == "camp.gd" and not Run.cargo_waiting.is_empty():
			Run.cargo_waiting = []
			change_scene_to_file("res://camp.tscn")
			for i in 20: await process_frame
			continue
		if name == "camp.gd" and sc.get_node_or_null("DailyHire") != null:
			say("daily hire party=%d" % Battle.party.size())
			sc.get_node("DailyHire").find_child("DailyHireYes", true, false).pressed.emit()
			for i in 20: await process_frame
			if sc.get_node_or_null("DailyHire") != null:
				sc.get_node("DailyHire").find_child("DailyHireNo", true, false).pressed.emit()
			for i in 20: await process_frame
			continue
		if name == "camp.gd":
			sane("camp act%d row%s" % [Run.act, str(Run.map_pos)])
			if OS.get_environment("BOT_SAVE") != "" and not has_popup(sc) and not sc.has_meta("bot_saved"):
				sc.set_meta("bot_saved", true)
				save_check(Run.place if Run.place != "" else "camp")
				var fresh: Array = [false]
				change_scene_to_file("res://camp.tscn")
				for i in 12: await process_frame
				if current_scene != null: current_scene.set_meta("bot_saved", true)
				continue
			if OS.get_environment("BOT_MONKEY") != "" and int(sc.get_meta("bot_monkey", 0)) < int(OS.get_environment("BOT_MONKEY")):
				sc.set_meta("bot_monkey", int(sc.get_meta("bot_monkey", 0)) + 1)
				await monkey(sc)
				continue
		if name == "camp.gd" and not has_popup(sc) and Time.get_ticks_msec() - scene_since > 1500:
			if sc.has_method("open_map") and not sc.get("left_for_map"):
				sc.open_map()
				for i in 20: await process_frame
				continue
		# 出来事の結果のページで足踏みしたら、「先へ」（_leave）を押す
		if name == "journal_screen.gd" and Time.get_ticks_msec() - scene_since > 20000 and sc.has_method("_leave"):
			for n in root.find_children("*", "ColorRect", true, false):
				if String(n.name).begins_with("Ledger") or n.get_script() != null and String(n.get_script().resource_path).contains("ledger"):
					n.queue_free()
			sc._leave()
			scene_since = Time.get_ticks_msec() - 15000
			for i in 20: await process_frame
			continue
		if name in ["title.gd", "setup.gd", "records.gd", "base_screen.gd", "base_camp.gd"]:
			say("ENDED at " + name + " battles=%d" % battles)
			break
		await press_some(sc)
	say("BAD " + JSON.stringify(bad) + " saves=%d" % saves)
	bad = {}; saves = 0
	say("DONE battles=%d clicks=%d act=%d scenes=%s" % [battles, clicks, Run.act, JSON.stringify(scenes_seen)])

# 野営・町を、でたらめに押す（店を開く・買う・売る・雇う・並び替える など）
var monkey_log: PackedStringArray = []
func monkey(sc) -> void:
	if Market.in_town() and randi() % 4 == 0 and sc.has_method("open_store"):
		var tabs: Array = ["tavern", "buy", "sell", "smith", "heal", "dojo", "arms", "goods", "trade"]
		var tab: String = tabs.pick_random()
		if Market.town_has(tab): sc.open_store(tab)
	elif randi() % 5 == 0:
		for v in sc.find_children("*", "", true, false):
			if v.has_method("show_mode"): v.show_mode(["party", "gear", "fit", "cargo"].pick_random()); break
	var list: Array = []
	var no:= ["GiveUp", "ToTitle", "Corner", "Options", "Erase", "Quit", "Language", "UiSwitch", "Dev", "Admin"]
	var words:= ["タイトル", "あきらめ", "オプション", "旧UI", "新UI", "English", "Discord", "全画面", "開発"]
	var top:= -99999
	for b in root.find_children("*", "BaseButton", true, false):
		if not b.is_visible_in_tree() or b.disabled or no.any(func(w): return String(b.name).contains(w)): continue
		var txt:= String(b.text) if "text" in b else ""
		if words.any(func(w): return txt.contains(w)): continue
		var z:= 0; var p: Node = b; var skip:= false
		while p != null:
			if p is CanvasItem: z += p.z_index
			if p is CanvasLayer: z += 1000 * p.layer
			if String(p.name).contains("OptionsCorner"): skip = true
			p = p.get_parent()
		if skip: continue
		top = maxi(top, z); list.append([z, b, txt])
	list = list.filter(func(e): return e[0] == top)
	var cl:= clickables()
	if not cl.is_empty() and randi() % 3 == 0:
		var c: Control = cl.pick_random()
		await click_at(c.get_global_rect().get_center())
	elif not list.is_empty():
		var e: Array = list.pick_random()
		monkey_log.append(String(e[1].name) + ":" + String(e[2]).left(12))
		if OS.get_environment("BOT_TRACE") != "": say("  mk " + monkey_log[-1])
		e[1].pressed.emit()
	clicks += 1
	for i in 6: await process_frame

func has_popup(sc: Node) -> bool:
	return buttons(sc).any(func(b): return b.get_meta("bot_popup", false))

func play_battle(b) -> void:
	if b.get("input_locked") or b.get("acting_enemy") != null:
		return
	# 速く回す：敵をすぐ倒す（戦闘の中身ではなく、画面の流れとエラーを確かめる）
	if OS.get_environment("BOT_KILL") != "":
		for e in b._living_enemies():
			e.block = 0; e.armor = 0; e.hp = 0
		b._resolve_deaths()
		b._check_battle_end()
		for i in 10: await process_frame
		if b.battle_over:
			battles += 1
			return
	if int(b.get("selected_card")) >= 0:
		b.selected_card = -1
	# 長引いた戦闘は早く終わらせる（流れの確かめが目的。12ターンを過ぎたら敵を弱らせる）
	if b.turn_number > 6:
		for e in b._living_enemies():
			e.hp = mini(e.hp, 1); e.block = 0; e.armor = 0
	pass
	if b.get("_bot_turn") == null: pass
	var tried:= false
	for i in b.hand.size():
		var inst = b.hand[i]
		if inst.owner == null or inst.data.unplayable: continue
		if b.card_block_reason(inst.data, inst.owner) != "": continue
		if b.card_cost(inst) > b.energy: continue
		var foes = b._living_enemies()
		if foes.is_empty(): return
		var targets: Array = foes.duplicate()
		targets.append(null)
		for tgt in targets:
			var before = b.hand.size()
			var e_before = b.energy
			b.play_card(i, tgt, null if tgt != null else (b.mercs.filter(func(m): return not m.is_dead())[0] if not b.mercs.is_empty() else null))
			await wait_free(b)
			if b.battle_over: return
			if int(b.get("selected_card")) >= 0:
				b.selected_card = -1
			if b.hand.size() != before or b.energy != e_before:
				return
	if b.battle_over: return
	# 選ぶ小窓が出ていたら押す（同じターンに 3回まで）
	if buttons(b).size() > 0 and has_popup(b) and int(b.get_meta("bot_pops_%d" % b.turn_number, 0)) < 3:
		b.set_meta("bot_pops_%d" % b.turn_number, int(b.get_meta("bot_pops_%d" % b.turn_number, 0)) + 1)
		await press_some(b)
		return
	var t = b.turn_number
	b.end_turn()
	battles += 0
	var s:= Time.get_ticks_msec()
	while b.turn_number == t and not b.battle_over and Time.get_ticks_msec() - s < 20000:
		await process_frame
	if b.battle_over: battles += 1

func wait_free(b) -> void:
	var s:= Time.get_ticks_msec()
	while b.get("input_locked") and Time.get_ticks_msec() - s < 8000:
		await process_frame
	for i in 3: await process_frame

func buttons(sc: Node) -> Array:
	var out: Array = []
	var vp:= Rect2(Vector2.ZERO, Vector2(1280, 720))
	for n in root.find_children("*", "BaseButton", true, false):
		var b: BaseButton = n
		if not b.is_visible_in_tree() or b.disabled: continue
		var r:= b.get_global_rect()
		if r.size.x < 4 or not vp.intersects(r): continue
		var txt:= String(b.text) if "text" in b else ""
		if BAD_WORDS.any(func(w): return txt.contains(w)): continue
		if ["GiveUp", "ToTitle", "Corner", "Options", "EraseRecords", "QuitBet", "Tab_", "Language_", "UiSwitch", "Glossary", "Codex", "Keys"].any(func(w): return String(b.name).contains(w)): continue
		if txt.strip_edges() == "" and not (b.name.contains("Pick") or b.name == "Press" or b.name.contains("Choice") or b.name.contains("Card") or b.name.contains("Fate") or b.name.contains("Entry") or b.name.contains("Option")): continue
		# いちばん上の層にある物を選ぶ（小窓の後ろは押さない）
		var z:= 0
		var p: Node = b
		while p != null:
			if p is CanvasItem: z += (p as CanvasItem).z_index
			if p is CanvasLayer: z += 1000 * (p as CanvasLayer).layer
			p = p.get_parent()
		b.set_meta("bot_z", z)
		b.set_meta("bot_popup", z > 0)
		out.append(b)
	if out.is_empty(): return out
	var top:= -99999
	for b in out: top = maxi(top, int(b.get_meta("bot_z")))
	return out.filter(func(b): return int(b.get_meta("bot_z")) == top)

func clickables() -> Array:
	var out: Array = []
	var vp:= Rect2(Vector2.ZERO, Vector2(1280, 720))
	for n in root.find_children("*", "Control", true, false):
		var c: Control = n
		if c is BaseButton or not c.is_visible_in_tree() or c.mouse_filter != Control.MOUSE_FILTER_STOP: continue
		if c.get_signal_connection_list("gui_input").is_empty(): continue
		var r:= c.get_global_rect()
		if r.size.x < 30 or r.size.y < 30 or r.size.x > 1000 or not vp.encloses(r): continue
		out.append(c)
	return out

func click_at(pos: Vector2) -> void:
	var ev:= InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = true; ev.position = pos; ev.global_position = pos
	root.push_input(ev)
	await process_frame
	var up:= ev.duplicate(); up.pressed = false
	root.push_input(up)
	for i in 6: await process_frame

func press_some(sc: Node) -> void:
	for n in root.find_children("*", "Control", true, false):
		if n.get_script() != null and String(n.get_script().resource_path).ends_with("lord_screen.gd") and n.is_visible_in_tree():
			n._decide(randi() % 3)
			clicks += 1
			for i in 10: await process_frame
			return
	var list:= buttons(sc)
	var good:= list.filter(func(b): return GOOD_WORDS.any(func(w): return String(b.text).contains(w)))
	var cl:= clickables()
	if good.is_empty() and not cl.is_empty() and randi() % 2 == 0:
		var c: Control = cl[randi() % cl.size()]
		clicks += 1
		await click_at(c.get_global_rect().get_center())
		return
	if list.is_empty():
		# ボタンが無い：画面をクリック（語りを進める）
		var ev:= InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = true; ev.position = Vector2(640, 400)
		root.push_input(ev)
		var up:= ev.duplicate(); up.pressed = false
		root.push_input(up)
		for i in 6: await process_frame
		return
	var pick: BaseButton = null
	for w in GOOD_WORDS:
		for b in list:
			if String(b.text).contains(w):
				pick = b; break
		if pick != null: break
	if pick == null:
		pick = list[randi() % list.size()]
	# 出来事の選択肢は、同じ行を 2度押すと決まる
	var presses:= list.filter(func(b): return String(b.name) == "Press")
	if not presses.is_empty() and good.is_empty():
		var hit: BaseButton = presses[randi() % presses.size()]
		var at:= hit.get_global_rect().get_center()
		hit.pressed.emit()
		for i in 6: await process_frame
		for again in buttons(sc):
			if String(again.name) == "Press" and again.get_global_rect().has_point(at):
				again.pressed.emit()
				break
		clicks += 1
		for i in 10: await process_frame
		return
	clicks += 1
	if clicks % 25 == 0:
		say("click %d [%s] %s" % [clicks, String(pick.text).replace("\n", " ").left(30), pick.name])
	last_press = String(pick.name) + ":" + String(pick.text if "text" in pick else "")
	pick.pressed.emit()
	for i in 8: await process_frame


# ---- 文字の重なりを探す
var ov_seen:= {}
var ov_wait:= 0
var ov_last:= ""
func ov_tick() -> void:
	ov_wait += 1
	if ov_wait % 7 != 0: return
	ov_scan()

func text_of(c: Control) -> String:
	if c is Label: return (c as Label).text
	if c is RichTextLabel: return (c as RichTextLabel).get_parsed_text()
	if c is Button: return (c as Button).text
	return ""

# 字が実際にある四角
func ink(c: Control) -> Rect2:
	var r:= c.get_global_rect(); var sc:= c.get_global_transform().get_scale()
	if c is Label:
		var l:= c as Label; var out:= Rect2(); var first:= true
		var f:= l.get_theme_font("font"); var fs:= l.get_theme_font_size("font_size")
		if l.label_settings != null: f = l.label_settings.font if l.label_settings.font != null else f; fs = l.label_settings.font_size
		var lines:= maxi(l.get_visible_line_count(), 1); var h:= minf(l.get_line_height() * lines, l.size.y if l.clip_text else 99999.0)
		var w:= 0.0
		for part in l.text.split("\n"): w = maxf(w, f.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF or l.clip_text: w = minf(w, l.size.x)
		var x:= 0.0
		if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER: x = (l.size.x - w) / 2
		elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT: x = l.size.x - w
		var y:= 0.0
		if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER: y = (l.size.y - h) / 2
		elif l.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM: y = l.size.y - h
		out = Rect2(x, y, w, h); return Rect2(r.position + out.position * sc, out.size * sc)
	if c is RichTextLabel:
		var t:= c as RichTextLabel; var w:= minf(t.get_content_width(), t.size.x); var h:= minf(t.get_content_height(), t.size.y if t.clip_contents else 99999.0)
		return Rect2(r.position + Vector2((t.size.x - w) / 2 if t.text.contains("[center]") or t.horizontal_alignment == 1 else 0.0, 0) * sc, Vector2(w, h) * sc)
	var b:= c as Button; var bf:= b.get_theme_font("font"); var s2:= bf.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size"))
	s2.x = minf(s2.x, b.size.x)
	return Rect2(r.position + (b.size - s2) / 2 * sc, s2 * sc)

func solid(c: Control) -> bool:
	if c is ColorRect: return (c as ColorRect).color.a * c.get_modulate().a > 0.5
	var box: StyleBox = null
	if c is Panel or c is PanelContainer: box = c.get_theme_stylebox("panel")
	elif c is Button: box = c.get_theme_stylebox("normal")
	return box is StyleBoxFlat and (box as StyleBoxFlat).bg_color.a > 0.5 and (box as StyleBoxFlat).draw_center

var ov_items: Array = []
func ov_walk(n: Node, layer: int, z: int, clip: Rect2, a: float) -> void:
	if n is CanvasLayer:
		if not n.visible: return
		layer = n.layer
	if n is CanvasItem:
		if not n.visible: return
		z = (z if n.z_as_relative else 0) + n.z_index; a *= n.modulate.a
		if a < 0.3: return
	if n is Control:
		var c:= n as Control; var txt:= text_of(c).strip_edges()
		if solid(c): ov_items.append({ "k": "p", "r": c.get_global_rect().intersection(clip), "l": layer, "z": z, "o": ov_items.size(), "n": c })
		if txt != "" and c.self_modulate.a * a > 0.35:
			var r:= ink(c).intersection(clip)
			cut_check(c, txt, clip)
			if r.size.x > 3 and r.size.y > 3: ov_items.append({ "k": "t", "r": r, "l": layer, "z": z, "o": ov_items.size(), "n": c, "t": txt })
		if c.clip_contents or c is ScrollContainer: clip = clip.intersection(c.get_global_rect())
	for k in n.get_children(): ov_walk(k, layer, z, clip, a)

func ov_scan() -> void:
	if current_scene == null: return
	var key0:= String(current_scene.get_script().resource_path.get_file()) if current_scene.get_script() else ""
	ov_items = []; ov_walk(root, 0, 0, Rect2(0, 0, 1280, 720), 1.0)
	ov_items.sort_custom(func(x, y): return [x.l, x.z, x.o] < [y.l, y.z, y.o])
	for i in ov_items.size():
		var A: Dictionary = ov_items[i]
		if A.k != "t": continue
		var hidden:= false
		for j in range(i + 1, ov_items.size()):
			var P: Dictionary = ov_items[j]
			if P.k == "p" and not P.n.is_ancestor_of(A.n) and P.r.grow(1).encloses(A.r): hidden = true; break
		if hidden: continue
		for j in range(i + 1, ov_items.size()):
			var B: Dictionary = ov_items[j]
			var m: Rect2 = A.r.intersection(B.r)
			if m.size.x < 5 or m.size.y < (7 if B.k == "t" else 5): continue
			if B.n.is_ancestor_of(A.n) or A.n.is_ancestor_of(B.n): continue
			# 上の字が自分の板に乗っているなら、板のほう（かくす）で数える
			var kind:= "重なり" if B.k == "t" else "隠れ"
			if B.k == "t":
				var on_panel:= false
				for q in range(i + 1, j):
					if ov_items[q].k == "p" and not ov_items[q].n.is_ancestor_of(A.n) and ov_items[q].r.encloses(m): on_panel = true
				if on_panel: continue
			var clean:= func(v: Node) -> String: return String(v.get_parent().name if String(v.name).begins_with("@") else v.name).replace("@", "")
			var rx:= RegEx.create_from_string("[0-9]+")
			var key:= rx.sub("%s|%s|%s|%s" % [key0, kind, clean.call(A.n), clean.call(B.n)], "", true)
			ov_seen[key] = int(ov_seen.get(key, 0)) + 1
			# 動いている途中の一瞬は数えない：3回続けて見えたら書く
			if ov_seen[key] == 3:
				var file:= OS.get_environment("OVOUT") + "/%s_%d.png" % [key0.get_basename(), ov_seen.size()]
				if DisplayServer.get_name() != "headless":
					var img:= root.get_texture().get_image(); img.fill_rect(Rect2i(m.grow(6).position, Vector2i(int(m.size.x) + 12, 3)), Color.MAGENTA); img.save_png(file)
				print("OV %s 「%s」と「%s」 %s %s %s" % [key, A.t.replace("\n", "/").left(22), (B.t.replace("\n", "/").left(22) if B.k == "t" else "板"), m, A.n.get_path(), file.get_file()])


func rich_party() -> void:
	var big: Array[Merc] = []
	for k in 5: big.append(Merc.new(MercTypes.LINES[MercTypes.LINES.keys()[k]][[1, 2, 0, 1, 0][k]], ["アルブレヒト", "フリードリヒ", "バルドゥイン", "ディートリヒ", "エンゲルベルト"][k])); if OS.get_environment("MENDSHOT") != "": big[-1] = Merc.new(MercTypes.LINES[MercTypes.LINES.keys()[k]][0], "団員%d" % k)
	Battle.party = big; Run.gold = 1234; Run.provisions = []; Run.edict_shown = true
	seed(int(OS.get_environment("BOT_SEED")))
	var gear: Array = Equipment.ITEMS.keys().filter(func(g): return not Equipment.retired(g) and not Equipment.ITEMS[g].get("unique", false)); gear.shuffle(); Run.stash = gear.slice(0, 8)
	var f: Array = Fittings.FITTINGS.keys(); f.shuffle(); Run.fittings = f.slice(0, 9)
	var su: Array = Supplies.SUPPLIES.keys().filter(func(g): return not String(g).begins_with("origin")); su.shuffle(); Run.supplies = su.slice(0, 8)
	for m in big:
		if not Run.stash.is_empty(): m.hp = maxi(m.hp - 5, 1)
		m.merit = 9

func back_to(scene: String) -> void:
	change_scene_to_file(scene)
	for i in 40: await process_frame

func tour(kind: String) -> void:
	Records._ensure_loaded(); origin = kind; seed(int(OS.get_environment("BOT_SEED")))
	if kind == "title":
		Records.unlock_everything()
		for round_n in 30:
			await back_to("res://title.tscn")
			for k in 14:
				if current_scene == null: break
				await monkey(current_scene)
				for i in 24: await process_frame
		return
	Battle.new_run("survivors", 3); rich_party()
	if kind in ["lord", "spoils"]:
		for k in 14:
			if kind == "spoils": Run.act = 1; WorldMap.start_act(1)
			Run.place = "camp"; Run.provisions = []
			if kind == "lord": Run.provisions = Provisions.roll(Battle.party)
			else:
				var ids: Array = Supplies.SUPPLIES.keys().filter(func(q): return Supplies.text_of(q).length() > 30); ids.shuffle()
				Run.provisions = [{ "drop": ids[0] }, { "drop": ids[1] }, { "drop": ids[2] }]
			await back_to("res://camp.tscn")
			for which in 3:
				var sc:= root.find_child("LordScreen", true, false)
				if sc == null: continue
				sc.call("_light", which) if sc.has_method("_light") else null
				if not sc.has_method("_light"):
					sc.chosen = -1; sc._press(which)
				for i in 30: await process_frame
		return
	var tabs: Array = ["tavern", "buy", "sell", "smith", "heal", "dojo", "arms", "goods", "trade"]
	for round_n in 24:
		Run.place = "site"
		WorldMap.start_act(round_n % 3); Run.act = round_n % 3
		var spot:= [-1, 0]
		for r in Run.map["rows"].size():
			for c in Run.map["rows"][r].size():
				if Run.map["rows"][r][c].get("kind", "") == kind: spot = [r, c]
		Run.map_pos = spot; rich_party()
		await back_to("res://camp.tscn")
		var sc = current_scene
		if kind == "town" and sc != null and sc.has_method("open_store") and Market.in_town():
			var tab: String = tabs[round_n % tabs.size()]
			if Market.town_has(tab): sc.open_store(tab)
		for i in 24: await process_frame
		for k in 9:
			if current_scene == null: break
			await monkey(current_scene)
			for i in 24: await process_frame


# 字が途中で切れている：箱より中身が高い／はみ出して見えない
func cut_check(c: Control, txt: String, clip: Rect2) -> void:
	var lost:= 0.0
	if c is RichTextLabel and not (c as RichTextLabel).scroll_active:
		var over: float = (c as RichTextLabel).get_content_height() - c.size.y
		if c.clip_contents and over > 4.0: lost = over
	if c is Label:
		var l:= c as Label
		if l.clip_text or l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
			if l.autowrap_mode != TextServer.AUTOWRAP_OFF and l.get_line_count() > l.get_visible_line_count(): lost = 10.0 * (l.get_line_count() - l.get_visible_line_count())
			elif l.autowrap_mode == TextServer.AUTOWRAP_OFF and l.get_theme_font("font").get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x > l.size.x + 3.0: lost = 9.0
	if lost == 0.0:
		var p: Node = c.get_parent(); var scrolled:= false
		while p != null:
			if p is ScrollContainer: scrolled = true
			p = p.get_parent()
		if not scrolled:
			var r:= ink(c); var seen:= r.intersection(clip)
			if seen.size.x > 3 and seen.size.y > 3 and (r.size.y - seen.size.y > 4.0 or r.size.x - seen.size.x > 6.0): lost = 8.0
	if lost <= 0.0: return
	var key0:= String(current_scene.get_script().resource_path.get_file()) if current_scene.get_script() else ""
	var who:= String(c.get_parent().name if String(c.name).begins_with("@") else c.name).replace("@", "")
	var key:= RegEx.create_from_string("[0-9]+").sub("%s|切れ|%s|%s" % [key0, who, String(c.get_parent().get_parent().name).replace("@", "")], "", true)
	ov_seen[key] = int(ov_seen.get(key, 0)) + 1
	if ov_seen[key] == 3:
		var file:= OS.get_environment("OVOUT") + "/%s_%d.png" % [key0.get_basename(), ov_seen.size()]
		var img:= root.get_texture().get_image(); var gr:= c.get_global_rect()
		img.fill_rect(Rect2i(Vector2i(maxf(gr.position.x, 0), maxf(gr.end.y - 3, 0)), Vector2i(int(minf(gr.size.x, 1200)), 3)).intersection(Rect2i(0, 0, 1280, 720)), Color.MAGENTA); img.save_png(file)
		print("OV %s 「%s」 %s %s" % [key, txt.replace("\n", "/").left(40), c.get_path(), file.get_file()])
		if c is Label: print("R 箱 ", c.size, " 行 ", c.get_line_count(), "/", c.get_visible_line_count(), " 行高 ", c.get_line_height(), " 間 ", c.get_theme_constant("line_spacing"), " 字 ", c.get_theme_font_size("font_size"), " つなぎ ", c.resized.get_connections().size(), " 失 ", lost)
