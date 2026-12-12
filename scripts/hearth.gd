class_name Hearth
extends RefCounted







const MAX_MEMORIES:= 12

const BIG_HIT_MIN:= 15


const VARIANTS_MAX:= 6

const DRINK_ORDER:= ["big_kill_top", "lost_mate", "big_kill", "near_death", "big_hit", "first_kill", "end"]

const SORTS:= ["new", "stars", "kills"]

static var enabled:= true





static func place() -> String:
	return WorldMap.story_land(false) if not Run.map.is_empty() else ""



static func keeps(merc: Merc) -> bool:
	return enabled and merc != null and merc.notable == "" and not merc.undead and not merc.escort and not merc.dragon_egg



static func note(merc: Merc, kind: String, who: String = "", n: int = 0, bigger: bool = false) -> void:
	if not keeps(merc):
		return
	var memory:= { "k": kind, "at": place(), "who": who, "n": n }
	var list: Array = Array(merc.memories).duplicate(true)
	for i in list.size():
		if list[i] is Dictionary and String(list[i].get("k", "")) == kind:
			if bigger and n > int(list[i].get("n", 0)):
				list[i] = memory
				merc.memories = list
			return
	if list.size() >= MAX_MEMORIES:
		return
	list.append(memory)
	merc.memories = list



static func note_kill(merc: Merc, enemy_name: String, rank: int) -> void:
	note(merc, "first_kill", enemy_name)
	if rank > 0:
		note(merc, "big_kill", enemy_name, rank, true)



static func after_battle(merc: Merc, fallen: Array, epithet_id: String) -> void:
	if not keeps(merc):
		return
	if merc.hp > 0 and merc.hp * 10 <= merc.max_hp:
		note(merc, "near_death")
	for other in fallen:
		if other is Merc and other != merc and not (other as Merc).undead and not (other as Merc).escort and not (other as Merc).dragon_egg:
			note(merc, "lost_mate", (other as Merc).called())
			break
	if epithet_id != "":
		note(merc, "epithet", Epithets.epithet_name(epithet_id))



static func note_hit(merc: Merc, amount: int) -> void:
	if amount >= BIG_HIT_MIN:
		note(merc, "big_hit", "", amount, true)



static func note_choice(event_id: String, party: Array) -> void:
	for merc in party:
		if merc is Merc:
			note(merc, "choice:" + event_id)



static func add_end(pack: Dictionary, calamity: String, cleared: bool, run_no: int, at: String) -> void:
	var list: Array = Array(pack.get("memories", [])).duplicate(true) if pack.get("memories") is Array else []
	while list.size() >= MAX_MEMORIES:
		list.remove_at(0)
	list.append({ "k": "end:%d" % run_no, "at": at, "who": "", "n": 1 if cleared else 0, "cal": calamity })
	pack["memories"] = list





static func called(entry: Dictionary) -> String:
	var pack: Dictionary = entry.get("pack", {})
	return Merc.called_from(String(pack.get("name", "")), String(pack.get("epithet", "")), String(pack.get("notable", "")))


static func plain_name(entry: Dictionary) -> String:
	return MercTypes.shown_name(String(entry.get("pack", {}).get("name", "")))


static func tier_of(entry: Dictionary) -> int:
	var type_id:= String(entry.get("pack", {}).get("type_id", ""))
	return int(MercTypes.TYPES[type_id]["tier"]) if MercTypes.TYPES.has(type_id) else 1


static func kills_of(entry: Dictionary) -> int:
	return int(entry.get("pack", {}).get("kills", 0))



static func survived_of(entry: Dictionary) -> int:
	return int(entry.get("survived", entry.get("pack", {}).get("battles_survived", 0)))



static func runs_of(entry: Dictionary) -> Array:
	var runs = entry.get("runs")
	if runs is Array and not runs.is_empty():
		return runs
	return [{ "origin": entry.get("origin", ""), "calamity": entry.get("calamity", ""), "cleared": entry.get("cleared", true) }]



static func run_line(run: Dictionary) -> String:
	return L.t("r495.card.run_line", { "origin": Origins.origin_name(String(run.get("origin", "")), L.t("r495.unknown")),
		"calamity": Calamities.calamity_name(String(run.get("calamity", "")), L.t("r495.unknown")),
		"result": L.t("r495.result.clear") if run.get("cleared", true) else L.t("r495.result.quit") })



