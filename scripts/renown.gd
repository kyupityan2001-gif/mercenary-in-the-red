class_name Renown
extends RefCounted








const CAP:= 10000

const RANKS:= [
	{ "id": "nameless", "min": 0, "adds": [] },
	{ "id": "rising", "min": 300, "adds": ["journal"] },
	{ "id": "known", "min": 800, "adds": ["named"] },
	{ "id": "famed", "min": 1550, "adds": ["best"] },
	{ "id": "veteran", "min": 2500, "adds": ["song"] },
	{ "id": "legend", "min": 4000, "adds": ["legend"] },
	{ "id": "myth", "min": 7000, "adds": ["myth"] },
	{ "id": "gods", "min": 10000, "adds": ["gods"] },
]

const COLORS:= {
	"nameless": Color(0.62, 0.58, 0.5), "rising": Color(0.72, 0.52, 0.32), "known": Color(0.55, 0.65, 0.85),
	"famed": Color(1.0, 0.82, 0.35), "veteran": Color(0.95, 0.7, 0.4), "legend": Color(1.0, 0.6, 0.3),
	"myth": Color(0.7, 0.75, 1.0), "gods": Color(1.0, 0.95, 0.7),
}

const NAMED_LIMIT:= 12

const MYTH_COUNT:= 3

const SONG_KINDS:= 3

static var points_override:= -1



static func points() -> int:
	if points_override >= 0:
		return mini(points_override, CAP)
	return mini(Records.fame(), CAP)



static func rank_index(at: int = -1) -> int:
	var value: int = points() if at < 0 else mini(at, CAP)
	var index:= 0
	for i in RANKS.size():
		if value >= int(RANKS[i]["min"]):
			index = i
	return index


static func rank_id(at: int = -1) -> String:
	return RANKS[rank_index(at)]["id"]



static func reached(id: String, at: int = -1) -> bool:
	for i in RANKS.size():
		if RANKS[i]["id"] == id:
			return rank_index(at) >= i
	return false



static func has(chapter: String, at: int = -1) -> bool:
	for i in range(0, rank_index(at) + 1):
		if chapter in RANKS[i]["adds"]:
			return true
	return false



static func chapter_rank(chapter: String) -> int:
	for i in RANKS.size():
		if chapter in RANKS[i]["adds"]:
			return i
	return 0



const SECRET_FROM:= 2500


static func secret(id: String) -> bool:
	if id == "":
		return false
	for i in RANKS.size():
		if RANKS[i]["id"] == id:
			return int(RANKS[i]["min"]) >= SECRET_FROM and not reached(id)
	return false



static func word(id: String = "") -> String:
	if secret(id):
		return L.t("renown.secret")
	return L.t("renown.rank.%s.word" % (id if id != "" else rank_id()))



static func heading(id: String = "") -> String:
	if secret(id):
		return L.t("renown.secret")
	return L.t("renown.heading", { "word": word(id) })


static func color(id: String = "") -> Color:
	return COLORS.get(id if id != "" else rank_id(), Color(1.0, 0.85, 0.3))



static func next_text(at: int = -1) -> String:
	var index:= rank_index(at)
	if index >= RANKS.size() - 1:
		return L.t("renown.next_top")
	var value: int = points() if at < 0 else mini(at, CAP)
	return L.t("renown.next", { "left": int(RANKS[index + 1]["min"]) - value, "word": word(RANKS[index + 1]["id"]) })



static func subtitle() -> String:
	var id:= rank_id()
	return L.t("renown.subtitle.%s" % id) if L.has("renown.subtitle.%s" % id) else ""



static func cover_path(id: String) -> String:
	return "res://images/renown/cover_%s.png" % id


static func backdrop_path(id: String) -> String:
	return "res://images/renown/bg_%s.png" % id


static func cover(id: String) -> Texture2D:
	var path:= cover_path(id)
	return load(path) if ResourceLoader.exists(path) else null



