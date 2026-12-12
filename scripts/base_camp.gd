extends RefCounted






const BUILDINGS:= {
	"watchtower": { "pos": Vector2(60, 120), "size": Vector2(140, 280) },
	"library": { "pos": Vector2(232, 190), "size": Vector2(240, 180) },
	"hall": { "pos": Vector2(500, 150), "size": Vector2(280, 200) },
	"trophy": { "pos": Vector2(808, 190), "size": Vector2(240, 180) },
	"record_tower": { "pos": Vector2(1080, 120), "size": Vector2(140, 280) },


	"training": { "pos": Vector2(60, 420), "size": Vector2(240, 180) },
	"treasury": { "pos": Vector2(340, 430), "size": Vector2(240, 180) },
	"dig": { "pos": Vector2(620, 420), "size": Vector2(240, 180) },
	"graveyard": { "pos": Vector2(900, 420), "size": Vector2(240, 180) },
}

const HEARTH:= { "pos": Vector2(1160, 450), "size": Vector2(110, 150) }

const ALWAYS:= ["library", "record_tower", "dig"]

const TIER_OF_WORLD:= [0, 0, 1, 1, 2]

const STAGE_KEYS:= ["base.stage.0", "base.stage.1", "base.stage.2", "base.stage.3", "base.stage.4"]

const SPOTS:= { "盾": "shield", "槍": "spear", "弓": "bow", "ならず者": "rogue", "工兵": "engineer" }

const SEEN_KINDS:= {
	"training": ["line", "card"], "treasury": ["supply", "old_relics", "relic", "crown"], "hall": ["origin"],
	"watchtower": ["difficulty"], "record_tower": ["medal", "renown", "vows"],
}
const DIR:= "res://images/base/"

const Ruins:= preload("res://scripts/ruins.gd")

const SHELF_MAX:= 4
const RECORD_FLOORS:= 4
const WATCH_FLOORS:= 5

const SHOWN_MAX:= 6

static var reveal_enabled:= true


static func building_name(id: String) -> String:
	return L.t("base.building.%s" % id)



static func stage() -> int:
	return clampi(Records.world(), 0, STAGE_KEYS.size() - 1)


static func stage_name(at: int = -1) -> String:
	return L.t(STAGE_KEYS[stage() if at < 0 else clampi(at, 0, STAGE_KEYS.size() - 1)])



static func tier() -> int:
	return TIER_OF_WORLD[stage()]


static func background_path(at: int = -1) -> String:
	return DIR + "bg_base_%d.png" % (stage() if at < 0 else at)


static func picture(name: String) -> Texture2D:
	var path:= DIR + name + ".png"
	return load(path) if ResourceLoader.exists(path) else null





static func built(id: String) -> bool:
	match id:
		"library", "record_tower", "dig":
			return true
		"training":

			return Records.NEW_LINES.any(func(line): return Records.line_open(line))
		"treasury":
			return treasure_count() > 0
		"hall":
			return origins_opened().size() > 0
		"watchtower":
			return Records.unlocked_difficulty() >= 1
		"trophy":
			return Records.calamity_kinds_cleared() > 0
		"graveyard":
			Records._ensure_loaded()
			return not Array(Records.data.get("graves", [])).is_empty() or int(Records.data.get("fallen", 0)) > 0
	return false



static func lock_text(id: String) -> String:
	match id:
		"training":
			return L.t("base.lock.when", { "how": Records.line_how(Records.NEW_LINES[0]) })
		"treasury":
			return L.t("base.lock.treasury")
		"hall":
			return L.t("base.lock.hall", { "name": Origins.origin_name(Origins.DEFAULT) })
		"watchtower":
			return L.t("base.lock.watchtower")
		"trophy":
			return L.t("base.lock.when", { "how": L.t("records.line_lock.one") })
		"graveyard":
			return L.t("base.lock.graveyard")
	return ""



static func lines_open() -> Array:
	return MercTypes.LINES.keys().filter(func(line): return Records.line_open(line))



static func treasure_count() -> int:
	Records._ensure_loaded()
	var count:= 0
	for id in _treasure_supplies():
		if Records.supply_open(id):
			count += 1
	var relics: Array = Records.data.get("unlocked_relics", [])
	count += relics.filter(func(id): return id not in Records.STARTING_RELICS).size()
	return count


static func treasure_total() -> int:
	return _treasure_supplies().size() + Equipment.ITEMS.keys().filter(func(id): return Equipment.unlockable_relic(id) and id not in Records.STARTING_RELICS).size()


