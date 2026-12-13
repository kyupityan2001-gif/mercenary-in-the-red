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
	var members: Array = team_view.get("members", [])
	for i in members.size():
		var merc:= BetData.merc_of(members[i])
		merc.bonus_max_hp += merc.max_hp * (mult - 1)
		merc.max_hp = merc.type_max_hp() + merc.bonus_max_hp
		# 減った HP と装甲は前の試合から持ち越す（状態は、作り直した傭兵なので毎試合消えている）
		var now:= BetData.member_state(i, merc.max_hp, merc.max_armor())
		merc.hp = int(now["hp"])
		merc.set_lost(merc.max_armor() - int(now["armor"]))
		merc.armor = int(now["armor"])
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


# 戦闘画面の背景を試合場にする（見出しは stage_text）
static func dress_battle(battle: Control, background: Control, info: Dictionary) -> void:
	var stage_info:= BetData.arena_stage(int(info.get("wins", 0)))
	var art:= UI2.picture(UI2.ART + "arena/%s.png" % stage_info.get("bg", "arena_stage1"), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	art.name = "ArenaBackdrop"
	background.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


# 戦闘画面の左上の見出し：「酒場の賭け試合　N戦目　○○×」
static func stage_text(info: Dictionary) -> String:
	var marks:= ""
	for result in BetData.run().get("results", []):
		marks += "○" if result else "×"
	return "%s　%s　%s" % [L.t("ui2.bet.title"), L.t("ui2.bet.nth", { "n": info.get("fight", 1) }), marks]


# 戦闘が終わったとき（battle.gd の _finish_battle から呼ぶ）
static func finish(battle: Node, won: bool, info: Dictionary) -> void:
	wake_guard = {}
	var states: Array = []
	for merc in battle.start_order:
		states.append({ "hp": 0 if merc.is_dead() else maxi(merc.hp, 0), "armor": clampi(merc.armor, 0, merc.max_armor()),
			"max_hp": merc.max_hp, "max_armor": merc.max_armor() })
	BetData.store_party(states)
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
	# 勝っても負けても、試合のあとは HP と装甲を少し回復する
	BetData.recover_between()
	var left:= int(BetData.cfg("loss_cap", 3)) - BetData.losses()
	BetData.last_line = L.t("ui2.bet.line_won", { "pay": pay }) if won else L.t("ui2.bet.line_lost", { "n": maxi(left, 0) })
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
