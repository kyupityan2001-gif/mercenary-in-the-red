class_name BetFight
extends RefCounted
# 賭け試合の1戦を、今の戦闘画面で戦う（管理者モードだけの試作）。
# - 出した団の傭兵（遠征の記録から作り直したもの）で、仮の相手の団（bet_mock.json の顔ぶれ）と戦う。
# - HP は両方とも ui_config.json の bet.hp_multiplier 倍。
# - 戦闘の印は Run.contract["bet2"]。戦闘が終わると、結果を記録して賭け試合の画面へ戻る。
# - 起き上がり耐性（気絶が解けた傭兵は、次の自分の番が終わるまで気絶しない）は、この戦闘の中だけで有効。

const Battle:= preload("res://scripts/battle.gd")

# 戦闘の中で、起き上がり耐性を持っている傭兵（Merc → 残りの「自分の番の終わり」の数）
static var wake_guard:= {}


static func start(opp: Dictionary, tree: SceneTree) -> bool:
	var team_view:= BetData.team(String(BetData.run().get("team", "")))
	if team_view.is_empty() or opp.get("members", []).is_empty():
		return false
	var types: Array = []
	for one in opp.get("members", []):
		var type_id:= String(one)
		if EnemyTypes.TYPES.has(type_id):
			types.append(type_id)
	if types.is_empty():
		return false
	Battle.new_run(String(team_view["origin"]), int(team_view["difficulty"]))
	var mult:= int(BetData.cfg("hp_multiplier", 3))
	var party: Array[Merc] = []
	for member in team_view.get("members", []):
		var merc:= BetData.merc_of(member)
		merc.bonus_max_hp += merc.max_hp * (mult - 1)
		merc.max_hp = merc.type_max_hp() + merc.bonus_max_hp
		merc.hp = merc.max_hp
		party.append(merc)
	Battle.party = party
	Tally.enroll(party, true)
	wake_guard = {}
	Run.contract = { "name": L.t("ui2.bet.title"), "faction": EnemyTypes.TYPES[types[0]].get("faction", ""), "encounter": types,
		"skulls": Contracts.NORMAL, "reward": 0, "merit": 0, "weapons": {}, "drops": {},
		"bet2": { "pay": int(opp.get("pay", 0)), "hp_mult": mult, "wins": BetData.wins(), "fight": BetData.run().get("results", []).size() + 1,
			"team": String(opp.get("team", "")) } }
	Run.camp_state = {}
	Run.place = "battle"
	BetData.run()["phase"] = "arena"
	BetData.save()
	SceneSwap.go(tree, UI.BATTLE_SCENE)
	return true


# 敵（相手の団）の HP を倍にし、団の名前を付ける
static func setup_foes(enemies: Array, info: Dictionary) -> void:
	var mult:= int(info.get("hp_mult", 1))
	for enemy in enemies:
		enemy.max_hp *= mult
		enemy.hp = enemy.max_hp
		enemy.no_surrender = true


# 戦闘画面の背景を試合場にし、上に「酒場の賭け試合」「N戦目」と星取りを出す
static func dress_battle(battle: Control, background: Control, info: Dictionary) -> void:
	var stage_info:= BetData.arena_stage(int(info.get("wins", 0)))
	var art:= UI2.picture(UI2.ART + "arena/%s.png" % stage_info.get("bg", "arena_stage1"), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	art.name = "ArenaBackdrop"
	background.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var strip:= Control.new()
	strip.name = "BetStrip"
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.z_index = 5
	battle.add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	UI2.place(strip, 640 - 250, 0, 500, 34)
	var bg:= UI2.panel(Color(0.12, 0.17, 0.24, 0.88), Color(UI2.GOLD, 0.6), 1, 4)
	UI2.add(strip, bg, 0, 0, 500, 34)
	UI2.add(strip, UI2.label(L.t("ui2.bet.title"), 15, UI2.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true), 10, 2, 150, 30)
	UI2.add(strip, UI2.label(L.t("ui2.bet.nth", { "n": info.get("fight", 1) }), 14, UI2.GOLD_TEXT), 150, 2, 70, 30)
	UI2.record_dots(strip, 214, 9, BetData.run().get("results", []), int(BetData.cfg("win_cap", 12)), 23.0, 8.0, false)


# 戦闘が終わったとき（battle.gd の _finish_battle から呼ぶ）
static func finish(battle: Node, won: bool, info: Dictionary) -> void:
	wake_guard = {}
	after_fight(won, int(info.get("pay", 0)))
	SaveGame.erase()
	BattleSeed.clear()
	var note:= UI2.label(BetData.last_line, 28, UI2.GOLD_TEXT if won else UI2.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true)
	note.add_theme_constant_override("outline_size", 8)
	note.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	note.z_index = 50
	battle.add_child(note)
	UI2.place(note, 0, 300, 1280, 80)
	await battle.get_tree().create_timer(1.6).timeout
	SceneSwap.go(battle.get_tree(), UI2.BET_SCENE)


# 結果を記録して、受付嬢の台詞を用意する
static func after_fight(won: bool, pay: int) -> void:
	BetData.note_result(won, pay)
	var left:= int(BetData.cfg("loss_cap", 3)) - BetData.losses()
	BetData.last_line = L.t("ui2.bet.line_won", { "pay": pay }) if won else L.t("ui2.bet.line_lost", { "n": maxi(left, 0) })


# ---------------------------------------------------------------- 起き上がり耐性

static func active() -> bool:
	return Run.contract.has("bet2") and bool(BetData.cfg("stun_wakeup_immunity.enabled", true))


# 動けなくなる効果が解けたとき：耐性を付ける
static func on_wake(merc: Object) -> void:
	if active():
		wake_guard[merc] = int(BetData.cfg("stun_wakeup_immunity.turns", 1))


# 傭兵の番が終わったとき：耐性を1つ減らす
static func on_turn_end(merc: Object) -> void:
	if wake_guard.has(merc):
		wake_guard[merc] -= 1
		if wake_guard[merc] < 0:
			wake_guard.erase(merc)


static func guarded(merc: Object) -> bool:
	return active() and wake_guard.has(merc)
