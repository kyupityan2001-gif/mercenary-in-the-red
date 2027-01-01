class_name Run
extends RefCounted

const Battle:= preload("res://scripts/battle.gd")








const START_GOLD:= 30

const REROLL_COST:= 10

const REROLL_STEP:= 4


const MAX_PARTY:= 5


const NATURAL_HEAL_PERCENT:= 0


# 開発者モードでは、いつも 999999 金を持っていることにする（開発者モードのセーブは別の置き場所）
const DEV_GOLD:= 999999
static var gold: int = START_GOLD:
	get:
		return DEV_GOLD if Dev.active() else gold
	set(value):
		var delta: int = value - gold
		gold = value
		if delta != 0 and books_on:
			_book(delta)
		if gold < 0:
			ever_debt = true

static var contract:= {}

static var free_merit:= 0

# ★3以上で倒れた傭兵（次の町に弟子が来る）：{ name, merit }
static var heir_pending: Array = []

static var eligible: Array[Merc] = []

static var stash: Array = []

static var stash_wear: Dictionary = {}


static var seen_events: Array = []

static var pending_event:= {}

static var next_statuses:= {}

static var next_fatigue:= 0

static var night_watch:= false

static var reward_percent:= 0
static var win_gold:= 0

static var preview_event:= false

static var dev_event_index:= 0

static var skip_wages:= false

static var repaired_on_depart:= 0



static var calamity:= "black_banner"

static var edict_shown:= false

static var mid_loot:= ""

static var van_loot:= ""

static var beat_second:= false

static var serpent:= false

static var dev_run:= false

static var endless_wave:= 0
static var endless_rest:= false

static var endless_told: Array = []

static var smith_master:= false
# 鍛冶屋：溶かした装備の地金の数と、打った町（その町では、もう打てない）
static var bullion:= 0
# 野営のタブ（装備・仕込み・荷物）を最後に開いたときの品の数（赤い印の「まだ見ていない数」）
static var camp_seen:= {}
static var smith_forged:= ""
static var gate_wins: Array = []
static var mirror: Dictionary = {}


static var omens:= 0
static var omen_extra:= 0
static var omen_lines: Array = []
static var omen_sources: Array = []
static var chest_omen:= ""
static var pursuit_again:= false

static var true_scenes: Array = []

static var fittings: Array = []

static var fittings_seen: Array = []

static var goods: Array = []

static var cargo: Array = []
static var cargo_waiting: Array = []

static var consumables: Array = []

static var pouch: Array = []
static var chest_pouch:= ""

static var map_surrenders:= 0
static var map_surrenders_act:= 0
static var chest_consumable:= ""
static var chest_way:= ""

static var flees:= 0


static var captive: Dictionary = {}

static var captives_more: Array = []

static var trophies: Array = []
static var captures:= 0
static var mercy: Dictionary = {}
static var mercy_act:= -1
static var mercy_fame:= 0
static var spared:= 0
static var ransom_note:= ""




static var quests: Array = []
static var quest_seq:= 0
static var broken_deals:= 0
static var quest_ban_left:= 0
static var guard_towns:= 0

static var wanted_towns:= 0
static var pursuer_towns:= 0
static var duel_wins:= 0
static var duel_next:= false
static var duel_best:= 0
static var dirty_done: Array = []
static var quest_fame:= 0
static var quest_prizes: Array = []
static var quest_prize_title:= ""

static var grave_taken: Array = []


static var ancient_state:= ""
static var ruin_next:= false
static var ruin_done:= false

static var forged: Array = []

static var gottfried_now:= false
static var quest_note:= ""

static var loot_faction:= ""
static var mid_fitting:= ""

static var jackpots: Array = []
static var jackpot_acts: Array = []


static var shrine_seen: Array = []
static var masked_met:= false
static var no_rest_heal:= false
static var dagger_bonus:= 0

static var rare_pity:= 0
static var rare_offers: Array = []

static var treasure_clues:= 0
static var treasure_finds:= 0

const CLUE_BATTLE_CAP:= 4

const TREASURE_NEEDS:= [3, 4, 5, 7, 8, 9, 10]

const TREASURE_GRADES:= [Grades.COMMON, Grades.GOOD, Grades.FINE, Grades.RARE, Grades.MASTER]


static var loot:= 0
static var loot_fulls:= 0
static var loot_sales:= 0

const LOOT_BATTLE_CAP:= 8
const LOOT_NEEDS:= [10, 14, 18, 22]
# 盗品袋の金（珍しい札を選んだら戻れなくした代わりに、少し増やした：30・45・60 → 35・55・70）
const LOOT_GOLD:= [35, 55, 70]

static var duelist:= -1


static var chain:= {}
static var chains_done: Array = []

static var orphan:= false

static var skip_wages_left:= 0

static var markup_pending:= 0


static var loan:= 0
static var loan_paid:= 0
static var loan_overdue:= false

static var cult_kills:= 0

static var van_with_grick:= false

static var limit_hit:= false

static var raisable: Array = []

static var raise_left:= 0

static var blade:= {}

static var egg:= {}

static var writ_offers: Array = []

static var crown_offers: Array = []
# 鍵の掛かった軍資金箱が開いたとき：逸品の装備 3つ・逸品の備品 3つから 1つずつ選ぶ
static var chest_gear_offers: Array = []
static var chest_supply_offers: Array = []

static var war_chest_wins:= 0

static var head_bag_heads:= 0

static var souls:= 0
static var soul_hp:= 0

static var spent_supplies: Array = []

static var helps: Array = []
static var grave_used:= false

static var final_vulnerable:= 0

static var no_poison:= false
static var crone_wager:= false
static var crone_sight:= {}

static var shortcuts:= 0
static var shortcut_note:= ""

const BOND_PRICE:= 200

static var supplies: Array = []
static var saw_used:= false

static var squares:= 0
static var elites_slain:= 0

static var gear_fame:= 0

static var heirlooms: Array = []

static var named: Array = []

static var chest_found:= ""

static var once_events: Array = []

static var wage_double_left:= 0

static var big_acts: Array = []

static var fallen_log: Array = []
# タイトルの「クイックモード」から来た（支度の画面で、はじめからクイックを選んでおく）
static var quick_wish:= false



# 借金の上限（T2.3）：1枚目 100・2枚目 150・3枚目から 200
const DEBT_LIMITS:= [100, 150, 200, 200]

const INTEREST_PERCENT:= 15
const INTEREST_MIN:= 2

const CREDIT_PERCENT:= 20

const HANDOVER_GOLD:= 40

const INCOME_KINDS:= { "contract": "run.income_kinds.contract", "gear": "run.income_kinds.gear", "material": "run.income_kinds.material", "goods": "run.income_kinds.goods", "plunder": "run.income_kinds.plunder", "bounty": "run.income_kinds.bounty", "quest": "run.income_kinds.quest", "deposit": "run.income_kinds.deposit", "dirty": "run.income_kinds.dirty", "loot": "run.income_kinds.loot", "trade": "run.income_kinds.trade", "ransom": "run.income_kinds.ransom", "trophy": "run.income_kinds.trophy", "grave": "run.income_kinds.grave", "butcher": "run.income_kinds.butcher",

	"steal": "run.income_kinds.steal",

	"head": "run.income_kinds.head", "war_chest": "run.income_kinds.war_chest",
	"gear_lender": "run.income_kinds.gear_lender", "gear_gamble": "run.income_kinds.gear_gamble", "gear_spade": "run.income_kinds.gear_spade",

	"blade": "run.income_kinds.blade",
	"event": "run.income_kinds.event", "chest": "run.income_kinds.chest", "other": "run.income_kinds.other" }
