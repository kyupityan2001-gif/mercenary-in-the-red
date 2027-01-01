extends RefCounted






const Battle:= preload("res://scripts/battle.gd")


const SCENES:= [UI.CAMP_SCENE, UI.MAP_SCENE, UI.EVENT_SCENE, UI.CHEST_SCENE, "res://event2.tscn"]
const LAYER_NAME:= "CardCapLayer"
const CARD_RATIO:= 0.62
const NEW_RATIO:= 0.8
const COLOR:= Color(0.93, 0.8, 0.5)
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const NEW_COLOR:= Color(0.55, 0.85, 1.0)
const BAD_COLOR:= Color(0.95, 0.5, 0.45)



static func can_show(tree: SceneTree) -> bool:
	var scene:= tree.current_scene
	if scene == null or scene.scene_file_path not in SCENES:
		return false
	return tree.root.get_node_or_null(LAYER_NAME) == null



static func waiting_merc() -> Merc:
	for merc in Battle.party:
		if merc != null and not merc.cap_pending.is_empty() and not merc.next_cap().is_empty():
			return merc
	return null



static func watch(tree: SceneTree) -> void:
	if not can_show(tree):
		return
	var merc:= waiting_merc()
	if merc != null:
		open(tree, merc)



static func open(tree: SceneTree, merc: Merc) -> CanvasLayer:
	var entry:= merc.next_cap()
	if entry.is_empty():
		return null
	var layer:= CanvasLayer.new()
	layer.name = LAYER_NAME
	layer.layer = 80
	tree.root.add_child(layer)
	var shade:= ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(0, 0, 0, 0.72)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(shade)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.add_child(center)
	var panel:= PanelContainer.new()
	panel.name = "CardCapPanel"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.105, 0.082, 0.064, 0.98)
	style.border_color = COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(1120, 0)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size = Vector2(1088, 0)
	panel.add_child(box)

	var new_path:= String(entry.get("path", ""))
	var new_ok:= merc.cap_new_droppable(entry)
	var left: int = merc.cap_pending.size() - 1
	var title:= UI.make_label(L.t("cap.title", { "limit": Merc.CARD_LIMIT }) + (L.t("cap.left", { "n": left }) if left > 0 else ""), 24)
	title.add_theme_color_override("font_color", COLOR)
	box.add_child(title)
	var note:= UI.make_label(L.t("cap.note", { "called": merc.called(), "count": merc.card_count(), "limit": Merc.CARD_LIMIT }), 16)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 1000
	box.add_child(note)
	if new_path != "" and not new_ok and merc.cards.has(new_path):
		var name:= (load(new_path) as CardData).shown_name()
		var forced:= UI.make_label(L.t("cap.note_bad" if Merc.is_bad_card(new_path) else "cap.note_technique", { "card": name }), 16)
		forced.name = "ForcedNote"
		forced.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		forced.custom_minimum_size.x = 1000
		forced.add_theme_color_override("font_color", BAD_COLOR)
		box.add_child(forced)

	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var finish:= func(path: String):
		if merc.cap_drop(path):
			Sfx.play("prune")
		layer.queue_free()
		var scene:= tree.current_scene
		if scene != null and scene.has_method("_refresh"):
			scene.call("_refresh")


	var shown_counts:= merc.cards.duplicate()
	if new_path != "" and merc.cards.has(new_path):
		var new_col:= VBoxContainer.new()
		new_col.name = "NewCard"
		new_col.add_theme_constant_override("separation", 4)
		row.add_child(new_col)
		var head:= UI.make_label(L.t("cap.new_head"), 15)
		head.add_theme_color_override("font_color", NEW_COLOR)
		new_col.add_child(head)
		new_col.add_child(_card(merc, new_path, NEW_RATIO))
		var drop_new:= _button(L.t("cap.drop_new") if new_ok else L.t("cap.cannot"), new_ok)
		drop_new.name = "DropNew"
		if not new_ok:
			drop_new.tooltip_text = L.t("cap.cannot_bad_tip" if Merc.is_bad_card(new_path) else "cap.cannot_tech_tip")
		drop_new.pressed.connect(func(): finish.call(new_path))
		new_col.add_child(drop_new)
		shown_counts[new_path] = int(shown_counts[new_path]) - 1
		row.add_child(VSeparator.new())


	var held_col:= VBoxContainer.new()
	held_col.add_theme_constant_override("separation", 4)
	held_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(held_col)
	var held_head:= UI.make_label(L.t("cap.held_head"), 15)
	held_head.add_theme_color_override("font_color", COLOR)
	held_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	held_col.add_child(held_head)
	var flow:= HFlowContainer.new()
	flow.name = "Held"
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 8)
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	held_col.add_child(flow)
	for path in merc.cards:
		if int(shown_counts.get(path, 0)) <= 0:
			continue
		var column:= VBoxContainer.new()
		column.add_theme_constant_override("separation", 2)
		flow.add_child(column)
		column.add_child(_card(merc, path, CARD_RATIO))
		var ok:= merc.can_cap_drop(path)
		var label:= L.t("cap.drop") if ok else L.t("cap.cannot")

		if ok and int(merc.cards[path]) > 1:
			label = L.t("cap.drop_one")
		var pick:= _button(label, ok)
		pick.name = "Drop_" + path.get_file().get_basename()
		if not ok:
			pick.tooltip_text = L.t("cap.cannot_bad_tip" if Merc.is_bad_card(path) else "cap.cannot_tech_tip")
		elif merc.fitting_on(path) != "" and int(merc.cards[path]) <= 1:
			pick.tooltip_text = L.t("cap.fitting_tip", { "fitting": Fittings.fitting_name(merc.fitting_on(path)) })
		elif int(merc.cards[path]) > 1:
			pick.tooltip_text = L.t("cap.drop_one_tip", { "count": merc.cards[path] })
		pick.pressed.connect(func(): finish.call(path))
		column.add_child(pick)

	if Settings.guide_long("cap.foot"):
		var foot:= UI.make_label(L.t("cap.foot"), 13)
		foot.add_theme_color_override("font_color", SUB_COLOR)
		foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		foot.custom_minimum_size.x = 1000
		box.add_child(foot)
	Sfx.play("open")
	return layer


