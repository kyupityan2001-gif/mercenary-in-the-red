class_name CombatantView
extends PanelContainer






signal clicked(view: CombatantView)
# 賭け試合・友人戦：傭兵をつかんで動かす（押してすぐ離したら詳細、押したまま動かしたら入れ替え）
signal drag_started(view: CombatantView, at: Vector2)
signal drag_moved(view: CombatantView, at: Vector2)
signal drag_ended(view: CombatantView, at: Vector2)

signal tooltip_requested(target: Control, text: String)
signal tooltip_hidden

signal skill_pressed(view: CombatantView, slot: String)

signal flee_pressed(view: CombatantView)
# 予告の数字にカーソルが乗った・離れた（act: 札の何枚目か。-1 は今の札）
signal intent_hovered(view: CombatantView, act: int, target: Control)
signal intent_unhovered


const WIDTH:= 140

const COMPACT_WIDTH:= 114

const IMAGE_SCALE:= 0.75
const COMPACT_IMAGE_SCALE:= 0.6












const INFO_HEIGHT:= 174
const COMPACT_INFO_HEIGHT:= 223
const INTENT_HEIGHT:= 60
const COMPACT_INTENT_HEIGHT:= 58

const FORECAST_SLOT_HEIGHT:= 24

const WIDE_WIDTH:= 174

const WIDE_ARMOR_BAR_WIDTH:= 64


const BARS_SIDE_BY_SIDE:= false

const FIELD_ROOM_HEIGHT:= 397

const ART_OVERLAP:= 44
const COMPACT_ART_OVERLAP:= 38


const ART_FILL_SOURCE:= 190.0



static func info_height_for(p_compact: bool, p_wide: bool = false) -> int:
	if p_compact:
		return COMPACT_INFO_HEIGHT
	return INFO_HEIGHT - (ARMOR_BAR_HEIGHT.x + ROW_GAP if p_wide and BARS_SIDE_BY_SIDE else 0)




static func art_zone_height(p_compact: bool, p_wide: bool = false, room: int = FIELD_ROOM_HEIGHT, reserve: int = 0) -> int:
	var info:= info_height_for(p_compact, p_wide)
	var enemy_room: int = room - 8 - ROW_GAP * 2 - (COMPACT_INTENT_HEIGHT if p_compact else INTENT_HEIGHT) - info
	var merc_room: int = room - reserve - 8 - ROW_GAP * 2 - FORECAST_SLOT_HEIGHT - info
	return mini(enemy_room, merc_room)



static func art_height_for(p_compact: bool, p_wide: bool = false, room: int = FIELD_ROOM_HEIGHT, reserve: int = 0) -> int:
	return art_zone_height(p_compact, p_wide, room, reserve) + (COMPACT_ART_OVERLAP if p_compact else ART_OVERLAP)



static func merc_height(p_compact: bool, p_wide: bool = false, room: int = FIELD_ROOM_HEIGHT, reserve: int = 0) -> int:
	return FORECAST_SLOT_HEIGHT + art_zone_height(p_compact, p_wide, room, reserve) + info_height_for(p_compact, p_wide) + 8 + ROW_GAP * 2

const ROW_GAP:= 2
const MERC_NAME_HEIGHT:= Vector2i(30, 26)
const JOB_HEIGHT:= Vector2i(26, 26)

const MERC_MARKS_HEIGHT:= Vector2i(54, 52)
const ENEMY_MARKS_HEIGHT:= Vector2i(30, 26)
const ARMOR_BAR_HEIGHT:= Vector2i(26, 26)
const HP_BAR_HEIGHT:= Vector2i(30, 26)
const STATUS_HEIGHT:= Vector2i(60, 57)
const TARGET_COLOR:= Color(1.0, 0.85, 0.3)
const HIGHLIGHT_COLOR:= Color(0.5, 0.8, 1.0)
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const FORECAST_COLOR:= Color(0.7, 0.15, 0.15)

const FORECAST_SAFE_COLOR:= Color(0.25, 0.3, 0.38)

const FORECAST_GRIT_COLOR:= Color(0.62, 0.46, 0.08)

const GRIT_COLOR:= Color(0.7, 0.52, 0.12, 0.9)
const GRIT_TEXT:= "cv.grit_text"

const GRIT_WORD:= "古参の意地"

const GRIT_AT_ONE_TEXT:= "cv.grit_at_one_text"

const DAZE_WORD:= "朦朧"

const CAP_WORD:= "耐える"

const MOVED_WORD:= "動かされる"

const GUESS_WORD:= "目安"

const INTENT_COLOR:= Color(1.0, 0.8, 0.4)
const ENEMY_TRAIT_COLOR:= Color(1.0, 0.7, 0.45)

var combatant: Combatant

var compact:= false

var wide:= false

var side_bars:= false
var targetable:= false
var hovered:= false

var highlighted:= false
var last_hp:= 0

var motion_tween: Tween
var rest_position:= Vector2.ZERO

var was_dead:= false

var fall_delay:= 0.0

var last_statuses:= {}
# 前回と同じなら、行動の札・状態の印を作り直さない（賭け試合などで重くなるのを防ぐ）
var _intent_key:= ""
var _status_key:= ""

var frame_style: StyleBoxFlat

var intent_box: HFlowContainer
var intent_label: Label
var body: TextureRect

var art_zone: Control
var crowd: HordeCrowd
var info_zone: Control

var small_line: HBoxContainer
var front_tag: Control


var grit_tag: Control
var grit_ready:= false
# 気絶から覚めたばかりで、次の番は気絶しない（気絶耐性）
var stun_guard:= false
var stun_guard_tag: Control
var block_tag: PanelContainer

var sturdy:= 0
var sturdy_text:= ""

var shoulder:= 0
var armor_tag: PanelContainer

const ARMOR_TEXT_MERC:= "cv.armor_text_merc"


var forecast_tag: PanelContainer

var forecast_text:= ""

var forecast_slot: Control

var weapon_tag: Control

var leader_tag: Control
var hp_bar: ProgressBar


var armor_bar: ProgressBar
var armor_label: Label

var armor_top_seen:= 0
const ARMOR_BAR_COLOR:= Color(0.5, 0.6, 0.72)
var hp_label: Label


var cap_label: Label
var turn_now:= 0
var snipe_name:= ""

var behind_mark:= false

var moved_mark:= 0
var status_box: FlowContainer
# 賭け試合の並べた形：状態を絵の横に縦に並べている
var side_status:= false

var status_zone: VBoxContainer
var status_room:= 0.0

var skill_button: Button

var armor_skill_button: Button

var mark_chips: Array = []

var flee_button: Button

var cell_width:= 0
# 賭け試合・友人戦の並び：絵のすぐ下にHP、その下に状態（バフ・デバフ）、名前は一番下
var stacked:= false
var status_rows_max:= 2
var drag_press:= Vector2(-1, -1)
var dragging:= false
const DRAG_SLOP:= 14.0
# 上側（予告）を押したときに出す詳細
var upper_detail: Control
# 相手の札ごとの数字（札の番号 → 数字の印）。矢印の出どころ
var intent_act_groups: Dictionary = {}
var last_intent_parts: Array = []

var link_gap:= 0

var field_height:= FIELD_ROOM_HEIGHT
var merc_reserve:= 0



const KIND_COLOR:= Color(0.62, 0.8, 0.78)


