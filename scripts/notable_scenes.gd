class_name NotableScenes
extends RefCounted
const Ruins:= preload("res://scripts/ruins.gd")











const IDS:= ["siegbert", "ottmar", "heinz", "ilse", "gunhild", "wenzel", "lutz", "foundling", "ekkehard", "margarete",
	"bruno", "joachim", "anselm", "abel", "dorothea", "reinhard", "glick", "gottfried"]



const TALKS:= {
	"hg1": { "who": ["heinz", "gunhild"], "lines": ["heinz", "gunhild", "heinz", "gunhild"] },
	"sg1": { "who": ["siegbert", "gottfried"], "lines": ["siegbert", "gottfried", "siegbert", "gottfried"] },
	"aa1": { "who": ["anselm", "abel"], "lines": ["crew", "anselm", "abel", "both"] },
	"jm1": { "who": ["joachim", "margarete"], "lines": ["margarete", "joachim", "margarete", "joachim"] },
	"of1": { "who": ["ottmar", "foundling"], "lines": ["ottmar", "foundling", "ottmar"] },
	"wd1": { "who": ["wenzel", "dorothea"], "lines": ["wenzel", "dorothea", "wenzel", "dorothea"] },
	"er1": { "who": ["ekkehard", "reinhard"], "lines": ["reinhard", "ekkehard", "reinhard"] },
	"bi1": { "who": ["bruno", "ilse"], "lines": ["ilse", "bruno", "ilse"] },
	"gj1": { "who": ["glick", "joachim"], "lines": ["glick", "joachim", "glick", "joachim"] },
	"sl1": { "who": ["siegbert", "lutz"], "lines": ["lutz", "siegbert", "lutz"] },

	"hg2": { "who": ["heinz", "gunhild"], "lines": ["gunhild", "heinz", "gunhild", "heinz"], "after": "hg1" },
	"sg2": { "who": ["siegbert", "gottfried"], "lines": ["gottfried", "siegbert", "gottfried", "siegbert"], "after": "sg1" },
	"aa2": { "who": ["anselm", "abel"], "lines": ["abel", "anselm", "abel", "anselm"], "after": "aa1" },
	"jm2": { "who": ["joachim", "margarete"], "lines": ["joachim", "margarete", "joachim"], "after": "jm1" },
	"of2": { "who": ["ottmar", "foundling"], "lines": ["foundling", "ottmar", "foundling", "ottmar"], "after": "of1" },
	"wd2": { "who": ["wenzel", "dorothea"], "lines": ["dorothea", "wenzel", "dorothea", "wenzel"], "after": "wd1" },
	"er2": { "who": ["ekkehard", "reinhard"], "lines": ["ekkehard", "reinhard", "ekkehard", "reinhard"], "after": "er1" },
	"bi2": { "who": ["bruno", "ilse"], "lines": ["bruno", "ilse", "bruno", "ilse"], "after": "bi1" },
	"gj2": { "who": ["glick", "joachim"], "lines": ["glick", "joachim", "glick", "joachim"], "after": "gj1" },
	"sl2": { "who": ["siegbert", "lutz"], "lines": ["siegbert", "lutz", "siegbert", "lutz"], "after": "sl1" },

	"hgg": { "who": ["heinz", "gunhild", "gottfried"], "lines": ["heinz", "gunhild", "gottfried", "heinz"] },
	"aao": { "who": ["anselm", "abel", "ottmar"], "lines": ["ottmar", "anselm", "abel", "ottmar"] },
	"djg": { "who": ["dorothea", "joachim", "glick"], "lines": ["glick", "joachim", "dorothea", "glick"] },

	"tr1": { "who": ["takaya", "raijin"], "lines": ["takaya", "raijin", "takaya", "raijin", "takaya"] },
	"tr2": { "who": ["takaya", "raijin"], "lines": ["takaya", "raijin", "takaya", "raijin"], "after": "tr1" },
	"tc1": { "who": ["takaya", "charles"], "lines": ["charles", "takaya", "charles", "takaya"] },
	"tc2": { "who": ["takaya", "charles"], "lines": ["charles", "takaya", "charles", "takaya", "charles"], "after": "tc1" },
	"rc1": { "who": ["raijin", "charles"], "lines": ["charles", "raijin", "charles", "raijin"] },
	"rc2": { "who": ["raijin", "charles"], "lines": ["charles", "raijin", "charles", "raijin", "charles"], "after": "rc1" },
}

