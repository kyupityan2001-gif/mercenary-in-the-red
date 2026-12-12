extends PanelContainer






const DigPage:= preload("res://scripts/dig_page.gd")
const Ruins:= preload("res://scripts/ruins.gd")
const BaseCamp:= preload("res://scripts/base_camp.gd")
const RecordsScreen:= preload("res://scripts/records_screen.gd")
const GOLD:= Color(1.0, 0.85, 0.3)
const FAME_COLOR:= Color(0.92, 0.9, 0.82)
const SEP_COLOR:= Color(0.6, 0.62, 0.7)

var hover_sound: AudioStreamPlayer
var fame_button: Button
var stock_button: Button

var dig_overlay: Control = null

var on_changed:= Callable()


static func make(hover: AudioStreamPlayer = null) -> PanelContainer:
	var corner = load("res://scripts/fame_corner.gd").new()
	corner.hover_sound = hover
	return corner


func _init() -> void:
	name = "FameCorner"
	add_theme_stylebox_override("panel", UI.text_band(0.6))
	mouse_filter = Control.MOUSE_FILTER_PASS
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	add_child(row)
	fame_button = _flat_button("FameButton", FAME_COLOR)
	fame_button.pressed.connect(open_records)
	row.add_child(fame_button)
	var sep:= Label.new()
	sep.text = L.t("fame_corner.sep")
	sep.add_theme_font_size_override("font_size", UI.fs(15))
	sep.add_theme_color_override("font_color", SEP_COLOR)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(sep)
	stock_button = _flat_button("StockButton", GOLD)

	if Ruins.enabled:
		stock_button.pressed.connect(open_dig)
	else:
		stock_button.disabled = true
	row.add_child(stock_button)
	refresh()


func _flat_button(button_name: String, color: Color) -> Button:
	var button:= Button.new()
	button.name = button_name
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", UI.fs(15))
	for state in ["font_color", "font_focus_color", "font_pressed_color"]:
		button.add_theme_color_override(state, color)
	button.add_theme_color_override("font_hover_color", color.lightened(0.3))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.mouse_entered.connect(func():
		if hover_sound != null:
			hover_sound.play())
	return button



func refresh() -> void:
	fame_button.text = L.t("fame_corner.fame", { "fame": Records.fame(), "word": Renown.word() })
	stock_button.text = L.t("fame_corner.stock", { "stock": Ruins.stock() })
	var tip:= tip_text()
	fame_button.tooltip_text = tip
	stock_button.tooltip_text = tip
	tooltip_text = tip



static func tip_text() -> String:
	var lines: PackedStringArray = []
	if Records.fame_level() >= Records.fame_levels():
		lines.append(L.t("fame_corner.tip.all"))
	else:
		var progress: Array = Records.fame_progress()
		lines.append(L.t("fame_corner.tip.next", { "left": int(progress[1]) - int(progress[0]), "what": Records.fame_unlock_text(Records.fame_level() + 1) }))
	if Renown.rank_index() < Renown.RANKS.size() - 1:
		lines.append(Renown.next_text())
	lines.append(L.t("fame_corner.tip.stock"))
	var press:= Settings.guide_t("fame_corner.tip.press")
	if press != "":
		lines.append(press)
	return UI.glue("\n".join(lines))



func open_records() -> void:
	Sfx.play("open")
	var host:= get_parent()
	while host != null and host.get_parent() != get_tree().root:
		host = host.get_parent()
	var back:= ""
	if host != null and host.scene_file_path != "" and host.scene_file_path != UI.TITLE_SCENE:
		back = host.scene_file_path
	RecordsScreen.back_scene = back
	SceneSwap.go(get_tree(), UI.RECORDS_SCENE)



func open_dig() -> Control:
	close_dig()
	Sfx.play("open")
	var host: Control = get_parent() as Control
	while host != null and host.get_parent() is Control:
		host = host.get_parent() as Control
	if host == null:
		return null
	var overlay:= ColorRect.new()
	overlay.name = "DigOverlay"
	overlay.color = Color(0, 0, 0, 0.6)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 30
	overlay.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			close_dig())
	host.add_child(overlay)
	dig_overlay = overlay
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
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var close:= UI.make_button(L.t("base.close"), hover_sound)
	close.name = "DigClose"
	close.custom_minimum_size = Vector2(180, UI.PRESS_MIN)
	close.pressed.connect(close_dig)
	top.add_child(close)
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
	return overlay


func close_dig() -> void:
	if dig_overlay == null or not is_instance_valid(dig_overlay):
		dig_overlay = null
		return
	Sfx.play("close")
	dig_overlay.get_parent().remove_child(dig_overlay)
	dig_overlay.queue_free()
	dig_overlay = null

	refresh()
	if on_changed.is_valid():
		on_changed.call()


func _unhandled_key_input(event: InputEvent) -> void:
	if dig_overlay != null and is_instance_valid(dig_overlay) and event.is_action_pressed("ui_cancel"):
		close_dig()
		get_viewport().set_input_as_handled()
