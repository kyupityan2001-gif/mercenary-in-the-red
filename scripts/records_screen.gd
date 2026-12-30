extends Control




const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)
const DIM_COLOR:= Color(0.5, 0.52, 0.58)

const CONQUEST_NARROW:= 188.0

var hover_sound: AudioStreamPlayer
var tabs: TabContainer

var detail: Control = null
var detail_index:= -1

const HISTORY_ROW_HEIGHT:= 56.0
const DetailPopup:= preload("res://scripts/detail_popup.gd")

static var back_scene:= ""

static var build_in_steps: bool = not Settings.script_run

var pending_pages:= {}
var built_frame:= 0


func _ready() -> void:
	Music.play(self, "title")
	Records.load_records()
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	_build_ui()





func stats_text() -> String:
	var data: Dictionary = Records.data
	var per_calamity: PackedStringArray = []
	for id in Calamities.CALAMITIES:
		per_calamity.append("%s %d" % [Calamities.calamity_name(id), data["calamity_clears"].get(id, 0)])
	var best: String = L.t("records_screen.none_yet") if data["best_difficulty"] < 0 else str(data["best_difficulty"])

	best += L.t("records_screen.fastest", { "time": (L.t("records_screen.none_yet") if int(data.get("best_time", -1)) < 0 else Tally.time_text(float(data["best_time"]))) })
	return L.t("records_screen.stats", { "runs": data["runs"], "clears": data["clears"], "best": best, "per_calamity": L.t("records_screen.sep.wide").join(per_calamity), "world": world_text() })



static func world_text() -> String:
	var names: PackedStringArray = []
	for faction in Records.open_factions():
		names.append(EnemyTypes.faction_name(faction))

	for step in range(Records.world() + 1, Records.WORLD_STEPS.size()):
		for faction in Records.WORLD_STEPS[step]["factions"]:
			names.append(L.t("records_screen.unknown"))
	var last:= Records.WORLD_STEPS.size() - 1
	var next:= L.t("records_screen.world_full") if Records.world() >= last else L.t("records_screen.world_next")
	return L.t("records_screen.world", { "world": Records.world(), "last": last, "factions": L.t("records_screen.sep.list").join(names), "next": next })



func run_title(summary: Dictionary) -> String:

	var result: String = L.t("records_screen.wiped_at", { "battle": summary["battle"] })
	if summary.get("place", "") != "":
		result = L.t("records_screen.wiped_place", { "place": summary["place"], "battle": summary["battle"] })

	if summary.get("abandoned", false):
		result = result.replace(L.t("records_screen.wiped_word"), L.t("records_screen.gave_up_word"))
	if summary["cleared"]:
		result = L.t("records_screen.cleared")

	if not summary.get("helps", []).is_empty():
		result += L.t("records_screen.with_aid")

	var time_word:= Tally.record_time_text(summary)
	if summary["cleared"] and summary.has("play_seconds") and int(summary["play_seconds"]) == Records.best_time_for(summary):
		time_word += L.t("records_screen.fastest_mark")
	return L.t("records_screen.run_title", { "origin": Origins.origin_name(summary["origin"], L.t("records_screen.unknown_short")), "calamity": Calamities.calamity_name(summary["calamity"], L.t("records_screen.unknown_short")), "level": summary["difficulty"], "result": result, "alive": summary["survivors"].size(), "dead": summary["fallen"].size(), "time": time_word })




