class_name Surrender
extends RefCounted













const Battle:= preload("res://scripts/battle.gd")


const FACTIONS:= ["human", "bandit", "north", "cult", "kingdom"]


const BASE_HP:= 3
const MERCY_STEP:= 3

const FLAG_NEAR:= 10

const RANSOM:= [45, 60, 80, 105, 135]
const ELITE_RANSOM_TIMES:= 2

const STRIP_GOLD:= [15, 25, 35, 45, 60]
const ELITE_STRIP_PERCENT:= 150

const HIRE_MAX_TIER:= 3

const SPARE_FAME:= 2

const MEDAL_CAPTURES:= 3

const RANSOM_KIND:= "ransom"
const STRIP:= "strip"
const HIRE:= "hire"
const SPARE:= "spare"
const KINDS:= [RANSOM_KIND, STRIP, HIRE, SPARE]
const NAMES:= { "ransom": "surrender.name.ransom", "strip": "surrender.name.strip", "hire": "surrender.name.hire", "spare": "surrender.name.spare" }
const ICONS:= { "ransom": "sur_ransom", "strip": "sur_strip", "hire": "sur_hire", "spare": "sur_spare" }
const FLAG_ICON:= "white_flag"
const COLOR:= Color(0.93, 0.92, 0.84)
const RUMOR_NAME:= "surrender.rumor_name"

const BACKGROUNDS:= { "human": "guardsman", "bandit": "convict", "north": "woodcutter", "cult": "monk", "kingdom": "deserter" }


static var enabled:= true





static func can_surrender(enemy: Enemy) -> bool:


	return enemy.faction in FACTIONS and not enemy.is_leader and not enemy.mirrored and enemy.revenant.is_empty() and not enemy.no_surrender and (enemy.quest_id >= 0 or left_here() > 0)




const MAP_LIMIT:= 2



static func used_here() -> int:
	return Run.map_surrenders if Run.map_surrenders_act == Run.act else 0



static func left_here() -> int:
	return maxi(MAP_LIMIT - used_here(), 0)



static func count_one(enemy: Enemy) -> void:
	if enemy != null and enemy.quest_id >= 0:
		return
	Run.map_surrenders = used_here() + 1
	Run.map_surrenders_act = Run.act



static func left_line() -> String:
	return L.t("surrender.left_here", { "n": left_here(), "max": MAP_LIMIT })



static func threshold(faction: String) -> int:
	return BASE_HP + MERCY_STEP * mercy_count(faction) + Supplies.stat("surrender_hp")



static func mercy_count(_faction: String) -> int:
	return 0



static func should_surrender(living: Array) -> bool:
	if not enabled or living.size() != 1:
		return false
	var enemy: Enemy = living[0]
	return can_surrender(enemy) and enemy.hp > 0 and enemy.hp < enemy.max_hp and enemy.hp <= threshold(enemy.faction)




const SPARE_FITTING:= "cloth_grip"

const SPARE_WORD:= "止める"




static func spare_source(merc: Combatant, card: CardData) -> String:
	if not (merc is Merc):
		return ""
	if card != null and SPARE_FITTING in Fittings.ids_on(card):
		return Fittings.fitting_name(SPARE_FITTING)
	var gear: String = (merc as Merc).weapon
	if gear != "" and Equipment.stat(gear, "spare_blow") > 0:
		return Equipment.item_name(gear)
	return ""



static func spares(merc: Combatant, card: CardData, target: Combatant, living: Array) -> bool:
	if not enabled or not (target is Enemy) or living.size() != 1 or living[0] != target:
		return false
	return can_surrender(target as Enemy) and spare_source(merc, card) != ""





static var spare_check: Callable = Callable()




static func no_spare_reason(merc: Combatant, card: CardData, target: Combatant, living: Array) -> Array:
	if not enabled or not (target is Enemy) or living.size() != 1 or living[0] != target or spare_source(merc, card) == "":
		return []
	var enemy:= target as Enemy
	if can_surrender(enemy):
		return []

	var kind_ok: bool = enemy.faction in FACTIONS and not enemy.is_leader and not enemy.mirrored and enemy.revenant.is_empty() and not enemy.no_surrender
	if kind_ok and enemy.quest_id < 0 and left_here() <= 0:
		return [L.t("surrender.no_spare.map_word"), L.t("surrender.no_spare.map", { "max": MAP_LIMIT })]
	return [L.t("surrender.no_spare.kind_word"), L.t("surrender.no_spare.kind")]



