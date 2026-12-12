class_name Rumors
extends RefCounted















const Battle:= preload("res://scripts/battle.gd")


const GEAR:= "gear"
const SUPPLY:= "supply"
const FITTING:= "fitting"
const GOLD:= "gold"
const HEAL:= "heal"
const MERIT:= "merit"
const RECRUIT:= "recruit"
const POWER:= "power"
const FIGHT:= "fight"
const TROUBLE:= "trouble"
const CHAIN:= "chain"

const WAY:= "way"
const KINDS:= [GEAR, SUPPLY, FITTING, GOLD, HEAL, MERIT, RECRUIT, POWER, FIGHT, TROUBLE, CHAIN, WAY]
const KIND_NAMES:= {
	GEAR: "rumors.kind.gear", SUPPLY: "rumors.kind.supply", FITTING: "rumors.kind.fitting", GOLD: "rumors.kind.gold", HEAL: "rumors.kind.heal", MERIT: "rumors.kind.merit", RECRUIT: "rumors.kind.recruit",
	POWER: "rumors.kind.power", FIGHT: "rumors.kind.fight", TROUBLE: "rumors.kind.trouble", CHAIN: "rumors.kind.chain", WAY: "rumors.kind.way",
}

const KIND_ICONS:= {
	GEAR: "armor", SUPPLY: "pack", FITTING: "whetstone", GOLD: "gold", HEAL: "hp", MERIT: "merit", RECRUIT: "party",
	POWER: "strength", FIGHT: "map_fight", TROUBLE: "death", CHAIN: "epithet", WAY: "shortcut",
}

const HINT_COLOR:= Color(1.0, 0.85, 0.3)
const WORLD_COLOR:= Color(0.86, 0.88, 0.93)

const MAX_TARGETS:= 2

const PAST_CHANCE:= 30

const WEIGHTS:= { "life": 3, "lords": 3, "mercs": 3, "lore": 3, "faction": 2, "calamity": 2, "layer": 2, "omen": 1, "serpent": 2, "notable": 1, "band": 8 }
const OMEN_STEP:= 1

const BAND_KEPT:= 20



