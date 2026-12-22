class_name BetFight
extends RefCounted
# 賭け試合の1戦を、今の戦闘画面で戦う（管理者モードだけの試作）。
# - 出した団の傭兵（遠征の記録から作り直したもの）で、仮の相手の団（bet_mock.json の顔ぶれ）と戦う。
# - HP は両方とも ui_config.json の bet.hp_multiplier 倍、装甲は bet.armor_multiplier 倍。
# - 戦闘の印は Run.contract["bet2"]。戦闘が終わると、結果を記録して賭け試合の画面へ戻る。
# - 起き上がり耐性（気絶が解けた傭兵は、次の自分の番が終わるまで気絶しない）は、この戦闘の中だけで有効。

const Battle:= preload("res://scripts/battle.gd")

# 戦闘の中で、起き上がり耐性を持っている傭兵（Merc → 残りの「自分の番の終わり」の数）
static var wake_guard:= {}


# ---------------------------------------------------------------- 遠征と闘技場のデータを分ける
# 闘技場の試合のあいだだけ、途中セーブと戦闘の手の記録を闘技場用のファイルに切り替える。
# こうしておけば、遠征の途中で闘技場に入っても、遠征のセーブは消えない（あとで「遠征の続きへ」で戻れる）
static var arena_paths:= false
static var _kept_paths:= {}


static func use_arena_paths() -> void:
	if arena_paths:
		return
	_kept_paths = { "save": SaveGame.path, "seed": BattleSeed.path, "moves": BattleSeed.moves_path }
	SaveGame.path = String(_kept_paths["save"]).get_basename() + "_arena.dat"
	BattleSeed.path = String(_kept_paths["seed"]).get_basename() + "_arena.dat"
	BattleSeed.moves_path = String(_kept_paths["moves"]).get_basename() + "_arena.dat"
	arena_paths = true


static func use_expedition_paths() -> void:
	if not arena_paths:
		return
	SaveGame.path = String(_kept_paths.get("save", SaveGame.path))
	BattleSeed.path = String(_kept_paths.get("seed", BattleSeed.path))
	BattleSeed.moves_path = String(_kept_paths.get("moves", BattleSeed.moves_path))
	arena_paths = false


