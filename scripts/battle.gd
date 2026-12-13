extends Control








const MAX_ENERGY:= 3

const BOSS_INTRO:= preload("res://scripts/boss_intro.gd")

const BOSS_FX:= preload("res://scripts/boss_fx.gd")
const SWALLOW_HEAD:= preload("res://scripts/swallow_head.gd")
var boss_fx: Control = null

const SERPENT_STAGE:= preload("res://scripts/serpent_stage.gd")
const HAND_SIZE:= 5

const MAX_HAND:= 10

const SWAP_COST:= 1

const LULLABY_SONGS:= 3
var songs:= 0

var lullaby_done:= false

var lullaby_mark: Control

var volley_count:= 0
var volley_done:= false
var volley_mark: Control

const FATIGUE_CARD:= "res://cards/fatigue.tres"


const EXHAUST_PERCENT:= 50
const EXHAUST_BASE:= 2
const EXHAUST_GROW:= 1

var exhaust_start:= -1
var exhaust_pending:= 0

var exhaust_label: Label

const LOOT_CHANCE:= 30

const REVIVE_FALLBACK_BLOCK:= 8
const CARD_SIZE:= Vector2(160, 220)

const CARD_HOVER_SCALE:= 1.25
const COST_BADGE_SIZE:= 36
const COST_BADGE_MARGIN:= 6

const TURN_STEP_DELAY:= 0.5

const TOOLTIP_GAP:= 8

const DETAIL_OFF_COLOR:= Color(0.55, 0.57, 0.62)

const VIEW_GAP:= 6


const SIDE_GAP:= 36

const COMPACT_OVER:= 8

const FIELD_ROOM:= 1236.0
const FENCE_WIDTH:= 70.0
const FENCE_COMPACT_WIDTH:= 58.0
const FENCE_MIN_WIDTH:= 30.0

const HAND_SIDE_ROOM:= 350.0


const FORMATION_TABLE_WIDTH:= 132

const FORMATION_DIM:= Color(0.5, 0.52, 0.58)

const FORMATION_HINT:= "battle.formation_hint"

const GRIT_TIER:= 3

static var grit_enabled:= true

static var daze_count:= 0

const HIGHLIGHT_HOLD:= 0.35
const HIGHLIGHT_SHAKE:= 12.0
const COMBO_HIGHLIGHT:= 3
const BIG_FOE_HP:= 60

const SHOUTS:= {
	"finisher": ["battle.shouts.finisher.0", "battle.shouts.finisher.1", "battle.shouts.finisher.2"],
	"combo": ["battle.shouts.combo.0", "battle.shouts.combo.1", "battle.shouts.combo.2"],
	"blow": ["battle.shouts.blow.0", "battle.shouts.blow.1", "battle.shouts.blow.2"],
	"flinch": ["battle.shouts.flinch.0", "battle.shouts.flinch.1"],
	"grit": ["battle.shouts.grit.0", "battle.shouts.grit.1", "battle.shouts.grit.2"],
}

const QUICK_TURN_ENEMIES:= 4
const QUICK_STEP_DELAY:= 0.3

const ARMED_FACTIONS:= ["human", "bandit", "north", "cult", "black_banner", "kingdom", "mirror", "empire"]

const VETERAN_STRENGTH:= 1

const HEAL_FALLBACK_BLOCK:= 5

const MAGIC_COLOR:= Color(0.6, 0.3, 0.8)

const GOAL_COLOR:= Color(1.0, 0.85, 0.3)
const RESULT_DETAIL_HEIGHT:= 300.0
const RESULT_LINE_HEIGHT:= 26.0

const RESULT_BAR_HEIGHT:= 78.0

const MID_RESULT_GAP:= 10
const MID_RESULT_TITLE_SIZE:= 52
const MID_DETAIL_FONT:= 18
const MID_DETAIL_FONT_MIN:= 15

const MID_NOTE_FONT:= 15
const MID_NOTE_FONT_MIN:= 13
const FALLEN_LINE_FONT:= 15
const VictoryShow:= preload("res://scripts/victory_show.gd")

const FarewellView:= preload("res://scripts/farewell_view.gd")

const RETRY_TEXT:= "battle.retry_text"

const SWAP_ROW_HEIGHT:= 0

const SCREEN_MARGIN:= 6



const HAND_BOTTOM_ROOM:= 12.0
const LEFT_STRIP_WIDTH:= 124
const END_TURN_SIZE:= Vector2(220, 90)
const PILE_ICON:= 46
const PILE_FONT:= 18

const TOP_MARKS_Y:= 84
const TOP_MARKS_STEP:= 36
const SELECTED_COLOR:= Color(1.0, 0.85, 0.3)

const COND_COLOR:= Color(0.45, 0.95, 0.6)

const COND_PARTIAL_COLOR:= Color(0.78, 0.95, 0.45, 0.85)
const SUB_COLOR:= Color(0.75, 0.8, 0.9)

const TARGET_LINE_COLORS:= [
	Color(1.0, 0.45, 0.35), Color(1.0, 0.8, 0.3), Color(0.5, 0.85, 1.0), Color(0.6, 0.9, 0.45), Color(0.85, 0.6, 1.0)]


const SOUND_NAMES:= [
	"attack", "heavy_attack", "block", "draw", "end_turn",
	"hover", "hurt", "enemy_block", "victory", "defeat",
	"buff", "debuff", "poison", "armor_hit",

	"fx_slash", "fx_bash", "fx_thrust", "fx_sweep", "fx_bow", "fx_arrow_hit", "fx_arrow_rain",
	"fx_guard", "fx_rally", "fx_weaken", "fx_fall", "fx_card", "fx_hooves",

	"fx_fence", "fx_trap", "fx_keg", "fx_trap_snap", "fx_blast",

	"victory_mid",

	"ui_coin",

	"fx_bone", "fx_soul", "fx_wail", "fx_bell",
]



static var stage:= 0

static var dev_variant:= -1


static var party: Array[Merc] = []


var encounter: Array = []

var contract:= {}

var next_stage:= 0

var mercs: Array[Merc] = []

var fallen: Array[Merc] = []

var taunter: Merc

var used_skills: Array[Merc] = []

var used_armor_skills: Array[Merc] = []

var selected_skill: Merc

var selected_skill_slot:= ""

var reshuffles:= 0

var defeated: Array[Enemy] = []

var last_defeated: Array[Enemy] = []

var killed_ids: Array = []
var turn_kills:= 0

var cards_played:= 0
var last_card_user: Merc
var playing:= {}

var acting_merc: Merc
var acting_enemy: Enemy
var killers: Array[Enemy] = []
var deeds:= {}

var epithet_lines: PackedStringArray = []
var epithet_label: Label
var best_turn_kills:= 0

var rest_lines: PackedStringArray = []

var enemies: Array[Enemy] = []
var energy:= MAX_ENERGY

var draw_pile: Array[CardInstance] = []
var hand: Array[CardInstance] = []
var discard_pile: Array[CardInstance] = []


var selected_card:= -1

var hovered_card:= -1

var preview_stopped:= {}

var turn_number:= 0

var acted: Array[Merc] = []


const WEAK_FACTOR:= 0.67
const FRAIL_FACTOR:= 0.5
var free_swap_used:= false

var rogue_swap_used: Array = []

# 騎兵の「身軽」で、このターンに並び替えをただにした傭兵（1人につき 1ターン 1回まで）。
var nimble_swap_used: Array = []

var moved_this_turn: Array[Merc] = []

var supply_swaps_left:= 0


var swap_undo: Array = []


var attacked_this_turn: Array = []

var battle_attackers: Array = []

var fled_mercs: Array = []

var mourned: Array = []
var attack_cards_this_turn:= 0

var skip_sturdy:= false

var last_sturdy_cut:= 0

var skill_ignores_sturdy:= false

var skill_card_now: CardData = null

var turn_once:= {}

var current_hit:= 0

const MOVED_HIT_BONUS:= 2

var preview_flinch:= {}

var preview_spared:= {}

var preview_capped:= {}

var start_order: Array = []


var first_attackers: Array = []

var bandaged: Array = []
var scrapped: Array = []

var full_armor:= {}

var armor_missing:= {}
var armor_base:= {}
var armor_gained:= {}

var shattered: Array = []

var gear_armor_on:= {}

var share_guardian: Merc = null
var shared_out:= 0

var wave_attack:= false

var front_negate_used:= false

var ranged_echo_used:= false
var pierce_used:= false
var swap_discount_used:= false
var donkey_used:= false


var belly:= false
var belly_pending:= false
var belly_turn:= 0

var enemy_phase:= false

var assist_index:= 0
var assist_names: PackedStringArray = []
var core_killer: Merc = null
var core_killer_name:= ""
var belly_label: Label

var true_left:= 0
var narration: Control


const DIGEST_START:= 2
const DIGEST_STEP:= 1

const ASSIST_BLOCK:= 10
const ASSIST_SPEAR:= 12
const ASSIST_BOW:= 18


var pending_draw:= 0

var next_energy:= 0
var next_draw_bonus:= 0

var next_reach2_bonus:= 0
var next_single_bonus:= 0

var discard_pending:= 0

var tech_draw_used:= false


var next_card_cut:= {}

var moved_enemies: Array = []

var own_moved:= {}

var dull_plus_busy:= false

var combo360_focus:= {}

var next_ranged_bonus:= 0

var next_other_bonus:= {}
var next_other_cut:= {}

var next_poison:= 0

var passed_venom:= {}
var last_attack:= {}
var once_used: Array = []

var kept_card: CardInstance = null
var keeping:= false

var stashing:= false
var stashed: Array[CardInstance] = []
var hold_left:= 0

var hold_done_button: Button

var retained: Array[CardInstance] = []
var ember_cut_now:= 0

var seal_now:= {}
var head_cords:= {}
var spring_due:= {}

var awe_due:= {}

var flee_ready: Merc = null
var flee_used: Array[Merc] = []
const ROGUE_LINE:= "ならず者"

const BOW_LINE:= "弓"
const ENGINEER_LINE:= "工兵"

const SHIELD_LINE:= "盾"

var rope_draw_used:= false
var keep_button: Button

var undo_swap_button: Button

var retreat_button: Button
var retreat_confirm: ColorRect
var fleeing:= false
var escaped:= false


var formation_count:= -1

var formation_table: PanelContainer

var formation_title: Label

var formation_rows: Array = []

var formation_shown:= -1

var swap_discount_ready:= false

var force_pierce:= false

var echoing:= false
var damage_factor:= 1.0
var block_factor:= 1.0

var supply_row: HFlowContainer

var gear_kill_used: Array[Merc] = []


var gear_attacks:= {}
var gear_kills:= {}
var wrath_gained:= {}
var light_bow_used: Array = []
var spade_drops:= 0
var appraised_by_gear: Array = []
var butchered: Array = []

var grit_used: Array = []


var grit_extra:= {}

var next_any_cut:= 0

var turn_cost_cut:= {}

var echo_next_pending:= 0

var last_card_attack:= false

var battle_played_names: Array = []

var no_attack_mercs: Array = []


var riposte_mercs:= {}
var counter_mercs:= {}

var reap_used: Array = []

var allies_cut_now:= {}

var rise_flags:= 0

var double_next: Array = []
var twin_mercs: Array = []
var dance_mercs:= {}
var attacks_by:= {}

var throw_next: Array = []
var throw_locked: Array = []

var fence_return:= 0
var stake_total:= 0
var chain_traps:= false
var chain_kegs:= false
var fuse_total:= 0

var spent_traps: Array = []

var timers: Array = []

var loot_lifted: Array = []

var daze_rest: Array = []
var forecast_daze:= {}
const DAZE:= "daze"

var combo_streak:= 0
var highlight_turn:= -1

var extra_pause:= 0.0

var forecast_blocked:= {}
var forecast_absorbed:= {}

var forecast_grit:= {}

var forecast_fenced:= {}

var compact:= false

var fence_room:= 0
var fence_width:= 70.0

var view_gap:= VIEW_GAP


var cell_width:= CombatantView.WIDTH

var field_height_px:= 0
var merc_reserve_px:= 0
const CELL_MIN_WIDTH:= 76

const NORMAL_MIN_WIDTH:= 128

var fx: Effects

var content: Control

var hand_buttons: Array = []

var hand_button_keys: Array = []

static var reuse_hand_cards:= true

var drew_count:= 0
var battle_over:= false

var run_over:= false

var input_locked:= false

var step_delay:= TURN_STEP_DELAY


var sound_players:= {}

var hit_audio: HitSounds

var sound_last_played:= {}

var present_delay:= 0.0

var last_pierced:= false
var last_armor_break:= false
var last_flinched:= false

var enemy_skip_notes:= {}

var strike_note:= ""

var strike_log: PackedStringArray = []


var merc_views:= {}


var egg_unit: Merc = null
var egg_view: CombatantView = null
var enemy_views: Array[CombatantView] = []
var ally_row: HBoxContainer
var enemy_row: HBoxContainer
var swap_row: HBoxContainer
var energy_label: Label

var energy_orb: Panel
var message_label: Label
var draw_label: HBoxContainer
var discard_label: HBoxContainer

var pile_popup: PanelContainer
const PILE_RATIO:= 0.5
const PILE_COLUMNS:= 8
var hand_box: HBoxContainer

var hand_left: Control
var hand_right: Control
var end_turn_button: Button
var tooltip_panel: PanelContainer
var tooltip_label: Label

var tooltip_flavor: VBoxContainer
var tooltip_flavor_rule: ColorRect
var tooltip_flavor_text: Label

var battle_log:= BattleLog.new()

var tooltip_plain:= ""

var tooltip_main:= ""

var merit_row: HBoxContainer

var loot_row: HFlowContainer

var reward_area: BoxContainer
var reward_row: HBoxContainer

var fallen_line: Label
var mid_note_label: Label

var escort_entry_id:= -1
var escort_lost:= false
var hostage_lost:= false
var battle_won:= false
var duel_downed:= false
var defend_label: Label

var night_watch_battle:= false

var watch_mark: Control

var victory_cards: Array = []
var screen_skip: Array = []

var epithet_mercs: Array = []

var mid_tweens: Array = []

var mid_note_lines: PackedStringArray = []
var confetti_nodes: Array = []
var journey_box: VBoxContainer
var merit_bars: Array = []

var detail_panel: PanelContainer
var detail_box: VBoxContainer
var detail_button: Button

var hovered_enemy: Enemy
var result_overlay: ColorRect
var result_label: Label
var result_detail_label: Label

var result_scroll: ScrollContainer

var result_stack: VBoxContainer

var mid_fit_left:= 0

var goals_label: Label

var fame_box: VBoxContainer
var retry_button: Button

var result_title_button: Button
var pursue_button: Button

var endless_button: Button

var true_ledger: PackedStringArray = []

var serpent_note: PackedStringArray = []

var final_spoils_line:= ""

var end_screen: Control
var end_heads: PackedStringArray = []
var end_notices: PackedStringArray = []
var deck_button: Button
var deck_overlay: ColorRect
var deck_title_label: Label
var deck_list: VBoxContainer

var target_lines: Control





static func new_run(origin_id: String = Origins.DEFAULT, level: int = 0, chosen_vows: Array = [], chosen_helps: Array = []) -> void:
	BattleSeed.clear()
	stage = 0
	dev_variant = -1
	Run.origin = origin_id
	Run.difficulty = level
	party = Origins.make_party(origin_id)
	for merc in party:
		merc.history["joined"] = L.t("battle.joined_start")
	Run.vows = chosen_vows.duplicate()
	Run.helps = chosen_helps.duplicate()
	Run.reset()

	Records.clear_guard_away()

	Origins.after_new_run(party)

	WorldMap.start_act(0)

	if Vows.active("one_line"):
		Run.vow_line = party[0].line()
		var kept: Array[Merc] = []
		for merc in party:
			if merc.line() == Run.vow_line:
				kept.append(merc)
		party = kept

	if Vows.active("no_gear"):
		for merc in party:

			for slot in Equipment.SLOTS:
				if merc.slot_item(slot) != "" and not Equipment.bound(merc.slot_item(slot)):
					Run.stash.append(merc.unequip(slot))


	Run.set_purse((0 if Run.rule(9) else Origins.stat(origin_id, "gold", Run.START_GOLD)) + Vows.help_stat("start_gold"))

	Tally.enroll(party, true)

	SaveGame.erase()


func _ready() -> void:

	add_to_group(UI.BRIEF_GROUP)

	# 戦闘の乱数と手の記録。更新して始め直したときは、戦闘を始めたときの「団の記録」に戻し、
	# 記録した手をあとで打ち直す（_replay_moves）。
	move_count = 0
	replay_queue = []
	if BattleSeed.begin(_battle_key()):
		if not BattleSeed.records_at_start.is_empty():
			Records.data = BattleSeed.records_at_start.duplicate(true)
		replay_queue = BattleSeed.moves.duplicate(true)

	Supplies.fallen_now = 0

	Supplies.battle_turn = 0
	Supplies.turn_cards = 0

	Enemy.status_watch = _on_enemy_status
	Enemy.bind_proof = _boss_head
	Merc.status_watch = _on_merc_status
	if party.is_empty():
		party = Origins.make_party(Run.origin)
	mercs = party.duplicate()
	start_order = party.duplicate()

	if Run.contract.get("duel", false) and encounter.is_empty() and not party.is_empty():
		mercs = [party[clampi(Run.duelist, 0, party.size() - 1)]]

	var start_count: int = mercs.filter(func(merc): return not merc.is_dead()).size()

	Run.camp_state.erase(Repair.AUTO_KEY)
	for merc in mercs:

		Records.note_merc(merc)

		merc.prepare_for_battle()
		merc.kept_block = 0
		merc.sash_block = 0



		var armor_percent: int = Supplies.stat("armor_percent") + (Supplies.stat("shield_armor_percent") if merc.line() == "盾" else 0)
		var full_top: int = merc.starting_armor() if Merc.carry_armor_enabled else merc.armor
		armor_base[merc] = merc.armor
		armor_gained[merc] = 0
		if merc.armor > 0:
			merc.armor += Supplies.part(merc.armor, armor_percent)
		if full_top > 0:
			full_top += Supplies.part(full_top, armor_percent)

		merc.armor += Supplies.party_stat("five_start_armor", start_count)
		full_top += Supplies.party_stat("five_start_armor", start_count)

		if merc.crown == "armored" and not merc.is_dead():
			merc.armor += Crowns.armor_bonus(merc.max_hp)
			full_top += Crowns.armor_bonus(merc.max_hp)
		full_armor[merc] = merc.armor
		armor_missing[merc] = maxi(full_top - merc.armor, 0)
		merc.battle_armor_top = maxi(full_top, merc.armor)
		merc.kept_block = Supplies.part(merc.max_hp, Supplies.stat("start_block_percent"))

		merc.kept_block += Supplies.party_stat("four_start_block", start_count)

		for holder in mercs:
			if not holder.is_dead():
				merc.kept_block += holder.gear_stat("start_block_all")

		merc.kept_block += Supplies.stat("start_block_all")

		if not merc.is_dead():
			merc.kept_block += Supplies.head_bag_block()

		merc.kept_block += merc.gear_stat("start_block")

		if start_count >= 4:
			merc.kept_block += merc.gear_stat("four_block")

		for affliction in merc.afflictions:
			for id in affliction["statuses"]:
				merc.add_status(id, affliction["statuses"][id])

		for id in Run.next_statuses:
			merc.add_status(id, Run.next_statuses[id])
	Run.next_statuses = {}

	night_watch_battle = Run.night_watch
	Run.night_watch = false
	if night_watch_battle:
		for merc in mercs:
			if not merc.is_dead():
				merc.kept_block += watch_block(merc)

	var escort_entry: Dictionary = Quests.escort_for(Run.contract)
	if not escort_entry.is_empty() and not Run.contract.get("belly", false):
		escort_entry_id = int(escort_entry["id"])
		mercs.append(Quests.make_client(escort_entry))

	if DragonEgg.carrying() and not Run.contract.get("duel", false) and not Run.contract.has("town_duel"):
		egg_unit = DragonEgg.make_unit()
	var enemy_weapons:= {}
	contract = Run.contract

	if contract.is_empty() and dev_variant < 0 and encounter.is_empty() and Calamities.is_boss(stage):
		contract = Calamities.boss_contract(Run.calamity, Calamities.boss_kind(stage))
	if encounter.is_empty():
		var candidates: Array = Contracts.stage_encounters(stage)
		if dev_variant >= 0:
			encounter = candidates[dev_variant % candidates.size()]
		elif not contract.is_empty():

			encounter = contract["encounter"]
			enemy_weapons = contract.get("weapons", {})
		else:
			encounter = candidates.pick_random()

	if not contract.is_empty() and contract.has("boss") and contract.get("encounter", []) == encounter:
		BossTricks.ensure_keeper(contract)
		encounter = contract["encounter"]
	if EnemyTypes.mixes_factions(encounter):
		push_error("1つの編成は、1つの勢力だけで組むこと: %s" % [encounter])

	var mirror_members: Array = contract.get("mirror", []) if not contract.is_empty() and contract["encounter"] == encounter else []
	for index in encounter.size():
		var type_id: String = encounter[index]
		if index < mirror_members.size():
			enemies.append(Enemy.new(Mirror.as_type(mirror_members[index]), type_id))
			enemies[index].mirrored = true

			enemies[index].set_meta("mood", String(mirror_members[index].get("personality", Chatter.UNDEAD_MOOD)))
		else:
			enemies.append(Enemy.new(EnemyTypes.TYPES[type_id], type_id))

	if contract.has("leader") and contract["encounter"] == encounter:
		var leader_id: String = encounter[contract["leader"]]
		var leader_name: String = EnemyTypes.type_name(leader_id)
		if not Records.boss_known(leader_id) and leader_name not in Run.new_bosses and not contract.get("open", false):
			Run.new_bosses.append(leader_name)

	Records.note_job_battles(mercs)

	Records.note_met(encounter)

	if contract.get("encounter", []) == encounter:
		Endless.name_foes(enemies, contract)

	if enemies.any(func(foe): return foe.faction == "beast"):
		for merc in mercs:
			if not merc.is_dead():
				merc.kept_block += Backgrounds.stat(merc.background, "beast_block")


	if contract.has("leader") and contract["encounter"] == encounter:
		enemies[contract["leader"]].is_leader = true

	var grave: Dictionary = contract.get("revenant", {})
	if not grave.is_empty() and contract["encounter"] == encounter:
		enemies[grave["index"]].become_revenant(grave)

	var elite: Dictionary = contract.get("elite", {})
	if not elite.is_empty() and contract["encounter"] == encounter:
		enemies[elite["index"]].make_elite(elite["crowns"])
		Records.note_crowns(elite["crowns"])

		if contract.get("omen", false):
			enemies[elite["index"]].omen = true

		enemies[elite["index"]].master_gear = String(contract.get("master_gear", ""))

		for more: Dictionary in contract.get("elite_more", []):
			if more["index"] < enemies.size() and enemies[more["index"]].crowns.is_empty():
				enemies[more["index"]].make_elite(more["crowns"])
				Records.note_crowns(more["crowns"])

	var plain_crown: Dictionary = contract.get("crowned", {})
	if not plain_crown.is_empty() and contract["encounter"] == encounter and plain_crown["index"] < enemies.size() \
		and enemies[plain_crown["index"]].crowns.is_empty() and not enemies[plain_crown["index"]].mirrored:
		enemies[plain_crown["index"]].give_crowns(plain_crown["crowns"])
		Records.note_crowns(plain_crown["crowns"])

	var bounty:= Bounties.of(contract)
	if not bounty.is_empty() and contract["encounter"] == encounter and int(bounty["index"]) < enemies.size() \
		and enemies[bounty["index"]].crowns.is_empty():
		enemies[bounty["index"]].make_elite(["bounty"])
		enemies[bounty["index"]].display_name = Bounties.enemy_name(bounty)
		Records.note_crowns(["bounty"])

	_setup_quest_enemies()
	var boss_fight: bool = contract.has("boss") and contract.get("encounter", []) == encounter




	if boss_fight and not contract.has("endless"):
		var minion_crowns: int = 1 if Run.rule(5) else 0
		for enemy in enemies:

			if not enemy.crowns.is_empty() or enemy.faction == "serpent" or enemy.mirrored \
		or not EnemyTypes.TYPES.get(enemy.type_id, {}).get("pattern", []).any(func(action): return action.has("damage")):
				continue
			var crowned: bool = enemy.is_leader and ((Run.rule(20) and Run.act == 2) or (Run.rule(10) and contract.get("boss", "") in ["van", "mid"]))
			if crowned or (minion_crowns > 0 and not enemy.is_leader):
				var gained:= Crowns.roll(enemy.type_id, 1 if enemy.is_leader else minion_crowns)
				enemy.make_elite(gained)
				Records.note_crowns(gained)


	var danger_fight: bool = not boss_fight and contract.get("skulls", 0) == Contracts.DANGEROUS and contract.get("encounter", []) == encounter and not contract.has("endless")

	var step_power:= Enemy.step_power_here()

	var minion_power: Array = Enemy.minion_map_power(contract) if boss_fight else [1.0, 1.0]

	var boss_damp: Array = Enemy.boss_fight_damp(contract) if boss_fight else [1.0, 1.0]
	for enemy in enemies:

		if enemy.hostage:
			continue

		# 賞金首の冠: あらゆる強さ（HP・攻撃・ブロック・装甲など）が BOUNTY_POWER 倍。
		if enemy.has_crown("bounty"):
			enemy.apply_power(BOUNTY_POWER, BOUNTY_POWER)

		var boss_enemy: bool = boss_fight and (enemy.is_leader or enemy.faction == "serpent")

		if boss_enemy and enemy.mirrored:
			enemy.ensure_boss_reach()
		if Enemy.power_enabled:
			var power:= Enemy.power_for(enemy.tier, boss_enemy, danger_fight)

			var hit_extra: float = Enemy.boss_hit_extra(contract) if boss_enemy else 1.0
			var minion: Array = minion_power if boss_fight and not boss_enemy and enemy.tier == 0 and not enemy.mirrored else [1.0, 1.0]
			enemy.apply_power(power[0] * step_power[0] * minion[0] * boss_damp[0], power[1] * step_power[1] * hit_extra * minion[1] * boss_damp[1])

			if not boss_enemy:
				enemy.max_hp = (enemy.max_hp * FactionSpoils.tough_hp_percent(enemy.faction, enemy.tier) + 99) / 100

		enemy.max_hp = (enemy.max_hp * Run.enemy_hp_percent() + 99) / 100
		enemy.apply_guard_percent(Run.enemy_guard_percent())

		if enemy.is_leader and contract.get("leader_hp", 0) > 0:
			enemy.max_hp = contract["leader_hp"]
		if Run.rule(8) and enemy.is_leader and boss_fight:
			enemy.max_hp = (enemy.max_hp * 125 + 99) / 100

		if Run.rule(20) and boss_enemy and not contract.has("endless"):
			enemy.max_hp = (enemy.max_hp * (100 + Run.TRIAL_BOSS_HP_PERCENT) + 99) / 100
		enemy.hp = enemy.max_hp

	_setup_master_foes()

	Enemy.assign_looks(enemies)

	_setup_tricks()

	_setup_martyrs()

	_setup_boss_214()

	_setup_collector()

	Run.loot_faction = contract.get("faction", "") if Fittings.materials_enabled and Fittings.goods_enabled and not boss_fight and contract.get("encounter", []) == encounter else ""

	if contract.has("drops") and contract["encounter"] == encounter:
		for index in contract["drops"]:
			if not enemy_weapons.has(index) and index < enemies.size():
				enemies[index].drop = contract["drops"][index]
	elif not contract.has("leader"):
		for index in mini(enemies.size(), encounter.size()):
			if not enemy_weapons.has(index) and not enemies[index].mirrored and not enemies[index].hostage:
				enemies[index].drop = Fittings.roll_material(encounter[index])
	for index in enemy_weapons:
		enemies[index].weapon = enemy_weapons[index]


		enemies[index].bonus_sturdy += Equipment.ITEMS.get(enemy_weapons[index], {}).get("sturdy", 0)
		var worn: int = Equipment.ITEMS.get(enemy_weapons[index], {}).get("armor", 0)
		if Equipment.ITEMS.get(enemy_weapons[index], {}).get("slot", "") == Equipment.ARMOR and worn > 0:
			enemies[index].armor += worn
			enemies[index].base_armor += worn

	_setup_daze(boss_fight)
	_stagger_windups()
	_stagger_blocks()

	var most_enemies:= enemies.size()

	if enemies.any(func(enemy): return enemy.pattern.any(func(step): return step.has("call_type")) or enemy.trick == "music" or enemy.counter == "horde"):
		most_enemies = maxi(most_enemies, SUMMON_LIMIT)

	var egg_cell:= 1 if egg_unit != null else 0
	compact = mercs.size() + egg_cell + most_enemies > COMPACT_OVER


	fence_room = 0
	if mercs.any(func(merc): return merc.line() == "工兵"):
		fence_room = fence_limit()

	if DeadBand.soul_path(mercs):
		fence_room += 2

	siege_room = _siege_room_needed()


	var field_room: float = _field_room_width() - _trap_spare_room() - SIDE_GAP
	var full_cells:= (mercs.size() + egg_cell + most_enemies) * (CombatantView.WIDTH + VIEW_GAP) + fence_room * (FENCE_WIDTH + 2) + siege_room * (SIEGE_WIDTH + 2)

	var normal_cell: float = floorf((field_room - fence_room * (FENCE_WIDTH + 2) - siege_room * (SIEGE_WIDTH + 2)) / maxi(mercs.size() + egg_cell + most_enemies, 1)) - VIEW_GAP
	if full_cells > field_room and normal_cell < NORMAL_MIN_WIDTH:
		compact = true

	fence_width = FENCE_WIDTH if not compact else FENCE_COMPACT_WIDTH
	siege_width = SIEGE_WIDTH if not compact else SIEGE_COMPACT_WIDTH
	view_gap = VIEW_GAP
	var siege_take: float = siege_room * (siege_width + 2.0)
	if fence_room > 0:
		var count:= mercs.size() + egg_cell + most_enemies
		var cell:= CombatantView.width_for(compact)

		if count * (cell + view_gap) + fence_room * (FENCE_MIN_WIDTH + 2.0) + siege_take > field_room:
			view_gap = clampi(int(floorf((field_room - fence_room * (FENCE_MIN_WIDTH + 2.0) - siege_take) / count)) - cell, 0, VIEW_GAP)
		var left_over: float = field_room - count * (cell + view_gap) - siege_take
		fence_width = clampf(floorf(left_over / fence_room) - 2.0, FENCE_MIN_WIDTH, fence_width)


	cell_width = CombatantView.width_for(compact)
	var cells:= mercs.size() + egg_cell + most_enemies

	if siege_room > 0 and cells * (cell_width + view_gap) + fence_room * (fence_width + 2.0) + siege_take > field_room:
		siege_width = clampf(floorf((field_room - cells * (cell_width + view_gap) - fence_room * (fence_width + 2.0)) / siege_room) - 2.0, SIEGE_MIN_WIDTH, siege_width)
		siege_take = siege_room * (siege_width + 2.0)
	var fences_take: float = fence_room * (fence_width + 2.0) + siege_take
	if cells * (cell_width + view_gap) + fences_take > field_room:
		view_gap = mini(view_gap, 2)
		cell_width = clampi(int(floorf((field_room - fences_take) / cells)) - view_gap, CELL_MIN_WIDTH, cell_width)


	if not compact and cell_width == CombatantView.WIDTH and cells * (CombatantView.WIDE_WIDTH + view_gap) + fences_take <= field_room:
		cell_width = CombatantView.WIDE_WIDTH

	Guide.begin_battle()
	_build_audio()
	_build_ui()

	var serpent_seen: bool = Records.boss_intro_seen("gate_serpent")
	if contract.get("gate", "") == "serpent" and not contract.get("belly", false):
		_add_serpent_stage()

	if contract.get("belly", false):
		_enter_belly.call_deferred(true)

	fx = Effects.new()

	fx.on_behind = _on_behind_fx

	fx.on_sound = _play_sound

	fx.ceiling = _float_ceiling
	add_child(fx)
	move_child(fx, content.get_index() + 1)
	_apply_fx_overlap()

	boss_fx = BOSS_FX.attach(self)


	if contract.get("boss", "") == "final":
		Records.note_final_reached()
	var intro_info: Dictionary = BOSS_INTRO.plan(contract, enemies, Run.calamity) if Effects.enabled and not contract.get("belly", false) and replay_queue.is_empty() else {}

	if intro_info.is_empty():
		Music.play(self, Music.for_battle(contract))

	if contract.get("gate", "") == "kingdom" and Origins.stat(Run.origin, "pursuers", 0) > 0:
		_old_comrades.call_deferred()
	_start_battle()

	if not replay_queue.is_empty():
		_replay_moves.call_deferred()
	if not intro_info.is_empty():
		_play_boss_intro(intro_info)

	if serpent_stage != null:
		if boss_intro != null and is_instance_valid(boss_intro):
			boss_intro.finished.connect(func():
				if is_instance_valid(serpent_stage):
					serpent_stage.play_intro(serpent_seen))
		else:
			serpent_stage.play_intro(serpent_seen)



var serpent_stage: Control = null


func _add_serpent_stage() -> void:
	var back: Node = get_node_or_null("Background")
	if back == null or serpent_stage != null:
		return
	serpent_stage = SERPENT_STAGE.new()
	serpent_stage.battle = self
	back.add_child(serpent_stage)



var boss_intro: Control


func _play_boss_intro(info: Dictionary) -> void:
	boss_intro = BOSS_INTRO.new()
	boss_intro.host = self
	boss_intro.on_music = func(): Music.play(self, Music.for_battle(contract))
	boss_intro.setup(info, Records.boss_intro_seen(info["key"]))
	Records.note_boss_intro(info["key"])
	add_child(boss_intro)



func wants_right_click() -> bool:

	return selected_card >= 0 or selected_skill != null or (Settings.touch_mode() and picking_now())


func _input(event: InputEvent) -> void:

	# 記録した手を打ち直しているあいだは、手を受け付けない。
	if replaying:
		get_viewport().set_input_as_handled()
		return

	if _merc_drag_input(event):
		return

	if _card_drag_input(event):
		return

	if not swallow_wait.is_empty() and event is InputEventKey and UI.is_advance_press(event):
		_swallow_wait_press()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_L:
		open_log()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		Glossary.open(self, null)
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_Z and event.is_command_or_control_pressed():
		_act("undo_swap", [])
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		toggle_card_detail()
		get_viewport().set_input_as_handled()
		return

	var esc_cancel: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and not preload("res://scripts/detail_popup.gd").is_open(get_tree())
	if (selected_card >= 0 or selected_skill != null or selected_siege >= 0 or pouch_picking >= 0) and (esc_cancel or (event is InputEventMouseButton \
		and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT)):
		_act("_cancel_pick", [])

		if is_inside_tree():
			get_viewport().set_input_as_handled()




# 選んでいたカード・技・兵器・腰袋の品を取り消す（Esc・右クリック）。
func _cancel_pick() -> void:
	pouch_picking = -1
	selected_card = -1
	selected_skill = null
	selected_siege = -1
	siege_kind_choice = ""
	message_label.text = ""
	Guide.close_hint(self)
	_refresh_ui()



func _build_audio() -> void:
	for sound_name in SOUND_NAMES:
		var sound_player:= AudioStreamPlayer.new()
		sound_player.stream = load("res://sounds/%s.wav" % sound_name)


		sound_player.max_polyphony = HitSounds.SAME_LIMIT
		sound_player.bus = Settings.SFX_BUS
		add_child(sound_player)
		sound_players[sound_name] = sound_player
	hit_audio = HitSounds.new()
	add_child(hit_audio)



# 賞金首の冠を倒したときの、この戦闘の報酬の倍率（%）と、賞金首の強さの倍率。
const BOUNTY_REWARD_PERCENT:= 150
const BOUNTY_POWER:= 1.15

const BOSS_FALL_PITCH:= 0.75
const BOSS_FALL_DB:= -9.0
const FINAL_VICTORY_DELAY:= 1.1
const FINAL_VICTORY_DB:= -7.0



func _play_sound(sound_name: String, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	if not sound_players.has(sound_name):
		return

	var now:= Time.get_ticks_msec()
	if now - int(sound_last_played.get(sound_name, -100000)) < int(HitSounds.MERGE_WINDOW * 1000.0):
		return
	sound_last_played[sound_name] = now

	Sfx.mark()
	sound_players[sound_name].pitch_scale = pitch
	sound_players[sound_name].volume_db = volume_db
	sound_players[sound_name].play()



func _play_hits(sounds: Array) -> void:
	if hit_audio != null:
		hit_audio.play_plan(sounds, present_delay + charge_hit_lag)



func _second_action_delay() -> float:
	if not Effects.enabled or hit_audio == null:
		return 0.0
	return hit_audio.busy_left() + maxf(Effects.t(HitSounds.SECOND_ACTION_GAP), 0.15)



func _card_id(card: CardData) -> String:
	return (card.source_path if card.source_path != "" else card.resource_path).get_file().get_basename()



func _card_sound(card: CardData) -> String:
	return Effects.STYLE_SOUNDS.get(card.motion(), "buff")





func _view_of(who: Combatant) -> CombatantView:
	return merc_views[who] if who is Merc else enemy_views[enemies.find(who)]





func _hit_result(target: Combatant, dealt: int, had_guard: bool) -> Dictionary:
	var result:= { "view": _view_of(target), "dealt": dealt, "stopped": dealt == 0, "max_hp": target.max_hp,
		"blocked": target.last_blocked, "absorbed": target.last_absorbed,
		"broke": had_guard and target.block + target.armor == 0,
		"pierce": last_pierced, "armor_break": last_armor_break, "flinch": last_flinched }


	if target is Enemy and target.last_absorbed > 0 and target.armor == 0:
		result["shatter"] = true
	if target is Merc and target.path == "shield" and dealt == 0 and target.last_blocked > 0 and target.last_absorbed == 0:
		result["guard_stop"] = true
	if target is Enemy and target.is_dead() and acting_enemy == null and acting_merc != null and acting_merc.path == "rg_dagger":
		result["crumble"] = true
	last_pierced = false
	last_armor_break = false
	last_flinched = false
	return result



func _hit_pitch(results: Array) -> float:
	var strongest:= 0.0
	for result in results:
		strongest = maxf(strongest, Effects.power_of(result["dealt"], result["max_hp"]))
	return lerpf(1.12, 0.8, strongest)



func _hand_card_center(index: int) -> Vector2:
	if index >= 0 and index < hand_buttons.size() and is_instance_valid(hand_buttons[index]):
		return hand_buttons[index].get_global_rect().get_center()
	return hand_box.get_global_rect().get_center()


func _views_of(who: Array) -> Array:
	var views:= []
	for one in who:
		views.append(_view_of(one))
	return views




func _show_card_effects(card: CardData, user: Merc, card_center: Vector2, results: Array, debuffed: Array,
		guarded: Array, rallied: Array) -> void:
	if not Effects.enabled:
		return

	if present_delay > 0.0 and is_inside_tree():
		get_tree().create_timer(present_delay).timeout.connect(_show_card_effects_later.bind(
			[card, user, card_center, results, debuffed, guarded, rallied]))
		return
	if not merc_views.has(user):
		return
	var user_view: CombatantView = merc_views[user]
	fx.card_fly(card_center, user_view, CardView.BAND_COLORS[CardView.kind_of(card)].lightened(0.3))
	_play_sound("fx_card")
	var style:= card.motion()
	if card.technique:

		fx.banner(card.shown_name(), Effects.TECHNIQUE_COLOR, 30, 0.27, 0.45)
		if user.tier >= Techniques.LAST_TIER:

			var aimed:= []
			for result in results:
				if result["view"] not in aimed:
					aimed.append(result["view"])
			fx.special(user.technique, user_view, aimed if not aimed.is_empty() else _views_of(_living_enemies()),
				_views_of(_living_mercs()))
	if style in [Effects.SHOOT, Effects.RAIN]:
		_play_sound("fx_bow")
	_attack_or_charge(style, user, user_view, results, { "tier": user.tier, "technique": card.technique,
		"together": card.target_all or card.front_count > 0 })
	fx.guard(guarded)
	fx.rally(rallied)
	if card.enemy_statuses.has("poison"):
		fx.poison(debuffed, 0.2)
	elif not debuffed.is_empty():
		fx.weaken(debuffed, 0.2)

	_card_tricks(card, user, user_view, results)










const RAIN_TRICK_IDS:= ["bw_rain", "tech_arrow_rain"]

const COMMAND_TRICK_IDS:= ["command", "tech_command", "bn_order"]



var steal_fx_foe: Enemy = null



func _lasting_glow(card: CardData) -> void:

	if not LastingFx.glow_once(card):
		return
	for view in merc_views.values():
		if not is_instance_valid(view) or card not in view.lasting:
			continue
		for chip in view.status_box.get_children():
			if chip.name.begins_with("LastingMark") and chip.get_meta("lasting_card", null) == card and not chip.is_queued_for_deletion():
				_trick("lasting_glow", chip)
				return



func _trick(kind: String, at, opts: Dictionary = {}) -> void:
	if not Effects.card_fx_on() or fx == null or not is_instance_valid(fx) or not is_inside_tree():
		return
	if at is Array:
		var shown:= []
		for one in at:
			if one is Combatant:
				if merc_views.has(one) or enemies.has(one):
					shown.append(_view_of(one))
			elif one != null:
				shown.append(one)
		at = shown
	elif at is Combatant:
		if not (merc_views.has(at) or enemies.has(at)):
			return
		at = _view_of(at)
	if opts.has("to") and opts["to"] is Combatant:
		opts["to"] = _view_of(opts["to"]) if (merc_views.has(opts["to"]) or enemies.has(opts["to"])) else null
		if opts["to"] == null:
			opts.erase("to")
	fx.trick(kind, at, opts)



func _card_tricks(card: CardData, user: Merc, user_view: CombatantView, results: Array) -> void:
	if not Effects.card_fx_on():
		return
	var id:= _card_id(card)

	if card.arrow:
		for result in results.slice(0, 1):
			_trick("arrow_line", user_view, { "to": result["view"] })

	for head in RAIN_TRICK_IDS:
		if id.begins_with(head):
			_trick("arrow_rain", _living_enemies())
			break

	if card.lasting and user.path == "banner":
		_trick("flag", user_view)

	for head in COMMAND_TRICK_IDS:
		if id.begins_with(head):
			_trick("command", _living_mercs(), { "delay": 0.05 })
			break

	var kind:= card_trick_kind(card)
	if kind != "":
		_trick(kind, user_view, _card_fx_opts(card, user, results))







var card_fx_ally: Merc = null

var card_fx_target: Enemy = null

var necro_fx:= {}



static func card_trick_kind(card: CardData) -> String:
	if card == null:
		return ""
	var key:= (card.source_path if card.source_path != "" else card.resource_path).get_file().get_basename()
	if key.begins_with("tech_"):
		key = key.substr(5)
		var cut:= key.rfind("_")
		if cut > 0 and key.substr(cut + 1).is_valid_int():
			key = key.substr(0, cut)
	return "c_" + key if Effects.TRICKS.has("c_" + key) else ""



func _card_fx_opts(card: CardData, user: Merc, results: Array) -> Dictionary:
	var targets:= []
	var bare:= false
	var broke:= false
	for result in results:
		if is_instance_valid(result["view"]) and result["view"] not in targets:
			targets.append(result["view"])
		if result.get("bare", false) or (result["dealt"] > 0 and result.get("blocked", 0) <= 0 and result.get("absorbed", 0) <= 0):
			bare = true
		if result.get("broke", false) or result.get("shatter", false):
			broke = true
	var foes:= _views_of(_living_enemies())
	var moved:= []
	for enemy in moved_enemies:
		if enemies.has(enemy) and not enemy.is_dead():
			moved.append(_view_of(enemy))
	var opts:= { "targets": targets, "foes": foes, "allies": _views_of(_living_mercs()), "moved": moved,
		"n": card.x_value if card.x_value > 0 else maxi(results.size(), 1), "steps": int(path_charge_now.get(user, 0)),
		"bare": bare, "broke": broke, "hurt": 1.0 - float(user.hp) / maxf(float(user.max_hp), 1.0) }

	if card_fx_ally != null and merc_views.has(card_fx_ally) and not card_fx_ally.is_dead():
		opts["ally"] = [_view_of(card_fx_ally)]
	var poisoned:= []
	for enemy in _living_enemies():
		if enemy.get_status("poison") > 0:
			poisoned.append(_view_of(enemy))
	opts["poisoned"] = poisoned
	opts["hidden"] = user.get_status("hide") > 0

	opts["fences"] = fence_views.filter(func(one): return is_instance_valid(one))
	var trapped:= []
	var kegs:= []
	for enemy in _living_enemies():
		if not enemy.traps.is_empty():
			trapped.append(_view_of(enemy))
		if not enemy.barrel.is_empty():
			kegs.append(_view_of(enemy))
	opts["trapped"] = trapped
	opts["kegs"] = kegs
	var first: Enemy = null
	if not targets.is_empty():
		opts["to"] = targets[0]
		first = targets[0].combatant as Enemy
	elif not foes.is_empty():
		opts["to"] = foes[0]
	if first != null:
		opts["killed"] = first.is_dead()
		opts["windup"] = first.winding()
		opts["combo"] = first in moved_enemies and first.get_status("vulnerable") > 0
	if not results.is_empty():
		opts["delay"] = charge_hit_lag / maxf(Effects.speed, 0.01) + 0.07

	if card_trick_kind(card).begins_with("c_necro_"):
		if results.is_empty() and card_fx_target != null and enemies.has(card_fx_target) and _view_of(card_fx_target) != null:
			opts["to"] = _view_of(card_fx_target)
			opts["killed"] = card_fx_target.is_dead()
		opts.merge(_necro_fx_opts(), true)
		necro_fx = {}
	return opts



func _show_card_effects_later(args: Array) -> void:
	var kept:= present_delay
	present_delay = 0.0
	callv("_show_card_effects", args)
	present_delay = kept







const CHARGE_FX_IDS:= ["lc_trample", "lc_rush_strike", "lc_x_charge", "tech_lc_hoof_strike"]

var charge_fx_before:= {}

var charge_hit_lag:= 0.0



func _is_charge_card(card: CardData) -> bool:
	if card == null:
		return false
	if card.charge or card.forward_steps > 0:
		return true
	var id:= _card_id(card)
	for head in CHARGE_FX_IDS:
		if id.begins_with(head):
			return true
	return false



func _charge_fx_note(user: Merc, card: CardData = null, rush: bool = false) -> void:
	charge_hit_lag = 0.0
	charge_fx_before.erase(user)

	if not Effects.card_fx_on() or user == null or not merc_views.has(user) or not (rush or _is_charge_card(card)):
		return
	charge_fx_before[user] = { "old_x": merc_views[user].global_position.x, "runup": user.get_status("runup") > 0 and card != null \
		and (card.charge or card.forward_steps > 0), "steps": 0 }



func _charge_fx_moved(user: Merc) -> void:
	if not charge_fx_before.has(user):
		return
	var info: Dictionary = charge_fx_before[user]
	info["steps"] = int(path_charge_now.get(user, 0))
	charge_hit_lag = Effects.charge_hit_time(int(info["steps"]), bool(info["runup"]))

	var wait_fall: float = charge_hit_lag + 0.05
	for view in enemy_views:
		if is_instance_valid(view):
			view.fall_delay = wait_fall
	if is_inside_tree():
		get_tree().create_timer(wait_fall + 0.05).timeout.connect(_charge_fall_reset)


func _charge_fall_reset() -> void:
	for view in enemy_views:
		if is_instance_valid(view):
			view.fall_delay = 0.0



func _attack_or_charge(style: String, user: Merc, view: CombatantView, results: Array, options: Dictionary) -> void:
	var info: Dictionary = charge_fx_before.get(user, {})
	charge_fx_before.erase(user)
	if info.is_empty():
		fx.attack(style, view, results, options)
		return

	view.body.modulate.a = 0.0
	_start_charge_fx(style, view, results, options, info)


func _start_charge_fx(style: String, view: CombatantView, results: Array, options: Dictionary, info: Dictionary) -> void:
	for i in 2:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if not is_instance_valid(view):
		return
	view.body.modulate.a = 1.0
	if fx == null or not is_instance_valid(fx):
		return
	var contact:= -1.0
	for result in results:
		if is_instance_valid(result["view"]):
			contact = result["view"].body.get_global_rect().position.x
			break
	if contact < 0.0 and not results.is_empty() and not _living_enemies().is_empty():
		contact = _view_of(_living_enemies()[0]).body.get_global_rect().position.x
	var steps: int = int(info["steps"])
	var runup: bool = info["runup"]
	var hit_at: float = fx.charge(view, float(info["old_x"]) - view.global_position.x, contact, steps, runup)

	var times:= Effects.charge_times(steps, runup)
	var hoof:= fx.create_tween()
	hoof.tween_interval(Effects.t(times["crouch"]))
	hoof.tween_callback(_play_sound.bind("fx_hooves", lerpf(1.08, 0.9, clampf(steps / 4.0, 0.0, 1.0))))

	if steps >= 3:
		hoof.tween_interval(Effects.t(0.11))
		hoof.tween_callback(_play_sound.bind("fx_hooves", 0.82))
	if results.is_empty():
		return
	var land:= options.duplicate()
	land["no_lunge"] = true
	land["lead"] = 0.0
	var later:= fx.create_tween()
	later.tween_interval(hit_at)
	later.tween_callback(func():
		if is_instance_valid(view):
			fx.attack(style, view, results, land))





func _living_mercs() -> Array[Merc]:
	var living: Array[Merc] = []
	for merc in mercs:
		if not merc.is_dead():
			living.append(merc)
	return living



func _kit_party() -> Array:
	var list: Array = []
	for merc in party + mercs:
		if merc != null and not merc.escort and merc not in list:
			list.append(merc)
	return list



func _living_enemies() -> Array[Enemy]:
	var living: Array[Enemy] = []
	for enemy in enemies:
		if not enemy.is_dead() and not enemy.hostage:
			living.append(enemy)
	return living



func _line_enemies() -> Array[Enemy]:
	var line: Array[Enemy] = []
	for enemy in enemies:
		if not enemy.is_dead():
			line.append(enemy)
	return line



func _crew() -> Array[Merc]:
	var crew: Array[Merc] = []
	for merc in _living_mercs():
		if not merc.escort:
			crew.append(merc)
	return crew





func provoked_target(target: Enemy) -> Enemy:
	if target == null or target.is_dead():
		return target
	var line:= _living_enemies()
	var at:= line.find(target)
	if at < 0:
		return target
	for i in line.size():
		var one: Enemy = line[i]
		if one.get_status("provoke_all") > 0 or (one.get_status("provoke") > 0 and absi(i - at) <= 1):
			return one
	return target



func provoke_guarded() -> Array[Enemy]:
	var guarded: Array[Enemy] = []
	for one in _living_enemies():
		if provoked_target(one) != one or one.get_status("provoke") > 0 or one.get_status("provoke_all") > 0:
			guarded.append(one)
	return guarded




func enemy_hidden(enemy: Enemy, card: CardData = null, owner = null) -> bool:
	return enemy != null and enemy.get_status("hide") > 0 and not (card != null and card.ignore_dodge) and not remake_sees(owner, card)



func _rear_target(card: CardData) -> Enemy:
	var line:= _living_enemies()
	var rear: Enemy = line[-1]
	for i in range(line.size() - 1, -1, -1):
		if not enemy_hidden(line[i], card):
			rear = line[i]
			break
	return provoked_target(rear)



func _provoke_block(enemy: Enemy) -> int:
	var biggest:= 0
	for action: Dictionary in enemy.pattern:
		biggest = maxi(biggest, int(action.get("block", 0)))
	return maxi(ceili(biggest / 2.0), 1) if biggest > 0 else maxi(ceili(enemy.max_hp / 10.0), 1)



func _reachable_enemies(reach: int) -> Array[Enemy]:
	var reachable: Array[Enemy] = []
	for enemy in _living_enemies():

		if reachable.size() < reach or belly:
			reachable.append(enemy)
	return reachable



func _enemy_target(enemy: Enemy) -> Merc:


	return _kin_redirect_491(enemy, _necro_veil_redirect(_enemy_target_before_veil(enemy)))



func _enemy_target_before_veil(enemy: Enemy) -> Merc:
	var living:= _living_mercs()
	if living.is_empty():
		return null

	if _action_of(enemy).get("snipe", false) and _snipe_target(enemy) != null:
		return _snipe_target(enemy)

	if enemy.called_by != null and enemy.called_by in living:
		return enemy.called_by

	if decoy != null and decoy in living:
		return decoy


	return _path_proxy(_taunt_cover(_aimed_target(enemy, living), living), living)



func _aimed_target(enemy: Enemy, living: Array[Merc]) -> Merc:

	if _action_of(enemy).get("snipe", false) and _snipe_target(enemy) in living:
		return _snipe_target(enemy)

	if enemy.lured_by != null and not enemy.lured_by.is_dead():
		return enemy.lured_by

	if _action_of(enemy).get("target_back", false):
		return _cover_for(living[-1], living)

	if _action_of(enemy).get("target_tough", false):
		return _toughest(living)
	if _action_of(enemy).get("target_front", false):
		return living[0]

	if _action_of(enemy).get("sweep", false):
		return living[0]
	return _cover_for(living[mini(enemy.target_position, living.size() - 1)], living)




func _taunt_cover(target: Merc, living: Array) -> Merc:
	if target == null or taunter == null or taunter not in living or target not in living:
		return target
	return taunter if absi(living.find(taunter) - living.find(target)) <= 1 else target



func taunt_guarded() -> Array[Merc]:
	var guarded: Array[Merc] = []
	var living:= _living_mercs()
	if taunter == null or taunter not in living:
		return guarded
	var at:= living.find(taunter)
	for i in range(maxi(at - 1, 0), mini(at + 2, living.size())):
		guarded.append(living[i])
	return guarded



func _toughest(living: Array) -> Merc:
	var best: Merc = living[0]
	for merc in living:
		if merc.hp > best.hp:
			best = merc
	return best




func _sturdy_of(who: Combatant) -> int:
	if who is Enemy:
		return who.sturdy()
	if who is Merc:
		var front: bool = not _living_mercs().is_empty() and _living_mercs()[0] == who

		return who.sturdy() + Supplies.stat("sturdy_all") + (Supplies.stat("sturdy_front") + who.gear_stat("front_sturdy") if front else 0) + _front_guard() + crown_sturdy(who)
	return 0



func _front_guard() -> int:
	var living:= _living_mercs()
	return Notables.stat(living[0], "front_guard") if not living.is_empty() else 0



func sturdy_sources(merc: Merc) -> String:
	var parts: PackedStringArray = []
	var born: int = Notables.stat(merc, "sturdy")
	if merc.sturdy() - born > 0:
		parts.append("%s %d" % [Equipment.item_name(merc.armor_item) if merc.armor_item != "" else L.t("battle.calc.fitting"), merc.sturdy() - born])
	if born > 0:
		parts.append("%s %d" % [L.t(Notables.NOTABLES[merc.notable]["power"]), born])
	var front: bool = not _living_mercs().is_empty() and _living_mercs()[0] == merc
	if _front_guard() > 0:
		parts.append("%s %d" % [L.t(Notables.NOTABLES[_living_mercs()[0].notable]["power"]), _front_guard()])
	if front and merc.gear_stat("front_sturdy") > 0:
		parts.append(L.t("battle.calc.front_sturdy", { "item_name": Equipment.item_name(merc.gear_with("front_sturdy")), "gear_stat": merc.gear_stat("front_sturdy") }))
	if crown_sturdy(merc) > 0:
		parts.append("%s %d" % [_crown_label(merc), crown_sturdy(merc)])
	for id in Run.supplies:
		var info: Dictionary = Supplies.SUPPLIES.get(id, {})
		var amount: int = info.get("sturdy_all", 0) + (info.get("sturdy_front", 0) if front else 0)
		if amount > 0 and Supplies.enabled:
			parts.append("%s %d" % [L.t(info["name"]), amount])
	return L.t("battle.sep.comma").join(parts)




func _cover_for(target: Merc, living: Array) -> Merc:
	var index:= living.find(target)
	while index > 0 and living[index].get_status("hide") > 0:
		index -= 1
	return living[index]



func card_block_reason(card: CardData, user: Merc) -> String:


	if card.soul_cost > 0 and not DeadBand.can_spend(DeadBand.card_soul_cost(card, mercs)):
		return L.t("dead470.block.souls", { "n": DeadBand.card_soul_cost(card, mercs) })

	if card.necro_trick == "torrent" and necro_torrent_used >= DeadBand.torrent_uses():
		return L.t("r488.block.torrent", { "n": DeadBand.torrent_uses() })


	if (card.bone_cost or card.bone_wall) and _necro_bone(user, card.bone_wall) == null and not (card.bone_cost and corpse_up()):
		return L.t("dead452.block.no_bones")

	if card.necro_trick in CardData.NECRO_NEEDS_CORPSE and not corpse_up():
		return L.t("r4875.block.no_corpse")
	if card.necro_trick in ["shave", "brand"] and _necro_bone_count(user) <= 0:
		return L.t("dead452.block.no_bones")

	if card.necro_trick in ["order", "rebuild", "carve"] and _necro_bone_count(user) <= 0:
		return L.t("dead452.block.no_bones")

	var reason_489:= _necro_block_489(card, user)
	if reason_489 != "":
		return reason_489

	var reason_490:= _necro_block_490(card, user)
	if reason_490 != "":
		return reason_490

	var reason_491:= _kin_block_491(card, user)
	if reason_491 != "":
		return reason_491
	if card.necro_trick == "kguard" and (DeadBand.necromancer(mercs) == null or DeadBand.necromancer(mercs).is_dead()):
		return L.t("r487.block.no_necro")

	var reason_502:= _r502_block(user)
	if reason_502 != "":
		return reason_502

	if user != null and user.get_status(DAZE) > 0:
		return L.t("battle.block.dazed", { "display_name": MercTypes.shown_name(user.display_name) })
	if user != null and card.self_statuses.has("hide") and not _living_mercs().is_empty() and _living_mercs()[0] == user:
		return L.t("battle.block.hide_front")

	if user != null and card.mimic and _mimic_source(user).is_empty():
		return L.t("battle.block.no_attack_yet")

	if user != null and card.damage > 0 and user in no_attack_mercs:
		return L.t("battle.block.breather", { "display_name": MercTypes.shown_name(user.display_name) })

	if user != null and (card.damage > 0 or card.block_strike > 0) and user in throw_locked:
		return L.t("battle.block.thrown", { "display_name": MercTypes.shown_name(user.display_name) })

	if user != null and user.gear_stat("no_block_cards") > 0 and _is_block_card(card):
		return L.t("battle.block.no_block_cards", { "display_name": MercTypes.shown_name(user.display_name), "item_name": Equipment.item_name(user.gear_with("no_block_cards")) })

	if cards_played >= Ev313.SINKING_LIMIT and hand.any(func(one): return one.data != null and one.data.junk == "junk_sinking_heart"):
		return L.t("e313.block.sinking", { "n": Ev313.SINKING_LIMIT })

	return siege_block_reason(card)




func _dodge(merc: Merc, attack: bool = true) -> bool:

	if attack and _r502_parry(merc):
		return true
	var shielded:= false
	if merc.get_status("dodge") <= 0:
		if not attack or not _front_negate_ready(merc):
			return false
		front_negate_used = true
		shielded = true
		_flash_supply("front_negate")
	else:
		merc.add_status("dodge", -1)
		if merc.get_status("dodge") <= 0:
			merc.statuses.erase("dodge")

		if attack and acting_enemy != null:
			_path_venom_cloak(merc, acting_enemy)
	if Effects.enabled and fx != null and merc_views.has(merc):
		var view: CombatantView = merc_views[merc]
		fx.float_text(view.body.get_global_rect().get_center() - Vector2(0, 30), L.t("battle.fx.nullified") if shielded else L.t("battle.fx.dodge"), Color(0.5, 0.95, 0.9), 26)

		view.recoil(-1.0, 22.0)
	return true




func _can_daze(merc: Merc) -> bool:
	return EnemyTypes.daze_enabled and not merc.is_dead() and merc.get_status(DAZE) <= 0 and merc not in daze_rest and not merc.is_immune(DAZE)



func _daze(merc: Merc) -> String:
	if not EnemyTypes.daze_enabled or merc.is_dead() or merc.get_status(DAZE) > 0:
		return ""
	if merc in daze_rest:
		strike_log.append(L.t("battle.strike.daze_recent", { "display_name": MercTypes.shown_name(merc.display_name) }))
		return ""
	if merc.is_immune(DAZE):
		strike_log.append(L.t("battle.strike.daze_immune", { "display_name": MercTypes.shown_name(merc.display_name) }))
		return ""
	merc.add_status(DAZE, 1)

	if merc.get_status(DAZE) <= 0:
		strike_log.append(L.t("battle.strike.daze_shroud", { "display_name": MercTypes.shown_name(merc.display_name) }))
		return ""
	daze_count += 1
	_play_sound("debuff")
	if fx != null:
		fx.weaken([_view_of(merc)], 0.2)
	if Effects.enabled and fx != null and merc_views.has(merc):
		fx.float_text(merc_views[merc].body.get_global_rect().get_center() + Vector2(0, 45), L.t("battle.fx.dazed"), Status.INFO[DAZE]["color"].lightened(0.3), 26)
	return L.t("battle.msg.dazed", { "display_name": MercTypes.shown_name(merc.display_name) })




func _setup_daze(boss_fight: bool) -> void:
	if not EnemyTypes.daze_enabled:
		return
	for enemy in enemies:
		var boss_enemy: bool = boss_fight and (enemy.is_leader or enemy.type_id in EnemyTypes.DAZE_BOSSES)
		if boss_enemy or Equipment.kind(enemy.weapon) == "mace":
			enemy.pattern = EnemyTypes.daze_strongest(enemy.pattern)




func _stagger_windups() -> void:
	var taken:= []
	for enemy in enemies:
		var size: int = enemy.pattern.size()
		var windup:= -1
		for i in size:
			if enemy.pattern[i].get("windup", false):
				windup = i
				break
		if windup < 0:
			continue
		for start in size:

			var when: int = posmod(windup - start, size)
			if when not in taken and not enemy.pattern[posmod(start - 1, size)].get("windup", false):
				enemy.turn_index = start
				taken.append(when)
				break




func _stagger_blocks() -> void:
	if not Enemy.power_enabled:
		return
	var taken:= []
	for enemy in enemies:
		var size: int = enemy.pattern.size()
		if size < 2 or not EnemyTypes.spaces_blocks(enemy.type_id) or enemy.pattern.any(func(action): return action.get("windup", false)):
			continue
		var first:= -1
		for i in size:
			if int(enemy.pattern[i].get("block", 0)) > 0:
				first = i
				break
		if first < 0:
			continue
		for start in size:
			var when: int = posmod(first - start, size) % EnemyTypes.BLOCK_GAP
			if when not in taken:
				enemy.turn_index = start
				taken.append(when)
				break



func _roll_enemy_targets() -> void:
	var count:= _living_mercs().size()
	if count == 0:
		return
	for enemy in _living_enemies():
		enemy.target_position = randi_range(0, mini(enemy.reach, count) - 1)



func swap_mercs(index: int) -> bool:
	if battle_over or input_locked:
		return false
	if index < 0 or index + 1 >= _living_mercs().size():
		return false
	var cost:= swap_cost(index)
	if energy < cost:
		message_label.text = L.t("battle.msg.no_energy")
		return false

	swap_undo.append({ "mercs": mercs.duplicate(), "energy": energy, "supply_swaps_left": supply_swaps_left,
		"free_swap_used": free_swap_used, "rogue_swap": rogue_swap_used.duplicate(), "nimble_swap": nimble_swap_used.duplicate(), "moved": moved_this_turn.duplicate(), "discount": swap_discount_ready, "charged": charged_mercs.duplicate(),

		"guards": _guard_snapshot(), "gear_armor_on": gear_armor_on.duplicate(),

		"once": turn_once.duplicate() })
	if supply_swaps_left > 0 and Supplies.stat("swap_free") <= 0:
		supply_swaps_left -= 1
		_flash_supply("free_swaps")
	elif _free_swap_available():
		free_swap_used = true
	elif _nimble_free_merc(index) != null:
		nimble_swap_used.append(_nimble_free_merc(index))
	else:

		var rogue:= _rogue_free_merc(index)
		if rogue != null:
			rogue_swap_used.append(rogue)
	energy -= cost

	var front:= mercs[index]

	var moved:= [merc_views[front], merc_views[mercs[index + 1]]]
	var old_x:= [moved[0].global_position.x, moved[1].global_position.x]
	mercs[index] = mercs[index + 1]
	mercs[index + 1] = front
	for one in [mercs[index], mercs[index + 1]]:
		if one not in moved_this_turn:
			moved_this_turn.append(one)
		_remake2_moved(one)


	if (mercs[index].gear_stat("charge_double") > 0 or Equipment.ITEMS.get(mercs[index].weapon, {}).get("gear_cond", "") == "charged") and mercs[index] not in charged_mercs:
		charged_mercs.append(mercs[index])
	_sync_party()

	for one in [mercs[index], mercs[index + 1]]:
		var guard: int = one.gear_stat("swap_block")

		if guard > 0 and _once_gear(one, "swap_block"):
			one.block += guard
			_gear_notice(one, L.t("battle.fx.block_plus", { "n": guard }), Effects.GUARD_COLOR)
	_refresh_gear_armor()

	if Supplies.stat("swap_card_discount") > 0 and not swap_discount_used:
		swap_discount_ready = true
	if Effects.enabled:
		_animate_swap.call_deferred(moved, old_x)
	message_label.text = L.t("battle.msg.swapped", { "display_name": MercTypes.shown_name(mercs[index + 1].display_name), "display_name2": MercTypes.shown_name(mercs[index].display_name) })
	Guide.did(self, "swap")
	_play_sound("draw")
	_refresh_ui()
	return true



func undo_swap() -> bool:
	if swap_undo.is_empty() or battle_over or input_locked:
		return false
	var snap: Dictionary = swap_undo.pop_back()

	var moved:= []
	var old_x:= []
	for i in mercs.size():
		if mercs[i] != snap["mercs"][i] and merc_views.has(mercs[i]):
			moved.append(merc_views[mercs[i]])
			old_x.append(merc_views[mercs[i]].global_position.x)
	mercs.assign(snap["mercs"])
	energy = snap["energy"]
	supply_swaps_left = snap["supply_swaps_left"]
	free_swap_used = snap["free_swap_used"]
	if snap.has("rogue_swap"):
		rogue_swap_used.assign(snap["rogue_swap"])
	if snap.has("nimble_swap"):
		nimble_swap_used.assign(snap["nimble_swap"])
	moved_this_turn.assign(snap["moved"])
	swap_discount_ready = snap["discount"]
	if snap.has("charged"):
		charged_mercs.assign(snap["charged"])

	if snap.has("guards"):
		for merc in snap["guards"]:
			merc.armor = snap["guards"][merc][0]
			merc.block = snap["guards"][merc][1]
		gear_armor_on = snap["gear_armor_on"]
	if snap.has("once"):
		turn_once = snap["once"]
	_sync_party()
	if Effects.enabled:
		_animate_swap.call_deferred(moved, old_x)
	message_label.text = L.t("battle.msg.swap_undone")
	_play_sound("draw")
	_refresh_ui()
	return true



func _guard_snapshot() -> Dictionary:
	var guards:= {}
	for merc in mercs:
		guards[merc] = [merc.armor, merc.block]
	return guards



func _forget_swaps() -> void:
	swap_undo.clear()



func _animate_swap(moved: Array, old_x: Array) -> void:
	for i in moved.size():
		if is_instance_valid(moved[i]):
			moved[i].slide_from(old_x[i] - moved[i].global_position.x)




func swap_cost(index: int) -> int:

	var heavy:= 0
	for merc in [mercs[index], mercs[index + 1]]:
		heavy = maxi(heavy, merc.gear_stat("swap_cost"))

		if DeadBand.giant_size(merc) >= DeadBand.GIANT_HEAVY_SIZE:
			heavy = maxi(heavy, 1)
	return _swap_base_cost(index) + heavy


func _swap_base_cost(index: int) -> int:


	if Supplies.stat("swap_free") > 0 or supply_swaps_left > 0 or Origins.stat(Run.origin, "swap_free", 0) > 0:
		return 0

	if _free_swap_available():
		return 0
	var cost:= SWAP_COST
	var pair:= [mercs[index], mercs[index + 1]]

	if _nimble_free_merc(index) != null:
		return 0
	if pair.any(func(merc): return Traits.any(merc.traits, "swap", "free")):
		cost = 0
	elif _rogue_free_merc(index) != null:

		cost = 0
	if pair.any(func(merc): return Traits.any(merc.traits, "swap", "slow")):
		cost += 1
	return cost



func _rogue_free_merc(index: int) -> Merc:
	if index < 0 or index + 1 >= mercs.size():
		return null
	if Supplies.stat("swap_free") > 0 or supply_swaps_left > 0 or Origins.stat(Run.origin, "swap_free", 0) > 0 or _free_swap_available():
		return null
	var pair:= [mercs[index], mercs[index + 1]]
	if _nimble_free_merc(index) != null:
		return null
	if pair.any(func(merc): return Traits.any(merc.traits, "swap", "free")):
		return null
	for merc in pair:
		if rogue_swap_left(merc):
			return merc
	return null



# 騎兵の「身軽」: 自分が関わる並び替えは、自分のターンごとに 1回まで、エナジーがかからない。
# ほかの理由（備品・特性など）でただになる並び替えでは使わない。
func _nimble_free_merc(index: int) -> Merc:
	if index < 0 or index + 1 >= mercs.size():
		return null
	if Supplies.stat("swap_free") > 0 or supply_swaps_left > 0 or Origins.stat(Run.origin, "swap_free", 0) > 0 or _free_swap_available():
		return null
	var pair:= [mercs[index], mercs[index + 1]]
	if pair.any(func(merc): return Traits.any(merc.traits, "swap", "free")):
		return null
	for merc in pair:
		if merc != null and not merc.is_dead() and merc.perk_stat("own_swap_free") > 0 and merc not in nimble_swap_used:
			return merc
	return null



func rogue_swap_left(merc: Merc) -> bool:
	return merc != null and not merc.is_dead() and merc.line() == "ならず者" and merc not in rogue_swap_used



func _free_swap_available() -> bool:
	return not free_swap_used and _living_mercs().any(func(merc: Merc) -> bool: return merc.perk_stat("free_swap") > 0)



func _sync_party() -> void:

	if is_duel():
		var rest: Array[Merc] = []
		for merc in party:
			if not merc.is_dead():
				rest.append(merc)
		party = rest
		return


	var kept: Array[Merc] = []
	for merc in start_order:
		if not merc.is_dead() and (merc in mercs or merc in fled_mercs):
			kept.append(merc)
	for merc in _living_mercs():



		if merc not in kept and not merc.escort and not merc.history.get("beckon_temp", false) and not merc.history.get("necro_temp", false):
			kept.append(merc)
	party = kept



func is_duel() -> bool:
	return contract.get("duel", false)




func _start_battle() -> void:

	CardData.live_arrows = 0
	CardData.live_clue_full = false

	CardData.live_loot_full = false

	Chatter.begin(self)

	Tally.start_fight(_crew())

	for merc in mercs:
		merc.armor_lock = false

	DeadBand.sync_tech_cards(mercs)

	for merc in mercs:
		for path in merc.cards:
			var data:= load(path) as CardData

			var kept_names: Array = merc.keepsake_names(path)
			for i in merc.cards[path]:

				var one: CardData = merc.card_data(path) if i == 0 else data
				var kept_at: int = i - (merc.cards[path] - kept_names.size())
				if kept_at >= 0 and kept_at < kept_names.size():
					one = Merc.as_keepsake(one, kept_names[kept_at])

				if i < merc.innate_cards.count(path) and not one.innate:
					one = one.duplicate() as CardData
					one.innate = true
					if one.source_path == "":
						one.source_path = path
				draw_pile.append(CardInstance.new(one, merc))


	for i in Run.next_fatigue + Run.start_fatigue():
		draw_pile.append(CardInstance.new(load(FATIGUE_CARD) as CardData))
	Run.next_fatigue = 0

	for merc in mercs:
		for i in Equipment.stat(merc.armor_item, "fatigue"):
			draw_pile.append(CardInstance.new(load(FATIGUE_CARD) as CardData))
	BattleSeed.shuffle(draw_pile)

	_e313_battle_start()

	for merc in _living_mercs():
		if merc.perk_stat("start_aim") > 0:
			merc.add_status("aim", merc.perk_stat("start_aim"))

		if merc.perk_stat("start_focus") > 0:
			merc.add_status(FOCUS, merc.perk_stat("start_focus"))
		if merc.perk_stat("start_arrows") > 0:
			_make_arrows(merc, merc.perk_stat("start_arrows"))

		if merc.perk_stat("start_loot") > 0:
			_path_add_loot(merc.perk_stat("start_loot") * (100 + Supplies.stat("sticky_gold_percent")) / 100, Perks.perk_name("rg_sticky"))
		for ally in _living_mercs():
			if merc.perk_stat("start_allies_strength") > 0:
				ally.add_status("strength", merc.perk_stat("start_allies_strength"))

			if merc.gear_stat("start_allies_strength") > 0:
				ally.add_status("strength", merc.gear_stat("start_allies_strength"))

	_gear_battle_rent()

	_necro_start_470()

	for merc in _living_mercs():
		if merc.line() == "弓" and Supplies.stat("bow_start_aim") > 0:
			merc.add_status("aim", Supplies.stat("bow_start_aim"))
	if Supplies.stat("front_thorns") > 0 and not _living_mercs().is_empty():
		var spiked: Merc = _living_mercs()[0]
		spiked.add_status("thorns", Supplies.THORNS_BY_TIER[clampi(spiked.tier - 1, 0, Supplies.THORNS_BY_TIER.size() - 1)])
	_notables_at_start()

	Chatter.battle_start(self)

	_collector_start()

	_scenes_444_start()

	_trap_note_spots()

	_notables_at_start_410()

	_r502_battle_start()
	_line_supplies_at_start()

	_auto_skills_at_start()

	message_label.text = ""
	if stage == 0 and Run.act == 0 and not contract.has("endless"):
		message_label.text = L.t("battle.msg.click_card")
		if Effects.enabled and fx != null:
			fx.banner(L.t("battle.msg.click_card"), Color(1.0, 0.92, 0.7), 40, 0.4, 1.6)
	if is_duel():
		message_label.text = L.t("battle.msg.duel_start", { "display_name": MercTypes.shown_name(mercs[0].display_name) })
		if Effects.enabled:
			fx.banner(L.t("battle.fx.duel"), Color(1.0, 0.85, 0.3), 44, 0.2, 1.4)

	for enemy in enemies:
		if not enemy.revenant.is_empty():
			message_label.text = L.t("battle.msg.revenant", { "display_name": enemy.display_name, "revenant": enemy.revenant["job"] })
			if Effects.enabled:
				fx.banner(enemy.display_name, Enemy.REVENANT_TINT, 34, 0.3, 1.4)

	if contract.has("mirror"):
		message_label.text = Mirror.short_heading()
		if Effects.enabled:
			fx.banner(L.t("battle.fx.mirror"), Color(0.75, 0.8, 0.95), 34, 0.3, 1.4)

	if contract.get("boss", "") == "final" and DragonEgg.active():
		_egg_final_setup()

	_dragon_blood_468()

	if contract.get("boss", "") == "final" and Run.final_vulnerable > 0:
		for enemy in enemies:
			enemy.add_status("vulnerable", Run.final_vulnerable)

	if Supplies.stat("start_weak") > 0:
		for enemy in enemies:
			enemy.add_status("weak", Supplies.stat("start_weak"))
		_flash_supply("start_weak")

	if Supplies.stat("start_vulnerable") > 0:
		for enemy in enemies:
			enemy.add_status("vulnerable", Supplies.stat("start_vulnerable"))
		_flash_supply("start_vulnerable")
	_flash_supply("start_block_percent")

	if Supplies.head_bag_block() > 0:
		_flash_supply("head_block")

	_head_at_start()
	_crown_at_start()

	for enemy in enemies.duplicate():
		if enemy.has_crown("vanguard") and not enemy.is_dead():
			_roll_enemy_targets()
			_enemy_turn(enemy)
			_resolve_deaths()
			message_label.text = L.t("battle.msg.first_move", { "display_name": enemy.display_name })


	if Supplies.stat("first_turn_sleep") > 0:
		var lulled:= 0
		for enemy in _living_enemies():
			enemy.asleep = true
			enemy.sleep_more = 0 if enemy.is_leader or enemy.type_id == TrueCalamity.SERPENT[TrueCalamity.SERPENT_LEADER] else 1
			lulled += 1
		if lulled > 0:
			message_label.text = L.t("battle.msg.lullaby_sleep")
			_log(message_label.text, "", true)
			_flash_supply("first_turn_sleep")

	_whisper_at_start()
	_start_player_turn()


func _start_player_turn() -> void:
	keg_line_mark()
	turn_number += 1

	_breath_ready()

	_turn_start_416_418()
	Chatter.new_turn(turn_number)
	_forget_swaps()

	for merc in mercs:
		merc.hit_cap = 0
	played_this_turn = []

	turn_once = {}
	parry_lore_used = {}

	_necro_turn_470()

	_kin_turn_491()

	ember_cut_now = 0

	dread_now.clear()

	seal_now.clear()

	_flush_spring()
	for merc in mercs:
		merc.statuses.erase("spring")

	for enemy in enemies:
		enemy.called_by = null

		enemy.purge_now = -1

	_trick_turn()

	_boss_214_turn()

	flee_ready = null
	flee_used = []
	rope_draw_used = false
	stashing = false
	hold_left = 0

	quick_build_used = []

	var before_formation:= formation_bonus(formation_count)
	formation_count = _crew().size()
	var formation:= formation_bonus(formation_count)
	var formation_note:= ""
	if before_formation["draw"] + before_formation["energy"] > formation["draw"] + formation["energy"]:
		formation_note = L.t("battle.formation.broken", { "formation_text": formation_text(formation_count) })
	elif turn_number == 1 and formation["draw"] > 0:

		formation_note = L.t("battle.formation.now", { "formation_count": formation_count, "formation_text": formation_text(formation_count) })

	energy = MAX_ENERGY + Supplies.stat("turn_energy") + (Supplies.stat("first_turn_energy") if turn_number == 1 else 0) + formation["energy"]
	if Supplies.stat("drum_turns") > 0 and turn_number % Supplies.stat("drum_turns") == 0:
		energy += 1
		_flash_supply("drum_turns")

	energy = maxi(energy + next_energy, 0)
	next_energy = 0

	energy = maxi(energy - pouch_energy_debt, 0)
	pouch_energy_debt = 0
	pouch_break.clear()
	pouch_picking = -1

	if saved_energy > 0:
		energy += saved_energy
		_flash_supply("energy_save")

		next_draw_bonus += 1
	saved_energy = 0

	baton_card = null
	baton_used = false
	baton_picking = false
	purse_bought = 0
	tech_draw_used = false
	discard_pending = 0
	keeping = false
	supply_swaps_left = Supplies.stat("free_swaps")

	if turn_number > 1:
		for merc in mercs:
			merc.temp_sturdy = 0
			merc.temp_thorns = 0
	turn_kills = 0
	acting_merc = null
	acting_enemy = null
	Combatant.status_source = ""
	for deed in deeds.values():
		deed["turn"] = 0
	cards_played = 0

	volley_count = 0
	volley_done = false
	last_card_user = null

	_refresh_count_badges()

	last_card_attack = false
	turn_cost_cut = {}
	no_attack_mercs = []

	throw_locked = throw_next
	throw_next = []
	riposte_mercs = {}
	counter_mercs = {}
	reap_used = []
	allies_cut_now = {}
	double_next = []
	twin_mercs = []
	dance_mercs = {}
	attacks_by = {}

	daze_rest = []
	combo_streak = 0
	acted = []
	free_swap_used = false
	rogue_swap_used = []
	nimble_swap_used = []
	gear_kill_used = []

	nameless_kills = {}
	charged_mercs = []
	moved_this_turn = []
	moved_enemies = []
	own_moved = {}
	for marked in enemies:
		marked.lure_mark = 0
	attacked_this_turn = []
	attack_cards_this_turn = 0
	ranged_echo_used = false
	pierce_used = false

	for merc in mercs:
		merc.armor_lock = false
	swap_discount_used = false
	swap_discount_ready = false
	donkey_used = false

	_end_taunt()

	_gear_taunt()
	light_bow_used = []

	if turn_number == 1 and Supplies.stat("rear_dodge") > 0 and not _living_mercs().is_empty():
		_living_mercs()[-1].add_status("dodge", Supplies.stat("rear_dodge"))

	if turn_number == 1:
		for merc in _living_mercs():
			if merc.perk_stat("start_dodge") > 0:
				merc.add_status("dodge", merc.perk_stat("start_dodge"))

			if merc.line() == ROGUE_LINE and Supplies.stat("rogue_start_dodge") > 0:
				merc.add_status("dodge", Supplies.stat("rogue_start_dodge"))
				_flash_supply("rogue_start_dodge")

			if Notables.stat(merc, "start_hide") > 0:
				merc.add_status("hide", Notables.stat(merc, "start_hide"))

	_r502_turn_start()

	if turn_number > 1 and Supplies.stat("turn_armor_percent") > 0:
		for merc in _living_mercs():

			var top: int = int(full_armor.get(merc, 0)) + int(armor_missing.get(merc, 0))
			if top > 0 and merc.armor < top:
				_note_armor_gain(merc, mini(merc.armor + Supplies.part(top, Supplies.stat("turn_armor_percent")), top) - merc.armor)
				merc.armor = mini(merc.armor + Supplies.part(top, Supplies.stat("turn_armor_percent")), top)

	for merc in _living_mercs():
		for gear_id in merc.gear():
			var each_turn: Dictionary = Equipment.ITEMS[gear_id].get("turn_statuses", {})
			for id in each_turn:
				merc.add_status(id, each_turn[id])

			if turn_number == 1:
				var first: Dictionary = Equipment.ITEMS[gear_id].get("first_turn_statuses", {})
				for id in first:
					merc.add_status(id, first[id])

			elif turn_number % 2 == 1:
				var other: Dictionary = Equipment.ITEMS[gear_id].get("other_turn_statuses", {})
				for id in other:
					merc.add_status(id, other[id])

	if egg_unit != null and not egg_unit.is_dead():
		egg_unit.block = (egg_unit.block if _block_stays() else 0) + egg_unit.kept_block
		egg_unit.kept_block = 0
	var poisoned: PackedStringArray = []
	for merc in _living_mercs():



		merc.statuses.erase("brace")


		merc.sash_block = mini(merc.sash_block, merc.block)

		var kept_over: int = merc.block if _block_stays() or remake_keeps_block(merc) else merc.sash_block
		merc.block = kept_over + merc.perk_stat("turn_block") + merc.kept_block
		Tally.clear_block(merc)
		merc.kept_block = 0

		if merc.perk_stat("turn_aim") > 0:
			merc.add_status("aim", merc.perk_stat("turn_aim"))

		if merc.perk_stat("turn_focus") > 0:
			merc.add_status(FOCUS, merc.perk_stat("turn_focus"))
		if merc.perk_stat("turn_parry") > 0:
			merc.add_status("parrying", merc.perk_stat("turn_parry"))
		if _apply_poison(merc):
			poisoned.append(MercTypes.shown_name(merc.display_name))

	if not fences.is_empty():
		for keeper in _living_mercs():
			if keeper.perk_stat("fence_turn_block") > 0:
				for merc in _living_mercs():
					merc.block += keeper.perk_stat("fence_turn_block")

	if Supplies.stat("front_turn_block_percent") > 0 and not _living_mercs().is_empty():
		_living_mercs()[0].block += Supplies.part(_living_mercs()[0].max_hp, Supplies.stat("front_turn_block_percent"))
		_flash_supply("front_turn_block_percent")

	_gear_turn_start()

	_crown_turn_start()

	_path_tech_turn_start()

	_necro_veil_turn_489()

	_x_turn_start()
	_siege_turn_start()

	_remake_turn_start()
	if not poisoned.is_empty():
		message_label.text = L.t("battle.msg.poisoned", { "join": L.t("battle.sep.comma").join(poisoned) })
	if formation_note != "":

		_log(formation_note)

	_necro_turn_490()
	_resolve_deaths()
	if not battle_over:


		var draws: int = HAND_SIZE + Supplies.stat("turn_draw") + (Supplies.stat("first_turn_draw") if turn_number == 1 else 0)

		for merc in _living_mercs():
			draws += merc.perk_stat("turn_draw")
		draws += next_draw_bonus
		next_draw_bonus = 0
		draws += formation["draw"]

		draws = maxi(draws - shackle_next, 0)
		shackle_next = 0
		_draw_cards(mini(draws, draw_pile.size() + discard_pile.size()) if is_duel() else draws)

		if turn_number == 1:
			_draw_innate_rest()

			_kin_quick_draw_491()

		_remake_after_draw()
		_roll_enemy_targets()
		_play_sound("draw")
		fx.banner(L.t("battle.fx.your_turn"), Color(0.7, 0.9, 1.0), 36, 0.4, 0.3)

		if belly:
			_assist()
	_refresh_ui()


func _draw_cards(count: int) -> void:

	var outer: bool = hand_full_depth == 0
	if outer:
		last_burned.clear()
	hand_full_depth += 1
	_draw_cards_inner(count)
	hand_full_depth -= 1
	if outer and not last_burned.is_empty():
		var full_note: String = L.t("battle.msg.hand_full_discard", { "max": MAX_HAND, "cards": L.t("battle.sep.comma").join(last_burned) })
		message_label.text = full_note
		_log(full_note)
	if outer and exhaust_pending > 0:
		_exhaust_hurt()



func is_fatigue(instance: CardInstance) -> bool:
	return instance != null and instance.data != null and (instance.data.resource_path == FATIGUE_CARD or (instance.data.unplayable and instance.data.card_name == "疲労"))



func fatigue_share(extra: CardInstance = null) -> Vector2i:
	var all: Array = hand + draw_pile + discard_pile
	if extra != null:
		all.append(extra)
	return Vector2i(all.filter(func(instance): return is_fatigue(instance)).size(), all.size())



func is_exhausted(extra: CardInstance = null) -> bool:
	var share:= fatigue_share(extra)
	return share.y > 0 and share.x * 100 >= share.y * EXHAUST_PERCENT



func exhaust_amount() -> int:
	return EXHAUST_BASE + maxi(reshuffles - maxi(exhaust_start, 0), 0) * EXHAUST_GROW



func _on_fatigue_drawn(drawn: CardInstance) -> void:
	if not is_fatigue(drawn) or not is_exhausted():
		return
	if exhaust_start < 0:
		exhaust_start = reshuffles
		message_label.text = L.t("battle.msg.exhausted_first")
		_log(message_label.text, "", true)
	exhaust_pending += exhaust_amount()



func _exhaust_hurt() -> void:
	var lost:= exhaust_pending
	exhaust_pending = 0
	var living:= _living_mercs()
	if living.is_empty() or battle_over:
		return
	var merc: Merc = living[0]
	merc.hit_at_one = merc.hp == 1
	merc.hp = maxi(merc.hp - lost, 0)
	_log(L.t("battle.log.exhausted_hurt", { "name": MercTypes.shown_name(merc.display_name), "n": lost }), "", merc.hp <= 0)
	if Effects.enabled and fx != null and _view_of(merc) != null:
		fx.float_text(_view_of(merc).body.get_global_rect().get_center() - Vector2(0, 40), "-%d" % lost, Color(0.85, 0.6, 1.0), 26)
	if merc.hp <= 0:
		_resolve_deaths()



var last_burned: Array[String] = []
var hand_full_depth:= 0


func _draw_cards_inner(count: int) -> void:
	var after_shuffle:= 0
	for i in count:
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				return


			draw_pile = discard_pile
			discard_pile = []
			reshuffles += 1
			_log(L.t("battle.log.reshuffle", { "reshuffles": reshuffles }))


			if Supplies.stat("shuffle_draw") > 0 and _once_supply("shuffle_draw"):
				after_shuffle += Supplies.stat("shuffle_draw")
				_flash_supply("shuffle_draw")

			if reshuffles == 1 and Supplies.stat("first_shuffle_free") > 0:
				_flash_supply("first_shuffle_free")
			elif reshuffles % maxi(Origins.stat(Run.origin, "fatigue_every", 1), 1) == 0:
				draw_pile.append(CardInstance.new(load(FATIGUE_CARD) as CardData))
			BattleSeed.shuffle(draw_pile)
		var drawn: CardInstance = draw_pile.pop_back()


		var was_fatigue:= is_fatigue(drawn)
		if hand.size() >= MAX_HAND:
			discard_pile.append(drawn)
			last_burned.append(drawn.data.shown_name())
			if was_fatigue:
				_on_fatigue_drawn(drawn)
			continue

		if drawn.data.unplayable and not drawn.data.scar and not donkey_used and Supplies.stat("redraw_fatigue") > 0:
			donkey_used = true
			discard_pile.append(drawn)
			_flash_supply("redraw_fatigue")
			_draw_cards_inner(1)
			continue
		hand.append(drawn)
		drew_count += 1
		_on_bad_card_drawn(drawn)
		if was_fatigue:
			_on_fatigue_drawn(drawn)
	if after_shuffle > 0:
		_draw_cards_inner(after_shuffle)



var dread_now:= {}



func _on_bad_card_drawn(drawn: CardInstance) -> void:
	if drawn == null or drawn.data == null:
		return
	if drawn.data.burden:
		energy = maxi(energy - 1, 0)
		_log(L.t("battle.log.burden", { "name": MercTypes.shown_name(drawn.owner.display_name) if drawn.owner != null else "", "card": drawn.data.shown_name() }))
		_bounce_energy()
	if drawn.data.dread and drawn.owner != null:
		dread_now[drawn.owner] = int(dread_now.get(drawn.owner, 0)) + 1
		_log(L.t("battle.log.dread", { "name": MercTypes.shown_name(drawn.owner.display_name), "card": drawn.data.shown_name() }))

	if drawn.data.junk != "":
		_e313_junk_drawn(drawn)



var drawn_note:= ""



func _bounce_energy() -> void:
	if not Effects.enabled or energy_label == null:
		return
	energy_label.pivot_offset = energy_label.size / 2
	var tween:= energy_label.create_tween()
	tween.tween_property(energy_label, "scale", Vector2(1.5, 1.5), 0.12)
	tween.tween_property(energy_label, "scale", Vector2.ONE, 0.2)



func choose_discard(index: int) -> void:
	if discard_pending <= 0 or index < 0 or index >= hand.size():
		return
	var dropped: CardInstance = hand[index]

	if Effects.enabled and fx != null and index < hand_buttons.size() and is_instance_valid(hand_buttons[index]):
		fx.tear_card((hand_buttons[index] as Control).get_global_rect())
	hand.remove_at(index)
	retained.erase(dropped)

	dropped.held = false
	if dropped == kept_card:
		kept_card = null
	discard_pile.append(dropped)
	discard_pending -= 1
	message_label.text = L.t("battle.msg.discarded", { "shown_name": dropped.data.shown_name() })

	_sly([dropped])
	_refresh_ui()



func toggle_keeping() -> void:
	if battle_over or input_locked or Supplies.stat("keep_card") <= 0:
		return
	keeping = not keeping
	message_label.text = L.t("battle.msg.pick_keep") if keeping else ""
	_refresh_ui()




static func formation_bonus(count: int) -> Dictionary:
	return { "draw": 1 if count >= 4 else 0, "energy": 1 if count >= 5 else 0 }



static func formation_text(count: int) -> String:
	var bonus:= formation_bonus(count)
	var parts: PackedStringArray = []
	if bonus["draw"] > 0:
		parts.append(L.t("battle.formation.hand", { "bonus": bonus["draw"] }))
	if bonus["energy"] > 0:
		parts.append(L.t("battle.formation.energy", { "bonus": bonus["energy"] }))
	return L.t("battle.sep.dot").join(parts) if not parts.is_empty() else L.t("battle.formation.none")




static func formation_line(count: int) -> String:
	var bonus:= formation_bonus(count)
	if bonus["draw"] == 0:
		return L.tn("battle.formation.need_hand", int(4 - count), { "v1": (4 - count) })
	if bonus["energy"] == 0:
		return L.tn("battle.formation.line_next", int(5 - count), { "count": count, "formation_text": formation_text(count), "v3": 5 - count })
	return L.t("battle.formation.line", { "count": count, "formation_text": formation_text(count) })




static func formation_change(before: int, after: int) -> String:
	var old:= formation_bonus(before)
	var now:= formation_bonus(after)
	var parts: PackedStringArray = []
	for pair in [["draw", L.t("battle.formation.hand_word")], ["energy", L.t("battle.formation.energy_word")]]:
		var diff: int = now[pair[0]] - old[pair[0]]
		if diff != 0:
			parts.append(L.t("battle.formation.change", { "pair": pair[1], "absi": absi(diff) }))
	if parts.is_empty():
		return ""
	return L.t("battle.sep.dot").join(parts) + ("" if after > before else L.t("battle.formation.lost"))



func hand_picking() -> bool:
	return keeping or discard_pending > 0 or stashing or baton_picking




func choose_stash(index: int) -> void:
	if index < 0 or index >= hand.size():
		return
	var picked: CardInstance = hand[index]
	if picked.held:
		message_label.text = L.t("battle.msg.already_held", { "shown_name": picked.data.shown_name() })
		return
	picked.held = true
	if picked not in stashed:
		stashed.append(picked)
	hold_left -= 1
	if hold_left <= 0 or hand.all(func(one: CardInstance) -> bool: return one.held):
		stashing = false
		hold_left = 0
		message_label.text = L.t("battle.msg.held_card", { "shown_name": picked.data.shown_name() })
	else:
		message_label.text = L.t("battle.msg.held_more", { "shown_name": picked.data.shown_name(), "n": hold_left })
	_refresh_ui()



func finish_holding() -> void:
	if not stashing:
		return
	stashing = false
	hold_left = 0
	message_label.text = L.t("battle.msg.hold_done")
	_refresh_ui()



func flee_back() -> bool:
	if battle_over or input_locked or flee_ready == null or flee_ready.is_dead():
		return false
	var runner: Merc = flee_ready
	var living:= _living_mercs()
	var at: int = living.find(runner)
	if at < 0 or at + 1 >= living.size():
		flee_ready = null
		return false

	_forget_swaps()
	_swap_two(runner, living[at + 1])
	flee_used.append(runner)
	flee_ready = null
	message_label.text = L.t("battle.msg.flee_back", { "display_name": MercTypes.shown_name(runner.display_name) })
	_log(L.t("battle.log.flee_back", { "display_name": MercTypes.shown_name(runner.display_name) }))
	_play_sound("draw")

	var knives: int = runner.gear_stat("flee_strike")

	if knives > 0 and not _living_enemies().is_empty() and _once_gear(runner, "flee_strike"):
		var front_foe: Enemy = _living_enemies()[0]
		var thrown:= _work_hit(runner, front_foe, knives)
		_log(L.t("battle.log.flee_knife", { "display_name": MercTypes.shown_name(runner.display_name), "display_name2": front_foe.display_name, "thrown": thrown }))
		_resolve_deaths()
	_refresh_ui()
	return true



func _swap_two(one: Merc, other: Merc) -> void:
	var views:= [merc_views.get(one), merc_views.get(other)]
	var has_views: bool = views[0] != null and views[1] != null
	var old_x:= [views[0].global_position.x, views[1].global_position.x] if has_views else []
	var a: int = mercs.find(one)
	var b: int = mercs.find(other)
	if a < 0 or b < 0:
		return
	mercs[a] = other
	mercs[b] = one
	for mover in [one, other]:
		if mover not in moved_this_turn:
			moved_this_turn.append(mover)
		_remake2_moved(mover)
	_sync_party()
	_refresh_gear_armor()
	if Effects.enabled and has_views:
		_animate_swap.call_deferred(views, old_x)







const FENCE_LIMIT:= 2
const TRAP_LIMIT:= 1

const FENCE_REBUILD_PERCENT:= 50

const FENCE_IMAGE:= "res://images/fence.png"
const FENCE_COLOR:= Color(0.72, 0.52, 0.3)

const WORK_HIT_COLOR:= Color(1.0, 0.72, 0.38)

var fences: Array = []

var broken_fences: Array = []

var place_boost:= 0

var quick_build_used: Array = []

var pending_blasts: Array = []

var fence_views: Array = []
var fence_row: HBoxContainer



func fence_limit() -> int:
	return FENCE_LIMIT + Supplies.stat("fence_limit_bonus")



func _fence_hp_percent(user: Merc) -> int:
	return user.perk_stat("fence_hp_percent") + user.gear_stat("fence_hp_percent") + Supplies.stat("fence_hp_percent")



func _poison_bonus(user: Merc) -> int:
	return user.perk_stat("poison_bonus") + Supplies.stat("poison_bonus") + (Supplies.stat("rogue_poison_bonus") if user.line() == ROGUE_LINE else 0)



const GROUNDWORK_CARD:= "res://cards/en_timber.tres"



func _line_supplies_at_start() -> void:
	var engineers: Array = _living_mercs().filter(func(merc): return merc.line() == ENGINEER_LINE)
	if engineers.is_empty():
		return
	var builder: Merc = engineers[0]


	if Origins.stat(Run.origin, "start_fence") > 0:
		var top: Merc = engineers[0]
		for one in engineers:
			if one.tier > top.tier:
				top = one
		var timber_card:= load(GROUNDWORK_CARD) as CardData
		var groundwork: int = roundi(_work_number(timber_card, top, timber_card.fence_hp) * (100 + _fence_hp_percent(top)) / 100.0)
		_stand_fence({ "hp": groundwork, "max_hp": groundwork, "thorns": 0, "rebuild": 0, "sturdy": top.perk_stat("fence_sturdy"), "owner": top,
			"name": L.t("battle.groundwork.name") })
		_log(L.t("battle.log.groundwork", { "display_name": MercTypes.shown_name(top.display_name), "hp": groundwork }))
	if Supplies.stat("start_fence_hp") > 0:
		var timber: int = roundi(Supplies.stat("start_fence_hp") * (100 + _fence_hp_percent(builder)) / 100.0)
		_stand_fence({ "hp": timber, "max_hp": timber, "thorns": 0, "rebuild": 0, "sturdy": builder.perk_stat("fence_sturdy"), "owner": builder,
			"name": Supplies.supply_name(Supplies.holder("start_fence_hp")) })
		_log(L.t("battle.log.spare_timber", { "display_name": MercTypes.shown_name(builder.display_name), "timber": timber }))
		_flash_supply("start_fence_hp")
	if Supplies.stat("start_barrels") > 0:
		var packing: int = 100 + builder.perk_stat("barrel_percent") + Supplies.stat("barrel_percent_bonus")
		var keg: int = roundi(Supplies.stat("start_barrels") * packing / 100.0)
		for enemy in _living_enemies():
			enemy.barrel = { "damage": keg, "side": keg / 2, "fuse": 1, "owner": builder, "name": Supplies.supply_name(Supplies.holder("start_barrels")) }
		_log(L.t("battle.log.keg_ready", { "keg": keg }))
		_flash_supply("start_barrels")



func _work_number(card: CardData, user: Merc, base: int) -> int:
	if base <= 0:
		return 0


	return maxi(roundi(user.card_value(card, base) * (100 + place_boost + user.gear_stat("work_percent")) / 100.0), 1) * _work_times(user)



static func work_bonus(user: Merc) -> Array:
	if user == null:
		return [0, 0]
	return [user.get_status("strength"), Merc.DRILL_PERCENT * user.drills.count("arm")]



static func work_boosted(n: int, bonus: Array, strength: bool = true) -> int:
	if n <= 0 or bonus.size() < 2:
		return n
	var out:= n
	if int(bonus[1]) > 0:
		out = (n * (100 + int(bonus[1])) + 50) / 100
	if strength:
		out += int(bonus[0])
	return maxi(out, 0)



func _place_fence(card: CardData, user: Merc) -> void:
	var hp: int = roundi(_work_number(card, user, card.fence_hp) * (100 + _fence_hp_percent(user)) / 100.0)

	hp = work_boosted(hp, work_bonus(user), false)

	hp += cmr_works_plus

	hp += user.gear_stat("fence_plus")

	var fence:= { "level": 1, "hp": hp, "max_hp": hp, "thorns": _work_number(card, user, card.fence_thorns), "rebuild": card.fence_rebuild,
		"sturdy": user.perk_stat("fence_sturdy"), "owner": user, "card": card, "name": card.shown_name() }
	_stand_fence(fence)
	_log(L.t("battle.log.fence_up", { "display_name": MercTypes.shown_name(user.display_name), "hp": hp }))



func _stand_fence(fence: Dictionary) -> void:
	if fences.size() >= fence_limit():
		var worst: Dictionary = fences[0]
		for one in fences:
			if one["hp"] < worst["hp"]:
				worst = one
		fences.erase(worst)
	fences.push_front(fence)
	_play_sound("fx_fence")

	if Effects.card_fx_on():
		_fence_trick.call_deferred("fence_stake", fence)




func _fence_takes(enemy: Enemy) -> bool:

	if (fences.is_empty() and not corpse_up()) or enemy.is_dead():
		return false
	var action:= _action_of(enemy)

	if not action.has("damage") or EnemyTypes.spread_kind(action) != "":
		return false

	if corpse_shield and corpse_up():
		return true
	if action.get("target_back", false):
		return false
	return _fence_front(enemy)



func _fence_front(enemy: Enemy) -> bool:
	var action:= _action_of(enemy)
	if not action.has("damage") or action.get("target_back", false) or EnemyTypes.spread_kind(action) != "":
		return false
	var living:= _living_mercs()
	return not living.is_empty() and _aimed_target(enemy, living) == living[0]



func _guard_layers(front: bool) -> Array:
	var layers: Array = []
	if corpse_up():
		layers.append(corpse)
	if front:
		layers.append_array(fences)
	return layers



func _settle_fences(attacker: Enemy, took: int) -> void:

	if corpse.get("hit", false):
		corpse.erase("hit")
		_corpse_settle(true)
	for fence in fences.duplicate():
		if not fence.get("hit", false):
			continue
		fence.erase("hit")

		if took > 0 and L.t("battle.strike.fence_took", { "took": took }) not in strike_log:
			strike_log.append(L.t("battle.strike.fence_took", { "took": took }))
		var at: int = fences.find(fence)
		if Effects.enabled and fx != null and at < fence_views.size() and fence_views[at] != null:
			var spot: Vector2 = (fence_views[at] as Control).get_global_rect().get_center()
			fx.float_text(spot - Vector2(0, 30), L.t("battle.fx.fence_minus", { "took": took }), FENCE_COLOR.lightened(0.3), 22)


		if fence["thorns"] + fence_level_thorns(fence) > 0 and attacker != null and not attacker.is_dead() and Reach.is_melee(attacker.reach):
			_work_hit(fence["owner"], attacker, fence["thorns"] + fence_level_thorns(fence), 1.0, 1.0, fence.get("card"))

		if fence_reflect > 0 and took > 0 and attacker != null and not attacker.is_dead():
			_work_hit(fence["owner"], attacker, maxi(took * fence_reflect / 100, 1), 1.0, 1.0, fence.get("card"))

		if fence_return > 0 and took > 0 and attacker != null and not attacker.is_dead():
			_work_hit(fence["owner"], attacker, maxi(took * fence_return / 100, 1), 1.0, 1.0, fence.get("card"))
		if fence["hp"] > 0:
			continue
		if fence["rebuild"] > 0:
			fence["rebuild"] -= 1
			fence["hp"] = maxi(fence["max_hp"] * FENCE_REBUILD_PERCENT / 100, 1)
			_log(L.tn("battle.log.fence_rebuilt", int(fence["rebuild"]), { "fence": fence["hp"], "fence2": fence["rebuild"] }))
			_play_sound("fx_fence")
		else:
			fences.erase(fence)
			broken_fences.append(fence)
			_log(L.t("battle.log.fence_broke"))
			_play_sound("fx_fall")




func _work_hit(owner: Merc, enemy: Enemy, amount: int, armor_mult: float = 1.0, block_mult: float = 1.0, card: CardData = null) -> int:
	if amount <= 0 or enemy.is_dead():
		return 0
	_spare_push(owner, card)
	var dealt:= enemy.take_damage(amount, false, -1, armor_mult, block_mult)
	_spare_pop()
	Tally.note_attack(owner, enemy, null, dealt, 0)

	if not enemy.barrel.is_empty() and enemy not in pending_blasts:
		pending_blasts.append(enemy)
	if owner != null:
		owner.add_history("dealt", dealt)
	if Effects.enabled and fx != null and enemies.has(enemy):
		var view:= _view_of(enemy)
		fx.float_text(view.body.get_global_rect().get_center() - Vector2(0, 20), str(dealt), WORK_HIT_COLOR, 26)
		view.recoil(1.0, 8.0)
	return dealt



func _set_trap(enemy: Enemy, card: CardData, user: Merc) -> void:
	_set_trap_tile(trap_tile_of(enemy), card, user)



func _set_barrel(enemy: Enemy, card: CardData, user: Merc) -> void:

	var packing: int = 100 + user.perk_stat("barrel_percent") + Supplies.stat("barrel_percent_bonus")
	var damage: int = roundi((_work_number(card, user, card.barrel_damage) + user.perk_stat("barrel_damage") + user.gear_stat("barrel_plus")) * packing / 100.0)

	damage += _remake5_take_barrel_plus()
	var side: int = roundi(_work_number(card, user, card.barrel_side) * packing / 100.0) if card.barrel_side > 0 else damage / 2
	if user.perk_stat("barrel_full_side") > 0:
		side = damage

	var bonus:= work_bonus(user)
	damage = work_boosted(damage, bonus)
	side = work_boosted(side, bonus)

	damage = keg_percent_410(user, damage)
	side = keg_percent_410(user, side)

	enemy.barrel = { "damage": damage, "side": side, "fuse": 0, "owner": user, "card": card, "name": card.shown_name(), "bonus": bonus }
	if card.barrel_armor_break:
		enemy.barrel["armor_mult"] = EnemyTypes.ARMOR_BREAK_MULTIPLIER
	if card.barrel_grow > 0:
		enemy.barrel["grow"] = card.barrel_grow




func _work_spots(count: int, kind: String, user: Merc = null, reach: int = KEG_REACH) -> Array:
	var free:= []
	var taken:= []
	var line:= _living_enemies()
	if kind == "barrel" and not keg_any_range(user):
		line = line.slice(0, reach)
	for enemy in line:
		var has: bool = not enemy.traps.is_empty() if kind == "trap" else not enemy.barrel.is_empty()
		(taken if has else free).append(enemy)
	return (free + taken).slice(0, count)




func _spring_traps(enemy: Enemy, acting: bool) -> bool:
	_trap_sync()
	if enemy.traps.is_empty() or enemy.is_dead():
		return false
	var stop:= false
	var sprung: Array = enemy.traps.duplicate()
	enemy.traps.clear()

	if enemy not in remake_trap_hurt:
		remake_trap_hurt.append(enemy)

	_remake3_trap_poison(enemy)
	_remake4_keg_poison(enemy)

	_remake5_trap_sprung(enemy)
	_play_sound("fx_trap_snap")
	for trap in sprung:

		spent_traps.append([trap_tile_of(enemy), trap.duplicate(true), turn_number])
		if chain_traps and not trap.get("chained", false):
			var neighbor:= _living_neighbor(enemy, 1)
			if neighbor == null:
				neighbor = _living_neighbor(enemy, -1)
			if neighbor != null:
				var copy: Dictionary = trap.duplicate(true)
				copy["chained"] = true
				neighbor.traps.append(copy)
				_log(L.t("battle.log.trap_chain", { "display_name": neighbor.display_name }))
		var notes: PackedStringArray = []
		if trap["damage"] > 0 and not enemy.is_dead():
			notes.append(L.t("battle.trap.damage", { "_work_hit": _work_hit(trap["owner"], enemy, trap["damage"], float(trap.get("armor_mult", 1.0)), 1.0, trap.get("card")) }))
		for id in trap["statuses"]:
			if not enemy.is_dead():
				enemy.add_status(id, trap["statuses"][id])
				notes.append("%s %d" % [Status.display_name(id), trap["statuses"][id]])

		if trap["vulnerable"] > 0 and not enemy.is_dead():
			enemy.add_status("vulnerable", trap["vulnerable"])
			notes.append(L.t("battle.trap.vulnerable", { "trap": trap["vulnerable"] }))
		if trap["flinch"] and not enemy.is_dead():
			notes.append(L.t("battle.trap.staggered"))
			if acting:
				stop = true
				enemy.turn_index = 0
			else:
				enemy.flinched = true
			if Effects.enabled and fx != null:
				fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 46), L.t("battle.fx.staggered"), Color(1.0, 0.85, 0.3), 28)
		if trap["push"] and not enemy.is_dead() and _swap_enemy_back(enemy):
			notes.append(L.t("battle.trap.pushed"))

		_remake5_trap_effects(trap, notes)

		_path_trap_effects_343(enemy, notes)

		next_draw_bonus += trap["draw"]
		_log(L.t("battle.log.trap_sprung", { "display_name": enemy.display_name, "trap": trap["name"], "join": L.t("battle.sep.comma").join(notes) }))

	_remake5_trap_again(enemy, sprung)

	_path_trap_after_343(enemy, sprung)
	if Effects.enabled and fx != null and enemies.has(enemy):
		fx.weaken([_view_of(enemy)])

		var first_trap: Dictionary = sprung[0] if not sprung.is_empty() else {}
		var trap_kind:= "trap_snap"
		if Dictionary(first_trap.get("statuses", {})).has("poison"):
			trap_kind = "trap_smoke"
		elif first_trap.get("push", false) or first_trap.get("flinch", false):
			trap_kind = "trap_pit"
		_trick(trap_kind, enemy)
	return stop or enemy.is_dead()



func _blast(enemy: Enemy) -> void:
	var keg: Dictionary = enemy.barrel
	if keg.is_empty():
		return
	enemy.barrel = {}

	_remake4_keg_poison(enemy)
	var at:= enemies.find(enemy)
	var victims:= []



	var numbers:= keg_numbers(keg)

	if not enemy.is_dead():
		victims.append([enemy, numbers[0], keg_armor_times(keg, true)])

	for near in keg_sides(enemy):
		victims.append([near, numbers[1], keg_armor_times(keg, false)])
	_remake5_on_blast(victims)
	var parts: PackedStringArray = []
	for victim in victims:
		parts.append("%s %d" % [victim[0].display_name, _work_hit(keg["owner"], victim[0], victim[1], victim[2], POWDER_TIMES, keg.get("card"))])
	_play_sound("fx_blast")
	if Effects.enabled and fx != null and at >= 0:
		var spot: Vector2 = enemy_views[at].body.get_global_rect().get_center()
		fx.float_text(spot - Vector2(0, 60), L.t("battle.fx.blew"), Effects.FIRE_COLOR, 30)
		fx.gather(enemy_views[at], Effects.FIRE_COLOR)
		fx.shake(6.0)

		var flames: Array = []
		for victim in victims:
			if victim[0] != enemy:
				flames.append(victim[0])
		_trick("keg_blast", enemy_views[at], { "sides": _views_of(flames.filter(func(one): return enemies.has(one))) })
	_log(L.t("battle.log.keg_blew", { "display_name": enemy.display_name, "join": L.t("battle.sep.comma").join(parts) }))

	_keg_self_hurt_410(keg)

	var backfire: int = Supplies.stat("blast_backfire")
	if backfire > 0 and not _living_mercs().is_empty():
		var scorched: Merc = _living_mercs()[0]
		var burned:= scorched.take_damage(backfire)
		_log(L.t("battle.log.fire_spread", { "display_name": scorched.display_name, "burned": burned }))
		_flash_supply("blast_backfire")
		if Effects.enabled and fx != null and merc_views.has(scorched):
			fx.float_text(merc_views[scorched].body.get_global_rect().get_center() - Vector2(0, 20), str(burned), Effects.FIRE_COLOR, 24)

	_path_after_blast_343(enemy)

	if chain_kegs:
		var nearest: Enemy = null

		var spot_at:= keg_line_index(enemy)
		for other in enemies:
			if other == enemy or other.is_dead() or other.barrel.is_empty():
				continue
			if nearest == null or absi(keg_line_index(other) - spot_at) < absi(keg_line_index(nearest) - spot_at):
				nearest = other
		if nearest != null:
			_log(L.t("battle.log.chain_blast", { "display_name": nearest.display_name }))
			_blast(nearest)



static func keg_armor_times(keg: Dictionary, center: bool) -> float:
	var extra: float = maxf(float(keg.get("armor_mult", 1.0)) - 1.0, 0.0) if center else 0.0
	return POWDER_TIMES + extra



func _blast_pending() -> void:
	var waiting:= pending_blasts.duplicate()
	pending_blasts.clear()
	for enemy in waiting:
		_blast(enemy)



func _detonate(count: int, preferred: Enemy = null) -> int:
	var kegs: Array = enemies.filter(func(enemy): return not enemy.barrel.is_empty() and not enemy.is_dead())
	if preferred != null and preferred in kegs:
		kegs.erase(preferred)
		kegs.push_front(preferred)
	var done:= 0
	for enemy in kegs:
		if done >= count:
			break
		_blast(enemy)
		done += 1
	return done



func _use_works(card: CardData, user: Merc, target: Enemy, debuffed: Array, guarded: Array) -> void:
	if user.is_dead():
		return
	_trap_sync()
	if card.fence_hp > 0:
		_place_fence(card, user)

		if user.perk_stat("fence_cost_cut") > 0 and user not in quick_build_used and not echoing:
			quick_build_used.append(user)

		if Supplies.stat("fence_draw") > 0 and user.line() == ENGINEER_LINE and not rope_draw_used and not echoing:
			rope_draw_used = true
			_draw_cards(Supplies.stat("fence_draw"))
			_flash_supply("fence_draw")
	if card.fence_heal > 0:
		var add:= _work_number(card, user, card.fence_heal)
		for fence in fences:
			fence["max_hp"] += add
			fence["hp"] += add
	if card.fence_repair and not fences.is_empty():
		var worn: Dictionary = fences[0]
		for fence in fences:
			if fence["max_hp"] - fence["hp"] > worn["max_hp"] - worn["hp"]:
				worn = fence
		worn["hp"] = worn["max_hp"]
	if card.fence_clear and not fences.is_empty() and not _living_mercs().is_empty():
		var torn: Dictionary = fences.pop_front()
		_give_block(card, _living_mercs()[0], torn["hp"])
		guarded.append(merc_views[_living_mercs()[0]])
	if card.fence_restore and not broken_fences.is_empty():
		var back: Dictionary = broken_fences.pop_back()
		back["hp"] = maxi(back["max_hp"] * FENCE_REBUILD_PERCENT / 100, 1)
		_stand_fence(back)
	if card.armor_all > 0:
		for merc in _living_mercs():
			_note_armor_gain(merc, user.card_value(card, card.armor_all))
			merc.armor += user.card_value(card, card.armor_all)
			guarded.append(merc_views[merc])

	if card.places_trap():

		var trap_tiles_to: Array = [trap_tile_of(target)] if card.trap_count == 0 and target != null else _trap_free_tiles(maxi(card.trap_count, 1))

		if card.trap_count == 0 and trap_tile_pick >= 0:
			trap_tiles_to = [trap_tile_pick]
		if card.x_kind == "traps" and card.x_value >= 0:
			trap_tiles_to = _trap_free_tiles(card.x_value)
		var line_now:= _line_enemies()
		for tile in trap_tiles_to:
			if tile >= 0:
				_set_trap_tile(tile, card, user)
				if tile < line_now.size() and _view_of(line_now[tile]) not in debuffed:
					debuffed.append(_view_of(line_now[tile]))
		_play_sound("fx_trap")
	if card.barrel_damage > 0:
		var keg_spots: Array = [target] if card.barrel_count == 0 else _work_spots(card.barrel_count, "barrel", user, maxi(card.reach, KEG_REACH))
		for enemy in keg_spots:
			if enemy != null and not enemy.is_dead():
				_set_barrel(enemy, card, user)
				if _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))
		_play_sound("fx_keg")

	if card.trap_trigger and target != null and not target.is_dead():
		_spring_traps(target, false)

	var trapped: Array = _living_enemies().filter(func(enemy): return not enemy.traps.is_empty())
	for id in card.trapped_statuses:
		for enemy in trapped:
			enemy.add_status(id, card.st("trapped_statuses", id, user.card_tier()))
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))
	if not card.per_trap_statuses.is_empty() and not trapped.is_empty():
		for enemy in _living_enemies():
			for id in card.per_trap_statuses:
				enemy.add_status(id, card.st("per_trap_statuses", id, user.card_tier()) * trapped.size())
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))

	if card.barrel_boost > 0:
		var refill: Enemy = target if target != null and not target.barrel.is_empty() else null
		if refill == null:
			for enemy in _living_enemies():
				if not enemy.barrel.is_empty():
					refill = enemy
					break
		if refill != null:
			refill.barrel["damage"] += _work_number(card, user, card.barrel_boost)

	if card.detonate > 0:
		var blown:= _detonate(card.detonate, target)
		if card.blast_all > 0 and blown > 0:
			for enemy in _living_enemies():
				_work_hit(user, enemy, user.card_value(card, card.blast_all) * blown, POWDER_TIMES, POWDER_TIMES, card)

	if card.front_ally_damage > 0 and user.perk_stat("fire_safe") <= 0 and not _living_mercs().is_empty():
		_living_mercs()[0].take_damage(card.front_ally_damage)
	if card.places_work():
		place_boost = 0
	place_boost += card.place_boost



func _reverse_enemies() -> void:
	var order:= _living_enemies()
	for enemy in order:
		_move_enemy(enemy, true, false)

	var after:= _living_enemies()
	if after == order and order.any(func(enemy: Enemy) -> bool: return enemy.immovable()):
		return
	for enemy in order:
		if after.find(enemy) != order.find(enemy) or not enemy.immovable():
			_note_moved(enemy)


func choose_kept(index: int) -> void:
	if index < 0 or index >= hand.size():
		return

	if hand[index].held:
		message_label.text = L.t("battle.msg.already_held", { "shown_name": hand[index].data.shown_name() })
		return
	kept_card = null if kept_card == hand[index] else hand[index]
	keeping = false
	message_label.text = L.t("battle.msg.keep_card", { "shown_name": kept_card.data.shown_name() }) if kept_card != null else L.t("battle.msg.keep_cancel")
	_refresh_ui()



func _on_card_pressed(index: int) -> void:
	if battle_over or input_locked:
		return

	if discard_pending > 0:
		choose_discard(index)
		return
	if keeping:
		choose_kept(index)
		return

	if baton_picking:
		choose_baton(index)
		return
	if stashing:
		choose_stash(index)
		return
	selected_skill = null
	selected_siege = -1
	var card:= hand[index].data
	if card.unplayable:
		message_label.text = L.t("battle.msg.unplayable", { "shown_name": card.shown_name() })
		return

	if selected_card != index:
		siege_kind_choice = ""
	if _siege_card_pressed(index):
		return

	if Settings.touch_mode() and not card.needs_target() and not card.needs_ally_target() and touch_pick != hand[index]:
		touch_pick = hand[index]
		selected_card = -1
		message_label.text = L.t("battle.msg.touch_play_again", { "shown_name": card.shown_name() })
		_play_sound("hover")
		_refresh_ui()
		_touch_card_detail(index)
		return
	touch_pick = null
	if card.needs_target() or card.needs_ally_target():


		selected_card = -1 if selected_card == index else index

		message_label.text = ""
		_play_sound("hover")

		if selected_card >= 0:
			Guide.hint_right_click(self)
		else:
			Guide.close_hint(self)
		_refresh_ui()

		if selected_card >= 0 and Settings.touch_mode():
			_touch_card_detail(index)
	else:
		play_card(index)



func _on_merc_clicked(view: CombatantView) -> void:

	if egg_unit != null and view.combatant == egg_unit:
		if pouch_picking < 0 and selected_card >= 0 and selected_card < hand.size() and egg_takes(hand[selected_card].data) and not egg_unit.is_dead():
			play_card(selected_card, null, egg_unit)
		return

	if pouch_picking >= 0:
		if pouch_picking < Run.pouch.size() and Pouch.target(Run.pouch[pouch_picking]) == Pouch.ALLY:
			use_pouch(pouch_picking, view.combatant)
		return
	if selected_card >= 0 and hand[selected_card].data.needs_ally_target():
		play_card(selected_card, null, view.combatant as Merc)


func _on_enemy_clicked(view: CombatantView) -> void:

	if pouch_picking >= 0:
		if pouch_picking < Run.pouch.size() and Pouch.target(Run.pouch[pouch_picking]) == Pouch.ENEMY:
			use_pouch(pouch_picking, view.combatant)
		return

	if selected_siege >= 0:
		fire_siege(selected_siege, view.combatant as Enemy)
		return
	if selected_skill != null:
		use_skill(selected_skill, view.combatant as Enemy, selected_skill_slot)
		return

	if selected_card >= 0 and selected_card < hand.size() and hand[selected_card].data.siege_card():
		if hand[selected_card].data.siege_volley:
			play_card(selected_card, view.combatant as Enemy)
		return
	if selected_card >= 0:
		play_card(selected_card, view.combatant as Enemy)



func play_card(index: int, target: Enemy = null, ally: Merc = null) -> void:
	if battle_over or input_locked:
		return

	if discard_pending > 0:
		message_label.text = L.t("battle.msg.discard_first")
		return
	var instance:= hand[index]
	var card:= instance.data
	var user:= instance.owner

	var discard_after: CardInstance = null
	if card.unplayable or user == null:
		return

	var cost:= 0 if echoing else card_cost(instance)
	var reach:= _card_reach(card, user)
	if cost > energy:
		message_label.text = L.t("battle.msg.no_energy")
		return
	if card_block_reason(card, user) != "":
		message_label.text = card_block_reason(card, user)
		return

	if card.swap_ally and (ally == null or ally.is_dead() or absi(_living_mercs().find(ally) - _living_mercs().find(user)) != 1):
		message_label.text = L.t("battle.msg.pick_neighbor")
		return

	if card.neighbor_only:
		var beside:= _neighbors(user)
		if ally == null or ally == user or ally.is_dead():
			ally = beside[0] if not beside.is_empty() else user
		elif ally not in beside:
			message_label.text = L.t("battle.msg.pick_neighbor")
			return

	var tile_card: bool = trap_tile_card(card)
	if card.needs_target() and not (tile_card and trap_tile_pick >= 0) and target not in _card_pool(card, user, reach):
		message_label.text = L.t("battle.msg.out_of_reach")
		return

	if card.needs_target() and not tile_card and enemy_hidden(target, card, user):
		message_label.text = L.t("battle.msg.target_hidden", { "display_name": target.display_name })
		return

	if card.needs_target() and not tile_card and provoked_target(target) != target:
		_log(L.t("battle.log.provoked", { "display_name": provoked_target(target).display_name, "display_name2": target.display_name, "card": card.shown_name() }))
		target = provoked_target(target)

	if card.necro_trick == "doom" and target != null and not necro_doom_works(target):
		message_label.text = L.t("dead470.block.doom_boss")
		return

	if card.necro_trick == "beckon" and target != null and not _necro_beckon_works(card, target):
		message_label.text = L.t("r489.block.beckon_boss" if card.necro_num > 0 else "r489.block.beckon_elite")
		return

	if card.necro_trick == "cling" and not echoing and necro_pick == null and bone_pick_ask and _necro_free_bones(user).size() > 1:
		_open_bone_pick(index, target, ally)
		return

	if card.necro_trick in CardData.NECRO_ALLY:
		var bone_reason:= _necro_ally_reason(card, ally)
		if bone_reason != "":
			message_label.text = bone_reason
			return

	var step_partner: Merc = null
	if card.step_either:
		var beside_step:= _neighbors(user)
		if ally != null and ally != user and not ally.is_dead():
			if ally not in beside_step:
				message_label.text = L.t("battle.msg.pick_neighbor")
				return
			step_partner = ally
		elif not beside_step.is_empty():
			step_partner = beside_step[-1]

	if card.bone_cost and not echoing and necro_pick == null and bone_pick_ask and _bone_options(user).size() > 1:
		_open_bone_pick(index, target, ally)
		return

	if (card.line_pick > 0 or card.line_peek > 0) and not echoing and thief_pick == null and thief_pick_ask and not thief_lines().is_empty():
		_open_thief_pick(index, target, ally)
		return


	_spare_push(user, card)

	if card.cost_x:
		cost = 0 if echoing else maxi(energy, 0)
		card = _x_card(card, user, cost)
		if card.x_plus_once > 0:
			x_once_used[_x_once_key(card, user)] = true

	_flush_hit_by()

	_forget_swaps()

	_keg_attack_start()

	var assassin_armed: bool = assassin_on(user, card)

	playing = _play_state(user, card)

	playing["cond_user"] = _user_cond(card, user)

	var combo_fit: bool = card.combo_draw > 0 and playing.get("previous") != null and playing["previous"] != user
	acting_merc = user

	_remake1_before(card, user)

	_remake2_before(card, user)

	_remake3_before(card, user)

	_remake4_before(card, user)

	if not echoing:
		Tally.note_card(user, card)

		Chatter.on_card(user, card, target)

		if card.damage > 0:
			Chatter.merc_event("attack", user)

		Guide.did(self, "card")
		if card.block > 0:
			Guide.did(self, "block")
	var log_before:= _snap()

	energy += card.energy_gain - cost

	if not echoing:
		next_card_cut.erase(user)

		next_any_cut = 0

		ember_cut_now = 0

		seal_now.erase(user)

		allies_cut_now.erase(user)

		if not next_other_cut.is_empty() and next_other_cut["from"] != user:
			next_other_cut = {}

	if swap_discount_ready and not echoing:
		swap_discount_ready = false
		swap_discount_used = true
		_flash_supply("swap_card_discount")
	if user not in acted:
		acted.append(user)
	selected_card = -1

	if card.hp_cost > 0 and not echoing:
		user.hp = maxi(user.hp - card.hp_cost, mini(user.hp, 1))


	_charge_fx_note(user, card)
	_path_before_move(card, user)
	_charge_fx_moved(user)

	if card.self_front or card.self_back:
		_move_merc(user, card.self_front)

	if card.step_forward:
		var living_now:= _living_mercs()
		var place: int = living_now.find(user)
		if place > 0:
			var ahead: Merc = living_now[place - 1]
			var index_a: int = mercs.find(user)
			var index_b: int = mercs.find(ahead)
			mercs[index_a] = ahead
			mercs[index_b] = user
			for mover in [user, ahead]:
				if mover not in moved_this_turn:
					moved_this_turn.append(mover)
				_remake2_moved(mover)

	if card.swap_ally and ally != null:
		var from_index: int = mercs.find(user)
		var to_index: int = mercs.find(ally)
		mercs[from_index] = ally
		mercs[to_index] = user
		for one in [user, ally]:
			if one not in moved_this_turn:
				moved_this_turn.append(one)
			_remake2_moved(one)
		_sync_party()

	if step_partner != null and not step_partner.is_dead():
		_swap_two(user, step_partner)
	if card.step_back:
		var living_back:= _living_mercs()
		var place_back: int = living_back.find(user)
		if place_back >= 0 and place_back + 1 < living_back.size():
			_swap_two(user, living_back[place_back + 1])
	var card_center:= _hand_card_center(index)

	var results: Array = []
	var debuffed: Array = []
	var guarded: Array = []
	var rallied: Array = []



	hand.erase(instance)
	retained.erase(instance)

	if not echoing:

		necro_fx = {}
		_necro_bones(card, user)

	instance.held = false
	if instance == kept_card:
		kept_card = null

	if instance == baton_card:
		baton_card = null

	if card.damage <= 0:
		_play_sound(_card_sound(card))
	var hit_sound:= ""

	var oath_dealt:= 0


	var targets: Array[Enemy] = []
	if card.target_all:

		targets = _line_enemies()
	elif card.front_count > 0 and card.cond_all and _cond_met(card, user):

		targets = _line_enemies()
	elif card.front_count > 0:

		targets = _line_enemies().slice(0, card.front_count) if enemies.any(func(one): return one.hostage) else _reachable_enemies(card.front_count)
	elif card.target_rear:

		if not _living_enemies().is_empty():
			targets.append(_rear_target(card))
	elif card.hit_moved:
		targets = _moved_targets()
	elif card.behind_front:

		targets = _line_enemies().slice(1)
	elif card.necro_trick == "strangle":

		var held_489: Dictionary = _necro_cling_of_bone(user)
		if not held_489.is_empty() and not held_489["enemy"].is_dead():
			targets.append(held_489["enemy"])
	elif target != null:
		targets.append(target)

		if card.cond_all and _cond_met(card, user, target):
			for other in _living_enemies():
				if other != target:
					targets.append(other)

	targets = _path_targets(card, user, target, targets)

	if necro_fusion_host != null and user == necro_fusion_host and card.damage > 0 and not targets.is_empty():
		targets = _line_enemies()

	if card.cond_behind_now and card.damage > 0 and _cond_met(card, user) and user not in remake_self_behind:
		remake_self_behind.append(user)

	var any_met:= false

	var reaped:= false
	var bowl_before: Array = _living_enemies() if card.bowl_percent > 0 else []

	var behind_shown:= false

	var overflow_492:= {}
	for enemy in targets:

		if card.steal_block and not enemy.is_dead() and enemy.block > 0 and not user.is_dead():

			var stolen: int = enemy.block if card.steal_block_cap <= 0 else mini(enemy.block, card.steal_block_cap)
			enemy.block -= stolen
			user.block += stolen
			Tally.give_block(user, user, stolen)
			guarded.append(merc_views[user])
			_log(L.t("battle.log.steal_block", { "display_name": MercTypes.shown_name(user.display_name), "enemy": enemy.display_name, "n": stolen }))

		var executed:= false
		if card.execute_percent > 0 and not enemy.is_dead() and not _boss_head(enemy) and enemy.hp * 100 <= enemy.max_hp * card.execute_percent and (not card.execute_bare or _path_bare(enemy)):
			enemy.last_blocked = 0
			enemy.last_absorbed = 0
			var finished: int = enemy.lose_hp(enemy.hp)
			Tally.note_attack(user, enemy, card, finished)
			user.add_history("dealt", finished)
			results.append(_hit_result(enemy, finished, false))
			hit_sound = _stronger_hit_sound(hit_sound, _hit_sound(enemy, finished, _card_sound(card)))
			executed = true

			if enemy.is_dead():
				_log(L.t("battle.log.execute", { "display_name": MercTypes.shown_name(user.display_name), "enemy": enemy.display_name }))
			if Effects.enabled and fx != null and enemy.is_dead():
				fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 46), L.t("battle.fx.execute"), Color(1.0, 0.4, 0.3), 28)

		if card.lure:
			enemy.lured_by = user
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))

		if card.strip_block:
			enemy.block = 0

		_remake1_before_hit(card, enemy)

		_remake2_before_hit(card, enemy)
		var remake_block_before: int = enemy.block
		var remake_alive: bool = not enemy.is_dead()

		if card.appraise:
			enemy.appraised = true
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))
		var was_winding: bool = enemy.winding()


		if card.push_first and not enemy.is_dead() and _swap_enemy_back(enemy):
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))
		var pre_met:= _cond_met(card, user, enemy)
		any_met = any_met or pre_met
		var armor_before:= enemy.armor
		var knock_before: int = enemy.get_status("knock")
		if card.damage > 0 and not executed:

			var lead: bool = enemy == targets[0]

			var bare_after_first: bool = _path_bare(enemy)
			for step in _hit_plan(card, user, reach, lead, enemy):
				if user.is_dead() or (step["factor"] < 1.0 and enemy.is_dead()):
					break

				if step.get("if_bare", false) and (not bare_after_first or enemy.is_dead()):
					break
				var bare_now:= _path_bare(enemy)
				var had_guard: bool = enemy.block + enemy.armor > 0

				var assassin_hit: bool = step["n"] <= 0 and user.path == "rg_dagger" and user.get_status("hide") > 0 and assassin_left(user) and card.damage > 0

				var behind_hit: bool = not behind_shown and not enemy.is_dead() and _behind_marks(card, user, enemy)
				var kept_factor:= damage_factor
				damage_factor *= step["factor"]
				current_hit = step["n"]
				force_pierce = step["pierce"]

				var hit_card: CardData = _bare_card(card) if step.get("bare", false) else card

				var armor_times: float = card_armor_times(hit_card, step["break"])
				var hp_before_492: int = enemy.hp
				var dealt:= _attack(user, enemy, _card_base_damage(hit_card, user), reach, _ignores_block(hit_card, user), hit_card,
					armor_times, EnemyTypes.BREAK_MULTIPLIER if hit_card.shield_break or step.get("shield", false) else 1.0)
				if card.overflow_next and overflow_492.is_empty() and hp_before_492 > 0 and enemy.is_dead() and dealt > hp_before_492:
					overflow_492 = { "from": enemy, "amount": dealt - hp_before_492 }
				force_pierce = false
				current_hit = 0
				damage_factor = kept_factor

				if hit_card.bare_bleed > 0 and bare_now and not enemy.is_dead():
					enemy.add_status("bleed", hit_card.bare_bleed)
				if lead:
					_use_hit_plan(user, reach)
				results.append(_hit_result(enemy, dealt, had_guard))
				if behind_hit:
					results[-1]["behind"] = true
					behind_shown = true
					behind_marked += 1

				if assassin_hit:
					results[-1]["assassin"] = true
				if bare_now and user.path == "sword":
					results[-1]["bare"] = true
				oath_dealt += dealt
				hit_sound = _stronger_hit_sound(hit_sound, _hit_sound(enemy, dealt, _card_sound(card)))


				if user.weapon_stat("poison_on_hit") > 0 and _once_gear(user, "poison_on_hit"):
					enemy.add_status("poison", user.weapon_stat("poison_on_hit"))

				if card.arrow and user.weapon_stat("arrow_poison") > 0 and not enemy.is_dead() and _once_gear(user, "arrow_poison"):
					enemy.add_status("poison", user.weapon_stat("arrow_poison"))
				if user.weapon_stat("bleed_on_hit") > 0 and not enemy.is_dead() and _once_gear(user, "bleed_on_hit"):
					enemy.add_status("bleed", user.weapon_stat("bleed_on_hit"))

				_gear_418_on_hit(user, enemy)
				if user.weapon_stat("behind_draw") > 0 and behind_on(user, enemy) and _once_gear(user, "behind_draw"):
					_draw_cards(user.weapon_stat("behind_draw"))

				if user.line() == ROGUE_LINE and Supplies.stat("rogue_hit_poison") > 0 and not enemy.is_dead() and _once_supply("rogue_hit_poison"):
					enemy.add_status("poison", Supplies.stat("rogue_hit_poison"))
					if _view_of(enemy) not in debuffed:
						debuffed.append(_view_of(enemy))

				for id in hit_card.hit_statuses:
					enemy.add_status(id, hit_card.st("hit_statuses", id, user.card_tier()) + (_poison_bonus(user) if id == "poison" else 0))
				if not hit_card.hit_statuses.is_empty() and _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))

				_remake3_on_hit(card, user, enemy, debuffed)

				_path_on_hit(enemy)

				_path_hit_339(card, user, enemy, debuffed)
				if not user.is_dead() and user.weapon_stat("guard_on_hit") > 0 and _once_gear(user, "guard_on_hit"):
					user.block += user.weapon_stat("guard_on_hit")

			if next_poison > 0 and not enemy.is_dead():
				enemy.add_status("poison", next_poison)
				if _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))

			if lead and _pass_venom_amount(user) > 0 and not echoing and not enemy.is_dead():
				enemy.add_status("poison", _pass_venom_amount(user))
				_log(L.t("battle.log.pass_venom", { "display_name": MercTypes.shown_name(user.display_name), "enemy": enemy.display_name, "n": _pass_venom_amount(user) }))
				if _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))

		if card.damage > 0 and not executed:
			_crown_after_hit(card, user, enemy, debuffed)

		if card.pin and not enemy.is_dead() and not executed:
			if _boss_head(enemy):
				enemy.add_status("weak", 2)
			else:
				_stun_enemy(enemy)
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))

		if (card.force_flinch or (card.cond_flinch and pre_met)) and was_winding and not enemy.is_dead() and not enemy.flinched:
			enemy.flinched = true
			if Effects.enabled and fx != null:
				fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 46), L.t("battle.fx.staggered"), Color(1.0, 0.85, 0.3), 28)
		for id in card.enemy_statuses:

			enemy.add_status(id, card.st("enemy_statuses", id, user.card_tier()) + (_poison_bonus(user) + path_behind_poison(card, user, enemy) if id == "poison" else 0) + (card.knock_more if id == "knock" and knock_before > 0 else 0) + (user.perk_stat("knock_bonus") if id == "knock" else 0))
		if not card.enemy_statuses.is_empty() and not enemy.is_dead():
			debuffed.append(_view_of(enemy))

		_path_on_target(card, user, enemy, remake_block_before, armor_before, knock_before, remake_alive, executed, debuffed)

		if card.mark_moved and card.damage > 0 and not enemy.is_dead():
			_note_moved(enemy)
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))

		var extra_statuses:= {}
		if pre_met:
			for id in card.cond_statuses:
				extra_statuses[id] = extra_statuses.get(id, 0) + card.st("cond_statuses", id, user.card_tier())
		if armor_before > 0 and enemy.armor <= 0:
			for id in card.break_statuses:
				extra_statuses[id] = extra_statuses.get(id, 0) + card.st("break_statuses", id, user.card_tier())
		for id in extra_statuses:
			enemy.add_status(id, extra_statuses[id] + (_poison_bonus(user) if id == "poison" else 0))
		if not extra_statuses.is_empty() and not enemy.is_dead() and _view_of(enemy) not in debuffed:
			debuffed.append(_view_of(enemy))

		var bursts: int = card.cond_burst if pre_met and card.cond_burst > 0 else card.poison_burst
		for i in bursts:

			var venom_all: int = enemy.get_status("poison") if card.burst_percent <= 0 else (enemy.get_status("poison") * card.burst_percent + 99) / 100

			if card.burst_cap > 0:
				venom_all = mini(venom_all, card.burst_cap)
			var venom:= mini(venom_all, enemy.hp)
			if venom <= 0 or enemy.is_dead():
				break
			enemy.last_blocked = 0
			enemy.last_absorbed = 0
			enemy.lose_hp(venom)

			if card.burst_ticks and enemy.get_status("poison") > 0:
				enemy.add_status("poison", -1)
				if enemy.get_status("poison") <= 0:
					enemy.statuses.erase("poison")
			Tally.note_attack(user, enemy, card, venom)
			user.add_history("dealt", venom)
			results.append(_hit_result(enemy, venom, false))

			if i == 0:
				_trick("venom_pop", enemy, { "delay": 0.08 })
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))

		if card.poison_double > 0 and not enemy.is_dead() and enemy.get_status("poison") > 0:
			enemy.add_status("poison", mini(enemy.get_status("poison"), card.poison_double))

			_trick("poison_swell", enemy, { "delay": 0.1 })
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))

		var pair_enemy: Enemy = null
		if card.push_one and not card.pair_statuses.is_empty():
			var living_pair:= _living_enemies()
			var at_pair:= living_pair.find(enemy)
			if at_pair >= 0 and at_pair + 1 < living_pair.size():
				pair_enemy = living_pair[at_pair + 1]

		if not enemy.is_dead() and (((card.push_back or card.pull_front) and _move_enemy(enemy, card.pull_front)) \
		or (card.pull_one and _swap_enemy_forward(enemy)) or (card.push_one and _swap_enemy_back(enemy)) \
		or (card.kick_to_trap and _kick_toward_trap(enemy))):

			if card.lure_mark > 0:
				enemy.lure_mark = maxi(enemy.lure_mark, card.scaled(card.lure_mark, user.card_tier()))


			if user.perk_stat("move_enemy_damage") > 0 and _once_perk(user, "move_enemy_damage"):
				var had_guard: bool = enemy.block + enemy.armor > 0
				results.append(_hit_result(enemy, enemy.take_damage(user.perk_stat("move_enemy_damage")), had_guard))
			if not user.is_dead() and user.perk_stat("move_enemy_block") > 0 and _once_perk(user, "move_enemy_block"):
				user.block += user.perk_stat("move_enemy_block")
			if pair_enemy != null and not pair_enemy.is_dead():
				for id in card.pair_statuses:
					pair_enemy.add_status(id, card.st("pair_statuses", id, user.card_tier()))
				if _view_of(pair_enemy) not in debuffed:
					debuffed.append(_view_of(pair_enemy))

		if enemy.is_dead() and enemy not in defeated:
			if _card_kill_effects(card, user, enemy, instance):
				reaped = true

		_remake1_after_hit(card, user, enemy, remake_block_before, remake_alive and enemy.is_dead())

		_remake2_after_hit(card, user, enemy, debuffed)

		_remake3_after_hit(card, user, enemy, debuffed)

		if overflow_492.get("from") == enemy and not overflow_492.get("done", false):
			overflow_492["done"] = true
			hit_sound = _overflow_492(card, user, enemy, int(overflow_492["amount"]), instance, results, hit_sound)

	hit_sound = _path_tech_hits(card, user, target, reach, results, debuffed, bowl_before, hit_sound)

	hit_sound = _path_follow_hits(card, user, reach, results, debuffed, hit_sound)

	hit_sound = _path_side_hits(card, user, target, results, hit_sound)

	hit_sound = _x_after_hits(card, user, target, reach, results, debuffed, rallied, hit_sound)
	if hit_sound != "":

		var special: bool = (card.technique and user.tier >= Techniques.LAST_TIER) \
		or (any_met and card.rare)
		_play_hits(HitSounds.plan(user, card.motion(), results,
			{ "together": card.target_all or card.front_count > 0, "special": special }))

	if any_met and card.rare and not echoing:
		_highlight("finisher", user, hit_sound == "")

	if card.reverse_enemies:
		_reverse_enemies()

	_use_works(card, user, target, debuffed, guarded)

	_use_siege(card, user, target)

	if card.dragon_trick != "":
		_dragon_trick_468(card, user, target, "play")

	if card.necro_trick != "" or card.soul_cost > 0:
		_necro_play_470(card, user, target, ally)

	if card.kin_trick != "" and not echoing:
		_kin_play_491(card, user, target, ally)

	if card.nb_trick != "" and not echoing:
		_r502_play(card, user)
	if not echoing:
		necro_spent_hp = -1
		necro_spent_tier = -1
		necro_spent_max = -1

	for id in card.all_enemy_statuses:
		for enemy in _living_enemies():
			enemy.add_status(id, card.st("all_enemy_statuses", id, user.card_tier()))
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))

	if card.damage > 0:
		user.statuses.erase("focus")

		if card.hits <= 1:
			user.statuses.erase("steady")
		if not echoing:
			if user not in attacked_this_turn:
				attacked_this_turn.append(user)

			if user not in battle_attackers:
				battle_attackers.append(user)
			attack_cards_this_turn += 1

			attacks_by[user] = int(attacks_by.get(user, 0)) + 1
			double_next.erase(user)
			if int(dance_mercs.get(user, 0)) > 0 and not user.is_dead():
				_give_block(card, user, int(dance_mercs[user]))
				guarded.append(merc_views[user])

			last_attack[user] = { "card": card, "target": target, "order": last_attack.size() + cards_played + turn_number * 100 }


	if not echoing:
		_gear_after_card(card, user)


	var cond_hit: bool = any_met if card.cond in CardData.TARGET_CONDS or (card.cond == "behind" and target != null) else _cond_met(card, user)

	if cond_hit and card.cond in Remake.PARTNER_CONDS and not echoing:
		_combo_notice(instance, user, card_center)
	if not user.is_dead():
		if card.block > 0:

			var receiver:= user
			if card.needs_ally_target() and ally != null and not ally.is_dead():
				receiver = ally

			var receiver_met:= _cond_met(card, user, null, receiver)
			_give_block(card, receiver, _block_amount(user, user.card_value(card, card.block), card, null, receiver, "block") + _ally_block_bonus(user, receiver))
			if card.cond in CardData.RECEIVER_CONDS and receiver_met:
				for id in card.cond_receiver_statuses:
					receiver.add_status(id, card.st("cond_receiver_statuses", id, user.card_tier()))

			for id in card.cure:
				receiver.statuses.erase(id)

			for id in card.receiver_statuses:
				receiver.add_status(id, card.st("receiver_statuses", id, user.card_tier()))
			guarded.append(merc_views[receiver])
		elif not card.receiver_statuses.is_empty() or card.share_block_percent > 0 or not card.cure.is_empty():

			var receiver:= ally if ally != null and not ally.is_dead() else user

			if card.ally_hp_cost > 0 and not echoing:
				receiver.hp = maxi(receiver.hp - card.ally_hp_cost, mini(receiver.hp, 1))

			for id in card.cure:
				receiver.statuses.erase(id)

			if card.cure_all:
				for id in Fittings.BAD_STATUSES + [DAZE, "bleed", "dull", "bind"]:
					receiver.statuses.erase(id)
			if not card.cure.is_empty():
				rallied.append(merc_views[receiver])
			for id in card.receiver_statuses:
				receiver.add_status(id, card.st("receiver_statuses", id, user.card_tier()))
			if not card.receiver_statuses.is_empty():
				rallied.append(merc_views[receiver])
			if card.share_block_percent > 0 and receiver != user:
				_give_block(card, receiver, user.block * card.share_block_percent / 100)
				guarded.append(merc_views[receiver])

		if card.swap_block > 0 and ally != null and not ally.is_dead():
			for one in [user, ally]:
				_give_block(card, one, _block_amount(user, user.card_value(card, card.swap_block), card, null, null, "swap_block"))
				guarded.append(merc_views[one])

		_remake1_after_block(card, user, ally, cond_hit, guarded, rallied)

		var instead: bool = card.cond_instead and cond_hit
		if not instead:
			_give_block(card, user, _block_amount(user, user.card_value(card, card.block_self), card, null, null, "block_self"))

		if cond_hit and card.cond_block_self > 0:
			_give_block(card, user, _block_amount(user, user.card_value(card, card.cond_block_self), card, null, null, "cond_block_self"))
			guarded.append(merc_views[user])
		if cond_hit:
			for id in card.cond_self_statuses:
				user.add_status(id, card.st("cond_self_statuses", id, user.card_tier()))
			if not card.cond_self_statuses.is_empty():
				rallied.append(merc_views[user])
		if card.block_self > 0 and not instead:
			guarded.append(merc_views[user])
		if not card.self_statuses.is_empty() and not instead:
			rallied.append(merc_views[user])
		for id in (card.self_statuses if not instead else {}):
			user.add_status(id, card.st("self_statuses", id, user.card_tier()))
		if card.taunt:
			_start_taunt(user)

		if not card.exhaust and not card.lasting and card.return_once and not echoing and _once_fit(card, "return_once"):

			if hand.size() >= MAX_HAND:
				discard_after = instance
				var back_full: String = L.t("battle.msg.hand_full_discard", { "max": MAX_HAND, "cards": card.shown_name() })
				message_label.text = back_full
				_log(back_full)
			else:
				hand.append(instance)
				_log(L.t("battle.log.dragonbone_pin", { "shown_name": card.shown_name() }))
		elif not card.exhaust and not card.lasting:
			discard_after = instance
	var living:= _living_mercs()
	if card.block_front > 0 and not living.is_empty():
		_give_block(card, living[0], _block_amount(user, user.card_value(card, card.block_front), card, null, living[0], "block_front") + _ally_block_bonus(user, living[0]))
		guarded.append(merc_views[living[0]])
	if cond_hit and card.cond_block_front > 0 and not living.is_empty():
		_give_block(card, living[0], _block_amount(user, user.card_value(card, card.cond_block_front), card, null, living[0], "cond_block_front"))
		guarded.append(merc_views[living[0]])
	if cond_hit:
		pending_draw += card.cond_draw

	if card.block_all > 0 and egg_unit != null and not egg_unit.is_dead():
		_give_block(card, egg_unit, _block_amount(user, user.card_value(card, card.block_all - card.fit_block_all) + card.fit_block_all, card, null, egg_unit, "block_all"))
		guarded.append(egg_view)

	if card.block_all > 0 and corpse_up():
		corpse["block"] = int(corpse.get("block", 0)) + _block_amount(user, user.card_value(card, card.block_all - card.fit_block_all) + card.fit_block_all, card, null, null, "block_all")

	for merc in living:

		_give_block(card, merc, _block_amount(user, user.card_value(card, card.block_all - card.fit_block_all) + card.fit_block_all, card, null, merc, "block_all"))
		if card.block_all > 0:
			merc.block += _ally_block_bonus(user, merc)

		var gets_statuses: bool = not card.wounded_only or is_wounded(merc)
		for id in (card.allies_statuses if gets_statuses else {}):
			merc.add_status(id, card.st("allies_statuses", id, user.card_tier()))
		if card.block_all > 0:
			guarded.append(merc_views[merc])
		if not card.allies_statuses.is_empty() and gets_statuses:
			rallied.append(merc_views[merc])

		if cond_hit and card.cond_block_all > 0:
			_give_block(card, merc, _block_amount(user, user.card_value(card, card.cond_block_all), card, null, merc, "cond_block_all"))
			guarded.append(merc_views[merc])
		if cond_hit and not card.cond_allies_statuses.is_empty():
			for id in card.cond_allies_statuses:
				merc.add_status(id, card.st("cond_allies_statuses", id, user.card_tier()))
			rallied.append(merc_views[merc])

	var cleared:= 0
	for i in card.clear_fatigue:
		for pile in [hand, discard_pile]:
			var tired: Array = pile.filter(func(one): return one.data.unplayable and not one.data.scar)
			if not tired.is_empty():
				pile.erase(tired[0])
				cleared += 1
				break

	if card.fatigue_block > 0 and cleared == 0 and not user.is_dead():
		_give_block(card, user, _block_amount(user, user.card_value(card, card.fatigue_block), card, null, null, "fatigue_block"))
		guarded.append(merc_views[user])

	if card.damage > 0:
		if _card_reach(card, user) == 2:
			next_reach2_bonus = 0
		if card.hits <= 1:
			next_single_bonus = 0

		if _card_reach(card, user) >= Reach.RANGED:
			next_ranged_bonus = 0
		if not next_other_bonus.is_empty() and next_other_bonus["from"] != user:
			next_other_bonus = {}
		next_poison = 0

		if DeadBand.is_necromancer(user) and not echoing:
			necro_reap_bonus = 0

		if not passed_venom.is_empty() and passed_venom["from"] != user and not echoing:
			passed_venom = {}
	if card.pass_venom > 0:
		passed_venom = { "from": user, "n": card.status_amount("enemy_statuses", "poison", card.pass_venom, user.card_tier()),
			"bow": card.status_amount("enemy_statuses", "poison", card.pass_venom_bow if card.pass_venom_bow > 0 else card.pass_venom, user.card_tier()) }
		rallied.append(merc_views[user])
	next_ranged_bonus += card.next_ranged
	if card.next_other_attack > 0:
		next_other_bonus = { "from": user, "amount": card.next_other_attack }
	if card.next_other_cost_cut > 0:
		next_other_cut = { "from": user, "amount": card.next_other_cost_cut }
	if card.next_attack_poison > 0:
		next_poison += card.status_amount("enemy_statuses", "poison", card.next_attack_poison, user.card_tier())
		rallied.append(merc_views[user])

	if card.next_cost_cut > 0:
		var pupil: Merc = ally if ally != null and not ally.is_dead() else user
		next_card_cut[pupil] = next_card_cut.get(pupil, 0) + card.next_cost_cut
		rallied.append(merc_views[pupil])

	if card.ember_cut > 0 and not echoing and _once_fit(card, "ember_cut"):
		ember_cut_now += card.ember_cut
		rallied.append(merc_views[user])

	if card.fit_gold > 0 and not echoing and _once_fit(card, "fit_gold"):
		Run.earn(Fittings.CLASP_BOOK, card.fit_gold)
		_log(L.t("battle.log.golden_clasp", { "fit_gold": card.fit_gold }))

	_use_fit_230(card, user, target, oath_dealt, rallied, debuffed)

	if card.call_out and target != null and not target.is_dead():
		target.called_by = user
		_log(L.t("battle.log.challenge", { "display_name": MercTypes.shown_name(user.display_name), "display_name2": target.display_name, "display_name3": MercTypes.shown_name(user.display_name) }))
	next_reach2_bonus += card.next_reach2
	next_single_bonus += card.next_single
	next_energy += card.next_energy


	_remake2_mid(card, user, target, ally, cond_hit, guarded, rallied, debuffed)

	_remake3_mid(card, user, target, cond_hit, results, rallied, debuffed)

	_remake4_mid(card, user, target, cond_hit, debuffed)

	_remake5_mid(card, user, target, cond_hit, results, guarded, rallied, debuffed)

	_combo360_mid(card, user, target, cond_hit, guarded, rallied, debuffed)

	_path_mid(card, user, target, cond_hit, debuffed)

	_path_ally(card, user, ally, rallied)
	_use_taught(card, user, cond_hit, guarded, rallied)


	if discard_after != null:
		discard_pile.append(discard_after)
	_use_path_tech(card, user, target, instance, reaped, guarded, rallied, debuffed, results)
	if discard_after != null:
		if discard_pile.has(discard_after):
			discard_pile.erase(discard_after)
		else:
			discard_after = null

	if card.technique and not tech_draw_used and _living_mercs().any(func(merc): return merc.perk_stat("tech_draw") > 0):
		tech_draw_used = true
		pending_draw += 1

	if card.once_draw > 0 and instance not in once_used:
		once_used.append(instance)
		pending_draw += card.once_draw

	if not echoing and cards_played == 2 and Supplies.stat("third_card_draw") > 0:
		pending_draw += Supplies.stat("third_card_draw")
		_flash_supply("third_card_draw")

	if combo_fit:
		pending_draw += card.combo_draw

	if card.hand_reset and not battle_over:
		var thrown: int = hand.size()
		var thrown_cards: Array = hand.duplicate()
		for one in hand:
			one.held = false
			retained.erase(one)
			discard_pile.append(one)
		hand.clear()
		kept_card = null
		pending_draw += maxi(thrown - card.reset_fewer, 0)

		_sly(thrown_cards)
	var to_draw: int = card.total_draw() + pending_draw
	pending_draw = 0
	if to_draw > 0 and not battle_over:
		var hand_before: int = hand.size()
		_draw_cards(to_draw)

		_path_drawn_cut(card, user, hand.slice(hand_before))
		drawn_note = L.t("battle.note.drew", { "v1": hand.size() - hand_before, "join": L.t("battle.sep.comma").join(hand.slice(hand_before).map(func(one): return one.data.shown_name())) }) if hand.size() > hand_before else ""

		if not last_burned.is_empty():
			drawn_note += L.t("battle.msg.hand_full_discard", { "max": MAX_HAND, "cards": L.t("battle.sep.comma").join(last_burned) })
		elif drawn_note == "":
			drawn_note = L.t("battle.note.hand_full")

	if discard_after != null:
		discard_pile.append(discard_after)
		discard_after = null

	if card.discard_pick > 0 and not hand.is_empty():
		discard_pending = mini(card.discard_pick, hand.size())

	if (card.stash or card.hold_pick > 0) and hand.any(func(one: CardInstance) -> bool: return not one.held):
		stashing = true
		hold_left = card.hold_pick if card.hold_pick > 0 else 1

	flee_ready = null
	if card.damage > 0 and not echoing and not user.is_dead() and user.line() == ROGUE_LINE and flee_used.count(user) <= Supplies.stat("flee_extra"):
		var living_flee:= _living_mercs()
		if living_flee.find(user) + 1 < living_flee.size():
			flee_ready = user
	if card.energy_gain > 0 or card.next_energy != 0:
		_bounce_energy()

	if card.heal_owner > 0 and not user.is_dead() and not user.undead:

		user.hp = mini(user.hp + user.healed(card.heal_wounded if card.heal_wounded > 0 and is_wounded(user) else card.heal_owner), user.max_hp)

	if not echoing:
		_use_fit_314(card, user)

	if card.heal_ally > 0:
		var patient: Merc = ally if ally != null and not ally.is_dead() else user
		if not patient.is_dead() and not patient.undead:
			patient.hp = mini(patient.hp + patient.healed(card.heal_ally), patient.max_hp)
			rallied.append(merc_views[patient])

	if card.delay_windup > 0:
		for enemy in _living_enemies():
			if enemy.winding():
				enemy.windup_delay += card.delay_windup

	_log_changes(L.t("battle.log.play_on", { "user": MercTypes.shown_name(user.display_name), "card": card.shown_name(), "target": MercTypes.shown_name(target.display_name) }) if target != null else L.t("battle.log.play", { "user": MercTypes.shown_name(user.display_name), "card": card.shown_name() }), log_before,
		"%s%s" % [card.get_description(user.card_value(card, card.damage)).replace("\n", L.t("battle.sep.comma")), L.t("battle.sep.wide") + drawn_note if drawn_note != "" else ""])
	message_label.text = L.t("battle.msg.played", { "display_name": MercTypes.shown_name(user.display_name), "shown_name": card.shown_name(), "drawn_note": drawn_note, "v4": L.t("battle.msg.pick_discard") if discard_pending > 0 else "", "v5": L.t("battle.msg.pick_stash") if stashing else "" })
	drawn_note = ""

	card_fx_ally = ally

	card_fx_target = target
	_show_card_effects(card, user, card_center, results, debuffed, guarded, rallied)
	charge_hit_lag = 0.0
	_resolve_deaths()
	acting_merc = null
	playing = {}

	var first_of_turn: bool = cards_played == 0 and not echoing
	if not echoing:
		cards_played += 1
		_refresh_count_badges()

		_e313_after_play(card, user)

		_remake_after_play(card, user, targets)

		_volley_after_play(user)

		played_this_turn.append(card)

		combo_streak = combo_streak + 1 if last_card_user != null and last_card_user != user else 1
		if combo_streak == COMBO_HIGHLIGHT and not battle_over:
			_highlight("combo", user)
	last_card_user = user

	if not echoing:
		last_card_attack = card.damage > 0
		if card.card_name not in battle_played_names:
			battle_played_names.append(card.card_name)


	_resolve_deaths()

	if assassin_armed:
		turn_once[_assassin_key(user)] = true

	if not echoing:

		_remake3_after_play(card, user)

		_remake4_after_play(card, user)

		_remake5_after_play(card, user)

		_path_after_play(card, user)
		_remake1_after_play(card, user, target, ally, cond_hit)
		_remake2_after_play(card, user, targets)
		_resolve_deaths()

	if card.mimic and not echoing and not battle_over and not user.is_dead():
		_mimic(user)
	if first_of_turn and Supplies.stat("echo_first_card") > 0 and not battle_over and not user.is_dead():
		_echo_card(card, user, target, ally)

	if card.fit_twice and not echoing and not battle_over and not user.is_dead() and _once_fit(card, "fit_twice"):
		_echo_card(card, user, target, ally, 0.5)

		if card.lasting and not battle_over and not user.is_dead():
			lasting_cards.append({ "card": card, "owner": user })
			_log(L.t("remake.log.lasting", { "name": MercTypes.shown_name(user.display_name), "card": card.shown_name() }))

	if echo_next_pending > 0 and not card.echo_next and not echoing and card.cost <= 1 and not battle_over and not user.is_dead():
		echo_next_pending -= 1
		_taught_echo(card, user, target, ally)
	if card.echo_next and not echoing:
		echo_next_pending += 1

	if not echoing:
		_necro_after_play_490()
	_spare_pop()
	_refresh_ui()



func _mimic_source(user: Merc) -> Dictionary:
	var best:= {}
	for other in last_attack:
		if other != user and (best.is_empty() or last_attack[other]["order"] > best["order"]):
			best = last_attack[other]
	return best




func _mimic(user: Merc) -> void:
	var source:= _mimic_source(user)
	if source.is_empty():
		return
	var card: CardData = source["card"]
	var target: Enemy = source.get("target")
	if card.needs_target():
		var pool: Array[Enemy] = _card_pool(card, user)
		if target == null or target not in pool:
			target = pool[0] if not pool.is_empty() else null
		if target == null:
			message_label.text = L.t("battle.msg.mimic_miss", { "text": message_label.text })
			return
	var copy:= CardInstance.new(card, user)
	hand.append(copy)
	echoing = true

	present_delay = _second_action_delay()
	play_card(hand.size() - 1, target, null)
	present_delay = 0.0
	echoing = false

	hand.erase(copy)
	discard_pile.erase(copy)





func _echo_card(card: CardData, user: Merc, target: Enemy, ally: Merc, factor: float = 0.5) -> void:
	if card.needs_target() and (target == null or target.is_dead()):
		return
	var copy:= CardInstance.new(card, user)
	hand.append(copy)
	echoing = true
	damage_factor = factor
	block_factor = factor

	present_delay = _second_action_delay()
	play_card(hand.size() - 1, target, ally)
	present_delay = 0.0
	echoing = false
	damage_factor = 1.0
	block_factor = 1.0

	hand.erase(copy)
	discard_pile.erase(copy)
	if factor < 1.0:
		_flash_supply("echo_first_card")





func _use_taught(card: CardData, user: Merc, cond_hit: bool, guarded: Array, rallied: Array) -> void:
	if user.is_dead():
		return

	for i in card.self_cleanse:
		for id in ["weak", "vulnerable", "frail"]:
			if user.get_status(id) > 0:
				user.statuses.erase(id)
				break
	if card.self_cleanse > 0:
		rallied.append(merc_views[user])

	next_draw_bonus += card.next_draw

	if card.next_turn_block > 0:
		user.kept_block += _block_amount(user, user.card_value(card, card.next_turn_block), card, null, user, "next_turn_block")
		guarded.append(merc_views[user])

	if card.drop_block:
		user.block = 0

	if card.grit_again and not echoing:
		grit_extra[user] = int(grit_extra.get(user, 0)) + 1
		rallied.append(merc_views[user])

	if card.grit_block > 0:
		var ready_count:= _living_mercs().filter(func(merc): return _grit_ready(merc)).size()
		var each: int = mini(user.card_value(card, card.grit_block) * ready_count, user.card_value(card, CardData.GRIT_BLOCK_CAP))
		for merc in _living_mercs():
			_give_block(card, merc, each)
			if each > 0:
				guarded.append(merc_views[merc])

	if card.breath_song and not echoing:
		_breath_song(user)

	for i in card.add_fatigue:
		draw_pile.insert(BattleSeed.rng.randi() % (draw_pile.size() + 1), CardInstance.new(load(FATIGUE_CARD) as CardData))

	if card.no_attack_turn and user not in no_attack_mercs:
		no_attack_mercs.append(user)

	if cond_hit:
		next_any_cut += card.cond_next_cut
		if card.cond_next_other > 0:
			next_other_bonus = { "from": user, "amount": card.cond_next_other }
		if card.cond_turn_cut > 0:
			turn_cost_cut[user] = int(turn_cost_cut.get(user, 0)) + card.cond_turn_cut
			rallied.append(merc_views[user])



func _taught_echo(card: CardData, user: Merc, target: Enemy, ally: Merc) -> void:
	if card.needs_target() and (target == null or target.is_dead()):
		var pool: Array[Enemy] = _card_pool(card, user)
		target = pool[0] if not pool.is_empty() else null
		if target == null:
			return
	var copy:= CardInstance.new(card, user)
	hand.append(copy)
	echoing = true
	present_delay = _second_action_delay()
	play_card(hand.size() - 1, target, ally)
	present_delay = 0.0
	echoing = false
	hand.erase(copy)
	discard_pile.erase(copy)
	_log(L.t("battle.log.watch_learn", { "display_name": MercTypes.shown_name(user.display_name), "shown_name": card.shown_name() }))





func _boss_head(enemy: Enemy) -> bool:
	return enemy.capped or (enemy.is_leader and contract.has("boss"))



func _stun_enemy(enemy: Enemy) -> bool:
	if enemy == null or enemy.is_dead() or _boss_head(enemy) or enemy.stun_rest:
		return false
	enemy.pinned = true
	return true



func _living_neighbor(enemy: Enemy, step: int) -> Enemy:
	var i: int = enemies.find(enemy) + step
	while i >= 0 and i < enemies.size():
		if not enemies[i].is_dead():
			return enemies[i]
		i += step
	return null



static func card_armor_times(card: CardData, armor_break: bool) -> float:


	return 1.0 + (EnemyTypes.ARMOR_BREAK_MULTIPLIER - 1.0 if armor_break else 0.0)



func _card_kill_effects(card: CardData, user: Merc, enemy: Enemy, instance: CardInstance) -> bool:
	var reaped:= false

	if card.kill_return:
		reaped = true

	if card.kill_loot > 0 and not echoing:
		if enemy.weapon != "":
			if enemy not in loot_lifted:
				loot_lifted.append(enemy)
			_log(L.t("battle.log.lift_gear", { "display_name": MercTypes.shown_name(user.display_name), "enemy": enemy.display_name }))
		else:
			Run.earn("plunder", card.kill_loot)
			drawn_note = L.t("battle.note.kill_gold", { "drawn_note": drawn_note, "kill_gold": card.kill_loot, "display_name": enemy.display_name })

	pending_draw += card.kill_draw

	if card.fit_kill_draw > 0 and _once_fit(card, "fit_kill_draw"):
		pending_draw += card.fit_kill_draw

	if card.fit_kill_block > 0 and _once_fit(card, "fit_kill_block"):
		for friend in _living_mercs():
			friend.block += card.fit_kill_block
			Tally.give_block(user, friend, card.fit_kill_block)
		_log(L.t("battle.log.bone_shard", { "display_name": MercTypes.shown_name(user.display_name), "shown_name": card.shown_name(), "fit_kill_block": card.fit_kill_block }))
	if (card.kill_merit > 0 or card.hunt_merit > 0) and not echoing and not head_cords.has(instance):
		head_cords[instance] = user

	if user.perk_stat("kill_draw") > 0 and _once_perk(user, "kill_draw"):
		pending_draw += user.perk_stat("kill_draw")

	if card.kill_gold > 0:
		Run.earn("plunder", card.kill_gold)
		drawn_note = L.t("battle.note.kill_gold", { "drawn_note": drawn_note, "kill_gold": card.kill_gold, "display_name": enemy.display_name })

	if card.dragon_trick == "crush" and not echoing:
		_dragon_trick_468(card, user, enemy, "kill")

	if card.necro_trick == "reap" and not echoing:
		_necro_gain_470(DeadBand.REAP_KILL_SOULS)

	if card.necro_trick == "scythe" and not echoing:
		_necro_gain_470(card.necro_num)

	if not echoing and DeadBand.is_necromancer(user) and DeadBand.necro_perk(DeadBand.PERK_SOUL_HUNGER, mercs) and _once_perk(user, DeadBand.PERK_SOUL_HUNGER):
		_log(L.t("r4877.log.hunger", { "n": DeadBand.HUNGER_SOULS }))
		_necro_gain_470(DeadBand.HUNGER_SOULS)
	energy += card.kill_energy
	if user.perk_stat("kill_energy") > 0 and _once_perk(user, "kill_energy"):
		energy += user.perk_stat("kill_energy")

	if user.gear_stat("kill_energy") > 0 and user not in gear_kill_used:
		gear_kill_used.append(user)
		energy += user.gear_stat("kill_energy")

	_nameless_kill(user)

	if not user.is_dead() and user.perk_stat("kill_heal") > 0:
		user.hp = mini(user.hp + user.healed(user.perk_stat("kill_heal")), user.max_hp)
	return reaped





func _overflow_492(card: CardData, user: Merc, fallen_foe: Enemy, amount: int, instance: CardInstance, results: Array, hit_sound: String) -> String:
	if amount <= 0 or user == null or user.is_dead() or battle_over:
		return hit_sound
	var next:= _living_neighbor(fallen_foe, 1)
	if next == null:
		next = _living_neighbor(fallen_foe, -1)
	if next == null:
		return hit_sound
	var had_guard:= next.block + next.armor > 0
	var block_before:= next.block
	next.last_blocked = 0
	next.last_absorbed = 0
	var hit: int = next.take_damage(amount)
	Tally.note_attack(user, next, card, hit)
	user.add_history("dealt", hit)
	results.append(_hit_result(next, hit, had_guard))
	_log(L.t("r492.log.overflow", { "name": MercTypes.shown_name(user.display_name), "enemy": next.display_name, "n": hit }))
	_trick("overflow_cut", fallen_foe, { "to": next, "delay": 0.12 })

	if not next.barrel.is_empty() and next not in pending_blasts:
		pending_blasts.append(next)
	var killed: bool = next.is_dead()
	if killed and next not in defeated:
		_card_kill_effects(card, user, next, instance)
	_remake1_after_hit(card, user, next, block_before, killed)
	return _stronger_hit_sound(hit_sound, _hit_sound(next, hit, _card_sound(card)))



func _extra_hit(card: CardData, user: Merc, victim: Enemy, reach: int, factor: float, results: Array, hit_sound: String) -> String:
	if victim == null or victim.is_dead() or user.is_dead():
		return hit_sound
	var had_guard:= victim.block + victim.armor > 0
	var kept:= damage_factor
	damage_factor *= factor
	var dealt:= _attack(user, victim, _card_base_damage(card, user), reach, _ignores_block(card, user), card,
		card_armor_times(card, card.armor_break or user.crown == "sundering"), EnemyTypes.BREAK_MULTIPLIER if card.shield_break or user.crown == "shield_split" else 1.0)
	damage_factor = kept
	results.append(_hit_result(victim, dealt, had_guard))
	return _stronger_hit_sound(hit_sound, _hit_sound(victim, dealt, _card_sound(card)))



func _path_tech_hits(card: CardData, user: Merc, target: Enemy, reach: int, results: Array, debuffed: Array, bowl_before: Array, hit_sound: String) -> String:
	if user.is_dead() or card.damage <= 0:
		return hit_sound
	if card.random_hits:
		scatter_last = null
		for i in maxi(card.hits, 1):
			var pool:= _living_enemies()
			if pool.is_empty() or user.is_dead():
				break
			current_hit = i

			if card.random_no_repeat and pool.size() > 1 and scatter_last != null and scatter_last in pool:
				pool.erase(scatter_last)
			scatter_last = pool.pick_random()

			var turn_pierce: bool = i == 0 and not echoing and Supplies.stat("turn_first_pierce") > 0 and not pierce_used
			force_pierce = turn_pierce
			hit_sound = _extra_hit(card, user, scatter_last, reach, 1.0, results, hit_sound)
			force_pierce = false
			if turn_pierce:
				pierce_used = true
				_flash_supply("turn_first_pierce")
			current_hit = 0
	if card.behind_percent > 0 and target != null:
		hit_sound = _extra_hit(card, user, _living_neighbor(target, 1), reach, card.behind_percent / 100.0, results, hit_sound)
	if card.ricochet and target != null:
		var step: int = 1 if _living_neighbor(target, 1) != null else -1
		var factor:= 0.5
		var bounced: Array = [target]
		var now: Enemy = target
		while _card_base_damage(card, user) * factor >= 1.0:
			var next_one:= _living_neighbor(now, step)
			if next_one == null or next_one in bounced:
				break
			hit_sound = _extra_hit(card, user, next_one, reach, factor, results, hit_sound)
			bounced.append(next_one)
			now = next_one
			factor *= 0.5
	if card.bowl_percent > 0 and bowl_before.size() > 1:
		var flown: Enemy = bowl_before[0]
		var line:= _living_enemies()
		if not flown.is_dead() and not line.is_empty() and line[-1] == flown:
			var bump: int = maxi(_card_base_damage(card, user) * card.bowl_percent / 100, 1)
			for passed in bowl_before.slice(1):
				if not passed.is_dead():
					_work_hit(user, passed, bump)
					if _view_of(passed) not in debuffed:
						debuffed.append(_view_of(passed))

	if user.crown == "sweeping" and target != null and card.needs_target() and not card.target_all:
		hit_sound = _extra_hit(card, user, _living_neighbor(target, 1), reach, CROWN_SWEEP_FACTOR, results, hit_sound)
	return hit_sound



func _use_path_tech(card: CardData, user: Merc, target: Enemy, instance: CardInstance, reaped: bool, guarded: Array, rallied: Array, debuffed: Array, results: Array) -> void:
	if user.is_dead():
		return


	if card.block_strike > 0 and _remake1_block_strike(card, user, target, results):
		pass
	elif card.block_strike > 0 and target != null and not target.is_dead():
		var bash: int = user.block * card.block_strike / 100
		if bash > 0:
			var had_guard:= target.block + target.armor > 0
			var dealt:= _attack(user, target, bash, _card_reach(card, user), _ignores_block(card, user), card)
			results.append(_hit_result(target, dealt, had_guard))

	if card.riposte_percent > 0:
		riposte_mercs[user] = maxi(int(riposte_mercs.get(user, 0)), card.riposte_percent)
		rallied.append(merc_views[user])
	if card.counter_cut > 0:
		counter_mercs[user] = int(counter_mercs.get(user, 0)) + user.card_value(card, card.counter_cut)
		rallied.append(merc_views[user])
	if card.sword_dance > 0:
		dance_mercs[user] = int(dance_mercs.get(user, 0)) + user.card_value(card, card.sword_dance)
		rallied.append(merc_views[user])

	if card.roar:
		for enemy in _living_enemies():
			enemy.called_by = user
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))
		_log(L.t("battle.log.roar", { "display_name": MercTypes.shown_name(user.display_name) }))
	if card.throw_lock and not echoing and user not in throw_next:
		throw_next.append(user)

	if card.allies_cut > 0:
		for merc in _living_mercs():
			allies_cut_now[merc] = maxi(int(allies_cut_now.get(merc, 0)), card.allies_cut)
			rallied.append(merc_views[merc])
	if card.rise_flag and not echoing:
		rise_flags += 1
		path_rise_info.append([card.rise_block, card.rise_percent])
		_log(L.t("battle.log.rise_flag", { "display_name": MercTypes.shown_name(user.display_name) }))
	if card.rotate_enemies:
		_rotate_enemies(card, debuffed)
	if card.next_attack_double and user not in double_next:
		double_next.append(user)
	if card.twin_turn and user not in twin_mercs:
		twin_mercs.append(user)

	if card.poison_transfer > 0 and target != null and not target.is_dead():
		var drawn:= 0
		for merc in _living_mercs():
			drawn += merc.get_status("poison")
			merc.statuses.erase("poison")
		var moved_poison: int = drawn * card.poison_transfer / 100
		if moved_poison > 0:
			target.add_status("poison", moved_poison)
		_log(L.t("battle.log.poison_shift", { "display_name": MercTypes.shown_name(user.display_name), "enemy": target.display_name, "n": moved_poison }))
		if _view_of(target) not in debuffed:
			debuffed.append(_view_of(target))

	if card.deep_poison > 0 and target != null and not target.is_dead():
		var venom: int = card.deep_poison + _poison_bonus(user)
		target.add_status("poison", venom)
		target.poison_floor += venom
		if _view_of(target) not in debuffed:
			debuffed.append(_view_of(target))

	if card.fence_riposte > 0:
		fence_return = maxi(fence_return, card.fence_riposte)
	if card.stake_block > 0:
		stake_total += user.card_value(card, card.stake_block)
	if card.trap_chain:
		chain_traps = true
	if card.lure_to_trap and target != null and not target.is_dead():
		_drag_to_trap(target)
	if card.trap_reset:
		_reset_traps(user, debuffed, card.reset_count if card.reset_count > 0 else 99)
	if card.timed_blast > 0:
		timers.append({ "turn": turn_number + 2, "damage": user.card_value(card, card.timed_blast), "owner": user, "card": card, "name": card.shown_name() })
		_play_sound("fx_keg")
		_log(L.t("battle.log.timed_keg", { "display_name": MercTypes.shown_name(user.display_name), "n": user.card_value(card, card.timed_blast) }))
	if card.fuse_boost > 0:
		fuse_total += user.card_value(card, card.fuse_boost)
	if card.chain_blast:
		chain_kegs = true

	if reaped and not echoing and not card.exhaust and instance not in reap_used and instance in discard_pile:
		reap_used.append(instance)
		if hand.size() < MAX_HAND:
			discard_pile.erase(instance)
			hand.append(instance)
			_log(L.t("battle.log.reap_back", { "shown_name": card.shown_name() }))



func _rotate_enemies(card: CardData, debuffed: Array) -> void:
	var before:= _living_enemies()
	if before.size() < 2:
		return
	_move_enemy(before[0], false, false)
	var after:= _living_enemies()
	for enemy in before:
		if after.find(enemy) != before.find(enemy):
			_note_moved(enemy)
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))
	if after[0] != before[0]:
		for id in card.front_statuses:
			after[0].add_status(id, int(card.front_statuses[id]))



func _drag_to_trap(target: Enemy) -> void:
	var goal:= _trap_target_tile(trap_tile_of(target), false)
	if goal >= 0 and _move_enemy_to(target, goal):
		_note_moved(target)



func _reset_traps(user: Merc, debuffed: Array, count: int = 99) -> void:
	var done:= 0
	for i in range(spent_traps.size() - 1, -1, -1):
		if done >= count:
			break
		var entry: Array = spent_traps[i]
		if entry.size() < 3 or int(entry[2]) != turn_number or int(entry[0]) < 0:
			continue
		spent_traps.remove_at(i)
		var trap: Dictionary = (entry[1] as Dictionary).duplicate(true)
		trap.erase("chained")
		_trap_note_spots()
		_put_trap(int(entry[0]), trap, 99)
		done += 1
		var line:= _line_enemies()
		if int(entry[0]) < line.size() and _view_of(line[int(entry[0])]) not in debuffed:
			debuffed.append(_view_of(line[int(entry[0])]))
	if done > 0:
		_play_sound("fx_trap")
	_log(L.tn("battle.log.traps_reset", done, { "display_name": MercTypes.shown_name(user.display_name) }))



func _path_tech_turn_start() -> void:
	if stake_total > 0 and not fences.is_empty() and not _living_mercs().is_empty():
		_living_mercs()[0].block += stake_total
	for timer in timers.duplicate():
		if turn_number < int(timer["turn"]):
			continue
		timers.erase(timer)
		var parts: PackedStringArray = []
		for enemy in _living_enemies():
			parts.append("%s %d" % [enemy.display_name, _work_hit(timer["owner"], enemy, int(timer["damage"]) + fuse_total, 1.0, 1.0, timer.get("card"))])
		_play_sound("fx_blast")
		if Effects.enabled and fx != null:
			fx.shake(6.0)
		_log(L.t("battle.log.timed_blew", { "name": timer["name"], "join": L.t("battle.sep.comma").join(parts) }))







func _hit_plan(card: CardData, user: Merc, reach: int, lead: bool, target: Enemy = null) -> Array:
	var plan:= []
	var met:= card.cond != "" and _cond_met(card, user, target)
	var count: int = card.cond_hits if met and card.cond_hits > 0 else card.hits


	var twin_extra: bool = card.twin_half
	if twin_extra and not (met and card.cond_hits > 0):
		count = maxi(count - 1, 1)

	if card.twin_hits and _twin_ready(user):
		count = maxi(count, 2)

	if card.users_hits > 0:
		var users:= acted.duplicate()
		if user not in users:
			users.append(user)
		count = clampi(users.size(), 1, card.users_hits)

	if card.lines_hits > 0:
		count = clampi(remake_line_kinds(), 1, card.lines_hits)
	count += remake_extra_hits(card)


	if card.damage > 0 and r502_game != null and user == r502_game:
		count *= 2
	if card.damage > 0 and necro_mad.has(user):
		count += 1

	if card.damage > 0:
		count += _remake_pass_sum(user, target, "hits")
	var remake_shield: bool = card.damage > 0 and _remake_pass_sum(user, target, "shield") > 0

	if card.parry_strike and user.get_status("parrying") > 0:
		count = maxi(count, 2)


	if card.behind_more_hits > 0 and count > 0 and behind_on(user, target):
		count += card.behind_more_hits
	var bare_extra: int = card.bare_hits - count if card.bare_hits > count and count > 0 else 0

	if twin_extra and count > 0:
		count += 1

	var turn_pierce: bool = lead and not echoing and Supplies.stat("turn_first_pierce") > 0 and not pierce_used
	for i in count + bare_extra:
		var first: bool = lead and i == 0 and not echoing

		plan.append({ "factor": 0.5 if card.twin_half and i == count - 1 and count >= 2 else 1.0, "n": i, "if_bare": i >= count,

			"pierce": card.piercing or (card.pierce_first and i == 0) or (met and card.cond_pierce) or (card.bleed_pierce and target != null and target.get_status("bleed") > 0) or user.gear_stat("pierce_all") > 0,


			"break": card.armor_break or user in pouch_break or user.gear_stat("armor_break") > 0 or (first and Supplies.stat("first_attack_break") > 0 and user not in first_attackers) or user.crown == "sundering" or (met and (card.cond_breaks or card.cond_armor_break)),
			"shield": user.crown == "shield_split" or (met and (card.cond_breaks or card.cond_shield_break)) or remake_shield or _pain_break_492(card, user) })
		if first and reach >= Reach.RANGED and Supplies.stat("ranged_echo") > 0 and not ranged_echo_used:
			plan.append({ "factor": 0.5, "n": i, "pierce": card.piercing, "break": card.armor_break })

	if user.crown == "flurry" and count == 1 and not card.random_hits and not plan.is_empty() and plan[0]["factor"] >= 1.0:
		var split: Dictionary = plan[0].duplicate()
		plan[0]["factor"] = CROWN_FLURRY_FACTOR
		split["factor"] = CROWN_FLURRY_FACTOR
		split["n"] = 1
		plan.insert(1, split)

	if user in twin_mercs and not card.random_hits:
		var doubled:= []
		for step in plan:
			doubled.append(step)
			if step["factor"] >= 1.0:
				doubled.append({ "factor": 0.5, "n": step["n"], "pierce": step["pierce"], "break": step["break"] })
		plan = doubled

	if card.twin_hit:
		var bare:= _bare_card(card)
		plan.append({ "factor": 0.5, "n": count, "pierce": bare.piercing, "break": bare.armor_break, "bare": true })
	if turn_pierce and not plan.is_empty():
		plan[0] = plan[0].duplicate()
		plan[0]["pierce"] = true
	return plan



func _bare_card(card: CardData) -> CardData:
	if card.source_path != "" and ResourceLoader.exists(card.source_path):
		return load(card.source_path) as CardData
	return card



func _use_hit_plan(user: Merc, reach: int) -> void:
	if user not in first_attackers:
		first_attackers.append(user)
		if Supplies.stat("first_attack_break") > 0:
			_flash_supply("first_attack_break")
	if not pierce_used:
		pierce_used = true
		if Supplies.stat("turn_first_pierce") > 0:
			_flash_supply("turn_first_pierce")
	if reach >= Reach.RANGED and not ranged_echo_used:
		ranged_echo_used = true
		if Supplies.stat("ranged_echo") > 0:
			_flash_supply("ranged_echo")



func _front_negate_ready(merc: Merc) -> bool:
	return Supplies.stat("front_negate") > 0 and not front_negate_used and not _living_mercs().is_empty() and _living_mercs()[0] == merc




func _supply_aftermath() -> void:
	for merc in _living_mercs():
		if Supplies.stat("bare_block_percent") > 0 and full_armor.get(merc, 0) > 0 and merc.armor <= 0 and merc not in scrapped:
			scrapped.append(merc)
			merc.block += Supplies.part(merc.max_hp, Supplies.stat("bare_block_percent"))
			_flash_supply("bare_block_percent")
		if Supplies.stat("half_heal_percent") > 0 and merc.hp * 2 <= merc.max_hp and merc not in bandaged:
			bandaged.append(merc)
			merc.hp = mini(merc.hp + merc.healed(Supplies.part(merc.max_hp, Supplies.stat("half_heal_percent"))), merc.max_hp)
			_flash_supply("half_heal_percent")



func _supply_times(steps, key: String, active: bool, note: String, count: int = 1) -> float:
	var percent:= Supplies.stat(key) * count
	if Supplies.stat(key) <= 0:
		return 1.0
	return _times(steps, L.t("battle.calc.supply", { "supply_name": Supplies.supply_name(Supplies.holder(key)) }), 1.0 + percent / 100.0, active, note, Supplies.holder(key))



func _give_block(card: CardData, who: Merc, amount: int) -> void:

	amount = _r502_ally_block(who, amount)
	if amount <= 0:
		return
	who.block += amount
	Tally.give_block(acting_merc, who, amount)
	for id in card.guard_statuses:
		who.add_status(id, card.st("guard_statuses", id, acting_merc.card_tier() if acting_merc != null else 1))
	for i in card.cleanse:
		for id in Fittings.BAD_STATUSES:
			if who.get_status(id) > 0:
				who.statuses.erase(id)
				break

	if card.guard_halve_poison and who.get_status("poison") > 0:
		var halved: int = who.get_status("poison") / 2
		if halved > 0:
			who.statuses["poison"] = halved
		else:
			who.statuses.erase("poison")
	who.kept_block += amount * card.lasting_block_percent / 100

	for id in card.guard_cure:
		who.statuses.erase(id)
	if card.sash_block:
		who.sash_block += amount

	who.temp_sturdy = maxi(who.temp_sturdy, card.guard_sturdy)

	_remake_on_block(amount)

	_remake5_on_block(card, who, amount)






func _note_moved(enemy: Enemy, pushed: bool = false) -> void:

	if not enemy_phase:
		_path_moved_ping(enemy)

		if not pushed and acting_merc != null and not acting_merc.is_dead() and acting_merc.perk_stat("shove_block") > 0:
			acting_merc.block += acting_merc.perk_stat("shove_block")

		if acting_merc != null and not acting_merc.is_dead() and acting_merc.weapon_stat("move_draw") > 0 and _once_gear(acting_merc, "move_draw"):
			_draw_cards(acting_merc.weapon_stat("move_draw"))

	if not enemy_phase and acting_merc != null:
		if not own_moved.has(acting_merc):
			own_moved[acting_merc] = []
		if enemy not in own_moved[acting_merc]:
			own_moved[acting_merc].append(enemy)
	if not enemy_phase and enemy not in moved_enemies:
		moved_enemies.append(enemy)

		_remake5_net(enemy)

	if not enemy_phase and Effects.card_fx_on() and enemies.has(enemy):
		_trick.call_deferred("moved", enemy, { "delay": 0.16, "side": -1.0 if pushed else 1.0 })



func _moved_targets() -> Array[Enemy]:
	var found: Array[Enemy] = []
	for enemy in _living_enemies():
		if enemy in moved_enemies:
			found.append(enemy)
	if found.is_empty() and not _living_enemies().is_empty():
		found.append(_living_enemies()[0])
	return found



func _neighbors(merc: Merc) -> Array:
	var living:= _living_mercs()
	var at:= living.find(merc)
	var found:= []
	for i in [at - 1, at + 1]:
		if at >= 0 and i >= 0 and i < living.size():
			found.append(living[i])
	return found



func _twin_combo(user: Merc) -> bool:
	if Notables.stat(user, "twin_combo") <= 0:
		return false
	var pair: String = Notables.NOTABLES[user.notable].get("pair", "")
	return mercs.any(func(merc): return merc != user and merc is Merc and not merc.is_dead() and merc.notable == pair)



static func is_wounded(who: Combatant) -> bool:
	return who.hp * 2 <= who.max_hp



func _user_cond(card: CardData, user: Merc) -> bool:
	match card.cond:
		"combo":
			var previous = _play_state(user, card)["previous"]
			return previous != null and previous != user or Events.oath_combo(user, mercs) or _twin_combo(user)
		"wounded":
			return is_wounded(user)
		"block":
			return user.block > 0
		"hidden":
			return user.get_status("hide") > 0 or user.get_status("dodge") > 0
		"second":
			return _living_mercs().find(user) == 1
		"no_attack":
			return not hand.any(func(one: CardInstance) -> bool: return one.data.damage > 0 and not one.data.unplayable)
		"three_users":
			var users:= acted.duplicate()
			if user not in users:
				users.append(user)
			return users.size() >= 3
		"front_wounded":
			return not _living_mercs().is_empty() and is_wounded(_living_mercs()[0])

		"four":
			return _crew().size() >= 4
		"five":
			return _crew().size() >= 5

		"behind":
			return is_behind(user)

		"fence":
			return not fences.is_empty()

		"after_attack":
			return last_card_attack
		"first_use":
			return card.card_name not in battle_played_names
		"first_turn":
			return turn_number <= 1
		"self_low":
			return user.hp * 10 <= user.max_hp * 3
		"veteran":
			return user.tier >= 4
		"young":
			return user.tier <= 2

		"bow_attack":
			var before = _play_state(user, card)["previous"]


			return before != null and before != user and before is Merc and (before.line() == BOW_LINE or before.path == "rg_venom") and last_card_attack

		"combo_with", "crew", "front_with", "crew_all":
			return _partner_user_cond(card, user)

		"self_moved":
			return user in moved_this_turn
		"flag_up":
			return lasting_count("banner") > 0
		"self_front":
			return not _living_mercs().is_empty() and _living_mercs()[0] == user
		"lasting_n":
			return lasting_count() >= maxi(card.cond_count, 1)

		"self_rear":
			return not _living_mercs().is_empty() and _living_mercs()[-1] == user

		"two_poisoned":
			return _living_enemies().filter(func(one): return one.get_status("poison") > 0).size() >= 2
		"foe_ailing":
			return _living_enemies().any(func(one): return one.get_status("poison") > 0 or one.get_status("weak") > 0)

		"any_moved":
			return moved_enemies.any(func(one): return not one.is_dead())

		"advance_full":
			return path_move_room(user, true) >= maxi(card.forward_steps, 1)
		"retreat_full":
			return path_move_room(user, false) >= maxi(card.back_steps, 1)
	return false



func path_move_room(user: Merc, to_front: bool) -> int:
	var living:= _living_mercs()
	var at:= living.find(user)
	if at < 0:
		return 0
	return at if to_front else living.size() - 1 - at




func _cond_met(card: CardData, user: Merc, target: Combatant = null, receiver: Combatant = null) -> bool:
	if card == null or card.cond == "" or user == null:
		return false

	if card.cond_or_moved and target is Enemy and target in moved_enemies:
		return true


	if card.cond == "behind" and target is Enemy:
		return behind_on(user, target)
	if card.cond in CardData.TARGET_CONDS:
		var enemy:= target as Enemy
		if enemy == null:
			return false
		var vulnerable: bool = enemy.get_status("vulnerable") > 0
		match card.cond:
			"poison": return enemy.get_status("poison") > 0
			"vulnerable": return vulnerable
			"weak": return enemy.get_status("weak") > 0
			"weak_vuln": return vulnerable or enemy.get_status("weak") > 0
			"poison_vuln": return vulnerable or enemy.get_status("poison") > 0
			"moved": return enemy in moved_enemies
			"flinched": return enemy.flinched
			"stripped": return enemy.base_armor > 0 and enemy.armor <= 0
			"winding": return enemy.winding()
			"moved_vuln": return enemy in moved_enemies and vulnerable
			"vuln_low": return vulnerable and enemy.hp * 10 <= enemy.max_hp * 3
			"vuln_winding": return vulnerable and enemy.winding()
			"all_three": return vulnerable and enemy.get_status("poison") > 0 and enemy.get_status("weak") > 0
			"moved_flinched": return enemy in moved_enemies or enemy.flinched
			"low": return enemy.hp * 10 <= enemy.max_hp * 3
			"no_trap": return enemy.traps.is_empty()

			"no_guard": return enemy.block <= 0 and enemy.armor <= 0

			"hit_by": return _hit_by(enemy, card.cond_with)

			"trapped": return not enemy.traps.is_empty() or enemy in remake_trap_hurt

			"either_moved": return enemy in moved_enemies or user in moved_this_turn
			"works_up": return not fences.is_empty() or _living_enemies().any(func(one): return not one.traps.is_empty())

			"weak_poison": return enemy.get_status("weak") > 0 and enemy.get_status("poison") > 0

			"half": return enemy.hp * 2 <= enemy.max_hp
			"hit_turn": return hit_by_turn.has(enemy) or pending_hits.any(func(pair): return pair[1] == enemy)
			"stab_low": return enemy.hp * 10 <= enemy.max_hp * 3 or (enemy.hp * 2 <= enemy.max_hp and behind_on(user, enemy))

			"trap_turn": return enemy in trap_turn_hit

			"armored": return enemy.armor > 0
		return false
	if card.cond in CardData.RECEIVER_CONDS:
		if receiver == null:
			return false
		return is_wounded(receiver) if card.cond == "ally_wounded" else receiver.hp * 10 <= receiver.max_hp * 3
	if acting_merc == user and playing.has("cond_user"):
		return playing["cond_user"]
	return _user_cond(card, user)



func _cond_partial_met(card: CardData, user: Merc, target: Combatant = null) -> bool:
	if card == null or not card.has_partial() or user == null:
		return false
	var enemy:= target as Enemy
	if enemy == null or _cond_met(card, user, target):
		return false
	match card.cond:
		"moved_vuln": return enemy in moved_enemies
		"vuln_low": return enemy.hp * 10 <= enemy.max_hp * 3
		"vuln_winding": return enemy.winding()
		"all_three": return enemy.get_status("poison") > 0 and enemy.get_status("weak") > 0
	return false



func cond_partial_ready(instance: CardInstance) -> bool:
	var card:= instance.data
	var user:= instance.owner
	if card == null or not card.has_partial() or user == null or user.is_dead() or cond_ready(instance):
		return false
	var pool: Array = _living_enemies() if card.any_target or card.target_all or card.hit_moved else _card_pool(card, user)
	return pool.any(func(enemy): return _cond_partial_met(card, user, enemy))



func cond_ready(instance: CardInstance) -> bool:

	return _card_cond_ready(instance) or _gear_cond_ready(instance)


func _card_cond_ready(instance: CardInstance) -> bool:
	var card:= instance.data
	var user:= instance.owner
	if card.cond == "" or user == null or user.is_dead():
		return false
	if card.cond in CardData.TARGET_CONDS or (card.cond == "behind" and card.needs_target()):
		var pool: Array = _living_enemies() if card.any_target or card.target_all or card.hit_moved else _card_pool(card, user)
		return pool.any(func(enemy): return _cond_met(card, user, enemy))
	if card.cond in CardData.RECEIVER_CONDS:
		var allies: Array = _neighbors(user) if card.neighbor_only else _living_mercs()
		return allies.any(func(merc): return _cond_met(card, user, null, merc))
	return _cond_met(card, user)



static func _main_block_field(card: CardData) -> String:
	for field in ["block", "block_self", "block_front", "block_all", "block_partners"]:
		if card.get(field) > 0:
			return field
	return ""




func _swap_enemy_back(enemy: Enemy) -> bool:

	var living:= _line_enemies()
	var at:= living.find(enemy)
	if at < 0 or at >= living.size() - 1:
		return false
	return _swap_enemy_forward(living[at + 1])


func _swap_enemy_forward(enemy: Enemy) -> bool:
	var living:= _line_enemies()
	var at:= living.find(enemy)

	if at <= 0 or enemy.immovable() or living[at - 1].immovable():
		return false
	var old_x:= []
	for view in enemy_views:
		old_x.append(view.global_position.x)
	var moved_views:= enemy_views.duplicate()
	var a:= enemies.find(enemy)
	var b:= enemies.find(living[at - 1])
	enemies[a] = enemies[b]
	enemies[b] = enemy
	var view_a = enemy_views[a]
	enemy_views[a] = enemy_views[b]
	enemy_views[b] = view_a
	_note_moved(enemy)
	_note_moved(enemies[a])

	_trap_sync()
	for i in enemy_views.size():
		enemy_row.move_child(enemy_views[i], i)
	if Effects.enabled:
		_animate_swap.call_deferred(moved_views, old_x)
	return true



func _ally_block_bonus(user: Merc, receiver: Merc) -> int:
	if receiver == user:
		return 0

	var from_back: int = user.trait_stat("back_ally_block") if _living_mercs().find(user) > 0 else 0
	return user.perk_stat("ally_block") + from_back




func _start_taunt(merc: Merc) -> void:
	taunter = merc
	if merc.get_status("taunt") <= 0:
		merc.add_status("taunt", 1)



func _end_taunt() -> void:
	taunter = null

	decoy = null
	reflect_mercs.clear()

	path_halved.clear()
	path_parry_keep.clear()
	for merc in mercs:
		merc.statuses.erase("taunt")

		merc.statuses.erase("parrying")

		merc.statuses.erase("dodge")
		merc.statuses.erase("hide")
	for enemy in enemies:
		enemy.lured_by = null





func moves_left() -> Array:
	var playable:= 0
	for instance in hand:

		if not instance.data.unplayable and card_cost(instance) <= energy and not (instance.data.cost_x and energy <= 0):
			playable += 1

	for i in engines.size():
		if can_fire_siege(i):
			playable += 1
	var can_swap:= false
	for index in _living_mercs().size() - 1:
		if swap_cost(index) <= energy:
			can_swap = true
	return [playable, can_swap]



var end_turn_ready:= false
var end_turn_tween: Tween
func _style_end_turn() -> void:
	var moves:= moves_left()
	end_turn_ready = not battle_over and not input_locked and moves[0] == 0 and not moves[1]
	var style:= StyleBoxFlat.new()
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8)
	style.bg_color = Color(0.62, 0.42, 0.1) if end_turn_ready else Color(0.17, 0.18, 0.22)
	style.border_color = Color(1.0, 0.85, 0.3) if end_turn_ready else Color(0.35, 0.36, 0.42)
	style.set_border_width_all(2 if end_turn_ready else 1)
	for state in ["normal", "hover", "pressed"]:
		end_turn_button.add_theme_stylebox_override(state, style)
	end_turn_button.add_theme_color_override("font_color", Color.WHITE if end_turn_ready else Color(0.7, 0.72, 0.78))
	if end_turn_tween != null and end_turn_tween.is_valid():
		end_turn_tween.kill()
	end_turn_button.modulate = Color.WHITE
	if end_turn_ready and Effects.enabled:
		end_turn_tween = end_turn_button.create_tween().set_loops()
		end_turn_tween.tween_property(end_turn_button, "modulate", Color(1.25, 1.2, 1.05), 0.6)
		end_turn_tween.tween_property(end_turn_button, "modulate", Color.WHITE, 0.6)




var end_turn_confirm: ColorRect
func press_end_turn() -> void:
	if battle_over or input_locked:
		return
	var playable: int = moves_left()[0]
	if not Settings.confirm_end_turn or playable == 0:
		end_turn()
		return
	close_end_turn_confirm()
	_hide_tooltip()
	end_turn_confirm = ColorRect.new()
	end_turn_confirm.color = Color(0, 0, 0, 0.7)
	end_turn_confirm.set_anchors_preset(Control.PRESET_FULL_RECT)
	end_turn_confirm.z_index = 50
	add_child(end_turn_confirm)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	end_turn_confirm.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.17, 0.22)
	style.border_color = Color(1.0, 0.85, 0.3)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var text:= UI.make_label(L.tn("battle.ui.end_turn_ask", int(playable), { "energy": energy, "playable": playable }), 22)
	text.name = "Text"
	box.add_child(text)
	var never:= CheckBox.new()
	never.name = "Never"
	never.text = L.t("battle.ui.dont_ask")
	never.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(never)
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 20)
	box.add_child(buttons)
	var no_button:= Button.new()
	no_button.text = L.t("battle.ui.no_back")
	no_button.custom_minimum_size = Vector2(190, 48)
	no_button.pressed.connect(_act.bind("answer_end_turn", [false]))
	buttons.add_child(no_button)
	var yes_button:= Button.new()
	yes_button.text = L.t("battle.ui.yes_end")
	yes_button.custom_minimum_size = Vector2(190, 48)
	yes_button.pressed.connect(_act.bind("answer_end_turn", [true]))
	buttons.add_child(yes_button)



func answer_end_turn(yes: bool) -> void:
	var never: bool = end_turn_confirm != null and (end_turn_confirm.find_child("Never", true, false) as CheckBox).button_pressed
	close_end_turn_confirm()
	if yes:
		if never:
			Settings.confirm_end_turn = false
			Settings.save()
		end_turn()


func close_end_turn_confirm() -> void:
	if end_turn_confirm != null and is_instance_valid(end_turn_confirm):
		end_turn_confirm.queue_free()
	end_turn_confirm = null









func can_retreat_here() -> bool:

	var quest_leader: bool = contract.has("barrow") or contract.has("ruin")
	if is_duel() or belly or contract.has("boss") or contract.has("gate") or (contract.has("leader") and not quest_leader):
		return false
	return not enemies.any(func(enemy): return (enemy.is_leader and not quest_leader) or enemy.faction == "serpent")



func can_retreat() -> bool:
	return can_retreat_here() and not battle_over and not input_locked and not enemy_phase and not fleeing



func press_retreat() -> void:
	if not can_retreat():
		Sfx.play("deny")
		return
	_hide_tooltip()
	close_retreat_confirm()
	close_end_turn_confirm()
	Sfx.play("open")
	retreat_confirm = ColorRect.new()
	retreat_confirm.name = "RetreatConfirm"
	retreat_confirm.color = Color(0, 0, 0, 0.7)
	retreat_confirm.set_anchors_preset(Control.PRESET_FULL_RECT)
	retreat_confirm.z_index = 50
	add_child(retreat_confirm)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	retreat_confirm.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.17, 0.22)
	style.border_color = Color(0.95, 0.5, 0.4)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var text:= UI.make_label(L.t("battle.ui.retreat_ask"), 22)
	text.name = "Text"
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(text)
	var sub:= UI.make_label(L.t("battle.ui.retreat_sub", { "v1": (L.t("battle.ui.retreat_bandits") if contract.get("faction", "") == "bandit" and not Run.cargo.is_empty() else "") }), 16)
	sub.custom_minimum_size.x = 520
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	box.add_child(sub)
	var buttons:= HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 20)
	box.add_child(buttons)
	var no_button:= Button.new()
	no_button.name = "No"
	no_button.text = L.t("battle.ui.cancel")
	no_button.custom_minimum_size = Vector2(190, 48)
	no_button.pressed.connect(_act.bind("answer_retreat", [false]))
	buttons.add_child(no_button)
	var yes_button:= Button.new()
	yes_button.name = "Yes"
	yes_button.text = L.t("battle.ui.yes_retreat")
	yes_button.custom_minimum_size = Vector2(190, 48)
	yes_button.pressed.connect(_act.bind("answer_retreat", [true]))
	buttons.add_child(yes_button)


func answer_retreat(yes: bool) -> void:
	close_retreat_confirm()
	if yes:
		retreat()
	else:
		Sfx.play("close")


func close_retreat_confirm() -> void:
	if retreat_confirm != null and is_instance_valid(retreat_confirm):
		retreat_confirm.queue_free()
	retreat_confirm = null



func retreat() -> void:
	if not can_retreat():
		return
	fleeing = true
	_log(L.t("battle.msg.retreating"), "", true)
	message_label.text = L.t("battle.msg.retreating")
	await end_turn()



func _escape() -> void:
	if battle_over:
		return
	escaped = true
	_log(L.t("battle.log.escaped"), "", true)
	_finish_battle(false)









var surrender_enemy: Enemy = null
var surrender_choice:= ""
var surrender_hired: Merc = null
var surrender_overlay: ColorRect = null

const SURRENDER_OPTION_WIDTH:= 210



func _begin_surrender(enemy: Enemy) -> void:
	battle_over = true
	input_locked = true
	selected_card = -1
	surrender_enemy = enemy
	enemy.surrendered = true

	Surrender.count_one(enemy)
	enemy.flag_hp = 0
	_hide_tooltip()
	close_retreat_confirm()
	close_end_turn_confirm()

	Chatter.surrendered(enemy)
	_log(L.t("battle.log.surrendered", { "display_name": enemy.display_name, "hp": enemy.hp }), "", true)
	message_label.text = L.t("battle.msg.drops_weapon", { "display_name": enemy.display_name })
	if Effects.enabled and fx != null:
		fx.banner(L.t("battle.fx.surrendered", { "display_name": enemy.display_name }), Surrender.COLOR, 34, 0.2, 1.0)
		if _view_of(enemy) != null:
			fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 40), L.t("battle.fx.surrender"), Surrender.COLOR, 30)

	if Effects.enabled and is_inside_tree():
		get_tree().create_timer(Effects.t(1.0)).timeout.connect(_open_surrender)
	else:
		_open_surrender()



func _open_surrender() -> void:
	if surrender_enemy == null or surrender_choice != "" or not is_inside_tree():
		return
	var enemy:= surrender_enemy
	Sfx.play("open")

	_hide_tooltip()
	surrender_overlay = ColorRect.new()
	surrender_overlay.name = "SurrenderChoice"
	surrender_overlay.color = Color(0, 0, 0, 0.72)
	surrender_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	surrender_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	surrender_overlay.z_index = 24
	add_child(surrender_overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	surrender_overlay.add_child(center)
	var panel:= PanelContainer.new()
	panel.name = "SurrenderPanel"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.17, 0.22)
	style.border_color = Surrender.COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	box.add_child(head)
	var face:= TextureRect.new()
	face.texture = enemy.image
	face.custom_minimum_size = Vector2(72, 72)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.modulate = enemy.tint
	head.add_child(face)
	var head_text:= VBoxContainer.new()
	head_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_text.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(head_text)
	var title:= Icons.line(Icons.chip(Surrender.FLAG_ICON, L.t("battle.surrender.chip"), "", 30), L.t("battle.fx.surrendered", { "display_name": enemy.display_name }), 26, Surrender.COLOR)
	title.name = "SurrenderTitle"
	head_text.add_child(title)
	var sub:= UI.make_label(L.t("battle.surrender.sub", { "hp": enemy.hp, "max_hp": enemy.max_hp }), 16)
	sub.name = "SurrenderSub"
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	head_text.add_child(sub)

	var row:= HBoxContainer.new()
	row.name = "SurrenderOptions"
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	for kind in Surrender.KINDS:
		row.add_child(_make_surrender_option(kind, enemy))
	var foot:= UI.make_label(L.t("battle.surrender.foot"), 14)
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot.custom_minimum_size.x = SURRENDER_OPTION_WIDTH * 4
	foot.add_theme_color_override("font_color", Color(0.7, 0.7, 0.76))
	box.add_child(foot)

	# 捕虜にするか決める前に、地図（次の町までの道のりなど）を確かめられるようにする。見るだけ。
	var map_button:= Button.new()
	map_button.text = L.t("battle.surrender.map")
	map_button.focus_mode = Control.FOCUS_NONE
	map_button.add_theme_font_size_override("font_size", UI.fs(18))
	map_button.name = "SurrenderMap"
	map_button.tooltip_text = L.t("battle.surrender.map_tip")
	map_button.custom_minimum_size = Vector2(200, 44)
	map_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	map_button.pressed.connect(func():
		var view: Control = load("res://scripts/map_screen.gd").open_view(self)
		if view != null:
			view.z_index = surrender_overlay.z_index + 20 if is_instance_valid(surrender_overlay) else view.z_index)
	box.add_child(map_button)

	Guide.notice(self, "surrender", {}, panel)

	UI.raise_by_z(self)


func _make_surrender_option(kind: String, enemy: Enemy) -> PanelContainer:
	var why:= Surrender.block_reason(kind, enemy)
	var option:= PanelContainer.new()
	option.name = "Surrender_" + kind
	option.custom_minimum_size.x = SURRENDER_OPTION_WIDTH
	option.mouse_filter = Control.MOUSE_FILTER_STOP
	option.tooltip_text = Surrender.detail(kind, enemy)
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.22, 0.23, 0.29)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	option.add_theme_stylebox_override("panel", style)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	option.add_child(column)
	var name_line:= Icons.line(Icons.chip(Surrender.ICONS[kind], Surrender.kind_name(kind), "", 28), Surrender.kind_name(kind), 20, Surrender.COLOR)
	column.add_child(name_line)

	var text:= why if why != "" else Surrender.short_line(kind, enemy)
	var line: Control
	if why == "" and Icons.has_gold(text):
		line = Icons.rich_label(text, 15, Color(0.9, 0.9, 0.94), false)
		line.fit_content = true
	else:
		line = UI.make_label(text, 15)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.add_theme_color_override("font_color", Color(0.95, 0.5, 0.45) if why != "" else Color(0.9, 0.9, 0.94))
	line.name = "Line"
	line.custom_minimum_size.x = SURRENDER_OPTION_WIDTH - 20
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(line)
	var button:= Button.new()
	button.name = "Choose"
	button.text = L.t("battle.surrender.pick")
	button.custom_minimum_size = Vector2(SURRENDER_OPTION_WIDTH - 20, 44)
	button.disabled = why != ""
	button.tooltip_text = option.tooltip_text
	button.pressed.connect(_act.bind("choose_surrender", [kind]))
	column.add_child(button)
	return option



func choose_surrender(kind: String) -> void:
	if surrender_enemy == null or surrender_choice != "":
		return
	if Surrender.block_reason(kind, surrender_enemy) != "":
		Sfx.play("deny")
		return
	surrender_choice = kind
	if surrender_overlay != null and is_instance_valid(surrender_overlay):
		surrender_overlay.queue_free()
	surrender_overlay = null
	Sfx.play({ Surrender.RANSOM_KIND: "buy", Surrender.STRIP: "buy", Surrender.HIRE: "hire" }.get(kind, "close"))
	_finish_battle(true)

	if surrender_hired != null:
		party.append(surrender_hired)
		Records.note_merc(surrender_hired)



func _apply_surrender() -> PackedStringArray:
	var enemy:= surrender_enemy
	var lines: PackedStringArray = [L.t("battle.log.surrendered", { "display_name": enemy.display_name, "hp": enemy.hp })]
	match surrender_choice:
		Surrender.RANSOM_KIND:
			lines.append_array(Surrender.capture(enemy))
		Surrender.STRIP:
			lines.append_array(Surrender.strip(enemy))
		Surrender.HIRE:
			surrender_hired = Surrender.make_hire(enemy, party.map(func(merc): return merc.display_name))
			lines.append(L.t("battle.log.surrender_joined", { "display_name": MercTypes.shown_name(surrender_hired.display_name), "job_name": surrender_hired.job_name, "tier": surrender_hired.tier, "hp": surrender_hired.hp, "max_hp": surrender_hired.max_hp, "names": Traits.names(surrender_hired.traits) }))
		_:
			lines.append_array(Surrender.spare(enemy))

	if enemy.quest_id >= 0 and surrender_choice != Surrender.RANSOM_KIND:
		var wanted: Dictionary = Quests.find(enemy.quest_id)
		if not wanted.is_empty():
			lines.append(Quests.fail(wanted, L.t("battle.surrender.not_captive")))
	return lines


func end_turn() -> void:
	if battle_over or input_locked:
		return
	input_locked = true
	selected_card = -1
	_forget_swaps()
	Guide.did(self, "end_turn")
	Guide.close_hint(self)
	_play_sound("end_turn")
	if Effects.enabled:

		var centers:= []
		for i in hand.size():
			centers.append(_hand_card_center(i))
		fx.discard(centers, discard_label.get_global_rect().get_center())
		fx.banner(L.t("battle.fx.enemy_turn"), Color(1.0, 0.55, 0.45), 36, 0.4, 0.3)

	if energy >= 1 and Supplies.stat("saved_energy_draw") > 0:
		next_draw_bonus += Supplies.stat("saved_energy_draw")
		_flash_supply("saved_energy_draw")

	saved_energy = mini(maxi(energy, 0), Supplies.stat("energy_save")) if Supplies.stat("energy_save") > 0 else 0

	baton_card = null
	baton_picking = false

	_e313_turn_end()

	_remake_turn_end()
	if battle_over:
		return

	_r502_turn_end()

	_necro_turn_end_490()
	if battle_over:
		return

	_kin_turn_end_491()

	var carried: Array[CardInstance] = []
	for instance in hand:
		if instance == kept_card and Supplies.stat("keep_card") > 0:
			instance.held = true
		if instance.held:
			carried.append(instance)
		elif instance.data.retain or (instance.data.retain_tier > 0 and instance.owner != null and instance.owner.tier >= instance.data.retain_tier):

			carried.append(instance)
			if instance not in retained:
				retained.append(instance)
		else:
			discard_pile.append(instance)
	hand.clear()
	hand.append_array(carried)
	kept_card = null
	keeping = false
	stashed = []
	stashing = false
	hold_left = 0
	flee_ready = null
	discard_pending = 0

	_resolve_deaths()
	if battle_over:
		return

	if Supplies.stat("front_turn_hp_loss_percent") > 0 and not _living_mercs().is_empty():
		var driven: Merc = _living_mercs()[0]
		driven.hp = maxi(driven.hp - Supplies.part(driven.max_hp, Supplies.stat("front_turn_hp_loss_percent")), mini(driven.hp, 1))
		_flash_supply("front_turn_hp_loss_percent")

	for merc in _living_mercs():
		var cursed: int = merc.gear_stat("turn_end_hp_loss")
		if cursed > 0:
			merc.hp = maxi(merc.hp - cursed, mini(merc.hp, 1))
			_gear_notice(merc, "HP −%d" % cursed, Color(0.85, 0.4, 0.45))

	var was_dazed:= _living_mercs().filter(func(merc): return merc.get_status(DAZE) > 0)
	for merc in _living_mercs():
		merc.tick_down_statuses()


		if merc not in path_aim_keep:
			merc.statuses.erase("aim")

		merc.statuses.erase("rally")
		merc.statuses.erase("breath")
	for merc in was_dazed:
		merc.statuses.erase(DAZE)
		if merc not in daze_rest:
			daze_rest.append(merc)

	if Supplies.stat("rogue_turn_poison") > 0:
		for merc in _living_mercs():
			if merc.line() == ROGUE_LINE:
				merc.add_status("poison", Supplies.stat("rogue_turn_poison"))


	if lullaby_on() and not lullaby_done and _living_mercs().any(func(merc): return merc.kin == "singer"):
		_add_song()

	if belly:
		var amount:= digest_amount()
		belly_turn += 1
		for merc in _living_mercs():
			merc.hit_at_one = merc.hp == 1
			merc.hp = maxi(merc.hp - amount, 0)
		message_label.text = L.t("battle.msg.digest", { "n": amount })
		_log(message_label.text, "", _living_mercs().any(func(merc): return merc.hp <= 0))
		_resolve_deaths()
		if battle_over:
			return

	if await _collector_spare():
		return

	if await _ilse_parley():
		return
	enemy_phase = true

	turn_once = {}

	_mirror_mimic()

	_break_line_now()
	_refresh_ui()


	await _pause()

	for enemy in enemies.duplicate():

		if enemy.hostage:
			if not enemy.is_dead() and not battle_over:
				await _hostage_turn(enemy)
				if battle_over:
					return
			continue
		if enemy.is_dead():

			if enemy.will_rise and not battle_over:
				_rise(enemy)
				_refresh_ui()
				await _pause(enemies.size() >= QUICK_TURN_ENEMIES)
			continue

		var act_rounds:= 2 if _acts_twice(enemy) else 1
		for act_round in act_rounds:
			if act_round == 1:
				if enemy.is_dead() or enemy.flinched or battle_over:
					break

				await _await_second_action()
			var enemy_before:= _snap()
			var enemy_did: String = L.t("battle.skip.staggered") if enemy.flinched else L.t("battle.sep.comma").join(EnemyTypes.describe_action(_action_of(enemy)))
			strike_log = []
			await _enemy_turn(enemy, act_round == 1)
			enemy.mimic_action = {}

			if enemy.trick == "music" and not battle_over and act_round == 0:
				_trick_music(enemy)

			if enemy_skip_notes.has(enemy):
				enemy_did = enemy_skip_notes[enemy]
				enemy_skip_notes.erase(enemy)

			var strike_text:= "" if strike_log.is_empty() else L.t("battle.log.strike_note", { "join": L.t("battle.sep.comma").join(strike_log) })
			_log_changes("%s: %s%s%s" % [enemy.display_name, L.t("battle.log.second") if act_round == 1 else "", enemy_did, strike_text], enemy_before)
			_resolve_deaths()
			_refresh_ui()
			if battle_over:
				return
			await _pause(enemies.size() >= QUICK_TURN_ENEMIES)


	_horde_refill()

	if contract.has("defend") and not battle_over and turn_number >= int(contract["defend"].get("turns", 99)) and not _crew().is_empty():
		for enemy in _living_enemies():
			enemy.fled = true
			enemy.hp = 0
		message_label.text = L.t("battle.msg.held_out")
		_log(message_label.text, "", true)
		enemy_phase = false
		_check_battle_end()
		if battle_over:
			return

	if fleeing:
		enemy_phase = false
		_escape()
		return

	if belly_pending:
		enemy_phase = false
		return
	input_locked = false
	enemy_phase = false
	_start_player_turn()



func _pause(quick: bool = false) -> void:
	if step_delay > 0:

		var hold:= extra_pause
		extra_pause = 0.0
		await get_tree().create_timer((minf(step_delay, QUICK_STEP_DELAY) if quick else step_delay) + hold).timeout





func _hostage_turn(hostage: Enemy) -> void:
	var before:= _snap()
	if _apply_poison(hostage):
		message_label.text = L.t("battle.msg.enemy_poisoned", { "display_name": hostage.display_name })
		_log_changes("%s: %s" % [hostage.display_name, L.t("battle.skip.poison_died") if hostage.is_dead() else L.t("battle.skip.poison_hurt")], before)
		_resolve_deaths()
		_refresh_ui()
		await _pause(enemies.size() >= QUICK_TURN_ENEMIES)
	if not hostage.is_dead():
		hostage.tick_down_statuses()



func _enemy_turn_start(enemy: Enemy) -> bool:

	enemy.block = 0
	enemy_skip_notes.erase(enemy)

	enemy.statuses.erase("dodge")

	enemy.statuses.erase("hide")
	enemy.statuses.erase("provoke")
	enemy.statuses.erase("provoke_all")

	enemy.statuses.erase("brace")
	enemy.melee_reflect = 0

	_shake_off(enemy)

	_spit_poison(enemy)
	if int(enemy.traits.get("purge_at", 0)) > 0:
		enemy.purge_now = 1 if enemy.get_status("poison") >= int(enemy.traits["purge_at"]) else 0
	if _apply_poison(enemy):
		message_label.text = L.t("battle.msg.enemy_poisoned", { "display_name": enemy.display_name })
		_refresh_ui()
		if enemy.is_dead():
			enemy_skip_notes[enemy] = L.t("battle.skip.poison_died")
			return false
		await _pause()

	if _kin_burn_491(enemy):
		_refresh_ui()
		if enemy.is_dead():
			enemy_skip_notes[enemy] = L.t("r491.skip.burn_died")
			return false


	if _necro_cling_tick_489(enemy):
		enemy_skip_notes[enemy] = L.t("r489.skip.cling_died")
		return false

	enemy.hp = mini(enemy.hp + enemy.traits.get("regen", 0), enemy.max_hp)

	if enemy.traits.get("veteran", false):
		enemy.add_status("strength", VETERAN_STRENGTH)

	if enemy.has_crown("tenacious"):
		enemy.hp = mini(enemy.hp + maxi(roundi(enemy.max_hp * 0.1), 1), enemy.max_hp)
	if enemy.has_crown("wary"):
		enemy.block += maxi(roundi(enemy.max_hp * 0.15), 1)
	if enemy.has_crown("nimble"):
		enemy.statuses["dodge"] = 1

	if _fresh_waiting(enemy):
		message_label.text = L.t("battle.msg.watching", { "display_name": enemy.display_name })
		enemy_skip_notes[enemy] = L.t("battle.skip.watching")
		return false

	if _r502_listen_turn(enemy):
		return false


	if enemy.asleep:
		if enemy.sleep_more > 0:
			enemy.sleep_more -= 1
		else:
			enemy.asleep = false
		message_label.text = L.t("battle.msg.asleep", { "display_name": enemy.display_name })
		enemy_skip_notes[enemy] = L.t("battle.skip.asleep")
		return false

	if enemy.pinned:
		enemy.pinned = false
		enemy.stun_rest = true

		message_label.text = L.t("battle.msg.rammed" if enemy.rammed else "battle.msg.pinned", { "display_name": enemy.display_name })
		enemy_skip_notes[enemy] = L.t("battle.skip.rammed" if enemy.rammed else "battle.skip.pinned")
		enemy.rammed = false
		return false
	enemy.stun_rest = false

	if enemy.flinched:
		enemy.flinched = false
		enemy.turn_index = 0
		message_label.text = L.t("battle.msg.staggered", { "display_name": enemy.display_name })
		return false

	return true



func _enemy_turn(enemy: Enemy, again: bool = false) -> void:
	acting_merc = null
	acting_enemy = enemy

	Combatant.status_source = enemy.type_id
	if not again:
		var go_on: bool = await _enemy_turn_start(enemy)
		if not go_on:
			return

	elif _fresh_waiting(enemy):
		return

	if DragonEgg.is_thief(enemy):
		_egg_thief_turn(enemy)
		return
	var action:= _action_of(enemy)

	if serpent_stage != null and is_instance_valid(serpent_stage):
		serpent_stage.on_action(enemy, action)

	if action.has("master"):
		await _master_fire(enemy, action)

	Chatter.enemy_action(enemy, action)

	if boss_fx != null and is_instance_valid(boss_fx):
		boss_fx.on_action(enemy, action)

	if enemy.type_id == ALBRECHT:
		_albrecht_ledger(enemy, action.has("interest"))
	var target:= _enemy_target(enemy)

	if _kin_turned_491(enemy, action):
		target = null

	_path_cloak_cover(enemy, action, target)

	var fenced:= _fence_takes(enemy)

	var fence_front:= fenced and _fence_front(enemy)
	var fenced_hits:= 0
	var messages: PackedStringArray = []
	var enemy_view:= _view_of(enemy)

	if action.get("bound", false) or (_bound_now(enemy) and not action.has("damage") and not action.has("damage_all") and (enemy.current_action().has("damage") or enemy.current_action().has("damage_all"))):
		messages.append(L.t("battle.msg.bound", { "display_name": enemy.display_name }))
	if action.get("windup", false):
		messages.append(L.t("battle.msg.winding", { "display_name": enemy.display_name, "v2": EnemyTypes.action_label(action) if action.has("label") else L.t("battle.word.windup") }))

	if action.get("flee", false) or _will_flee(enemy):
		enemy.fled = true
		enemy.hp = 0
		message_label.text = L.t("battle.msg.fled", { "display_name": enemy.display_name })
		enemy_skip_notes[enemy] = L.t("battle.skip.fled")
		_play_sound("draw")
		return

	if action.has("repair"):
		var mended:= _repair_target(enemy)
		mended.armor = mini(mended.armor + action["repair"], mended.base_armor)
		messages.append(L.t("battle.msg.mended_armor", { "display_name": enemy.display_name, "display_name2": mended.display_name }))
		_play_sound("enemy_block")
		fx.guard([_view_of(mended)])
	if action.get("wait", false):
		messages.append(L.t("battle.msg.bracing", { "display_name": enemy.display_name }))

	if action.get("breath", false):
		messages.append(L.t("battle.msg.breath", { "display_name": enemy.display_name }))

	if (action.has("damage") or action.has("damage_all")) and turn_number not in enemy.attack_turns:
		enemy.attack_turns.append(turn_number)

	if action.has("self_damage"):
		enemy.hp = maxi(enemy.hp - action["self_damage"], 1)

	var style:= Effects.SLASH if enemy.faction in ARMED_FACTIONS else Effects.BASH
	if enemy.reach >= Reach.RANGED:
		style = Effects.SHOOT
	elif enemy.reach >= 2:
		style = Effects.THRUST

	var negated:= false
	var dodged_all: Array = []
	if not action.has("damage") and not action.get("player_statuses", {}).is_empty() and target != null and _dodge(target, false):
		negated = true
		messages.append(L.t("battle.msg.dodged", { "display_name": MercTypes.shown_name(target.display_name) }))


	var sweep_pair: Array = _living_mercs().slice(0, 2)

	if action.has("damage") and target != null and EnemyTypes.spread_kind(action) != "":
		_spread_strikes(enemy, action, style, enemy_view, messages)
	elif action.has("damage") and target != null:

		var dealt:= 0
		var results: Array = []
		for i in action.get("hits", 1):
			if target.is_dead() or enemy.is_dead():
				break

			var guard_layers: Array = _guard_layers(fence_front) if fenced else []
			var at_fence: bool = fenced and not guard_layers.is_empty()

			if not at_fence and _dodge(target):
				messages.append(L.t("battle.msg.dodged", { "display_name": MercTypes.shown_name(target.display_name) }))
				continue
			var had_guard:= target.block + target.armor > 0 or at_fence

			if at_fence:
				target.outer_layers = guard_layers
			dealt = _enemy_strike(enemy, target, action, true)
			target.outer_layers = []

			var fence_stopped: bool = at_fence and dealt == 0 and target.last_blocked + target.last_absorbed == 0
			if at_fence:
				_settle_fences(enemy, target.last_fenced)
			if fence_stopped:
				fenced_hits += 1
			results.append(_hit_result(target, dealt, had_guard))
			var note:= strike_note
			_pain_to_strength(target, dealt)

			if enemy.traits.get("drain", false) and not enemy.is_dead():
				enemy.hp = mini(enemy.hp + dealt, enemy.max_hp)
			if fence_stopped:
				messages.append(L.t("battle.msg.fence_caught", { "display_name": enemy.display_name }))
				enemy.block += enemy.weapon_stat("guard_on_hit")
				continue

			if action.has("steal"):
				var taken:= clampi(Run.gold, 0, action["steal"])
				Run.gold -= taken
				enemy.stolen += taken
				if taken > 0:
					messages.append(L.t("battle.msg.gold_stolen", { "taken": taken }))

				if enemy.stolen_cargo.is_empty():
					var grabbed: Dictionary = Trade.steal_one()
					if not grabbed.is_empty():
						enemy.stolen_cargo.append(grabbed)
						messages.append(L.t("battle.msg.cargo_stolen", { "good_name": Trade.good_name(grabbed["id"]) }))

			if action.has("interest"):
				_collector_interest(enemy, int(action["interest"]))

			if enemy.weapon_stat("poison_on_hit") > 0:
				target.add_status("poison", enemy.weapon_stat("poison_on_hit"))

			if enemy.has_crown("venomous"):
				target.add_status("poison", Crowns.enemy_venom(enemy.tier))
			enemy.block += enemy.weapon_stat("guard_on_hit")
			messages.append(L.t("battle.msg.hits", { "display_name": enemy.display_name, "display_name2": MercTypes.shown_name(target.display_name), "dealt": dealt }))
			if note != "":
				messages.append(note)

		negated = results.is_empty() or fenced_hits == results.size()

		if results.is_empty():
			_play_sound("draw")
		else:
			_play_hits(HitSounds.plan(enemy, style, results))

		var attack_options:= { "tier": enemy.tier }
		if EnemyTypes.TYPES.get(enemy.type_id, {}).get("magic", false):
			attack_options["color"] = MAGIC_COLOR
			fx.gather(enemy_view, MAGIC_COLOR)
		fx.attack(style, enemy_view, results, attack_options)



		var wedged: bool = (Supplies.stat("front_no_knockback") > 0 and _living_mercs().find(target) == 0) or (target is Merc and target.crown == "giant")
		if action.get("knockback", false) and not negated and not wedged and not target.is_dead() and _move_merc(target, false):
			messages.append(L.t("battle.msg.knocked_back", { "display_name": MercTypes.shown_name(target.display_name) }))

		if action.get("daze", false) and not negated and not target.is_dead():
			var dazed_note:= _daze(target)
			if dazed_note != "":
				messages.append(dazed_note)

	if action.get("sweep", false) and target != null and not enemy.is_dead():
		for other: Merc in sweep_pair:
			if other == target or other.is_dead() or _dodge(other):
				continue
			for i in action.get("hits", 1):
				var had_guard:= other.block + other.armor > 0
				var swept:= _enemy_strike(enemy, other, action, false)
				_pain_to_strength(other, swept)
				fx.attack(style, enemy_view, [_hit_result(other, swept, had_guard)], { "tier": enemy.tier })
	if action.has("damage_all"):

		var worst:= 0
		var wave_results: Array = []

		var wave_order: Array = []
		for rep in maxi(int(action.get("all_hits", 1)), 1):
			wave_order.append_array(_living_mercs())

			if corpse_up():
				_corpse_take(_attack_damage(enemy, null, action["damage_all"]), EnemyTypes.BREAK_MULTIPLIER if action.get("shield_break", false) else 1.0)
		for merc: Merc in wave_order:
			if merc.is_dead():
				continue

			if _necro_veiled(merc):
				continue

			if _dodge(merc):
				if merc not in dodged_all:
					dodged_all.append(merc)
				continue
			var had_guard:= merc.block + merc.armor > 0

			wave_attack = true

			var wave_split: float = EnemyTypes.BREAK_MULTIPLIER if action.get("shield_break", false) and merc.gear_stat("no_break") <= 0 else 1.0
			_shoulder_on(enemy, merc)
			var dealt_all:= merc.take_damage(_attack_damage(enemy, merc, action["damage_all"]), false, -1, 1, wave_split)
			_shoulder_off(merc)
			wave_attack = false
			if Equipment.reach_cut(merc.armor_item, true) > 0:
				_log_strike(L.t("battle.strike.wave_cut", { "item_name": Equipment.item_name(merc.armor_item), "_tenths": Equipment._tenths(Equipment.reach_cut(merc.armor_item, true)) }))
			Tally.note_attack(enemy, merc, null, dealt_all, last_sturdy_cut)
			wave_results.append(_hit_result(merc, dealt_all, had_guard))
			_pain_to_strength(merc, dealt_all)
			worst = maxi(worst, dealt_all)
		messages.append(L.t("battle.msg.wave", { "display_name": enemy.display_name }))
		_play_sound("fx_sweep" if worst > 0 else "block", 0.8)


		var wave_label:= String(action.get("label", ""))
		var wave_color:= Effects.FIRE_COLOR if (L.text_in(L.SOURCE, wave_label) if L.has(wave_label) else wave_label).contains("炎") else Color(0.95, 0.95, 1.0)
		fx.wave(enemy_view, _views_of(_living_mercs()), wave_color)
		fx.attack(Effects.SWEEP, enemy_view, wave_results, { "together": true, "color": wave_color })

	if action.get("push_front", false) and not enemy.is_dead():
		var pushed:= _push_front_back()
		if pushed != null:
			messages.append(L.t("empire.msg.pushed", { "name": MercTypes.shown_name(pushed.display_name) }))
	if action.has("block"):
		enemy.block += _block_amount(enemy, action["block"])
		messages.append(L.t("battle.msg.guarding", { "display_name": enemy.display_name }))
		_play_sound("enemy_block")
		fx.guard([enemy_view])

	if action.has("provoke"):
		var everyone: bool = action["provoke"] == "all"
		enemy.add_status("provoke_all" if everyone else "provoke", 1)
		enemy.block += _block_amount(enemy, _provoke_block(enemy))
		messages.append(L.t("battle.msg.provoke_all" if everyone else "battle.msg.provoke", { "display_name": enemy.display_name }))
		_play_sound("enemy_block")
		fx.guard([enemy_view])
	if action.has("allies_block"):
		for ally in _living_enemies():
			ally.block += action["allies_block"]
		messages.append(L.t("battle.msg.guard_all", { "display_name": enemy.display_name }))
		_play_sound("enemy_block")
		fx.guard(_views_of(_living_enemies()))
	if target != null and not target.is_dead() and not negated:
		for id in action.get("player_statuses", {}):
			target.add_status(id, action["player_statuses"][id])
			messages.append(L.t("battle.msg.took_status", { "display_name": MercTypes.shown_name(target.display_name), "display_name2": Status.display_name(id) }))
			_play_sound("debuff")
			if id == "poison":
				fx.poison([_view_of(target)], 0.2)
			else:
				fx.weaken([_view_of(target)], 0.2)

	if not action.has("damage_all") and not action.get("all_statuses", {}).is_empty():
		for merc in _living_mercs():
			if _dodge(merc, false):
				dodged_all.append(merc)
	for id in action.get("all_statuses", {}):
		for merc in _living_mercs():
			if merc not in dodged_all and not _necro_veiled(merc):
				merc.add_status(id, action["all_statuses"][id])
		messages.append(L.t("battle.msg.all_took_status", { "display_name": Status.display_name(id) }))
		_play_sound("debuff")
		if id == "poison":
			fx.poison(_views_of(_living_mercs()))
		else:
			fx.weaken(_views_of(_living_mercs()))
	for id in action.get("self_statuses", {}):
		enemy.add_status(id, action["self_statuses"][id])
		messages.append(L.t("battle.msg.gained_status", { "display_name": enemy.display_name, "display_name2": Status.display_name(id) }))
		_play_sound("buff")
		fx.rally([enemy_view], Color(1.0, 0.6, 0.5))
	for id in action.get("allies_statuses", {}):
		for ally in _living_enemies():
			ally.add_status(id, action["allies_statuses"][id])
		messages.append(L.t("battle.msg.gave_status", { "display_name": enemy.display_name, "display_name2": Status.display_name(id) }))
		_play_sound("buff")
		fx.rally(_views_of(_living_enemies()), Color(1.0, 0.6, 0.5))

	if action.has("heal_ally"):
		var wounded: Enemy = null
		for ally in _living_enemies():
			if ally.hp < ally.max_hp and (wounded == null or ally.max_hp - ally.hp > wounded.max_hp - wounded.hp):
				wounded = ally
		if wounded != null:
			wounded.hp = mini(wounded.hp + action["heal_ally"], wounded.max_hp)
			messages.append(L.t("battle.msg.healed_ally", { "display_name": enemy.display_name, "display_name2": wounded.display_name }))
			_play_sound("buff")
			fx.rally([_view_of(wounded)], Color(0.55, 0.9, 0.55))
		else:
			enemy.block += HEAL_FALLBACK_BLOCK
			_play_sound("enemy_block")

	_poison_care(enemy, action, messages)

	for i in (0 if negated else action.get("fatigue", 0)):
		discard_pile.append(CardInstance.new(load(FATIGUE_CARD) as CardData))
	if action.has("fatigue") and not negated:
		messages.append(L.t("battle.msg.fatigue_forced"))
		_play_sound("debuff")

	if action.has("neighbor_block"):
		var line:= _living_enemies()
		var at:= line.find(enemy)
		var covered: Array = []
		for index in [at - 1, at, at + 1]:
			if index >= 0 and index < line.size():
				line[index].block += action["neighbor_block"]
				covered.append(_view_of(line[index]))
		messages.append(L.t("battle.msg.guard_neighbors", { "display_name": enemy.display_name }))
		_play_sound("enemy_block")
		fx.guard(covered)

	if action.has("molt"):
		for ally in _living_enemies():
			ally.armor = mini(ally.armor + maxi(roundi(ally.base_armor * action["molt"] / 100.0), 0), ally.base_armor)
		messages.append(L.t("battle.msg.shed_skin", { "display_name": enemy.display_name }))
		_play_sound("enemy_block")
		fx.guard(_views_of(_living_enemies()))

	if action.has("allies_armor") or action.has("ally_armor"):
		_empire_mend(enemy, action, messages)
	if action.get("revive", false):
		var risen:= _revive_one()
		if risen != null:
			messages.append(L.t("battle.msg.raised", { "display_name": enemy.display_name, "display_name2": risen.display_name }))
			_play_sound("debuff")

			fx.gather(_view_of(risen), Color(0.7, 0.5, 1.0))
		else:

			enemy.block += REVIVE_FALLBACK_BLOCK
			messages.append(L.t("battle.msg.guarding", { "display_name": enemy.display_name }))
			_play_sound("enemy_block")

	if action.get("call", false):
		var called: Enemy = _revive_one() if not enemy.called_once else null
		if called != null:
			enemy.called_once = true
			called.hp = called.max_hp
			messages.append(L.t("battle.msg.called_new", { "display_name": enemy.display_name, "display_name2": called.display_name }))
			_play_sound("debuff")
			fx.gather(_view_of(called), Color(0.6, 0.85, 0.5))
		else:
			enemy.block += REVIVE_FALLBACK_BLOCK
			messages.append(L.t("battle.msg.guarding", { "display_name": enemy.display_name }))
			_play_sound("enemy_block")


	if action.has("call_type"):
		var summoned: Array = []
		if not enemy.called_once:
			for n in action.get("call_count", 1):
				var fresh:= _summon(action["call_type"])
				if fresh != null:
					summoned.append(fresh)
		if not summoned.is_empty():
			enemy.called_once = true
			messages.append(L.t("battle.msg.called", { "display_name": enemy.display_name, "join": L.t("battle.sep.comma").join(summoned.map(func(one): return one.display_name)) }))
			_play_sound("debuff")
			for one in summoned:
				fx.gather(_view_of(one), Color(0.6, 0.85, 0.5))
		else:
			enemy.block += REVIVE_FALLBACK_BLOCK
			messages.append(L.t("battle.msg.guarding", { "display_name": enemy.display_name }))
			_play_sound("enemy_block")
	if action.has("label") and not action.has("damage") and not action.has("damage_all"):
		fx.gather(enemy_view, Effects.FIRE_COLOR)

	if action.has("master"):
		_master_effects(enemy, action, target, messages)
	message_label.text = " ".join(messages)

	if not again:
		enemy.tick_down_statuses()

		if enemy.get_status("bleed") > 0:
			enemy.add_status("bleed", enemy.get_status("bleed") / 2 - enemy.get_status("bleed"))

	_flush_spring()

	if enemy.has_crown("frenzied") and not again:
		enemy.frenzy += 1

	if action.get("windup", false) and enemy.windup_delay > 0:
		enemy.windup_delay -= 1


	elif not action.has("master") and not action.get("breath", false):
		enemy.turn_index += 1

	if action.get("command", false) and not enemy.is_dead():
		var ordered:= _command_target(enemy)
		if ordered != null:
			var order_text:= L.t("battle.msg.ordered", { "display_name": enemy.display_name, "display_name2": ordered.display_name })
			_play_sound("buff")
			fx.rally([_view_of(ordered)], Color(1.0, 0.85, 0.3))

			await _await_second_action()
			await _enemy_turn(ordered)
			message_label.text = "%s %s" % [order_text, message_label.text]

	if action.get("command_all", false) and not enemy.is_dead():
		var ordered_all:= _command_all_targets(enemy)
		if not ordered_all.is_empty():
			var order_all_text:= L.t("empire.msg.command_all", { "display_name": enemy.display_name })
			_play_sound("buff")
			fx.rally(_views_of(ordered_all), Color(1.0, 0.85, 0.3))
			for ally: Enemy in ordered_all:
				if battle_over or ally.is_dead() or _crew().is_empty():
					break
				await _await_second_action()
				var ally_before:= _snap()
				strike_log = []
				var ally_did: String = L.t("battle.sep.comma").join(EnemyTypes.describe_action(_action_of(ally)))
				await _enemy_turn(ally, true)
				_log_changes("%s: %s%s" % [ally.display_name, L.t("empire.log.ordered"), ally_did], ally_before)
				_resolve_deaths()
				_refresh_ui()
			message_label.text = "%s %s" % [order_all_text, message_label.text]



func _await_second_action() -> void:
	if step_delay <= 0 or not is_inside_tree():
		return
	var wait:= _second_action_delay()
	if wait > 0.0:
		await get_tree().create_timer(wait).timeout




const SUMMON_LIMIT:= 5



func _enemy_slots_used() -> int:
	return enemies.filter(func(enemy): return not enemy.fled and (not enemy.is_dead() or enemy.will_rise or enemy.silenced)).size()





func _add_boss_minion() -> void:
	if enemies.size() >= SUMMON_LIMIT:
		return
	var kinds: Array = []
	for enemy in enemies:
		if enemy.is_leader or enemy.mirrored or enemy.faction == "serpent" or enemy.type_id in kinds \
		or enemy.type_id in BossTricks.KEEPER_TYPES.values() \
		or not EnemyTypes.TYPES.get(enemy.type_id, {}).get("pattern", []).any(func(action): return action.has("damage")):
			continue
		kinds.append(enemy.type_id)
	if kinds.is_empty():
		return
	var type_id: String = kinds.pick_random()
	var at:= 0
	for i in enemies.size():
		if enemies[i].type_id == type_id:
			at = i + 1
	enemies.insert(at, Enemy.new(EnemyTypes.TYPES[type_id], type_id))




func _summon(type_id: String) -> Enemy:
	if not EnemyTypes.TYPES.has(type_id) or _enemy_slots_used() >= SUMMON_LIMIT:
		return null
	var fresh:= Enemy.new(EnemyTypes.TYPES[type_id], type_id)
	if Enemy.power_enabled:
		var power:= Enemy.power_for(fresh.tier, false)
		var step:= Enemy.step_power_here()

		var minion: Array = Enemy.minion_map_power(contract) if fresh.tier == 0 and fresh.faction != "serpent" else [1.0, 1.0]

		var damp: Array = Enemy.boss_fight_damp(contract)
		fresh.apply_power(power[0] * step[0] * minion[0] * damp[0], power[1] * step[1] * minion[1] * damp[1])

		fresh.max_hp = (fresh.max_hp * FactionSpoils.tough_hp_percent(fresh.faction, fresh.tier) + 99) / 100
	fresh.max_hp = (fresh.max_hp * Run.enemy_hp_percent() + 99) / 100
	fresh.apply_guard_percent(Run.enemy_guard_percent())
	fresh.hp = fresh.max_hp
	fresh.called_once = true

	_note_arrival(fresh)
	Enemy.assign_looks(enemies + [fresh])
	enemies.append(fresh)
	Records.note_met([type_id])
	var view:= _make_combatant_view(fresh, true)
	view.clicked.connect(func(clicked_view): _act("_on_enemy_clicked", [_ref(clicked_view)]))
	enemy_views.append(view)
	enemy_row.add_child(view)
	return fresh



func _command_target(enemy: Enemy) -> Enemy:
	for ally in _living_enemies():
		if ally != enemy and not ally.flinched and not ally.current_action().get("command", false):
			return ally
	return null





func _command_all_targets(enemy: Enemy) -> Array:
	return _living_enemies().filter(func(ally): return ally != enemy and not ally.hostage and not ally.flinched and not ally.asleep and not ally.pinned \
		and not ally.current_action().get("command_all", false) and not ally.current_action().get("command", false))




func _spread_strikes(enemy: Enemy, action: Dictionary, style: String, enemy_view: CombatantView, messages: PackedStringArray) -> void:
	var order: Array = []
	var group:= EnemyTypes.spread_group(action, _living_mercs())
	for merc in group:
		for i in maxi(int(action.get("hits", 1)), 1):
			order.append(merc)
	if EnemyTypes.spread_kind(action) == "scatter":
		for i in maxi(int(action.get("hits", 1)), 1):
			order.append(null)
	var results: Array = []
	var dealt_to:= {}
	var dazed:= []
	for one in order:
		if enemy.is_dead() or _crew().is_empty():
			break
		var merc: Merc = one
		if merc == null:
			var alive:= _living_mercs()
			if alive.is_empty():
				break
			merc = alive[randi() % alive.size()]
		if merc.is_dead():
			continue
		if _dodge(merc):
			messages.append(L.t("battle.msg.dodged", { "display_name": MercTypes.shown_name(merc.display_name) }))
			continue
		var had_guard:= merc.block + merc.armor > 0
		var dealt:= _enemy_strike(enemy, merc, action, true)
		_pain_to_strength(merc, dealt)
		results.append(_hit_result(merc, dealt, had_guard))
		dealt_to[merc] = int(dealt_to.get(merc, 0)) + dealt
		enemy.block += enemy.weapon_stat("guard_on_hit")

		if action.get("daze", false) and not merc.is_dead() and merc not in dazed:
			dazed.append(merc)
			var dazed_note:= _daze(merc)
			if dazed_note != "":
				messages.append(dazed_note)
	for merc in dealt_to:
		messages.append(L.t("battle.msg.hits", { "display_name": enemy.display_name, "display_name2": MercTypes.shown_name(merc.display_name), "dealt": dealt_to[merc] }))
	if results.is_empty():
		_play_sound("draw")
	else:
		_play_hits(HitSounds.plan(enemy, style, results))
	fx.attack(style, enemy_view, results, { "tier": enemy.tier })



func _push_front_back() -> Merc:
	var living:= _living_mercs()
	if living.size() < 2:
		return null
	var front: Merc = living[0]
	if Supplies.stat("front_no_knockback") > 0 or front.crown == "giant":
		return null
	var moved_views:= []
	var old_x:= []
	for one in mercs:
		moved_views.append(merc_views[one])
		old_x.append(merc_views[one].global_position.x)
	var at:= mercs.find(front)
	var behind:= mercs.find(living[1])
	mercs[at] = living[1]
	mercs[behind] = front
	_sync_party()
	if front not in moved_this_turn:
		moved_this_turn.append(front)
	_remake2_moved(front)
	_refresh_gear_armor()
	if Effects.enabled:
		_animate_swap.call_deferred(moved_views, old_x)
	return front



func _empire_mend(enemy: Enemy, action: Dictionary, messages: PackedStringArray) -> void:
	var mended: Array = []
	if action.has("allies_armor"):
		for ally in _living_enemies():
			if ally.armor < ally.base_armor:
				ally.armor = mini(ally.armor + int(action["allies_armor"]), ally.base_armor)
				mended.append(ally)
		messages.append(L.t("empire.msg.allies_armor", { "display_name": enemy.display_name }))
	if action.has("ally_armor"):
		var worst: Enemy = null
		for ally in _living_enemies():
			if ally.base_armor - ally.armor > 0 and (worst == null or ally.base_armor - ally.armor > worst.base_armor - worst.armor):
				worst = ally
		if worst != null:
			worst.armor = mini(worst.armor + int(action["ally_armor"]), worst.base_armor)
			mended.append(worst)
			messages.append(L.t("battle.msg.mended_armor", { "display_name": enemy.display_name, "display_name2": worst.display_name }))
		else:
			messages.append(L.t("empire.msg.no_mend", { "display_name": enemy.display_name }))
	_play_sound("enemy_block")
	if not mended.is_empty():
		fx.guard(_views_of(mended))



func _aim_name(enemy: Enemy, target: Merc) -> String:
	var spread:= EnemyTypes.spread_word(_action_of(enemy))
	if spread != "":
		return spread

	var fenced: bool = bool(forecast_aim[enemy][1]) if forecast_aim.has(enemy) and forecast_aim[enemy][0] == target else _fence_takes(enemy)
	return _fence_word() if fenced else MercTypes.shown_name(target.display_name)



func _will_flee(enemy: Enemy) -> bool:
	return enemy.traits.get("coward", false) and _living_enemies().size() == 1 and not enemy.is_leader



func _rise(enemy: Enemy) -> void:
	enemy.will_rise = false
	enemy.risen = true
	enemy.hp = maxi(enemy.max_hp / 2, 1)
	enemy.block = 0

	enemy.armor = 0
	enemy.statuses.clear()
	enemy.turn_index = 0
	_wake_fresh(enemy)
	defeated.erase(enemy)
	message_label.text = L.t("battle.msg.rose", { "display_name": enemy.display_name })
	_play_sound("debuff")
	fx.gather(_view_of(enemy), Color(0.7, 0.5, 1.0))



func _pain_to_strength(merc: Merc, dealt: int) -> void:
	if dealt > 0 and not merc.is_dead() and merc.perk_stat("hurt_strength") > 0:
		merc.add_status("strength", merc.perk_stat("hurt_strength"))



func _wake_fresh(enemy: Enemy) -> void:

	_note_arrival(enemy)
	enemy.asleep = false
	enemy.sleep_more = 0
	enemy.pinned = false
	enemy.rammed = false
	enemy.stun_rest = false
	enemy.flinched = false



func _revive_one() -> Enemy:
	for fallen_enemy in enemies:
		if fallen_enemy.is_dead() and not fallen_enemy.is_leader and not fallen_enemy.fled:
			fallen_enemy.once_fallen = true
			fallen_enemy.hp = maxi(fallen_enemy.max_hp / 2, 1)
			fallen_enemy.block = 0

			fallen_enemy.armor = 0
			fallen_enemy.statuses.clear()
			fallen_enemy.turn_index = 0
			_wake_fresh(fallen_enemy)
			defeated.erase(fallen_enemy)
			return fallen_enemy
	return null








func _plus(steps, label: String, value: int, active: bool = true, note: String = "", icon: String = "") -> int:
	if value != 0 and steps != null:
		steps.append({ "label": label, "value": value, "active": active, "note": note, "icon": icon })
	return value if active else 0



func _times(steps, label: String, factor: float, active: bool = true, note: String = "", icon: String = "") -> float:
	if steps != null:
		steps.append({ "label": label, "factor": factor, "active": active, "note": note, "icon": icon })
	return factor if active else 1.0





func _settle_factors(base: float, factors: Array, steps = null, from: int = 0) -> float:
	var gain:= 0.0
	settled_gain = 0.0
	var cut:= 1.0
	for factor in factors:
		if float(factor) > 1.0:
			gain += float(factor) - 1.0
		elif float(factor) < 1.0:
			cut *= maxf(float(factor), 0.0)
	if steps != null:
		for i in range(from, steps.size()):
			var step: Dictionary = steps[i]
			if step.has("factor") and step.get("active", true) and float(step["factor"]) > 1.0:
				step["gain"] = roundi(base * (float(step["factor"]) - 1.0))
	settled_gain = gain
	return maxf(base * (1.0 + gain) * cut, 0.0)



var settled_gain:= 0.0
var last_mul_gain:= 0.0




func stacked_break(multiplier: float) -> float:
	if multiplier <= 1.0:
		return multiplier
	return (1.0 + last_mul_gain + multiplier - 1.0) / (1.0 + last_mul_gain)



const SPLITTER_GAIN:= 0.5
const SPLITTER_PATH:= "axe"


static func splitter_gain(attacker: Combatant) -> float:
	return SPLITTER_GAIN if attacker is Merc and attacker.path == SPLITTER_PATH else 0.0




const POWDER_GAIN:= 0.5
const POWDER_TIMES:= 1.5

const SHATTER_GAIN:= 1.0


static func powder_gain(card: CardData) -> float:
	return POWDER_GAIN if card != null and card.powder else 0.0





func break_times(attacker: Combatant, multiplier: float, card: CardData = null) -> float:

	var gain:= splitter_gain(attacker) + powder_gain(card) + (SHATTER_GAIN if card != null and card.armor_double else 0.0)
	if gain <= 0.0:
		return stacked_break(multiplier)
	return (1.0 + last_mul_gain + maxf(multiplier - 1.0, 0.0) + gain) / (1.0 + last_mul_gain)



func _perk_label(merc: Merc, key: String) -> Array:
	var ids: Array = merc.all_perks().filter(func(id): return Perks.has_stat(id, key))
	if ids.is_empty():
		return [L.t("battle.calc.perk"), ""]
	return [L.t("battle.calc.perk_named", { "v1": L.t("battle.calc.path_perk") if ids[0] == merc.path_perk() else L.t("battle.calc.perk"), "join": L.t("battle.sep.dot").join(ids.map(func(id): return Perks.perk_name(id))) }),
		"perk_" + ids[0]]



func _perk(steps, merc: Merc, key: String, active: bool = true, note: String = "") -> int:
	var value:= merc.perk_stat(key)
	if value == 0:
		return 0
	var label:= _perk_label(merc, key)
	return _plus(steps, label[0], value, active, note, label[1])



func _trait(steps, merc: Merc, key: String, active: bool = true, note: String = "") -> int:
	var value:= merc.trait_stat(key)
	if value == 0:
		return 0
	var ids: Array = merc.traits.filter(func(id): return Traits.TRAITS[id].has(key))
	return _plus(steps, L.t("battle.calc.trait", { "join": L.t("battle.sep.dot").join(ids.map(func(id): return Traits.trait_name(id))) }), value, active, note, ids[0])



func _gear_label(who: Combatant, key: String = "") -> String:
	var merc:= who as Merc
	var id: String = who.weapon
	if merc != null and key != "" and merc.gear_with(key) != "":
		id = merc.gear_with(key)
	elif merc != null and id == "":
		id = merc.armor_item
	return L.t("battle.calc.gear", { "item_name": Equipment.item_name(id) }) if id != "" else L.t("battle.calc.gear_plain")





func _weapon_damage(attacker: Combatant, target: Combatant, card: CardData, steps = null) -> int:
	var amount: int = attacker.weapon_stat("damage")
	var total:= 0
	if amount > 0:
		total += _kind_damage(attacker, target, card, steps, amount)
	if attacker is Merc:
		total += _gear_extra_damage(attacker, target, card, steps)

		if attacker.gear_stat("lone_damage") > 0:
			total += _plus(steps, _gear_label(attacker, "lone_damage") + L.t("battle.calc.lone_suffix"), attacker.gear_stat("lone_damage"), _crew().size() <= 2, L.t("battle.calc.lone"))
	return total



func _kind_damage(attacker: Combatant, target: Combatant, _card: CardData, steps, amount: int) -> int:
	var label:= _gear_label(attacker)
	var kind: String = Equipment.kind(attacker.weapon)
	var total:= _plus(steps, label, amount)
	if Equipment.KIND_TEXTS.has(kind) and kind != "shield":
		total += _plus(steps, label + L.t("battle.calc.kind_suffix"), Equipment.KIND_BONUS, _kind_met(kind, attacker, target),
			L.t(Equipment.KIND_TEXTS[kind], { "n": Equipment.KIND_BONUS }))
	return total





func _kind_met(kind: String, attacker: Combatant, target: Combatant) -> bool:
	var own: Array = _living_mercs() if attacker is Merc else _living_enemies()
	var bare: bool = _path_bare(target) if target is Enemy else (target != null and target.block <= 0 and target.armor <= 0)
	match kind:
		"sword":
			return target != null and bare
		"axe":
			return target != null and not bare
		"bow":

			return not own.is_empty() and own[-1] == attacker and current_hit <= 0
		"spear":
			return attacker is Merc and target is Enemy and target in moved_enemies
		"dagger":
			return attacker is Merc and behind_on(attacker, target)
		"mace":
			return attacker is Merc and (not fences.is_empty() or trap_count_all() > 0 or _living_enemies().any(func(enemy): return not enemy.barrel.is_empty()))
	return false








func _attack_damage(attacker: Combatant, target: Combatant, base: int, vulnerable: int = -1, extra_strength: int = 0,
		card: CardData = null, steps = null) -> int:

	if card != null and card.copied_move:
		if steps != null:
			steps.append({ "label": L.t("battle.calc.base"), "value": base, "active": true, "note": "", "icon": "", "base": true })
		return base

	if card != null and card.necro_trick != "" and target != null:
		base = _necro_times_470(card, target, base, vulnerable, attacker)

	if card != null and card.kin_trick == "sneaky" and target != null and target.get_status("weak") > 0:
		base *= 2
	var amount:= float(base)
	if steps != null:

		steps.append({ "label": L.t("battle.calc.base"), "value": base, "active": true, "note": "", "icon": "", "base": true })


	if attacker is Merc and necro_mad.has(attacker) and int(necro_mad[attacker].get("bonus", 0)) > 0 and base > 0:
		amount += _plus(steps, L.t("r489.calc.mad"), int(necro_mad[attacker]["bonus"]), true)
	if necro_line_bonus > 0 and attacker is Merc and attacker.undead and not attacker.escort and base > 0:
		amount += _plus(steps, L.t("r487.calc.dead_line"), necro_line_bonus, true)

	if card != null and base > 0 and attacker is Merc and attacker.undead and not attacker.escort and DeadBand.necro_perk(DeadBand.PERK_DEAD_COMMAND, mercs):
		amount += _plus(steps, Perks.perk_name(DeadBand.PERK_DEAD_COMMAND), DeadBand.COMMAND_DAMAGE, true)

	if necro_reap_bonus > 0 and card != null and card.damage > 0 and attacker is Merc and DeadBand.is_necromancer(attacker as Merc):
		amount += _plus(steps, L.t("r4875.calc.reap"), necro_reap_bonus, true)
	amount += _plus(steps, L.t("battle.calc.strength", { "get_status": attacker.get_status("strength") }), attacker.get_status("strength"), true, "", "strength")

	amount += _r502_strength(attacker, steps)

	if card != null and card.strength_times > 1:
		amount += _plus(steps, L.t("battle.calc.strength_times", { "shown_name": card.shown_name(), "strength_times": card.strength_times }), attacker.get_status("strength") * (card.strength_times - 1), true, "", "strength")
	amount += extra_strength
	amount += _weapon_damage(attacker, target, card, steps)

	if attacker is Merc and attacker.weapon_stat("damage") < 0 and base > 0:
		amount = maxf(amount, 1.0)

	if attacker is Merc and card != null and card.damage > 0:
		amount += _plus(steps, L.t("battle.calc.gauge"), next_reach2_bonus, _card_reach(card, attacker) == 2, L.t("battle.calc.reach2_attack"))
		amount += _plus(steps, L.t("battle.calc.size_up"), next_single_bonus, card.hits <= 1, L.t("battle.calc.single_attack"))

		amount += _plus(steps, L.t("battle.calc.fletch"), next_ranged_bonus, _card_reach(card, attacker) >= Reach.RANGED, L.t("battle.calc.ranged_attack"))
		if not next_other_bonus.is_empty():
			amount += _plus(steps, L.t("battle.calc.joint_slash"), next_other_bonus["amount"], next_other_bonus["from"] != attacker, L.t("battle.calc.other_merc_attack"))

	if attacker is Merc and target is Enemy and card != null and card.damage > 0:
		amount += _plus(steps, L.t("battle.calc.lured"), target.lure_mark, target.lure_mark > 0)
	if attacker is Merc:

		var from_traits: int = attacker.trait_stat("damage")
		amount += _trait(steps, attacker, "damage")
		amount += _plus(steps, L.t("battle.calc.trained_arm"), attacker.bonus_damage - from_traits)

		if base > 0:
			amount += _plus(steps, L.t("battle.calc.kin_orc"), Merc.kin_damage(attacker.kin))

		if base > 0 and DragonEgg.despair():
			amount += _plus(steps, L.t("egg.calc.despair"), -DragonEgg.DESPAIR)
	else:
		amount += attacker.bonus_damage

	if attacker is Enemy and attacker.traits.has("pack"):
		var kinds: Array = [attacker.type_id] + attacker.traits.get("pack_with", [])
		for ally in _living_enemies():
			if ally != attacker and ally.type_id in kinds:
				amount += attacker.traits["pack"]
	if vulnerable < 0:
		vulnerable = 1 if target != null and target.get_status("vulnerable") > 0 else 0

	if attacker is Merc:
		amount += _perk(steps, attacker, "damage")
		if card != null:
			amount += _perk(steps, attacker, "heavy_damage", card.cost >= 2, L.t("battle.calc.cost2"))
		amount += _perk(steps, attacker, "first_turn_damage", turn_number <= 1, L.t("battle.calc.first_turn"))
		amount += _perk(steps, attacker, "vulnerable_damage", vulnerable > 0, L.t("battle.calc.vs_vulnerable"))
		amount += _position_damage(attacker, target, steps)

		if card != null:
			var aim_add: int = attacker.get_status("aim") * attacker.perk_stat("aim_percent", 100) / 100
			amount += _plus(steps, L.t("battle.calc.aim", { "get_status": attacker.get_status("aim") }), aim_add, true, "", "aim")

			if card.aim_double and aim_add > 0:
				amount += _plus(steps, L.t("battle.calc.aim_double", { "shown_name": card.shown_name() }), aim_add, true, "", "aim")

			if base > 0:
				amount += _plus(steps, Status.display_name("rally"), attacker.get_status("rally"), true, "", "rally")
				amount += _plus(steps, Status.display_name("breath"), attacker.get_status("breath"), true, "", "breath")

		if card != null and card.cond != "":
			var cond_met:= _cond_met(card, attacker, target)
			var cond_name:= "%s%s" % [card.shown_name(), card.cond_name()]
			if card.cond_damage > 0:
				amount += _plus(steps, cond_name, attacker.card_value(card, card.cond_damage), cond_met, L.t("battle.calc.condition"))
			if card.block_damage_cap > 0:
				var cap: int = attacker.card_value(card, card.block_damage_cap)
				amount += _plus(steps, cond_name + L.t("battle.calc.block_part"), mini(attacker.block, cap), cond_met, L.t("battle.calc.cap", { "cap": cap }), "block")

		if card != null and card.per_attack_used > 0:
			var used_attacks: int = int(attacks_by.get(attacker, 0))
			amount += _plus(steps, L.tn("battle.calc.per_attack", used_attacks, { "shown_name": card.shown_name() }), attacker.card_value(card, card.per_attack_used) * used_attacks, used_attacks > 0)

		if card != null and card.per_status_damage > 0 and target != null:
			var sorts: int = ["weak", "vulnerable", "frail", "poison"].filter(func(id): return target.get_status(id) > 0).size()
			amount += _plus(steps, L.tn("battle.calc.status_kinds", int(sorts), { "shown_name": card.shown_name(), "sorts": sorts }), attacker.card_value(card, card.per_status_damage) * sorts, true)

		if card != null and card.poison_add_percent > 0 and target != null:
			var full: bool = card.cond_poison_add_percent > 0 and _cond_met(card, attacker, target)
			var poison_percent: int = card.cond_poison_add_percent if full else card.poison_add_percent
			var poison_now: int = target.get_status("poison")

			var poison_part: int = poison_now * poison_percent / 100
			if card.poison_add_cap > 0 and attacker is Merc:

				var cap_plus: int = card.behind_cap_plus if card.behind_cap_plus > 0 and target is Enemy and behind_on(attacker, target) else 0
				poison_part = mini(poison_part, attacker.card_value(card, card.poison_add_cap + cap_plus))
			amount += _plus(steps, L.t("battle.calc.gouge", { "shown_name": card.shown_name(), "n": poison_percent }), poison_part, poison_now > 0)

		if card != null and card.per_mark_damage > 0 and target != null:
			var marks: int = target.get_status("vital_mark")
			amount += _plus(steps, L.t("battle.calc.vital_marks", { "shown_name": card.shown_name(), "n": marks }), attacker.card_value(card, card.per_mark_damage) * marks, marks > 0)
		if card != null and card.arrow:
			amount += _plus(steps, L.t("battle.calc.arrow_bonus"), arrow_bonus_now, arrow_bonus_now > 0)

		amount += _remake1_damage(attacker, target, card, steps)

		amount += _remake2_damage(attacker, target, card, steps)

		amount += _remake3_damage(attacker, target, card, steps)

		amount += _remake4_damage(attacker, target, card, steps)

		amount += _remake5_damage(attacker, target, card, steps)

		amount += _path_damage(attacker, target, card, steps)

		amount += _perk(steps, attacker, "low_hp_damage", attacker.hp * 2 <= attacker.max_hp, L.t("battle.calc.self_half"))
		amount += _perk(steps, attacker, "wounded_damage", attacker.hp < attacker.max_hp, L.t("battle.calc.self_hurt"))
		amount += _perk(steps, attacker, "moved_damage", attacker in moved_this_turn, L.t("battle.calc.moved_turn"))

		amount += _perk(steps, attacker, "moved_flinched_damage", target is Enemy and (target in moved_enemies or target.flinched), L.t("battle.calc.vs_moved"))
		amount += _perk(steps, attacker, "multi_first_damage", card != null and card.hits > 1 and current_hit <= 1, L.t("battle.calc.multi_first"))

		if attacker.line() == ROGUE_LINE and Supplies.stat("rogue_multi_first") > 0:
			amount += _plus(steps, L.t("battle.calc.supply", { "supply_name": Supplies.supply_name(Supplies.holder("rogue_multi_first")) }), Supplies.stat("rogue_multi_first"),
				card != null and card.hits > 1 and current_hit <= 1, L.t("battle.calc.multi_first"), Supplies.holder("rogue_multi_first"))

		amount += _perk(steps, attacker, "full_hp_damage", target != null and target.hp >= target.max_hp, L.t("battle.calc.vs_full"))

		amount += _perks_350(attacker, target, card, steps)

		if card != null and base > 0 and target is Enemy and target in moved_enemies:
			amount += _plus(steps, L.t("battle.calc.moved_hit"), MOVED_HIT_BONUS, current_hit <= 0, L.t("battle.calc.first_hit_only"))

		if card == null and skill_card_now != null:
			amount += _trait_number(attacker, skill_card_now, steps)

		if card != null:
			amount += _trait_number(attacker, card, steps)
			amount += _trait(steps, attacker, "ranged_damage", _card_reach(card, attacker) >= Reach.RANGED, L.t("battle.calc.ranged_attack"))

			if attacker.gear_stat("ranged_damage_cut") > 0:
				amount += _plus(steps, _gear_label(attacker) + L.t("battle.calc.drawback"), -attacker.gear_stat("ranged_damage_cut"),
					_card_reach(card, attacker) >= Reach.RANGED, L.t("battle.calc.ranged_attack"))

		if target is Enemy:
			amount += _plus(steps, L.t("battle.calc.background", { "background_name": Backgrounds.background_name(attacker.background) }),
				Backgrounds.damage_against(attacker.background, target), true, "", "bg_" + attacker.background)

		if target is Enemy and Notables.has(attacker.notable):
			amount += _plus(steps, L.t("battle.calc.signature", { "t": L.t(Notables.NOTABLES[attacker.notable]["power"]) }), Notables.damage_against(attacker, target))

		amount += _notable_plus_410(attacker, target, steps)

		if attacker is Merc and NotableScenes.sober(attacker):
			amount += _plus(steps, L.t("n444.calc.sober"), NotableScenes.SOBER_DAMAGE)

		if card != null and Notables.stat(attacker, "ranged_damage") > 0:
			amount += _plus(steps, L.t("battle.calc.signature", { "t": L.t(Notables.NOTABLES[attacker.notable]["power"]) }), Notables.stat(attacker, "ranged_damage"),
				_card_reach(card, attacker) >= Reach.RANGED, L.t("battle.calc.ranged_attack"))
		if card != null and card.rear_bonus > 0:
			var rear: Array = _living_enemies()
			amount += _plus(steps, card.shown_name(), card.rear_bonus, target != null and not rear.is_empty() and rear[-1] == target, L.t("battle.calc.vs_rearmost"))

		if card != null and card.far_bonus > 0 and attacker is Merc:
			amount += _plus(steps, Fittings.label_for(card, ["weighted_head"]), card.far_bonus,
				target != null and _living_enemies().find(target) >= 1, L.t("battle.calc.vs_behind_front"), "weighted_head")

		if card != null and card.fit_damage > 0 and attacker is Merc:
			amount += _plus(steps, Fittings.label_for(card, ["rough_grit", "iron_core"]), card.fit_damage, true, "", card.fitting)
		if card != null and card.not_front_bonus > 0:
			amount += _plus(steps, card.shown_name(), card.not_front_bonus, attacker is Merc and not _living_mercs().is_empty() and _living_mercs()[0] != attacker, L.t("battle.calc.not_front"))
		amount += _trait(steps, attacker, "low_target_damage", target != null and target.hp * 2 <= target.max_hp, L.t("battle.calc.vs_half"))
		amount += _trait(steps, attacker, "full_target_damage", target != null and target.hp >= target.max_hp, L.t("battle.calc.vs_full"))

	if attacker is Merc and Origins.stat(Run.origin, "swarm_damage", 0) > 0:
		amount += _plus(steps, L.t("battle.calc.swarm"), Origins.stat(Run.origin, "swarm_damage", 0) * _living_mercs().size(), true, L.t("battle.calc.per_member"))

	if attacker is Merc and card != null and Supplies.stat("five_first_attack_damage") > 0:
		amount += _plus(steps, L.t("battle.calc.supply", { "supply_name": Supplies.supply_name(Supplies.holder("five_first_attack_damage")) }), Supplies.stat("five_first_attack_damage"),
			attack_cards_this_turn == 0 and _living_mercs().size() >= 5, L.t("battle.calc.five_first_attack"), Supplies.holder("five_first_attack_damage"))

	if attacker is Enemy:
		amount *= Run.enemy_attack_percent() / 100.0
		if attacker.enraged:
			amount *= 1.0 + Run.ENRAGE_PERCENT / 100.0
	if attacker is Enemy:

		amount += base * 0.1 * attacker.frenzy
		if _living_enemies().any(func(ally): return ally.has_crown("commanding")):
			amount *= 1.2

	if attacker is Merc:
		amount += _trait(steps, attacker, "front_damage", not _living_mercs().is_empty() and _living_mercs()[0] == attacker, L.t("battle.calc.while_front"))

	var mul_factors: Array = []
	var mul_from: int = steps.size() if steps != null else 0

	if card != null and attacker is Merc and card.leader_rear_percent > 0:
		var living_now:= _living_enemies()
		mul_factors.append(_times(steps, card.shown_name(), card.leader_rear_percent / 100.0,
			target is Enemy and (target.is_leader or (not living_now.is_empty() and living_now[-1] == target)), L.t("battle.calc.vs_leader_rear")))

	if card != null and attacker is Merc and card.damage > 0 and attacker in double_next:
		mul_factors.append(_times(steps, L.t("battle.calc.shadow_run"), 2.0, true, L.t("battle.calc.next_attack")))
	if card != null and attacker is Merc and card.execute_percent > 0 and target is Enemy:
		mul_factors.append(_times(steps, card.shown_name(), 2.0, _boss_head(target) and target.hp * 100 <= target.max_hp * card.execute_percent and (not card.execute_bare or _path_bare(target)), L.t("battle.calc.boss_finish")))

	if card != null and card.finisher_percent > 0:

		mul_factors.append(_times(steps, card.shown_name() if card.fitting == "" else Fittings.label_for(card, ["fang"]), card.finisher_percent / 100.0,
			target != null and target.hp * 2 <= target.max_hp, L.t("battle.calc.vs_half"), card.fitting))

	if card != null and attacker is Merc and card.fit_power > 0:
		mul_factors.append(_times(steps, Fittings.label_for(card, ["master_mark"]), card.fit_power / 100.0, true, "", "master_mark"))

	if card != null and attacker is Merc and card.power_damage > 0:
		mul_factors.append(_times(steps, Fittings.label_for(card, ["orc_warpaint"]), card.power_damage / 100.0, true, "", "orc_warpaint"))
	if card != null and attacker is Merc and card.first_card_percent > 0:
		mul_factors.append(_times(steps, Fittings.label_for(card, ["lynx_whisker"]), card.first_card_percent / 100.0, cards_played == 0 and not echoing, L.t("battle.calc.first_card"), "lynx_whisker"))
	if card != null and attacker is Merc and card.wide_percent > 0:
		mul_factors.append(_times(steps, Fittings.label_for(card, ["powder_pouch"]), card.wide_percent / 100.0, true, L.t("battle.calc.all_attack"), "powder_pouch"))

	if attacker is Merc:
		var opening: int = Supplies.stat("first_turn_damage_percent")
		if opening > 0:
			mul_factors.append(_times(steps, L.t("battle.calc.supply", { "supply_name": Supplies.supply_name(Supplies.holder("first_turn_damage_percent")) }), 1.0 + opening / 100.0,
				turn_number <= 1, L.t("battle.calc.first_turn"), Supplies.holder("first_turn_damage_percent")))
		if Supplies.stat("damage_percent") > 0:
			var roll_percent: int = Supplies.death_roll_percent(fallen.size())

			var roll_note:= L.t("battle.calc.death_roll", { "percent_words": Supplies.percent_words(roll_percent), "fallen_total": Supplies.fallen_total(fallen.size()), "v3": L.t("battle.calc.capped") if roll_percent >= Supplies.DAMAGE_CAP else "" }) if Supplies.holder("damage_percent") == "death_roll" else ""
			mul_factors.append(_times(steps, L.t("battle.calc.supply", { "supply_name": Supplies.supply_name(Supplies.holder("damage_percent")) }), 1.0 + roll_percent / 100.0, true, roll_note,
				Supplies.holder("damage_percent")))
	if attacker is Merc:


		if attacker.line() == "槍":
			mul_factors.append(_supply_times(steps, "spear_damage_percent", true, ""))
		if card != null:
			mul_factors.append(_supply_times(steps, "reach2_damage_percent", _card_reach(card, attacker) == 2, L.t("battle.calc.reach2_card")))
		mul_factors.append(_supply_times(steps, "armored_damage_percent", target != null and target.armor > 0, L.t("battle.calc.vs_armor_left")))
		mul_factors.append(_supply_times(steps, "elite_damage_percent", target is Enemy and target.is_elite(), L.t("battle.calc.vs_elite")))
		var empty_slots: int = maxi(Run.max_party() - party.size(), 0)
		mul_factors.append(_supply_times(steps, "empty_slot_damage_percent", empty_slots > 0, L.tn("battle.calc.empty_slots", int(empty_slots), { "empty_slots": empty_slots }) if empty_slots > 0 else L.t("battle.calc.under_cap"), maxi(empty_slots, 1)))

		mul_factors.append(_supply_times(steps, "solo_percent", _crew().size() == 1, L.t("battle.calc.solo")))

		if Notables.stat(attacker, "solo_damage_percent") > 0:
			mul_factors.append(_times(steps, L.t("battle.calc.unbeaten", { "display_name": MercTypes.shown_name(attacker.display_name) }), Notables.stat(attacker, "solo_damage_percent") / 100.0, _living_enemies().size() == 1, L.t("battle.calc.one_enemy"), "notable"))

		if attacker.crown == "frenzied":
			mul_factors.append(_times(steps, _crown_label(attacker), 1.0 + CROWN_FRENZY_STEP * maxi(turn_number - 1, 0), turn_number > 1, L.t("battle.calc.crown_frenzy", { "n": maxi(turn_number - 1, 0) }), "crown_frenzied"))
		var commander:= _commanding_ally(attacker)
		if commander != null:
			mul_factors.append(_times(steps, _crown_label(commander), CROWN_COMMAND_FACTOR, true, L.t("battle.calc.crown_command", { "name": MercTypes.shown_name(commander.display_name) }), "crown_commanding"))

		if card != null:
			var single: bool = card.hits <= 1
			mul_factors.append(_supply_times(steps, "single_damage_percent", single, L.t("battle.calc.single_attack")))
			mul_factors.append(_supply_times(steps, "first_single_percent", single and attacker not in attacked_this_turn, L.t("battle.calc.first_single")))
			if Supplies.stat("first_attack_card_percent") > 0:
				var oath:= L.t("battle.calc.supply", { "supply_name": Supplies.supply_name(Supplies.holder("first_attack_card_percent")) })
				if attack_cards_this_turn == 0:
					mul_factors.append(_times(steps, oath, 1.0 + Supplies.stat("first_attack_card_percent") / 100.0, true, L.t("battle.calc.first_attack_card"),
						Supplies.holder("first_attack_card_percent")))
				else:
					mul_factors.append(_times(steps, oath, 0.9, true, L.t("battle.calc.second_on"), Supplies.holder("first_attack_card_percent")))
			if card.windup_percent > 0:
				mul_factors.append(_times(steps, card.shown_name(), card.windup_percent / 100.0, target is Enemy and target.winding(), L.t("battle.calc.vs_windup")))

			if card.cond_percent > 0:

				var full_met:= _cond_met(card, attacker, target)
				if card.has_partial() and not full_met:
					mul_factors.append(_times(steps, "%s%s" % [card.shown_name(), CardData.cond_part(card.cond, 0)], card.cond_partial_percent / 100.0,
						_cond_partial_met(card, attacker, target), L.t("battle.calc.partial")))
				mul_factors.append(_times(steps, "%s%s" % [card.shown_name(), card.cond_name()], card.cond_percent / 100.0,
					full_met, L.t("battle.calc.condition")))

			if card.dragon_percent > 0:

				mul_factors.append(_times(steps, card.shown_name(), card.dragon_percent / 100.0, target is Enemy and (target.type_id in Notables.DRAGONS or target.is_leader), L.t("n410.calc.vs_dragon_leader")))
			if card.fresh_percent > 0:
				mul_factors.append(_times(steps, card.shown_name(), card.fresh_percent / 100.0, attacker not in attacked_this_turn, L.t("battle.calc.fresh")))
			if attacker.get_status("steady") > 0:
				mul_factors.append(_times(steps, L.t("battle.calc.hold_breath"), 1.5, single, L.t("battle.calc.single_attack"), "steady"))

		if Notables.stat(attacker, "damage_percent", 100) != 100:
			mul_factors.append(_times(steps, L.t("battle.calc.signature", { "t": L.t(Notables.NOTABLES[attacker.notable]["power"]) }), Notables.stat(attacker, "damage_percent", 100) / 100.0))

		if Notables.stat(attacker, "first_attack_percent") > 0:
			var opening: bool = attacker not in battle_attackers
			mul_factors.append(_times(steps, L.t("battle.calc.signature", { "t": L.t(Notables.NOTABLES[attacker.notable]["power"]) }),
				(Notables.stat(attacker, "first_attack_percent") if opening else Notables.stat(attacker, "later_attack_percent", 100)) / 100.0, true,
				L.t("battle.calc.first_attack_battle") if opening else L.t("battle.calc.from_2nd")))

		mul_factors.append_array(_notable_times_410(attacker, target, card, steps))

		if card != null and card.risen_percent > 0:
			mul_factors.append(_times(steps, card.shown_name(), card.risen_percent / 100.0, target is Enemy and (target.risen or target.once_fallen or target.faction == "undead"), L.t("n410.calc.vs_risen_undead")))

		if attacker.line() == ROGUE_LINE and attacker.gear_stat("behind_percent") > 0:
			mul_factors.append(_times(steps, _gear_label(attacker), 1.0 + attacker.gear_stat("behind_percent") / 100.0, behind_on(attacker, target), L.t("battle.calc.behind")))

		if attacker is Merc and attacker.gear_stat("charge_double") > 0:
			mul_factors.append(_times(steps, _gear_label(attacker, "charge_double"), 2.0, attacker in charged_mercs, L.t("battle.calc.charged")))

		if attacker.gear_stat("front_half") > 0:
			mul_factors.append(_times(steps, _gear_label(attacker) + L.t("battle.calc.drawback"), 0.5, not _living_mercs().is_empty() and _living_mercs()[0] == attacker, L.t("battle.calc.while_front")))
		if attacker.line() == ENGINEER_LINE and Supplies.stat("fenced_engineer_cut") > 0:
			mul_factors.append(_times(steps, L.t("battle.calc.supply_drawback", { "supply_name": Supplies.supply_name(Supplies.holder("fenced_engineer_cut")) }), 1.0 - Supplies.stat("fenced_engineer_cut") / 100.0,
				not fences.is_empty(), L.t("battle.calc.while_fenced"), Supplies.holder("fenced_engineer_cut")))

		mul_factors.append(_remake1_frenzy(attacker, steps))

		mul_factors.append(_remake2_times(attacker, target, card, steps))

		mul_factors.append(_remake3_times(attacker, target, card, steps))

		mul_factors.append(_path_times(attacker, card, steps))

		mul_factors.append(_path_times_396(attacker, target, card, steps))

		mul_factors.append(_path_times_336(attacker, target, steps))

		mul_factors.append(_path_times_343(attacker, target, card, steps))

		mul_factors.append(damage_factor)

	if card != null and attacker.get_status("focus") > 0:
		mul_factors.append(_times(steps, L.t("battle.calc.killing_stance"), 2.0, true, "", "focus"))
	if attacker.get_status("weak") > 0:
		mul_factors.append(_times(steps, L.t("battle.calc.weak"), WEAK_FACTOR, true, "", "weak"))
	if vulnerable > 0:
		mul_factors.append(_times(steps, L.t("battle.calc.target_vulnerable"), 1.5, true, "", "vulnerable"))

	if attacker is Enemy and target is Merc and target.gear_stat("hurt_percent") > 0:
		mul_factors.append(1.0 + target.gear_stat("hurt_percent") / 100.0)
	amount = _settle_factors(amount, mul_factors, steps, mul_from)
	last_mul_gain = settled_gain

	amount = _kin_damage_491(attacker, target, card, base, amount, steps)

	if attacker is Enemy and target is Merc and Notables.stat(target, "solo_hurt_cut") > 0 and _living_enemies().size() == 1:
		amount *= 1.0 - Notables.stat(target, "solo_hurt_cut") / 100.0

	if attacker is Enemy and target is Merc:
		amount *= notable_hurt_410(target)

	if attacker is Enemy and target is Merc:
		var reach_cut: int = Equipment.reach_cut(target.armor_item, _strike_is_ranged(attacker))
		if reach_cut > 0:
			amount *= 1.0 - reach_cut / 100.0

		if _strike_is_ranged(attacker) and target.gear_stat("ranged_flat") > 0:
			amount = maxf(amount - target.gear_stat("ranged_flat"), 0.0)

		shared_out = 0
		if share_guardian != null and share_guardian != target:
			shared_out = int(amount * share_guardian.gear_stat("guard_share") / 100.0)
			amount -= shared_out

	if attacker is Enemy and target is Merc and _living_mercs().find(target) == 0:
		amount -= target.perk_stat("front_guard")

	if attacker is Enemy and target is Merc and _necro_castle_on(target):
		amount += _plus(steps, L.t("r487.calc.castle"), -DeadBand.GIANT_CASTLE_CUT, true)

	if attacker is Enemy and target is Merc and target.get_status("brace") > 0:
		amount *= 0.5

	amount = _hurt_416_418(attacker, target, amount, steps)

	if attacker is Enemy and target is Merc and target in path_halved:
		amount = _times(steps, L.t("pr.calc.challenge"), 0.5, true) * amount


	if attacker is Enemy and target is Merc and not fences.is_empty() and not _lasting_with("lasting_fort_cut").is_empty():
		amount = int(amount) + _path_fort_cut(steps)
	if attacker is Enemy and target is Merc and _path_parry_of(target) > 0:
		amount = int(amount) + _plus(steps, L.t("pr.calc.parry"), -_path_parry_of(target), true, "", "parrying")

	if attacker is Enemy and attacker.get_status("dull") > 0:
		amount = int(amount) + _plus(steps, L.t("battle.calc.dull", { "n": attacker.get_status("dull") }), -attacker.get_status("dull"), true, "", "dull")

	if card != null and card.necro_trick == "drain" and amount > base:
		amount = base + floorf((amount - base) / 2.0)

	last_sturdy_cut = 0
	if target != null and not skip_sturdy:
		var hard:= _sturdy_of(target)
		if hard > 0:
			var before_cut:= int(amount)

			amount = int(amount) + _plus(steps, L.t("battle.calc.target_sturdy", { "hard": hard }), -hard, not (attacker is Merc and (_ignores_sturdy(card) or skill_ignores_sturdy or attacker.gear_stat("ignore_sturdy") > 0 or remake_sees(attacker, card))) and not (attacker is Enemy and foe_ignores_sturdy),
				L.t("battle.calc.sturdy_ignored"), "sturdy")

			last_sturdy_cut = maxi(before_cut - maxi(int(amount), 0), 0)


	if attacker is Enemy and target is Merc and not skip_sturdy and Supplies.stat("hurt_cut_percent") > 0:
		amount = floorf(maxf(int(amount), 0) * _times(steps, L.t("battle.calc.supply", { "supply_name": Supplies.supply_name(Supplies.holder("hurt_cut_percent")) }),
			1.0 - Supplies.stat("hurt_cut_percent") / 100.0, true, "", Supplies.holder("hurt_cut_percent")))

	if attacker is Merc and target is Enemy and _trick_halves(target):
		var half:= _times(steps, L.t("battle.calc.trick", { "trick_name": BossTricks.trick_name(target.trick) }), BossTricks.HALF, true, _trick_half_note(target), BossTricks.ICONS.get(target.trick, ""))
		amount = ceili(maxi(int(amount), 0) * half)
	return maxi(int(amount), 0)




func _trait_number(user: Merc, card: CardData, steps = null) -> int:
	if user.traits.is_empty():
		return 0
	var state:= _play_state(user, card)
	var living:= _living_mercs()
	var total:= 0
	total += _trait(steps, user, "first_turn_number", turn_number <= 1, L.t("battle.calc.first_turn"))
	total += _trait(steps, user, "heavy_number", card.cost >= 2, L.t("battle.calc.cost2"))
	total += _trait(steps, user, "opening_number", state["first"], L.t("battle.calc.first_card"))
	total += _trait(steps, user, "closing_number", state["last"], L.t("battle.calc.last_energy"))
	total += _trait(steps, user, "low_hp_number", user.hp * 2 <= user.max_hp, L.t("battle.calc.self_half"))
	total += _trait(steps, user, "full_hp_number", user.hp >= user.max_hp, L.t("battle.calc.self_full"))
	total += _trait(steps, user, "combo_number", state["previous"] != null and state["previous"] != user, L.t("battle.calc.combo_prev"))

	total += _trait(steps, user, "alone_number", living.size() <= 1, L.t("battle.calc.alone"))
	total += _trait(steps, user, "late_number", turn_number >= Traits.LATE_TURN, L.t("battle.calc.late_turn", { "LATE_TURN": Traits.LATE_TURN }))
	total += _trait(steps, user, "front_number", not living.is_empty() and living[0] == user, L.t("battle.calc.while_front"))
	return total




func _play_state(user: Merc, card: CardData) -> Dictionary:
	if not playing.is_empty():
		return playing
	return {
		"first": cards_played == 0, "previous": last_card_user,
		"last": energy + card.energy_gain - _cost_for(card, user) == 0,
	}






func _lasts_into_enemy_turn(merc: Merc, id: String) -> bool:
	var left:= merc.get_status(id)
	if input_locked or not Status.INFO[id]["decays"]:
		return left > 0
	return left > 1




func _repair_target(enemy: Enemy) -> Enemy:
	var worst: Enemy = null
	for ally in _living_enemies():
		if ally != enemy and ally.armor < ally.base_armor and (worst == null or ally.base_armor - ally.armor > worst.base_armor - worst.armor):
			worst = ally
	return worst



func _action_of(enemy: Enemy) -> Dictionary:

	if _fresh_waiting(enemy):
		return { "watching": true }
	var picked:= _action_pick(enemy)

	if (picked.has("damage") or picked.has("damage_all")) and _must_breathe(enemy):
		return { "breath": true }
	return picked




static var breath_enabled:= true

static var fresh_wait_enabled:= true



func _note_arrival(enemy: Enemy) -> void:
	enemy.arrived_turn = turn_number + (1 if enemy_phase else 0)



func _fresh_waiting(enemy: Enemy) -> bool:
	return fresh_wait_enabled and enemy.arrived_turn >= 0 and turn_number <= enemy.arrived_turn



func _must_breathe(enemy: Enemy) -> bool:
	if not breath_enabled or not enemy.is_leader or contract.has("endless"):
		return false
	var kind:= String(contract.get("boss", ""))
	if kind != "final" and not kind.begins_with("gate"):
		return false
	return (turn_number - 1) in enemy.attack_turns and (turn_number - 2) in enemy.attack_turns




func _breath_ready() -> void:
	for enemy in _living_enemies():
		if not _must_breathe(enemy) or enemy.pattern.is_empty():
			continue
		for step in enemy.pattern.size():
			var action: Dictionary = enemy.current_action()
			if not (action.has("damage") or action.has("damage_all")):
				break
			enemy.turn_index += 1
		var now: Dictionary = enemy.current_action()
		if now.has("damage") or now.has("damage_all"):
			enemy.turn_index -= enemy.pattern.size()



func _action_pick(enemy: Enemy) -> Dictionary:
	var action:= enemy.current_action()

	if not enemy.mimic_action.is_empty():
		return enemy.mimic_action

	if master_now(enemy):
		var tech:= _master_action(enemy)
		return bound_action(tech) if _bound_now(enemy) and tech.has("damage") else tech

	if action.has("call_type") and (enemy.called_once or _enemy_slots_used() >= SUMMON_LIMIT):
		action = { "block": REVIVE_FALLBACK_BLOCK, "label": L.t("battle.word.guard_self") }
	if action.has("repair"):
		action = action.duplicate()
		if _repair_target(enemy) != null:
			action.erase("damage")

			action["repair"] = _repair_amount(_repair_target(enemy), action["repair"])
		else:
			action.erase("repair")

	if not enemy.crowns.is_empty() and action.has("damage"):
		action = action.duplicate()
		if enemy.has_crown("sundering"):
			action["armor_break"] = true
		if enemy.has_crown("cunning"):
			action["target_back"] = true
		if enemy.has_crown("flurry") and action.get("hits", 1) <= 1:
			action["damage"] = maxi(roundi(action["damage"] * 0.6), 1)
			action["hits"] = 2
		if enemy.has_crown("sweeping"):
			action["damage"] = maxi(roundi(action["damage"] * 0.7), 1)
			action["sweep"] = true

	if enemy.counter != "":
		action = _counter_action(enemy, action)

	if _purges(enemy) and not action.get("windup", false):
		action = { "purge": true }

	if _bound_now(enemy) and (action.has("damage") or action.has("damage_all")):
		action = bound_action(action)
	return action



const BIND_DROPS:= ["damage", "damage_all", "hits", "sweep", "knockback", "steal", "daze", "crown_daze", "player_statuses", "armor_break", "shield_break", "armor_shave", "phase", "target_back", "target_all_front", "front_n", "back_n", "scatter", "all_hits", "push_front"]
static func bound_action(action: Dictionary) -> Dictionary:
	var left:= action.duplicate()
	for key in BIND_DROPS:
		left.erase(key)
	left.erase("label")
	var meaningful:= left.keys().filter(func(key): return key not in ["windup", "label", "reach"])
	if meaningful.is_empty() and not left.get("windup", false):
		left["bound"] = true
	return left



func _purges(enemy: Enemy) -> bool:
	var at: int = int(enemy.traits.get("purge_at", 0))
	if at <= 0:
		return false
	return enemy.purge_now == 1 if enemy.purge_now >= 0 else enemy.get_status("poison") >= at



func _repair_amount(target: Enemy, percent: int) -> int:
	return maxi(roundi(target.base_armor * percent / 100.0), 1)




func _check_bare_armor() -> void:
	for enemy in enemies:

		if enemy.hp <= 0 and not enemy.fled and enemy.has_crown("unyielding") and not enemy.endured:
			enemy.endured = true
			enemy.hp = 1
		if enemy.is_dead() or enemy.base_armor <= 0 or enemy.armor > 0:
			continue
		if enemy.traits.get("hollow", false):
			enemy.hp = 0
			enemy.will_rise = false
		elif enemy.traits.has("bare_rage") and not enemy.bared:
			enemy.bared = true
			enemy.add_status("strength", enemy.traits["bare_rage"])








func _incoming_damage() -> Dictionary:
	var incoming:= {}
	forecast_blocked = {}
	forecast_absorbed = {}
	forecast_grit = {}
	forecast_fenced = {}
	forecast_daze = {}
	forecast_by_enemy = {}
	forecast_moved = {}
	forecast_aim = {}
	forecast_guess = {}

	var sim_fences: Array = fences.map(func(fence): return { "hp": fence["hp"], "max_hp": fence["max_hp"], "sturdy": fence["sturdy"], "rebuild": fence["rebuild"] })

	if corpse_up():
		sim_fences.push_front({ "hp": corpse["hp"], "max_hp": corpse["max_hp"], "sturdy": 0, "rebuild": 0, "block": int(corpse.get("block", 0)), "corpse": true })
	var living: Array[Merc] = _living_mercs()

	var sim:= {}
	for merc in living:

		var retreat: int = int(Equipment.ITEMS[merc.armor_item].get("shatter_retreat", 0)) if merc.armor_item != "" and Equipment.ITEMS.has(merc.armor_item) \
		and full_armor.get(merc, 0) > 0 and merc.armor > 0 and merc not in shattered else 0
		sim[merc] = { "block": merc.block, "armor": merc.armor, "hp": merc.hp,
			"dodge": merc.get_status("dodge") + _r502_sim_parry(merc), "gear_on": int(gear_armor_on.get(merc, 0)), "retreat": retreat,
			"scrap": Supplies.part(merc.max_hp, Supplies.stat("bare_block_percent")) if full_armor.get(merc, 0) > 0 and merc.armor > 0 and merc not in scrapped else 0,
			"vulnerable": 1 if _lasts_into_enemy_turn(merc, "vulnerable") else 0,
			"grit": _grit_ready(merc), "gritted": false,
			"shatter": merc.gear_stat("shatter_block_all") if full_armor.get(merc, 0) > 0 and merc.armor > 0 and merc not in shattered else 0 }

		if _break_line_coming():
			sim[merc]["block"] = 0
			sim[merc]["armor"] = 0
			sim[merc]["scrap"] = 0
			sim[merc]["shatter"] = 0
	var extra_strength:= 0

	path_sim_parry = {}
	for merc in living:
		path_sim_parry[merc] = merc.get_status("parrying")
	path_sim_on = true

	sim_negate_left = Supplies.stat("front_negate") > 0 and not front_negate_used

	var real_mercs: Array[Merc] = mercs
	mercs = mercs.duplicate()
	var moved_any:= false
	for enemy in enemies:

		if enemy.is_dead() or enemy.get_status("poison") >= enemy.hp:
			continue

		living = _sim_line(sim)
		if living.is_empty():
			break
		var action:= _action_of(enemy)

		foe_ignores_sturdy = action.get("ignore_sturdy", false)
		if action.get("smash_fences", false):
			sim_fences.clear()

		if action.get("flee", false) or _will_flee(enemy):
			continue

		if enemy.flinched or enemy.pinned:
			continue

		var aimed: Merc = _aimed_target(enemy, living)
		if aimed == null or aimed not in living:
			aimed = _cover_for(living[mini(enemy.target_position, living.size() - 1)], living)
		var target: Merc = aimed
		var sniped: Merc = _snipe_target(enemy) if action.get("snipe", false) else null
		if sniped != null and sniped in living:
			target = sniped
		elif enemy.called_by != null and enemy.called_by in living:

			target = enemy.called_by
		elif decoy != null and decoy in living:

			target = decoy
		else:

			target = _path_proxy(_taunt_cover(aimed, living), living)
		var spread:= EnemyTypes.spread_kind(action)

		var to_fence: bool = not sim_fences.is_empty() and action.has("damage") and not action.get("target_back", false) and spread == "" and aimed == living[0]

		var corpse_only:= false
		if not to_fence and corpse_shield and action.has("damage") and spread == "" and sim_fences.any(func(layer): return layer.get("corpse", false)):
			to_fence = true
			corpse_only = true

		if moved_any and action.has("damage") and spread == "":
			forecast_aim[enemy] = [target, to_fence]



		var hits: Array = []
		if action.has("damage") and spread == "":

			var sweep_pair: Array = living.slice(0, 2) if action.get("sweep", false) else []
			for i in action.get("hits", 1):
				hits.append([target, action["damage"], true, true, ""])

			if action.get("knockback", false):
				hits.append(["knockback"])
			for other in sweep_pair:
				if other == target:
					continue
				for i in action.get("hits", 1):
					hits.append([other, action["damage"], true, false, "sweep_first" if i == 0 else "sweep_more"])

		if action.has("damage") and spread != "":
			var spread_to: Array = EnemyTypes.spread_group(action, living)
			for merc in spread_to:
				for i in action.get("hits", 1):
					hits.append([merc, action["damage"], true, false, ""])
			if spread_to.is_empty():
				for i in action.get("hits", 1):
					hits.append([living[i % living.size()], action["damage"], true, false, ""])
				for merc in living:
					forecast_guess[merc] = true
		if action.has("damage_all"):

			for rep in maxi(int(action.get("all_hits", 1)), 1):
				for merc in living:
					if not _necro_veiled(merc):
						hits.append([merc, action["damage_all"], false, false, ""])

		if action.get("push_front", false):
			hits.append(["push_front"])

		var main_landed:= 0
		var main_fenced:= 0
		var sweep_dodged: Array = []
		for hit in hits:
			if hit[0] is String:
				if hit[0] == "knockback" and main_landed > main_fenced and _sim_knock_back(target, sim):
					moved_any = true
				elif hit[0] == "push_front" and _sim_push_front(sim):
					moved_any = true
				living = _sim_reline(living)
				continue
			var state: Dictionary = sim[hit[0]]
			if state["hp"] <= 0:
				continue

			if hit[4] == "sweep_more" and hit[0] in sweep_dodged:
				continue
			if hit[4] == "sweep_first" and _sim_dodge(hit[0], state, sim):
				sweep_dodged.append(hit[0])
				incoming[hit[0]] = incoming.get(hit[0], 0)
				continue

			wave_attack = not hit[2]
			share_guardian = _guardian_of(hit[0], living) if hit[2] and not (to_fence and hit[3] and not sim_fences.is_empty()) else null
			var amount:= _attack_damage(enemy, hit[0], _master_base(action, hit[0], hit[1]) if hit[2] else hit[1], state["vulnerable"], extra_strength)

			if int(path_sim_parry.get(hit[0], 0)) > 0 and not _path_parry_kept(hit[0]):
				path_sim_parry[hit[0]] = 0
			wave_attack = false
			var passed:= shared_out
			var guardian:= share_guardian
			share_guardian = null
			shared_out = 0

			var unbroken: bool = hit[0].gear_stat("no_break") > 0

			if to_fence and hit[2] and hit[3] and not sim_fences.is_empty():
				var fence_mult: float = 2.0 if action.get("shield_break", false) or action.get("armor_break", false) or action.get("fence_break", false) else 1.0
				var fenced_now:= _sim_fence_hit(sim_fences, amount, fence_mult) if not corpse_only else _sim_corpse_hit(sim_fences, amount, fence_mult)
				forecast_fenced[hit[0]] = forecast_fenced.get(hit[0], 0) + fenced_now
				_note_enemy_hit(enemy, hit[0], 0, 0, 0, fenced_now)
				amount -= fenced_now
				main_landed += 1
				if amount <= 0:
					main_fenced += 1
					incoming[hit[0]] = incoming.get(hit[0], 0)
					continue

			elif hit[4] == "" and _sim_dodge(hit[0], state, sim):
				incoming[hit[0]] = incoming.get(hit[0], 0)
				continue
			elif hit[2] and hit[3]:
				main_landed += 1

			if guardian != null and passed > 0 and sim.has(guardian) and sim[guardian]["hp"] > 0:
				var g_state: Dictionary = sim[guardian]
				var g_held: Array = Combatant.soak(g_state["block"], passed)
				g_state["block"] -= g_held[1]
				var g_soaked: Array = Combatant.soak(g_state["armor"], passed - g_held[0])
				g_state["armor"] -= g_soaked[1]
				if passed - g_held[0] - g_soaked[0] > 0:
					g_state["at_one"] = g_state["hp"] == 1
				g_state["hp"] -= passed - g_held[0] - g_soaked[0]
				incoming[guardian] = incoming.get(guardian, 0) + passed - g_held[0] - g_soaked[0]

				forecast_blocked[guardian] = forecast_blocked.get(guardian, 0) + g_held[1]
				forecast_absorbed[guardian] = forecast_absorbed.get(guardian, 0) + g_soaked[1]
				_note_enemy_hit(enemy, guardian, g_held[1], g_soaked[1], passed - g_held[0] - g_soaked[0])


			var strike: bool = hit[2]
			var blocked:= 0
			var block_lost:= 0

			var master_pierce: bool = strike and action.get("pierce", false)
			if not (strike and hit[3] and action.get("phase", false)) and not master_pierce:

				var held: Array = Combatant.soak(state["block"], amount, EnemyTypes.BREAK_MULTIPLIER if action.get("shield_break", false) and not unbroken else 1.0)
				blocked = held[0]
				block_lost = held[1]
				state["block"] -= held[1]
			var soaked: Array = Combatant.soak(0 if master_pierce else state["armor"], amount - blocked, EnemyTypes.ARMOR_BREAK_MULTIPLIER if strike and action.get("armor_break", false) and not unbroken else 1.0)
			var absorbed: int = soaked[0]
			state["armor"] -= soaked[1]

			if Origins.stat(Run.origin, "shoulder") > 0:
				var shoulder_line: Array = living.filter(func(one: Merc) -> bool: return sim.has(one) and int(sim[one]["hp"]) > 0)
				absorbed += mini(_shoulder_cut(hit[0], shoulder_line), maxi(amount - blocked - absorbed, 0))

			if amount - blocked - absorbed > 0:
				state["at_one"] = state["hp"] == 1
			state["hp"] -= amount - blocked - absorbed

			var shaved:= 0
			if strike and action.get("armor_shave", false) and state["hp"] > 0:
				shaved = mini(EnemyTypes.shave_amount(action), maxi(state["armor"], 0))
				state["armor"] -= shaved
			incoming[hit[0]] = incoming.get(hit[0], 0) + amount - blocked - absorbed

			if strike and hit[3] and action.get("daze", false) and state["hp"] > 0 and _can_daze(hit[0]):
				forecast_daze[hit[0]] = true

			forecast_blocked[hit[0]] = forecast_blocked.get(hit[0], 0) + block_lost
			forecast_absorbed[hit[0]] = forecast_absorbed.get(hit[0], 0) + soaked[1] + shaved
			_note_enemy_hit(enemy, hit[0], block_lost, soaked[1] + shaved, amount - blocked - absorbed)

		for merc in living.duplicate():
			if sim[merc]["retreat"] > 0 and sim[merc]["armor"] <= 0 and sim[merc]["hp"] > 0:
				var line: Array = living.filter(func(one: Merc) -> bool: return sim[one]["hp"] > 0)
				var at: int = line.find(merc)
				if at >= 0 and at + 1 < line.size():
					_sim_swap(merc, line[at + 1])
					forecast_moved[merc] = true
					moved_any = true
					living = _sim_reline(living)
				sim[merc]["dodge"] += sim[merc]["retreat"]
				sim[merc]["retreat"] = 0

		for merc in living:
			if sim[merc]["hp"] <= 0 and sim[merc]["grit"] and not sim[merc].get("at_one", false):
				sim[merc]["hp"] = 1
				sim[merc]["grit"] = false
				sim[merc]["gritted"] = true

		for merc in living:
			if sim[merc]["scrap"] > 0 and sim[merc]["armor"] <= 0 and sim[merc]["hp"] > 0:
				sim[merc]["block"] += sim[merc]["scrap"]
				sim[merc]["scrap"] = 0

			if sim[merc]["shatter"] > 0 and sim[merc]["armor"] <= 0 and sim[merc]["hp"] > 0:
				for ally in living:
					if sim[ally]["hp"] > 0:
						sim[ally]["block"] += sim[merc]["shatter"]
				sim[merc]["shatter"] = 0

		if action.get("player_statuses", {}).has("vulnerable") and not target.is_immune("vulnerable"):
			sim[target]["vulnerable"] = 1
		if action.get("all_statuses", {}).has("vulnerable"):
			for merc in living:
				if not merc.is_immune("vulnerable"):
					sim[merc]["vulnerable"] = 1
		extra_strength += action.get("allies_statuses", {}).get("strength", 0)

		_sim_line(sim)
		_sim_gear_armor(sim)
	for merc in sim:
		if sim[merc]["gritted"] and sim[merc]["hp"] > 0:
			forecast_grit[merc] = sim[merc]["hp"]
	mercs = real_mercs
	path_sim_on = false
	foe_ignores_sturdy = false
	return incoming





var forecast_moved:= {}

var forecast_aim:= {}

var forecast_guess:= {}

var sim_negate_left:= false



func _sim_line(sim: Dictionary) -> Array[Merc]:
	var line: Array[Merc] = []
	var rest: Array[Merc] = []
	for merc in mercs:
		if sim.has(merc) and int(sim[merc]["hp"]) > 0:
			line.append(merc)
		else:
			rest.append(merc)
	var order: Array[Merc] = line.duplicate()
	order.append_array(rest)
	mercs = order
	return line



func _sim_reline(living: Array[Merc]) -> Array[Merc]:
	var line: Array[Merc] = []
	for merc in mercs:
		if merc in living:
			line.append(merc)
	return line



func _sim_dodge(merc: Merc, state: Dictionary, sim: Dictionary) -> bool:
	if state["dodge"] > 0:
		state["dodge"] -= 1
		return true
	if sim_negate_left:
		for one in mercs:
			if sim.has(one) and sim[one]["hp"] > 0:
				if one == merc:
					sim_negate_left = false
					return true
				break
	return false




func _sim_knock_back(target: Merc, sim: Dictionary) -> bool:
	if target == null or not sim.has(target) or sim[target]["hp"] <= 0:
		return false
	var line: Array = mercs.filter(func(one: Merc) -> bool: return sim.has(one) and sim[one]["hp"] > 0)
	if (Supplies.stat("front_no_knockback") > 0 and line.find(target) == 0) or target.crown == "giant":
		return false
	if line.size() < 2 or line[-1] == target:
		return false
	mercs.erase(target)
	mercs.insert(line.size() - 1, target)
	forecast_moved[target] = true
	_sim_gear_armor(sim)
	return true



func _sim_push_front(sim: Dictionary) -> bool:
	var line: Array = mercs.filter(func(one: Merc) -> bool: return sim.has(one) and sim[one]["hp"] > 0)
	if line.size() < 2:
		return false
	var front: Merc = line[0]
	if Supplies.stat("front_no_knockback") > 0 or front.crown == "giant":
		return false
	_sim_swap(front, line[1])
	forecast_moved[front] = true
	_sim_gear_armor(sim)
	return true



func _sim_swap(one: Merc, other: Merc) -> void:
	var a: int = mercs.find(one)
	var b: int = mercs.find(other)
	if a < 0 or b < 0:
		return
	mercs[a] = other
	mercs[b] = one



func _sim_gear_armor(sim: Dictionary) -> void:
	var line: Array = mercs.filter(func(one: Merc) -> bool: return sim.has(one) and sim[one]["hp"] > 0)
	for merc: Merc in line:
		if merc.armor_item == "":
			continue
		var state: Dictionary = sim[merc]
		var want:= 0
		if line[0] == merc:
			want += merc.gear_stat("front_armor")
		if int(state["hp"]) * 2 <= merc.max_hp:
			want += merc.gear_stat("wounded_armor")
		if line.size() >= 4:
			want += merc.gear_stat("four_armor")
		var have: int = int(state["gear_on"])
		if want == have:
			continue
		if want > have:
			state["armor"] += want - have
		else:
			state["armor"] = mini(int(state["armor"]), int(full_armor.get(merc, 0)) + mini(int(armor_gained.get(merc, 0)), int(armor_missing.get(merc, 0))) + want)
		state["gear_on"] = want



var forecast_by_enemy:= {}


func _note_enemy_hit(enemy: Enemy, merc: Merc, block: int, armor: int, hp: int, fence: int = 0) -> void:
	if not forecast_by_enemy.has(enemy):
		forecast_by_enemy[enemy] = {}
	var row: Array = forecast_by_enemy[enemy].get(merc, [0, 0, 0, 0])
	forecast_by_enemy[enemy][merc] = [row[0] + block, row[1] + armor, row[2] + hp, row[3] + fence]



func _intent_hit_lines(enemy: Enemy) -> PackedStringArray:
	var lines: PackedStringArray = []
	for merc in forecast_by_enemy.get(enemy, {}):
		var row: Array = forecast_by_enemy[enemy][merc]
		var line:= forecast_line(row[0], row[1], row[2], row[2] > 0 and row[2] >= merc.hp, true)
		if row[3] > 0:
			line = L.t("battle.fc.fence_part", { "n": row[3] }) + L.t("battle.fc.sep") + line
		lines.append(L.t("battle.fc.whom", { "name": MercTypes.shown_name(merc.display_name), "line": line }))
	return lines




func _sim_fence_hit(layers: Array, amount: int, multiplier: float) -> int:
	var stopped:= 0
	for layer in layers:
		if amount - stopped <= 0:
			break
		var come: int = amount - stopped

		if int(layer.get("block", 0)) > 0:
			var guard: Array = Combatant.soak(int(layer["block"]), come, multiplier)
			layer["block"] = int(layer["block"]) - guard[1]
			stopped += guard[0]
			come -= guard[0]
			if come <= 0:
				continue
		var hard: int = mini(layer["sturdy"], come)
		var held: Array = Combatant.soak(layer["hp"], come - hard, multiplier)
		layer["hp"] -= held[1]
		stopped += held[0] + hard
	for layer in layers.duplicate():
		if layer["hp"] > 0:
			continue
		if layer["rebuild"] > 0:
			layer["rebuild"] -= 1
			layer["hp"] = maxi(layer["max_hp"] * FENCE_REBUILD_PERCENT / 100, 1)
		else:
			layers.erase(layer)
	return stopped



func _sim_corpse_hit(layers: Array, amount: int, multiplier: float) -> int:
	var only: Array = layers.filter(func(layer): return layer.get("corpse", false))
	if only.is_empty():
		return 0
	var stopped:= _sim_fence_hit(only, amount, multiplier)
	if only.is_empty():
		layers.erase(layers.filter(func(layer): return layer.get("corpse", false))[0])
	return stopped



func card_staggers(instance: CardInstance) -> bool:
	if instance.owner == null or not _living_enemies().any(func(enemy: Enemy) -> bool: return enemy.winding()):
		return false
	if instance.data.force_flinch:
		return true
	var kept:= [preview_stopped, preview_flinch, preview_spared, preview_capped]
	_card_damage_preview(instance)
	var hit:= not preview_flinch.is_empty()
	preview_stopped = kept[0]
	preview_flinch = kept[1]
	preview_spared = kept[2]
	preview_capped = kept[3]
	return hit




func _card_damage_preview(instance: CardInstance) -> Dictionary:
	var preview:= {}
	preview_stopped = {}
	preview_parts = {}
	preview_flinch = {}
	preview_spared = {}
	preview_capped = {}
	var user:= instance.owner

	var card:= x_preview(instance.data, user)
	if card.damage <= 0 or card.unplayable or user == null or user.is_dead():

		if card.poison_execute > 0 and not card.unplayable and user != null and not user.is_dead():
			_preview_poison_execute(card, user, preview)
		return preview
	var targets:= _card_pool(card, user)

	var pick_one:= false
	if card.hit_moved:
		targets = _moved_targets()
	elif card.cond_all and _cond_met(card, user):
		targets = _living_enemies()
	if card.target_rear and not _living_enemies().is_empty():
		targets = [_rear_target(card)]
	elif card.necro_trick == "strangle":

		var held_fc: Dictionary = _necro_cling_of_bone(user)
		targets = [held_fc["enemy"]] if not held_fc.is_empty() and not held_fc["enemy"].is_dead() else []
	elif card.target_all:
		targets = _living_enemies()
	elif card.front_count > 0:
		targets = _reachable_enemies(card.front_count)
	elif card.needs_target() and not (card.cond_all and _cond_met(card, user)):
		pick_one = true

		var drawn: Array[Enemy] = []
		for one in targets:
			if not enemy_hidden(one, card) and provoked_target(one) not in drawn:
				drawn.append(provoked_target(one))
		targets = drawn

	targets = _path_targets(card, user, null, targets, false)
	var sim_foes:= {}
	for enemy in targets:

		var foe:= _sim_foe(enemy, Surrender.spares(user, card, enemy, _living_enemies()))
		sim_foes[enemy] = foe

		var sim_bare_first: bool = foe["block"] <= 0 and foe["armor"] <= 0
		if _ignores_block(card, user):
			foe["block"] = 0
		elif card.strip_block:

			foe["block_lost"] = foe["block"]
			foe["block"] = 0
		elif card.halve_block:

			foe["block_lost"] = foe["block"] - foe["block"] / 2
			foe["block"] = foe["block"] / 2
		var dodge_ok: bool = not (card.ignore_dodge or Supplies.stat("all_ranged") > 0 or remake_sees(user, card))

		for step in _hit_plan(card, user, _card_reach(card, user), card.needs_target() or enemy == targets[0], enemy):

			if step.get("if_bare", false) and (not sim_bare_first or foe["hp"] <= 0):
				break
			path_sim_bare[enemy] = foe["block"] <= 0 and foe["armor"] <= 0
			current_hit = step["n"]

			var step_card: CardData = _bare_card(card) if step.get("bare", false) else card
			var amount:= int(_attack_damage(user, enemy, _card_base_damage(step_card, user), -1, 0, step_card) * step["factor"])
			path_sim_bare.erase(enemy)
			current_hit = 0

			var block_mult: float = break_times(user, EnemyTypes.BREAK_MULTIPLIER if step_card.shield_break or step.get("shield", false) else 1.0, step_card)
			var armor_mult: float = break_times(user, card_armor_times(step_card, step["break"]), step_card)
			_sim_strike(foe, amount, step["pierce"], block_mult, armor_mult, _usable_block(user, foe["block"]), dodge_ok, card)
		var result:= _foe_result(foe)

		if result["kills"]:
			var no_spare: Array = Surrender.no_spare_reason(user, card, enemy, _living_enemies())
			if not no_spare.is_empty():
				result["no_spare"] = no_spare
		if result["stagger"]:
			preview_flinch[enemy] = true
		if result["spared"]:
			preview_spared[enemy] = true
		if result["capped"]:
			preview_capped[enemy] = true
		preview[enemy] = result["hp"]
		preview_parts[enemy] = result
		preview_stopped[enemy] = [result["block"], foe["armor_stopped"]]

	_path_preview_follow(card, user, sim_foes, preview)

	_preview_kegs(sim_foes, preview, pick_one)
	return preview











var preview_parts:= {}

var hovered_skill: Array = []
var hovered_siege:= -1



func _sim_foe(enemy: Enemy, spare: bool = false) -> Dictionary:
	return { "enemy": enemy, "block": enemy.block, "armor": enemy.armor, "hp": enemy.hp, "dodge": enemy.get_status("dodge"),
		"cap": enemy.turn_cap, "spare": spare, "block_lost": 0, "armor_lost": 0, "armor_stopped": 0, "hp_lost": 0,
		"stagger": false, "spared": false, "capped": false }





func _sim_strike(foe: Dictionary, amount: int, pierce: bool, block_mult: float = 1.0, armor_mult: float = 1.0, usable_block: int = -1,
		dodge_ok: bool = true, card: CardData = null, bleed: bool = true) -> int:
	var enemy: Enemy = foe["enemy"]
	if foe["hp"] <= 0:
		return 0
	if dodge_ok and foe["dodge"] > 0:
		foe["dodge"] -= 1
		return 0
	var through:= maxi(amount, 0)
	if not pierce:
		var shield: int = foe["block"] if usable_block < 0 else mini(usable_block, foe["block"])
		var held: Array = Combatant.soak(shield, through, block_mult)
		foe["block"] -= held[1]
		foe["block_lost"] += held[1]
		var soaked: Array = Combatant.soak(foe["armor"], through - held[0], armor_mult)
		foe["armor"] -= soaked[1]
		foe["armor_lost"] += soaked[1]
		foe["armor_stopped"] += soaked[0]
		through -= held[0] + soaked[0]
		if enemy.hit_cap > 0 and through > enemy.hit_cap:
			through = enemy.hit_cap
	var dealt:= _sim_lose(foe, through)

	if bleed and dealt > 0 and foe["hp"] > 0 and enemy.get_status("bleed") > 0:
		dealt += _sim_lose(foe, enemy.get_status("bleed"))

	if enemy.winding() and foe["hp"] > 0 and _flinch_count(dealt, card) >= enemy.flinch_at():
		foe["stagger"] = true
	return dealt



func _sim_lose(foe: Dictionary, amount: int) -> int:
	var enemy: Enemy = foe["enemy"]
	amount = maxi(amount, 0)
	if enemy.hp_floor > 0 and amount > 0 and foe["hp"] - amount < enemy.hp_floor:
		amount = maxi(foe["hp"] - enemy.hp_floor, 0)
	if foe["spare"] and foe["hp"] > 0 and amount >= foe["hp"]:
		amount = foe["hp"] - 1
		foe["spared"] = true
	if foe["cap"] >= 0 and amount > 0 and foe["hp"] > 0:
		var room:= mini(foe["cap"], foe["hp"])
		if amount > room and room < foe["hp"]:
			amount = room
			foe["capped"] = true
		foe["cap"] = maxi(foe["cap"] - mini(amount, foe["hp"]), 0)
	amount = mini(amount, foe["hp"])
	foe["hp"] -= amount
	foe["hp_lost"] += amount
	return amount



func _foe_result(foe: Dictionary) -> Dictionary:
	var enemy: Enemy = foe["enemy"]
	return { "block": foe["block_lost"], "armor": foe["armor_lost"], "hp": foe["hp_lost"], "kills": foe["hp_lost"] >= enemy.hp and enemy.hp > 0,
		"stagger": foe["stagger"], "spared": foe["spared"], "capped": foe["capped"] }




func skill_forecast(merc: Merc, slot: String = "") -> Dictionary:
	var out:= { "number": 0, "hits": 1, "foes": {} }
	if merc == null or merc.is_dead():
		return out
	slot = _skill_slot(merc, slot)
	var skill:= Equipment.skill(merc.slot_item(slot))
	if not skill.has("damage"):
		return out
	out["hits"] = int(skill.get("hits", 1))
	var living:= _living_enemies()
	var targets: Array[Enemy] = []
	match skill.get("target", ""):
		"front":
			if not living.is_empty():
				targets.append(provoked_target(living[0]))
		"all":
			targets = living
		"front2":
			for one in living.slice(0, 2):
				targets.append(one)
		"any":
			for one in living:
				if not enemy_hidden(one) and provoked_target(one) not in targets:
					targets.append(provoked_target(one))
	var base: int = _skill_base(merc, skill, "damage") * (2 if skill.get("behind_double", false) and is_behind(merc) else 1)
	var kept_card:= skill_card_now
	skill_card_now = _skill_card(merc, slot)
	skill_ignores_sturdy = skill.get("ignore_sturdy", false)
	out["number"] = _attack_damage(merc, targets[0] if skill.get("target", "") == "front" and not targets.is_empty() else null, base + _skill_extra(merc, skill, null), -1, 0, null)
	var dodge_ok: bool = not (Supplies.stat("all_ranged") > 0 or remake_sees(merc, null))
	for enemy in targets:
		var foe:= _sim_foe(enemy, Surrender.spares(merc, null, enemy, living))
		for hit in out["hits"]:

			var bare_bonus: int = int(skill.get("bare_plus", 0)) if int(foe["block"]) <= 0 and int(foe["armor"]) <= 0 else 0
			bare_bonus += _skill_extra(merc, skill, enemy)
			var amount:= _attack_damage(merc, enemy, base + bare_bonus, -1, 0, null)
			_sim_strike(foe, amount, skill.get("pierce", false), break_times(merc, skill_break_mult(skill)), break_times(merc, skill_break_mult(skill)), _usable_block(merc, foe["block"]), dodge_ok)
		out["foes"][enemy] = _foe_result(foe)
	skill_ignores_sturdy = false
	skill_card_now = kept_card
	return out



func _note_skill_hover(target: Control, _text: String) -> void:
	if is_instance_valid(target) and target.has_meta("skill_of"):
		hovered_skill = [target.get_meta("skill_of"), target.get_meta("skill_slot", "")]
		_refresh_forecasts()


func _clear_skill_hover() -> void:
	if not hovered_skill.is_empty():
		hovered_skill = []
		_refresh_forecasts()



func skill_number_text(merc: Merc, slot: String = "") -> String:
	var skill:= Equipment.skill(merc.slot_item(_skill_slot(merc, slot)))
	if not skill.has("damage") or merc.is_dead():
		return ""
	var fc:= skill_forecast(merc, slot)
	return str(fc["number"]) if fc["hits"] <= 1 else "%d×%d" % [fc["number"], fc["hits"]]



func siege_times() -> int:
	return 2 if not remake5_engine_twice_used and not _lasting_with("lasting_engine_twice").is_empty() else 1




func siege_forecast(index: int) -> Dictionary:
	var out:= { "number": 0, "times": 1, "foes": {} }
	if index < 0 or index >= engines.size():
		return out
	var engine: Dictionary = engines[index]
	var shot:= siege_shot(engine)
	out["number"] = int(shot["damage"])
	out["times"] = siege_times()
	var living:= _living_enemies()
	if living.is_empty():
		return out
	var block_mult: float = EnemyTypes.BREAK_MULTIPLIER if shot.get("shield", false) else 1.0
	var armor_mult: float = EnemyTypes.ARMOR_BREAK_MULTIPLIER if shot.get("break", false) else 1.0
	var plans: Array = []
	match engine["kind"]:
		"ballista":
			for one in living:
				if not enemy_hidden(one) and not one.hostage and provoked_target(one) not in plans:
					plans.append(provoked_target(one))
		"catapult":
			plans = [living]
		"ram":
			plans = [provoked_target(living[0])]
	for plan in plans:
		var victims: Array = plan if plan is Array else [plan]
		var foes:= {}
		for enemy in victims:
			foes[enemy] = _sim_foe(enemy)
		var behind: Enemy = _living_neighbor(victims[0], 1) if shot.has("behind") and not (plan is Array) else null
		if behind != null and behind.hostage:
			behind = null
		if behind != null and not foes.has(behind):
			foes[behind] = _sim_foe(behind)
		for time in out["times"]:
			for enemy in victims:
				_sim_strike(foes[enemy], int(shot["damage"]), shot.get("pierce", false), block_mult, armor_mult, -1, true, null, false)
			if behind != null:
				_sim_strike(foes[behind], int(shot["behind_damage"]), shot.get("pierce", false), 1.0, 1.0, -1, true, null, false)

		for enemy in (victims if plan is Array else [victims[0]]):
			out["foes"][enemy] = _foe_result(foes[enemy])
	return out



func siege_number_text(index: int) -> String:
	if index < 0 or index >= engines.size():
		return ""
	var times:= siege_times()
	var number:= int(siege_shot(engines[index])["damage"])
	return str(number) if times <= 1 else "%d×%d" % [number, times]




func poison_execute_kills(card: CardData, user: Merc, enemy: Enemy, hp_left: int = -1) -> bool:
	if card == null or card.poison_execute <= 0 or user == null or enemy == null or enemy.is_dead() or enemy.hostage or _boss_head(enemy) or enemy.is_leader:
		return false
	var hp: int = enemy.hp if hp_left < 0 else hp_left
	if hp <= 0:
		return false
	var venom: int = enemy.get_status("poison")
	if card.enemy_statuses.has("poison"):
		venom += card.st("enemy_statuses", "poison", user.card_tier()) + _poison_bonus(user) + path_behind_poison(card, user, enemy)
	return venom > 0 and venom * 100 >= hp * card.poison_execute



func _preview_poison_execute(card: CardData, user: Merc, preview: Dictionary) -> void:
	var drawn: Array[Enemy] = []
	for one in _card_pool(card, user):
		if not enemy_hidden(one, card) and provoked_target(one) not in drawn:
			drawn.append(provoked_target(one))
	for enemy in drawn:
		var before: Dictionary = preview_parts.get(enemy, { "block": 0, "armor": 0, "hp": 0, "kills": false, "stagger": false, "spared": false, "capped": false })
		if before["kills"] or not poison_execute_kills(card, user, enemy, enemy.hp - int(before["hp"])):
			continue
		var result:= before.duplicate()

		if Surrender.spares(user, card, enemy, _living_enemies()):
			result["hp"] = enemy.hp - 1
			result["spared"] = true
			preview_spared[enemy] = true
			preview_parts[enemy] = result
			preview[enemy] = enemy.hp - 1
			continue
		result["hp"] = enemy.hp
		result["kills"] = true
		result["execute"] = true
		var no_spare: Array = Surrender.no_spare_reason(user, card, enemy, _living_enemies())
		if not no_spare.is_empty():
			result["no_spare"] = no_spare
		preview_parts[enemy] = result
		preview[enemy] = enemy.hp



func _enemy_forecast_text(result: Dictionary) -> String:

	if result.get("execute", false):
		return CombatantView.EXECUTE_WORD + _no_spare_word(result)
	var text:= "ダメージ %d" % int(result["hp"])
	if int(result["block"]) > 0:
		text += " 盾-%d" % int(result["block"])
	if int(result["armor"]) > 0:
		text += " 甲-%d" % int(result["armor"])

	if result["spared"]:
		text += " " + Surrender.SPARE_WORD
	elif result["kills"]:
		text += " 撃破" + _no_spare_word(result)
	elif result["stagger"]:
		text += " 怯む"

	if result["capped"]:
		text += " " + CombatantView.CAP_WORD
	return text



func _no_spare_word(result: Dictionary) -> String:
	var reason: Array = result.get("no_spare", [])
	return "" if reason.is_empty() else " " + String(reason[0]).replace(" ", "")



static func forecast_line(block: int, armor: int, hp: int, fatal: bool, ally: bool = false) -> String:
	var bits: PackedStringArray = []
	if block > 0:
		bits.append(L.t("battle.fc.block_part", { "n": block }))
	if armor > 0:
		bits.append(L.t("battle.fc.armor_part", { "n": armor }))
	if hp > 0:
		bits.append(L.t("battle.fc.hp_part", { "n": hp }))
	elif bits.is_empty():
		bits.append(L.t("battle.fc.hp_none"))
	var line:= L.t("battle.fc.sep").join(bits)
	if fatal:
		line += L.t("battle.fc.dies" if ally else "battle.fc.kills")
	return line




func _refresh_forecasts() -> void:
	var incoming:= {}
	if not battle_over and not input_locked:
		incoming = _incoming_damage()
	for merc in mercs:
		var view: CombatantView = merc_views[merc]
		if incoming.has(merc):

			var lethal: bool = incoming[merc] >= merc.hp and not forecast_grit.has(merc)
			view.set_forecast(_forecast_text(merc, incoming[merc], lethal), incoming[merc] == 0)

			var notes: PackedStringArray = []
			if Supplies.stat("hurt_cut_percent") > 0:
				notes.append(L.t("battle.ui.hurt_cut_note", { "supply_name": Supplies.supply_name(Supplies.holder("hurt_cut_percent")), "percent": Supplies.stat("hurt_cut_percent") }))

			if forecast_moved.has(merc):
				notes.append(L.t("battle.fc.moved_note"))
			if forecast_guess.has(merc):
				notes.append(L.t("battle.fc.guess_note"))
			view.set_forecast_note("\n".join(notes))
		else:
			view.set_forecast("")

	if egg_view != null and is_instance_valid(egg_view):
		egg_view.set_forecast(_egg_forecast() if not battle_over and not input_locked else "")


	var parts:= {}
	var shown_card:= hovered_card if hovered_card >= 0 else selected_card
	if not battle_over and not input_locked:
		if shown_card >= 0 and shown_card < hand.size():
			_card_damage_preview(hand[shown_card])
			parts = preview_parts
		elif selected_skill != null:
			parts = skill_forecast(selected_skill, selected_skill_slot)["foes"]
		elif selected_siege >= 0:
			parts = siege_forecast(selected_siege)["foes"]
		elif pouch_picking >= 0 and pouch_picking < Run.pouch.size():

			parts = pouch_forecast(Run.pouch[pouch_picking])["foes"]
		elif hovered_skill.size() == 2 and is_instance_valid(hovered_skill[0]) and can_use_skill(hovered_skill[0], hovered_skill[1]):
			parts = skill_forecast(hovered_skill[0], hovered_skill[1])["foes"]
		elif hovered_siege >= 0 and can_fire_siege(hovered_siege):
			parts = siege_forecast(hovered_siege)["foes"]
	for i in enemies.size():
		var enemy:= enemies[i]

		if enemy.hostage:
			var hurt: int = _hostage_forecast(enemy, int(parts.get(enemy, {}).get("hp", 0))) if not battle_over and not input_locked else 0
			enemy_views[i].set_forecast("" if hurt <= 0 else _forecast_text_plain(hurt, hurt >= enemy.hp), false)
			continue
		if parts.has(enemy):
			var result: Dictionary = parts[enemy]
			enemy_views[i].set_forecast(_enemy_forecast_text(result), int(result["hp"]) == 0)

			var reason: Array = result.get("no_spare", [])
			enemy_views[i].set_forecast_note("" if reason.is_empty() else String(reason[1]))
		else:
			enemy_views[i].set_forecast("")
			enemy_views[i].set_forecast_note("")



func _hostage_forecast(hostage: Enemy, card_damage: int) -> int:
	if hostage.is_dead():
		return 0
	var hurt:= mini(card_damage, hostage.hp)
	if hurt < hostage.hp:
		hurt += hostage.get_status("poison")
	return mini(hurt, hostage.hp)



func _forecast_text_plain(damage: int, lethal: bool) -> String:
	return "被ダメ %d" % damage + (" 戦死" if lethal else "")




func _forecast_text(merc: Merc, damage: int, lethal: bool) -> String:
	var text:= "被ダメ %d" % damage
	if lethal:

		if forecast_blocked.get(merc, 0) > 0:
			text += " 盾-%d" % forecast_blocked[merc]
		if forecast_absorbed.get(merc, 0) > 0:
			text += " 甲-%d" % forecast_absorbed[merc]
		if forecast_guess.has(merc):
			text += " " + CombatantView.GUESS_WORD
		return text + " 戦死"

	var moved: String = " " + CombatantView.MOVED_WORD if forecast_moved.has(merc) else ""

	if forecast_grit.has(merc):
		return text + moved + " 残%d %s" % [forecast_grit[merc], CombatantView.GRIT_WORD]
	if forecast_blocked.get(merc, 0) > 0:
		text += " 盾-%d" % forecast_blocked[merc]
	if forecast_absorbed.get(merc, 0) > 0:
		text += " 甲-%d" % forecast_absorbed[merc]

	if forecast_fenced.get(merc, 0) > 0:
		text += " 柵-%d" % forecast_fenced[merc]

	if forecast_daze.has(merc):
		text += " " + CombatantView.DAZE_WORD
	if forecast_guess.has(merc):
		text += " " + CombatantView.GUESS_WORD
	return text + moved



func _set_hovered_card(index: int, inside: bool) -> void:
	if inside:
		hovered_card = index
	elif hovered_card == index:
		hovered_card = -1
	_refresh_forecasts()






func _enemy_strike(enemy: Enemy, target: Combatant, action: Dictionary, single: bool) -> int:
	strike_note = ""
	var phase: bool = single and action.get("phase", false)
	var block_before:= target.block
	var armor_before:= target.armor

	var unbroken: bool = target is Merc and target.gear_stat("no_break") > 0

	share_guardian = _guardian_of(target, _living_mercs()) if target is Merc and target.outer_layers.is_empty() else null

	_master_strike_on(action, target)
	var dealt:= _attack(enemy, target, _master_base(action, target, int(action["damage"])), enemy.reach, phase, null,
		EnemyTypes.ARMOR_BREAK_MULTIPLIER if action.get("armor_break", false) and not unbroken else 1.0,
		EnemyTypes.BREAK_MULTIPLIER if action.get("shield_break", false) and not unbroken else 1.0)
	_master_strike_off(target)
	var guardian:= share_guardian
	var passed:= shared_out
	share_guardian = null
	shared_out = 0
	var shown: PackedStringArray = []
	var notes: PackedStringArray = []
	if unbroken and (action.get("armor_break", false) or action.get("shield_break", false)):
		_log_strike(L.t("battle.strike.no_break", { "display_name": MercTypes.shown_name(target.display_name), "item_name": Equipment.item_name(target.gear_with("no_break")) }))

	if target is Merc and Equipment.reach_cut(target.armor_item, _strike_is_ranged(enemy)) > 0:
		_log_strike(L.t("battle.strike.cut", { "item_name": Equipment.item_name(target.armor_item), "v2": L.t("battle.word.ranged") if _strike_is_ranged(enemy) else L.t("battle.word.melee"), "_tenths": Equipment._tenths(Equipment.reach_cut(target.armor_item, _strike_is_ranged(enemy))) }))

	if guardian != null and passed > 0 and not guardian.is_dead():
		var taken:= guardian.take_damage(passed)
		_log_strike(L.t("battle.strike.guard_share", { "display_name": MercTypes.shown_name(guardian.display_name), "item_name": Equipment.item_name(guardian.gear_with("guard_share")), "passed": passed }))
		_gear_notice(guardian, L.t("battle.fx.instead", { "passed": passed }), Color(0.85, 0.8, 0.6))
		_pain_to_strength(guardian, taken)
	if action.get("shield_break", false) and target.last_blocked > 0:
		shown.append(L.t("battle.strike.shield_break"))
		notes.append(L.t("battle.strike.block_double"))
	if action.get("armor_break", false) and armor_before > 0 and armor_before - target.armor > target.last_absorbed:
		shown.append(L.t("battle.strike.armor_break"))
		notes.append(L.t("battle.strike.armor_double"))
	if phase and block_before > 0:
		shown.append(L.t("battle.strike.slip"))
		notes.append(L.t("battle.strike.slipped"))

	if (action.get("shield_break", false) or action.get("armor_break", false)) and target.last_fenced > 0:
		shown.append(L.t("battle.strike.fence_double_short"))
		notes.append(L.t("battle.strike.fence_double"))
	if action.get("armor_shave", false) and not target.is_dead() and not target.armor_lock and not (target.last_fenced > 0 and dealt + target.last_blocked + target.last_absorbed == 0):
		var cut:= mini(EnemyTypes.shave_amount(action), target.armor)
		if cut > 0:
			target.armor -= cut
			shown.append(L.t("battle.strike.armor_minus", { "cut": cut }))
			notes.append(L.t("battle.strike.shred", { "display_name": MercTypes.shown_name(target.display_name), "cut": cut }))
	if not notes.is_empty():
		strike_note = L.t("battle.log.strike_note", { "join": L.t("battle.sep.comma").join(notes) })
		for one in notes:
			if one not in strike_log:
				strike_log.append(one)
		if Effects.enabled and fx != null and (target is Merc and merc_views.has(target)):
			var spot: Vector2 = _view_of(target).body.get_global_rect().get_center() + Vector2(58, -62)
			for i in shown.size():
				fx.float_text(spot + Vector2(0, 22 * i), shown[i], STRIKE_NOTE_COLOR, 17)
	return dealt



const STRIKE_NOTE_COLOR:= Color(1.0, 0.62, 0.35)







func _attack(attacker: Combatant, target: Combatant, base: int, reach: int, ignore_block: bool = false,
		card: CardData = null, armor_multiplier: float = 1.0, block_multiplier: float = 1.0) -> int:

	var usable_block:= _usable_block(attacker, target.block)

	var armor_before_hit: int = target.armor

	var was_alive:= not target.is_dead()
	var dealt:= 0

	var splash_line: Array = _living_enemies() if card != null and not necro_splashing and attacker is Merc and target is Enemy and DeadBand.splash_percent(attacker) > 0 and attacker != necro_fusion_host else []

	_note_hit_by(attacker, target)
	last_pierced = false
	last_armor_break = false
	last_flinched = false

	if target is Enemy and target.get_status("dodge") > 0 and not (card != null and card.ignore_dodge) and not (attacker is Merc and Supplies.stat("all_ranged") > 0) and not remake_sees(attacker, card):
		target.add_status("dodge", -1)
		if target.get_status("dodge") <= 0:
			target.statuses.erase("dodge")
		target.last_blocked = 0
		target.last_absorbed = 0
		if Effects.enabled and fx != null:
			fx.float_text(_view_of(target).body.get_global_rect().get_center() - Vector2(0, 30), L.t("battle.fx.dodge"), Color(0.5, 0.95, 0.9), 26)
		_log(L.t("battle.log.dodged", { "display_name": MercTypes.shown_name(target.display_name), "display_name2": MercTypes.shown_name(attacker.display_name) }))
		return 0

	if target is Enemy and target.get_status("dodge") > 0 and card != null and card.ignore_dodge:
		if Effects.enabled and fx != null:
			fx.float_text(_view_of(target).body.get_global_rect().get_center() - Vector2(40, 30), L.t("battle.fx.dodge_ignored"), Color(0.5, 0.95, 0.9), 18)
		_log(L.t("battle.log.dodge_ignored", { "display_name": MercTypes.shown_name(attacker.display_name), "shown_name": card.shown_name(), "display_name3": MercTypes.shown_name(target.display_name) }))

	target.hold_one = Surrender.spares(attacker, card, target, _living_enemies())

	if force_pierce or (card != null and card.piercing):
		last_pierced = true


		dealt = mini(maxi(_attack_damage(attacker, target, base, -1, 0, card) - (_shoulder_cut(target) if attacker is Enemy else 0), 0), target.hp)
		target.last_blocked = 0
		target.last_absorbed = 0
		dealt = target.lose_hp(dealt)
	else:
		last_armor_break = armor_multiplier > 1.0
		var hit_amount:= _attack_damage(attacker, target, base, -1, 0, card)


		if CursedBlade.demon(attacker):
			armor_multiplier = maxf(armor_multiplier, 2.0)
			block_multiplier = maxf(block_multiplier, 2.0)
		_shoulder_on(attacker, target)
		dealt = target.take_damage(hit_amount, ignore_block, usable_block, break_times(attacker, armor_multiplier, card), break_times(attacker, block_multiplier, card))
		_shoulder_off(target)


	if ((attacker is Merc and target is Enemy) or (attacker is Enemy and target is Merc)) and dealt > 0 and not target.is_dead() and target.get_status("bleed") > 0:
		var bled: int = target.lose_hp(target.get_status("bleed"))
		dealt += bled
		if bled > 0 and Effects.enabled and fx != null and (enemies.has(target) or merc_views.has(target)):
			fx.float_text(_view_of(target).body.get_global_rect().get_center() + Vector2(30, -10), "+%d" % bled, Status.INFO["bleed"]["color"].lightened(0.3), 20)
	target.hold_one = false
	if target.held_one:
		target.held_one = false
		_spare_notice(attacker, target, card)

	if attacker is Merc and target is Enemy:
		_trick_after_hit(target)

		if target.counter != "":
			_counter_after_hit(attacker, target, dealt)

	Tally.note_attack(attacker, target, card, dealt, last_sturdy_cut)



	_kin_after_hit_491(attacker, target, card, dealt)
	if attacker is Merc and target is Enemy:
		_necro_after_hit_489(attacker, card, dealt)

		if was_alive and target.is_dead():
			_necro_chain_490(attacker, target, dealt)
	if splash_line.size() > 1 and dealt > 0:
		_necro_splash_487(attacker, target, dealt, splash_line)

	if attacker is Merc and target is Enemy and not target.barrel.is_empty() and target not in pending_blasts:
		pending_blasts.append(target)

	if attacker is Merc:
		attacker.add_history("dealt", dealt)


		if target is Enemy and target.winding() and _flinch_count(dealt, card) >= target.flinch_at():
			target.flinched = true
			last_flinched = true
			if Effects.enabled and fx != null:
				fx.float_text(_view_of(target).body.get_global_rect().get_center() - Vector2(0, 46), L.t("battle.fx.staggered"), Color(1.0, 0.85, 0.3), 28)
			_highlight("flinch", attacker)

		if target is Enemy and target.is_dead() and dealt > 0 and (card == null or (card.hits <= 1 and not card.target_all and card.front_count == 0)) \
		and target.tier > 0 and (target.is_elite() or target.max_hp >= BIG_FOE_HP):
			_highlight("blow", attacker)

	if target is Enemy and dealt > 0 and not target.is_dead() and target.traits.get("rage", false):
		target.add_status("strength", 1)

	_gear_after_hit(attacker, target, dealt, was_alive)
	var thorns:= target.get_status("thorns")

	if target is Merc:
		thorns += target.temp_thorns
	if thorns > 0 and Reach.is_melee(reach):
		attacker.take_damage(thorns)

	if target is Merc and attacker is Enemy and not attacker.is_dead() and DragonEgg.dragon_kind(target) == "poison":
		attacker.add_status("poison", DragonEgg.POISON_BLOOD)

	if attacker is Merc and target is Enemy and int(target.traits.get("riposte", 0)) > 0 and Reach.is_melee(reach) and not target.is_dead() and not attacker.is_dead():
		var struck_back: int = attacker.take_damage(int(target.traits["riposte"]))
		_log(L.t("empire.log.riposte", { "enemy": target.display_name, "name": MercTypes.shown_name(attacker.display_name), "n": struck_back }))
		if Effects.enabled and fx != null and merc_views.has(attacker):
			fx.float_text(_view_of(attacker).body.get_global_rect().get_center() - Vector2(0, 20), str(struck_back), WORK_HIT_COLOR, 22)

	if target is Merc and attacker is Enemy and target in reflect_mercs and not attacker.is_dead():
		var back: int = dealt + target.last_blocked + target.last_absorbed
		if back > 0:
			attacker.take_damage(back)
			_log(L.t("battle.log.thorn_return", { "display_name": MercTypes.shown_name(target.display_name), "display_name2": MercTypes.shown_name(attacker.display_name), "back": back }))

	_master_reflect(attacker, target, dealt, reach)

	if target is Merc and attacker is Enemy and not attacker.is_dead():
		var parried: int = (dealt + target.last_blocked + target.last_absorbed) * int(riposte_mercs.get(target, 0)) / 100
		var countered: int = int(counter_mercs.get(target, 0))
		if parried + countered > 0:
			var returned: int = attacker.take_damage(parried + countered)
			_log(L.t("battle.log.riposte", { "display_name": MercTypes.shown_name(target.display_name), "enemy": attacker.display_name, "n": returned }))
			if Effects.enabled and fx != null and enemies.has(attacker):
				fx.float_text(_view_of(attacker).body.get_global_rect().get_center() - Vector2(0, 20), str(returned), Effects.PARRY_COLOR if Effects.card_fx else WORK_HIT_COLOR, 24)

				_trick("parry", target, { "to": attacker })

	if target is Merc and attacker is Enemy and target.get_status("spring") > 0 and not attacker.is_dead():
		spring_due[attacker] = int(spring_due.get(attacker, 0)) + target.get_status("spring")

	if target is Merc and attacker is Enemy and target.gear_stat("awe_weak") > 0 and not attacker.is_dead():
		awe_due[attacker] = int(awe_due.get(attacker, 0)) + target.gear_stat("awe_weak")

	_gear_370_after_hit(attacker, target, armor_before_hit)

	_remake1_guard_hit(attacker, target, dealt)

	_path_parry_hit(attacker, target)

	_remake2_on_attacked(attacker, target, dealt)

	_path_on_struck(attacker, target)
	return dealt




func _grit_ready(merc: Merc) -> bool:

	return grit_enabled and ((merc.tier >= Run.grit_tier() and merc not in grit_used) or int(grit_extra.get(merc, 0)) > 0)




func _highlight(kind: String, merc: Combatant, sound: bool = true) -> void:
	if not (merc is Merc) or not merc_views.has(merc):
		return
	if kind != "grit":
		if highlight_turn == turn_number:
			return
		highlight_turn = turn_number
	extra_pause = HIGHLIGHT_HOLD
	if not Effects.enabled or fx == null:
		return
	fx.shake(HIGHLIGHT_SHAKE)
	if sound:
		_play_hits([HitSounds.special_tail()])
	if Settings.shouts:

		var words: Array = SHOUTS[kind]
		fx.shout(_view_of(merc).body.get_global_rect().get_center() - Vector2(0, 115), L.t(words[(turn_number + cards_played + grit_used.size()) % words.size()]))



func _staggers(enemy: Enemy, dealt: int, card: CardData) -> bool:
	if not enemy.winding():
		return false
	if enemy.turn_cap >= 0:
		dealt = mini(dealt, enemy.turn_cap)
	return _flinch_count(dealt, card) >= enemy.flinch_at()



func _flinch_count(dealt: int, card: CardData) -> int:
	return dealt * (card.flinch_percent if card != null and card.flinch_percent > 0 else 100) / 100



func _ignores_sturdy(card: CardData) -> bool:
	return card != null and (card.ignore_sturdy or (card.cost >= 2 and Supplies.stat("heavy_ignore_sturdy") > 0))






func _position_damage(attacker: Merc, target: Combatant, steps = null) -> int:
	var living:= _living_mercs()
	var index:= living.find(attacker)
	var bonus:= 0
	bonus += _perk(steps, attacker, "rear_damage", index > 0, L.t("battle.calc.not_at_front"))

	bonus += _perk(steps, attacker, "back_damage", index >= 0 and index == living.size() - 1 and current_hit <= 0, L.t("battle.calc.at_rear"))
	for neighbor in [index - 1, index + 1]:
		if index >= 0 and neighbor >= 0 and neighbor < living.size():
			bonus += _perk(steps, living[neighbor], "neighbor_damage", true, L.t("battle.calc.neighbor", { "display_name": MercTypes.shown_name(living[neighbor].display_name) }))
	bonus += _perk(steps, attacker, "front_enemy_damage",
		target is Enemy and not _living_enemies().is_empty() and _living_enemies()[0] == target, L.t("battle.calc.vs_front"))
	bonus += _perk(steps, attacker, "poisoned_damage", target is Enemy and target.get_status("poison") > 0, L.t("battle.calc.vs_poisoned"))
	return bonus





func _perks_350(attacker: Merc, target: Combatant, card: CardData, steps = null) -> int:
	var bonus:= 0
	bonus += _perk(steps, attacker, "bare_damage", target is Enemy and _path_bare(target), L.t("perk.calc.vs_bare"))
	bonus += _perk(steps, attacker, "moved_enemy_damage", target is Enemy and target in moved_enemies, L.t("battle.calc.vs_moved"))
	bonus += _perk(steps, attacker, "weak_damage", target != null and target.get_status("weak") > 0, L.t("perk.calc.vs_weak"))
	bonus += _perk(steps, attacker, "bleed_damage", target != null and target.get_status("bleed") > 0, L.t("perk.calc.vs_bleed"))
	bonus += _perk(steps, attacker, "arrow_damage", card != null and card.arrow, L.t("perk.calc.arrow"))
	bonus += _perk(steps, attacker, "behind_damage", behind_on(attacker, target), L.t("battle.calc.behind"))
	for holder in _living_mercs():
		var per: int = holder.perk_stat("lasting_ally_damage")
		if per <= 0:
			continue
		var count: int = _lasting_live(holder).size()
		bonus += _plus(steps, L.t("perk.calc.banner_under", { "name": MercTypes.shown_name(holder.display_name) }), mini(per * count, 3), count > 0, "", "perk_bn_under")
	return bonus



func _card_base_damage(card: CardData, user: Merc) -> int:

	if card.copied_move:
		return card.damage

	var value:= user.card_damage(card)

	if card.battle_arrow_damage:
		value *= path_battle_arrows
	if card.lost_hp_per > 0:
		value += (user.max_hp - user.hp) / card.lost_hp_per * card.lost_hp_damage

	if card.necro_trick != "":
		value = _necro_base_470(card, user, value)

	if card.kin_trick != "":
		value = _kin_base_491(card, user, value)

	if necro_avatar and value > 0 and DeadBand.is_necromancer(user):
		value = value * 3 / 2
	return value





func _move_enemy(enemy: Enemy, to_front: bool, mark_pushed: bool = true) -> bool:
	var living:= _line_enemies()

	if enemy not in living or living.size() < 2 or enemy == (living[0] if to_front else living[-1]) or enemy.immovable():
		return false

	var at:= living.find(enemy)
	var passed: Array = living.slice(0, at) if to_front else living.slice(at + 1)
	if passed.any(func(other: Enemy) -> bool: return other.fixed_part()):
		return false
	var old_x:= []
	for view in enemy_views:
		old_x.append(view.global_position.x)
	var moved_views:= enemy_views.duplicate()
	var view:= enemy_views[enemies.find(enemy)]
	enemies.erase(enemy)
	enemy_views.erase(view)
	if to_front:
		enemies.insert(0, enemy)
		enemy_views.insert(0, view)
	else:
		enemies.append(enemy)
		enemy_views.append(view)
	_note_moved(enemy)
	if mark_pushed:
		var after:= _line_enemies()
		for other in living:
			if other != enemy and after.find(other) != living.find(other):
				_note_moved(other, true)
	_trap_sync()
	for i in enemy_views.size():
		enemy_row.move_child(enemy_views[i], i)
	if Effects.enabled:
		_animate_swap.call_deferred(moved_views, old_x)
	return true



func _move_merc(merc: Merc, to_front: bool) -> bool:
	var living:= _living_mercs()
	if merc not in living or living.size() < 2 or merc == (living[0] if to_front else living[-1]):
		return false
	var moved_views:= []
	var old_x:= []
	for one in mercs:
		moved_views.append(merc_views[one])
		old_x.append(merc_views[one].global_position.x)
	mercs.erase(merc)
	mercs.insert(0 if to_front else living.size() - 1, merc)
	_sync_party()
	if merc not in moved_this_turn:
		moved_this_turn.append(merc)
	_remake2_moved(merc)

	_refresh_gear_armor()
	if Effects.enabled:
		_animate_swap.call_deferred(moved_views, old_x)
	return true



func _usable_block(attacker: Combatant, block: int) -> int:
	if attacker is Merc:
		return block - block * mini(attacker.perk_stat("pierce_percent"), 100) / 100
	return block



func _card_reach(card: CardData, user: Merc) -> int:
	if user == null:
		return card.reach

	var reach: int = card.reach

	if card.cond_ranged and _cond_met(card, user):
		reach = Reach.RANGED

	if Supplies.stat("all_ranged") > 0:
		reach = Reach.RANGED
	if reach >= Reach.RANGED:
		return reach

	if DeadBand.is_giant(user):
		reach = maxi(reach, DeadBand.GIANT_REACH)

	return maxi(reach, user.perk_stat("reach")) + user.gear_stat("reach_bonus")



func card_cost(instance: CardInstance) -> int:

	if instance != null and instance == baton_card:
		return 0

	var cost:= _cost_for(instance.data, instance.owner)
	if instance != null and remake_card_cut.has(instance):
		cost = maxi(cost - int(remake_card_cut[instance]), 0)

	cost = maxi(cost - _path_poison_cost_cut(instance.data), 0)

	return maxi(cost - _remake5_cost_cut(instance.data), 0)


func _cost_for(card: CardData, user: Merc, steps = null) -> int:

	if card.cost_x:
		return 0
	if user == null:
		return card.cost
	if steps != null:
		steps.append({ "label": L.t("battle.calc.base"), "value": card.cost, "active": true, "note": "", "icon": "", "base": true })

	var cost:= maxi(card.cost + _plus(steps, Fittings.label_for(card, ["tallow_oil"]), -card.cost_cut, true, "", card.fitting), 0)

	if card.max_tier_free:
		cost = maxi(cost + _plus(steps, L.t("r493.calc.max_tier"), -cost, user.tier >= 5, L.t("r493.calc.at_max_tier")), 0)

	var discount:= user.perk_stat("first_card_discount")
	if discount != 0:
		var label:= _perk_label(user, "first_card_discount")
		cost = maxi(cost - _plus(steps, label[0], discount, user not in acted, L.t("battle.calc.own_first"), label[1]), 0)
		if steps != null:

			steps[-1]["value"] = -discount

	var horse:= Supplies.stat("swap_card_discount")
	if horse > 0:
		cost = maxi(cost + _plus(steps, L.t("battle.calc.supply", { "supply_name": Supplies.supply_name(Supplies.holder("swap_card_discount")) }), -horse,
			swap_discount_ready, L.t("battle.calc.after_swap"), Supplies.holder("swap_card_discount")), 0)

	var roster:= Supplies.stat("five_first_cost_cut")
	if roster > 0:
		cost = maxi(cost + _plus(steps, L.t("battle.calc.supply", { "supply_name": Supplies.supply_name(Supplies.holder("five_first_cost_cut")) }), -roster,
			cards_played == 0 and _living_mercs().size() >= 5, L.t("battle.calc.five_first_card"), Supplies.holder("five_first_cost_cut")), 0)

	cost = maxi(cost + _plus(steps, L.t("battle.calc.watch_this"), -next_card_cut.get(user, 0), true, L.t("battle.calc.next_card")), 0)

	if not next_other_cut.is_empty():
		cost = maxi(cost + _plus(steps, L.t("battle.calc.on_my_order"), -next_other_cut["amount"], next_other_cut["from"] != user, L.t("battle.calc.other_next")), 0)

	if int(allies_cut_now.get(user, 0)) > 0:
		cost = maxi(cost + _plus(steps, L.t("battle.calc.command_tech"), -int(allies_cut_now[user]), true, L.t("battle.calc.next_card_turn")), 0)

	if card.fence_hp > 0 and user.perk_stat("fence_cost_cut") > 0:
		var quick:= _perk_label(user, "fence_cost_cut")
		cost = maxi(cost - _plus(steps, quick[0], user.perk_stat("fence_cost_cut"), user not in quick_build_used, L.t("battle.calc.first_fence"), quick[1]), 0)
		if steps != null:
			steps[-1]["value"] = -user.perk_stat("fence_cost_cut")
	if Notables.stat(user, "first_turn_cost") != 0:

		var sober_turns: int = Notables.stat(user, "first_turn_cost_turns", 1)
		cost += _plus(steps, L.t("battle.calc.signature", { "t": L.t(Notables.NOTABLES[user.notable]["power"]) }), Notables.stat(user, "first_turn_cost"), turn_number <= sober_turns,
			L.t("battle.calc.first_turn") if sober_turns <= 1 else L.t("n410.calc.first_turns", { "n": sober_turns }))

	if Notables.stat(user, "card_cost_plus") > 0 and not card.unplayable:
		cost += _plus(steps, L.t("battle.calc.signature", { "t": L.t(Notables.NOTABLES[user.notable]["power"]) }) + L.t("battle.calc.drawback"), Notables.stat(user, "card_cost_plus"), card.cost > 0, L.t("n410.calc.not_zero_cost"))

	cost = maxi(cost + _plus(steps, L.t("battle.calc.read_breath"), -next_any_cut, true, L.t("battle.calc.next_card")), 0)

	cost = maxi(cost + _plus(steps, L.t("battle.calc.fitting_named", { "fitting_name": Fittings.fitting_name("signal_ember") }), -ember_cut_now, true, L.t("battle.calc.next_card_turn"), "signal_ember"), 0)
	cost = maxi(cost + _plus(steps, L.t("battle.calc.devil_may_care"), -int(turn_cost_cut.get(user, 0)), true, L.t("battle.calc.own_cards_turn")), 0)

	cost = maxi(cost + _plus(steps, L.t("battle.calc.fitting_named", { "fitting_name": Fittings.fitting_name("lord_seal") }), -int(seal_now.get(user, 0)), true, L.t("battle.calc.next_card_turn"), "lord_seal"), 0)

	if user.gear_stat("heavy_first_cut") > 0 and card.damage > 0 and card.cost >= 2:
		cost = maxi(cost + _plus(steps, _gear_label(user), -user.gear_stat("heavy_first_cut"), user not in light_bow_used, L.t("battle.calc.first_heavy")), 0)

	if int(dread_now.get(user, 0)) > 0 and not card.unplayable:
		cost += _plus(steps, L.t("battle.calc.dread"), int(dread_now[user]), true, L.t("battle.calc.this_turn"))

	if necro_king and user.kin == DeadBand.NECRO_KIN:
		cost = maxi(cost + _plus(steps, L.t("dead470.calc.king"), -DeadBand.KING_COST_CUT), 0)

	if card.damage > 0 and r502_game != null and user == r502_game:
		return maxi(cost + _plus(steps, L.t("r502.calc.game"), -cost, true), 0)
	return cost + _plus(steps, L.t("battle.calc.charm"), _charm_cost(user), true, "", "charm")



func _charm_cost(user: Merc) -> int:
	return 1 if user.get_status("charm") > 0 else 0




func _hit_sound(target: Combatant, dealt: int, flesh_sound: String) -> String:
	if dealt > 0:
		return flesh_sound
	if target.last_absorbed > 0:
		return "armor_hit"
	return "enemy_block" if target is Enemy else "block"



func _stronger_hit_sound(a: String, b: String) -> String:
	var order:= ["", "block", "enemy_block", "armor_hit"]
	var rank_a:= order.find(a) if a in order else order.size()
	var rank_b:= order.find(b) if b in order else order.size()
	return a if rank_a >= rank_b else b






func _block_amount(who: Combatant, base: int, card: CardData = null, steps = null, receiver: Combatant = null, field: String = "") -> int:
	if base <= 0:
		return 0

	if necro_avatar and card != null and who is Merc and DeadBand.is_necromancer(who as Merc):
		base = base * 3 / 2
	if steps != null:
		steps.append({ "label": L.t("battle.calc.base"), "value": base, "active": true, "note": "", "icon": "", "base": true })

	if who is Merc and card != null:
		base = maxi(base + _trait_number(who, card, steps), 0)

	var main_block: bool = who is Merc and card != null and (field == "" or field == _main_block_field(card))
	if main_block and card.cond_block > 0:
		base += _plus(steps, "%s%s" % [card.shown_name(), card.cond_name()], (who as Merc).card_value(card, card.cond_block),
			_cond_met(card, who as Merc, null, receiver), L.t("battle.calc.condition"))

	if main_block and card.five_block > 0:
		base += _plus(steps, L.t("battle.calc.five_up", { "shown_name": card.shown_name() }), (who as Merc).card_value(card, card.five_block), _living_mercs().size() >= 5, L.t("battle.calc.condition"))

	if main_block and card.fit_block > 0:
		base += _plus(steps, Fittings.label_for(card, ["leather_patch"]), card.fit_block, true, "", card.fitting)
	if main_block and card.per_weak_block > 0:
		var weak_count: int = _living_enemies().filter(func(enemy): return enemy.get_status("weak") > 0).size()
		base += _plus(steps, L.tn("battle.calc.per_weak", int(weak_count), { "shown_name": card.shown_name(), "weak_count": weak_count }), (who as Merc).card_value(card, card.per_weak_block) * weak_count, true, "", "weak")

	if main_block and card.per_crew_block > 0:
		var crew_count: int = Remake.count_in(_crew(), card.cond_with)
		base += _plus(steps, L.t("remake.calc.per_crew", { "card": card.shown_name(), "n": crew_count }), (who as Merc).card_value(card, card.per_crew_block) * crew_count, crew_count > 0)
	if main_block and card.per_fence_block > 0:
		base += _plus(steps, L.t("remake.calc.per_fence", { "card": card.shown_name(), "n": fences.size() }), (who as Merc).card_value(card, card.per_fence_block) * fences.size(), not fences.is_empty())
	base += _plus(steps, _gear_label(who), who.weapon_stat("block"))

	if main_block and Equipment.stat((who as Merc).armor_item, "card_block_plus") > 0:
		base += _plus(steps, Equipment.item_name((who as Merc).armor_item), Equipment.stat((who as Merc).armor_item, "card_block_plus"))

	if main_block and Equipment.kind(who.weapon) == "shield":
		var side: Array = _living_mercs() if who is Merc else _living_enemies()
		base += _plus(steps, _gear_label(who) + L.t("battle.calc.at_front_suffix"), Equipment.KIND_BONUS, not side.is_empty() and side[0] == who, L.t("battle.calc.self_front"))

	var block_gains: Array = []
	var block_from: int = steps.size() if steps != null else 0
	if who is Merc:

		if Supplies.stat("veteran_block_percent") > 0:
			block_gains.append(_supply_times(steps, "veteran_block_percent",
				_living_mercs().any(func(merc: Merc) -> bool: return merc.tier >= 4), L.t("battle.calc.tier4")))

		if Supplies.stat("solo_percent") > 0:
			block_gains.append(_supply_times(steps, "solo_percent", _crew().size() == 1, L.t("battle.calc.solo")))

		if main_block and card.cond_block_percent > 0:
			block_gains.append(_times(steps, L.t("battle.calc.cond_named", { "shown_name": card.shown_name(), "cond_word": card.cond_name() }), card.cond_block_percent / 100.0,
				_cond_met(card, who as Merc, null, receiver), L.t("battle.calc.condition")))

	if who is Merc and card != null and card.fit_power > 0:
		block_gains.append(_times(steps, Fittings.label_for(card, ["master_mark"]), card.fit_power / 100.0, true, "", "master_mark"))

	if who is Merc and card != null and card.power_block > 0:
		block_gains.append(_times(steps, Fittings.label_for(card, ["bear_fat"]), card.power_block / 100.0, true, "", "bear_fat"))

	var raised: float = _settle_factors(base, block_gains.filter(func(one): return float(one) > 1.0), steps, block_from)
	var settled:= ceili(raised - 0.0001) if raised > base else base
	if block_factor != 1.0:
		settled = maxi(int(settled * block_factor), 1)

	if who.get_status("frail") > 0:
		return int(settled * _times(steps, L.t("battle.calc.frail"), FRAIL_FACTOR, true, "", "frail"))
	return settled



func _apply_poison(who: Combatant) -> bool:
	var poison:= who.get_status("poison")
	if poison <= 0:
		return false
	who.lose_hp(poison)

	if not (who is Enemy and who.viper_lock) and not (who is Enemy and not _lasting_with("lasting_poison_keep").is_empty()):
		who.add_status("poison", -1)

	if who is Enemy and who.poison_floor > 0 and who.get_status("poison") < who.poison_floor and not who.is_dead():
		who.statuses["poison"] = who.poison_floor

	if who is Merc and who.is_dead() and who.slain_by == "":
		who.slain_by = who.poison_from if who.poison_from != "" else "poison"
	_play_sound("poison")
	if Effects.enabled and fx != null:

		var view:= _view_of(who)
		var body_rect:= view.body.get_global_rect()
		fx.poison([view])
		fx.float_text(Vector2(body_rect.get_center().x, body_rect.position.y), L.t("battle.fx.poison", { "poison": poison }), Effects.POISON_COLOR, 26)

		_trick("poison_bubbles", view)
		view.recoil(-1.0 if who is Merc else 1.0, 7.0)
	return true



func _resolve_deaths() -> void:

	_egg_persuade_check()

	_blast_pending_all()

	_trap_watch()
	_blast_pending_all()

	_necro_pending_4875()

	for enemy in enemies:
		if enemy.hp <= 0 and not enemy.silenced and EnemyTypes.TYPES.get(enemy.type_id, {}).get("silences", false):
			enemy.hp = 1
			enemy.silenced = true
			enemy.block = 0
			enemy.statuses.clear()
			message_label.text = (L.t("battle.msg.silenced", { "text": message_label.text, "display_name": enemy.display_name })).strip_edges()
			_log(L.t("battle.log.silenced", { "display_name": enemy.display_name }))

	_remake3_bursts()

	_path_contagion()

	_path_kills_339()

	_remake5_chain()

	_blast_pending_all()

	_trick_checks()

	_boss_214_checks()
	_check_bare_armor()
	_supply_aftermath()

	_gear_shatter()

	if Run.rule(8) and contract.has("boss"):
		for enemy in enemies:
			if enemy.is_leader and not enemy.enraged and enemy.hp > 0 and enemy.hp * 2 < enemy.max_hp:
				enemy.enraged = true
				message_label.text = (L.t("battle.msg.enraged", { "text": message_label.text, "display_name": enemy.display_name, "ENRAGE_PERCENT": Run.ENRAGE_PERCENT })).strip_edges()
				_log(L.t("battle.log.enraged", { "display_name": enemy.display_name, "ENRAGE_PERCENT": Run.ENRAGE_PERCENT }), "", true)
				if Effects.enabled and fx != null and _view_of(enemy) != null:
					fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 40), L.t("battle.fx.enraged"), Color(1.0, 0.35, 0.25), 32)

	_barrow_last_stand()

	_remake1_last_stand()
	_remake2_team_stand()

	_crown_last_stand()

	_necro_proxy_490()

	_kin_endure_491()

	_necro_undying_470()



	for merc in mercs:
		if merc.is_dead() and merc not in fallen and _grit_ready(merc) and merc.hit_at_one:
			_log(L.t("battle.log.grit_at_one", { "display_name": MercTypes.shown_name(merc.display_name) }))
		if merc.is_dead() and merc not in fallen and _grit_ready(merc) and not merc.hit_at_one:
			merc.hp = 1

			if merc.tier >= Run.grit_tier() and merc not in grit_used:
				grit_used.append(merc)
			else:
				grit_extra[merc] = int(grit_extra.get(merc, 0)) - 1
				if merc not in grit_used:
					grit_used.append(merc)
			message_label.text = (L.t("battle.msg.grit", { "text": message_label.text, "display_name": MercTypes.shown_name(merc.display_name) })).strip_edges()
			_log(L.t("battle.log.grit", { "display_name": MercTypes.shown_name(merc.display_name) }), "", true)
			_highlight("grit", merc)
			if Effects.enabled and fx != null:

				var grit_at: Vector2 = _view_of(merc).body.get_global_rect().position + Vector2(_view_of(merc).body.size.x / 2.0 + 64.0, 4.0)
				get_tree().create_timer(Effects.t(0.12)).timeout.connect(fx.float_text.bind(grit_at, L.t("cv.grit"), Color(1.0, 0.8, 0.35), 24))
			Guide.notice(self, "grit", {}, _view_of(merc))

	if rise_flags > 0:
		for merc in mercs:
			if rise_flags > 0 and merc.is_dead() and merc not in fallen and not merc.hit_at_one:
				merc.hp = 1
				rise_flags -= 1
				_path_rise(merc)
				message_label.text = (L.t("battle.msg.rise_flag", { "text": message_label.text, "display_name": MercTypes.shown_name(merc.display_name) })).strip_edges()
				_log(L.t("battle.log.rise_flag_saved", { "display_name": MercTypes.shown_name(merc.display_name) }), "", true)


	if contract.has("town_duel") or contract.get("safe_duel", false):
		for merc in mercs:
			if merc.is_dead() and merc not in fallen:
				merc.hp = 1
				duel_downed = true

	_unfallen_hold()

	if Supplies.stat("saw") > 0 and not Run.saw_used:
		for merc in mercs:
			if merc.is_dead() and merc not in fallen:
				merc.hp = 1
				Run.saw_used = true
				message_label.text = (L.t("battle.msg.saw", { "text": message_label.text, "display_name": MercTypes.shown_name(merc.display_name) })).strip_edges()
				if Effects.enabled:
					fx.banner(L.t("battle.fx.saw"), Color(0.75, 0.45, 0.95), 32, 0.2, 1.2)
				if supply_row != null:
					Supplies.fill_row(supply_row, 20)
				break

	_necro_possess_490()

	var newly_defeated: Array[Enemy] = []
	for enemy in enemies:

		if enemy.hostage:
			if enemy.is_dead() and not enemy.fled and not hostage_lost:
				hostage_lost = true
				message_label.text = (L.t("battle.msg.hostage_fell", { "text": message_label.text })).strip_edges()
				_log(L.t("battle.log.hostage_fell"), "", true)
			continue

		if enemy.is_dead() and not enemy.fled and enemy not in defeated:
			newly_defeated.append(enemy)

			Records.note_kill(enemy.type_id)

			if enemy.faction == "cult":
				Run.cult_kills += 1
			killed_ids.append(enemy.type_id)
			Tally.note_kill(acting_merc, enemy)

			if enemy.is_elite():
				Run.elites_slain += 1

			if enemy.omen:
				enemy.omen = false
				var omen_line:= Omens.gain("elite")
				rest_lines.append(omen_line)
				_log(omen_line, "", true)
				if Effects.enabled:
					fx.banner(L.t("battle.fx.omen"), Omens.COLOR, 34, 0.2, 1.2)


			if enemy.is_elite() and Supplies.stat("elite_gold") > 0 and _once_supply("elite_gold"):
				Run.earn("chest", Supplies.stat("elite_gold"))
				_flash_supply("elite_gold")

			if Supplies.stat("head_block") > 0 and not enemy.surrendered and Supplies.counts_as_head(enemy, String(contract.get("boss", "")) in ["van", "mid", "final"]):
				Run.head_bag_heads += 1
				if supply_row != null:
					Supplies.fill_row(supply_row, 20)
				_flash_supply("head_block")
			turn_kills += 1

			_r502_on_kill(acting_merc)
			best_turn_kills = maxi(best_turn_kills, turn_kills)

			if acting_merc != null:
				if not deeds.has(acting_merc):
					deeds[acting_merc] = { "kills": [], "leader": false, "avenged": false, "turn": 0, "best_turn": 0 }
				var deed: Dictionary = deeds[acting_merc]
				acting_merc.kills += 1

				if acting_merc.weapon == Ev313.RUST_DAGGER and false:
					Run.dagger_bonus += 1
					_log(L.t("e313.log.dagger", { "name": MercTypes.shown_name(acting_merc.display_name), "n": Run.dagger_bonus }))

				if DragonEgg.is_dragon(acting_merc) and enemy.is_leader and contract.get("boss", "") == "final":
					Run.egg["slayer"] = true

				if Notables.stat(acting_merc, "dragon_slayer") > 0 and not acting_merc.proven and enemy.type_id in Notables.DRAGONS:
					_prove(acting_merc)

				if acting_merc.notable == "heinz" and enemy.type_id == "dr_head":
					heinz_true = true
					acting_merc.add_history("dragon_heads", 1)

				if turn_number <= 1:
					deed["first"] = true

				if enemy.is_leader:
					acting_merc.add_history("leaders", 1)

					if Notables.stat(acting_merc, "leader_proof") > 0 and not acting_merc.proven and int(acting_merc.history.get("leaders", 0)) >= Notables.stat(acting_merc, "leader_proof"):
						_prove(acting_merc)
				if enemy.is_elite():
					acting_merc.add_history("elites", 1)

					if Supplies.stat("elite_kill_hp_percent") > 0 and acting_merc.history.get("crown_hp", 0) < Supplies.CROWN_TAKER_LIMIT:
						acting_merc.add_history("crown_hp", 1)
						acting_merc.add_max_hp(Supplies.part(acting_merc.max_hp, Supplies.stat("elite_kill_hp_percent")))
						_flash_supply("elite_kill_hp_percent")
				deed["kills"].append(enemy.type_id)
				deed["leader"] = deed["leader"] or enemy.is_leader
				deed["avenged"] = deed["avenged"] or enemy in killers
				deed["turn"] += 1
				deed["best_turn"] = maxi(deed["best_turn"], deed["turn"])

				_note_kill_deed(acting_merc, enemy, deed)

				Hearth.note_kill(acting_merc, enemy.display_name, (3 if String(contract.get("boss", "")) != "" else 2) if enemy.is_leader else (1 if enemy.is_elite() else 0))

			if not enemy.revenant.is_empty():
				rest_lines.append(L.t("battle.msg.rested", { "revenant": MercTypes.shown_name(enemy.revenant["name"]) }))
				rest_lines.append_array(Records.rest_grave(enemy.revenant))
				message_label.text = (L.t("battle.msg.rested_more", { "text": message_label.text, "revenant": MercTypes.shown_name(enemy.revenant["name"]) })).strip_edges()

			if enemy.stolen > 0:
				Run.gold += enemy.stolen
				message_label.text = (L.t("battle.msg.gold_back", { "text": message_label.text, "stolen": enemy.stolen })).strip_edges()
				enemy.stolen = 0
			if not enemy.stolen_cargo.is_empty():

				for taken_back in enemy.stolen_cargo:
					if taken_back.get("id", "") == Quests.PARCEL:
						Quests.parcel_back(taken_back)
					else:
						Run.cargo.append(taken_back)
				message_label.text = (L.t("battle.msg.cargo_back", { "text": message_label.text })).strip_edges()
				enemy.stolen_cargo = []

			var last: Dictionary = enemy.traits.get("death", {})
			for id in last.get("all_statuses", {}):
				for merc in _living_mercs():
					merc.add_status(id, last["all_statuses"][id])
			for id in last.get("allies_statuses", {}):
				for ally in _living_enemies():
					ally.add_status(id, last["allies_statuses"][id])

			if enemy.traits.get("rise", false) and not enemy.risen:
				enemy.will_rise = true
	if not newly_defeated.is_empty():
		defeated.append_array(newly_defeated)
		last_defeated = newly_defeated

		Chatter.foes_down(self, newly_defeated)

		_collector_on_falls(newly_defeated)
		if Effects.enabled:

			var last_fall: bool = newly_defeated.any(func(one): return one.is_leader) or _living_enemies().is_empty()
			if last_fall:
				_play_sound("fx_fall", BOSS_FALL_PITCH, BOSS_FALL_DB)
			else:
				_play_sound("fx_fall", 1.15)
	var newly_fallen: Array[Merc] = []
	for merc in mercs:

		if merc.escort:
			if merc.is_dead() and not escort_lost:
				escort_lost = true
				message_label.text = (L.t("battle.msg.client_fell", { "text": message_label.text })).strip_edges()
				_log(L.t("battle.log.client_fell"), "", true)
			continue
		if merc.is_dead() and merc not in fallen:
			newly_fallen.append(merc)
	if not newly_fallen.is_empty():
		var selected: CardInstance = hand[selected_card] if selected_card >= 0 else null
		var names: PackedStringArray = []

		if acting_enemy != null and acting_enemy not in killers:
			killers.append(acting_enemy)
		for merc in newly_fallen:
			fallen.append(merc)
			Supplies.fallen_now = fallen.size()

			if supply_row != null and (Supplies.stat("damage_percent") > 0 or Supplies.stat("empty_slot_damage_percent") > 0):
				Supplies.fill_row(supply_row, 20)

			if merc.slain_by == "" and acting_enemy != null:
				merc.slain_by = acting_enemy.type_id
			Tally.entry(merc)
			names.append(MercTypes.shown_name(merc.display_name))

			_gear_on_ally_fall(merc)

			Deeds.note(Deeds.FALLEN, merc, acting_enemy.display_name if acting_enemy != null else "")

			if Notables.has(merc.notable):
				Notables.speak(self, merc, "fall")
				if merc.notable not in Run.notables_fallen:
					Run.notables_fallen.append(merc.notable)
					Records.note_notable(merc.notable, "fallen")

			for pile in [hand, draw_pile, discard_pile]:
				for i in range(pile.size() - 1, -1, -1):
					if pile[i].owner == merc:

						if pile == hand and Effects.enabled:
							fx._burst("shard", _hand_card_center(i), Color(0.9, 0.35, 0.3), 10, 70.0, 0.45)
						pile.remove_at(i)
			if Effects.enabled:

				fx.banner(L.t("battle.fx.merc_fell", { "display_name": MercTypes.shown_name(merc.display_name) }), Color(1.0, 0.4, 0.35), 34, 0.2, 1.0)
				_play_sound("fx_fall", 0.8)

		_fall_slow_motion()

		for merc in _living_mercs():
			Notables.speak(self, merc, "ally_fall")

		Chatter.mercs_down(self, newly_fallen)

		_notables_on_fall(newly_fallen)

		if Supplies.stat("fall_strength") > 0:
			var rang:= false
			for fallen_merc in newly_fallen:
				var bell:= Merc.fall_amount(Supplies.stat("fall_strength"), fallen_merc)
				if bell <= 0:
					continue
				rang = true
				for merc in _living_mercs():
					merc.add_status("strength", bell)
				_log(L.t("battle.log.fall_strength", { "_fallen_label": _fallen_label(fallen_merc), "bell": bell, "join": L.t("battle.sep.dot").join(Run.supplies.filter(func(id): return Supplies.SUPPLIES.get(id, {}).has("fall_strength")).map(func(id): return Supplies.supply_name(id))) }))
			if rang:
				_flash_supply("fall_strength")


		for fallen_merc in newly_fallen:
			for merc in _living_mercs():
				for trait_key in merc.traits:
					var gained: Dictionary = Traits.TRAITS[trait_key].get("ally_fall_statuses", {})
					var scaled: bool = Traits.TRAITS[trait_key].get("good", false)
					for id in gained:
						var amount: int = Merc.fall_amount(gained[id], fallen_merc) if scaled else int(gained[id])
						if amount <= 0:
							continue
						merc.add_status(id, amount)
						if scaled:
							_log(L.t("battle.log.fall_trait", { "_fallen_label": _fallen_label(fallen_merc), "display_name": MercTypes.shown_name(merc.display_name), "display_name3": Status.display_name(id), "amount": amount, "trait_name": Traits.trait_name(trait_key) }))

		for vow_name in Vows.break_vow("no_deaths"):
			message_label.text = (L.t("battle.msg.oath_broken", { "text": message_label.text, "vow_name": vow_name })).strip_edges()
			if Effects.enabled:
				fx.banner(L.t("battle.fx.oath_broken"), Color(0.75, 0.6, 0.9), 30, 1.3, 1.2)

		selected_card = hand.find(selected) if selected != null else -1

		var reordered:= _living_mercs()
		reordered.append_array(fallen)

		for merc in mercs:
			if merc.escort and merc.is_dead():
				reordered.append(merc)
		mercs = reordered
		_sync_party()
		message_label.text = (L.t("battle.msg.fell", { "text": message_label.text, "join": L.t("battle.sep.comma").join(names) })).strip_edges()

	_necro_deaths_470(newly_defeated, newly_fallen)

	_necro_after_deaths_490(newly_defeated, newly_fallen)

	_refresh_gear_armor()

	_notables_flee()

	_collector_check_rage()

	Chatter.check_hp(self)

	keg_line_mark()
	_check_battle_end()



const ALBRECHT:= "albrecht"
const ALBRECHT_OPEN:= "res://images/albrecht_open.png"
const ALBRECHT_GLOW:= "res://images/albrecht_glow.png"

const COLLECTOR_ARMOR_PER_ACT:= 3

const COLLECTOR_RAGE_DAMAGE:= 6

const COLLECTOR_GRUDGE_STRENGTH:= 2

const COLLECTOR_AGAIN_HIT:= 2
const COLLECTOR_COLOR:= Color(0.88, 0.72, 0.29)

var collector_rage:= false
var collector_spared:= false



func collector_boss() -> Enemy:
	if not contract.get("collector", false):
		return null
	for enemy in enemies:
		if enemy.type_id == ALBRECHT and enemy.is_leader:
			return enemy
	return null



func collector_guards() -> Array:
	var boss:= collector_boss()
	return enemies.filter(func(enemy): return enemy != boss and not enemy.hostage)



func collector_again() -> int:
	return maxi(int(contract.get("collector_visit", 1)) - 1, 0)



func _setup_collector() -> void:
	collector_rage = false
	collector_spared = false
	var boss:= collector_boss()
	if boss == null:
		return

	boss.armor = int(EnemyTypes.TYPES[ALBRECHT].get("armor", 0)) + COLLECTOR_ARMOR_PER_ACT * clampi(Run.act, 0, 3)
	boss.base_armor = boss.armor
	var again:= collector_again()
	if again > 0:
		for enemy in enemies:
			if enemy.hostage:
				continue
			enemy.bonus_damage += COLLECTOR_AGAIN_HIT * again
			if enemy != boss:
				enemy.max_hp = (enemy.max_hp * (100 + Events.COLLECTOR_AGAIN_HP_PERCENT * again) + 99) / 100
				enemy.hp = enemy.max_hp
	Records.note_foe(ALBRECHT, "met")



func _albrecht_say(key: String) -> void:
	var boss:= collector_boss()
	var picture: Texture2D = boss.image if boss != null else load(EnemyTypes.TYPES[ALBRECHT]["image"])
	Notables.say(self, picture, EnemyTypes.type_name(ALBRECHT), L.t(key))


func _collector_start() -> void:
	var boss:= collector_boss()
	if boss == null:
		return
	var again:= collector_again()
	_albrecht_say("albrecht.line.again" if again > 0 else "albrecht.line.start")
	if again > 0:
		_log(L.t("albrecht.log.again", { "name": boss.display_name, "hp": Events.COLLECTOR_AGAIN_HP_PERCENT * again, "n": COLLECTOR_AGAIN_HIT * again }), "", true)



func _collector_interest(enemy: Enemy, amount: int) -> void:
	if amount <= 0:
		return
	Run.gold -= amount
	_log(L.t("albrecht.log.interest", { "n": amount, "gold": Run.gold_text() }))
	if Effects.enabled:
		fx.banner(L.t("albrecht.fx.interest", { "n": amount }), COLLECTOR_COLOR, 26, 0.1, 0.6)
	_albrecht_ledger(enemy, true)



func _albrecht_ledger(enemy: Enemy, glow: bool) -> void:
	if not Effects.enabled or enemy == null or enemy.is_dead():
		return
	var view:= _view_of(enemy)
	if view == null or view.body == null:
		return
	var shut: Texture2D = enemy.image
	var opened: Texture2D = load(ALBRECHT_GLOW if glow else ALBRECHT_OPEN)
	view.body.texture = opened
	get_tree().create_timer(0.9 if glow else 0.45).timeout.connect(func():
		if is_instance_valid(view) and view.body != null and view.body.texture == opened:
			view.body.texture = shut)



func _collector_on_falls(fallen_now: Array) -> void:
	var boss:= collector_boss()
	if boss == null:
		return
	if boss in fallen_now and not boss.fled:
		_albrecht_say("albrecht.line.fall")
		return
	if boss.is_dead():
		return
	var guards: int = fallen_now.filter(func(enemy): return enemy != boss and not enemy.hostage).size()
	if guards > 0:
		boss.add_status("strength", COLLECTOR_GRUDGE_STRENGTH * guards)
		_log(L.t("albrecht.log.grudge", { "name": boss.display_name, "n": COLLECTOR_GRUDGE_STRENGTH * guards }))
		if Effects.enabled:
			fx.rally([_view_of(boss)], Color(1.0, 0.6, 0.5))



func _collector_check_rage() -> void:
	var boss:= collector_boss()
	if boss == null or collector_rage or boss.is_dead() or boss.hp * 2 >= boss.max_hp:
		return
	collector_rage = true
	boss.bonus_damage += COLLECTOR_RAGE_DAMAGE
	_albrecht_say("albrecht.line.half")
	_log(L.t("albrecht.log.rage", { "name": boss.display_name, "n": COLLECTOR_RAGE_DAMAGE }), "", true)
	if Effects.enabled:
		fx.banner(L.t("albrecht.fx.rage"), Color(0.95, 0.35, 0.3), 32, 0.2, 1.0)




func _collector_spare() -> bool:
	var boss:= collector_boss()
	if boss == null or boss.is_dead() or battle_over:
		return false
	if not collector_guards().all(func(enemy): return enemy.is_dead()):
		return false
	var lutz: Merc = null
	for merc in mercs:
		if merc.notable == "lutz":
			lutz = merc
			break
	if lutz == null:
		return false
	collector_spared = true
	_albrecht_say("albrecht.line.spare_1")
	if not lutz.is_dead():
		Notables.say(self, lutz.image, lutz.called(), L.t("albrecht.line.spare_lutz"))
	_albrecht_say("albrecht.line.spare_2")
	_albrecht_ledger(boss, false)

	var view:= _view_of(boss)
	if Effects.enabled and view != null:
		fx.banner(L.t("albrecht.fx.spared"), COLLECTOR_COLOR, 30, 0.3, 1.2)
		var tween:= view.create_tween()
		tween.tween_interval(1.2)
		tween.tween_property(view, "modulate:a", 0.0, 0.8)
		await get_tree().create_timer(2.2).timeout
	boss.fled = true
	boss.hp = 0
	enemy_skip_notes[boss] = L.t("battle.skip.fled")
	message_label.text = L.t("albrecht.log.spared", { "name": boss.display_name })
	_log(message_label.text, "", true)
	_resolve_deaths()
	_refresh_ui()
	if not battle_over:
		_check_battle_end()
	return battle_over





var ilse_parley:= false
var heinz_true:= false

const OLD_DRAGON:= ["dr_head", "dr_body", "dr_tail"]



func _party_notable(id: String) -> Merc:
	for merc in party + mercs:
		if merc != null and merc.notable == id and not merc.is_dead():
			return merc
	return null


func _scenes_444_start() -> void:
	ilse_parley = false
	heinz_true = false

	var heinz:= _party_notable("heinz")
	if heinz != null and heinz in mercs and _living_enemies().any(func(enemy): return enemy.type_id in OLD_DRAGON):
		Notables.say(self, heinz.image, heinz.called(), L.t("n444.c.heinz.0"))
		Notables.say(self, null, L.t("n444.speaker.crew"), L.t("n444.c.heinz.1"))
		Notables.say(self, heinz.image, heinz.called(), L.t("n444.c.heinz.2"))
		_log(L.t("n444.c.heinz.log", { "name": heinz.called() }), "", true)

	var gottfried:= _party_notable("gottfried")
	if is_duel() and gottfried != null and not enemies.is_empty() and not enemies[0].pattern.is_empty():
		var foe: Enemy = enemies[0]
		var steps: PackedStringArray = []
		for k in 2:
			steps.append(_action_words(foe.pattern[(foe.turn_index + k + 1) % foe.pattern.size()]))
		var said:= L.t("n444.c.gottfried.line", { "a": steps[0], "b": steps[1] })
		Notables.say(self, gottfried.image, gottfried.called(), said)
		_log(L.t("n444.c.gottfried.log", { "name": gottfried.called(), "text": said }), "", true)



func _action_words(action: Dictionary) -> String:
	var label: String = action.get("label", "")
	if label != "" and L.has(label):
		return L.t(label)
	return L.t("battle.sep.comma").join(EnemyTypes.describe_action(action))




func _ilse_parley() -> bool:
	if ilse_parley or battle_over or String(contract.get("boss", "")) not in ["van", "mid"]:
		return false
	var ilse:= _party_notable("ilse")
	if ilse == null:
		return false
	var foes: Array = _living_enemies().filter(func(enemy): return not enemy.hostage)
	if foes.size() != 1 or not foes[0].is_leader or foes[0].faction != "black_banner":
		return false
	if enemies.filter(func(enemy): return not enemy.hostage).size() < 2:
		return false
	var boss: Enemy = foes[0]
	ilse_parley = true
	Notables.say(self, boss.image, boss.display_name, L.t("n444.c.ilse.0"))
	Notables.say(self, ilse.image, ilse.called(), L.t("n444.c.ilse.1"))
	Notables.say(self, boss.image, boss.display_name, L.t("n444.c.ilse.2"))
	var view:= _view_of(boss)
	if Effects.enabled and view != null:
		fx.banner(L.t("n444.c.ilse.banner"), Color(0.75, 0.75, 0.8), 30, 0.3, 1.2)
		var tween:= view.create_tween()
		tween.tween_interval(1.2)
		tween.tween_property(view, "modulate:a", 0.0, 0.8)
		await get_tree().create_timer(2.2).timeout
	boss.fled = true
	boss.hp = 0
	enemy_skip_notes[boss] = L.t("battle.skip.fled")
	message_label.text = Notables.rename_in(L.t("n444.c.ilse.log", { "name": boss.display_name }), party)
	_log(message_label.text, "", true)
	_resolve_deaths()
	_refresh_ui()
	if not battle_over:
		_check_battle_end()
	return battle_over





var played_this_turn: Array = []



func _setup_tricks() -> void:
	if not BossTricks.enabled or not (contract.has("boss") and contract.get("encounter", []) == encounter):
		return
	for leader in enemies:
		if not leader.is_leader:
			continue
		var trick: Array = BossTricks.for_leader(leader.type_id, contract)
		if trick.is_empty():
			continue
		leader.trick = trick[0]
		leader.trick_light = trick[1]
		match leader.trick:
			"hide":
				leader.trick_count = BossTricks.pick_number(leader.trick_light, BossTricks.HIDE_HITS)
			"undying":
				leader.trick_count = 1
			"scales":
				leader.trick_count = BossTricks.SCALES_LIGHT_TURNS if leader.trick_light else 0
		if BossTricks.KEEPER_TYPES.has(leader.trick):
			var keeper:= _pick_keeper(leader)
			if keeper != null:
				keeper.trick_role = leader.trick
				keeper.trick_leader_name = leader.display_name
				leader.trick_keeper_name = keeper.display_name
			else:
				leader.trick_off = true
	_update_floor()



func _pick_keeper(leader: Enemy) -> Enemy:
	var others: Array = enemies.filter(func(other): return other != leader and not other.is_dead())
	for other in others:
		if other.type_id == BossTricks.KEEPER_TYPES[leader.trick]:
			return other
	var best: Enemy = null
	for other in others:
		if best == null or other.max_hp > best.max_hp:
			best = other
	return best



func _keeper_alive(leader: Enemy) -> bool:
	return enemies.any(func(other): return other.trick_role == leader.trick and other.trick_leader_name == leader.display_name \
		and not other.is_dead() and not other.fled)



func _update_floor() -> void:
	for enemy in enemies:
		enemy.hp_floor = BossTricks.banner_floor(enemy) if enemy.trick == "banner" and not enemy.trick_off else 0



func _trick_halves(target: Enemy) -> bool:
	match target.trick:
		"hide":
			return target.trick_count > 0
		"scales":
			return not target.trick_off
	return false



func _trick_half_note(target: Enemy) -> String:
	if target.trick == "hide":
		return L.tn("battle.trick.times_left", int(target.trick_count), { "trick_count": target.trick_count })
	return L.t("battle.trick.first_turns", { "SCALES_LIGHT_TURNS": BossTricks.SCALES_LIGHT_TURNS }) if target.trick_light else L.t("battle.trick.until_head_tail")



func _trick_after_hit(target: Enemy) -> void:
	if target.trick == "hide" and target.trick_count > 0:
		target.trick_count -= 1
		if target.trick_count == 0:
			_trick_notice(target, L.t("battle.trick.hide_off"), L.t("battle.trick.hide_off_log", { "display_name": target.display_name }))



func _trick_checks() -> void:
	for enemy in enemies:
		if enemy.trick == "":
			continue

		if enemy.trick == "undying" and enemy.hp <= 0 and not enemy.fled and enemy.trick_count > 0 and enemy not in defeated \
		and enemies.any(func(other): return other != enemy and not other.is_dead() and not other.fled):
			enemy.trick_count -= 1
			enemy.hp = BossTricks.undying_hp(enemy)
			enemy.block = 0
			_trick_notice(enemy, L.t("battle.trick.rose"), L.t("battle.trick.rose_log", { "display_name": enemy.display_name, "hp": enemy.hp }))

		if enemy.floor_held > 0:
			enemy.floor_held = 0
			_trick_notice(enemy, L.t("battle.trick.banner"), L.t("battle.trick.banner_log", { "display_name": enemy.display_name, "trick_keeper_name": enemy.trick_keeper_name, "hp_floor": enemy.hp_floor }))

		if BossTricks.KEEPER_TYPES.has(enemy.trick) and not enemy.trick_off and not enemy.is_dead() and not _keeper_alive(enemy):
			enemy.trick_off = true
			if enemy.trick == "banner":
				_trick_notice(enemy, L.t("battle.trick.banner_fell"), L.t("battle.trick.banner_fell_log", { "trick_keeper_name": enemy.trick_keeper_name, "display_name": enemy.display_name }))
			else:
				_trick_notice(enemy, L.t("battle.trick.drums_stopped"), L.t("battle.trick.drums_stopped_log", { "trick_keeper_name": enemy.trick_keeper_name, "display_name": enemy.display_name }))

		if enemy.trick == "scales" and not enemy.trick_light and not enemy.trick_off and not enemy.is_dead() \
		and enemies.any(func(other): return other.type_id in ["dr_head", "dr_tail"] and (other.is_dead() or other.silenced)):
			enemy.trick_off = true
			_trick_notice(enemy, L.t("battle.trick.scales_off"), L.t("battle.trick.scales_off_log", { "display_name": enemy.display_name }))
	_update_floor()



func _trick_turn() -> void:
	for enemy in enemies:
		if enemy.trick == "scales" and enemy.trick_light and not enemy.trick_off:
			enemy.trick_count = maxi(BossTricks.SCALES_LIGHT_TURNS - turn_number + 1, 0)
			if enemy.trick_count <= 0:
				enemy.trick_off = true
				if not enemy.is_dead():
					_trick_notice(enemy, L.t("battle.trick.scales_off"), L.t("battle.trick.scales_off_turns", { "display_name": enemy.display_name, "SCALES_LIGHT_TURNS": BossTricks.SCALES_LIGHT_TURNS }))



func _trick_music(marshal: Enemy) -> void:
	if marshal.is_dead() or marshal.trick_off or not _keeper_alive(marshal):
		return
	var called:= _summon(BossTricks.MUSIC_CALLS.pick_random())
	if called == null:
		return
	_trick_notice(marshal, L.t("battle.trick.called"), L.t("battle.trick.called_log", { "display_name": marshal.display_name, "display_name2": called.display_name }))
	_refresh_ui()




func _mirror_mimic() -> void:
	var mirror_leader: Enemy = null
	for enemy in enemies:
		if enemy.trick == "mirror" and not enemy.is_dead():
			mirror_leader = enemy
	var chosen: CardData = null
	for card: CardData in played_this_turn:
		if not card.unplayable and (chosen == null or card.cost >= chosen.cost):
			chosen = card
	played_this_turn = []
	if mirror_leader == null or chosen == null:
		return
	var members: Array = _living_enemies().filter(func(enemy): return enemy.mirrored and not enemy.flinched and not enemy.asleep and not enemy.pinned)
	if members.is_empty():
		return
	var copier: Enemy = members[0]
	for member in members:
		if not member.is_leader:
			copier = member
			break
	copier.mimic_action = Mirror.action_from(chosen, copier.tier)
	_trick_notice(copier, L.t("battle.trick.copied"), L.t("battle.trick.copied_log", { "display_name": copier.display_name, "shown_name": chosen.shown_name() }))



func _trick_notice(enemy: Enemy, short: String, text: String) -> void:
	_log(text, "", true)
	if message_label != null:
		message_label.text = (L.t("battle.msg.trick_notice", { "text": message_label.text, "text2": text })).strip_edges()
	if Effects.enabled and fx != null and enemies.find(enemy) >= 0 and enemies.find(enemy) < enemy_views.size():
		fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 78), short, BossTricks.NOTICE_COLOR, 28)





func _ignores_block(card: CardData, user: Merc) -> bool:
	return card.ignore_block or (card.opening_unblockable and user != null and user not in battle_attackers)



func _twin_ready(user: Merc) -> bool:
	if user == null or last_card_user == null or last_card_user == user or not Notables.has(user.notable):
		return false
	return last_card_user.notable != "" and Notables.NOTABLES[user.notable].get("pair", "") == last_card_user.notable



func _notables_at_start() -> void:
	for merc in _living_mercs():

		if merc.oath_strength > 0:
			merc.add_status("strength", merc.oath_strength)
		var lullaby: int = Notables.stat(merc, "start_enemy_weak")
		if lullaby > 0:
			for enemy in _living_enemies():
				enemy.add_status("weak", lullaby)

		if Notables.stat(merc, "start_enemy_frail") > 0:
			for enemy in _living_enemies():
				enemy.add_status("frail", Notables.stat(merc, "start_enemy_frail"))

		if merc.fled_shame > 0:
			merc.add_status("strength", merc.fled_shame)
			merc.fled_shame = 0
		if merc.epithet == "half_twin" and Notables.stat(merc, "twin_strength") > 0:
			merc.add_status("strength", Notables.stat(merc, "twin_strength"))



func _notables_on_fall(newly_fallen: Array) -> void:

	for gone in newly_fallen:
		var kept:= Events.oath_fall(gone, party + fled_mercs)
		if kept != "":
			_log(kept)
	for merc in _living_mercs():
		if Notables.stat(merc, "ally_fall_strength") > 0 and merc not in mourned:

			var grief:= 0
			var mourned_one: Merc = null
			for gone in newly_fallen:
				var amount:= Merc.fall_amount(Notables.stat(merc, "ally_fall_strength"), gone)
				if amount > grief:
					grief = amount
					mourned_one = gone
			if grief <= 0:
				continue
			mourned.append(merc)
			merc.add_status("strength", grief)
			_log(L.t("battle.log.mourning", { "_fallen_label": _fallen_label(mourned_one), "display_name": MercTypes.shown_name(merc.display_name), "grief": grief }))
	for gone in newly_fallen:
		if not Notables.has(gone.notable) or not Notables.NOTABLES[gone.notable].has("pair"):
			continue
		for merc in party + fled_mercs:
			if merc != gone and not merc.is_dead() and merc.notable == Notables.NOTABLES[gone.notable]["pair"] and merc.epithet != "half_twin":

				if Notables.stat(merc, "twin_leave") > 0:
					if merc not in twins_leaving:
						twins_leaving.append(merc)
					continue

				merc.epithet = "half_twin"
				Run.named.append(merc.called())
				if merc in mercs:
					merc.add_status("strength", Notables.stat(merc, "twin_strength"))




func _notables_flee() -> void:
	if is_duel() or battle_over:
		return
	for merc in _living_mercs():
		var limit: int = Notables.stat(merc, "flee_below")
		if limit <= 0 or merc.hp * 100 >= merc.max_hp * limit or _living_mercs().size() <= 1:
			continue
		fled_mercs.append(merc)
		mercs.erase(merc)

		merc.fled_shame = Notables.stat(merc, "fled_strength")
		for pile in [hand, draw_pile, discard_pile]:
			for i in range(pile.size() - 1, -1, -1):
				if pile[i].owner == merc:
					pile.remove_at(i)
		selected_card = -1
		if merc_views.has(merc) and is_instance_valid(merc_views[merc]):
			merc_views[merc].hide()
		var said: String = Notables.line_of(merc, "flee")
		if said != "":
			Notables.say(self, merc.image, merc.called(), said)
		message_label.text = (L.t("battle.msg.fled_battle", { "text": message_label.text, "display_name": MercTypes.shown_name(merc.display_name) })).strip_edges()
		_log(L.t("battle.log.fled_battle", { "display_name": MercTypes.shown_name(merc.display_name) }))
		_sync_party()




func _prove(merc: Merc) -> void:
	merc.proven = true
	while merc.next_type() != "":
		merc._apply_type(merc.next_type())
	merc.rebuild()
	message_label.text = (L.t("battle.msg.proven", { "text": message_label.text, "called": merc.called() })).strip_edges()
	_log(L.t("battle.log.proven", { "called": merc.called() }))
	if Effects.enabled and fx != null:
		fx.banner(L.t("battle.fx.proven"), Color(1.0, 0.85, 0.3), 34, 0.3, 1.4)
	Notables.speak(self, merc, "promote")




const START_TRAP_CARD:= "res://cards/ent_jaws.tres"
const START_KEG_CARD:= "res://cards/enp_keg.tres"

const START_TRAP_STATUSES:= { "bind": 1 }

const CROWD_ENEMIES:= 3

var twins_leaving: Array = []

var benno_lifted:= 0

var keg_self_hurt_last:= 0



func _notables_at_start_410() -> void:
	for merc in _living_mercs():
		var traps: int = Notables.stat(merc, "start_traps")
		if traps > 0 and not _living_enemies().is_empty():
			var jaws:= (load(START_TRAP_CARD) as CardData).duplicate() as CardData
			jaws.source_path = START_TRAP_CARD
			jaws.trap_statuses = START_TRAP_STATUSES.duplicate()
			for i in traps:
				_set_trap_tile(i, jaws, merc, false)
			_log(L.t("n410.log.start_traps", { "name": MercTypes.shown_name(merc.display_name), "n": traps }))
		for i in Notables.stat(merc, "start_keg_card"):
			var keg:= (load(START_KEG_CARD) as CardData).duplicate() as CardData
			keg.source_path = START_KEG_CARD
			keg.cost = 0
			keg.exhaust = true
			var made:= CardInstance.new(keg, merc)
			if hand.size() >= MAX_HAND:
				discard_pile.append(made)
			else:
				hand.append(made)




func _notable_label_410(merc: Merc, drawback: bool = false) -> String:
	var label: String = L.t("battle.calc.signature", { "t": L.t(Notables.NOTABLES[merc.notable]["power"]) })
	return label + L.t("battle.calc.drawback") if drawback else label



func _notable_plus_410(attacker, target, steps) -> int:
	if not (attacker is Merc):
		return 0
	var amount:= 0
	if target is Enemy:
		for ally in _living_mercs():
			if ally != attacker and Notables.stat(ally, "party_faction_damage") > 0 and Notables.damage_against(ally, target) > 0:
				amount += _plus(steps, _notable_label_410(ally), Notables.stat(ally, "party_faction_damage"), true, L.t("n410.calc.party_faction", { "name": MercTypes.shown_name(ally.display_name) }))
				break
	if Notables.stat(attacker, "lutz_debt_damage") > 0:
		amount += _plus(steps, _notable_label_410(attacker), Notables.stat(attacker, "lutz_debt_damage"), Run.gold < 0, L.t("n410.calc.in_debt"))
	return amount



func _notable_times_410(attacker, target, card: CardData, steps) -> Array:
	var factors: Array = []
	if not (attacker is Merc) or not Notables.has(attacker.notable):
		return factors
	var merc: Merc = attacker

	if Notables.stat(merc, "proven_damage_percent") > 0 and merc.proven:
		factors.append(_times(steps, _notable_label_410(merc), Notables.stat(merc, "proven_damage_percent") / 100.0, true, L.t("n410.calc.proven")))
	if Notables.stat(merc, "unproven_damage_percent") > 0 and not merc.proven:
		factors.append(_times(steps, _notable_label_410(merc, true), Notables.stat(merc, "unproven_damage_percent") / 100.0, true, L.t("n410.calc.unproven")))
	if target is Enemy:

		if Notables.stat(merc, "off_faction_percent") > 0:
			factors.append(_times(steps, _notable_label_410(merc, true), Notables.stat(merc, "off_faction_percent") / 100.0, Notables.damage_against(merc, target) <= 0, L.t("n410.calc.off_faction")))

		if Notables.stat(merc, "other_damage_percent") > 0:
			factors.append(_times(steps, _notable_label_410(merc, true), Notables.stat(merc, "other_damage_percent") / 100.0, Notables.damage_against(merc, target) <= 0, L.t("n410.calc.not_undead")))

	if Notables.stat(merc, "twin_damage_percent") > 0:
		var pair: String = Notables.NOTABLES[merc.notable].get("pair", "")
		var both: bool = _living_mercs().any(func(one): return one != merc and one.notable == pair)
		factors.append(_times(steps, _notable_label_410(merc), Notables.stat(merc, "twin_damage_percent") / 100.0, both, L.t("n410.calc.both_twins")))

	if Notables.stat(merc, "solo_percent") > 0:
		factors.append(_times(steps, _notable_label_410(merc), Notables.stat(merc, "solo_percent") / 100.0, _living_enemies().size() == 1, L.t("r502.calc.solo")))

	if Notables.stat(merc, "crowd_damage_percent") > 0:
		factors.append(_times(steps, _notable_label_410(merc, true), Notables.stat(merc, "crowd_damage_percent") / 100.0, _living_enemies().size() >= CROWD_ENEMIES, L.t("n410.calc.crowd")))

	if card != null and card.damage > 0 and target is Enemy and Notables.stat(merc, "behind_percent") > 0:
		var behind: bool = behind_on(merc, target)
		factors.append(_times(steps, _notable_label_410(merc), Notables.stat(merc, "behind_percent") / 100.0, behind, L.t("battle.calc.behind")))
		if Notables.stat(merc, "front_percent") > 0:
			factors.append(_times(steps, _notable_label_410(merc, true), Notables.stat(merc, "front_percent") / 100.0, not behind, L.t("n410.calc.not_behind")))
	return factors



func notable_hurt_410(target: Merc) -> float:
	var factor:= 1.0
	if target == null or not Notables.has(target.notable):
		return factor
	if Notables.stat(target, "crowd_hurt_percent") > 0 and _living_enemies().size() >= CROWD_ENEMIES:
		factor *= Notables.stat(target, "crowd_hurt_percent") / 100.0
	if Notables.stat(target, "unhidden_hurt_percent") > 0 and target.get_status("hide") <= 0:
		factor *= Notables.stat(target, "unhidden_hurt_percent") / 100.0
	return factor



func keg_percent_410(user: Merc, n: int) -> int:
	if user == null or n <= 0 or Notables.stat(user, "keg_percent") <= 0:
		return n
	return roundi(n * Notables.stat(user, "keg_percent") / 100.0)



func _keg_self_hurt_410(keg: Dictionary) -> void:
	var owner = keg.get("owner")
	if not (owner is Merc) or owner.is_dead() or Notables.stat(owner, "keg_self_damage") <= 0:
		return
	var burned: int = owner.take_damage(Notables.stat(owner, "keg_self_damage"))
	keg_self_hurt_last = burned
	_log(L.t("n410.log.keg_self", { "name": MercTypes.shown_name(owner.display_name), "n": burned }))
	if Effects.enabled and fx != null and merc_views.has(owner):
		fx.float_text(merc_views[owner].body.get_global_rect().get_center() - Vector2(0, 20), str(burned), Effects.FIRE_COLOR, 24)



func _twins_leave_410() -> PackedStringArray:
	var lines: PackedStringArray = []
	for merc in twins_leaving:
		if merc.is_dead() or merc not in party or party.size() <= 1:
			continue
		var key: String = "n410.twin_leave.%s" % merc.notable
		Notables.say(self, merc.image, merc.called(), L.t(key))
		for slot in [Equipment.WEAPON, Equipment.ARMOR]:
			var previous_heir = Heirlooms.of_merc(merc, slot)
			var id: String = merc.unequip(slot)
			if id != "":
				Heirlooms.on_unequip(merc, previous_heir, slot)
				Repair.stash_put(id, merc.last_wear if slot == Equipment.ARMOR else 0)
		Tally.note_left(merc)
		party.erase(merc)
		Run.eligible.erase(merc)
		lines.append(L.t("n410.after.twin_left", { "name": merc.called() }))
	twins_leaving.clear()
	return lines




func _pass_afflictions(merc: Merc) -> PackedStringArray:
	var lines: PackedStringArray = []
	for affliction in merc.afflictions.duplicate():
		affliction["battles"] -= 1
		if affliction["battles"] > 0:
			continue
		merc.afflictions.erase(affliction)
		if not affliction.get("fever", false):
			continue
		var gain: String = Events.FEVER_TRAIT
		if gain in merc.traits or (merc.traits.size() >= 3 and Events.first_bad_trait(merc) == ""):
			merc.add_max_hp(Events.FEVER_HP)
			lines.append(L.t("battle.after.fever_hp", { "display_name": MercTypes.shown_name(merc.display_name), "FEVER_HP": Events.FEVER_HP }))
			continue
		if merc.traits.size() >= 3:
			merc.remove_trait(Events.first_bad_trait(merc))
		merc.set_trait(gain)
		lines.append(L.t("battle.after.fever_trait", { "display_name": MercTypes.shown_name(merc.display_name), "trait_name": Traits.trait_name(gain) }))
	return lines


func _old_comrades() -> void:
	if battle_over:
		return
	message_label.text = L.t("battle.msg.old_comrades")
	_log(message_label.text, "", true)
	if Effects.enabled and fx != null:
		fx.banner(L.t("battle.fx.old_comrades"), Color(0.85, 0.75, 0.6), 34, 0.3, 0.8)





func _hidden_origin_spoils() -> PackedStringArray:
	var lines: PackedStringArray = []
	if contract.get("pursuer", false):
		var gear: String = Equipment.roll_quality(Equipment.FINE if randi() % 100 < 70 else Equipment.RELIC)
		if gear == "":
			gear = Equipment.roll_quality(Equipment.FINE)
		if gear != "":
			Run.stash.append(gear)
			Records.note_relic(gear)
			lines.append(L.t("battle.after.pursuer_gear", { "item_name": Equipment.item_name(gear) }))

	if Origins.stat(Run.origin, "raise_dead", 0) > 0 and not Vows.active("no_refill"):

		Run.raisable = []
		for enemy in defeated:

			if DeadBand.is_raisable(enemy, _boss_head(enemy), party) and enemy not in kin_swallowed:
				var raise_entry:= DeadBand.entry_of(enemy)
				if raise_entry["kind"] == "wyvern" and Run.raisable.any(func(one): return String(one.get("kind", "")) == "wyvern"):
					continue
				Run.raisable.append(raise_entry)
		Run.raise_left = DeadBand.raise_count(party) if not Run.raisable.is_empty() else 0
		if not Run.raisable.is_empty():
			lines.append(L.t("dead452.after", { "n": Run.raise_left }))

	lines.append_array(_necro_after_win_470())
	if contract.get("loan_collector", false):
		Run.loan_overdue = false
		var taken: Merc = null
		for merc in party:
			if merc not in fallen and not merc.keystone and (taken == null or merc.tier > taken.tier):
				taken = merc
		if taken != null and party.size() > 1:
			party.erase(taken)
			lines.append(L.t("battle.after.taken_for_debt", { "display_name": MercTypes.shown_name(taken.display_name) }))
	return lines



func _fittings_of_fallen(merc: Merc) -> PackedStringArray:
	var lines: PackedStringArray = []
	for pair in merc.fitted_cards():

		if Supplies.stat("keep_fittings") > 0 and (pair[1] != "keepsake_cord" or not KEEPSAKE_PASSES):
			Run.fittings.append(pair[1])
			lines.append(L.t("battle.after.keepsake_box", { "fitting_name": Fittings.fitting_name(pair[1]), "display_name": MercTypes.shown_name(merc.display_name), "pair": pair[0] }))
		else:
			lines.append(L.t("battle.after.fitting_lost", { "fitting_name": Fittings.fitting_name(pair[1]), "display_name": MercTypes.shown_name(merc.display_name), "pair": pair[0] }))
	merc.fittings = {}
	return lines



func _flash_supply(key: String) -> void:
	Supplies.flash(supply_row, Supplies.holder(key))

	if Supplies.holder(key) != "":
		_log(L.t("battle.log.supply_worked", { "supply_name": Supplies.supply_name(Supplies.holder(key)) }), Supplies.text_of(Supplies.holder(key)))





func _log(text: String, detail: String = "", strong: bool = false) -> void:
	battle_log.add(turn_number, enemy_phase, text, detail, strong)



func _snap() -> Dictionary:
	var shot:= {}
	for who in mercs:
		shot[who] = [who.hp, who.block, who.armor, who.statuses.duplicate()]
	for who in enemies:
		shot[who] = [who.hp, who.block, who.armor, who.statuses.duplicate()]
	return shot




func _changes(before: Dictionary) -> Array:
	var lines: PackedStringArray = []
	var merc_fell:= false
	for who in before:
		if not is_instance_valid(who):
			continue
		var was: Array = before[who]
		var parts: PackedStringArray = []
		for entry in [[L.t("battle.change.block"), who.block - was[1]], [L.t("battle.change.armor"), who.armor - was[2]], ["HP", who.hp - was[0]]]:
			if entry[1] != 0:
				parts.append("%s %s%d" % [entry[0], L.t("battle.change.plus") if entry[1] > 0 else "−", absi(entry[1])])
		for id in who.statuses:
			var gained: int = who.statuses[id] - was[3].get(id, 0)
			if gained != 0:
				parts.append("%s %s%d" % [Status.display_name(id), L.t("battle.change.plus") if gained > 0 else "−", absi(gained)])
		for id in was[3]:
			if not who.statuses.has(id):
				parts.append(L.t("battle.change.gone", { "display_name": Status.display_name(id) }))
		if who is Enemy and who.silenced and was[0] > 1:
			parts.append(L.t("battle.change.silenced"))
		elif who.hp <= 0 and was[0] > 0:
			parts.append(L.t("battle.change.fell"))
			merc_fell = merc_fell or who is Merc
		if not parts.is_empty():
			lines.append("%s: %s" % [MercTypes.shown_name(who.display_name), L.t("battle.sep.comma").join(parts)])
	return [lines, merc_fell]



func _log_changes(text: String, before: Dictionary, note: String = "") -> void:
	var found:= _changes(before)
	var lines: PackedStringArray = found[0]
	var summary: String = L.t("battle.sep.slash").join(lines) if lines.size() <= 2 else L.t("battle.log.and_more", { "lines": lines[0], "v2": lines.size() - 1 })
	var detail: PackedStringArray = lines.duplicate()
	if note != "":
		detail.append(note)
	_log(text if summary == "" else L.t("battle.log.arrow", { "text": text, "summary": summary }), "\n".join(detail) if lines.size() > 2 or note != "" else "", found[1])



func open_log() -> Control:
	return battle_log.open(self)



func _fallen_keystone() -> Merc:
	for merc in mercs:
		if merc.keystone and merc.is_dead():
			return merc
	return null



func _leader_fallen() -> bool:
	for enemy in enemies:
		if enemy.is_leader and enemy.is_dead():
			return true
	return false


func _check_battle_end() -> void:
	if battle_over:
		return


	if _crew().is_empty() or _fallen_keystone() != null or duel_downed:
		_finish_battle(false)
	elif _living_enemies().is_empty() or _leader_fallen():
		if contract.get("gate", "") == "serpent" and not belly:


			if not belly_pending:
				belly_pending = true
				input_locked = true

				_swallow_then_belly.call_deferred()
		else:

			if belly and core_killer_name == "":
				core_killer = acting_merc
			_finish_battle(true)
	elif not belly and not belly_pending and Surrender.should_surrender(_living_enemies()):

		_begin_surrender(_living_enemies()[0])






var swallow_layer: Control = null
var swallow_tween: Tween = null

var swallow_wait:= {}


func _swallow_then_belly() -> void:
	if battle_over or belly:
		return
	if Effects.enabled and fx != null and is_inside_tree():
		await _play_swallow()
	if battle_over or belly:
		return
	_enter_belly()
	if Effects.enabled and is_inside_tree():
		_belly_fade_in()





func _play_swallow() -> void:
	var layer:= Control.new()
	layer.name = "SwallowLayer"
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.z_index = 45
	add_child(layer)
	swallow_layer = layer
	var screen: Vector2 = size if size.x > 0 else Vector2(1280, 720)

	var cover:= UI.make_background(scenery_id())
	cover.name = "SwallowCover"
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.modulate.a = 0.0
	layer.add_child(cover)

	var part_copies: Array = []
	for view in enemy_views:
		if not is_instance_valid(view) or not view.visible or view.body == null:
			continue
		var part_copy:= _swallow_copy(view)
		layer.add_child(part_copy)
		part_copies.append(part_copy)

	var shade:= ColorRect.new()
	shade.color = Color(0, 0, 0, 0)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(shade)

	var copies: Array = []
	for merc in _living_mercs():
		var view:= _view_of(merc)
		if view == null or view.body == null:
			continue
		var copy:= _swallow_copy(view)
		layer.add_child(copy)
		copies.append(copy)
		view.modulate.a = 0.0

	var upper_texture: Texture2D = load(SWALLOW_PARTS["upper"])
	var art_size: Vector2 = upper_texture.get_size()
	var head:= Control.new()
	head.name = "SwallowHead"
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.size = Vector2(screen.y * 0.8 * art_size.x / art_size.y, screen.y * 0.8)

	head.pivot_offset = Vector2(head.size.x, head.size.y * 0.5)
	layer.add_child(head)
	var hinge:= Vector2(head.size.x * SWALLOW_HINGE.x, head.size.y * SWALLOW_HINGE.y)
	var maw:= _swallow_piece("Maw", SWALLOW_PARTS["maw"], head.size, hinge)
	maw.scale = Vector2(1.0, 0.05)
	maw.modulate.a = 0.0
	head.add_child(maw)
	var lower:= _swallow_piece("LowerJaw", SWALLOW_PARTS["lower"], head.size, hinge)
	head.add_child(lower)
	var upper:= _swallow_piece("UpperJaw", SWALLOW_PARTS["upper"], head.size, hinge)
	head.add_child(upper)
	var eye:= _swallow_piece("Eye", SWALLOW_PARTS["eye"], head.size, hinge)
	eye.position = Vector2.ZERO
	upper.add_child(eye)

	var rest_at:= Vector2(screen.x - head.size.x * 0.86, -head.size.y * 0.02)
	head.position = Vector2(screen.x - head.size.x * 0.4, screen.y * 0.55)
	head.scale = Vector2(0.55, 0.55)
	head.modulate = Color(0.55, 0.55, 0.6)

	var dark:= ColorRect.new()
	dark.color = Color(0, 0, 0, 0)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(dark)

	var tween:= create_tween()
	swallow_tween = tween

	tween.tween_property(cover, "modulate:a", 1.0, Effects.t(0.25))

	tween.tween_callback(func():
		fx.shake(18.0)
		_play_sound("heavy_attack", 0.6))
	for part_copy in part_copies:

		tween.parallel().tween_property(part_copy, "modulate", Color(0.4, 0.4, 0.45, 0.0), Effects.t(0.8))
		tween.parallel().tween_property(part_copy, "position:y", part_copy.position.y + 26.0, Effects.t(0.8)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(Effects.t(0.2))

	tween.tween_property(head, "position", rest_at, Effects.t(1.0)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(head, "scale", Vector2.ONE, Effects.t(1.0)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(head, "modulate", Color.WHITE, Effects.t(1.0))
	tween.parallel().tween_property(shade, "color", Color(0, 0, 0, 0.55), Effects.t(1.0))
	tween.tween_callback(func(): fx.shake(8.0))

	tween.tween_property(upper, "rotation", deg_to_rad(16.0), Effects.t(0.6)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(lower, "rotation", deg_to_rad(-20.0), Effects.t(0.6)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(maw, "scale:y", 1.0, Effects.t(0.6)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(maw, "modulate:a", 1.0, Effects.t(0.2))
	tween.parallel().tween_property(eye, "modulate", Color(1.5, 1.4, 0.8), Effects.t(0.6))


	var lunge:= Vector2(0, screen.y * 0.1)
	var lunge_scale:= 1.35
	var mouth_point: Vector2 = rest_at + lunge + head.pivot_offset + (Vector2(head.size.x * 0.25, hinge.y) - head.pivot_offset) * lunge_scale
	tween.tween_property(head, "position", rest_at + lunge, Effects.t(0.9)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(head, "scale", Vector2(lunge_scale, lunge_scale), Effects.t(0.9)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for copy in copies:
		var target: Vector2 = mouth_point - copy.size / 2
		tween.parallel().tween_property(copy, "position", target, Effects.t(0.9)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(copy, "scale", Vector2(0.15, 0.15), Effects.t(0.9))
		tween.parallel().tween_property(copy, "modulate:a", 0.0, Effects.t(0.9)).set_ease(Tween.EASE_IN)
	tween.tween_property(upper, "rotation", 0.0, Effects.t(0.3)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(lower, "rotation", 0.0, Effects.t(0.3)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(maw, "scale:y", 0.05, Effects.t(0.3)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		maw.modulate.a = 0.0
		fx.shake(14.0)
		_play_sound("heavy_attack", 0.5))

	tween.tween_property(dark, "color", Color(0, 0, 0, 1), Effects.t(0.35))
	for beat in 3:
		tween.tween_callback(func(): _play_sound("hurt", 0.45))
		tween.tween_interval(Effects.t(0.42))
	layer.gui_input.connect(func(event: InputEvent):

		if event is InputEventMouseButton and event.pressed and is_instance_valid(tween) and tween.is_running():
			tween.custom_step(60.0))
	await tween.finished

	if BOSS_INTRO.wait_for_click and is_inside_tree():
		await _swallow_wait_click(layer)

	for merc in mercs:
		var view:= _view_of(merc)
		if view != null:
			view.modulate.a = 1.0
	swallow_tween = null
	swallow_layer = null
	layer.queue_free()



func _swallow_wait_click(layer: Control) -> void:
	var hint:= UI.make_label(L.t(BOSS_INTRO.HINT_TEXT), 18)
	hint.name = "SwallowHint"
	hint.add_theme_color_override("font_color", Color(0.92, 0.9, 0.84))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(0, layer.size.y - 64)
	hint.size = Vector2(layer.size.x, 30)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hint)
	swallow_wait = { "done": false, "at": Time.get_ticks_msec() }
	layer.gui_input.connect(func(event: InputEvent):
		if UI.is_advance_press(event):
			_swallow_wait_press())
	while not swallow_wait.get("done", true) and is_instance_valid(layer) and is_inside_tree():
		var held: float = (Time.get_ticks_msec() - int(swallow_wait["at"])) / 1000.0
		hint.modulate.a = 0.35 if held < BOSS_INTRO.CLICK_DELAY else 0.7 + 0.3 * sin(held * 3.0)
		await get_tree().process_frame
	swallow_wait = {}


func _swallow_wait_press() -> void:
	if swallow_wait.is_empty() or (Time.get_ticks_msec() - int(swallow_wait["at"])) / 1000.0 < BOSS_INTRO.CLICK_DELAY:
		return
	swallow_wait["done"] = true



const SWALLOW_PARTS:= {
	"upper": "res://images/sp_jaw_upper.png",
	"lower": "res://images/sp_jaw_lower.png",
	"maw": "res://images/sp_maw.png",
	"eye": "res://images/sp_eye.png",
}
const SWALLOW_HINGE:= Vector2(318.0 / 400.0, 152.0 / 300.0)



func _swallow_piece(piece_name: String, path: String, piece_size: Vector2, hinge: Vector2) -> Control:

	var kind: String = { "Maw": "maw", "LowerJaw": "lower", "UpperJaw": "upper", "Eye": "eye" }.get(piece_name, "upper")
	return SWALLOW_HEAD.make(piece_name, kind, piece_size, hinge)



func _swallow_copy(view: CombatantView) -> TextureRect:
	var rect: Rect2 = view.body.get_global_rect()
	var copy:= TextureRect.new()
	copy.texture = view.body.texture
	copy.flip_h = view.body.flip_h
	copy.self_modulate = view.body.self_modulate
	copy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	copy.stretch_mode = view.body.stretch_mode

	var big_piece: TextureRect = null
	if serpent_stage != null and is_instance_valid(serpent_stage) and view.combatant is Enemy:
		big_piece = serpent_stage.slices.get(view.combatant.type_id)
	if big_piece != null and big_piece.visible:
		rect = big_piece.get_global_rect()
		copy.texture = big_piece.texture
		copy.self_modulate = Color.WHITE
		copy.stretch_mode = TextureRect.STRETCH_SCALE
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.position = rect.position - global_position
	copy.size = rect.size
	copy.pivot_offset = rect.size / 2
	return copy



func _belly_fade_in() -> void:
	var cover:= ColorRect.new()
	cover.name = "BellyFade"
	cover.color = Color(0.12, 0.0, 0.02, 1.0)
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.z_index = 45
	add_child(cover)
	var line:= UI.make_label(L.t("battle.belly.fade"), 26)
	line.add_theme_color_override("font_color", Color(0.95, 0.75, 0.7))

	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.position = Vector2((size.x if size.x > 0 else 1280.0) / 2 - 220, (size.y if size.y > 0 else 720.0) / 2 - 20)
	line.size = Vector2(440, 40)
	cover.add_child(line)
	var tween:= create_tween()
	tween.tween_interval(Effects.t(1.0))
	tween.tween_property(cover, "color:a", 0.0, Effects.t(1.6))
	tween.parallel().tween_property(line, "modulate:a", 0.0, Effects.t(1.6))
	tween.tween_callback(cover.queue_free)



func digest_amount() -> int:
	return DIGEST_START + DIGEST_STEP * belly_turn





func _enter_belly(resumed: bool = false) -> void:
	if battle_over or belly:
		return
	belly = true
	belly_pending = false
	belly_turn = 0
	assist_index = 0
	contract["belly"] = true
	for pile in [hand, draw_pile, discard_pile]:
		for i in range(pile.size() - 1, -1, -1):
			if pile[i].data.unplayable and not pile[i].data.scar:
				pile.remove_at(i)
	reshuffles = 0

	Music.play(self, Music.for_battle(contract))
	draw_pile.append_array(hand)
	draw_pile.append_array(discard_pile)
	hand.clear()
	discard_pile.clear()
	BattleSeed.shuffle(draw_pile)
	for merc in _living_mercs():
		merc.block = 0
		merc.kept_block = 0
		merc.temp_sturdy = 0
		merc.statuses.clear()
		merc.armor = full_armor.get(merc, merc.armor)
		armor_gained[merc] = 0
	next_energy = 0
	next_draw_bonus = 0
	discard_pending = 0
	kept_card = null
	selected_card = -1

	for view in enemy_views:
		enemy_row.remove_child(view)
		view.queue_free()
	enemy_views.clear()
	enemies.clear()
	defeated.clear()
	last_defeated = []
	var core:= Enemy.new(EnemyTypes.TYPES["sp_core"], "sp_core")
	core.is_leader = true

	if Enemy.power_enabled:
		var power:= Enemy.power_for(0, true)
		var step:= Enemy.step_power_here()


		var damp: Array = Enemy.boss_fight_damp(contract)
		core.apply_power(power[0] * step[0] * damp[0], power[1] * step[1] * Enemy.boss_hit_extra(contract) * damp[1])
	core.max_hp = (core.max_hp * Run.enemy_hp_percent() + 99) / 100
	core.apply_guard_percent(Run.enemy_guard_percent())
	if Run.rule(8):
		core.max_hp = (core.max_hp * 125 + 99) / 100
	core.hp = core.max_hp

	_give_cap(core)
	enemies.append(core)
	Records.note_met(["sp_core"])
	if not Records.boss_known("sp_core") and core.display_name not in Run.new_bosses:
		Run.new_bosses.append(core.display_name)
	var core_view:= _make_combatant_view(core, true)
	core_view.clicked.connect(func(clicked_view): _act("_on_enemy_clicked", [_ref(clicked_view)]))
	enemy_views.append(core_view)
	enemy_row.add_child(core_view)
	_show_belly()
	if not resumed:

		var whole: Array[Merc] = party.duplicate()
		var living: Array[Merc] = []
		for merc in party:
			if merc not in fallen:
				living.append(merc)
		party = living

		party = whole
		fx.banner(L.t("battle.fx.swallowed"), Color(0.9, 0.3, 0.3), 44, 0.6, 0.5)
	message_label.text = L.t("battle.belly.swallowed")
	if "mirror" in Run.gate_wins and not Run.mirror.get("members", []).is_empty():
		message_label.text += L.t("battle.belly.mirror_voice", { "String": String(Run.mirror["members"][clampi(Run.mirror.get("leader", 0), 0, Run.mirror["members"].size() - 1)].get("name", L.t("battle.belly.someone"))) })

	if not enemy_phase:
		input_locked = false
		_start_player_turn()
	else:
		_refresh_ui()



func _show_belly() -> void:

	if serpent_stage != null and is_instance_valid(serpent_stage):
		serpent_stage.queue_free()
	serpent_stage = null



	var back: Node = get_node_or_null("Background")
	var already: bool = back != null and back.get_children().any(func(child): return child.get_meta("scenery", "") == Scenery.BELLY)
	if not already and Scenery.exists(Scenery.BELLY):
		var wall:= UI.make_background(Scenery.BELLY)
		wall.name = "BellyBackground"
		wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(wall)
		move_child(wall, back.get_index() + 1 if back != null else 0)
	belly_label = UI.make_label("", 18)
	belly_label.name = "BellyLabel"
	belly_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	belly_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	belly_label.position.y = 44
	belly_label.add_theme_color_override("font_color", Color(1.0, 0.55, 0.5))
	belly_label.mouse_filter = Control.MOUSE_FILTER_STOP
	belly_label.tooltip_text = L.t("battle.belly.tip", { "start": DIGEST_START, "step": DIGEST_STEP })
	add_child(belly_label)




func _assist() -> void:
	var members: Array = Run.mirror.get("members", [])
	if "mirror" not in Run.gate_wins or members.is_empty() or _living_enemies().is_empty():
		return
	var member: Dictionary = members[assist_index % members.size()]
	assist_index += 1
	var helper: String = String(member.get("name", L.t("battle.belly.old_comrade")))
	if helper not in assist_names:
		assist_names.append(helper)
	var scale: int = CardData.BASE_SCALE.get(int(member.get("tier", 5)), 190)
	var top: int = CardData.BASE_SCALE.get(Contracts.MAX_TIER, 190)
	var core: Enemy = _living_enemies()[0]
	var reach: int = int(member.get("reach", 1))
	if reach <= 1:
		var guard: int = maxi((ASSIST_BLOCK * scale + top / 2) / top, 1)
		for merc in _living_mercs():
			merc.block += guard
		message_label.text = L.t("battle.msg.assist_block", { "helper": MercTypes.shown_name(helper), "guard": guard })
	else:
		var blow: int = maxi(((ASSIST_SPEAR if reach == 2 else ASSIST_BOW) * scale + top / 2) / top, 1)
		var was_winding: bool = core.winding()
		var dealt: int = core.take_damage(blow)

		if was_winding and dealt >= core.flinch_at():
			core.flinched = true
		if reach == 2 and not core.is_dead():
			core.add_status("vulnerable", 1)
		message_label.text = L.t("battle.msg.assist_hit", { "helper": MercTypes.shown_name(helper), "dealt": dealt, "v3": L.t("battle.msg.assist_vuln") if reach == 2 else "", "v4": L.t("battle.msg.heart_staggered") if core.flinched else "" })
		if core.is_dead():
			core_killer_name = helper
			_resolve_deaths()
	_log(message_label.text)
	fx.banner(L.t("battle.fx.assist", { "helper": MercTypes.shown_name(helper) }), Color(0.75, 0.9, 1.0), 26, 0.4, 0.3)






func _note_kill_deed(merc: Merc, enemy: Enemy, deed: Dictionary) -> void:
	var extra:= { "crowns": enemy.crowns.duplicate(), "boss": contract.get("boss", "") }
	var boss_leader: bool = enemy.is_leader and contract.has("leader")
	if Deeds.is_big(enemy) and enemy.hp_hits == 1 and enemy.struck_full:
		Deeds.note(Deeds.ONE_BLOW, merc, enemy.display_name, extra)
	elif not boss_leader and (enemy.tier >= Deeds.BIG_TIER or not enemy.crowns.is_empty() or enemy.is_leader):
		Deeds.note(Deeds.BIG_KILL, merc, enemy.display_name, extra)
	if deed.get("turn", 0) == Deeds.STREAK_KILLS:
		Deeds.note(Deeds.STREAK, merc)





func _note_win_deeds(survivors: Array) -> void:
	if contract.has("leader"):
		var slayer: Merc = null
		for merc in deeds:
			if deeds[merc].get("leader", false):
				slayer = merc
		var leader_name: String = contract.get("name", "").get_slice(": ", 1) if contract.get("name", "").contains(": ") else ""
		for enemy in enemies:
			if enemy.is_leader and leader_name == "":
				leader_name = enemy.display_name
		Deeds.note(Deeds.BOSS, slayer, leader_name, { "boss": contract.get("boss", "") })
	if is_duel():
		for merc in survivors:
			Deeds.note(Deeds.DUEL, merc, enemies[0].display_name if not enemies.is_empty() else "")
		return
	if contract.get("collector", false):
		Deeds.note(Deeds.COLLECTOR)
	if survivors.size() == 1 and mercs.size() > 1:
		Deeds.note(Deeds.LAST_STAND, survivors[0])
	for merc in survivors:
		if merc.hp <= Deeds.HAIRLINE_HP and not merc.undead:
			Deeds.note(Deeds.HAIRLINE, merc)
			break
	if fallen.is_empty() and enemies.size() >= Deeds.FLAWLESS_ENEMIES and mercs.all(func(merc): return merc.hurt == 0):
		Deeds.note(Deeds.FLAWLESS)



func _refresh_count_badges() -> void:
	Supplies.battle_turn = turn_number
	Supplies.turn_cards = cards_played
	if supply_row != null and Supplies.counts_in_battle():
		Supplies.fill_row(supply_row, 20)



func _refresh_spent_supplies() -> void:
	var spent:= spent_supplies()
	if spent != Supplies.spent_now:
		Supplies.spent_now = spent
		if supply_row != null:
			Supplies.fill_row(supply_row, 20)


func _exit_tree() -> void:

	if battle_over:
		BattleSeed.clear()

	if slow_motion_on:
		slow_motion_on = false
		Engine.time_scale = 1.0
	CardData.live_arrows = -1
	CardData.live_clue_full = false
	CardData.live_loot_full = false

	UI.tips_hushed = false

	Supplies.battle_turn = 0
	Supplies.turn_cards = 0
	Supplies.spent_now = []


# どの戦闘かを表す文字列。ページを更新して同じ戦闘を始め直したときに同じになるもの。
# ---- 手の記録と打ち直し ----
# 戦闘の中で状態を変える操作（カードを押す・敵や味方を押す・ターンを終える・入れ替える・
# 腰袋の品を使う など）は、すべて _act を通す。_act は手を記録して保存し、手ごとに乱数を
# 決め直してから、その操作を呼ぶ。ページを更新して戻ったときは、同じ戦闘を始め直して、
# 記録した手を同じ順に打ち直す（_replay_moves）。最後の 1手のあとと同じ所に戻る。

var move_count:= 0
var replay_queue: Array = []
var replaying:= false
var replay_driving:= false
var replay_cover: Control = null
var replay_saved_delay:= 0.0
var replay_saved_scale:= 1.0

const REPLAY_SPEED:= 12.0
# 1手を打てる状態になるまで待つ上限（フレーム）。これを越えたら打ち直しをやめる。
const REPLAY_WAIT_FRAMES:= 2400


func _act(move_name: String, args: Array = []) -> void:
	if replaying and not replay_driving:
		return
	move_count += 1
	BattleSeed.seed_move(move_count)
	if not replaying:
		BattleSeed.note(move_name, args)
	callv(move_name, args.map(func(value): return _deref(value)))


# 記録に書ける形にする（味方・敵・画面の駒は、並びの番号にする）。
func _ref(value) -> Variant:
	if value is CombatantView:
		return { "_view": _ref((value as CombatantView).combatant) }
	if value is Merc:
		if value == egg_unit:
			return { "_egg": true }
		if mercs.has(value):
			return { "_merc": mercs.find(value) }
		if party.has(value):
			return { "_party": party.find(value) }
		return { "_fallen": fallen.find(value) }
	if value is Enemy:
		return { "_enemy": enemies.find(value) }
	return value


func _deref(value) -> Variant:
	if not value is Dictionary or value.size() != 1:
		return value
	if value.has("_view"):
		var who = _deref(value["_view"])
		if who == null:
			return null
		if who == egg_unit:
			return egg_view if egg_view != null and is_instance_valid(egg_view) else null
		if who is Merc:
			return merc_views.get(who)
		var at: int = enemies.find(who)
		return enemy_views[at] if at >= 0 and at < enemy_views.size() else null
	if value.has("_egg"):
		return egg_unit
	if value.has("_merc"):
		return _at(mercs, int(value["_merc"]))
	if value.has("_party"):
		return _at(party, int(value["_party"]))
	if value.has("_fallen"):
		return _at(fallen, int(value["_fallen"]))
	if value.has("_enemy"):
		return _at(enemies, int(value["_enemy"]))
	if value.has("_offer"):
		var pair: Array = value["_offer"]
		if int(pair[0]) < 0 or int(pair[0]) >= hand.size():
			return null
		return _at(_peek_offers(hand[int(pair[0])]), int(pair[1]))
	return value


static func _at(list: Array, index: int) -> Variant:
	return list[index] if index >= 0 and index < list.size() else null


# 打ち直しを始められる所まで来たら呼ぶ（_ready の終わり）。
func _replay_moves() -> void:
	if replay_queue.is_empty():
		return
	replaying = true
	replay_saved_delay = step_delay
	replay_saved_scale = Engine.time_scale
	step_delay = 0.0
	Engine.time_scale = REPLAY_SPEED
	AudioServer.set_bus_mute(0, true)
	replay_cover = ColorRect.new()
	replay_cover.name = "ReplayCover"
	(replay_cover as ColorRect).color = Color(0.05, 0.05, 0.07, 1.0)
	replay_cover.mouse_filter = Control.MOUSE_FILTER_STOP
	replay_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	replay_cover.z_index = 4000
	var label:= UI.make_label(L.t("battle.replay.restoring"), 26)
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	replay_cover.add_child(label)
	add_child(replay_cover)
	var queue: Array = replay_queue
	replay_queue = []
	for move in queue:
		if not await _replay_wait_ready(String(move[0])):
			push_warning("打ち直しを途中でやめた: %s" % [move])
			break
		replay_driving = true
		_act(String(move[0]), move[1] if move.size() > 1 and move[1] is Array else [])
		replay_driving = false
		if not is_inside_tree():
			return
	await _replay_wait_ready("")
	_end_replay()


func _end_replay() -> void:
	replaying = false
	replay_driving = false
	step_delay = replay_saved_delay
	Engine.time_scale = replay_saved_scale
	AudioServer.set_bus_mute(0, false)
	if replay_cover != null and is_instance_valid(replay_cover):
		replay_cover.queue_free()
	replay_cover = null
	if is_inside_tree():
		_refresh_ui()


# 次の手を打てる状態か（敵の番が終わった・演出の待ちが無い）。
func _replay_wait_ready(next_move: String) -> bool:
	for i in REPLAY_WAIT_FRAMES:
		if not is_inside_tree():
			return false
		var surrender_open: bool = surrender_enemy != null and surrender_choice == ""
		if next_move == "choose_surrender":
			if surrender_open:
				return true
		elif not swallow_wait.is_empty():
			_swallow_wait_press()
		elif (not input_locked and not enemy_phase) or (battle_over and next_move == "") or surrender_open:
			if i >= 2:
				return true
		await get_tree().process_frame
	return false


# どの戦闘か（記録が今の戦闘の物かを確かめる）。途中セーブを書くたびに記録は消えるので、
# これは念のための確かめ。
func _battle_key() -> String:
	return "%d|%s|%s|%s|%s" % [stage, str(Run.contract.get("name", "")), str(Run.contract.get("encounter", [])),
		str(dev_variant), ",".join(party.map(func(merc): return merc.display_name))]



func _finish_battle(won: bool) -> void:
	battle_over = true
	battle_won = won

	_necro_finish_490(won or escaped)

	if won:
		Chatter.won(self)
	Chatter.finish()

	_carry_armor_out()
	selected_card = -1

	for view in enemy_views:
		if is_instance_valid(view):
			view.clear_marks()
	for view in merc_views.values():
		if is_instance_valid(view):
			view.clear_marks()

	Guide.end_battle(self)

	if won and _leader_fallen():
		for i in enemies.size():
			enemy_views[i].flee()

	Music.duck(self)

	var cleared: bool = won and contract.get("boss", "") == "final"

	var slain: bool = won and contract.get("gate", "") == "serpent"

	var serpent_was_open: bool = Records.serpent_open()


	var run_ending: bool = slain or (cleared and not (serpent_was_open and Omens.can_pursue()))


	var endless_fight: bool = contract.has("endless")
	var no_spoils: bool = run_ending or TrueCalamity.is_gate(contract) or endless_fight
	if cleared or slain:
		Music.play(self, "clear")
	var battle_number:= stage + 1
	var details: PackedStringArray = []

	Tally.note_fight(won, turn_number, contract.get("name", enemies[0].display_name if not enemies.is_empty() else ""), _living_mercs() if won else [])


	var had:= [Run.stash.duplicate(), Run.fittings.duplicate(), Run.supplies.duplicate(), Run.goods.duplicate(), Run.cargo.map(func(one): return one["id"]), Run.consumables.duplicate()]

	victory_cards.clear()
	screen_skip.clear()
	epithet_mercs.clear()

	if won or escaped:
		details.append_array(_medicine_returns())

		details.append_array(_necro_knight_rise_487())
		details.append_array(necro_after_lines)


	var spared: Merc = null
	if won and not fallen.is_empty() and Vows.help_stat("grave_mercy") > 0 and not Run.grave_used:
		spared = fallen[-1]
		Run.grave_used = true
		fallen.erase(spared)
		spared.hp = 1
		spared.statuses.clear()
		_sync_party()
		details.append(L.t("battle.after.grave_mercy", { "display_name": MercTypes.shown_name(spared.display_name) }))

	var facts:= {
		"won": won, "swarm": contract.get("swarm", false), "deaths": fallen.size(), "turn_kills": best_turn_kills,
		"boss": contract.has("leader"), "minions_killed": defeated.filter(func(enemy): return not enemy.is_leader).size(),
		"fatigue": (hand + draw_pile + discard_pile).filter(func(instance): return instance.data.unplayable and not instance.data.scar).size(),
		"survivors": _living_mercs().size(), "killed": killed_ids, "looted": 0, "last_hp": 99,
	}
	for merc in _living_mercs():
		facts["last_hp"] = mini(facts["last_hp"], merc.hp)

	if is_duel():
		facts["survivors"] = party.size()
		facts["last_hp"] = 99
	if not fallen.is_empty():
		var names: PackedStringArray = []
		for merc in fallen:
			names.append(merc.full_name())

			var keepsake_note:= _pass_keepsakes(merc, party)
			if keepsake_note != "":
				details.append("%s: %s" % [MercTypes.shown_name(merc.display_name), keepsake_note])

			Run.fallen_log.append({
				"name": merc.called(), "job": merc.job_name, "tier": merc.tier, "path": Paths.path_name(merc.path), "epithet": merc.epithet,

				"merc": merc.display_name,
				"survived": merc.battles_survived, "battle": battle_number, "about": merc.about(),

				"journey": merc.journey_entry(), "place": WorldMap.place_text() if not Run.map.is_empty() else "",

				"land": WorldMap.story_land(true) if not Run.map.is_empty() else "", "day": WorldMap.story_day(),

				"type_id": merc.type_id, "line": merc.line(), "look": merc.look,

				"personality": Chatter.mood_of(merc),

				"killer": merc.slain_by,

				"keepsake": keepsake_note,

				"pack": SaveGame.pack_merc(merc),

				"endless": Run.endless_wave > 0,

				"notable": merc.notable, "blade": bool(merc.history.get("blade_eaten", false)),

				"guard_id": String(merc.old_guard.get("gid", "")) })

		Supplies.fallen_now = 0
		details.append(L.t("battle.after.fallen", { "join": L.t("battle.sep.comma").join(names) }))

	if not Records.new_notes.is_empty():
		details.append(L.t("battle.after.new_notes", { "join": L.t("battle.sep.comma").join(Records.new_notes) }))
		Records.new_notes.clear()
	if not won and contract.has("town_duel"):

		var loser: Merc = mercs[0] if not mercs.is_empty() else null
		result_label.text = L.t("battle.result.duel_lost", { "v1": MercTypes.shown_name((loser.display_name if loser != null else "")) })
		retry_button.text = L.t("battle.ui.to_town")
		next_stage = stage
		if loser != null:
			details.append_array(Quests.finish_duel(contract["town_duel"], loser, false))
		Run.eligible = []
	elif not won and contract.get("safe_duel", false):

		var beaten: Merc = mercs[0] if not mercs.is_empty() else null
		result_label.text = L.t("battle.result.duel_lost", { "v1": MercTypes.shown_name((beaten.display_name if beaten != null else "")) })
		retry_button.text = L.t("battle.ui.to_camp")
		next_stage = stage
		if beaten != null:
			beaten.hp = maxi(beaten.hp, 1)
			details.append_array(Ev313.arena_lost(beaten, contract.get("event_duel", {})))
		Run.eligible = []
	elif not won and is_duel() and not party.is_empty() and _fallen_keystone() == null:

		result_label.text = L.t("battle.result.duel_lost", { "v1": MercTypes.shown_name(fallen[0].display_name) })
		retry_button.text = L.t("battle.ui.to_camp")
		next_stage = stage
		for merc in fallen:
			for id in merc.unequip_all():
				if id != "":
					Repair.stash_put(id, merc.last_wear if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR else 0)
					details.append(L.t("battle.after.recovered_one", { "item_name": Equipment.item_name(id) }))
			details.append_array(_fittings_of_fallen(merc))
		Run.eligible = []
		Run.free_merit = 0
	elif escaped:

		result_label.text = L.t("battle.result.escaped")
		retry_button.text = L.t("battle.ui.to_camp")
		next_stage = stage
		Run.flees += 1
		Run.eligible = []

		details.append(L.t("battle.after.left_field"))
		details.append_array(Bounties.miss(contract))

		details.append_array(Quests.after_battle(contract, _quest_info(false)))

		if contract.get("faction", "") == "bandit":
			var taken: Dictionary = Trade.steal_one()
			if not taken.is_empty():
				details.append(L.t("battle.after.bandits_stole", { "good_name": Trade.good_name(taken["id"]) }))

		var carried_off: PackedStringArray = []
		for merc in fallen:
			for id in merc.unequip_all():
				if id == "":
					continue
				Repair.stash_put(id, merc.last_wear if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR else 0)
				var heir:= Heirlooms.on_fallen(merc, id)
				carried_off.append(L.t("battle.after.heirloom", { "name_of": Heirlooms.name_of(heir) }) if heir >= 0 else Equipment.item_name(id))
			details.append_array(_fittings_of_fallen(merc))
		if not carried_off.is_empty():
			details.append(L.t("battle.after.recovered", { "join": L.t("battle.sep.comma").join(carried_off) }))
		details.append_array(Records.note_retreat())
		details.append_array(CursedBlade.after_battle(fallen))
	elif not won:
		var keystone:= _fallen_keystone()
		result_label.text = L.t("battle.result.keystone_fell", { "display_name": MercTypes.shown_name(keystone.display_name) }) if keystone != null else L.t("battle.result.wiped")
		retry_button.text = L.t(RETRY_TEXT)
		run_over = true

		Music.play(self, "defeat")
		details = _memorial_lines(false)

		if keystone != null and DeadBand.is_necromancer(keystone):
			details.insert(0, L.t("dead452.necro_fell"))
		if contract.has("endless"):

			result_label.text = Endless.end_title()
			end_heads.append_array(Endless.end_heads())
		elif not Run.map.is_empty():
			end_heads.append(L.t("battle.result.ended_at", { "story_land": WorldMap.story_land(true), "story_day": WorldMap.story_day(), "battle_number": battle_number }))
		if Run.gold < 0:
			details.insert(0, L.t("battle.after.unpaid", { "debt": Run.debt() }))
	else:


		var survivors:= _crew()
		var merit_before:= {}
		for merc in survivors:
			merit_before[merc] = merc.merit

			merc.add_history("guarded", merc.prevented)
		_fill_merit_row.call_deferred(merit_before)
		for merc in survivors:


			if not merc.undead:
				merc.merit += 1 + merc.trait_stat("merit")

				if merc.tier <= 2:
					merc.merit += Supplies.stat("rookie_merit")


				var teachers: Array = survivors.filter(func(one): return one != merc)
				if merc.tier <= maxi(Notables.party_max(teachers, "rookie_tier"), 2):
					merc.merit += Notables.party_stat(teachers, "rookie_merit")
				if enemies.any(func(enemy): return enemy.is_elite() and enemy.is_dead() and not enemy.fled):
					merc.merit += Supplies.stat("elite_merit")
			merc.battles_survived += 1
			details.append_array(_pass_afflictions(merc))

			if not merc.undead:
				merc.merit += contract.get("bonus_merit", 0)

				if merc.notable != "" and merc.notable == String(contract.get("merit_notable", "")):
					merc.merit += int(contract.get("notable_merit", 0))

				for cord in head_cords:
					if head_cords[cord] == merc:
						merc.merit += cord.data.kill_merit + cord.data.hunt_merit
						if cord.data.kill_merit > 0:
							details.append(L.t("battle.after.head_cord", { "display_name": MercTypes.shown_name(merc.display_name), "kill_merit": cord.data.kill_merit, "shown_name": cord.data.shown_name() }))

						if cord.data.hunt_merit > 0:
							details.append(L.t("battle.after.hunt_merit", { "shown_name": cord.data.shown_name(), "display_name": MercTypes.shown_name(merc.display_name), "hunt_merit": cord.data.hunt_merit }))

			merc.unhurt_streak = merc.unhurt_streak + 1 if merc.hurt == 0 else 0

			var deed_now: Dictionary = deeds.get(merc, {})
			if deed_now.get("first", false):
				merc.first_kills += 1
			merc.rear_streak = merc.rear_streak + 1 if mercs.size() > 1 and merc == mercs.back() else 0
			merc.broke_streak = merc.broke_streak + 1 if Run.gold < 0 else 0
			deed_now["witnessed"] = fallen.size()
			deed_now["collector"] = contract.get("collector", false) and (ALBRECHT in deed_now.get("kills", []) or "debt_collector" in deed_now.get("kills", []))

			var earned:= Epithets.earned(merc, deed_now, survivors.size() == 1 and mercs.size() > 1, Epithets.taken(merc)) if merc.epithet == "" and not Notables.has(merc.notable) else ""
			if earned != "":
				var plain_name:= merc.display_name
				merc.set_epithet(earned)
				epithet_mercs.append(merc)
				epithet_lines.append(L.t("battle.after.epithet", { "plain_name": MercTypes.shown_name(plain_name), "called": merc.called() }))
				details.append_array(Records.note_epithet(earned))

			Hearth.after_battle(merc, fallen, earned)

		details.append_array(_gear_win_effects(survivors))

		_note_win_deeds(survivors)
		var growing: Array[Merc] = []
		for merc in survivors:
			if not merc.undead:
				growing.append(merc)
		Run.eligible = growing


		Run.add_free_merit(contract.get("merit", Contracts.MERIT[Contracts.NORMAL]) + (Supplies.stat("win_free_merit") if not is_duel() else 0))

		var reward: int = contract.get("reward", Contracts.base_reward(stage))



		reward = reward * (100 + Run.reward_percent + Supplies.stat("reward_percent") + Notables.party_stat(survivors, "reward_percent")) / 100 + Run.win_gold

		var doubled:= false
		if enemies.any(func(enemy): return enemy.has_crown("bounty") and enemy.is_dead() and not enemy.fled):
			reward = reward * BOUNTY_REWARD_PERCENT / 100
			doubled = true
			details.append(_skip(L.t("battle.after.bounty_double")))
		Run.earn("contract", reward)

		if not is_duel() and endless_fight:
			victory_cards.append({ "kind": "gold", "title": L.t("endless.card.pay"), "value": reward, "tip": L.t("endless.card.pay_tip", { "gold_text": Run.gold_text() }) })
			victory_cards.append({ "kind": "merit", "value": Run.free_merit })
		elif not is_duel():
			victory_cards.append({ "kind": "gold", "title": L.t("battle.card.pay_double") if doubled else L.t("battle.card.pay"), "value": reward,
				"tip": L.t("battle.card.pay_tip", { "reward": reward, "v2": L.t("battle.card.pay_double_note") if doubled else "", "gold_text": Run.gold_text() }) })
			victory_cards.append({ "kind": "merit", "value": Run.free_merit })

		details.append_array(_path_win_339(reward))

		var bounty_before:= Run.gold
		var bounty_lines:= Bounties.settle(contract, enemies)
		if Run.gold > bounty_before:
			victory_cards.append({ "kind": "gold", "title": L.t("battle.card.bounty"), "value": Run.gold - bounty_before, "tip": "\n" \
		.join(bounty_lines) })
			bounty_lines = _skip_all(bounty_lines)
		details.append_array(bounty_lines)

		if not contract.has("town_duel"):
			var quest_before:= Run.gold
			var quest_lines: PackedStringArray = Quests.after_battle(contract, _quest_info(true))
			if Run.gold > quest_before:
				victory_cards.append({ "kind": "gold", "title": L.t("battle.card.job_reward"), "value": Run.gold - quest_before, "tip": "\n".join(quest_lines) })
				quest_lines = _skip_all(quest_lines)
			details.append_array(quest_lines)

		if contract.get("collector", false):
			var forgiven: int = Run.debt() - Run.debt() / 2
			Run.earn("other", forgiven)
			Run.collector_off = Run.act
			Run.collector_beaten = true
			victory_cards.append({ "kind": "note", "icon": "gold", "title": L.t("battle.card.collector"), "text": L.t("battle.card.debt_halved") })
			details.append(L.t("battle.after.collector", { "v1": Run.debt() + forgiven, "gold_text": Run.gold_text() }))

			if collector_spared:
				details.append(L.t("albrecht.after.spared"))
				Records.note_foe(ALBRECHT, "spared")
			elif collector_boss() != null and collector_boss().is_dead() and not collector_boss().fled:
				Records.note_foe(ALBRECHT, "beaten")
			details.append_array(Records.note_deed("deadbeat"))

		if heinz_true:
			details.append(Notables.rename_in(L.t("n444.c.heinz.result"), party))
			NotableScenes.note_true_dragon()
		if ilse_parley:
			details.append(Notables.rename_in(L.t("n444.c.ilse.after"), party))
		for merc in survivors:
			Run.heal_percent(merc, Run.natural_heal_percent())

			Run.heal_percent(merc, Supplies.stat("win_heal_percent"))

			Run.heal_percent(merc, Supplies.party_stat("four_win_heal_percent", survivors.size()))

		for cook in survivors:
			var meal: int = Backgrounds.stat(cook.background, "win_heal")
			for merc in survivors:
				if meal > 0 and not merc.undead:
					merc.hp = mini(merc.hp + merc.healed(meal), merc.max_hp)

		for merc in survivors:
			if Backgrounds.stat(merc.background, "self_win_heal") > 0 and not merc.undead:
				merc.hp = mini(merc.hp + merc.healed(Backgrounds.stat(merc.background, "self_win_heal")), merc.max_hp)

		var stitched: int = Notables.party_stat(survivors, "heal_after_win")
		if stitched > 0:
			for merc in survivors + fled_mercs.filter(func(one): return not one.is_dead()):
				Run.heal_percent(merc, stitched)
			details.append(L.t("battle.after.stitched", { "holder_name": Notables.holder_name(survivors, "heal_after_win"), "stitched": stitched }))

		for merc in survivors:
			if Notables.stat(merc, "promote_line_at") > 0 and merc.battles_survived == Notables.stat(merc, "promote_line_at"):
				Notables.speak(self, merc, "promote")

			if (Notables.stat(merc, "no_promote") > 0 or merc.tier >= Contracts.MAX_TIER) and merc.battles_survived > 0 \
		and merc.battles_survived % NotableScenes.STORY_BATTLES == 0:
				var told:= NotableScenes.story_step(merc)
				if told != "":
					details.append(L.t("n444.story.after", { "name": merc.called(), "text": told }))

		if Supplies.stat("win_heal_lowest_percent") > 0 and not survivors.is_empty():
			var weakest: Merc = survivors[0]
			for merc in survivors:
				if merc.hp * weakest.max_hp < weakest.hp * merc.max_hp:
					weakest = merc
			Run.heal_percent(weakest, Supplies.stat("win_heal_lowest_percent"))

		var sticky:= 0
		for merc in survivors:
			sticky += merc.perk_stat("win_gold_per_tier") * merc.tier

		sticky = sticky * (100 + Supplies.stat("sticky_gold_percent")) / 100
		if sticky > 0:
			Run.earn("plunder", sticky)
			victory_cards.append({ "kind": "gold", "title": L.t("battle.card.sticky"), "value": sticky })
			details.append(_skip(L.t("battle.after.sticky", { "sticky": sticky, "join": L.t("battle.sep.comma").join(survivors.filter(func(one): return one.perk_stat("win_gold_per_tier") > 0).map(func(one): return MercTypes.shown_name(one.display_name))) })))
		if contract.has("town_duel"):

			for merc in survivors:
				merc.add_history("duels", 1)
				var duel_before:= Run.gold
				var duel_lines: PackedStringArray = Quests.finish_duel(contract["town_duel"], merc, true)
				victory_cards.append({ "kind": "gold", "title": L.t("battle.card.duel_prize"), "value": Run.gold - duel_before, "tip": "\n".join(duel_lines) })

				for duel_line in duel_lines:
					if duel_line.contains(L.t(Quests.GOTTFRIED_PARTING)):
						details.append(duel_line)
					else:
						details.append(_skip(duel_line))
		elif contract.get("safe_duel", false):

			for merc in survivors:
				merc.add_history("duels", 1)
				var arena_before:= Run.gold
				var arena_lines: PackedStringArray = Ev313.arena_won(merc, contract.get("event_duel", {}))
				victory_cards.append({ "kind": "gold", "title": L.t("battle.card.duel_prize"), "value": Run.gold - arena_before, "tip": "\n".join(arena_lines) })
				for arena_line in arena_lines:
					details.append(_skip(arena_line))
		elif is_duel():

			for merc in survivors:
				merc.add_history("duels", 1)
				if merc.tier < Contracts.MAX_TIER:
					merc.free_promotions += 1
					victory_cards.append({ "kind": "note", "icon": "medal", "title": L.t("battle.card.duel_reward"), "text": L.t("battle.card.can_promote", { "display_name": MercTypes.shown_name(merc.display_name) }), "color": GOAL_COLOR })
					details.append(_skip(L.t("battle.after.duel_promote", { "display_name": MercTypes.shown_name(merc.display_name) })))
				else:
					var prize: String = Equipment.roll_quality(Equipment.FINE)
					Run.stash.append(prize)
					details.append(_skip(L.t("battle.after.duel_item", { "display_name": MercTypes.shown_name(merc.display_name), "item_name": Equipment.item_name(prize) })))
		else:
			details.append(_skip(L.t("battle.after.pay", { "reward": reward, "gold_text": Run.gold_text() })))
			details.append(_skip(L.t("battle.after.merit", { "free_merit": Run.free_merit })))

		var recovered: PackedStringArray = []
		for merc in fallen:

			for id in merc.unequip_all():
				if id != "":
					Repair.stash_put(id, merc.last_wear if Equipment.ITEMS[id]["slot"] == Equipment.ARMOR else 0)

					var heir:= Heirlooms.on_fallen(merc, id)
					recovered.append(L.t("battle.after.heirloom", { "name_of": Heirlooms.name_of(heir) }) if heir >= 0 else Equipment.item_name(id))
		if not recovered.is_empty():
			details.append(_skip(L.t("battle.after.recovered", { "join": L.t("battle.sep.comma").join(recovered) })))

		var stash_before: Array = Run.stash.duplicate()
		details.append_array(_hidden_origin_spoils())

		for grew in DragonEgg.after_win():
			details.append(_skip(grew))

		details.append_array(CursedBlade.after_battle(fallen))

		details.append_array(_twins_leave_410())




		var carriers: Array = defeated.filter(func(enemy): return not enemy.fled and (enemy.weapon != "" or enemy.drop != "")) if not no_spoils else []

		var dropped_now: Array = []
		var sure: Array = carriers.filter(func(enemy): return enemy in last_defeated)
		if sure.is_empty() and not carriers.is_empty():
			sure = [carriers[-1]]

		for lifted_one in carriers:
			if lifted_one in loot_lifted and lifted_one.weapon != "" and lifted_one not in sure:
				sure.append(lifted_one)
		for enemy in carriers:
			var last_blow: bool = enemy in sure
			if not last_blow and not Run.roll_loot():
				continue

			var from_text: String = L.t("battle.after.from_last", { "display_name": enemy.display_name }) if last_blow else L.t("battle.after.from", { "display_name": enemy.display_name })
			if enemy.weapon != "":

				var worn_text:= _stash_enemy_gear(enemy, enemy.weapon)
				dropped_now.append([enemy, "gear", enemy.weapon])
				facts["looted"] += 1
				Run.loot_counts["gear"] += 1
				if worn_text != "":
					victory_cards.append({ "kind": "note", "icon": "loot_armor", "title": Equipment.item_name(enemy.weapon), "text": worn_text, "tip": L.t("item.loot.worn_tip") })
				details.append(_skip(L.t("battle.after.spoil_line", { "v1": L.t("battle.after.final_spoils") if last_blow else L.t("battle.after.spoils"), "name": Equipment.item_name(enemy.weapon) + ("（%s）" % worn_text if worn_text != "" else ""), "grade_name": Grades.grade_name(Grades.of_item(enemy.weapon)), "from_text": from_text })))
			elif Trade.is_trade(enemy.drop):

				dropped_now.append([enemy, "trade", enemy.drop])
				Run.loot_counts["material"] += 1
				details.append(_skip(Trade.gain_drop(enemy.drop, from_text)))
			elif Goods.is_good(enemy.drop):

				Run.goods.append(enemy.drop)
				dropped_now.append([enemy, "good", enemy.drop])
				Records.note_fitting(enemy.drop)
				Run.loot_counts["material"] += 1
				details.append(_skip(L.t("battle.after.spoil_line", { "v1": L.t("battle.after.final_item") if last_blow else L.t("battle.after.loot"), "name": Goods.good_name(enemy.drop), "grade_name": Goods.grade_name(enemy.drop), "from_text": from_text })))
			else:
				Run.fittings.append(enemy.drop)
				dropped_now.append([enemy, "fitting", enemy.drop])
				Records.note_fitting(enemy.drop)
				Run.loot_counts["material"] += 1
				details.append(_skip(L.t("battle.after.spoil_line", { "v1": L.t("battle.after.final_material") if last_blow else L.t("battle.after.material"), "name": Fittings.fitting_name(enemy.drop), "grade_name": Fittings.grade_name(enemy.drop), "from_text": from_text })))
		if not endless_fight:
			details.append_array(_gear_loot(dropped_now))

		if Supplies.stat("undead_drop_double") > 0:
			for dropped in dropped_now.duplicate():
				var source: Enemy = dropped[0]
				if source.faction != "undead":
					continue
				match dropped[1]:
					"gear":
						Run.stash.append(dropped[2])
						details.append(_skip(L.t("battle.after.keyring", { "name": Equipment.item_name(dropped[2]), "display_name": source.display_name })))
					"fitting":
						Run.fittings.append(dropped[2])
						details.append(_skip(L.t("battle.after.keyring", { "name": Fittings.fitting_name(dropped[2]), "display_name": source.display_name })))
					"good":
						Run.goods.append(dropped[2])
						details.append(_skip(L.t("battle.after.keyring", { "name": Goods.good_name(dropped[2]), "display_name": source.display_name })))

		if not dropped_now.is_empty():
			var item_line:= Consumables.roll_drop(L.t("battle.after.enemy_pack"))
			if item_line != "":
				details.append(_skip(item_line))


		var pouch_id:= "" if no_spoils else Pouch.roll_win(contract.has("boss"), int(contract.get("skulls", 0)) >= Contracts.DANGEROUS or contract.has("elite"))
		if pouch_id != "":
			var pouch_in:= Pouch.offer(self, pouch_id)
			victory_cards.append({ "kind": "note", "icon": String(Pouch.ITEMS[pouch_id]["icon"]), "title": L.t("pouch.card.title"),
				"text": Pouch.item_name(pouch_id), "color": Pouch.color(pouch_id), "tip": Pouch.text(pouch_id) })
			details.append(_skip(L.t("pouch.after.gain" if pouch_in else "pouch.after.full", { "name": Pouch.item_name(pouch_id) })))

		if surrender_enemy != null:
			var surrender_lines:= _apply_surrender()
			victory_cards.append(_surrender_card(surrender_lines))
			for i in surrender_lines.size():
				details.insert(i, _skip(surrender_lines[i]))

		var plunder:= 0
		for enemy in defeated:
			if not enemy.fled and not endless_fight:
				plunder += Run.plunder_gold(enemy.type_id)
		if plunder > 0:
			Run.earn("plunder", plunder)
			victory_cards.append({ "kind": "gold", "title": L.t("battle.card.enemy_gold"), "value": plunder })
			details.append(_skip(L.t("battle.after.enemy_gold", { "plunder": plunder })))

		var spoils: Dictionary = FactionSpoils.on_win(defeated) if not endless_fight else { "cards": [], "lines": PackedStringArray() }
		victory_cards.append_array(spoils["cards"])
		details.append_array(_skip_all(spoils["lines"]))

		details.append_array(_skip_all(_war_chest_win()))

		for enemy in defeated:
			if enemy.master_gear != "" and not enemy.fled and not enemy.surrendered and not endless_fight:
				Run.stash.append(enemy.master_gear)
				details.append(_skip(L.t("battle.after.master_gear", { "item_name": Equipment.item_name(enemy.master_gear), "display_name": enemy.display_name })))
				enemy.master_gear = ""

		for enemy in last_defeated:
			if not enemy.appraised or enemy.fled or endless_fight:
				continue
			if enemy.weapon != "":
				_stash_enemy_gear(enemy, enemy.weapon)
				details.append(_skip(L.t("battle.after.appraise_item", { "item_name": Equipment.item_name(enemy.weapon), "display_name": enemy.display_name })))
			else:
				var extra: String = enemy.drop if enemy.drop != "" else Fittings.roll_material(enemy.type_id)
				if Trade.is_trade(extra):
					details.append(_skip(L.t("battle.after.appraise_prefix") + Trade.gain_drop(extra, L.t("battle.after.had_spare", { "display_name": enemy.display_name }))))
					continue
				if extra != "" and Goods.is_good(extra):
					Run.goods.append(extra)
				elif extra != "":
					Run.fittings.append(extra)
					Records.note_fitting(extra)
					details.append(_skip(L.t("battle.after.appraise_material", { "drop_name": Fittings.drop_name(extra), "display_name": enemy.display_name })))

		for n in Supplies.stat("extra_drop"):
			if carriers.is_empty():
				break
			var lifted: Enemy = carriers.pick_random()
			var code_name: String = Supplies.supply_name(Supplies.holder("extra_drop"))
			if lifted.weapon != "":
				_stash_enemy_gear(lifted, lifted.weapon)
				details.append(_skip(L.t("battle.after.code_line", { "code_name": code_name, "name": Equipment.item_name(lifted.weapon), "display_name": lifted.display_name })))
			elif Trade.is_trade(lifted.drop):
				details.append(_skip("%s: %s" % [code_name, Trade.gain_drop(lifted.drop, L.t("battle.after.from", { "display_name": lifted.display_name }))]))
			elif Goods.is_good(lifted.drop):
				Run.goods.append(lifted.drop)
				details.append(_skip(L.t("battle.after.code_line", { "code_name": code_name, "name": Goods.good_name(lifted.drop), "display_name": lifted.display_name })))
			else:
				Run.fittings.append(lifted.drop)
				Records.note_fitting(lifted.drop)
				details.append(_skip(L.t("battle.after.code_line", { "code_name": code_name, "name": Fittings.fitting_name(lifted.drop), "display_name": lifted.display_name })))

		var scavenge: int = Notables.party_stat(survivors, "extra_loot_chance")
		if scavenge > 0 and not carriers.is_empty() and randi() % 100 < scavenge:
			var picked_enemy: Enemy = carriers.pick_random()
			var finder: String = Notables.holder_name(survivors, "extra_loot_chance")
			if picked_enemy.weapon != "":
				_stash_enemy_gear(picked_enemy, picked_enemy.weapon)
				details.append(_skip(L.t("battle.after.picked_line", { "finder": finder, "name": Equipment.item_name(picked_enemy.weapon), "display_name": picked_enemy.display_name })))
			elif Trade.is_trade(picked_enemy.drop):
				details.append(_skip(L.t("battle.after.picked", { "finder": finder, "gain_drop": Trade.gain_drop(picked_enemy.drop, L.t("battle.after.from", { "display_name": picked_enemy.display_name })) })))
			elif Goods.is_good(picked_enemy.drop):
				Run.goods.append(picked_enemy.drop)
				details.append(_skip(L.t("battle.after.picked_line", { "finder": finder, "name": Goods.good_name(picked_enemy.drop), "display_name": picked_enemy.display_name })))
			else:
				Run.fittings.append(picked_enemy.drop)
				Records.note_fitting(picked_enemy.drop)
				details.append(_skip(L.t("battle.after.picked_line", { "finder": finder, "name": Fittings.fitting_name(picked_enemy.drop), "display_name": picked_enemy.display_name })))

		_remake_after_win(details)

		if contract.get("boss", "") in ["van", "mid", "final"]:
			var repaid:= Run.repay_loan()
			if repaid != "":
				details.append(repaid)

		if contract.get("boss", "") in ["van", "mid"]:
			var first_mid: bool = contract["boss"] == "van"
			if first_mid:

				Run.beat_mid = true


				Run.van_with_grick = party.any(func(merc): return merc.notable == "glick" and merc not in fallen)
			else:
				Run.beat_second = true

			Run.provisions = Supplies.roll_boss_offers().map(func(id): return { "drop": id })
			if not Run.provisions.is_empty():
				victory_cards.append({ "kind": "note", "icon": "map_chest", "title": L.t("battle.card.leader_supply"), "text": L.t("battle.card.pick_of_three"), "color": GOAL_COLOR })
				details.append(_skip(L.t("battle.after.leader_supply")))
			if first_mid:
				details.append_array(Records.note_mid_boss(Run.origin))

			WorldMap.start_act(1 if first_mid else 2)

			Run.narrate_act = Run.act
			details.append(L.t("battle.after.map_open", { "act_name": WorldMap.act_name(Run.act) }))

		if TrueCalamity.is_gate(contract):
			var gate: String = contract["gate"]
			if gate not in Run.gate_wins:
				Run.gate_wins.append(gate)
			details.append_array(Records.note_gate(gate))

		var dropped: String = contract.get("fitting", "")
		if dropped != "":
			Run.fittings.append(dropped)
			Records.note_fitting(dropped)
			details.append(_skip(L.t("battle.after.got_fitting", { "fitting_name": Fittings.fitting_name(dropped), "fitting_text": Fittings.fitting_text(dropped) })))

			if Supplies.stat("double_drop") > 0 and contract.get("boss", "") == "":
				Run.fittings.append(dropped)
				details.append(_skip(L.t("battle.after.toolbox", { "fitting_name": Fittings.fitting_name(dropped) })))

		for merc in fallen:
			details.append_array(_fittings_of_fallen(merc))

		if contract.get("supply", "") != "" and contract["supply"] not in Run.supplies:
			Supplies.gain(contract["supply"])
			details.append(_skip(L.t("battle.after.got_supply", { "supply_name": Supplies.supply_name(contract["supply"]), "t": L.t(Supplies.SUPPLIES[contract["supply"]]["text"]) })))

		if cleared and not run_ending:
			var final_drop: Dictionary = Calamities.final_spoils(survivors)
			final_spoils_line = L.t("battle.after.final_battle_spoils", { "gear": Equipment.item_name(final_drop["gear"]) if final_drop["gear"] != "" else "—",
				"fitting": Fittings.fitting_name(final_drop["fitting"]) if final_drop["fitting"] != "" else "—" })
		var loot: String = contract.get("loot", "")
		if loot != "":
			Run.stash.append(loot)
			details.append(_skip(L.t("battle.after.spoils_item", { "item_name": Equipment.item_name(loot) })))

		details.append_array(_skip_all(Equipment.new_skill_notes(stash_before)))

		var fit_notice:= Fittings.gained_notice(had[1])
		if fit_notice != "":
			details.append(fit_notice)
		if cleared:

			result_label.text = L.t("battle.result.repelled", { "calamity_name": Calamities.calamity_name(Run.calamity) })
			retry_button.text = L.t(RETRY_TEXT)
			run_over = true
			details = _memorial_lines(true)
			end_heads.append(details[0])


			if Origins.stat(Run.origin, "loan", 0) > 0 and Run.loan_paid >= Origins.LOAN_REPAY.size():
				result_label.text += L.t("battle.result.debt_cleared") if Run.gold >= 0 else L.t("battle.result.debt_cleared_red", { "gold_text": Run.gold_text() })
			elif Run.gold < 0:
				result_label.text += L.t("battle.result.purse_red", { "gold_text": Run.gold_text() })

			if Calamities.CALAMITIES[Run.calamity].get("aftershock", "") != "":
				details.insert(0, Calamities.calamity_text(Run.calamity, "aftershock"))
		elif slain:

			result_label.text = L.t("battle.result.serpent")
			retry_button.text = L.t(RETRY_TEXT)
			run_over = true

			if core_killer != null and not core_killer.is_dead() and core_killer.epithet == "":
				var slayer_name:= core_killer.display_name
				core_killer.set_epithet("serpent_slayer")
				epithet_lines.append(L.t("battle.after.epithet", { "plain_name": MercTypes.shown_name(slayer_name), "called": core_killer.called() }))
			details = _true_clear_lines()

			endless_button.show()
		else:
			result_label.text = L.t("battle.result.victory")
			retry_button.text = L.t("battle.ui.to_camp")
			next_stage = stage + 1

			if contract.has("endless"):
				Endless.after_win()
				result_label.text = L.t("endless.win", { "wins": Endless.wins() })
				if Run.endless_rest:
					details.append(L.t("endless.rest_next"))

			if contract.has("town_duel") or (contract.has("town_guard") and not contract["town_guard"].get("raid", false)):
				retry_button.text = L.t("battle.ui.to_town")

	for id in Run.stash:
		Records.note_relic(id)
	for merc in mercs:
		for id in merc.gear():
			Records.note_relic(id)
	var battle_notices:= rest_lines.duplicate()
	battle_notices.append_array(Records.note_battle(facts))
	for i in battle_notices.size():
		details.insert(i, battle_notices[i])
	if run_over:

		var summary:= _run_summary(won)
		var notices: PackedStringArray
		if contract.has("endless"):

			notices = Endless.finish(party)
		elif Run.serpent:

			summary["gates"] = Run.gate_wins.duplicate()
			summary["serpent_slain"] = slain
			summary["mirror"] = Mirror.heading() if not Run.mirror.is_empty() else ""
			notices = Records.finish_serpent(summary)
			if not slain:
				details.insert(0, L.t("battle.after.already_recorded", { "calamity_name": Calamities.calamity_name(Run.calamity) }))
				end_heads.append(details[0])
		else:
			notices = Records.finish_run(summary)
			if cleared and serpent_was_open and Omens.can_pursue():

				serpent_note = TrueCalamity.pursue_lines()
				if final_spoils_line != "":
					serpent_note.append(final_spoils_line)
				pursue_button.show()
				retry_button.text = L.t("battle.ui.end_here", { "RETRY_TEXT": L.t(RETRY_TEXT) })
			elif cleared and serpent_was_open:

				serpent_note = Omens.quiet_lines()
			elif cleared and Records.serpent_open():

				serpent_note = TrueCalamity.reveal_lines()
		for i in notices.size():
			details.insert(i, notices[i])

		end_notices = battle_notices + notices
		for boss_name in Run.new_bosses:
			details.append(L.t("battle.after.boss_known", { "boss_name": boss_name }))
			end_notices.append(details[-1])
		SaveGame.erase()

		Records.keep_backup()

		var goals:= Records.next_goals(summary) if not contract.has("endless") else PackedStringArray()
		if not goals.is_empty():
			goals_label.text = L.t("battle.result.goals_head") + L.t("battle.result.goals_sep").join(goals)
			goals_label.show()

		if not serpent_note.is_empty():
			goals_label.text = "\n".join(serpent_note)
			goals_label.add_theme_font_size_override("font_size", UI.fs(15))
			goals_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			goals_label.show()

		if slain:
			goals_label.text = "\n".join(true_ledger)
			goals_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			goals_label.show()
		_show_fame()

		details.append("")
		details.append_array(Ledger.lines("run", L.t("battle.after.run_books")))
		result_label.add_theme_font_size_override("font_size", UI.fs(44))
		_fill_journey()

	Run.reward_percent = 0
	Run.win_gold = 0
	result_detail_label.text = "\n".join(details)
	if run_over:

		result_detail_label.add_theme_font_size_override("font_size", UI.fs(16))

	if not epithet_lines.is_empty():
		epithet_label.text = "\n".join(epithet_lines)
		epithet_label.show()
		var fanfare:= AudioStreamPlayer.new()
		fanfare.stream = load("res://sounds/promote.wav")
		fanfare.bus = Settings.SFX_BUS
		add_child(fanfare)
		fanfare.play()


	var detail_rows:= 0
	for detail_line in details:
		detail_rows += 1 + str(detail_line).length() / 60
	result_scroll.custom_minimum_size.y = RESULT_DETAIL_HEIGHT if run_over else minf(detail_rows * RESULT_LINE_HEIGHT + 8.0, RESULT_DETAIL_HEIGHT)
	if not run_over:

		result_stack.add_theme_constant_override("separation", MID_RESULT_GAP)
		result_label.add_theme_font_size_override("font_size", UI.fs(MID_RESULT_TITLE_SIZE))
		result_detail_label.add_theme_font_size_override("font_size", UI.fs(MID_DETAIL_FONT))

		queue_mid_fit(2)
	Run.report = "%s\n%s" % [result_label.text, result_detail_label.text]

	var mid_win:= won and not run_over

	if won and run_over and Effects.enabled and is_inside_tree():
		get_tree().create_timer(FINAL_VICTORY_DELAY).timeout.connect(func():
			if is_inside_tree():
				_play_sound("victory", 1.0, FINAL_VICTORY_DB))
	elif mid_win and Effects.enabled and is_inside_tree():
		pass
	else:
		_play_sound("victory_mid" if mid_win else ("victory" if won else "defeat"))
	_fill_loot_row(had)

	result_title_button.visible = run_over


	if mid_win and Effects.enabled and is_inside_tree():
		_show_result_after_finish(details)
	else:
		if mid_win:
			_show_mid_victory(details)
		result_overlay.show()

	if run_over:
		var story: PackedStringArray = []
		if slain:
			story = Narration.true_clear_lines(not assist_names.is_empty(), true_left < 0)
		elif cleared:
			story = Narration.clear_lines(Run.calamity, Run.fallen_log[0].get("name", "") if not Run.fallen_log.is_empty() else "",
				not serpent_was_open and Records.serpent_open())

			if CursedBlade.ending_line() != "":
				story.append(CursedBlade.ending_line())

			if DragonEgg.ending_line() != "":
				story.append(DragonEgg.ending_line())
		elif not won and not contract.has("endless"):
			story = Narration.wipe_lines(Run.act, Run.gold < 0, Narration.longest_lived())

		if not story.is_empty():
			story.append_array(Narration.dirty_lines())

		result_label.get_parent().hide()

		result_overlay.z_index = 30
		end_screen = RunEnd.open(result_overlay, { "kind": "endless" if contract.has("endless") else ("true_clear" if slain else ("clear" if cleared else "wipe")), "title": result_label.text,
			"heads": end_heads, "story": story, "epithets": epithet_lines, "survivors": _living_mercs(), "notices": end_notices,

			"party": _kit_party(),
			"journey": journey_box, "fame": fame_box, "goals": goals_label,
			"goals_at": RunEnd.LEDGER if slain else (RunEnd.RESULT if not serpent_note.is_empty() else RunEnd.FAME),
			"bar": result_title_button.get_parent().get_parent(),


				"keep": not contract.has("endless") })
		narration = Narration.show(self, story)

		if not won:
			Guide.watch_battle(self)
			Guide.notice(self, "wipe")

	if boss_fx != null and is_instance_valid(boss_fx):
		boss_fx.finale(won)





func _fill_loot_row(had: Array) -> void:
	for child in loot_row.get_children():
		loot_row.remove_child(child)
		child.queue_free()
	var now:= [Run.stash, Run.fittings, Run.supplies, Run.goods, Run.cargo.map(func(one): return one["id"]), Run.consumables]
	var kinds:= ["item", "fitting", "supply", "good", "trade", "consumable"]
	for n in mini(had.size(), kinds.size()):
		var before: Array = had[n].duplicate()
		for id in now[n]:
			if id in before:
				before.erase(id)
			else:
				loot_row.add_child(_loot_card(kinds[n], id))
	loot_row.visible = loot_row.get_child_count() > 0 and not run_over



func _loot_card(kind: String, id: String) -> VBoxContainer:
	var grade:= Grades.COMMON
	var title:= ""
	var sort:= ""
	var picture: Control
	var tip:= ""
	match kind:
		"item":
			grade = Grades.of_item(id)
			title = Equipment.item_name(id)
			sort = L.t("battle.loot.gear") if Equipment.skill(id).is_empty() else L.t("battle.loot.skill", { "skill_name": Equipment.skill_name(id) })
			picture = Grades.item_chip(id, 38)
			tip = "%s\n%s" % [title, Equipment.describe_with_flavor(id)]
		"fitting":
			grade = Fittings.grade_of(id)
			title = Fittings.fitting_name(id)
			sort = L.t("battle.loot.fitting")
			picture = Fittings.chip(id, 38)
			tip = picture.tooltip_text
		"supply":
			grade = Grades.of_supply(id)
			title = Supplies.supply_name(id)
			sort = L.t("battle.loot.supply")
			picture = Supplies.chip(id, 38)
			tip = picture.tooltip_text
		"good":
			grade = Goods.grade_of(id)
			title = Goods.good_name(id)
			sort = L.t("battle.loot.loot")
			picture = Goods.chip(id, 38)
			tip = picture.tooltip_text
		"consumable":

			title = Consumables.item_name(id)
			sort = L.t("battle.loot.consumable")
			picture = Consumables.chip(id, 38)
			tip = picture.tooltip_text
		_:
			title = Trade.good_name(id)
			sort = L.t("battle.loot.trade")
			picture = Trade.chip(id, 38)
			tip = picture.tooltip_text
	var made:= VictoryShow.card(picture, L.t("battle.loot.title", { "title": title, "grade_name": Grades.grade_name(grade) }), Grades.color(grade), sort,
		Grades.color(grade), grade != Grades.COMMON, tip, 14)
	Grades.paint(made.get_child(1), grade)
	if sort.begins_with(L.t("battle.loot.skill_prefix")):
		made.get_child(2).add_theme_color_override("font_color", Grades.color(Grades.RARE))
	made.set_meta("grade", grade)
	return made





func _skip(text: String) -> String:
	screen_skip.append(text)
	return text


func _skip_all(lines: PackedStringArray) -> PackedStringArray:
	for line in lines:
		screen_skip.append(line)
	return lines



func _surrender_card(lines: PackedStringArray) -> Dictionary:
	var icon: String = { Surrender.RANSOM_KIND: "sur_ransom", Surrender.STRIP: "sur_strip", Surrender.HIRE: "sur_hire" }.get(surrender_choice, "sur_spare")
	var title: String = { Surrender.RANSOM_KIND: L.t("battle.card.ransom"), Surrender.STRIP: L.t("battle.card.stripped"), Surrender.HIRE: L.t("battle.card.new_friend") }.get(surrender_choice, L.t("battle.card.let_go"))
	var text: String = { Surrender.RANSOM_KIND: L.t("battle.card.ransom_text"), Surrender.STRIP: L.t("battle.card.strip_text"), Surrender.HIRE: surrender_enemy.display_name }.get(surrender_choice, L.t("battle.card.let_go_text"))
	return { "kind": "note", "icon": icon, "title": title, "text": text, "color": Color(0.95, 0.95, 0.85), "tip": "\n".join(lines) }





const FINISH_HOLD:= 1.2



func _show_result_after_finish(details: PackedStringArray) -> void:
	result_overlay.hide()
	await get_tree().create_timer(Effects.t(FINISH_HOLD)).timeout
	if not is_inside_tree() or not battle_over:
		return
	_play_sound("victory_mid")
	_show_mid_victory(details)
	result_overlay.show()


func _show_mid_victory(details: PackedStringArray) -> void:
	skip_mid_show()
	_hide_tooltip()
	for child in reward_row.get_children():
		reward_row.remove_child(child)
		child.queue_free()

	for line in details:
		if str(line).begins_with(L.t("battle.omen_prefix")):
			victory_cards.append({ "kind": "note", "icon": "omen", "title": L.t("battle.card.omens", { "omens": Run.omens, "NEED": Omens.NEED }),
				"text": L.t("battle.card.stirring"), "color": Omens.COLOR, "tip": line })
			screen_skip.append(line)
	for entry in victory_cards:
		reward_row.add_child(_make_reward_card(entry))
	_arrange_reward_area()

	var fallen_text:= ""
	var notes: PackedStringArray = []
	for line in details:
		if str(line).begins_with(L.t("battle.after.fallen_prefix")):
			fallen_text = "† " + str(line)
		elif line not in screen_skip and str(line) != "":
			notes.append(line)
	fallen_line.text = fallen_text
	fallen_line.visible = fallen_text != ""
	set_mid_notes(notes)
	result_scroll.hide()

	for i in range(details.size() - 1, -1, -1):
		var line:= str(details[i])
		if line != "":
			battle_log.add(turn_number, false, line)
			battle_log.entries[-1]["head"] = L.t("battle.log.result_head")

	if result_label.get_node_or_null("TitleGlow") == null:
		VictoryShow.title_glow(result_label)
	_animate_mid_victory()



func set_mid_notes(notes: PackedStringArray) -> void:
	mid_note_lines = notes
	mid_note_label.text = "\n".join(notes)
	mid_note_label.visible = not notes.is_empty()
	_fill_mid_note_rows(notes, UI.fs(MID_NOTE_FONT))




const MID_NOTE_ICONS:= [["battle.mid_note_icons.0.0", "ui:medal"], ["battle.mid_note_icons.1.0", "tactics_book"], ["battle.mid_note_icons.2.0", "tactics_book"], ["battle.mid_note_icons.3.0", "sickly"], ["battle.mid_note_icons.4.0", "sickly"],
	["battle.mid_note_icons.5.0", "epithet"], ["battle.mid_note_icons.6.0", "epithet"], ["battle.mid_note_icons.7.0", "merit"], ["battle.mid_note_icons.8.0", "hp"], ["HP", "hp"], ["battle.mid_note_icons.10.0", "map_chest"], ["battle.mid_note_icons.11.0", "party"],
	["battle.mid_note_icons.12.0", "quest_courier"], ["battle.mid_note_icons.13.0", "crown_bounty"], ["battle.mid_note_icons.14.0", "omen"], ["battle.mid_note_icons.15.0", "map_boss"], ["battle.mid_note_icons.16.0", "gold"]]
static func mid_note_icon(line: String) -> String:
	for entry in MID_NOTE_ICONS:

		for word in (L.t(entry[0]) if L.has(entry[0]) else String(entry[0])).split("|", false):
			if line.contains(word):
				return entry[1]
	return ""


func _fill_mid_note_rows(lines: PackedStringArray, font_size: int) -> void:

	UI.raw_depth += 1
	_fill_mid_note_rows_raw(lines, font_size)
	UI.raw_depth -= 1


func _fill_mid_note_rows_raw(lines: PackedStringArray, font_size: int) -> void:
	var rows: VBoxContainer = mid_note_label.get_node_or_null("NoteRows")
	if rows == null:
		rows = VBoxContainer.new()
		rows.name = "NoteRows"
		rows.set_anchors_preset(Control.PRESET_FULL_RECT)
		rows.add_theme_constant_override("separation", mid_note_label.get_theme_constant("line_spacing"))
		rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mid_note_label.add_child(rows)
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	mid_note_label.self_modulate.a = 0.0
	var line_height: float = mid_note_label.get_theme_font("font").get_height(font_size)
	for line in lines:
		var row:= HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 6)
		row.custom_minimum_size.y = line_height
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon:= mid_note_icon(line)
		var icon_size: int = font_size + 3
		if icon.begins_with("ui:"):
			row.add_child(UI.ui_icon(icon.trim_prefix("ui:"), icon_size))
		elif icon != "" and Icons.texture(icon) != null:
			var chip:= Icons.chip(icon, "", "", icon_size)
			chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(chip)
		var text:= UI.make_label(line if icon != "" or line.begins_with(L.t("battle.note_paren")) else L.t("battle.note_bullet") + line, font_size)
		text.add_theme_color_override("font_color", SUB_COLOR)
		text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(text)
		rows.add_child(row)



func _arrange_reward_area() -> void:
	var width: float = maxf(get_viewport_rect().size.x - 40.0, 600.0)
	var step: float = VictoryShow.CARD_WIDTH + VictoryShow.CARD_GAP
	var money_width: float = reward_row.get_child_count() * step
	var loot_count:= loot_row.get_child_count()
	var per_line: int = maxi(int((width + VictoryShow.CARD_GAP) / step), 1)
	loot_row.custom_minimum_size.x = mini(loot_count, per_line) * step - VictoryShow.CARD_GAP if loot_count > 0 else 0.0
	reward_area.vertical = money_width + loot_count * step > width
	reward_row.visible = reward_row.get_child_count() > 0
	reward_area.visible = reward_row.get_child_count() + loot_count > 0



func _make_reward_card(entry: Dictionary) -> VBoxContainer:
	match entry["kind"]:
		"gold":
			return VictoryShow.gold_card(entry["title"], entry["value"], entry.get("tip", ""))
		"merit":
			var made:= VictoryShow.card(VictoryShow.icon("merit", 34), "%d" % entry["value"], VictoryShow.MERIT_COLOR, L.t("battle.card.merit"),
				VictoryShow.MERIT_COLOR, true, L.t("battle.card.merit_tip", { "entry": entry["value"] }), 24)
			made.set_meta("count_to", int(entry["value"]))
			made.set_meta("count_plain", true)
			return made
	var note:= VictoryShow.note_card(entry.get("icon", "medal"), entry["title"], entry.get("text", ""), entry.get("color", VictoryShow.NOTE_COLOR))
	if entry.has("tip"):
		note.tooltip_text = entry["tip"]
	return note



func _animate_mid_victory() -> void:
	var cards: Array = reward_row.get_children() + loot_row.get_children()
	if not Effects.enabled:
		return

	result_label.pivot_offset = result_label.size / 2.0
	result_label.scale = Vector2(0.6, 0.6)
	result_label.modulate.a = 0.0
	var head:= create_tween().set_parallel(true)
	head.tween_property(result_label, "scale", Vector2.ONE, Effects.t(0.45)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	head.tween_property(result_label, "modulate:a", 1.0, Effects.t(0.25))
	mid_tweens.append(head)
	var glow: Control = result_label.get_node_or_null("TitleGlow")
	if glow != null:
		var pulse:= create_tween().set_loops()
		pulse.tween_property(glow, "modulate:a", 0.55, Effects.t(0.9)).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(glow, "modulate:a", 1.0, Effects.t(0.9)).set_trans(Tween.TRANS_SINE)

	if not get_tree().process_frame.is_connected(_start_confetti):
		get_tree().process_frame.connect(_start_confetti, CONNECT_ONE_SHOT)

	var start:= Effects.t(0.55)
	for i in cards.size():
		var one: Control = cards[i]
		one.modulate.a = 0.0
		one.scale = Vector2(0.7, 0.7)
		var delay: float = start + Effects.t(0.16) * i
		var pop:= create_tween().set_parallel(true)
		pop.tween_property(one, "modulate:a", 1.0, Effects.t(0.2)).set_delay(delay)
		pop.tween_property(one, "scale", Vector2.ONE, Effects.t(0.3)).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		mid_tweens.append(pop)
		var main: Label = one.get_child(1)
		if one.has_meta("count_to"):
			var goal: int = one.get_meta("count_to")
			var plain: bool = one.get_meta("count_plain", false)
			main.text = "0" if plain else L.t("battle.card.plus_zero")
			var count:= create_tween()
			count.tween_interval(delay)
			count.tween_method(func(value: float): main.text = ("%d" % roundi(value)) if plain else L.t("battle.card.plus", { "v1": roundi(value) }), 0.0, float(goal), Effects.t(0.6)).set_ease(Tween.EASE_OUT)
			count.tween_callback(func(): Sfx.play("sell"))
			mid_tweens.append(count)
		elif one.has_meta("grade"):
			var rare: bool = one.get_meta("grade") != Grades.COMMON
			var shine:= create_tween()
			shine.tween_interval(delay)
			shine.tween_callback(func(): Sfx.play("supply_rare" if rare else "supply"))
			if rare:

				var style: StyleBoxFlat = one.get_meta("card_style")
				shine.tween_method(func(size_now: float):
					style.shadow_size = roundi(size_now)
					one.queue_redraw(), 24.0, 9.0, Effects.t(0.7))
			mid_tweens.append(shine)



func _start_confetti() -> void:
	if not is_instance_valid(result_label) or not result_overlay.visible or not Effects.enabled:
		return
	var at: Vector2 = result_label.get_global_rect().get_center() - result_overlay.get_global_rect().position
	confetti_nodes = VictoryShow.confetti(result_overlay, at)
	for one in confetti_nodes:
		result_overlay.move_child(one, 0)



func skip_mid_show() -> void:
	for tween in mid_tweens:
		if tween is Tween and tween.is_valid():
			tween.kill()
	mid_tweens.clear()
	for one in confetti_nodes:
		if is_instance_valid(one):
			one.queue_free()
	confetti_nodes.clear()
	if not is_instance_valid(reward_row) or not reward_area.visible:
		return
	result_label.scale = Vector2.ONE
	result_label.modulate.a = 1.0
	for one in reward_row.get_children() + loot_row.get_children():
		one.modulate.a = 1.0
		one.scale = Vector2.ONE
		if one.has_meta("count_to"):
			one.get_child(1).text = ("%d" % int(one.get_meta("count_to"))) if one.get_meta("count_plain", false) else L.t("battle.card.plus", { "v1": int(one.get_meta("count_to")) })
		if one.has_meta("card_style"):
			var style: StyleBoxFlat = one.get_meta("card_style")
			style.shadow_size = 9 if style.shadow_size > 0 else 0
			one.queue_redraw()



func open_options() -> Control:
	var overlay:= OptionsMenu.open(self, null, _update_detail_button)
	_add_battle_options(overlay)
	return overlay



func _add_battle_options(overlay: Control) -> void:
	var box:= overlay.find_child("Box", true, false) as VBoxContainer
	if box == null:
		return
	var head:= UI.make_label(L.t("battle.options.head"), 16)
	head.name = "BattleOptionsHead"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_theme_color_override("font_color", GOAL_COLOR)
	box.add_child(head)
	box.move_child(head, 0)
	var flow:= HFlowContainer.new()
	flow.name = "BattleOptions"
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	box.add_child(flow)
	box.move_child(flow, 1)
	var shut:= func():
		if is_instance_valid(overlay):
			overlay.queue_free()
		_update_detail_button()
	var add:= func(text: String, action: Callable, button_name: String) -> Button:
		var button:= Button.new()
		button.name = button_name
		button.text = text
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(150, UI.PRESS_MIN)
		button.pressed.connect(action)
		flow.add_child(button)
		return button
	add.call(L.t("battle.ui.log"), func():
		shut.call()
		open_log(), "OptionsLog")
	var detail: Button = add.call(detail_button.text, func(): pass, "OptionsDetail")
	detail.tooltip_text = L.t("battle.ui.detail_tip")
	detail.pressed.connect(func():
		toggle_card_detail()
		detail.text = detail_button.text)
	if can_retreat_here() and not battle_over and not fleeing:
		var flee: Button = add.call(L.t("battle.ui.retreat"), func():
			shut.call()
			_act("press_retreat", []), "OptionsRetreat")
		flee.tooltip_text = L.t("battle.ui.retreat_tip")
		flee.disabled = input_locked or enemy_phase

	if Dev.available():
		var candidates: Array = Contracts.stage_encounters(stage)
		var entries: Array = [[L.t("battle.dev.prev"), _dev_change_stage.bind(-1)],
			[L.t("battle.dev.variant", { "v1": candidates.find(encounter) + 1, "size": candidates.size() }), _dev_next_variant],
			[L.t("battle.dev.next"), _dev_change_stage.bind(1)]]

		entries.append_array([[L.t("dev.battle.hit_one", { "n": DEV_HIT }), _dev_pick_hit], [L.t("dev.battle.hit_all", { "n": DEV_HIT }), _dev_hit_all],
			[L.t("dev.battle.block_all", { "n": DEV_HIT }), _dev_block_all]])
		if Dev.active():
			entries.append_array([[L.t("dev.battle.energy"), _dev_fill_energy], [L.t("dev.battle.draw1"), _dev_draw.bind(1)],
				[L.t("dev.battle.draw5"), _dev_draw.bind(5)], [L.t("dev.battle.heal"), _dev_heal_all], [L.t("dev.battle.card"), _dev_pick_card]])
		for entry in entries:
			var action: Callable = entry[1]
			add.call(entry[0], func():
				shut.call()
				action.call(), "OptionsDev")
	var line:= HSeparator.new()
	box.add_child(line)
	box.move_child(line, 2)



func _show_fame() -> void:
	RunEnd.fill_fame(fame_box)



func _run_summary(cleared: bool) -> Dictionary:
	var survivors:= []
	for merc in _crew():
		survivors.append({
			"name": merc.called(), "job": merc.job_name, "tier": merc.tier, "path": Paths.path_name(merc.path),
			"survived": merc.battles_survived, "line": merc.line(), "about": merc.about(), "epithet": merc.epithet,

			"path_id": merc.path, "type_id": merc.type_id, "pack": SaveGame.pack_merc(merc) })

	var fallen_list:= []
	for entry in Run.fallen_log:
		var listed: Dictionary = entry.duplicate(true)
		listed.erase("pack")

		listed["heir"] = Heirlooms.fallen_note(str(entry.get("name", "")))
		fallen_list.append(listed)
	return {
		"origin": Run.origin, "calamity": Run.calamity, "difficulty": Run.difficulty,
		"heir_lines": Heirlooms.bearer_lines(_living_mercs()),
		"cleared": cleared, "battle": stage + 1, "gold": Run.gold, "beat_mid": Run.beat_mid, "beat_second": Run.beat_second,

		"ever_debt": Run.ever_debt,

		"place": WorldMap.place_text() if not Run.map.is_empty() else "",
		"survivors": survivors, "fallen": fallen_list,
		"vows": Run.vows.duplicate(), "broken_vows": Run.broken_vows.duplicate(), "helps": Run.helps.duplicate(), "hidden": Run.hidden_facts(),
		"journey": journey_entries(),

		"supplies": Run.supplies.duplicate(),

		"squares": Run.squares, "elites": Run.elites_slain, "gear_fame": Run.gear_fame, "named": Run.named.duplicate(),

		"deeds": Deeds.top(),

		"stats": Tally.top(),

		"play_seconds": int(Run.play_seconds),

		"omens": Run.omens, "omen_extra": Run.omen_extra,

		"fled": Run.flees, "trade_profit": Trade.profit(),

		"captured": Run.captures, "spared": Run.spared, "mercy_fame": Run.mercy_fame,

		"dirty": Run.dirty_done.duplicate(true), "quest_fame": Run.quest_fame, "duel_best": Run.duel_best,

		"fame_bet": Run.fame_bet, "fame_bet_bonus": Run.fame_bet_bonus,
	}




func queue_mid_fit(frames: int) -> void:
	mid_fit_left = maxi(mid_fit_left, frames)
	if not get_tree().process_frame.is_connected(_mid_fit_tick):
		get_tree().process_frame.connect(_mid_fit_tick)


func _mid_fit_tick() -> void:
	_fit_mid_result()
	mid_fit_left -= 1
	if mid_fit_left <= 0 and get_tree().process_frame.is_connected(_mid_fit_tick):
		get_tree().process_frame.disconnect(_mid_fit_tick)


func _fit_mid_result() -> void:
	if run_over or not is_instance_valid(result_stack) or not result_overlay.visible:
		return

	if not result_scroll.visible:
		_fit_mid_notes()
		return
	var width: float = result_stack.size.x - 24.0
	var font: Font = result_detail_label.get_theme_font("font")
	var gap: int = result_stack.get_theme_constant("separation")

	var others:= 0.0
	var shown:= 0
	for child in result_stack.get_children():
		if child is Control and child.visible:
			shown += 1
			if child != result_scroll:
				others += child.get_combined_minimum_size().y
	var room: float = result_stack.size.y - others - gap * maxi(shown - 1, 0) - 4.0
	var need:= 0.0
	for font_size in range(UI.fs(MID_DETAIL_FONT), UI.fs(MID_DETAIL_FONT_MIN) - 1, -1):
		result_detail_label.add_theme_font_size_override("font_size", font_size)
		var line_height: float = font.get_height(font_size)
		var lines: int = roundi(font.get_multiline_string_size(result_detail_label.text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size).y / line_height)
		need = lines * (line_height + result_detail_label.get_theme_constant("line_spacing")) + 6.0
		if need <= room:
			break
	result_scroll.custom_minimum_size.y = minf(need, maxf(room, 60.0))




func _fit_mid_notes() -> void:
	if mid_note_lines.is_empty():
		return
	var width: float = maxf(result_stack.size.x - 24.0, 200.0)
	var font: Font = mid_note_label.get_theme_font("font")
	var gap: int = result_stack.get_theme_constant("separation")
	var others:= 0.0
	var shown:= 0
	for child in result_stack.get_children():
		if child is Control and child.visible:
			shown += 1
			if child != mid_note_label:
				others += child.get_combined_minimum_size().y
	var room: float = result_stack.size.y - others - gap * maxi(shown - 1, 0) - 4.0
	var spacing: int = mid_note_label.get_theme_constant("line_spacing")
	var measure:= func(text: String, font_size: int) -> float:
		var line_height: float = font.get_height(font_size)
		var rows: int = roundi(font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size).y / line_height)
		return rows * (line_height + spacing)
	var lines: PackedStringArray = mid_note_lines.duplicate()
	var text:= "\n" \
		.join(lines)
	var font_size:= UI.fs(MID_NOTE_FONT)
	while font_size > UI.fs(MID_NOTE_FONT_MIN) and measure.call(text, font_size) > room:
		font_size -= 1
	while lines.size() > 1 and measure.call(text, font_size) > room:
		lines.remove_at(lines.size() - 1)
		text = "\n" \
		.join(lines) + L.tn("battle.result.more_in_log", int(mid_note_lines.size() - lines.size()), { "v1": (mid_note_lines.size() - lines.size()) })
	mid_note_label.add_theme_font_size_override("font_size", font_size)
	mid_note_label.text = text
	_fill_mid_note_rows(text.split("\n"), font_size)




func _fill_merit_row(before: Dictionary) -> void:
	for child in merit_row.get_children():
		child.queue_free()
	merit_bars.clear()
	var newly_ready:= false
	for merc in mercs:
		var box:= VBoxContainer.new()
		box.custom_minimum_size.x = 132
		box.add_theme_constant_override("separation", 1)
		merit_row.add_child(box)
		var name_label:= UI.make_label(MercTypes.shown_name(merc.display_name), 15)

		if merc in epithet_mercs:
			name_label.text = merc.called()
			name_label.add_theme_font_size_override("font_size", UI.fs(20))
			name_label.add_theme_color_override("font_color", GOAL_COLOR)
		box.add_child(name_label)
		if merc.is_dead() or not before.has(merc):
			box.modulate = Color(1, 1, 1, 0.4)
			box.add_child(UI.make_label(L.t("battle.merit.fell"), 13))
			continue

		var need: int = merc.merit_goal()
		var ready_now: bool = merc.can_promote() or merc.can_drill()
		var bar:= ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(124, 14)
		bar.max_value = maxi(need, 1)
		bar.value = mini(before[merc], bar.max_value)
		var fill:= StyleBoxFlat.new()
		fill.bg_color = Color(1.0, 0.82, 0.3) if ready_now else Color(0.55, 0.7, 0.95)
		bar.add_theme_stylebox_override("fill", fill)
		bar.visible = need > 0
		box.add_child(bar)
		var count:= Icons.number("merit", L.t("battle.merit.word"), "%d / %d" % [merc.merit, need] if need > 0 else str(merc.merit),
			L.t("battle.merit.tip"), 16, 14, Color(1.0, 0.82, 0.3) if ready_now else Color.WHITE)
		if merc.drill_count_text() != "":
			count.add_child(UI.make_label(merc.drill_count_text(), 12))
		box.add_child(count)
		if ready_now:
			var ready:= UI.make_label(L.t("battle.merit.can_promote") if merc.can_promote() else L.t("battle.merit.can_drill"), 15 if merc.can_promote() else 13)
			ready.add_theme_color_override("font_color", Color(1.0, 0.82, 0.3))
			box.add_child(ready)

			if merc.can_promote():
				_glow_merit_box(box)
			newly_ready = newly_ready or before[merc] < need
		merit_bars.append([bar, mini(merc.merit, bar.max_value)])
		if Effects.enabled:
			create_tween().tween_property(bar, "value", float(mini(merc.merit, bar.max_value)), Effects.t(1.0)).set_ease(Tween.EASE_OUT).set_delay(Effects.t(0.3))
		else:
			bar.value = mini(merc.merit, bar.max_value)
	if newly_ready and Effects.enabled:
		_play_sound("buff")



func _glow_merit_box(box: Control) -> void:
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.82, 0.3, 0.1)
	style.border_color = Color(1.0, 0.82, 0.3)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(1.0, 0.75, 0.2, 0.5)
	style.shadow_size = 8
	box.draw.connect(func(): box.draw_style_box(style, Rect2(Vector2(-6, -3), box.size + Vector2(12, 6))))
	box.queue_redraw()
	if Effects.enabled:
		var pulse:= box.create_tween().set_loops()
		pulse.tween_method(func(alpha: float):
			style.shadow_color.a = alpha
			box.queue_redraw(), 0.25, 0.7, Effects.t(0.8)).set_trans(Tween.TRANS_SINE)
		pulse.tween_method(func(alpha: float):
			style.shadow_color.a = alpha
			box.queue_redraw(), 0.7, 0.25, Effects.t(0.8)).set_trans(Tween.TRANS_SINE)



func skip_merit_bars() -> void:
	for pair in merit_bars:
		if is_instance_valid(pair[0]):
			pair[0].value = pair[1]




func journey_entries() -> Array:
	return RunEnd.journey_entries(mercs.filter(func(merc): return not merc.is_dead() and not merc.escort))




func _fill_journey() -> void:
	RunEnd.fill_journey(journey_box, journey_entries())



func _memorial_lines(cleared: bool) -> PackedStringArray:
	var lines: PackedStringArray = []
	if cleared:
		var leader_name:= ""
		for enemy in enemies:
			if enemy.is_leader:
				leader_name = enemy.display_name
		lines.append(L.t("battle.memorial.slain", { "v1": (leader_name if leader_name != "" else L.t("battle.memorial.enemy")) }))
		lines.append("")
		lines.append(L.t("battle.memorial.survivors"))
		for merc in _living_mercs():
			lines.append(L.t("battle.memorial.survivor", { "called": merc.called(), "job_name": merc.job_name, "repeat": "★".repeat(merc.tier), "battles_survived": merc.battles_survived }))
	if not Run.supplies.is_empty():
		lines.append("")
		lines.append(L.t("battle.memorial.supplies", { "join": L.t("battle.sep.comma").join(Run.supplies.map(func(id): return Supplies.supply_name(id))) }))
	lines.append("")
	lines.append(L.t("battle.memorial.fallen") if not Run.fallen_log.is_empty() else L.t("battle.memorial.no_fallen"))

	for entry in Run.fallen_log:
		lines.append(L.t("battle.memorial.fallen_one", { "entry": entry["name"], "entry2": entry["job"], "repeat": "★".repeat(entry["tier"]), "entry4": entry["survived"], "entry5": entry["battle"] }) + Records.slayer_suffix(entry))
	return lines



func _on_result_button_pressed() -> void:
	if run_over:

		FarewellView.then(self, func():
			new_run(Run.origin, Run.difficulty, Run.vows)
			SceneSwap.go(get_tree(), UI.CAMP_SCENE))
		return
	else:
		stage = next_stage
		dev_variant = -1
		Run.place = Quests.place_after_battle(contract, battle_won)
		Run.contract = {}
	SceneSwap.go(get_tree(), UI.CAMP_SCENE)




func pursue_serpent() -> void:

	Records.hold_farewells()

	Run.pursuit_again = Records.has_pursued()
	Records.note_pursued()
	TrueCalamity.begin(true)

	Run.narrate_act = TrueCalamity.ACT
	run_over = false
	stage += 1
	dev_variant = -1
	Run.contract = {}
	Run.camp_state = {}
	Run.place = "camp"
	SaveGame.save("camp")
	SceneSwap.go(get_tree(), UI.CAMP_SCENE)




func start_endless() -> void:

	Records.hold_farewells()
	Endless.start()
	run_over = false
	stage += 1
	dev_variant = -1
	SaveGame.save("camp")
	SceneSwap.go(get_tree(), UI.CAMP_SCENE)




func _true_clear_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	lines.append(L.t("battle.true.still"))

	lines.append(L.t(NarrationTexts.CALMED))
	if core_killer_name != "":
		lines.append(L.t("battle.true.mirror_killer", { "core_killer_name": MercTypes.shown_name(core_killer_name) }))
	elif core_killer != null:
		lines.append(L.t("battle.true.killer", { "called": core_killer.called() }))
	lines.append(L.t("battle.true.four_over", { "calamity_names": TrueCalamity.calamity_names() }))
	if not Run.mirror.is_empty():
		if not assist_names.is_empty():
			lines.append(L.t("battle.true.fought_with", { "join": L.t("battle.sep.comma").join(Array(assist_names).map(func(one): return MercTypes.shown_name(one))) }))
		lines.append(L.t("battle.true.mirror_line", { "heading": Mirror.heading(), "v2": L.t("battle.true.made_way") if "mirror" in Run.gate_wins else L.t("battle.true.never_met") }))

	true_ledger = PackedStringArray([L.t("battle.true.ledger_head")])
	var rows: Array = TrueCalamity.ledger(Run.wages(party), Run.fallen_log.size())
	var parts: PackedStringArray = []
	for row in rows.slice(0, rows.size() - 1):
		parts.append("%s %s%d" % [row[0], L.t("battle.change.plus") if row[1] > 0 else "−", absi(row[1])])
	true_ledger.append(L.t("battle.sep.wide").join(parts))
	var left: int = rows[-1][1]
	true_left = left
	true_ledger.append(L.t("battle.true.left", { "v1": "−" if left < 0 else L.t("battle.change.plus"), "absi": absi(left), "v3": L.t("battle.true.red") if left < 0 else (L.t("battle.true.even") if left == 0 else L.t("battle.true.black")) }))

	Run.earn("contract", maxi(left, mini(-Run.gold, 0)) if left < 0 else left)

	var totals:= Run.book_totals("run")

	true_ledger.append(L.t("battle.true.time", { "time_text": Tally.time_text(Run.play_seconds) }))
	true_ledger.append(L.t("battle.true.run_books", { "totals": totals[0], "totals2": totals[1], "v3": L.t("battle.change.plus") if totals[0] >= totals[1] else "−", "absi": absi(totals[0] - totals[1]), "v5": L.t("battle.true.moneylender", { "debt": Run.debt() }) if Run.gold < 0 else "" }))
	end_heads = lines.duplicate()
	lines.append("")
	lines.append_array(_memorial_lines(true))
	return lines


func _go_to_title() -> void:

	FarewellView.then(self, func(): SceneSwap.go(get_tree(), UI.TITLE_SCENE))






func _dev_change_stage(step: int) -> void:
	if step > 0:


		if battle_over:
			_on_result_button_pressed()
			return
		for enemy in enemies:
			enemy.hp = 0
		_resolve_deaths()
		_refresh_ui()
		return
	stage = posmod(stage + step, Contracts.TOTAL_BATTLES)
	dev_variant = 0
	get_tree().reload_current_scene()



func _dev_next_variant() -> void:
	var candidates: Array = Contracts.stage_encounters(stage)
	dev_variant = (candidates.find(encounter) + 1) % candidates.size()
	get_tree().reload_current_scene()







func scenery_id() -> String:
	var info: Dictionary = contract.duplicate() if not contract.is_empty() and contract.get("encounter", []) == encounter else {}
	if String(info.get("faction", "")) == "" and not enemies.is_empty():
		info["faction"] = enemies[0].faction
	return Scenery.for_battle(info)

func _build_ui() -> void:
	theme = UI.make_theme()
	add_child(UI.make_background(scenery_id()))

	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)

	var safe:= UI.safe_margins(get_viewport())
	for side in [["left", safe.position.x], ["top", safe.position.y], ["right", safe.size.x], ["bottom", safe.size.y]]:

		var extra: float = { "top": -2.0, "bottom": HAND_BOTTOM_ROOM }.get(side[0], 0.0)
		margin.add_theme_constant_override("margin_" + side[0], int(SCREEN_MARGIN + extra + side[1]))
	add_child(margin)

	var root:= VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)
	content = margin
	UI.guard_screen(margin)
	if not get_viewport().size_changed.is_connected(_fit_top_marks):
		get_viewport().size_changed.connect(_fit_top_marks)




	var top:= HBoxContainer.new()
	top.name = "TopBar"
	top.custom_minimum_size.y = Supplies.SLOT
	top.add_theme_constant_override("separation", 8)
	root.add_child(top)
	var top_left:= HBoxContainer.new()
	top_left.add_theme_constant_override("separation", 8)
	top.add_child(top_left)

	var options_button:= OptionsMenu.make_open_button(null)
	options_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	options_button.pressed.connect(open_options)

	var help:= Guide.help_button(self, "battle")
	help.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_left.add_child(help)

	var stage_text:= L.t("battle.ui.stage", { "place_text": WorldMap.place_text(), "v2": stage + 1 }) if not Run.map.is_empty() else L.t("battle.ui.stage_plain", { "v1": (stage + 1) })

	if contract.has("endless"):
		stage_text = Endless.title()
	if is_duel():
		stage_text = L.t("battle.ui.duel_prefix") + stage_text
	if Run.difficulty > 0:
		stage_text += L.t("battle.ui.hardship", { "difficulty": Run.difficulty })

	var stage_line:= Icons.skull_label("%s %s" % [stage_text, "☠".repeat(contract.get("skulls", 0))], 18)
	stage_line.name = "StageLine"

	stage_line.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top_left.add_child(stage_line)

	supply_row = Supplies.row(20, SUPPLY_ICON)
	supply_row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	supply_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	supply_row.custom_minimum_size.x = _supply_row_width()


	var hidden_buttons:= Control.new()
	hidden_buttons.name = "MovedToOptions"
	hidden_buttons.visible = false
	add_child(hidden_buttons)
	deck_button = Button.new()
	deck_button.focus_mode = Control.FOCUS_NONE
	deck_button.pressed.connect(_show_deck)
	hidden_buttons.add_child(deck_button)

	detail_button = Button.new()
	detail_button.focus_mode = Control.FOCUS_NONE
	detail_button.tooltip_text = L.t("battle.ui.detail_tip")
	detail_button.pressed.connect(toggle_card_detail)
	hidden_buttons.add_child(detail_button)
	_update_detail_button()
	message_label = UI.make_label("", 18)
	message_label.name = "MessageLine"
	message_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	message_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	message_label.clip_text = true

	message_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

	UI.fit_text(message_label, 18, 13)
	message_label.add_theme_color_override("font_color", SUB_COLOR)
	message_label.add_theme_stylebox_override("normal", UI.text_band(0.55))
	top.add_child(message_label)


	top.add_child(_make_pouch_column())



	var party_deck:= Button.new()
	party_deck.name = "BattleDeckButton"
	party_deck.text = L.t("header.deck")
	party_deck.icon = Icons.texture("deck")
	party_deck.add_theme_constant_override("icon_max_width", UI.px(22))
	party_deck.add_theme_font_size_override("font_size", UI.fs(16))
	party_deck.focus_mode = Control.FOCUS_NONE
	party_deck.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	party_deck.custom_minimum_size = Vector2(0, UI.PRESS_MIN)
	party_deck.tooltip_text = L.t("header.deck_tip")
	party_deck.pressed.connect(func():
		var old:= get_node_or_null("DeckView")
		if old != null:
			old.queue_free()
			return
		DeckView.open(self, null, DeckView.BY_OWNER))
	top.add_child(party_deck)
	top.add_child(options_button)

	var top_marks:= HBoxContainer.new()
	top_marks.name = "TopMarks"
	top_marks.add_theme_constant_override("separation", 6)
	top_marks.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(top_marks)
	top.move_child(party_deck, -1)
	top.move_child(options_button, -1)
	top.move_child(top_marks, message_label.get_index())

	if contract.has("defend"):
		defend_label = UI.make_label("", 20)
		defend_label.name = "DefendLine"
		defend_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		defend_label.add_theme_color_override("font_color", Quests.COLOR)
		defend_label.mouse_filter = Control.MOUSE_FILTER_STOP
		defend_label.tooltip_text = L.t("battle.ui.defend_tip")

		UI.fit_text(defend_label, 20, 13)
		top_marks.add_child(defend_label)

	if night_watch_battle:
		watch_mark = _make_watch_mark()
		top_marks.add_child(watch_mark)

	if lullaby_on():
		lullaby_mark = _make_lullaby_mark()
		top_marks.add_child(lullaby_mark)

	if volley_on():
		volley_mark = _make_volley_mark()
		top_marks.add_child(volley_mark)



	var strip:= VBoxContainer.new()
	strip.name = "LeftStrip"
	strip.custom_minimum_size.x = LEFT_STRIP_WIDTH
	strip.alignment = BoxContainer.ALIGNMENT_END
	strip.add_theme_constant_override("separation", 6)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var orb_row:= HBoxContainer.new()
	orb_row.name = "OrbRow"
	orb_row.alignment = BoxContainer.ALIGNMENT_CENTER
	orb_row.add_theme_constant_override("separation", 6)
	orb_row.add_child(_make_energy_orb())
	strip.add_child(orb_row)



	draw_label = Icons.number("deck", L.t("battle.ui.draw_pile"), "", L.t("battle.ui.draw_pile_tip"), PILE_ICON, PILE_FONT)


	var draw_row:= HBoxContainer.new()
	draw_row.alignment = BoxContainer.ALIGNMENT_CENTER
	draw_row.add_theme_constant_override("separation", 6)
	draw_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw_row.add_child(_pile_with_caption(draw_label, L.t("battle.ui.draw_pile")))
	strip.add_child(draw_row)

	draw_label.tooltip_text = ""
	draw_label.mouse_filter = Control.MOUSE_FILTER_STOP
	draw_label.mouse_entered.connect(func(): _show_pile(draw_label, draw_pile, L.t("battle.ui.draw_pile"), L.t("battle.ui.draw_pile_note")))
	draw_label.mouse_exited.connect(_hide_pile)
	var main:= VBoxContainer.new()
	main.name = "MainColumn"
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 6)
	main.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(main)





	var field_room:= Control.new()
	field_room.name = "FieldRoom"
	field_room.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main.add_child(field_room)
	var field:= HBoxContainer.new()
	field.name = "Field"
	field.set_anchors_preset(Control.PRESET_FULL_RECT)
	field.grow_vertical = Control.GROW_DIRECTION_BEGIN

	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field_room.add_child(field)


	var strip_safe:= UI.safe_margins(get_viewport())
	supply_row.position = Vector2(SCREEN_MARGIN + strip_safe.position.x + SUPPLY_STRIP_X, SCREEN_MARGIN - 2.0 + strip_safe.position.y + SUPPLY_STRIP_Y)
	supply_row.size = Vector2(_supply_row_width(), SUPPLY_ICON)
	supply_row.z_index = 2
	add_child(supply_row)

	supply_row.custom_minimum_size.x = _supply_row_width()
	supply_row.set_meta("one_line_width", _supply_row_width())
	Supplies.fill_row(supply_row, 20)

	var ally_side:= VBoxContainer.new()
	ally_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ally_side.alignment = BoxContainer.ALIGNMENT_END
	ally_side.add_theme_constant_override("separation", 0)
	field.add_child(ally_side)

	_make_siege_side(field)
	ally_row = HBoxContainer.new()
	ally_row.add_theme_constant_override("separation", view_gap)
	ally_side.add_child(ally_row)
	for merc in mercs:
		var view:= _make_combatant_view(merc, false)
		merc_views[merc] = view
		view.clicked.connect(func(clicked_view): _act("_on_merc_clicked", [_ref(clicked_view)]))
		ally_row.add_child(view)

	if egg_unit != null:
		var egg_side:= VBoxContainer.new()
		egg_side.name = "EggSide"
		egg_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
		egg_side.alignment = BoxContainer.ALIGNMENT_END
		egg_side.add_theme_constant_override("separation", 0)
		field.add_child(egg_side)
		field.move_child(egg_side, ally_side.get_index())
		egg_view = _make_combatant_view(egg_unit, false)
		egg_view.name = "EggView"
		merc_views[egg_unit] = egg_view
		egg_view.clicked.connect(func(clicked_view): _act("_on_merc_clicked", [_ref(clicked_view)]))
		egg_side.add_child(egg_view)

	if DeadBand.soul_path(mercs):
		altar_side = VBoxContainer.new()
		altar_side.name = "AltarSide"
		altar_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
		altar_side.alignment = BoxContainer.ALIGNMENT_END
		altar_side.add_theme_constant_override("separation", 0)
		field.add_child(altar_side)
		field.move_child(altar_side, 0)

	var swap_holder:= Control.new()
	swap_holder.name = "SwapHolder"
	swap_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ally_side.add_child(swap_holder)
	swap_row = HBoxContainer.new()
	swap_row.name = "SwapRow"
	swap_row.add_theme_constant_override("separation", 0)
	swap_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	swap_row.set_anchors_preset(Control.PRESET_TOP_WIDE)
	swap_row.position.y = -_swap_lift()
	swap_row.z_index = 0
	swap_holder.add_child(swap_row)

	var fence_side:= VBoxContainer.new()
	fence_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fence_side.alignment = BoxContainer.ALIGNMENT_END
	fence_side.add_theme_constant_override("separation", 0)
	field.add_child(fence_side)
	fence_row = HBoxContainer.new()
	fence_row.name = "FenceRow"
	fence_row.add_theme_constant_override("separation", 2)
	fence_row.alignment = BoxContainer.ALIGNMENT_END
	fence_side.add_child(fence_row)
	var fence_footer:= Control.new()
	fence_footer.custom_minimum_size.y = SWAP_ROW_HEIGHT
	fence_side.add_child(fence_footer)

	var gap:= Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.custom_minimum_size.x = SIDE_GAP
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_child(gap)

	var enemy_side:= VBoxContainer.new()
	enemy_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_side.alignment = BoxContainer.ALIGNMENT_END
	enemy_side.add_theme_constant_override("separation", 0)
	field.add_child(enemy_side)
	enemy_row = HBoxContainer.new()


	enemy_row.add_theme_constant_override("separation", -12 if enemies.any(func(enemy): return enemy.faction == "serpent") else view_gap)
	enemy_side.add_child(enemy_row)
	for enemy in enemies:
		var view:= _make_combatant_view(enemy, true)
		view.clicked.connect(func(clicked_view): _act("_on_enemy_clicked", [_ref(clicked_view)]))
		enemy_views.append(view)
		enemy_row.add_child(view)

	var enemy_footer:= Control.new()
	enemy_footer.custom_minimum_size.y = SWAP_ROW_HEIGHT
	enemy_side.add_child(enemy_footer)


	var ground:= ColorRect.new()
	ground.color = Color(0.24, 0.26, 0.33)
	ground.custom_minimum_size.y = 3
	main.add_child(ground)


	var bottom:= HBoxContainer.new()
	bottom.name = "HandRow"
	bottom.add_theme_constant_override("separation", 8)
	var bottom_row:= HBoxContainer.new()
	bottom_row.name = "BottomRow"
	bottom_row.add_theme_constant_override("separation", 8)
	bottom_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main.add_child(bottom_row)
	bottom_row.add_child(strip)
	bottom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_row.add_child(bottom)

	var left:= VBoxContainer.new()
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.custom_minimum_size.x = FORMATION_TABLE_WIDTH
	hand_left = left
	left.add_theme_constant_override("separation", 4)
	bottom.add_child(left)

	left.add_child(_make_formation_table())
	exhaust_label = UI.make_label(L.t("battle.exhausted.label"), 14)
	exhaust_label.name = "ExhaustedMark"
	exhaust_label.add_theme_color_override("font_color", Color(0.85, 0.6, 1.0))
	exhaust_label.mouse_filter = Control.MOUSE_FILTER_STOP
	exhaust_label.visible = false
	left.add_child(exhaust_label)

	hand_box = HBoxContainer.new()
	hand_box.name = "HandBox"
	hand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_box.size_flags_vertical = Control.SIZE_SHRINK_END
	hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_box.custom_minimum_size.y = CARD_SIZE.y
	hand_box.add_theme_constant_override("separation", 10)
	bottom.add_child(hand_box)

	var right:= VBoxContainer.new()
	right.alignment = BoxContainer.ALIGNMENT_END
	right.custom_minimum_size.x = END_TURN_SIZE.x
	hand_right = right
	right.add_theme_constant_override("separation", 6)
	bottom.add_child(right)
	end_turn_button = Button.new()
	end_turn_button.name = "EndTurn"
	end_turn_button.text = L.t("battle.ui.end_turn")
	end_turn_button.custom_minimum_size = END_TURN_SIZE
	end_turn_button.pressed.connect(_act.bind("press_end_turn", []))
	right.add_child(end_turn_button)

	var right_low:= HBoxContainer.new()
	right_low.name = "RightLow"
	right_low.add_theme_constant_override("separation", 6)
	right_low.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(right_low)
	var right_buttons:= VBoxContainer.new()
	right_buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_buttons.alignment = BoxContainer.ALIGNMENT_END
	right_buttons.add_theme_constant_override("separation", 4)
	right_buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_low.add_child(right_buttons)

	keep_button = Button.new()
	keep_button.add_theme_font_size_override("font_size", UI.fs(13))

	keep_button.custom_minimum_size.x = FORMATION_TABLE_WIDTH

	keep_button.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	keep_button.pressed.connect(_act.bind("toggle_keeping", []))
	keep_button.visible = false
	left.add_child(keep_button)

	_make_boss_loot_buttons(left)

	hold_done_button = Button.new()
	hold_done_button.name = "HoldDone"
	hold_done_button.add_theme_font_size_override("font_size", UI.fs(13))
	hold_done_button.custom_minimum_size.x = 130
	hold_done_button.clip_text = true
	hold_done_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hold_done_button.focus_mode = Control.FOCUS_NONE
	hold_done_button.pressed.connect(_act.bind("finish_holding", []))
	hold_done_button.visible = false
	right_buttons.add_child(hold_done_button)

	undo_swap_button = Button.new()
	undo_swap_button.name = "UndoSwap"
	undo_swap_button.text = L.t("battle.ui.undo_swap")
	undo_swap_button.add_theme_font_size_override("font_size", UI.fs(13))
	undo_swap_button.clip_text = true
	undo_swap_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	undo_swap_button.focus_mode = Control.FOCUS_NONE
	undo_swap_button.pressed.connect(_act.bind("undo_swap", []))
	undo_swap_button.mouse_entered.connect(func(): _show_tooltip(undo_swap_button, L.t("battle.ui.undo_swap_tip")))
	undo_swap_button.mouse_exited.connect(_hide_tooltip)
	undo_swap_button.visible = false
	right_buttons.add_child(undo_swap_button)

	retreat_button = Button.new()
	retreat_button.name = "Retreat"
	retreat_button.text = L.t("battle.ui.retreat")
	retreat_button.focus_mode = Control.FOCUS_NONE
	retreat_button.pressed.connect(_act.bind("press_retreat", []))
	retreat_button.visible = false
	hidden_buttons.add_child(retreat_button)

	discard_label = Icons.number("discard", L.t("battle.ui.discard"), "", L.t("battle.ui.discard_tip"), PILE_ICON, PILE_FONT)
	var discard_box:= _pile_with_caption(discard_label, L.t("battle.ui.discard"))
	discard_box.size_flags_vertical = Control.SIZE_SHRINK_END
	right_low.add_child(discard_box)
	discard_label.tooltip_text = ""
	discard_label.mouse_filter = Control.MOUSE_FILTER_STOP
	discard_label.mouse_entered.connect(func(): _show_pile(discard_label, discard_pile, L.t("battle.ui.discard"), L.t("battle.ui.discard_note")))
	discard_label.mouse_exited.connect(_hide_pile)


	target_lines = Control.new()
	target_lines.set_anchors_preset(Control.PRESET_FULL_RECT)
	target_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	target_lines.draw.connect(_draw_target_lines)
	add_child(target_lines)


	result_overlay = ColorRect.new()
	result_overlay.color = Color(0, 0, 0, 0.9)
	result_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_overlay.hide()

	result_overlay.z_index = 30
	add_child(result_overlay)

	var result_box:= VBoxContainer.new()
	result_stack = result_box
	result_box.set_anchors_preset(Control.PRESET_FULL_RECT)

	result_box.offset_bottom = -RESULT_BAR_HEIGHT
	result_box.alignment = BoxContainer.ALIGNMENT_CENTER
	result_box.add_theme_constant_override("separation", 20)
	result_overlay.add_child(result_box)
	result_label = UI.make_title("", 64)
	result_box.add_child(result_label)

	epithet_label = UI.make_label("", 28)
	epithet_label.add_theme_color_override("font_color", GOAL_COLOR)
	epithet_label.hide()
	result_box.add_child(epithet_label)

	merit_row = HBoxContainer.new()
	merit_row.alignment = BoxContainer.ALIGNMENT_CENTER
	merit_row.add_theme_constant_override("separation", 14)
	result_box.add_child(merit_row)

	reward_area = BoxContainer.new()
	reward_area.name = "RewardArea"
	reward_area.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_area.add_theme_constant_override("separation", VictoryShow.CARD_GAP)
	reward_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reward_area.hide()
	result_box.add_child(reward_area)
	reward_row = HBoxContainer.new()
	reward_row.name = "RewardRow"
	reward_row.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	reward_row.add_theme_constant_override("separation", VictoryShow.CARD_GAP)
	reward_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reward_area.add_child(reward_row)
	loot_row = HFlowContainer.new()
	loot_row.name = "LootRow"
	loot_row.alignment = FlowContainer.ALIGNMENT_CENTER
	loot_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	loot_row.add_theme_constant_override("h_separation", VictoryShow.CARD_GAP)
	loot_row.add_theme_constant_override("v_separation", VictoryShow.CARD_GAP)
	loot_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loot_row.hide()
	reward_area.add_child(loot_row)

	fallen_line = UI.make_label("", FALLEN_LINE_FONT)
	fallen_line.name = "FallenLine"
	fallen_line.add_theme_color_override("font_color", VictoryShow.FALLEN_COLOR)
	fallen_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fallen_line.custom_minimum_size.x = 900
	fallen_line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fallen_line.hide()
	result_box.add_child(fallen_line)
	mid_note_label = UI.make_label("", MID_NOTE_FONT)
	mid_note_label.name = "MidNotes"
	mid_note_label.add_theme_color_override("font_color", SUB_COLOR)
	mid_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mid_note_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_note_label.hide()
	result_box.add_child(mid_note_label)
	result_scroll = ScrollContainer.new()
	result_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	result_box.add_child(result_scroll)
	var result_column:= VBoxContainer.new()
	result_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result_column.add_theme_constant_override("separation", 8)
	result_scroll.add_child(result_column)

	journey_box = VBoxContainer.new()
	journey_box.add_theme_constant_override("separation", 4)
	journey_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	result_column.add_child(journey_box)
	result_detail_label = UI.make_label("")
	result_detail_label.add_theme_color_override("font_color", SUB_COLOR)
	result_detail_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	result_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_column.add_child(result_detail_label)

	result_overlay.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			skip_merit_bars()
			skip_mid_show())

	goals_label = UI.make_label("", 17)
	goals_label.add_theme_color_override("font_color", GOAL_COLOR)
	goals_label.hide()
	result_box.add_child(goals_label)

	fame_box = VBoxContainer.new()
	fame_box.add_theme_constant_override("separation", 3)
	fame_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fame_box.hide()
	result_box.add_child(fame_box)
	retry_button = Button.new()
	retry_button.custom_minimum_size = Vector2(200, 46)
	retry_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	pursue_button = Button.new()
	pursue_button.name = "PursueButton"
	pursue_button.text = L.t("battle.ui.pursue")
	pursue_button.custom_minimum_size = Vector2(280, 46)
	pursue_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pursue_button.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	pursue_button.pressed.connect(pursue_serpent)
	pursue_button.hide()
	endless_button = Button.new()
	endless_button.name = "EndlessButton"
	endless_button.text = L.t("endless.button")
	endless_button.tooltip_text = L.t("endless.button_tip")
	endless_button.custom_minimum_size = Vector2(240, 46)
	endless_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	endless_button.add_theme_color_override("font_color", Endless.COLOR)
	endless_button.pressed.connect(start_endless)
	endless_button.hide()


	var result_bar:= ColorRect.new()
	result_bar.name = "ResultBar"
	result_bar.color = Color(0.04, 0.04, 0.06, 1.0)
	result_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	result_bar.offset_top = -RESULT_BAR_HEIGHT
	result_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_overlay.add_child(result_bar)
	var result_buttons:= HBoxContainer.new()
	result_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	result_buttons.add_theme_constant_override("separation", 12)
	result_buttons.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_buttons.offset_top = 8
	result_buttons.offset_bottom = -8
	result_bar.add_child(result_buttons)
	result_buttons.add_child(pursue_button)
	result_buttons.add_child(endless_button)
	retry_button.pressed.connect(_on_result_button_pressed)
	result_buttons.add_child(retry_button)
	result_title_button = Button.new()
	result_title_button.text = L.t("battle.ui.to_title")
	result_title_button.custom_minimum_size = Vector2(200, 46)
	result_title_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	result_title_button.pressed.connect(_go_to_title)
	result_buttons.add_child(result_title_button)

	var result_log_button:= Button.new()
	result_log_button.text = L.t("battle.ui.battle_log")
	result_log_button.custom_minimum_size = Vector2(160, 46)
	result_log_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	result_log_button.pressed.connect(open_log)
	result_buttons.add_child(result_log_button)

	_build_deck_overlay()



	tooltip_panel = PanelContainer.new()
	var tooltip_style:= StyleBoxFlat.new()
	tooltip_style.bg_color = Color(0.05, 0.055, 0.08, 1.0)
	tooltip_style.border_color = Color(0.6, 0.6, 0.7)
	tooltip_style.set_border_width_all(1)
	tooltip_style.set_corner_radius_all(6)
	tooltip_style.set_content_margin_all(10)
	tooltip_panel.add_theme_stylebox_override("panel", tooltip_style)
	tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	tooltip_panel.z_index = 42
	tooltip_panel.hide()

	tooltip_panel.add_to_group(UI.CUSTOM_TIP_GROUP)
	add_child(tooltip_panel)
	var tooltip_column:= VBoxContainer.new()
	tooltip_column.name = "TooltipColumn"
	tooltip_column.add_theme_constant_override("separation", 0)
	tooltip_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_panel.add_child(tooltip_column)
	tooltip_label = UI.make_label("", 18)
	tooltip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	tooltip_column.add_child(tooltip_label)

	tooltip_flavor = UI.make_flavor_box(PackedStringArray([L.t("battle.ui.flavor_quotes")]), 16)
	tooltip_flavor.name = "TooltipFlavor"
	tooltip_flavor.add_theme_constant_override("separation", 5)
	tooltip_flavor_rule = tooltip_flavor.get_node("FlavorRule")
	tooltip_flavor_text = tooltip_flavor.get_node("FlavorText")
	tooltip_flavor.hide()
	var flavor_spacer:= Control.new()
	flavor_spacer.custom_minimum_size.y = 4
	flavor_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_flavor.add_child(flavor_spacer)
	tooltip_flavor.move_child(flavor_spacer, 0)
	tooltip_column.add_child(tooltip_flavor)

	detail_panel = PanelContainer.new()
	detail_panel.add_theme_stylebox_override("panel", tooltip_style)
	detail_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_panel.z_index = 42
	detail_panel.hide()
	detail_panel.add_to_group(UI.CUSTOM_TIP_GROUP)
	add_child(detail_panel)
	detail_box = VBoxContainer.new()
	detail_box.add_theme_constant_override("separation", 1)
	detail_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_panel.add_child(detail_box)







func _make_dev_panel() -> Control:
	if Dev.active():
		return _make_dev_fold()
	var panel:= HBoxContainer.new()
	panel.add_theme_constant_override("separation", 4)
	var candidates: Array = Contracts.stage_encounters(stage)
	var variant_text:= L.t("battle.dev.variant", { "v1": candidates.find(encounter) + 1, "size": candidates.size() })
	var buttons:= [
		[L.t("battle.dev.prev"), _dev_change_stage.bind(-1)],
		[variant_text, _dev_next_variant],
		[L.t("battle.dev.next"), _dev_change_stage.bind(1)],
	]
	for entry in buttons:
		var button:= Button.new()
		button.text = entry[0]
		button.add_theme_font_size_override("font_size", UI.fs(14))
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(entry[1])
		panel.add_child(button)
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.offset_right = -54
	panel.offset_top = 12
	return panel



func _make_dev_fold() -> Control:
	var candidates: Array = Contracts.stage_encounters(stage)
	var fold: Button = Dev.make_fold([
		[L.t("dev.battle.win"), _dev_change_stage.bind(1)],
		[L.t("dev.battle.hit_one", { "n": DEV_HIT }), _dev_pick_hit],
		[L.t("dev.battle.hit_all", { "n": DEV_HIT }), _dev_hit_all],
		[L.t("dev.battle.block_all", { "n": DEV_HIT }), _dev_block_all],
		[L.t("dev.battle.energy"), _dev_fill_energy],
		[L.t("dev.battle.draw1"), _dev_draw.bind(1)],
		[L.t("dev.battle.draw5"), _dev_draw.bind(5)],
		[L.t("dev.battle.heal"), _dev_heal_all],
		[L.t("dev.battle.card"), _dev_pick_card],
		[L.t("battle.dev.prev"), _dev_change_stage.bind(-1)],
		[L.t("battle.dev.variant", { "v1": candidates.find(encounter) + 1, "size": candidates.size() }), _dev_next_variant],
	])
	fold.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	fold.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	fold.offset_right = -54
	fold.offset_top = 12
	return fold



func _dev_fill_energy() -> void:
	energy = maxi(energy, MAX_ENERGY)
	_refresh_ui()



func _dev_draw(count: int) -> void:
	if battle_over:
		return
	_draw_cards(count)
	_refresh_ui()



const DEV_HIT:= 30



func dev_hit(enemy: Enemy, amount: int = DEV_HIT) -> int:
	if battle_over or enemy == null or enemy.is_dead():
		return 0
	var dealt:= enemy.take_damage(amount)
	if Effects.enabled and fx != null and enemies.has(enemy):
		var view:= _view_of(enemy)
		fx.float_text(view.body.get_global_rect().get_center() - Vector2(0, 20), str(dealt), WORK_HIT_COLOR, 26)
		view.recoil(1.0, 8.0)
	_resolve_deaths()
	_refresh_ui()
	return dealt



func _dev_pick_hit() -> void:
	var items: Array = []
	for index in enemies.size():
		var enemy: Enemy = enemies[index]
		if not enemy.is_dead():
			items.append([str(index), "%s（HP %d）" % [enemy.display_name, enemy.hp]])
	Dev.picker(self, L.t("dev.battle.hit_one", { "n": DEV_HIT }), items, func(id: String):
		var index:= int(id)
		if index < enemies.size():
			dev_hit(enemies[index]))



func _dev_hit_all() -> void:
	for enemy in enemies.duplicate():
		if not battle_over:
			dev_hit(enemy)



func _dev_block_all() -> void:
	for merc in _living_mercs():
		merc.block += DEV_HIT
	_refresh_ui()



func _dev_heal_all() -> void:
	for merc in _living_mercs():
		merc.hp = merc.max_hp
	_refresh_ui()



func _dev_pick_card() -> void:
	Dev.picker(self, L.t("dev.battle.card"), Dev.card_items(), func(id: String):
		var living:= _living_mercs()
		var card:= load(Paths.card_path(id)) as CardData
		if card == null or battle_over:
			return
		hand.append(CardInstance.new(card, living[0] if not living.is_empty() else null))
		_refresh_ui())



func _field_room_width() -> float:
	var view_x:= 1280.0
	if is_inside_tree():
		view_x = maxf(get_viewport_rect().size.x, 1280.0)

	return view_x - SCREEN_MARGIN * 2.0 - 6.0




func _field_height() -> int:
	var view_y:= 720.0
	var safe:= Rect2()
	if is_inside_tree():
		view_y = get_viewport_rect().size.y
		safe = UI.safe_margins(get_viewport())
	var margins: float = (SCREEN_MARGIN - 2.0 + safe.position.y) + (SCREEN_MARGIN + HAND_BOTTOM_ROOM + safe.size.y)
	return int(floorf(view_y - margins - Supplies.SLOT - 6.0 - 6.0 - 3.0 - 6.0 - maxf(CARD_SIZE.y, _left_column_need())))





func _left_column_need() -> float:
	var need: float = FORMATION_BADGE_HEIGHT
	for stat in ["keep_card", "baton", "purse_price"]:
		if Supplies.stat(stat) > 0:
			need += 4.0 + UI.PRESS_MIN
	return need




func _apply_fx_overlap() -> void:
	if fx == null:
		return
	fx.body_rects = _fx_body_rects
	if Effects.overlap_style == "behind":
		move_child(fx, content.get_index())



func _fx_body_rects() -> Array:
	var rects: Array = []
	for view in merc_views.values() + enemy_views:
		if is_instance_valid(view) and view.is_visible_in_tree() and view.body != null:
			rects.append(view.body.get_global_rect())
	return rects





const FALL_SLOW_SCALE:= 0.3
const FALL_SLOW_SECONDS:= 0.4
var slow_motion_on:= false


func _fall_slow_motion() -> void:
	if not Effects.enabled or Effects.speed <= 0.25 or not is_inside_tree():
		return
	if slow_motion_on or not is_equal_approx(Engine.time_scale, 1.0):
		return
	slow_motion_on = true
	Engine.time_scale = FALL_SLOW_SCALE

	var timer:= get_tree().create_timer(FALL_SLOW_SECONDS * (0.5 if Effects.speed < 1.0 else 1.0), true, false, true)
	timer.timeout.connect(_end_slow_motion)


func _end_slow_motion() -> void:
	if slow_motion_on:
		slow_motion_on = false
		Engine.time_scale = 1.0



const DISABLED_CARD_TINT:= Color(0.5, 0.5, 0.55, 1.0)



func _float_ceiling() -> float:
	var y:= 0.0
	var bar:= find_child("TopBar", true, false) as Control
	if bar != null:
		y = bar.get_global_rect().end.y
	if supply_row != null and supply_row.is_visible_in_tree() and supply_row.size.x > 1.0:
		y = maxf(y, supply_row.get_global_rect().end.y)
	return y + 4.0



const SUPPLY_ICON:= 44

const FORECAST_TALL:= 50

const SUPPLY_STRIP_GAP:= 22

const SUPPLY_STRIP_X:= 148.0
const SUPPLY_STRIP_Y:= 34.0



func _supply_row_width() -> float:
	var count:= Run.supplies.filter(func(id): return Supplies.SUPPLIES.has(id)).size() + (1 if Omens.shown() else 0)
	if count <= 0:
		return 0.0
	var view_x:= maxf(get_viewport_rect().size.x, 1280.0) if is_inside_tree() else 1280.0
	var slots:= maxi(int((view_x * 0.5 + Supplies.SLOT_GAP) / float(SUPPLY_ICON + Supplies.SLOT_GAP)), 2)
	return mini(count, slots) * (SUPPLY_ICON + Supplies.SLOT_GAP) - Supplies.SLOT_GAP



func _merc_top_reserve() -> int:

	var tall: int = FORECAST_TALL - CombatantView.FORECAST_SLOT_HEIGHT + 4
	if _supply_row_width() <= 0.0:
		return maxi(8, tall)

	return int(maxf(SUPPLY_STRIP_Y + SUPPLY_ICON - Supplies.SLOT - 6.0, 0.0)) + maxi(SUPPLY_STRIP_GAP, tall)





func _swap_lift() -> float:
	return SWAP_HIT.y / 2.0 - SWAP_BELOW



const SWAP_BELOW:= -12.0


func _make_spacer(width: float) -> Control:
	var spacer:= Control.new()
	spacer.custom_minimum_size.x = width
	return spacer


func _make_combatant_view(who: Combatant, show_intent: bool) -> CombatantView:
	var view:= CombatantView.new()
	view.cell_width = cell_width

	if field_height_px <= 0:
		field_height_px = _field_height()
		merc_reserve_px = _merc_top_reserve()
	view.field_height = field_height_px
	view.merc_reserve = merc_reserve_px
	view.link_gap = view_gap
	view.setup(who, show_intent, compact)

	view.tooltip_requested.connect(_show_tooltip.bind(true))
	view.tooltip_hidden.connect(_hide_tooltip)

	view.tooltip_requested.connect(_note_skill_hover)
	view.tooltip_hidden.connect(_clear_skill_hover)
	view.skill_pressed.connect(func(pressed_view, slot = Equipment.WEAPON): _act("_on_skill_pressed", [_ref(pressed_view), slot]))
	view.flee_pressed.connect(func(_view): _act("flee_back", []))

	if who is Enemy:
		view.mouse_entered.connect(_set_hovered_enemy.bind(who, true))
		view.mouse_exited.connect(_set_hovered_enemy.bind(who, false))
	return view



func _make_energy_orb() -> Panel:
	var orb:= Panel.new()
	orb.name = "EnergyOrb"
	energy_orb = orb

	orb.custom_minimum_size = Vector2(120, 120)
	orb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var circle:= StyleBoxFlat.new()
	circle.bg_color = Color(0.85, 0.5, 0.1)
	circle.border_color = Color(1.0, 0.8, 0.5)
	circle.set_border_width_all(3)
	circle.set_corner_radius_all(60)
	orb.add_theme_stylebox_override("panel", circle)
	orb.tooltip_text = L.t("battle.ui.energy_tip")

	var column:= VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", -4)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	orb.add_child(column)
	var bolt:= Icons.chip("energy", L.t("battle.ui.energy"), "", 28)
	bolt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bolt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(bolt)
	energy_label = UI.make_label("", 26)
	column.add_child(energy_label)

	_make_saved_mark(orb)
	return orb






func _make_formation_table() -> PanelContainer:
	return _make_formation_badge()



const FORMATION_BADGE_HEIGHT:= 34.0

var formation_badge_count: Label
var formation_badge_pips: Array = []
var formation_badge_style: StyleBoxFlat




func _make_formation_badge() -> PanelContainer:
	var full:= _make_formation_table_full()
	full.name = "FormationTableHidden"
	full.visible = false
	var badge:= PanelContainer.new()
	badge.name = "FormationTable"
	badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	formation_badge_style = StyleBoxFlat.new()
	formation_badge_style.bg_color = Color(0.08, 0.1, 0.16, 0.92)
	formation_badge_style.border_color = Color(0.4, 0.5, 0.66)
	formation_badge_style.set_border_width_all(2)
	formation_badge_style.set_corner_radius_all(8)
	formation_badge_style.content_margin_left = 6
	formation_badge_style.content_margin_right = 8
	formation_badge_style.content_margin_top = 0
	formation_badge_style.content_margin_bottom = 0
	badge.add_theme_stylebox_override("panel", formation_badge_style)
	badge.mouse_filter = Control.MOUSE_FILTER_STOP
	badge.add_child(full)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", -4)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(column)
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 4)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(line)
	var mark:= Icons.chip("party", L.t("battle.formation.title"), "", 22)
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.tooltip_text = ""
	line.add_child(mark)
	formation_badge_count = UI.make_label("", 18)
	formation_badge_count.name = "FormationCount"
	formation_badge_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	formation_badge_count.add_theme_color_override("font_color", Color(0.85, 0.94, 1.0))
	line.add_child(formation_badge_count)
	formation_badge_pips = []
	for one in [["deck", "battle.formation.hand_plus"], ["energy", "battle.formation.energy_plus"]]:
		var pip:= Icons.chip(one[0], L.t(one[1]), "", 20)
		pip.name = "FormationPip_" + one[0]
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.tooltip_text = ""
		line.add_child(pip)
		formation_badge_pips.append(pip)
	formation_table = badge
	return badge



func _formation_detail_text(count: int) -> String:
	var lines: PackedStringArray = []
	for one in [[4, L.t("battle.formation.hand_plus")], [5, L.t("battle.formation.energy_plus")]]:
		lines.append("%s%s  %s" % ["▶ " if count >= one[0] else "　 ", L.t("battle.formation.at_least", { "line": one[0] }), one[1]])
	lines.append(L.t(FORMATION_HINT))
	return "\n".join(lines)



func _refresh_formation_badge(count: int) -> void:
	if formation_badge_count == null:
		return
	var bonus:= formation_bonus(count)
	var on: bool = bonus["draw"] + bonus["energy"] > 0
	formation_badge_count.text = L.t("battle.formation.count_short", { "count": count }) if formation_count >= 0 else ""
	formation_badge_style.border_color = Color(1.0, 0.8, 0.4) if on else Color(0.4, 0.5, 0.66)
	for i in formation_badge_pips.size():
		var lit: bool = (bonus["draw"] if i == 0 else bonus["energy"]) > 0
		(formation_badge_pips[i] as Control).modulate = Color.WHITE if lit else Color(0.45, 0.47, 0.52, 0.8)
	var title:= L.t("battle.formation.title_count", { "count": count })
	formation_table.tooltip_text = "%s\n%s" % [title, _formation_detail_text(count)]
	formation_table.set_meta("detail", { "kind": "info", "title": title, "text": _formation_detail_text(count), "icon": "party" })



func _make_formation_table_full() -> PanelContainer:
	formation_table = PanelContainer.new()
	formation_table.name = "FormationTable"
	formation_table.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.1, 0.16, 0.92)
	style.border_color = Color(0.4, 0.5, 0.66)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 5
	style.content_margin_right = 5
	style.content_margin_top = 1
	style.content_margin_bottom = 2
	formation_table.add_theme_stylebox_override("panel", style)
	formation_table.mouse_filter = Control.MOUSE_FILTER_STOP
	formation_table.tooltip_text = L.t(FORMATION_HINT)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", -1)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	formation_table.add_child(column)
	formation_title = UI.make_label(L.t("battle.formation.title"), 13)
	formation_title.add_theme_color_override("font_color", Color(0.8, 0.94, 1.0))
	formation_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(formation_title)
	formation_rows = []
	for line in [[4, L.t("battle.formation.hand_plus")], [5, L.t("battle.formation.energy_plus")]]:

		var row:= GridContainer.new()
		row.columns = 2
		row.name = "FormationRow%d" % line[0]
		row.add_theme_constant_override("h_separation", 2)
		row.add_theme_constant_override("v_separation", -2)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_meta("threshold", line[0])
		row.set_meta("on", false)
		var marker:= UI.make_label("", 12)
		marker.name = "Marker"
		marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		marker.custom_minimum_size.x = 18
		marker.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(marker)

		var count:= UI.make_label(L.t("battle.formation.at_least", { "line": line[0] }), 12)
		count.name = "Count"
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(count)
		var under:= Control.new()
		under.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(under)
		var effect:= UI.make_label(line[1], 12)
		effect.name = "Effect"
		effect.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		effect.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		effect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(effect)
		column.add_child(row)
		formation_rows.append(row)
	return formation_table



func _refresh_formation_table() -> void:
	if formation_table == null:
		return
	var count: int = maxi(formation_count, 0)
	formation_title.text = L.t("battle.formation.title_count", { "count": count }) if formation_count >= 0 else L.t("battle.formation.title")
	var top_on:= -1
	for i in formation_rows.size():
		if count >= formation_rows[i].get_meta("threshold"):
			top_on = i
	for i in formation_rows.size():
		var row: Container = formation_rows[i]
		var threshold: int = row.get_meta("threshold")
		var on: bool = count >= threshold
		var was: bool = formation_shown >= threshold
		row.set_meta("on", on)
		(row.get_node("Marker") as Label).text = "▶" if i == top_on else ""
		var count_label:= row.get_node("Count") as Label
		var effect_label:= row.get_node("Effect") as Label
		count_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95) if on else FORMATION_DIM)
		effect_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5) if on else FORMATION_DIM)
		if formation_shown >= 0 and on != was and Effects.enabled:
			_animate_formation_row(row, on)
	var badge_changed:= formation_shown != count
	formation_shown = count
	_refresh_formation_badge(count)
	if badge_changed and Effects.enabled and formation_table.is_inside_tree():
		formation_table.modulate = Color(2.0, 1.9, 1.2)
		formation_table.create_tween().tween_property(formation_table, "modulate", Color.WHITE, 0.9)



func _animate_formation_row(row: Control, gained: bool) -> void:
	var tween:= row.create_tween()
	if gained:
		row.modulate = Color(2.2, 2.0, 1.2)
		tween.tween_property(row, "modulate", Color.WHITE, 0.7)
	else:
		var base_x: float = row.position.x
		for offset in [5.0, -5.0, 3.0, -3.0, 0.0]:
			tween.tween_property(row, "position:x", base_x + offset, 0.05)



func _build_deck_overlay() -> void:
	deck_overlay = ColorRect.new()
	deck_overlay.color = UI.BACKGROUND_COLOR
	deck_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	deck_overlay.hide()

	deck_overlay.z_index = 40
	add_child(deck_overlay)

	var margin:= MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	deck_overlay.add_child(margin)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	margin.add_child(box)

	deck_title_label = UI.make_label("", 30)
	box.add_child(deck_title_label)

	var scroll:= ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	deck_list = VBoxContainer.new()
	deck_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deck_list.add_theme_constant_override("separation", 10)
	scroll.add_child(deck_list)
	var close_button:= Button.new()
	close_button.text = L.t("battle.ui.close")
	close_button.custom_minimum_size = Vector2(200, 52)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.pressed.connect(_hide_deck)
	box.add_child(close_button)



func _deck_size() -> int:
	var count:= 0
	for merc in _living_mercs():
		count += merc.card_count()
	return count



var deck_generation:= 0



func _show_deck() -> void:
	selected_card = -1
	_refresh_ui()
	deck_title_label.text = L.tn("battle.ui.deck_title", int(_deck_size()), { "_deck_size": _deck_size() })
	for child in deck_list.get_children():
		child.queue_free()
	var jobs: Array = []
	for merc in _living_mercs():
		var heading:= UI.make_label(L.t("battle.ui.deck_merc", { "full_name": merc.full_name(), "hp": merc.hp, "max_hp": merc.max_hp }), 22)
		deck_list.add_child(heading)
		var row:= HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		deck_list.add_child(row)
		for path in merc.cards:
			for i in merc.cards[path]:
				jobs.append([row, path, merc])
	deck_overlay.show()


	deck_generation += 1
	var generation:= deck_generation
	var per_frame: int = DeckView.WEB_CARDS_PER_FRAME if OS.has_feature("web") else jobs.size()
	var at:= 0
	while at < jobs.size():
		if at > 0:
			await get_tree().process_frame
			if generation != deck_generation or not deck_overlay.visible:
				return
		for k in per_frame:
			if at >= jobs.size():
				break
			var job: Array = jobs[at]
			at += 1
			if is_instance_valid(job[0]):
				(job[0] as Control).add_child(_make_card_face(load(job[1]) as CardData, job[2], ""))


func _hide_deck() -> void:
	_hide_tooltip()
	deck_overlay.hide()



func _pile_with_caption(pile: Control, caption: String) -> VBoxContainer:
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", -4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(pile)
	var label:= UI.make_label(caption, 12)
	label.name = "PileCaption"
	label.add_theme_color_override("font_color", Color(0.7, 0.74, 0.82))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(label)
	return box




func _show_pile(anchor: Control, pile: Array, title: String, note: String) -> void:
	_hide_pile()
	pile_popup = PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.13, 0.97)
	style.border_color = Color(0.95, 0.8, 0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	pile_popup.add_theme_stylebox_override("panel", style)
	pile_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pile_popup.z_index = 45
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pile_popup.add_child(box)
	var head:= UI.make_label(L.tn("battle.ui.pile_head", int(pile.size()), { "title": title, "size": pile.size() }), 17)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(head)
	var sub:= UI.make_label(note if not pile.is_empty() else L.t("battle.ui.pile_empty"), 12)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sub.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	box.add_child(sub)
	var sorted: Array = pile_cards(pile)
	var grid:= GridContainer.new()
	grid.columns = clampi(sorted.size(), 1, PILE_COLUMNS)
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(grid)
	for instance: CardInstance in sorted:
		var user: Merc = instance.owner
		var shown_damage: int = _attack_damage(user, null, _card_base_damage(instance.data, user), 0, 0, instance.data) \
		if user != null and instance.data.damage > 0 else -1
		var pile_small:= CardView.make_small(instance.data, user.card_tier() if user != null else 0, PILE_RATIO, shown_damage)
		CardView.add_crown_mark(pile_small, user, instance.data)
		grid.add_child(pile_small)
	add_child(pile_popup)

	var want: Vector2 = pile_popup.get_combined_minimum_size()
	pile_popup.size = want
	var rect:= anchor.get_global_rect()
	var screen:= get_viewport_rect().size
	pile_popup.global_position = Vector2(clampf(rect.get_center().x - want.x / 2, 8.0, maxf(screen.x - want.x - 8.0, 8.0)),
		maxf(rect.position.y - want.y - 8.0, 8.0))


func _hide_pile() -> void:
	if pile_popup != null and is_instance_valid(pile_popup):
		pile_popup.queue_free()
	pile_popup = null



func pile_cards(pile: Array) -> Array:
	var sorted: Array = pile.duplicate()
	sorted.sort_custom(func(a: CardInstance, b: CardInstance) -> bool:
		var rank_a: int = mercs.find(a.owner) if a.owner != null else 99
		var rank_b: int = mercs.find(b.owner) if b.owner != null else 99
		return rank_a < rank_b if rank_a != rank_b else a.data.card_name < b.data.card_name)
	return sorted






func _make_card_face(card: CardData, user: Merc, owner_name: String, shown_cost: int = -1) -> Button:
	var shown_damage:= -1
	var shown_block:= Callable()
	if user != null:

		shown_damage = _attack_damage(user, null, _card_base_damage(card, user), -1, 0, card)
		shown_block = func(base: int) -> int: return _block_amount(user, user.card_value(card, base), card)

	var button:= CardView.make(card, user.card_tier() if user != null else 0, owner_name, shown_damage, shown_block, shown_cost)

	CardView.add_crown_mark(button, user, card)

	var detail: Dictionary = button.get_meta("detail")
	detail["user"] = user


	button.mouse_entered.connect(_hover_card_detail.bind(button, card, user, owner_name != ""))
	button.mouse_exited.connect(_hide_tooltip)
	return button



func _hover_card_detail(button: Control, card: CardData, user: Merc, by_hand: bool) -> void:
	if picking_now() or Settings.tip_mode == UI.TIP_RIGHT_ONLY:
		return
	if Settings.tip_mode == UI.TIP_NOW:
		_show_card_detail(button, card, user, by_hand)
	else:
		tip_pending = [_show_card_detail.bind(button, card, user, by_hand), button]



func _on_blocked_card_input(event: InputEvent, card: CardData, user: Merc) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not battle_over:

		message_label.text = L.t("battle.msg.dazed_block") if user.get_status(DAZE) > 0 else card_block_reason(card, user)





func _hand_key(instance: CardInstance, index: int) -> String:
	var card:= instance.data
	var user:= instance.owner
	var tier: int = user.card_tier() if user != null else 0
	var cost:= card_cost(instance)
	var reason:= card_block_reason(card, user)
	var disabled: bool = card.unplayable or cost > energy or battle_over or reason != ""
	if hand_picking():
		disabled = battle_over or input_locked
	var damage:= -1
	var block:= -1
	var lines:= PackedStringArray()
	if user != null:
		damage = _attack_damage(user, null, _card_base_damage(card, user), -1, 0, card)
		var shown_block:= func(base: int) -> int: return _block_amount(user, user.card_value(card, base), card)
		if CardView.block_of(card) > 0:
			block = shown_block.call(CardView.block_of(card))
		lines = card.detail_lines(tier, shown_block, false)
	else:
		lines = card.detail_lines(tier, Callable(), false)
	var partial:= not disabled and cond_partial_ready(instance)
	var ready:= not disabled and not partial and cond_ready(instance)
	var held: bool = instance in retained or instance.held or instance == kept_card
	var stagger:= not disabled and not hand_picking() and card_staggers(instance)
	var selected: bool = index == selected_card or (touch_pick != null and instance == touch_pick)
	return str([instance.get_instance_id(), index, card.get_instance_id(), card.shown_name(), card.cost, card.damage, card.hits, card.block,
		card.fitting, card.fitting2, card.stolen_mark, card.lasting, card.unplayable, card.cost_x, card.technique, card.face_image,
		card.status_parts(tier), card.keyword_parts(), lines, tier, user.get_instance_id() if user != null else 0, user.display_name if user != null else "",
		user != null and user.crown_card(card), cost, damage, block, disabled, reason, partial, ready, held, instance == baton_card, stagger,
		discard_pending > 0 and not battle_over, selected, Settings.card_term_notes, CardView.motion_on(), CardView.link_terms, L.lang, Remake.pass_missing(card)])


func _make_card_button(instance: CardInstance, index: int) -> Button:
	var card:= instance.data
	var user:= instance.owner
	var button:= _make_card_face(card, user, user.display_name if user != null else "", card_cost(instance))
	button.disabled = card.unplayable or card_cost(instance) > energy or battle_over or card_block_reason(card, user) != ""


	if hand_picking():
		button.disabled = battle_over or input_locked



	if button.disabled:
		button.modulate = DISABLED_CARD_TINT

	if button.disabled and not hand_picking() and user != null and card_block_reason(card, user) != "":
		button.gui_input.connect(_on_blocked_card_input.bind(card, user))
	button.pressed.connect(_act.bind("_on_card_pressed", [index]))

	button.pivot_offset = Vector2(CARD_SIZE.x / 2, CARD_SIZE.y)
	button.mouse_entered.connect(_zoom_card.bind(button, true))
	button.mouse_exited.connect(_zoom_card.bind(button, false))
	if not button.disabled:
		button.mouse_entered.connect(_play_sound.bind("hover"))
	button.mouse_entered.connect(_set_hovered_card.bind(index, true))
	button.mouse_exited.connect(_set_hovered_card.bind(index, false))
	if user != null:
		var view: CombatantView = merc_views[user]
		button.mouse_entered.connect(view.set_highlighted.bind(true))
		button.mouse_exited.connect(view.set_highlighted.bind(false))


	var partial_glow:= not button.disabled and cond_partial_ready(instance)
	if not button.disabled and (partial_glow or cond_ready(instance)):
		var glow:= Panel.new()
		glow.name = "CondGlowPartial" if partial_glow else "CondGlow"
		var glow_style:= StyleBoxFlat.new()
		glow_style.bg_color = Color.TRANSPARENT
		glow_style.border_color = COND_PARTIAL_COLOR if partial_glow else COND_COLOR
		glow_style.set_border_width_all(3 if partial_glow else 4)
		glow_style.set_corner_radius_all(7)
		glow.add_theme_stylebox_override("panel", glow_style)
		glow.position = Vector2(-2, -2)
		glow.size = CARD_SIZE + Vector2(4, 4)
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(glow)


	var held_mark: bool = instance in retained or instance.held or instance == kept_card

	button.set_meta("baton", instance == baton_card)
	if instance == baton_card:
		var baton_mark:= UI.make_label(L.t("battle.ui.baton_mark"), 12)
		baton_mark.name = "BatonMark"
		var baton_style:= StyleBoxFlat.new()
		baton_style.bg_color = Color(0.3, 0.1, 0.08, 0.92)
		baton_style.border_color = Grades.COLORS[Grades.MASTER]
		baton_style.set_border_width_all(1)
		baton_style.set_corner_radius_all(4)
		baton_style.content_margin_left = 4
		baton_style.content_margin_right = 4
		baton_mark.add_theme_stylebox_override("normal", baton_style)
		baton_mark.add_theme_color_override("font_color", Grades.COLORS[Grades.MASTER])
		baton_mark.position = Vector2(4, 88)
		baton_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(baton_mark)

	button.set_meta("held", held_mark)
	if held_mark:
		var kept_mark:= UI.make_label(L.t("battle.ui.kept_mark"), 12)
		kept_mark.name = "RetainMark"
		var kept_style:= StyleBoxFlat.new()
		kept_style.bg_color = Color(0.15, 0.13, 0.1, 0.9)
		kept_style.border_color = Grades.color(Fittings.grade_of("clasp"))
		kept_style.set_border_width_all(1)
		kept_style.set_corner_radius_all(4)
		kept_style.content_margin_left = 4
		kept_style.content_margin_right = 4
		kept_mark.add_theme_stylebox_override("normal", kept_style)
		kept_mark.position = Vector2(4, 44)
		kept_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(kept_mark)
		Glossary.link(kept_mark, "保留")

	if not button.disabled and not hand_picking() and card_staggers(instance):
		var stagger_mark:= UI.make_label(L.t("battle.ui.stagger_mark"), 12)
		stagger_mark.name = "StaggerMark"
		var stagger_style:= StyleBoxFlat.new()
		stagger_style.bg_color = Color(0.25, 0.18, 0.05, 0.92)
		stagger_style.border_color = Color(1.0, 0.85, 0.3)
		stagger_style.set_border_width_all(1)
		stagger_style.set_corner_radius_all(4)
		stagger_style.content_margin_left = 4
		stagger_style.content_margin_right = 4
		stagger_mark.add_theme_stylebox_override("normal", stagger_style)
		stagger_mark.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		stagger_mark.position = Vector2(4, 66 if held_mark else 44)
		stagger_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(stagger_mark)


	if discard_pending > 0 and not battle_over:
		_add_discard_marks(button)
	if index == selected_card or (touch_pick != null and instance == touch_pick):

		var selected_style:= StyleBoxFlat.new()
		selected_style.bg_color = Color(0.22, 0.22, 0.28)
		selected_style.border_color = SELECTED_COLOR
		selected_style.set_border_width_all(3)
		selected_style.set_corner_radius_all(4)
		for state in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(state, selected_style)
	return button



const DISCARD_COLOR:= Color(0.95, 0.22, 0.18)


func _add_discard_marks(button: Button) -> void:
	var frame:= Panel.new()
	frame.name = "DiscardFrame"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.5, 0.05, 0.05, 0.12)
	style.border_color = DISCARD_COLOR
	style.set_border_width_all(4)
	style.set_corner_radius_all(6)
	frame.add_theme_stylebox_override("panel", style)
	button.add_child(frame)
	var mark:= Control.new()
	mark.name = "DiscardMark"
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.set_anchors_preset(Control.PRESET_FULL_RECT)
	mark.visible = Settings.touch_mode()
	button.add_child(mark)

	var tear:= Line2D.new()
	tear.name = "DiscardTear"
	tear.width = 4.0
	tear.default_color = DISCARD_COLOR
	var w: float = CARD_SIZE.x
	var h: float = CARD_SIZE.y
	var points:= PackedVector2Array()
	var steps:= 9
	for i in steps + 1:
		points.append(Vector2(w * 0.5 + (10.0 if i % 2 == 0 else -10.0), h * float(i) / steps))
	tear.points = points
	mark.add_child(tear)
	var word:= UI.make_label(L.t("battle.discard.word"), 30)
	word.name = "DiscardWord"
	word.add_theme_color_override("font_color", Color.WHITE)
	word.add_theme_color_override("font_outline_color", Color(0.35, 0.02, 0.02))
	word.add_theme_constant_override("outline_size", 10)
	var band:= StyleBoxFlat.new()
	band.bg_color = Color(DISCARD_COLOR, 0.92)
	band.set_corner_radius_all(6)
	band.content_margin_left = 10
	band.content_margin_right = 10
	word.add_theme_stylebox_override("normal", band)
	word.set_anchors_preset(Control.PRESET_CENTER)
	word.grow_horizontal = Control.GROW_DIRECTION_BOTH
	word.grow_vertical = Control.GROW_DIRECTION_BOTH
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.add_child(word)
	button.mouse_entered.connect(func(): mark.visible = true)
	button.mouse_exited.connect(func(): mark.visible = Settings.touch_mode())



func _zoom_card(button: Button, zoomed: bool) -> void:
	button.scale = Vector2.ONE * (CARD_HOVER_SCALE if zoomed else 1.0)
	button.z_index = 5 if zoomed else 0



func _make_cost_badge(text: String) -> Panel:
	var badge:= Panel.new()
	var circle:= StyleBoxFlat.new()
	circle.bg_color = Color(0.85, 0.5, 0.1)
	circle.border_color = Color.WHITE
	circle.set_border_width_all(2)

	circle.set_corner_radius_all(COST_BADGE_SIZE / 2)
	badge.add_theme_stylebox_override("panel", circle)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	badge.offset_left = -COST_BADGE_SIZE - COST_BADGE_MARGIN
	badge.offset_right = -COST_BADGE_MARGIN
	badge.offset_top = COST_BADGE_MARGIN
	badge.offset_bottom = COST_BADGE_SIZE + COST_BADGE_MARGIN

	var label:= UI.make_label(text, 22)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	badge.add_child(label)
	return badge



const SWAP_HIT_BUTTON:= preload("res://scripts/swap_hit_button.gd")



func _over_merc_mark(at: Vector2) -> bool:
	for view in merc_views.values():
		if not is_instance_valid(view) or not view.is_visible_in_tree():
			continue
		var zone:= (view as Control).find_child("StatusZone", true, false) as Control
		var box: Control = zone if zone != null else (view as Control)
		if not box.get_global_rect().has_point(at):
			continue
		for mark in box.find_children("*", "Control", true, false):
			var c:= mark as Control
			if c.is_visible_in_tree() and c.mouse_filter != Control.MOUSE_FILTER_IGNORE and not c is Container and c.get_global_rect().has_point(at):
				return true
	return false



const SWAP_HIT:= Vector2(52, 46)
const SWAP_FACE:= Vector2(46, 26)


func _make_swap_button(index: int) -> Button:
	var button: Button = SWAP_HIT_BUTTON.new()

	button.avoid = _over_merc_mark
	var cost:= swap_cost(index)
	button.name = "SwapButton%d" % index

	button.custom_minimum_size = SWAP_HIT
	for state in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.set_meta(UI.SMALL_OK, "入れ替えの札は見た目だけ小さい（押せる所は 52×46）")
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = energy < cost or battle_over or input_locked
	var face:= PanelContainer.new()
	face.name = "SwapFace"
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.custom_minimum_size = SWAP_FACE
	var face_style:= StyleBoxFlat.new()
	face_style.bg_color = Color(0.13, 0.15, 0.2, 0.88)
	face_style.border_color = Color(0.55, 0.62, 0.75)
	face_style.set_border_width_all(1)
	face_style.set_corner_radius_all(6)
	face_style.content_margin_left = 3
	face_style.content_margin_right = 4
	face.add_theme_stylebox_override("panel", face_style)
	face.set_anchors_preset(Control.PRESET_CENTER)
	face.grow_horizontal = Control.GROW_DIRECTION_BOTH
	face.grow_vertical = Control.GROW_DIRECTION_BOTH
	button.add_child(face)
	var line:= HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 1)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(line)

	var word:= UI.make_label("⇄%d" % cost, 18)
	word.name = "SwapCost"
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(word)
	if button.disabled:
		face.modulate = Color(1, 1, 1, 0.45)
	button.mouse_entered.connect(func(): face_style.border_color = Color(1.0, 0.85, 0.45))
	button.mouse_exited.connect(func(): face_style.border_color = Color(0.55, 0.62, 0.75))
	button.pressed.connect(_act.bind("swap_mercs", [index]))
	var swap_tip:= L.t("battle.ui.swap_tip", { "cost": cost })

	var rogue:= _rogue_free_merc(index)
	if rogue != null:
		swap_tip += "\n" + L.t("battle.ui.swap_rogue_free", { "name": MercTypes.shown_name(rogue.display_name) })
	button.mouse_entered.connect(_show_tooltip.bind(button, swap_tip, true))
	button.mouse_exited.connect(_hide_tooltip)
	return button



var tip_pending: Array = []

var tip_source: Control = null
var detail_source: Control = null

const SOURCE_MARGIN:= 12.0

static var tip_watch: bool = not Settings.script_run



func picking_now() -> bool:
	return not battle_over and (selected_skill != null or selected_siege >= 0 or pouch_picking >= 0 or (selected_card >= 0 and selected_card < hand.size()))





func _show_tooltip(target: Control, text: String, below: bool = false) -> void:
	if picking_now():
		return
	var name_only:= false
	if Settings.tip_mode == UI.TIP_RIGHT_ONLY:
		if not UI.tip_is_name_only(target):
			return
		name_only = true
		text = text.get_slice("\n", 0)
	if Settings.tip_mode == UI.TIP_NOW:
		_show_tooltip_now(target, text, below, name_only)
	else:
		tip_pending = [_show_tooltip_now.bind(target, text, below, name_only), target]



func _show_tooltip_now(target: Control, text: String, below: bool = false, name_only: bool = false) -> void:
	tip_source = target


	if name_only:
		pass
	elif not Settings.card_detail:
		text = target.get_meta("brief", UI.brief_text(text)) if is_instance_valid(target) else UI.brief_text(text)

		if is_instance_valid(target) and target.has_meta("skill_of"):
			var first_line:= skill_breakdown_text(target.get_meta("skill_of"), target.get_meta("skill_slot", "")).get_slice("\n", 0)
			if first_line != "" and Equipment.skill(target.get_meta("skill_of").slot_item(_skill_slot(target.get_meta("skill_of"), target.get_meta("skill_slot", "")))).has("damage"):
				text = "%s\n%s" % [text, first_line.get_slice(L.t("battle.fc.paren_open"), 0)]

	elif is_instance_valid(target) and target.has_meta("skill_of"):
		var skill_lines:= skill_breakdown_text(target.get_meta("skill_of"), target.get_meta("skill_slot", ""))
		if skill_lines != "":
			text = "%s\n%s" % [text, skill_lines]

	tooltip_plain = text

	var parts:= UI.split_flavor(text)
	var flavor_lines: PackedStringArray = parts[1]
	var main: String = parts[0]
	var terms:= Glossary.notes(main) if Settings.card_detail and not name_only else ""
	tooltip_label.text = main if terms == "" else "%s\n\n%s" % [main, terms]
	tooltip_main = main
	tooltip_label.visible = tooltip_label.text != ""
	tooltip_flavor_text.text = "\n".join(flavor_lines)
	tooltip_flavor.visible = not flavor_lines.is_empty()
	tooltip_flavor_rule.visible = tooltip_label.visible

	for label: Label in [tooltip_label, tooltip_flavor_text]:
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.custom_minimum_size.x = 0
	var widest:= maxf(tooltip_label.get_minimum_size().x, tooltip_flavor_text.get_minimum_size().x if tooltip_flavor.visible else 0.0)
	if widest > size.x * UI.TOOLTIP_MAX_RATIO:
		for label: Label in [tooltip_label, tooltip_flavor_text]:
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.custom_minimum_size.x = size.x * UI.TOOLTIP_MAX_RATIO
	elif tooltip_flavor.visible:

		tooltip_flavor_text.custom_minimum_size.x = 0
	tooltip_panel.reset_size()
	tooltip_panel.show()
	_place_tooltip(target, below)

	_place_tooltip.call_deferred(target, below, true)



func card_brief_line(card: CardData, user: Merc) -> String:
	if card == null or card.damage > 0 or card.block > 0:
		return ""
	var first: String = card.describe_for_tier(user.card_tier() if user != null else 1).get_slice("\n", 0).strip_edges()
	var end:= first.find(L.t("battle.detail.sentence_end"))
	return first.substr(0, end + 1) if end >= 0 and end < first.length() - 1 else first



func _place_tooltip(target: Control, below: bool, settled: bool = false) -> void:
	if not is_instance_valid(target) or not tooltip_panel.visible:
		return
	tooltip_panel.reset_size()


	if settled and size.y > 100.0 and tooltip_panel.size.y > maxf(size.y, get_viewport_rect().size.y) - TOOLTIP_GAP * 2 and tooltip_main != "" and tooltip_label.text != tooltip_main:
		tooltip_label.text = tooltip_main
		tooltip_panel.reset_size()
	var target_rect:= target.get_global_rect()
	var tooltip_size:= tooltip_panel.size
	var x:= target_rect.get_center().x - tooltip_size.x / 2
	var above_y:= target_rect.position.y - tooltip_size.y - TOOLTIP_GAP
	var below_y:= target_rect.end.y + TOOLTIP_GAP
	var y:= below_y if below else above_y
	if y < TOOLTIP_GAP:
		y = below_y
	elif y + tooltip_size.y > size.y - TOOLTIP_GAP:
		y = above_y

	if y < TOOLTIP_GAP or y + tooltip_size.y > size.y - TOOLTIP_GAP:
		y = clampf(target_rect.get_center().y - tooltip_size.y / 2, TOOLTIP_GAP, maxf(size.y - tooltip_size.y - TOOLTIP_GAP, TOOLTIP_GAP))
		x = target_rect.end.x + TOOLTIP_GAP if target_rect.get_center().x < size.x / 2 else target_rect.position.x - tooltip_size.x - TOOLTIP_GAP
	x = clampf(x, TOOLTIP_GAP, size.x - tooltip_size.x - TOOLTIP_GAP)
	tooltip_panel.global_position = Vector2(x, y)


func _hide_tooltip(keep_pending: bool = false) -> void:

	if not keep_pending:
		tip_pending = []


	if UI.shift_down:
		return
	tooltip_panel.hide()
	detail_panel.hide()





func toggle_card_detail() -> void:
	Settings.card_detail = not Settings.card_detail
	Settings.save()
	_update_detail_button()
	_hide_tooltip()


func _update_detail_button() -> void:
	detail_button.text = L.t("battle.ui.detail_button", { "v1": (L.t("battle.ui.on") if Settings.card_detail else L.t("battle.ui.off")) })







func card_breakdown(card: CardData, user: Merc, target: Enemy = null) -> Dictionary:
	var result:= {}
	if card.unplayable or user == null:
		return result

	var x_card: bool = card.cost_x
	card = x_preview(card, user)
	if card.damage > 0 and (not x_card or card.hits > 0):
		var steps:= []
		var total:= _attack_damage(user, target, _card_base_damage(card, user), -1, 0, card, steps)

		if splitter_gain(user) > 0.0:
			steps.append({ "label": L.t("battle.calc.splitter"), "factor": 1.0 + SPLITTER_GAIN, "active": target == null or not _path_bare(target), "note": L.t("battle.calc.splitter_note"), "icon": "" })

		if card.powder:
			steps.append({ "label": L.t("battle.calc.powder"), "factor": POWDER_TIMES, "active": target == null or not _path_bare(target), "note": L.t("battle.calc.powder_note"), "icon": "" })
		result["damage"] = { "steps": steps, "total": total, "hits": card.hits }
		if target != null:
			var dealt: Dictionary = _card_damage_preview(CardInstance.new(card, user))
			if dealt.has(target):
				result["damage"]["dealt"] = dealt[target]
				result["damage"]["blocked"] = preview_stopped[target][0]
				result["damage"]["absorbed"] = preview_stopped[target][1]
	if CardView.block_of(card) > 0:
		var steps:= []
		result["block"] = { "steps": steps, "total": _block_amount(user, user.card_value(card, CardView.block_of(card)), card, steps) }
	var cost_steps:= []
	result["cost"] = { "steps": cost_steps, "total": _cost_for(card, user, cost_steps) } if not x_card else { "steps": [], "total": 0 }
	return result



static func step_value_text(step: Dictionary) -> String:
	if step.has("factor"):

		if step.has("gain"):
			return L.t("battle.calc.times_gain", { "factor": str(step["factor"]), "gain": int(step["gain"]) })
		return "× %s" % str(step["factor"])
	if step.get("base", false):
		return str(step["value"])
	return "%s%d" % [L.t("battle.change.plus") if step["value"] > 0 else "−", absi(step["value"])]




func _show_card_detail(button: Control, card: CardData, user: Merc, by_hand: bool, target: Enemy = null) -> void:
	detail_source = button
	for child in detail_box.get_children():
		detail_box.remove_child(child)
		child.queue_free()

	var from:= CardView.origin(card)
	if not from.is_empty():
		var origin_row:= Icons.number(from["icon"], from["text"], from["text"], "", 20, 15, GOAL_COLOR)
		origin_row.name = "OriginLine"
		origin_row.alignment = BoxContainer.ALIGNMENT_BEGIN
		origin_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		detail_box.add_child(origin_row)

	if card.cost_x and user != null:
		var x_row:= UI.make_label(CardData.x_now_line(_x_card(card, user, energy), user.card_tier()), 15)
		x_row.name = "XNowLine"
		x_row.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		x_row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		x_row.custom_minimum_size.x = 360
		x_row.add_theme_color_override("font_color", CardView.X_COST_COLOR)
		detail_box.add_child(x_row)

	var move_now:= path_move_now_line(card, user)
	if move_now != "":
		var move_row:= UI.make_label(move_now, 15)
		move_row.name = "MoveNowLine"
		move_row.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		move_row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		move_row.custom_minimum_size.x = 360
		move_row.add_theme_color_override("font_color", CardView.UP_COLOR)
		detail_box.add_child(move_row)

	var cut_lines: PackedStringArray = button.get_meta("face_cut", PackedStringArray())
	if not cut_lines.is_empty():
		var cut_row:= UI.make_label("\n".join(cut_lines), 15)
		cut_row.name = "FaceCutLine"
		cut_row.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		cut_row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cut_row.custom_minimum_size.x = 360
		detail_box.add_child(cut_row)


	if not Settings.card_detail:

		var brief:= card_brief_line(card, user)
		if brief != "":
			var brief_row:= UI.make_label(brief, 15)
			brief_row.name = "BriefLine"
			brief_row.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			brief_row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			brief_row.custom_minimum_size.x = 300
			detail_box.add_child(brief_row)
		if CardData.COND_WORDS.has(card.cond) and user != null:
			var met:= _cond_met(card, user, target) if target != null and card.cond in CardData.TARGET_CONDS else cond_ready(CardInstance.new(card, user))

			var part_met:= not met and (_cond_partial_met(card, user, target) if target != null else cond_partial_ready(CardInstance.new(card, user)))
			var cond_text:= "%s %s" % [card.cond_name(), L.t("battle.detail.met") if met else L.t("battle.detail.not_met")]
			if part_met:
				cond_text = L.t("battle.detail.part_met", { "cond_word": card.cond_name(), "cond_part": CardData.cond_part(card.cond, 0) })
			var cond_row:= UI.make_label(cond_text, 15)
			cond_row.name = "CondLine"
			cond_row.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			cond_row.add_theme_color_override("font_color", CardView.UP_COLOR if met or part_met else DETAIL_OFF_COLOR)
			detail_box.add_child(cond_row)

		var off_reason:= card_block_reason(card, user)
		if off_reason != "":
			var off_row:= UI.make_label(L.t("battle.detail.unplayable") + off_reason.get_slice(L.t("battle.detail.sentence_end"), 0) + L.t("battle.detail.sentence_end"), 15)
			off_row.name = "BlockLine"
			off_row.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			off_row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			off_row.custom_minimum_size.x = 300
			off_row.add_theme_color_override("font_color", CardView.DOWN_COLOR)
			detail_box.add_child(off_row)
		if detail_box.get_child_count() == 0:
			detail_panel.hide()
			return
		tooltip_panel.hide()
		detail_panel.show()
		detail_panel.reset_size()
		_place_by_card(detail_panel, button, by_hand)
		return
	var breakdown:= card_breakdown(card, user, target)

	if button.get_meta("baton", false) and breakdown.has("cost") and int(breakdown["cost"]["total"]) > 0:
		breakdown["cost"]["steps"].append({ "label": L.t("battle.calc.supply", { "supply_name": Supplies.supply_name("generals_baton") }), "value": -int(breakdown["cost"]["total"]), "active": true, "note": L.t("battle.calc.this_turn"), "icon": "generals_baton" })
		breakdown["cost"]["total"] = 0
	var titles:= { "damage": ["intent_attack", L.t("battle.detail.damage")], "block": ["block", L.t("battle.detail.block")], "cost": ["energy", L.t("battle.detail.cost")] }
	for kind in ["damage", "block", "cost"]:

		if not breakdown.has(kind) or breakdown[kind]["steps"].size() <= 1:
			continue
		var part: Dictionary = breakdown[kind]
		if detail_box.get_child_count() > 0:
			detail_box.add_child(HSeparator.new())
		for step in part["steps"]:
			_add_detail_row(step["label"], step_value_text(step), _step_color(step, kind == "cost"), step.get("icon", ""),
				L.t("battle.detail.note", { "step": step["note"] }) if step["note"] != "" else "")
		var total_text:= str(part["total"])
		if part.get("hits", 1) > 1:
			total_text += L.t("battle.detail.hits", { "part": part["hits"] })
		_add_detail_row(L.t("battle.detail.total", { "titles": titles[kind][1] }), total_text, Color.WHITE, titles[kind][0], "", 16)
		if part.has("dealt"):

			if part["blocked"] > 0:
				_add_detail_row(L.t("battle.detail.target_block", { "display_name": target.display_name }), "−%d" % part["blocked"], CardView.DOWN_COLOR, "block")
			if part["absorbed"] > 0:
				_add_detail_row(L.t("battle.detail.target_armor", { "display_name": target.display_name }), "−%d" % part["absorbed"], CardView.DOWN_COLOR, "armor")
			_add_detail_row(L.t("battle.detail.to_hp"), "%d%s" % [part["dealt"], L.t("battle.detail.kill") if part["dealt"] >= target.hp else ""], Color(1.0, 0.85, 0.3), "hp", "", 16)
	if card_block_reason(card, user) != "":
		var reason:= UI.make_label(L.t("battle.detail.unplayable") + card_block_reason(card, user), 15)
		reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

		reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		reason.custom_minimum_size.x = 360
		reason.add_theme_color_override("font_color", CardView.DOWN_COLOR)
		detail_box.add_child(reason)
	var keywords:= card.get_keyword_tooltip()

	if button.get_meta("held", false):
		keywords = L.t("glossary.note_line", { "word": Glossary.shown_word("保留"), "text": Glossary.text_of("保留") }) + ("\n\n" + keywords if keywords != "" else "")

	var keyword_parts:= UI.split_flavor(keywords)
	keywords = str(keyword_parts[0]).strip_edges()

	if keywords != "":

		var only_origin:= detail_box.get_child_count() == (0 if from.is_empty() else 1)
		if detail_box.get_child_count() > 0:
			detail_box.add_child(HSeparator.new())
		var words:= UI.make_label(keywords, 18 if only_origin else 14)
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.custom_minimum_size.x = 360
		words.add_theme_color_override("font_color", Color.WHITE if only_origin else SUB_COLOR)
		detail_box.add_child(words)
	var card_flavor:= UI.make_flavor_box(keyword_parts[1], 14, 360.0)
	if card_flavor != null:
		detail_box.add_child(card_flavor)
	if detail_box.get_child_count() == 0:
		detail_panel.hide()
		return
	tooltip_panel.hide()
	detail_panel.show()
	detail_panel.reset_size()
	_place_by_card(detail_panel, button, by_hand)



func _step_color(step: Dictionary, lower_is_better: bool) -> Color:
	if not step["active"]:
		return DETAIL_OFF_COLOR
	if step.get("base", false):
		return Color.WHITE
	var up: bool = step["factor"] > 1.0 if step.has("factor") else step["value"] > 0
	return CardView.UP_COLOR if up != lower_is_better else CardView.DOWN_COLOR



func _add_detail_row(label_text: String, value_text: String, color: Color, icon: String = "", note: String = "", font_size: int = 14) -> void:
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if icon != "" and Icons.texture(icon) != null:
		var chip:= Icons.chip(icon, label_text, "", font_size + 4)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.modulate = Color.WHITE if color != DETAIL_OFF_COLOR else Color(1, 1, 1, 0.45)
		row.add_child(chip)
	var label:= UI.make_label(label_text + note, font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_color_override("font_color", color if color == DETAIL_OFF_COLOR else Color.WHITE)
	row.add_child(label)
	var value:= UI.make_label(value_text, font_size)
	value.custom_minimum_size.x = 56
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.add_theme_color_override("font_color", color)
	row.add_child(value)
	detail_box.add_child(row)



func _place_by_card(panel: Control, button: Control, by_hand: bool) -> void:
	var rect:= button.get_global_rect()

	var grown:= rect
	if by_hand:
		grown = Rect2(rect.get_center().x - CARD_SIZE.x * CARD_HOVER_SCALE / 2, rect.position.y + CARD_SIZE.y * (1.0 - CARD_HOVER_SCALE),
			CARD_SIZE.x * CARD_HOVER_SCALE, CARD_SIZE.y * CARD_HOVER_SCALE)
	var panel_size:= panel.size
	var x:= clampf(grown.get_center().x - panel_size.x / 2, TOOLTIP_GAP, size.x - panel_size.x - TOOLTIP_GAP)

	var y:= grown.position.y - panel_size.y - TOOLTIP_GAP - 16
	if y < TOOLTIP_GAP:

		x = grown.end.x + TOOLTIP_GAP
		if x + panel_size.x > size.x - TOOLTIP_GAP:
			x = grown.position.x - panel_size.x - TOOLTIP_GAP
		y = clampf(grown.end.y - panel_size.y, TOOLTIP_GAP, size.y - panel_size.y - TOOLTIP_GAP)
	panel.global_position = Vector2(x, y)



func _set_hovered_enemy(enemy: Enemy, inside: bool) -> void:
	if inside:
		hovered_enemy = enemy
	elif hovered_enemy == enemy:
		hovered_enemy = null

	if inside and not battle_over and enemy != null and not enemy.is_dead() and (selected_skill != null or (selected_card >= 0 and selected_card < hand.size() and hand[selected_card].data.needs_target())):
		var picking_card: CardData = hand[selected_card].data if selected_skill == null else null
		if enemy_hidden(enemy, picking_card, hand[selected_card].owner if selected_skill == null else null):
			message_label.text = L.t("battle.msg.target_hidden", { "display_name": enemy.display_name })
		elif provoked_target(enemy) != enemy:
			message_label.text = L.t("battle.msg.provoked_hover", { "display_name": enemy.display_name, "display_name2": provoked_target(enemy).display_name })

	if picking_now():
		detail_panel.hide()


func _process(_delta: float) -> void:

	target_lines.queue_redraw()


	if tip_watch and not Settings.touch_mode() and not UI.shift_down:
		var mouse:= UI.mouse_at
		if tooltip_panel.visible and not _source_under(tip_source, mouse):
			tooltip_panel.hide()
		if detail_panel.visible and not _source_under(detail_source, mouse):
			detail_panel.hide()

	if not tip_pending.is_empty() and (Settings.tip_mode == UI.TIP_NOW or UI.cursor_rested()):
		var shown: Callable = tip_pending[0]
		var target = tip_pending[1]
		tip_pending = []
		if is_instance_valid(target) and (target as Control).is_visible_in_tree() and not picking_now():
			shown.call()



func _source_under(source: Control, mouse: Vector2) -> bool:
	if not is_instance_valid(source) or not source.is_visible_in_tree():
		return false
	return source.get_global_rect().grow(SOURCE_MARGIN).has_point(mouse)




func _draw_target_lines() -> void:
	if battle_over:
		return

	for guarded in taunt_guarded():
		if merc_views.has(guarded):
			var rect: Rect2 = (merc_views[guarded] as Control).get_global_rect()
			var band:= Rect2(rect.position.x + 6, rect.end.y - 10, rect.size.x - 12, 8)
			target_lines.draw_rect(band, Color(1.0, 0.78, 0.3, 0.55 if guarded == taunter else 0.3))
			target_lines.draw_rect(band, Color(1.0, 0.82, 0.35, 0.8), false, 1.5)

	for drawn_enemy in provoke_guarded():
		var drawn_view:= _view_of(drawn_enemy)
		if drawn_view == null:
			continue
		var drawn_rect: Rect2 = (drawn_view as Control).get_global_rect()
		var drawn_band:= Rect2(drawn_rect.position.x + 6, drawn_rect.end.y - 10, drawn_rect.size.x - 12, 8)
		var drawing: bool = drawn_enemy.get_status("provoke") > 0 or drawn_enemy.get_status("provoke_all") > 0
		target_lines.draw_rect(drawn_band, Color(0.95, 0.5, 0.25, 0.6 if drawing else 0.3))
		target_lines.draw_rect(drawn_band, Color(1.0, 0.6, 0.3, 0.85), false, 1.5)

	var arrivals:= {}
	for i in enemies.size():
		var enemy:= enemies[i]
		if enemy.is_dead() or not EnemyTypes.targets_merc(_action_of(enemy)):
			continue
		var target:= _enemy_target(enemy)
		if target == null:
			continue
		var enemy_view:= enemy_views[i]
		var merc_view: CombatantView = merc_views[target]
		var strong: bool = enemy_view.hovered or merc_view.hovered


		var front_layer: Control = _front_layer_view()
		var to_fence: bool = _fence_takes(enemy) and front_layer != null
		var color: Color = TARGET_LINE_COLORS[i % TARGET_LINE_COLORS.size()]
		color.a = 1.0 if strong else 0.65
		var arrival_key = "fence" if to_fence else target
		var count: int = arrivals.get(arrival_key, 0)
		arrivals[arrival_key] = count + 1
		var from_rect:= enemy_view.get_global_rect()

		var to_rect:= merc_view.forecast_slot.get_global_rect()
		if to_fence:
			to_rect = front_layer.get_global_rect()
		var start:= Vector2(from_rect.get_center().x, from_rect.position.y + 2)
		var end:= Vector2(to_rect.get_center().x + [0, -20, 20][count % 3], to_rect.position.y - 4)


		var top:= minf(start.y, end.y) - 50 - i * (16 if enemies.size() <= 3 else 9)
		var points: PackedVector2Array = []
		for step in 33:
			points.append(start.bezier_interpolate(
				Vector2(start.x, top), Vector2(end.x, top), end, step / 32.0))
		target_lines.draw_polyline(points, color, 5.0 if strong else 3.0, true)
		target_lines.draw_circle(start, 5, color)

		var direction:= Vector2.DOWN
		var side:= direction.orthogonal() * 8
		target_lines.draw_colored_polygon(
			[end + direction * 6, end - direction * 12 + side, end - direction * 12 - side], color)
	_draw_egg_lines()



func _draw_egg_lines() -> void:
	if egg_view == null or not is_instance_valid(egg_view) or egg_unit.is_dead() or egg_view.forecast_slot == null:
		return
	var count:= 0
	for i in enemies.size():
		var enemy:= enemies[i]
		if enemy.is_dead() or not DragonEgg.is_thief(enemy) or i >= enemy_views.size():
			continue
		var enemy_view:= enemy_views[i]
		var strong: bool = enemy_view.hovered or egg_view.hovered
		var color: Color = DragonEgg.EGG_COLOR
		color.a = 1.0 if strong else 0.7
		var from_rect:= enemy_view.get_global_rect()
		var to_rect:= egg_view.forecast_slot.get_global_rect()
		var start:= Vector2(from_rect.get_center().x, from_rect.position.y + 2)
		var end:= Vector2(to_rect.get_center().x + [0, -20, 20][count % 3], to_rect.position.y - 4)
		count += 1
		var top:= minf(start.y, end.y) - 70 - count * 12
		var points: PackedVector2Array = []
		for step in 33:
			points.append(start.bezier_interpolate(Vector2(start.x, top), Vector2(end.x, top), end, step / 32.0))
		target_lines.draw_polyline(points, color, 5.0 if strong else 3.0, true)
		target_lines.draw_circle(start, 5, color)
		var side:= Vector2.DOWN.orthogonal() * 8
		target_lines.draw_colored_polygon([end + Vector2.DOWN * 6, end - Vector2.DOWN * 12 + side, end - Vector2.DOWN * 12 - side], color)



func _refresh_fences() -> void:
	if fence_row == null:
		return
	for child in fence_row.get_children():
		fence_row.remove_child(child)
		child.queue_free()
	fence_views = []
	fence_views.resize(fences.size())

	var under:= 118.0 if not compact else 100.0
	for merc in mercs:
		var view: CombatantView = merc_views.get(merc)
		if view != null and view.is_inside_tree() and view.size.y > 0:
			under = view.get_global_rect().end.y - view.body.get_global_rect().end.y
			break
	for i in range(fences.size() - 1, -1, -1):
		var view:= _make_fence_view(fences[i], i == 0, under)
		fence_row.add_child(view)
		fence_views[i] = view

	corpse_view = null
	if corpse_up():
		corpse_view = _make_corpse_view(under)
		fence_row.add_child(corpse_view)
	_refresh_altar(under)



func _make_fence_view(fence: Dictionary, front: bool, under: float) -> Control:
	var box:= VBoxContainer.new()
	box.name = "FenceView"
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_STOP

	var width:= fence_width


	var label:= UI.make_label("%d/%d" % [fence["hp"], fence["max_hp"]], 13 if not compact else 11)
	label.name = "FenceHp"

	if label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x > width:
		label.text = str(fence["hp"])
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var label_holder:= Control.new()
	label_holder.custom_minimum_size = Vector2(width, label.get_combined_minimum_size().y)
	label_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label_holder.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.add_child(label_holder)
	var bar:= ProgressBar.new()
	bar.max_value = fence["max_hp"]
	bar.value = fence["hp"]
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width - 6, 8)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill:= StyleBoxFlat.new()
	fill.bg_color = FENCE_COLOR
	bar.add_theme_stylebox_override("fill", fill)
	box.add_child(bar)
	var picture:= TextureRect.new()
	picture.texture = load(FENCE_IMAGE) if ResourceLoader.exists(FENCE_IMAGE) else null
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(width, width * 1.15)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(picture)

	var lv: int = int(fence.get("level", 1))
	var notes: PackedStringArray = []

	if lv > 1:
		notes.append("★".repeat(lv) + "☆".repeat(FENCE_MAX_LEVEL - lv))
	if fence["thorns"] + fence_level_thorns(fence) > 0:
		notes.append(L.t("battle.fence.thorns", { "fence": fence["thorns"] + fence_level_thorns(fence) }))
	if fence["rebuild"] > 0:
		notes.append(L.t("battle.fence.rebuild", { "fence": fence["rebuild"] }))
	if fence["sturdy"] > 0:
		notes.append(L.t("battle.fence.sturdy", { "fence": fence["sturdy"] }))
	var note_label:= UI.make_label(" ".join(notes), 12 if not compact else 10)
	note_label.custom_minimum_size.x = width
	UI.fit_text(note_label, 12 if not compact else 11, 10)
	note_label.add_theme_color_override("font_color", FENCE_COLOR.lightened(0.35))
	note_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(note_label)
	var spacer:= Control.new()
	spacer.custom_minimum_size.y = maxf(under - note_label.get_combined_minimum_size().y - 2, 0.0)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)

	var lines: PackedStringArray = [L.t("battle.fence.head", { "fence": fence["name"], "display_name": MercTypes.shown_name(fence["owner"].display_name), "fence3": fence["hp"], "fence4": fence["max_hp"] }),
		L.t("battle.fence.front") if front else L.t("battle.fence.behind")]
	if lv > 1:
		lines.append(L.t("pr.fence.level_text", { "n": lv, "t": fence_level_thorns(fence) }) + (L.t("pr.fence.level_regen", { "n": FENCE_LEVEL_REGEN }) if lv >= FENCE_MAX_LEVEL else ""))
	if fence["thorns"] + fence_level_thorns(fence) > 0:
		lines.append(L.t("battle.fence.thorns_text", { "fence": fence["thorns"] + fence_level_thorns(fence) }))
	if fence["rebuild"] > 0:
		lines.append(L.tn("battle.fence.rebuild_text", int(fence["rebuild"]), { "fence": fence["rebuild"] }))
	if fence["sturdy"] > 0:
		lines.append(L.t("battle.fence.sturdy_text", { "fence": fence["sturdy"], "fence2": fence["sturdy"] }))
	var text:= "\n".join(lines)
	box.mouse_entered.connect(func(): _show_tooltip(picture, text))
	box.mouse_exited.connect(_hide_tooltip)

	var picking: CardData = hand[selected_card].data if selected_card >= 0 and selected_card < hand.size() else null
	if picking != null and picking.fence_up and not picking.siege_card() and lv < FENCE_MAX_LEVEL and siege_pick_needed(picking):
		picture.modulate = CombatantView.TARGET_COLOR
		label.add_theme_color_override("font_color", CombatantView.TARGET_COLOR)
	box.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_act("_on_fence_clicked", [fences.find(fence)]))
	return box




func _enemy_intent_text(enemy: Enemy) -> String:

	if enemy.is_dead():
		return L.t("battle.intent.rise") if enemy.will_rise else ""
	if _will_flee(enemy):
		return L.t("battle.intent.flee")
	if enemy.flinched:
		return L.t("battle.intent.staggered")

	if _fresh_waiting(enemy):
		return L.t("enemy.act.watching")

	if DragonEgg.is_thief(enemy) and DragonEgg.carrying():
		return L.t("egg.intent.text", { "n": DragonEgg.THIEF_HIT })
	var target:= _enemy_target(enemy)

	if forecast_aim.has(enemy) and forecast_aim[enemy][0] in _living_mercs():
		target = forecast_aim[enemy][0]
	if target == null:
		return ""
	var lines:= EnemyTypes.describe_action(_shown_action(enemy, target), -1, 1, _aim_name(enemy, target))

	if enemy.winding():
		lines.append(windup_word(enemy))
		lines.append(L.t("battle.intent.next", { "join": L.t("battle.sep.comma").join(EnemyTypes.describe_action(enemy.wound_action())) }))

	if _actions_this_turn(enemy) >= 2:
		lines[0] = L.t("battle.intent.first_prefix") + lines[0] if not lines.is_empty() else L.t("battle.intent.first")
		enemy.turn_index += 1
		var second_target:= _enemy_target(enemy)
		if second_target != null:
			lines.append(L.t("battle.intent.second", { "join": L.t("battle.sep.comma").join(EnemyTypes.describe_action(_shown_action(enemy, second_target), -1, 1, MercTypes.shown_name(second_target.display_name))) }))
		enemy.turn_index -= 1
	return "\n".join(lines)




func _enemy_intent_parts(enemy: Enemy) -> Array:
	if enemy.is_dead():
		return [{ "icon": "intent_rise", "value": "", "title": L.t("battle.intent.rise"), "text": L.t("battle.intent.rise_text") }] if enemy.will_rise else []
	if _will_flee(enemy):
		return EnemyTypes.intent_parts({ "flee": true })
	if enemy.flinched:
		return [{ "icon": "intent_wait", "value": "", "title": L.t("battle.intent.staggered"), "text": L.t("battle.intent.staggered_text") },
			{ "label": L.t("battle.intent.staggered") }]

	if _fresh_waiting(enemy):
		return EnemyTypes.intent_parts({ "watching": true }) + [{ "label": L.t("enemy.act.watching") }]

	if _action_of(enemy).get("breath", false):
		return EnemyTypes.intent_parts({ "breath": true }) + [{ "label": L.t("enemy.act.breath") }]

	if enemy.type_id == Quests.HOSTAGE_TYPE:
		return [{ "label": L.t("battle.intent.bound"), "tip": L.t(Quests.HOSTAGE_RULE) }]

	if r502_listen.has(enemy):
		return _r502_listen_intent(enemy)

	if enemy.asleep:
		return [{ "icon": "intent_wait", "value": "", "title": L.t("battle.intent.sleep"), "text": L.t("battle.intent.sleep_text") }, { "label": L.t("battle.intent.sleep") }]

	if enemy.pinned and enemy.rammed:

		return [{ "icon": "intent_wait", "value": "", "title": L.t("battle.intent.rammed"), "text": L.t("battle.intent.rammed_text") }, { "label": L.t("battle.intent.rammed") }]
	if enemy.pinned:
		return [{ "icon": "intent_wait", "value": "", "title": L.t("battle.intent.pinned"), "text": L.t("battle.intent.pinned_text") }, { "label": L.t("battle.intent.pinned") }]

	if _bound_now(enemy) and _action_of(enemy).get("bound", false):
		return [{ "icon": "intent_bind", "value": "", "title": L.t("battle.intent.bind"), "text": L.t("battle.intent.bind_text") }, { "label": L.t("battle.intent.bind") }]

	if DragonEgg.is_thief(enemy) and DragonEgg.carrying():
		var egg_text:= L.t("egg.intent.text", { "n": DragonEgg.THIEF_HIT })
		return [{ "icon": "intent_attack", "value": str(DragonEgg.THIEF_HIT), "title": L.t("egg.intent.title"), "text": egg_text },
			{ "label": "→ %s" % L.t("egg.unit.name"), "tip": egg_text }]
	var target:= _enemy_target(enemy)

	if forecast_aim.has(enemy) and forecast_aim[enemy][0] in _living_mercs():
		target = forecast_aim[enemy][0]
	if target == null:
		return []

	if master_now(enemy):
		return _master_intent_parts(enemy, target)


	if enemy.winding():
		var tip:= _windup_tip(enemy, target)

		if watch_active():
			return _watch_windup_parts(enemy, target, tip)
		return [{ "icon": "intent_wait", "value": L.t("battle.intent.winding"), "title": L.t("battle.intent.winding"), "text": tip, "windup": true },
			{ "label": windup_word(enemy), "tip": tip }]
	var parts:= EnemyTypes.intent_parts(_shown_action(enemy, target))

	var hit_lines:= _intent_hit_lines(enemy)
	if EnemyTypes.targets_merc(_action_of(enemy)):

		var aim:= { "label": "→ %s" % _aim_name(enemy, target) }
		if not hit_lines.is_empty():
			aim["tip"] = "\n".join(hit_lines)
		parts.append(aim)
	elif not hit_lines.is_empty():
		parts.append({ "label": L.t("battle.fc.all_head"), "tip": "\n".join(hit_lines) })



	if _actions_this_turn(enemy) >= 2:
		enemy.turn_index += 1
		var second_target:= _enemy_target(enemy)
		var second_parts: Array = []
		if second_target != null:
			second_parts = EnemyTypes.intent_parts(_shown_action(enemy, second_target))
			if EnemyTypes.targets_merc(_action_of(enemy)):
				second_parts.append({ "label": "→ %s" % _aim_name(enemy, second_target) })
		enemy.turn_index -= 1
		var first_icons:= parts.filter(func(part): return not part.has("label"))
		var second_icons:= second_parts.filter(func(part): return not part.has("label"))
		var first_words:= parts.filter(func(part): return part.has("label")).map(func(part): return String(part["label"]))
		var second_words:= second_parts.filter(func(part): return part.has("label")).map(func(part): return String(part["label"]))
		var merged: Array = []
		if not first_icons.is_empty():
			merged.append({ "label": "①", "inline": true })
			merged.append_array(first_icons)
		if not second_icons.is_empty():
			merged.append({ "label": "②", "inline": true })
			merged.append_array(second_icons)
		var both_words:= first_words + second_words
		if not first_words.is_empty() and not second_words.is_empty() and first_words != second_words:

			var strip:= func(word: String) -> String: return word.trim_prefix("→ ").trim_prefix("→")
			var aims:= func(words: Array) -> bool: return words.all(func(word): return String(word).begins_with("→"))
			if aims.call(first_words) and aims.call(second_words):
				merged.append({ "label": "→ ①%s ②%s" % [L.t("battle.sep.dot").join(first_words.map(strip)), L.t("battle.sep.dot").join(second_words.map(strip))] })
			else:
				for word in first_words:
					merged.append({ "label": "①" + word })
				for word in second_words:
					merged.append({ "label": "②" + word })
		else:
			for word in both_words:
				if not merged.any(func(part): return part.get("label", "") == word):
					merged.append({ "label": word })
		return merged
	return parts



static func windup_word(enemy: Enemy) -> String:
	return L.t("battle.intent.stagger_at", { "n": enemy.flinch_at() })



func _windup_tip(enemy: Enemy, target: Combatant) -> String:
	var lines: PackedStringArray = []
	var wound: Dictionary = enemy.wound_action()
	var shown:= wound.duplicate()
	if target != null and wound.has("damage"):
		skip_sturdy = true
		shown["damage"] = _attack_damage(enemy, target, wound["damage"], 1 if _lasts_into_enemy_turn(target, "vulnerable") else 0)
		skip_sturdy = false
	if wound.has("damage_all"):
		skip_sturdy = true
		wave_attack = true
		shown["damage_all"] = _attack_damage(enemy, null, wound["damage_all"])
		wave_attack = false
		skip_sturdy = false

	var parts: PackedStringArray = []
	var shown_label:= L.t("enemy.act.label", { "label": EnemyTypes.action_label(shown) }) if shown.has("label") else ""
	for line in EnemyTypes.describe_action(shown):
		if line != shown_label:
			parts.append(line)
	var name_text: String = L.t("battle.intent.quoted", { "action_label": EnemyTypes.action_label(wound) }) if wound.has("label") else L.t("battle.intent.big_blow")
	var aim:= ""
	if target != null and EnemyTypes.targets_merc(wound):
		aim = " → %s" % _aim_name(enemy, target)
	lines.append(L.t("battle.intent.windup_then", { "name_text": name_text, "join": L.t("battle.sep.dot").join(parts), "aim": aim }))

	var now: PackedStringArray = []
	var now_action: Dictionary = _action_of(enemy)
	var now_label:= L.t("enemy.act.label", { "label": EnemyTypes.action_label(now_action) }) if now_action.has("label") else ""
	for line in EnemyTypes.describe_action(now_action):
		if line != L.t("enemy.act.windup") and line != now_label:
			now.append(line)
	if not now.is_empty():
		lines.append(L.t("battle.intent.windup_now", { "join": L.t("battle.sep.dot").join(now) }))
	lines.append(L.t("battle.intent.windup_stagger", { "n": enemy.flinch_at() }))
	lines.append(L.t("battle.intent.windup_hint"))
	return "\n".join(lines)




func _actions_this_turn(enemy: Enemy) -> int:
	if enemy.is_dead() or enemy.flinched or _will_flee(enemy) or _fresh_waiting(enemy):
		return 1

	if _acts_twice(enemy):
		return 2
	for commander in _living_enemies():
		if commander != enemy and not commander.flinched and _action_of(commander).get("command", false) and _command_target(commander) == enemy:
			return 2

		if commander != enemy and not commander.flinched and _action_of(commander).get("command_all", false) and enemy in _command_all_targets(commander):
			return 2
	return 1




func _acts_twice(enemy: Enemy) -> bool:
	if not double_act_enabled or not EnemyTypes.TYPES.get(enemy.type_id, {}).get("double_act", false):
		return false
	if enemy.is_dead() or enemy.flinched or enemy.asleep or enemy.pinned or _will_flee(enemy) or _fresh_waiting(enemy):
		return false
	if _action_of(enemy).get("windup", false):
		return false
	enemy.turn_index += 1
	var next_winds: bool = _action_of(enemy).get("windup", false)
	enemy.turn_index -= 1
	return not next_winds



static var double_act_enabled:= true



func _shown_action(enemy: Enemy, target: Combatant) -> Dictionary:
	var action:= _action_of(enemy)
	var shown:= action.duplicate()

	skip_sturdy = true
	if shown.has("damage"):
		shown["damage"] = _attack_damage(
			enemy, target, action["damage"], 1 if _lasts_into_enemy_turn(target, "vulnerable") else 0)
	if shown.has("damage_all"):
		wave_attack = true
		shown["damage_all"] = _attack_damage(enemy, null, action["damage_all"])
		wave_attack = false
	if shown.has("block"):
		shown["block"] = _block_amount(enemy, action["block"])

	if shown.has("provoke"):
		shown["block"] = _block_amount(enemy, _provoke_block(enemy))
	skip_sturdy = false
	return shown



func _refresh_ui() -> void:

	_hide_tooltip(true)

	UI.tips_hushed = picking_now()
	if UI.tips_hushed:
		tip_pending = []

	_refresh_pouch()

	if watch_mark != null:
		watch_mark.visible = watch_active()

	_refresh_lullaby_mark()

	_refresh_volley_mark()

	if defend_label != null:
		var defend_left: int = maxi(int(contract["defend"].get("turns", 0)) - maxi(turn_number, 1) + 1, 0)
		defend_label.text = L.t("battle.ui.defend_left", { "defend_left": defend_left }) if defend_left > 1 else L.t("battle.ui.defend_last")
		defend_label.tooltip_text = defend_label.text + "\n" + L.t("battle.ui.defend_tip")

	_fit_top_marks.call_deferred()


	var living_mercs:= _living_mercs()
	var choosing_ally:= selected_card >= 0 and hand[selected_card].data.needs_ally_target()

	if pouch_picking >= 0 and pouch_picking < Run.pouch.size() and Pouch.target(Run.pouch[pouch_picking]) == Pouch.ALLY:
		choosing_ally = true
	for i in mercs.size():
		var view: CombatantView = merc_views[mercs[i]]
		ally_row.move_child(view, mercs.size() - 1 - i)

		view.sturdy = _sturdy_of(mercs[i]) if not mercs[i].is_dead() else 0

		view.grit_ready = _grit_ready(mercs[i])
		view.sturdy_text = sturdy_sources(mercs[i])

		view.shoulder = _shoulder_cut(mercs[i]) if not mercs[i].is_dead() else 0

		view.lasting = lasting_of(mercs[i])
		view.lasting_stats = lasting_stats
		view.refresh([], choosing_ally, i == 0)

		for slot in Equipment.SLOTS:
			view.refresh_skill(can_use_skill(mercs[i], slot), selected_skill == mercs[i] and selected_skill_slot == slot, skill_used(mercs[i], slot), slot)

			view.set_skill_number(slot, skill_number_text(mercs[i], slot) if not Equipment.skill(mercs[i].slot_item(slot)).is_empty() else "")
		view.refresh_spent(spent_marks(mercs[i]))
		view.refresh_flee(flee_ready == mercs[i] and not battle_over and not input_locked and not enemy_phase)

	if egg_view != null and is_instance_valid(egg_view):
		_sync_egg_hp()
		egg_view.refresh([], selected_card >= 0 and selected_card < hand.size() and egg_takes(hand[selected_card].data), false)
	_refresh_spent_supplies()


	for child in swap_row.get_children():
		child.queue_free()
	var swap_cell: int = cell_width + view_gap

	var lead:= _make_spacer(swap_cell / 2.0)
	lead.mouse_filter = Control.MOUSE_FILTER_IGNORE
	swap_row.add_child(lead)
	for slot in range(mercs.size() - 1):
		var cell:= CenterContainer.new()
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.custom_minimum_size.x = swap_cell
		swap_row.add_child(cell)

		var front_index:= mercs.size() - 2 - slot
		if front_index + 1 < living_mercs.size():
			cell.add_child(_make_swap_button(front_index))

	_refresh_fences()
	_refresh_siege()

	_refresh_works_343()
	var reachable: Array[Enemy] = []
	if pouch_picking >= 0 and pouch_picking < Run.pouch.size() and Pouch.target(Run.pouch[pouch_picking]) == Pouch.ENEMY:

		for one in _living_enemies():
			if not one.hostage:
				reachable.append(one)
	elif selected_skill != null:

		reachable = _living_enemies()
	elif selected_siege >= 0 or (selected_card >= 0 and selected_card < hand.size() and hand[selected_card].data.siege_volley):

		reachable = _living_enemies()
	elif selected_card >= 0 and hand[selected_card].data.needs_target():
		reachable = _card_pool(hand[selected_card].data, hand[selected_card].owner)
		if hand[selected_card].data.any_target:
			reachable = _living_enemies()

	var picking: CardData = hand[selected_card].data if selected_skill == null and selected_card >= 0 and selected_card < hand.size() else null
	for hidden_one in reachable.duplicate():
		if enemy_hidden(hidden_one, picking, hand[selected_card].owner if picking != null else null):
			reachable.erase(hidden_one)
	var front_enemy: Enemy = null
	if not _living_enemies().is_empty():
		front_enemy = _living_enemies()[0]

	var flag_at: int = Surrender.flag_of(_living_enemies()) if not battle_over else 0
	for enemy in enemies:
		enemy.flag_hp = flag_at if not enemy.is_dead() else 0

	forecast_by_enemy = {}
	forecast_aim = {}
	if not battle_over and not input_locked:
		_incoming_damage()
	for i in enemies.size():

		enemy_views[i].sturdy = enemies[i].sturdy() if enemies[i].bonus_sturdy > 0 and not enemies[i].traits.has("sturdy") else 0

		enemy_views[i].turn_now = turn_number
		enemy_views[i].snipe_name = MercTypes.shown_name(_snipe_target(enemies[i]).display_name) if _snipe_target(enemies[i]) != null else ""


		enemy_views[i].moved_mark = MOVED_HIT_BONUS if enemies[i] in moved_enemies and not enemies[i].is_dead() else 0
		enemy_views[i].behind_mark = picking != null and enemies[i] in reachable and _behind_marks(picking, hand[selected_card].owner, enemies[i])
		enemy_views[i].refresh(
			_enemy_intent_parts(enemies[i]), enemies[i] in reachable, enemies[i] == front_enemy)

	energy_label.text = "%d / %d" % [energy, MAX_ENERGY + formation_bonus(formation_count)["energy"]]

	_refresh_formation_table()
	Icons.set_number(draw_label, str(draw_pile.size()))
	Icons.set_number(discard_label, str(discard_pile.size()))

	deck_button.text = L.t("battle.ui.company_deck", { "_deck_size": _deck_size() })
	end_turn_button.disabled = battle_over or input_locked
	_style_end_turn()
	if undo_swap_button != null:
		undo_swap_button.visible = not swap_undo.is_empty() and not battle_over and not input_locked
	if retreat_button != null:
		retreat_button.visible = can_retreat_here() and not battle_over and not fleeing
		retreat_button.disabled = input_locked or enemy_phase
	if belly_label != null:
		belly_label.text = L.t("battle.belly.label", { "n": digest_amount() })
	_refresh_steal_label()
	if exhaust_label != null:
		exhaust_label.visible = is_exhausted() and not battle_over
		if exhaust_label.visible:
			var exhaust_share:= fatigue_share()
			exhaust_label.tooltip_text = L.t("battle.exhausted.tip", { "fatigue": exhaust_share.x, "total": exhaust_share.y, "percent": EXHAUST_PERCENT, "n": exhaust_amount(), "grow": EXHAUST_GROW })

	(draw_label.get_child(1) as Label).add_theme_color_override("font_color", Color(1.0, 0.6, 0.35) if draw_pile.size() < HAND_SIZE else Color.WHITE)
	draw_label.tooltip_text = L.t("battle.ui.draw_tip", { "v1": (L.t("battle.ui.draw_low") if draw_pile.size() < HAND_SIZE else "") })
	if keep_button != null:
		keep_button.visible = Supplies.stat("keep_card") > 0
		keep_button.text = L.t("battle.ui.keep", { "shown_name": kept_card.data.shown_name() }) if kept_card != null and kept_card in hand else (L.t("battle.ui.keep_picking") if keeping else L.t("battle.ui.keep_pick"))
		keep_button.tooltip_text = "%s\n%s" % [keep_button.text, L.t("battle.ui.keep_tip")]
	_refresh_boss_loot()
	if hold_done_button != null:
		hold_done_button.visible = stashing and not battle_over
		hold_done_button.text = L.t("battle.ui.hold_done", { "n": hold_left })
		hold_done_button.tooltip_text = L.t("battle.ui.hold_done_tip")



	var reusable:= {}
	if reuse_hand_cards:
		for j in mini(hand_buttons.size(), hand_button_keys.size()):
			var old_button = hand_buttons[j]
			if is_instance_valid(old_button) and not (old_button as Node).is_queued_for_deletion() and (old_button as Node).get_parent() == hand_box:
				reusable[hand_button_keys[j]] = old_button
	var kept_buttons:= {}
	var new_keys: Array = []
	for i in hand.size():
		var key:= _hand_key(hand[i], i) if reuse_hand_cards else ""
		new_keys.append(key)
		if key != "" and reusable.has(key):
			kept_buttons[i] = reusable[key]
			reusable.erase(key)
	for child in hand_box.get_children():
		if not kept_buttons.values().has(child):
			child.queue_free()
	hand_buttons.clear()
	hand_button_keys = new_keys



	var hand_room: float = maxf(size.x - SCREEN_MARGIN * 2 - LEFT_STRIP_WIDTH - 8.0 - 16.0 - FORMATION_TABLE_WIDTH - END_TURN_SIZE.x - 12.0, 400.0)


	if hand_left != null and hand_right != null:
		var sides: float = maxf(hand_left.get_combined_minimum_size().x, FORMATION_TABLE_WIDTH) + maxf(hand_right.get_combined_minimum_size().x, END_TURN_SIZE.x) + 8.0 * 2.0
		hand_room = minf(hand_room, size.x - SCREEN_MARGIN * 2 - LEFT_STRIP_WIDTH - 8.0 - sides - 12.0)
	var gap: int = 10
	if hand.size() > 1 and hand.size() * CARD_SIZE.x + (hand.size() - 1) * 10 > hand_room:
		gap = int((hand_room - hand.size() * CARD_SIZE.x) / (hand.size() - 1))
	hand_box.add_theme_constant_override("separation", gap)
	var hovered_kept:= -1
	for i in hand.size():
		if kept_buttons.has(i):
			var kept: Button = kept_buttons[i]

			kept.modulate = DISABLED_CARD_TINT if kept.disabled else Color.WHITE
			if not kept.is_hovered():
				_zoom_card(kept, false)
			elif not Settings.touch_mode():
				hovered_kept = i
			hand_buttons.append(kept)
			hand_box.move_child(kept, i)
		else:
			hand_buttons.append(_make_card_button(hand[i], i))
			hand_box.add_child(hand_buttons[i])
			hand_box.move_child(hand_buttons[i], i)

	if drew_count > 0:
		fx.slide_in(hand_buttons.slice(maxi(hand_buttons.size() - drew_count, 0)))
		drew_count = 0

	hovered_card = -1

	if hovered_kept >= 0:
		hovered_card = hovered_kept
		_hover_card_detail(hand_buttons[hovered_kept], hand[hovered_kept].data, hand[hovered_kept].owner, true)
	_refresh_forecasts()

	Guide.watch_battle(self)






func _gear_cond_met(cond: String, user: Merc, target: Combatant, card: CardData) -> bool:
	if cond in Equipment.GEAR_TARGET_CONDS:
		var enemy:= target as Enemy
		if enemy == null:
			return false
		match cond:
			"moved": return enemy in moved_enemies
			"own_moved": return enemy in own_moved.get(user, [])
			"weak": return enemy.get_status("weak") > 0
			"poison": return enemy.get_status("poison") > 0
			"flinched": return enemy.flinched
			"winding": return enemy.winding()
			"beast": return EnemyTypes.TYPES.get(enemy.type_id, {}).get("faction", "") == "beast"
			"armored": return enemy.armor > 0
			"full_hp": return enemy.hp >= enemy.max_hp

			"rearmost": return not _line_enemies().is_empty() and _line_enemies()[-1] == enemy
		return false
	match cond:

		"charged": return user in charged_mercs
		"combo":
			var previous = _play_state(user, card)["previous"] if card != null else last_card_user
			return previous != null and previous != user or Events.oath_combo(user, mercs) or _twin_combo(user)
		"wounded": return is_wounded(user)
		"hidden": return user.get_status("hide") > 0 or user.get_status("dodge") > 0
		"five": return _crew().size() >= 5
		"four": return _crew().size() >= 4
		"behind": return is_behind(user)
		"first_turn": return turn_number <= 1
		"block": return user.block > 0

		"fallen": return fallen_percent_top() > 0
	return false



func _fallen_label(merc: Merc) -> String:
	return L.t("battle.fallen_label", { "display_name": MercTypes.shown_name(merc.display_name), "tier": merc.tier }) if merc != null else ""



func fallen_percent_top() -> int:
	var top:= 0
	for merc in fallen:
		top = maxi(top, Merc.fall_percent(merc))
	return top



func _gear_extra_damage(attacker: Merc, target: Combatant, card: CardData, steps) -> int:
	var id:= attacker.weapon
	if id == "":
		return 0
	var item: Dictionary = Equipment.ITEMS[id]
	var total:= 0
	if item.has("gear_cond"):
		var cond: String = item["gear_cond"]
		var bonus:= int(item.get("cond_damage", 0))

		if cond == "fallen" and fallen_percent_top() > 0:
			bonus = Merc.scaled_by_fall(bonus, fallen_percent_top())
		total += _plus(steps, "%s%s" % [Equipment.item_name(id), L.t(Equipment.GEAR_COND_WORDS[cond][1])], bonus,
			_gear_cond_met(cond, attacker, target, card), L.t(Equipment.GEAR_COND_WORDS[cond][0]))
	if int(item.get("multi_hit_bonus", 0)) > 0:
		total += _plus(steps, _gear_label(attacker) + L.t("battle.calc.multi_suffix"), int(item["multi_hit_bonus"]), card != null and card.hits > 1, L.t("battle.calc.multi_each"))

	if int(item.get("bonus_damage", 0)) > 0:
		total += _plus(steps, _gear_label(attacker) + L.t("item.calc.bonus"), int(item["bonus_damage"]))

	if int(item.get("first_strike", 0)) > 0:
		total += _plus(steps, _gear_label(attacker) + L.t("item.calc.first_strike"), int(item["first_strike"]), int(gear_attacks.get(attacker, 0)) == 0)

	if int(item.get("arrow_damage", 0)) > 0:
		total += _plus(steps, _gear_label(attacker) + L.t("battle.calc.arrow_bonus"), int(item["arrow_damage"]), card != null and card.arrow)

	if int(item.get("hidden_arrow", 0)) > 0:
		total += _plus(steps, _gear_label(attacker) + L.t("battle.calc.arrow_bonus"), int(item["hidden_arrow"]), card != null and card.arrow and _gear_cond_met("hidden", attacker, target, card), L.t("item.cond.hidden.0"))
	return total



func _gear_cond_ready(instance: CardInstance) -> bool:
	var card:= instance.data
	var user:= instance.owner
	if user == null or user.is_dead() or user.weapon == "":
		return false
	var item: Dictionary = Equipment.ITEMS.get(user.weapon, {})
	if user.gear_stat("four_neighbor_block") > 0 and _is_block_card(card) and not once_spent(_gear_key(user, "four_neighbor_block")):
		return true
	if not item.has("gear_cond") or card.damage <= 0:
		return false
	var cond: String = item["gear_cond"]
	if cond in Equipment.GEAR_TARGET_CONDS:
		var pool: Array = _living_enemies() if card.any_target or card.target_all or card.hit_moved else _card_pool(card, user)
		return pool.any(func(enemy): return _gear_cond_met(cond, user, enemy, card))
	return _gear_cond_met(cond, user, null, card)



static func _is_block_card(card: CardData) -> bool:
	return card.damage <= 0 and _main_block_field(card) != ""



func _gear_cracked(merc: Merc) -> bool:
	var limit: int = merc.gear_stat("crack_after")
	return limit > 0 and int(gear_attacks.get(merc, 0)) >= limit



func _gear_after_card(card: CardData, user: Merc) -> void:
	if user == null:
		return


	if _is_block_card(card) and not user.is_dead() and user.gear_stat("block_card_armor") > 0 and _once_gear(user, "block_card_armor"):
		_mend_armor(user, user.gear_stat("block_card_armor"))

	var linked: int = user.gear_stat("combo_block")
	if linked > 0 and not user.is_dead() and last_card_user != null and last_card_user != user and _once_gear(user, "combo_block"):
		user.block += linked
		_gear_notice(user, L.t("battle.fx.block_plus", { "n": linked }), Effects.GUARD_COLOR)
	if card.damage > 0:
		gear_attacks[user] = int(gear_attacks.get(user, 0)) + 1
		if user.gear_stat("crack_after") > 0 and int(gear_attacks[user]) == user.gear_stat("crack_after"):
			_gear_notice(user, L.t("battle.fx.cracked"), Color(0.85, 0.75, 0.6))
			_log(L.t("battle.log.cracked", { "display_name": MercTypes.shown_name(user.display_name), "item_name": Equipment.item_name(user.gear_with("crack_after")) }))
		if user.gear_stat("heavy_first_cut") > 0 and card.cost >= 2 and user not in light_bow_used:
			light_bow_used.append(user)

	var share: int = user.gear_stat("four_neighbor_block")
	if share > 0 and _is_block_card(card) and not user.is_dead() and _once_gear(user, "four_neighbor_block"):
		var living:= _living_mercs()
		var at:= living.find(user)
		for side in [at - 1, at + 1]:
			if side >= 0 and side < living.size():
				living[side].block += share
				_gear_notice(living[side], L.t("battle.fx.block_plus", { "n": share }), Effects.GUARD_COLOR)



func _gear_taunt() -> void:
	for merc in _living_mercs():
		if merc.gear_stat("always_taunt") > 0:
			_start_taunt(merc)
			return



func _gear_battle_rent() -> void:
	for merc in _living_mercs():
		var rent: int = merc.gear_stat("battle_rent")
		if rent > 0:
			var paid:= Run.charge("gear_rent", rent)
			_log(L.t("battle.log.rent", { "item_name": Equipment.item_name(merc.gear_with("battle_rent")), "paid": paid }))



func _gear_after_hit(attacker: Combatant, target: Combatant, dealt: int, was_alive: bool) -> void:

	_gear_418_struck(attacker, target, dealt)

	if attacker is Enemy and target is Merc and not target.is_dead() and target.gear_stat("hit_strength") > 0:
		var cap: int = target.gear_stat("hit_strength_cap")
		if int(wrath_gained.get(target, 0)) < cap:
			wrath_gained[target] = int(wrath_gained.get(target, 0)) + target.gear_stat("hit_strength")
			target.add_status("strength", target.gear_stat("hit_strength"))
	if not (attacker is Merc) or not (target is Enemy):
		return
	var merc:= attacker as Merc
	var enemy:= target as Enemy

	var id:= merc.weapon

	var steal: int = Equipment.stat(id, "lifesteal_percent")

	if steal > 0 and dealt > 0 and not merc.is_dead() and merc.hp < merc.max_hp and _once_gear(merc, "lifesteal_percent"):
		var healed: int = mini((dealt * steal + 50) / 100, merc.max_hp - merc.hp)
		if healed > 0:
			merc.hp += healed
			_gear_notice(merc, "HP +%d" % healed, Color(0.55, 0.9, 0.55))
	if not (was_alive and enemy.is_dead()):
		return

	if CursedBlade.holds(merc):
		for blade_line in CursedBlade.on_kill(merc, enemy):
			_log(blade_line, "", true)
		if Effects.enabled and fx != null and merc_views.has(merc):
			_gear_notice(merc, L.t("blade.fx.drink"), CursedBlade.AURA_COLOR.lightened(0.4))

	if merc.gear_stat("kill_armor") > 0 and _once_gear(merc, "kill_armor"):
		_mend_armor(merc, merc.gear_stat("kill_armor"))
	if id == "":
		return
	gear_kills[merc] = int(gear_kills.get(merc, 0)) + 1
	var nth: int = gear_kills[merc]
	var item: Dictionary = Equipment.ITEMS[id]
	var spot:= enemy

	_gear_418_on_kill(merc, enemy)

	if item.has("kill_gold") and _once_gear(merc, "kill_gold"):
		var steps: Array = item["kill_gold"]
		var gain: int = steps[mini(nth, steps.size()) - 1]
		Run.earn("gear_lender", gain)
		_gear_notice(spot, L.t("battle.fx.gold_plus", { "n": gain }), Color(1.0, 0.85, 0.35))
		_log(L.t("battle.log.gold_gear", { "item_name": Equipment.item_name(id), "gain": gain }))

	if item.has("gamble_gold") and _once_gear(merc, "gamble_gold"):
		var odds: Array = item["gamble_gold"]
		if randi() % 2 == 0:
			Run.earn("gear_gamble", odds[0])
			_gear_notice(spot, L.t("battle.fx.gold_plus", { "n": odds[0] }), Color(1.0, 0.85, 0.35))
			_log(L.t("battle.log.gamble_win", { "item_name": Equipment.item_name(id), "odds": odds[0] }))
		else:
			var lost:= Run.charge("gear_gamble", odds[1])
			_gear_notice(spot, L.t("battle.fx.gold_minus", { "lost": lost }), Color(0.9, 0.45, 0.4))
			_log(L.t("battle.log.gamble_loss", { "item_name": Equipment.item_name(id), "lost": lost }))

	if int(item.get("kill_gold_chance", 0)) > 0 and randi() % 100 < int(item["kill_gold_chance"]) and _once_gear(merc, "kill_gold_chance"):
		var spade_steps: Array = item.get("kill_gold_steps", [10])
		spade_drops += 1
		var dug: int = spade_steps[mini(spade_drops, spade_steps.size()) - 1]
		Run.earn("gear_spade", dug)
		_gear_notice(spot, L.t("battle.fx.gold_plus", { "n": dug }), Color(1.0, 0.85, 0.35))
		_log(L.t("battle.log.purse_dug", { "item_name": Equipment.item_name(id), "display_name": enemy.display_name, "dug": dug }))

	if int(item.get("beast_drop", 0)) > 0 and (EnemyTypes.TYPES.get(enemy.type_id, {}).get("faction", "") == "beast" or enemy.type_id in Notables.DRAGONS):
		butchered.append(enemy)

	if int(item.get("appraise_percent", 0)) > 0:
		appraised_by_gear.append(enemy)

	if int(item.get("elite_fame", 0)) > 0 and enemy.is_elite() and _once_gear(merc, "elite_fame"):
		Run.gear_fame += int(item["elite_fame"])
		Deeds.note(Deeds.BIG_KILL, merc, enemy.display_name, { "bard": true, "crowns": enemy.crowns.duplicate() })
		_gear_notice(spot, L.t("battle.fx.renown_plus", { "int": int(item["elite_fame"]) }), Color(0.75, 0.85, 1.0))
		_log(L.t("battle.log.legend_kill", { "display_name": MercTypes.shown_name(merc.display_name), "display_name2": enemy.display_name, "int": int(item["elite_fame"]) }))



func _gear_on_ally_fall(dead: Merc) -> void:

	_barrow_on_ally_fall(dead)

	for holder in _living_mercs():
		var plate: int = Merc.fall_amount(holder.gear_stat("fallen_armor"), dead)
		if plate > 0 and holder != dead:
			holder.armor += plate
			holder.battle_armor_top = maxi(holder.battle_armor_top, holder.armor)
			_gear_notice(holder, L.t("battle.fx.armor_plus", { "n": plate }), Color(0.75, 0.82, 0.95))
			_log(L.t("battle.log.fall_armor", { "_fallen_label": _fallen_label(dead), "display_name": MercTypes.shown_name(holder.display_name), "plate": plate, "item_name": Equipment.item_name(holder.gear_with("fallen_armor")) }))
	for holder in _living_mercs():

		var gain: int = Merc.fall_amount(holder.gear_stat("fallen_strength"), dead)
		if gain > 0 and holder != dead:
			for ally in _living_mercs():
				ally.add_status("strength", gain)
			_gear_notice(holder, L.t("battle.fx.strength_all", { "gain": gain }), Color(1.0, 0.6, 0.45))
			_log(L.t("battle.log.fall_strength_gear", { "_fallen_label": _fallen_label(dead), "gain": gain, "display_name": MercTypes.shown_name(holder.display_name), "item_name": Equipment.item_name(holder.gear_with("fallen_strength")) }))
			return



func _gear_win_effects(survivors: Array) -> PackedStringArray:
	var lines: PackedStringArray = []
	var teacher:= Equipment.party_holder("win_young_merit", survivors)
	if teacher != null:
		var taught: Array = survivors.filter(func(merc): return merc.tier <= 2 and not merc.undead)
		for merc in taught:
			merc.merit += teacher.gear_stat("win_young_merit")
		if not taught.is_empty():
			lines.append(L.tn("battle.after.teacher", int(taught.size()), { "item_name": Equipment.item_name(teacher.gear_with("win_young_merit")), "size": taught.size(), "gear_stat": teacher.gear_stat("win_young_merit") }))
	var pilgrim:= Equipment.party_holder("win_heal_percent", survivors)
	if pilgrim != null:
		var healed:= 0
		for merc in survivors:
			if merc.undead:
				continue
			var amount: int = mini(maxi(merc.max_hp * pilgrim.gear_stat("win_heal_percent") / 100, 1), merc.max_hp - merc.hp)
			merc.hp += amount
			healed += amount
		if healed > 0:
			lines.append(L.t("battle.after.pilgrim", { "item_name": Equipment.item_name(pilgrim.gear_with("win_heal_percent")), "healed": healed }))
	return lines






func _stash_enemy_gear(enemy: Enemy, id: String) -> String:
	if not Equipment.ITEMS.has(id) or Equipment.ITEMS[id]["slot"] != Equipment.ARMOR or enemy.base_armor <= 0:
		Run.stash.append(id)
		return ""
	var top:= Equipment.stat(id, "armor")
	var lost_part: float = 1.0 - clampf(float(enemy.armor) / float(enemy.base_armor), 0.0, 1.0)
	var wear: int = mini(ceili(top * lost_part - 0.0001), top)
	Repair.stash_put(id, wear)
	if wear <= 0:
		return ""
	return L.t("item.loot.worn", { "now": top - wear, "max": top })


func _gear_loot(dropped: Array) -> PackedStringArray:
	var lines: PackedStringArray = []
	var given: Array = dropped.map(func(entry): return entry[0])
	for enemy in butchered:
		if enemy in given or enemy.fled:
			continue
		var material: String = enemy.drop if enemy.drop != "" and not Goods.is_good(enemy.drop) else Fittings.roll_material(enemy.type_id)
		if material == "" or Goods.is_good(material) or not Fittings.FITTINGS.has(material):
			material = Fittings.roll_drop("beast")
		if material == "" or not Fittings.FITTINGS.has(material):
			continue
		Run.fittings.append(material)
		Records.note_fitting(material)
		dropped.append([enemy, "fitting", material])
		lines.append(L.t("battle.after.cleaver", { "fitting_name": Fittings.fitting_name(material), "display_name": enemy.display_name }))
	for entry in dropped:
		var enemy: Enemy = entry[0]
		if enemy not in appraised_by_gear or randi() % 100 >= Equipment.party_stat("appraise_percent", party):
			continue
		var better:= _grade_up_drop(entry[1], entry[2])
		if better == "":
			continue
		match entry[1]:
			"gear":
				var at:= Run.stash.rfind(entry[2])
				if at >= 0:
					Run.stash[at] = better
					lines.append(L.t("battle.after.eye", { "name": Equipment.item_name(entry[2]), "name2": Equipment.item_name(better) }))
			"fitting":
				var at:= Run.fittings.rfind(entry[2])
				if at >= 0:
					Run.fittings[at] = better
					Records.note_fitting(better)
					lines.append(L.t("battle.after.eye", { "name": Fittings.fitting_name(entry[2]), "name2": Fittings.fitting_name(better) }))
			"good":
				var at:= Run.goods.rfind(entry[2])
				if at >= 0:
					Run.goods[at] = better
					Records.note_fitting(better)
					lines.append(L.t("battle.after.eye", { "name": Goods.good_name(entry[2]), "name2": Goods.good_name(better) }))
	return lines



static func _grade_up_drop(kind: String, id: String) -> String:
	if kind == "gear":
		return Equipment.grade_up(id)
	var order: Array = Grades.ORDER
	if kind == "fitting":
		var at:= order.find(Fittings.grade_of(id))
		if at < 0:
			return ""

		for up in range(at + 1, order.size()):
			var pool: Array = Fittings.FITTINGS.keys().filter(func(other): return Fittings.grade_of(other) == order[up] and Fittings.circulates(other))
			if not pool.is_empty():
				return pool.pick_random()
		return ""
	var good_at:= order.find(Goods.GOODS.get(id, {}).get("grade", ""))
	if good_at < 0:
		return ""
	for up in range(good_at + 1, order.size()):
		var goods_pool: Array = Goods.GOODS.keys().filter(func(other): return Goods.GOODS[other].get("grade", "") == order[up])
		if not goods_pool.is_empty():
			return goods_pool.pick_random()
	return ""



func _gear_notice(who: Combatant, text: String, color: Color) -> void:
	if not Effects.enabled or fx == null:
		return
	var view:= _view_of(who)
	if view == null or not is_instance_valid(view):
		return
	fx.float_text(view.body.get_global_rect().get_center() + Vector2(0, -70), text, color, 18)






func _armor_cap(merc: Merc) -> int:
	return int(full_armor.get(merc, 0)) + int(armor_missing.get(merc, 0)) + int(gear_armor_on.get(merc, 0))



func _mend_armor(merc: Merc, amount: int) -> void:
	if amount <= 0 or merc.is_dead():
		return
	var gain: int = mini(amount, _armor_cap(merc) - merc.armor)
	if gain > 0:
		_note_armor_gain(merc, gain)
		merc.armor += gain
		_gear_notice(merc, L.t("battle.fx.armor_plus", { "n": gain }), Color(0.75, 0.82, 0.95))





func _refresh_gear_armor() -> void:
	var living:= _living_mercs()
	for merc in mercs:
		var have: int = int(gear_armor_on.get(merc, 0))
		var want:= 0
		if not merc.is_dead() and merc.armor_item != "":
			if not living.is_empty() and living[0] == merc:
				want += merc.gear_stat("front_armor")
			if merc.hp * 2 <= merc.max_hp:
				want += merc.gear_stat("wounded_armor")

			if living.size() >= 4:
				want += merc.gear_stat("four_armor")
		if want == have:
			continue
		if want > have:
			merc.armor += want - have
		else:

			merc.armor = mini(merc.armor, int(full_armor.get(merc, 0)) + mini(int(armor_gained.get(merc, 0)), int(armor_missing.get(merc, 0))) + want)
		if want > 0:
			gear_armor_on[merc] = want
		else:
			gear_armor_on.erase(merc)




func _gear_turn_start() -> void:
	_refresh_gear_armor()
	var living:= _living_mercs()
	for i in living.size():
		var merc: Merc = living[i]
		if merc.gear().is_empty():
			continue
		if turn_number > 1:
			_mend_armor(merc, merc.gear_stat("turn_armor_regen"))
		if merc.gear_stat("gear_rear_dodge") > 0 and living.size() >= 2 and i == living.size() - 1:
			merc.add_status("dodge", merc.gear_stat("gear_rear_dodge"))

		if merc.gear_stat("rear_block") > 0 and living.size() >= 2 and i == living.size() - 1:
			merc.block += merc.gear_stat("rear_block")
		if merc.gear_stat("middle_block") > 0 and i > 0 and i < living.size() - 1:
			merc.block += merc.gear_stat("middle_block")



func _gear_shatter() -> void:
	_half_armor_blocks()
	for merc in _living_mercs():
		var id: String = merc.armor_item
		if id == "" or merc in shattered or int(full_armor.get(merc, 0)) <= 0 or merc.armor > 0:
			continue
		var item: Dictionary = Equipment.ITEMS[id]
		if not (item.has("shatter_block_all") or item.has("shatter_strength") or item.has("shatter_retreat") or item.has("shatter_weak_all")):
			continue
		shattered.append(merc)
		var said:= ""
		if item.has("shatter_block_all"):
			for ally in _living_mercs():
				ally.block += int(item["shatter_block_all"])
				_gear_notice(ally, L.t("battle.fx.block_plus", { "n": int(item["shatter_block_all"]) }), Effects.GUARD_COLOR)
			said = L.t("battle.shatter.block", { "int": int(item["shatter_block_all"]) })
		if item.has("shatter_strength"):
			merc.add_status("strength", int(item["shatter_strength"]))
			_gear_notice(merc, L.t("battle.fx.strength_plus", { "int": int(item["shatter_strength"]) }), Color(1.0, 0.6, 0.45))
			said = L.t("battle.shatter.strength", { "int": int(item["shatter_strength"]) })
		if item.has("shatter_retreat"):
			var line:= _living_mercs()
			var at: int = line.find(merc)
			if at >= 0 and at + 1 < line.size():
				_forget_swaps()
				_swap_two(merc, line[at + 1])
			merc.add_status("dodge", int(item["shatter_retreat"]))
			said = L.t("battle.shatter.retreat", { "int": int(item["shatter_retreat"]) })
		if item.has("shatter_weak_all"):
			for enemy in _living_enemies():
				enemy.add_status("weak", int(item["shatter_weak_all"]))
			if fx != null:
				fx.weaken(_views_of(_living_enemies()), 0.2)
			said = L.t("battle.shatter.weak", { "int": int(item["shatter_weak_all"]) })
		_log(L.t("battle.log.shattered", { "display_name": MercTypes.shown_name(merc.display_name), "item_name": Equipment.item_name(id), "said": said }), "", true)
		message_label.text = (L.t("battle.msg.shattered", { "text": message_label.text, "display_name": MercTypes.shown_name(merc.display_name), "item_name": Equipment.item_name(id), "said": said })).strip_edges()



func _log_strike(text: String) -> void:
	if text not in strike_log:
		strike_log.append(text)



func _strike_is_ranged(attacker: Combatant) -> bool:
	return wave_attack or (attacker is Enemy and attacker.reach >= Reach.RANGED)



func _guardian_of(target: Merc, living: Array) -> Merc:
	var at: int = living.find(target)
	if at < 0:
		return null
	for side in [at - 1, at + 1]:
		if side >= 0 and side < living.size() and living[side].gear_stat("guard_share") > 0:
			return living[side]
	return null









func _skill_slot(merc: Merc, slot: String = "") -> String:
	if slot != "":
		return slot
	var first:= ""
	for one in Equipment.SLOTS:
		if not Equipment.skill(merc.slot_item(one)).is_empty():
			if first == "":
				first = one
			if not skill_used(merc, one):
				return one
	return first if first != "" else Equipment.WEAPON



func skill_used(merc: Merc, slot: String = Equipment.WEAPON) -> bool:
	return merc in (used_armor_skills if slot == Equipment.ARMOR else used_skills)


func _mark_skill_used(merc: Merc, slot: String) -> void:
	if slot == Equipment.ARMOR:
		used_armor_skills.append(merc)
	else:
		used_skills.append(merc)




func can_use_skill(merc: Merc, slot: String = "") -> bool:
	slot = _skill_slot(merc, slot)
	var skill:= Equipment.skill(merc.slot_item(slot))
	if skill.is_empty() or battle_over or input_locked or merc.is_dead() or skill_used(merc, slot):
		return false

	if skill.get("auto", false):
		return false

	if merc.get_status(DAZE) > 0:
		return false
	return not skill.get("pull", false) or _living_enemies().size() >= 2



func _on_skill_pressed(view: CombatantView, slot: String = Equipment.WEAPON) -> void:
	var merc:= view.combatant as Merc
	if not can_use_skill(merc, slot):
		return
	selected_card = -1
	if Equipment.skill(merc.slot_item(slot)).get("target", "") == "any":

		var same:= selected_skill == merc and selected_skill_slot == slot
		selected_skill = null if same else merc
		selected_skill_slot = "" if same else slot
		message_label.text = ""
		_play_sound("hover")
		_refresh_ui()
	else:
		use_skill(merc, null, slot)




func use_skill(merc: Merc, target: Enemy = null, slot: String = "") -> void:
	slot = _skill_slot(merc, slot)
	if not can_use_skill(merc, slot):
		return
	_perform_skill(merc, target, slot)



func _perform_skill(merc: Merc, target: Enemy = null, slot: String = "") -> void:
	_keg_attack_start()
	slot = _skill_slot(merc, slot)
	acting_merc = merc
	var skill:= Equipment.skill(merc.slot_item(slot))
	var living:= _living_enemies()

	_forget_swaps()

	if skill.get("rush_front", false) and (target == null or not target.is_dead()) and not (skill.get("target", "") == "any" and target != null and enemy_hidden(target)):
		_charge_fx_note(merc, null, true)
		_rush_to_front(merc)
		_charge_fx_moved(merc)
	var targets: Array[Enemy] = []
	match skill.get("target", ""):
		"front":

			targets.append(provoked_target(living[0]))
		"all":
			targets = living
		"front2":

			for one in living.slice(0, 2):
				targets.append(one)
		"any":
			if target == null or target.is_dead():
				return

			if enemy_hidden(target):
				message_label.text = L.t("battle.msg.target_hidden", { "display_name": target.display_name })
				return
			targets.append(provoked_target(target))
	_mark_skill_used(merc, slot)
	selected_skill = null
	selected_skill_slot = ""

	if skill.has("damage"):
		gear_attacks[merc] = int(gear_attacks.get(merc, 0)) + 1
	var hit_sound:= ""

	var style: String = { "front": Effects.SLASH, "front2": Effects.SLASH, "any": Effects.SHOOT, "all": Effects.RAIN }.get(skill.get("target", ""), Effects.RALLY)
	var results: Array = []
	var debuffed: Array = []

	skill_card_now = _skill_card(merc, slot)
	for enemy in targets:
		if skill.has("damage"):

			var reach:= 1 if skill["target"] in ["front", "front2"] else Reach.RANGED

			for hit in skill.get("hits", 1):
				if enemy.is_dead():
					break
				var had_guard: bool = enemy.block + enemy.armor > 0
				skill_ignores_sturdy = skill.get("ignore_sturdy", false)

				var skill_damage: int = _skill_base(merc, skill, "damage") * (2 if skill.get("behind_double", false) and is_behind(merc) else 1)

				if int(skill.get("bare_plus", 0)) > 0 and enemy.block <= 0 and enemy.armor <= 0:
					skill_damage += int(skill["bare_plus"])

				skill_damage += _skill_extra(merc, skill, enemy)

				force_pierce = skill.get("pierce", false)
				var dealt:= _attack(merc, enemy, skill_damage, reach, false, null, skill_break_mult(skill), skill_break_mult(skill))
				force_pierce = false
				skill_ignores_sturdy = false
				results.append(_hit_result(enemy, dealt, had_guard))
				hit_sound = _stronger_hit_sound(hit_sound, _hit_sound(enemy, dealt, Effects.STYLE_SOUNDS[style]))

		if skill.has("damage"):
			_skill_execute(merc, skill, enemy, results)

		if skill.get("halve_guard", false) and not enemy.is_dead():
			enemy.armor -= enemy.armor / 2
			enemy.block -= enemy.block / 2
			_log(L.t("battle.log.halve_guard", { "display_name": MercTypes.shown_name(merc.display_name), "enemy": enemy.display_name }))
			debuffed.append(_view_of(enemy))
		for id in skill.get("enemy_statuses", {}):
			enemy.add_status(id, skill["enemy_statuses"][id])
		if skill.has("enemy_statuses") and not enemy.is_dead():
			debuffed.append(_view_of(enemy))

		if skill.get("flinch", false) and not enemy.is_dead():
			if enemy.is_leader and not enemy.winding():
				_log(L.t("battle.log.grab_fail", { "display_name": MercTypes.shown_name(merc.display_name), "display_name2": enemy.display_name }))
			elif not enemy.flinched:
				enemy.flinched = true
				_log(L.t("battle.log.grab", { "display_name": MercTypes.shown_name(merc.display_name), "display_name2": enemy.display_name, "display_name3": enemy.display_name }))
				if Effects.enabled and fx != null:
					fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 46), L.t("battle.fx.staggered"), Color(1.0, 0.85, 0.3), 28)
	if hit_sound != "":
		_play_hits(HitSounds.plan(merc, style, results, { "together": style == Effects.RAIN }))
	else:
		_play_sound("buff")
	if Effects.enabled:

		fx.banner(L.t(skill["name"]), Effects.RALLY_COLOR, 30, 0.27, 0.45)
		var skill_options:= { "tier": merc.tier, "technique": true, "together": style == Effects.RAIN }
		if L.text_in(L.SOURCE, skill["name"]).contains("火"):
			skill_options["color"] = Effects.FIRE_COLOR
		_attack_or_charge(style, merc, merc_views[merc], results, skill_options)
		charge_hit_lag = 0.0
		if skill.get("enemy_statuses", {}).has("poison"):
			fx.poison(debuffed, 0.2)
		elif not debuffed.is_empty():
			fx.weaken(debuffed, 0.2)
		if skill.has("block_self"):
			fx.guard([merc_views[merc]], Effects.GUARD_COLOR, true)
		if skill.has("block_all"):
			fx.guard(_views_of(_living_mercs()))
		if skill.has("allies_statuses") or skill.has("self_statuses"):
			fx.rally(_views_of(_living_mercs()) if skill.has("allies_statuses") else [merc_views[merc]])
	var skill_card:= skill_card_now
	if not merc.is_dead():

		if skill.get("block_self", 0) > 0:
			_give_block(skill_card, merc, _block_amount(merc, skill["block_self"], skill_card, null, merc, "block_self"))
		for id in skill.get("self_statuses", {}):
			merc.add_status(id, skill["self_statuses"][id])
	for ally in _living_mercs():

		if skill.get("block_all", 0) > 0:
			_give_block(skill_card, ally, _block_amount(merc, skill["block_all"], skill_card, null, ally, "block_all"))
		for id in skill.get("allies_statuses", {}):
			ally.add_status(id, skill["allies_statuses"][id])
	if skill.get("pull", false):
		_pull_second_enemy()

	if skill.has("fence") and not merc.is_dead():
		var hasty: int = roundi(skill["fence"] * (100 + _fence_hp_percent(merc)) / 100.0)

		for n in int(skill.get("fence_count", 1)):
			_stand_fence({ "hp": hasty, "max_hp": hasty, "thorns": 0, "rebuild": 0, "sturdy": merc.perk_stat("fence_sturdy"), "owner": merc, "name": L.t(skill["name"]) })
			_log(L.t("battle.log.fence_up", { "display_name": MercTypes.shown_name(merc.display_name), "hp": hasty }))

	if int(skill.get("siege_up", 0)) > 0 and not merc.is_dead():
		var low:= -1
		for i in engines.size():
			if int(engines[i]["stage"]) < SIEGE_MAX_STAGE and (low < 0 or int(engines[i]["stage"]) < int(engines[low]["stage"])):
				low = i
		if low >= 0:
			engines[low]["stage"] = mini(int(engines[low]["stage"]) + int(skill["siege_up"]), SIEGE_MAX_STAGE)
			_log(L.t("battle.log.siege_up_skill", { "display_name": MercTypes.shown_name(merc.display_name), "stage": engines[low]["stage"] }))

	_armor_skill_effects(merc, skill)

	_masterwork_skill_effects(merc, skill)

	_skill_462_effects(merc, skill)
	skill_card_now = null
	message_label.text = L.t("battle.msg.used", { "display_name": MercTypes.shown_name(merc.display_name), "t": L.t(skill["name"]) })
	_resolve_deaths()
	_refresh_ui()



func skill_break_mult(skill: Dictionary) -> float:
	return 2.0 if skill.get("break_double", false) else 1.0



func _gear_370_after_hit(attacker: Combatant, target: Combatant, armor_before_hit: int) -> void:
	if attacker is Merc and target is Enemy and attacker.weapon_stat("break_draw") > 0 and armor_before_hit > 0 and target.armor <= 0 \
		and not attacker.is_dead() and _once_gear(attacker, "break_draw"):
		_draw_cards(attacker.weapon_stat("break_draw"))
		_log(L.t("battle.log.break_draw", { "display_name": MercTypes.shown_name(attacker.display_name), "item_name": Equipment.item_name(attacker.weapon) }))
	if target is Merc and attacker is Enemy and target.weapon_stat("front_knock") > 0 and not attacker.is_dead() and not target.is_dead() \
		and not _living_mercs().is_empty() and _living_mercs()[0] == target and _once_gear(target, "front_knock"):
		attacker.add_status("knock", target.weapon_stat("front_knock"))
		_log(L.t("battle.log.front_knock", { "display_name": MercTypes.shown_name(target.display_name), "enemy": attacker.display_name, "item_name": Equipment.item_name(target.weapon) }))



func _skill_card(merc: Merc, slot: String = "") -> CardData:
	var skill:= Equipment.skill(merc.slot_item(_skill_slot(merc, slot)))
	var card:= CardData.new()
	card.card_name = L.t(skill.get("name", "")) if skill.has("name") else L.t("battle.word.technique")
	card.cost = 0
	card.block_self = int(skill.get("block_self", 0))
	card.block_all = int(skill.get("block_all", 0))
	return card



func skill_breakdown_text(merc: Merc, slot: String = "") -> String:
	slot = _skill_slot(merc, slot)
	var skill:= Equipment.skill(merc.slot_item(slot))
	if skill.is_empty() or merc.is_dead():
		return ""
	var card:= _skill_card(merc, slot)
	var blocks: Array = []
	for field in ["block_self", "block_all"]:
		if skill.get(field, 0) > 0:
			var steps:= []
			var total:= _block_amount(merc, skill[field], card, steps, merc, field)
			blocks.append([steps, total, L.t("battle.detail.block")])
	var lines: PackedStringArray = []
	if skill.has("damage"):


		var steps:= []
		skill_card_now = card
		skill_ignores_sturdy = skill.get("ignore_sturdy", false)
		var front: Enemy = provoked_target(_living_enemies()[0]) if skill.get("target", "") == "front" and not _living_enemies().is_empty() else null
		var raw: int = int(skill["damage"])
		var scaled: int = _skill_base(merc, skill, "damage")
		var behind: bool = skill.get("behind_double", false) and is_behind(merc)
		var total:= _attack_damage(merc, front, scaled * (2 if behind else 1), -1, 0, null, steps)
		skill_ignores_sturdy = false
		skill_card_now = null
		if not steps.is_empty():
			steps[0]["value"] = raw
			var extra:= []
			if scaled != raw:
				extra.append({ "label": L.t("battle.fc.star", { "tier": merc.tier }), "value": scaled - raw, "active": true, "note": "", "icon": "" })
			if behind:
				extra.append({ "label": L.t("battle.fc.behind"), "value": scaled, "active": true, "note": "", "icon": "" })
			for i in extra.size():
				steps.insert(1 + i, extra[i])
		var hits: int = int(skill.get("hits", 1))
		var head: String = L.t("battle.fc.skill_attack", { "n": total }) if hits <= 1 else L.t("battle.fc.skill_attack_hits", { "n": total, "hits": hits })
		var bits: PackedStringArray = []
		for step in steps:
			if step["active"]:
				bits.append("%s %s" % [step["label"], step_value_text(step)])
		if bits.size() > 1:
			head += L.t("battle.fc.paren", { "text": L.t("battle.sep.comma").join(bits) })
		lines.append(head)

		var fc:= skill_forecast(merc, slot)
		if skill.get("target", "") == "any":

			if Settings.guide_long("battle.fc.any_note", self):
				lines.append(L.t("battle.fc.any_note"))
		else:
			for enemy in fc["foes"]:
				var result: Dictionary = fc["foes"][enemy]
				lines.append(L.t("battle.fc.whom", { "name": enemy.display_name, "line": forecast_line(result["block"], result["armor"], result["hp"], result["kills"]) }))

	for part in blocks:
		if part[0].size() <= 1:
			continue
		var bits: PackedStringArray = []
		for step in part[0]:
			if step["active"]:
				bits.append("%s %s" % [step["label"], step_value_text(step)])
		lines.append(L.t("battle.detail.sum", { "part": part[2], "join": L.t("battle.sep.comma").join(bits), "part3": part[1] }))
	return "\n".join(lines)





const RALLY_LINES:= ["battle.rally_lines.0", "battle.rally_lines.1", "battle.rally_lines.2", "battle.rally_lines.3", "battle.rally_lines.4"]

static var last_rally_line:= ""



func _auto_skills_at_start() -> void:
	for merc in _living_mercs():
		for slot in Equipment.SLOTS:
			var id:= merc.slot_item(slot)
			if not Equipment.auto_skill(id) or skill_used(merc, slot):
				continue
			var skill:= Equipment.skill(id)
			_perform_skill(merc, null, slot)
			_log(L.t("battle.log.raised_item", { "display_name": MercTypes.shown_name(merc.display_name), "item_name": Equipment.item_name(id), "skill_text": Equipment.skill_text(id) }))
			var choices: Array = RALLY_LINES.filter(func(line): return line != last_rally_line)
			last_rally_line = choices.pick_random()
			Notables.say(self, merc.image, merc.called(), L.t(last_rally_line))
			message_label.text = L.t("battle.msg.skill_named", { "display_name": MercTypes.shown_name(merc.display_name), "t": L.t(skill["name"]) })









var decoy: Merc = null

var reflect_mercs: Array[Merc] = []

var half_blocked: Array[Merc] = []



func _armor_skill_effects(merc: Merc, skill: Dictionary) -> void:
	if merc.is_dead():
		return
	var living:= _living_mercs()
	var at:= living.find(merc)
	if skill.has("neighbor_statuses"):
		for side in [at - 1, at + 1]:
			if side >= 0 and side < living.size():
				for id in skill["neighbor_statuses"]:
					living[side].add_status(id, skill["neighbor_statuses"][id])
	if skill.get("cleanse_all", false):
		for ally in living:
			for id in Fittings.BAD_STATUSES + [DAZE]:
				ally.statuses.erase(id)
		_log(L.t("battle.log.prayer", { "display_name": MercTypes.shown_name(merc.display_name) }))
	if skill.get("decoy", false):
		decoy = merc
		_log(L.t("battle.log.stand_in", { "display_name": MercTypes.shown_name(merc.display_name), "display_name2": MercTypes.shown_name(merc.display_name) }))
	if skill.has("desperate"):
		var gain: int = int(skill["desperate"][0]) if merc.hp * 2 <= merc.max_hp else int(skill["desperate"][1])
		merc.add_status("strength", gain)
		_log(L.t("battle.log.desperate", { "display_name": MercTypes.shown_name(merc.display_name), "gain": gain }))
	if skill.get("reflect", false) and merc not in reflect_mercs:
		reflect_mercs.append(merc)
		_log(L.t("battle.log.thorn_stance", { "display_name": MercTypes.shown_name(merc.display_name) }))
	if skill.has("draw"):
		_draw_cards(int(skill["draw"]))



func _half_armor_blocks() -> void:
	for merc in _living_mercs():
		var amount:= merc.gear_stat("half_armor_block")
		var top: int = int(full_armor.get(merc, 0))
		if amount <= 0 or merc in half_blocked or top <= 0 or merc.armor * 2 >= top:
			continue
		half_blocked.append(merc)
		merc.block += amount
		_gear_notice(merc, L.t("battle.fx.block_plus", { "n": amount }), Effects.GUARD_COLOR)
		_log(L.t("battle.log.half_armor", { "display_name": MercTypes.shown_name(merc.display_name), "amount": amount, "item_name": Equipment.item_name(merc.gear_with("half_armor_block")) }))



func _pull_second_enemy() -> void:
	var living:= _living_enemies()
	if living.size() >= 2:
		_move_enemy(living[1], true)








static var once_enabled:= true



func _once(key: String) -> bool:
	if not once_enabled:
		return true
	if turn_once.has(key):
		return false
	turn_once[key] = true
	return true



func once_spent(key: String) -> bool:
	return turn_once.has(key)



func _once_gear(merc: Combatant, stat: String) -> bool:
	return _once(_gear_key(merc, stat))


func _gear_key(merc: Combatant, stat: String) -> String:
	return "gear:%d:%s" % [merc.get_instance_id(), stat]



func _once_supply(stat: String) -> bool:
	return _once("supply:%s" % Supplies.holder(stat))



func _once_perk(merc: Combatant, stat: String) -> bool:
	return _once("perk:%d:%s" % [merc.get_instance_id(), stat])



func _once_trait(merc: Combatant, stat: String) -> bool:
	return _once("trait:%d:%s" % [merc.get_instance_id(), stat])



func _once_notable(merc: Combatant, stat: String) -> bool:
	return _once("notable:%d:%s" % [merc.get_instance_id(), stat])



func _once_fit(card: CardData, stat: String) -> bool:
	return _once("fit:%d:%s" % [card.get_instance_id(), stat])



func spent_supplies() -> Array:
	var ids:= []
	for key in turn_once:
		if String(key).begins_with("supply:"):
			ids.append(String(key).get_slice(":", 1))
	return ids



func spent_marks(merc: Combatant) -> Array:
	var found:= []
	var id_text:= ":%d:" % merc.get_instance_id()
	for key in turn_once:
		var text:= String(key)
		if (text.begins_with("perk:") or text.begins_with("trait:")) and text.contains(id_text):
			found.append("%s:%s" % [text.get_slice(":", 0), text.get_slice(":", 2)])
	return found









var barrow_used: Array = []



func _spare_notice(attacker: Combatant, target: Combatant, card: CardData) -> void:
	var source:= Surrender.spare_source(attacker, card)
	_log(L.t("battle.log.spared", { "display_name": MercTypes.shown_name(attacker.display_name), "v2": L.t("battle.word.card_quoted", { "shown_name": card.shown_name() }) if card != null else L.t("battle.word.attack"), "display_name3": target.display_name, "source": source }))
	if Effects.enabled and fx != null and enemies.has(target):
		fx.float_text(_view_of(target).body.get_global_rect().get_center() - Vector2(40, 125), L.t("battle.fx.spared"), Surrender.COLOR, 22)



var spare_by: Array = []

var spare_hits:= {}



func _spare_push(merc: Combatant, card: CardData) -> void:
	spare_by.append([merc, card])
	Surrender.spare_check = _spare_hold



func _spare_pop() -> void:
	if not spare_by.is_empty():
		spare_by.pop_back()
	if not spare_by.is_empty():
		return
	Surrender.spare_check = Callable()
	for enemy in spare_hits.keys():
		if is_instance_valid(enemy) and enemy.held_one:
			enemy.held_one = false
			_spare_notice(spare_hits[enemy][0], enemy, spare_hits[enemy][1])
	spare_hits.clear()



func _spare_hold(target: Combatant) -> bool:
	if not (target is Enemy) or not enemies.has(target):
		return false
	var living:= _living_enemies()
	for entry in spare_by:
		if entry[0] != null and is_instance_valid(entry[0]) and Surrender.spares(entry[0], entry[1], target, living):
			spare_hits[target] = entry
			return true
	return false



func _spare_card_now() -> CardData:
	return spare_by.back()[1] if not spare_by.is_empty() else null



func _barrow_on_ally_fall(dead: Merc) -> void:
	for holder in _living_mercs():

		var guard: int = Merc.fall_amount(holder.gear_stat("fallen_block_all"), dead)
		if guard <= 0 or holder == dead or holder in barrow_used:
			continue
		barrow_used.append(holder)
		for ally in _living_mercs():
			ally.block += guard
			_gear_notice(ally, L.t("battle.fx.block_plus", { "n": guard }), Effects.GUARD_COLOR)
		_log(L.t("battle.log.barrow_shield", { "_fallen_label": _fallen_label(dead), "display_name": MercTypes.shown_name(holder.display_name), "guard": guard, "item_name": Equipment.item_name(holder.gear_with("fallen_block_all")) }))
		return



func _barrow_last_stand() -> void:
	for merc in mercs:
		if merc.is_dead() and merc not in fallen and merc not in barrow_used and merc.gear_stat("last_stand") > 0:
			barrow_used.append(merc)
			merc.hp = 1
			var text:= L.t("battle.log.last_stand", { "display_name": MercTypes.shown_name(merc.display_name), "item_name": Equipment.item_name(merc.gear_with("last_stand")) })
			_log(text, "", true)
			if message_label != null:
				message_label.text = (L.t("battle.msg.burial_garb", { "text": message_label.text, "display_name": MercTypes.shown_name(merc.display_name) })).strip_edges()
			if Effects.enabled and fx != null and merc_views.has(merc):
				fx.float_text(_view_of(merc).body.get_global_rect().get_center() - Vector2(0, 78), L.t("battle.fx.burial_garb"), BossTricks.NOTICE_COLOR, 24)





var snipe_dealt:= {}

var wrath_pending: Array = []

var horde_counted: Array = []

var cap_reached:= false



func _give_cap(enemy: Enemy) -> void:
	if not BossTricks.enabled or not BossTricks.cap_enabled:
		return
	enemy.capped = true
	enemy.turn_cap = BossTricks.cap_of(enemy)



func _setup_boss_214() -> void:
	if not BossTricks.enabled or not (contract.has("boss") and contract.get("encounter", []) == encounter):
		return
	for enemy in enemies:
		if enemy.is_leader or enemy.faction == "serpent":
			_give_cap(enemy)
		if not enemy.is_leader or not BossTricks.counters_enabled:
			continue
		var counter: Array = BossTricks.counter_for(enemy.type_id, contract)
		if counter.is_empty():
			continue
		enemy.counter = counter[0]
		enemy.counter_light = counter[1]



func _boss_214_turn() -> void:
	for enemy in enemies:
		if enemy.capped:
			enemy.turn_cap = BossTricks.cap_of(enemy)
			enemy.cap_noticed = false
			enemy.cap_held = 0
		if enemy.counter == "snipe":
			var best: Merc = null
			for merc in snipe_dealt:
				if merc is Merc and not merc.is_dead() and merc in mercs and snipe_dealt[merc] > 0 \
		and (best == null or snipe_dealt[merc] > snipe_dealt[best]):
					best = merc
			enemy.counter_mark = best
			if best != null and not enemy.is_dead():
				_log(L.t("battle.log.snipe", { "display_name": enemy.display_name, "display_name2": MercTypes.shown_name(best.display_name) }))
	snipe_dealt = {}



func _snipe_target(enemy: Enemy) -> Merc:
	if enemy.counter != "snipe" or enemy.counter_mark == null or enemy.counter_mark.is_dead() or enemy.counter_mark not in mercs:
		return null
	return enemy.counter_mark




func _snipe_action(enemy: Enemy, action: Dictionary) -> Dictionary:
	var aimed: Dictionary
	if action.has("damage"):
		aimed = action.duplicate(true)
	elif action.has("damage_all"):
		var best: Dictionary = {}
		for step: Dictionary in enemy.pattern:
			if step.has("damage") and (best.is_empty() or int(step["damage"]) * int(step.get("hits", 1)) > int(best["damage"]) * int(best.get("hits", 1))):
				best = step
		if best.is_empty():
			return action
		aimed = best.duplicate(true)
		aimed["label"] = BossTricks.counter_name("snipe")
	else:
		return action
	for key in ["target_back", "target_tough", "target_front", "sweep", "front_n", "back_n", "scatter"]:
		aimed.erase(key)
	aimed["snipe"] = true
	if not enemy.counter_light:
		aimed["daze"] = true
	return aimed



func _counter_action(enemy: Enemy, action: Dictionary) -> Dictionary:
	if enemy.counter == "snipe" and _snipe_target(enemy) != null:
		action = _snipe_action(enemy, action)
	if enemy.counter in ["shake", "break_line"] and BossTricks.counter_turn(enemy.counter, enemy.counter_light, turn_number):
		action = action.duplicate()
		action[enemy.counter] = true
	return action



func _break_line_coming() -> bool:
	return enemies.any(func(enemy): return enemy.counter == "break_line" and not enemy.is_dead() and not enemy.fled \
		and BossTricks.counter_turn("break_line", enemy.counter_light, turn_number))



func _break_line_now() -> void:
	for enemy in enemies:
		if enemy.counter != "break_line" or enemy.is_dead() or enemy.fled or not BossTricks.counter_turn("break_line", enemy.counter_light, turn_number):
			continue
		var stripped:= 0
		for merc in _living_mercs():
			stripped += merc.block + merc.armor
			merc.block = 0
			merc.armor = 0
		_trick_notice(enemy, L.t("battle.trick.broke_line"), L.t("battle.trick.broke_line_log", { "display_name": enemy.display_name, "stripped": stripped }))
		_play_sound("fx_sweep")



func _shake_off(enemy: Enemy) -> void:
	if enemy.counter != "shake" or enemy.is_dead() or not BossTricks.counter_turn("shake", enemy.counter_light, turn_number):
		return
	var gone: PackedStringArray = []
	for id in BossTricks.SHAKE_STATUSES:
		if enemy.get_status(id) > 0:
			gone.append(Status.display_name(id))
			enemy.statuses.erase(id)
	if gone.is_empty():
		_log(L.t("battle.log.shook_nothing", { "display_name": enemy.display_name }))
		return
	_trick_notice(enemy, L.t("battle.trick.shook"), L.t("battle.trick.shook_log", { "display_name": enemy.display_name, "join": L.t("battle.sep.dot").join(gone) }))
	_refresh_ui()



func _counter_after_hit(attacker: Combatant, target: Enemy, dealt: int) -> void:
	if target.counter == "snipe" and attacker is Merc and not enemy_phase and dealt > 0:
		snipe_dealt[attacker] = snipe_dealt.get(attacker, 0) + dealt
	if target.counter == "wrath" and attacker is Merc and dealt >= BossTricks.wrath_at(target) and target.counter_used_turn != turn_number \
		and not target.is_dead() and target not in wrath_pending:
		target.counter_used_turn = turn_number
		wrath_pending.append(target)



func _wrath_breath(enemy: Enemy) -> void:
	var amount:= BossTricks.wrath_damage(enemy)

	if enemy.type_id == Quests.GOTTFRIED:
		_trick_notice(enemy, L.t("battle.trick.riposte"), L.t("battle.trick.riposte_log", { "display_name": enemy.display_name, "amount": amount }))
	else:
		_trick_notice(enemy, L.t("battle.trick.raw_nerve"), L.t("battle.trick.raw_nerve_log", { "display_name": enemy.display_name, "amount": amount }))
	var wave_results: Array = []
	for merc in _living_mercs():
		if _dodge(merc):
			continue
		var had_guard:= merc.block + merc.armor > 0
		wave_attack = true
		_shoulder_on(enemy, merc)
		var dealt:= merc.take_damage(_attack_damage(enemy, merc, amount))
		_shoulder_off(merc)
		wave_attack = false
		Tally.note_attack(enemy, merc, null, dealt, last_sturdy_cut)
		wave_results.append(_hit_result(merc, dealt, had_guard))
		_pain_to_strength(merc, dealt)
	_play_sound("fx_sweep", 0.8)
	if Effects.enabled and fx != null and enemies.find(enemy) >= 0:
		fx.wave(_view_of(enemy), _views_of(_living_mercs()), Effects.FIRE_COLOR)
		fx.attack(Effects.SWEEP, _view_of(enemy), wave_results, { "together": true, "color": Effects.FIRE_COLOR })



func _boss_214_checks() -> void:
	for enemy in enemies:
		if enemy.capped and enemy.cap_held > 0:
			enemy.cap_held = 0
			cap_reached = true
			if not enemy.cap_noticed and not enemy.is_dead():
				enemy.cap_noticed = true
				_trick_notice(enemy, L.t("battle.trick.endured"), L.t("battle.trick.endured_log", { "display_name": enemy.display_name, "CAP_PERCENT": BossTricks.CAP_PERCENT, "cap_of": BossTricks.cap_of(enemy) }))
	for enemy in wrath_pending.duplicate():
		wrath_pending.erase(enemy)
		if not enemy.is_dead() and not battle_over:
			_wrath_breath(enemy)
	for leader in enemies:
		if leader.counter != "horde" or leader.is_dead():
			continue
		for minion in enemies:
			if minion != leader and minion.is_dead() and not minion.fled and not minion.surrendered and minion not in horde_counted:
				horde_counted.append(minion)
				leader.horde_pending += 1



func _horde_refill() -> void:
	for leader in enemies.duplicate():
		if leader.counter != "horde" or leader.is_dead() or leader.horde_pending <= 0 or battle_over:
			continue
		var limit: int = BossTricks.pick_number(leader.counter_light, BossTricks.HORDE_LIMIT)
		if _enemy_slots_used() >= limit:
			continue
		var kinds: Array = []
		for i in encounter.size():
			if encounter[i] != leader.type_id and encounter[i] not in kinds:
				kinds.append(encounter[i])
		if kinds.is_empty():
			continue
		var called:= _summon(kinds.pick_random())
		if called == null:
			continue
		leader.horde_pending -= 1
		_trick_notice(leader, L.t("battle.trick.refill"), L.t("battle.trick.refill_log", { "display_name": leader.display_name, "display_name2": called.display_name }))
		_refresh_ui()





func _note_armor_gain(merc: Combatant, amount: int) -> void:
	if merc is Merc and amount > 0:
		armor_gained[merc] = int(armor_gained.get(merc, 0)) + amount





func _carry_armor_out() -> void:
	if not Merc.carry_armor_enabled:
		return
	for merc in mercs:
		if not armor_base.has(merc):
			continue
		var top: int = merc.max_armor()
		var kept: int = clampi(mini(merc.armor, int(armor_base[merc]) + int(armor_gained.get(merc, 0))), 0, top)

		merc.set_lost(top - kept)











func _flush_spring() -> void:
	for enemy in spring_due.keys():
		if enemy != null and is_instance_valid(enemy) and not enemy.is_dead():
			enemy.add_status("vulnerable", int(spring_due[enemy]))
	spring_due = {}

	for enemy in awe_due.keys():
		if enemy != null and is_instance_valid(enemy) and not enemy.is_dead():
			enemy.add_status("weak", int(awe_due[enemy]))
			_log(L.t("battle.log.golden_mask", { "display_name": enemy.display_name, "int": int(awe_due[enemy]) }))
	awe_due = {}

	_remake2_flush_counter()






const KEEPSAKE_PASSES:= false
func _pass_keepsakes(fallen_merc: Merc, others: Array) -> String:
	if not KEEPSAKE_PASSES:
		return ""
	var heirs: Array = others.filter(func(one): return one != fallen_merc and not one.is_dead() and not one.undead)
	var notes: PackedStringArray = []
	for path in fallen_merc.cards.keys():
		var ids:= [fallen_merc.fitting_on(path), fallen_merc.second_fitting_on(path)]
		if "keepsake_cord" not in ids:
			continue
		if heirs.is_empty():
			continue
		var heir: Merc = heirs[0]
		for one in heirs:
			if one.battles_survived < heir.battles_survived or (one.battles_survived == heir.battles_survived and heirs.find(one) > heirs.find(heir)):
				heir = one
		heir.keepsakes.append({ "path": path, "from": fallen_merc.called() })
		heir.refresh_cards()
		var card_name: String = (load(path) as CardData).shown_name()
		_log(L.t("battle.log.keepsake", { "display_name": MercTypes.shown_name(fallen_merc.display_name), "card_name": card_name, "display_name3": MercTypes.shown_name(heir.display_name) }))
		notes.append(L.t("battle.after.keepsake", { "card_name": card_name, "display_name": MercTypes.shown_name(heir.display_name) }))
	return L.t("battle.sep.comma").join(notes)








func _setup_quest_enemies() -> void:
	var same: bool = contract.get("encounter", []) == encounter
	var bounty: Dictionary = contract.get("bounty", {})
	if same and bounty.get("capture", false) and bounty.get("state", "") == "open" and int(bounty.get("index", -1)) < enemies.size():
		enemies[int(bounty["index"])].quest_id = int(bounty.get("quest", -1))
	if same and contract.has("rescue"):
		for enemy in enemies:
			if enemy.type_id == Quests.HOSTAGE_TYPE:
				enemy.hostage = true
				enemy.no_surrender = true
				enemy.max_hp = int(contract["rescue"].get("hp", Quests.HOSTAGE_HP[0]))
				enemy.hp = enemy.max_hp
	if same and contract.has("witness"):
		var at: int = int(contract["witness"].get("index", -1))
		if at >= 0 and at < enemies.size():
			enemies[at].witness = true
			enemies[at].no_surrender = true
			enemies[at].display_name = str(contract["witness"].get("name", L.t("battle.word.witness")))
	if contract.has("town_guard"):
		for enemy in enemies:
			enemy.no_surrender = true
		var captain: Dictionary = contract.get("elite", {})
		if same and not captain.is_empty() and int(captain["index"]) < enemies.size():
			var leader: Enemy = enemies[int(captain["index"])]
			leader.display_name = L.t("battle.word.guard_captain", { "prefix": Crowns.prefix(leader.crowns) })
	if contract.has("town_duel") and not enemies.is_empty():
		Quests.setup_duel_foe(enemies[0], contract["town_duel"])

	_setup_relic_fights()
	if Quests.pursuer_joins(contract) and _living_enemies().size() < SUMMON_LIMIT and not enemies.is_empty():
		var pursuer:= Enemy.new(EnemyTypes.TYPES[Quests.PURSUER_TYPE], Quests.PURSUER_TYPE)
		var tier: int = WorldMap.tier_at(Run.act, maxi(int(Run.map_pos[0]), 0)) if not Run.map.is_empty() else 3
		Quests.scale_pursuer(pursuer, tier)
		var crowns:= Crowns.roll(Quests.PURSUER_TYPE, 1)
		pursuer.make_elite(crowns)
		Records.note_crowns(crowns)
		pursuer.no_surrender = true
		enemies.append(pursuer)
		Records.note_met([Quests.PURSUER_TYPE])

	var thief_type:= DragonEgg.roll_thief(contract)
	if thief_type != "" and _living_enemies().size() < SUMMON_LIMIT:
		var thief:= Enemy.new(EnemyTypes.TYPES[thief_type], thief_type)
		thief.no_surrender = true
		enemies.append(thief)
		Records.note_met([thief_type])





func _egg_thief_turn(enemy: Enemy) -> void:
	if not DragonEgg.carrying():
		enemy.fled = true
		enemy.hp = 0
		enemy_skip_notes[enemy] = L.t("battle.skip.fled")
		return
	if turn_number <= 1:
		_move_enemy(enemy, false, false)
	var lost:= _egg_hit(DragonEgg.THIEF_HIT)
	var said:= String(DragonEgg.set_egg_hp(egg_unit.hp)) if egg_unit != null else DragonEgg.hurt_egg(lost)
	message_label.text = L.t("egg.msg.hit", { "name": enemy.display_name, "n": lost })
	enemy_skip_notes[enemy] = L.t("egg.skip.hit", { "n": DragonEgg.THIEF_HIT })
	_log(message_label.text, "", true)
	if said == "":
		return

	enemy.fled = true
	enemy.hp = 0
	message_label.text += " " + said
	_log(said, "", true)
	_play_sound("draw")
	if Effects.enabled and fx != null:
		fx.banner(said, DragonEgg.EGG_COLOR, 28, 0.2, 1.2)



func _egg_hit(amount: int) -> int:
	if egg_unit == null:
		return mini(amount, DragonEgg.egg_hp())
	if egg_unit.is_dead():
		return 0
	var before:= egg_unit.hp
	egg_unit.take_damage(amount)
	if egg_view != null and is_instance_valid(egg_view):
		egg_view.refresh([], false, false)
	return before - egg_unit.hp



func _sync_egg_hp() -> void:
	if egg_unit == null or not DragonEgg.carrying():
		return
	if egg_unit.hp > 0:
		Run.egg["hp"] = clampi(egg_unit.hp, 1, DragonEgg.EGG_HP)



func _egg_forecast() -> String:
	if egg_unit == null or egg_unit.is_dead():
		return ""
	var thieves:= _living_enemies().filter(func(enemy): return DragonEgg.is_thief(enemy) and not _will_flee(enemy)).size()
	if thieves <= 0:
		return ""
	var total: int = DragonEgg.THIEF_HIT * thieves
	var blocked: int = mini(egg_unit.block, total)
	var text:= "被ダメ %d" % (total - blocked)
	if blocked > 0:
		text += " 盾-%d" % blocked
	if total - blocked >= egg_unit.hp:
		text += " 戦死"
	return text



func egg_takes(card: CardData) -> bool:
	return egg_unit != null and not egg_unit.is_dead() and card != null and card.block > 0 and card.needs_ally_target() \
		and not card.swap_ally and not card.neighbor_only and not card.step_either and not card.cut_in_front



func _egg_final_setup() -> void:
	if DragonEgg.mother_angry():
		for enemy in enemies:
			if enemy.is_leader:
				enemy.add_status("strength", DragonEgg.ANGRY_STRENGTH)
				_log(L.t("egg.log.angry", { "name": enemy.display_name }), "", true)
	if DragonEgg.persuading():
		_log(L.t("egg.log.persuade"), "", true)



func _egg_persuade_check() -> void:
	if battle_over or contract.get("boss", "") != "final" or not DragonEgg.persuading() or Run.egg.get("persuaded", false):
		return
	for enemy in enemies:
		if enemy.is_leader and not enemy.is_dead() and enemy.hp * 100 <= enemy.max_hp * DragonEgg.PERSUADE_PERCENT:
			Run.egg["persuaded"] = true
			for foe in _living_enemies():
				foe.fled = true
				foe.hp = 0
			enemy.fled = true
			enemy.hp = 0
			message_label.text = L.t("egg.msg.persuaded")
			_log(message_label.text, "", true)
			return



func _dragon_blood_468() -> void:
	for merc in _living_mercs():
		if DragonEgg.dragon_kind(merc) == "fire":
			for enemy in _living_enemies():
				enemy.add_status("vulnerable", DragonEgg.BLOOD_VULNERABLE)
			_log(L.t("egg.log.blood", { "name": MercTypes.shown_name(merc.display_name), "n": DragonEgg.BLOOD_VULNERABLE }), "", true)
			return



func _dragon_trick_468(card: CardData, user: Merc, _target: Combatant, when: String) -> void:
	match card.dragon_trick:
		"spread":

			if when == "play":
				for enemy in _living_enemies():
					if enemy.get_status("poison") > 0:
						enemy.add_status("poison", DragonEgg.SPREAD_EXTRA)
		"stand":

			if when == "play":
				user.temp_thorns = maxi(user.temp_thorns, DragonEgg.STAND_THORNS)
		"scales":

			if when == "play":
				user.armor += DragonEgg.SCALES_ARMOR
				full_armor[user] = int(full_armor.get(user, 0)) + DragonEgg.SCALES_ARMOR
				user.battle_armor_top += DragonEgg.SCALES_ARMOR
				user.battle_sturdy += DragonEgg.SCALES_STURDY
		"crush":

			if when == "kill" and DragonEgg.is_dragon(user) and DragonEgg.active():
				Run.egg["food"] = DragonEgg.food() + 1



func _quest_info(won: bool) -> Dictionary:
	var client: Merc = null
	for merc in mercs:
		if merc.escort:
			client = merc
	return { "won": won, "escaped": escaped, "defeated": defeated, "client": client, "escort_id": escort_entry_id,
		"hostage_alive": enemies.any(func(enemy): return enemy.hostage and not enemy.is_dead()),
		"witness_dead": enemies.any(func(enemy): return enemy.witness and enemy.is_dead() and not enemy.fled) }



func _whisper_at_start() -> void:

	if enemies.any(func(enemy): return enemy.type_id == Quests.PURSUER_TYPE):
		message_label.text = L.t("battle.msg.assassin")
		_log(message_label.text, "", true)
	if Supplies.stat("start_daze") <= 0:
		return
	var pool: Array = _crew().filter(func(merc): return _can_daze(merc))
	if pool.is_empty():
		return
	var target: Merc = pool.pick_random()

	if _carries_fitting(target, "burial_cloth"):
		_log(L.t("battle.log.whisper_shroud", { "display_name": MercTypes.shown_name(target.display_name) }), "", true)
		_flash_supply("start_daze")
		return
	target.add_status(DAZE, 1)
	daze_count += 1
	_log(L.t("battle.log.whisper_dazed", { "display_name": MercTypes.shown_name(target.display_name) }), "", true)
	message_label.text = L.t("battle.msg.whisper", { "display_name": MercTypes.shown_name(target.display_name) })
	_gear_notice(target, L.t("battle.fx.whisper"), Quests.DIRTY_COLOR)
	_flash_supply("start_daze")













func _carries_fitting(merc: Merc, fitting_id: String) -> bool:
	for path in merc.cards.keys():
		if merc.fitting_on(path) == fitting_id or merc.second_fitting_on(path) == fitting_id:
			return true
	return false



func _block_stays() -> bool:
	return mercs.any(func(merc): return not merc.is_dead() and merc.gear_stat("keep_block") > 0)



func _setup_relic_fights() -> void:
	if contract.get("encounter", []) != encounter:
		return
	if contract.has("barrow"):
		var tier: int = int(contract["barrow"].get("tier", 3))
		for enemy in enemies:
			if enemy.type_id in Quests.BARROW_TYPES:
				Quests.scale_pursuer(enemy, tier)
			enemy.no_surrender = true
	if contract.has("ruin"):
		var ruin_tier: int = int(contract["ruin"].get("tier", 3))
		for enemy in enemies:
			if enemy.type_id in Relics.RUIN_TYPES:
				Relics.setup_guardian(enemy, ruin_tier)




func _setup_martyrs() -> void:
	for enemy in enemies:
		if EnemyTypes.TYPES.get(enemy.type_id, {}).get("martyr", false) and enemy.trick == "":
			enemy.trick = "undying"
			enemy.trick_light = false
			enemy.trick_count = 1



func _medicine_returns() -> PackedStringArray:
	var lines: PackedStringArray = []
	if Supplies.stat("fallen_return") <= 0 or fallen.is_empty():
		return lines
	var names: PackedStringArray = []
	for merc in fallen.duplicate():
		fallen.erase(merc)
		merc.hp = 1
		merc.statuses.clear()
		names.append(MercTypes.shown_name(merc.display_name))

		if Notables.has(merc.notable):
			Run.notables_fallen.erase(merc.notable)
			Records.notable_data()["down"].erase(merc.notable)
	if not names.is_empty():
		_sync_party()
		lines.append(L.t("battle.after.medicine", { "supply_name": Supplies.supply_name(Supplies.holder("fallen_return")), "join": L.t("battle.sep.comma").join(names) }))
	return lines










func _use_fit_230(card: CardData, user: Merc, target: Enemy, oath_dealt: int, rallied: Array, debuffed: Array) -> void:
	if echoing:
		return

	if card.seal_cut > 0 and _once_fit(card, "seal_cut"):
		for merc in _living_mercs():
			seal_now[merc] = int(seal_now.get(merc, 0)) + card.seal_cut
			rallied.append(merc_views[merc])
		_log(L.t("battle.log.lord_seal", { "seal_cut": card.seal_cut }))

	if card.tactic_skip > 0:
		var foe: Enemy = target if target != null and not target.is_dead() else null
		if foe == null and not _living_enemies().is_empty():
			foe = _living_enemies()[0]
		if foe != null:
			var before: String = L.t("battle.sep.comma").join(EnemyTypes.describe_action(_action_of(foe)))
			foe.turn_index += card.tactic_skip
			_log(L.t("battle.log.strategist", { "display_name": foe.display_name, "before": before, "join": L.t("battle.sep.comma").join(EnemyTypes.describe_action(_action_of(foe))) }))
			if _view_of(foe) not in debuffed:
				debuffed.append(_view_of(foe))

	if card.oath_percent > 0 and oath_dealt > 0 and not user.is_dead() and not user.undead:
		var healed: int = mini(oath_dealt * card.oath_percent / 100, user.max_hp - user.hp)
		if healed > 0:
			user.hp += healed
			rallied.append(merc_views[user])
			_log(L.t("battle.log.blood_pact", { "display_name": MercTypes.shown_name(user.display_name), "healed": healed }))








static func watch_block(merc: Merc) -> int:
	return (merc.max_hp * Events.NIGHT_WATCH_BLOCK_PERCENT + 99) / 100



func watch_active() -> bool:
	return night_watch_battle and turn_number <= 1



func _watch_windup_parts(enemy: Enemy, target: Combatant, tip: String) -> Array:
	var wound: Dictionary = enemy.wound_action()
	var shown:= wound.duplicate()
	skip_sturdy = true
	if target != null and wound.has("damage"):
		shown["damage"] = _attack_damage(enemy, target, wound["damage"], 1 if _lasts_into_enemy_turn(target, "vulnerable") else 0)
	if wound.has("damage_all"):
		wave_attack = true
		shown["damage_all"] = _attack_damage(enemy, null, wound["damage_all"])
		wave_attack = false
	skip_sturdy = false

	var parts: Array = []
	for part in EnemyTypes.intent_parts(shown):
		if not part.has("label"):
			parts.append(part)
	parts.insert(mini(1, parts.size()), { "icon": "intent_wait", "value": "", "title": L.t("battle.intent.winding"), "text": tip, "windup": true })

	if target != null and EnemyTypes.targets_merc(wound):
		parts.append({ "label": L.t("battle.intent.watch_aim", { "name": _fence_word() if _fence_takes(enemy) else MercTypes.shown_name(target.display_name) }), "tip": tip })
	else:
		parts.append({ "label": L.t("battle.intent.winding"), "tip": tip })
	parts.append({ "label": windup_word(enemy), "tip": tip })
	return parts



func _make_watch_mark() -> Control:
	var holder:= CenterContainer.new()
	holder.name = "NightWatchMark"
	holder.size = Vector2(500, 28)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.12, 0.2, 0.9)
	style.border_color = Color(0.95, 0.78, 0.4)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 10
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var tip:= L.t("battle.watch.tip", { "n": Events.NIGHT_WATCH_BLOCK_PERCENT })
	panel.tooltip_text = L.t("battle.watch.name") + "\n" + tip
	panel.set_meta("detail", { "kind": "info", "title": L.t("battle.watch.name"), "text": tip, "icon": "night_watch" })
	holder.add_child(panel)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	var icon:= Icons.chip("night_watch", L.t("battle.watch.name"), "", 22)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var label:= UI.make_label(L.t("battle.watch.name"), 16)
	label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.55))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	return holder





func lullaby_on() -> bool:
	return Origins.stat(Run.origin, "lullaby", 0) > 0



func _add_song() -> void:
	songs += 1
	if songs >= LULLABY_SONGS:
		songs = 0
		lullaby_done = true
		for enemy in _living_enemies():
			enemy.asleep = true
		message_label.text = L.t("battle.msg.lullaby_full")
		_log(message_label.text, "", true)
	else:
		_log(L.t("battle.log.lullaby", { "songs": songs, "LULLABY_SONGS": LULLABY_SONGS }))




func _breath_song(user: Merc) -> void:
	if not lullaby_on():
		_log(L.t("battle.msg.breath_none"))
		return
	var who: String = MercTypes.shown_name(user.display_name)
	if lullaby_done:
		lullaby_done = false
		songs = 0
		message_label.text = L.t("battle.msg.breath_again", { "name": who })
		_log(message_label.text)
		return
	if songs + 1 >= LULLABY_SONGS:
		_add_song()
		return
	songs += 1
	message_label.text = L.t("battle.msg.breath_song", { "name": who, "songs": songs, "need": LULLABY_SONGS })
	_log(message_label.text)



func _make_lullaby_mark() -> Control:
	var holder:= CenterContainer.new()
	holder.name = "LullabyMark"
	holder.size = Vector2(500, 28)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel:= PanelContainer.new()
	panel.name = "Panel"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.08, 0.18, 0.9)
	style.border_color = Color(0.75, 0.6, 0.95)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 1
	style.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	holder.add_child(panel)
	var label:= UI.make_label("", 16)
	label.name = "Text"
	label.add_theme_color_override("font_color", Color(0.86, 0.78, 1.0))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	UI.fit_text(label, 16, 12)
	panel.add_child(label)
	return holder



func _refresh_lullaby_mark() -> void:
	if lullaby_mark == null or not is_instance_valid(lullaby_mark):
		return
	var singer_here: bool = _living_mercs().any(func(merc): return merc.kin == "singer")
	lullaby_mark.visible = singer_here or lullaby_done
	var panel:= lullaby_mark.get_node("Panel") as PanelContainer
	var label:= panel.get_node("Text") as Label
	var title:= Glossary.shown_word("子守歌")
	if lullaby_done:
		label.text = L.t("battle.lullaby.done")
		panel.tooltip_text = title + "\n" + L.t("battle.lullaby.done_tip")
	else:
		label.text = L.t("battle.lullaby.mark", { "songs": songs, "need": LULLABY_SONGS })
		panel.tooltip_text = title + "\n" + L.t("battle.lullaby.tip")
	panel.set_meta("detail", { "kind": "info", "title": title, "text": panel.tooltip_text.get_slice("\n", 1) })






func _shoulder_cut(merc: Combatant, line = null) -> int:
	var cut: int = Origins.stat(Run.origin, "shoulder")
	if cut <= 0 or not (merc is Merc):
		return 0
	var row: Array = _living_mercs() if line == null else line
	var at: int = row.find(merc)
	return cut if at > 0 and at < row.size() - 1 else 0



func _shoulder_on(attacker: Combatant, target: Combatant) -> void:
	if attacker is Enemy and target is Merc:
		target.shoulder = _shoulder_cut(target)


func _shoulder_off(target: Combatant) -> void:
	if target != null:
		target.shoulder = 0



func volley_on() -> bool:
	return Origins.stat(Run.origin, "volley_cards") > 0



func volley_damage() -> int:
	var stars:= 0
	for merc in _living_mercs():
		if merc.line() == BOW_LINE:
			stars += merc.tier
	return stars * Origins.stat(Run.origin, "volley_per_star")



func _volley_after_play(user: Merc) -> void:
	if not volley_on() or user == null or user.line() != BOW_LINE:
		return
	volley_count += 1
	var need: int = Origins.stat(Run.origin, "volley_cards")
	if volley_done or volley_count < need or battle_over:
		_refresh_volley_mark()
		return
	volley_done = true
	var amount:= volley_damage()
	var foes:= _living_enemies()
	if amount <= 0 or foes.is_empty():
		_refresh_volley_mark()
		return
	var results: Array = []
	for enemy in foes:
		var had_guard: bool = enemy.block + enemy.armor > 0
		var dealt: int = enemy.take_damage(amount)
		results.append(_hit_result(enemy, dealt, had_guard))
	_log(L.t("r474.volley.log", { "n": amount, "count": foes.size() }))
	if Effects.enabled and fx != null and merc_views.has(user):
		fx.float_text(_view_of(user).body.get_global_rect().get_center() - Vector2(0, 90), L.t("r474.volley.shout"), Color(0.75, 0.95, 0.55), 22)
		fx.attack(Effects.RAIN, _view_of(user), results, { "together": true, "lead": 0.12, "no_lunge": true })
	_refresh_volley_mark()



func _make_volley_mark() -> Control:
	var holder:= _make_lullaby_mark()
	holder.name = "VolleyMark"
	var panel:= holder.get_node("Panel") as PanelContainer
	var style:= (panel.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
	style.bg_color = Color(0.1, 0.14, 0.08, 0.9)
	style.border_color = Color(0.6, 0.85, 0.45)
	panel.add_theme_stylebox_override("panel", style)
	(panel.get_node("Text") as Label).add_theme_color_override("font_color", Color(0.85, 1.0, 0.75))
	return holder



# 防衛の残りターンや一斉射撃などの印が並ぶと、上の帯が画面より広くなって、
# 「次のターンへ」のボタンが画面の外へ押し出されていた。印の文字を縮めて画面に収める。
func _fit_top_marks() -> void:
	var labels: Array = []
	if defend_label != null and is_instance_valid(defend_label):
		labels.append(defend_label)
	for mark in [lullaby_mark, volley_mark]:
		if mark != null and is_instance_valid(mark) and mark.get_node_or_null("Panel/Text") is Label:
			labels.append(mark.get_node("Panel/Text"))
	if not labels.is_empty():
		UI.fit_to_screen(content, [[labels, 72.0]])



func _refresh_volley_mark() -> void:
	if volley_mark == null or not is_instance_valid(volley_mark):
		return
	var panel:= volley_mark.get_node("Panel") as PanelContainer
	var label:= panel.get_node("Text") as Label
	var need: int = Origins.stat(Run.origin, "volley_cards")
	label.text = L.t("r474.volley.done") if volley_done else L.t("r474.volley.mark", { "now": mini(volley_count, need), "need": need })
	panel.tooltip_text = L.t("r474.volley.title") + "\n" + L.t("r474.volley.tip", { "need": need, "n": volley_damage() })
	panel.set_meta("detail", { "kind": "info", "title": L.t("r474.volley.title"), "text": panel.tooltip_text.get_slice("\n", 1) })














const CROWN_FRENZY_STEP:= 0.1
const CROWN_COMMAND_FACTOR:= 1.2
const CROWN_FLURRY_FACTOR:= 0.6
const CROWN_SWEEP_FACTOR:= 0.7

const CROWN_HEAL_PERCENT:= 10
const CROWN_GUARD_PERCENT:= 15


var saved_energy:= 0

var baton_card: CardInstance = null
var baton_used:= false
var baton_picking:= false

var purse_bought:= 0

var purse_bought_battle:= 0

var crown_saved: Array = []
var crown_stun_turn:= -1

var baton_button: Button
var purse_button: Button
var saved_mark: Label



func _crown_label(merc: Merc) -> String:
	return L.t("battle.calc.ally_crown", { "crown": Crowns.crown_name(merc.crown) })



func crown_sturdy(who: Combatant) -> int:
	if who is Merc and who.crown == "thick":
		return Crowns.THICK_BY_TIER[clampi(who.tier, 1, Crowns.THICK_BY_TIER.size()) - 1]
	return 0



func _commanding_ally(attacker: Merc) -> Merc:
	for merc in _living_mercs():
		if merc != attacker and merc.crown == "commanding":
			return merc
	return null



func _crown_at_start() -> void:
	for merc in _living_mercs():
		if merc.crown == "thorny":
			merc.add_status("thorns", Crowns.by_tier(merc.tier))



func _head_at_start() -> void:
	var weak: int = Supplies.stat("human_start_weak")
	if weak <= 0:
		return
	var shaken:= 0
	for enemy in _living_enemies():
		if enemy.faction in Surrender.FACTIONS:
			enemy.add_status("weak", weak)
			shaken += 1
	if shaken > 0:
		_flash_supply("human_start_weak")
		_log(L.t("battle.log.enemy_head", { "n": weak }))



func _crown_turn_start() -> void:
	for merc in _living_mercs():
		match merc.crown:
			"tenacious":
				if merc.hp < merc.max_hp:
					merc.hp = mini(merc.hp + merc.healed(Supplies.part(merc.max_hp, CROWN_HEAL_PERCENT)), merc.max_hp)
			"wary":
				merc.block += Supplies.part(merc.max_hp, CROWN_GUARD_PERCENT)
			"nimble":
				merc.add_status("dodge", 1)




func _crown_after_hit(card: CardData, user: Merc, enemy: Enemy, debuffed: Array) -> void:
	if user.is_dead() or enemy.is_dead():
		return
	if user.crown == "venomous":
		enemy.add_status("poison", Crowns.ally_venom(user.tier))
		if _view_of(enemy) not in debuffed:
			debuffed.append(_view_of(enemy))
	if user.crown == "stunning" and crown_stun_turn != turn_number and _is_strongest_attack(card, user):
		crown_stun_turn = turn_number
		if _boss_head(enemy):
			enemy.add_status("weak", 2)
		else:
			_stun_enemy(enemy)
		_log(L.t("battle.log.crown_stun", { "display_name": MercTypes.shown_name(user.display_name), "enemy": enemy.display_name, "crown": Crowns.crown_name(user.crown) }))
		if _view_of(enemy) not in debuffed:
			debuffed.append(_view_of(enemy))




func _is_strongest_attack(card: CardData, user: Merc) -> bool:
	var bare:= _bare_card(card)
	var own: String = bare.source_path if bare.source_path != "" else bare.resource_path
	return own != "" and own == user.strongest_attack_path()



func _crown_last_stand() -> void:
	for merc in mercs:
		if merc.is_dead() and merc not in fallen and merc.crown == "unyielding" and merc not in crown_saved:
			crown_saved.append(merc)
			merc.hp = 1
			_log(L.t("battle.log.crown_hold", { "display_name": MercTypes.shown_name(merc.display_name), "crown": Crowns.crown_name(merc.crown) }), "", true)
			if message_label != null:
				message_label.text = (L.t("battle.msg.crown_hold", { "text": message_label.text, "display_name": MercTypes.shown_name(merc.display_name) })).strip_edges()
			if Effects.enabled and fx != null and merc_views.has(merc):
				fx.float_text(_view_of(merc).body.get_global_rect().get_center() - Vector2(0, 78), L.t("battle.fx.crown_hold"), Crowns.ALLY_COLOR, 24)



func _war_chest_win() -> PackedStringArray:
	var lines: PackedStringArray = []
	if not Supplies.has("locked_chest"):
		return lines
	Run.war_chest_wins += 1
	if Run.war_chest_wins < Supplies.chest_wins_needed():
		return lines
	var gold: int = int(Supplies.SUPPLIES["locked_chest"]["war_chest_gold"])
	Run.earn("war_chest", gold)
	var held:= Run.stash.duplicate()
	for merc in party:
		held.append_array(merc.gear())
	var pool: Array = Equipment.masterworks().filter(func(id): return id not in held)
	if pool.is_empty():
		pool = Equipment.masterworks()
	var item: String = pool.pick_random() if not pool.is_empty() else ""
	if item != "":
		Run.stash.append(item)
	Supplies.give_up("locked_chest")
	if supply_row != null:
		Supplies.fill_row(supply_row, 20)
	victory_cards.append({ "kind": "gold", "title": L.t("battle.card.war_chest"), "value": gold, "tip": L.t("battle.card.war_chest_tip") })
	lines.append(L.t("battle.after.war_chest", { "gold": gold, "item": Equipment.item_name(item) if item != "" else "—" }))
	return lines





func can_baton() -> bool:
	return Supplies.stat("baton") > 0 and not baton_used and not battle_over and not input_locked



func toggle_baton() -> void:
	if not can_baton():
		return
	_forget_swaps()
	baton_picking = not baton_picking
	keeping = false
	message_label.text = L.t("battle.msg.pick_baton") if baton_picking else ""
	_refresh_ui()



func choose_baton(index: int) -> void:
	if not baton_picking or index < 0 or index >= hand.size():
		return
	var picked: CardInstance = hand[index]
	if picked.data.unplayable:
		message_label.text = L.t("battle.msg.baton_unplayable", { "shown_name": picked.data.shown_name() })
		return

	if picked.data.cost_x:
		message_label.text = L.t("battle.msg.baton_x", { "shown_name": picked.data.shown_name() })
		return
	baton_card = picked
	baton_used = true
	baton_picking = false
	_flash_supply("baton")
	message_label.text = L.t("battle.msg.baton_card", { "shown_name": picked.data.shown_name() })
	_log(message_label.text)
	_refresh_ui()





func purse_price() -> int:

	return Supplies.stat("purse_price") + purse_bought_battle * Supplies.stat("purse_step")


func purse_left() -> int:
	return maxi(Supplies.stat("purse_uses") - purse_bought, 0)



func purse_block() -> String:
	if purse_left() <= 0:
		return L.t("battle.msg.purse_used")
	if not Run.can_afford(purse_price()):
		return L.t("battle.msg.purse_short")
	return ""



func buy_energy() -> bool:
	if Supplies.stat("purse_price") <= 0 or battle_over or input_locked:
		return false
	var reason:= purse_block()
	if reason != "":
		message_label.text = reason
		return false
	_forget_swaps()
	var paid:= purse_price()
	Run.spend("momentum", paid)
	purse_bought += 1
	purse_bought_battle += 1
	energy += 1
	_flash_supply("purse_price")
	message_label.text = L.t("battle.msg.purse_bought", { "price": paid, "left": purse_left() })
	_log(message_label.text)
	_play_sound("draw")
	_refresh_ui()
	return true



func _make_boss_loot_buttons(right: VBoxContainer) -> void:
	baton_button = Button.new()
	baton_button.name = "BatonButton"
	baton_button.add_theme_font_size_override("font_size", UI.fs(13))
	baton_button.custom_minimum_size.x = 130
	baton_button.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	baton_button.focus_mode = Control.FOCUS_NONE
	baton_button.pressed.connect(_act.bind("toggle_baton", []))
	baton_button.mouse_entered.connect(func(): _show_tooltip(baton_button, _baton_tip()))
	baton_button.mouse_exited.connect(_hide_tooltip)
	baton_button.set_meta("detail", { "kind": "info", "title": Supplies.supply_name("generals_baton"), "text": Supplies.text_of("generals_baton"), "icon": "generals_baton" })
	baton_button.visible = false
	right.add_child(baton_button)
	purse_button = Button.new()
	purse_button.name = "PurseButton"
	purse_button.add_theme_font_size_override("font_size", UI.fs(13))
	purse_button.custom_minimum_size.x = 130
	purse_button.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	purse_button.focus_mode = Control.FOCUS_NONE
	purse_button.icon = Icons.texture("gold")
	purse_button.expand_icon = false
	purse_button.add_theme_constant_override("icon_max_width", 18)
	purse_button.pressed.connect(_act.bind("buy_energy", []))
	purse_button.mouse_entered.connect(func(): _show_tooltip(purse_button, _purse_tip()))
	purse_button.mouse_exited.connect(_hide_tooltip)
	purse_button.set_meta("detail", { "kind": "info", "title": Supplies.supply_name("war_purse"), "text": Supplies.text_of("war_purse"), "icon": "war_purse" })
	purse_button.visible = false
	right.add_child(purse_button)


func _baton_tip() -> String:
	return L.t("battle.ui.baton_tip")


func _purse_tip() -> String:
	var tip:= L.t("battle.ui.purse_tip", { "price": purse_price(), "uses": Supplies.stat("purse_uses"), "step": Supplies.stat("purse_step") })
	var reason:= purse_block()
	return tip + ("\n" + reason if reason != "" else "") + "\n" + L.t("battle.ui.purse_gold", { "gold": Run.gold_text() })



func _make_saved_mark(orb: Panel) -> void:
	saved_mark = UI.make_label("", 12)
	saved_mark.name = "SavedEnergy"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.1, 0.18, 0.95)
	style.border_color = Color(0.75, 0.65, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 4
	style.content_margin_right = 4
	saved_mark.add_theme_stylebox_override("normal", style)
	saved_mark.add_theme_color_override("font_color", Color(0.86, 0.8, 1.0))
	saved_mark.position = Vector2(58, -8)
	saved_mark.mouse_filter = Control.MOUSE_FILTER_STOP
	saved_mark.visible = false
	orb.add_child(saved_mark)



func _refresh_boss_loot() -> void:
	if baton_button != null:
		baton_button.visible = Supplies.stat("baton") > 0 and not battle_over
		if baton_card != null and baton_card in hand:
			baton_button.text = L.t("battle.ui.baton_on", { "shown_name": baton_card.data.shown_name() })
		elif baton_used:
			baton_button.text = L.t("battle.ui.baton_used")
		else:
			baton_button.text = L.t("battle.ui.baton_picking") if baton_picking else L.t("battle.ui.baton")
		baton_button.disabled = baton_used or input_locked
	if purse_button != null:
		purse_button.visible = Supplies.stat("purse_price") > 0 and not battle_over
		purse_button.text = L.t("battle.ui.purse", { "price": purse_price(), "left": purse_left() })
		purse_button.disabled = purse_block() != "" or input_locked
	if saved_mark != null:
		saved_mark.visible = Supplies.stat("energy_save") > 0 and not battle_over
		var keep: int = mini(maxi(energy, 0), Supplies.stat("energy_save"))
		saved_mark.text = L.t("battle.ui.saved_energy", { "n": keep })
		saved_mark.tooltip_text = L.t("battle.ui.saved_energy_tip", { "n": keep, "cap": Supplies.stat("energy_save") })

	if hand_right != null:
		var shown:= 0
		for child in hand_right.get_children():
			if child is Button and child.visible:
				shown += 1
		hand_right.add_theme_constant_override("separation", 16 if shown <= 3 else (8 if shown == 4 else 4))







var x_once_used:= {}


func _x_once_key(card: CardData, user: Merc) -> String:
	return "%d:%s" % [user.get_instance_id(), Fittings.key_of(card.source_path if card.source_path != "" else card.resource_path)]


func _x_card(card: CardData, user: Merc, x: int) -> CardData:
	var copy:= card.duplicate() as CardData
	copy.source_path = card.source_path if card.source_path != "" else card.resource_path
	copy.cost_x = false

	copy.cost = maxi(x, 0)
	copy.x_value = maxi(x, 0) + card.x_plus + (card.x_plus_once if not x_once_used.has(_x_once_key(card, user)) else 0)
	copy.x_plus_once = card.x_plus_once if not x_once_used.has(_x_once_key(card, user)) else 0
	x = copy.x_value
	match card.x_kind:
		"hits":
			copy.hits = x + (1 if card.x_bonus_at > 0 and x >= card.x_bonus_at else 0)
		"storm", "hits1":
			copy.hits = x + 1

			if card.x_eat_arrows:
				copy.hits += _hand_arrows().size()
		"scatter":
			copy.hits = x * 2
		"stab":

			copy.hits = x * (3 if user != null and is_behind(user) else 2)
		"times":
			copy.x_times = x
			if x <= 0:

				copy.hits = 0
				copy.enemy_statuses = {}
				copy.fence_hp = 0
			if card.x_bonus_at > 0 and x >= card.x_bonus_at:
				copy.shield_break = true

				if card.x_breaks:
					copy.armor_break = true

			if card.x_all_at > 0 and x >= card.x_all_at:
				copy.target_all = true

			copy.kill_gold = card.x_kill_gold * x if card.x_kill_gold > 0 else card.kill_gold

			copy.loot = card.loot * x
			copy.behind_loot = card.behind_loot * x
		"traps":
			copy.trap_count = x
			if x <= 0:
				copy.trap_damage = 0
				copy.trap_statuses = {}
				copy.trap_flinch = false

	if card.fit_hits > 0 and card.x_kind in Fittings.X_HIT_KINDS and copy.hits > 0:
		copy.hits += card.fit_hits
	return copy



func x_preview(card: CardData, user: Merc) -> CardData:
	return _x_card(card, user, energy) if card.cost_x and user != null else card



func _x_trap_spots(count: int, user: Merc) -> Array:
	var limit: int = maxi(TRAP_LIMIT, user.perk_stat("trap_limit"))
	var line: Array = _living_enemies()
	line.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.traps.size() < b.traps.size() if a.traps.size() != b.traps.size() else enemies.find(a) < enemies.find(b))
	var room:= {}
	for enemy in line:
		room[enemy] = maxi(limit - enemy.traps.size(), 0)
	var spots:= []
	while spots.size() < count:
		var placed:= false
		for enemy in line:
			if spots.size() < count and int(room[enemy]) > 0:
				room[enemy] = int(room[enemy]) - 1
				spots.append(enemy)
				placed = true
		if not placed:
			break
	return spots



func _x_after_hits(card: CardData, user: Merc, target: Enemy, reach: int, results: Array, debuffed: Array, rallied: Array, hit_sound: String) -> String:
	if card.x_value < 0 or user.is_dead():
		return hit_sound
	var x: int = card.x_value

	if card.x_kind == "storm" and card.damage > 0 and target != null and not target.is_dead() and target.get_status("vulnerable") > 0:
		hit_sound = _extra_hit(card, user, target, reach, 1.0, results, hit_sound)

	if card.x_push and target != null and not target.is_dead():
		var pushed:= 0
		for i in x:
			if not _swap_enemy_back(target):
				break
			pushed += 1
		if pushed > 0:
			_log(L.t("battle.log.x_push", { "enemy": target.display_name, "n": pushed }))
			if _view_of(target) not in debuffed:
				debuffed.append(_view_of(target))

	if card.x_self_hurt and x > 0 and user.perk_stat("fire_safe") <= 0:
		var hurt: int = x * maxi(card.x_self_hurt_per, 1)
		var burned: int = user.take_damage(hurt)
		_log(L.t("battle.log.x_self_hurt", { "display_name": MercTypes.shown_name(user.display_name), "n": hurt, "dealt": burned }))
		if Effects.enabled and fx != null and merc_views.has(user):
			fx.float_text(merc_views[user].body.get_global_rect().get_center() - Vector2(0, 20), str(burned), WORK_HIT_COLOR, 22)

	if card.x_kind == "next_all" and x > 0:
		var each: int = user.card_value(card, card.x_amount) * x
		for merc in _living_mercs():
			merc.add_status("rally_next", each)
			rallied.append(merc_views[merc])
	if card.x_kind == "next_self" and x > 0:
		user.add_status("breath_next", user.card_value(card, card.x_amount) * x)
		rallied.append(merc_views[user])
	return hit_sound



func _x_turn_start() -> void:
	for merc in mercs:
		for pair in [["rally_next", "rally"], ["breath_next", "breath"]]:
			var waiting: int = merc.get_status(pair[0])
			merc.statuses.erase(pair[0])
			if waiting > 0 and not merc.is_dead():
				merc.statuses[pair[1]] = waiting





const SIEGE_LIMIT:= 2
const SIEGE_MAX_STAGE:= 3

const SIEGE_RELOAD_TURNS:= 3

const SIEGE_WIDTH:= 78.0
const SIEGE_COMPACT_WIDTH:= 66.0
const SIEGE_MIN_WIDTH:= 50.0

const SIEGE_COLOR:= Color(0.86, 0.64, 0.34)



const SIEGE_SHOTS:= {

	"ballista": [{ "damage": 10, "pierce": true }, { "damage": 13, "pierce": true, "behind": 50 }, { "damage": 20, "pierce": true, "behind": 100 }],
	"catapult": [{ "damage": 5, "all": true }, { "damage": 6, "all": true, "statuses": { "vulnerable": 1 } }, { "damage": 10, "all": true, "statuses": { "vulnerable": 1, "weak": 1 } }],
	"ram": [{ "damage": 15, "shield": true }, { "damage": 20, "shield": true, "break": true }, { "damage": 30, "shield": true, "break": true, "daze": true }],
}

var engines: Array = []

var siege_row: HBoxContainer
var siege_views: Array = []
var siege_buttons: Array = []
var siege_width:= SIEGE_WIDTH

var siege_room:= 0

var selected_siege:= -1

var siege_choice:= -1

var tighten_choice:= -2
const TIGHTEN_UNSET:= -2
const TIGHTEN_FENCE:= -10

var siege_kind_choice:= ""

var siege_kind_popup: Control = null

var siege_serial:= 0

var siege_touched: Dictionary = {}



func siege_reload_turns() -> int:
	return maxi(SIEGE_RELOAD_TURNS - (1 if not _lasting_with("lasting_fast_reload").is_empty() else 0), 1)



static func siege_name(kind: String) -> String:
	return L.t("siege.%s.name" % kind)



func _siege_number(engine: Dictionary, base: int) -> int:
	var owner: Merc = engine["owner"]
	var tier: int = owner.tier if owner != null else 1
	if not CardData.scaling_enabled or tier <= 0:
		return base * _work_times(owner)

	return (base * int(CardData.BASE_SCALE.get(tier, 100)) + 50) / 100 * _work_times(owner)



func siege_shot(engine: Dictionary) -> Dictionary:
	var stage: int = clampi(int(engine["stage"]), 1, SIEGE_MAX_STAGE)
	var shot: Dictionary = SIEGE_SHOTS[engine["kind"]][stage - 1].duplicate(true)
	shot["damage"] = work_boosted(_siege_number(engine, int(shot["damage"])), engine.get("bonus", [0, 0]))
	if shot.has("behind"):
		shot["behind_damage"] = ceili(int(shot["damage"]) * int(shot["behind"]) / 100.0)
	return shot



func siege_shot_text(engine: Dictionary, sep: String = "") -> String:
	var shot:= siege_shot(engine)
	var parts: PackedStringArray = []
	var key: String = "siege.shot.all" if shot.get("all", false) else ("siege.shot.front" if engine["kind"] == "ram" else "siege.shot.one")
	parts.append(L.t(key, { "n": shot["damage"] }))
	for word in [["pierce", "siege.word.pierce"], ["shield", "siege.word.shield"], ["break", "siege.word.break"]]:
		if shot.get(word[0], false):
			parts.append(L.t(word[1]))
	for id in shot.get("statuses", {}):
		parts.append(L.t("card.line.apply", { "status": Status.display_name(id), "n": shot["statuses"][id] }))
	if shot.has("behind"):
		parts.append(L.t("siege.shot.behind", { "n": shot["behind_damage"] }))
	if shot.get("daze", false):
		parts.append(L.t("siege.shot.daze"))
	return (sep if sep != "" else L.t("card.join")).join(parts)



func can_fire_siege(index: int) -> bool:
	if index < 0 or index >= engines.size() or battle_over or input_locked or enemy_phase:
		return false
	return bool(engines[index]["loaded"]) and not _living_enemies().is_empty()



func press_siege(index: int) -> void:
	if not can_fire_siege(index):
		if index >= 0 and index < engines.size() and not engines[index]["loaded"]:
			message_label.text = L.tn("battle.msg.siege_empty", int(engines[index]["wait"]), { "engine": siege_name(engines[index]["kind"]), "n": engines[index]["wait"] })
		return
	selected_card = -1
	selected_skill = null
	if engines[index]["kind"] == "ballista":
		selected_siege = -1 if selected_siege == index else index
		message_label.text = ""
		_play_sound("hover")
		_refresh_ui()
	else:
		fire_siege(index)



func fire_siege(index: int, target: Enemy = null, free: bool = false) -> bool:
	_keg_attack_start()
	if index < 0 or index >= engines.size() or battle_over:
		return false
	var engine: Dictionary = engines[index]
	if not free and not engine["loaded"]:
		return false
	var living:= _living_enemies()
	if living.is_empty():
		return false
	var shot:= siege_shot(engine)
	var victims: Array[Enemy] = []
	match engine["kind"]:
		"ballista":
			if target == null or target.is_dead() or target.hostage:

				target = null
				for one in living:
					if target == null and not enemy_hidden(one):
						target = one
				if target == null:
					target = living[0]
			elif enemy_hidden(target):
				message_label.text = L.t("battle.msg.target_hidden", { "display_name": target.display_name })
				return false
			victims.append(provoked_target(target))
		"catapult":
			victims = living
		"ram":
			victims.append(provoked_target(living[0]))
	_forget_swaps()
	selected_siege = -1
	engine["loaded"] = false

	engine["wait"] = siege_reload_turns()
	var owner: Merc = engine["owner"]
	var results: Array = []
	var debuffed: Array = []
	var block_mult: float = EnemyTypes.BREAK_MULTIPLIER if shot.get("shield", false) else 1.0
	var armor_mult: float = EnemyTypes.ARMOR_BREAK_MULTIPLIER if shot.get("break", false) else 1.0
	for enemy in victims:
		var hit:= _siege_hit(engine, enemy, int(shot["damage"]), shot.get("pierce", false), armor_mult, block_mult)
		if not hit.is_empty():
			results.append(hit)
		for id in shot.get("statuses", {}):
			if not enemy.is_dead():
				enemy.add_status(id, int(shot["statuses"][id]))
				if _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))
		if shot.get("daze", false) and not enemy.is_dead():
			if _siege_daze_proof(enemy) or not _stun_enemy(enemy):
				_log(L.t("battle.log.siege_daze_proof", { "enemy": enemy.display_name }))
			else:
				enemy.rammed = true
				_log(L.t("battle.log.siege_dazed", { "enemy": enemy.display_name }))
				if _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))

	if shot.has("behind") and not victims.is_empty():
		var behind:= _living_neighbor(victims[0], 1)
		if behind != null and not behind.hostage:
			var back_hit:= _siege_hit(engine, behind, int(shot["behind_damage"]), shot.get("pierce", false), 1.0, 1.0)
			if not back_hit.is_empty():
				results.append(back_hit)
	_log(L.t("battle.log.siege_fire", { "engine": siege_name(engine["kind"]), "stage": engine["stage"], "text": siege_shot_text(engine) }))
	message_label.text = L.t("battle.msg.siege_fired", { "engine": siege_name(engine["kind"]), "n": siege_reload_turns() })
	if Effects.enabled and fx != null:
		fx.banner(siege_name(engine["kind"]), SIEGE_COLOR, 30, 0.27, 0.45)
		var style: String = { "ballista": Effects.SHOOT, "catapult": Effects.RAIN, "ram": Effects.SLASH }[engine["kind"]]
		if owner != null and merc_views.has(owner) and not owner.is_dead():
			fx.attack(style, merc_views[owner], results, { "technique": true, "together": engine["kind"] == "catapult" })
		if not debuffed.is_empty():
			fx.weaken(debuffed, 0.2)

		if owner != null and merc_views.has(owner) and not owner.is_dead() and not results.is_empty():
			_trick("siege_" + str(engine["kind"]), owner, { "to": results[0]["view"] })
	_play_sound({ "ballista": "fx_trap", "catapult": "fx_blast", "ram": "fx_fence" }[engine["kind"]])
	_resolve_deaths()

	_remake5_engine_again(index, target)
	_refresh_ui()
	return true



func _siege_hit(engine: Dictionary, enemy: Enemy, amount: int, pierce: bool, armor_mult: float, block_mult: float) -> Dictionary:
	if enemy == null or enemy.is_dead():
		return {}
	var owner: Merc = engine["owner"]
	var had_guard:= enemy.block + enemy.armor > 0
	var dealt:= 0

	if enemy.get_status("dodge") > 0:
		enemy.add_status("dodge", -1)
		if enemy.get_status("dodge") <= 0:
			enemy.statuses.erase("dodge")
		enemy.last_blocked = 0
		enemy.last_absorbed = 0
		_log(L.t("battle.log.siege_dodged", { "enemy": enemy.display_name, "engine": siege_name(engine["kind"]) }))
		return _hit_result(enemy, 0, had_guard)
	if pierce:
		enemy.last_blocked = 0
		enemy.last_absorbed = 0
		dealt = enemy.lose_hp(mini(amount, enemy.hp))
		last_pierced = true
	else:
		last_armor_break = armor_mult > 1.0
		dealt = enemy.take_damage(amount, false, -1, armor_mult, block_mult)
	Tally.note_attack(owner, enemy, null, dealt, 0)
	if owner != null:
		owner.add_history("dealt", dealt)
	_trick_after_hit(enemy)

	if enemy.winding() and dealt >= enemy.flinch_at() and not enemy.is_dead():
		enemy.flinched = true
		last_flinched = true
		if Effects.enabled and fx != null:
			fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 46), L.t("battle.fx.staggered"), Color(1.0, 0.85, 0.3), 28)
	if not enemy.barrel.is_empty() and enemy not in pending_blasts:
		pending_blasts.append(enemy)
	if dealt > 0 and not enemy.is_dead() and enemy.traits.get("rage", false):
		enemy.add_status("strength", 1)
	if Effects.enabled and fx != null and (owner == null or owner.is_dead()):
		fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 20), str(dealt), WORK_HIT_COLOR, 26)
	return _hit_result(enemy, dealt, had_guard)



func _siege_daze_proof(enemy: Enemy) -> bool:
	return (contract.get("boss", "") == "final" and enemy.is_leader) or enemy.faction == "serpent"



func _siege_turn_start() -> void:
	for engine in engines:
		if engine["loaded"]:
			continue
		engine["wait"] = int(engine["wait"]) - 1
		if int(engine["wait"]) <= 0:
			engine["wait"] = 0
			engine["loaded"] = true
			LastingFx.on_reload(self, engine)
			_log(L.t("battle.log.siege_reloaded", { "engine": siege_name(engine["kind"]) }))



func siege_pick_needed(card: CardData) -> bool:

	if card != null and card.fence_up and not card.siege_card():
		return siege_candidates(card).size() + tighten_fences().size() >= 2
	return siege_candidates(card).size() >= 2



func tighten_fences() -> Array:
	var found:= []
	for i in fences.size():
		if int(fences[i].get("level", 1)) < FENCE_MAX_LEVEL:
			found.append(i)
	return found



func siege_candidates(card: CardData) -> Array:
	var found:= []
	if card == null:
		return found

	var same:= siege_same_kind(card)
	if not same.is_empty():
		return same
	for i in engines.size():
		var engine: Dictionary = engines[i]
		if card.siege_place != "":
			if engines.size() >= SIEGE_LIMIT:
				found.append(i)
		elif card.siege_reload and not engine["loaded"]:
			found.append(i)
		elif (card.siege_tighten > 0 or card.fence_up) and int(engine["stage"]) < SIEGE_MAX_STAGE:
			found.append(i)
	return found



func siege_same_kind(card: CardData) -> Array:
	var found:= []
	if card == null or card.siege_place == "" or card.siege_place == "any":
		return found
	for i in engines.size():
		if engines[i]["kind"] == card.siege_place:
			found.append(i)
	return found



func _siege_raise_pick(same: Array) -> int:
	var best: int = same[0]
	for i in same:
		var a: Dictionary = engines[i]
		var b: Dictionary = engines[best]
		var a_key:= [1 if a["loaded"] else 0, int(a["stage"])]
		var b_key:= [1 if b["loaded"] else 0, int(b["stage"])]
		if a_key[0] < b_key[0] or (a_key[0] == b_key[0] and a_key[1] < b_key[1]):
			best = i
	return best



func siege_block_reason(card: CardData) -> String:
	if card.siege_place != "" or not card.siege_card():
		return ""
	if engines.is_empty():
		return L.t("battle.block.no_engine")
	if card.siege_reload and engines.all(func(one): return one["loaded"]):
		return L.t("battle.block.engine_loaded")
	if card.siege_tighten > 0 and engines.all(func(one): return int(one["stage"]) >= SIEGE_MAX_STAGE):
		return L.t("battle.block.engine_max")
	return ""



func _use_siege(card: CardData, user: Merc, target: Enemy = null) -> void:
	var picked: int = siege_choice
	siege_choice = -1
	siege_touched = {}
	if not card.siege_card() or user.is_dead():
		return
	var candidates:= siege_candidates(card)
	if picked not in candidates:
		picked = -1

	var same:= siege_same_kind(card)
	if not same.is_empty():
		if picked < 0:
			picked = _siege_raise_pick(same)
		var raised: Dictionary = engines[picked]
		var before: int = raised["stage"]
		raised["stage"] = maxi(mini(before + 1, SIEGE_MAX_STAGE), clampi(card.siege_stage, 1, SIEGE_MAX_STAGE))
		raised["loaded"] = true
		raised["wait"] = 0
		siege_touched = raised
		if int(raised["stage"]) > before:
			_log(L.t("battle.log.siege_tightened", { "engine": siege_name(raised["kind"]), "from": before, "to": raised["stage"] }))
		_log(L.t("battle.log.siege_loaded", { "engine": siege_name(raised["kind"]) }))
		_play_sound("fx_trap")
		return
	if card.siege_place != "":
		var kind: String = card.siege_place
		if kind == "any":
			kind = siege_kind_choice if siege_kind_choice in CardData.SIEGE_KINDS else "ballista"
		siege_kind_choice = ""
		if engines.size() >= SIEGE_LIMIT:

			if picked < 0:
				picked = 0
				for i in engines.size():
					if int(engines[i]["stage"]) < int(engines[picked]["stage"]):
						picked = i
			_log(L.t("battle.log.siege_replace", { "engine": siege_name(engines[picked]["kind"]) }))
			engines.remove_at(picked)
		siege_serial += 1
		var stage: int = clampi(card.siege_stage, 1, SIEGE_MAX_STAGE)

		engines.append({ "kind": kind, "stage": stage, "loaded": true, "wait": 0, "owner": user, "id": siege_serial, "bonus": work_bonus(user) })
		siege_touched = engines[-1]
		_log(L.t("battle.log.siege_placed", { "display_name": MercTypes.shown_name(user.display_name), "engine": siege_name(kind), "stage": stage }))
		_play_sound("fx_fence")
		return
	if card.siege_volley:

		for i in engines.size():
			if battle_over:
				break
			fire_siege(i, target if engines[i]["kind"] == "ballista" and target != null and not target.is_dead() and not enemy_hidden(target) else null, true)
		return
	if candidates.is_empty():
		return
	if picked < 0:
		picked = candidates[0]
		if card.siege_tighten > 0:

			for i in candidates:
				if int(engines[i]["stage"]) < int(engines[picked]["stage"]):
					picked = i
	var engine: Dictionary = engines[picked]
	if card.siege_reload:
		engine["loaded"] = true
		engine["wait"] = 0
		_log(L.t("battle.log.siege_loaded", { "engine": siege_name(engine["kind"]) }))
	if card.siege_tighten > 0:
		var before: int = engine["stage"]
		engine["stage"] = mini(before + card.siege_tighten, SIEGE_MAX_STAGE)
		_log(L.t("battle.log.siege_tightened", { "engine": siege_name(engine["kind"]), "from": before, "to": engine["stage"] }))
	_play_sound("fx_trap")



func _siege_card_pressed(index: int) -> bool:
	var card: CardData = hand[index].data
	if not card.siege_card() and not card.fence_up:
		return false
	if card.siege_place == "any" and siege_kind_choice == "":
		if card_cost(hand[index]) > energy or card_block_reason(card, hand[index].owner) != "":
			return false
		_open_siege_kind(index)
		return true

	if card.siege_volley and engines.any(func(one): return one["kind"] == "ballista") and card_block_reason(card, hand[index].owner) == "" and card_cost(hand[index]) <= energy:
		selected_card = -1 if selected_card == index else index
		message_label.text = ""
		_play_sound("hover")
		_refresh_ui()
		return true
	if siege_pick_needed(card):
		selected_card = -1 if selected_card == index else index
		message_label.text = ((L.t("battle.msg.siege_pick_raise") if not siege_same_kind(card).is_empty() else L.t("battle.msg.siege_pick_replace")) if card.siege_place != "" else (L.t("battle.msg.tighten_pick") if card.fence_up and not card.siege_card() else L.t("battle.msg.siege_pick"))) if selected_card >= 0 else ""
		if selected_card < 0:
			siege_kind_choice = ""
		elif card.fence_up:
			Guide.hint_right_click(self)
		_play_sound("hover")
		_refresh_ui()
		return true
	return false



func _on_siege_clicked(engine_index: int) -> void:
	if selected_card < 0 or selected_card >= hand.size():
		return
	var card: CardData = hand[selected_card].data
	if (not card.siege_card() and not card.fence_up) or engine_index not in siege_candidates(card):
		return
	if card.fence_up and not card.siege_card():
		tighten_choice = engine_index
		play_card(selected_card)
		tighten_choice = TIGHTEN_UNSET
		return
	siege_choice = engine_index
	play_card(selected_card)
	siege_choice = -1
	siege_kind_choice = ""



func _on_fence_clicked(fence_index: int) -> void:
	if selected_card < 0 or selected_card >= hand.size():
		return
	var card: CardData = hand[selected_card].data
	if not card.fence_up or card.siege_card() or fence_index not in tighten_fences():
		return
	tighten_choice = TIGHTEN_FENCE - fence_index
	play_card(selected_card)
	tighten_choice = TIGHTEN_UNSET



func _open_siege_kind(index: int) -> void:
	_close_siege_kind()
	var layer:= ColorRect.new()
	layer.name = "SiegeKindPopup"
	layer.color = Color(0, 0, 0, 0.45)
	layer.position = Vector2.ZERO
	layer.size = Vector2(1280, 720)
	layer.z_index = 32
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_act("_close_siege_kind", []))
	add_child(layer)
	siege_kind_popup = layer
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.11, 0.1, 0.97)
	style.border_color = SIEGE_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var card: CardData = hand[index].data
	var head:= UI.make_label(L.t("battle.ui.siege_kind_head", { "card": card.shown_name(), "stage": card.siege_stage }), 18)
	head.custom_minimum_size.x = 620
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(head)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	for kind in CardData.SIEGE_KINDS:
		var probe:= { "kind": kind, "stage": card.siege_stage, "loaded": true, "wait": 0, "owner": hand[index].owner, "id": 0 }
		var option:= Button.new()
		option.name = "SiegeKind_" + kind
		option.custom_minimum_size = Vector2(198, 150)
		option.focus_mode = Control.FOCUS_NONE
		var inner:= VBoxContainer.new()
		inner.set_anchors_preset(Control.PRESET_FULL_RECT)
		inner.offset_left = 8
		inner.offset_right = -8
		inner.offset_top = 6
		inner.offset_bottom = -6
		inner.add_theme_constant_override("separation", 2)
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		option.add_child(inner)
		var picture:= TextureRect.new()
		var path:= siege_image(kind, card.siege_stage)
		picture.texture = load(path) if ResourceLoader.exists(path) else null
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(0, 52)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(picture)
		var title:= UI.make_label(L.t("battle.ui.siege_kind_name", { "engine": siege_name(kind), "stage": card.siege_stage }), 15)
		title.custom_minimum_size.x = 180
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(title)

		var what:= UI.make_label(siege_shot_text(probe, "\n"), 12)
		what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		what.custom_minimum_size.x = 180
		what.add_theme_color_override("font_color", Color(0.82, 0.85, 0.92))
		what.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(what)
		option.pressed.connect(_act.bind("_choose_siege_kind", [index, kind]))
		row.add_child(option)

	if Settings.guide_long("battle.ui.siege_kind_note"):
		var note:= UI.make_label(L.t("battle.ui.siege_kind_note"), 13)
		note.custom_minimum_size.x = 620
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_color_override("font_color", Color(0.7, 0.72, 0.78))
		box.add_child(note)
	panel.reset_size()
	panel.position = ((Vector2(1280, 720) - panel.get_combined_minimum_size()) / 2.0).floor()


func _close_siege_kind() -> void:
	if siege_kind_popup != null and is_instance_valid(siege_kind_popup):
		siege_kind_popup.queue_free()
	siege_kind_popup = null



func _choose_siege_kind(index: int, kind: String) -> void:
	_close_siege_kind()
	if index < 0 or index >= hand.size():
		return
	siege_kind_choice = kind
	if siege_pick_needed(hand[index].data):
		selected_card = index
		message_label.text = L.t("battle.msg.siege_pick_replace")
		_refresh_ui()
		return
	play_card(index)
	siege_kind_choice = ""



static func siege_image(kind: String, stage: int) -> String:
	return "res://images/siege/%s_%d.png" % [kind, clampi(stage, 1, SIEGE_MAX_STAGE)]



func _make_siege_side(field: HBoxContainer) -> void:
	var side:= VBoxContainer.new()
	side.name = "SiegeSide"
	side.alignment = BoxContainer.ALIGNMENT_END
	side.add_theme_constant_override("separation", 0)
	field.add_child(side)
	field.move_child(side, 0)
	siege_row = HBoxContainer.new()
	siege_row.name = "SiegeRow"
	siege_row.add_theme_constant_override("separation", 2)
	siege_row.alignment = BoxContainer.ALIGNMENT_END
	side.add_child(siege_row)



func _refresh_siege() -> void:
	if siege_row == null:
		return

	hovered_siege = -1
	for child in siege_row.get_children():
		siege_row.remove_child(child)
		child.queue_free()
	var made:= {}
	var picking: CardData = hand[selected_card].data if selected_card >= 0 and selected_card < hand.size() else null
	var choosable: Array = siege_candidates(picking) if picking != null and (picking.siege_card() or (picking.fence_up and siege_pick_needed(picking))) else []
	for i in range(engines.size() - 1, -1, -1):
		var view:= _make_siege_view(i, i in choosable)
		siege_row.add_child(view)
		made[i] = view
	siege_views = []
	siege_buttons = []
	for i in engines.size():
		siege_views.append(made[i])
		siege_buttons.append(made[i].find_child("SiegeButton", true, false))



func _make_siege_view(index: int, choosable: bool) -> Control:
	var engine: Dictionary = engines[index]
	var width:= siege_width
	var box:= VBoxContainer.new()
	box.name = "SiegeView"
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.custom_minimum_size.x = width
	var frame:= PanelContainer.new()
	frame.name = "SiegeFrame"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.13, 0.1, 0.9)
	style.border_color = CombatantView.TARGET_COLOR if choosable else Color(SIEGE_COLOR, 0.7)
	style.set_border_width_all(3 if choosable else 1)
	style.set_corner_radius_all(5)
	style.set_content_margin_all(2)
	frame.add_theme_stylebox_override("panel", style)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(frame)
	var inner:= VBoxContainer.new()
	inner.add_theme_constant_override("separation", 0)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(inner)
	var picture:= TextureRect.new()
	var path:= siege_image(engine["kind"], engine["stage"])
	picture.texture = load(path) if ResourceLoader.exists(path) else null
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(width - 6, (width - 6) * 0.8)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not engine["loaded"]:
		picture.modulate = Color(0.65, 0.65, 0.65)
	inner.add_child(picture)


	var stars_text: String = "★".repeat(int(engine["stage"])) + "☆".repeat(SIEGE_MAX_STAGE - int(engine["stage"])) if width >= SIEGE_COMPACT_WIDTH - 0.5 else "★%d" % int(engine["stage"])
	var stars:= UI.make_label(stars_text, 11)
	stars.clip_text = true
	stars.name = "SiegeStage"
	stars.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	stars.custom_minimum_size.x = width - 6
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(stars)

	var wait_key: String = "battle.siege.wait" if width >= SIEGE_WIDTH - 0.5 else "battle.siege.wait_short"
	var state:= UI.make_label(L.t("battle.siege.ready") if engine["loaded"] else L.tn(wait_key, int(engine["wait"]), { "n": engine["wait"] }), 11)
	state.name = "SiegeState"
	state.custom_minimum_size.x = width - 6
	UI.fit_text(state, 11, 10)
	state.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6) if engine["loaded"] else Color(0.8, 0.8, 0.85))
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(state)

	var button_row:= CenterContainer.new()
	button_row.custom_minimum_size.y = SWAP_ROW_HEIGHT
	button_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(button_row)
	var fire:= Button.new()
	fire.name = "SiegeButton"
	fire.icon = Icons.texture("siege_" + engine["kind"])
	fire.expand_icon = true
	fire.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fire.add_theme_constant_override("icon_max_width", CombatantView.SKILL_ICON_SIZE)

	var fire_size: float = minf(CombatantView.SKILL_BUTTON_SIZE, width - 2.0)
	fire.custom_minimum_size = Vector2(fire_size, fire_size)
	fire.set_meta(UI.SMALL_OK, "戦闘の兵器の札の撃つボタン（技のボタンと同じ 48。細い札では札の幅）")
	fire.focus_mode = Control.FOCUS_NONE
	var usable:= can_fire_siege(index)
	var ready_box:= CombatantView._skill_box(SIEGE_COLOR, 2, Color(0.2, 0.18, 0.24, 0.95), true)
	var idle_box:= CombatantView._skill_box(CombatantView.SKILL_IDLE_COLOR, 1, Color(0.14, 0.15, 0.19, 0.9))
	for skin in ["normal", "hover", "pressed"]:
		fire.add_theme_stylebox_override(skin, ready_box if usable else idle_box)
	fire.add_theme_stylebox_override("disabled", idle_box)
	fire.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	fire.disabled = not usable
	fire.modulate = CombatantView.TARGET_COLOR if selected_siege == index else (CombatantView.SKILL_USED_TINT if not engine["loaded"] else Color.WHITE)
	fire.pressed.connect(_act.bind("press_siege", [index]))
	var tip:= _siege_tip(engine)
	fire.mouse_entered.connect(func():
		_show_tooltip(fire, tip)

		hovered_siege = index
		_refresh_forecasts())
	fire.mouse_exited.connect(func():
		_hide_tooltip()
		if hovered_siege == index:
			hovered_siege = -1
			_refresh_forecasts())
	fire.set_meta("detail", { "kind": "info", "title": siege_name(engine["kind"]), "text": tip, "texture": picture.texture })

	button_row.add_child(fire)
	var number:= UI.make_label(siege_number_text(index), 12)
	number.name = "SiegeNumber"
	number.add_theme_color_override("font_color", Color(1.0, 0.86, 0.6))
	number.add_theme_color_override("font_outline_color", Color.BLACK)
	number.add_theme_constant_override("outline_size", 4)
	number.set_anchors_preset(Control.PRESET_TOP_LEFT)
	number.position = Vector2(0, -6)
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fire.add_child(number)
	box.mouse_entered.connect(func(): _show_tooltip(picture, tip))
	box.mouse_exited.connect(_hide_tooltip)
	box.set_meta("detail", { "kind": "info", "title": siege_name(engine["kind"]), "text": tip, "texture": picture.texture })
	box.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_act("_on_siege_clicked", [index]))
	return box



func _siege_tip(engine: Dictionary) -> String:
	var lines: PackedStringArray = [L.t("battle.siege.head", { "engine": siege_name(engine["kind"]), "stage": engine["stage"], "max": SIEGE_MAX_STAGE })]
	lines.append(Settings.guide_t("battle.siege.ready_line", {}, self) if engine["loaded"] else L.tn("battle.siege.wait_line", int(engine["wait"]), { "n": engine["wait"] }))
	lines.append(L.t("battle.siege.shot_line", { "text": siege_shot_text(engine) }))

	var index:= engines.find(engine)
	if index >= 0 and siege_times() >= 2:
		lines.append(L.t("battle.fc.siege_twice"))
	if index >= 0 and engine["loaded"] and not _living_enemies().is_empty():
		if engine["kind"] == "ballista":

			if Settings.guide_long("battle.fc.any_note", self):
				lines.append(L.t("battle.fc.any_note"))
		else:
			var fc:= siege_forecast(index)
			for enemy in fc["foes"]:
				var result: Dictionary = fc["foes"][enemy]
				lines.append(L.t("battle.fc.whom", { "name": enemy.display_name, "line": forecast_line(result["block"], result["armor"], result["hp"], result["kills"]) }))
	if int(engine["stage"]) < SIEGE_MAX_STAGE:
		var next:= engine.duplicate()
		next["stage"] = int(engine["stage"]) + 1
		lines.append(L.t("battle.siege.next_line", { "stage": next["stage"], "text": siege_shot_text(next) }))
	if engine["owner"] != null:
		lines.append(L.t("battle.siege.owner_line", { "display_name": MercTypes.shown_name(engine["owner"].display_name) }))

	var bonus_line:= CombatantView.work_bonus_line(engine.get("bonus", [0, 0]))
	if bonus_line != "":
		lines.append(bonus_line)
	return "\n".join(lines)





const TRAP_SPARE_WIDTH:= 80.0

func _trap_spare_room() -> float:
	for merc in mercs:
		if merc.is_dead():
			continue
		for path in merc.cards:
			var one:= load(path) as CardData
			if one != null and one.places_trap():
				return TRAP_SPARE_WIDTH
	return 0.0


func _siege_room_needed() -> int:
	for merc in mercs:
		if merc.line() != ENGINEER_LINE or merc.is_dead():
			continue
		for path in merc.cards:
			var one:= load(path) as CardData
			if one != null and one.siege_place != "":
				return SIEGE_LIMIT
	return 0








func _poison_care(enemy: Enemy, action: Dictionary, messages: Array) -> void:
	if action.has("tend"):

		var patient: Enemy = null
		for ally in _living_enemies():
			if ally.hp < ally.max_hp and (patient == null or ally.max_hp - ally.hp > patient.max_hp - patient.hp):
				patient = ally
		if patient == null:
			for ally in _living_enemies():
				if ally.get_status("poison") > 0 and (patient == null or ally.get_status("poison") > patient.get_status("poison")):
					patient = ally
		if patient == null:
			enemy.block += HEAL_FALLBACK_BLOCK
			_play_sound("enemy_block")
		else:
			patient.hp = mini(patient.hp + int(action["tend"]), patient.max_hp)
			var poison:= patient.get_status("poison")
			if poison > 0:
				patient.statuses["poison"] = poison / 2
				if patient.statuses["poison"] <= 0:
					patient.statuses.erase("poison")
			messages.append(L.t("battle.msg.tended", { "display_name": enemy.display_name, "display_name2": patient.display_name }))
			_log(L.t("battle.log.tended", { "display_name": enemy.display_name, "display_name2": patient.display_name, "n": action["tend"], "before": poison, "after": patient.get_status("poison") }))
			_play_sound("buff")
			if fx != null:
				fx.rally([_view_of(patient)], Color(0.55, 0.9, 0.55))
	if action.get("purge", false):
		var had:= enemy.get_status("poison")
		enemy.statuses.erase("poison")
		enemy.poison_floor = 0
		messages.append(L.t("battle.msg.purged", { "display_name": enemy.display_name }))
		_log(L.t("battle.log.purged", { "display_name": enemy.display_name, "n": had }))
		_play_sound("buff")
		if fx != null:
			fx.rally([_view_of(enemy)], Color(0.55, 0.9, 0.55))
	if action.has("lick"):
		var had_poison:= enemy.get_status("poison")
		enemy.hp = mini(enemy.hp + int(action["lick"]), enemy.max_hp)
		if had_poison > 0:
			enemy.add_status("poison", -mini(EnemyTypes.LICK_POISON_CUT, had_poison))
			if enemy.get_status("poison") <= 0:
				enemy.statuses.erase("poison")
		messages.append(L.t("battle.msg.licked", { "display_name": enemy.display_name }))
		_log(L.t("battle.log.licked", { "display_name": enemy.display_name, "n": action["lick"], "before": had_poison, "after": enemy.get_status("poison") }))
		_play_sound("buff")
		if fx != null:
			fx.rally([_view_of(enemy)], Color(0.55, 0.9, 0.55))



func _spit_poison(enemy: Enemy) -> void:
	if not enemy.traits.get("spit_poison", false) or enemy.spit_count >= EnemyTypes.SPIT_POISON_TIMES:
		return
	var poison:= enemy.get_status("poison")
	if poison < EnemyTypes.SPIT_POISON_AT:
		return
	enemy.spit_count += 1
	enemy.statuses["poison"] = poison / 2
	_log(L.t("battle.log.spat", { "display_name": enemy.display_name, "before": poison, "after": poison / 2, "left": EnemyTypes.SPIT_POISON_TIMES - enemy.spit_count }))
	if Effects.enabled and fx != null:
		fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 46), L.t("battle.fx.spat"), Effects.POISON_COLOR, 24)










var nameless_kills:= {}

var charged_mercs: Array[Merc] = []

var unfallen_used:= false



func is_behind(merc: Combatant) -> bool:
	if merc == null:
		return false





	return _behind_forced(merc) or (_living_mercs().has(merc) and not _living_enemies().is_empty())



func _behind_forced(merc: Combatant) -> bool:
	if merc in remake_self_behind or (merc is Merc and not _lasting_with("lasting_always_behind", merc).is_empty()):
		return true
	return merc in remake_shaded or (merc is Merc and merc.gear_stat("always_behind") > 0) or (merc is Merc and _remake_pass_sum(merc, null, "behind") > 0)




func behind_on(merc: Combatant, target: Combatant) -> bool:
	if merc == null:
		return false
	if not (target is Enemy):
		return is_behind(merc)
	if target in remake_held or _behind_forced(merc):
		return true

	var at: int = _living_mercs().find(merc)
	var foe_at: int = _living_enemies().find(target)

	var shift: int = merc.perk_stat("behind_shift") if merc is Merc else 0
	return at >= 0 and foe_at >= 0 and at + shift >= foe_at



func _card_pool(card: CardData, user: Merc, reach: int = -1) -> Array[Enemy]:

	if card.copy_move:
		var copyable: Array[Enemy] = []
		for enemy in _living_enemies():
			if can_copy_move(enemy):
				copyable.append(enemy)
		return copyable
	if card.any_target:
		return _living_enemies()

	if card.damage > 0 and user != null and user.weapon_stat("any_reach") > 0:
		return _living_enemies()

	if card.barrel_damage > 0 and card.barrel_count == 0 and keg_any_range(user):
		return _living_enemies()
	var pool:= _reachable_enemies(_card_reach(card, user) if reach < 0 else reach)
	if user == null or not (user.line() == ROGUE_LINE or card.cond == "behind") or not is_behind(user):
		return pool
	var out: Array[Enemy] = []
	for enemy in _living_enemies():
		if enemy in pool or behind_on(user, enemy):
			out.append(enemy)
	return out



func _nameless_kill(user: Merc) -> void:
	var cap:= user.gear_stat("kill_energy_cap")
	if cap <= 0 or int(nameless_kills.get(user, 0)) >= cap:
		return
	nameless_kills[user] = int(nameless_kills.get(user, 0)) + 1
	energy += 1
	_gear_notice(user, L.t("battle.fx.energy_plus", { "n": 1 }), Color(1.0, 0.85, 0.3))
	_log(L.t("battle.log.nameless_energy", { "display_name": MercTypes.shown_name(user.display_name), "item_name": Equipment.item_name(user.gear_with("kill_energy_cap")),
		"n": nameless_kills[user], "cap": cap }))



func _work_times(user: Merc) -> int:
	return 2 if user != null and user.gear_stat("work_double") > 0 else 1



func _skill_base(merc: Merc, skill: Dictionary, key: String) -> int:
	var base: int = int(skill.get(key, 0))
	if not skill.get("scaled", false) or not CardData.scaling_enabled or merc == null:
		return base
	return (base * int(CardData.BASE_SCALE.get(clampi(merc.tier, 1, 5), 100)) + 50) / 100



func _rush_to_front(merc: Merc) -> void:
	var was_moved:= merc in moved_this_turn
	if _move_merc(merc, true):
		if not was_moved:
			moved_this_turn.erase(merc)
		_log(L.t("battle.log.rushed", { "display_name": MercTypes.shown_name(merc.display_name) }))



func _masterwork_skill_effects(merc: Merc, skill: Dictionary) -> void:
	if merc.is_dead():
		return
	if skill.has("rebuild_fence"):
		if not broken_fences.is_empty():
			var fence: Dictionary = broken_fences.pop_back()
			fence["hp"] = int(fence.get("max_hp", 1))
			_stand_fence(fence)
			_log(L.t("battle.log.fence_mended", { "display_name": MercTypes.shown_name(merc.display_name), "hp": fence["hp"] }))
		else:
			var hp: int = roundi(_skill_base(merc, skill, "rebuild_fence") * (100 + _fence_hp_percent(merc)) / 100.0) * _work_times(merc)
			_stand_fence({ "hp": hp, "max_hp": hp, "thorns": 0, "rebuild": 0, "sturdy": merc.perk_stat("fence_sturdy"), "owner": merc, "name": L.t(skill["name"]) })
			_log(L.t("battle.log.fence_up", { "display_name": MercTypes.shown_name(merc.display_name), "hp": hp }))
	if skill.has("cleanse"):
		for ally in _living_mercs():
			for id in skill["cleanse"]:
				ally.statuses.erase(id)
		_log(L.t("battle.log.flag_cleanse", { "display_name": MercTypes.shown_name(merc.display_name) }))
	if skill.get("poison_double", false):
		var viper_before: Merc = acting_merc
		acting_merc = merc
		for enemy in _living_enemies():
			var poison:= enemy.get_status("poison")
			if poison > 0:
				enemy.add_status("poison", poison)
		acting_merc = viper_before
		_log(L.t("battle.log.venom_doubled", { "display_name": MercTypes.shown_name(merc.display_name) }))
		if fx != null:
			fx.poison(_views_of(_living_enemies()), 0.1)








func _skill_extra(merc: Merc, skill: Dictionary, enemy: Enemy) -> int:
	var extra:= 0
	if skill.get("aim_double", false):
		extra += merc.get_status("aim") * merc.perk_stat("aim_percent", 100) / 100 * 2
	if int(skill.get("max_hp_percent_damage", 0)) > 0 and enemy != null:
		extra += enemy.max_hp * int(skill["max_hp_percent_damage"]) / 100
	return extra




func _skill_execute(merc: Merc, skill: Dictionary, enemy: Enemy, results: Array) -> void:
	var pct: int = int(skill.get("execute_percent", 0))
	if pct > 0 and not enemy.is_dead() and enemy.hp * 100 <= enemy.max_hp * pct and not (skill.get("execute_no_boss", false) and _boss_head(enemy)):
		enemy.last_blocked = 0
		enemy.last_absorbed = 0
		var finished: int = enemy.lose_hp(enemy.hp)
		Tally.note_attack(merc, enemy, null, finished)
		results.append(_hit_result(enemy, finished, false))
		if enemy.is_dead():
			_log(L.t("battle.log.execute", { "display_name": MercTypes.shown_name(merc.display_name), "enemy": enemy.display_name }))
			if Effects.enabled and fx != null:
				fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 46), L.t("battle.fx.execute"), Color(1.0, 0.4, 0.3), 28)

	if pct > 0 and enemy.is_dead() and merc.gear_stat("kill_energy") > 0 and merc not in gear_kill_used:
		gear_kill_used.append(merc)
		energy += merc.gear_stat("kill_energy")
		_gear_notice(merc, L.t("battle.fx.energy_plus", { "n": merc.gear_stat("kill_energy") }), Color(1.0, 0.85, 0.3))



func _skill_462_effects(merc: Merc, skill: Dictionary) -> void:
	if merc.is_dead():
		return
	if skill.get("armor_lock_turn", false):
		merc.armor_lock = true
		_log(L.t("battle.log.armor_lock", { "display_name": MercTypes.shown_name(merc.display_name) }))
	if int(skill.get("fallen_block_all", 0)) > 0:
		var per: int = int(skill["fallen_block_all"])
		var total:= 0
		for dead in fallen:
			total += Merc.fall_amount(per, dead)
		if total > 0:
			var card:= _skill_card(merc)
			for ally in _living_mercs():
				_give_block(card, ally, _block_amount(merc, total, card, null, ally, "block_all"))
			if Effects.enabled and fx != null:
				fx.guard(_views_of(_living_mercs()))
	if skill.get("next_attack_double", false) and merc not in double_next:
		double_next.append(merc)
	if skill.has("low_hp_statuses"):
		if merc.hp * 2 <= merc.max_hp:
			for id in skill["low_hp_statuses"]:
				merc.add_status(id, int(skill["low_hp_statuses"][id]))
		elif int(skill.get("else_block_self", 0)) > 0:
			var card:= _skill_card(merc)
			_give_block(card, merc, _block_amount(merc, int(skill["else_block_self"]), card, null, merc, "block_self"))
			if Effects.enabled and fx != null:
				fx.guard([merc_views[merc]], Effects.GUARD_COLOR, true)



func _unfallen_hold() -> void:
	if unfallen_used:
		return
	var bearer: Merc = null
	for merc in mercs:
		if merc.gear_stat("unfallen") > 0 and merc not in fallen:
			bearer = merc
			break
	if bearer == null:
		return

	var dying: Array = mercs.filter(func(one): return one.is_dead() and one not in fallen)
	if dying.is_empty():
		return
	var saved: Merc = bearer if bearer in dying else dying[0]

	if bearer.is_dead() and saved != bearer:
		return
	saved.hp = 1
	unfallen_used = true
	_gear_notice(saved, L.t("battle.fx.unfallen"), Color(1.0, 0.85, 0.3))
	_log(L.t("battle.log.unfallen", { "display_name": MercTypes.shown_name(saved.display_name), "item_name": Equipment.item_name(bearer.gear_with("unfallen")) }), "", true)
	if Effects.enabled and fx != null:
		fx.banner(L.t("battle.fx.unfallen"), Color(1.0, 0.85, 0.3), 30, 0.2, 1.0)



func _on_enemy_status(enemy: Enemy, id: String, gained: int) -> void:

	if gained > 0 and Effects.card_fx_on() and enemies.has(enemy):
		if id == "knock" and not _boss_head(enemy):
			_trick("knock_burst" if enemy.get_status("knock") >= CardData.KNOCK_LIMIT else "knock_stars", enemy, { "n": enemy.get_status("knock") })
		elif id == "poison" and acting_enemy == null:
			_trick("poison_smoke", enemy, { "delay": 0.1 })

	if id == "knock" and gained > 0:
		_path_knock_check(enemy)
		return

	if id == "dull" and gained > 0 and acting_enemy == null and acting_merc != null and not dull_plus_busy and acting_merc.weapon_stat("dull_plus") > 0:
		dull_plus_busy = true
		enemy.add_status("dull", acting_merc.weapon_stat("dull_plus"))
		dull_plus_busy = false
		return
	if id != "poison" or gained <= 0 or acting_enemy != null or acting_merc == null or enemy.viper_lock:
		return
	if acting_merc.gear_stat("lasting_poison") > 0:
		enemy.viper_lock = true
		_log(L.t("battle.log.viper_lock", { "display_name": enemy.display_name, "item_name": Equipment.item_name(acting_merc.gear_with("lasting_poison")) }))



const MIRROR_STATUSES:= ["poison", "weak", "vulnerable", "frail", "daze"]
func _on_merc_status(merc: Merc, id: String, gained: int) -> void:

	if gained > 0 and Effects.card_fx_on() and merc_views.has(merc):
		var shown: String = { "hide": "hide", "berserk": "rage", FOCUS: "focus" }.get(id, "")
		if shown != "":
			_trick(shown, merc)
	if gained <= 0 or id not in MIRROR_STATUSES or acting_enemy == null or acting_enemy.is_dead() or merc.gear_stat("mirror_status") <= 0:
		return
	var foe: Enemy = acting_enemy
	if id == "daze":

		if foe.is_leader or foe.capped or not _stun_enemy(foe):
			return
	else:
		foe.add_status(id, gained)
	_log(L.t("battle.log.mirrored", { "display_name": MercTypes.shown_name(merc.display_name), "display_name2": foe.display_name, "status": Status.display_name(id), "n": gained }))







func _pass_venom_amount(attacker: Merc) -> int:
	if passed_venom.is_empty() or attacker == null or passed_venom["from"] == attacker:
		return 0
	return int(passed_venom["bow"] if attacker.line() == BOW_LINE else passed_venom["n"])












var shackle_next:= 0



func _e313_battle_start() -> void:
	shackle_next = 0
	var innate: Array[CardInstance] = []
	for instance in draw_pile.duplicate():
		if instance.data != null and instance.data.innate:
			draw_pile.erase(instance)
			innate.append(instance)

	draw_pile.append_array(innate)

	for instance in draw_pile:
		if instance.data != null and instance.data.junk == "junk_aftermath" and instance.owner != null and not instance.owner.is_dead():
			_e313_hp_loss(instance.owner, Ev313.AFTERMATH_PERCENT, instance.data)



func _draw_innate_rest() -> void:
	for instance in draw_pile.duplicate():
		if instance.data != null and instance.data.innate and hand.size() < MAX_HAND:
			draw_pile.erase(instance)
			hand.append(instance)
			drew_count += 1



func _e313_hp_loss(merc: Merc, percent: int, card: CardData) -> void:
	var lost: int = maxi((merc.max_hp * percent + 99) / 100, 1)
	var before:= merc.hp
	merc.hp = maxi(merc.hp - lost, mini(merc.hp, 1))
	if before != merc.hp:
		_log(L.t("e313.log.hp_loss", { "name": MercTypes.shown_name(merc.display_name), "card": card.shown_name(), "n": before - merc.hp }))



func _e313_junk_drawn(drawn: CardInstance) -> void:
	var owner: Merc = drawn.owner
	match drawn.data.junk:
		"junk_frozen_fingers":
			if owner != null and not owner.is_dead():
				owner.add_status("weak", Ev313.FROZEN_WEAK)
				_log(L.t("e313.log.frozen", { "name": MercTypes.shown_name(owner.display_name), "card": drawn.data.shown_name() }))
		"junk_doubt":
			var others: Array = hand.filter(func(one): return one != drawn)
			if not others.is_empty():
				var thrown: CardInstance = others.pick_random()
				hand.erase(thrown)
				discard_pile.append(thrown)
				_log(L.t("e313.log.doubt", { "card": drawn.data.shown_name(), "thrown": thrown.data.shown_name() }))
				_sly([thrown])



func _e313_turn_end() -> void:
	for instance in hand.duplicate():
		if instance.data == null:
			continue
		var owner: Merc = instance.owner
		match instance.data.junk:
			"junk_curse_tattoo":
				if owner != null and not owner.is_dead():
					_e313_hp_loss(owner, Ev313.TATTOO_PERCENT, instance.data)
			"junk_dead_voice":
				for merc in _living_mercs():
					merc.add_status("weak", Ev313.DEAD_VOICE_WEAK)
				_log(L.t("e313.log.dead_voice", { "card": instance.data.shown_name() }))
			"junk_shackle":
				shackle_next += 1
				_log(L.t("e313.log.shackle", { "card": instance.data.shown_name() }))
		if instance.data.fleeting:
			hand.erase(instance)
			retained.erase(instance)
			_log(L.t("e313.log.fleeting", { "card": instance.data.shown_name() }))

		elif instance.data.stolen_mark != "":
			hand.erase(instance)
			retained.erase(instance)
			_log(L.t("r493.log.vanish", { "card": instance.data.shown_name() }))



func _e313_after_play(card: CardData, user: Merc) -> void:
	for instance in hand:
		if instance.data != null and instance.data.junk == "junk_pain" and instance.owner != null and not instance.owner.is_dead():
			_e313_hp_loss(instance.owner, Ev313.PAIN_PERCENT, instance.data)
	if card.mist and user != null and not user.is_dead():
		user.hit_cap = 1
		_log(L.t("e313.log.mist", { "name": MercTypes.shown_name(user.display_name) }))







const ARROW_CARD:= "res://cards/rm_arrow.tres"

var lasting_cards: Array = []

var lasting_stats:= {}

var cmr_sky_used:= 0
var cmr_works_plus:= 0
var cmr_works_draw:= 0
var cmr_works_engine_due:= false
var cmr_works_engine_done:= false

var arrows_used_turn:= 0
var arrow_bonus_now:= 0

var hit_by_turn:= {}
var pending_hits: Array = []

var combo_noted: Array = []
var combo_notices:= 0



func _partner_user_cond(card: CardData, user: Merc) -> bool:
	match card.cond:
		"combo_with":

			var previous = _play_state(user, card)["previous"]
			return previous != null and previous != user and previous is Merc and Remake.is_any(previous, card.cond_with)
		"crew":
			return Remake.count_in(_crew(), card.cond_with) >= maxi(card.cond_count, 1)
		"front_with":
			var living:= _living_mercs()

			if card.cond_min_pos > 0 and living.find(user) < card.cond_min_pos:
				return false
			return not living.is_empty() and Remake.is_any(living[0], card.cond_with)

		"crew_all":
			return Array(card.cond_with).all(func(key): return Remake.count_in(_crew(), [key]) >= maxi(card.cond_count, 1))
	return false



func _hit_by(enemy: Enemy, keys) -> bool:
	return Array(hit_by_turn.get(enemy, [])).any(func(merc): return Remake.is_any(merc, keys))



func _note_hit_by(attacker: Combatant, target: Combatant) -> void:
	if attacker is Merc and target is Enemy:
		pending_hits.append([attacker, target])


func _flush_hit_by() -> void:
	for pair in pending_hits:
		var list: Array = hit_by_turn.get(pair[1], [])
		if pair[0] not in list:
			list.append(pair[0])
		hit_by_turn[pair[1]] = list
	pending_hits = []



func _combo_notice(instance: CardInstance, user: Merc, at: Vector2) -> void:
	if instance in combo_noted:
		return
	combo_noted.append(instance)
	combo_notices += 1
	_log(L.t("remake.log.combo", { "name": MercTypes.shown_name(user.display_name), "card": instance.data.shown_name(), "cond": instance.data.cond_name() }))
	if Effects.enabled and fx != null:
		fx.float_text(at - Vector2(0, 70), L.t("remake.fx.combo"), Color(1.0, 0.85, 0.35), 20)



func _remake_after_play(card: CardData, user: Merc, targets: Array) -> void:
	_flush_hit_by()
	if card.arrow:
		arrows_used_turn += 1
		path_battle_arrows += 1
	arrow_bonus_now += card.arrow_turn_bonus
	if card.lasting and user != null and not user.is_dead():


		if card.lasting_fast_reload and _lasting_with("lasting_fast_reload").is_empty():
			for engine in engines:
				if not engine["loaded"] and int(engine["wait"]) > 1:
					engine["wait"] = int(engine["wait"]) - 1
		lasting_cards.append({ "card": card, "owner": user })
		_log(L.t("remake.log.lasting", { "name": MercTypes.shown_name(user.display_name), "card": card.shown_name() }))
	if card.make_arrows > 0 and user != null and not user.is_dead():
		_make_arrows(user, card.make_arrows, card.arrow_statuses)

	if card.per_mark_damage > 0 and not card.marks_keep:
		for enemy in targets:
			if enemy != null:
				enemy.statuses.erase("vital_mark")



func _make_arrows(owner: Merc, count: int, statuses: Dictionary = {}) -> void:
	var base:= load(ARROW_CARD) as CardData
	var data:= base
	if not statuses.is_empty():
		data = base.duplicate() as CardData
		data.source_path = ARROW_CARD
		var more:= data.enemy_statuses.duplicate()
		for id in statuses:
			more[id] = int(more.get(id, 0)) + int(statuses[id])
		data.enemy_statuses = more
	var burned:= 0
	for i in count:
		var arrow:= CardInstance.new(data, owner)
		if hand.size() >= MAX_HAND:
			discard_pile.append(arrow)
			burned += 1
		else:
			hand.append(arrow)
	_log(L.tn("remake.log.arrows", count, { "name": MercTypes.shown_name(owner.display_name) }))
	if burned > 0:
		_log(L.t("battle.msg.hand_full_discard", { "max": MAX_HAND, "cards": base.shown_name() }))



func _lasting_live(owner: Merc = null) -> Array:

	var outlive: Array = []
	for entry in lasting_cards:
		if entry["card"].lasting_outlive and entry["owner"] != null and entry["owner"] not in outlive:
			outlive.append(entry["owner"])
	return lasting_cards.filter(func(entry): return entry["owner"] != null and (not entry["owner"].is_dead() or entry["owner"] in outlive) and (owner == null or entry["owner"] == owner))



func _lasting_owner_of(card: CardData) -> Merc:
	for entry in lasting_cards:
		if entry["card"] == card:
			return entry["owner"]
	return null



func lasting_count(key: String = "") -> int:
	return _lasting_live().filter(func(entry): return key == "" or Remake.is_of(entry["owner"], key)).size()



func lasting_of(merc: Merc) -> Array:
	return _lasting_live(merc).map(func(entry): return entry["card"])



func _remake_turn_start() -> void:
	path_miasma_used = 0

	LastingFx.turn_start(self)
	_path_turn_start()
	_remake1_turn_start()
	_remake2_turn_start()
	_remake3_turn_start()
	_remake4_turn_start()
	_remake5_turn_start()
	arrows_used_turn = 0
	arrow_bonus_now = 0
	hit_by_turn = {}
	pending_hits = []
	for entry in _lasting_live():
		var card: CardData = entry["card"]
		var owner: Merc = entry["owner"]
		if card.lasting_turn_block_all > 0:
			var given:= 0
			for merc in _living_mercs():
				var got: int = _block_amount(owner, owner.card_value(card, card.lasting_turn_block_all), card, null, merc, "lasting_turn_block_all")
				_give_block(card, merc, got)
				given += got
			_lasting_note(card, "block", given)
			_lfx(card, owner, _living_mercs(), { "block": given / maxi(_living_mercs().size(), 1), "outlive": owner.is_dead() })
		if card.lasting_turn_strength_all > 0:
			for merc in _living_mercs():
				merc.add_status("strength", card.lasting_turn_strength_all)
			_lasting_note(card, "strength", card.lasting_turn_strength_all * _living_mercs().size())

		if card.lasting_unity_block > 0:
			var unity: int = cmr_amount(card, owner, SHIELD_LINE, card.lasting_unity_block)
			if unity > 0:
				for merc in _crew():
					if merc.line() == SHIELD_LINE:
						merc.block += unity
						Tally.give_block(owner, merc, unity)
						_lasting_note(card, "block", unity)
				_lfx(card, owner, _crew().filter(func(one): return one.line() == SHIELD_LINE and not one.is_dead()), { "block": unity })



func _lasting_note(card: CardData, kind: String, amount: int) -> void:
	if card == null:
		return
	var stat: Dictionary = lasting_stats.get(card, { "times": 0, "kinds": {} })
	stat["times"] = int(stat["times"]) + 1

	if Effects.card_fx_on():
		_lasting_glow.call_deferred(card)
	if amount > 0:
		stat["kinds"][kind] = int(stat["kinds"].get(kind, 0)) + amount
	lasting_stats[card] = stat



func _lfx(card: CardData, owner, targets: Array = [], info: Dictionary = {}) -> void:
	if Effects.card_fx_on() and fx != null and is_instance_valid(fx) and card != null:
		_lfx_now.call_deferred(card, owner, targets.duplicate(), info)


func _lfx_now(card: CardData, owner, targets: Array, info: Dictionary) -> void:
	if is_inside_tree():
		LastingFx.play(self, card, owner, targets, info)



func cmr_amount(_card: CardData, owner: Merc, line: String, base: int) -> int:
	return Remake.count_in(_crew(), [line]) * CardData.crew_per(base, owner.tier if owner != null else 0)



func _remake_after_draw() -> void:

	_path_after_draw_339()
	for entry in _lasting_live():
		var card: CardData = entry["card"]
		if card.lasting_turn_arrows > 0:
			_make_arrows(entry["owner"], card.lasting_turn_arrows)
			_lfx(card, entry["owner"], [], { "n": card.lasting_turn_arrows })



func _remake_turn_end() -> void:
	_remake1_turn_end()
	_remake5_turn_end()
	_path_turn_end()
	for entry in _lasting_live():
		var card: CardData = entry["card"]
		if card.lasting_end_poison_all > 0:
			var amount: int = card.status_amount("enemy_statuses", "poison", card.lasting_end_poison_all, entry["owner"].tier)
			for enemy in _living_enemies():
				enemy.add_status("poison", amount)
				_lasting_note(card, "poison", amount)
			_log(L.t("remake.log.end_poison", { "card": card.shown_name(), "n": amount }))
			_lfx(card, entry["owner"], _living_enemies())



func _sly(dropped: Array) -> void:

	_path_sly_339(dropped)

	_remake4_on_discard(dropped)
	var draw:= 0
	for instance in dropped:
		var card: CardData = instance.data
		if card == null or (card.sly_draw <= 0 and card.sly_energy <= 0 and card.sly_dodge <= 0):
			continue
		draw += card.sly_draw
		if card.sly_energy > 0:
			energy += card.sly_energy
			_bounce_energy()
		var owner: Merc = instance.owner
		if card.sly_dodge > 0 and owner != null and not owner.is_dead():
			var living:= _living_mercs()
			var at: int = living.find(owner)
			if at >= 0 and at + 1 < living.size():
				_swap_two(owner, living[at + 1])
			owner.add_status("dodge", card.sly_dodge)
		_log(L.t("remake.log.sly", { "card": card.shown_name() }))
	if draw <= 0:
		return
	if acting_merc != null:
		pending_draw += draw
	else:
		_draw_cards(draw)



func _remake_after_win(details: Array) -> void:

	if Run.act == TrueCalamity.ACT and not Endless.active():
		return
	var boss_kind: String = contract.get("boss", "")
	if boss_kind == "" and not contract.has("gate") and contract.get("skulls", 0) == Contracts.DANGEROUS:
		var line:= Remake.note_elite_win()
		if line != "":
			details.append(_skip(line))
			victory_cards.append({ "kind": "note", "icon": "card_big", "title": L.t("remake.card.rare_title"), "text": line, "color": GOAL_COLOR })

	if boss_kind in ["van", "mid", "final"] or contract.get("gate", "") == "serpent" or Endless.rare_due(contract):
		Run.rare_offers = Remake.roll_boss_rares(party)
		if not Run.rare_offers.is_empty():
			details.append(_skip(L.t("remake.boss_rare_note")))
			victory_cards.append({ "kind": "note", "icon": "card_big", "title": L.t("remake.card.boss_rare_title"), "text": L.t("remake.card.boss_rare_text"), "color": GOAL_COLOR })







var remake_prev_block:= 0
var remake_block_now:= 0

var remake_shaded: Array = []

var remake_next_attack:= {}

var remake_head_power:= {}

var remake_pain_snap:= {}

var remake_trap_hurt: Array = []

var remake_kill_rush:= {}
var remake_unity_used:= 0
var remake_last_stand_used: Array = []

var remake_unity_busy:= false



func _lasting_with(field: String, owner = null) -> Array:
	return _lasting_live(owner).filter(func(entry): return entry["card"].get(field))



func remake_line_kinds() -> int:
	var kinds: Array = []
	for merc in _crew():
		if merc.line() not in kinds:
			kinds.append(merc.line())
	return kinds.size()



func remake_pain(keys) -> int:
	var total:= 0
	for merc in _living_mercs():
		if Remake.is_any(merc, keys):
			total += maxi(int(remake_pain_snap.get(merc, merc.hp)) - merc.hp, 0)
	return total



func _remake1_turn_start() -> void:
	remake_shaded = []
	remake_kill_rush = {}
	remake_unity_used = 0
	for entry in _lasting_with("lasting_frenzy_loss"):
		var owner: Merc = entry["owner"]
		var loss: int = entry["card"].lasting_frenzy_loss

		owner.hp = maxi(owner.hp - loss, mini(owner.hp, 1))
		_log(L.t("remake.log.frenzy", { "name": MercTypes.shown_name(owner.display_name), "card": entry["card"].shown_name(), "n": loss }))
		_lfx(entry["card"], owner, [], { "mode": "loss" })



func _remake1_turn_end() -> void:
	remake_pain_snap = {}
	for merc in _living_mercs():
		remake_pain_snap[merc] = merc.hp
	remake_trap_hurt = []



func remake_keeps_block(merc) -> bool:
	return not _lasting_with("lasting_keep_block", merc).is_empty()



func _remake_on_block(amount: int) -> void:
	remake_block_now += amount
	if remake_unity_busy or amount <= 0:
		return

	var unity: Array = []
	if unity.is_empty() or remake_unity_used >= CardData.REMAKE_UNITY_MAX:
		return
	remake_unity_used += 1
	remake_unity_busy = true
	for entry in unity:
		var gain: int = entry["card"].lasting_unity_block
		for merc in _living_mercs():
			if merc.line() == SHIELD_LINE:
				merc.block += gain
				Tally.give_block(entry["owner"], merc, gain)
	remake_unity_busy = false



func _remake1_before(card: CardData, user: Merc) -> void:
	remake_block_now = 0

	cmr_works_plus = 0
	cmr_works_draw = 0
	cmr_works_engine_due = false
	if card.works_card() and Remake.is_of(user, "工兵") and not echoing:
		for entry in _lasting_with("lasting_works_draw"):
			if remake5_works_used >= CardData.REMAKE_WORKS_MAX:
				break
			remake5_works_used += 1
			cmr_works_draw += entry["card"].lasting_works_draw
			var plus: int = cmr_amount(entry["card"], entry["owner"], "工兵", entry["card"].lasting_works_boost)
			cmr_works_plus += plus
			_lasting_note(entry["card"], "boost", plus)
			_lfx(entry["card"], entry["owner"], [user])
			if card.siege_place != "" and not cmr_works_engine_done:
				cmr_works_engine_due = true
	if card.cond_strength_first > 0 and playing.get("cond_user", false):
		user.add_status("strength", card.cond_strength_first)



func _pain_break_492(card: CardData, user: Merc) -> bool:
	if card == null or card.pain_break_at <= 0 or card.pain_cap <= 0 or user == null:
		return false
	var keys: PackedStringArray = card.partners if not card.partners.is_empty() else card.cond_with
	return mini(remake_pain(keys), user.card_value(card, card.pain_cap)) >= card.pain_break_at



func _remake1_damage(attacker, target: Combatant, card: CardData, steps) -> float:
	var amount:= 0.0
	if card != null and card.cond_prev_block_cap > 0:
		var cap: int = attacker.card_value(card, card.cond_prev_block_cap)
		amount += _plus(steps, "%s%s" % [card.shown_name(), card.cond_name()], mini(remake_prev_block, cap), _cond_met(card, attacker, target), L.t("battle.calc.cap", { "cap": cap }), "block")
	if card != null and card.pain_cap > 0:
		var cap_pain: int = attacker.card_value(card, card.pain_cap)
		var keys: PackedStringArray = card.partners if not card.partners.is_empty() else card.cond_with
		var pain:= remake_pain(keys)
		amount += _plus(steps, L.t("remake.calc.pain", { "card": card.shown_name() }), mini(pain, cap_pain), pain > 0, L.t("battle.calc.cap", { "cap": cap_pain }))
	if card != null and card.damage > 0:
		amount += _plus(steps, L.t("remake.calc.head_power"), int(remake_head_power.get(attacker, 0)), remake_head_power.has(attacker))
		amount += _plus(steps, L.t("remake.calc.next_attack"), int(remake_next_attack.get(attacker, 0)), remake_next_attack.has(attacker))
	return amount



func _remake1_frenzy(attacker, steps) -> float:
	var frenzy:= _lasting_with("lasting_frenzy_loss", attacker)
	if frenzy.is_empty():
		return 1.0
	return _times(steps, frenzy[0]["card"].shown_name(), 2.0, is_wounded(attacker), L.t("battle.calc.self_half"))



func _remake1_before_hit(card: CardData, enemy: Enemy) -> void:
	if card.strip_all and not enemy.is_dead():
		enemy.block = 0
		enemy.armor = 0



func _remake1_after_hit(card: CardData, user: Merc, enemy: Enemy, block_before: int, killed: bool) -> void:

	LastingFx.on_hit(self, card, user, enemy, killed)
	if card.break_draw > 0 and block_before > 0 and enemy.block <= 0 and card.damage > 0:
		pending_draw += card.break_draw
	if not killed:
		return
	if card.kill_power > 0 and not echoing:
		remake_head_power[user] = int(remake_head_power.get(user, 0)) + card.kill_power
		_log(L.t("remake.log.head_power", { "name": MercTypes.shown_name(user.display_name), "n": remake_head_power[user] }))
	for entry in _lasting_with("lasting_kill_rush", user):
		if int(remake_kill_rush.get(user, 0)) >= entry["card"].lasting_kill_rush:
			break
		remake_kill_rush[user] = int(remake_kill_rush.get(user, 0)) + 1
		energy += 1
		pending_draw += 1
		_bounce_energy()
		_lfx(entry["card"], user, [enemy])
		_log(L.t("remake.log.kill_rush", { "name": MercTypes.shown_name(user.display_name), "card": entry["card"].shown_name() }))



func _remake1_after_block(card: CardData, user: Merc, ally: Merc, cond_hit: bool, guarded: Array, rallied: Array) -> void:
	if user.is_dead():
		return

	if card.share_move and card.share_block_percent > 0 and ally != null and ally != user and not ally.is_dead():
		user.block -= user.block * card.share_block_percent / 100

	var previous = playing.get("previous")
	if card.cond_block_prev and cond_hit and previous is Merc and previous != user and not previous.is_dead():
		_give_block(card, previous, _block_amount(user, user.card_value(card, card.block_self), card, null, previous, "block_self"))
		guarded.append(merc_views[previous])

	if card.block_partners > 0:
		for merc in _living_mercs():
			if Remake.is_any(merc, card.cond_with):
				_give_block(card, merc, _block_amount(user, user.card_value(card, card.block_partners), card, null, merc, "block_partners"))
				guarded.append(merc_views[merc])

	if card.hide_rogue and ally != null and not ally.is_dead() and ally.line() == ROGUE_LINE and ally not in remake_shaded:
		remake_shaded.append(ally)
		rallied.append(merc_views[ally])

	if card.cond_allies_next_attack > 0 and cond_hit:
		for merc in _living_mercs():
			remake_next_attack[merc] = int(remake_next_attack.get(merc, 0)) + card.cond_allies_next_attack
			rallied.append(merc_views[merc])

	if card.combo2_draw > 0 and previous is Merc and previous != user and Remake.is_any(previous, card.combo2_with):
		pending_draw += card.combo2_draw



func _remake1_after_play(card: CardData, user: Merc, target: Enemy, ally: Merc, cond_hit: bool) -> void:
	remake_prev_block = remake_block_now
	if card.damage > 0 or card.block_strike > 0:
		remake_next_attack.erase(user)

	for entry in _lasting_live():
		var ping: int = entry["card"].lasting_play_ping
		if ping <= 0:
			continue
		var amount: int = ping * (2 if user.path == "sword" else 1)
		_spare_push(entry["owner"], entry["card"])
		for enemy in _living_enemies():
			enemy.take_damage(amount)
		_spare_pop()
		_log(L.t("remake.log.play_ping", { "card": entry["card"].shown_name(), "n": amount }))

	if card.cond_replay and cond_hit and not battle_over and not user.is_dead():
		if card.needs_target() and (target == null or target.is_dead()):
			var living:= _reachable_enemies(_card_reach(card, user))
			target = living[0] if not living.is_empty() else null
		if target != null or not card.needs_target():
			var copy:= CardInstance.new(card, user)
			hand.append(copy)
			echoing = true
			present_delay = _second_action_delay()
			play_card(hand.size() - 1, target, ally)
			present_delay = 0.0
			echoing = false
			hand.erase(copy)
			discard_pile.erase(copy)
			_log(L.t("remake.log.replay", { "card": card.shown_name() }))




func _remake1_block_strike(card: CardData, user: Merc, target: Enemy, results: Array) -> bool:
	if card.block_strike_cap <= 0 and card.team_strike_cap <= 0:
		return false
	if card.team_strike_cap > 0 and _cond_met(card, user):
		var total:= 0
		for merc in _living_mercs():

			if card.cond_with.is_empty() or Remake.is_any(merc, card.cond_with):
				total += merc.block
		total = mini(total, user.card_value(card, card.team_strike_cap))
		for enemy in _reachable_enemies(2).slice(0, 2):
			if total > 0 and not enemy.is_dead():
				var had_guard: bool = enemy.block + enemy.armor > 0
				results.append(_hit_result(enemy, _attack(user, enemy, total, 2, _ignores_block(card, user), card), had_guard))
		return true
	if target != null and not target.is_dead():
		var cap: int = user.card_value(card, card.block_strike_cap) if card.block_strike_cap > 0 else 9999

		if card.armor_strike:
			cap = card.block_strike_cap
		var bash: int = mini(user.block * card.block_strike / 100 + (user.armor if card.armor_strike else 0), cap)
		if bash > 0:
			var had_guard:= target.block + target.armor > 0
			results.append(_hit_result(target, _attack(user, target, bash, _card_reach(card, user), _ignores_block(card, user), card), had_guard))
	return true



func _remake1_guard_hit(attacker: Combatant, target: Combatant, dealt: int) -> void:
	if not (target is Merc and attacker is Enemy) or dealt > 0 or target.last_blocked <= 0 or attacker.is_dead():
		return
	for entry in _lasting_with("lasting_guard_hit", target):
		var back: int = attacker.take_damage(entry["card"].lasting_guard_hit)
		_log(L.t("remake.log.guard_hit", { "name": MercTypes.shown_name(target.display_name), "card": entry["card"].shown_name(), "enemy": attacker.display_name, "n": back }))



func _remake1_last_stand() -> void:
	for merc in mercs:
		if not merc.is_dead() or merc in fallen or merc in remake_last_stand_used:
			continue
		var stand: Array = lasting_cards.filter(func(entry): return entry["owner"] == merc and entry["card"].lasting_last_stand > 0)
		if stand.is_empty():
			continue
		remake_last_stand_used.append(merc)
		merc.hp = 1
		merc.block += stand[0]["card"].lasting_last_stand
		_log(L.t("remake.log.last_stand", { "name": MercTypes.shown_name(merc.display_name), "card": stand[0]["card"].shown_name() }), "", true)
		if Effects.enabled and fx != null and merc_views.has(merc):
			fx.float_text(_view_of(merc).body.get_global_rect().get_center() - Vector2(0, 78), stand[0]["card"].shown_name(), BossTricks.NOTICE_COLOR, 24)



func remake_extra_hits(card: CardData) -> int:
	if card.damage <= 0 or attack_cards_this_turn < 2 or echoing:
		return 0
	var extra:= 0
	for entry in _lasting_with("lasting_third_hits"):
		extra += entry["card"].lasting_third_hits
	return extra







var remake_pass: Array = []

var remake_turn_buffs: Array = []

var remake_held: Array = []

var remake_counter_weak:= {}
var remake_counter_due:= {}

var remake_drum_used:= 0
var remake_drum_now:= 0

var remake_move_power:= {}

var remake_team_stand_used:= false



func _remake2_turn_start() -> void:
	remake_turn_buffs = []
	remake_held = []
	remake_counter_weak = {}
	remake_drum_used = 0



func _remake_pass_match(entry: Dictionary, attacker, target) -> bool:
	return attacker is Merc and entry["from"] != attacker and Remake.is_any(attacker, entry["with"]) \
		and (entry["enemy"] == null or entry["enemy"] == target)



func _remake_pass_sum(attacker, target, key: String) -> int:
	var total:= 0
	for entry in remake_pass:
		if _remake_pass_match(entry, attacker, target):
			total += int(entry[key])
	return total



func _remake_buff_match(entry: Dictionary, attacker, target) -> bool:
	if not (attacker is Merc):
		return false
	if not Array(entry["with"]).is_empty() and not Remake.is_any(attacker, entry["with"]):
		return false
	if entry["enemy"] != null and entry["enemy"] != target:
		return false
	return not entry["moved"] or target in moved_enemies



func _remake2_before(card: CardData, user: Merc) -> void:
	remake_drum_now = 0
	if card.damage <= 0 or echoing or remake_drum_used >= CardData.REMAKE_DRUM_MAX or user == null:
		return
	var drums:= _lasting_with("lasting_drum")
	if drums.is_empty():
		return
	remake_drum_used += 1
	for entry in drums:
		_lfx(entry["card"], entry["owner"], [user])
		remake_drum_now += entry["card"].lasting_drum




func _remake2_before_hit(card: CardData, enemy: Enemy) -> void:
	if card.halve_block and not enemy.is_dead():
		enemy.block = enemy.block / 2
	if card.spark_keg > 0 and not enemy.is_dead() and not enemy.barrel.is_empty():
		enemy.barrel["damage"] = int(enemy.barrel["damage"]) + card.spark_keg
		_log(L.t("battle.log.spark_keg", { "display_name": enemy.display_name, "n": card.spark_keg }))



func _kick_toward_trap(enemy: Enemy) -> bool:
	var at:= trap_tile_of(enemy)
	if at < 0:
		return false
	var back_trap:= not _trap_tile(at + 1).is_empty()
	var front_trap:= at > 0 and not _trap_tile(at - 1).is_empty()
	if front_trap and not back_trap:
		return _swap_enemy_forward(enemy) or _swap_enemy_back(enemy)
	return _swap_enemy_back(enemy) or _swap_enemy_forward(enemy)



func _remake2_damage(attacker, target: Combatant, card: CardData, steps) -> float:
	var amount:= 0.0
	if card == null or card.damage <= 0:
		return amount

	if card.per_break_status > 0 and target != null:
		var sorts: int = ["weak", "vulnerable", "frail"].filter(func(id): return target.get_status(id) > 0).size()
		amount += _plus(steps, L.t("remake.calc.per_break", { "card": card.shown_name(), "n": sorts }), attacker.card_value(card, card.per_break_status) * sorts, sorts > 0)
	amount += _plus(steps, L.t("remake.calc.pass"), _remake_pass_sum(attacker, target, "damage"))
	amount += _plus(steps, L.t("remake.calc.drum"), remake_drum_now, acting_merc == attacker)
	amount += _plus(steps, L.t("remake.calc.move_power"), int(remake_move_power.get(attacker, 0)))
	var buff:= 0
	for entry in remake_turn_buffs:
		if _remake_buff_match(entry, attacker, target):
			buff += int(entry["damage"])
	amount += _plus(steps, L.t("remake.calc.turn_buff"), buff)
	return amount



func _remake2_times(attacker, target: Combatant, card: CardData, steps) -> float:
	var factor:= 1.0
	if card == null:
		return factor
	if card.vuln_times and target != null:
		var stacks: int = target.get_status("vulnerable")
		factor *= _times(steps, L.t("remake.calc.vuln_times", { "card": card.shown_name(), "n": stacks }), float(stacks))
	if card.cond_only_damage and attacker is Merc:
		factor *= _times(steps, "%s%s" % [card.shown_name(), card.cond_name()], 0.0, not _cond_met(card, attacker, target), L.t("remake.calc.cond_only"))
	return factor



func _remake2_after_hit(card: CardData, user: Merc, enemy: Enemy, debuffed: Array) -> void:
	if card.damage <= 0 or enemy.is_dead() or user.is_dead():
		return
	var add:= {}
	for entry in remake_turn_buffs:
		if _remake_buff_match(entry, user, enemy):
			for id in entry["statuses"]:
				add[id] = int(add.get(id, 0)) + int(entry["statuses"][id])
	if Remake.is_of(user, "槍"):
		for entry in _lasting_with("lasting_line_vuln"):
			add["vulnerable"] = int(add.get("vulnerable", 0)) + entry["card"].lasting_line_vuln
	for id in add:
		enemy.add_status(id, add[id])
	if not add.is_empty() and _view_of(enemy) not in debuffed:
		debuffed.append(_view_of(enemy))



func _remake2_mid(card: CardData, user: Merc, target: Enemy, _ally: Merc, cond_hit: bool, guarded: Array, rallied: Array, debuffed: Array) -> void:
	if user.is_dead():
		return
	var foe: Enemy = target if target != null and not target.is_dead() else null
	if card.counter_weak > 0:
		remake_counter_weak[user] = int(remake_counter_weak.get(user, 0)) + card.counter_weak
	if card.pass_hits > 0 or card.pass_damage > 0 or card.pass_shield_break or card.pass_behind or not card.pass_statuses.is_empty() or not card.pass_hit_statuses.is_empty():
		remake_pass.append({ "from": user, "card": card.shown_name(), "with": card.pass_with, "hits": card.pass_hits,
			"damage": user.card_value(card, card.pass_damage) if card.pass_damage > 0 else 0,
			"shield": 1 if card.pass_shield_break else 0, "behind": 1 if card.pass_behind else 0,
			"enemy": target if card.pass_target else null, "statuses": _remake3_scaled(card, card.pass_statuses, user.card_tier()), "hit_statuses": _remake3_scaled(card, card.pass_hit_statuses, user.card_tier()) })
		rallied.append(merc_views[user])
	if card.turn_buff_damage > 0 or not card.turn_buff_statuses.is_empty():
		var bonus: int = card.cond_turn_buff_damage if cond_hit and card.cond_turn_buff_damage > 0 else card.turn_buff_damage
		remake_turn_buffs.append({ "from": user, "with": card.turn_buff_with, "damage": user.card_value(card, bonus) if bonus > 0 else 0,
			"enemy": target if card.turn_buff_target else null, "moved": card.turn_buff_moved, "statuses": card.turn_buff_statuses })
		for merc in _living_mercs():
			if card.turn_buff_with.is_empty() or Remake.is_any(merc, card.turn_buff_with):
				rallied.append(merc_views[merc])
	if card.behind_mark and foe != null and foe not in remake_held:
		remake_held.append(foe)
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))
	if not card.partners_statuses.is_empty():
		for merc in _living_mercs():
			if Remake.is_any(merc, card.partners):
				for id in card.partners_statuses:
					merc.add_status(id, int(card.partners_statuses[id]))
				rallied.append(merc_views[merc])
	if card.cond_fence_twice and cond_hit and card.fence_hp > 0:
		_place_fence(card, user)
	if card.lines_block_all > 0:
		var kinds:= remake_line_kinds()
		for merc in _living_mercs():
			_give_block(card, merc, _block_amount(user, user.card_value(card, card.lines_block_all) * kinds, card, null, merc, "lines_block_all"))
			guarded.append(merc_views[merc])
	if card.per_lasting_draw > 0 or card.per_lasting_block_all > 0:
		var count:= lasting_count()
		pending_draw += card.per_lasting_draw * count
		if card.per_lasting_block_all > 0 and count > 0:
			for merc in _living_mercs():
				_give_block(card, merc, _block_amount(user, user.card_value(card, card.per_lasting_block_all) * count, card, null, merc, "per_lasting_block_all"))
				guarded.append(merc_views[merc])
	if card.cond_push_back and cond_hit and foe != null and _move_enemy(foe, false):
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))
	if card.disarm > 0 and foe != null:
		var cut: int = user.card_value(card, card.disarm)
		foe.bonus_damage -= cut
		_log(L.t("remake.log.disarm", { "enemy": foe.display_name, "n": cut }))
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))
	if card.vuln_times and foe != null:
		foe.statuses.erase("vulnerable")
	if card.rotate_back:
		_remake2_rotate_back(debuffed)



func _remake2_rotate_back(debuffed: Array) -> void:
	var before:= _living_enemies()
	if before.size() < 2:
		return
	_move_enemy(before[-1], true, false)
	var after:= _living_enemies()
	for enemy in before:
		if after.find(enemy) != before.find(enemy):
			_note_moved(enemy)
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))



func _remake2_after_play(card: CardData, user: Merc, targets: Array) -> void:
	remake_drum_now = 0
	if card.damage <= 0:
		return
	remake_pass = remake_pass.filter(func(entry): return not (entry["from"] != user and Remake.is_any(user, entry["with"]) and (entry["enemy"] == null or entry["enemy"] in targets)))
	remake_move_power.erase(user)



func _remake2_moved(merc) -> void:
	if not (merc is Merc) or merc.is_dead():
		return

	_remake4_rogue_ping(merc)
	for entry in _lasting_with("lasting_move_power", merc):
		remake_move_power[merc] = int(remake_move_power.get(merc, 0)) + entry["card"].lasting_move_power



func _remake2_on_attacked(attacker: Combatant, target: Combatant, _dealt: int) -> void:
	if not (target is Merc and attacker is Enemy) or attacker.is_dead():
		return
	var weak: int = int(remake_counter_weak.get(target, 0))
	if weak > 0:
		remake_counter_due[attacker] = maxi(int(remake_counter_due.get(attacker, 0)), weak)

	for entry in _lasting_with("lasting_hedge"):
		if attacker.is_dead():
			break
		var amount: int = cmr_amount(entry["card"], entry["owner"], "槍", entry["card"].lasting_hedge) * (2 if attacker.winding() else 1)
		if amount <= 0:
			continue
		var back: int = attacker.take_damage(amount)
		_lasting_note(entry["card"], "damage", back)
		_lfx(entry["card"], entry["owner"], [attacker], { "dealt": back, "double": attacker.winding() })
		_log(L.t("remake.log.hedge", { "card": entry["card"].shown_name(), "enemy": attacker.display_name, "n": back }))



func _remake2_flush_counter() -> void:
	for enemy in remake_counter_due.keys():
		if enemy != null and is_instance_valid(enemy) and not enemy.is_dead():
			enemy.add_status("weak", int(remake_counter_due[enemy]))
			_log(L.t("remake.log.counter_weak", { "enemy": enemy.display_name, "n": int(remake_counter_due[enemy]) }))
	remake_counter_due = {}



func _remake2_team_stand() -> void:
	if remake_team_stand_used:
		return
	for merc in mercs:
		if not merc.is_dead() or merc in fallen:
			continue
		var flags: Array = lasting_cards.filter(func(entry): return entry["card"].lasting_team_stand and entry["owner"] != null and (not entry["owner"].is_dead() or entry["owner"] == merc))
		if flags.is_empty():
			return
		remake_team_stand_used = true
		merc.hp = 1
		_log(L.t("remake.log.team_stand", { "name": MercTypes.shown_name(merc.display_name), "card": flags[0]["card"].shown_name() }), "", true)
		if Effects.enabled and fx != null and merc_views.has(merc):
			fx.float_text(_view_of(merc).body.get_global_rect().get_center() - Vector2(0, 78), flags[0]["card"].shown_name(), BossTricks.NOTICE_COLOR, 24)
		return








var remake_poison_before:= {}

var remake_choke: Array = []

var remake_trap_poison:= 0

var remake_bursts: Array = []



func _remake3_scaled(card: CardData, table: Dictionary, tier: int) -> Dictionary:
	var out:= {}
	for id in table:
		out[id] = card.status_amount("enemy_statuses", id, int(table[id]), tier)
	return out



func remake_sees(owner, card) -> bool:
	if not (owner is Merc) or (card != null and card.damage <= 0 and card.bundle_arrows <= 0):
		return false

	if owner in path_sure and card != null:
		return true
	return not _lasting_with("lasting_true_sight", owner).is_empty()



func _remake3_turn_start() -> void:
	remake_choke = []



func _remake3_before(_card: CardData, _user: Merc) -> void:
	remake_poison_before = {}
	for enemy in _living_enemies():
		remake_poison_before[enemy] = enemy.get_status("poison")



func _remake3_on_hit(card: CardData, user: Merc, enemy: Enemy, debuffed: Array) -> void:
	if enemy.is_dead() or user.is_dead() or card.damage <= 0:
		return
	var add:= {}
	for entry in remake_pass:
		if _remake_pass_match(entry, user, enemy):
			var table: Dictionary = entry.get("hit_statuses", {})
			for id in table:
				add[id] = int(add.get(id, 0)) + int(table[id])
	for entry in _lasting_with("lasting_hit_mark", user):
		add["vital_mark"] = int(add.get("vital_mark", 0)) + entry["card"].lasting_hit_mark
	for id in add:
		enemy.add_status(id, add[id])
	if not add.is_empty() and _view_of(enemy) not in debuffed:
		debuffed.append(_view_of(enemy))



func _remake3_after_hit(card: CardData, user: Merc, enemy: Enemy, debuffed: Array) -> void:
	if card.damage <= 0 or enemy.is_dead() or user.is_dead():
		return
	var add:= {}
	for entry in remake_pass:
		if _remake_pass_match(entry, user, enemy):
			var table: Dictionary = entry.get("statuses", {})
			for id in table:
				add[id] = int(add.get(id, 0)) + int(table[id])
	for id in add:
		enemy.add_status(id, add[id])
	if not add.is_empty() and _view_of(enemy) not in debuffed:
		debuffed.append(_view_of(enemy))



func _remake3_mid(card: CardData, user: Merc, target: Enemy, cond_hit: bool, results: Array, _rallied: Array, debuffed: Array) -> void:
	if user.is_dead():
		return
	var foe: Enemy = target if target != null and not target.is_dead() else null
	var tier: int = user.tier

	if card.cond_make_arrows > card.make_arrows and cond_hit:

		var archer: Merc = user
		var before = playing.get("previous")
		if card.arrows_prev_owner and before is Merc and not before.is_dead():
			archer = before
		_make_arrows(archer, card.cond_make_arrows - card.make_arrows, card.arrow_statuses)
	if not card.arrows_crew.is_empty():
		_make_arrows(user, Remake.count_in(_crew(), card.arrows_crew) + card.arrows_crew_plus)


	if card.cond_push_one and cond_hit and foe == null and card.damage > 0 and not _living_enemies().is_empty():
		foe = _living_enemies()[0]
	if card.cond_push_one and cond_hit and foe != null and _swap_enemy_back(foe):
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))

	if card.bundle_arrows > 0 and foe != null:
		_remake3_bundle(card, user, foe, results, debuffed)

	if card.poison_spread_cap > 0 and foe != null and foe.get_status("poison") > 0:
		var spread: int = mini(foe.get_status("poison"), card.status_amount("enemy_statuses", "poison", card.poison_spread_cap, tier))
		for enemy in _living_enemies():
			if enemy != foe:
				enemy.add_status("poison", spread)
				if _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))
		_log(L.t("remake.log.spread", { "card": card.shown_name(), "n": spread }))

	if card.random_poison > 0:
		var drop: int = card.status_amount("enemy_statuses", "poison", card.random_poison, tier)
		for i in maxi(card.random_poison_times, 1):
			var pool:= _living_enemies()
			if pool.is_empty():
				break
			var hit: Enemy = pool.pick_random()
			hit.add_status("poison", drop)
			if _view_of(hit) not in debuffed:
				debuffed.append(_view_of(hit))

	if card.choke > 0 and foe != null:
		remake_choke.append({ "enemy": foe, "n": user.card_value(card, card.choke), "card": card.shown_name(), "fresh": true })

	if card.trap_poison > 0:
		remake_trap_poison += card.status_amount("enemy_statuses", "poison", card.trap_poison, tier)

	if card.cond_poison_all > 0 and cond_hit:
		var all_poison: int = card.status_amount("enemy_statuses", "poison", card.cond_poison_all, tier)
		for enemy in _living_enemies():
			if enemy == foe and card.enemy_statuses.has("poison"):
				continue
			enemy.add_status("poison", all_poison)
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))

	if card.corpse_burst and foe != null and foe not in remake_bursts:
		remake_bursts.append(foe)

	if card.marks_per_crew > 0 and foe != null:
		foe.add_status("vital_mark", card.marks_per_crew * _crew().size())
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))

	if card.marks_times and target != null:
		target.statuses.erase("vital_mark")



func _remake3_bundle(card: CardData, user: Merc, foe: Enemy, results: Array, debuffed: Array) -> void:
	var arrows: Array = hand.filter(func(one): return one.data != null and one.data.arrow)
	var fired:= 0
	for arrow in arrows:
		if foe.is_dead() or user.is_dead():
			break
		hand.erase(arrow)
		var had_guard: bool = foe.block + foe.armor > 0
		var dealt:= _attack(user, foe, user.card_value(card, card.bundle_arrows) + fired, _card_reach(card, user), false, card)
		results.append(_hit_result(foe, dealt, had_guard))
		for id in arrow.data.enemy_statuses:
			if not foe.is_dead():
				foe.add_status(id, int(arrow.data.enemy_statuses[id]))
				if _view_of(foe) not in debuffed:
					debuffed.append(_view_of(foe))
		fired += 1
		arrows_used_turn += 1
		_remake3_arrow_ping()
	_log(L.t("remake.log.bundle", { "name": MercTypes.shown_name(user.display_name), "n": fired }))



func _remake3_arrow_ping() -> void:
	for entry in _lasting_with("lasting_arrow_ping"):
		_remake3_ping(entry["card"], entry["card"].lasting_arrow_ping)



func _remake3_ping(card: CardData, amount: int) -> void:
	var pool:= _living_enemies()
	if pool.is_empty() or amount <= 0:
		return
	var hit: Enemy = pool.pick_random()

	_spare_push(_lasting_owner_of(card), card)
	var dealt: int = hit.take_damage(amount)
	_spare_pop()
	if card != null and card.lasting:
		_lasting_note(card, "damage", dealt)
		_lfx(card, _lasting_owner_of(card), [hit], { "dealt": dealt })
	_log(L.t("remake.log.ping", { "card": card.shown_name(), "enemy": hit.display_name, "n": dealt }))



func _remake3_damage(attacker, target: Combatant, card: CardData, steps) -> float:
	var amount:= 0.0
	if card == null:
		return amount
	if card.bundle_arrows > 0:
		amount += _plus(steps, L.t("battle.calc.arrow_bonus"), arrow_bonus_now, arrow_bonus_now > 0)

	if card.cond_bare_damage > 0 and target is Enemy and attacker is Merc:
		amount += _plus(steps, "%s%s" % [card.shown_name(), card.cond_name()], attacker.card_value(card, card.cond_bare_damage), _cond_met(card, attacker, target) and _path_bare(target), L.t("pr.calc.while_bare"))
	if card.cond_per_mark_damage > 0 and target != null and attacker is Merc:
		var marks: int = target.get_status("vital_mark")
		amount += _plus(steps, L.t("battle.calc.vital_marks", { "shown_name": card.shown_name(), "n": marks }), attacker.card_value(card, card.cond_per_mark_damage) * marks,
			marks > 0 and _cond_met(card, attacker, target))
	return amount



func _remake3_times(_attacker, target: Combatant, card: CardData, steps) -> float:
	var factor:= 1.0
	if card == null:
		return factor
	if card.arrows_times > 0:
		var used: int = mini(arrows_used_turn, card.arrows_times)
		factor *= _times(steps, L.t("remake.calc.arrows_times", { "card": card.shown_name(), "n": used }), float(used))
	if card.marks_times and target != null:
		var marks: int = target.get_status("vital_mark")
		factor *= _times(steps, L.t("battle.calc.vital_marks", { "shown_name": card.shown_name(), "n": marks }), float(marks))
	return factor



func _remake3_after_play(card: CardData, user: Merc) -> void:
	if user == null:
		return
	if card.arrow:
		_remake3_arrow_ping()

	if card.damage > 0 and Remake.is_of(user, "弓"):
		for entry in _lasting_with("lasting_bow_ping"):
			if cmr_sky_used >= CardData.REMAKE_SKY_MAX or battle_over:
				break
			var amount: int = cmr_amount(entry["card"], entry["owner"], "弓", entry["card"].lasting_bow_ping)
			if amount <= 0:
				continue
			cmr_sky_used += 1
			_lfx(entry["card"], entry["owner"], _living_enemies(), { "from": user, "dealt": amount })
			for enemy in _living_enemies():
				var dealt: int = enemy.take_damage(amount)
				_lasting_note(entry["card"], "damage", dealt)
				_log(L.t("remake.log.ping", { "card": entry["card"].shown_name(), "enemy": enemy.display_name, "n": dealt }))
	var weak:= 0
	for entry in _lasting_with("lasting_poison_weak"):
		weak += entry["card"].lasting_poison_weak
	if weak > 0:
		for enemy in _living_enemies():
			if enemy.get_status("poison") > int(remake_poison_before.get(enemy, 0)):
				enemy.add_status("weak", weak)
		for entry in _lasting_with("lasting_poison_weak"):
			_lfx(entry["card"], entry["owner"], _living_enemies().filter(func(one): return one.get_status("poison") > int(remake_poison_before.get(one, 0))))
	for entry in remake_choke:
		if entry["fresh"]:
			entry["fresh"] = false
			continue
		var choked = entry["enemy"]
		if choked != null and is_instance_valid(choked) and not choked.is_dead():
			choked.lose_hp(int(entry["n"]))
			_log(L.t("remake.log.choke", { "card": entry["card"], "enemy": choked.display_name, "n": int(entry["n"]) }))



func _remake3_trap_poison(enemy: Enemy) -> void:
	if remake_trap_poison <= 0 or enemy.is_dead():
		return
	enemy.add_status("poison", remake_trap_poison)
	_log(L.t("remake.log.trap_poison", { "enemy": enemy.display_name, "n": remake_trap_poison }))
	remake_trap_poison = 0



func _remake3_bursts() -> void:
	var changed:= true
	while changed:
		changed = false
		for enemy in remake_bursts.duplicate():
			if enemy == null or not is_instance_valid(enemy):
				remake_bursts.erase(enemy)
				continue
			if not enemy.is_dead():
				continue
			remake_bursts.erase(enemy)
			var blast: int = enemy.max_hp / 2
			for other in _living_enemies():
				if other != enemy:
					other.take_damage(blast)
			_log(L.t("remake.log.burst", { "enemy": enemy.display_name, "n": blast }), "", true)
			changed = true






var remake_self_behind: Array = []

var remake_card_cut:= {}

var remake_dance_used:= 0
var remake_sense_used:= 0
var remake_rogue_used:= 0

var remake_keg_poison:= 0



func _remake4_turn_start() -> void:
	remake_card_cut = {}
	remake_dance_used = 0
	remake_sense_used = 0
	remake_rogue_used = 0
	cmr_sky_used = 0



func _remake4_before(_card: CardData, _user: Merc) -> void:
	pass



static func _remake4_poisons(card: CardData) -> bool:
	return card.enemy_statuses.has("poison") or card.all_enemy_statuses.has("poison") or card.hit_statuses.has("poison") or card.pass_venom > 0 \
		or card.pass_statuses.has("poison") or card.pass_hit_statuses.has("poison") or card.random_poison > 0 or card.cond_poison_all > 0 \
		or card.poison_double > 0 or card.poison_triple > 0 or card.keg_poison > 0 or card.trap_poison > 0 or card.cond_statuses.has("poison")



func _remake4_mid(card: CardData, user: Merc, target: Enemy, cond_hit: bool, debuffed: Array) -> void:
	if user.is_dead():
		return
	var foe: Enemy = target if target != null and not target.is_dead() else null
	var tier: int = user.tier

	if (card.self_next_behind or (card.cond_self_next_behind and cond_hit)) and user not in remake_self_behind:
		remake_self_behind.append(user)

	if card.cond_behind and cond_hit and user not in remake_shaded:
		remake_shaded.append(user)

	if card.halve_poison and not card.target_all and foe != null and foe.get_status("poison") > 0:
		var left: int = foe.get_status("poison") / 2
		if left > 0:
			foe.statuses["poison"] = left
		else:
			foe.statuses.erase("poison")

	if card.poison_card_cut > 0:
		var best: CardInstance = null
		for one in hand:
			if one.data != null and _remake4_poisons(one.data) and card_cost(one) > 0 and (best == null or card_cost(one) > card_cost(best)):
				best = one
		if best != null:
			remake_card_cut[best] = int(remake_card_cut.get(best, 0)) + card.poison_card_cut

	if card.cond_poison_double > 0 and cond_hit and foe != null and foe.get_status("poison") > 0:
		foe.add_status("poison", mini(foe.get_status("poison"), card.status_amount("enemy_statuses", "poison", card.cond_poison_double, tier)))
		_trick("poison_swell", foe, { "delay": 0.1 })
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))
	if card.poison_triple > 0 and foe != null and foe.get_status("poison") > 0:
		foe.add_status("poison", mini(foe.get_status("poison") * 2, card.status_amount("enemy_statuses", "poison", card.poison_triple, tier)))
		_trick("poison_swell", foe, { "delay": 0.1 })
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))

	if card.keg_poison > 0:
		remake_keg_poison += card.status_amount("enemy_statuses", "poison", card.keg_poison, tier)

	if card.cond_reset_plus > 0 and cond_hit and not battle_over:
		var thrown_cards: Array = hand.duplicate()
		for one in hand:
			one.held = false
			retained.erase(one)
			discard_pile.append(one)
		hand.clear()
		kept_card = null
		pending_draw += thrown_cards.size() + card.cond_reset_plus - card.total_draw()
		_sly(thrown_cards)

	if card.cond_scatter_foes and cond_hit:
		for enemy in _living_enemies():
			if enemy.is_dead():
				continue
			var moved: bool = _swap_enemy_back(enemy) if randi() % 2 == 0 else _swap_enemy_forward(enemy)
			if not moved:
				moved = _swap_enemy_forward(enemy) or _swap_enemy_back(enemy)
		for enemy in moved_enemies:
			if _view_of(enemy) not in debuffed and not enemy.is_dead():
				debuffed.append(_view_of(enemy))



func _remake4_damage(attacker, target: Combatant, card: CardData, steps) -> float:
	if card == null or card.behind_hp_percent <= 0 or not (attacker is Merc) or not (target is Enemy):
		return 0.0
	var met: bool = _cond_met(card, attacker, target)
	var percent: int = card.behind_hp_boss_percent if (_boss_head(target) or target.is_leader) else card.behind_hp_percent
	var want: int = target.hp * percent / 100
	return _plus(steps, L.t("remake.calc.hp_percent", { "card": card.shown_name(), "n": percent }), want - attacker.card_value(card, card.damage), met)



func _remake4_after_play(card: CardData, user: Merc) -> void:
	if user == null:
		return
	if card.damage > 0:
		remake_self_behind.erase(user)

	if card.damage > 0 and card.cost == 0 and not card.cost_x and not battle_over:
		var draw:= 0
		for entry in _lasting_with("lasting_zero_draw", user):
			if remake_dance_used >= CardData.REMAKE_DANCE_MAX:
				break
			remake_dance_used += 1
			draw += entry["card"].lasting_zero_draw
		if draw > 0:
			_draw_cards(draw)

	var plus:= 0
	for entry in _lasting_with("lasting_poison_plus"):
		plus += entry["card"].lasting_poison_plus
	if plus > 0:
		for enemy in _living_enemies():
			if enemy.get_status("poison") > int(remake_poison_before.get(enemy, 0)):
				enemy.add_status("poison", plus)



func _remake4_on_discard(dropped: Array) -> void:
	if dropped.is_empty() or battle_over:
		return
	var draw:= 0
	for entry in _lasting_with("lasting_discard_draw"):
		for i in dropped.size():
			if remake_sense_used >= CardData.REMAKE_SENSE_MAX:
				break
			remake_sense_used += 1
			draw += entry["card"].lasting_discard_draw
	var who = acting_merc if acting_merc != null else dropped[0].owner
	if who is Merc:
		_remake4_rogue_ping(who)
	if draw <= 0:
		return
	if acting_merc != null:
		pending_draw += draw
	else:
		_draw_cards(draw)



func _remake4_rogue_ping(merc) -> void:
	if enemy_phase or not (merc is Merc) or not Remake.is_of(merc, "ならず者"):
		return
	for entry in _lasting_with("lasting_rogue_ping"):
		if remake_rogue_used >= CardData.REMAKE_ROGUE_MAX:
			return
		remake_rogue_used += 1

		_remake3_ping(entry["card"], cmr_amount(entry["card"], entry["owner"], "ならず者", entry["card"].lasting_rogue_ping))



func _remake4_keg_poison(enemy: Enemy) -> void:
	if remake_keg_poison <= 0 or enemy.is_dead():
		return
	enemy.add_status("poison", remake_keg_poison)
	_log(L.t("remake.log.keg_poison", { "enemy": enemy.display_name, "n": remake_keg_poison }))
	remake_keg_poison = 0







var remake5_turn_block:= 0

var remake5_trap_sprung:= false
var remake5_trap_hurt: Array = []

var remake5_keg_blew:= false
var remake5_keg_hurt: Array = []

var remake5_next_barrel:= 0

var remake5_works_cut:= 0

var remake5_works_used:= 0
var remake5_engine_twice_used:= false
var remake5_firing_again:= false

var remake5_chain_seen: Array = []



func _remake5_turn_start() -> void:
	remake5_turn_block = 0
	remake5_keg_blew = false
	remake5_keg_hurt = []
	remake5_works_used = 0
	remake5_engine_twice_used = false



func _remake5_turn_end() -> void:
	remake5_trap_sprung = false
	remake5_trap_hurt = []
	if fences.is_empty():
		return
	for entry in _lasting_with("lasting_fort_block"):
		var card: CardData = entry["card"]
		var owner: Merc = entry["owner"]
		for merc in _living_mercs():
			_give_block(card, merc, _block_amount(owner, owner.card_value(card, card.lasting_fort_block), card, null, merc, "lasting_fort_block"))
		_log(L.t("remake.log.fort_block", { "card": card.shown_name(), "n": owner.card_value(card, card.lasting_fort_block) }))



func _remake5_on_block(card: CardData, who: Merc, amount: int) -> void:
	if not enemy_phase:
		remake5_turn_block += amount
	if card != null and card.fence_keep_block and not fences.is_empty():
		who.kept_block += amount



func _remake5_damage(attacker, _target: Combatant, card: CardData, steps) -> float:
	if card == null or card.turn_block_cap <= 0 or not (attacker is Merc):
		return 0.0
	var add: int = mini(remake5_turn_block / 2, attacker.card_value(card, card.turn_block_cap))
	return _plus(steps, L.t("remake.calc.turn_block", { "card": card.shown_name() }), add, add > 0)



func _remake5_mid(card: CardData, user: Merc, target: Enemy, cond_hit: bool, results: Array, _guarded: Array, rallied: Array, debuffed: Array) -> void:
	if user.is_dead():
		return
	var foe: Enemy = target if target != null and not target.is_dead() else null

	if card.fence_strike_cap > 0 and foe != null:
		var total:= 0
		for fence in fences:
			total += int(fence["hp"])
		total = mini(total, user.card_value(card, card.fence_strike_cap))
		if total > 0:
			var had_guard: bool = foe.block + foe.armor > 0
			results.append(_hit_result(foe, _attack(user, foe, total, _card_reach(card, user), _ignores_block(card, user), card), had_guard))

	if card.cond_pass_damage > 0 and cond_hit and not remake_pass.is_empty() and remake_pass[-1]["from"] == user:
		remake_pass[-1]["damage"] = user.card_value(card, card.cond_pass_damage)

	if (card.fence_break_pass > 0 or card.fence_break_blast) and not fences.is_empty():
		var torn: Dictionary = fences.pop_front()
		broken_fences.append(torn)
		var left: int = int(torn["hp"])
		_log(L.t("remake.log.fence_torn", { "card": card.shown_name(), "n": left }))
		if card.fence_break_pass > 0 and left > 0:
			remake_pass.append({ "from": user, "card": card.shown_name(), "with": card.pass_with, "hits": 0,
				"damage": mini(left, user.card_value(card, card.fence_break_pass)), "shield": 0, "behind": 0, "enemy": null, "statuses": {}, "hit_statuses": {} })
			rallied.append(merc_views[user])
		if card.fence_break_blast and left / 2 > 0:
			for enemy in _living_enemies():

				_work_hit(user, enemy, left / 2, POWDER_TIMES, POWDER_TIMES)
				if _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))

	var shots: int = card.cond_fire_engines if cond_hit and card.cond_fire_engines > 0 else card.fire_engines
	if shots > 0:
		_remake5_fire(shots)

	if card.cond_fence_heal > 0 and cond_hit:
		var add:= _work_number(card, user, card.cond_fence_heal)
		for fence in fences:
			fence["max_hp"] += add
			fence["hp"] += add

	if card.spring_all_draw > 0 or card.spring_all:
		_trap_sync()
		var sprung:= 0
		for enemy in _living_enemies():
			if enemy.is_dead() or enemy.traps.is_empty():
				continue
			sprung += enemy.traps.size()
			_spring_traps(enemy, false)
		pending_draw += mini(sprung, card.spring_all_draw)

	if card.cond_trap_trigger and cond_hit and foe != null and not foe.is_dead():
		_spring_traps(foe, false)


	if card.trap_trigger_double and (card.cond == "" or cond_hit) and foe != null and not foe.is_dead() and not foe.traps.is_empty():
		for trap in foe.traps:
			trap["damage"] = int(trap["damage"]) * 2
			for id in trap["statuses"]:
				trap["statuses"][id] = int(trap["statuses"][id]) * 2
		_spring_traps(foe, false)

	if card.cond_extra_traps > 0 and cond_hit:
		for enemy in _work_spots(card.cond_extra_traps, "trap"):
			if enemy != null and not enemy.is_dead():
				_set_trap(enemy, card, user)
	if card.cond_extra_barrels > 0 and cond_hit:
		for enemy in _work_spots(card.cond_extra_barrels, "barrel", user):
			if enemy != null and not enemy.is_dead():
				_set_barrel(enemy, card, user)

	if card.chain_detonate_bonus > 0:
		var kegs: Array = _living_enemies().filter(func(enemy): return not enemy.barrel.is_empty())
		if kegs.size() >= 2:
			for enemy in kegs:
				enemy.barrel["damage"] = int(enemy.barrel["damage"]) + _work_number(card, user, card.chain_detonate_bonus)
		_detonate(99)

	if card.cond_detonate_all and cond_hit:
		_detonate(99, foe)

	if card.allies_next_attack > 0:
		for merc in _living_mercs():
			remake_next_attack[merc] = int(remake_next_attack.get(merc, 0)) + card.allies_next_attack
			rallied.append(merc_views[merc])

	if card.self_hp_percent > 0 and not user.is_dead() and user.perk_stat("fire_safe") <= 0:
		var loss: int = user.max_hp * card.self_hp_percent / 100
		user.hp = maxi(user.hp - loss, 1)
		_log(L.t("remake.log.self_hp", { "name": MercTypes.shown_name(user.display_name), "n": loss }))

	if card.next_barrel_plus > 0:
		remake5_next_barrel += user.card_value(card, card.next_barrel_plus)
	if card.next_works_cut > 0:
		remake5_works_cut += card.next_works_cut



func _remake5_fire(count: int) -> void:
	var order: Array = []
	for i in engines.size():
		if engines[i]["loaded"]:
			order.append(engines[i])
	for i in engines.size():
		if not engines[i]["loaded"]:
			order.append(engines[i])
	for engine in order.slice(0, count):
		if battle_over:
			break
		var at: int = engines.find(engine)
		if at >= 0:
			fire_siege(at, null, true)



func _remake5_after_play(card: CardData, user: Merc) -> void:
	if user == null:
		return
	var works: bool = card.works_card()
	if works and remake5_works_cut > 0 and card.next_works_cut <= 0:
		remake5_works_cut = 0

	if card.works_card_cut > 0:
		var best: CardInstance = null
		for one in hand:
			if one.data != null and one.data.works_card() and card_cost(one) > 0 and (best == null or card_cost(one) > card_cost(best)):
				best = one
		if best != null:
			remake_card_cut[best] = int(remake_card_cut.get(best, 0)) + card.works_card_cut


	if works and not battle_over:
		if cmr_works_engine_due and not engines.is_empty():

			var works_engine: Dictionary = siege_touched if not siege_touched.is_empty() and engines.has(siege_touched) else engines[-1]
			works_engine["stage"] = mini(int(works_engine["stage"]) + 1, SIEGE_MAX_STAGE)
			cmr_works_engine_done = true
		if cmr_works_draw > 0:
			_draw_cards(cmr_works_draw)
	cmr_works_plus = 0
	cmr_works_draw = 0
	cmr_works_engine_due = false

	if card.lasting_death_chain > 0:
		for enemy in enemies:
			if enemy.is_dead() and enemy not in remake5_chain_seen:
				remake5_chain_seen.append(enemy)



func _remake5_cost_cut(card: CardData) -> int:
	if remake5_works_cut <= 0 or card == null or card.cost_x or not card.works_card():
		return 0
	return remake5_works_cut



func _remake5_trap_extras(trap: Dictionary, enemy: Enemy, card: CardData, user: Merc) -> void:
	if card.trap_armor_break:
		trap["armor_mult"] = EnemyTypes.ARMOR_BREAK_MULTIPLIER
	if card.trap_front_blast > 0:
		trap["front_blast"] = _work_number(card, user, card.trap_front_blast)
	if (card.cond_trap_bow_aim > 0 or not card.cond_trap_statuses.is_empty()) and _cond_met(card, user, enemy):
		if card.cond_trap_bow_aim > 0:
			trap["bow_aim"] = card.cond_trap_bow_aim
		for id in card.cond_trap_statuses:
			trap["statuses"][id] = int(trap["statuses"].get(id, 0)) + maxi(roundi(card.st("cond_trap_statuses", id, user.card_tier()) * (100 + place_boost) / 100.0), 1)



func _remake5_trap_sprung(enemy: Enemy) -> void:
	remake5_trap_sprung = true
	if enemy not in remake5_trap_hurt:
		remake5_trap_hurt.append(enemy)



func _remake5_trap_effects(trap: Dictionary, notes: PackedStringArray) -> void:
	var blast: int = int(trap.get("front_blast", 0))
	if blast > 0:
		for victim in _living_enemies().slice(0, 2):

			_work_hit(trap["owner"], victim, blast, POWDER_TIMES, POWDER_TIMES, trap.get("card"))
		notes.append(L.t("remake.work.trap_front_blast", { "n": blast }))
	var aim: int = int(trap.get("bow_aim", 0))
	if aim > 0:
		for merc in _living_mercs():
			if merc.line() == BOW_LINE:
				merc.add_status("aim", aim)
		notes.append(L.t("remake.log.bow_aim", { "n": aim }))



func _remake5_trap_again(enemy: Enemy, sprung: Array) -> void:
	if enemy.is_dead() or _lasting_with("lasting_trap_twice").is_empty():
		return
	for trap in sprung:
		if trap.get("again", false):
			continue
		var copy: Dictionary = trap.duplicate(true)
		copy["again"] = true
		enemy.traps.append(copy)



func _remake5_keg_times() -> int:
	return 2 if not _lasting_with("lasting_keg_double").is_empty() else 1



func _remake5_on_blast(victims: Array) -> void:
	remake5_keg_blew = true
	for victim in victims:
		if victim[0] not in remake5_keg_hurt:
			remake5_keg_hurt.append(victim[0])



func _remake5_take_barrel_plus() -> int:
	var plus: int = remake5_next_barrel
	remake5_next_barrel = 0
	return plus



func _remake5_net(enemy: Enemy) -> void:
	if battle_over or enemy.is_dead():
		return
	for entry in _lasting_with("lasting_net_trap"):
		var card: CardData = entry["card"]
		var owner: Merc = entry["owner"]
		while enemy.traps.size() >= TRAP_LIMIT:
			enemy.traps.pop_front()
		enemy.traps.append({ "damage": owner.card_value(card, card.lasting_net_trap), "statuses": {}, "flinch": false, "push": false, "owner": owner, "card": card,
			"name": card.shown_name(), "vulnerable": 0, "draw": 0 })



func _remake5_chain() -> void:
	var chain:= _lasting_with("lasting_death_chain")
	if chain.is_empty():
		return
	var changed:= true
	while changed:
		changed = false
		for enemy in enemies.duplicate():
			if not enemy.is_dead() or enemy in remake5_chain_seen:
				continue
			remake5_chain_seen.append(enemy)
			changed = true

			for near in keg_sides(enemy):
				if near == null or near.hostage:
					continue
				for entry in chain:
					var dealt:= _work_hit(entry["owner"], near, entry["card"].lasting_death_chain, 1.0, 1.0, entry["card"])
					_log(L.t("remake.log.death_chain", { "card": entry["card"].shown_name(), "enemy": near.display_name, "n": dealt }))



func _remake5_engine_again(index: int, target: Enemy) -> void:
	if remake5_firing_again or remake5_engine_twice_used or battle_over or index < 0 or index >= engines.size():
		return
	if _lasting_with("lasting_engine_twice").is_empty():
		return
	remake5_engine_twice_used = true
	remake5_firing_again = true
	var engine: Dictionary = engines[index]
	var loaded: bool = engine["loaded"]
	var wait: int = engine["wait"]
	_log(L.t("remake.log.engine_again", { "engine": siege_name(engine["kind"]) }))
	fire_siege(index, target if target != null and not target.is_dead() else null, true)
	engine["loaded"] = loaded
	engine["wait"] = wait
	remake5_firing_again = false











func _use_fit_314(card: CardData, user: Merc) -> void:
	if user == null or user.is_dead():
		return
	if card.heal_percent > 0 and not user.undead and user.hp < user.max_hp:
		var amount: int = user.healed(ceili(user.max_hp * card.heal_percent / 100.0))
		user.hp = mini(user.hp + amount, user.max_hp)
	if not card.self_cure.is_empty():
		var ids: Array = Fittings.BAD_STATUSES + [DAZE] if "all" in card.self_cure else card.self_cure
		for id in ids:
			if user.get_status(id) > 0:
				user.statuses.erase(id)








var path_poison_cut:= 0

var path_miasma_used:= 0

var path_contagion_seen: Array = []



static func _path_poisons(card: CardData) -> bool:
	return card != null and (_remake4_poisons(card) or card.poisoned_poison > 0 or card.poison_level_cap > 0 or card.lasting_end_poison_all > 0)



func _path_poison_cost_cut(card: CardData) -> int:
	if path_poison_cut <= 0 or card == null or card.cost_x or not _path_poisons(card):
		return 0
	return path_poison_cut



func _path_mid(card: CardData, user: Merc, target: Enemy, _cond_hit: bool, debuffed: Array) -> void:
	if user == null or user.is_dead():
		return
	_path_mid_328(card, user)
	_path_mid_336(card, user)
	_path_mid_339(card, user, target, debuffed)
	_path_mid_343(card, user, target, debuffed)
	var foe: Enemy = target if target != null and not target.is_dead() else null
	var tier: int = user.tier

	if card.halve_poison and card.target_all:
		for enemy in _living_enemies():
			var left: int = enemy.get_status("poison") / 2
			if left > 0:
				enemy.statuses["poison"] = left
			else:
				enemy.statuses.erase("poison")

	if card.next_poison_cut > 0:
		path_poison_cut += card.next_poison_cut

	if card.poison_level_cap > 0:
		var top:= 0
		for enemy in _living_enemies():
			top = maxi(top, enemy.get_status("poison"))
		var cap: int = card.status_amount("enemy_statuses", "poison", card.poison_level_cap, tier)
		for enemy in _living_enemies():
			var add: int = mini(top - enemy.get_status("poison"), cap)
			if add > 0:
				enemy.add_status("poison", add)
				if _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))

	if card.poisoned_poison > 0:
		var amount: int = card.status_amount("enemy_statuses", "poison", card.poisoned_poison, tier) + _poison_bonus(user)
		for enemy in _living_enemies():
			if enemy.get_status("poison") > 0:
				enemy.add_status("poison", amount)
				if _view_of(enemy) not in debuffed:
					debuffed.append(_view_of(enemy))

	if card.per_poisoned_draw > 0:
		pending_draw += mini(_living_enemies().filter(func(one): return one.get_status("poison") > 0).size(), card.per_poisoned_draw)

	if card.poison_execute > 0 and foe != null and not (_boss_head(foe) or foe.is_leader):
		var venom: int = foe.get_status("poison")
		if venom > 0 and venom * 100 >= foe.hp * card.poison_execute:

			foe.lose_hp(foe.hp)
			if foe.is_dead():
				_log(L.t("pr.log.poison_execute", { "card": card.shown_name(), "enemy": foe.display_name }))
			if _view_of(foe) not in debuffed:
				debuffed.append(_view_of(foe))



func _path_after_play(card: CardData, user: Merc) -> void:
	if user == null:
		return
	_path_after_play_328(card, user)
	_path_after_play_336(card, user)
	_path_after_play_339(card, user)
	if path_poison_cut > 0 and card.next_poison_cut <= 0 and _path_poisons(card) and not card.cost_x:
		path_poison_cut = 0

	if card.lasting_contagion > 0:
		for enemy in enemies:
			if enemy.is_dead() and enemy not in path_contagion_seen:
				path_contagion_seen.append(enemy)



func _path_damage(attacker, target, card: CardData, steps) -> int:
	if card == null or not (attacker is Merc):
		return 0
	var amount:= 0
	if card.hidden_damage > 0:
		amount += _plus(steps, L.t("pr.calc.hidden", { "card": card.shown_name() }), attacker.card_value(card, card.hidden_damage), attacker.get_status("hide") > 0, L.t("pr.calc.while_hidden"))

	if card.bare_damage > 0 and target is Enemy:
		amount += _plus(steps, L.t("pr.calc.bare", { "card": card.shown_name() }), attacker.card_value(card, card.bare_damage), _path_bare(target), L.t("pr.calc.while_bare"))

	if card.parry_strike:
		amount += _plus(steps, L.t("pr.calc.parry_strike", { "card": card.shown_name() }), attacker.get_status("parrying"), attacker.get_status("parrying") > 0, L.t("pr.calc.while_parry"))
	amount += _path_damage_336(attacker, target, card, steps)
	amount += _path_damage_339(attacker, target, card, steps)
	amount += _path_damage_343(attacker, target, card, steps)
	return amount



func _path_times(attacker, card: CardData, steps) -> float:
	if not (attacker is Merc):
		return 1.0

	if path_berserk.has(attacker):
		return _times(steps, L.t("pr.calc.berserk"), float(path_berserk[attacker]["times"]), true, "", "berserk")
	if card == null or card.damage <= 0:
		return 1.0
	var hunters: Array = _lasting_with("lasting_hidden_double", attacker)
	if hunters.is_empty():
		return 1.0
	return _times(steps, hunters[0]["card"].shown_name(), 2.0, attacker.get_status("hide") > 0, L.t("pr.calc.while_hidden"))



func _path_on_hit(enemy: Enemy) -> void:
	if enemy == null or enemy.is_dead():
		return
	_path_hit_extra(enemy)
	_path_hit_343(enemy)
	if enemy.get_status("poison") <= 0:
		return
	for entry in _lasting_with("lasting_miasma"):
		if path_miasma_used >= CardData.PATH_MIASMA_MAX:
			break
		path_miasma_used += 1
		var amount: int = entry["card"].status_amount("enemy_statuses", "poison", entry["card"].lasting_miasma, entry["owner"].tier)
		for other in _living_enemies():
			if other != enemy:
				other.add_status("poison", amount)
		_lfx(entry["card"], entry["owner"], _living_enemies(), { "src": enemy })



func _path_contagion() -> void:
	var spreaders: Array = _lasting_with("lasting_contagion")
	if spreaders.is_empty():
		return
	var fallen: Array = []
	for enemy in enemies:
		if enemy.is_dead() and enemy not in path_contagion_seen:
			path_contagion_seen.append(enemy)
			fallen.append(enemy)
	for enemy in fallen:
		var venom: int = enemy.get_status("poison")
		if venom <= 0:
			continue
		for entry in spreaders:
			var amount: int = venom * entry["card"].lasting_contagion / 100
			if amount <= 0:
				continue
			for other in _living_enemies():
				other.add_status("poison", amount)
			_log(L.t("pr.log.contagion", { "card": entry["card"].shown_name(), "enemy": enemy.display_name, "n": amount }))
			_lfx(entry["card"], entry["owner"], _living_enemies(), { "src": enemy })



func _path_venom_cloak(merc: Merc, enemy: Enemy) -> void:
	if merc == null or enemy == null or enemy.is_dead():
		return
	for entry in _lasting_with("lasting_venom_cloak", merc):
		var amount: int = entry["card"].status_amount("enemy_statuses", "poison", entry["card"].lasting_venom_cloak, merc.card_tier())
		enemy.add_status("poison", amount)
		_log(L.t("pr.log.venom_cloak", { "card": entry["card"].shown_name(), "enemy": enemy.display_name, "n": amount }))
		_lfx(entry["card"], merc, [enemy])



func _path_cloak_cover(enemy: Enemy, action: Dictionary, target) -> void:
	if not (target is Merc) or not (action.has("damage") or action.has("damage_all")) or action.has("damage_all"):
		return
	var living:= _living_mercs()
	if living.is_empty():
		return
	var meant: Merc = living[mini(enemy.target_position, living.size() - 1)]
	if meant != target and meant.get_status("hide") > 0:
		_path_venom_cloak(meant, enemy)



func _path_turn_end() -> void:
	_path_turn_end_336()
	_path_turn_end_339()
	_path_turn_end_343()
	_path_berserk_clamp()
	for entry in _lasting_live():
		var card: CardData = entry["card"]
		if card.lasting_end_weak_poisoned <= 0 and card.lasting_end_poison_poisoned <= 0:
			continue
		var hit:= 0
		for enemy in _living_enemies():
			if enemy.get_status("poison") <= 0:
				continue
			hit += 1
			if card.lasting_end_weak_poisoned > 0:
				enemy.add_status("weak", card.lasting_end_weak_poisoned)
			if card.lasting_end_poison_poisoned > 0:
				enemy.add_status("poison", card.lasting_end_poison_poisoned)
		if hit > 0:
			_log(L.t("pr.log.end_veil", { "card": card.shown_name(), "n": hit }))
			_lfx(card, entry["owner"], _living_enemies().filter(func(one): return one.get_status("poison") > 0))










var path_sim_bare:= {}

var path_sim_parry:= {}
var path_sim_on:= false

var path_halved: Array = []
var path_parry_keep: Array = []

var path_dull_used:= 0
var path_knock_used:= 0

var path_berserk:= {}



func _path_bare(enemy) -> bool:
	if enemy == null or not (enemy is Enemy):
		return false
	if path_sim_bare.has(enemy):
		return path_sim_bare[enemy]
	return enemy.block <= 0 and enemy.armor <= 0



func _path_parry_of(merc) -> int:
	if not (merc is Merc):
		return 0
	if path_sim_on:
		return int(path_sim_parry.get(merc, 0))
	return merc.get_status("parrying")



func _path_parry_kept(merc) -> bool:
	return merc in path_parry_keep or not _lasting_with("lasting_parry_keep", merc).is_empty()



func _path_parry_hit(attacker: Combatant, target: Combatant) -> void:
	if not (target is Merc and attacker is Enemy) or target.get_status("parrying") <= 0:
		return
	var back: int = target.get_status("parrying")
	LastingFx.on_parry(self, target, attacker)
	if not _path_parry_kept(target):
		target.statuses.erase("parrying")

	if target.perk_stat("parry_draw") > 0 and int(parry_lore_used.get(target, 0)) < target.perk_stat("parry_draw"):
		parry_lore_used[target] = int(parry_lore_used.get(target, 0)) + 1
		next_draw_bonus += 1
	if target.perk_stat("parry_regain") > 0:
		target.add_status("parrying", target.perk_stat("parry_regain"))
	if attacker.is_dead():
		return
	var returned: int = attacker.take_damage(back)
	_log(L.t("pr.log.parry", { "name": MercTypes.shown_name(target.display_name), "enemy": attacker.display_name, "n": returned }))
	if Effects.enabled and fx != null and enemies.has(attacker):

		fx.float_text(_view_of(attacker).body.get_global_rect().get_center() - Vector2(0, 20), str(returned), Effects.PARRY_COLOR if Effects.card_fx else WORK_HIT_COLOR, 24)
		_trick("parry", target, { "to": attacker })



func _path_proxy(target: Merc, living: Array) -> Merc:
	if target == null or target not in living:
		return target

	if necro_guardian != null and necro_guardian in living and DeadBand.is_necromancer(target):
		return necro_guardian
	for entry in _lasting_with("lasting_proxy_vow"):
		var owner: Merc = entry["owner"]
		if owner != target and owner in living and owner.block > 0 and absi(living.find(owner) - living.find(target)) == 1:
			return owner
	return target




func _path_knock_check(enemy: Enemy) -> void:
	if enemy == null or enemy.is_dead() or enemy.get_status("knock") < CardData.KNOCK_LIMIT:
		return
	if _boss_head(enemy):
		enemy.statuses.erase("knock")
		var lost: int = enemy.lose_hp(ceili(enemy.max_hp * CardData.KNOCK_BOSS_PERCENT / 100.0))
		_log(L.t("pr.log.knock_boss", { "enemy": enemy.display_name, "n": lost }))
		if Effects.enabled and fx != null and enemies.has(enemy):
			fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 46), "-%d" % lost, Status.INFO["knock"]["color"].lightened(0.3), 26)
	elif _stun_enemy(enemy):
		enemy.statuses.erase("knock")
		_log(L.t("pr.log.knock_stun", { "enemy": enemy.display_name }))
		if Effects.enabled and fx != null and enemies.has(enemy):
			fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 46), L.t("pr.fx.knock_stun"), Status.INFO["knock"]["color"].lightened(0.3), 26)
	else:
		enemy.statuses["knock"] = CardData.KNOCK_LIMIT



func _path_hit_extra(enemy: Enemy) -> void:
	for entry in _lasting_with("lasting_hit_dull"):
		if path_dull_used >= CardData.PATH_DULL_MAX:
			break
		path_dull_used += 1
		enemy.add_status("dull", entry["card"].lasting_hit_dull)
		_lfx(entry["card"], entry["owner"], [enemy])
	if enemy.get_status("knock") > 0:
		for entry in _lasting_with("lasting_knock_hit"):
			if path_knock_used >= CardData.PATH_KNOCK_MAX or enemy.is_dead():
				break
			path_knock_used += 1
			enemy.add_status("knock", entry["card"].lasting_knock_hit)
			_lfx(entry["card"], entry["owner"], [enemy], { "n": enemy.get_status("knock") })



func _path_on_target(card: CardData, user: Merc, enemy: Enemy, block_before: int, armor_before: int, _knock_before: int, was_alive: bool, executed: bool, debuffed: Array) -> void:
	if card.break_stun and not executed and not enemy.is_dead() and ((block_before > 0 and enemy.block <= 0) or (armor_before > 0 and enemy.armor <= 0)):
		if _stun_enemy(enemy):
			_log(L.t("pr.log.break_stun", { "card": card.shown_name(), "enemy": enemy.display_name }))
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))

	var cut_block: int = maxi(block_before - enemy.block, 0)
	var cut_armor: int = maxi(armor_before - enemy.armor, 0)
	if card.break_dull_per > 0 and not enemy.is_dead() and (cut_block + cut_armor) / card.break_dull_per > 0:
		enemy.add_status("dull", (cut_block + cut_armor) / card.break_dull_per)
		if _view_of(enemy) not in debuffed:
			debuffed.append(_view_of(enemy))
	if card.strip_armor_keep > 0 and not user.is_dead() and cut_armor * card.strip_armor_keep / 100 > 0:
		_strip_armor_gain(user, cut_armor * card.strip_armor_keep / 100, card)
	if card.kill_heal > 0 and was_alive and enemy.is_dead() and not user.is_dead() and not user.undead:
		user.hp = mini(user.hp + user.healed(card.kill_heal), user.max_hp)
		_log(L.t("pr.log.kill_heal", { "name": MercTypes.shown_name(user.display_name), "card": card.shown_name(), "n": card.kill_heal }))

	if was_alive and enemy.is_dead() and not enemy.fled:
		_path_kill_card_339(card, user)
		_path_kill_card_396(card, user)




func _strip_armor_gain(user: Merc, amount: int, card: CardData) -> void:
	user.armor += amount
	full_armor[user] = int(full_armor.get(user, 0)) + amount
	user.battle_armor_top += amount
	_log(L.t("pr.log.strip_keep", { "name": MercTypes.shown_name(user.display_name), "card": card.shown_name(), "n": amount }))
	if Effects.enabled and fx != null and merc_views.has(user):
		fx.float_text(merc_views[user].body.get_global_rect().get_center() - Vector2(0, 30), "+%d" % amount, Color(0.75, 0.8, 0.9), 22)



func _path_mid_328(card: CardData, user: Merc) -> void:
	if card.next_self_attack > 0:
		remake_next_attack[user] = int(remake_next_attack.get(user, 0)) + card.next_self_attack
	if card.parry_keep and user not in path_parry_keep:
		path_parry_keep.append(user)
	if card.challenge:
		decoy = user
		if user not in path_halved:
			path_halved.append(user)
		_log(L.t("pr.log.challenge", { "name": MercTypes.shown_name(user.display_name) }))
	if card.berserk_turns > 0:
		for id in Merc.RESOLVE_BLOCKS:
			user.statuses.erase(id)
		user.statuses["berserk"] = card.berserk_turns
		path_berserk[user] = { "times": 1.0 + card.berserk_percent / 100.0, "cap": user.block }
		_log(L.t("pr.log.berserk", { "name": MercTypes.shown_name(user.display_name), "t": card.berserk_turns }))



func _path_ally(card: CardData, user: Merc, ally: Merc, rallied: Array) -> void:
	_path_ally_336(card, user, ally)
	if not card.cut_in_front or user == null or user.is_dead() or ally == null or ally == user or ally.is_dead():
		return
	var living:= _living_mercs()
	if living.find(user) == living.find(ally) - 1:
		return
	var moved_views:= []
	var old_x:= []
	for one in mercs:
		moved_views.append(merc_views[one])
		old_x.append(merc_views[one].global_position.x)
	mercs.erase(user)
	mercs.insert(mercs.find(ally), user)
	_sync_party()
	if user not in moved_this_turn:
		moved_this_turn.append(user)
	_remake2_moved(user)
	_refresh_gear_armor()
	if merc_views.has(user):
		rallied.append(merc_views[user])
	_log(L.t("pr.log.cut_in_front", { "name": MercTypes.shown_name(user.display_name), "ally": MercTypes.shown_name(ally.display_name) }))
	if Effects.enabled:
		_animate_swap.call_deferred(moved_views, old_x)



func _path_after_play_328(card: CardData, _user: Merc) -> void:
	if card.damage > 0 or card.block_strike > 0:
		for entry in _lasting_with("lasting_attack_parry"):
			entry["owner"].add_status("parrying", entry["card"].lasting_attack_parry)
			_lfx(entry["card"], entry["owner"], [_user])
	_path_berserk_clamp()



func _path_berserk_clamp() -> void:
	for merc in path_berserk.keys():
		if merc.is_dead():
			path_berserk.erase(merc)
			continue
		merc.block = mini(merc.block, int(path_berserk[merc]["cap"]))
		path_berserk[merc]["cap"] = merc.block



func _path_turn_start() -> void:
	path_dull_used = 0
	path_knock_used = 0
	for merc in path_berserk.keys():
		var left: int = merc.get_status("berserk") - 1
		if left > 0 and not merc.is_dead():
			merc.statuses["berserk"] = left
			continue
		path_berserk.erase(merc)
		merc.statuses.erase("berserk")
		if not merc.is_dead():

			merc.statuses[DAZE] = 1
			_log(L.t("pr.log.berserk_end", { "name": MercTypes.shown_name(merc.display_name) }))
	for entry in _lasting_with("lasting_turn_block_self"):
		var owner: Merc = entry["owner"]
		owner.block += entry["card"].lasting_turn_block_self
		Tally.give_block(owner, owner, entry["card"].lasting_turn_block_self)
		_lasting_note(entry["card"], "block", entry["card"].lasting_turn_block_self)
		_lfx(entry["card"], owner, [owner], { "block": entry["card"].lasting_turn_block_self })
	_path_berserk_clamp()
	_path_turn_start_336()
	_path_turn_start_339()
	_path_turn_start_343()









var path_charge_now:= {}
var path_charge_from:= {}

var path_charge_plus:= 0

var path_pair: Array = []

var path_meet:= {}
var path_meet_hit: Array = []

var path_forest_used:= 0
var path_first_other_used:= false
var path_half_done: Array = []
var path_rise_info: Array = []




func _path_charge_count(user: Merc, card: CardData = null) -> int:
	if user == null:
		return 0
	var moves: int = maxi(_living_mercs().find(user), 0)
	if card != null and card.forward_steps > 0:
		moves = mini(card.forward_steps, path_move_room(user, true))

	var steps: int = moves + user.get_status("runup") + path_charge_plus + user.perk_stat("charge_plus")
	if not _lasting_with("lasting_charge_double", user).is_empty():
		steps *= 2
	return steps



func _path_charge_steps(user, card: CardData = null) -> int:
	if not (user is Merc):
		return 0
	if path_charge_now.has(user):
		return int(path_charge_now[user])
	return _path_charge_count(user, card)



func path_move_now_line(card: CardData, user: Merc) -> String:
	if card == null or user == null or user.is_dead() or not _living_mercs().has(user):
		return ""
	var parts: PackedStringArray = []
	if card.forward_steps > 0:
		var room: int = path_move_room(user, true)
		parts.append(L.t("pr.ui.now_forward", { "n": mini(card.forward_steps, room) }))
		parts.append(L.t("pr.ui.now_full") if room >= card.forward_steps else L.t("pr.ui.now_short", { "n": card.forward_steps }))
	elif card.charge:
		parts.append(L.t("pr.ui.now_charge", { "n": _path_charge_count(user) }))
	if card.back_steps > 0:
		var room_back: int = path_move_room(user, false)
		parts.append(L.t("pr.ui.now_back", { "n": mini(card.back_steps, room_back) }))
		parts.append(L.t("pr.ui.now_full") if room_back >= card.back_steps else L.t("pr.ui.now_short", { "n": card.back_steps }))
	if parts.is_empty():
		return ""
	var line: String = L.t("pr.ui.now_head") + "".join(parts)
	if card.damage > 0:
		line += L.t("pr.ui.now_damage", { "n": _attack_damage(user, null, _card_base_damage(card, user), -1, 0, card) })
	return line



func _path_before_move(card: CardData, user: Merc) -> void:
	if user == null or user.is_dead():
		return
	_path_before_move_339(card, user)

	if card.forward_steps > 0:
		path_charge_now[user] = _path_charge_count(user, card)
		path_charge_from[user] = _living_mercs().find(user)
		var moves: int = mini(card.forward_steps, path_move_room(user, true))
		user.statuses.erase("runup")
		path_charge_plus = 0
		for i in moves:
			var living:= _living_mercs()
			var at:= living.find(user)
			if at <= 0:
				break
			_swap_two(user, living[at - 1])
		_log(L.t("pr.log.forward", { "name": MercTypes.shown_name(user.display_name), "n": moves }))
		if user.perk_stat("charge_block") > 0 and int(path_charge_now[user]) > 0:
			user.block += user.perk_stat("charge_block") * int(path_charge_now[user])
	elif card.charge:
		path_charge_now[user] = _path_charge_count(user)
		path_charge_from[user] = _living_mercs().find(user)
		user.statuses.erase("runup")
		path_charge_plus = 0
		_move_merc(user, true)
		_log(L.t("pr.log.charge", { "name": MercTypes.shown_name(user.display_name), "n": path_charge_now[user] }))

		if user.perk_stat("charge_block") > 0 and int(path_charge_now[user]) > 0:
			user.block += user.perk_stat("charge_block") * int(path_charge_now[user])
	elif card.pass_ally_block > 0:
		var living:= _living_mercs()
		var amount: int = user.card_value(card, card.pass_ally_block)
		for i in maxi(living.find(user), 0):
			living[i].block += amount
			Tally.give_block(user, living[i], amount)



func _path_targets(card: CardData, user: Merc, target: Enemy, targets: Array, real: bool = true) -> Array[Enemy]:
	var out: Array[Enemy] = []
	out.assign(targets)
	if user == null:
		return out
	if card.charge_all_at > 0 and _path_charge_steps(user) >= card.charge_all_at:
		out.assign(_living_enemies())
	elif card.charge_two_at > 0 and _path_charge_steps(user) >= card.charge_two_at:
		out.assign(_reachable_enemies(2))
	elif card.charge_per_foe:
		out.assign(_reachable_enemies(maxi(_path_charge_steps(user), 1)))
	elif card.ready_target:
		out.clear()
		for enemy in _living_enemies():
			if enemy.winding() or enemy.pinned:
				out.append(enemy)
				break
	elif card.swap_pair and target != null and not target.is_dead():
		var partner: Enemy = _living_neighbor(target, 1)
		if partner == null:
			partner = _living_neighbor(target, -1)
		if partner != null:
			out.assign([target, partner])
			if real:
				path_pair = [target, partner]
	return out



func _path_follow_hits(card: CardData, user: Merc, reach: int, results: Array, debuffed: Array, hit_sound: String) -> String:
	if user == null:
		return hit_sound

	if card.moved_extra_damage > 0 and not user.is_dead():
		for enemy in _living_enemies():
			if enemy not in moved_enemies or enemy.is_dead():
				continue
			var had_guard: bool = enemy.block + enemy.armor > 0

			var hit_view = _view_of(enemy)
			current_hit = 1 if results.any(func(one): return one["view"] == hit_view) else 0
			var dealt:= _attack(user, enemy, user.card_value(card, card.moved_extra_damage), reach, _ignores_block(card, user), card)
			current_hit = 0
			results.append(_hit_result(enemy, dealt, had_guard))
			hit_sound = _stronger_hit_sound(hit_sound, _hit_sound(enemy, dealt, _card_sound(card)))

	if card.charge_swap_at > 0 and _path_charge_steps(user) >= card.charge_swap_at:
		var living:= _living_enemies()
		if living.size() >= 2:
			var front: Enemy = living[0]
			var rear: Enemy = living[-1]
			if _move_enemy(rear, true, false):
				_move_enemy(front, false, false)
				for one in [front, rear]:
					if _view_of(one) not in debuffed:
						debuffed.append(_view_of(one))
				_log(L.t("pr.log.split_line", { "a": front.display_name, "b": rear.display_name }))

	if card.swap_pair and path_pair.size() == 2:
		var a: Enemy = path_pair[0]
		var b: Enemy = path_pair[1]
		if not a.is_dead() and not b.is_dead():
			var line:= _line_enemies()
			_swap_enemy_back(a if line.find(a) < line.find(b) else b)
		path_pair = []

	if card.charge_dodge_per > 0 and not user.is_dead():
		var dodges: int = _path_charge_steps(user, card) / card.charge_dodge_per
		if dodges > 0:
			user.add_status("dodge", dodges)

	if card.charge_return and path_charge_from.has(user) and not user.is_dead():
		_path_step_back(user, int(path_charge_from[user]) - _living_mercs().find(user))
	if card.back_steps > 0 and not user.is_dead():
		_path_step_back(user, card.back_steps)
	path_charge_now.erase(user)
	path_charge_from.erase(user)
	return hit_sound



func _path_step_back(user: Merc, count: int) -> void:
	for i in maxi(count, 0):
		var living:= _living_mercs()
		var at:= living.find(user)
		if at < 0 or at + 1 >= living.size():
			return
		_swap_two(user, living[at + 1])



func _path_preview_follow(card: CardData, user: Merc, foes: Dictionary, preview: Dictionary) -> void:
	if card.moved_extra_damage <= 0:
		return
	for enemy in _living_enemies():
		if enemy not in moved_enemies:
			continue
		var foe: Dictionary = foes[enemy] if foes.has(enemy) else _sim_foe(enemy)

		current_hit = 1 if foes.has(enemy) else 0
		var amount:= _attack_damage(user, enemy, user.card_value(card, card.moved_extra_damage), -1, 0, card)
		current_hit = 0
		_sim_strike(foe, amount, false, break_times(user, 1.0), break_times(user, 1.0), _usable_block(user, foe["block"]), true, card)
		var result:= _foe_result(foe)
		preview[enemy] = result["hp"]
		preview_parts[enemy] = result
		preview_stopped[enemy] = [result["block"], foe["armor_stopped"]]



func _path_mid_336(card: CardData, user: Merc) -> void:
	if card.next_charge_plus > 0:
		path_charge_plus += card.next_charge_plus
	var living:= _living_mercs()
	if card.front_ally_next_attack > 0 and living.find(user) > 0:
		var ahead: Merc = living[living.find(user) - 1]
		remake_next_attack[ahead] = int(remake_next_attack.get(ahead, 0)) + card.front_ally_next_attack
	if card.meet_tip_damage > 0:
		path_meet[user] = [user.card_value(card, card.meet_tip_damage), card.meet_tip_weak]
	if card.low_ally_block > 0:
		var amount: int = user.card_value(card, card.low_ally_block)
		for merc in living:
			if merc.hp * 10 <= merc.max_hp * 3:
				merc.block += amount
				Tally.give_block(user, merc, amount)
	if card.allies_card_cut_count > 0:
		var order: Array = living.filter(func(one): return one != user)
		order.append(user)
		var picked:= 0
		for merc in order:
			if picked >= card.allies_card_cut_count:
				break
			var best: CardInstance = null
			for instance in hand:
				if instance.owner == merc and card_cost(instance) > 0 and (best == null or card_cost(instance) > card_cost(best)):
					best = instance
			if best != null:
				remake_card_cut[best] = int(remake_card_cut.get(best, 0)) + card.allies_card_cut
				picked += 1



func _path_drawn_cut(card: CardData, user: Merc, drawn: Array) -> void:
	if card.drawn_other_cut <= 0:
		return
	var best: CardInstance = null
	for instance in drawn:
		if instance.owner != null and instance.owner != user and instance in hand and card_cost(instance) > 0 and (best == null or card_cost(instance) > card_cost(best)):
			best = instance
	if best != null:
		remake_card_cut[best] = int(remake_card_cut.get(best, 0)) + card.drawn_other_cut
		_log(L.t("pr.log.drawn_cut", { "card": best.data.shown_name() }))



func _path_ally_336(card: CardData, _user: Merc, ally: Merc) -> void:
	if card.ally_halved and ally != null and not ally.is_dead() and ally not in path_halved:
		path_halved.append(ally)



func _path_damage_336(attacker, target, card: CardData, steps) -> int:
	var amount:= 0
	if card.charge_step_damage > 0:
		var moves:= _path_charge_steps(attacker, card)
		amount += _plus(steps, L.t("pr.calc.charge", { "card": card.shown_name(), "n": moves }), attacker.card_value(card, card.charge_step_damage) * moves, moves > 0)
	if card.per_mover_damage > 0:
		var movers: int = moved_this_turn.size() + moved_enemies.size()
		amount += _plus(steps, L.t("pr.calc.per_mover", { "card": card.shown_name(), "n": movers }),
			mini(attacker.card_value(card, card.per_mover_damage) * movers, attacker.card_value(card, card.per_mover_cap)), movers > 0)
	if card.per_moved_foe_damage > 0:
		var pushed: int = moved_enemies.size()
		amount += _plus(steps, L.t("pr.calc.per_moved_foe", { "card": card.shown_name(), "n": pushed }),
			mini(attacker.card_value(card, card.per_moved_foe_damage) * pushed, attacker.card_value(card, card.per_moved_foe_cap)), pushed > 0)
	if card.moved_vuln_damage > 0 and target is Enemy:
		amount += _plus(steps, L.t("pr.calc.moved_vuln", { "card": card.shown_name() }), attacker.card_value(card, card.moved_vuln_damage),
			target in moved_enemies and target.get_status("vulnerable") > 0, L.t("pr.calc.while_moved_vuln"))
	if card.damage > 0:
		if target is Enemy and target in moved_enemies:
			for entry in _lasting_with("lasting_moved_plus"):
				amount += _plus(steps, entry["card"].shown_name(), entry["card"].lasting_moved_plus)
		for entry in _lasting_with("lasting_team_attack"):
			amount += _plus(steps, entry["card"].shown_name(), entry["card"].lasting_team_attack)
		for entry in _lasting_with("lasting_first_other"):
			amount += _plus(steps, entry["card"].shown_name(), entry["card"].lasting_first_other, not path_first_other_used and entry["owner"] != attacker, L.t("pr.calc.first_other"))
	return amount



func _path_times_336(attacker, target, steps) -> float:
	if not (attacker is Merc) or not (target is Enemy):
		return 1.0
	var breaches: Array = _lasting_with("lasting_moved_percent")
	if breaches.is_empty():
		return 1.0
	return _times(steps, breaches[0]["card"].shown_name(), 1.0 + breaches[0]["card"].lasting_moved_percent / 100.0, target in moved_enemies, L.t("pr.calc.while_moved"))



func _path_after_play_336(card: CardData, user: Merc) -> void:
	if card.damage <= 0 or echoing or path_first_other_used:
		return
	for entry in _lasting_with("lasting_first_other"):
		if entry["owner"] != user:
			path_first_other_used = true
			_lfx(entry["card"], entry["owner"], [user])



func _path_on_struck(attacker: Combatant, target: Combatant) -> void:
	if not (attacker is Enemy and target is Merc):
		return
	_path_return_edge(attacker, target)

	LastingFx.on_struck(self, attacker, target)
	var living:= _living_mercs()
	var at:= living.find(target)
	for entry in _lasting_with("lasting_pike"):
		var owner_at:= living.find(entry["owner"])
		if attacker.is_dead() or at < 0 or owner_at < 0 or at > owner_at:
			continue
		var amount: int = entry["card"].lasting_pike * (2 if entry["card"].lasting_pike_wind_double and attacker.winding() else 1)
		var back: int = attacker.take_damage(amount)
		_lasting_note(entry["card"], "damage", back)
		_lfx(entry["card"], entry["owner"], [attacker], { "dealt": back })
		_log(L.t("pr.log.pike", { "card": entry["card"].shown_name(), "enemy": attacker.display_name, "n": back }))
	for owner in path_meet.keys():
		var owner_at:= living.find(owner)
		if attacker.is_dead() or at < 0 or owner_at < 0 or at > owner_at or [owner, attacker] in path_meet_hit:
			continue
		path_meet_hit.append([owner, attacker])
		var back: int = attacker.take_damage(int(path_meet[owner][0]))

		if int(path_meet[owner][1]) > 0 and not attacker.is_dead():
			awe_due[attacker] = int(awe_due.get(attacker, 0)) + int(path_meet[owner][1])
		_log(L.t("pr.log.meet_tip", { "name": MercTypes.shown_name(owner.display_name), "enemy": attacker.display_name, "n": back }))
	for entry in _lasting_with("lasting_forest"):
		if attacker.is_dead() or path_forest_used >= CardData.PATH_FOREST_MAX:
			break
		path_forest_used += 1
		var back: int = attacker.take_damage(entry["card"].lasting_forest)
		_lfx(entry["card"], entry["owner"], [attacker], { "dealt": back, "from": target })
		_log(L.t("pr.log.pike", { "card": entry["card"].shown_name(), "enemy": attacker.display_name, "n": back }))
	_path_half_check()



func _path_half_check() -> void:
	for entry in _lasting_with("lasting_half_guard"):
		for merc in _living_mercs():
			if merc in path_half_done or merc.hp * 2 > merc.max_hp:
				continue
			path_half_done.append(merc)
			merc.block += entry["card"].lasting_half_guard
			Tally.give_block(entry["owner"], merc, entry["card"].lasting_half_guard)
			merc.add_status("resolve", 1)
			_lfx(entry["card"], entry["owner"], [merc], { "block": entry["card"].lasting_half_guard })
			_log(L.t("pr.log.half_guard", { "card": entry["card"].shown_name(), "name": MercTypes.shown_name(merc.display_name) }))



func _path_moved_ping(enemy: Enemy) -> void:

	if Effects.card_fx_on() and enemy != null and not enemy.is_dead() and not _lasting_with("lasting_moved_ping").is_empty():
		_trick.call_deferred("c_spr_disarray_ping", enemy, { "delay": 0.16, "to": enemy })
	for entry in _lasting_with("lasting_moved_ping"):
		if enemy == null or enemy.is_dead():
			return
		var back: int = enemy.take_damage(entry["card"].lasting_moved_ping)
		_lfx(entry["card"], entry["owner"], [enemy], { "dealt": back })
		_log(L.t("pr.log.pike", { "card": entry["card"].shown_name(), "enemy": enemy.display_name, "n": back }))



func _path_rise(merc: Merc) -> void:
	if path_rise_info.is_empty():
		return
	var info: Array = path_rise_info.pop_front()
	if int(info[1]) > 0:
		merc.hp = maxi(1, merc.max_hp * int(info[1]) / 100)
	if int(info[0]) > 0:
		merc.block += int(info[0])



func _path_turn_start_336() -> void:
	path_meet.clear()
	path_meet_hit.clear()
	path_forest_used = 0
	path_first_other_used = false
	var living:= _living_mercs()
	for entry in _lasting_with("lasting_runup"):
		var owner: Merc = entry["owner"]
		if living.is_empty() or living[-1] != owner:
			continue
		var now: int = owner.get_status("runup")
		if now < entry["card"].lasting_runup_cap:
			owner.statuses["runup"] = mini(now + entry["card"].lasting_runup, entry["card"].lasting_runup_cap)
			_lfx(entry["card"], owner, [], { "n": owner.get_status("runup") })



func _path_turn_end_336() -> void:
	for entry in _lasting_with("lasting_end_back"):
		if not entry["owner"].is_dead():
			_move_merc(entry["owner"], false)
			_lfx(entry["card"], entry["owner"])











const FOCUS:= "concentration"

var path_battle_arrows:= 0

var path_sure: Array = []
var path_aim_keep: Array = []

var path_focus_start:= {}

var scatter_last: Enemy = null

var path_return:= {}
var path_return_hit: Array = []
var path_bleed_due:= {}

var path_blade_used:= 0

var path_steal:= 0
var path_clues_battle:= 0

var path_loot_battle:= 0
var path_sly_loot_used:= 0

var thief_pick = null

var peek_offers:= {}
var thief_pick_popup: Control = null

static var thief_pick_ask: bool = not Settings.script_run

var parry_lore_used:= {}

var path_kill_seen: Array = []

var steal_label: Label



func _hand_arrows() -> Array:
	return hand.filter(func(one: CardInstance) -> bool: return one.data != null and one.data.arrow)



func clue_cap() -> int:

	var cap: int = Run.CLUE_BATTLE_CAP
	for merc in _crew():
		cap = maxi(cap, merc.perk_stat("clue_cap"))
	return cap



func loot_cap() -> int:
	var cap: int = Run.LOOT_BATTLE_CAP
	for merc in _crew():
		cap = maxi(cap, merc.perk_stat("loot_cap"))
	return cap



func thief_here() -> bool:
	return _crew().any(func(merc): return merc.path == "rg_thief")



func _path_add_loot(amount: int, source: String) -> void:
	if amount <= 0 or not thief_here():
		return
	var add: int = mini(amount, loot_cap() - path_loot_battle)
	if add <= 0:
		_log(L.t("r493.log.loot_full", { "card": source }))
		return
	path_loot_battle += add
	Run.loot = mini(Run.loot + add, Run.loot_need())
	CardData.live_loot_full = path_loot_battle >= loot_cap()
	_log(L.t("r493.log.loot", { "card": source, "n": add, "now": Run.loot, "need": Run.loot_need() }))

	if acting_merc != null and not _living_enemies().is_empty():
		var from: Enemy = steal_fx_foe if steal_fx_foe != null and enemies.has(steal_fx_foe) else _living_enemies()[0]
		_trick("coins", from, { "to": acting_merc, "delay": 0.1 })



func _path_add_clues(amount: int, source: String) -> void:

	if not thief_here():
		return
	var add: int = mini(amount, clue_cap() - path_clues_battle)
	if add <= 0:
		_log(L.t("pr.log.clue_full", { "card": source }))
		return
	path_clues_battle += add
	Run.treasure_clues += add

	if acting_merc != null:
		_trick("clue", acting_merc, { "delay": 0.1 })
	_log(L.t("pr.log.clues", { "card": source, "n": add, "now": Run.treasure_clues, "need": Run.treasure_need() }))
	CardData.live_clue_full = path_clues_battle >= clue_cap()



func _path_before_move_339(card: CardData, user: Merc) -> void:
	if not echoing:
		path_focus_start[user] = user.get_status(FOCUS)
	if card.pre_back_steps > 0:
		_path_step_back(user, card.pre_back_steps)
	if card.x_eat_arrows:
		var eaten:= _hand_arrows()
		for one in eaten:
			hand.erase(one)
			retained.erase(one)
		if not eaten.is_empty():
			arrows_used_turn += eaten.size()
			path_battle_arrows += eaten.size()
			CardData.live_arrows = path_battle_arrows
			_log(L.t("pr.log.eat_arrows", { "card": card.shown_name(), "n": eaten.size() }))



func _path_mid_339(card: CardData, user: Merc, target: Enemy, debuffed: Array) -> void:
	var foe: Enemy = target if target != null and not target.is_dead() else null
	if card.sure_next and user not in path_sure:
		path_sure.append(user)
	if card.aim_keep and user not in path_aim_keep:
		path_aim_keep.append(user)
	if card.x_kind == "focus" and card.x_value > 0:
		_path_gain_focus(user, user.card_value(card, card.x_amount) * card.x_value)
	if card.return_edge_damage > 0:
		path_return[user] = [user.card_value(card, card.return_edge_damage), card.return_edge_bleed]

	if card.loot > 0:
		var behind: bool = card.behind_loot > 0 and behind_on(user, foe)
		steal_fx_foe = target
		_path_add_loot(card.behind_loot if behind else card.loot, card.shown_name())
		steal_fx_foe = null

	if not echoing:
		_thief_play_493(card, user, foe)
	if card.clues > 0:
		var behind_clue: bool = card.behind_clues > 0 and behind_on(user, foe)
		_path_add_clues(card.behind_clues if behind_clue else card.clues, card.shown_name())
	if card.steal_buffs > 0 and foe != null:
		for i in card.steal_buffs:
			if not _path_steal_buff(user, foe):
				break
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))
	if card.front_bind > 0:
		for enemy in _living_enemies().slice(0, card.front_bind):
			enemy.add_status("bind", 1)
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))



func _path_gain_focus(merc: Merc, amount: int) -> void:
	if merc == null or merc.is_dead() or amount <= 0:
		return
	merc.add_status(FOCUS, amount)



func _path_steal_buff(user: Merc, enemy: Enemy) -> bool:
	for id in ["strength", "thorns", "dodge"]:
		if enemy.get_status(id) > 0:
			var n: int = enemy.get_status(id)
			enemy.statuses.erase(id)
			user.add_status(id, n)
			_log(L.t("pr.log.steal_buff", { "name": MercTypes.shown_name(user.display_name), "enemy": enemy.display_name, "status": Status.display_name(id), "n": n }))
			return true
	if enemy.block > 0:
		var stolen: int = enemy.block
		enemy.block = 0
		user.block += stolen
		Tally.give_block(user, user, stolen)
		_log(L.t("battle.log.steal_block", { "display_name": MercTypes.shown_name(user.display_name), "enemy": enemy.display_name, "n": stolen }))
		return true
	return false



func _path_hit_339(card: CardData, user: Merc, enemy: Enemy, debuffed: Array) -> void:
	if enemy == null or enemy.is_dead() or user == null:
		return
	if card.behind_hit_bleed > 0 and behind_on(user, enemy):
		enemy.add_status("bleed", card.behind_hit_bleed)
	for entry in _lasting_with("lasting_hit_bleed", user):
		if path_blade_used >= CardData.PATH_BLEED_MAX:
			break
		path_blade_used += 1
		enemy.add_status("bleed", entry["card"].lasting_hit_bleed)
		_lfx(entry["card"], user, [enemy])
		if _view_of(enemy) not in debuffed:
			debuffed.append(_view_of(enemy))




func _path_kill_card_339(card: CardData, user: Merc) -> void:
	if card.kill_focus > 0:
		_path_gain_focus(user, card.kill_focus)
	if card.kill_clues > 0 and not echoing:
		_path_add_clues(card.kill_clues, card.shown_name())



func _path_kills_339() -> void:
	var fallen: Array = []
	for enemy in enemies:
		if enemy.is_dead() and enemy not in path_kill_seen:
			path_kill_seen.append(enemy)
			if not enemy.fled:
				fallen.append(enemy)
	for enemy in fallen:
		for entry in _lasting_with("lasting_kill_focus"):
			_path_gain_focus(entry["owner"], entry["card"].lasting_kill_focus)
			_lfx(entry["card"], entry["owner"], [enemy])

		for entry in _lasting_with("lasting_kill_loot"):
			_path_add_loot(entry["card"].lasting_kill_loot, entry["card"].shown_name())
			_lfx(entry["card"], entry["owner"], [enemy])



func _path_after_play_339(card: CardData, user: Merc) -> void:
	CardData.live_arrows = path_battle_arrows

	if card.stolen_mark != "" and not card.mirrored and not echoing:
		for entry in _lasting_with("lasting_mirror", user):
			var again:= _stolen_copy(card)
			again.mirrored = true
			_give_stolen(again, user, card.stolen_mark, entry["card"].shown_name(), true)
			_lfx(entry["card"], user)
			break
	if card.damage <= 0:
		path_focus_start.erase(user)
		return
	path_sure.erase(user)
	var start: int = int(path_focus_start.get(user, 0))
	path_focus_start.erase(user)
	var gained: int = maxi(user.get_status(FOCUS) - start, 0)
	var kept: int = start / 2 if not _lasting_with("lasting_focus_keep", user).is_empty() else 0
	if kept > 0:
		_lfx(_lasting_with("lasting_focus_keep", user)[0]["card"], user)
	var now: int = kept + gained
	if now > 0:
		user.statuses[FOCUS] = now
	else:
		user.statuses.erase(FOCUS)
	if card.focus_after > 0:
		_path_gain_focus(user, card.focus_after)

	if combo360_focus.has(user):
		_path_gain_focus(user, int(combo360_focus[user]))
		combo360_focus.erase(user)



func _path_damage_339(attacker, target, card: CardData, steps) -> int:
	var amount:= 0
	if card.damage <= 0:
		return 0

	var focus: int = attacker.get_status(FOCUS)

	var focus_twice: bool = card.focus_double or (card.cond_focus_double and _cond_met(card, attacker, target))
	if focus > 0 and current_hit <= 0:
		amount += _plus(steps, Status.display_name(FOCUS), focus * (2 if focus_twice else 1), true, "", FOCUS)
	if card.cond_focus_first > 0 and current_hit <= 0:
		amount += _plus(steps, "%s%s" % [card.shown_name(), card.cond_name()], attacker.card_value(card, card.cond_focus_first) * (2 if focus_twice else 1), _cond_met(card, attacker, target), "", FOCUS)
	if card.per_aim_damage > 0:
		var aim: int = attacker.get_status("aim")
		amount += _plus(steps, L.t("pr.calc.per_aim", { "card": card.shown_name(), "n": aim }), card.per_aim_damage * aim, aim > 0)
	if card.arrow:
		for entry in _lasting_with("lasting_arrow_plus"):
			amount += _plus(steps, entry["card"].shown_name(), entry["card"].lasting_arrow_plus)
	var behind: bool = target is Enemy and behind_on(attacker, target)
	if card.bleed_damage > 0 and target is Enemy:
		amount += _plus(steps, L.t("pr.calc.bleed", { "card": card.shown_name() }), attacker.card_value(card, card.bleed_damage), target.get_status("bleed") > 0, L.t("pr.calc.while_bleed"))
	if card.behind_damage > 0:
		amount += _plus(steps, L.t("pr.calc.behind", { "card": card.shown_name() }), attacker.card_value(card, card.behind_damage), behind, L.t("battle.calc.behind"))
	if card.per_bleed_damage > 0 and target is Enemy:
		var bleed: int = target.get_status("bleed")
		var per: int = card.behind_per_bleed if behind and card.behind_per_bleed > 0 else card.per_bleed_damage
		amount += _plus(steps, L.t("pr.calc.per_bleed", { "card": card.shown_name(), "n": bleed }), per * bleed, bleed > 0)
	if current_hit <= 0:
		for entry in _lasting_with("lasting_behind_first", attacker):
			amount += _plus(steps, entry["card"].shown_name(), entry["card"].lasting_behind_first, behind, L.t("battle.calc.behind"))
	if target is Enemy:
		for entry in _lasting_with("lasting_bind_plus"):
			amount += _plus(steps, entry["card"].shown_name(), entry["card"].lasting_bind_plus, target.get_status("bind") > 0, L.t("pr.calc.while_bind"))
	return amount



func _path_return_edge(attacker: Enemy, target: Merc) -> void:
	if not path_return.has(target) or attacker.is_dead() or [target, attacker] in path_return_hit:
		return
	path_return_hit.append([target, attacker])
	var back: int = attacker.take_damage(int(path_return[target][0]))
	if int(path_return[target][1]) > 0 and not attacker.is_dead():
		path_bleed_due[attacker] = int(path_bleed_due.get(attacker, 0)) + int(path_return[target][1])
	_log(L.t("pr.log.return_edge", { "name": MercTypes.shown_name(target.display_name), "enemy": attacker.display_name, "n": back }))



func _path_turn_start_339() -> void:
	path_sly_loot_used = 0
	path_return.clear()
	path_return_hit.clear()
	path_blade_used = 0
	for enemy in path_bleed_due.keys():
		if not enemy.is_dead():
			enemy.add_status("bleed", int(path_bleed_due[enemy]))
	path_bleed_due.clear()



func _path_after_draw_339() -> void:

	for entry in _lasting_with("lasting_line_cards"):
		var sleeve: CardData = entry["card"]
		for i in sleeve.lasting_line_cards:
			var lines: Array = thief_lines()
			if lines.is_empty():
				break
			_give_stolen(_line_card_roll(lines.pick_random(), entry["owner"]), entry["owner"], "loot", sleeve.shown_name())
		if sleeve.lasting_line_draw > 0:
			_draw_cards(sleeve.lasting_line_draw)
		_lfx(sleeve, entry["owner"])
	for entry in _lasting_with("lasting_draw_discard"):
		var n: int = entry["card"].lasting_draw_discard
		_draw_cards(n)
		if not hand.is_empty():
			discard_pending = mini(discard_pending + n, hand.size())
		_lfx(entry["card"], entry["owner"])



func _path_turn_end_339() -> void:
	for entry in _lasting_with("lasting_idle_focus"):
		if entry["owner"] not in attacked_this_turn:
			_path_gain_focus(entry["owner"], entry["card"].lasting_idle_focus)
			_log(L.t("pr.log.idle_focus", { "card": entry["card"].shown_name(), "n": entry["card"].lasting_idle_focus }))
			_lfx(entry["card"], entry["owner"], [], { "mode": "charge", "n": entry["owner"].get_status(FOCUS) })
	for entry in _lasting_with("lasting_end_volley"):
		var left:= _hand_arrows()
		var amount: int = entry["card"].lasting_end_volley + entry["card"].lasting_end_volley_per * left.size()
		for one in left:
			hand.erase(one)
			retained.erase(one)
		_lfx(entry["card"], entry["owner"], _living_enemies(), { "dealt": amount, "n": left.size() })
		for enemy in _living_enemies():
			enemy.take_damage(amount)
		_log(L.t("pr.log.end_volley", { "card": entry["card"].shown_name(), "n": amount, "a": left.size() }))

	path_aim_keep.clear()



func _path_sly_339(dropped: Array) -> void:
	if dropped.is_empty() or battle_over:
		return
	for instance in dropped:
		var card: CardData = instance.data
		var owner: Merc = instance.owner
		if card == null or owner == null or owner.is_dead():
			continue
		if card.sly_damage > 0 and not _living_enemies().is_empty():
			var front: Enemy = _living_enemies()[0]
			var dealt: int = front.take_damage(owner.card_value(card, card.sly_damage))
			_log(L.t("pr.log.sly_hit", { "card": card.shown_name(), "enemy": front.display_name, "n": dealt }))
		if card.sly_loot > 0:
			_path_add_loot(card.sly_loot, card.shown_name())
		if card.sly_block > 0:
			var guard: int = owner.card_value(card, card.sly_block)
			owner.block += guard
			Tally.give_block(owner, owner, guard)
	for entry in _lasting_with("lasting_sly_ping"):
		for i in dropped.size():
			if _living_enemies().is_empty():
				break
			var front: Enemy = _living_enemies()[0]
			var dealt: int = front.take_damage(entry["card"].lasting_sly_ping)
			_log(L.t("pr.log.sly_hit", { "card": entry["card"].shown_name(), "enemy": front.display_name, "n": dealt }))

			if entry["card"].lasting_sly_loot > 0 and path_sly_loot_used < CardData.LOOT_SLY_MAX:
				path_sly_loot_used += 1
				_path_add_loot(entry["card"].lasting_sly_loot, entry["card"].shown_name())
			_lfx(entry["card"], entry["owner"], [front], { "dealt": dealt })



func _path_win_339(reward: int) -> PackedStringArray:
	var details: PackedStringArray = []


	var thief_alive: bool = _crew().any(func(merc): return merc.path == "rg_thief" and not merc.is_dead())
	if thief_alive and Run.loot >= Run.loot_need():
		Run.loot = 0
		Run.loot_fulls += 1
		Run.loot_sales += 1
		victory_cards.append({ "kind": "note", "icon": "gold", "title": L.t("r493.card.sale"), "text": L.t("r493.card.sale_text"), "color": GOAL_COLOR })
		details.append(_skip(L.t("r493.after.sale")))

	var lifted_percent: int = Notables.party_stat(_crew(), "battle_reward_percent")
	if lifted_percent > 0 and reward > 0:
		var lifted: int = maxi(reward * lifted_percent / 100, 1)
		Run.earn("plunder", lifted)
		benno_lifted = lifted
		victory_cards.append({ "kind": "gold", "title": L.t("n410.card.lifted"), "value": lifted })
		details.append(_skip(L.t("n410.after.lifted", { "name": Notables.holder_name(_crew(), "battle_reward_percent"), "percent": lifted_percent, "gold": lifted })))
	if thief_alive and Run.treasure_clues >= Run.treasure_need():
		var grade: String = Run.treasure_grade()
		var found: String = Run.roll_treasure(grade)
		Run.treasure_clues = 0
		Run.treasure_finds += 1
		if found != "":
			Supplies.gain(found)
			victory_cards.append({ "kind": "note", "icon": "map_chest", "title": L.t("pr.card.treasure"), "text": L.t("pr.card.treasure_text", { "name": Supplies.supply_name(found), "grade": L.t(Grades.NAMES[grade]) }), "color": GOAL_COLOR })
			details.append(_skip(L.t("pr.after.treasure", { "name": Supplies.supply_name(found) })))
	return details



func _refresh_steal_label() -> void:

	if steal_label != null:
		steal_label.visible = false







func thief_lines() -> Array:
	return MercTypes.open_lines()



func _line_card_roll(line: String, user: Merc) -> CardData:
	var paths: Array = Paths.for_line(line)
	var roll: int = randi() % 100
	var pool: Array = []
	if roll < 5:
		for path_id in paths:
			pool.append_array(Remake.rares_of(path_id).map(func(id): return Paths.card_path(id)))
		pool.append_array(Remake.rares_of(line).map(func(id): return Paths.card_path(id)))
	elif roll < 15:
		for path_id in paths:
			for tech in Paths.PATHS[path_id].get("techniques", []):
				pool.append(Techniques.card_path(tech, user.tier if user != null else 3))
	pool = pool.filter(func(path): return ResourceLoader.exists(path))
	if pool.is_empty():
		for path_id in paths:
			pool.append_array((Paths.PATHS[path_id]["cards"] + Remake.combos_of(path_id)).map(func(id): return Paths.card_path(id)))
		pool = pool.filter(func(path): return ResourceLoader.exists(path))
	if pool.is_empty():
		return null
	return load(pool.pick_random()) as CardData



func _stolen_copy(card: CardData) -> CardData:
	var copy:= card.duplicate() as CardData
	copy.source_path = card.source_path if card.source_path != "" else card.resource_path
	copy.cost = 0
	copy.exhaust = true
	copy.innate = false
	copy.stolen_mark = card.stolen_mark
	copy.mirrored = card.mirrored
	copy.copied_move = card.copied_move
	copy.face_image = card.face_image
	return copy



func _give_stolen(card: CardData, owner: Merc, mark: String, source: String, made: bool = false) -> void:
	if card == null or owner == null:
		return
	var copy: CardData = card if made else _stolen_copy(card)
	copy.stolen_mark = mark
	if hand.size() >= MAX_HAND:
		_log(L.t("battle.msg.hand_full_discard", { "max": MAX_HAND, "cards": copy.shown_name() }))
		return
	hand.append(CardInstance.new(copy, owner))
	_log(L.t("r493.log.gain", { "card": source, "made": copy.shown_name() }))



func can_copy_move(enemy: Enemy) -> bool:
	return enemy != null and not enemy.is_dead() and _copy_card_of(enemy) != null




func _copy_card_of(enemy: Enemy) -> CardData:
	var plain: Dictionary = _action_of(enemy)
	if plain.has("call") or plain.has("call_type") or plain.get("revive", false):
		return null

	var action: Dictionary = plain.duplicate()
	skip_sturdy = true
	if action.has("damage"):
		action["damage"] = _attack_damage(enemy, null, plain["damage"], 0)
	if action.has("damage_all"):
		wave_attack = true
		action["damage_all"] = _attack_damage(enemy, null, plain["damage_all"], 0)
		wave_attack = false
	if action.has("block"):
		action["block"] = _block_amount(enemy, plain["block"])
	skip_sturdy = false
	var card:= CardData.new()
	if action.has("damage"):
		card.damage = maxi(int(action["damage"]), 1)
		card.hits = maxi(int(action.get("hits", 1)), 1)
		if action.has("front_n") or action.has("back_n") or action.get("sweep", false):
			card.target_all = true
		elif action.get("scatter", false):
			card.random_hits = true
		else:
			card.any_target = true
		card.armor_break = action.get("armor_break", false)
		card.shield_break = action.get("shield_break", false)
		card.push_back = action.get("knockback", false) and not card.target_all
		card.pin = action.get("daze", false) and not card.target_all
	elif action.has("damage_all"):
		card.damage = maxi(int(action["damage_all"]), 1)
		card.hits = maxi(int(action.get("all_hits", 1)), 1)
		card.target_all = true
	var guard: int = int(action.get("block", 0)) + int(action.get("allies_block", 0))
	if guard > 0:
		card.block_self = guard
	var heal: int = int(action.get("heal_ally", 0)) + int(action.get("heal_all", 0)) + int(action.get("heal", 0))
	if heal > 0:
		card.heal_owner = heal
	var mine:= {}
	for field in ["self_statuses", "allies_statuses"]:
		for id in action.get(field, {}):
			if Status.INFO.has(id):
				mine[id] = int(mine.get(id, 0)) + int(action[field][id])
	var theirs:= {}
	for field in ["player_statuses", "all_statuses"]:
		for id in action.get(field, {}):
			if Status.INFO.has(id):
				theirs[id] = int(theirs.get(id, 0)) + int(action[field][id])
	card.self_statuses = mine
	card.enemy_statuses = theirs
	if theirs.size() > 0 and card.damage <= 0:
		card.any_target = true
	if card.damage <= 0 and guard <= 0 and heal <= 0 and mine.is_empty() and theirs.is_empty():
		return null
	var label: String = String(plain.get("label", ""))
	var shown: String = L.t(label) if label != "" and L.has(label) else (label if label != "" else enemy.display_name)
	card.card_name = L.t("r493.copy_name", { "name": shown })
	card.fixed_numbers = true
	card.copied_move = true
	card.face_image = enemy.image
	card.cost = 0
	card.exhaust = true
	card.stolen_mark = "copy"
	return card



func _peek_offers(instance: CardInstance) -> Array:
	if peek_offers.has(instance):
		return peek_offers[instance]
	var card: CardData = instance.data
	var user: Merc = instance.owner
	var count: int = card.line_peek + (card.max_tier_plus if user != null and user.tier >= 5 else 0)
	var offers: Array = []
	var lines: Array = thief_lines()
	for i in count:
		if lines.is_empty():
			break
		var one:= _line_card_roll(lines.pick_random(), user)
		if one != null:
			offers.append(one)
	peek_offers[instance] = offers
	return offers



func _thief_play_493(card: CardData, user: Merc, foe: Enemy) -> void:
	if card.copy_move and foe != null and not foe.is_dead():
		var copied:= _copy_card_of(foe)
		if copied != null:
			_give_stolen(copied, user, "copy", card.shown_name(), true)
	var more: int = card.max_tier_plus if user.tier >= 5 else 0
	if card.line_pick > 0:
		var lines: Array = thief_lines()
		var line: String = String(thief_pick) if thief_pick is String and String(thief_pick) in lines else (lines.pick_random() if not lines.is_empty() else "")
		if line != "":
			for i in card.line_pick + more:
				_give_stolen(_line_card_roll(line, user), user, "loot", card.shown_name())
	if card.line_peek > 0:
		var picked: CardData = thief_pick if thief_pick is CardData else null
		if picked == null:
			var shown: Array = []
			for instance in peek_offers:
				if instance.data == card:
					shown = peek_offers[instance]
			if shown.is_empty():
				var lines2: Array = thief_lines()
				for i in card.line_peek + more:
					if not lines2.is_empty():
						shown.append(_line_card_roll(lines2.pick_random(), user))
			shown = shown.filter(func(one): return one != null)
			picked = shown[0] if not shown.is_empty() else null
		_give_stolen(picked, user, "loot", card.shown_name())



func _open_thief_pick(index: int, target: Enemy, ally: Merc) -> void:
	_close_thief_pick()
	if index < 0 or index >= hand.size():
		return
	var instance: CardInstance = hand[index]
	var card: CardData = instance.data
	var user: Merc = instance.owner
	var layer:= ColorRect.new()
	layer.name = "ThiefPickPopup"
	layer.color = Color(0, 0, 0, 0.45)
	layer.size = Vector2(1280, 720)
	layer.z_index = 32
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_act("_close_thief_pick", []))
	add_child(layer)
	thief_pick_popup = layer
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.11, 0.1, 0.97)
	style.border_color = GOAL_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head:= UI.make_label(L.t("r493.pick.line_head" if card.line_pick > 0 else "r493.pick.card_head", { "card": card.shown_name() }), 18)
	head.custom_minimum_size.x = 600
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(head)
	var row:= HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 10)
	row.add_theme_constant_override("v_separation", 10)
	row.custom_minimum_size.x = 600
	box.add_child(row)
	if card.line_pick > 0:
		for line in thief_lines():
			var button:= Button.new()
			button.name = "ThiefPickLine"
			button.text = MercTypes.line_name(line)
			button.custom_minimum_size = Vector2(110, 56)
			button.focus_mode = Control.FOCUS_NONE
			button.add_theme_font_size_override("font_size", 17)
			var icon_tex: Texture2D = Icons.texture(MercTypes.LINE_ICONS.get(line, ""))
			if icon_tex != null:
				button.icon = icon_tex
				button.expand_icon = false
				button.add_theme_constant_override("icon_max_width", 28)
			button.pressed.connect(func(): _act("_choose_thief_pick", [index, _ref(target), _ref(ally), line]))
			row.add_child(button)
	else:
		for offer in _peek_offers(instance):
			var button:= Button.new()
			button.name = "ThiefPickCard"
			button.custom_minimum_size = CardView.SIZE * 0.8 + Vector2(8, 8)
			button.focus_mode = Control.FOCUS_NONE
			var small:= CardView.make_small(offer, user.tier if user != null else 0, 0.8)
			small.position = Vector2(4, 4)
			for child in small.find_children("*", "Control", true, false):
				(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(small)
			button.tooltip_text = "%s\n%s" % [offer.shown_name(), offer.describe_for_tier(user.tier if user != null else 0)]
			var offer_at: int = _peek_offers(instance).find(offer)
			button.pressed.connect(func(): _act("_choose_thief_pick", [index, _ref(target), _ref(ally), { "_offer": [index, offer_at] }]))
			row.add_child(button)
	panel.reset_size()
	panel.position = ((Vector2(1280, 720) - panel.get_combined_minimum_size()) / 2.0).floor()


func _close_thief_pick() -> void:
	if thief_pick_popup != null and is_instance_valid(thief_pick_popup):
		thief_pick_popup.queue_free()
	thief_pick_popup = null



func _choose_thief_pick(index: int, target: Enemy, ally: Merc, option) -> void:
	_close_thief_pick()
	if index < 0 or index >= hand.size():
		return
	thief_pick = option
	play_card(index, target, ally)
	thief_pick = null



func _behind_marks(card: CardData, user: Merc, enemy: Enemy) -> bool:
	return user != null and card.needs_target() and (user.line() == ROGUE_LINE or card.cond == "behind" or card.behind_damage > 0 or card.behind_poison > 0 or card.behind_cap_plus > 0) and behind_on(user, enemy)



func path_behind_poison(card: CardData, user: Merc, enemy: Enemy) -> int:
	if card == null or card.behind_poison <= 0 or user == null or enemy == null:
		return 0
	return card.behind_poison if behind_on(user, enemy) else 0














const TRAP_TILE_MAX:= 6

const KEG_REACH:= 2

const FENCE_MAX_LEVEL:= 3
const FENCE_LEVEL_THORNS:= [0, 0, 3, 6]
const FENCE_LEVEL_REGEN:= 4
const FENCE_LEVEL_HP_PERCENT:= 150

const TRAP_LORD_STATUSES:= { "vulnerable": 2, "weak": 2, "frail": 2, "poison": 3, "bleed": 3, "dull": 1, "knock": 2 }

const TRAP_DRAW_MAX:= 3
const KEG_RENEW_MAX:= 3

var trap_tiles: Array = []

var trap_pos:= {}

var trap_turn_hit: Array = []

var path_trap_chain:= 0
var path_trap_chain_full:= false

var path_trap_marks:= {}

var path_trap_draws:= 0
var path_keg_renew_used:= 0

var fence_reflect:= 0

var trap_spare_box: HBoxContainer = null



func _trap_tile(i: int) -> Array:
	while trap_tiles.size() <= i:
		trap_tiles.append([])
	return trap_tiles[i]



func trap_tile_of(enemy: Enemy) -> int:
	return _line_enemies().find(enemy)



func _trap_sync() -> void:
	var line:= _line_enemies()
	for enemy in enemies:
		if enemy not in line:
			enemy.traps = []
	for i in line.size():
		line[i].traps = _trap_tile(i)



func _trap_note_spots() -> void:
	var line:= _line_enemies()
	for i in line.size():
		if not trap_pos.has(line[i]):
			trap_pos[line[i]] = i
	_trap_sync()



func _trap_watch() -> void:
	for loop in 16:
		if battle_over:
			return
		_trap_sync()
		var line:= _line_enemies()
		var caught: Enemy = null
		for i in line.size():
			var enemy: Enemy = line[i]
			if trap_pos.has(enemy) and int(trap_pos[enemy]) == i:
				continue
			trap_pos[enemy] = i
			if not enemy.hostage and not enemy.traps.is_empty():
				caught = enemy
				break
		if caught == null:
			return
		_spring_traps(caught, false)



func _set_trap_tile(tile: int, card: CardData, user: Merc, neighbor_copy: bool = true) -> void:
	if tile < 0 or tile >= TRAP_TILE_MAX:
		return
	_trap_note_spots()


	var trap_damage: int = _work_number(card, user, card.trap_damage) + (user.perk_stat("trap_damage") + Supplies.stat("trap_damage_bonus") + Notables.stat(user, "trap_damage") + user.gear_stat("trap_plus") if card.trap_damage > 0 else 0)
	trap_damage *= maxi(user.gear_stat("trap_times"), 1)

	var bonus:= work_bonus(user)
	trap_damage = work_boosted(trap_damage, bonus)

	if trap_damage > 0:
		trap_damage += cmr_works_plus
	var trap:= { "damage": trap_damage,
		"statuses": {}, "flinch": card.trap_flinch, "push": card.trap_push, "owner": user, "card": card, "name": card.shown_name(),
		"vulnerable": user.perk_stat("trap_vulnerable") + user.gear_stat("trap_vulnerable"), "draw": user.perk_stat("trap_draw"),
		"bonus": bonus if trap_damage > 0 else [0, 0] }
	for id in card.trap_statuses:
		trap["statuses"][id] = maxi(roundi(card.st("trap_statuses", id, user.card_tier()) * (100 + place_boost) / 100.0), 1)

	var line:= _line_enemies()
	_remake5_trap_extras(trap, line[tile] if tile < line.size() else null, card, user)
	_put_trap(tile, trap, maxi(TRAP_LIMIT, user.perk_stat("trap_limit")))

	if neighbor_copy and not _lasting_with("lasting_trap_neighbor").is_empty():
		for step in [1, -1]:
			var near: int = tile + step
			if near >= 0 and near < TRAP_TILE_MAX and _trap_tile(near).is_empty():
				_put_trap(near, trap.duplicate(true), 1)
				_log(L.t("pr.log.trap_neighbor", { "n": near + 1 }))
				_lfx(_lasting_with("lasting_trap_neighbor")[0]["card"], _lasting_with("lasting_trap_neighbor")[0]["owner"], [], { "tile": tile, "near": near })
				break



func _put_trap(tile: int, trap: Dictionary, limit: int) -> void:
	var spot:= _trap_tile(tile)
	while spot.size() >= maxi(limit, 1):
		spot.pop_front()
	spot.append(trap)
	_trap_sync()



func _trap_free_tiles(count: int) -> Array:
	var span: int = clampi(maxi(_line_enemies().size() + 1, count), 1, TRAP_TILE_MAX)
	var free:= []
	var taken:= []
	for i in span:
		(taken if not _trap_tile(i).is_empty() else free).append(i)
	return (free + taken).slice(0, count)



func trap_count_all() -> int:
	var n:= 0
	for spot in trap_tiles:
		n += (spot as Array).size()
	return n



func _move_enemy_to(enemy: Enemy, tile: int) -> bool:
	var moved:= false
	for i in TRAP_TILE_MAX + 2:
		var line:= _line_enemies()
		var at:= line.find(enemy)
		var goal: int = clampi(tile, 0, line.size() - 1)
		if at < 0 or at == goal:
			break
		var stepped: bool = _swap_enemy_back(enemy) if at < goal else _swap_enemy_forward(enemy)
		if not stepped:
			break
		moved = true
	return moved



func _swap_enemy_spots(a: Enemy, b: Enemy) -> bool:
	if a == null or b == null or a == b or a.is_dead() or b.is_dead() or a.immovable() or b.immovable():
		return false
	var line:= _line_enemies()
	var at_a:= line.find(a)
	var at_b:= line.find(b)
	if at_a < 0 or at_b < 0:
		return false
	var front: Enemy = a if at_a < at_b else b
	var rear: Enemy = b if front == a else a

	_move_enemy_to(rear, mini(at_a, at_b))
	_move_enemy_to(front, maxi(at_a, at_b))
	return true



func _trap_target_tile(tile: int, front: bool) -> int:
	var best:= -1
	for i in trap_tiles.size():
		if i == tile or (trap_tiles[i] as Array).is_empty():
			continue
		if front:
			return i
		if best < 0 or absi(i - tile) < absi(best - tile):
			best = i
	return best



func _path_trap_effects_343(enemy: Enemy, notes: PackedStringArray) -> void:
	if enemy.is_dead():
		return
	for entry in _lasting_with("lasting_trap_hit"):
		var card: CardData = entry["card"]
		var owner: Merc = entry["owner"]
		notes.append(L.t("pr.log.trap_ground", { "card": card.shown_name(), "n": _work_hit(owner, enemy, owner.card_value(card, card.lasting_trap_hit), 1.0, 1.0, card) }))
		_lfx(card, owner, [enemy])
		if card.lasting_trap_poison > 0 and not enemy.is_dead():
			enemy.add_status("poison", card.lasting_trap_poison)
		if card.lasting_trap_draw > 0 and path_trap_draws < TRAP_DRAW_MAX:
			path_trap_draws += 1
			if enemy_phase:
				next_draw_bonus += card.lasting_trap_draw
			else:
				pending_draw += card.lasting_trap_draw
	for entry in _lasting_with("lasting_trap_random"):
		var pool: Array = TRAP_LORD_STATUSES.keys()
		pool.shuffle()
		for id in pool.slice(0, entry["card"].lasting_trap_random):
			if not enemy.is_dead():
				enemy.add_status(id, int(TRAP_LORD_STATUSES[id]))
				notes.append("%s %d" % [Status.display_name(id), TRAP_LORD_STATUSES[id]])
		_lfx(entry["card"], entry["owner"], [enemy], { "n": entry["card"].lasting_trap_random })
	for entry in _lasting_with("lasting_trap_brittle"):
		var card: CardData = entry["card"]
		if not enemy.is_dead():
			enemy.add_status("frail", card.lasting_trap_brittle)
			path_trap_marks[enemy] = maxi(int(path_trap_marks.get(enemy, 0)), entry["owner"].card_value(card, card.lasting_trap_mark))
			_lfx(card, entry["owner"], [enemy])
			notes.append(L.t("pr.log.trap_net", { "n": card.lasting_trap_brittle, "m": card.lasting_trap_mark }))



func _path_trap_after_343(enemy: Enemy, sprung: Array) -> void:
	if enemy not in trap_turn_hit:
		trap_turn_hit.append(enemy)
	if path_trap_chain <= 0 or sprung.is_empty():
		return
	var percent: int = path_trap_chain
	var full: bool = path_trap_chain_full
	path_trap_chain = 0
	path_trap_chain_full = false
	for step in [-1, 1]:
		var near:= _living_neighbor(enemy, step)
		if near == null or near.hostage:
			continue
		var parts: PackedStringArray = []
		for trap in sprung:
			var amount: int = int(trap["damage"]) * percent / 100
			if amount > 0 and not near.is_dead():
				parts.append(str(_work_hit(trap["owner"], near, amount, 1.0, 1.0, trap.get("card"))))
			for id in trap["statuses"]:
				var n: int = int(trap["statuses"][id]) if full else int(trap["statuses"][id]) / 2
				if id == "bind" or n <= 0 or near.is_dead():
					continue
				near.add_status(id, n)
				parts.append("%s %d" % [Status.display_name(id), n])
		if near not in trap_turn_hit:
			trap_turn_hit.append(near)
		_log(L.t("pr.log.trap_chain", { "enemy": near.display_name, "join": L.t("battle.sep.comma").join(parts) }))




func _fence_level_up(index: int = -1) -> bool:
	var can:= tighten_fences()
	if can.is_empty():
		return false
	if index not in can:
		index = can[0]
	var fence: Dictionary = fences[index]
	var lv: int = int(fence.get("level", 1)) + 1
	fence["level"] = lv
	if lv == 2:
		fence["max_hp"] = roundi(int(fence["max_hp"]) * FENCE_LEVEL_HP_PERCENT / 100.0)
		fence["hp"] = roundi(int(fence["hp"]) * FENCE_LEVEL_HP_PERCENT / 100.0)
	_log(L.t("pr.log.fence_level", { "n": lv }))
	_play_sound("fx_fence")

	if Effects.card_fx_on():
		_fence_trick.call_deferred("fence_gold", fence)
	return true



func _fence_trick(kind: String, fence: Dictionary) -> void:
	var at:= fences.find(fence)
	if at < 0 or at >= fence_views.size() or not is_instance_valid(fence_views[at]):
		return
	_trick(kind, fence_views[at])



func fence_level_thorns(fence: Dictionary = {}) -> int:
	if fence.is_empty() and not fences.is_empty():
		fence = fences[0]
	return int(FENCE_LEVEL_THORNS[clampi(int(fence.get("level", 1)), 1, FENCE_MAX_LEVEL)])



func front_fence_level() -> int:
	return int(fences[0].get("level", 1)) if not fences.is_empty() else 1



func keg_numbers(keg: Dictionary) -> Array:
	var plus: int = fuse_total
	for entry in _lasting_with("lasting_keg_plus"):
		plus += int(entry["owner"].card_value(entry["card"], entry["card"].lasting_keg_plus))
	var times:= _remake5_keg_times()
	return [(int(keg["damage"]) + plus) * times, (int(keg["side"]) + plus) * times]



func keg_reachable(user: Merc, enemy: Enemy) -> bool:
	if enemy == null or enemy.is_dead():
		return false
	if keg_any_range(user):
		return true
	var at:= _living_enemies().find(enemy)
	return at >= 0 and at < KEG_REACH



func keg_any_range(user: Merc) -> bool:
	return user != null and not _lasting_with("lasting_keg_any_range", user).is_empty()



func _put_keg(enemy: Enemy, user: Merc, damage: int, side: int, keg_name: String) -> void:
	if enemy == null or enemy.is_dead():
		return

	var bonus:= work_bonus(user)


	enemy.barrel = { "damage": keg_percent_410(user, work_boosted(damage, bonus)) + cmr_works_plus, "side": keg_percent_410(user, work_boosted(side, bonus)) + cmr_works_plus, "fuse": 0, "owner": user, "card": _spare_card_now(), "name": keg_name, "bonus": bonus }



func _blast_pending_all() -> void:
	for loop in 32:

		for enemy in enemies:
			if enemy.is_dead() and not enemy.barrel.is_empty() and enemy not in pending_blasts:
				pending_blasts.append(enemy)
		if pending_blasts.is_empty():
			return
		_blast_pending()









var keg_line: Array = []



func _keg_attack_start() -> void:
	if playing.is_empty() and pending_blasts.is_empty():
		keg_line_mark()



func keg_line_mark() -> void:
	keg_line = enemies.filter(func(one: Enemy) -> bool: return not one.is_dead())



func keg_line_index(enemy: Enemy) -> int:
	var at:= keg_line.find(enemy)
	return at if at >= 0 else enemies.find(enemy)




func keg_sides(enemy: Enemy, sim: Dictionary = {}) -> Array:
	var line: Array = keg_line
	if enemy not in line:

		line = enemies.filter(func(one: Enemy) -> bool: return not one.is_dead() or one == enemy)
	var at:= line.find(enemy)
	var out: Array = []
	if at < 0:
		return out
	for step in [-1, 1]:
		var i: int = at + step
		if i < 0 or i >= line.size():
			continue
		var near: Enemy = line[i]
		if near.is_dead() or not enemies.has(near) or (sim.has(near) and int(sim[near]["hp"]) <= 0):
			continue
		out.append(near)
	return out




func _sim_kegs(foes: Dictionary) -> bool:
	var queue: Array = []
	for enemy in foes:
		if not enemy.barrel.is_empty():
			queue.append(enemy)
	var blown: Array = []
	while not queue.is_empty():
		var enemy: Enemy = queue.pop_front()
		if enemy in blown:
			continue
		blown.append(enemy)
		var keg: Dictionary = enemy.barrel
		var numbers:= keg_numbers(keg)
		var hits: Array = []
		if int(foes[enemy]["hp"]) > 0:
			hits.append([enemy, numbers[0], keg_armor_times(keg, true)])
		for near in keg_sides(enemy, foes):
			hits.append([near, numbers[1], keg_armor_times(keg, false)])
		for hit in hits:
			if not foes.has(hit[0]):
				foes[hit[0]] = _sim_foe(hit[0])
			_sim_strike(foes[hit[0]], hit[1], false, POWDER_TIMES, hit[2], -1, false, null, false)
			if not hit[0].barrel.is_empty() and hit[0] not in blown and hit[0] not in queue:
				queue.append(hit[0])
	return not blown.is_empty()




func _preview_kegs(sim_foes: Dictionary, preview: Dictionary, pick_one: bool) -> void:
	if not sim_foes.keys().any(func(one: Enemy) -> bool: return not one.barrel.is_empty()):
		return
	if not pick_one:
		if _sim_kegs(sim_foes):
			for enemy in sim_foes:
				_preview_put(enemy, sim_foes[enemy], preview)
		return
	if hovered_enemy != null and sim_foes.has(hovered_enemy):
		var one:= { hovered_enemy: sim_foes[hovered_enemy].duplicate() }
		if _sim_kegs(one):
			for enemy in preview.keys():
				if not one.has(enemy):
					preview.erase(enemy)
					preview_parts.erase(enemy)
					preview_stopped.erase(enemy)
			for enemy in one:
				_preview_put(enemy, one[enemy], preview)
		return
	for enemy in sim_foes.keys():
		if enemy.barrel.is_empty():
			continue
		var one:= { enemy: sim_foes[enemy].duplicate() }
		if _sim_kegs(one):
			_preview_put(enemy, one[enemy], preview)



func _preview_put(enemy: Enemy, foe: Dictionary, preview: Dictionary) -> void:
	var result:= _foe_result(foe)
	preview[enemy] = result["hp"]
	preview_parts[enemy] = result
	preview_stopped[enemy] = [result["block"], foe["armor_stopped"]]
	if result["stagger"]:
		preview_flinch[enemy] = true



func _path_after_blast_343(enemy: Enemy) -> void:
	for entry in _lasting_with("lasting_keg_plus"):
		_lfx(entry["card"], entry["owner"], [enemy])
	var fuse: Array = _lasting_with("lasting_fuse_chain")
	if not fuse.is_empty():
		var plus:= 0
		for entry in fuse:
			plus = maxi(plus, int(entry["card"].lasting_fuse_plus))
		for near in keg_sides(enemy):
			if near != null and not near.barrel.is_empty() and near not in pending_blasts:
				near.barrel["damage"] = int(near.barrel["damage"]) + plus
				near.barrel["side"] = int(near.barrel["side"]) + plus
				pending_blasts.append(near)
				_log(L.t("pr.log.fuse_chain", { "enemy": near.display_name }))
				_lfx(fuse[0]["card"], fuse[0]["owner"], [enemy, near])
	if enemy.is_dead() or not enemy.barrel.is_empty():
		return
	for entry in _lasting_with("lasting_keg_renew"):
		if path_keg_renew_used >= KEG_RENEW_MAX:
			break
		path_keg_renew_used += 1
		var n: int = entry["owner"].card_value(entry["card"], entry["card"].lasting_keg_renew)
		_put_keg(enemy, entry["owner"], n, n, entry["card"].shown_name())
		_lfx(entry["card"], entry["owner"], [enemy])
		_log(L.t("pr.log.keg_renew", { "card": entry["card"].shown_name(), "enemy": enemy.display_name, "n": n }))
		break



func _path_mid_343(card: CardData, user: Merc, target: Enemy, debuffed: Array) -> void:
	var foe: Enemy = target if target != null and not target.is_dead() else null

	if card.trap_boost_all > 0:
		var add: int = _work_number(card, user, card.trap_boost_all)
		for spot in trap_tiles:
			for trap in spot:
				trap["damage"] = int(trap["damage"]) + add

	if card.lure_any and foe != null:
		var goal: int = _trap_target_tile(trap_tile_of(foe), true)
		if _move_enemy_to(foe, maxi(goal, 0)):
			_note_moved(foe)
			if _view_of(foe) not in debuffed:
				debuffed.append(_view_of(foe))

	if card.swap_trap and foe != null:
		var line:= _line_enemies()
		var spot: int = _trap_target_tile(trap_tile_of(foe), false)
		var other: Enemy = line[spot] if spot >= 0 and spot < line.size() else null
		if other == null or other.hostage:
			other = _living_neighbor(foe, 1)
			if other == null:
				other = _living_neighbor(foe, -1)
		if other != null and _swap_enemy_spots(foe, other):
			_log(L.t("pr.log.swap_trap", { "a": foe.display_name, "b": other.display_name }))

	if card.trap_chain_next > 0:
		path_trap_chain = maxi(path_trap_chain, card.trap_chain_next)
		path_trap_chain_full = path_trap_chain_full or card.trap_chain_next >= 100

	var tighten_pick: int = tighten_choice
	tighten_choice = TIGHTEN_UNSET
	var fence_pick: int = TIGHTEN_FENCE - tighten_pick if tighten_pick <= TIGHTEN_FENCE else -1
	if card.fence_up and (tighten_pick >= 0 or not _fence_level_up(fence_pick)):
		var low:= -1
		if tighten_pick >= 0 and tighten_pick < engines.size() and int(engines[tighten_pick]["stage"]) < SIEGE_MAX_STAGE:
			low = tighten_pick
		else:
			for i in engines.size():
				if int(engines[i]["stage"]) < SIEGE_MAX_STAGE and (low < 0 or int(engines[i]["stage"]) < int(engines[low]["stage"])):
					low = i
		if low < 0 and tighten_pick >= 0:
			_fence_level_up()
		elif low >= 0:
			var before: int = engines[low]["stage"]
			engines[low]["stage"] = before + 1
			_log(L.t("battle.log.siege_tightened", { "engine": siege_name(engines[low]["kind"]), "from": before, "to": engines[low]["stage"] }))
	if card.fence_reflect_turn > 0:
		fence_reflect = maxi(fence_reflect, card.fence_reflect_turn)

	if card.turn_block_strike and foe != null and remake5_turn_block / 2 > 0:
		_attack(user, foe, remake5_turn_block / 2, 99, false, null)

	if card.barrel_boost_all > 0:
		var add: int = _work_number(card, user, card.barrel_boost_all)
		for enemy in _living_enemies():
			if not enemy.barrel.is_empty():
				enemy.barrel["damage"] = int(enemy.barrel["damage"]) + add
				enemy.barrel["side"] = int(enemy.barrel["side"]) + add

	if card.ignite_boost > 0 and foe != null and not foe.barrel.is_empty():
		var add: int = _work_number(card, user, card.ignite_boost)
		foe.barrel["damage"] = int(foe.barrel["damage"]) + add
		foe.barrel["side"] = int(foe.barrel["side"]) + add
		if foe not in pending_blasts:
			pending_blasts.append(foe)

	if card.barrel_random > 0:
		var n: int = _work_number(card, user, card.barrel_random_damage)
		var free: Array = _living_enemies().filter(func(one): return one.barrel.is_empty())
		var taken: Array = _living_enemies().filter(func(one): return not one.barrel.is_empty())
		free.shuffle()
		taken.shuffle()
		for enemy in (free + taken).slice(0, card.barrel_random):
			_put_keg(enemy, user, n, n, card.shown_name())
			if _view_of(enemy) not in debuffed:
				debuffed.append(_view_of(enemy))
		_play_sound("fx_keg")

	if card.chain_new_kegs > 0 and foe != null and not foe.barrel.is_empty():
		var n: int = card.chain_new_kegs
		_blast(foe)
		for near in keg_sides(foe):
			if near != null and not near.hostage and not near.is_dead() and near.barrel.is_empty() and near not in pending_blasts:
				_put_keg(near, user, n, n, card.shown_name())
				if _view_of(near) not in debuffed:
					debuffed.append(_view_of(near))

	if card.self_blast > 0 and not user.is_dead() and user.perk_stat("fire_safe") <= 0:
		var burned: int = user.take_damage(card.self_blast)
		_log(L.t("battle.log.x_self_hurt", { "display_name": MercTypes.shown_name(user.display_name), "n": card.self_blast, "dealt": burned }))



func _path_damage_343(attacker, target, card: CardData, steps) -> int:
	if card == null or not (attacker is Merc) or not (target is Enemy) or not path_trap_marks.has(target):
		return 0
	return _plus(steps, L.t("pr.calc.trap_net"), int(path_trap_marks[target]), true)



func _path_times_343(attacker, target, card: CardData, steps) -> float:
	if card == null or not card.keg_double or not (attacker is Merc) or not (target is Enemy):
		return 1.0
	return _times(steps, L.t("pr.calc.keg_double", { "card": card.shown_name() }), 2.0, not target.barrel.is_empty(), L.t("pr.calc.while_keg"))



func _path_hit_343(enemy: Enemy) -> void:
	path_trap_marks.erase(enemy)



func _path_side_hits(card: CardData, user: Merc, target: Enemy, results: Array, hit_sound: String) -> String:
	if card.side_damage <= 0 or target == null or user.is_dead():
		return hit_sound

	var amount: int = user.card_value(card, card.side_damage)
	if amount <= 0:
		return hit_sound

	for near in keg_sides(target):
		if near == null or near.hostage or near.is_dead():
			continue
		var had_guard: bool = near.block + near.armor > 0

		var powder_mult: float = POWDER_TIMES if card.powder else 1.0
		var dealt:= _attack(user, near, amount, 99, _ignores_block(card, user), null, powder_mult, powder_mult)
		results.append(_hit_result(near, dealt, had_guard))
		hit_sound = _stronger_hit_sound(hit_sound, _hit_sound(near, dealt, _card_sound(card)))
	return hit_sound



func _path_turn_start_343() -> void:
	trap_turn_hit = []
	path_trap_draws = 0
	path_keg_renew_used = 0
	fence_reflect = 0

	for fence in fences:
		if int(fence.get("level", 1)) >= FENCE_MAX_LEVEL:
			fence["hp"] = mini(int(fence["hp"]) + FENCE_LEVEL_REGEN, int(fence["max_hp"]))
	for entry in _lasting_with("lasting_tower"):
		var card: CardData = entry["card"]
		var owner: Merc = entry["owner"]
		if fences.is_empty():
			var hp: int = owner.card_value(card, card.lasting_tower_fence)
			_stand_fence({ "hp": hp, "max_hp": hp, "thorns": 0, "rebuild": 0, "sturdy": owner.perk_stat("fence_sturdy"), "owner": owner, "card": card, "name": card.shown_name() })
		else:
			var add: int = owner.card_value(card, card.lasting_tower)
			for fence in fences:
				fence["hp"] = int(fence["hp"]) + add
				fence["max_hp"] = maxi(int(fence["max_hp"]), int(fence["hp"]))
		_log(L.t("pr.log.tower", { "card": card.shown_name() }))
		_lfx(card, owner)
	for enemy in _living_enemies():
		if not enemy.barrel.is_empty() and int(enemy.barrel.get("grow", 0)) > 0:
			enemy.barrel["damage"] = int(enemy.barrel["damage"]) + int(enemy.barrel["grow"])
			enemy.barrel["side"] = int(enemy.barrel["side"]) + int(enemy.barrel["grow"])
	var front:= _living_enemies()
	for entry in _lasting_with("lasting_turn_keg"):
		if front.is_empty() or not front[0].barrel.is_empty():
			break
		var n: int = entry["owner"].card_value(entry["card"], entry["card"].lasting_turn_keg)
		_put_keg(front[0], entry["owner"], n, n, entry["card"].shown_name())
		_lfx(entry["card"], entry["owner"], [front[0]])
		_log(L.t("pr.log.turn_keg", { "card": entry["card"].shown_name(), "enemy": front[0].display_name, "n": n }))



func _path_turn_end_343() -> void:
	if fences.is_empty() or _living_enemies().is_empty():
		return
	var total:= 0
	for fence in fences:
		total += int(fence["hp"])
	for entry in _lasting_with("lasting_end_fence_strike"):
		var front:= _living_enemies()
		if front.is_empty():
			break
		var amount: int = total * int(entry["card"].lasting_end_fence_strike) / 100
		if amount > 0:
			_lfx(entry["card"], entry["owner"], [front[0]])
			_log(L.t("pr.log.overnight", { "card": entry["card"].shown_name(), "enemy": front[0].display_name, "n": _work_hit(entry["owner"], front[0], amount, 1.0, 1.0, entry["card"]) }))



func _path_fort_cut(steps) -> int:
	if fences.is_empty():
		return 0
	var cut:= 0
	for entry in _lasting_with("lasting_fort_cut"):
		cut += int(entry["card"].lasting_fort_cut)
	if cut <= 0:
		return 0
	return _plus(steps, L.t("pr.calc.fort_cut"), -cut, true)



func _refresh_works_343() -> void:
	_trap_sync()
	for enemy in enemies:
		if not enemy.barrel.is_empty():
			var shown:= keg_numbers(enemy.barrel)
			enemy.barrel["shown"] = shown[0]
			enemy.barrel["shown_side"] = shown[1]


			var line_now:= _line_enemies()
			enemy.barrel["side_names"] = keg_sides(enemy).map(func(one: Enemy) -> String: return L.t("cv.keg_side_at", { "name": one.display_name, "n": line_now.find(one) + 1 }))
	if enemy_row == null:
		return
	if trap_spare_box == null or not is_instance_valid(trap_spare_box):
		trap_spare_box = HBoxContainer.new()
		trap_spare_box.name = "TrapSpareTiles"
		trap_spare_box.add_theme_constant_override("separation", 4)
		trap_spare_box.size_flags_vertical = Control.SIZE_SHRINK_END
		enemy_row.add_child(trap_spare_box)
	enemy_row.move_child(trap_spare_box, -1)
	for child in trap_spare_box.get_children():
		trap_spare_box.remove_child(child)
		child.queue_free()
	var line:= _line_enemies()
	var pickable:= trap_pick_tiles()
	for i in range(line.size(), maxi(trap_tiles.size(), (int(pickable.max()) + 1) if not pickable.is_empty() else 0)):
		var spot: Array = trap_tiles[i] if i < trap_tiles.size() else []
		if i in pickable:
			trap_spare_box.add_child(_trap_pick_frame(i, spot))
			continue
		if spot.is_empty():
			continue
		var cell:= VBoxContainer.new()
		cell.name = "TrapTile"
		cell.add_theme_constant_override("separation", 2)
		var head:= UI.make_label(L.t("pr.ui.trap_tile", { "n": i + 1 }), 12)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		head.custom_minimum_size.x = 58
		head.add_theme_color_override("font_color", CombatantView.WORK_TRAP_COLOR.lightened(0.4))
		cell.add_child(head)
		for trap in spot:
			var chip:= Icons.number("work_trap", L.t("cv.trap"), str(trap["damage"]) if int(trap["damage"]) > 0 else "",
				CombatantView.trap_text(trap), 18, 14, CombatantView.WORK_TRAP_COLOR.lightened(0.6))
			cell.add_child(chip)
		trap_spare_box.add_child(cell)
	trap_spare_box.visible = trap_spare_box.get_child_count() > 0







var trap_tile_pick:= -1



func trap_tile_card(card: CardData) -> bool:
	return card != null and card.places_trap_on_target() and card.x_kind != "traps"



func trap_pick_tiles() -> Array:
	if battle_over or input_locked or selected_skill != null or selected_card < 0 or selected_card >= hand.size():
		return []
	var card: CardData = hand[selected_card].data
	if not trap_tile_card(card):
		return []
	var line:= _line_enemies()
	var tiles:= []
	for i in mini(line.size(), TRAP_TILE_MAX):
		if not line[i].is_dead():
			tiles.append(i)

	return tiles



func pick_trap_tile(tile: int) -> bool:
	if tile not in trap_pick_tiles():
		return false
	var line:= _line_enemies()
	var before:= hand.size()
	if tile < line.size():
		play_card(selected_card, line[tile])
	else:
		trap_tile_pick = tile
		play_card(selected_card, null)
		trap_tile_pick = -1
	return hand.size() != before



func _trap_pick_frame(tile: int, spot: Array) -> Button:
	var frame:= Button.new()
	frame.name = "TrapPickTile%d" % tile
	frame.custom_minimum_size = Vector2(74, 116)
	frame.size_flags_vertical = Control.SIZE_SHRINK_END
	frame.focus_mode = Control.FOCUS_NONE
	frame.tooltip_text = L.t("pr.ui.trap_pick_tip", { "n": tile + 1 })

	for trap in spot:
		frame.tooltip_text += "\n" + CombatantView.trap_text(trap)
	var glow:= Color(1.0, 0.86, 0.42)
	for state in ["normal", "hover", "pressed"]:
		var box:= StyleBoxFlat.new()
		box.bg_color = Color(glow.r, glow.g, glow.b, 0.06 if state == "normal" else 0.18)
		box.border_color = Color(glow.r, glow.g, glow.b, 0.55 if state == "normal" else 0.95)
		box.set_border_width_all(2)
		box.set_corner_radius_all(6)
		frame.add_theme_stylebox_override(state, box)
	var inner:= VBoxContainer.new()
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.alignment = BoxContainer.ALIGNMENT_CENTER
	inner.add_theme_constant_override("separation", 2)
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var head:= UI.make_label(L.t("pr.ui.trap_tile", { "n": tile + 1 }), 12)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", glow)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(head)
	for trap in spot:
		var chip:= Icons.number("work_trap", L.t("cv.trap"), str(trap["damage"]) if int(trap["damage"]) > 0 else "",
			CombatantView.trap_text(trap), 18, 14, CombatantView.WORK_TRAP_COLOR.lightened(0.6))
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(chip)
	var hint:= UI.make_label(L.t("pr.ui.trap_pick_here"), 12)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size.x = 66
	hint.add_theme_color_override("font_color", glow.darkened(0.1))
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(hint)
	frame.add_child(inner)
	frame.pressed.connect(func(): _act("pick_trap_tile", [tile]))
	return frame








var pouch_picking:= -1

var pouch_buttons: Array = []
var pouch_column: PanelContainer

var pouch_break: Array = []

var pouch_energy_debt:= 0

var pouch_used:= 0




func _make_pouch_column() -> PanelContainer:
	pouch_column = PanelContainer.new()
	pouch_column.name = "PouchColumn"
	pouch_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var frame:= StyleBoxFlat.new()
	frame.bg_color = Color(0.07, 0.09, 0.07, 0.78)
	frame.border_color = Pouch.COLOR.darkened(0.35)
	frame.set_border_width_all(1)
	frame.set_corner_radius_all(6)
	frame.content_margin_left = 8
	frame.content_margin_right = 6
	frame.content_margin_top = 0
	frame.content_margin_bottom = 0
	pouch_column.add_theme_stylebox_override("panel", frame)
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 4)
	pouch_column.add_child(line)
	var title:= UI.make_label(L.t("pouch.label"), 15)
	title.add_theme_color_override("font_color", Pouch.COLOR)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_STOP
	title.tooltip_text = L.t("pouch.tip_battle")
	line.add_child(title)
	pouch_buttons = []

	var slot_side: float = UI.PRESS_MIN
	for i in Pouch.limit():
		var button:= Button.new()
		button.name = "PouchSlot%d" % i
		button.custom_minimum_size = Vector2(slot_side, slot_side)
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		button.focus_mode = Control.FOCUS_NONE
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.pressed.connect(_act.bind("press_pouch", [i]))
		button.mouse_entered.connect(func():
			if i < Run.pouch.size():
				_show_tooltip(button, _pouch_tip(Run.pouch[i]))
			else:
				_show_tooltip(button, L.t("pouch.empty")))
		button.mouse_exited.connect(_hide_tooltip)
		line.add_child(button)
		pouch_buttons.append(button)
	return pouch_column



func _pouch_tip(id: String) -> String:
	return "%s\n%s\n%s" % [L.t("pouch.chip.title", { "grade": Grades.grade_name(Pouch.grade(id)), "name": Pouch.item_name(id) }), Pouch.text(id), L.t("pouch.tip_battle")]



func _refresh_pouch() -> void:
	if pouch_column == null:
		return

	pouch_column.visible = true
	for i in pouch_buttons.size():
		var button: Button = pouch_buttons[i]
		var has:= i < Run.pouch.size()
		var id: String = Run.pouch[i] if has else ""
		button.icon = Icons.texture(String(Pouch.ITEMS[id]["icon"])) if has else null
		button.text = "" if not has or button.icon != null else Pouch.item_name(id).substr(0, 1)
		button.disabled = not has or battle_over or input_locked or enemy_phase
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0.12, 0.14, 0.12, 0.95) if has else Color(0.08, 0.09, 0.08, 0.6)
		style.border_color = (Pouch.color(id) if has else Color(0.35, 0.4, 0.34)).lightened(0.35 if i == pouch_picking else 0.0)
		style.set_border_width_all(3 if i == pouch_picking else 2)
		style.set_corner_radius_all(4)
		style.content_margin_left = 2
		style.content_margin_right = 2
		style.content_margin_top = 2
		style.content_margin_bottom = 2
		for state in ["normal", "hover", "pressed", "disabled"]:
			button.add_theme_stylebox_override(state, style)
		button.modulate = Color(1, 1, 1, 1.0 if has else 0.6)
		if has:
			button.set_meta("detail", { "kind": "info", "title": Pouch.item_name(id), "text": Pouch.text(id) + "\n" + L.t("pouch.tip_battle"), "icon": String(Pouch.ITEMS[id]["icon"]) })
		elif button.has_meta("detail"):
			button.remove_meta("detail")



func press_pouch(index: int) -> void:
	if battle_over or input_locked or enemy_phase or index < 0 or index >= Run.pouch.size():
		return
	if selected_card >= 0 or selected_skill != null or selected_siege >= 0 or discard_pending > 0:
		message_label.text = L.t("pouch.msg.busy")
		return
	if pouch_picking == index:
		pouch_picking = -1
		message_label.text = ""
		_refresh_ui()
		return
	var id: String = Run.pouch[index]
	match Pouch.target(id):
		Pouch.ALLY:
			pouch_picking = index
			message_label.text = ""
		Pouch.ENEMY:
			pouch_picking = index
			message_label.text = ""
		_:
			use_pouch(index)
			return
	_refresh_ui()



func use_pouch(index: int, who: Combatant = null) -> bool:
	if battle_over or input_locked or enemy_phase or index < 0 or index >= Run.pouch.size():
		return false
	_keg_attack_start()
	var id: String = Run.pouch[index]
	match Pouch.target(id):
		Pouch.ALLY:
			if not (who is Merc) or who.is_dead() or who not in mercs:
				return false
		Pouch.ENEMY:
			if not (who is Enemy) or who.is_dead() or (who as Enemy).hostage or who not in enemies:
				return false
	Pouch.take(index)
	pouch_picking = -1
	pouch_used += 1
	message_label.text = ""
	_pouch_apply(id, who)
	var whose:= ""
	if who is Merc:
		whose = MercTypes.shown_name(who.display_name)
	elif who != null:
		whose = who.display_name
	_log(L.t("pouch.log.use", { "name": Pouch.item_name(id), "who": L.t("pouch.log.to", { "name": whose }) if whose != "" else "" }))
	_resolve_deaths()
	_refresh_ui()
	return true



func auto_use_pouch(index: int) -> bool:
	if index < 0 or index >= Run.pouch.size():
		return false
	var who: Combatant = null
	match Pouch.target(Run.pouch[index]):
		Pouch.ALLY:
			var living:= _living_mercs()
			if living.is_empty():
				return false
			who = living[0]
			for one in living:
				if one.hp * who.max_hp < who.hp * one.max_hp:
					who = one
		Pouch.ENEMY:
			var foes:= _living_enemies().filter(func(one): return not one.hostage)
			if foes.is_empty():
				return false
			who = foes[0]
	return use_pouch(index, who)



func _pouch_apply(id: String, who: Combatant) -> void:
	var info: Dictionary = Pouch.ITEMS[id]
	var living:= _living_mercs()
	var merc: Merc = who as Merc
	var enemy: Enemy = who as Enemy
	if merc != null:
		if info.has("heal"):
			merc.hp = mini(merc.hp + merc.healed(int(info["heal"])), merc.max_hp)
		for status in info.get("cure", []):
			merc.statuses.erase(status)
		if info.has("cure_all"):
			for status in Fittings.BAD_STATUSES + [DAZE, "bleed", "dull", "bind"]:
				merc.statuses.erase(status)
		if info.has("resolve"):
			merc.add_status("resolve", int(info["resolve"]))
		if info.has("rally"):
			merc.add_status("rally", int(info["rally"]))
		if info.has("block"):
			var amount: int = int(info.get("block_shield", info["block"])) if merc.line() == "盾" else int(info["block"])
			merc.block += amount
			Tally.give_block(merc, merc, amount)
		if info.has("cover"):
			_start_taunt(merc)
		if info.has("armor_mend"):
			var top: int = int(full_armor.get(merc, 0)) + int(armor_missing.get(merc, 0))
			var add: int = clampi(top - merc.armor, 0, int(info["armor_mend"]))
			if add > 0:
				_note_armor_gain(merc, add)
				merc.armor += add
		if info.has("armor_break") and merc not in pouch_break:
			pouch_break.append(merc)
		if info.has("hide"):
			merc.add_status("hide", int(info["hide"]))
			if merc.line() == ROGUE_LINE and info.has("rogue_dodge"):
				merc.add_status("dodge", int(info["rogue_dodge"]))
	if enemy != null:

		var pouch_mult: float = POWDER_TIMES if info.get("powder", false) else 1.0
		if info.has("damage"):
			_pouch_hit(enemy, int(info["damage"]), pouch_mult)
		if info.has("side"):
			for near in keg_sides(enemy):
				if near != null and not near.hostage:
					_pouch_hit(near, int(info["side"]), pouch_mult)
		if info.has("knock") and not enemy.is_dead():
			enemy.add_status("knock", int(info["knock"]))
		if info.has("weak") and not enemy.is_dead():
			enemy.add_status("weak", int(info["weak"]))
		if info.has("bind") and not enemy.is_dead() and not _boss_head(enemy):
			enemy.add_status("bind", int(info["bind"]))
		if info.has("pull") and not enemy.is_dead():
			_move_enemy(enemy, true)
		if info.has("keg") and not enemy.is_dead():
			_put_keg(enemy, living[0] if not living.is_empty() else null, int(info["keg"]), int(info["keg"]), Pouch.item_name(id))
	if info.has("heal_all"):
		for one in living:
			one.hp = mini(one.hp + one.healed(int(info["heal_all"])), one.max_hp)
	if info.has("dodge_all"):
		for one in living:
			one.add_status("dodge", int(info["dodge_all"]))
	if info.has("poison_all"):
		for foe in _living_enemies():
			if not foe.hostage:
				foe.add_status("poison", int(info["poison_all"]))
	if info.has("arrows") and not living.is_empty():
		var archer: Merc = living[0]
		for one in living:
			if one.line() == "弓":
				archer = one
				break
		_make_arrows(archer, int(info["arrows_bow"]) if archer.line() == "弓" else int(info["arrows"]))
	if info.has("fence") and not living.is_empty():
		var builder: Merc = living[0]
		for one in living:
			if one.line() == "工兵":
				builder = one
				break
		var hp: int = int(info["fence_engineer"]) if builder.line() == "工兵" else int(info["fence"])
		_stand_fence({ "hp": hp, "max_hp": hp, "thorns": 0, "rebuild": 0, "sturdy": 0, "owner": builder, "name": Pouch.item_name(id) })
	if info.has("draw"):
		_draw_cards(int(info["draw"]))
	if info.has("energy"):
		energy += int(info["energy"])
		pouch_energy_debt += int(info.get("energy_debt", 0))
	if info.has("rise"):
		rise_flags += 1
		path_rise_info.append([0, 0])



func _pouch_hit(enemy: Enemy, amount: int, mult: float = 1.0) -> int:
	if amount <= 0 or enemy.is_dead():
		return 0
	var dealt:= enemy.take_damage(amount, false, -1, mult, mult)
	if not enemy.barrel.is_empty() and enemy not in pending_blasts:
		pending_blasts.append(enemy)
	if Effects.enabled and fx != null and enemies.has(enemy):
		var view:= _view_of(enemy)
		fx.float_text(view.body.get_global_rect().get_center() - Vector2(0, 20), str(dealt), WORK_HIT_COLOR, 26)
		view.recoil(1.0, 8.0)
	return dealt



func pouch_forecast(id: String) -> Dictionary:
	var out:= { "foes": {} }
	var info: Dictionary = Pouch.ITEMS.get(id, {})
	if not info.has("damage"):
		return out
	for enemy in _living_enemies():
		if enemy.hostage:
			continue
		var foe:= _sim_foe(enemy)
		var mult: float = POWDER_TIMES if info.get("powder", false) else 1.0
		_sim_strike(foe, int(info["damage"]), false, mult, mult, -1, false, null, false)
		out["foes"][enemy] = _foe_result(foe)
	return out





func _combo360_mid(card: CardData, user: Merc, target: Enemy, cond_hit: bool, guarded: Array, rallied: Array, debuffed: Array) -> void:
	if user.is_dead():
		return
	var foe: Enemy = target if target != null and not target.is_dead() else null
	var previous = playing.get("previous")
	var prev_merc: Merc = previous if previous is Merc and previous != user and not previous.is_dead() else null
	if cond_hit and card.cond_block_match and prev_merc != null:
		var high: int = maxi(user.block, prev_merc.block)
		for one in [user, prev_merc]:
			if one.block < high:
				one.block = high
				guarded.append(merc_views[one])
	if cond_hit and prev_merc != null:
		for id in card.cond_prev_statuses:
			prev_merc.add_status(id, int(card.cond_prev_statuses[id]))
		if not card.cond_prev_statuses.is_empty():
			rallied.append(merc_views[prev_merc])
	if cond_hit and not card.cond_partners_statuses.is_empty():
		for merc in _living_mercs():
			if Remake.is_any(merc, card.cond_with):
				for id in card.cond_partners_statuses:
					merc.add_status(id, int(card.cond_partners_statuses[id]))
				rallied.append(merc_views[merc])
	if cond_hit and card.cond_pull_front and foe != null and _move_enemy(foe, true):
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))
	if cond_hit and card.cond_push_more > 0 and foe != null:
		for i in card.cond_push_more:
			if foe.is_dead() or not _swap_enemy_back(foe):
				break
		if _view_of(foe) not in debuffed:
			debuffed.append(_view_of(foe))
	if cond_hit and card.cond_loot > 0:
		_path_add_loot(card.cond_loot, card.shown_name())
	if cond_hit and card.cond_focus_after > 0:
		combo360_focus[user] = int(combo360_focus.get(user, 0)) + card.cond_focus_after
	if card.focus_per_crew > 0:
		_path_gain_focus(user, card.focus_per_crew * _crew().size())
		rallied.append(merc_views[user])






const ASSASSIN_TIMES:= 2.0


func _assassin_key(merc: Combatant) -> String:
	return "assassin:%d" % merc.get_instance_id()



func assassin_left(merc: Combatant) -> bool:
	return merc is Merc and merc.path == "rg_dagger" and not turn_once.has(_assassin_key(merc))



func assassin_on(merc: Combatant, card: CardData) -> bool:
	return card != null and card.damage > 0 and assassin_left(merc) and merc.get_status("hide") > 0



func _path_times_396(attacker, target, card: CardData, steps) -> float:
	if not (attacker is Merc) or card == null or card.damage <= 0:
		return 1.0
	var factor:= 1.0
	if attacker.path == "rg_dagger" and attacker.get_status("hide") > 0 and assassin_left(attacker):
		factor += _times(steps, L.t("glossary.assassinate.name"), ASSASSIN_TIMES, current_hit <= 0, L.t("battle.calc.assassinate_note")) - 1.0

	if card.behind_times > 0 and target is Enemy:
		factor += _times(steps, "%s%s" % [card.shown_name(), L.t("battle.calc.behind")], card.behind_times / 100.0, behind_on(attacker, target), L.t("battle.calc.behind")) - 1.0
	return factor



func _path_kill_card_396(card: CardData, user: Merc) -> void:
	if user == null or user.is_dead():
		return
	var hide:= card.kill_hide
	var dodge:= 0
	for entry in _lasting_with("lasting_kill_hide", user):
		hide = true
		dodge += int(entry["card"].lasting_kill_hide)
	if hide:
		user.add_status("hide", 1)
	if dodge > 0:
		user.add_status("dodge", dodge)
	if (hide or dodge > 0) and Effects.enabled and fx != null and merc_views.has(user):
		fx.rally([merc_views[user]], Effects.WEAKEN_COLOR)







var behind_fx_count:= 0

var behind_marked:= 0


func _on_behind_fx(_view: CombatantView) -> void:
	behind_fx_count += 1

	_play_sound("fx_thrust", 0.62)










const MERC_DRAG_START:= 12.0

var merc_drag_from: Merc = null
var merc_drag_press:= Vector2.ZERO
var merc_dragging:= false
var merc_drag_to:= -1

var merc_drag_ghost: Control
var merc_drag_frame: Panel
var merc_drag_cost: Label



func merc_drag_allowed() -> bool:
	return not battle_over and not input_locked and not enemy_phase and not picking_now() and discard_pending <= 0 \
		and not (boss_intro != null and is_instance_valid(boss_intro)) and swallow_wait.is_empty()



func _merc_at(at: Vector2) -> Merc:
	for merc in _living_mercs():
		if merc_views.has(merc) and is_instance_valid(merc_views[merc]) and merc_views[merc].get_global_rect().has_point(at):
			return merc
	return null



func _merc_drag_input(event: InputEvent) -> bool:
	if merc_dragging:
		var cancel: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT) \
		or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE)
		if cancel or not merc_drag_allowed() or merc_drag_from == null or merc_drag_from.is_dead():
			merc_drag_cancel()
			get_viewport().set_input_as_handled()
			return true
		if event is InputEventMouseMotion:
			_merc_drag_move(event.position)
			get_viewport().set_input_as_handled()
			return true
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_act("_drag_swap", [_ref(merc_drag_from), merc_drag_to])
			get_viewport().set_input_as_handled()
			return true
		return false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and merc_drag_allowed():
			merc_drag_from = _merc_at(event.position)
			merc_drag_press = event.position
		elif not event.pressed:
			merc_drag_from = null
		return false
	if event is InputEventMouseMotion and merc_drag_from != null and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		if event.position.distance_to(merc_drag_press) >= MERC_DRAG_START and merc_drag_allowed() and _living_mercs().size() > 1:
			merc_drag_begin(merc_drag_from)
			_merc_drag_move(event.position)
			get_viewport().set_input_as_handled()
			return true
	return false



func merc_drag_begin(merc: Merc) -> void:
	merc_drag_cancel()
	if merc == null or not merc_views.has(merc):
		return
	merc_drag_from = merc
	merc_dragging = true
	merc_drag_to = -1
	_hide_tooltip()
	var view: CombatantView = merc_views[merc]
	view.modulate.a = 0.45

	var ghost:= PanelContainer.new()
	ghost.name = "MercDragGhost"
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ghost_style:= StyleBoxFlat.new()
	ghost_style.bg_color = Color(0.12, 0.1, 0.08, 0.92)
	ghost_style.border_color = Color(1.0, 0.82, 0.3)
	ghost_style.set_border_width_all(2)
	ghost_style.set_corner_radius_all(6)
	ghost_style.content_margin_left = 10
	ghost_style.content_margin_right = 10
	ghost_style.content_margin_top = 4
	ghost_style.content_margin_bottom = 4
	ghost.add_theme_stylebox_override("panel", ghost_style)
	var ghost_label:= UI.make_label("⇄ " + MercTypes.shown_name(merc.display_name), 18)
	ghost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.add_child(ghost_label)
	ghost.z_index = 60
	add_child(ghost)
	merc_drag_ghost = ghost

	merc_drag_frame = Panel.new()
	merc_drag_frame.name = "MercDragFrame"
	merc_drag_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame_style:= StyleBoxFlat.new()
	frame_style.bg_color = Color(1.0, 0.82, 0.3, 0.12)
	frame_style.border_color = Color(1.0, 0.82, 0.3)
	frame_style.set_border_width_all(4)
	frame_style.set_corner_radius_all(8)
	merc_drag_frame.add_theme_stylebox_override("panel", frame_style)
	merc_drag_frame.z_index = 55
	merc_drag_frame.visible = false
	add_child(merc_drag_frame)
	merc_drag_cost = UI.make_label("", 20)
	merc_drag_cost.name = "MercDragCost"
	merc_drag_cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	merc_drag_cost.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	merc_drag_cost.add_theme_constant_override("outline_size", 6)
	merc_drag_cost.z_index = 61
	merc_drag_cost.visible = false
	add_child(merc_drag_cost)
	message_label.text = L.t("battle.msg.drag_swap")



func merc_drag_move(at: Vector2) -> void:
	_merc_drag_move(at)


func _merc_drag_move(at: Vector2) -> void:
	if merc_drag_ghost != null and is_instance_valid(merc_drag_ghost):
		merc_drag_ghost.reset_size()
		merc_drag_ghost.global_position = at + Vector2(-merc_drag_ghost.size.x / 2, -merc_drag_ghost.size.y - 14)
	var over:= _merc_at(at)
	merc_drag_to = _living_mercs().find(over) if over != null and over != merc_drag_from else -1
	merc_drag_show(merc_drag_to)



func merc_drag_show(to: int) -> void:
	if merc_drag_frame == null or not is_instance_valid(merc_drag_frame):
		return
	var living:= _living_mercs()
	if to < 0 or to >= living.size() or not merc_views.has(living[to]):
		merc_drag_frame.visible = false
		merc_drag_cost.visible = false
		return
	var rect: Rect2 = merc_views[living[to]].get_global_rect()
	merc_drag_frame.visible = true
	merc_drag_frame.global_position = rect.position - Vector2(4, 4)
	merc_drag_frame.size = rect.size + Vector2(8, 8)
	var cost:= merc_drag_cost_of(living.find(merc_drag_from), to)
	merc_drag_cost.text = merc_drag_cost_text(cost)
	merc_drag_cost.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5) if cost <= energy else Color(1.0, 0.45, 0.4))
	merc_drag_cost.visible = true
	merc_drag_cost.reset_size()
	merc_drag_cost.global_position = Vector2(rect.get_center().x - merc_drag_cost.size.x / 2, maxf(rect.position.y - merc_drag_cost.size.y - 8, 4.0))



func merc_drag_cost_text(cost: int) -> String:
	if cost > energy:
		return L.t("battle.ui.drag_cost_short", { "cost": cost })
	return L.t("battle.ui.drag_cost_free") if cost <= 0 else L.t("battle.ui.drag_cost", { "cost": cost })




func merc_drag_cost_of(from: int, to: int) -> int:
	if from < 0 or to < 0 or from == to:
		return 0
	var keep_mercs:= mercs.duplicate()
	var keep_supply:= supply_swaps_left
	var keep_free:= free_swap_used
	var keep_rogue:= rogue_swap_used.duplicate()
	var keep_nimble:= nimble_swap_used.duplicate()
	var total:= 0
	var at:= from
	while at != to:
		var index: int = at if to > at else at - 1
		total += swap_cost(index)

		if supply_swaps_left > 0 and Supplies.stat("swap_free") <= 0:
			supply_swaps_left -= 1
		elif _free_swap_available():
			free_swap_used = true
		elif _nimble_free_merc(index) != null:
			nimble_swap_used.append(_nimble_free_merc(index))
		else:
			var rogue:= _rogue_free_merc(index)
			if rogue != null:
				rogue_swap_used.append(rogue)
		var front:= mercs[index]
		mercs[index] = mercs[index + 1]
		mercs[index + 1] = front
		at = index + 1 if to > at else index
	mercs.assign(keep_mercs)
	supply_swaps_left = keep_supply
	free_swap_used = keep_free
	rogue_swap_used.assign(keep_rogue)
	nimble_swap_used.assign(keep_nimble)
	return total



func merc_drag_drop(to: int) -> bool:
	var merc:= merc_drag_from
	merc_drag_cancel()
	if merc == null or merc.is_dead() or to < 0 or not merc_drag_allowed():
		return false
	var from:= _living_mercs().find(merc)
	if from < 0 or to == from or to >= _living_mercs().size():
		return false
	if merc_drag_cost_of(from, to) > energy:
		message_label.text = L.t("battle.msg.no_energy")
		return false
	var undo_before:= swap_undo.size()
	var at:= from
	while at != to:
		var index: int = at if to > at else at - 1
		if not swap_mercs(index):
			break
		at = index + 1 if to > at else index

	if swap_undo.size() > undo_before + 1:
		swap_undo.resize(undo_before + 1)
	return at != from



# 味方をドラッグして並びを替える（記録する手）。
func _drag_swap(merc: Merc, to: int) -> void:
	if merc == null:
		merc_drag_cancel()
		return
	merc_drag_from = merc
	merc_drag_drop(to)



func merc_drag_cancel() -> void:
	if merc_drag_from != null and merc_views.has(merc_drag_from) and is_instance_valid(merc_views[merc_drag_from]):
		merc_views[merc_drag_from].modulate.a = 1.0
	if merc_dragging and message_label != null and message_label.text == L.t("battle.msg.drag_swap"):
		message_label.text = ""
	merc_dragging = false
	merc_drag_from = null
	merc_drag_to = -1
	for node in [merc_drag_ghost, merc_drag_frame, merc_drag_cost]:
		if node != null and is_instance_valid(node):
			node.queue_free()
	merc_drag_ghost = null
	merc_drag_frame = null
	merc_drag_cost = null









var foe_ignores_sturdy:= false

var merc_bleed_fresh: Array = []

var last_master_banner:= ""

var first_hit_taken: Array = []
var old_warrior_used: Array = []
var old_warrior_now: Array = []



func _setup_master_foes() -> void:
	for enemy in enemies:
		if enemy.master_gear != "" and not enemy.hostage:
			MasterFoes.setup(enemy, Run.act, Enemy.armor_enabled)



func master_now(enemy: Enemy) -> bool:
	return enemy.master_live and not enemy.master_done and not enemy.master_tech.is_empty() and not enemy.is_dead()



func _master_action(enemy: Enemy) -> Dictionary:
	return MasterFoes.tech_action(enemy.master_gear, Run.act, fences.size())



func _turn_start_416_418() -> void:
	for enemy in enemies:
		enemy.master_live = not enemy.master_tech.is_empty() and not enemy.master_done and turn_number >= MasterFoes.TECH_TURN
	old_warrior_now.clear()
	for merc in mercs:
		if merc.get_status("bleed") > 0 and merc not in merc_bleed_fresh:
			merc.add_status("bleed", merc.get_status("bleed") / 2 - merc.get_status("bleed"))
	merc_bleed_fresh.clear()



func _master_fire(enemy: Enemy, action: Dictionary) -> void:
	var id:= String(action["master"])
	last_master_banner = MasterFoes.banner_text(id)
	_log(last_master_banner, MasterFoes.tech_text(id, Run.act), true)
	if action.get("rush_front", false) and _move_enemy(enemy, true):
		_log(L.t("mf.log.rushed", { "display_name": enemy.display_name }))
		_refresh_ui()
	if Effects.enabled and fx != null:
		fx.banner(last_master_banner, MasterFoes.GOLD, 34, 0.3, 1.0)
		fx.gather(_view_of(enemy), MasterFoes.GOLD)
		_play_sound("buff")
	if step_delay > 0 and is_inside_tree():
		await get_tree().create_timer(minf(step_delay, 0.6)).timeout



func _master_effects(enemy: Enemy, action: Dictionary, target: Merc, messages: PackedStringArray) -> void:
	enemy.master_done = true
	enemy.master_live = false
	var enemy_view:= _view_of(enemy)
	if action.get("self_repair", false):
		enemy.armor = maxi(enemy.armor, enemy.base_armor)
		messages.append(L.t("mf.msg.repair", { "display_name": enemy.display_name }))
		_play_sound("enemy_block")
		fx.guard([enemy_view])
	if action.get("smash_fences", false) and not fences.is_empty():
		for fence in fences.duplicate():
			fences.erase(fence)
			broken_fences.append(fence)
		messages.append(L.t("mf.msg.smash", { "display_name": enemy.display_name }))
		_log(L.t("battle.log.fence_broke"))
		_play_sound("fx_fall")
	if action.has("allies_cleanse"):
		for ally in _living_enemies():
			for id in action["allies_cleanse"]:
				ally.statuses.erase(id)
		messages.append(L.t("mf.msg.cleanse", { "display_name": enemy.display_name }))
	if action.has("heal_all"):
		for ally in _living_enemies():
			ally.hp = mini(ally.hp + int(action["heal_all"]), ally.max_hp)
		messages.append(L.t("mf.msg.heal", { "display_name": enemy.display_name, "n": action["heal_all"] }))
		_play_sound("buff")
		fx.rally(_views_of(_living_enemies()), Color(0.55, 0.9, 0.55))
	if action.has("poison_spread"):
		for merc in _living_mercs():
			var now:= merc.get_status("poison")
			merc.add_status("poison", now if now > 0 else int(action["poison_spread"]))
		messages.append(L.t("mf.msg.poison", { "display_name": enemy.display_name }))
		_play_sound("debuff")
		fx.poison(_views_of(_living_mercs()))
	if int(action.get("melee_reflect", 0)) > 0:
		enemy.melee_reflect = int(action["melee_reflect"])
		messages.append(L.t("mf.msg.reflect", { "display_name": enemy.display_name }))
	if action.get("player_statuses", {}).has("bleed") and target != null and target not in merc_bleed_fresh:
		merc_bleed_fresh.append(target)



func _master_strike_on(action: Dictionary, target: Combatant) -> void:
	if not action.has("master"):
		return
	foe_ignores_sturdy = action.get("ignore_sturdy", false)
	force_pierce = action.get("pierce", false)
	target.fence_times = 2.0 if action.get("fence_break", false) else 1.0
	if force_pierce:
		target.last_fenced = 0


func _master_strike_off(target: Combatant) -> void:
	foe_ignores_sturdy = false
	force_pierce = false
	target.fence_times = 1.0



func _master_base(action: Dictionary, target: Combatant, base: int) -> int:
	if action.get("execute_double", false) and target != null and target.hp * 2 <= target.max_hp:
		return base * 2
	return base



func _master_reflect(attacker: Combatant, target: Combatant, dealt: int, reach: int) -> void:
	if not (attacker is Merc and target is Enemy) or target.melee_reflect <= 0 or attacker.is_dead() or not Reach.is_melee(reach):
		return
	var back: int = (dealt + target.last_blocked + target.last_absorbed) * target.melee_reflect / 100
	if back <= 0:
		return
	var taken:= attacker.take_damage(back)
	_log(L.t("mf.log.reflect", { "display_name": target.display_name, "merc": MercTypes.shown_name(attacker.display_name), "n": taken }))
	if Effects.enabled and fx != null and merc_views.has(attacker):
		fx.float_text(_view_of(attacker).body.get_global_rect().get_center() - Vector2(0, 20), str(back), MasterFoes.GOLD, 22)



func _hurt_416_418(attacker: Combatant, target: Combatant, amount: float, steps) -> float:
	if target == null:
		return amount
	if attacker is Merc and target is Enemy and target.get_status("brace") > 0:
		amount *= _times(steps, Status.display_name("brace"), 0.5, true, "", "brace")
	if attacker is Enemy and target is Merc:
		var merc:= target as Merc
		if merc.gear_stat("first_hit_cut") > 0 and merc not in first_hit_taken:
			amount = maxf(amount - merc.gear_stat("first_hit_cut"), 0.0)
		if merc.gear_stat("hidden_half") > 0 and merc.get_status("hide") > 0:
			amount *= 0.5
		if merc in old_warrior_now:
			amount *= 0.5
	return amount



func _master_intent_parts(enemy: Enemy, target: Merc) -> Array:
	var action:= _action_of(enemy)
	var id:= String(action.get("master", enemy.master_gear))
	var shown:= _shown_action(enemy, target)
	if shown.has("damage"):
		shown["damage"] = _master_base(action, target, int(shown["damage"]))
	if action.has("provoke") and action.has("block"):
		shown["block"] = _block_amount(enemy, int(action["block"])) + _block_amount(enemy, _provoke_block(enemy))
	var parts: Array = EnemyTypes.intent_parts(shown).filter(func(part): return not part.has("label"))
	var tip:= MasterFoes.tip(id, Run.act)
	var head:= { "icon": "intent_self", "value": "", "title": MasterFoes.tech_name(id), "text": tip, "master": MasterFoes.tech_name(id) }
	if not parts.is_empty():
		head["icon"] = parts[0]["icon"]
		head["value"] = parts[0]["value"]
		parts.remove_at(0)
	elif action.has("smash_fences"):
		head["icon"] = "work_fence"
	elif action.has("heal_all"):
		head["icon"] = "intent_heal"
		head["value"] = str(action["heal_all"])
	elif action.has("poison_spread"):
		head["icon"] = "poison"
		head["value"] = str(action["poison_spread"])
	elif action.has("allies_cleanse"):
		head["icon"] = "intent_purge"
	elif action.has("self_repair"):
		head["icon"] = "intent_repair"

	var result: Array = [head]
	var hit_lines:= _intent_hit_lines(enemy)
	if EnemyTypes.targets_merc(action):
		var aim:= { "label": "→ %s" % (_fence_word() if _fence_takes(enemy) else MercTypes.shown_name(target.display_name)) }
		if not hit_lines.is_empty():
			aim["tip"] = "\n".join(hit_lines)
		result.append(aim)
	elif not hit_lines.is_empty():
		result.append({ "label": L.t("battle.fc.all_head"), "tip": "\n".join(hit_lines) })
	return result








func _gear_418_on_hit(user: Merc, enemy: Enemy) -> void:
	if user.weapon_stat("hidden_bind") > 0 and not enemy.is_dead() and _gear_cond_met("hidden", user, enemy, null) and _once_gear(user, "hidden_bind"):
		enemy.add_status("bind", user.weapon_stat("hidden_bind"))
		_log(L.t("battle.log.hidden_bind", { "display_name": MercTypes.shown_name(user.display_name), "item_name": Equipment.item_name(user.weapon), "enemy": enemy.display_name }))



func _gear_418_on_kill(merc: Merc, enemy: Enemy) -> void:
	if merc.weapon_stat("kill_gold_flat") > 0 and _once_gear(merc, "kill_gold_flat"):
		var gain:= merc.weapon_stat("kill_gold_flat")
		Run.earn("gear_lender", gain)
		_gear_notice(enemy, L.t("battle.fx.gold_plus", { "n": gain }), Color(1.0, 0.85, 0.35))
		_log(L.t("battle.log.gold_gear", { "item_name": Equipment.item_name(merc.weapon), "gain": gain }))
	if merc.weapon_stat("behind_kill_hide") > 0 and not merc.is_dead() and behind_on(merc, enemy) and _once_gear(merc, "behind_kill_hide"):
		merc.add_status("hide", merc.weapon_stat("behind_kill_hide"))
		_log(L.t("battle.log.night_hide", { "display_name": MercTypes.shown_name(merc.display_name), "item_name": Equipment.item_name(merc.weapon) }))



func _gear_418_struck(attacker: Combatant, target: Combatant, _dealt: int) -> void:
	if not (attacker is Enemy and target is Merc):
		return
	var merc:= target as Merc
	if merc.gear_stat("first_hit_cut") > 0 and merc not in first_hit_taken:
		first_hit_taken.append(merc)
	if merc.gear_stat("wounded_half") > 0 and merc not in old_warrior_used and not merc.is_dead() and merc.hp * 2 < merc.max_hp:
		old_warrior_used.append(merc)
		old_warrior_now.append(merc)
		_log(L.t("battle.log.old_warrior", { "display_name": MercTypes.shown_name(merc.display_name), "item_name": Equipment.item_name(merc.gear_with("wounded_half")) }))
		_gear_notice(merc, L.t("battle.fx.old_warrior"), Color(1.0, 0.82, 0.4))













const CARD_DRAG_START:= 20.0
const CARD_DRAG_SCALE:= 1.12
const CARD_DRAG_LINE_COLOR:= Color(1.0, 0.85, 0.3, 0.9)
const CARD_DRAG_BAD_COLOR:= Color(1.0, 0.25, 0.2)

var card_drag_index:= -1
var card_drag_press:= Vector2.ZERO
var card_dragging:= false
var card_drag_card: CardInstance = null

var card_drag_ghost: Control = null

var card_drag_layer: Control = null
var card_drag_at:= Vector2.ZERO
var card_drag_from:= Vector2.ZERO

var card_drag_lit: CombatantView = null

var card_drag_bad:= false

var touch_pick: CardInstance = null



func card_drag_allowed() -> bool:
	return not battle_over and not input_locked and discard_pending <= 0 and not keeping and not baton_picking and not stashing \
		and not merc_dragging and not enemy_phase and swallow_wait.is_empty() and not (is_instance_valid(boss_intro) and boss_intro.is_inside_tree())


func _card_drag_input(event: InputEvent) -> bool:
	if card_dragging:
		if event is InputEventMouseMotion:
			card_drag_move((event as InputEventMouseMotion).position)
			get_viewport().set_input_as_handled()
			return true
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			card_drag_drop((event as InputEventMouseButton).position)
			get_viewport().set_input_as_handled()
			return true
		var cancel: bool = (event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT) \
		or (event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE)
		if cancel or not card_drag_allowed():
			card_drag_cancel()
			get_viewport().set_input_as_handled()
			return true
		return false
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			card_drag_index = _hand_index_at((event as InputEventMouseButton).position) if card_drag_allowed() else -1
			card_drag_press = (event as InputEventMouseButton).position

			if card_drag_index < 0 and Settings.touch_mode() and _touch_on_nothing(card_drag_press):
				_act("_touch_cancel_pick", [])
		else:
			card_drag_index = -1
		return false
	if event is InputEventMouseMotion and card_drag_index >= 0 and ((event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		if (event as InputEventMouseMotion).position.distance_to(card_drag_press) >= CARD_DRAG_START and card_drag_allowed():
			card_drag_begin(card_drag_index)
			card_drag_move((event as InputEventMouseMotion).position)
			get_viewport().set_input_as_handled()
			return true
	return false



func _notification(what: int) -> void:

	if what == NOTIFICATION_READY:
		get_tree().create_timer(0.8).timeout.connect(func():
			if is_instance_valid(hand_box):
				hand_box.queue_sort())
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if hand_box != null and is_instance_valid(hand_box):
			hand_box.queue_sort.call_deferred()



func _hand_index_at(at: Vector2) -> int:
	for i in range(hand_buttons.size() - 1, -1, -1):
		var button = hand_buttons[i]
		if is_instance_valid(button) and (button as Control).is_visible_in_tree() and (button as Control).get_global_rect().has_point(at):


			var top: Control = load("res://scripts/hotkeys.gd").top_control_at(get_tree(), at)
			if top != null and top != button and not (button as Control).is_ancestor_of(top):
				return -1
			return i if i < hand.size() else -1
	return -1



func card_drag_begin(index: int) -> void:
	_card_drag_clear()
	if index < 0 or index >= hand.size():
		return
	card_dragging = true
	card_drag_index = index
	card_drag_card = hand[index]
	touch_pick = null
	_hide_tooltip()
	var card: CardData = card_drag_card.data
	card_drag_from = _hand_card_center(index)

	selected_skill = null
	selected_siege = -1
	pouch_picking = -1
	siege_kind_choice = ""
	var picks: bool = (card.needs_target() or card.needs_ally_target()) and not card.siege_card() and not card.fence_up and not card.unplayable
	selected_card = index if picks else -1
	_refresh_ui()
	_card_drag_hide_source()
	card_drag_layer = Control.new()
	card_drag_layer.name = "CardDragLayer"
	card_drag_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_drag_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_drag_layer.z_index = 60
	card_drag_layer.draw.connect(_draw_card_drag)
	add_child(card_drag_layer)
	card_drag_ghost = _make_card_face(card, card_drag_card.owner, card_drag_card.owner.display_name if card_drag_card.owner != null else "", card_cost(card_drag_card))
	card_drag_ghost.name = "CardDragGhost"
	_card_drag_ignore_mouse(card_drag_ghost)
	card_drag_ghost.size = CARD_SIZE
	card_drag_ghost.scale = Vector2.ONE * CARD_DRAG_SCALE
	card_drag_ghost.modulate.a = 0.92
	card_drag_layer.add_child(card_drag_ghost)
	card_drag_move(card_drag_from)


func _card_drag_ignore_mouse(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_card_drag_ignore_mouse(child)



func _card_drag_hide_source() -> void:
	if card_drag_card == null:
		return
	var index:= hand.find(card_drag_card)
	if index >= 0 and index < hand_buttons.size() and is_instance_valid(hand_buttons[index]):
		(hand_buttons[index] as Control).modulate.a = 0.0



func card_drag_move(at: Vector2) -> void:
	if not card_dragging or card_drag_card == null:
		return
	card_drag_at = at
	if card_drag_ghost != null and is_instance_valid(card_drag_ghost):

		var ghost_size:= CARD_SIZE * CARD_DRAG_SCALE
		var ghost_at:= at + Vector2(-ghost_size.x / 2.0, 34.0)

		card_drag_ghost.position = Vector2(clampf(ghost_at.x, 4.0, maxf(size.x - ghost_size.x - 4.0, 4.0)), clampf(ghost_at.y, 4.0, maxf(size.y - ghost_size.y - 4.0, 4.0)))
	if card_drag_lit != null and is_instance_valid(card_drag_lit):
		card_drag_lit.set_highlighted(false)
	card_drag_lit = null
	var spot:= card_drag_spot(at)
	card_drag_bad = not spot.is_empty() and not spot["ok"]
	if not spot.is_empty() and spot["ok"] and spot.get("view") != null:
		card_drag_lit = spot["view"]
		card_drag_lit.set_highlighted(true)
	if spot.get("enemy") != null:
		_set_hovered_enemy(spot["enemy"], true)
	elif hovered_enemy != null:
		_set_hovered_enemy(hovered_enemy, false)
	_card_drag_verdict(at)
	if card_drag_layer != null and is_instance_valid(card_drag_layer):
		card_drag_layer.queue_redraw()



func _card_drag_verdict(at: Vector2) -> void:
	if card_drag_layer == null or not is_instance_valid(card_drag_layer) or card_drag_ghost == null or not is_instance_valid(card_drag_ghost):
		return
	var play:= card_drag_would_play(at)
	var tag:= card_drag_layer.get_node_or_null("DragVerdict") as Label
	if tag == null:
		tag = UI.make_label("", 22)
		tag.name = "DragVerdict"
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
		tag.add_theme_constant_override("outline_size", 6)
		card_drag_layer.add_child(tag)
	tag.text = L.t("battle.drag.play") if play else L.t("battle.drag.back")
	tag.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3) if play else Color(0.78, 0.8, 0.86))
	var band:= StyleBoxFlat.new()
	band.bg_color = Color(0.25, 0.18, 0.04, 0.92) if play else Color(0.1, 0.11, 0.15, 0.88)
	band.border_color = Color(1.0, 0.85, 0.3) if play else Color(0.45, 0.48, 0.56)
	band.set_border_width_all(2)
	band.set_corner_radius_all(6)
	band.content_margin_left = 8
	band.content_margin_right = 8
	tag.add_theme_stylebox_override("normal", band)
	tag.reset_size()
	var ghost_rect:= Rect2(card_drag_ghost.position, CARD_SIZE * CARD_DRAG_SCALE)
	tag.position = Vector2(ghost_rect.get_center().x - tag.size.x / 2.0, ghost_rect.position.y + ghost_rect.size.y * 0.42)
	card_drag_ghost.modulate = Color(1.15, 1.1, 0.9, 1.0) if play else Color(0.75, 0.75, 0.8, 0.85)
	card_drag_play_now = play

	card_drag_layer.queue_redraw()



var card_drag_play_now:= false



func card_drag_spot(at: Vector2) -> Dictionary:
	if card_drag_card == null:
		return {}
	var card: CardData = card_drag_card.data
	var user: Merc = card_drag_card.owner
	var tile_card: bool = trap_tile_card(card)
	if card.needs_target() or tile_card or card.siege_volley:
		for i in enemies.size():
			var enemy: Enemy = enemies[i]
			if enemy.is_dead() or i >= enemy_views.size() or not is_instance_valid(enemy_views[i]):
				continue
			if not (enemy_views[i] as Control).get_global_rect().has_point(at):
				continue
			var ok: bool = true
			if tile_card:
				ok = _line_enemies().find(enemy) in trap_pick_tiles()
			elif card.needs_target() and not card.siege_card():
				var pool: Array = _living_enemies() if card.any_target else _card_pool(card, user)
				ok = enemy in pool and not enemy_hidden(enemy, card, user)
			return { "view": enemy_views[i], "enemy": enemy, "ok": ok, "tile": _line_enemies().find(enemy) }
		if tile_card:
			for node in find_children("TrapPickTile*", "Control", true, false):
				var frame:= node as Control
				if frame.is_visible_in_tree() and frame.get_global_rect().has_point(at):
					var tile:= int(String(frame.name).trim_prefix("TrapPickTile"))
					return { "view": null, "tile": tile, "ok": tile in trap_pick_tiles() }
	if card.needs_ally_target():
		for merc in _living_mercs():
			if merc_views.has(merc) and (merc_views[merc] as Control).get_global_rect().has_point(at):
				return { "view": merc_views[merc], "merc": merc, "ok": true }
	return {}




func card_drag_in_field(at: Vector2) -> bool:
	return at.y < card_drag_play_line()



func card_drag_play_line() -> float:
	var room:= find_child("FieldRoom", true, false) as Control
	if room != null and room.is_inside_tree():
		var r:= room.get_global_rect()
		return r.position.y + r.size.y * CARD_DRAG_PLAY_DEPTH
	if hand_box != null and hand_box.is_inside_tree():
		return hand_box.get_global_rect().position.y - 120.0
	return size.y * 0.4



const CARD_DRAG_PLAY_DEPTH:= 0.5



func card_drag_would_play(at: Vector2) -> bool:
	if card_drag_card == null:
		return false
	var card: CardData = card_drag_card.data
	var spot:= card_drag_spot(at)
	var aimed: bool = card.needs_target() or card.needs_ally_target() or trap_tile_card(card)
	if aimed and not card.siege_card() and not card.fence_up:
		return not spot.is_empty() and spot["ok"]
	return card_drag_in_field(at) or (not spot.is_empty() and spot["ok"])



func card_drag_block(instance: CardInstance) -> String:
	var card: CardData = instance.data
	if card.unplayable:
		return L.t("battle.msg.unplayable", { "shown_name": card.shown_name() })
	if card_cost(instance) > energy:
		return L.t("battle.msg.no_energy")
	if instance.owner != null and card_block_reason(card, instance.owner) != "":
		return card_block_reason(card, instance.owner)
	return ""



func card_drag_drop(at: Vector2) -> bool:
	if not card_dragging or card_drag_card == null:
		_card_drag_clear()
		return false
	var instance: CardInstance = card_drag_card
	var spot:= card_drag_spot(at)
	_card_drag_clear()
	var index:= hand.find(instance)
	if index < 0:
		_refresh_ui()
		return false
	var card: CardData = instance.data
	var in_field:= card_drag_in_field(at)

	var aimed: bool = card.needs_target() or card.needs_ally_target() or trap_tile_card(card)
	if (not in_field and spot.is_empty()) or (aimed and not card.siege_card() and not card.fence_up and spot.is_empty()):
		_card_drag_back(index, "")
		return false
	var reason:= card_drag_block(instance)
	if reason == "" and not spot.is_empty() and not spot["ok"]:
		var enemy: Enemy = spot.get("enemy")
		reason = L.t("battle.msg.target_hidden", { "display_name": enemy.display_name }) if enemy != null and enemy_hidden(enemy, card, instance.owner) else L.t("battle.msg.out_of_reach")
	if reason != "":
		_card_drag_back(index, reason, true)
		return false
	if card.siege_card() or card.fence_up:

		_act("_drag_play", [index, "press", null])
		if selected_card == index and hand.has(instance):
			_card_drag_click_at.call_deferred(at)
		return not hand.has(instance)
	if trap_tile_card(card):
		_act("_drag_play", [index, "tile", int(spot["tile"])])
	elif card.needs_target():
		_act("_drag_play", [index, "enemy", _ref(spot["enemy"])])
	elif card.needs_ally_target():
		_act("_drag_play", [index, "ally", _ref(spot["merc"])])
	else:
		_act("_drag_play", [index, "", null])
	if hand.has(instance) and hand.find(instance) == index:

		_card_drag_back(index, message_label.text, true)
		return false
	return true



# カードをドラッグして使う（記録する手）。
func _drag_play(index: int, kind: String, what) -> void:
	match kind:
		"press":
			selected_card = -1
			siege_kind_choice = ""
			_on_card_pressed(index)
		"tile":
			selected_card = index
			pick_trap_tile(int(what))
		"enemy":
			selected_card = index
			play_card(index, what)
		"ally":
			selected_card = index
			play_card(index, null, what)
		_:
			play_card(index)



func card_drag_cancel() -> void:
	var instance: CardInstance = card_drag_card
	_card_drag_clear()
	var index:= hand.find(instance) if instance != null else -1
	if index >= 0:
		_card_drag_back(index, "")
	else:
		_refresh_ui()



func _card_drag_back(index: int, reason: String, shake: bool = false) -> void:
	selected_card = -1
	message_label.text = reason
	if hovered_enemy != null:
		_set_hovered_enemy(hovered_enemy, false)
	_refresh_ui()
	if index < 0 or index >= hand_buttons.size() or not is_instance_valid(hand_buttons[index]):
		return
	var button: Control = hand_buttons[index]
	if shake:
		Sfx.play("deny")

		var button_ref: WeakRef = weakref(button)
		get_tree().process_frame.connect(func() -> void:
			var button_now: Control = button_ref.get_ref()
			if button_now == null or not button_now.is_inside_tree():
				return
			_card_shake(button_now), CONNECT_ONE_SHOT)
	else:

		button.modulate.a = 0.0
		var tween:= button.create_tween()
		tween.tween_property(button, "modulate:a", 1.0, 0.12)



func _card_shake(button: Control) -> void:
	var x:= button.position.x
	var tween:= button.create_tween()
	for step in [8.0, -8.0, 5.0, -5.0, 0.0]:
		tween.tween_property(button, "position:x", x + step, 0.05)



func _card_drag_clear() -> void:
	card_dragging = false
	card_drag_index = -1
	card_drag_card = null
	card_drag_bad = false
	if card_drag_lit != null and is_instance_valid(card_drag_lit):
		card_drag_lit.set_highlighted(false)
	card_drag_lit = null
	if card_drag_layer != null and is_instance_valid(card_drag_layer):
		remove_child(card_drag_layer)
		card_drag_layer.queue_free()
	card_drag_layer = null
	card_drag_ghost = null



func _card_drag_click_at(at: Vector2) -> void:
	if not is_inside_tree():
		return
	for pressed in [true, false]:
		var event:= InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = at
		event.global_position = at
		get_viewport().push_input(event, true)



func _draw_card_drag() -> void:
	if not card_dragging or card_drag_card == null or card_drag_layer == null:
		return
	var card: CardData = card_drag_card.data

	var aimed_card: bool = card.needs_target() or card.needs_ally_target() or trap_tile_card(card)
	if not aimed_card or card.siege_card() or card.fence_up:
		var line_y:= card_drag_play_line()
		var line_color:= Color(1.0, 0.85, 0.3, 0.85) if card_drag_play_now else Color(0.8, 0.82, 0.9, 0.45)
		var x:= 40.0
		while x < size.x - 40.0:
			card_drag_layer.draw_line(Vector2(x, line_y), Vector2(minf(x + 18.0, size.x - 40.0), line_y), line_color, 3.0, true)
			x += 30.0
	if card.needs_target() or trap_tile_card(card) or card.siege_volley:
		var from:= card_drag_from
		var to:= card_drag_at
		if from.distance_to(to) > 30.0:
			var color:= CARD_DRAG_BAD_COLOR if card_drag_bad else CARD_DRAG_LINE_COLOR
			var dir:= (to - from).normalized()
			var tip:= to - dir * 6.0
			card_drag_layer.draw_line(from, tip - dir * 14.0, Color(0, 0, 0, 0.5), 8.0, true)
			card_drag_layer.draw_line(from, tip - dir * 14.0, color, 4.0, true)
			var side:= Vector2(-dir.y, dir.x) * 11.0
			card_drag_layer.draw_colored_polygon(PackedVector2Array([tip, tip - dir * 20.0 + side, tip - dir * 20.0 - side]), color)
	if card_drag_bad:
		var mark:= card_drag_at + Vector2(0, -40.0)
		mark.y = maxf(mark.y, 30.0)
		var arm:= 18.0
		for line in [[Vector2(-arm, -arm), Vector2(arm, arm)], [Vector2(arm, -arm), Vector2(-arm, arm)]]:
			card_drag_layer.draw_line(mark + line[0], mark + line[1], Color(0, 0, 0, 0.6), 11.0, true)
			card_drag_layer.draw_line(mark + line[0], mark + line[1], CARD_DRAG_BAD_COLOR, 7.0, true)



func _touch_card_detail(index: int) -> void:
	if index < 0 or index >= hand.size():
		return
	var instance: CardInstance = hand[index]
	get_tree().process_frame.connect(func() -> void:
		var at:= hand.find(instance)
		if at < 0 or at >= hand_buttons.size() or not is_instance_valid(hand_buttons[at]):
			return
		_show_card_detail(hand_buttons[at], instance.data, instance.owner, true), CONNECT_ONE_SHOT)



func _touch_on_nothing(at: Vector2) -> bool:
	var keys:= get_node_or_null("/root/Hotkeys")
	if keys == null:
		return false
	var top: Control = keys.touch_control_at(at)
	var node: Node = top
	while node is Control:
		if node == self:
			return true
		if node is BaseButton or node is CombatantView or node.has_meta("detail") or (node as Control).tooltip_text != "" \
		or not (node as Control).gui_input.get_connections().is_empty():
			return false
		node = node.get_parent()
	return true



func _touch_cancel_pick() -> void:
	if selected_card < 0 and selected_skill == null and selected_siege < 0 and pouch_picking < 0 and touch_pick == null:
		return
	touch_pick = null
	pouch_picking = -1
	selected_card = -1
	selected_skill = null
	selected_siege = -1
	siege_kind_choice = ""
	message_label.text = ""
	Guide.close_hint(self)
	_hide_tooltip()
	_refresh_ui()






func _corpse_rect() -> Rect2:
	if corpse_view == null or not is_instance_valid(corpse_view):
		return Rect2()
	var picture = corpse_view.get_meta("picture") if corpse_view.has_meta("picture") else null
	if picture is Control and is_instance_valid(picture):
		return (picture as Control).get_global_rect()
	return corpse_view.get_global_rect()




func _necro_fx_opts() -> Dictionary:
	var bones:= []
	for merc in _living_mercs():
		if merc.undead and not merc.escort and not DeadBand.is_necromancer(merc) and merc_views.has(merc) and merc_views[merc].visible:
			bones.append(merc_views[merc])
	var opts:= { "bones": bones, "foes": _views_of(_living_enemies()), "allies": _views_of(_living_mercs()) }
	var necro:= DeadBand.necromancer(mercs)
	if necro != null and merc_views.has(necro):
		opts["necro"] = [merc_views[necro]]
	if corpse_view != null and is_instance_valid(corpse_view) and corpse_view.is_visible_in_tree():
		opts["corpse"] = _corpse_rect()
	opts.merge(necro_fx, true)
	return opts




func _necro_trick(kind: String, at, opts: Dictionary = {}) -> void:
	if not Effects.card_fx_on() or fx == null or not is_instance_valid(fx) or not is_inside_tree():
		return
	_necro_trick_now.call_deferred(kind, at, opts)


func _necro_trick_now(kind: String, at, opts: Dictionary) -> void:
	if not is_inside_tree():
		return
	if at is Callable:
		at = (at as Callable).call()
	if at == null or (at is Rect2 and (at as Rect2).size == Vector2.ZERO):
		return
	if at is Combatant and not merc_views.has(at) and not enemies.has(at):
		return
	var all:= _necro_fx_opts()
	all.erase("from_rects")
	all.erase("to_rect")
	all.erase("crumbled")
	all.merge(opts, true)
	_trick(kind, at, all)


func _necro_bone(user: Merc, most_hp: bool) -> Merc:
	var found: Merc = null
	for merc in _living_mercs():
		if merc == user or not merc.undead or merc.escort:
			continue
		if found == null or (merc.hp > found.hp if most_hp else merc.hp < found.hp):
			found = merc
	return found


func _necro_bones(card: CardData, user: Merc) -> void:
	necro_spent_hp = -1
	necro_spent_tier = -1
	necro_spent_max = -1
	if card.bone_cost:

		var pick = necro_pick if necro_pick != null and _bone_options(user).has(necro_pick) else _necro_auto_pick(user)
		necro_pick = null
		var bone: Merc = pick as Merc if pick is Merc else null
		var to_corpse: bool = pick is String and pick == CORPSE_PICK

		if (bone != null or to_corpse) and DeadBand.reached(DeadBand.STEP_FREE_BONE) and not necro_free_used and DeadBand.is_necromancer(user):
			necro_free_used = true
			necro_spent_hp = DeadBand.CORPSE_HP if to_corpse else bone.hp
			necro_spent_tier = DeadBand.CORPSE_TIER if to_corpse else bone.tier
			necro_spent_max = DeadBand.CORPSE_HP if to_corpse else bone.max_hp
			_log(L.t("dead470.log.free_bone", { "card": card.shown_name(), "step": DeadBand.STEP_FREE_BONE }))
			bone = null
			to_corpse = false

		if to_corpse:
			necro_spent_hp = DeadBand.CORPSE_HP
			necro_spent_tier = DeadBand.CORPSE_TIER
			necro_spent_max = DeadBand.CORPSE_HP
			_corpse_lose(DeadBand.CORPSE_HP)
			_log(L.t("r4875.log.corpse_burst", { "card": card.shown_name(), "n": DeadBand.corpse_count(int(corpse["hp"])) }), "", true)
			if Effects.enabled and corpse_view != null and is_instance_valid(corpse_view):
				fx._burst("shard", corpse_view.global_position + corpse_view.size / 2, Color(0.7, 0.75, 0.6), 12, 80.0, 0.5)

				necro_fx["crumbled"] = _corpse_rect()
				_trick("necro_crumble", _corpse_rect())
			_necro_crumbled_470(user, true)
		if bone != null:

			necro_spent_max = bone.max_hp
			necro_spent_hp = bone.hp
			necro_spent_tier = bone.tier

			DeadBand.note_crumbled(bone)
			bone.hp = 0
			_log(L.t("dead452.log.burst", { "name": MercTypes.shown_name(bone.display_name), "card": card.shown_name() }), "", true)
			if Effects.enabled and merc_views.has(bone):
				fx._burst("shard", merc_views[bone].global_position + merc_views[bone].size / 2, Color(0.9, 0.88, 0.75), 14, 90.0, 0.5)

				necro_fx["crumbled"] = merc_views[bone].body.get_global_rect()
				_trick("necro_crumble", merc_views[bone].body.get_global_rect())

			_necro_crumbled_470(user)
	if card.bone_wall:
		var wall:= _necro_bone(user, true)
		if wall != null:
			_move_merc(wall, true)
			_start_taunt(wall)
			_log(L.t("dead452.log.wall", { "name": MercTypes.shown_name(wall.display_name), "card": card.shown_name() }))










var necro_crumbled_turn:= false

var necro_free_used:= false

var necro_spent_hp:= -1
var necro_spent_tier:= -1

var necro_king:= false

var necro_torrent_used:= 0

var necro_undying:= false

var necro_marks: Array = []
var necro_marked_kills:= 0



func _necro_start_470() -> void:

	DeadBand.avatar_cut = 0
	if not DeadBand.active(mercs):
		return
	DeadBand.sync_body(mercs)

	_necro_start_487()

	if DeadBand.necro_perk(DeadBand.PERK_CORPSE_PILE, mercs):
		_corpse_summon(DeadBand.PILE_CORPSES)
	if not DeadBand.reached(DeadBand.STEP_BODY):
		return
	for merc in _living_mercs():
		if merc.undead and not merc.escort:
			merc.add_status("strength", DeadBand.SOUL_BONE_STRENGTH)
	_log(L.t("dead470.log.bone_strength", { "n": DeadBand.SOUL_BONE_STRENGTH, "step": DeadBand.STEP_BODY }))



func _necro_turn_470() -> void:
	necro_crumbled_turn = false
	necro_free_used = false

	necro_guardian = null

	corpse_shield = false
	corpse["block"] = 0



func _necro_gain_470(n: int) -> void:
	if n == 0 or not DeadBand.active(mercs):
		return
	var change: Array = DeadBand.add_souls(n, mercs)
	var necro:= DeadBand.necromancer(mercs)
	if n > 0:
		_log(L.t("dead470.log.gain", { "n": n, "total": Run.souls }))
		if Effects.enabled and fx != null and necro != null and merc_views.has(necro):
			fx.float_text(merc_views[necro].body.get_global_rect().get_center() - Vector2(0, 60), L.t("dead470.fx.gain", { "n": n }), Color(0.75, 0.92, 1.0), 18)

			_trick("necro_soul_gain", necro)
	var line:= DeadBand.change_line(change)
	if line != "":
		_log(line, "", true)
		message_label.text = line
	_refresh_count_badges()




func _necro_crumbled_470(_user: Merc, corpse_crumbled: bool = false) -> void:
	necro_crumbled_turn = true
	var necro:= DeadBand.necromancer(mercs)
	if necro == null or necro.is_dead():
		return

	if not corpse_crumbled and DeadBand.necro_perk(DeadBand.PERK_OFFERING_RUSH, mercs):
		_necro_rush_block(necro, DeadBand.RUSH_BONE_BLOCK)
	if DeadBand.soul_reaper(mercs):
		necro_reap_bonus += DeadBand.REAP_ATTACK
		_log(L.t("r4875.log.reap", { "n": DeadBand.REAP_ATTACK, "total": necro_reap_bonus }))
		if not corpse_crumbled:
			_necro_gain_470(DeadBand.REAP_SOULS)
	if DeadBand.reached(DeadBand.STEP_CRUMBLE):
		necro.block += DeadBand.SOUL_CRUMBLE_BLOCK
		Tally.give_block(necro, necro, DeadBand.SOUL_CRUMBLE_BLOCK)
		_log(L.t("dead470.log.bone_block", { "name": MercTypes.shown_name(necro.display_name), "n": DeadBand.SOUL_CRUMBLE_BLOCK }))
		if not corpse_crumbled:
			_necro_gain_470(1)
	if necro.tier < Techniques.FIRST_TIER:
		return
	var level:= DeadBand.tech_level()
	match necro.technique:
		"necro_dark_pact":

			if level >= 1 and not corpse_crumbled:
				_necro_gain_470(1)
			var hand_before:= hand.size()
			_draw_cards(2 if level >= 3 else 1)
			if level >= 2:
				for drawn in hand.slice(hand_before):
					remake_card_cut[drawn] = int(remake_card_cut.get(drawn, 0)) + 1
			_log(L.t("dead470.log.pact", { "n": hand.size() - hand_before }))
		"necro_grudge":

			var vuln: int = 2 if level >= 2 else 1
			var weak: int = 2 if level >= 2 else (1 if level >= 1 else 0)
			for enemy in _living_enemies():
				enemy.add_status("vulnerable", vuln)
				if weak > 0:
					enemy.add_status("weak", weak)
				if level >= 3:
					enemy.take_damage(DeadBand.GRUDGE_DAMAGE)
			_log(L.t("dead470.log.grudge", { "vuln": vuln, "weak": L.t("dead470.log.grudge_weak", { "n": weak }) if weak > 0 else "",
				"damage": L.t("dead470.log.grudge_damage", { "n": DeadBand.GRUDGE_DAMAGE }) if level >= 3 else "" }))



func _necro_base_470(card: CardData, user: Merc, value: int) -> int:
	match card.necro_trick:
		"spear":
			if necro_spent_hp >= 0:
				return necro_spent_hp

			var spear_pick = _necro_auto_pick(user)
			return spear_pick.hp if spear_pick is Merc else (DeadBand.CORPSE_HP if spear_pick != null else 0)
		"blast":
			var blast_tier:= necro_spent_tier
			if blast_tier < 0:
				var blast_pick = _necro_auto_pick(user)
				blast_tier = blast_pick.tier if blast_pick is Merc else (DeadBand.CORPSE_TIER if blast_pick != null else 0)
			return user.card_value(card, DeadBand.BLAST_PER_TIER) * blast_tier
		"march":
			return value * _living_mercs().filter(func(merc): return merc.undead and not merc.escort and merc != user).size()
		"sip":
			return value + Run.souls / DeadBand.SIP_PER * user.card_value(card, DeadBand.SIP_PLUS)

		"bullet":
			var bullet_max:= necro_spent_max
			if bullet_max < 0:
				var bullet_pick = _necro_auto_pick(user)
				bullet_max = bullet_pick.max_hp if bullet_pick is Merc else (DeadBand.CORPSE_HP if bullet_pick != null else 0)
			return bullet_max * card.necro_num / 100

		"kcharge":
			return value + user.card_value(card, CardData.KNIGHT_CHARGE_PER) * _necro_bone_count(user)
	return value




func _necro_times_470(card: CardData, target: Combatant, base: int, vulnerable: int, attacker: Combatant = null) -> int:
	var vuln: bool = vulnerable > 0 if vulnerable >= 0 else target.get_status("vulnerable") > 0
	match card.necro_trick:
		"bolt":
			return base * 2 if vuln else base

		"scythe":
			if target.hp * 4 <= target.max_hp:
				return base * 3
			if target.hp * 2 <= target.max_hp:
				return base * 2
			return base
		"final":
			if not (vuln and target.get_status("weak") > 0):
				return base

			var final_tier: int = attacker.card_tier() if attacker is Merc else 0
			return base * DeadBand.FINAL_TIMES + card.scaled(card.damage * DeadBand.FINAL_TIMES, final_tier) - card.scaled(card.damage, final_tier) * DeadBand.FINAL_TIMES
	return base



func necro_doom_works(target: Enemy) -> bool:
	return target != null and (necro_king or not (_boss_head(target) or target.is_elite()))



func _necro_play_470(card: CardData, user: Merc, target: Enemy, ally: Merc = null) -> void:
	if echoing:
		return

	if card.necro_trick in CardData.NECRO_487:
		_necro_play_487(card, user, ally)
		return

	if card.necro_trick in CardData.NECRO_5:
		_necro_play_4875(card, user, ally)
		return

	var torrent_gain: int = DeadBand.torrent_energy() if card.necro_trick == "torrent" else 0
	if card.soul_cost > 0:

		var soul_paid: int = DeadBand.card_soul_cost(card, mercs)
		var change: Array = DeadBand.add_souls(-soul_paid, mercs)
		_log(L.t("dead470.log.spend", { "card": card.shown_name(), "n": soul_paid, "left": Run.souls }), "", true)

		var spender: Merc = DeadBand.necromancer(mercs)
		if spender == null or not merc_views.has(spender):
			spender = user
		if soul_paid > 0 and Effects.enabled and fx != null and merc_views.has(spender):
			fx.float_text(merc_views[spender].body.get_global_rect().get_center() - Vector2(0, 60), L.t("dead470.fx.spend", { "n": soul_paid }), Color(0.75, 0.92, 1.0), 18)
			_trick("necro_soul_spend", spender)
		var line:= DeadBand.change_line(change)
		if line != "":
			_log(line, "", true)
		_refresh_count_badges()
	var user_name:= MercTypes.shown_name(user.display_name)

	if card.necro_trick in CardData.NECRO_490:
		_necro_play_490(card, user, target, ally)
		return

	if card.necro_trick in CardData.NECRO_489:
		_necro_play_489(card, user, target, ally)
		return
	match card.necro_trick:
		"torrent":

			necro_torrent_used += 1
			var gain: int = torrent_gain
			energy += gain
			_draw_cards(DeadBand.TORRENT_DRAW)
			_log(L.t("r488.log.torrent", { "card": card.shown_name(), "n": gain }))
		"shroud":
			if necro_crumbled_turn:
				var extra: int = user.card_value(card, DeadBand.SHROUD_EXTRA)
				user.block += extra
				Tally.give_block(user, user, extra)
				_log(L.t("dead470.log.shroud", { "card": card.shown_name(), "n": extra }))
		"king":
			necro_king = true
			for merc in _living_mercs():
				if merc.undead and not merc.escort:
					merc.add_status("strength", DeadBand.KING_STRENGTH)
			_log(L.t("dead470.log.king", { "n": DeadBand.KING_STRENGTH, "name": user_name }), "", true)
		"deepen":
			if target != null and not target.is_dead():
				for id in ["vulnerable", "weak"]:
					if target.get_status(id) > 0:
						target.add_status(id, target.get_status(id))
				_log(L.t("dead470.log.deepen", { "name": target.display_name, "vuln": target.get_status("vulnerable"), "weak": target.get_status("weak") }))

				var deep: int = target.get_status("vulnerable") + target.get_status("weak")
				if deep > 0:
					target.last_blocked = 0
					target.last_absorbed = 0
					var deep_dealt: int = target.lose_hp(deep)
					Tally.note_attack(user, target, null, deep_dealt)
					_log(L.t("dead470.log.deepen_hit", { "name": target.display_name, "n": deep_dealt }))
					if Effects.enabled and fx != null and _view_of(target) != null:
						fx.float_text(_view_of(target).body.get_global_rect().get_center() - Vector2(0, 30), str(deep_dealt), Color(0.75, 0.92, 1.0), 26)
		"mark":
			if target != null and target not in necro_marks:
				necro_marks.append(target)
				_log(L.t("dead470.log.mark", { "name": target.display_name }))
		"vessel":
			_necro_gain_470(DeadBand.VESSEL_SOULS)
		"doom":
			if target != null and not target.is_dead() and necro_doom_works(target):
				target.last_blocked = 0
				target.last_absorbed = 0
				var finished: int = target.lose_hp(target.hp)
				Tally.note_attack(user, target, null, finished)
				_log(L.t("dead470.log.doom", { "name": target.display_name }), "", true)
				if Effects.enabled and fx != null and _view_of(target) != null:
					fx.float_text(_view_of(target).body.get_global_rect().get_center() - Vector2(0, 46), card.shown_name(), Color(0.75, 0.92, 1.0), 26)
		"gate":
			_necro_gate_470()
		"undying":
			necro_undying = true
			_log(L.t("dead470.log.undying", { "name": user_name }), "", true)




func _necro_gate_470() -> void:
	var names: PackedStringArray = []
	var corpse_back:= _corpse_restore()
	if corpse_back > 0:
		names.append(L.t("r4875.corpse.count", { "n": corpse_back }))
	for merc in fallen.duplicate():
		if not merc.undead or merc.escort or merc.keystone:
			continue
		fallen.erase(merc)
		merc.statuses.clear()
		DeadBand.set_bone_hp(merc, merc.max_hp)
		for card_path in merc.cards:
			for i in merc.cards[card_path]:
				discard_pile.append(CardInstance.new(merc.card_data(card_path) if i == 0 else load(card_path) as CardData, merc))
		names.append(MercTypes.shown_name(merc.display_name))

		_necro_trick("necro_rise", merc)
	if corpse_back > 0 and names.size() == 1:
		_log(L.t("dead470.log.gate", { "names": names[0] }), "", true)
		return
	if names.is_empty():
		_log(L.t("dead470.log.gate_none"))
		return
	Supplies.fallen_now = fallen.size()

	var reordered:= _living_mercs()
	reordered.append_array(fallen)
	for merc in mercs:
		if merc.escort and merc.is_dead():
			reordered.append(merc)
	mercs = reordered
	_sync_party()
	_log(L.t("dead470.log.gate", { "names": L.t("battle.sep.comma").join(names) }), "", true)



func _necro_deaths_470(new_foes: Array, new_fallen: Array) -> void:

	_necro_release_489()
	if not DeadBand.active(mercs):
		return

	new_fallen = new_fallen.filter(func(one): return not one.history.get("necro_copy", false))
	var count:= new_fallen.size()
	var kills:= 0
	for enemy in new_foes:
		if enemy.surrendered:
			continue

		count += _necro_foe_souls(enemy)
		kills += 1
		if enemy in necro_marks:
			necro_marked_kills += 1

	_necro_deaths_4875(new_fallen, kills)
	_necro_gain_470(count)



func _necro_foe_souls(enemy: Enemy) -> int:
	if _boss_head(enemy):
		return DeadBand.BOSS_FOE_SOULS
	if enemy.is_elite() or enemy.tier >= DeadBand.BIG_FOE_TIER or enemy.is_leader or (String(contract.get("boss", "")) != "" and enemy.arrived_turn < 0):
		return DeadBand.BIG_FOE_SOULS
	return DeadBand.FOE_SOULS



func _necro_undying_470() -> void:
	if not necro_undying:
		return
	var necro:= DeadBand.necromancer(mercs)
	if necro == null or not necro.is_dead() or necro in fallen:
		return
	necro.hp = maxi(necro.max_hp / 2, 1)
	necro_undying = false

	_trick("necro_undying_saved", necro)
	message_label.text = L.t("dead470.log.undying_saved", { "name": MercTypes.shown_name(necro.display_name), "n": necro.hp })
	_log(message_label.text, "", true)



func _necro_after_win_470() -> PackedStringArray:
	var lines: PackedStringArray = []
	if not DeadBand.active(mercs):
		return lines
	if necro_marked_kills > 0 and not Run.raisable.is_empty():
		Run.raise_left += necro_marked_kills
		lines.append(L.t("dead470.log.mark_raise", { "n": necro_marked_kills }))
	var necro:= DeadBand.necromancer(mercs)
	if necro != null and not necro.is_dead() and necro.technique == "necro_soul_eater" and necro.tier >= Techniques.FIRST_TIER:
		var n: int = DeadBand.EATER_SOULS[DeadBand.tech_level()]
		var change: Array = DeadBand.add_souls(n, mercs)
		lines.append(L.t("dead470.log.eater", { "n": n }))
		var line:= DeadBand.change_line(change)
		if line != "":
			lines.append(line)
	return lines










var necro_guardian: Merc = null

var necro_line_bonus:= 0

var necro_splashing:= false



func _necro_bone_count(user: Merc) -> int:
	return _living_mercs().filter(func(merc): return merc.undead and not merc.escort and merc != user).size()



func _necro_ally_reason(card: CardData, ally: Merc) -> String:
	if ally == null or ally.is_dead() or not ally.undead or ally.escort:
		return L.t("r487.block.pick_bone")
	if card.necro_trick == "carve" and int(ally.history.get("carved", 0)) >= CardData.CARVE_MAX:
		return L.t("r487.block.carved", { "name": MercTypes.shown_name(ally.display_name), "n": CardData.CARVE_MAX })

	if card.necro_trick == "rebirth" and not DeadBand.can_forge(ally):
		return L.t("r490.block.rebirth_top")
	return ""



func _necro_start_487() -> void:
	for merc in _living_mercs():
		if merc.undead and not merc.escort and int(merc.history.get("carved", 0)) > 0:
			merc.add_status("strength", int(merc.history.get("carved", 0)))
	if not DeadBand.bone_master(mercs):
		return
	var guarded: Array = []

	for merc in _living_mercs():
		if merc.undead and not merc.escort:
			merc.kept_block += DeadBand.LORD_BLOCK
			guarded.append(merc)
	if not guarded.is_empty():
		_log(L.t("r487.log.lord_block", { "n": DeadBand.LORD_BLOCK }))



func _necro_play_487(card: CardData, user: Merc, ally: Merc) -> void:
	var user_name:= MercTypes.shown_name(user.display_name)
	match card.necro_trick:
		"order":

			var order_damage: int = user.card_value(card, CardData.BONE_ORDER_DAMAGE)
			var hits:= 0
			for bone in _living_mercs():
				if not bone.undead or bone.escort or bone == user or bone.is_dead():
					continue
				var front: Array = _living_enemies()
				if front.is_empty():
					break
				_attack(bone, front[0], order_damage, 1)
				hits += 1
			_log(L.t("r487.log.order", { "card": card.shown_name(), "n": hits }))
		"line":
			necro_line_bonus += CardData.DEAD_LINE_DAMAGE
			_log(L.t("r487.log.dead_line", { "n": CardData.DEAD_LINE_DAMAGE }), "", true)
		"carve":
			if ally != null and ally.undead and not ally.is_dead():
				ally.history["carved"] = mini(int(ally.history.get("carved", 0)) + 1, CardData.CARVE_MAX)
				ally.add_status("strength", 1)
				_log(L.t("r487.log.carve", { "name": MercTypes.shown_name(ally.display_name), "n": int(ally.history["carved"]) }), "", true)
		"kshield":
			var living:= _living_mercs()
			var shielded:= 0
			var back: int = user.card_value(card, CardData.KNIGHT_SHIELD_BACK)
			for bone in living.slice(living.find(user) + 1):
				if bone.undead and not bone.escort:
					bone.block += back
					Tally.give_block(user, bone, back)
					shielded += 1
			if shielded > 0:
				_log(L.t("r487.log.knight_shield", { "name": user_name, "n": back, "count": shielded }))
		"kguard":
			necro_guardian = user
			_log(L.t("r487.log.knight_guard", { "name": user_name }), "", true)



func _necro_splash_487(attacker: Merc, target: Enemy, dealt: int, line: Array) -> void:
	var at:= line.find(target)
	var amount: int = maxi(dealt * DeadBand.splash_percent(attacker) / 100, 1)
	necro_splashing = true
	var names: PackedStringArray = []
	for index in [at - 1, at + 1]:
		if index < 0 or index >= line.size():
			continue
		var side: Enemy = line[index]
		if side.is_dead():
			continue
		var hurt: int = side.take_damage(amount)
		Tally.note_attack(attacker, side, null, hurt)
		names.append(side.display_name)
		if Effects.enabled and fx != null and _view_of(side) != null:
			fx.float_text(_view_of(side).body.get_global_rect().get_center() - Vector2(0, 30), str(hurt), Color(0.9, 0.88, 0.75), 22)
	necro_splashing = false
	if not names.is_empty():
		_log(L.t("r487.log.splash", { "name": MercTypes.shown_name(attacker.display_name), "n": amount, "names": L.t("battle.sep.comma").join(names) }))



func _necro_castle_on(target: Merc) -> bool:
	var living:= _living_mercs()
	return not living.is_empty() and living[0] != target and DeadBand.giant_size(living[0]) >= DeadBand.GIANT_CASTLE_SIZE




func _necro_knight_rise_487() -> PackedStringArray:
	var lines: PackedStringArray = []

	for merc in mercs:
		if DeadBand.is_knight(merc) and not merc.is_dead():
			merc.history.erase("knight_crumbled")
	for merc in fallen.duplicate():
		if not DeadBand.knight_can_rise(merc):
			continue
		fallen.erase(merc)
		merc.statuses.clear()
		DeadBand.set_bone_hp(merc, DeadBand.knight_rise_hp(merc, mercs))
		_sync_party()
		lines.append(L.t("r487.after.knight_rise", { "name": MercTypes.shown_name(merc.display_name), "n": merc.hp }))
	return lines











const CORPSE_PICK:= "corpse"

const CORPSE_IMAGE:= "res://images/bone_corpse.png"
const CORPSE_COLOR:= Color(0.62, 0.72, 0.52)
const ALTAR_IMAGE:= "res://images/bone_altar.png"
const ALTAR_COLOR:= Color(0.62, 0.92, 0.78)

static var bone_pick_ask: bool = not Settings.script_run

var corpse:= { "hp": 0, "max_hp": 0, "block": 0, "sturdy": 0, "rebuild": 0, "corpse": true }

var corpse_seen:= 0
var corpse_hp_seen:= 0

var corpse_view: Control = null

var corpse_shield:= false

var necro_pick = null

var bone_pick_popup: Control = null

var necro_reap_bonus:= 0

var necro_brands: Array = []
var necro_brand_hits: Array = []

var altar_bones:= 0
var altar_open:= false
var altar_pending:= false
var altar_side: VBoxContainer = null
var altar_view: Control = null



func corpse_up() -> bool:
	return int(corpse["hp"]) > 0



func corpse_count() -> int:
	return DeadBand.corpse_count(int(corpse["hp"]))



func _fence_word() -> String:
	return L.t("r4875.corpse.word") if corpse_up() else L.t("battle.intent.fence")



func _front_layer_view() -> Control:
	if corpse_up() and corpse_view != null and is_instance_valid(corpse_view):
		return corpse_view
	if not fence_views.is_empty() and fence_views[0] != null and is_instance_valid(fence_views[0]):
		return fence_views[0]
	return null



func _corpse_summon(n: int) -> void:
	if n <= 0:
		return
	corpse["hp"] = int(corpse["hp"]) + n * DeadBand.CORPSE_HP
	corpse["max_hp"] = int(corpse["max_hp"]) + n * DeadBand.CORPSE_HP
	corpse_seen = corpse_count()
	corpse_hp_seen = int(corpse["hp"])
	_log(L.t("r4875.log.summon", { "n": n, "count": corpse_count(), "hp": corpse["hp"] }))
	if is_inside_tree() and fence_row != null:
		_refresh_fences()

	_necro_trick("necro_corpse_rise", func(): return _corpse_rect() if corpse_view != null and is_instance_valid(corpse_view) and corpse_view.is_visible_in_tree() else null, { "n": n })



func _corpse_lose(amount: int) -> void:
	corpse["hp"] = maxi(int(corpse["hp"]) - amount, 0)
	_corpse_settle(false)



func _corpse_take(amount: int, multiplier: float = 1.0) -> int:
	if not corpse_up() or amount <= 0:
		return 0
	var guard: Array = Combatant.soak(int(corpse.get("block", 0)), amount, multiplier)
	corpse["block"] = int(corpse.get("block", 0)) - guard[1]
	var through: int = mini(amount - guard[0], int(corpse["hp"]))
	corpse["hp"] = int(corpse["hp"]) - through
	_corpse_settle(true)
	return through




func _corpse_settle(from_hit: bool) -> void:
	var now:= corpse_count()
	var lost_hp: int = corpse_hp_seen - int(corpse["hp"])
	if now < corpse_seen:
		var lost: int = corpse_seen - now
		_altar_add(lost)

		if DeadBand.necro_perk(DeadBand.PERK_OFFERING_RUSH, mercs):
			var rush_necro: Merc = DeadBand.necromancer(mercs)
			if rush_necro != null and not rush_necro.is_dead():
				_necro_rush_block(rush_necro, DeadBand.RUSH_CORPSE_BLOCK * lost)
		if from_hit:
			_log(L.t("r4875.log.corpse_fell", { "n": lost, "count": now }))
	if not corpse_up():
		corpse["hp"] = 0
		corpse["block"] = 0
	if from_hit and lost_hp > 0:
		if L.t("r4875.strike.took", { "n": lost_hp }) not in strike_log:
			strike_log.append(L.t("r4875.strike.took", { "n": lost_hp }))
		if Effects.enabled and fx != null and corpse_view != null and is_instance_valid(corpse_view):
			fx.float_text(corpse_view.get_global_rect().get_center() - Vector2(0, 30), L.t("r4875.fx.minus", { "n": lost_hp }), CORPSE_COLOR.lightened(0.3), 22)
	corpse_seen = now
	corpse_hp_seen = int(corpse["hp"])
	if is_inside_tree() and fence_row != null:
		_refresh_fences()



func _corpse_restore() -> int:
	var max_hp: int = int(corpse["max_hp"])
	if max_hp <= int(corpse["hp"]):
		return 0
	var back: int = DeadBand.corpse_count(max_hp) - corpse_count()
	corpse["hp"] = max_hp
	corpse_seen = corpse_count()
	corpse_hp_seen = max_hp
	if is_inside_tree() and fence_row != null:
		_refresh_fences()
	return maxi(back, 1)



func _bone_options(user: Merc) -> Array:
	var options: Array = []
	for merc in _living_mercs():
		if merc != user and merc.undead and not merc.escort:
			options.append(merc)
	if corpse_up():
		options.append(CORPSE_PICK)
	return options



func _necro_auto_pick(user: Merc):
	if corpse_up():
		return CORPSE_PICK
	return _necro_bone(user, false)



func _open_bone_pick(index: int, target: Enemy, ally: Merc) -> void:
	_close_bone_pick()
	if index < 0 or index >= hand.size():
		return
	var card: CardData = hand[index].data
	var user: Merc = hand[index].owner
	var layer:= ColorRect.new()
	layer.name = "BonePickPopup"
	layer.color = Color(0, 0, 0, 0.45)
	layer.position = Vector2.ZERO
	layer.size = Vector2(1280, 720)
	layer.z_index = 32
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_act("_close_bone_pick", []))
	add_child(layer)
	bone_pick_popup = layer
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.11, 0.1, 0.97)
	style.border_color = CORPSE_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head:= UI.make_label(L.t("r489.pick.cling_head" if card.necro_trick == "cling" else "r4875.pick.head", { "card": card.shown_name() }), 18)
	head.custom_minimum_size.x = 640
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(head)
	var row:= HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 10)
	row.add_theme_constant_override("v_separation", 10)
	row.custom_minimum_size.x = 640
	box.add_child(row)

	for option in (_necro_free_bones(user) if card.necro_trick == "cling" else _bone_options(user)):
		var button:= Button.new()
		button.name = "BonePick_corpse" if option is String else "BonePick_bone"
		button.custom_minimum_size = Vector2(200, 80)
		button.focus_mode = Control.FOCUS_NONE
		var inner:= VBoxContainer.new()
		inner.set_anchors_preset(Control.PRESET_FULL_RECT)
		inner.offset_left = 8
		inner.offset_right = -8
		inner.offset_top = 6
		inner.offset_bottom = -6
		inner.add_theme_constant_override("separation", 2)
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(inner)
		var title_text: String = L.t("r4875.corpse.count", { "n": corpse_count() }) if option is String else MercTypes.shown_name((option as Merc).display_name)
		var info_text: String = L.t("r4875.pick.corpse_info", { "hp": DeadBand.CORPSE_HP, "tier": DeadBand.CORPSE_TIER }) if option is String \
		else L.t("r4875.pick.bone_info", { "hp": (option as Merc).hp, "max": (option as Merc).max_hp, "tier": (option as Merc).tier })
		var title:= UI.make_label(title_text, 15)
		title.custom_minimum_size.x = 184
		UI.fit_text(title, 15, 11)
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if option is String:
			title.add_theme_color_override("font_color", CORPSE_COLOR.lightened(0.25))
		inner.add_child(title)
		var info:= UI.make_label(info_text, 13)
		info.custom_minimum_size.x = 184
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_theme_color_override("font_color", Color(0.82, 0.85, 0.92))
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(info)
		button.pressed.connect(func(): _act("_choose_bone_pick", [index, _ref(target), _ref(ally), _ref(option)]))
		row.add_child(button)
	panel.reset_size()
	panel.position = ((Vector2(1280, 720) - panel.get_combined_minimum_size()) / 2.0).floor()


func _close_bone_pick() -> void:
	if bone_pick_popup != null and is_instance_valid(bone_pick_popup):
		bone_pick_popup.queue_free()
	bone_pick_popup = null



func _choose_bone_pick(index: int, target: Enemy, ally: Merc, option) -> void:
	_close_bone_pick()
	if index < 0 or index >= hand.size():
		return
	necro_pick = option
	play_card(index, target, ally)
	necro_pick = null



func _necro_play_4875(card: CardData, user: Merc, ally: Merc) -> void:
	match card.necro_trick:
		"corpse":
			_corpse_summon(card.corpse_summon)
		"corpse_x":
			_corpse_summon(maxi(card.x_value, 0))
		"shave":
			if ally != null and ally.undead and not ally.is_dead():
				var cut: int = maxi(ally.hp - 1, 0)
				DeadBand.set_bone_hp(ally, ally.hp - cut)
				var made: int = cut / DeadBand.CORPSE_HP
				_log(L.t("r4875.log.shave", { "name": MercTypes.shown_name(ally.display_name), "cut": cut, "n": made }))
				_corpse_summon(made)
		"cshield":
			corpse_shield = true
			_log(L.t("r4875.log.cshield"), "", true)
		"puppet":
			var hits:= 0
			var puppet_damage: int = user.card_value(card, DeadBand.CORPSE_PUPPET_DAMAGE)
			for i in corpse_count():
				var front: Array = _living_enemies()
				if front.is_empty():
					break
				_work_hit(user, front[0], puppet_damage, 1.0, 1.0, card)
				hits += 1
			_log(L.t("r4875.log.puppet", { "n": hits, "damage": puppet_damage }))
		"rotwall":
			var necro: Merc = DeadBand.necromancer(mercs)
			var keeper: Merc = necro if necro != null and not necro.is_dead() else user
			var wall: int = user.card_value(card, DeadBand.CORPSE_WALL_BLOCK) * corpse_count()
			if wall > 0:
				keeper.block += wall
				Tally.give_block(user, keeper, wall)
				_log(L.t("r4875.log.rotwall", { "name": MercTypes.shown_name(keeper.display_name), "n": wall }))
		"chain":
			var count:= corpse_count()
			if count > 0:
				_corpse_lose(int(corpse["hp"]))
				var blast: int = user.card_value(card, DeadBand.CORPSE_CHAIN_DAMAGE) * count
				for enemy in _living_enemies():
					_work_hit(user, enemy, blast, 1.0, 1.0, card)
				_log(L.t("r4875.log.chain", { "n": count, "damage": blast }), "", true)
		"brand":
			if ally != null and ally.undead and not ally.is_dead() and ally not in necro_brands:
				necro_brands.append(ally)
				_log(L.t("r4875.log.brand", { "name": MercTypes.shown_name(ally.display_name), "n": ally.max_hp }))



func _necro_deaths_4875(new_fallen: Array, kills: int) -> void:
	for merc in new_fallen:
		if not merc.undead or merc.escort or merc.keystone:
			continue
		_altar_add(1)

		_necro_bond_4877(merc)
		if merc in necro_brands:
			necro_brands.erase(merc)
			necro_brand_hits.append(merc.max_hp)
	if kills <= 0:
		return
	var add:= 0
	if DeadBand.soul_reaper(mercs) and not necro_kingdom:
		add += kills * DeadBand.REAP_KILL_CORPSES
	for entry in _lasting_with("lasting_corpse_kill"):
		add += kills * int(entry["card"].lasting_corpse_kill)
		_lfx(entry["card"], entry["owner"])
	_corpse_summon(add)



func _altar_add(n: int) -> void:
	if n <= 0 or altar_open or not DeadBand.soul_path(mercs):
		return
	altar_bones = mini(altar_bones + n, DeadBand.ALTAR_NEED)
	if altar_bones >= DeadBand.ALTAR_NEED:
		altar_pending = true
	if is_inside_tree() and altar_side != null:
		_refresh_altar()



func _necro_pending_4875() -> void:
	if necro_brand_hits.is_empty() and not altar_pending:
		return
	var necro: Merc = DeadBand.necromancer(mercs)
	for amount in necro_brand_hits:

		_trick("necro_brand_burst", necro, _necro_fx_opts())
		for enemy in _living_enemies():
			_work_hit(necro, enemy, int(amount))
			_bone_rain(enemy)
		_log(L.t("r4875.log.brand_burst", { "n": amount }), "", true)
	necro_brand_hits.clear()
	if altar_pending and not altar_open:
		altar_pending = false
		altar_open = true
		var damage: int = DeadBand.altar_damage(mercs)

		var altar_at = necro
		if altar_view != null and is_instance_valid(altar_view) and altar_view.is_visible_in_tree():
			altar_at = altar_view
		_trick("necro_altar", altar_at, _necro_fx_opts())
		for enemy in _living_enemies():
			_work_hit(necro, enemy, damage)
			_bone_rain(enemy)
		_log(L.t("r4875.log.altar", { "n": damage, "souls": DeadBand.ALTAR_SOULS }), "", true)
		message_label.text = L.t("r4875.log.altar", { "n": damage, "souls": DeadBand.ALTAR_SOULS })
		_necro_gain_470(DeadBand.ALTAR_SOULS)
		if is_inside_tree() and altar_side != null:
			_refresh_altar()



func _bone_rain(enemy: Enemy) -> void:
	if not Effects.enabled or fx == null or _view_of(enemy) == null:
		return
	var view:= _view_of(enemy)
	fx._burst("shard", view.body.get_global_rect().get_center() - Vector2(0, 40), Color(0.9, 0.88, 0.75), 12, 90.0, 0.5)



func _make_corpse_view(under: float) -> Control:
	var box:= VBoxContainer.new()
	box.name = "CorpseView"
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	var width:= fence_width
	var count_label:= UI.make_label(L.t("r4875.corpse.count", { "n": corpse_count() }), 13 if not compact else 11)
	count_label.name = "CorpseCount"


	var room: float = width + (0.0 if not fences.is_empty() else 30.0)
	if _text_width(count_label) > room:
		count_label.text = L.t("r4875.corpse.count_short", { "n": corpse_count() })
	count_label.add_theme_color_override("font_color", CORPSE_COLOR.lightened(0.3))
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var count_holder:= Control.new()
	count_holder.custom_minimum_size = Vector2(width, count_label.get_combined_minimum_size().y)
	count_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	count_holder.add_child(count_label)
	count_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	count_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.add_child(count_holder)
	var hp_text:= "%d/%d" % [corpse["hp"], corpse["max_hp"]]
	if int(corpse.get("block", 0)) > 0:
		hp_text += " ◆%d" % int(corpse["block"])
	var hp_label:= UI.make_label(hp_text, 12 if not compact else 10)
	hp_label.name = "CorpseHp"
	if _text_width(hp_label) > room:
		hp_label.text = str(corpse["hp"]) + (" ◆%d" % int(corpse["block"]) if int(corpse.get("block", 0)) > 0 else "")
	hp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hp_holder:= Control.new()
	hp_holder.custom_minimum_size = Vector2(width, hp_label.get_combined_minimum_size().y)
	hp_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_holder.add_child(hp_label)
	hp_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	hp_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.add_child(hp_holder)
	var bar:= ProgressBar.new()
	bar.name = "CorpseBar"
	bar.max_value = maxi(int(corpse["max_hp"]), 1)
	bar.value = corpse["hp"]
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width - 6, 8)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill:= StyleBoxFlat.new()
	fill.bg_color = CORPSE_COLOR
	bar.add_theme_stylebox_override("fill", fill)
	box.add_child(bar)
	var picture:= TextureRect.new()
	picture.texture = load(CORPSE_IMAGE) if ResourceLoader.exists(CORPSE_IMAGE) else null
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(width, width * 1.25)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(picture)

	box.set_meta("picture", picture)

	var mark:= UI.make_label(L.t("r4875.corpse.mark"), 12)
	mark.name = "CorpseMark"
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mark_style:= StyleBoxFlat.new()
	mark_style.bg_color = Color(0.2, 0.26, 0.18, 0.95)
	mark_style.border_color = CORPSE_COLOR
	mark_style.set_border_width_all(1)
	mark_style.set_corner_radius_all(4)
	mark_style.set_content_margin_all(2)
	mark.add_theme_stylebox_override("normal", mark_style)
	mark.position = Vector2(0, 0)
	picture.add_child(mark)
	if corpse_shield:
		var note:= UI.make_label(L.t("r4875.corpse.shield_note"), 11)
		note.name = "CorpseShield"
		note.add_theme_color_override("font_color", CORPSE_COLOR.lightened(0.35))
		note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var note_holder:= Control.new()
		note_holder.custom_minimum_size = Vector2(width, note.get_combined_minimum_size().y)
		note_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note_holder.add_child(note)
		note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		note.grow_horizontal = Control.GROW_DIRECTION_BOTH
		box.add_child(note_holder)
	var spacer:= Control.new()
	spacer.custom_minimum_size.y = maxf(under - (14.0 if corpse_shield else 0.0) - 2, 0.0)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)
	var text:= "%s\n%s" % [L.t("r4875.corpse.head", { "n": corpse_count(), "hp": corpse["hp"], "max": corpse["max_hp"] }), L.t("r4875.corpse.rule")]
	if corpse_shield:
		text += "\n" + L.t("r4875.corpse.shield_text")
	box.mouse_entered.connect(func(): _show_tooltip(picture, text))
	box.mouse_exited.connect(_hide_tooltip)
	return box



func _refresh_altar(under: float = -1.0) -> void:
	if altar_side == null or not is_instance_valid(altar_side):
		return
	for child in altar_side.get_children():
		altar_side.remove_child(child)
		child.queue_free()
	if under < 0:
		under = 118.0 if not compact else 100.0
		for merc in mercs:
			var view: CombatantView = merc_views.get(merc)
			if view != null and view.is_inside_tree() and view.size.y > 0:
				under = view.get_global_rect().end.y - view.body.get_global_rect().end.y
				break
	var width:= fence_width
	var box:= VBoxContainer.new()
	box.name = "AltarView"
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	var label:= UI.make_label(L.t("r4875.altar.opened") if altar_open else L.t("r4875.altar.bones", { "n": altar_bones, "max": DeadBand.ALTAR_NEED }), 13 if not compact else 11)
	label.name = "AltarBones"

	if _text_width(label) > width:
		label.text = L.t("r4875.altar.bones_short", { "n": altar_bones, "max": DeadBand.ALTAR_NEED }) if not altar_open else L.t("r4875.altar.opened_short")
	label.add_theme_color_override("font_color", ALTAR_COLOR)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var holder:= Control.new()
	holder.custom_minimum_size = Vector2(width, label.get_combined_minimum_size().y)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT if _text_width(label) > width else Control.PRESET_CENTER_TOP)
	label.grow_horizontal = Control.GROW_DIRECTION_END if _text_width(label) > width else Control.GROW_DIRECTION_BOTH
	box.add_child(holder)
	var bar:= ProgressBar.new()
	bar.max_value = DeadBand.ALTAR_NEED
	bar.value = DeadBand.ALTAR_NEED if altar_open else altar_bones
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width - 6, 8)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill:= StyleBoxFlat.new()
	fill.bg_color = ALTAR_COLOR.darkened(0.2)
	bar.add_theme_stylebox_override("fill", fill)
	box.add_child(bar)
	var picture:= TextureRect.new()
	picture.texture = load(ALTAR_IMAGE) if ResourceLoader.exists(ALTAR_IMAGE) else null
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(width, width * 1.15)
	picture.modulate = Color(0.6, 0.6, 0.6) if altar_open else Color.WHITE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(picture)
	var spacer:= Control.new()
	spacer.custom_minimum_size.y = maxf(under - 2, 0.0)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)
	var text:= "%s\n%s" % [L.t("r4875.altar.name"), L.t("r4875.altar.rule", { "need": DeadBand.ALTAR_NEED, "n": DeadBand.altar_damage(mercs), "souls": DeadBand.ALTAR_SOULS })]
	box.mouse_entered.connect(func(): _show_tooltip(picture, text))
	box.mouse_exited.connect(_hide_tooltip)
	altar_side.add_child(box)
	altar_view = box
	var footer:= Control.new()
	footer.custom_minimum_size.y = SWAP_ROW_HEIGHT
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	altar_side.add_child(footer)



func _text_width(label: Label) -> float:
	return label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x









func _necro_rush_block(necro: Merc, amount: int) -> void:
	if necro == null or necro.is_dead() or amount <= 0:
		return
	necro.block += amount
	Tally.give_block(necro, necro, amount)
	_log(L.t("r4877.log.rush", { "name": MercTypes.shown_name(necro.display_name), "n": amount }))



func _necro_bond_4877(bone: Merc) -> void:
	if not DeadBand.necro_perk(DeadBand.PERK_BONE_BOND, mercs):
		return
	var amount: int = bone.max_hp * DeadBand.BOND_PERCENT / 100
	if amount <= 0:
		return
	var guarded:= 0
	var bond_necro: Merc = DeadBand.necromancer(mercs)
	for merc in _living_mercs():
		if merc == bone or not merc.undead or merc.escort:
			continue
		merc.block += amount
		Tally.give_block(bond_necro if bond_necro != null else merc, merc, amount)
		guarded += 1
	if guarded > 0:
		_log(L.t("r4877.log.bond", { "name": MercTypes.shown_name(bone.display_name), "n": amount }))












var necro_clings: Array = []

var necro_cling_saved:= {}

var necro_mad:= {}

const STRANGLE_PATH:= "res://cards/tech_necro_strangle_%d.tres"



func _bound_now(enemy: Enemy) -> bool:
	if enemy.get_status("bind") > 0:
		return true
	return not _necro_cling_of_enemy(enemy).is_empty() and not _boss_head(enemy)



func _necro_free_bones(user: Merc) -> Array:
	return _living_mercs().filter(func(merc): return merc != user and merc.undead and not merc.escort and _necro_cling_of_bone(merc).is_empty())


func _necro_cling_of_bone(bone: Merc) -> Dictionary:
	for entry in necro_clings:
		if entry["bone"] == bone:
			return entry
	return {}


func _necro_cling_of_enemy(enemy: Enemy) -> Dictionary:
	for entry in necro_clings:
		if entry["enemy"] == enemy:
			return entry
	return {}



func _necro_block_489(card: CardData, user: Merc) -> String:
	match card.necro_trick:
		"cling":
			if _necro_free_bones(user).is_empty():
				return L.t("dead452.block.no_bones")
		"bstorm":
			if _necro_bone_count(user) <= 0:
				return L.t("dead452.block.no_bones")
		"strangle":
			var held:= _necro_cling_of_bone(user)
			if held.is_empty() or held["enemy"].is_dead():
				return L.t("r489.block.no_cling")
	return ""



func _necro_beckon_works(card: CardData, enemy: Enemy) -> bool:

	return enemy != null and not enemy.is_dead() and not enemy.hostage and not _boss_head(enemy) and (card.necro_num > 0 or not enemy.is_elite()) \
		and DeadBand.raisable_type(enemy.type_id, enemy.faction, party + mercs)



func _necro_play_489(card: CardData, user: Merc, target: Enemy, ally: Merc) -> void:
	match card.necro_trick:
		"cling":
			if target == null or target.is_dead():
				return
			var free:= _necro_free_bones(user)
			if free.is_empty():
				return

			var bone: Merc = necro_pick as Merc if necro_pick is Merc and necro_pick in free else null
			if bone == null:
				bone = free[0]
				for one in free:
					if one.hp > bone.hp:
						bone = one
			_necro_cling_start(bone, target, card)
		"mad":
			if ally == null or ally.is_dead() or not ally.undead:
				return
			necro_mad[ally] = { "loss": card.necro_num, "bonus": card.necro_num2 }
			ally.statuses["necro_mad"] = card.necro_num
			_log(L.t("r489.log.mad", { "name": MercTypes.shown_name(ally.display_name), "n": card.necro_num }), "", true)
			if Effects.enabled and fx != null and merc_views.has(ally):
				fx.float_text(merc_views[ally].body.get_global_rect().get_center() - Vector2(0, 50), card.shown_name(), Color(1.0, 0.45, 0.35), 22)
		"beckon":
			_necro_beckon_489(card, user, target)
		"bstorm":

			var hits:= 0
			for bone in _living_mercs():
				if not bone.undead or bone.escort or bone == user or bone.is_dead():
					continue
				for enemy in _living_enemies():
					_attack(bone, enemy, card.necro_num, 1)
					hits += 1
			_log(L.t("r489.log.bone_storm", { "card": card.shown_name(), "n": hits }))
			if Effects.enabled and fx != null:
				for enemy in _living_enemies():
					if _view_of(enemy) != null:
						fx._burst("shard", _view_of(enemy).global_position + _view_of(enemy).size / 2, Color(0.9, 0.88, 0.75), 10, 80.0, 0.4)



func _necro_cling_start(bone: Merc, enemy: Enemy, card: CardData) -> void:
	var strangle:= STRANGLE_PATH % DeadBand.tech_card_tier()
	necro_clings.append({ "bone": bone, "enemy": enemy, "hit": card.necro_num, "self": card.necro_num2, "strangle": strangle })
	bone.statuses["necro_cling"] = 1
	enemy.statuses["necro_cling"] = 1
	var strangle_card:= load(strangle) as CardData
	for pile in [hand, draw_pile, discard_pile]:
		for instance in pile:
			if instance.owner == bone and not necro_cling_saved.has(instance):
				necro_cling_saved[instance] = instance.data
				instance.data = strangle_card
	_log(L.t("r489.log.cling", { "name": MercTypes.shown_name(bone.display_name), "enemy": enemy.display_name }), "", true)
	if Effects.enabled and fx != null and _view_of(enemy) != null:
		fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 50), L.t("r489.fx.cling"), Color(0.9, 0.88, 0.75), 22)



func _necro_cling_tick_489(enemy: Enemy) -> bool:
	var entry:= _necro_cling_of_enemy(enemy)
	if entry.is_empty():
		return false
	var bone: Merc = entry["bone"]
	if bone.is_dead():
		return false
	var dealt: int = enemy.take_damage(int(entry["hit"]))
	Tally.note_attack(bone, enemy, null, dealt)
	var hurt: int = bone.lose_hp(int(entry["self"]))
	_log(L.t("r489.log.cling_tick", { "name": MercTypes.shown_name(bone.display_name), "enemy": enemy.display_name, "n": dealt, "m": hurt }))

	_trick("necro_cling_tick", enemy)
	if Effects.enabled and fx != null:
		if _view_of(enemy) != null:
			fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 30), str(dealt), Color(0.9, 0.88, 0.75), 24)
		if merc_views.has(bone):
			fx.float_text(merc_views[bone].body.get_global_rect().get_center() - Vector2(0, 30), str(hurt), Color(1.0, 0.5, 0.4), 20)
	_refresh_ui()
	return enemy.is_dead()



func _necro_release_489() -> void:
	for entry in necro_clings.duplicate():
		var bone: Merc = entry["bone"]
		var enemy: Enemy = entry["enemy"]
		if not bone.is_dead() and not enemy.is_dead() and bone in mercs:
			continue
		necro_clings.erase(entry)
		bone.statuses.erase("necro_cling")
		enemy.statuses.erase("necro_cling")
		for pile in [hand, draw_pile, discard_pile]:
			for instance in pile:
				if instance.owner == bone and necro_cling_saved.has(instance):
					instance.data = necro_cling_saved[instance]
					necro_cling_saved.erase(instance)
		_log(L.t("r489.log.release", { "name": MercTypes.shown_name(bone.display_name), "enemy": enemy.display_name }))



func _necro_after_hit_489(attacker: Merc, card: CardData, dealt: int) -> void:
	if card != null and card.necro_trick == "drain" and dealt > 0 and not attacker.is_dead():
		var back: int = mini(dealt, attacker.max_hp - attacker.hp)
		attacker.hp += back
		if back > 0:
			_log(L.t("r489.log.drain", { "name": MercTypes.shown_name(attacker.display_name), "n": back }))
			if Effects.enabled and fx != null and merc_views.has(attacker):
				fx.float_text(merc_views[attacker].body.get_global_rect().get_center() - Vector2(0, 40), "+%d" % back, Color(0.5, 1.0, 0.6), 22)
	if necro_mad.has(attacker) and not attacker.is_dead():
		var loss: int = attacker.lose_hp(int(necro_mad[attacker]["loss"]))
		if loss > 0 and Effects.enabled and fx != null and merc_views.has(attacker):
			fx.float_text(merc_views[attacker].body.get_global_rect().get_center() - Vector2(0, 20), "-%d" % loss, Color(1.0, 0.45, 0.35), 18)



func _necro_beckon_489(card: CardData, _user: Merc, enemy: Enemy) -> void:
	if not _necro_beckon_works(card, enemy):
		return
	var taken: Array = (party + mercs).map(func(one): return one.display_name)
	var bone:= DeadBand.make_skeleton(DeadBand.entry_of(enemy), taken)

	bone.history["soul_hp"] = 0
	bone.history["lord_hp"] = 0
	bone.bonus_max_hp += enemy.max_hp - bone.max_hp
	bone.max_hp = maxi(enemy.max_hp, 1)
	DeadBand.set_bone_hp(bone, maxi(enemy.hp, 1))
	DeadBand.sync_bone(bone, mercs)
	bone.history["hp"] = bone.max_hp
	bone.history["beckoned"] = true

	if not DeadBand.room(party):
		bone.history["beckon_temp"] = true

	enemy.fled = true
	enemy.hp = 0
	enemy_skip_notes[enemy] = L.t("r489.skip.beckoned")
	var living:= _living_mercs()
	var at: int = mercs.find(living[-1]) + 1 if not living.is_empty() else mercs.size()
	mercs.insert(at, bone)
	if not bone.history.get("beckon_temp", false):
		Tally.enroll([bone], false)

	for card_path in bone.cards:
		for i in bone.cards[card_path]:
			discard_pile.append(CardInstance.new(bone.card_data(card_path) if i == 0 else load(card_path) as CardData, bone))
	if is_inside_tree() and ally_row != null:
		var view:= _make_combatant_view(bone, false)
		merc_views[bone] = view
		view.clicked.connect(func(clicked_view): _act("_on_merc_clicked", [_ref(clicked_view)]))
		ally_row.add_child(view)
	_sync_party()
	_log(L.t("r489.log.beckon" if not bone.history.get("beckon_temp", false) else "r489.log.beckon_temp",
		{ "enemy": enemy.display_name, "name": MercTypes.shown_name(bone.display_name) }), "", true)
	message_label.text = L.t("r489.log.beckon", { "enemy": enemy.display_name, "name": MercTypes.shown_name(bone.display_name) })
	_refresh_ui()



func _necro_veiled(merc: Merc) -> bool:
	if merc == null or merc.is_dead() or not DeadBand.is_necromancer(merc) or _necro_veil_card(merc) == null:
		return false
	var living:= _living_mercs()
	var at:= living.find(merc)
	if at <= 0 or at >= living.size() - 1:
		return false
	return living[at - 1].undead and not living[at - 1].escort and living[at + 1].undead and not living[at + 1].escort



func _necro_veil_card(merc: Merc) -> CardData:
	for entry in _lasting_live(merc):
		if entry["card"].necro_trick == "veil":
			return entry["card"]
	return null



func _necro_veil_redirect(target: Merc) -> Merc:
	if not _necro_veiled(target):
		return target
	var living:= _living_mercs()
	return living[living.find(target) - 1]



func _necro_veil_turn_489() -> void:
	for merc in _living_mercs():
		if not _necro_veiled(merc):
			continue
		var veil:= _necro_veil_card(merc)
		if veil == null or veil.necro_num <= 0:
			continue
		var living:= _living_mercs()
		var at:= living.find(merc)
		for side in [living[at - 1], living[at + 1]]:
			side.block += veil.necro_num
			Tally.give_block(merc, side, veil.necro_num)
		_log(L.t("r489.log.veil_block", { "n": veil.necro_num }))

		_lfx(veil, merc, [living[at - 1], living[at + 1]], { "block": veil.necro_num })


















var necro_spent_max:= -1

var necro_last_cry:= {}

var necro_chaining:= false

var necro_avatar:= false

var necro_proxy_used:= 0

var necro_host: Merc = null
var necro_host_from: Merc = null
var necro_possess_done:= false

var necro_legion:= false

var necro_fusion_host: Merc = null
var necro_fusion_parts: Array = []
var necro_fusion_saved:= {}

var necro_bell:= 0

var necro_kingdom:= false

var necro_dance_turn:= -1
var necro_danced: Array = []

var necro_after_lines: PackedStringArray = []

const NECRO_AVATAR_TINT:= Color(0.55, 0.72, 1.0)
const NECRO_HOST_TINT:= Color(0.7, 0.9, 1.0)



func _necro_is_bone_490(merc: Merc) -> bool:
	return merc != null and merc.undead and not merc.escort and not merc.keystone



func _necro_lasting_490(trick: String, owner_dead: bool = false) -> Dictionary:
	for entry in (lasting_cards if owner_dead else _lasting_live()):
		if entry["card"] != null and entry["card"].necro_trick == trick:
			return entry
	return {}



func _necro_block_490(card: CardData, user: Merc) -> String:
	match card.necro_trick:
		"lastcry", "copies", "rebirth":
			if _necro_bone_count(user) <= 0:
				return L.t("dead452.block.no_bones")
			if card.necro_trick == "copies" and _necro_room_490() <= 0:
				return L.t("r490.block.no_room")
		"fusion":
			if necro_fusion_host != null or _necro_bone_count(user) < 2:
				return L.t("r490.block.two_bones")
	return ""



func _necro_room_490() -> int:
	return Run.max_party() - _crew().size()



func _necro_play_490(card: CardData, user: Merc, target: Enemy, ally: Merc) -> void:
	var user_name:= MercTypes.shown_name(user.display_name)
	match card.necro_trick:
		"lastcry":

			if ally != null and _necro_is_bone_490(ally) and not ally.is_dead():
				necro_last_cry = { "card": card, "user": user, "bone": ally }
		"bullet":

			if card.necro_num2 > 0 and target != null and necro_spent_max > 0:
				var back:= _necro_behind_490(target)
				if back != null:
					var half: int = necro_spent_max * card.necro_num / 100 / 2
					var hit: int = _work_hit(user, back, half, 1.0, 1.0, card)
					_log(L.t("r490.log.bullet_back", { "enemy": back.display_name, "n": hit }))
		"avatar":
			necro_avatar = true
			DeadBand.avatar_cut = 2
			user.statuses["necro_avatar"] = 1
			energy += card.necro_num
			_log(L.t("r490.log.avatar", { "name": user_name }), "", true)
			_necro_tint_490(user, NECRO_AVATAR_TINT)
		"legion":
			necro_legion = true
			_log(L.t("r490.log.legion"), "", true)
		"fusion":
			_necro_fuse_490(user)
		"copies":
			_necro_copies_490(ally)
		"rebirth":
			_necro_rebirth_490(user, ally)
		"bell":
			necro_bell = 3 if necro_bell <= 0 else mini(necro_bell, 3)
			_necro_bell_marks_490()
			_log(L.t("r490.log.bell", { "n": necro_bell }), "", true)
			if Effects.enabled and fx != null:
				fx.banner(L.t("r490.fx.bell"), Color(0.8, 0.75, 0.95), 30, 0.2, 0.9)
		"scale":
			_necro_scale_490(user, target)
		"kingdom":
			necro_kingdom = true
			_log(L.t("r490.log.kingdom"), "", true)
		"dance":
			necro_dance_turn = turn_number
			_log(L.t("r490.log.dance"), "", true)
	if is_inside_tree():
		_refresh_ui()



func _necro_tint_490(merc: Merc, color: Color) -> void:
	if merc_views.has(merc) and merc_views[merc] != null and is_instance_valid(merc_views[merc]) and merc_views[merc].body != null:
		merc_views[merc].body.modulate = color



func _necro_behind_490(enemy: Enemy) -> Enemy:
	var at:= enemies.find(enemy)
	for i in range(at + 1, enemies.size()):
		if not enemies[i].is_dead() and not enemies[i].hostage:
			return enemies[i]
	return null



func _necro_next_foe_490(enemy: Enemy) -> Enemy:
	var back:= _necro_behind_490(enemy)
	if back != null:
		return back
	var at:= enemies.find(enemy)
	for i in range(at - 1, -1, -1):
		if not enemies[i].is_dead() and not enemies[i].hostage:
			return enemies[i]
	return null



func _necro_after_play_490() -> void:
	if necro_last_cry.is_empty():
		return
	var info:= necro_last_cry
	necro_last_cry = {}
	var bone: Merc = info["bone"]
	var user: Merc = info["user"]
	var card: CardData = info["card"]
	if bone.is_dead():
		return
	var owned: Array = []
	for pile in [hand, draw_pile, discard_pile]:
		for instance in pile.duplicate():
			if instance.owner == bone:
				owned.append(instance.data)
				pile.erase(instance)
	var used:= 0
	for one in owned:
		if battle_over or bone.is_dead():
			break
		if one == null or one.unplayable or one.cost_x or one.lasting:
			continue
		if _necro_free_cast_490(one, bone):
			used += 1
	if not bone.is_dead():
		DeadBand.note_crumbled(bone)
		bone.hp = 0
		if Effects.enabled and fx != null and merc_views.has(bone):
			fx._burst("shard", merc_views[bone].global_position + merc_views[bone].size / 2, Color(0.9, 0.88, 0.75), 14, 90.0, 0.5)
			_trick("necro_crumble", merc_views[bone].body.get_global_rect())
		_necro_crumbled_470(user)
	_log(L.t("r490.log.last_cry", { "name": MercTypes.shown_name(bone.display_name), "n": used }), "", true)

	if card.necro_num > 0 and used > 0:
		_necro_gain_470(used * card.necro_num)
	_resolve_deaths()
	if is_inside_tree():
		_refresh_ui()



func _necro_free_cast_490(card: CardData, user: Merc, ally: Merc = null) -> bool:
	if card_block_reason(card, user) != "":
		return false
	var target: Enemy = null
	if card.needs_target():
		var pool: Array[Enemy] = _card_pool(card, user, _card_reach(card, user))
		if pool.is_empty():
			return false
		target = pool[0]
	if card.needs_ally_target() and ally == null:
		ally = user
	var copy:= CardInstance.new(card, user)
	hand.append(copy)
	var was_locked:= input_locked
	var was_echo:= echoing
	input_locked = false
	echoing = true
	play_card(hand.size() - 1, target, ally)
	echoing = was_echo
	input_locked = was_locked
	hand.erase(copy)
	discard_pile.erase(copy)
	draw_pile.erase(copy)
	return true




func _necro_chain_490(attacker: Merc, fallen_foe: Enemy, dealt: int) -> void:
	if necro_chaining or dealt <= 0 or not (DeadBand.is_necromancer(attacker) or _necro_is_bone_490(attacker) or attacker == necro_host):
		return
	var entry:= _necro_lasting_490("dchain")
	if entry.is_empty():
		return
	var percent: int = int(entry["card"].necro_num)
	necro_chaining = true
	var from: Enemy = fallen_foe
	var amount: int = dealt * percent / 100
	var guard:= 0
	while amount > 0 and guard < 12 and not battle_over:
		guard += 1
		var next:= _necro_next_foe_490(from)
		if next == null:
			break
		next.last_blocked = 0
		next.last_absorbed = 0
		var hit: int = next.take_damage(amount)
		Tally.note_attack(attacker, next, null, hit)
		_log(L.t("r490.log.chain", { "enemy": next.display_name, "n": hit }))
		_lfx(entry["card"], entry["owner"], [_view_of(next)])
		if Effects.enabled and fx != null and _view_of(next) != null:
			fx.float_text(_view_of(next).body.get_global_rect().get_center() - Vector2(0, 30), str(hit), Color(0.75, 0.92, 1.0), 24)
		if not next.is_dead():
			break
		from = next
		amount = amount * percent / 100
	necro_chaining = false



func _necro_proxy_490() -> void:
	var necro:= DeadBand.necromancer(mercs)
	if necro == null or not necro.is_dead() or necro in fallen or not necro.keystone:
		return
	var entry:= {}
	for one in lasting_cards:
		if one["owner"] == necro and one["card"].necro_trick == "proxy":
			entry = one
			break
	if entry.is_empty() or necro_proxy_used >= int(entry["card"].necro_num):
		return
	var bone: Merc = null
	for merc in _living_mercs():
		if _necro_is_bone_490(merc) and (bone == null or merc.hp > bone.hp):
			bone = merc
	if bone == null:
		return
	necro_proxy_used += 1
	necro.hp = clampi(necro.fell_from, 1, necro.max_hp)
	bone.hp = 0

	if int(entry["card"].necro_num2) > 0:
		var guard: int = bone.max_hp / 2
		necro.block += guard
		Tally.give_block(necro, necro, guard)
	message_label.text = L.t("r490.log.proxy", { "bone": MercTypes.shown_name(bone.display_name), "name": MercTypes.shown_name(necro.display_name) })
	_log(message_label.text, "", true)
	_lfx(entry["card"], necro, [_view_of(bone)])
	if Effects.enabled and fx != null and merc_views.has(necro):
		fx.float_text(merc_views[necro].body.get_global_rect().get_center() - Vector2(0, 50), L.t("r490.fx.proxy"), Color(0.9, 0.88, 0.75), 24)




func _necro_possess_490() -> void:
	if necro_possess_done:
		return
	var necro:= DeadBand.necromancer(mercs)
	if necro == null or not necro.is_dead() or necro in fallen or not necro.keystone:
		return
	var entry:= {}
	for one in lasting_cards:
		if one["owner"] == necro and one["card"].necro_trick == "possess":
			entry = one
			break
	if entry.is_empty():
		return
	var host: Merc = null
	for merc in _living_mercs():
		if _necro_is_bone_490(merc) and (host == null or merc.hp > host.hp):
			host = merc
	if host == null:
		_log(L.t("r490.log.possess_none"), "", true)
		return
	necro_possess_done = true
	necro_host = host
	necro_host_from = necro
	necro.keystone = false
	host.keystone = true
	host.history["necro_host"] = true
	host.statuses["necro_host"] = 1
	for pile in [hand, draw_pile, discard_pile]:
		for instance in pile:
			if instance.owner == necro:
				instance.owner = host
	message_label.text = L.t("r490.log.possess", { "necro": MercTypes.shown_name(necro.display_name), "name": MercTypes.shown_name(host.display_name) })
	_log(message_label.text, "", true)
	_lfx(entry["card"], host, [_view_of(host)])
	_necro_tint_490(host, NECRO_HOST_TINT)
	if Effects.enabled and fx != null and merc_views.has(host):
		fx.float_text(merc_views[host].body.get_global_rect().get_center() - Vector2(0, 50), L.t("r490.fx.possess"), NECRO_HOST_TINT, 26)



func _necro_after_deaths_490(new_foes: Array, new_fallen: Array) -> void:

	if necro_fusion_host != null and necro_fusion_host in new_fallen:
		var parts: Array = necro_fusion_parts.duplicate()
		_necro_unfuse_490(false)
		for part in parts:
			DeadBand.set_bone_hp(part, 0)
			fallen.append(part)
		Supplies.fallen_now = fallen.size()
		_log(L.t("r490.log.fusion_fell"), "", true)

		_necro_deaths_470([], parts)

	if necro_dance_turn == turn_number and not enemy_phase and not battle_over:
		var names: PackedStringArray = []
		for merc in new_fallen:
			if merc.undead and not merc.escort and not merc.keystone and merc in fallen:
				_necro_revive_490(merc, 1)
				_necro_trick("necro_rise", merc)
				if merc not in necro_danced:
					necro_danced.append(merc)
				names.append(MercTypes.shown_name(merc.display_name))
		if not names.is_empty():
			_necro_reorder_490()
			_log(L.t("r490.log.dance_rise", { "names": L.t("battle.sep.comma").join(names) }))

	if necro_kingdom:
		for enemy in new_foes:
			if enemy.surrendered or enemy.fled or enemy.hostage or _boss_head(enemy) or enemy.quest_id >= 0 or enemy.called_once:
				continue
			_necro_kingdom_rise_490(enemy)



func _necro_revive_490(merc: Merc, hp: int) -> void:
	fallen.erase(merc)
	merc.statuses.clear()
	DeadBand.set_bone_hp(merc, maxi(hp, 1))
	for card_path in merc.cards:
		for i in merc.cards[card_path]:
			discard_pile.append(CardInstance.new(merc.card_data(card_path) if i == 0 else load(card_path) as CardData, merc))



func _necro_reorder_490() -> void:
	Supplies.fallen_now = fallen.size()
	var reordered:= _living_mercs()
	for merc in mercs:
		if merc.is_dead() and not merc.escort and merc not in reordered:
			reordered.append(merc)
	for merc in mercs:
		if merc.escort and merc.is_dead():
			reordered.append(merc)
	mercs = reordered
	_sync_party()



func _necro_add_ally_490(merc: Merc) -> void:
	var living:= _living_mercs()
	var at: int = mercs.find(living[-1]) + 1 if not living.is_empty() else mercs.size()
	mercs.insert(at, merc)
	if is_inside_tree() and ally_row != null:
		var view:= _make_combatant_view(merc, false)
		merc_views[merc] = view
		view.clicked.connect(func(clicked_view): _act("_on_merc_clicked", [_ref(clicked_view)]))
		ally_row.add_child(view)
	_sync_party()



func _necro_turn_490() -> void:
	if necro_legion:
		var names: PackedStringArray = []
		for merc in fallen.duplicate():
			if merc.undead and not merc.escort and not merc.keystone and merc in mercs:
				_necro_revive_490(merc, ceili(merc.max_hp / 2.0))
				names.append(MercTypes.shown_name(merc.display_name))
				_necro_trick("necro_rise", merc)
		if not names.is_empty():
			_necro_reorder_490()
			_log(L.t("r490.log.legion_rise", { "names": L.t("battle.sep.comma").join(names) }), "", true)
	if necro_bell > 0:
		necro_bell -= 1
		if necro_bell <= 0:
			_necro_bell_ring_490()
		else:
			_necro_bell_marks_490()

			var bell_marked: Array = []
			bell_marked.append_array(_living_enemies())
			bell_marked.append_array(_living_mercs().filter(func(one): return _necro_is_bone_490(one)))
			_necro_trick("necro_bell_tick", DeadBand.necromancer(mercs), { "foes": _views_of(bell_marked) })



func _necro_bell_marks_490() -> void:
	for enemy in _living_enemies():
		if necro_bell > 0:
			enemy.statuses["necro_bell"] = necro_bell
		else:
			enemy.statuses.erase("necro_bell")
	for merc in _living_mercs():
		if _necro_is_bone_490(merc) and necro_bell > 0:
			merc.statuses["necro_bell"] = necro_bell
		else:
			merc.statuses.erase("necro_bell")



func _necro_bell_ring_490() -> void:
	necro_bell = 0
	_necro_bell_marks_490()
	var necro:= DeadBand.necromancer(mercs)
	if necro != null and not necro.is_dead():
		acting_merc = necro
	elif necro_host != null and not necro_host.is_dead():
		acting_merc = necro_host

	var toll_marked: Array = []
	toll_marked.append_array(_living_enemies())
	toll_marked.append_array(_living_mercs().filter(func(one): return _necro_is_bone_490(one)))
	var toll_at = Vector2(640, 300)
	if necro != null and merc_views.has(necro):
		toll_at = necro
	_trick("necro_bell_toll", toll_at, { "foes": _views_of(toll_marked) })
	for enemy in _living_enemies():
		enemy.last_blocked = 0
		enemy.last_absorbed = 0
		if _boss_head(enemy):
			enemy.lose_hp(enemy.hp - maxi(enemy.hp / 2, 1))
		else:
			enemy.lose_hp(enemy.hp)
	for merc in _living_mercs():
		if _necro_is_bone_490(merc):
			DeadBand.set_bone_hp(merc, 0)
	if corpse_up():
		_corpse_lose(int(corpse["hp"]))
	message_label.text = L.t("r490.log.bell_ring")
	_log(message_label.text, "", true)
	if Effects.enabled and fx != null:
		fx.banner(L.t("r490.fx.bell"), Color(0.8, 0.75, 0.95), 40, 0.2, 1.2)
	_resolve_deaths()



func _necro_scale_490(user: Merc, enemy: Enemy) -> void:
	if enemy == null or enemy.is_dead() or user.is_dead():
		return
	var user_hp: int = user.hp
	var foe_hp: int = enemy.hp
	var user_new: int = clampi((user.max_hp * foe_hp + enemy.max_hp - 1) / maxi(enemy.max_hp, 1), 1, user.max_hp)
	var foe_new: int = clampi((enemy.max_hp * user_hp + user.max_hp - 1) / maxi(user.max_hp, 1), 1, enemy.max_hp)
	if user.undead:
		DeadBand.set_bone_hp(user, user_new)
	else:
		user.hp = user_new
	enemy.hp = foe_new
	_log(L.t("r490.log.scale", { "name": MercTypes.shown_name(user.display_name), "a": "%d→%d" % [user_hp, user_new], "enemy": enemy.display_name, "b": "%d→%d" % [foe_hp, foe_new] }), "", true)
	if Effects.enabled and fx != null:
		if merc_views.has(user):
			fx.float_text(merc_views[user].body.get_global_rect().get_center() - Vector2(0, 40), "%d" % user_new, Color(0.75, 0.92, 1.0), 24)
		if _view_of(enemy) != null:
			fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 40), "%d" % foe_new, Color(0.75, 0.92, 1.0), 24)




func _necro_fuse_490(user: Merc) -> void:
	var bones: Array = _living_mercs().filter(func(one): return _necro_is_bone_490(one) and one != user)
	if bones.size() < 2 or necro_fusion_host != null:
		return
	var host: Merc = bones[0]
	var parts: Array = bones.slice(1)
	var hp_at:= {}
	var total_hp:= 0
	var total_max:= 0
	var best_armor:= 0
	var strength:= 0
	for bone in bones:
		hp_at[bone] = bone.hp
		total_hp += bone.hp
		total_max += bone.max_hp
		best_armor = maxi(best_armor, bone.armor)
		if bone != host:
			strength += bone.get_status("strength")
	necro_fusion_saved = { "max_hp": host.max_hp, "bonus": host.bonus_max_hp, "armor": host.armor, "image": host.image, "hp": hp_at }

	if merc_views.has(host) and is_instance_valid(merc_views[host]):
		necro_fx["to_rect"] = merc_views[host].body.get_global_rect()
		necro_fx["from_rects"] = parts.filter(func(one): return merc_views.has(one) and is_instance_valid(merc_views[one])).map(func(one): return merc_views[one].body.get_global_rect())
	host.bonus_max_hp += total_max - host.max_hp
	host.max_hp = total_max
	DeadBand.set_bone_hp(host, total_hp)
	host.armor = best_armor
	if strength > 0:
		host.add_status("strength", strength)
	host.statuses["necro_fused"] = 1
	for part in parts:
		for pile in [hand, draw_pile, discard_pile]:
			for instance in pile:
				if instance.owner == part:
					instance.owner = host

		necro_mad.erase(part)
		mercs.erase(part)
		if merc_views.has(part) and merc_views[part] != null and is_instance_valid(merc_views[part]):
			merc_views[part].visible = false
	necro_fusion_host = host
	necro_fusion_parts = parts

	if ResourceLoader.exists(DeadBand.GIANT_IMAGE):
		host.image = load(DeadBand.GIANT_IMAGE)
		if merc_views.has(host) and merc_views[host] != null and is_instance_valid(merc_views[host]) and merc_views[host].body != null:
			merc_views[host].body.texture = host.image
	_sync_party()
	message_label.text = L.t("r490.log.fusion", { "n": bones.size(), "name": MercTypes.shown_name(host.display_name), "hp": host.hp })
	_log(message_label.text, "", true)
	if Effects.enabled and fx != null and merc_views.has(host):
		fx.float_text(merc_views[host].body.get_global_rect().get_center() - Vector2(0, 60), L.t("r490.fx.fusion"), Color(0.9, 0.88, 0.75), 28)



func _necro_unfuse_490(keep_hp: bool) -> void:
	var host: Merc = necro_fusion_host
	if host == null:
		return
	var parts: Array = necro_fusion_parts
	var hp_at: Dictionary = necro_fusion_saved.get("hp", {})
	var total_before:= 0
	for one in hp_at:
		total_before += int(hp_at[one])
	var lost: int = maxi(total_before - host.hp, 0)
	var share: int = ceili(lost / float(parts.size() + 1))
	var host_alive: bool = not host.is_dead()
	host.bonus_max_hp = int(necro_fusion_saved.get("bonus", host.bonus_max_hp))
	host.max_hp = int(necro_fusion_saved.get("max_hp", host.max_hp))
	host.armor = mini(host.armor, int(necro_fusion_saved.get("armor", host.armor)))
	host.statuses.erase("necro_fused")
	if necro_fusion_saved.get("image") != null:
		host.image = necro_fusion_saved["image"]
		if merc_views.has(host) and merc_views[host] != null and is_instance_valid(merc_views[host]) and merc_views[host].body != null:
			merc_views[host].body.texture = host.image
	if host_alive:
		DeadBand.set_bone_hp(host, maxi(int(hp_at.get(host, 1)) - share, 1) if keep_hp else mini(host.hp, host.max_hp))
	var at: int = mercs.find(host) + 1
	for part in parts:
		if keep_hp:
			DeadBand.set_bone_hp(part, maxi(int(hp_at.get(part, 1)) - share, 1))
		mercs.insert(mini(at, mercs.size()), part)
		at += 1
		if merc_views.has(part) and merc_views[part] != null and is_instance_valid(merc_views[part]):
			merc_views[part].visible = true
	necro_fusion_host = null
	necro_fusion_parts = []
	necro_fusion_saved = {}
	_sync_party()



func _necro_copies_490(bone: Merc) -> void:
	if bone == null or bone.is_dead() or not bone.undead:
		return
	var room:= _necro_room_490()
	var made:= 0
	for i in room:
		var copy:= SaveGame.unpack_merc(SaveGame.pack_merc(bone).duplicate(true))
		copy.undead = false
		copy.history = bone.history.duplicate(true)
		copy.history["necro_temp"] = true
		copy.history["necro_copy"] = true
		copy.history.erase("knight")
		copy.history.erase("giant")
		copy.history.erase("necro_host")
		copy.statuses.clear()
		copy.keystone = false
		var half: int = ceili(bone.max_hp / 2.0)
		copy.bonus_max_hp += half - copy.max_hp
		copy.max_hp = half
		copy.hp = half
		copy.undead = true
		copy.image = bone.image
		copy.armor = bone.armor
		_necro_add_ally_490(copy)
		for card_path in copy.cards:
			for j in copy.cards[card_path]:
				discard_pile.append(CardInstance.new(copy.card_data(card_path) if j == 0 else load(card_path) as CardData, copy))
		made += 1
	_log(L.t("r490.log.copies", { "name": MercTypes.shown_name(bone.display_name), "n": made }), "", true)




func _necro_rebirth_490(user: Merc, bone: Merc) -> void:
	if bone == null or bone.is_dead() or not DeadBand.can_forge(bone):
		return

	necro_crumbled_turn = true
	_necro_crumbled_470(user)
	_necro_gain_470(1)
	_altar_add(1)
	_necro_bond_4877(bone)
	var before: Dictionary = bone.cards.duplicate()
	if not DeadBand.forge(bone):
		return
	DeadBand.sync_bone(bone, mercs)
	DeadBand.set_bone_hp(bone, bone.max_hp)
	var added: PackedStringArray = []
	for card_path in bone.cards:
		var extra: int = int(bone.cards[card_path]) - int(before.get(card_path, 0))
		for i in maxi(extra, 0):
			var data: CardData = bone.card_data(card_path)
			discard_pile.append(CardInstance.new(data, bone))
			added.append(data.shown_name())
	if merc_views.has(bone) and merc_views[bone] != null and is_instance_valid(merc_views[bone]) and merc_views[bone].body != null:
		merc_views[bone].body.texture = bone.image
	_log(L.t("r490.log.rebirth", { "name": MercTypes.shown_name(bone.display_name), "tier": bone.tier, "card": L.t("battle.sep.comma").join(added) }), "", true)
	if Effects.enabled and fx != null and merc_views.has(bone):
		fx.float_text(merc_views[bone].body.get_global_rect().get_center() - Vector2(0, 50), "★%d" % bone.tier, Color(1.0, 0.85, 0.4), 26)




func _necro_kingdom_rise_490(enemy: Enemy) -> void:

	if _view_of(enemy) != null:
		_trick("necro_kingdom_rise", _view_of(enemy).body.get_global_rect())
	var line: String = DeadBand.line_of(enemy.type_id, enemy.reach)
	if not MercTypes.LINES.has(line):
		line = "盾"
	var ally:= Merc.new(MercTypes.LINES[line][clampi(enemy.tier, 1, 5) - 1], enemy.display_name)
	ally.cards = {}
	ally.history["necro_temp"] = true
	var attack:= { "damage": 0, "hits": 1 }
	for action in enemy.pattern:
		if action is Dictionary and int(action.get("damage", 0)) > 0:
			attack = { "damage": int(action["damage"]), "hits": maxi(int(action.get("hits", 1)), 1) }
			break
		if action is Dictionary and int(action.get("damage_all", 0)) > 0 and int(attack["damage"]) <= 0:
			attack = { "damage": int(action["damage_all"]), "hits": 1 }
	if int(attack["damage"]) <= 0:
		attack = { "damage": 3 + enemy.tier * 2, "hits": 1 }
	ally.history["necro_kingdom"] = attack
	var half: int = ceili(enemy.max_hp / 2.0)
	ally.bonus_max_hp += half - ally.max_hp
	ally.max_hp = half
	ally.hp = half
	ally.armor = enemy.base_armor
	if enemy.image != null:
		ally.image = enemy.image
	_necro_add_ally_490(ally)
	_log(L.t("r490.log.kingdom_rise", { "name": enemy.display_name }))



func _necro_turn_end_490() -> void:
	var song:= _necro_lasting_490("msong")
	if song.is_empty() and necro_danced.is_empty() and not mercs.any(func(one): return one.history.has("necro_kingdom")):
		return
	var acted_any:= false
	for merc in _living_mercs():
		if battle_over:
			break
		if merc.is_dead():
			continue
		if merc.history.has("necro_kingdom"):
			var attack: Dictionary = merc.history["necro_kingdom"]
			for i in int(attack.get("hits", 1)):
				var front:= _living_enemies()
				if front.is_empty():
					break
				acted_any = true
				var hit: int = _attack(merc, front[0], int(attack.get("damage", 0)), 99)
				_log(L.t("r490.log.kingdom_act", { "name": MercTypes.shown_name(merc.display_name), "enemy": front[0].display_name, "n": hit }))
		elif not song.is_empty() and (_necro_is_bone_490(merc) or merc == necro_fusion_host):
			_necro_march_one_490(merc, song)
			acted_any = true
	if not battle_over and acted_any:
		_resolve_deaths()

	if not necro_danced.is_empty() and not battle_over:
		var names: PackedStringArray = []
		for merc in necro_danced:
			if merc.is_dead() or merc not in mercs:
				continue
			DeadBand.set_bone_hp(merc, 0)
			fallen.append(merc)
			for pile in [hand, draw_pile, discard_pile]:
				for i in range(pile.size() - 1, -1, -1):
					if pile[i].owner == merc:
						pile.remove_at(i)
			names.append(MercTypes.shown_name(merc.display_name))
		necro_danced.clear()
		if not names.is_empty():
			_necro_reorder_490()
			_log(L.t("r490.log.dance_end", { "names": L.t("battle.sep.comma").join(names) }), "", true)
			_check_battle_end()
	if is_inside_tree():
		_refresh_ui()




func _necro_march_one_490(bone: Merc, song: Dictionary) -> void:
	var card: CardData = null
	var held:= _necro_cling_of_bone(bone)
	if not held.is_empty() and not held["enemy"].is_dead():
		card = load(held["strangle"]) as CardData
	else:
		var options: Array = []
		var seen:= {}
		for instance in hand + draw_pile + discard_pile:
			if instance.owner == bone and instance.data != null and not seen.has(instance.data):
				seen[instance.data] = true
				options.append(instance.data)
		if options.is_empty():
			for card_path in bone.cards:
				if ResourceLoader.exists(card_path):
					options.append(bone.card_data(card_path))
		options = options.filter(func(one): return one != null and not one.unplayable and not one.cost_x and not one.lasting and not one.bone_cost and one.necro_trick == "")
		var attacks: Array = options.filter(func(one): return one.damage > 0)
		if not attacks.is_empty():
			card = attacks.pick_random()
		elif not options.is_empty():
			card = options.pick_random()
	if card == null:
		return
	if _necro_free_cast_490(card, bone, bone):
		_log(L.t("r490.log.march", { "name": MercTypes.shown_name(bone.display_name), "card": card.shown_name() }))
		_lfx(song["card"], song["owner"], [_view_of(bone)])




func _necro_finish_490(won_or_escaped: bool) -> void:
	necro_after_lines = PackedStringArray()
	DeadBand.avatar_cut = 0
	if not DeadBand.active(mercs):
		return
	if necro_fusion_host != null:
		_necro_unfuse_490(true)
		necro_after_lines.append(L.t("r490.after.fusion"))
	if necro_host != null:
		var necro: Merc = necro_host_from
		var host: Merc = necro_host
		necro.keystone = true
		host.keystone = false
		host.history.erase("necro_host")
		host.statuses.erase("necro_host")
		if won_or_escaped:
			fallen.erase(necro)
			necro.statuses.clear()
			necro.hp = 1
			if not host.is_dead():
				DeadBand.set_bone_hp(host, 0)
			if host not in fallen:
				fallen.append(host)
			necro_after_lines.append(L.t("r490.after.possess", { "necro": MercTypes.shown_name(necro.display_name), "name": MercTypes.shown_name(host.display_name) }))
		necro_host = null
	if won_or_escaped and necro_legion:
		var names: PackedStringArray = []
		for merc in fallen.duplicate():
			if merc.undead and not merc.escort and not merc.keystone and not merc.history.get("necro_temp", false) and merc in mercs:
				fallen.erase(merc)
				merc.statuses.clear()
				DeadBand.set_bone_hp(merc, ceili(merc.max_hp / 2.0))
				names.append(MercTypes.shown_name(merc.display_name))
		if not names.is_empty():
			necro_after_lines.append(L.t("r490.after.legion", { "names": L.t("battle.sep.comma").join(names) }))

	var kept: Array[Merc] = []
	for merc in fallen:
		if not merc.history.get("necro_temp", false):
			kept.append(merc)
	fallen = kept
	Supplies.fallen_now = fallen.size()

	var temps: Array = mercs.filter(func(one): return one.history.get("necro_temp", false))
	for merc in temps:
		mercs.erase(merc)
		if merc_views.has(merc) and merc_views[merc] != null and is_instance_valid(merc_views[merc]):
			merc_views[merc].visible = false
	if not necro_after_lines.is_empty() or not temps.is_empty():
		_necro_reorder_490()














const KIN_HOWL:= 2

const KIN_SKULL:= 2

var kin_howl_bonus:= 0

var kin_bulk: Merc = null

var kin_warcry: Merc = null
var kin_double: Array = []

var kin_bat: Array = []

var kin_rushed: Array = []

var kin_endure: Array = []

var kin_swallowed: Array = []

var kin_turned:= {}

var kin_drain_sum:= 0



func _kin_hidden_491(merc: Merc, enemy: Enemy) -> bool:
	if merc == null:
		return false
	for info in kin_turned.values():
		if info.get("kind", "") == "possess" and info.get("by") == merc:
			return true
	var kind:= DeadBand.kind_of(merc)
	return kind in ["bird", "wyvern"] and enemy != null and enemy.reach < Reach.RANGED



func _kin_redirect_491(enemy: Enemy, target: Merc) -> Merc:
	if target == null:
		return target
	var living:= _living_mercs()
	if living.is_empty():
		return target
	if kin_warcry != null and kin_warcry in living:
		return kin_warcry
	if kin_bulk != null and kin_bulk in living and target == living[0] and target != kin_bulk:
		target = kin_bulk
	if not _kin_hidden_491(target, enemy):
		return target
	var at:= living.find(target)
	for i in range(at + 1, living.size()) + range(at - 1, -1, -1):
		if not _kin_hidden_491(living[i], enemy):
			return living[i]
	return target



func _kin_base_491(card: CardData, user: Merc, value: int) -> int:
	if card.kin_trick == "pack_bite":
		return value + user.card_value(card, card.kin_num) * _kin_others_491(user, "wolf")
	return value



func _kin_others_491(merc: Merc, kind: String) -> int:
	return _living_mercs().filter(func(one): return one != merc and DeadBand.kind_of(one) == kind).size()



func _kin_damage_491(attacker: Combatant, target: Combatant, card: CardData, base: int, amount: float, steps) -> float:
	if attacker is Merc and base > 0:
		var kind:= DeadBand.kind_of(attacker)
		if kind == "wolf":
			var others:= _kin_others_491(attacker, "wolf")
			amount += _plus(steps, L.t("r491.calc.pack"), others * DeadBand.WOLF_PACK, others > 0)
		if kind == "orc":
			amount += _plus(steps, L.t("r491.calc.rage"), DeadBand.ORC_RAGE, attacker.hp * 2 <= attacker.max_hp)
		if kin_howl_bonus > 0 and attacker.undead and not attacker.escort:
			amount += _plus(steps, L.t("r491.calc.howl"), kin_howl_bonus, true)
		if kind == "beast" and turn_number <= 1 and attacker not in kin_rushed:
			amount *= _times(steps, L.t("r491.calc.rush"), 2.0, true)
		if attacker in kin_double and card != null:
			amount *= _times(steps, L.t("r491.calc.warcry"), 2.0, true)
	if attacker is Enemy and target is Merc:
		if target == kin_warcry or target in kin_bat:
			amount *= 0.5
		if DeadBand.kind_of(target) == "wraith":
			amount = maxf(amount - DeadBand.WRAITH_CUT, 0.0)
	return amount



func _kin_heal_491(merc: Merc, n: int) -> int:
	if merc == null or merc.is_dead() or n <= 0:
		return 0
	var back: int = mini(n, merc.max_hp - merc.hp)
	if back <= 0:
		return 0
	DeadBand.set_bone_hp(merc, merc.hp + back)
	if Effects.enabled and fx != null and merc_views.has(merc):
		fx.float_text(merc_views[merc].body.get_global_rect().get_center() - Vector2(0, 40), "+%d" % back, Color(0.5, 1.0, 0.6), 20)
	return back



func _kin_after_hit_491(attacker: Combatant, target: Combatant, card: CardData, dealt: int) -> void:
	if attacker is Merc and target is Enemy:
		var kind:= DeadBand.kind_of(attacker)
		if kind == "vampire" and dealt > 0:
			var back:= _kin_heal_491(attacker, dealt * DeadBand.VAMPIRE_PERCENT / 100)
			if back > 0:
				_log(L.t("r491.log.heal", { "name": MercTypes.shown_name(attacker.display_name), "n": back }))
		if card != null and card.kin_trick in ["fang", "mist"]:
			kin_drain_sum += dealt
		if card != null and card.kin_trick == "skull" and not target.is_dead() and target.armor > 0:
			target.armor = maxi(target.armor - KIN_SKULL, 0)
			_log(L.t("r491.log.skull", { "enemy": target.display_name, "n": KIN_SKULL }))
		if kind == "beast" and turn_number <= 1 and attacker not in kin_rushed:
			kin_rushed.append(attacker)
		if card != null and attacker in kin_double:
			kin_double.erase(attacker)
	if attacker is Enemy and target is Merc and DeadBand.kind_of(target) == "bug" and not attacker.is_dead():
		attacker.add_status("poison", DeadBand.BUG_POISON)



func _kin_block_491(card: CardData, _user: Merc) -> String:
	if card.kin_trick == "swallow":
		var front:= _living_enemies()
		if front.is_empty() or not _kin_swallow_ok(front[0]):
			return L.t("r491.block.swallow")
	return ""



func _kin_swallow_ok(enemy: Enemy) -> bool:
	var living:= _living_enemies()
	return enemy != null and not enemy.is_dead() and not enemy.hostage and not _boss_head(enemy) and not enemy.is_elite() \
		and enemy.hp <= DeadBand.SWALLOW_HP and not living.is_empty() and living[0] == enemy



func _kin_play_491(card: CardData, user: Merc, target: Enemy, _ally: Merc) -> void:
	var user_name:= MercTypes.shown_name(user.display_name)
	match card.kin_trick:
		"howl":
			kin_howl_bonus += KIN_HOWL
			_log(L.t("r491.log.howl", { "name": user_name, "n": kin_howl_bonus }))
		"pack_hunt":
			var wolves: Array = _living_mercs().filter(func(one): return DeadBand.kind_of(one) == "wolf")
			var aim: Enemy = target
			var bites:= 0
			for wolf in wolves:
				if aim == null or aim.is_dead():
					var rest:= _living_enemies().filter(func(one): return not one.hostage)
					aim = rest[0] if not rest.is_empty() else null
				if aim == null:
					break
				_attack(wolf, aim, wolf.card_value(card, card.kin_num), 1, false, card)
				bites += 1
			_log(L.t("r491.log.hunt", { "n": bites }))
		"bulk":
			kin_bulk = user
			_log(L.t("r491.log.bulk", { "name": user_name }))
		"scavenge":
			if enemies.any(func(one): return one.is_dead() and not one.fled):
				_draw_cards(1)
				energy += 1
				_log(L.t("r491.log.scavenge", { "name": user_name }))
			else:
				_log(L.t("r491.log.scavenge_none", { "name": user_name }))
		"scheme", "possess":
			if target != null and not target.is_dead():
				kin_turned[target] = { "kind": card.kin_trick, "n": 1 if card.kin_trick == "scheme" else 2, "by": user }
				_log(L.t("r491.log." + card.kin_trick, { "name": user_name, "enemy": target.display_name }), "", true)
		"warcry":
			kin_warcry = user
			if user not in kin_double:
				kin_double.append(user)
			_log(L.t("r491.log.warcry", { "name": user_name }), "", true)
		"endure":
			if user not in kin_endure:
				kin_endure.append(user)
			_log(L.t("r491.log.endure", { "name": user_name }))
		"swallow":
			if _kin_swallow_ok(target):
				var gain: int = target.max_hp
				target.last_blocked = 0
				target.last_absorbed = 0
				var eaten: int = target.lose_hp(target.hp)
				Tally.note_attack(user, target, null, eaten)
				kin_swallowed.append(target)
				user.bonus_max_hp += gain
				user.max_hp += gain
				DeadBand.set_bone_hp(user, user.hp + gain)
				_log(L.t("r491.log.swallow", { "name": user_name, "enemy": target.display_name, "n": gain }), "", true)
		"fang", "mist":
			var back:= _kin_heal_491(user, kin_drain_sum / 2)
			kin_drain_sum = 0
			if back > 0:
				_log(L.t("r491.log.heal", { "name": user_name, "n": back }))
		"bat":
			if user not in kin_bat:
				kin_bat.append(user)
			_log(L.t("r491.log.bat", { "name": user_name }))
		"blood_lord":
			if target != null and not target.is_dead():
				target.last_blocked = 0
				target.last_absorbed = 0
				var sucked: int = target.lose_hp(user.card_value(card, card.kin_num))
				Tally.note_attack(user, target, null, sucked)
				var bones: Array = _living_mercs().filter(func(one): return one.undead and not one.escort and not one.keystone)
				if not bones.is_empty():
					for bone in bones:
						_kin_heal_491(bone, sucked / bones.size())
				_log(L.t("r491.log.blood_lord", { "name": user_name, "enemy": target.display_name, "n": sucked }), "", true)
	kin_drain_sum = 0
	if is_inside_tree():
		_refresh_ui()



func _kin_turn_491() -> void:
	kin_howl_bonus = 0
	kin_bulk = null
	kin_warcry = null
	kin_bat.clear()
	for merc in _living_mercs():
		if DeadBand.kind_of(merc) == "troll" and merc.hp < merc.max_hp:
			var back:= _kin_heal_491(merc, DeadBand.TROLL_REGEN)
			if back > 0:
				_log(L.t("r491.log.regen", { "name": MercTypes.shown_name(merc.display_name), "n": back }))



func _kin_quick_draw_491() -> void:
	var quick: int = _living_mercs().filter(func(one): return DeadBand.kind_of(one) == "goblin").size()
	if quick > 0:
		_draw_cards(quick)
		_log(L.t("r491.log.quick", { "n": quick }))



func _kin_turn_end_491() -> void:
	for entry in _lasting_live():
		if entry["card"] == null or entry["card"].kin_trick != "nest":
			continue
		for enemy in _living_enemies():
			if enemy.get_status("poison") > 0:
				enemy.add_status("poison", 2)
		_log(L.t("r491.log.nest", { "n": 2 }))



func _kin_burn_491(who: Combatant) -> bool:
	var burn:= who.get_status("burn")
	if burn <= 0:
		return false
	who.last_blocked = 0
	who.last_absorbed = 0
	var lost: int = who.lose_hp(burn)
	who.add_status("burn", -1)
	_log(L.t("r491.log.burn", { "name": who.display_name, "n": lost }))
	if Effects.enabled and fx != null and _view_of(who) != null:
		fx.float_text(_view_of(who).body.get_global_rect().get_center() - Vector2(0, 30), str(lost), Status.INFO["burn"]["color"], 24)
	return true



func _kin_neighbor_491(enemy: Enemy) -> Enemy:
	var at:= enemies.find(enemy)
	for i in range(at - 1, -1, -1):
		if not enemies[i].is_dead() and not enemies[i].hostage:
			return enemies[i]
	for i in range(at + 1, enemies.size()):
		if not enemies[i].is_dead() and not enemies[i].hostage:
			return enemies[i]
	return null




func _kin_turned_491(enemy: Enemy, action: Dictionary) -> bool:
	if not kin_turned.has(enemy):
		return false
	var info: Dictionary = kin_turned[enemy]
	var attacking: bool = action.has("damage") or action.has("damage_all")
	var single: bool = action.has("damage") and EnemyTypes.spread_kind(action) == ""
	if info["kind"] == "scheme":
		if not attacking:
			return false
		kin_turned.erase(enemy)
	else:
		info["n"] = int(info["n"]) - 1
		if int(info["n"]) <= 0:
			kin_turned.erase(enemy)
	if not single:
		return false
	var foe:= _kin_neighbor_491(enemy)
	if foe == null:
		_log(L.t("r491.log.turned_none", { "enemy": enemy.display_name }))
		return true
	var dealt:= 0
	for i in maxi(int(action.get("hits", 1)), 1):
		if foe.is_dead() or enemy.is_dead():
			break
		dealt += _attack(enemy, foe, int(action["damage"]), enemy.reach)
	_log(L.t("r491.log.turned", { "enemy": enemy.display_name, "target": foe.display_name, "n": dealt }), "", true)
	return true



func _kin_endure_491() -> void:
	for merc in kin_endure.duplicate():
		if merc.is_dead() and merc not in fallen and merc in mercs:
			kin_endure.erase(merc)
			DeadBand.set_bone_hp(merc, 1)
			_log(L.t("r491.log.endured", { "name": MercTypes.shown_name(merc.display_name) }), "", true)











const R502_GAME_STRENGTH:= 5

const R502_TALK_TURNS:= 2

var r502_str:= {}

var r502_game: Merc = null

var r502_locked:= {}

var r502_spent: Array = []

var r502_guard:= {}
var r502_thunder:= {}

var r502_listen:= {}
var r502_talker: Merc = null

var r502_last_drop:= 0



func _r502_battle_start() -> void:
	for merc in mercs:
		for id in ["r502_game", "r502_out", "r502_parry", "r502_thunder", "r502_tired"]:
			merc.statuses.erase(id)
	for merc in _living_mercs():
		if Notables.stat(merc, "start_parry") > 0:
			r502_guard[merc] = Notables.stat(merc, "start_parry")
			merc.statuses["r502_parry"] = r502_guard[merc]



func _r502_block(user: Merc) -> String:
	if user == null:
		return ""
	var who:= MercTypes.shown_name(user.display_name)
	match String(r502_locked.get(user, "")):
		"out":
			return L.t("r502.block.out", { "name": who })
		"tired":
			return L.t("r502.block.tired", { "name": who })
	if user in r502_spent:
		return L.t("r502.block.thunder", { "name": who })
	if r502_game != null and user != r502_game:
		return L.t("r502.block.game", { "name": MercTypes.shown_name(r502_game.display_name) })
	return ""



func _r502_strength(attacker, steps) -> int:
	if not (attacker is Merc):
		return 0
	var amount:= 0
	if int(r502_str.get(attacker, 0)) != 0:
		amount += _plus(steps, L.t("r502.calc.lone"), int(r502_str[attacker]), true)
	if attacker == r502_game:
		amount += _plus(steps, L.t("r502.calc.game"), R502_GAME_STRENGTH, true)
	return amount



func _r502_on_kill(killer: Merc) -> void:
	if killer == null:
		return
	for merc in _living_mercs():
		var gain: int = Notables.stat(merc, "own_kill_strength") if merc == killer else -Notables.stat(merc, "others_kill_strength")
		if gain == 0:
			continue
		r502_str[merc] = int(r502_str.get(merc, 0)) + gain
		_log(L.t("r502.log.own_kill" if gain > 0 else "r502.log.other_kill", { "name": MercTypes.shown_name(merc.display_name), "n": absi(gain) }))
		if Effects.enabled and fx != null and merc_views.has(merc):
			fx.float_text(_view_of(merc).body.get_global_rect().get_center() - Vector2(0, 40), "%s %+d" % [L.t("status.strength.name"), gain],
				Color(1.0, 0.6, 0.3) if gain > 0 else Color(0.6, 0.6, 0.75), 20)



func _r502_ally_block(who: Merc, amount: int) -> int:
	if amount <= 0 or acting_merc == null or who == acting_merc or Notables.stat(acting_merc, "ally_block_percent") <= 0:
		return amount
	return maxi(amount * Notables.stat(acting_merc, "ally_block_percent") / 100, 1)



func _r502_parry(merc: Merc) -> bool:
	var thunder:= r502_thunder.has(merc)
	if not thunder and int(r502_guard.get(merc, 0)) <= 0:
		return false
	var enemy:= acting_enemy
	if thunder:
		var would:= 0
		if enemy != null and not enemy.is_dead():
			var action:= _action_of(enemy)
			var base:= int(action.get("damage", action.get("damage_all", 0)))
			if base > 0:
				would = _attack_damage(enemy, merc, base)
		r502_thunder[merc] = int(r502_thunder[merc]) + would
		merc.statuses["r502_thunder"] = r502_thunder[merc]
		if Effects.enabled and fx != null and merc_views.has(merc) and would > 0:
			fx.float_text(_view_of(merc).body.get_global_rect().get_center() - Vector2(0, 54), L.t("r502.fx.stored", { "n": would }), Color(1.0, 0.9, 0.3), 20)
	else:
		r502_guard[merc] = int(r502_guard[merc]) - 1
		if r502_guard[merc] <= 0:
			r502_guard.erase(merc)
			merc.statuses.erase("r502_parry")
	_log(L.t("r502.log.parry", { "name": MercTypes.shown_name(merc.display_name), "enemy": enemy.display_name if enemy != null else "" }))
	if Effects.enabled and fx != null and merc_views.has(merc):
		fx.float_text(_view_of(merc).body.get_global_rect().get_center() - Vector2(0, 30), L.t("r502.fx.parry"), Color(1.0, 0.92, 0.45), 26)
		if enemy != null and enemies.has(enemy):
			_trick("parry", merc, { "to": enemy })
	return true



func _r502_sim_parry(merc: Merc) -> int:
	if r502_thunder.has(merc):
		return 99
	return int(r502_guard.get(merc, 0))



func _r502_turn_start() -> void:
	r502_spent.clear()

	if turn_number == 1:
		for merc in _living_mercs():
			next_draw_bonus += Notables.stat(merc, "start_draw")

	for merc in r502_thunder.keys():
		var stored: int = r502_thunder[merc]
		r502_thunder.erase(merc)
		merc.statuses.erase("r502_thunder")
		if merc.is_dead():
			continue
		r502_spent.append(merc)
		var percent: int = CardData.THUNDER_PERCENT[clampi(merc.tier, 1, 5)]
		var drop: int = stored * percent / 100
		r502_last_drop = drop
		if drop <= 0:
			continue
		Chatter.card_line(merc, "r502.card_end.%s" % merc.notable)
		acting_merc = merc
		var hit: Array = []
		for enemy in _living_enemies():
			enemy.take_damage(drop)
			hit.append(enemy)
		_log(L.t("r502.log.thunder_drop", { "name": MercTypes.shown_name(merc.display_name), "n": drop, "stored": stored, "x": CardData.THUNDER_TIMES_TEXT[clampi(merc.tier, 1, 5)] }), "", true)
		if Effects.enabled and fx != null:
			for enemy in hit:
				if enemies.has(enemy):
					fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 20), str(drop), Color(1.0, 0.9, 0.3), 28)
		_resolve_deaths()
		acting_merc = null

	for merc in r502_locked:
		if not merc.is_dead():
			merc.statuses["r502_out" if r502_locked[merc] == "out" else "r502_tired"] = 1

	if r502_talker != null and r502_listen.is_empty():
		if not r502_talker.is_dead():
			Chatter.card_line(r502_talker, "r502.card_end.%s" % r502_talker.notable)
		_log(L.t("r502.log.talk_end"))
		r502_talker = null



func _r502_turn_end() -> void:
	if r502_game == null:
		return
	var merc:= r502_game
	r502_game = null
	merc.statuses.erase("r502_game")
	if merc.is_dead():
		return
	r502_locked[merc] = "out"
	merc.statuses["r502_out"] = 1
	Chatter.card_line(merc, "r502.card_end.%s" % merc.notable)
	_log(L.t("r502.log.game_out", { "name": MercTypes.shown_name(merc.display_name) }), "", true)



func _r502_play(card: CardData, user: Merc) -> void:
	if user == null:
		return
	Chatter.card_line(user, "r502.card_use.%s" % user.notable)
	match card.nb_trick:
		"the_game":
			r502_game = user
			user.statuses["r502_game"] = 1
			var want:= maxi(MAX_HAND - hand.size(), 0)
			var before:= hand.size()
			if want > 0:
				_draw_cards(want)
			_log(L.t("r502.log.the_game", { "name": MercTypes.shown_name(user.display_name), "n": hand.size() - before }), "", true)
		"thunder_back":
			r502_thunder[user] = 0
			user.statuses["r502_thunder"] = 0
			_log(L.t("r502.log.thunder_on", { "name": MercTypes.shown_name(user.display_name) }), "", true)
		"talk_out":
			r502_talker = user
			r502_locked[user] = "tired"
			user.statuses["r502_tired"] = 1
			for enemy in _living_enemies():
				r502_listen[enemy] = R502_TALK_TURNS
				enemy.statuses["r502_listen"] = R502_TALK_TURNS
				if Effects.enabled and fx != null and enemies.has(enemy):
					fx.float_text(_view_of(enemy).body.get_global_rect().get_center() - Vector2(0, 40), L.t("r502.fx.listen"), Color(0.95, 0.85, 0.45), 20)
			_log(L.t("r502.log.talk_out", { "name": MercTypes.shown_name(user.display_name) }), "", true)



func _r502_listen_turn(enemy: Enemy) -> bool:
	if not r502_listen.has(enemy):
		return false
	var left: int = int(r502_listen[enemy]) - 1
	if left <= 0:
		r502_listen.erase(enemy)
		enemy.statuses.erase("r502_listen")
	else:
		r502_listen[enemy] = left
		enemy.statuses["r502_listen"] = left
	message_label.text = "%s: %s" % [enemy.display_name, L.t("r502.intent.listen")]
	enemy_skip_notes[enemy] = L.t("r502.intent.listen")
	return true



func _r502_listen_intent(enemy: Enemy) -> Array:
	var next:= L.t("battle.sep.comma").join(EnemyTypes.describe_action(_action_of(enemy)))
	return [{ "icon": "r502_listen", "value": str(r502_listen[enemy]), "title": L.t("r502.intent.listen"),
		"text": L.t("r502.intent.listen_text", { "n": r502_listen[enemy], "next": next }) }, { "label": L.t("r502.intent.listen") }]
