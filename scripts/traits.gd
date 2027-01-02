class_name Traits
extends RefCounted































const COUNTS:= [1, 1, 2, 2, 3]

const GOOD_CHANCE:= 67

const MAX_BAD:= 2

const MAX_GOOD:= 3

const MAX_ROLLED_GOOD:= 2

const GOOD_HIRE_PERCENT:= 20
const BAD_HIRE_PERCENT:= -15
const MIN_HIRE_PERCENT:= 70

const LATE_TURN:= 4

const GOOD_COLOR:= Color(0.55, 0.85, 0.55)
const BAD_COLOR:= Color(0.95, 0.5, 0.45)


static var enabled:= true

# 数字の素質：元の数字（damage・max_hp など）は最低値で、"percent" が伸びる割合。大きいほうが効く（scaled）。
# 固定の分は傭兵のセーブ（bonus_damage・bonus_max_hp）に入っているので、最低値は消さない・変えない
const TRAITS:= {

	"tough": { "name": "trait.tough.name", "good": true, "text": "trait.tough.text", "max_hp": 4, "percent": 15 },
	"strong": { "name": "trait.strong.name", "good": true, "text": "trait.strong.text", "damage": 1, "percent": 10 },
	"nimble": { "name": "trait.nimble.name", "good": true, "text": "trait.nimble.text", "swap": "free" },
	"thrifty": { "name": "trait.thrifty.name", "good": true, "text": "trait.thrifty.text", "wage": -2, "percent": 20 },
	"learner": { "name": "trait.learner.name", "good": true, "text": "trait.learner.text", "merit": 1 },
	"iron_stomach": { "name": "trait.iron_stomach.name", "good": true, "text": "trait.iron_stomach.text", "immune": ["poison"], "win_heal": 2, "percent": 5 },
	"big_boned": { "name": "trait.big_boned.name", "good": true, "text": "trait.big_boned.text", "armor": 3, "armor_by_tier": [3, 5, 7, 9, 12] },
	"sharp_eyed": { "name": "trait.sharp_eyed.name", "good": true, "text": "trait.sharp_eyed.text", "ranged_damage": 1, "percent": 15 },
	"sickly": { "name": "trait.sickly.name", "good": false, "text": "trait.sickly.text", "max_hp": -3, "percent": 10 },
	"coward": { "name": "trait.coward.name", "good": false, "text": "trait.coward.text", "front_damage": -2, "percent": 15 },
	"clumsy": { "name": "trait.clumsy.name", "good": false, "text": "trait.clumsy.text", "swap": "slow" },
	"greedy": { "name": "trait.greedy.name", "good": false, "text": "trait.greedy.text", "wage": 3, "percent": 15 },
	"glutton": { "name": "trait.glutton.name", "good": false, "text": "trait.glutton.text", "wage": 2, "percent": 10 },
	"drunk": { "name": "trait.drunk.name", "good": false, "text": "trait.drunk.text", "first_turn_number": -2, "percent": 15 },
	"awkward": { "name": "trait.awkward.name", "good": false, "text": "trait.awkward.text", "heavy_number": -2, "percent": 10 },
	"squeamish": { "name": "trait.squeamish.name", "good": false, "text": "trait.squeamish.text", "ally_fall_statuses": { "weak": 2 } },

	"first_strike": { "name": "trait.first_strike.name", "good": true, "text": "trait.first_strike.text", "opening_number": 3, "percent": 25 },
	"rearguard": { "name": "trait.rearguard.name", "good": true, "text": "trait.rearguard.text", "closing_number": 3, "percent": 25 },
	"cornered": { "name": "trait.cornered.name", "good": true, "text": "trait.cornered.text", "low_hp_number": 2, "percent": 25 },
	"careful": { "name": "trait.careful.name", "good": true, "text": "trait.careful.text", "full_hp_number": 2, "percent": 15 },
	"finisher": { "name": "trait.finisher.name", "good": true, "text": "trait.finisher.text", "low_target_damage": 3, "percent": 20 },
	"opener": { "name": "trait.opener.name", "good": true, "text": "trait.opener.text", "full_target_damage": 3, "percent": 25 },
	"teamwork": { "name": "trait.teamwork.name", "good": true, "text": "trait.teamwork.text", "combo_number": 2, "percent": 15 },
	"lone": { "name": "trait.lone.name", "good": true, "text": "trait.lone.text", "again_number": 2, "percent": 15 },
	"enduring": { "name": "trait.enduring.name", "good": true, "text": "trait.enduring.text", "late_number": 2, "percent": 20 },
	"firebrand": { "name": "trait.firebrand.name", "good": true, "text": "trait.firebrand.text", "ally_fall_statuses": { "strength": 3 } },
	"showoff": { "name": "trait.showoff.name", "good": true, "text": "trait.showoff.text", "front_number": 2, "percent": 15 },
	"support": { "name": "trait.support.name", "good": true, "text": "trait.support.text", "back_ally_block": 3, "percent": 20 },
	"lonely": { "name": "trait.lonely.name", "good": false, "text": "trait.lonely.text", "again_number": -2, "percent": 10 },
	"bored": { "name": "trait.bored.name", "good": false, "text": "trait.bored.text", "late_number": -1, "percent": 5 },
}


