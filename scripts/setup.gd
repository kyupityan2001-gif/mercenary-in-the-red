extends Control





const Battle:= preload("res://scripts/battle.gd")
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)

const HELP_ON_COLOR:= Color(0.55, 0.85, 1.0)

const VOW_ON_COLOR:= Color(1.0, 0.75, 0.45)

var origin:= Origins.DEFAULT
var difficulty:= 0
# クイックモードで出発するか
var quick:= false

var vows: Array = []

var helps: Array = []

var help_box: Control

var vows_button: Button
var helps_button: Button

var popup: Control

var hover_sound: AudioStreamPlayer
var origin_box: VBoxContainer

var origin_name: Label
var origin_detail: Label
var origin_rule: Label

var possible_label: Label

var origin_trial: Label
const TRIAL_COLOR:= Color(0.55, 0.95, 0.8)

var origin_column: Control
var middle_column: Control
var difficulty_column: Control
var depart_button: Button

var origin_icons: VBoxContainer

var origin_flavor: Label
var flavor_scroll: ScrollContainer
var difficulty_label: Label

var difficulty_frame: PanelContainer
var difficulty_milestone: Label

var difficulty_detail: Label

var rules_button: Button

var difficulty_next: Label
var lower_button: Button
var raise_button: Button

var help_note: Label

var picks: Array = ["", "", ""]

var named: Array = ["", "", ""]

var bet:= ""
var bet_button: Button

var hearth_pick:= ""
var hearth_button: Button

const HEARTH_PICK:= false

const FameCorner:= preload("res://scripts/fame_corner.gd")
const Ruins:= preload("res://scripts/ruins.gd")
var fame_corner


func _ready() -> void:
	Music.play(self, "title")
	Records.load_records()

	origin = Records.data.get("last_origin", Origins.DEFAULT)
	if not Origins.ORIGINS.has(origin) or not Origins.is_unlocked(origin):
		origin = Origins.DEFAULT
	difficulty = clampi(Records.data.get("last_difficulty", 0), 0, Records.selectable_difficulty())

	var last_picks: Array = Records.data.get("last_picks", [])
	for i in mini(last_picks.size(), picks.size()):
		picks[i] = String(last_picks[i])
	var last_named: Array = Records.data.get("last_named_picks", [])
	for i in mini(last_named.size(), named.size()):
		named[i] = String(last_named[i]) if String(last_named[i]) in Origins.named_choices() else ""

	# パスコードを入れた人は、コードの出自から始める（はじめてでも、最初の団に戻さない）
	if Guide.first_time() and Records.data.get("codes_used", []).is_empty():
		origin = "survivors"
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	_build_ui()
	_refresh()

	show_new_origins()
	# 記録が残らない開き方なら、遠征に出る直前に一度だけ注意の帯を出す
	StorageCheck.banner_before_departure(self)



func show_new_origins() -> bool:
	if not Records.announce_origins:
		return false
	var entries:= Records.take_new_origins()
	if entries.is_empty():
		return false
	RunEnd.open_reveals(self, entries)
	return true



func open_buy(id: String) -> void:
	if Records.buy_origin_block(id) != "":
		return
	var price:= Origins.price(id)
	var shown_name: String = Origins.origin_name(id) if not Origins.is_hidden(id) else L.t("setup.unknown")
	var box:= _open_popup("BuyPopup", L.t("setup.buy.title"), "")
	box.get_parent().custom_minimum_size.x = 620
	var ask:= UI.make_label(L.t("setup.buy.confirm", { "n": price, "name": shown_name, "left": Ruins.stock() - price }), 18)
	ask.name = "BuyAsk"
	ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	ask.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ask.custom_minimum_size.x = 560
	box.add_child(ask)
	if Origins.line_of(id) != "":
		var line_note:= UI.make_label(L.t("setup.buy.line_note", { "line": MercTypes.line_name(Origins.line_of(id)) }), 15)
		line_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		line_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line_note.custom_minimum_size.x = 560
		line_note.add_theme_color_override("font_color", SUB_COLOR)
		box.add_child(line_note)
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 12)
	box.add_child(buttons)
	var no:= UI.make_button(L.t("setup.buy.no"), hover_sound)
	no.name = "BuyNo"
	no.pressed.connect(close_popup)
	buttons.add_child(no)
	var yes:= UI.make_button(L.t("setup.buy.yes"), hover_sound)
	yes.name = "BuyYes"
	yes.add_theme_color_override("font_color", GOLD_COLOR)
	yes.pressed.connect(buy_origin.bind(id))
	buttons.add_child(yes)



func buy_origin(id: String) -> void:
	var entries:= Records.buy_origin(id)
	close_popup()
	if entries.is_empty():
		return
	origin = id
	_refresh()
	if fame_corner != null:
		fame_corner.refresh()
	RunEnd.open_reveals(self, entries)


func select_origin(id: String) -> void:
	if Origins.is_unlocked(id):
		origin = id
		_refresh()



func change_difficulty(step: int) -> void:
	difficulty = clampi(difficulty + step, 0, Records.selectable_difficulty())
	_refresh()



func toggle_vow(id: String) -> void:

	if not Records.vows_open():
		return
	if id in vows:
		vows.erase(id)
	else:
		vows.append(id)
	_refresh_help_note()



func toggle_help(id: String) -> void:
	if id in helps:
		helps.erase(id)
	else:
		helps.append(id)
	_refresh_help_note()



func depart() -> void:

	if Origins.is_pick(origin) and not picks_ready():
		return

	if Origins.is_named_pick(origin) and not named_ready():
		return
	Origins.picks = picks.duplicate() if Origins.is_pick(origin) else []
	if Origins.is_pick(origin):
		Records.data["last_picks"] = picks.duplicate()
	Origins.named_picks = named.duplicate() if Origins.is_named_pick(origin) else []
	if Origins.is_named_pick(origin):
		Records.data["last_named_picks"] = named.duplicate()
	Records.data["last_origin"] = origin
	Records.data["last_difficulty"] = difficulty
	Records.data["last_quick"] = quick
	Records.save_records()

	Wager.pending = bet if Wager.shown() and not quick else ""
	Battle.new_run(origin, difficulty, vows, helps, quick)
	Run.start_cap_from = Battle.party.size()

	if hearth_pick != "" and hearth_allowed() and not Records.guard_entry(hearth_pick).is_empty():
		Run.hearth_pick = hearth_pick
		Records.set_guard_away(hearth_pick, true)

	_leave_one_or_go()


