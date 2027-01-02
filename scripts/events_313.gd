class_name Ev313
extends RefCounted























const RUST_DAGGER:= "wp_rust_dagger"
const GOLDEN_IDOL:= "sp_golden_idol"
const RED_MASK:= "sp_red_mask"
const DRIED_MUSHROOM:= "sp_dried_mushroom"
const BLOOD_SIP:= "ev_blood_sip"
const MIST_BODY:= "ev_mist_body"

const SINKING_LIMIT:= 3
const AFTERMATH_PERCENT:= 5
const TATTOO_PERCENT:= 5
const PAIN_PERCENT:= 2
const FROZEN_WEAK:= 1
const DEAD_VOICE_WEAK:= 1
const PARASITE_PERCENT:= 10

const SHRINE_CHANCE:= 25

const SCAV_CHANCES:= [25, 50, 75]
const SCAV_GOLD:= 40

const BLOOD_BASE:= 10
const BLOOD_STEP:= 5

const ARENA_GOLD:= 100
const ARENA_MERIT:= 1

const OFFER_BASIC:= 10
const OFFER_PATH:= 25
const OFFER_RARE_MAX_HP:= 10

const COMBO_CARDS:= ["rgv_pass_venom", "rgd_gouge", "ax_split_open"]

const JUNK_IDS:= ["junk_frozen_fingers", "junk_curse_tattoo", "junk_dead_voice", "junk_aftermath", "junk_doubt", "junk_shackle",
	"junk_sinking_heart", "junk_pain", "junk_parasite"]

const OLD_JUNK:= { "nightmare": ["nightmares", Merc.NIGHTMARE_CARD], "burden": ["burdens", Merc.BURDEN_CARD], "dread": ["dreads", Merc.DREAD_CARD],
	"bond": ["bonds", Merc.BOND_CARD] }




static func junk_path(id: String) -> String:
	return OLD_JUNK[id][1] if OLD_JUNK.has(id) else Paths.card_path(id)


static func junk_card(id: String) -> CardData:
	var path:= junk_path(id)
	return load(path) as CardData if ResourceLoader.exists(path) else null


static func junk_name(id: String) -> String:
	var card:= junk_card(id)
	return card.shown_name() if card != null else id



static func add_junk(merc: Merc, id: String, n: int = 1) -> void:
	if merc == null or n <= 0:
		return
	if OLD_JUNK.has(id):
		var field: String = OLD_JUNK[id][0]
		merc.set(field, int(merc.get(field)) + n)
	elif ResourceLoader.exists(Paths.card_path(id)):
		merc.junk[id] = int(merc.junk.get(id, 0)) + n
	merc.refresh_cards()



static func on_junk_gone(merc: Merc, id: String) -> void:
	if id == "junk_parasite":
		merc.add_max_hp(-maxi((merc.max_hp * PARASITE_PERCENT + 99) / 100, 1))



static func is_junk_path(path: String) -> bool:
	var card:= load(path) as CardData if ResourceLoader.exists(path) else null
	return card != null and (card.scar or card.junk != "" or card.unplayable)



static func drop_junk(merc: Merc, path: String) -> bool:
	var id:= path.get_file().get_basename()
	if merc.junk.has(id):
		merc.junk[id] = int(merc.junk[id]) - 1
		if int(merc.junk[id]) <= 0:
			merc.junk.erase(id)
		on_junk_gone(merc, id)
	else:
		var done:= false
		for key in OLD_JUNK:
			if OLD_JUNK[key][1] == path and int(merc.get(OLD_JUNK[key][0])) > 0:
				merc.set(OLD_JUNK[key][0], int(merc.get(OLD_JUNK[key][0])) - 1)
				done = true
				break
		if not done and path == Merc.WOUND_CARD and merc.wounds > 0:
			merc.wounds -= 1
			done = true
		if not done:
			return false
	merc.refresh_cards()
	return true



static func remove_card(merc: Merc, path: String) -> bool:
	if is_junk_path(path):
		return drop_junk(merc, path)
	return merc.prune(path)



static func junk_list(party: Array) -> PackedStringArray:
	var names: PackedStringArray = []
	for merc in party:
		for path in merc.cards:
			if path != Merc.WOUND_CARD and is_junk_path(path):
				var name: String = (load(path) as CardData).shown_name()
				if name not in names:
					names.append(name)
	return names


static func has_junk(party: Array) -> bool:
	return not junk_list(party).is_empty()





static func is_basic(merc: Merc, path: String) -> bool:
	return MercTypes.base_cards(merc.line()).has(path)


static func is_technique(path: String) -> bool:
	return path.get_file().begins_with("tech_")



static func path_pool(merc: Merc) -> Array:
	var ids: Array = []

	if DragonEgg.is_dragon(merc):
		return ids
	if merc.path != "" and Paths.PATHS.has(merc.path):
		ids.append_array(Paths.PATHS[merc.path]["cards"])

	ids.append_array(Paths.LINE_CARDS.get(merc.line(), []))
	var found: Array = []
	for id in ids:
		if id not in found and ResourceLoader.exists(Paths.card_path(id)):
			found.append(id)
	return found



static func offer_for(merc: Merc, n: int, context: Dictionary) -> Array:
	if merc == null:
		return []
	var key:= "offer_%d_%s" % [n, merc.display_name]
	# n が 0 以下：その傭兵の道と系統のカード全部（持っている物と必殺技は除く）から選ばせる
	if n <= 0:
		if not context.has(key):
			context[key] = path_pool(merc).filter(func(id): return not merc.cards.has(Paths.card_path(id)) and not is_technique(Paths.card_path(id)))
		return context[key]
	if not context.has(key):
		var pool: Array = path_pool(merc).filter(func(id): return not merc.cards.has(Paths.card_path(id)))

		pool = learn_order(pool)

		var combo: Array = []
		if n >= Paths.OFFER_COUNT and merc.path != "":
			combo = Remake.combo_offer(merc, merc.path).filter(func(id): return not merc.cards.has(Paths.card_path(id)) and id not in pool.slice(0, n - 1))

		context[key] = Remake.event_offer(merc, pool.slice(0, n - combo.size())) + combo
	return context[key]