func setup(p_combatant: Combatant, show_intent: bool, p_compact: bool = false) -> void:
	combatant = p_combatant
	compact = p_compact
	wide = not compact and my_width() >= WIDE_WIDTH
	side_bars = wide and BARS_SIDE_BY_SIDE

	set_meta("detail", { "kind": "combatant", "who": combatant })
	last_hp = combatant.hp
	custom_minimum_size.x = my_width()

	size_flags_vertical = Control.SIZE_SHRINK_END


	frame_style = StyleBoxFlat.new()
	frame_style.set_border_width_all(2)
	frame_style.set_corner_radius_all(10)
	frame_style.set_content_margin_all(6)

	frame_style.content_margin_top = 4
	frame_style.content_margin_bottom = 4

	if my_width() < 84:
		frame_style.content_margin_left = 2
		frame_style.content_margin_right = 2
	add_theme_stylebox_override("panel", frame_style)
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))

	item_rect_changed.connect(_rekeep_forecast)

	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", ROW_GAP)
	add_child(column)

	if show_intent:

		var intent_column:= VBoxContainer.new()
		intent_column.alignment = BoxContainer.ALIGNMENT_END
		intent_column.add_theme_constant_override("separation", 0)
		intent_column.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var intent_zone:= _fixed_row("IntentZone", _font(INTENT_HEIGHT, COMPACT_INTENT_HEIGHT), intent_column)

		intent_zone.z_index = 1
		column.add_child(intent_zone)
		intent_box = HFlowContainer.new()
		intent_box.alignment = FlowContainer.ALIGNMENT_CENTER
		intent_box.add_theme_constant_override("h_separation", 6)
		intent_box.add_theme_constant_override("v_separation", 0)
		intent_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		intent_column.add_child(intent_box)
		intent_box.item_rect_changed.connect(func(): _shift_forecast.call_deferred())
		intent_label = UI.make_label("", _font(13, 12))
		intent_label.name = "IntentWord"

		intent_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		intent_label.clip_text = true
		intent_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		intent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		intent_label.mouse_filter = Control.MOUSE_FILTER_PASS
		intent_label.add_theme_color_override("font_color", INTENT_COLOR)
		intent_label.add_theme_constant_override("line_spacing", 0)
		intent_column.add_child(intent_label)

	if combatant is Merc:



		forecast_slot = Control.new()
		forecast_slot.custom_minimum_size.y = FORECAST_SLOT_HEIGHT
		forecast_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(forecast_slot)

	body = TextureRect.new()

	body.texture = combatant.image

	if combatant is Enemy and not combatant.revenant.is_empty():
		body.flip_h = true
		body.self_modulate = Enemy.REVENANT_TINT

	if combatant is Enemy and combatant.mirrored:
		body.flip_h = true

	if combatant is Merc and combatant.undead and combatant.kin != "skeleton":
		body.self_modulate = Merc.BONE_TINT

	if combatant is Merc and CursedBlade.holds(combatant):
		body.self_modulate = CursedBlade.aura_tint(CursedBlade.stage_of_id(combatant.weapon))

	body.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	body.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	var fill_scale: float = maxf(COMPACT_IMAGE_SCALE if compact else IMAGE_SCALE, art_height_for(compact, wide, field_height, merc_reserve) / ART_FILL_SOURCE)
	body.custom_minimum_size = combatant.image_size * fill_scale

	if combatant is Enemy and combatant.revenant.is_empty() and not combatant.mirrored:
		body.self_modulate = combatant.tint
		body.custom_minimum_size *= combatant.size_scale
	body.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


	var inner_width:= float(my_width() - 12) / ART_CORE
	if body.custom_minimum_size.x > inner_width:
		body.custom_minimum_size *= inner_width / body.custom_minimum_size.x

	if _is_serpent():
		var part_width: float = my_width()
		body.custom_minimum_size = Vector2(part_width, part_width * combatant.image_size.y / combatant.image_size.x)

	if _is_dragon_part():
		_link_dragon_art()

	if combatant is Enemy and combatant.horde_size > 0:
		crowd = HordeCrowd.new()
		crowd.setup(combatant, my_width())
		body.self_modulate = Color(1, 1, 1, 0)
		body.add_child(crowd)


	var art_height:= float(art_height_for(compact, wide, field_height, merc_reserve))
	if body.custom_minimum_size.y > art_height:
		if _is_serpent() or _is_dragon_part():

			body.custom_minimum_size.y = art_height
			body.stretch_mode = TextureRect.STRETCH_SCALE
		else:
			body.custom_minimum_size *= art_height / body.custom_minimum_size.y
	body.mouse_filter = Control.MOUSE_FILTER_PASS
	art_zone = Control.new()
	art_zone.name = "ArtZone"
	art_zone.custom_minimum_size = Vector2(0, art_zone_height(compact, wide, field_height, merc_reserve))
	art_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(art_zone)
	art_zone.add_child(body)
	body.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
	body.grow_horizontal = Control.GROW_DIRECTION_BOTH
	body.grow_vertical = Control.GROW_DIRECTION_BEGIN

	if combatant is Enemy and combatant.omen:
		var omen_glow:= Omens.glow_panel()
		omen_glow.show_behind_parent = true
		omen_glow.set_anchors_preset(Control.PRESET_FULL_RECT)
		body.add_child(omen_glow)
		var omen_chip:= Omens.chip(_font(22, 18))

		omen_chip.set_anchors_preset(Control.PRESET_TOP_LEFT)
		omen_chip.position.y = _font(24, 20) + 2

		art_zone.add_child(omen_chip)


	front_tag = Icons.chip("front", L.t("cv.front"), L.t("cv.front_tip"), _font(24, 20))

	art_zone.add_child(front_tag)

	if combatant is Merc:
		front_tag.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		front_tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN

	block_tag = _make_number_tag("block", L.t("cv.block"), L.t("cv.block_tip"), Color(0.2, 0.4, 0.7))
	block_tag.name = "BlockMark"



	armor_tag = _make_number_tag("armor", L.t("cv.armor"), L.t(ARMOR_TEXT_MERC) if combatant is Merc else L.t("cv.armor_tip_enemy"), Color(0.34, 0.36, 0.42))
	armor_tag.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	armor_tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN

	art_zone.add_child(armor_tag)

	forecast_tag = PanelContainer.new()
	var forecast_style:= StyleBoxFlat.new()
	forecast_style.bg_color = FORECAST_COLOR
	forecast_style.set_corner_radius_all(5)
	forecast_style.content_margin_left = 4
	forecast_style.content_margin_right = 4
	forecast_tag.add_theme_stylebox_override("panel", forecast_style)
	forecast_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	forecast_tag.minimum_size_changed.connect(func(): _rekeep_forecast.call_deferred())
	forecast_tag.resized.connect(func(): _shift_forecast.call_deferred())

	var forecast_lines:= VBoxContainer.new()
	forecast_lines.name = "ForecastLines"
	forecast_lines.add_theme_constant_override("separation", 0)
	forecast_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	forecast_tag.add_child(forecast_lines)
	for i in 2:
		var forecast_row:= HBoxContainer.new()
		forecast_row.name = "ForecastRow%d" % (i + 1)
		forecast_row.alignment = BoxContainer.ALIGNMENT_CENTER
		forecast_row.add_theme_constant_override("separation", 6)
		forecast_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		forecast_row.visible = i == 0
		forecast_lines.add_child(forecast_row)
	forecast_tag.hide()
	if forecast_slot != null:

		forecast_tag.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		forecast_tag.grow_horizontal = Control.GROW_DIRECTION_BOTH
		forecast_tag.grow_vertical = Control.GROW_DIRECTION_BEGIN
		forecast_tag.z_index = 1
		forecast_slot.add_child(forecast_tag)
	else:


		forecast_tag.set_anchors_preset(Control.PRESET_CENTER_TOP)
		forecast_tag.grow_horizontal = Control.GROW_DIRECTION_BOTH
		forecast_tag.grow_vertical = Control.GROW_DIRECTION_BEGIN
		forecast_tag.offset_bottom = 4
		forecast_tag.offset_top = forecast_tag.offset_bottom
		forecast_tag.z_index = 2
		art_zone.add_child(forecast_tag)

	if combatant is Enemy and combatant.is_leader:
		leader_tag = Icons.chip("leader", L.t("cv.leader"), L.t("cv.leader_tip"), _font(28, 22))
		leader_tag.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		leader_tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN

		art_zone.add_child(leader_tag)

	# 賭け試合・友人戦は落とし物が無いので、落とし物の印は出さない（ふつうの戦闘は、見本の並びでも出す）
	if Run.contract.has("bet2"):
		pass
	elif combatant is Enemy and combatant.weapon != "":

		weapon_tag = Grades.item_chip(combatant.weapon, _font(26, 20))
		weapon_tag.tooltip_text = ""
		weapon_tag.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		weapon_tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		weapon_tag.mouse_filter = Control.MOUSE_FILTER_PASS
		var weapon_text:= L.t("cv.weapon_text", { "grade_name": Grades.grade_name(Grades.of_item(combatant.weapon)), "item_name": Equipment.item_name(combatant.weapon), "slot_name": Equipment.slot_name(Equipment.ITEMS[combatant.weapon]["slot"]), "join": L.t("battle.sep.comma").join(Equipment.effects(combatant.weapon)) })

		weapon_tag.set_meta("no_terms", true)
		weapon_tag.set_meta("brief", L.t("cv.weapon_brief", { "item_name": Equipment.item_name(combatant.weapon), "grade_name": Grades.grade_name(Grades.of_item(combatant.weapon)) }))

		weapon_tag.mouse_entered.connect(func(): tooltip_requested.emit(weapon_tag, weapon_text))
		weapon_tag.mouse_exited.connect(func(): tooltip_hidden.emit())

		art_zone.add_child(weapon_tag)
	elif combatant is Enemy and combatant.drop != "" and not combatant.is_leader:


		var drop_tag:= Fittings.drop_chip(combatant.drop, _font(32, 24))
		drop_tag.tooltip_text = ""
		drop_tag.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		drop_tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		drop_tag.mouse_filter = Control.MOUSE_FILTER_PASS

		var drop_text:= Fittings.drop_line(combatant.drop)
		drop_tag.set_meta("no_terms", true)
		drop_tag.set_meta("brief", drop_text)
		drop_tag.mouse_entered.connect(func(): tooltip_requested.emit(drop_tag, drop_text))
		drop_tag.mouse_exited.connect(func(): tooltip_hidden.emit())

		art_zone.add_child(drop_tag)
		weapon_tag = drop_tag

	var master_tip:= ""
	if combatant is Enemy and combatant.master_gear != "" and Equipment.ITEMS.has(combatant.master_gear):
		master_tip = MasterFoes.tip(combatant.master_gear, Run.act)
		var master_chip:= Grades.item_chip(combatant.master_gear, _font(26, 20))
		master_chip.name = "MasterGearChip"
		master_chip.tooltip_text = ""
		master_chip.set_anchors_preset(Control.PRESET_CENTER_LEFT)
		master_chip.grow_vertical = Control.GROW_DIRECTION_BOTH
		master_chip.mouse_filter = Control.MOUSE_FILTER_PASS
		master_chip.set_meta("brief", L.t("mf.label"))
		master_chip.mouse_entered.connect(func(): tooltip_requested.emit(master_chip, master_tip))
		master_chip.mouse_exited.connect(func(): tooltip_hidden.emit())

		art_zone.add_child(master_chip)



	var info:= VBoxContainer.new()
	info.name = "InfoColumn"
	info.add_theme_constant_override("separation", ROW_GAP)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_zone = _fixed_row("InfoZone", info_height_for(compact, wide), info)
	column.add_child(info_zone)



	var shown_name:= MercTypes.shown_name(combatant.display_name) if combatant is Merc else combatant.display_name
	var crown_line: Label = null
	if combatant is Enemy and not combatant.crowns.is_empty():
		var prefix:= Crowns.prefix(combatant.crowns) + " "
		if shown_name.begins_with(prefix):
			shown_name = shown_name.substr(prefix.length())
			crown_line = UI.make_label(prefix.strip_edges(), _font(13, 11))
			crown_line.name = "CrownLine"
			crown_line.add_theme_color_override("font_color", Color(1.0, 0.84, 0.4))
			crown_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			crown_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UI.fit_text(crown_line, _font(13, 11), 10)

			crown_line.set_meta("crown_whole", prefix.strip_edges())
			crown_line.resized.connect(_cut_crown_line.bind(crown_line))

	var master_line: Label = null
	if master_tip != "":
		master_line = UI.make_label(L.t("mf.label"), _font(13, 11))
		master_line.name = "MasterLine"
		master_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		master_line.add_theme_color_override("font_color", MasterFoes.GOLD)
		master_line.add_theme_color_override("font_outline_color", Color(0.1, 0.06, 0.0))
		master_line.add_theme_constant_override("outline_size", 4)
		master_line.mouse_filter = Control.MOUSE_FILTER_PASS
		master_line.mouse_entered.connect(func(): tooltip_requested.emit(master_line, master_tip))
		master_line.mouse_exited.connect(func(): tooltip_hidden.emit())

	if combatant is Enemy and combatant.capped:
		cap_label = UI.make_label("", _font(13, 11))
		cap_label.name = "CapLine"
		cap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		UI.fit_text(cap_label, _font(13, 11), 10)
		cap_label.add_theme_color_override("font_color", BossTricks.CAP_COLOR)
		cap_label.mouse_filter = Control.MOUSE_FILTER_PASS
		cap_label.tooltip_text = L.t(BossTricks.CAP_LINE)
		cap_label.set_meta("brief", L.t(BossTricks.CAP_LINE))
		cap_label.set_meta("detail", { "kind": "info", "title": Glossary.shown_word(BossTricks.CAP_WORD), "text": Glossary.text_of(BossTricks.CAP_WORD), "icon": BossTricks.CAP_ICON })
		Glossary.link(cap_label, BossTricks.CAP_WORD, true)


	var small_parts: Array = [cap_label] if cap_label != null else ([master_line, crown_line].filter(func(one): return one != null))
	if cap_label != null:
		for unused in [master_line, crown_line]:
			if unused != null:
				unused.free()
	var name_label:= UI.make_label(shown_name, _font(15, 12))
	var name_holder: Control = name_label



	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS



	var name_wraps: bool = combatant is Enemy and small_parts.is_empty()
	if name_wraps:
		name_label.set_meta("fit_soft_break", L.t("cv.soft_break"))
	UI.fit_text(name_label, _font(15, 12), 12, name_wraps)
	name_label.add_theme_constant_override("line_spacing", -4)
	if combatant is Merc and combatant.keystone:

		name_label.add_theme_color_override("font_color", TARGET_COLOR)
		name_label.mouse_filter = Control.MOUSE_FILTER_PASS
		name_label.mouse_entered.connect(func(): tooltip_requested.emit(name_label, L.t("cv.keystone_tip")))
		name_label.mouse_exited.connect(func(): tooltip_hidden.emit())
		var keystone_row:= HBoxContainer.new()
		keystone_row.name = "KeystoneName"
		keystone_row.alignment = BoxContainer.ALIGNMENT_CENTER
		keystone_row.add_theme_constant_override("separation", 3)
		var keystone_mark:= Icons.chip("leader", L.t("cv.keystone"), "", _font(18, 15))
		keystone_mark.tooltip_text = ""
		keystone_mark.mouse_entered.connect(func(): tooltip_requested.emit(keystone_mark, L.t("cv.keystone_tip")))
		keystone_mark.mouse_exited.connect(func(): tooltip_hidden.emit())
		keystone_row.add_child(keystone_mark)

		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.custom_minimum_size.x = 24
		keystone_row.add_child(name_label)
		name_holder = keystone_row

	if combatant is Enemy and EnemyFlavor.text(combatant.type_id) != "":

		var still:= EnemyTypes.immovable_line(combatant.type_id)

		if EnemyTypes.double_act_line(combatant.type_id) != "":
			still = (still + "\n" if still != "" else "") + EnemyTypes.double_act_line(combatant.type_id)
		var flavor_text:= L.t("cv.enemy_flavor", { "display_name": combatant.display_name, "v2": "\n" + still if still != "" else "", "text": EnemyFlavor.text(combatant.type_id) })
		name_label.set_meta("brief", combatant.display_name)
		name_label.mouse_filter = Control.MOUSE_FILTER_PASS

		name_label.mouse_entered.connect(func(): tooltip_requested.emit(name_label, flavor_text + ("\n" \
		+L.t("cv.no_guard_tip") if combatant.block <= 0 and combatant.armor <= 0 and not combatant.is_dead() else "")))
		name_label.mouse_exited.connect(func(): tooltip_hidden.emit())

	var name_box:= VBoxContainer.new()
	name_box.name = "CrownedName" if not small_parts.is_empty() else "NameBox"
	name_box.alignment = BoxContainer.ALIGNMENT_END
	name_box.add_theme_constant_override("separation", -2)
	name_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not small_parts.is_empty():
		small_line = HBoxContainer.new()
		small_line.name = "SmallLine"
		small_line.alignment = BoxContainer.ALIGNMENT_CENTER
		small_line.add_theme_constant_override("separation", 4)
		small_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for part in small_parts:
			small_line.add_child(part)
		name_box.add_child(small_line)
	name_box.add_child(name_holder)
	var marks_height: int = _font(MERC_MARKS_HEIGHT.x, MERC_MARKS_HEIGHT.y) if combatant is Merc else _font(ENEMY_MARKS_HEIGHT.x, ENEMY_MARKS_HEIGHT.y)

	var armor_row_height: int = 0 if side_bars else _font(ARMOR_BAR_HEIGHT.x, ARMOR_BAR_HEIGHT.y) + ROW_GAP
	var rest_height: int = _font(JOB_HEIGHT.x, JOB_HEIGHT.y) + marks_height + armor_row_height + _font(HP_BAR_HEIGHT.x, HP_BAR_HEIGHT.y) + ROW_GAP * 3 + (_font(STATUS_HEIGHT.x, STATUS_HEIGHT.y) + ROW_GAP if compact else 0)
	var name_height: int = _font(MERC_NAME_HEIGHT.x, MERC_NAME_HEIGHT.y) if combatant is Merc else info_height_for(compact, wide) - rest_height

	if combatant is Merc:
		marks_height = info_height_for(compact, wide) - rest_height + marks_height - name_height
	info.add_child(_fixed_row("NameRow", name_height, name_box))

	var job_line: Control = null

	if combatant is Merc and combatant.dragon_egg:
		job_line = UI.make_job_line(L.t("egg.unit.job"), 0, _font(13, 11), DragonEgg.EGG_COLOR)
	elif combatant is Merc:
		var job_row:= UI.make_job_line(combatant.job_name, combatant.tier, _font(13, 11))

		if combatant.path == "" and not Paths.innate_lines(combatant).is_empty():
			job_row.mouse_filter = Control.MOUSE_FILTER_PASS
			job_row.mouse_entered.connect(func(): tooltip_requested.emit(job_row, "%s\n%s" % [combatant.job_name, Paths.merc_tip(combatant, Paths.battle_of(self))]))
			job_row.mouse_exited.connect(func(): tooltip_hidden.emit())
		job_line = job_row
		_squeeze_job_line.call_deferred(job_row)
	elif combatant is Enemy and (combatant.tier > 0 or not EnemyTypes.kinds_of(combatant.type_id).is_empty()):

		var kind_row:= UI.make_job_line(EnemyTypes.kinds_text(combatant.type_id), combatant.tier, _font(13, 11), KIND_COLOR)
		kind_row.name = "EnemyKinds"
		if not EnemyTypes.kinds_of(combatant.type_id).is_empty():
			kind_row.mouse_filter = Control.MOUSE_FILTER_PASS
			var kind_tip:= L.t("cv.enemy_kinds_tip", { "lines": EnemyTypes.kinds_tip(combatant.type_id) })
			kind_row.set_meta("brief", EnemyTypes.kinds_text(combatant.type_id))
			kind_row.mouse_entered.connect(func(): tooltip_requested.emit(kind_row, kind_tip))
			kind_row.mouse_exited.connect(func(): tooltip_hidden.emit())
		job_line = kind_row
		_squeeze_job_line.call_deferred(kind_row)
	else:

		job_line = UI.make_label("", _font(13, 11))
	info.add_child(_fixed_row("JobRow", _font(JOB_HEIGHT.x, JOB_HEIGHT.y), job_line))

	job_row_ref = job_line as HBoxContainer

	var mark_size:= _font(20, 16)
	var marks:= []

	if combatant is Merc and combatant.dragon_egg:
		marks = [Icons.chip("origin_egg_bearers", L.t("egg.unit.name"), L.t("egg.unit.tip", { "n": DragonEgg.THIEF_HIT }), mark_size)]
	elif combatant is Merc:
		marks = Icons.merc_marks(combatant, mark_size, false)
	elif combatant is Enemy:

		marks.append_array(Crowns.chips(combatant.crowns, combatant.tier, mark_size))
		for entry in EnemyTypes.trait_entries(combatant.traits):
			marks.append(Icons.chip(entry[0], entry[1], entry[2], mark_size, Icons.SQUARE, ENEMY_TRAIT_COLOR))
	mark_chips = marks
	var marks_flow:= Icons.row(marks)
	marks_flow.name = "MarksRow"
	info.add_child(_fixed_row("MarksZone", marks_height, marks_flow))
	_fit_marks(marks_flow, marks, marks_height)

	armor_bar = ProgressBar.new()
	armor_bar.name = "ArmorBar"
	armor_bar.show_percentage = false
	armor_bar.custom_minimum_size = Vector2(WIDE_ARMOR_BAR_WIDTH if side_bars else _bar_width(), _font(HP_BAR_HEIGHT.x, HP_BAR_HEIGHT.y) if side_bars else _font(ARMOR_BAR_HEIGHT.x, ARMOR_BAR_HEIGHT.y))
	armor_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	armor_bar.mouse_filter = Control.MOUSE_FILTER_PASS
	armor_bar.tooltip_text = "%s\n%s" % [L.t("cv.armor"), L.t(ARMOR_TEXT_MERC) if combatant is Merc else L.t("cv.armor_tip_enemy")]
	var armor_fill:= StyleBoxFlat.new()
	armor_fill.bg_color = ARMOR_BAR_COLOR
	armor_bar.add_theme_stylebox_override("fill", armor_fill)
	var armor_back:= StyleBoxFlat.new()
	armor_back.bg_color = Color(0.144, 0.113, 0.088, 0.9)
	armor_bar.add_theme_stylebox_override("background", armor_back)
	armor_bar.hide()

	var armor_center:= CenterContainer.new()
	armor_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	armor_center.add_child(armor_bar)

	if side_bars:
		armor_center.name = "ArmorSlot"
		armor_center.custom_minimum_size.x = WIDE_ARMOR_BAR_WIDTH
	else:
		info.add_child(_fixed_row("ArmorRow", _font(ARMOR_BAR_HEIGHT.x, ARMOR_BAR_HEIGHT.y), armor_center))
	armor_label = UI.make_label("", _font(12, 12))
	armor_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	armor_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	armor_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	armor_label.add_theme_constant_override("outline_size", 3)
	armor_bar.add_child(armor_label)
	hp_bar = ProgressBar.new()
	hp_bar.max_value = combatant.max_hp
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(_bar_width(), _font(HP_BAR_HEIGHT.x, HP_BAR_HEIGHT.y))
	hp_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hp_bar.mouse_filter = Control.MOUSE_FILTER_PASS
	var fill:= StyleBoxFlat.new()
	fill.bg_color = Color(0.75, 0.25, 0.25)
	hp_bar.add_theme_stylebox_override("fill", fill)
	var hp_center:= CenterContainer.new()
	hp_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_center.add_child(hp_bar)
	if side_bars:
		var bars:= HBoxContainer.new()
		bars.name = "BarsRow"
		bars.alignment = BoxContainer.ALIGNMENT_CENTER
		bars.add_theme_constant_override("separation", 4)
		bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bars.add_child(armor_center)
		bars.add_child(hp_center)
		info.add_child(_fixed_row("HpRow", _font(HP_BAR_HEIGHT.x, HP_BAR_HEIGHT.y), bars))
	else:
		info.add_child(_fixed_row("HpRow", _font(HP_BAR_HEIGHT.x, HP_BAR_HEIGHT.y), hp_center))
	hp_label = UI.make_label("", _font(15, 12))
	hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	hp_bar.add_child(hp_label)

	status_box = FlowContainer.new()
	status_box.alignment = FlowContainer.ALIGNMENT_CENTER

	status_box.add_theme_constant_override("h_separation", 4)
	status_box.add_theme_constant_override("v_separation", 3)




	if compact:
		block_tag.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		block_tag.grow_horizontal = Control.GROW_DIRECTION_BOTH
		block_tag.grow_vertical = Control.GROW_DIRECTION_BEGIN
		body.add_child(block_tag)
		var status_fixed:= _fixed_row("StatusZone", _font(STATUS_HEIGHT.x, STATUS_HEIGHT.y), status_box)
		status_fixed.clip_contents = false
		info.add_child(status_fixed)
	var status_row:= VBoxContainer.new()
	status_row.name = "StatusZone"
	status_row.alignment = BoxContainer.ALIGNMENT_END
	status_row.add_theme_constant_override("separation", 2)
	status_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_row.z_index = 2
	if compact:
		status_row.free()
	else:
		status_row.add_child(status_box)

		status_box.add_child(block_tag)
		art_zone.add_child(status_row)
		status_row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		status_row.offset_top = -_font(STATUS_HEIGHT.x, STATUS_HEIGHT.y)
		status_row.offset_bottom = -2
		status_zone = status_row
	if combatant is Merc or combatant is Enemy:
		grit_tag = _make_number_tag("grit", L.t("cv.grit"), L.t(GRIT_TEXT), GRIT_COLOR, _font(18, 15), _font(14, 12))
		grit_tag.name = "GritMark"
		Glossary.link(grit_tag, "古参の意地", true)
		grit_tag.visible = false
		status_box.add_child(grit_tag)
		stun_guard_tag = _make_number_tag("daze", L.t("cv.stun_guard"), L.t("cv.stun_guard_text"), Color(0.25, 0.45, 0.62, 0.9), _font(18, 15), _font(14, 12))
		stun_guard_tag.name = "StunGuardMark"
		stun_guard_tag.visible = false
		status_box.add_child(stun_guard_tag)





	if combatant is Merc:
		_build_skill_row(combatant as Merc)


	if combatant is Merc and combatant.line() == "ならず者":
		flee_button = Button.new()
		flee_button.name = "FleeButton"
		flee_button.text = L.t("cv.flee_button")
		flee_button.add_theme_font_size_override("font_size", UI.fs(_font(14, 12)))
		flee_button.focus_mode = Control.FOCUS_NONE
		flee_button.modulate = Color(1.0, 0.92, 0.6)

		flee_button.set_anchors_preset(Control.PRESET_CENTER_LEFT)
		flee_button.grow_vertical = Control.GROW_DIRECTION_BOTH
		flee_button.z_index = 2
		flee_button.pressed.connect(func(): flee_pressed.emit(self))
		var flee_text:= L.t("cv.flee_tip")
		flee_button.mouse_entered.connect(func(): tooltip_requested.emit(flee_button, flee_text))
		flee_button.mouse_exited.connect(func(): tooltip_hidden.emit())
		flee_button.visible = false
		body.add_child(flee_button)

	if stacked and not compact:
		_stack_rows(info)
	_update_frame()


