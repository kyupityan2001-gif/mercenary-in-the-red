extends Control







const TILE_SIZE:= Vector2(118, 104)
const TILE_COLUMNS:= 5

const DETAIL_IMAGE_BOX:= Vector2(130, 140)

const TAB_PICTURE_SIZE:= Vector2(480, 180)
const SELECTED_COLOR:= Color(1.0, 0.85, 0.3)
const SUB_COLOR:= Color(0.75, 0.8, 0.9)

const PLAIN_IMAGE:= "res://images/ui/merchant.png"
const PLAIN_SIZE:= Vector2(150, 150)

const RELIC_VEIL:= "codex.relic_veil"

const GROUP_KEYS:= {
	"開いた物": "codex.group.opened", "傭兵（味方）": "codex.group.mercs", "道": "codex.group.paths", "技": "codex.group.techniques",
	"教わる技": "codex.group.taught", "素質（良い）": "codex.group.good_traits", "素質（悪い）": "codex.group.bad_traits", "経歴": "codex.group.backgrounds",
	"二つ名": "codex.group.epithets", "名のある傭兵": "codex.group.notables", "噂": "codex.group.rumors", "依頼": "codex.group.jobs",
	"手ほどき": "codex.group.tips", "イベント": "codex.group.events", "名品": "codex.group.renowned", "塚の品": "codex.group.barrow",
	"遺物": "codex.group.relics", "仕込み": "codex.group.fittings", "売るだけの品": "codex.group.loot", "交易品": "codex.group.trade",
	"使い切りの品": "codex.group.consumables", "祟り": "codex.group.curses", "備品": "codex.group.supplies", "冠": "codex.group.crowns",
	"用語": "codex.group.terms", "災い": "codex.group.calamities",
}



static func group_name(group: String) -> String:
	return L.t(GROUP_KEYS[group]) if GROUP_KEYS.has(group) else group

const RARE_COLOR:= Color(1.0, 0.85, 0.3)

const TECH_CARD_RATIO:= 0.8
const TECH_FACE_SIZE:= 30

const TECH_DIM:= Color(1, 1, 1, 0.35)


const GRID_CARD_RATIO:= 0.9
const GRID_COLUMNS:= 3


const OPENED_ROW_HEIGHT:= 54
const OPENED_ICON:= 42
const NEW_COLOR:= Color(1.0, 0.55, 0.3)


var entries: Array[Dictionary] = []

var overlay:= false

var start_opened:= false

var list_scroll: ScrollContainer

var opened_list: VBoxContainer

var opened_unseen:= {}

var opened_tile_label: Label
var selected:= 0

var hover_sound: AudioStreamPlayer
var tile_group:= ButtonGroup.new()
var tiles: Array[Button] = []



static var build_in_steps: bool = not Settings.script_run
const STEP_BUDGET_USEC:= 24000

var filling:= false
var step_start:= 0
var _waiting_step:= false
signal _step_ready

var list_box: VBoxContainer

var jump_after_fill:= -1

static var _pictures:= {}
var detail_image: TextureRect

var detail_image_area: Control
var detail_name: Label

var detail_icons: HBoxContainer
var detail_summary: Label

var detail_tabs: TabBar
var detail_tab_scroll: ScrollContainer
var detail_picture: TextureRect

var detail_cards: HBoxContainer

var detail_groups: VBoxContainer

var detail_rows: VBoxContainer
var detail_body: Label

var detail_flavor: VBoxContainer
var detail_flavor_rule: ColorRect
var detail_flavor_text: Label
var detail_notes: Label

var shown_tabs: Array = []
var _filling_tabs:= false

static var last_tab:= ""

static var start_ref:= ""
static var back_scene:= ""


func _ready() -> void:

	if not overlay:
		Music.play(self, "title")
		Records.load_records()
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	if build_in_steps:
		_fill_in_steps()
		return
	_collect_entries()
	_build_ui()
	_select_start()



func _fill_in_steps() -> void:
	filling = true
	_build_ui()
	step_start = Time.get_ticks_usec()
	await _breath(true)
	await _collect_entries()
	_select_start()
	await _fill_list()
	filling = false
	if selected < tiles.size():
		tiles[selected].button_pressed = true
	if jump_after_fill >= 0 and jump_after_fill < tiles.size():
		list_scroll.ensure_control_visible.call_deferred(tiles[jump_after_fill])
	jump_after_fill = -1




func _breath(now: bool = false) -> void:
	if not filling or (not now and Time.get_ticks_usec() - step_start < STEP_BUDGET_USEC):
		return
	_waiting_step = true
	_wait_frame = Engine.get_process_frames()
	set_process(true)
	await _step_ready
	step_start = Time.get_ticks_usec()


var _wait_frame:= 0


func _process(_delta: float) -> void:
	if not _waiting_step:
		set_process(false)
	elif Engine.get_process_frames() > _wait_frame:
		_waiting_step = false
		_step_ready.emit()



static func picture_of(path: String) -> Resource:
	if not _pictures.has(path):
		_pictures[path] = load(path)
	return _pictures[path]



static func forget_pictures() -> void:
	_pictures.clear()



func _select_start() -> void:

	select(0 if start_opened or Records.unseen_opened() > 0 else mini(1, entries.size() - 1))

	if start_ref != "" and not overlay:
		var wanted:= start_ref
		start_ref = ""
		for i in entries.size():
			if entries[i].get("ref", "") == wanted or (wanted.begins_with("group:") and entries[i].get("group", "") == wanted.trim_prefix("group:")):
				jump_to(i)
				break



static func open_overlay(host: Node) -> Control:
	var layer:= CanvasLayer.new()
	layer.name = "CodexOverlay"
	layer.layer = 50
	host.add_child(layer)
	var codex = load(UI.CODEX_SCENE).instantiate()
	codex.overlay = true
	codex.start_opened = true
	layer.add_child(codex)
	return codex



