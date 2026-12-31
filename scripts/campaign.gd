class_name Campaign
extends RefCounted
# 戦役：遠征で育てた団で、帝国兵の大群と戦う。決めごとは 戦役の設計.md。
# 待機所の傭兵（勧誘の名簿）を戦える傭兵にする所も、ここに置く。

# 名簿の★6 も、傭兵としては★5 まで（★6 だけの札は、まだ無い）
const TOP_TIER:= 5
# この回数だけ倒れたら引退（作者の決定 12/31）
const FALLS_TO_RETIRE:= 2


# 名簿の★まで上がれる戦功（★1 から始めて、昇進は好きなときに自分で押す。出自と同じ考え方）
static func start_merit(star: int) -> int:
	var need: Dictionary = MercTypes.PROMOTION_MERIT
	var total:= 0
	for tier in range(1, mini(star, TOP_TIER)):
		total += int(need.get(tier, 0))
	return total


# 名簿の id から、はじめて戦役に出る傭兵を作る（名簿に無ければ null）
static func make_merc(id: String) -> Merc:
	var who:= RecruitData.person(id)
	var line:= String(who.get("family", ""))
	if not MercTypes.LINES.has(line):
		return null
	var merc:= Merc.new(MercTypes.LINES[line][0], String(who.get("short", who["name"])))
	merc.recruit = id
	merc.set_traits(Array(who.get("traits", [])))
	merc.merit = start_merit(int(who.get("star", 1)))
	merc.rebuild()
	merc.hp = merc.max_hp
	merc.history["hp"] = merc.max_hp
	return merc


# 遠征で育てた団の写し（闘技場と同じ BetData.teams の形）から、戦役に出る傭兵を作る
static func make_band(team_view: Dictionary) -> Array[Merc]:
	var band: Array[Merc] = []
	for member in team_view.get("members", []):
		var merc:= BetData.merc_of(member)
		merc.hp = merc.max_hp
		band.append(merc)
	return band


# 戦役の1回の出陣の中身（敵は決めた強さのまま。落とし物・戦功は無し）
# left は、前に出た団が残した敵のHP。戦場は、何団もかけて少しずつ削る
static func fight_contract(foes: Array, left: Array = []) -> Dictionary:
	return { "name": L.t("ui2.tavern.campaign"), "faction": EnemyTypes.EMPIRE, "encounter": foes, "skulls": Contracts.NORMAL,
		"reward": 0, "merit": 0, "weapons": {}, "drops": {}, "campaign": { "left": left } }


# 戦闘が終わったときの敵のHP（出陣したときの並びの順。戦闘中に並びが入れ替わっても、同じ隊に戻す）
static func left_after(enemies: Array, count: int) -> Array:
	var left: Array = []
	left.resize(count)
	left.fill(0)
	for enemy: Enemy in enemies:
		var at:= int(enemy.get_meta("front_at", -1))
		if at >= 0 and at < count:
			left[at] = maxi(enemy.hp, 0)
	return left