# 難しさ 3：連れていけるのは 2人まで。多ければ、置いていく1人を選ばせる（2人になるまで）
func _leave_one_or_go() -> void:
	if Battle.party.size() > Run.start_party_cap():
		_open_leave_choice()
		return
	_go_after_party()


func _open_leave_choice() -> void:
	var box:= _open_popup("LeavePopup", L.t("setup.leave.title"), L.t("setup.leave.note", { "n": Run.start_party_cap() }))
	var row:= HBoxContainer.new()
	row.name = "LeaveRow"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	for merc: Merc in Battle.party:
		var column:= VBoxContainer.new()
		column.add_theme_constant_override("separation", 6)
		row.add_child(column)
		var picture:= TextureRect.new()
		picture.texture = merc.image if "image" in merc and merc.image != null else null
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(150, 150)
		column.add_child(picture)
		var line:= UI.make_label("%s\n%s ★%d・HP %d" % [MercTypes.shown_name(merc.display_name), merc.job_name, merc.tier, merc.max_hp], 15)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(line)
		var leave:= UI.make_button(L.t("setup.leave.pick"), hover_sound)
		leave.name = "Leave_" + str(Battle.party.find(merc))
		leave.pressed.connect(func():
			Battle.party.erase(merc)
			close_popup()
			_leave_one_or_go())
		column.add_child(leave)


func _go_after_party() -> void:
	if Origins.is_lottery(origin) and LotteryFlip.enabled:
		var flip:= LotteryFlip.new()
		flip.setup(Battle.party)
		flip.closed.connect(func(): SceneSwap.go(get_tree(), UI.CAMP_SCENE))
		add_child(flip)
		return
	SceneSwap.go(get_tree(), UI.CAMP_SCENE)



func named_ready() -> bool:
	var choices:= Origins.named_choices()
	var seen:= {}
	for id in named:
		if id == "" or id not in choices or seen.has(id):
			return false
		seen[id] = true
	return named.size() == Origins.PICK_COUNT



func set_named(index: int, id: String) -> void:
	if index < 0 or index >= named.size() or id not in Origins.named_choices():
		return
	for i in named.size():
		if named[i] == id:
			named[i] = ""
	named[index] = id
	close_popup()
	_refresh_icons()



func open_named(index: int) -> void:
	var box:= _open_popup("NamedPopup", L.t("setup.named.title", { "n": index + 1 }), L.t("setup.named.note"))
	var scroll:= ScrollContainer.new()
	scroll.name = "NamedScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(820, 430)
	box.add_child(scroll)
	var list:= VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	for id in Origins.named_choices():
		var row:= HBoxContainer.new()
		row.name = "NamedRow_" + id
		row.add_theme_constant_override("separation", 12)
		list.add_child(row)
		var picture:= TextureRect.new()
		picture.texture = load(Notables.image_path(id, MercTypes.TYPES["peasant"]["image"]))
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(52, 62)
		row.add_child(picture)
		var texts:= VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.custom_minimum_size.x = 400
		texts.add_theme_constant_override("separation", 0)
		row.add_child(texts)
		var name_line:= _one_line(17)
		name_line.text = Notables.full_name(id) + (L.t("setup.named.down") if Records.notable_down(id) else "") + (L.t("setup.named.taken", { "n": named.find(id) + 1 }) if id in named else "")
		texts.add_child(name_line)
		var power:= _one_line(13)
		power.text = Notables.describe_power(id)
		power.tooltip_text = UI.glue(Notables.describe_power(id))
		power.add_theme_color_override("font_color", SUB_COLOR)
		texts.add_child(power)
		var choose:= UI.make_button(L.t("setup.pick.choose"), hover_sound)
		choose.name = "NamedChoose"
		choose.custom_minimum_size = Vector2(100, 40)
		choose.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		choose.disabled = named[index] == id
		choose.pressed.connect(set_named.bind(index, id))
		row.add_child(choose)



func _build_named_tiles(team: HBoxContainer) -> void:
	if Origins.named_short() > 0:
		var short:= _wrapped(16)
		short.name = "NamedShort"
		short.text = L.t("setup.named.short", { "n": Origins.named_short() })
		short.add_theme_color_override("font_color", Color(1.0, 0.7, 0.5))
		team.add_child(short)
		return
	for i in named.size():
		var id: String = named[i] if named[i] in Origins.named_choices() else ""
		var tile:= VBoxContainer.new()
		tile.name = "NamedSlot_%d" % i
		tile.custom_minimum_size.x = 120
		tile.add_theme_constant_override("separation", 2)
		team.add_child(tile)
		if id != "":
			var picture:= TextureRect.new()
			picture.texture = load(Notables.image_path(id, MercTypes.TYPES["peasant"]["image"]))
			picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			picture.custom_minimum_size.y = 84
			tile.add_child(picture)
			var name_label:= Label.new()
			name_label.text = Notables.full_name(id)
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			name_label.custom_minimum_size.x = tile.custom_minimum_size.x
			name_label.add_theme_font_size_override("font_size", UI.fs(13))
			name_label.mouse_filter = Control.MOUSE_FILTER_PASS
			name_label.tooltip_text = UI.glue(Notables.describe_power(id))
			tile.add_child(name_label)
			var line: String = Notables.NOTABLES[id]["line"] if id != "foundling" else (Notables.foundling_line() if Notables.foundling_line() != "" else "盾")
			tile.add_child(UI.make_job_line(MercTypes.job_name(Paths.job("", line, 1)), 1, 12, Color(0.78, 0.78, 0.72)))
		else:
			var empty:= UI.make_label(L.t("setup.pick.empty", { "n": i + 1 }), 16)
			empty.custom_minimum_size = Vector2(tile.custom_minimum_size.x, 84)
			empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			empty.add_theme_color_override("font_color", SUB_COLOR)
			tile.add_child(empty)
		var button:= UI.make_button(L.t("setup.pick.change") if id != "" else L.t("setup.pick.choose"), hover_sound)
		button.name = "NamedButton"
		button.add_theme_font_size_override("font_size", UI.fs(14))
		button.pressed.connect(open_named.bind(i))
		tile.add_child(button)



func _build_lottery_tiles(team: HBoxContainer) -> void:
	for i in Origins.PICK_COUNT:
		var tile:= PanelContainer.new()
		tile.name = "LotterySlot_%d" % i
		tile.custom_minimum_size = Vector2(110, 130)
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0.16, 0.12, 0.09, 0.9)
		style.border_color = GOLD_COLOR
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		tile.add_theme_stylebox_override("panel", style)
		tile.tooltip_text = L.t("setup.lottery.tip")
		var mark:= UI.make_title("？", 54)
		mark.add_theme_color_override("font_color", Color(GOLD_COLOR, 0.8))
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(mark)
		team.add_child(tile)
	var note:= _wrapped(13)
	note.name = "LotteryNote"
	note.text = L.t("setup.lottery.note")
	note.custom_minimum_size.x = 160
	note.add_theme_color_override("font_color", SUB_COLOR)
	team.add_child(note)