static func ladder_line(i: int) -> String:
	var rank: Dictionary = RANKS[i]
	var adds: PackedStringArray = []
	for chapter in rank["adds"]:
		adds.append(L.t("renown.chapter.%s" % chapter))
	if secret(rank["id"]):
		adds = [L.t("renown.secret")]
	return L.t("renown.ladder", { "mark": "●" if rank_index() >= i else "○", "min": int(rank["min"]), "heading": heading(rank["id"]),
		"adds": L.t("renown.sep").join(adds) if not adds.is_empty() else L.t("renown.chapter.none") })





static func honorer(id: String) -> String:
	return L.t("renown.honor.%s.who" % id)


static func honor_words(id: String) -> String:
	return L.t("renown.honor.%s.words" % id)



static func rose(before: int, after: int) -> String:
	var a:= rank_index(mini(before, CAP))
	var b:= rank_index(mini(after, CAP))
	return RANKS[b]["id"] if b > a else ""





static func history() -> Array:
	return Array(Records.data.get("history", [])).filter(func(one): return one is Dictionary)



static func progress_of(summary: Dictionary) -> int:
	if summary.get("serpent") is Dictionary and summary["serpent"].get("slain", false):
		return 4
	if summary.get("cleared", false):
		return 3
	if summary.get("beat_second", false):
		return 2
	if summary.get("beat_mid", false):
		return 1
	return 0



static func run_number(index: int) -> int:
	return maxi(int(Records.data.get("runs", 0)) - index, 1)



static func journal_line(index: int, summary: Dictionary) -> String:
	var calamity:= Calamities.calamity_name(String(summary.get("calamity", "")), L.t("records_screen.unknown_short"))
	var result:= ""
	match progress_of(summary):
		4:
			result = L.t("renown.journal.serpent", { "calamity": calamity })
		3:
			result = L.t("renown.journal.cleared", { "calamity": calamity })
		_:
			var map_no:= progress_of(summary) + 1
			result = L.t("renown.journal.gave_up" if summary.get("abandoned", false) else "renown.journal.wiped", { "map": map_no })
	var named: Array = Array(summary.get("named", [])).filter(func(one): return String(one) != "")
	var tail:= L.t("renown.journal.named", { "names": L.t("renown.sep").join(PackedStringArray(named.map(func(one): return String(one)))) }) if not named.is_empty() else ""
	var date:= date_of(summary)
	return L.t("renown.journal.line", { "n": run_number(index), "origin": Origins.origin_name(String(summary.get("origin", "")), L.t("records_screen.unknown_short")),
		"result": result, "tail": tail, "date": L.t("renown.journal.date", { "date": date }) if date != "" else "" })




static func named_mercs(limit: int = NAMED_LIMIT) -> Array:
	var found:= []
	var seen:= {}
	var list:= history()
	for i in list.size():
		var summary: Dictionary = list[i]
		var people:= []
		for entry in summary.get("survivors", []):
			if entry is Dictionary:
				people.append([entry, false])
		for entry in summary.get("fallen", []):
			if entry is Dictionary:
				people.append([entry, true])
		for pair in people:
			var entry: Dictionary = pair[0]
			var pack = entry.get("pack", {})
			if not pack is Dictionary:
				pack = {}
			var tier:= int(entry.get("tier", pack.get("tier", 1)))
			var epithet:= String(entry.get("epithet", pack.get("epithet", "")))
			if tier < 5 and epithet == "":
				continue
			var called:= String(entry.get("name", ""))
			if called == "" or seen.has(called):
				continue
			seen[called] = true
			var type_id:= String(entry.get("type_id", pack.get("type_id", "")))
			var words: PackedStringArray = []
			if tier >= 5:
				words.append(L.t("renown.named.raised"))
			if epithet != "":
				words.append(L.t("renown.named.epithet"))
			words.append(L.t("renown.named.fell" if pair[1] else "renown.named.lived", { "n": run_number(i) }))
			found.append({ "called": called, "type_id": type_id, "look": int(entry.get("look", pack.get("look", 0))), "notable": String(pack.get("notable", entry.get("notable", ""))),
				"tier": tier, "epithet": epithet, "fallen": pair[1], "line": L.t("renown.sep_sentence").join(words), "battles": int(entry.get("survived", pack.get("battles_survived", 0))) })
			if found.size() >= limit:
				return found
	return found