const EXPENSE_KINDS:= { "wage": "run.expense_kinds.wage", "hire": "run.expense_kinds.hire", "shop": "run.expense_kinds.shop", "heal": "run.expense_kinds.heal", "repair": "run.expense_kinds.repair", "dojo": "run.expense_kinds.dojo", "trade": "run.expense_kinds.trade", "interest": "run.expense_kinds.interest", "loan": "run.expense_kinds.loan", "event": "run.expense_kinds.event",
	"gear_rent": "run.expense_kinds.gear_rent", "gear_gamble": "run.expense_kinds.gear_gamble",

	"momentum": "run.expense_kinds.momentum",

	"smith": "run.expense_kinds.smith", "other": "run.expense_kinds.other" }

static var money_kind:= ""

static var books_on:= true


static var books:= { "act": {}, "run": {}, "last": {}, "last_act": -1, "show_last": false, "start": START_GOLD }

static var lender_met:= false
static var ever_debt:= false

static var collector_off:= -1
static var collector_beaten:= false
# 取り立て人を倒したあと：この挑戦ではもう借金できない。日当が払えなければ傭兵が1人ずつ抜ける
static var debt_closed:= false
# 取り立て人が出た出発で、日当を先に払った（次の戦闘マスでは払わない）
static var wages_prepaid:= false
static var collector_visits:= 0

static var notable_scenes:= {}

static var narrate_act:= -1




const LOOT_RATES:= [15, 30, 50, 75, 100]
const LOOT_AFTER_DROP:= 5

const LOOT_BONUS_START:= 15

static var loot_step:= 0
static var loot_cool:= false

static var loot_roll_override:= -1

static var loot_counts:= { "gear": 0, "material": 0 }



static var origin:= "survivors"
static var difficulty:= 0

static var beat_mid:= false


static var camp_state:= {}



static var provisions: Array = []


static var referral:= false

static var advance_taken:= false


static var report:= ""

static var first_camp:= true

static var vows: Array = []
static var broken_vows: Array = []

static var fame_bet:= ""
static var fame_bet_bonus:= 0.0

static var vow_line:= ""

static var map:= {}
static var act:= 0
static var map_pos: Array = [-1, 0]
static var map_path: Array = []

static var place:= "camp"

static var camp_from_site:= false


static var notables_hired: Array = []
static var notables_fallen: Array = []
static var friends_seen: Array = []

static var hearth_pick:= ""
static var hearth_met:= false

static var farewell_gids: Array = []

static var new_bosses: Array = []


static var deeds: Array = []

static var rumors_told: Array = []

static var first_run:= false
# クイックモード（T2.5）：地図2枚・各7マスの短い遠征
static var quick:= false
# デイリーチャレンジの中身（空ならデイリーではない。scripts/daily.gd）
static var daily:= {}

static var tally: Dictionary = {}


static var play_seconds:= 0.0
# 戦績を送るときの、この遠征の番号（PlayLog）
static var play_key:= ""
# 1戦ごとの短い記録（PlayLog.note_battle）
static var play_battles: Array = []

static var play_clock_on:= false
const PLAY_SCENES:= ["res://map.tscn", "res://main.tscn", "res://camp.tscn", "res://event.tscn", "res://chest.tscn", "res://event2.tscn"]



static func play_clock_counts(tree: SceneTree) -> bool:
	# デイリーの間は、別の窓・別のアプリを見ていても止めない（順位に時間を使うため）
	if not play_clock_on or (Settings.unfocused and not Daily.on()) or tree == null:
		return false
	var scene:= tree.current_scene
	if scene == null or scene.scene_file_path not in PLAY_SCENES:
		return false

	return scene.get_node_or_null("OptionsMenu") == null




const DIFFICULTY_RULES:= [
	"run.difficulty_rules.0",
	"run.difficulty_rules.1",
	"run.difficulty_rules.2",
	"run.difficulty_rules.3",
	"run.difficulty_rules.4",
	"run.difficulty_rules.5",
	"run.difficulty_rules.6",
	"run.difficulty_rules.7",
	"run.difficulty_rules.8",
	"run.difficulty_rules.9",
	"run.difficulty_rules.10",
	"run.difficulty_rules.11",
	"run.difficulty_rules.12",
	"run.difficulty_rules.13",
	"run.difficulty_rules.14",
	"run.difficulty_rules.15",
	"run.difficulty_rules.16",
	"run.difficulty_rules.17",
	"run.difficulty_rules.18",
	"run.difficulty_rules.19",
	"run.difficulty_rules.20",
]



# 果てなき連戦では、難しさの決まりはどれも効かない（敵の強さは連戦の段階だけで決まる）。
static func rule(number: int) -> bool:
	return difficulty >= number and endless_wave <= 0


# 野営と町（酒場）の雇用の候補の上限。難しさ 2 で 2人、難しさ 11 で 1人。0 は上限なし。
static func hire_limit() -> int:
	if rule(11):
		return 1
	if rule(2):
		return 2
	return 0



const MILESTONES:= { 10: "bronze", 15: "silver", 20: "gold" }

const MILESTONE_COLORS:= { "bronze": Color(0.8, 0.5, 0.25), "silver": Color(0.78, 0.8, 0.86), "gold": Color(0.95, 0.78, 0.3) }



static func is_milestone(level: int) -> bool:
	return MILESTONES.has(level)



const TRIAL_BOSS_HP_PERCENT:= 10




const ENRAGE_PERCENT:= 25

const NORMAL_ELITE_CHANCE:= 20



# 難しさ 1 から: 敵の HP・攻撃・装甲・ブロックがそろって増える割合。
const HARDSHIP_ONE_PERCENT:= 15


# 敵の装甲とブロック（守り）の倍率。HP と攻撃は enemy_hp_percent・enemy_attack_percent が持つ。
static func enemy_guard_percent() -> int:
	return 100 + HARDSHIP_ONE_PERCENT * int(rule(1))


static func enemy_hp_percent() -> int:

	return 100 + HARDSHIP_ONE_PERCENT * int(rule(1)) + (10 if rule(10) else 0) + (10 if rule(20) else 0) - Vows.help_stat("enemy_power_cut")



static func enemy_attack_percent() -> int:
	return 100 + HARDSHIP_ONE_PERCENT * int(rule(1)) + (5 if rule(10) else 0) + (10 if rule(20) else 0) - Vows.help_stat("enemy_power_cut")



static func wage_markup_percent() -> int:
	return 20 if rule(1) else 0



static func start_fatigue() -> int:
	# 難しさ 6 で 2枚（難しさ 19 で増やすのはやめた。T2.4）
	return 2 if rule(6) else 0



static func extra_crowns() -> int:
	return 1 if rule(4) else 0



static func grit_tier() -> int:

	if Vows.help_stat("grit_all") > 0:
		return 1
	return Battle.GRIT_TIER



static func shop_markup(price: int) -> int:
	return (price * 115 + 99) / 100 if rule(17) else price