const MONOLOGUES:= 3

const STORY_LINES:= 3

const STORY_BATTLES:= 5

const SAY_SCENES:= { "start": "start", "kill": "kill", "wound": "wound", "half": "wound", "win": "win" }

const TALKS_PER_CAMP:= [2, 1, 1, 1]

const PANEL_NAME:= "NotableTalk"
const FACE_SIZE:= Vector2(56, 68)
const COLOR:= Color(1.0, 0.82, 0.35)


const SOBER_DAMAGE:= 2

const EVENT_WEIGHT:= 2




static func state() -> Dictionary:
	if not (Run.notable_scenes is Dictionary):
		Run.notable_scenes = {}
	for key in ["talks", "event_acts"]:
		if not (Run.notable_scenes.get(key) is Array):
			Run.notable_scenes[key] = []
	return Run.notable_scenes


static func heard() -> Array:
	var notes:= Records.notable_data()
	if not (notes.get("talks") is Array):
		notes["talks"] = []
	return notes["talks"]


static func story_count(id: String) -> int:
	var notes:= Records.notable_data()
	if not (notes.get("story") is Dictionary):
		notes["story"] = {}
	return clampi(int(notes["story"].get(id, 0)), 0, STORY_LINES)


static func true_dragon() -> bool:
	return bool(Records.notable_data().get("true_dragon", false))


static func note_true_dragon() -> void:
	Records.notable_data()["true_dragon"] = true
	Records.save_records()



static func short_name(id: String, party: Array = []) -> String:
	for merc in party:
		if merc != null and merc.notable == id:
			return MercTypes.shown_name(merc.display_name)
	if id == "foundling" and Notables.foundling_name() != "":
		return MercTypes.shown_name(Notables.foundling_name())
	return MercTypes.shown_name(Notables.NOTABLES[id]["name"]) if Notables.has(id) else id


static func picture(id: String) -> Texture2D:
	var path:= Notables.image_path(id)
	return load(path) if path != "" else null



static func living(party: Array, id: String) -> Merc:
	for merc in party:
		if merc != null and merc.notable == id and not merc.is_dead():
			return merc
	return null





static func talk_pool(party: Array) -> Array:
	var seen: Array = state()["talks"]
	var pool:= []
	for id in TALKS:
		var info: Dictionary = TALKS[id]
		if id in seen:
			continue
		if info["who"].any(func(who): return living(party, who) == null):
			continue
		if info.has("after") and (info["after"] not in heard() or info["after"] in seen):
			continue
		pool.append(id)
	return pool



static func take_talks(party: Array) -> Array:
	if not Chatter.enabled or Settings.skip_merc_lines:
		return []
	var pool:= talk_pool(party)
	var taken:= []
	for n in TALKS_PER_CAMP[Chatter.level()]:
		if pool.is_empty():
			break
		var id: String = pool[Chatter._rng().randi_range(0, pool.size() - 1)]
		pool.erase(id)

		pool = pool.filter(func(other): return TALKS[other]["who"] != TALKS[id]["who"])
		taken.append(id)
		note_talk(id)
	return taken


static func note_talk(id: String) -> void:
	if id not in state()["talks"]:
		state()["talks"].append(id)
	if id not in heard():
		heard().append(id)
		Records.save_records()



static func speaker_name(speaker: String, talk_id: String, party: Array) -> String:
	match speaker:
		"crew":
			return L.t("n444.speaker.crew")
		"both":
			return L.t("n444.speaker.both")
	return short_name(speaker, party)



static func talk_title(talk_id: String, party: Array = []) -> String:
	var names: PackedStringArray = []
	for who in TALKS[talk_id]["who"]:
		names.append(short_name(who, party))
	return L.t("n444.talk_sep").join(names)



static func talk_text(talk_id: String, party: Array = []) -> String:
	var rows: PackedStringArray = []
	var speakers: Array = TALKS[talk_id]["lines"]
	for i in speakers.size():
		rows.append(L.t("n444.talk_row", { "who": speaker_name(speakers[i], talk_id, party), "text": L.t("n444.talk.%s.%d" % [talk_id, i]) }))
	return "\n".join(rows)