func extra_lines(summary: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not summary.get("vows", []).is_empty():
		lines.append(L.t("records_screen.vows") + Vows.result_text(summary["vows"], summary.get("broken_vows", []), summary["cleared"]))
	if not summary.get("helps", []).is_empty():
		lines.append(L.t("records_screen.helps") + L.t("records_screen.sep.list").join(summary["helps"].filter(func(id): return Vows.HELPS.has(id)).map(func(id): return Vows.help_name(id))))

	if int(summary.get("fled", 0)) > 0 or int(summary.get("trade_profit", 0)) != 0 or int(summary.get("captured", 0)) > 0 or int(summary.get("spared", 0)) > 0:
		lines.append(L.t("records_screen.fled_trade", { "fled": int(summary.get("fled", 0)), "sign": L.t("records_screen.plus") if int(summary.get("trade_profit", 0)) >= 0 else "−", "amount": absi(int(summary.get("trade_profit", 0))) })

			+(L.t("records_screen.captured_spared", { "captured": int(summary.get("captured", 0)), "spared": int(summary.get("spared", 0)) }) if int(summary.get("captured", 0)) > 0 or int(summary.get("spared", 0)) > 0 else ""))

	if not summary.get("dirty", []).is_empty():
		lines.append(L.t("records_screen.dirty", { "list": L.t("records_screen.sep.list").join(summary["dirty"].map(func(one): return Quests.kind_name(str(one.get("kind", ""))))) }))

	if summary.get("omens", 0) > 0 or summary.get("omen_extra", 0) > 0:
		lines.append(L.t("records_screen.omens", { "have": summary.get("omens", 0), "need": Omens.NEED, "extra": L.t("records_screen.omens_extra", { "count": summary["omen_extra"] }) if summary.get("omen_extra", 0) > 0 else "" }))

	if not summary.get("supplies", []).is_empty():
		lines.append(L.t("records_screen.supplies", { "list": L.t("records_screen.sep.list").join(summary["supplies"].filter(func(id): return Supplies.SUPPLIES.has(id)).map(func(id): return Supplies.supply_name(id))) }))
	return lines



static func date_text(summary: Dictionary) -> String:
	var ended = summary.get("ended")
	if not ended is Dictionary or not ended.has("year"):
		return ""
	return L.t("records_screen.date", { "year": int(ended["year"]), "month": "%02d" % int(ended.get("month", 1)) if L.lang != L.SOURCE else str(int(ended.get("month", 1))),
		"day": "%02d" % int(ended.get("day", 1)) if L.lang != L.SOURCE else str(int(ended.get("day", 1))) })



static func people_counts(summary: Dictionary) -> Array:
	var view = summary.get("end_view")
	if view is Dictionary and view.has("survivors"):
		return [view["survivors"].size(), view.get("fallen", []).size()]
	var dead: int = summary.get("fallen", []).size()
	if summary.get("serpent") is Dictionary:
		dead += summary["serpent"].get("fallen", []).size()
	return [summary.get("survivors", []).size(), dead]




func row_detail(summary: Dictionary, full: bool = true) -> String:
	var parts: PackedStringArray = []

	var place:= String(summary.get("place", ""))
	if summary.get("place_at") is Dictionary and not summary["place_at"].is_empty():
		place = WorldMap.place_text_at(summary["place_at"])
	if summary.get("serpent") is Dictionary and String(summary["serpent"].get("place", "")) != "":
		place = summary["serpent"]["place"]
		if summary["serpent"].get("place_at") is Dictionary and not summary["serpent"]["place_at"].is_empty():
			place = WorldMap.place_text_at(summary["serpent"]["place_at"])
	parts.append(L.t("records_screen.row.where", { "place": place }) if place != "" else L.t("records_screen.row.battles", { "battle": summary.get("battle", 1) }))

	var time_word:= Tally.record_time_text(summary)
	if summary.get("cleared", false) and summary.has("play_seconds") and int(summary["play_seconds"]) == Records.best_time_for(summary):
		time_word += L.t("records_screen.fastest_mark")
	parts.append(time_word)
	if not full:
		return L.t("records_screen.row.sep").join(parts)
	var counts:= people_counts(summary)
	parts.append(L.t("records_screen.row.people", { "alive": counts[0], "dead": counts[1] }))
	if date_text(summary) != "":
		parts.append(date_text(summary))
	return L.t("records_screen.row.sep").join(parts)



func row_head(summary: Dictionary) -> String:
	var text:= L.t("records_screen.row.head", { "origin": Origins.origin_name(summary.get("origin", ""), L.t("records_screen.unknown_short")),
		"calamity": Calamities.calamity_name(summary.get("calamity", ""), L.t("records_screen.unknown_short")), "level": summary.get("difficulty", 0) })
	if summary.get("quick", false):
		text = L.t("quick.tag") + text
	if not summary.get("vows", []).is_empty():
		text += L.t("records_screen.row.vows", { "count": summary["vows"].size() })
	if not summary.get("helps", []).is_empty():
		text += L.t("records_screen.row.helps")
	return text



# 管理者モード：「デッキと装備」の団のデータを試せるよう、仮の団から作った記録を後ろに足す（保存しない・数えない）
static var _samples: Array = []


static func shown_history() -> Array:
	var list: Array = Records.all_history()
	return list + sample_records() if Admin.on else list


static func sample_records() -> Array:
	if not _samples.is_empty():
		return _samples
	var teams: Array = MockTeams.all().slice(0, 3)
	for i in teams.size():
		var team: Dictionary = teams[i]
		var mercs: Array = []
		var survivors: Array = []
		for member in team.get("members", []):
			var merc: Merc = BetData.merc_of(member)
			if merc == null:
				continue
			mercs.append(merc)
			survivors.append({ "name": merc.called(), "job": merc.job_name, "type_id": merc.type_id, "tier": merc.tier,
				"pack": SaveGame.pack_merc(merc), "survived": 20 + i * 3 })
		var kit: Dictionary = RunEnd.capture_kit(mercs)
		kit["pouch"] = []
		kit["supplies"] = Array(team.get("relics", [])).filter(func(one): return one is String)
		kit["origin"] = String(team.get("origin", ""))
		kit["difficulty"] = int(team.get("difficulty", 0))
		kit["team_name"] = String(team.get("name", ""))
		kit["owner"] = String(team.get("owner", ""))
		kit["line"] = String(team.get("hitokoto", ""))
		_samples.append({ "admin_sample": true, "origin": kit["origin"], "difficulty": kit["difficulty"], "calamity": "", "cleared": i == 0,
			"ended": { "year": 2026, "month": 12, "day": 15 - i }, "survivors": survivors, "fallen": [], "battle": 18 + i * 4, "place": "", "vows": [], "helps": [],
			"supplies": kit["supplies"].duplicate(), "gold": 300 + i * 120, "kit": kit,
			"team_name": String(team.get("name", "")) })
	return _samples



func open_detail(index: int) -> void:
	var history: Array = shown_history()
	if index < 0 or index >= history.size() or not history[index] is Dictionary:
		return
	close_detail(false)
	var summary: Dictionary = history[index]
	var view: Dictionary = RunEnd.view_of_record(summary).duplicate()
	if summary.get("admin_sample", false):
		view["kit"] = summary["kit"]
		view["title"] = L.t("records_screen.admin_sample", { "name": String(summary.get("team_name", "")) })
	view["extras"] = Array(extra_lines(summary))
	view["quick"] = bool(summary.get("quick", false))
	var date:= date_text(summary)
	var line:= L.t("records_screen.record_line", { "origin": Origins.origin_name(summary.get("origin", ""), L.t("records_screen.unknown_short")),
		"calamity": Calamities.calamity_name(summary.get("calamity", ""), L.t("records_screen.unknown_short")), "level": summary.get("difficulty", 0),
		"date": L.t("records_screen.record_date", { "date": date }) if date != "" else "" })
	detail = RunEnd.open_view(self, view, { "line": line, "position": L.t("records_screen.position", { "now": index + 1, "all": history.size() }),
		"on_back": close_detail, "on_newer": open_detail.bind(index - 1) if index > 0 else Callable(),
		"on_older": open_detail.bind(index + 1) if index + 1 < history.size() else Callable() })
	detail_index = index
	Sfx.play("open")



func close_detail(sound: bool = true) -> void:
	if detail != null and is_instance_valid(detail):
		detail.queue_free()
		if sound:
			Sfx.play("close")
	detail = null
	detail_index = -1



func _on_back_pressed() -> void:
	var back_to:= back_scene if back_scene != "" else UI.TITLE_SCENE
	back_scene = ""
	SceneSwap.go(get_tree(), back_to)



func show_roster(index: int) -> void:
	open_detail(index)



func _input(event: InputEvent) -> void:
	if detail == null or not is_instance_valid(detail) or DetailPopup.is_open(get_tree()):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		close_detail()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if DetailPopup.find_target(get_viewport(), (event as InputEventMouseButton).position) != null:
			return
		close_detail()
		get_viewport().set_input_as_handled()




func _build_ui() -> void:
	theme = UI.make_theme()
	add_child(UI.make_background(Scenery.for_screen("records")))

	var rank:= Renown.rank_id()
	if ResourceLoader.exists(Renown.backdrop_path(rank)):
		var backdrop:= TextureRect.new()
		backdrop.name = "RenownBackdrop"
		backdrop.texture = load(Renown.backdrop_path(rank))
		backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
		backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(backdrop)
	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)

	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	root.add_child(top)


	var back:= UI.make_button(L.t("records_screen.back_setup") if back_scene == UI.SETUP_SCENE else (L.t("base.back_to_base") if back_scene != "" else L.t("records_screen.back")), hover_sound)
	back.name = "RecordsBack"
	back.pressed.connect(_on_back_pressed)
	top.add_child(back)

	var heading:= UI.make_title(Renown.heading(rank), 30)
	heading.name = "RecordsHeading"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	heading.custom_minimum_size.x = 200
	heading.tooltip_text = heading.text
	heading.mouse_filter = Control.MOUSE_FILTER_STOP
	UI.fit_text(heading, 30, 20)
	heading.add_theme_color_override("font_color", Renown.color(rank).lightened(0.25))
	top.add_child(heading)


	var next:= UI.make_label(next_short(), 14)
	next.name = "RenownNext"
	next.tooltip_text = Renown.next_text()
	next.mouse_filter = Control.MOUSE_FILTER_STOP
	UI.fit_text(next, 14, 12)
	next.custom_minimum_size.x = 250
	next.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	next.add_theme_color_override("font_color", SUB_COLOR)
	top.add_child(next)

	if Dev.available():
		for entry in [[L.t("records_screen.dev_unlock"), Records.unlock_everything], [L.t("records_screen.dev_erase"), Records.erase_all]]:
			var dev_button:= UI.make_button(entry[0], hover_sound)
			dev_button.add_theme_font_size_override("font_size", UI.fs(14))
			dev_button.pressed.connect(entry[1])
			dev_button.pressed.connect(get_tree().reload_current_scene)
			top.add_child(dev_button)

	top.add_child(Guide.help_button(self, "records"))
	top.add_child(OptionsMenu.corner_room())


	tabs = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_theme_font_size_override("font_size", UI.fs(18))

	var frame:= StyleBoxFlat.new()
	frame.bg_color = Color(0.07, 0.07, 0.1, 0.86)
	frame.border_color = Renown.color(rank)
	frame.set_border_width_all(3 if Renown.rank_index() >= 3 else 2)
	frame.set_corner_radius_all(8)
	tabs.add_theme_stylebox_override("panel", frame)
	root.add_child(tabs)

	var all_pages:= pages()
	built_frame = Engine.get_process_frames()
	for i in all_pages.size():
		var page: Dictionary = all_pages[i]
		if build_in_steps:
			_add_tab(page["title"], null, "Page_" + String(page["id"]))
			pending_pages[i] = page["make"]
		else:
			_add_tab(page["title"], (page["make"] as Callable).call(), "Page_" + String(page["id"]))

	UI.wrap_wide_labels(tabs)
	tabs.current_tab = 0
	tabs.tab_changed.connect(_build_page)
	set_process(not pending_pages.is_empty())
	add_child(margin)



