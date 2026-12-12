class_name Deeds
extends RefCounted
















const ONE_BLOW:= "one_blow"
const BIG_KILL:= "big_kill"
const STREAK:= "streak"
const LAST_STAND:= "last_stand"
const HAIRLINE:= "hairline"
const FLAWLESS:= "flawless"
const DUEL:= "duel_won"
const COLLECTOR:= "collector"
const EPITHET:= "epithet"
const BOSS:= "boss_kill"
const FALLEN:= "fallen"


const KIND_NAMES:= {
	ONE_BLOW: "deed.kind_names.one_blow", BIG_KILL: "deed.kind_names.big_kill", STREAK: "deed.kind_names.streak", LAST_STAND: "deed.kind_names.last_stand",
	HAIRLINE: "deed.kind_names.hairline", FLAWLESS: "deed.kind_names.flawless", DUEL: "deed.kind_names.duel_won", COLLECTOR: "deed.kind_names.collector",
	EPITHET: "deed.kind_names.epithet", BOSS: "deed.kind_names.boss_kill", FALLEN: "deed.kind_names.fallen",
}

const SCORES:= {
	ONE_BLOW: 70, LAST_STAND: 65, STREAK: 60, DUEL: 55, BIG_KILL: 45, FLAWLESS: 40, COLLECTOR: 35, HAIRLINE: 30, EPITHET: 25, FALLEN: 20,
	BOSS: 50,
}
const BOSS_SCORES:= { "van": 50, "mid": 80, "final": 100, "gate_kingdom": 90, "gate_mirror": 90, "gate_serpent": 120 }

const TOP_COUNT:= 5

const BARD_SCORE:= 40
const SAME_KIND_LIMIT:= 2

const ONE_BLOW_TIER:= 4
const BIG_TIER:= 5

const STREAK_KILLS:= 3
const HAIRLINE_HP:= 3
const FLAWLESS_ENEMIES:= 4

const BOSS_PARTS:= ["dr_head", "dr_body", "dr_tail", "sp_tail", "sp_heart", "sp_body", "sp_neck", "sp_head", "sp_core"]



static func note(kind: String, merc: Merc = null, foe: String = "", extra: Dictionary = {}) -> Dictionary:
	var deed:= {
		"kind": kind, "name": merc.called() if merc != null else "", "merc": merc.display_name if merc != null else "",
		"foe": foe, "crowns": [], "act": Run.act, "place": WorldMap.story_where(true) if not Run.map.is_empty() else "",
		"boss": "", "told": false,
	}
	for key in extra:
		deed[key] = extra[key]
	Run.deeds.append(deed)
	return deed



static func is_big(enemy: Enemy) -> bool:
	return enemy.tier >= ONE_BLOW_TIER or not enemy.crowns.is_empty() or enemy.is_leader or enemy.type_id in BOSS_PARTS



static func score(deed: Dictionary) -> int:
	if deed.get("kind", "") == BOSS:
		return BOSS_SCORES.get(deed.get("boss", ""), SCORES[BOSS])

	return SCORES.get(deed.get("kind", ""), 0) + (BARD_SCORE if deed.get("bard", false) else 0)



static func ranked(deeds: Array = Run.deeds) -> Array:
	var order: Array = range(deeds.size())
	order.sort_custom(func(a, b):
		var left: int = score(deeds[a])
		var right: int = score(deeds[b])
		return left > right if left != right else a > b)
	return order.map(func(index): return deeds[index])



static func top(deeds: Array = Run.deeds) -> Array:
	var kept:= []
	var counts:= {}
	for deed in ranked(deeds):
		var kind: String = deed.get("kind", "")
		if counts.get(kind, 0) >= SAME_KIND_LIMIT or kept.size() >= TOP_COUNT:
			continue
		counts[kind] = counts.get(kind, 0) + 1
		var copy: Dictionary = deed.duplicate(true)
		copy.erase("told")
		kept.append(copy)
	return kept



static func count(kind: String, deeds: Array = Run.deeds) -> int:
	return deeds.filter(func(deed): return deed.get("kind", "") == kind).size()



static func line(deed: Dictionary) -> String:
	var args:= { "who": deed.get("name", ""), "foe": deed.get("foe", ""), "count": STREAK_KILLS, "hp": HAIRLINE_HP }
	var where: String = deed.get("place", "")
	var kind: String = deed.get("kind", "")
	var text:= ""
	match kind:
		ONE_BLOW, BIG_KILL, STREAK, LAST_STAND, HAIRLINE, FLAWLESS, DUEL, COLLECTOR, EPITHET:
			text = L.t("deed.line." + kind, args)
		BOSS:
			text = L.t("deed.line.boss_kill", args) if args["who"] != "" else L.t("deed.line.boss_kill.no_one", args)
		FALLEN:
			text = L.t("deed.line.fallen", args) if args["foe"] != "" else L.t("deed.line.fallen.no_foe", args)
		_:
			text = L.t(KIND_NAMES[kind]) if KIND_NAMES.has(kind) else ""
	return L.t("deed.line.with_place", { "text": text, "place": where }) if where != "" else text
