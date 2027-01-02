class_name Reach
extends RefCounted



const RANGED:= 99



# 届く場所を丸で出す。● が届く所。画面の並びと同じ向き＝敵の先頭は左端、味方の先頭は右端
const SPOTS:= 5   # 敵が同時に並ぶ最大の数（battle.gd の SUMMON_LIMIT と同じ）


static func dots(reach: int, from_foe: bool = false) -> String:
	var near: int = clampi(reach, 0, SPOTS)
	var far:= "○".repeat(SPOTS - near)
	return far + "●".repeat(near) if from_foe else "●".repeat(near) + far


# from_foe＝敵が味方を狙う時
static func label(reach: int, from_foe: bool = false) -> String:
	return "%s %s" % [L.t("glossary.ranged.name" if reach >= RANGED else "glossary.reach.name"), dots(reach, from_foe)]



# カードの面に出す印。塗りが届く所、輪は届かない所。線でつながる印は、まとめて当たる。
# 暗い塗りは、今は届かないが、使う人が後ろへ動けば届く所（背後）
const HIT_COLOR:= Color(0.96, 0.92, 0.82)
const MISS_COLOR:= Color(0.62, 0.59, 0.55)
const FAR_COLOR:= Color(0.55, 0.52, 0.46)
const FAR_MARK:= "◈"   # 文の中の暗い丸の印。Glossary.mark が暗い色の ● に置き換える
const STEP:= 15.0
const ROW_HEIGHT:= 12.0


# 戦闘中は、装備・特性・陣形で変わった後の狙える場所を入れてからカードを組む（場所ごとの true／false）。空＝カードの元の射程
static var now: Array = []
# 戦闘中の、配置替えで届く所の数（now が空の時は使わない）
static var now_far:= 0


class Spots extends Control:
	var lit: Array = []
	var together:= false
	var far:= 0

	func _draw() -> void:
		var middle:= size.y / 2.0
		if together and lit.count(true) > 1:
			draw_line(Vector2(STEP * 0.5, middle), Vector2(STEP * (lit.count(true) - 0.5), middle), HIT_COLOR, 3.0)
		for i in lit.size():
			var at:= Vector2(STEP * (i + 0.5), middle)
			if lit[i]:
				draw_circle(at, 5.0, HIT_COLOR, true, -1.0, true)
			elif i < far:
				draw_circle(at, 5.0, FAR_COLOR, true, -1.0, true)
			else:
				draw_arc(at, 3.6, 0, TAU, 24, MISS_COLOR, 1.2, true)


# 配置替えをすれば先頭から何番目まで届くか（ならず者のカードと、背後のカード。並び順で変わらない物は 0）。
# いちばん後ろに立てば、団の人数と同じ番目の敵まで背後になる
static func far_of(card: CardData) -> int:
	if not now.is_empty():
		return now_far
	if not card.needs_target() or card.any_target or card.reach >= RANGED:
		return 0
	var id:= (card.source_path if card.source_path != "" else card.resource_path).get_file().trim_prefix("tech_")
	if card.cond != "behind" and not id.begins_with("rg"):
		return 0
	var team: int = load("res://scripts/battle.gd").party.size()
	return mini(team, SPOTS) if team > 0 else SPOTS


static func first(count: int) -> Array:
	return range(SPOTS).map(func(i: int) -> bool: return i < count)


# 1体を狙うカードの、狙える場所
static func lit_of(card: CardData) -> Array:
	if not now.is_empty():
		return now
	return first(SPOTS if card.any_target else card.reach)


# カードの説明に書く射程
static func label_of(card: CardData) -> String:
	var lit:= lit_of(card)
	var far:= far_of(card)
	var row:= ""
	for i in lit.size():
		row += "●" if lit[i] else (FAR_MARK if i < far else "○")
	return "%s %s" % [L.t("glossary.ranged.name" if card.reach >= RANGED else "glossary.reach.name"), row]


# 敵の並びのどこに当たるかを、カードから読む。並びの場所で言えない物（いちばん後ろ・ランダムなど）は null
static func spots_of(card: CardData) -> Spots:
	var lit: Array = []
	var together:= false
	if card.random_hits:
		return null
	if card.target_all:
		lit = first(SPOTS)
		together = true
	elif card.front_count > 0:
		lit = first(card.front_count)
		together = true
	elif card.needs_target():
		lit = lit_of(card)
	else:
		return null
	var row:= Spots.new()
	row.name = "Spots"
	row.lit = lit
	row.together = together
	row.far = 0 if together else far_of(card)
	row.size = Vector2(STEP * lit.size(), ROW_HEIGHT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return row


static func is_melee(reach: int) -> bool:
	return reach < RANGED