static func flag_of(living: Array) -> int:
	if not enabled or living.size() != 1:
		return 0
	var enemy: Enemy = living[0]
	if not can_surrender(enemy):
		return 0
	var at:= threshold(enemy.faction)
	return at if enemy.hp <= at + FLAG_NEAR else 0




static func _tier(enemy: Enemy) -> int:
	return clampi(enemy.tier, 1, 5)



static func ransom_of(enemy: Enemy) -> int:
	return RANSOM[_tier(enemy) - 1] * (ELITE_RANSOM_TIMES if enemy.is_elite() else 1) * (100 + Supplies.stat("ransom_percent")) / 100


static func strip_gold_of(enemy: Enemy) -> int:
	return STRIP_GOLD[_tier(enemy) - 1] * (ELITE_STRIP_PERCENT if enemy.is_elite() else 100) / 100


static func hire_tier(enemy: Enemy) -> int:
	return mini(_tier(enemy), HIRE_MAX_TIER)



static func line_for(enemy: Enemy) -> String:
	var same:= MercTypes.line_of(enemy.type_id)
	if same != "" and same in MercTypes.open_lines():
		return same
	if enemy.faction == "bandit" and "ならず者" in MercTypes.open_lines():
		return "ならず者"
	if enemy.reach >= Reach.RANGED:
		return "弓"
	return "槍" if enemy.reach == 2 else "盾"



static func block_reason(kind: String, enemy: Enemy) -> String:
	match kind:
		RANSOM_KIND:
			if captive_count() >= captive_limit() and not _paid_now(enemy):
				return L.t("surrender.block.captives", { "n": captive_limit(), "names": L.t("surrender.sep.names").join(captives().map(func(one): return held_name(one))) })
		HIRE:
			if Origins.ORIGINS.get(Run.origin, {}).get("recruit_kin", "") == "greenskin":
				return L.t("surrender.block.greenskin")
			if Battle.party.filter(func(merc): return not merc.is_dead()).size() + Quests.lent_count() >= Run.max_party():
				return L.t("surrender.block.full", { "n": Run.max_party() })
			if Vows.active("no_refill"):
				return L.t("surrender.block.no_refill")
			if Vows.stat("max_recruit_tier", 99) < hire_tier(enemy):
				return L.t("surrender.block.recruits")
			if Vows.active("one_line") and Run.vow_line != "" and line_for(enemy) != Run.vow_line:
				return L.t("surrender.block.one_line")
	return ""





static func short_line(kind: String, enemy: Enemy) -> String:
	match kind:
		RANSOM_KIND:
			return L.t("surrender.short.ransom", { "n": ransom_of(enemy) })
		STRIP:
			return L.t("surrender.short.strip", { "n": strip_gold_of(enemy) })
		HIRE:
			return L.t("surrender.short.hire", { "job": MercTypes.job_name(MercTypes.LINES[line_for(enemy)][hire_tier(enemy) - 1]), "tier": hire_tier(enemy), "hp": enemy.hp })
		SPARE:
			return L.t("surrender.short.spare_full" if Run.shortcuts >= WorldMap.SHORTCUT_MAX else "surrender.short.spare_way", { "fame": SPARE_FAME })
	return ""