static func sell_cut(price: int) -> int:
	return price




static func max_party() -> int:

	return Vows.stat("max_party", mini(Origins.front_party(origin) + Supplies.stat("party"), Origins.party_cap(origin)))



const PARTY_GROWS:= "run.party_grows"



static func full_party() -> int:
	return Vows.stat("max_party", Origins.party_cap(origin))




static func party_text() -> String:
	var text:= L.t("run.party_size", { "size": Battle.party.size(), "max": max_party() })

	return text




static func natural_heal_percent() -> int:

	return NATURAL_HEAL_PERCENT + Vows.help_stat("win_heal_percent")



# 雇う金と町の治療：難しさ 3 で ＋50%、難しさ 5 でさらに ＋50%（合わせて ＋100%）
const HARD_HIRE_PERCENT:= 50


static func hire_markup_percent() -> int:
	return HARD_HIRE_PERCENT * (int(rule(3)) + int(rule(5)))


static func hire_markup(cost: int) -> int:
	var percent:= hire_markup_percent()
	return (cost * (100 + percent) + 99) / 100 if percent > 0 else cost


# 難しさ 2：出発のときに連れていける人数
const HARD_START_PARTY:= 2


# 難しさ 2：出発のときに連れていける人数は、出自の人数より 1人少ない（ただし 2人より減らさない）
static var start_cap_from:= 0
static func start_party_cap(size: int = -1) -> int:
	if not rule(2) or Daily.on():
		return 99
	var base: int = size if size > 0 else (start_cap_from if start_cap_from > 0 else 3)
	return maxi(base - 1, HARD_START_PARTY)


static func reset() -> void:

	dev_run = Dev.available() and Settings.dev_mode
	Records.drop_dev_changes()
	books = { "act": {}, "run": {}, "last": {}, "last_act": -1, "show_last": false, "start": START_GOLD }
	set_purse(START_GOLD)
	money_kind = ""
	lender_met = false
	first_run = Guide.first_time()
	Guide.quiet_spots = {}

	Records.reveals = []
	loan = Origins.stat(origin, "loan", 0)
	loan_paid = 0
	loan_overdue = false
	cult_kills = 0
	van_with_grick = false
	limit_hit = false
	raisable = []
	raise_left = 0
	blade = {}
	egg = {}
	writ_offers = []
	crown_offers = []
	chest_gear_offers = []
	chest_supply_offers = []
	war_chest_wins = 0
	head_bag_heads = 0
	souls = 0
	soul_hp = 0
	spent_supplies = []
	grave_used = false
	ever_debt = false
	collector_off = -1
	collector_beaten = false
	debt_closed = false
	wages_prepaid = false
	collector_visits = 0
	notable_scenes = {}
	narrate_act = -1
	loot_step = 0
	loot_cool = false
	loot_counts = { "gear": 0, "material": 0 }
	contract = {}
	free_merit = 0
	eligible = []
	report = ""
	first_camp = true

	broken_vows = []
	vow_line = ""
	fame_bet = ""
	fame_bet_bonus = 0.0
	place = "camp"
	camp_from_site = false
	notables_hired = []
	notables_fallen = []
	friends_seen = []
	hearth_pick = ""
	hearth_met = false
	farewell_gids = []
	new_bosses = []
	deeds = []
	rumors_told = []
	tally = Tally.fresh()

	play_seconds = 0.0
	play_key = ""
	play_battles = []
	play_clock_on = true
	beat_mid = false
	camp_state = {}
	stash = []
	stash_wear = {}
	calamity = Calamities.roll()
	edict_shown = false
	mid_loot = Equipment.roll_mid_loot()
	van_loot = Equipment.roll_quality(Equipment.FINE)
	beat_second = false
	serpent = false
	endless_wave = 0
	endless_rest = false
	endless_told = []
	smith_master = false
	bullion = 0
	camp_seen = {}
	smith_forged = ""
	gate_wins = []
	mirror = {}
	omens = 0
	omen_extra = 0
	omen_lines = []
	omen_sources = []
	chest_omen = ""
	pursuit_again = false
	true_scenes = []
	fittings = []
	fittings_seen = []
	goods = []
	cargo = []
	cargo_waiting = []
	consumables = []
	pouch = []
	chest_pouch = ""
	map_surrenders = 0
	map_surrenders_act = 0
	chest_consumable = ""
	chest_way = ""
	flees = 0
	captive = {}
	captives_more = []
	trophies = []
	captures = 0
	mercy = {}
	mercy_act = -1
	mercy_fame = 0
	spared = 0
	ransom_note = ""
	quests = []
	quest_seq = 0
	broken_deals = 0
	quest_ban_left = 0
	guard_towns = 0
	wanted_towns = 0
	pursuer_towns = 0
	duel_wins = 0
	duel_next = false
	duel_best = 0
	dirty_done = []
	quest_fame = 0
	quest_prizes = []
	quest_prize_title = ""
	grave_taken = []
	ancient_state = ""
	ruin_next = false
	ruin_done = false
	forged = []
	gottfried_now = false
	quest_note = ""
	loot_faction = ""
	mid_fitting = Fittings.MID_DROPS.pick_random()
	jackpots = []
	jackpot_acts = []
	shrine_seen = []
	masked_met = false
	no_rest_heal = false
	dagger_bonus = 0
	rare_pity = 0
	rare_offers = []
	treasure_clues = 0
	treasure_finds = 0
	loot = 0
	loot_fulls = 0
	loot_sales = 0
	fallen_log = []
	heir_pending = []
	duelist = -1
	big_acts = []
	wage_double_left = 0
	once_events = []
	chain = {}
	chains_done = []
	orphan = false
	skip_wages_left = 0
	markup_pending = 0
	final_vulnerable = 0
	no_poison = false
	crone_wager = false
	crone_sight = {}
	shortcuts = 0
	shortcut_note = ""
	supplies = []
	saw_used = false
	squares = 0
	elites_slain = 0
	gear_fame = 0
	heirlooms = []
	named = []
	chest_found = ""
	seen_events = []
	pending_event = {}
	next_statuses = {}
	next_fatigue = 0
	night_watch = false
	reward_percent = 0
	win_gold = 0
	skip_wages = false
	provisions = []
	referral = false
	advance_taken = false