# 賭け試合・友人戦の並び（見本の画面に合わせた）：
#   予告 → 名前★ → 絵（大きく、足もとに影）→ 装甲のバー → HPのバー → 状態（バフ・デバフ）1段
# 職・印の段は出さない。バーは今の数だけ。ブロックは装甲のバーの左端に青い札、バーの縁が青くなる
const STACK_NAME_H:= 22
const STACK_ARMOR_H:= 20
const STACK_HP_H:= 24
const STACK_STATUS_H:= 28
const STACK_GRIT_GAP:= 6
const STACK_SIDE_W:= 64.0
const GRIT_RIM:= Color(0.98, 0.78, 0.2)
const STACK_BAR_W:= 112
const STACK_INK:= Color(0.16, 0.11, 0.08)
const STACK_RIM:= Color(0.98, 0.95, 0.88)
const STACK_STAR:= Color(0.93, 0.66, 0.12)


var stack_armor_h: int = STACK_ARMOR_H
var stack_hp_h: int = STACK_HP_H
const STACK_ARMOR_MAX:= 28
const STACK_HP_MAX:= 34
const ART_TOP_PAD:= 0.08
# 相手の予告の札の名札 2枚ぶん（名札の高さ 約24 ＋ すき間）
const STACK_TAG_ROOM:= 52.0
const STACK_BAR_GROW_MAX:= (STACK_ARMOR_MAX - STACK_ARMOR_H) + (STACK_HP_MAX - STACK_HP_H)


static func stacked_info_height() -> int:
	# 状態は絵の横に縦に並べるので、HP の下は金の縁（古参の意地）のぶんだけ空ける
	return STACK_ARMOR_H + ROW_GAP + STACK_HP_H + STACK_GRIT_GAP


func stacked_bar_width() -> int:
	return mini(STACK_BAR_W, my_width() - 16)


func _stack_rows(info: VBoxContainer) -> void:
	var armor_row: Control = info.get_node_or_null("ArmorRow")
	var hp_row: Control = info.get_node_or_null("HpRow")
	if hp_row == null or armor_row == null:
		return
	for row_name in ["NameRow", "JobRow", "MarksZone"]:
		var row: Control = info.get_node_or_null(row_name)
		if row != null:
			row.visible = false
			row.custom_minimum_size.y = 0
	# バー：細く、角を丸く、縁どり
	var bar_width:= stacked_bar_width()
	armor_row.custom_minimum_size.y = STACK_ARMOR_H
	hp_row.custom_minimum_size.y = STACK_HP_H
	armor_bar.custom_minimum_size = Vector2(bar_width, STACK_ARMOR_H)
	hp_bar.custom_minimum_size = Vector2(bar_width, STACK_HP_H)
	_round_bar(armor_bar, Color(0.42, 0.47, 0.55), Color(0.2, 0.2, 0.24))
	_round_bar(hp_bar, Color(0.8, 0.22, 0.2), Color(0.4, 0.08, 0.07))
	# 段の中身を段の高さにそろえる（前の高さのままだと下が切れる）
	for row in [armor_row, hp_row]:
		for child in row.get_children():
			if child is Control:
				child.set_anchors_preset(Control.PRESET_FULL_RECT)
				child.offset_left = 0
				child.offset_top = 0
				child.offset_right = 0
				child.offset_bottom = 0
	# 数字を読みやすく：白い字に太い黒の縁
	for label in [armor_label, hp_label]:
		label.add_theme_font_size_override("font_size", 16 if label == armor_label else 18)
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
		label.add_theme_constant_override("outline_size", 6)
	# 状態は絵の横（傭兵は左、敵は右＝背中の側）に、下から縦に並べる。あふれたら隣の列へ
	if status_zone != null and is_instance_valid(status_zone):
		var side:= status_zone
		status_zone = null
		status_room = 0.0
		side_status = true
		side.name = "SideStatus"
		side.z_index = 2
		status_box.vertical = true
		status_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		status_box.alignment = FlowContainer.ALIGNMENT_END
		status_box.add_theme_constant_override("h_separation", 3)
		status_box.add_theme_constant_override("v_separation", 3)
		var on_left: bool = combatant is Merc
		side.set_anchors_preset(Control.PRESET_LEFT_WIDE if on_left else Control.PRESET_RIGHT_WIDE)
		side.offset_top = 4.0
		side.offset_bottom = -2.0
		side.offset_left = 2.0 if on_left else -STACK_SIDE_W - 2.0
		side.offset_right = STACK_SIDE_W + 2.0 if on_left else -2.0
		side.grow_horizontal = Control.GROW_DIRECTION_END if on_left else Control.GROW_DIRECTION_BEGIN
		side.clip_contents = false
		status_box.clip_contents = false
		# 状態の列の空いた所は、クリックを受け取らない（下の「下がる」などのボタンが押せるように。状態の札そのものは、説明が出る）
		side.mouse_filter = Control.MOUSE_FILTER_IGNORE
		status_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if grit_tag != null:
		grit_tag.visible = false
	hp_row.clip_contents = false
	status_rows_max = 1
	# 下の段が小さくなったぶん、名前の段を絵の上に足し、残りを絵に回す
	var freed: int = int(info_zone.custom_minimum_size.y) - stacked_info_height()
	info_zone.custom_minimum_size.y = stacked_info_height()
	info_zone.clip_contents = false
	var column: Control = art_zone.get_parent()
	var name_line:= _fixed_row("StackName", STACK_NAME_H, _stack_name_line())
	name_line.clip_contents = false
	# 絵の上の透明なところ（槍の穂先など）に名前が隠れないよう、絵より手前に描く
	name_line.z_index = 2
	column.add_child(name_line)
	column.move_child(name_line, art_zone.get_index())
	art_zone.custom_minimum_size.y += freed - STACK_NAME_H - ROW_GAP
	_grow_art(art_zone.custom_minimum_size.y - 2.0)
	_close_art_gap(info, column)
	_add_shadow()
	_add_rim()
	if intent_box != null:
		# 予告の数字は名前のすぐ上。札の名札が出たら、その高さぶん上へずらす（set_tag_space）
		var intent_column:= intent_box.get_parent() as VBoxContainer
		intent_column.alignment = BoxContainer.ALIGNMENT_END
		intent_column.grow_vertical = Control.GROW_DIRECTION_BEGIN
		intent_column.get_parent().clip_contents = false
		var tag_space:= Control.new()
		tag_space.name = "TagSpace"
		tag_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
		intent_column.add_child(tag_space)
	_float_block()
	upper_detail = Control.new()
	upper_detail.name = "UpperDetail"
	upper_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	upper_detail.visible = false
	upper_detail.set_meta("detail", { "kind": "zone", "content": _upper_content })
	add_child(upper_detail)


# 押した場所で、出す詳細を分ける：絵より上（予告・名前）なら予告をまとめて、それ以外はその者の詳細
func zone_detail(at: Vector2) -> Control:
	if upper_detail != null and at.y < art_zone.get_global_rect().position.y and not _upper_content().is_empty():
		return upper_detail
	return self


func _upper_content() -> Dictionary:
	var lines: PackedStringArray = []
	var picture: Control = null
	var title:= ""
	var shown:= MercTypes.shown_name(combatant.display_name) if combatant is Merc else combatant.display_name
	if combatant is Enemy:
		title = L.t("cv.zone.intents", { "name": shown })
		var battle:= Paths.battle_of(self)
		# 相手の団（ゴースト）：文は出さず、使う札をそのまま大きく並べる
		# 誰が使うかを伏せているときは、その者の札は見せない
		if battle != null and battle.has_method("ghost_owner_hidden") and battle.ghost_owner_hidden() and battle._ghost_foe(combatant):
			return { "picture": null, "title": title, "sub": "", "text": L.t("ui2.ghost.owner_hidden"), "breakdown": PackedStringArray(), "terms": [] }
		if battle != null and "ghost_cards" in battle and battle.ghost_cards != null and not Array(battle.ghost_cards.tags.get(combatant, [])).is_empty():
			var ghost_cards = battle.ghost_cards
			var who:= combatant
			var make:= func(width: float) -> Control:
				return ghost_cards.faces_of(who, width, 300.0)
			return { "picture": null, "picture_for": make, "title": title, "sub": "", "text": "", "breakdown": PackedStringArray(), "terms": [] }
		for part in last_intent_parts:
			var part_title:= String(part.get("title", ""))
			var part_text:= String(part.get("text", ""))
			if part_title == "" and part_text == "":
				continue
			lines.append("・" + part_title + ("：" + part_text if part_text != "" and part_text != part_title else ""))
	else:
		if not forecast_tag.visible or forecast_text == "":
			return {}
		title = L.t("cv.zone.incoming", { "name": shown })
		lines.append(forecast_tag.tooltip_text if forecast_tag.tooltip_text != "" else "")
		var battle:= Paths.battle_of(self)
		if battle != null and battle.has_method("incoming_lines"):
			lines = PackedStringArray(battle.incoming_lines(combatant)) + lines
	var text:= "\n".join(Array(lines).filter(func(line): return String(line).strip_edges() != ""))
	if text == "" and picture == null:
		return {}
	return { "picture": picture, "title": title, "sub": "", "text": text, "breakdown": PackedStringArray(), "terms": [] }


func _round_bar(bar: ProgressBar, fill_color: Color, rim: Color) -> void:
	var fill:= StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("fill", fill)
	var back:= StyleBoxFlat.new()
	back.set_meta("rim", rim)
	back.bg_color = Color(0.12, 0.1, 0.1, 0.85)
	back.border_color = rim
	back.set_border_width_all(2)
	back.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("background", back)


# 名前の段に今出ている★。戦闘中に★が上がったら（骨の転生など）、名前の段と絵を作り直す
var stack_tier:= -1


func _refresh_rank() -> void:
	if stack_tier < 0 or not ("tier" in combatant) or int(combatant.tier) == stack_tier:
		return
	var row:= find_child("StackName", true, false) as Control
	if row == null:
		return
	for child in row.get_children():
		row.remove_child(child)
		child.queue_free()
	var line:= _stack_name_line()
	line.set_meta("not_popup", true)
	row.add_child(line)
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if body != null and combatant.image != null:
		body.texture = combatant.image


func _stack_name_line() -> HBoxContainer:
	# 字の形・色は前のまま（名前は前の名前の字、★は前の職の段の★）。置き場所だけ絵の上
	var line:= HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 3)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shown:= (combatant as Merc).shown_mark_name() if combatant is Merc else combatant.display_name
	var name_label:= UI.make_label(shown, _font(15, 12))
	name_label.name = "StackNameLabel"
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tier: int = int(combatant.tier) if "tier" in combatant else 0
	stack_tier = tier
	# ★の幅を引いた残りに名前を収める（収まらなければ字を小さく、それでも無理なら「…」）
	# 幅が狭いときは★を「★3」と1つにまとめて、名前に場所を回す
	var short_stars: bool = tier >= 2
	var star_count: int = 2 if short_stars else tier
	var star_room: float = (star_count * float(UI.fs(_font(13, 11))) * 0.95 + 3.0) if tier > 0 else 0.0
	var font:= name_label.get_theme_font("font")
	if font == null:
		font = UI.body_font()
	if short_stars and font != null:
		star_room = font.get_string_size("★%d" % tier, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(_font(13, 11))).x + 5.0
	var room:= maxf(float(my_width() - 4) - star_room, 24.0)
	var measure:= func(text: String, at: int) -> float:
		return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, at).x * 1.04 if font != null else room
	# 「大将首のゴスヴィン」のような二つ名つきで、1行に収まらないときは「の」で2行に分ける（「…」で名前を削らない）
	var cut:= shown.rfind("の")
	stack_name_extra = 0.0
	var has_epithet: bool = cut > 0 and cut < shown.length() - 1
	# 「の」の無い長い名前も、★を上の行に上げて、名前は下の行で幅いっぱいを使う
	if measure.call(shown, UI.fs(13)) > room and (has_epithet or tier > 0):
		if not has_epithet:
			cut = -1
		# 二つ名は上の行（★もここ）、名前は下の行で幅いっぱいを使う
		var size:= UI.fs(_font(15, 12))
		var full:= float(my_width() - 8)
		var stack:= VBoxContainer.new()
		stack.add_theme_constant_override("separation", -4)
		stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stack.size_flags_vertical = Control.SIZE_SHRINK_END
		var top:= HBoxContainer.new()
		top.alignment = BoxContainer.ALIGNMENT_CENTER
		top.add_theme_constant_override("separation", 3)
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if cut > 0:
			var epithet:= UI.make_label(shown.substr(0, cut + 1), _font(15, 12))
			epithet.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_shrink_to(epithet, room, measure)
			top.add_child(epithet)
		if tier > 0:
			var stars_top:= UI.make_stars(tier, _font(13, 11))
			stars_top.name = "StackStars"
			if short_stars:
				stars_top.text = "★%d" % tier
			top.add_child(stars_top)
		stack.add_child(top)
		name_label.text = shown.substr(cut + 1)
		_shrink_to(name_label, full, measure)
		stack.add_child(name_label)
		stack_name_extra = ceilf(size * 1.0)
		line.add_child(stack)
		return line
	_shrink_to(name_label, room, measure)
	name_label.size_flags_vertical = Control.SIZE_SHRINK_END
	line.add_child(name_label)
	if tier > 0:
		var stars:= UI.make_stars(tier, _font(13, 11))
		stars.name = "StackStars"
		if short_stars:
			stars.text = "★%d" % tier
		stars.size_flags_vertical = Control.SIZE_SHRINK_END
		line.add_child(stars)
	return line


# 名前は「…」で削らず、入らなければ字を小さくして全部見せる（いちばん小さくて 10）
func _shrink_to(label: Label, room: float, measure: Callable) -> void:
	var size:= UI.fs(_font(15, 12))
	while size > 10 and float(measure.call(label.text, size)) > room:
		size -= 1
	label.add_theme_font_size_override("font_size", size)
	label.set_meta(UI.SMALL_OK, "賭け試合の名前（入らないときだけ小さくする）")
	label.clip_text = false
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	label.custom_minimum_size.x = float(measure.call(label.text, size))


# 絵が横幅で頭打ちになると、絵の上に空きができる。その空きを詰める：
#   一部はバー（装甲・HP）を太くするのに使い、残りは列のいちばん上へ回す（予告・名前が絵のすぐ上に来る）
func _close_art_gap(info: VBoxContainer, column: Control) -> void:
	stack_info = info
	stack_art0 = art_zone.custom_minimum_size.y
	stack_info0 = info_zone.custom_minimum_size.y
	var intent_zone: Control = column.get_node_or_null("IntentZone")
	stack_intent0 = intent_zone.custom_minimum_size.y if intent_zone != null else 0.0
	stack_body0 = body.custom_minimum_size
	stack_spare = 0.0
	if body.texture != null and body.custom_minimum_size.y > 0.0:
		# 絵ごとの透明な上側は違う（槍の穂先など）。名前の高さをそろえるため、決まった割合を使う
		var top_pad: float = ART_TOP_PAD * body.custom_minimum_size.y
		stack_spare = maxf(floorf(art_zone.custom_minimum_size.y - body.custom_minimum_size.y + top_pad - 8.0), 0.0)
	# 空きは列の上へ（名前・予告は絵のすぐ上）
	if column is VBoxContainer:
		(column as VBoxContainer).alignment = BoxContainer.ALIGNMENT_END
	apply_stack(stack_spare, 0)


# 並びの全員で同じ数を使う（名前の高さをそろえるため）。battle が全員の stack_spare の最小から決める
#   shrink: 絵の段を縮める量　bar_grow: バーを太くする量（装甲と HP に分ける）　tag_room: 相手の予告の札の名札を置く場所
var stack_info: VBoxContainer
var stack_art0:= 0.0
var stack_info0:= 0.0
var stack_intent0:= 0.0
var stack_body0:= Vector2.ZERO
var stack_spare:= 0.0
# 名前を2行にした分の高さ（全員で一番大きい分を使い、名前の下の端をそろえる）
var stack_name_extra:= 0.0


func apply_stack(shrink: float, bar_grow: int, tag_room: float = 0.0, name_extra: float = 0.0) -> void:
	if stack_info == null or not is_instance_valid(stack_info):
		return
	var name_row: Control = art_zone.get_parent().get_node_or_null("StackName")
	if name_row != null:
		name_row.custom_minimum_size.y = STACK_NAME_H + name_extra
	art_zone.custom_minimum_size.y = stack_art0 - shrink
	# 絵の段が絵より小さくなるときは、絵も縮める
	if body.texture != null and stack_body0.y > 0.0 and not _is_serpent() and not _is_dragon_part():
		var room: float = (art_zone.custom_minimum_size.y - 2.0 + 8.0) / (1.0 - ART_TOP_PAD)
		var by: float = minf(1.0, room / stack_body0.y)
		body.custom_minimum_size = stack_body0 * maxf(by, 0.5)
		body.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
		body.grow_horizontal = Control.GROW_DIRECTION_BOTH
		body.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var armor_add: int = mini(bar_grow / 2, STACK_ARMOR_MAX - STACK_ARMOR_H)
	var hp_add: int = mini(bar_grow - armor_add, STACK_HP_MAX - STACK_HP_H)
	stack_armor_h = STACK_ARMOR_H + armor_add
	stack_hp_h = STACK_HP_H + hp_add
	info_zone.custom_minimum_size.y = stack_info0 + armor_add + hp_add
	var armor_row: Control = stack_info.get_node_or_null("ArmorRow")
	var hp_row: Control = stack_info.get_node_or_null("HpRow")
	if armor_row != null:
		armor_row.custom_minimum_size.y = stack_armor_h
		armor_bar.custom_minimum_size.y = stack_armor_h
	if hp_row != null:
		hp_row.custom_minimum_size.y = stack_hp_h
		hp_bar.custom_minimum_size.y = stack_hp_h
	armor_label.set_meta("base_size", 16 + armor_add / 2)
	hp_label.set_meta("base_size", 18 + hp_add / 2)
	_fit_bar_label(armor_label)
	_fit_bar_label(hp_label)
	if block_tag != null and is_instance_valid(block_tag):
		block_tag.offset_bottom = stack_armor_h
	if block_veil != null and is_instance_valid(block_veil):
		block_veil.offset_bottom = stack_armor_h
		block_veil.queue_redraw()
	var intent_zone: Control = art_zone.get_parent().get_node_or_null("IntentZone")
	if intent_zone != null:
		intent_zone.custom_minimum_size.y = stack_intent0 + tag_room


