class_name Icons
extends RefCounted












const DIR:= "res://images/icons/"

const PLAIN:= ""
const ROUND:= "round"
const DIAMOND:= "diamond"
const SQUARE:= "square"


static var _cache:= {}

static var missing:= {}



static func texture(id: String) -> Texture2D:
	if not _cache.has(id):
		var found: Texture2D = null
		for extension in ["svg", "png"]:
			var path:= "%s%s.%s" % [DIR, id, extension]
			if found == null and ResourceLoader.exists(path):
				found = load(path)
		# 道ごとの備品（sup_path_…）は絵が無いので、その道の印を出す（頭文字だけの札にしない）
		if found == null and id.begins_with("sup_path_"):
			found = texture(id.trim_prefix("sup_"))
		_cache[id] = found
	return _cache[id]




static func chip(id: String, title: String, text: String = "", size: int = 20, shape: String = PLAIN,
		color: Color = Color.WHITE) -> Chip:
	var icon:= Chip.new()
	icon.picture = texture(id)
	if icon.picture == null and id != "":
		missing[id] = title
	icon.letter = title.substr(0, 1)
	icon.shape = shape
	icon.color = color

	icon.custom_minimum_size = Vector2(UI.px(size), UI.px(size))
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	icon.mouse_filter = Control.MOUSE_FILTER_PASS
	icon.tooltip_text = title if text == "" else "%s\n%s" % [title, text]

	if text != "":
		icon.set_meta("detail", { "kind": "info", "title": title, "text": text, "icon": id })
	return icon




static func number(id: String, title: String, value: String, text: String = "", size: int = 20, font_size: int = 16,
		color: Color = Color.WHITE) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.tooltip_text = title if text == "" else "%s\n%s" % [title, text]
	if text != "":
		row.set_meta("detail", { "kind": "info", "title": title, "text": text, "icon": id })
	var icon:= chip(id, title, text, size)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var label:= Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", UI.fs(font_size))
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	return row




static func merc_marks(merc: Merc, size: int = 20, with_background: bool = true) -> Array:
	var marks:= []

	if merc.crown != "":
		marks.append(Crowns.ally_chip(merc.crown, merc.tier, size))
	if with_background and merc.background != "":
		var about: String = Backgrounds.describe(merc.background, merc.tier)
		marks.append(chip("bg_" + merc.background, L.t("icons.background_head") + Backgrounds.background_name(merc.background), about.get_slice(": ", 1), size,
			SQUARE, Color(0.75, 0.8, 0.9)))
	if merc.undead:
		marks.append(chip("undead", L.t("icons.undead"), L.t("dead452.icons.undead_tip"), size, SQUARE, Color(0.85, 0.85, 0.75)))


	if merc.kin == DeadBand.NECRO_KIN:
		marks.append(DeadBand.soul_chip(merc, size))
	elif Merc.kin_line(merc.kin) != "":
		marks.append(chip("kin_" + merc.kin, L.t("merc.kin." + merc.kin + ".name"), L.t("merc.kin." + merc.kin + ".text"), size, SQUARE, Color(0.62, 0.85, 0.45)))
	if Notables.has(merc.notable):
		marks.append(Notables.chip(merc.notable, size))

	var trait_chips: Array = Traits.chips(merc.traits, size)
	for i in trait_chips.size():
		if i < merc.traits.size():
			trait_chips[i].set_meta("spent_of", ["trait", merc.traits[i]])
	marks.append_array(trait_chips)


	var drill_counts:= {}
	for kind in merc.drills:
		drill_counts[kind] = int(drill_counts.get(kind, 0)) + 1
	for kind in drill_counts:
		var drill_mark:= chip("drill_" + kind, L.t("icons.drill_title", { "name": Merc.drill_name(kind) }), L.t("icons.drill_tip", { "about": Merc.drill_about(kind), "chosen": merc.drill_text() }),
			size - 4, ROUND, Color(1.0, 0.85, 0.3))

		drill_mark.set_meta("drill", kind)
		counted(drill_mark, int(drill_counts[kind]))
		marks.append(drill_mark)
	if merc.path != "":

		marks.append(Paths.merc_chip(merc, size))
		for perk_id in merc.all_perks():
			var perk_chip: Control = Perks.chip(perk_id, size, perk_id == merc.path_perk(), merc.tier)
			perk_chip.set_meta("spent_of", ["perk", perk_id])
			marks.append(perk_chip)
	return marks