static func wage_lines(party: Array) -> PackedStringArray:
	var lines: PackedStringArray = []
	var total:= 0
	for merc in party:
		lines.append(L.t("run.wage.merc_line", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name, "stars": "★".repeat(merc.tier), "wage": merc.wage(), "note": L.t("run.wage.skeleton") if merc.undead else (L.t("run.wage.lender_pays") if merc.wage() == 0 and Notables.stat(merc, "debt_free_wage") > 0 else "") }))
		total += merc.wage()
	lines.append(L.t("run.wage.subtotal", { "total": total }))
	if wage_markup_percent() > 0:
		var raised: int = (total * (100 + wage_markup_percent()) + 99) / 100
		lines.append(L.t("run.wage.difficulty", { "percent": wage_markup_percent(), "amount": raised - total }))
		total = raised
	if wage_double_left > 0:
		lines.append(L.t("run.wage.drifters", { "left": wage_double_left, "amount": total }))
		total *= 2
	if Supplies.stat("wage_discount") > 0:
		var cut: int = (total * (100 - Supplies.stat("wage_discount")) + 50) / 100
		lines.append(L.t("run.wage.supply_cut", { "supply": Supplies.supply_name(Supplies.holder("wage_discount")), "percent": Supplies.stat("wage_discount"), "amount": total - cut }))
		total = cut

	if origin_wage_cut() > 0:
		var halved: int = origin_wage_after(total)
		lines.append(L.t("run.wage.origin_cut", { "origin": Origins.origin_name(origin), "percent": origin_wage_cut(), "amount": total - halved }))
		total = halved

	for cut_line in extra_wage_cuts(party):
		var after: int = (total * (100 - cut_line[1]) + 50) / 100
		lines.append(L.t("run.wage.other_cut", { "source": cut_line[0], "percent": cut_line[1], "amount": total - after }))
		total = after
	var keeper: int = Notables.party_stat(party, "party_wage_discount")
	if keeper > 0:
		var kept: int = (total * (100 - mini(keeper, 100)) + 50) / 100
		lines.append(L.t("run.wage.notable_cut", { "holder": Notables.holder_name(party, "party_wage_discount"), "percent": keeper, "amount": total - kept }))
		total = kept
	if orphan:
		lines.append(L.t("run.wage.found_child"))
		total += 1
	lines.append(L.t("run.wage.total", { "total": total }))
	if wages_due() == 0 and total > 0:
		lines.append(L.t("run.wage.free_next"))
	return lines




static func extra_wage_cuts(party: Array) -> Array:
	var cuts:= []
	if Supplies.stat("charter_wage_cut") > 0:
		cuts.append([L.t("run.wage.supply_source", { "name": Supplies.supply_name(Supplies.holder("charter_wage_cut")) }), mini(Supplies.stat("charter_wage_cut"), 99)])
	var living: int = party.filter(func(merc): return not merc.is_dead()).size()
	if Supplies.party_stat("five_wage_discount", living) > 0:
		cuts.append([L.t("run.wage.supply_source", { "name": Supplies.supply_name(Supplies.holder("five_wage_discount")) }), Supplies.party_stat("five_wage_discount", living)])
	if Vows.help_stat("wage_cut_percent") > 0:
		cuts.append([L.t("run.wage.aid_source", { "name": Vows.help_name("cheap_wages") }), Vows.help_stat("wage_cut_percent")])
	return cuts



static func origin_wage_cut() -> int:
	return clampi(Origins.stat(origin, "wage_cut"), 0, 99)



static func origin_wage_after(total: int) -> int:
	return (total * (100 - origin_wage_cut()) + 99) / 100



static func wages(party: Array) -> int:
	var total:= 0
	for merc in party:
		total += merc.wage()

	if wage_markup_percent() > 0:
		total = (total * (100 + wage_markup_percent()) + 99) / 100

	if wage_double_left > 0:
		total *= 2
	if Daily.rule("split"):
		total *= 2

	if Supplies.stat("wage_discount") > 0:
		total = (total * (100 - Supplies.stat("wage_discount")) + 50) / 100

	total = origin_wage_after(total)
	for cut_line in extra_wage_cuts(party):
		total = (total * (100 - cut_line[1]) + 50) / 100

	var keeper: int = Notables.party_stat(party, "party_wage_discount")
	if keeper > 0:
		total = (total * (100 - mini(keeper, 100)) + 50) / 100

	if orphan:
		total += 1
	return total






static func set_purse(value: int) -> void:
	books_on = false
	gold = value
	books_on = true
	books["start"] = value



static func _book(delta: int) -> void:
	var key: String = ("in_" if delta > 0 else "out_") + (money_kind if money_kind != "" else "other")
	for scope in ["act", "run"]:
		books[scope][key] = books[scope].get(key, 0) + absi(delta)



static func book_only(kind: String, amount: int) -> void:
	if amount <= 0:
		return
	for scope in ["act", "run"]:
		books[scope]["in_" + kind] = books[scope].get("in_" + kind, 0) + amount



static func treasure_need() -> int:
	return TREASURE_NEEDS[mini(treasure_finds, TREASURE_NEEDS.size() - 1)]



static func treasure_grade() -> String:
	return TREASURE_GRADES[mini(treasure_finds, TREASURE_GRADES.size() - 1)]



static func roll_treasure(grade: String) -> String:
	var at: int = Grades.ORDER.find(grade)
	for distance in Grades.ORDER.size():
		for index in [at - distance, at + distance]:
			if index < 0 or index >= Grades.ORDER.find(Grades.RELIC):
				continue
			var want: String = Grades.ORDER[index]
			var pool: Array = Supplies.SUPPLIES.keys().filter(func(id): return _treasure_ok(id, want))
			if not pool.is_empty():
				return pool.pick_random()
	return ""



static func treasure_shown() -> bool:
	return false



static func thief_in(party: Array = Battle.party) -> bool:
	return party.any(func(merc): return merc != null and merc.path == "rg_thief" and not merc.is_dead())



static func loot_need() -> int:
	return LOOT_NEEDS[mini(loot_fulls, LOOT_NEEDS.size() - 1)]



static func loot_line() -> String:
	return L.t("r493.ui.loot", { "n": loot, "need": loot_need() })



static func loot_gold(sold: int = loot_fulls) -> int:
	return LOOT_GOLD[clampi(sold - 1, 0, LOOT_GOLD.size() - 1)]



static func loot_potions() -> Array:
	return Pouch.ITEMS.keys().filter(func(id): return Pouch.ITEMS[id].has("heal") or Pouch.ITEMS[id].has("heal_all"))



static func loot_card_offers(thief: Merc, count: int = 3) -> Array:
	var pool: Array = []
	var lines: Array = MercTypes.open_lines()
	for line in lines:
		for path_id in Paths.for_line(line):
			pool.append_array(Remake.rares_of(path_id))
			for tech in Paths.PATHS[path_id].get("techniques", []):
				pool.append(Techniques.card_path(tech, thief.tier if thief != null else 3).get_file().get_basename())
		pool.append_array(Remake.rares_of(line))
	pool = pool.filter(func(id): return ResourceLoader.exists(Paths.card_path(id)))
	pool.shuffle()
	var out: Array = []
	for id in pool:
		if id not in out:
			out.append(id)
		if out.size() >= count:
			break
	return out



static func sell_loot(kind: String, what = null) -> String:
	if loot_sales <= 0:
		return ""
	var got:= ""
	match kind:
		"gold":
			var gold_now: int = loot_gold(loot_fulls - loot_sales + 1)
			earn("plunder", gold_now)
			got = L.t("r493.sale.got_gold", { "n": gold_now })
		"potion":
			if Pouch.full() or not Pouch.gain(String(what)):
				return ""
			got = L.t("r493.sale.got_potion", { "name": Pouch.item_name(String(what)) })
		"card":
			var thief: Merc = what[0]
			var card_id: String = what[1]
			if thief == null or not ResourceLoader.exists(Paths.card_path(card_id)):
				return ""
			thief.learned.append(card_id)
			thief.refresh_cards()
			got = L.t("r493.sale.got_card", { "name": MercTypes.shown_name(thief.display_name), "card": (load(Paths.card_path(card_id)) as CardData).shown_name() })
		_:
			return ""
	loot_sales -= 1
	return got



