class_name Tally
extends RefCounted























const Battle:= preload("res://scripts/battle.gd")


const MERC_BESTS:= [["dealt", "tally.merc_bests.0.1"], ["kills", "tally.merc_bests.1.1"], ["taken", "tally.merc_bests.2.1"],
	["guard", "tally.merc_bests.3.1"], ["fights", "tally.merc_bests.4.1"]]

const MERC_UNITS:= { "dealt": "tally.merc_units.dealt", "kills": "tally.merc_units.kills", "taken": "tally.merc_units.taken", "guard": "tally.merc_units.guard", "fights": "tally.merc_units.fights" }

const CARD_BESTS:= [["uses", "tally.card_bests.0.1", false], ["damage", "tally.card_bests.1.1", false], ["uses", "tally.card_bests.2.1", true]]


static var givers:= {}



static func time_text(seconds: float) -> String:
	if seconds < 0.0:
		return "—"
	var minutes:= int(seconds) / 60
	if minutes >= 60:
		return L.t("tally.time.hours", { "hours": int(minutes / 60), "minutes": minutes % 60 })
	return L.t("tally.time.minutes", { "minutes": minutes }) if minutes > 0 else L.t("tally.time.under_minute")



static func record_time_text(summary: Dictionary) -> String:
	return time_text(float(summary["play_seconds"])) if summary.has("play_seconds") else "—"


static func fresh() -> Dictionary:
	return { "mercs": {}, "cards": {}, "blow": {}, "fights": 0, "wins": 0, "win_turns": 0, "longest": {}, "kills": {},
		"left": 0, "best_sale": {}, "visits": {}, "debt_fights": 0, "supplies": 0 }




static var shown:= {}



static func data() -> Dictionary:
	var all: Dictionary = shown["tally"] if not shown.is_empty() else Run.tally
	var blank:= fresh()
	for key in blank:
		if not all.has(key):
			all[key] = blank[key]
	return all




const CARD_KEEP:= 10
static func capture() -> Dictionary:
	enroll(Battle.party)
	var all: Dictionary = data().duplicate(true)
	var kept:= {}
	for pair in [["uses", false], ["damage", false], ["uses", true]]:
		var keys: Array = all["cards"].keys().filter(func(key): return not pair[1] or all["cards"][key].get("tech", false))
		keys.sort_custom(func(a, b): return all["cards"][a].get(pair[0], 0) > all["cards"][b].get(pair[0], 0))
		for key in keys.slice(0, CARD_KEEP):
			kept[key] = all["cards"][key]

	var cards:= {}
	for key in all["cards"]:
		if kept.has(key):
			cards[key] = kept[key]
	all["cards"] = cards
	return { "tally": all, "fallen": Run.fallen_log.size(), "squares": Run.squares, "elites": Run.elites_slain,
		"loot": { "gear": Run.loot_counts.get("gear", 0), "material": Run.loot_counts.get("material", 0) }, "ever_debt": Run.ever_debt,
		"books": { "in_gear": Run.books["run"].get("in_gear", 0), "in_material": Run.books["run"].get("in_material", 0), "out_interest": Run.books["run"].get("out_interest", 0) } }



static func _fallen_count() -> int:
	return int(shown.get("fallen", 0)) if not shown.is_empty() else Run.fallen_log.size()


static func _squares() -> int:
	return int(shown.get("squares", 0)) if not shown.is_empty() else Run.squares


static func _elites() -> int:
	return int(shown.get("elites", 0)) if not shown.is_empty() else Run.elites_slain


static func _loot(kind: String) -> int:
	return int(shown.get("loot", {}).get(kind, 0)) if not shown.is_empty() else int(Run.loot_counts.get(kind, 0))


static func _ever_debt() -> bool:
	return bool(shown.get("ever_debt", false)) if not shown.is_empty() else Run.ever_debt


static func _book(key: String) -> int:
	return int(shown.get("books", {}).get(key, 0)) if not shown.is_empty() else int(Run.books["run"].get(key, 0))



static func entry(merc: Merc, start: bool = false) -> Dictionary:
	var mercs: Dictionary = data()["mercs"]
	if not mercs.has(merc.display_name):
		mercs[merc.display_name] = { "name": merc.display_name, "start": start, "dealt": 0, "kills": 0, "taken": 0, "guard": 0, "fights": 0 }
	var found: Dictionary = mercs[merc.display_name]
	found["called"] = merc.called()
	found["type_id"] = merc.type_id
	found["look"] = merc.look
	found["notable"] = merc.notable
	found["tier"] = merc.tier
	found["line"] = merc.line()
	return found