func _process(_delta: float) -> void:
	if pending_pages.is_empty():
		set_process(false)
		return

	if Engine.get_process_frames() <= built_frame:
		return

	_build_page(tabs.current_tab if pending_pages.has(tabs.current_tab) else pending_pages.keys().min())



func _build_page(index: int) -> void:
	if not pending_pages.has(index):
		return
	var make: Callable = pending_pages[index]
	pending_pages.erase(index)
	var pad:= tabs.get_tab_control(index)
	pad.add_child(make.call())
	UI.wrap_wide_labels(pad)




func pages() -> Array:
	return [
		{ "id": "history", "title": L.t("records_screen.tab.history"), "make": _make_history },
		{ "id": "chronicle", "title": L.t("renown.tab"), "make": _make_chronicle },
		{ "id": "summary", "title": L.t("records_screen.tab.summary"), "make": _make_summary },
		{ "id": "medals", "title": L.t("records_screen.tab.medals", { "have": Records.data["medals"].filter(func(id): return id in Records.medal_ids()).size(), "all": Records.medal_ids().size() }), "make": _make_medals },
		{ "id": "unlocks", "title": L.t("records_screen.tab.unlocks"), "make": _make_unlocks },
		{ "id": "conquest", "title": L.t("records_screen.tab.conquest"), "make": _make_conquest },

		{ "id": "frontier", "title": L.t("records_screen.tab.frontier"), "make": _make_frontier },


		{ "id": "met", "title": L.t("met.tab"), "make": _make_met },
	]



func _make_frontier() -> Control:
	var page:= FrontierMap.make_page()
	for child in page.get_children():
		if child is FrontierMap:
			(child as FrontierMap).set_tier(Renown.rank_index())
	return page




func _make_met() -> Control:
	var box:= VBoxContainer.new()
	box.name = "MetPeople"
	box.add_theme_constant_override("separation", 8)
	box.add_child(_make_heading(L.t("met.heading.foes")))
	var foes:= _met_flow("MetFoes")
	box.add_child(foes)
	for id in Notables.FOES:
		var info: Dictionary = Notables.FOES[id]
		var counts:= Records.foe_counts(id)
		var known: bool = counts["met"] > 0
		var lines: PackedStringArray = []
		if known:
			lines.append(L.t(info["about"]))
			lines.append(L.t(info["counts"], counts))
			if counts["spared"] > 0:
				lines.append(L.t(info["spared"]))
		else:
			lines.append(L.t(info["hint"]))
		foes.add_child(_met_cell("MetFoe_" + id, load(info["image"]), L.t(info["name"]) if known else L.t("met.unknown"), "\n".join(lines), known, true))
	box.add_child(_make_heading(L.t("met.heading.notables")))
	var named:= _met_flow("MetNotables")
	box.add_child(named)
	for id in Notables.NOTABLES:
		var info: Dictionary = Notables.NOTABLES[id]

		if info.get("needs", "") == "pair":
			continue
		var known:= Records.notable_known(id)
		var path:= Notables.image_path(id)

		var about: String = L.t(info["about"]) if known else L.t(info["hint"])
		var story:= NotableScenes.story_text(id) if known else ""
		named.add_child(_met_cell("MetNotable_" + id, load(path) if path != "" else null, Notables.full_name(id) if known else L.t("met.unknown"),
			about + ("\n" + story if story != "" else ""), known))

	box.add_child(_make_heading(L.t("n444.heard.heading", { "n": NotableScenes.heard().size(), "all": NotableScenes.TALKS.size() })))
	var talks:= VBoxContainer.new()
	talks.name = "MetTalks"
	talks.add_theme_constant_override("separation", 6)
	box.add_child(talks)
	if NotableScenes.heard().is_empty():
		var none:= UI.make_label(L.t("n444.heard.none"), 13)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		none.add_theme_color_override("font_color", DIM_COLOR)
		talks.add_child(none)
	for talk_id in NotableScenes.TALKS:
		if talk_id not in NotableScenes.heard():
			continue
		var talk:= UI.make_label("%s\n%s" % [L.t("n444.heard.title", { "title": NotableScenes.talk_title(talk_id) }), NotableScenes.talk_text(talk_id)], 13)
		talk.name = "MetTalk_" + talk_id
		talk.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		talk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		talk.custom_minimum_size.x = 900
		talk.add_theme_color_override("font_color", SUB_COLOR)
		talks.add_child(talk)
	return _make_scroll(box)


func _met_flow(node_name: String) -> HFlowContainer:
	var flow:= HFlowContainer.new()
	flow.name = node_name
	flow.add_theme_constant_override("h_separation", 12)
	flow.add_theme_constant_override("v_separation", 10)
	return flow




func _met_cell(node_name: String, picture: Texture2D, title: String, text: String, known: bool, big: bool = false) -> Control:
	var cell:= HBoxContainer.new()
	cell.name = node_name
	cell.custom_minimum_size = Vector2(600 if big else 380, 104 if big else 80)
	cell.add_theme_constant_override("separation", 8)
	var art:= TextureRect.new()
	art.texture = picture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = Vector2(88, 106) if big else Vector2(64, 76)
	if not known:
		art.modulate = Color(0, 0, 0, 0.55)
	cell.add_child(art)
	var texts:= VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 0)
	cell.add_child(texts)
	var name_label:= UI.make_label(title, 15)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.add_theme_color_override("font_color", GOLD_COLOR if known else DIM_COLOR)
	UI.fit_text(name_label, 15, 11)
	name_label.custom_minimum_size.x = 500 if big else 300
	texts.add_child(name_label)
	var line:= UI.make_label(text, 13)
	line.name = "MetText"
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.x = 500 if big else 300
	line.add_theme_color_override("font_color", SUB_COLOR)
	texts.add_child(line)
	return cell



func page_index(id: String) -> int:
	for i in tabs.get_child_count():
		if tabs.get_child(i).name == "Page_" + id:
			return i
	return -1






