class_name Records
extends RefCounted












# 1/1 に名前を変えた（古い exe から見えないように。写すのは save_home.gd）
static var path:= "user://records2.dat"

static var world_override:= -1


static var announce_origins: bool = not Settings.script_run

static var reveal_override:= false

const HISTORY_LIMIT:= 30

const MAX_DIFFICULTY:= 20

const STARTING_RELICS:= ["war_axe", "javelins", "great_bow"]



const OLD_GUARD_LIMIT:= 10

const Ruins:= preload("res://scripts/ruins.gd")


const WORLD_STEPS:= [
	{ "factions": ["human", "bandit", "beast"], "calamities": ["black_banner"], "rumor": "" },
	{ "factions": ["greenskin"], "calamities": ["green_tide"], "rumor": "records.world_steps.1.rumor" },
	{ "factions": ["undead"], "calamities": ["dead_march"], "rumor": "records.world_steps.2.rumor" },
	{ "factions": ["north"], "calamities": [], "rumor": "records.world_steps.3.rumor" },
	{ "factions": ["cult"], "calamities": ["dragon"], "rumor": "records.world_steps.4.rumor" },
]




const MEDALS:= {

	"first_blood": { "name": "medal.first_blood.name", "text": "medal.first_blood.text", "group": "挑戦" },
	"dragon_slayer": { "name": "medal.dragon_slayer.name", "text": "medal.dragon_slayer.text", "group": "挑戦" },
	"banner_breaker": { "name": "medal.banner_breaker.name", "text": "medal.banner_breaker.text", "group": "挑戦" },
	"tribe_bane": { "name": "medal.tribe_bane.name", "text": "medal.tribe_bane.text", "group": "挑戦" },
	"grave_keeper": { "name": "medal.grave_keeper.name", "text": "medal.grave_keeper.text", "group": "挑戦" },
	"four_calamities": { "name": "medal.four_calamities.name", "text": "medal.four_calamities.text", "group": "挑戦" },

	"defy_king": { "name": "medal.defy_king.name", "text": "medal.defy_king.text", "group": "挑戦", "hidden": true },
	"surpass_self": { "name": "medal.surpass_self.name", "text": "medal.surpass_self.text", "group": "挑戦", "hidden": true },
	"serpent_slayer": { "name": "medal.serpent_slayer.name", "text": "medal.serpent_slayer.text", "group": "挑戦", "hidden": true },

	"serpent_calmed": { "name": "medal.serpent_calmed.name", "text": "medal.serpent_calmed.text", "group": "挑戦", "hidden": true },
	"second_lullaby": { "name": "medal.second_lullaby.name", "text": "medal.second_lullaby.text", "group": "挑戦", "hidden": true },
	"deep_sleep": { "name": "medal.deep_sleep.name", "text": "medal.deep_sleep.text", "group": "挑戦", "hidden": true },
	"calmed_today": { "name": "medal.calmed_today.name", "text": "medal.calmed_today.text", "group": "挑戦", "hidden": true },
	"no_losses": { "name": "medal.no_losses.name", "text": "medal.no_losses.text", "group": "挑戦" },
	"chosen_few": { "name": "medal.chosen_few.name", "text": "medal.chosen_few.text", "group": "挑戦" },
	"lone_wolf": { "name": "medal.lone_wolf.name", "text": "medal.lone_wolf.text", "group": "挑戦" },
	"veterans": { "name": "medal.veterans.name", "text": "medal.veterans.text", "group": "挑戦" },
	"miser": { "name": "medal.miser.name", "text": "medal.miser.text", "group": "挑戦" },
	"hardened": { "name": "medal.hardened.name", "text": "medal.hardened.text", "group": "挑戦" },

	"red_forever": { "name": "medal.red_forever.name", "text": "medal.red_forever.text", "group": "挑戦" },

	"frontier_crossed": { "name": "medal.frontier_crossed.name", "text": "medal.frontier_crossed.text", "group": "挑戦" },
	"war_crossed": { "name": "medal.war_crossed.name", "text": "medal.war_crossed.text", "group": "挑戦" },
	"trial_crossed": { "name": "medal.trial_crossed.name", "text": "medal.trial_crossed.text", "group": "挑戦" },

	"debt_victory": { "name": "medal.debt_victory.name", "text": "medal.debt_victory.text", "group": "挑戦" },
	"in_the_black": { "name": "medal.in_the_black.name", "text": "medal.in_the_black.text", "group": "挑戦" },
	"deadbeat": { "name": "medal.deadbeat.name", "text": "medal.deadbeat.text", "group": "挑戦" },
	"full_conquest": { "name": "medal.full_conquest.name", "text": "medal.full_conquest.text", "group": "挑戦", "count": ["grid", 20] },

	"path_shield": { "name": "medal.path_shield.name", "text": "medal.path_shield.text", "group": "道" },
	"path_sword": { "name": "medal.path_sword.name", "text": "medal.path_sword.text", "group": "道" },
	"path_axe": { "name": "medal.path_axe.name", "text": "medal.path_axe.text", "group": "道" },
	"path_spear": { "name": "medal.path_spear.name", "text": "medal.path_spear.text", "group": "道" },
	"path_banner": { "name": "medal.path_banner.name", "text": "medal.path_banner.text", "group": "道" },
	"path_lance": { "name": "medal.path_lance.name", "text": "medal.path_lance.text", "group": "道" },
	"path_bow": { "name": "medal.path_bow.name", "text": "medal.path_bow.text", "group": "道" },
	"path_shadow": { "name": "medal.path_shadow.name", "text": "medal.path_shadow.text", "group": "道" },
	"path_sniper": { "name": "medal.path_sniper.name", "text": "medal.path_sniper.text", "group": "道" },
	"nine_paths": { "name": "medal.nine_paths.name", "text": "medal.nine_paths.text", "group": "道", "count": ["path_medals", 9] },

	"hunt_bandit": { "name": "medal.hunt_bandit.name", "text": "medal.hunt_bandit.text", "group": "敵", "count": ["kills:bandit", 50] },
	"hunt_beast": { "name": "medal.hunt_beast.name", "text": "medal.hunt_beast.text", "group": "敵", "count": ["kills:beast", 50] },
	"hunt_greenskin": { "name": "medal.hunt_greenskin.name", "text": "medal.hunt_greenskin.text", "group": "敵", "count": ["kills:greenskin", 50] },
	"hunt_undead": { "name": "medal.hunt_undead.name", "text": "medal.hunt_undead.text", "group": "敵", "count": ["kills:undead", 50] },
	"hunt_north": { "name": "medal.hunt_north.name", "text": "medal.hunt_north.text", "group": "敵", "count": ["kills:north", 50] },
	"hunt_cult": { "name": "medal.hunt_cult.name", "text": "medal.hunt_cult.text", "group": "敵", "count": ["kills:cult", 50] },
	"big_game": { "name": "medal.big_game.name", "text": "medal.big_game.text", "group": "敵" },
	"big_game_all": { "name": "medal.big_game_all.name", "text": "medal.big_game_all.text", "group": "敵", "count": ["big", 6] },
	"witch_hunter": { "name": "medal.witch_hunter.name", "text": "medal.witch_hunter.text", "group": "敵" },
	"vampire_slayer": { "name": "medal.vampire_slayer.name", "text": "medal.vampire_slayer.text", "group": "敵" },
	"exorcist": { "name": "medal.exorcist.name", "text": "medal.exorcist.text", "group": "敵" },
	"knows_magic": { "name": "medal.knows_magic.name", "text": "medal.knows_magic.text", "group": "敵", "count": ["magic", 3] },

	"plunder": { "name": "medal.plunder.name", "text": "medal.plunder.text", "group": "戦い方", "count": ["looted", 10] },

	"bounty_hunter": { "name": "medal.bounty_hunter.name", "text": "medal.bounty_hunter.text", "group": "戦い方", "count": ["bounties", 10] },
	"no_escape": { "name": "medal.no_escape.name", "text": "medal.no_escape.text", "group": "戦い方" },

	"retreat_win": { "name": "medal.retreat_win.name", "text": "medal.retreat_win.text", "group": "戦い方" },
	"trader": { "name": "medal.trader.name", "text": "medal.trader.text", "group": "戦い方" },

	"captor": { "name": "medal.captor.name", "text": "medal.captor.text", "group": "戦い方" },
	"swarm_slayer": { "name": "medal.swarm_slayer.name", "text": "medal.swarm_slayer.text", "group": "戦い方" },
	"clean_sweep": { "name": "medal.clean_sweep.name", "text": "medal.clean_sweep.text", "group": "戦い方" },
	"head_hunter": { "name": "medal.head_hunter.name", "text": "medal.head_hunter.text", "group": "戦い方" },
	"tireless": { "name": "medal.tireless.name", "text": "medal.tireless.text", "group": "戦い方" },
	"by_a_thread": { "name": "medal.by_a_thread.name", "text": "medal.by_a_thread.text", "group": "戦い方" },

	"three_arrows": { "name": "medal.three_arrows.name", "text": "medal.three_arrows.text", "group": "団" },
	"from_the_ranks": { "name": "medal.from_the_ranks.name", "text": "medal.from_the_ranks.text", "group": "団" },
	"relic_collector": { "name": "medal.relic_collector.name", "text": "medal.relic_collector.text", "group": "団", "count": ["relics", 9] },
	"old_hand": { "name": "medal.old_hand.name", "text": "medal.old_hand.text", "group": "団", "count": ["runs", 10] },
	"commander": { "name": "medal.commander.name", "text": "medal.commander.text", "group": "団", "count": ["runs", 30] },
	"hill_of_graves": { "name": "medal.hill_of_graves.name", "text": "medal.hill_of_graves.text", "group": "団", "count": ["fallen", 50] },
	"learned": { "name": "medal.learned.name", "text": "medal.learned.text", "group": "団", "count": ["codex", 50] },
	"living_dictionary": { "name": "medal.living_dictionary.name", "text": "medal.living_dictionary.text", "group": "団", "count": ["codex", 100] },
	"make_a_name": { "name": "medal.make_a_name.name", "text": "medal.make_a_name.text", "group": "団", "count": ["epithets", 1] },
	"named_company": { "name": "medal.named_company.name", "text": "medal.named_company.text", "group": "団" },
	"legend": { "name": "medal.legend.name", "text": "medal.legend.text", "group": "団", "count": ["epithets", 17] },
	"lay_to_rest": { "name": "medal.lay_to_rest.name", "text": "medal.lay_to_rest.text", "group": "団", "count": ["rested", 1] },
	"memorial": { "name": "medal.memorial.name", "text": "medal.memorial.text", "group": "団", "count": ["rested", 10] },

	"vow_few": { "name": "medal.vow_few.name", "text": "medal.vow_few.text", "group": "誓い" },
	"vow_poverty": { "name": "medal.vow_poverty.name", "text": "medal.vow_poverty.text", "group": "誓い" },
	"vow_recruits": { "name": "medal.vow_recruits.name", "text": "medal.vow_recruits.text", "group": "誓い" },
	"vow_one_line": { "name": "medal.vow_one_line.name", "text": "medal.vow_one_line.text", "group": "誓い" },
	"vow_bare": { "name": "medal.vow_bare.name", "text": "medal.vow_bare.text", "group": "誓い" },
	"vow_no_rest": { "name": "medal.vow_no_rest.name", "text": "medal.vow_no_rest.text", "group": "誓い" },
	"vow_no_deaths": { "name": "medal.vow_no_deaths.name", "text": "medal.vow_no_deaths.text", "group": "誓い" },

	"vow_no_debt": { "name": "medal.vow_no_debt.name", "text": "medal.vow_no_debt.text", "group": "誓い" },
	"vow_no_fit": { "name": "medal.vow_no_fit.name", "text": "medal.vow_no_fit.text", "group": "誓い" },
	"vow_no_refill": { "name": "medal.vow_no_refill.name", "text": "medal.vow_no_refill.text", "group": "誓い" },
	"vow_no_notable": { "name": "medal.vow_no_notable.name", "text": "medal.vow_no_notable.text", "group": "誓い" },
	"three_vows": { "name": "medal.three_vows.name", "text": "medal.three_vows.text", "group": "誓い" },
}

const MEDAL_GROUPS:= ["挑戦", "道", "敵", "戦い方", "団", "誓い"]

const MEDAL_GROUP_KEYS:= { "挑戦": "medal.group.challenge", "道": "medal.group.path", "敵": "medal.group.enemy", "戦い方": "medal.group.tactics", "団": "medal.group.company", "誓い": "medal.group.oath" }



const CODEX_COUNT_KEYS:= { "敵": "records.codex_count.enemies", "イベント": "records.codex_count.events", "名品": "records.codex_count.relics",
	"冠": "records.codex_count.crowns", "仕込み": "records.codex_count.fittings", "備品": "records.codex_count.supplies",
	"技の完成形": "records.codex_count.techniques", "上位職（★5）": "records.codex_count.jobs", "災い": "records.codex_count.calamities", "二つ名": "records.codex_count.epithets" }



static func medal_name(id: String) -> String:

	if id in SERPENT_MEDALS and not serpent_met():
		return L.t("records.unknown")
	return L.t(MEDALS[id]["name"]) if MEDALS.has(id) else id


static func medal_text(id: String) -> String:
	if id in SERPENT_MEDALS and not serpent_met():
		return L.t("records.unknown")
	return L.t(MEDALS[id]["text"]) if MEDALS.has(id) else ""



static func medal_group_name(group: String) -> String:
	return L.t(MEDAL_GROUP_KEYS[group]) if MEDAL_GROUP_KEYS.has(group) else group

const CALAMITY_MEDALS:= {
	"dragon": "dragon_slayer", "black_banner": "banner_breaker",
	"green_tide": "tribe_bane", "dead_march": "grave_keeper",
}

const BIG_GAME:= ["robber_knight", "man_eater", "troll", "barrow_lord", "jarl", "high_priest"]

