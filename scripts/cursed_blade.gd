class_name CursedBlade
extends RefCounted








const Battle:= preload("res://scripts/battle.gd")

const ORIGIN:= "cursed_blade"
const SHAPES:= ["sword", "spear", "bow", "axe", "dagger", "mace"]

const LINE_SHAPE:= { "盾": "sword", "槍": "spear", "弓": "bow", "ならず者": "dagger", "工兵": "mace" }
const AXE_PATH:= "axe"

const STAGES:= [
	{ "need": 0, "drain": 1 },
	{ "need": 4, "drain": 2 },
	{ "need": 10, "drain": 3 },
	{ "need": 18, "drain": 5 },
	{ "need": 28, "drain": 7 },
]

const QUICK_NEEDS:= [0, 2, 5, 9, 14]

const BIG_TIMES:= 2

const ENGRAVED:= ["blade.engraved.0", "blade.engraved.1", "blade.engraved.2", "blade.engraved.3"]

const FATE_BREAK:= "break"
const FATE_SEAL:= "seal"
const FATE_ACCEPT:= "accept"
const FATES:= [FATE_BREAK, FATE_SEAL, FATE_ACCEPT]




const BREAK_HP:= 5
const BREAK_GOLD:= 50
const TOP_BREAK_HP:= 40
const TOP_BREAK_GOLD:= 400
const SEAL_HP:= 2
const ACCEPT_BLOOD:= 1

const SEALED_STATS:= ["guard_on_hit", "kill_energy", "demon_half"]

const AURA_COLOR:= Color(0.32, 0.12, 0.4)



static func item_id(stage: int, shape: String) -> String:
	return "cb%d_%s" % [clampi(stage, 1, STAGES.size()), shape if shape in SHAPES else "sword"]



static func is_blade(id: String) -> bool:
	return id.length() > 4 and id.begins_with("cb") and id[2].is_valid_int() and id[3] == "_"


static func stage_of_id(id: String) -> int:
	return int(id[2]) if is_blade(id) else 0


static func shape_of_id(id: String) -> String:
	return id.substr(4) if is_blade(id) else ""



static func active() -> bool:
	return not Run.blade.is_empty()



static func blood() -> int:
	return int(Run.blade.get("blood", 0))



# 段に上がるのに要る血。クイックモードは戦闘が少ないので、およそ半分
static func need_at(index: int) -> int:
	return QUICK_NEEDS[index] if Run.quick else int(STAGES[index]["need"])


static func stage(amount: int = -1) -> int:
	if amount < 0:
		amount = blood()
	var at:= 1
	for i in STAGES.size():
		if amount >= need_at(i):
			at = i + 1
	return at



static func blood_to_next() -> int:
	var now:= stage()
	if now >= STAGES.size():
		return 0
	return need_at(now) - blood()



static func stage_name(value: int) -> String:
	return L.t("blade.stage.%d" % clampi(value, 1, STAGES.size()))



static func owner(party: Array = Battle.party) -> Merc:
	for merc in party:
		if merc is Merc and is_blade(merc.weapon):
			return merc
	return null


static func holds(merc: Combatant) -> bool:
	return merc is Merc and is_blade(merc.weapon)




static func demon(merc: Combatant) -> bool:
	return holds(merc) and stage_of_id(merc.weapon) >= STAGES.size() and not sealed()



static func sealed() -> bool:
	return active() and Run.blade.get("fate", "") == FATE_SEAL



static func shape_for(merc: Merc) -> String:
	if merc.line() == "盾" and merc.path == AXE_PATH:
		return "axe"
	return LINE_SHAPE.get(merc.line(), "sword")



static func refit(merc: Merc) -> bool:
	if merc == null or not is_blade(merc.weapon):
		return false
	var fitted:= item_id(stage(), shape_for(merc))
	if fitted == merc.weapon:
		return false
	merc.weapon = fitted
	return true



static func start(party: Array) -> void:
	Run.blade = {}
	var first: Merc = owner(party)
	if first == null:
		return
	Run.blade = { "blood": 0, "owners": [{ "name": first.called(), "kills": 0 }], "fate": "", "pick": false, "asked": false }
	refit(first)