static func detail(kind: String, enemy: Enemy) -> String:
	var lines: PackedStringArray = []
	var faction_name: String = EnemyTypes.faction_name(enemy.faction)
	match kind:
		RANSOM_KIND:
			lines.append(L.t("surrender.detail.ransom", { "gold": ransom_of(enemy), "tier": _tier(enemy), "elite": L.t("surrender.detail.ransom_elite") if enemy.is_elite() else "" }))
			lines.append(L.t("surrender.detail.ransom_limit", { "n": captive_limit() }))
		STRIP:
			lines.append(L.t("surrender.detail.strip"))
			lines.append(L.t("surrender.detail.strip_gear", { "gear": Equipment.item_name(enemy.weapon) if enemy.weapon != "" else L.t("surrender.detail.strip_gear_none", { "grade": L.t("surrender.detail.elite") if enemy.is_elite() else "★%d" % _tier(enemy) }) }))
			lines.append(L.t("surrender.detail.strip_gold", { "n": strip_gold_of(enemy), "elite": L.t("surrender.detail.strip_gold_elite") if enemy.is_elite() else "" }))
		HIRE:
			var line:= line_for(enemy)
			var type_id: String = MercTypes.LINES[line][hire_tier(enemy) - 1]
			lines.append(L.t("surrender.detail.hire", { "line": MercTypes.line_name(line), "job": MercTypes.job_name(type_id), "tier": hire_tier(enemy), "max": HIRE_MAX_TIER }))
			lines.append(L.t("surrender.detail.hire_traits", { "hp": enemy.hp }))
			lines.append(L.t("surrender.detail.hire_wage", { "n": MercTypes.WAGES[hire_tier(enemy)] }))
		SPARE:

			if Run.shortcuts >= WorldMap.SHORTCUT_MAX:
				lines.append(L.t("surrender.short.spare_full", { "fame": SPARE_FAME }))
				lines.append(L.t("shortcut.full", { "max": WorldMap.SHORTCUT_MAX }))
			else:
				lines.append(L.t("surrender.detail.spare_way", { "n": SPARE_FAME }))
			lines.append(L.t("glossary.shortcut.text", { "max": WorldMap.SHORTCUT_MAX }))
	var why:= block_reason(kind, enemy)
	if why != "":
		lines.append(L.t("surrender.detail.blocked", { "why": why }))
	return "\n".join(lines)





static func captive_limit() -> int:
	return 1 + Supplies.stat("captive_room")



static func captives() -> Array:
	var list: Array = []
	if not Run.captive.is_empty():
		list.append(Run.captive)
	list.append_array(Run.captives_more)
	return list




static func held_name(held: Dictionary) -> String:
	var name:= String(held.get("name", ""))
	var japanese:= RegEx.create_from_string("[぀-ヿ一-鿿]").search(name) != null
	if japanese != (L.lang == "ja"):
		return EnemyTypes.type_name(String(held.get("type_id", "")), name)
	return name


static func captive_count() -> int:
	return captives().size()



# クイックモードは先に町が無いことが多いので、お尋ね者はその場で引き渡す
static func _paid_now(enemy: Enemy) -> bool:
	return Run.quick and not Quests.find(enemy.quest_id).is_empty()


static func capture(enemy: Enemy) -> PackedStringArray:
	var lines: PackedStringArray = []
	if _paid_now(enemy):
		Run.captures += 1
		lines.append(L.t("surrender.result.handed_wanted", { "name": enemy.display_name }) + Quests.complete(Quests.find(enemy.quest_id)))
		lines.append_array(Records.note_capture())
		lines.append_array(clear_mercy(enemy.faction))
		return lines
	var held:= { "name": enemy.display_name, "type_id": enemy.type_id, "faction": enemy.faction, "tier": _tier(enemy), "elite": enemy.is_elite(), "ransom": ransom_of(enemy) }

	var wanted: Dictionary = Quests.find(enemy.quest_id)
	if not wanted.is_empty():
		held["ransom"] = 0
		held["quest"] = enemy.quest_id
		wanted["state"] = "captured"
	if Run.captive.is_empty():
		Run.captive = held
	else:
		Run.captives_more.append(held)
	Run.captures += 1
	if wanted.is_empty():
		lines.append(L.t("surrender.result.captured", { "name": enemy.display_name, "n": ransom_of(enemy) }))
	else:
		lines.append(L.t("surrender.result.captured_wanted", { "name": enemy.display_name, "n": int(wanted.get("reward", 0)) }))
	lines.append_array(Records.note_capture())
	lines.append_array(clear_mercy(enemy.faction))
	return lines




static func redeem() -> void:
	var lines: PackedStringArray = []
	for held in captives():

		var wanted: Dictionary = Quests.find(int(held.get("quest", -1)))
		if not wanted.is_empty():
			lines.append(L.t("surrender.result.handed_wanted", { "name": held_name(held) }) + Quests.complete(wanted))
			continue
		var gold: int = int(held.get("ransom", 0))
		Run.earn("ransom", gold)
		lines.append(L.t("surrender.result.ransomed", { "name": held_name(held), "n": gold }))
	Run.captive = {}
	Run.captives_more = []
	if not lines.is_empty():
		Run.ransom_note = "\n".join(lines) if Run.ransom_note == "" else Run.ransom_note + "\n" + "\n".join(lines)