static func counted(mark: Chip, count: int) -> Chip:
	mark.count = count
	if count > 1:
		var side: float = mark.custom_minimum_size.y

		mark.custom_minimum_size.x = side + 4.0 + side * 0.72 * (1.0 + 0.6 * str(count).length())
	return mark



static func row(chips: Array) -> HFlowContainer:
	var flow:= HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 3)
	flow.add_theme_constant_override("v_separation", 2)
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for one in chips:
		flow.add_child(one)
	return flow






const RICH_WORDS:= [["日当", "wage"], ["戦功", "merit"], ["HP", "hp"], ["休息地", "map_rest"], ["町", "map_town"]]

const RICH_WORDS_KO:= [["일당", "wage"], ["전공", "merit"], ["HP", "hp"], ["휴식처", "map_rest"], ["마을", "map_town"]]

const RICH_WORDS_ZH:= [["日薪", "wage"], ["战功", "merit"], ["HP", "hp"], ["休息地", "map_rest"], ["城镇", "map_town"]]

const RICH_WORDS_EN:= [["Wages", "wage"], ["Wage", "wage"], ["wages", "wage"], ["wage", "wage"], ["Merit", "merit"], ["HP", "hp"], ["Rest Site", "map_rest"], ["Town", "map_town"]]

static func rich(text: String, size: int = 18, only_gold: bool = false) -> String:
	var result:= text.replace("[", "[lb]")

	result = UI.tint_bad(result)
	result = result.replace(SKULL_MARK, "\u0001%s\u0002" % SKULL_ICON)

	result = gold_word().sub(result, "\u0001gold\u0002", true)

	if L.lang == "en":
		result = _gold_after().sub(result, "\u0001gold\u0002$1", true)
	elif L.lang == "ko":
		result = _gold_after_ko().sub(result, "\u0001gold\u0002$1", true)
	elif L.lang == "zh":
		result = _gold_after_zh().sub(result, "\u0001gold\u0002$1", true)
	if not only_gold:
		if L.lang == "zh":
			for entry in RICH_WORDS_ZH:
				result = result.replace(entry[0], "\u0001%s\u0002%s" % [entry[1], entry[0]])
		elif L.lang == "ko":
			for entry in RICH_WORDS_KO:
				result = result.replace(entry[0], "\u0001%s\u0002%s" % [entry[1], entry[0]])
		elif L.lang == "en":
			for entry in RICH_WORDS_EN:
				result = RegEx.create_from_string("(?<![\\w\u0001\u0002])%s\\b" % entry[0]).sub(result, "\u0001%s\u0002%s" % [entry[1], entry[0]], true)
		else:
			for entry in RICH_WORDS:
				result = result.replace(entry[0], "\u0001%s\u0002%s" % [entry[1], entry[0]])
	var mark:= RegEx.create_from_string("\u0001(\\w+)\u0002")
	for found in mark.search_all(result):
		var path:= "%s%s.png" % [DIR, found.get_string(1)]
		result = result.replace(found.get_string(0), "[img=%dx%d]%s[/img]" % [UI.px(size), UI.px(size), path] if ResourceLoader.exists(path) else "")
	return result



static var _gold_word: RegEx = null
static var _gold_word_en: RegEx = null
static var _gold_after_en: RegEx = null
static var _gold_word_ko: RegEx = null
static var _gold_after_ko_re: RegEx = null
static var _gold_word_zh: RegEx = null
static var _gold_after_zh_re: RegEx = null
static func gold_word() -> RegEx:
	if L.lang == "zh":
		if _gold_word_zh == null:
			_gold_word_zh = RegEx.create_from_string("金币 ?(?=[0-9＋−+\\-])")
		return _gold_word_zh
	if L.lang == "ko":
		if _gold_word_ko == null:
			_gold_word_ko = RegEx.create_from_string("골드 ?(?=[0-9＋−+\\-])")
		return _gold_word_ko
	if L.lang == "en":
		if _gold_word_en == null:
			_gold_word_en = RegEx.create_from_string("\\bGold ?(?=[0-9＋−+\\-])")
		return _gold_word_en
	if _gold_word == null:
		_gold_word = RegEx.create_from_string("(?<![\\x{4E00}-\\x{9FFF}])金[  ]?(?=[0-9＋−+\\-])")
	return _gold_word