# カードを変える先の候補（同じ道・系統のカードから n 枚。持っている物は除く）
static func transform_offer(merc: Merc, n: int) -> Array:
	var pool: Array = path_pool(merc).filter(func(id): return not merc.cards.has(Paths.card_path(id)))
	return learn_order(pool).slice(0, n)


static func learn_order(pool: Array) -> Array:
	var left: Array = pool.duplicate()
	var ordered: Array = []
	while not left.is_empty():
		var total:= 0
		var weights: Array = []
		for id in left:
			var weight: int = Paths.offer_weight(id)
			weights.append(maxi(weight, 1))
			total += maxi(weight, 1)
		var roll:= randi() % maxi(total, 1)
		for i in left.size():
			roll -= weights[i]
			if roll < 0:
				ordered.append(left[i])
				left.remove_at(i)
				break
	return ordered



static func card_ok(rule: String, merc: Merc, path: String) -> bool:
	if not merc.cards.has(path):
		return false
	var junk:= is_junk_path(path)
	match rule:
		"remove", "offering":
			return junk or merc.can_prune(path)
		"transform":
			return not junk and not is_basic(merc, path) and not is_technique(path) and merc.can_prune(path) and not path_pool(merc).is_empty()
		"copy":
			return not junk and not is_basic(merc, path) and not is_technique(path)
		"innate":
			var card:= merc.card_data(path)
			return not junk and not card.innate and merc.innate_cards.count(path) < int(merc.cards[path])
		"leave":
			return not junk and not is_technique(path) and merc.can_prune(path)
		"fit_common", "fit_fine":
			return not junk and merc.fitting_on(path) == "" and random_fitting(rule.get_slice("_", 1), merc.card_data(path)) != ""
	return true



static func card_entries(choice: Dictionary, context: Dictionary) -> Array:
	var spec: Dictionary = choice.get("card_pick", {})
	var rule: String = spec.get("rule", "remove")
	var entries: Array = []
	if rule == "transform" and context.has("transform_offer"):
		for id in context["transform_offer"]:
			entries.append({ "merc": context["transform_from"]["merc"], "id": id })
		return entries
	match String(spec.get("from", "party")):
		"offer":
			var merc = context.get("p")
			if merc == null:
				return []
			for id in offer_for(merc, int(spec.get("offer", 3)), context):
				entries.append({ "merc": merc, "id": id })
			return entries
		"fall":
			return context.get("fall", [])
		"p":
			if context.get("p") == null:
				return []
			for path in context["p"].cards:
				if card_ok(rule, context["p"], path):
					entries.append({ "merc": context["p"], "path": path })
			return entries
	for merc in context.get("party", []):
		for path in merc.cards:
			if card_ok(rule, merc, path):
				entries.append({ "merc": merc, "path": path })
	return entries



static func entry_card(entry: Dictionary) -> CardData:
	if entry.has("id"):
		return load(Paths.card_path(entry["id"])) as CardData
	return entry["merc"].card_data(entry["path"])


static func entry_name(entry: Dictionary) -> String:
	var card:= entry_card(entry)
	return card.shown_name() if card != null else ""




static func card_pick_ok(choice: Dictionary, merc: Merc, context: Dictionary) -> bool:
	if not choice.has("card_pick") or String(choice["card_pick"].get("from", "party")) not in ["p", "offer"]:
		return true
	var had:= context.has("p")
	var saved = context.get("p")
	context["p"] = merc
	var ok:= not card_entries(choice, context).is_empty()
	if had:
		context["p"] = saved
	else:
		context.erase("p")
	return ok



static func card_block(choice: Dictionary, context: Dictionary) -> String:
	if not choice.has("card_pick"):
		return ""
	var spec: Dictionary = choice["card_pick"]
	var from: String = spec.get("from", "party")
	if from in ["p", "offer"]:

		if context.get("p") != null:
			return "" if not card_entries(choice, context).is_empty() else L.t("e313.block.no_card")
		var saved = context.get("p")
		for merc in Events.pick_pool(choice, context):
			context["p"] = merc
			var ok:= not card_entries(choice, context).is_empty()
			if ok:
				context.erase("p")
				return ""
		context.erase("p")
		if saved != null:
			context["p"] = saved
		return L.t("e313.block.no_card")
	return "" if not card_entries(choice, context).is_empty() else L.t("e313.block.no_card")



static func random_fitting(grade: String, card: CardData, merc: Merc = null) -> String:
	if card == null:
		return ""
	var pool: Array = Fittings.FITTINGS.keys().filter(func(id): return Fittings.grade_of(id) == grade and Fittings.circulates(id) \
		and not Fittings.is_junk(id) and Fittings.blocked_reason(id, card) == "" and Fittings.merc_blocked_reason(id, merc) == "")
	return pool.pick_random() if not pool.is_empty() else ""



static func any_fitting(grade: String) -> String:
	var pool: Array = Fittings.FITTINGS.keys().filter(func(id): return Fittings.grade_of(id) == grade and Fittings.circulates(id) and not Fittings.is_junk(id))
	return pool.pick_random() if not pool.is_empty() else ""


static func fit_onto(merc: Merc, path: String, id: String) -> void:
	merc.fittings[Fittings.key_of(path)] = id
	Records.note_fitting(id)
	Fittings.after_fit(merc, path, id)





static func blood_hp(merc: Merc, context: Dictionary) -> int:
	return maxi((merc.max_hp * blood_percent(context) + 99) / 100, 1)


static func blood_percent(context: Dictionary) -> int:
	return BLOOD_BASE + BLOOD_STEP * int(context.get("blood_n", 0))


static func base_attacks(merc: Merc) -> Array:
	return merc.cards.keys().filter(func(path): return is_basic(merc, path) and (load(path) as CardData).damage > 0)