func _collect_entries() -> void:

	entries.append({
		"group": "開いた物", "name": L.t("codex.opened_list"), "tier": 0, "max_hp": 0, "opened": true,
		"image": "res://images/ui/medal.png" if ResourceLoader.exists("res://images/ui/medal.png") else PLAIN_IMAGE,
		"size": PLAIN_SIZE, "pattern": [], "known": true, "summary": "",
	})
	var merc_entries:= []
	for type_id in MercTypes.TYPES:
		await _breath()
		var entry: Dictionary = MercTypes.TYPES[type_id].duplicate()

		entry["name"] = MercTypes.job_name(type_id)
		entry["summary"] = MercTypes.job_summary(type_id)
		if entry.has("flavor"):
			entry["flavor"] = MercTypes.job_flavor(type_id)
		entry["group"] = "傭兵（味方）"
		entry["pattern"] = []
		entry["ref"] = "job:" + type_id
		entry["job_id"] = type_id

		entry["done"] = type_id in Records.data["codex"]["jobs"]
		entry["known"] = Records.ally_known("jobs", type_id)

		entry["lock"] = Records.line_lock_text(MercTypes.line_of(type_id))
		merc_entries.append(entry)
	entries.append_array(_by_class(merc_entries))
	await _breath()


	var lines_seen: Array = []
	for any_path in Paths.PATHS:
		if not lines_seen.has(Paths.PATHS[any_path]["line"]):
			lines_seen.append(Paths.PATHS[any_path]["line"])
	for line in lines_seen:
		var line_paths: Array = Paths.for_line(line)
		var model: Dictionary = MercTypes.TYPES[Paths.PATHS[line_paths[0]]["jobs"][0]]
		var path_names: PackedStringArray = []
		for one_path in line_paths:
			path_names.append(Paths.path_name(one_path))
		entries.append({
			"group": "道", "name": L.t("codex.line_entry", { "line": MercTypes.line_name(line) }), "tier": 0, "max_hp": 0,
			"image": model["image"], "size": model["size"], "pattern": [], "line": line,
			"summary": L.t("codex.line_paths", { "paths": L.t("remake.sep").join(path_names) }),
			"known": line_paths.any(func(one): return Records.ally_known("paths", one)), "lock": Records.line_lock_text(line),
		})
		for path_id in line_paths:
			var path: Dictionary = Paths.PATHS[path_id]
			var top: Dictionary = MercTypes.TYPES[path["jobs"][2]]
			entries.append({
				"group": "道", "name": Paths.path_name(path_id), "tier": 0, "max_hp": 0,
				"image": top["image"], "size": top["size"], "pattern": [],
				"summary": L.t("codex.path_summary", { "line": MercTypes.line_name(path["line"]), "text": Paths.path_text(path_id) }), "path": path_id, "ref": "path:" + path_id,
				"known": Records.ally_known("paths", path_id), "lock": Records.line_lock_text(path["line"]),
			})
	await _breath()



	var tech_order: Array = []
	for line in lines_seen:
		for path_id in Paths.for_line(line):
			for one_tech in Techniques.TECHNIQUES:
				if Techniques.TECHNIQUES[one_tech]["path"] == path_id and not Techniques.TECHNIQUES[one_tech].get("retired", false):
					tech_order.append(one_tech)
	for one_tech in Techniques.TECHNIQUES:
		if not tech_order.has(one_tech) and not Techniques.TECHNIQUES[one_tech].get("retired", false):
			tech_order.append(one_tech)
	for technique_id in tech_order:
		await _breath()
		var info: Dictionary = Techniques.TECHNIQUES[technique_id]
		var model: Dictionary = MercTypes.TYPES[Paths.PATHS[info["path"]]["jobs"][0]]
		var art:= CardView.art_path(picture_of(Techniques.card_path(technique_id, Techniques.FIRST_TIER)) as CardData)
		entries.append({
			"group": "技", "name": Techniques.technique_name(technique_id), "tier": 0, "max_hp": 0,
			"image": art if art != "" else model["image"], "face": model["image"], "size": model["size"], "pattern": [],
			"summary": L.t("codex.technique_summary", { "path": Paths.path_name(info["path"]), "text": Techniques.technique_summary(technique_id) }), "technique": technique_id,

			"done": technique_id in Records.data["codex"]["techniques"],
			"known": Records.ally_known("techniques", technique_id), "lock": Records.line_lock_text(info["line"]),
		})
	await _breath()

	entries.append_array(Lessons.codex_entries())
	await _breath()

	for trait_id in Traits.TRAITS:
		await _breath()
		var info: Dictionary = Traits.TRAITS[trait_id]
		entries.append({
			"group": "素質（良い）" if info["good"] else "素質（悪い）", "name": Traits.trait_name(trait_id), "tier": 0, "max_hp": 0,
			"image": PLAIN_IMAGE, "size": PLAIN_SIZE, "pattern": [], "summary": L.t("codex.trait_summary"),
			"known": Records.ally_known("traits", trait_id),
			"plain": L.t("codex.trait_plain", { "text": Traits.trait_text(trait_id), "cost": L.t("codex.trait_cost_good") if info["good"] else "−15%" }),
		})
	for background_id in Backgrounds.BACKGROUNDS:
		await _breath()
		var info: Dictionary = Backgrounds.BACKGROUNDS[background_id]
		var card_image: String = "res://images/cards/%s.png" % info["card"]
		entries.append({
			"group": "経歴", "name": Backgrounds.background_name(background_id), "tier": 0, "max_hp": 0,
			"image": card_image if info["card"] != "" and ResourceLoader.exists(card_image) else PLAIN_IMAGE, "size": PLAIN_SIZE,
			"pattern": [], "summary": L.t("codex.background_summary"),
			"known": Records.ally_known("backgrounds", background_id),
			"plain": Backgrounds.describe(background_id).replace(L.t("codex.sentence_end"), L.t("codex.sentence_break")),

			"tabs": [{ "title": L.t("codex.tab.about"), "text": Backgrounds.background_text(background_id),
				"card_groups": [{ "title": L.t("codex.tab.starting_card"), "cards": [{ "path": Backgrounds.card_path(background_id), "tier": 1 }] }] if info["card"] != "" else [] }],
		})
	await _breath()

	for epithet_id in Epithets.EPITHETS:
		var info: Dictionary = Epithets.EPITHETS[epithet_id]
		entries.append({
			"group": "二つ名", "name": Epithets.epithet_name(epithet_id), "tier": 0, "max_hp": 0, "image": PLAIN_IMAGE, "size": PLAIN_SIZE,
			"pattern": [], "known": epithet_id in Records.data["codex"]["epithets"], "summary": L.t("codex.epithet_summary"),
			"plain": L.t("codex.epithet_plain", { "how": Epithets.epithet_how(epithet_id), "fame": Records.FAME_POINTS["named"] }),
		})
	await _breath()

	entries.append_array(Notables.codex_entries())

	entries.append_array(Rumors.codex_entries())
	await _breath()

	var bounty_count: int = int(Records.data.get("bounties", 0))
	var bounty_names: Array = Records.data.get("bounty_names", [])
	var bounty_text:= L.t("codex.bounty_rule", { "map1": Bounties.REWARDS[0], "map2": Bounties.REWARDS[1], "map3": Bounties.REWARDS[2] })
	var bounty_list:= L.t("codex.bounties_list", { "list": ("\n".join(bounty_names.map(func(one): return L.t("codex.bullet") + str(one))) if not bounty_names.is_empty() else L.t("codex.none_yet")) })
	entries.append({
		"group": "依頼", "name": L.t("codex.bounty_name"), "tier": 0, "max_hp": 0,
		"image": "%s%s.png" % [Icons.DIR, Bounties.ICON], "size": PLAIN_SIZE, "pattern": [],
		"known": bounty_count > 0, "summary": L.t("codex.bounties_count", { "count": bounty_count }),
		"plain": "%s\n\n%s" % [bounty_text, bounty_list],
		"tabs": [{ "title": L.t("codex.tab.bounties"), "text": L.t("codex.bounties_text", { "count": bounty_count, "list": bounty_list }) }, { "title": L.t("codex.tab.rules"), "text": bounty_text }],
	})

	var quest_counts: Dictionary = Records.data.get("quests", {})
	var quest_lines: PackedStringArray = []
	var quest_total:= 0
	for kind in Quests.KINDS:
		var pair: Array = quest_counts.get(kind, [0, 0])
		quest_total += int(pair[0])
		quest_lines.append(L.t("codex.quest_line", { "dirty": L.t("codex.dirty_prefix") if Quests.is_dirty(kind) else "", "kind": Quests.kind_name(kind), "taken": int(pair[0]), "done": int(pair[1]) }))
	quest_lines.append("")
	quest_lines.append(L.t("codex.duel_best", { "best": int(Records.data.get("duel_best", 0)), "need": Quests.duel_wins_needed() }))
	var quest_rules: PackedStringArray = []
	for kind in Quests.KINDS:
		quest_rules.append("%s: %s" % [Quests.kind_name(kind), Quests.rule_text(kind)])
	entries.append({
		"group": "依頼", "name": L.t("codex.quest_name"), "tier": 0, "max_hp": 0,
		"image": "%s%s.png" % [Icons.DIR, Quests.ICONS[Quests.COURIER]], "size": PLAIN_SIZE, "pattern": [],
		"known": quest_total > 0, "summary": L.t("codex.quests_count", { "count": quest_total }),
		"plain": "\n".join(quest_lines),
		"tabs": [{ "title": L.t("codex.tab.counts"), "text": "\n".join(quest_lines) }, { "title": L.t("codex.tab.rules"), "text": Glossary.text_of("依頼") + "\n\n" + "\n".join(quest_rules) }],
	})
	await _breath()

	entries.append_array(Guide.codex_entries())
	for faction in EnemyTypes.FACTION_NAMES:

		if (faction in EnemyTypes.TRUE_FACTIONS and not Records.serpent_open()) or faction in EnemyTypes.UNLISTED_FACTIONS:
			continue

		if faction == "serpent" and not Records.serpent_met():
			continue

		if faction in EnemyTypes.HIDDEN_FACTIONS and not EnemyTypes.TYPES.keys().any(func(one): return EnemyTypes.TYPES[one]["faction"] == faction and Records.knows_enemy(one)):
			continue
		var members:= []
		for type_id in EnemyTypes.TYPES:
			await _breath()
			var type: Dictionary = EnemyTypes.TYPES[type_id]
			if type["faction"] != faction or type.get("campaign", false):
				continue
			var entry:= type.duplicate()
			entry["name"] = L.t(type["name"])
			entry["group"] = EnemyTypes.faction_name(faction)

			entry["known"] = Records.knows_enemy(type_id)
			entry["enemy_id"] = type_id

			entry["max_hp"] = EnemyTypes.shown_hp(type_id)
			entry["armor"] = EnemyTypes.shown_armor(type_id)

			entry["pattern"] = EnemyTypes.guarded_pattern(type_id, type["pattern"])

			var boss_fights:= Calamities.appears_in(type_id)
			var tiers: Array = [type["tier"], type["tier"] + 1].filter(func(tier): return tier >= 1 and tier <= 5) if type["tier"] > 0 else []

			if faction == EnemyTypes.EMPIRE:
				entry["summary"] = L.t("empire.codex_appears")
				entry["veil"] = L.t("empire.codex_veil")
			elif faction in EnemyTypes.TRUE_FACTIONS:
				entry["summary"] = L.t("codex.appears_true")
			elif not boss_fights.is_empty():
				entry["summary"] = L.t("codex.appears_boss", { "list": L.t("codex.sep.list").join(boss_fights) })
			elif tiers.is_empty():
				entry["summary"] = L.t("codex.appears_none")
			else:

				var places: PackedStringArray = []
				for tier in tiers:
					places.append([L.t("codex.place.map1_early"), L.t("codex.place.map1_late"), L.t("codex.place.map2_early"), L.t("codex.place.map2_late"), L.t("codex.place.map3")][tier - 1])
				entry["summary"] = L.t("codex.appears_places", { "list": L.t("codex.sep.list").join(places) })
			var met: Array = Records.enemy_stats(type_id)
			entry["summary"] += L.t("codex.met_killed", { "met": met[0], "killed": met[1] })

			if FactionSpoils.line_of(faction) != "" and faction not in EnemyTypes.TRUE_FACTIONS:
				entry["summary"] += L.t("codex.spoils_prefix") + FactionSpoils.line_of(faction)
			members.append(entry)
		if faction == EnemyTypes.HUMAN:
			members = _by_class(members)
		entries.append_array(members)
	await _breath()

	for event_id in Events.EVENTS:
		await _breath()
		var event: Dictionary = Events.EVENTS[event_id]
		var times: int = Records.data["codex"]["events"].get(event_id, 0)

		if times <= 0 and Ev313.retired(event_id):
			continue
		var event_picture:= Events.picture_path(event_id)
		var choice_names: PackedStringArray = []
		for choice in event["choices"]:

			if choice.has("hide_unless"):
				continue

			var holes:= RegEx.create_from_string("\\{[a-z0-9]+\\}")
			choice_names.append(L.t("codex.bullet") + holes.sub(L.t(choice["name"]), "…", true))
		entries.append({

			"group": "イベント", "name": L.t(event["name"]), "rare": event.get("jackpot", false) or event.get("shrine", false), "tier": 0, "max_hp": 0,
			"image": event_picture if event_picture != "" else PLAIN_IMAGE, "size": Vector2(300, 113) if event_picture != "" else PLAIN_SIZE,
			"pattern": [], "known": times > 0, "summary": L.t("codex.event_times", { "count": times }),
			"plain": L.t("codex.event_plain", { "text": L.t(event["text"]), "choices": "\n".join(choice_names) }),

			"tabs": [{ "title": L.t("codex.tab.picture"), "text": L.t(event["text"]), "picture": event_picture },
				{ "title": L.t("codex.tab.choices"), "text": L.t("codex.event_choices", { "choices": "\n".join(choice_names) }) }],
		})
	await _breath()

	for item_id in Equipment.ITEMS:
		await _breath()
		var item: Dictionary = Equipment.ITEMS[item_id]

		if item["quality"] != Equipment.RELIC or item.get("unique", false) or Equipment.is_barrow(item_id):
			continue
		entries.append({
			"group": "名品", "name": L.t(item["name"]), "tier": 0, "max_hp": 0, "image": Equipment.icon(item_id).resource_path, "grade": Grades.of_item(item_id), "ref": "relic:" + item_id,
			"size": PLAIN_SIZE, "pattern": [], "known": item_id in Records.data["codex"]["relics"],
			"summary": L.t("codex.renowned_kind", { "kind": (Equipment.kind_name(item.get("kind", ""), L.t("codex.armor")) if item["slot"] != Equipment.ARMOR else L.t("codex.armor")) }),
			"plain": "\n".join(Equipment.effects(item_id)) + (L.t("codex.flavor_part", { "flavor": Equipment.flavor(item_id) }) if Equipment.flavor(item_id) != "" else ""),
			"tabs": _effect_tabs("\n".join(Equipment.effects(item_id)), Equipment.flavor(item_id)),
		})
	await _breath()

	for item_id in Equipment.barrow_items():
		var item: Dictionary = Equipment.ITEMS[item_id]
		entries.append({
			"group": Equipment.BARROW_GROUP, "name": L.t(item["name"]), "tier": 0, "max_hp": 0, "image": Equipment.icon(item_id).resource_path, "grade": Grades.of_item(item_id),
			"size": PLAIN_SIZE, "pattern": [], "known": item_id in Records.data["codex"].get("barrow", []),

			"summary": L.t("codex.barrow_summary", { "grade": Grades.grade_name(Grades.of_item(item_id)), "kind": Equipment.kind_name(item.get("kind", ""), L.t("codex.armor")) if item["slot"] != Equipment.ARMOR else L.t("codex.armor"), "where": L.t("codex.barrow_rare") if Equipment.is_barrow_rare(item_id) else L.t("codex.barrow_common"), "price": Market.town_price(Market.GEAR, item_id) }),
			"plain": "\n".join(Equipment.effects(item_id)) + (L.t("codex.flavor_part", { "flavor": Equipment.flavor(item_id) }) if Equipment.flavor(item_id) != "" else ""),
			"tabs": _effect_tabs("\n".join(Equipment.effects(item_id)), Equipment.flavor(item_id)),
		})

	for supply_id in Supplies.of_rarity(Supplies.BARROW):
		entries.append({
			"group": Equipment.BARROW_GROUP, "name": Supplies.supply_name(supply_id), "tier": 0, "max_hp": 0, "ref": "supply:" + supply_id,
			"image": "%s%s.png" % [Icons.DIR, supply_id], "size": PLAIN_SIZE, "pattern": [], "grade": Grades.of_supply(supply_id),
			"known": supply_id in Records.data["codex"].get("supplies", []),
			"summary": L.t("codex.barrow_supply", { "grade": Supplies.grade_label(supply_id) }),
			"plain": Supplies.text_with_flavor(supply_id),
			"tabs": _effect_tabs(Supplies.text_of(supply_id), Supplies.flavor(supply_id)),
		})
	for fitting_id in Fittings.FITTINGS:
		if not Fittings.is_barrow(fitting_id):
			continue
		entries.append({
			"group": Equipment.BARROW_GROUP, "name": Fittings.fitting_name(fitting_id), "tier": 0, "max_hp": 0, "grade": Fittings.grade_of(fitting_id),
			"image": "%s%s.png" % [Icons.DIR, fitting_id], "size": PLAIN_SIZE, "pattern": [],
			"known": fitting_id in Records.data["codex"]["fittings"],
			"summary": L.t("codex.barrow_fitting", { "grade": Fittings.grade_name(fitting_id), "price": Fittings.sell_price(fitting_id) }),
			"plain": "%s\n%s" % [Fittings.fitting_text(fitting_id), Fittings.fit_text(fitting_id)],
		})
	await _breath()

	for relic_id in Supplies.OLD_RELICS:
		var gear: bool = Equipment.ITEMS.has(relic_id)
		entries.append({
			"group": "遺物", "name": Supplies.relic_name(relic_id), "tier": 0, "max_hp": 0, "grade": Grades.RELIC, "ref": "old:" + relic_id,
			"image": Equipment.icon(relic_id).resource_path if gear else "%s%s.png" % [Icons.DIR, relic_id], "size": PLAIN_SIZE, "pattern": [],
			"known": Records.knows_old_relic(relic_id), "veil": L.t(RELIC_VEIL),
			"summary": L.t("codex.relic_summary", { "kind": (L.t("codex.relic_gear") if gear else L.t("codex.relic_supply")) }),
			"plain": Relics.text_of(relic_id) + (L.t("codex.flavor_part", { "flavor": Relics.flavor_of(relic_id) }) if Relics.flavor_of(relic_id) != "" else ""),
			"tabs": _effect_tabs(Relics.text_of(relic_id), Relics.flavor_of(relic_id)),
		})
	await _breath()

	for fitting_id in Fittings.FITTINGS:

		if Fittings.is_barrow(fitting_id):
			continue
		entries.append({
			"group": "仕込み", "name": Fittings.fitting_name(fitting_id), "tier": 0, "max_hp": 0, "grade": Fittings.grade_of(fitting_id),
			"image": "%s%s.png" % [Icons.DIR, fitting_id], "size": PLAIN_SIZE, "pattern": [],
			"known": fitting_id in Records.data["codex"]["fittings"],
			"summary": L.t("codex.fitting_summary", { "grade": Fittings.grade_name(fitting_id), "price": Fittings.sell_price(fitting_id) }),


			"plain": L.t("codex.fitting_plain", { "text": Fittings.fitting_text(fitting_id), "fit": Fittings.fit_text(fitting_id), "droppers": L.t("codex.sep.list").join(Fittings.droppers(fitting_id)) if not Fittings.droppers(fitting_id).is_empty() else L.t("codex.deadly_foes"), "grade": Fittings.grade_from_text(fitting_id) }),
		})
	await _breath()

	for good_id in Goods.GOODS:

		if Goods.GOODS[good_id].get("retired", false):
			continue
		entries.append({
			"group": "売るだけの品", "name": Goods.good_name(good_id), "tier": 0, "max_hp": 0, "grade": Goods.grade_of(good_id),
			"image": "%s%s.png" % [Icons.DIR, good_id], "size": PLAIN_SIZE, "pattern": [],
			"known": good_id in Records.data["codex"]["fittings"],
			"summary": L.t("codex.loot_summary", { "grade": Goods.grade_name(good_id), "price": Goods.town_price(good_id) }),
			"plain": L.t("codex.loot_plain", { "text": Goods.text(good_id), "droppers": L.t("codex.sep.list").join(Goods.droppers(good_id)) if not Goods.droppers(good_id).is_empty() else L.t("codex.loot_northmen") }),
		})

	for trade_entry in Trade.codex_entries():
		entries.append({
			"group": "交易品", "name": trade_entry["name"], "tier": 0, "max_hp": 0, "grade": Grades.COMMON,
			"image": "%s%s.png" % [Icons.DIR, trade_entry["id"]], "size": PLAIN_SIZE, "pattern": [],
			"known": trade_entry["id"] in Records.data["codex"]["fittings"],
			"summary": trade_entry["summary"], "plain": trade_entry["plain"],
		})

	for item_entry in Consumables.codex_entries():
		entries.append({
			"group": "使い切りの品", "name": item_entry["name"], "tier": 0, "max_hp": 0, "grade": Grades.COMMON,
			"image": "%s%s.png" % [Icons.DIR, item_entry["id"]], "size": PLAIN_SIZE, "pattern": [],
			"known": item_entry["id"] in Records.data["codex"]["fittings"],
			"summary": item_entry["summary"], "plain": item_entry["plain"],
		})
	await _breath()

	for rarity in Supplies.RARITY_ORDER:

		var in_rarity: Array = Supplies.of_rarity(rarity)
		if rarity == Supplies.NORMAL:
			in_rarity = in_rarity.filter(func(id): return id in Supplies.PLAIN_IDS) + in_rarity.filter(func(id): return id not in Supplies.PLAIN_IDS)
		for supply_id in in_rarity:

			if not Supplies.listed(supply_id):
				continue
			entries.append({

				"group": "祟り" if Supplies.is_curse(supply_id) else "備品", "name": Supplies.supply_name(supply_id), "tier": 0, "max_hp": 0, "ref": "supply:" + supply_id,
				"image": "%s%s.png" % [Icons.DIR, supply_id] if ResourceLoader.exists("%s%s.png" % [Icons.DIR, supply_id]) else PLAIN_IMAGE,
				"size": PLAIN_SIZE, "pattern": [],
				"known": supply_id in Records.data["codex"].get("supplies", []) and Records.supply_open(supply_id),
				"lock": Records.supply_lock_text(supply_id),
				"summary": L.t("codex.supply_summary", { "grade": Supplies.grade_label(supply_id) }), "plain": Supplies.text_of(supply_id) + (L.t("codex.flavor_part", { "flavor": Supplies.flavor(supply_id) }) if Supplies.flavor(supply_id) != "" else ""),
				"grade": Grades.of_supply(supply_id),
				"tabs": _effect_tabs(Supplies.text_of(supply_id), Supplies.flavor(supply_id)),
			})
	await _breath()

	for crown_id in Crowns.CROWNS:
		entries.append({
			"group": "冠", "name": Crowns.crown_name(crown_id), "tier": 0, "max_hp": 0, "ref": "crown:" + crown_id,
			"image": "%scrown_%s.png" % [Icons.DIR, crown_id], "size": PLAIN_SIZE, "pattern": [],
			"known": crown_id in Records.data["codex"]["crowns"] and Records.crown_open(crown_id),
			"lock": Records.crown_lock_text(crown_id),
			"summary": L.t("codex.crown_summary"),
			"plain": L.t(Crowns.CROWNS[crown_id]["text"]) + (L.t("codex.flavor_part", { "flavor": EnemyFlavor.crown_text(crown_id) }) if EnemyFlavor.crown_text(crown_id) != "" else ""),
		})
	await _breath()

	var glossary:= Glossary.all_terms()
	for word in glossary:
		entries.append({
			"group": "用語", "name": word, "tier": 0, "max_hp": 0, "image": PLAIN_IMAGE, "size": PLAIN_SIZE, "pattern": [],
			"known": true, "summary": L.t("codex.term_summary"), "plain": glossary[word],
		})


	if Records.origin_open("heretics"):
		var lullaby_word:= Glossary.shown_word("子守歌")
		var lullaby_found: Array = entries.filter(func(one): return one["group"] == "用語" and one["name"] == lullaby_word)
		var lullaby: Dictionary = lullaby_found[0] if not lullaby_found.is_empty() else {}
		if lullaby.is_empty():
			lullaby = { "group": "用語", "name": lullaby_word, "tier": 0, "max_hp": 0, "image": PLAIN_IMAGE, "size": PLAIN_SIZE, "pattern": [],
				"known": true, "summary": L.t("codex.term_summary"), "plain": L.t(Glossary.TERMS["子守歌"]) }
			entries.append(lullaby)
		lullaby["tabs"] = [{ "title": L.t("codex.tab.about"), "text": lullaby["plain"],
			"card_groups": [{ "title": L.t("codex.tab.singer_card"), "cards": [{ "path": Merc.BREATH_CARD, "tier": 1 }] }] }]
	await _breath()

	for calamity_id in Calamities.ready_ids():
		var calamity: Dictionary = Calamities.shown(calamity_id)
		var boss: Dictionary = EnemyTypes.TYPES[calamity["final"]["encounter"][calamity["final"]["leader"]]]
		var cleared: Array = Records.data["codex"]["calamities"].get(calamity_id, [0, 0])
		entries.append({
			"group": "災い", "name": calamity["name"], "tier": 0, "max_hp": 0, "image": boss["image"], "size": boss["size"],
			"pattern": [], "known": cleared[0] > 0,
			"summary": L.t("codex.calamity_summary", { "count": cleared[0], "best": cleared[1] }),
			"plain": L.t("codex.calamity_plain", { "edict": calamity["edict"], "omen": calamity.get("omen", ""), "van": calamity["van"]["name"], "mid": calamity["mid"]["name"], "final": calamity["final"]["name"] }),

			"tabs": [{ "title": L.t("codex.tab.story"), "text": "%s\n\n%s" % [calamity["edict"], calamity.get("omen", "")] },
				{ "title": L.t("codex.tab.bosses"), "text": _calamity_bosses(calamity) }],
		})