const MILESTONE_MEDALS:= { 10: "frontier_crossed", 15: "war_crossed", 20: "trial_crossed" }
const MAGIC_MEDALS:= { "witch": "witch_hunter", "vampire": "vampire_slayer", "necromancer": "exorcist" }


static var data:= {}



static func fresh() -> Dictionary:
	return {
		"version": 1,
		"runs": 0, "clears": 0,
		"calamity_clears": {}, "origin_clears": {}, "serpent_clears": {},
		"best_difficulty": -1, "unlocked_difficulty": 0,

		"lines_rule": 161, "fame_lines": [],

		"line_clear_rule": 287,


		"opened_rule": 169, "opened_log": [], "opened_before": [],

		"origin_unlocks": [],

		"van_origins": [],
		"unlocked_relics": STARTING_RELICS.duplicate(),
		"medals": [], "history": [],
		"last_origin": "survivors", "last_difficulty": 0,

		"world": 0,

		"codex": { "enemies": {}, "events": {}, "relics": [], "techniques": [], "jobs": [], "calamities": {}, "epithets": [], "crowns": [], "fittings": [], "supplies": [] },

		"kills": {}, "big": [], "looted": 0, "fallen": 0, "rested": 0,

		"grid": {}, "path_marks": {},

		"graves": [], "old_guard": [],


		"notables": { "seen": {}, "down": [], "foundling": {} },

		"dig": { "stock": 0, "dug": {}, "party": "" },
	}



const VERSION:= 1

static var recovery_note:= ""



static func valid(loaded) -> bool:
	return loaded is Dictionary and int(loaded.get("version", 0)) >= 1 and int(loaded.get("version", 0)) <= VERSION and loaded.has("medals")





static func load_records() -> void:
	_read_records()

	if Dev.active():
		unlock_everything()


static func _read_records() -> void:
	data = fresh()
	var found:= Vault.load_first(path, valid)
	if found["value"] == null:
		if found["broken"]:
			recovery_note = L.t("records.load.fresh")
		return
	if found["broken"]:
		recovery_note = L.t("records.load.from_backup")
	elif found["source"] != path:
		recovery_note = L.t("records.load.missing")
	var loaded: Dictionary = found["value"]

	if int(loaded.get("version", 0)) < VERSION and found["source"] == path:
		Vault.keep_named(path, "before_v%d" % VERSION)
	if true:

		for key in loaded:
			data[key] = loaded[key]
		for key in fresh()["codex"]:
			if not data["codex"].has(key):
				data["codex"][key] = fresh()["codex"][key]
		if not loaded.has("world"):
			_adopt_old_records()
		_adopt_fame_lines(loaded)
		_adopt_opened(loaded)
		_adopt_line_clears(loaded)

		Ruins.adopt(loaded, data)
		data["version"] = VERSION

		if found["source"] != path:
			save_records()



static func restore_from(backup_path: String) -> bool:
	var loaded = Vault.read(backup_path)
	if not valid(loaded):
		return false
	Vault.keep_named(path, "before_restore")
	data = fresh()
	for key in loaded:
		data[key] = loaded[key]
	for key in fresh()["codex"]:
		if not data["codex"].has(key):
			data["codex"][key] = fresh()["codex"][key]
	_adopt_fame_lines(loaded)
	_adopt_opened(loaded)
	_adopt_line_clears(loaded)
	Ruins.adopt(loaded, data)
	save_records()
	return true





static func _adopt_line_clears(loaded: Dictionary) -> void:
	if loaded.has("line_clear_rule"):
		return
	data["line_clear_rule"] = 287
	if data.get("unlock_all", false) or unlock_override:
		return
	if not data.has("opened_before") or not (data["opened_before"] is Array):
		data["opened_before"] = []
	var known:= func(kind: String, id: String) -> bool:
		for list_key in ["opened_log", "opened_before"]:
			for one in data.get(list_key, []):
				if one is Dictionary and one.get("kind", "") == kind and one.get("id", "") == id:
					return true
		return false
	var add:= func(kind: String, id: String, name: String, text: String, head: String) -> void:
		if not known.call(kind, id):
			data["opened_before"].append({ "kind": kind, "id": id, "name": name, "text": text, "head": head, "cause": L.t("records.cause.before"), "seen": true })
	for line in NEW_LINES:
		if not MercTypes.LINES.has(line) or not line_open(line):
			continue
		add.call("line", line, L.t("records.line_name", { "line": MercTypes.line_name(line) }), line_unlock_text(line) + L.t("records.period"), L.t("records.head.new_line"))
		for origin_id in Origins.ORIGINS:
			if Origins.line_of(origin_id) == line:
				add.call("origin", origin_id, Origins.origin_name(origin_id), Origins.origin_text(origin_id), L.t("records.head.new_origin"))
		for taught_id in Lessons.ids():
			if Lessons.line_of(taught_id) == line:
				add.call("card", Lessons.card_path(taught_id), Lessons.card_name(taught_id), L.t("records.taught_text", { "line": MercTypes.line_name(line) }), L.t("records.head.taught"))




static func _adopt_fame_lines(loaded: Dictionary) -> void:
	if loaded.has("lines_rule"):
		return
	var kept: Array = Array(data.get("fame_lines", [])).duplicate()
	var level:= fame_level(maxi(int(loaded.get("fame", 0)), 0))
	for line in OLD_LINE_FAME:
		if level >= OLD_LINE_FAME[line] and line not in kept:
			kept.append(line)
	data["fame_lines"] = kept
	data["lines_rule"] = 161



static func keep_backup() -> String:
	return Vault.keep_dated(path, 5)



static func _adopt_old_records() -> void:
	var history: Array = data["history"]
	if data["runs"] > 0:

		var beaten: int = history.filter(func(run): return run.get("beat_mid", false)).size()
		data["world"] = WORLD_STEPS.size() - 1 if data["runs"] > history.size() else mini(beaten, WORLD_STEPS.size() - 1)

	for calamity in data["calamity_clears"]:
		data["codex"]["calamities"][calamity] = [data["calamity_clears"][calamity], maxi(data["best_difficulty"], 0)]
	for i in range(history.size() - 1, -1, -1):
		if history[i].get("cleared", false):
			_mark_clear(history[i])



static func save_records() -> void:

	# 開発者モードの記録は残さない。ただしベータ版（版の名前が B）は残す（開発者モードの記録は別の置き場所 admin_records.dat なので、通常の記録には触らない）
	if Dev.active() and not beta_keeps_dev():
		dev_dirty = true
		return
	Vault.write(path, data, 3)


static func beta_keeps_dev() -> bool:
	return Transfer.game_version().begins_with("B") and Admin.on



static var dev_dirty:= false



static func drop_dev_changes() -> void:
	if Dev.active() or not dev_dirty or beta_keeps_dev():
		return
	dev_dirty = false
	load_records()



static func erase_all() -> void:
	data = fresh()
	save_records()


static func _ensure_loaded() -> void:
	if data.is_empty():
		load_records()


static func has_medal(id: String) -> bool:
	_ensure_loaded()
	return id in data["medals"]





static func world() -> int:
	_ensure_loaded()
	return world_override if world_override >= 0 else clampi(data.get("world", 0), 0, WORLD_STEPS.size() - 1)



static func open_factions() -> Array:
	var factions:= []
	for step in world() + 1:
		factions.append_array(WORLD_STEPS[step]["factions"])
	return factions




static var serpent_override:= false
static func serpent_open() -> bool:
	if serpent_override or data.get("unlock_all", false):
		return true
	for calamity in CALAMITY_MEDALS:
		if data.get("calamity_clears", {}).get(calamity, 0) <= 0:
			return false
	return true





static var serpent_met_override:= false
const SERPENT_PARTS:= ["sp_tail", "sp_heart", "sp_body", "sp_neck", "sp_head", "sp_core"]
static func serpent_met() -> bool:
	_ensure_loaded()
	if serpent_met_override or data.get("unlock_all", false) or serpent_calms() > 0:
		return true
	return SERPENT_PARTS.any(func(id): return knows_enemy(id))



const SERPENT_MEDALS:= ["serpent_slayer", "serpent_calmed", "second_lullaby", "deep_sleep", "calmed_today"]




static func has_pursued() -> bool:
	_ensure_loaded()
	if data.get("serpent_pursued", false) or not data.get("serpent_clears", {}).is_empty():
		return true
	for entry in data.get("history", []):
		if entry is Dictionary and entry.has("serpent"):
			return true
	return false



static func note_pursued() -> void:
	_ensure_loaded()
	data["serpent_pursued"] = true
	save_records()



static func serpent_calms() -> int:
	_ensure_loaded()
	var total:= 0
	for origin in data.get("serpent_clears", {}):
		total += int(data["serpent_clears"][origin].get("count", 1))
	return total




static var old_override:= false

static func old_relic_names() -> Array:
	return Supplies.OLD_RELICS.map(func(id): return Equipment.item_name(id) if Equipment.ITEMS.has(id) else Supplies.supply_name(id))
static func old_relics_open() -> bool:
	_ensure_loaded()
	return old_override or data.get("unlock_all", false) or serpent_calms() > 0







# 遠征の終わりに酒場に入った金の一行（結果画面の頭に出す）
static var last_pay_line:= ""
static var last_pay: Dictionary = {}


static func finish_serpent(summary: Dictionary) -> PackedStringArray:
	_ensure_loaded()
	var pay_line:= ""
	if Admin.new_ui():
		var paid:= RecruitData.serpent_reward(summary)
		pay_line = L.t("ui2.pay.result", { "n": paid, "list": RecruitData.last_pay_detail })
		last_pay = { "n": paid, "marks": RecruitData.last_pay_marks.duplicate(true), "text": pay_line }

	Ruins.finish_dig()

	var alive_names: Array = []
	for entry in summary.get("survivors", []):
		if entry is Dictionary:
			alive_names.append(String(entry.get("pack", {}).get("name", entry.get("name", ""))) if entry.get("pack") is Dictionary else String(entry.get("name", "")))
	resume_farewells(alive_names)
	var notices: PackedStringArray = []
	last_pay_line = pay_line
	var base: Dictionary = data["history"][0] if not data["history"].is_empty() and data["history"][0] is Dictionary else {}
	if base.get("origin", "") != summary["origin"] or base.get("calamity", "") != summary["calamity"] or base.has("serpent"):
		base = {}

	var new_fallen: Array = summary["fallen"].slice(base.get("fallen", []).size())
	data["fallen"] += new_fallen.size()
	for entry in new_fallen:
		_note_slain(entry)
		if entry.get("type_id", "") != "":
			data["graves"].push_front(_grave_of(entry))
	var slain: bool = summary.get("serpent_slain", false)
	if slain:
		var team: PackedStringArray = []
		for entry in summary["survivors"]:
			team.append(L.t("records.team_member", { "name": entry["name"], "job": entry["job"] }))
		var first_calm: bool = serpent_calms() == 0
		var clears: Dictionary = data.get("serpent_clears", {})
		var cell: Dictionary = clears.get(summary["origin"], { "difficulty": -1, "team": [], "count": 0 })
		clears[summary["origin"]] = { "difficulty": maxi(cell["difficulty"], summary["difficulty"]), "team": Array(team), "count": cell.get("count", 0) + 1 }
		data["serpent_clears"] = clears
		notices.append(L.t("records.serpent_noted"))

		var calm_medals:= ["serpent_calmed"]
		if serpent_calms() >= 2:
			calm_medals.append("second_lullaby")
		if summary["difficulty"] >= 10:
			calm_medals.append("deep_sleep")
		if summary["difficulty"] >= MAX_DIFFICULTY:
			calm_medals.append("calmed_today")
		notices.append_array(_award(calm_medals))

		if first_calm:
			pass
	last_finished = base
	var serpent_parts:= serpent_fame_parts(summary, base.get("squares", summary.get("squares", 0)), base.get("named", summary.get("named", [])).size())

	if String(summary.get("fame_bet", "")) == "serpent":
		var bet_bonus:= float(summary.get("fame_bet_bonus", 0.0))
		var named_now: int = maxi(Array(summary.get("named", [])).size() - Array(base.get("named", summary.get("named", []))).size(), 0) * FAME_POINTS["named"]
		var bet_base: int = Wager.base_of(serpent_parts, named_now) + (int(base.get("fame_bet_base", 0)) if slain else 0)
		var bet_part:= Wager.part("serpent", bet_bonus, 4 if slain else 3, bet_base)
		if slain:
			bet_part[0] = L.t("wager.part.serpent_all", { "rate": Wager.rate_text(Wager.full_rate("serpent", bet_bonus)) })
		serpent_parts.append(bet_part)
		settle_wager("serpent", bet_bonus, 4 if slain else 3)
	notices.append_array(add_fame(serpent_parts))
	if not base.is_empty():
		base["serpent"] = { "gates": summary.get("gates", []), "slain": slain, "place": summary.get("place", ""), "place_at": WorldMap.place_at(),
			"mirror": summary.get("mirror", ""), "fallen": new_fallen }
		# 闘技場に出す団：蛇に挑んだ時点の顔ぶれ（勝っても負けても）。蛇まで行かずに終わったら、4枚目を終えたときの生き残り
		var late_team: Array = Array(summary.get("serpent_party", []))
		if late_team.is_empty():
			late_team = Array(summary.get("survivors", []))
		if not late_team.is_empty():
			base["serpent"]["survivors"] = late_team
			base["serpent"]["supplies"] = Array(summary.get("supplies", [])).duplicate()

		if summary.get("deeds") is Array:
			base["deeds"] = summary["deeds"]

		if summary.get("stats") is Dictionary:
			base["stats"] = summary["stats"]

		if summary.has("play_seconds"):
			base["play_seconds"] = summary["play_seconds"]

		base["ended"] = today()
		if summary.get("abandoned", false):
			base["serpent"]["abandoned"] = true
		if not String(base.get("play_key", "")).is_empty():
			PlayLog.finish(base)
	save_records()
	return notices



