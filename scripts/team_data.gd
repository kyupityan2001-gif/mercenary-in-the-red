class_name TeamData
extends RefCounted
# 遠征の記録の「デッキと装備」から、その団を作れるデータ（仮の団の JSON と同じ形）を作って見せる・写す。
# data/ui2/mock_teams/team_XX.json にそのまま置けば、仮の団として出る（MockTeams が pack・upgrades・fit を読む）。

const UPGRADE_KEYS:= ["bonus_max_hp", "bonus_damage", "bonus_armor", "armor_boost", "drills", "traits", "background", "oath_mate", "oath_strength", "keystone", "proven", "kin", "crown"]


# 恒久的な強化（遠征のあいだに積んだもの）。0 や空のものは入れない
static func upgrades_of(merc: Merc) -> Dictionary:
	var found:= {}
	for key in UPGRADE_KEYS:
		var value: Variant = merc.get(key)
		if value == null:
			continue
		if (value is int and value == 0) or (value is String and value == "") or (value is Array and value.is_empty()) or (value is bool and not value):
			continue
		found[key] = value.duplicate() if value is Array else value
	return found


# 恒久的な強化を「最大HP +5」「鍛錬 突き・守り」のような短い文に（特性・種族・冠は別に出すので入れない）
static func upgrade_texts(ups: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	for key in ups:
		if key in ["traits", "kin", "crown"]:
			continue
		var value: Variant = ups[key]
		var text:= ""
		if key == "drills":
			var names: PackedStringArray = []
			for kind in Merc.DRILLS:
				var n: int = Array(value).count(kind)
				if n > 0:
					names.append(L.t("merc.drill_count", { "name": Merc.drill_name(kind), "count": n }))
			text = L.t("merc.drill_sep").join(names)
		elif value is bool:
			text = ""
		elif value is int or value is float:
			text = "+%d" % int(value)
		else:
			text = Backgrounds.background_name(str(value)) if key == "background" else MercTypes.shown_name(str(value))
		var name: String = L.t("run_end.kit.up." + String(key)) if L.has("run_end.kit.up." + String(key)) else String(key)
		lines.append(("%s %s" % [name, text]).strip_edges())
	return lines


static func data_of(kit: Dictionary) -> Dictionary:
	var deck: Array = Array(kit.get("deck", [])).filter(func(one): return one is Dictionary)
	var members: Array = []
	for one in Array(kit.get("team", [])):
		if not one is Dictionary:
			continue
		var cards: Array = []
		for entry in deck:
			if int(entry.get("who", -1)) != int(one.get("who", -2)) and String(entry.get("owner", "")) != String(one.get("name", "")):
				continue
			var path:= String(entry.get("path", ""))
			if not ResourceLoader.exists(path):
				continue
			var card:= load(path) as CardData
			for n in int(entry.get("count", 1)):
				var row:= { "id": path.get_file().get_basename(), "name": card.shown_name() }
				var fits: Array = [String(entry.get("fit", "")), String(entry.get("fit2", ""))].filter(func(f): return f != "")
				if n == 0 and not fits.is_empty():
					row["fit"] = fits
					row["fit_name"] = fits.map(func(f): return Fittings.fitting_name(f))
				if String(entry.get("keep", "")) != "":
					row["keepsake_from"] = String(entry["keep"])
				cards.append(row)
		var type_id:= String(one.get("type_id", ""))
		var technique:= String(one.get("technique", ""))
		var member:= {
			"name": String(one.get("name", "")),
			"epithet": Epithets.epithet_name(String(one.get("epithet", ""))) if String(one.get("epithet", "")) != "" else "",
			"job": type_id, "job_name": MercTypes.job_name(type_id) if MercTypes.TYPES.has(type_id) else type_id,
			"path": String(one.get("path", "")), "tier": int(one.get("tier", 1)),
			"technique": technique, "technique_name": Techniques.technique_name(technique) if technique != "" and Techniques.TECHNIQUES.has(technique) else "",
			"weapon": String(one.get("weapon", "")), "weapon_name": Equipment.item_name(String(one["weapon"])) if Equipment.ITEMS.has(String(one.get("weapon", ""))) else "",
			"armor": String(one.get("armor", "")), "armor_name": Equipment.item_name(String(one["armor"])) if Equipment.ITEMS.has(String(one.get("armor", ""))) else "",
			"perks": Array(one.get("perks", [])),
			"cards": cards,
		}
		if one.has("max_hp"):
			member["hp"] = int(one.get("hp", 0))
			member["max_hp"] = int(one["max_hp"])
			member["max_armor"] = int(one.get("max_armor", 0))
			member["upgrades"] = one.get("upgrades", {})
		if one.has("pack"):
			member["pack"] = one["pack"]
		members.append(member)
	return {
		"team_name": String(kit.get("team_name", "")), "owner": String(kit.get("owner", "")), "line": String(kit.get("line", "")),
		"origin": String(kit.get("origin", "")), "difficulty": int(kit.get("difficulty", 0)), "strength": "ふつう",
		"source": "遠征の記録の「団のデータ」から", "code_version": 1,
		"supplies": Array(kit.get("supplies", [])), "pouch": Array(kit.get("pouch", [])),
		"relics": [], "deck_size": deck.reduce(func(sum, e): return sum + int(e.get("count", 1)), 0),
		"members": members,
	}


static func text_of(kit: Dictionary) -> String:
	return JSON.stringify(data_of(kit), "  ", false)


# 読みやすい形（見出し用）：1人1行
static func summary_of(kit: Dictionary) -> String:
	var lines: PackedStringArray = []
	for member in Array(data_of(kit)["members"]):
		var line:= "%s%s　%s ★%d　技: %s　武器: %s　鎧: %s" % [member["epithet"], member["name"], member["job_name"], member["tier"],
			member["technique_name"] if member["technique_name"] != "" else "-", member["weapon_name"] if member["weapon_name"] != "" else "-", member["armor_name"] if member["armor_name"] != "" else "-"]
		if member.has("max_hp"):
			line += "　HP %d/%d　装甲 %d" % [member["hp"], member["max_hp"], member["max_armor"]]
			var ups: PackedStringArray = []
			for key in member["upgrades"]:
				var value: Variant = member["upgrades"][key]
				ups.append("%s %s" % [L.t("run_end.kit.up." + String(key)) if L.has("run_end.kit.up." + String(key)) else String(key), ("+%d" % value) if value is int or value is float else str(value)])
			if not ups.is_empty():
				line += "　強化: " + ", ".join(ups)
		lines.append(line)
		var cards: PackedStringArray = []
		for card in member["cards"]:
			cards.append(String(card["name"]) + ("［" + "・".join(card["fit_name"]) + "］" if card.has("fit_name") else ""))
		lines.append("　札: " + " / ".join(cards))
	return "\n".join(lines)


static func open(screen: Control, kit: Dictionary) -> void:
	if screen == null:
		return
	var old:= screen.get_node_or_null("TeamDataLayer")
	if old != null:
		old.queue_free()
	var layer:= Control.new()
	layer.name = "TeamDataLayer"
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	# 画面の大きさに合わせる（親の大きさに頼らない）
	var view_size:= screen.get_viewport_rect().size
	layer.top_level = true
	layer.position = Vector2.ZERO
	layer.size = view_size
	layer.z_index = 50
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	screen.add_child(layer)
	var dim:= ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.131, 0.103, 0.08)
	style.border_color = Color(1.0, 0.8, 0.4)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	panel.position = Vector2(40, 30)
	panel.size = view_size - Vector2(80, 60)
	panel.clip_contents = true
	layer.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var title:= UI.make_title(L.t("run_end.kit.data_title"), 22)
	box.add_child(title)
	var note:= UI.make_label(L.t("run_end.kit.data_note"), 18)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(note)
	var summary:= TextEdit.new()
	summary.name = "TeamDataSummary"
	summary.text = summary_of(kit)
	summary.editable = false
	summary.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	summary.custom_minimum_size = Vector2(0, 120)
	summary.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary.add_theme_font_size_override("font_size", UI.fs(18))
	box.add_child(summary)
	var text:= text_of(kit)
	var json:= TextEdit.new()
	json.name = "TeamDataJson"
	json.text = text
	json.editable = false
	json.custom_minimum_size = Vector2(0, 100)
	json.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	json.size_flags_vertical = Control.SIZE_EXPAND_FILL
	json.add_theme_font_size_override("font_size", UI.fs(18))
	box.add_child(json)
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 12)
	box.add_child(buttons)
	var status:= UI.make_label("", 18)
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(status)
	for pair in [["run_end.kit.data_copy", func():
				Transfer.copy_text(text, false)
				status.text = L.t("run_end.kit.data_copied")],
			["run_end.kit.data_save", func(): status.text = save(text)],
			["backups.close", func(): layer.queue_free()]]:
		var button:= Button.new()
		button.text = L.t(pair[0])
		button.add_theme_font_size_override("font_size", UI.fs(18))
		button.pressed.connect(pair[1])
		buttons.add_child(button)


# ファイルに書き出す。ブラウザ版はダウンロード、PC 版はユーザーフォルダに置いて、その場所を返す
static func save(text: String) -> String:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(text.to_utf8_buffer(), "team_data.json", "application/json")
		return L.t("run_end.kit.data_saved_web")
	var path:= "user://team_data_%s.json" % Time.get_datetime_string_from_system().replace(":", "").replace("-", "").replace("T", "_")
	var file:= FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return L.t("run_end.kit.data_save_failed")
	file.store_string(text)
	file.close()
	return L.t("run_end.kit.data_saved", { "path": ProjectSettings.globalize_path(path) })