static func _treasure_supplies() -> Array:
	var ids:= []
	for one in Records.FAME_UNLOCKS:
		if one.has("supply"):
			ids.append(one["supply"])
	for medal in Records.MEDAL_SUPPLIES:
		ids.append(Records.MEDAL_SUPPLIES[medal])
	return ids



static func treasury_shelves() -> int:
	return clampi(1 + treasure_count() * (SHELF_MAX - 1) / maxi(treasure_total(), 1), 1, SHELF_MAX)



static func hall_origins() -> Array:
	return Origins.ORIGINS.keys().filter(func(id): return not Origins.is_retired(id))



static func origins_opened() -> Array:
	return hall_origins().filter(func(id): return id != Origins.DEFAULT and not Origins.open_start(id) and Records.origin_open(id))



static func origin_won(id: String) -> bool:
	Records._ensure_loaded()
	return int(Records.data.get("origin_clears", {}).get(id, 0)) > 0



static func origin_record(id: String) -> Dictionary:
	Records._ensure_loaded()
	var runs:= 0
	for summary in Records.data.get("history", []):
		if summary is Dictionary and summary.get("origin", "") == id:
			runs += 1
	var best:= -1
	var grid: Dictionary = Records.data.get("grid", {})
	for key in grid:
		if str(key).begins_with(id + "|") and grid[key] is Dictionary:
			best = maxi(best, int(grid[key].get("difficulty", -1)))
	return { "runs": runs, "clears": int(Records.data.get("origin_clears", {}).get(id, 0)), "best": best, "van": Records.van_beaten(id) }



static func watch_floors() -> int:
	return clampi(ceili(Records.unlocked_difficulty() / 4.0), 1, WATCH_FLOORS)



static func best_difficulty() -> int:
	Records._ensure_loaded()
	return int(Records.data.get("best_difficulty", -1))




static func trophies() -> Array:
	Records._ensure_loaded()
	var list:= []
	for calamity_id in Calamities.ready_ids():
		if int(Records.data.get("calamity_clears", {}).get(calamity_id, 0)) > 0:
			var calamity: Dictionary = Calamities.CALAMITIES[calamity_id]
			var boss_id: String = calamity["final"]["encounter"][calamity["final"]["leader"]]
			list.append({ "id": "calamity:" + calamity_id, "name": Calamities.calamity_name(calamity_id), "image": EnemyTypes.TYPES[boss_id]["image"], "group": "calamity" })
	if Records.serpent_met() and (Records.serpent_calms() > 0 or not Dictionary(Records.data.get("serpent_clears", {})).is_empty()):
		list.append({ "id": "serpent", "name": L.t("base.trophy.serpent"), "image": "res://images/sp_head.png", "group": "calamity" })
	if Records.foe_counts("albrecht")["beaten"] > 0:
		list.append({ "id": "albrecht", "name": L.t("base.trophy.albrecht"), "image": "res://images/albrecht.png", "group": "named" })
	for big_id in Records.data.get("big", []):
		if EnemyTypes.TYPES.has(big_id):
			list.append({ "id": "big:" + big_id, "name": EnemyTypes.type_name(big_id), "image": EnemyTypes.TYPES[big_id]["image"], "group": "big" })
	return list



static func library_shelves() -> int:
	return clampi(1 + Records.codex_percent() * SHELF_MAX / 100, 1, SHELF_MAX)



static func record_floors() -> int:
	return clampi(1 + Renown.rank_index() * (RECORD_FLOORS - 1) / maxi(Renown.RANKS.size() - 1, 1), 1, RECORD_FLOORS)



static func graves() -> Array:
	Records._ensure_loaded()
	return Array(Records.data.get("graves", [])).filter(func(one): return one is Dictionary)



static func picture_name(id: String) -> String:
	var t:= tier()
	match id:
		"training":
			return "training_%d" % t
		"treasury":
			return "treasury_%d_%d" % [t, treasury_shelves()]
		"hall":
			return "hall_%d" % t
		"watchtower":
			return "wt_%d_%d" % [t, watch_floors()]
		"trophy":
			return "trophy_%d" % t
		"library":
			return "library_%d_%d" % [t, library_shelves()]
		"record_tower":
			return "rt_%d_%d" % [t, record_floors()]
		"graveyard":
			return "graveyard_%d" % t
		"dig":
			return "dig_%d" % t
	return "lot"



