class_name BattleLog
extends RefCounted




const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const FALL_COLOR:= Color(1.0, 0.45, 0.4)
const HEAD_COLOR:= Color(1.0, 0.85, 0.3)

const ALLY_COLOR:= Color(0.45, 0.7, 1.0)
const ENEMY_COLOR:= Color(1.0, 0.5, 0.42)
const ALLY_TEXT:= Color(0.9, 0.94, 1.0)
const ENEMY_TEXT:= Color(1.0, 0.88, 0.84)
const OTHER_COLOR:= Color(0.6, 0.62, 0.7)

const LINE_ICONS:= [["log.line_icons.0.0", "skull"], ["log.line_icons.1.0", "skull"], ["log.line_icons.2.0", "deck"], ["log.line_icons.3.0", "map_chest"], ["log.line_icons.4.0", "party"],
	["log.line_icons.5.0", "block"], ["log.line_icons.6.0", "hp"], ["log.line_icons.7.0", "hp"], ["HP −", "intent_attack"], ["log.line_icons.9.0", "intent_attack"], ["log.line_icons.10.0", "armor"],
	["log.line_icons.11.0", "deck"], ["log.line_icons.12.0", "energy"], ["log.line_icons.13.0", "merit"], ["log.line_icons.14.0", "gold"], ["log.line_icons.15.0", "gold"], ["log.line_icons.16.0", "intent_attack"]]



static func line_icon(text: String) -> String:
	for entry in LINE_ICONS:

		for word in L.shown(entry[0]).split("|", false):
			if text.contains(word):
				return entry[1]

	for id in Status.INFO:
		var word: String = Status.display_name(id)
		if word != "" and (text.contains(word + " ＋") or text.contains(word + " +")) and Icons.texture(id) != null:
			return id
	return ""


var entries: Array = []


func add(turn: int, enemy_side: bool, text: String, detail: String = "", strong: bool = false) -> void:
	entries.append({ "turn": turn, "enemy": enemy_side, "text": text, "detail": detail, "strong": strong })



func open(host: Control) -> ColorRect:
	var old:= host.get_node_or_null("BattleLog")
	if old != null:
		old.queue_free()
		return null
	var overlay:= ColorRect.new()
	overlay.name = "BattleLog"
	overlay.color = Color(0, 0, 0, 0.85)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 75
	host.add_child(overlay)
	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 150)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 36)
	overlay.add_child(margin)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	box.add_child(head)
	head.add_child(UI.make_label(L.t("log.title"), 26))
	var note:= UI.make_label(Settings.guide_t("log.note"), 14)
	note.add_theme_color_override("font_color", SUB_COLOR)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_child(note)
	var close:= Button.new()
	close.text = L.t("log.close")
	close.pressed.connect(overlay.queue_free)
	head.add_child(close)
	var scroll:= ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list:= VBoxContainer.new()
	list.name = "List"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 3)
	scroll.add_child(list)
	if entries.is_empty():
		list.add_child(UI.make_label(L.t("log.empty"), 16))
	var shown_key:= ""
	for i in range(entries.size() - 1, -1, -1):
		var entry: Dictionary = entries[i]


		var key: String = entry.get("head", L.t("log.head_start") if int(entry["turn"]) <= 0 else L.t("log.head_turn", { "entry": entry["turn"], "v2": L.t("log.enemy_turn") if entry["enemy"] else L.t("log.our_turn") }))
		if key != shown_key:
			shown_key = key
			var heading:= UI.make_label(key, 16)
			heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			heading.add_theme_color_override("font_color", HEAD_COLOR)
			list.add_child(heading)
		var row:= Button.new()
		row.text = entry["text"]
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.focus_mode = Control.FOCUS_NONE
		row.add_theme_font_size_override("font_size", UI.fs(15))
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

		var side: Color = OTHER_COLOR if entry.has("head") or int(entry["turn"]) <= 0 else (ENEMY_COLOR if entry["enemy"] else ALLY_COLOR)
		for state in ["normal", "hover", "pressed"]:
			var band:= StyleBoxFlat.new()
			band.bg_color = Color(side, 0.08 if state == "normal" else 0.16)
			band.border_color = side
			band.border_width_left = 4
			band.content_margin_left = 10
			band.content_margin_right = 6
			band.content_margin_top = 2
			band.content_margin_bottom = 2
			row.add_theme_stylebox_override(state, band)
		var text_color: Color = ENEMY_TEXT if entry["enemy"] else ALLY_TEXT
		row.add_theme_color_override("font_color", text_color)
		row.add_theme_color_override("font_hover_color", Color.WHITE)
		var icon_id:= line_icon(entry["text"])
		if icon_id != "" and Icons.texture(icon_id) != null:
			row.icon = Icons.texture(icon_id)
			row.expand_icon = false
			row.add_theme_constant_override("icon_max_width", 18)
			row.add_theme_constant_override("h_separation", 8)
		if entry["strong"]:

			row.add_theme_color_override("font_color", FALL_COLOR)
			row.add_theme_color_override("font_hover_color", FALL_COLOR)
		list.add_child(row)
		if entry["detail"] != "":
			var detail:= UI.make_label(entry["detail"], 13)
			detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			detail.add_theme_color_override("font_color", SUB_COLOR)
			detail.visible = false
			list.add_child(detail)
			row.text += L.t("log.open_mark")
			row.pressed.connect(func(): detail.visible = not detail.visible)
	return overlay