static func serpent_fame_parts(summary: Dictionary, squares_before: int, named_before: int = 0) -> Array:
	var parts:= []
	var squares: int = maxi(summary.get("squares", 0) - squares_before, 0)
	if squares > 0:
		parts.append([L.t("records.fame.map4_squares", { "count": squares }), squares * FAME_POINTS["square"]])
	for gate in summary.get("gates", []):
		parts.append(["%s%s" % [L.t(TrueCalamity.NAME) if gate == "serpent" else TrueCalamity.gate_name(gate), L.t("records.fame.gate_calmed") if gate == "serpent" else L.t("records.fame.gate_beaten")], TrueCalamity.GATE_FAME[gate]])
	var total:= 0
	for part in parts:
		total += part[1]
	var bonus: int = (total * summary.get("difficulty", 0) * FAME_DIFFICULTY_PERCENT + 50) / 100
	if bonus > 0:
		parts.append([L.t("records.fame.difficulty", { "level": summary["difficulty"] }), bonus])

	parts.append_array(_named_fame(summary.get("named", []).slice(named_before)))
	return parts



static func serpent_cell(origin: String) -> Dictionary:
	_ensure_loaded()
	return data.get("serpent_clears", {}).get(origin, {})



static func endless_best(difficulty: int) -> Dictionary:
	_ensure_loaded()
	var all = data.get("endless_best", {})
	if not all is Dictionary:
		return {}
	var cell = all.get(str(difficulty), {})
	return cell if cell is Dictionary else {}



static func endless_all() -> Dictionary:
	_ensure_loaded()
	var all = data.get("endless_best", {})
	return all if all is Dictionary else {}





const MAP_PLACES:= ["act1", "act2", "act3", "edge", "pass", "empire", "sea"]
static func map_seen() -> Dictionary:
	_ensure_loaded()
	var seen:= {}
	var kept = data.get("map_seen", {})
	if kept is Dictionary:
		for key in kept:
			if key in MAP_PLACES and kept[key]:
				seen[key] = true
	for summary in data.get("history", []):
		if not summary is Dictionary:
			continue
		var reached:= -1
		if summary.get("place_at") is Dictionary and not summary["place_at"].is_empty():
			reached = int(summary["place_at"].get("act", 0))
		elif summary.has("battle"):
			reached = 0
		if summary.get("serpent") is Dictionary:
			reached = maxi(reached, TrueCalamity.ACT)
		if summary.get("cleared", false):
			reached = maxi(reached, 2)
		for act in mini(reached + 1, 4):
			seen[["act1", "act2", "act3", "edge"][act]] = true
	if not endless_all().is_empty():
		seen["pass"] = true
	if serpent_calms() > 0:
		seen["empire"] = true
		seen["edge"] = true
	for id in data["codex"]["enemies"]:
		if EnemyTypes.TYPES.get(id, {}).get("faction", "") == "north" and knows_enemy(id):
			seen["sea"] = true
			break
	return seen



static func note_map_seen(key: String) -> void:
	_ensure_loaded()
	if key not in MAP_PLACES:
		return
	if not data.get("map_seen") is Dictionary:
		data["map_seen"] = {}
	if data["map_seen"].get(key, false):
		return
	data["map_seen"][key] = true
	save_records()




static func finish_endless(wins: int, party: Array) -> PackedStringArray:
	_ensure_loaded()

	Ruins.finish_dig()

	var alive_names: Array = []
	for merc in party:
		if merc is Merc and not merc.is_dead():
			alive_names.append(merc.display_name)
	resume_farewells(alive_names)

	last_fame = {}
	var notices: PackedStringArray = []
	var key:= str(Run.difficulty)
	var best:= endless_best(Run.difficulty)
	if best.is_empty() or wins > int(best.get("wins", 0)):
		var team:= []
		for merc: Merc in party:
			if not merc.is_dead() and not merc.escort:
				team.append({ "name": merc.called(), "path": Paths.path_name(merc.path) if merc.path != "" else merc.job_name, "tier": merc.tier })
		var all:= endless_all().duplicate(true)
		all[key] = { "wins": wins, "team": team, "ended": today(), "origin": Run.origin, "difficulty": Run.difficulty }
		data["endless_best"] = all
		notices.append(L.t("endless.record_new", { "wins": wins, "level": Run.difficulty }))
	for entry in Run.fallen_log:
		if not entry.get("endless", false) or entry.get("endless_noted", false):
			continue
		entry["endless_noted"] = true
		data["fallen"] += 1
		_note_slain(entry)
		if entry.get("type_id", "") != "":
			data["graves"].push_front(_grave_of(entry))
	save_records()
	return notices



static func medal_ids() -> Array:
	return MEDALS.keys().filter(func(id): return not MEDALS[id].get("hidden", false) or serpent_open())



static func note_deed(medal_id: String) -> PackedStringArray:
	_ensure_loaded()
	var notices:= _award([medal_id])
	save_records()
	return notices



static func note_gate(gate: String) -> PackedStringArray:
	_ensure_loaded()
	var notices:= _award([TrueCalamity.GATE_MEDALS[gate]])
	save_records()
	return notices



static func open_calamities() -> Array:
	var calamities:= []
	for step in world() + 1:
		calamities.append_array(WORLD_STEPS[step]["calamities"])
	return calamities



static func world_step_text(step: int) -> String:
	var names: PackedStringArray = []
	for faction in WORLD_STEPS[step]["factions"]:
		names.append(EnemyTypes.faction_name(faction))
	for calamity in WORLD_STEPS[step]["calamities"]:
		names.append(Calamities.calamity_name(calamity))
	return L.t("records.sep.list").join(names)





static func knows_enemy(id: String) -> bool:
	_ensure_loaded()
	return data["codex"]["enemies"].get(id, [0, 0])[0] > 0





static func boss_intro_seen(key: String) -> bool:
	_ensure_loaded()
	return key in data.get("boss_intros", [])


static func note_boss_intro(key: String) -> void:
	_ensure_loaded()
	if not data.has("boss_intros"):
		data["boss_intros"] = []
	if key not in data["boss_intros"]:
		data["boss_intros"].append(key)


static func boss_known(id: String) -> bool:
	_ensure_loaded()
	return reveal_override or data.get("reveal_bosses", false) or knows_enemy(id)



static func enemy_stats(id: String) -> Array:
	_ensure_loaded()
	return data["codex"]["enemies"].get(id, [0, 0])



static func note_met(type_ids: Array) -> void:
	_ensure_loaded()
	var seen:= {}
	for id in type_ids:
		if id != "" and not seen.has(id):
			seen[id] = true
			var stats: Array = data["codex"]["enemies"].get(id, [0, 0])
			data["codex"]["enemies"][id] = [stats[0] + 1, stats[1]]

	save_records()



const SLAIN_NAMES:= 10




static func _note_slain(entry: Dictionary) -> void:
	var killer: String = str(entry.get("killer", ""))
	if killer == "" or killer == Events.MINE_KILLER:
		return
	if not data.get("slain_by") is Dictionary:
		data["slain_by"] = {}
	var cell: Dictionary = data["slain_by"].get(killer, { "names": [], "count": 0 })
	var names: Array = cell.get("names", [])
	names.push_front(str(entry.get("name", "")))
	if names.size() > SLAIN_NAMES:
		names.resize(SLAIN_NAMES)
	data["slain_by"][killer] = { "names": names, "count": int(cell.get("count", 0)) + 1 }



static func slain_by(type_id: String) -> Dictionary:
	_ensure_loaded()
	var all = data.get("slain_by", {})
	if not all is Dictionary or not all.get(type_id) is Dictionary:
		return { "names": [], "count": 0 }
	return { "names": all[type_id].get("names", []), "count": int(all[type_id].get("count", 0)) }



static func slayer_name(killer: String) -> String:
	if killer == "poison":
		return L.t("records.slayer.poison")
	if killer == Mirror.TYPE_ID:
		return L.t("records.slayer.mirror")
	return str(EnemyTypes.type_name(killer)) if EnemyTypes.TYPES.has(killer) else ""



static func slayer_suffix(entry: Dictionary) -> String:

	if str(entry.get("killer", "")) == Events.MINE_KILLER:
		return L.t("records.lost_in_mine")
	var who:= slayer_name(str(entry.get("killer", "")))
	return L.t("records.slain_by", { "who": who }) if who != "" else ""



static var new_notes: PackedStringArray = []



static func note_kill(type_id: String) -> void:
	_ensure_loaded()
	var type: Dictionary = EnemyTypes.TYPES.get(type_id, {})
	if type.is_empty():
		return
	var stats: Array = data["codex"]["enemies"].get(type_id, [1, 0])
	data["codex"]["enemies"][type_id] = [maxi(stats[0], 1), stats[1] + 1]

	if stats[1] + 1 in EnemyFlavor.note_steps(type_id) and L.t(type["name"]) not in new_notes:
		new_notes.append(L.t(type["name"]))
	data["kills"][type["faction"]] = data["kills"].get(type["faction"], 0) + 1
	if type_id in BIG_GAME and type_id not in data["big"]:
		data["big"].append(type_id)



static func note_fitting(id: String) -> void:
	_ensure_loaded()

	if (Fittings.FITTINGS.has(id) or Goods.is_good(id) or Trade.is_trade(id) or Consumables.is_item(id)) and id not in data["codex"]["fittings"]:
		data["codex"]["fittings"].append(id)




const ALLY_KINDS:= ["jobs", "paths", "techniques", "traits", "backgrounds"]



static func note_merc(merc: Merc) -> void:
	_ensure_loaded()
	var found:= { "jobs": [merc.type_id], "paths": [merc.path], "techniques": [merc.technique], "traits": merc.traits, "backgrounds": [merc.background] }
	var changed:= false
	for kind in ALLY_KINDS:
		var seen: Array = data["codex"].get("seen_" + kind, [])
		for id in found[kind]:
			if id != "" and id not in seen:
				seen.append(id)
				changed = true
		data["codex"]["seen_" + kind] = seen
	if changed:
		save_records()



static func ally_known(kind: String, id: String) -> bool:
	_ensure_loaded()
	return data.get("unlock_all", false) or id in data["codex"].get("seen_" + kind, [])




static func note_job_hired(merc: Merc) -> void:
	_ensure_loaded()
	if merc == null or merc.type_id == "":
		return
	var hired: Array = data["codex"].get("job_hired", [])
	if merc.type_id not in hired:
		hired.append(merc.type_id)
		data["codex"]["job_hired"] = hired
		save_records()



static func note_job_battles(mercs: Array) -> void:
	_ensure_loaded()
	var counts: Dictionary = data["codex"].get("job_battles", {})
	var done:= {}
	for merc in mercs:
		if merc == null or merc.type_id == "" or done.has(merc.type_id):
			continue
		done[merc.type_id] = true
		var hired: Array = data["codex"].get("job_hired", [])
		if merc.type_id not in hired:
			hired.append(merc.type_id)
			data["codex"]["job_hired"] = hired
		var count: int = int(counts.get(merc.type_id, 0)) + 1
		counts[merc.type_id] = count
		if count in MercFlavor.STEPS and MercFlavor.TEXTS.has(merc.type_id):
			var job_name: String = MercTypes.job_name(merc.type_id)
			if job_name != "" and job_name not in new_notes:
				new_notes.append(job_name)
	data["codex"]["job_battles"] = counts



static func job_battles(type_id: String) -> int:
	_ensure_loaded()
	return int(data["codex"].get("job_battles", {}).get(type_id, 0))



static func job_hired(type_id: String) -> bool:
	_ensure_loaded()
	return type_id in data["codex"].get("job_hired", [])



static func job_note_step(type_id: String) -> int:
	_ensure_loaded()
	if data.get("unlock_all", false):
		return 3
	return MercFlavor.open_step(job_hired(type_id), job_battles(type_id))



static func job_note_unseen(type_id: String) -> bool:
	_ensure_loaded()
	if not MercFlavor.TEXTS.has(type_id) or data.get("unlock_all", false):
		return false
	return job_note_step(type_id) > int(data["codex"].get("job_notes_seen", {}).get(type_id, 0))



static func mark_job_note_seen(type_id: String) -> void:
	_ensure_loaded()
	if not job_note_unseen(type_id):
		return
	var seen: Dictionary = data["codex"].get("job_notes_seen", {})
	seen[type_id] = job_note_step(type_id)
	data["codex"]["job_notes_seen"] = seen
	save_records()



static func note_supply(id: String) -> void:
	_ensure_loaded()
	var seen: Array = data["codex"].get("supplies", [])
	if Supplies.SUPPLIES.has(id) and id not in seen:
		seen.append(id)
		data["codex"]["supplies"] = seen
		save_records()



static func note_crowns(ids: Array) -> void:
	_ensure_loaded()
	for id in ids:
		if id not in data["codex"]["crowns"]:
			data["codex"]["crowns"].append(id)



static func note_event(id: String) -> void:
	_ensure_loaded()
	data["codex"]["events"][id] = data["codex"]["events"].get(id, 0) + 1
	save_records()



static func note_old_relic(id: String) -> void:
	_ensure_loaded()
	var seen: Array = data["codex"].get("old_relics", [])
	if id in Supplies.OLD_RELICS and id not in seen:
		seen.append(id)
		data["codex"]["old_relics"] = seen
		save_records()



static func knows_old_relic(id: String) -> bool:
	_ensure_loaded()

	return id in data["codex"].get("old_relics", []) or id in data["codex"].get("supplies", [])



static func gottfried_beaten() -> bool:
	_ensure_loaded()
	return data.get("gottfried_beaten", false)


static func note_gottfried_beaten() -> void:
	_ensure_loaded()
	data["gottfried_beaten"] = true
	save_records()


static func note_relic(id: String) -> void:
	_ensure_loaded()
	if Equipment.ITEMS.get(id, {}).get("quality", 0) == Equipment.RELIC and not Equipment.is_barrow(id) and id not in data["codex"]["relics"]:
		data["codex"]["relics"].append(id)

	if Equipment.is_barrow(id):
		if not data["codex"].has("barrow"):
			data["codex"]["barrow"] = []
		if id not in data["codex"]["barrow"]:
			data["codex"]["barrow"].append(id)



