class_name RunEnd
extends RefCounted


























const Battle:= preload("res://scripts/battle.gd")

const Ruins:= preload("res://scripts/ruins.gd")
const DigFind:= preload("res://scripts/dig_find.gd")

const FarewellView:= preload("res://scripts/farewell_view.gd")

const TABS:= ["run_end.tabs.0", "run_end.tabs.1", "run_end.tabs.2", "run_end.tabs.3", "run_end.tabs.4", "run_end.tabs.5"]
const RESULT:= 0
const JOURNEY:= 1
const STATS:= 2
const LEDGER:= 3
const FAME:= 4

const KIT:= 5

const ORDER:= [RESULT, JOURNEY, STATS, KIT, LEDGER, FAME]

const KINDS:= {
	"clear": { "back": Color(0.06, 0.07, 0.11), "accent": Color(1.0, 0.85, 0.3) },
	"true_clear": { "back": Color(0.04, 0.085, 0.075), "accent": Color(0.6, 0.95, 0.75) },
	"wipe": { "back": Color(0.1, 0.05, 0.05), "accent": Color(1.0, 0.5, 0.45) },
	"abandoned": { "back": Color(0.08, 0.08, 0.09), "accent": Color(0.75, 0.8, 0.9) },

	"endless": { "back": Color(0.1, 0.06, 0.04), "accent": Color(1.0, 0.62, 0.35) },
}
const BAR_HEIGHT:= 78.0
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)
const STORY_COLOR:= Color(0.88, 0.86, 0.8)


const PANEL_COLOR:= Color(0.05, 0.055, 0.08, 0.78)



const VEIL_COLOR:= Color(0.03, 0.035, 0.05, 0.92)


const CELL_SIZE:= Vector2(292, 86)
const CARD_CELL_SIZE:= Vector2(292, 126)
const CARD_RATIO:= 0.5

const FAME_WIDTH:= 640.0





static func open(host: Control, info: Dictionary) -> Control:
	shown_reveals = Records.reveals.duplicate()
	Records.reveals = []

	Run.play_clock_on = false
	var view:= capture(info)
	if info.get("keep", false):
		Records.keep_end_view(view)
	var screen:= _build(host, view, info)

	if not shown_reveals.is_empty():
		open_reveals(screen, shown_reveals)

	var renown_new:= String(view.get("fame", {}).get("renown_new", "")) if view.get("fame") is Dictionary else ""
	var ceremony: RenownCeremony = null
	if renown_new != "" and RenownCeremony.enabled:
		ceremony = RenownCeremony.new()
		ceremony.setup(renown_new)
		screen.add_child(ceremony)

	var found:= Ruins.take_found()
	if found != "" and DigFind.enabled and Ruins.enabled:
		var find:= DigFind.new()
		find.setup(found)
		if ceremony != null:
			ceremony.closed.connect(func():
				if is_instance_valid(screen):
					screen.add_child(find))
		else:
			screen.add_child(find)
	return screen





static func open_view(host: Control, view: Dictionary, opts: Dictionary = {}) -> Control:
	var shown: Dictionary = view.duplicate()
	shown["from_record"] = true
	return _build(host, shown, { "record": opts })



static func _build(host: Control, view: Dictionary, info: Dictionary) -> Control:
	var look: Dictionary = KINDS.get(view.get("kind", "wipe"), KINDS["wipe"])
	var accent: Color = look["accent"]
	var screen:= ColorRect.new()
	screen.name = "RunEnd"

	screen.color = look["back"]
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP

	Scenery.dress(screen, Scenery.for_screen(scenery_kind(view.get("kind", "wipe"))))
	host.add_child(screen)
	var frame:= VBoxContainer.new()
	frame.name = "Frame"
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 16
	frame.offset_right = -16
	frame.offset_top = 8
	frame.offset_bottom = -BAR_HEIGHT - 4
	frame.add_theme_constant_override("separation", 4)
	screen.add_child(frame)

	var title_lines: PackedStringArray = String(view.get("title", "")).split("\n")
	var title:= UI.make_title(title_lines[0] + (L.t("quick.tag") if view.get("quick", false) else ""), 34)
	title.name = "Title"
	title.add_theme_color_override("font_color", accent)
	UI.fit_text(title, 34, 22)
	frame.add_child(title)
	if title_lines.size() > 1:
		var under:= UI.make_label(" ".join(title_lines.slice(1)), 15)
		under.name = "Subtitle"
		under.add_theme_color_override("font_color", accent)
		frame.add_child(under)

	var record: Dictionary = info.get("record", {})
	if String(record.get("line", "")) != "":
		var record_line:= UI.make_label(record["line"], 14)
		record_line.name = "RecordLine"
		record_line.add_theme_color_override("font_color", SUB_COLOR)
		UI.fit_text(record_line, 14, 11)
		frame.add_child(record_line)

	var tab_row:= HBoxContainer.new()
	tab_row.name = "Tabs"
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_row.add_theme_constant_override("separation", 6)
	frame.add_child(tab_row)
	var prev:= _make_arrow("◀", "Prev", KEY_LEFT)
	prev.set_meta("no_click", true)
	prev.pressed.connect(func():
		Sfx.play("tab")
		step_page(screen, -1))
	tab_row.add_child(prev)
	for i in ORDER:
		var tab:= Button.new()
		tab.name = "Tab%d" % i
		tab.text = L.t(TABS[i])
		tab.toggle_mode = true
		tab.focus_mode = Control.FOCUS_NONE
		tab.custom_minimum_size = Vector2(150, 36)
		tab.add_theme_font_size_override("font_size", UI.fs(17))
		tab.add_theme_color_override("font_pressed_color", accent)
		tab.set_meta("no_click", true)
		tab.pressed.connect(func(): Sfx.play("tab"))
		tab.pressed.connect(show_page.bind(screen, i))
		tab_row.add_child(tab)
	var next:= _make_arrow("▶", "Next", KEY_RIGHT)
	next.set_meta("no_click", true)
	next.pressed.connect(func():
		Sfx.play("tab")
		step_page(screen, 1))
	tab_row.add_child(next)
	var rule:= ColorRect.new()
	rule.color = Color(accent, 0.5)
	rule.custom_minimum_size.y = 2
	frame.add_child(rule)

	var holder:= Control.new()
	holder.name = "Pages"
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.clip_contents = true
	frame.add_child(holder)

	var veil:= ColorRect.new()
	veil.name = "Veil"
	veil.color = VEIL_COLOR
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(veil)
	var pages:= [_make_result(view, info, accent), _make_journey(view, info), _make_stats(view, accent), _make_ledger(view, info, accent), _make_fame(view, info, accent),
		_make_kit(view, screen, accent)]
	for i in pages.size():
		var page: Control = pages[i]
		page.name = "Page%d" % i
		page.set_anchors_preset(Control.PRESET_FULL_RECT)
		holder.add_child(page)

		UI.wrap_wide_labels(page)

	(screen.find_child("Tab%d" % KIT, true, false) as Button).visible = view.get("kit") is Dictionary

	var bar: Control = info.get("bar")
	if info.has("record"):
		screen.add_child(_make_record_bar(screen, record))
	elif bar != null:


		bar.reparent(screen, false)
	else:
		screen.add_child(_make_bar(screen))
	show_page(screen, RESULT)
	return screen





const VIEW_VERSION:= 1




static func capture(info: Dictionary) -> Dictionary:
	var survivors:= []
	for merc in info.get("survivors", []):
		if merc is Merc:
			survivors.append({ "name": merc.display_name, "epithet": merc.epithet, "notable": merc.notable, "type_id": merc.type_id,
				"tier": merc.tier, "look": merc.look, "kin": merc.kin, "battles": merc.battles_survived,
				"image": merc._image_file(), "kin_job": kin_job_of(merc) })
	var fallen:= []
	for entry in Run.fallen_log:
		var one: Dictionary = entry.duplicate(true)
		var pack = one.get("pack", {})
		one["notable"] = String(pack.get("notable", "")) if pack is Dictionary else ""
		one.erase("pack")
		one.erase("journey")

		one["heir"] = Heirlooms.fallen_note(str(entry.get("name", "")))
		fallen.append(one)

	var journey_box: VBoxContainer = info.get("journey")
	var entries: Array = journey_box.get_meta("entries") if journey_box != null and journey_box.has_meta("entries") else journey_entries(info.get("survivors", []))
	var goals: Label = info.get("goals")
	var goals_text: String = (goals.text if goals.visible else "") if goals != null else String(info.get("goals_text", ""))
	var run_book: Dictionary = Run.books.get("run", {})
	return { "version": VIEW_VERSION, "quick": Run.quick, "kind": String(info.get("kind", "wipe")), "title": String(info.get("title", "")),
		"heads": Array(info.get("heads", PackedStringArray())), "pay": info.get("pay", {}) if info.get("pay", {}) is Dictionary else {}, "closing": Array(story_closing(info.get("story", PackedStringArray()))),
		"epithets": Array(info.get("epithets", PackedStringArray())), "survivors": survivors, "fallen": fallen,
		"journey": entries.duplicate(true), "heir_lines": Array(Heirlooms.bearer_lines(info.get("survivors", []))),
		"stats": Tally.capture(), "play_seconds": float(Run.play_seconds),
		"ledger": { "book": run_book.duplicate(), "start": int(Run.books.get("start", Run.START_GOLD)), "gold": Run.gold, "debt": Run.debt(), "omen_extra": Run.omen_extra },
		"fame": Records.last_fame.duplicate(true), "notices": Array(rest_notices(info.get("notices", PackedStringArray()))),
		"reveals": shown_reveals.duplicate(true), "goals_text": goals_text, "goals_at": int(info.get("goals_at", FAME)),

		"kit": capture_kit(info.get("party", info.get("survivors", []))) }



static func rest_notices(notices) -> PackedStringArray:
	var rest: PackedStringArray = []
	for line in notices:
		if line.strip_edges() == "" or line.begins_with(L.t("run_end.filter.fame")) or line.begins_with(L.t("run_end.filter.medal")) or line.begins_with(L.t("run_end.filter.relic")) or line.begins_with(L.t("run_end.filter.difficulty")) \
		or line.begins_with(L.t("run_end.filter.origin")) or line.begins_with(L.t("run_end.filter.vows")) or line.contains(L.t("run_end.filter.card")):
			continue
		rest.append(L.t("run_end.bullet") + line)
	return rest



static func record_kind(summary: Dictionary) -> String:
	if summary.get("end_view") is Dictionary and KINDS.has(summary["end_view"].get("kind", "")):
		return summary["end_view"]["kind"]
	if summary.get("serpent") is Dictionary and summary["serpent"].get("slain", false):
		return "true_clear"
	if summary.get("cleared", false):
		return "clear"
	return "abandoned" if summary.get("abandoned", false) else "wipe"