static func pick_ok(rules: Dictionary, merc: Merc, context: Dictionary) -> bool:
	match String(rules.get("e313", "")):
		"blood":
			return merc.hp > blood_hp(merc, context)
		"armored":
			return merc.armor_item != ""
		"heir_tech":
			return can_inherit(merc, String(context.get("heir", {}).get("tech", "")))
		"good_room":
			return not merc.undead and merc.traits.size() < 3 and Traits.enabled

		"good_room_plain":
			return not merc.undead and merc.traits.size() < 3 and Traits.enabled and not Notables.has(merc.notable)
		"base_attack":
			return not base_attacks(merc).is_empty()
		"path":
			return not path_pool(merc).filter(func(id): return not merc.cards.has(Paths.card_path(id))).is_empty()
	return true



static func condition(event_id: String, party: Array) -> bool:
	match event_id:
		"ev_armor_reforge":
			return party.any(func(merc): return merc.armor_item != "")
		"ev_blood_drinkers":
			return party.any(func(merc): return not merc.undead and not base_attacks(merc).is_empty())
		"ev_curse_tattoo":
			return Traits.enabled and party.any(func(merc): return not merc.undead and merc.traits.size() < 3)
		"ev_red_mask_tomb":
			return Run.masked_met
		"ev_idol_priest":
			return GOLDEN_IDOL in Run.supplies
		"ev_golden_idol":
			return GOLDEN_IDOL not in Run.supplies
		"ev_fall":
			return not fall_pool(party).is_empty()
		"ev_master_camp", "ev_lord_library":
			return party.any(func(merc): return pick_ok({ "e313": "path" }, merc, {}))
		"ev_bandit_hoard":
			return true
		"ev_checkpoint":

			return not Run.fittings.is_empty() or party.any(func(merc): return merc.cards.keys().any(func(path): return card_ok("remove", merc, path) or card_ok("transform", merc, path)))
		"shrine_smith":
			return party.any(func(merc): return merc.lost_armor() > 0)
		"shrine_spring":
			return has_junk(party)
		"shrine_fire":
			return party.any(func(merc): return merc.cards.keys().any(func(path): return card_ok("transform", merc, path)))
		"shrine_copyist":
			return party.any(func(merc): return merc.cards.keys().any(func(path): return card_ok("copy", merc, path)))
	return true



static func fall_pool(party: Array) -> Array:
	var found: Array = []
	for merc in party:
		var paths: Array = merc.cards.keys().filter(func(path): return not is_basic(merc, path) and not is_junk_path(path) and not is_technique(path))
		if not paths.is_empty():
			found.append([merc, paths])
	return found




static func shrine_ids() -> Array:
	return Events.EVENTS.keys().filter(func(id): return Events.EVENTS[id].get("shrine", false))



static func shrine_pool(party: Array) -> Array:
	return shrine_ids().filter(func(id): return "%d:%s" % [Run.act, id] not in Run.shrine_seen and condition(id, party))


static func note_shrine(id: String) -> void:
	var mark:= "%d:%s" % [Run.act, id]
	if mark not in Run.shrine_seen:
		Run.shrine_seen.append(mark)


static func is_shrine(id: String) -> bool:
	return Events.EVENTS.get(id, {}).get("shrine", false)



static func retired(id: String) -> bool:
	var event: Dictionary = Events.EVENTS.get(id, {})

	return not event.get("v313", false) and not event.get("shrine", false) and not event.get("special", false) and not event.has("notable")




static func make(event: Dictionary, context: Dictionary, party: Array, tier: int) -> void:
	var event_id: String = context.get("id", "")
	if not event.get("v313", false) and not event.get("shrine", false):
		return
	var taken: Array = party.map(func(merc): return merc.display_name)
	var row: int = clampi(Run.map_pos[0], 0, WorldMap.ROWS - 1)
	var depth: int = WorldMap.depth_at(Run.act, row)
	var cap: int = WorldMap.max_enemies_at(Run.act, row)
	var late: bool = WorldMap.is_late(Run.act)
	for key in event.get("fixed", {}):
		context[key] = event["fixed"][key]
	match event_id:
		"ev_battlefield_dead":
			context["scav"] = 0

			context["scav_fit"] = any_fitting(Fittings.FINE)
			context["scav_item"] = Equipment.roll_graded(Grades.RARE, "", party_line(party))
			var patrol: Dictionary = Contracts.make_fight(tier, Contracts.NORMAL, depth, cap, false, false, "bandit", 0, true)
			patrol["name"] = L.t("e313.fight.patrol")
			context["patrol"] = patrol
		"ev_volunteers":
			for i in 3:
				var recruit: Merc = Vows.make_recruit(taken, 1)
				taken.append(recruit.display_name)
				context["vol%d" % (i + 1)] = recruit
		"ev_forlorn_hope":
			for i in 2:
				var soldier: Merc = Vows.make_recruit(taken, 3)
				taken.append(soldier.display_name)
				context["hope%d" % (i + 1)] = soldier
		"ev_mushrooms":
			var beasts: Dictionary = Contracts.make_fight(tier, Contracts.NORMAL, depth, cap, false, false, "beast", 0, true)
			beasts["name"] = L.t("e313.fight.beasts")
			beasts["supply"] = DRIED_MUSHROOM
			context["beasts"] = beasts
		"ev_masked_bandits":
			Run.masked_met = true
			var masked: Dictionary = Contracts.make_fight(tier, Contracts.DANGEROUS, depth, cap, false, late, "bandit", 0, true)
			masked["name"] = L.t("e313.fight.masked")
			masked["supply"] = RED_MASK
			context["masked"] = masked
		"ev_arena":
			context["prize"] = Equipment.roll_graded(Grades.RARE)
			context["foe1"] = Events.duel_foe(tier)
			context["foe2"] = Events.duel_foe(mini(tier + 1, Contracts.MAX_TIER))
		"ev_hermit_wishes":
			var prizes: Array = Events.free_supplies(Supplies.BOSS)
			context["hermit_prize"] = prizes.pick_random() if not prizes.is_empty() else ""
			context["hermit"] = hermit_fight(context["hermit_prize"])
		"ev_idol_priest":
			var gifts: Array = Events.free_supplies(Supplies.BOSS)
			context["e1"] = gifts.pick_random() if not gifts.is_empty() else ""
		"ev_fall":
			var pool:= fall_pool(party)
			pool.shuffle()
			var picks: Array = []
			for pair in pool.slice(0, 3):
				picks.append({ "merc": pair[0], "path": pair[1].pick_random() })
			context["fall"] = picks
		"ev_dead_sword":
			context["sword"] = Equipment.roll_graded(Grades.MASTER, Equipment.WEAPON)
		"ev_frozen_corpse":
			context["armor"] = Equipment.roll_graded(Grades.RARE, Equipment.ARMOR)
		"ev_snow_march":
			var fit:= any_fitting(Fittings.RARE)
			context["fits"] = [fit] if fit != "" else []
		"ev_checkpoint":
			context["give_fit"] = cheapest_fitting()
		"ev_blood_changer":
			context["blood_n"] = 0
			context["cons"] = random_consumable()
		"shrine_letter":
			context["heir"] = letter_heir(party)

		"ev_armor_reforge":
			context["new_armor"] = Equipment.roll_graded(Grades.RARE, Equipment.ARMOR, party_line(party))
		"shrine_smith":
			context["smith_item"] = Equipment.roll_graded(Grades.FINE, "", party_line(party))




