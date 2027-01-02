class_name Origins
extends RefCounted





















const DEFAULT:= "survivors"

const ORIGINS:= {
	"survivors": {
		"name": "origin.survivors.name", "text": "origin.survivors.text",

		"party": ["peasant", "watchman", "hunter"], "gold": 30, "max_party": 5, "start_party": 3, "rule": "origin.survivors.rule",
	},
	"militia": {


		"name": "origin.militia.name", "text": "origin.militia.text",
		"party": ["peasant", "watchman", "watchman", "hunter"], "gold": 10, "max_party": 6, "start_party": 4,
		"rule": "origin.militia.rule", "wage_cut": 50, "tier_cap": 4, "tier_cap_spare": 1,

		"shoulder": 2,
	},
	"old_pair": {
		"name": "origin.old_pair.name", "text": "origin.old_pair.text",

		"party": ["shieldbearer", "militia"], "gold": 0, "max_party": 4, "rule": "",

		"retired": true,
	},
	"archers": {
		"name": "origin.archers.name", "text": "origin.archers.text",
		"party": ["peasant", "hunter", "hunter"], "gold": 30, "max_party": 5, "start_party": 3,
		"rule": "origin.archers.rule", "bow_hire_percent": 50,

		"volley_cards": 3, "volley_per_star": 2,
	},
	"lone_wolf": {

		"name": "origin.lone_wolf.name", "text": "origin.lone_wolf.text",
		"party": ["footman"], "gold": 30, "max_party": 3,

		"rule": "origin.lone_wolf.rule",
		"gear": { 0: ["lone_blade", "lone_gear"] }, "keystone": 0,
	},



	"thieves": {
		"name": "origin.thieves.name", "text": "origin.thieves.text", "line": "ならず者",

		"party": ["watchman", "rg_vagrant", "rg_vagrant"], "gold": 50, "max_party": 5, "start_party": 3,
		"rule": "origin.thieves.rule", "pilfer": 1,
	},
	"miners": {
		"name": "origin.miners.name", "text": "origin.miners.text", "line": "工兵",

		"party": ["peasant", "en_laborer", "en_sapper"], "gold": 0, "max_party": 5, "start_party": 3,
		"rule": "origin.miners.rule", "start_fence": 1, "repair_half": 1,
	},



	"hand_picked": {
		"name": "origin.hand_picked.name", "text": "origin.hand_picked.text",
		"party": ["peasant", "watchman", "hunter"], "gold": 30, "max_party": 5, "start_party": 3,
		"rule": "origin.hand_picked.rule", "pick": true, "open_start": true,
	},


	"lottery": {
		"name": "origin.lottery.name", "text": "origin.lottery.text",
		"party": ["peasant", "watchman", "hunter"], "gold": 60, "max_party": 5, "start_party": 3,
		"rule": "origin.lottery.rule", "lottery": true, "open_start": true,

		"clear_fame_percent": 20,
	},


	"named_band": {
		"name": "origin.named_band.name", "text": "origin.named_band.text",
		"party": ["peasant", "watchman", "hunter"], "gold": 30, "max_party": 5,
		"rule": "origin.named_band.rule", "named_pick": true, "fame_need": 2500,
	},


	"greenskin": {
		"name": "origin.greenskin.name", "hidden": true, "text": "origin.greenskin.text",
		"party": ["peasant", "watchman", "hunter", "shieldbearer"], "kins": ["goblin", "goblin", "goblin", "orc"],
		"gold": 30, "max_party": 6, "no_growth": true,
		"rule": "origin.greenskin.rule",
		"tier_cap": 4, "tier_cap_kins": ["goblin"], "swarm_damage": 1, "wage_percent": 50, "recruit_kin": "greenskin", "notable_only": "glick", "buy_percent": 120,
		"trial": true,
	},
	"deserters": {
		"name": "origin.deserters.name", "hidden": true, "text": "origin.deserters.text",
		"party": ["footman", "spearman", "archer"], "kins": ["kingdom", "kingdom", "kingdom"], "gold": 30, "max_party": 5,
		"gear": { 0: ["plate"], 1: ["steel_spear"], 2: ["light_mail"] },
		"rule": "origin.deserters.rule",
		"swap_free": 1, "pursuers": 2, "wage_percent": 150, "trial": true,
	},
	"dead_band": {
		"name": "origin.dead_band.name", "hidden": true, "text": "origin.dead_band.text",


		"party": ["peasant", "watchman", "nc_necromancer"], "kins": ["skeleton", "skeleton", "necromancer"], "undead": true, "gold": 30, "max_party": 5,
		"keystone": 2,
		"rule": "origin.dead_band.rule",
		"raise_dead": 1, "living_hire_percent": 200, "trial": true,
	},
	"debtors": {
		"name": "origin.debtors.name", "hidden": true, "text": "origin.debtors.text",
		"party": ["shieldbearer", "militia", "ranger"], "gold": 250, "max_party": 5, "gear": { 0: ["tower_shield"], 1: ["steel_spear"] },
		"rule": "origin.debtors.rule",
		"loan": 300,

		"retired": true,
	},
	"heretics": {
		"name": "origin.heretics.name", "hidden": true, "text": "origin.heretics.text",
		"party": ["ranger", "peasant", "militia"], "kins": ["singer", "heretic", "heretic"], "gold": 30, "max_party": 5, "start_party": 3,
		"rule": "origin.heretics.rule",
		"lullaby": 1, "town_fewer": 2, "tavern_slots": 2, "cult_pass": 1, "trial": true,
	},


	"egg_bearers": {
		"name": "origin.egg_bearers.name", "hidden": true, "text": "origin.egg_bearers.text",
		"party": ["peasant", "watchman", "hunter"], "gold": 30, "max_party": 5,
		"rule": "origin.egg_bearers.rule", "trial": true,
	},

	"cursed_blade": {
		"name": "origin.cursed_blade.name", "hidden": true, "text": "origin.cursed_blade.text",
		"party": ["peasant", "watchman", "hunter"], "gold": 30, "max_party": 5,
		"gear": { 0: ["cb1_sword"] },
		"rule": "origin.cursed_blade.rule", "trial": true,
	},
}