static func _gold_after() -> RegEx:
	if _gold_after_en == null:
		_gold_after_en = RegEx.create_from_string("([0-9]+) gold\\b")
	return _gold_after_en



static func _gold_after_ko() -> RegEx:
	if _gold_after_ko_re == null:
		_gold_after_ko_re = RegEx.create_from_string("([0-9]+) ?골드")
	return _gold_after_ko_re



static func _gold_after_zh() -> RegEx:
	if _gold_after_zh_re == null:
		_gold_after_zh_re = RegEx.create_from_string("([0-9]+) ?金币")
	return _gold_after_zh_re



static func has_gold(text: String) -> bool:
	return gold_word().search(text) != null or (L.lang == "en" and _gold_after().search(text) != null) \
		or (L.lang == "ko" and _gold_after_ko().search(text) != null) \
		or (L.lang == "zh" and _gold_after_zh().search(text) != null)



const SKULL_MARK:= "☠"
const SKULL_ICON:= "skull"



static func skulls(count: int, size: int = 20) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.name = "Skulls"
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in count:
		var picture:= TextureRect.new()
		picture.texture = texture(SKULL_ICON)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(UI.px(size), UI.px(size))
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(picture)
	return row



static func skull_label(text: String, font_size: int = 20, color: Color = Color.WHITE) -> Control:
	if not text.contains(SKULL_MARK):
		var plain:= UI.make_label(text, font_size)
		if color != Color.WHITE:
			plain.add_theme_color_override("font_color", color)
		return plain
	var label:= RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.add_theme_font_size_override("normal_font_size", UI.fs(font_size))
	label.add_theme_color_override("default_color", color)
	label.text = rich(text, font_size + 2, true)
	return label




static func rich_label(text: String, font_size: int = 16, color: Color = Color.WHITE, center: bool = true, icon_size: int = 0) -> RichTextLabel:
	var label:= RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("normal_font_size", UI.fs(font_size))
	label.add_theme_color_override("default_color", color)
	var body:= rich(text, icon_size if icon_size > 0 else font_size + 2, true)
	label.text = "[center]%s[/center]" % body if center else body
	return label


static func set_number(row: HBoxContainer, value: String) -> void:
	(row.get_child(1) as Label).text = value