static func _effect_tabs(effect: String, flavor: String) -> Array:
	if flavor == "":
		return [{ "title": L.t("codex.tab.effect"), "text": effect }]
	return [{ "title": L.t("codex.tab.effect"), "text": effect }, { "title": L.t("codex.tab.text"), "text": L.t("codex.quote", { "text": flavor }) }]



static func _calamity_bosses(calamity: Dictionary) -> String:
	var lines: PackedStringArray = []
	for kind in Calamities.KINDS:
		var fight: Dictionary = calamity[kind]
		var minions: PackedStringArray = []
		for i in fight["encounter"].size():
			var type_name: String = EnemyTypes.type_name(fight["encounter"][i])
			if i != fight["leader"] and type_name not in minions and type_name != fight["name"]:
				minions.append(type_name)
		lines.append("%s: %s" % [Calamities.kind_name(kind), fight["name"]])
		if not minions.is_empty():
			lines.append(L.t("codex.minions", { "list": L.t("codex.sep.list").join(minions) }))
		lines.append("")
	return "\n".join(lines).strip_edges()



static func progress_text() -> String:
	var parts: PackedStringArray = []
	var counts:= Records.codex_counts()
	for key in counts:
		parts.append("%s %d/%d" % [L.shown(Records.CODEX_COUNT_KEYS.get(key, key)), counts[key][0], counts[key][1]])
	return L.t("codex.progress", { "percent": Records.codex_percent(), "parts": L.t("codex.sep.list").join(parts) })



