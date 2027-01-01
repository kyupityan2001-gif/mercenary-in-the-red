extends Control

# 来た所へ戻る（酒場の「砦へ」から来たら酒場、スタート画面から来たらスタート画面）
static var back_scene:= "res://title.tscn"





const BaseCamp:= preload("res://scripts/base_camp.gd")
const CodexScreen:= preload("res://scripts/codex.gd")
const RecordsScreen:= preload("res://scripts/records_screen.gd")

const DigPage:= preload("res://scripts/dig_page.gd")

const HearthView:= preload("res://scripts/hearth_view.gd")
const Ruins:= preload("res://scripts/ruins.gd")


const FIELD:= Vector2(1280, 720)
const NEW_COLOR:= Color(1.0, 0.55, 0.3)
const SUB_COLOR:= Color(0.78, 0.82, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.35)
const BLADE_COLOR:= Color(0.78, 0.55, 1.0)

const GRAVE_PAGE:= 50

const POPUP_SIZE:= Vector2(900, 560)

var hover_sound: AudioStreamPlayer
var field: Control

var popup: Control = null

var hall_detail: VBoxContainer


func _ready() -> void:
	Music.play(self, "title")
	Records.load_records()
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	_build_ui()


func _build_ui() -> void:
	theme = UI.make_theme()
	var back_color:= ColorRect.new()
	back_color.color = Color(0.1, 0.09, 0.07)
	back_color.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back_color)
	var backdrop:= TextureRect.new()
	backdrop.name = "BaseBackdrop"
	backdrop.texture = load(BaseCamp.background_path())
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	field = make_field(hover_sound, _on_building_pressed)
	center.add_child(field)

	field.add_child(_make_hearth_entrance())


	var head:= PanelContainer.new()
	head.name = "BaseHead"
	head.add_theme_stylebox_override("panel", UI.text_band(0.6))
	head.position = Vector2(16, 12)
	add_child(head)
	var head_box:= VBoxContainer.new()
	head_box.add_theme_constant_override("separation", 0)
	head.add_child(head_box)
	var title:= UI.make_title(L.t("base.title"), 30)
	title.name = "BaseTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head_box.add_child(title)
	var band:= UI.make_label(L.t("base.band", { "word": Renown.word(), "stage": BaseCamp.stage_name() }), 15)
	band.name = "BaseBand"
	band.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	band.add_theme_color_override("font_color", Renown.color().lightened(0.25))
	head_box.add_child(band)


	var back:= UI.make_button(L.t("base.to_tavern") if back_scene == UI2.TAVERN_SCENE else L.t("base.to_title"), hover_sound)
	back.name = "BaseBack"
	back.custom_minimum_size = Vector2(220, UI.PRESS_MIN)
	back.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	back.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	back.grow_vertical = Control.GROW_DIRECTION_BEGIN
	back.offset_right = -16
	back.offset_bottom = -12
	back.pressed.connect(go_title)
	add_child(back)

	Guide.add_corner_help(self, "base")