const START_BACKGROUNDS:= {
	"survivors": ["farmer", "woodcutter", "hunter"],
	"militia": ["farmer", "woodcutter", "farmer", "shepherd"],
	"old_pair": ["deserter", "deserter"],
	"archers": ["farmer", "hunter", "hunter"],
	"lone_wolf": ["deserter"],
	"thieves": ["convict", "performer", "convict"],
	"miners": ["miner", "miner", "miner"],

	"hand_picked": ["woodcutter", "sailor", "courier"],

	"lottery": ["woodcutter", "sailor", "courier"],

	"named_band": ["woodcutter", "sailor", "courier"],
	"greenskin": ["convict", "convict", "performer", "woodcutter"],
	"deserters": ["deserter", "deserter", "deserter"],
	"dead_band": ["farmer", "hunter", "gravedigger"],
	"debtors": ["sailor", "peddler", "courier"],
	"heretics": ["performer", "farmer", "monk"],
	"egg_bearers": ["shepherd", "farmer", "hunter"],
	"cursed_blade": ["deserter", "farmer", "hunter"],
}

const PICK_JOBS:= ["peasant", "watchman", "hunter", "rg_vagrant", "en_laborer"]
const PICK_TRAITS:= { "盾": "big_boned", "槍": "tough", "弓": "sharp_eyed", "ならず者": "thrifty", "工兵": "learner" }
const PICK_COUNT:= 3

static var picks: Array = []

const LOAN_REPAY:= [100, 150, 200]

const HIDDEN_COLOR:= Color(0.75, 0.55, 1.0)






static var old_start:= false
const OLD_PARTIES:= { "survivors": ["shieldbearer", "watchman", "hunter"], "old_pair": ["footman", "spearman"] }



static var named_picks: Array = []