func _by_class(members: Array) -> Array:

	var rows:= []
	var seen:= {}
	for entry in members:
		var row: int = seen.get(entry["tier"], 0)
		seen[entry["tier"]] = row + 1
		if row >= rows.size():
			rows.append([])
		rows[row].append(entry)
	var ordered:= []
	for row in rows:
		ordered.append_array(row)
	return ordered


func select(index: int) -> void:
	selected = index

	if index < tiles.size():
		tiles[index].button_pressed = true
	var entry:= entries[index]
	for child in detail_icons.get_children():
		detail_icons.remove_child(child)
		child.queue_free()

	if entry.get("opened", false):
		_select_opened(entry)
		return


	detail_image_area.visible = not (entry.has("rumor") or entry.get("group", "") == "イベント")
	detail_image.texture = picture_of(entry.get("face", entry["image"]))

	var known: bool = entry.get("known", true) or Records.data.get("unlock_all", false)
	detail_image.modulate = Color.WHITE if known else Color.BLACK
	detail_name.add_theme_color_override("font_color", Color.WHITE)
	if not known:
		detail_image_area.visible = true
		detail_icons.visible = false
		detail_name.text = L.t("codex.unknown")
		detail_summary.text = L.t("codex.unseen", { "group": group_name(entry["group"]) })

		if entry.get("veil", "") != "":
			detail_summary.text = "%s\n%s" % [group_name(entry["group"]), entry["veil"]]

		if entry.get("hint", "") != "":
			detail_summary.text = L.t("codex.unmet_notable", { "group": group_name(entry["group"]), "hint": entry["hint"] })

		if entry.get("lock", "") != "":
			detail_summary.text = L.t("codex.locked", { "group": group_name(entry["group"]), "how": entry["lock"] })
		_set_tabs([])
		return
	detail_name.text = _title(entry) + (L.t("codex.raised_mark") if entry.get("done", false) else "")

	if entry.has("grade"):
		detail_name.add_theme_color_override("font_color", Grades.color(entry["grade"]))
		detail_name.text += L.t("codex.grade_suffix", { "grade": Grades.grade_name(entry["grade"]) })
	if entry.get("rare", false):
		detail_name.add_theme_color_override("font_color", RARE_COLOR)

	if entry["max_hp"] > 0:
		if entry["tier"] > 0:
			detail_icons.add_child(UI.make_stars(entry["tier"], 20))
		detail_icons.add_child(Icons.number("hp", "HP", str(entry["max_hp"]), "", 22, 20))
		if entry.get("armor", 0) > 0:
			detail_icons.add_child(Icons.number("armor", L.t("codex.natural_armor"), str(entry["armor"]), "", 22, 20))
	detail_icons.visible = detail_icons.get_child_count() > 0
	if entry.has("technique"):

		var special_tech: bool = Paths.is_special(String(Techniques.TECHNIQUES.get(entry["technique"], {}).get("path", "")))
		detail_summary.text = L.t("codex.special.technique_detail" if special_tech else "codex.technique_detail", { "summary": entry["summary"] })
	elif entry.has("line"):
		detail_summary.text = L.t("codex.special.line_summary" if entry["line"] == MercTypes.SPECIAL_LINE else "codex.line_summary", { "line": MercTypes.line_name(entry["line"]) }) + "\n" + entry["summary"]
	elif entry.has("path"):
		detail_summary.text = L.t("codex.path_detail", { "group": group_name(entry["group"]), "line": MercTypes.line_name(Paths.PATHS[entry["path"]]["line"]) })

		if Paths.base_note(entry["path"]) != "":
			detail_summary.text += "　" + Paths.base_note(entry["path"])
	elif entry["max_hp"] > 0:
		var hp_text:= "HP %d" % entry["max_hp"]
		if entry.get("armor", 0) > 0:
			hp_text += L.t("codex.natural_armor_part", { "armor": entry["armor"] })
		detail_summary.text = L.t("codex.detail_line", { "group": group_name(entry["group"]), "text": hp_text })
	else:
		detail_summary.text = L.t("codex.detail_line", { "group": group_name(entry["group"]), "text": entry["summary"] })

	detail_summary.text = "\n".join(Array(detail_summary.text.split("　", false)))
	_set_tabs(_tabs_for(entry), entry.has("rumor"))

	if entry.has("job_id") and Records.job_note_unseen(entry["job_id"]):
		Records.mark_job_note_seen(entry["job_id"])
		var mark:= tiles[index].find_child("NewNoteMark", true, false) if index < tiles.size() else null
		if mark != null:
			mark.queue_free()