func _make_hearth_entrance() -> Control:
	var spec: Dictionary = BaseCamp.HEARTH
	var button:= Button.new()
	button.name = "HearthEntrance"
	button.position = spec["pos"]
	button.size = spec["size"]
	button.custom_minimum_size = spec["size"]
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	var empty:= StyleBoxEmpty.new()
	for state in ["normal", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(state, empty)
	var hover:= StyleBoxFlat.new()
	hover.bg_color = Color(1.0, 0.9, 0.6, 0.14)
	hover.set_corner_radius_all(12)
	button.add_theme_stylebox_override("hover", hover)
	button.tooltip_text = "%s\n%s" % [L.t("r495.hearth.name"), L.t("r495.hearth.tip", { "n": Records.hearth_entries().size() })]
	button.mouse_entered.connect(hover_sound.play)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(open_hearth)
	var art:= TextureRect.new()
	art.name = "Art"
	art.texture = BaseCamp.picture("hearth")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.size = Vector2(spec["size"].x, spec["size"].x)
	art.position = Vector2(0, spec["size"].y - spec["size"].x)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(art)
	var plate:= UI.make_label(L.t("r495.hearth.name"), 13)
	plate.name = "Plate"
	plate.clip_text = true
	plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plate.add_theme_stylebox_override("normal", UI.text_band(0.6))
	plate.size = Vector2(spec["size"].x, 0)
	plate.position = Vector2(0, spec["size"].y + 2)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(plate)
	return button



func open_hearth() -> void:
	close_popup()
	Sfx.play("open")
	var view = HearthView.new()
	view.hover_sound = hover_sound
	view.closed.connect(close_popup)
	add_child(view)
	popup = view


func go_title() -> void:

	CodexScreen.forget_pictures()
	SceneSwap.go(get_tree(), back_scene)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if popup != null and is_instance_valid(popup):
			close_popup()
		else:
			go_title()





static func make_field(sound: AudioStreamPlayer, on_press: Callable, glow: Array = []) -> Control:
	var area:= Control.new()
	area.name = "BaseField"
	area.custom_minimum_size = FIELD
	area.size = FIELD
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for id in BaseCamp.BUILDINGS:
		area.add_child(_make_building(id, sound, on_press, id in glow))
	return area


static func _make_building(id: String, sound: AudioStreamPlayer, on_press: Callable, glowing: bool) -> Control:
	var spec: Dictionary = BaseCamp.BUILDINGS[id]
	var is_built:= BaseCamp.built(id)
	var button:= Button.new()
	button.name = "Building_" + id
	button.position = spec["pos"]
	button.size = spec["size"]
	button.custom_minimum_size = spec["size"]
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	var empty:= StyleBoxEmpty.new()
	for state in ["normal", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(state, empty)
	var hover:= StyleBoxFlat.new()
	hover.bg_color = Color(1.0, 0.9, 0.6, 0.14)
	hover.set_corner_radius_all(12)
	button.add_theme_stylebox_override("hover", hover)
	button.set_meta("built", is_built)
	var line:= BaseCamp.summary_line(id) if is_built else BaseCamp.lock_text(id)
	button.tooltip_text = "%s\n%s" % [BaseCamp.building_name(id), line]
	if sound != null:
		button.mouse_entered.connect(sound.play)
	if on_press.is_valid():
		button.pressed.connect(on_press.bind(id))
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	else:
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if glowing:
		var light:= Panel.new()
		light.name = "Glow"
		var glow_style:= StyleBoxFlat.new()
		glow_style.bg_color = Color(1.0, 0.85, 0.4, 0.22)
		glow_style.border_color = Color(1.0, 0.85, 0.4, 0.9)
		glow_style.set_border_width_all(3)
		glow_style.set_corner_radius_all(16)
		glow_style.shadow_color = Color(1.0, 0.8, 0.3, 0.6)
		glow_style.shadow_size = 18
		light.add_theme_stylebox_override("panel", glow_style)
		light.set_anchors_preset(Control.PRESET_FULL_RECT)
		light.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(light)
	var art:= TextureRect.new()
	art.name = "Art"
	var art_size: Vector2 = spec["size"]

	if not is_built:
		art_size = Vector2(minf(240, art_size.x + 60), 180) if art_size.y > 200 else art_size
	art.texture = BaseCamp.picture(BaseCamp.picture_name(id) if is_built else "lot")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.size = art_size
	art.position = Vector2((spec["size"].x - art_size.x) / 2.0, spec["size"].y - art_size.y)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(art)
	if is_built:
		_add_details(id, button)

	if not on_press.is_valid():
		return button

	var plate:= UI.make_label(BaseCamp.building_name(id) if is_built else L.t("base.lot"), 15)
	plate.name = "Plate"
	plate.clip_text = true
	plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plate.add_theme_stylebox_override("normal", UI.text_band(0.6))
	plate.size = Vector2(spec["size"].x + 20, 0)
	plate.position = Vector2(-10, spec["size"].y + 2)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not is_built:
		plate.add_theme_color_override("font_color", Color(0.72, 0.72, 0.72))
	button.add_child(plate)

	if is_built and BaseCamp.has_unseen(id):
		var mark:= UI.make_label(L.t("codex.new"), 13)
		mark.name = "NewMark"
		mark.add_theme_color_override("font_color", NEW_COLOR)
		mark.add_theme_stylebox_override("normal", UI.text_band(0.7))
		mark.position = Vector2(spec["size"].x - 70, 0)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(mark)
	return button



static func _add_details(id: String, button: Control) -> void:
	match id:
		"training":
			var i:= 0
			for line in MercTypes.LINES:
				if Records.line_open(line):
					_put(button, "spot_" + BaseCamp.SPOTS[line], Vector2(22 + i * 40, 104), Vector2(44, 44))
				i += 1
		"hall":

			var spots:= [Vector2(36, 98), Vector2(62, 98), Vector2(88, 98), Vector2(170, 98), Vector2(196, 98), Vector2(222, 98)]
			var shown:= 0
			for origin in BaseCamp.hall_origins():
				if shown >= spots.size():
					break
				if Records.origin_open(origin) and origin != Origins.DEFAULT and not Origins.open_start(origin):
					_put(button, "banner_" + origin, spots[shown], Vector2(22, 28))
					shown += 1
		"trophy":
			var spots:= [Vector2(40, 80), Vector2(68, 80), Vector2(148, 80), Vector2(176, 80), Vector2(40, 122), Vector2(176, 122)]
			for i in mini(BaseCamp.trophies().size(), spots.size()):
				_put(button, "trophy_shield", spots[i], Vector2(24, 26))
		"graveyard":
			var count:= mini(BaseCamp.graves().size(), BaseCamp.SHOWN_MAX)
			for i in count:
				var at:= Vector2(40 + i * 28, 112 + (i % 2) * 14)
				var grave: Dictionary = BaseCamp.graves()[i]
				_put(button, "grave_blade" if grave.get("blade", false) else ("grave_notable" if String(grave.get("notable", "")) != "" else "grave_stone"), at, Vector2(26, 32))
		"watchtower":
			if BaseCamp.best_difficulty() >= 0:
				var roof:= 274 - BaseCamp.watch_floors() * 40 - 50
				_put(button, "wt_flag", Vector2(64, roof - 34), Vector2(30, 35))


static func _put(parent: Control, picture: String, at: Vector2, box: Vector2) -> TextureRect:
	var rect:= TextureRect.new()
	rect.name = "Detail"
	rect.texture = BaseCamp.picture(picture)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.position = at
	rect.size = box
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect




func _on_building_pressed(id: String) -> void:
	Sfx.play("open")
	if not BaseCamp.built(id):
		_open_lot(id)
		return
	BaseCamp.mark_seen(id)
	match id:
		"library":
			CodexScreen.back_scene = UI.BASE_SCENE
			SceneSwap.go(get_tree(), UI.CODEX_SCENE)
			return
		"record_tower":
			RecordsScreen.back_scene = UI.BASE_SCENE
			SceneSwap.go(get_tree(), UI.RECORDS_SCENE)
			return
		"training":
			_open_training()
		"treasury":
			_open_treasury()
		"hall":
			_open_hall()
		"watchtower":
			_open_watchtower()
		"trophy":
			_open_trophy()
		"graveyard":
			_open_graveyard()
		"dig":

			if Ruins.enabled:
				_open_dig()
			else:
				var box:= open_popup(BaseCamp.building_name("dig"), "", Vector2(760, 300))
				box.add_child(popup_row(BaseCamp.picture(BaseCamp.picture_name("dig")), L.t("base.dig.wip"), L.t("base.dig.wip_note"), GOLD_COLOR, "", Callable(), Vector2(96, 72)))

	var mark:= field.get_node_or_null("Building_%s/NewMark" % id)
	if mark != null:
		mark.queue_free()



func open_codex(ref: String) -> void:
	CodexScreen.start_ref = ref
	CodexScreen.back_scene = UI.BASE_SCENE
	SceneSwap.go(get_tree(), UI.CODEX_SCENE)



func open_popup(heading: String, sub: String = "", box_size: Vector2 = POPUP_SIZE) -> VBoxContainer:
	close_popup()
	var overlay:= ColorRect.new()
	overlay.name = "BasePopup"
	overlay.color = Color(0, 0, 0, 0.6)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			close_popup())
	add_child(overlay)
	popup = overlay
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.12, 0.1, 0.97)
	style.border_color = Color(0.75, 0.62, 0.4)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = box_size
	center.add_child(panel)
	var outer:= VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)
	var title:= UI.make_title(heading, 26)
	title.name = "PopupTitle"
	outer.add_child(title)
	if sub != "":
		var sub_label:= UI.make_label(sub, 15)
		sub_label.name = "PopupSub"
		sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub_label.custom_minimum_size.x = box_size.x - 40
		sub_label.add_theme_color_override("font_color", SUB_COLOR)
		outer.add_child(sub_label)
	var scroll:= ScrollContainer.new()
	scroll.name = "PopupScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var box:= VBoxContainer.new()
	box.name = "PopupBox"
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)
	var close:= UI.make_button(L.t("base.close"), hover_sound)
	close.name = "PopupClose"
	close.custom_minimum_size = Vector2(200, UI.PRESS_MIN)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(close_popup)
	outer.add_child(close)
	return box


