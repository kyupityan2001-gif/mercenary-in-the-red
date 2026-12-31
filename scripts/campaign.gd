class_name Campaign
extends RefCounted
# 戦役：待機所の傭兵（勧誘の名簿）を、戦える傭兵にする。決めごとは 戦役の設計.md。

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