static func note_raised(merc: Merc) -> PackedStringArray:
	_ensure_loaded()
	if merc.tier < 5:
		return PackedStringArray()
	if merc.type_id not in data["codex"]["jobs"]:
		data["codex"]["jobs"].append(merc.type_id)
	if merc.technique != "" and merc.technique not in data["codex"]["techniques"]:
		data["codex"]["techniques"].append(merc.technique)
	var card_notice:= ""
	if merc.path != "":

		var mark:= _path_mark(merc.path)
		var open_before: int = mini(path_cards_open(merc.path), Paths.ordered_cards(merc.path).size())
		mark["raised_count"] = path_raised_count(merc.path) + 1
		mark["raised"] = true
		if not all_open() and open_before < Paths.ordered_cards(merc.path).size():
			var opened: CardData = load("res://cards/%s.tres" % Paths.ordered_cards(merc.path)[open_before])
			card_notice = L.t("records.raised.card", { "path": Paths.path_name(merc.path), "card": opened.shown_name() })
			reveal("card", opened.resource_path, opened.shown_name(), L.t("records.raised.card_text", { "path": Paths.path_name(merc.path) }), L.t("records.head.new_circulation"),
				L.t("records.raised.cause", { "path": Paths.path_name(merc.path) }))
	var notices:= _award(["from_the_ranks"] if merc.started_tier == 1 else [])
	if card_notice != "":
		notices.append(card_notice)
	notices.append_array(_award(_counted()))
	save_records()
	return notices



static func note_epithet(id: String) -> PackedStringArray:
	_ensure_loaded()
	if id not in data["codex"]["epithets"]:
		data["codex"]["epithets"].append(id)
	var notices:= _award(_counted())
	save_records()
	return notices



static func codex_counts() -> Dictionary:
	_ensure_loaded()
	var codex: Dictionary = data["codex"]
	var relic_total:= 0
	for id in Equipment.ITEMS:
		if Equipment.ITEMS[id]["quality"] == Equipment.RELIC and not Equipment.ITEMS[id].get("unique", false) and not Equipment.is_barrow(id):
			relic_total += 1
	return {
		"敵": [EnemyTypes.TYPES.keys().filter(func(id): return knows_enemy(id) and EnemyTypes.listed(id)).size(),
			EnemyTypes.TYPES.keys().filter(func(id): return EnemyTypes.listed(id)).size()],
		"イベント": [codex["events"].keys().filter(func(id): return Events.EVENTS.has(id) and not Ev313.retired(id)).size(), Events.EVENTS.keys().filter(func(id): return not Ev313.retired(id)).size()],
		"名品": [codex["relics"].size(), relic_total],
		"冠": [codex["crowns"].size(), Crowns.CROWNS.size()],
		"仕込み": [codex["fittings"].filter(func(one): return Fittings.FITTINGS.has(one)).size(), Fittings.FITTINGS.size()],
		"備品": [codex.get("supplies", []).filter(func(id): return Supplies.listed(id)).size(), Supplies.SUPPLIES.keys().filter(func(id): return Supplies.listed(id)).size()],
		"技の完成形": [codex["techniques"].filter(func(id): return not Techniques.TECHNIQUES.get(id, {}).get("retired", false)).size(), Techniques.TECHNIQUES.keys().filter(func(id): return not Techniques.TECHNIQUES[id].get("retired", false)).size()],
		"上位職（★5）": [codex["jobs"].size(), Paths.PATHS.size()],
		"災い": [codex["calamities"].size(), Calamities.ready_ids().size()],
		"二つ名": [codex["epithets"].size(), Epithets.EPITHETS.size()],
	}



static func codex_percent() -> int:
	var have:= 0
	var total:= 0
	var counts:= codex_counts()
	for key in counts:
		have += counts[key][0]
		total += counts[key][1]
	return have * 100 / maxi(total, 1)




static func grid_key(origin: String, calamity: String) -> String:
	return "%s|%s" % [origin, calamity]



static func _path_mark(path_id: String) -> Dictionary:
	if not data["path_marks"].has(path_id):
		data["path_marks"][path_id] = { "raised": false, "cleared": false }
	return data["path_marks"][path_id]


static func path_mark(path_id: String) -> Dictionary:
	_ensure_loaded()
	return data["path_marks"].get(path_id, { "raised": false, "cleared": false })



static func _mark_clear(summary: Dictionary) -> void:
	var key:= grid_key(summary["origin"], summary["calamity"])
	var team: PackedStringArray = []
	for entry in summary["survivors"]:
		team.append(L.t("records.team_member", { "name": entry["name"], "job": entry["job"] }))
	var cell: Dictionary = data["grid"].get(key, { "difficulty": -1, "team": [] })
	data["grid"][key] = { "difficulty": maxi(cell["difficulty"], summary["difficulty"]), "team": Array(team) }
	var seen: Array = data["codex"]["calamities"].get(summary["calamity"], [0, 0])
	data["codex"]["calamities"][summary["calamity"]] = [maxi(seen[0], 1), maxi(seen[1], summary["difficulty"])]
	for entry in summary["survivors"]:
		var path_id: String = entry.get("path_id", "")
		if path_id != "" and Paths.PATHS.has(path_id):
			_path_mark(path_id)["cleared"] = true
			if entry["tier"] >= 5:
				_path_mark(path_id)["raised"] = true
				if entry.get("type_id", "") != "" and entry["type_id"] not in data["codex"]["jobs"]:
					data["codex"]["jobs"].append(entry["type_id"])





static func progress(id: String) -> Array:
	_ensure_loaded()
	var count: Array = MEDALS[id].get("count", [])
	if count.is_empty():
		return []
	var key: String = count[0]
	var now:= 0
	if key.begins_with("kills:"):
		now = data["kills"].get(key.trim_prefix("kills:"), 0)
	else:
		match key:
			"grid": now = data["grid"].size()
			"path_medals": now = data["medals"].filter(func(medal): return medal.begins_with("path_")).size()
			"big": now = data["big"].size()
			"magic": now = MAGIC_MEDALS.values().filter(func(medal): return medal in data["medals"]).size()
			"relics": now = data["unlocked_relics"].size()
			"codex": now = codex_percent()
			"epithets": now = data["codex"]["epithets"].size()
			_: now = data.get(key, 0)
	return [mini(now, count[1]), count[1]]



static func _counted() -> Array:
	var reached:= []
	for id in MEDALS:
		var now:= progress(id)
		if not now.is_empty() and now[0] >= now[1]:
			reached.append(id)
	if not data["big"].is_empty():
		reached.append("big_game")
	return reached



static func _award(ids: Array) -> PackedStringArray:
	var notices: PackedStringArray = []
	for id in ids:
		if id not in data["medals"]:
			data["medals"].append(id)
			# 勲章は右下の知らせ（MedalToast）で出すので、画面の文には足さない
			MedalToast.queue(id)
			reveal("medal", id, medal_name(id), medal_text(id), L.t("records.head.medal"), L.t("records.head.medal"))

			if MEDAL_SUPPLIES.has(id) and not all_open():
				var supply: String = MEDAL_SUPPLIES[id]
				reveal("supply", supply, Supplies.supply_name(supply), Supplies.text_of(supply), L.t("records.head.new_circulation"), L.t("records.cause.medal", { "name": medal_name(id) }))
	return notices





static var reveals: Array = []



static func reveal(kind: String, id: String, name: String, text: String, head: String, cause: String = "") -> void:
	_note_opened(kind, id, name, text, head, cause)
	for one in reveals:
		if one["kind"] == kind and one["id"] == id:
			return
	reveals.append({ "kind": kind, "id": id, "name": name, "text": text, "head": head, "cause": cause })





const OPENED_FILTERS:= [
	["records.opened_filters.0.0", []], ["records.opened_filters.1.0", ["supply", "old_relics"]], ["records.opened_filters.2.0", ["relic"]], ["records.opened_filters.3.0", ["card"]], ["records.opened_filters.4.0", ["origin"]],
	["records.opened_filters.5.0", ["medal", "crown", "difficulty", "line", "vows", "renown"]],
]



static func _note_opened(kind: String, id: String, name: String, text: String, head: String, cause: String) -> void:
	_ensure_loaded()
	if not data.has("opened_log") or not (data["opened_log"] is Array):
		data["opened_log"] = []
	for one in data["opened_log"]:
		if one is Dictionary and one.get("kind", "") == kind and one.get("id", "") == id:
			return
	data["opened_log"].append({ "kind": kind, "id": id, "name": name, "text": text, "head": head, "cause": cause, "seen": false })



static func opened_entries() -> Array:
	_ensure_loaded()
	var list:= []
	var opened_log: Array = data.get("opened_log", [])
	for i in range(opened_log.size() - 1, -1, -1):
		if opened_log[i] is Dictionary:
			list.append(opened_log[i])
	for one in data.get("opened_before", []):
		if one is Dictionary:
			var entry: Dictionary = one.duplicate()
			entry["before"] = true
			entry["seen"] = true
			list.append(entry)
	return list



static func unseen_opened() -> int:
	_ensure_loaded()
	return Array(data.get("opened_log", [])).filter(func(one): return one is Dictionary and not one.get("seen", false)).size()



static func mark_opened_seen() -> void:
	if unseen_opened() == 0:
		return
	for one in data["opened_log"]:
		if one is Dictionary:
			one["seen"] = true
	save_records()



static func opened_in_filter(kind: String, filter: int) -> bool:
	var kinds: Array = OPENED_FILTERS[clampi(filter, 0, OPENED_FILTERS.size() - 1)][1]
	return kinds.is_empty() or kind in kinds



static func _adopt_opened(loaded: Dictionary) -> void:
	if loaded.has("opened_rule"):
		return
	data["opened_before"] = _legacy_opened()
	if not data.has("opened_log") or not (data["opened_log"] is Array):
		data["opened_log"] = []
	data["opened_rule"] = 169




static func _legacy_opened() -> Array:
	var list:= []
	if data.get("unlock_all", false) or unlock_override:
		return list
	var add:= func(kind: String, id: String, name: String, text: String, head: String) -> void:
		list.append({ "kind": kind, "id": id, "name": name, "text": text, "head": head, "cause": L.t("records.cause.before"), "seen": true })
	for level in range(1, mini(fame_level(), FAME_UNLOCKS.size()) + 1):
		var entry: Dictionary = FAME_UNLOCKS[level - 1]
		if entry.has("supply") and Supplies.SUPPLIES.has(entry["supply"]):
			add.call("supply", entry["supply"], Supplies.supply_name(entry["supply"]), Supplies.text_of(entry["supply"]), L.t("records.head.new_circulation"))
		elif entry.has("crown") and Crowns.CROWNS.has(entry["crown"]):
			add.call("crown", entry["crown"], Crowns.crown_name(entry["crown"]), Crowns.describe(entry["crown"], 3), L.t("records.head.new_crown"))
	for id in data.get("medals", []):
		if MEDALS.has(id):
			add.call("medal", id, medal_name(id), medal_text(id), L.t("records.head.medal"))
			if MEDAL_SUPPLIES.has(id) and Supplies.SUPPLIES.has(MEDAL_SUPPLIES[id]):
				add.call("supply", MEDAL_SUPPLIES[id], Supplies.supply_name(MEDAL_SUPPLIES[id]), Supplies.text_of(MEDAL_SUPPLIES[id]), L.t("records.head.new_circulation"))
	for relic in data.get("unlocked_relics", []):
		if relic not in STARTING_RELICS and Equipment.ITEMS.has(relic):
			add.call("relic", relic, Equipment.item_name(relic), Equipment.describe(relic), L.t("records.head.new_circulation"))
	for path_id in Paths.PATHS:

		if Paths.is_special(path_id):
			continue
		var cards: Array = Paths.ordered_cards(path_id)
		for i in range(path_cards_start(path_id), mini(path_cards_start(path_id) + path_raised_count(path_id), cards.size())):
			var card:= load("res://cards/%s.tres" % cards[i]) as CardData
			if card != null:
				add.call("card", card.resource_path, card.shown_name(), L.t("records.raised.card_text", { "path": Paths.path_name(path_id) }), L.t("records.head.new_circulation"))
	for level in range(1, int(data.get("unlocked_difficulty", 0)) + 1):
		add.call("difficulty", str(level), L.t("records.difficulty_name", { "level": level }), L.t(Run.DIFFICULTY_RULES[mini(level, Run.DIFFICULTY_RULES.size() - 1)]), L.t("records.head.difficulty", { "level": level }))
	var first:= true
	for id in Origins.ORIGINS:

		if first:
			first = false
			continue
		if origin_open(id):
			add.call("origin", id, Origins.origin_name(id), Origins.origin_text(id), L.t("records.head.new_origin"))
	for line in NEW_LINES:
		if MercTypes.LINES.has(line) and line_open(line):
			add.call("line", line, L.t("records.line_name", { "line": MercTypes.line_name(line) }), line_unlock_text(line) + L.t("records.period"), L.t("records.head.new_line"))
			for taught_id in Lessons.ids():
				if Lessons.line_of(taught_id) == line:
					add.call("card", Lessons.card_path(taught_id), Lessons.card_name(taught_id), L.t("records.taught_text", { "line": MercTypes.line_name(line) }), L.t("records.head.taught"))
	if vows_open():
		add.call("vows", "vows", L.t("records.vows_name"), L.t("records.vows_text"), L.t("records.head.vows"))
	return list



static func note_mid_boss(origin: String) -> PackedStringArray:
	_ensure_loaded()
	var notices:= _award(["first_blood"])

	notices.append_array(notables_return(Run.notables_fallen))
	save_records()
	return notices