static func treasure_line() -> String:
	return L.t("pr.ui.clues", { "n": treasure_clues, "need": treasure_need() })



static func earn(kind: String, amount: int) -> void:
	var before:= money_kind
	money_kind = kind
	gold += amount
	money_kind = before



static func spend(kind: String, amount: int) -> void:
	var before:= money_kind
	money_kind = kind
	gold -= amount
	money_kind = before

	if debt_enabled and debt_limit() > 0 and gold <= -debt_limit():
		limit_hit = true



static func charge(kind: String, amount: int) -> int:
	var paid: int = clampi(gold + debt_limit(), 0, maxi(amount, 0))
	spend(kind, paid)
	return paid



static func debt_limit() -> int:
	if not debt_enabled or debt_closed:
		return 0
	if Daily.rule("deep_red"):
		return Daily.num("deep_red_limit", 300)

	var limit: int = DEBT_LIMITS[clampi(act, 0, DEBT_LIMITS.size() - 1)]


	var times: int = maxi(Notables.party_max(Battle.party, "debt_limit_times"), 2 if Notables.party_stat(Battle.party, "debt_limit_double") > 0 else 1)
	if times > 1:
		limit *= times
	return limit



static var debt_enabled:= true



static func hidden_facts() -> Dictionary:
	return { "van_with_grick": van_with_grick, "kingdom_won": "kingdom" in gate_wins, "cult_kills": cult_kills,
		"undead_kept": Battle.party.any(func(merc): return merc.undead), "limit_hit": limit_hit or (debt_limit() > 0 and gold <= -debt_limit()),
		"at_limit": debt_limit() > 0 and gold <= -debt_limit(), "loan_left": loan, "loan_paid": loan_paid,

		"grave_done": dirty_done.any(func(one): return one is Dictionary and one.get("kind", "") == Quests.GRAVE),

		"curses": supplies.filter(func(id): return Supplies.is_curse(id)).size() }



static func repay_loan() -> String:
	if Origins.stat(origin, "loan", 0) <= 0 or loan_paid >= Origins.LOAN_REPAY.size() or act >= Origins.LOAN_REPAY.size():
		return ""
	var due: int = Origins.LOAN_REPAY[mini(act, Origins.LOAN_REPAY.size() - 1)]
	if gold >= due:
		spend("loan", due)
		loan = maxi(loan - due, 0)
		loan_paid += 1
		return L.t("run.loan.repaid", { "due": due, "loan": loan })
	loan_overdue = true
	return L.t("run.loan.unpaid", { "due": due })



static func debt() -> int:
	return maxi(-gold, 0)



static func can_afford(cost: int) -> bool:

	if Vows.active("no_debt"):
		return cost <= 0 or gold - cost >= 0
	return gold - cost >= -debt_limit()



static func borrows(cost: int) -> bool:
	return cost > 0 and gold - cost < 0



static func interest_due() -> int:
	if Daily.rule("deep_red"):
		return 0
	return maxi((debt() * INTEREST_PERCENT + 99) / 100, INTEREST_MIN) if gold < 0 and endless_wave <= 0 else 0



static func with_credit(price: int) -> int:

	price = Quests.town_price(price)
	return (price * (100 + CREDIT_PERCENT) + 99) / 100 if gold < 0 and not credit_muted else price



static var credit_muted:= false
static func uncredited(price_of: Callable) -> int:
	credit_muted = true
	var price: int = price_of.call()
	credit_muted = false
	return price



static func credit_left() -> int:
	return maxi(gold + debt_limit(), 0)



# 出発した瞬間に取り立て人が来るか：今の金、または日当・利子を払ったあとの金が限度に届く
static func collector_on_depart() -> bool:
	if debt_closed:
		return false
	var after: int = mini(gold, gold_after_depart())
	return after <= -debt_limit() and after < 0 and collector_off != act and endless_wave <= 0


static func collector_due() -> bool:
	return gold <= -debt_limit() and gold < 0 and collector_off != act and endless_wave <= 0



static func gold_text(value: int = gold) -> String:
	return "−%d" % -value if value < 0 else str(value)



static func book_totals(scope: String) -> Array:
	var page: Dictionary = books.get(scope, {})
	var totals:= [0, 0]
	for key in page:
		totals[0 if key.begins_with("in_") else 1] += page[key]
	return totals



static func turn_page() -> void:
	if not books["act"].is_empty():
		books["last"] = books["act"]
		books["last_act"] = act
		books["show_last"] = true
	books["act"] = {}






static func loot_rate() -> int:
	if loot_cool:
		return LOOT_AFTER_DROP
	return _loot_rate_at(mini(loot_step, LOOT_RATES.size() - 1), loot_faction)



static func loot_start_rate(faction: String) -> int:
	return _loot_rate_at(0, faction)


static func _loot_rate_at(step: int, faction: String) -> int:

	var rate: int = LOOT_START_BY_FACTION[faction] if step == 0 and LOOT_START_BY_FACTION.has(faction) else LOOT_RATES[step]

	if step == 0 and Supplies.stat("loot_bonus") > 0:
		rate += LOOT_BONUS_START

	var eye:= 0
	for merc in Battle.party:
		if not merc.is_dead():
			eye = maxi(eye, merc.perk_stat("loot_bonus"))

	return mini(rate + eye + Equipment.party_stat("loot_bonus_percent"), 100)



const LOOT_START_BY_FACTION:= { "human": 30, "beast": 30, "greenskin": 30, "cult": 30, "undead": 10 }


const REWARD_BY_FACTION:= { "bandit": 70, "undead": 130 }

const PLUNDER_BY_FACTION:= { "bandit": [3, 8] }



static func plunder_gold(type_id: String) -> int:
	var info: Dictionary = EnemyTypes.TYPES.get(type_id, {})

	if info.is_empty() or info.get("tier", 0) < 1 or not Fittings.materials_enabled or not Fittings.goods_enabled:
		return 0
	var span: Array = info.get("gold_drop", PLUNDER_BY_FACTION.get(info["faction"], []))
	if span.is_empty():
		return 0
	return randi_range(span[0], span[1]) * (1 + clampi(act, 0, 2))




static func roll_loot() -> bool:
	var roll: int = loot_roll_override if loot_roll_override >= 0 else randi() % 100
	var hit: bool = roll < loot_rate()
	if hit:
		loot_cool = true
		loot_step = 0
	elif loot_cool:

		loot_cool = false
		loot_step = 0
	else:
		loot_step += 1
	return hit






static func wages_due() -> int:

	if first_camp or skip_wages or endless_wave > 0:
		return 0
	return wages(Battle.party)




static func can_pay_wages() -> bool:
	# 赤字の限度でも出発はいつでもできる（払えない分は赤字になり、限度に届けば取り立て人が来る）
	return true



static func wages_may_overdraw() -> bool:
	return debt_limit() > 0 and not Vows.active("no_debt")



static func gold_after_depart() -> int:
	return gold - interest_due() - wages_due()



static func over_limit_after_depart() -> int:
	if debt_limit() <= 0 or wages_due() <= 0:
		return 0
	return maxi(-gold_after_depart() - debt_limit(), 0)




const MERIT_GIVE_LIMIT:= 3



static func merit_room(merc: Merc) -> int:
	return maxi(MERIT_GIVE_LIMIT - merc.merit_taken, 0)