const NAMED_SKIP:= ["anselm", "abel"]



static func is_lottery(origin: String) -> bool:
	return ORIGINS.get(origin, {}).get("lottery", false)



static func is_named_pick(origin: String) -> bool:
	return ORIGINS.get(origin, {}).get("named_pick", false)



static func fame_need(origin: String) -> int:
	return int(ORIGINS.get(origin, {}).get("fame_need", 0))



static func lottery_jobs(lottery_seed: int) -> Array:
	var pool:= pickable_jobs()
	var rng:= RandomNumberGenerator.new()
	rng.seed = lottery_seed
	var jobs:= []
	for i in PICK_COUNT:
		jobs.append(pool[rng.randi_range(0, pool.size() - 1)] if not pool.is_empty() else "peasant")
	return jobs



static func named_choices() -> Array:
	return Notables.NOTABLES.keys().filter(func(id): return id not in NAMED_SKIP and Records.notable_known(id) and (id != "foundling" or Notables.foundling_line() != ""))



static func named_short() -> int:
	return maxi(PICK_COUNT - named_choices().size(), 0)




static func make_named_rookie(id: String) -> Merc:
	var info: Dictionary = Notables.NOTABLES[id]
	var line: String = info["line"]
	var merc_name: String = info["name"]
	if id == "foundling":
		line = Notables.foundling_line() if Notables.foundling_line() != "" else "盾"
		merc_name = Notables.foundling_name() if Notables.foundling_name() != "" else info["name"]
	var merc:= Merc.new(Paths.job("", line, 1), merc_name)
	merc.notable = id
	if id == "foundling":
		merc.epithet = "foundling"
		merc.foundling = true
	if info.get("max_hp", 0) != 0:
		merc.bonus_max_hp += info["max_hp"]
	merc.rebuild()
	merc.hp = merc.max_hp
	merc.started_tier = merc.tier
	merc.history["hp"] = merc.max_hp
	return merc



static func after_new_run(party: Array) -> void:

	CursedBlade.start(party)

	DragonEgg.start(Run.origin)

	Supplies.ensure_origin_supply()
	if fixed_calamity(Run.origin) != "" and fixed_calamity(Run.origin) in Calamities.ready_ids():
		Run.calamity = fixed_calamity(Run.origin)
	Run.fame_bet = Wager.pending if Wager.choosable(Wager.pending) else ""
	Run.fame_bet_bonus = Wager.revenge_for(Run.fame_bet) if Run.fame_bet != "" else 0.0
	Wager.pending = ""
	for merc in party:
		if merc is Merc and merc.notable != "" and merc.notable not in Run.notables_hired:
			Run.notables_hired.append(merc.notable)
			Records.note_notable(merc.notable, "hired")



static func party_types(origin: String) -> Array:
	if is_lottery(origin):
		return lottery_jobs(Records.lottery_seed())
	if is_named_pick(origin):
		var named_types: Array = ORIGINS[origin]["party"].duplicate()
		for i in mini(named_picks.size(), PICK_COUNT):
			if Notables.has(named_picks[i]):
				var line: String = Notables.NOTABLES[named_picks[i]]["line"]
				if named_picks[i] == "foundling":
					line = Notables.foundling_line() if Notables.foundling_line() != "" else "盾"
				named_types[i] = Paths.job("", line, 1)
		return named_types
	if is_pick(origin):
		var types: Array = ORIGINS[origin]["party"].duplicate()
		for i in mini(picks.size(), PICK_COUNT):
			if MercTypes.TYPES.has(picks[i]):
				types[i] = picks[i]
		return types
	return OLD_PARTIES[origin] if old_start and OLD_PARTIES.has(origin) else ORIGINS[origin]["party"]



static func is_pick(origin: String) -> bool:
	return ORIGINS.get(origin, {}).get("pick", false)



static func pickable_jobs() -> Array:
	return PICK_JOBS.filter(func(job): return Records.line_open(MercTypes.line_of(job)))



