class_name Lessons
extends RefCounted













const COMMON:= Grades.COMMON
const FINE:= Grades.FINE
const RARE:= Grades.RARE


const CARDS:= {

	"tg_ukemi": { "grade": COMMON },
	"tg_first_aid": { "grade": COMMON },
	"tg_spirit": { "grade": COMMON },
	"tg_step_out": { "grade": COMMON },
	"tg_feint": { "grade": COMMON },
	"tg_shield_split": { "grade": FINE },
	"tg_second_cut": { "grade": FINE },
	"tg_all_in": { "grade": FINE },
	"tg_watch_learn": { "grade": FINE },
	"tg_war_cry": { "grade": RARE },
	"tg_flash": { "grade": RARE },
	"tg_hold_on": { "grade": RARE },

	"lesson_read": { "grade": FINE },
	"lesson_reckless": { "grade": FINE },
	"lesson_stance": { "grade": FINE },
	"lesson_stand": { "grade": FINE },
	"lesson_cry": { "grade": RARE },
	"lesson_command": { "grade": RARE },

	"tg_read_breath": { "grade": COMMON },
	"tg_shout": { "grade": COMMON },
	"tg_over_shoulder": { "grade": FINE },
	"tg_back_to_back": { "grade": COMMON },
	"tg_whistle": { "grade": FINE },
	"tg_all_out": { "grade": RARE },

	"tg_shove": { "grade": COMMON },
	"tg_rope": { "grade": COMMON },
	"tg_disrupt": { "grade": FINE },
	"tg_first_in": { "grade": FINE },

	"tg_taster": { "grade": FINE },
	"tg_exploit": { "grade": COMMON },
	"tg_blind_powder": { "grade": COMMON },
	"tg_melee": { "grade": FINE },

	"tg_nio": { "grade": FINE },
	"tg_prepare": { "grade": COMMON },
	"tg_shield_throw": { "grade": COMMON },

	"tg_bleed": { "grade": COMMON },
	"tg_death_line": { "grade": FINE },
	"tg_defiance": { "grade": RARE },
	"tg_sacrifice": { "grade": FINE },

	"tg_lean_fence": { "grade": COMMON, "line": "工兵" },
	"tg_kick_trap": { "grade": FINE, "line": "工兵" },
	"tg_spark": { "grade": COMMON, "line": "工兵" },

	"tg_seasoned": { "grade": FINE },
	"tg_youth": { "grade": COMMON },
	"tg_elder_back": { "grade": RARE },

	"tg_force": { "grade": FINE },
	"tg_run_around": { "grade": COMMON },
	"tg_breather": { "grade": COMMON },
	"tg_finish": { "grade": RARE },

	"tg_fresh_start": { "grade": COMMON },
	"tg_set_aside": { "grade": COMMON },
	"tg_fumble": { "grade": COMMON },
}


const RARE_TIER:= 3

const MAX_PER_MERC:= 2

const DOJO_SIZE:= 4
const DOJO_USES:= 2

const GRADE_ODDS:= [[60, 32, 8], [50, 36, 14], [40, 40, 20], [40, 40, 20]]


const GOLD_PRICES:= { COMMON: 60, FINE: 120, RARE: 225 }

const FITTING_COST:= 2
const FITTING_MIN_GRADES:= { COMMON: Grades.GOOD, FINE: FINE, RARE: RARE }
const MERIT_COSTS:= { COMMON: 2, FINE: 3, RARE: 5 }

const PAY_GOLD:= "gold"
const PAY_FITTINGS:= "fittings"
const PAY_GEAR:= "gear"
const PAY_MERIT:= "merit"
const PAY_KINDS:= [PAY_GOLD, PAY_FITTINGS, PAY_GEAR, PAY_MERIT]

const DOJO_ICON:= "ui/dojo"
const MARK_ICON:= "card_taught"


static func ids() -> Array:
	return CARDS.keys()


static func card_path(id: String) -> String:
	return Paths.card_path(id)


static func card(id: String) -> CardData:
	return load(card_path(id)) as CardData