static func enroll(party: Array, start: bool = false) -> void:
	for merc in party:
		entry(merc, start)



static func start_fight(party: Array) -> void:
	givers = {}
	enroll(party)



static func rename(old_name: String, new_name: String) -> void:
	if old_name == new_name or old_name == "" or new_name == "":
		return
	var all:= data()
	var mercs: Dictionary = all["mercs"]
	if mercs.has(old_name) and not mercs.has(new_name):
		var one: Dictionary = mercs[old_name]
		one["name"] = new_name
		mercs.erase(old_name)
		mercs[new_name] = one
	var cards: Dictionary = all["cards"]
	for key in cards.keys():
		if String(cards[key].get("owner", "")) != old_name:
			continue
		var new_key:= "%s|%s" % [cards[key]["path"], new_name]
		if cards.has(new_key):
			continue
		cards[key]["owner"] = new_name
		cards[new_key] = cards[key]
		cards.erase(key)



static func note_card(user: Merc, card: CardData) -> void:
	if user == null or card == null:
		return
	_card(user, card)["uses"] += 1


static func _card(user: Merc, card: CardData) -> Dictionary:
	var path: String = card.resource_path if card.resource_path != "" else card.source_path
	var key:= "%s|%s" % [path, user.display_name]
	var cards: Dictionary = data()["cards"]
	if not cards.has(key):
		cards[key] = { "path": path, "owner": user.display_name, "name": card.shown_name(), "tech": card.technique, "uses": 0, "damage": 0 }
	cards[key]["tier"] = user.tier
	return cards[key]




static var fresh_best:= 0


static func note_attack(attacker: Combatant, target: Combatant, card: CardData, dealt: int, sturdy: int = 0) -> void:
	var total: int = dealt + target.last_blocked + target.last_absorbed
	if attacker is Merc and target is Enemy:
		var striker:= attacker as Merc
		entry(striker)["dealt"] += total
		if card != null:
			EpithetDeeds.on_hit(striker, total)
		if card != null:
			_card(striker, card)["damage"] += total
		var blow: Dictionary = data()["blow"]
		if dealt > blow.get("amount", 0):
			# 前の記録がある程度大きくなってから、塗りかえたら知らせる（battle.gd が読んで 0 に戻す）
			if int(blow.get("amount", 0)) >= 30 and dealt >= 50:
				fresh_best = dealt
			data()["blow"] = { "amount": dealt, "merc": striker.display_name, "called": striker.called(),
				"card": card.shown_name() if card != null else "", "foe": target.display_name }
	elif attacker is Enemy and target is Merc:
		var hit: Dictionary = entry(target as Merc)
		hit["taken"] += total + sturdy

		var left: int = target.last_blocked
		var given: Array = givers.get(target, [])
		while left > 0 and not given.is_empty():
			var used: int = mini(left, given[0][1])
			_add_guard(given[0][0], used)
			given[0][1] -= used
			left -= used
			if given[0][1] <= 0:
				given.remove_at(0)
		hit["guard"] += left + target.last_absorbed + sturdy


static func _add_guard(merc_name: String, amount: int) -> void:
	var mercs: Dictionary = data()["mercs"]
	if mercs.has(merc_name):
		mercs[merc_name]["guard"] += amount



static func give_block(giver: Merc, who: Merc, amount: int) -> void:
	if giver == null or giver == who or amount <= 0:
		return
	EpithetDeeds.on_block_given(giver, amount)
	if not givers.has(who):
		givers[who] = []
	givers[who].append([giver.display_name, amount])



static func clear_block(who: Merc) -> void:
	givers.erase(who)



static func note_kill(merc: Merc, enemy: Enemy) -> void:
	var faction: String = EnemyTypes.TYPES.get(enemy.type_id, {}).get("faction", "")
	if faction != "":
		data()["kills"][faction] = data()["kills"].get(faction, 0) + 1
	if merc != null:
		entry(merc)["kills"] += 1