static func show_talks(host: Control, ids: Array, party: Array, done: Callable = Callable()) -> void:
	if ids.is_empty() or host == null or not host.is_inside_tree() or not Effects.enabled:
		if done.is_valid():
			done.call()
		return
	var queue:= ids.duplicate()
	var id: String = queue.pop_front()
	show_talk(host, id, party, func(): show_talks(host, queue, party, done))


static func show_talk(host: Control, talk_id: String, party: Array, done: Callable = Callable()) -> PanelContainer:
	var panel:= PanelContainer.new()
	panel.name = PANEL_NAME
	panel.z_index = 85
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.07, 0.1, 0.95)
	style.border_color = COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(column)
	var title:= UI.make_label(L.t("n444.talk_heading", { "title": talk_title(talk_id, party) }), 14)
	title.name = "TalkTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_color_override("font_color", Color(0.75, 0.75, 0.8))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(title)
	var rows:= VBoxContainer.new()
	rows.name = "TalkRows"
	rows.add_theme_constant_override("separation", 6)
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(rows)
	var button:= Button.new()
	button.name = "TalkNext"
	button.size_flags_horizontal = Control.SIZE_SHRINK_END
	button.custom_minimum_size = Vector2(140, 36)
	column.add_child(button)
	host.add_child(panel)
	var speakers: Array = TALKS[talk_id]["lines"]
	var at:= { "i": 0 }
	var place:= func():
		if not is_instance_valid(panel):
			return
		panel.reset_size()
		var view: Vector2 = host.size if host.size.x > 0 else Vector2(1280, 720)
		panel.position = Vector2(roundf((view.x - panel.size.x) / 2.0), 84.0)
	var step:= func():
		if at["i"] >= speakers.size():
			panel.queue_free()
			if done.is_valid():
				done.call()
			return
		var i: int = at["i"]
		rows.add_child(_talk_row(speakers[i], talk_id, party, Notables.rename_in(L.t("n444.talk.%s.%d" % [talk_id, i]), party), i % 2 == 1))
		at["i"] += 1
		button.text = L.t("n444.next") if at["i"] < speakers.size() else L.t("n444.close")
		place.call()
	button.pressed.connect(step)
	panel.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			step.call())
	step.call()
	if host.is_inside_tree():
		host.get_tree().process_frame.connect(place, CONNECT_ONE_SHOT)
	return panel



static func _talk_row(speaker: String, talk_id: String, party: Array, text: String, right: bool) -> Control:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_END if right else BoxContainer.ALIGNMENT_BEGIN
	var face:= TextureRect.new()
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = FACE_SIZE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Notables.has(speaker):
		face.texture = picture(speaker)
	var words:= VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var who:= UI.make_label(speaker_name(speaker, talk_id, party), 14)
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT
	who.add_theme_color_override("font_color", COLOR)
	who.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(who)
	var said:= UI.make_label(L.t("notable.quote", { "text": text }), 17)
	said.name = "TalkLine"
	UI.style_flavor(said)
	said.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	said.custom_minimum_size.x = 520
	said.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(said)
	if right:
		row.add_child(words)
		row.add_child(face)
	else:
		row.add_child(face)
		row.add_child(words)
	return row




static func has_monologue(merc: Merc) -> bool:
	return merc != null and merc.notable in IDS and L.has("n444.mono.%s.0" % merc.notable)


static func monologue_keys(merc: Merc) -> Array:
	var keys:= []
	for i in MONOLOGUES:
		keys.append("n444.mono.%s.%d" % [merc.notable, i])
	return keys





static func say_keys(merc: Merc, scene: String) -> Array:
	if merc == null or merc.notable not in IDS or not SAY_SCENES.has(scene):
		return []
	var base:= "n444.say.%s.%s" % [merc.notable, SAY_SCENES[scene]]
	return [base + ".0", base + ".1"] if L.has(base + ".0") else []



static func moment_key(merc: Merc) -> String:
	return "n444.d.%s" % merc.notable if merc != null and merc.notable in IDS else ""