static func card_name(id: String) -> String:
	var data:= card(id)
	return data.shown_name() if data != null else id



static func is_taught(id_or_path: String) -> bool:
	return CARDS.has(id_or_path.get_file().get_basename())


static func grade_of(id: String) -> String:
	return CARDS.get(id, {}).get("grade", COMMON)



static func line_of(id: String) -> String:
	return CARDS.get(id, {}).get("line", "")



static func is_open(id: String) -> bool:
	return line_of(id) == "" or Records.line_open(line_of(id))



static func lock_text(id: String) -> String:
	return Records.line_lock_text(line_of(id)) if line_of(id) != "" else ""



static func pool(grade: String = "") -> Array:
	return ids().filter(func(id): return is_open(id) and (grade == "" or grade_of(id) == grade))



static func roll_grade(act: int = -1) -> String:
	var odds: Array = GRADE_ODDS[clampi(Run.act if act < 0 else act, 0, GRADE_ODDS.size() - 1)]
	var roll:= randi() % 100
	if roll < odds[0]:
		return COMMON
	return FINE if roll < odds[0] + odds[1] else RARE



static func roll(count: int, grade: String = "", exclude: Array = [], act: int = -1) -> Array:
	var chosen:= []
	for attempt in 80:
		if chosen.size() >= count:
			break
		var wanted:= grade if grade != "" else roll_grade(act)
		var candidates: Array = pool(wanted).filter(func(id): return id not in chosen and id not in exclude)
		if candidates.is_empty():
			candidates = pool(grade).filter(func(id): return id not in chosen and id not in exclude)
		if candidates.is_empty():
			break
		chosen.append(candidates.pick_random())
	return chosen





static func held_count(merc: Merc) -> int:
	var count:= 0
	for path in merc.cards:
		if is_taught(path):
			count += int(merc.cards[path])
	return count



static func learn_block(merc: Merc, id: String) -> String:
	if merc == null:
		return L.t("lesson.block.pick")
	if merc.undead:
		return L.t("lesson.block.undead")
	if grade_of(id) == RARE and merc.tier < RARE_TIER:
		return L.t("lesson.block.rare", { "tier": RARE_TIER })
	if held_count(merc) >= MAX_PER_MERC:
		return L.tn("lesson.block.full", MAX_PER_MERC)
	return ""



static func teach(merc: Merc, id: String) -> void:
	merc.learned.append(id)
	merc.refresh_cards()





static func dojo(node: Dictionary) -> Dictionary:
	if not node.has("dojo") or not (node["dojo"] is Dictionary):
		node["dojo"] = { "cards": roll(DOJO_SIZE), "used": 0 }
	return node["dojo"]



static func here() -> Dictionary:
	var town:= Market.town()
	return dojo(town) if not town.is_empty() else {}



static func uses_left(state: Dictionary) -> int:
	return maxi(DOJO_USES - int(state.get("used", 0)), 0)



static func gold_price(id: String) -> int:
	var price: int = GOLD_PRICES.get(grade_of(id), 60)
	price = Daily.haggled(price * (100 + Run.town_markup()) / 100, "lesson", id)
	return Run.with_credit(Run.quick_cost(Run.shop_markup(price)))



static func merit_cost(id: String) -> int:
	return int(MERIT_COSTS.get(grade_of(id), 3))



static func fitting_min_grade(id: String) -> String:
	return FITTING_MIN_GRADES.get(grade_of(id), Grades.GOOD)



static func gear_grade(id: String) -> String:
	return grade_of(id)



static func fittings_to_pay(id: String = "") -> Array:
	var floor_at: int = Grades.ORDER.find(fitting_min_grade(id)) if id != "" else 0
	var sorted: Array = Run.fittings.filter(func(one): return Grades.ORDER.find(Fittings.grade_of(one)) >= floor_at)
	if sorted.size() < FITTING_COST:
		return []
	sorted.sort_custom(func(a, b): return Fittings.sell_price(a) < Fittings.sell_price(b))
	return sorted.slice(0, FITTING_COST)