func _tabs_for(entry: Dictionary) -> Array:
	if entry.has("tabs"):
		return entry["tabs"]
	if entry.has("enemy_id"):
		return _enemy_tabs(entry)
	if entry.has("line"):
		return _line_tabs(entry)
	if entry.has("path"):
		return _path_tabs(entry)
	if entry.has("technique"):

		var cards:= []
		for form_tier in range(Techniques.FIRST_TIER, Techniques.LAST_TIER + 1):
			cards.append([Techniques.card_path(entry["technique"], form_tier), form_tier,
				form_tier == Techniques.LAST_TIER and not entry.get("done", false)])

		var tech_flavor: String = Techniques.technique_flavor(entry["technique"])
		return [{ "title": L.t("codex.tab.about"), "cards": cards, "text": "\n".join(Techniques.form_lines(entry["technique"])),
			"notes": (L.t("codex.tech_flavor", { "text": tech_flavor }) if tech_flavor != "" else "") + L.t("codex.tech_lost") }]
	if not entry.get("cards", {}).is_empty():
		return _merc_tabs(entry)
	if entry.has("plain"):
		return [{ "title": L.t("codex.tab.about"), "text": entry["plain"] }]
	return []



func _enemy_tabs(entry: Dictionary) -> Array:
	var type_id: String = entry["enemy_id"]
	var kills: int = Records.enemy_stats(type_id)[1]
	var steps: Array = EnemyFlavor.note_steps(type_id)

	var notes: PackedStringArray = []
	if EnemyFlavor.text(type_id) != "":
		notes.append(L.t("codex.quote", { "text": EnemyFlavor.text(type_id) }))
	for step in [2, 3]:
		var need: int = steps[step - 2]
		if kills >= need or Records.data.get("unlock_all", false):
			if EnemyFlavor.note_text(type_id, step) != "":
				notes.append(L.t("codex.quote", { "text": EnemyFlavor.note_text(type_id, step) }))
		else:
			notes.append(L.t("codex.note_locked", { "count": (need - kills) }))

	var slain:= Records.slain_by(type_id)
	var slain_text:= ""
	if slain["count"] > 0:
		slain_text = L.t("codex.killed_by_this", { "names": L.t("codex.sep.list").join(slain["names"]) })
		if slain["count"] > slain["names"].size():
			slain_text += L.t("codex.killed_more", { "count": (slain["count"] - slain["names"].size()) })

	var pattern: Array = entry["pattern"]
	var lines: PackedStringArray = []

	if EnemyTypes.TYPES.has(type_id) and not EnemyTypes.kinds_of(type_id).is_empty():
		lines.append(L.t("enemy.kind.codex", { "kinds": EnemyTypes.kinds_text(type_id) }))
	if entry.get("magic", false):
		lines.append(L.t("codex.magic_user"))

	var tricks:= BossTricks.codex_lines(type_id)
	if not tricks.is_empty():
		lines.append_array(tricks)
		lines.append("")

	var shown_traits: Dictionary = EnemyTypes.traits_of(type_id) if EnemyTypes.TYPES.has(type_id) else entry.get("traits", {})
	if not shown_traits.is_empty():
		lines.append_array(EnemyTypes.describe_traits(shown_traits))
		lines.append("")

	if EnemyTypes.keeps_blocking(entry.get("enemy_id", "")):
		lines.append(L.t("codex.braces"))
		lines.append("")

	if EnemyTypes.immovable_line(type_id) != "":
		lines.append("◆ " + EnemyTypes.immovable_line(type_id))

	if EnemyTypes.double_act_line(type_id) != "":
		lines.append("◆ " + EnemyTypes.double_act_line(type_id))
		lines.append("")
	if not pattern.is_empty():
		lines.append(L.t("codex.actions_head"))
		for i in pattern.size():
			var effects:= EnemyTypes.describe_action(pattern[i], -1, entry.get("reach", 1))
			lines.append("%d.  %s" % [i + 1, L.t("codex.sep.list").join(effects)])
	var status_notes: PackedStringArray = []
	for id in EnemyTypes.statuses_in_pattern(pattern):
		status_notes.append(L.t("codex.status_note", { "name": Status.display_name(id), "text": Status.text_for(id, true).replace("\n", "") }))

	var record: PackedStringArray = [entry["summary"]]
	var drop_names: Array = []
	for drop_id in Fittings.materials_of(type_id):

		if Fittings.drop_short(drop_id) not in drop_names:
			drop_names.append(Fittings.drop_short(drop_id))
	if not drop_names.is_empty():
		record.append(L.t("codex.drops", { "list": L.t("codex.sep.list").join(drop_names), "note": L.t("codex.drops_no_gear") if Contracts.can_carry(type_id) else "" }))

	if Fittings.materials_of(type_id).any(func(id): return Fittings.FITTINGS.has(id) and not Fittings.is_junk(id)):
		var drop_row: int = clampi(int(EnemyTypes.TYPES.get(type_id, {}).get("tier", 1)), 1, 5)
		record.append(L.t("codex.fitting_grades", { "odds": Fittings.grade_odds_text(drop_row), "elite": Fittings.grade_odds_text(Fittings.ELITE_ROW) }))
	record.append("")
	var next_need: int = steps[0] if kills < steps[0] else (steps[1] if kills < steps[1] else 0)
	record.append(L.t("codex.next_note", { "count": (next_need - kills) }) if next_need > 0 else L.t("codex.notes_all"))
	return [
		{ "title": L.t("codex.tab.notes"), "text": "\n\n".join(notes), "notes": slain_text },
		{ "title": L.t("codex.tab.actions"), "text": "\n".join(lines).strip_edges(), "notes": "\n".join(status_notes) },
		{ "title": L.t("codex.tab.record"), "text": "\n".join(record) },
	]



func _merc_tabs(entry: Dictionary) -> Array:


	var grid:= []
	var cards: Dictionary = entry.get("cards", {})
	for path in cards:
		grid.append({ "path": path, "tier": entry["tier"], "count": cards[path] })

	var about: String = entry.get("summary", "") + (L.t("codex.flavor_part", { "flavor": entry["flavor"] }) if entry.get("flavor", "") != "" else "")

	about += job_note_text(entry.get("job_id", ""))
	return [
		{ "title": L.t("codex.tab.about"), "text": about },
		{ "title": L.t("codex.tab.cards"), "card_groups": [{ "title": "", "cards": grid }] },
	]



static func job_note_text(type_id: String) -> String:
	if not MercFlavor.TEXTS.has(type_id):
		return ""
	var step:= Records.job_note_step(type_id)
	var battles:= Records.job_battles(type_id)
	var parts: PackedStringArray = []
	for one in [1, 2, 3]:
		if one <= step:
			parts.append(L.t("codex.quote", { "text": MercFlavor.text(type_id, one) }))
		elif one == 1:

			parts.append(L.t("codex.note_join"))
			break
		else:
			parts.append(L.t("codex.note_battles", { "count": (MercFlavor.STEPS[one - 2] - battles) }))
	return "\n\n" + "\n\n".join(parts)



func _path_tabs(entry: Dictionary) -> Array:
	if Paths.is_special(entry["path"]):
		return _special_path_tabs(entry)
	var path: Dictionary = Paths.PATHS[entry["path"]]
	var jobs: PackedStringArray = []
	for job_id in path["jobs"]:
		var job: Dictionary = MercTypes.TYPES[job_id]
		jobs.append(L.t("codex.job_line", { "name": MercTypes.job_name(job_id), "tier": job["tier"], "hp": job["max_hp"], "armor": job.get("armor", 0) }))
	var about:= L.t("codex.path_about", { "summary": entry["summary"], "jobs": "\n→ ".join(jobs) })

	if Remake.partner_line(entry["path"]) != "":
		about += "\n\n" + Remake.partner_line(entry["path"])

	if Paths.path_flavor(entry["path"]) != "":
		about += L.t("codex.flavor_part", { "flavor": Paths.path_flavor(entry["path"]) })


	var path_grid:= []
	var open_now: Array = Paths.open_cards(entry["path"])
	for card_id in Paths.ordered_cards(entry["path"]) + Paths.PATHS[entry["path"]]["cards"].filter(func(id): return id in Paths.ALWAYS_OPEN):
		if card_id not in open_now:
			path_grid.append({ "locked": true, "path_id": entry["path"] })
			continue
		path_grid.append({ "path": Paths.card_path(card_id), "tier": 1 })

	var role_rank:= func(one: Dictionary) -> int:
		if one.get("locked", false):
			return 9
		var card:= load(one["path"]) as CardData
		return ["start", "finish", "link"].find(card.role) if card != null and card.role in ["start", "finish", "link"] else 3
	var ranked: Array = []
	for index in path_grid.size():
		ranked.append([role_rank.call(path_grid[index]), index, path_grid[index]])
	ranked.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	path_grid = ranked.map(func(one): return one[2])

	var common_grid:= []
	for card_id in Paths.LINE_CARDS.get(path["line"], []):
		common_grid.append({ "path": Paths.card_path(card_id), "tier": 1 })

	var combo_grid:= []

	for card_id in (Remake.combos_of(entry["path"]) if Remake.combos_on else []):
		if ResourceLoader.exists(Paths.card_path(card_id)):
			combo_grid.append({ "path": Paths.card_path(card_id), "tier": 1 })

	var rare_grid:= []
	for card_id in Remake.rares_of(entry["path"]):
		if ResourceLoader.exists(Paths.card_path(card_id)):
			rare_grid.append({ "path": Paths.card_path(card_id), "tier": 1 })

	var tech_grid:= []
	for id in path["techniques"]:
		tech_grid.append({ "path": Techniques.card_path(id, Techniques.FIRST_TIER), "tier": Techniques.FIRST_TIER })
	var trait_rows: Array = [{ "icon": Perks.chip(path["trait"], 28, true), "name": Perks.perk_name(path["trait"]), "text": Perks.perk_text(path["trait"]) + (L.t("perk.tier_paren", { "line": Perks.tier_line(path["trait"]) }) if Perks.tiered(path["trait"]) else ""), "color": Color(1.0, 0.85, 0.3) }]
	var perk_rows: Array = []
	for id in path["perks"]:
		perk_rows.append({ "icon": Perks.chip(id, 28), "name": Perks.perk_name(id), "text": Perks.perk_text(id), "color": Color(1.0, 0.75, 0.95) })

	var top_job: Dictionary = MercTypes.TYPES[path["jobs"][2]]
	about += "\n" + L.t("codex.page.hardness", { "hp": top_job["max_hp"], "armor": top_job.get("armor", 0) })
	var innate: PackedStringArray = []
	if path["line"] == "ならず者":
		innate.append(L.t("path.innate.nimble"))
	if entry["path"] == "axe":
		innate.append(L.t("path.innate.splitter"))

	if entry["path"] == "rg_dagger":
		innate.append(L.t("path.innate.assassinate"))
	var base_grid:= []

	for base_id in Paths.base_ids(entry["path"]):
		if base_id != "" and ResourceLoader.exists(Paths.card_path(base_id)):
			base_grid.append({ "path": Paths.card_path(base_id), "tier": 1 })
	var page: Array = [{ "title": "", "text": about },
		{ "title": L.t("codex.page.path_perk"), "rows": trait_rows, "text": ("%s\n%s" % [L.t("codex.page.innate"), "\n".join(innate)]) if not innate.is_empty() else "" },
		{ "title": L.t("codex.page.base"), "cards": base_grid },
		{ "title": L.t("codex.page.cards"), "cards": path_grid.filter(func(one): return not Paths.is_base_card(entry["path"], String(one.get("path", "")).get_file().get_basename())) },
		{ "title": L.t("codex.page.techs"), "cards": tech_grid },
		{ "title": L.t("codex.page.secrets"), "cards": rare_grid },
		{ "title": L.t("codex.page.combos"), "cards": combo_grid },
		{ "title": L.t("codex.page.perks"), "rows": perk_rows }]
	return [{ "title": L.t("codex.tab.page"), "card_groups": page }]