static func pick_trait(job: String) -> String:
	return PICK_TRAITS.get(MercTypes.line_of(job), "")


static func front_party(origin: String) -> int:
	var info: Dictionary = ORIGINS.get(origin, {})

	if info.has("start_party") and not old_start:
		return info["start_party"]
	return info.get("max_party", Run.MAX_PARTY) - (0 if info.get("no_growth", false) else 1)


static func stat(origin: String, key: String, fallback: int = 0) -> int:
	return ORIGINS.get(origin, {}).get(key, fallback)




static func previous(id: String) -> String:
	if is_hidden(id) or line_of(id) != "" or open_start(id) or fame_need(id) > 0 or is_retired(id):
		return ""
	var order: Array = ORIGINS.keys().filter(func(key): return not is_hidden(key) and line_of(key) == "" and not open_start(key) and fame_need(key) == 0 and not is_retired(key))
	var index:= order.find(id)
	return order[index - 1] if index > 0 else ""



static func open_start(id: String) -> bool:
	return ORIGINS.get(id, {}).get("open_start", false)



static func line_of(id: String) -> String:
	return ORIGINS.get(id, {}).get("line", "")



static func fixed_calamity(id: String) -> String:
	return String(ORIGINS.get(id, {}).get("calamity", ""))



static func is_retired(id: String) -> bool:
	return ORIGINS.get(id, {}).get("retired", false)



static func is_trial(id: String) -> bool:
	return ORIGINS.get(id, {}).get("trial", false)



static func is_hidden(id: String) -> bool:
	return ORIGINS.get(id, {}).get("hidden", false)



static func capped() -> bool:
	return stat(Run.origin, "tier_cap", 5) < 5



static func party_cap(origin: String) -> int:
	return maxi(Run.MAX_PARTY, ORIGINS.get(origin, {}).get("max_party", Run.MAX_PARTY))




const PRICES:= {
	# 酒場の金で開く値段（T2.3）
	"militia": 300, "archers": 500, "lone_wolf": 700, "thieves": 900, "miners": 900,
	"greenskin": 1200, "deserters": 1200, "dead_band": 1500, "heretics": 1500, "egg_bearers": 1800, "cursed_blade": 1800,
}



static func price(id: String) -> int:
	return 0 if is_retired(id) or fame_need(id) > 0 else int(PRICES.get(id, 0))




static func unlock_text(id: String, with_price: bool = true) -> String:
	var how:= _unlock_how(id)
	if with_price and how != "" and price(id) > 0 and not Records.origin_open(id):
		how += "\n" + L.t("origin.buy_or", { "n": price(id) })
	return how


static func _unlock_how(id: String) -> String:
	if is_hidden(id):
		return Records.hidden_hint(id)

	if line_of(id) != "":
		return Records.line_lock_text(line_of(id))

	if fame_need(id) > 0:
		return L.t("origin.fame_unlock", { "fame": fame_need(id), "heading": Renown.heading(Renown.rank_id(fame_need(id))) })
	var before:= previous(id)
	if before == "":
		return ""
	return L.t("origin.unlock", { "name": origin_name(before) })



static func origin_name(id: String, fallback: String = "") -> String:
	return L.t(ORIGINS[id]["name"]) if ORIGINS.has(id) else fallback


static func origin_text(id: String) -> String:
	return L.t(ORIGINS.get(id, {}).get("text", ""))



static func origin_flavor(id: String) -> String:
	var key:= "origin.%s.flavor" % id
	return L.t(key) if ORIGINS.has(id) and L.has(key) else ""


static func origin_rule(id: String) -> String:
	return L.t(ORIGINS.get(id, {}).get("rule", ""))



static func is_unlocked(id: String) -> bool:
	return Records.origin_open(id)




static func trait_counts(origin: String) -> Array:
	var size: int = ORIGINS[origin]["party"].size()
	return [size - size / 2, size / 2]