static func story_step(merc: Merc) -> String:
	if merc == null or merc.notable not in IDS:
		return ""
	var have:= story_count(merc.notable)
	if have >= STORY_LINES:
		return ""
	Records.notable_data()["story"][merc.notable] = have + 1
	Records.save_records()
	return Notables.rename_in(L.t("n444.story.%s.%d" % [merc.notable, have + 1]), [merc])



static func story_text(id: String) -> String:
	var lines: PackedStringArray = []
	for i in range(1, story_count(id) + 1):
		lines.append(L.t("n444.story_row", { "text": L.t("n444.story.%s.%d" % [id, i]) }))
	if story_count(id) >= STORY_LINES:
		lines.append(L.t("n444.story.done"))
	if id == "heinz" and true_dragon():
		lines.append(L.t("n444.c.heinz.record"))

	if id == "anselm":
		var abel:= story_text("abel")
		if abel != "":
			lines.append(L.t("n444.story_twin", { "name": short_name("abel") }))
			lines.append(abel)
	return "\n".join(lines)





static func event_notable(event_id: String) -> String:
	return String(Events.EVENTS.get(event_id, {}).get("notable", ""))




static func event_open(event_id: String, party: Array) -> bool:
	var id:= event_notable(event_id)
	if id == "" or living(party, id) == null:
		return false
	return Run.act not in state()["event_acts"]


static func note_event(event_id: String) -> void:
	if event_notable(event_id) != "" and Run.act not in state()["event_acts"]:
		state()["event_acts"].append(Run.act)



static func sober(merc: Merc) -> bool:
	return merc != null and merc.notable == "siegbert" and int(state().get("sober_act", -1)) == Run.act








const EFFECTS:= ["n444_dig", "n444_pouch", "n444_sober", "n444_duel"]
const DUEL_MERIT:= 5
const ILSE_FIGHT_MERIT:= 5


static func is_reward(effect: Dictionary) -> bool:
	return effect.get("type", "") in EFFECTS



static func make(event: Dictionary, context: Dictionary, party: Array, tier: int) -> void:
	var id: String = event.get("notable", "")
	if id == "":
		return
	var who:= living(party, id)

	if who == null and not party.is_empty():
		who = party[0]
	context["a"] = who
	var line: String = who.line() if who != null else Ev313.party_line(party)
	match id:
		"heinz":
			context["nb_item"] = Equipment.roll_graded(Grades.FINE, Equipment.ARMOR, line)
		"siegbert":
			context["nb_item"] = Equipment.roll_graded(Grades.FINE, Equipment.WEAPON, line)
		"glick", "joachim":
			context["nb_item"] = Equipment.roll_graded(Grades.FINE, "", Ev313.party_line(party))
		"ilse":
			var row: int = clampi(Run.map_pos[0], 0, WorldMap.ROWS - 1) if not Run.map_pos.is_empty() else 0
			var depth: int = WorldMap.depth_at(Run.act, row)

			var fight: Dictionary = Contracts.make_at("n444.fight.scouts", ["bb_scout", "bb_scout", "bb_scout"], Contracts.SAFE, tier, depth, false)
			fight["reward"] = 0
			fight["loot"] = Equipment.roll_graded(Grades.FINE, "", Ev313.party_line(party))
			fight["merit_notable"] = "ilse"
			fight["notable_merit"] = ILSE_FIGHT_MERIT
			context["nb_fight"] = fight
		"gottfried":
			context["nb_foe"] = Events.duel_foe(tier)
			context["nb_prize"] = Equipment.roll_graded(Grades.RARE, Equipment.WEAPON, line)
		"foundling":
			var goods: Array = Pouch.ITEMS.keys().filter(func(item): return Grades.ORDER.find(Pouch.grade(item)) >= Grades.ORDER.find(Grades.FINE))
			goods.shuffle()
			context["pouch_items"] = goods.slice(0, 2)
	if id == "glick":
		var fits:= []
		for n in 2:
			var fit:= Ev313.any_fitting(Fittings.FINE)
			if fit != "":
				fits.append(fit)
		context["fits"] = fits
	if id in ["dorothea", "joachim"]:
		context["dig_fit"] = Ev313.any_fitting(Fittings.RARE)