func close_popup() -> void:
	if popup != null and is_instance_valid(popup):
		Sfx.play("close")
		remove_child(popup)
		popup.queue_free()
	popup = null



func popup_row(picture: Texture2D, name_text: String, text: String, name_color: Color = Color.WHITE, button_text: String = "", on_button: Callable = Callable(), picture_size: Vector2 = Vector2(48, 48)) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.name = "PopupRow"
	row.add_theme_constant_override("separation", 12)
	if picture != null:
		var rect:= TextureRect.new()
		rect.texture = picture
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.custom_minimum_size = picture_size
		rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(rect)
	var words:= VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 0)
	row.add_child(words)
	var name_label:= UI.make_label(name_text, 17)
	name_label.name = "RowName"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.add_theme_color_override("font_color", name_color)
	words.add_child(name_label)
	if text != "":
		var body:= UI.make_label(text, 14)
		body.name = "RowText"
		body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.custom_minimum_size.x = 300
		body.add_theme_color_override("font_color", SUB_COLOR)
		words.add_child(body)
	if button_text != "" and on_button.is_valid():
		var button:= UI.make_button(button_text, hover_sound)
		button.name = "RowButton"
		button.custom_minimum_size = Vector2(170, UI.PRESS_MIN)
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		button.pressed.connect(on_button)
		row.add_child(button)
	return row