static func view_of_record(summary: Dictionary) -> Dictionary:
	if summary.get("end_view") is Dictionary and int(summary["end_view"].get("version", 0)) >= 1:
		var kept: Dictionary = summary["end_view"]
		# 出自と難しさを持っていない古い記録は、挑戦のまとめから補う
		if kept.get("kit") is Dictionary and not kept["kit"].has("origin") and summary.has("origin"):
			kept = kept.duplicate()
			kept["kit"] = kept["kit"].duplicate()
			kept["kit"]["origin"] = String(summary.get("origin", ""))
			kept["kit"]["difficulty"] = int(summary.get("difficulty", 0))
		return kept
	var kind:= record_kind(summary)
	var title:= L.t("battle.result.wiped")
	match kind:
		"true_clear":
			title = L.t("battle.result.serpent")
		"clear":
			title = L.t("battle.result.repelled", { "calamity_name": Calamities.calamity_name(String(summary.get("calamity", "")), L.t("records_screen.unknown_short")) })
		"abandoned":
			title = L.t("options.given_up.title")
	var survivors:= []
	for entry in summary.get("survivors", []):
		if not entry is Dictionary:
			continue
		var pack = entry.get("pack", {})
		if not pack is Dictionary:
			pack = {}
		survivors.append({ "called": String(entry.get("name", "")), "job": String(entry.get("job", "")), "type_id": String(entry.get("type_id", pack.get("type_id", ""))),
			"tier": int(entry.get("tier", 1)), "look": int(pack.get("look", 0)), "notable": String(pack.get("notable", "")), "battles": int(entry.get("survived", 0)) })
	var fallen: Array = Array(summary.get("fallen", [])).filter(func(one): return one is Dictionary)
	if summary.get("serpent") is Dictionary:
		fallen.append_array(Array(summary["serpent"].get("fallen", [])).filter(func(one): return one is Dictionary))
	return { "version": 0, "old": true, "kind": kind, "title": title, "survivors": survivors, "fallen": fallen,
		"journey": Array(summary.get("journey", [])).filter(func(one): return one is Dictionary), "heir_lines": Array(summary.get("heir_lines", [])),
		"old_stats": summary.get("stats", {}) if summary.get("stats") is Dictionary else {},
		"play_seconds": float(summary["play_seconds"]) if summary.has("play_seconds") else -1.0,
		"ledger": { "gold": int(summary.get("gold", 0)) } }



static func _old_note() -> Label:
	var note:= _wrapped(L.t("run_end.old_record"), 15, SUB_COLOR)
	note.name = "OldNote"
	return note



static func _goals_for(view: Dictionary, info: Dictionary, page: int) -> Label:
	if int(view.get("goals_at", FAME)) != page:
		return null

	if page == FAME and view.get("from_record", false):
		return null
	var goals: Label = info.get("goals")
	if goals != null:
		return goals
	if String(view.get("goals_text", "")) == "":
		return null
	goals = UI.make_label(view["goals_text"], 16)
	goals.add_theme_color_override("font_color", GOLD_COLOR)
	return goals



static func _make_record_bar(screen: Control, opts: Dictionary) -> Control:
	var bar:= ColorRect.new()
	bar.name = "ResultBar"
	bar.color = Color(0.04, 0.04, 0.06, 1.0)
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -BAR_HEIGHT
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	buttons.set_anchors_preset(Control.PRESET_FULL_RECT)
	buttons.offset_top = 8
	buttons.offset_bottom = -8
	bar.add_child(buttons)
	for one in [["Newer", "run_end.record.newer", "on_newer", KEY_PAGEUP], ["BackToRecords", "run_end.record.back", "on_back", KEY_NONE], ["Older", "run_end.record.older", "on_older", KEY_PAGEDOWN]]:
		# 1件だけ見せるとき（賭け試合の詳しい結果など）は、前後の記録へのボタンを出さず、戻るの文字も変える
		if opts.get("single", false) and one[0] != "BackToRecords":
			continue
		var button:= Button.new()
		button.name = one[0]
		button.text = String(opts.get("back_text", "")) if one[0] == "BackToRecords" and String(opts.get("back_text", "")) != "" else L.t(one[1])
		button.custom_minimum_size = Vector2(240 if one[0] == "BackToRecords" else 210, 46)
		UI.fit_button(button, 16, 12)
		var action = opts.get(one[2])
		button.disabled = not (action is Callable and (action as Callable).is_valid())
		if not button.disabled:
			button.pressed.connect(action)
		if one[3] != KEY_NONE:
			var event:= InputEventKey.new()
			event.keycode = one[3]
			var shortcut:= Shortcut.new()
			shortcut.events = [event]
			button.shortcut = shortcut
		button.tooltip_text = L.t(one[1] + "_tip")
		buttons.add_child(button)
	if String(opts.get("position", "")) != "":
		var where:= UI.make_label(opts["position"], 15)
		where.name = "RecordPosition"
		where.add_theme_color_override("font_color", SUB_COLOR)
		buttons.add_child(where)
	return bar





static var shown_reveals: Array = []

static var reveals_enabled:= true



static func reveal_texture(entry: Dictionary) -> Texture2D:
	var id: String = entry["id"]
	match entry["kind"]:
		"supply":
			return Icons.texture(id)
		"crown":
			return Icons.texture("crown_" + id)
		"relic":
			return Equipment.icon(id)

		"old_relics":
			return Equipment.icon("spiral_shield")

		"renown":
			return Renown.cover(id)
		"origin":

			if Origins.is_named_pick(id):
				return load(Notables.image_path("siegbert", MercTypes.TYPES["peasant"]["image"]))
			var party: Array = Origins.party_types(id)
			return load(MercTypes.TYPES[party[0]]["image"]) if not party.is_empty() else null
		"difficulty":
			return Icons.texture("skull")

		"line":
			var jobs: Array = MercTypes.LINES.get(id, [])
			return load(MercTypes.TYPES[jobs[1]]["image"]) if jobs.size() >= 2 else null
		"card":
			var card:= load(id) as CardData
			var art:= CardView.art_path(card) if card != null else ""
			return load(art) if art != "" and ResourceLoader.exists(art) else null
	return load("res://images/ui/medal.png") if ResourceLoader.exists("res://images/ui/medal.png") else null



static func reveal_color(entry: Dictionary) -> Color:
	match entry["kind"]:
		"supply":
			return Supplies.grade_color(entry["id"]) if Supplies.SUPPLIES.has(entry["id"]) else GOLD_COLOR
		"relic":
			return Grades.color(Grades.RARE)
		"old_relics":
			return Grades.color(Grades.RELIC)
		"difficulty":
			return Color(1.0, 0.5, 0.45)
	return GOLD_COLOR



static func open_reveals(screen: Control, entries: Array) -> void:
	if not reveals_enabled or entries.is_empty():
		return
	var layer:= ColorRect.new()
	layer.name = "Reveals"
	layer.color = Color(0.02, 0.02, 0.04, 0.94)
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.z_index = 40
	screen.add_child(layer)
	layer.set_meta("index", 0)
	_show_reveal(layer, entries, 0)
	layer.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_next_reveal(layer, entries))


static func _next_reveal(layer: Control, entries: Array) -> void:
	var index: int = int(layer.get_meta("index", 0)) + 1
	if index >= entries.size() or layer.get_meta("all", false):
		layer.queue_free()
		return
	layer.set_meta("index", index)
	_show_reveal(layer, entries, index)