static func can_give_merit(merc: Merc) -> bool:
	return free_merit > 0 and merc in eligible and not merc.undead and merit_room(merc) > 0



static func give_merit(merc: Merc) -> bool:
	if not can_give_merit(merc):
		return false
	free_merit -= 1
	merc.merit += 1
	merc.merit_taken += 1
	return true



static func merit_takers() -> Array:
	var takers: Array = Battle.party.filter(func(merc): return merc in eligible and not merc.undead and merc.merit_useful() and merit_room(merc) > 0)
	takers.sort_custom(func(a, b): return a.tier < b.tier or (a.tier == b.tier and Battle.party.find(a) < Battle.party.find(b)))
	return takers




static func merit_pending() -> bool:
	return free_merit > 0 and not merit_takers().is_empty()



static var merit_warn_enabled:= true



static func leftover_plan() -> Dictionary:
	var gives:= {}
	var left:= free_merit
	var takers:= merit_takers()
	var given:= true
	while left > 0 and given:
		given = false
		for merc in takers:
			if left > 0 and gives.get(merc, 0) < merit_room(merc):
				gives[merc] = gives.get(merc, 0) + 1
				left -= 1
				given = true
	return { "gives": gives, "rest": left }



static func settle_merit() -> void:
	var plan:= leftover_plan()
	for merc in plan["gives"]:
		merc.merit += plan["gives"][merc]
		merc.merit_taken += plan["gives"][merc]
	free_merit = plan["rest"]



static func add_free_merit(amount: int) -> void:
	free_merit += amount
	for merc in Battle.party:
		merc.merit_taken = 0



static func merit_heir() -> Merc:
	var takers:= merit_takers()
	return takers[0] if not takers.is_empty() else null




# 借金できない団で日当が払えないとき：払える人数になるまで、ランダムで1人ずつ抜ける
static var wage_leave_names: PackedStringArray = []


static func wage_leavers() -> void:
	wage_leave_names = []
	while gold - interest_due() < wages_due() and Battle.party.size() > 1:
		var can_go: Array = Battle.party.filter(func(merc): return not merc.keystone)
		if can_go.is_empty():
			break
		var merc: Merc = can_go.pick_random()
		# 装備は置いていく
		for slot in [Equipment.WEAPON, Equipment.ARMOR]:
			var id: String = merc.unequip(slot)
			if id != "":
				Repair.stash_put(id, merc.last_wear if slot == Equipment.ARMOR else 0)
		Tally.note_left(merc)
		Battle.party.erase(merc)
		eligible.erase(merc)
		wage_leave_names.append(MercTypes.shown_name(merc.display_name))
	if not wage_leave_names.is_empty():
		var line: String = L.t("run.wage_leave", { "names": L.t("camp.sep").join(wage_leave_names) })
		quest_note = line if quest_note == "" else quest_note + "\n" + line


static func pay_wages() -> void:
	settle_merit()

	if interest_due() > 0:
		spend("interest", interest_due())


	if debt_closed:
		wage_leavers()
	spend("wage", wages_due())
	wage_double_left = maxi(wage_double_left - 1, 0)
	skip_wages_left = maxi(skip_wages_left - 1, 0)

	if not first_camp:
		referral = false
	first_camp = false

	skip_wages = skip_wages_left > 0
	eligible = []







const HEAL_PRICE_BY_ACT:= [2, 3, 4, 4]



static func heal_unit() -> int:
	return HEAL_PRICE_BY_ACT[clampi(act, 0, HEAL_PRICE_BY_ACT.size() - 1)]



static func heal_price(merc: Merc) -> int:
	if merc.undead or merc.hp >= merc.max_hp:
		return 0
	return with_credit(hire_markup((merc.max_hp - merc.hp) * heal_unit()))



static func heal_all_price(party: Array) -> int:
	var lost:= 0
	for merc: Merc in party:
		if not merc.undead:
			lost += maxi(merc.max_hp - merc.hp, 0)
	return with_credit(hire_markup(lost * heal_unit())) if lost > 0 else 0



static func heal_in_town(mercs: Array) -> bool:
	var price:= heal_price(mercs[0]) if mercs.size() == 1 else heal_all_price(mercs)

	if Vows.active("no_heal"):
		return false
	if price <= 0 or not can_afford(price):
		return false
	spend("heal", price)
	for merc: Merc in mercs:
		if not merc.undead:
			merc.hp = merc.max_hp
	return true


static func town_markup() -> int:
	return WorldMap.current().get("markup", 0) if place == "site" and not map.is_empty() else 0



static func heal_percent(merc: Merc, percent: int) -> void:
	if merc.undead:
		return
	merc.hp = mini(merc.hp + merc.healed((merc.max_hp * percent + 99) / 100), merc.max_hp)