func _open_lot(id: String) -> void:
	var box:= open_popup(L.t("base.lot_of", { "building": BaseCamp.building_name(id) }), "", Vector2(760, 300))
	box.add_child(popup_row(BaseCamp.picture("lot"), BaseCamp.lock_text(id), L.t("base.lot_note"), GOLD_COLOR, "", Callable(), Vector2(96, 72)))


func _open_training() -> void:
	var box:= open_popup(BaseCamp.building_name("training"), BaseCamp.summary_line("training"))
	for line in MercTypes.LINES:
		var is_open:= Records.line_open(line)
		var jobs: Array = MercTypes.LINES[line]
		var names: PackedStringArray = []
		for job_id in jobs:
			names.append(MercTypes.job_name(job_id))
		var spot:= L.t("base.spot." + String(BaseCamp.SPOTS[line]))
		var text:= L.t("base.training.row", { "spot": spot, "jobs": L.t("records.sep.dot").join(names) }) if is_open else L.t("base.training.locked", { "spot": spot, "how": Records.line_how(line) })
		box.add_child(popup_row(BaseCamp.picture("spot_" + String(BaseCamp.SPOTS[line])), MercTypes.line_name(line), text,
			Color.WHITE if is_open else Color(0.6, 0.6, 0.6), L.t("base.to_codex") if is_open else "", open_codex.bind("job:" + String(jobs[0]))))