static func _show_reveal(layer: Control, entries: Array, index: int) -> void:
	for child in layer.get_children():
		layer.remove_child(child)
		child.queue_free()
	var entry: Dictionary = entries[index]

	Sfx.play("reveal")
	var box:= VBoxContainer.new()
	box.name = "Reveal"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(box)
	var head:= UI.make_label(entry["head"], 20)
	head.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(head)

	var holder:= CenterContainer.new()
	holder.custom_minimum_size = Vector2(0, 280)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(holder)
	var glow:= Panel.new()
	glow.custom_minimum_size = Vector2(260, 260)
	var glow_style:= StyleBoxFlat.new()
	glow_style.bg_color = Color(reveal_color(entry), 0.16)
	glow_style.set_corner_radius_all(130)
	glow_style.shadow_color = Color(reveal_color(entry), 0.55)
	glow_style.shadow_size = 40
	glow.add_theme_stylebox_override("panel", glow_style)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(glow)


	var origin_view: bool = String(entry.get("kind", "")) == "origin" and Origins.ORIGINS.has(String(entry["id"])) and not Origins.is_named_pick(String(entry["id"]))
	if origin_view:
		head.text = L.t("run_end.origin_visit")
		head.add_theme_color_override("font_color", GOLD_COLOR)
		holder.custom_minimum_size.y = 230
		glow.custom_minimum_size = Vector2(560, 200)
		glow_style.set_corner_radius_all(100)
		holder.add_child(origin_party_row(String(entry["id"])))
	else:
		var picture:= TextureRect.new()
		picture.name = "Picture"
		picture.texture = reveal_texture(entry)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(200, 200)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(picture)
	var title:= UI.make_title(entry["name"], 38)
	title.name = "RevealName"
	title.add_theme_color_override("font_color", reveal_color(entry))
	box.add_child(title)
	var text:= UI.make_label(entry["text"], 17)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 760
	text.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(text)
	if origin_view:
		var supply_row:= origin_supply_row(String(entry["id"]))
		if supply_row != null:
			box.add_child(supply_row)

	var foot:= HBoxContainer.new()
	foot.name = "RevealFoot"
	foot.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	foot.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	foot.grow_vertical = Control.GROW_DIRECTION_BEGIN
	foot.offset_right = -24
	foot.offset_bottom = -20
	foot.add_theme_constant_override("separation", 12)
	layer.add_child(foot)
	if entries.size() - index > 2:
		var all_button:= _reveal_button(L.t("run_end.view_all"))
		all_button.name = "RevealAll"
		all_button.pressed.connect(func(): _show_all_reveals(layer, entries, index))
		foot.add_child(all_button)
	var next_button:= _reveal_button(L.t("run_end.next", { "now": index + 1, "all": entries.size() }) if index + 1 < entries.size() else L.t("run_end.close_count", { "now": index + 1, "all": entries.size() }))
	next_button.name = "RevealNext"
	next_button.pressed.connect(func(): _next_reveal(layer, entries))
	foot.add_child(next_button)

	if Effects.enabled:
		box.modulate.a = 0.0
		box.scale = Vector2(0.96, 0.96)
		var tween:= box.create_tween()
		tween.tween_property(box, "modulate:a", 1.0, Effects.t(0.35))
		tween.parallel().tween_property(box, "scale", Vector2.ONE, Effects.t(0.35)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var pulse:= glow.create_tween().set_loops(3)
		pulse.tween_property(glow, "modulate:a", 0.55, Effects.t(0.5))
		pulse.tween_property(glow, "modulate:a", 1.0, Effects.t(0.5))



static func origin_party_row(origin: String) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.name = "RevealParty"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var types: Array = Origins.ORIGINS[origin]["party"]
	var kins: Array = Origins.ORIGINS[origin].get("kins", [])
	var tile_width:= 130 if types.size() <= 4 else 104
	for i in types.size():
		var type: Dictionary = MercTypes.TYPES.get(types[i], {})
		if type.is_empty():
			continue
		var kin: String = kins[i] if i < kins.size() else ""
		var kin_picture: String = MercTypes.kin_image(kin, MercTypes.line_of(types[i]), int(type.get("tier", 1))) if kin != "" else ""
		var tile:= VBoxContainer.new()
		tile.custom_minimum_size.x = tile_width
		tile.add_theme_constant_override("separation", 2)
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(tile)
		var picture:= TextureRect.new()
		picture.name = "PartyPicture"
		picture.texture = load(kin_picture if kin_picture != "" and ResourceLoader.exists(kin_picture) else type["image"])
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(tile_width, 150)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(picture)
		var job:= UI.make_job_line(MercTypes.job_name(types[i]), int(type.get("tier", 1)), 14, Color(0.9, 0.9, 0.85))
		job.alignment = BoxContainer.ALIGNMENT_CENTER
		job.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(job)
	return row



static func origin_supply_row(origin: String) -> HBoxContainer:
	var id:= Supplies.origin_supply(origin)
	if id == "":
		return null
	var row:= HBoxContainer.new()
	row.name = "RevealSupply"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.tooltip_text = "%s\n%s" % [Supplies.supply_name(id), Supplies.describe(id)]
	var icon:= TextureRect.new()
	icon.texture = Icons.texture(id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(44, 44)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var label:= UI.make_label(L.t("run_end.origin_supply", { "name": Supplies.supply_name(id) }), 18)
	label.add_theme_color_override("font_color", Supplies.grade_color(id))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	return row


static func _reveal_button(text: String) -> Button:
	var button:= Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", UI.fs(18))
	return button



static func _show_all_reveals(layer: Control, entries: Array, from: int) -> void:
	for child in layer.get_children():
		layer.remove_child(child)
		child.queue_free()
	layer.set_meta("all", true)
	var box:= VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 40
	box.offset_right = -40
	box.offset_top = 30
	box.offset_bottom = -30
	box.add_theme_constant_override("separation", 12)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(box)
	box.add_child(UI.make_title(L.t("run_end.opened_title"), 30))
	var grid:= HFlowContainer.new()
	grid.name = "RevealGrid"
	grid.alignment = FlowContainer.ALIGNMENT_CENTER
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 14)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(grid)
	for i in range(from, entries.size()):
		var entry: Dictionary = entries[i]
		var cell:= VBoxContainer.new()
		cell.custom_minimum_size.x = 150
		cell.mouse_filter = Control.MOUSE_FILTER_PASS
		cell.tooltip_text = "%s\n%s\n%s" % [entry["head"], entry["name"], entry["text"]]
		var picture:= TextureRect.new()
		picture.texture = reveal_texture(entry)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(96, 96)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(picture)
		var name_label:= UI.make_label(entry["name"], 15)
		name_label.add_theme_color_override("font_color", reveal_color(entry))
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.custom_minimum_size.x = 150
		cell.add_child(name_label)
		grid.add_child(cell)
	var close:= _reveal_button(L.t("run_end.close"))
	close.name = "RevealClose"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(layer.queue_free)
	box.add_child(close)



static func reveal_row(entries: Array, size: int = 44) -> HFlowContainer:
	var row:= HFlowContainer.new()
	row.name = "RevealRow"
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	for entry in entries:
		var picture:= TextureRect.new()
		picture.texture = reveal_texture(entry)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(size, size)

		picture.tooltip_text = "%s\n%s\n%s" % [entry["head"], entry["name"], entry["text"]] + (L.t("run_end.cause", { "cause": entry["cause"] }) if entry.get("cause", "") != "" else "")
		row.add_child(picture)
	return row



static func scenery_kind(kind: String) -> String:
	return "end_clear" if kind in ["clear", "true_clear"] else "end_wipe"



static func current(screen: Control) -> int:
	return screen.get_meta("page", RESULT)



static func step_page(screen: Control, dir: int) -> void:
	var at:= ORDER.find(current(screen))
	for _i in ORDER.size():
		at = posmod(at + dir, ORDER.size())
		var tab:= screen.find_child("Tab%d" % ORDER[at], true, false) as Button
		if tab == null or tab.visible:
			break
	show_page(screen, ORDER[at])



static func show_page(screen: Control, index: int) -> void:
	index = posmod(index, TABS.size())
	screen.set_meta("page", index)
	for i in TABS.size():
		(screen.find_child("Page%d" % i, true, false) as Control).visible = i == index
		(screen.find_child("Tab%d" % i, true, false) as Button).set_pressed_no_signal(i == index)


static func _make_arrow(text: String, node_name: String, key: Key) -> Button:
	var button:= Button.new()
	button.name = node_name
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(44, 36)
	var event:= InputEventKey.new()
	event.keycode = key
	var shortcut:= Shortcut.new()
	shortcut.events = [event]
	button.shortcut = shortcut
	button.shortcut_in_tooltip = false
	return button



static func _make_bar(screen: Control) -> Control:
	var bar:= ColorRect.new()
	bar.name = "ResultBar"
	bar.color = Color(0.04, 0.04, 0.06, 1.0)
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -BAR_HEIGHT
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	buttons.set_anchors_preset(Control.PRESET_FULL_RECT)
	buttons.offset_top = 8
	buttons.offset_bottom = -8
	bar.add_child(buttons)
	var retry:= Button.new()
	retry.name = "Retry"
	retry.text = L.t(Battle.RETRY_TEXT)
	retry.custom_minimum_size = Vector2(200, 46)

	if Daily.on():
		retry.text = L.t("daily.to_tavern")
	retry.pressed.connect(func(): FarewellView.then(screen, func():
		if Daily.on():
			SceneSwap.go(screen.get_tree(), UI2.TAVERN_SCENE)
			return
		# 難しさ2から：連れていく人数を選ぶ所（出発の画面）を通らないと、人数の制限がかからない
		if Admin.new_ui() or Run.start_party_cap() < 99:
			Records.data["last_difficulty"] = Run.difficulty
			Records.save_records()
			SceneSwap.go(screen.get_tree(), UI2.ORIGIN_SCENE if Admin.new_ui() else UI.SETUP_SCENE)
			return
		Battle.new_run(Run.origin, Run.difficulty, Run.vows, Run.helps, Run.quick)
		SceneSwap.go(screen.get_tree(), UI.CAMP_SCENE)))
	buttons.add_child(retry)
	var to_title:= Button.new()
	to_title.name = "ToTitle"
	to_title.text = L.t("run_end.to_title")
	to_title.custom_minimum_size = Vector2(200, 46)
	to_title.pressed.connect(func(): FarewellView.then(screen, func(): SceneSwap.go(screen.get_tree(), UI.TITLE_SCENE)))
	buttons.add_child(to_title)
	return bar




static func _heading(text: String, color: Color, font_size: int = 18) -> Label:
	var label:= UI.make_title(text, font_size)
	label.add_theme_color_override("font_color", color)
	return label


static func _panel() -> PanelContainer:
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	return panel


static func _scroll(inner: Control) -> ScrollContainer:
	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(inner)
	return scroll



# 骸骨・骨の巨人・黒骨の騎士などの呼び方（生きた人なら ""）
static func kin_job_of(merc: Merc) -> String:
	if merc == null or merc.kin != "skeleton":
		return ""
	if bool(merc.history.get("knight", false)):
		return L.t("r487.knight.name")
	if int(merc.history.get("giant", 0)) > 0:
		return L.t("run_end.kin.giant")
	return L.t("run_end.kin.skeleton", { "line": MercTypes.line_name(merc.line()) })


static func _portrait(type_id: String, look: int, notable: String, size: Vector2, image: String = "") -> TextureRect:
	var picture:= TextureRect.new()
	var path: String = Notables.image_path(notable, MercTypes.image_path(type_id, look)) if MercTypes.TYPES.has(type_id) else ""
	if image != "" and ResourceLoader.exists(image):
		path = image
	if path != "" and ResourceLoader.exists(path):
		picture.texture = load(path)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = size
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return picture


static func _left(label: Label) -> Label:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return label


static func _wrapped(text: String, font_size: int, color: Color) -> Label:
	var label:= UI.make_label(text, font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	return label





# 酒場に入った稼ぎ。金の帯の中で、数が 0 から増えていき、金貨が弾けて飛ぶ（見えたときに一度だけ）
# デイリーの決算：内訳と合計
static func _daily_rows(rows: Array) -> Control:
	var flow:= HFlowContainer.new()
	flow.name = "DailyScore"
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 18)
	var head:= UI.make_label(L.t("daily.total", { "n": Daily.total(rows) }), 24)
	head.name = "DailyTotal"
	head.add_theme_color_override("font_color", GOLD_COLOR)
	flow.add_child(head)
	for row in rows:
		var part:= UI.make_label("%s %+d" % [row[0], int(row[1])], 16)
		part.add_theme_color_override("font_color", SUB_COLOR)
		flow.add_child(part)
	return flow


static func _pay_row(pay: Dictionary) -> Control:
	var center:= CenterContainer.new()
	center.name = "Pay"
	var band:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.24, 0.17, 0.04, 0.85)
	style.border_color = Color(1.0, 0.82, 0.3, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.content_margin_left = UI.px(18)
	style.content_margin_right = UI.px(20)
	style.content_margin_top = UI.px(2)
	style.content_margin_bottom = UI.px(2)
	band.add_theme_stylebox_override("panel", style)
	band.tooltip_text = String(pay.get("text", ""))
	center.add_child(band)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	band.add_child(row)
	var coin:= TextureRect.new()
	coin.texture = Icons.texture("gold")
	coin.custom_minimum_size = Vector2(UI.px(40), UI.px(40))
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(coin)
	var total:= int(pay.get("n", 0))
	var amount:= Label.new()
	amount.text = "+%d" % total
	amount.add_theme_font_size_override("font_size", UI.fs(30))
	amount.add_theme_color_override("font_color", GOLD_COLOR)
	amount.add_theme_color_override("font_outline_color", Color(0.35, 0.2, 0.0))
	amount.add_theme_constant_override("outline_size", 6)
	amount.custom_minimum_size.x = UI.px(24) * (str(total).length() + 1)
	row.add_child(amount)
	var gap:= Control.new()
	gap.custom_minimum_size = Vector2(UI.px(10), 0)
	row.add_child(gap)
	for one in pay.get("marks", []):
		if not one is Dictionary:
			continue
		var cell:= HBoxContainer.new()
		cell.add_theme_constant_override("separation", 2)
		cell.tooltip_text = String(one.get("title", ""))
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		if String(one.get("icon", "")) != "":
			var pic:= TextureRect.new()
			pic.texture = Icons.texture(String(one["icon"]))
			pic.custom_minimum_size = Vector2(UI.px(26), UI.px(26))
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cell.add_child(pic)
		if String(one.get("n", "")) != "":
			var n:= Label.new()
			n.text = String(one["n"])
			n.add_theme_font_size_override("font_size", UI.fs(17))
			n.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))
			n.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cell.add_child(n)
		row.add_child(cell)
	# 見えるようになるのを待って、一度だけ演出する
	var waiter:= Timer.new()
	waiter.wait_time = 0.1
	waiter.autostart = true
	waiter.timeout.connect(func():
		# 結果の頁が見えていて、勲章や開放の知らせが閉じてから
		if not band.is_visible_in_tree() or MedalToast.showing or band.get_tree().root.find_child("Reveals", true, false) != null:
			return
		waiter.queue_free()
		_celebrate_pay(band, coin, amount, total))
	center.add_child(waiter)
	return center