const EVENT_KINDS:= {
	"collector": [TROUBLE],
	"loan_due": [TROUBLE],

	"quest_well": [TROUBLE],

	"smith_master": [POWER], "buried_chest": [GOLD, GEAR], "feast": [HEAL, MERIT], "armorer": [GEAR], "sword_master": [POWER],

	"duel": [FIGHT, MERIT], "necromancer_deal": [RECRUIT, FIGHT], "rumor": [GOLD], "witch_potion": [MERIT], "drifters": [RECRUIT],
	"ambush": [TROUBLE], "desertion": [TROUBLE],

	"battlefield": [GEAR], "deserter": [RECRUIT, GOLD], "raise": [TROUBLE], "plague": [GOLD], "apothecary": [POWER], "veteran": [MERIT],
	"heavy_loot": [GOLD], "dice": [GOLD], "wounded_knight": [GEAR, RECRUIT], "cliff": [GOLD],

	"eve": [MERIT, HEAL], "refugees": [GOLD, RECRUIT], "camp_ruins": [GEAR, FITTING],

	"parcel_1": [GOLD], "parcel_2": [GOLD, GEAR], "avenge_1": [RECRUIT], "avenge_2": [FIGHT], "orphan_1": [RECRUIT], "orphan_2": [RECRUIT],
	"orphan_3": [MERIT],

	"poach": [GOLD], "broken_wagon": [FITTING, GOLD], "old_armory": [GEAR, FIGHT], "arm_wrestle": [GOLD],
	"confessor": [POWER], "fever": [TROUBLE], "tax": [TROUBLE], "unfitter": [FITTING], "feud": [TROUBLE],
	"clue": [POWER], "last_muster": [RECRUIT], "graves": [MERIT, GEAR],
	"late_bloomer": [POWER], "barter": [SUPPLY],
	"surplus": [SUPPLY], "cursed_banner": [SUPPLY], "sutler": [SUPPLY], "gambling_den": [SUPPLY], "envoy": [SUPPLY, FIGHT], "barrow": [SUPPLY],

	"guild_head": [SUPPLY],

	"sword_drifter": [POWER], "old_archer": [POWER], "abbey_manual": [POWER], "brawl_master": [POWER],

	"smith_all_in": [GEAR], "blood_pact": [MERIT], "night_whisper": [SUPPLY], "high_stakes": [GOLD], "debt_bond": [GOLD],
	"old_mine": [GEAR], "cursed_armor": [GEAR], "comrades_oath": [MERIT], "fever_draught": [POWER], "crossroads_crone": [GOLD],

	"path_hunter": [WAY],

	"ev_battlefield_dead": [GEAR], "ev_village_priest": [HEAL, POWER], "ev_old_forge": [FITTING], "ev_farm_welcome": [HEAL, SUPPLY], "ev_golden_idol": [SUPPLY],
	"ev_too_good": [GOLD], "ev_mushrooms": [HEAL, FIGHT], "ev_volunteers": [RECRUIT], "ev_master_camp": [POWER], "ev_checkpoint": [TROUBLE],
	"ev_blood_changer": [GOLD, POWER], "ev_old_beggar": [POWER], "ev_fallen_merchant": [SUPPLY], "ev_masked_bandits": [TROUBLE, FIGHT], "ev_arena": [FIGHT],
	"ev_lord_library": [POWER, HEAL], "ev_field_artisan": [FITTING], "ev_joust_bet": [GOLD], "ev_training_hall": [MERIT], "ev_armor_reforge": [POWER], "ev_bandit_hoard": [GOLD, GEAR],
	"ev_old_god": [MERIT], "ev_curse_tattoo": [POWER], "ev_dead_sword": [GEAR], "ev_fort_forge": [POWER], "ev_forlorn_hope": [RECRUIT], "ev_snow_march": [FITTING],
	"ev_frozen_corpse": [GEAR], "ev_fall": [TROUBLE], "ev_hermit_wishes": [FIGHT, GOLD], "ev_blood_drinkers": [POWER], "ev_ghost_council": [POWER], "ev_stone_face": [HEAL],
	"ev_red_mask_tomb": [GOLD, SUPPLY], "ev_idol_priest": [SUPPLY, GOLD],
	"shrine_monk": [POWER], "shrine_smith": [POWER], "shrine_spring": [POWER], "shrine_fire": [POWER], "shrine_copyist": [POWER], "shrine_charm": [POWER],
	"shrine_offering": [POWER], "shrine_letter": [POWER], "shrine_gold": [GOLD],

	"nb_heinz": [GEAR, FITTING], "nb_ilse": [POWER, FIGHT], "nb_siegbert": [FITTING, GEAR], "nb_glick": [FITTING, GEAR], "nb_dorothea": [FITTING, POWER],
	"nb_joachim": [GEAR, POWER], "nb_gottfried": [FIGHT, POWER], "nb_foundling": [MERIT, POWER],
}

const EFFECT_KINDS:= {
	"win_gold": GOLD, "tier_gold": GOLD, "bet": GOLD, "contest": GOLD, "brawl": POWER, "skip_wages": GOLD, "reward_percent": GOLD,
	"item": GEAR, "buy_item": GEAR, "supply": SUPPLY, "swap_supply": SUPPLY, "party_room": SUPPLY, "fittings": FITTING, "unfit": FITTING,
	"heal_full": HEAL, "merit": MERIT, "promote": MERIT, "merit_per_fallen": MERIT, "epithet": MERIT,
	"recruit": RECRUIT, "join_all": RECRUIT, "hire": RECRUIT, "revive": RECRUIT, "orphan": RECRUIT,
	"damage": POWER, "armor": POWER, "teach": POWER, "give_trait": POWER, "remove_bad_trait": POWER, "final_vulnerable": POWER,
	"battle": FIGHT,

	"forge": GEAR, "mine": GEAR, "rise": MERIT, "wager": GOLD, "oath": MERIT, "fever_draught": POWER, "crone_wager": GOLD,

	"shortcut": WAY,

	"scavenge": GEAR, "card_remove": POWER, "card_transform": POWER, "card_copy": POWER, "card_innate": POWER, "card_offer": POWER, "card_learn": POWER,
	"learn_n": POWER, "blood_sip": POWER, "good_traits": POWER, "letter": POWER, "armor_boost": POWER, "armor_full": POWER, "repair_half": POWER,
	"cleanse_junk": POWER, "fit_random": FITTING, "fit_card": FITTING, "recruit_all": RECRUIT, "arena": FIGHT,

	"n444_dig": FITTING, "n444_pouch": SUPPLY, "n444_sober": POWER, "n444_duel": FIGHT,
}