func set_bet(target: String) -> void:
	bet = target if target == "" or Wager.choosable(target) else ""
	_refresh_help_note()



func open_bet() -> void:
	var note:= L.t("setup.bet.note")
	var missed:= int(Records.data.get("wager_revenge", 0))
	if missed > 0:
		note += "\n" + L.t("setup.bet.revenge", { "target": Wager.target_name(Wager.TARGETS[missed - 1]) })
	var box:= _open_popup("BetPopup", L.t("setup.bet.title"), note)
	var group:= ButtonGroup.new()
	for target in [""] + Wager.TARGETS:

		if target != "" and not Wager.choosable(target):
			continue
		var check:= CheckBox.new()
		check.name = "Bet_" + (target if target != "" else "none")
		check.button_group = group
		check.button_pressed = bet == target
		check.add_theme_font_size_override("font_size", UI.fs(17))
		check.custom_minimum_size.x = 800
		if target == "":
			check.text = L.t("setup.bet.none")
		else:
			var bonus:= Wager.revenge_for(target)
			check.text = L.t("setup.bet.line", { "goal": Wager.goal_text(target), "rate": Wager.rate_text(Wager.full_rate(target, bonus)) }) + (L.t("setup.bet.with_revenge") if bonus > 0.0 else "")
		check.mouse_entered.connect(hover_sound.play)
		check.set_meta("no_click", true)
		check.toggled.connect(func(on: bool): if on: Sfx.play("toggle_on"))
		check.pressed.connect(set_bet.bind(target))
		box.add_child(check)



func set_pick(index: int, job: String) -> void:
	if index < 0 or index >= picks.size() or job not in Origins.pickable_jobs():
		return
	picks[index] = job
	close_popup()
	_refresh_icons()



func picks_ready() -> bool:
	return picks.all(func(job): return job != "" and job in Origins.pickable_jobs())



func open_pick(index: int) -> void:
	var box:= _open_popup("PickPopup", L.t("setup.pick.title", { "n": index + 1 }), L.t("setup.pick.note"))
	for job in Origins.pickable_jobs():
		var row:= HBoxContainer.new()
		row.name = "PickRow_" + job
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var picture:= TextureRect.new()
		picture.texture = load(MercTypes.TYPES[job]["image"])
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(56, 64)
		row.add_child(picture)
		var texts:= VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.custom_minimum_size.x = 400
		texts.add_theme_constant_override("separation", 0)
		row.add_child(texts)
		var job_line:= UI.make_job_line(MercTypes.job_name(job), 1, 18, Color.WHITE)
		job_line.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		texts.add_child(job_line)
		var line:= _wrapped(14)
		line.text = _pick_line(job)
		line.add_theme_color_override("font_color", SUB_COLOR)
		line.tooltip_text = "%s\n%s" % [Traits.trait_name(Origins.pick_trait(job)), Traits.trait_text(Origins.pick_trait(job))]
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		texts.add_child(line)
		var choose:= UI.make_button(L.t("setup.pick.choose"), hover_sound)
		choose.name = "PickChoose"
		choose.custom_minimum_size = Vector2(110, 44)
		choose.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		choose.pressed.connect(set_pick.bind(index, job))
		row.add_child(choose)
	var closed: Array = Origins.PICK_JOBS.filter(func(job): return job not in Origins.pickable_jobs())
	if not closed.is_empty():
		var note:= _wrapped(13)
		note.text = L.t("setup.pick.closed", { "list": L.t("setup.sep.list").join(PackedStringArray(closed.map(func(job): return MercTypes.line_name(MercTypes.line_of(job))))) })
		note.add_theme_color_override("font_color", Color(0.68, 0.7, 0.78))
		box.add_child(note)



func _pick_line(job: String) -> String:
	return L.t("setup.pick.line", { "line": MercTypes.line_name(MercTypes.line_of(job)), "trait": Traits.trait_name(Origins.pick_trait(job)) })



func _build_pick_tiles(team: HBoxContainer) -> void:
	for i in picks.size():
		var job: String = picks[i] if picks[i] in Origins.pickable_jobs() else ""
		var tile:= VBoxContainer.new()
		tile.name = "PickSlot_%d" % i
		tile.custom_minimum_size.x = 120
		tile.add_theme_constant_override("separation", 2)
		team.add_child(tile)
		var picture:= TextureRect.new()
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size.y = 84
		if job != "":
			picture.texture = load(MercTypes.TYPES[job]["image"])
			tile.add_child(picture)
			tile.add_child(UI.make_job_line(MercTypes.job_name(job), 1, 14, Color.WHITE))
			var line:= Label.new()
			line.text = _pick_line(job)
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			line.custom_minimum_size.x = tile.custom_minimum_size.x
			line.add_theme_font_size_override("font_size", UI.fs(12))
			line.add_theme_color_override("font_color", Color(0.78, 0.78, 0.72))
			line.mouse_filter = Control.MOUSE_FILTER_PASS
			line.tooltip_text = "%s\n%s" % [Traits.trait_name(Origins.pick_trait(job)), Traits.trait_text(Origins.pick_trait(job))]
			tile.add_child(line)
		else:
			var empty:= UI.make_label(L.t("setup.pick.empty", { "n": i + 1 }), 16)
			empty.custom_minimum_size = Vector2(tile.custom_minimum_size.x, 84)
			empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			empty.add_theme_color_override("font_color", SUB_COLOR)
			tile.add_child(empty)
		var button:= UI.make_button(L.t("setup.pick.change") if job != "" else L.t("setup.pick.choose"), hover_sound)
		button.name = "PickButton"
		button.add_theme_font_size_override("font_size", UI.fs(14))
		button.pressed.connect(open_pick.bind(i))
		tile.add_child(button)