func set_tag_space(height: float) -> void:
	if intent_box == null:
		return
	var space: Control = intent_box.get_parent().get_node_or_null("TagSpace")
	if space != null:
		space.custom_minimum_size.y = height


# バーの数字：バーの幅に収まるよう字を小さくする
func _fit_bar_label(label: Label) -> void:
	if label == null or not label.has_meta("base_size"):
		return
	var size: int = int(label.get_meta("base_size"))
	var bar:= label.get_parent() as Control
	var room: float = (bar.custom_minimum_size.x if bar != null else 100.0) - 6.0
	var font:= label.get_theme_font("font")
	while font != null and size > 10 and font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	label.add_theme_font_size_override("font_size", size)


func _grow_art(target_height: float) -> void:
	if _is_serpent() or _is_dragon_part() or body.custom_minimum_size.y <= 0.0:
		return
	var by: float = target_height / body.custom_minimum_size.y
	var width_cap: float = float(my_width() - 12) / ART_CORE
	if body.custom_minimum_size.x * by > width_cap:
		by = width_cap / body.custom_minimum_size.x
	body.custom_minimum_size *= maxf(by, 0.5)
	body.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
	body.grow_horizontal = Control.GROW_DIRECTION_BOTH
	body.grow_vertical = Control.GROW_DIRECTION_BEGIN


# 足もとの影
func _add_shadow() -> void:
	var shadow:= Control.new()
	shadow.name = "FootShadow"
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_zone.add_child(shadow)
	art_zone.move_child(shadow, 0)
	var width: float = minf(body.custom_minimum_size.x * ART_CORE * 1.1, my_width() - 8.0)
	shadow.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	shadow.offset_left = -width / 2.0
	shadow.offset_right = width / 2.0
	shadow.offset_top = -12
	shadow.offset_bottom = 2
	shadow.draw.connect(func():
		var c:= shadow.size / 2.0
		var points:= PackedVector2Array()
		for i in 32:
			var t:= TAU * i / 32.0
			points.append(c + Vector2(cos(t) * shadow.size.x / 2.0, sin(t) * shadow.size.y / 2.0))
		shadow.draw_colored_polygon(points, Color(0, 0, 0, 0.18)))


# ブロック：装甲のバーの左端に青い札（地は青、数字は白）
const BLOCK_BADGE:= Color(0.2, 0.45, 0.85)


func _float_block() -> void:
	if block_tag == null:
		return
	if block_tag.get_parent() != null:
		block_tag.get_parent().remove_child(block_tag)
	block_tag.name = "FloatBlock"
	var badge:= StyleBoxFlat.new()
	badge.bg_color = BLOCK_BADGE
	badge.border_color = Color(0.85, 0.92, 1.0)
	badge.set_border_width_all(1)
	badge.set_corner_radius_all(4)
	badge.content_margin_left = 4
	badge.content_margin_right = 4
	badge.content_margin_top = 0
	badge.content_margin_bottom = 0
	block_tag.add_theme_stylebox_override("panel", badge)
	var row: HBoxContainer = block_tag.get_child(0)
	(row.get_child(0) as Control).visible = false
	var number: Label = row.get_child(1)
	number.add_theme_font_size_override("font_size", UI.fs(13))
	number.add_theme_color_override("font_color", Color.WHITE)
	number.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.25))
	number.add_theme_constant_override("outline_size", 3)
	block_tag.z_index = 3
	info_zone.add_child(block_tag)
	block_tag.set_anchors_preset(Control.PRESET_CENTER_TOP)
	block_tag.offset_left = -stacked_bar_width() / 2.0 - 12.0
	block_tag.offset_right = block_tag.offset_left
	block_tag.offset_top = 0
	block_tag.offset_bottom = stack_armor_h
	block_tag.grow_horizontal = Control.GROW_DIRECTION_END
	_make_block_veil()


# ブロックがあるあいだ、装甲のバーの縁を青く光らせる（青みがかった盾）
const VEIL_FILL:= Color(0.35, 0.62, 1.0, 0.16)
const VEIL_EDGE:= Color(0.38, 0.7, 1.0, 1.0)
var block_veil: Control


func _make_block_veil() -> void:
	var height: int = stack_armor_h
	var width: int = stacked_bar_width() + 2
	block_veil = Control.new()
	block_veil.name = "BlockVeil"
	block_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block_veil.z_index = 1
	info_zone.add_child(block_veil)
	block_veil.set_anchors_preset(Control.PRESET_CENTER_TOP)
	block_veil.offset_left = -width / 2.0
	block_veil.offset_right = width / 2.0
	block_veil.offset_top = 0
	block_veil.offset_bottom = height
	block_veil.draw.connect(func():
		var fill:= StyleBoxFlat.new()
		fill.bg_color = VEIL_FILL
		fill.border_color = VEIL_EDGE
		fill.set_border_width_all(2)
		fill.set_corner_radius_all(6)
		fill.draw(block_veil.get_canvas_item(), Rect2(Vector2.ZERO, block_veil.size)))
	block_veil.visible = false



const STATUS_MAX_ROWS:= 2

const STATUS_BAD:= ["weak", "frail", "vulnerable", "poison", "charm", "daze", "bleed", "dull", "bind", "knock"]
# 付いていると困る物（並べる順には使わない。印の色分けだけ）
const MORE_BAD:= ["burn", "scatter", "vital_mark", "necro_cling"]
# 強化は金の縁に▲、弱体は紫の縁に▼（絵と数字だけでは、どちらか分からなかったため。1/1）
const GOOD_EDGE:= Color(1.0, 0.82, 0.3)
const GOOD_FILL:= Color(0.36, 0.25, 0.03, 0.95)
const BAD_EDGE:= Color(0.8, 0.52, 1.0)
const BAD_FILL:= Color(0.24, 0.12, 0.34, 0.95)


static func is_bad(id: String) -> bool:
	return id in STATUS_BAD or id in MORE_BAD



func _fixed_row(row_name: String, height: int, child: Control) -> Control:
	var row:= Control.new()
	row.name = row_name
	row.custom_minimum_size.y = height
	row.clip_contents = true
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 段の中の CenterContainer は、画面に収める仕組み（PopupFit）の「ポップアップ」ではない
	child.set_meta("not_popup", true)
	row.add_child(child)
	child.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return row




func _fit_marks(flow: HFlowContainer, marks: Array, height: int) -> void:
	if marks.is_empty():
		return
	var room: float = my_width() - 12.0
	var gap: float = flow.get_theme_constant("h_separation")
	var row_gap: float = flow.get_theme_constant("v_separation")

	var base:= UI.px(_font(20, 16))
	var base_sizes: Array = marks.map(func(mark): return (mark as Control).custom_minimum_size)
	var chosen:= UI.px(_font(14, 12))
	for size in range(base, UI.px(_font(14, 12)) - 1, -2):
		var fit_rows:= floori((height + row_gap) / (size + row_gap))
		if fit_rows >= 1 and _mark_rows(marks, base_sizes, float(size) / base, room, gap) <= fit_rows:
			chosen = size
			break
	var scale:= float(chosen) / base
	for i in marks.size():
		var mark: Control = marks[i]
		if (base_sizes[i] as Vector2) != Vector2.ZERO:
			mark.custom_minimum_size = (base_sizes[i] as Vector2) * scale
	var max_rows:= maxi(floori((height + row_gap) / (chosen + row_gap)), 1)
	if _mark_rows(marks, base_sizes, scale, room, gap) <= max_rows:
		return

	var more:= _make_tag(Color(0.3, 0.32, 0.4, 0.95), Color.WHITE)
	more.name = "MarksMore"
	more.add_theme_font_size_override("font_size", UI.fs(_font(12, 11)))
	var more_width:= 40.0
	var rows:= 1
	var used:= 0.0
	var keep:= marks.size()
	for i in marks.size():
		var w: float = (marks[i] as Control).get_combined_minimum_size().x
		var last_row: bool = rows == max_rows
		if used > 0.0 and used + gap + w > room:
			rows += 1
			used = 0.0
			last_row = rows == max_rows
		if rows > max_rows or (last_row and used + (gap if used > 0.0 else 0.0) + w + gap + more_width > room):
			keep = i
			break
		used += (gap if used > 0.0 else 0.0) + w
	var hidden_lines: PackedStringArray = []
	for i in range(keep, marks.size()):
		var mark: Control = marks[i]
		mark.visible = false
		hidden_lines.append(mark.tooltip_text.get_slice("\n", 0))
	more.text = "+%d" % hidden_lines.size()
	more.mouse_filter = Control.MOUSE_FILTER_STOP
	var more_text:= "\n".join(hidden_lines)
	more.mouse_entered.connect(func(): tooltip_requested.emit(more, more_text))
	more.mouse_exited.connect(func(): tooltip_hidden.emit())
	more.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	flow.add_child(more)



func _mark_rows(marks: Array, base_sizes: Array, scale: float, room: float, gap: float) -> int:
	var rows:= 1
	var used:= 0.0
	for i in marks.size():
		var mark: Control = marks[i]
		var w: float = (base_sizes[i] as Vector2).x * scale if (base_sizes[i] as Vector2) != Vector2.ZERO else mark.get_combined_minimum_size().x
		if used > 0.0 and used + gap + w > room:
			rows += 1
			used = 0.0
		used += (gap if used > 0.0 else 0.0) + w
	return rows


# 古参の意地（並べた形）：HP のバーを金の縁で囲む。HP 1 のときは薄く
func _grit_rim(ready: bool, faded: bool) -> void:
	var back:= hp_bar.get_theme_stylebox("background") as StyleBoxFlat
	if back == null or not back.has_meta("rim"):
		return
	if ready:
		back.border_color = Color(GRIT_RIM, 0.45 if faded else 1.0)
		back.set_border_width_all(3)
		back.set_expand_margin_all(3)
	else:
		back.border_color = back.get_meta("rim")
		back.set_border_width_all(2)
		back.set_expand_margin_all(0)
	hp_bar.set_meta("detail", { "kind": "info", "title": L.t("cv.grit"), "text": L.t(GRIT_AT_ONE_TEXT) if faded else L.t(GRIT_TEXT), "icon": "grit" } if ready else {})
	if not ready:
		hp_bar.remove_meta("detail")


# 絵の横の状態が多いとき（4つ以上）：札を細くして、下から3段ずつ並べる。顔や隣の者にかぶせない
const SIDE_CROWD:= 4

func _pack_side_status() -> void:
	var side:= status_box.get_parent() as Control
	if side == null or side.name != "SideStatus":
		return
	var chips: Array = status_box.get_children().filter(func(child): return child is Control and child.visible and not child.is_queued_for_deletion())
	if chips.size() < SIDE_CROWD:
		side.anchor_top = 0.0
		side.offset_top = 4.0
		return
	var tall:= 0.0
	for chip in chips:
		# ▲▼ は行から外して、絵の角に小さく重ねる（幅を取らない）
		var arrow: Node = chip.find_child("GoodBad", true, false)
		if arrow is Label and arrow.get_parent() != chip and chip is PanelContainer:
			arrow.get_parent().remove_child(arrow)
			chip.add_child(arrow)
			arrow.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			arrow.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			arrow.add_theme_font_size_override("font_size", 9)
			arrow.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
			arrow.add_theme_constant_override("outline_size", 3)
			var thin: StyleBoxFlat = chip.get_theme_stylebox("panel")
			thin.content_margin_left = 2
			thin.content_margin_right = 3
		tall = maxf(tall, chip.get_combined_minimum_size().y)
	var rows: int = 3 if chips.size() <= 6 else 4
	side.anchor_top = 1.0
	side.offset_top = side.offset_bottom - rows * (tall + 3.0)


func _cap_status_rows() -> void:
	if side_status:
		_pack_side_status()
		return
	var chips: Array = status_box.get_children().filter(func(child): return not child.is_queued_for_deletion() and (child != grit_tag or grit_tag.visible) and (child != stun_guard_tag or stun_guard_tag.visible) and (child != block_tag or block_tag.visible))
	var room: float = status_room if status_room > 0.0 else my_width() - 12.0
	var gap: float = status_box.get_theme_constant("h_separation")
	var more_width: float = 44.0
	var rows:= 1
	var used:= 0.0
	var keep:= chips.size()
	for i in chips.size():
		var w: float = (chips[i] as Control).get_combined_minimum_size().x
		if used > 0.0 and used + gap + w > room:
			rows += 1

			if rows > mini(STATUS_MAX_ROWS, status_rows_max):
				keep = i
				break
			used = 0.0
		used += (gap if used > 0.0 else 0.0) + w
	if keep >= chips.size():
		return

	while keep > (1 if block_tag.visible and block_tag.get_parent() == status_box else 0) and used + gap + more_width > room:
		keep -= 1
		used -= (chips[keep] as Control).get_combined_minimum_size().x + gap
	var hidden_lines: PackedStringArray = []
	for i in range(keep, chips.size()):
		var chip: Control = chips[i]
		var title: String = chip.get_meta("detail", {}).get("title", "") if chip.has_meta("detail") else ""
		hidden_lines.append(title if title != "" else chip.tooltip_text.get_slice("\n" \
		, 0))
		if chip == grit_tag:
			grit_tag.visible = false
		else:
			status_box.remove_child(chip)
			chip.queue_free()
	var more:= _make_tag(Color(0.3, 0.32, 0.4, 0.95), Color.WHITE)
	more.name = "StatusMore"
	more.text = "+%d" % hidden_lines.size()
	more.mouse_filter = Control.MOUSE_FILTER_STOP
	var more_text:= "\n" \
		.join(hidden_lines)
	more.mouse_entered.connect(func(): tooltip_requested.emit(more, more_text))
	more.mouse_exited.connect(func(): tooltip_hidden.emit())
	status_box.add_child(more)



func refresh_flee(shown: bool) -> void:
	if flee_button != null:
		flee_button.visible = shown and not combatant.is_dead()



func _fall_if_dead() -> void:
	if combatant.is_dead():
		_fall()



func _hide_if_gone() -> void:
	if combatant.is_dead() and not combatant.will_rise and not combatant.silenced:
		visible = false




func _is_serpent() -> bool:
	return combatant is Enemy and combatant.faction == "serpent"





const BIG_ART_BACK:= Color(0.03, 0.03, 0.02, 0.34)


func use_big_art() -> void:
	if has_meta("big_serpent"):
		return
	set_meta("big_serpent", true)
	body.self_modulate.a = 0.0
	for zone_name in ["IntentZone", "InfoZone"]:
		var zone:= find_child(zone_name, true, false) as Control
		if zone == null:
			continue
		var back:= Panel.new()
		back.name = "ReadBack"
		var style:= StyleBoxFlat.new()
		style.bg_color = BIG_ART_BACK
		style.set_corner_radius_all(4)
		back.add_theme_stylebox_override("panel", style)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		zone.add_child(back)
		zone.move_child(back, 0)



const DRAGON_PARTS:= ["dr_head", "dr_body", "dr_tail"]
const DRAGON_FALLEN_TINT:= Color(0.34, 0.3, 0.32, 0.92)


func _is_dragon_part() -> bool:
	return combatant is Enemy and combatant.type_id in DRAGON_PARTS




func _link_dragon_art() -> void:
	var reach: float = 6.0 + link_gap / 2.0 + 1.0

	var part_width: float = my_width() - 12.0
	body.custom_minimum_size = Vector2(part_width, (part_width + reach) * combatant.image_size.y / combatant.image_size.x)
	var art:= TextureRect.new()
	art.name = "DragonArt"
	art.texture = combatant.image
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.self_modulate = body.self_modulate
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.offset_left = 0.0 if combatant.type_id == "dr_head" else -reach
	art.offset_right = 0.0 if combatant.type_id == "dr_tail" else reach
	body.self_modulate = Color(1, 1, 1, 0)
	body.add_child(art)


static func width_for(p_compact: bool) -> int:
	return COMPACT_WIDTH if p_compact else WIDTH



func my_width() -> int:
	return cell_width if cell_width > 0 else width_for(compact)




func _bar_width() -> int:
	if side_bars:
		return my_width() - 12 - WIDE_ARMOR_BAR_WIDTH - 4

	if wide:
		return my_width() - 24
	return mini(120 if not compact else 102, my_width() - (12 if my_width() >= 84 else 4))