static func summary_line(id: String) -> String:
	match id:
		"training":
			return L.t("base.line.training", { "n": lines_open().size(), "all": MercTypes.LINES.size() })
		"treasury":
			return L.t("base.line.treasury", { "n": treasure_count(), "all": treasure_total() })
		"hall":
			var shown:= hall_origins()
			return L.t("base.line.hall", { "n": shown.filter(func(id2): return Records.origin_open(id2)).size(), "all": shown.size(),
				"won": shown.filter(func(id2): return origin_won(id2)).size() })
		"watchtower":
			var best:= best_difficulty()
			return L.t("base.line.watchtower", { "n": Records.unlocked_difficulty(), "best": (str(best) if best >= 0 else L.t("base.none")) })
		"trophy":
			return L.t("base.line.trophy", { "n": trophies().size() })
		"library":
			return L.t("base.line.library", { "p": Records.codex_percent() })
		"record_tower":
			return L.t("base.line.record_tower", { "points": Renown.points(), "word": Renown.word() })
		"graveyard":
			return L.t("base.line.graveyard", { "n": graves().size() })
		"dig":
			return L.t("base.line.dig", { "n": Ruins.total_dug(), "all": Ruins.total(), "stock": Ruins.stock() })
	return ""



static func has_unseen(id: String) -> bool:
	return SEEN_KINDS.has(id) and Records.unseen_of(SEEN_KINDS[id]) > 0


static func mark_seen(id: String) -> void:
	if SEEN_KINDS.has(id):
		Records.mark_seen_of(SEEN_KINDS[id])





static func parts() -> Array:
	var list:= ["world:%d" % stage()]
	for id in BUILDINGS:
		if built(id):
			list.append("b:" + id)
	if built("training"):
		for line in lines_open():
			list.append("line:" + line)
	if built("treasury"):
		list.append("shelf:%d" % treasury_shelves())
	if built("hall"):
		for id in hall_origins():

			if Records.origin_open(id) and id != Origins.DEFAULT and not Origins.open_start(id):
				list.append("hall:" + id)
			if origin_won(id):
				list.append("gold:" + id)
	if built("watchtower"):
		list.append("wt:%d" % watch_floors())
		if best_difficulty() >= 0:
			list.append("flag:%d" % best_difficulty())
	if built("trophy"):
		for one in trophies():
			list.append("trophy:" + one["id"])
	list.append("lib:%d" % library_shelves())
	list.append("rt:%d" % record_floors())
	return list




static func changes(before: Array, after: Array) -> Array:
	var list:= []
	for part in after:
		if part in before or String(part).begins_with("world:"):
			continue
		var kind:= String(part).get_slice(":", 0)
		var value:= String(part).substr(kind.length() + 1)
		var building: String = { "b": value, "line": "training", "shelf": "treasury", "hall": "hall", "gold": "hall", "wt": "watchtower", "flag": "watchtower",
			"trophy": "trophy", "lib": "library", "rt": "record_tower" }.get(kind, "")
		if building == "":
			continue
		if kind != "b" and ("b:" + building) not in before:
			continue
		var text:= ""
		match kind:
			"b":
				text = L.t("base.reveal.built", { "building": building_name(value) })
			"line":
				text = L.t("base.reveal.spot", { "spot": L.t("base.spot." + String(SPOTS.get(value, "shield"))) })
			"shelf":
				text = L.t("base.reveal.shelf")
			"hall":
				text = L.t("base.reveal.banner", { "origin": Origins.origin_name(value) })
			"gold":
				text = L.t("base.reveal.gold", { "origin": Origins.origin_name(value) })
			"wt":
				text = L.t("base.reveal.watch", { "n": int(value) })
			"flag":
				text = L.t("base.reveal.flag", { "n": int(value) })
			"trophy":
				text = L.t("base.reveal.trophy", { "name": _trophy_name(value) })
			"lib":
				text = L.t("base.reveal.library")
			"rt":
				text = L.t("base.reveal.record_tower")

		if kind in ["shelf", "wt", "lib", "rt", "flag"] and _old_number(before, kind) >= int(value):
			continue
		list.append({ "building": building, "text": text })
	return list


static func _old_number(before: Array, kind: String) -> int:
	var best:= -1
	for part in before:
		if String(part).begins_with(kind + ":"):
			best = maxi(best, int(String(part).get_slice(":", 1)))
	return best


static func _trophy_name(id: String) -> String:
	for one in trophies():
		if one["id"] == id:
			return one["name"]
	return id



static func world_rose(before: Array, after: Array) -> int:
	var old_stage:= _old_number(before, "world")
	var now:= _old_number(after, "world")
	return old_stage if old_stage >= 0 and now > old_stage else -1





static func take_news() -> Dictionary:
	Records._ensure_loaded()
	var now:= parts()
	var seen = Records.data.get("base_seen")
	Records.data["base_seen"] = now
	if not (seen is Array):
		Records.save_records()
		return { "changes": [], "rose_from": -1 }
	var news:= { "changes": changes(seen, now), "rose_from": world_rose(seen, now) }
	if Array(seen) != now:
		Records.save_records()
	return news