func _make_chronicle() -> Control:
	var box:= VBoxContainer.new()
	box.name = "Chronicle"
	box.add_theme_constant_override("separation", 10)
	var rank:= Renown.rank_id()

	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 18)
	box.add_child(head)
	var cover:= TextureRect.new()
	cover.name = "ChronicleCover"
	cover.texture = Renown.cover(rank)
	cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cover.custom_minimum_size = Vector2(150, 198)
	head.add_child(cover)
	var about:= VBoxContainer.new()
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.add_theme_constant_override("separation", 2)
	head.add_child(about)
	var title:= UI.make_title(Renown.heading(rank), 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_color_override("font_color", Renown.color(rank).lightened(0.2))
	about.add_child(title)


	var points:= _make_heading(L.t("records_screen.renown_points", { "fame": Records.fame(), "cap": Renown.CAP }))
	points.name = "RenownPoints"
	points.tooltip_text = L.t("renown.points", { "fame": Records.fame(), "cap": Renown.CAP, "next": Renown.next_text() })
	points.mouse_filter = Control.MOUSE_FILTER_PASS
	about.add_child(points)
	var fame_bar:= ProgressBar.new()
	fame_bar.custom_minimum_size = Vector2(0, 14)
	fame_bar.max_value = Renown.CAP
	fame_bar.value = mini(Records.fame(), Renown.CAP)
	fame_bar.show_percentage = false
	about.add_child(fame_bar)
	var ladder:= GridContainer.new()
	ladder.name = "RenownLadder"
	ladder.columns = 3
	ladder.add_theme_constant_override("h_separation", 14)
	ladder.add_theme_constant_override("v_separation", 0)
	about.add_child(ladder)
	for i in Renown.RANKS.size():
		var rank_info: Dictionary = Renown.RANKS[i]
		var reached:= Renown.rank_index() >= i
		var color:= (Renown.color(rank_info["id"]).lightened(0.2) if reached else DIM_COLOR)
		var adds: PackedStringArray = []
		for chapter in rank_info["adds"]:
			adds.append(L.t("renown.chapter.%s" % chapter))
		if Renown.secret(rank_info["id"]):
			adds = [L.t("renown.secret")]
		var cells:= [("● " if reached else "○ ") + str(int(rank_info["min"])), Renown.word(rank_info["id"]),
			L.t("renown.sep").join(adds) if not adds.is_empty() else L.t("records_screen.chapter.first")]
		for c in cells.size():
			var cell:= UI.make_label(cells[c], 14)
			cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if c == 0 else HORIZONTAL_ALIGNMENT_LEFT
			cell.add_theme_color_override("font_color", color if c < 2 else (SUB_COLOR if reached else DIM_COLOR))
			if c == 2:
				cell.tooltip_text = Renown.ladder_line(i)
				cell.mouse_filter = Control.MOUSE_FILTER_PASS
			ladder.add_child(cell)

	var locked: Array = []
	if Renown.has("gods"):
		box.add_child(_chronicle_head("gods"))
		box.add_child(_chronicle_text("\n".join(Renown.gods_lines()), 16, GOLD_COLOR))
	if Renown.has("best"):
		box.add_child(_chronicle_head("best"))
		var best:= Renown.best_runs(1)
		box.add_child(_chronicle_text(_best_text(best[0][0], best[0][1]) if not best.is_empty() else L.t("renown.empty"), 15, Color.WHITE))
	else:
		locked.append("best")
	if Renown.has("song"):
		box.add_child(_chronicle_head("song"))
		var sung:= Renown.best_runs(1)
		box.add_child(_chronicle_song(Renown.song(sung[0][1]) if not sung.is_empty() else PackedStringArray([L.t("renown.empty")])))
	else:
		locked.append("song")
	if Renown.has("myth"):
		box.add_child(_chronicle_head("myth"))
		for one in Renown.best_runs(Renown.MYTH_COUNT):
			box.add_child(_chronicle_text(L.t("renown.myth.run", { "n": Renown.run_number(one[0]), "origin": Origins.origin_name(String(one[1].get("origin", "")), ""), "bosses": Renown.bosses_text(one[1]) }), 15, GOLD_COLOR))
			box.add_child(_chronicle_song(Renown.song(one[1])))
	else:
		locked.append("myth")
	if Renown.has("named"):
		box.add_child(_chronicle_head("named"))
		box.add_child(_chronicle_named())
	else:
		locked.append("named")
	if Renown.has("journal"):
		box.add_child(_chronicle_head("journal"))
		var lines: PackedStringArray = []
		var list:= Renown.history()
		for i in list.size():
			lines.append(Renown.journal_line(i, list[i]))
		var journal:= _chronicle_text("\n".join(lines) if not lines.is_empty() else L.t("renown.empty"), 14, Color.WHITE)
		journal.name = "ChronicleJournal"
		box.add_child(journal)
	else:
		locked.append("journal")

	if not locked.is_empty():
		box.add_child(_chronicle_head("locked"))
		locked.sort_custom(func(a, b): return Renown.chapter_rank(a) < Renown.chapter_rank(b))
		for chapter in locked:
			box.add_child(_chronicle_locked(chapter))
	return _make_scroll(box)



func _best_text(index: int, summary: Dictionary) -> String:
	var date:= date_text(summary)
	return L.t("renown.best.text", { "n": Renown.run_number(index), "origin": Origins.origin_name(String(summary.get("origin", "")), L.t("records_screen.unknown_short")),
		"calamity": Calamities.calamity_name(String(summary.get("calamity", "")), L.t("records_screen.unknown_short")), "level": int(summary.get("difficulty", 0)),
		"team": Renown.team_text(summary), "deck": Renown.deck_text(summary), "bosses": Renown.bosses_text(summary), "date": date if date != "" else "—" })


func _chronicle_head(chapter: String) -> Label:
	var label:= UI.make_title(L.t("renown.chapter.%s" % chapter), 20)
	label.name = "ChronicleHead_" + chapter
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_color", GOLD_COLOR)
	return label



func _chronicle_locked(chapter: String) -> Control:
	var rank: Dictionary = Renown.RANKS[Renown.chapter_rank(chapter)]
	var row:= HBoxContainer.new()
	row.name = "ChronicleLocked_" + chapter
	row.add_theme_constant_override("separation", 8)
	row.tooltip_text = L.t("renown.locked", { "fame": int(rank["min"]), "heading": Renown.heading(rank["id"]), "chapter": L.t("renown.secret") if Renown.secret(rank["id"]) else L.t("renown.chapter.%s" % chapter) })
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(_icon_rect(_lock_icon(), 24))
	var label:= UI.make_label(L.t("records_screen.chapter_locked", { "chapter": L.t("renown.secret") if Renown.secret(rank["id"]) else L.t("renown.chapter.%s" % chapter), "fame": int(rank["min"]) }), 14)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_color", DIM_COLOR)
	row.add_child(label)
	return row


func _chronicle_text(text: String, font_size: int, color: Color) -> Label:
	var label:= UI.make_label(text, font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.custom_minimum_size.x = 200
	label.add_theme_color_override("font_color", color)
	return label



func _chronicle_song(lines: PackedStringArray) -> Label:
	var label:= _chronicle_text("\n".join(lines), 16, UI.FLAVOR_COLOR)
	label.add_theme_font_override("font", UI.italic_font())
	label.add_theme_constant_override("line_spacing", 3)
	return label



func _chronicle_named() -> Control:
	var people:= Renown.named_mercs()
	if people.is_empty():
		return _chronicle_text(L.t("renown.named.none"), 14, DIM_COLOR)
	var flow:= HFlowContainer.new()
	flow.name = "ChronicleNamed"
	flow.add_theme_constant_override("h_separation", 12)
	flow.add_theme_constant_override("v_separation", 10)
	for one in people:
		var cell:= HBoxContainer.new()
		cell.custom_minimum_size = Vector2(360, 72)
		cell.add_theme_constant_override("separation", 8)
		flow.add_child(cell)
		var picture:= RunEnd._portrait(String(one["type_id"]), int(one["look"]), String(one["notable"]), Vector2(56, 66))
		if one["fallen"]:
			picture.modulate = Color(0.6, 0.6, 0.65)
		cell.add_child(picture)
		var texts:= VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.alignment = BoxContainer.ALIGNMENT_CENTER
		texts.add_theme_constant_override("separation", 0)
		cell.add_child(texts)
		var name_label:= UI.make_label(L.t("renown.named.name", { "name": MercTypes.shown_name(String(one["called"])), "stars": "★".repeat(clampi(int(one["tier"]), 1, 5)) }), 15)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_label.add_theme_color_override("font_color", GOLD_COLOR if not one["fallen"] else SUB_COLOR)
		UI.fit_text(name_label, 15, 11)
		name_label.custom_minimum_size.x = 290
		texts.add_child(name_label)
		var line:= UI.make_label(String(one["line"]), 13)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size.x = 290
		line.add_theme_color_override("font_color", SUB_COLOR)
		texts.add_child(line)
	return flow


func _add_tab(title: String, page: Control, node_name: String = "") -> void:
	var pad:= MarginContainer.new()
	if node_name != "":
		pad.name = node_name
	for side in ["left", "top", "right", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 12)
	if page != null:
		pad.add_child(page)
	tabs.add_child(pad)
	tabs.set_tab_title(tabs.get_tab_count() - 1, title)



func _make_unlocks() -> Control:
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)

	var now:= Records.fame_progress()
	var bar:= ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 22)
	bar.max_value = maxi(now[1], 1)
	bar.value = now[0] if now[1] > 0 else 1
	bar.show_percentage = false
	var fame_head:= _make_heading(L.t("records_screen.fame_head", { "level": Records.fame_level(), "next": L.t("records_screen.fame_next", { "now": now[0], "need": now[1] }) if now[1] > 0 else L.t("records_screen.fame_all") }))
	fame_head.tooltip_text = _no_box(L.t("records.unlocks.fame", { "level": Records.fame_level(), "levels": Records.fame_levels() }))
	fame_head.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(fame_head)
	box.add_child(bar)


	var tiles:= _tile_flow("UnlockTiles")
	box.add_child(tiles)
	var last:= Records.WORLD_STEPS.size() - 1
	tiles.add_child(_stat_tile(Icons.texture("strategist_map"), "%d / %d" % [Records.world(), last], L.t("records_screen.tile.world"),
		_no_box(L.t("records.unlocks.world", { "world": Records.world(), "last": last }))))
	var relic_all: Array = Equipment.ITEMS.keys().filter(func(id): return Equipment.unlockable_relic(id))
	var relic_have: int = Records.unlocked_relics().filter(func(id): return id in relic_all).size()
	tiles.add_child(_stat_tile(Icons.texture("loot_sack"), "%d / %d" % [relic_have, relic_all.size()], L.t("records_screen.tile.relics"),
		_no_box(L.t("records.unlocks.relics", { "have": relic_have, "all": relic_all.size() }))))
	tiles.add_child(_stat_tile(Icons.texture(Icons.SKULL_ICON), str(Records.unlocked_difficulty()), L.t("records_screen.tile.difficulty"),
		_no_box(L.t("records.unlocks.difficulty", { "level": Records.unlocked_difficulty() }))))

	box.add_child(_section_head(load("res://images/ui/medal.png"), L.t("records_screen.head.fame_unlocks"), _no_box(L.t("records.unlocks.fame", { "level": Records.fame_level(), "levels": Records.fame_levels() }))))
	var fame_flow:= _tile_flow("UnlockFame")
	box.add_child(fame_flow)
	for level in range(1, Records.fame_levels() + 1):
		var entry: Dictionary = Records.FAME_UNLOCKS[level - 1]
		var icon_id: String = entry["supply"] if entry.has("supply") else "crown_" + String(entry["crown"])
		var item_name: String = Supplies.supply_name(entry["supply"]) if entry.has("supply") else Crowns.crown_name(entry["crown"])
		fame_flow.add_child(_name_cell(Icons.texture(icon_id), item_name, Records.fame_level() >= level or Records.all_open(),
			"Lv.%d　%s" % [level, Records.fame_unlock_text(level)], "Lv.%d" % level))

	box.add_child(_section_head(Icons.texture("line_rogue"), L.t("records.unlocks.lines_head").trim_prefix("■ ")))
	var line_flow:= _tile_flow("UnlockLines")
	box.add_child(line_flow)
	for line in Records.NEW_LINES:
		line_flow.add_child(_name_cell(Icons.texture("line_" + String(LINE_ICONS.get(line, "shield"))), MercTypes.line_name(line), Records.line_open(line), Records.line_how(line)))

	box.add_child(_section_head(load("res://images/ui/medal.png"), L.t("records.unlocks.medal_supplies").trim_prefix("■ ")))
	var supply_flow:= _tile_flow("UnlockMedalSupplies")
	box.add_child(supply_flow)
	for medal in Records.MEDAL_SUPPLIES:
		var supply: String = Records.MEDAL_SUPPLIES[medal]
		supply_flow.add_child(_name_cell(Icons.texture(supply), Supplies.supply_name(supply), Records.has_medal(medal) or Records.all_open(),
			L.t("records_screen.medal_tip", { "medal": Records.medal_name(medal), "text": Records.medal_text(medal) })))

	box.add_child(_section_head(Icons.texture("deck"), L.t("records_screen.head.path_cards"), _no_box(L.t("records.unlocks.path_cards", { "count": Records.PATH_CARDS_SHOWN }))))
	var path_flow:= _tile_flow("UnlockPathCards")
	box.add_child(path_flow)
	for path_id in Paths.PATHS:

		if Paths.is_special(path_id):
			continue
		var all_cards: int = Paths.PATHS[path_id]["cards"].size()
		var have: int = Paths.open_cards(path_id).size()
		path_flow.add_child(_name_cell(Icons.texture("path_" + String(path_id)), Paths.path_name(path_id), have >= all_cards, "", "%d / %d" % [have, all_cards], true))
	return _make_scroll(box)