func _build_ui() -> void:
	theme = UI.make_theme()
	add_child(UI.make_background(Scenery.for_screen("setup")))
	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var top:= HBoxContainer.new()
	root.add_child(top)
	var back:= UI.make_button(L.t("setup.back"), hover_sound)
	back.pressed.connect(func(): SceneSwap.go(get_tree(), UI.TITLE_SCENE))
	top.add_child(back)
	var heading:= UI.make_title(L.t("setup.title"), 34)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)

	fame_corner = FameCorner.make(hover_sound)
	fame_corner.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fame_corner.on_changed = _refresh
	top.add_child(fame_corner)

	var spacer:= HBoxContainer.new()
	spacer.custom_minimum_size.x = 140
	spacer.alignment = BoxContainer.ALIGNMENT_END
	top.add_child(spacer)
	spacer.add_child(Guide.help_button(self, "setup"))
	spacer.add_child(OptionsMenu.corner_room())

	var columns:= HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 24)
	root.add_child(columns)


	var left:= VBoxContainer.new()
	left.custom_minimum_size.x = 290
	left.add_theme_constant_override("separation", 6)
	columns.add_child(left)
	left.add_child(_make_heading(L.t("setup.origin_head")))
	origin_box = VBoxContainer.new()
	origin_box.add_theme_constant_override("separation", 4)
	var origin_scroll:= ScrollContainer.new()
	origin_scroll.name = "OriginScroll"
	origin_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	origin_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	origin_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	origin_scroll.add_child(origin_box)
	left.add_child(origin_scroll)


	var middle:= VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	middle.clip_contents = true
	middle.add_theme_constant_override("separation", 8)

	var middle_scroll:= ScrollContainer.new()
	middle_scroll.name = "MiddleScroll"
	middle_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	columns.add_child(middle_scroll)
	middle_scroll.add_child(middle)

	origin_name = _wrapped(26)
	middle.add_child(origin_name)

	origin_detail = _wrapped(16)
	origin_detail.name = "OriginDetail"
	middle.add_child(origin_detail)
	origin_rule = _wrapped(15)
	origin_rule.name = "OriginRule"
	origin_rule.add_theme_color_override("font_color", Color(1.0, 0.86, 0.6))
	middle.add_child(origin_rule)

	origin_trial = _wrapped(15)
	origin_trial.name = "OriginTrial"
	origin_trial.add_theme_color_override("font_color", TRIAL_COLOR)
	origin_trial.visible = false
	middle.add_child(origin_trial)
	origin_icons = VBoxContainer.new()
	origin_icons.name = "OriginIcons"
	origin_icons.add_theme_constant_override("separation", 14)
	middle.add_child(origin_icons)

	flavor_scroll = ScrollContainer.new()
	flavor_scroll.name = "OriginFlavorScroll"
	flavor_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	flavor_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	flavor_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_child(flavor_scroll)
	origin_flavor = _wrapped(14)
	origin_flavor.name = "OriginFlavor"
	origin_flavor.add_theme_color_override("font_color", UI.FLAVOR_COLOR)
	origin_flavor.add_theme_font_override("font", UI.italic_font())
	origin_flavor.add_theme_constant_override("line_spacing", 3)
	origin_flavor.add_theme_constant_override("outline_size", 5)
	origin_flavor.add_theme_color_override("font_outline_color", Color(0.06, 0.05, 0.05, 0.85))
	flavor_scroll.add_child(origin_flavor)
	origin_column = left
	middle_column = middle


	var right:= VBoxContainer.new()
	right.custom_minimum_size.x = 380
	right.add_theme_constant_override("separation", 8)

	var right_scroll:= ScrollContainer.new()
	right_scroll.name = "RightScroll"
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_scroll.custom_minimum_size.x = 396
	columns.add_child(right_scroll)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.add_child(right)
	difficulty_column = right
	right.add_child(_make_heading(L.t("setup.difficulty_head")))
	var picker:= HBoxContainer.new()
	picker.alignment = BoxContainer.ALIGNMENT_CENTER
	picker.add_theme_constant_override("separation", 12)
	right.add_child(picker)
	lower_button = UI.make_button("◀", hover_sound)
	lower_button.pressed.connect(change_difficulty.bind(-1))
	picker.add_child(lower_button)
	difficulty_label = UI.make_label("", 30)
	difficulty_label.custom_minimum_size.x = 160

	difficulty_frame = PanelContainer.new()
	difficulty_frame.name = "DifficultyFrame"
	difficulty_frame.add_child(difficulty_label)
	picker.add_child(difficulty_frame)
	raise_button = UI.make_button("▶", hover_sound)
	raise_button.pressed.connect(change_difficulty.bind(1))
	picker.add_child(raise_button)

	difficulty_detail = _one_line(15)
	difficulty_detail.name = "DifficultyDetail"

	UI.fit_text(difficulty_detail, 15, 13, true)
	difficulty_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	right.add_child(difficulty_detail)

	difficulty_milestone = _one_line(15)
	difficulty_milestone.name = "DifficultyMilestone"
	UI.fit_text(difficulty_milestone, 15, 12, true)
	right.add_child(difficulty_milestone)
	rules_button = UI.make_button("", hover_sound)
	rules_button.name = "RulesButton"
	rules_button.add_theme_font_size_override("font_size", UI.fs(15))
	rules_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rules_button.pressed.connect(open_rules)
	right.add_child(rules_button)
	difficulty_next = _one_line(13)
	UI.fit_text(difficulty_next, 13, 11, true)
	difficulty_next.add_theme_color_override("font_color", SUB_COLOR)
	right.add_child(difficulty_next)
	var gap:= Control.new()
	gap.custom_minimum_size.y = 10
	right.add_child(gap)


	if Records.vows_open():
		vows_button = _make_popup_button("VowsButton", open_vows)
		right.add_child(vows_button)

	helps_button = _make_popup_button("HelpsButton", open_helps)
	right.add_child(helps_button)
	help_box = helps_button

	if Wager.shown():
		bet_button = _make_popup_button("BetButton", open_bet)
		right.add_child(bet_button)


	if HEARTH_PICK and not Records.hearth_entries().is_empty():
		hearth_button = _make_popup_button("HearthButton", open_hearth_pick)
		right.add_child(hearth_button)
	help_note = _one_line(14)
	UI.fit_text(help_note, 14, 12, true)
	help_note.name = "FameNote"
	help_note.add_theme_color_override("font_color", GOLD_COLOR)
	right.add_child(help_note)
	_refresh_help_note()


	var world_label:= UI.make_label(_possible_text(), 15)

	possible_label = world_label
	world_label.add_theme_color_override("font_color", SUB_COLOR)

	world_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	world_label.custom_minimum_size.x = 400

	world_label.add_theme_constant_override("outline_size", 6)
	world_label.add_theme_color_override("font_outline_color", Color(0.06, 0.05, 0.05, 0.9))
	root.add_child(world_label)

	depart_button = UI.make_button(L.t("setup.depart"), hover_sound)
	depart_button.name = "DepartButton"
	depart_button.custom_minimum_size = Vector2(280, 60)
	depart_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	depart_button.pressed.connect(depart)
	root.add_child(depart_button)



	if Narration.first_challenge() and not Settings.skip_narration:
		Narration.show_losses(self, func(): Guide.watch_setup.call_deferred(self))
	else:
		Guide.watch_setup.call_deferred(self)