static func strip(enemy: Enemy) -> PackedStringArray:
	var lines: PackedStringArray = []
	var from_text:= L.t("surrender.result.from", { "name": enemy.display_name })

	var gear: String = enemy.weapon if enemy.weapon != "" else Equipment.roll_graded(Equipment.enemy_grade(enemy.type_id, enemy.is_elite()), "", "", enemy.faction)
	if gear != "":
		Run.stash.append(gear)
		lines.append(L.t("surrender.result.strip_gear", { "item": Equipment.item_name(gear), "grade": Grades.grade_name(Grades.of_item(gear)), "from": from_text }))

	if enemy.master_gear != "":
		Run.stash.append(enemy.master_gear)
		lines.append(L.t("surrender.result.strip_gear", { "item": Equipment.item_name(enemy.master_gear), "grade": Grades.grade_name(Grades.of_item(enemy.master_gear)), "from": from_text }))
		enemy.master_gear = ""
	var gold:= strip_gold_of(enemy)
	Run.earn("plunder", gold)
	lines.append(L.t("surrender.result.strip_gold", { "n": gold }))
	lines.append_array(clear_mercy(enemy.faction))
	return lines



static func make_hire(enemy: Enemy, taken_names: Array) -> Merc:
	var tier:= hire_tier(enemy)
	var line:= line_for(enemy)
	var names: Array = MercTypes.NAMES.filter(func(candidate): return candidate not in taken_names)
	var merc:= Merc.new(MercTypes.LINES[line][tier - 1], names.pick_random() if not names.is_empty() else MercTypes.NAMES.pick_random())
	merc.set_trait(_pick_trait(true, []))
	merc.set_trait(_pick_trait(false, merc.traits))
	if Backgrounds.enabled:
		merc.set_background(BACKGROUNDS.get(enemy.faction, Backgrounds.roll()))
	merc.set_look(MercTypes.roll_look())

	Paths.randomize(merc)

	merc.hp = clampi(enemy.hp, 1, merc.max_hp)
	merc.history["joined"] = L.t("surrender.joined", { "where": WorldMap.story_where() if not Run.map.is_empty() else "", "name": enemy.display_name })
	return merc


static func _pick_trait(good: bool, have: Array) -> String:
	var pool: Array = Traits.TRAITS.keys().filter(func(id): return Traits.TRAITS[id]["good"] == good and Traits.fits(id, have))
	return pool.pick_random() if not pool.is_empty() else ""



static func spare(enemy: Enemy) -> PackedStringArray:
	var lines: PackedStringArray = []
	Run.mercy_fame += SPARE_FAME
	Run.spared += 1
	lines.append(L.t("surrender.result.spared", { "name": enemy.display_name, "n": SPARE_FAME }))
	lines.append(L.t("surrender.result.shortcut", { "text": WorldMap.gain_shortcut() }))
	return lines



static func spread_mercy(faction: String) -> String:
	if Run.mercy_act != Run.act:
		Run.mercy = {}
		Run.mercy_act = Run.act
	var before:= mercy_count(faction)
	Run.mercy[faction] = before + 1
	var faction_name: String = EnemyTypes.faction_name(faction)
	return L.t("surrender.result.rumor_spread", { "rumor": L.t(RUMOR_NAME), "faction": faction_name, "hp": threshold(faction) })



static func clear_mercy(faction: String) -> PackedStringArray:
	Run.mercy.erase(faction)
	return PackedStringArray()



static func rumor_line(faction: String) -> String:
	if mercy_count(faction) <= 0:
		return ""
	return L.t("surrender.rumor_line", { "rumor": L.t(RUMOR_NAME), "hp": threshold(faction) })



static func flag_text(at: int) -> String:
	return L.t("surrender.flag_text", { "hp": at })



static func kind_name(kind: String) -> String:
	return L.t(NAMES.get(kind, ""))



static var auto_turn:= 0
static func auto_pick(enemy: Enemy) -> String:
	for n in KINDS.size():
		var kind: String = KINDS[(auto_turn + n) % KINDS.size()]
		if block_reason(kind, enemy) == "":
			auto_turn += 1
			return kind
	return SPARE