func _make_scroll(inner: Control) -> ScrollContainer:
	var scroll:= ScrollContainer.new()

	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(inner)
	return scroll



func _make_summary() -> Control:
	var box:= VBoxContainer.new()
	box.name = "Summary"
	box.add_theme_constant_override("separation", 10)


	var data: Dictionary = Records.data
	var stats:= _tile_flow("SummaryStats")
	box.add_child(stats)
	var best:= int(data["best_difficulty"])
	var fastest:= int(data.get("best_time", -1))
	var last:= Records.WORLD_STEPS.size() - 1
	var codex_script = load("res://scripts/codex.gd")
	for one in [["company_banner", str(data["runs"]), "runs", "", Color.WHITE],
			["leader", str(data["clears"]), "clears", "", GOLD_COLOR if int(data["clears"]) > 0 else Color.WHITE],
			[Icons.SKULL_ICON, str(best) if best >= 0 else "—", "best", "", Color.WHITE],
			["runup", Tally.time_text(float(fastest)) if fastest >= 0 else "—", "fastest", "", Color.WHITE],
			["strategist_map", "%d / %d" % [Records.world(), last], "world", world_text(), Color.WHITE],
			["ledger", "%d%%" % Records.codex_percent(), "codex", codex_script.progress_text(), Color.WHITE],
			["quest_grave", str(data["fallen"]), "fallen", "", Color.WHITE],
			["slot_weapon", str(data["looted"]), "looted", "", Color.WHITE],
			["funeral_bell", str(data["rested"]), "rested", L.t("records_screen.tile.rested_tip"), Color.WHITE],
			["intent_flee", str(int(data.get("fled", 0))), "fled", L.t("records_screen.tile.fled_tip"), Color.WHITE],
			["capture_rope", str(int(data.get("captured", 0))), "captured", "", Color.WHITE]]:
		var tile:= _stat_tile(Icons.texture(one[0]), one[1], L.t("records_screen.tile." + String(one[2])), one[3], one[4])
		tile.name = "Stat_" + String(one[2])
		stats.add_child(tile)

	# クイックモードの成績（ふつうの遠征とは別に数える）
	var quick: Dictionary = data["quick"] if data.get("quick") is Dictionary else {}
	if int(quick.get("runs", 0)) > 0:
		box.add_child(_section_head(Icons.texture("runup"), L.t("ui.title.quick")))
		var quick_flow:= _tile_flow("SummaryQuick")
		box.add_child(quick_flow)
		var quick_best:= int(quick.get("best_difficulty", -1))
		var quick_time:= int(quick.get("best_time", -1))
		for one in [["company_banner", str(int(quick["runs"])), "runs", Color.WHITE],
				["leader", str(int(quick.get("clears", 0))), "clears", GOLD_COLOR if int(quick.get("clears", 0)) > 0 else Color.WHITE],
				[Icons.SKULL_ICON, str(quick_best) if quick_best >= 0 else "—", "best", Color.WHITE],
				["runup", Tally.time_text(float(quick_time)) if quick_time >= 0 else "—", "fastest", Color.WHITE]]:
			var quick_tile:= _stat_tile(Icons.texture(one[0]), one[1], L.t("records_screen.tile." + String(one[2])), "", one[3])
			quick_tile.name = "Quick_" + String(one[2])
			quick_flow.add_child(quick_tile)

	box.add_child(_section_head(load("res://images/ui/calamity.png"), L.t("records_screen.head.calamities")))
	var calamities:= _tile_flow("SummaryCalamities")
	box.add_child(calamities)
	for id in Calamities.CALAMITIES:
		var count:= int(data["calamity_clears"].get(id, 0))
		var calamity: Dictionary = Calamities.CALAMITIES[id]
		var boss_id: String = calamity["final"]["encounter"][calamity["final"]["leader"]]
		var image: String = EnemyTypes.TYPES[boss_id]["image"] if EnemyTypes.TYPES.has(boss_id) else ""
		calamities.add_child(_stat_tile(load(image) if image != "" and ResourceLoader.exists(image) else null, str(count), Calamities.calamity_name(id), "", GOLD_COLOR if count > 0 else Color.WHITE))


	var endless_lines:= endless_text()
	if endless_lines != "":
		box.add_child(_section_head(Icons.texture("map_elite"), L.t("endless.records.head")))
		var endless_flow:= _tile_flow("EndlessBest")
		box.add_child(endless_flow)
		var all:= Records.endless_all()
		var levels: Array = all.keys().map(func(key): return int(key))
		levels.sort()
		var lines:= endless_lines.split("\n")
		for i in levels.size():
			endless_flow.add_child(_stat_tile(Icons.texture(Icons.SKULL_ICON), L.t("records_screen.tile.streak", { "wins": int(all[str(levels[i])].get("wins", 0)) }),
				L.t("records_screen.tile.level", { "level": levels[i] }), lines[i] if i < lines.size() else "", Endless.COLOR))

	var relic_ids: Array = Equipment.ITEMS.keys().filter(func(id): return Equipment.unlockable_relic(id))
	var relic_have: int = relic_ids.filter(func(id): return id in Records.unlocked_relics()).size()
	box.add_child(_section_head(Icons.texture("loot_sack"), L.t("records_screen.head.relics", { "have": relic_have, "all": relic_ids.size() }), L.t("records_screen.relics_how")))
	var relics:= _tile_flow("SummaryRelics")
	box.add_child(relics)
	for id in relic_ids:
		var known: bool = id in Records.unlocked_relics()
		var cell:= _name_cell(Equipment.icon(id) if known else _lock_icon(), Equipment.item_name(id) if known else L.t("records_screen.unknown"), known,
			"\n".join(Equipment.effects(id)) if known else L.t("records_screen.relics_how"))
		cell.name = "Relic_" + String(id)
		relics.add_child(cell)
	return _make_scroll(box)