static func snapshot() -> Dictionary:
	return {
		"gold": gold, "contract": contract, "free_merit": free_merit, "report": report, "dev_run": Dev.active(),
		"first_camp": first_camp, "stash": stash, "stash_wear": stash_wear, "seen_events": seen_events,
		"next_statuses": next_statuses, "next_fatigue": next_fatigue, "night_watch": night_watch,
		"reward_percent": reward_percent, "win_gold": win_gold, "skip_wages": skip_wages,
		"calamity": calamity, "edict_shown": edict_shown, "mid_loot": mid_loot, "fallen_log": fallen_log, "heir_pending": heir_pending,
		"fittings": fittings, "fittings_seen": fittings_seen, "goods": goods, "cargo": cargo, "cargo_waiting": cargo_waiting, "consumables": consumables, "chest_consumable": chest_consumable, "chest_way": chest_way, "pouch": pouch, "chest_pouch": chest_pouch, "map_surrenders": map_surrenders, "map_surrenders_act": map_surrenders_act, "flees": flees, "captive": captive, "captives_more": captives_more, "trophies": trophies, "captures": captures, "mercy": mercy, "mercy_act": mercy_act, "mercy_fame": mercy_fame, "spared": spared, "quests": quests, "quest_seq": quest_seq, "broken_deals": broken_deals, "quest_ban_left": quest_ban_left, "guard_towns": guard_towns, "wanted_towns": wanted_towns, "pursuer_towns": pursuer_towns, "duel_wins": duel_wins, "duel_next": duel_next, "duel_best": duel_best, "dirty_done": dirty_done, "quest_fame": quest_fame, "quest_prizes": quest_prizes, "quest_prize_title": quest_prize_title, "grave_taken": grave_taken, "ancient_state": ancient_state, "ruin_next": ruin_next, "ruin_done": ruin_done, "forged": forged, "gottfried_now": gottfried_now, "quest_note": quest_note, "ransom_note": ransom_note, "mid_fitting": mid_fitting, "jackpots": jackpots, "jackpot_acts": jackpot_acts, "shrine_seen": shrine_seen, "masked_met": masked_met, "no_rest_heal": no_rest_heal, "dagger_bonus": dagger_bonus, "rare_pity": rare_pity, "rare_offers": rare_offers, "treasure_clues": treasure_clues, "treasure_finds": treasure_finds, "loot": loot, "loot_fulls": loot_fulls, "loot_sales": loot_sales,
		"duelist": duelist, "big_acts": big_acts, "wage_double_left": wage_double_left, "once_events": once_events,
		"supplies": supplies, "saw_used": saw_used, "chest_found": chest_found, "squares": squares, "elites_slain": elites_slain, "gear_fame": gear_fame, "heirlooms": heirlooms, "named": named,
		"chain": chain, "chains_done": chains_done, "orphan": orphan, "skip_wages_left": skip_wages_left,
		"markup_pending": markup_pending, "final_vulnerable": final_vulnerable, "no_poison": no_poison, "crone_wager": crone_wager, "crone_sight": crone_sight, "shortcuts": shortcuts, "van_loot": van_loot, "beat_second": beat_second,
		"loan": loan, "loan_paid": loan_paid, "loan_overdue": loan_overdue, "cult_kills": cult_kills, "van_with_grick": van_with_grick,
		"limit_hit": limit_hit, "raisable": raisable, "raise_left": raise_left, "blade": blade, "egg": egg, "writ_offers": writ_offers, "crown_offers": crown_offers, "chest_gear_offers": chest_gear_offers, "chest_supply_offers": chest_supply_offers, "war_chest_wins": war_chest_wins, "head_bag_heads": head_bag_heads, "souls": souls, "soul_hp": soul_hp, "spent_supplies": spent_supplies, "helps": helps, "grave_used": grave_used,
		"serpent": serpent, "endless_wave": endless_wave, "endless_rest": endless_rest, "endless_told": endless_told, "smith_master": smith_master, "bullion": bullion, "camp_seen": camp_seen.duplicate(), "smith_forged": smith_forged, "gate_wins": gate_wins, "mirror": mirror,
		"omens": omens, "omen_extra": omen_extra, "omen_lines": omen_lines, "omen_sources": omen_sources, "chest_omen": chest_omen, "pursuit_again": pursuit_again, "true_scenes": true_scenes,
		"books": books, "lender_met": lender_met, "ever_debt": ever_debt,
		"collector_off": collector_off, "collector_beaten": collector_beaten, "debt_closed": debt_closed, "wages_prepaid": wages_prepaid, "collector_visits": collector_visits, "notable_scenes": notable_scenes,
		"loot_step": loot_step, "loot_cool": loot_cool, "loot_counts": loot_counts, "narrate_act": narrate_act,
		"origin": origin, "difficulty": difficulty, "beat_mid": beat_mid,
		"referral": referral, "advance_taken": advance_taken,
		"vows": vows, "broken_vows": broken_vows, "vow_line": vow_line, "fame_bet": fame_bet, "fame_bet_bonus": fame_bet_bonus,
		"notables_hired": notables_hired, "notables_fallen": notables_fallen, "friends_seen": friends_seen, "new_bosses": new_bosses,
		"hearth_pick": hearth_pick, "hearth_met": hearth_met, "farewell_gids": farewell_gids,
		"deeds": deeds, "rumors_told": rumors_told, "tally": tally, "first_run": first_run, "quick": quick, "daily": daily, "play_seconds": play_seconds, "play_key": play_key, "play_battles": play_battles,
		"map": map, "act": act, "map_pos": map_pos, "map_path": map_path, "place": place, "camp_from_site": camp_from_site,
	}