func _wrapped(font_size: int) -> Label:
	var label:= UI.make_label("", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.custom_minimum_size.x = 200
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	return label



func _one_line(font_size: int) -> Label:
	var label:= UI.make_label("", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	return label



func _make_popup_button(button_name: String, on_pressed: Callable) -> Button:
	var button:= UI.make_button("", hover_sound)
	button.name = button_name
	button.custom_minimum_size = Vector2(260, 46)
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.add_theme_font_size_override("font_size", UI.fs(18))
	button.pressed.connect(on_pressed)
	return button



func _refresh_help_note() -> void:
	if help_note == null:
		return
	var percent: int = Vows.fame_percent(vows, helps)
	help_note.text = "" if vows.is_empty() and helps.is_empty() else L.t("setup.fame_note", { "sign": L.t("setup.plus") if percent >= 0 else "−", "amount": absi(percent), "aid": L.t("setup.with_aid") if not helps.is_empty() else "" })
	if vows_button != null:
		_paint_popup_button(vows_button, L.t("setup.vows_word"), vows, Vows.VOWS, VOW_ON_COLOR,
			L.t("setup.vows_about", { "percent": Vows.FAME_PER_VOW }))
	if helps_button != null:
		_paint_popup_button(helps_button, L.t("setup.helps_word"), helps, Vows.HELPS, HELP_ON_COLOR,
			L.t("setup.helps_about", { "percent": Vows.FAME_PER_HELP }))

	if bet_button != null:
		_paint_popup_button(bet_button, "", [bet] if bet != "" else [], { bet: { "name": "wager.target." + bet } }, Wager.COLOR, L.t("setup.bet.about"))
		bet_button.text = L.t("setup.bet.button_none") if bet == "" else L.t("wager.chip", { "target": Wager.target_name(bet), "rate": Wager.rate_text(Wager.full_rate(bet, Wager.revenge_for(bet))) })
		bet_button.tooltip_text = L.t("setup.press_to_pick", { "about": L.t("setup.bet.about") }) if bet == "" else "\n".join(Wager.detail_lines(bet, Wager.revenge_for(bet)))
	_paint_hearth_button()



func _paint_hearth_button() -> void:
	if hearth_button == null:
		return
	if hearth_pick != "" and Records.guard_entry(hearth_pick).is_empty():
		hearth_pick = ""
	hearth_button.visible = hearth_allowed()
	_paint_popup_button(hearth_button, "", [hearth_pick] if hearth_pick != "" else [], { hearth_pick: { "name": "r495.setup.title" } }, VOW_ON_COLOR, L.t("r495.setup.tip"))
	var picked:= Records.guard_entry(hearth_pick) if hearth_pick != "" else {}
	hearth_button.text = L.t("r495.setup.button_none") if picked.is_empty() else L.t("r495.setup.button", { "name": Hearth.plain_name(picked) })
	hearth_button.tooltip_text = L.t("r495.setup.tip")



func hearth_allowed() -> bool:
	return String(Origins.ORIGINS.get(origin, {}).get("recruit_kin", "")) == ""



func open_hearth_pick() -> void:
	var box:= _open_popup("HearthPopup", L.t("r495.setup.title"), L.t("r495.setup.note"))
	var none:= UI.make_button(L.t("r495.setup.none"), hover_sound)
	none.name = "HearthNone"
	none.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	none.custom_minimum_size = Vector2(240, UI.PRESS_MIN)
	none.pressed.connect(set_hearth_pick.bind(""))
	box.add_child(none)
	var scroll:= ScrollContainer.new()
	scroll.name = "HearthScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(820, 400)
	box.add_child(scroll)
	var list:= VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	for entry in Records.hearth_entries():
		var gid:= String(entry.get("gid", ""))
		var row:= HBoxContainer.new()
		row.name = "HearthRow_" + gid
		row.add_theme_constant_override("separation", 12)
		list.add_child(row)
		var merc:= SaveGame.unpack_merc(entry["pack"])
		var face:= TextureRect.new()
		face.texture = merc.image
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(56, 56)
		row.add_child(face)
		var words:= VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_theme_constant_override("separation", 0)
		row.add_child(words)
		var head:= UI.make_label("%s　%s %s" % [Hearth.called(entry), "★".repeat(Hearth.tier_of(entry)), merc.job_name], 16)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		head.clip_text = true
		head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		head.custom_minimum_size.x = 400
		words.add_child(head)
		var line:= UI.make_label(Hearth.run_line(Hearth.runs_of(entry)[-1]), 14)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		line.clip_text = true
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		line.custom_minimum_size.x = 400
		line.add_theme_color_override("font_color", SUB_COLOR)
		words.add_child(line)
		var pick:= UI.make_button(L.t("r495.setup.picked") if gid == hearth_pick else L.t("r495.setup.pick"), hover_sound)
		pick.name = "HearthPick"
		pick.custom_minimum_size = Vector2(170, UI.PRESS_MIN)
		pick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pick.disabled = gid == hearth_pick
		pick.pressed.connect(set_hearth_pick.bind(gid))
		row.add_child(pick)



func set_hearth_pick(gid: String) -> void:
	hearth_pick = gid
	close_popup()



func _paint_popup_button(button: Button, word: String, chosen: Array, table: Dictionary, on_color: Color, about: String) -> void:
	button.text = L.t("setup.popup_button", { "word": word, "count": chosen.size() })
	var names: PackedStringArray = []
	for id in chosen:
		names.append(L.t("setup.bullet") + L.t(table[id]["name"]))
	button.tooltip_text = (L.t("setup.chosen", { "word": word, "list": "\n".join(names) })) if not names.is_empty() else L.t("setup.press_to_pick", { "about": about })
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		if chosen.is_empty():
			button.remove_theme_color_override(state)
		else:
			button.add_theme_color_override(state, on_color)
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.229, 0.18, 0.14) if chosen.is_empty() else Color(on_color.r * 0.3, on_color.g * 0.3, on_color.b * 0.3)
	style.border_color = Color(0.45, 0.5, 0.6) if chosen.is_empty() else on_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	for state in ["normal", "hover", "pressed", "focus"]:
		var one:= style.duplicate() as StyleBoxFlat
		if state == "hover":
			one.bg_color = one.bg_color.lightened(0.12)
		button.add_theme_stylebox_override(state, one)


func _make_heading(text: String) -> Label:
	var label:= UI.make_label(text, 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 160
	label.add_theme_color_override("font_color", SUB_COLOR)
	return label


func _refresh() -> void:
	for child in origin_box.get_children():
		child.queue_free()

	var shown_count: int = Origins.ORIGINS.keys().filter(func(one): return not Origins.is_retired(one) and (Origins.line_of(one) == "" or Origins.is_unlocked(one) or Origins.price(one) > 0)).size()
	var tight: bool = shown_count > 10

	var tighter: bool = shown_count > 12
	origin_box.add_theme_constant_override("separation", 2 if tighter else 4)
	for id in Origins.ORIGINS:
		var info: Dictionary = Origins.ORIGINS[id]
		var unlocked:= Origins.is_unlocked(id)
		var hidden:= Origins.is_hidden(id)


		if not unlocked and Origins.line_of(id) != "" and Origins.price(id) <= 0:
			continue

		if Origins.is_retired(id):
			continue


		var shown_name: String = Origins.origin_name(id) if unlocked or not hidden else L.t("setup.unknown")

		if unlocked and Origins.is_trial(id):
			shown_name += L.t("setup.trial_mark")

		var text: String = shown_name if unlocked else ("%s\n%s" % [shown_name, Origins.unlock_text(id, false)] if not hidden else shown_name)
		var button:= UI.make_button(text, hover_sound)

		button.custom_minimum_size.y = (34 if tight else 40) if unlocked else ((38 if tight else 44) if not hidden else 34)
		if tighter:
			button.custom_minimum_size.y = 28 if unlocked or hidden else 34
		button.disabled = not unlocked

		button.tooltip_text = UI.glue("%s\n%s" % [Origins.origin_name(id), Origins.origin_text(id)]) if unlocked else ""
		if not unlocked:
			button.name = "LockedOrigin" if not hidden else "HiddenOrigin"
			button.add_theme_font_size_override("font_size", UI.fs(11))
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

			button.clip_text = false
			button.custom_minimum_size.x = 10

			button.add_theme_color_override("font_disabled_color", Color(0.68, 0.7, 0.78))
			button.tooltip_text = Origins.unlock_text(id) if not hidden else L.t("setup.hidden_origin", { "text": Origins.unlock_text(id) })
			if hidden:
				button.mouse_entered.connect(func():
					origin_name.text = L.t("setup.hidden_origin_name")
					origin_detail.text = UI.glue(L.t("setup.unlock_condition", { "text": Origins.unlock_text(id).replace("\n", " ") }))
					origin_rule.text = ""
					origin_rule.visible = false
					origin_trial.visible = false

					origin_flavor.text = "")
				button.mouse_exited.connect(_refresh_detail)

			if Origins.price(id) > 0 and not Records.all_open():
				_add_buy_button(button, id)
		else:
			button.add_theme_font_size_override("font_size", UI.fs(15 if tighter else 17))
		button.pressed.connect(select_origin.bind(id))
		if hidden and unlocked:
			button.add_theme_color_override("font_color", Origins.HIDDEN_COLOR)
		if id == origin:
			button.add_theme_color_override("font_color", GOLD_COLOR)
			button.add_theme_color_override("font_hover_color", GOLD_COLOR)
		origin_box.add_child(button)
	_refresh_detail()

	_paint_hearth_button()
	_refresh_icons()




const BUY_WIDTH:= 92
func _add_buy_button(row: Button, id: String) -> Button:
	var price:= Origins.price(id)
	var left:= price - Ruins.stock()
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style:= row.get_theme_stylebox(state)
		if style != null:
			var wide:= style.duplicate() as StyleBox
			wide.content_margin_right = maxf(style.content_margin_right, 0.0) + BUY_WIDTH + 6
			row.add_theme_stylebox_override(state, wide)
	row.custom_minimum_size.y = maxf(row.custom_minimum_size.y, 38)
	var buy:= Button.new()
	buy.name = "BuyOrigin"
	buy.text = L.t("setup.buy.button", { "n": price }) if left <= 0 else L.t("setup.buy.short", { "n": price, "left": left })
	buy.disabled = left > 0
	buy.add_theme_font_size_override("font_size", UI.fs(11))
	buy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	buy.add_theme_color_override("font_color", GOLD_COLOR)
	buy.add_theme_color_override("font_hover_color", GOLD_COLOR.lightened(0.3))
	buy.add_theme_color_override("font_disabled_color", Color(0.78, 0.7, 0.5))
	buy.tooltip_text = L.t("setup.buy.tip", { "n": price, "stock": Ruins.stock() }) if left <= 0 else L.t("setup.buy.short_tip", { "n": price, "left": left, "stock": Ruins.stock() })
	buy.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	buy.offset_left = -BUY_WIDTH - 3
	buy.offset_right = -3
	buy.offset_top = 3
	buy.offset_bottom = -3
	buy.mouse_entered.connect(hover_sound.play)
	buy.pressed.connect(open_buy.bind(id))
	row.add_child(buy)
	return buy



func _possible_text() -> String:
	var possible: PackedStringArray = []
	var fixed:= Origins.fixed_calamity(origin)
	for calamity in Records.open_calamities():
		if fixed == "" or calamity == fixed:
			possible.append(Calamities.calamity_name(calamity))
	return L.t("setup.possible", { "list": L.t("setup.sep.list").join(possible), "world": load("res://scripts/records_screen.gd").world_text() })




func _refresh_detail() -> void:
	if possible_label != null:
		possible_label.text = _possible_text()
	var rule:= Origins.origin_rule(origin)
	origin_name.text = Origins.origin_name(origin) + (L.t("setup.trial_mark") if Origins.is_trial(origin) else "")

	origin_detail.text = UI.glue(Origins.origin_text(origin))
	origin_rule.text = UI.glue(L.t("setup.rule", { "rule": rule })) if rule != "" else ""
	origin_rule.visible = rule != ""

	origin_trial.text = L.t("setup.trial_line") if Origins.is_trial(origin) else ""
	origin_trial.visible = Origins.is_trial(origin)
	origin_detail.tooltip_text = UI.glue(L.t("setup.origin_tip", { "name": Origins.origin_name(origin), "text": Origins.origin_text(origin), "rule": rule if rule != "" else L.t("setup.none") }))
	origin_rule.tooltip_text = origin_detail.tooltip_text
	origin_name.tooltip_text = origin_detail.tooltip_text
	origin_name.mouse_filter = Control.MOUSE_FILTER_PASS
	_refresh_flavor()



func _refresh_flavor() -> void:
	if origin_flavor == null:
		return
	var text:= Origins.origin_flavor(origin)
	if origin_flavor.text == text:
		return
	origin_flavor.text = text
	flavor_scroll.scroll_vertical = 0
	if Effects.enabled and is_inside_tree():
		origin_flavor.modulate.a = 0.0
		var fade:= create_tween()
		fade.tween_property(origin_flavor, "modulate:a", 1.0, 0.3)
	else:
		origin_flavor.modulate.a = 1.0



func _refresh_icons() -> void:

	var chosen: Dictionary = Origins.ORIGINS[origin]
	for child in origin_icons.get_children():
		child.queue_free()
	var numbers:= HBoxContainer.new()
	numbers.add_theme_constant_override("separation", 22)
	origin_icons.add_child(numbers)
	var front: int = Origins.front_party(origin)
	numbers.add_child(Icons.number("gold", L.t("setup.start_gold"), str(int(chosen["gold"]) / 2 if difficulty >= 9 else chosen["gold"]), "", 24, 20, GOLD_COLOR))
	numbers.add_child(Icons.number("party", L.t("setup.party_cap"), str(front) if front == chosen["max_party"] else "%d → %d" % [front, mini(front + 2, Origins.party_cap(origin))],
		"" if front == chosen["max_party"] else L.t("setup.party_grows"), 24, 20))
	var team:= HBoxContainer.new()
	team.add_theme_constant_override("separation", 6)
	origin_icons.add_child(team)

	var picking:= Origins.is_pick(origin)

	var naming:= Origins.is_named_pick(origin)
	var drawing:= Origins.is_lottery(origin)
	if depart_button != null:
		depart_button.disabled = (picking and not picks_ready()) or (naming and not named_ready())
		depart_button.tooltip_text = (L.t("setup.named.need") if naming else L.t("setup.pick.need")) if depart_button.disabled else ""
	if picking:
		_build_pick_tiles(team)
	elif naming:
		_build_named_tiles(team)
	elif drawing:
		_build_lottery_tiles(team)
	for i in (0 if picking or naming or drawing else chosen["party"].size()):
		var start_id: String = Origins.start_type(chosen["party"][i])
		var type: Dictionary = MercTypes.TYPES[start_id]
		var tile_kin: String = chosen.get("kins", [])[i] if i < chosen.get("kins", []).size() else ""
		var kin_picture: String = MercTypes.kin_image(tile_kin, MercTypes.line_of(chosen["party"][i]), int(type.get("tier", 1)))
		var tile:= VBoxContainer.new()

		tile.custom_minimum_size.x = 100 if chosen["party"].size() <= 4 else 84
		tile.add_theme_constant_override("separation", 0)
		team.add_child(tile)
		var picture:= TextureRect.new()
		picture.texture = load(kin_picture if kin_picture != "" and ResourceLoader.exists(kin_picture) else type["image"])
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size.y = 84
		tile.add_child(picture)
		tile.add_child(UI.make_job_line(MercTypes.job_name(start_id), type["tier"], 14, Color.WHITE))

		var tile_background: String = Origins.START_BACKGROUNDS.get(origin, [])[i] if i < Origins.START_BACKGROUNDS.get(origin, []).size() else ""
		if tile_background != "":
			var background_label:= Label.new()
			background_label.text = Backgrounds.background_name(tile_background)
			background_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			background_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			background_label.custom_minimum_size.x = tile.custom_minimum_size.x
			background_label.add_theme_font_size_override("font_size", UI.fs(12))
			background_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.72))
			background_label.mouse_filter = Control.MOUSE_FILTER_PASS
			background_label.tooltip_text = Backgrounds.describe(tile_background, type["tier"])
			tile.add_child(background_label)
		var tile_numbers:= HBoxContainer.new()
		tile_numbers.alignment = BoxContainer.ALIGNMENT_CENTER
		tile_numbers.add_theme_constant_override("separation", 6)
		tile.add_child(tile_numbers)

		var hp_chip:= Icons.number("hp", "HP", str(type["max_hp"] * Merc.kin_hp_percent(tile_kin) / 100 + Backgrounds.stat(tile_background, "max_hp")), Merc.kin_line(tile_kin), 14, 13)
		tile_numbers.add_child(hp_chip)
		for item_id in chosen.get("gear", {}).get(i, []):
			var gear:= TextureRect.new()
			gear.texture = Equipment.icon(item_id)
			gear.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			gear.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			gear.custom_minimum_size = Vector2(20, 20)
			gear.tooltip_text = "%s\n%s" % [Equipment.item_name(item_id), Equipment.describe(item_id)]
			tile_numbers.add_child(gear)

	difficulty_label.text = L.t("setup.difficulty", { "level": difficulty })
	_refresh_milestone()
	lower_button.disabled = difficulty <= 0
	raise_button.disabled = difficulty >= Records.selectable_difficulty()

	difficulty_detail.text = L.t("setup.standard") if difficulty == 0 else L.t("setup.added_rule", { "rule": L.t(Run.DIFFICULTY_RULES[difficulty]) })
	difficulty_detail.tooltip_text = "" if difficulty == 0 else L.t("setup.added_rule_tip", { "level": difficulty, "rule": L.t(Run.DIFFICULTY_RULES[difficulty]) })
	rules_button.text = L.t("setup.earlier_rules", { "count": maxi(difficulty - 1, 0) })
	rules_button.disabled = difficulty <= 1
	difficulty_next.text = L.t("setup.next_level", { "level": Records.selectable_difficulty(), "next": Records.selectable_difficulty() + 1 }) \
		if Records.selectable_difficulty() < Records.MAX_DIFFICULTY else ""
	# 0 と 1 は、だれ向けかを添える（0 は初めての人、1 は経験者）
	if difficulty <= Records.FREE_DIFFICULTY:
		difficulty_next.text = L.t("setup.audience.%d" % difficulty) + ("\n" + difficulty_next.text if difficulty_next.text != "" else "")