static func _bar_text(label: Label, now: int, top: int, room: float) -> String:
	var spaced:= "%d / %d" % [now, top]
	var font:= UI.body_font()
	if font != null and font.get_string_size(spaced, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x <= room - 4.0:
		return spaced
	return "%d/%d" % [now, top]




func _squeeze_job_line(row: HBoxContainer) -> void:
	if not is_instance_valid(row) or row.get_child_count() < 1:
		return

	if row.get_child_count() == 1:
		var only:= row.get_child(0) as Label
		var only_room:= my_width() - 12
		if only == null or only.has_meta("fit_sizes") or UI.body_font().get_string_size(only.text, HORIZONTAL_ALIGNMENT_LEFT, -1, only.get_theme_font_size("font_size")).x <= only_room:
			return
		only.custom_minimum_size.x = only_room
		var only_px:= only.get_theme_font_size("font_size")
		UI.raw_depth += 1
		UI.fit_text(only, only_px, only_px)
		UI.raw_depth -= 1
		only.tooltip_text = only.text
		return

	var room:= my_width() - 12
	var job:= row.get_child(0) as Label
	var stars:= row.get_child(1) as Label
	if job == null or stars == null:
		return

	if int(job.get_meta("squeezed_room", -1)) == room:
		return

	var font:= UI.body_font()
	var gap:= row.get_theme_constant("separation")
	var width_of:= func() -> float:
		return font.get_string_size(job.text, HORIZONTAL_ALIGNMENT_LEFT, -1, job.get_theme_font_size("font_size")).x + gap + font.get_string_size(stars.text, HORIZONTAL_ALIGNMENT_LEFT, -1, stars.get_theme_font_size("font_size")).x
	if width_of.call() <= room:
		return

	if stars.text.length() > 1:
		stars.text = "★%d" % stars.text.length()
	if width_of.call() <= room:
		return
	var font_px:= job.get_theme_font_size("font_size")
	job.custom_minimum_size.x = maxf(24.0, room - font.get_string_size(stars.text, HORIZONTAL_ALIGNMENT_LEFT, -1, stars.get_theme_font_size("font_size")).x - gap - 4.0)
	job.set_meta("squeezed_room", room)

	var dot:= L.t("enemy.sep.dot")
	var whole: String = str(job.get_meta("kinds_whole", job.text))
	if whole.contains(dot) and not job.has_meta("fit_sizes"):
		job.set_meta("kinds_whole", whole)
		job.text = whole
		var parts:= whole.split(dot)
		var job_room:= job.custom_minimum_size.x
		while parts.size() > 1 and font.get_string_size(dot.join(parts), HORIZONTAL_ALIGNMENT_LEFT, -1, font_px).x > job_room:
			parts.resize(parts.size() - 1)
			if font.get_string_size(dot.join(parts) + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, font_px).x <= job_room:
				job.text = dot.join(parts) + "…"
				break
		if job.text != whole:
			job.tooltip_text = whole
			return
	if job.has_meta("fit_sizes"):
		return
	UI.raw_depth += 1
	UI.fit_text(job, font_px, font_px)
	UI.raw_depth -= 1
	job.tooltip_text = job.text



func _cut_crown_line(label: Label) -> void:
	if not is_instance_valid(label) or label.size.x <= 4.0 or not label.has_meta("crown_whole"):
		return
	var whole: String = label.get_meta("crown_whole")
	var sep:= L.t("crown.sep")
	var font:= label.get_theme_font("font")
	var low: int = (label.get_meta("fit_sizes") as Vector3i).y if label.has_meta("fit_sizes") else label.get_theme_font_size("font_size")
	var shown:= whole
	if font.get_string_size(whole, HORIZONTAL_ALIGNMENT_LEFT, -1, low).x > label.size.x and sep.strip_edges() != "":
		var parts:= whole.split(sep)
		while parts.size() > 1:
			parts.resize(parts.size() - 1)
			shown = sep.join(parts) + "…"
			if font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, low).x <= label.size.x:
				break
	if label.text != shown:
		label.text = shown



var job_row_ref: HBoxContainer = null



func _font(normal: int, small: int) -> int:
	return small if compact else normal



func _marked(chip: Control) -> Control:
	chip.set_meta("enemy_mark", true)
	return chip



func _make_tag(background: Color, font_color: Color) -> Label:
	var tag:= UI.make_label("", _font(13, 11))
	var style:= StyleBoxFlat.new()
	style.bg_color = background
	style.set_corner_radius_all(5)
	style.content_margin_left = 6
	style.content_margin_right = 6
	tag.add_theme_stylebox_override("normal", style)
	tag.add_theme_color_override("font_color", font_color)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tag



# 火薬樽と罠を、足もとに小さな絵で出す（体の前側の端。暗い楕円の台に、樽は橙・罠は青の縁）。
# 今ある状態のチップはそのまま残す（説明はチップのほうで出す）。
const FOOT_KEG:= Color("#ff8a3a")
const FOOT_TRAP:= Color("#6fc0ff")
const FOOT_BASE:= Vector2(64, 20)
var foot_marks: HBoxContainer


func _refresh_foot_marks() -> void:
	var kegs: Array = []
	var traps: Array = []
	if "barrel" in combatant and combatant.barrel is Dictionary and not (combatant.barrel as Dictionary).is_empty() and not combatant.is_dead():
		kegs.append(combatant.barrel)
	if "traps" in combatant and combatant.traps is Array and not combatant.is_dead():
		traps = combatant.traps
	if kegs.is_empty() and traps.is_empty():
		if foot_marks != null and is_instance_valid(foot_marks):
			foot_marks.queue_free()
		foot_marks = null
		return
	if foot_marks == null or not is_instance_valid(foot_marks):
		foot_marks = HBoxContainer.new()
		foot_marks.name = "FootMarks"
		foot_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
		foot_marks.add_theme_constant_override("separation", 2)
		art_zone.add_child(foot_marks)
	for child in foot_marks.get_children():
		child.queue_free()
	var icon_size:= clampf((body.custom_minimum_size.y if body != null else 200.0) / 4.0, 32.0, 44.0)
	# 樽が左、罠が右
	for keg in kegs:
		foot_marks.add_child(_foot_mark("work_barrel", FOOT_KEG, Color(0.75, 0.15, 0.1), keg_number_text(keg), icon_size, true))
	for trap in traps:
		foot_marks.add_child(_foot_mark("work_trap", FOOT_TRAP, Color(0.15, 0.35, 0.65), str(trap["damage"]) if int(trap["damage"]) > 0 else "", icon_size, false))
	foot_marks.set_meta("height", icon_size + 8.0)
	_place_foot_marks()
	if not status_box.resized.is_connected(_place_foot_marks):
		status_box.resized.connect(_place_foot_marks)
		art_zone.resized.connect(_place_foot_marks)


func _place_foot_marks() -> void:
	if foot_marks == null or not is_instance_valid(foot_marks):
		return
	var width:= foot_marks.get_combined_minimum_size().x
	var height:= float(foot_marks.get_meta("height", 40.0))
	# 状態のチップの段（足もとの帯）があれば、その上に置いて重ならないようにする
	var lift:= 0.0
	if status_zone != null and is_instance_valid(status_zone) and status_zone.get_parent() == art_zone and status_box != null:
		if status_box.get_children().any(func(child): return child is Control and (child as Control).visible):
			lift = status_box.size.y + 4.0
	# 前側の端：傭兵（右を向く）は右下、敵（左を向く）は左下
	var x:= art_zone.size.x - width if combatant is Merc else 0.0
	foot_marks.position = Vector2(x, art_zone.size.y - height - lift)
	foot_marks.size = Vector2(width, height)


func _foot_mark(icon_id: String, rim: Color, badge: Color, number: String, icon_size: float, fuse: bool) -> Control:
	var scale_by:= icon_size / 44.0
	var base_size:= FOOT_BASE * scale_by
	var mark:= Control.new()
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.custom_minimum_size = Vector2(base_size.x + (22.0 * scale_by if number != "" else 0.0), icon_size + 8.0)
	var icon:= TextureRect.new()
	icon.texture = Icons.texture(icon_id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size = Vector2(icon_size, icon_size)
	icon.position = Vector2((base_size.x - icon_size) / 2.0, 0)
	mark.draw.connect(func():
		# 暗い楕円の台と、種類の色の縁
		var center:= Vector2(base_size.x / 2.0, icon_size + 8.0 - base_size.y / 2.0)
		var points:= PackedVector2Array()
		for i in 25:
			var a:= TAU * i / 24.0
			points.append(center + Vector2(cos(a) * base_size.x / 2.0, sin(a) * base_size.y / 2.0))
		mark.draw_colored_polygon(points, Color(0, 0, 0, 0.45))
		mark.draw_polyline(points, rim, 2.0, true))
	mark.add_child(icon)
	if fuse:
		# 導火線の先の火
		var spark:= Control.new()
		spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spark.position = icon.position + Vector2(icon_size * 0.78, icon_size * 0.02)
		spark.draw.connect(func():
			spark.draw_circle(Vector2.ZERO, 4.0 * scale_by + 1.0, Color(1.0, 0.85, 0.2))
			spark.draw_circle(Vector2.ZERO, 2.0 * scale_by + 0.5, Color(1.0, 1.0, 0.85)))
		mark.add_child(spark)
	if number != "":
		var tag:= Label.new()
		tag.text = number
		tag.add_theme_font_size_override("font_size", _font(15, 13))
		tag.add_theme_color_override("font_color", Color.WHITE)
		var style:= StyleBoxFlat.new()
		style.bg_color = badge
		style.border_color = Color(1, 1, 1, 0.85)
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		style.content_margin_left = 3
		style.content_margin_right = 3
		tag.add_theme_stylebox_override("normal", style)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.position = Vector2(icon.position.x + icon_size * 0.8, icon_size * 0.45)
		mark.add_child(tag)
	return mark


func _status_signature(dead: bool) -> String:
	# 状態の印は HP やブロックの数を使わないので、作り直すかどうかの判定に入れない（殴られるたびに全部作り直すと重い）
	var parts: Array = [dead, combatant.statuses, lasting.map(func(card): return str(card)), moved_mark, behind_mark, sturdy, sturdy_text, shoulder, my_width(), TranslationServer.get_locale(), grit_tag.visible if grit_tag != null else false, stun_guard, block_tag.visible, status_room, status_rows_max]
	if combatant is Merc:
		parts.append(BetFight.guarded(combatant))
	if combatant is Enemy:
		var foe: Enemy = combatant
		parts.append_array([foe.pinned, foe.traps, foe.barrel, foe.trick, foe.counter, foe.trick_role, foe.flag_hp])
	return var_to_str(parts)


func refresh(intent: Array, p_targetable: bool, is_front: bool) -> void:
	_refresh_foot_marks.call_deferred()
	_refresh_rank()
	if job_row_ref != null and is_instance_valid(job_row_ref):
		_squeeze_job_line(job_row_ref)
	var dead:= combatant.is_dead()
	targetable = p_targetable and not dead
	highlighted = false
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if targetable else Control.CURSOR_ARROW

	if crowd != null:
		crowd.show_left(combatant.horde_left())
	hp_bar.value = combatant.hp
	hp_label.text = _bar_text(hp_label, combatant.hp, combatant.max_hp, _bar_width()) if side_bars else ("%d / %d" if my_width() >= 100 else "%d/%d") % [combatant.hp, combatant.max_hp]
	if stacked:
		_fit_bar_label(hp_label)
	if cap_label != null:
		cap_label.text = BossTricks.cap_label(maxi(combatant.turn_cap, 0))

		var cap_font:= cap_label.get_theme_font("font")
		if _is_serpent() or (cap_font != null and cap_font.get_string_size(cap_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.FONT_MIN).x > my_width() - 14.0):
			cap_label.text = L.t("trick.cap_label_short", { "n": maxi(combatant.turn_cap, 0) })
		cap_label.modulate.a = 0.0 if dead else 1.0
	front_tag.visible = is_front and not dead
	if stun_guard_tag != null:
		stun_guard_tag.visible = stun_guard and not dead
	if grit_tag != null:
		grit_tag.visible = grit_ready and not dead and not side_status
		if side_status:
			_grit_rim(grit_ready and not dead, combatant.hp == 1)

		var at_one: bool = combatant.hp == 1
		grit_tag.modulate.a = 0.4 if at_one else 1.0
		var grit_text: String = L.t(GRIT_AT_ONE_TEXT) if at_one else L.t(GRIT_TEXT)
		if grit_tag.get_child_count() > 0:
			grit_tag.get_child(0).tooltip_text = L.t("cv.grit_tip", { "grit_text": grit_text })
		grit_tag.set_meta("detail", { "kind": "info", "title": L.t("cv.grit"), "text": grit_text, "icon": "grit" })
	block_tag.visible = combatant.block > 0 and not dead
	if block_veil != null:
		block_veil.visible = block_tag.visible
	Icons.set_number(block_tag.get_child(0), str(combatant.block))

	var merc_top: int = maxi((combatant as Merc).max_armor(), (combatant as Merc).battle_armor_top) if combatant is Merc else 0
	Icons.set_number(armor_tag.get_child(0), "%d/%d" % [combatant.armor, merc_top] if merc_top > 0 else str(combatant.armor))

	armor_tag.visible = false
	armor_top_seen = maxi(armor_top_seen, maxi(combatant.armor, merc_top if combatant is Merc else (combatant as Enemy).base_armor))
	armor_bar.visible = armor_top_seen > 0 and not dead
	armor_bar.max_value = maxi(armor_top_seen, 1)
	armor_bar.value = combatant.armor
	armor_label.text = _bar_text(armor_label, combatant.armor, armor_top_seen, WIDE_ARMOR_BAR_WIDTH) if side_bars else ("%d / %d" if my_width() >= 100 else "%d/%d") % [combatant.armor, armor_top_seen]
	if stacked:
		_fit_bar_label(armor_label)
	if leader_tag != null:
		leader_tag.visible = not dead
	if weapon_tag != null:
		weapon_tag.visible = not dead

	var tag_top:= 0.0
	for tag in [armor_tag, leader_tag, weapon_tag]:
		if tag != null and tag.visible:
			tag.position.y = tag_top
			tag_top += tag.get_combined_minimum_size().y + 2
	if intent_box != null:
		var shown_intent: Array = [] if dead and not (combatant is Enemy and combatant.will_rise) else intent
		var key:= var_to_str([shown_intent, combatant.hp, combatant.max_hp, my_width(), snipe_name, turn_now, TranslationServer.get_locale()])
		if key != _intent_key or intent_box.get_child_count() == 0 and not shown_intent.is_empty():
			_fill_intent(shown_intent)
			_intent_key = key


	if combatant is Enemy:
		body.tooltip_text = body_tip([] if dead else intent)

	var status_key:= _status_signature(dead)
	var status_same:= status_key == _status_key
	_status_key = status_key
	if not status_same:
		for child in status_box.get_children():
			if child != grit_tag and child != stun_guard_tag and child != block_tag:
				child.queue_free()
	if not dead and not status_same:

		var status_ids: Array = combatant.statuses.keys().filter(func(one): return one not in STATUS_BAD) + combatant.statuses.keys().filter(func(one): return one in STATUS_BAD)
		for id in status_ids:
			status_box.add_child(_make_status_chip(id, combatant.statuses[id]))

		if combatant is Enemy and combatant.pinned and not combatant.statuses.has("daze"):
			status_box.add_child(_make_status_chip("daze", 1))
		if combatant is Merc and BetFight.guarded(combatant):
			status_box.add_child(Icons.chip("unbeaten_shield", L.t("ui2.bet.wake_guard"), L.t("ui2.bet.wake_guard_tip"), 18))

		for card in lasting:
			status_box.add_child(_make_lasting_chip(card))
		if moved_mark > 0 and combatant is Enemy:
			status_box.add_child(Icons.chip("card_push", L.t("cv.moved"), L.t("cv.moved_tip", { "n": moved_mark }), 18))
		if behind_mark and combatant is Enemy:
			status_box.add_child(Icons.chip("back", L.t("cv.behind"), L.t("cv.behind_tip"), 18))
		if sturdy > 0:
			status_box.add_child(_good_tag("sturdy", L.t("cv.sturdy", { "sturdy": sturdy }),
				L.t("cv.sturdy_tip", { "sturdy": sturdy, "sturdy_text": sturdy_text }), str(sturdy)))

		if shoulder > 0 and combatant is Merc:
			var shoulder_chip:= _good_tag("origin_militia", L.t("r474.shoulder.title"), L.t("r474.shoulder.tip", { "n": shoulder }), "-%d" % shoulder)
			shoulder_chip.name = "ShoulderMark"

			shoulder_chip.set_meta("shoulder", shoulder)
			status_box.add_child(shoulder_chip)

		if combatant is Enemy:
			for trap in combatant.traps:
				status_box.add_child(_marked(_make_work_chip("work_trap", L.t("cv.trap"), str(trap["damage"]) if trap["damage"] > 0 else "", trap_text(trap), WORK_TRAP_COLOR)))
			if not combatant.barrel.is_empty():
				status_box.add_child(_marked(_make_work_chip("work_barrel", L.t("cv.keg"), keg_number_text(combatant.barrel), barrel_text(combatant.barrel), WORK_BARREL_COLOR)))

			if combatant.trick != "":
				status_box.add_child(_marked(_make_trick_chip()))

			if combatant.counter != "":
				status_box.add_child(_marked(_make_counter_chip()))
			if combatant.trick_role != "":
				status_box.add_child(_marked(_make_role_chip()))

			if combatant.flag_hp > 0:
				status_box.add_child(_marked(_make_flag_chip()))

			var marks: Array = status_box.get_children().filter(func(child): return child.has_meta("enemy_mark") and not child.is_queued_for_deletion())
			for j in marks.size():
				status_box.move_child(marks[j], j + (1 if block_tag.get_parent() == status_box else 0))
		_cap_status_rows()

	if Effects.enabled and combatant.statuses != last_statuses and not dead:
		_bounce_statuses()
		_pop_gains()
		_pop_losses()
	seen_once = true
	last_statuses = combatant.statuses.duplicate()
	_refresh_aura(dead)
	_refresh_mood(intent, dead)

	if combatant is Enemy and combatant.silenced:

		modulate = Color(0.42, 0.42, 0.48, 0.85)
		body.rotation = 0.0
		hp_label.text = L.t("cv.silenced")
	elif combatant is Enemy and combatant.fled:

		modulate.a = 0.0
	elif combatant is Enemy and dead and _is_dragon_part() and not combatant.will_rise:

		modulate = DRAGON_FALLEN_TINT
		body.rotation = 0.0
	elif dead and not was_dead and Effects.enabled:
		if fall_delay > 0.0:
			get_tree().create_timer(fall_delay).timeout.connect(_fall_if_dead)
		else:
			_fall()
	elif not dead and was_dead:

		body.rotation = 0.0
		modulate.a = 1.0
	elif not (dead and Effects.enabled):
		modulate.a = 0.3 if dead else 1.0

	if combatant is Enemy and dead and not combatant.will_rise and not combatant.silenced and not combatant.fled and not _is_dragon_part():
		if not Effects.enabled:
			visible = false
		elif not was_dead:
			get_tree().create_timer(Effects.t(0.5) + fall_delay).timeout.connect(_hide_if_gone)
	elif combatant is Enemy and not dead:
		visible = true
	was_dead = dead
	if combatant.hp < last_hp:
		_flash()
	elif combatant.hp > last_hp and seen_once and not dead:
		_show_heal(combatant.hp - last_hp)
	last_hp = combatant.hp
	_update_frame()






const SKILL_BUTTON_SIZE:= 48
const SKILL_ICON_SIZE:= 34

const SKILL_GLOW_COLOR:= Color(1.0, 0.85, 0.4)
const SKILL_IDLE_COLOR:= Color(0.45, 0.47, 0.55)
const SKILL_USED_TINT:= Color(0.55, 0.55, 0.55, 0.7)
const SKILL_USED_MARK:= "✓"






const SKILL_MIN_SIZE:= 28
const ART_CORE:= 0.7
# 装備の技の印を、絵の段の端に積む（自分の傭兵は右、相手の団の者は左＝前の側）
func _build_skill_row(holder: Merc) -> void:
	var skill_row:= VBoxContainer.new()
	skill_row.name = "SkillRow"
	skill_row.alignment = BoxContainer.ALIGNMENT_END
	skill_row.add_theme_constant_override("separation", 2)
	skill_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var skill_slots: Array = Equipment.SLOTS.filter(func(slot):
		var id: String = holder.slot_item(slot)
		return not Equipment.skill(id).is_empty() and not Equipment.auto_skill(id))
	for slot in skill_slots:
		var id: String = holder.slot_item(slot)
		var one:= HBoxContainer.new()
		one.alignment = BoxContainer.ALIGNMENT_END
		one.add_theme_constant_override("separation", 2)
		one.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var button:= _make_skill_button(id, slot)

		var number:= UI.make_label("", _font(13, 11))
		number.name = "SkillNumber" if slot == Equipment.WEAPON else "ArmorSkillNumber"
		number.add_theme_color_override("font_color", Color(1.0, 0.86, 0.6))
		number.add_theme_color_override("font_outline_color", Color.BLACK)
		number.add_theme_constant_override("outline_size", 4)
		number.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		number.visible = false
		one.add_child(button)
		button.add_child(number)
		number.set_anchors_preset(Control.PRESET_TOP_LEFT)
		number.position = Vector2(-4, -8)
		number.z_index = 1
		skill_row.add_child(one)
		skill_numbers[slot] = number
		if slot == Equipment.ARMOR:
			armor_skill_button = button
		else:
			skill_button = button
	var on_left: bool = not (combatant is Merc)
	if skill_row.get_child_count() > 0:
		skill_row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT if on_left else Control.PRESET_BOTTOM_RIGHT)
		skill_row.grow_horizontal = Control.GROW_DIRECTION_END if on_left else Control.GROW_DIRECTION_BEGIN
		skill_row.grow_vertical = Control.GROW_DIRECTION_BEGIN

		skill_row.offset_bottom = -2
		skill_row.offset_top = skill_row.offset_bottom
		skill_row.z_index = 2
		art_zone.add_child(skill_row)
		_fit_skill_column(skill_row, on_left)
	else:
		skill_row.free()