class Chip extends Control:
	var picture: Texture2D
	var letter:= ""
	var shape:= ""
	var color:= Color.WHITE

	var tip_maker: Callable

	var count:= 0

	func _get_tooltip(_at_position: Vector2) -> String:
		if tip_maker.is_valid():
			var made: String = tip_maker.call()
			if made != "":
				return made
		return tooltip_text

	func _draw() -> void:

		var side:= size if count <= 1 else Vector2(size.y, size.y)
		if count > 1:
			var number_font:= get_theme_default_font()
			var number_size:= maxi(int(size.y * 0.72), 9)
			var number_y:= size.y / 2 + (number_font.get_ascent(number_size) - number_font.get_descent(number_size)) / 2
			draw_string_outline(number_font, Vector2(size.y + 1, number_y), "×%d" % count, HORIZONTAL_ALIGNMENT_LEFT, -1, number_size, 3, Color(0, 0, 0, 0.8))
			draw_string(number_font, Vector2(size.y + 1, number_y), "×%d" % count, HORIZONTAL_ALIGNMENT_LEFT, -1, number_size, color)
		var box:= Rect2(Vector2.ZERO, side)
		var center:= side / 2
		var radius:= minf(side.x, side.y) / 2 - 1
		match shape:
			Icons.ROUND:
				draw_circle(center, radius, Color(color, 0.22))
				draw_arc(center, radius, 0, TAU, 32, color, 1.5, true)
			Icons.DIAMOND:
				var points:= PackedVector2Array([center + Vector2(0, -radius - 1), center + Vector2(radius + 1, 0),
					center + Vector2(0, radius + 1), center + Vector2(-radius - 1, 0)])
				draw_colored_polygon(points, Color(color, 0.22))
				points.append(points[0])
				draw_polyline(points, color, 1.5, true)
			Icons.SQUARE:
				draw_rect(box.grow(-1), Color(color, 0.22))
				draw_rect(box.grow(-1), color, false, 1.5)
			"grade_common", "grade_good", "grade_fine", "grade_rare", "grade_master", "grade_relic":
				_draw_grade(box.grow(-1))

		var inset:= 0.0 if shape == Icons.PLAIN else side.x * (0.2 if shape == Icons.DIAMOND else 0.12)
		if picture != null:
			draw_texture_rect(picture, box.grow(-inset), false)
		else:

			if shape == Icons.PLAIN:
				draw_rect(box.grow(-1), Color(color, 0.18))
				draw_rect(box.grow(-1), Color(color, 0.7), false, 1.0)
			var font:= get_theme_default_font()
			var font_size:= int(side.y * (0.5 if shape == Icons.DIAMOND else 0.62))
			var ascent:= font.get_ascent(font_size)
			var descent:= font.get_descent(font_size)
			draw_string(font, Vector2(0, center.y + (ascent - descent) / 2), letter, HORIZONTAL_ALIGNMENT_CENTER, side.x, font_size, color)




	func _draw_grade(box: Rect2) -> void:
		var frame:= StyleBoxFlat.new()
		frame.bg_color = Color(color, 0.2)
		frame.border_color = color
		frame.set_border_width_all(2 if shape != "grade_common" else 1)
		match shape:
			"grade_common":
				frame.set_corner_radius_all(int(box.size.x * 0.22))
			"grade_fine":
				frame.set_corner_radius_all(0)
			"grade_good":

				frame.set_corner_radius_all(int(box.size.x * 0.12))
				frame.corner_detail = 1
			_:

				frame.set_corner_radius_all(int(box.size.x * 0.28))
				frame.corner_detail = 1
		draw_style_box(frame, box)
		if shape == "grade_fine":

			var dot:= maxf(box.size.x * 0.16, 3.0)
			for corner in [box.position, box.position + Vector2(box.size.x - dot, 0), box.position + Vector2(0, box.size.y - dot), box.end - Vector2(dot, dot)]:
				draw_rect(Rect2(corner, Vector2(dot, dot)), color)
		if shape == "grade_relic":

			var w:= box.size.x
			var h:= box.size.y
			var crack:= PackedVector2Array([box.position + Vector2(w * 0.62, -1), box.position + Vector2(w * 0.5, h * 0.3),
				box.position + Vector2(w * 0.64, h * 0.5), box.position + Vector2(w * 0.42, h * 0.74), box.position + Vector2(w * 0.5, h + 1)])
			draw_polyline(crack, Color(0.05, 0.03, 0.03, 0.95), maxf(w * 0.09, 2.5), true)
			draw_polyline(crack, color, maxf(w * 0.03, 1.0), true)
		if shape == "grade_master":

			var mid:= box.position.x + box.size.x / 2
			var top:= box.position.y
			var wide:= box.size.x * 0.26
			var tall:= box.size.y * 0.2
			draw_colored_polygon(PackedVector2Array([Vector2(mid - wide, top + tall), Vector2(mid - wide, top - 1), Vector2(mid - wide / 2, top + tall * 0.55),
				Vector2(mid, top - 2), Vector2(mid + wide / 2, top + tall * 0.55), Vector2(mid + wide, top - 1), Vector2(mid + wide, top + tall)]), color)



static func line(icon: Control, text: String, font_size: int = 14, color: Color = Color.WHITE) -> HBoxContainer:
	var box:= HBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	box.add_child(icon)

	if has_gold(text) or text.contains(SKULL_MARK):
		var rich_text:= rich_label(UI.glue(text), font_size, color, false)
		rich_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_child(rich_text)
		return box
	var label:= Label.new()

	label.text = UI.glue(text)
	label.add_theme_font_size_override("font_size", UI.fs(font_size))
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	UI.avoid_orphan(label, font_size - 2)
	box.add_child(label)
	return box