func _refresh_milestone() -> void:
	var milestone: bool = Run.is_milestone(difficulty)
	var color: Color = Run.MILESTONE_COLORS[Run.MILESTONES[difficulty]] if milestone else Color(1, 1, 1, 0.12)
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(color.r, color.g, color.b, 0.16) if milestone else Color(0, 0, 0, 0)
	style.border_color = color
	style.set_border_width_all(3 if milestone else 1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	difficulty_frame.add_theme_stylebox_override("panel", style)
	if milestone:
		difficulty_label.add_theme_color_override("font_color", color.lightened(0.15))
	else:
		difficulty_label.remove_theme_color_override("font_color")
	difficulty_milestone.text = L.t("run.difficulty_milestone") if milestone else ""
	difficulty_milestone.add_theme_color_override("font_color", color)





func _open_popup(popup_name: String, title: String, top_note: String) -> VBoxContainer:
	close_popup()
	Sfx.play("open")
	var shade:= ColorRect.new()
	shade.name = popup_name
	shade.color = Color(0, 0, 0, 0.7)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)

	shade.z_index = 30
	shade.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close_popup())
	add_child(shade)
	popup = shade
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.118, 0.092)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size.x = 860
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var head:= HBoxContainer.new()
	box.add_child(head)
	var title_label:= UI.make_label(title, 26)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title_label)
	var close:= UI.make_button(L.t("setup.close"), hover_sound)
	close.pressed.connect(close_popup)
	head.add_child(close)
	if top_note != "":
		var note:= UI.make_label(top_note, 15)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_color_override("font_color", GOLD_COLOR)
		box.add_child(note)
	return box