static func gear_to_pay(lesson: String = "") -> String:
	var best:= ""
	for id in Run.stash:

		if Equipment.bound(id):
			continue
		if lesson != "" and Grades.of_item(id) != gear_grade(lesson):
			continue
		if best == "" or Equipment.sell_price(id) < Equipment.sell_price(best):
			best = id
	return best



static func pay_block(kind: String, merc: Merc, id: String) -> String:
	match kind:
		PAY_GOLD:
			if Vows.active("no_buy"):
				return Vows.vow_name("poverty")
			if not Run.can_afford(gold_price(id)):
				return L.t("lesson.pay_block.gold")
		PAY_FITTINGS:
			if fittings_to_pay(id).is_empty():
				if grade_of(id) == COMMON:
					return L.tn("lesson.pay_block.fittings", FITTING_COST)
				return L.tn("lesson.pay_block.fittings_graded", FITTING_COST, { "grade": Grades.grade_name(fitting_min_grade(id)) })
		PAY_GEAR:
			if gear_to_pay(id) == "":
				return L.t("lesson.pay_block.gear_graded", { "grade": Grades.grade_name(gear_grade(id)) })
		PAY_MERIT:
			if merc == null or (merc.merit < merit_cost(id) and not Dev.free_merit()):
				return L.t("lesson.pay_block.merit", { "n": merit_cost(id) })
	return ""



static func pay_text(kind: String, id: String) -> String:
	match kind:
		PAY_GOLD:
			return L.t("lesson.pay.gold", { "n": gold_price(id) })
		PAY_FITTINGS:
			var fits:= fittings_to_pay(id)
			if not fits.is_empty():
				return L.t("lesson.pay.fittings_named", { "items": L.t("card.dot").join(fits.map(func(one): return Fittings.fitting_name(one))) })
			if grade_of(id) == COMMON:
				return L.t("lesson.pay.fittings")
			return L.t("lesson.pay.fittings_graded", { "grade": Grades.grade_name(fitting_min_grade(id)) })
		PAY_GEAR:
			var gear:= gear_to_pay(id)
			return L.t("lesson.pay.gear_named", { "item": Equipment.item_name(gear), "grade": Grades.grade_name(gear_grade(id)) }) if gear != "" else L.t("lesson.pay.gear_graded", { "grade": Grades.grade_name(gear_grade(id)) })
		PAY_MERIT:
			return L.t("lesson.pay.merit", { "n": merit_cost(id) })
	return ""



static func learn_at(state: Dictionary, index: int, merc: Merc, kind: String) -> bool:
	var cards: Array = state.get("cards", [])
	if index < 0 or index >= cards.size() or cards[index] == "" or uses_left(state) <= 0:
		return false
	var id: String = cards[index]
	if learn_block(merc, id) != "" or pay_block(kind, merc, id) != "":
		return false
	match kind:
		PAY_GOLD:
			Run.spend("dojo", gold_price(id))
		PAY_FITTINGS:
			for one in fittings_to_pay(id):
				Run.fittings.erase(one)
		PAY_GEAR:
			Run.stash.erase(gear_to_pay(id))
		PAY_MERIT:
			if not Dev.free_merit():
				merc.merit -= merit_cost(id)
	teach(merc, id)
	cards[index] = ""
	state["used"] = int(state.get("used", 0)) + 1
	return true





static func codex_entries() -> Array:
	var list:= []
	for id in ids():
		var data:= card(id)
		if data == null:
			continue
		var art:= CardView.art_path(data)
		list.append({
			"group": "教わる技", "name": data.shown_name(), "tier": 0, "max_hp": 0, "grade": grade_of(id), "ref": "taught:" + id,
			"image": art if art != "" else "res://images/ui/merchant.png", "size": Vector2(150, 100), "pattern": [],
			"known": is_open(id), "lock": lock_text(id),
			"summary": L.t("lesson.codex.summary", { "grade": Grades.grade_name(grade_of(id)), "cost": data.cost }),
			"plain": "%s\n\n%s" % [data.describe_for_tier(0), where_text(id)],

			"tabs": [{ "title": L.t("lesson.codex.tab"), "text": where_text(id), "card_groups": [{ "title": "", "cards": [{ "path": card_path(id), "tier": 1 }] }] }],
		})
	return list