static func on_kill(merc: Merc, enemy: Enemy) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not active() or not holds(merc) or Run.blade.get("fate", "") in [FATE_SEAL, FATE_BREAK]:
		return lines
	var big: bool = enemy != null and (enemy.is_elite() or enemy.is_leader)
	var before:= stage()
	var gained: int = BIG_TIMES if big else 1

	# 最後の段（魔剣）まで育ったら、もう血を吸わない（最大 HP は減らない）
	var drain: int = 0 if before >= STAGES.size() else int(STAGES[before - 1]["drain"])
	Run.blade["blood"] = blood() + gained
	var owners: Array = Run.blade.get("owners", [])
	if not owners.is_empty():
		owners[-1]["kills"] = int(owners[-1].get("kills", 0)) + 1
	if drain <= 0:
		return lines
	merc.history["blade_drain"] = int(merc.history.get("blade_drain", 0)) + drain
	lines.append(L.t("blade.log.drink", { "name": MercTypes.shown_name(merc.display_name), "n": drain, "blood": blood() }))
	if merc.max_hp <= drain:

		merc.add_max_hp(-(merc.max_hp - 1))
		merc.history["blade_eaten"] = true
		merc.hp = 0
		lines.append(L.t("blade.log.eaten", { "name": MercTypes.shown_name(merc.display_name) }))
	else:
		merc.add_max_hp(-drain)
	if stage() > before:
		refit(merc)
		lines.append(L.t("blade.log.stage_up", { "stage": stage_name(stage()) }))
	return lines



static func after_battle(fallen: Array) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not active():
		return lines
	for merc in fallen:
		if holds(merc):
			Run.blade["pick"] = true
			lines.append(L.t("blade.after.fallen", { "name": MercTypes.shown_name(merc.display_name) }))
	return lines



static func can_hold(merc: Merc) -> bool:
	return merc != null and not merc.is_dead() and not merc.undead and not merc.escort and not merc.gear_locked(Equipment.WEAPON) and not DragonEgg.is_dragon(merc)


static func candidates(party: Array = Battle.party) -> Array:
	return party.filter(func(merc): return merc is Merc and can_hold(merc))



static func pass_to(merc: Merc) -> void:
	if merc == null or not can_hold(merc):
		return
	if merc.weapon != "":
		Repair.stash_put(merc.weapon, 0)
	merc.weapon = item_id(stage(), shape_for(merc))
	var owners: Array = Run.blade.get("owners", [])
	owners.append({ "name": merc.called(), "kills": 0 })
	Run.blade["owners"] = owners
	Run.blade["pick"] = false



static func auto_pick() -> void:
	if not Run.blade.get("pick", false):
		return
	var list:= candidates()
	if not list.is_empty():
		pass_to(list[0])



# 剣をどうするかを聞くのは、魔剣（最後の段）まで育ったときの1度だけ（壊すか受け入れるか）。2枚目の地図では聞かない
static func fate_due() -> bool:
	if not active() or owner() == null or Run.blade.get("fate", "") in [FATE_BREAK, FATE_SEAL]:
		return false
	return at_top() and not Run.blade.get("asked_top", false)


static func at_top() -> bool:
	return stage() >= STAGES.size()



static func fate_numbers(merc: Merc = null) -> Dictionary:
	if merc == null:
		merc = owner()
	var at:= stage()
	var drained: int = int(merc.history.get("blade_drain", 0)) if merc != null else 0
	# 魔剣（最後の段）を砕くと、吸われた分にかかわらず最大 HP ＋40・金 400
	if at >= STAGES.size():
		return { "heal": TOP_BREAK_HP, "heal_top": TOP_BREAK_HP, "gold": TOP_BREAK_GOLD, "seal_hp": at * SEAL_HP, "blood": at * ACCEPT_BLOOD, "stage": at }
	return { "heal": mini(at * BREAK_HP, drained), "heal_top": at * BREAK_HP, "gold": at * BREAK_GOLD, "seal_hp": at * SEAL_HP, "blood": at * ACCEPT_BLOOD, "stage": at }



static func fate_tip(fate: String) -> String:
	var n:= fate_numbers()
	var key:= "r478.fate.tip." + fate
	if fate == FATE_BREAK and at_top():
		key = "blade.fate.tip.break_top"
	return L.t(key, { "stage": n["stage"], "heal": n["heal"], "top": n["heal_top"], "gold": n["gold"], "hp": n["seal_hp"], "blood": n["blood"] })