static func start(opp: Dictionary, tree: SceneTree) -> bool:
	use_arena_paths()
	var team_view:= BetData.team(String(BetData.run().get("team", "")))
	# 相手は、仮の対戦相手の団（山札・手札を持つゴースト）。前の「遠征の敵の型」の相手は使わない
	var theirs:= BetData.offer_team(String(opp.get("mock_id", "")))
	if team_view.is_empty() or theirs.is_empty():
		return false
	var foes:= FriendData.mirror_members(theirs)
	# 試合の途中で再読み込みしたとき：試合を始めたときの乱数の種と、それからの手の記録を残しておき、
	# 同じ種で同じ手を打ち直して、再読み込みの直前と同じ所に戻す（結果が変わらないように）
	var resume:= is_live()
	var kept_seed: Variant = Vault.read(BattleSeed.path) if resume else null
	var kept_moves: Variant = Vault.read(BattleSeed.moves_path) if resume else null
	Battle.new_run(String(team_view["origin"]), int(team_view["difficulty"]))
	if kept_seed is Dictionary:
		Vault.write(BattleSeed.path, kept_seed)
		if kept_moves is Dictionary:
			Vault.write(BattleSeed.moves_path, kept_moves)
	var mult:= hp_mult()
	var party: Array[Merc] = []
	var members: Array = team_view.get("members", [])
	# ごほうび「控えに回す」で休む傭兵（この1試合だけ）
	var bench:= int(BetData.run().get("bench", -1))
	var fighting: Array = []
	for i in members.size():
		if i == bench and members.size() > 1:
			continue
		fighting.append(i)
		# 団の写しから作り、取ったごほうびを当てる（試合の強さもここで）
		var merc:= BetBoons.run_merc(i, members[i], int(team_view["difficulty"]))
		# 減った HP と装甲は前の試合から持ち越す（状態は、作り直した傭兵なので毎試合消えている）
		var now:= BetData.member_state(i, merc.max_hp, merc.max_armor())
		# 前の試合で倒れた傭兵は、もう戻らない（試合に出さない）
		if int(now["hp"]) <= 0 and not bool(BetData.cfg("between_matches.fallen_merc_returns", false)):
			fighting.erase(i)
			continue
		merc.hp = int(now["hp"])
		merc.set_lost(merc.max_armor() - int(now["armor"]))
		merc.armor = int(now["armor"])
		party.append(merc)
	Battle.party = party
	BetData.run()["fighting"] = fighting
	# 前の試合で装備の技を使った傭兵は、この試合ではその技を使えない（bet.skill_cooldown）
	var skill_cd: Array = []
	var cd: Dictionary = BetData.run().get("skill_cd", {})
	if BetData.cfg("skill_cooldown", true) and int(cd.get("fight", -1)) == BetData.run().get("results", []).size():
		for one in cd.get("used", []):
			var at:= fighting.find(int(one[0]))
			if at >= 0:
				skill_cd.append([at, String(one[1])])
	# 挑戦の中の前の試合までの戦いの記録を引き継ぐ（最後の「詳しい結果」で、挑戦ぜんぶの成績を見せる）
	if BetData.run().get("tally") is Dictionary:
		Run.tally = Dictionary(BetData.run()["tally"]).duplicate(true)
		Run.play_seconds = float(BetData.run().get("play_seconds", 0.0))
	Tally.enroll(party, true)
	# 自分の団の備品：選んだ3つを、この試合のあいだ持つ（いつもの備品の効果がそのまま効く）
	Run.supplies = Array(BetData.run().get("relics", [])).filter(func(id): return Supplies.SUPPLIES.has(String(id)))
	wake_guard = {}
	var encounter:= []
	for one in foes:
		encounter.append(Mirror.TYPE_ID)
	Run.contract = { "name": L.t("ui2.bet.title"), "faction": EnemyTypes.TYPES[Mirror.TYPE_ID].get("faction", ""), "encounter": encounter,
		"skulls": Contracts.NORMAL, "reward": 0, "merit": 0, "weapons": {}, "drops": {}, "mirror": foes,
		"bet2": { "pay": int(opp.get("pay", 0)), "hp_mult": foe_hp_mult(), "armor_mult": foe_armor_mult(), "wins": BetData.wins(), "fight": BetData.run().get("results", []).size() + 1,
			"team": String(opp.get("team", "")), "mock_id": String(theirs["id"]), "foe_supplies": Array(theirs.get("relics", [])).duplicate(),
			"my_hardship": int(team_view["difficulty"]), "foe_hardship": int(opp.get("difficulty", 0)) if opp.get("npc", false) else maxi(int(theirs.get("difficulty", 0)), int(theirs.get("veteran", 0))), "foe_veteran": int(theirs.get("veteran", 0)), "skill_cd": skill_cd } }
	Run.camp_state = {}
	Run.place = "battle"
	BetData.run()["phase"] = "arena"
	BetData.run()["live"] = String(theirs["id"])
	# サーバーからもらった種があれば、この試合の種はそれから決める（試合ごとに違う種）
	var net_seed:= int(Dictionary(BetData.run().get("net", {})).get("seed", 0))
	if net_seed > 0 and not resume:
		BattleSeed.fixed_seed = 1 + (hash([net_seed, BetData.run().get("results", []).size()]) & 0x7ffffffe)
	BetData.save()
	SceneSwap.go(tree, UI.BATTLE_SCENE)
	return true