static func where_text(id: String) -> String:
	var parts: PackedStringArray = [L.t("lesson.where.dojo")]
	if id in Events.LESSONS:
		parts.append(L.t("lesson.where.master"))
	else:
		parts.append(L.t("lesson.where.event"))
	var rule:= L.t("lesson.where.rare", { "tier": RARE_TIER }) if grade_of(id) == RARE else ""
	return L.t("lesson.where.text", { "places": L.t("card.dot").join(parts), "n": MAX_PER_MERC, "rule": rule })







const CHANGE_PATH_PRICE:= 90
const CHANGE_LINE_PRICE:= 150

const CHANGE_PER_TOWN:= 1

const CHANGE_MIN_TIER:= 2



static func same_line_change(merc: Merc, path_id: String) -> bool:
	return Paths.PATHS[path_id]["line"] == merc.line()



static func change_price(merc: Merc, path_id: String) -> int:
	var price: int = (CHANGE_PATH_PRICE if same_line_change(merc, path_id) else CHANGE_LINE_PRICE) * merc.tier
	price = price * (100 + Run.town_markup()) / 100
	return Run.with_credit(Run.quick_cost(Run.shop_markup(price)))



static func changes_left(state: Dictionary) -> int:
	return maxi(CHANGE_PER_TOWN - int(state.get("changed", 0)), 0)



static func change_block(merc: Merc) -> String:
	if merc == null:
		return L.t("lesson.block.pick")
	if merc.undead:
		return L.t("lesson.change.block_undead")

	if DeadBand.is_necromancer(merc):
		return L.t("dead470.block.change")

	if merc.line() == MercTypes.SPECIAL_LINE or DragonEgg.is_dragon(merc):
		return L.t("special.block.change")
	if merc.escort:
		return L.t("lesson.change.block_escort")
	if merc.tier < CHANGE_MIN_TIER:
		return L.t("lesson.change.block_tier", { "tier": CHANGE_MIN_TIER })
	if Notables.stat(merc, "no_promote") > 0:
		return L.t("lesson.change.block_notable")
	return ""




static func change_targets(merc: Merc) -> Array:
	var lines: Array = [merc.line()]
	var found:= []
	for line in lines:
		for path_id in Paths.for_line(line):
			if path_id != merc.effective_path():
				found.append(path_id)
	return found



static func change_pay_block(merc: Merc, path_id: String) -> String:
	if Vows.active("no_buy"):
		return Vows.vow_name("poverty")
	if not Run.can_afford(change_price(merc, path_id)):
		return L.t("lesson.pay_block.gold")
	return ""



static func change_losses(merc: Merc, path_id: String) -> Dictionary:
	var names:= []
	for id in merc.picked_cards:
		var data:= load(Paths.card_path(id)) as CardData
		names.append(data.shown_name() if data != null else id)
	var tech:= Techniques.technique_name(merc.technique) if merc.technique != "" else ""
	var perk_names: Array = merc.perks.map(func(id): return Perks.perk_name(id))

	var copy:= SaveGame.unpack_merc(SaveGame.pack_merc(merc).duplicate(true))
	var fits: Array = copy.change_path(path_id)
	return { "cards": names, "technique": tech, "perks": perk_names, "fittings": fits, "base_change": not same_line_change(merc, path_id) }



static func change_here(merc: Merc, path_id: String):
	var state:= here()
	if state.is_empty() or changes_left(state) <= 0 or change_block(merc) != "" or path_id not in change_targets(merc) or change_pay_block(merc, path_id) != "":
		return null
	Run.spend("dojo", change_price(merc, path_id))
	state["changed"] = int(state.get("changed", 0)) + 1
	var lost: Array = merc.change_path(path_id)

	SaveGame.strip_unwearable(merc)
	return lost



static func path_label(path_id: String) -> String:
	return L.t("lesson.change.path_label", { "path": Paths.path_name(path_id), "line": MercTypes.line_name(Paths.PATHS[path_id]["line"]) })
