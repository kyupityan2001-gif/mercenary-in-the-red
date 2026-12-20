class_name Narration
extends RefCounted





const LINE_DELAY:= 0.9
const TEXT_COLOR:= Color(0.88, 0.86, 0.8)



static func split(text: String) -> PackedStringArray:
	return PackedStringArray(text.split("／"))



static func named(key: String, merc_name: String) -> String:
	return L.t(key, { "name": merc_name })



static func _t(key: String) -> String:
	return L.t(key) if key != "" else ""



static func opening() -> PackedStringArray:
	return split(L.t(NarrationTexts.OPENING))



static func losses() -> PackedStringArray:
	return split(L.t(NarrationTexts.LOSSES))


static func losses_note() -> String:
	return L.t(NarrationTexts.LOSSES_NOTE)



static func first_challenge() -> bool:
	Records._ensure_loaded()
	return int(Records.data.get("runs", 0)) == 0 and Records.data.get("history", []).is_empty()



static func show_losses(host: Control, on_done: Callable = Callable(), force: bool = false) -> ColorRect:
	return show(host, losses(), on_done, force, losses_note())



static func origin_lines(origin: String) -> PackedStringArray:
	return split(L.t(NarrationTexts.ORIGINS[origin])) if NarrationTexts.ORIGINS.has(origin) else PackedStringArray()



static func act_lines(act: int, fallen_name: String = "") -> PackedStringArray:
	if not NarrationTexts.ACTS.has(act):
		return PackedStringArray()
	var lines:= split(L.t(NarrationTexts.ACTS[act]))


	if fallen_name != "" and act in [1, 2]:
		lines.append("")
		lines.append(named(NarrationTexts.ACT_FALLEN, fallen_name))

	if act == TrueCalamity.ACT and Run.pursuit_again:
		lines.append("")
		lines.append(L.t(TrueCalamity.AGAIN_LINE))

	var goal: String = _t(NarrationTexts.NEXT_GOALS.get(Run.calamity, {}).get(act, ""))
	if goal != "":
		lines.append("")
		lines.append(goal)
	return lines



# 3枚目の地図の決戦（災いの頭目）の前の語り。災いごとに 1つ
static func before_final_lines() -> PackedStringArray:
	var key:= "narration.before_final." + Run.calamity
	if L.t(key) == key:
		return PackedStringArray()
	return split(L.t(key))



static func last_fallen_in(act: int) -> String:
	var found:= ""
	for entry in Run.fallen_log:
		if String(entry.get("place", "")).begins_with(WorldMap.act_name(act)):
			found = entry.get("name", "")
	return found



static func wipe_lines(act: int, in_debt: bool, last_name: String) -> PackedStringArray:
	var lines:= split(_t(NarrationTexts.WIPES.get(clampi(act, 0, 3), "")))
	if in_debt:
		lines.append(L.t(NarrationTexts.WIPE_DEBT))
	if last_name != "":
		lines.append(named(NarrationTexts.WIPE_LAST, last_name))
	return lines



static func longest_lived() -> String:
	var best:= ""
	var most:= -1
	for entry in Run.fallen_log:
		if int(entry.get("survived", 0)) > most:
			most = int(entry.get("survived", 0))
			best = entry.get("name", "")
	return best




static func clear_lines(calamity: String, first_fallen: String, with_four: bool = false) -> PackedStringArray:
	var lines:= split(_t(NarrationTexts.CLEARS.get(calamity, "")))
	lines.append("")
	lines.append(L.t(NarrationTexts.CLEAR_AFTER))
	lines.append(L.t(NarrationTexts.CLEAR_NO_LOSS) if first_fallen == "" else named(NarrationTexts.CLEAR_LOSS, first_fallen))
	if with_four:
		lines.append("")
		lines.append_array(split(L.t(NarrationTexts.FOUR)))
	return lines



static func dirty_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	var kinds:= []
	for one in Run.dirty_done:
		var kind: String = str(one.get("kind", ""))
		if kind in kinds or not NarrationTexts.DIRTY_LINES.has(kind):
			continue
		kinds.append(kind)
		lines.append(L.t(NarrationTexts.DIRTY_LINES[kind], { "town": Trade.shown_town(str(one.get("town", ""))) if str(one.get("town", "")) != "" else L.t("narration.that_town") }))
	if kinds.size() >= 2:
		lines.append(L.t(NarrationTexts.DIRTY_CLOSE))
	if not lines.is_empty():
		lines.insert(0, "")
	return lines