func _special_path_tabs(entry: Dictionary) -> Array:
	var path_id: String = entry["path"]
	var path: Dictionary = Paths.PATHS[path_id]
	var jobs: PackedStringArray = []
	for job_id in path["base_jobs"] + path["jobs"]:
		var job: Dictionary = MercTypes.TYPES[job_id]
		jobs.append(L.t("codex.job_line", { "name": MercTypes.job_name(job_id), "tier": job["tier"], "hp": job["max_hp"], "armor": job.get("armor", 0) }))
	var about:= L.t("codex.special.path_about", { "summary": entry["summary"], "jobs": "\n→ ".join(jobs) })
	if Paths.path_flavor(path_id) != "":
		about += L.t("codex.flavor_part", { "flavor": Paths.path_flavor(path_id) })
	var grid_of:= func(ids: Array) -> Array:
		var grid:= []
		for id in ids:
			if ResourceLoader.exists(Paths.card_path(id)):
				grid.append({ "path": Paths.card_path(id), "tier": 1 })
		return grid
	var page: Array = [{ "title": "", "text": about }]
	if path_id == DragonEgg.PATH_ID:
		var kinds: PackedStringArray = []
		for kind in DragonEgg.KINDS:
			kinds.append("・%s　%s" % [L.t("egg.dragon_name." + kind), DragonEgg.trait_line(kind)])
		page.append({ "title": L.t("codex.special.dragon_rules"), "text": L.t("codex.special.dragon_note") + "\n" + "\n".join(kinds) })
		page.append({ "title": L.t("codex.special.dragon_base"), "cards": grid_of.call(DragonEgg.BASE_CARDS.keys() + DragonEgg.KIND_CARDS.values()) })
		page.append({ "title": L.t("codex.special.dragon_food"), "cards": grid_of.call(DragonEgg.FOOD_KINDS.map(func(kind): return DragonEgg.FOOD_CARDS[kind])) })
		page.append({ "title": L.t("codex.special.dragon_grow"), "cards": grid_of.call([DragonEgg.ROAR_CARD, DragonEgg.SKY_CARD] + DragonEgg.ULTIMATE_CARDS.values()) })
		return [{ "title": L.t("codex.tab.page"), "card_groups": page }]

	var own: Array = DeadBand.BASE_CARDS.keys().map(func(one): return String(one).get_file().get_basename())
	own.append_array(DeadBand.TIER_CARDS[1])
	page.append({ "title": L.t("codex.special.necro_rules"), "text": L.t("codex.special.necro_note") })
	page.append({ "title": L.t("codex.special.own_cards"), "cards": grid_of.call(own) })

	page.append({ "title": L.t("r487.codex.swapped"), "text": Paths.base_note(path_id), "cards": grid_of.call(Paths.base_ids(path_id)) })
	if path_id == DeadBand.BONE_PATH:
		page.append({ "title": L.t("r487.codex.knight"), "text": L.t("r487.codex.knight_note"), "cards": grid_of.call(DeadBand.KNIGHT_CARDS) })
	page.append({ "title": L.t("codex.page.cards"), "cards": grid_of.call(path["cards"]) })
	if path["trait"] != "":
		page.append({ "title": L.t("camp.path.gain_at3_line").strip_edges(), "rows": [{ "icon": Perks.chip(path["trait"], 28, true), "name": Perks.perk_name(path["trait"]), "text": Perks.perk_text(path["trait"]), "color": Color(1.0, 0.85, 0.3) }] })
	var tech_grid:= []
	for id in path["techniques"]:
		tech_grid.append({ "path": Techniques.card_path(id, Techniques.FIRST_TIER), "tier": Techniques.FIRST_TIER })
	page.append({ "title": L.t("codex.page.techs"), "cards": tech_grid })
	var perk_rows: Array = []
	for id in path["perks"]:
		perk_rows.append({ "icon": Perks.chip(id, 28), "name": Perks.perk_name(id), "text": Perks.perk_text(id), "color": Color(1.0, 0.75, 0.95) })
	page.append({ "title": L.t("codex.page.perks"), "rows": perk_rows })
	return [{ "title": L.t("codex.tab.page"), "card_groups": page }]



func _line_tabs(entry: Dictionary) -> Array:
	var line: String = entry["line"]

	if line == MercTypes.SPECIAL_LINE:
		var names: PackedStringArray = []
		for path_id in Paths.for_line(line):
			names.append("・" + Paths.path_name(path_id) + "　" + Paths.path_text(path_id))
		return [{ "title": L.t("codex.tab.page"), "card_groups": [{ "title": "", "text": L.t("codex.special.line_note") + "\n\n" + "\n".join(names) }] }]
	var common_grid:= []
	for card_id in Paths.LINE_CARDS.get(line, []):
		if ResourceLoader.exists(Paths.card_path(card_id)):
			common_grid.append({ "path": Paths.card_path(card_id), "tier": 1 })
	var rare_grid:= []
	for card_id in Remake.rares_of(line):
		if ResourceLoader.exists(Paths.card_path(card_id)):
			rare_grid.append({ "path": Paths.card_path(card_id), "tier": 1 })
	return [{ "title": L.t("codex.tab.page"), "card_groups": [
		{ "title": L.t("codex.page.line_common", { "line": MercTypes.line_name(line) }), "cards": common_grid },
		{ "title": L.t("codex.page.line_rares", { "line": MercTypes.line_name(line) }), "cards": rare_grid }] }]



func _set_tabs(tabs: Array, wordy: bool = false) -> void:
	shown_tabs = tabs
	detail_body.add_theme_font_size_override("font_size", UI.fs(16 if wordy else 18))
	_filling_tabs = true
	detail_tabs.clear_tabs()
	for tab in tabs:
		detail_tabs.add_tab(tab["title"])

	detail_tabs.visible = tabs.size() > 1
	var open:= 0
	for i in tabs.size():
		if tabs[i]["title"] == last_tab:
			open = i
	if not tabs.is_empty():
		detail_tabs.current_tab = open
	_filling_tabs = false
	_show_tab(open)


func _on_tab_changed(index: int) -> void:
	if _filling_tabs or index < 0 or index >= shown_tabs.size():
		return
	last_tab = shown_tabs[index]["title"]
	_show_tab(index)



