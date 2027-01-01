class_name Wager
extends RefCounted








const TARGETS:= ["van", "second", "final", "serpent"]
const RATES:= { "van": 1.5, "second": 2.0, "final": 2.5, "serpent": 3.0 }
const FALL_SHORT:= 0.7
const REVENGE:= 0.2
const COLOR:= Color(1.0, 0.78, 0.4)


static var pending:= ""



static func rank(target: String) -> int:
	return TARGETS.find(target) + 1



static func target_name(target: String) -> String:
	if target == "serpent" and not Records.serpent_met():
		return L.t("wager.target.serpent_hidden")
	return L.t("wager.target.%s" % target)


static func goal_text(target: String) -> String:
	if target == "serpent" and not Records.serpent_met():
		return L.t("wager.goal.serpent_hidden")
	return L.t("wager.goal.%s" % target)



static func choosable(target: String) -> bool:
	if target == "serpent":
		return Records.serpent_open()
	return target in TARGETS




const ENABLED:= false


static func shown() -> bool:
	return ENABLED and (int(Records.data.get("runs", 0)) >= 1 or Records.all_open())



static func revenge_for(target: String) -> float:
	var missed:= int(Records.data.get("wager_revenge", 0))
	return REVENGE if missed > 0 and rank(target) >= missed else 0.0



static func full_rate(target: String, bonus: float) -> float:
	return float(RATES.get(target, 1.0)) + bonus



static func reached_of(summary: Dictionary) -> int:
	if summary.get("serpent_slain", false):
		return 4
	return Renown.progress_of(summary)



static func rate_for(target: String, reached: int, bonus: float) -> float:
	var need:= rank(target)
	if need <= 0:
		return 1.0
	if reached >= need:
		return full_rate(target, bonus)
	if reached == need - 1:
		return 1.0
	return FALL_SHORT



static func rate_text(rate: float) -> String:
	return "×" + (str(snappedf(rate, 0.1)).trim_suffix(".0"))



static func part(target: String, bonus: float, reached: int, base: int) -> Array:
	var rate:= rate_for(target, reached, bonus)
	var key:= "wager.part.hit" if reached >= rank(target) else ("wager.part.near" if reached == rank(target) - 1 else "wager.part.short")
	return [L.t(key, { "target": target_name(target), "rate": rate_text(rate) }), roundi(base * (rate - 1.0))]



static func base_of(parts: Array, named_points: int) -> int:
	var total:= 0
	for one in parts:
		total += int(one[1])
	return maxi(total - named_points, 0)





static func live_reached() -> int:
	if Run.gate_wins.has("serpent"):
		return 4
	if Run.serpent:
		return 3
	if Run.beat_second:
		return 2
	if Run.beat_mid:
		return 1
	return 0



static func chip_shown() -> bool:
	return Run.fame_bet != "" and not Endless.active()



static func chip_text() -> String:
	var rate:= full_rate(Run.fame_bet, Run.fame_bet_bonus)
	var text:= L.t("wager.chip", { "target": target_name(Run.fame_bet), "rate": rate_text(rate) })
	if live_reached() >= rank(Run.fame_bet):
		text += L.t("wager.chip_done")
	return text



static func detail_lines(target: String, bonus: float) -> PackedStringArray:
	var lines: PackedStringArray = []
	lines.append(L.t("wager.detail.target", { "goal": goal_text(target), "rate": rate_text(full_rate(target, bonus)) }))
	if bonus > 0.0:
		lines.append(L.t("wager.detail.revenge", { "bonus": snappedf(bonus, 0.1) }))
	if rank(target) >= 2:
		lines.append(L.t("wager.detail.near", { "near": target_name(TARGETS[rank(target) - 2]) }))
	lines.append(L.t("wager.detail.short", { "rate": rate_text(FALL_SHORT) }))
	lines.append(L.t("wager.detail.keep"))
	return lines



static func make_chip(host: Control) -> Button:
	if not chip_shown():
		return null
	var button:= Button.new()
	button.name = "WagerChip"
	button.text = chip_text()
	button.add_theme_font_size_override("font_size", UI.fs(13))
	button.add_theme_color_override("font_color", COLOR)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.tooltip_text = "\n".join(detail_lines(Run.fame_bet, Run.fame_bet_bonus))
	button.pressed.connect(func(): open_detail(host))
	return button



static func open_detail(host: Control) -> Control:
	var old:= host.get_node_or_null("WagerDetail")
	if old != null:
		old.queue_free()
	Sfx.play("open")
	var shade:= ColorRect.new()
	shade.name = "WagerDetail"
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.z_index = 50
	UI.mark_modal(shade)
	host.add_child(shade)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.131, 0.103, 0.08)
	style.border_color = COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size.x = 620
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var title:= UI.make_label(L.t("wager.detail.title"), 24)
	title.add_theme_color_override("font_color", COLOR)
	box.add_child(title)
	var text:= UI.make_label("\n".join(detail_lines(Run.fame_bet, Run.fame_bet_bonus)), 16)
	text.name = "WagerDetailText"
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 580
	box.add_child(text)
	var hint:= UI.make_label(L.t("wager.detail.close"), 13)
	hint.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	box.add_child(hint)
	shade.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			Sfx.play("close")
			shade.queue_free())
	return shade