static func endless_text() -> String:
	var all:= Records.endless_all()
	var levels: Array = all.keys().map(func(key): return int(key))
	levels.sort()
	var lines: PackedStringArray = []
	for level in levels:
		var cell: Dictionary = all[str(level)]
		var team: PackedStringArray = []
		for member in cell.get("team", []):
			if member is Dictionary:
				team.append(L.t("endless.records.member", { "name": member.get("name", ""), "path": member.get("path", ""), "stars": "★".repeat(int(member.get("tier", 1))) }))
		lines.append(L.t("endless.records.line", { "level": level, "wins": int(cell.get("wins", 0)), "origin": Origins.origin_name(String(cell.get("origin", "")), String(cell.get("origin", ""))),
			"date": date_text({ "ended": cell.get("ended", {}) }), "team": L.t("endless.sep").join(team) }))
	return "\n".join(lines)



static func medal_text(id: String) -> String:

	var text:= L.t("records_screen.medal_line", { "name": Records.medal_name(id), "text": Records.medal_text(id) })
	var now:= Records.progress(id)
	if not now.is_empty() and not Records.has_medal(id):
		text += L.t("records_screen.medal_progress", { "now": now[0], "need": now[1] })

	if Records.MEDAL_SUPPLIES.has(id):
		text += L.t("records_screen.medal_supply", { "name": Supplies.supply_name(Records.MEDAL_SUPPLIES[id]) })
	return text