# 相手の団（ゴースト）にも、写しの傭兵の装備の技の印をつける（押せない。使えるか・使ったかを見るだけ）
var ghost_skills_added:= false


func add_ghost_skills(shadow: Merc) -> void:
	if ghost_skills_added or shadow == null:
		return
	ghost_skills_added = true
	_build_skill_row(shadow)


func _fit_skill_column(skill_row: VBoxContainer, on_left: bool = false) -> void:
	var count:= skill_row.get_child_count()

	var margin: int = 2 if my_width() < 84 else 6
	var zone_width:= float(my_width() - margin * 2)
	var zone_height:= art_zone_height(compact, wide, field_height, merc_reserve)
	var top_room: int = _font(24, 20) + 2
	var side_top: int = mini(_font(SKILL_BUTTON_SIZE, 44), int(zone_width * 0.3))
	var side: int = clampi((zone_height - 2 - top_room - 2 * (count - 1)) / maxi(count, 1), SKILL_MIN_SIZE, maxi(side_top, SKILL_MIN_SIZE))
	for one in skill_row.get_children():
		for button in one.get_children():
			if button is Button:
				button.custom_minimum_size = Vector2(side, side)
				button.add_theme_constant_override("icon_max_width", maxi(side - 12, 16))
	var right_limit:= zone_width - side - 4

	if status_zone != null:
		status_zone.offset_right = -(side + 4)
		status_room = right_limit
	# 相手の団の技の印は、絵の大きさが決まったあとで足すので、絵は縮めない（印は絵の左下に重ねる）
	if on_left:
		return
	var core:= body.custom_minimum_size.x * ART_CORE
	if core > right_limit and core > 0:
		body.custom_minimum_size *= right_limit / core
		body.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
		body.grow_horizontal = Control.GROW_DIRECTION_BOTH
		body.grow_vertical = Control.GROW_DIRECTION_BEGIN
		core = right_limit
	var shift:= zone_width / 2.0 + core / 2.0 - right_limit
	if shift > 0:
		var sign:= -1.0 if on_left else 1.0
		body.offset_left -= shift * sign
		body.offset_right -= shift * sign



static func _skill_box(border: Color, width: int, fill: Color, glow: bool = false) -> StyleBoxFlat:
	var box:= StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(width)

	if glow:
		box.shadow_color = Color(SKILL_GLOW_COLOR, 0.75)
		box.shadow_size = 4
	box.set_corner_radius_all(5)
	box.set_content_margin_all(2)
	return box



static func item_icon_or_slot(id: String, slot: String) -> Texture2D:
	for extension in ["png", "svg"]:
		if id != "" and ResourceLoader.exists("%s%s.%s" % [Equipment.ICON_DIR, id, extension]):
			return Equipment.icon(id)
	return Icons.texture("slot_weapon" if slot == Equipment.WEAPON else "slot_armor")



func _make_skill_button(id: String, slot: String) -> Button:
	var button:= Button.new()
	button.name = "SkillButton" if slot == Equipment.WEAPON else "ArmorSkillButton"

	button.set_meta("skill_of", combatant)
	button.set_meta("skill_slot", slot)
	button.icon = item_icon_or_slot(id, slot)
	button.set_meta("grade_color", Grades.COLORS.get(Grades.of_item(id), SKILL_IDLE_COLOR))
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_constant_override("icon_max_width", _font(SKILL_ICON_SIZE, 30))

	button.custom_minimum_size = Vector2(_font(SKILL_BUTTON_SIZE, 44), _font(SKILL_BUTTON_SIZE, 44))
	button.set_meta(UI.SMALL_OK, "戦闘の札の絵の段の右の端に積む技のボタン（絵にかぶらないよう、絵の段の高さで 28〜48）")
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_NONE
	if combatant is Merc:
		button.pressed.connect(func(): skill_pressed.emit(self, slot))

	var mark:= UI.make_label(SKILL_USED_MARK, 13)
	mark.name = "UsedMark"
	mark.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
	mark.add_theme_color_override("font_outline_color", Color.BLACK)
	mark.add_theme_constant_override("outline_size", 4)
	mark.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	mark.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	mark.grow_vertical = Control.GROW_DIRECTION_BEGIN
	mark.offset_right = 2
	mark.offset_bottom = 3
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.visible = false
	button.add_child(mark)

	var foe: bool = combatant is Enemy and combatant.mirrored
	button.set_meta("detail", { "kind": "info", "title": Equipment.skill_name(id), "text": "%s\n%s" % [Equipment.skill_text(id, foe), L.t("cv.skill_detail", { "item_name": Equipment.item_name(id) })], "texture": Equipment.icon(id) })
	button.mouse_entered.connect(func():
		var skill_text:= Equipment.skill_brief(id, foe)
		if button.get_meta("used", false):
			skill_text += "\n" + L.t("cv.skill_used_note")
		tooltip_requested.emit(button, skill_text))
	button.mouse_exited.connect(func(): tooltip_hidden.emit())
	return button



var skill_numbers:= {}


func set_skill_number(slot: String, text: String) -> void:
	var number: Label = skill_numbers.get(slot)
	if number == null or not is_instance_valid(number):
		return
	number.text = text
	number.visible = text != ""




func refresh_skill(usable: bool, choosing: bool, used: bool = false, slot: String = Equipment.WEAPON) -> void:
	var button: Button = armor_skill_button if slot == Equipment.ARMOR else skill_button
	if button == null:
		return
	button.disabled = not usable
	button.set_meta("used", used)
	button.tooltip_text = ""
	var grade_color: Color = button.get_meta("grade_color", SKILL_IDLE_COLOR)
	var ready_box:= _skill_box(grade_color, 2, Color(0.203, 0.159, 0.124, 0.95), true)
	var idle_box:= _skill_box(Color(grade_color, 0.55) if not used else SKILL_IDLE_COLOR, 1, Color(0.157, 0.123, 0.096, 0.9))
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, ready_box if usable else idle_box)
	button.add_theme_stylebox_override("disabled", idle_box)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.modulate = TARGET_COLOR if choosing else (SKILL_USED_TINT if used else Color.WHITE)
	var mark:= button.get_node_or_null("UsedMark")
	if mark != null:
		mark.visible = used




func refresh_spent(spent: Array) -> void:
	for mark in mark_chips:
		if not is_instance_valid(mark) or not mark.has_meta("spent_of"):
			continue
		var of: Array = mark.get_meta("spent_of")
		var table: Dictionary = Perks.PERKS if of[0] == "perk" else Traits.TRAITS
		var used:= false
		for key in spent:
			if String(key).get_slice(":", 0) == of[0] and table.get(of[1], {}).has(String(key).get_slice(":", 1)):
				used = true
		mark.modulate.a = 0.45 if used else 1.0



func set_forecast(text: String, harmless: bool = false) -> void:
	forecast_tag.visible = text != "" and not combatant.is_dead()
	var style: StyleBoxFlat = forecast_tag.get_theme_stylebox("panel")
	style.bg_color = FORECAST_SAFE_COLOR if harmless else FORECAST_COLOR

	if text.ends_with(GRIT_WORD):
		style.bg_color = FORECAST_GRIT_COLOR
	if text == forecast_text:
		return
	forecast_text = text

	var row: HBoxContainer = forecast_tag.get_child(0).get_child(0)
	for one_row in forecast_tag.get_child(0).get_children():
		for child in one_row.get_children():
			one_row.remove_child(child)
			child.queue_free()
	var words:= text.split(" ", false)

	var font_size:= _font(18, FORECAST_MIN_FONT)
	forecast_font = font_size
	var index:= 0

	var hp_part: Control = null
	var guarded:= false
	while index < words.size():
		var word: String = words[index]
		if word in ["被ダメ", "ダメージ"] and index + 1 < words.size():
			var value: String = words[index + 1]
			hp_part = _forecast_part("hp", L.t("cv.fc.hp_taken") if word == "被ダメ" else L.t("cv.fc.hp_dealt"), value if value == "0" else "−" + value, font_size)
			hp_part.name = "HpPart"
			hp_part.set_meta("zero", value == "0")
			row.add_child(hp_part)
			index += 1
		elif word == EXECUTE_WORD:

			var execute:= _forecast_part("skull", L.t("cv.fc.execute"), forecast_word(word), font_size)
			execute.name = "KillMark"
			row.add_child(execute)
		elif word == "撃破":

			var kill:= _forecast_part("skull", L.t("cv.fc.kill"), forecast_word(word), font_size)
			kill.name = "KillMark"
			row.add_child(kill)
		elif word.begins_with("盾"):
			var block_part:= _forecast_part("block", L.t("cv.fc.block"), word.trim_prefix("盾").replace("-", "−"), font_size)
			block_part.set_meta("guard_part", true)
			row.add_child(block_part)
		elif word.begins_with("甲"):
			var armor_part:= _forecast_part("armor", L.t("cv.fc.armor"), word.trim_prefix("甲").replace("-", "−"), font_size)
			armor_part.set_meta("guard_part", true)
			row.add_child(armor_part)
		elif word.begins_with("柵"):

			var fence_part:= _forecast_part("work_fence", L.t("cv.fc.fence"), word.trim_prefix("柵").replace("-", "−"), font_size)
			fence_part.set_meta("guard_part", true)
			row.add_child(fence_part)
		elif word == Surrender.SPARE_WORD:

			var spare:= _forecast_part(Surrender.FLAG_ICON, L.t("cv.fc.spare"), "HP1", font_size)
			spare.name = "SpareMark"
			row.add_child(spare)
		elif word == CAP_WORD:

			var cap:= _forecast_part(BossTricks.CAP_ICON, L.t(BossTricks.CAP_LINE), forecast_word(word), font_size)
			cap.name = "CapMark"
			row.add_child(cap)
		elif word == DAZE_WORD:

			row.add_child(_forecast_part("daze", L.t("cv.fc.daze"), forecast_word(word), font_size))
		elif word == MOVED_WORD:

			var moved:= Icons.chip("intent_knockback", L.t("cv.fc.moved"), "", font_size + 2)
			moved.name = "MovedMark"
			moved.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(moved)
		elif word.begins_with("残") and word.trim_prefix("残").is_valid_int() and text.ends_with(GRIT_WORD):

			var grit:= _forecast_part("grit", forecast_word(GRIT_WORD) + " / " + L.t("cv.fc.hp_left"), word.trim_prefix("残"), font_size)
			grit.name = "GritMark"
			row.add_child(grit)
		elif word.begins_with("残") and word.trim_prefix("残").is_valid_int():

			var arrow:= UI.make_label("→", font_size)
			arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(arrow)
			row.add_child(_forecast_part("hp", L.t("cv.fc.hp_left"), word.trim_prefix("残"), font_size))
		elif word == GRIT_WORD:

			if row.find_child("GritMark", false, false) == null:
				var grit:= Icons.chip("grit", forecast_word(word), "", font_size + 2)
				grit.name = "GritMark"
				grit.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.add_child(grit)
		else:

			var note:= UI.make_label(forecast_word(word), font_size)
			note.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(note)
		if word.begins_with("盾") or word.begins_with("甲") or word.begins_with("柵"):
			guarded = true
		index += 1
	if hp_part != null:
		if guarded and hp_part.get_meta("zero", false):
			row.remove_child(hp_part)
			hp_part.queue_free()
		else:

			var last_guard:= -1
			for i in row.get_child_count():
				if row.get_child(i).has_meta("guard_part"):
					last_guard = i
			row.move_child(hp_part, maxi(last_guard, 0) if last_guard > hp_part.get_index() else hp_part.get_index())
	_fit_forecast.call_deferred()



func set_forecast_note(text: String) -> void:
	forecast_tag.tooltip_text = text
	forecast_tag.mouse_filter = Control.MOUSE_FILTER_PASS if text != "" else Control.MOUSE_FILTER_IGNORE





const FORECAST_MIN_FONT:= 13
var forecast_font:= 16


func _fit_forecast() -> void:
	if not is_instance_valid(forecast_tag):
		return
	var lines: VBoxContainer = forecast_tag.get_child(0)
	var row: HBoxContainer = lines.get_child(0)
	var row2: HBoxContainer = lines.get_child(1)
	for child in row2.get_children():
		row2.remove_child(child)
		row.add_child(child)
	row2.hide()

	var room: float = my_width() - 4.0
	var min_ratio: float = minf(1.0, float(UI.FONT_MIN) / float(maxi(UI.fs(forecast_font), 1)))
	var wide: float = forecast_tag.get_minimum_size().x
	if room / maxf(wide, 1.0) < min_ratio and row.get_child_count() >= 2:
		var keep: int = (row.get_child_count() + 1) / 2
		while row.get_child_count() > keep:
			var moved: Node = row.get_child(keep)
			row.remove_child(moved)
			row2.add_child(moved)
		row2.show()
		wide = forecast_tag.get_minimum_size().x
	var ratio: float = clampf(room / maxf(wide, 1.0), min_ratio, 1.0)

	if forecast_slot != null and row2.visible:
		ratio = clampf(minf(ratio, float(FORECAST_SLOT_HEIGHT + 16) / maxf(forecast_tag.get_minimum_size().y, 1.0)), min_ratio, 1.0)
	forecast_tag.pivot_offset = Vector2(wide / 2.0, forecast_tag.get_minimum_size().y)
	forecast_tag.scale = Vector2(ratio, ratio)
	forecast_tag.set_meta("shown_width", wide * ratio)
	_keep_forecast_on_screen.call_deferred(wide * ratio)