const CONFLICTS:= [
	["tough", "sickly"], ["nimble", "clumsy"], ["thrifty", "greedy"], ["thrifty", "glutton"], ["showoff", "coward"],
	["lone", "lonely"], ["enduring", "bored"], ["cornered", "careful"], ["finisher", "opener"],
	["first_strike", "rearguard"], ["firebrand", "squeamish"], ["lone", "teamwork"],
]



static func fits(id: String, ids: Array) -> bool:
	if id in ids:
		return false
	for pair in CONFLICTS:
		if id in pair and (pair[0] in ids or pair[1] in ids):
			return false
	if not TRAITS[id]["good"] and ids.filter(func(other): return not TRAITS[other]["good"]).size() >= MAX_BAD:
		return false

	if TRAITS[id]["good"] and ids.filter(func(other): return TRAITS.has(other) and TRAITS[other]["good"]).size() >= MAX_GOOD:
		return false
	return true




static func old_friend_traits(ids: Array) -> Array:
	var kept: Array = ids.filter(func(id): return TRAITS.has(id) and TRAITS[id]["good"])
	if kept.is_empty() and enabled:
		var pool: Array = TRAITS.keys().filter(func(id): return TRAITS[id]["good"] and fits(id, kept))
		if not pool.is_empty():
			kept.append(pool.pick_random())
	return kept



static func roll_many() -> Array:
	var ids:= []
	if not enabled:
		return ids
	var count: int = COUNTS.pick_random()
	for attempt in 60:
		if ids.size() >= count:
			break
		var want_good:= randi() % 100 < GOOD_CHANCE

		if want_good and ids.filter(func(other): return TRAITS[other]["good"]).size() >= MAX_ROLLED_GOOD:
			want_good = false
		var pool: Array = TRAITS.keys().filter(func(id): return TRAITS[id]["good"] == want_good and fits(id, ids))
		if not pool.is_empty():
			ids.append(pool.pick_random())
	return ids



static func stat(ids, key: String) -> int:
	var total:= 0
	for id in (ids if ids is Array else [ids]):
		if id != "":
			total += TRAITS[id].get(key, 0)
	return total



# 素質1つの数：amount に割合を掛けて四捨五入し、最低値と比べて大きいほう（悪い素質はマイナス）
static func scaled(id: String, key: String, amount: float) -> int:
	var least: int = TRAITS[id].get(key, 0)
	if least == 0:
		return 0
	var grown: int = roundi(maxf(amount, 0.0) * TRAITS[id].get("percent", 0) / 100.0)
	return maxi(grown, absi(least)) * signi(least)



# 持っている素質それぞれの数を足した物
static func scaled_sum(ids: Array, key: String, amount: float) -> int:
	var total:= 0
	for id in ids:
		total += scaled(id, key, amount)
	return total



static func any(ids: Array, key: String, value) -> bool:
	for id in ids:
		if TRAITS[id].get(key) == value:
			return true
	return false


static func trait_name(id: String) -> String:
	return L.t(TRAITS[id]["name"]) if id != "" else ""



static func trait_text(id: String) -> String:
	return L.t(TRAITS[id]["text"]) if id != "" else ""



static func names(ids: Array) -> String:
	return L.t("trait.sep").join(ids.map(func(id): return trait_name(id)))



static func describe(id: String) -> String:
	if id == "":
		return ""
	return L.t("trait.describe", { "name": trait_name(id), "kind": _kind(id), "text": trait_text(id) })



static func _kind(id: String) -> String:
	return L.t("trait.kind.good" if TRAITS[id]["good"] else "trait.kind.bad")



static func hire_percent(ids, extra: int = 0) -> int:
	var percent:= 100 + extra
	for id in (ids if ids is Array else [ids]):
		if id != "":
			percent += GOOD_HIRE_PERCENT if TRAITS[id]["good"] else BAD_HIRE_PERCENT
	return maxi(percent, MIN_HIRE_PERCENT)



static func chips(ids: Array, size: int = 20) -> Array:
	var made:= []
	for id in ids:
		var good: bool = TRAITS[id]["good"]
		made.append(Icons.chip(id, L.t("trait.chip_title", { "name": trait_name(id), "kind": _kind(id) }), trait_text(id),
			size if good else size + 2, Icons.ROUND if good else Icons.DIAMOND, GOOD_COLOR if good else BAD_COLOR))
	return made



static func make_chips(ids: Array, size: int = 20) -> HFlowContainer:
	var row:= HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 4)
	row.add_theme_constant_override("v_separation", 2)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for chip in chips(ids, size):
		row.add_child(chip)
	return row