static func statue_merc() -> Dictionary:
	var best:= {}
	for summary in history():
		for entry in summary.get("survivors", []) + summary.get("fallen", []):
			if not entry is Dictionary:
				continue
			var pack = entry.get("pack", {})
			if not pack is Dictionary:
				pack = {}
			var type_id:= String(entry.get("type_id", pack.get("type_id", "")))
			if not MercTypes.TYPES.has(type_id):
				continue
			var score:= int(entry.get("tier", 1)) * 1000 + int(entry.get("survived", 0))
			if best.is_empty() or score > int(best["score"]):
				best = { "score": score, "called": String(entry.get("name", "")), "type_id": type_id, "look": int(entry.get("look", pack.get("look", 0))),
					"notable": String(pack.get("notable", "")), "tier": int(entry.get("tier", 1)) }
	return best



static func run_score(summary: Dictionary) -> int:
	return progress_of(summary) * 100000 + int(summary.get("difficulty", 0)) * 1000 + int(summary.get("squares", 0))



static func best_runs(count: int = 1) -> Array:
	var list:= history()
	var ranked:= []
	for i in list.size():
		ranked.append([i, list[i]])
	ranked.sort_custom(func(a, b): return run_score(a[1]) > run_score(b[1]) or (run_score(a[1]) == run_score(b[1]) and a[0] < b[0]))
	return ranked.slice(0, count)



static func bosses_text(summary: Dictionary) -> String:
	var names: PackedStringArray = []
	var reach:= progress_of(summary)
	if reach >= 1:
		names.append(L.t("renown.boss.van"))
	if reach >= 2:
		names.append(L.t("renown.boss.second"))
	if reach >= 3:
		names.append(L.t("renown.boss.final", { "calamity": Calamities.calamity_name(String(summary.get("calamity", "")), "") }))
	if reach >= 4:
		names.append(L.t("renown.boss.serpent"))
	return L.t("renown.sep").join(names) if not names.is_empty() else L.t("renown.boss.none")



static func hero_of(summary: Dictionary) -> String:
	var best:= ""
	var best_tier:= -1
	for entry in summary.get("survivors", []):
		if entry is Dictionary and int(entry.get("tier", 1)) > best_tier:
			best_tier = int(entry.get("tier", 1))
			best = String(entry.get("name", ""))
	return MercTypes.shown_name(best) if best != "" else L.t("renown.song.nobody")



static func team_text(summary: Dictionary) -> String:
	var names: PackedStringArray = []
	for entry in summary.get("survivors", []):
		if entry is Dictionary:
			names.append(L.t("renown.best.member", { "name": MercTypes.shown_name(String(entry.get("name", ""))), "job": String(entry.get("job", "")), "stars": "★".repeat(clampi(int(entry.get("tier", 1)), 1, 5)) }))
	return L.t("renown.sep").join(names) if not names.is_empty() else L.t("renown.best.no_one")



static func deck_text(summary: Dictionary) -> String:
	var view = summary.get("end_view")
	var deck = view.get("kit", {}).get("deck", []) if view is Dictionary and view.get("kit") is Dictionary else []
	if not deck is Array or deck.is_empty():
		return L.t("renown.best.no_deck")
	var total:= 0
	var counted:= []
	for entry in deck:
		if not entry is Dictionary:
			continue
		var card:= RunEnd.kit_card(entry)
		var count:= int(entry.get("count", 1))
		total += count
		if card != null:
			counted.append([card.shown_name(), count])
	counted.sort_custom(func(a, b): return a[1] > b[1])
	var top: PackedStringArray = []
	for one in counted.slice(0, 3):
		top.append(L.t("renown.best.card", { "name": one[0], "count": one[1] }))
	return L.t("renown.best.deck", { "count": total, "top": L.t("renown.sep").join(top) })