static func roll_starting_traits(origin: String) -> Array:
	var counts:= trait_counts(origin)
	var kinds:= []
	for n in counts[0]:
		kinds.append(true)
	for n in counts[1]:
		kinds.append(false)
	kinds.shuffle()
	var picked:= []
	for good in kinds:
		if not Traits.enabled:
			picked.append("")
			continue
		var pool: Array = Traits.TRAITS.keys().filter(func(id): return Traits.TRAITS[id]["good"] == good and id not in picked)
		picked.append(pool.pick_random())
	return picked



static func start_background(origin: String, index: int) -> String:
	if not Backgrounds.enabled:
		return ""
	var list: Array = START_BACKGROUNDS.get(origin, [])
	return list[index] if index < list.size() else Backgrounds.roll()



# どの出自も ★1 から始める。もとは ★2・★3 だった者は、そこまで上がれる戦功を最初から持つ（昇進は、好きなときに自分で押す）
static func start_type(type_id: String) -> String:
	var line: String = MercTypes.line_of(type_id)
	if int(MercTypes.TYPES[type_id]["tier"]) <= 1 or not MercTypes.LINES.has(line):
		return type_id
	return MercTypes.LINES[line][0]


# 戦功を持って始まる出自は、まず野営から始まる（領主の触れと支度は、出発を押したときに出す）
static func camp_first(origin: String) -> bool:
	return ORIGINS.has(origin) and party_types(origin).any(func(type_id): return start_type(type_id) != type_id)


static func start_merit(type_id: String, quick: bool = Run.quick) -> int:
	if start_type(type_id) == type_id:
		return 0
	var need: Dictionary = MercTypes.QUICK_PROMOTION_MERIT if quick else MercTypes.promotion_merit()
	var total:= 0
	for tier in range(1, int(MercTypes.TYPES[type_id]["tier"])):
		total += int(need.get(tier, 0))
	return total


static func make_party(origin: String) -> Array[Merc]:
	var info: Dictionary = ORIGINS[origin]

	if is_named_pick(origin):
		var band: Array[Merc] = []
		for id in named_picks.slice(0, PICK_COUNT):
			if Notables.has(id) and id not in band.map(func(one): return one.notable):
				band.append(make_named_rookie(id))
		if band.size() >= PICK_COUNT:
			return band

	if is_lottery(origin):
		seed(Records.lottery_seed())
		var drawn: Array[Merc] = []
		var jobs:= lottery_jobs(Records.lottery_seed())
		var lottery_names: Array = MercTypes.NAMES.duplicate()
		lottery_names.shuffle()
		for i in jobs.size():
			var drawn_merc:= Merc.new(jobs[i], lottery_names[i])
			if Traits.enabled:
				drawn_merc.set_traits(Traits.roll_many())
			drawn_merc.set_background(start_background(origin, i))
			drawn_merc.set_look(MercTypes.roll_look())
			drawn.append(drawn_merc)
		randomize()
		return drawn
	var names: Array = MercTypes.NAMES.duplicate()
	names.shuffle()
	var starting_traits:= roll_starting_traits(origin)

	if is_pick(origin):
		starting_traits = party_types(origin).map(func(job): return pick_trait(job) if Traits.enabled else "")
	var party: Array[Merc] = []
	var kins: Array = info.get("kins", [])
	for i in party_types(origin).size():
		var kin: String = kins[i] if i < kins.size() else ""
		var full_type: String = party_types(origin)[i]
		var merc:= Merc.new(start_type(full_type), MercTypes.kin_name(kin, party.map(func(one): return one.display_name)) if kin in ["goblin", "orc", "singer"] else names[i])
		if starting_traits[i] != "":
			merc.set_trait(starting_traits[i])
		merc.set_background(start_background(origin, i))
		merc.set_look(MercTypes.roll_look())

		if kin != "":
			merc.set_kin(kin)

		if info.get("undead", false) and kin == "skeleton":
			merc.undead = true
		for item_id in info.get("gear", {}).get(i, []):
			merc.equip(item_id)

		merc.keystone = info.get("keystone", -1) == i
		merc.merit += start_merit(full_type)
		party.append(merc)
	return party