func _unhandled_key_input(event: InputEvent) -> void:
	if popup != null and is_instance_valid(popup) and event.is_action_pressed("ui_cancel"):
		close_popup()
		get_viewport().set_input_as_handled()



func close_popup() -> void:
	if popup != null and is_instance_valid(popup):
		Sfx.play("close")
		popup.queue_free()
	popup = null
	_refresh_help_note()



func _add_checks(box: VBoxContainer, table: Dictionary, chosen: Array, prefix: String, on_toggle: Callable) -> void:
	for id in table:
		var check:= CheckBox.new()
		check.name = prefix + id
		check.text = "%s — %s" % [L.t(table[id]["name"]), L.t(table[id]["text"])]
		check.button_pressed = id in chosen
		check.add_theme_font_size_override("font_size", UI.fs(16))
		check.clip_text = true
		check.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		check.custom_minimum_size.x = 800
		check.tooltip_text = "%s\n%s" % [L.t(table[id]["name"]), L.t(table[id]["text"])]
		check.mouse_entered.connect(hover_sound.play)

		check.set_meta("no_click", true)
		check.toggled.connect(func(on: bool): Sfx.play("toggle_on" if on else "toggle_off"))
		check.pressed.connect(on_toggle.bind(id))
		box.add_child(check)



func open_vows() -> void:
	if not Records.vows_open():
		return
	var box:= _open_popup("VowsPopup", L.t("setup.vows_title"),
		L.t("setup.vows_popup_note", { "percent": Vows.FAME_PER_VOW }))
	_add_checks(box, Vows.VOWS, vows, "Vow_", toggle_vow)
	_add_fame_line(box)