static func event_kinds(event_id: String) -> Array:
	return EVENT_KINDS.get(event_id, [TROUBLE])




static func reward_kinds(event_id: String, depth: int = 0) -> Array:
	var found:= {}

	if Events.EVENTS.get(event_id, {}).has("offer"):
		found[SUPPLY] = true
	for choice in Events.EVENTS.get(event_id, {}).get("choices", []):
		for kind in _effect_kinds(choice.get("effects", []), depth):
			found[kind] = true
	return found.keys()


static func _effect_kinds(effects: Array, depth: int) -> Array:
	var found:= []
	for effect in effects:
		var type: String = effect.get("type", "")
		var amount: int = effect.get("amount", 0)
		if EFFECT_KINDS.has(type):
			found.append(EFFECT_KINDS[type])
		match type:
			"gold", "gold_percent":
				if amount > 0:
					found.append(GOLD)
			"hp", "hp_percent":
				if amount > 0:
					found.append(HEAL)
			"max_hp", "max_hp_percent":
				if amount > 0:
					found.append(POWER)
			"duel":
				found.append_array([FIGHT, MERIT])
			"gamble":
				found.append_array(_effect_kinds(effect.get("win", []), depth))
				found.append_array(_effect_kinds(effect.get("lose", []), depth))
			"chain_start", "chain_next":
				if depth < 3:
					found.append_array(reward_kinds(effect.get("next", ""), depth + 1))
	return found



static func is_trouble(event_id: String) -> bool:
	var safe: Array = Events.EVENTS.get(event_id, {}).get("choices", []).filter(func(choice): return Events.is_safe(choice))
	return safe.all(func(choice): return choice["effects"].any(func(effect): return Events.is_cost(effect)))



static func kind_problems() -> PackedStringArray:
	var found: PackedStringArray = []
	for event_id in Events.EVENTS:
		if not EVENT_KINDS.has(event_id):
			found.append("%s: 噂の種類が無い" % event_id)
			continue
		var kinds: Array = EVENT_KINDS[event_id]
		if kinds.is_empty() or kinds.size() > 2:
			found.append("%s: 種類は 1つか 2つ" % event_id)
		if is_trouble(event_id) != (TROUBLE in kinds):
			found.append("%s: 面倒ごとかどうかが合わない" % event_id)
		var real:= reward_kinds(event_id)
		for kind in kinds:
			if kind not in KINDS or kind == CHAIN:
				found.append("%s: 知らない種類 %s" % [event_id, kind])
			elif kind != TROUBLE and kind not in real:
				found.append("%s: %sは手に入らない" % [event_id, kind])
	return found





static func nearest_events(node: Dictionary) -> Array:
	for nodes in _rows_ahead(node):
		var events: Array = nodes.filter(func(one): return one["kind"] == WorldMap.EVENT)
		if events.is_empty():
			continue
		if events.size() > MAX_TARGETS:

			var rows: Array = Run.map["rows"]
			var here: float = (node["col"] + 0.5) / rows[node["row"]].size()
			events.sort_custom(func(a, b):
				return absf((a["col"] + 0.5) / rows[a["row"]].size() - here) < absf((b["col"] + 0.5) / rows[b["row"]].size() - here))
			events = events.slice(0, MAX_TARGETS)
		events.sort_custom(func(a, b): return a["col"] < b["col"])
		return events
	return []



static func _rows_ahead(node: Dictionary) -> Array:
	var ahead:= []
	if Run.map.is_empty() or node.is_empty():
		return ahead
	var rows: Array = Run.map["rows"]
	var cols: Array = node.get("next", []).duplicate()
	var row: int = node["row"] + 1
	while row < rows.size() and not cols.is_empty():
		var nodes:= []
		var next:= {}
		cols.sort()
		for col in cols:
			if col < rows[row].size():
				nodes.append(rows[row][col])
				for further in rows[row][col].get("next", []):
					next[further] = true
		ahead.append(nodes)
		cols = next.keys()
		row += 1
	return ahead