func _open_treasury() -> void:
	var box:= open_popup(BaseCamp.building_name("treasury"), BaseCamp.summary_line("treasury"))
	box.add_child(popup_row(BaseCamp.picture("treasury_%d_%d" % [BaseCamp.tier(), BaseCamp.treasury_shelves()]), L.t("base.treasury.supplies"), L.t("base.treasury.supplies_text"), Color.WHITE,
		L.t("base.to_codex"), open_codex.bind("group:備品"), Vector2(96, 72)))
	box.add_child(popup_row(null, L.t("base.treasury.relics"), L.t("base.treasury.relics_text"), Color.WHITE, L.t("base.to_codex"), open_codex.bind("group:名品")))
	box.add_child(popup_row(null, L.t("base.treasury.old"), L.t("base.treasury.old_text"), Color.WHITE, L.t("base.to_codex"), open_codex.bind("group:遺物")))


func _open_watchtower() -> void:
	var best:= BaseCamp.best_difficulty()
	var box:= open_popup(BaseCamp.building_name("watchtower"), BaseCamp.summary_line("watchtower"))
	for level in range(Records.unlocked_difficulty(), -1, -1):
		var won:= level <= best
		box.add_child(popup_row(BaseCamp.picture("wt_flag") if level == best else null, L.t("base.watch.level", { "n": level }) + (L.t("base.watch.won") if won else ""),
			L.t(Run.DIFFICULTY_RULES[mini(level, Run.DIFFICULTY_RULES.size() - 1)]), GOLD_COLOR if level == best else Color.WHITE, "", Callable(), Vector2(32, 36)))


func _open_trophy() -> void:
	var box:= open_popup(BaseCamp.building_name("trophy"), BaseCamp.summary_line("trophy"))
	for one in BaseCamp.trophies():
		box.add_child(popup_row(load(one["image"]) if ResourceLoader.exists(one["image"]) else null, one["name"], L.t("base.trophy.kind." + String(one["group"])), Color.WHITE,
			L.t("base.to_codex") if one["group"] == "calamity" and String(one["id"]) != "serpent" else "", open_codex.bind("group:災い"), Vector2(56, 56)))



func _open_hall() -> void:
	var box:= open_popup(BaseCamp.building_name("hall"), BaseCamp.summary_line("hall"))
	var row:= HBoxContainer.new()
	row.name = "HallRow"
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var wall:= GridContainer.new()
	wall.name = "HallWall"
	wall.columns = 5
	wall.add_theme_constant_override("h_separation", 6)
	wall.add_theme_constant_override("v_separation", 4)
	row.add_child(wall)
	var first:= ""
	for origin in BaseCamp.hall_origins():
		var is_open:= Records.origin_open(origin)
		if first == "" and is_open:
			first = origin
		wall.add_child(_banner_button(origin, is_open))
	hall_detail = VBoxContainer.new()
	hall_detail.name = "HallDetail"
	hall_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hall_detail.add_theme_constant_override("separation", 4)
	row.add_child(hall_detail)
	show_origin(first if first != "" else Origins.DEFAULT)

	var friends:= Records.old_friends()
	var table_head:= UI.make_label(L.t("base.hall.table", { "n": friends.size() }), 17)
	table_head.name = "HallTableHead"
	table_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	table_head.add_theme_color_override("font_color", GOLD_COLOR)
	box.add_child(table_head)
	var names: PackedStringArray = []
	for one in friends:
		var pack: Dictionary = one["pack"]
		names.append(L.t("base.hall.friend", { "name": Merc.called_from(String(pack.get("name", "")), String(pack.get("epithet", "")), String(pack.get("notable", ""))), "stars": "★".repeat(int(pack.get("tier", 1))),
			"job": MercTypes.job_name(String(pack.get("type_id", ""))) }))
	var table:= UI.make_label(L.t("records.sep.dot").join(names) if not names.is_empty() else L.t("base.hall.table_empty"), 14)
	table.name = "HallTable"
	table.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	table.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	table.custom_minimum_size.x = POPUP_SIZE.x - 60
	table.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(table)