static func _card(merc: Merc, path: String, ratio: float) -> Control:
	var card:= merc.card_data(path)
	var small:= CardView.make_small(card, merc.card_tier(), ratio)
	small.mouse_filter = Control.MOUSE_FILTER_STOP
	small.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if small.tooltip_text == "":
		small.tooltip_text = card.shown_name()
	return small


static func _button(text: String, enabled: bool) -> Button:
	var button:= Button.new()
	button.text = text
	button.disabled = not enabled
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", UI.fs(14))
	button.custom_minimum_size = Vector2(0, 30)

	for look_state in ["normal", "hover", "pressed", "disabled"]:
		var look:= StyleBoxFlat.new()
		look.set_corner_radius_all(6)
		look.set_border_width_all(2)
		look.content_margin_left = 12
		look.content_margin_right = 12
		look.content_margin_top = 3
		look.content_margin_bottom = 3
		match look_state:
			"normal":
				look.bg_color = Color(0.24, 0.19, 0.11)
				look.border_color = COLOR.darkened(0.15)
			"hover":
				look.bg_color = Color(0.34, 0.27, 0.13)
				look.border_color = COLOR
			"pressed":
				look.bg_color = Color(0.18, 0.14, 0.08)
				look.border_color = COLOR
			"disabled":
				look.bg_color = Color(0.16, 0.16, 0.18)
				look.border_color = Color(0.35, 0.35, 0.4)
		button.add_theme_stylebox_override(look_state, look)
	button.add_theme_color_override("font_color", COLOR)
	button.add_theme_color_override("font_hover_color", COLOR.lightened(0.25))
	button.add_theme_color_override("font_disabled_color", Color(0.55, 0.55, 0.6))
	return button