static func _dig_sites() -> Array:
	return Ruins.site_ids().filter(func(site): return Ruins.site_open(site) and Ruins.dug(site) < Ruins.count(site) and site != Ruins.party())



static func dig_plan(effect: Dictionary) -> String:
	var site:= Ruins.party()
	if String(effect.get("mode", "gift")) == "advance" and site != "" and Ruins.dug(site) < Ruins.count(site):
		return "advance"
	return "gift" if not _dig_sites().is_empty() else "fit"


static func rewards(effect: Dictionary, context: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	match effect.get("type", ""):
		"n444_dig":
			match dig_plan(effect):
				"advance":
					lines.append(L.t("n444.fx.dig_advance", { "site": Ruins.site_name(Ruins.party()) }))
				"gift":
					lines.append(L.t("n444.fx.dig_gift"))
				_:
					if String(context.get("dig_fit", "")) != "":
						lines.append(L.t("n444.fx.dig_fit", { "name": Fittings.fitting_name(context["dig_fit"]) }))
		"n444_pouch":
			for item in context.get("pouch_items", []):
				lines.append(L.t("n444.fx.pouch", { "name": Pouch.item_name(item), "grade": Grades.grade_name(Pouch.grade(item)) }))
		"n444_sober":
			lines.append(L.t("n444.fx.sober", { "name": short_name("siegbert", context.get("party", [])), "n": SOBER_DAMAGE }))
		"n444_duel":
			lines.append(L.t("n444.fx.duel", { "name": Events._merc_name(context["a"]) if context.get("a") != null else "", "m": DUEL_MERIT }))
			if String(context.get("nb_prize", "")) != "":
				lines.append(Events.item_gain_line(context["nb_prize"]))
			lines.append(L.t("n444.fx.duel_lose"))
	return lines


static func blocked(effect: Dictionary, context: Dictionary) -> String:
	match effect.get("type", ""):
		"n444_duel":
			if context.get("a") == null or (context["a"] as Merc).is_dead() or String(context.get("nb_foe", "")) == "":
				return L.t("n444.block.no_duel")
		"n444_pouch":
			if (context.get("pouch_items", []) as Array).is_empty():
				return L.t("event.block.sold")
	return ""



static func apply(effect: Dictionary, context: Dictionary, notes: PackedStringArray) -> bool:
	match effect.get("type", ""):
		"n444_dig":
			var plan:= dig_plan(effect)
			var site:= Ruins.party() if plan == "advance" else ""
			if plan == "gift":
				var sites:= _dig_sites()
				site = sites[randi() % sites.size()]
			if site != "":
				var dig:= Ruins.state()
				var layer:= Ruins.dug(site) + 1
				dig["dug"][site] = layer

				if site == Ruins.party() and layer >= Ruins.count(site):
					dig["party"] = ""
				Records.save_records()
				notes.append(L.t("n444.note.dig", { "name": Ruins.fragment_name(Ruins.fragment_id(site, layer)) }))
			elif String(context.get("dig_fit", "")) != "":
				Run.fittings.append(context["dig_fit"])
				notes.append(L.t("n444.note.fit", { "name": Fittings.fitting_name(context["dig_fit"]) }))
			return true
		"n444_pouch":
			for item in context.get("pouch_items", []):
				if Pouch.gain(item):
					notes.append(L.t("n444.note.pouch", { "name": Pouch.item_name(item) }))
			return true
		"n444_sober":
			state()["sober_act"] = Run.act
			notes.append(L.t("n444.note.sober", { "name": short_name("siegbert", context.get("party", [])) }))
			return true
		"n444_duel":
			var fighter = context.get("a")
			if fighter != null:
				var party: Array = context["party"]
				Run.duelist = party.find(fighter)
				var contract: Dictionary = Events.duel_contract(context["nb_foe"])
				contract["name"] = L.t("n444.fight.duel")
				contract["safe_duel"] = true
				contract["event_duel"] = { "round": 1, "gold": 0, "merit": DUEL_MERIT, "prize": context.get("nb_prize", ""), "half_hp": true }
				Run.contract = contract
				context["battle"] = true
				notes.append(L.t("event.note.duel", { "name": Events._merc_name(fighter) }))
			return true
	return false
