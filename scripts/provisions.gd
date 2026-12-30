class_name Provisions
extends RefCounted



















const COUNT:= 3


# 領主の支度（T2.0で1.5倍ほどに：金・功績・最大HP・前借り・鋲と革紐。道具袋は3つまでなので救急箱はそのまま）
# 武具庫は良い装備（効果つき）。募兵の触れと口利きの手紙は出さない（retired）
const PROVISIONS:= {
	"gold": { "name": "provision.gold.name", "gold": 70, "supply": "lord_purse" },
	"recruit": { "name": "provision.recruit.name", "recruit": 2, "supply": "muster_call", "retired": true },

	"gear": { "name": "provision.gear.name", "item": Equipment.FINE, "supply": "armory_key" },
	"training": { "name": "provision.training.name", "merit": 3, "supply": "drill_whistle" },
	"rations": { "name": "provision.rations.name", "max_hp": 5, "supply": "ration_cart" },
	"referral": { "name": "provision.referral.name", "referral": true, "supply": "referral_letter", "retired": true },
	"fine_gear": { "name": "provision.fine_gear.name", "item": Equipment.FINE, "lose_gold": true, "supply": "master_blade", "retired": true },

	"advance": { "name": "provision.advance.name", "gold": 120, "advance": true, "supply": "advance_note" },
	"mender": { "name": "provision.mender.name", "pouch": ["pc_rivets", "pc_rivets", "pc_rivets"], "supply": "mender_box" },
	"medkit": { "name": "provision.medkit.name", "pouch": ["pc_bandage", "pc_bandage", "pc_tourniquet"], "supply": "lord_medkit" },
}



# クイックモードは町と休息地が少なく、団を育てる機会が足りないので、支度でもらえる物をすべて2倍にする
const QUICK_TIMES:= 2


# その支度の中身（クイックなら2倍した写し）
static func info_of(id: String) -> Dictionary:
	var info: Dictionary = PROVISIONS[id]
	if not Run.quick:
		return info
	info = info.duplicate(true)
	for key in ["gold", "merit", "max_hp"]:
		if info.has(key):
			info[key] = int(info[key]) * QUICK_TIMES
	if info.has("pouch"):
		var once: Array = info["pouch"].duplicate()
		for n in QUICK_TIMES - 1:
			info["pouch"].append_array(once)
	return info


static func training_target(party: Array) -> Merc:
	var target: Merc = null
	for merc in party:
		if can_train(merc) and (target == null or merc.tier < target.tier):
			target = merc
	return target




static func can_train(merc: Merc) -> bool:
	return merc != null and not merc.undead and not DragonEgg.is_dragon(merc) and merc.merit_needed() > 0



static func no_merit_origin() -> bool:
	return Run.origin == "dead_band" or bool(Origins.ORIGINS.get(Run.origin, {}).get("undead", false))



static func picture(id: String) -> Texture2D:
	var path:= "res://images/icons/%s.png" % String(PROVISIONS.get(id, {}).get("supply", ""))
	return load(path) if PROVISIONS.get(id, {}).has("supply") and ResourceLoader.exists(path) else null



static func available(id: String, party: Array) -> bool:
	var info: Dictionary = PROVISIONS[id]
	if info.get("retired", false):
		return false
	if info.has("recruit") and (party.size() >= Run.max_party() or info["recruit"] > Vows.stat("max_recruit_tier", 99) or Vows.active("no_refill")):
		return false

	if info.has("merit") and (no_merit_origin() or training_target(party) == null):
		return false
	if info.get("lose_gold", false) and Run.gold <= 0:
		return false
	return true



static func roll(party: Array) -> Array:
	var ids:= []
	for id in PROVISIONS:
		if available(id, party):
			ids.append(id)
	ids.shuffle()
	var offers:= []
	for id in ids.slice(0, COUNT):
		offers.append(make(id, party))
	return offers



