class_name Tavern
extends RefCounted

const Battle:= preload("res://scripts/battle.gd")

















const ACE:= "ace"
const FRIEND:= "friend"
const NOTABLE:= "notable"
# 倒れた★3以上の傭兵の弟子（遺志を継ぐ者）
const HEIR:= "heir"
const KIND_NAMES:= { ACE: "tavern.kind_names.ace", FRIEND: "tavern.kind_names.friend", NOTABLE: "tavern.kind_names.notable", HEIR: "tavern.kind_names.heir" }
const KIND_COLORS:= { ACE: Color(0.75, 0.8, 0.9), FRIEND: Color(0.8, 0.7, 0.95), NOTABLE: Color(1.0, 0.82, 0.35), HEIR: Color(0.95, 0.6, 0.45) }
const SLOTS:= 3

const FRIEND_CHANCE:= 30




const HIRE_PERCENT:= { ACE: 180, FRIEND: 85, HEIR: 100 }

const BASE_TIERS:= [1, 2, 3, 4]

const ACE_TRAITS:= 2


const FRIEND_CAPS:= [2, 3, 4, 4]


static func base_tier(act: int) -> int:
	return BASE_TIERS[clampi(act, 0, BASE_TIERS.size() - 1)]


static func ace_tier(act: int) -> int:
	return mini(base_tier(act) + 1, Contracts.MAX_TIER)



static func friend_cap(act: int) -> int:
	return FRIEND_CAPS[clampi(act, 0, FRIEND_CAPS.size() - 1)]






static func stock(node: Dictionary, act: int, taken: Array = []) -> void:
	node["notable_hint"] = randi() % 100 < Notables.CHANCE
	node["notable"] = ""
	if node["notable_hint"]:
		node["notable"] = Notables.pick(Notables.candidates(act, false).filter(func(id): return id not in taken))



static func _notable_pool(node: Dictionary, act: int) -> Array:
	var pool:= []
	if not node.get("notable_hint", false):
		return pool
	if Notables.available(node.get("notable", ""), act, false):
		pool.append(node["notable"])

	for id in Notables.candidates(act, true):
		if Notables.NOTABLES[id].get("needs", "") == "debt" and id not in pool and id not in node.get("notable_skip", []):
			pool.append(id)
	return pool



static func preview_lines(node: Dictionary, act: int = Run.act) -> PackedStringArray:
	var lines: PackedStringArray = []
	var known: bool
	if node.has("tavern"):

		known = node["tavern"].any(func(slot): return slot["kind"] == NOTABLE and not slot.get("gone", false))
	else:
		known = not _notable_pool(node, act).is_empty()
	if known:
		lines.append(L.t("tavern.preview_notable"))
	return lines





static func enter(node: Dictionary, act: int = Run.act) -> void:
	if node.has("tavern"):
		return
	node["tavern"] = roll(node, act)
	for slot in node["tavern"]:
		if not slot.has("kind"):
			continue
		if slot["kind"] == NOTABLE:

			Records.note_notable(slot["id"], "met")
		elif slot["kind"] == FRIEND:
			Run.friends_seen.append(slot["key"])