static func note_battle(facts: Dictionary) -> PackedStringArray:
	_ensure_loaded()
	var earned:= []
	data["looted"] += facts.get("looted", 0)
	for type_id in facts.get("killed", []):
		if MAGIC_MEDALS.has(type_id):
			earned.append(MAGIC_MEDALS[type_id])
		if type_id == "thief":
			earned.append("no_escape")
	if facts.get("turn_kills", 0) >= 3:
		earned.append("clean_sweep")
	if facts.get("won", false):
		if facts.get("swarm", false) and facts.get("deaths", 0) == 0:
			earned.append("swarm_slayer")
		if facts.get("boss", false) and facts.get("minions_killed", 0) == 0:
			earned.append("head_hunter")
		if facts.get("fatigue", 0) >= 5:
			earned.append("tireless")
		if facts.get("survivors", 0) == 1 and facts.get("last_hp", 99) <= 5:
			earned.append("by_a_thread")
	var notices:= _award(earned)
	notices.append_array(_award(_counted()))
	save_records()
	return notices



static var last_finished:= {}



static func today() -> Dictionary:
	var now:= Time.get_date_dict_from_system()
	return { "year": int(now["year"]), "month": int(now["month"]), "day": int(now["day"]) }




static func keep_end_view(view: Dictionary) -> void:
	if last_finished.is_empty() or not (data.get("history", []) + data.get("quick_history", [])).any(func(one): return is_same(one, last_finished)):
		return
	last_finished["end_view"] = view
	save_records()






# クイックモードの記録は、ふつうの遠征と分ける（難しさの開放・踏破の記録・名声・闘技場の団には数えない）。
# 挑戦の一覧も quick_history に分ける（history は、出自の開放や闘技場の団を決めるのにも使うため）。見せるときに一緒に並べる
static func _finish_quick(summary: Dictionary) -> PackedStringArray:
	var notices: PackedStringArray = []
	var kept: Dictionary = data.get("quick", { "runs": 0, "clears": 0, "best_time": -1, "best_difficulty": -1 })
	kept["runs"] = int(kept["runs"]) + 1
	if summary.get("cleared", false):
		kept["clears"] = int(kept["clears"]) + 1
		kept["best_difficulty"] = maxi(int(kept["best_difficulty"]), int(summary.get("difficulty", 0)))
		var took:= int(summary.get("play_seconds", 0))
		if took > 0 and (int(kept["best_time"]) < 0 or took < int(kept["best_time"])):
			kept["best_time"] = took
			notices.append(L.t("quick.best_time", { "m": took / 60, "s": "%02d" % (took % 60) }))
	data["quick"] = kept
	for one in data["old_guard"]:
		if one is Dictionary:
			one.erase("away")
	data["lottery_seed"] = 0
	last_fame = {}
	summary["ended"] = today()
	summary["ended_at"] = int(Time.get_unix_time_from_system())
	if not summary.has("place_at"):
		summary["place_at"] = WorldMap.place_at()
	last_finished = summary
	PlayLog.finish(summary, Run.fallen_log)
	if not data.get("quick_history") is Array:
		data["quick_history"] = []
	data["quick_history"].push_front(summary)
	if data["quick_history"].size() > HISTORY_LIMIT:
		data["quick_history"].resize(HISTORY_LIMIT)
	save_records()
	return notices


# 挑戦の一覧に出す順（新しい順に、ふつうの遠征とクイックモードを混ぜる）
static func all_history() -> Array:
	_ensure_loaded()
	var quick: Array = data.get("quick_history", []) if data.get("quick_history") is Array else []
	if quick.is_empty():
		return data["history"]
	var out: Array = []
	var q:= 0
	for one in data["history"]:
		while q < quick.size() and _ended_key(quick[q]) >= _ended_key(one):
			out.append(quick[q])
			q += 1
		out.append(one)
	return out + quick.slice(q)


static func _ended_key(summary) -> int:
	if not summary is Dictionary:
		return 0
	if int(summary.get("ended_at", 0)) > 0:
		return int(summary["ended_at"])
	var day = summary.get("ended")
	if not day is Dictionary or not day.has("year"):
		return 0
	return int(Time.get_unix_time_from_datetime_dict({ "year": int(day["year"]), "month": int(day.get("month", 1)), "day": int(day.get("day", 1)), "hour": 0, "minute": 0, "second": 0 }))


# その記録の「最速」を比べる相手（クイックモードはクイックモードどうし）
static func best_time_for(summary: Dictionary) -> int:
	if summary.get("quick", false):
		return int(data.get("quick", {}).get("best_time", -2)) if data.get("quick") is Dictionary else -2
	return int(data.get("best_time", -2))



static func finish_run(summary: Dictionary) -> PackedStringArray:
	_ensure_loaded()
	# 新しい酒場：遠征から戻ると、どこまで進んだかに応じて酒場の所持金に金が入る（難しさで上乗せ。金庫の上限まで）
	var pay_line:= ""
	if Admin.new_ui():
		var paid:= RecruitData.expedition_pay(summary)
		pay_line = L.t("ui2.pay.result", { "n": paid, "list": RecruitData.last_pay_detail })
		last_pay = { "n": paid, "marks": RecruitData.last_pay_marks.duplicate(true), "text": pay_line }

	if Daily.on():
		# デイリー：名声・図鑑・勲章・開放・炉端は動かさない。酒場の金だけ入る
		Daily.finish(summary)
		last_pay_line = pay_line
		last_finished = {}
		last_fame = {}
		return PackedStringArray()
	Ruins.finish_dig()
	var notices: PackedStringArray = []
	last_pay_line = pay_line
	if summary.get("quick", false):
		return _finish_quick(summary)

	var origins_before: Array = Origins.ORIGINS.keys().filter(func(id): return origin_open(id))
	var vows_before:= vows_open()

	var lines_before: Array = NEW_LINES.filter(func(line): return line_open(line) and (_line_announced(line) or all_open() or serpent_open() or line in data.get("fame_lines", [])))
	data["runs"] += 1

	if not data.get("played_origins") is Array:
		data["played_origins"] = []
	if String(summary.get("origin", "")) != "" and summary.get("origin", "") not in data["played_origins"]:
		data["played_origins"].append(summary.get("origin", ""))
	data["fallen"] += summary["fallen"].size()
	if summary["cleared"]:
		data["clears"] += 1
		var calamity: String = summary["calamity"]
		data["calamity_clears"][calamity] = data["calamity_clears"].get(calamity, 0) + 1
		var origin: String = summary["origin"]
		data["origin_clears"][origin] = data["origin_clears"].get(origin, 0) + 1
		var difficulty: int = summary["difficulty"]
		data["best_difficulty"] = maxi(data["best_difficulty"], difficulty)

		var opened:= false
		if difficulty + 1 > data["unlocked_difficulty"] and difficulty < MAX_DIFFICULTY and summary.get("helps", []).is_empty():
			data["unlocked_difficulty"] = difficulty + 1
			opened = true
		# 最初から選べる段（FREE_DIFFICULTY）までは、開いた知らせを出さない（もう選べるため）
		if opened and difficulty + 1 > FREE_DIFFICULTY:
			notices.append(L.t("records.head.difficulty", { "level": (difficulty + 1) }))
			reveal("difficulty", str(difficulty + 1), L.t("records.difficulty_name", { "level": (difficulty + 1) }), L.t(Run.DIFFICULTY_RULES[mini(difficulty + 1, Run.DIFFICULTY_RULES.size() - 1)]),
				L.t("records.head.difficulty", { "level": (difficulty + 1) }), L.t("records.cause.cleared_at", { "level": difficulty }))
		_mark_clear(summary)
		data["codex"]["calamities"][calamity][0] = data["calamity_clears"][calamity]



	_ensure_guard_ids()

	farewell_gids = []
	if summary["cleared"] or summary.get("abandoned", false):
		for entry in summary["survivors"]:
			var kept = entry.get("pack", {})
			if kept is Dictionary and kept.has("type_id") and not kept.get("keystone", false) and not kept.get("undead", false) and kept.get("notable", "") == "":
				_return_to_hearth(kept.duplicate(true), summary)

	for entry in summary["fallen"]:
		if entry is Dictionary and String(entry.get("guard_id", "")) != "":
			var at:= _guard_at(String(entry["guard_id"]))
			if at >= 0:
				data["old_guard"].remove_at(at)

	for one in data["old_guard"]:
		if one is Dictionary:
			one.erase("away")

	for entry in summary["fallen"]:
		_note_slain(entry)
		if entry.get("type_id", "") != "":
			data["graves"].push_front(_grave_of(entry))
	notices.append_array(_award(_earned(summary)))

	if int(summary.get("trade_profit", 0)) > Trade.MEDAL_PROFIT:
		notices.append_array(_award(["trader"]))
	data["fled"] = int(data.get("fled", 0)) + int(summary.get("fled", 0))
	if summary.get("beat_mid", false):

		if not data.has("van_origins"):
			data["van_origins"] = []
		if summary.get("origin", "") not in data["van_origins"]:
			data["van_origins"].append(summary.get("origin", ""))

		var relic:= _unlock_relic()
		if relic != "":
			notices.append(L.t("records.notice.new_relic", { "name": Equipment.item_name(relic) }))
			reveal("relic", relic, Equipment.item_name(relic), Equipment.describe(relic), L.t("records.head.new_circulation"), L.t("records.cause.vanguard"))
		if data["world"] < WORLD_STEPS.size() - 1:
			data["world"] += 1
			notices.append(L.t("records.notice.world", { "rumor": L.t(WORLD_STEPS[data["world"]]["rumor"]), "what": world_step_text(data["world"]) }))
	for id in Origins.ORIGINS:
		if id not in origins_before and origin_open(id) and not Origins.is_hidden(id) and Origins.line_of(id) == "":
			notices.append(L.t("records.notice.origin", { "name": Origins.origin_name(id) }))
			reveal("origin", id, Origins.origin_name(id), Origins.origin_text(id), L.t("records.head.new_origin"), L.t("records.cause.prev_origin"))

	for line in NEW_LINES:
		if line not in lines_before and line_open(line) and MercTypes.LINES.has(line):
			var cause:= line_cause(line)
			notices.append(L.t("records.notice.line", { "line": MercTypes.line_name(line), "how": cause }))
			reveal("line", line, L.t("records.line_name", { "line": MercTypes.line_name(line) }), L.t("records.cause.sentence", { "cause": cause }) + line_unlock_text(line) + L.t("records.period"), L.t("records.head.new_line"), cause)

			for origin_id in Origins.ORIGINS:
				if Origins.line_of(origin_id) == line and origin_id not in origins_before and origin_open(origin_id):
					notices.append(L.t("records.notice.origin", { "name": Origins.origin_name(origin_id) }))
					reveal("origin", origin_id, Origins.origin_name(origin_id), Origins.origin_text(origin_id), L.t("records.head.new_origin"), cause)

			for taught_id in Lessons.ids():
				if Lessons.line_of(taught_id) == line:
					reveal("card", Lessons.card_path(taught_id), Lessons.card_name(taught_id), L.t("records.taught_text", { "line": MercTypes.line_name(line) }), L.t("records.head.taught"), cause)

	notices.append_array(_check_hidden(summary))
	if not vows_before and vows_open():
		notices.append(L.t("records.notice.vows"))
		reveal("vows", "vows", L.t("records.vows_name"), L.t("records.vows_text"), L.t("records.head.vows"), L.t("records.cause.first_clear"))
	notices.append_array(_award(_counted()))

	notices.append_array(add_fame(fame_parts(summary)))

	if summary.get("cleared", false) and summary.has("play_seconds"):
		var best_time:= int(data.get("best_time", -1))
		if best_time < 0 or int(summary["play_seconds"]) < best_time:
			data["best_time"] = int(summary["play_seconds"])

	summary["ended"] = today()
	summary["ended_at"] = int(Time.get_unix_time_from_system())

	if not summary.has("place_at"):
		summary["place_at"] = WorldMap.place_at()


	var bet:= String(summary.get("fame_bet", ""))
	settle_wager(bet, float(summary.get("fame_bet_bonus", 0.0)), Wager.reached_of(summary))
	if bet == "serpent" and summary.get("cleared", false):
		var bet_parts: Array = Array(last_fame.get("parts", [])).slice(0, maxi(Array(last_fame.get("parts", [])).size() - 1, 0))
		summary["fame_bet_base"] = Wager.base_of(bet_parts, Array(summary.get("named", [])).size() * FAME_POINTS["named"])

	if not data.get("first_run_date") is Dictionary:
		var oldest: Dictionary = summary["ended"]
		for one in data["history"]:
			if one is Dictionary and one.get("ended") is Dictionary:
				oldest = one["ended"]
		data["first_run_date"] = oldest.duplicate()

	data["lottery_seed"] = 0
	last_finished = summary
	PlayLog.finish(summary, Run.fallen_log)
	data["history"].push_front(summary)
	if data["history"].size() > HISTORY_LIMIT:
		data["history"].resize(HISTORY_LIMIT)
	save_records()
	return notices



static func _earned(summary: Dictionary) -> Array:
	var earned:= []
	if not summary["cleared"]:
		return earned
	var survivors: Array = summary["survivors"]
	if CALAMITY_MEDALS.has(summary["calamity"]):
		earned.append(CALAMITY_MEDALS[summary["calamity"]])
	var all_four:= true
	for calamity in CALAMITY_MEDALS:
		if data["calamity_clears"].get(calamity, 0) <= 0:
			all_four = false
	if all_four:
		earned.append("four_calamities")
	if summary["fallen"].is_empty():
		earned.append("no_losses")
	if survivors.size() <= 3:
		earned.append("chosen_few")
	if summary["origin"] == "lone_wolf":
		earned.append("lone_wolf")
	if survivors.filter(func(entry): return entry["tier"] >= 5).size() >= 3:
		earned.append("veterans")
	if summary["gold"] >= 300:
		earned.append("miser")

	if summary["gold"] < 0:
		earned.append("debt_victory")
	if summary.has("ever_debt") and not summary["ever_debt"]:
		earned.append("in_the_black")

	if int(summary.get("fled", 0)) > 0:
		earned.append("retreat_win")
	if summary["difficulty"] >= 5:
		earned.append("hardened")
	if summary["difficulty"] >= MAX_DIFFICULTY:
		earned.append("red_forever")

	for level in MILESTONE_MEDALS:
		if summary["difficulty"] >= level:
			earned.append(MILESTONE_MEDALS[level])

	var lines:= {}
	for entry in survivors:
		lines[entry.get("line", "")] = true
		if entry["tier"] >= 5 and MEDALS.has("path_" + entry.get("path_id", "")):
			earned.append("path_" + entry["path_id"])
	if lines.has("盾") and lines.has("槍") and lines.has("弓"):
		earned.append("three_arrows")
	if survivors.filter(func(entry): return entry.get("epithet", "") != "").size() >= 3:
		earned.append("named_company")

	var kept: Array = summary.get("vows", []).filter(func(vow): return vow not in summary.get("broken_vows", []))

	if not summary.get("helps", []).is_empty():
		kept = []
	for vow in kept:
		if MEDALS.has("vow_" + vow):
			earned.append("vow_" + vow)
	if kept.size() >= 3:
		earned.append("three_vows")
	return earned