static func make(id: String, party: Array) -> Dictionary:
	var info: Dictionary = info_of(id)
	var offer:= { "id": id }
	if info.has("recruit"):
		var taken:= party.map(func(merc): return merc.display_name)
		offer["recruit"] = Vows.make_recruit(taken, info["recruit"])
	if info.has("item"):

		offer["item"] = Equipment.roll_provision(info["item"], party)
		if Run.quick:
			# 2つ目は、なるべく違う装備にする
			for attempt in 20:
				offer["item2"] = Equipment.roll_provision(info["item"], party)
				if offer["item2"] != offer["item"]:
					break
	if info.has("merit"):
		offer["target"] = training_target(party)
	return offer



static func rewards(offer: Dictionary) -> PackedStringArray:
	var info: Dictionary = info_of(offer["id"])
	var lines: PackedStringArray = []
	if info.has("gold"):
		lines.append(L.t("provision.gold", { "n": info["gold"] }))
	if offer.has("recruit"):
		var merc: Merc = offer["recruit"]
		var trait_text:= L.t("provision.traits", { "traits": Traits.names(merc.traits) }) if not merc.traits.is_empty() else ""
		lines.append(L.t("provision.recruit", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name, "tier": merc.tier, "traits": trait_text }))
	for key in ["item", "item2"]:
		if offer.has(key):
			lines.append(L.t("provision.item", { "name": Equipment.item_name(offer[key]), "effects": L.t("item.sep.list").join(Equipment.effects(offer[key])) }))
	if offer.has("target"):
		lines.append(L.t("provision.merit", { "name": MercTypes.shown_name(offer["target"].display_name), "job": offer["target"].job_name, "n": info["merit"] }))
	if info.has("max_hp"):
		lines.append(L.t("provision.max_hp", { "n": info["max_hp"] }))
	if info.get("referral", false):
		lines.append(L.t("provision.referral"))
	if info.has("pouch"):
		lines.append(L.t("provision.pouch", { "list": L.t("item.sep.list").join(PackedStringArray(_pouch_counts(info["pouch"]))) }))
		if info["pouch"].size() > Pouch.limit():
			lines.append(L.t("provision.pouch_spare"))

	# 管理者モード（試作）では、支度にずっと効く効果が無いので「ずっと: 〜」を出さない
	var kept: Dictionary = Supplies.SUPPLIES.get(info.get("supply", ""), {}) if not Admin.new_ui() else {}
	if not kept.is_empty() and not L.text_in(L.SOURCE, kept["text"]).begins_with("（"):
		lines.append(L.t("provision.kept", { "text": L.t(kept["text"]) }))
	return lines



static func costs(offer: Dictionary) -> PackedStringArray:
	var info: Dictionary = info_of(offer["id"])
	var lines: PackedStringArray = []
	if info.get("lose_gold", false):
		lines.append(L.t("provision.lose_gold"))
	if info.get("advance", false):
		lines.append(L.t("provision.advance"))
	return lines



static func apply(offer: Dictionary, party: Array) -> void:
	var info: Dictionary = info_of(offer["id"])
	if info.get("lose_gold", false):
		Run.spend("other", maxi(Run.gold, 0))
	Run.earn("chest", info.get("gold", 0))
	if offer.has("recruit") and party.size() < Run.max_party():
		party.append(offer["recruit"])
	for key in ["item", "item2"]:
		if offer.has(key):
			Run.stash.append(offer[key])
	if offer.has("target") and offer["target"] != null:
		offer["target"].merit += info["merit"]
	if info.has("max_hp"):
		for merc in party:
			merc.add_max_hp(info["max_hp"])
	if info.get("referral", false):
		Run.referral = true
	if info.get("advance", false):
		Run.advance_taken = true

	# 管理者モード（試作）では、ずっと効く備品はもらわない（道具袋に入る物は今までどおり）
	if info.has("supply") and info.has("pouch"):
		if not Admin.new_ui():
			Supplies.gain(info["supply"])
		for pouch_id in info["pouch"]:
			if not Pouch.gain(pouch_id):
				Run.pouch_spare.append(pouch_id)
		return

	if info.has("supply") and not Admin.new_ui():
		Supplies.gain(info["supply"])



static func _pouch_counts(ids: Array) -> Array:
	var counts:= {}
	for id in ids:
		counts[id] = int(counts.get(id, 0)) + 1
	var names:= []
	for id in counts:
		names.append(Pouch.item_name(id) + (L.t("provision.pouch_times", { "n": counts[id] }) if counts[id] > 1 else ""))
	return names