static func hear(node: Dictionary = {}) -> Dictionary:
	if node.is_empty():
		node = Market.town()
	if node.is_empty():
		return {}
	if node.get("rumor") is Dictionary:
		return node["rumor"]
	var rumor:= { "world": "", "group": "", "bridge": L.t(RumorTexts.BRIDGES.pick_random()), "hints": [] }

	var targets:= nearest_events(node)
	var planned_ids:= []
	for i in targets.size():
		var target: Dictionary = targets[i]
		if not (target.get("plan") is Dictionary):
			var planned:= Events.plan(Battle.party, WorldMap.luck_of(target), planned_ids)
			if planned.is_empty():
				continue
			target["plan"] = planned
		planned_ids.append(target["plan"]["id"])
		var side:= ""
		if targets.size() > 1:
			side = L.t(RumorTexts.SIDE_LEFT if i == 0 else RumorTexts.SIDE_RIGHT)
		target["hint"] = _make_hint(target["plan"], side)
		rumor["hints"].append(target["hint"]["text"])

	if rumor["hints"].is_empty():
		var other:= _fallback(node)
		rumor["fallback"] = other[0]
		rumor["hints"].append(other[1])
	var world:= pick_world()
	rumor["world"] = world["text"]
	rumor["group"] = world["group"]
	node["rumor"] = rumor
	return rumor



static func _make_hint(planned: Dictionary, side: String = "") -> Dictionary:
	var kinds: Array = [CHAIN] if planned.get("chain", false) else event_kinds(planned["id"]).duplicate()
	var text: String = L.t(RumorTexts.HINTS[kinds[0]].pick_random())
	if planned.get("jackpot", false):
		text = L.t(RumorTexts.JACKPOT_PREFIX) + text
	if kinds.size() > 1:
		text += L.t(RumorTexts.ALSO, { "item": L.t(RumorTexts.KIND_NOUNS[kinds[1]]) })
	return { "kinds": kinds, "text": side + text, "jackpot": planned.get("jackpot", false) }



static func _fallback(node: Dictionary) -> Array:
	var options:= fallback_options(node)
	var kind: String = options.keys().pick_random()
	var index: int = range(RumorTexts.FALLBACK[kind].size()).pick_random()
	return [kind, fallback_text(kind, index, options[kind])]



static func fallback_text(kind: String, index: int, values: Dictionary) -> String:
	return L.t(RumorTexts.FALLBACK[kind][index], values)



static func fallback_options(node: Dictionary) -> Dictionary:
	var options:= { "plain": {} }
	var ahead: Array = []
	for nodes in _rows_ahead(node):
		ahead.append_array(nodes)

	if Run.act < TrueCalamity.ACT and not Run.map.is_empty():
		var boss: Dictionary = WorldMap.contract_of(Run.map["boss"])
		if boss.has("leader"):
			options["boss"] = { "count": boss["encounter"].size() - 1, "total": boss["encounter"].size() }
	for one in ahead:

		if one["kind"] == WorldMap.ELITE and not options.has("elite") and one.get("contract", {}).has("elite"):
			var contract: Dictionary = one["contract"]
			options["elite"] = { "faction": EnemyTypes.faction_name(contract.get("faction", ""), L.t("rumors.foe_faction")), "crown": Crowns.prefix(contract["elite"]["crowns"]) }

		if one["kind"] == WorldMap.TOWN and not options.has("town") and Market.PREMIUMS.has(one.get("premium", "")):
			options["town"] = { "goods": Market.premium_name(one["premium"]) }

		if one["kind"] in [WorldMap.FIGHT, WorldMap.ELITE, WorldMap.SKIRMISH]:
			for type_id in one.get("contract", {}).get("encounter", []):
				var type: Dictionary = EnemyTypes.TYPES.get(type_id, {})
				if type.is_empty():
					continue
				if type.get("armor", 0) > 0 and Enemy.armor_enabled and not options.has("armor"):
					options["armor"] = { "foe": L.t(type["name"]) }
				if type.get("traits", {}).get("sturdy", 0) > 0 and not options.has("sturdy"):
					options["sturdy"] = { "foe": L.t(type["name"]) }
				if type.get("pattern", []).any(func(action): return action.get("windup", false)) and not options.has("windup"):
					options["windup"] = { "foe": L.t(type["name"]) }
	return options





static func clean(text: String) -> String:
	return text.trim_prefix("＊")


static func is_fragment(text: String) -> bool:
	return text.begins_with("＊")