static func van_beaten(origin: String) -> bool:
	_ensure_loaded()
	if origin in data.get("van_origins", []):
		return true
	for summary in data.get("history", []):
		if summary is Dictionary and summary.get("origin", "") == origin and (summary.get("beat_mid", false) or summary.get("cleared", false)):
			return true
	if int(data.get("origin_clears", {}).get(origin, 0)) > 0:
		return true
	for key in data.get("grid", {}):
		if str(key).begins_with(origin + "|"):
			return true

	var old_marks: Array = data.get("origin_unlocks", [])
	match origin:
		"survivors": return "militia" in old_marks or "old_pair" in old_marks
		"old_pair": return "lone_wolf" in old_marks

		"militia": return van_beaten("old_pair")
	return false




static func origin_open(id: String) -> bool:

	if not Origins.ORIGINS.has(id) or Origins.is_retired(id):
		return false

	if origin_bought(id):
		return true

	if Origins.line_of(id) != "":
		return all_open() or line_open(Origins.line_of(id))

	if Origins.is_hidden(id):
		_ensure_loaded()
		return all_open() or id in data.get("hidden_origins", [])

	if Origins.fame_need(id) > 0:
		return all_open() or Renown.points() >= Origins.fame_need(id)
	var before:= Origins.previous(id)
	if before == "" or all_open():
		return true

	return origin_played(before) or van_beaten(before)



static func origin_played(origin: String) -> bool:
	_ensure_loaded()
	if origin in data.get("played_origins", []):
		return true
	for summary in data.get("history", []):
		if summary is Dictionary and summary.get("origin", "") == origin:
			return true
	return false





static func take_new_origins() -> Array:
	_ensure_loaded()
	if all_open():
		return []
	var known:= func(id: String) -> bool:
		for list_key in ["opened_log", "opened_before"]:
			for one in data.get(list_key, []):
				if one is Dictionary and one.get("kind", "") == "origin" and one.get("id", "") == id:
					return true
		return false
	var entries:= []
	var first:= true
	for id in Origins.ORIGINS:

		if first:
			first = false
			continue
		if Origins.open_start(id) or not origin_open(id) or known.call(id):
			continue
		var cause:= L.t("records.cause.loosened")
		_note_opened("origin", id, Origins.origin_name(id), Origins.origin_text(id), L.t("records.head.new_origin"), cause)
		entries.append({ "kind": "origin", "id": id, "name": Origins.origin_name(id), "text": Origins.origin_text(id), "head": L.t("records.head.new_origin"), "cause": cause })
	if not entries.is_empty():
		save_records()
	return entries



static func origin_bought(id: String) -> bool:
	_ensure_loaded()
	return id in data.get("bought_origins", [])



static func buy_origin_block(id: String) -> String:
	if Origins.price(id) <= 0:
		return "none"
	if origin_open(id):
		return "open"
	if Ruins.stock() < Origins.price(id):
		return "short"
	return ""





static func buy_origin(id: String) -> Array:
	if buy_origin_block(id) != "":
		return []
	var lines_before: Array = NEW_LINES.filter(func(line): return line_open(line))
	Ruins.spend(Origins.price(id))
	if not data.get("bought_origins") is Array:
		data["bought_origins"] = []
	data["bought_origins"].append(id)
	var cause:= L.t("records.cause.bought", { "n": Origins.price(id) })
	var entries:= []
	var add:= func(kind: String, one_id: String, one_name: String, text: String, head: String) -> void:
		_note_opened(kind, one_id, one_name, text, head, cause)
		entries.append({ "kind": kind, "id": one_id, "name": one_name, "text": text, "head": head, "cause": cause })
	add.call("origin", id, Origins.origin_name(id), Origins.origin_text(id), L.t("records.head.new_origin"))

	for line in NEW_LINES:
		if line not in lines_before and line_open(line) and MercTypes.LINES.has(line):
			add.call("line", line, L.t("records.line_name", { "line": MercTypes.line_name(line) }), L.t("records.cause.sentence", { "cause": cause }) + line_unlock_text(line) + L.t("records.period"), L.t("records.head.new_line"))
			for taught_id in Lessons.ids():
				if Lessons.line_of(taught_id) == line:
					_note_opened("card", Lessons.card_path(taught_id), Lessons.card_name(taught_id), L.t("records.taught_text", { "line": MercTypes.line_name(line) }), L.t("records.head.taught"), cause)
	save_records()
	return entries



static func lottery_seed() -> int:
	_ensure_loaded()
	if int(data.get("lottery_seed", 0)) == 0:
		data["lottery_seed"] = randi_range(1, 2000000000)
	return int(data["lottery_seed"])




static func settle_wager(target: String, bonus: float, reached: int) -> void:
	if target == "" or reached >= Wager.rank(target) or bonus > 0.0:
		data["wager_revenge"] = 0
	else:
		data["wager_revenge"] = Wager.rank(target)





static func note_hint(bit: String) -> void:
	_ensure_loaded()
	if not data.has("hint_bits") or not (data["hint_bits"] is Array):
		data["hint_bits"] = []
	if bit not in data["hint_bits"]:
		data["hint_bits"].append(bit)



static func hint_open(bit: String) -> bool:
	_ensure_loaded()
	if all_open() or bit in data.get("hint_bits", []):
		return true
	match bit:

		"glick", "grick":
			return "grick" in data.get("hint_bits", []) or "glick" in data.get("hint_bits", []) or int(notable_counts("glick").get("met", 0)) > 0

		"grave":
			return data.get("quests", {}).has(Quests.GRAVE)
		"van":
			return not data.get("van_origins", []).is_empty() or data.get("history", []).any(func(one): return one is Dictionary and one.get("beat_mid", false))
		"serpent":
			return serpent_open()
		"cleared":
			return int(data.get("clears", 0)) > 0

		"met_dragon":
			return int(data.get("calamity_clears", {}).get("dragon", 0)) > 0 or data.get("history", []).any(func(one): return one is Dictionary and one.get("calamity", "") == "dragon")

		"curse":
			return false
		"cult":
			return EnemyTypes.TYPES.keys().any(func(id): return EnemyTypes.TYPES[id].get("faction", "") == "cult" and knows_enemy(id))
		"calamity_green_tide", "calamity_dead_march":
			return int(data.get("calamity_clears", {}).get(bit.trim_prefix("calamity_"), 0)) > 0
	return false






const CURSES_FOR_BLADE:= 1
const HIDDEN_HINTS:= {
	"greenskin": ["records.hidden_hints.greenskin.0", [["calamity_green_tide", "records.hidden_hints.greenskin.1.0.1"], ["glick", "records.hidden_hints.greenskin.1.1.1"], ["van", "records.hidden_hints.greenskin.1.2.1"]]],
	"deserters": ["records.hidden_hints.deserters.0", [["serpent", "records.hidden_hints.deserters.1.0.1"], ["serpent", "records.hidden_hints.deserters.1.1.1"]]],

	"dead_band": ["records.hidden_hints.dead_band.0", [["grave", "records.hidden_hints.dead_band.1.0.1"]]],

	"heretics": ["records.hidden_hints.heretics.0", [["cult", "records.hidden_hints.heretics.1.0.1"], ["van", "records.hidden_hints.heretics.1.1.1"]]],

	"egg_bearers": ["records.hidden_hints.egg_bearers.0", [["met_dragon", "records.hidden_hints.egg_bearers.1.0.1"]]],

	"cursed_blade": ["records.hidden_hints.cursed_blade.0", [["curse", "records.hidden_hints.cursed_blade.1.0.1"]]],
}


static func hidden_hint(id: String) -> String:
	if not HIDDEN_HINTS.has(id):
		return ""
	if id == "deserters" and not hint_open("serpent"):
		return L.t("records.unknown")
	var parts:= {}
	for part in HIDDEN_HINTS[id][1]:
		parts["p%d" % parts.size()] = L.t(part[1]) if hint_open(part[0]) else L.t("records.unknown")
	return L.t(HIDDEN_HINTS[id][0], parts)



static func _check_hidden(summary: Dictionary) -> PackedStringArray:
	var notices: PackedStringArray = []
	var facts: Dictionary = summary.get("hidden", {})
	var opened:= []
	if facts.get("van_with_grick", false) and int(data["calamity_clears"].get("green_tide", 0)) > 0:
		opened.append("greenskin")
	if facts.get("kingdom_won", false):
		opened.append("deserters")
	if facts.get("grave_done", false):
		note_hint("grave")
		opened.append("dead_band")
	if summary.get("beat_mid", false) and int(facts.get("cult_kills", 1)) == 0 and world() >= 4:
		opened.append("heretics")

	if int(data["calamity_clears"].get("dragon", 0)) > 0 or (summary.get("cleared", false) and summary.get("calamity", "") == "dragon"):
		opened.append("egg_bearers")

	if summary.get("cleared", false) and int(facts.get("curses", 0)) >= CURSES_FOR_BLADE:
		opened.append("cursed_blade")
	if not data.has("hidden_origins") or not (data["hidden_origins"] is Array):
		data["hidden_origins"] = []
	for id in opened:
		if id not in data["hidden_origins"]:
			data["hidden_origins"].append(id)
			notices.append(L.t("records.notice.hidden_origin", { "name": Origins.origin_name(id) }))
			reveal("origin", id, Origins.origin_name(id), Origins.origin_text(id), L.t("records.head.new_origin"), L.t("records.cause.hidden"))
	return notices




static func vows_open() -> bool:
	_ensure_loaded()
	if all_open() or int(data.get("clears", 0)) > 0 or not data.get("grid", {}).is_empty():
		return true
	for summary in data.get("history", []):
		if summary is Dictionary and summary.get("cleared", false):
			return true
	return false



static func _unlock_relic() -> String:
	var locked:= []
	for id in Equipment.ITEMS:

		if Equipment.unlockable_relic(id) and id not in data["unlocked_relics"]:
			locked.append(id)
	if locked.is_empty():
		return ""

	var early: Array = locked.filter(func(id): return not Equipment.ITEMS[id].get("late", false))
	if not early.is_empty():
		locked = early
	var relic: String = locked.pick_random()
	data["unlocked_relics"].append(relic)
	return relic



static func unlocked_relics() -> Array:
	_ensure_loaded()

	var lined: Array = Equipment.ITEMS.keys().filter(func(id): return Equipment.ITEMS[id]["quality"] == Equipment.RELIC and (Equipment.line_of(id) != "" and not Equipment.line_closed(id) or Equipment.ITEMS[id].get("always_open", false)) and id not in data["unlocked_relics"])
	return data["unlocked_relics"] if lined.is_empty() else data["unlocked_relics"] + lined



static func unlocked_difficulty() -> int:
	_ensure_loaded()
	return data["unlocked_difficulty"]


# 最初から選べる難しさ（0 はこの手のゲームが初めての人、1 は経験者向け）
const FREE_DIFFICULTY:= 1


# 出発の画面で選べるいちばん上の難しさ（クリアで開いた段か、最初から選べる段の高いほう）
static func selectable_difficulty() -> int:
	return maxi(unlocked_difficulty(), FREE_DIFFICULTY)



static func unlock_everything() -> void:
	_ensure_loaded()
	data["unlocked_difficulty"] = MAX_DIFFICULTY
	data["world"] = WORLD_STEPS.size() - 1

	data["reveal_bosses"] = true

	data["unlock_all"] = true
	data["origin_unlocks"] = Origins.ORIGINS.keys()
	for id in Equipment.ITEMS:
		if Equipment.unlockable_relic(id) and id not in data["unlocked_relics"]:
			data["unlocked_relics"].append(id)
	save_records()










static var unlock_override:= false

const FAME_POINTS:= { "square": 1, "elite": 3, "van": 10, "mid": 20, "final": 40, "named": 5 }
const FAME_DIFFICULTY_PERCENT:= 10

const FAME_FIRST:= 30
const FAME_STEP:= 5

const FAME_UNLOCKS:= [
	{ "supply": "shield_rack" }, { "crown": "nimble" }, { "supply": "spear_rack" }, { "crown": "cunning" },
	{ "supply": "quiver_bundle" }, { "crown": "sundering" }, { "supply": "key_ring" }, { "crown": "sweeping" },
	{ "supply": "haggle_scale" }, { "crown": "flurry" }, { "supply": "iron_wedge" }, { "crown": "vanguard" },
	{ "supply": "mail_scraps" }, { "crown": "unyielding" }, { "supply": "pike_bundle" }, { "crown": "giant" },
	{ "supply": "shadow_cloak" }, { "supply": "spare_horse" }, { "supply": "field_hospital" }, { "supply": "unbeaten_shield" },
]

const MEDAL_SUPPLIES:= {
	"first_blood": "scout_dog", "hunt_bandit": "loot_sack", "hunt_beast": "abatis", "hunt_greenskin": "battering_ram",
	"hunt_undead": "funeral_bell", "plunder": "fitting_kit", "clean_sweep": "repeater_plan", "tireless": "tireless_donkey",
	"by_a_thread": "surgeon_saw", "chosen_few": "last_stand_banner", "from_the_ranks": "veteran_pot", "make_a_name": "crown_taker",
	"lay_to_rest": "keepsake_box",
}