func _show_tab(index: int) -> void:
	detail_tab_scroll.scroll_vertical = 0
	for child in detail_cards.get_children():
		detail_cards.remove_child(child)
		child.queue_free()
	detail_cards.visible = false
	for child in detail_groups.get_children():
		detail_groups.remove_child(child)
		child.queue_free()
	detail_groups.visible = false
	for child in detail_rows.get_children():
		detail_rows.remove_child(child)
		child.queue_free()
	detail_rows.visible = false
	for child in opened_list.get_children():
		opened_list.remove_child(child)
		child.queue_free()
	opened_list.visible = false
	if index < 0 or index >= shown_tabs.size():
		detail_picture.visible = false
		detail_body.text = ""
		detail_body.visible = true
		detail_flavor.visible = false
		detail_notes.text = ""
		detail_notes.visible = false
		return
	var tab: Dictionary = shown_tabs[index]
	detail_picture.visible = tab.get("picture", "") != ""
	if detail_picture.visible:
		detail_picture.texture = load(tab["picture"])

	for one in tab.get("cards", []):
		var face:= CardView.make_small(load(one[0]) as CardData, one[1], TECH_CARD_RATIO)
		face.name = "TechForm%d" % one[1]
		if one[2]:
			face.modulate = TECH_DIM
		detail_cards.add_child(face)
	detail_cards.visible = detail_cards.get_child_count() > 0
	_fill_card_groups(tab.get("card_groups", []))

	if not tab.get("rows", []).is_empty():
		detail_rows.add_child(UI.icon_rows(tab["rows"], 0.0, 16, 30))
	detail_rows.visible = detail_rows.get_child_count() > 0
	var parts:= UI.split_flavor(tab.get("text", ""))

	var whole: bool = UI.all_flavor(tab.get("text", ""))
	if whole:
		parts = [tab.get("text", ""), PackedStringArray()]
		UI.style_flavor(detail_body)
	else:
		detail_body.remove_theme_font_override("font")
		detail_body.remove_theme_color_override("font_color")
	detail_body.text = parts[0]
	detail_body.visible = detail_body.text != ""
	detail_notes.text = tab.get("notes", "")
	detail_notes.visible = detail_notes.text != ""
	var flavor_lines: PackedStringArray = parts[1]
	detail_flavor_text.text = "\n".join(flavor_lines)
	detail_flavor.visible = not flavor_lines.is_empty()
	detail_flavor_rule.visible = detail_body.visible or detail_notes.visible

	if tab.has("opened_filter"):
		_fill_opened(tab["opened_filter"])





func _fill_card_groups(groups: Array) -> void:
	for group in groups:
		var cards: Array = group.get("cards", [])

		var group_text: String = group.get("text", "")
		var group_rows: Array = group.get("rows", [])
		if cards.is_empty() and group_text == "" and group_rows.is_empty():
			continue
		if String(group.get("title", "")) != "":
			var head:= UI.make_label(group["title"], 14 if group_text == "" and group_rows.is_empty() and not cards.is_empty() else 16)
			head.name = "GroupHead"
			head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			head.add_theme_color_override("font_color", SUB_COLOR)
			detail_groups.add_child(head)
		if not group_rows.is_empty():
			detail_groups.add_child(UI.icon_rows(group_rows, 0.0, 16, 30))
		if group_text != "":
			var body:= UI.make_label(group_text, 16)
			body.name = "GroupText"
			body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			detail_groups.add_child(body)
		if cards.is_empty():
			continue
		var grid:= GridContainer.new()
		grid.name = "CardGrid"
		grid.columns = GRID_COLUMNS
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 8)
		detail_groups.add_child(grid)
		for one in cards:
			grid.add_child(_grid_card(one))
	detail_groups.visible = detail_groups.get_child_count() > 0



func _grid_card(one: Dictionary) -> Control:
	var column:= VBoxContainer.new()
	column.name = "GridCard"
	column.add_theme_constant_override("separation", 0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if one.has("count"):
		var count:= UI.make_label("×%d" % int(one["count"]), 14)
		count.name = "CardCount"
		count.add_theme_color_override("font_color", RARE_COLOR)
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(count)
	if one.get("locked", false):

		var camp_script: GDScript = load("res://scripts/camp.gd")
		var host: Control = self
		var locked_card: Control = camp_script.make_locked_path_card(String(one.get("path_id", "")),
			func(path_id: String): camp_script.open_locked_card_note(host, path_id), GRID_CARD_RATIO)
		locked_card.name = "LockedCard"
		column.add_child(locked_card)
		return column
	var card:= load(one["path"]) as CardData
	var tier: int = one.get("tier", 1)
	var small:= CardView.make_small(card, tier, GRID_CARD_RATIO)
	small.name = "GridCardFace"
	small.mouse_filter = Control.MOUSE_FILTER_STOP
	var origin_line: String = small.tooltip_text
	small.tooltip_text = L.t("codex.card_tip", { "name": card.shown_name(), "cost": card.cost_text(), "text": card.describe_for_tier(tier), "extra": "\n" + origin_line if origin_line != "" else "" })
	column.add_child(small)
	return column



func _title(entry: Dictionary) -> String:
	if entry["tier"] > 0:
		return "%s %s" % [entry["name"], "★".repeat(entry["tier"])]
	return entry["name"]


func _on_back_pressed() -> void:
	if overlay:
		Sfx.play("close")
		forget_pictures()
		var layer:= get_parent()
		if layer is CanvasLayer:
			layer.queue_free()
		else:
			queue_free()
		return

	var back_to:= back_scene if back_scene != "" else UI.TITLE_SCENE

	if back_scene == "":
		forget_pictures()
	back_scene = ""
	SceneSwap.go(get_tree(), back_to)





func _select_opened(entry: Dictionary) -> void:
	opened_unseen = {}
	for one in Records.opened_entries():
		if not one.get("seen", false):
			opened_unseen["%s:%s" % [one["kind"], one["id"]]] = true
	Records.mark_opened_seen()
	if opened_tile_label != null:
		opened_tile_label.text = entry["name"]
		opened_tile_label.remove_theme_color_override("font_color")
	detail_image_area.visible = true
	detail_image.texture = load(entry["image"])
	detail_image.modulate = Color.WHITE
	detail_name.add_theme_color_override("font_color", Color.WHITE)
	detail_name.text = L.t("codex.opened")
	detail_icons.visible = false
	var all: Array = Records.opened_entries()

	detail_summary.text = L.t("codex.opened_summary", { "count": all.size(), "new": L.t("codex.opened_new", { "count": opened_unseen.size() }) if not opened_unseen.is_empty() else "" })
	var tabs:= []
	for i in Records.OPENED_FILTERS.size():
		tabs.append({ "title": L.t(Records.OPENED_FILTERS[i][0]), "opened_filter": i })

	last_tab = L.t(Records.OPENED_FILTERS[0][0])
	_set_tabs(tabs)



func _fill_opened(filter: int) -> void:
	opened_list.visible = true
	detail_body.text = ""
	detail_body.visible = true
	detail_flavor.visible = false
	var shown:= 0
	var before_head:= false
	for one in Records.opened_entries():
		if not Records.opened_in_filter(one["kind"], filter):
			continue
		if one.get("before", false) and not before_head:
			before_head = true
			var head:= UI.make_label(L.t("codex.opened_before"), 15)
			head.name = "OpenedBeforeHead"
			head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			head.add_theme_color_override("font_color", SUB_COLOR)
			opened_list.add_child(head)
		opened_list.add_child(_opened_row(one))
		shown += 1
	if shown == 0:
		detail_body.text = L.t("codex.opened_none")



func _opened_row(one: Dictionary) -> Control:
	var row:= PanelContainer.new()
	row.name = "OpenedRow"
	row.custom_minimum_size.y = OPENED_ROW_HEIGHT
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.13, 0.17, 0.9)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 10
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	var unseen: bool = opened_unseen.has("%s:%s" % [one["kind"], one["id"]])
	if unseen:
		style.border_color = NEW_COLOR
		style.set_border_width_all(2)
	row.add_theme_stylebox_override("panel", style)
	var text_all: String = one.get("text", "")
	row.tooltip_text = "%s\n%s\n%s" % [one.get("head", ""), one.get("name", ""), text_all]
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line)
	var picture:= TextureRect.new()
	picture.texture = RunEnd.reveal_texture(one)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(OPENED_ICON, OPENED_ICON)
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(picture)
	var words:= VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", -2)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(words)
	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(top)
	var name_label:= UI.make_label(one.get("name", ""), 17)
	name_label.name = "OpenedName"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.add_theme_color_override("font_color", RunEnd.reveal_color(one))
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(name_label)
	if unseen:
		var badge:= UI.make_label(L.t("codex.new"), 13)
		badge.name = "NewMark"
		badge.add_theme_color_override("font_color", NEW_COLOR)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(badge)

	var cause:= UI.make_label(one.get("cause", ""), 13)
	cause.name = "OpenedCause"
	cause.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cause.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cause.clip_text = true
	cause.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	cause.add_theme_color_override("font_color", SUB_COLOR)
	cause.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(cause)
	var effect:= UI.make_label(text_all.split("\n")[0], 14)
	effect.name = "OpenedEffect"
	effect.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	effect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	effect.clip_text = true
	effect.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	effect.add_theme_color_override("font_color", Color(0.85, 0.86, 0.9))
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(effect)

	var target:= _opened_target(one)
	if target >= 0:
		row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		row.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				Sfx.play("tab")
				jump_to(target))
	return row



func _opened_target(one: Dictionary) -> int:
	var ref:= ""
	match one.get("kind", ""):
		"supply":
			ref = "supply:" + one["id"]
		"crown":
			ref = "crown:" + one["id"]
		"relic":
			ref = "relic:" + one["id"]
		"old_relics":
			ref = "old:" + Supplies.OLD_RELICS[0]
		"card":
			var card_id: String = String(one["id"]).get_file().get_basename()
			if Lessons.is_taught(card_id):
				ref = "taught:" + card_id
			for path_id in Paths.PATHS:
				if card_id in Paths.PATHS[path_id]["cards"]:
					ref = "path:" + path_id
		"line":
			var jobs: Array = MercTypes.LINES.get(one["id"], [])
			if not jobs.is_empty():
				ref = "job:" + jobs[0]
	if ref == "":
		return -1
	for i in entries.size():
		if entries[i].get("ref", "") == ref:
			return i
	return -1



func jump_to(index: int) -> void:
	select(index)

	if filling:
		jump_after_fill = index
	elif list_scroll != null:
		list_scroll.ensure_control_visible.call_deferred(tiles[index])