static func true_clear_lines(helped: bool, in_debt: bool) -> PackedStringArray:
	var lines:= split(L.t(NarrationTexts.TRUE_CLEAR))

	if helped:
		lines.append(L.t(NarrationTexts.TRUE_MIRROR))
	lines.append("")
	lines.append(L.t(NarrationTexts.TRUE_COUNT))
	lines.append(L.t(NarrationTexts.TRUE_RED if in_debt else NarrationTexts.TRUE_BLACK))
	return lines





const CLICK_DELAY:= 0.4



const NOTE_COLOR:= Color(0.78, 0.68, 0.48)



const SIDE_LINE_WIDTH:= 720
static func show(host: Control, lines: PackedStringArray, on_done: Callable = Callable(), force: bool = false, note: String = "", side: Control = null) -> ColorRect:
	if lines.is_empty() or (Settings.skip_narration and not force):
		if side != null and side.get_parent() == null:
			side.free()
		if on_done.is_valid():
			on_done.call()
		return null
	var overlay:= ColorRect.new()
	overlay.name = "Narration"
	overlay.color = Color(0.03, 0.03, 0.05, 0.97)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 90
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)
	var box:= VBoxContainer.new()
	box.name = "Lines"
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if side != null:
		var pair:= HBoxContainer.new()
		pair.name = "WithSide"
		pair.add_theme_constant_override("separation", 36)
		pair.mouse_filter = Control.MOUSE_FILTER_IGNORE
		center.add_child(pair)
		side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pair.add_child(side)
		box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pair.add_child(box)
	else:
		center.add_child(box)
	var labels: Array = []
	for line in lines:
		var label:= UI.make_label(line, 24)
		label.add_theme_color_override("font_color", TEXT_COLOR)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 1040 if side == null else SIDE_LINE_WIDTH
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.modulate.a = 0.0
		box.add_child(label)
		labels.append(label)
	if note != "":

		var note_box:= VBoxContainer.new()
		note_box.name = "Note"
		note_box.add_theme_constant_override("separation", 14)
		note_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note_box.modulate.a = 0.0
		var gap:= Control.new()
		gap.custom_minimum_size.y = 12
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note_box.add_child(gap)
		var rule:= ColorRect.new()
		rule.color = Color(NOTE_COLOR, 0.45)
		rule.custom_minimum_size = Vector2(360, 1)
		rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note_box.add_child(rule)
		var note_label:= UI.make_label(note, 18)
		note_label.name = "NoteText"
		note_label.add_theme_color_override("font_color", NOTE_COLOR)
		note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note_label.custom_minimum_size.x = 860
		note_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		note_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note_box.add_child(note_label)
		box.add_child(note_box)
		labels.append(note_box)
	var hint:= UI.make_label(L.t("narration.click"), 13)
	hint.name = "Hint"
	hint.add_theme_color_override("font_color", Color(0.5, 0.52, 0.6))
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint.position.y -= 40
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(hint)

	var state:= { "all": not Effects.enabled }
	var tween: Tween = null
	if Effects.enabled:
		tween = overlay.create_tween()
		for label in labels:
			tween.tween_property(label, "modulate:a", 1.0, 0.5)
			tween.tween_interval(0.2 if label is Label and label.text == "" else LINE_DELAY * Effects.speed)
		tween.tween_callback(func(): state["all"] = true)
	else:
		for label in labels:
			label.modulate.a = 1.0

	state["since"] = -100000 if state["all"] else -1
	if tween != null:
		tween.tween_callback(func(): state["since"] = Time.get_ticks_msec())
	var press:= func(event: InputEvent):
		if UI.is_advance_press(event):
			if not state["all"]:

				state["all"] = true
				if tween != null and tween.is_valid():
					tween.kill()
				for label in labels:
					label.modulate.a = 1.0
				if side != null and is_instance_valid(side) and side.has_method("finish"):
					side.finish()
				state["since"] = Time.get_ticks_msec()
			elif int(state["since"]) != -1 and Time.get_ticks_msec() - int(state["since"]) >= int(CLICK_DELAY * 1000):

				if overlay.is_queued_for_deletion():
					return
				overlay.queue_free()
				if on_done.is_valid():
					on_done.call()
	overlay.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton:
			overlay.accept_event()
		press.call(event))
	return overlay