static func run_mark(entry: Dictionary) -> String:
	var last: Dictionary = runs_of(entry)[-1]
	return L.t("r495.same_run", { "calamity": Calamities.calamity_name(String(last.get("calamity", "")), L.t("r495.unknown")) })



static func sorted(list: Array, how: String) -> Array:
	var order:= {}
	for i in list.size():
		order[list[i]] = i
	var out: Array = list.duplicate()
	if how == "stars":
		out.sort_custom(func(a, b): return tier_of(a) > tier_of(b) if tier_of(a) != tier_of(b) else order[a] < order[b])
	elif how == "kills":
		out.sort_custom(func(a, b): return kills_of(a) > kills_of(b) if kills_of(a) != kills_of(b) else order[a] < order[b])
	return out





static func stories(entry: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	var pack: Dictionary = entry.get("pack", {})
	var traits: Array = pack.get("traits", []) if pack.get("traits") is Array else []
	var memories: Array = pack.get("memories", []) if pack.get("memories") is Array else []
	for memory in memories:
		if memory is Dictionary:
			var line:= memory_line(memory, traits, String(entry.get("gid", "")))
			if line != "":
				lines.append(line)
	if lines.is_empty():
		lines = old_stories(entry)
	return lines



static func memory_line(memory: Dictionary, traits: Array, seed_text: String = "") -> String:
	var kind:= String(memory.get("k", ""))
	var base:= kind.get_slice(":", 0)
	var args:= _args(memory)
	if base == "choice":
		var key:= _pick("r495.choice." + kind.get_slice(":", 1), traits, seed_text + kind)
		return L.t(key, args) if key != "" else ""
	if base == "end":
		base = "end_clear" if int(memory.get("n", 0)) > 0 else "end_quit"
	var key:= _pick("r495.mem." + base, traits, seed_text + kind)
	return L.t(key, args) if key != "" else ""



static func _args(memory: Dictionary) -> Dictionary:
	var at:= String(memory.get("at", ""))
	return { "at": at if at != "" else L.t("r495.somewhere"), "who": String(memory.get("who", "")), "n": int(memory.get("n", 0)),
		"calamity": Calamities.calamity_name(String(memory.get("cal", "")), L.t("r495.calamity_some")) }



static func _pick(head: String, traits: Array, seed_text: String) -> String:
	for trait_id in traits:
		if L.has("%s.t_%s" % [head, trait_id]):
			return "%s.t_%s" % [head, trait_id]
	var count:= 0
	while count < VARIANTS_MAX and L.has("%s.%d" % [head, count]):
		count += 1
	if count == 0:
		return ""
	return "%s.%d" % [head, absi(hash(seed_text)) % count]



static func old_stories(entry: Dictionary) -> PackedStringArray:
	var pack: Dictionary = entry.get("pack", {})
	var kills:= kills_of(entry)
	var lines: PackedStringArray = []
	var run: Dictionary = runs_of(entry)[0]
	var args:= { "origin": Origins.origin_name(String(run.get("origin", "")), L.t("r495.band_some")),
		"calamity": Calamities.calamity_name(String(run.get("calamity", "")), L.t("r495.calamity_some")),
		"who": Epithets.epithet_name(String(pack.get("epithet", ""))) }
	lines.append(L.t("r495.old.run.clear" if run.get("cleared", true) else "r495.old.run.quit", args))
	var kill_word:= "none" if kills <= 0 else ("few" if kills < 10 else ("many" if kills < 30 else "lots"))
	lines.append(L.t("r495.old.kills." + kill_word, args))
	lines.append(L.t("r495.old.survived." + ("few" if survived_of(entry) < 8 else "many"), args))
	if String(pack.get("epithet", "")) != "" and Epithets.EPITHETS.has(String(pack.get("epithet", ""))):
		lines.append(L.t("r495.old.epithet", args))
	return lines



static func drink_story(entry: Dictionary) -> String:
	var memories: Array = entry.get("pack", {}).get("memories", []) if entry.get("pack", {}).get("memories") is Array else []
	var best:= {}
	var best_base:= ""
	var best_rank:= DRINK_ORDER.size() + 1
	for memory in memories:
		if not (memory is Dictionary):
			continue
		var base:= String(memory.get("k", "")).get_slice(":", 0)
		if base == "big_kill" and int(memory.get("n", 0)) >= 2:
			base = "big_kill_top"
		var rank:= DRINK_ORDER.find(base)
		if rank < 0:
			rank = DRINK_ORDER.size()
		if rank < best_rank:
			best_rank = rank
			best = memory
			best_base = base
	if best.is_empty():
		var run: Dictionary = runs_of(entry)[0]
		return L.t("r495.drink.old", { "origin": Origins.origin_name(String(run.get("origin", "")), L.t("r495.band_some")),
			"calamity": Calamities.calamity_name(String(run.get("calamity", "")), L.t("r495.calamity_some")) })
	var key:= "r495.drink." + best_base
	return L.t(key if L.has(key) else "r495.drink.default", _args(best))





static func comrades(entry: Dictionary, list: Array) -> Array:
	var run_no:= int(entry.get("run_no", 0))
	if run_no <= 0:
		return []
	var gid:= String(entry.get("gid", ""))
	return list.filter(func(other): return other is Dictionary and int(other.get("run_no", 0)) == run_no and String(other.get("gid", "")) != gid)



static func duo_lines(a: Dictionary, b: Dictionary) -> String:
	var args:= { "a": called(a), "b": called(b), "at": L.t("r495.somewhere"), "mate": "", "calamity": L.t("r495.calamity_some") }
	var run: Dictionary = runs_of(a)[-1]
	args["calamity"] = Calamities.calamity_name(String(run.get("calamity", "")), L.t("r495.calamity_some"))
	var mates_b:= {}
	for memory in _memories(b):
		if String(memory.get("k", "")) == "lost_mate":
			mates_b[String(memory.get("who", ""))] = memory
	var head:= "r495.duo.run_clear" if run.get("cleared", true) else "r495.duo.run_quit"
	for memory in _memories(a):
		if String(memory.get("k", "")) == "lost_mate" and mates_b.has(String(memory.get("who", ""))):
			head = "r495.duo.mate"
			args["mate"] = String(memory.get("who", ""))
			if String(memory.get("at", "")) != "":
				args["at"] = String(memory["at"])
			break
	var key:= _pick(head, [], String(a.get("gid", "")) + String(b.get("gid", "")))
	return L.t(key, args) if key != "" else ""


static func _memories(entry: Dictionary) -> Array:
	var list = entry.get("pack", {}).get("memories", [])
	return Array(list).filter(func(one): return one is Dictionary) if list is Array else []






const BYE_ORDER:= ["big_kill_top", "near_death", "lost_mate", "big_kill", "star5", "epithet", "big_hit", "path", "first_kill", "choice"]

const BYE_QUIT:= ["near_death", "lost_mate"]



static func top_memory(entry: Dictionary) -> Dictionary:
	var best:= {}
	var best_rank:= BYE_ORDER.size()
	for memory in _memories(entry):
		var base:= String(memory.get("k", "")).get_slice(":", 0)
		if base == "big_kill" and int(memory.get("n", 0)) >= 2:
			base = "big_kill_top"
		var rank:= BYE_ORDER.find(base)
		if rank >= 0 and rank < best_rank:
			best_rank = rank
			best = { "base": base, "memory": memory }
	return best




static func farewell_line(entry: Dictionary, cleared: bool) -> String:
	var pack: Dictionary = entry.get("pack", {}) if entry.get("pack") is Dictionary else {}
	var traits: Array = pack.get("traits", []) if pack.get("traits") is Array else []
	var path:= String(pack.get("path", ""))
	var best:= top_memory(entry)
	var base:= String(best.get("base", ""))
	var args:= _args(best["memory"]) if not best.is_empty() else {}
	args["path"] = Paths.path_name(path) if path != "" else ""
	var head:= ""
	if not cleared:
		head = "r495.bye.quit." + (base if base in BYE_QUIT else "plain")
	elif base != "":
		head = "r495.bye." + base
	else:
		head = "r495.bye.none." + ("path" if path != "" else ("high" if tier_of(entry) >= 3 else "low"))
	var key:= _pick(head, traits, String(entry.get("gid", "")) + ":bye")
	return L.t(key, args) if key != "" else ""