# オプションの「この挑戦を諦める」：挑戦をここで終える（稼いだ金はそのまま、結果は今の勝ち負けで残す）。
# 試合の途中なら、その試合は記録せずに終える
static func quit_challenge(host: Node) -> void:
	if not BetData.in_run():
		return
	end_live()
	BattleSeed.fixed_seed = 0
	# 挑戦のリザルトを出してから終える（リザルトの「控え室へ」で挑戦を閉じる）
	BetData.run()["quit"] = true
	BetData.run()["phase"] = "done"
	BetData.save()
	if host.has_method("show_page") and String(host.get_script().resource_path).ends_with("bet_screen.gd"):
		host.call("show_page", "result")
		return
	SaveGame.erase()
	BattleSeed.clear()
	SceneSwap.go(host.get_tree(), UI2.BET_SCENE)


# 試合の途中（始めたが、まだ結果を書いていない）か
static func is_live() -> bool:
	return BetData.in_run() and String(BetData.run().get("live", "")) != "" and String(BetData.run().get("phase", "")) == "arena"


static func end_live() -> void:
	if BetData.in_run():
		BetData.run().erase("live")


# 友人戦：友人の団（団の写しコードから読んだもの）と戦う。相手は山札・手札を持つゴースト（GhostDeck）。
# HP は両方とも満タンから。金も名声も動かない。
static func start_friend(mine: Dictionary, theirs: Dictionary, tree: SceneTree) -> bool:
	use_arena_paths()
	var foes:= FriendData.mirror_members(theirs)
	if mine.get("members", []).is_empty() or foes.is_empty():
		return false
	Battle.new_run(String(mine.get("origin", "survivors")), int(mine.get("difficulty", 0)))
	var mult:= hp_mult()
	var party: Array[Merc] = []
	for member in mine.get("members", []):
		var merc:= BetData.merc_of(member)
		boost(merc, int(mine.get("difficulty", 0)))
		merc.hp = merc.max_hp
		merc.set_lost(0)
		merc.armor = merc.max_armor()
		party.append(merc)
	Battle.party = party
	Tally.enroll(party, true)
	# 自分の団の備品（団の備品から、写しと同じ選び方で3つ）
	Run.supplies = Array(mine.get("chosen_relics", [])) if not Array(mine.get("chosen_relics", [])).is_empty() else BetData.pick_relics(String(mine.get("id", mine.get("name", ""))), Array(mine.get("relics", [])) + Array(mine.get("supplies", [])), int(BetData.cfg("relic_max", 3)))
	Run.supplies = Run.supplies.filter(func(id): return Supplies.SUPPLIES.has(String(id)))
	wake_guard = {}
	var encounter:= []
	for one in foes:
		encounter.append(Mirror.TYPE_ID)
	FriendData.foe = theirs
	FriendData.ensure()
	FriendData.data["mine"] = mine
	FriendData.save()
	Run.contract = { "name": L.t("ui2.friend.title"), "faction": EnemyTypes.TYPES[Mirror.TYPE_ID].get("faction", ""), "encounter": encounter,
		"skulls": Contracts.NORMAL, "reward": 0, "merit": 0, "weapons": {}, "drops": {}, "mirror": foes,
		# 友人戦は、相手の団の HP・装甲だけを friend_*_multiplier 倍（ふつうは 3。自分の団は賭け試合と同じ倍率）
		"bet2": { "pay": 0, "hp_mult": friend_hp_mult(), "armor_mult": friend_armor_mult(), "wins": 0, "fight": 1, "team": String(theirs.get("name", "")), "friend": true,
			"my_hardship": int(mine.get("difficulty", 0)), "foe_hardship": maxi(int(theirs.get("difficulty", 0)), int(theirs.get("veteran", 0))), "foe_veteran": int(theirs.get("veteran", 0)),
			"foe_supplies": Array(theirs.get("relics", [])).duplicate() } }
	Run.camp_state = {}
	Run.place = "battle"
	SceneSwap.go(tree, UI.BATTLE_SCENE)
	return true


static func hp_mult() -> int:
	return maxi(int(BetData.cfg("hp_multiplier", 2)), 1)


