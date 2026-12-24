extends RefCounted









const SITES:= [
	{ "id": "barrow", "count": 4, "need": "act1" },
	{ "id": "road", "count": 5, "need": "act2" },
	{ "id": "fort", "count": 4, "need": "act2" },
	{ "id": "city", "count": 5, "need": "act3" },
	{ "id": "temple", "count": 5, "need": "edge" },
	{ "id": "pass", "count": 4, "need": "pass" },
	{ "id": "port", "count": 4, "need": "sea" },
]

const COSTS:= [100, 150, 250, 350, 450]

const PAPERS:= [Color("#d9cfb8"), Color("#d8bf8e"), Color("#b9b49a"), Color("#d6a184"), Color("#e2c46e"), Color("#aab6bf"), Color("#9fc0b0")]
const MURAL:= "res://images/ruins/mural.png"
const LOCK_ICON:= "res://images/ruins/lock.png"


static var found_now:= ""


static var enabled:= false


static func fresh_state() -> Dictionary:
	return { "stock": 0, "dug": {}, "party": "" }



static func state() -> Dictionary:
	if Records.data.is_empty():
		Records.load_records()
	if not Records.data.get("dig") is Dictionary:
		Records.data["dig"] = fresh_state()
	var dig: Dictionary = Records.data["dig"]
	if not dig.get("dug") is Dictionary:
		dig["dug"] = {}
	return dig


static func site_ids() -> Array:
	return SITES.map(func(site): return site["id"])


static func site(id: String) -> Dictionary:
	for one in SITES:
		if one["id"] == id:
			return one
	return {}



static func chapter(id: String) -> int:
	return site_ids().find(id) + 1


static func count(id: String) -> int:
	return int(site(id).get("count", 0))


static func total() -> int:
	var sum:= 0
	for one in SITES:
		sum += int(one["count"])
	return sum


# 出自を開く・遺跡を掘るのに払う金。名声の蓄えはなくし、酒場の金（遠征をまたいで残る金）から払う
static func stock() -> int:
	return BetData.wallet()


static func spend(n: int) -> void:
	RecruitData.pay(n)


static func add_stock(_points: int) -> void:
	pass


static func dug(id: String) -> int:
	return mini(int(state()["dug"].get(id, 0)), count(id))


static func total_dug() -> int:
	var sum:= 0
	for id in site_ids():
		sum += dug(id)
	return sum


static func all_dug() -> bool:
	return total_dug() >= total()



static func party() -> String:
	return String(state().get("party", ""))


static func site_open(id: String) -> bool:
	if site(id).is_empty():
		return false

	if dug(id) > 0 or party() == id:
		return true
	return Records.all_open() or Records.map_seen().get(String(site(id)["need"]), false)



static func next_cost(id: String) -> int:
	var layer:= dug(id)
	if layer >= count(id):
		return -1
	return COSTS[mini(layer, COSTS.size() - 1)]



static func send_block(id: String) -> String:
	if not site_open(id):
		return "locked"
	if dug(id) >= count(id):
		return "done"
	if party() != "":
		return "busy"
	if stock() < next_cost(id):
		return "short"
	return ""



static func send(id: String) -> bool:
	if send_block(id) != "":
		return false
	var dig:= state()
	spend(next_cost(id))
	dig["party"] = id
	Records.save_records()
	return true




static func finish_dig() -> String:
	var dig:= state()
	var id:= party()
	dig["party"] = ""
	if id == "" or site(id).is_empty() or dug(id) >= count(id):
		return ""
	var layer:= dug(id) + 1
	dig["dug"][id] = layer
	found_now = fragment_id(id, layer)
	return found_now



static func take_found() -> String:
	var id:= found_now
	found_now = ""
	return id



static func adopt(loaded: Dictionary, data: Dictionary) -> void:
	if loaded.has("dig"):
		return
	var dig:= fresh_state()
	dig["stock"] = maxi(int(loaded.get("fame", 0)), 0)
	data["dig"] = dig




static func fragment_id(site_id: String, layer: int) -> String:
	return "%s_%d" % [site_id, layer]


static func fragment_site(fragment: String) -> String:
	return fragment.get_slice("_", 0)


static func fragment_layer(fragment: String) -> int:
	return int(fragment.get_slice("_", 1))


static func fragment_found(fragment: String) -> bool:
	return fragment_layer(fragment) >= 1 and fragment_layer(fragment) <= dug(fragment_site(fragment))


static func fragment_name(fragment: String) -> String:
	return L.t("ruins.frag.%s.name" % fragment)


static func fragment_text(fragment: String) -> String:
	return L.t("ruins.frag.%s.text" % fragment)


static func fragment_art(fragment: String) -> Texture2D:
	var file:= "res://images/ruins/%s.png" % fragment
	return load(file) if ResourceLoader.exists(file) else null



static func all_fragments() -> Array:
	var list:= []
	for one in SITES:
		for layer in range(1, int(one["count"]) + 1):
			list.append(fragment_id(one["id"], layer))
	return list




static func site_name(id: String) -> String:
	return L.t("ruins.site.%s.name" % id)


static func chapter_title(id: String) -> String:
	return L.t("ruins.site.%s.title" % id)


static func teller(id: String) -> String:
	return L.t("ruins.site.%s.teller" % id)



static func need_text(id: String) -> String:
	return L.t("ruins.need." + String(site(id).get("need", "")))



static func count_line(fragment: String) -> String:
	var id:= fragment_site(fragment)
	return L.t("ruins.find.count", { "site": site_name(id), "n": fragment_layer(fragment), "all": count(id) })


static func paper(id: String) -> Color:
	return PAPERS[clampi(chapter(id) - 1, 0, PAPERS.size() - 1)]