static func roll(node: Dictionary, act: int) -> Array:
	var slots:= []
	var taken: Array = Battle.party.map(func(merc): return merc.display_name)
	taken.append_array(node.get("name_skip", []))
	var notable_pool:= _notable_pool(node, act)

	var only: String = Origins.ORIGINS.get(Run.origin, {}).get("notable_only", "")
	if only != "":
		notable_pool = notable_pool.filter(func(id): return id == only)
	var notable_id: String = Notables.pick(notable_pool)
	if notable_id != "":
		var notable:= Notables.make_for_act(notable_id, act)
		taken.append(notable.display_name)
		slots.append({ "kind": NOTABLE, "id": notable_id, "pack": SaveGame.pack_merc(notable), "gone": false })


	var friend_entry:= {}
	var friend_at:= -1

	var picked:= hearth_friend(taken)
	if not picked.is_empty():
		friend_entry = picked
		Run.hearth_met = true
		taken.append(friend_entry["pack"].get("name", ""))
		friend_at = slots.size()
		slots.append({})
	elif randi() % 100 < FRIEND_CHANCE and MercTypes.recruit_kin() == "":
		friend_entry = pick_friend(taken)
		if not friend_entry.is_empty():
			taken.append(friend_entry["pack"].get("name", ""))
			friend_at = slots.size()
			slots.append({})


	# 倒れた★3以上の傭兵の弟子：どの系統・職でも出る★2（雇うと、師の戦功の 75% を一度に受け取る）
	if not Run.heir_pending.is_empty():
		var will: Dictionary = Run.heir_pending.pop_front()
		var pupil:= MercTypes.make_recruit(taken, 2, MercTypes.LINES.keys().pick_random(), false)
		if pupil != null:
			pupil.will_of = String(will.get("name", ""))
			pupil.will_merit = int(will.get("merit", 0))
			taken.append(pupil.display_name)
			slots.push_front({ "kind": HEIR, "pack": SaveGame.pack_merc(pupil), "gone": false })
			# 先頭に入れたぶん、取っておいた旧友の席も1つ後ろへずれる（ずらさないと、空の席が残っていた）
			if friend_at >= 0:
				friend_at += 1

	var lines: Array = MercTypes.recruit_line_order()

	lines = Remake.partner_first(lines)
	if Vows.active("one_line") and Run.vow_line != "":
		lines = [Run.vow_line]
	var used_traits:= []
	var count:= 0

	# 難しさで候補の数に上限がある（Run.hire_limit）。
	var slot_count: int = Origins.stat(Run.origin, "tavern_slots", SLOTS)
	var limit:= Run.hire_limit()
	if limit > 0:
		slot_count = mini(slot_count, limit)
	# デイリー「名のある酒場」：名のある傭兵だけ。候補が残っていなければ、腕利きを代わりに出す
	if Daily.rule("named_tavern"):
		slots = slots.filter(func(slot): return not slot.is_empty() and slot["kind"] == NOTABLE)
		friend_at = -1
		var more: Array = Notables.candidates(act, true).filter(func(id): return not slots.any(func(slot): return slot["id"] == id))
		# 入れ替えのときは、さっきまでいた者を外す（外すと足りないときは、外さない）
		var fresh: Array = more.filter(func(id): return id not in node.get("notable_skip", []))
		if slots.size() + fresh.size() >= slot_count:
			more = fresh
		while slots.size() < slot_count and not more.is_empty():
			var more_id:= Notables.pick(more)
			more.erase(more_id)
			var known:= Notables.make_for_act(more_id, act)
			taken.append(known.display_name)
			slots.append({ "kind": NOTABLE, "id": more_id, "pack": SaveGame.pack_merc(known), "gone": false })
	while slots.size() < slot_count:
		var ace:= make_ace(ace_tier(act), lines[count % lines.size()], taken, used_traits)
		count += 1
		taken.append(ace.display_name)
		used_traits.append_array(ace.traits)
		slots.append({ "kind": ACE, "pack": SaveGame.pack_merc(ace), "gone": false })
	if friend_at >= 0:
		var ace_top:= 0
		for slot in slots:
			if not slot.is_empty() and slot["kind"] == ACE:
				ace_top = maxi(ace_top, SaveGame.unpack_merc(slot["pack"]).tier)
		var friend:= MercTypes.make_old_friend(friend_entry, friend_cap(act), ace_top if ace_top > 0 else ace_tier(act))
		slots[friend_at] = { "kind": FRIEND, "pack": SaveGame.pack_merc(friend), "key": friend_key(friend_entry),
			"say": L.t(Notables.FRIEND_LINES.pick_random()), "gone": false }
	# 名のある者や旧友で上限を超えたぶんは出さない（先に並んだ者を残す）。
	if limit > 0 and slots.size() > limit:
		slots = slots.slice(0, limit)
	return slots




static func make_ace(tier: int, line: String, taken_names: Array, used_traits: Array = []) -> Merc:
	var names: Array = MercTypes.NAMES.filter(func(candidate): return candidate not in taken_names)
	var merc:= Merc.new(MercTypes.LINES[line][tier - 1], names.pick_random() if not names.is_empty() else MercTypes.NAMES.pick_random())
	if Traits.enabled:
		var ids:= []
		for attempt in ACE_TRAITS:
			var good: Array = Traits.TRAITS.keys().filter(func(id): return Traits.TRAITS[id]["good"] and Traits.fits(id, ids))
			var fresh: Array = good.filter(func(id): return id not in used_traits)
			var pool: Array = fresh if not fresh.is_empty() else good
			if not pool.is_empty():
				ids.append(pool.pick_random())
		merc.set_traits(ids)
	merc.set_background(Backgrounds.roll())
	merc.set_look(MercTypes.roll_look())

	var kin:= MercTypes.recruit_kin()
	if kin != "":
		merc.display_name = MercTypes.kin_name(kin, taken_names)
		merc.set_kin(kin)
	Paths.randomize(merc)
	return merc





static func friend_key(entry: Dictionary) -> String:
	return "%s|%s" % [entry.get("pack", {}).get("name", ""), entry.get("origin", "")]



static func open_friends(taken_names: Array = []) -> Array:
	return Records.old_friends().filter(func(entry):
		return friend_key(entry) not in Run.friends_seen and entry["pack"].get("name", "") not in taken_names)