static func short_line(icon: Control, text: String, full: String, font_size: int = 14, color: Color = Color.WHITE, part_name: String = "") -> HBoxContainer:
	var box:= HBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	if part_name != "":
		box.name = part_name
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.tooltip_text = full
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(icon)
	var label:= Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", UI.fs(font_size))
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(label)
	return box




static func merc_lines(merc: Merc, size: int = 20, font_size: int = 14) -> Array:
	var lines:= []
	var marks:= merc_marks(merc, size)
	var drill_done:= false
	for mark in marks:

		if mark.has_meta("drill"):
			if not drill_done:
				drill_done = true
				lines.append(_drill_line(merc, size, font_size))
			mark.free()
			continue

		var title: String = mark.tooltip_text.get_slice("\n", 0)
		for word in [L.t("icons.strip_good"), L.t("icons.strip_bad"), L.t("icons.strip_path"), L.t("icons.background_head")]:
			title = title.replace(word, "")
		var text: String = mark.tooltip_text.substr(mark.tooltip_text.find("\n") + 1) if "\n" in mark.tooltip_text else ""

		lines.append(UI.icon_row({ "icon": mark, "name": title, "text": text, "color": NAME_COLOR, "tip": mark.tooltip_text }, 0.0, font_size, size))
	for id in merc.gear():
		var picture:= TextureRect.new()
		picture.texture = Equipment.icon(id)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(size, size)
		lines.append(UI.icon_row({ "icon": picture, "name": L.t("icons.gear_name", { "item_name": Equipment.item_name(id), "grade_name": Grades.grade_name(Grades.of_item(id)) }),
			"text": L.t("icons.sep").join(Equipment.effects(id)), "color": Grades.color(Grades.of_item(id)) }, 0.0, font_size, size))

	var partner:= Remake.partner_line(merc.path)
	if partner != "":
		lines.append(UI.icon_row({ "icon": chip("partner", L.t("remake.partner_title"), partner, size), "name": L.t("remake.partner_title"), "text": partner, "color": NAME_COLOR }, 0.0, font_size, size))
	return lines



const NAME_COLOR:= Color(1.0, 0.86, 0.55)



static func _drill_line(merc: Merc, size: int, font_size: int) -> Control:
	var icons:= HBoxContainer.new()
	icons.add_theme_constant_override("separation", 1)
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var effects: PackedStringArray = []
	for kind in Merc.DRILLS:
		if kind in merc.drills:
			icons.add_child(chip("drill_" + kind, L.t("icons.drill_title", { "name": Merc.drill_name(kind) }), Merc.drill_about(kind), size - 4, ROUND, Color(1.0, 0.85, 0.3)))
			effects.append(L.t("icons.drill_effect", { "name": Merc.drill_name(kind), "about": Merc.drill_about(kind) }))
	return UI.icon_row({ "icon": icons, "name": L.t("icons.drill_title", { "name": merc.drill_text() }), "text": L.t("icons.drill_effect_sep").join(effects), "color": NAME_COLOR }, 0.0, font_size, size)