func _banner_button(origin: String, is_open: bool) -> Button:
	var button:= Button.new()
	button.name = "Banner_" + origin
	button.custom_minimum_size = Vector2(UI.PRESS_MIN, 86)
	button.focus_mode = Control.FOCUS_NONE
	button.tooltip_text = Origins.origin_name(origin) if is_open else L.t("base.hall.unknown")
	button.mouse_entered.connect(hover_sound.play)
	button.pressed.connect(func():
		Sfx.play("tab")
		show_origin(origin))
	var art:= TextureRect.new()
	art.texture = BaseCamp.picture("banner_" + origin)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.offset_left = 4
	art.offset_right = -4
	art.offset_top = 4
	art.offset_bottom = -4
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if not is_open:
		art.modulate = Color(0.08, 0.08, 0.1, 0.8)
	button.add_child(art)
	if is_open and BaseCamp.origin_won(origin):
		var rim:= TextureRect.new()
		rim.name = "GoldRim"
		rim.texture = BaseCamp.picture("banner_gold_rim")
		rim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rim.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rim.set_anchors_preset(Control.PRESET_FULL_RECT)
		rim.offset_left = 4
		rim.offset_right = -4
		rim.offset_top = 4
		rim.offset_bottom = -4
		rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(rim)
	return button



func show_origin(origin: String) -> void:
	if hall_detail == null:
		return
	for child in hall_detail.get_children():
		hall_detail.remove_child(child)
		child.queue_free()
	var is_open:= Records.origin_open(origin)
	var add:= func(text: String, size: int, color: Color, child_name: String):
		var label:= UI.make_label(text, size)
		label.name = child_name
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 300
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_color_override("font_color", color)
		hall_detail.add_child(label)
	if not is_open:
		add.call(L.t("base.hall.unknown"), 20, Color(0.7, 0.7, 0.7), "OriginName")
		var how:= Origins.unlock_text(origin)
		add.call(L.t("base.hall.how", { "how": how if how != "" else L.t("records.unknown") }), 15, SUB_COLOR, "OriginHow")
		return
	add.call(Origins.origin_name(origin), 20, GOLD_COLOR if BaseCamp.origin_won(origin) else Color.WHITE, "OriginName")
	add.call(Origins.origin_text(origin), 15, Color(0.9, 0.9, 0.9), "OriginText")
	if Origins.origin_rule(origin) != "":
		add.call(Origins.origin_rule(origin), 14, SUB_COLOR, "OriginRule")
	var record:= BaseCamp.origin_record(origin)
	add.call(L.t("base.hall.record", { "runs": record["runs"], "clears": record["clears"],
		"best": (L.t("base.hall.best", { "n": record["best"] }) if record["best"] >= 0 else L.t("base.none")),
		"van": L.t("base.hall.van_yes") if record["van"] else L.t("base.hall.van_no") }), 15, GOLD_COLOR, "OriginRecord")



func _open_graveyard() -> void:
	var list:= BaseCamp.graves()
	var box:= open_popup(BaseCamp.building_name("graveyard"), L.t("base.grave.sub", { "n": list.size(), "all": int(Records.data.get("fallen", 0)) }))
	_add_graves(box, list, 0)
	if list.is_empty():
		box.add_child(popup_row(null, L.t("base.grave.none"), "", SUB_COLOR))