func _make_medals() -> Control:
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	for group in Records.MEDAL_GROUPS:
		var ids: Array = Records.medal_ids().filter(func(id): return Records.MEDALS[id]["group"] == group)
		var have: int = ids.filter(func(id): return Records.has_medal(id)).size()

		box.add_child(_section_head(load("res://images/ui/medal.png"), L.t("records_screen.medal_group", { "group": Records.medal_group_name(group), "have": have, "all": ids.size() })))
		var flow:= _tile_flow("Medals_" + String(group))
		box.add_child(flow)
		for id in ids:
			var owned:= Records.has_medal(id)
			var now:= Records.progress(id)
			var side:= "%d / %d" % [now[0], now[1]] if not now.is_empty() and not owned else ""
			var tip:= Records.medal_text(id)
			if Records.MEDAL_SUPPLIES.has(id):
				tip += "\n" + L.t("records_screen.medal_supply", { "name": Supplies.supply_name(Records.MEDAL_SUPPLIES[id]) }).strip_edges().trim_prefix("→").strip_edges()
			var cell:= _name_cell(load("res://images/ui/medal.png"), Records.medal_name(id), owned, tip, side)
			cell.name = "Medal_" + String(id)

			if Records.MEDAL_SUPPLIES.has(id):
				var extra:= _icon_rect(Icons.texture(Records.MEDAL_SUPPLIES[id]), 26)
				if not owned:
					extra.modulate = Color(1, 1, 1, 0.45)
				cell.get_child(0).add_child(extra)
			flow.add_child(cell)
	return _make_scroll(box)



static func grid_cell_text(origin: String, calamity: String) -> String:
	var cell: Dictionary = Records.data["grid"].get(Records.grid_key(origin, calamity), {})
	return "—" if cell.is_empty() else L.t("records_screen.grid_cell", { "level": cell["difficulty"] })



func _make_conquest() -> Control:
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	var calamities:= Calamities.ready_ids()


	var shown_origins: int = Origins.ORIGINS.keys().filter(func(id): return not Origins.is_retired(id) and (Origins.line_of(id) == "" or Records.origin_open(id))).size()
	var have: int = Records.data["grid"].keys().filter(func(key): return not Origins.is_retired(str(key).get_slice("|", 0))).size()

	box.add_child(_section_head(load("res://images/ui/calamity.png"), L.t("records_screen.grid_head_short", { "have": have, "all": int(shown_origins * calamities.size()) }), L.t("records_screen.grid_tip")))
	var grid:= GridContainer.new()

	var with_serpent: bool = Records.serpent_open()
	grid.columns = calamities.size() + 1 + (1 if with_serpent else 0)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	grid.add_child(Control.new())
	for calamity in calamities:

		var open: bool = calamity in Records.open_calamities() or Records.data["calamity_clears"].has(calamity)
		grid.add_child(_make_cell(Calamities.calamity_name(calamity) if open else L.t("records_screen.unknown"), SUB_COLOR, false))
	if with_serpent:

		grid.add_child(_make_cell(L.t(TrueCalamity.NAME) if Records.serpent_met() else L.t("records_screen.unknown"), GOLD_COLOR, false))

		for cell_panel in grid.get_children():
			cell_panel.custom_minimum_size.x = minf(cell_panel.custom_minimum_size.x, CONQUEST_NARROW)
	for origin in Origins.ORIGINS:

		if Origins.is_retired(origin) or (Origins.line_of(origin) != "" and not Records.origin_open(origin)):
			continue

		var origin_cell:= _make_cell(Origins.origin_name(origin) if Records.origin_open(origin) else L.t("records_screen.unknown"), SUB_COLOR, false)
		if not Records.origin_open(origin):
			origin_cell.tooltip_text = Origins.unlock_text(origin)
		grid.add_child(origin_cell)
		for calamity in calamities:
			var cell: Dictionary = Records.data["grid"].get(Records.grid_key(origin, calamity), {})
			var panel:= _make_cell(grid_cell_text(origin, calamity), GOLD_COLOR if not cell.is_empty() else DIM_COLOR, true)
			if with_serpent:
				panel.custom_minimum_size.x = CONQUEST_NARROW
			if not cell.is_empty():
				panel.tooltip_text = L.t("records_screen.last_team") + "\n".join(cell["team"])
			grid.add_child(panel)
		if with_serpent:
			var slain: Dictionary = Records.serpent_cell(origin)
			var slain_panel:= _make_cell("—" if slain.is_empty() else L.t("records_screen.grid_cell", { "level": slain["difficulty"] }), GOLD_COLOR if not slain.is_empty() else DIM_COLOR, true)
			slain_panel.custom_minimum_size.x = CONQUEST_NARROW
			if not slain.is_empty():
				slain_panel.tooltip_text = L.t("records_screen.serpent_team", { "count": slain.get("count", 1), "team": "\n".join(slain["team"]) })
			grid.add_child(slain_panel)


	box.add_child(_section_head(Icons.texture("path_sword"), L.t("records_screen.head.paths"), _no_box(L.t("records_screen.paths_head"))))
	var paths:= _tile_flow("ConquestPaths")
	box.add_child(paths)
	for path_id in Paths.PATHS:
		var mark:= Records.path_mark(path_id)
		var tip:= L.t("records_screen.path_line", { "path": Paths.path_name(path_id), "raised": L.t("records_screen.done_mark") if mark["raised"] else "—", "cleared": L.t("records_screen.done_mark") if mark["cleared"] else "—" })
		var cell:= _name_cell(Icons.texture("path_" + String(path_id)), Paths.path_name(path_id), mark["raised"] and mark["cleared"], tip, "", mark["raised"] or mark["cleared"])
		cell.name = "Path_" + String(path_id)
		var star:= UI.make_label("★5", 13)
		star.add_theme_color_override("font_color", GOLD_COLOR if mark["raised"] else DIM_COLOR)
		cell.get_child(0).add_child(star)
		var crown:= _icon_rect(Icons.texture("leader"), 24)
		if not mark["cleared"]:
			crown.modulate = Color(0.4, 0.4, 0.45, 0.6)
		cell.get_child(0).add_child(crown)
		paths.add_child(cell)
	return _make_scroll(box)



func _make_cell(text: String, color: Color, framed: bool) -> PanelContainer:
	var panel:= PanelContainer.new()
	panel.custom_minimum_size = Vector2(200, 44)
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR if framed else Color(0, 0, 0, 0)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", style)

	var level_word:= L.t("records_screen.grid_cell", { "level": 0 }).trim_suffix("0")
	if framed and text.begins_with(level_word) and level_word != "":
		var row:= HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 4)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(_icon_rect(Icons.texture(Icons.SKULL_ICON), 22))
		var number:= UI.make_label(text.trim_prefix(level_word).strip_edges(), 16)
		number.add_theme_color_override("font_color", color)
		row.add_child(number)
		panel.add_child(row)
		return panel
	var label:= UI.make_label(text, 16)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)
	return panel



func _make_history() -> Control:
	var page:= VBoxContainer.new()
	page.add_theme_constant_override("separation", 6)
	var history: Array = shown_history()
	var hint:= _make_heading(Settings.guide_t("records_screen.history_hint") if not history.is_empty() else L.t("records_screen.no_history"))
	hint.name = "HistoryHint"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(hint)
	var scroll:= ScrollContainer.new()
	scroll.name = "HistoryScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(scroll)
	var list:= VBoxContainer.new()
	list.name = "HistoryList"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	for i in history.size():
		if history[i] is Dictionary:
			list.add_child(_make_history_row(i, history[i]))
	return page