func _build_ui() -> void:
	theme = UI.make_theme()
	add_child(UI.make_background(Scenery.for_screen("codex")))

	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)


	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)


	var top:= HBoxContainer.new()
	root.add_child(top)

	var back_button:= UI.make_button(L.t("codex.close") if overlay else (L.t("base.back_to_base") if back_scene != "" else L.t("codex.to_title")), hover_sound)
	back_button.name = "CodexBack"
	back_button.custom_minimum_size.x = 160
	back_button.pressed.connect(_on_back_pressed)
	top.add_child(back_button)
	var heading:= UI.make_title(L.t("codex.title"), 30)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)



	var progress:= HFlowContainer.new()
	progress.name = "CodexProgress"
	progress.alignment = FlowContainer.ALIGNMENT_CENTER
	progress.add_theme_constant_override("h_separation", 18)
	progress.add_theme_constant_override("v_separation", 2)
	var percent:= UI.make_label(L.t("codex.progress_head", { "percent": Records.codex_percent() }), 15)
	percent.add_theme_color_override("font_color", SELECTED_COLOR)
	progress.add_child(percent)
	var counts:= Records.codex_counts()
	for key in counts:
		var part:= UI.make_label("%s %d/%d" % [L.shown(Records.CODEX_COUNT_KEYS.get(key, key)), counts[key][0], counts[key][1]], 15)
		part.add_theme_color_override("font_color", SUB_COLOR)
		progress.add_child(part)
	root.add_child(progress)

	var top_spacer:= HBoxContainer.new()
	top_spacer.custom_minimum_size.x = 160
	top_spacer.alignment = BoxContainer.ALIGNMENT_END
	top.add_child(top_spacer)
	top_spacer.add_child(Guide.help_button(self, "codex"))
	top_spacer.add_child(OptionsMenu.corner_room())

	var columns:= HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 20)
	root.add_child(columns)


	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.x = TILE_COLUMNS * (TILE_SIZE.x + 6) + 16
	columns.add_child(scroll)
	list_scroll = scroll
	list_box = VBoxContainer.new()
	list_box.add_theme_constant_override("separation", 6)
	scroll.add_child(list_box)

	if not filling:
		_fill_list()


	var panel:= PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style:= StyleBoxFlat.new()

	style.bg_color = Color(UI.PANEL_COLOR, 0.92)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	columns.add_child(panel)


	var detail:= VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 8)
	panel.add_child(detail)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	detail.add_child(head)

	var image_area:= CenterContainer.new()
	image_area.custom_minimum_size = DETAIL_IMAGE_BOX
	head.add_child(image_area)
	detail_image_area = image_area
	detail_image = TextureRect.new()
	detail_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	detail_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail_image.custom_minimum_size = DETAIL_IMAGE_BOX
	image_area.add_child(detail_image)

	var facts:= VBoxContainer.new()
	facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	facts.alignment = BoxContainer.ALIGNMENT_CENTER
	facts.add_theme_constant_override("separation", 6)
	head.add_child(facts)
	detail_name = UI.make_label("", 26)
	detail_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	detail_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	facts.add_child(detail_name)
	detail_icons = HBoxContainer.new()
	detail_icons.add_theme_constant_override("separation", 16)
	facts.add_child(detail_icons)
	detail_summary = UI.make_label("", 16)
	detail_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	detail_summary.add_theme_color_override("font_color", SUB_COLOR)
	detail_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	detail_summary.custom_minimum_size.x = 300
	facts.add_child(detail_summary)

	detail_tabs = TabBar.new()
	detail_tabs.name = "DetailTabs"
	detail_tabs.tab_alignment = TabBar.ALIGNMENT_LEFT
	detail_tabs.add_theme_font_size_override("font_size", UI.fs(17))
	detail_tabs.tab_changed.connect(_on_tab_changed)
	detail.add_child(detail_tabs)
	detail_tab_scroll = ScrollContainer.new()
	detail_tab_scroll.name = "DetailTabScroll"
	detail_tab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_tab_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(detail_tab_scroll)
	var page:= VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 10)
	detail_tab_scroll.add_child(page)

	detail_picture = TextureRect.new()
	detail_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	detail_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail_picture.custom_minimum_size = TAB_PICTURE_SIZE
	detail_picture.visible = false
	page.add_child(detail_picture)
	detail_cards = HBoxContainer.new()
	detail_cards.name = "DetailCards"
	detail_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	detail_cards.add_theme_constant_override("separation", 10)
	detail_cards.visible = false
	page.add_child(detail_cards)
	detail_groups = VBoxContainer.new()
	detail_groups.name = "DetailCardGroups"
	detail_groups.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_groups.add_theme_constant_override("separation", 8)
	detail_groups.visible = false
	page.add_child(detail_groups)
	detail_rows = VBoxContainer.new()
	detail_rows.name = "DetailRows"
	detail_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_rows.visible = false
	page.add_child(detail_rows)

	opened_list = VBoxContainer.new()
	opened_list.name = "OpenedList"
	opened_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opened_list.add_theme_constant_override("separation", 6)
	opened_list.visible = false
	page.add_child(opened_list)
	detail_body = UI.make_label("", 18)
	detail_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(detail_body)
	detail_notes = UI.make_label("", 15)
	detail_notes.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	detail_notes.add_theme_color_override("font_color", SUB_COLOR)
	detail_notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(detail_notes)
	detail_flavor = UI.make_flavor_box(PackedStringArray([L.t("codex.quote_empty")]), 16)
	detail_flavor.name = "DetailFlavor"
	detail_flavor_rule = detail_flavor.get_node("FlavorRule")
	detail_flavor_text = detail_flavor.get_node("FlavorText")
	detail_flavor.hide()
	page.add_child(detail_flavor)
	add_child(margin)



func _fill_list() -> void:
	var grid: GridContainer
	var group:= ""
	for i in entries.size():
		if entries[i]["group"] != group:
			group = entries[i]["group"]
			var group_label:= UI.make_label(group_name(group), 18)
			group_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			group_label.add_theme_color_override("font_color", SUB_COLOR)
			list_box.add_child(group_label)
			grid = GridContainer.new()
			grid.columns = TILE_COLUMNS
			grid.add_theme_constant_override("h_separation", 6)
			grid.add_theme_constant_override("v_separation", 6)
			list_box.add_child(grid)
		var tile:= _make_tile(entries[i], i)
		tiles.append(tile)
		grid.add_child(tile)
		await _breath()



func _make_tile(entry: Dictionary, index: int) -> Button:
	var tile:= UI.make_button("", hover_sound)
	tile.custom_minimum_size = TILE_SIZE
	tile.toggle_mode = true
	tile.button_group = tile_group
	tile.pressed.connect(select.bind(index))

	var selected_style:= StyleBoxFlat.new()
	selected_style.bg_color = Color(0.22, 0.22, 0.28)
	selected_style.border_color = SELECTED_COLOR
	selected_style.set_border_width_all(3)
	selected_style.set_corner_radius_all(4)
	for state in ["pressed", "hover_pressed"]:
		tile.add_theme_stylebox_override(state, selected_style)

	var column:= VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(column)
	var picture:= TextureRect.new()
	picture.texture = picture_of(entry["image"])
	var known: bool = entry.get("known", true) or Records.data.get("unlock_all", false)
	if not known:
		picture.modulate = Color.BLACK

	if entry.get("dim", false):
		picture.modulate = Color(0.35, 0.35, 0.4)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	picture.custom_minimum_size.y = Fittings.ICON_SIZE if entry.get("group", "") == "仕込み" else 44
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(picture)
	column.add_theme_constant_override("separation", 0)

	if entry.has("face"):
		var face:= TextureRect.new()
		face.name = "TechFace"
		face.texture = picture_of(entry["face"])
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.size = Vector2(TECH_FACE_SIZE, TECH_FACE_SIZE)
		face.position = Vector2(TILE_SIZE.x - TECH_FACE_SIZE - 6, 22)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.modulate = picture.modulate
		tile.add_child(face)

	var lock_long: bool = not known and String(entry.get("lock", "")).length() > 7
	var name_label:= UI.make_label(entry["name"] if known else (L.t("codex.locked_tile", { "how": entry["lock"] }) if entry.get("lock", "") != "" else L.t("codex.unknown")), 11 if lock_long else 14)

	if L.lang != L.SOURCE:
		name_label.custom_minimum_size.x = TILE_SIZE.x - 6
		UI.fit_text(name_label, 11 if lock_long else 14, 9)

	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.custom_minimum_size.x = TILE_SIZE.x - 8
	name_label.max_lines_visible = 2
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if tile.tooltip_text == "":
		tile.tooltip_text = name_label.text
	if entry.get("done", false):
		name_label.add_theme_color_override("font_color", SELECTED_COLOR)

	if known and entry.has("grade"):
		Grades.paint(name_label, entry["grade"])
	if known and entry.get("rare", false):
		name_label.add_theme_color_override("font_color", RARE_COLOR)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(name_label)

	if known and entry.has("job_id") and Records.job_note_unseen(entry["job_id"]):
		var mark:= UI.make_label(L.t("codex.new"), 11)
		mark.name = "NewNoteMark"
		mark.add_theme_color_override("font_color", NEW_COLOR)
		mark.add_theme_color_override("font_outline_color", Color.BLACK)
		mark.add_theme_constant_override("outline_size", 4)
		mark.position = Vector2(4, 1)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(mark)

	if entry.get("opened", false):
		opened_tile_label = name_label
		var unseen:= Records.unseen_opened()
		if unseen > 0:
			name_label.text = L.t("codex.new_count", { "count": unseen })
			name_label.add_theme_color_override("font_color", NEW_COLOR)
	return tile
