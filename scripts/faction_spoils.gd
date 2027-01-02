class_name FactionSpoils
extends RefCounted










const BEAST:= "beast"
const GREENSKIN:= "greenskin"
const UNDEAD:= "undead"
const KINDS:= [BEAST, GREENSKIN, UNDEAD]
const NAMES:= { BEAST: "spoils.name.beast", GREENSKIN: "spoils.name.greenskin", UNDEAD: "spoils.name.undead" }

const SHORT:= { BEAST: "spoils.short.beast", GREENSKIN: "spoils.short.greenskin", UNDEAD: "spoils.short.undead" }
const ICONS:= { BEAST: "spoil_butcher", GREENSKIN: "spoil_trophy", UNDEAD: "spoil_grave" }
const COLOR:= Color(0.85, 0.8, 0.62)

const BEAST_FUR_CHANCE:= 50
const FUR:= "tr_fur"

const TROPHY_GOLD:= [15, 25, 35, 45, 55]
const ELITE_TROPHY_TIMES:= 2

const BUTCHER_GOLD:= [10, 15, 20, 30, 35]
const ELITE_BUTCHER_TIMES:= 2

const TOUGH_FACTIONS:= [BEAST, GREENSKIN, UNDEAD]
const TOUGH_HP_PERCENT:= 110
const TOUGH_TOP_TIER:= 2

const GRAVE_GOLD_CHANCE:= 60
const GRAVE_GOLD:= [15, 20, 30, 40, 50]

const MINION_TIERS:= [2, 4, 5]


static var enabled:= true



static func active() -> bool:
	return enabled and Fittings.materials_enabled and Fittings.goods_enabled and Run.act < 3



static func line_of(faction: String) -> String:
	return L.t("spoils.line", { "name": spoil_name(faction), "short": L.t(SHORT[faction]) }) if faction in KINDS else ""



static func spoil_name(faction: String) -> String:
	return L.t(NAMES[faction]) if NAMES.has(faction) else ""




static func tough_hp_percent(faction: String, tier: int) -> int:
	return TOUGH_HP_PERCENT if faction in TOUGH_FACTIONS and tier >= 1 and tier <= TOUGH_TOP_TIER else 100



static func detail(faction: String) -> String:
	match faction:
		BEAST:
			return L.t("spoils.detail.beast", { "gold": L.t("spoils.sep").join(BUTCHER_GOLD.map(func(gold): return str(gold))) })
		GREENSKIN:
			return L.t("spoils.detail.greenskin", { "gold": L.t("spoils.sep").join(TROPHY_GOLD.map(func(gold): return str(gold))) })
		UNDEAD:
			return L.t("spoils.detail.undead", { "gold": L.t("spoils.sep").join(GRAVE_GOLD.map(func(gold): return str(gold))) })
	return ""



static func tier_of(enemy: Enemy) -> int:
	if enemy.tier > 0:
		return clampi(enemy.tier, 1, 5)
	return MINION_TIERS[clampi(Run.act, 0, MINION_TIERS.size() - 1)]



static func _counts(enemy: Enemy, faction: String) -> bool:
	return enemy.faction == faction and not enemy.fled and not enemy.is_leader and not enemy.surrendered




