class_name Vows
extends RefCounted






















const Battle:= preload("res://scripts/battle.gd")

const VOWS:= {
	"few": { "name": "vow.few.name", "text": "vow.few.text", "max_party": 3 },

	"poverty": { "name": "vow.poverty.name", "text": "vow.poverty.text", "no_buy": true, "no_heal": true },
	"recruits": { "name": "vow.recruits.name", "text": "vow.recruits.text", "max_recruit_tier": 1 },
	"one_line": { "name": "vow.one_line.name", "text": "vow.one_line.text", "one_line": true },
	"bare": { "name": "vow.bare.name", "text": "vow.bare.text", "no_gear": true },
	"no_rest": { "name": "vow.no_rest.name", "text": "vow.no_rest.text", "no_rest": true, "no_heal": true },
	"no_deaths": { "name": "vow.no_deaths.name", "text": "vow.no_deaths.text", "no_deaths": true },

	"no_debt": { "name": "vow.no_debt.name", "text": "vow.no_debt.text", "no_debt": true },
	"no_fit": { "name": "vow.no_fit.name", "text": "vow.no_fit.text", "no_fit": true },
	"no_refill": { "name": "vow.no_refill.name", "text": "vow.no_refill.text", "no_refill": true },
	"no_notable": { "name": "vow.no_notable.name", "text": "vow.no_notable.text", "no_notable": true },
}

const FAME_PER_VOW:= 10
const FAME_PER_HELP:= 15







const HELPS:= {
	"field_surgeon": { "name": "help.field_surgeon.name", "text": "help.field_surgeon.text", "win_heal_percent": 10 },
	"lord_advance": { "name": "help.lord_advance.name", "text": "help.lord_advance.text", "start_gold": 100 },
	"stubborn_rookies": { "name": "help.stubborn_rookies.name", "text": "help.stubborn_rookies.text", "grit_all": 1 },
	"easy_job": { "name": "help.easy_job.name", "text": "help.easy_job.text", "enemy_power_cut": 15 },
	"inn_beds": { "name": "help.inn_beds.name", "text": "help.inn_beds.text", "rest_bonus_percent": 20 },
	"cheap_wages": { "name": "help.cheap_wages.name", "text": "help.cheap_wages.text", "wage_cut_percent": 50 },
	"grave_mercy": { "name": "help.grave_mercy.name", "text": "help.grave_mercy.text", "grave_mercy": 1 },
}



static func help_stat(key: String) -> int:
	var total:= 0
	for id in Run.helps:
		total += HELPS.get(id, {}).get(key, 0)
	return total



static func helped() -> bool:
	return Run.helps.any(func(id): return HELPS.has(id))



static func fame_percent(vows: Array, helps: Array) -> int:
	return FAME_PER_VOW * vows.filter(func(id): return VOWS.has(id)).size() - FAME_PER_HELP * helps.filter(func(id): return HELPS.has(id)).size()



static func help_summary() -> String:
	var names: PackedStringArray = []
	for id in Run.helps:
		if HELPS.has(id):
			names.append(L.t(HELPS[id]["name"]))
	return "" if names.is_empty() else L.t("help.summary", { "list": L.t("vow.sep").join(names) })



static func active(rule: String) -> bool:
	for id in Run.vows:
		if VOWS.get(id, {}).has(rule):
			return true
	return false



static func stat(rule: String, fallback: int) -> int:
	var value:= fallback
	for id in Run.vows:
		if VOWS.get(id, {}).has(rule):
			value = mini(value, VOWS[id][rule])
	return value



static func join_block(merc: Merc) -> String:
	if merc.tier > stat("max_recruit_tier", 99):
		return vow_name("recruits")
	if active("one_line") and Run.vow_line != "" and merc.line() != Run.vow_line:
		return vow_name("one_line")

	if active("no_refill") and merc not in Battle.party:
		return vow_name("no_refill")
	if active("no_notable") and merc.notable != "":
		return vow_name("no_notable")
	return ""



static func make_recruit(taken: Array, tier: int) -> Merc:
	var merc:= MercTypes.make_recruit(taken, tier)
	for attempt in 40:
		if not (active("one_line") and Run.vow_line != "" and merc.line() != Run.vow_line):
			break
		merc = MercTypes.make_recruit(taken, tier)
	return merc



static func break_vow(rule: String) -> PackedStringArray:
	var broken: PackedStringArray = []
	for id in Run.vows:
		if VOWS.get(id, {}).has(rule) and id not in Run.broken_vows:
			Run.broken_vows.append(id)
			broken.append(vow_name(id))
	return broken



static func summary_bbcode() -> String:
	var parts: PackedStringArray = []
	for id in Run.vows:
		if VOWS.has(id):
			parts.append(L.t("vow.summary_broken", { "name": vow_name(id) }) if id in Run.broken_vows else vow_name(id))
	var text:= "" if parts.is_empty() else L.t("vow.summary", { "list": L.t("vow.sep").join(parts) })

	if help_summary() != "":
		text += (L.t("battle.sep.wide") if text != "" else "") + help_summary()
	return text




static func result_text(vows: Array, broken: Array, cleared: bool) -> String:
	var parts: PackedStringArray = []
	for id in vows:
		if VOWS.has(id):
			parts.append(L.t("vow.result", { "name": vow_name(id), "state": L.t("vow.state.broken" if id in broken else ("vow.state.kept" if cleared else "vow.state.unfinished")) }))
	return L.t("vow.sep").join(parts)



static func vow_name(id: String) -> String:
	return L.t(VOWS[id]["name"]) if VOWS.has(id) else ""


static func help_name(id: String) -> String:
	return L.t(HELPS[id]["name"]) if HELPS.has(id) else ""
