class_name EpithetDeeds
extends RefCounted
# 二つ名のための数え（戦闘中の出来事）。
# - 累計は傭兵の history に "ep_..." で持つ（記録に保存される。古い記録では 0 から）
# - 1回の戦闘で決まる数（盾・最大の一撃・樽の爆発）は battle に持ち、戦闘の終わりに deed に入れる
# 友人戦では数えない（on = false）。

# 味方の数値を上げる状態（鼓舞の で数える）
const RALLY_STATUSES:= ["strength", "focus", "aim", "dodge", "thorns", "steady", "brace", "resolve", "berserk",
	"rally", "rally_next", "breath", "breath_next", "concentration"]

# 数えるか（戦闘の始めに決める。友人戦は数えない）
static var on:= false
# いま行動している自分の傭兵（battle の acting_merc と同じ）
static var actor: Merc = null
# 戦闘中の傭兵・敵か（写しの計算に使う作りものを数えないため）
static var live:= Callable()
# この戦闘の数：{ merc: { "shield": n, "best_hit": n, "powder_best": n } }
static var battle:= {}
# この戦闘で疲労が始まったか
static var fatigue_started:= false


static func begin(counting: bool) -> void:
	on = counting
	actor = null
	battle = {}
	fatigue_started = false


static func _in_fight(who: Object) -> bool:
	return on and who != null and (not live.is_valid() or bool(live.call(who)))


static func _deed(merc: Merc) -> Dictionary:
	if not battle.has(merc):
		battle[merc] = { "shield": 0, "best_hit": 0, "powder_best": 0 }
	return battle[merc]


static func add(merc: Merc, key: String, n: int = 1) -> void:
	if merc == null or n <= 0 or not _in_fight(merc):
		return
	merc.add_history("ep_" + key, n)


static func count(merc: Merc, key: String) -> int:
	return int(merc.history.get("ep_" + key, 0))


# 状態が付いたとき（Combatant.add_status から）
static func on_status(who: Combatant, id: String, amount: int) -> void:
	if amount <= 0 or actor == null or not _in_fight(who):
		return
	if who is Enemy:
		if id == "daze":
			add(actor, "stuns")
		elif id == "poison":
			who.set_meta("ep_poisoner", actor)
	elif who is Merc and who != actor and id in RALLY_STATUSES:
		add(actor, "rallies")


# 味方にブロックを張った（Tally.give_block から。自分に張った分は来ない）
static func on_block_given(giver: Merc, amount: int) -> void:
	if amount <= 0 or not _in_fight(giver):
		return
	_deed(giver)["shield"] += amount


# 1回の攻撃（ブロック・装甲・HP に入った分を合わせて）
static func on_hit(attacker: Merc, total: int) -> void:
	if not _in_fight(attacker):
		return
	var deed:= _deed(attacker)
	deed["best_hit"] = maxi(int(deed["best_hit"]), total)


# 樽1つの爆発で倒した数
static func on_blast(owner: Object, felled: int) -> void:
	if not owner is Merc or felled <= 0 or not _in_fight(owner):
		return
	var deed:= _deed(owner)
	deed["powder_best"] = maxi(int(deed["powder_best"]), felled)


# 罠でとどめ
static func on_trap_kill(owner: Object) -> void:
	if owner is Merc:
		add(owner, "trap_kills")


# 番の始めの毒で敵が倒れた
static func on_poison_kill(enemy: Combatant) -> void:
	if enemy.has_meta("ep_poisoner"):
		var poisoner: Variant = enemy.get_meta("ep_poisoner")
		if poisoner is Merc:
			add(poisoner, "poison_kills")


# 盗みが実際に成功した
static func on_steal(thief: Merc) -> void:
	add(thief, "steals")


# 倒れて起き上がった
static func on_revive(merc: Merc) -> void:
	add(merc, "revives")


# 戦闘の終わりに deed に入れる
static func fill(merc: Merc, deed: Dictionary) -> void:
	var mine: Dictionary = battle.get(merc, {})
	deed["shield_given"] = int(mine.get("shield", 0))
	deed["best_hit"] = int(mine.get("best_hit", 0))
	deed["powder_best"] = int(mine.get("powder_best", 0))
	deed["fatigue_started"] = fatigue_started