static func enemy_tile(type_id: String, known: bool = true, is_front: bool = false, is_leader: bool = false, weapon: String = "",
		width: int = 92, crowns: Array = [], mirror_member: Dictionary = {}, drop: String = "", plain_crowns: Array = [], hp_scale: float = 1.0) -> PanelContainer:

	var type: Dictionary = EnemyTypes.TYPES[type_id] if mirror_member.is_empty() else Mirror.as_type(mirror_member)
	var elite: bool = not crowns.is_empty()

	var crown_list: Array = crowns if elite else plain_crowns

	var base_hp: int = int(EnemyTypes.shaped(type_id)["max_hp"]) if mirror_member.is_empty() and Enemy.armor_enabled else int(type["max_hp"])
	var base_armor: int = int(EnemyTypes.shaped(type_id)["armor"]) if mirror_member.is_empty() and Enemy.armor_enabled else int(type.get("armor", 0))
	var shown_hp: int = Crowns.elite_hp(base_hp, crowns) if elite else base_hp

	if Enemy.power_enabled:
		shown_hp = maxi(ceili(shown_hp * Enemy.power_for(int(type["tier"]), is_leader or type.get("faction", "") == "serpent")[0] * hp_scale - 0.001), 1)

		if not is_leader:
			shown_hp = (shown_hp * FactionSpoils.tough_hp_percent(String(type.get("faction", "")), int(type["tier"])) + 99) / 100

	shown_hp = (shown_hp * Run.enemy_hp_percent() + 99) / 100
	var panel:= PanelContainer.new()
	panel.custom_minimum_size.x = width
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.137, 0.108, 0.084)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(3)
	if is_leader:
		style.border_color = Color(0.85, 0.3, 0.25)
		style.set_border_width_all(2)
	if elite:
		style.border_color = Color(1.0, 0.82, 0.3)
		style.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", style)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(column)
	var picture:= TextureRect.new()
	picture.texture = load(type["image"])
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# 細いタイルでも絵が小さくなりすぎないよう、高さは最低 60
	picture.custom_minimum_size.y = maxf(width * 0.72, 60.0)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.flip_h = not mirror_member.is_empty()
	if not known:

		picture.self_modulate = Color(0.03, 0.03, 0.05)
	column.add_child(picture)

	var badges:= HBoxContainer.new()
	badges.add_theme_constant_override("separation", 1)
	badges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.add_child(badges)
	var badge_size:= 14 if width < 72 else 18
	if is_front:
		badges.add_child(chip("front", L.t("icons.front"), "", badge_size))
	if is_leader:
		badges.add_child(chip("leader", L.t("icons.leader"), "", badge_size + 2))
	if weapon != "":
		var weapon_picture:= TextureRect.new()
		weapon_picture.texture = Equipment.icon(weapon)
		weapon_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		weapon_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		weapon_picture.custom_minimum_size = Vector2(badge_size + 4, badge_size + 4)
		weapon_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badges.add_child(weapon_picture)
	elif drop != "" and known:

		badges.add_child(Fittings.drop_chip(drop, badge_size + 2))
	for badge in badges.get_children():
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_label:= Label.new()
	name_label.text = L.shown(type["name"]) if known else L.t(Calamities.UNKNOWN_NAME)


	if elite:
		name_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.3))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var name_size: int = UI.fs(12 if width >= 80 else 11)
	# 英語など：長い単語（Robber など）が途中で割れないように、いちばん長い単語が収まる大きさにする
	if L.spaced():
		for word in name_label.text.split(" ", false):
			while name_size > 9 and ThemeDB.fallback_font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, name_size).x * 1.06 > width - 10.0:
				name_size -= 1
		name_label.set_meta(UI.SMALL_OK, "細い札の名前")
	name_label.add_theme_font_size_override("font_size", name_size)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.avoid_orphan(name_label, 10)
	column.add_child(name_label)
	if known:

		var numbers:= HFlowContainer.new()
		numbers.alignment = FlowContainer.ALIGNMENT_CENTER
		numbers.add_theme_constant_override("h_separation", 4)
		numbers.add_theme_constant_override("v_separation", 0)
		numbers.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(numbers)
		if type["tier"] > 0:
			# ★は「★5」のように数字で（6体並んでも収まる）
			var stars:= Label.new()
			stars.text = "★%d" % int(type["tier"])
			stars.add_theme_font_size_override("font_size", UI.fs(12))
			stars.add_theme_color_override("font_color", Color(1.0, 0.8, 0.3))
			stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
			numbers.add_child(stars)
		var hp:= number("hp", "HP", str(shown_hp), "", 13, 12)
		hp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		numbers.add_child(hp)
		if base_armor > 0:
			var armor:= number("armor", L.t("icons.armor"), str(base_armor), "", 13, 12)
			armor.mouse_filter = Control.MOUSE_FILTER_IGNORE
			numbers.add_child(armor)
		if type.get("magic", false):
			numbers.add_child(chip("intent_phase", L.t("icons.magic"), "", 13))
		for crown_chip in Crowns.chips(crown_list, type["tier"], 16):
			crown_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			numbers.add_child(crown_chip)

		for entry in EnemyTypes.trait_entries(EnemyTypes.traits_of(type_id) if mirror_member.is_empty() else type.get("traits", {})):
			var mark:= chip(entry[0], entry[1], entry[2], 14)
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			numbers.add_child(mark)

	var about: PackedStringArray = []
	if not known:
		about.append("%s%s" % [L.t("icons.leader_tag") if is_leader else "", L.t(Calamities.UNKNOWN_NAME)])
		about.append(L.t(Calamities.UNKNOWN_HINT))
	else:
		if elite:
			about.append(L.t("icons.elite_line"))
			for crown in crowns:
				about.append(L.t("icons.crown_line", { "crown_name": Crowns.crown_name(crown), "describe": Crowns.describe(crown, type["tier"]) }))
		elif not plain_crowns.is_empty():
			about.append(L.t("icons.crowned_line"))
			for crown in plain_crowns:
				about.append(L.t("icons.crown_line", { "crown_name": Crowns.crown_name(crown), "describe": Crowns.describe(crown, type["tier"]) }))
		# 地図の下見では、攻撃の中身は出さない（名前・★・HP・装甲だけ）
		about.append(L.t("icons.foe_line", { "leader": L.t("icons.leader_tag") if is_leader else "", "name": L.shown(type["name"]), "stars": "★".repeat(type["tier"]), "hp": shown_hp, "armor": L.t("icons.foe_armor", { "armor": base_armor }) if base_armor > 0 else "", "reach": "" }).strip_edges())
		if weapon != "":
			about.append(L.t("icons.carries_plain", { "item_name": Equipment.item_name(weapon) }))
		elif drop != "":
			about.append(L.t("icons.drops_plain", { "text": Fittings.drop_short(drop) }))
		if EnemyFlavor.text(type_id) != "":
			about.append("")
			about.append(L.t("icons.flavor", { "text": EnemyFlavor.text(type_id) }))
	panel.tooltip_text = "\n".join(about)

	if known:
		panel.set_meta("detail", { "kind": "info", "title": name_label.text, "text": "\n".join(about), "texture": picture.texture })
	return panel