static func note_fight(won: bool, turns: int, foe: String, survivors: Array) -> void:
	var all:= data()
	all["fights"] += 1
	if Run.gold < 0:
		all["debt_fights"] += 1
	if won:
		all["wins"] += 1
		all["win_turns"] += turns
		for merc in survivors:
			entry(merc)["fights"] += 1
	if turns > all["longest"].get("turns", 0):
		all["longest"] = { "turns": turns, "foe": foe }



static func note_left(merc: Merc) -> void:
	entry(merc)
	data()["left"] += 1



static func note_sale(item_name: String, gold: int) -> void:
	if gold > data()["best_sale"].get("gold", 0):
		data()["best_sale"] = { "name": item_name, "gold": gold }



static func note_visit(kind: String) -> void:
	data()["visits"][kind] = data()["visits"].get(kind, 0) + 1



static func note_supply() -> void:
	data()["supplies"] += 1





static func best_merc(key: String) -> Dictionary:
	var best:= {}
	for merc_name in data()["mercs"]:
		var one: Dictionary = data()["mercs"][merc_name]
		if one.get(key, 0) > best.get(key, 0):
			best = one
	return best



static func best_card(key: String, tech_only: bool = false) -> Dictionary:
	var best:= {}
	for card_key in data()["cards"]:
		var one: Dictionary = data()["cards"][card_key]
		if tech_only and not one.get("tech", false):
			continue
		if one.get(key, 0) > best.get(key, 0):
			best = one
	return best



static func total(key: String) -> int:
	var sum:= 0
	for merc_name in data()["mercs"]:
		sum += data()["mercs"][merc_name].get(key, 0)
	return sum



static func hired() -> int:
	return data()["mercs"].values().filter(func(one): return not one.get("start", false)).size()



static func sold_gold() -> int:
	return _book("in_gear") + _book("in_material")


static func interest_paid() -> int:
	return _book("out_interest")



static func band_rows() -> Array:
	var all:= data()
	var rows:= []
	var turns_text:= L.t("tally.avg_turns", { "turns": "%.1f" % ((float(all["win_turns"]) / all["wins"])) }) if all["wins"] > 0 else ""
	rows.append([L.t("tally.row.fights"), L.t("tally.row.fights_value", { "count": all["fights"], "turns": turns_text })])
	if all["longest"].get("turns", 0) > 0:
		rows.append([L.t("tally.row.longest"), L.tn("tally.row.longest_value", all["longest"]["turns"], { "turns": all["longest"]["turns"], "foe": all["longest"].get("foe", "") })])
	var kill_parts: PackedStringArray = []
	var kill_total:= 0
	for faction in all["kills"]:
		kill_total += all["kills"][faction]
		kill_parts.append("%s %d" % [EnemyTypes.faction_name(faction, faction), all["kills"][faction]])
	rows.append([L.t("tally.row.kills"), L.t("tally.row.kills_value", { "count": kill_total, "parts": L.t("tally.parts", { "list": L.t("tally.sep.list").join(kill_parts) }) if not kill_parts.is_empty() else "" })])
	rows.append([L.t("tally.row.elites"), L.t("tally.row.elites_value", { "count": _elites() })])
	rows.append([L.t("tally.row.mercs"), L.t("tally.row.mercs_value", { "hired": hired(), "fallen": _fallen_count(), "left": all["left"] })])
	rows.append([L.t("tally.row.gained"), L.t("tally.row.gained_value", { "gear": _loot("gear"), "materials": _loot("material"), "supplies": all["supplies"] })])
	var sale: Dictionary = all["best_sale"]
	rows.append([L.t("tally.row.sold"), "%d%s" % [sold_gold(), L.t("tally.row.best_sale", { "name": sale["name"], "gold": sale["gold"] }) if sale.get("gold", 0) > 0 else ""]])
	var visit_parts: PackedStringArray = []
	var visit_total:= 0
	for kind in WorldMap.KIND_NAMES:
		var count: int = all["visits"].get(kind, 0)
		visit_total += count
		if count > 0:
			visit_parts.append("%s %d" % [WorldMap.kind_name(kind), count])
	rows.append([L.t("tally.row.visits"), "%d%s" % [visit_total, L.t("tally.parts", { "list": L.t("tally.sep.list").join(visit_parts) }) if not visit_parts.is_empty() else ""]])
	if _ever_debt() or all["debt_fights"] > 0 or interest_paid() > 0:
		rows.append([L.t("tally.row.debt"), L.t("tally.row.debt_value", { "count": all["debt_fights"], "interest": interest_paid() })])
	return rows



