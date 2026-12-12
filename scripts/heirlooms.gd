class_name Heirlooms
extends RefCounted
const Battle:= preload("res://scripts/battle.gd")









const STASH:= "stash"
const HELD:= "held"
const SOLD:= "sold"
const LOST:= "lost"
const GONE:= "gone"

const FORGED:= "forged"

const STATE_WORDS:= { STASH: "heir.state.stash", HELD: "heir.state.held", SOLD: "heir.state.sold", LOST: "heir.state.lost", GONE: "heir.state.gone", FORGED: "heir.state.forged" }


static func record(index: int) -> Dictionary:
	return Run.heirlooms[index] if index >= 0 and index < Run.heirlooms.size() else {}



static func name_of(index: int) -> String:
	var rec:= record(index)
	return L.t("heir.name", { "name": MercTypes.shown_name(rec["name"]), "item": Equipment.item_name(rec["id"]) }) if not rec.is_empty() else ""




static func of_merc(merc: Merc, slot: String = "") -> int:
	if merc == null:
		return -1
	slot = _slot_of(merc, slot)
	var index:= merc.heir_in(slot)
	if index < 0:
		return -1
	var rec:= record(index)
	if rec.is_empty() or rec["state"] != HELD or rec["id"] != merc.slot_item(slot):
		return -1
	return index



static func _slot_of(merc: Merc, slot: String) -> String:
	if slot != "":
		return slot
	return Equipment.WEAPON if merc.weapon != "" else Equipment.ARMOR



static func stash_index(index: int) -> int:
	if index < 0 or index >= Run.stash.size():
		return -1
	var id: String = Run.stash[index]
	var occurrence:= 0
	for i in index:
		if Run.stash[i] == id:
			occurrence += 1
	var found:= 0
	for i in Run.heirlooms.size():
		if Run.heirlooms[i]["state"] == STASH and Run.heirlooms[i]["id"] == id:
			if found == occurrence:
				return i
			found += 1
	return -1



static func stash_label(index: int) -> String:
	var heir:= stash_index(index)
	return name_of(heir) if heir >= 0 else Equipment.item_name(Run.stash[index])



static func merc_label(merc: Merc, slot: String = "") -> String:
	slot = _slot_of(merc, slot)
	var heir:= of_merc(merc, slot)
	return name_of(heir) if heir >= 0 else Equipment.item_name(merc.slot_item(slot))



static func story(index: int) -> String:
	var rec:= record(index)
	if rec.is_empty():
		return ""
	var lines: PackedStringArray = [L.t("heir.story.used", { "names": L.t("heir.story.then").join(PackedStringArray(Array(rec["chain"]).map(func(one): return MercTypes.shown_name(str(one))))) })]
	for note in rec.get("notes", []):
		lines.append(L.t("heir.story.note", { "text": note }))
	return ("" if L.lang == L.SOURCE else " ").join(lines)



static func on_fallen(merc: Merc, id: String) -> int:
	if id == "" or Equipment.ITEMS.get(id, {}).get("unique", false):
		return -1
	var killer:= Records.slayer_name(merc.slain_by)

	var place:= WorldMap.story_land(true) if not Run.map.is_empty() else ""
	var note:= L.t("heir.note", { "name": MercTypes.shown_name(merc.display_name), "place": L.t("heir.note.place", { "place": place }) if place != "" else "",
		"how": L.t("heir.note.killed", { "killer": killer }) if killer != "" else L.t("heir.note.fell") })
	if place != "":
		note += L.t("heir.note.day", { "n": WorldMap.story_day() })
	var index:= -1
	var slot: String = Equipment.ITEMS[id]["slot"]
	var held:= merc.heir_in(slot)
	if held >= 0 and not record(held).is_empty() and record(held)["id"] == id and record(held)["state"] == HELD:
		index = held
		Run.heirlooms[index]["chain"].append(merc.display_name)
		Run.heirlooms[index]["called"].append(merc.called())
		Run.heirlooms[index]["notes"].append(note)
	else:
		Run.heirlooms.append({ "id": id, "name": merc.display_name, "chain": [merc.display_name], "called": [merc.called()], "notes": [note], "state": STASH })
		index = Run.heirlooms.size() - 1
	Run.heirlooms[index]["state"] = STASH
	merc.set_heir(slot, -1)
	return index



static func lost_with(merc: Merc) -> void:
	for slot in Equipment.SLOTS:
		var held:= merc.heir_in(slot)
		if held >= 0 and not record(held).is_empty() and record(held)["state"] == HELD:
			Run.heirlooms[held]["state"] = LOST
		merc.set_heir(slot, -1)



static func before_equip(index: int) -> int:
	return stash_index(index)



static func after_equip(merc: Merc, heir: int, previous_heir: int, slot: String = "") -> void:
	if previous_heir >= 0:
		Run.heirlooms[previous_heir]["state"] = STASH
	merc.set_heir(slot if slot != "" else Equipment.WEAPON, heir)
	if heir >= 0:
		Run.heirlooms[heir]["state"] = HELD



static func on_unequip(merc: Merc, previous_heir: int, slot: String = "") -> void:
	if previous_heir >= 0:
		Run.heirlooms[previous_heir]["state"] = STASH
	merc.set_heir(slot if slot != "" else Equipment.WEAPON, -1)



static func sold_from_stash(index: int) -> void:
	var heir:= stash_index(index)
	if heir >= 0:
		Run.heirlooms[heir]["state"] = SOLD



static func sold_from_merc(merc: Merc, slot: String = "") -> void:
	slot = _slot_of(merc, slot)
	var heir:= of_merc(merc, slot)
	if heir >= 0:
		Run.heirlooms[heir]["state"] = SOLD
	merc.set_heir(slot, -1)



static func reconcile() -> void:
	var held_by:= {}
	for merc in Battle.party:
		for slot in Equipment.SLOTS:
			var heir:= of_merc(merc, slot)
			if heir >= 0:
				held_by[heir] = true
			elif merc.heir_in(slot) >= 0:
				merc.set_heir(slot, -1)
	var stash_counts:= {}
	for i in Run.heirlooms.size():
		var rec: Dictionary = Run.heirlooms[i]
		match rec["state"]:
			HELD:
				if not held_by.has(i):
					rec["state"] = GONE
			STASH:
				stash_counts[rec["id"]] = int(stash_counts.get(rec["id"], 0)) + 1
				if stash_counts[rec["id"]] > Run.stash.count(rec["id"]):
					rec["state"] = GONE



static func fallen_note(called: String) -> String:
	reconcile()
	for i in Run.heirlooms.size():
		var rec: Dictionary = Run.heirlooms[i]
		if called in rec.get("called", []):
			var state: String = L.t(STATE_WORDS.get(rec["state"], ""))
			if rec["state"] == HELD:
				var holder:= ""
				for merc in Battle.party:
					if of_merc(merc, Equipment.WEAPON) == i or of_merc(merc, Equipment.ARMOR) == i:
						holder = MercTypes.shown_name(merc.display_name)
				state = state % holder
			return L.t("heir.fallen_note", { "name": name_of(i), "state": state })
	return ""



static func bearer_lines(living: Array) -> PackedStringArray:
	var lines: PackedStringArray = []
	for merc in living:
		if not (merc is Merc) or merc.is_dead():
			continue
		for slot in Equipment.SLOTS:
			var heir:= of_merc(merc, slot)
			if heir >= 0:
				lines.append(L.t("heir.bearer", { "name": MercTypes.shown_name(merc.display_name), "owner": MercTypes.shown_name(record(heir)["name"]), "item": Equipment.item_name(merc.slot_item(slot)) }))
	return lines
