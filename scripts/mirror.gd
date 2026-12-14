class_name Mirror
extends RefCounted














const HP_PERCENT:= 150

const MAX_MEMBERS:= 5

const TYPE_ID:= "mr_merc"

const FALLBACK_LINE:= "盾"





static func choose(skip_first: bool = false) -> void:
	Run.mirror = {}
	var history: Array = Records.data.get("history", [])
	var best:= -1
	var best_score:= -1
	for i in history.size():
		if i == 0 and skip_first:
			continue
		var entry = history[i]
		if not (entry is Dictionary) or not entry.get("cleared", false) or not (entry.get("survivors", []) is Array) or entry.get("survivors", []).is_empty():
			continue

		var score: int = (2 if entry.get("origin", "") != Run.origin else 0) + (1 if entry.get("calamity", "") != Run.calamity else 0)
		if score > best_score:
			best = i
			best_score = score
	if best >= 0:
		Run.mirror = from_summary(history[best], best)



static func from_summary(summary: Dictionary, index: int = 0) -> Dictionary:
	var survivors: Array = summary.get("survivors", []).filter(func(entry): return entry is Dictionary)

	if survivors.size() > MAX_MEMBERS:
		var order: Array = range(survivors.size())
		order.sort_custom(func(a, b):
			var tier_a: int = int(survivors[a].get("tier", 1))
			var tier_b: int = int(survivors[b].get("tier", 1))
			return tier_a > tier_b if tier_a != tier_b else a < b)
		var keep: Array = order.slice(0, MAX_MEMBERS)
		keep.sort()
		survivors = keep.map(func(i): return survivors[i])
	var members:= []
	for entry in survivors:
		members.append(member_from(entry))
	var leader:= 0
	for i in members.size():
		if members[i]["tier"] > members[leader]["tier"]:
			leader = i
	return { "origin": summary.get("origin", ""), "calamity": summary.get("calamity", ""), "difficulty": int(summary.get("difficulty", 0)),
		"index": index, "members": members, "leader": leader }



# ghost: 相手が山札・手札を持つゴースト（賭け試合・友人戦）のとき。前の「傭兵ごとに毎ターン1つ行動」の並び（pattern_for）は作らない
static func member_from(entry: Dictionary, ghost: bool = false) -> Dictionary:
	var merc:= _restore(entry)
	var line: String = merc.line()
	var born_armor: int = int(MercTypes.TYPES[merc.type_id].get("armor", 0)) + merc.bonus_armor
	var gear: Array = merc.gear().filter(func(id): return Equipment.ITEMS.has(id) and not Equipment.ITEMS[id].get("unique", false))
	return {
		"name": merc.called(), "job": merc.job_name, "tier": merc.tier, "type_id": merc.type_id, "look": merc.look,

		"personality": Chatter.mood_of(merc) if Chatter.mood_of(merc) != "" else Chatter.UNDEAD_MOOD,

		"image": Notables.image_path(merc.notable, MercTypes.image_path(merc.type_id, merc.look)),
		"max_hp": maxi(merc.max_hp * HP_PERCENT / 100, 1), "armor": born_armor,
		"reach": Enemy.REVENANT_REACH.get(line, 1),
		"pattern": [{ "label": "ui2.ghost.idle", "ghost_idle": true }] if ghost else pattern_for(merc), "gear": gear,
		"path": Paths.path_name(merc.path) if merc.path != "" else "", "technique": Techniques.technique_name(merc.technique) if merc.technique != "" else "",
	}



static func _restore(entry: Dictionary) -> Merc:
	var packed = entry.get("pack", {})
	if packed is Dictionary and MercTypes.TYPES.has(packed.get("type_id", "")):
		var restored:= SaveGame.unpack_merc(packed)
		if restored != null:
			return restored
	var type_id: String = entry.get("type_id", "")
	if not MercTypes.TYPES.has(type_id):

		var line: String = entry.get("line", FALLBACK_LINE)
		var jobs: Array = MercTypes.LINES.get(line, MercTypes.LINES[FALLBACK_LINE])
		type_id = jobs[clampi(int(entry.get("tier", 1)), 1, jobs.size()) - 1]
	var merc:= Merc.new(type_id, String(entry.get("name", L.t("mirror.nameless"))))
	return merc




# 前の「傭兵ごとに毎ターン1つ行動」の並びを作った回数（賭け試合・友人戦で 0 のままか確かめる）
static var old_ai_calls:= 0


static func pattern_for(merc: Merc) -> Array:
	old_ai_calls += 1
	var attacks:= []
	var guards:= []
	for path in merc.cards:
		var card:= load(path) as CardData
		if card == null or card.unplayable or card.technique:
			continue
		if card.damage > 0:
			attacks.append(card)
		elif card.block + card.block_self + card.block_front + card.block_all > 0:
			guards.append(card)
	attacks.sort_custom(func(a, b): return a.scaled(a.damage, merc.tier) * a.hits > b.scaled(b.damage, merc.tier) * b.hits)
	guards.sort_custom(func(a, b): return _block_of(a, merc.tier) > _block_of(b, merc.tier))
	var attack: Dictionary = action_from(attacks[0], merc.tier) if not attacks.is_empty() else { "damage": 4 + merc.tier * 2 }
	var guard: Dictionary = action_from(guards[0], merc.tier) if not guards.is_empty() else { "block": 3 + merc.tier * 2 }
	var special: Dictionary = {}
	var technique_card: CardData = merc.technique_card() if merc.technique != "" and merc.tier >= Techniques.FIRST_TIER else null
	if technique_card != null:
		special = action_from(technique_card, merc.tier)
	elif attacks.size() > 1:
		special = action_from(attacks[1], merc.tier)
	else:
		special = attack.duplicate()
	return EnemyTypes.one_guard_break([attack, guard, special])