static func choose_fate(fate: String) -> String:
	var n:= fate_numbers()
	Run.blade["asked"] = true
	if at_top():
		Run.blade["asked_top"] = true
	Run.blade["fate"] = fate
	var merc:= owner()
	match fate:
		FATE_BREAK:
			var break_lines: PackedStringArray = [L.t("blade.fate.done.break")]
			if merc != null:
				merc.weapon = { "sword": "iron_sword", "spear": "iron_spear", "bow": "hunting_bow", "axe": "hand_axe", "dagger": "dagger", "mace": "war_hammer" }.get(shape_of_id(merc.weapon), "iron_sword")
				if int(n["heal"]) > 0:
					merc.add_max_hp(int(n["heal"]))
					merc.history["blade_drain"] = maxi(int(merc.history.get("blade_drain", 0)) - int(n["heal"]), 0)
					break_lines.append(L.t("blade.fate.done.grow" if at_top() else "r478.fate.done.heal", { "name": MercTypes.shown_name(merc.display_name), "n": n["heal"] }))
			if int(n["gold"]) > 0:
				Tally.note_sale(L.t("r478.shards"), int(n["gold"]))
				Run.earn("blade", int(n["gold"]))
				break_lines.append(L.t("r478.fate.done.gold", { "n": n["gold"] }))
			return "\n".join(break_lines)
		FATE_SEAL:
			var seal_lines: PackedStringArray = [L.t("blade.fate.done.seal")]
			if merc != null:
				var cut: int = mini(int(n["seal_hp"]), merc.max_hp - 1)
				if cut > 0:
					merc.add_max_hp(-cut)
				seal_lines.append(L.t("r478.fate.done.seal_hp", { "name": MercTypes.shown_name(merc.display_name), "n": cut }))
			return "\n".join(seal_lines)
	var lines: PackedStringArray = [L.t("blade.fate.done.accept", { "name": MercTypes.shown_name(merc.display_name) if merc != null else "" })]
	var before:= stage()
	Run.blade["blood"] = blood() + int(n["blood"])
	lines.append(L.t("r478.fate.done.blood", { "n": n["blood"], "blood": blood() }))
	if stage() > before:
		refit(merc)
		lines.append(L.t("blade.log.stage_up", { "stage": stage_name(stage()) }))
	return "\n".join(lines)



static func ending_line() -> String:
	if not active():
		return ""
	var fate: String = Run.blade.get("fate", "")
	if fate == "":
		fate = FATE_ACCEPT
	var owners: Array = Run.blade.get("owners", [])
	var last: String = MercTypes.shown_name(owners[-1].get("name", "")) if not owners.is_empty() else ""
	return L.t("blade.ending." + fate, { "name": last, "stage": stage_name(stage()) })



static func blade_name(id: String) -> String:
	var shape:= Equipment.kind_name(shape_of_id(id))
	var at:= stage_of_id(id)
	if at >= 4:
		var owners: int = maxi(Array(Run.blade.get("owners", [])).size(), 1)
		var engraved:= L.t(ENGRAVED[mini(owners - 1, ENGRAVED.size() - 1)])
		return L.t("blade.name.demon" if at >= 5 else "blade.name.named", { "shape": shape, "engraved": engraved })
	return L.t("blade.name.plain", { "shape": shape })



static func detail_lines(id: String) -> PackedStringArray:
	var lines: PackedStringArray = []
	var at:= stage_of_id(id)
	var row: Dictionary = STAGES[at - 1]
	lines.append(L.t("blade.detail.stage", { "n": at, "stage": stage_name(at) }))
	if active():
		var next:= blood_to_next() if stage() == at else 0
		lines.append(L.t("blade.detail.blood", { "n": blood() }) + (L.t("blade.detail.next", { "n": next }) if next > 0 else ""))
	if at >= STAGES.size():
		lines.append(L.t("blade.detail.sated"))
	else:
		lines.append(L.t("blade.detail.drain", { "n": row["drain"], "big": int(row["drain"]) * BIG_TIMES }))

	if at >= STAGES.size():
		lines.append(L.t("blade.perk.demon"))
	if Run.blade.get("fate", "") == FATE_SEAL:
		lines.append(L.t("blade.detail.sealed"))
	if active():
		var names: PackedStringArray = []
		for one in Run.blade.get("owners", []):
			names.append(L.t("blade.detail.owner", { "name": MercTypes.shown_name(one.get("name", "")), "n": int(one.get("kills", 0)) }))
		lines.append(L.t("blade.detail.owners", { "list": L.t("item.sep.list").join(names) }))
	return lines



const STAGE_DAMAGE:= [1, 3, 5, 8, 12]



static func icon_path(id: String) -> String:
	if shape_of_id(id) == "sword":
		return "res://images/items/cb_stage_%d.png" % stage_of_id(id)
	return "res://images/items/cb_shape_%s.png" % shape_of_id(id)



static func aura_tint(value: int) -> Color:
	return Color.WHITE.lerp(Color(0.5, 0.36, 0.62), clampf(0.12 * value, 0.0, 0.6))