const PATH_CARDS_SHOWN:= 8



static func path_cards_start(path_id: String) -> int:
	return maxi(0, PATH_CARDS_SHOWN - Paths.always_open_of(path_id).size())

static var last_fame:= {}



static func all_open() -> bool:
	_ensure_loaded()
	return unlock_override or data.get("unlock_all", false)



static func fame() -> int:
	_ensure_loaded()
	return data.get("fame", 0)



static func fame_levels() -> int:
	return FAME_UNLOCKS.size()



static func fame_cost(level: int) -> int:
	return FAME_FIRST + FAME_STEP * (level - 1)



static func fame_level(points: int = -1) -> int:
	var left: int = fame() if points < 0 else points
	var level:= 0
	while level < fame_levels() and left >= fame_cost(level + 1):
		level += 1
		left -= fame_cost(level)
	return level



static func fame_progress(points: int = -1) -> Array:
	var left: int = fame() if points < 0 else points
	var level:= fame_level(left)
	if level >= fame_levels():
		return [0, 0]
	for done in range(1, level + 1):
		left -= fame_cost(done)
	return [left, fame_cost(level + 1)]




static func fame_unlock_text(level: int) -> String:
	if level < 1 or level > fame_levels():
		return ""
	var entry: Dictionary = FAME_UNLOCKS[level - 1]
	if entry.has("supply"):
		return L.t("records.fame_unlock.supply", { "name": Supplies.supply_name(entry["supply"]), "text": Supplies.text_of(entry["supply"]) })
	return L.t("records.fame_unlock.crown", { "name": Crowns.crown_name(entry["crown"]), "text": Crowns.describe(entry["crown"], 3) })





const NEW_LINES:= ["ならず者", "工兵"]

const OLD_LINE_FAME:= { "ならず者": 6, "工兵": 10 }

const LINE_LOCK_TEXT:= "records.line_lock_text"





static func line_open(line: String) -> bool:
	if line not in NEW_LINES or all_open():
		return true
	_ensure_loaded()
	if serpent_open() or line in data.get("fame_lines", []):
		return true

	for bought in data.get("bought_origins", []):
		if Origins.line_of(String(bought)) == line:
			return true

	if line == "ならず者" and data.get("final_reached", false):
		return true
	return calamity_total_cleared() >= int(LINE_CLEARS.get(line, CALAMITY_MEDALS.size()))



static func line_lock_text(line: String) -> String:
	return "" if line_open(line) else line_how(line)



static func line_how(line: String) -> String:
	return L.t(LINE_LOCK_TEXTS.get(line, LINE_LOCK_TEXT))



const LINE_CLEARS:= { "ならず者": 1, "工兵": 2 }

const LINE_LOCK_TEXTS:= { "ならず者": "records.line_lock.one", "工兵": "records.line_lock.two" }
const LINE_CAUSES:= { "ならず者": "records.cause.line_one", "工兵": "records.cause.line_two" }



static func calamity_total_cleared() -> int:
	_ensure_loaded()
	var total:= 0
	for id in data.get("calamity_clears", {}):
		total += int(data["calamity_clears"][id])
	return total



static func note_final_reached() -> void:
	_ensure_loaded()
	if data.get("final_reached", false):
		return
	data["final_reached"] = true
	save_records()



static func _line_announced(line: String) -> bool:
	for list_key in ["opened_log", "opened_before"]:
		for one in data.get(list_key, []):
			if one is Dictionary and one.get("kind", "") == "line" and one.get("id", "") == line:
				return true
	return false



static func calamity_kinds_cleared() -> int:
	_ensure_loaded()
	var clears: Dictionary = data.get("calamity_clears", {})
	return CALAMITY_MEDALS.keys().filter(func(id): return int(clears.get(id, 0)) > 0).size()



static func line_cause(line: String) -> String:
	return L.t(LINE_CAUSES.get(line, "records.cause.four"))



static func line_unlock_text(line: String) -> String:
	var jobs: Array = MercTypes.LINES.get(line, [])
	var names: PackedStringArray = []
	for job_id in jobs.slice(0, 2):
		names.append(MercTypes.job_name(job_id))
	return L.t("records.line_unlock", { "names": L.t("records.sep.dot").join(names) })



static func _fame_level_of(kind: String, id: String) -> int:
	for i in FAME_UNLOCKS.size():
		if FAME_UNLOCKS[i].get(kind, "") == id:
			return i + 1
	return 0



static func medal_for_supply(id: String) -> String:
	for medal in MEDAL_SUPPLIES:
		if MEDAL_SUPPLIES[medal] == id:
			return medal
	return ""



static func supply_open(id: String) -> bool:

	if Supplies.line_of(id) != "":
		return line_open(Supplies.line_of(id))
	if all_open():
		return true

	if Supplies.SUPPLIES.get(id, {}).get("rarity", "") in [Supplies.OLD, Supplies.BARROW]:
		return true
	var level:= _fame_level_of("supply", id)
	if level > 0:
		return fame_level() >= level
	var medal:= medal_for_supply(id)
	return medal == "" or has_medal(medal)



static func crown_open(id: String) -> bool:
	if all_open():
		return true
	var level:= _fame_level_of("crown", id)
	return level == 0 or fame_level() >= level



static func supply_lock_text(id: String) -> String:
	if supply_open(id):
		return ""
	if Supplies.line_of(id) != "":
		return line_how(Supplies.line_of(id))
	var level:= _fame_level_of("supply", id)
	return L.t("records.lock.fame", { "level": level }) if level > 0 else L.t("records.lock.medal", { "name": medal_name(medal_for_supply(id)) })


static func crown_lock_text(id: String) -> String:
	return "" if crown_open(id) else L.t("records.lock.fame", { "level": _fame_level_of("crown", id) })



static func path_raised_count(path_id: String) -> int:
	var mark:= path_mark(path_id)
	return maxi(mark.get("raised_count", 0), 1 if mark.get("raised", false) else 0)



static func path_cards_open(path_id: String) -> int:
	return 99 if all_open() else path_cards_start(path_id) + path_raised_count(path_id)



static func fame_parts(summary: Dictionary) -> Array:
	var parts:= []
	if summary.get("squares", 0) > 0:
		parts.append([L.t("records.fame.squares", { "count": summary["squares"] }), summary["squares"] * FAME_POINTS["square"]])
	if summary.get("elites", 0) > 0:
		parts.append([L.t("records.fame.elites", { "count": summary["elites"] }), summary["elites"] * FAME_POINTS["elite"]])

	if summary.get("gear_fame", 0) > 0:
		parts.append([L.t("records.fame.storyteller_bow"), summary["gear_fame"]])

	if summary.get("mercy_fame", 0) > 0:
		parts.append([L.t("records.fame.spared", { "count": summary.get("spared", 0) }), summary["mercy_fame"]])

	if summary.get("quest_fame", 0) > 0:
		parts.append([L.t("records.fame.duel"), summary["quest_fame"]])
	if summary.get("beat_mid", false):
		parts.append([L.t("records.fame.vanguard"), FAME_POINTS["van"]])
	if summary.get("beat_second", false):
		parts.append([L.t("records.fame.warlord"), FAME_POINTS["mid"]])
	if summary.get("cleared", false):
		parts.append([L.t("records.fame.final"), FAME_POINTS["final"]])
	var total:= 0
	for part in parts:
		total += part[1]
	var bonus: int = (total * summary.get("difficulty", 0) * FAME_DIFFICULTY_PERCENT + 50) / 100
	if bonus > 0:
		parts.append([L.t("records.fame.difficulty", { "level": summary["difficulty"] }), bonus])

	var origin_percent: int = Origins.stat(String(summary.get("origin", "")), "clear_fame_percent")
	if summary.get("cleared", false) and origin_percent > 0:
		var origin_bonus: int = (total * origin_percent + 50) / 100
		if origin_bonus > 0:
			parts.append([L.t("r474.fame.lottery_clear", { "percent": origin_percent }), origin_bonus])
	parts.append_array(_named_fame(summary.get("named", [])))
	parts.append_array(vow_fame_parts(summary, parts))


	var bet:= String(summary.get("fame_bet", ""))
	if Wager.rank(bet) > 0:
		var named_points: int = Array(summary.get("named", [])).size() * FAME_POINTS["named"]
		parts.append(Wager.part(bet, float(summary.get("fame_bet_bonus", 0.0)), Wager.reached_of(summary), Wager.base_of(parts, named_points)))
	return parts



static func vow_fame_parts(summary: Dictionary, parts: Array) -> Array:
	var total:= 0
	for part in parts:
		total += part[1]
	var vows: Array = summary.get("vows", [])
	var helps: Array = summary.get("helps", [])
	var result:= []
	var vow_count: int = vows.filter(func(id): return Vows.VOWS.has(id)).size()
	var help_count: int = helps.filter(func(id): return Vows.HELPS.has(id)).size()
	if vow_count > 0:
		result.append([L.t("records.fame.vows", { "count": vow_count, "percent": int(Vows.FAME_PER_VOW * vow_count) }), (total * Vows.FAME_PER_VOW * vow_count + 50) / 100])
	if help_count > 0:
		var cut: int = (total * Vows.FAME_PER_HELP * help_count + 50) / 100
		var gained: int = total + (result[0][1] if not result.is_empty() else 0)
		result.append([L.t("records.fame.helps", { "count": help_count, "percent": int(Vows.FAME_PER_HELP * help_count) }), -mini(cut, gained)])
	return result




static func _named_fame(named: Array) -> Array:
	if named.is_empty():
		return []
	return [[L.t("records.fame.epithets", { "list": L.t("records.sep.list").join(PackedStringArray(named)) }), named.size() * FAME_POINTS["named"]]]



static func add_fame(parts: Array) -> PackedStringArray:
	_ensure_loaded()
	var total:= 0
	for part in parts:
		total += part[1]
	var before: int = fame()
	var level_before:= fame_level(before)

	var after: int = before + total

	var capped: bool = after > Renown.CAP
	if capped:
		after = maxi(before, Renown.CAP)
	data["fame"] = after
	total = after - before
	var level_after:= fame_level()
	var unlocked: PackedStringArray = []
	for level in range(level_before + 1, level_after + 1):
		unlocked.append(fame_unlock_text(level))
		if level >= 1 and level <= FAME_UNLOCKS.size():
			var entry: Dictionary = FAME_UNLOCKS[level - 1]
			if entry.has("supply"):
				reveal("supply", entry["supply"], Supplies.supply_name(entry["supply"]), Supplies.text_of(entry["supply"]), L.t("records.head.new_circulation"), L.t("records.cause.fame", { "level": level }))
			else:
				reveal("crown", entry["crown"], Crowns.crown_name(entry["crown"]), Crowns.describe(entry["crown"], 3), L.t("records.head.new_crown"), L.t("records.cause.fame", { "level": level }))

	var renown_new:= Renown.rose(before, after) if Renown.points_override < 0 else ""
	if renown_new != "":
		reveal("renown", renown_new, Renown.heading(renown_new), L.t("records.renown_text", { "heading": Renown.heading(renown_new) }),
			L.t("records.head.renown"), L.t("records.cause.renown", { "fame": int(Renown.RANKS[Renown.rank_index(after)]["min"]) }))

		for origin_id in Origins.ORIGINS:
			if Origins.fame_need(origin_id) > before and Origins.fame_need(origin_id) <= after:
				reveal("origin", origin_id, Origins.origin_name(origin_id), Origins.origin_text(origin_id), L.t("records.head.new_origin"),
					L.t("records.cause.renown", { "fame": Origins.fame_need(origin_id) }))
	last_fame = { "parts": parts, "total": total, "before": before, "after": after,
		"level_before": level_before, "level_after": level_after, "unlocked": unlocked, "capped": capped,
		"renown_before": Renown.rank_id(before), "renown_after": Renown.rank_id(after), "renown_new": renown_new }
	var notices: PackedStringArray = []
	for line in unlocked:
		notices.append(L.t("records.notice.fame", { "what": line }))
	return notices



static func unlock_lines() -> PackedStringArray:
	_ensure_loaded()
	var lines: PackedStringArray = []
	lines.append(L.t("records.unlocks.world", { "world": world(), "last": WORLD_STEPS.size() - 1 }))
	lines.append(L.t("records.unlocks.relics", { "have": data["unlocked_relics"].filter(func(id): return Equipment.ITEMS.has(id) and Equipment.unlockable_relic(id)).size(), "all": Equipment.ITEMS.keys().filter(func(id): return Equipment.unlockable_relic(id)).size() }))
	lines.append(L.t("records.unlocks.difficulty", { "level": unlocked_difficulty() }))
	var progress_now:= fame_progress()
	lines.append("")
	lines.append(L.t("records.unlocks.fame", { "level": fame_level(), "levels": fame_levels() }))
	if fame_level() < fame_levels():
		lines.append(L.t("records.unlocks.fame_next", { "left": progress_now[1] - progress_now[0], "what": fame_unlock_text(fame_level() + 1) }))
	for level in range(1, fame_levels() + 1):
		lines.append(L.t("records.unlocks.fame_level", { "mark": "○" if fame_level() >= level or all_open() else L.t("records.mark.locked"), "level": level, "what": fame_unlock_text(level).split(":")[0] }))
	lines.append("")

	lines.append(L.t("records.unlocks.lines_head"))
	for line in NEW_LINES:
		lines.append(L.t("records.unlocks.line_how", { "mark": "○" if line_open(line) else L.t("records.mark.locked"), "line": MercTypes.line_name(line), "how": line_how(line) }))
	lines.append("")
	lines.append(L.t("records.unlocks.medal_supplies"))
	for medal in MEDAL_SUPPLIES:
		lines.append(L.t("records.unlocks.medal_supply", { "mark": "○" if has_medal(medal) or all_open() else L.t("records.mark.locked"), "medal": medal_name(medal), "text": medal_text(medal), "supply": Supplies.supply_name(MEDAL_SUPPLIES[medal]) }))
	lines.append("")
	lines.append(L.t("records.unlocks.path_cards", { "count": PATH_CARDS_SHOWN }))
	for path_id in Paths.PATHS:
		if Paths.is_special(path_id):
			continue
		var all_cards: int = Paths.PATHS[path_id]["cards"].size()
		lines.append(L.t("records.unlocks.path_card", { "path": Paths.path_name(path_id), "have": Paths.open_cards(path_id).size(), "all": all_cards }))
	return lines