static func word() -> String:
	var all:= data()
	var dealer:= best_merc("dealt")
	var killer:= best_merc("kills")
	var taker:= best_merc("taken")
	var card:= best_card("uses")
	var blow: Dictionary = all["blow"]
	var kill_total:= total("kills")
	if _fallen_count() == 0 and all["fights"] >= 3:
		return L.t("tally.word.no_dead")
	if all["visits"].get(WorldMap.TOWN, 0) == 0 and _squares() >= 8:
		return L.t("tally.word.no_town")
	if _fallen_count() >= 4:
		return L.t("tally.word.many_dead", { "count": _fallen_count() })
	if all["mercs"].size() >= 2 and not dealer.is_empty() and dealer["dealt"] * 2 >= total("dealt"):
		return L.t("tally.word.dealer", { "name": MercTypes.shown_name(dealer["name"]) })
	if all["mercs"].size() >= 2 and kill_total >= 6 and not killer.is_empty() and killer["kills"] * 2 >= kill_total:
		return L.t("tally.word.killer", { "name": MercTypes.shown_name(killer["name"]) })
	if blow.get("amount", 0) >= 40:
		return L.t("tally.word.blow", { "name": MercTypes.shown_name(blow["merc"]), "amount": blow["amount"] })
	if not taker.is_empty() and taker.get("line", "") == "盾" and taker["taken"] > 0:
		return L.t("tally.word.taker", { "name": MercTypes.shown_name(taker["name"]) })
	if card.get("uses", 0) >= 20:
		return L.t("tally.word.card", { "name": MercTypes.shown_name(card["owner"]), "card": card["name"], "count": card["uses"] })
	if all["longest"].get("turns", 0) >= 10:
		return L.tn("tally.word.longest", all["longest"]["turns"], { "turns": all["longest"]["turns"] })
	if all["debt_fights"] >= 3:
		return L.tn("tally.word.debt", all["debt_fights"], { "count": all["debt_fights"] })
	if sold_gold() >= 200:
		return L.t("tally.word.sold", { "gold": sold_gold() })
	return L.tn("tally.word.fights", all["fights"], { "count": all["fights"] })



static func top() -> Dictionary:
	enroll(Battle.party)
	var mercs:= []
	for pair in MERC_BESTS:
		var one:= best_merc(pair[0])
		if not one.is_empty():
			mercs.append({ "key": pair[0], "label": pair[1], "name": one.get("called", one["name"]), "value": one[pair[0]] })
	var cards:= []
	for pair in CARD_BESTS:
		var one:= best_card(pair[0], pair[2])
		if not one.is_empty():
			cards.append({ "key": pair[0], "label": pair[1], "name": one["name"], "owner": one["owner"], "value": one[pair[0]] })
	return { "word": word(), "mercs": mercs, "cards": cards, "blow": data()["blow"].duplicate() }



static func blow_text(blow: Dictionary) -> String:
	if blow.get("amount", 0) <= 0:
		return ""
	return L.t("tally.blow", { "who": blow.get("called", blow.get("merc", "")), "card": L.t("tally.blow_card", { "card": blow["card"] }) if blow.get("card", "") != "" else "", "foe": blow.get("foe", ""), "amount": blow["amount"] })



static func lines(stats) -> PackedStringArray:
	var result: PackedStringArray = []
	if not stats is Dictionary or stats.is_empty():
		return result
	if stats.get("word", "") != "":
		result.append(L.t("tally.quote", { "word": stats["word"] }))
	for one in stats.get("mercs", []):
		result.append(L.t("tally.merc_line", { "label": L.shown(one.get("label", "")), "name": one.get("name", ""), "value": one.get("value", 0), "unit": L.tn(MERC_UNITS.get(one.get("key", ""), ""), int(one.get("value", 0))) }))
	if blow_text(stats.get("blow", {})) != "":
		result.append(L.t("tally.biggest_blow", { "text": blow_text(stats["blow"]) }))
	for one in stats.get("cards", []):
		result.append(L.t("tally.card_line", { "label": L.shown(one.get("label", "")), "owner": MercTypes.shown_name(one.get("owner", "")), "card": one.get("name", ""), "value": one.get("value", 0), "unit": L.tn("tally.unit.uses", int(one.get("value", 0))) if one.get("key", "") == "uses" else L.t("tally.unit.damage") }))
	return result