static func armor_mult() -> int:
	return maxi(int(BetData.cfg("armor_multiplier", 2)), 1)


# 賭け試合の相手の団の倍率（HP・装甲）。自分の団は hp_mult・armor_mult のまま
static func foe_hp_mult() -> int:
	return maxi(int(BetData.cfg("foe_hp_multiplier", 3)), 1)


static func foe_armor_mult() -> int:
	return maxi(int(BetData.cfg("foe_armor_multiplier", 3)), 1)


# 友人戦の相手の団の倍率（HP・装甲）
static func friend_hp_mult() -> int:
	return maxi(int(BetData.cfg("friend_hp_multiplier", 3)), 1)


static func friend_armor_mult() -> int:
	return maxi(int(BetData.cfg("friend_armor_multiplier", 3)), 1)


# 試合のための傭兵の強さ：最大 HP と装甲を倍にする（両方の団で同じ）
static func boost(merc: Merc, difficulty: int = 0) -> void:
	merc.bonus_max_hp += merc.max_hp * (hp_mult() - 1)
	merc.max_hp = merc.type_max_hp() + merc.bonus_max_hp
	merc.bonus_armor += merc.max_armor() * (armor_mult() - 1)
	# 団の難しさ 1 につき、HP・装甲も 5% 上乗せ（切り上げ）
	var percent:= hardship_bonus(difficulty)
	if percent > 0:
		merc.bonus_max_hp += ceili(merc.max_hp * percent / 100.0)
		merc.max_hp = merc.type_max_hp() + merc.bonus_max_hp
		merc.bonus_armor += ceili(merc.max_armor() * percent / 100.0)


# 賭け試合・友人戦：団の難しさ 1 につき、あらゆる数字（HP・装甲・攻撃・ブロック）を上乗せ（ui_config の difficulty_bonus）
static func hardship_bonus(difficulty: int) -> int:
	return maxi(difficulty, 0) * int(Admin.cfg("difficulty_bonus.percent_per_level", 5))


# 能力ごとの上乗せ（%）。今はすべて同じ割合。並びは画面の内訳の並び
static func hardship_breakdown(difficulty: int) -> Array:
	var percent:= hardship_bonus(difficulty)
	return [["attack", percent], ["block", percent], ["hp", percent], ["armor", percent]]


static func hardship_percent(info: Dictionary, mine: bool) -> int:
	return hardship_bonus(int(info.get("my_hardship" if mine else "foe_hardship", 0)))


static func turn_limit() -> int:
	return int(BetData.cfg("turn_limit", 30))


# 敵（相手の団）の HP を倍にし、団の名前を付ける
# members: 相手が団の写しのときの顔ぶれ（FriendData.mirror_members）。そのときは、遠征の敵の強さの補正を使わず、
# 自分の団と同じく「傭兵の最大 HP・装甲 × 倍率」にする
static func setup_foes(enemies: Array, info: Dictionary, members: Array = []) -> void:
	var mult:= int(info.get("hp_mult", 1))
	var armor_times:= int(info.get("armor_mult", 1))
	for i in enemies.size():
		var enemy = enemies[i]
		if i < members.size():
			enemy.max_hp = int(members[i].get("max_hp", enemy.max_hp)) * mult
			enemy.armor = int(members[i].get("armor", enemy.armor)) * armor_times
			# 武器も傭兵と同じもの（武器のダメージ・種類の上乗せは、自分の団と同じ計算で入る）
			var weapon:= String(members[i].get("pack", {}).get("weapon", ""))
			if weapon != "" and Equipment.ITEMS.has(weapon):
				enemy.weapon = weapon
		else:
			enemy.max_hp *= mult
			enemy.armor *= armor_times
		# 相手の団の難しさ 1 につき、HP・装甲も 5% 上乗せ（切り上げ）
		var foe_percent:= hardship_percent(info, false)
		if foe_percent > 0:
			enemy.max_hp = ceili(enemy.max_hp * (100 + foe_percent) / 100.0)
			enemy.armor = ceili(enemy.armor * (100 + foe_percent) / 100.0)
		enemy.hp = enemy.max_hp
		enemy.base_armor = enemy.armor
		enemy.no_surrender = true
		# 仮の対戦相手：歴戦の猛者（バフ欄に上乗せの%を出す。上乗せそのものは団の難しさの上乗せで入る）
		if int(info.get("foe_veteran", 0)) > 0:
			enemy.statuses["veteran_foe"] = hardship_bonus(int(info["foe_veteran"]))