static func party_line(party: Array) -> String:
	var lines: Array = party.filter(func(merc): return merc != null and not merc.escort).map(func(merc): return merc.line())
	return lines.pick_random() if not lines.is_empty() else ""





const HIGHLIGHT_GOLD:= [80, 100, 125]

const HIGHLIGHT_HINTS:= { "fit": "thing", "item": "thing", "supply": "thing", "gold": "thing", "pouch": "thing",
	"recruit": "people", "merit": "people", "trait": "people", "remove": "prayer", "card": "prayer" }




static func highlight(choice: Dictionary, layer: int) -> String:
	var gold_line: int = HIGHLIGHT_GOLD[clampi(layer - 1, 0, HIGHLIGHT_GOLD.size() - 1)]
	for effect in choice.get("effects", []):
		var amount: int = int(effect.get("amount", 0))
		match String(effect["type"]):
			"fit_card", "fit_random":
				if Grades.ORDER.find(String(effect.get("grade", ""))) >= Grades.ORDER.find(Grades.RARE):
					return "fit"
			"fittings":
				return "fit"
			"item", "arena", "scavenge":
				return "item"
			"card_remove":
				if not effect.get("lose", false):
					return "remove"
			"card_offer":
				return "remove"
			"card_innate", "card_copy", "letter":
				return "card"
			"merit":
				if amount >= 3:
					return "merit"
			"promote":
				return "merit"
			"good_traits":
				return "trait"
			"recruit", "recruit_all":
				return "recruit"
			"supply", "battle":
				return "supply"
			"gold":
				if amount >= gold_line:
					return "gold"
			"gamble":
				for win in effect.get("win", []):
					if win["type"] == "gold" and int(win.get("amount", 0)) >= gold_line:
						return "gold"
	return ""



static func event_highlight(event_id: String) -> String:
	var event: Dictionary = Events.EVENTS.get(event_id, {})
	for choice in event.get("choices", []):
		var kind:= highlight(choice, int(event.get("layer", 1)))
		if kind != "":
			return kind
	return ""



static func map_hint(node: Dictionary, party: Array) -> String:
	if node.get("used", false) or party.is_empty():
		return ""
	if not (node.get("plan") is Dictionary):
		var planned: Dictionary = Events.plan(party, WorldMap.luck_of(node))
		if planned.is_empty():
			return ""
		node["plan"] = planned
	var kind:= event_highlight(String(node["plan"].get("id", "")))
	if kind == "":
		return ""
	return L.t("e378.hint", { "hint": L.t("e378.hint." + HIGHLIGHT_HINTS.get(kind, "thing")) })



static func hermit_fight(prize: String) -> Dictionary:
	var calamity: String = Run.calamity if Calamities.CALAMITIES.has(Run.calamity) else Calamities.CALAMITIES.keys()[0]
	var boss: Dictionary = Calamities.CALAMITIES[calamity]["van"]
	var fight:= { "name": L.t("e313.fight.hermit", { "name": L.t(boss["name"]) }), "encounter": boss["encounter"].duplicate(), "skulls": Contracts.DANGEROUS,
		"reward": 0, "merit": 2, "weapons": {}, "leader": boss["leader"], "supply": prize, "fitting": "" }


	var more: Array = []
	for i in fight["encounter"].size():
		var picked:= { "index": i, "crowns": Crowns.roll(fight["encounter"][i], HERMIT_CROWNS) }
		if i == 0:
			fight["elite"] = picked
		else:
			more.append(picked)
	fight["elite_more"] = more
	return fight



const HERMIT_CROWNS:= 2


static func cheapest_fitting() -> String:
	var best:= ""
	for id in Run.fittings:
		if best == "" or Fittings.sell_price(id) < Fittings.sell_price(best):
			best = id
	return best


static func random_consumable() -> String:
	var pool: Array = Consumables.ITEMS.keys().filter(func(id): return Consumables.circulates(id))
	return pool.pick_random() if not pool.is_empty() else ""





# 前の団の形見：前の遠征で倒れた者の必殺技。だれも倒れていなければ、名も知らぬ者の技にする
const HEIR_GRAVES:= 10

static func letter_heir(party: Array) -> Dictionary:
	Records._ensure_loaded()
	var found: Array = []
	for grave in Records.data.get("graves", []):
		if found.size() >= HEIR_GRAVES:
			break
		var tech:= String(grave.get("technique", ""))
		if heir_tech_ok(tech) and party.any(func(merc): return can_inherit(merc, tech)):
			found.append({ "name": String(grave.get("name", "")), "tech": tech })
	if not found.is_empty():
		return found.pick_random()
	var pool: Array = Techniques.TECHNIQUES.keys().filter(func(id): return heir_tech_ok(id) and party.any(func(merc): return can_inherit(merc, id)))
	return { "name": "", "tech": pool.pick_random() } if not pool.is_empty() else {}