static func next_goals(summary: Dictionary) -> PackedStringArray:
	_ensure_loaded()
	var goals: PackedStringArray = []

	var closest:= ""
	var closest_ratio:= 0.7
	for id in MEDALS:
		var now:= progress(id)
		if id in data["medals"] or now.is_empty():
			continue
		var ratio: float = float(now[0]) / now[1]
		if ratio >= closest_ratio and ratio < 1.0:
			closest = id
			closest_ratio = ratio
	if closest != "":
		goals.append(L.t("records.goal.medal_close", { "name": medal_name(closest), "text": medal_text(closest), "now": progress(closest)[0], "need": progress(closest)[1] }))

	if not all_open():
		if fame_level() < fame_levels():
			var fame_now:= fame_progress()
			goals.append(L.t("records.goal.fame", { "left": fame_now[1] - fame_now[0], "what": fame_unlock_text(fame_level() + 1).split(":")[0] }))
		for medal in MEDAL_SUPPLIES:
			if not has_medal(medal):
				goals.append(L.t("records.goal.medal_supply", { "name": medal_name(medal), "text": medal_text(medal), "supply": Supplies.supply_name(MEDAL_SUPPLIES[medal]) }))
				break

	if data["world"] < WORLD_STEPS.size() - 1:
		goals.append(L.t("records.goal.world", { "count": (WORLD_STEPS.size() - 1 - data["world"]) }))
	elif selectable_difficulty() < MAX_DIFFICULTY:
		goals.append(L.t("records.goal.difficulty", { "level": selectable_difficulty(), "next": selectable_difficulty() + 1 }))

	var open_now:= open_calamities()
	for calamity in open_now:
		if not data["grid"].has(grid_key(summary["origin"], calamity)):
			goals.append(L.t("records.goal.grid", { "origin": Origins.origin_name(summary["origin"]), "calamity": Calamities.calamity_name(calamity) }))
			break

	for path_id in Paths.PATHS:

		if Paths.is_special(path_id):
			continue
		if not path_mark(path_id)["raised"]:
			goals.append(L.t("records.goal.path", { "path": Paths.path_name(path_id) }))
			break

	var unknown:= 0
	for faction in open_factions():
		unknown += EnemyTypes.faction_pool(faction).filter(func(id): return not knows_enemy(id)).size()
	if unknown > 0:
		goals.append(L.t("records.goal.codex", { "count": unknown, "percent": codex_percent() }))
	return goals.slice(0, 3)







static func _grave_of(entry: Dictionary) -> Dictionary:
	return { "name": entry["name"], "job": entry["job"], "tier": entry["tier"],
		"type_id": entry["type_id"], "line": entry.get("line", ""), "look": entry.get("look", 0), "technique": String(entry.get("technique", "")),
		"notable": String(entry.get("notable", "")), "blade": bool(entry.get("blade", false)), "epithet": String(entry.get("epithet", "")),
		"land": String(entry.get("land", "")), "day": int(entry.get("day", 0)), "killer": String(entry.get("killer", "")) }



static func unseen_of(kinds: Array) -> int:
	_ensure_loaded()
	return Array(data.get("opened_log", [])).filter(func(one): return one is Dictionary and not one.get("seen", false) and one.get("kind", "") in kinds).size()



static func mark_seen_of(kinds: Array) -> void:
	if unseen_of(kinds) == 0:
		return
	for one in data["opened_log"]:
		if one is Dictionary and one.get("kind", "") in kinds:
			one["seen"] = true
	save_records()


static func pick_grave(tier: int, skip: Array = []) -> Dictionary:
	_ensure_loaded()
	var best:= {}
	for grave in data["graves"]:
		if grave in skip or not MercTypes.TYPES.has(grave.get("type_id", "")):
			continue
		if best.is_empty() or absi(grave["tier"] - tier) < absi(best["tier"] - tier):
			best = grave
	return best



static func note_retreat() -> PackedStringArray:
	_ensure_loaded()
	return PackedStringArray()



static func note_capture() -> PackedStringArray:
	_ensure_loaded()
	data["captured"] = int(data.get("captured", 0)) + 1
	var notices: PackedStringArray = []
	if Run.captures >= Surrender.MEDAL_CAPTURES:
		notices = _award(["captor"])
	save_records()
	return notices



static func note_bounty(bounty_name: String) -> PackedStringArray:
	_ensure_loaded()
	data["bounties"] = int(data.get("bounties", 0)) + 1
	var names: Array = data.get("bounty_names", [])
	names.push_front(bounty_name)
	data["bounty_names"] = names.slice(0, BOUNTY_NAMES_KEPT)
	var notices:= _award(_counted())
	save_records()
	return notices



const BOUNTY_NAMES_KEPT:= 40



static func note_quest(kind: String, done: bool) -> void:
	_ensure_loaded()
	var counts: Dictionary = data.get("quests", {})
	var pair: Array = counts.get(kind, [0, 0])
	pair[1 if done else 0] = int(pair[1 if done else 0]) + 1
	counts[kind] = pair
	data["quests"] = counts
	save_records()



static func note_duel_streak(wins: int) -> void:
	_ensure_loaded()
	data["duel_best"] = maxi(int(data.get("duel_best", 0)), wins)
	save_records()



static func rest_grave(grave: Dictionary) -> PackedStringArray:
	_ensure_loaded()
	for i in data["graves"].size():
		if data["graves"][i].get("name", "") == grave.get("name", "") and data["graves"][i].get("type_id", "") == grave.get("type_id", ""):
			data["graves"].remove_at(i)
			break
	data["rested"] += 1
	var notices:= _award(_counted())
	save_records()
	return notices




static func old_friends() -> Array:
	return guard_entries().filter(func(entry): return not entry.get("away", false))





static func guard_entries() -> Array:
	_ensure_loaded()
	_ensure_guard_ids()
	return data.get("old_guard", []).filter(func(entry):
		return entry is Dictionary and entry.get("pack", {}) is Dictionary and MercTypes.TYPES.has(entry["pack"].get("type_id", "")) \
		and entry["pack"].get("notable", "") == "")



static func hearth_entries() -> Array:
	return old_friends()



static func guard_away_count() -> int:
	return guard_entries().filter(func(entry): return entry.get("away", false)).size()



static func guard_entry(gid: String) -> Dictionary:
	var at:= _guard_at(gid)
	return data["old_guard"][at] if at >= 0 else {}



static func set_guard_away(gid: String, away: bool) -> void:
	var at:= _guard_at(gid)
	if at < 0:
		return
	if away:
		data["old_guard"][at]["away"] = true
	else:
		data["old_guard"][at].erase("away")
	save_records()



static func clear_guard_away() -> void:
	_ensure_loaded()
	for one in data.get("old_guard", []):
		if one is Dictionary:
			one.erase("away")



static func note_guard_treated(gid: String) -> void:
	var at:= _guard_at(gid)
	if at >= 0 and not data["old_guard"][at].get("treated", false):
		data["old_guard"][at]["treated"] = true
		save_records()


static func _guard_at(gid: String) -> int:
	_ensure_loaded()
	if gid == "":
		return -1
	_ensure_guard_ids()
	var list: Array = data["old_guard"]
	for i in list.size():
		if list[i] is Dictionary and String(list[i].get("gid", "")) == gid:
			return i
	return -1



static func _ensure_guard_ids() -> void:
	if not (data.get("old_guard") is Array):
		data["old_guard"] = []
	for one in data["old_guard"]:
		if one is Dictionary and String(one.get("gid", "")) == "":
			data["guard_seq"] = int(data.get("guard_seq", 0)) + 1
			one["gid"] = "g%d" % int(data["guard_seq"])




static func _return_to_hearth(kept: Dictionary, summary: Dictionary) -> void:
	var run:= { "origin": summary["origin"], "calamity": summary["calamity"], "cleared": summary["cleared"] }
	Hearth.add_end(kept, String(summary["calamity"]), bool(summary["cleared"]), int(data["runs"]), String(summary.get("end_land", Hearth.place())))
	var mark = kept.get("old_guard", {})
	var at:= -1
	if mark is Dictionary and not mark.is_empty():
		at = _guard_at(String(mark.get("gid", "")))
		if at < 0 and String(mark.get("gid", "")) == "":
			var list: Array = data["old_guard"]
			for i in list.size():
				if list[i] is Dictionary and list[i].get("pack", {}) is Dictionary and String(list[i]["pack"].get("name", "")) == String(kept.get("name", "")) \
		and String(list[i].get("origin", "")) == String(mark.get("origin", "")):
					at = i
					break
	var fresh:= { "pack": kept, "origin": summary["origin"], "calamity": summary["calamity"], "cleared": summary["cleared"], "run_no": int(data["runs"]) }
	if at >= 0:
		var old: Dictionary = data["old_guard"][at]
		data["old_guard"].remove_at(at)
		fresh["gid"] = String(old.get("gid", ""))
		fresh["runs"] = Hearth.runs_of(old).duplicate(true) + [run]
		fresh["survived"] = Hearth.survived_of(old) + int(kept.get("battles_survived", 0))
		if old.get("treated", false):
			fresh["treated"] = true
	else:
		data["guard_seq"] = int(data.get("guard_seq", 0)) + 1
		fresh["gid"] = "g%d" % int(data["guard_seq"])
		fresh["runs"] = [run]
		fresh["survived"] = int(kept.get("battles_survived", 0))

	fresh["farewell"] = Hearth.farewell_line(fresh, bool(summary["cleared"]))
	farewell_gids.append(String(fresh["gid"]))
	data["old_guard"].push_front(fresh)






static var farewell_gids: Array = []



static func farewell_entries() -> Array:
	var list: Array = []
	for gid in farewell_gids:
		var entry:= guard_entry(String(gid))
		if not entry.is_empty():
			list.append(entry)
	return list



static func take_farewells() -> Array:
	var list:= farewell_entries()
	farewell_gids = []
	return list



static func hold_farewells() -> void:
	for gid in farewell_gids:
		if String(gid) not in Run.farewell_gids:
			Run.farewell_gids.append(String(gid))
	farewell_gids = []



static func resume_farewells(names: Array) -> void:
	farewell_gids = []
	for gid in Run.farewell_gids:
		var entry:= guard_entry(String(gid))
		if not entry.is_empty() and String(entry.get("pack", {}).get("name", "")) in names:
			farewell_gids.append(String(gid))
	Run.farewell_gids = []





static func notable_data() -> Dictionary:
	_ensure_loaded()
	if not (data.get("notables") is Dictionary):
		data["notables"] = {}
	var notes: Dictionary = data["notables"]
	if not (notes.get("seen") is Dictionary):
		notes["seen"] = {}
	if not (notes.get("down") is Array):
		notes["down"] = []
	if not (notes.get("foundling") is Dictionary):
		notes["foundling"] = {}
	return notes



static func notable_counts(id: String) -> Dictionary:
	var counts: Dictionary = notable_data()["seen"].get(id, {})
	return { "met": int(counts.get("met", 0)), "hired": int(counts.get("hired", 0)), "fallen": int(counts.get("fallen", 0)) }



static func notable_known(id: String) -> bool:
	return notable_counts(id)["met"] > 0




static func note_notable(id: String, what: String) -> void:
	if not Notables.has(id):
		return
	var notes:= notable_data()
	var counts:= notable_counts(id)
	counts[what] = counts.get(what, 0) + 1

	if what != "met":
		counts["met"] = maxi(counts["met"], 1)
	notes["seen"][id] = counts
	if what == "fallen" and id not in notes["down"]:
		notes["down"].append(id)
	save_records()



static func foe_counts(id: String) -> Dictionary:
	var notes:= notable_data()
	var foes: Dictionary = notes.get("foes", {}) if notes.get("foes") is Dictionary else {}
	var counts: Dictionary = foes.get(id, {}) if foes.get(id) is Dictionary else {}
	return { "met": int(counts.get("met", 0)), "beaten": int(counts.get("beaten", 0)), "spared": int(counts.get("spared", 0)) }



static func note_foe(id: String, what: String) -> void:
	var notes:= notable_data()
	if not (notes.get("foes") is Dictionary):
		notes["foes"] = {}
	var counts:= foe_counts(id)
	counts[what] = int(counts.get(what, 0)) + 1
	counts["met"] = maxi(int(counts["met"]), 1)
	notes["foes"][id] = counts
	save_records()



static func notable_down(id: String) -> bool:
	return id in notable_data()["down"]



static func notables_return(skip: Array = []) -> PackedStringArray:
	var notes:= notable_data()
	var back: PackedStringArray = []
	for id in notes["down"].duplicate():
		if id not in skip:
			notes["down"].erase(id)
			back.append(Notables.full_name(id))
	if back.is_empty():
		return PackedStringArray()
	return PackedStringArray([L.t("records.notables_back", { "names": L.t("records.sep.list").join(back) })])








static func rumors_heard() -> Array:
	_ensure_loaded()
	if not (data.get("rumors") is Array):
		data["rumors"] = []
	return data["rumors"]



static func band_rumors() -> Array:
	_ensure_loaded()
	if not (data.get("band_rumors") is Array):
		data["band_rumors"] = []
	return data["band_rumors"]



static func note_rumor(text: String, band: bool = false) -> void:
	if text == "":
		return
	var list: Array = band_rumors() if band else rumors_heard()
	if text in list:
		return
	if band:
		list.push_front(text)
		if list.size() > Rumors.BAND_KEPT:
			list.resize(Rumors.BAND_KEPT)
	else:
		list.append(text)
	save_records()



static func note_foundling(merc_name: String, line: String) -> void:
	notable_data()["foundling"] = { "name": merc_name, "line": line }
	save_records()