static func all_world() -> Array:
	var all:= []
	var add:= func(group: String, sub: String, texts: Array) -> void:
		for key in texts:

			var source:= L.text_in(L.SOURCE, key)
			all.append({ "group": group, "sub": sub, "key": key, "text": clean(source), "fragment": is_fragment(source) })
	for group in RumorTexts.WORLD:
		add.call(group, "", RumorTexts.WORLD[group])
	for faction in RumorTexts.FACTIONS:
		add.call("faction", faction, RumorTexts.FACTIONS[faction])
	for calamity in RumorTexts.CALAMITIES:
		add.call("calamity", calamity, RumorTexts.CALAMITIES[calamity])
	for act in RumorTexts.LAYERS.size():
		add.call("layer", str(act), RumorTexts.LAYERS[act])
	for id in RumorTexts.NOTABLES:
		add.call("notable", id, RumorTexts.NOTABLES[id])
	return all



static func shown(entry: Dictionary) -> String:
	return clean(L.t(entry["key"])) if entry.has("key") else str(entry.get("text", ""))



static func world_open(entry: Dictionary) -> bool:
	var sub: String = entry["sub"]
	match entry["group"]:
		"faction":
			return sub in Records.open_factions()
		"calamity":
			return sub == Run.calamity
		"layer":
			return int(sub) == Run.act and (int(sub) < TrueCalamity.ACT or Records.serpent_open())
		"serpent":
			return Records.serpent_open()
		"notable":
			return notable_open(sub)
	return true



static func notable_open(id: String) -> bool:
	if not Notables.has(id) or Records.notable_known(id):
		return false
	match Notables.NOTABLES[id].get("needs", ""):
		"north":
			return "north" in Records.open_factions()
		"black_banner":
			return Records.data.get("calamity_clears", {}).get("black_banner", 0) > 0
		"foundling":
			return Notables.foundling_name() != ""

		"undead", "cult", "greenskin":
			return Notables.NOTABLES[id]["needs"] in Records.open_factions()
		"pair":
			return false
	return true



static func world_pool() -> Array:
	return all_world().filter(func(entry): return world_open(entry) and entry["text"] not in Run.rumors_told)





static func pick_world() -> Dictionary:
	var past:= past_rumors()
	if not past.is_empty() and randi() % 100 < PAST_CHANCE:
		return _tell(past.pick_random(), "band")
	var pool:= world_pool()
	var weights:= {}
	for entry in pool:
		weights[entry["group"]] = WEIGHTS.get(entry["group"], 1) + (OMEN_STEP * Run.act if entry["group"] == "omen" else 0)
	var fresh: Array = Run.deeds.filter(func(deed): return not deed.get("told", false))
	if not fresh.is_empty():
		weights["band"] = WEIGHTS["band"]
	if weights.is_empty():

		var again: Array = all_world().filter(func(entry): return world_open(entry))
		return { "text": shown(again.pick_random()) if not again.is_empty() else "", "group": "life" }
	var total:= 0
	for group in weights:
		total += weights[group]
	var roll:= randi() % total
	var chosen:= ""
	for group in weights:
		roll -= weights[group]
		if roll < 0:
			chosen = group
			break
	if chosen == "band":

		var deed: Dictionary = Deeds.ranked(fresh)[0]
		deed["told"] = true
		return _tell(deed_text(deed, RumorTexts.DEEDS_NOW), "band")
	var texts: Array = pool.filter(func(entry): return entry["group"] == chosen)
	var picked: Dictionary = texts.pick_random()
	return _tell(picked["text"], chosen, shown(picked))



static func _tell(text: String, group: String, said: String = "") -> Dictionary:
	if text != "":
		Run.rumors_told.append(text)
		Records.note_rumor(text, group == "band")
	return { "text": said if said != "" else text, "group": group }



static func deed_text(deed: Dictionary, texts: Dictionary) -> String:
	var fill:= { "name": deed.get("name", ""), "foe": deed.get("foe", "") }
	var usable: Array = texts.get(deed.get("kind", ""), []).filter(func(key):
		return fill.keys().all(func(slot): return fill[slot] != "" or not L.t(key).contains("{%s}" % slot)))
	if usable.is_empty():
		return ""
	return L.t(usable.pick_random(), fill)