static func can_inherit(merc: Merc, tech: String) -> bool:
	return heir_tech_ok(tech) and not merc.undead and not merc.escort and not DragonEgg.is_dragon(merc) and merc.technique != tech and merc.heir_tech == ""


# 骸骨・攻城兵器・柵など、その道の仕組みが無いと使えない技は渡さない
static func heir_tech_ok(id: String) -> bool:
	if not Techniques.TECHNIQUES.has(id) or DeadBand.is_tech(id) or Techniques.TECHNIQUES[id].get("retired", false):
		return false
	var path_id:= String(Techniques.TECHNIQUES[id].get("path", ""))
	if not Paths.PATHS.has(path_id) or Paths.is_special(path_id):
		return false
	return Daily._anyone_can_use(Techniques.card_path(id, Techniques.FIRST_TIER).get_file().get_basename())




static func _who(effect: Dictionary, context: Dictionary) -> String:
	return Events._who_name(effect, context)


static func _card_text(card: CardData) -> String:
	return card.describe_for_tier(1).replace("\n", L.t("event.sep.list")) if card != null else ""



static func costs(effect: Dictionary, context: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var amount: int = int(effect.get("amount", 0))
	match effect["type"]:
		"junk":
			var id: String = effect["id"]
			var junk_c:= junk_card(id)
			var junk_text: String = (junk_c.shown_extra() if junk_c != null and junk_c.shown_extra() != "" else _card_text(junk_c))
			lines.append(L.t("e313.fx.junk" if amount <= 1 else "e313.fx.junk_n", { "who": _who(effect, context), "card": junk_name(id), "n": maxi(amount, 1), "text": junk_text }))
		"armor_cut":
			lines.append(L.t("e313.fx.armor_cut", { "who": _who(effect, context), "n": amount }))
		"no_rest_heal":
			lines.append(L.t("e313.fx.no_rest_heal"))
		"half_gold":
			lines.append(L.t("e313.fx.half_gold", { "gold": maxi(Run.gold, 0) / 2 }))
		"gold_all":
			lines.append(L.t("e313.fx.gold_all", { "gold": maxi(Run.gold, 0) }))
		"blood_pay":
			var payer = context.get("p")
			lines.append(L.t("e313.fx.blood_pay", { "who": _who({ "who": "p" }, context), "n": blood_percent(context), "step": BLOOD_STEP })
				+(L.t("e313.fx.blood_pay_hp", { "hp": blood_hp(payer, context) }) if payer != null else ""))
		"scavenge":
			var step: int = int(context.get("scav", 0))
			if step < SCAV_CHANCES.size():
				lines.append(L.t("e313.fx.scav_risk", { "n": SCAV_CHANCES[step] }))
		"repair_half":
			lines.append(L.t("e313.fx.repair_half", { "n": repair_half_price(context["party"]) }))
		"arena":
			lines.append(L.t("e313.fx.arena", { "who": _who({ "who": "p" }, context) }))
			if int(effect.get("round", 1)) >= 2:
				lines.append(L.t("e313.fx.arena_lose", { "card": junk_name("junk_aftermath") }))
		"card_remove":
			if context.get("card") != null and context["card"].has("path") and context["card"]["path"] == Paths.card_path("junk_parasite"):
				lines.append(L.t("e313.fx.parasite", { "n": PARASITE_PERCENT }))
			if int(effect.get("hp_percent", 0)) > 0:
				lines.append(L.t("e313.fx.remove_hp", { "n": int(effect["hp_percent"]) }))
			if effect.get("lose", false):
				lines.append(L.t("e313.fx.lose_card", { "card": entry_name(context["card"]) }) if context.get("card") != null else L.t("e313.fx.lose_card_any"))
		"give_fit":
			lines.append(L.t("e313.fx.give_fit", { "name": Fittings.fitting_name(context.get("give_fit", "")) }))
		"card_offer":
			if context.get("card") != null and context["card"].has("path") and context["card"]["path"] == Paths.card_path("junk_parasite"):
				lines.append(L.t("e313.fx.parasite", { "n": PARASITE_PERCENT }))
		"cleanse_junk":
			var hosts: int = context["party"].filter(func(merc): return merc.junk.has("junk_parasite")).size()
			if hosts > 0:
				lines.append(L.t("e313.fx.parasite", { "n": PARASITE_PERCENT }))
		"give_supply":
			lines.append(L.t("event.fx.give_supply", { "name": Supplies.supply_name(context.get(effect["key"], "")) }))
	return lines



static func rewards(effect: Dictionary, context: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var amount: int = int(effect.get("amount", 0))
	var chosen: String = entry_name(context["card"]) if context.get("card") != null else L.t("e313.word.chosen_card")

	var any: String = "" if context.get("card") != null else "_any"
	match effect["type"]:
		"scavenge":
			var step: int = int(context.get("scav", 0))
			match step:
				0:
					lines.append(L.t("event.fx.gold_up", { "n": SCAV_GOLD }))
				1:
					lines.append(L.t("e313.fx.fitting_get", { "name": Fittings.fitting_name(context.get("scav_fit", "")), "grade": Fittings.grade_name(context.get("scav_fit", "")) }))
				2:
					lines.append(Events.item_gain_line(context.get("scav_item", "")) if context.get("scav_item", "") != "" else "")
		"armor_boost":
			lines.append(L.t("e313.fx.armor_boost", { "who": _who(effect, context), "n": amount }))
		"armor_full":
			lines.append(L.t("e313.fx.armor_full", { "who": _who(effect, context) }))
		"fit_random":
			lines.append(L.t("e313.fx.fit_random", { "n": int(effect.get("count", 1)), "grade": Grades.grade_name(effect["grade"]) }))
		"fit_card":
			lines.append(L.t("e313.fx.fit_card" + any, { "card": chosen, "grade": Grades.grade_name(effect["grade"]) }))
		"card_remove":
			if not effect.get("lose", false):
				lines.append(L.t("e313.fx.remove" + any, { "card": chosen }))
		"card_transform":
			if context.has("transform_from"):
				lines.append(L.t("e313.fx.transform_to", { "card": entry_name(context["transform_from"]), "new": chosen }))
			else:
				lines.append(L.t("e313.fx.transform" + any, { "card": chosen }))
		"card_copy":
			lines.append(L.t("e313.fx.copy" + any, { "card": chosen }))
		"card_innate":
			lines.append(L.t("e313.fx.innate" + any, { "card": chosen }))
		"card_offer":
			var offered = context.get("card")
			if offered != null and offered.has("path"):
				var kind:= offer_kind(offered["merc"], offered["path"])
				lines.append(L.t("e313.fx.offer_" + kind, { "card": chosen, "basic": OFFER_BASIC, "path": OFFER_PATH, "max": OFFER_RARE_MAX_HP }))
			else:
				lines.append(L.t("e313.fx.offer_any"))
		"card_learn":
			lines.append(L.t(("e313.fx.learn_all" if effect.get("all", false) and any != "" else "e313.fx.learn" + any), { "who": _who({ "who": "p" }, context), "card": chosen }))
		"learn_n":
			var card:= load(Paths.card_path(effect["id"])) as CardData if ResourceLoader.exists(Paths.card_path(effect["id"])) else null
			if card != null:
				lines.append(L.t("e313.fx.learn_n", { "who": _who(effect, context), "card": card.shown_name(), "n": amount, "text": _card_text(card) }))
		"blood_sip":
			var sip:= load(Paths.card_path(BLOOD_SIP)) as CardData if ResourceLoader.exists(Paths.card_path(BLOOD_SIP)) else null
			if sip != null:
				lines.append(L.t("e313.fx.blood_sip", { "who": _who(effect, context), "card": sip.shown_name(), "text": _card_text(sip) }))
		"good_traits":
			lines.append(L.t("e313.fx.good_traits", { "who": _who(effect, context), "n": amount }))
		"recruit_all":
			for key in effect.get("keys", []):
				if context.get(key) is Merc:
					lines.append(Events._drifter_line(context[key]))
			lines.append(L.t("e313.fx.if_room"))
		"arena":
			lines.append(L.t("e313.fx.arena_win", { "gold": ARENA_GOLD, "m": ARENA_MERIT }))
			if int(effect.get("round", 1)) >= 2 and context.get("prize", "") != "":
				lines.append(Events.item_gain_line(context["prize"]))
		"consumable_random":
			var cons: String = context.get("cons", "")
			if cons != "":
				lines.append(L.t("event.fx.consumable", { "name": Consumables.item_name(cons), "place": Consumables.place_name(Consumables.use_place(cons)) }))
		"letter":
			var tech:= String(context.get("heir", {}).get("tech", ""))
			if heir_tech_ok(tech):
				var tier: int = maxi(context["p"].tier if context.get("p") is Merc else 0, Techniques.FIRST_TIER)
				var card:= load(Techniques.card_path(tech, tier)) as CardData
				lines.append(L.t("e313.fx.letter_get", { "who": _who({ "who": "p" }, context), "card": card.shown_name(), "text": card.describe_for_tier(tier).replace("\n", L.t("event.sep.list")) }))
		"repair_half":
			lines.append(L.t("e313.fx.armor_full", { "who": L.t("event.who.all") }))
		"cleanse_junk":
			lines.append(L.t("e313.fx.cleanse", { "list": L.t("event.sep.list").join(junk_list(context["party"])) }))
	return lines



static func blocked(effect: Dictionary, context: Dictionary) -> String:
	match effect["type"]:
		"scavenge":
			if int(context.get("scav", 0)) >= SCAV_CHANCES.size():
				return L.t("e313.block.scav_done")
		"give_fit":
			if context.get("give_fit", "") == "":
				return L.t("e313.block.no_fit")
		"consumable_random":
			if context.get("cons", "") == "":
				return L.t("event.block.sold")
		"letter":
			if not heir_tech_ok(String(context.get("heir", {}).get("tech", ""))):
				return L.t("e313.block.no_card")
		"fit_random":
			if fit_slots(context["party"], effect["grade"]).is_empty():
				return L.t("e313.block.no_fit_card")
		"recruit_all":
			if Events.room_left(context["party"]) <= 0:
				return L.t("event.block.full")
		"arena":
			if context.get("foe%d" % int(effect.get("round", 1)), "") == "":
				return L.t("event.block.hidden")
		"item":
			if effect.has("key") and str(context.get(effect["key"], "x")) == "":
				return L.t("event.block.sold")
		"fittings":
			if context.has("fits") and context["fits"].is_empty():
				return L.t("event.block.sold")
		"give_supply":
			if context.get(effect["key"], "") not in Run.supplies:
				return L.t("event.block.no_supply")
	return ""



static func apply(effect: Dictionary, context: Dictionary, notes: PackedStringArray) -> bool:
	var amount: int = int(effect.get("amount", 0))
	var party: Array = context.get("party", [])
	match effect["type"]:
		"junk":
			for merc in Events._targets(effect, context):
				add_junk(merc, effect["id"], maxi(amount, 1))
				notes.append(L.t("e313.note.junk", { "name": Events._merc_name(merc), "card": junk_name(effect["id"]) }))
		"armor_cut":
			for merc in Events._targets(effect, context):
				merc.change_lost(maxi((merc.max_armor() * amount + 99) / 100, 0))
		"armor_boost":
			for merc in Events._targets(effect, context):
				merc.armor_boost += amount
				merc.fit_armor_lost()
		"armor_full":
			for merc in Events._targets(effect, context):
				merc.change_lost(-merc.lost_armor())
				merc.armor = merc.armor_now()
		"no_rest_heal":
			Run.no_rest_heal = true
		"half_gold":
			if Run.gold > 0:
				Run.charge("event", Run.gold / 2)
		"gold_all":
			if Run.gold > 0:
				Run.charge("event", Run.gold)
		"blood_pay":
			var payer = context.get("p")
			if payer != null:
				payer.hp = maxi(payer.hp - blood_hp(payer, context), 1)
				context["blood_n"] = int(context.get("blood_n", 0)) + 1
		"consumable_random":
			var cons: String = context.get("cons", "")
			if cons != "":
				Consumables.gain(cons)
				notes.append(L.t("event.note.consumable", { "name": Consumables.item_name(cons) }))
				context["cons"] = random_consumable()
		"scavenge":
			var step: int = int(context.get("scav", 0))

			match step:
				0:
					Run.earn("event", SCAV_GOLD)
					notes.append(L.t("event.fx.gold_up", { "n": SCAV_GOLD }))
				1:
					if context.get("scav_fit", "") != "":
						Run.fittings.append(context["scav_fit"])
						Records.note_fitting(context["scav_fit"])
						notes.append(L.t("e313.fx.fitting_get", { "name": Fittings.fitting_name(context["scav_fit"]), "grade": Fittings.grade_name(context["scav_fit"]) }))
				2:
					if context.get("scav_item", "") != "":
						Run.stash.append(context["scav_item"])
						notes.append(Events.item_gain_line(context["scav_item"]))
			context["scav"] = step + 1
			if randi() % 100 < SCAV_CHANCES[mini(step, SCAV_CHANCES.size() - 1)]:
				Run.contract = context["patrol"]
				context["battle"] = true
				notes.append(L.t("e313.note.patrol"))
			else:
				notes.append(L.t("e313.note.scav_safe"))
		"fit_random":
			var slots:= fit_slots(party, effect["grade"])
			slots.shuffle()
			var done:= 0
			for slot in slots:
				if done >= int(effect.get("count", 1)):
					break
				var merc: Merc = slot[0]
				if merc.fitting_on(slot[1]) != "":
					continue
				var fit:= random_fitting(effect["grade"], merc.card_data(slot[1]), merc)
				if fit == "":
					continue
				fit_onto(merc, slot[1], fit)
				notes.append(L.t("e313.note.fitted", { "name": MercTypes.shown_name(merc.display_name), "card": (load(slot[1]) as CardData).shown_name(), "fitting": Fittings.fitting_name(fit) }))
				done += 1
		"fit_card":
			var entry = context.get("card")
			if entry != null and entry.has("path"):
				var fit:= random_fitting(effect["grade"], entry["merc"].card_data(entry["path"]), entry["merc"])
				if fit != "":
					fit_onto(entry["merc"], entry["path"], fit)
					notes.append(L.t("e313.note.fitted", { "name": MercTypes.shown_name(entry["merc"].display_name), "card": entry_name(entry), "fitting": Fittings.fitting_name(fit) }))
		"give_fit":
			var given: String = context.get("give_fit", "")
			if given in Run.fittings:
				Run.fittings.erase(given)
		"give_supply":
			Run.supplies.erase(context.get(effect["key"], ""))
		"card_remove":
			var entry = context.get("card")
			if entry != null and entry.has("path"):
				var merc: Merc = entry["merc"]
				var name:= entry_name(entry)
				if remove_card(merc, entry["path"]):
					notes.append(L.t("e313.note.lost_card" if effect.get("lose", false) else "e313.note.removed", { "name": MercTypes.shown_name(merc.display_name), "card": name }))
					if int(effect.get("hp_percent", 0)) > 0:
						merc.hp = maxi(merc.hp - maxi((merc.max_hp * int(effect["hp_percent"]) + 99) / 100, 1), 1)
		"card_transform":
			var entry = context.get("transform_from", context.get("card"))
			if entry != null and entry.has("path"):
				var merc: Merc = entry["merc"]
				var name:= entry_name(entry)
				var pool: Array = path_pool(merc).filter(func(id): return not merc.cards.has(Paths.card_path(id)))
				# 3枚から選んだ変える先（選んでいなければ、前と同じく乱数で）
				var picked = context.get("card")
				var wanted: String = String(picked["id"]) if context.has("transform_from") and picked is Dictionary and picked.has("id") else ""
				if not pool.is_empty() and merc.prune(entry["path"]):
					var new_id: String = wanted if wanted != "" and wanted in pool else pool.pick_random()
					merc.learned.append(new_id)
					merc.refresh_cards()
					notes.append(L.t("e313.note.transformed", { "name": MercTypes.shown_name(merc.display_name), "card": name, "new": (load(Paths.card_path(new_id)) as CardData).shown_name() }))
		"card_copy":
			var entry = context.get("card")
			if entry != null and entry.has("path"):
				var merc: Merc = entry["merc"]
				merc.learned.append(entry["path"].get_file().get_basename())
				merc.refresh_cards()
				notes.append(L.t("e313.note.copied", { "name": MercTypes.shown_name(merc.display_name), "card": entry_name(entry) }))
		"card_innate":
			var entry = context.get("card")
			if entry != null and entry.has("path"):
				entry["merc"].innate_cards.append(entry["path"])
				notes.append(L.t("e313.note.innate", { "name": MercTypes.shown_name(entry["merc"].display_name), "card": entry_name(entry) }))
		"card_offer":
			var entry = context.get("card")
			if entry != null and entry.has("path"):
				var merc: Merc = entry["merc"]
				var path: String = entry["path"]
				var name:= entry_name(entry)
				var kind:= offer_kind(merc, path)
				if remove_card(merc, path):
					match kind:
						"basic":
							_heal_all(party, OFFER_BASIC)
						"path":
							_heal_all(party, OFFER_PATH)
						"rare":
							for one in party:
								if not one.undead:
									one.hp = one.max_hp
							merc.add_max_hp((merc.max_hp * OFFER_RARE_MAX_HP + 99) / 100)
					notes.append(L.t("e313.note.offered_" + kind, { "name": MercTypes.shown_name(merc.display_name), "card": name }))
		"card_learn":
			var entry = context.get("card")
			if entry != null and entry.has("id"):
				entry["merc"].learned.append(entry["id"])
				entry["merc"].refresh_cards()

				for key in context.keys():
					if String(key).begins_with("offer_"):
						context.erase(key)
				notes.append(L.t("e313.note.learned", { "name": MercTypes.shown_name(entry["merc"].display_name), "card": entry_name(entry) }))
		"learn_n":
			if ResourceLoader.exists(Paths.card_path(effect["id"])):
				for merc in Events._targets(effect, context):
					for n in maxi(amount, 1):
						merc.learned.append(effect["id"])
					merc.refresh_cards()
		"blood_sip":
			if ResourceLoader.exists(Paths.card_path(BLOOD_SIP)):
				for merc in Events._targets(effect, context):
					var attacks:= base_attacks(merc)
					var count:= 0
					for path in attacks:
						count += int(merc.cards[path])
					for n in count:
						merc.learned.append(BLOOD_SIP)
					merc.refresh_cards()
					for path in attacks:
						for n in int(merc.cards.get(path, 0)):
							merc.pruned.append(path)
					merc.refresh_cards()
		"good_traits":
			for merc in Events._targets(effect, context):
				for n in mini(amount, 3 - merc.traits.size()):
					var pool: Array = Traits.TRAITS.keys().filter(func(id): return Traits.TRAITS[id]["good"] and Traits.fits(id, merc.traits))
					if pool.is_empty():
						break
					var got: String = pool.pick_random()
					merc.set_trait(got)
					notes.append(L.t("e313.note.trait", { "name": MercTypes.shown_name(merc.display_name), "trait": Traits.trait_name(got) }))
		"recruit_all":
			for key in effect.get("keys", []):
				var joining = context.get(key)
				if joining is Merc and Events.room_left(party) > 0 and Vows.join_block(joining) == "":
					joining.history["joined"] = WorldMap.story_where() if not Run.map.is_empty() else ""
					party.append(joining)
					notes.append(L.t("e313.note.joined", { "name": Events._merc_name(joining) }))
		"arena":
			var fighter = context.get("p")
			var round_no: int = int(effect.get("round", 1))
			if fighter != null:
				Run.duelist = party.find(fighter)
				var contract: Dictionary = Events.duel_contract(context["foe%d" % round_no])
				contract["name"] = L.t("e313.fight.arena")
				contract["safe_duel"] = true
				contract["event_duel"] = { "round": round_no, "gold": ARENA_GOLD, "merit": ARENA_MERIT, "prize": context.get("prize", "") if round_no >= 2 else "" }
				Run.contract = contract
				context["battle"] = true
				notes.append(L.t("event.note.duel", { "name": Events._merc_name(fighter) }))
		"letter":
			var receiver = context.get("p")
			var tech:= String(context.get("heir", {}).get("tech", ""))
			if receiver is Merc and can_inherit(receiver, tech):
				receiver.heir_tech = tech
				receiver.refresh_cards()
				notes.append(L.t("e313.note.letter", { "name": MercTypes.shown_name(receiver.display_name), "card": Techniques.technique_name(tech) }))
		"repair_half":
			var price:= repair_half_price(party)
			if price > 0:
				Run.charge("event", price)
			for merc in party:
				merc.change_lost(-merc.lost_armor())
				merc.armor = merc.armor_now()
		"cleanse_junk":
			for merc in party:
				for path in merc.cards.keys():
					if path == Merc.WOUND_CARD or not is_junk_path(path):
						continue
					for n in int(merc.cards.get(path, 0)):
						drop_junk(merc, path)
			notes.append(L.t("e313.note.cleansed"))
		_:
			return false
	return true


static func _heal_all(party: Array, percent: int) -> void:
	for merc in party:
		Run.heal_percent(merc, percent)



static func offer_kind(merc: Merc, path: String) -> String:
	if is_junk_path(path):
		return "junk"
	if is_basic(merc, path):
		return "basic"
	if Lessons.is_taught(path) or path.get_file().get_basename() in COMBO_CARDS:
		return "rare"
	return "path"



static func fit_slots(party: Array, grade: String) -> Array:
	var found: Array = []
	for merc in party:
		for path in merc.cards:
			if not is_junk_path(path) and merc.fitting_on(path) == "" and random_fitting(grade, merc.card_data(path)) != "":
				found.append([merc, path])
	return found



static func repair_half_price(party: Array) -> int:
	return (Repair.needed(party, true) + 1) / 2



static func is_cost(effect: Dictionary) -> bool:
	if effect["type"] == "card_remove":
		return effect.get("lose", false) or int(effect.get("hp_percent", 0)) > 0
	return effect["type"] in ["junk", "armor_cut", "no_rest_heal", "half_gold", "gold_all", "blood_pay", "scavenge", "repair_half", "arena", "give_fit", "give_supply"]


static func is_reward(effect: Dictionary) -> bool:
	if effect["type"] == "card_remove":
		return not effect.get("lose", false)

	if effect["type"] == "hp_percent":
		return int(effect.get("amount", 0)) > 0
	return effect["type"] in ["scavenge", "armor_boost", "armor_full", "fit_random", "fit_card", "card_transform", "card_copy", "card_innate", "card_offer",
		"card_learn", "learn_n", "blood_sip", "good_traits", "recruit_all", "arena", "consumable_random", "letter", "repair_half", "cleanse_junk"]





static func arena_won(merc: Merc, info: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var gold: int = int(info.get("gold", ARENA_GOLD))
	if gold > 0:
		Run.earn("event", gold)
	if not merc.undead:
		merc.merit += int(info.get("merit", ARENA_MERIT))

	lines.append(L.t("e313.note.arena_won", { "name": MercTypes.shown_name(merc.display_name), "gold": gold, "m": int(info.get("merit", ARENA_MERIT)) }) if gold > 0 else L.t("n444.note.duel_won", { "name": MercTypes.shown_name(merc.display_name), "m": int(info.get("merit", ARENA_MERIT)) }))
	var prize: String = str(info.get("prize", ""))
	if prize != "" and Equipment.ITEMS.has(prize):
		Run.stash.append(prize)
		lines.append(Events.item_gain_line(prize))
	return lines



static func arena_lost(merc: Merc, info: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []

	if info.get("half_hp", false):
		merc.hp = maxi(merc.max_hp / 2, 1)
		lines.append(L.t("n444.note.duel_lost", { "name": Events._merc_name(merc) }))
	if int(info.get("round", 1)) >= 2:
		add_junk(merc, "junk_aftermath")
		lines.append(L.t("e313.note.junk", { "name": Events._merc_name(merc), "card": junk_name("junk_aftermath") }))
	return lines