func _make_history_row(index: int, summary: Dictionary) -> Button:
	var kind:= RunEnd.record_kind(summary)
	var accent: Color = RunEnd.KINDS[kind]["accent"]
	var button:= Button.new()
	button.name = "HistoryRow%d" % index
	button.custom_minimum_size = Vector2(0, HISTORY_ROW_HEIGHT)
	button.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed"]:
		var style:= StyleBoxFlat.new()
		style.bg_color = UI.PANEL_COLOR if state == "normal" else Color(UI.PANEL_COLOR.lightened(0.12), 0.95)
		style.set_corner_radius_all(6)
		style.set_border_width_all(0 if state == "normal" else 2)
		style.border_color = Color(accent, 0.8)
		button.add_theme_stylebox_override(state, style)
	var row:= HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_right = -12
	row.add_theme_constant_override("separation", 12)
	button.add_child(row)
	var band:= ColorRect.new()
	band.color = accent
	band.custom_minimum_size = Vector2(8, 0)
	row.add_child(band)
	var result:= UI.make_title(L.t("records_screen.kind." + kind), 18)
	result.name = "Result"
	result.custom_minimum_size.x = 130
	result.add_theme_color_override("font_color", accent)
	UI.fit_text(result, 18, 12)
	row.add_child(result)
	var texts:= VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 0)
	row.add_child(texts)
	var head:= UI.make_label(row_head(summary), 16)
	head.name = "Head"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UI.fit_text(head, 16, 12)
	texts.add_child(head)

	var detail_row:= HBoxContainer.new()
	detail_row.name = "DetailRow"
	detail_row.add_theme_constant_override("separation", 12)
	texts.add_child(detail_row)
	var detail_line:= UI.make_label(row_detail(summary, false), 13)
	detail_line.name = "Detail"
	detail_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	detail_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_line.add_theme_color_override("font_color", SUB_COLOR)
	UI.fit_text(detail_line, 13, 11)
	detail_row.add_child(detail_line)
	var counts:= people_counts(summary)
	for one in [["party", counts[0], Color(0.85, 0.9, 0.95)], ["quest_grave", counts[1], Color(1.0, 0.6, 0.55) if int(counts[1]) > 0 else SUB_COLOR]]:
		var pair:= HBoxContainer.new()
		pair.add_theme_constant_override("separation", 3)
		pair.add_child(_icon_rect(Icons.texture(one[0]), 22))
		var number:= UI.make_label(str(one[1]), 13)
		number.add_theme_color_override("font_color", one[2])
		pair.add_child(number)
		detail_row.add_child(pair)
	var date:= date_text(summary)
	if date != "":
		var date_label:= UI.make_label(date, 13)
		date_label.custom_minimum_size.x = 170
		date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		date_label.add_theme_color_override("font_color", DIM_COLOR)
		detail_row.add_child(date_label)
	var arrow:= UI.make_label("▶", 16)
	arrow.add_theme_color_override("font_color", Color(accent, 0.8))
	row.add_child(arrow)
	_ignore_mouse(row)

	var tip: PackedStringArray = [run_title(summary)]
	if not summary.get("vows", []).is_empty():
		tip.append(L.t("records_screen.vows") + Vows.result_text(summary["vows"], summary.get("broken_vows", []), summary.get("cleared", false)))
	if not summary.get("helps", []).is_empty():
		tip.append(L.t("records_screen.helps") + L.t("records_screen.sep.list").join(summary["helps"].filter(func(id): return Vows.HELPS.has(id)).map(func(id): return Vows.help_name(id))))
	tip.append(L.t("records_screen.row.tip"))
	button.tooltip_text = "\n".join(tip)
	button.mouse_entered.connect(func(): if hover_sound != null: hover_sound.play())
	button.pressed.connect(open_detail.bind(index))
	return button



func _ignore_mouse(node: Control) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		if child is Control:
			_ignore_mouse(child)


func _make_heading(text: String) -> Label:
	var label:= UI.make_label(text, 15)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_color", SUB_COLOR)
	return label






const LINE_ICONS:= { "盾": "shield", "槍": "spear", "弓": "bow", "ならず者": "rogue", "工兵": "engineer" }
const LOCK_ICON:= "res://images/ruins/lock.png"

const NAME_CELL_WIDTH:= 280.0



static func next_short() -> String:
	var index:= Renown.rank_index()
	if index >= Renown.RANKS.size() - 1:
		return L.t("renown.next_top")
	var rank: Dictionary = Renown.RANKS[index + 1]
	return L.t("records_screen.next_short", { "word": Renown.word(rank["id"]), "left": int(rank["min"]) - Renown.points() })



static func _no_box(text: String) -> String:
	return text.strip_edges().trim_prefix("■").strip_edges()


func _lock_icon() -> Texture2D:
	return load(LOCK_ICON) if ResourceLoader.exists(LOCK_ICON) else null


func _icon_rect(picture: Texture2D, side: int) -> TextureRect:
	var rect:= TextureRect.new()
	rect.texture = picture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(UI.px(side), UI.px(side))
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect



func _tile_flow(node_name: String) -> HFlowContainer:
	var flow:= HFlowContainer.new()
	flow.name = node_name
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	return flow


func _cell_style() -> StyleBoxFlat:
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.set_corner_radius_all(8)
	style.content_margin_left = 10
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style



func _stat_tile(picture: Texture2D, value: String, caption: String, tip: String = "", color: Color = Color.WHITE) -> PanelContainer:
	var panel:= PanelContainer.new()
	panel.custom_minimum_size = Vector2(186, 0)
	panel.add_theme_stylebox_override("panel", _cell_style())
	panel.tooltip_text = caption if tip == "" else "%s\n%s" % [caption, tip]
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	if picture != null:
		row.add_child(_icon_rect(picture, 30))
	var words:= VBoxContainer.new()
	words.add_theme_constant_override("separation", -4)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	var number:= UI.make_label(value, 20)
	number.name = "Value"
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	number.add_theme_color_override("font_color", color)
	words.add_child(number)
	var name_label:= UI.make_label(caption, 13)
	name_label.name = "Caption"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.add_theme_color_override("font_color", SUB_COLOR)
	words.add_child(name_label)
	_ignore_mouse(row)
	return panel



func _name_cell(picture: Texture2D, title: String, open: bool, tip: String = "", side: String = "", bright: bool = false) -> PanelContainer:
	var panel:= PanelContainer.new()
	panel.custom_minimum_size = Vector2(NAME_CELL_WIDTH, 0)
	panel.add_theme_stylebox_override("panel", _cell_style())
	panel.tooltip_text = title if tip == "" else "%s\n%s" % [title, tip]
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	var art:= _icon_rect(picture, 26)
	if not open and not bright:
		art.modulate = Color(0.45, 0.45, 0.5, 0.7)
	row.add_child(art)
	var name_label:= UI.make_label(title, 14)
	name_label.name = "Name"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_color_override("font_color", GOLD_COLOR if open else (Color.WHITE if bright else DIM_COLOR))
	UI.fit_text(name_label, 14, 11)
	row.add_child(name_label)
	if side != "":
		var side_label:= UI.make_label(side, 13)
		side_label.name = "Side"
		side_label.add_theme_color_override("font_color", SUB_COLOR)
		row.add_child(side_label)
	_ignore_mouse(row)
	return panel



func _section_head(picture: Texture2D, text: String, tip: String = "") -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.tooltip_text = tip
	row.mouse_filter = Control.MOUSE_FILTER_PASS if tip != "" else Control.MOUSE_FILTER_IGNORE
	if picture != null:
		row.add_child(_icon_rect(picture, 24))
	var label:= UI.make_label(text, 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_color", GOLD_COLOR)
	row.add_child(label)
	return row