static func _block_of(card: CardData, tier: int) -> int:
	return card.scaled(maxi(maxi(card.block, card.block_self), maxi(card.block_front, card.block_all)), tier)



static func action_from(card: CardData, tier: int) -> Dictionary:
	var action:= { "label": card.shown_name(), "card": card.resource_path }
	if card.damage > 0:
		var amount: int = card.scaled(card.damage, tier)
		if card.target_all:
			action["damage_all"] = amount * maxi(card.hits, 1)
		else:
			action["damage"] = amount
			if card.hits > 1:
				action["hits"] = card.hits
			if card.armor_break:
				action["armor_break"] = true


			elif card.ignore_block or card.piercing:
				action["shield_break"] = true
			if card.target_rear:
				action["target_back"] = true
			if card.push_back:
				action["knockback"] = true
	if card.block_all > 0:
		action["allies_block"] = card.scaled(card.block_all, tier)
	elif _block_of(card, tier) > 0:
		action["block"] = _block_of(card, tier)

	var statuses:= { "enemy_statuses": "player_statuses", "all_enemy_statuses": "all_statuses", "self_statuses": "self_statuses",
		"allies_statuses": "allies_statuses" }
	for field in statuses:
		var given: Dictionary = card.get(field)
		for id in given:
			if not Status.INFO.has(id):
				continue
			if not action.has(statuses[field]):
				action[statuses[field]] = {}
			action[statuses[field]][id] = maxi(card.st(field, id, tier), 1)

	if action.size() <= 2:
		action["block"] = 3 + tier * 2
	return action



static func as_type(member: Dictionary) -> Dictionary:
	var type: Dictionary = EnemyTypes.TYPES[TYPE_ID].duplicate()
	type["name"] = member.get("name", type["name"])
	type["tier"] = int(member.get("tier", 1))
	type["max_hp"] = int(member.get("max_hp", type["max_hp"]))
	type["armor"] = int(member.get("armor", 0))
	type["reach"] = int(member.get("reach", 1))
	type["pattern"] = member.get("pattern", type["pattern"])
	if ResourceLoader.exists(member.get("image", "")):
		type["image"] = member["image"]
	if MercTypes.TYPES.has(member.get("type_id", "")):
		type["size"] = MercTypes.TYPES[member["type_id"]]["size"]
	return type



static func contract() -> Dictionary:
	var members: Array = Run.mirror.get("members", [])
	if members.is_empty():
		return {}
	var encounter:= []
	var weapons:= {}
	var all_gear:= []
	for i in members.size():
		encounter.append(TYPE_ID)
		var gear: Array = members[i].get("gear", [])
		all_gear.append_array(gear)
		if not gear.is_empty():
			weapons[i] = gear[0]

	var loot: String = Run.mirror.get("loot", "")
	if loot == "":
		loot = all_gear.pick_random() if not all_gear.is_empty() else Equipment.roll_relic("")
		if loot == "":
			loot = Equipment.roll_quality(Equipment.FINE)
		Run.mirror["loot"] = loot
	return {
		"name": L.t("mirror.contract_name", { "heading": heading() }),
		"faction": "mirror",
		"encounter": encounter,
		"skulls": 3,
		"reward": TrueCalamity.GATE_GOLD["mirror"],
		"merit": TrueCalamity.GATE_MERIT["mirror"],
		"weapons": weapons,
		"boss": "gate_mirror",
		"gate": "mirror",
		"leader": int(Run.mirror.get("leader", 0)),
		"loot": loot,
		"fitting": "",

		"open": true,
		"mirror": members,
	}



static func heading() -> String:
	var origin: String = Origins.origin_name(Run.mirror.get("origin", ""), L.t("mirror.no_origin"))
	var calamity: String = Calamities.calamity_name(Run.mirror.get("calamity", ""), L.t("mirror.no_calamity"))
	var index: int = int(Run.mirror.get("index", 0))
	var when:= L.t("mirror.newest") if index <= 0 else L.t("mirror.nth", { "n": index + 1 })
	return L.t("mirror.heading", { "origin": origin, "calamity": calamity, "when": when })



static func short_heading() -> String:
	var origin: String = Origins.origin_name(Run.mirror.get("origin", ""), L.t("mirror.no_origin"))
	var calamity: String = Calamities.calamity_name(Run.mirror.get("calamity", ""), L.t("mirror.no_calamity"))
	var index: int = int(Run.mirror.get("index", 0))
	return L.t("mirror.short_heading", { "origin": origin, "calamity": calamity, "when": L.t("mirror.short_newest") if index <= 0 else L.t("mirror.short_nth", { "n": index + 1 }) })



static func member_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	var members: Array = Run.mirror.get("members", [])
	for i in members.size():
		var member: Dictionary = members[i]
		lines.append(L.t("mirror.member", { "leader": L.t("contract.leader_mark") if i == int(Run.mirror.get("leader", 0)) else "", "name": member["name"], "job": member["job"],
			"stars": "★".repeat(member["tier"]), "hp": member["max_hp"], "armor": L.t("mirror.member_armor", { "n": member["armor"] }) if member["armor"] > 0 else "" }))
	return lines