static func contract_view(contract: Dictionary, tile_width: int = 92, compact: bool = false) -> VBoxContainer:
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)

	var tiles:= HFlowContainer.new()
	tiles.name = "MapFoes"
	tiles.add_theme_constant_override("h_separation", 4)
	tiles.add_theme_constant_override("v_separation", 4)
	if compact:
		box.add_child(tiles)
	var rewards:= HBoxContainer.new()
	rewards.name = "MapRewards"
	rewards.add_theme_constant_override("separation", 12 if compact else 16)
	box.add_child(rewards)
	if contract.get("boss", "") == "final":

		var win_line:= line(chip("leader", L.t("icons.leader"), "", 20), L.t("icons.win_leader"))
		win_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rewards.add_child(win_line)
	else:
		if contract.has("leader"):
			rewards.add_child(chip("leader", L.t("icons.win_leader_short"), L.t("icons.win_leader_tip"), 22))
		# 「48＋45（解体）」のように1つの数としてつなげる。足す分の説明は、下線の言葉に乗せると出る
		var pay:= HBoxContainer.new()
		pay.name = "PayLine"
		pay.add_theme_constant_override("separation", 0)
		pay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rewards.add_child(pay)
		pay.add_child(number("gold", L.t("icons.pay"), str(contract["reward"]), L.t("icons.pay_tip"), 22, 18, Color(1.0, 0.85, 0.3)))

		var spoils_guess: Dictionary = FactionSpoils.estimate(contract)
		for key in ["butcher", "trophy", "grave"]:
			if int(spoils_guess[key]) > 0:
				var plus:= UI.make_label("＋%d" % int(spoils_guess[key]), 18)
				plus.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
				plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
				pay.add_child(plus)
				var extra:= UI.make_label(L.t("icons.pay_extra." + key, { "gold": spoils_guess[key] }), 15)
				extra.name = "PayExtra_" + key
				extra.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3).darkened(0.1))
				extra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				extra.mouse_filter = Control.MOUSE_FILTER_STOP
				extra.tooltip_text = L.t("icons.pay_extra_tip." + key, { "gold": spoils_guess[key] })
				extra.tooltip_text += "\n" + FactionSpoils.detail({ "butcher": "beast", "trophy": "greenskin", "grave": "undead" }[key])
				Glossary.underline(extra)
				pay.add_child(extra)
		rewards.add_child(number("merit", L.t("icons.merit"), str(contract["merit"]), L.t("icons.merit_tip"), 22, 18))

	var prizes:= []
	if contract.get("loot", "") != "":
		var loot:= TextureRect.new()
		loot.texture = Equipment.icon(contract["loot"])
		loot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		loot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		loot.custom_minimum_size = Vector2(26, 26)
		prizes.append([loot, Equipment.item_name(contract["loot"]), L.t("icons.win_item", { "item_name": Equipment.item_name(contract["loot"]), "effects": L.t("icons.sep").join(Equipment.effects(contract["loot"])) }),
			Grades.color(Grades.of_item(contract["loot"]))])

	if String(contract.get("master_gear", "")) != "":
		var master_id: String = contract["master_gear"]
		var master_chip:= Grades.item_chip(master_id, 26)
		master_chip.name = "MasterGearChip"
		prizes.append([master_chip, L.t("icons.win_master"), L.t("icons.win_master_tip", { "item_name": Equipment.item_name(master_id), "effects": L.t("icons.sep").join(Equipment.effects(master_id)) }),
			Grades.color(Grades.MASTER)])
	if contract.get("fitting", "") != "":
		prizes.append([Fittings.chip(contract["fitting"], 26), L.t("icons.fitting_name", { "fitting_name": Fittings.fitting_name(contract["fitting"]) }), L.t("icons.win_fitting", { "fitting_name": Fittings.fitting_name(contract["fitting"]), "fitting_text": Fittings.fitting_text(contract["fitting"]) }), Color.WHITE])
	for prize in prizes:
		if compact:
			var prize_line:= short_line(prize[0], L.t("icons.win_prefix") + prize[1], prize[2], 14, prize[3], "MapPrize")
			# 英語などは報酬の行が長く、右で切れるので次の行に置く
			if prize == prizes[0] and contract.get("boss", "") != "final" and not L.spaced():
				prize_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				rewards.add_child(prize_line)
			else:
				box.add_child(prize_line)
		else:
			box.add_child(line(prize[0], prize[2], 14, prize[3]))

	if contract.has("revenant"):
		var grave: Dictionary = contract["revenant"]
		var grave_text:= L.t("icons.revenant", { "name": MercTypes.shown_name(grave["name"]), "job": grave["job"], "stars": "★".repeat(grave["tier"]), "nth": grave["index"] + 1 })
		if compact:
			box.add_child(short_line(chip("rise", L.t("icons.revenant_title"), "", 20), L.t("icons.revenant_short", { "name": MercTypes.shown_name(grave["name"]) }), grave_text, 14))
		else:
			box.add_child(line(chip("rise", L.t("icons.revenant_title"), "", 20), grave_text))
	if not compact:
		box.add_child(tiles)
	var encounter: Array = contract["encounter"]
	var weapons: Dictionary = contract.get("weapons", {})

	var danger_hp: float = Enemy.DANGER_POWER[0] if not contract.has("boss") and contract.get("skulls", 0) == Contracts.DANGEROUS else 1.0
	for i in encounter.size():
		var elite: Dictionary = contract.get("elite", {})

		for more: Dictionary in contract.get("elite_more", []):
			if more["index"] == i:
				elite = more

		if Bounties.of(contract).get("index", -1) == i:
			elite = { "index": i, "crowns": ["bounty"] }
		var members: Array = contract.get("mirror", [])

		var minion_hp: float = 1.0
		if i != contract.get("leader", -1) and i >= members.size() and int(EnemyTypes.TYPES[encounter[i]].get("tier", 0)) == 0 \
		and EnemyTypes.TYPES[encounter[i]].get("faction", "") != "serpent":
			minion_hp = Enemy.minion_map_power(contract)[0]
		tiles.add_child(enemy_tile(encounter[i], not contract.has("boss") or contract.get("open", false) or Records.boss_known(encounter[i]), i == 0,
			i == contract.get("leader", -1), weapons.get(i, ""), tile_width, elite["crowns"] if elite.get("index", -1) == i else [],
			members[i] if i < members.size() else {}, contract.get("drops", {}).get(i, ""),
			contract["crowned"]["crowns"] if contract.get("crowned", {}).get("index", -1) == i else [],
			Enemy.step_power(Run.act, int(contract.get("step", 1)))[0] * danger_hp * minion_hp * Enemy.boss_fight_damp(contract)[0]))
	return box