static func restore(saved: Dictionary) -> void:
	dev_run = bool(saved.get("dev_run", false)) or dev_run
	set_purse(saved.get("gold", gold))
	loan = saved.get("loan", 0)
	loan_paid = saved.get("loan_paid", 0)
	loan_overdue = saved.get("loan_overdue", false)
	cult_kills = saved.get("cult_kills", 0)
	van_with_grick = saved.get("van_with_grick", false)
	limit_hit = saved.get("limit_hit", false)
	raisable = saved.get("raisable", [])
	raise_left = int(saved.get("raise_left", 1 if not raisable.is_empty() else 0))
	blade = saved.get("blade", {})
	egg = saved.get("egg", {})
	writ_offers = saved.get("writ_offers", [])

	crown_offers = saved.get("crown_offers", [])
	chest_gear_offers = saved.get("chest_gear_offers", [])
	chest_supply_offers = saved.get("chest_supply_offers", [])
	war_chest_wins = int(saved.get("war_chest_wins", 0))

	head_bag_heads = int(saved.get("head_bag_heads", 0))

	souls = int(saved.get("souls", 0))
	soul_hp = int(saved.get("soul_hp", 0))
	spent_supplies = saved.get("spent_supplies", [])
	helps = saved.get("helps", [])
	grave_used = saved.get("grave_used", false)
	books = saved.get("books", { "act": {}, "run": {}, "last": {}, "last_act": -1, "show_last": false, "start": gold })
	lender_met = saved.get("lender_met", false)
	ever_debt = saved.get("ever_debt", gold < 0)
	collector_off = saved.get("collector_off", -1)
	collector_beaten = saved.get("collector_beaten", false)
	debt_closed = saved.get("debt_closed", false)
	wages_prepaid = saved.get("wages_prepaid", false)
	collector_visits = saved.get("collector_visits", 0)
	notable_scenes = saved.get("notable_scenes", {})
	narrate_act = saved.get("narrate_act", -1)
	loot_step = saved.get("loot_step", 0)
	loot_cool = saved.get("loot_cool", false)
	loot_counts = saved.get("loot_counts", { "gear": 0, "material": 0 })
	vows = saved.get("vows", [])
	broken_vows = saved.get("broken_vows", [])
	vow_line = saved.get("vow_line", "")

	fame_bet = String(saved.get("fame_bet", ""))
	fame_bet_bonus = float(saved.get("fame_bet_bonus", 0.0))

	ransom_note = str(saved.get("ransom_note", ""))
	notables_hired = saved.get("notables_hired", [])
	notables_fallen = saved.get("notables_fallen", [])
	friends_seen = saved.get("friends_seen", [])

	hearth_pick = String(saved.get("hearth_pick", ""))
	hearth_met = bool(saved.get("hearth_met", false))
	farewell_gids = Array(saved.get("farewell_gids", [])) if saved.get("farewell_gids") is Array else []
	new_bosses = saved.get("new_bosses", [])
	deeds = saved.get("deeds", [])
	rumors_told = saved.get("rumors_told", [])
	tally = saved.get("tally", Tally.fresh())

	play_seconds = float(saved.get("play_seconds", 0.0))
	play_key = String(saved.get("play_key", ""))
	play_battles = saved.get("play_battles", []) if saved.get("play_battles") is Array else []
	play_clock_on = true
	first_run = saved.get("first_run", false)
	quick = bool(saved.get("quick", false))
	daily = Dictionary(saved.get("daily", {})).duplicate(true)
	if daily.has("rules"):
		daily["rules"] = Daily.live_rules(daily["rules"])
	map = saved.get("map", {})
	act = saved.get("act", 0)
	map_pos = saved.get("map_pos", [-1, 0])
	map_path = saved.get("map_path", [])
	place = saved.get("place", "camp")
	camp_from_site = saved.get("camp_from_site", false)
	contract = saved.get("contract", {})
	free_merit = saved.get("free_merit", 0)
	report = saved.get("report", "")
	first_camp = saved.get("first_camp", true)
	stash = saved.get("stash", [])
	stash_wear = saved.get("stash_wear", {})
	seen_events = saved.get("seen_events", [])
	next_statuses = saved.get("next_statuses", {})
	next_fatigue = saved.get("next_fatigue", 0)
	night_watch = saved.get("night_watch", false)
	reward_percent = saved.get("reward_percent", 0)
	win_gold = saved.get("win_gold", 0)
	skip_wages = saved.get("skip_wages", false)
	calamity = saved.get("calamity", calamity)
	edict_shown = saved.get("edict_shown", false)
	mid_loot = saved.get("mid_loot", "")
	# 「革の札入れ」（1/1 に少しだけ出て、すぐ無くした仕込み）は「留め金」に替える
	fittings = saved.get("fittings", []).map(func(id): return "clasp" if id == "card_case" else id)

	fittings_seen = saved.get("fittings_seen", fittings.duplicate())
	goods = saved.get("goods", [])
	cargo = saved.get("cargo", [])
	cargo_waiting = saved.get("cargo_waiting", [])
	consumables = saved.get("consumables", [])

	pouch = Array(saved.get("pouch", [])).filter(func(id): return Pouch.ITEMS.has(String(id))).slice(0, Pouch.LIMIT + 1)
	chest_pouch = String(saved.get("chest_pouch", ""))
	map_surrenders = int(saved.get("map_surrenders", 0))
	map_surrenders_act = int(saved.get("map_surrenders_act", 0))
	chest_consumable = saved.get("chest_consumable", "")
	chest_way = String(saved.get("chest_way", ""))
	flees = saved.get("flees", 0)
	captive = saved.get("captive", {})
	captives_more = saved.get("captives_more", [])
	trophies = saved.get("trophies", [])
	captures = saved.get("captures", 0)
	mercy = saved.get("mercy", {})
	mercy_act = saved.get("mercy_act", -1)
	mercy_fame = saved.get("mercy_fame", 0)
	spared = saved.get("spared", 0)

	quests = saved.get("quests", [])
	quest_seq = saved.get("quest_seq", 0)
	broken_deals = 0  # 「口約束を破った団」は無くしたので、前のセーブの分も消す
	quest_ban_left = saved.get("quest_ban_left", 0)
	guard_towns = saved.get("guard_towns", 0)
	wanted_towns = int(saved.get("wanted_towns", 0))
	pursuer_towns = saved.get("pursuer_towns", 0)
	duel_wins = saved.get("duel_wins", 0)
	duel_next = saved.get("duel_next", false)
	duel_best = saved.get("duel_best", 0)
	dirty_done = saved.get("dirty_done", [])
	quest_fame = saved.get("quest_fame", 0)
	quest_prizes = saved.get("quest_prizes", [])
	quest_prize_title = saved.get("quest_prize_title", "")

	grave_taken = saved.get("grave_taken", [])
	ancient_state = saved.get("ancient_state", "")
	ruin_next = saved.get("ruin_next", false)
	ruin_done = saved.get("ruin_done", false)
	forged = saved.get("forged", [])
	gottfried_now = saved.get("gottfried_now", false)
	quest_note = saved.get("quest_note", "")
	mid_fitting = saved.get("mid_fitting", "")
	jackpots = saved.get("jackpots", [])
	jackpot_acts = saved.get("jackpot_acts", [])
	shrine_seen = saved.get("shrine_seen", [])
	masked_met = saved.get("masked_met", false)
	no_rest_heal = saved.get("no_rest_heal", false)
	dagger_bonus = saved.get("dagger_bonus", 0)
	rare_pity = saved.get("rare_pity", 0)
	rare_offers = saved.get("rare_offers", [])
	treasure_clues = saved.get("treasure_clues", 0)
	treasure_finds = saved.get("treasure_finds", 0)

	loot = int(saved.get("loot", 0))
	loot_fulls = int(saved.get("loot_fulls", 0))
	loot_sales = int(saved.get("loot_sales", 0))
	duelist = saved.get("duelist", -1)
	big_acts = saved.get("big_acts", [])
	wage_double_left = saved.get("wage_double_left", 0)
	once_events = saved.get("once_events", [])
	chain = saved.get("chain", {})
	chains_done = saved.get("chains_done", [])
	orphan = saved.get("orphan", false)
	skip_wages_left = saved.get("skip_wages_left", 0)
	markup_pending = saved.get("markup_pending", 0)
	final_vulnerable = saved.get("final_vulnerable", 0)
	no_poison = saved.get("no_poison", false)
	crone_wager = saved.get("crone_wager", false)
	crone_sight = saved.get("crone_sight", {})
	shortcuts = int(saved.get("shortcuts", 0))
	supplies = saved.get("supplies", [])
	van_loot = saved.get("van_loot", "")
	beat_second = saved.get("beat_second", false)
	serpent = saved.get("serpent", false)

	endless_wave = int(saved.get("endless_wave", 0))
	endless_rest = bool(saved.get("endless_rest", false))

	endless_told = saved.get("endless_told", []).duplicate() if saved.get("endless_told") is Array else Endless.told_before(endless_wave)

	smith_master = bool(saved.get("smith_master", false))
	bullion = int(saved.get("bullion", 0))
	camp_seen = Dictionary(saved.get("camp_seen", {})).duplicate() if saved.get("camp_seen") is Dictionary else {}
	smith_forged = String(saved.get("smith_forged", ""))
	gate_wins = saved.get("gate_wins", [])
	mirror = saved.get("mirror", {})
	omens = saved.get("omens", 0)
	omen_extra = saved.get("omen_extra", 0)
	omen_lines = saved.get("omen_lines", [])
	omen_sources = saved.get("omen_sources", [])
	chest_omen = saved.get("chest_omen", "")
	pursuit_again = saved.get("pursuit_again", false)
	true_scenes = saved.get("true_scenes", [])
	saw_used = saved.get("saw_used", false)
	squares = saved.get("squares", 0)
	elites_slain = saved.get("elites_slain", 0)
	gear_fame = saved.get("gear_fame", 0)
	heirlooms = saved.get("heirlooms", [])
	named = saved.get("named", [])
	chest_found = saved.get("chest_found", "")
	fallen_log = saved.get("fallen_log", [])
	heir_pending = Array(saved.get("heir_pending", []))
	origin = saved.get("origin", Origins.DEFAULT)
	difficulty = saved.get("difficulty", 0)
	beat_mid = saved.get("beat_mid", false)
	referral = saved.get("referral", false)
	advance_taken = saved.get("advance_taken", false)

	Supplies.ensure_origin_supply()



static func _treasure_ok(id: String, grade: String) -> bool:
	var rarity: String = Supplies.SUPPLIES[id]["rarity"]
	if rarity not in [Supplies.NORMAL, Supplies.RARE, Supplies.EPIC, Supplies.BOSS]:
		return false
	return Grades.of_supply(id) == grade and id not in supplies and Records.supply_open(id) and Supplies.path_ok(id)


# ★3以上で育った傭兵が倒れたら、次の町に弟子が来る（倒れた者の戦功の合計の 75%）
const HEIR_TIER:= 3
const HEIR_PERCENT:= 75


static func note_heir(merc: Merc) -> void:
	if merc == null or merc.tier < HEIR_TIER or merc.escort or merc.undead or merc.notable != "":
		return
	heir_pending.append({ "name": merc.called(), "merit": merc.lifetime_merit() * HEIR_PERCENT / 100 })