static func hearth_friend(taken_names: Array = []) -> Dictionary:
	if Run.hearth_pick == "" or Run.hearth_met:
		return {}
	var entry:= Records.guard_entry(Run.hearth_pick)
	if entry.is_empty() or not entry.get("pack", {}) is Dictionary or not MercTypes.TYPES.has(entry["pack"].get("type_id", "")) or entry["pack"].get("name", "") in taken_names:
		return {}
	return entry


static func pick_friend(taken_names: Array = []) -> Dictionary:
	var pool:= open_friends(taken_names)
	return pool.pick_random() if not pool.is_empty() else {}





static func slots() -> Array:
	if not Market.in_town():
		return []
	var node: Dictionary = Market.town()
	enter(node)
	# 前の版で作られた空の席（中身の無い候補）は外す
	node["tavern"] = Array(node["tavern"]).filter(func(slot): return slot is Dictionary and slot.has("pack") and slot.has("kind"))
	return node["tavern"]



static func merc_of(slot: Dictionary) -> Merc:
	return SaveGame.unpack_merc(slot["pack"]) if not slot.get("gone", false) else null



static func normal_cost(merc: Merc) -> int:
	var cost: int = MercTypes.HIRE_COSTS[merc.tier] * Traits.hire_percent(merc.traits, Backgrounds.stat(merc.background, "hire_percent")) / 100
	return _cost_mods(merc, cost)




static func ace_cost(merc: Merc) -> int:
	var cost: int = MercTypes.HIRE_COSTS[merc.tier] * (100 + Traits.GOOD_HIRE_PERCENT * Traits.MAX_ROLLED_GOOD) / 100
	return _cost_mods(merc, cost)



static func _cost_mods(merc: Merc, cost: int) -> int:

	if merc.line() == "弓":
		cost = cost * Origins.stat(Run.origin, "bow_hire_percent", 100) / 100

	cost = Run.hire_markup(cost)

	if not merc.undead:
		cost = cost * Origins.stat(Run.origin, "living_hire_percent", 100) / 100

	return cost * (100 - mini(Supplies.stat("hire_discount"), 100)) / 100




static func hire_cost(slot: Dictionary) -> int:
	if slot["kind"] == NOTABLE:
		return Run.with_credit(Notables.arrival_cost(slot["id"], SaveGame.unpack_merc(slot["pack"]).tier))
	var merc:= SaveGame.unpack_merc(slot["pack"])
	if slot["kind"] == ACE:
		return Run.with_credit(ace_cost(merc))
	return Run.with_credit(normal_cost(merc) * HIRE_PERCENT[slot["kind"]] / 100)



static func block_reason(slot: Dictionary) -> String:
	if slot.get("gone", false):
		return L.t("tavern.block.hired")
	if Battle.party.size() + Quests.lent_count() >= Run.max_party():
		return L.t("tavern.block.full")

	if slot["kind"] == NOTABLE and Notables.NOTABLES.get(slot.get("id", ""), {}).has("pair") and Battle.party.size() + Quests.lent_count() + 2 > Run.max_party():
		return L.t("tavern.block.need_two")
	var merc:= SaveGame.unpack_merc(slot["pack"])
	if Vows.join_block(merc) != "":
		return Vows.join_block(merc)

	if Vows.stat("max_recruit_tier", 99) <= 1:
		return L.t("tavern.block.vow_recruits")
	if not Run.can_afford(hire_cost(slot)):
		return L.t("tavern.block.no_gold")
	return ""



static func hire(index: int) -> Merc:
	var all:= slots()
	if index < 0 or index >= all.size() or block_reason(all[index]) != "":
		return null
	var slot: Dictionary = all[index]
	var merc:= SaveGame.unpack_merc(slot["pack"])
	Run.spend("hire", hire_cost(slot))
	if slot["kind"] == HEIR:
		merc.merit += merc.will_merit
		merc.will_merit = 0
	Battle.party.append(merc)
	merc.history["joined"] = WorldMap.story_where()
	slot["gone"] = true

	if slot["kind"] == FRIEND and String(merc.old_guard.get("gid", "")) != "":
		Records.set_guard_away(String(merc.old_guard["gid"]), true)
	if slot["kind"] == NOTABLE:

		Run.notables_hired.append(slot["id"])
		Records.note_notable(slot["id"], "hired")

		var pair_id: String = Notables.NOTABLES[slot["id"]].get("pair", "")
		if pair_id != "":
			var partner:= Notables.make_for_act(pair_id, Run.act)
			Battle.party.append(partner)
			partner.history["joined"] = WorldMap.story_where()
			Run.notables_hired.append(pair_id)
			Records.note_notable(pair_id, "met")
			Records.note_notable(pair_id, "hired")
	return merc