static func _celebrate_pay(band: Control, coin: Control, amount: Label, total: int) -> void:
	if total <= 0:
		return
	Sfx.play("bet_coins")
	amount.text = "+0"
	coin.pivot_offset = coin.size / 2
	amount.pivot_offset = amount.size / 2
	var seconds:= clampf(0.6 + total / 400.0, 0.8, 1.8)
	var count:= band.create_tween()
	count.tween_method(func(v: float): amount.text = "+%d" % int(round(v)), 0.0, float(total), seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	count.tween_callback(func():
		Sfx.play("coin")
		amount.add_theme_color_override("font_color", Color(1.0, 0.97, 0.6)))
	count.tween_property(amount, "scale", Vector2(1.35, 1.35), 0.12)
	count.tween_property(amount, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	count.tween_callback(func(): amount.add_theme_color_override("font_color", GOLD_COLOR))
	# 金貨がぴょこぴょこ跳ねる
	var hop:= band.create_tween().set_loops(int(seconds / 0.18) + 1)
	hop.tween_property(coin, "scale", Vector2(1.25, 1.25), 0.09)
	hop.tween_property(coin, "scale", Vector2.ONE, 0.09)
	# 金貨が弾けて飛び散る（数が多いほどたくさん）
	var pieces:= clampi(6 + total / 25, 8, 26)
	for i in pieces:
		var bit:= TextureRect.new()
		bit.texture = coin.texture if coin is TextureRect else null
		bit.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bit.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var size:= UI.px(randf_range(18, 30))
		bit.size = Vector2(size, size)
		bit.pivot_offset = bit.size / 2
		bit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bit.top_level = true
		bit.z_index = 40
		band.add_child(bit)
		var start:= coin.global_position + coin.size / 2 - bit.size / 2
		bit.global_position = start
		var angle:= randf_range(-PI * 0.95, -PI * 0.05)
		var reach:= randf_range(60, 150)
		var peak:= start + Vector2(cos(angle), sin(angle)) * reach
		var land:= peak + Vector2(randf_range(-20, 20), randf_range(50, 110))
		var t:= band.create_tween()
		t.tween_interval(i * seconds / pieces * 0.8)
		t.tween_property(bit, "global_position", peak, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(bit, "rotation", randf_range(-6, 6), 0.8)
		t.tween_property(bit, "global_position", land, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(bit, "modulate:a", 0.0, 0.45)
		t.tween_callback(bit.queue_free)
	# 帯がふわっと光る
	var glow:= band.create_tween()
	glow.tween_property(band, "modulate", Color(1.4, 1.3, 1.0), 0.2)
	glow.tween_property(band, "modulate", Color.WHITE, 0.6)


static func _make_result(view: Dictionary, info: Dictionary, accent: Color) -> Control:
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var heads: Array = view.get("heads", [])
	if not heads.is_empty():
		var head:= _wrapped("\n".join(PackedStringArray(heads)), 16, SUB_COLOR)
		head.name = "Heads"
		box.add_child(head)
	# 酒場に入った稼ぎ：金貨のアイコンと額、横に内訳のアイコン（触れると説明）
	var pay = view.get("pay", {})
	if pay is Dictionary and not pay.is_empty():
		box.add_child(_pay_row(pay))
	if info.get("daily", []) is Array and not Array(info.get("daily", [])).is_empty():
		box.add_child(_daily_rows(info["daily"]))
	var closing: Array = view.get("closing", [])
	if not closing.is_empty():
		var story:= _wrapped("\n".join(PackedStringArray(closing)), 19, STORY_COLOR)
		story.name = "Closing"
		UI.use_title_font(story)
		box.add_child(story)
	var epithets: Array = view.get("epithets", [])
	if not epithets.is_empty():
		var named:= _wrapped("\n".join(PackedStringArray(epithets)), 19, GOLD_COLOR)
		named.name = "Epithets"
		box.add_child(named)

	if view.get("old", false):
		box.add_child(_old_note())

	var goals:= _goals_for(view, info, RESULT)
	if goals != null:
		_adopt(goals, box)
		goals.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var columns:= HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(columns)

	var survivors: Array = view.get("survivors", [])
	var alive_panel:= _panel()
	alive_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alive_panel.size_flags_stretch_ratio = 1.35
	columns.add_child(alive_panel)
	var alive_box:= VBoxContainer.new()
	alive_box.add_theme_constant_override("separation", 6)
	alive_panel.add_child(alive_box)
	alive_box.add_child(_heading(L.t("run_end.survivors", { "count": survivors.size() }) if not survivors.is_empty() else L.t("run_end.no_survivors"), accent))
	var alive_flow:= HFlowContainer.new()
	alive_flow.name = "Survivors"
	alive_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	alive_flow.add_theme_constant_override("h_separation", 8)
	alive_flow.add_theme_constant_override("v_separation", 6)
	alive_box.add_child(_scroll(alive_flow))
	for one in survivors:
		var card:= VBoxContainer.new()
		card.custom_minimum_size.x = 140
		card.add_theme_constant_override("separation", 1)
		card.add_child(_portrait(String(one.get("type_id", "")), int(one.get("look", 0)), String(one.get("notable", "")), Vector2(84, 92), String(one.get("image", ""))))
		var name_label:= UI.make_label(_called_of(one), 15)
		name_label.custom_minimum_size.x = 140

		# 長い二つ名は字を縮めて1行に（折り返すと、下の戦闘数が枠の外へ出る）
		UI.fit_text(name_label, 15, 11)
		card.add_child(name_label)
		card.add_child(UI.make_job_line(_job_of(one), int(one.get("tier", 1)), 13))
		card.add_child(Icons.number("map_fight", L.t("run_end.battles_survived"), str(int(one.get("battles", 0))), "", 14, 13, SUB_COLOR))
		alive_flow.add_child(card)

	var fallen: Array = view.get("fallen", [])
	var fallen_panel:= _panel()
	fallen_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(fallen_panel)
	var fallen_box:= VBoxContainer.new()
	fallen_box.add_theme_constant_override("separation", 6)
	fallen_panel.add_child(fallen_box)
	fallen_box.add_child(_heading(L.t("run_end.fallen", { "count": fallen.size() }) if not fallen.is_empty() else L.t("run_end.no_fallen"), accent))
	var fallen_list:= VBoxContainer.new()
	fallen_list.name = "Fallen"
	fallen_list.add_theme_constant_override("separation", 3)
	fallen_box.add_child(_scroll(fallen_list))
	for entry in fallen:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.modulate = Color(1, 1, 1, 0.8)
		row.add_child(_portrait(String(entry.get("type_id", "")), int(entry.get("look", 0)), String(entry.get("notable", "")), Vector2(34, 38), String(entry.get("image", ""))))

		var lines:= VBoxContainer.new()
		lines.add_theme_constant_override("separation", 0)
		lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lines)
		var top_line:= HBoxContainer.new()
		top_line.add_theme_constant_override("separation", 8)
		lines.add_child(top_line)

		var mood:= String(entry.get("personality", "")) if view.get("from_record", false) else ""
		var name_label:= _left(UI.make_label(_fallen_called(entry) + Chatter.suffix(mood if mood in Chatter.MOODS else ""), 15))

		name_label.custom_minimum_size.x = 220 if mood != "" else 160
		UI.fit_text(name_label, 15, 11)
		top_line.add_child(name_label)
		var job:= UI.make_job_line(_job_of(entry), int(entry.get("tier", 1)), 13)
		job.alignment = BoxContainer.ALIGNMENT_BEGIN
		top_line.add_child(job)


		var told: String = L.t("run_end.fell_where", { "land": entry["land"], "day": entry.get("day", 1) }) if entry.get("land", "") != "" else (entry["place"] + L.t("run_end.sep.dot") if entry.get("place", "") != "" else "")
		var where:= _left(UI.make_label(L.t("run_end.fell_line", { "where": told, "battle": entry.get("battle", 0), "slayer": Records.slayer_suffix(entry) }), 13))
		where.add_theme_color_override("font_color", SUB_COLOR)
		where.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		where.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		where.custom_minimum_size.x = 240

		var heir_note:= str(entry.get("heir", ""))
		if heir_note != "":
			where.text += L.t("run_end.sep.wide") + heir_note

		if str(entry.get("keepsake", "")) != "":
			where.text += L.t("run_end.sep.wide") + str(entry["keepsake"])
		where.tooltip_text = where.text.strip_edges()
		where.mouse_filter = Control.MOUSE_FILTER_PASS
		lines.add_child(where)
		fallen_list.add_child(row)
	return box



static func _called_of(one: Dictionary) -> String:
	if one.has("name"):
		return Merc.called_from(String(one["name"]), String(one.get("epithet", "")), String(one.get("notable", "")))
	return String(one.get("called", ""))



static func _fallen_called(entry: Dictionary) -> String:
	if String(entry.get("merc", "")) != "":
		return Merc.called_from(String(entry["merc"]), String(entry.get("epithet", "")), String(entry.get("notable", "")))
	return String(entry.get("name", ""))



static func _job_of(one: Dictionary) -> String:
	if String(one.get("kin_job", "")) != "":
		return String(one["kin_job"])
	var type_id:= String(one.get("type_id", ""))
	return MercTypes.job_name(type_id) if MercTypes.TYPES.has(type_id) else String(one.get("job", ""))



static func story_closing(story: PackedStringArray) -> PackedStringArray:
	var kept: PackedStringArray = []
	for line in story:
		if line.strip_edges() != "":
			kept.append(line)
	return kept.slice(maxi(kept.size() - 2, 0))






static func journey_entries(living: Array) -> Array:
	var entries:= []
	for merc in living:
		var entry: Dictionary = merc.journey_entry()
		entry["fallen"] = false
		entries.append(entry)
	for record in Run.fallen_log:
		if record.has("journey"):
			var entry: Dictionary = record["journey"].duplicate()
			entry["fallen"] = true
			entry["end"] = L.t("run_end.end_land", { "land": record["land"], "day": record.get("day", 1), "battle": record["battle"] }) if record.get("land", "") != "" else L.t("run_end.end_place", { "place": record.get("place", ""), "battle": record["battle"] })
			entries.append(entry)
	entries.sort_custom(func(a, b):
		var grown_a: int = a["tier"] - a["from_tier"]
		var grown_b: int = b["tier"] - b["from_tier"]
		return grown_a > grown_b if grown_a != grown_b else a["kills"] > b["kills"])
	return entries





static func fill_journey(box: VBoxContainer, entries: Array) -> void:
	for child in box.get_children():
		child.queue_free()
	box.set_meta("entries", entries)
	if entries.is_empty():
		return
	var title:= UI.make_label(L.t("run_end.journey"), 20)
	title.add_theme_color_override("font_color", GOLD_COLOR)
	box.add_child(title)
	for i in entries.size():
		var entry: Dictionary = entries[i]
		var big: bool = i == 0
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.modulate = Color(1, 1, 1, 0.5) if entry.get("fallen", false) else Color.WHITE
		box.add_child(row)
		for pair in [[String(entry.get("from_type", "")), 0], [String(entry.get("type_id", "")), int(entry.get("look", 0))]]:
			var picture:= TextureRect.new()
			if MercTypes.TYPES.has(pair[0]):
				picture.texture = load(MercTypes.image_path(pair[0], pair[1]))
			picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			picture.custom_minimum_size = Vector2(52, 56) if big else Vector2(36, 38)
			row.add_child(picture)
			if pair[1] == 0 and row.get_child_count() == 1:
				row.add_child(UI.make_label("→", 18))
		var name_label:= UI.make_label(String(entry.get("name", "")), 20 if big else 15)
		name_label.custom_minimum_size.x = 170
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		UI.fit_text(name_label, 20 if big else 15, 11)
		row.add_child(name_label)
		row.add_child(UI.make_job_line(String(entry.get("from_job", "")), int(entry.get("from_tier", 1)), 14, SUB_COLOR))
		row.add_child(UI.make_label("→", 14))
		row.add_child(UI.make_job_line(String(entry.get("job", "")), int(entry.get("tier", 1)), 14, Color.WHITE))
		row.add_child(Icons.number("map_fight", L.t("run_end.battles_survived"), str(entry.get("survived", 0)), "", 16, 14))
		row.add_child(Icons.number("finisher", L.t("run_end.kills"), str(entry.get("kills", 0)), "", 16, 14))
		if entry.get("leaders", 0) > 0:
			row.add_child(Icons.number("leader", L.t("run_end.leaders"), str(entry["leaders"]), "", 16, 14))
		if entry.get("elites", 0) > 0:
			row.add_child(Icons.number("map_elite", L.t("run_end.elites"), str(entry["elites"]), "", 16, 14))

		var changes: Array = Array(entry.get("changes", [])).filter(func(one): return one is Dictionary)
		if not changes.is_empty():
			var change_label:= UI.make_label(L.t("run_end.changed"), 13)
			change_label.name = "JourneyChange"
			change_label.add_theme_color_override("font_color", GOLD_COLOR)
			change_label.mouse_filter = Control.MOUSE_FILTER_PASS
			change_label.tooltip_text = "\n".join(changes.map(func(one): return L.t("run_end.changed_line", { "from": Paths.path_name(String(one.get("from", ""))), "to": Paths.path_name(String(one.get("to", ""))) })))
			row.add_child(change_label)
		if entry.get("fallen", false):
			var end_label:= UI.make_label(String(entry.get("end", L.t("run_end.fell"))), 13)
			end_label.name = "JourneyEnd"
			row.add_child(end_label)



const JOURNEY_TOP_MARGIN:= 12


static func _make_journey(view: Dictionary, info: Dictionary) -> Control:
	var box: VBoxContainer = info.get("journey")
	if box == null:
		box = VBoxContainer.new()
		box.add_theme_constant_override("separation", 4)
		fill_journey(box, view.get("journey", []))
	elif box.get_parent() != null:
		box.get_parent().remove_child(box)
	box.name = "Journey"
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var center:= VBoxContainer.new()
	center.add_child(box)

	for line in view.get("heir_lines", []):
		var bearer:= _wrapped(String(line), 15, SUB_COLOR)
		bearer.name = "HeirBearer"
		center.add_child(bearer)
	if box.get_child_count() == 0:
		center.add_child(_old_note() if view.get("old", false) else _wrapped(L.t("run_end.no_journey"), 16, SUB_COLOR))

	var extras: Array = view.get("extras", [])
	if not extras.is_empty():
		var extra_head:= _heading(L.t("run_end.record.extras"), GOLD_COLOR, 18)
		extra_head.name = "ExtrasHead"
		center.add_child(extra_head)
		var extra_panel:= _panel()
		extra_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		center.add_child(extra_panel)
		var extra:= _left(_wrapped("\n".join(PackedStringArray(extras)), 15, Color.WHITE))
		extra.name = "Extras"
		extra.custom_minimum_size.x = 900
		extra_panel.add_child(extra)

	var margin:= MarginContainer.new()
	margin.name = "JourneyMargin"
	margin.add_theme_constant_override("margin_top", JOURNEY_TOP_MARGIN)
	margin.add_child(center)
	return _scroll(margin)






static func _make_stats(view: Dictionary, accent: Color) -> Control:
	if not view.get("stats") is Dictionary:
		return _make_old_stats(view, accent)
	if view.get("from_record", false):
		Tally.shown = view["stats"]
	var box:= _stats_page(accent, float(view.get("play_seconds", 0.0)))
	Tally.shown = {}
	return box


static func _stats_page(accent: Color, play_seconds: float) -> Control:
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var word:= UI.make_title(L.t("run_end.word", { "word": Tally.word() }), 18)
	word.name = "Word"
	word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	word.add_theme_color_override("font_color", STORY_COLOR)
	box.add_child(word)

	var play_time:= UI.make_label(L.t("run_end.play_time", { "time": Tally.time_text(play_seconds) }), 16)
	play_time.name = "PlayTime"
	play_time.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(play_time)
	var columns:= HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(columns)
	var left:= VBoxContainer.new()
	left.add_theme_constant_override("separation", 2)
	columns.add_child(left)

	left.add_child(_left(_heading(L.t("run_end.merc_section"), accent, 16)))
	var grid:= GridContainer.new()
	grid.name = "MercBests"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	left.add_child(grid)
	for pair in Tally.MERC_BESTS:
		var best:= Tally.best_merc(pair[0])
		grid.add_child(_merc_cell(L.t(pair[1]), best, "%d" % best.get(pair[0], 0), L.tn(Tally.MERC_UNITS[pair[0]], int(best.get(pair[0], 0)))))
	var blow: Dictionary = Tally.data()["blow"]
	var striker: Dictionary = Tally.data()["mercs"].get(blow.get("merc", ""), {})
	grid.add_child(_merc_cell(L.t("run_end.biggest_blow"), striker if blow.get("amount", 0) > 0 else {}, "%d" % blow.get("amount", 0),
		L.t("run_end.blow_target", { "card": L.t("run_end.blow_card", { "card": blow["card"] }) if blow.get("card", "") != "" else "", "foe": blow.get("foe", "") })))

	left.add_child(_left(_heading(L.t("run_end.card_section"), accent, 16)))
	var card_row:= HBoxContainer.new()
	card_row.name = "CardBests"
	card_row.add_theme_constant_override("separation", 6)
	left.add_child(card_row)
	for pair in Tally.CARD_BESTS:
		card_row.add_child(_card_cell(L.t(pair[1]), Tally.best_card(pair[0], pair[2]), pair[0]))

	var right:= VBoxContainer.new()
	right.name = "Band"

	right.custom_minimum_size.x = 320
	right.add_theme_constant_override("separation", 6)
	columns.add_child(right)
	right.add_child(_left(_heading(L.t("run_end.band_section"), accent, 16)))
	for pair in Tally.band_rows():
		var line:= HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		right.add_child(line)
		var head:= _left(UI.make_label(pair[0], 12))
		head.custom_minimum_size.x = 110
		head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		head.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		head.add_theme_color_override("font_color", SUB_COLOR)
		line.add_child(head)
		var value:= _left(UI.make_label(pair[1], 13))
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		value.custom_minimum_size.x = 0
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(value)

	return _scroll(box)



static func _make_old_stats(view: Dictionary, accent: Color) -> Control:
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var lines:= Tally.lines(view.get("old_stats", {}))
	if not lines.is_empty() and String(view["old_stats"].get("word", "")) != "":
		var word:= UI.make_title(lines[0], 18)
		word.name = "Word"
		word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		word.add_theme_color_override("font_color", STORY_COLOR)
		box.add_child(word)
		lines = lines.slice(1)
	var play_time:= UI.make_label(L.t("run_end.play_time", { "time": Tally.time_text(float(view.get("play_seconds", -1.0))) }), 16)
	play_time.name = "PlayTime"
	play_time.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(play_time)
	if not lines.is_empty():
		box.add_child(_left(_heading(L.t("run_end.old_bests"), accent, 16)))
		var bests:= _left(_wrapped("\n".join(lines), 16, Color.WHITE))
		bests.name = "OldBests"
		box.add_child(bests)
	box.add_child(_old_note())
	return _scroll(box)



const MERC_UNIT_SIDE_CHARS:= 6


static func _merc_cell(label: String, best: Dictionary, value: String, unit: String) -> Control:
	var panel:= _panel()
	panel.custom_minimum_size = CELL_SIZE
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	row.add_child(_portrait(best.get("type_id", ""), best.get("look", 0), best.get("notable", ""), Vector2(56, 66), String(best.get("image", ""))))
	var text:= VBoxContainer.new()
	text.add_theme_constant_override("separation", 0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var head:= _left(UI.make_label(label, 12))
	head.add_theme_color_override("font_color", SUB_COLOR)
	text.add_child(head)
	var name_label:= _left(UI.make_label(best.get("called", "—"), 16))
	UI.fit_text(name_label, 16, 12)
	text.add_child(name_label)
	if best.is_empty():
		return panel
	var numbers:= HBoxContainer.new()
	numbers.add_theme_constant_override("separation", 5)
	text.add_child(numbers)
	var number:= UI.make_label(value, 22)
	number.add_theme_color_override("font_color", GOLD_COLOR)
	numbers.add_child(number)
	var unit_label:= _left(UI.make_label(unit, 12))
	unit_label.add_theme_color_override("font_color", SUB_COLOR)
	unit_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unit_label.size_flags_vertical = Control.SIZE_SHRINK_END
	unit_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	if unit.length() > MERC_UNIT_SIDE_CHARS:
		unit_label.name = "UnitBelow"
		text.add_child(unit_label)
	else:
		unit_label.max_lines_visible = 2
		numbers.add_child(unit_label)
	return panel



static func _card_cell(label: String, best: Dictionary, key: String) -> Control:
	var panel:= _panel()
	panel.custom_minimum_size = CARD_CELL_SIZE
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	var path: String = best.get("path", "")
	if path != "" and ResourceLoader.exists(path):
		row.add_child(CardView.make_small(load(path) as CardData, best.get("tier", 1), CARD_RATIO))
	else:
		var blank:= Control.new()
		blank.custom_minimum_size = CardView.SIZE * CARD_RATIO
		row.add_child(blank)
	var text:= VBoxContainer.new()
	text.add_theme_constant_override("separation", 1)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var head:= _left(UI.make_label(label, 12))
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_theme_color_override("font_color", SUB_COLOR)
	text.add_child(head)
	if best.is_empty():
		text.add_child(_left(UI.make_label("—", 16)))
		return panel
	var name_label:= _left(UI.make_label(L.t("run_end.card_name", { "name": best["name"] }), 16))
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(name_label)
	var owner:= _left(UI.make_label(L.t("run_end.card_owner", { "name": MercTypes.shown_name(best["owner"]) }), 13))
	UI.fit_text(owner, 13, 11)
	owner.add_theme_color_override("font_color", SUB_COLOR)
	text.add_child(owner)
	var numbers:= HBoxContainer.new()
	numbers.add_theme_constant_override("separation", 5)
	text.add_child(numbers)
	var number:= UI.make_label(str(best.get(key, 0)), 22)
	number.add_theme_color_override("font_color", GOLD_COLOR)
	numbers.add_child(number)
	var unit:= UI.make_label(L.tn("run_end.unit.uses", int(best.get(key, 0))) if key == "uses" else L.t("run_end.unit.damage"), 12)
	unit.add_theme_color_override("font_color", SUB_COLOR)
	unit.size_flags_vertical = Control.SIZE_SHRINK_END
	numbers.add_child(unit)
	return panel





const LEDGER_ONE_COLUMN_ROWS:= 14



static func _make_ledger(view: Dictionary, info: Dictionary, accent: Color) -> Control:
	var ledger: Dictionary = view.get("ledger", {})
	var center:= CenterContainer.new()
	var columns:= HBoxContainer.new()
	columns.add_theme_constant_override("separation", 40)
	center.add_child(columns)


	var many:= false
	if ledger.get("book") is Dictionary:
		var run_book: Dictionary = ledger["book"]
		many = run_book.keys().filter(func(key): return int(run_book[key]) > 0).size() > LEDGER_ONE_COLUMN_ROWS
		var book:= _panel()
		book.add_child(Ledger._make_page("run", L.t("run_end.ledger_page"), many, run_book))
		columns.add_child(book)
		center.resized.connect(func():
			var holder:= center.get_parent() as Control
			if holder != null and holder.size.y > 0.0:
				Ledger.fit_rows(book, holder.size.y - 12.0))
	var right:= VBoxContainer.new()
	right.name = "Purse"
	right.custom_minimum_size.x = 560 if not many else 380
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 10)
	columns.add_child(right)
	if view.get("old", false):
		right.add_child(_old_note())
	var goals:= _goals_for(view, info, LEDGER)
	if goals != null:
		_adopt(goals, right)
		goals.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		goals.custom_minimum_size.x = right.custom_minimum_size.x
	right.add_child(_heading(L.t("run_end.final_purse"), accent))
	var gold:= int(ledger.get("gold", 0))
	var purse:= UI.make_title(Run.gold_text(gold), 44)
	purse.name = "Gold"
	purse.add_theme_color_override("font_color", Ledger.RED if gold < 0 else GOLD_COLOR)

	var purse_row:= HBoxContainer.new()
	purse_row.alignment = BoxContainer.ALIGNMENT_CENTER
	purse_row.add_theme_constant_override("separation", 8)
	purse_row.add_child(Icons.chip("gold", L.t("run_end.final_purse"), "", 40))
	purse_row.add_child(purse)
	right.add_child(purse_row)
	if ledger.has("start"):
		var note:= L.t("run_end.start_gold", { "gold": Run.gold_text(int(ledger["start"])) })
		if gold < 0:
			note += L.t("run_end.debt_left", { "debt": int(ledger.get("debt", 0)) })
		right.add_child(_wrapped(note, 15, SUB_COLOR))

	if ledger.get("book") is Dictionary:
		for side in [["in_", Run.INCOME_KINDS, "r497.ledger.top_income", "TopIncome"], ["out_", Run.EXPENSE_KINDS, "r497.ledger.top_expense", "TopExpense"]]:
			var top:= top_book_kind(ledger["book"], side[0], side[1])
			if top.is_empty():
				continue
			var top_label:= _wrapped(L.t(side[2], { "name": L.t(side[1][top[0]]), "amount": top[1] }), 16, Color.WHITE)
			top_label.name = side[3]
			top_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			right.add_child(top_label)

	if int(ledger.get("omen_extra", 0)) > 0:
		var extra:= _wrapped(L.t("run_end.omen_extra", { "count": int(ledger["omen_extra"]) }), 15, Omens.COLOR)
		extra.name = "OmenExtra"
		right.add_child(extra)
	if gold < 0:
		var red:= UI.make_title(L.t("run_end.in_the_red"), 26)
		red.add_theme_color_override("font_color", Ledger.RED)
		right.add_child(red)

	return _scroll(center)




static func top_book_kind(book: Dictionary, prefix: String, kinds: Dictionary) -> Array:
	var best: Array = []
	for kind in kinds:
		var amount:= int(book.get(prefix + kind, 0))
		if amount > 0 and (best.is_empty() or amount > int(best[1])):
			best = [kind, amount]
	return best



static func _adopt(node: Control, parent: Control) -> void:
	if node.get_parent() != null:
		node.get_parent().remove_child(node)
	parent.add_child(node)






static func fill_fame(box: VBoxContainer, given = null) -> void:
	var got: Dictionary = given if given is Dictionary else Records.last_fame
	if got.is_empty() or box == null:
		return
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	var parts: PackedStringArray = []
	for part in got["parts"]:
		parts.append(L.t("run_end.fame_part", { "name": part[0], "points": part[1] }))


	var head:= UI.make_label(L.t("run_end.fame_total", { "total": got["total"] }) + (L.t("renown.capped") if got.get("capped", false) else ""), 22)
	head.name = "FameTotal"
	head.add_theme_color_override("font_color", GOLD_COLOR)
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	head.tooltip_text = L.t("run_end.fame_tip", { "parts": ("\n".join(parts) if not parts.is_empty() else L.t("run_end.no_progress")) })
	box.add_child(head)

	var now:= Records.fame_progress(got["after"])
	var was:= Records.fame_progress(got["before"]) if got["level_after"] == got["level_before"] else [0, now[1]]
	var bar:= ProgressBar.new()
	bar.custom_minimum_size = Vector2(420, 18)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.max_value = maxi(now[1], 1)
	bar.value = was[0] if now[1] > 0 else 1
	box.add_child(bar)
	if Effects.enabled and now[1] > 0:
		bar.create_tween().tween_property(bar, "value", float(now[0]), 0.9).set_delay(0.4)
	else:
		bar.value = now[0] if now[1] > 0 else 1

	var lines: PackedStringArray = []
	lines.append(L.t("run_end.fame_level", { "level": got["level_after"], "next": L.t("run_end.fame_next", { "left": (now[1] - now[0]) }) if now[1] > 0 else L.t("run_end.fame_all") }))

	lines.append(L.t("renown.fame_line", { "heading": Renown.heading(Renown.rank_id(int(got["after"]))), "next": Renown.next_text(int(got["after"])) }))
	var foot:= UI.make_label("\n".join(lines), 14)
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot.custom_minimum_size.x = 760
	foot.add_theme_color_override("font_color", GOLD_COLOR)
	box.add_child(foot)
	box.show()




static func _make_fame(view: Dictionary, info: Dictionary, accent: Color) -> Control:
	var columns:= HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	var left:= VBoxContainer.new()
	left.custom_minimum_size.x = FAME_WIDTH + 20
	left.add_theme_constant_override("separation", 8)
	columns.add_child(left)
	left.add_child(_heading(L.t("run_end.fame_head"), accent))
	var fame: VBoxContainer = info.get("fame")
	if fame == null:
		fame = VBoxContainer.new()
		fame.add_theme_constant_override("separation", 3)
		if view.get("fame") is Dictionary:
			fill_fame(fame, view["fame"])
	_adopt(fame, left)
	fame.name = "Fame"
	fame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	for child in fame.get_children():
		if child is Label:
			child.custom_minimum_size.x = FAME_WIDTH
	if fame.get_child_count() == 0:
		left.add_child(_old_note() if view.get("old", false) else _wrapped(L.t("run_end.no_fame"), 15, SUB_COLOR))

	var goals:= _goals_for(view, info, FAME)
	if goals != null:
		_adopt(goals, left)
		goals.name = "Goals"
		goals.add_theme_font_size_override("font_size", UI.fs(15))
		goals.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		goals.custom_minimum_size.x = FAME_WIDTH

		var goal_lines: Array = Array(goals.text.split("\n")).filter(func(line): return line.strip_edges() != "")
		if goal_lines.size() > 2:
			goals.text = "\n".join(goal_lines.slice(0, 2))

	var rest: Array = view.get("notices", [])
	var reveals: Array = view.get("reveals", [])
	var panel:= _panel()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(panel)
	var right:= VBoxContainer.new()
	right.add_theme_constant_override("separation", 6)
	panel.add_child(right)
	right.add_child(_heading(L.t("run_end.medals_head"), accent))
	if not reveals.is_empty():
		right.add_child(reveal_row(reveals))
	var nothing:= L.t("run_end.old_record") if view.get("old", false) else L.t("run_end.nothing_new")
	var notices:= _left(_wrapped("\n".join(PackedStringArray(rest)) if not rest.is_empty() else ("" if not reveals.is_empty() else nothing), 15,
		Color.WHITE if not rest.is_empty() else SUB_COLOR))
	notices.name = "Notices"
	right.add_child(_scroll(notices))
	return columns






const KIT_FACE:= Vector2(34, 40)
# 1人1行の高さの目安（6人のときに縦へ収まる札の大きさを決める）
const KIT_ROWS_HEIGHT:= 380.0
const KIT_ROW_GAP:= 4
const KIT_CARD_MIN:= 0.27
const KIT_CARD_MAX:= 0.38
const KIT_INFO_WIDTH:= 580
const KIT_NAME_WIDTH:= 170
const KIT_GEAR_WIDTH:= 235
const KIT_GEAR_GAP:= 6

const FALLEN_COLOR:= Color(0.55, 0.56, 0.6)

const KIT_CHIP:= 28
# 小さい札に付ける仕込みの印の、いちばん小さい大きさ
const KIT_FIT_MIN:= 24.0





static func capture_kit(mercs: Array) -> Dictionary:
	var team:= []
	var deck:= []
	for merc in mercs:
		if not merc is Merc or merc.escort:
			continue
		var one:= { "name": merc.display_name, "epithet": merc.epithet, "notable": merc.notable, "type_id": merc.type_id, "tier": merc.tier, "look": merc.look,
			"dead": merc.is_dead(), "image": merc._image_file(), "kin_job": kin_job_of(merc), "path": merc.path, "weapon": merc.weapon, "armor": merc.armor_item, "technique": merc.technique if merc.tier >= Techniques.FIRST_TIER else "",
			"perks": Array(merc.perks).duplicate(), "path_perk": merc.path_perk(),
			# 団のデータ（この記録から同じ団を作るため）：HP・装甲・恒久的な強化と、傭兵の中身そのもの
			"hp": merc.hp, "max_hp": merc.max_hp, "max_armor": merc.max_armor(), "upgrades": TeamData.upgrades_of(merc), "pack": SaveGame.pack_merc(merc) }
		for slot in Equipment.SLOTS:
			one[slot + "_heir"] = Heirlooms.merc_label(merc, slot) if merc.slot_item(slot) != "" and Heirlooms.of_merc(merc, slot) >= 0 else ""
		one["who"] = team.size()
		team.append(one)

		for card_path in merc.cards:
			var left: int = merc.cards[card_path]
			var fit: String = merc.fitting_on(card_path)
			var fit2: String = merc.second_fitting_on(card_path)
			var base:= { "path": card_path, "fit": "", "fit2": "", "keep": "", "tier": merc.tier, "owner": merc.display_name, "dead": merc.is_dead(),
				"block_add": merc.weapon_stat("block"), "who": team.size() - 1 }
			var kinds:= []
			if fit != "" and left > 0:
				kinds.append([fit, fit2, "", 1])
				left -= 1
			var kept_names: Array = merc.keepsake_names(card_path).slice(0, maxi(left, 0))
			if left - kept_names.size() > 0:
				kinds.append(["", "", "", left - kept_names.size()])
			for from_name in kept_names:
				kinds.append(["", "", String(from_name), 1])
			for kind in kinds:
				var entry: Dictionary = base.duplicate()
				entry["fit"] = kind[0]
				entry["fit2"] = kind[1]
				entry["keep"] = kind[2]
				entry["count"] = kind[3]
				var card:= kit_card(entry)
				if card == null:
					continue
				entry["hit"] = merc.card_damage(card) + merc.weapon_stat("damage") + merc.bonus_damage if card.damage > 0 else -1
				entry["crown"] = merc.crown_card(card)
				deck.append(entry)
	return { "team": team, "deck": deck, "pouch": Run.pouch.duplicate(), "supplies": Run.supplies.duplicate(), "origin": Run.origin, "difficulty": Run.difficulty }



static func kit_card(entry: Dictionary) -> CardData:
	var card_path:= String(entry.get("path", ""))
	if card_path == "" or not ResourceLoader.exists(card_path):
		return null
	var card:= load(card_path) as CardData
	if card == null:
		return null
	card = Fittings.applied(Fittings.applied(card, String(entry.get("fit", ""))), String(entry.get("fit2", "")))
	if String(entry.get("keep", "")) != "":
		card = Merc.as_keepsake(card, String(entry["keep"]))
	return card



# デッキと装備: 1人1行。左にその兵の顔・名前・装備・技、右にその兵の札を並べる（最大6人がひと目で見えるように）。
static func _make_kit(view: Dictionary, screen: Control, accent: Color) -> Control:
	var kit = view.get("kit")
	if not kit is Dictionary:

		return VBoxContainer.new()
	var team: Array = Array(kit.get("team", [])).filter(func(one): return one is Dictionary)
	var deck: Array = Array(kit.get("deck", [])).filter(func(one): return one is Dictionary)
	var total:= 0
	for entry in deck:
		total += int(entry.get("count", 1))

	var panel:= _panel()
	panel.name = "Kit"
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var heading:= L.t("run_end.kit.both", { "team": team.size(), "cards": total })
	# 横に出自と難しさを添える
	if kit.has("origin"):
		heading += L.t("run_end.kit.setup", { "origin": Origins.origin_name(String(kit["origin"]), String(kit["origin"])), "level": int(kit.get("difficulty", 0)) })
	if kit.has("relics"):
		# 賭け試合の団の詳細：見出しの「難しさ N」のすぐ右に、難しさボーナスの札
		var badge:= UI2.difficulty_bonus_badge(int(kit.get("difficulty", 0)), 15) if kit.has("origin") else null
		if badge == null:
			box.add_child(_heading(heading, accent))
		else:
			var head_line:= HBoxContainer.new()
			head_line.name = "KitHeadLine"
			head_line.alignment = BoxContainer.ALIGNMENT_CENTER
			head_line.add_theme_constant_override("separation", 14)
			head_line.add_child(_heading(heading, accent))
			badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			head_line.add_child(badge)
			box.add_child(head_line)
	else:
		# 遠征の記録：見出しの横に「団のデータ」（この団を作れるデータを見る・写す）
		var head_row:= HBoxContainer.new()
		head_row.add_theme_constant_override("separation", 12)
		var head:= _heading(heading, accent)
		head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head_row.add_child(head)
		var data_button:= _reveal_button(L.t("run_end.kit.data"))
		data_button.name = "KitDataButton"
		data_button.tooltip_text = L.t("run_end.kit.data_tip")
		data_button.pressed.connect(func(): TeamData.open(screen, kit))
		head_row.add_child(data_button)
		box.add_child(head_row)

	var rows:= VBoxContainer.new()
	rows.name = "KitRows"
	rows.add_theme_constant_override("separation", KIT_ROW_GAP)
	box.add_child(_scroll(rows))
	# 人数が少ないほど札を大きく見せる（6人でも縦に収まる大きさまで）
	var ratio:= clampf((float(kit.get("rows_height", KIT_ROWS_HEIGHT)) / maxf(team.size(), 1.0) - KIT_ROW_GAP) / CardView.SIZE.y, float(kit.get("card_min", KIT_CARD_MIN)), KIT_CARD_MAX)
	var used:= {}
	for one in team:
		var mine: Array = []
		for i in deck.size():
			if not used.has(i) and _kit_owns(one, deck[i]):
				mine.append(deck[i])
				used[i] = true
		rows.add_child(_kit_merc_row(one, mine, screen, ratio))
	if team.is_empty():
		rows.add_child(_wrapped(L.t("run_end.kit.no_team"), 15, SUB_COLOR))
	# 持ち主の分からない札（古い記録など）は、最後にまとめる
	var rest: Array = []
	for i in deck.size():
		if not used.has(i):
			rest.append(deck[i])
	if not rest.is_empty():
		var flow:= HFlowContainer.new()
		flow.name = "KitRest"
		flow.add_theme_constant_override("h_separation", 4)
		flow.add_theme_constant_override("v_separation", 4)
		for entry in rest:
			var shown:= _kit_card_view(entry, screen, ratio, true)
			if shown != null:
				flow.add_child(shown)
		rows.add_child(flow)

	# 賭け試合・友人戦の団の中身：道具袋と備品の代わりに、持っていく遺物を並べる
	if kit.has("relics"):
		var relic_row:= HFlowContainer.new()
		relic_row.name = "KitRelics"
		relic_row.add_theme_constant_override("h_separation", 6)
		relic_row.add_theme_constant_override("v_separation", 4)
		box.add_child(relic_row)
		var relics: Array = Array(kit["relics"])
		relic_row.add_child(_kit_small_head(L.t("run_end.kit.relics", { "count": relics.size() })))
		for id in relics:
			relic_row.add_child(_kit_relic(String(id)))
		return panel
	var pouch: Array = Array(kit.get("pouch", [])).filter(func(id): return Pouch.ITEMS.has(String(id)))
	var supplies: Array = Array(kit.get("supplies", [])).filter(func(id): return Supplies.SUPPLIES.has(String(id)))
	var goods:= HFlowContainer.new()
	goods.name = "KitGoods"
	goods.add_theme_constant_override("h_separation", 4)
	goods.add_theme_constant_override("v_separation", 4)
	box.add_child(goods)
	goods.add_child(_kit_small_head(L.t("run_end.kit.pouch", { "count": pouch.size() })))
	for id in pouch:
		goods.add_child(Icons.chip(String(Pouch.ITEMS[id]["icon"]), L.t("pouch.chip.title", { "grade": Grades.grade_name(Pouch.grade(id)), "name": Pouch.item_name(id) }),
			Pouch.text(id), KIT_CHIP, Grades.SHAPES.get(Pouch.grade(id), Grades.SHAPES[Grades.COMMON]), Pouch.color(id)))
	var gap:= Control.new()
	gap.custom_minimum_size = Vector2(14, 1)
	goods.add_child(gap)
	goods.add_child(_kit_small_head(L.t("run_end.kit.supplies", { "count": supplies.size() })))
	for id in supplies:
		goods.add_child(Icons.chip(id, L.t("supply.chip_title", { "grade": Supplies.grade_label(id), "name": Supplies.supply_name(id) }), Supplies.text_with_flavor(id), KIT_CHIP,
			Supplies.RARITY_SHAPES[Supplies.CURSE] if Supplies.is_curse(id) else Grades.SHAPES[Grades.of_supply(id)], Supplies.grade_color(id)))
	return panel


# 団の中身を「デッキと装備」と同じ形（1人1行）で出す。賭け試合・友人戦の団の詳細で、自分の団にも相手の団にも使う。
# relics を渡すと、いちばん下に道具袋・備品の代わりに遺物を並べる。
static func team_sheet(mercs: Array, relics: Array, origin: String, difficulty: int, screen: Control, accent: Color = GOLD_COLOR, rows_height: float = KIT_ROWS_HEIGHT) -> Control:
	var kit:= capture_kit(mercs)
	kit["rows_height"] = rows_height
	kit["card_min"] = minf(KIT_CARD_MIN, (rows_height / 6.0 - KIT_ROW_GAP) / CardView.SIZE.y)
	kit["relics"] = relics.duplicate()
	kit["origin"] = origin
	kit["difficulty"] = difficulty
	kit.erase("pouch")
	kit.erase("supplies")
	var sheet:= _make_kit({ "kit": kit }, screen, accent)
	# 外側でスクロールさせるので、行の中のスクロールは止めて、全員の行の高さをそのまま持たせる
	var rows:= sheet.find_child("KitRows", true, false)
	if rows != null and rows.get_parent() is ScrollContainer:
		(rows.get_parent() as ScrollContainer).vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	return sheet


static func _kit_relic(id: String) -> Control:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	if Equipment.ITEMS.has(id):
		row.add_child(Grades.item_chip(id, KIT_CHIP))
	elif Supplies.SUPPLIES.has(id):
		row.add_child(Icons.chip(id, Supplies.relic_name(id), Supplies.text_with_flavor(id), KIT_CHIP, Grades.SHAPES[Grades.of_supply(id)], Supplies.grade_color(id)))
	var name_label:= UI.make_label(Supplies.relic_name(id), 13)
	name_label.add_theme_color_override("font_color", SUB_COLOR)
	name_label.tooltip_text = Supplies.text_with_flavor(id) if Supplies.SUPPLIES.has(id) else Equipment.describe_with_flavor(id)
	name_label.mouse_filter = Control.MOUSE_FILTER_PASS
	name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(name_label)
	return row


# この札はこの兵のものか（新しい記録は番号で、古い記録は名前で見分ける）
static func _kit_owns(one: Dictionary, entry: Dictionary) -> bool:
	if one.has("who") and entry.has("who"):
		return int(one["who"]) == int(entry["who"])
	return String(entry.get("owner", "")) == String(one.get("name", ""))


static func _kit_small_head(text: String) -> Label:
	var head:= UI.make_label(text, 14)
	head.add_theme_color_override("font_color", SUB_COLOR)
	head.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return head



static func _kit_merc_row(one: Dictionary, cards: Array = [], screen: Control = null, ratio: float = KIT_CARD_MAX) -> Control:
	var dead: bool = one.get("dead", false)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.name = "KitMerc"
	var face:= _portrait(String(one.get("type_id", "")), int(one.get("look", 0)), String(one.get("notable", "")), KIT_FACE, String(one.get("image", "")))
	if dead:
		face.modulate = Color(0.6, 0.6, 0.6, 0.8)
	row.add_child(face)
	var lines:= VBoxContainer.new()
	lines.add_theme_constant_override("separation", 0)
	lines.custom_minimum_size.x = KIT_INFO_WIDTH
	lines.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(lines)

	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	lines.add_child(top)
	var name_label:= _left(UI.make_label(_called_of(one) + (L.t("run_end.kit.fallen_mark") if dead else ""), 15))
	name_label.name = "KitName"
	name_label.custom_minimum_size.x = KIT_NAME_WIDTH
	UI.fit_text(name_label, 15, 11)
	if dead:
		name_label.add_theme_color_override("font_color", FALLEN_COLOR)
	top.add_child(name_label)
	top.add_child(UI.make_job_line(_job_of(one), int(one.get("tier", 1)), 13, FALLEN_COLOR if dead else SUB_COLOR))
	var path_id:= String(one.get("path", ""))
	if Paths.PATHS.has(path_id):
		top.add_child(Paths.chip(path_id, 18))
	# 1行目の右に技、2行目に装備と特技（2行に収めて、6人でも縦に入るように）
	var technique:= String(one.get("technique", ""))
	var known_tech:= Techniques.TECHNIQUES.has(technique)
	var tech_label:= _left(UI.make_label(L.t("run_end.kit.technique", { "name": Techniques.technique_name(technique) }) if known_tech else L.t("run_end.kit.no_technique"), 13))
	tech_label.name = "KitTech"
	tech_label.add_theme_color_override("font_color", SUB_COLOR)
	tech_label.custom_minimum_size.x = 150
	UI.fit_text(tech_label, 13, 11)
	if known_tech:
		tech_label.tooltip_text = Techniques.technique_summary(technique)
		tech_label.mouse_filter = Control.MOUSE_FILTER_PASS
	top.add_child(tech_label)

	var gear:= HBoxContainer.new()
	gear.add_theme_constant_override("separation", 6)
	lines.add_child(gear)
	for slot in Equipment.SLOTS:
		var piece:= _kit_gear(String(one.get(slot, "")), String(one.get(slot + "_heir", "")), slot)
		piece.size_flags_horizontal = Control.SIZE_FILL
		piece.custom_minimum_size.x = KIT_GEAR_WIDTH
		gear.add_child(piece)
	var path_perk:= String(one.get("path_perk", ""))
	if Perks.PERKS.has(path_perk):
		gear.add_child(Perks.chip(path_perk, 20, true, int(one.get("tier", 1))))
	for perk in one.get("perks", []):
		if Perks.PERKS.has(String(perk)) and String(perk) != path_perk:
			gear.add_child(Perks.chip(String(perk), 20, false, int(one.get("tier", 1))))
	# HP・装甲・恒久的な強化（新しい記録だけ）
	if one.has("max_hp"):
		var stats_text:= L.t("run_end.kit.stats", { "hp": int(one.get("hp", 0)), "max": int(one["max_hp"]), "armor": int(one.get("max_armor", 0)) })
		var ups: Dictionary = one.get("upgrades", {}) if one.get("upgrades") is Dictionary else {}
		var up_lines:= TeamData.upgrade_texts(ups)
		var stats_label:= _left(UI.make_label(stats_text, 13))
		stats_label.name = "KitStats"
		stats_label.add_theme_color_override("font_color", FALLEN_COLOR if dead else SUB_COLOR)
		stats_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		stats_label.clip_text = true
		stats_label.tooltip_text = stats_text
		stats_label.mouse_filter = Control.MOUSE_FILTER_PASS
		# HP・装甲の右（鎧の列の下）に、恒久的な強化を並べる
		var stats_row:= HBoxContainer.new()
		stats_row.name = "KitStatsRow"
		stats_row.add_theme_constant_override("separation", KIT_GEAR_GAP)
		stats_label.custom_minimum_size.x = KIT_GEAR_WIDTH
		stats_row.add_child(stats_label)
		lines.add_child(stats_row)
		# 恒久的な強化（鍛錬・最大HPの上乗せなど）。無ければ「なし」
		var up_text:= L.t("run_end.kit.upgrades", { "list": L.t("battle.sep.comma").join(up_lines) if not up_lines.is_empty() else L.t("run_end.kit.no_upgrades") })
		var up_label:= _left(UI.make_label(up_text, 13))
		up_label.name = "KitUpgrades"
		up_label.add_theme_color_override("font_color", FALLEN_COLOR if dead else (Color(0.95, 0.8, 0.5) if not up_lines.is_empty() else SUB_COLOR))
		up_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		up_label.clip_text = true
		up_label.tooltip_text = up_text
		up_label.mouse_filter = Control.MOUSE_FILTER_PASS
		up_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		up_label.custom_minimum_size.x = KIT_INFO_WIDTH - KIT_GEAR_WIDTH - KIT_GEAR_GAP
		stats_row.add_child(up_label)

	# その兵の札（同じ札は「×枚数」でまとめる）
	var hand:= HBoxContainer.new()
	hand.name = "KitHand"
	hand.add_theme_constant_override("separation", 3)
	hand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(hand)
	var count:= 0
	for entry in cards:
		count += int(entry.get("count", 1))
		var shown:= _kit_card_view(entry, screen, ratio, false)
		if shown != null:
			hand.add_child(shown)
	var tally:= UI.make_label(L.t("run_end.kit.card_count", { "count": count }), 13)
	tally.name = "KitCount"
	tally.add_theme_color_override("font_color", FALLEN_COLOR if dead else SUB_COLOR)
	tally.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hand.add_child(tally)
	return row



static func _kit_gear(id: String, heir_name: String, slot: String) -> Control:
	var box:= HBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.custom_minimum_size.x = 190
	var known:= id != "" and Equipment.ITEMS.has(id)
	if known:
		box.add_child(Grades.item_chip(id, 18))
	var shown_name: String = (heir_name if heir_name != "" else Equipment.item_name(id)) if known else L.t("camp.none")
	var name_label:= _left(UI.make_label("%s: %s" % [Equipment.slot_name(slot), shown_name], 13))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.custom_minimum_size.x = 80
	UI.fit_text(name_label, 13, 11)
	if known:
		name_label.add_theme_color_override("font_color", Grades.color(Grades.of_item(id)))
		name_label.tooltip_text = "%s\n%s" % [shown_name, Equipment.describe_with_flavor(id)]
		name_label.mouse_filter = Control.MOUSE_FILTER_PASS
	else:
		name_label.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(name_label)
	return box



static func _kit_card_view(entry: Dictionary, screen: Control, ratio: float = DeckView.RATIO, show_owner: bool = true) -> Control:
	var card:= kit_card(entry)
	if card == null:
		return null
	var tier:= int(entry.get("tier", 1))
	var block_add:= int(entry.get("block_add", 0))
	var shown_damage: int = int(entry.get("hit", -1)) if card.damage > 0 else -1
	var shown_block:= func(base: int) -> int: return card.scaled(base, tier) + block_add
	var column:= VBoxContainer.new()

	column.add_theme_constant_override("separation", 5)
	if show_owner:
		var owner_label:= UI.make_label(MercTypes.shown_name(String(entry.get("owner", ""))), 12)
		owner_label.name = "KitOwner"
		owner_label.add_theme_color_override("font_color", FALLEN_COLOR if entry.get("dead", false) else Color(0.5, 0.8, 1.0))
		owner_label.custom_minimum_size.x = CardView.SIZE.x * ratio
		owner_label.clip_text = true
		column.add_child(owner_label)
	var small:= CardView.make_small(card, tier, ratio, shown_damage, shown_block)
	small.mouse_filter = Control.MOUSE_FILTER_STOP
	small.tooltip_text = ""
	column.add_child(small)
	small.mouse_entered.connect(DeckView._show_zoom.bind(screen, small, card, tier, shown_damage, shown_block))
	small.mouse_exited.connect(DeckView._hide_zoom.bind(screen))

	if entry.get("crown", false):
		var crown:= TextureRect.new()
		crown.name = "CrownMark"
		crown.texture = Icons.texture("crown_stunning")
		crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		crown.custom_minimum_size = Vector2(18, 18)
		crown.position = Vector2(CardView.SIZE.x * ratio - 20, 2)
		crown.mouse_filter = Control.MOUSE_FILTER_PASS
		crown.tooltip_text = L.t("crown.ally.stunning.mark")
		small.add_child(crown)

	var marks:= 0
	for fitting_id in [card.fitting, card.fitting2]:
		if fitting_id == "":
			continue
		var mark:= DeckView.fitted_chip(fitting_id)
		mark.name = "FittedMark" if marks == 0 else "FittedMark2"
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# 小さい札でも仕込みの印が見えるよう、印は縮めすぎない
		var shrink:= clampf(ratio / DeckView.RATIO, KIT_FIT_MIN / DeckView.FITTED_MARK_SIZE, 1.0)
		mark.scale = Vector2(shrink, shrink)
		mark.position = Vector2(2 + marks * (DeckView.FITTED_MARK_SIZE + 2) * shrink, CardView.SIZE.y * ratio - (DeckView.FITTED_MARK_SIZE + 2) * shrink)
		small.add_child(mark)
		marks += 1
	if marks > 0:
		for corner_name in ["FittingChip", "FittingChip2"]:
			var corner:= small.find_child(corner_name, true, false)
			if corner != null:
				corner.hide()
	var count:= int(entry.get("count", 1))
	if count > 1:
		var times:= UI.make_label("×%d" % count, 16 if ratio >= DeckView.RATIO else 13)
		times.add_theme_color_override("font_color", GOLD_COLOR)
		times.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
		times.add_theme_constant_override("outline_size", 5)
		times.mouse_filter = Control.MOUSE_FILTER_IGNORE
		times.position = CardView.SIZE * ratio - (Vector2(34, 26) if ratio >= DeckView.RATIO else Vector2(26, 20))
		small.add_child(times)
	return column