static func on_win(defeated: Array) -> Dictionary:
	var lines: PackedStringArray = []
	var cards: Array = []
	if not active():
		return { "lines": lines, "cards": cards }

	var beasts: Array = defeated.filter(func(enemy): return _counts(enemy, BEAST))
	if not beasts.is_empty():

		var butcher_total:= 0
		for enemy in beasts:
			butcher_total += BUTCHER_GOLD[tier_of(enemy) - 1] * (ELITE_BUTCHER_TIMES if enemy.is_elite() else 1)
		Run.earn("butcher", butcher_total)
		lines.append(L.t("spoils.butcher_gold", { "gold": butcher_total, "n": beasts.size() }))
		cards.append({ "kind": "gold", "icon": ICONS[BEAST], "title": L.t("spoils.butcher_title"), "value": butcher_total })
		var materials: Array = []
		for enemy in beasts:
			for id in Fittings.materials_of(enemy.type_id):
				if Fittings.FITTINGS.has(id) and not Fittings.is_junk(id):
					materials.append(id)
		if randi() % 100 < BEAST_FUR_CHANCE or materials.is_empty():
			lines.append(L.t("spoils.head", { "name": spoil_name(BEAST) }) + Trade.gain_drop(FUR, L.t("spoils.butchered")))
			cards.append({ "kind": "note", "icon": ICONS[BEAST], "title": spoil_name(BEAST), "text": Trade.good_name(FUR) + L.t("spoils.plus_one"), "color": COLOR })
		else:
			var picked: String = materials.pick_random()
			Run.fittings.append(picked)
			Records.note_fitting(picked)
			lines.append(L.t("spoils.beast_material", { "item": Fittings.fitting_name(picked), "grade": Fittings.grade_name(picked) }))
			cards.append({ "kind": "note", "icon": ICONS[BEAST], "title": spoil_name(BEAST), "text": Fittings.fitting_name(picked) + L.t("spoils.plus_one"), "color": COLOR })

	var greens: Array = defeated.filter(func(enemy): return _counts(enemy, GREENSKIN))
	if not greens.is_empty():
		var total:= 0
		for enemy in greens:
			var gold: int = TROPHY_GOLD[tier_of(enemy) - 1] * (ELITE_TROPHY_TIMES if enemy.is_elite() else 1)
			Run.trophies.append(gold)
			total += gold
		lines.append(L.t("spoils.trophy_gain", { "n": greens.size(), "gold": total, "held": Run.trophies.size() }))
		cards.append({ "kind": "note", "icon": ICONS[GREENSKIN], "title": "%s ×%d" % [spoil_name(GREENSKIN), greens.size()], "text": L.t("spoils.trophy_card", { "gold": total }), "color": COLOR })

	var dead: Array = defeated.filter(func(enemy): return _counts(enemy, UNDEAD))
	if not dead.is_empty():
		var top:= 1
		for enemy in dead:
			top = maxi(top, tier_of(enemy))

		var keys: int = 2 if Supplies.stat("undead_drop_double") > 0 else 1
		if randi() % 100 < GRAVE_GOLD_CHANCE:
			var gold: int = GRAVE_GOLD[top - 1] * keys
			Run.earn("grave", gold)
			lines.append(L.t("spoils.grave_gold", { "n": gold, "keys": L.t("spoils.grave_keys") if keys > 1 else "" }))
			cards.append({ "kind": "gold", "icon": ICONS[UNDEAD], "title": spoil_name(UNDEAD), "value": gold })
		else:
			for n in keys:
				var gear: String = Equipment.roll_barrow()
				Run.stash.append(gear)
				Records.note_relic(gear)
				lines.append(L.t("spoils.grave_gear", { "item": Equipment.item_name(gear), "grade": Grades.grade_name(Grades.of_item(gear)) }))
				cards.append({ "kind": "note", "icon": ICONS[UNDEAD], "title": spoil_name(UNDEAD), "text": Equipment.item_name(gear), "color": COLOR })
	return { "lines": lines, "cards": cards }




static func estimate(contract: Dictionary) -> Dictionary:
	# grave＝不死の副葬品が金だった時の数（60%。残りは古い装備）
	var out:= { "butcher": 0, "trophy": 0, "grave": 0 }
	var grave_tier:= 0
	if not active() or contract.is_empty() or contract.get("boss", "") == "final":
		return out
	var encounter: Array = contract.get("encounter", [])
	var elite_at: Array = []
	if contract.get("elite", {}).has("index"):
		elite_at.append(int(contract["elite"]["index"]))
	for more: Dictionary in contract.get("elite_more", []):
		elite_at.append(int(more.get("index", -1)))
	var bounty_at:= int(Bounties.of(contract).get("index", -1))
	for i in encounter.size():
		var type_id:= String(encounter[i])
		if not EnemyTypes.TYPES.has(type_id) or i == int(contract.get("leader", -1)):
			continue
		var type: Dictionary = EnemyTypes.TYPES[type_id]
		var faction:= String(type.get("faction", ""))
		if faction not in KINDS:
			continue
		var tier: int = clampi(int(type.get("tier", 0)), 1, 5) if int(type.get("tier", 0)) > 0 else MINION_TIERS[clampi(Run.act, 0, MINION_TIERS.size() - 1)]
		var elite:= i in elite_at or i == bounty_at
		if faction == BEAST:
			out["butcher"] += BUTCHER_GOLD[tier - 1] * (ELITE_BUTCHER_TIMES if elite else 1)
		elif faction == GREENSKIN:
			out["trophy"] += TROPHY_GOLD[tier - 1] * (ELITE_TROPHY_TIMES if elite else 1)
		else:
			grave_tier = maxi(grave_tier, tier)
	if grave_tier > 0:
		out["grave"] = GRAVE_GOLD[grave_tier - 1] * (2 if Supplies.stat("undead_drop_double") > 0 else 1)
	return out



static func redeem() -> void:
	if Run.trophies.is_empty():
		return
	var total:= 0
	for gold in Run.trophies:
		total += int(gold)
	Run.earn("trophy", total)
	var line:= L.t("spoils.redeem", { "n": Run.trophies.size(), "gold": total })
	Run.ransom_note = line if Run.ransom_note == "" else Run.ransom_note + "\n" + line
	Run.trophies = []



static func trophy_line() -> String:
	if Run.trophies.is_empty():
		return ""
	var total:= 0
	for gold in Run.trophies:
		total += int(gold)
	return L.t("spoils.trophy_line", { "n": Run.trophies.size(), "gold": total })