# 戦闘画面の背景を試合場にする（見出しは stage_text）
static func dress_battle(battle: Control, background: Control, info: Dictionary) -> void:
	# 試合の始まりの鐘（友人戦も同じ）
	Sfx.play_later("bell", 0.4)
	var stage_info:= BetData.arena_stage(int(info.get("wins", 0)))
	# 酒場の裏の試合場（柵と観客が見える絵）
	var art:= UI2.picture(UI2.ART + "arena/%s.png" % stage_info.get("bg", "arena_stage1"), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	art.name = "ArenaBackdrop"
	background.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


# 戦闘画面の左上の見出し：「酒場の賭け試合　N戦目　○○×」
static func stage_text(info: Dictionary) -> String:
	if info.get("friend", false):
		return L.t("ui2.friend.stage", { "team": info.get("team", "") })
	var marks:= ""
	for result in BetData.run().get("results", []):
		marks += "○" if result else "×"
	# 何戦目の右に、相手の団の名前
	return "%s　%s　%s　%s" % [L.t("ui2.bet.title"), L.t("ui2.bet.nth", { "n": info.get("fight", 1) }), L.t("ui2.bet.vs_team", { "team": info.get("team", "") }), marks]


# 戦闘が終わったとき（battle.gd の _finish_battle から呼ぶ）
# 自動テスト用：勝負がついたときに (battle, won) で呼ぶ。設定されていれば、結果の画面へは進まない
static var watch:= Callable()


static func finish(battle: Node, won: bool, info: Dictionary) -> void:
	if watch.is_valid():
		watch.call(battle, won)
		return
	wake_guard = {}
	var states: Array = []
	for merc in battle.start_order:
		states.append({ "hp": 0 if merc.is_dead() else maxi(merc.hp, 0), "armor": clampi(merc.armor, 0, merc.max_armor()),
			"max_hp": merc.max_hp, "max_armor": merc.max_armor() })
	BattleSeed.fixed_seed = 0
	# 賭け試合の手の記録を挑戦に残す（サーバーに送る。あとで打ち直して確かめるとき用）
	if not info.get("friend", false) and Net.enabled() and BetData.in_run():
		var kept: Array = BetData.run().get("net_moves", [])
		kept.append({ "seed": BattleSeed.base_seed, "moves": BattleSeed.moves.duplicate(true), "won": won })
		BetData.run()["net_moves"] = kept
	if info.get("friend", false):
		var their_hp: Array = []
		for enemy in battle.enemies:
			their_hp.append(0 if enemy.is_dead() else maxi(enemy.hp, 0))
		var my_hp: Array = states.map(func(one): return int(one["hp"]))
		FriendData.ensure()
		FriendData.note_fight(FriendData.data.get("mine", {}), FriendData.foe, won, int(battle.turn_number), my_hp, their_hp)
		BetData.last_line = L.t("ui2.friend.line_won" if won else "ui2.friend.line_lost")
	else:
		end_live()
		_log_fight(battle, won, info)
		# 休んだ傭兵がいたときは、団の顔ぶれの順に戻す（休んだ傭兵は前のまま）
		var fighting: Array = BetData.run().get("fighting", [])
		_note_skills_used(battle, fighting)
		if not fighting.is_empty() and fighting.size() == states.size():
			var full: Array = []
			var old: Dictionary = BetData.run().get("hp", {})
			var count: int = Array(BetData.team(String(BetData.run().get("team", ""))).get("members", [])).size()
			for i in count:
				var at:= fighting.find(i)
				full.append(states[at] if at >= 0 else old.get(i, {}))
			states = full
		BetData.run().erase("bench")
		BetData.store_party(states)
		after_fight(won, int(info.get("pay", 0)), bool(battle.escaped))
	SaveGame.erase()
	BattleSeed.clear()
	# 結果の帯：画面の上のほう（傭兵の名前や数字に重ならない所）に、枠つきで大きく
	var band:= PanelContainer.new()
	band.name = "ResultBand"
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var band_style:= StyleBoxFlat.new()
	band_style.bg_color = Color(0.08, 0.06, 0.05, 0.92)
	band_style.border_color = UI2.GOLD if won else Color("#a8322a")
	band_style.set_border_width_all(3)
	band_style.set_corner_radius_all(10)
	band_style.content_margin_left = 48
	band_style.content_margin_right = 48
	band_style.content_margin_top = 14
	band_style.content_margin_bottom = 14
	band_style.shadow_color = Color(0, 0, 0, 0.5)
	band_style.shadow_size = 10
	band.add_theme_stylebox_override("panel", band_style)
	var note:= UI2.label(BetData.last_line, 40, UI2.GOLD_TEXT if won else UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true)
	note.add_theme_constant_override("outline_size", 6)
	note.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	band.add_child(note)
	band.z_index = 50
	battle.add_child(band)
	band.reset_size()
	band.position = Vector2((battle.get_viewport_rect().size.x - band.size.x) / 2.0, 150.0)
	await battle.get_tree().create_timer(1.6).timeout
	SceneSwap.go(battle.get_tree(), UI2.FRIEND_SCENE if info.get("friend", false) else UI2.BET_SCENE)


# 挑戦のリザルト用に、この試合の記録を残す（相手・勝ち負け・手番・配当・傭兵ごとの与えた／受けたダメージなど）
static func _log_fight(battle: Node, won: bool, info: Dictionary) -> void:
	if not BetData.in_run():
		return
	var mercs:= {}
	var all: Dictionary = Tally.data().get("mercs", {})
	# 自分の団の傭兵だけ（相手の団の傭兵は数えない）
	var mine: Array = []
	for merc in battle.get("start_order") if battle.get("start_order") is Array else []:
		if merc is Merc:
			mine.append(merc.display_name)
	for key in all:
		if not mine.is_empty() and key not in mine:
			continue
		var one: Dictionary = all[key]
		# 戦いの記録は挑戦の試合をまたいで足していくので、この試合のぶんは「前の試合までの合計」を引いて出す
		var was: Dictionary = Dictionary(BetData.run().get("tally", {}).get("mercs", {})).get(key, {})
		mercs[String(one.get("called", key))] = { "dealt": int(one.get("dealt", 0)) - int(was.get("dealt", 0)), "kills": int(one.get("kills", 0)) - int(was.get("kills", 0)),
			"taken": int(one.get("taken", 0)) - int(was.get("taken", 0)), "guard": int(one.get("guard", 0)) - int(was.get("guard", 0)), "type_id": String(one.get("type_id", "")) }
	var log: Array = BetData.run().get("log", [])
	log.append({ "n": log.size() + 1, "team": String(info.get("team", "")), "won": won, "turns": int(battle.get("turn_number")) if battle.get("turn_number") != null else 0,
		"pay": int(info.get("pay", 0)) if won else 0, "forfeit": bool(battle.get("escaped")) if battle.get("escaped") != null else false, "mercs": mercs })
	BetData.run()["log"] = log
	# 挑戦の最後に「詳しい結果」（遠征の終わりと同じ画面）を出すため、戦いの記録と遊んだ時間を残しておく
	BetData.run()["tally"] = Run.tally.duplicate(true)
	BetData.run()["play_seconds"] = float(Run.play_seconds)


# この試合で装備の技を使った傭兵（団の顔ぶれの番号と、技の場所）を残す。次の試合では使えない
static func _note_skills_used(battle: Node, fighting: Array) -> void:
	var used: Array = []
	# 試合の始めから使えなかった技（前の試合で使ったもの）は、使ったうちに数えない
	var blocked: Array = Dictionary(Run.contract.get("bet2", {})).get("skill_cd", []).map(func(one): return "%d:%s" % [int(one[0]), String(one[1])])
	for k in battle.start_order.size():
		var member: int = int(fighting[k]) if k < fighting.size() else k
		var merc: Merc = battle.start_order[k]
		if merc in battle.used_skills and not blocked.has("%d:%s" % [k, Equipment.WEAPON]):
			used.append([member, Equipment.WEAPON])
		if merc in battle.used_armor_skills and not blocked.has("%d:%s" % [k, Equipment.ARMOR]):
			used.append([member, Equipment.ARMOR])
	# 「fight」は、この試合の番号（結果を記録する前の試合数 ＋ 1）
	BetData.run()["skill_cd"] = { "fight": BetData.run().get("results", []).size() + 1, "used": used }


# 結果を記録して、受付嬢の台詞を用意する
static func after_fight(won: bool, pay: int, forfeit: bool = false) -> void:
	end_live()
	BetData.note_result(won, pay)
	# 勝ち：20%、負け：全回復、降参：回復なし（bet.heal_on_*）。降参は負けとして数える
	BetData.recover_between("win" if won else ("forfeit" if forfeit else "loss"))
	var left:= int(BetData.cfg("loss_cap", 3)) - BetData.losses()
	BetData.last_line = L.t("ui2.bet.line_won", { "pay": pay }) if won else L.t("ui2.bet.line_lost", { "n": maxi(left, 0) })
	# 最初の挑戦者ボーナス：サーバーで先着 bet.first_challengers（100）人までの人に、最初の試合のあとで一度だけ
	var no:= int(BetData.data.get("challenger_no", 0))
	if no > 0 and no <= int(BetData.cfg("first_challengers", 100)) and not bool(BetData.data.get("first_bonus_paid", false)):
		BetData.data["first_bonus_paid"] = true
		var bonus:= int(BetData.cfg("first_challenger_bonus", 1000))
		RecruitData.gain(bonus)
		BetData.last_line += "\n" + L.t("ui2.bet.line_first_bonus", { "n": no, "gold": bonus })
	if won and BetData.wins() in [3, 7]:
		BetData.last_line += "\n" + L.t("ui2.bet.line_cheer_%d" % BetData.wins())
	if BetData.run().has("bonus"):
		BetData.last_line += "\n" + L.t("ui2.bet.line_bonus", { "gold": BetData.run()["bonus"] })


# ---------------------------------------------------------------- 起き上がり耐性

static func active() -> bool:
	return Run.contract.has("bet2") and bool(BetData.cfg("stun_wakeup_immunity.enabled", true))


# 朦朧が解けた傭兵：起き上がり耐性を付ける（battle.gd の end_turn から）
static func woke(mercs: Array) -> void:
	if not active():
		return
	for merc in mercs:
		wake_guard[merc] = int(BetData.cfg("stun_wakeup_immunity.turns", 1))


# 自分の番が終わったとき：耐性を1つ減らし、切れた傭兵を daze_rest から外す
static func turn_over(daze_rest: Array, living: Array) -> Array:
	for merc in living:
		if wake_guard.has(merc):
			wake_guard[merc] -= 1
			if wake_guard[merc] <= 0:
				wake_guard.erase(merc)
	return daze_rest.filter(func(merc): return wake_guard.has(merc))


# 自分の番の始め：ふだんは daze_rest を空にするが、賭け試合では耐性のある傭兵を残す
static func keep_rest() -> Array:
	if not active():
		return []
	return wake_guard.keys()


static func guarded(merc: Object) -> bool:
	return active() and wake_guard.has(merc)