func _add_graves(box: VBoxContainer, list: Array, from: int) -> void:
	for grave in list.slice(from, from + GRAVE_PAGE):
		var notable:= String(grave.get("notable", "")) != ""
		var blade: bool = grave.get("blade", false)
		var picture:= "grave_blade" if blade else ("grave_notable" if notable else "grave_stone")

		var called:= String(grave.get("name", ""))
		var head:= "%s　%s %s" % [called, "★".repeat(int(grave.get("tier", 1))), String(grave.get("job", ""))]
		var where:= ""
		if String(grave.get("land", "")) != "":
			where = L.t("run_end.fell_where", { "land": grave["land"], "day": grave.get("day", 1) }).trim_suffix("・")

		var slayer:= Records.slayer_suffix(grave).strip_edges().trim_prefix("　")
		var text:= ""
		var parts: PackedStringArray = []
		if blade:
			parts.append(L.t("base.grave.blade"))
		if where != "":
			parts.append(where)
		if slayer != "":
			parts.append(slayer)
		if parts.is_empty():
			parts.append(L.t("base.grave.old"))
		text = L.t("records.sep.dot").join(parts)
		var size:= Vector2(48, 60) if notable or blade else Vector2(40, 50)
		box.add_child(popup_row(BaseCamp.picture(picture), head, text, BLADE_COLOR if blade else (GOLD_COLOR if notable else Color.WHITE), "", Callable(), size))
	if from + GRAVE_PAGE < list.size():
		var more:= UI.make_button(L.t("base.grave.more", { "n": mini(GRAVE_PAGE, list.size() - from - GRAVE_PAGE), "left": list.size() - from - GRAVE_PAGE }), hover_sound)
		more.name = "GraveMore"
		more.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		more.pressed.connect(func():
			more.queue_free()
			box.remove_child(more)
			_add_graves(box, list, from + GRAVE_PAGE))
		box.add_child(more)




func _open_dig() -> void:
	close_popup()
	var overlay:= ColorRect.new()
	overlay.name = "BasePopup"
	overlay.color = Color(0, 0, 0, 0.6)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			close_popup())
	add_child(overlay)
	popup = overlay
	var panel:= PanelContainer.new()
	panel.name = "DigSitePanel"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.1, 0.08, 0.97)
	style.border_color = Color(0.75, 0.62, 0.4)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top"]:
		panel.set("offset_" + side, 16)
	for side in ["right", "bottom"]:
		panel.set("offset_" + side, -16)
	overlay.add_child(panel)
	var outer:= VBoxContainer.new()
	outer.add_theme_constant_override("separation", 6)
	panel.add_child(outer)

	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	outer.add_child(top)
	var art:= TextureRect.new()
	art.texture = BaseCamp.picture(BaseCamp.picture_name("dig"))
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = Vector2(72, 54)
	top.add_child(art)
	var title:= UI.make_title(BaseCamp.building_name("dig"), 26)
	title.name = "PopupTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var close:= UI.make_button(L.t("base.close"), hover_sound)
	close.name = "PopupClose"
	close.custom_minimum_size = Vector2(180, UI.PRESS_MIN)
	close.pressed.connect(close_popup)
	top.add_child(close)
	# 右上は歯車の場所
	var cog_room:= Control.new()
	cog_room.custom_minimum_size.x = OptionsMenu.OPEN_SIZE - 4
	top.add_child(cog_room)

	var tabs:= TabContainer.new()
	tabs.name = "DigTabs"
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_theme_font_size_override("font_size", UI.fs(18))
	outer.add_child(tabs)
	for entry in [["DigTab", L.t("base.dig.tab.dig"), DigPage.make_page(hover_sound)], ["StoryTab", L.t("base.dig.tab.story"), DigPage.make_story()]]:
		var pad:= MarginContainer.new()
		pad.name = entry[0]
		for side in ["left", "top", "right", "bottom"]:
			pad.add_theme_constant_override("margin_" + side, 10)
		pad.add_child(entry[2])
		tabs.add_child(pad)
		tabs.set_tab_title(tabs.get_tab_count() - 1, entry[1])

	tabs.tab_changed.connect(func(_index: int): Sfx.play("tab"))