func _rekeep_forecast() -> void:
	if is_instance_valid(forecast_tag) and forecast_tag.visible and forecast_tag.has_meta("shown_width"):
		_keep_forecast_on_screen(float(forecast_tag.get_meta("shown_width")))



func _keep_forecast_on_screen(_shown_width: float) -> void:
	if not is_instance_valid(forecast_tag) or not forecast_tag.is_inside_tree():
		return



	var half: float = forecast_tag.get_combined_minimum_size().x / 2.0
	forecast_tag.offset_left = -half
	forecast_tag.offset_right = half
	_shift_forecast()



func _shift_forecast() -> void:
	if not is_instance_valid(forecast_tag) or not forecast_tag.is_inside_tree():
		return
	var full: float = forecast_tag.size.x
	var half: float = full / 2.0
	forecast_tag.pivot_offset.x = half
	var shown_width: float = full * forecast_tag.scale.x
	var center: float = forecast_tag.get_parent().get_global_rect().get_center().x
	var view_width: float = get_viewport_rect().size.x
	var left: float = center - shown_width / 2.0
	var shift:= 0.0
	if left < 4.0:
		shift = 4.0 - left
	elif left + shown_width > view_width - 4.0:
		shift = view_width - 4.0 - (left + shown_width)
	forecast_tag.offset_left = -half + shift
	forecast_tag.offset_right = half + shift
	# 敵の予測は、名前に重ならないよう、予告の上に置く
	if forecast_slot == null and sparse() and intent_box != null:
		var above: float = intent_box.get_global_rect().position.y - art_zone.get_global_rect().position.y - 2.0
		forecast_tag.offset_bottom = minf(above, 4.0)
		forecast_tag.offset_top = forecast_tag.offset_bottom




const EXECUTE_WORD:= "倒せる"
const FORECAST_WORDS:= { "倒せる": "cv.fc.word.execute", "戦死": "cv.fc.word.dies", "撃破": "cv.fc.word.kill", "怯む": "cv.fc.word.stagger", "古参の意地": "cv.grit",
	"耐える": "cv.fc.word.cap", "朦朧": "cv.fc.word.daze", "目安": "cv.fc.word.guess" }
static func forecast_word(word: String) -> String:
	return L.t(FORECAST_WORDS[word]) if FORECAST_WORDS.has(word) else word


func _forecast_part(icon: String, title: String, value: String, font_size: int) -> HBoxContainer:
	var part:= Icons.number(icon, title, value, "", font_size + 2, font_size)
	part.mouse_filter = Control.MOUSE_FILTER_IGNORE
	part.tooltip_text = ""
	return part


func set_highlighted(value: bool) -> void:
	highlighted = value
	_update_frame()



# 状態ではないが、その者を助けている印（堅牢・肩代わり）。強化の札と同じ見た目にそろえる
func _good_tag(icon: String, title: String, text: String, number: String) -> PanelContainer:
	var chip:= _make_number_tag(icon, title, text, GOOD_FILL, _font(18, 15), _font(14, 12))
	Icons.set_number(chip.get_child(0), number)
	var style: StyleBoxFlat = chip.get_theme_stylebox("panel")
	style.border_color = GOOD_EDGE
	style.set_border_width_all(2)
	return chip


func _make_status_chip(id: String, amount: int) -> PanelContainer:
	var chip:= _make_number_tag(id, Status.display_name(id), Status.text_for(id, combatant is Enemy), Color(Status.INFO[id]["color"], 0.85), _font(18, 15), _font(14, 12))

	Icons.set_number(chip.get_child(0), "%d/%d" % [amount, CardData.KNOCK_LIMIT] if id == "knock" else str(amount))
	var bad:= is_bad(id)
	var style: StyleBoxFlat = chip.get_theme_stylebox("panel").duplicate()
	style.bg_color = BAD_FILL if bad else GOOD_FILL
	style.border_color = BAD_EDGE if bad else GOOD_EDGE
	style.set_border_width_all(2)
	chip.add_theme_stylebox_override("panel", style)
	var arrow:= Label.new()
	arrow.name = "GoodBad"
	arrow.text = "▼" if bad else "▲"
	arrow.add_theme_font_size_override("font_size", UI.fs(_font(11, 10)))
	arrow.add_theme_color_override("font_color", BAD_EDGE if bad else GOOD_EDGE)
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrow.set_meta(UI.SMALL_OK, "印の横の小さな矢印")
	chip.get_child(0).add_child(arrow)

	Glossary.link(chip, Status.term(id), true)
	return chip



const WORK_TRAP_COLOR:= Color(0.45, 0.36, 0.2, 0.9)
const WORK_BARREL_COLOR:= Color(0.62, 0.24, 0.12, 0.9)



func _make_work_chip(icon: String, word: String, number: String, text: String, color: Color) -> PanelContainer:
	var chip:= _make_number_tag(icon, word, text, color, _font(18, 15), _font(14, 12))
	chip.name = "WorkMark"

	chip.set_meta("work", icon)
	Icons.set_number(chip.get_child(0), number)
	Glossary.link(chip, word, true)
	return chip



func _make_trick_chip() -> PanelContainer:
	var chip:= _make_number_tag(BossTricks.ICONS.get(combatant.trick, ""), BossTricks.chip_text(combatant), "",
		BossTricks.OFF_COLOR if combatant.trick_off else BossTricks.CHIP_COLOR, _font(18, 15), _font(14, 12))
	chip.name = "TrickMark"
	chip.set_meta("trick", combatant.trick)
	Icons.set_number(chip.get_child(0), BossTricks.chip_number(combatant))
	if combatant.trick_off:
		chip.modulate = Color(1, 1, 1, 0.6)
	Glossary.link(chip, "仕掛け", true)
	return chip



func _make_counter_chip() -> PanelContainer:
	var chip:= _make_number_tag(BossTricks.COUNTER_ICONS.get(combatant.counter, ""), BossTricks.counter_text(combatant, turn_now, snipe_name), "",
		BossTricks.CHIP_COLOR, _font(18, 15), _font(14, 12))
	chip.name = "CounterMark"
	chip.set_meta("trick", combatant.counter)
	Icons.set_number(chip.get_child(0), BossTricks.counter_number(combatant, turn_now))
	Glossary.link(chip, "仕掛け", true)
	return chip



func _make_role_chip() -> PanelContainer:
	var chip:= _make_number_tag(BossTricks.ICONS.get(combatant.trick_role, ""), BossTricks.role_text(combatant), "", BossTricks.CHIP_COLOR, _font(18, 15), _font(14, 12))
	chip.name = "TrickRole"
	chip.set_meta("trick_role", combatant.trick_role)
	Icons.set_number(chip.get_child(0), BossTricks.role_name(combatant.trick_role))
	Glossary.link(chip, "仕掛け", true)
	return chip




func _make_flag_chip() -> PanelContainer:
	var chip:= _make_number_tag(Surrender.FLAG_ICON, L.t("cv.surrender"), Surrender.flag_text(combatant.flag_hp), Color(0.32, 0.32, 0.3), _font(18, 15), _font(14, 12))
	chip.name = "SurrenderMark"
	Icons.set_number(chip.get_child(0), "≤%d" % combatant.flag_hp)
	chip.tooltip_text = Surrender.flag_text(combatant.flag_hp)
	Glossary.link(chip, "降参", true)
	return chip


static func trap_text(trap: Dictionary) -> String:
	var parts: PackedStringArray = []
	if trap["damage"] > 0:
		parts.append(L.t("cv.trap_damage", { "trap": trap["damage"] }))
	for id in trap["statuses"]:
		parts.append("%s %d" % [Status.display_name(id), trap["statuses"][id]])
	if trap.get("vulnerable", 0) > 0:
		parts.append(L.t("cv.trap_vulnerable", { "trap": trap["vulnerable"] }))
	if trap["flinch"]:
		parts.append(L.t("cv.trap_stagger"))
	if trap["push"]:
		parts.append(L.t("cv.trap_push"))
	var text:= L.t("cv.trap_text", { "trap": trap["name"], "display_name": MercTypes.shown_name(trap["owner"].display_name), "join": L.t("battle.sep.comma").join(parts) })

	var bonus_line:= work_bonus_line(trap.get("bonus", [0, 0]))
	return text if bonus_line == "" else text + "\n" + bonus_line



static func work_bonus_line(bonus: Array) -> String:
	if bonus.size() < 2:
		return ""
	var parts: PackedStringArray = []
	if int(bonus[0]) != 0:
		parts.append(L.t("cv.bonus_strength" if int(bonus[0]) > 0 else "cv.bonus_strength_minus", { "n": absi(int(bonus[0])) }))
	if int(bonus[1]) > 0:
		parts.append(L.t("cv.bonus_arm", { "n": int(bonus[1]) }))
	return L.t("cv.bonus_line", { "join": L.t("battle.sep.dot").join(parts) }) if not parts.is_empty() else ""



static func keg_number_text(keg: Dictionary) -> String:
	var main: int = int(keg.get("shown", keg["damage"]))
	var side: int = int(keg.get("shown_side", keg["side"]))
	return str(main) if side == main else "%d/%d" % [main, side]



static func barrel_text(keg: Dictionary) -> String:
	var owner_name: String = MercTypes.shown_name(keg["owner"].display_name) if keg.get("owner") != null else "-"
	var lines: PackedStringArray = [L.t("cv.keg_text", { "keg": keg["name"], "display_name": owner_name, "keg3": keg.get("shown", keg["damage"]), "keg4": keg.get("shown_side", keg["side"]) })]

	if keg.has("side_names"):
		var names: Array = keg["side_names"]
		lines.append(L.t("cv.keg_sides", { "names": L.t("battle.sep.dot").join(PackedStringArray(names)) }) if not names.is_empty() else L.t("cv.keg_sides_none"))

	var bonus_line:= work_bonus_line(keg.get("bonus", [0, 0]))
	if bonus_line != "":
		lines.append(bonus_line)
	return "\n".join(lines)




var lasting: Array = []

var lasting_stats: Dictionary = {}
const LASTING_COLOR:= Color(0.42, 0.33, 0.12, 0.92)



const FX_AURA:= preload("res://scripts/fx_aura.gd")
var fx_aura: Control


var foe_mood: FoeMood


# 敵が次にしようとしていること（ため・回復・強化など）を、体のまわりの様子で見せる
func _refresh_mood(intent: Array, dead: bool) -> void:
	if not (combatant is Enemy):
		return
	var next:= FoeMood.kind_of(combatant, intent) if Effects.card_fx_on() and not dead else ""
	if foe_mood == null:
		if next == "":
			return
		foe_mood = FoeMood.new()
		body.add_child(foe_mood.back)
		body.add_child(foe_mood)
	foe_mood.show_kind(next, 1.25 if combatant.is_leader else 1.0)


# 戦闘の画面の演出（無いときは null）
func _battle_fx() -> Effects:
	var scene:= get_tree().current_scene if is_inside_tree() else null
	if scene == null or scene.get("battle_over") == true or scene.get("replaying") == true:
		return null
	var fx = scene.get("fx")
	return fx if fx != null and is_instance_valid(fx) else null


func _show_heal(n: int) -> void:
	var fx:= _battle_fx()
	if fx != null:
		fx.heal(self, n)


# 状態が付いた瞬間の絵（味方も敵も）
func _pop_losses() -> void:
	var fx:= _battle_fx()
	if fx == null or not seen_once:
		return
	# 1度にたくさん付いても、絵は3つまで（ごちゃごちゃして見えなくなるため）
	var shown:= 0
	for id in combatant.statuses:
		if int(combatant.statuses[id]) > int(last_statuses.get(id, 0)) and MoreFx.STATUS.has(id):
			fx.status_hit(self, id)
			shown += 1
			if shown >= 3:
				return


# 付いた強化を、頭の上に大きく出す（敵だけ。「▲ 筋力 ＋3」）
func _pop_gains() -> void:
	if not (combatant is Enemy) or not seen_once:
		return
	var fx:= _battle_fx()
	if fx == null:
		return
	var rect:= body.get_global_rect()
	var row:= 0
	for id in combatant.statuses:
		var gain: int = int(combatant.statuses[id]) - int(last_statuses.get(id, 0))
		if gain <= 0 or is_bad(id):
			continue
		fx.float_text(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.72 + 30.0 * row), L.t("cv.gain", { "status": Status.display_name(id), "n": gain }), GOOD_EDGE, 24, true)
		row += 1


var seen_once:= false


func _refresh_aura(dead: bool) -> void:
	if not (combatant is Merc):
		return
	var wanted: bool = Effects.card_fx_on() and not dead and (combatant.get_status("hide") > 0 or combatant.get_status("berserk") > 0 or combatant.get_status("concentration") > 0)
	if fx_aura == null:
		if not wanted:
			return
		fx_aura = FX_AURA.new()
		body.add_child(fx_aura)
	fx_aura.update_from(combatant, body, dead)


func _make_lasting_chip(card: CardData) -> PanelContainer:
	var tier: int = (combatant as Merc).tier if combatant is Merc else 0

	var said:= Array(card.get_description(0, Callable(), tier).split("\n")).filter(func(line): return line != L.t("remake.rule.lasting"))
	# カーソルでも効果の文を全部出す（短くしない）
	var text:= UI.FULL_TIP + "%s\n%s" % [L.t("remake.lasting_chip", { "card": card.shown_name() }), "\n".join(PackedStringArray(said))]

	var stat: Dictionary = lasting_stats.get(card, {})
	if int(stat.get("times", 0)) > 0:
		var parts: PackedStringArray = []
		for kind in stat.get("kinds", {}):
			parts.append(L.t("r379.total." + str(kind), { "n": int(stat["kinds"][kind]) }))
		text += "\n" + L.t("r379.worked", { "n": int(stat["times"]) }) + ("" if parts.is_empty() else L.t("battle.sep.comma") + L.t("battle.sep.comma").join(parts))
	var chip:= _make_number_tag("lasting", card.shown_name(), text, LASTING_COLOR)
	chip.name = "LastingMark"

	chip.set_meta("lasting_card", card)

	chip.set_meta("detail", { "kind": "card", "card": card, "tier": tier })
	return chip


func _make_number_tag(id: String, title: String, text: String, background: Color, icon_size: int = 0, font_size: int = 0) -> PanelContainer:
	var tag:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = background
	style.set_corner_radius_all(6)
	style.content_margin_left = 4
	style.content_margin_right = 5
	style.content_margin_top = 0
	style.content_margin_bottom = 0
	tag.add_theme_stylebox_override("panel", style)

	tag.mouse_filter = Control.MOUSE_FILTER_PASS

	tag.set_meta("detail", { "kind": "info", "title": title, "text": text, "icon": id })
	tag.add_child(Icons.number(id, title, "", text, icon_size if icon_size > 0 else _font(18, 15), font_size if font_size > 0 else _font(14, 12)))
	return tag



const INTENT_MARK_LIMIT:= 3