static func song(summary: Dictionary) -> PackedStringArray:
	var kind: int = absi(hash(str(summary.get("ended", {})) + String(summary.get("origin", "")) + str(summary.get("play_seconds", 0)))) % SONG_KINDS
	var calamity:= Calamities.calamity_name(String(summary.get("calamity", "")), L.t("renown.song.unknown_calamity"))
	var values:= { "origin": Origins.origin_name(String(summary.get("origin", "")), L.t("records_screen.unknown_short")), "calamity": calamity,
		"hero": hero_of(summary), "count": Array(summary.get("survivors", [])).size() + Array(summary.get("fallen", [])).size(),
		"fallen": Array(summary.get("fallen", [])).size(), "level": int(summary.get("difficulty", 0)),
		"deed": L.t("renown.song.deed.%d" % progress_of(summary)) }
	var lines: PackedStringArray = []
	for n in range(1, 5):
		lines.append(L.t("renown.song.%d.%d" % [kind, n], values))
	return lines



static func gods_lines() -> PackedStringArray:
	var first: Dictionary = Records.data.get("first_run_date", {}) if Records.data.get("first_run_date") is Dictionary else {}
	if first.is_empty():
		var list:= history()
		for i in range(list.size() - 1, -1, -1):
			if list[i].get("ended") is Dictionary:
				first = list[i]["ended"]
				break
	var date:= date_of({ "ended": first }) if not first.is_empty() else L.t("renown.gods.no_date")
	var lines: PackedStringArray = []
	lines.append(L.t("renown.gods.book"))
	lines.append(L.t("renown.gods.walk", { "runs": int(Records.data.get("runs", 0)), "clears": int(Records.data.get("clears", 0)),
		"named": named_mercs(999).size(), "date": date }))
	return lines



const STONE_SHADER:= "shader_type canvas_item;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tfloat g = dot(c.rgb, vec3(0.3, 0.59, 0.11));\n\tg = 0.25 + g * 0.7;\n\tCOLOR = vec4(vec3(g * 0.93, g * 0.9, g * 0.84), c.a * COLOR.a);\n}"










static func make_statue() -> Control:
	var who:= statue_merc()
	var box:= VBoxContainer.new()
	box.name = "RenownStatue"
	box.custom_minimum_size = Vector2(250, 300)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_constant_override("separation", -18)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var picture:= TextureRect.new()
	picture.name = "StatueFigure"
	var path:= MercTypes.TYPES["footman"]["image"] as String
	if not who.is_empty():
		path = Notables.image_path(String(who["notable"]), MercTypes.image_path(String(who["type_id"]), int(who["look"])))
	picture.texture = load(path)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(250, 230)
	var material:= ShaderMaterial.new()
	var shader:= Shader.new()
	shader.code = STONE_SHADER
	material.shader = shader
	picture.material = material
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(picture)
	var pedestal:= TextureRect.new()
	pedestal.name = "StatuePedestal"
	if ResourceLoader.exists("res://images/renown/pedestal.png"):
		pedestal.texture = load("res://images/renown/pedestal.png")
	pedestal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pedestal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pedestal.custom_minimum_size = Vector2(250, 90)
	pedestal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(pedestal)
	var plate:= UI.make_label(MercTypes.shown_name(String(who.get("called", ""))) if not who.is_empty() else "", 15)
	plate.name = "StatueName"
	plate.custom_minimum_size = Vector2(250, 24)
	plate.add_theme_color_override("font_color", Color(0.95, 0.9, 0.75))
	plate.add_theme_constant_override("outline_size", 5)
	plate.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.06, 0.9))
	UI.fit_text(plate, 15, 11)
	box.add_child(plate)
	return box



static func date_of(summary: Dictionary) -> String:
	return load("res://scripts/records_screen.gd").date_text(summary)
