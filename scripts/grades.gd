class_name Grades
extends RefCounted











const COMMON:= "common"

const GOOD:= "good"
const FINE:= "fine"
const RARE:= "rare"
const MASTER:= "master"

const RELIC:= "relic"
const ORDER:= [COMMON, GOOD, FINE, RARE, MASTER, RELIC]
const NAMES:= { COMMON: "grade.common", GOOD: "grade.good", FINE: "grade.fine", RARE: "grade.rare", MASTER: "grade.master", RELIC: "grade.relic" }
const COLORS:= {
	COMMON: Color(0.86, 0.87, 0.84), GOOD: Color(0.42, 0.86, 0.42), FINE: Color(0.45, 0.7, 1.0), RARE: Color(0.78, 0.52, 0.98),
	MASTER: Color(1.0, 0.8, 0.25), RELIC: Color(1.0, 0.36, 0.32),
}

const SELL_PRICES:= { COMMON: 10, GOOD: 18, FINE: 35, RARE: 70, MASTER: 140, RELIC: 160 }

const MATERIAL_SELL_PRICES:= { COMMON: 15, GOOD: 20, FINE: 30, RARE: 55, MASTER: 75, RELIC: 110 }

const SHAPES:= { COMMON: "grade_common", GOOD: "grade_good", FINE: "grade_fine", RARE: "grade_rare", MASTER: "grade_master", RELIC: "grade_relic" }




static func of_item(id: String) -> String:
	var item: Dictionary = Equipment.ITEMS.get(id, {})
	if item.get("old", false):
		return RELIC

	if item.has("grade"):
		return item["grade"]

	if item.get("slot", "") == Equipment.WEAPON and item.get("kind", "") != Equipment.SPECIAL and item.get("quality", Equipment.COMMON) == Equipment.COMMON:
		return COMMON
	match item.get("quality", Equipment.COMMON):
		Equipment.FINE:
			return FINE
		Equipment.RELIC:
			return RARE
		Equipment.MASTERWORK:
			return MASTER
	return COMMON if item.is_empty() or id in Equipment.PLAIN_IDS else GOOD



static func of_fitting(id: String) -> String:
	return Fittings.grade_of(id)



static func of_supply(id: String) -> String:
	var rarity: String = Supplies.SUPPLIES.get(id, {}).get("rarity", Supplies.NORMAL)

	if rarity == Supplies.BARROW:
		return Supplies.SUPPLIES[id].get("grade", RARE)
	if rarity == Supplies.NORMAL and Supplies.SUPPLIES.has(id) and id not in Supplies.PLAIN_IDS:
		return GOOD
	return of_rarity(rarity)



static func of_rarity(rarity: String) -> String:
	match rarity:

		Supplies.START, Supplies.RARE, Supplies.EVENT, Supplies.ORIGIN:
			return FINE
		Supplies.EPIC:
			return RARE
		Supplies.BOSS, Supplies.GUILD, Supplies.DUEL:
			return MASTER
		Supplies.OLD:
			return RELIC
	return COMMON


static func grade_name(grade: String) -> String:
	return L.t(NAMES.get(grade, ""))


static func color(grade: String) -> Color:
	return COLORS.get(grade, Color.WHITE)



static func paint(control: Control, grade: String) -> void:
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		control.add_theme_color_override(key, color(grade))




static func find_in(text: String) -> String:
	var best:= ""
	var found:= ""
	for id in Equipment.ITEMS:
		var one: String = Equipment.item_name(id)
		if one.length() > best.length() and text.contains(one):
			best = one
			found = of_item(id)
	for id in Fittings.FITTINGS:
		var one: String = Fittings.fitting_name(id)
		if one.length() > best.length() and text.contains(one):
			best = one
			found = of_fitting(id)
	for id in Supplies.SUPPLIES:
		var one: String = L.t("item.quoted", { "text": Supplies.supply_name(id) })
		if one.length() > best.length() + 2 and text.contains(one):
			best = Supplies.supply_name(id)
			found = of_supply(id)
	return found



static func item_chip(id: String, size: int = 26) -> Control:
	var grade:= of_item(id)
	var chip:= Icons.chip("", Equipment.item_name(id), Equipment.describe_with_flavor(id), size, SHAPES[grade], COLORS[grade])
	chip.picture = Equipment.icon(id)
	return chip



static func tile(kind: String, id: String, font_size: int = 15, icon_size: int = 26) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var grade:= COMMON
	var title:= ""
	match kind:
		"item":
			grade = of_item(id)
			title = Equipment.item_name(id)
			row.add_child(item_chip(id, icon_size))
		"fitting":
			grade = of_fitting(id)
			title = Fittings.fitting_name(id)
			row.add_child(Fittings.chip(id, icon_size))
		_:
			grade = of_supply(id)
			title = Supplies.supply_name(id)
			row.add_child(Supplies.chip(id, icon_size))
	var label:= UI.make_label(L.t("grade.tile", { "name": title, "grade": grade_name(grade) }), font_size)
	paint(label, grade)
	row.add_child(label)
	return row