func _fill_intent(parts: Array) -> void:
	last_intent_parts = parts.duplicate()
	intent_act_groups = {}
	for child in intent_box.get_children():
		intent_box.remove_child(child)
		child.queue_free()
	var words: PackedStringArray = []
	var word_tips: PackedStringArray = []
	var room: float = my_width() - 14.0
	var used:= 0.0
	var marks:= 0
	var icons_shown:= 0
	var hidden_titles: PackedStringArray = []
	var hidden_parts: Array = []
	for part in parts:
		if part.has("label"):

			if part.get("inline", false):
				if not hidden_titles.is_empty():
					continue
				var mark:= UI.make_label(String(part["label"]).trim_suffix(":"), _font(13, 11))
				mark.add_theme_color_override("font_color", INTENT_COLOR)
				mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				mark.mouse_filter = Control.MOUSE_FILTER_IGNORE

				used += UI.body_font().get_string_size(mark.text, HORIZONTAL_ALIGNMENT_LEFT, -1, mark.get_theme_font_size("font_size")).x + 6.0
				intent_box.add_child(mark)
				continue
			words.append(part["label"])
			if part.has("tip"):
				word_tips.append(part["tip"])
			continue

		if part.has("master"):
			var framed:= _master_intent_chip(part, room - used)
			used += maxf(framed.get_combined_minimum_size().x, room * 0.5) + 6.0
			intent_box.add_child(framed)
			continue

		# 相手が札を何枚も使うとき（act）は、どの数字も同じ大きさで並べる（それぞれに矢印が出る）
		var acted: bool = part.has("act")
		var small: bool = acted or intent_box.get_child_count() > 0
		var group:= Icons.number(part["icon"], part["title"], part["value"], part["text"], _font(17, 14) if small else _font(24, 19),
			_font(14, 12) if small else _font(16, 13), INTENT_COLOR)
		group.get_child(1).visible = part["value"] != ""
		_add_was(group, part, _font(14, 12) if small else _font(16, 13))
		if part.get("up", false):
			_add_up(group, _font(12, 11) if small else _font(15, 12))
		if part.get("windup", false):
			group.name = "IntentWindup"


		var value_label:= group.get_child(1) as Label
		var value_font: int = value_label.get_theme_font_size("font_size")
		var icon_px:= [float(UI.px(_font(24, 19) if not small else _font(17, 14)))]
		var measure:= func(at: int) -> float:
			return icon_px[0] + 3.0 + (UI.body_font().get_string_size(String(part["value"]), HORIZONTAL_ALIGNMENT_LEFT, -1, at).x if value_label.visible else 0.0)
		if intent_box.get_child_count() == 0 and measure.call(value_font) > room:
			while value_font > UI.FONT_MIN and measure.call(value_font) > room:
				value_font -= 1
			value_label.add_theme_font_size_override("font_size", value_font)


			if measure.call(value_font) > room and not small:
				icon_px[0] = float(UI.px(_font(17, 14)))
				(group.get_child(0) as Control).custom_minimum_size = Vector2(icon_px[0], icon_px[0])

			# 溜め（何ダメージで崩れるか）は、狭くても消さない
			if measure.call(value_font) > room and part["value"] != "" and not String(part["value"]).is_valid_int() and not part.get("windup", false):
				value_label.visible = false

		var width: float = measure.call(value_label.get_theme_font_size("font_size")) + 6.0


		if not acted and intent_box.get_child_count() > 0 and (icons_shown > 0 or not hidden_titles.is_empty()) and (not hidden_titles.is_empty() or used + width > room - 18.0 or (small and marks >= INTENT_MARK_LIMIT)):
			hidden_titles.append(String(part["title"]))
			hidden_parts.append(part)
			group.free()
			continue
		icons_shown += 1
		used += width
		if small and not acted:
			marks += 1

		if part.get("before", "") != "":
			var before:= Icons.chip(part["before"], part["title"], "", _font(18, 15))
			before.mouse_filter = Control.MOUSE_FILTER_IGNORE
			group.add_child(before)
			group.move_child(before, 0)

		for term in Glossary.find(String(part.get("title", ""))):
			Glossary.link(group, term, true)
			break
		intent_box.add_child(group)
		var act_of: int = int(part["act"]) if acted else -1
		group.mouse_entered.connect(func(): intent_hovered.emit(self, act_of, group))
		group.mouse_exited.connect(func(): intent_unhovered.emit())
		if acted and not intent_act_groups.has(int(part["act"])):
			intent_act_groups[int(part["act"])] = group

	# 賭け試合・友人戦：入りきらない効果は「＋N」ではなく、その効果（状態異常など）の小さな印で出す
	if stacked and not hidden_parts.is_empty():
		for part in hidden_parts:
			if String(part.get("icon", "")) == "":
				continue
			var mark: Control
			# 毒などの数値がある効果は、印の横にその数も出す
			if String(part.get("value", "")) != "":
				mark = Icons.number(String(part["icon"]), String(part["title"]), String(part["value"]), String(part.get("text", "")), _font(16, 13), _font(14, 12), INTENT_COLOR)
				mark.name = "IntentStatusNum"
				_add_was(mark, part, _font(12, 11))
			else:
				mark = Icons.chip(String(part["icon"]), String(part["title"]), String(part.get("text", "")), _font(16, 13))
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			intent_box.add_child(mark)
		hidden_titles.clear()
	var more_text:= L.t("cv.more", { "size": hidden_titles.size() })
	if not hidden_titles.is_empty() and used + UI.body_font().get_string_size(more_text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(_font(14, 12))).x + 4.0 > room:
		word_tips.append(L.t("cv.more_tip") + L.t("battle.sep.comma").join(hidden_titles))
		hidden_titles.clear()
	if not hidden_titles.is_empty():
		var more:= UI.make_label(more_text, _font(14, 12))
		more.name = "IntentMore"
		more.add_theme_color_override("font_color", INTENT_COLOR)
		more.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		more.mouse_filter = Control.MOUSE_FILTER_PASS
		more.tooltip_text = L.t("cv.more_tip") + L.t("battle.sep.comma").join(hidden_titles)
		intent_box.add_child(more)

	var shown:= ""
	for word in words:
		if word.contains("→"):
			shown = word
			break
	if shown == "" and not words.is_empty():
		shown = words[0]
	intent_label.text = shown
	# 賭け試合・友人戦は、札の名札（①〇〇）が同じことを出すので、この行は出さない
	intent_label.visible = shown != "" and not stacked
	var tip_lines: PackedStringArray = words.duplicate()
	tip_lines.append_array(word_tips)
	intent_label.tooltip_text = "\n".join(tip_lines) if tip_lines.size() > 1 or (not tip_lines.is_empty() and tip_lines[0] != shown) else ""



func _master_intent_chip(part: Dictionary, room: float) -> PanelContainer:
	var panel:= PanelContainer.new()
	panel.name = "IntentMaster"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.24, 0.17, 0.04, 0.88)
	style.border_color = MasterFoes.GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	style.content_margin_left = 4
	style.content_margin_right = 4
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.tooltip_text = "%s\n%s" % [part["title"], part["text"]]
	panel.set_meta("detail", { "kind": "info", "title": part["title"], "text": part["text"], "icon": part["icon"] })
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	var value:= String(part["value"])
	var tech:= String(part["master"])

	var number_font:= _font(18, 14)
	var name_room: float = room - 14.0 - _font(20, 16) - (number_font * 0.62 * value.length() if value != "" else 0.0)
	var name_font:= clampi(int(name_room / maxi(tech.length(), 1)), 11, _font(15, 13))
	var name_label:= UI.make_label(tech, name_font)
	name_label.name = "MasterTechName"
	name_label.add_theme_color_override("font_color", MasterFoes.GOLD)
	name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(name_label)
	var group:= Icons.number(part["icon"], part["title"], value, part["text"], _font(20, 16), number_font, INTENT_COLOR)
	group.get_child(1).visible = value != ""
	group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(group)
	return panel




func loot_rate_line() -> String:
	return "\n" + L.t("cv.loot_rate", { "rate": Run.loot_rate() })


func body_tip(parts: Array) -> String:
	var lines: PackedStringArray = [combatant.display_name, L.t("cv.body.hp", { "hp": combatant.hp, "max_hp": combatant.max_hp })]
	var acts: PackedStringArray = []
	var aim:= ""
	for part in parts:
		if part.has("label"):
			if aim == "" and String(part["label"]).contains("→"):
				aim = String(part["label"])
			continue
		if acts.size() >= 2:
			continue
		var bit:= String(part.get("title", ""))

		if String(part.get("value", "")) != "" and not bit.contains(String(part["value"])):
			bit += " " + String(part["value"])
		if bit.strip_edges() != "":
			acts.append(bit)
	if not acts.is_empty():
		var shown:= L.t("battle.sep.comma").join(acts)
		if aim != "":
			shown += " " + aim
		lines.append(L.t("cv.body.intent", { "intent": shown }))
	lines.append(L.t("cv.body.more"))
	return "\n".join(lines)





func _begin_motion() -> Tween:
	if motion_tween != null and motion_tween.is_valid():
		motion_tween.kill()
		body.position = rest_position
	rest_position = body.position
	motion_tween = create_tween()
	return motion_tween



func lunge(direction: float, distance: float, hold: float) -> void:
	if not Effects.enabled:
		return
	var tween:= _begin_motion()
	tween.tween_property(body, "position:x", rest_position.x + direction * distance, Effects.t(0.07)).set_ease(Tween.EASE_OUT)
	tween.tween_interval(hold)
	tween.tween_property(body, "position:x", rest_position.x, Effects.t(0.14))



func recoil(direction: float, distance: float) -> void:
	if not Effects.enabled or combatant.is_dead():
		return
	var tween:= _begin_motion()
	for step in [1.0, -0.45, 0.25, 0.0]:
		tween.tween_property(body, "position:x", rest_position.x + direction * distance * step, Effects.t(0.05))



func slide_from(offset: float) -> void:
	if not Effects.enabled:
		return
	var tween:= _begin_motion()
	body.position.x = rest_position.x + offset
	tween.tween_property(body, "position:x", rest_position.x, Effects.t(0.2)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)



func _fall() -> void:
	var seconds:= Effects.t(0.9 if combatant is Merc or (combatant is Enemy and combatant.is_leader) else 0.45)
	body.pivot_offset = Vector2(body.size.x / 2, body.size.y)
	modulate.a = 1.0
	var tween:= create_tween()
	tween.tween_property(body, "rotation", -0.5 if combatant is Merc else 0.5, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(self, "modulate:a", 0.3, seconds)



func flee() -> void:
	if not Effects.enabled or combatant.is_dead():
		return
	var tween:= _begin_motion()
	tween.tween_property(body, "position:x", rest_position.x + 160.0, Effects.t(0.6)).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "modulate:a", 0.0, Effects.t(0.6))



func _bounce_statuses() -> void:
	status_box.pivot_offset = status_box.size / 2
	status_box.scale = Vector2(1.3, 1.3)
	create_tween().tween_property(status_box, "scale", Vector2.ONE, Effects.t(0.2))



func _flash() -> void:
	body.modulate = Color(3.0, 3.0, 3.0)
	create_tween().tween_property(body, "modulate", Color.WHITE, 0.25)



func clear_marks() -> void:
	targetable = false
	hovered = false
	highlighted = false
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	_update_frame()


func _set_hovered(value: bool) -> void:
	hovered = value
	_update_frame()


# ---------------------------------------------------------------- 見せる物を絞る（遠征の戦闘）
# 名前・★・予測の内訳は、カーソルを乗せた時に出す。見落とすと困る精鋭・大将は、名前を出したまま絵を縁どる
const AIM_DIM:= Color(0.42, 0.42, 0.48)
const RIM_ELITE:= Color(1.0, 0.78, 0.25)
const RIM_LEADER:= Color(0.95, 0.25, 0.2)
const HP_LOSS_COLOR:= Color(0.96, 0.62, 0.22)
const ARMOR_LOSS_COLOR:= Color(0.80, 0.92, 1.0)
const RIM_SHADER:= "shader_type canvas_item;
uniform vec4 rim : source_color = vec4(1.0);
uniform float width = 7.0;
void fragment() {
	float near = 0.0;
	for (int i = 0; i < 16; i++) {
		float a = 6.2831853 * float(i) / 16.0;
		near = max(near, texture(TEXTURE, UV + vec2(cos(a), sin(a)) * TEXTURE_PIXEL_SIZE * width).a);
	}
	vec4 c = COLOR;
	COLOR = vec4(mix(rim.rgb, c.rgb, c.a), max(c.a, near * rim.a));
}"

# 今ねらっている物が、この相手に届かない
var out_of_reach:= false
var aim_marks: Control


func sparse() -> bool:
	return stacked and not Settings.touch_mode() and not Run.contract.has("bet2")


func notable() -> bool:
	return combatant is Enemy and (combatant.is_leader or not combatant.crowns.is_empty() or combatant.hostage or not combatant.revenant.is_empty())


func _refresh_names() -> void:
	var row: Control = art_zone.get_parent().get_node_or_null("StackName")
	if row == null:
		return
	var shown: bool = hovered or not sparse()
	if combatant is Enemy:
		row.modulate.a = 1.0 if shown or notable() else 0.0
		return
	for stars in row.find_children("StackStars*", "", true, false):
		stars.modulate.a = 1.0 if shown else 0.0


# 精鋭は金、大将は赤で、絵の輪郭をふちどる
func _add_rim() -> void:
	if not (combatant is Enemy) or body.material != null or crowd != null or _is_serpent() or _is_dragon_part():
		return
	if not combatant.is_leader and combatant.crowns.is_empty():
		return
	var shader:= Shader.new()
	shader.code = RIM_SHADER
	var paint:= ShaderMaterial.new()
	paint.shader = shader
	paint.set_shader_parameter("rim", RIM_LEADER if combatant.is_leader else RIM_ELITE)
	body.material = paint


# 減る見込みの体力（橙）と装甲（淡い氷色）を、それぞれのバーの上に見せる
func set_loss(hp: int, armor: int) -> void:
	_mark_loss(hp_bar, hp, combatant.hp, combatant.max_hp)
	_mark_loss(armor_bar, armor, combatant.armor, armor_top_seen)


func _mark_loss(bar: ProgressBar, amount: int, now: int, top: int) -> void:
	if bar == null:
		return
	var mark: ColorRect = bar.get_node_or_null("Loss")
	if mark == null:
		mark = ColorRect.new()
		mark.name = "Loss"
		mark.color = ARMOR_LOSS_COLOR if bar == armor_bar else HP_LOSS_COLOR
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(mark)
		bar.move_child(mark, 0)
	var lost: int = clampi(amount, 0, maxi(now, 0))
	mark.visible = lost > 0 and not combatant.is_dead()
	var whole: float = maxf(top, 1)
	mark.anchor_left = (now - lost) / whole
	mark.anchor_right = now / whole
	mark.anchor_top = 0.0
	mark.anchor_bottom = 1.0
	mark.offset_left = 2.0 if lost == now else 0.0
	mark.offset_right = -2.0 if now >= top else 0.0
	mark.offset_top = 2.0
	mark.offset_bottom = -2.0


# ねらう時：届く相手の四隅に細い印、乗せた相手は太いかぎかっこ
func _draw_aim() -> void:
	if not targetable:
		return
	var long: float = 26.0 if hovered else 14.0
	var thick: float = 5.0 if hovered else 2.5
	var color:= Color(TARGET_COLOR, 1.0 if hovered else 0.6)
	var area:= Rect2(Vector2.ZERO, aim_marks.size).grow(-thick / 2.0)
	for corner in [[area.position, Vector2(1, 1)], [Vector2(area.end.x, area.position.y), Vector2(-1, 1)], [area.end, Vector2(-1, -1)], [Vector2(area.position.x, area.end.y), Vector2(1, -1)]]:
		var at: Vector2 = corner[0]
		var to: Vector2 = corner[1]
		aim_marks.draw_polyline(PackedVector2Array([at + Vector2(to.x * long, 0), at, at + Vector2(0, to.y * long)]), color, thick, true)


func _update_frame() -> void:
	if stacked:
		if aim_marks == null:
			aim_marks = Control.new()
			aim_marks.name = "AimMarks"
			aim_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
			aim_marks.z_index = 3
			aim_marks.draw.connect(_draw_aim)
			aim_marks.resized.connect(aim_marks.queue_redraw)
			add_child(aim_marks)
		aim_marks.queue_redraw()
		_refresh_names()
		(art_zone.get_parent() as Control).modulate = AIM_DIM if out_of_reach and not combatant.is_dead() else Color.WHITE
		frame_style.set_border_width_all(2)
		var lit: bool = highlighted and not targetable
		frame_style.border_color = HIGHLIGHT_COLOR if lit else Color.TRANSPARENT
		frame_style.bg_color = Color(HIGHLIGHT_COLOR, 0.12) if lit else (Color(TARGET_COLOR, 0.1) if targetable and hovered else Color.TRANSPARENT)
		return
	# 狙える相手は、太い黄色の枠と薄い黄色の地で目立たせる（カーソルを乗せた相手はさらに濃く）
	frame_style.set_border_width_all(5 if targetable and hovered else (4 if targetable else 2))
	if targetable and hovered:
		frame_style.border_color = TARGET_COLOR
		frame_style.bg_color = Color(TARGET_COLOR, 0.26)
	elif targetable:
		frame_style.border_color = Color(TARGET_COLOR, 0.95)
		frame_style.bg_color = Color(TARGET_COLOR, 0.10)
	elif highlighted:
		frame_style.border_color = HIGHLIGHT_COLOR
		frame_style.bg_color = Color(HIGHLIGHT_COLOR, 0.12)
	else:
		frame_style.border_color = Color.TRANSPARENT
		frame_style.bg_color = Color.TRANSPARENT


func _gui_input(event: InputEvent) -> void:
	if stacked and combatant is Merc:
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var press:= event as InputEventMouseButton
			if press.pressed:
				drag_press = press.global_position
				dragging = false
			else:
				var was:= dragging
				drag_press = Vector2(-1, -1)
				dragging = false
				if was:
					drag_ended.emit(self, press.global_position)
					accept_event()
					return
		elif event is InputEventMouseMotion and drag_press.x >= 0.0:
			var at: Vector2 = (event as InputEventMouseMotion).global_position
			if not dragging and at.distance_to(drag_press) > DRAG_SLOP:
				dragging = true
				drag_started.emit(self, drag_press)
			if dragging:
				drag_moved.emit(self, at)
				accept_event()
				return
	if not targetable:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)


# 筋力で攻撃が上がっているとき：数字を赤くし、後ろに▲を付ける
const UP_COLOR:= Color(1.0, 0.45, 0.3)


func _add_up(group: Control, font_size: int) -> void:
	(group.get_child(group.get_child_count() - 1) as Label).add_theme_color_override("font_color", UP_COLOR)
	var up:= Label.new()
	up.name = "IntentUp"
	up.text = "▲"
	up.add_theme_font_size_override("font_size", UI.fs(font_size))
	up.add_theme_color_override("font_color", UP_COLOR)
	up.mouse_filter = Control.MOUSE_FILTER_IGNORE
	group.add_child(up)


# 予告の数字が、狙われた傭兵の守りで下がっているとき：もとの数字を小さく、打ち消し線を引いて数字の前に出す
func _add_was(group: Control, part: Dictionary, font_size: int) -> void:
	if not part.has("was") or group.get_child_count() < 2:
		return
	var was:= Label.new()
	was.name = "IntentWas"
	was.text = String(part["was"])
	was.add_theme_font_size_override("font_size", UI.fs(font_size))
	was.add_theme_color_override("font_color", Color(INTENT_COLOR, 0.6))
	was.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	was.add_theme_constant_override("outline_size", 3)
	was.mouse_filter = Control.MOUSE_FILTER_IGNORE
	was.draw.connect(func():
		var y:= was.size.y * 0.52
		was.draw_line(Vector2(0, y), Vector2(was.size.x, y), Color(1.0, 0.85, 0.8, 0.95), 2.0))
	group.add_child(was)
	group.move_child(was, 1)
