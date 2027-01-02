extends Control







const Battle:= preload("res://scripts/battle.gd")
const QuestMapPeek:= preload("res://scripts/quest_map_peek.gd")

const SoulMenu:= preload("res://scripts/soul_menu.gd")

const MercPick:= preload("res://scripts/merc_pick.gd")
const RECRUIT_COUNT:= 3


const INFO_CARD_RATIO:= 0.32
const INFO_ZOOM:= 1.3


const CHOICE_GAP:= 14.0
const CHOICE_WIDTHS:= { "path": 380.0, "card": 250.0, "technique": 260.0, "perk": 300.0 }
const FIT_CARD_RATIO:= 0.42

const FIT_SLOTS_HEIGHT:= 30.0

const PROMOTION_CARD_RATIO:= 0.8
const GEAR_ICON:= "res://images/ui/gear.png"
const MERCHANT_ICON:= "res://images/ui/merchant.png"
const PANEL_WIDTH:= 240

const TIGHT_PANEL_WIDTH:= 236
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const GOLD_COLOR:= Color(1.0, 0.85, 0.3)

const RAISE_CARD_RATIO:= 0.5
const EventScreen:= preload("res://scripts/event.gd")
const DetailPopup:= preload("res://scripts/detail_popup.gd")

const COST_COLOR:= Color(1.0, 0.5, 0.45)
const REWARD_COLOR:= Color(0.55, 0.9, 0.55)

const GROW_COLOR:= Color(0.5, 0.95, 0.5)
const TECHNIQUE_TEXT_COLOR:= Color(1.0, 0.65, 0.95)


var recruits: Array = []

var shop: Array = []

var selected_item:= -1

var selected_slot: Array = []

var hover_sound: AudioStreamPlayer

var narration: Control
var gold_label: HBoxContainer

var wage_after: HBoxContainer
var report_label: Label
var party_title: Label

var clue_label: Label

var wage_number: HBoxContainer

var repair_button: Button
var repair_note: RichTextLabel
var party_row: HBoxContainer
var recruit_row: HBoxContainer

var compare_row: HBoxContainer


const COMPARE_PICTURE:= 22

const COMPARE_PARTY_COLOR:= Color(0.45, 0.62, 0.9)
const COMPARE_RECRUIT_COLOR:= Color(0.5, 0.82, 0.55)
var info_label: Label

var rename_button: TextureButton
var rename_overlay: ColorRect

var info_side: VBoxContainer
var info_float: PanelContainer
var info_columns: Control


var info_grid: GridContainer
var info_right: VBoxContainer
var info_wanted:= false

var info_docked:= false

var second_row: Control

var top_row: HBoxContainer
var top_row_buttons: Array = []

var info_area: Control

var info_rows: VBoxContainer

var info_cards: HFlowContainer
var info_more: RichTextLabel

var info_gain: HFlowContainer

var selected_merc: Merc

var card_zoom: Control
var depart_hint: Label

var contract_row: HBoxContainer
var gear_button: Button

var merchant_button: Button

var store_overlay: ColorRect
var store_box: VBoxContainer


var store_top: VBoxContainer
var store_info: Label
var store_tab:= "buy"

var smith_picks: Array = []

var smith_family:= ""
var smith_reveal: Control

var store_bottom: HBoxContainer

var store_info_box: ScrollContainer
const STORE_INFO_HEIGHT:= 78.0
const STORE_INFO_SHORT:= 54.0

var store_reroll_box: HBoxContainer
var store_guide_slot: VBoxContainer

const PRUNE_CARD_RATIO:= 0.62

const SALE_COLOR:= Color(1.0, 0.62, 0.25)

var promotion_warned:= false

var promoting: Merc

var promotion_backup:= {}
var promotion_before:= {}


var depart_rich: RichTextLabel
var depart_shown:= ""

var choice_plan: Array = []
var choice_merc: Merc
var choice_log: Array = []
var hire_warned:= -1

var confirm_overlay: ColorRect
var confirm_yes:= Callable()

var confirm_no:= Callable()
var confirm_text:= ""

var merit_given: Merc

var fit_overlay: ColorRect
var fit_box: VBoxContainer

var fit_head: HBoxContainer
var fit_button: Button

var pack_button: Button
var fit_tab:= "fit"
var fit_selected:= -1
var fit_warned:= ""

var fit_list_scroll_pos:= 0

var store_scroll_tab:= ""

const FIT_LIST_ROWS:= 8
const FIT_LIST_ROWS_PICKING:= 5
const FIT_LIST_GAP:= 6
var dismiss_warned: Merc

var setup_pending:= false

var left_for_map:= false
var technique_overlay: ColorRect
var technique_box: VBoxContainer
var calamity_overlay: ColorRect
var calamity_heading: Label
var calamity_name_label: Label
var calamity_edict_label: Label

var calamity_count_row: HBoxContainer
var calamity_count_label: Label

var calamity_van_box: VBoxContainer
var calamity_mid_box: VBoxContainer
var calamity_final_box: VBoxContainer
var calamity_close_button: Button

var calamity_page:= ""
var calamity_columns: HBoxContainer
var calamity_next_button: Button

var provision_box: VBoxContainer
var gear_overlay: ColorRect
var gear_gold_label: Label
var gear_gold_chip: Control
var gear_party_box: VBoxContainer
var gear_stash_box: VBoxContainer
var gear_shop_box: VBoxContainer
var gear_info_label: Label



var vows_label: Label

var supply_row: HFlowContainer

var item_row: HBoxContainer

var pouch_row: HBoxContainer

const CALAMITY_COLUMN:= 390

const CALAMITY_SINGLE_COLUMN:= 820

const INFO_WIDTH:= 420
const BOTTOM_HEIGHT:= 80

var page:= "party"
var party_tab: Button
var recruit_tab: Button
var party_page: VBoxContainer
var recruit_page: VBoxContainer
var calamity_button: Button
var info_scroll: ScrollContainer

var more_mark: Label

const MORE_MARK_ROOM:= 30

const TOP_SLOT:= 48

var guide_slot: VBoxContainer

var top_header: TopHeader
var party_view: CampPartyView = null
var rest_header: TopHeader
var store_header: TopHeader


func _ready() -> void:
	Music.play(self, Music.for_camp(site_kind()))
	if Battle.party.is_empty():
		Battle.new_run()
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	if Run.camp_state.has("recruits"):

		recruits = Run.camp_state["recruits"] if Run.place == "site" else []
	else:
		_roll_offers()

	Relics.restore_at_camp(Battle.party)
	Relics.forge_all()
	for relic_id in Relics.owned():
		Records.note_old_relic(relic_id)

	if site_kind() != "" or not Run.first_camp:
		Repair.note_stay(Repair.full_here())

	if merchant_here():
		shop = WorldMap.current()["shop"]



	for id in Run.stash:
		Records.note_relic(id)
	for merc in Battle.party:
		for id in merc.gear():
			Records.note_relic(id)
	var first_visit:= not Run.edict_shown
	if first_visit:
		Run.edict_shown = true
		Run.provisions = Provisions.roll(Battle.party)


	var endless_rest_lines:= Endless.take_rest(Battle.party) if Endless.active() else PackedStringArray()
	var lent_back:= Quests.return_lent()
	if not lent_back.is_empty():
		Run.quest_note = "\n".join(lent_back) if Run.quest_note == "" else Run.quest_note + "\n" + "\n".join(lent_back)
	_build_ui()

	_build_rest_board()
	_build_gear_overlay()
	_build_fit_overlay()
	_build_technique_overlay()
	_build_calamity_overlay()
	_refresh()

	if edict_waiting():
		pass
	elif first_visit or not Run.provisions.is_empty():
		setup_pending = true
		_open_calamity(true)
	elif Run.first_camp and Battle.party.any(func(merc): return merc.needs_choice()):

		setup_pending = true

	_continue_choices()



	if Run.books.get("show_last", false):
		UI.when_free(self, func(): Ledger.show_last(self, hover_sound))
	if not endless_rest_lines.is_empty():
		UI.when_free(self, func(): show_endless_rest(endless_rest_lines))

	var endless_notes:= Endless.camp_notices() if Endless.active() else PackedStringArray()
	if not endless_notes.is_empty():
		var notes_icon:= "faction_empire" if Endless.empire_wave(Run.endless_wave) and endless_notes[0] == L.t("empire.notice") else "intent_attack"
		UI.when_free(self, func(): show_endless_rest(endless_notes, L.t("endless.notice.title"), notes_icon))

	if merchant_here() and WorldMap.current().get("tavern_first", false):
		WorldMap.current().erase("tavern_first")
		# 新しい画面では、町に着いたら必ず通り（町の画面）から。酒場はそこから入る
		if not Admin.new_ui():
			open_store.call_deferred("tavern")

	if Run.ransom_note != "":
		UI.when_free(self, func(): if Run.ransom_note != "": show_ransom_note())

	if Run.quest_note != "":
		UI.when_free(self, func(): if Run.quest_note != "": show_quest_note())
	if not Run.quest_prizes.is_empty():
		UI.when_free(self, func(): if not Run.quest_prizes.is_empty(): open_quest_prizes())

	if Run.loot_sales > 0:
		UI.when_free(self, func(): if Run.loot_sales > 0: open_loot_sale())
	# 野営で直せる量を、着いたときの装甲で決めておく（付け替えで増やせないように）
	if not Repair.full_here():
		Repair.pool_left()

	if not Run.raisable.is_empty() and not Run.first_camp:
		UI.when_free(self, func(): if not Run.raisable.is_empty(): _ask_raise())

	if DragonEgg.carrying() and Run.place == "site" and site_kind() in [WorldMap.TOWN, WorldMap.REST]:
		DragonEgg.heal_egg(DragonEgg.EGG_HP)

	if DragonEgg.hatch_due() and not Run.first_camp:
		UI.when_free(self, func(): if DragonEgg.hatch_due(): _egg_hatch())
	elif DragonEgg.scene_due():
		UI.when_free(self, func(): if DragonEgg.scene_due(): _ask_mother_scene())

	if Run.blade.get("pick", false):
		UI.when_free(self, func(): if Run.blade.get("pick", false): _ask_blade_owner())
	elif CursedBlade.fate_due() and not first_visit and not Run.first_camp:
		UI.when_free(self, func(): if CursedBlade.fate_due(): _ask_blade_fate())

	if not Run.cargo_waiting.is_empty():
		UI.when_free(self, func(): if not Run.cargo_waiting.is_empty(): open_cargo_choice())

	if Daily.hire_offer() != null:
		UI.when_free(self, _ask_daily_hire)

	if Run.provisions.is_empty():
		if not Run.writ_offers.is_empty():
			UI.when_free(self, _ask_writ_hire)

		if not Run.crown_offers.is_empty():
			UI.when_free(self, _ask_stolen_crown)

	if not Run.rare_offers.is_empty():
		UI.when_free(self, _ask_boss_rare)
	if not Run.chest_gear_offers.is_empty() or not Run.chest_supply_offers.is_empty():
		UI.when_free(self, _ask_war_chest)


	if first_visit and not Run.quick:
		narration = Narration.show(self, Narration.origin_lines(Run.origin), Callable(), false, "", FrontierMap.for_narration(-1, -1))
	if Run.narrate_act >= 0:
		var entered: int = Run.narrate_act
		Run.narrate_act = -1
		narration = Narration.show(self, Narration.act_lines(entered, Narration.last_fallen_in(entered - 1)), Callable(), false, "", FrontierMap.for_narration(entered - 1, entered))

	if Endless.active():
		var story:= Endless.take_story()
		if not story.is_empty():
			narration = Narration.show(self, story)

	if site_kind() == "" and not first_visit and not Run.camp_state.has(MUTTER_KEY):
		Run.camp_state[MUTTER_KEY] = true

		var talks:= NotableScenes.take_talks(Battle.party) if not is_instance_valid(narration) else []
		if not talks.is_empty():
			_camp_talks.call_deferred(talks)
		else:
			_camp_mutter.call_deferred()
	# 倒れた傭兵の弟子が来ている町：着いたらすぐ、弟子が話しかけてくる
	if Market.in_town():
		_heir_greet.call_deferred()
	# 記録が残らない開き方なら、引き継ぎコードをコピーする案内（1遠征に1回まで）
	StorageCheck.at_camp.call_deferred(self)



const MUTTER_KEY:= "mutter"


func _camp_mutter() -> void:
	Chatter.camp_mutter(self, find_child("BottomBar", true, false) as Control, Battle.party)



func _camp_talks(talks: Array) -> void:
	NotableScenes.show_talks(self, talks, Battle.party)






func give_merit(merc: Merc) -> void:
	if not Run.give_merit(merc):
		return
	Sfx.play("merit")

	merit_given = merc
	Guide.did(self, "merit")
	_refresh()
	merit_given = null




const MERIT_GLOW_COLOR:= Color(1.0, 0.82, 0.3)


func _add_merit_glow(button: Control) -> void:
	var glow:= Panel.new()
	glow.name = "MeritGlow"
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in [SIDE_LEFT, SIDE_TOP]:
		glow.set_offset(side, -3)
	for side in [SIDE_RIGHT, SIDE_BOTTOM]:
		glow.set_offset(side, 3)
	var style:= StyleBoxFlat.new()
	style.draw_center = false
	style.border_color = MERIT_GLOW_COLOR
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	glow.add_theme_stylebox_override("panel", style)
	button.add_child(glow)
	if CardView.motion_on():
		var tween:= glow.create_tween().set_loops()
		tween.tween_property(glow, "modulate:a", 0.35, 0.9).set_trans(Tween.TRANS_SINE)
		tween.tween_property(glow, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE)









func site_kind() -> String:
	return WorldMap.current().get("kind", "") if Run.place == "site" else ""



func scenery_id() -> String:
	match site_kind():
		WorldMap.TOWN:
			return Scenery.for_screen("town")
		WorldMap.REST:
			return Scenery.for_screen("rest")
	return Scenery.for_screen("camp")




func can_use_rest() -> bool:
	return site_kind() == WorldMap.REST and RestSite.left(WorldMap.current()) > 0



func can_pick_rest(id: String) -> bool:

	return can_use_rest() and not (id == RestSite.REST and Daily.rule("blood_pay")) and id not in RestSite.done(WorldMap.current()) and id != RestSite.hidden(WorldMap.current())



func _mark_rest(id: String) -> void:
	RestSite.mark(WorldMap.current(), id)
	Guide.did(self, "rest")



func rest_percent() -> int:
	return WorldMap.rest_heal_percent()



func train_merit(merc: Merc = null) -> int:

	return WorldMap.TRAIN_MERIT + Supplies.stat("train_merit")





func reroll_cost() -> int:
	if Run.camp_state.get("free_rerolls", 0) > 0:
		return 0
	var price: int = Run.REROLL_COST + Run.REROLL_STEP * int(Run.camp_state.get("rerolls", 0))
	return (price * (100 - mini(Supplies.stat("reroll_discount"), 100)) + 99) / 100




func credit_note(price: int, base: int, narrow: bool = false) -> String:
	var note:= ""
	if price > base:

		note += L.t("camp.credit_note.base_narrow", { "base": base }) if narrow else L.t("camp.credit_note.base", { "base": base, "extra": price - base })
	if Run.gold >= 0 and Run.borrows(price) and Run.can_afford(price):
		note += L.t("camp.credit_note.debt")
	return note



func _tint_credit(button: Button, price: int, base: int) -> void:
	if price > base:
		button.tooltip_text = L.t("camp.credit_tip", { "percent": Run.CREDIT_PERCENT, "base": base, "price": price })
	if price > base and not button.disabled:
		button.add_theme_color_override("font_color", COST_COLOR)
		button.add_theme_color_override("font_hover_color", COST_COLOR)



func rest() -> void:
	if not can_pick_rest(RestSite.REST) or Vows.active("no_rest"):
		return
	_mark_rest(RestSite.REST)
	for merc in Battle.party:
		Run.heal_percent(merc, rest_percent())
		# デイリー「深酒」：全部戻る代わりに、最大HP が減る（1 より下がらない）
		if Daily.rule("deep_drink") and not merc.undead:
			merc.add_max_hp(-mini(Daily.num("deep_drink_loss", 5), merc.max_hp - 1))
	Run.report = L.t("camp.report.rest", { "percent": rest_percent() })
	rest_note = Run.report
	close_rest_pick(false)
	Sfx.play("rest")
	_refresh()



func open_rest_choice() -> void:
	if not can_pick_rest(RestSite.REST) or Vows.active("no_rest"):
		return
	var box:= _open_rest_pick_panel(L.t("camp.rest_choice.title"), L.t("camp.rest_choice.note"), true)
	var row:= HBoxContainer.new()
	row.name = "RestChoice"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var width: int = (REST_PICK_WIDTH - 16) / 2 - 40
	var none: String = "" if Battle.party.any(func(merc): return RestSite.one_block(merc) == "") else L.t("camp.rest_choice.none")
	var choices:= [
		["all", L.t("camp.rest_choice.all"), L.t("camp.rest_choice.all_text", { "percent": rest_percent() }), rest, ""],
		["one", L.t("camp.rest_choice.one"), none if none != "" else L.t("camp.rest_choice.one_text", { "one": RestSite.one_percent() }), open_rest_pick.bind(RestSite.REST), none],
	]
	for choice in choices:
		var icon:= TextureRect.new()
		icon.texture = Icons.texture(RestSite.ICONS[RestSite.REST])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(56, 56)
		var tile:= _make_rest_option(icon, choice[1], choice[2], Color(0.55, 0.85, 0.55), choice[3], width, choice[4])
		tile.name = "RestChoice_" + String(choice[0])

		tile.mouse_entered.connect(_show_rest_hp_gain.bind(String(choice[0])))
		row.add_child(tile)
	_add_rest_pick_buttons(box)
	_show_rest_hp_gain("all")



func rest_one(merc: Merc) -> void:
	if not can_pick_rest(RestSite.REST) or Vows.active("no_rest") or RestSite.one_block(merc) != "":
		return
	_mark_rest(RestSite.REST)
	var before:= merc.hp
	Run.heal_percent(merc, RestSite.one_percent())
	Run.report = L.t("camp.report.rest_one", { "name": MercTypes.shown_name(merc.display_name), "gain": merc.hp - before })
	rest_note = Run.report
	close_rest_pick(false)
	Sfx.play("rest")
	_refresh()



func _bone_target() -> Merc:
	return RestSite.bone_target()



func mend_bones() -> void:
	var target:= _bone_target()
	if not can_pick_rest(RestSite.BONES) or target == null:
		return
	_mark_rest(RestSite.BONES)
	target.hp = mini(target.hp + (target.max_hp + 1) / 2, target.max_hp)
	Run.report = L.t("camp.report.bones", { "name": MercTypes.shown_name(target.display_name) })
	rest_note = Run.report
	_refresh()



func _make_egg_button() -> Button:
	var button:= UI.make_button(L.t("egg.button.egg") if DragonEgg.carrying() else L.t("egg.button.dragon"), hover_sound)
	button.name = "EggButton"
	button.add_theme_font_size_override("font_size", UI.fs(13))
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.tooltip_text = L.t("egg.button.tip")
	button.pressed.connect(_open_egg)
	return button



func _egg_stay() -> String:
	return "%d:%s:%d" % [Run.act, str(Run.map_pos), Battle.stage]



func _egg_box(node_name: String, title: String, picture_path: String, tint: Color = Color.WHITE, picture_size: Vector2 = Vector2(96, 112)) -> VBoxContainer:
	close_confirm()
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = node_name
	confirm_overlay.color = Color(0, 0, 0, 0.75)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.11, 0.09)
	style.border_color = DragonEgg.EGG_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	panel.add_child(row)
	if picture_path != "" and ResourceLoader.exists(picture_path):
		var picture:= TextureRect.new()
		picture.texture = load(picture_path)
		picture.self_modulate = tint
		picture.custom_minimum_size = picture_size
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(picture)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size.x = 560
	row.add_child(box)
	var title_label:= UI.make_label(title, 24)
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.custom_minimum_size.x = 560
	box.add_child(title_label)
	return box


func _egg_line(box: VBoxContainer, text: String, size: int = 16, color: Color = Color(0.92, 0.9, 0.85)) -> Label:
	var label:= UI.make_label(text, size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 560
	label.add_theme_color_override("font_color", color)
	box.add_child(label)
	return label



func _open_egg() -> void:
	if DragonEgg.carrying():
		_open_egg_panel()
	elif DragonEgg.dragon() != null:
		_open_dragon_panel()


func _open_egg_panel() -> void:
	var lean:= DragonEgg.leaning_text()
	var tint: Color = Color.WHITE.lerp(DragonEgg.KIND_COLORS[DragonEgg.leaning()], 0.45) if lean != "" else Color.WHITE

	var box:= _egg_box("EggPanel", L.t("egg.panel.title"), DragonEgg.egg_image(), tint)
	_egg_line(box, L.t("egg.panel.warmth", { "n": DragonEgg.warmth(), "max": DragonEgg.FULL_WARMTH }))

	_egg_line(box, L.t("egg.panel.hp", { "n": DragonEgg.egg_hp(), "max": DragonEgg.EGG_HP, "heal": DragonEgg.WARM_HEAL }), 16,
		Color(1.0, 0.6, 0.5) if DragonEgg.egg_hp() < DragonEgg.EGG_HP else Color(0.92, 0.9, 0.85))
	if lean != "":
		_egg_line(box, lean, 16, tint)
	_egg_line(box, L.t("egg.panel.note_quick" if Run.quick else "egg.panel.note", { "n": DragonEgg.kind_need() }), 13, Color(0.75, 0.72, 0.66))
	var stay:= _egg_stay()
	var warm_button:= _make_action(L.t("egg.panel.warm", { "n": DragonEgg.CAMP_WARMTH, "heal": DragonEgg.WARM_HEAL }), func():
		DragonEgg.warm(stay)
		_open_egg_panel(), DragonEgg.can_warm(stay))
	warm_button.name = "EggWarm"
	box.add_child(warm_button)
	if merchant_here():
		var stone:= _make_action(L.t("egg.panel.stone", { "gold": DragonEgg.STONE_PRICE, "n": DragonEgg.STONE_WARMTH }), func():
			DragonEgg.buy_stone()
			_refresh()
			_open_egg_panel(), Run.gold >= DragonEgg.STONE_PRICE)
		stone.name = "EggStone"
		box.add_child(stone)
	box.add_child(_make_action(L.t("egg.panel.close"), func():
		close_confirm()
		_refresh(), true))




var dragon_pick:= ""
var dragon_filter:= "all"

var dragon_fed:= {}
const DRAGON_FILTERS:= ["all", "meat", "poison", "steel", "fire"]
const DRAGON_TILE:= Vector2(92, 104)
const DRAGON_DETAIL_WIDTH:= 380


func _open_dragon_panel() -> void:
	var young:= DragonEgg.dragon()
	if young == null:
		return
	close_confirm()
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = "DragonPanel"
	confirm_overlay.color = Color(0, 0, 0, 0.75)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)

	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	confirm_overlay.add_child(margin)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.11, 0.09)
	style.border_color = DragonEgg.EGG_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	margin.add_child(panel)
	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	panel.add_child(root)
	var kind:= String(Run.egg.get("kind", "fire"))
	var kind_color: Color = DragonEgg.KIND_COLORS.get(kind, Color.WHITE)
	var tiles:= DragonEgg.shelf(merchant_here())
	var shown: Array = tiles.filter(func(tile): return dragon_filter == "all" or String(tile["kind"]) == dragon_filter)
	var picked: Dictionary = {}
	for tile in shown:
		if String(tile["key"]) == dragon_pick:
			picked = tile
	if picked.is_empty() and not shown.is_empty():
		picked = shown[0]
		dragon_pick = String(picked["key"])


	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	root.add_child(top)
	var picture:= TextureRect.new()
	picture.name = "DragonPicture"
	picture.texture = young.image
	picture.custom_minimum_size = Vector2(104, 124)
	picture.pivot_offset = Vector2(52, 62)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top.add_child(picture)
	var info:= VBoxContainer.new()
	info.add_theme_constant_override("separation", 4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(info)
	var name_row:= HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	info.add_child(name_row)
	var title:= UI.make_label(L.t("egg.dragon.title", { "name": MercTypes.shown_name(young.display_name), "kind": L.t("egg.kind." + (kind if kind != "" else "none")) }), 22)
	title.name = "DragonTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_row.add_child(title)
	name_row.add_child(UI.make_stars(DragonEgg.stage(), 18))
	var trait_label:= UI.make_label(DragonEgg.trait_line(), 15)
	trait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	trait_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trait_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trait_label.custom_minimum_size.x = 200
	trait_label.add_theme_color_override("font_color", kind_color)
	info.add_child(trait_label)
	if kind == "":
		var progress:= UI.make_label(DragonEgg.kind_progress(), 14)
		progress.name = "DragonKindProgress"
		progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		progress.add_theme_color_override("font_color", Color(0.8, 0.9, 0.75))
		info.add_child(progress)

	var bar_row:= HBoxContainer.new()
	bar_row.add_theme_constant_override("separation", 8)
	info.add_child(bar_row)
	var food_label:= UI.make_label(L.t("egg.feed.food", { "n": DragonEgg.food() }), 15)
	food_label.name = "DragonFoodLabel"
	bar_row.add_child(food_label)
	var bar:= Control.new()
	bar.name = "DragonFoodBar"
	bar.custom_minimum_size = Vector2(160, 30)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.set_meta("now", float(DragonEgg.food()))
	bar.set_meta("after", float(DragonEgg.food() + (DragonEgg.feed_amount(String(picked["kind"])) if not picked.is_empty() else 0)))
	bar.draw.connect(_draw_dragon_bar.bind(bar))
	var marks: PackedStringArray = []
	for i in range(1, DragonEgg.STAGE_FOOD.size()):
		marks.append("★%d %d" % [i + 1, DragonEgg.STAGE_FOOD[i]])
	bar.tooltip_text = L.t("egg.feed.bar_tip", { "list": " / ".join(marks) })
	bar.mouse_filter = Control.MOUSE_FILTER_PASS
	bar_row.add_child(bar)
	var next:= DragonEgg.food_to_next()
	var next_label:= UI.make_label(L.t("egg.feed.next", { "n": next }) if next > 0 else L.t("egg.feed.top"), 14)
	next_label.add_theme_color_override("font_color", Color(0.8, 0.77, 0.7))
	bar_row.add_child(next_label)

	var slots:= HBoxContainer.new()
	slots.name = "DragonSkillSlots"
	slots.add_theme_constant_override("separation", 6)
	top.add_child(slots)
	var learned: Array = Run.egg.get("learned", [])
	for food_kind in DragonEgg.FOOD_KINDS:
		slots.add_child(_dragon_skill_slot(food_kind, food_kind in learned, young.tier))


	var middle:= HBoxContainer.new()
	middle.add_theme_constant_override("separation", 12)
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(middle)
	var left:= VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_child(left)
	var filters:= HFlowContainer.new()
	filters.name = "DragonFilters"
	filters.add_theme_constant_override("h_separation", 4)
	filters.add_theme_constant_override("v_separation", 4)
	left.add_child(filters)
	for one in DRAGON_FILTERS:
		var filter_id: String = one
		var count: int = tiles.filter(func(tile): return filter_id == "all" or String(tile["kind"]) == filter_id).size()
		var button:= _make_action(L.t("egg.feed.filter." + filter_id, { "n": count }), func():
			dragon_filter = filter_id
			_open_dragon_panel(), true)
		button.name = "DragonFilter_" + filter_id
		button.toggle_mode = true
		button.button_pressed = dragon_filter == filter_id
		if filter_id != "all":
			button.icon = Icons.texture("egg_food_" + filter_id)
			button.expand_icon = false
			button.add_theme_constant_override("icon_max_width", 20)
		filters.add_child(button)
	var scroll:= ScrollContainer.new()
	scroll.name = "DragonShelf"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	var flow:= HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	scroll.add_child(flow)
	if shown.is_empty():
		var empty:= UI.make_label(L.t("egg.feed.empty"), 15)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.custom_minimum_size.x = 260
		empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty.add_theme_color_override("font_color", Color(0.75, 0.72, 0.66))
		flow.add_child(empty)
	for tile in shown:
		flow.add_child(_dragon_tile(tile, String(tile["key"]) == dragon_pick))
	var detail_frame:= PanelContainer.new()
	detail_frame.name = "DragonDetail"
	var detail_style:= StyleBoxFlat.new()
	detail_style.bg_color = Color(0.09, 0.08, 0.07)
	detail_style.border_color = Color(DragonEgg.EGG_COLOR, 0.5)
	detail_style.set_border_width_all(1)
	detail_style.set_corner_radius_all(8)
	detail_style.set_content_margin_all(10)
	detail_frame.add_theme_stylebox_override("panel", detail_style)

	detail_frame.custom_minimum_size.x = clampf(get_viewport_rect().size.x * 0.32, 260.0, DRAGON_DETAIL_WIDTH)
	middle.add_child(detail_frame)
	var detail_column:= VBoxContainer.new()
	detail_column.add_theme_constant_override("separation", 8)
	detail_frame.add_child(detail_column)
	var detail_scroll:= ScrollContainer.new()
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_column.add_child(detail_scroll)
	var detail:= VBoxContainer.new()
	detail.add_theme_constant_override("separation", 6)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_scroll.add_child(detail)
	_fill_dragon_detail(detail, picked, young)

	if not picked.is_empty():
		var can_feed: bool = String(picked["from"]) != "stone" or Run.gold >= DragonEgg.STONE_PRICE
		var feed_button:= _make_action(L.t("egg.feed.button"), func(): _dragon_feed(picked, null), can_feed)
		feed_button.name = "DragonFeed"
		feed_button.add_theme_font_size_override("font_size", UI.fs(17))
		detail_column.add_child(feed_button)


	var bottom:= HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 10)
	root.add_child(bottom)
	var note_text:= String(dragon_fed.get("note", ""))
	if note_text == "" and DragonEgg.grew_note != "":
		note_text = DragonEgg.grew_note
	DragonEgg.grew_note = ""
	var note:= UI.make_label(note_text, 20)
	note.name = "DragonNote"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.custom_minimum_size.x = 200
	note.add_theme_color_override("font_color", DragonEgg.EGG_COLOR)
	bottom.add_child(note)
	var close:= _make_action(L.t("egg.panel.close"), func():
		dragon_fed = {}
		close_confirm()
		_refresh(), true)
	close.name = "DragonClose"
	close.custom_minimum_size.x = 160
	bottom.add_child(close)

	if not dragon_fed.is_empty():
		_play_dragon_fed.call_deferred(picture, bar, dragon_fed.duplicate())
	dragon_fed = {}



func _dragon_skill_slot(food_kind: String, learned: bool, tier: int) -> Control:
	var card:= load("res://cards/%s.tres" % DragonEgg.FOOD_CARDS[food_kind]) as CardData
	var box:= VBoxContainer.new()
	box.name = "DragonSkill_" + food_kind
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	if learned:
		box.add_child(CardView.make_small(card, tier, 0.4))
		box.tooltip_text = "%s\n%s" % [card.shown_name(), card.get_description(card.damage, Callable(), tier).replace("\n", " ")]
	else:
		var empty:= PanelContainer.new()
		empty.custom_minimum_size = CardView.SIZE * 0.4
		var empty_style:= StyleBoxFlat.new()
		empty_style.bg_color = Color(0.08, 0.07, 0.06)
		empty_style.border_color = Color(_dragon_kind_color(food_kind), 0.6)
		empty_style.set_border_width_all(2)
		empty_style.set_corner_radius_all(6)
		empty.add_theme_stylebox_override("panel", empty_style)
		empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var inner:= VBoxContainer.new()
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		empty.add_child(inner)
		var mark:= TextureRect.new()
		mark.texture = Icons.texture("egg_food_" + food_kind)
		mark.custom_minimum_size = Vector2(30, 30)
		mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(mark)
		var question:= UI.make_label("？", 18)
		question.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(question)
		box.add_child(empty)
		box.tooltip_text = L.t("egg.feed.slot_tip", { "kind": L.t("egg.kind." + food_kind) })
	var caption:= UI.make_label(L.t("egg.kind." + food_kind), 12)
	caption.add_theme_color_override("font_color", _dragon_kind_color(food_kind))
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(caption)
	return box



func _dragon_kind_color(food_kind: String) -> Color:
	if food_kind == "meat":
		return Color(0.95, 0.55, 0.5)
	return DragonEgg.KIND_COLORS.get(food_kind, Color(0.85, 0.8, 0.7))



func _dragon_tile_icon(tile: Dictionary) -> Texture2D:
	var id:= String(tile.get("id", ""))
	if String(tile.get("from", "")) == "stash":
		return Equipment.icon(id)
	if String(tile.get("from", "")) == "stone":
		return Icons.texture("egg_fire_stone")
	var found:= Icons.texture(id)
	return found if found != null else Icons.texture("egg_food_" + String(tile.get("kind", "goods")))



func _dragon_tile(tile: Dictionary, chosen: bool) -> Button:
	var key:= String(tile["key"])
	var food_kind:= String(tile["kind"])
	var button:= Button.new()
	button.name = "DragonTile"
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = DRAGON_TILE
	button.tooltip_text = "%s\n%s" % [tile["label"], L.t("egg.feed.tile_tip", { "kind": L.t("egg.kind." + food_kind), "n": DragonEgg.feed_amount(food_kind) })]
	button.set_meta("key", key)
	var tile_style:= StyleBoxFlat.new()
	tile_style.bg_color = Color(0.22, 0.18, 0.13) if chosen else Color(0.15, 0.13, 0.11)
	tile_style.border_color = DragonEgg.EGG_COLOR if chosen else Color(0.4, 0.36, 0.3)
	tile_style.set_border_width_all(3 if chosen else 1)
	tile_style.set_corner_radius_all(8)
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, tile_style)
	if String(tile["from"]) == "stone" and Run.gold < DragonEgg.STONE_PRICE:
		button.modulate = Color(1, 1, 1, 0.45)
	var picture:= TextureRect.new()
	picture.name = "TileIcon"
	picture.texture = _dragon_tile_icon(tile)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	picture.offset_left = 18
	picture.offset_right = -18
	picture.offset_top = 14
	picture.offset_bottom = -26
	button.add_child(picture)

	var corner:= TextureRect.new()
	corner.name = "KindMark"
	corner.texture = Icons.texture("egg_food_" + food_kind)
	corner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	corner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(corner)
	corner.set_anchors_preset(Control.PRESET_TOP_LEFT)
	corner.offset_left = 3
	corner.offset_top = 3
	corner.offset_right = 25
	corner.offset_bottom = 25

	if int(tile["count"]) > 1:
		var many:= UI.make_label("×%d" % int(tile["count"]), 13)
		many.name = "TileCount"
		many.add_theme_color_override("font_outline_color", Color.BLACK)
		many.add_theme_constant_override("outline_size", 4)
		many.mouse_filter = Control.MOUSE_FILTER_IGNORE
		many.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		many.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		many.offset_right = -4
		many.offset_top = 2
		button.add_child(many)

	var amount_text:= L.t("egg.feed.plus", { "n": DragonEgg.feed_amount(food_kind) })
	if String(tile["from"]) == "stone":
		amount_text += " " + L.t("egg.feed.gold_short", { "gold": DragonEgg.STONE_PRICE })
	var amount:= UI.make_label(amount_text, 13)
	amount.add_theme_color_override("font_color", Color(0.75, 0.95, 0.65))
	amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	amount.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	amount.offset_top = -22
	amount.offset_bottom = -3
	button.add_child(amount)

	if DragonEgg.new_kind(food_kind):
		var fresh:= Label.new()
		fresh.name = "NewSkillMark"
		fresh.text = L.t("egg.feed.new_mark")
		fresh.add_theme_font_size_override("font_size", UI.fs(11))
		fresh.add_theme_color_override("font_color", Color(0.15, 0.1, 0.05))
		var fresh_style:= StyleBoxFlat.new()
		fresh_style.bg_color = Color(1.0, 0.82, 0.35)
		fresh_style.set_corner_radius_all(4)
		fresh_style.content_margin_left = 3
		fresh_style.content_margin_right = 3
		fresh.add_theme_stylebox_override("normal", fresh_style)
		fresh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(fresh)

		fresh.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		fresh.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		fresh.offset_right = -3
		fresh.offset_left = -3
		fresh.offset_top = 24 if int(tile["count"]) > 1 else 3
		fresh.offset_bottom = fresh.offset_top
	button.pressed.connect(func():

		if dragon_pick == key:
			_dragon_feed(tile, button)
		else:
			dragon_pick = key
			_open_dragon_panel())
	return button



func _fill_dragon_detail(detail: VBoxContainer, tile: Dictionary, young: Merc) -> void:
	if tile.is_empty():
		detail.add_child(_dragon_detail_line(L.t("egg.feed.pick_none"), 15, Color(0.85, 0.82, 0.75)))
		return
	var food_kind:= String(tile["kind"])
	var from:= String(tile["from"])
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	detail.add_child(head)
	var picture:= TextureRect.new()
	picture.texture = _dragon_tile_icon(tile)
	picture.custom_minimum_size = Vector2(72, 72)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(picture)
	var head_text:= VBoxContainer.new()
	head_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(head_text)
	var item_name:= _dragon_detail_line(String(tile["label"]) + ("　×%d" % int(tile["count"]) if int(tile["count"]) > 1 else ""), 20, Color(0.95, 0.93, 0.88))
	item_name.name = "DragonDetailName"
	head_text.add_child(item_name)
	head_text.add_child(_dragon_detail_line(L.t("egg.feed.from." + from), 14, Color(0.78, 0.75, 0.68)))
	head_text.add_child(_dragon_detail_line(L.t("egg.feed.kind_line", { "kind": L.t("egg.kind." + food_kind), "n": DragonEgg.feed_amount(food_kind) }), 15, _dragon_kind_color(food_kind)))
	var after:= _dragon_detail_line(DragonEgg.after_line(food_kind), 16, Color(0.75, 0.95, 0.65))
	after.name = "DragonAfter"
	detail.add_child(after)

	if DragonEgg.new_kind(food_kind):
		var card:= load("res://cards/%s.tres" % DragonEgg.FOOD_CARDS[food_kind]) as CardData
		detail.add_child(_dragon_detail_line(L.t("egg.feed.learn", { "card": card.shown_name() }), 15, Color(1.0, 0.85, 0.45)))
		var card_row:= CenterContainer.new()
		card_row.name = "DragonLearnCard"
		card_row.add_child(CardView.make_small(card, young.tier, 0.6))
		detail.add_child(card_row)

	var sell_color:= Color(0.95, 0.85, 0.5)
	match from:
		"cargo":
			var index:= int(tile["entry"].get("index", -1))
			if index >= 0 and index < Run.cargo.size() and Run.cargo[index] is Dictionary:
				detail.add_child(_dragon_detail_line(L.t("egg.feed.sell", { "gold": Trade.sell_price(Run.cargo[index]) }), 14, sell_color))
		"goods":
			detail.add_child(_dragon_detail_line(L.t("egg.feed.sell", { "gold": Market.sell_price(Market.GOODS, String(tile["id"])) }), 14, sell_color))
		"stash":
			detail.add_child(_dragon_detail_line(L.t("egg.feed.sell", { "gold": Equipment.sell_price(String(tile["id"])) }), 14, sell_color))
			detail.add_child(_dragon_detail_line(L.t("egg.feed.gear_warn"), 14, Color(1.0, 0.6, 0.5)))
		"stone":
			detail.add_child(_dragon_detail_line(L.t("egg.feed.stone_price", { "gold": DragonEgg.STONE_PRICE, "have": Run.gold_text() }), 14, sell_color))


func _dragon_detail_line(text: String, size: int, color: Color) -> Label:
	var label:= UI.make_label(text, size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 160
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_color_override("font_color", color)
	return label



func _dragon_feed(tile: Dictionary, from_button: Control) -> void:
	if String(tile.get("from", "")) == "stone" and Run.gold < DragonEgg.STONE_PRICE:
		return
	var before:= DragonEgg.food()
	var star_before:= DragonEgg.stage()
	var start:= Vector2.ZERO
	if from_button != null and is_instance_valid(from_button):
		start = from_button.get_global_rect().get_center()
	elif confirm_overlay != null and is_instance_valid(confirm_overlay):
		var found:= confirm_overlay.find_child("DragonDetail", true, false) as Control
		if found != null:
			start = found.get_global_rect().get_center()
	var icon:= _dragon_tile_icon(tile)
	var new_card:= DragonEgg.feed_tile(tile)
	var notes: PackedStringArray = []
	if DragonEgg.grew_note != "":
		notes.append(DragonEgg.grew_note)
	elif DragonEgg.stage() > star_before and DragonEgg.dragon() != null:
		notes.append(L.t("egg.grew_star", { "name": MercTypes.shown_name(DragonEgg.dragon().display_name), "tier": DragonEgg.stage() }))
	DragonEgg.grew_note = ""
	if new_card != "":
		var card:= load("res://cards/%s.tres" % new_card) as CardData
		notes.append(L.t("egg.feed.learned", { "card": card.shown_name() }))
	_refresh()
	dragon_fed = { "before": before, "after": DragonEgg.food(), "start": start, "icon": icon, "note": " ".join(notes) }
	_open_dragon_panel()



func _draw_dragon_bar(bar: Control) -> void:
	var rect:= Rect2(Vector2(0, 10), Vector2(bar.size.x, bar.size.y - 12))
	bar.draw_rect(rect, Color(0.08, 0.07, 0.06))
	var top:= float(DragonEgg.BAR_TOP)
	var now: float = clampf(float(bar.get_meta("now", 0.0)), 0.0, top)
	var after: float = clampf(float(bar.get_meta("after", now)), 0.0, top)
	if after > now:
		bar.draw_rect(Rect2(rect.position, Vector2(rect.size.x * after / top, rect.size.y)), Color(DragonEgg.EGG_COLOR, 0.35))
	bar.draw_rect(Rect2(rect.position, Vector2(rect.size.x * now / top, rect.size.y)), DragonEgg.EGG_COLOR)
	var font:= bar.get_theme_default_font()
	for i in range(1, DragonEgg.STAGE_FOOD.size()):
		var x: float = rect.size.x * float(DragonEgg.STAGE_FOOD[i]) / top
		bar.draw_line(Vector2(x, rect.position.y - 2), Vector2(x, bar.size.y), Color(1, 1, 1, 0.85), 2.0)
		bar.draw_string(font, Vector2(x - 12, 9), "★%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(10), UI.STAR_COLORS.get(i + 1, Color.WHITE))
	bar.draw_rect(rect, Color(0.5, 0.45, 0.38), false, 1.0)



func _play_dragon_fed(picture: Control, bar: Control, fed: Dictionary) -> void:
	if not is_instance_valid(picture) or not is_instance_valid(bar):
		return

	await get_tree().process_frame
	if not is_instance_valid(picture) or not is_instance_valid(bar):
		return
	var gained:= int(fed.get("after", 0)) - int(fed.get("before", 0))
	var plus:= UI.make_label(L.t("egg.feed.plus", { "n": gained }), 24)
	plus.name = "DragonPlus"
	plus.add_theme_color_override("font_color", Color(0.75, 0.95, 0.65))
	plus.add_theme_color_override("font_outline_color", Color.BLACK)
	plus.add_theme_constant_override("outline_size", 5)
	plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plus.z_index = 5
	bar.add_child(plus)

	plus.position = Vector2(bar.size.x * minf(float(fed.get("after", 0)), float(DragonEgg.BAR_TOP)) / float(DragonEgg.BAR_TOP) + 4.0, (bar.size.y - plus.get_combined_minimum_size().y) / 2.0 + 4.0)
	if not Effects.enabled:
		return
	bar.set_meta("now", float(fed.get("before", 0)))
	bar.set_meta("after", float(fed.get("before", 0)))
	bar.queue_redraw()
	var grow:= bar.create_tween()
	grow.tween_interval(Effects.t(0.35))
	grow.tween_method(func(value: float):
		if is_instance_valid(bar):
			bar.set_meta("now", value)
			bar.set_meta("after", value)
			bar.queue_redraw(), float(fed.get("before", 0)), float(fed.get("after", 0)), Effects.t(0.5))
	var fade:= plus.create_tween()
	fade.tween_property(plus, "position:y", plus.position.y - 16.0, Effects.t(1.2))
	fade.parallel().tween_property(plus, "modulate:a", 0.0, Effects.t(0.6)).set_delay(Effects.t(0.6))
	fade.tween_callback(plus.queue_free)
	var icon: Texture2D = fed.get("icon")
	var start: Vector2 = fed.get("start", Vector2.ZERO)
	if icon == null or start == Vector2.ZERO:
		return
	var flyer:= TextureRect.new()
	flyer.texture = icon
	flyer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flyer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flyer.size = Vector2(48, 48)
	flyer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flyer.top_level = true
	flyer.z_index = 6
	picture.add_child(flyer)
	flyer.global_position = start - flyer.size / 2.0
	var goal:= picture.get_global_rect().get_center() - flyer.size / 2.0
	var fly:= flyer.create_tween()
	fly.tween_property(flyer, "global_position", goal, Effects.t(0.35)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fly.parallel().tween_property(flyer, "scale", Vector2(0.5, 0.5), Effects.t(0.35))
	fly.tween_callback(flyer.queue_free)
	var bounce:= picture.create_tween()
	bounce.tween_interval(Effects.t(0.35))
	bounce.tween_property(picture, "scale", Vector2(1.08, 1.08), Effects.t(0.1))
	bounce.tween_property(picture, "scale", Vector2.ONE, Effects.t(0.15))



func _egg_hatch() -> void:
	var young:= DragonEgg.hatch(Battle.party)
	if young == null:
		return
	MoreFx.on_screen(self, "egg_hatch", Vector2(640, 300))
	var box:= _egg_box("EggHatch", L.t("egg.hatch.title"), young.image.resource_path if young.image != null else "", Color.WHITE, Vector2(120, 144))
	_egg_line(box, L.t("egg.hatch.text", { "name": MercTypes.shown_name(young.display_name), "kind": L.t("egg.kind." + (String(Run.egg.get("kind", "fire")) if String(Run.egg.get("kind", "fire")) != "" else "none")) }))
	box.add_child(_make_action(L.t("egg.panel.close"), func():
		close_confirm()
		_refresh(), true))



func _ask_mother_scene() -> void:
	var young:= DragonEgg.dragon()
	var box:= _egg_box("MotherScene", L.t("egg.scene.title"), "res://images/egg_scene_persuade.png", Color.WHITE, Vector2(270, 180))
	_egg_line(box, L.t("egg.scene.text", { "name": MercTypes.shown_name(young.display_name) if young != null else "" }))
	var fight:= _make_action(L.t("egg.scene.fight"), func():
		Run.egg["scene"] = DragonEgg.FIGHT
		close_confirm()
		_refresh(), true)
	fight.tooltip_text = L.t("egg.scene.fight_tip")
	box.add_child(fight)
	var talk:= _make_action(L.t("egg.scene.persuade"), func():
		Run.egg["scene"] = DragonEgg.PERSUADE

		if young != null and Battle.party.find(young) > 0:
			Battle.party.erase(young)
			Battle.party.insert(0, young)
		close_confirm()
		_refresh(), young != null)
	talk.tooltip_text = L.t("egg.scene.persuade_tip")
	box.add_child(talk)



func _blade_box(node_name: String, title: String) -> VBoxContainer:
	close_confirm()
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = node_name
	confirm_overlay.color = Color(0, 0, 0, 0.75)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.13)
	style.border_color = CursedBlade.AURA_COLOR.lightened(0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	box.add_child(head)
	var blade_id: String = CursedBlade.item_id(CursedBlade.stage(), "sword")
	var picture:= TextureRect.new()
	picture.texture = Equipment.icon(blade_id)
	picture.custom_minimum_size = Vector2(56, 56)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(picture)
	var title_label:= UI.make_label(title, 24)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.custom_minimum_size.x = 560
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(title_label)
	return box



func _ask_blade_owner() -> void:
	var box:= _blade_box("BladeOwner", L.t("blade.pick.title"))
	var note:= UI.make_label(L.t("blade.pick.note", { "stage": CursedBlade.stage_name(CursedBlade.stage()), "blood": CursedBlade.blood() }), 16)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 620
	box.add_child(note)
	var list:= CursedBlade.candidates()

	var pick_row:= _merc_pick_row()
	box.add_child(pick_row)
	for merc in list:
		var shape_id:= CursedBlade.item_id(CursedBlade.stage(), CursedBlade.shape_for(merc))
		var button:= MercPick.card(merc, self, hover_sound, { "name": "BladeOwnerPick", "lines": [[L.t("merc_pick.blade_shape", { "blade": Equipment.item_name(shape_id) }), CursedBlade.AURA_COLOR.lightened(0.45)]] })
		_merc_pick_sound(button)
		button.pressed.connect(func():
			CursedBlade.pass_to(merc)
			MoreFx.on_screen(self, "blade_pass")
			close_confirm()
			_refresh())
		pick_row.add_child(button)
	if list.is_empty():
		var none:= UI.make_label(L.t("blade.pick.none"), 16)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size.x = 620
		box.add_child(none)
		box.add_child(_make_action(L.t("blade.pick.later"), close_confirm, true))



func _ask_blade_fate() -> void:
	var owner_merc:= CursedBlade.owner()
	var box:= _blade_box("BladeFate", L.t("blade.fate.title"))
	var text:= UI.make_label(L.t("blade.fate.text", { "name": MercTypes.shown_name(owner_merc.display_name) if owner_merc != null else "", "stage": CursedBlade.stage_name(CursedBlade.stage()) }), 16)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 620
	box.add_child(text)
	for fate in CursedBlade.FATES:
		# 魔剣まで育った剣は、もう血を吸わない。封じる意味がないので出さない
		if fate == CursedBlade.FATE_SEAL and CursedBlade.at_top():
			continue
		var fate_key: String = "blade.fate." + String(fate)
		if CursedBlade.at_top() and fate in [CursedBlade.FATE_ACCEPT, CursedBlade.FATE_BREAK]:
			fate_key = "blade.fate." + fate + "_top"
		var button:= _make_action(L.t(fate_key), func():
			var said:= CursedBlade.choose_fate(fate)
			MoreFx.on_screen(self, "blade_fate")
			close_confirm()
			_refresh()
			show_endless_rest(PackedStringArray([said]), L.t("blade.fate.title"), "intent_attack"), true)
		button.name = "BladeFate_" + fate

		button.tooltip_text = CursedBlade.fate_tip(fate)
		box.add_child(button)



func _ask_raise() -> void:
	close_confirm()
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = "RaiseDead"
	confirm_overlay.color = Color(0, 0, 0, 0.75)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.13, 0.12)
	style.border_color = Merc.BONE_TINT
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UI.make_label(L.t("camp.raise.title"), 26))

	var full: bool = not DeadBand.room()
	var can_swap: bool = not DeadBand.skeletons().is_empty()
	var note:= UI.make_label(L.t("dead452.raise.note", { "n": maxi(Run.raise_left, 1) }) + ("\n" + L.t("dead452.raise.full") if full else ""), 16)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 620
	box.add_child(note)



	var view_h: float = get_viewport_rect().size.y if is_inside_tree() else 720.0
	var scroll:= ScrollContainer.new()
	scroll.name = "RaiseScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	var list:= VBoxContainer.new()
	list.name = "RaiseList"
	list.add_theme_constant_override("separation", 8)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for entry in Run.raisable:
		var words:= { "name": MercTypes.shown_name(entry["name"]), "line": MercTypes.line_name(entry["line"]), "tier": entry["tier"] }
		var bone:= DeadBand.preview(entry)
		var row_panel:= PanelContainer.new()
		row_panel.name = "RaiseRow"
		var row_style:= StyleBoxFlat.new()
		row_style.bg_color = Color(0.17, 0.18, 0.17)
		row_style.border_color = Color(0.32, 0.34, 0.3)
		row_style.set_border_width_all(1)
		row_style.set_corner_radius_all(8)
		row_style.set_content_margin_all(8)
		row_panel.add_theme_stylebox_override("panel", row_style)
		list.add_child(row_panel)
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row_panel.add_child(row)

		var face_box:= VBoxContainer.new()
		face_box.add_theme_constant_override("separation", 2)
		row.add_child(face_box)
		var face:= TextureRect.new()
		face.name = "RaiseFace"
		face.texture = bone.image
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(UI.px(84), UI.px(92))
		face.modulate = Merc.BONE_TINT if bone.kin != "skeleton" else Color.WHITE
		face_box.add_child(face)
		var hp_line:= Icons.number("hp", "HP", str(bone.max_hp), "", 18, 15)
		hp_line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		face_box.add_child(hp_line)
		var right:= VBoxContainer.new()
		right.add_theme_constant_override("separation", 6)
		right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(right)

		var kind_name:= DeadBand.entry_kind_name(entry)
		var button_key: String = ("dead452.raise.button_swap" if full else "dead452.raise.button") if kind_name == "" else ("r491.raise.button_swap" if full else "r491.raise.button")
		words["kind"] = kind_name
		var button:= _make_action(L.t(button_key, words), (_ask_raise_swap.bind(entry) if full else raise_dead.bind(entry)), not full or can_swap)
		button.name = "RaiseEntry"
		button.custom_minimum_size.y = UI.px(40)
		right.add_child(button)

		if DeadBand.kind_line(bone) != "":
			var ability:= UI.make_label(DeadBand.kind_line(bone), 14)
			ability.name = "RaiseAbility"
			ability.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ability.add_theme_color_override("font_color", Merc.BONE_TINT)
			right.add_child(ability)

		var names: PackedStringArray = []
		var cards_row:= HFlowContainer.new()
		cards_row.name = "RaisePreview"
		cards_row.add_theme_constant_override("h_separation", 6)
		cards_row.add_theme_constant_override("v_separation", 6)
		right.add_child(cards_row)
		for path in bone.cards:
			var card:= load(path) as CardData
			if card == null:
				continue
			var count: int = int(bone.cards[path])
			names.append(card.shown_name() + ("×%d" % count if count > 1 else ""))
			var small:= CardView.make_small(card, bone.tier, RAISE_CARD_RATIO)
			for child in small.find_children("*", "Control", true, false):
				(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
				if child.has_meta("detail"):
					child.remove_meta("detail")
			small.set_meta("detail", { "kind": "card", "card": card, "tier": bone.tier })
			small.tooltip_text = "%s\n%s" % [card.shown_name(), card.describe_for_tier(bone.tier)]
			EventScreen.make_tappable(small)
			if count > 1:
				var many:= UI.make_label("×%d" % count, 18)
				many.name = "RaiseCount"
				many.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))
				many.add_theme_color_override("font_outline_color", Color.BLACK)
				many.add_theme_constant_override("outline_size", 6)
				many.position = Vector2(CardView.SIZE.x * RAISE_CARD_RATIO - 34, -2)
				many.mouse_filter = Control.MOUSE_FILTER_IGNORE
				small.add_child(many)
			cards_row.add_child(small)
		button.tooltip_text = "\n".join(names)

	list.reset_size()
	var room_h: float = maxf(view_h - 300.0, 200.0)
	scroll.custom_minimum_size = Vector2(UI.px(660), minf(list.get_combined_minimum_size().y, room_h))
	var skip:= _make_action(L.t("camp.raise.skip") if Run.raise_left >= DeadBand.raise_count() else L.t("dead452.raise.stop"), func():
		Run.raisable = []
		Run.raise_left = 0
		close_confirm()
		_refresh(), true)
	skip.name = "RaiseSkip"
	box.add_child(skip)



func _ask_raise_swap(entry: Dictionary) -> void:
	close_confirm()
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = "RaiseSwap"
	confirm_overlay.color = Color(0, 0, 0, 0.75)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.13, 0.12)
	style.border_color = Merc.BONE_TINT
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UI.make_label(L.t("dead452.raise.pick_title"), 24))

	var pick_row:= _merc_pick_row()
	box.add_child(pick_row)
	for bone in DeadBand.skeletons():
		var button:= MercPick.card(bone, self, hover_sound, { "name": "RaiseSwapOne", "lines": [[L.t("merc_pick.swap_out"), COST_COLOR]] })
		_merc_pick_sound(button)
		button.pressed.connect(raise_dead.bind(entry, bone))
		pick_row.add_child(button)
	box.add_child(_make_action(L.t("dead452.raise.back"), _ask_raise, true))




# デイリー「日雇いの団」：勝つたびに、1人をただで雇える（断れる。団に誰もいないときは断れない）
func _ask_daily_hire() -> void:
	var merc:= Daily.hire_offer()
	if merc == null or (confirm_overlay != null and is_instance_valid(confirm_overlay)):
		return
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = "DailyHire"
	confirm_overlay.color = Color(0, 0, 0, 0.8)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.126, 0.098)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UI.make_label(Daily.rule_name("day_labor"), 24))
	box.add_child(_make_compare_panel(merc, true).get_parent())
	var full: bool = not Battle.party.is_empty() and Battle.party.size() + Quests.lent_count() >= Run.max_party()
	var answer:= func(yes: bool) -> void:
		Daily.answer_hire(yes)
		if yes:
			Sfx.play("hire")
		close_confirm()
		_refresh()
		SaveGame.save("camp")
	var hire:= _make_action(L.t("camp.writ.hire") if not full else L.t("tavern.block.full"), answer.bind(true), not full)
	hire.name = "DailyHireYes"
	hire.custom_minimum_size = Vector2(0, 44)
	box.add_child(hire)
	var skip:= _make_action(L.t("camp.writ.skip"), answer.bind(false), not Battle.party.is_empty())
	skip.name = "DailyHireNo"
	skip.custom_minimum_size = Vector2(0, 40)
	box.add_child(skip)


func _ask_writ_hire() -> void:
	if Run.writ_offers.is_empty():
		return
	if confirm_overlay != null and is_instance_valid(confirm_overlay):
		if not confirm_overlay.tree_exited.is_connected(_ask_writ_hire):
			confirm_overlay.tree_exited.connect(_ask_writ_hire, CONNECT_ONE_SHOT)
		return
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = "WritHire"
	confirm_overlay.color = Color(0, 0, 0, 0.8)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.126, 0.098)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UI.make_label(L.t("camp.writ.title"), 24))
	var full: bool = Battle.party.size() + Quests.lent_count() >= Run.max_party()
	var note:= UI.make_label(L.t("camp.writ.note") + (L.t("camp.writ.full") if full else ""), 15)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 600
	box.add_child(note)
	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	for i in Run.writ_offers.size():
		var merc:= SaveGame.unpack_merc(Run.writ_offers[i])
		var column:= VBoxContainer.new()
		column.add_theme_constant_override("separation", 6)
		row.add_child(column)

		column.add_child(_make_compare_panel(merc, true).get_parent())
		var block:= Vows.join_block(merc)
		var hire_button:= _make_action(block if block != "" else L.t("camp.writ.hire"), writ_hire.bind(i), not full and block == "")
		hire_button.custom_minimum_size = Vector2(0, 40)
		column.add_child(hire_button)
	var skip:= _make_action(L.t("camp.writ.skip"), func():
		Run.writ_offers = []
		close_confirm()
		_refresh(), true)
	skip.custom_minimum_size = Vector2(0, 40)
	box.add_child(skip)




var crown_pick:= -1
var crown_merc:= -1


func _ask_stolen_crown() -> void:
	if Run.crown_offers.is_empty() or Battle.party.filter(func(merc): return not merc.is_dead()).is_empty():
		return
	if confirm_overlay != null and is_instance_valid(confirm_overlay):
		if not confirm_overlay.tree_exited.is_connected(_ask_stolen_crown):
			confirm_overlay.tree_exited.connect(_ask_stolen_crown, CONNECT_ONE_SHOT)
		return
	_build_crown_popup()


func _build_crown_popup() -> void:
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = "StolenCrown"
	confirm_overlay.color = Color(0, 0, 0, 0.8)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.126, 0.098)
	style.border_color = Crowns.ALLY_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UI.make_label(L.t("camp.crown.title"), 24))
	var note:= UI.make_label(L.t("camp.crown.note"), 15)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 900
	box.add_child(note)

	box.add_child(_make_heading(L.t("camp.crown.pick_crown")))
	var crowns_row:= HBoxContainer.new()
	crowns_row.add_theme_constant_override("separation", 12)
	box.add_child(crowns_row)
	for i in Run.crown_offers.size():
		var id: String = Run.crown_offers[i]
		var crown_button:= Button.new()
		crown_button.name = "CrownPick%d" % i
		crown_button.toggle_mode = true
		crown_button.button_pressed = i == crown_pick
		crown_button.custom_minimum_size = Vector2(292, 96)
		_mark_picked(crown_button, i == crown_pick)
		crown_button.focus_mode = Control.FOCUS_NONE
		crown_button.pressed.connect(func():
			crown_pick = i
			Sfx.play("tab")
			_rebuild_crown_popup())
		var column:= VBoxContainer.new()
		column.set_anchors_preset(Control.PRESET_FULL_RECT)
		column.offset_left = 8
		column.offset_right = -8
		column.offset_top = 6
		column.offset_bottom = -6
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		crown_button.add_child(column)
		var head:= HBoxContainer.new()
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_theme_constant_override("separation", 6)
		column.add_child(head)
		var chip:= Crowns.ally_chip(id, 0, 26)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_child(chip)
		var crown_name:= UI.make_label(L.t("crown.chip_title", { "name": Crowns.crown_name(id) }), 18)
		crown_name.add_theme_color_override("font_color", Crowns.ALLY_COLOR if i == crown_pick else Color.WHITE)
		head.add_child(crown_name)
		var power:= UI.make_label(Crowns.ally_text(id, 0), 13)
		power.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		power.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		power.custom_minimum_size.x = 270
		power.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		power.add_theme_color_override("font_color", SUB_COLOR)
		column.add_child(power)
		crown_button.tooltip_text = "%s\n%s" % [L.t("crown.chip_title", { "name": Crowns.crown_name(id) }), Crowns.ally_text(id, 0)]

		column.minimum_size_changed.connect(func():
			if is_instance_valid(crown_button) and is_instance_valid(column):
				crown_button.custom_minimum_size.y = maxf(96.0, column.get_combined_minimum_size().y + 14.0))
		crowns_row.add_child(crown_button)

	box.add_child(_make_heading(L.t("camp.crown.pick_merc")))

	var mercs_row:= _merc_pick_row()

	mercs_row.custom_minimum_size.x = Battle.party.size() * (CROWN_PICK_WIDTH + 8) - 8
	box.add_child(mercs_row)
	for i in Battle.party.size():
		var merc: Merc = Battle.party[i]
		if merc.is_dead():
			continue
		var merc_button:= MercPick.card(merc, self, hover_sound, { "name": "CrownMerc%d" % i, "selected": i == crown_merc, "width": CROWN_PICK_WIDTH, "vertical": true,
			"tip_extra": Crowns.ally_text(Run.crown_offers[crown_pick], merc.tier) if crown_pick >= 0 else "" })
		_merc_pick_sound(merc_button)
		merc_button.pressed.connect(func():
			crown_merc = i
			Sfx.play("tab")
			_rebuild_crown_popup())
		mercs_row.add_child(merc_button)
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	box.add_child(buttons)
	var later:= _make_action(L.t("camp.crown.later"), func():
		crown_pick = -1
		crown_merc = -1
		close_confirm()
		_refresh(), true)
	later.name = "CrownLater"
	later.custom_minimum_size = Vector2(200, 40)
	buttons.add_child(later)
	var ready_now: bool = crown_pick >= 0 and crown_merc >= 0 and crown_merc < Battle.party.size()
	var wear:= _make_action(L.t("camp.crown.wear", { "crown": Crowns.crown_name(Run.crown_offers[crown_pick]) }) if crown_pick >= 0 else L.t("camp.crown.wear_none"),
		func(): wear_crown(crown_pick, crown_merc), ready_now)
	wear.name = "CrownWear"
	wear.custom_minimum_size = Vector2(260, 40)
	buttons.add_child(wear)



func _merc_pick_row() -> HFlowContainer:
	var row:= HFlowContainer.new()
	row.name = "MercPickRow"
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	# Room for 3 cards a line, so 5-6 mercs take 2 lines and fit on screen.
	row.custom_minimum_size.x = MERC_PICK_COLUMNS * (MercPick.WIDTH + 8) - 8
	return row


const MERC_PICK_COLUMNS:= 3


func _merc_pick_sound(button: Button) -> void:
	if hover_sound != null:
		button.mouse_entered.connect(hover_sound.play)



const CROWN_PICK_WIDTH:= 228



func _mark_picked(button: Button, picked: bool) -> void:
	if not picked:
		return
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.24, 0.34)
	style.border_color = Crowns.ALLY_COLOR
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		button.add_theme_stylebox_override(state, style)


func _rebuild_crown_popup() -> void:
	if confirm_overlay != null and is_instance_valid(confirm_overlay) and confirm_overlay.name == "StolenCrown":

		var old:= confirm_overlay
		confirm_overlay = null
		remove_child(old)
		old.queue_free()
	_build_crown_popup()



func wear_crown(index: int, merc_index: int) -> bool:
	if index < 0 or index >= Run.crown_offers.size() or merc_index < 0 or merc_index >= Battle.party.size():
		return false
	var merc: Merc = Battle.party[merc_index]
	if merc.is_dead():
		return false
	var id: String = Run.crown_offers[index]
	merc.set_crown(id)
	Run.crown_offers = []
	crown_pick = -1
	crown_merc = -1
	Run.report = L.t("camp.report.crown", { "name": MercTypes.shown_name(merc.display_name), "crown": Crowns.crown_name(id) })
	Sfx.play("supply")
	close_confirm()
	_refresh()
	return true



func writ_hire(index: int) -> void:
	if index < 0 or index >= Run.writ_offers.size() or Battle.party.size() + Quests.lent_count() >= Run.max_party():
		return
	var merc:= SaveGame.unpack_merc(Run.writ_offers[index])
	if Vows.join_block(merc) != "":
		return
	merc.history["joined"] = L.t("camp.writ.joined", { "where": WorldMap.story_where() })
	Battle.party.append(merc)
	Tally.enroll([merc], false)
	Run.writ_offers = []
	Run.report = L.t("camp.report.writ", { "name": MercTypes.shown_name(merc.display_name) })
	Sfx.play("hire")
	Guide.did(self, "hire")
	close_confirm()
	_refresh()




func raise_dead(entry: Dictionary, replaced: Merc = null) -> void:
	if replaced != null and replaced in Battle.party and replaced.undead and not replaced.keystone:
		unequip_both(replaced)
		Tally.note_left(replaced)
		Battle.party.erase(replaced)
		Run.eligible.erase(replaced)
	if not DeadBand.room():
		return
	if Run.raise_left <= 0:
		Run.raise_left = 1
	var merc:= DeadBand.raise(entry)
	MoreFx.on_screen(self, "raise_dead")
	Run.report = L.t("dead452.report.crumbled", { "old": MercTypes.shown_name(replaced.display_name), "name": MercTypes.shown_name(merc.display_name) }) if replaced != null \
		else L.t("camp.report.raised", { "name": MercTypes.shown_name(merc.display_name) })
	Sfx.play("hire")
	close_confirm()
	_refresh()
	if not Run.raisable.is_empty() and Run.raise_left > 0:
		_ask_raise()



func train(merc: Merc) -> void:

	if not can_pick_rest(RestSite.TRAIN) or merc.undead or merc not in Battle.party:
		return
	_mark_rest(RestSite.TRAIN)
	var gained:= train_merit(merc)
	merc.merit += gained
	Run.report = L.t("camp.report.trained", { "name": MercTypes.shown_name(merc.display_name), "gained": gained })
	rest_note = Run.report
	Sfx.play("merit")
	close_rest_pick(false)
	_refresh()



func prune(merc: Merc, card_path: String) -> void:
	if not can_pick_rest(RestSite.PRUNE) or merc not in Battle.party or not merc.can_prune(card_path):
		return
	var card_name: String = (load(card_path) as CardData).shown_name()
	merc.prune(card_path)
	_mark_rest(RestSite.PRUNE)
	Run.report = L.t("camp.report.pruned", { "name": MercTypes.shown_name(merc.display_name), "card": card_name })
	rest_note = Run.report
	Sfx.play("prune")
	technique_overlay.hide()
	_refresh()



func deck_total() -> int:
	return Battle.party.reduce(func(total, merc): return total + merc.card_count(), 0)



func open_prune(merc: Merc) -> void:
	for child in technique_box.get_children():
		technique_box.remove_child(child)
		child.queue_free()
	technique_box.add_child(UI.make_label(L.t("camp.prune.title", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name }), 26))
	var note:= UI.make_label(L.t("camp.prune.note", { "min": Merc.MIN_CARDS, "count": merc.card_count(), "after": merc.card_count() - 1, "deck": deck_total(), "deck_after": deck_total() - 1 }), 16)
	note.add_theme_color_override("font_color", SUB_COLOR)
	technique_box.add_child(note)
	var flow:= HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 12)
	flow.add_theme_constant_override("v_separation", 8)
	technique_box.add_child(flow)
	for path in merc.cards:
		var card:= merc.card_data(path)
		var column:= VBoxContainer.new()
		column.add_theme_constant_override("separation", 2)
		flow.add_child(column)
		var small:= CardView.make_small(card, merc.card_tier(), PRUNE_CARD_RATIO)
		small.mouse_filter = Control.MOUSE_FILTER_STOP
		small.mouse_entered.connect(_show_card_zoom.bind(small, card, merc.tier, -1, Callable()))
		small.mouse_exited.connect(_hide_card_zoom)
		column.add_child(small)
		var fitted: String = merc.fitting_on(path)
		var label:= L.t("camp.prune.remove") + (L.t("camp.prune.one_of", { "count": merc.cards[path] }) if merc.cards[path] > 1 else "")
		var reason:= ""
		if not merc.can_prune(path):
			label = L.t("camp.prune.cannot")
			reason = L.t("camp.prune.too_few", { "count": merc.card_count() }) if merc.card_count() <= Merc.MIN_CARDS else L.t("camp.prune.technique")
		var pick:= _make_action(label, func():
			var lines:= [L.t("camp.prune.confirm_card", { "card": card.shown_name() }), L.t("camp.prune.gone")]
			if fitted != "" and merc.cards[path] <= 1:
				lines.append(L.t("camp.prune.fitting_lost", { "fitting": Fittings.fitting_name(fitted) }))
			ask_confirm(L.t("camp.prune.confirm", { "name": MercTypes.shown_name(merc.display_name), "card": card.shown_name() }), lines, L.t("camp.prune.yes"), prune.bind(merc, path)),
			merc.can_prune(path))
		pick.name = "Prune_" + path.get_file().get_basename()
		pick.tooltip_text = reason
		pick.add_theme_font_size_override("font_size", UI.fs(14))
		column.add_child(pick)
	var cancel:= _make_action(L.t("camp.cancel"), func():
		_hide_card_zoom()
		technique_overlay.hide(), true)
	cancel.custom_minimum_size = Vector2(160, 48)
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	technique_box.add_child(cancel)
	Sfx.play("open")
	technique_overlay.show()









const REST_TILE_SIZE:= Vector2(340, 186)
const REST_TILE_GAP:= 12

const REST_TILE_PAD:= 12.0
const REST_TILE_PICTURE:= 56

const REST_PICK_WIDTH:= 780
const REST_PICK_GAP:= 8
var rest_overlay: ColorRect
var rest_grid: GridContainer
var rest_left_label: Label
var rest_note_label: Label
var rest_bottom: HBoxContainer

var rest_hp_row: GridContainer

var rest_hp_cells: Array = []

var rest_note:= ""
var rest_pick_overlay: ColorRect



func _clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()



func _build_rest_board() -> void:
	if site_kind() != WorldMap.REST:
		return
	rest_overlay = ColorRect.new()
	rest_overlay.name = "RestBoard"

	rest_overlay.color = UI.BACKGROUND_COLOR
	rest_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	Scenery.dress(rest_overlay, scenery_id())
	var shade:= ColorRect.new()
	shade.color = Color(0, 0, 0, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rest_overlay.add_child(shade)
	add_child(rest_overlay)

	rest_header = TopHeader.attach(rest_overlay, self, "rest", hover_sound)
	var margin:= MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	if rest_header != null:
		margin.add_theme_constant_override("margin_top", TopHeader.room(rest_header) + 6)
	rest_overlay.add_child(margin)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	rest_box = box
	rest_compact = false
	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	box.add_child(top)
	top.add_child(UI.make_title(L.t("camp.rest.title"), 32))
	var place:= UI.make_label(WorldMap.place_text(), 18)
	place.add_theme_color_override("font_color", SUB_COLOR)
	place.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(place)

	place.visible = rest_header == null
	var spacer:= Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	rest_left_label = UI.make_label("", 26)
	rest_left_label.name = "RestLeft"
	rest_left_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(rest_left_label)
	var sub:= UI.make_label(Settings.guide_t("camp.rest.sub", { "picks": RestSite.picks() }, rest_overlay), 15)
	sub.add_theme_color_override("font_color", SUB_COLOR)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.custom_minimum_size.x = 10
	box.add_child(sub)
	rest_sub_label = sub
	rest_note_label = UI.make_label("", 17)
	rest_note_label.name = "RestNote"
	rest_note_label.add_theme_color_override("font_color", GROW_COLOR)
	rest_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rest_note_label.custom_minimum_size.x = 10
	rest_note_label.add_theme_stylebox_override("normal", UI.text_band())
	box.add_child(rest_note_label)
	var center:= CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(center)
	rest_grid = GridContainer.new()
	rest_grid.name = "RestGrid"
	rest_grid.columns = 3
	rest_grid.add_theme_constant_override("h_separation", REST_TILE_GAP)
	rest_grid.add_theme_constant_override("v_separation", REST_TILE_GAP)
	center.add_child(rest_grid)
	rest_hp_row = GridContainer.new()
	rest_hp_row.name = "RestHp"
	rest_hp_row.add_theme_constant_override("h_separation", 8)
	rest_hp_row.add_theme_constant_override("v_separation", 4)

	rest_hp_row.z_index = 0
	box.add_child(rest_hp_row)
	rest_bottom = HBoxContainer.new()
	rest_bottom.name = "RestBottom"
	rest_bottom.add_theme_constant_override("separation", 10)
	box.add_child(rest_bottom)
	# 新しい画面では、札は野営の画面の「休息地」タブに出す（この板は使わない）
	if CampPartyView.wanted(self):
		rest_overlay.hide()



func _refresh_rest_board() -> void:
	if rest_overlay == null or not is_instance_valid(rest_overlay):
		return
	var left:= RestSite.left(WorldMap.current())
	rest_left_label.text = L.t("camp.rest.left", { "left": left }) if left > 0 else L.t("camp.rest.picked", { "picks": RestSite.picks() })
	rest_left_label.add_theme_color_override("font_color", GOLD_COLOR if left > 0 else SUB_COLOR)
	rest_note_label.text = rest_note
	rest_note_label.visible = rest_note != ""
	_clear_children(rest_grid)

	for id in RestSite.shown(WorldMap.current()):
		rest_grid.add_child(_make_rest_tile(id))
	_fill_rest_hp()
	_clear_children(rest_bottom)
	var hint:= UI.make_label(Settings.guide_t("camp.rest.hint", {}, rest_overlay), 15)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size.x = 10
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hint.add_theme_color_override("font_color", GOLD_COLOR)

	hint.add_theme_stylebox_override("normal", UI.text_band(0.7))
	rest_bottom.add_child(hint)

	if Origins.stat(Run.origin, "raise_dead", 0) > 0 and not DeadBand.NO_BONES_REST:
		var bones_why:= RestSite.block(RestSite.BONES)
		var target:= _bone_target()
		var bones:= _make_action(L.t("camp.rest.bones", { "text": (bones_why if bones_why != "" else L.t("camp.rest.bones_text", { "name": MercTypes.shown_name(target.display_name) })) }), mend_bones, bones_why == "")
		bones.name = "MendBones"
		bones.tooltip_text = RestSite.detail(RestSite.BONES)
		bones.add_theme_font_size_override("font_size", UI.fs(15))
		bones.custom_minimum_size = Vector2(220, 64)
		rest_bottom.add_child(bones)
	var camp_view:= _make_action(L.t("camp.rest.view"), close_rest_board, true)
	camp_view.name = "RestCampView"
	camp_view.add_theme_font_size_override("font_size", UI.fs(15))
	camp_view.custom_minimum_size = Vector2(200, 64)
	rest_bottom.add_child(camp_view)
	var depart:= _make_action(L.t("camp.rest.depart"), depart_from_rest, true)
	depart.name = "RestDepart"
	depart.add_theme_font_size_override("font_size", UI.fs(17))
	depart.custom_minimum_size = Vector2(260, 64)
	for state in ["normal", "hover", "pressed"]:
		depart.add_theme_stylebox_override(state, _glow_style(Color(0.45, 0.62, 0.9), state == "hover"))
	rest_bottom.add_child(depart)
	_fit_rest_board.call_deferred()


var rest_box: VBoxContainer
var rest_sub_label: Label
# 休息地の札を絵なしで小さく出すか（画面に収まらないとき）。
var rest_compact:= false
var rest_fitting:= false


# 休息地の板が画面に収まるように詰める（下の「出発」が押し出されないように）。
# 収まらなければ、札の絵を外す → 上の説明を隠す → 結果の文を 2行までにする、の順に詰める。
func _fit_rest_board() -> void:
	if rest_fitting or rest_box == null or not is_instance_valid(rest_box):
		return
	rest_fitting = true
	for step in 4:
		if not is_inside_tree():
			break
		await get_tree().process_frame
		if not is_instance_valid(rest_box):
			break
		var margin: MarginContainer = rest_box.get_parent()
		# 枠は中身に合わせて伸びるので、画面いっぱいの板の高さと比べる。
		var room: float = rest_overlay.size.y - margin.get_theme_constant("margin_top") - margin.get_theme_constant("margin_bottom")
		if rest_box.get_combined_minimum_size().y <= room + 0.5:
			break
		match step:
			0:
				if not rest_compact:
					rest_compact = true
					_clear_children(rest_grid)
					for id in RestSite.shown(WorldMap.current()):
						rest_grid.add_child(_make_rest_tile(id))
			1:
				rest_sub_label.visible = false
			2:
				rest_note_label.max_lines_visible = 2
				rest_note_label.tooltip_text = rest_note_label.text
	rest_fitting = false



func _fill_rest_hp() -> void:
	if rest_hp_row == null or not is_instance_valid(rest_hp_row):
		return
	_clear_children(rest_hp_row)
	rest_hp_cells = []
	var mercs: Array = Battle.party.filter(func(merc): return not merc.escort)
	rest_hp_row.columns = clampi(mercs.size(), 1, 6)
	for merc: Merc in mercs:
		var cell:= VBoxContainer.new()
		cell.name = "RestHp_%d" % Battle.party.find(merc)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("separation", 1)
		rest_hp_row.add_child(cell)
		var who:= UI.make_label(merc.called(), 14)
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		who.custom_minimum_size.x = 10
		who.clip_text = true
		who.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		who.add_theme_stylebox_override("normal", UI.text_band(0.6))
		cell.add_child(who)
		var bar:= Control.new()
		bar.custom_minimum_size = Vector2(10, 20)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(bar)
		var back:= ColorRect.new()
		back.color = Color(0.12, 0.1, 0.1, 0.9)
		back.set_anchors_preset(Control.PRESET_FULL_RECT)
		bar.add_child(back)
		var ratio: float = clampf(float(merc.hp) / float(maxi(merc.max_hp, 1)), 0.0, 1.0)
		var fill:= ColorRect.new()
		fill.color = Merc.BONE_TINT if merc.undead else Color(0.72, 0.2, 0.2)
		fill.anchor_bottom = 1.0
		fill.anchor_right = ratio
		bar.add_child(fill)
		var gain:= ColorRect.new()
		gain.name = "Gain"
		gain.color = Color(GROW_COLOR, 0.55)
		gain.anchor_bottom = 1.0
		gain.anchor_left = ratio
		gain.anchor_right = ratio
		bar.add_child(gain)
		var number:= UI.make_label("", 13)
		number.name = "Number"
		number.set_anchors_preset(Control.PRESET_FULL_RECT)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number.clip_text = true
		number.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		number.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		number.add_theme_constant_override("outline_size", 4)
		bar.add_child(number)
		rest_hp_cells.append({ "merc": merc, "gain": gain, "number": number })
	_show_rest_hp_gain("")



func _show_rest_hp_gain(mode: String) -> void:
	for cell in rest_hp_cells:
		var merc: Merc = cell["merc"]
		var gain: ColorRect = cell["gain"]
		var number: Label = cell["number"]
		if not is_instance_valid(gain):
			continue
		var amount:= 0
		if mode != "" and not merc.undead and merc.hp < merc.max_hp:
			var percent: int = rest_percent() if mode == "all" else RestSite.one_percent()
			amount = mini(merc.healed((merc.max_hp * percent + 99) / 100), merc.max_hp - merc.hp)
		gain.anchor_right = clampf(float(merc.hp + amount) / float(maxi(merc.max_hp, 1)), 0.0, 1.0)
		gain.offset_right = 0
		var text:= L.t("camp.hp", { "hp": merc.hp, "max_hp": merc.max_hp })
		if merc.undead:
			text += "  " + L.t("camp.rest_hp.undead")
		elif merc.hp >= merc.max_hp:
			text += "  " + L.t("camp.rest_hp.full")
		elif amount > 0:
			text += "  " + L.t("camp.rest_hp.gain", { "gain": amount })
		number.text = text
		number.tooltip_text = text



func _make_rest_tile(id: String) -> Button:
	var why:= RestSite.block(id)
	var done:= why == L.t("rest.block.done")
	var tile:= _make_action("", _press_rest_tile.bind(id), why == "")
	tile.name = "RestTile_" + id
	tile.custom_minimum_size = _rest_tile_size()

	if id == RestSite.REST and why == "":
		tile.mouse_entered.connect(_show_rest_hp_gain.bind("all"))
		tile.mouse_exited.connect(_show_rest_hp_gain.bind(""))
	tile.tooltip_text = "%s\n%s%s" % [L.t(RestSite.NAMES[id]), RestSite.detail(id), "" if why == "" or done else L.t("camp.rest.tile_blocked", { "why": why })]
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.border_color = Color(0.55, 0.85, 0.55) if why == "" else Color(0.35, 0.37, 0.45)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	var lit:= style.duplicate() as StyleBoxFlat
	lit.bg_color = Color(GOLD_COLOR, 0.16)
	lit.border_color = GOLD_COLOR
	lit.set_border_width_all(3)
	for state in ["normal", "pressed", "disabled"]:
		tile.add_theme_stylebox_override(state, style)
	tile.add_theme_stylebox_override("hover", lit if why == "" else style)
	if why != "":
		tile.modulate = Color(1, 1, 1, 0.5)


	var inside:= VBoxContainer.new()
	inside.name = "RestTileInside"
	inside.set_anchors_preset(Control.PRESET_FULL_RECT)
	inside.offset_left = REST_TILE_PAD
	inside.offset_top = REST_TILE_PAD - 4
	inside.offset_right = -REST_TILE_PAD
	inside.offset_bottom = -REST_TILE_PAD
	inside.add_theme_constant_override("separation", 2)
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(inside)
	var picture:= TextureRect.new()
	var icon_id: String = RestSite.ICONS[id]
	picture.texture = load("res://images/%s.png" % icon_id) if icon_id.begins_with("ui/") else Icons.texture(icon_id)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(0, REST_TILE_PICTURE)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.visible = not rest_compact
	inside.add_child(picture)
	var name_label:= _dojo_line(L.t(RestSite.NAMES[id]), 24, Color.WHITE)
	name_label.name = "RestTileName"
	inside.add_child(name_label)
	var line_label:= _dojo_line(RestSite.line(id), 16, Color(0.85, 0.88, 0.95))
	line_label.name = "RestTileLine"
	inside.add_child(line_label)

	var state_label:= _dojo_line("" if done else (why if why != "" else L.t("camp.rest.press")), 14, COST_COLOR if why != "" else SUB_COLOR)
	state_label.name = "RestTileState"
	inside.add_child(state_label)
	_fit_rest_tile(tile, inside)
	if done:
		var stamp:= UI.make_title(L.t("camp.rest.done"), 40)
		stamp.name = "RestDone"
		stamp.add_theme_color_override("font_color", GOLD_COLOR)
		stamp.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		stamp.add_theme_constant_override("outline_size", 6)
		stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stamp.position = Vector2(REST_TILE_SIZE.x - 64, 6)
		stamp.rotation_degrees = 12
		tile.add_child(stamp)
	return tile



func _rest_tile_size() -> Vector2:
	return REST_TILE_SIZE - Vector2(0, REST_TILE_PICTURE + 2) if rest_compact else REST_TILE_SIZE


func _fit_rest_tile(tile: Control, inside: Control) -> void:
	var grow:= func():
		if is_instance_valid(tile) and is_instance_valid(inside):
			tile.custom_minimum_size.y = maxf(_rest_tile_size().y, inside.get_combined_minimum_size().y + REST_TILE_PAD * 2.0 - 4.0)
	inside.minimum_size_changed.connect(grow)
	grow.call_deferred()


func _press_rest_tile(id: String) -> void:
	match id:
		RestSite.REST:
			open_rest_choice()
		RestSite.FORAGE:
			forage()
		RestSite.MEND:
			open_rest_mend()
		_:
			open_rest_pick(id)



func open_rest_board() -> void:
	if rest_overlay == null or not is_instance_valid(rest_overlay):
		return
	Sfx.play("open")
	rest_overlay.show()
	_refresh_rest_board()



func close_rest_board() -> void:
	if rest_overlay != null and is_instance_valid(rest_overlay):
		Sfx.play("close")
		rest_overlay.hide()



func depart_from_rest() -> void:
	if site_kind() == WorldMap.REST and can_use_rest() and RestSite.CHOICES.any(func(id): return RestSite.block(id) == ""):
		ask_confirm(L.t("camp.rest.leave_ask"), [L.t("camp.rest.leave_left", { "left": RestSite.left(WorldMap.current()) })] + ([L.t("camp.rest.leave_ok")] if Settings.guide_long("camp.rest.leave_ok") else []), L.t("camp.rest.leave_yes"), _leave_rest)
		return
	_leave_rest()


func _leave_rest() -> void:

	if rest_overlay != null and is_instance_valid(rest_overlay):
		rest_overlay.hide()
	_on_map_pressed()



func forage() -> void:
	if not can_pick_rest(RestSite.FORAGE):
		return
	_mark_rest(RestSite.FORAGE)
	Run.report = RestSite.forage()
	rest_note = Run.report
	Sfx.play("buy")
	_refresh()
	if not Run.cargo_waiting.is_empty():
		open_cargo_choice()



func talk(merc: Merc, trait_id: String) -> void:
	if not can_pick_rest(RestSite.TALK) or merc not in Battle.party:
		return
	var said:= RestSite.talk(merc, trait_id)
	if said == "":
		return
	_mark_rest(RestSite.TALK)
	Run.report = said
	rest_note = said
	Sfx.play("merit")
	close_rest_pick(false)
	_refresh()



func mend_gear(entry: Dictionary, new_id: String) -> void:
	if not can_pick_rest(RestSite.MEND):
		return
	var old_id: String = entry.get("id", "")
	if not RestSite.mend(entry, new_id):
		return
	_mark_rest(RestSite.MEND)
	var who: Merc = entry.get("merc")
	Run.report = L.t("camp.report.mended", { "who": L.t("camp.report.mended_who", { "name": MercTypes.shown_name(who.display_name) }) if who != null else L.t("camp.report.mended_stash"), "item": Equipment.item_name(old_id), "new_item": Equipment.item_name(new_id) })
	if who != null and not who.can_wear(new_id):
		Run.report += L.t("camp.report.mended_unequipped", { "name": MercTypes.shown_name(who.display_name), "why": Equipment.wear_block_text(new_id) })
	rest_note = Run.report
	Sfx.play("equip")
	close_rest_pick(false)
	_refresh()



func _open_rest_pick_panel(title: String, note: String, lift_hp: bool = false) -> VBoxContainer:
	close_rest_pick(false)
	_lift_rest_hp(lift_hp)
	Sfx.play("open")
	rest_pick_overlay = ColorRect.new()
	rest_pick_overlay.name = "RestPick"
	rest_pick_overlay.color = Color(0, 0, 0, 0.75)
	rest_pick_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	rest_pick_overlay.z_index = 55
	UI.mark_modal(rest_pick_overlay)
	add_child(rest_pick_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	rest_pick_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Color(0.55, 0.85, 0.55)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	var boxless: bool = CampPartyView.wanted(self)
	if boxless:
		# 新しい画面：箱はやめて、後ろをほぼ真っ黒に。上に名前（明朝）と金の線
		# 後ろの札の字が透けて、上の字と重なって見えないように
		rest_pick_overlay.color = Color(0, 0, 0, 0.98)
		var empty:= StyleBoxEmpty.new()
		empty.set_content_margin_all(10)
		panel.add_theme_stylebox_override("panel", empty)
	else:
		panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.custom_minimum_size.x = RestPickView.WIDTH if boxless else REST_PICK_WIDTH
	box.add_theme_constant_override("separation", 14 if boxless else 10)
	panel.add_child(box)
	var title_label:= UI.make_title(title, 34 if boxless else 26)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if boxless:
		UI.use_title_font(title_label)
	box.add_child(title_label)
	if boxless:
		var rule:= Control.new()
		rule.custom_minimum_size = Vector2(RestPickView.WIDTH, 6)
		rule.draw.connect(func(): rule.draw_line(Vector2(RestPickView.WIDTH * 0.25, 3), Vector2(RestPickView.WIDTH * 0.75, 3), OptionsScreen.GOLD_LINE, 1.5))
		box.add_child(rule)
		note = ""
	var note_label:= UI.make_label(note, 15)
	note_label.add_theme_color_override("font_color", SUB_COLOR)
	note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_label.custom_minimum_size.x = 10

	note_label.visible = note != ""
	box.add_child(note_label)
	return box



func _add_rest_pick_buttons(box: VBoxContainer, back: Callable = Callable()) -> void:
	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	if back.is_valid():
		var again:= _make_action(L.t("camp.rest_pick.again"), back, true)
		again.name = "RestPickBack"
		again.custom_minimum_size = Vector2(180, 44)
		row.add_child(again)
	var cancel:= _make_action(L.t("camp.cancel"), close_rest_pick, true)
	cancel.name = "RestPickCancel"
	cancel.custom_minimum_size = Vector2(180, 44)
	row.add_child(cancel)
	if CampPartyView.wanted(self):
		# 新しい画面：「選び直す」は小さな囲い、「やめる」は金の線2本ではさむ
		for button in row.get_children():
			if button is Button:
				var text: String = (button as Button).text
				var press: Callable = back if button.name == "RestPickBack" else close_rest_pick
				var link:= OptionsScreen._link(text, 24 if button.name == "RestPickCancel" else 18, OptionsScreen.INK, hover_sound)
				link.name = button.name
				UI.use_title_font(link)
				link.pressed.connect(press)
				if button.name == "RestPickCancel":
					link.custom_minimum_size = Vector2(260, 52)
					link.alignment = HORIZONTAL_ALIGNMENT_CENTER
					var frame:= Control.new()
					frame.custom_minimum_size = Vector2(260, 58)
					frame.draw.connect(func():
						frame.draw_line(Vector2(0, 1), Vector2(260, 1), OptionsScreen.GOLD_LINE, 1.5)
						frame.draw_line(Vector2(0, 57), Vector2(260, 57), OptionsScreen.GOLD_LINE, 1.5))
					frame.add_child(link)
					link.position = Vector2(0, 3)
					row.add_child(frame)
				else:
					OptionsScreen._box(link)
					link.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					row.add_child(link)
				button.queue_free()



func open_rest_pick(kind: String, merc: Merc = null) -> void:
	if not can_pick_rest(kind):
		return
	if kind == RestSite.TALK and merc != null:
		_open_rest_talk(merc)
		return

	var note_keys:= {
		RestSite.TRAIN: "camp.rest_pick.train_note",
		RestSite.PRUNE: "camp.rest_pick.prune_note",
		RestSite.TALK: "camp.rest_pick.talk_note",
		RestSite.REST: "camp.rest_pick.rest_note",
	}
	var notes:= {}
	if note_keys.has(kind):
		notes[kind] = Settings.guide_t(note_keys[kind], { "one": RestSite.one_percent() })
	var kind_name: String = L.t("camp.rest_choice.one") if kind == RestSite.REST else L.t(RestSite.NAMES[kind])
	var box:= _open_rest_pick_panel(L.t("camp.rest_pick.title", { "kind": kind_name }), notes.get(kind, ""), kind == RestSite.REST)
	var row:= HBoxContainer.new()
	row.name = "RestPickMercs"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", REST_PICK_GAP)
	box.add_child(row)
	for each in Battle.party:
		var reason:= ""
		var line:= ""
		var action:= Callable()
		match kind:
			RestSite.TRAIN:
				reason = RestSite.train_block(each)
				line = L.t("camp.rest_pick.train_line", { "gain": train_merit(each), "amount": each.merit, "needed": each.merit_needed(), "after": each.merit + train_merit(each) }) if each.merit_needed() > 0 else L.t("camp.rest_pick.train_drill", { "gain": train_merit(each) })
				action = train.bind(each)
			RestSite.PRUNE:
				reason = RestSite.prune_block(each)
				line = L.t("camp.rest_pick.cards", { "count": each.card_count() })
				action = func():
					close_rest_pick(false)
					open_prune(each)
			RestSite.TALK:
				reason = RestSite.talk_block(each)
				var bad:= RestSite.bad_traits(each)
				line = L.t("camp.rest_pick.bad", { "count": bad.size() }) if not bad.is_empty() else L.t("camp.rest_pick.add_good", { "count": RestSite.good_count(each), "max": Traits.MAX_GOOD })
				action = open_rest_pick.bind(RestSite.TALK, each)
			RestSite.REST:

				reason = RestSite.one_block(each)
				line = L.t("camp.rest_pick.rest_line", { "gain": mini(each.healed((each.max_hp * RestSite.one_percent() + 99) / 100), each.max_hp - each.hp) })
				action = rest_one.bind(each)
		var extra: Control = RestPickView.extra_for(self, kind, each) if CampPartyView.wanted(self) else null
		row.add_child(_make_rest_merc(each, line, reason, action, extra))
	if CampPartyView.wanted(self):
		row.add_theme_constant_override("separation", 0)
	_add_rest_pick_buttons(box, open_rest_choice if kind == RestSite.REST else Callable())



func _open_rest_talk(merc: Merc) -> void:
	var bad:= RestSite.bad_traits(merc)
	var options: Array = bad if not bad.is_empty() else RestSite.talk_offers(merc)
	var box:= _open_rest_pick_panel(L.t("camp.talk.title", { "name": merc.called() }),
		L.t("camp.talk.drop") if not bad.is_empty() else L.t("camp.talk.add", { "max": Traits.MAX_GOOD }) + L.t("camp.pick.final"))
	var now:= HBoxContainer.new()
	now.add_theme_constant_override("separation", 6)
	box.add_child(now)
	var now_label:= UI.make_label(L.t("camp.talk.now") if not merc.traits.is_empty() else L.t("camp.talk.now_none"), 15)
	now_label.add_theme_color_override("font_color", SUB_COLOR)
	now.add_child(now_label)
	for chip in Traits.chips(merc.traits, 24):
		now.add_child(chip)
	var row:= HBoxContainer.new()
	row.name = "RestTalkOptions"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var width: int = (REST_PICK_WIDTH - 12 * 2) / 3
	for id in options:
		var good: bool = Traits.TRAITS[id]["good"]
		var tile:= _make_rest_option(Traits.chips([id], 34)[0], L.t("camp.talk.option", { "trait": Traits.trait_name(id), "action": L.t("camp.talk.add_word") if good else L.t("camp.talk.drop_word") }),
			Traits.trait_text(id), Traits.GOOD_COLOR if good else Traits.BAD_COLOR, talk.bind(merc, id), width)
		tile.name = "RestTalk_" + id
		row.add_child(tile)

	if bad.is_empty():
		_mark_rest_final()
		return
	_add_rest_pick_buttons(box, open_rest_pick.bind(RestSite.TALK))



func open_rest_mend(entry: Dictionary = {}) -> void:
	if not can_pick_rest(RestSite.MEND):
		return
	if not entry.is_empty():
		var offers:= RestSite.mend_offers(entry["id"])
		var who: Merc = entry.get("merc")
		var box:= _open_rest_pick_panel(L.t("camp.mend.title", { "item": Equipment.item_name(entry["id"]), "who": MercTypes.shown_name(who.display_name) if who != null else L.t("camp.mend.stash") }),
			L.t("camp.mend.note", { "kind": RestSite.kind_name(entry["id"]), "v2": L.t("camp.mend.worn") if who != null else "" }) + L.t("camp.pick.final"))
		box.add_child(_mend_party_line())
		var row:= HBoxContainer.new()
		row.name = "RestMendOffers"
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var width: int = (REST_PICK_WIDTH - 12 * 2) / 3
		for id in offers:
			# 候補の効果（特別な効果まで）を札に書く
			var tile:= _make_rest_option(Grades.item_chip(id, 40), Equipment.item_name(id), (CampPartyView._gear_tag_text(String(id)) + " " + CampPartyView._gear_effect_text(String(id), CampPartyView._gear_tag_text(String(id)))).strip_edges() + "\n" + mend_wearers(String(id)), Grades.COLORS[Grades.of_item(id)],
				mend_gear.bind(entry, id), width)
			tile.name = "RestMend_" + id
			tile.tooltip_text = Equipment.describe_with_flavor(id)
			row.add_child(tile)

		_mark_rest_final()
		return
	var box:= _open_rest_pick_panel(L.t("camp.mend.pick_title"), L.t("camp.mend.pick_note"))
	var targets:= RestSite.mend_targets()
	box.add_child(_mend_party_line())
	var scroll:= ScrollContainer.new()
	scroll.name = "RestMendScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var flow:= HFlowContainer.new()
	flow.name = "RestMendTargets"
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation", REST_PICK_GAP)
	flow.add_theme_constant_override("v_separation", REST_PICK_GAP)
	scroll.add_child(flow)
	var per_row:= 4
	var width: int = (REST_PICK_WIDTH - 16 - REST_PICK_GAP * (per_row - 1)) / per_row
	var rows: int = maxi((targets.size() + per_row - 1) / per_row, 1)
	scroll.custom_minimum_size = Vector2(REST_PICK_WIDTH, mini(rows, 3) * (REST_MEND_HEIGHT + REST_PICK_GAP)) if not CampPartyView.wanted(self) else Vector2(REST_PICK_WIDTH, 340)
	box.add_child(scroll)
	if targets.is_empty():
		box.add_child(UI.make_label(L.t("camp.mend.none"), 16))
	for entry_here in targets:
		var who: Merc = entry_here["merc"]
		var tile:= _make_rest_option(Grades.item_chip(entry_here["id"], 36), Equipment.item_name(entry_here["id"]),
			(("" if CampPartyView.wanted(self) else entry_here["block"]) if entry_here["block"] != "" else L.t("camp.mend.tile_line", { "who": MercTypes.shown_name(who.display_name) if who != null else L.t("camp.mend.stash"), "kind": RestSite.kind_name(entry_here["id"]) })) \
				+ ("\n" if entry_here["block"] == "" or not CampPartyView.wanted(self) else "") + CampPartyView._gear_effect_text(String(entry_here["id"]), CampPartyView._gear_tag_text(String(entry_here["id"]))),
			Grades.COLORS[Grades.of_item(entry_here["id"])], open_rest_mend.bind(entry_here), width, entry_here["block"])
		# 新しい画面の札は高さ 330（説明まで入る）。縮めると説明が切れる
		if not CampPartyView.wanted(self):
			tile.custom_minimum_size.y = REST_MEND_HEIGHT
		tile.name = "RestMendTarget_%d" % targets.find(entry_here)
		tile.tooltip_text = "%s\n%s" % [Equipment.describe(entry_here["id"]), L.t("camp.mend.owner", { "name": MercTypes.shown_name(who.display_name) }) if who != null else L.t("camp.mend.in_stash")]
		flow.add_child(tile)
	_add_rest_pick_buttons(box)



const REST_MEND_HEIGHT:= 150


# 手入れ：この装備を、団の誰が持てる（着られる）か
func mend_wearers(id: String) -> String:
	var names: PackedStringArray = []
	for merc in Battle.party:
		if merc.can_wear(id):
			names.append(MercTypes.shown_name(merc.display_name))
	if names.is_empty():
		return L.t("camp.mend.wearers_none")
	return L.t("camp.mend.wearers", { "names": L.t("fitting.sep.dot").join(names) })


# 手入れ：今の団の顔ぶれ（名前と系統）。系統しだいで持てない装備があるので
# 1人ずつ別の字にして、名前の途中では折り返さない
func _mend_party_line() -> Control:
	var flow:= HFlowContainer.new()
	flow.name = "RestMendParty"
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 20)
	for merc in Battle.party:
		var label:= UI.make_label("%s（%s）" % [MercTypes.shown_name(merc.display_name), Paths.path_name(merc.effective_path()) if Paths.PATHS.has(merc.effective_path()) else merc.job_name], 15)
		label.add_theme_color_override("font_color", Color(0.85, 0.82, 0.72))
		flow.add_child(label)
	return flow



func _make_rest_option(icon: Control, title: String, text: String, color: Color, on_pick: Callable, width: int, reason: String = "") -> Button:
	if CampPartyView.wanted(self):
		return RestPickView.option_tile(self, icon, title, text, color, on_pick, width, reason)
	var tile:= _make_action("", on_pick, reason == "")

	tile.custom_minimum_size = Vector2(width, 146)
	tile.tooltip_text = "%s\n%s" % [title, text]
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.border_color = Color(color, 0.8)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	var lit:= style.duplicate() as StyleBoxFlat
	lit.bg_color = Color(GOLD_COLOR, 0.16)
	lit.border_color = GOLD_COLOR
	for state in ["normal", "pressed", "disabled"]:
		tile.add_theme_stylebox_override(state, style)
	tile.add_theme_stylebox_override("hover", lit)
	if reason != "":
		tile.modulate = Color(1, 1, 1, 0.45)
	var inside:= VBoxContainer.new()
	inside.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		inside.set("offset_" + side, 8 if side in ["left", "top"] else -8)
	inside.add_theme_constant_override("separation", 2)
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(inside)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in icon.find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(icon)
	inside.add_child(_dojo_line(title, 17, color))
	var line:= UI.make_label(text, 13)
	line.add_theme_color_override("font_color", COST_COLOR if reason != "" else Color(0.85, 0.88, 0.95))
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.x = 10
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	line.clip_text = true
	line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(line)
	return tile



func _make_rest_merc(merc: Merc, line: String, reason: String, on_pick: Callable, extra: Control = null) -> Button:
	if CampPartyView.wanted(self):
		return RestPickView.merc_tile(self, merc, line, reason, on_pick, extra)
	var card:= _make_action("", on_pick, reason == "")
	card.name = "RestMerc_%d" % Battle.party.find(merc)
	var width: int = (REST_PICK_WIDTH - REST_PICK_GAP * 4) / 5
	card.custom_minimum_size = Vector2(width, 168)
	card.tooltip_text = L.t("camp.rest_merc.tip", { "called": merc.called(), "job": merc.job_name, "tier": merc.tier, "line": MercTypes.line_name(merc.line()), "text": reason if reason != "" else line })
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.border_color = Color(0.35, 0.37, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	var lit:= style.duplicate() as StyleBoxFlat
	lit.bg_color = Color(GOLD_COLOR, 0.18)
	lit.border_color = GOLD_COLOR
	lit.set_border_width_all(3)
	for state in ["normal", "pressed", "disabled"]:
		card.add_theme_stylebox_override(state, style)
	card.add_theme_stylebox_override("hover", lit)
	if reason != "":
		card.modulate = Color(1, 1, 1, 0.45)
	var inside:= VBoxContainer.new()
	inside.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		inside.set("offset_" + side, 6 if side in ["left", "top"] else -6)
	inside.add_theme_constant_override("separation", 1)
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(inside)
	var face:= TextureRect.new()
	face.texture = merc.image
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(0, 64)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(face)
	var rest_name:= _dojo_line(merc.called(), 14, Color.WHITE)
	_fit_name_lines(rest_name, width - 12, 14)
	inside.add_child(rest_name)
	inside.add_child(_dojo_line("%s ★%d" % [merc.job_name, merc.tier], 12, SUB_COLOR))
	var hp_label:= _dojo_line(L.t("camp.hp", { "hp": merc.hp, "max_hp": merc.max_hp }), 12, SUB_COLOR)
	inside.add_child(hp_label)
	_tile_traits(inside, merc)
	var note:= _dojo_line(reason if reason != "" else line, 12, COST_COLOR if reason != "" else GOLD_COLOR)
	note.name = "RestMercNote"
	inside.add_child(note)
	_fit_tile_height(card, inside)

	MercPick.attach(card, merc, self, hover_sound)
	return card



func _lift_rest_hp(on: bool) -> void:
	if rest_hp_row != null and is_instance_valid(rest_hp_row):
		rest_hp_row.z_index = 56 if on else 0



func _mark_rest_final() -> void:
	if rest_pick_overlay != null and is_instance_valid(rest_pick_overlay):
		rest_pick_overlay.set_meta("final", true)



func rest_pick_final() -> bool:
	return rest_pick_overlay != null and is_instance_valid(rest_pick_overlay) and rest_pick_overlay.get_meta("final", false)


func close_rest_pick(sound: bool = true) -> void:
	_show_rest_hp_gain("")
	_lift_rest_hp(false)
	if rest_pick_overlay != null and is_instance_valid(rest_pick_overlay):
		if sound:
			Sfx.play("close")
		rest_pick_overlay.queue_free()
	rest_pick_overlay = null



func dismiss(merc: Merc) -> void:
	if Battle.party.size() <= 1 or merc.keystone:
		return

	if not merc.fitted_cards().is_empty() and dismiss_warned != merc:
		dismiss_warned = merc
		_refresh()
		depart_hint.text = L.t("camp.dismiss.fit_warning", { "name": MercTypes.shown_name(merc.display_name), "list": L.t("camp.sep").join(merc.fitted_cards().map(func(pair): return L.t("camp.fitted_pair", { "card": pair[0], "fitting": Fittings.fitting_name(pair[1]) }))) })
		depart_hint.add_theme_color_override("font_color", Color(1.0, 0.55, 0.4))
		return
	dismiss_warned = null

	# 武器と鎧の両方を荷物へ戻す（前は片方だけで、もう片方が消えていた）
	unequip_both(merc)
	Tally.note_left(merc)
	Battle.party.erase(merc)
	Sfx.play("dismiss")
	Run.eligible.erase(merc)
	_refresh()



func hire_percent(merc: Merc) -> int:
	return Traits.hire_percent(merc.traits, Backgrounds.stat(merc.background, "hire_percent"))


func hire_cost(merc: Merc) -> int:


	return Run.with_credit(Tavern.normal_cost(merc))




func wage_shortfall_after_hire(merc: Merc) -> int:
	if Run.first_camp or Run.skip_wages:
		return 0

	return maxi(Run.wages(Battle.party + [merc]) - (Run.gold - hire_cost(merc) + Run.debt_limit()), 0)



func _on_hire_pressed(index: int) -> void:
	var merc: Merc = recruits[index]
	hire_warned = -1
	if merc != null and wage_shortfall_after_hire(merc) > 0:
		var cost:= hire_cost(merc)
		var due: int = Run.wages(Battle.party + [merc])
		ask_confirm(L.t("camp.hire.cant_pay"), [
			L.t("camp.hire.cost_line", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name, "stars": "★".repeat(merc.tier), "cost": cost }),
			L.t("camp.hire.after_line", { "gold": Run.gold_text(Run.gold - cost), "due": due, "limit": Run.debt_limit(), "short": due - (Run.gold - cost) - Run.debt_limit() }),
			L.t("camp.hire.no_wages"),
			L.t("camp.hire.sure")], L.t("camp.hire.yes"), hire.bind(index))
		return
	hire(index)



func ask_dismiss(merc: Merc) -> void:
	if Battle.party.size() <= 1 or merc.keystone:
		return
	var lines:= [L.t("camp.dismiss.line", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name, "stars": "★".repeat(merc.tier) }),
		L.t("camp.dismiss.gear_back", { "wages": (Run.wages(Battle.party) - Run.wages(Battle.party.filter(func(one): return one != merc))) })]
	if not merc.fitted_cards().is_empty():
		lines.append(L.t("camp.dismiss.fits_lost", { "list": L.t("camp.sep").join(
			merc.fitted_cards().map(func(pair): return L.t("camp.fitted_pair", { "card": pair[0], "fitting": Fittings.fitting_name(pair[1]) }))) }))

	var formation_loss:= Battle.formation_change(Supplies.party_count(), Supplies.party_count() - 1)
	if formation_loss != "":
		lines.append(L.t("camp.dismiss.formation", { "loss": formation_loss }))
	lines.append(L.t("camp.dismiss.sure"))
	ask_confirm(L.t("camp.dismiss.ask", { "name": MercTypes.shown_name(merc.display_name) }), lines, L.t("camp.dismiss.yes"), func():

		dismiss_warned = merc
		dismiss(merc))



func ask_confirm(title: String, lines: Array, yes_text: String, on_yes: Callable, no_text: String = "", on_no: Callable = Callable()) -> void:
	close_confirm()
	Sfx.play("open")
	confirm_yes = on_yes
	confirm_no = on_no
	confirm_overlay = ColorRect.new()
	confirm_overlay.color = Color(0, 0, 0, 0.75)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = COST_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head:= UI.make_label(title, 26)
	head.add_theme_color_override("font_color", COST_COLOR)
	box.add_child(head)
	confirm_text = "%s\n%s" % [title, "\n".join(lines)]

	var body: Control = Icons.rich_label("\n".join(lines), 17) if Icons.has_gold("\n".join(lines)) else UI.make_label("\n".join(lines), 17)
	if body is Label:
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 620
	box.add_child(body)
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	box.add_child(buttons)
	var no_button:= UI.make_button(no_text if no_text != "" else L.t("camp.cancel"), hover_sound)
	no_button.name = "ConfirmNo"
	no_button.custom_minimum_size = Vector2(200, 52)
	no_button.pressed.connect(answer_confirm.bind(false))
	buttons.add_child(no_button)
	var yes_button:= UI.make_button(yes_text, hover_sound)
	yes_button.name = "ConfirmYes"
	yes_button.custom_minimum_size = Vector2(200, 52)
	yes_button.add_theme_color_override("font_color", COST_COLOR)
	yes_button.pressed.connect(answer_confirm.bind(true))
	buttons.add_child(yes_button)



var ransom_overlay: ColorRect
func show_ransom_note() -> void:
	var note:= Run.ransom_note
	Run.ransom_note = ""
	if note == "":
		return
	Sfx.play("buy")
	ransom_overlay = ColorRect.new()
	ransom_overlay.name = "RansomNote"
	ransom_overlay.color = Color(0, 0, 0, 0.6)
	ransom_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	ransom_overlay.z_index = 56
	UI.mark_modal(ransom_overlay)
	add_child(ransom_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ransom_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Surrender.COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var has_ransom:= note.contains(L.t("camp.ransom_word"))
	var has_trophy:= note.contains(L.t("camp.trophy_word"))
	var heading:= L.t("camp.ransom.both") if has_ransom and has_trophy else (L.t("camp.ransom.trophy") if has_trophy else L.t("camp.ransom.ransom"))

	if not has_ransom and not has_trophy and not Market.benno_last.is_empty():
		heading = L.t("n410.benno.heading")
	box.add_child(Icons.line(Icons.chip(Surrender.FLAG_ICON if has_ransom else FactionSpoils.ICONS[FactionSpoils.GREENSKIN], heading, "", 30), heading, 26, Surrender.COLOR))
	var body:= Icons.rich_label(note, 18, Color.WHITE, false)
	body.name = "RansomText"
	body.fit_content = true
	body.custom_minimum_size.x = 520
	box.add_child(body)
	var ok:= UI.make_button(L.t("camp.ransom.take"), hover_sound)
	ok.name = "RansomOk"
	ok.custom_minimum_size = Vector2(200, 48)
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(close_ransom_note)
	box.add_child(ok)


func close_ransom_note() -> void:
	if ransom_overlay != null and is_instance_valid(ransom_overlay):
		ransom_overlay.queue_free()
	ransom_overlay = null
	Sfx.play("close")
	_refresh()




var cargo_overlay: ColorRect
func open_cargo_choice() -> void:
	close_cargo_choice()
	if Run.cargo_waiting.is_empty():
		return
	Sfx.play("open")
	var entry: Dictionary = Run.cargo_waiting[0]
	cargo_overlay = ColorRect.new()
	cargo_overlay.name = "CargoChoice"
	cargo_overlay.color = Color(0, 0, 0, 0.75)
	cargo_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	cargo_overlay.z_index = 55
	UI.mark_modal(cargo_overlay)
	add_child(cargo_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	cargo_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Trade.COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size.x = 640
	panel.add_child(box)
	var head:= UI.make_label(L.t("camp.cargo.full", { "used": Trade.used(), "capacity": Trade.capacity() }), 26)
	head.add_theme_color_override("font_color", Trade.COLOR)
	box.add_child(head)
	var found:= HBoxContainer.new()
	found.add_theme_constant_override("separation", 10)
	box.add_child(found)
	found.add_child(Trade.chip(entry["id"], 40, entry))

	var found_label:= UI.make_label(L.t("camp.cargo.found", { "good": Trade.good_name(entry["id"]), "origin": Trade.origin_line(entry), "more": L.t("camp.cargo.waiting", { "count": (Run.cargo_waiting.size() - 1) }) if Run.cargo_waiting.size() > 1 else "" }), 17)
	found_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	found_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	found_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.avoid_orphan(found_label, 15)
	found.add_child(found_label)
	box.add_child(_make_heading(L.t("camp.cargo.swap_head")))
	var swaps:= HFlowContainer.new()
	swaps.name = "CargoSwaps"
	swaps.add_theme_constant_override("h_separation", 10)
	swaps.add_theme_constant_override("v_separation", 8)
	box.add_child(swaps)
	for stack in Trade.stacks():
		var held: Dictionary = stack[0]

		var swap_button:= _make_action(L.t("camp.cargo.sell", { "good": Trade.good_name(held["id"]), "act": WorldMap.act_name(int(held.get("act", 0))), "gold": Trade.sell_price(held) }), func():
			_settle_cargo(Run.cargo.find(held)), true)
		swap_button.icon = Icons.texture(held["id"])
		swap_button.add_theme_constant_override("icon_max_width", 24)
		swap_button.tooltip_text = Trade.origin_line(held) + ("\n" + Trade.price_note(held) if Trade.price_note(held) != "" else "")
		swaps.add_child(swap_button)
	var drop_button:= _make_action(L.t("camp.cargo.sell_found", { "gold": Trade.sell_price(entry) }), _settle_cargo.bind(-1), true)
	drop_button.tooltip_text = Trade.price_note(entry)
	drop_button.name = "CargoDrop"
	drop_button.custom_minimum_size = Vector2(260, 46)
	drop_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	drop_button.add_theme_color_override("font_color", GOLD_COLOR)
	box.add_child(drop_button)


func _settle_cargo(replace: int) -> void:
	Trade.settle_waiting_sell(replace)
	SaveGame.save("camp")
	if Run.cargo_waiting.is_empty():
		close_cargo_choice()
		_refresh()
	else:
		open_cargo_choice()


func close_cargo_choice() -> void:
	if cargo_overlay != null and is_instance_valid(cargo_overlay):
		cargo_overlay.queue_free()
	cargo_overlay = null



func answer_confirm(yes: bool) -> void:
	var todo:= confirm_yes
	var back:= confirm_no
	close_confirm()
	if not yes:
		Sfx.play("close")
		if back.is_valid():
			back.call()
	if yes and todo.is_valid():
		todo.call()


func close_confirm() -> void:
	if confirm_overlay != null and is_instance_valid(confirm_overlay):
		confirm_overlay.queue_free()
	confirm_overlay = null
	confirm_yes = Callable()
	confirm_no = Callable()



func hire(index: int) -> void:
	var merc: Merc = recruits[index]
	if merc == null or Battle.party.size() + Quests.lent_count() >= Run.max_party() or not Run.can_afford(hire_cost(merc)) or Vows.join_block(merc) != "":
		return
	Run.spend("hire", hire_cost(merc))
	Battle.party.append(merc)

	merc.history["joined"] = WorldMap.story_where()
	recruits[index] = null
	Sfx.play("hire")

	Chatter.say_out(self, merc, "hired")
	Guide.did(self, "hire")
	_refresh()



func reroll() -> void:
	if not Run.can_afford(reroll_cost()) or Run.first_camp:
		return
	Run.spend("hire", reroll_cost())
	var was_free: bool = Run.camp_state.get("free_rerolls", 0) > 0
	var free_left: int = maxi(Run.camp_state.get("free_rerolls", 0) - 1, 0)
	_roll_recruits()
	Sfx.play("reroll")
	Run.camp_state["recruits"] = recruits
	Run.camp_state["free_rerolls"] = free_left

	if not was_free:
		Run.camp_state["rerolls"] = int(Run.camp_state.get("rerolls", 0)) + 1
	_refresh()




func use_recruit_item() -> void:
	var id:= Consumables.item_for(Consumables.RECRUIT)
	if Consumables.reroll_block(Consumables.RECRUIT) != "" or not Consumables.spend(id):
		Sfx.play("deny")
		return
	var taken: Array = Battle.party.map(func(merc): return merc.display_name)
	var size:= recruits.size()
	recruits.clear()
	for i in size:
		var merc:= Consumables.good_recruit(taken)
		taken.append(merc.display_name)
		recruits.append(merc)
	Run.camp_state["recruits"] = recruits
	Sfx.play("reroll")
	_refresh()



func _make_item_button(id: String, on_pressed: Callable, block: String) -> Button:
	var button:= _make_action(L.t("camp.consumable.use", { "item": Consumables.item_name(id), "count": Consumables.count(id) }), on_pressed, block == "")
	button.name = "UseItem_%s" % Consumables.use_place(id)
	button.tooltip_text = L.t("camp.consumable.tip", { "item": Consumables.item_name(id), "text": Consumables.text(id), "why": L.t("camp.consumable.blocked") + block if block != "" else "" })
	button.add_theme_color_override("font_color", Consumables.COLOR)
	_set_button_icon(button, id, 26)
	button.custom_minimum_size.y = 40
	return button




func _fill_reroll_box(box: HBoxContainer) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	var place: String = { "tavern": Consumables.TAVERN, "buy": Consumables.SHOP, "dojo": Consumables.DOJO }.get(store_tab, "")
	box.visible = false
	if place == "":
		return
	var block:= Consumables.reroll_block(place)
	if Consumables.has_supply(place):
		var supply_id:= Consumables.supply_of(place)
		var left:= Consumables.free_left(place)
		var free_text:= L.t("camp.free_swap.button", { "supply": Supplies.supply_name(supply_id), "left": left }) if left > 0 else L.t("camp.free_swap.used", { "supply": Supplies.supply_name(supply_id) })
		var free_button:= _make_action(free_text, use_store_reroll.bind(place, true), left > 0 and block == "")
		free_button.name = "FreeReroll_%s" % place
		free_button.tooltip_text = L.t("camp.free_swap.tip", { "supply": Supplies.supply_name(supply_id), "text": Supplies.text_of(supply_id), "why": L.t("camp.consumable.blocked") + block if block != "" and left > 0 else "" })
		_set_button_icon(free_button, supply_id, 26)
		free_button.custom_minimum_size.y = 40
		if left <= 0:
			free_button.modulate = Color(1, 1, 1, 0.55)
		box.add_child(free_button)
	var id:= Consumables.item_for(place)
	if Consumables.count(id) > 0:
		box.add_child(_make_item_button(id, use_store_reroll.bind(place, false), block))
	# 新しい画面：募兵の触れ書きは町の酒場で使う（良い素質の候補に入れ替え）
	var bill:= Consumables.item_for(Consumables.RECRUIT)
	if place == Consumables.TAVERN and Admin.new_ui() and Consumables.count(bill) > 0:
		box.add_child(_make_item_button(bill, func():
			if not Consumables.use_muster_at_tavern():
				Sfx.play("deny")
				return
			_refresh_store()
			if store_info != null:
				store_info.text = L.t("camp.swapped.tavern")
			_refresh(), block))
	box.visible = box.get_child_count() > 0



func use_store_reroll(place: String, free: bool) -> void:
	var done: bool = Consumables.use_free(place) if free else Consumables.use_item(place)
	if not done:
		Sfx.play("deny")
		return
	_refresh_store()
	if store_info != null:
		store_info.text = { Consumables.TAVERN: L.t("camp.swapped.tavern"), Consumables.SHOP: L.t("camp.swapped.shop"), Consumables.DOJO: L.t("camp.swapped.dojo") }.get(place, "")
	_refresh()



func _roll_offers() -> void:
	_roll_recruits()

	Run.camp_state = { "recruits": recruits, "free_rerolls": Supplies.stat("free_reroll") }






func merchant_here() -> bool:
	return site_kind() == WorldMap.TOWN



func shop_here() -> bool:
	return merchant_here() or Market.merchant_open()


# 野営の雇用の候補の数（難しさで上限がある。Run.hire_limit）。
static func recruit_count() -> int:
	var limit:= Run.hire_limit()
	return mini(RECRUIT_COUNT, limit) if limit > 0 else RECRUIT_COUNT


func _roll_recruits() -> void:

	# 野営（町や村ではない所）では雇えない
	if Run.first_camp or Run.place != "site":
		recruits.clear()
		return
	var taken:= []
	for merc in Battle.party:
		taken.append(merc.display_name)
	recruits.clear()


	for i in recruit_count() + Equipment.party_stat("recruit_extra"):
		var merc:= MercTypes.make_recruit(taken)
		taken.append(merc.display_name)
		recruits.append(merc)




func move_forward(merc: Merc) -> void:
	var index:= Battle.party.find(merc)
	if index <= 0:
		return
	Battle.party[index] = Battle.party[index - 1]
	Battle.party[index - 1] = merc
	Sfx.play("swap")
	_refresh()



func wages_due() -> int:
	return Run.wages_due()



func can_pay_wages() -> bool:
	return Run.can_pay_wages()



func merit_heir() -> Merc:
	return Run.merit_heir()



func leftover_text() -> String:
	var plan:= Run.leftover_plan()
	if plan["gives"].is_empty():
		return L.t("camp.leftover.carry", { "amount": Run.free_merit })
	if plan["rest"] > 0:
		return L.t("camp.leftover.split_rest", { "amount": Run.free_merit, "rest": plan["rest"] })
	return L.t("camp.leftover.split", { "amount": Run.free_merit })







func promotable_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for merc in Battle.party:
		if merc.can_promote() or merc.can_drill():
			names.append(MercTypes.shown_name(merc.display_name))
	return names




func _on_map_pressed() -> void:
	if not promotable_names().is_empty() and not promotion_warned:
		promotion_warned = true
		_refresh()
		return

	if Run.merit_pending() and Run.merit_warn_enabled:
		ask_confirm(L.t("camp.merit_warn.title"), [L.t("camp.merit_warn.text", { "amount": Run.free_merit })], L.t("camp.merit_warn.go"), open_map,
			L.t("camp.merit_warn.back"), back_to_give)
		return
	open_map()



func back_to_give() -> void:
	if rest_overlay != null and is_instance_valid(rest_overlay):
		rest_overlay.hide()
	show_page("party")
	_show_merit_glow.call_deferred()


func _show_merit_glow() -> void:
	var glow:= find_child("MeritGlow", true, false)
	if glow == null:
		return
	var above:= glow.get_parent()
	while above != null:
		if above is ScrollContainer:
			(above as ScrollContainer).ensure_control_visible(glow.get_parent())
			break
		above = above.get_parent()



func open_map() -> void:
	if edict_waiting():
		_show_waiting_edict()
		return

	if Endless.active():
		Endless.depart()
		SaveGame.save("departed")
		left_for_map = true
		if get_tree().current_scene == self:
			SceneSwap.go(get_tree(), UI.BATTLE_SCENE)
		return


	if Run.loan_overdue and not Battle.party.is_empty():
		Run.pending_event = Events.make("loan_due", Battle.party, Battle.stage)
		Run.place = "event"
		SaveGame.save("departed")
		left_for_map = true
		if get_tree().current_scene == self:
			SceneSwap.go(get_tree(), UI.EVENT_SCENE)
		return
	if Run.collector_on_depart() and not Battle.party.is_empty():
		# 日当は、限度を越えてもいったん払う（差し押さえ・引き渡しで限度の内まで戻す）
		Run.pay_wages()
		Run.wages_prepaid = true
		Run.collector_visits += 1
		Run.pending_event = Events.make("collector", Battle.party, Battle.stage)
		Run.place = "event"
		SaveGame.save("departed")
		left_for_map = true
		if get_tree().current_scene == self:
			SceneSwap.go(get_tree(), UI.EVENT_SCENE)
		return
	Run.place = "map"
	SaveGame.save("map")
	left_for_map = true

	if get_tree().current_scene == self:
		SceneSwap.go(get_tree(), UI.MAP_SCENE)




func _build_ui() -> void:
	theme = UI.make_theme()
	add_child(UI.make_background(scenery_id()))


	top_header = TopHeader.attach(self, self, { WorldMap.TOWN: "town", WorldMap.REST: "rest" }.get(site_kind(), "camp"), hover_sound)
	var margin:= MarginContainer.new()

	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)

	var safe:= UI.safe_margins(get_viewport())
	for side in [["left", safe.position.x], ["top", safe.position.y], ["right", safe.size.x], ["bottom", safe.size.y]]:
		margin.add_theme_constant_override("margin_" + side[0], int(8 + side[1]))
	if top_header != null:
		margin.add_theme_constant_override("margin_top", TopHeader.room(top_header) + 2)
		child_entered_tree.connect(_on_child_for_header)
	add_child(margin)
	screen_margin = margin
	UI.guard_screen(margin)
	if not get_viewport().size_changed.is_connected(_fit_quest_labels):
		get_viewport().size_changed.connect(_fit_quest_labels)
	var root:= VBoxContainer.new()

	root.add_theme_constant_override("separation", 4)
	margin.add_child(root)








	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 5)
	root.add_child(top)

	var options_button:= OptionsMenu.make_open_button(hover_sound)
	options_button.pressed.connect(open_options)
	top.add_child(options_button)
	var heading_text:= L.t("camp.heading", { "kind": { WorldMap.TOWN: L.t("camp.head.town"), WorldMap.REST: L.t("camp.head.rest") }.get(site_kind(), L.t("camp.head.camp")), "place": WorldMap.place_text() })

	if Endless.active():
		heading_text = L.t("endless.camp_heading", { "title": Endless.title() })
	if Run.difficulty > 0:
		heading_text += L.t("camp.heading_hardship", { "level": Run.difficulty })
	var heading:= UI.make_label(heading_text, 20)
	heading.name = "Heading"

	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	heading.custom_minimum_size.x = 140
	heading.tooltip_text = heading_text
	heading.mouse_filter = Control.MOUSE_FILTER_STOP
	UI.fit_text(heading, 20, 14)
	top.add_child(heading)

	merchant_button = _make_icon_button(MERCHANT_ICON, GOLD_COLOR)
	merchant_button.text = L.t("camp.merchant")

	merchant_button.pressed.connect(func(): open_store("buy" if shop_here() else "smith"))
	top.add_child(merchant_button)
	_pulse(merchant_button)


	gear_button = _make_icon_button(GEAR_ICON, Color(0.45, 0.62, 0.9))
	gear_button.pressed.connect(_open_gear)
	top.add_child(gear_button)

	fit_button = UI.make_button("", hover_sound)
	fit_button.add_theme_font_size_override("font_size", UI.fs(14))
	_set_button_icon(fit_button, "fitting")
	fit_button.name = "FitButton"
	fit_button.pressed.connect(open_fittings)
	top.add_child(fit_button)

	pack_button = UI.make_button("", hover_sound)
	pack_button.name = "PackButton"
	pack_button.add_theme_font_size_override("font_size", UI.fs(14))
	_set_button_icon(pack_button, "pack")
	pack_button.pressed.connect(open_fittings.bind("pack"))
	top.add_child(pack_button)

	var deck_button:= UI.make_button(L.t("camp.deck"), hover_sound)
	deck_button.add_theme_font_size_override("font_size", UI.fs(14))
	deck_button.tooltip_text = L.t("camp.deck_tip")
	_set_button_icon(deck_button, "deck")
	deck_button.pressed.connect(open_deck)
	top.add_child(deck_button)


	calamity_button = UI.make_button(_calamity_short(), hover_sound)
	calamity_button.name = "CalamityButton"
	calamity_button.add_theme_font_size_override("font_size", UI.fs(14))
	calamity_button.add_theme_constant_override("line_spacing", -2)
	calamity_button.tooltip_text = "%s\n%s\n%s" % [Calamities.calamity_name(Run.calamity), _calamity_countdown(), L.t("camp.calamity_tip")]
	_set_button_icon(calamity_button, "ui/calamity", 24)
	calamity_button.pressed.connect(_open_calamity.bind(false))
	top.add_child(calamity_button)

	calamity_button.visible = not Endless.active()


	if Dev.active():
		top.add_child(_make_dev_fold())
	elif Dev.available():
		var event_button:= UI.make_button("イベント", hover_sound)
		event_button.tooltip_text = "開発者用: イベントを順に見る。"
		event_button.add_theme_font_size_override("font_size", UI.fs(14))
		event_button.pressed.connect(_dev_show_event)
		top.add_child(event_button)

	var wager_chip:= Wager.make_chip(self)
	if wager_chip != null:
		top.add_child(wager_chip)

	var soul_button:= SoulMenu.make_button(self)
	if soul_button != null:
		top.add_child(soul_button)
	var top_gap:= Control.new()
	top.add_child(top_gap)

	var help_button:= Guide.help_button(self, "camp")
	help_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(help_button)


	if top_header != null:
		for gone in [options_button, heading, deck_button, top_gap, calamity_button]:
			top.remove_child(gone)
			gone.queue_free()
		calamity_button = top_header.calamity_button
		top.remove_child(help_button)
		top_header.add_extra(help_button)



	var top_shrinkables: Array = []
	for top_button in top.get_children():
		if top_button is Button and top_button != options_button and top_button != help_button:
			var shared:= top_button as Button
			shared.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			shared.custom_minimum_size.x = UI.PRESS_MIN
			if shared.tooltip_text == "":
				shared.tooltip_text = shared.text
			top_shrinkables.append(shared)
	top_row = top
	top_row_buttons = top_shrinkables
	_squeeze_row(top, top_shrinkables, 96.0)



	var second:= HFlowContainer.new()
	second.name = "SecondRow"
	second_row = second
	second.add_theme_constant_override("h_separation", 10)
	second.add_theme_constant_override("v_separation", 4)
	root.add_child(second)

	if top_header != null:
		root.remove_child(top)
		top.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		second.add_child(top)


	if top_header != null and top_header.supply_strip != null:
		supply_row = top_header.supply_strip
	elif top_header == null:
		supply_row = Supplies.row(24, TOP_SLOT)
		supply_row.set_meta("min_slots", 3)
		Supplies.fill_row(supply_row, 24)
		supply_row.alignment = FlowContainer.ALIGNMENT_BEGIN
		supply_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		supply_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		second.add_child(supply_row)

	item_row = Consumables.row(24)
	item_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	item_row.visible = item_row.visible and merchant_here()
	second.add_child(item_row)

	pouch_row = Pouch.row(24, true, _on_pouch_pressed, TOP_SLOT)
	pouch_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	second.add_child(pouch_row)

	clue_label = UI.make_label("", 13)
	clue_label.name = "TreasureClues"
	clue_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	clue_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.35))
	clue_label.tooltip_text = L.t("pr.ui.clues_tip")
	clue_label.mouse_filter = Control.MOUSE_FILTER_STOP
	second.add_child(clue_label)


	var purse_column:= VBoxContainer.new()
	purse_column.name = "PurseColumn"
	purse_column.add_theme_constant_override("separation", 0)
	purse_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	second.add_child(purse_column)
	var purse:= HBoxContainer.new()
	purse.name = "Purse"
	purse.add_theme_constant_override("separation", 10)
	purse.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	purse_column.add_child(purse)

	var ledger_button:= UI.make_button(L.t("camp.ledger"), hover_sound)
	ledger_button.add_theme_font_size_override("font_size", UI.fs(13))
	ledger_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ledger_button.tooltip_text = L.t("camp.ledger_tip", { "limit": Ledger.limit_text().replace(L.t("camp.ledger_gold_word"), "") })
	_set_button_icon(ledger_button, "ui/ledger_book")
	ledger_button.pressed.connect(open_ledger)
	purse.add_child(ledger_button)

	if DragonEgg.active() and not (Run.egg.get("broken", false) and DragonEgg.dragon() == null and not DragonEgg.carrying()):
		purse.add_child(_make_egg_button())
	gold_label = Icons.number("gold", L.t("camp.purse"), "", "", 26, 24, GOLD_COLOR)
	gold_label.set_meta("purse_note", L.t("camp.purse_note"))
	gold_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	purse.add_child(gold_label)

	if top_header != null:
		purse.remove_child(gold_label)
		gold_label.queue_free()
		gold_label = top_header.gold_chip
	wage_after = HBoxContainer.new()
	wage_after.add_theme_constant_override("separation", 6)
	wage_after.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	purse.add_child(wage_after)

	if Events.chain_text() != "":
		var chain_label:= UI.make_label(L.t("camp.chain_head") + Events.chain_text(), 13)
		chain_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		chain_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		chain_label.add_theme_color_override("font_color", GOLD_COLOR)
		root.add_child(chain_label)


	quest_row = HFlowContainer.new()
	quest_row.name = "QuestRow"
	quest_row.add_theme_constant_override("h_separation", 12)
	quest_row.add_theme_constant_override("v_separation", 2)

	var quest_vow_row:= HBoxContainer.new()
	quest_vow_row.name = "QuestVowRow"
	quest_vow_row.add_theme_constant_override("separation", 10)

	quest_vow_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quest_vow_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	quest_vow_box = quest_vow_row
	quest_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quest_vow_row.add_child(quest_row)


	vows_label = UI.make_label(Vows.summary_bbcode().replace("[s]", "").replace("[/s]", ""), 13)
	vows_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	vows_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vows_label.mouse_filter = Control.MOUSE_FILTER_STOP
	vows_label.tooltip_text = vows_label.text
	vows_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	vows_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	vows_label.custom_minimum_size.x = VOWS_LABEL_MIN
	vows_label.add_theme_color_override("font_color", Color(0.8, 0.7, 0.95))
	vows_label.visible = vows_label.text != ""
	vows_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quest_vow_row.add_child(vows_label)

	var columns:= HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	root.add_child(columns)


	var left_side:= VBoxContainer.new()
	left_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_side.add_theme_constant_override("separation", 2)
	columns.add_child(left_side)

	info_area = columns
	var tabs:= HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	left_side.add_child(tabs)
	party_tab = _make_tab(L.t("camp.tab.party"), show_page.bind("party"))
	party_tab.name = "PartyTab"
	tabs.add_child(party_tab)
	recruit_tab = _make_tab(L.t("camp.tab.recruit"), show_page.bind("recruit"))
	recruit_tab.name = "RecruitTab"
	tabs.add_child(recruit_tab)
	var tab_gap:= Control.new()
	tab_gap.custom_minimum_size.x = 10
	tabs.add_child(tab_gap)
	party_title = _make_heading("")
	party_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	party_title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	party_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	party_title.add_theme_font_size_override("font_size", UI.fs(13))
	tabs.add_child(party_title)

	# 依頼と誓いは、折り返せる 2段目の行に置く（団の行に置くと、依頼の文字で画面が横に伸びていた）。
	second_row.add_child(quest_vow_row)

	repair_note = Icons.rich_label("", 12, Color(0.85, 0.85, 0.9), false, 14)
	repair_note.name = "RepairNote"
	repair_note.autowrap_mode = TextServer.AUTOWRAP_OFF
	repair_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	second.add_child(repair_note)
	second.move_child(repair_note, purse_column.get_index())
	repair_button = UI.make_button("", hover_sound)
	repair_button.name = "RepairAll"
	repair_button.custom_minimum_size = Vector2(REPAIR_BUTTON_WIDTH, 34)
	repair_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	repair_button.pressed.connect(repair_all)
	second.add_child(repair_button)
	second.move_child(repair_button, purse_column.get_index())
	wage_number = Icons.number("wage", L.t("camp.wage_total"), "", L.t("camp.wage_total_tip"), 20, 16, SUB_COLOR)
	wage_number.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	second.add_child(wage_number)
	second.move_child(wage_number, purse_column.get_index())
	if Endless.active():
		recruit_tab.hide()
		wage_number.hide()
		wage_after.hide()

	if top_header != null:
		wage_number.hide()
		wage_after.hide()



	for moved in [repair_button, purse_column]:
		second.remove_child(moved)
		tabs.add_child(moved)

	var left_scroll:= ScrollContainer.new()
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	info_columns = left_scroll
	left_side.add_child(left_scroll)
	var pages:= VBoxContainer.new()
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_scroll.add_child(pages)
	party_page = VBoxContainer.new()
	party_page.name = "PartyPage"
	party_page.add_theme_constant_override("separation", 4)
	pages.add_child(party_page)
	party_row = HBoxContainer.new()
	party_row.add_theme_constant_override("separation", 6)
	party_page.add_child(party_row)
	recruit_page = VBoxContainer.new()
	recruit_page.name = "RecruitPage"
	recruit_page.add_theme_constant_override("separation", 3)
	pages.add_child(recruit_page)

	var compare_heading:= _make_heading(L.t("camp.recruit.compare_head"))
	compare_heading.name = "CompareHeading"
	compare_heading.add_theme_font_size_override("font_size", UI.fs(13))
	compare_heading.add_theme_color_override("font_color", COMPARE_PARTY_COLOR)
	recruit_page.add_child(compare_heading)
	compare_row = HBoxContainer.new()
	compare_row.name = "CompareRow"
	compare_row.add_theme_constant_override("separation", 6)
	recruit_page.add_child(compare_row)
	var recruit_heading:= _make_heading(L.t("camp.recruit.head"))
	recruit_heading.add_theme_font_size_override("font_size", UI.fs(13))
	recruit_heading.add_theme_color_override("font_color", COMPARE_RECRUIT_COLOR)
	recruit_page.add_child(recruit_heading)
	recruit_row = HBoxContainer.new()
	recruit_row.add_theme_constant_override("separation", 6)
	recruit_page.add_child(recruit_row)




	var right_side:= VBoxContainer.new()
	right_side.name = "InfoSide"
	right_side.custom_minimum_size.x = INFO_WIDTH
	right_side.add_theme_constant_override("separation", 6)
	right_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_side.z_index = 5
	info_side = right_side
	var info_panel:= PanelContainer.new()
	info_panel.name = "InfoPanel"
	info_float = info_panel
	info_panel.visible = false
	info_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.set_corner_radius_all(10)
	style.set_content_margin_all(10)
	info_panel.add_theme_stylebox_override("panel", style)
	right_side.add_child(info_panel)


	var info_stack:= Control.new()
	info_stack.clip_contents = true
	info_panel.add_child(info_stack)
	info_scroll = ScrollContainer.new()
	info_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)

	info_scroll.offset_bottom = -MORE_MARK_ROOM
	info_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_style_scroll_bar(info_scroll.get_v_scroll_bar())
	info_stack.add_child(info_scroll)


	info_grid = GridContainer.new()
	info_grid.name = "InfoGrid"
	info_grid.columns = 1
	info_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_grid.add_theme_constant_override("h_separation", 14)
	info_grid.add_theme_constant_override("v_separation", 6)
	info_scroll.add_child(info_grid)
	var info_left:= VBoxContainer.new()
	info_left.name = "InfoLeft"
	info_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_left.add_theme_constant_override("separation", 6)
	info_grid.add_child(info_left)
	var info_box:= VBoxContainer.new()
	info_box.name = "InfoRight"
	info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_box.add_theme_constant_override("separation", 6)
	info_grid.add_child(info_box)
	info_right = info_box
	info_label = _make_info_label()

	var info_head:= HBoxContainer.new()
	info_head.name = "InfoHead"
	info_head.add_theme_constant_override("separation", 6)
	info_left.add_child(info_head)
	info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_head.add_child(info_label)
	rename_button = _make_rename_button()
	info_head.add_child(rename_button)
	info_rows = VBoxContainer.new()
	info_rows.add_theme_constant_override("separation", 5)
	info_left.add_child(info_rows)
	info_cards = HFlowContainer.new()
	info_cards.add_theme_constant_override("h_separation", 4)
	info_cards.add_theme_constant_override("v_separation", 4)
	info_box.add_child(info_cards)
	info_more = RichTextLabel.new()
	info_more.bbcode_enabled = true
	info_more.fit_content = true
	info_more.scroll_active = false
	info_more.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_more.add_theme_font_size_override("normal_font_size", UI.fs(13))
	info_box.add_child(info_more)
	info_gain = HFlowContainer.new()
	info_gain.add_theme_constant_override("h_separation", 4)
	info_box.add_child(info_gain)
	more_mark = UI.make_label(L.t("camp.more_mark"), 12)
	more_mark.name = "MoreMark"
	more_mark.add_theme_color_override("font_color", GOLD_COLOR)
	var mark_style:= StyleBoxFlat.new()
	mark_style.bg_color = Color(0.111, 0.087, 0.068, 0.92)
	mark_style.set_corner_radius_all(6)
	mark_style.content_margin_left = 8
	mark_style.content_margin_right = 8
	more_mark.add_theme_stylebox_override("normal", mark_style)
	more_mark.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	more_mark.grow_horizontal = Control.GROW_DIRECTION_BOTH
	more_mark.grow_vertical = Control.GROW_DIRECTION_BEGIN
	more_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	more_mark.hide()
	info_stack.add_child(more_mark)
	guide_slot = VBoxContainer.new()
	guide_slot.name = "GuideSlot"
	right_side.add_child(guide_slot)
	add_child(right_side)


	depart_hint = UI.make_label("", 15)
	depart_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	depart_hint.add_theme_color_override("font_color", GOLD_COLOR)


	depart_hint.hide()
	root.add_child(depart_hint)
	var bottom:= HBoxContainer.new()
	bottom.name = "BottomBar"
	bottom.add_theme_constant_override("separation", 10)
	bottom.custom_minimum_size.y = BOTTOM_HEIGHT
	root.add_child(bottom)
	depart_rich = RichTextLabel.new()
	depart_rich.bbcode_enabled = true
	depart_rich.fit_content = true
	depart_rich.scroll_active = false
	depart_rich.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	depart_rich.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	depart_rich.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	depart_rich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	depart_rich.add_theme_font_size_override("normal_font_size", UI.fs(14))
	depart_rich.add_theme_constant_override("line_separation", -2)

	depart_rich.add_theme_stylebox_override("normal", UI.text_band())
	bottom.add_child(depart_rich)
	contract_row = HBoxContainer.new()
	contract_row.alignment = BoxContainer.ALIGNMENT_END
	contract_row.add_theme_constant_override("separation", 8)
	contract_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(contract_row)
	show_page(page)
	# 12/16 の作り直し：野営の「団」は、焚き火の場面に傭兵が並ぶ見せ方（新しい画面のときだけ）
	if CampPartyView.wanted(self):
		party_view = CampPartyView.new()
		add_child(party_view)
		party_view.setup(self, float(TopHeader.height()) + 6.0 if top_header != null else 8.0)
		# 上の帯は場面の上に見せたままにする
		if top_header != null:
			move_child(party_view, top_header.get_index())
		screen_margin.visible = false



var info_on_left:= false

func _show_info_float(shown: bool) -> void:
	if info_float == null:
		return
	if shown and not info_wanted:
		info_on_left = _mouse_point().x > get_viewport_rect().size.x * 0.5
	info_wanted = shown
	_place_info_float()





const INFO_MIN_FREE:= 330.0

const INFO_COLUMN_MIN:= 200.0

const INFO_FLOAT_WIDTH:= 800.0


func _party_title_right() -> float:
	if party_title == null or not party_title.is_inside_tree() or not party_title.is_visible_in_tree():
		return 0.0
	var font:= party_title.get_theme_font("font")
	var font_size:= party_title.get_theme_font_size("font_size")
	var widest:= 0.0
	for line in party_title.text.split("\n"):
		widest = maxf(widest, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	var rect:= party_title.get_global_rect()
	var right: float = rect.position.x + minf(widest, rect.size.x)

	return right


func _place_info_float() -> void:
	if info_side == null or info_columns == null or not info_columns.is_inside_tree():
		return
	var area: Rect2 = info_columns.get_global_rect()
	var used: float = 0.0
	var pages:= info_columns.get_child(0) as Control if info_columns.get_child_count() > 0 else null
	if pages != null:
		used = pages.get_combined_minimum_size().x

	var whole: Rect2 = info_area.get_global_rect() if info_area != null and info_area.is_inside_tree() else area
	var gap: float = float(info_area.get_theme_constant("separation")) if info_area != null else 12.0


	used = maxf(used, _party_title_right() - whole.position.x)
	var free: float = whole.size.x - used - gap - 16.0
	info_docked = free >= INFO_MIN_FREE
	var width: float
	var left: float
	if info_docked:
		width = free
		left = whole.end.x - width
		area = Rect2(whole.position.x, whole.position.y, whole.size.x, whole.size.y)
	else:

		width = minf(INFO_FLOAT_WIDTH, area.size.x * 0.5)


		var mouse:= _mouse_point()
		if not info_float.visible or not info_side.get_global_rect().has_point(mouse):
			info_on_left = mouse.x > get_viewport_rect().size.x * 0.5
		left = area.position.x if info_on_left else area.end.x - width
		if second_row != null and second_row.is_inside_tree():
			var top_y: float = second_row.get_global_rect().position.y
			area = Rect2(area.position.x, top_y, area.size.x, area.end.y - top_y)
	info_side.custom_minimum_size.x = width
	info_side.position = Vector2(left, area.position.y)
	info_side.size = Vector2(width, area.size.y)
	if info_grid != null:

		var inner: float = width - 34.0 - 14.0
		info_grid.columns = 2 if info_right.visible and inner >= INFO_COLUMN_MIN * 2.0 else 1
		var column_width: float = floorf((inner - 14.0) / 2.0) if info_grid.columns == 2 else 0.0
		for column in info_grid.get_children():
			(column as Control).custom_minimum_size.x = column_width
	var shown:= info_wanted and not _cover_open()
	if shown and not info_docked:




		if button_under_info(_mouse_point()) != null or panel_under_info(_mouse_point()) != null:
			shown = false
	info_float.visible = shown
	info_side.visible = shown



func _cover_open() -> bool:
	for overlay in [technique_overlay, gear_overlay, store_overlay, fit_overlay, rest_overlay, rest_pick_overlay, calamity_overlay]:
		if overlay != null and is_instance_valid(overlay) and overlay.visible:
			return true
	return UI.open_modal(self) != null



var last_mouse:= Vector2(-1, -1)


func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		last_mouse = (event as InputEventMouse).position

	if _rename_open():
		if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
			close_rename()
			get_viewport().set_input_as_handled()
		return


	if selected_merc == null and info_wanted and not info_docked and not _cover_open():
		if is_info_dismiss(event):

			var on_panel: bool = event is InputEventMouseButton and info_side != null and info_side.is_visible_in_tree() \
		and info_side.get_global_rect().has_point((event as InputEventMouseButton).position)
			_show_info_float(false)
			if on_panel or event is InputEventKey:
				get_viewport().set_input_as_handled()
		return

	if selected_merc == null or _cover_open() or preload("res://scripts/detail_popup.gd").is_open(get_tree()):
		return
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		clear_selected_merc()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		if not keeps_merc_info((event as InputEventMouseButton).position):
			clear_selected_merc()



static func is_info_dismiss(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE
	if event is InputEventMouseButton:
		return event.pressed and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]
	return false



func _mouse_point() -> Vector2:
	return last_mouse if last_mouse.x >= 0.0 else get_global_mouse_position()




func button_under_info(point: Vector2) -> BaseButton:
	if info_side == null or info_columns == null or not info_side.get_global_rect().has_point(point):
		return null
	var buttons: Array = info_columns.find_children("*", "BaseButton", true, false)

	if second_row != null and is_instance_valid(second_row):
		buttons.append_array(second_row.find_children("*", "BaseButton", true, false))
	for node in buttons:
		var button:= node as BaseButton
		if button.is_visible_in_tree() and button.mouse_filter != Control.MOUSE_FILTER_IGNORE and button.get_global_rect().has_point(point):
			return button
	return null



func panel_under_info(point: Vector2) -> Control:
	if info_side == null or info_columns == null or not info_side.get_global_rect().has_point(point):
		return null
	for node in info_columns.find_children("*", "PanelContainer", true, false):
		var panel:= node as Control
		if panel.has_meta("merc_panel") and panel.is_visible_in_tree() and panel.get_global_rect().has_point(point):
			return panel
	return null



func help_extra() -> Control:
	var rows: Array = [{ "section": L.t("camp.info.rules") },
		{ "icon": "merit", "name": L.t("camp.info.merit"), "text": L.t("camp.info.merit_text") },
		{ "icon": UI.make_stars(2, 13), "name": L.t("camp.info.promote"), "text": L.t("camp.info.promote_text") },
		{ "icon": "hp", "name": L.t("camp.info.hp"), "text": L.t("camp.info.hp_text") + (L.t("camp.info.hp_win", { "percent": Run.natural_heal_percent() }) if Run.natural_heal_percent() > 0 else "") },
		{ "icon": "map_town", "name": L.t("camp.info.sell"), "text": L.t("camp.info.sell_text") },
		{ "icon": "wage", "name": L.t("camp.info.wage"), "text": L.t("camp.info.wage_text") }]
	if Endless.active():
		rows = rows.slice(0, 3)
		rows.append_array([{ "section": Endless.title() },
			{ "icon": "map_fight", "name": L.t("endless.info.next"), "text": Endless.foe_names(Run.endless_wave) + (L.t("endless.boss_mark") if Endless.is_boss(Run.endless_wave) else "") },
			{ "icon": "intent_attack", "name": L.t("endless.info.power"), "text": L.t("endless.info.power_surge" if Endless.surging(Run.endless_wave) else "endless.info.power_text", { "power": Endless.power_text(Run.endless_wave) }) },
			{ "icon": "map_rest", "name": L.t("endless.info.rest"), "text": L.t("endless.info.rest_text", { "left": Endless.rest_left(), "percent": Endless.REST_HEAL_PERCENT }) }])
	return UI.icon_rows(rows, 0.0, 15, 24)



func _make_tab(text: String, on_pressed: Callable) -> Button:
	var button:= UI.make_button(text, hover_sound)
	button.add_theme_font_size_override("font_size", UI.fs(15))
	button.custom_minimum_size = Vector2(120, UI.PRESS_MIN)
	button.focus_mode = Control.FOCUS_NONE
	button.set_meta("no_click", true)
	button.pressed.connect(func(): Sfx.play("tab"))
	button.pressed.connect(on_pressed)
	return button



func _fill_tabs() -> void:
	if party_tab == null:
		return
	party_tab.text = L.t("camp.tab.party")
	var left:= recruits.filter(func(merc): return merc != null)
	var note:= ""
	if Run.first_camp:
		note = L.t("camp.recruit.after_first")
	elif left.is_empty():
		note = L.t("camp.recruit.none")
	elif Battle.party.size() + Quests.lent_count() >= Run.max_party():
		note = L.t("camp.recruit.full", { "count": left.size() })
	elif left.any(func(merc): return Run.can_afford(hire_cost(merc)) and Vows.join_block(merc) == ""):
		note = L.t("camp.recruit.can", { "count": left.size() })
	else:
		note = L.t("camp.recruit.poor", { "count": left.size() })
	recruit_tab.text = L.t("camp.tab.recruit_note", { "note": note })
	recruit_tab.tooltip_text = L.t("camp.tab.recruit_tip")
	show_page(page)



func show_page(which: String) -> void:
	page = which
	if party_page == null:
		return
	party_page.visible = page == "party"
	recruit_page.visible = page == "recruit"
	for pair in [[party_tab, "party"], [recruit_tab, "recruit"]]:
		var button: Button = pair[0]
		var lit: bool = pair[1] == page
		for state in ["normal", "hover", "pressed"]:
			button.add_theme_stylebox_override(state, _glow_style(GOLD_COLOR if lit else Color(0.45, 0.5, 0.6), lit or state == "hover"))
		button.add_theme_color_override("font_color", GOLD_COLOR if lit else Color.WHITE)



func _style_scroll_bar(bar: VScrollBar) -> void:
	var grabber:= StyleBoxFlat.new()
	grabber.bg_color = Color(0.75, 0.78, 0.9, 0.8)
	grabber.set_corner_radius_all(4)
	grabber.content_margin_left = 4
	grabber.content_margin_right = 4
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		bar.add_theme_stylebox_override(state, grabber)
	var track:= StyleBoxFlat.new()
	track.bg_color = Color(0.111, 0.087, 0.068, 0.9)
	track.set_corner_radius_all(4)
	track.content_margin_left = 4
	track.content_margin_right = 4
	bar.add_theme_stylebox_override("scroll", track)





func _shorten_info() -> void:
	var left_column:= info_rows.get_parent() as Control if info_rows != null else null
	var left_height: float = left_column.get_combined_minimum_size().y if left_column != null else 0.0
	var right_height: float = info_right.get_combined_minimum_size().y if info_right != null and info_right.visible else 0.0
	var order: Array = ["right", "left"] if info_grid.columns == 2 and right_height > left_height else ["left", "right"]
	for side in order:
		if side == "left" and info_rows != null:
			var texts: Array = info_rows.find_children("RowText", "", true, false).filter(func(one): return (one as Control).visible)
			if not texts.is_empty():
				(texts[texts.size() - 1] as Control).hide()
				return

			if info_rows.get_node_or_null("InfoFlow") == null:
				var rows: Array = info_rows.get_children().filter(func(one): return one is HBoxContainer and one.find_child("RowName", true, false) != null and not one.is_queued_for_deletion())
				if rows.size() >= 2:
					var flow:= HFlowContainer.new()
					flow.name = "InfoFlow"
					flow.add_theme_constant_override("h_separation", 12)
					flow.add_theme_constant_override("v_separation", 4)
					info_rows.add_child(flow)
					info_rows.move_child(flow, (rows[0] as Node).get_index())
					for one in rows:
						info_rows.remove_child(one)
						(one as Control).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
						for label in (one as Node).find_children("RowName", "Label", true, false):
							(label as Label).autowrap_mode = TextServer.AUTOWRAP_OFF
							(label as Label).custom_minimum_size.x = 0.0
						for words in (one as Node).get_children():
							(words as Control).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
						flow.add_child(one)
					return
		elif side == "right" and info_right != null:
			for child in info_right.get_children():
				if child.has_meta("info_history") and (child as Control).visible:
					(child as Control).hide()
					return

			if info_more != null and info_more.visible and info_more.has_meta("lines"):
				var all_lines: PackedStringArray = info_more.get_meta("lines")
				var shown: int = int(info_more.get_meta("shown", all_lines.size()))
				if shown > 1:
					shown -= 1
					info_more.set_meta("shown", shown)
					info_more.text = UI.glue("\n".join(all_lines.slice(0, shown))) + L.t("camp.more_on_hover")
					info_more.tooltip_text = RegEx.create_from_string("\\[[^\\]]*\\]").sub("\n".join(all_lines), "", true)
					info_more.mouse_filter = Control.MOUSE_FILTER_PASS
					return

			for child in info_right.get_children():
				if child.has_meta("info_history_title") and (child as Control).visible:
					(child as Control).hide()
					return
			if info_more != null and info_more.visible and info_more.has_meta("optional"):
				info_more.hide()
				return


func _make_info_label() -> Label:
	var label:= UI.make_label("", 15)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _make_heading(text: String) -> Label:
	var label:= UI.make_label(text, 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_color", SUB_COLOR)
	return label



func _process(_delta: float) -> void:
	if depart_rich == null or depart_hint == null:
		return
	_place_info_float()


	if info_scroll != null and info_grid != null and info_scroll.get_parent() is Control:
		var room: float = (info_scroll.get_parent() as Control).size.y
		var need: float = info_grid.get_combined_minimum_size().y
		info_scroll.offset_bottom = -MORE_MARK_ROOM if need > room + 1.0 else 0.0
		if need > room + 1.0 and info_float != null and info_float.visible:
			_shorten_info()
	if info_scroll != null and more_mark != null:
		var bar:= info_scroll.get_v_scroll_bar()
		more_mark.visible = bar.max_value - bar.page > 4.0 and info_scroll.scroll_vertical < bar.max_value - bar.page - 4.0
	var color: Color = depart_hint.get_theme_color("font_color")
	var source:= "%s|%s" % [depart_hint.text, color.to_html()]
	if source == depart_shown:
		return
	depart_shown = source


	var lines:= hint_lines(depart_hint.text)
	var shown: PackedStringArray = []
	for line in lines:
		var line_color: Color = HINT_ALERT_COLOR if line.contains(L.t("camp.alert.short")) or line.contains(L.t("camp.alert.cant_depart")) else color
		shown.append("[color=#%s]▸[/color] [color=#%s]%s[/color]" % [GOLD_COLOR.to_html(false), line_color.to_html(false), UI.glue(Icons.rich(line, 17))])
	depart_rich.text = "\n".join(shown)
	depart_rich.visible = depart_hint.text != ""



const HINT_ALERT_COLOR:= Color(1.0, 0.55, 0.4)
static func hint_lines(text: String) -> PackedStringArray:
	var lines: PackedStringArray = []

	var end_mark:= L.t("camp.hint.end")
	for part in text.split(L.t("camp.hint.split"), false):
		part = part.strip_edges()
		if part == "":
			continue
		lines.append(part if part.ends_with(end_mark) else part + end_mark)
	while lines.size() > 3:
		lines[lines.size() - 2] = lines[lines.size() - 2] + L.t("camp.hint.join") + lines[lines.size() - 1]
		lines.remove_at(lines.size() - 1)
	return lines



func open_options() -> Control:
	return OptionsMenu.open(self, hover_sound)



func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		Glossary.open(self, hover_sound)
		get_viewport().set_input_as_handled()



func open_ledger() -> Control:
	return Ledger.open(self, hover_sound)



func open_deck() -> Control:
	return DeckView.open(self, hover_sound)




func _fill_wage_after(recruit: Merc = null) -> void:
	if wage_after == null or not is_instance_valid(wage_after):
		return
	for child in wage_after.get_children():
		wage_after.remove_child(child)
		child.queue_free()
	var texts:= wage_after_texts(recruit)
	var color: Color = COST_COLOR if texts[2] else SUB_COLOR

	var minus:= UI.make_label(L.t("camp.wage.minus"), 13)
	minus.add_theme_color_override("font_color", SUB_COLOR)
	wage_after.add_child(minus)
	wage_after.add_child(Icons.number("wage", L.t("camp.wage.next"), texts[0].trim_prefix("−"), L.t("camp.wage.next_tip", { "lines": "\n".join(
		Run.wage_lines(Battle.party + ([recruit] if recruit != null else []))) }), 18, 16, Color(1.0, 0.75, 0.55)))

	if recruit == null:
		wage_after.get_child(1).mouse_entered.connect(func(): Guide.short_of_gold(self, Run.wages_due(), "camp"))
	var equals:= UI.make_label(L.t("camp.wage.equals_short") if texts[2] else L.t("camp.wage.equals_left"), 13)
	equals.add_theme_color_override("font_color", SUB_COLOR)
	wage_after.add_child(equals)
	var rest:= UI.make_label(texts[1].trim_prefix("→ ").trim_suffix(L.t("camp.wage.short_suffix")), 18)
	rest.add_theme_color_override("font_color", COST_COLOR if texts[2] or texts[3] else GROW_COLOR)
	wage_after.add_child(rest)
	wage_after.modulate = Color(1, 1, 1, 0.6) if recruit != null else Color.WHITE

	var purse:= wage_after.get_parent()


	if purse.get_parent() != null and purse.get_parent().name == "PurseColumn":
		purse = purse.get_parent().get_parent()
	var old_box:= purse.get_node_or_null("DebtBox")
	if old_box != null:
		purse.remove_child(old_box)
		old_box.queue_free()
	var debt_box:= VBoxContainer.new()
	debt_box.name = "DebtBox"
	debt_box.add_theme_constant_override("separation", 0)
	debt_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	purse.add_child(debt_box)
	var limit_line:= Ledger.limit_label()

	limit_line.autowrap_mode = TextServer.AUTOWRAP_OFF
	debt_box.add_child(limit_line)
	var debt_row:= Ledger.debt_row()

	if debt_row != null and top_header != null:
		debt_row.queue_free()
		debt_row = null
	if debt_row != null:
		debt_row.name = "DebtRow"

		debt_row.custom_minimum_size.x = 200
		debt_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		debt_row.tooltip_text = debt_row.text + "\n" + debt_row.tooltip_text
		UI.fit_text(debt_row, 12, 12)
		debt_box.add_child(debt_row)




func wage_after_texts(recruit: Merc = null) -> Array:
	var due: int = Run.wages_due()
	var cost:= 0
	if recruit != null:
		cost = hire_cost(recruit)

		if due > 0 or Run.wages(Battle.party) == 0:
			due = Run.wages(Battle.party + [recruit])
	var left: int = Run.gold - cost - due


	var short: bool = left < -Run.debt_limit() and (due > 0 or cost > 0) and not (Run.wages_may_overdraw() and Run.can_afford(cost))

	var after: int = left - Run.interest_due()
	return ["−%d" % due, L.t("camp.wage.short_arrow", { "n": (-left - Run.debt_limit()) }) if short else "→ %s" % Run.gold_text(after), short, after < 0]



func _refresh() -> void:
	# 戦闘の外では、今の装甲の数を本当の値にそろえる（昇進・防具の付け替え・加入のあとに、古い数が画面に残らないように）
	for merc in Battle.party:
		merc.armor = merc.armor_now()
	_refresh_inner()
	if party_view != null and is_instance_valid(party_view):
		party_view.rebuild()
		if map_dock != null and is_instance_valid(map_dock):
			map_dock.visible = false
		if top_header != null and top_header.supply_strip != null and is_instance_valid(top_header.supply_strip):
			top_header.supply_strip.visible = false


func _refresh_inner() -> void:

	CursedBlade.refit(CursedBlade.owner())

	Heirlooms.reconcile()

	_fill_quest_row()
	if supply_row != null:
		Supplies.fill_row(supply_row, 24)
		if top_header != null and supply_row == top_header.supply_strip:
			top_header._size_strip()

		supply_row.visible = true
	if item_row != null:
		Consumables.fill_row(item_row, 24)
		item_row.visible = item_row.visible and merchant_here()
	if pouch_row != null:
		Pouch.fill_row(pouch_row, 24, true, _on_pouch_pressed)
	if clue_label != null:
		clue_label.visible = Run.treasure_shown()
		clue_label.text = Run.treasure_line()

	SaveGame.save("camp")

	_refresh_rest_board()

	for seen_merc in Battle.party + recruits:
		if seen_merc != null:
			Records.note_merc(seen_merc)

	for own_merc in Battle.party:
		Records.note_job_hired(own_merc)
	Ledger.set_gold(gold_label)
	_fill_wage_after()

	TopHeader.refresh_all(self)


	Guide.watch_money(self)
	Guide.watch_camp.call_deferred(self)


	gear_button.text = L.t("camp.gear_button", { "count": Run.stash.size() })
	gear_button.tooltip_text = L.t("camp.gear_tip")
	_refresh_fit_button()

	if top_row != null:
		_squeeze_row(top_row, top_row_buttons, 96.0)



	merchant_button.visible = shop_here() or Smithy.rest_open()
	merchant_button.text = L.t("camp.merchant") if merchant_here() else (L.t("endless.merchant.button") if Market.merchant_open() else L.t("camp.smithy_button"))
	merchant_button.icon = load(MERCHANT_ICON if shop_here() else "res://images/ui/smithy.png")
	merchant_button.name = "MerchantButton"


	party_title.text = L.t("camp.party_title_short", { "party": Run.party_text(), "formation": UI.glue(Battle.formation_line(Supplies.party_count())) })
	party_title.tooltip_text = L.t("camp.party_title", { "party": Run.party_text(), "formation": UI.glue(Battle.formation_line(Supplies.party_count())) })
	party_title.mouse_filter = Control.MOUSE_FILTER_PASS

	var title_font_size: int = maxi(party_title.get_theme_font_size("font_size"), UI.FONT_MIN)
	var title_width:= 0.0
	for line in party_title.text.split("\n"):
		title_width = maxf(title_width, party_title.get_theme_font("font").get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, title_font_size).x)
	party_title.custom_minimum_size.x = minf(title_width + 4.0, 420.0)
	_fill_tabs()
	Icons.set_number(wage_number, str(Run.wages(Battle.party)))
	_refresh_repair()

	wage_number.tooltip_text = L.t("camp.wage_total_full_tip", { "lines": "\n".join(Run.wage_lines(Battle.party)) })

	if selected_merc != null and selected_merc not in Battle.party and selected_merc not in recruits:
		selected_merc = null
	_show_info(selected_merc)


	for child in party_row.get_children():
		party_row.remove_child(child)
		child.queue_free()

	for i in range(Battle.party.size() - 1, -1, -1):
		party_row.add_child(_make_merc_panel(Battle.party[i], i == 0))
	_place_info_float.call_deferred()

	for child in compare_row.get_children():
		compare_row.remove_child(child)
		child.queue_free()
	for i in range(Battle.party.size() - 1, -1, -1):
		compare_row.add_child(_make_compare_panel(Battle.party[i], false).get_parent())

	for child in recruit_row.get_children():
		recruit_row.remove_child(child)
		child.queue_free()
	for i in recruits.size():
		recruit_row.add_child(_make_recruit_panel(i))
	if Run.first_camp:

		var later:= UI.make_label(L.t("camp.recruit.later"), 15)
		later.add_theme_color_override("font_color", SUB_COLOR)
		recruit_row.add_child(later)
	else:
		var reroll_button:= _make_action(L.t("camp.recruit.reroll", { "cost": (L.t("camp.recruit.free") if reroll_cost() == 0 else str(reroll_cost())) }), reroll, Run.can_afford(reroll_cost()))
		reroll_button.name = "RerollButton"
		reroll_button.tooltip_text = L.t("camp.recruit.reroll_tip", { "step": Run.REROLL_STEP })
		_set_coin(reroll_button, "gold")
		reroll_button.custom_minimum_size = Vector2(140, 60)
		reroll_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER

		var bill:= Consumables.item_for(Consumables.RECRUIT)
		if Consumables.count(bill) > 0:
			var reroll_column:= VBoxContainer.new()
			reroll_column.name = "RerollColumn"
			reroll_column.add_theme_constant_override("separation", 6)
			reroll_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			reroll_column.add_child(reroll_button)
			reroll_column.add_child(_make_item_button(bill, use_recruit_item, ""))
			recruit_row.add_child(reroll_column)
		else:
			recruit_row.add_child(reroll_button)

	var due:= wages_due()
	var leftover:= ""

	if Run.free_merit > 0 and not Run.eligible.is_empty():
		leftover = leftover_text() + L.t("camp.hint.sep")
	if not can_pay_wages():

		depart_hint.text = L.t("camp.hint.no_wages", { "short": due - Run.gold - Run.debt_limit(), "limit": Run.debt_limit() })
	elif Run.over_limit_after_depart() > 0:

		depart_hint.text = L.t("camp.hint.over_limit", { "over": Run.over_limit_after_depart() })
	elif due > 0:

		var repair_due: int = Repair.depart_price(Battle.party, Run.interest_due() + due)
		var after: int = Run.gold - Run.interest_due() - due - repair_due
		if repair_due > 0:
			depart_hint.text = L.t("camp.hint.pay_repair", { "due": due, "repair": repair_due, "left": Run.gold_text(after), "debt": L.t("camp.hint.in_debt") if after < 0 else "" })
		else:
			depart_hint.text = L.t("camp.hint.pay", { "due": due, "left": Run.gold_text(after), "debt": L.t("camp.hint.in_debt") if after < 0 else "" })
	else:
		depart_hint.text = L.t("camp.hint.skip_wages") if Run.skip_wages else L.t("camp.hint.first_free")
	match site_kind():
		WorldMap.TOWN:
			depart_hint.text = L.t("camp.hint.town", { "premium": Market.premium_name(Market.town().get("premium", "fine")) }) + depart_hint.text
		WorldMap.REST:
			depart_hint.text = (L.t("camp.hint.rest", { "left": RestSite.left(WorldMap.current()) }) if can_use_rest() else L.t("camp.hint.rest_done", { "picks": RestSite.picks() })) + depart_hint.text
	depart_hint.text = leftover + depart_hint.text

	if Endless.active():
		depart_hint.text = leftover + endless_hint()

	var waiting:= promotable_names()
	if waiting.is_empty():
		promotion_warned = false
	elif promotion_warned:
		depart_hint.text = L.t("camp.hint.promote_warn", { "names": L.t("camp.sep").join(waiting) })
	else:
		depart_hint.text = L.t("camp.hint.promote", { "names": L.t("camp.sep").join(waiting) }) + depart_hint.text
	depart_hint.add_theme_color_override("font_color", Color(1.0, 0.55, 0.4) if (promotion_warned and not waiting.is_empty()) or Run.over_limit_after_depart() > 0 else GOLD_COLOR)

	if hire_warned >= 0 and hire_warned < recruits.size() and recruits[hire_warned] != null \
		and wage_shortfall_after_hire(recruits[hire_warned]) > 0:
		depart_hint.text = L.t("camp.hint.hire_warn", { "name": MercTypes.shown_name(recruits[hire_warned].display_name), "short": wage_shortfall_after_hire(recruits[hire_warned]) })
		depart_hint.add_theme_color_override("font_color", Color(1.0, 0.55, 0.4))
	else:
		hire_warned = -1
	for child in contract_row.get_children():
		child.queue_free()

	if site_kind() == WorldMap.REST:
		var board_button:= _make_action(L.t("camp.rest_board_button", { "text": (L.t("camp.rest.left", { "left": RestSite.left(WorldMap.current()) }) if can_use_rest() else L.t("camp.rest.picked", { "picks": RestSite.picks() })) }), open_rest_board, true)
		board_button.name = "RestBoardButton"
		board_button.add_theme_font_size_override("font_size", UI.fs(16))
		board_button.custom_minimum_size = Vector2(260, 80)
		_set_button_icon(board_button, "map_rest", 34)
		if can_use_rest():
			for state in ["normal", "hover", "pressed"]:
				board_button.add_theme_stylebox_override(state, _glow_style(GOLD_COLOR, state == "hover"))
		contract_row.add_child(board_button)
	var map_button:= _make_action(
		L.t("camp.open_map", { "text": { WorldMap.TOWN: L.t("camp.open_map.town"), WorldMap.REST: L.t("camp.open_map.rest") }.get(site_kind(), L.t("camp.open_map.camp")) }),
		depart_from_rest if site_kind() == WorldMap.REST else _on_map_pressed, true)
	if Endless.active():
		map_button.text = L.t("endless.depart", { "n": Run.endless_wave })
		map_button.name = "EndlessDepart"
	map_button.add_theme_font_size_override("font_size", UI.fs(18))
	map_button.custom_minimum_size = MAP_BUTTON_SIZE
	for state in ["normal", "hover", "pressed"]:
		map_button.add_theme_stylebox_override(state, _glow_style(Color(0.45, 0.62, 0.9), state == "hover"))

	# 「地図を開く」は画面の右下に固定する（ほかの表示が増えても動かない・画面の外に出ない）。
	# 下の行には同じ幅の空きを置いて、ヒントの文字がボタンの下にもぐらないようにする。
	var map_room:= Control.new()
	map_room.name = "MapButtonRoom"
	map_room.custom_minimum_size = MAP_BUTTON_SIZE
	map_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contract_row.add_child(map_room)
	_dock_map_button(map_button)



static func contract_lines(contract: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	lines.append(L.t("camp.contract.head", { "name": Calamities.preview_name(contract), "skulls": "☠".repeat(contract["skulls"]) }))
	if contract.get("boss", "") == "final":
		lines.append(L.t("icons.win_leader"))
	else:
		lines.append(L.t("camp.contract.reward", { "reward": contract["reward"], "amount": contract["merit"] }))
	if contract.get("loot", "") != "":
		lines.append(L.t("icons.win_item", { "item_name": Equipment.item_name(contract["loot"]), "effects": L.t("camp.sep").join(Equipment.effects(contract["loot"])) }))
	var weapons: Dictionary = contract.get("weapons", {})
	for index in weapons:
		lines.append(L.t("camp.contract.weapon", { "weapon": Contracts.describe_weapons(contract)[weapons.keys().find(index)], "effects": L.t("camp.sep").join(Equipment.effects(weapons[index])) }))
	if not weapons.is_empty():
		lines.append(L.t("camp.contract.weapon_note"))
	if contract.has("revenant"):
		var grave: Dictionary = contract["revenant"]
		lines.append(L.t("camp.contract.revenant", { "name": MercTypes.shown_name(grave["name"]), "job": grave["job"], "stars": "★".repeat(grave["tier"]), "nth": grave["index"] + 1 }))
	if contract.has("elite"):
		var elite: Dictionary = contract["elite"]
		lines.append(L.t("camp.contract.elite", { "name": Crowns.elite_name(contract["encounter"][elite["index"]], elite["crowns"]), "crowns": L.t("camp.contract.crown_sep").join(elite["crowns"].map(func(id): return Crowns.describe(id, EnemyTypes.TYPES[contract["encounter"][elite["index"]]]["tier"]))) }))

	if not Bounties.of(contract).is_empty():
		lines.append(Bounties.line_of(Bounties.of(contract)))

	if contract.has("crowned"):
		var crowned: Dictionary = contract["crowned"]
		var crowned_type: String = contract["encounter"][crowned["index"]]
		lines.append(L.t("camp.contract.crowned", { "name": Crowns.elite_name(crowned_type, crowned["crowns"]), "crowns": L.t("camp.contract.crown_sep").join(crowned["crowns"].map(func(id): return Crowns.describe(id, EnemyTypes.TYPES[crowned_type]["tier"]))) }))
	lines.append("")
	lines.append(L.t("camp.contract.foes_head"))
	var encounter: Array = contract["encounter"]
	for i in encounter.size():
		var type: Dictionary = EnemyTypes.TYPES[encounter[i]]

		if i < contract.get("mirror", []).size():
			type = Mirror.as_type(contract["mirror"][i])
		var reach: int = type.get("reach", 1)
		var reach_text:= Reach.label(reach, true)
		var mark:= L.t("icons.leader_tag") if i == contract.get("leader", -1) else ""

		if contract.has("boss") and not contract.get("open", false) and not Records.boss_known(encounter[i]):
			lines.append(L.t("camp.contract.foe_unknown", { "mark": mark, "name": L.t(Calamities.UNKNOWN_NAME) }))
			lines.append(L.t("camp.contract.indent", { "text": L.t(Calamities.UNKNOWN_HINT) }))
			continue
		lines.append(L.t("camp.contract.foe", { "mark": mark, "name": L.shown(type["name"]), "stars": "★".repeat(type["tier"]), "hp": EnemyTypes.shown_hp(encounter[i]), "armor": L.t("icons.foe_armor", { "armor": EnemyTypes.shown_armor(encounter[i]) }) if EnemyTypes.shown_armor(encounter[i]) > 0 else "", "reach": reach_text }))
		var actions: PackedStringArray = []
		for action in EnemyTypes.shaped_pattern(encounter[i], type["pattern"]):
			actions.append(L.t("camp.sep").join(EnemyTypes.describe_action(action)))
		lines.append(L.t("camp.contract.indent", { "text": " / ".join(actions) }))

		if type.get("magic", false):
			lines.append(L.t("camp.contract.magic"))

		for trait_line in EnemyTypes.describe_traits(type.get("traits", {}) if i < contract.get("mirror", []).size() else EnemyTypes.traits_of(encounter[i])):
			lines.append(L.t("camp.contract.indent_mark") + trait_line)
	return lines






func _build_calamity_overlay() -> void:
	calamity_overlay = ColorRect.new()
	calamity_overlay.color = UI.BACKGROUND_COLOR
	calamity_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	calamity_overlay.hide()
	UI.mark_modal(calamity_overlay)
	add_child(calamity_overlay)

	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)

	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24 if side in ["left", "right"] else 10)
	calamity_overlay.add_child(margin)
	var root:= VBoxContainer.new()
	root.name = "CalamityRoot"
	root.add_theme_constant_override("separation", 5)
	margin.add_child(root)

	calamity_heading = UI.make_label("", 20)
	calamity_heading.add_theme_color_override("font_color", SUB_COLOR)
	root.add_child(calamity_heading)
	calamity_name_label = UI.make_label("", 30)
	root.add_child(calamity_name_label)
	calamity_edict_label = UI.make_label("", 17)
	calamity_edict_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	calamity_edict_label.custom_minimum_size.x = 1100
	calamity_edict_label.add_theme_constant_override("line_spacing", 1)
	root.add_child(calamity_edict_label)

	calamity_count_row = HBoxContainer.new()
	calamity_count_row.name = "CalamityCount"
	calamity_count_row.alignment = BoxContainer.ALIGNMENT_CENTER
	calamity_count_row.add_theme_constant_override("separation", 8)
	calamity_count_row.add_child(Icons.chip("map_boss", L.t("camp.calamity.end"), "", 26))
	calamity_count_label = UI.make_label("", 20)
	calamity_count_label.add_theme_color_override("font_color", GOLD_COLOR)
	calamity_count_row.add_child(calamity_count_label)
	root.add_child(calamity_count_row)


	var columns:= HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	columns.add_theme_constant_override("separation", 16)

	var columns_scroll:= ScrollContainer.new()
	columns_scroll.name = "CalamityScroll"
	columns_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(columns_scroll)
	columns_scroll.add_child(columns)
	calamity_columns = columns
	calamity_van_box = _make_calamity_column(columns)
	calamity_mid_box = _make_calamity_column(columns)
	calamity_final_box = _make_calamity_column(columns)


	provision_box = VBoxContainer.new()
	provision_box.add_theme_constant_override("separation", 6)
	root.add_child(provision_box)

	var buttons:= HFlowContainer.new()
	buttons.alignment = FlowContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("h_separation", 12)
	buttons.add_theme_constant_override("v_separation", 6)
	root.add_child(buttons)
	calamity_close_button = UI.make_button(L.t("camp.close"), hover_sound)
	calamity_close_button.custom_minimum_size = Vector2(220, 44)
	calamity_close_button.pressed.connect(func():
		calamity_overlay.hide()
		_leave_after_setup())
	buttons.add_child(calamity_close_button)

	calamity_next_button = UI.make_button(L.t("camp.next"), hover_sound)
	calamity_next_button.name = "EdictNext"
	calamity_next_button.custom_minimum_size = Vector2(220, 44)
	calamity_next_button.pressed.connect(_edict_next)
	buttons.add_child(calamity_next_button)

	if Dev.available():
		for entry in [["開発者用: 災いを切り替える", _dev_next_calamity],
				["開発者用: 先鋒へ", _dev_go_to_boss.bind("van")], ["開発者用: 中ボスへ", _dev_go_to_boss.bind("mid")],
				["開発者用: ラスボスへ", _dev_go_to_boss.bind("final")], ["開発者用: 4枚目へ", _dev_go_to_true]]:
			var dev_button:= UI.make_button(entry[0], hover_sound)
			dev_button.add_theme_font_size_override("font_size", UI.fs(14))
			dev_button.pressed.connect(entry[1])
			buttons.add_child(dev_button)


func _make_calamity_column(parent: Control) -> VBoxContainer:
	var box:= VBoxContainer.new()
	box.custom_minimum_size.x = CALAMITY_COLUMN
	box.add_theme_constant_override("separation", 6)
	parent.add_child(box)
	return box




func _fill_calamity_column(box: VBoxContainer, contract: Dictionary) -> void:

	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	var heading_row:= CenterContainer.new()
	heading_row.add_child(Icons.skull_label(L.t("camp.contract.head", { "name": Calamities.preview_name(contract), "skulls": "☠".repeat(contract["skulls"]) }), 19))
	box.add_child(heading_row)
	var reward_row:= HBoxContainer.new()
	reward_row.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_row.add_theme_constant_override("separation", 14)
	box.add_child(reward_row)
	var win_label:= UI.make_label(L.t("camp.calamity.win_leader") + (L.t("camp.calamity.win_clear") if contract.get("boss", "") == "final" else ""), 14)
	win_label.add_theme_color_override("font_color", SUB_COLOR)
	reward_row.add_child(win_label)

	if contract.get("reward", 0) > 0 or contract.get("merit", 0) > 0:
		reward_row.add_child(Icons.number("gold", L.t("icons.pay"), str(contract["reward"]), "", 20, 16, GOLD_COLOR))
		reward_row.add_child(Icons.number("merit", L.t("icons.merit"), str(contract["merit"]), "", 20, 16))

	var leader_known:= Calamities.leader_known(contract)
	if contract.get("loot", "") != "" and leader_known:

		var loot_id: String = contract["loot"]
		var loot_icon:= TextureRect.new()
		loot_icon.texture = Equipment.icon(loot_id)
		loot_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		loot_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var loot:= UI.icon_row({ "icon": loot_icon, "name": L.t("camp.calamity.loot", { "item": Equipment.item_name(loot_id) }), "text": Equipment.short_effect(loot_id),
			"color": Grades.color(Grades.of_item(loot_id)), "tip": "%s\n%s" % [Equipment.item_name(loot_id), Equipment.describe(loot_id)] },
			minf(box.custom_minimum_size.x - 20.0, 560.0), 14, 30)
		loot.name = "BossLoot"
		var loot_center:= CenterContainer.new()
		loot_center.add_child(loot)
		box.add_child(loot_center)


	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var encounter: Array = contract["encounter"]
	for i in encounter.size():


		var wide: bool = box.custom_minimum_size.x >= CALAMITY_SINGLE_COLUMN
		var tile_width: int = mini(132 if wide else 108, (int(box.custom_minimum_size.x) - 10 - 6 * (encounter.size() - 1)) / encounter.size())
		row.add_child(Icons.enemy_tile(encounter[i], Records.boss_known(encounter[i]), i == 0, i == contract.get("leader", -1), "", tile_width))


	if leader_known and box.custom_minimum_size.x >= CALAMITY_SINGLE_COLUMN:

		var trick_rows: Array = []
		for trick in BossTricks.preview_rows(contract):
			trick_rows.append({ "icon": trick[0], "name": trick[1], "text": trick[2], "color": BossTricks.NOTICE_COLOR })
		var trick_box:= UI.icon_rows(trick_rows, box.custom_minimum_size.x - 40.0, 15, 30)
		trick_box.name = "BossTrickRows"
		var trick_margin:= MarginContainer.new()
		trick_margin.add_theme_constant_override("margin_left", 20)
		trick_margin.add_child(trick_box)
		box.add_child(trick_margin)
	else:
		box.add_child(BossTricks.preview_box(contract, 13 if not leader_known else 12))
	if encounter.any(func(id): return Records.boss_known(id)) and Settings.guide_long("camp.calamity.hover_hint", self):
		var hint:= UI.make_label(L.t("camp.calamity.hover_hint"), 13)
		hint.add_theme_color_override("font_color", SUB_COLOR)
		box.add_child(hint)



func _open_calamity(as_edict: bool) -> void:
	var calamity: Dictionary = Calamities.shown(Run.calamity)
	calamity_heading.text = L.t("camp.calamity.edict") if as_edict else L.t("camp.calamity.this")
	if not Run.provisions.is_empty() and Run.provisions[0].has("drop"):

		calamity_heading.text = L.t("camp.calamity.final_spoils") if Run.provisions[0].get("final", false) else L.t("camp.calamity.spoils")
	calamity_name_label.text = calamity["name"]
	calamity_edict_label.text = "%s\n%s" % [calamity["edict"], calamity.get("omen", "")]
	calamity_count_label.text = _calamity_countdown()


	var shown_kind: String = calamity_shown_kind()
	for entry in [["van", calamity_van_box], ["mid", calamity_mid_box], ["final", calamity_final_box]]:
		var column: VBoxContainer = entry[1]
		column.visible = shown_kind == "" or shown_kind == entry[0]

		column.custom_minimum_size.x = CALAMITY_COLUMN if shown_kind == "" else CALAMITY_SINGLE_COLUMN
		if column.visible:
			_fill_calamity_column(column, Calamities.boss_contract(Run.calamity, entry[0]))
		else:
			for child in column.get_children():
				child.queue_free()
	_fill_provisions()


	if Run.provisions.is_empty():
		_show_calamity_page("full")
	elif Run.provisions[0].has("drop"):
		_show_calamity_page("provisions")
	else:
		_show_calamity_page("story" if as_edict else "provisions")
	calamity_overlay.show()



static func calamity_shown_kind() -> String:
	if Run.act >= 3:
		return ""
	return WorldMap.boss_kind(Run.act)



func _show_calamity_page(page_id: String) -> void:
	calamity_page = page_id
	# 管理者モード（試作）：領主の支度と頭目の戦利品は、新しい見た目の画面で選ぶ
	if page_id == "provisions" and Admin.new_ui() and not Run.provisions.is_empty():
		LordScreen.open(self)
	var calamity: Dictionary = Calamities.shown(Run.calamity)
	calamity_columns.visible = page_id == "full"

	calamity_columns.get_parent().visible = calamity_columns.visible
	provision_box.visible = page_id == "provisions" and not Run.provisions.is_empty()
	calamity_next_button.visible = page_id == "story"
	calamity_close_button.visible = Run.provisions.is_empty()
	calamity_name_label.visible = page_id != "provisions"
	calamity_edict_label.visible = page_id != "provisions"

	(calamity_heading.get_parent() as VBoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER if page_id == "story" else BoxContainer.ALIGNMENT_BEGIN
	calamity_edict_label.add_theme_font_size_override("font_size", UI.fs(24 if page_id == "story" else 17))
	calamity_count_row.visible = page_id == "full"
	if page_id == "full":
		UI.style_flavor(calamity_edict_label)
	else:
		calamity_edict_label.remove_theme_font_override("font")
		calamity_edict_label.remove_theme_color_override("font_color")
	if page_id == "story":
		calamity_edict_label.text = calamity.get("story", calamity["edict"])
	_dress_edict(page_id == "story")
	if page_id == "provisions" and not Run.provisions[0].has("drop"):
		calamity_heading.text = L.t("camp.provisions.title")

	provision_box.size_flags_vertical = Control.SIZE_EXPAND_FILL if page_id == "provisions" else Control.SIZE_FILL
	provision_box.alignment = BoxContainer.ALIGNMENT_CENTER



# 領主の触れ：災いの地の絵の上に、羊皮紙のお触れを1枚
const EDICT_PAPER:= Vector2(1040, 360)

func _dress_edict(on: bool) -> void:
	var art: Control = calamity_overlay.get_node_or_null("EdictArt")
	if art != null:
		calamity_overlay.remove_child(art)
		art.queue_free()
	var root: VBoxContainer = calamity_heading.get_parent()
	root.add_theme_constant_override("separation", 16 if on else 5)
	calamity_edict_label.custom_minimum_size.x = EDICT_PAPER.x - 110 if on else 1100.0
	calamity_edict_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if on else Control.SIZE_FILL
	if not on:
		calamity_heading.add_theme_color_override("font_color", SUB_COLOR)
		calamity_heading.remove_theme_color_override("font_shadow_color")
		calamity_name_label.remove_theme_color_override("font_color")
		calamity_name_label.add_theme_font_size_override("font_size", UI.fs(30))
		return
	art = Control.new()
	art.name = "EdictArt"
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	calamity_overlay.add_child(art)
	calamity_overlay.move_child(art, 0)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var place: String = "res://images/backgrounds/bg_boss_%s_3.png" % Run.calamity
	if not ResourceLoader.exists(place):
		place = "res://images/backgrounds/bg_interior.png"
	var back:= TextureRect.new()
	back.texture = load(place)
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.modulate = Color(0.55, 0.52, 0.5)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var paper:= Control.new()
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(paper)
	paper.set_anchors_preset(Control.PRESET_CENTER)
	paper.offset_left = -EDICT_PAPER.x / 2
	paper.offset_right = EDICT_PAPER.x / 2
	paper.offset_top = -EDICT_PAPER.y / 2
	paper.offset_bottom = EDICT_PAPER.y / 2
	paper.draw.connect(func():
		var whole:= Rect2(Vector2.ZERO, EDICT_PAPER)
		paper.draw_rect(Rect2(Vector2(8, 10), EDICT_PAPER), Color(0, 0, 0, 0.45))
		paper.draw_rect(whole, Color("#e9dcc0"))
		paper.draw_rect(whole, Color("#2a1a12"), false, 4.0)
		paper.draw_rect(whole.grow(-14), Color("#8a6a3a"), false, 2.0)
		for x in [0.0, EDICT_PAPER.x]:
			for y in [0.0, EDICT_PAPER.y]:
				paper.draw_circle(Vector2(absf(x - 24), absf(y - 24)), 5.0, Color("#8a6a3a")))
	calamity_heading.add_theme_color_override("font_color", Color("#6a4a1e"))
	calamity_heading.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	calamity_name_label.add_theme_color_override("font_color", Color("#3a2a1e"))
	calamity_name_label.add_theme_font_size_override("font_size", UI.fs(42))
	UI.use_title_font(calamity_name_label)
	calamity_edict_label.add_theme_color_override("font_color", Color("#3a2a1e"))


func _edict_next() -> void:
	_show_calamity_page("provisions")



func _fill_provisions() -> void:
	for child in provision_box.get_children():
		child.queue_free()
	provision_box.visible = not Run.provisions.is_empty()
	calamity_close_button.visible = Run.provisions.is_empty()
	if Run.provisions.is_empty():
		return
	var boss_drop: bool = Run.provisions[0].has("drop")
	var prompt:= UI.make_label(L.t("camp.provisions.boss_prompt") if boss_drop else L.t("camp.provisions.prompt"), 18)
	prompt.add_theme_color_override("font_color", GOLD_COLOR)
	provision_box.add_child(prompt)
	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	provision_box.add_child(row)

	var peek_row:= HBoxContainer.new()
	peek_row.name = "ProvisionPeekRow"
	peek_row.alignment = BoxContainer.ALIGNMENT_CENTER
	peek_row.add_theme_constant_override("separation", 12)
	peek_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	provision_box.add_child(peek_row)
	for i in Run.provisions.size():
		var offer: Dictionary = Run.provisions[i]
		var button:= UI.make_button("", hover_sound)
		button.custom_minimum_size = Vector2(390, 96)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(choose_provision.bind(i))

		if offer.has("drop"):
			var drop: Dictionary = Supplies.SUPPLIES[offer["drop"]]
			button.custom_minimum_size = Vector2(390, 120)
			var drop_column:= VBoxContainer.new()
			drop_column.set_anchors_preset(Control.PRESET_FULL_RECT)
			drop_column.alignment = BoxContainer.ALIGNMENT_CENTER
			drop_column.add_theme_constant_override("separation", 4)
			drop_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(drop_column)
			var drop_head:= HBoxContainer.new()
			drop_head.alignment = BoxContainer.ALIGNMENT_CENTER
			drop_head.add_theme_constant_override("separation", 8)
			drop_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
			drop_column.add_child(drop_head)
			var drop_icon:= Supplies.chip(offer["drop"], 34)
			drop_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			drop_head.add_child(drop_icon)
			var drop_name:= UI.make_label(L.t("camp.provisions.drop_name", { "name": L.t(drop["name"]), "grade": Supplies.grade_label(offer["drop"]) }), 20)
			drop_name.add_theme_color_override("font_color", Supplies.grade_color(offer["drop"]))
			drop_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
			drop_head.add_child(drop_name)

			var name_room:= button.custom_minimum_size.x - 34 - 8 - 16
			if drop_name.get_theme_font("font").get_string_size(drop_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(20)).x > name_room:
				drop_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				drop_name.custom_minimum_size.x = name_room
				drop_name.add_theme_font_size_override("font_size", UI.fs(18))

			var drop_line: String = L.t(drop["text"])
			if offer["drop"] == Supplies.WRIT:
				drop_line = L.t("camp.provisions.writ_line") + ("\n" + Supplies.writ_offer_line() if Supplies.writ_offer_line() != "" else "")
			var drop_text:= UI.make_label(drop_line, 14)
			drop_text.add_theme_color_override("font_color", REWARD_COLOR)
			drop_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			drop_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
			drop_column.add_child(drop_text)
			row.add_child(button)
			continue



		var offer_picture: Texture2D = Provisions.picture(offer["id"])
		if offer_picture == null:
			offer_picture = load(MERCHANT_ICON) if Provisions.PROVISIONS[offer["id"]].has("gold") else null
			if offer.has("item"):
				offer_picture = Equipment.icon(offer["item"])
			elif offer.has("recruit"):
				offer_picture = offer["recruit"].image
			elif offer.has("target") and offer["target"] != null:
				offer_picture = offer["target"].image
		if offer_picture != null:
			button.icon = offer_picture
			button.add_theme_constant_override("icon_max_width", 60)
		var column:= VBoxContainer.new()
		column.set_anchors_preset(Control.PRESET_FULL_RECT)

		column.offset_left = 74 if offer_picture != null else 8
		column.offset_right = -8
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_theme_constant_override("separation", 1)
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(column)
		column.minimum_size_changed.connect(func():
			if is_instance_valid(button) and is_instance_valid(column):
				button.custom_minimum_size.y = maxf(96.0, column.get_combined_minimum_size().y + 14.0))

		var lines:= [[Provisions.PROVISIONS[offer["id"]]["name"], 20, Color.WHITE]]
		for line in Provisions.costs(offer):
			lines.append([line, 13, COST_COLOR])
		for line in Provisions.rewards(offer):
			lines.append([line, 13, REWARD_COLOR])
		for entry in lines:
			var label:= UI.make_label(entry[0], entry[1])
			label.add_theme_color_override("font_color", entry[2])
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			column.add_child(label)
		row.add_child(button)


		var slot:= Control.new()
		slot.custom_minimum_size.x = button.custom_minimum_size.x
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		peek_row.add_child(slot)
		if offer.has("target") and offer["target"] != null:
			_add_provision_peek(button, offer["target"], slot)



func _add_provision_peek(button: Button, who: Merc, slot: Control) -> void:
	var peek:= TopHeader._party_card(who)
	peek.name = "ProvisionTarget"
	peek.set_anchors_preset(Control.PRESET_TOP_WIDE)
	peek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in peek.find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(peek)

	slot.custom_minimum_size.y = peek.get_combined_minimum_size().y
	if Settings.touch_mode():
		return
	peek.visible = false
	button.mouse_entered.connect(func():
		if is_instance_valid(peek):
			peek.visible = true)
	button.mouse_exited.connect(func():
		if is_instance_valid(peek):
			peek.visible = false)



func choose_provision(index: int) -> void:
	if index < 0 or index >= Run.provisions.size():
		return
	if Run.provisions[index].has("drop"):

		Supplies.gain(Run.provisions[index]["drop"])
	else:
		Provisions.apply(Run.provisions[index], Battle.party)
	Run.provisions = []

	Sfx.play("supply")
	calamity_overlay.hide()
	_refresh()
	_continue_choices()



	if not Run.writ_offers.is_empty():
		UI.when_free(self, _ask_writ_hire)
	if not Run.crown_offers.is_empty():
		UI.when_free(self, _ask_stolen_crown)




func _calamity_short() -> String:
	var whole: String = Calamities.calamity_name(Run.calamity)
	var head: String = whole.get_slice(L.t("camp.calamity_cut"), 0) if whole.contains(L.t("camp.calamity_cut")) else whole
	var left:= WorldMap.rows_to_boss()
	return L.t("camp.calamity_short_next", { "name": head }) if left <= 1 else L.t("camp.calamity_short", { "name": head, "left": left })


func _calamity_countdown() -> String:
	var boss: String = WorldMap.boss_label()
	var left:= WorldMap.rows_to_boss()
	return L.t("camp.boss_next", { "boss": boss }) if left <= 1 else L.t("camp.boss_left", { "boss": boss, "left": left })



func _make_dev_fold() -> Button:
	var entries:= [
		[L.t("devmenu.title"), func(): DevMenu.open(self)],
		[L.t("dev.camp.gold"), _dev_add_gold],
		[L.t("dev.camp.card"), _dev_pick_card],
		[L.t("dev.camp.gear"), _dev_pick_gear],
		[L.t("dev.camp.supply"), _dev_pick_supply],
		[L.t("dev.camp.event"), _dev_show_event],
	]
	if not Endless.active():
		entries.append_array([
			[L.t("dev.camp.calamity"), _dev_next_calamity],
			[L.t("dev.camp.van"), _dev_go_to_boss.bind("van")], [L.t("dev.camp.mid"), _dev_go_to_boss.bind("mid")],
			[L.t("dev.camp.final"), _dev_go_to_boss.bind("final")], [L.t("dev.camp.true"), _dev_go_to_true]])
	return Dev.make_fold(entries)



func _dev_add_gold() -> void:
	Run.gold += DEV_GOLD
	_refresh()


const DEV_GOLD:= 1000




func _dev_pick_card(merc: Merc = null) -> void:
	if merc == null:
		if Battle.party.is_empty():
			return
		merc = Battle.party[0]
	Dev.picker(self, L.t("dev.camp.card_for", { "name": merc.called() }), Dev.card_items(), func(id: String):
		Lessons.teach(merc, id)
		_refresh())



func _dev_pick_gear() -> void:
	Dev.picker(self, L.t("dev.camp.gear"), Dev.gear_items(), func(id: String):
		Run.stash.append(id)
		_refresh())



func _dev_pick_supply() -> void:
	Dev.picker(self, L.t("dev.camp.supply"), Dev.supply_items(), func(id: String):
		Supplies.gain(id)
		_refresh())



func _dev_next_calamity() -> void:
	Run.camp_state = {}
	var ids:= Calamities.ready_ids()
	Run.calamity = ids[(ids.find(Run.calamity) + 1) % ids.size()]
	get_tree().reload_current_scene()



func _dev_go_to_true() -> void:
	TrueCalamity.begin()
	Run.camp_state = {}
	SceneSwap.go(get_tree(), UI.MAP_SCENE)



func _dev_go_to_boss(kind: String) -> void:
	var act: int = Calamities.KINDS.find(kind)
	if Run.act != act or Run.map.is_empty():
		WorldMap.start_act(act)
	Run.gold = maxi(Run.gold, Run.wages_due())
	if WorldMap.arrive(Run.map["boss"], true) == "battle":
		SaveGame.save("departed")
		SceneSwap.go(get_tree(), UI.BATTLE_SCENE)



func _set_coin(button: Button, icon_id: String) -> void:
	button.icon = Icons.texture(icon_id)
	button.add_theme_constant_override("icon_max_width", 18)



func _set_button_icon(button: Button, id: String, width: int = 20) -> void:
	button.icon = load("res://images/%s.png" % id) if id.begins_with("ui/") else Icons.texture(id)
	button.add_theme_constant_override("icon_max_width", width)



func _set_item_icon(button: Button, id: String, width: int = 34) -> void:
	button.icon = Equipment.icon(id)
	button.add_theme_constant_override("icon_max_width", width)



func _make_icon_button(icon_path: String, color: Color) -> Button:
	var button:= UI.make_button("", hover_sound)
	button.icon = load(icon_path)
	button.add_theme_constant_override("icon_max_width", 30)
	button.add_theme_font_size_override("font_size", UI.fs(15))
	button.custom_minimum_size.y = 40
	button.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, _glow_style(color, state == "hover"))
	return button



func _glow_style(color: Color, lit: bool) -> StyleBoxFlat:
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(color, 0.32 if lit else 0.2)
	style.border_color = color
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style



const SELLABLE_COLOR:= Color(0.55, 0.9, 0.75)



func _squeeze_row(row: HBoxContainer, shrinkables: Array, narrowest:= 70.0) -> void:
	await get_tree().process_frame
	if not is_instance_valid(row) or not row.is_inside_tree():
		return
	var room:= get_viewport_rect().size.x - 2.0 * maxf(0.0, row.global_position.x)
	var over:= row.get_combined_minimum_size().x - room
	if over <= 0.0:
		return
	var gaps:= maxi(1, row.get_child_count() - 1)
	var gap:= row.get_theme_constant("separation")
	var new_gap:= maxi(4, gap - ceili(over / gaps))
	row.add_theme_constant_override("separation", new_gap)
	over -= (gap - new_gap) * gaps
	var buttons:= shrinkables.filter(func(one): return is_instance_valid(one))
	buttons.sort_custom(func(a, b): return a.get_combined_minimum_size().x > b.get_combined_minimum_size().x)
	for button in buttons:
		if over <= 0.0:
			break
		var natural: float = button.get_combined_minimum_size().x
		var cut:= minf(over, natural - narrowest)
		if cut <= 0.0:
			continue
		if button.tooltip_text == "":
			button.tooltip_text = button.text
		button.custom_minimum_size.x = natural - cut

		UI.raw_depth += 1
		UI.fit_button(button, button.get_theme_font_size("font_size"), UI.FONT_MIN)
		UI.raw_depth -= 1
		over -= cut




func _squeeze_top_row(top: HBoxContainer) -> void:
	await get_tree().process_frame
	if not is_instance_valid(top) or not is_instance_valid(calamity_button) or not top.is_inside_tree():
		return
	var room:= get_viewport_rect().size.x - 2.0 * maxf(0.0, top.global_position.x)
	var over:= top.get_combined_minimum_size().x - room
	if over <= 0.0:
		return
	var natural:= calamity_button.get_combined_minimum_size().x
	calamity_button.clip_text = true
	calamity_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	calamity_button.custom_minimum_size.x = maxf(90.0, natural - over)
	calamity_button.tooltip_text = calamity_button.text.replace("\n", " ") + "\n" + L.t("camp.calamity_tip")



var fit_glow: Tween






func _refresh_fit_button() -> void:
	var fresh:= Fittings.new_count()
	fit_button.text = L.t("camp.fit_button", { "count": Run.fittings.size() }) + (L.t("camp.fit_new_mark", { "n": fresh }) if fresh > 0 else "")
	fit_button.tooltip_text = L.t("camp.fit_button_tip") + ("\n" + L.t("camp.fit_new_tip", { "n": fresh }) if fresh > 0 else "")
	if fresh > 0:
		fit_button.add_theme_color_override("font_color", GOLD_COLOR)
		fit_button.add_theme_color_override("font_hover_color", GOLD_COLOR.lightened(0.3))
	else:
		fit_button.remove_theme_color_override("font_color")
		fit_button.remove_theme_color_override("font_hover_color")
	if pack_button == null:
		return
	var counts:= sellable_counts_text()
	pack_button.visible = counts != "" or not Run.consumables.is_empty()

	pack_button.text = L.t("camp.pack_button_short", { "count": Run.goods.size() + Run.cargo.size() + Run.consumables.size() })
	pack_button.tooltip_text = L.t("camp.pack_tip", { "goods": Run.goods.size(), "used": Trade.used(), "capacity": Trade.capacity(), "items": Run.consumables.size() })
	if counts == "":
		pack_button.remove_theme_color_override("font_color")
		pack_button.remove_theme_color_override("font_hover_color")
		for state in ["normal", "hover", "pressed"]:
			pack_button.remove_theme_stylebox_override(state)
		if fit_glow != null and fit_glow.is_valid():
			fit_glow.kill()
		pack_button.modulate = Color.WHITE
		return
	pack_button.add_theme_color_override("font_color", SELLABLE_COLOR)
	pack_button.add_theme_color_override("font_hover_color", SELLABLE_COLOR.lightened(0.3))
	for state in ["normal", "hover", "pressed"]:
		var style:= _glow_style(SELLABLE_COLOR, state == "hover")
		style.content_margin_left = 6
		style.content_margin_right = 8
		style.content_margin_top = 2
		style.content_margin_bottom = 2
		pack_button.add_theme_stylebox_override(state, style)
	if fit_glow == null or not fit_glow.is_valid():
		fit_glow = pack_button.create_tween().set_loops()
		fit_glow.tween_property(pack_button, "modulate", Color(1.25, 1.3, 1.25), 0.7).set_trans(Tween.TRANS_SINE)
		fit_glow.tween_property(pack_button, "modulate", Color.WHITE, 0.7).set_trans(Tween.TRANS_SINE)



const CARGO_FULL_COLOR:= Color(1.0, 0.62, 0.3)



static func trade_tab_text() -> String:
	return L.t("camp.trade_tab") if Trade.used() <= 0 else L.t("camp.trade_tab_cargo", { "used": Trade.used(), "capacity": Trade.capacity() })



static func sellable_counts_text() -> String:
	var parts: PackedStringArray = []
	if not Run.goods.is_empty():
		parts.append(L.t("camp.pack.goods", { "count": Run.goods.size() }))
	if not Run.cargo.is_empty():
		parts.append(L.t("camp.pack.cargo", { "count": Run.cargo.size() }))
	return L.t("camp.pack.sep").join(parts)



func _pulse(button: Control) -> void:
	var tween:= button.create_tween().set_loops()
	tween.tween_property(button, "modulate", Color(1.35, 1.3, 1.1), 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_property(button, "modulate", Color.WHITE, 0.6).set_trans(Tween.TRANS_SINE)



func _make_action(text: String, on_pressed: Callable, enabled: bool) -> Button:
	var button:= UI.make_button(text, hover_sound)
	button.add_theme_font_size_override("font_size", UI.fs(14))
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = not enabled
	button.pressed.connect(on_pressed)
	return button




func _make_unit_panel(merc: Merc, picture_height: float, compare: bool = false) -> VBoxContainer:
	var panel:= PanelContainer.new()

	var tight:= compare or _tight_panel(merc)
	panel.custom_minimum_size.x = TIGHT_PANEL_WIDTH if tight else PANEL_WIDTH


	if not compare and merc in Battle.party:
		panel.custom_minimum_size.x = _party_card_width()
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.set_corner_radius_all(8)
	style.set_content_margin_all(6)

	if compare or tight:
		style.content_margin_top = 4
		style.content_margin_bottom = 4

	if merc == selected_merc:
		style.border_color = GOLD_COLOR
		style.set_border_width_all(2)
		style.bg_color = Color(0.209, 0.164, 0.128)
	panel.add_theme_stylebox_override("panel", style)


	panel.set_meta("merc_panel", true)
	panel.gui_input.connect(_on_merc_panel_input.bind(merc))
	DetailPopup.mark_merc(panel, merc)
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	panel.add_child(column)
	var picture:= TextureRect.new()
	picture.texture = merc.image
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size.y = picture_height
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(picture)

	var name_label:= UI.make_label((L.t("camp.keystone_tag") if merc.keystone else "") + merc.called(), 14 if compare else 17)


	if compare:
		UI.fit_text(name_label, 14, 12)
	else:

		UI.fit_text(name_label, 17, 11 if tight else 13, not tight)
	if merc.keystone:
		name_label.add_theme_color_override("font_color", GOLD_COLOR)

	if not compare and merc in Battle.party and picture_height <= 40.0:
		column.remove_child(picture)
		var head:= HBoxContainer.new()
		head.name = "UnitHead"
		head.alignment = BoxContainer.ALIGNMENT_CENTER
		head.add_theme_constant_override("separation", 4)
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.custom_minimum_size = Vector2(picture_height, picture_height) if not tight else Vector2(28, 28)
		head.add_child(picture)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		head.add_child(name_label)
		column.add_child(head)
	else:
		column.add_child(name_label)

	column.add_child(UI.make_job_line(merc.job_name, merc.tier, 13, SUB_COLOR))
	var marks:= Icons.merc_marks(merc, 16 if compare else 20)

	var mood_word:= Chatter.word_chip(merc, 11 if compare else 12)
	if mood_word != null:
		marks.append(mood_word)
	if not marks.is_empty():
		var marks_row:= Icons.row(marks)
		marks_row.name = "UnitMarks"
		column.add_child(marks_row)

	var numbers: Container = HFlowContainer.new() if tight or (not compare and merc in Battle.party) else HBoxContainer.new()
	numbers.name = "UnitNumbers"
	numbers.set("alignment", BoxContainer.ALIGNMENT_CENTER)
	numbers.add_theme_constant_override("separation", 7)
	numbers.add_theme_constant_override("h_separation", 5)
	numbers.add_theme_constant_override("v_separation", 0)
	numbers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon_size:= 16 if tight else 18
	var number_size:= 13 if tight else 15
	if compare:
		icon_size = 14
		number_size = 12
		numbers.add_theme_constant_override("h_separation", 4)
	numbers.add_child(Icons.number("hp", "HP", "%d / %d" % [merc.hp, merc.max_hp], "", icon_size, number_size))
	if merc.starting_armor() > 0:
		numbers.add_child(_make_armor_number(merc, icon_size, number_size, not compare and merc in Battle.party))

	var hard: int = merc.sturdy() + Supplies.stat("sturdy_all")
	if hard > 0:
		numbers.add_child(Icons.number("sturdy", L.t("camp.stat.sturdy", { "hard": hard }), str(hard), L.t("camp.stat.sturdy_tip", { "hard": hard }), icon_size, number_size))

	numbers.add_child(Icons.number("wage", L.t("camp.stat.wage"), str(merc.wage()), L.t("camp.stat.wage_tip"), icon_size, number_size, GOLD_COLOR))


	if compare or (merc in Battle.party and not _tight_panel(merc)):
		var deck_chip:= Icons.number("deck", L.t("camp.stat.cards"), L.t("camp.stat.card_count", { "count": merc.card_count(), "limit": Merc.CARD_LIMIT }), L.t("camp.stat.cards_tip", { "limit": Merc.CARD_LIMIT }), icon_size, number_size, GOLD_COLOR if merc.card_count() >= Merc.CARD_LIMIT else Color(1, 1, 1))
		numbers.add_child(deck_chip)

		if merc in Battle.party:
			deck_chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			for part in [deck_chip] + deck_chip.get_children():
				(part as Control).tooltip_text = L.t("camp.stat.cards_tip", { "limit": Merc.CARD_LIMIT }) + "\n" + L.t("header.party_deck_tip")
			TopHeader._make_pressable_static(deck_chip, func():
				var view:= DeckView.open(self, hover_sound, DeckView.BY_OWNER, merc)
				view.offset_top = TopHeader.room(top_header))
	column.add_child(numbers)
	return column



func _tight_panel(merc: Merc) -> bool:
	return Battle.party.size() >= 4 and merc in Battle.party




const PARTY_CARD_MIN:= 168.0
func _party_card_width() -> float:
	var count: int = Battle.party.size()
	if count < 4:
		return PANEL_WIDTH
	var view_width: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	var room: float = view_width - 16.0 - 12.0 - 16.0 - INFO_MIN_FREE - 6.0 * (count - 1) - 2.0
	return clampf(floorf(room / count), PARTY_CARD_MIN, PANEL_WIDTH)



func _tighten(button: Button, font_size: int = 12) -> void:
	button.add_theme_font_size_override("font_size", UI.fs(font_size))
	button.clip_text = true



func _path_line(merc: Merc) -> String:
	if merc.technique_card() != null:
		return L.t("camp.technique_line", { "card": merc.technique_card().shown_name() })
	return ""



func _make_merc_panel(merc: Merc, is_front: bool) -> Control:

	var column:= _make_unit_panel(merc, 38)

	column.add_theme_constant_override("separation", 1)
	if _path_line(merc) != "":
		var gear_label:= UI.make_label(_path_line(merc), 12)
		gear_label.add_theme_color_override("font_color", SUB_COLOR)

		gear_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		gear_label.tooltip_text = _path_line(merc)
		gear_label.mouse_filter = Control.MOUSE_FILTER_PASS

		var marks_row:= column.get_node_or_null("UnitMarks")
		if marks_row != null:

			var text_width: float = gear_label.get_theme_font("font").get_string_size(gear_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(12)).x + 6.0
			gear_label.custom_minimum_size.x = minf(text_width, _party_card_width() - 14.0)


			var room_x: float = _party_card_width() - 14.0
			var line_x:= 0.0
			for chip in marks_row.get_children():
				var chip_x: float = (chip as Control).get_combined_minimum_size().x
				line_x = chip_x + 3.0 if line_x > 0.0 and line_x + chip_x > room_x else line_x + chip_x + 3.0
			if _tight_panel(merc) and line_x > 0.0 and line_x + text_width > room_x:
				gear_label.free()
			else:
				marks_row.add_child(gear_label)
		else:
			column.add_child(gear_label)


	var tight:= _tight_panel(merc)
	var gear_buttons:= HBoxContainer.new()
	gear_buttons.add_theme_constant_override("separation", 2)
	column.add_child(gear_buttons)
	for slot in Equipment.SLOTS:
		var slot_id:= merc.slot_item(slot)
		var item_button:= _make_action(
			Heirlooms.merc_label(merc, slot) if slot_id != "" else L.t("camp.slot_none." + slot),
			_open_item_picker.bind(merc, slot), not merc.gear_locked(slot))
		item_button.name = "MercGear_%s" % slot
		item_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_button.custom_minimum_size.x = 40
		item_button.clip_text = true
		item_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

		UI.fit_button(item_button, 14, 11)
		if slot_id != "":
			Grades.paint(item_button, Grades.of_item(slot_id))
		else:
			item_button.add_theme_color_override("font_color", SUB_COLOR)

		if slot_id != "":
			_set_item_icon(item_button, slot_id, 20)
		else:
			_set_button_icon(item_button, "slot_armor" if slot == Equipment.ARMOR else "slot_weapon", 20)
		if merc.gear_locked(slot):

			item_button.add_theme_color_override("font_disabled_color", GOLD_COLOR)
		if slot_id != "":

			item_button.tooltip_text = "%s\n%s%s%s" % [
				Heirlooms.merc_label(merc, slot), Equipment.describe(slot_id),
				L.t("camp.armor_worn", { "now": merc.gear_armor() - merc.worn_lost(), "max": merc.gear_armor() }) if slot == Equipment.ARMOR and merc.worn_lost() > 0 else "",
				"\n" + Heirlooms.story(Heirlooms.of_merc(merc, slot)) if Heirlooms.of_merc(merc, slot) >= 0 else ""]
		else:
			item_button.tooltip_text = L.t("camp.slot_empty_tip", { "slot": Equipment.slot_name(slot), "slot2": Equipment.slot_name(slot) })
		_tighten(item_button, 12 if tight else 13)

		if tight:
			item_button.icon = null
		gear_buttons.add_child(item_button)

	var need:= merc.merit_goal()
	var ready_now: bool = merc.can_promote() or merc.can_drill()
	var merit_line:= Icons.number("merit", L.t("camp.stat.merit"), "%d / %d" % [merc.merit, need] if need > 0 else L.t("camp.stat.merit_max", { "amount": merc.merit }),
		L.t("camp.stat.merit_tip"), 18, 15, GOLD_COLOR if ready_now else Color.WHITE)

	if merc.drill_count_text() != "":
		merit_line.tooltip_text = merc.drill_count_text() + "\n" + merit_line.tooltip_text


	var unit_numbers:= column.get_node_or_null("UnitNumbers")
	if unit_numbers != null:
		unit_numbers.add_child(merit_line)
	else:
		column.add_child(merit_line)

	if need > 0:
		var merit_bar:= ProgressBar.new()
		merit_bar.show_percentage = false
		merit_bar.custom_minimum_size.y = 6
		merit_bar.max_value = need
		merit_bar.value = mini(merc.merit, need)
		merit_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var merit_fill:= StyleBoxFlat.new()
		merit_fill.bg_color = GOLD_COLOR if ready_now else Color(0.55, 0.7, 0.95)
		merit_bar.add_theme_stylebox_override("fill", merit_fill)
		column.add_child(merit_bar)
		if unit_numbers != null:
			column.move_child(merit_bar, unit_numbers.get_index() + 1)
		if merc == merit_given and Effects.enabled:
			merit_bar.value = mini(merc.merit - 1, need)
			merit_bar.create_tween().tween_property(merit_bar, "value", float(mini(merc.merit, need)), 0.35)


	var room:= Run.merit_room(merc)
	var full_up: bool = merc in Run.eligible and room <= 0
	var with_room: bool = not full_up and merc in Run.eligible and Run.free_merit > 0
	var give_text:= L.t("camp.merit.give_room", { "free": Run.free_merit }) if with_room else L.t("camp.merit.give", { "free": Run.free_merit })
	var merit_button:= _make_action(L.t("camp.merit.camp_limit", { "limit": Run.MERIT_GIVE_LIMIT }) if full_up else give_text,
		give_merit.bind(merc), Run.can_give_merit(merc))
	_set_coin(merit_button, "merit")
	merit_button.tooltip_text = L.t("camp.merit.give_tip", { "limit": Run.MERIT_GIVE_LIMIT, "room": room })
	merit_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if tight:
		_tighten(merit_button, 13)

		merit_button.icon = null
		merit_button.size_flags_horizontal = Control.SIZE_FILL
		merit_button.custom_minimum_size.x = 62
	var merit_row:= HBoxContainer.new()
	merit_row.name = "MeritRow"
	merit_row.add_theme_constant_override("separation", 4)
	merit_row.add_child(merit_button)

	if not full_up:
		merit_button.tooltip_text = merit_button.text + "\n" \
		+merit_button.tooltip_text
		merit_button.text = L.t("camp.merit.give_short")
	UI.fit_button(merit_button, 14, 12, true)

	if Run.merit_pending() and merc in Run.merit_takers():
		_add_merit_glow(merit_button)


	if with_room and tight:
		merit_line.tooltip_text = L.t("camp.merit.room", { "room": room }) + "\n" + merit_line.tooltip_text
	elif with_room:
		var room_label:= UI.make_label(L.t("camp.merit.room", { "room": room }), 13 if tight else 14)
		room_label.name = "MeritRoom"
		room_label.add_theme_color_override("font_color", SUB_COLOR)
		room_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER

		merit_line.add_child(room_label)
	column.add_child(merit_row)
	var next_id:= merc.next_type()
	var promote_text:= L.t("camp.promote.to", { "job": MercTypes.job_name(next_id) }) if next_id != "" else L.t("camp.promote.cannot")
	var promote_button:= _make_action(promote_text, promote.bind(merc), merc.can_promote())

	if next_id != "":
		promote_button.tooltip_text = L.t("camp.promote.tip", { "tier": merc.tier, "next": merc.tier + 1, "steps": Paths.steps_text(merc.tier + 1, merc.path != "") })

		var climbed:= promoted_preview(merc)
		var team: Array = promotion_team_wages(merc, climbed)
		promote_button.tooltip_text += L.t("camp.promote.tip_tail", { "wage_line": promotion_wage_line(merc, climbed, team[0], team[1]) })

	if merc.needs_choice() and promoting == null:

		var pending:= UI.make_label(L.t("camp.promote.pending_short"), 12)
		pending.tooltip_text = L.t("camp.promote.pending", { "text": Paths.pending_text(merc) })
		pending.mouse_filter = Control.MOUSE_FILTER_PASS
		pending.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pending.add_theme_color_override("font_color", GOLD_COLOR)
		column.add_child(pending)

	var drilling: bool = merc.drilling()
	if drilling:
		promote_button = _make_action(merc.drill_next_text(), open_drill.bind(merc), merc.can_drill())
		promote_button.tooltip_text = L.t("camp.drill.tip", { "next": merc.drill_next_text(), "amount": merc.drill_merit(merc.drills.size() + 1), "step": Merc.DRILL_STEP })

		promote_button.name = "DrillButton"
		promote_button.set_meta("merc", merc)

	if merc.tier_capped() and not drilling:
		promote_button = _make_action(L.t("camp.promote.capped"), func(): pass, false)
		promote_button.name = "CappedButton"

		var capped_key: String = "camp.promote.capped_tip_goblin" if Origins.ORIGINS.get(Run.origin, {}).has("tier_cap_kins") else "camp.promote.capped_tip"
		promote_button.tooltip_text = L.t(capped_key, { "origin": Origins.origin_name(Run.origin), "tier": merc.tier_cap() })

	if DragonEgg.is_dragon(merc):
		promote_button = _make_action(L.t("egg.promote.no"), func(): pass, false)
		promote_button.name = "CappedButton"
		promote_button.tooltip_text = L.t("egg.promote.tip")
	if merc.can_promote() or (drilling and merc.can_drill()):

		promote_button.text = "★ " + promote_button.text
		promote_button.add_theme_color_override("font_color", GOLD_COLOR)
		promote_button.add_theme_color_override("font_hover_color", GOLD_COLOR)
		for state in ["normal", "hover", "pressed"]:
			promote_button.add_theme_stylebox_override(state, _glow_style(GOLD_COLOR, state == "hover"))


		if drilling:
			_pulse(promote_button)
	if tight:
		_tighten(promote_button)

	UI.fit_button(promote_button, 12 if tight else 14, 10 if tight else 11, true)
	promote_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	merit_row.add_child(promote_button)

	var bottom:= HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 4)
	column.add_child(bottom)
	var forward:= _make_action(L.t("camp.forward"), move_forward.bind(merc), not is_front)
	forward.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(forward)

	var more_button:= _make_action(L.t("camp.more_actions"), func(): pass, true)
	more_button.name = "MercMore"
	more_button.custom_minimum_size.x = UI.PRESS_MIN
	more_button.tooltip_text = L.t("camp.more_actions_tip")
	more_button.pressed.connect(func(): _open_merc_more(merc, more_button))
	bottom.add_child(more_button)
	return column.get_parent()



func _open_merc_more(merc: Merc, anchor: Control) -> void:
	var old:= get_node_or_null("MercMoreMenu")
	if old != null:
		old.queue_free()
	var veil:= Control.new()
	veil.name = "MercMoreMenu"
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.z_index = 40
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			veil.queue_free())
	add_child(veil)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.118, 0.092, 0.072, 0.98)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	veil.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var entries: Array = [[L.t("camp.dismiss"), ask_dismiss.bind(merc), Battle.party.size() > 1 and not merc.keystone, "MercDismiss"]]

	if Dev.available() and merc.next_type() != "":
		entries.append(["昇", _dev_promote.bind(merc), true, "DevPromote"])
	if Dev.available():
		entries.append(["名", _dev_epithet.bind(merc), true, "DevEpithet"])
	if Dev.active():
		entries.append([L.t("dev.camp.card"), _dev_pick_card.bind(merc), true, "DevCard"])
	for entry in entries:
		var action: Callable = entry[1]
		var button:= _make_action(entry[0], func():
			veil.queue_free()
			action.call(), entry[2])
		button.name = entry[3]
		button.custom_minimum_size = Vector2(180, UI.PRESS_MIN)
		box.add_child(button)
	panel.reset_size()
	var size: Vector2 = panel.get_combined_minimum_size()
	var spot: Vector2 = anchor.get_global_rect().position + Vector2(0, -size.y - 6)
	var view: Vector2 = get_viewport_rect().size
	panel.position = Vector2(clampf(spot.x, 8.0, view.x - size.x - 8.0), clampf(spot.y, 8.0, view.y - size.y - 8.0))



func _make_recruit_panel(index: int) -> Control:
	var merc: Merc = recruits[index]
	if merc == null:
		var empty:= UI.make_label(L.t("camp.recruit.hired"), 15)
		empty.custom_minimum_size.x = TIGHT_PANEL_WIDTH
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty.add_theme_color_override("font_color", SUB_COLOR)
		return empty

	var column:= _make_compare_panel(merc, true)
	var cost:= hire_cost(merc)
	var hire_base: int = Run.uncredited(hire_cost.bind(merc))
	var text:= L.t("camp.hire.button", { "cost": cost, "credit": credit_note(cost, hire_base, true) })

	if hire_percent(merc) != 100:
		text += L.t("camp.hire.percent", { "sign": L.t("camp.plus") if hire_percent(merc) > 100 else "−", "pct": absi(hire_percent(merc) - 100) })

	if Battle.party.size() + Quests.lent_count() >= Run.max_party():
		text += L.t("camp.hire.full")

	var shortfall:= wage_shortfall_after_hire(merc)
	var can_hire:= Battle.party.size() < Run.max_party() and Run.can_afford(cost)

	if Vows.join_block(merc) != "":
		text = Vows.join_block(merc)
		can_hire = false
	if can_hire and shortfall > 0:
		text += L.t("camp.hire.wage_short", { "short": shortfall })
	var hire_button:= _make_action(text, _on_hire_pressed.bind(index), can_hire)
	if text.begins_with(L.t("camp.hire.word")):
		_set_coin(hire_button, "gold")
	if can_hire and shortfall > 0:
		hire_button.add_theme_color_override("font_color", COST_COLOR)
		hire_button.add_theme_color_override("font_hover_color", COST_COLOR)
	_tint_credit(hire_button, cost, hire_base)
	hire_button.add_theme_font_size_override("font_size", UI.fs(13))

	var base_tip:= Paths.base_note(merc.path) if merc.path != "" else L.t("path.base_note_any")
	hire_button.tooltip_text = (hire_button.tooltip_text + "\n" if hire_button.tooltip_text != "" else "") + base_tip
	column.add_child(hire_button)

	var formation_gain:= Battle.formation_change(Supplies.party_count(), Supplies.party_count() + 1)
	if formation_gain != "" and Battle.party.size() < Run.max_party() and Vows.join_block(merc) == "":
		var gain_label:= UI.make_label(L.t("camp.hire.formation", { "gain": formation_gain }), 13)
		gain_label.name = "FormationGain"
		gain_label.add_theme_color_override("font_color", Color(0.6, 0.9, 1.0))
		gain_label.tooltip_text = L.t("camp.hire.formation_tip")
		gain_label.mouse_filter = Control.MOUSE_FILTER_PASS
		column.add_child(gain_label)

	column.get_parent().mouse_entered.connect(_fill_wage_after.bind(merc))

	column.get_parent().mouse_entered.connect(func(): Guide.short_of_gold(self, hire_cost(merc), "camp"))
	column.get_parent().mouse_exited.connect(_fill_wage_after.bind(null))
	return column.get_parent()





func _make_compare_panel(merc: Merc, is_recruit: bool) -> VBoxContainer:
	var column:= _make_unit_panel(merc, COMPARE_PICTURE, true)
	var panel: PanelContainer = column.get_parent()
	panel.name = "Recruit" if is_recruit else "Compare"
	if merc != selected_merc:
		var style: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
		style.border_color = Color(COMPARE_RECRUIT_COLOR if is_recruit else COMPARE_PARTY_COLOR, 0.75)
		style.set_border_width_all(1)
		panel.add_theme_stylebox_override("panel", style)

	var technique_label:= UI.make_label(_path_line(merc) if _path_line(merc) != "" else L.t("camp.technique_none"), 12)
	technique_label.add_theme_color_override("font_color", GOLD_COLOR if _path_line(merc) != "" else SUB_COLOR)
	technique_label.clip_text = true
	technique_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	column.add_child(technique_label)

	if is_recruit:
		_add_combo_hire_line(column, merc, 12)


	var gear_row:= HBoxContainer.new()
	gear_row.add_theme_constant_override("separation", 3)
	gear_row.alignment = BoxContainer.ALIGNMENT_CENTER
	gear_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for slot in Equipment.SLOTS:
		var slot_id:= merc.slot_item(slot)
		var gear_icon:= TextureRect.new()
		gear_icon.texture = Equipment.icon(slot_id) if slot_id != "" else Icons.texture("slot_armor" if slot == Equipment.ARMOR else "slot_weapon")
		gear_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gear_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gear_icon.custom_minimum_size = Vector2(16, 16)
		gear_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gear_row.add_child(gear_icon)
		var gear_label:= UI.make_label(Heirlooms.merc_label(merc, slot) if slot_id != "" else L.t("camp.none"), 12)
		gear_label.clip_text = true
		gear_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		gear_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gear_label.custom_minimum_size.x = 30

		UI.fit_text(gear_label, 12, 11)
		gear_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		if slot_id != "":
			Grades.paint(gear_label, Grades.of_item(slot_id))
		else:
			gear_label.add_theme_color_override("font_color", SUB_COLOR)
		gear_row.add_child(gear_label)
	column.add_child(gear_row)
	return column




func _on_merc_panel_input(event: InputEvent, merc: Merc) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		accept_event()
		select_merc(merc)



func clear_selected_merc() -> void:
	if selected_merc == null:
		return
	selected_merc = null
	_refresh()



func keeps_merc_info(point: Vector2) -> bool:
	if info_side != null and info_side.is_visible_in_tree() and info_side.get_global_rect().has_point(point):
		return true
	for node in find_children("*", "Control", true, false):
		var control:= node as Control
		if not (control is BaseButton or control is ScrollBar or control.has_meta("merc_panel")):
			continue
		if control.is_visible_in_tree() and control.get_global_rect().has_point(point):
			if control is BaseButton and (control as BaseButton).mouse_filter == Control.MOUSE_FILTER_IGNORE:
				continue
			return true
	return false



func select_merc(merc: Merc) -> void:
	selected_merc = null if merc == selected_merc else merc
	_refresh()



func _restore_info() -> void:
	if selected_merc != null:
		_show_info(selected_merc)





func _make_rename_button() -> TextureButton:

	var button:= TextureButton.new()
	button.name = "RenameButton"
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var brush:= TextureRect.new()
	brush.name = "Brush"
	brush.texture = Icons.texture("rename_brush")
	brush.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	brush.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brush.custom_minimum_size = Vector2(30, 30)
	brush.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	brush.grow_horizontal = Control.GROW_DIRECTION_BOTH
	brush.grow_vertical = Control.GROW_DIRECTION_BOTH
	brush.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(brush)
	button.mouse_exited.connect(func(): button.modulate = Color.WHITE)
	button.mouse_entered.connect(func(): button.modulate = Color(1.25, 1.15, 0.8))
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_NONE
	button.tooltip_text = L.t("r494.rename.tip")
	button.mouse_entered.connect(hover_sound.play)
	button.pressed.connect(func():
		if selected_merc != null:
			open_rename(selected_merc))
	button.hide()
	return button



func open_rename(merc: Merc) -> void:
	if merc == null or merc not in Battle.party:
		return
	close_rename()
	rename_overlay = ColorRect.new()
	rename_overlay.name = "Rename"
	rename_overlay.color = Color(0, 0, 0, 0.7)
	rename_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	rename_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	rename_overlay.z_index = 60
	UI.mark_modal(rename_overlay)
	add_child(rename_overlay)
	var panel:= PanelContainer.new()
	panel.name = "RenamePanel"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.126, 0.098)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size.x = 460
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.offset_top = 48
	rename_overlay.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var title:= UI.make_label(L.t("r494.rename.title"), 20)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(title)
	var field:= LineEdit.new()
	field.name = "NameField"
	field.text = merc.display_name
	field.max_length = Merc.NAME_LIMIT
	field.placeholder_text = L.t("r494.rename.placeholder")
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.custom_minimum_size = Vector2(0, 44)
	field.add_theme_font_size_override("font_size", UI.fs(20))
	field.select_all_on_focus = true
	field.virtual_keyboard_enabled = true
	box.add_child(field)
	var hint:= UI.make_label(L.t("r494.rename.hint", { "limit": Merc.NAME_LIMIT }), 13)
	hint.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(hint)
	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var ok:= _make_action(L.t("r494.rename.ok"), func(): rename_merc(merc, field.text), Merc.clean_name(field.text) != "")
	ok.name = "RenameOk"
	ok.custom_minimum_size = Vector2(120, 40)
	row.add_child(ok)
	var cancel:= _make_action(L.t("r494.rename.cancel"), close_rename, true)
	cancel.name = "RenameCancel"
	cancel.custom_minimum_size = Vector2(120, 40)
	row.add_child(cancel)

	field.text_changed.connect(func(text: String): ok.disabled = Merc.clean_name(text) == "")
	field.text_submitted.connect(func(text: String):
		if Merc.clean_name(text) != "":
			rename_merc(merc, text))
	field.grab_focus.call_deferred()



func rename_merc(merc: Merc, text: String) -> bool:
	var old_name:= merc.display_name if merc != null else ""
	if merc == null or not merc.rename(text, Battle.party):
		return false
	Tally.rename(old_name, merc.display_name)
	close_rename()
	_refresh()
	return true


func close_rename() -> void:
	if rename_overlay != null and is_instance_valid(rename_overlay):
		rename_overlay.queue_free()
	rename_overlay = null


func _rename_open() -> bool:
	return rename_overlay != null and is_instance_valid(rename_overlay) and not rename_overlay.is_queued_for_deletion()



func _show_info(merc: Merc) -> void:
	if merc == null:

		_set_info_text(L.t("camp.info.pick"))

		_show_info_float(false)

		if Endless.active():
			var endless_rows: Array = [{ "section": Endless.title() },
				{ "icon": "map_fight", "name": L.t("endless.info.next"), "text": Endless.foe_names(Run.endless_wave) + (L.t("endless.boss_mark") if Endless.is_boss(Run.endless_wave) else "") },

				{ "icon": "intent_attack", "name": L.t("endless.info.power"), "text": L.t("endless.info.power_surge" if Endless.surging(Run.endless_wave) else "endless.info.power_text", { "power": Endless.power_text(Run.endless_wave) }) },
				{ "icon": "map_rest", "name": L.t("endless.info.rest"), "text": L.t("endless.info.rest_text", { "left": Endless.rest_left(), "percent": Endless.REST_HEAL_PERCENT }) },
				{ "icon": "card_big", "name": L.t("endless.info.rare"), "text": L.t("endless.info.rare_text", { "left": Endless.RARE_EVERY - (Run.endless_wave - 1) % Endless.RARE_EVERY }) }]

			if Endless.loop_of(Run.endless_wave) > 0:
				endless_rows.append({ "icon": "map_fight", "name": L.t("endless.info.loop"), "text": L.t("endless.info.loop_only", { "loop": Endless.loop_of(Run.endless_wave) + 1 }) })

			if Endless.empire_wave(Run.endless_wave):
				endless_rows.append({ "icon": "faction_empire", "name": L.t("enemy.faction.empire"), "text": L.t("empire.camp_hint") })
			info_rows.add_child(UI.icon_rows(endless_rows, INFO_WIDTH - 34, 14, 24))
		var rows: Array = [{ "section": L.t("camp.info.rules") },
			{ "icon": "merit", "name": L.t("camp.info.merit"), "text": L.t("camp.info.merit_text") },
			{ "icon": UI.make_stars(2, 13), "name": L.t("camp.info.promote"), "text": L.t("camp.info.promote_text") },
			{ "icon": "hp", "name": L.t("camp.info.hp"), "text": L.t("camp.info.hp_text") + (L.t("camp.info.hp_win", { "percent": Run.natural_heal_percent() }) if Run.natural_heal_percent() > 0 else "") },
			{ "icon": "map_town", "name": L.t("camp.info.sell"), "text": L.t("camp.info.sell_text") },
			{ "icon": "wage", "name": L.t("camp.info.wage"), "text": L.t("camp.info.wage_text") }]

		if Endless.active():
			rows = rows.slice(0, 3)
		info_rows.add_child(UI.icon_rows(rows, INFO_WIDTH - 34, 14, 24))
		return

	_set_info_text(L.t("camp.info.merc", { "called": merc.called(), "job": merc.job_name }))

	if rename_button != null:
		rename_button.visible = merc in Battle.party

	var numbers:= HFlowContainer.new()
	numbers.add_theme_constant_override("h_separation", 12)
	numbers.add_theme_constant_override("v_separation", 2)
	info_rows.add_child(numbers)
	numbers.add_child(UI.make_stars(merc.tier, 16))
	numbers.add_child(Icons.number("hp", "HP", "%d / %d" % [merc.hp, merc.max_hp], "", 20, 16))
	numbers.add_child(Icons.number("wage", L.t("camp.stat.wage"), str(merc.wage()), L.t("camp.stat.wage_short_tip"), 20, 16))
	numbers.add_child(Icons.number("armor", L.t("camp.stat.armor"), merc.armor_text(),
		L.t("camp.stat.armor_tip", { "now": merc.armor_now(), "max": merc.max_armor(), "innate": merc.innate_armor() }), 20, 16,
		REPAIR_LOW_COLOR if merc.lost_armor() > 0 else Color.WHITE))
	if merc.keystone:
		info_rows.add_child(Icons.line(Icons.chip("leader", L.t("camp.keystone"), "", 20), L.t("camp.keystone_text"), 14, GOLD_COLOR))

	if merc.undead:
		info_rows.add_child(Icons.line(Icons.chip("undead", L.t("icons.undead"), L.t("dead452.icons.undead_tip"), 20), DeadBand.rule_line(), 14, Merc.BONE_TINT))

		if DeadBand.special_line(merc) != "":
			info_rows.add_child(Icons.line(Icons.chip("undead", L.t("icons.undead"), L.t("dead452.icons.undead_tip"), 20), DeadBand.special_line(merc), 14, Merc.BONE_TINT))

	if DeadBand.is_necromancer(merc):
		var soul_text:= UI.make_label(DeadBand.info_text(), 13)
		soul_text.name = "SoulInfo"
		soul_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		soul_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		soul_text.add_theme_color_override("font_color", SoulMenu.BORDER)
		info_rows.add_child(soul_text)

	for row in Icons.merc_lines(merc, 20, 13):
		info_rows.add_child(row)

	var history_title:= UI.make_label(UI.glue(L.t("camp.history.title", { "growth": merc.growth_text() })), 13)
	history_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	history_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	history_title.add_theme_color_override("font_color", SUB_COLOR)

	history_title.set_meta("info_temp", true)
	history_title.set_meta("info_history_title", true)
	info_right.add_child(history_title)
	var history_row:= HFlowContainer.new()
	history_row.add_theme_constant_override("h_separation", 12)
	history_row.set_meta("info_temp", true)

	history_row.set_meta("info_history", true)
	info_right.add_child(history_row)
	var history_tip: PackedStringArray = []
	for entry in [["map_fight", L.t("camp.history.battles"), merc.battles_survived], ["finisher", L.t("camp.history.kills"), merc.kills],
			["leader", L.t("camp.history.leaders"), merc.history.get("leaders", 0)], ["map_elite", L.t("camp.history.elites"), merc.history.get("elites", 0)],
			["intent_attack", L.t("camp.history.dealt"), merc.history.get("dealt", 0)], ["block", L.t("camp.history.blocked"), merc.history.get("guarded", 0)]]:

		if int(entry[2]) == 0:
			continue
		history_row.add_child(Icons.number(entry[0], entry[1], str(entry[2]), "", 16, 14))
		history_tip.append("%s %d" % [entry[1], int(entry[2])])

	if merc.history.get("duels", 0) > 0:
		history_row.add_child(UI.make_label(L.t("camp.history.duels", { "count": merc.history["duels"] }), 13))
	if merc.history.get("joined", "") != "":
		history_row.add_child(UI.make_label(L.t("camp.history.joined", { "text": merc.history["joined"] }), 13))
		history_tip.append(L.t("camp.history.joined", { "text": merc.history["joined"] }))
	history_title.tooltip_text = "\n".join(history_tip)
	history_title.mouse_filter = Control.MOUSE_FILTER_PASS

	for pair in merc.fitted_cards():
		info_rows.add_child(Icons.line(Fittings.chip(pair[1], 20), L.t("camp.fitted_line", { "card": pair[0], "fitting": Fittings.fitting_name(pair[1]), "text": Fittings.fitting_text(pair[1]) })))

	var cards_title:= UI.make_label(L.t("camp.cards_title_short", { "count": merc.card_count(), "limit": Merc.CARD_LIMIT }), 13)
	cards_title.tooltip_text = L.t("camp.cards_title", { "count": merc.card_count(), "limit": Merc.CARD_LIMIT })
	cards_title.mouse_filter = Control.MOUSE_FILTER_PASS
	cards_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	cards_title.add_theme_color_override("font_color", SUB_COLOR)

	cards_title.set_meta("info_temp", true)
	cards_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_right.add_child(cards_title)
	info_right.move_child(cards_title, 0)
	_fill_info_cards(merc)
	_fill_promotion_preview(merc)

	info_right.visible = true



func promoted_preview(merc: Merc) -> Merc:
	var next_id:= merc.next_type()
	if next_id == "":
		return null
	var preview:= Merc.new(next_id, "")
	preview.bonus_wage = merc.bonus_wage
	preview.traits = merc.traits.duplicate()
	preview.background = merc.background
	preview.epithet = merc.epithet
	preview.look = merc.look
	preview.notable = merc.notable
	preview.proven = merc.proven
	preview.path = merc.path
	preview.picked_cards = merc.picked_cards.duplicate()
	preview.perks = merc.perks.duplicate()
	preview.heir_tech = merc.heir_tech
	preview.learn(merc.technique)
	return preview



func promotion_team_wages(merc: Merc, other: Merc) -> Array:
	var swapped: Array = Battle.party.duplicate()
	var index:= swapped.find(merc)
	if index < 0 or other == null:
		return [Run.wages(Battle.party), Run.wages(Battle.party)]
	swapped[index] = other
	return [Run.wages(Battle.party), Run.wages(swapped)]




func promotion_wage_line(before: Merc, after: Merc, team_before: int, team_after: int) -> String:
	if before == null or after == null:
		return ""
	return L.t("camp.promotion_wage", { "wage": before.wage(), "wage2": after.wage(), "diff": "%+d" % (after.wage() - before.wage()), "team_before": team_before, "team_after": team_after })



func promotion_choice_wage_line(merc: Merc) -> String:
	if merc != promoting or promotion_backup.is_empty():
		return ""
	var before:= SaveGame.unpack_merc(promotion_backup)
	var swapped: Array = Battle.party.duplicate()
	var index:= swapped.find(merc)
	if index < 0:
		return ""
	swapped[index] = before
	return L.t("camp.promote.if") + promotion_wage_line(before, merc, Run.wages(swapped), Run.wages(Battle.party))




func _fill_promotion_preview(merc: Merc) -> void:
	var next_id:= merc.next_type()

	if merc.undead or DragonEgg.is_dragon(merc):
		info_more.text = ""
		info_more.set_meta("optional", true)
		return
	if next_id == "":
		info_more.text = L.t("camp.promote.max", { "color": SUB_COLOR.to_html(false) })

		info_more.set_meta("optional", true)
		return
	var next: Dictionary = MercTypes.TYPES[next_id]
	var preview:= promoted_preview(merc)


	var stat_parts: PackedStringArray = []
	var grow_parts: PackedStringArray = []
	var lines: PackedStringArray = []
	lines.append(L.t("camp.promote.preview", { "color": GOLD_COLOR.to_html(false), "job": MercTypes.job_name(next_id), "stars": "★".repeat(next["tier"]), "amount": merc.merit, "needed": merc.merit_needed() }))
	for entry in [["HP", merc.max_hp, merc.type_max_hp(next_id) + merc.bonus_max_hp, GROW_COLOR],
			[L.t("camp.stat.innate_armor"), merc.innate_armor(), preview.innate_armor(), GROW_COLOR], [L.t("camp.stat.wage"), merc.wage(), preview.wage(), COST_COLOR]]:
		if entry[1] != entry[2]:
			stat_parts.append(L.t("camp.promote.stat_line", { "name": entry[0], "before": entry[1], "color": entry[3].to_html(false), "after": entry[2], "diff": "%+d" % (entry[2] - entry[1]) }))

	var team: Array = promotion_team_wages(merc, preview)
	if team[0] != team[1]:
		stat_parts.append(L.t("camp.promote.team_wage_short", { "team": team[0], "color": COST_COLOR.to_html(false), "after": team[1] }))
	if not stat_parts.is_empty():
		lines.append(L.t("camp.sep").join(stat_parts))
	var gained: Array = []
	for path in preview.cards:
		var card:= load(path) as CardData
		var effects:= card.describe_for_tier(preview.card_tier()).replace("\n", L.t("camp.sep"))
		if card.technique:
			var old:= merc.technique_card()
			lines.append(L.t("camp.promote.technique_grows", { "color": TECHNIQUE_TEXT_COLOR.to_html(false), "old": old.shown_name() if old != null else "—", "color2": TECHNIQUE_TEXT_COLOR.to_html(false), "card": card.shown_name(), "tier": preview.tier, "effects": effects }))
			gained.append(card)
		elif merc.cards.has(path):

			if not merc.soul_tiered() and card.headline(merc.tier) != card.headline(preview.tier):
				grow_parts.append("%s %d → [color=#%s]%d[/color]" % [
					card.shown_name(), card.headline(merc.tier), GROW_COLOR.to_html(false), card.headline(preview.tier)])
		else:
			lines.append(L.t("camp.promote.new_card", { "color": GOLD_COLOR.to_html(false), "card": card.shown_name(), "effects": effects }))
			gained.append(card)
	if not grow_parts.is_empty():
		lines.append(L.t("camp.sep").join(grow_parts))
	if merc.tier < Paths.FIRST_JOB_TIER and preview.path_perk() != "":
		lines.append(L.t("camp.promote.path_perk", { "color": TECHNIQUE_TEXT_COLOR.to_html(false), "text": Perks.describe(preview.path_perk(), preview.tier) }))

	if merc.tier < Run.grit_tier() and preview.tier >= Run.grit_tier():
		lines.append(L.t("camp.promote.grit", { "color": TECHNIQUE_TEXT_COLOR.to_html(false) }))

	lines.append(L.t("camp.promote.choices", { "color": TECHNIQUE_TEXT_COLOR.to_html(false), "steps": Paths.steps_text(next["tier"], merc.path != "") }))
	info_more.text = UI.glue("\n".join(lines))

	info_more.set_meta("lines", lines)

	var before:= _snapshot(merc)
	for card in gained:
		var small:= CardView.make_small(card, preview.card_tier(), INFO_CARD_RATIO)
		CardView.add_badge(small, _card_change(card, card.resource_path, before, preview.tier))
		small.mouse_filter = Control.MOUSE_FILTER_STOP
		small.mouse_entered.connect(_show_card_zoom.bind(small, card, preview.tier, -1, Callable()))
		small.mouse_exited.connect(_hide_card_zoom)
		info_gain.add_child(small)



func _set_info_text(text: String) -> void:
	info_label.text = text
	if rename_button != null:
		rename_button.hide()
	info_right.visible = false
	for temp in info_right.get_children():
		if temp.has_meta("info_temp"):
			temp.queue_free()
	_show_info_float(true)
	info_more.text = ""
	info_more.remove_meta("lines")
	info_more.remove_meta("shown")
	info_more.tooltip_text = ""
	info_more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_more.show()
	info_more.remove_meta("optional")
	_hide_card_zoom()
	for child in info_cards.get_children() + info_gain.get_children() + info_rows.get_children():
		child.queue_free()




func _fill_info_cards(merc: Merc) -> void:
	for path in merc.cards:
		var card:= load(path) as CardData
		var shown_damage:= merc.card_damage(card) + merc.weapon_stat("damage") + merc.bonus_damage if card.damage > 0 else -1
		var shown_block:= func(base: int) -> int: return card.scaled(base, merc.card_tier()) + merc.weapon_stat("block")
		var small:= CardView.make_small(card, merc.card_tier(), INFO_CARD_RATIO, shown_damage, shown_block)
		small.mouse_filter = Control.MOUSE_FILTER_STOP
		small.mouse_entered.connect(_show_card_zoom.bind(small, card, merc.tier, shown_damage, shown_block))
		small.mouse_exited.connect(_hide_card_zoom)
		if merc.cards[path] > 1:
			var count:= UI.make_label("×%d" % merc.cards[path], 15)
			count.add_theme_color_override("font_color", GOLD_COLOR)
			count.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
			count.add_theme_constant_override("outline_size", 5)
			count.mouse_filter = Control.MOUSE_FILTER_IGNORE
			count.position = CardView.SIZE * INFO_CARD_RATIO - Vector2(30, 24)
			small.add_child(count)
		info_cards.add_child(small)



func _show_card_zoom(small: Control, card: CardData, tier: int, shown_damage: int, shown_block: Callable) -> void:
	_hide_card_zoom()
	card_zoom = CardView.make(card, tier, "", shown_damage, shown_block)
	card_zoom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_zoom.z_index = 30
	card_zoom.add_to_group(UI.CUSTOM_TIP_GROUP)
	add_child(card_zoom)
	card_zoom.size = CardView.SIZE
	card_zoom.scale = Vector2(INFO_ZOOM, INFO_ZOOM)

	var caption_height:= CardView.add_origin_caption(card_zoom, card)

	small.tooltip_text = ""
	var rect:= small.get_global_rect()
	var zoomed:= (CardView.SIZE + Vector2(0, caption_height)) * INFO_ZOOM

	var zoom_x: float = rect.position.x - zoomed.x - 12
	if zoom_x < 8.0:
		zoom_x = rect.end.x + 12
	card_zoom.global_position = Vector2(clampf(zoom_x, 8.0, maxf(size.x - zoomed.x - 8.0, 8.0)),
		clampf(rect.get_center().y - zoomed.y / 2, 20.0, size.y - zoomed.y - 8))


func _hide_card_zoom() -> void:
	if card_zoom != null and is_instance_valid(card_zoom):
		card_zoom.queue_free()
	card_zoom = null



func _card_lines(merc: Merc) -> PackedStringArray:
	var lines: PackedStringArray = []
	for path in merc.cards:
		var card:= load(path) as CardData
		var effects:= card.describe_for_tier(merc.card_tier()).replace("\n", L.t("camp.sep"))
		var mark:= L.t("camp.signature_tag") if card.technique else ""
		lines.append(L.t("camp.card_line", { "mark": mark, "card": card.shown_name(), "count": merc.cards[path], "cost": card.cost_text(), "effects": effects }))
	return lines







func _snapshot(merc: Merc) -> Dictionary:
	return {
		"job": merc.job_name, "tier": merc.tier, "max_hp": merc.max_hp, "armor": merc.innate_armor(),
		"wage": merc.wage(), "cards": merc.cards.duplicate(), "technique": merc.technique_card(),
	}



func _stat_change_lines(merc: Merc, before: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = []
	for entry in [["HP", before["max_hp"], merc.max_hp], [L.t("camp.stat.innate_armor"), before["armor"], merc.innate_armor()],
			[L.t("camp.stat.wage"), before["wage"], merc.wage()]]:
		if entry[1] != entry[2]:
			lines.append("%s %d → %d" % entry)
	return lines



func _card_change_lines(merc: Merc, before: Dictionary) -> PackedStringArray:
	var grown: PackedStringArray = []
	var lines: PackedStringArray = []
	for path in merc.cards:
		var card:= load(path) as CardData
		var effects:= card.describe_for_tier(merc.card_tier()).replace("\n", L.t("camp.sep"))
		if card.technique:
			var old: CardData = before["technique"]
			if old == null:
				lines.append(L.t("camp.promoted.learned", { "card": card.shown_name(), "effects": effects }))
			else:
				lines.append(L.t("camp.promoted.grew", { "old": old.shown_name(), "card": card.shown_name(), "tier": merc.tier, "effects": effects }))
		elif before["cards"].has(path):
			var was:= card.headline(before["tier"])
			if not merc.soul_tiered() and was != card.headline(merc.tier):
				grown.append("%s %d → %d" % [card.shown_name(), was, card.headline(merc.tier)])

	if not grown.is_empty():
		lines.insert(0, L.t("camp.promoted.numbers", { "list": L.t("camp.sep").join(grown) }))

	if before["tier"] < Paths.FIRST_JOB_TIER and merc.path_perk() != "":
		lines.append(L.t("camp.promoted.path_perk") + Perks.describe(merc.path_perk(), merc.tier))
	if before["tier"] < Run.grit_tier() and merc.tier >= Run.grit_tier():
		lines.append(L.t("camp.promoted.grit"))
	return lines




func _card_change(card: CardData, path: String, before: Dictionary, tier: int, owner: Merc = null) -> String:
	if card.technique:
		return CardView.UP_BADGE if before["technique"] != null else CardView.NEW_BADGE
	if not before["cards"].has(path):
		return CardView.NEW_BADGE

	if owner != null and owner.soul_tiered():
		return ""
	return CardView.UP_BADGE if card.headline(before["tier"]) != card.headline(tier) else ""



func _open_promotion(merc: Merc, before: Dictionary) -> void:
	for child in technique_box.get_children():
		technique_box.remove_child(child)
		child.queue_free()
	Sfx.play("promote")
	var heading:= UI.make_label(L.t("camp.promoted.title"), 24)
	heading.add_theme_color_override("font_color", GOLD_COLOR)
	technique_box.add_child(heading)
	var picture:= TextureRect.new()
	picture.texture = merc.image
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	picture.custom_minimum_size.y = 96
	technique_box.add_child(picture)

	var promoted:= HBoxContainer.new()
	promoted.alignment = BoxContainer.ALIGNMENT_CENTER
	promoted.add_theme_constant_override("separation", 10)
	technique_box.add_child(promoted)
	promoted.add_child(UI.make_label(L.t("camp.promoted.name", { "name": MercTypes.shown_name(merc.display_name), "job": before["job"] }), 34))
	promoted.add_child(UI.make_stars(before["tier"], 26))
	promoted.add_child(UI.make_label("→ %s" % merc.job_name, 34))
	promoted.add_child(UI.make_stars(merc.tier, 30))



	var told:= NotableScenes.story_step(merc)
	if told != "":
		var story:= UI.make_label(L.t("n444.story.promoted", { "text": told }), 15)
		story.name = "StoryLine"
		story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UI.style_flavor(story, 15)
		technique_box.add_child(story)
	var stats:= HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 28)
	technique_box.add_child(stats)
	for line in _stat_change_lines(merc, before):
		var stat_icon:= "hp"
		var stat_name:= "HP"
		for entry in [[L.t("camp.stat.innate_armor_sp"), "armor", L.t("camp.stat.innate_armor")], [L.t("camp.stat.wage_sp"), "wage", L.t("camp.stat.wage")], ["HP ", "hp", "HP"]]:
			if line.begins_with(entry[0]):
				stat_icon = entry[1]
				stat_name = entry[2]
				line = line.trim_prefix(entry[0])
		stats.add_child(Icons.number(stat_icon, stat_name, line, "", 26, 24, GOLD_COLOR))


	var card_row:= HBoxContainer.new()
	card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	card_row.add_theme_constant_override("separation", 14)
	card_row.custom_minimum_size.y = CardView.SIZE.y * PROMOTION_CARD_RATIO + 12
	technique_box.add_child(card_row)
	for path in merc.cards:
		var card:= load(path) as CardData
		var small:= CardView.make_small(card, merc.card_tier(), PROMOTION_CARD_RATIO)
		small.size_flags_vertical = Control.SIZE_SHRINK_END
		var change:= _card_change(card, path, before, merc.tier, merc)
		if change != "":
			CardView.add_badge(small, change)
		card_row.add_child(small)

	var change_lines:= Records.note_raised(merc)
	change_lines.append_array(_card_change_lines(merc, before))
	var changes:= UI.make_label("\n".join(change_lines), 16)
	changes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	changes.size_flags_vertical = Control.SIZE_EXPAND_FILL
	technique_box.add_child(changes)
	var close_button:= UI.make_button(L.t("camp.close"), hover_sound)
	close_button.custom_minimum_size = Vector2(220, 52)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.pressed.connect(_close_promotion)
	technique_box.add_child(close_button)
	Sfx.play("open")
	technique_overlay.show()


func _close_promotion() -> void:
	technique_overlay.hide()
	_continue_choices()







func equip_from_stash(merc: Merc, index: int) -> bool:
	if index < 0 or index >= Run.stash.size() or not merc.can_equip(Run.stash[index]):
		return false
	var id: String = Run.stash[index]
	var slot: String = Equipment.ITEMS[id]["slot"]

	var heir:= Heirlooms.before_equip(index)
	var previous_heir:= Heirlooms.of_merc(merc, slot)
	var wear:= Repair.stash_take(index)
	Run.stash.remove_at(index)
	var previous:= merc.equip(id, wear)
	if previous != "":
		Repair.stash_put(previous, merc.last_wear if slot == Equipment.ARMOR else 0)
	Heirlooms.after_equip(merc, heir, previous_heir, slot)
	Sfx.play("equip")
	return true



func unequip(merc: Merc, slot: String = "") -> void:
	if slot == "":
		slot = Equipment.WEAPON if merc.weapon != "" else Equipment.ARMOR
	var previous_heir:= Heirlooms.of_merc(merc, slot)
	var id:= merc.unequip(slot)
	if id != "":
		Heirlooms.on_unequip(merc, previous_heir, slot)
		Repair.stash_put(id, merc.last_wear if slot == Equipment.ARMOR else 0)
		Sfx.play("unequip")



# 団を離れる者から、持っている物を全部受け取る
func unequip_both(merc: Merc) -> void:
	for slot in Equipment.SLOTS:
		if merc.slot_item(slot) != "":
			unequip(merc, slot)



func buy(index: int) -> void:
	Market.buy(Market.GEAR, index)




func sell(index: int) -> void:

	if index < 0 or index >= Run.stash.size() or Equipment.bound(Run.stash[index]):
		return
	Heirlooms.sold_from_stash(index)
	var price:= Repair.stash_sell_price(index)
	Tally.note_sale(Equipment.item_name(Run.stash[index]), price)
	Run.earn("gear", price)
	Repair.stash_take(index)
	Run.stash.remove_at(index)
	Sfx.play("sell")



func sell_equipped(merc: Merc, slot: String = "") -> void:
	if slot == "":
		slot = Equipment.WEAPON if merc.weapon != "" else Equipment.ARMOR
	if merc.gear_locked(slot) or merc.slot_item(slot) == "" or Equipment.bound(merc.slot_item(slot)):
		return
	var price:= Repair.merc_sell_price(merc, slot)
	Heirlooms.sold_from_merc(merc, slot)
	var id:= merc.unequip(slot)
	if id != "":
		Tally.note_sale(Equipment.item_name(id), price)
		Run.earn("gear", price)
		Sfx.play("sell")



func town_price_note(kind: String, id: String) -> String:
	return "" if shop_here() else L.t("camp.town_price_note", { "price": Market.town_price(kind, id) })







const GEAR_SLOT_WIDTH:= 280

const GEAR_SLOT_HEIGHT:= 40



static var GEAR_RATIOS:= [1.0, 1.9]


func _build_gear_overlay() -> void:
	gear_overlay = ColorRect.new()
	gear_overlay.color = UI.BACKGROUND_COLOR
	gear_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	gear_overlay.hide()
	add_child(gear_overlay)

	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	gear_overlay.add_child(margin)
	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	root.add_child(top)

	var close_button:= UI.make_button(L.t("camp.back_to_camp"), hover_sound)
	close_button.pressed.connect(_close_gear)
	var heading:= UI.make_label(L.t("camp.gear.title"), 26)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)
	gear_gold_label = UI.make_label("", 26)
	gear_gold_label.add_theme_color_override("font_color", GOLD_COLOR)

	gear_gold_chip = Icons.chip("gold", L.t("camp.purse"), "", 26)
	top.add_child(gear_gold_chip)
	gear_gold_label.mouse_filter = Control.MOUSE_FILTER_STOP
	top.add_child(gear_gold_label)
	top.add_child(close_button)

	var columns:= HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 24)
	root.add_child(columns)
	gear_party_box = _make_gear_column(columns, L.t("camp.gear.party_col"), GEAR_RATIOS[0])
	gear_stash_box = _make_gear_column(columns, L.t("camp.gear.stash_col"), GEAR_RATIOS[1])
	gear_shop_box = _make_gear_column(columns, L.t("camp.gear.shop_col"), 0.6)

	gear_info_label = UI.make_label("", 18)
	UI.watch_bad(gear_info_label)
	gear_info_label.custom_minimum_size.y = 56

	gear_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gear_info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gear_info_label.add_theme_color_override("font_color", GOLD_COLOR)
	root.add_child(gear_info_label)



func _make_gear_column(parent: Control, title: String, ratio: float) -> VBoxContainer:
	var column:= VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_stretch_ratio = ratio
	column.add_theme_constant_override("separation", 6)
	parent.add_child(column)

	var heading:= _make_heading(title)
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(heading)
	var scroll:= ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var box:= VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)
	scroll.add_child(box)
	return box


func _open_gear() -> void:
	Guide.did(self, "gear")
	new_guide_mark("gear")
	selected_item = -1
	selected_slot = []
	_refresh_gear()
	Sfx.play("open")
	gear_overlay.show()

	Guide.notice(self, "gear_slots", {}, gear_guide_target)



var gear_guide_target: Control


func _close_gear() -> void:
	Sfx.play("close")
	gear_overlay.hide()
	_refresh()



func _refresh_gear() -> void:
	gear_gold_label.text = L.t("camp.gear.gold", { "gold": Run.gold_text() })
	gear_gold_label.add_theme_color_override("font_color", Ledger.RED if Run.gold < 0 else GOLD_COLOR)
	gear_gold_label.tooltip_text = Ledger.purse_tip()
	gear_gold_chip.tooltip_text = gear_gold_label.tooltip_text
	SaveGame.save("camp")
	_show_gear_hint()

	restore_scrolls(gear_overlay, remember_scrolls(gear_overlay))

	for child in gear_party_box.get_children():
		child.queue_free()

	for merc in Battle.party:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		gear_party_box.add_child(row)

		var face:= TextureRect.new()
		face.texture = merc.image
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(36, 42)
		row.add_child(face)
		var line_id: String = MercTypes.LINE_ICONS.get(merc.line(), "")
		if line_id != "":
			row.add_child(Icons.chip(line_id, L.t("camp.gear.line", { "line": MercTypes.line_name(merc.line()) }), "", 20))
		var name_label:= UI.make_label("%s\n%s %s" % [MercTypes.shown_name(merc.display_name), merc.job_name, "★".repeat(merc.tier)], 14)
		name_label.custom_minimum_size.x = 120

		var job_text:= "%s %s" % [merc.job_name, "★".repeat(merc.tier)]
		if UI.body_font().get_string_size(job_text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_label.get_theme_font_size("font_size")).x > 120:
			name_label.text = "%s\n%s ★%d" % [MercTypes.shown_name(merc.display_name), merc.job_name, merc.tier]
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

		name_label.clip_text = true
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_label.mouse_filter = Control.MOUSE_FILTER_STOP
		name_label.tooltip_text = L.t("camp.gear.merc_tip", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name, "stars": "★".repeat(merc.tier) })
		row.add_child(name_label)

		var slots:= VBoxContainer.new()
		slots.add_theme_constant_override("separation", 2)
		slots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(slots)
		if merc == Battle.party[0]:
			slots.name = "GearSlots"
			gear_guide_target = slots
		for slot in Equipment.SLOTS:
			slots.add_child(_make_slot_button(merc, slot))

	for child in gear_stash_box.get_children():
		child.queue_free()
	if Run.stash.is_empty():
		gear_stash_box.add_child(_make_heading(L.t("camp.gear.stash_empty")))
	for i in Run.stash.size():
		var id: String = Run.stash[i]
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		gear_stash_box.add_child(row)

		var usable: bool = selected_slot.is_empty() or _fits(selected_slot[0], selected_slot[1], id)

		var heavy_block: bool = not selected_slot.is_empty() and not (selected_slot[0] as Merc).can_wear(id)


		row.add_child(Icons.chip(Equipment.slot_icon(id), Equipment.slot_name(Equipment.ITEMS[id]["slot"]), "", 22))
		row.add_child(Grades.item_chip(id, 34))
		var pick:= _make_action(L.t("camp.gear.stash_item", { "name": Heirlooms.stash_label(i), "grade": Grades.grade_name(Grades.of_item(id)), "effect": Equipment.short_effect(id) }), _on_stash_pressed.bind(i), usable)
		Grades.paint(pick, Grades.of_item(id))
		pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		pick.clip_text = true
		pick.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		pick.custom_minimum_size.x = 80


		UI.fit_button_parts(pick, L.t("camp.gear.stash_name", { "name": Heirlooms.stash_label(i), "grade": Grades.grade_name(Grades.of_item(id)) }), Equipment.short_effect(id), 14, 12, Heirlooms.stash_label(i))
		pick.alignment = HORIZONTAL_ALIGNMENT_LEFT
		pick.mouse_entered.connect(_show_gear_info.bind(id, Heirlooms.stash_index(i)))

		if heavy_block:
			pick.tooltip_text = Equipment.wear_block_text(id)
		pick.mouse_exited.connect(_show_gear_hint)
		if i == selected_item:
			_mark_selected(pick)
		row.add_child(pick)


		if Repair.stash_wear(i) > 0:
			var top_armor:= Equipment.stat(id, "armor")
			var mend_button:= _make_action(L.t("camp.gear.repair", { "price": Repair.stash_price(i), "now": top_armor - Repair.stash_wear(i), "max": top_armor }), _on_stash_repair.bind(i), Repair.stash_block(i) == "")
			mend_button.name = "StashRepair"
			_set_coin(mend_button, "gold")
			mend_button.tooltip_text = "%s\n%s" % [Repair.stash_armor_text(i), Repair.stash_block(i) if Repair.stash_block(i) != "" else L.t("camp.gear.repair_tip")]
			row.add_child(mend_button)
		var sell_button:= _make_action(L.t("camp.gear.sell", { "price": Repair.stash_sell_price(i), "n": Repair.stash_sell_price(i), "mark": "★" if Market.is_premium(Market.GEAR, id) else "" }), _on_sell_pressed.bind(i), not Equipment.bound(id))
		_set_coin(sell_button, "gold")
		sell_button.tooltip_text = L.t("camp.gear.premium_tip", { "premium": Market.premium_name(Market.town()["premium"]) }) if Market.is_premium(Market.GEAR, id) \
		else (L.t("camp.gear.camp_price_tip", { "price": Market.town_price(Market.GEAR, id) }) if not shop_here() else "")
		if Repair.stash_wear(i) > 0:
			sell_button.tooltip_text = ("%s\n" % sell_button.tooltip_text if sell_button.tooltip_text != "" else "") + L.t("camp.gear.worn_tip", { "text": Repair.stash_armor_text(i) })
		row.add_child(sell_button)
		if not shop_here():
			var town_note:= UI.make_label(L.t("camp.gear.town_price", { "price": Market.town_price(Market.GEAR, id) }), 12)
			town_note.add_theme_color_override("font_color", SUB_COLOR)
			row.add_child(town_note)

	for child in gear_shop_box.get_children():
		child.queue_free()

	var shop_note:= _make_heading(L.t("camp.gear.shop_note_camp") if not shop_here() else L.t("camp.gear.shop_note_town"))
	shop_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gear_shop_box.add_child(shop_note)
	if shop_here():
		var to_store:= _make_action(L.t("camp.gear.open_shop"), func():
			gear_overlay.hide()
			open_store("buy"), true)
		gear_shop_box.add_child(to_store)



func _fits(merc: Merc, slot: String, id: String) -> bool:
	return Equipment.ITEMS[id]["slot"] == slot and merc.can_equip(id)



func _make_slot_button(merc: Merc, slot: String) -> Button:
	var id:= merc.slot_item(slot)


	var shown_name: String = Heirlooms.merc_label(merc, slot) if id != "" else L.t("camp.none")
	var text:= "%s: %s" % [Equipment.slot_name(slot), shown_name]
	var effect_text:= ""
	if id != "":

		effect_text = "%s" % ((L.t("camp.gear.armor_value", { "now": merc.gear_armor() - merc.worn_lost(), "max": merc.gear_armor() })) if slot == Equipment.ARMOR and merc.worn_lost() > 0 else Equipment.short_effect(id))
	var tip:= "%s\n%s" % [shown_name, Equipment.describe(id)] if id != "" else L.t("camp.gear.slot_empty_tip", { "slot": Equipment.slot_name(slot), "slot2": Equipment.slot_name(slot) })
	var enabled:= true
	if selected_item >= 0:

		enabled = _fits(merc, slot, Run.stash[selected_item])

		if not merc.can_wear(Run.stash[selected_item]) and Equipment.ITEMS[Run.stash[selected_item]]["slot"] == slot:
			tip += "\n" \
		+Equipment.wear_block_text(Run.stash[selected_item])
	elif merc.gear_locked(slot):

		tip += L.t("camp.gear.fixed")
		enabled = false
	elif id != "":
		tip += L.t("camp.gear.click_remove")
	var button:= _make_action(text, _on_slot_pressed.bind(merc, slot), enabled)
	button.name = "GearSlot" if slot == Equipment.WEAPON else "ArmorSlot"
	button.tooltip_text = tip
	button.custom_minimum_size = Vector2(GEAR_SLOT_WIDTH, GEAR_SLOT_HEIGHT)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS


	if effect_text != "":
		UI.fit_button_parts(button, text, effect_text, 14, 12)
	else:
		UI.fit_button(button, 14, 12, true)

	if id != "":
		_set_item_icon(button, id, 32)
	else:
		_set_button_icon(button, "slot_armor" if slot == Equipment.ARMOR else "slot_weapon", 32)
	if id != "":
		Grades.paint(button, Grades.of_item(id))
		button.mouse_entered.connect(_show_gear_info.bind(id, Heirlooms.of_merc(merc, slot)))
		button.mouse_exited.connect(_show_gear_hint)
	if not selected_slot.is_empty() and selected_slot[0] == merc and selected_slot[1] == slot:
		_mark_selected(button)
	return button



func _mark_selected(button: Button) -> void:
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.235, 0.185, 0.144)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, style)



func _on_slot_pressed(merc: Merc, slot: String) -> void:
	if selected_item >= 0:
		if _fits(merc, slot, Run.stash[selected_item]):
			equip_from_stash(merc, selected_item)
		selected_item = -1
	elif merc.slot_item(slot) != "":
		unequip(merc, slot)
	elif not selected_slot.is_empty() and selected_slot[0] == merc and selected_slot[1] == slot:
		selected_slot = []
	else:
		selected_slot = [merc, slot]
	_refresh_gear()



func _on_stash_pressed(index: int) -> void:
	if not selected_slot.is_empty():
		if _fits(selected_slot[0], selected_slot[1], Run.stash[index]):
			equip_from_stash(selected_slot[0], index)
		selected_slot = []
	else:
		selected_item = -1 if selected_item == index else index
	_refresh_gear()




func _on_stash_repair(index: int) -> void:
	if Repair.repair_stash(index) > 0:
		Sfx.play("buy")
	selected_item = -1
	_refresh_gear()


func _on_sell_pressed(index: int) -> void:

	sell(index)
	selected_item = -1
	_refresh_gear()



func _show_gear_info(id: String, heir: int = -1) -> void:
	gear_info_label.text = L.t("camp.gear.info", { "name": Heirlooms.name_of(heir) if heir >= 0 else Equipment.item_name(id), "describe": Equipment.describe(id), "price": Equipment.sell_price(id) }) \
		+("\n" + Heirlooms.story(heir) if heir >= 0 else "")



func _show_gear_hint() -> void:
	if selected_item >= 0:
		gear_info_label.text = L.t("camp.gear.pick_slot", { "item": Heirlooms.stash_label(selected_item) })
	elif not selected_slot.is_empty():
		gear_info_label.text = L.t("camp.gear.pick_item", { "name": MercTypes.shown_name(selected_slot[0].display_name), "slot": Equipment.slot_name(selected_slot[1]) })
	else:

		gear_info_label.text = Settings.guide_t("camp.gear.howto", {}, guide_mark("gear"))





func _dev_show_event() -> void:
	var ids: Array = Events.EVENTS.keys()
	Run.pending_event = Events.make(ids[Run.dev_event_index % ids.size()], Battle.party, Battle.stage)
	Run.dev_event_index += 1
	Run.preview_event = true
	SceneSwap.go(get_tree(), UI.EVENT_SCENE)








func promote(merc: Merc) -> void:
	if not merc.can_promote() or promoting != null:
		return

	Paths.preroll(merc)
	SaveGame.save("camp")
	promoting = merc
	Guide.did(self, "promote")
	choice_plan = []
	choice_log = []
	promotion_backup = SaveGame.pack_merc(merc).duplicate(true)
	promotion_before = _snapshot(merc)
	merc.promote()
	_continue_choices()




func _continue_choices() -> void:
	if promoting != null:
		if promoting.needs_choice():

			_open_choice(promoting, choice_log.is_empty())
			return
		var merc:= promoting
		promoting = null
		technique_overlay.hide()
		_refresh()
		_open_promotion(merc, promotion_before)

		Notables.speak(self, merc, "promote")

		Chatter.say_out(self, merc, "promote")
		return
	for merc in Battle.party:
		if merc.needs_choice():
			if choice_merc != merc:
				choice_plan = []
				choice_log = []

			Paths.choices(merc, Paths.next_step(merc))
			SaveGame.save("camp")
			_open_choice(merc, false)
			return
	technique_overlay.hide()
	_leave_after_setup()




# 戦功を持って始まる出自：最初の野営では、領主の触れと支度を出発まで待たせる
func edict_waiting() -> bool:
	return Run.first_camp and not setup_pending and site_kind() == "" and not Run.provisions.is_empty() and not Run.provisions[0].has("drop") and Origins.camp_first(Run.origin)


# 支度を選ぶ前に昇進できた者の数（出発の途中でなければ -1）
var leaving_with:= -1


func _show_waiting_edict() -> void:
	leaving_with = promotable_names().size()
	setup_pending = true
	_open_calamity(true)


func _leave_after_setup() -> void:
	if not setup_pending or calamity_overlay.visible or not Run.provisions.is_empty():
		return
	setup_pending = false
	# 出発の途中なら、昇進をあと回しにした者がいてもそのまま出る（支度で新しく昇進できるようになったときだけ残る）
	if Run.first_camp and (promotable_names().is_empty() or leaving_with >= 0 and promotable_names().size() <= leaving_with):
		open_map()
	leaving_with = -1



func choice_label(step: String, choice: String) -> String:
	match step:
		Paths.PATH:
			return Paths.path_name(choice)
		Paths.CARD:
			return (load(Paths.card_path(choice)) as CardData).shown_name()
		Paths.TECHNIQUE:
			return Techniques.technique_name(choice)
		Paths.PERK:
			return Perks.perk_name(choice)
	return choice



func choose(merc: Merc, step: String, choice: String) -> void:
	if step == Paths.PATH and choice in Paths.locked_paths(merc, Paths.choices(merc, step)):
		return
	close_choice_detail()

	var chosen_tier: int = merc.tier
	for entry in Paths.plan(merc):
		if not entry["done"]:
			chosen_tier = entry["tier"]
			break
	choice_log.append(L.t("camp.choice_log", { "step": Paths.step_name(step), "tier": chosen_tier, "choice": choice_label(step, choice) }))

	if step == Paths.CARD:
		Remake.note_card_choice(Paths.choices(merc, step))
	_hide_combo_glow()
	Paths.apply(merc, step, choice)

	if step == Paths.PATH:
		Hearth.note(merc, "path", Paths.path_name(choice))
	if promoting == null:
		_refresh()
	_continue_choices()



func _use_tactics(merc: Merc, step: String) -> void:
	if not Consumables.use_tactics(merc, step):
		return

	if promoting == null:
		SaveGame.save("camp")
	_open_choice(merc, promoting != null and choice_log.is_empty())



func cancel_promotion() -> void:
	if promoting == null:
		return
	close_choice_detail()
	var offers:= promoting.offers
	for key in SaveGame.MERC_KEYS:
		var value = promotion_backup[key]
		promoting.set(key, value.duplicate(true) if value is Array or value is Dictionary else value)
	promoting.offers = offers
	promoting._apply_type(promotion_backup["type_id"])
	promoting.hp = promotion_backup["hp"]
	promoting = null
	choice_plan = []
	choice_log = []
	technique_overlay.hide()
	_refresh()





func open_drill(merc: Merc) -> void:
	if not merc.can_drill() or promoting != null:
		return
	for child in technique_box.get_children():
		technique_box.remove_child(child)
		child.queue_free()

	var head:= HFlowContainer.new()
	head.alignment = FlowContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("h_separation", 10)
	technique_box.add_child(head)
	head.add_child(UI.make_label(L.t("camp.drill.head", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name }), 28))
	head.add_child(UI.make_stars(merc.tier, 24))
	head.add_child(UI.make_label(L.t("camp.drill.nth", { "nth": merc.drills.size() + 1, "amount": merc.drill_merit() }), 28))
	var drill_purpose:= UI.make_label(L.t("camp.drill.purpose", { "name": MercTypes.shown_name(merc.display_name), "amount": merc.drill_merit(merc.drills.size() + 1) }), 18)
	drill_purpose.add_theme_color_override("font_color", GOLD_COLOR)
	technique_box.add_child(drill_purpose)
	technique_box.move_child(drill_purpose, 0)
	var note:= UI.make_label(L.t("camp.drill.note", { "amount": merc.drill_merit(), "step": Merc.DRILL_STEP }), 15)
	note.add_theme_color_override("font_color", SUB_COLOR)
	technique_box.add_child(note)
	var row:= HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	technique_box.add_child(row)
	for kind in Merc.DRILLS:
		var panel:= PanelContainer.new()
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0.2, 0.18, 0.12)
		style.border_color = Color(0.85, 0.68, 0.25)
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		style.set_content_margin_all(12)
		panel.add_theme_stylebox_override("panel", style)
		panel.custom_minimum_size.x = 340
		row.add_child(panel)
		var column:= VBoxContainer.new()
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_theme_constant_override("separation", 10)
		panel.add_child(column)

		var drill_picture:= TextureRect.new()
		drill_picture.name = "DrillIcon_" + kind
		drill_picture.texture = Icons.texture("drill_" + kind)
		drill_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		drill_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		drill_picture.custom_minimum_size = Vector2(72, 72)
		drill_picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		column.add_child(drill_picture)
		column.add_child(UI.make_label(Merc.drill_name(kind), 40))
		var text:= UI.make_label(Merc.drill_about(kind), 16)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(text)
		var change:= UI.make_label(drill_preview(merc, kind), 20)
		change.add_theme_color_override("font_color", GROW_COLOR)
		column.add_child(change)
		if merc.drills.count(kind) > 0:
			var taken:= UI.make_label(L.t("camp.drill.taken", { "count": merc.drills.count(kind) }), 14)
			taken.add_theme_color_override("font_color", SUB_COLOR)
			column.add_child(taken)
		var pick:= UI.make_button(L.t("camp.drill.pick", { "name": Merc.drill_name(kind) }), hover_sound)
		pick.custom_minimum_size = Vector2(220, 50)
		pick.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		pick.pressed.connect(drill.bind(merc, kind))
		column.add_child(pick)
	var cancel:= UI.make_button(L.t("camp.cancel"), hover_sound)
	cancel.custom_minimum_size = Vector2(220, 46)
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cancel.pressed.connect(func(): technique_overlay.hide())
	technique_box.add_child(cancel)
	Sfx.play("open")
	technique_overlay.show()



func drill_preview(merc: Merc, kind: String) -> String:
	match kind:
		"body":
			return L.t("camp.drill.gain_hp", { "now": merc.max_hp, "after": merc.max_hp + merc.drill_gain(kind) })
		"armor":
			return L.t("camp.drill.gain_armor", { "now": merc.max_armor(), "after": merc.max_armor() + merc.drill_gain(kind) })
	var arms: int = merc.drills.count("arm")
	return L.t("camp.drill.gain_arm", { "now": int(arms * Merc.DRILL_PERCENT), "after": int((arms + 1) * Merc.DRILL_PERCENT) })



func drill(merc: Merc, kind: String) -> void:
	if not merc.can_drill():
		return
	merc.drill(kind)
	technique_overlay.hide()
	Sfx.play("promote")
	_refresh()


func _build_technique_overlay() -> void:
	technique_overlay = ColorRect.new()
	technique_overlay.color = UI.BACKGROUND_COLOR
	technique_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	technique_overlay.hide()

	UI.mark_modal(technique_overlay)
	add_child(technique_overlay)
	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	technique_overlay.add_child(margin)

	var technique_scroll:= ScrollContainer.new()
	technique_scroll.name = "TechniqueScroll"
	technique_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(technique_scroll)
	technique_box = VBoxContainer.new()
	technique_box.add_theme_constant_override("separation", 10)
	technique_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	technique_scroll.add_child(technique_box)
	technique_scroll.resized.connect(func(): technique_box.custom_minimum_size.y = technique_scroll.size.y)

	technique_box.child_entered_tree.connect(func(_child: Node): _wrap_technique_later())



var _wrap_pending:= false

func _wrap_technique_later() -> void:
	if _wrap_pending:
		return
	_wrap_pending = true
	await get_tree().process_frame
	_wrap_pending = false
	if is_instance_valid(technique_box):
		UI.wrap_wide_labels(technique_box)





# 新しい画面：昇進の画面を、箱をやめて細い金の線で区切る（道を選ぶ）。見出しは短く、説明の行は消す
func _restyle_choice(step: String, row: HBoxContainer, purpose: Label, step_head: Label, note: Label, current: int, total: int, title: String) -> void:
	purpose.add_theme_font_size_override("font_size", 26)
	purpose.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	UI.use_title_font(purpose)
	step_head.text = L.t("camp.step_short", { "title": title, "current": current + 1, "total": total })
	step_head.add_theme_font_size_override("font_size", 17)
	step_head.add_theme_color_override("font_color", SUB_COLOR)
	note.text = ""
	note.custom_minimum_size.x = 10
	# 道を選ぶ画面はスクロールさせない（1画面に収める）
	var scroller: ScrollContainer = technique_overlay.find_child("TechniqueScroll", true, false)
	if scroller != null:
		scroller.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if step == Paths.PATH else ScrollContainer.SCROLL_MODE_AUTO
		if step == Paths.PATH:
			scroller.scroll_vertical = 0
	var tent: TextureRect = technique_overlay.get_node_or_null("TentBack")
	if tent == null and ResourceLoader.exists("res://images/backgrounds/bg_interior.png"):
		tent = TextureRect.new()
		tent.name = "TentBack"
		tent.texture = load("res://images/backgrounds/bg_interior.png")
		tent.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tent.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tent.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tent.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tent.modulate = Color(0.42, 0.4, 0.38)
		technique_overlay.add_child(tent)
		technique_overlay.move_child(tent, 0)
	if tent != null:
		# 道・必殺技・カードのどの段でも、同じ天幕の中で選ぶ
		tent.visible = true
	if step == Paths.CARD:
		# 「これを加える」を4つとも同じ高さに：ボタンの上に伸びるすき間を入れる
		for panel in row.get_children():
			var column: Node = panel.get_child(0) if panel.get_child_count() > 0 else null
			if column is VBoxContainer and column.get_child_count() > 0:
				var spacer:= Control.new()
				spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
				column.add_child(spacer)
				column.move_child(spacer, column.get_child_count() - 2)
	_promo_header(purpose, step_head, note, current, total, step, title)
	if step != Paths.PATH:
		return
	var panels: Array = row.get_children()
	for k in panels.size():
		var panel: PanelContainer = panels[k]
		var box:= StyleBoxFlat.new()
		box.bg_color = Color(0.2, 0.18, 0.1, 0.94)
		box.border_color = Color(0.86, 0.68, 0.28)
		box.set_border_width_all(3)
		box.set_corner_radius_all(6)
		box.set_content_margin_all(12)
		box.shadow_color = Color(0, 0, 0, 0.5)
		box.shadow_size = 6
		panel.add_theme_stylebox_override("panel", box)
		var lit:= { "on": false }
		panel.draw.connect(func():
			if lit["on"]:
				panel.draw_rect(Rect2(Vector2.ZERO, panel.size), Color(1, 0.8, 0.35, 0.08))
				panel.draw_rect(Rect2(Vector2(-3, -3), panel.size + Vector2(6, 6)), Color(1, 0.85, 0.4, 0.8), false, 2.0))
		panel.mouse_entered.connect(func():
			lit["on"] = true
			panel.queue_redraw())
		panel.mouse_exited.connect(func():
			lit["on"] = false
			panel.queue_redraw())
		var detail: Button = panel.find_child("ChoiceDetail", true, false)
		var pick: Button = panel.find_child("ChoicePick", true, false)
		if detail != null:
			detail.flat = false
			detail.text = L.t("camp.details")
			detail.custom_minimum_size = Vector2(84, 60)
			detail.add_theme_font_size_override("font_size", 18)
			for state in ["normal", "hover", "pressed", "focus"]:
				detail.add_theme_stylebox_override(state, _promo_button_style(state))
			detail.add_theme_color_override("font_color", Color(0.9, 0.88, 0.82))
			detail.add_theme_color_override("font_hover_color", GOLD_COLOR)
		if pick != null and not pick.disabled:
			pick.flat = false
			pick.text = L.t("camp.promote.go")
			pick.custom_minimum_size.y = 60
			pick.add_theme_font_size_override("font_size", 30)
			pick.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88))
			pick.add_theme_color_override("font_hover_color", GOLD_COLOR)
			for state in ["normal", "hover", "pressed", "focus"]:
				pick.add_theme_stylebox_override(state, _promo_button_style(state))


func _promo_button_style(state: String) -> StyleBoxFlat:
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.1, 0.88) if state != "hover" else Color(0.2, 0.17, 0.1, 0.95)
	style.border_color = Color(1, 0.82, 0.4, 0.9) if state == "hover" else Color(0, 0, 0, 0)
	style.set_border_width_all(2 if state == "hover" else 0)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(6)
	return style


# 昇進の頭：金色に光る「昇進！」、その下に「名前　前の職★ → 新しい職★★　1/2」、もう1行の説明
func _promo_header(purpose: Label, step_head: Label, note: Label, current: int, total: int, step: String, title: String) -> void:
	var merc: Merc = choice_merc
	if merc == null or promoting != merc:
		return
	var plan_row: Control = purpose.get_parent()
	if plan_row == null or plan_row.get_parent() == null:
		return
	purpose.visible = false
	step_head.visible = false
	var box: Node = plan_row.get_parent()
	var head:= VBoxContainer.new()
	head.name = "PromoHead"
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 0)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(head)
	box.move_child(head, plan_row.get_index())
	var title_holder:= Control.new()
	title_holder.custom_minimum_size = Vector2(0, 60)
	title_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(title_holder)
	var rays:= Control.new()
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_holder.add_child(rays)
	rays.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rays.draw.connect(func():
		# 控えめな飾り：題の両脇に細い金の線と菱形
		var c: Vector2 = Vector2(rays.size.x / 2.0, 32)
		var gold:= Color(0.86, 0.7, 0.4, 0.8)
		for side in [-1.0, 1.0]:
			var x0: float = c.x + side * 92.0
			var x1: float = c.x + side * 250.0
			rays.draw_line(Vector2(x0, c.y), Vector2(x1, c.y), gold, 1.5)
			var d: Vector2 = Vector2(x0 + side * 4.0, c.y)
			rays.draw_colored_polygon(PackedVector2Array([d + Vector2(0, -5), d + Vector2(5, 0), d + Vector2(0, 5), d + Vector2(-5, 0)]), gold)
			var tip: Vector2 = Vector2(x1, c.y)
			rays.draw_circle(tip, 2.5, gold))
	var big:= UI.make_label(L.t("camp.promote.big"), 38)
	UI.use_title_font(big)
	big.add_theme_color_override("font_color", Color(0.93, 0.8, 0.52))
	big.add_theme_color_override("font_outline_color", Color(0.12, 0.08, 0.04))
	big.add_theme_constant_override("outline_size", 4)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	big.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_holder.add_child(big)
	big.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var line:= HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 14)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(line)
	var from_tier: int = merc.tier - 1
	var before_job: String = MercTypes.job_name(promotion_backup.get("type_id", ""))
	var parts: Array = [
		[MercTypes.shown_name(merc.display_name), Color(0.96, 0.94, 0.88), 25],
		[before_job, Color(0.96, 0.94, 0.88), 25], ["★".repeat(from_tier), GOLD_COLOR, 22],
		["→", GOLD_COLOR, 25],
		[merc.job_name, Color(0.96, 0.94, 0.88), 25], ["★".repeat(merc.tier), GOLD_COLOR, 22],
		["%d / %d" % [current + 1, total], SUB_COLOR, 20]]
	for k in parts.size():
		var part: Array = parts[k]
		var piece:= UI.make_label(String(part[0]), int(part[2]))
		piece.add_theme_color_override("font_color", part[1])
		if k in [0, 1, 4]:
			UI.use_title_font(piece)
		piece.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if k == 1:
			var gap:= Control.new()
			gap.custom_minimum_size.x = 8
			line.add_child(gap)
		line.add_child(piece)
	# 道のときは何が変わるか、必殺技・カードのときは何を選ぶか
	var sub:= UI.make_label(L.t("camp.promote.base_change") if step == Paths.PATH else title, 17)
	sub.add_theme_color_override("font_color", Color(0.85, 0.72, 0.45))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(sub)
	# 「デッキを見る」は右上へ。空いた説明の行はしまう
	var note_row: Node = note.get_parent()
	if note_row is Control:
		for child in note_row.get_children():
			if child != note and child is Control:
				child.reparent(title_holder, false)
				(child as Control).set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
				(child as Control).position = Vector2(title_holder.size.x - 180, 4)
				var deck: Control = child
				title_holder.resized.connect(func(): deck.position = Vector2(title_holder.size.x - deck.size.x - 8, 6))
		(note_row as Control).visible = false


func choice_purpose(merc: Merc) -> String:
	if promoting == merc:
		var before_job: String = MercTypes.job_name(promotion_backup.get("type_id", ""))
		return L.t("camp.promote.head", { "name": MercTypes.shown_name(merc.display_name), "from": merc.tier - 1, "to": merc.tier, "before_job": before_job, "job": merc.job_name })

	var changes: Array = merc.history.get("changes", [])
	if not changes.is_empty() and changes[-1].get("to", "") == merc.path:
		return L.t("camp.change.purpose", { "name": MercTypes.shown_name(merc.display_name), "path": Paths.path_name(merc.path) })

	var tiers: Array = []
	for entry in Paths.plan(merc):
		var tier_text:= "★%d" % int(entry["tier"])
		if not tiers.has(tier_text):
			tiers.append(tier_text)
	return L.t("camp.promote.head_pending", { "name": MercTypes.shown_name(merc.display_name), "tier": merc.tier, "tiers": L.t("camp.tier_and").join(PackedStringArray(tiers)) })






func _open_choice(merc: Merc, cancellable: bool) -> void:
	close_choice_detail()
	var corner_left:= technique_overlay.get_node_or_null("PromotionCorner") if technique_overlay != null else null
	if corner_left != null:
		technique_overlay.remove_child(corner_left)
		corner_left.queue_free()

	for said in get_children():
		if String(said.name).begins_with(Notables.PANEL_NAME):
			said.queue_free()
	for child in technique_box.get_children():
		technique_box.remove_child(child)
		child.queue_free()
	var step:= Paths.next_step(merc)
	var options: Array = Paths.choices(merc, step) if choice_test_options.is_empty() else choice_test_options
	var titles:= {
		Paths.PATH: L.t("camp.step.path"),
		Paths.CARD: L.t("camp.step.card"),
		Paths.TECHNIQUE: L.t("camp.step.technique"),
		Paths.PERK: L.t("camp.step.perk"),
	}

	if choice_merc != merc or choice_plan.is_empty():
		choice_merc = merc
		choice_plan = Paths.plan(merc).filter(func(entry): return not entry["done"])
	var left_now: int = Paths.plan(merc).filter(func(entry): return not entry["done"]).size()
	var current: int = clampi(choice_plan.size() - left_now, 0, maxi(choice_plan.size() - 1, 0))
	var step_tier: int = choice_plan[current]["tier"] if not choice_plan.is_empty() else merc.tier
	var plan_lines: PackedStringArray = []
	for i in choice_plan.size():
		var entry: Dictionary = choice_plan[i]
		var plan_text:= L.t("camp.plan_line", { "mark": "①②③④⑤⑥⑦"[i] if i < 7 else str(i + 1), "step": Paths.step_name(entry["step"]), "tier": entry["tier"] })
		if i < current:
			plan_text = "✓ " + plan_text
		elif i == current:
			plan_text += L.t("camp.plan_here")
		plan_lines.append(plan_text)

	var plan_row:= HFlowContainer.new()
	plan_row.name = "ChoicePlan"
	plan_row.alignment = FlowContainer.ALIGNMENT_CENTER
	plan_row.add_theme_constant_override("h_separation", 16)
	plan_row.tooltip_text = L.t("camp.plan_tip_head") + "\n".join(plan_lines)
	technique_box.add_child(plan_row)

	var long_head: bool = (choice_purpose(merc) + titles[step]).length() > 52
	var purpose:= UI.make_label(choice_purpose(merc), 19 if not long_head else 16)
	purpose.name = "ChoicePurpose"
	purpose.add_theme_color_override("font_color", GOLD_COLOR)
	plan_row.add_child(purpose)

	var nouns:= { Paths.PATH: L.t("camp.step_noun.path"), Paths.CARD: L.t("camp.step_noun.card"), Paths.TECHNIQUE: L.t("camp.step_noun.technique"), Paths.PERK: L.t("camp.step_noun.perk") }
	var step_head:= UI.make_label(L.t("camp.step_head", { "title": titles[step], "noun": nouns[step], "tier": step_tier, "current": current + 1, "total": maxi(choice_plan.size(), 1) }), 22 if not long_head else 18)
	step_head.name = "ChoiceHeading"
	step_head.mouse_filter = Control.MOUSE_FILTER_PASS
	step_head.tooltip_text = plan_row.tooltip_text
	plan_row.add_child(step_head)

	var note:= UI.make_label(L.t("camp.step_note.card" if step == Paths.CARD else "camp.step_note.other", { "text": Paths.step_note(step), "name": MercTypes.shown_name(merc.display_name) }).replace("　", "\n"), 15)
	note.name = "ChoiceNote"

	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_color", SUB_COLOR)

	var note_row:= HBoxContainer.new()
	note_row.name = "ChoiceNoteRow"
	note_row.add_theme_constant_override("separation", 10)
	technique_box.add_child(note_row)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.custom_minimum_size.x = 200
	note_row.add_child(note)
	note_row.add_child(make_choice_deck_button(merc))
	var top_space:= Control.new()
	top_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	technique_box.add_child(top_space)
	var row:= HBoxContainer.new()
	row.name = "ChoiceRow"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", CHOICE_GAP)
	technique_box.add_child(row)

	var room: float = get_viewport_rect().size.x - 40.0
	var panel_width: float = minf(CHOICE_WIDTHS[step], (room - CHOICE_GAP * (options.size() - 1)) / maxi(options.size(), 1))
	for option in options:
		var panel:= PanelContainer.new()
		panel.name = "ChoicePanel"
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0.2, 0.18, 0.12)
		style.border_color = Color(0.85, 0.68, 0.25)
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		style.set_content_margin_all(10)
		panel.add_theme_stylebox_override("panel", style)
		panel.custom_minimum_size.x = panel_width

		# 列の全体には説明を付けない（動かすたびに開いて邪魔になる）。道は下線の題に、ほかは「詳しく」にある
		if not Admin.new_ui():
			panel.tooltip_text = choice_detail_text(merc, step, option)
		row.add_child(panel)
		var column:= VBoxContainer.new()
		column.add_theme_constant_override("separation", 8)
		panel.add_child(column)
		var inner: float = panel_width - 20.0
		var pick_text:= ""
		match step:
			Paths.PATH:
				_fill_path_choice(column, option, inner)
				pick_text = L.t("camp.pick.path", { "path": Paths.path_name(option) })
			Paths.CARD:
				var card:= load(Paths.card_path(option)) as CardData
				var face:= CardView.make(card, merc.card_tier())
				face.mouse_filter = Control.MOUSE_FILTER_IGNORE
				face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				column.add_child(face)
				_add_combo_badge(column, card)
				panel.mouse_entered.connect(_show_combo_glow.bind(card, merc))
				panel.mouse_exited.connect(_hide_combo_glow)

				var from:= CardView.origin(card)
				if not from.is_empty() and not hidden:
					var origin_line:= Icons.line(Icons.chip(from["icon"], from["text"], "", 20), from["text"], 13, GOLD_COLOR)
					origin_line.name = "OriginLine"
					column.add_child(origin_line)
				pick_text = L.t("camp.pick.card")
			Paths.TECHNIQUE:

				var technique_title:= UI.make_label(Techniques.technique_name(option), 18)
				technique_title.custom_minimum_size.x = inner
				technique_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				UI.fit_text(technique_title, 18, 14)
				column.add_child(technique_title)
				var technique_summary:= UI.make_label(Techniques.technique_summary(option), 14)
				technique_summary.custom_minimum_size = Vector2(inner, 44)
				technique_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				technique_summary.vertical_alignment = VERTICAL_ALIGNMENT_TOP
				technique_summary.modulate = Color(1, 1, 1, 0.8)
				technique_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				column.add_child(technique_summary)

				var title_gap:= Control.new()
				title_gap.custom_minimum_size.y = 8
				column.add_child(title_gap)
				var first_form:= CardView.make(load(Techniques.card_path(option, Techniques.FIRST_TIER)) as CardData, Techniques.FIRST_TIER)
				first_form.mouse_filter = Control.MOUSE_FILTER_IGNORE
				first_form.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				column.add_child(first_form)
				pick_text = L.t("camp.pick.technique")
			Paths.PERK:
				var perk_icon:= Perks.chip(option, 64)
				perk_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				perk_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				column.add_child(perk_icon)
				column.add_child(UI.make_label(Perks.perk_name(option), 26))
				var perk_text:= UI.make_label(UI.glue(Perks.perk_text(option)), 17)
				perk_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				perk_text.custom_minimum_size = Vector2(inner, 50)
				perk_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
				column.add_child(perk_text)
				pick_text = L.t("camp.pick.perk")
		var buttons:= HBoxContainer.new()
		buttons.add_theme_constant_override("separation", 6)
		column.add_child(buttons)
		var detail:= UI.make_button(L.t("camp.details"), hover_sound)
		detail.name = "ChoiceDetail"
		detail.add_theme_font_size_override("font_size", UI.fs(14))
		detail.custom_minimum_size = Vector2(64, 44)

		detail.tooltip_text = L.t("camp.details_tip")
		detail.pressed.connect(open_choice_detail.bind(merc, step, option))
		buttons.add_child(detail)

		detail.visible = step != Paths.CARD

		var text_room: float = panel_width - (96.0 if detail.visible else 20.0)

		if pick_text.length() * float(UI.fs(20)) + 24.0 > text_room:
			pick_text = L.t("camp.pick.choose") if text_room >= 100.0 else L.t("camp.pick.choose_short")
		var pick:= UI.make_button(pick_text, hover_sound)
		pick.name = "ChoicePick"
		pick.custom_minimum_size.y = 44
		pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pick.clip_text = true
		pick.pressed.connect(choose.bind(merc, step, option))
		buttons.add_child(pick)
		# 難しさ 13：道（職の昇進先）の 3つのうち、1つはランダムに選べない（灰色）
		if step == Paths.PATH and option in Paths.locked_paths(merc, options):
			pick.disabled = true
			pick.text = L.t("camp.pick.locked")
			panel.modulate = Color(0.55, 0.55, 0.55, 1.0)
			panel.tooltip_text = L.t("camp.pick.locked_tip") + "\n" + panel.tooltip_text

	if step == Paths.CARD:
		_make_combo_glow_row(technique_box)
	if Admin.new_ui():
		_restyle_choice(step, row, purpose, step_head, note, current, maxi(choice_plan.size(), 1), titles[step])

	var note_id:= Consumables.item_for(Consumables.PROMOTE)
	if step in [Paths.TECHNIQUE, Paths.CARD] and Consumables.count(note_id) > 0 and choice_test_options.is_empty():
		var reroll_row:= HBoxContainer.new()
		reroll_row.name = "TacticsRow"
		reroll_row.alignment = BoxContainer.ALIGNMENT_CENTER
		reroll_row.add_theme_constant_override("separation", 8)
		technique_box.add_child(reroll_row)
		var note_chip:= Consumables.chip(note_id, 26)
		reroll_row.add_child(note_chip)
		var reroll:= UI.make_button(L.t("camp.tactics.reroll", { "name": Consumables.item_name(note_id), "n": Consumables.count(note_id) }), hover_sound)
		reroll.name = "TacticsReroll"
		reroll.custom_minimum_size = Vector2(0, 40)
		reroll.tooltip_text = L.t("camp.tactics.reroll_tip")
		reroll.pressed.connect(_use_tactics.bind(merc, step))
		reroll_row.add_child(reroll)
	var bottom_space:= Control.new()
	bottom_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	technique_box.add_child(bottom_space)
	if cancellable or promoting == merc:

		var bottom:= HBoxContainer.new()
		bottom.name = "PromotionBottom"
		bottom.alignment = BoxContainer.ALIGNMENT_CENTER
		bottom.add_theme_constant_override("separation", 18)
		technique_box.add_child(bottom)
		var wage_line:= promotion_choice_wage_line(merc)
		if wage_line != "":

			var wage_box:= HBoxContainer.new()
			wage_box.name = "PromotionWage"
			wage_box.add_theme_constant_override("separation", 6)
			wage_box.tooltip_text = L.t("camp.promote.wage_tip")
			wage_box.mouse_filter = Control.MOUSE_FILTER_PASS
			var wage_chip:= Icons.chip("wage", L.t("camp.stat.wage"), "", 22)
			wage_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wage_box.add_child(wage_chip)
			var wage_label:= UI.make_label(wage_line, 17)
			wage_label.autowrap_mode = TextServer.AUTOWRAP_OFF
			wage_label.add_theme_color_override("font_color", COST_COLOR)
			wage_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wage_box.add_child(wage_label)
			bottom.add_child(wage_box)

		if cancellable:
			var cancel:= UI.make_button(L.t("camp.promote.cancel"), hover_sound)
			cancel.custom_minimum_size = Vector2(260, 44)
			cancel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			cancel.pressed.connect(cancel_promotion)
			bottom.add_child(cancel)
		# 新しい画面の道選び：下の段は道の札に押し出されて見えないので、左上の空きに「戻る」と上がる日当を置く
		if Admin.new_ui() and step == Paths.PATH:
			var old_corner:= technique_overlay.get_node_or_null("PromotionCorner")
			if old_corner != null:
				technique_overlay.remove_child(old_corner)
				old_corner.queue_free()
			var corner:= HBoxContainer.new()
			corner.name = "PromotionCorner"
			corner.add_theme_constant_override("separation", 10)
			# 「詳しく」の窓や山札より手前に出ないよう、z_index は付けない
			corner.position = Vector2(28, 26)
			technique_overlay.add_child(corner)
			# 「やめる」の右に、上がる日当を2行で（題の「昇進」にも、下の名前の行にも重ならない）
			var kids: Array = bottom.get_children()
			kids.reverse()
			for child in kids:
				child.reparent(corner, false)
				if child is Control:
					(child as Control).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				if child is Button:
					(child as Button).custom_minimum_size.x = 150
					# 長い言葉（英語など）は、幅を広げずに2行へ
					UI.fit_button(child, 20, 14, true)
				elif child is HBoxContainer:
					var wage_text:= child.get_child(-1) as Label
					var head_text:= L.t("camp.promote.if")
					wage_text.text = head_text.strip_edges() + "\n" + wage_text.text.trim_prefix(head_text)
					wage_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
					wage_text.add_theme_constant_override("line_spacing", -6)
			bottom.visible = false
	Sfx.play("open")
	technique_overlay.show()



func _fill_path_choice(column: VBoxContainer, path_id: String, inner: float) -> void:
	if Admin.new_ui():
		_fill_path_choice_new(column, path_id, inner)
		return
	var path: Dictionary = Paths.PATHS[path_id]
	var path_head:= HBoxContainer.new()
	path_head.alignment = BoxContainer.ALIGNMENT_CENTER
	path_head.add_theme_constant_override("separation", 8)
	column.add_child(path_head)
	var chip:= Paths.chip(path_id, 36)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	path_head.add_child(chip)
	path_head.add_child(UI.make_label(Paths.path_name(path_id), 26))
	var text:= UI.make_label(Paths.path_text(path_id), 15)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_color_override("font_color", SUB_COLOR)

	text.custom_minimum_size = Vector2(inner, 44)
	text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	column.add_child(text)

	var base_line:= UI.make_label(Paths.base_note(path_id), 13)
	base_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	base_line.custom_minimum_size = Vector2(inner, 0)
	base_line.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	base_line.name = "PathBaseNote"
	column.add_child(base_line)
	column.add_child(_path_base_cards(path_id, 0.42))
	var jobs:= HBoxContainer.new()
	jobs.alignment = BoxContainer.ALIGNMENT_CENTER
	jobs.add_theme_constant_override("separation", 4)
	column.add_child(jobs)
	var count: int = maxi(path["jobs"].size(), 1)
	var picture_width: float = clampf((inner - 4.0 * (count - 1)) / count, 50.0, 100.0)
	for job_id in path["jobs"]:
		var type: Dictionary = MercTypes.TYPES[job_id]
		var job_box:= VBoxContainer.new()
		job_box.add_theme_constant_override("separation", 0)
		job_box.custom_minimum_size.x = picture_width
		jobs.add_child(job_box)
		var picture:= TextureRect.new()
		picture.texture = load(type["image"])
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		picture.custom_minimum_size = Vector2(picture_width, minf(picture_width, 90.0 if inner >= 330.0 else 56.0))
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		job_box.add_child(picture)

		var job_name:= UI.make_label(MercTypes.job_name(job_id), 12)
		job_name.custom_minimum_size.x = picture_width
		UI.fit_text(job_name, 12, 12)
		job_name.tooltip_text = MercTypes.job_name(job_id)
		job_box.add_child(job_name)
		var job_stars:= UI.make_stars(type["tier"], 12)
		job_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

		if float(job_stars.get_theme_font_size("font_size")) * float(type["tier"]) > picture_width:
			job_stars.text = "★%d" % int(type["tier"])
			job_stars.tooltip_text = "★".repeat(int(type["tier"]))
		job_box.add_child(job_stars)





func choice_detail_text(merc: Merc, step: String, option: String) -> String:
	var lines: PackedStringArray = []
	match step:
		Paths.PATH:
			var path: Dictionary = Paths.PATHS[option]
			lines.append(Paths.path_name(option))
			if Admin.new_ui():
				lines.append(Glossary.meaning_of(Paths.path_name(option)))

			if path["trait"] != "":
				lines.append(L.t("camp.path.gain_at3", { "text": Perks.describe(path["trait"]) }))
			lines.append(path_growth_line(option))
		Paths.CARD:
			var card:= load(Paths.card_path(option)) as CardData
			lines.append(L.t("camp.path.card", { "card": card.shown_name(), "cost": card.cost_text() }))
			lines.append(card.describe_for_tier(merc.card_tier()))
		Paths.TECHNIQUE:
			lines.append(L.t("camp.pick.technique_title", { "name": Techniques.technique_name(option), "summary": Techniques.technique_summary(option) }))
			lines.append(L.t("camp.path.grows"))
		Paths.PERK:
			lines.append(Perks.describe(option))
	return "\n".join(lines)



func path_growth_line(path_id: String) -> String:
	var hps: PackedStringArray = []
	var armors: PackedStringArray = []
	var tiers: Array = []
	for job_id in Paths.PATHS[path_id]["jobs"]:
		var type: Dictionary = MercTypes.TYPES[job_id]
		hps.append(str(type["max_hp"]))
		armors.append(str(type.get("armor", 0)))
		tiers.append(type["tier"])
	if tiers.is_empty():
		return ""
	return L.t("camp.path.growth", { "hps": " → ".join(hps), "armors": " → ".join(armors), "min": tiers.min(), "max": tiers.max() })



var choice_detail_popup: Control

var choice_test_options: Array = []


func open_choice_detail(merc: Merc, step: String, option: String) -> void:
	close_choice_detail()
	_hide_card_zoom()
	var shade:= ColorRect.new()
	shade.name = "ChoiceDetailPopup"
	shade.color = Color(0, 0, 0, 0.8)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close_choice_detail())
	technique_overlay.add_child(shade)
	choice_detail_popup = shade

	var full: bool = step == Paths.PATH
	var panel:= PanelContainer.new()
	panel.name = "ChoiceDetailPanel"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.11, 0.086)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	if full:
		panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		panel.offset_left = PATH_DETAIL_MARGIN
		panel.offset_top = PATH_DETAIL_MARGIN
		panel.offset_right = -PATH_DETAIL_MARGIN
		panel.offset_bottom = -PATH_DETAIL_MARGIN
		shade.add_child(panel)
	else:
		var center:= CenterContainer.new()
		center.set_anchors_preset(Control.PRESET_FULL_RECT)
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.add_child(center)
		center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	box.add_child(head)
	var title:= UI.make_label(L.t("camp.details_title", { "choice": choice_label(step, option) }), 28 if full else 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)

	var to_glossary:= UI.make_button(L.t("popup.to_glossary"), hover_sound)
	to_glossary.name = "ChoiceToGlossary"
	head.add_child(to_glossary)
	var close:= UI.make_button(L.t("camp.close_arrow"), hover_sound)
	close.name = "ChoiceDetailClose"
	close.pressed.connect(close_choice_detail)
	if full:
		for button in [to_glossary, close]:
			button.add_theme_font_size_override("font_size", UI.fs(20))
			button.custom_minimum_size.y = 44
	head.add_child(close)

	var body:= box
	var scroll: ScrollContainer = null
	if not full:
		scroll = ScrollContainer.new()
		scroll.name = "ChoiceDetailScroll"
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_style_scroll_bar(scroll.get_v_scroll_bar())
		box.add_child(scroll)
		body = VBoxContainer.new()
		body.name = "ChoiceDetailBody"
		body.add_theme_constant_override("separation", 8)
		scroll.add_child(body)
	var terms: Array = []
	match step:
		Paths.PATH:
			terms = _fill_path_detail(box, option)
		Paths.CARD:
			var card:= load(Paths.card_path(option)) as CardData
			_fill_big_card_detail(body, card, merc.card_tier(), card.describe_for_tier(merc.card_tier()), card.get_keyword_tooltip() if Settings.card_detail else "")
		Paths.TECHNIQUE:
			var forms:= HBoxContainer.new()
			forms.alignment = BoxContainer.ALIGNMENT_CENTER
			forms.add_theme_constant_override("separation", 14)
			body.add_child(forms)
			var first_form: Control = null
			for form_tier in range(Techniques.FIRST_TIER, Techniques.LAST_TIER + 1):
				var form:= CardView.make(load(Techniques.card_path(option, form_tier)) as CardData, form_tier)
				form.mouse_filter = Control.MOUSE_FILTER_IGNORE
				forms.add_child(form)
				if first_form == null:
					first_form = form
			var lines:= UI.make_label(L.t("camp.technique.detail", { "name": Techniques.technique_name(option), "summary": Techniques.technique_summary(option), "forms": "\n".join(Techniques.form_lines(option)) }), 15)
			lines.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			lines.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lines.custom_minimum_size.x = CHOICE_DETAIL_WIDTH
			body.add_child(lines)

			terms = _add_popup_content(body, first_form, CHOICE_DETAIL_WIDTH)
		Paths.PERK:
			var perk_row:= HBoxContainer.new()
			perk_row.add_theme_constant_override("separation", 14)
			body.add_child(perk_row)
			var perk_chip:= Perks.chip(option, 96)
			perk_chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			perk_row.add_child(perk_chip)
			var perk_column:= VBoxContainer.new()
			perk_column.add_theme_constant_override("separation", 8)
			perk_row.add_child(perk_column)


			terms = _add_popup_content(perk_column, perk_chip, PERK_DETAIL_WIDTH)
			var perk_text:= UI.make_label(L.t("r498.perk.no_redo"), 18)
			perk_text.name = "PerkNoRedo"
			perk_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			perk_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			perk_text.custom_minimum_size.x = PERK_DETAIL_WIDTH
			perk_column.add_child(perk_text)
	var first_word: String = terms[0][0] if not terms.is_empty() else ""
	if Glossary.text_of(first_word) == "":
		first_word = "".join(Glossary.find(first_word).slice(0, 1))
	to_glossary.pressed.connect(func(): Glossary.open_at(self, first_word))
	if scroll != null:
		_fit_choice_detail_scroll(scroll, body, head)


func close_choice_detail() -> void:
	if choice_detail_popup != null and is_instance_valid(choice_detail_popup):
		choice_detail_popup.queue_free()
	choice_detail_popup = null
	_hide_card_zoom()



const CHOICE_DETAIL_WIDTH:= 760.0
const PERK_DETAIL_WIDTH:= 560.0





func _add_popup_content(box: VBoxContainer, target: Control, width: float) -> Array:
	if target == null or not target.has_meta("detail"):
		return []
	var content: Dictionary = DetailPopup._content(target, target.get_meta("detail"))

	if content.get("picture") is Node:
		(content["picture"] as Node).free()
	var holder:= VBoxContainer.new()
	holder.name = "PopupContent"
	holder.add_theme_constant_override("separation", 8)
	holder.custom_minimum_size.x = width
	box.add_child(holder)
	DetailPopup._fill_text(holder, content, width, target)
	var title:= holder.get_node_or_null("Title")
	if title != null:
		holder.remove_child(title)
		title.free()
	return content.get("terms", [])




func _fit_choice_detail_scroll(scroll: ScrollContainer, body: Control, head: Control) -> void:
	var view_height: float = get_viewport_rect().size.y

	var room: float = view_height - 32.0 - 52.0 - 8.0 - 24.0
	scroll.custom_minimum_size = Vector2(body.get_combined_minimum_size().x + 16.0, room)
	var refs:= [weakref(scroll), weakref(body), weakref(head)]
	var fit:= func() -> void:
		var fit_scroll: ScrollContainer = refs[0].get_ref()
		var fit_body: Control = refs[1].get_ref()
		var fit_head: Control = refs[2].get_ref()
		if fit_scroll == null or fit_body == null or fit_head == null or not fit_scroll.is_inside_tree():
			return
		var limit: float = fit_scroll.get_viewport_rect().size.y - 32.0 - fit_head.get_combined_minimum_size().y - 8.0 - 24.0
		var need: Vector2 = fit_body.get_combined_minimum_size()
		fit_scroll.custom_minimum_size = Vector2(need.x + 16.0, minf(need.y, limit))
	var tree:= get_tree()
	tree.process_frame.connect(func(): tree.process_frame.connect(fit, CONNECT_ONE_SHOT), CONNECT_ONE_SHOT)



func _fill_big_card_detail(box: VBoxContainer, card: CardData, tier: int, description: String, keywords: String) -> void:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	var holder:= Control.new()
	holder.custom_minimum_size = CardView.SIZE * INFO_ZOOM
	row.add_child(holder)
	var face:= CardView.make(card, tier)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = CardView.SIZE
	face.scale = Vector2(INFO_ZOOM, INFO_ZOOM)
	holder.add_child(face)
	var text_box:= VBoxContainer.new()
	text_box.add_theme_constant_override("separation", 6)

	text_box.custom_minimum_size.x = 520
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text_box)
	var from:= CardView.origin(card)
	if not from.is_empty():
		text_box.add_child(Icons.line(Icons.chip(from["icon"], from["text"], "", 20), from["text"], 14, GOLD_COLOR))
	text_box.add_child(Icons.line(Icons.number("energy", L.t("camp.stat.cost"), card.cost_text(), L.t("camp.stat.cost_tip"), 20, 16),
		description.replace("\n", L.t("camp.sep")), 16))
	if keywords != "":
		var keyword_label:= UI.make_label(keywords, 14)
		keyword_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		keyword_label.add_theme_color_override("font_color", SUB_COLOR)
		keyword_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		keyword_label.custom_minimum_size.x = 520
		text_box.add_child(keyword_label)



const TAVERN_CARD_ROOM:= 368.0
static func tavern_card_ratio(kinds: int) -> float:

	return clampf((TAVERN_CARD_ROOM - 3.0 * (maxi(kinds, 1) - 1)) / maxi(kinds, 1) / CardView.SIZE.x, 0.3, 0.31)



func _count_badge(count: int, face_size: Vector2) -> Label:
	var badge:= UI.make_label("×%d" % count, 15)
	badge.name = "CountBadge"
	badge.add_theme_color_override("font_color", GOLD_COLOR)
	badge.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	badge.add_theme_constant_override("outline_size", 5)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.position = face_size - Vector2(30, 24)
	return badge



func _make_hover_card(card: CardData, tier: int, ratio: float) -> Control:
	var small:= CardView.make_small(card, tier, ratio)
	small.mouse_filter = Control.MOUSE_FILTER_STOP
	small.mouse_entered.connect(_show_card_zoom.bind(small, card, tier, -1, Callable()))
	small.mouse_exited.connect(_hide_card_zoom)
	return small



# 新しい見た目の道の欄：題（大きく）／短い説明／「変わるカード」の線と2枚の札／職の並び（›でつなぐ）
func _fill_path_choice_new(column: VBoxContainer, path_id: String, inner: float) -> void:
	var path: Dictionary = Paths.PATHS[path_id]
	column.add_theme_constant_override("separation", 3)
	var path_head:= HBoxContainer.new()
	path_head.alignment = BoxContainer.ALIGNMENT_CENTER
	path_head.add_theme_constant_override("separation", 10)
	column.add_child(path_head)
	var chip:= Paths.chip(path_id, 34)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	path_head.add_child(chip)
	var path_title:= UI.make_label(Paths.path_name(path_id), 28)
	UI.use_title_font(path_title)
	path_title.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	path_title.mouse_filter = Control.MOUSE_FILTER_PASS
	path_title.mouse_default_cursor_shape = Control.CURSOR_HELP
	path_title.tooltip_text = choice_detail_text(null, Paths.PATH, path_id)
	Glossary.underline(path_title)
	path_head.add_child(path_title)
	var text:= UI.make_label(Paths.path_short(path_id), 16)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.add_theme_color_override("font_color", Color(0.85, 0.82, 0.74))
	# 説明は 1行（はみ出す道は字を小さくする）
	text.custom_minimum_size = Vector2(inner, 26)
	text.clip_text = true
	UI.fit_text(text, 16, 12)
	text.tooltip_text = Paths.base_note(path_id)
	text.mouse_filter = Control.MOUSE_FILTER_PASS
	column.add_child(text)
	# ── 変わるカード ──
	var rule:= Control.new()
	rule.custom_minimum_size = Vector2(inner, 24)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.name = "PathBaseNote"
	var rule_text:= UI.make_label(L.t("camp.promote.changing_cards"), 15)
	rule_text.add_theme_color_override("font_color", Color(0.85, 0.72, 0.45))
	rule_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule_text.size = Vector2(inner, 24)
	rule.add_child(rule_text)
	rule.draw.connect(func():
		var half: float = inner / 2.0
		var gap_half: float = 70.0
		rule.draw_line(Vector2(inner * 0.06, 12), Vector2(half - gap_half, 12), Color(0.85, 0.72, 0.45, 0.6), 1.0)
		rule.draw_line(Vector2(half + gap_half, 12), Vector2(inner * 0.94, 12), Color(0.85, 0.72, 0.45, 0.6), 1.0))
	column.add_child(rule)
	column.add_child(_path_base_cards(path_id, 0.72))
	var jobs:= HBoxContainer.new()
	jobs.alignment = BoxContainer.ALIGNMENT_CENTER
	jobs.add_theme_constant_override("separation", 2)
	column.add_child(jobs)
	var count: int = maxi(path["jobs"].size(), 1)
	var picture_width: float = clampf((inner - 22.0 * (count - 1)) / count, 50.0, 110.0)
	var k:= 0
	for job_id in path["jobs"]:
		if k > 0:
			var arrow:= UI.make_label("›", 26)
			arrow.add_theme_color_override("font_color", GOLD_COLOR)
			arrow.size_flags_vertical = Control.SIZE_SHRINK_END
			arrow.custom_minimum_size = Vector2(20, 0)
			arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			jobs.add_child(arrow)
		k += 1
		var type: Dictionary = MercTypes.TYPES[job_id]
		var job_box:= VBoxContainer.new()
		job_box.add_theme_constant_override("separation", 0)
		job_box.custom_minimum_size.x = picture_width
		jobs.add_child(job_box)
		var picture:= TextureRect.new()
		picture.texture = load(type["image"])
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(picture_width, minf(picture_width, 76.0))
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		job_box.add_child(picture)
		var job_name:= UI.make_label(MercTypes.job_name(job_id), 15)
		job_name.custom_minimum_size.x = picture_width
		job_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.fit_text(job_name, 15, 12)
		job_name.tooltip_text = MercTypes.job_name(job_id)
		job_box.add_child(job_name)
		var job_stars:= UI.make_stars(type["tier"], 15)
		job_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if float(job_stars.get_theme_font_size("font_size")) * float(type["tier"]) > picture_width + 10.0:
			job_stars.add_theme_font_size_override("font_size", int((picture_width + 10.0) / float(type["tier"])))
		job_box.add_child(job_stars)


func _path_base_cards(path_id: String, ratio: float) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.name = "PathBaseCards"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	for id in Paths.base_ids(path_id):
		if ResourceLoader.exists(Paths.card_path(id)):
			var small:= CardView.make_small(load(Paths.card_path(id)) as CardData, 2, ratio)
			small.name = "PathBaseCard"
			row.add_child(small)
	return row



const PATH_DETAIL_MARGIN:= 16.0
const PATH_CARD_RATIO:= 0.9

const PATH_CARDS_PER_ROW:= 7







func _fill_path_detail(box: VBoxContainer, path_id: String) -> Array:
	var path: Dictionary = Paths.PATHS[path_id]
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var text_width: float = get_viewport_rect().size.x - 2.0 * PATH_DETAIL_MARGIN - 32.0 - 8.0
	var chip:= Paths.chip(path_id, 36)
	var terms:= _add_popup_content(box, chip, text_width)
	chip.free()
	var text: Control = box.get_node_or_null("PopupContent")

	var term_parts: Array = []
	if text != null:
		text.name = "PathText"
		var term_list: Node = text.get_node_or_null("Terms")
		if term_list != null:
			var at: int = term_list.get_index()
			if at > 0:
				term_parts.append(text.get_child(at - 1))
			term_parts.append(term_list)
			for part in term_parts:
				text.remove_child(part)

	var base_line:= UI.make_label(Paths.base_note(path_id), 18)
	base_line.name = "PathBaseNote"
	base_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	base_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	base_line.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	box.add_child(base_line)
	var base_cards:= _path_base_cards(path_id, 0.5)
	base_cards.alignment = BoxContainer.ALIGNMENT_BEGIN
	box.add_child(base_cards)
	# 変わるカードは下のカードの候補の先頭に印つきで出すので、ここには出さない（スクロールせずに収める）
	base_line.visible = false
	base_cards.visible = false

	var face_bar:= HBoxContainer.new()
	face_bar.name = "PathFaceBar"
	face_bar.add_theme_constant_override("separation", 10)
	box.add_child(face_bar)
	var faces:= []
	var buttons:= []
	var face_keys: Array = ["camp.path.face_cards", "camp.path.face_more"]
	if not term_parts.is_empty():
		face_keys.append("r498.path.face_terms")
	for key in face_keys:
		var button:= UI.make_button(L.t(key, { "n": terms.size() }), hover_sound)
		button.name = { "camp.path.face_cards": "PathFaceCards", "camp.path.face_more": "PathFaceMore" }.get(key, "PathFaceTerms")
		button.add_theme_font_size_override("font_size", UI.fs(20))
		button.custom_minimum_size = Vector2(260, 56)
		button.focus_mode = Control.FOCUS_NONE
		button.set_meta("no_click", true)
		face_bar.add_child(button)
		buttons.append(button)
		var face:= ScrollContainer.new()
		face.name = { "camp.path.face_cards": "PathCardsFace", "camp.path.face_more": "PathMoreFace" }.get(key, "PathTermsFace")
		face.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		face.size_flags_vertical = Control.SIZE_EXPAND_FILL
		face.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_scroll_bar(face.get_v_scroll_bar())
		box.add_child(face)
		faces.append(face)
	var show_face:= func(index: int) -> void:
		for i in faces.size():
			(faces[i] as Control).visible = i == index
			var lit: bool = i == index
			var button: Button = buttons[i]
			for state in ["normal", "hover", "pressed"]:
				button.add_theme_stylebox_override(state, _glow_style(GOLD_COLOR if lit else Color(0.45, 0.5, 0.6), lit or state == "hover"))
			button.add_theme_color_override("font_color", GOLD_COLOR if lit else Color.WHITE)
	for i in buttons.size():
		(buttons[i] as Button).pressed.connect(func():
			Sfx.play("tab")
			show_face.call(i))
	show_face.call(0)
	_fill_path_cards_face(faces[0], path_id)
	_fill_path_more_face(faces[1], path)
	if faces.size() >= 3:
		var term_column:= VBoxContainer.new()
		term_column.name = "PathTerms"
		term_column.add_theme_constant_override("separation", 8)
		term_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		faces[2].add_child(term_column)
		for part in term_parts:
			term_column.add_child(part)
	else:
		for part in term_parts:
			part.free()
	return terms



func _fill_path_cards_face(face: ScrollContainer, path_id: String) -> void:
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	face.add_child(column)
	var shown: Array = Paths.shown_cards(path_id)
	var open_count: int = shown.filter(func(one): return one[1]).size()
	var heading:= _make_heading(L.t("camp.path.cards_head", { "count": open_count, "all": shown.size() }))
	heading.name = "PathCardsHead"
	heading.add_theme_font_size_override("font_size", UI.fs(18))
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(heading)
	# 「変わるカード」の札が、見出しにかからないだけ空ける
	var gap:= Control.new()
	gap.custom_minimum_size.y = 8
	column.add_child(gap)
	var grid:= GridContainer.new()
	grid.name = "PathCardsGrid"
	# 2段に収める（スクロールさせない）
	grid.columns = clampi(ceili(shown.size() / 2.0), PATH_CARDS_PER_ROW, 9)
	var ratio: float = PATH_CARD_RATIO if shown.size() <= 18 else PATH_CARD_RATIO * 0.8
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	# 道を選ぶと基本カードから変わる2枚を先頭に、金の縁と「変わるカード」の札で示す
	var base_ids: Array = Paths.base_ids(path_id)
	var ordered: Array = []
	for id in base_ids:
		for one in shown:
			if one[0] == id and one[1] and not ordered.has(one):
				ordered.append(one)
	for one in shown:
		if not ordered.has(one):
			ordered.append(one)
	for one in ordered:
		if one[1]:
			var small:= _make_hover_card(load(Paths.card_path(one[0])) as CardData, 2, ratio)
			small.name = "PathCard"
			grid.add_child(small)
			if one[0] in base_ids:
				_mark_changing_card(small)
		else:
			grid.add_child(make_locked_path_card(path_id, _open_locked_card_note, ratio))




# 「基本カードがこれに変わる」印：金の縁と、上に小さな札
func _mark_changing_card(card: Control) -> void:
	card.name = "PathBaseChange"
	card.tooltip_text = L.t("camp.promote.changing_tip") + ("\n" + card.tooltip_text if card.tooltip_text != "" else "")
	var mark:= Control.new()
	mark.name = "ChangeMark"
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.add_child(mark)
	mark.draw.connect(func():
		var r:= Rect2(Vector2(-4, -4), card.size + Vector2(8, 8))
		mark.draw_rect(r, Color(1, 0.8, 0.3, 0.95), false, 3.0)
		mark.draw_rect(r.grow(3), Color(1, 0.8, 0.3, 0.3), false, 3.0))
	var tag:= PanelContainer.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.86, 0.66, 0.22)
	style.set_corner_radius_all(4)
	style.content_margin_left = 6
	style.content_margin_right = 6
	tag.add_theme_stylebox_override("panel", style)
	var word:= UI.make_label(L.t("camp.promote.changing_cards"), 13)
	word.add_theme_color_override("font_color", Color(0.18, 0.1, 0.03))
	word.add_theme_constant_override("outline_size", 0)
	tag.add_child(word)
	card.add_child(tag)
	tag.position = Vector2(0, -14)
	card.resized.connect(func(): tag.position = Vector2((card.size.x - tag.size.x) / 2.0, -14))


static func make_locked_path_card(path_id: String, on_press: Callable, ratio: float = PATH_CARD_RATIO) -> Control:
	var locked:= Panel.new()
	locked.name = "LockedPathCard"
	locked.set_meta("locked_path_card", path_id)
	locked.custom_minimum_size = CardView.SIZE * ratio
	locked.mouse_filter = Control.MOUSE_FILTER_STOP
	locked.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.118, 0.092, 0.072)
	style.border_color = Color(0.4, 0.43, 0.52)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	locked.add_theme_stylebox_override("panel", style)
	var lit:= style.duplicate() as StyleBoxFlat
	lit.border_color = Color(1.0, 0.82, 0.35)
	lit.bg_color = Color(0.16, 0.126, 0.098)
	locked.mouse_entered.connect(func(): locked.add_theme_stylebox_override("panel", lit))
	locked.mouse_exited.connect(func(): locked.add_theme_stylebox_override("panel", style))
	var mark:= UI.make_label(L.t("camp.path.locked_mark"), int(round(96 * ratio)))
	mark.name = "LockedMark"
	mark.set_anchors_preset(Control.PRESET_FULL_RECT)
	mark.offset_bottom = -28.0 * ratio
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.add_theme_color_override("font_color", Color(0.62, 0.66, 0.76))
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	locked.add_child(mark)
	var note:= UI.make_label(L.t("camp.path.locked_open_at"), maxi(12, int(round(16 * ratio))))
	note.name = "LockedNote"
	note.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	note.offset_top = -34.0 * ratio
	note.offset_bottom = -8.0 * ratio
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_color", Color(1.0, 0.85, 0.48))
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	locked.add_child(note)
	locked.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			locked.accept_event()
			on_press.call(path_id))
	return locked



static func locked_path_card_lines(path_id: String) -> PackedStringArray:
	var left: int = Paths.shown_cards(path_id).filter(func(one): return not one[1]).size()
	return PackedStringArray([L.t("camp.path.locked_title"), L.t("camp.path.locked_how", { "left": left }),
		L.t("camp.path.locked_raised", { "count": Records.path_raised_count(path_id) })])



static func open_locked_card_note(host: Control, path_id: String) -> Control:
	var old:= host.get_node_or_null("LockedCardNote")
	if old != null:
		old.free()
	var shade:= ColorRect.new()
	shade.name = "LockedCardNote"
	shade.color = Color(0, 0, 0, 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(shade)
	shade.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			shade.accept_event()
			shade.queue_free())
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.118, 0.092, 0.072, 0.98)
	style.border_color = Color(1.0, 0.82, 0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var lines:= locked_path_card_lines(path_id)
	for i in lines.size():
		var label:= UI.make_label(lines[i], 24 if i == 0 else 18)
		label.name = "LockedNoteLine%d" % i
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

		label.custom_minimum_size.x = minf(560.0, host.get_viewport_rect().size.x - 120.0)
		if i == 0:
			label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.48))
		column.add_child(label)
	var close:= Button.new()
	close.name = "LockedNoteClose"
	close.text = L.t("popup.close")
	close.focus_mode = Control.FOCUS_NONE
	close.add_theme_font_size_override("font_size", UI.fs(18))
	close.custom_minimum_size = Vector2(140, 44)
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.pressed.connect(func(): shade.queue_free())
	column.add_child(close)
	Sfx.play("open")
	return shade


func _open_locked_card_note(path_id: String) -> void:
	if choice_detail_popup != null and is_instance_valid(choice_detail_popup):
		open_locked_card_note(choice_detail_popup, path_id)



func _fill_path_more_face(face: ScrollContainer, path: Dictionary) -> void:
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	face.add_child(column)

	var jobs:= HBoxContainer.new()
	jobs.name = "PathJobs"
	jobs.alignment = BoxContainer.ALIGNMENT_CENTER
	jobs.add_theme_constant_override("separation", 16)
	column.add_child(jobs)
	var first_job:= true
	for job_id in path["jobs"]:
		# 職と職のあいだに「›」（昇進の順）
		if not first_job:
			var arrow:= UI.make_label("›", 40)
			arrow.name = "PathJobArrow"
			arrow.add_theme_color_override("font_color", GOLD_COLOR)
			arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			arrow.size_flags_vertical = Control.SIZE_FILL
			jobs.add_child(arrow)
		first_job = false
		var type: Dictionary = MercTypes.TYPES[job_id]
		var job_box:= VBoxContainer.new()
		job_box.add_theme_constant_override("separation", 2)
		jobs.add_child(job_box)
		var picture:= TextureRect.new()
		picture.texture = load(type["image"])
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(110, 72)
		job_box.add_child(picture)
		job_box.add_child(UI.make_job_line(MercTypes.job_name(job_id), type["tier"], 16, Color.WHITE))
		var numbers:= HBoxContainer.new()
		numbers.alignment = BoxContainer.ALIGNMENT_CENTER
		numbers.add_theme_constant_override("separation", 10)
		numbers.add_child(Icons.number("hp", "HP", str(type["max_hp"]), "", 17, 16, SUB_COLOR))
		numbers.add_child(Icons.number("armor", L.t("camp.stat.innate_armor"), str(type.get("armor", 0)), "", 17, 16, SUB_COLOR))

		numbers.add_child(Icons.number("wage", L.t("camp.stat.wage"), str(MercTypes.WAGES[type["tier"]]), "", 17, 16, GOLD_COLOR))
		job_box.add_child(numbers)

	var tech_head:= _make_heading(L.t("camp.path.techniques_head"))
	tech_head.add_theme_font_size_override("font_size", UI.fs(16))
	column.add_child(tech_head)
	var techniques:= HFlowContainer.new()
	techniques.name = "PathTechniques"
	techniques.alignment = FlowContainer.ALIGNMENT_CENTER
	techniques.add_theme_constant_override("h_separation", 8)
	techniques.add_theme_constant_override("v_separation", 8)
	column.add_child(techniques)
	for technique_id in path["techniques"]:
		var small:= _make_hover_card(load(Techniques.card_path(technique_id, Techniques.LAST_TIER)) as CardData, Techniques.LAST_TIER, PATH_CARD_RATIO * 0.68)
		small.name = "PathTechCard"
		techniques.add_child(small)

	var perk_box:= VBoxContainer.new()
	perk_box.name = "PathPerks"
	perk_box.add_theme_constant_override("separation", 2)
	column.add_child(perk_box)
	if path["trait"] != "":
		perk_box.add_child(Icons.line(Perks.chip(path["trait"], 24, true), L.t("camp.path.gain_at3_line") + Perks.describe(path["trait"]), 16, GOLD_COLOR))
	for perk_id in path["perks"]:
		perk_box.add_child(Icons.line(Perks.chip(perk_id, 24), Perks.describe(perk_id), 16))
	var text_width: float = get_viewport_rect().size.x - PATH_DETAIL_MARGIN * 2.0 - 32.0 - 4.0 - 28.0 - 10.0 - 24.0
	for line in perk_box.get_children():
		for label in line.find_children("*", "Label", true, false):
			(label as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			(label as Label).custom_minimum_size.x = text_width



func _dev_epithet(merc: Merc) -> void:
	var ids: Array = Epithets.EPITHETS.keys()
	var next_id: String = ids[(ids.find(merc.epithet) + 1) % ids.size()]
	if merc.epithet == "":
		merc.set_epithet(next_id)
	else:
		merc.epithet = next_id
	_refresh()



func _dev_promote(merc: Merc) -> void:
	merc.merit = maxi(merc.merit, merc.merit_needed())
	promote(merc)






func swap_item(merc: Merc, index: int) -> void:
	equip_from_stash(merc, index)
	technique_overlay.hide()
	_refresh()



func remove_item(merc: Merc, slot: String = "") -> void:
	unequip(merc, slot)
	technique_overlay.hide()
	_refresh()



func _open_item_picker(merc: Merc, slot: String = Equipment.WEAPON) -> void:
	for child in technique_box.get_children():
		technique_box.remove_child(child)
		child.queue_free()
	var slot_name: String = Equipment.slot_name(slot)
	technique_box.add_child(UI.make_label(L.t("camp.gear_pick.title", { "name": MercTypes.shown_name(merc.display_name), "job": merc.job_name, "slot": slot_name }), 28))
	var now_id:= merc.slot_item(slot)
	var current:= UI.make_label(L.t("camp.gear_pick.current", { "slot": slot_name, "text": L.t("camp.gear_pick.current_item", { "name": Heirlooms.merc_label(merc, slot), "effects": L.t("camp.sep").join(Equipment.effects(now_id)) })
		if now_id != "" else L.t("camp.none") }), 16)
	current.add_theme_color_override("font_color", SUB_COLOR)
	current.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	current.custom_minimum_size.x = 600
	technique_box.add_child(current)
	var scroll:= ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	technique_box.add_child(scroll)
	var list:= VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	var fitting: Array = range(Run.stash.size()).filter(func(i): return Equipment.ITEMS[Run.stash[i]]["slot"] == slot)

	fitting.sort_custom(func(a, b): return merc.can_equip(Run.stash[a]) and not merc.can_equip(Run.stash[b]))
	if fitting.is_empty():
		list.add_child(_make_heading(L.t("camp.gear_pick.none", { "slot": slot_name })))
	for i in fitting:
		var id: String = Run.stash[i]
		var worn_text:= Repair.stash_armor_text(i)
		var ok:= merc.can_equip(id)
		var pick_text:= L.t("camp.gear_pick.item", { "name": Heirlooms.stash_label(i), "text": Equipment.describe(id).split("\n")[0], "worn": L.t("camp.gear_pick.worn_sep") + worn_text if worn_text != "" else "" })
		if not ok:
			pick_text = L.t("camp.gear_pick.cannot", { "why": L.t("r475.keystone_only") if Equipment.keystone_only(id) and not merc.keystone else (Equipment.wear_block_text(id) if not merc.can_wear(id) else L.t("camp.gear_pick.cannot_now")), "text": pick_text })
		var pick:= _make_action(pick_text, swap_item.bind(merc, i), ok)
		pick.clip_text = true
		pick.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		pick.tooltip_text = Equipment.describe_with_flavor(id)
		_set_item_icon(pick, id, 32)
		Grades.paint(pick, Grades.of_item(id))
		if not ok:
			pick.modulate = Color(1, 1, 1, 0.5)
		pick.add_theme_font_size_override("font_size", UI.fs(16))
		pick.custom_minimum_size.y = 40
		list.add_child(pick)
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	technique_box.add_child(buttons)
	var remove:= _make_action(L.t("camp.gear_pick.remove"), remove_item.bind(merc, slot), now_id != "" and not merc.gear_locked(slot))
	remove.custom_minimum_size = Vector2(240, 48)
	buttons.add_child(remove)
	var cancel:= _make_action(L.t("camp.cancel"), technique_overlay.hide, true)
	cancel.custom_minimum_size = Vector2(160, 48)
	buttons.add_child(cancel)
	Sfx.play("open")
	technique_overlay.show()








func fit(merc: Merc, card_path: String, index: int, overwrite: int = -1) -> bool:
	if index < 0 or index >= Run.fittings.size() or merc not in Battle.party or not merc.cards.has(card_path):
		return false
	var id: String = Run.fittings[index]

	if merc.undead or Fittings.blocked_reason(id, load(card_path) as CardData, fits_left(merc, card_path, overwrite)) != "":
		return false
	if Fittings.merc_blocked_reason(id, merc) != "":
		return false

	if overwrite == 1 and merc.second_fitting_on(card_path) != "":
		merc.fittings[Fittings.key_of(card_path) + Merc.SECOND_FITTING] = id
	elif overwrite < 0 and can_fit_second(merc, card_path):
		merc.fittings[Fittings.key_of(card_path) + Merc.SECOND_FITTING] = id
	else:
		merc.fittings[Fittings.key_of(card_path)] = id

	Fittings.after_fit(merc, card_path, id)
	Run.fittings.remove_at(index)
	Sfx.play("fit")
	return true



# 付けるときに残る仕込み。付け口が埋まっていれば、which 番（無ければ 0番）を捨てて付け替える
static func fits_left(merc: Merc, card_path: String, which: int = -1) -> Array:
	var on:= fittings_on(merc, card_path)
	if on.size() >= card_fit_slots(merc, card_path):
		on.remove_at(clampi(which, 0, on.size() - 1))
	return on


# 付け替えで捨てられる番号（付けられない組み合わせと、同じ仕込みは外す）
static func swap_choices(merc: Merc, card_path: String, id: String) -> Array:
	var on:= fittings_on(merc, card_path)
	return range(on.size()).filter(func(k): return on[k] != id and Fittings.blocked_reason(id, load(card_path) as CardData, fits_left(merc, card_path, k)) == "")


func can_fit_second(merc: Merc, card_path: String) -> bool:
	return card_fit_slots(merc, card_path) == 2 and merc.fitting_on(card_path) != "" and merc.second_fitting_on(card_path) == ""



const SECOND_FIT_CARDS:= 4



static func second_fit_count(merc: Merc) -> int:
	return merc.fittings.keys().filter(func(key): return String(key).ends_with(Merc.SECOND_FITTING) and String(merc.fittings[key]) != "").size()



static func card_fit_slots(merc: Merc, card_path: String) -> int:
	if fit_slots() < 2:
		return 1
	if merc.second_fitting_on(card_path) != "" or second_fit_count(merc) < SECOND_FIT_CARDS:
		return 2
	return 1



static func fit_slots() -> int:
	return 2 if Supplies.stat("double_fit") > 0 else 1



static func fittings_on(merc: Merc, card_path: String) -> Array:
	return [merc.fitting_on(card_path), merc.second_fitting_on(card_path)].filter(func(id): return id != "")



func sell_fitting(index: int) -> void:
	if index < 0 or index >= Run.fittings.size():
		return
	var sold: String = Run.fittings[index]
	Run.fittings.remove_at(index)
	Tally.note_sale(Fittings.fitting_name(sold), Fittings.sell_price(sold))
	Run.earn("material", Fittings.sell_price(sold))
	Sfx.play("sell")



func sell_fittings_of(grade: String) -> int:
	var kept:= []
	var total:= 0
	var count:= 0
	for id in Run.fittings:
		if Fittings.grade_of(id) == grade:
			total += Fittings.sell_price(id)
			Tally.note_sale(Fittings.fitting_name(id), Fittings.sell_price(id))
			count += 1
		else:
			kept.append(id)
	Run.fittings = kept
	Run.earn("material", total)
	if count > 0:
		Sfx.play("sell")
	return count



func ask_sell_fittings(grade: String) -> void:
	var names:= {}
	var total:= 0
	for id in Run.fittings:
		if Fittings.grade_of(id) == grade:
			names[Fittings.fitting_name(id)] = names.get(Fittings.fitting_name(id), 0) + 1
			total += Fittings.sell_price(id)
	if names.is_empty():
		return
	var parts: PackedStringArray = []
	for one in names:
		parts.append("%s ×%d" % [one, names[one]])
	ask_confirm(L.t("camp.fit.sell_all_ask", { "grade": L.t(Fittings.GRADE_NAMES[grade]) }), [L.t("camp.fit.sell_items", { "list": L.t("camp.sep").join(parts) }), L.t("camp.fit.sell_total", { "total": total }),
		L.t("camp.sold_gone")], L.t("camp.heir.sell_yes"), func():
			sell_fittings_of(grade)
			fit_selected = -1
			if store_overlay != null and store_overlay.visible:
				_refresh_store()
			else:
				_refresh_fittings())



func sort_fittings() -> void:
	Run.fittings.sort_custom(func(a, b):
		var order_a: int = Fittings.GRADE_ORDER.find(Fittings.grade_of(a))
		var order_b: int = Fittings.GRADE_ORDER.find(Fittings.grade_of(b))
		return order_a < order_b if order_a != order_b else a < b)



func fitting_shop() -> Array:
	return Market.shelf(Market.FITTING)



func buy_fitting(index: int) -> void:
	Market.buy(Market.FITTING, index)







# 新しい町の画面：修練場・鍛冶場を初めて開いたとき、押すボタンを光らせて案内する
func _room_guide(id: String, target_name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var target: Control = find_child(target_name, true, false)
	Guide.notice(self, id, {}, target if target != null and target.is_visible_in_tree() else null)


func open_store(tab: String = "buy") -> void:

	if not shop_here() and not Smithy.rest_open():
		return
	if not shop_here():
		tab = "smith"

	elif not merchant_here() and tab not in ["buy", "sell", "smith"]:
		tab = "buy"
	if Market.in_town() and not Market.town_has(tab):
		tab = "buy"
	Guide.did(self, "store")
	new_guide_mark("store")
	# 新しい画面：町の酒場を初めて開いたら、雇う案内（雇い口の先頭の傭兵を光らせる）
	if Admin.new_ui() and tab == "tavern":
		(func():
			await get_tree().process_frame
			await get_tree().process_frame
			var first: Control = find_child("TavernMerc_0", true, false)
			if first != null and first.is_visible_in_tree():
				Guide.notice(self, "hire", {}, first)).call()
	Sfx.play("tab" if store_overlay != null and store_overlay.visible else "open")

	store_tab = "buy" if tab == "trade" else tab
	if store_overlay == null:
		store_overlay = ColorRect.new()
		store_overlay.name = "Store"
		store_overlay.color = UI.BACKGROUND_COLOR
		store_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)

		Scenery.dress(store_overlay, Scenery.for_screen("shop"))
		add_child(store_overlay)
		var margin:= MarginContainer.new()
		margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		for side in ["left", "top", "right", "bottom"]:
			margin.add_theme_constant_override("margin_" + side, 16)

		margin.add_theme_constant_override("margin_top", 8)
		margin.add_theme_constant_override("margin_bottom", 8)
		store_overlay.add_child(margin)
		var outer:= VBoxContainer.new()
		outer.add_theme_constant_override("separation", 6)
		margin.add_child(outer)

		store_top = VBoxContainer.new()
		store_top.name = "StoreTop"
		store_top.add_theme_constant_override("separation", 4)
		outer.add_child(store_top)
		store_box = VBoxContainer.new()
		store_box.add_theme_constant_override("separation", 4)
		store_box.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var store_scroll:= ScrollContainer.new()
		store_scroll.name = "StoreScroll"
		store_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

		store_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		outer.add_child(store_scroll)
		store_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		store_scroll.add_child(store_box)
		store_scroll.resized.connect(func(): store_box.custom_minimum_size.y = store_scroll.size.y)

		store_bottom = HBoxContainer.new()
		store_bottom.add_theme_constant_override("separation", 10)
		outer.add_child(store_bottom)
		store_guide_slot = VBoxContainer.new()
		store_guide_slot.name = "StoreGuideSlot"
		store_guide_slot.set_meta("text_width", 380.0)
		store_bottom.add_child(store_guide_slot)



		_raise_popups()
	store_overlay.show()

	Guide.relocate(self)
	_refresh_store()




func _raise_popups() -> void:
	var popups: Array = get_children().filter(func(child): return child is CanvasItem and (child as CanvasItem).z_index > 0 and child != store_overlay)
	popups.sort_custom(func(a, b): return a.z_index < b.z_index)
	for popup in popups:
		move_child(popup, -1)


func close_store() -> void:
	Sfx.play("close")
	close_dojo(false)
	if store_overlay != null:
		store_overlay.hide()
	Guide.relocate(self)
	_refresh()



func _style_store_tab(button: Button, selected: bool) -> void:
	for state in ["normal", "hover", "pressed"]:
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0.36, 0.31, 0.2) if selected else (Color(0.222, 0.175, 0.136) if state == "hover" else Color(0.14, 0.11, 0.086, 0.92))
		style.border_color = GOLD_COLOR if selected else Color(0.4, 0.42, 0.5)
		style.set_border_width_all(2 if selected else 1)
		style.border_width_bottom = 6 if selected else 1
		style.set_corner_radius_all(6)
		style.content_margin_left = 12
		style.content_margin_right = 12
		button.add_theme_stylebox_override(state, style)
	if selected:
		button.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))



func _refresh_store() -> void:

	if store_box == null or not is_instance_valid(store_box):
		return
	SaveGame.save("camp")

	var kept_scrolls: Array = remember_scrolls(store_box) if store_tab == store_scroll_tab else []
	store_scroll_tab = store_tab
	for child in store_box.get_children() + store_top.get_children():
		child.get_parent().remove_child(child)
		child.queue_free()

	var town: Dictionary = Market.shop_node()


	var tab_row:= HBoxContainer.new()
	tab_row.name = "StoreTabs"
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_row.add_theme_constant_override("separation", 10)
	store_top.add_child(tab_row)
	var head:= HBoxContainer.new()
	head.name = "StoreHead"
	head.add_theme_constant_override("separation", 14)
	store_top.add_child(head)


	var close:= UI.make_button(L.t("camp.store.back") if merchant_here() else L.t("camp.smithy_back"), hover_sound)
	close.name = "StoreClose"
	close.add_theme_font_size_override("font_size", UI.fs(16))
	close.custom_minimum_size.y = 32
	close.pressed.connect(close_store)
	var title:= UI.make_title({ "tavern": L.t("camp.store.tavern"), "dojo": L.t("camp.store.dojo"), "trade": L.t("camp.store.trade"), "smith": L.t("camp.store.smith") }.get(store_tab, L.t("endless.merchant.button") if not merchant_here() and Market.merchant_open() else L.t("camp.store.shop")), 22)
	title.name = "StoreTitle"
	head.add_child(title)

	if store_tab == "sell" and not Run.cargo.is_empty():
		var sell_cargo:= _cargo_line()
		sell_cargo.tooltip_text = sell_cargo.text + "\n" + sell_cargo.tooltip_text
		sell_cargo.text = L.t("camp.trade.load", { "used": Trade.used(), "capacity": Trade.capacity() })
		sell_cargo.autowrap_mode = TextServer.AUTOWRAP_OFF
		sell_cargo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(sell_cargo)


	var tab_buttons: Array = []

	var store_tabs: Array = [["tavern", L.t("camp.store.tavern")], ["buy", L.t("camp.store.buy")], ["sell", L.t("camp.store.sell")], ["heal", L.t("camp.store.heal")], ["dojo", L.t("camp.store.dojo")], ["smith", L.t("camp.store.smith")]]
	if not merchant_here():
		store_tabs = [["smith", L.t("camp.store.smith")]]

		if Market.merchant_open():
			store_tabs = [["buy", L.t("camp.store.buy")], ["sell", L.t("camp.store.sell")]] + (store_tabs if Smithy.rest_open() else [])
	store_tabs = store_tabs.filter(func(one): return not Market.in_town() or Market.town_has(String(one[0])))
	for tab in store_tabs:
		var tab_button:= _make_action(tab[1], func():
			Sfx.play("tab")
			store_tab = tab[0]
			new_guide_mark("store")
			_refresh_store(), true)
		tab_button.custom_minimum_size = Vector2(128, 44)
		tab_button.add_theme_font_size_override("font_size", UI.fs(19))
		tab_button.add_theme_constant_override("h_separation", 8)


		_set_button_icon(tab_button, { "tavern": "ui/tavern", "heal": "intent_heal", "dojo": Lessons.DOJO_ICON, "trade": "tr_cloth", "smith": "ui/smithy" }.get(tab[0], "gold"), 28)
		_style_store_tab(tab_button, store_tab == tab[0])

		if tab[0] == "sell":
			tab_button.name = "SellTab"
			tab_button.tooltip_text = L.t("camp.store.sell_tip", { "goods": Run.goods.size(), "items": Run.consumables.size() })

		if tab[0] == "trade":
			tab_button.name = "TradeTab"
			tab_button.text = trade_tab_text()
			tab_button.tooltip_text = L.t("camp.store.trade_tip", { "used": Trade.used(), "capacity": Trade.capacity() })
			if Trade.used() > 0:
				tab_button.add_theme_font_size_override("font_size", UI.fs(17))
				tab_button.add_theme_color_override("font_color", CARGO_FULL_COLOR if Trade.used() >= Trade.capacity() else SELLABLE_COLOR)
		tab_row.add_child(tab_button)
		tab_buttons.append(tab_button)
	var premium:= UI.make_label(L.t("camp.store.premium", { "premium": Market.premium_name(town.get("premium", "fine")) }), 15)
	premium.add_theme_color_override("font_color", SALE_COLOR)
	premium.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	premium.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	premium.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	premium.custom_minimum_size.x = 120
	head.add_child(premium)


	premium.modulate.a = 1.0 if merchant_here() and store_tab == "sell" else 0.0

	if store_tab == "buy" and merchant_here() and (Trade.local_good(town) != "" or not Run.cargo.is_empty()):
		premium.hide()
		var cargo:= _cargo_line()
		cargo.tooltip_text = cargo.text + "\n" + cargo.tooltip_text
		cargo.text = L.t("camp.trade.load_short", { "used": Trade.used(), "capacity": Trade.capacity() })
		cargo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cargo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cargo.custom_minimum_size.x = 120
		head.add_child(cargo)

	if not merchant_here() and Market.merchant_open():
		premium.text = L.t("endless.merchant.head")
		premium.add_theme_color_override("font_color", Endless.COLOR)
		premium.modulate.a = 1.0
	var store_gold:= Icons.number("gold", L.t("camp.purse"), "", "", 26, 24, GOLD_COLOR)
	store_gold.name = "StoreGold"
	store_gold.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Ledger.set_gold(store_gold)
	head.add_child(store_gold)



	store_gold.visible = true
	head.add_child(close)
	_squeeze_row(tab_row, tab_buttons)



	if store_info_box == null or not is_instance_valid(store_info_box):
		store_info_box = ScrollContainer.new()
		store_info_box.name = "StoreInfoBox"
		store_info_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		store_info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		store_info_box.custom_minimum_size.y = STORE_INFO_HEIGHT
		store_bottom.add_child(store_info_box)

	store_info_box.custom_minimum_size.y = STORE_INFO_SHORT if store_tab in ["tavern", "dojo", "smith"] else STORE_INFO_HEIGHT
	if store_info != null and is_instance_valid(store_info) and store_info.get_parent() == store_info_box:
		store_info_box.remove_child(store_info)
		store_info.queue_free()
	store_info = UI.make_label("", 13)
	UI.watch_bad(store_info)
	store_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	store_info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	store_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	store_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	store_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	store_info.add_theme_color_override("font_color", GOLD_COLOR)
	if store_tab == "buy":
		if town_place_ui():
			ShopView.fill(self)
			if ShopView.section == "arms":
				_room_guide("arms_room", "Shelf_*")
			else:
				_room_guide("goods_room", "Shop_sell")
				(func():
					for k in 3:
						await get_tree().process_frame
					if is_inside_tree():
						Guide.trade_in_shop(self)).call()
		else:
			_fill_store_buy(town)
	elif store_tab == "tavern":
		if town_place_ui():
			TavernView.fill(self)
		else:
			_fill_store_tavern()
	elif store_tab == "heal":
		if town_place_ui():
			TownRooms.fill_heal(self)
			_room_guide("heal_room", "Heal_*")
		else:
			_fill_store_heal()
	elif store_tab == "dojo":
		if town_place_ui():
			TownRooms.fill_dojo(self)
			_room_guide("dojo", "Dojo_0")
		else:
			_fill_store_dojo()
	elif store_tab == "smith":
		if town_place_ui():
			TownRooms.fill_smith(self)
			_room_guide("smith_room", "SmithMelt")
		else:
			SmithyView.fill(self)
	elif town_place_ui():
		ShopView.fill(self, true)
	else:
		_fill_store_sell()
	store_info_box.add_child(store_info)
	store_bottom.move_child(store_info_box, 0)
	if store_reroll_box == null or not is_instance_valid(store_reroll_box):
		store_reroll_box = HBoxContainer.new()
		store_reroll_box.name = "RerollBox"
		store_reroll_box.add_theme_constant_override("separation", 8)
		store_reroll_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		store_bottom.add_child(store_reroll_box)
	store_bottom.move_child(store_reroll_box, 1)
	_fill_reroll_box(store_reroll_box)
	_store_hint()
	if town_place_ui():
		_town_place_frame(tab_row, head)
	restore_scrolls(store_box, kept_scrolls)

	Guide.watch_common(self)



static func remember_scrolls(root: Node) -> Array:
	var values: Array = []
	if root == null or not is_instance_valid(root):
		return values
	for scroll in root.find_children("*", "ScrollContainer", true, false):
		values.append((scroll as ScrollContainer).scroll_vertical)
	return values



func restore_scrolls(root: Node, values: Array) -> void:
	if values.is_empty() or root == null or not is_instance_valid(root):
		return
	var scrolls: Array = root.find_children("*", "ScrollContainer", true, false)
	for i in mini(scrolls.size(), values.size()):
		(scrolls[i] as ScrollContainer).scroll_vertical = values[i]
	await get_tree().process_frame
	if not is_instance_valid(root):
		return
	scrolls = root.find_children("*", "ScrollContainer", true, false)
	for i in mini(scrolls.size(), values.size()):
		if is_instance_valid(scrolls[i]):
			(scrolls[i] as ScrollContainer).scroll_vertical = values[i]




var guide_marks:= {}

func guide_mark(screen: String) -> RefCounted:
	if not guide_marks.has(screen):
		guide_marks[screen] = RefCounted.new()
	return guide_marks[screen]


func new_guide_mark(screen: String) -> void:
	guide_marks[screen] = RefCounted.new()



# 新しい画面の町：場所の中の枠（タブ＝場所の名前、見出し・所持金・「町へ戻る」・下の説明は出さず、右下に「戻る」）
func town_place_ui() -> bool:
	return Admin.new_ui() and merchant_here()


func _town_place_frame(old_tabs: Control, old_head: Control) -> void:
	old_tabs.hide()
	old_head.hide()
	store_info.text = ""
	store_info.tooltip_text = ""
	if store_guide_slot != null and is_instance_valid(store_guide_slot):
		store_guide_slot.hide()
	store_bottom.visible = false
	if store_header != null and is_instance_valid(store_header):
		store_overlay.get_child(0).add_theme_constant_override("margin_top", 56)
	var row:= HBoxContainer.new()
	row.name = "PlaceTabs"
	var lead:= Control.new()
	lead.custom_minimum_size.x = 0
	row.add_child(lead)
	row.add_theme_constant_override("separation", 40)
	store_top.add_child(row)
	store_top.move_child(row, 0)
	row.custom_minimum_size.y = 52
	# 店は「武具屋」（武器・鎧）と「よろず屋」（仕込み・備品・道具など）に分ける
	var places: Array = [["tavern", "camp.store.tavern"], ["arms", "camp.street.arms"], ["goods", "camp.street.goods"], ["heal", "camp.store.heal"], ["dojo", "camp.store.dojo"], ["smith", "camp.store.smith"]]
	places = places.filter(func(one): return Market.town_has(String(one[0])))
	for place in places:
		var tab: String = place[0]
		var link:= OptionsScreen._link(L.t(String(place[1])), 26, OptionsScreen.INK, hover_sound)
		link.name = "Place_" + tab
		UI.use_title_font(link)
		var in_shop: bool = store_tab in ["buy", "sell"]
		OptionsScreen._mark(link, store_tab == tab or (in_shop and tab == ShopView.section))
		link.pressed.connect(func():
			Sfx.play("tab")
			if tab in ["arms", "goods"]:
				if ShopView.section != tab:
					ShopView.picked_key = ""
					ShopView.pages = [0, 0, 0]
				ShopView.section = tab
				store_tab = "buy" if store_tab not in ["buy", "sell"] else store_tab
			else:
				store_tab = tab
			_refresh_store())
		if tab == "smith" and Smithy.open_here() and Smithy.sets() > 0:
			var dot:= Control.new()
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.draw.connect(func(): dot.draw_circle(Vector2(0, 0), 7, Color(0.82, 0.18, 0.16)))
			link.add_child(dot)
			dot.position = Vector2(link.get_minimum_size().x + 4, 8)
		row.add_child(link)
	var spacer:= Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	# 品の入れ替え（行商人の手形・酒場の触れ書きなど）は、下の帯を隠すので、タブの右に出す
	var swap_box:= HBoxContainer.new()
	swap_box.name = "PlaceReroll"
	swap_box.add_theme_constant_override("separation", 8)
	swap_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fill_reroll_box(swap_box)
	if swap_box.get_child_count() > 0:
		swap_box.visible = true
		row.add_child(swap_box)
	else:
		swap_box.queue_free()
	# 場所のタブを木の枠で囲う（タブの並びの幅だけ）
	var tab_links: Array = row.get_children().filter(func(c): return c is Button)
	row.draw.connect(func():
		GameFrame.draw_board(row, Rect2(16, -6, spacer.position.x - 40, row.size.y + 12))
		GameFrame.draw_dividers(row, tab_links, 4.0, 4.0))
	row.resized.connect(row.queue_redraw)
	row.sort_children.connect(row.queue_redraw)
	# 店の中だけ：右上で 買う／売る を切り替え
	if store_tab in ["buy", "sell"] and false:
		for side in [["buy", "camp.store.buy"], ["sell", "camp.store.sell"]]:
			var to: String = side[0]
			var pick:= OptionsScreen._link(L.t(String(side[1])), 22, OptionsScreen.INK, hover_sound)
			pick.name = "Shop_" + to
			OptionsScreen._mark(pick, store_tab == to)
			pick.pressed.connect(func():
				Sfx.play("tab")
				store_tab = to
				_refresh_store())
			row.add_child(pick)
	var line:= Control.new()
	line.custom_minimum_size = Vector2(0, 4)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# タブは木の枠で囲ったので、下の金の線は引かない（すき間だけ）
	store_top.add_child(line)
	store_top.move_child(line, 1)
	# 右下「戻る」（金の線ではさむ）→ 通りへ
	for old_back in store_overlay.get_children():
		if old_back.has_meta("place_back"):
			store_overlay.remove_child(old_back)
			old_back.queue_free()
	var back_box:= Control.new()
	back_box.name = "PlaceBack"
	back_box.set_meta("place_back", true)
	back_box.z_index = 5
	store_overlay.add_child(back_box)
	var view:= get_viewport_rect().size
	back_box.position = Vector2(view.x - 300, view.y - 74)
	back_box.size = Vector2(260, 60)
	back_box.draw.connect(func():
		GameFrame.draw_board(back_box, Rect2(-14, -6, 288, 72)))
	var back:= OptionsScreen._link(L.t("ui.options.back"), 26, OptionsScreen.INK, hover_sound)
	back.name = "PlaceBackButton"
	UI.use_title_font(back)
	back.custom_minimum_size = Vector2(260, 56)
	back.alignment = HORIZONTAL_ALIGNMENT_CENTER
	back.pressed.connect(close_store)
	back_box.add_child(back)
	back.position = Vector2(0, 2)


func _store_hint() -> void:
	var hint:= store_hint_texts()
	store_info.text = hint[0]
	store_info.tooltip_text = hint[1]
	store_info.mouse_filter = Control.MOUSE_FILTER_PASS



func store_hint_texts() -> Array:
	match store_tab:
		"heal":
			return [L.t("camp.store.note.heal_short"),
				L.t("camp.store.note.heal", { "unit": Run.heal_unit() })]
		"dojo":
			return [L.t("camp.store.note.dojo_short"),
				L.t("camp.store.note.dojo", { "max": Lessons.MAX_PER_MERC })]
		"trade":
			return [L.t("camp.store.note.trade_short", { "capacity": Trade.capacity() }),
				L.t("camp.store.note.trade", { "spread": Trade.RATE_SPREAD, "capacity": Trade.capacity() })]
		"tavern":
			return [Settings.guide_t("camp.store.note.tavern_short", {}, guide_mark("store")),
				L.t("camp.store.note.tavern")]
		"buy":
			return [Settings.guide_t("camp.store.note.buy_short", {}, guide_mark("store")), L.t("camp.store.note.buy")]
		"smith":
			return [L.t("camp.store.note.smith_short"), L.t("camp.store.note.smith", { "r0": Smithy.REFORGE_PRICES[Grades.COMMON], "r1": Smithy.REFORGE_PRICES[Grades.GOOD], "r2": Smithy.REFORGE_PRICES[Grades.FINE], "r3": Smithy.REFORGE_PRICES[Grades.RARE], "percent": Smithy.COMBINE_PERCENT, "min": Smithy.COMBINE_MIN })]

	if not merchant_here():
		return [L.t("sell458.hint.merchant"), L.t("sell458.hint.merchant")]
	return [L.t("camp.store.note.sell_short"), L.t("camp.store.note.sell")]



func _fill_store_buy(town: Dictionary) -> void:
	if Vows.active("no_buy"):
		store_box.add_child(_make_heading(L.t("camp.store.poverty")))
	if town.get("markup", 0) > 0:
		var grudge:= _make_heading(L.t("camp.store.grudge", { "up": town["markup"], "down": town["markup"] }))
		grudge.add_theme_color_override("font_color", COST_COLOR)
		store_box.add_child(grudge)

	if Market.pilfer_origin():
		var lift_line:= _make_heading(pilfer_line())
		lift_line.name = "PilferLine"
		lift_line.add_theme_color_override("font_color", PILFER_COLOR)
		lift_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lift_line.custom_minimum_size.x = 200
		lift_line.mouse_filter = Control.MOUSE_FILTER_PASS
		lift_line.tooltip_text = Origins.origin_rule(Run.origin)
		store_box.add_child(lift_line)

	if not merchant_here() and (Trade.local_good(town) != "" or not Run.cargo.is_empty()):
		store_box.add_child(_cargo_line())
	var columns:= HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 10)
	store_box.add_child(columns)
	for kind in Market.KINDS:
		var titles:= { Market.GEAR: L.t("camp.store.col.gear"), Market.FITTING: L.t("camp.store.col.fitting"), Market.SUPPLY: L.t("camp.store.col.supply") }

		var box:= _make_gear_column(columns, titles[kind], { Market.GEAR: 1.38, Market.FITTING: 1.0, Market.SUPPLY: 0.82 }[kind])
		if kind == Market.GEAR:
			grade_guide_target = box
		var goods:= Market.shelf(kind)
		for i in goods.size():
			var id: String = goods[i]
			if id == "":
				if i < Market.STOCK[kind]:
					box.add_child(_make_heading(L.t("camp.store.sold_out_head")))
				continue
			var row:= HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			box.add_child(row)
			match kind:
				Market.GEAR:

					row.add_child(Icons.chip(Equipment.slot_icon(id), Equipment.slot_name(Equipment.ITEMS[id]["slot"]), "", 20))
					row.add_child(Grades.item_chip(id, 30))
				Market.FITTING:
					row.add_child(Fittings.chip(id, 24))
					row.add_child(Fittings.fit_row(id, 14))
				Market.SUPPLY:
					row.add_child(Supplies.chip(id, 26))
			var price: int = Market.buy_price(kind, i)
			var base: int = Run.uncredited(Market.buy_price.bind(kind, i))
			var sale: bool = Market.on_sale(town, kind, i)


			var grade_color: Color = Grades.color(Market.grade_of(kind, id))
			var lines: Array = [[Market.name_of(kind, id), grade_color]]
			var best_label: Label = null
			if kind == Market.GEAR:
				lines.append([Equipment.short_effect(id).replace("　", " "), grade_color.lerp(SUB_COLOR, 0.35)])

				var best:= gear_best_line(id)
				if best != "":
					best_label = _shop_label(best, SHOP_SUB_FONT, UPGRADE_COLOR)
					best_label.name = "BestFor_%d" % i
					best_label.size_flags_horizontal = Control.SIZE_SHRINK_END
					best_label.clip_text = false
					best_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING

			var buy_button:= _shop_card(lines, price, base, Market.list_price(kind, id) if sale else 0, Run.can_afford(price) and not Vows.active("no_buy"),
				(_ask_buy_gear.bind(i) if kind == Market.GEAR else _buy_in_store.bind(kind, i)), 0, best_label)
			buy_button.name = "Buy_%s_%d" % [kind, i]
			_tint_credit(buy_button, price, base)

			var nobody: bool = kind == Market.GEAR and Equipment.wield_line(id) != "" and not Equipment.party_can_wear(id)
			if nobody:
				row.modulate.a = 0.55
			if sale:

				for state in ["normal", "hover", "pressed"]:
					buy_button.add_theme_stylebox_override(state, _glow_style(SALE_COLOR, state == "hover"))
			buy_button.mouse_entered.connect(func():
				store_info.text = L.t("camp.store.info", { "grade": Grades.grade_name(Market.grade_of(kind, id)), "name": Market.name_of(kind, id), "text": Market.text_of(kind, id) }) + ("\n" \
		+L.t("item.wield.party_none") if nobody else "")
				Guide.short_of_gold(self, price, "town"))
			buy_button.mouse_exited.connect(_store_hint)
			row.add_child(buy_button)

			if kind == Market.GEAR:
				buy_button.tooltip_text = "\n".join(gear_compare_lines(id))

			if Market.can_pilfer(kind, i):
				var lift:= _make_action(L.t("camp.store.pilfer"), _pilfer_in_store.bind(kind, i), true)
				lift.name = "Pilfer_%s_%d" % [kind, i]
				lift.add_theme_font_size_override("font_size", UI.fs(13))
				lift.add_theme_color_override("font_color", PILFER_COLOR)
				lift.size_flags_horizontal = Control.SIZE_SHRINK_END
				lift.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				lift.tooltip_text = L.t("camp.store.pilfer_tip_wanted" if Market.pilfer_wanted_next() else "camp.store.pilfer_tip", { "towns": Market.WANTED_TOWNS })
				row.add_child(lift)

		if kind == Market.SUPPLY and Omens.has_junk(town):
			_add_junk_row(box, town)

		if kind == Market.SUPPLY and Trade.local_good(town) != "":
			_add_trade_buy_row(box, town)


	if not Consumables.town_stock(town).is_empty() or not Pouch.town_shelf(town).is_empty():
		var item_box:= _make_gear_column(columns, L.t("camp.store.col.consumable"), 0.8)
		item_box.get_parent().get_parent().name = "ItemShelf"
		for item_id in Consumables.ITEMS:
			if Consumables.town_stock(town).has(item_id):
				item_box.add_child(_make_item_buy_row(item_id))
		for pouch_index in Pouch.town_shelf(town).size():
			item_box.add_child(_make_pouch_buy_row(town, pouch_index))


	store_box.add_child(_party_gear_strip())

	Guide.notice(self, "grades", {}, grade_guide_target)




const SHOP_NAME_FONT:= 16
const SHOP_SUB_FONT:= 14

const DEBT_PRICE_COLOR:= Color(1.0, 0.3, 0.25)



func _shop_label(text: String, font_size: int, color: Color) -> Label:
	var label:= Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.custom_minimum_size.x = 10
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label



func _price_tag(price: int, base: int, was: int) -> HBoxContainer:
	var tag:= HBoxContainer.new()
	tag.name = "Price"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_theme_constant_override("separation", 2)
	tag.size_flags_horizontal = Control.SIZE_SHRINK_END
	var coin:= TextureRect.new()
	coin.texture = Icons.texture("gold")
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.custom_minimum_size = Vector2(16, 16)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(coin)
	var number:= _shop_label(str(price), SHOP_NAME_FONT, DEBT_PRICE_COLOR if Run.borrows(price) or price > base else GOLD_COLOR)
	number.name = "PriceNumber"
	number.size_flags_horizontal = Control.SIZE_SHRINK_END
	number.clip_text = false
	number.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	tag.add_child(number)
	if was > price:
		var old:= _shop_label(L.t("camp.store.was", { "price": was }), SHOP_SUB_FONT, SALE_COLOR)
		old.name = "PriceWas"
		old.size_flags_horizontal = Control.SIZE_SHRINK_END
		old.clip_text = false
		old.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		tag.add_child(old)
	return tag




func _shop_card(lines: Array, price: int, base: int, was: int, enabled: bool, on_press: Callable, price_line: int = 0, tail: Control = null, own_touch: bool = false) -> Button:

	var state:= {}

	var button:= _make_action("", on_press if own_touch else func(): _shop_press(state.get("button"), on_press), enabled)
	state["button"] = button
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.custom_minimum_size.x = 90
	var inside:= VBoxContainer.new()
	inside.name = "Inside"
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_theme_constant_override("separation", 0)
	button.add_child(inside)
	inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inside.offset_left = 8
	inside.offset_right = -6
	inside.offset_top = 2
	inside.offset_bottom = -2
	for n in lines.size():
		var row:= HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 6)
		inside.add_child(row)
		var label:= _shop_label(str(lines[n][0]), SHOP_NAME_FONT if n == 0 else SHOP_SUB_FONT, lines[n][1])
		label.name = "Line%d" % n
		row.add_child(label)
		if n == price_line and price_line >= 0:
			row.add_child(_price_tag(price, base, was))
		if tail != null and n == lines.size() - 1:
			row.add_child(tail)
	if not enabled:
		inside.modulate.a = 0.55
	var fit:= func():
		if is_instance_valid(button) and is_instance_valid(inside):
			button.custom_minimum_size.y = inside.get_combined_minimum_size().y + 4
	inside.minimum_size_changed.connect(fit)
	fit.call()
	return button



var shop_armed: Button = null



func _shop_press(button: Button, on_press: Callable) -> void:
	if not Settings.touch_mode() or button == null:
		on_press.call()
		return
	if is_instance_valid(shop_armed) and shop_armed == button:
		_shop_unarm()
		on_press.call()
		return
	_shop_unarm()
	shop_armed = button
	var mark:= ReferenceRect.new()
	mark.name = "ArmedMark"
	mark.editor_only = false
	mark.border_color = GOLD_COLOR
	mark.border_width = 3.0
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(mark)
	mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	button.mouse_entered.emit()
	if store_info != null and is_instance_valid(store_info):
		store_info.text += "\n" \
		+L.t("camp.store.tap_again")



func _shop_unarm() -> void:
	if is_instance_valid(shop_armed):
		var mark:= shop_armed.get_node_or_null("ArmedMark")
		if mark != null:
			mark.queue_free()
	shop_armed = null





const PARTY_GEAR_PER_ROW:= 6


func _party_gear_strip() -> Control:
	var strip:= VBoxContainer.new()
	strip.name = "PartyGear"
	strip.add_theme_constant_override("separation", 2)
	strip.add_child(_make_heading(L.t("camp.buy.party_col")))
	var mercs: Array = Battle.party.filter(func(merc): return not merc.escort)
	var grid:= GridContainer.new()
	grid.name = "PartyGearGrid"
	grid.columns = clampi(mercs.size(), 1, PARTY_GEAR_PER_ROW)
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	strip.add_child(grid)
	for merc: Merc in mercs:
		var cell:= PanelContainer.new()
		cell.name = "PartyGear_%d" % Battle.party.find(merc)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var style:= StyleBoxFlat.new()
		style.bg_color = UI.PANEL_COLOR
		style.border_color = Color(0.35, 0.37, 0.45)
		style.set_border_width_all(1)
		style.set_corner_radius_all(6)
		style.set_content_margin_all(4)
		cell.add_theme_stylebox_override("panel", style)
		grid.add_child(cell)
		var inside:= VBoxContainer.new()
		inside.add_theme_constant_override("separation", 1)
		cell.add_child(inside)
		var who:= UI.make_label(L.t("camp.buy.party_who", { "name": merc.called(), "line": MercTypes.line_name(merc.line()) }), 14)

		who.add_theme_font_size_override("font_size", SHOP_NAME_FONT)
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		who.custom_minimum_size.x = 10
		who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		who.clip_text = true
		who.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		who.tooltip_text = who.text
		who.mouse_filter = Control.MOUSE_FILTER_PASS
		inside.add_child(who)
		inside.add_child(_party_gear_line(merc.weapon, gear_key(merc.weapon), "slot_weapon", Equipment.slot_name(Equipment.WEAPON)))
		inside.add_child(_party_gear_line(merc.armor_item, "armor", "slot_armor", Equipment.slot_name(Equipment.ARMOR)))
	return strip



func _party_gear_line(id: String, key: String, slot_icon: String, slot_name: String) -> Control:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	var icon: Control = Grades.item_chip(id, 20) if id != "" else Icons.chip(slot_icon, slot_name, L.t("camp.buy.none"), 20)
	if id == "":
		icon.modulate.a = 0.4
	row.add_child(icon)
	var text:= UI.make_label(gear_value_text(id, key), 14)
	text.add_theme_font_size_override("font_size", SHOP_NAME_FONT)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text.custom_minimum_size.x = 10
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.clip_text = true
	text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.mouse_filter = Control.MOUSE_FILTER_PASS
	if id == "":
		text.add_theme_color_override("font_color", SUB_COLOR)
	else:
		Grades.paint(text, Grades.of_item(id))
	row.add_child(text)
	if id != "":
		var info: String = L.t("camp.store.info", { "grade": Grades.grade_name(Grades.of_item(id)), "name": Equipment.item_name(id), "text": Market.text_of(Market.GEAR, id) })
		row.tooltip_text = info
		text.tooltip_text = info
		row.mouse_entered.connect(func():
			if store_info != null and is_instance_valid(store_info):
				store_info.text = info)
		row.mouse_exited.connect(_store_hint)
	return row



const UPGRADE_COLOR:= Color(0.55, 0.9, 0.55)



static func gear_key(id: String) -> String:
	if id == "" or not Equipment.ITEMS.has(id):
		return "damage"
	if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR:
		return "armor"
	return "block" if Equipment.ITEMS[id].has("block") else "damage"



static func gear_value_text(id: String, key: String) -> String:
	if id == "":
		return L.t("camp.buy.none")
	return L.t("camp.buy.value_%s" % key, { "name": Equipment.item_name(id), "n": Equipment.stat(id, key) })



static func gain_text(gain: int) -> String:
	return ("＋%d" % gain) if gain > 0 else ("±0" if gain == 0 else "−%d" % -gain)



static func gear_gain(merc: Merc, id: String) -> int:
	var key:= gear_key(id)
	var old:= merc.slot_item(Equipment.ITEMS[id]["slot"])
	return Equipment.stat(id, key) - (Equipment.stat(old, key) if old != "" else 0)



static func gear_compare_lines(id: String) -> PackedStringArray:
	var lines: PackedStringArray = []
	var key:= gear_key(id)
	for merc: Merc in Battle.party:
		if merc.is_dead() or merc.escort or not merc.can_equip(id):
			continue
		var old:= merc.slot_item(Equipment.ITEMS[id]["slot"])
		lines.append(L.t("camp.buy.compare", { "name": merc.called(), "line": MercTypes.line_name(merc.line()), "old": gear_value_text(old, key),
			"new": L.t("camp.buy.short_%s" % key, { "n": Equipment.stat(id, key) }), "diff": gain_text(gear_gain(merc, id)) }))
	if lines.is_empty():
		lines.append(L.t("camp.buy.nobody"))
	return lines



static func gear_best_line(id: String) -> String:
	var best: Merc = null
	var best_gain:= 0
	for merc: Merc in Battle.party:
		if merc.is_dead() or merc.escort or not merc.can_equip(id):
			continue
		var gain:= gear_gain(merc, id)
		if gain > best_gain:
			best = merc
			best_gain = gain

	return "" if best == null else L.t("camp.buy.best", { "name": MercTypes.shown_name(best.display_name) if best.notable == "" else best.called(), "n": best_gain })




func _ask_buy_gear(index: int) -> void:
	var id: String = Market.shelf(Market.GEAR)[index] if index < Market.shelf(Market.GEAR).size() else ""
	if id == "":
		return
	var lines: Array = [L.t("camp.buy.ask_price", { "name": Equipment.item_name(id), "price": Market.buy_price(Market.GEAR, index) })]
	ask_confirm(L.t("camp.buy.ask_title"), lines, L.t("camp.buy.to_stash"), func():
		_buy_in_store(Market.GEAR, index), L.t("camp.buy.cancel"))

	var box:= _confirm_box()
	if box == null:
		return
	var key:= gear_key(id)
	var list:= VBoxContainer.new()
	list.name = "WearList"
	list.add_theme_constant_override("separation", 6)
	box.add_child(list)
	box.move_child(list, box.get_child_count() - 2)
	for merc: Merc in Battle.party:
		if merc.is_dead() or merc.escort:
			continue
		var old:= merc.slot_item(Equipment.ITEMS[id]["slot"])
		var ok:= merc.can_equip(id)
		var text:= ""
		if ok:
			text = L.t("camp.buy.wear_on", { "name": merc.called(), "line": MercTypes.line_name(merc.line()), "old": gear_value_text(old, key), "diff": gain_text(gear_gain(merc, id)) })
		else:
			var locked: bool = merc.gear_locked(Equipment.ITEMS[id]["slot"]) or Vows.active("no_gear")
			text = L.t("camp.buy.wear_no", { "name": merc.called(), "why": L.t("camp.buy.locked") if locked else Equipment.wear_block_text(id) })
		var pick:= UI.make_button(text, hover_sound)
		pick.name = "WearOn_%d" % Battle.party.find(merc)
		pick.add_theme_font_size_override("font_size", UI.fs(16))
		pick.alignment = HORIZONTAL_ALIGNMENT_LEFT
		pick.custom_minimum_size = Vector2(620, 38)
		pick.clip_text = true
		pick.disabled = not ok
		pick.pressed.connect(func():
			close_confirm()
			buy_gear_for(index, merc))
		list.add_child(pick)



func _confirm_box() -> VBoxContainer:
	if confirm_overlay == null or not is_instance_valid(confirm_overlay):
		return null
	for node in confirm_overlay.find_children("*", "VBoxContainer", true, false):
		return node
	return null




func buy_gear_for(index: int, merc: Merc) -> String:
	var id: String = Market.shelf(Market.GEAR)[index] if index < Market.shelf(Market.GEAR).size() else ""
	if id == "" or not merc.can_equip(id):
		Sfx.play("deny")
		return ""
	var stash_before: Array = Run.stash.duplicate()
	if not Market.buy(Market.GEAR, index):
		Sfx.play("deny")
		_refresh_store()
		return ""
	var slot: String = Equipment.ITEMS[id]["slot"]
	var previous:= merc.slot_item(slot)
	equip_from_stash(merc, Run.stash.rfind(id))
	_refresh_store()
	var skill_notes:= Equipment.new_skill_notes(stash_before)
	if not skill_notes.is_empty() and store_info != null and is_instance_valid(store_info):
		store_info.text = L.t("camp.store.bought") + L.t("camp.store.bought_sep").join(skill_notes)
	var at:= Run.stash.rfind(previous) if previous != "" else -1
	if at < 0 or Equipment.bound(previous):
		return previous
	var price:= Repair.stash_sell_price(at)
	ask_confirm(L.t("camp.buy.old_title", { "name": merc.called() }), [L.t("camp.buy.old_line", { "old": Equipment.item_name(previous), "new": Equipment.item_name(id) })],
		L.t("camp.buy.old_sell", { "price": price }), func():
			var where:= Run.stash.rfind(previous)
			if where >= 0:
				sell(where)
			_refresh_store(), L.t("camp.buy.old_keep"))
	return previous



var grade_guide_target: Control



func _make_item_buy_row(id: String) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.add_child(Consumables.chip(id, 30))
	var left: int = int(Consumables.town_stock(Market.town()).get(id, 0))
	var price:= Consumables.buy_price(id)
	var base: int = Run.uncredited(Consumables.buy_price.bind(id))
	var block:= Consumables.buy_block(id)

	var lines: Array = [[Consumables.item_name(id), Consumables.COLOR], [L.t("camp.store.left", { "left": left }) if left > 0 else L.t("camp.store.sold_out"), SUB_COLOR]]
	var buy_button:= _shop_card(lines, price, base, 0, block == "", func():
		if not Consumables.buy(id):
			Sfx.play("deny")
		_refresh_store()
		_refresh(), 1 if left > 0 else -1)
	buy_button.name = "BuyItem_%s" % id
	_tint_credit(buy_button, price, base)
	buy_button.mouse_entered.connect(func():
		store_info.text = L.t("camp.store.consumable_info", { "name": Consumables.item_name(id), "text": Consumables.text(id), "use": Consumables.use_line(id), "why": L.t("camp.store.cant_buy") + block if block != "" else "" })
		Guide.short_of_gold(self, price, "town"))
	buy_button.mouse_exited.connect(_store_hint)
	row.add_child(buy_button)
	return row



func _on_pouch_pressed(index: int) -> void:
	Pouch.ask_drop(self, index, func():
		if store_info != null and is_instance_valid(store_info) and store_info.is_visible_in_tree():
			_refresh_store()
		_refresh())



func _make_pouch_buy_row(town: Dictionary, index: int) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var id: String = Pouch.town_shelf(town)[index]
	row.add_child(Pouch.chip(id, 30))
	var price:= Pouch.buy_price(id)
	var base: int = Run.uncredited(Pouch.buy_price.bind(id))
	var block:= Pouch.buy_block(town, index)

	var buy_button:= _shop_card([[Pouch.item_name(id), Pouch.color(id)], [L.t("camp.store.pouch_tag"), SUB_COLOR]], price, base, 0, block == "", func():
		if not Pouch.buy(town, index):
			Sfx.play("deny")
		_refresh_store()
		_refresh())
	buy_button.name = "BuyPouch_%d" % index
	_tint_credit(buy_button, price, base)
	buy_button.mouse_entered.connect(func():
		store_info.text = L.t("pouch.store.info", { "name": Pouch.item_name(id), "text": Pouch.text(id), "why": L.t("camp.store.cant_buy") + block if block != "" else "" })
		Guide.short_of_gold(self, price, "town"))
	buy_button.mouse_exited.connect(_store_hint)
	row.add_child(buy_button)
	return row



func _add_junk_row(box: Control, town: Dictionary) -> void:
	var row:= HBoxContainer.new()
	row.name = "JunkRow"
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var holder:= Control.new()
	holder.custom_minimum_size = Vector2(30, 30)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var glow:= Omens.glow_panel()
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(glow)
	var junk_chip:= Icons.chip(Omens.JUNK_ICON, L.t("camp.store.junk", { "name": Omens.junk_name(town) }), Omens.stir(), 30)
	holder.add_child(junk_chip)
	row.add_child(holder)
	var price: int = Market.junk_price(town)
	var base: int = Run.uncredited(Market.junk_price.bind(town))

	var buy_button:= _shop_card([[Omens.junk_name(town), Omens.COLOR]], price, base, 0, Run.can_afford(price) and not Vows.active("no_buy"), _buy_junk)
	buy_button.name = "BuyJunk"
	_tint_credit(buy_button, price, base)
	buy_button.mouse_entered.connect(func():
		store_info.text = L.t("camp.store.junk_info", { "name": Omens.junk_name(town), "stir": Omens.stir() })
		Guide.short_of_gold(self, price, "town"))
	buy_button.mouse_exited.connect(_store_hint)
	row.add_child(buy_button)


func _buy_junk() -> void:
	var line:= Market.buy_junk()
	if line == "":
		Sfx.play("deny")
	_refresh_store()
	if line != "":
		store_info.text = L.t("camp.store.bought") + line
	_refresh()



const PILFER_COLOR:= Color(0.78, 0.62, 0.95)



func pilfer_line() -> String:
	if Market.pilfer_tier() <= 0:
		return L.t("camp.store.pilfer_line_none")
	var left: int = Market.PILFER_PER_TOWN - Market.pilfered()
	if left <= 0:
		return L.t("camp.store.pilfer_line_done")
	return L.t("camp.store.pilfer_line_wanted" if Market.pilfer_wanted_next() else "camp.store.pilfer_line",
		{ "tier": Market.pilfer_tier(), "grade": Grades.grade_name(Market.pilfer_cap()), "towns": Market.WANTED_TOWNS })



func _pilfer_in_store(kind: String, index: int) -> void:
	var goods:= Market.shelf(kind)
	if index < 0 or index >= goods.size() or goods[index] == "":
		return
	if Market.pilfer_wanted_next():
		ask_confirm(L.t("camp.pilfer.confirm_title"), [L.t("camp.pilfer.confirm_item", { "name": Market.name_of(kind, goods[index]) }), L.t("camp.pilfer.confirm_line", { "towns": Market.WANTED_TOWNS })],
			L.t("camp.pilfer.confirm_yes"), _do_pilfer.bind(kind, index), L.t("camp.pilfer.confirm_no"))
		return
	_do_pilfer(kind, index)


func _do_pilfer(kind: String, index: int) -> void:
	var goods:= Market.shelf(kind)
	if index < 0 or index >= goods.size() or goods[index] == "":
		return
	var item_name:= Market.name_of(kind, goods[index])
	var stash_before: Array = Run.stash.duplicate()
	if not Market.pilfer(kind, index):
		Sfx.play("deny")
		return
	_refresh_store()
	MoreFx.on_screen(self, "pilfer")
	var text:= L.t("camp.store.pilfered", { "name": item_name })
	if Run.wanted_towns > 0 and Market.pilfered() >= 2:
		text += L.t("camp.store.pilfered_wanted", { "towns": Run.wanted_towns })
	var skill_notes:= Equipment.new_skill_notes(stash_before)
	if not skill_notes.is_empty():
		text += L.t("camp.store.bought_sep") + L.t("camp.store.bought_sep").join(skill_notes)
	store_info.text = text
	_refresh()



func _buy_in_store(kind: String, index: int) -> void:
	var stash_before: Array = Run.stash.duplicate()
	if not Market.buy(kind, index):
		Sfx.play("deny")
	_refresh_store()
	var skill_notes:= Equipment.new_skill_notes(stash_before)
	if not skill_notes.is_empty():
		store_info.text = L.t("camp.store.bought") + L.t("camp.store.bought_sep").join(skill_notes)



func _fill_store_heal() -> void:
	var list:= VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	store_box.add_child(list)
	list.add_child(_make_heading(L.t("camp.heal.head", { "unit": Run.heal_unit() })))

	var vowed: bool = Vows.active("no_heal")
	if vowed:
		list.add_child(_make_heading(L.t("camp.heal.oath")))
	for merc: Merc in Battle.party:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		list.add_child(row)
		var who:= UI.make_label(L.t("camp.heal.who", { "called": merc.called(), "job": merc.job_name }), 18)
		who.custom_minimum_size.x = 340
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

		UI.fit_text(who, 18, 14)
		who.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		row.add_child(who)
		var hp:= Icons.number("hp", "HP", "%d / %d" % [merc.hp, merc.max_hp], "", 20, 18)
		hp.custom_minimum_size.x = 140
		row.add_child(hp)
		var price: int = Run.heal_price(merc)
		var text:= L.t("camp.heal.undead") if merc.undead else (L.t("camp.heal.unhurt") if price <= 0 else L.t("camp.heal.to_full", { "price": price }))
		var button:= _make_action(text, func():
			Run.heal_in_town([merc])
			Sfx.play("heal")
			_refresh_store(), price > 0 and Run.can_afford(price) and not vowed)
		button.name = "Heal_%d" % Battle.party.find(merc)
		button.custom_minimum_size.x = 260
		_set_coin(button, "gold")

		if price <= 0:
			_settle_button(button, L.t("camp.heal.unhurt_done") if not merc.undead else L.t("camp.heal.undead"))
		row.add_child(button)
		if price > 0 and not Run.can_afford(price):
			row.add_child(UI.make_label(L.t("camp.heal.poor"), 15))
	var all_price: int = Run.heal_all_price(Battle.party)
	var all_button:= _make_action(L.t("camp.heal.all", { "price": all_price }) if all_price > 0 else L.t("camp.heal.all_unhurt"), func():
		Run.heal_in_town(Battle.party)
		Sfx.play("heal")
		_refresh_store(), all_price > 0 and Run.can_afford(all_price) and not vowed)
	all_button.name = "HealAll"
	all_button.custom_minimum_size = Vector2(300, 44)
	all_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_set_coin(all_button, "gold")
	if all_price <= 0:
		_settle_button(all_button, L.t("camp.heal.all_unhurt_done"))
	list.add_child(all_button)

	var bonded: Array = Battle.party.filter(func(merc): return merc.bonds > 0)
	if not bonded.is_empty():
		list.add_child(_make_heading(L.t("camp.bond.head", { "n": Run.BOND_PRICE })))
		for merc: Merc in bonded:
			var bond_button:= _make_action(L.t("camp.bond.pay", { "called": merc.called(), "count": merc.bonds, "n": Run.BOND_PRICE }), func():
				if merc.bonds > 0 and Run.can_afford(Run.BOND_PRICE):
					Run.spend("loan", Run.BOND_PRICE)
					merc.bonds -= 1
					merc.refresh_cards()
					Sfx.play("buy")
					_refresh_store(), Run.can_afford(Run.BOND_PRICE))
			bond_button.name = "PayBond_%d" % Battle.party.find(merc)
			bond_button.custom_minimum_size = Vector2(420, 40)
			bond_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			_set_coin(bond_button, "gold")
			if bond_button is Button:
				UI.fit_button(bond_button, 16, 12)
			list.add_child(bond_button)



func _settle_button(button: Button, text: String) -> void:
	button.text = text
	button.icon = null
	button.flat = true
	button.disabled = true
	button.focus_mode = Control.FOCUS_NONE
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_color_override("font_disabled_color", Color(0.72, 0.85, 0.72, 0.9))





var dojo_overlay: ColorRect
var dojo_pick:= -1
var dojo_merc: Merc



func _fill_store_dojo() -> void:
	var state:= Lessons.here()
	var left:= Lessons.uses_left(state)
	var head:= UI.make_label(L.t("camp.dojo.head", { "left": left, "max": Lessons.MAX_PER_MERC, "rare": Lessons.RARE_TIER }), 17)
	head.name = "DojoHead"
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_theme_color_override("font_color", GOLD_COLOR if left > 0 else SUB_COLOR)


	var change_row:= CenterContainer.new()
	change_row.name = "DojoHeadRow"
	store_box.add_child(change_row)
	var change_left:= Lessons.changes_left(state)
	var change_button:= _make_action(L.t("camp.change.button") if change_left > 0 else L.t("camp.change.button_done"), open_job_change.bind(null), change_left > 0)
	change_button.name = "DojoChangeButton"
	change_button.custom_minimum_size = Vector2(340, 48)
	change_button.add_theme_font_size_override("font_size", UI.fs(20))
	if change_left > 0:
		change_button.add_theme_color_override("font_color", GOLD_COLOR)
		change_button.add_theme_color_override("font_hover_color", GOLD_COLOR.lightened(0.2))

		for look_state in ["normal", "hover", "pressed"]:
			var look:= StyleBoxFlat.new()
			look.bg_color = Color(0.22, 0.17, 0.08, 0.95) if look_state == "normal" else Color(0.32, 0.25, 0.1, 0.98)
			look.border_color = GOLD_COLOR
			look.set_border_width_all(2)
			look.set_corner_radius_all(8)
			change_button.add_theme_stylebox_override(look_state, look)
	change_button.tooltip_text = L.t("camp.change.button_tip", { "path": Lessons.CHANGE_PATH_PRICE, "n": Lessons.CHANGE_PER_TOWN })
	change_row.add_child(change_button)
	store_box.add_child(head)
	var row:= HBoxContainer.new()
	row.name = "DojoRow"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 22)
	store_box.add_child(row)
	var cards: Array = state.get("cards", [])
	for i in cards.size():
		row.add_child(_make_dojo_panel(cards[i], i, left))

	Guide.notice(self, "dojo", {}, change_button)


const DOJO_CARD_RATIO:= 1.08

func _make_dojo_panel(id: String, index: int, left: int) -> Control:
	var panel:= PanelContainer.new()
	panel.name = "Dojo_%d" % index
	panel.custom_minimum_size.x = 266
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	var column:= VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	if id == "":
		var gone:= UI.make_label(L.t("camp.dojo.taught"), 18)
		gone.custom_minimum_size = Vector2(246, 400)
		gone.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		gone.add_theme_color_override("font_color", SUB_COLOR)
		column.add_child(gone)
		return panel
	style.border_color = Grades.color(Lessons.grade_of(id))
	style.set_border_width_all(2)
	var grade:= UI.make_label(L.t("camp.dojo.grade", { "grade": Grades.grade_name(Lessons.grade_of(id)) }), 16)
	grade.custom_minimum_size.x = 246
	Grades.paint(grade, Lessons.grade_of(id))
	column.add_child(grade)
	var data:= Lessons.card(id)

	var face:= CardView.make_small(data, 1, DOJO_CARD_RATIO)
	face.name = "DojoCard"

	(face.get_child(0).get_meta("detail") as Dictionary)["now_tier"] = 0
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.mouse_filter = Control.MOUSE_FILTER_STOP
	face.mouse_entered.connect(func():
		store_info.text = L.t("camp.dojo.info", { "grade": Grades.grade_name(Lessons.grade_of(id)), "card": data.shown_name(), "text": data.describe_for_tier(1).replace("\n", L.t("camp.sep")) }))
	face.mouse_exited.connect(_store_hint)
	column.add_child(face)
	var button:= _make_action(L.t("camp.dojo.learn"), open_dojo.bind(index), left > 0)
	button.name = "Learn"
	button.custom_minimum_size = Vector2(246, 40)
	button.add_theme_font_size_override("font_size", UI.fs(16))
	if left <= 0:
		button.text = L.t("camp.dojo.no_more")
		button.add_theme_font_size_override("font_size", UI.fs(13))
	column.add_child(button)
	return panel



func open_dojo(index: int) -> void:
	var state:= Lessons.here()
	var cards: Array = state.get("cards", [])
	if index < 0 or index >= cards.size() or cards[index] == "" or Lessons.uses_left(state) <= 0:
		return
	if dojo_pick != index:
		dojo_merc = null
	dojo_pick = index
	var id: String = cards[index]

	if dojo_merc == null or dojo_merc not in Battle.party:
		dojo_merc = null
		for merc in Battle.party:
			if Lessons.learn_block(merc, id) == "":
				dojo_merc = merc
				break
	close_dojo(false)
	Sfx.play("open")
	dojo_overlay = ColorRect.new()
	dojo_overlay.name = "DojoPopup"
	dojo_overlay.color = Color(0, 0, 0, 0.75)
	dojo_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	dojo_overlay.z_index = 55
	UI.mark_modal(dojo_overlay)
	add_child(dojo_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dojo_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Grades.color(Lessons.grade_of(id))
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var outer:= HBoxContainer.new()
	outer.add_theme_constant_override("separation", 20)
	panel.add_child(outer)

	var tier: int = dojo_merc.tier if dojo_merc != null else 1
	var shown:= CardView.make_small(Lessons.card(id), tier, 1.1)
	if dojo_merc == null:
		(shown.get_child(0).get_meta("detail") as Dictionary)["now_tier"] = 0
	shown.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	outer.add_child(shown)
	var box:= VBoxContainer.new()
	box.custom_minimum_size.x = DOJO_BOX_WIDTH
	box.add_theme_constant_override("separation", 10)
	outer.add_child(box)
	var title:= UI.make_title(L.t("camp.dojo.title", { "card": Lessons.card_name(id), "grade": Grades.grade_name(Lessons.grade_of(id)) }), 24)
	Grades.paint(title, Lessons.grade_of(id))
	box.add_child(title)
	box.add_child(_make_heading(L.t("camp.dojo.step1")))

	var mercs:= HBoxContainer.new()
	mercs.name = "DojoMercs"
	mercs.add_theme_constant_override("separation", DOJO_CARD_GAP)
	box.add_child(mercs)
	for merc in Battle.party:
		mercs.add_child(_make_dojo_merc(merc, id, index))
	box.add_child(_make_heading(L.t("camp.dojo.step2")))
	var pays:= GridContainer.new()
	pays.name = "DojoPays"
	pays.columns = 2
	pays.add_theme_constant_override("h_separation", 8)
	pays.add_theme_constant_override("v_separation", 6)
	box.add_child(pays)
	for kind in Lessons.PAY_KINDS:
		var why:= Lessons.pay_block(kind, dojo_merc, id)
		var text:= Lessons.pay_text(kind, id) + (L.t("camp.dojo.pay_why", { "why": why }) if why != "" else "")
		if kind == Lessons.PAY_MERIT and dojo_merc != null and why == "":
			text += L.t("camp.dojo.merit_now", { "n": dojo_merc.merit })
		var pay:= _make_action(text, learn_in_dojo.bind(index, kind), why == "" and dojo_merc != null)
		pay.name = "DojoPay_%s" % kind
		pay.custom_minimum_size = Vector2(316, 40)
		pay.clip_text = true
		pay.tooltip_text = text
		if kind == Lessons.PAY_GOLD:
			_set_coin(pay, "gold")
		pays.add_child(pay)
	var cancel:= UI.make_button(L.t("camp.cancel"), hover_sound)
	cancel.name = "DojoCancel"
	cancel.custom_minimum_size = Vector2(200, 44)
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_END
	cancel.pressed.connect(close_dojo)
	box.add_child(cancel)



const DOJO_BOX_WIDTH:= 720
const DOJO_CARD_GAP:= 8



func _make_dojo_merc(merc: Merc, id: String, index: int) -> Button:
	var reason:= Lessons.learn_block(merc, id)
	var tip:= L.t("camp.rest_merc.tip", { "called": merc.called(), "job": merc.job_name, "tier": merc.tier, "line": MercTypes.line_name(merc.line()), "text": reason if reason != "" else L.t("camp.dojo.merc_tip", { "count": Lessons.held_count(merc), "max": Lessons.MAX_PER_MERC }) })
	var card:= _make_merc_tile(merc, reason, L.t("camp.dojo.merc_count", { "count": Lessons.held_count(merc), "max": Lessons.MAX_PER_MERC }) + "\n" + L.t("camp.dojo.merc_merit", { "n": merc.merit }), merc == dojo_merc, func():
		Sfx.play("tab")
		dojo_merc = merc
		open_dojo(index), tip)
	card.name = "DojoMerc_%d" % Battle.party.find(merc)
	return card




func _make_merc_tile(merc: Merc, reason: String, note: String, selected: bool, on_press: Callable, tip: String) -> Button:
	var card:= _make_action("", on_press, reason == "")
	var width: int = (DOJO_BOX_WIDTH - DOJO_CARD_GAP * 4) / 5
	card.custom_minimum_size = Vector2(width, 168)
	card.tooltip_text = tip
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.border_color = Color(0.35, 0.37, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	for state in ["normal", "hover", "pressed", "disabled"]:
		card.add_theme_stylebox_override(state, style)
	if selected:
		var lit:= style.duplicate() as StyleBoxFlat
		lit.bg_color = Color(GOLD_COLOR, 0.18)
		lit.border_color = GOLD_COLOR
		lit.set_border_width_all(3)
		lit.shadow_color = Color(GOLD_COLOR, 0.45)
		lit.shadow_size = 6
		for state in ["normal", "hover", "pressed"]:
			card.add_theme_stylebox_override(state, lit)
	elif reason != "":
		card.modulate = Color(1, 1, 1, 0.45)
	var inside:= VBoxContainer.new()
	inside.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		inside.set("offset_" + side, 6 if side in ["left", "top"] else -6)
	inside.add_theme_constant_override("separation", 1)
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(inside)
	var face:= TextureRect.new()
	face.texture = merc.image
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(0, 64)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(face)
	var name_label:= _dojo_line(merc.called(), 14, Color.WHITE)

	_fit_name_lines(name_label, width - 12, 14)
	inside.add_child(name_label)
	var job_row:= HBoxContainer.new()
	job_row.add_theme_constant_override("separation", 3)
	job_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(job_row)
	var line_id: String = MercTypes.LINE_ICONS.get(merc.line(), "")
	if line_id != "":
		var line_mark:= Icons.chip(line_id, MercTypes.line_name(merc.line()), "", 16)
		line_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for child in line_mark.find_children("*", "Control", true, false):
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		job_row.add_child(line_mark)
	var job_label:= _dojo_line(merc.job_name, 12, SUB_COLOR)
	job_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	job_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	job_row.add_child(job_label)
	var stars:= UI.make_stars(merc.tier, 13)
	stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inside.add_child(stars)
	var count_label:= _dojo_line(reason if reason != "" else note, 12,
		COST_COLOR if reason != "" else (GOLD_COLOR if selected else Color(0.85, 0.88, 0.95)))
	count_label.name = "DojoMercNote"
	_tile_traits(inside, merc)
	inside.add_child(count_label)
	_fit_tile_height(card, inside)

	MercPick.attach(card, merc, self, hover_sound)
	return card



func _tile_traits(inside: Control, merc: Merc) -> void:
	if merc.traits.is_empty():
		return
	var marks:= Icons.row(Traits.chips(merc.traits, 14))
	marks.name = "TileTraits"
	for chip in marks.get_children():
		(chip as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		(chip as Control).tooltip_text = ""
		chip.remove_meta("detail")
	inside.add_child(marks)



func _fit_tile_height(card: Control, inside: Control) -> void:
	var grow:= func():
		if is_instance_valid(card) and is_instance_valid(inside):
			card.custom_minimum_size.y = maxf(card.custom_minimum_size.y, inside.get_combined_minimum_size().y + 12.0)
	inside.minimum_size_changed.connect(grow)
	grow.call_deferred()




func _fit_name_lines(label: Label, room: float, base_size: int) -> void:
	label.clip_text = false
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	label.custom_minimum_size.x = room

	var font:= get_theme_font("font", "Label")
	var text:= label.text
	var lines: PackedStringArray = [text]
	var size:= UI.fs(base_size)
	if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		var cut:= text.rfind(L.t("camp.name_break"))
		if cut > 0 and cut < text.length() - 1:
			lines = [text.substr(0, cut + 1), text.substr(cut + 1)]
	var widest:= func(font_size: int) -> float:
		var most:= 0.0
		for line in lines:
			most = maxf(most, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
		return most
	while size > UI.FONT_MIN and widest.call(size) > room:
		size -= 1
	label.text = "\n".join(lines)
	label.add_theme_font_size_override("font_size", size)
	label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY if widest.call(size) > room else TextServer.AUTOWRAP_OFF



func _dojo_line(text: String, font_size: int, color: Color) -> Label:
	var label:= UI.make_label(text, font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.custom_minimum_size.x = 10
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func close_dojo(sound: bool = true) -> void:
	if dojo_overlay != null and is_instance_valid(dojo_overlay):
		if sound:
			Sfx.play("close")
		dojo_overlay.queue_free()
	dojo_overlay = null



func learn_in_dojo(index: int, kind: String) -> bool:
	var state:= Lessons.here()
	var cards: Array = state.get("cards", [])
	var id: String = cards[index] if index >= 0 and index < cards.size() else ""
	var who:= dojo_merc
	if not Lessons.learn_at(state, index, who, kind):
		Sfx.play("deny")
		return false
	Sfx.play("buy" if kind == Lessons.PAY_GOLD else "promote")
	close_dojo(false)
	dojo_pick = -1
	_refresh_store()
	store_info.text = L.t("camp.dojo.learned", { "called": who.called(), "card": Lessons.card_name(id) })
	_refresh()
	return true





var change_overlay: ColorRect
var change_merc: Merc



func open_job_change(merc: Merc = null) -> void:
	var state:= Lessons.here()
	if state.is_empty() or Lessons.changes_left(state) <= 0:
		return
	change_merc = merc if merc != null and merc in Battle.party else null
	if change_merc == null:
		for one in Battle.party:
			if Lessons.change_block(one) == "":
				change_merc = one
				break
	close_job_change(false)
	Sfx.play("open")
	change_overlay = ColorRect.new()
	change_overlay.name = "ChangePopup"
	change_overlay.color = Color(0, 0, 0, 0.75)
	change_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	change_overlay.z_index = 55
	UI.mark_modal(change_overlay)
	add_child(change_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	change_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.custom_minimum_size.x = DOJO_BOX_WIDTH
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UI.make_title(L.t("camp.change.title"), 24))
	var note:= UI.make_label(L.t("camp.change.note", { "n": Lessons.CHANGE_PER_TOWN }), 14)
	note.name = "ChangeNote"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = DOJO_BOX_WIDTH
	note.add_theme_color_override("font_color", SUB_COLOR)
	note.tooltip_text = L.t("camp.change.note_tip")
	note.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(note)
	box.add_child(_make_heading(L.t("camp.change.step1")))
	var mercs:= HBoxContainer.new()
	mercs.name = "ChangeMercs"
	mercs.add_theme_constant_override("separation", DOJO_CARD_GAP)
	box.add_child(mercs)
	for one in Battle.party:
		var reason:= Lessons.change_block(one)
		var tip:= L.t("camp.rest_merc.tip", { "called": one.called(), "job": one.job_name, "tier": one.tier, "line": MercTypes.line_name(one.line()),
			"text": reason if reason != "" else Paths.path_name(one.effective_path()) })
		var tile:= _make_merc_tile(one, reason, Paths.path_name(one.effective_path()), one == change_merc, func():
			Sfx.play("tab")
			open_job_change(one), tip)
		tile.name = "ChangeMerc_%d" % Battle.party.find(one)
		mercs.add_child(tile)
	box.add_child(_make_heading(L.t("camp.change.step2")))
	var paths:= GridContainer.new()
	paths.name = "ChangePaths"
	paths.columns = 3
	paths.add_theme_constant_override("h_separation", 8)
	paths.add_theme_constant_override("v_separation", 6)
	box.add_child(paths)
	if change_merc != null:
		for path_id in Lessons.change_targets(change_merc):
			var why:= Lessons.change_pay_block(change_merc, path_id)
			var kind:= L.t("camp.change.kind_path") if Lessons.same_line_change(change_merc, path_id) else L.t("camp.change.kind_line")

			var text:= L.t("camp.change.path_button2", { "path": Lessons.path_label(path_id), "n": Lessons.change_price(change_merc, path_id) })
			var button:= _make_action(text, _ask_job_change.bind(change_merc, path_id), why == "")
			button.name = "ChangePath_%s" % path_id
			button.custom_minimum_size = Vector2((DOJO_BOX_WIDTH - 16) / 3, 72)
			button.clip_text = true
			button.tooltip_text = L.t("camp.change.path_tip", { "kind": kind, "path": Paths.path_name(path_id), "text": Paths.path_text(path_id) + "\n" \
		+Paths.base_note(path_id),
				"job": MercTypes.job_name(Paths.job(path_id, Paths.PATHS[path_id]["line"], change_merc.tier)), "why": L.t("camp.dojo.pay_why", { "why": why }) if why != "" else "" })
			paths.add_child(button)
			_set_rich_button_text(button, text, 14)

			var rich: RichTextLabel = button.get_node_or_null("RichText")
			if rich != null:
				rich.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				rich.add_theme_constant_override("line_separation", -2)
	var cancel:= UI.make_button(L.t("camp.cancel"), hover_sound)
	cancel.name = "ChangeCancel"
	cancel.custom_minimum_size = Vector2(200, 44)
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_END
	cancel.pressed.connect(close_job_change)
	box.add_child(cancel)


func close_job_change(sound: bool = true) -> void:
	if change_overlay != null and is_instance_valid(change_overlay):
		if sound:
			Sfx.play("close")
		change_overlay.queue_free()
	change_overlay = null



func _ask_job_change(merc: Merc, path_id: String) -> void:
	var losses:= Lessons.change_losses(merc, path_id)
	var lines: Array = [L.t("camp.change.confirm_to", { "called": merc.called(), "from": Paths.path_name(merc.effective_path()), "to": Lessons.path_label(path_id),
		"job": MercTypes.job_name(Paths.job(path_id, Paths.PATHS[path_id]["line"], merc.tier)), "tier": merc.tier })]
	var gone: Array = losses["cards"].duplicate()
	if losses["technique"] != "":
		gone.append(L.t("camp.change.tech_word", { "name": losses["technique"] }))
	for one in losses["perks"]:
		gone.append(L.t("camp.change.perk_word", { "name": one }))
	lines.append(L.t("camp.change.confirm_lose", { "list": L.t("card.dot").join(gone) }) if not gone.is_empty() else L.t("camp.change.confirm_lose_none"))
	if losses["base_change"]:
		lines.append(L.t("camp.change.confirm_base", { "line": MercTypes.line_name(Paths.PATHS[path_id]["line"]) }))
	if not losses["fittings"].is_empty():
		lines.append(L.tn("camp.change.confirm_fittings", losses["fittings"].size(), { "list": L.t("card.dot").join(losses["fittings"].map(func(one): return Fittings.fitting_name(one))) }))
	lines.append(L.t("camp.change.confirm_redo"))
	lines.append(L.t("camp.change.confirm_price", { "n": Lessons.change_price(merc, path_id) }))
	close_job_change(false)
	ask_confirm(L.t("camp.change.confirm_title"), lines, L.t("camp.change.confirm_yes"), do_job_change.bind(merc, path_id), "", open_job_change.bind(merc))



func do_job_change(merc: Merc, path_id: String) -> bool:
	var from:= Paths.path_name(merc.effective_path())
	close_confirm()
	var lost = Lessons.change_here(merc, path_id)
	if lost == null:
		Sfx.play("deny")
		return false
	Sfx.play("promote")
	close_job_change(false)
	close_store()
	choice_plan = []
	choice_log = []
	_set_info_text(L.t("camp.change.done", { "called": merc.called(), "from": from, "to": Paths.path_name(path_id) }))
	_continue_choices()
	return true



func _fill_store_tavern() -> void:


	var rumor:= HBoxContainer.new()
	rumor.name = "Rumor"

	rumor.custom_minimum_size.y = 48
	rumor.add_theme_constant_override("separation", 10)
	store_box.add_child(rumor)
	var heard:= Rumors.hear()
	var teller:= UI.make_label(L.t("camp.tavern.customer"), 14)
	teller.custom_minimum_size.x = 76
	teller.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	teller.add_theme_color_override("font_color", SUB_COLOR)
	rumor.add_child(teller)
	var words:= RichTextLabel.new()
	words.name = "RumorText"
	words.bbcode_enabled = true
	words.scroll_active = false
	words.fit_content = true
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	words.add_theme_font_size_override("normal_font_size", UI.fs(16))
	words.add_theme_font_size_override("bold_font_size", UI.fs(16))
	words.text = Rumors.rich(heard)
	words.tooltip_text = L.t("camp.tavern.rumor_tip")
	rumor.add_child(words)

	store_box.add_child(_make_bounty_row())

	if Relics.dealer_here():
		rumor.add_child(_make_dealer_row())
	var row:= HBoxContainer.new()
	row.name = "TavernRow"
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	store_box.add_child(row)
	var slots:= Tavern.slots()
	for i in slots.size():
		row.add_child(_make_tavern_panel(slots[i], i))

	Guide.notice(self, "tavern", {}, rumor)

	var poster_row:= store_box.find_child("BountyRow", true, false)
	if poster_row != null and not Quests.posters(Market.town()).is_empty():
		Guide.notice(self, "quests", {}, poster_row)



func _make_dealer_row() -> VBoxContainer:
	var column:= VBoxContainer.new()
	column.name = "DealerRow"
	column.custom_minimum_size.x = 300
	column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	column.add_theme_constant_override("separation", 4)
	var say:= UI.make_label(L.t("camp.dealer.say", { "dealer": L.t(Relics.DEALER_NAME) }), 14)
	say.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	say.custom_minimum_size.x = 300
	say.add_theme_color_override("font_color", SUB_COLOR)
	say.tooltip_text = L.t(Relics.DEALER_GREETING)
	say.mouse_filter = Control.MOUSE_FILTER_STOP
	column.add_child(say)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	var sell:= UI.make_button(L.t("camp.dealer.sell", { "price": Relics.dealer_price() }), hover_sound)
	sell.name = "DealerSell"
	sell.add_theme_font_size_override("font_size", UI.fs(14))
	sell.tooltip_text = L.t("camp.dealer.sell_tip", { "price": Relics.dealer_price() })
	sell.pressed.connect(deal_stone.bind(false))
	row.add_child(sell)
	var read:= UI.make_button(L.t("camp.dealer.read"), hover_sound)
	read.name = "DealerRead"
	read.add_theme_font_size_override("font_size", UI.fs(14))
	read.tooltip_text = L.t("camp.dealer.read_tip")
	read.pressed.connect(deal_stone.bind(true))
	row.add_child(read)
	return column



func deal_stone(read: bool) -> void:
	var text:= Relics.read_stone() if read else Relics.sell_stone()
	if text == "":
		return
	Sfx.play("buy" if not read else "choice")
	Run.quest_note = text if Run.quest_note == "" else Run.quest_note + "\n" + text
	SaveGame.save("camp")
	if store_overlay != null and store_overlay.visible:
		_refresh_store()
	else:
		_refresh()
	show_quest_note()




func _make_tavern_panel(slot: Dictionary, index: int) -> Control:
	var kind: String = slot["kind"]
	var tint: Color = Tavern.KIND_COLORS[kind]
	var panel:= PanelContainer.new()
	panel.name = "Tavern_%d" % index
	panel.custom_minimum_size.x = 402
	var style:= StyleBoxFlat.new()
	style.bg_color = UI.PANEL_COLOR
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)

	style.content_margin_top = 5
	style.content_margin_bottom = 6
	if kind != Tavern.ACE:
		style.border_color = tint
		style.set_border_width_all(3 if kind == Tavern.NOTABLE else 2)
		style.bg_color = Color(0.2, 0.18, 0.14) if kind == Tavern.NOTABLE else Color(0.193, 0.151, 0.118)
	panel.add_theme_stylebox_override("panel", style)

	if kind == Tavern.NOTABLE and not slot.get("gone", false):
		_glow_notable_panel(panel, style)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	panel.add_child(column)

	var kind_label:= UI.make_title("%s%s" % [{ Tavern.NOTABLE: "◆ ", Tavern.FRIEND: "● ", Tavern.ACE: "", Tavern.HEIR: "† " }[kind], L.t(Tavern.KIND_NAMES[kind])], 15)
	kind_label.add_theme_color_override("font_color", tint)

	if kind == Tavern.ACE:
		kind_label.mouse_filter = Control.MOUSE_FILTER_STOP
		kind_label.tooltip_text = L.t("tavern.ace_tip")
		panel.tooltip_text = L.t("tavern.ace_tip")
	column.add_child(kind_label)
	if slot.get("gone", false):
		var gone:= UI.make_label(L.t("camp.recruit.hired"), 18)
		gone.size_flags_vertical = Control.SIZE_EXPAND_FILL
		gone.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		gone.add_theme_color_override("font_color", SUB_COLOR)
		column.add_child(gone)
		return panel
	var merc:= Tavern.merc_of(slot)
	var top:= HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	column.add_child(top)
	var picture:= TextureRect.new()
	picture.texture = merc.image
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(104, 120)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(picture)
	var about:= VBoxContainer.new()
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.alignment = BoxContainer.ALIGNMENT_CENTER
	about.add_theme_constant_override("separation", 1)
	top.add_child(about)
	var name_label:= UI.make_title(merc.called() + (Merc.WILL_MARK if merc.will_of != "" else ""), 19)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if merc.will_of != "":
		name_label.tooltip_text = L.t("heir.mark_tip", { "name": MercTypes.shown_name(merc.will_of) })
		column.add_child(UI.make_label(L.t("heir.offer", { "name": MercTypes.shown_name(merc.will_of), "n": merc.will_merit }), 14))
	if kind != Tavern.ACE:
		name_label.add_theme_color_override("font_color", tint)
	about.add_child(name_label)
	about.add_child(UI.make_job_line(merc.job_name, merc.tier, 15, SUB_COLOR))
	var marks:= Icons.merc_marks(merc, 22)

	var mood_word:= Chatter.word_chip(merc, 13)
	if mood_word != null:
		marks.append(mood_word)
	if not marks.is_empty():
		about.add_child(Icons.row(marks))
	var numbers:= HBoxContainer.new()
	numbers.alignment = BoxContainer.ALIGNMENT_CENTER
	numbers.add_theme_constant_override("separation", 8)
	numbers.add_child(Icons.number("hp", "HP", str(merc.max_hp), "", 18, 15))
	if merc.starting_armor() > 0:
		numbers.add_child(Icons.number("armor", L.t("camp.stat.armor"), str(merc.starting_armor()), L.t("camp.stat.armor_short_tip"), 18, 15))
	if merc.sturdy() > 0:
		numbers.add_child(Icons.number("sturdy", L.t("camp.stat.sturdy", { "hard": merc.sturdy() }), str(merc.sturdy()), L.t("camp.stat.sturdy_short_tip", { "hard": merc.sturdy() }), 18, 15))
	numbers.add_child(Icons.number("wage", L.t("camp.stat.wage"), str(merc.wage()), L.t("camp.stat.wage_tip"), 18, 15, GOLD_COLOR))
	about.add_child(numbers)

	_add_combo_hire_line(about, merc, 13)

	var power:= UI.make_label("", 14)
	power.name = "Power"
	power.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	power.custom_minimum_size = Vector2(370, 0)
	power.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


	power.mouse_filter = Control.MOUSE_FILTER_PASS

	power.max_lines_visible = 1
	power.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if kind == Tavern.NOTABLE:
		power.text = L.t("camp.notable.power", { "power": L.t(Notables.NOTABLES[slot["id"]]["power"]), "text": L.t(Notables.NOTABLES[slot["id"]]["power_text"]) })
		power.tooltip_text = power.text
		power.add_theme_color_override("font_color", tint)
	else:
		power.text = L.t("card.dot").join(merc.traits.map(func(id): return Traits.trait_name(id)))
		power.tooltip_text = "\n".join(merc.traits.map(func(id): return "%s: %s" % [Traits.trait_name(id), Traits.trait_text(id)]))
		power.visible = not merc.traits.is_empty()

	column.add_child(power)

	var word:= UI.make_label("", 15)
	word.name = "Word"
	word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	word.custom_minimum_size = Vector2(370, 40)
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if kind == Tavern.NOTABLE:

		var hire_line:= Notables.line_of(merc, "hire")
		word.text = L.t("camp.quote", { "text": hire_line }) if hire_line != "" else ""
		word.visible = hire_line != ""
		word.autowrap_mode = TextServer.AUTOWRAP_OFF
		word.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		word.custom_minimum_size = Vector2(370, 24)
		word.clip_text = true
		word.mouse_filter = Control.MOUSE_FILTER_PASS
		word.tooltip_text = word.text

		UI.style_flavor(word)
	elif kind == Tavern.FRIEND:
		word.text = L.t("camp.friend.line", { "origin": Origins.origin_name(merc.old_guard.get("origin", ""), L.t("camp.unknown_mark")), "calamity": Calamities.calamity_name(merc.old_guard.get("calamity", ""), L.t("camp.unknown_mark")), "result": L.t("camp.friend.repelled") if merc.old_guard.get("cleared", true) else L.t("camp.friend.faced") })
		word.add_theme_color_override("font_color", SUB_COLOR)

		word.max_lines_visible = 1
		word.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		word.custom_minimum_size.y = 24
		word.mouse_filter = Control.MOUSE_FILTER_PASS
		word.tooltip_text = word.text
	else:
		word.text = _path_line(merc)
		word.add_theme_color_override("font_color", SUB_COLOR)

	if kind != Tavern.NOTABLE:
		word.custom_minimum_size.y = 0
	word.visible = word.visible and word.text != ""
	column.add_child(word)

	var cards:= HFlowContainer.new()
	cards.name = "Cards"
	cards.alignment = FlowContainer.ALIGNMENT_CENTER
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("h_separation", 3)
	cards.add_theme_constant_override("v_separation", 4)
	column.add_child(cards)

	var ratio: float = tavern_card_ratio(merc.cards.size())
	for path in merc.cards:
		var small:= _make_hover_card(load(path) as CardData, merc.tier, ratio)

		if kind == Tavern.NOTABLE and path == Notables.card_path(slot["id"]):
			small.modulate = Color(1.15, 1.08, 0.85)
		if merc.cards[path] > 1:
			small.add_child(_count_badge(merc.cards[path], CardView.SIZE * ratio))
		cards.add_child(small)

	var cost: int = Tavern.hire_cost(slot)
	var base: int = Run.uncredited(Tavern.hire_cost.bind(slot))
	var reason:= Tavern.block_reason(slot)
	var text:= L.t("camp.hire.button", { "cost": cost, "credit": credit_note(cost, base, true) }) if cost > 0 else L.t("camp.hire.free_fee")

	if reason == L.t("tavern.block.full"):
		text += L.t("camp.hire.full_inline")
	elif reason != "" and reason != L.t("tavern.block.no_gold"):
		text = reason
	var shortfall: int = maxi(Run.wages(Battle.party + [merc]) - (Run.gold - cost + Run.debt_limit()), 0) if not (Run.first_camp or Run.skip_wages) else 0
	if reason == "" and shortfall > 0:
		text += L.t("camp.hire.wage_short_inline", { "short": shortfall })

	var hire_button:= _make_action(text, hire_tavern.bind(index), reason == "")
	hire_button.name = "Hire"
	hire_button.custom_minimum_size.y = 36
	hire_button.add_theme_font_size_override("font_size", UI.fs(16))
	if text.begins_with(L.t("camp.hire.word")) and cost > 0:
		_set_coin(hire_button, "gold")
	if reason == "" and shortfall > 0:
		hire_button.add_theme_color_override("font_color", COST_COLOR)
	_tint_credit(hire_button, cost, base)
	column.add_child(hire_button)
	hire_button.mouse_entered.connect(func(): Guide.short_of_gold(self, cost, "town"))
	return panel



func _glow_notable_panel(panel: Control, style: StyleBoxFlat) -> void:
	style.shadow_color = Color(1.0, 0.82, 0.35, 0.35)
	style.shadow_size = 8
	if not Effects.enabled:
		return
	var tween:= panel.create_tween().set_loops()
	tween.tween_property(style, "shadow_color", Color(1.0, 0.82, 0.35, 0.7), 1.2).set_trans(Tween.TRANS_SINE)
	tween.tween_property(style, "shadow_color", Color(1.0, 0.82, 0.35, 0.15), 1.2).set_trans(Tween.TRANS_SINE)




func _make_bounty_row() -> Control:
	var town:= Market.town()
	Quests.post(town)
	var row:= HBoxContainer.new()
	row.name = "BountyRow"
	row.add_theme_constant_override("separation", 8)
	var head:= UI.make_label(L.t("camp.quests.head"), 14)
	head.custom_minimum_size.x = 60
	head.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", Quests.COLOR)
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	head.tooltip_text = L.t("camp.quests.head_tip", { "hold": Quests.HOLD_LIMIT, "town": Quests.TOWN_LIMIT, "towns": Quests.TOWNS, "broken": L.t(Quests.BROKEN_NAME) })
	row.add_child(head)
	var list:= Quests.posters(town)
	if list.is_empty():
		var none:= UI.make_label(L.t("camp.quests.none"), 14)
		none.add_theme_color_override("font_color", SUB_COLOR)
		none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(none)
	for i in list.size():
		row.add_child(_make_poster(town, i))

		if list[i].get("kind", "") == Quests.GRAVE:
			Records.note_hint("grave")
	var spacer:= Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(spacer)
	var held:= UI.make_label(L.t("camp.quests.held", { "count": Quests.held().size(), "max": Quests.HOLD_LIMIT }), 14)
	held.name = "BountyHeld"
	held.custom_minimum_size.x = 72
	held.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	held.add_theme_color_override("font_color", SUB_COLOR)
	held.mouse_filter = Control.MOUSE_FILTER_PASS
	held.tooltip_text = "\n".join(Quests.held().map(func(entry): return Quests.line_of(entry))) if not Quests.held().is_empty() else L.t("camp.quests.held_none")
	if Quests.town_block() != "":
		held.tooltip_text += "\n" + Quests.town_block()
	row.add_child(held)

	var bar_room:= Control.new()
	bar_room.custom_minimum_size.x = 14
	bar_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bar_room)
	_squeeze_posters(row)
	return row




func _squeeze_posters(row: HBoxContainer) -> void:
	await get_tree().process_frame
	if not is_instance_valid(row) or not row.is_inside_tree():
		return
	var room:= get_viewport_rect().size.x - 2.0 * maxf(0.0, row.global_position.x)
	if row.get_combined_minimum_size().x <= room:
		return
	var wheres: Array = row.find_children("PosterWhere", "RichTextLabel", true, false)

	for where in wheres:
		where.add_theme_font_size_override("normal_font_size", UI.fs(11))
	await get_tree().process_frame
	if not is_instance_valid(row):
		return
	var over:= row.get_combined_minimum_size().x - room

	wheres.sort_custom(func(a, b): return a.get_combined_minimum_size().x > b.get_combined_minimum_size().x)
	for where in wheres:
		if over <= 0.0:
			break
		var natural: float = where.get_combined_minimum_size().x
		var cut:= minf(over, natural - POSTER_TEXT_WIDTH)
		if cut <= 0.0:
			continue
		var height: float = where.get_combined_minimum_size().y
		where.fit_content = false
		where.custom_minimum_size = Vector2(natural - cut, height)
		over -= cut



const POSTER_TEXT_WIDTH:= 190.0


func _make_poster(town: Dictionary, index: int) -> Control:
	var poster: Dictionary = Quests.posters(town)[index]
	var kind: String = poster["kind"]
	var reason:= Quests.block_reason(town, index)
	var tint: Color = Quests.color_of(kind)
	var panel:= PanelContainer.new()
	panel.name = "Poster_%d" % index
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.22, 0.18, 0.12) if not poster.get("taken", false) else Color(0.16, 0.15, 0.13)
	style.border_color = tint if not poster.get("taken", false) else Color(0.45, 0.4, 0.32)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	panel.add_theme_stylebox_override("panel", style)
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 6)
	panel.add_child(line)
	var mark:= Icons.chip(Quests.ICONS[kind], Quests.kind_name(kind), "", 26)
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(mark)
	var texts:= VBoxContainer.new()

	texts.custom_minimum_size.x = POSTER_TEXT_WIDTH
	texts.add_theme_constant_override("separation", 0)
	line.add_child(texts)
	var title: String = poster["name"] if kind in [Quests.BOUNTY, Quests.CAPTURE, Quests.HUNT] else Quests.kind_name(kind)
	if kind == Quests.CAPTURE:
		title = L.t("camp.quests.take_alive", { "name": poster["name"] })
	var name_label:= UI.make_label(title, 16)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.clip_text = true
	name_label.custom_minimum_size.x = POSTER_TEXT_WIDTH
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

	UI.fit_text(name_label, 16, 13)
	name_label.add_theme_color_override("font_color", tint)
	texts.add_child(name_label)
	var where_label:= Icons.rich_label(Quests.poster_line(town, poster), 13, Color(0.88, 0.86, 0.8), false)
	where_label.name = "PosterWhere"
	where_label.custom_minimum_size.x = POSTER_TEXT_WIDTH
	where_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	where_label.clip_contents = true
	texts.add_child(where_label)
	panel.tooltip_text = Quests.poster_detail(town, poster)
	var take:= UI.make_button(L.t("camp.quests.taken") if poster.get("taken", false) else (L.t("camp.quests.fight") if kind == Quests.DUEL else L.t("camp.quests.take")), hover_sound)
	take.name = "PosterTake"
	take.custom_minimum_size = Vector2(62, 36)
	take.add_theme_font_size_override("font_size", UI.fs(14))
	take.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	take.disabled = reason != ""
	take.tooltip_text = L.t("camp.quests.cant", { "reason": reason }) if reason != "" and not poster.get("taken", false) else (L.t("camp.quests.taken_tip") if poster.get("taken", false) else L.t("camp.quests.take_tip"))
	take.pressed.connect(accept_bounty.bind(index))


	if not poster.get("taken", false) and not Quests.map_spots(poster).is_empty():
		var look:= UI.make_button(L.t("quest.map.button_short"), hover_sound)
		look.name = "PosterMap"
		look.focus_mode = Control.FOCUS_NONE
		look.icon = Icons.texture(Quests.ICONS[kind])
		look.add_theme_constant_override("icon_max_width", UI.px(20))
		look.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		look.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		look.custom_minimum_size = Vector2(UI.PRESS_MIN, UI.PRESS_MIN)
		look.add_theme_font_size_override("font_size", UI.fs(13))
		look.add_theme_constant_override("h_separation", 0)
		look.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		look.tooltip_text = L.t("quest.map.button") + "\n" + L.t("quest.map.button_tip")
		look.pressed.connect(func(): QuestMapPeek.open(self, poster, hover_sound))
		line.remove_child(mark)
		mark.queue_free()
		line.add_child(look)
		line.move_child(look, 0)
	line.add_child(take)

	if reason != "" and not poster.get("taken", false):
		panel.modulate = Color(1, 1, 1, 0.6)
		panel.tooltip_text += L.t("camp.quests.cant_line", { "reason": reason })
	return panel



func accept_bounty(index: int) -> void:
	var town:= Market.town()
	var list:= Quests.posters(town)
	if index < 0 or index >= list.size():
		return
	var kind: String = list[index]["kind"]
	if kind in [Quests.LEND, Quests.DUEL]:
		if Quests.block_reason(town, index) == "":
			open_quest_pick(index)
		return
	if not Quests.accept(town, index):
		return
	Sfx.play("choice")
	SaveGame.save("camp")
	if store_overlay != null and store_overlay.visible:
		_refresh_store()
	else:
		_refresh()



var quest_pick_overlay: ColorRect
func open_quest_pick(index: int) -> void:
	close_quest_pick()
	var town:= Market.town()
	var poster: Dictionary = Quests.posters(town)[index]
	var duel: bool = poster["kind"] == Quests.DUEL
	Sfx.play("open")
	quest_pick_overlay = ColorRect.new()
	quest_pick_overlay.name = "QuestPick"
	quest_pick_overlay.color = Color(0, 0, 0, 0.7)
	quest_pick_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	quest_pick_overlay.z_index = 56
	UI.mark_modal(quest_pick_overlay)
	add_child(quest_pick_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	quest_pick_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Quests.COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var head:= UI.make_label(L.t("camp.quests.pick_duel") if duel else L.t("camp.quests.pick_loan"), 24)
	head.add_theme_color_override("font_color", Quests.COLOR)
	box.add_child(head)
	var note:= UI.make_label(Quests.rule_text(poster["kind"], poster), 15)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 640
	box.add_child(note)

	var pick_row:= _merc_pick_row()
	box.add_child(pick_row)
	for merc in Battle.party:
		if merc.is_dead():
			continue
		var reason:= Quests.block_reason(town, index, merc)
		var lines:= []
		if duel:
			lines.append([L.t("merc_pick.vs", { "foe": Quests.duel_foe_line(poster, merc.tier) }), SUB_COLOR])
		var button:= MercPick.card(merc, self, hover_sound, { "name": "QuestPick_%d" % Battle.party.find(merc), "reason": reason, "lines": lines })
		_merc_pick_sound(button)
		button.pressed.connect(pick_quest_merc.bind(index, merc))
		pick_row.add_child(button)
	var back:= UI.make_button(L.t("camp.cancel"), hover_sound)
	back.custom_minimum_size = Vector2(180, 44)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(close_quest_pick)
	box.add_child(back)


func close_quest_pick() -> void:
	if quest_pick_overlay != null and is_instance_valid(quest_pick_overlay):
		quest_pick_overlay.queue_free()
	quest_pick_overlay = null



func pick_quest_merc(index: int, merc: Merc) -> void:
	var town:= Market.town()
	var poster: Dictionary = Quests.posters(town)[index]
	if poster["kind"] == Quests.DUEL:
		if not Quests.start_duel(town, index, merc):
			return
		close_quest_pick()
		Sfx.play("choice")
		SaveGame.save("departed")
		SceneSwap.go(get_tree(), UI.BATTLE_SCENE)
		return
	if not Quests.accept(town, index, merc):
		return
	close_quest_pick()
	Sfx.play("choice")
	SaveGame.save("camp")
	if store_overlay != null and store_overlay.visible:
		_refresh_store()
	else:
		_refresh()



var quest_row: HFlowContainer

var quest_vow_box: HBoxContainer

var quest_labels: Array[Label] = []

const MAP_BUTTON_SIZE:= Vector2(420, 80)

var map_dock: Control



func _dock_map_button(map_button: Button) -> void:
	if map_dock == null or not is_instance_valid(map_dock):
		map_dock = Control.new()
		map_dock.name = "MapDock"
		map_dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_dock.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(map_dock)

		if is_instance_valid(screen_margin):
			move_child(map_dock, screen_margin.get_index() + 1)
	for old in map_dock.get_children():
		map_dock.remove_child(old)
		old.queue_free()
	var safe:= UI.safe_margins(get_viewport())
	map_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	map_button.offset_right = -(8 + safe.size.x)
	map_button.offset_bottom = -(8 + safe.size.y)
	map_button.offset_left = map_button.offset_right - MAP_BUTTON_SIZE.x
	map_button.offset_top = map_button.offset_bottom - MAP_BUTTON_SIZE.y
	map_dock.add_child(map_button)



# 右上の「地図」からも、「地図を開く」と同じように次の行き先を選べるようにする。
func header_open_map() -> void:
	if map_dock == null or not is_instance_valid(map_dock):
		return
	for button in map_dock.get_children():
		if button is Button and not (button as Button).disabled:
			(button as Button).pressed.emit()
			return

const VOWS_LABEL_MIN:= 120.0

var screen_margin: Control

const QUEST_LABEL_MAX:= 340.0
func _fill_quest_row() -> void:
	if quest_row == null or not is_instance_valid(quest_row):
		return
	for child in quest_row.get_children():
		quest_row.remove_child(child)
		child.queue_free()
	quest_labels.clear()
	for entry in Quests.held():
		var item:= HBoxContainer.new()
		item.add_theme_constant_override("separation", 4)
		item.add_child(Icons.chip(Quests.ICONS[entry["kind"]], Quests.kind_name(entry["kind"]), Quests.detail(entry), 20))
		var label:= UI.make_label(Quests.line_of(entry), 13)
		label.add_theme_color_override("font_color", Quests.color_of(entry["kind"]))
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		label.tooltip_text = Quests.detail(entry)

		_peek_on_press(label, entry)

		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var label_font_size: int = maxi(label.get_theme_font_size("font_size"), UI.FONT_MIN)
		label.custom_minimum_size.x = minf(label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label_font_size).x + 2.0, QUEST_LABEL_MAX)
		label.set_meta("fit_natural", label.custom_minimum_size.x)
		quest_labels.append(label)
		item.add_child(label)
		if not entry.get("cancelled", false):
			var quit:= UI.make_button(L.t("camp.cancel"), hover_sound)
			quit.name = "QuestCancel_%d" % int(entry["id"])
			quit.add_theme_font_size_override("font_size", UI.FONT_MIN)

			quit.set_meta(UI.SMALL_OK, "野営の依頼の「やめる」（札の行に 2行で収める。押すと確かめる）")
			quit.custom_minimum_size = Vector2(UI.PRESS_MIN, 28)
			quit.tooltip_text = Quests.cancel_text(entry)
			quit.pressed.connect(ask_cancel_quest.bind(int(entry["id"])))
			item.add_child(quit)
		quest_row.add_child(item)
	for badge in Quests.badges():
		var mark:= UI.make_label("◆ " + badge[0], 13)
		mark.add_theme_color_override("font_color", Quests.DIRTY_COLOR)
		mark.mouse_filter = Control.MOUSE_FILTER_STOP
		mark.tooltip_text = badge[1]
		quest_row.add_child(mark)
	quest_row.visible = quest_row.get_child_count() > 0

	if quest_row.get_parent() is Control and vows_label != null:
		(quest_row.get_parent() as Control).visible = quest_row.visible or vows_label.visible

	_fit_quest_labels.call_deferred()



# 依頼を受けたり、団の人数が増えたりして上の行が広がると、画面全体が横に伸びて
# 「地図を開く」のボタンが画面の外へ押し出されていた。依頼の名前を「…」で縮めて画面に収める。
# それでも収まらなければ、「雇う」のタブと「全員を修理」のボタンの文字も縮める。
# 依頼の名前が読めなくなるほど縮めないように、まず 110 まで、次にボタン、最後にもっと縮める。
func _fit_quest_labels() -> void:
	if not is_instance_valid(screen_margin):
		return
	var labels: Array = quest_labels.duplicate()

	if vows_label != null and is_instance_valid(vows_label):
		vows_label.set_meta("fit_natural", VOWS_LABEL_MIN)
		labels.append(vows_label)

	var buttons: Array = [recruit_tab, repair_button].filter(func(one): return one != null and is_instance_valid(one))

	UI.fit_to_screen(screen_margin, [[labels, 110.0], [buttons, 150.0], [labels, 56.0], [buttons, 100.0]])



func _peek_on_press(label: Control, entry: Dictionary) -> void:
	if Quests.map_spots(entry).is_empty():
		return
	label.tooltip_text += "\n" + L.t("quest.map.row_tip")
	label.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	label.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			QuestMapPeek.open(self, entry, hover_sound))



func ask_cancel_quest(id: int) -> void:
	var entry:= Quests.find(id)
	if entry.is_empty():
		return
	ask_confirm(L.t("camp.quests.quit_title"), Quests.cancel_text(entry).split("\n"), L.t("camp.quests.quit"), cancel_quest.bind(id))


func cancel_quest(id: int) -> void:
	var text:= Quests.cancel(id)
	if text == "":
		return
	Sfx.play("close")
	Run.report = text
	_refresh()



var quest_note_overlay: ColorRect
func show_quest_note() -> void:
	var note:= Run.quest_note
	Run.quest_note = ""
	if note == "":
		return
	Sfx.play("buy")
	quest_note_overlay = ColorRect.new()
	quest_note_overlay.name = "QuestNote"
	quest_note_overlay.color = Color(0, 0, 0, 0.6)
	quest_note_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	quest_note_overlay.z_index = 56
	UI.mark_modal(quest_note_overlay)
	add_child(quest_note_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	quest_note_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Quests.COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(Icons.line(Icons.chip(Quests.ICONS[Quests.COURIER], L.t("camp.quests.word"), "", 30), L.t("camp.quests.news"), 26, Quests.COLOR))
	var body:= Icons.rich_label(note, 17, Color.WHITE, false)
	body.name = "QuestNoteText"
	body.fit_content = true
	body.custom_minimum_size.x = 640
	box.add_child(body)
	var ok:= UI.make_button(L.t("camp.close"), hover_sound)
	ok.name = "QuestNoteOk"
	ok.custom_minimum_size = Vector2(200, 48)
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(close_quest_note)
	box.add_child(ok)



func endless_hint() -> String:
	var text:= Endless.next_line()
	var left:= Endless.rest_left()
	text += L.t("endless.hint.rest_soon") if left <= 1 else L.t("endless.hint.rest_left", { "left": left })
	return text



var endless_rest_overlay: ColorRect

func show_endless_rest(lines: PackedStringArray, title: String = "", icon: String = "map_rest") -> void:
	if endless_rest_overlay != null and is_instance_valid(endless_rest_overlay):
		endless_rest_overlay.queue_free()
	if title == "":
		title = L.t("endless.rest.title")
	Sfx.play("heal" if icon == "map_rest" else "open")
	endless_rest_overlay = ColorRect.new()
	endless_rest_overlay.name = "EndlessRest"
	endless_rest_overlay.color = Color(0, 0, 0, 0.6)
	endless_rest_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	endless_rest_overlay.z_index = 56
	UI.mark_modal(endless_rest_overlay)
	add_child(endless_rest_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	endless_rest_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Endless.COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(Icons.line(Icons.chip(icon, title, "", 30), title, 26, Endless.COLOR))
	var body:= Icons.rich_label("\n".join(lines), 17, Color.WHITE, false)
	body.name = "EndlessRestText"
	body.fit_content = true
	body.custom_minimum_size.x = 560
	box.add_child(body)
	var ok:= UI.make_button(L.t("camp.close"), hover_sound)
	ok.name = "EndlessRestOk"
	ok.custom_minimum_size = Vector2(200, 48)
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func():
		endless_rest_overlay.queue_free()
		endless_rest_overlay = null
		Sfx.play("close")
		_refresh())
	box.add_child(ok)


func close_quest_note() -> void:
	if quest_note_overlay != null and is_instance_valid(quest_note_overlay):
		quest_note_overlay.queue_free()
	quest_note_overlay = null
	Sfx.play("close")
	_refresh()



var quest_prize_overlay: ColorRect
func open_quest_prizes() -> void:
	if quest_prize_overlay != null and is_instance_valid(quest_prize_overlay):
		quest_prize_overlay.queue_free()
	quest_prize_overlay = ColorRect.new()
	quest_prize_overlay.name = "QuestPrizes"
	quest_prize_overlay.color = Color(0, 0, 0, 0.75)
	quest_prize_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	quest_prize_overlay.z_index = 57
	UI.mark_modal(quest_prize_overlay)
	add_child(quest_prize_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	quest_prize_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var relic_pick: bool = Run.quest_prizes.any(func(one): return one["kind"] == "relic")
	if relic_pick:
		style.border_color = Relics.COLOR
		style.set_border_width_all(4)
	var head:= UI.make_label(L.t("camp.prize.head", { "title": Run.quest_prize_title, "count": Run.quest_prizes.size() }), 24)
	head.add_theme_color_override("font_color", Relics.COLOR if relic_pick else GOLD_COLOR)
	box.add_child(head)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	for i in Run.quest_prizes.size():
		var offer: Dictionary = Run.quest_prizes[i]

		var kind: String = offer["kind"]
		if kind == "relic":
			kind = "gear" if Equipment.ITEMS.has(offer["id"]) else "supply"
		var supply: bool = kind == "supply"
		var fitting: bool = kind == "fitting"
		var button:= UI.make_button("", hover_sound)
		button.name = "QuestPrize_%d" % i
		button.custom_minimum_size = Vector2(380, 150) if relic_pick else Vector2(320, 120)
		button.pressed.connect(take_quest_prize.bind(i))
		var column:= VBoxContainer.new()
		column.set_anchors_preset(Control.PRESET_FULL_RECT)
		column.offset_left = 8
		column.offset_right = -8
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(column)
		var chip: Control = Supplies.chip(offer["id"], 34) if supply else (Fittings.chip(offer["id"], 34) if fitting else Grades.item_chip(offer["id"], 34))
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var name_text: String = L.t("camp.prize.supply", { "name": Supplies.supply_name(offer["id"]), "grade": Supplies.grade_label(offer["id"]) }) if supply \
		else (L.t("camp.prize.fitting", { "name": Fittings.fitting_name(offer["id"]), "grade": Fittings.grade_name(offer["id"]) }) if fitting \
		else L.t("camp.prize.item", { "name": Equipment.item_name(offer["id"]), "grade": Grades.grade_name(Grades.of_item(offer["id"])) }))
		var name_color: Color = Supplies.grade_color(offer["id"]) if supply else (Grades.color(Fittings.grade_of(offer["id"])) if fitting else Grades.color(Grades.of_item(offer["id"])))
		var top:= Icons.line(chip, name_text, 17, name_color)
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(top)
		var text:= UI.make_label(Supplies.text_of(offer["id"]) if supply else (Fittings.fitting_text(offer["id"]) if fitting else L.t("camp.sep").join(Equipment.effects(offer["id"]))), 13)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size.x = 300
		text.add_theme_color_override("font_color", REWARD_COLOR)
		text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(text)
		row.add_child(button)



var loot_sale_overlay: ColorRect

var loot_sale_potion:= ""
var loot_sale_cards: Array = []


func _loot_sale_frame(title: String) -> VBoxContainer:
	if loot_sale_overlay != null and is_instance_valid(loot_sale_overlay):
		loot_sale_overlay.queue_free()
	loot_sale_overlay = ColorRect.new()
	loot_sale_overlay.name = "LootSale"
	loot_sale_overlay.color = Color(0, 0, 0, 0.75)
	loot_sale_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	loot_sale_overlay.z_index = 57
	UI.mark_modal(loot_sale_overlay)
	add_child(loot_sale_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	loot_sale_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.15, 0.13)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var head:= UI.make_label(title, 24)
	head.add_theme_color_override("font_color", GOLD_COLOR)
	box.add_child(head)
	return box


func _loot_sale_button(name_text: String, text: String, on_pressed: Callable, enabled: bool) -> Button:
	var button:= UI.make_button("", hover_sound)
	button.custom_minimum_size = Vector2(260, 110)
	button.disabled = not enabled
	button.pressed.connect(on_pressed)
	var column:= VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 8
	column.offset_right = -8
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(column)
	var top:= UI.make_label(name_text, 18)
	top.add_theme_color_override("font_color", GOLD_COLOR)
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(top)
	var line:= UI.make_label(text, 13)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.x = 240
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_theme_color_override("font_color", REWARD_COLOR)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(line)
	return button



func open_loot_sale() -> void:
	if Run.loot_sales <= 0:
		return
	if loot_sale_potion == "":
		var potions: Array = Run.loot_potions()
		loot_sale_potion = potions.pick_random() if not potions.is_empty() else ""
	var box:= _loot_sale_frame(L.t("r493.sale.head"))
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var gold_now: int = Run.loot_gold(Run.loot_fulls - Run.loot_sales + 1)
	var gold_button:= _loot_sale_button(L.t("r493.sale.gold", { "n": gold_now }), L.t("r493.sale.gold_text"), take_loot_sale.bind("gold"), true)
	gold_button.name = "LootSale_gold"
	row.add_child(gold_button)
	var potion_ok: bool = loot_sale_potion != "" and not Pouch.full()
	var potion_text: String = L.t("r493.sale.potion_full") if Pouch.full() else (Pouch.text(loot_sale_potion) if loot_sale_potion != "" else "")
	var potion_button:= _loot_sale_button(L.t("r493.sale.potion", { "name": Pouch.item_name(loot_sale_potion) if loot_sale_potion != "" else "" }), potion_text, take_loot_sale.bind("potion"), potion_ok)
	potion_button.name = "LootSale_potion"
	row.add_child(potion_button)
	var thieves: Array = Battle.party.filter(func(merc): return merc != null and merc.path == "rg_thief")
	var card_button:= _loot_sale_button(L.t("r493.sale.card"), L.t("r493.sale.card_text"), open_loot_sale_cards, not thieves.is_empty())
	card_button.name = "LootSale_card"
	row.add_child(card_button)



func open_loot_sale_cards() -> void:
	var thieves: Array = Battle.party.filter(func(merc): return merc != null and merc.path == "rg_thief")
	if thieves.is_empty():
		return
	if loot_sale_cards.is_empty():
		loot_sale_cards = Run.loot_card_offers(thieves[0])
	var box:= _loot_sale_frame(L.t("r493.sale.card_head"))
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	for card_id in loot_sale_cards:
		var card:= load(Paths.card_path(card_id)) as CardData
		var button:= UI.make_button("", hover_sound)
		button.name = "LootSaleCard"
		button.custom_minimum_size = CardView.SIZE * 0.9 + Vector2(10, 10)
		var small:= CardView.make_small(card, thieves[0].tier, 0.9)
		small.position = Vector2(5, 5)
		for child in small.find_children("*", "Control", true, false):
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(small)
		button.tooltip_text = "%s\n%s" % [card.shown_name(), card.describe_for_tier(thieves[0].tier)]
		button.pressed.connect(_pick_loot_sale_card.bind(card_id))
		row.add_child(button)
	# 戻るは無い：珍しい札を選んだら、3枚のどれかを必ず取る


func _pick_loot_sale_card(card_id: String) -> void:
	var thieves: Array = Battle.party.filter(func(merc): return merc != null and merc.path == "rg_thief")
	if thieves.size() == 1:
		take_loot_sale("card", [thieves[0], card_id])
		return
	var box:= _loot_sale_frame(L.t("r493.sale.who_head", { "card": (load(Paths.card_path(card_id)) as CardData).shown_name() }))
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	for thief in thieves:
		var button:= _make_action(L.t("r493.sale.who", { "name": MercTypes.shown_name(thief.display_name), "tier": thief.tier }), take_loot_sale.bind("card", [thief, card_id]), true)
		button.name = "LootSaleWho"
		button.custom_minimum_size = Vector2(200, 48)
		row.add_child(button)


func take_loot_sale(kind: String, what = null) -> void:
	var got: String = Run.sell_loot(kind, loot_sale_potion if kind == "potion" else what)
	if got == "":
		return
	Sfx.play("supply")
	loot_sale_potion = ""
	loot_sale_cards = []
	if loot_sale_overlay != null and is_instance_valid(loot_sale_overlay):
		loot_sale_overlay.queue_free()
	loot_sale_overlay = null
	Run.report = got
	_refresh()
	if Run.loot_sales > 0:
		open_loot_sale()


func take_quest_prize(index: int) -> void:
	var offer: Dictionary = Run.quest_prizes[index] if index >= 0 and index < Run.quest_prizes.size() else {}
	var got:= Quests.take_prize(index)
	if got == "":
		return
	Sfx.play("supply")
	if quest_prize_overlay != null and is_instance_valid(quest_prize_overlay):
		quest_prize_overlay.queue_free()
	quest_prize_overlay = null
	Run.report = L.t("camp.report.prize", { "got": got })

	relic_note_pending = offer.get("kind", "") == "relic"
	_refresh()

	if offer.get("kind", "") == "relic":
		show_relic_found(offer["id"])
	relic_note_pending = false



var relic_overlay: ColorRect

var relic_note_pending:= false
func show_relic_found(id: String) -> void:
	if relic_overlay != null and is_instance_valid(relic_overlay):
		relic_overlay.queue_free()
	relic_overlay = ColorRect.new()
	relic_overlay.name = "RelicFound"
	relic_overlay.color = Color(0, 0, 0, 0.8)
	relic_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	relic_overlay.z_index = 58
	UI.mark_modal(relic_overlay)
	relic_overlay.gui_input.connect(func(event): if event is InputEventMouseButton and event.pressed: close_relic_found())
	add_child(relic_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	relic_overlay.add_child(center)
	var panel:= PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.08, 0.08)
	style.border_color = Relics.COLOR
	style.set_border_width_all(5)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)
	var head:= UI.make_label(L.t("camp.relic.head"), 18)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(head)
	var chip: Control = Grades.item_chip(id, 96) if Equipment.ITEMS.has(id) else Supplies.chip(id, 96)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(chip)
	var title:= UI.make_title(Supplies.relic_name(id), 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Relics.COLOR)
	box.add_child(title)
	var text:= UI.make_label(Relics.text_of(id), 15)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 560
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(text)
	if Relics.flavor_of(id) != "":
		var flavor:= UI.make_label(L.t("camp.quote", { "text": Relics.flavor_of(id) }), 14)
		flavor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		flavor.custom_minimum_size.x = 560
		flavor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		flavor.add_theme_color_override("font_color", UI.FLAVOR_COLOR)
		flavor.add_theme_font_override("font", UI.italic_font())
		box.add_child(flavor)
	var close:= UI.make_button(L.t("camp.close"), hover_sound)
	close.name = "RelicClose"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(close_relic_found)
	box.add_child(close)


func close_relic_found() -> void:
	if relic_overlay != null and is_instance_valid(relic_overlay):
		relic_overlay.queue_free()
	relic_overlay = null

	Guide.watch_common(self)



func hire_tavern(index: int) -> void:
	var slots:= Tavern.slots()
	if index < 0 or index >= slots.size():
		return
	var slot: Dictionary = slots[index]
	var merc:= Tavern.hire(index)
	if merc == null:
		return
	Sfx.play("hire")
	if slot["kind"] == Tavern.NOTABLE:
		Notables.speak(self, merc, "hire")
	elif slot["kind"] == Tavern.FRIEND:
		Notables.say(self, merc.image, merc.called(), slot.get("say", ""))
	elif slot["kind"] == Tavern.HEIR:
		Notables.say(self, merc.image, merc.called(), L.t("heir.will_line", { "name": MercTypes.shown_name(merc.will_of) }))
	else:

		Chatter.say_out(self, merc, "hired")
	_hide_card_zoom()
	if store_overlay != null and store_overlay.visible:
		_refresh_store()
	else:
		_refresh()



func _cargo_line() -> Label:
	var line:= UI.make_label(L.t("camp.trade.load_line", { "used": Trade.used(), "capacity": Trade.capacity() }), 15)
	line.name = "CargoCount"
	line.add_theme_color_override("font_color", CARGO_FULL_COLOR if Trade.room() <= 0 else (SELLABLE_COLOR if Trade.used() > 0 else SUB_COLOR))
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.mouse_filter = Control.MOUSE_FILTER_PASS
	line.tooltip_text = L.t("camp.store.note.trade", { "spread": Trade.RATE_SPREAD, "capacity": Trade.capacity() })
	return line



func _add_trade_buy_row(box: Control, town: Dictionary) -> void:
	var good:= Trade.local_good(town)
	var buy_row:= HBoxContainer.new()
	buy_row.name = "TradeBuyRow"
	buy_row.add_theme_constant_override("separation", 6)
	box.add_child(buy_row)
	buy_row.add_child(Trade.chip(good, 26))
	var price:= Trade.buy_price(town)
	var base: int = Run.uncredited(Trade.buy_price.bind(town))
	var block:= Trade.buy_block()

	var buy_button:= _shop_card([[Trade.good_name(good), Trade.COLOR], [L.t("camp.trade.buy_tag"), SUB_COLOR]], price, base, 0, block == "", _buy_trade)
	buy_button.name = "BuyTrade"
	_tint_credit(buy_button, price, base)
	var buyers:= Trade.buyer_towns(good)
	buy_button.mouse_entered.connect(func():
		store_info.text = L.t("camp.trade.local_info", { "good": Trade.good_name(good), "towns": L.t("camp.trade.town_sep").join(buyers), "text": Trade.text(good) }) + ("　" + block if block != "" else "")
		Guide.short_of_gold(self, price, "town"))
	buy_button.mouse_exited.connect(_store_hint)
	buy_row.add_child(buy_button)





func _fill_store_trade(town: Dictionary) -> void:
	var good:= Trade.local_good(town)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	store_box.add_child(head)
	var town_label:= UI.make_label("%s" % Trade.town_name(town), 22)
	town_label.name = "TradeTown"
	town_label.add_theme_color_override("font_color", Trade.COLOR)
	head.add_child(town_label)
	var load_label:= UI.make_label(L.t("camp.trade.load", { "used": Trade.used(), "capacity": Trade.capacity() }), 18)
	load_label.name = "CargoCount"
	load_label.add_theme_color_override("font_color", COST_COLOR if Trade.room() <= 0 else GOLD_COLOR)
	head.add_child(load_label)
	var profit:= Trade.profit()
	var profit_label:= UI.make_label(L.t("camp.trade.profit", { "sign": L.t("camp.plus") if profit >= 0 else "−", "amount": absi(profit) }), 16)
	profit_label.add_theme_color_override("font_color", SUB_COLOR)
	profit_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_child(profit_label)
	var columns:= HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 24)
	store_box.add_child(columns)

	var market_box:= _make_gear_column(columns, L.t("camp.trade.market_col"), 1.0)
	market_box.name = "TradeMarket"
	if good != "":
		market_box.add_child(_make_heading(L.t("camp.trade.local_head")))
		var buy_row:= HBoxContainer.new()
		buy_row.name = "TradeBuyRow"
		buy_row.add_theme_constant_override("separation", 8)
		market_box.add_child(buy_row)
		buy_row.add_child(Trade.chip(good, Fittings.ICON_SIZE))
		var price:= Trade.buy_price(town)
		var base: int = Run.uncredited(Trade.buy_price.bind(town))
		var block:= Trade.buy_block()
		var text:= L.t("camp.trade.buy_button", { "good": Trade.good_name(good), "price": price })
		if block == "" and Run.gold >= 0 and Run.borrows(price):
			text += L.t("camp.store.debt_mark")
		var buy_button:= _make_action(text, _buy_trade, block == "")
		buy_button.name = "BuyTrade"
		_set_coin(buy_button, "gold")
		buy_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		buy_button.add_theme_font_size_override("font_size", UI.fs(15))
		_tint_credit(buy_button, price, base)
		var buyers:= Trade.buyer_towns(good)
		buy_button.mouse_entered.connect(func():
			store_info.text = L.t("camp.trade.local_info", { "good": Trade.good_name(good), "towns": L.t("camp.trade.town_sep").join(buyers), "text": Trade.text(good) })
			Guide.short_of_gold(self, price, "town"))
		buy_button.mouse_exited.connect(_store_hint)
		buy_row.add_child(buy_button)

		if block != "":
			var why:= UI.make_label(block, 14)
			why.name = "TradeBlock"
			why.add_theme_color_override("font_color", COST_COLOR)
			why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			why.custom_minimum_size.x = 200
			market_box.add_child(why)
		market_box.add_child(_make_heading(L.t("camp.trade.wanted_head")))
		var wants:= Trade.wants_of(town)
		for id in wants:
			var want_row:= HBoxContainer.new()
			want_row.add_theme_constant_override("separation", 8)
			market_box.add_child(want_row)
			want_row.add_child(Trade.chip(id, 32))
			var want_label:= UI.make_label(L.t("camp.trade.wanted_line", { "good": Trade.good_name(id), "rate": Trade.rate_text(int(wants[id])), "price": int(Trade.base_price(id) * int(wants[id]) / 100) }), 15)
			want_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			want_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			want_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			want_label.add_theme_color_override("font_color", SALE_COLOR)
			want_row.add_child(want_label)

	var cargo_box:= _make_gear_column(columns, L.t("camp.trade.cargo_col", { "used": Trade.used(), "capacity": Trade.capacity() }), 1.3)
	cargo_box.name = "TradeCargo"
	if Run.cargo.is_empty():
		cargo_box.add_child(_make_heading(L.t("camp.trade.no_cargo")))
	else:
		var all_button:= _make_action(L.t("camp.sell_all", { "worth": Trade.worth() }), func():
			Trade.sell_all()
			_refresh_store(), true)
		all_button.name = "SellAllCargo"
		_set_coin(all_button, "gold")
		all_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		cargo_box.add_child(all_button)
	_add_cargo_rows(cargo_box, _refresh_store)



func _add_cargo_rows(box: Control, after_sell: Callable) -> void:
	for stack in Trade.stacks():
		var entry: Dictionary = stack[0]
		var id: String = entry["id"]
		var row:= HBoxContainer.new()
		row.name = "CargoRow"
		row.add_theme_constant_override("separation", 8)
		box.add_child(row)
		row.add_child(Trade.chip(id, 36, entry))
		var name_label:= UI.make_label("%s ×%d\n%s" % [Trade.good_name(id), stack[1], Trade.origin_line(entry)], 14)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.custom_minimum_size.x = 120
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.mouse_filter = Control.MOUSE_FILTER_STOP
		name_label.mouse_entered.connect(func():
			if store_info != null and is_instance_valid(store_info):
				store_info.text = L.t("camp.trade.cargo_info", { "good": Trade.good_name(id), "home": Trade.home_town(id), "towns": L.t("camp.trade.town_sep").join(Trade.buyer_towns(id)), "text": Trade.text(id) }))
		name_label.mouse_exited.connect(func():
			if store_info != null and is_instance_valid(store_info):
				_store_hint())
		row.add_child(name_label)
		var note:= Trade.price_note(entry)
		var sell_button:= _make_action(L.t("camp.sell_marked", { "mark": "★ " if note.begins_with(L.t("camp.note.wanted_prefix")) else "", "price": Trade.sell_price(entry) }), func():
			Trade.sell(Run.cargo.find(entry))
			after_sell.call(), true)
		sell_button.name = "SellCargo"
		if note != "":
			sell_button.tooltip_text = note
			if note.begins_with(L.t("camp.note.wanted_prefix")) or note.begins_with(L.t("camp.note.later_prefix")):
				sell_button.add_theme_color_override("font_color", SALE_COLOR)
		_set_coin(sell_button, "gold")
		row.add_child(sell_button)

		var why_short:= Trade.price_short(entry)
		if why_short != "":
			var why_label:= UI.make_label(why_short, 12)
			why_label.name = "CargoWhy"
			why_label.add_theme_color_override("font_color", SALE_COLOR)
			row.add_child(why_label)


func _buy_trade() -> void:
	if not Trade.buy():
		Sfx.play("deny")
	_refresh_store()
	_refresh()




func _fill_store_sell() -> void:
	SellView.fill(self, store_box, store_info, _refresh_store, _store_hint)



func ask_sell_head() -> void:
	if not Supplies.has("enemy_head"):
		return
	ask_confirm(L.t("camp.head.ask", { "name": Supplies.supply_name("enemy_head") }), [L.t("camp.head.ask_price", { "price": Market.head_price() }), L.t("camp.head.ask_lose")],
		L.t("camp.head.yes"), func():
			if Market.sell_head() > 0:
				Sfx.play("sell")
			_refresh_store())



func open_fittings(tab: String = "fit") -> void:
	Guide.did(self, "gear")
	new_guide_mark("fit")
	fit_tab = tab
	fit_selected = -1
	fit_warned = ""
	fit_list_scroll_pos = 0
	_refresh_fittings()

	if fit_tab == "fit":
		Fittings.mark_seen()
	Sfx.play("open")
	fit_overlay.show()

	if fit_guide_row != null and is_instance_valid(fit_guide_row):
		Guide.notice(self, "fit_once", {}, fit_guide_row, [fit_guide_sell] if fit_guide_sell != null and is_instance_valid(fit_guide_sell) else [])



var fit_guide_row: Control
var fit_guide_sell: Control


func _build_fit_overlay() -> void:
	fit_overlay = ColorRect.new()
	fit_overlay.color = UI.BACKGROUND_COLOR
	fit_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	fit_overlay.hide()

	fit_overlay.gui_input.connect(_touch_fit_background)
	add_child(fit_overlay)
	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	fit_overlay.add_child(margin)

	var outer:= VBoxContainer.new()
	outer.name = "FitOuter"
	outer.add_theme_constant_override("separation", 8)
	margin.add_child(outer)
	fit_head = HBoxContainer.new()
	fit_head.name = "FitHead"
	fit_head.add_theme_constant_override("separation", 20)
	outer.add_child(fit_head)
	var scroll:= ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	fit_box = VBoxContainer.new()
	fit_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fit_box.add_theme_constant_override("separation", 8)
	scroll.add_child(fit_box)



func _refresh_fittings() -> void:

	if fit_box.get_node_or_null("FitList") != null and fit_box.get_parent() is ScrollContainer:
		fit_list_scroll_pos = (fit_box.get_parent() as ScrollContainer).scroll_vertical
	for child in fit_box.get_children() + fit_head.get_children():
		child.get_parent().remove_child(child)
		child.queue_free()
	var head:= fit_head

	(fit_box.get_parent() as ScrollContainer).vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if fit_tab == "pack" else ScrollContainer.SCROLL_MODE_AUTO
	fit_box.size_flags_vertical = Control.SIZE_EXPAND_FILL if fit_tab == "pack" else Control.SIZE_FILL
	head.add_child(UI.make_label(L.t("camp.fit.title") if fit_tab == "fit" else L.t("camp.pack.title"), 28))

	var tab_row:= HBoxContainer.new()
	tab_row.name = "FitTabs"
	tab_row.add_theme_constant_override("separation", 6)
	head.add_child(tab_row)
	var fresh:= Fittings.new_count()
	for tab_id in ["fit", "pack"]:
		var tab_text: String = L.t("camp.pack_tab", { "count": Run.goods.size() + Run.cargo.size() })
		if tab_id == "fit":
			tab_text = L.t("camp.fit_button", { "count": Run.fittings.size() }) + (L.t("camp.fit_new_mark", { "n": fresh }) if fresh > 0 else "")
		var tab_button:= UI.make_button(tab_text, hover_sound)
		tab_button.name = "FitTab_" + tab_id
		tab_button.toggle_mode = true
		tab_button.button_pressed = fit_tab == tab_id
		tab_button.add_theme_font_size_override("font_size", UI.fs(16))
		if fit_tab == tab_id:
			tab_button.add_theme_color_override("font_color", GOLD_COLOR)
			tab_button.add_theme_color_override("font_pressed_color", GOLD_COLOR)
		tab_button.pressed.connect(func():
			fit_tab = tab_id
			fit_selected = -1
			fit_warned = ""
			_refresh_fittings()
			if tab_id == "fit":
				Fittings.mark_seen())
		tab_row.add_child(tab_button)
	var fit_gold:= Icons.number("gold", L.t("camp.purse"), "", "", 26, 24, GOLD_COLOR)
	Ledger.set_gold(fit_gold)
	head.add_child(fit_gold)

	var fit_space:= Control.new()
	fit_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(fit_space)
	var close:= UI.make_button(L.t("camp.back"), hover_sound)
	close.name = "FitClose"
	close.pressed.connect(func():
		fit_overlay.hide()
		_refresh())
	head.add_child(close)
	# 右上の歯車（オプション）と重ならないように空ける
	var cog_room:= Control.new()
	cog_room.custom_minimum_size.x = 52
	head.add_child(cog_room)
	var note:= UI.make_label((L.t("camp.fit.note_oath") if Vows.active("no_fit") else "") + Settings.guide_t("camp.fit.note", {}, guide_mark("fit")), 14)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", SUB_COLOR)
	fit_box.add_child(note)

	if fit_tab == "pack":
		note.hide()
		(fit_box.get_parent() as ScrollContainer).scroll_vertical = 0
		_fill_pack_boxes(head, fit_space)
		return

	var chosen_before: String = Run.fittings[fit_selected] if fit_selected >= 0 and fit_selected < Run.fittings.size() else ""
	sort_fittings()
	if chosen_before != "":
		fit_selected = Run.fittings.find(chosen_before)

	if fit_selected >= 0 and fit_selected < Run.fittings.size():
		note.hide()
		(fit_box.get_parent() as ScrollContainer).scroll_vertical = 0
		_fill_fit_picking()
		return
	fit_box.add_child(_make_heading(L.t("camp.fit.stash_head", { "count": Run.fittings.size() }) if not Run.fittings.is_empty() else L.t("camp.fit.stash_none")))
	fit_guide_row = null
	fit_guide_sell = null

	var bulk_row:= HBoxContainer.new()
	bulk_row.add_theme_constant_override("separation", 8)
	for grade in [Fittings.COMMON, Fittings.GOOD, Fittings.FINE]:
		var same: Array = Run.fittings.filter(func(one): return Fittings.grade_of(one) == grade)
		if same.is_empty():
			continue
		var worth: int = same.reduce(func(sum, one): return sum + Fittings.sell_price(one), 0)
		var bulk_button:= _make_action(L.t("camp.fit.sell_grade", { "grade": L.t(Fittings.GRADE_NAMES[grade]), "count": same.size(), "worth": worth }), ask_sell_fittings.bind(grade), true)
		_set_coin(bulk_button, "gold")
		bulk_row.add_child(bulk_button)
	if bulk_row.get_child_count() > 0:
		fit_box.add_child(bulk_row)




	var list_columns: int = 2 if Run.fittings.size() > FIT_LIST_ROWS else 1
	var fit_list:= GridContainer.new()
	fit_list.name = "FitList"
	fit_list.columns = list_columns
	fit_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fit_list.add_theme_constant_override("v_separation", FIT_LIST_GAP)
	fit_list.add_theme_constant_override("h_separation", 18)
	fit_box.add_child(fit_list)

	var outer:= fit_box.get_parent() as ScrollContainer
	if outer != null and is_inside_tree():
		var keep_pos: int = fit_list_scroll_pos
		var outer_ref: WeakRef = weakref(outer)
		get_tree().process_frame.connect(func():
			var outer_now: ScrollContainer = outer_ref.get_ref()
			if outer_now != null:
				outer_now.scroll_vertical = keep_pos, CONNECT_ONE_SHOT)

	var new_flags:= Fittings.new_flags()
	for i in Run.fittings.size():
		var id: String = Run.fittings[i]
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fit_list.add_child(row)
		var new_mark:= UI.make_label(L.t("camp.fit.new_row") if new_flags[i] else "", 13)
		new_mark.name = "FitNewMark" if new_flags[i] else "FitOldMark"
		new_mark.custom_minimum_size.x = 22
		new_mark.add_theme_color_override("font_color", Color(1.0, 0.55, 0.3))
		row.add_child(new_mark)
		row.add_child(Fittings.chip(id, Fittings.ICON_SIZE))

		var fit_marks:= Fittings.fit_row(id, 20)
		fit_marks.custom_minimum_size.x = 64
		row.add_child(fit_marks)
		var pick:= _make_action(L.t("camp.fit.pick", { "grade": Fittings.grade_name(id), "name": Fittings.fitting_name(id), "text": Fittings.fitting_text(id) }), func():
			fit_selected = i
			fit_warned = ""
			_refresh_fittings(), not Fittings.is_junk(id))
		Grades.paint(pick, Fittings.grade_of(id))

		if Fittings.is_junk(id):
			pick.modulate.a = 0.6
		pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		pick.clip_text = list_columns > 1
		pick.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		pick.custom_minimum_size.x = 120


		if list_columns > 1:
			pick.text = L.t("camp.fit.pick_two", { "grade": Fittings.grade_name(id), "name": Fittings.fitting_name(id), "text": Fittings.fitting_text(id) })
			pick.add_theme_font_size_override("font_size", UI.fs(13))
			pick.add_theme_constant_override("line_spacing", -3)
			pick.alignment = HORIZONTAL_ALIGNMENT_LEFT
		pick.tooltip_text = L.t("camp.fit.pick_tip", { "name": Fittings.fitting_name(id), "grade": Fittings.grade_name(id), "text": Fittings.fitting_text(id) })
		if i == fit_selected:
			pick.add_theme_color_override("font_color", GOLD_COLOR)
			pick.add_theme_color_override("font_hover_color", GOLD_COLOR)
		row.add_child(pick)
		var sell_button:= _make_action(L.t("camp.fit.sell", { "price": Fittings.sell_price(Run.fittings[i]), "mark": "★" if Market.is_premium(Market.FITTING, id) else "", "town": town_price_note(Market.FITTING, id) }), func():
			sell_fitting(i)
			fit_selected = -1
			_refresh_fittings(), true)
		if Market.is_premium(Market.FITTING, id):
			sell_button.tooltip_text = L.t("camp.gear.premium_tip", { "premium": Market.premium_name(Market.town()["premium"]) })
		_set_coin(sell_button, "gold")
		row.add_child(sell_button)
		if i == 0:
			fit_guide_row = row
			fit_guide_sell = sell_button
	_fill_fitted_list()





func _fill_pack_boxes(head: HBoxContainer, before: Control) -> void:
	var gear_open:= UI.make_button(L.t("camp.pack.gear_open"), hover_sound)
	gear_open.name = "PackGearOpen"
	gear_open.add_theme_font_size_override("font_size", UI.fs(14))
	gear_open.pressed.connect(func():
		fit_overlay.hide()
		_open_gear())
	head.add_child(gear_open)
	head.move_child(gear_open, before.get_index())
	var info_box:= ScrollContainer.new()
	info_box.name = "PackInfoBox"
	info_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	info_box.custom_minimum_size.y = STORE_INFO_HEIGHT
	var pack_info:= UI.make_label("", 13)
	pack_info.name = "PackInfo"
	pack_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pack_info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pack_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pack_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	pack_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pack_info.add_theme_color_override("font_color", GOLD_COLOR)
	info_box.add_child(pack_info)
	var pack_hint:= func():
		if is_instance_valid(pack_info):
			pack_info.text = L.t("sell458.hint.camp") if not shop_here() else L.t("camp.store.note.sell_short")
	SellView.fill(self, fit_box, pack_info, _refresh_fittings, pack_hint, false)
	fit_box.add_child(info_box)
	pack_hint.call()





const FIT_COLUMN_GAP:= 24.0
const FIT_OWNER_LINE:= 26.0
const FIT_TWO_RATIO:= 0.5


func _fill_fit_picking() -> void:
	var chosen: String = Run.fittings[fit_selected]

	var pick_head:= HBoxContainer.new()
	pick_head.name = "FitPickHead"
	pick_head.add_theme_constant_override("separation", 10)
	fit_box.add_child(pick_head)
	pick_head.add_child(Fittings.chip(chosen, Fittings.ICON_SIZE))
	var pick_label:= UI.make_label(L.t("camp.fit.fitting", { "name": Fittings.fitting_name(chosen) }), 24)
	Grades.paint(pick_label, Fittings.grade_of(chosen))
	pick_head.add_child(pick_label)
	var pick_note:= UI.make_label(Settings.guide_t("camp.fit.pick_card_note", { "slots": (L.t("camp.fit.slots2") if fit_slots() == 2 else L.t("camp.fit.slots1")) }, guide_mark("fit")), 14)
	pick_note.add_theme_color_override("font_color", SUB_COLOR)
	pick_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pick_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pick_head.add_child(pick_note)
	var repick:= _make_action(L.t("camp.rest_pick.again_short"), func():
		fit_selected = -1
		fit_warned = ""
		_refresh_fittings(), true)
	repick.name = "FitRepick"
	pick_head.add_child(repick)
	if fit_warned != "":

		_add_overwrite_choice(chosen)

	var most_cards: int = 1
	for merc in Battle.party:
		most_cards = maxi(most_cards, merc.cards.size())
	var used_height: float = 140.0 + (56.0 if fit_warned != "" else 0.0)
	var per_merc: float = (get_viewport_rect().size.y - used_height) / maxi(Battle.party.size(), 1) - 8.0
	var by_height: float = (per_merc - FIT_SLOTS_HEIGHT - 2.0) / CardView.SIZE.y
	var by_width: float = ((get_viewport_rect().size.x - 32.0 - 198.0) / most_cards - 6.0) / CardView.SIZE.x
	fit_card_ratio = clampf(minf(minf(by_height, by_width), FIT_CARD_RATIO), 0.28, FIT_CARD_RATIO)

	var rows_two: int = ceili(Battle.party.size() / 2.0)
	var column_width: float = (get_viewport_rect().size.x - 32.0 - FIT_COLUMN_GAP) / 2.0
	var two_height: float = ((get_viewport_rect().size.y - used_height) / maxi(rows_two, 1) - 8.0 - FIT_OWNER_LINE - FIT_SLOTS_HEIGHT - 2.0) / CardView.SIZE.y
	var two_width: float = ((column_width - 4.0) / most_cards - 6.0) / CardView.SIZE.x
	var two_ratio: float = clampf(minf(two_height, two_width), 0.28, FIT_TWO_RATIO)
	if Battle.party.size() >= 4 and two_ratio > fit_card_ratio + 0.04:
		fit_card_ratio = two_ratio
		var grid:= GridContainer.new()
		grid.name = "FitTwoColumns"
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", FIT_COLUMN_GAP)
		grid.add_theme_constant_override("v_separation", 6)
		fit_box.add_child(grid)
		for merc in Battle.party:
			var cell:= VBoxContainer.new()
			cell.custom_minimum_size.x = column_width
			cell.add_theme_constant_override("separation", 2)
			grid.add_child(cell)
			var owner_line:= HBoxContainer.new()
			owner_line.add_theme_constant_override("separation", 6)
			owner_line.custom_minimum_size.y = FIT_OWNER_LINE
			cell.add_child(owner_line)
			var small_face:= TextureRect.new()
			small_face.texture = merc.image
			small_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			small_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			small_face.custom_minimum_size = Vector2(24, 26)
			owner_line.add_child(small_face)
			var owner_name:= UI.make_label(MercTypes.shown_name(merc.display_name), 15)
			owner_line.add_child(owner_name)
			owner_line.add_child(UI.make_job_line(merc.job_name, merc.tier, 12, SUB_COLOR))
			var flow:= HFlowContainer.new()
			flow.custom_minimum_size.x = column_width
			flow.add_theme_constant_override("h_separation", 6)
			flow.add_theme_constant_override("v_separation", 4)
			cell.add_child(flow)
			for card_path in merc.cards:
				flow.add_child(_make_fit_card(merc, card_path, chosen))
		return
	for merc in Battle.party:
		var line:= HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		fit_box.add_child(line)

		var owner_box:= HBoxContainer.new()
		owner_box.custom_minimum_size.x = 190
		owner_box.add_theme_constant_override("separation", 6)
		line.add_child(owner_box)
		var face:= TextureRect.new()
		face.texture = merc.image
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(52, 60)
		owner_box.add_child(face)
		var owner_text:= VBoxContainer.new()
		owner_text.alignment = BoxContainer.ALIGNMENT_CENTER
		owner_text.add_theme_constant_override("separation", 0)
		owner_box.add_child(owner_text)
		var owner_label:= UI.make_label(MercTypes.shown_name(merc.display_name), 16)
		owner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		owner_text.add_child(owner_label)
		owner_text.add_child(UI.make_job_line(merc.job_name, merc.tier, 12, SUB_COLOR))

		var row:= HFlowContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("h_separation", 6)
		row.add_theme_constant_override("v_separation", 4)
		line.add_child(row)
		for card_path in merc.cards:
			row.add_child(_make_fit_card(merc, card_path, chosen))




func _fill_fitted_list() -> void:
	var entries:= []
	var count:= 0
	for merc in Battle.party:
		for card_path in merc.cards:
			var ids:= fittings_on(merc, card_path)
			if not ids.is_empty():
				entries.append([merc, (load(card_path) as CardData).shown_name(), ids])
				count += ids.size()
	var heading:= _make_heading(L.t("camp.fit.fitted_head", { "count": count }) if count > 0 else L.t("camp.fit.fitted_none"))
	heading.name = "FittedHeading"
	fit_box.add_child(heading)
	var flow:= HFlowContainer.new()
	flow.name = "FittedList"
	flow.add_theme_constant_override("h_separation", 22)
	flow.add_theme_constant_override("v_separation", 6)
	fit_box.add_child(flow)
	for entry in entries:
		var merc: Merc = entry[0]
		var ids: Array = entry[2]
		var line:= HBoxContainer.new()
		line.add_theme_constant_override("separation", 4)
		for id in ids:
			line.add_child(Fittings.chip(id, Fittings.ICON_SIZE))
		var label:= UI.make_label(L.t("camp.fit.fitted_line", { "name": MercTypes.shown_name(merc.display_name), "card": entry[1], "list": L.t("camp.pack.sep").join(ids.map(func(id): return Fittings.fitting_name(id))) }), 15)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		Grades.paint(label, Fittings.grade_of(ids[0]))
		line.add_child(label)
		line.custom_minimum_size.x = 380
		line.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		flow.add_child(line)






func _make_fit_card(merc: Merc, card_path: String, chosen: String) -> Control:
	var base:= load(card_path) as CardData
	var reason:= L.t("dead452.block.fit") if merc.undead else Fittings.blocked_reason(chosen, base, fittings_on(merc, card_path))
	if reason == "":
		reason = Fittings.merc_blocked_reason(chosen, merc)
	var now: CardData = merc.card_data(card_path)
	var shown_damage:= merc.card_damage(now) + merc.weapon_stat("damage") + merc.bonus_damage if now.damage > 0 else -1
	var shown_block:= func(value: int) -> int: return now.scaled(value, merc.card_tier()) + merc.weapon_stat("block")
	var small:= CardView.make_small(now, merc.card_tier(), fit_card_ratio, shown_damage, shown_block)
	small.mouse_filter = Control.MOUSE_FILTER_STOP
	var tile:= VBoxContainer.new()
	tile.name = "FitTile"
	tile.add_theme_constant_override("separation", 2)
	tile.add_child(small)
	var width: float = CardView.SIZE.x * fit_card_ratio
	var ids:= fittings_on(merc, card_path)
	var slots_row:= HBoxContainer.new()
	slots_row.name = "FitSlots"
	slots_row.add_theme_constant_override("separation", 3)
	tile.add_child(slots_row)
	var chip_size:= 30
	for id in ids:
		var chip:= Fittings.chip(id, chip_size)
		chip.tooltip_text = "%s: %s" % [Fittings.fitting_name(id), Fittings.text_on(now, id)]
		slots_row.add_child(chip)

	var ghost: TextureRect = null
	if reason == "" and ids.size() < card_fit_slots(merc, card_path):
		var empty:= PanelContainer.new()
		empty.name = "FitEmptySlot"
		empty.custom_minimum_size = Vector2(chip_size, chip_size)
		var empty_style:= StyleBoxFlat.new()
		empty_style.bg_color = Color(0, 0, 0, 0.25)
		empty_style.border_color = Color(0.5, 0.5, 0.55, 0.6)
		empty_style.set_border_width_all(1)
		empty_style.set_corner_radius_all(4)
		empty.add_theme_stylebox_override("panel", empty_style)
		empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ghost = TextureRect.new()
		ghost.texture = Icons.texture(chosen)
		ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ghost.modulate.a = 0.45
		ghost.visible = false
		ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		empty.add_child(ghost)
		slots_row.add_child(empty)
	var count_label:= UI.make_label(L.t("camp.fit.count", { "count": ids.size(), "slots": card_fit_slots(merc, card_path) }), 12)
	count_label.tooltip_text = L.t("camp.fit.count_tip", { "count": ids.size(), "slots": card_fit_slots(merc, card_path) })
	count_label.mouse_filter = Control.MOUSE_FILTER_PASS
	count_label.add_theme_color_override("font_color", SUB_COLOR if ids.size() < card_fit_slots(merc, card_path) else Color(1.0, 0.7, 0.45))
	slots_row.add_child(count_label)
	slots_row.custom_minimum_size.y = FIT_SLOTS_HEIGHT
	if reason != "":
		small.modulate = Color(0.45, 0.45, 0.5)
		small.tooltip_text = L.t("camp.fit.cant_tip", { "card": base.shown_name(), "reason": reason })


		var why:= UI.make_label(_short_fit_reason(reason, now), 11)
		why.name = "FitBlocked"
		why.add_theme_color_override("font_color", Color(0.75, 0.6, 0.55))
		why.clip_text = true
		why.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		why.custom_minimum_size.x = maxf(width - ids.size() * (chip_size + 3), 24.0)
		why.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		why.tooltip_text = reason
		why.mouse_filter = Control.MOUSE_FILTER_PASS
		count_label.hide()
		slots_row.add_child(why)
		return tile
	small.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	small.set_meta("touch_own", true)
	small.mouse_entered.connect(func():
		if Settings.touch_mode():
			return
		if ghost != null:
			ghost.visible = true
		_show_fit_preview(small, merc, card_path, chosen))
	small.mouse_exited.connect(func():
		if Settings.touch_mode():
			return
		if ghost != null and is_instance_valid(ghost):
			ghost.visible = false
		_hide_card_zoom())
	small.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if Settings.touch_mode():
				touch_fit_tap(small, merc, card_path, chosen, ghost)
				return
			_hide_card_zoom()
			_on_fit_pressed(merc, card_path))
	return tile




const TOUCH_DOUBLE_TAP:= 0.4

var touch_fit:= {}



func touch_fit_tap(small: Control, merc: Merc, card_path: String, chosen: String, ghost: Control = null) -> void:
	var key:= "%d|%s|%s" % [merc.get_instance_id(), card_path, chosen]
	var now:= Time.get_ticks_msec()
	if not touch_fit.is_empty() and touch_fit["key"] == key and now - int(touch_fit["at"]) <= int(TOUCH_DOUBLE_TAP * 1000.0):
		touch_fit_clear()
		_on_fit_pressed(merc, card_path)
		return
	touch_fit_clear()
	touch_fit = { "small": small, "key": key, "at": now, "ghost": ghost }
	if ghost != null and is_instance_valid(ghost):
		ghost.visible = true
	_show_fit_preview(small, merc, card_path, chosen)
	_touch_fit_frame(small, true)

	if card_zoom != null and is_instance_valid(card_zoom):
		var hint:= UI.make_label(L.t("camp.fit.touch_hint"), 16)
		hint.name = "FitTouchHint"
		hint.add_theme_color_override("font_color", GOLD_COLOR)
		hint.add_theme_constant_override("outline_size", 4)
		hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		var below:= 0.0
		for child in card_zoom.get_children():
			if child is Control:
				below = maxf(below, (child as Control).position.y + (child as Control).get_combined_minimum_size().y)
		hint.position = Vector2(0, below + 4.0)
		card_zoom.add_child(hint)



func touch_fit_clear() -> void:
	if touch_fit.is_empty():
		return
	var small = touch_fit.get("small")
	if small != null and is_instance_valid(small):
		_touch_fit_frame(small, false)
	var ghost = touch_fit.get("ghost")
	if ghost != null and is_instance_valid(ghost):
		ghost.visible = false
	touch_fit = {}
	_hide_card_zoom()



func _touch_fit_frame(small: Control, on: bool) -> void:
	var old:= small.get_node_or_null("TouchFitFrame")
	if old != null:
		small.remove_child(old)
		old.queue_free()
	if not on:
		return
	var frame:= Panel.new()
	frame.name = "TouchFitFrame"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color.TRANSPARENT
	style.border_color = GOLD_COLOR
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	frame.add_theme_stylebox_override("panel", style)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.position = Vector2(-3, -3)
	frame.size = small.size + Vector2(6, 6)
	small.add_child(frame)



func _touch_fit_background(event: InputEvent) -> void:
	if Settings.touch_mode() and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		touch_fit_clear()




func _short_fit_reason(reason: String, card: CardData = null) -> String:

	if reason == L.t("fitting.block.pin"):
		return L.t("camp.fit_short.pin_lasting" if card != null and card.lasting else "camp.fit_short.pin_exhaust")

	for id in ["damage", "block", "ranged", "target", "short_reach", "single", "multi", "x", "exhaust", "costly", "technique", "unplayable", "junk"]:
		if reason == L.t("fitting.block." + id):
			return L.t("camp.fit_short." + id)
	return reason



func fit_result(merc: Merc, card_path: String, chosen: String, which: int = 0) -> CardData:
	var base:= load(card_path) as CardData
	if can_fit_second(merc, card_path):
		return Fittings.applied(Fittings.applied(base, merc.fitting_on(card_path)), chosen)
	if which == 1 and merc.second_fitting_on(card_path) != "":
		return Fittings.applied(Fittings.applied(base, merc.fitting_on(card_path)), chosen)
	return Fittings.applied(Fittings.applied(base, chosen), merc.second_fitting_on(card_path))



func _show_fit_preview(small: Control, merc: Merc, card_path: String, chosen: String) -> void:
	_hide_card_zoom()

	small.tooltip_text = ""

	var now: CardData = merc.card_data(card_path)
	var after:= fit_result(merc, card_path, chosen)
	var zoomed:= CardView.SIZE * INFO_ZOOM
	var gap:= 34.0
	card_zoom = Control.new()
	card_zoom.name = "FitPreview"
	card_zoom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_zoom.z_index = 30
	add_child(card_zoom)
	for side in [[now, 0.0, "camp.fit.before"], [after, zoomed.x + gap, "camp.fit.after"]]:
		var card: CardData = side[0]
		var face:= _fit_face(merc, card)
		var big:= CardView.make(card, merc.card_tier(), "", face[0], face[1])
		big.name = "FitBefore" if side[2] == "camp.fit.before" else "FitAfter"
		big.mouse_filter = Control.MOUSE_FILTER_IGNORE
		big.size = CardView.SIZE
		big.scale = Vector2(INFO_ZOOM, INFO_ZOOM)
		big.position = Vector2(side[1], 20)
		card_zoom.add_child(big)
		var head:= UI.make_label(L.t(side[2]), 14)
		head.position = Vector2(side[1], 0)
		head.custom_minimum_size.x = zoomed.x
		head.add_theme_color_override("font_color", SUB_COLOR if side[2] == "camp.fit.before" else CardView.UP_COLOR)
		card_zoom.add_child(head)
	var arrow:= UI.make_label("→", 26)
	arrow.position = Vector2(zoomed.x + 4, 20 + zoomed.y / 2 - 18)
	arrow.custom_minimum_size.x = gap - 8
	arrow.add_theme_color_override("font_color", CardView.UP_COLOR)
	card_zoom.add_child(arrow)

	var note:= PanelContainer.new()
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var note_style:= StyleBoxFlat.new()
	note_style.bg_color = Color(0.088, 0.069, 0.054)
	note_style.border_color = GOLD_COLOR
	note_style.set_border_width_all(1)
	note_style.set_content_margin_all(6)
	note.add_theme_stylebox_override("panel", note_style)
	var note_box:= VBoxContainer.new()
	note_box.add_theme_constant_override("separation", 2)
	note.add_child(note_box)
	var width:= zoomed.x * 2 + gap - 12
	var add_line:= func(text: String, color: Color) -> void:
		var label:= UI.make_label(text, 14)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = width
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.add_theme_color_override("font_color", color)
		note_box.add_child(label)
	add_line.call(L.t("camp.fit.result_tag", { "name": Fittings.fitting_name(chosen), "tag": Fittings.tag(chosen), "text": Fittings.fitting_text(chosen) }), Color.WHITE)
	var changes:= Fittings.diff_lines(now, after, merc.tier)
	if after.cost_cut > now.cost_cut:
		changes.erase(L.tn("fitting.total.cost_cut", after.cost_cut - now.cost_cut))
		changes.append(L.t("camp.fit.cost", { "before": maxi(now.cost - now.cost_cut, 0), "after": maxi(after.cost - after.cost_cut, 0) }))
	if chosen != "keepsake_cord" and Fittings.wasted(now, after):
		add_line.call(L.t("camp.fit.wasted"), Color(1.0, 0.6, 0.42))
	elif not changes.is_empty():
		add_line.call(L.t("camp.fit.changes", { "list": L.t("camp.sep").join(changes) }), CardView.UP_COLOR)
	if chosen == "keepsake_cord":
		add_line.call(L.t("camp.fit.keepsake_copy", { "card": now.shown_name() }), CardView.UP_COLOR)

	var olds:= fittings_on(merc, card_path)
	if not olds.is_empty() and olds.size() >= card_fit_slots(merc, card_path):
		if olds.size() >= 2:
			add_line.call(L.t("camp.fit.overwrite_one_of", { "first": Fittings.fitting_name(olds[0]), "second": Fittings.fitting_name(olds[1]) }), Color(1.0, 0.7, 0.45))
		else:
			add_line.call(L.t("camp.fit.overwrite", { "name": Fittings.fitting_name(olds[0]) }), Color(1.0, 0.7, 0.45))
	note.position = Vector2(0, 20 + zoomed.y + 6)
	card_zoom.add_child(note)

	var rect:= small.get_global_rect()
	var total_width: float = zoomed.x * 2 + gap
	var total_height: float = 20 + zoomed.y + 6 + 100.0
	var x: float = rect.end.x + 10
	if x + total_width > size.x - 8:
		x = rect.position.x - total_width - 10

	var top_limit:= 8.0
	if fit_overlay != null:
		for node in fit_overlay.find_children("*", "Button", true, false):
			var button:= node as Button
			if button.is_visible_in_tree() and button.get_global_rect().position.y < 140.0 and button.get_global_rect().size.x > 0:
				top_limit = maxf(top_limit, button.get_global_rect().end.y + 6.0)
	card_zoom.global_position = Vector2(clampf(x, 8.0, maxf(size.x - total_width - 8.0, 8.0)), clampf(rect.get_center().y - total_height / 2, top_limit, maxf(size.y - total_height - 8.0, top_limit)))



func _fit_face(merc: Merc, card: CardData) -> Array:
	var damage_times:= (card.fit_power / 100.0 if card.fit_power > 0 else 1.0) * (card.power_damage / 100.0 if card.power_damage > 0 else 1.0) \
		* (card.wide_percent / 100.0 if card.wide_percent > 0 else 1.0)
	var block_times:= (card.fit_power / 100.0 if card.fit_power > 0 else 1.0) * (card.power_block / 100.0 if card.power_block > 0 else 1.0)
	var shown_damage:= int((merc.card_damage(card) + merc.weapon_stat("damage") + merc.bonus_damage + card.scaled(card.fit_damage, merc.card_tier())) * damage_times) if card.damage > 0 else -1
	var shown_block:= func(value: int) -> int: return ceili((card.scaled(value, merc.card_tier()) + merc.weapon_stat("block") + (card.scaled(card.fit_block, merc.card_tier()) if value == CardView.block_of(card) else 0)) * block_times)
	return [shown_damage, shown_block]





var fit_card_ratio:= FIT_CARD_RATIO
var fit_target: Array = []
func _on_fit_pressed(merc: Merc, card_path: String) -> void:
	var olds:= fittings_on(merc, card_path)
	if olds.size() < card_fit_slots(merc, card_path):
		fit_warned = ""
		if fit(merc, card_path, fit_selected):
			fit_selected = -1
		_refresh_fittings()
		return
	if olds.size() >= 2:
		fit_warned = "%s|%s" % [merc.display_name, card_path]
		fit_target = [merc, card_path]
		_refresh_fittings()
		return
	_ask_overwrite(merc, card_path, 0)



func _ask_overwrite(merc: Merc, card_path: String, which: int) -> void:
	var olds:= fittings_on(merc, card_path)
	var chosen: String = Run.fittings[fit_selected]
	var card_name: String = (load(card_path) as CardData).shown_name()
	ask_confirm(L.t("camp.fit.overwrite_title"), [L.t("camp.fit.overwrite_line", { "name": MercTypes.shown_name(merc.display_name), "card": card_name, "old": Fittings.fitting_name(olds[mini(which, olds.size() - 1)]), "new": Fittings.fitting_name(chosen) })], L.t("camp.yes"), func():
		fit_warned = ""
		fit_target = []
		if fit(merc, card_path, fit_selected, which):
			fit_selected = -1
		_refresh_fittings())



func _add_overwrite_choice(chosen: String) -> void:
	if fit_target.size() < 2:
		return
	var merc: Merc = fit_target[0]
	var card_path: String = fit_target[1]
	var olds:= fittings_on(merc, card_path)
	var row:= HBoxContainer.new()
	row.name = "FitOverwriteChoice"
	row.add_theme_constant_override("separation", 10)
	fit_box.add_child(row)
	var ask:= UI.make_label(L.t("camp.fit.which", { "name": MercTypes.shown_name(merc.display_name), "card": (load(card_path) as CardData).shown_name(), "new": Fittings.fitting_name(chosen) }), 16)
	ask.add_theme_color_override("font_color", Color(1.0, 0.7, 0.45))
	row.add_child(ask)
	for which in olds.size():
		var button:= _make_action(L.t("camp.fit.replace", { "name": Fittings.fitting_name(olds[which]) }), _ask_overwrite.bind(merc, card_path, which), true)
		button.icon = Icons.texture(olds[which])
		button.expand_icon = false
		button.add_theme_constant_override("icon_max_width", 24)
		row.add_child(button)
	var cancel:= _make_action(L.t("camp.cancel"), func():
		fit_warned = ""
		fit_target = []
		_refresh_fittings(), true)
	row.add_child(cancel)





const REPAIR_BUTTON_WIDTH:= 200

const REPAIR_LOW_COLOR:= Color(1.0, 0.68, 0.4)



func _set_rich_button_text(button: Button, text: String, font_size: int = 14) -> void:
	button.text = ""
	var label: RichTextLabel = button.get_node_or_null("RichText")
	if label == null:
		label = Icons.rich_label("", font_size, Color.WHITE, true, font_size + 2)
		label.name = "RichText"
		label.fit_content = false
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		button.add_child(label)
	label.text = "[center]%s[/center]" % Icons.rich(text, font_size + 2, true)
	label.modulate.a = 0.5 if button.disabled else 1.0



func _refresh_repair() -> void:
	if repair_button == null:
		return
	var full:= Repair.full_here()
	var whole:= Repair.needed(Battle.party, full)
	var steps:= Repair.affordable(Battle.party, full)
	var price:= Repair.total(steps)
	var reason:= Repair.block_reason()
	var lost_any: bool = Battle.party.any(func(merc: Merc) -> bool: return merc.lost_armor() > 0)
	var text:= ""
	if reason != "":
		text = L.t("camp.repair.oath")
	elif not lost_any:
		text = L.t("camp.repair.full")
	elif whole <= 0:
		text = L.t("camp.repair.done")
	elif steps.is_empty():
		text = L.t("camp.repair.poor")
	elif price < whole:
		text = L.t("camp.repair.partial", { "price": price })
	else:
		text = L.t("camp.repair.all", { "price": price })
	repair_button.disabled = reason != "" or steps.is_empty()

	var settled: bool = reason != "" or not lost_any or whole <= 0
	repair_button.flat = settled
	repair_button.focus_mode = Control.FOCUS_NONE
	repair_button.mouse_default_cursor_shape = Control.CURSOR_ARROW if settled else Control.CURSOR_POINTING_HAND
	_set_rich_button_text(repair_button, text)

	var repair_font: Font = repair_button.get_theme_font("font")
	repair_button.custom_minimum_size.x = maxf(REPAIR_BUTTON_WIDTH, repair_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.FONT_MIN).x + 28.0)
	var shown_label: RichTextLabel = repair_button.get_node_or_null("RichText")
	if shown_label != null and settled:
		shown_label.modulate = Color(0.75, 0.82, 0.75, 0.85) if reason == "" else Color(0.9, 0.75, 0.6, 0.85)
	elif shown_label != null:
		shown_label.modulate = Color(1, 1, 1, 0.5 if repair_button.disabled else 1.0)
	repair_button.tooltip_text = L.t("camp.repair.tip_head") + (Repair.tip_text(Battle.party, full) if lost_any else L.t("camp.repair.tip_none", { "unit": Repair.unit_text() }))

	var auto: int = Repair.depart_price(Battle.party, Run.interest_due() + wages_due())
	repair_note.visible = auto > 0
	repair_note.text = Icons.rich(L.t("camp.repair.auto", { "price": auto }), 14, true)
	repair_note.tooltip_text = L.t("camp.repair.auto_tip") + Repair.tip_text(Battle.party, Repair.full_here())
	repair_note.mouse_filter = Control.MOUSE_FILTER_PASS

	if Endless.active():
		repair_button.hide()
		repair_note.hide()



func _make_armor_number(merc: Merc, icon_size: int, number_size: int, clickable: bool) -> HBoxContainer:
	var full:= Repair.full_here()
	var text:= Repair.merc_tip(merc, full) if clickable else L.t("camp.stat.armor_short_tip")
	var row:= Icons.number("armor", L.t("camp.stat.armor"), merc.armor_text(), text, icon_size, number_size,
		REPAIR_LOW_COLOR if merc.lost_armor() > 0 else Color.WHITE)
	row.name = "Armor"
	if clickable and Repair.room(merc, full) > 0 and Repair.block_reason() == "":
		row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		row.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				row.accept_event()
				repair_merc(merc))
	return row



func repair_all() -> void:
	if Repair.repair(Battle.party, Repair.full_here()) > 0:
		Sfx.play("heal")
		Guide.did(self, "repair")
	_refresh()



func make_choice_deck_button(merc: Merc) -> Button:
	var button:= UI.make_button(L.t("map_screen.deck"), hover_sound)
	button.name = "ChoiceDeck"
	button.icon = Icons.texture("deck")
	button.add_theme_constant_override("icon_max_width", 24)
	button.add_theme_font_size_override("font_size", UI.fs(15))
	button.size_flags_horizontal = Control.SIZE_SHRINK_END
	button.tooltip_text = L.t("deck.choice_tip")
	button.pressed.connect(func(): DeckView.open(self, hover_sound, DeckView.BY_OWNER, merc))
	return button



func repair_merc(merc: Merc) -> void:
	if Repair.repair([merc], Repair.full_here()) > 0:
		Sfx.play("heal")
	else:
		Sfx.play("deny")
	_refresh()






func _add_combo_hire_line(box: Container, merc: Merc, font_size: int) -> void:
	var text:= Remake.combo_line_for(merc)
	if text == "":
		return
	var line:= Icons.line(Icons.chip("partner", L.t("remake.partner_title"), Remake.combo_tip(merc), font_size + 4), text, font_size, GOLD_COLOR)
	line.name = "ComboHire"
	line.tooltip_text = Remake.combo_tip(merc)
	box.add_child(line)




const COMBO_BADGE_INLINE:= 8


func _add_combo_badge(column: Container, card: CardData) -> void:
	var keys:= Remake.partners_of(card)

	if keys.is_empty() or not Remake.combos_on:
		return
	var marks: Array = []
	for key in keys:
		for line in Remake.lines_of_key(key):
			if MercTypes.LINE_ICONS.has(line) and marks.size() < 3:
				marks.append(Icons.chip(MercTypes.LINE_ICONS[line], Remake.key_long_name(key), "", 16))


	var said:= L.t("remake.combo_badge", { "who": Remake.keys_badge_text(keys).replace("の系統", "") })
	var marks_row:= HBoxContainer.new()
	marks_row.alignment = BoxContainer.ALIGNMENT_CENTER
	marks_row.add_theme_constant_override("separation", 3)
	marks_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for mark in marks:
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marks_row.add_child(mark)
	var row: BoxContainer = marks_row
	if said.length() > COMBO_BADGE_INLINE:
		row = VBoxContainer.new()
		row.add_theme_constant_override("separation", 0)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(marks_row)
	row.name = "ComboBadge"
	var text:= UI.make_label(said, 13)
	text.name = "ComboBadgeText"
	text.add_theme_color_override("font_color", GOLD_COLOR)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.custom_minimum_size.x = 10
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	column.add_child(row)



var combo_glow_row: HBoxContainer

var combo_glowing: Array = []


func _make_combo_glow_row(box: Container) -> void:
	combo_glow_row = HBoxContainer.new()
	combo_glow_row.name = "ComboGlowRow"
	combo_glow_row.alignment = BoxContainer.ALIGNMENT_CENTER
	combo_glow_row.add_theme_constant_override("separation", 6)
	combo_glow_row.custom_minimum_size.y = 0
	combo_glow_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combo_glow_card = null
	box.add_child(combo_glow_row)




var combo_glow_card: CardData = null


func _show_combo_glow(card: CardData, merc: Merc) -> void:
	if combo_glow_row == null or not is_instance_valid(combo_glow_row):
		return
	combo_glow_row.modulate.a = 1.0
	if card == combo_glow_card and combo_glow_row.get_child_count() > 0:
		combo_glowing = Remake.glow_targets(card, merc)
		return
	combo_glow_card = card

	combo_glow_row.custom_minimum_size.y = maxf(combo_glow_row.custom_minimum_size.y, combo_glow_row.size.y)
	for child in combo_glow_row.get_children():
		child.queue_free()
	combo_glowing = Remake.glow_targets(card, merc)
	if combo_glowing.is_empty():
		return
	var head:= UI.make_label(L.t("remake.glow_head"), 13)
	head.add_theme_color_override("font_color", GOLD_COLOR)
	combo_glow_row.add_child(head)
	for card_path in combo_glowing.slice(0, 6):
		var frame:= PanelContainer.new()
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0, 0, 0, 0)
		style.border_color = Color(GOLD_COLOR, 0.8)
		style.set_border_width_all(1)
		style.set_corner_radius_all(6)
		frame.add_theme_stylebox_override("panel", style)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(CardView.make_small(load(card_path) as CardData, merc.card_tier(), 0.32))
		combo_glow_row.add_child(frame)


func _hide_combo_glow() -> void:
	combo_glowing = []
	if combo_glow_row != null and is_instance_valid(combo_glow_row):
		combo_glow_row.modulate.a = 0.0



# 鍵の掛かった軍資金箱：逸品の装備 3つ・逸品の備品 3つから 1つずつ選ぶ
var chest_gear_pick:= -1
var chest_supply_pick:= -1
func _ask_war_chest() -> void:
	if Run.chest_gear_offers.is_empty() and Run.chest_supply_offers.is_empty():
		return
	if confirm_overlay != null and is_instance_valid(confirm_overlay):
		if not confirm_overlay.tree_exited.is_connected(_ask_war_chest):
			confirm_overlay.tree_exited.connect(_ask_war_chest, CONNECT_ONE_SHOT)
		return
	_build_war_chest_popup()


func _build_war_chest_popup() -> void:
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = "WarChest"
	confirm_overlay.color = Color(0, 0, 0, 0.8)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.13, 0.1)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UI.make_title(L.t("camp.war_chest.title"), 24))
	var rows: Array = []
	if not Run.chest_gear_offers.is_empty():
		rows.append(["gear", L.t("camp.war_chest.pick_gear"), Run.chest_gear_offers])
	if not Run.chest_supply_offers.is_empty():
		rows.append(["supply", L.t("camp.war_chest.pick_supply"), Run.chest_supply_offers])
	for row_info in rows:
		box.add_child(_make_heading(row_info[1]))
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		for i in row_info[2].size():
			var id: String = row_info[2][i]
			var gear: bool = String(row_info[0]) == "gear"
			var picked: bool = (chest_gear_pick if gear else chest_supply_pick) == i
			var button:= UI.make_button("", hover_sound)
			button.name = ("ChestGear_%d" if gear else "ChestSupply_%d") % i
			button.custom_minimum_size = Vector2(300, 130)
			button.focus_mode = Control.FOCUS_NONE
			button.modulate = Color(1.15, 1.05, 0.75) if picked else Color.WHITE
			var column:= VBoxContainer.new()
			column.set_anchors_preset(Control.PRESET_FULL_RECT)
			column.alignment = BoxContainer.ALIGNMENT_CENTER
			column.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(column)
			var head:= HBoxContainer.new()
			head.alignment = BoxContainer.ALIGNMENT_CENTER
			head.add_theme_constant_override("separation", 8)
			head.mouse_filter = Control.MOUSE_FILTER_IGNORE
			column.add_child(head)
			if gear:
				var icon:= TextureRect.new()
				icon.texture = Equipment.icon(id)
				icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon.custom_minimum_size = Vector2(34, 34)
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				head.add_child(icon)
			else:
				var chip:= Supplies.chip(id, 34)
				chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
				head.add_child(chip)
			var name_label:= UI.make_label(Equipment.item_name(id) if gear else Supplies.supply_name(id), 17)
			name_label.add_theme_color_override("font_color", GOLD_COLOR if picked else Color.WHITE)
			name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			head.add_child(name_label)
			var text:= UI.make_label(Equipment.short_effect(id) if gear else Supplies.text_of(id), 13)
			text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			text.custom_minimum_size.x = 280
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			text.mouse_filter = Control.MOUSE_FILTER_IGNORE
			column.add_child(text)
			button.tooltip_text = Equipment.item_name(id) if gear else Supplies.describe(id)
			var index: int = i
			button.pressed.connect(func():
				if gear:
					chest_gear_pick = index
				else:
					chest_supply_pick = index
				Sfx.play("select")
				close_confirm()
				_build_war_chest_popup())
			row.add_child(button)
	var ready: bool = (Run.chest_gear_offers.is_empty() or chest_gear_pick >= 0) and (Run.chest_supply_offers.is_empty() or chest_supply_pick >= 0)
	var take:= _make_action(L.t("camp.war_chest.take"), _take_war_chest, ready)
	take.name = "ChestTake"
	box.add_child(take)


func _take_war_chest() -> void:
	if chest_gear_pick >= 0 and chest_gear_pick < Run.chest_gear_offers.size():
		Run.stash.append(Run.chest_gear_offers[chest_gear_pick])
	if chest_supply_pick >= 0 and chest_supply_pick < Run.chest_supply_offers.size():
		Supplies.gain(Run.chest_supply_offers[chest_supply_pick])
	Run.chest_gear_offers = []
	Run.chest_supply_offers = []
	chest_gear_pick = -1
	chest_supply_pick = -1
	Sfx.play("supply")
	close_confirm()
	SaveGame.save("camp")
	_refresh()


func _ask_boss_rare() -> void:
	if Run.rare_offers.is_empty():
		return
	if confirm_overlay != null and is_instance_valid(confirm_overlay):
		if not confirm_overlay.tree_exited.is_connected(_ask_boss_rare):
			confirm_overlay.tree_exited.connect(_ask_boss_rare, CONNECT_ONE_SHOT)
		return
	confirm_overlay = ColorRect.new()
	confirm_overlay.name = "BossRare"
	confirm_overlay.color = Color(0, 0, 0, 0.8)
	confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.z_index = 55
	UI.mark_modal(confirm_overlay)
	add_child(confirm_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	confirm_overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.13, 0.1)
	style.border_color = GOLD_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UI.make_title(L.t("remake.boss_rare.title"), 24))
	var note:= UI.make_label(L.t("remake.boss_rare.note"), 15)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 860
	note.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(note)

	var rare_deck:= UI.make_button(L.t("map_screen.deck"), hover_sound)
	rare_deck.name = "ChoiceDeck"
	rare_deck.icon = Icons.texture("deck")
	rare_deck.add_theme_constant_override("icon_max_width", 24)
	rare_deck.add_theme_font_size_override("font_size", UI.fs(15))
	rare_deck.size_flags_horizontal = Control.SIZE_SHRINK_END
	rare_deck.tooltip_text = L.t("deck.choice_tip")
	rare_deck.pressed.connect(func(): DeckView.open(self, hover_sound).z_index = 60)
	box.add_child(rare_deck)
	var row:= HBoxContainer.new()
	row.name = "BossRareRow"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	for i in Run.rare_offers.size():
		var offer: Dictionary = Run.rare_offers[i]
		var merc_index: int = int(offer.get("merc", -1))
		if merc_index < 0 or merc_index >= Battle.party.size() or not ResourceLoader.exists(Paths.card_path(offer["card"])):
			continue
		var merc: Merc = Battle.party[merc_index]
		var column:= VBoxContainer.new()
		column.name = "BossRare%d" % i
		column.add_theme_constant_override("separation", 6)
		column.custom_minimum_size.x = 190
		row.add_child(column)

		var who:= HBoxContainer.new()
		who.alignment = BoxContainer.ALIGNMENT_CENTER
		who.add_theme_constant_override("separation", 6)
		column.add_child(who)
		var face:= TextureRect.new()
		face.texture = merc.image
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(40, 48)
		who.add_child(face)
		var name_label:= UI.make_label(L.t("remake.boss_rare.owner", { "name": MercTypes.shown_name(merc.display_name), "tier": merc.tier }), 14)
		name_label.clip_text = true
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_label.custom_minimum_size.x = 130
		UI.fit_text(name_label, 14, 11)
		who.add_child(name_label)
		var card:= load(Paths.card_path(offer["card"])) as CardData
		var card_face:= CardView.make(card, merc.card_tier())
		card_face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		column.add_child(card_face)
		var pick:= UI.make_button(L.t("remake.boss_rare.pick"), hover_sound)
		pick.name = "BossRarePick"
		pick.custom_minimum_size = Vector2(0, 40)
		pick.pressed.connect(take_boss_rare.bind(i))
		column.add_child(pick)
	var skip:= UI.make_button(L.t("remake.boss_rare.skip"), hover_sound)
	skip.name = "BossRareSkip"
	skip.custom_minimum_size = Vector2(220, 40)
	skip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	skip.pressed.connect(skip_boss_rare)
	box.add_child(skip)



func take_boss_rare(index: int) -> void:
	var offer: Dictionary = Run.rare_offers[index] if index >= 0 and index < Run.rare_offers.size() else {}
	if not Remake.take_boss_rare(index):
		return
	Sfx.play("supply_rare")
	var merc: Merc = Battle.party[int(offer["merc"])]
	var card:= load(Paths.card_path(offer["card"])) as CardData
	_close_boss_rare()
	_refresh()
	SaveGame.save("camp")
	_toast_boss_rare(L.t("remake.boss_rare.taken", { "name": MercTypes.shown_name(merc.display_name), "card": card.shown_name() }))



func skip_boss_rare() -> void:
	Remake.skip_boss_rares()
	Sfx.play("close")
	_close_boss_rare()
	SaveGame.save("camp")


func _close_boss_rare() -> void:
	if confirm_overlay != null and is_instance_valid(confirm_overlay) and confirm_overlay.name == "BossRare":
		confirm_overlay.queue_free()
		confirm_overlay = null


func _toast_boss_rare(text: String) -> void:
	if info_label != null and is_instance_valid(info_label):
		_set_info_text(text)



func _on_child_for_header(node: Node) -> void:
	if node == store_overlay or String(node.name) == "Store":
		if store_header == null:
			_dress_store_header.call_deferred(node)


func _dress_store_header(overlay: Node) -> void:
	if store_header != null or not is_instance_valid(overlay) or not (overlay is Control):
		return
	store_header = TopHeader.attach(overlay, self, "shop", hover_sound)
	if store_header == null:
		return
	for child in overlay.get_children():
		if child is MarginContainer:
			(child as MarginContainer).mouse_filter = Control.MOUSE_FILTER_IGNORE
			(child as MarginContainer).add_theme_constant_override("margin_top", TopHeader.room(store_header) + 4)
			break
	_refresh_store()



# 弟子のあいさつ（町に着いたとき、1人に1回）。「酒場で待ってます」と言い残す
func _heir_greet() -> void:
	for slot in Tavern.slots():
		if slot.get("kind", "") != Tavern.HEIR or slot.get("gone", false) or slot.get("greeted", false):
			continue
		slot["greeted"] = true
		var merc:= Tavern.merc_of(slot)
		if merc == null:
			return
		var teacher:= MercTypes.shown_name(merc.will_of)
		var cover:= ColorRect.new()
		cover.name = "HeirGreet"
		cover.color = Color(0, 0, 0, 0.6)
		cover.mouse_filter = Control.MOUSE_FILTER_STOP
		cover.z_index = 90
		add_child(cover)
		cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var panel:= PanelContainer.new()
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0.1, 0.08, 0.07, 0.97)
		style.border_color = Tavern.KIND_COLORS[Tavern.HEIR]
		style.set_border_width_all(3)
		style.set_corner_radius_all(8)
		style.set_content_margin_all(18)
		panel.add_theme_stylebox_override("panel", style)
		cover.add_child(panel)
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 18)
		panel.add_child(row)
		var picture:= TextureRect.new()
		picture.texture = merc.image
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(170, 200)
		row.add_child(picture)
		var column:= VBoxContainer.new()
		column.add_theme_constant_override("separation", 8)
		column.custom_minimum_size = Vector2(460, 0)
		row.add_child(column)
		var tag:= UI.make_label(L.t("heir.ribbon", { "name": teacher }), 16)
		tag.add_theme_color_override("font_color", Tavern.KIND_COLORS[Tavern.HEIR])
		column.add_child(tag)
		column.add_child(UI.make_title(merc.called() + Merc.WILL_MARK, 24))
		for key in ["heir.greet_1", "heir.greet_2", "heir.greet_3"]:
			var line:= UI.make_label(L.t(key, { "name": teacher }), 19)
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			column.add_child(line)
		var ok:= Button.new()
		ok.name = "HeirGreetOk"
		ok.text = L.t("heir.greet_ok")
		ok.custom_minimum_size = Vector2(200, 48)
		ok.size_flags_horizontal = Control.SIZE_SHRINK_END
		ok.pressed.connect(func():
			Sfx.play("tab")
			cover.queue_free())
		column.add_child(ok)
		await get_tree().process_frame
		panel.position = (cover.size - panel.size) / 2.0
		await get_tree().process_frame
		# 手ほどき（TIPS）にも、弟子の話を残す
		cover.tree_exited.connect(func(): if is_inside_tree(): Guide.notice(self, "heir"))
		if is_instance_valid(ok):
			var glow:= LotteGuide.point_at(cover, ok, "-")
			glow.z_as_relative = false
			glow.z_index = 200
		Sfx.play("hire")
		return