func open_helps() -> void:
	var box:= _open_popup("HelpsPopup", L.t("setup.helps_title"),
		L.t("setup.helps_popup_note", { "percent": Vows.FAME_PER_HELP }))
	_add_checks(box, Vows.HELPS, helps, "Help_", toggle_help)
	_add_fame_line(box)



func _add_fame_line(box: VBoxContainer) -> void:
	var line:= UI.make_label("", 15)
	line.name = "PopupFame"
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.add_theme_color_override("font_color", SUB_COLOR)
	var update:= func():
		if is_instance_valid(line):
			var percent: int = Vows.fame_percent(vows, helps)
			line.text = L.t("setup.fame_line", { "sign": L.t("setup.plus") if percent >= 0 else "−", "amount": absi(percent), "vows": vows.size(), "helps": helps.size() })
	update.call()
	for check in box.find_children("*", "CheckBox", true, false):
		check.pressed.connect(update)
	box.add_child(line)



# 難しさ level で足される決まりと、それまでに足された決まり（すべて効く）の文
static func rules_text(level: int) -> String:
	if level <= 0:
		return L.t("setup.standard") + "\n" + L.t("setup.rules_none")
	var lines: PackedStringArray = []
	lines.append(L.t("setup.rules_this"))
	lines.append(L.t("setup.rules_line", { "level": level, "rule": L.t(Run.DIFFICULTY_RULES[level]) }))
	if level > 1:
		lines.append("")
		lines.append(L.t("setup.rules_before"))
		for number in range(level - 1, 0, -1):
			lines.append(L.t("setup.rules_line", { "level": number, "rule": L.t(Run.DIFFICULTY_RULES[number]) }))
	return "\n".join(lines)


func open_rules() -> void:
	var box:= _open_popup("RulesPopup", L.t("setup.rules_title", { "level": difficulty }), "")
	if difficulty <= 0:
		var none:= UI.make_label(rules_text(0), 16)
		none.name = "RulesList"
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size.x = 800
		box.add_child(none)
		return
	# 番号の札と、字下げをそろえた文で1行ずつ。今の段階は金色で目立たせる
	var scroll:= ScrollContainer.new()
	scroll.name = "RulesList"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(840, mini(difficulty * 60 + 80, 520))
	box.add_child(scroll)
	var rows:= VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	rows.custom_minimum_size.x = 820
	scroll.add_child(rows)
	rows.add_child(_rules_head(L.t("setup.rules_this")))
	rows.add_child(_rules_row(difficulty, true))
	if difficulty > 1:
		rows.add_child(_rules_head(L.t("setup.rules_before")))
		for number in range(difficulty - 1, 0, -1):
			rows.add_child(_rules_row(number, false))


func _rules_head(text: String) -> Label:
	var head:= UI.make_label(text, 14)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_theme_color_override("font_color", Color(0.75, 0.7, 0.6))
	return head


func _rules_row(number: int, now: bool) -> PanelContainer:
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.45, 0.33, 0.1, 0.4) if now else (Color(1, 1, 1, 0.04) if number % 2 == 0 else Color(1, 1, 1, 0.09))
	style.border_color = Color("#d9a441") if now else Color.TRANSPARENT
	style.set_border_width_all(1 if now else 0)
	style.set_corner_radius_all(5)
	style.content_margin_left = 8
	style.content_margin_right = 10
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	var badge:= PanelContainer.new()
	var badge_style:= StyleBoxFlat.new()
	badge_style.bg_color = Color("#d9a441") if now else Color(0.25, 0.2, 0.15)
	badge_style.set_corner_radius_all(4)
	badge.add_theme_stylebox_override("panel", badge_style)
	badge.custom_minimum_size = Vector2(44, 30)
	badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var number_label:= UI.make_label(str(number), 17)
	number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number_label.add_theme_color_override("font_color", Color("#2a1a10") if now else Color("#e8b84a"))
	badge.add_child(number_label)
	row.add_child(badge)
	var text:= UI.make_label(L.t(Run.DIFFICULTY_RULES[number]), 16)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.custom_minimum_size.x = 720
	row.add_child(text)
	return panel