static func past_rumors() -> Array:
	var found:= []
	var history = Records.data.get("history", [])
	if not (history is Array):
		return found
	for run in history:
		if not (run is Dictionary) or not (run.get("deeds") is Array):
			continue
		var end: String = "cleared" if run.get("cleared", false) else ("abandoned" if run.get("abandoned", false) else "wiped")
		for i in run["deeds"].size():
			var deed = run["deeds"][i]
			if not (deed is Dictionary):
				continue

			var usable: Array = RumorTexts.DEEDS_PAST.get(deed.get("kind", ""), []).filter(func(key):
				var text:= L.t(key)
				return (deed.get("name", "") != "" or not text.contains("{name}")) and (deed.get("foe", "") != "" or not text.contains("{foe}")))
			if usable.is_empty():
				continue
			var body: String = L.t(usable[i % usable.size()], { "name": deed.get("name", ""), "foe": deed.get("foe", "") })
			var heads: Array = RumorTexts.PAST_ENDS[end]
			var text: String = L.t(heads[i % heads.size()]) + body
			if text not in Run.rumors_told:
				found.append(text)
	return found





static func rich(rumor: Dictionary) -> String:
	if rumor.is_empty():
		return ""
	var lines: PackedStringArray = [L.t("rumors.rich_world", { "color": WORLD_COLOR.to_html(false), "world": rumor.get("world", "") })]
	var hints: Array = rumor.get("hints", [])
	for i in hints.size():
		lines.append(L.t("rumors.rich_hint", { "color": WORLD_COLOR.to_html(false), "bridge": rumor.get("bridge", "") if i == 0 else "", "hint_color": HINT_COLOR.to_html(false), "hint": hints[i], "close": L.t("rumors.quote_close") if i == hints.size() - 1 else "" }))
	return "\n".join(lines)



static func plain(rumor: Dictionary) -> String:
	if rumor.is_empty():
		return ""
	return "%s\n%s%s" % [rumor.get("world", ""), rumor.get("bridge", ""), "\n".join(rumor.get("hints", []))]



static func signpost_hint(planned: Dictionary) -> Dictionary:
	var hint:= _make_hint(planned)
	var event_id: String = planned.get("id", "")
	hint["text"] = Events.event_name(event_id) if Events.EVENTS.has(event_id) else hint["text"]
	hint["signpost"] = true
	return hint



static func mark_title(hint: Dictionary) -> String:
	return hint.get("by", L.t("rumors.signpost_title")) if hint.get("signpost", false) else L.t("rumors.tavern_title")



static func mark(node: Dictionary) -> Dictionary:
	if not (node.get("hint") is Dictionary) or node.get("kind", "") != WorldMap.EVENT or node.get("row", -1) <= Run.map_pos[0]:
		return {}
	return node["hint"]



static func mark_chips(hint: Dictionary, size: int = 20) -> Array:
	var chips:= []
	for kind in hint.get("kinds", []):
		chips.append(Icons.chip(KIND_ICONS.get(kind, "gold"), "%s: %s" % [L.t("rumors.reward_word") if hint.get("signpost", false) else L.t("rumors.rumor_word"), L.t(KIND_NAMES.get(kind, ""))], L.t("rumors.quoted", { "text": hint.get("text", "") }), size))
	return chips






static func codex_entries() -> Array:
	var heard: Array = Records.rumors_heard()
	var made:= []
	for group in RumorTexts.GROUP_NAMES:
		var lines: PackedStringArray = []
		var count:= 0
		var total:= 0
		if group == "band":
			var band: Array = Records.band_rumors()
			for text in band:
				lines.append(L.t("rumors.quoted", { "text": text }))
			count = band.size()
			total = count
		else:
			if group == "serpent" and not Records.serpent_open():
				continue
			for entry in all_world():
				if entry["group"] != group or (group == "layer" and int(entry["sub"]) >= TrueCalamity.ACT and not Records.serpent_open()):
					continue
				total += 1
				if entry["text"] in heard:
					count += 1
					lines.append(L.t("rumors.quoted", { "text": shown(entry) }))
			if count < total:
				lines.append(L.t("rumors.unheard", { "count": (total - count) }))

		var group_key: String = "rumor.group_names.serpent_unmet" if group == "serpent" and not Records.serpent_met() else RumorTexts.GROUP_NAMES[group]
		made.append({
			"group": "噂", "name": L.t(group_key), "tier": 0, "max_hp": 0,
			"image": "res://images/ui/merchant.png", "size": Vector2(150, 150), "pattern": [],
			"known": count > 0, "rumor": group,
			"summary": L.t("rumors.codex_summary", { "count": count, "total": " / %d" % total if group != "band" else "" }),
			"plain": "\n".join(lines),
		})
	return made
