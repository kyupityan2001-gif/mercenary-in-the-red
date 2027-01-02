class_name CardData
extends Resource








const BASE_SCALE:= { 1: 100, 2: 115, 3: 135, 4: 160, 5: 190 }
const TECHNIQUE_SCALE:= { 2: 100, 3: 130, 4: 150, 5: 160 }

static var scaling_enabled:= true

@export var card_name: String = ""
@export var cost: int = 1

@export var reach: int = 1
@export var damage: int = 0

@export var hits: int = 1

@export var block: int = 0

@export var block_front: int = 0

@export var enemy_statuses: Dictionary = {}

@export var self_statuses: Dictionary = {}

@export var target_all: bool = false

@export var exhaust: bool = false

@export var unplayable: bool = false

@export var scar: bool = false


@export var burden: bool = false
@export var dread: bool = false
@export var bond: bool = false




@export var front_count: int = 0

@export var block_self: int = 0

@export var block_all: int = 0

@export var allies_statuses: Dictionary = {}

@export var ignore_block: bool = false

@export var piercing: bool = false

@export var armor_break: bool = false

@export var taunt: bool = false

@export var energy_gain: int = 0

@export var receiver_statuses: Dictionary = {}


@export var hp_cost: int = 0

@export var lost_hp_per: int = 0
@export var lost_hp_damage: int = 0

@export var strip_block: bool = false

@export var push_back: bool = false
@export var pull_front: bool = false

@export var self_front: bool = false
@export var self_back: bool = false

@export var target_rear: bool = false

@export var all_enemy_statuses: Dictionary = {}

@export var any_target: bool = false


@export var ignore_sturdy: bool = false

@export var ignore_dodge: bool = false

@export var lure_mark: int = 0

@export var flinch_percent: int = 0

@export var windup_percent: int = 0

@export var fresh_percent: int = 0


@export var swap_ally: bool = false

@export var cure: Array = []


@export var fitting: String = ""

@export var fitting2: String = ""
@export var source_path: String = ""

@export var hit_statuses: Dictionary = {}

@export var guard_statuses: Dictionary = {}

@export var finisher_percent: int = 0

@export var pull_one: bool = false

@export var push_one: bool = false
# 気付けの酒：回復の最低値 / 怪しい薬：X＋N を 1ターンに 1度（false なら 1戦闘に 1度） / 竜骨の針：戻ったときのコスト −N（そのターンだけ）
@export var heal_min: int = 0
# 包み布：得たブロックの N% を、いちばん HP の少ない味方にも / 狐の尾：使うと、只の入れ替え ＋N / 罠師の油：罠にかかった敵・柵の前の敵へのダメージ N%
# 戦士の帯：使うと筋力 ＋N（1ターンに 1回） / 盗人の指：倒すと盗品 ＋N
@export var fit_share_low_percent: int = 0
@export var fit_swaps: int = 0
@export var fit_trap_percent: int = 0
@export var fit_strength_turn: int = 0
@export var kill_steal_loot: int = 0
@export var x_once_turn: bool = false
@export var return_cost_cut: int = 0
# 押し出す・引っ張るマス数（push_one・pull_one のとき。1 なら 1つ）
@export var move_steps: int = 1

@export var guard_sturdy: int = 0

@export var heal_owner: int = 0

@export var lasting_block_percent: int = 0

@export var cleanse: int = 0

@export var draw: int = 0


@export var tier_draw: int = 0

@export var next_energy: int = 0

@export var kill_draw: int = 0

@export var next_reach2: int = 0
@export var next_single: int = 0

@export var discard_pick: int = 0

@export var step_forward: bool = false

@export var once_draw: int = 0


@export var next_cost_cut: int = 0

@export var dragon_percent: int = 0

@export var force_flinch: bool = false

@export var appraise: bool = false


@export var rear_bonus: int = 0

@export var heal_ally: int = 0

@export var not_front_bonus: int = 0

@export var risen_percent: int = 0

@export var twin_hits: bool = false

@export var opening_unblockable: bool = false

@export var delay_windup: int = 0

@export var mimic: bool = false



@export var cond: String = ""

@export var cond_damage: int = 0
@export var cond_percent: int = 0


@export var cond_partial_percent: int = 0
@export var cond_hits: int = 0

@export var cond_draw: int = 0

@export var cond_block: int = 0
@export var cond_block_percent: int = 0

@export var cond_block_self: int = 0
@export var cond_block_front: int = 0

@export var cond_statuses: Dictionary = {}
@export var cond_self_statuses: Dictionary = {}
@export var cond_receiver_statuses: Dictionary = {}

@export var cond_all: bool = false
@export var cond_pierce: bool = false
# 相手が【動かされた】敵なら、その攻撃は【貫通】（槍の道）
@export var moved_pierce: bool = false
@export var cond_flinch: bool = false

@export var block_damage_cap: int = 0

@export var per_weak_block: int = 0

@export var share_block_percent: int = 0

@export var swap_block: int = 0

@export var neighbor_only: bool = false

@export var wounded_only: bool = false

@export var next_ranged: int = 0

@export var next_other_attack: int = 0
@export var next_other_cost_cut: int = 0

@export var next_attack_poison: int = 0

@export var kill_energy: int = 0

@export var break_statuses: Dictionary = {}

@export var poison_burst: int = 0
@export var cond_burst: int = 0

@export var strength_times: int = 0
# ダメージの上乗せ（筋力・武器・特性・仕込みなど、カードの数字に足される分）を2倍で数える
@export var bonus_twice: bool = false

@export var hit_moved: bool = false


@export var cond_instead: bool = false

@export var cond_block_all: int = 0
@export var cond_allies_statuses: Dictionary = {}

@export var five_block: int = 0

@export var users_hits: int = 0


@export var step_either: bool = false

@export var step_back: bool = false

@export var kill_gold: int = 0

@export var burst_percent: int = 0

@export var poison_double: int = 0

@export var pair_statuses: Dictionary = {}

@export var reverse_enemies: bool = false

@export var stash: bool = false

@export var hold_pick: int = 0

@export var hand_reset: bool = false
@export var reset_fewer: int = 0


@export var fence_hp: int = 0

@export var fence_thorns: int = 0

@export var fence_rebuild: int = 0

@export var fence_heal: int = 0

@export var fence_repair: bool = false

@export var fence_clear: bool = false

@export var fence_restore: bool = false

@export var place_boost: int = 0

@export var armor_all: int = 0


@export var trap_damage: int = 0
@export var trap_statuses: Dictionary = {}
@export var trap_flinch: bool = false
@export var trap_push: bool = false
@export var trap_count: int = 0

@export var trap_trigger: bool = false

@export var trapped_statuses: Dictionary = {}

@export var per_trap_statuses: Dictionary = {}


@export var barrel_damage: int = 0
@export var barrel_side: int = 0
@export var barrel_count: int = 0

@export var detonate: int = 0

@export var blast_all: int = 0

@export var barrel_boost: int = 0

@export var front_ally_damage: int = 0

@export var extra_text: String = ""
@export var clear_fatigue: int = 0
@export var cost_cut: int = 0



@export var lure: bool = false

@export var style: String = ""

@export var technique: bool = false



@export var shield_break: bool = false

@export var next_draw: int = 0

@export var self_cleanse: int = 0

@export var echo_next: bool = false

@export var grit_again: bool = false

@export var cond_next_cut: int = 0

@export var cond_next_other: int = 0

@export var cond_ranged: bool = false

@export var push_first: bool = false

@export var burst_cap: int = 0

@export var per_status_damage: int = 0

@export var next_turn_block: int = 0

@export var drop_block: bool = false

@export var cond_turn_cut: int = 0

@export var ally_hp_cost: int = 0

@export var grit_block: int = 0

@export var add_fatigue: int = 0

@export var no_attack_turn: bool = false

@export var breath_song: bool = false

@export var bone_cost: bool = false

@export var bone_wall: bool = false



@export var dragon_trick: String = ""





@export var necro_trick: String = ""

@export var soul_cost: int = 0

const NECRO_TARGETS:= ["deepen", "mark", "doom", "cling", "beckon", "scale"]

const NECRO_NO_DAMAGE_LINE:= ["spear", "blast", "march", "bullet"]




const NECRO_487:= ["order", "rebuild", "line", "carve", "kshield", "kguard"]

const NECRO_ALLY:= ["rebuild", "carve", "shave", "brand", "mad", "lastcry", "copies", "rebirth"]





const NECRO_5:= ["reap", "corpse", "corpse_x", "shave", "cshield", "puppet", "rotwall", "chain", "brand"]

const NECRO_NEEDS_CORPSE:= ["cshield", "puppet", "rotwall", "chain"]

@export var corpse_summon: int = 0

@export var lasting_corpse_kill: int = 0





@export var fixed_numbers: bool = false
@export var necro_num: int = 0
@export var necro_num2: int = 0

const NECRO_489:= ["cling", "mad", "beckon", "bstorm"]





const NECRO_490:= ["lastcry", "bullet", "scythe", "dchain", "avatar", "proxy", "legion", "fusion", "msong", "copies", "rebirth", "bell", "scale", "possess", "kingdom", "dance"]




@export var kin_trick: String = ""

const THUNDER_PERCENT:= { 1: 70, 2: 70, 3: 70, 4: 100, 5: 150 }
const THUNDER_TIMES_TEXT:= { 1: "0.7", 2: "0.7", 3: "0.7", 4: "1", 5: "1.5" }


@export var nb_trick: String = ""
@export var kin_num: int = 0

const KIN_TARGETS:= ["pack_hunt", "scheme", "swallow", "possess", "blood_lord"]


const BONE_ORDER_DAMAGE:= 5
const DEAD_LINE_DAMAGE:= 3
const CARVE_MAX:= 3
const KNIGHT_SHIELD_BACK:= 4
const KNIGHT_CHARGE_PER:= 3



@export var mark_moved: bool = false

@export var combo_draw: int = 0

@export var fatigue_block: int = 0

@export var heal_wounded: int = 0

@export var far_bonus: int = 0

@export var guard_halve_poison: bool = false

@export var retain: bool = false

@export var innate: bool = false

@export var fleeting: bool = false



@export var cond_with: PackedStringArray = []

@export var cond_count: int = 0

@export var partners: PackedStringArray = []

@export var axis: String = ""
@export var role: String = ""

@export var rare: bool = false

@export var lasting: bool = false

@export var lasting_turn_block_all: int = 0
@export var lasting_turn_strength_all: int = 0
@export var lasting_turn_arrows: int = 0
@export var lasting_end_poison_all: int = 0

@export var make_arrows: int = 0
@export var arrow_statuses: Dictionary = {}

@export var arrow_turn_bonus: int = 0

@export var arrow: bool = false

@export var sly_draw: int = 0
@export var sly_energy: int = 0
@export var sly_dodge: int = 0

@export var per_mark_damage: int = 0
@export var marks_keep: bool = false

@export var junk: String = ""

@export var mist: bool = false

@export var ember_cut: int = 0

@export var fit_kill_draw: int = 0

@export var kill_merit: int = 0

@export var twin_hit: bool = false

@export var keepsake: bool = false

@export var keepsake_from: String = ""


@export var fit_gold: int = 0

@export var fit_kill_block: int = 0


@export var fit_damage: int = 0

@export var fit_block: int = 0

@export var guard_cure: Array = []

@export var fit_power: int = 0

@export var return_once: bool = false

@export var oath_percent: int = 0

@export var sash_block: bool = false

@export var wide_percent: int = 0

@export var tactic_skip: int = 0

@export var seal_cut: int = 0


@export var fit_hits: int = 0

@export var x_plus: int = 0

@export var power_damage: int = 0
@export var power_block: int = 0

@export var first_card_percent: int = 0

@export var heal_percent: int = 0

@export var self_cure: Array = []

@export var fit_twice: bool = false


@export var fit_flat: Dictionary = {}

@export var fit_block_all: int = 0

@export var twin_half: bool = false

@export var pierce_first: bool = false

@export var x_plus_once: int = 0


@export var guard_proof: bool = false

@export var aim_double: bool = false

@export var leader_rear_percent: int = 0

@export var hunt_merit: int = 0


@export var call_out: bool = false


@export var riposte_percent: int = 0

@export var counter_cut: int = 0

@export var execute_percent: int = 0

@export var kill_return: bool = false

@export var roar: bool = false

@export var behind_front: bool = false

@export var throw_lock: bool = false

@export var allies_cut: int = 0

@export var rise_flag: bool = false

@export var rotate_enemies: bool = false
@export var front_statuses: Dictionary = {}

@export var bowl_percent: int = 0

@export var random_hits: bool = false

@export var per_attack_used: int = 0

@export var behind_percent: int = 0
# すぐ後ろの敵にも炎上を付ける・両隣の敵にも炎上を付ける（火薬の道）
@export var behind_burn: int = 0
@export var side_burn: int = 0

@export var next_attack_double: bool = false

@export var pin: bool = false

@export var ricochet: bool = false

@export var twin_turn: bool = false

@export var poison_transfer: int = 0

@export var deep_poison: int = 0

@export var steal_block: bool = false

@export var kill_loot: int = 0

@export var fence_riposte: int = 0

@export var stake_block: int = 0

@export var trap_chain: bool = false

@export var lure_to_trap: bool = false

@export var trap_reset: bool = false

@export var timed_blast: int = 0

@export var fuse_boost: int = 0

@export var chain_blast: bool = false

@export var block_strike: int = 0

@export var armor_double: bool = false

@export var sword_dance: int = 0



@export var cost_x: bool = false



@export var x_kind: String = ""

@export var x_bonus_at: int = 0

@export var x_amount: int = 0

@export var x_push: bool = false

@export var x_kill_gold: int = 0

@export var x_self_hurt: bool = false

var x_value:= -1
var x_times:= -1


@export var siege_place: String = ""

@export var siege_stage: int = 1

@export var siege_reload: bool = false

@export var siege_tighten: int = 0

@export var siege_volley: bool = false

@export var retain_tier: int = 0


@export var pass_venom: int = 0

@export var pass_venom_bow: int = 0

@export var poison_add_percent: int = 0

@export var cond_poison_add_percent: int = 0

@export var cond_breaks: bool = false


@export var block_strike_cap: int = 0

@export var team_strike_cap: int = 0

@export var per_crew_block: int = 0

@export var per_fence_block: int = 0

@export var share_move: bool = false

@export var cond_block_prev: bool = false

@export var block_partners: int = 0

@export var hide_rogue: bool = false

@export var cond_allies_next_attack: int = 0

@export var cond_min_pos: int = 0

@export var cond_prev_block_cap: int = 0

@export var combo2_with: PackedStringArray = []
@export var combo2_draw: int = 0

@export var cond_strength_first: int = 0

@export var cond_replay: bool = false

@export var lines_hits: int = 0

@export var break_draw: int = 0

@export var pain_cap: int = 0

@export var cond_armor_break: bool = false
@export var cond_shield_break: bool = false

@export var strip_all: bool = false

@export var kill_power: int = 0




@export var lasting_keep_block: bool = false
@export var lasting_guard_hit: int = 0
@export var lasting_last_stand: int = 0
@export var lasting_third_hits: int = 0
@export var lasting_play_ping: int = 0
@export var lasting_kill_rush: int = 0
@export var lasting_frenzy_loss: int = 0
@export var lasting_unity_block: int = 0


@export var halve_block: bool = false

@export var per_break_status: int = 0

@export var counter_weak: int = 0


@export var pass_with: PackedStringArray = []
@export var pass_hits: int = 0
@export var pass_damage: int = 0
@export var pass_shield_break: bool = false
@export var pass_behind: bool = false
@export var pass_target: bool = false


@export var turn_buff_with: PackedStringArray = []
@export var turn_buff_damage: int = 0
@export var turn_buff_target: bool = false
@export var turn_buff_moved: bool = false
@export var turn_buff_statuses: Dictionary = {}
@export var cond_turn_buff_damage: int = 0

@export var behind_mark: bool = false

@export var cond_only_damage: bool = false

@export var partners_statuses: Dictionary = {}

@export var cond_fence_twice: bool = false

@export var lines_block_all: int = 0

@export var cond_push_back: bool = false

@export var disarm: int = 0

@export var vuln_times: bool = false

@export var per_lasting_draw: int = 0
@export var per_lasting_block_all: int = 0

@export var rotate_back: bool = false



@export var lasting_drum: int = 0
@export var lasting_line_vuln: int = 0
@export var lasting_team_stand: bool = false
@export var lasting_move_power: int = 0
@export var lasting_hedge: int = 0


@export var cond_make_arrows: int = 0

@export var arrows_crew: PackedStringArray = []
@export var arrows_crew_plus: int = 0

@export var arrows_times: int = 0

@export var cond_push_one: bool = false

@export var bundle_arrows: int = 0

@export var poison_spread_cap: int = 0

@export var choke: int = 0

@export var random_poison: int = 0
@export var random_poison_times: int = 0

@export var pass_statuses: Dictionary = {}
@export var pass_hit_statuses: Dictionary = {}

@export var trap_poison: int = 0

@export var cond_poison_all: int = 0

@export var corpse_burst: bool = false

@export var cond_per_mark_damage: int = 0

@export var marks_per_crew: int = 0

@export var marks_times: bool = false


@export var lasting_arrow_ping: int = 0
@export var lasting_poison_keep: bool = false
@export var lasting_poison_weak: int = 0
# 蝕む影：毒を付けるたびに、その敵に脆弱も付ける
@export var lasting_poison_vuln: int = 0
@export var lasting_hit_mark: int = 0
@export var lasting_true_sight: bool = false
@export var lasting_bow_ping: int = 0


@export var self_next_behind: bool = false
@export var cond_self_next_behind: bool = false

@export var cond_behind: bool = false

@export var behind_hp_percent: int = 0
@export var behind_hp_boss_percent: int = 0

@export var poison_add_cap: int = 0

@export var behind_poison: int = 0
@export var behind_cap_plus: int = 0

@export var halve_poison: bool = false

@export var poison_card_cut: int = 0

@export var x_all_at: int = 0

@export var cond_poison_double: int = 0

@export var poison_triple: int = 0

@export var keg_poison: int = 0

@export var cond_reset_plus: int = 0

@export var cond_scatter_foes: bool = false



@export var lasting_always_behind: bool = false
@export var lasting_zero_draw: int = 0
@export var lasting_poison_plus: int = 0
@export var lasting_discard_draw: int = 0
@export var lasting_rogue_ping: int = 0
const REMAKE_DANCE_MAX:= 3
const REMAKE_SENSE_MAX:= 3
const REMAKE_ROGUE_MAX:= 6


@export var fence_keep_block: bool = false

@export var fence_strike_cap: int = 0

@export var turn_block_cap: int = 0

@export var works_card_cut: int = 0

@export var cond_pass_damage: int = 0

@export var fire_engines: int = 0
@export var cond_fire_engines: int = 0

@export var fence_break_pass: int = 0

@export var fence_break_blast: bool = false

@export var cond_fence_heal: int = 0

@export var spring_all_draw: int = 0

@export var cond_trap_trigger: bool = false

@export var trap_trigger_double: bool = false

@export var trap_armor_break: bool = false
@export var trap_front_blast: int = 0

@export var cond_trap_statuses: Dictionary = {}
@export var cond_trap_bow_aim: int = 0

@export var cond_extra_traps: int = 0
@export var cond_extra_barrels: int = 0

@export var next_barrel_plus: int = 0

@export var chain_detonate_bonus: int = 0

@export var cond_detonate_all: bool = false

@export var allies_next_attack: int = 0

@export var next_works_cut: int = 0

@export var self_hp_percent: int = 0



@export var lasting_fort_block: int = 0
@export var lasting_engine_twice: bool = false
@export var lasting_trap_twice: bool = false
@export var lasting_net_trap: int = 0
@export var lasting_keg_double: bool = false
@export var lasting_death_chain: int = 0
@export var lasting_works_draw: int = 0

@export var lasting_works_boost: int = 0
const REMAKE_WORKS_MAX:= 4


@export var burst_ticks: bool = false

@export var next_poison_cut: int = 0

@export var cure_all: bool = false

@export var hidden_damage: int = 0

@export var poison_execute: int = 0

@export var poison_level_cap: int = 0

@export var poisoned_poison: int = 0

@export var per_poisoned_draw: int = 0




@export var lasting_contagion: int = 0
@export var lasting_venom_cloak: int = 0
@export var lasting_end_weak_poisoned: int = 0
@export var lasting_end_poison_poisoned: int = 0
@export var lasting_miasma: int = 0
@export var lasting_hidden_double: bool = false
const PATH_MIASMA_MAX:= 8


@export var bare_damage: int = 0

@export var bare_hits: int = 0

@export var bare_bleed: int = 0

@export var parry_strike: bool = false

@export var execute_bare: bool = false

@export var parry_keep: bool = false

@export var kill_heal: int = 0

@export var x_breaks: bool = false

@export var next_self_attack: int = 0

@export var break_stun: bool = false

@export var break_dull_per: int = 0

@export var strip_armor_keep: int = 0

@export var kick_to_trap: bool = false

@export var spark_keg: int = 0

@export var berserk_turns: int = 0
@export var berserk_percent: int = 0

@export var knock_more: int = 0

@export var armor_strike: bool = false

@export var cut_in_front: bool = false

@export var challenge: bool = false



@export var lasting_parry_keep: bool = false
@export var lasting_attack_parry: int = 0
@export var lasting_hit_dull: int = 0
@export var lasting_proxy_vow: bool = false
@export var lasting_knock_hit: int = 0
@export var lasting_turn_block_self: int = 0
const PATH_DULL_MAX:= 5
const PATH_KNOCK_MAX:= 5

const KNOCK_LIMIT:= 4
const KNOCK_BOSS_PERCENT:= 10


@export var charge: bool = false

@export var charge_step_damage: int = 0

@export var charge_two_at: int = 0
@export var charge_all_at: int = 0

@export var charge_per_foe: bool = false

@export var charge_swap_at: int = 0

@export var charge_dodge_per: int = 0

@export var charge_return: bool = false

@export var next_charge_plus: int = 0

@export var back_steps: int = 0


@export var forward_steps: int = 0

@export var pass_ally_block: int = 0

@export var moved_extra_damage: int = 0

@export var per_mover_damage: int = 0
@export var per_mover_cap: int = 0

@export var moved_vuln_damage: int = 0

@export var per_moved_foe_damage: int = 0
@export var per_moved_foe_cap: int = 0

@export var meet_tip_damage: int = 0
@export var meet_tip_weak: int = 0

@export var swap_pair: bool = false

@export var ready_target: bool = false

@export var front_ally_next_attack: int = 0

@export var drawn_other_cut: int = 0

@export var allies_card_cut_count: int = 0
@export var allies_card_cut: int = 0

@export var ally_halved: bool = false

@export var rise_block: int = 0
@export var rise_percent: int = 0

@export var low_ally_block: int = 0







@export var lasting_runup: int = 0
@export var lasting_runup_cap: int = 0
@export var lasting_charge_double: bool = false
@export var lasting_end_back: bool = false
@export var lasting_moved_plus: int = 0
@export var lasting_pike: int = 0
@export var lasting_pike_wind_double: bool = false
@export var lasting_moved_ping: int = 0
@export var lasting_moved_percent: int = 0
@export var lasting_forest: int = 0
@export var lasting_team_attack: int = 0
@export var lasting_outlive: bool = false
@export var lasting_first_other: int = 0
@export var lasting_half_guard: int = 0
const PATH_FOREST_MAX:= 6


@export var per_aim_damage: int = 0

@export var x_eat_arrows: bool = false

@export var random_no_repeat: bool = false

@export var sure_next: bool = false

@export var aim_keep: bool = false

@export var battle_arrow_damage: bool = false

@export var focus_double: bool = false

@export var focus_after: int = 0

@export var kill_focus: int = 0

@export var bleed_pierce: bool = false

@export var kill_hide: bool = false
@export var behind_times: int = 0

@export var lasting_kill_hide: int = 0

@export var bleed_damage: int = 0
@export var behind_damage: int = 0

@export var per_bleed_damage: int = 0
@export var behind_per_bleed: int = 0

@export var behind_more_hits: int = 0

@export var behind_hit_bleed: int = 0

@export var pre_back_steps: int = 0

@export var return_edge_damage: int = 0
@export var return_edge_bleed: int = 0

@export var steal_percent: int = 0
@export var behind_steal_percent: int = 0

@export var steal_block_cap: int = 0

@export var sly_damage: int = 0
@export var sly_steal: int = 0
@export var sly_block: int = 0

@export var clues: int = 0
@export var behind_clues: int = 0
@export var kill_clues: int = 0

@export var steal_buffs: int = 0

@export var front_bind: int = 0





@export var lasting_arrow_plus: int = 0
@export var lasting_end_volley: int = 0
@export var lasting_end_volley_per: int = 0
@export var lasting_idle_focus: int = 0
@export var lasting_focus_keep: bool = false
@export var lasting_kill_focus: int = 0
@export var lasting_behind_first: int = 0
@export var lasting_hit_bleed: int = 0
@export var lasting_sly_ping: int = 0
@export var lasting_sly_steal: int = 0
@export var lasting_kill_steal: int = 0
@export var lasting_draw_discard: int = 0
@export var lasting_bind_plus: int = 0
@export var lasting_bind_steal: int = 0


@export var loot: int = 0
@export var behind_loot: int = 0


@export var sly_loot: int = 0
@export var lasting_sly_loot: int = 0
@export var lasting_kill_loot: int = 0
@export var cond_loot: int = 0

@export var copy_move: bool = false


@export var line_pick: int = 0
@export var line_peek: int = 0
@export var max_tier_plus: int = 0

@export var max_tier_free: bool = false

@export var lasting_line_cards: int = 0
@export var lasting_line_draw: int = 0

@export var lasting_mirror: bool = false

var stolen_mark:= ""

var mirrored:= false

var copied_move:= false
var face_image: Texture2D = null

const LOOT_SLY_MAX:= 2

static var live_loot_full:= false
const PATH_BLEED_MAX:= 9

const STEAL_CAP:= 30


static var live_arrows:= -1
static var live_clue_full:= false


@export var trap_boost_all: int = 0
@export var lure_any: bool = false
@export var swap_trap: bool = false

@export var trap_chain_next: int = 0

@export var reset_count: int = 0
@export var spring_all: bool = false


@export var fence_up: bool = false
@export var fence_reflect_turn: int = 0
@export var turn_block_strike: bool = false



@export var barrel_armor_break: bool = false

@export var powder: bool = false
@export var barrel_grow: int = 0
@export var barrel_boost_all: int = 0
@export var ignite_boost: int = 0
@export var barrel_random: int = 0
@export var barrel_random_damage: int = 0
@export var chain_new_kegs: int = 0


@export var side_damage: int = 0
@export var keg_double: bool = false
@export var self_blast: int = 0
@export var x_self_hurt_per: int = 0





@export var lasting_trap_hit: int = 0
@export var lasting_trap_poison: int = 0
@export var lasting_trap_draw: int = 0
@export var lasting_trap_neighbor: bool = false
@export var lasting_trap_random: int = 0
@export var lasting_trap_brittle: int = 0
@export var lasting_trap_mark: int = 0
@export var lasting_tower: int = 0
@export var lasting_tower_fence: int = 0
@export var lasting_fort_cut: int = 0
@export var lasting_fast_reload: bool = false
@export var lasting_end_fence_strike: int = 0
@export var lasting_turn_keg: int = 0
@export var lasting_fuse_chain: bool = false
@export var lasting_fuse_plus: int = 0
@export var lasting_keg_plus: int = 0
@export var lasting_keg_any_range: bool = false
@export var lasting_keg_renew: int = 0



@export var cond_block_match: bool = false

@export var cond_prev_statuses: Dictionary = {}

@export var arrows_prev_owner: bool = false

@export var cond_partners_statuses: Dictionary = {}

@export var cond_or_moved: bool = false

@export var cond_pull_front: bool = false

@export var cond_push_more: int = 0

@export var cond_steal_percent: int = 0

@export var cond_focus_after: int = 0

@export var cond_focus_first: int = 0

@export var cond_focus_double: bool = false

@export var focus_per_crew: int = 0

@export var cond_bare_damage: int = 0



@export var overflow_next: bool = false

@export var pain_break_at: int = 0

@export var cond_behind_now: bool = false



func works_card() -> bool:
	return places_work() or siege_card()

const GRIT_BLOCK_CAP:= 10

const X_KINDS:= ["hits", "hits1", "storm", "scatter", "stab", "times", "next_all", "next_self", "traps", "focus"]

const SIEGE_KINDS:= ["ballista", "catapult", "ram"]





func motion() -> String:
	if style != "":
		return style
	var ranged:= reach >= Reach.RANGED
	if damage > 0:
		if target_all or front_count > 0:
			return Effects.RAIN if ranged else Effects.SWEEP
		if ranged:
			return Effects.SHOOT
		return Effects.THRUST if reach >= 2 else Effects.SLASH
	if block + block_self + block_front + block_all > 0 or fence_hp > 0:
		return Effects.GUARD
	if not enemy_statuses.is_empty():
		return Effects.POISON if enemy_statuses.keys() == ["poison"] else Effects.WEAKEN
	return Effects.RALLY




func scaled(value: int, tier: int) -> int:
	var base:= value
	if scaling_enabled and tier > 0 and not fixed_numbers:
		var table: Dictionary = TECHNIQUE_SCALE if technique else BASE_SCALE
		base = (value * table.get(tier, 100) + 50) / 100

	return base * x_times if x_times >= 0 else base



func describe_for_tier(tier: int) -> String:
	return get_description(scaled(damage, tier), func(base: int) -> int: return scaled(base, tier), tier)



func headline(tier: int) -> int:
	if damage > 0:
		return scaled(damage, tier)
	return scaled(maxi(maxi(block, block_self), maxi(block_front, block_all)), tier)




func needs_ally_target() -> bool:
	return (block > 0 or swap_ally or next_cost_cut > 0 or share_block_percent > 0 or not receiver_statuses.is_empty() or heal_ally > 0 or cut_in_front \
		or step_either or not cure.is_empty() or necro_trick in NECRO_ALLY) \
		and not needs_target() and not target_all and front_count == 0



func needs_target() -> bool:
	return not target_all and front_count == 0 and not target_rear and necro_trick != "strangle" and not hit_moved and not behind_front and not random_hits and not rotate_enemies and not charge_per_foe and not ready_target \
		and (block_strike > 0 or steal_block or poison_transfer > 0 or deep_poison > 0 or lure_to_trap or damage > 0 or not enemy_statuses.is_empty() or push_back or pull_front or pull_one or push_one or lure or appraise or poison_burst > 0 \
		or poison_double > 0 or places_trap_on_target() or (barrel_damage > 0 and barrel_count == 0) or trap_trigger or barrel_boost > 0 \
		or (detonate == 1 and any_target) or call_out or disarm > 0 or bundle_arrows > 0 or poison_spread_cap > 0 or marks_per_crew > 0 or poison_triple > 0 or fence_strike_cap > 0 or steal_buffs > 0 or copy_move or lure_any or swap_trap or turn_block_strike or chain_new_kegs > 0 or (not cond_statuses.is_empty() and cond in TARGET_CONDS) or necro_trick in NECRO_TARGETS or kin_trick in KIN_TARGETS)



func places_trap() -> bool:
	return trap_damage > 0 or not trap_statuses.is_empty() or trap_flinch or trap_push or trap_front_blast > 0


func places_trap_on_target() -> bool:
	return places_trap() and trap_count == 0



func places_work() -> bool:
	return fence_hp > 0 or places_trap() or barrel_damage > 0 or barrel_random > 0







const COND_WORDS:= {
	"poison": ["card.cond_word.poison", ["毒"]], "vulnerable": ["card.cond_word.vulnerable", ["脆弱"]], "weak": ["card.cond_word.weak", ["弱体"]],
	"weak_vuln": ["card.cond_word.weak_vuln", ["弱体", "脆弱"]], "poison_vuln": ["card.cond_word.poison_vuln", ["毒", "脆弱"]],
	"moved": ["card.cond_word.moved", ["動かされた"]], "flinched": ["card.cond_word.flinched", ["怯んだ"]],
	"winding": ["card.cond_word.winding", ["溜め"]], "moved_vuln": ["card.cond_word.moved_vuln", ["動かされた", "脆弱"]],
	"vuln_low": ["card.cond_word.vuln_low", ["脆弱"]], "vuln_winding": ["card.cond_word.vuln_winding", ["脆弱", "溜め"]],
	"all_three": ["card.cond_word.all_three", ["毒", "脆弱", "弱体"]],
	"combo": ["card.cond_word.combo", ["連携"]], "wounded": ["card.cond_word.wounded", ["HP半分以下"]], "block": ["card.cond_word.block", ["ブロック"]],
	"hidden": ["card.cond_word.hidden", ["隠れる", "回避"]], "second": ["card.cond_word.second", []], "no_attack": ["card.cond_word.no_attack", []],
	"three_users": ["card.cond_word.three_users", []],
	"ally_wounded": ["card.cond_word.ally_wounded", ["HP半分以下"]], "front_wounded": ["card.cond_word.front_wounded", ["HP半分以下"]],
	"ally_low": ["card.cond_word.ally_low", []],

	"four": ["card.cond_word.four", ["4人以上"]], "five": ["card.cond_word.five", ["5人以上"]],

	"behind": ["card.cond_word.behind", ["背後"]], "moved_flinched": ["card.cond_word.moved_flinched", ["動かされた", "怯んだ"]],
	"low": ["card.cond_word.low", []],

	"fence": ["card.cond_word.fence", ["柵"]],

	"after_attack": ["card.cond_word.after_attack", []], "first_use": ["card.cond_word.first_use", []], "first_turn": ["card.cond_word.first_turn", []],
	"self_low": ["card.cond_word.self_low", []], "veteran": ["card.cond_word.veteran", []], "young": ["card.cond_word.young", []],
	"no_trap": ["card.cond_word.no_trap", ["罠"]],

	"no_guard": ["card.cond_word.no_guard", ["守りなし"]],

	"bow_attack": ["card.cond_word.bow_attack", ["連携"]],

	"combo_with": ["card.cond_word.combo_with", ["連携", "組むカード"]], "crew": ["card.cond_word.crew", ["組むカード"]],
	"front_with": ["card.cond_word.front_with", ["組むカード"]], "hit_by": ["card.cond_word.hit_by", ["組むカード"]],

	"crew_all": ["card.cond_word.crew_all", ["組むカード"]], "trapped": ["card.cond_word.trapped", ["罠"]],

	"self_moved": ["card.cond_word.self_moved", []], "either_moved": ["card.cond_word.either_moved", ["動かされた"]],
	"flag_up": ["card.cond_word.flag_up", ["持続"]], "works_up": ["card.cond_word.works_up", ["柵", "罠"]],
	"self_front": ["card.cond_word.self_front", []], "lasting_n": ["card.cond_word.lasting_n", ["持続"]],

	"self_rear": ["card.cond_word.self_rear", []],

	"trap_sprung": ["card.cond_word.trap_sprung", ["罠"]], "keg_blew": ["card.cond_word.keg_blew", ["火薬樽"]],
	"trap_hurt": ["card.cond_word.trap_hurt", ["罠"]], "keg_hurt": ["card.cond_word.keg_hurt", ["火薬樽"]],

	"weak_poison": ["card.cond_word.weak_poison", ["弱体", "毒"]], "two_poisoned": ["card.cond_word.two_poisoned", ["毒"]],
	"foe_ailing": ["card.cond_word.foe_ailing", ["毒", "弱体"]],

	"half": ["card.cond_word.half", []], "armored": ["card.cond_word.armored", ["装甲"]], "hit_turn": ["card.cond_word.hit_turn", []],
	"stab_low": ["card.cond_word.stab_low", ["背後"]],

	"trap_turn": ["card.cond_word.trap_turn", ["罠"]],

	"any_moved": ["card.cond_word.any_moved", ["動かされた"]],

	"advance_full": ["card.cond_word.advance_full", ["進めたら"]], "retreat_full": ["card.cond_word.retreat_full", ["下がれたら"]],
}


const COND_PHRASES:= {
	"poison": "card.cond_phrase.poison", "vulnerable": "card.cond_phrase.vulnerable", "weak": "card.cond_phrase.weak",
	"weak_vuln": "card.cond_phrase.weak_vuln", "poison_vuln": "card.cond_phrase.poison_vuln",
	"moved": "card.cond_phrase.moved", "flinched": "card.cond_phrase.flinched",
	"winding": "card.cond_phrase.winding", "moved_vuln": "card.cond_phrase.moved_vuln",
	"vuln_low": "card.cond_phrase.vuln_low", "vuln_winding": "card.cond_phrase.vuln_winding",
	"all_three": "card.cond_phrase.all_three",
	"wounded": "card.cond_phrase.wounded", "block": "card.cond_phrase.block",
	"hidden": "card.cond_phrase.hidden", "second": "card.cond_phrase.second", "no_attack": "card.cond_phrase.no_attack",
	"three_users": "card.cond_phrase.three_users",
	"ally_wounded": "card.cond_phrase.ally_wounded", "front_wounded": "card.cond_phrase.front_wounded",
	"ally_low": "card.cond_phrase.ally_low",
	"moved_flinched": "card.cond_phrase.moved_flinched", "low": "card.cond_phrase.low",
	"fence": "card.cond_phrase.fence",
	"after_attack": "card.cond_phrase.after_attack", "first_use": "card.cond_phrase.first_use", "first_turn": "card.cond_phrase.first_turn",
	"self_low": "card.cond_phrase.self_low", "veteran": "card.cond_phrase.veteran", "young": "card.cond_phrase.young",
	"no_trap": "card.cond_phrase.no_trap",
	"no_guard": "card.cond_phrase.no_guard",
	"bow_attack": "card.cond_phrase.bow_attack",
	"front_with": "card.cond_phrase.front_with", "hit_by": "card.cond_phrase.hit_by",
	"crew_all": "card.cond_phrase.crew_all", "trapped": "card.cond_phrase.trapped",
	"self_moved": "card.cond_phrase.self_moved", "either_moved": "card.cond_phrase.either_moved", "flag_up": "card.cond_phrase.flag_up",
	"works_up": "card.cond_phrase.works_up", "self_front": "card.cond_phrase.self_front", "lasting_n": "card.cond_phrase.lasting_n",
	"self_rear": "card.cond_phrase.self_rear",
	"trap_sprung": "card.cond_phrase.trap_sprung", "keg_blew": "card.cond_phrase.keg_blew", "trap_hurt": "card.cond_phrase.trap_hurt", "keg_hurt": "card.cond_phrase.keg_hurt",
	"weak_poison": "card.cond_phrase.weak_poison", "two_poisoned": "card.cond_phrase.two_poisoned", "foe_ailing": "card.cond_phrase.foe_ailing",
	"half": "card.cond_phrase.half", "armored": "card.cond_phrase.armored", "hit_turn": "card.cond_phrase.hit_turn", "stab_low": "card.cond_phrase.stab_low",
	"trap_turn": "card.cond_phrase.trap_turn",
	"any_moved": "card.cond_phrase.any_moved",
	"advance_full": "card.cond_phrase.advance_full", "retreat_full": "card.cond_phrase.retreat_full",

	"crew": "card.cond_phrase.crew", "combo_with": "card.cond_phrase.combo_with", "four": "card.cond_phrase.four", "five": "card.cond_phrase.five",

	"combo": "card.cond_phrase.combo",
}

const COND_PARTS:= {
	"moved_vuln": ["card.cond_part.moved_vuln.0", "card.cond_part.moved_vuln.1", "card.cond_part.moved_vuln.2"],
	"vuln_low": ["card.cond_part.vuln_low.0", "card.cond_part.vuln_low.1", "card.cond_part.vuln_low.2"],
	"vuln_winding": ["card.cond_part.vuln_winding.0", "card.cond_part.vuln_winding.1", "card.cond_part.vuln_winding.2"],
	"all_three": ["card.cond_part.all_three.0", "card.cond_part.all_three.1", "card.cond_part.all_three.2"],
}

const TARGET_CONDS:= ["poison", "vulnerable", "weak", "weak_vuln", "poison_vuln", "moved", "flinched", "winding",
	"moved_vuln", "vuln_low", "vuln_winding", "all_three", "moved_flinched", "low", "no_trap", "no_guard", "hit_by", "trapped", "either_moved", "works_up", "trap_hurt", "keg_hurt", "weak_poison", "half", "armored", "hit_turn", "stab_low", "trap_turn"]

const RECEIVER_CONDS:= ["ally_wounded", "ally_low"]



func cond_terms() -> Array:
	return COND_WORDS[cond][1] if COND_WORDS.has(cond) else []



static func cond_word(id: String) -> String:
	return L.t(COND_WORDS[id][0]) if COND_WORDS.has(id) else ""



func cond_name() -> String:
	if cond == "crew" and cond_count <= 1:
		return L.t("card.cond_word.crew_one", { "who": Remake.keys_text(cond_with) })
	if cond in Remake.PARTNER_CONDS:
		return L.t(COND_WORDS[cond][0], { "who": Remake.keys_text(cond_with), "n": cond_count })
	if cond == "lasting_n":
		return L.t(COND_WORDS[cond][0], { "n": maxi(cond_count, 1) })
	return cond_word(cond)



func cond_explain() -> String:
	if cond not in Remake.PARTNER_CONDS:
		return ""


	return L.t("remake.cond_explain.%s" % cond, { "who": Remake.keys_detail_text(cond_with) if cond != "crew_all" else Remake.keys_text(cond_with), "n": cond_count })



static func cond_part(id: String, index: int) -> String:
	return L.t(COND_PARTS[id][index]) if COND_PARTS.has(id) else ""




static var _ja_keys:= {}



# 2体以上に当たる攻撃（散り身の敵には半分）
func multi_target() -> bool:
	return target_all or wide_percent > 0 or behind_percent > 0 or side_damage > 0 or random_hits or chain_blast


# 条件が2つ重なって初めて強くなる「難しいが強い」カード（カードの左に赤い菱形の印）
const RISKY_CONDS:= ["vuln_low", "vuln_winding", "weak_poison"]

func risky() -> bool:
	return moved_vuln_damage > 0 or cond_partial_percent > 0 or cond in RISKY_CONDS


func shown_name() -> String:
	return text_of(card_name)



func shown_extra() -> String:
	return text_of(extra_text)



func shown_extra_for(tier: int) -> String:
	var grown:= DeadBand.extra_text_for(self, tier) if necro_trick != "" else ""

	if kin_trick != "":
		grown = DeadBand.kin_extra_for(self, tier)

	if nb_trick == "thunder_back" and tier > 0:
		grown = L.t("r502.card.thunder_extra", { "x": THUNDER_TIMES_TEXT[clampi(tier, 1, 5)] })
	return grown if grown != "" else shown_extra()



static func text_of(ja_text: String) -> String:
	if ja_text == "":
		return ""
	if _ja_keys.is_empty():
		for key in L.keys():
			if key.begins_with("card.") and key.count(".") == 2 and (key.ends_with(".name") or key.ends_with(".extra")):
				var ja:= L.text_in(L.SOURCE, key)
				if ja != "" and not _ja_keys.has(ja):
					_ja_keys[ja] = key
	return L.t(_ja_keys[ja_text]) if _ja_keys.has(ja_text) else (L.said(ja_text) if L.lang == L.SOURCE else ja_text)



static func ratio_text(percent: int) -> String:
	if percent == 50:
		return L.t("card.word.half")
	if percent % 10 == 0 and percent < 100:
		return L.t("card.word.tenths", { "n": percent / 10 })
	return "%d%%" % percent



func block_line(amount: int) -> String:
	if neighbor_only:
		return L.t("card.line.block_neighbor", { "n": amount })
	if needs_ally_target():
		return L.t("card.line.block_ally", { "n": amount })
	return L.t("card.line.self_block_n", { "n": amount })



static func _x_text(percent: int) -> String:
	return str(percent / 100) if percent % 100 == 0 else str(percent / 100.0)



static func _times_text(percent: int) -> String:
	return "×%d" % (percent / 100) if percent % 100 == 0 else "×%s" % str(percent / 100.0)



static func _status_bit(id: String, amount: int) -> String:
	return L.t("card.cond.status", { "status": Status.display_name(id), "n": amount })






# 今のカードに出しているダメージ（武器などを足した数）。文を組む間だけ入る。-1＝カードだけの数字で書く
static var now_damage:= -1
# 条件が効いていない時のダメージ。「＋n」はこれから数える（now_damage には、満たした条件の分がもう入っている）
static var plain_damage:= -1


func _percent_of(tier: int, percent: int) -> int:
	var from: int = plain_damage if plain_damage >= 0 else now_damage
	return int((from if from >= 0 else scaled(damage, tier)) * percent / 100.0)


func cond_line(tier: int = 0, short: bool = false) -> String:
	if not COND_WORDS.has(cond):
		return ""
	var parts: PackedStringArray = []
	if cond_damage > 0:
		parts.append(L.t("card.cond.plus", { "n": scaled(cond_damage, tier) }))
		if cond_pierce:
			parts.append(L.t("card.cond.pierce_tag"))
	if cond_percent > 0:
		if damage > 0:
			# 合計でなく、増える分を書く。2段の条件（has_partial）では、2段目は1段目からさらに増える分
			var more: int = _percent_of(tier, cond_percent) - _percent_of(tier, cond_partial_percent if has_partial() else 100)
			var key:= "card.cond.plus" if hits <= 1 else "card.more.dmg_each" + ("_short" if short else "")
			parts.append(L.t(key, { "n": more }))
		else:
			parts.append(_times_text(cond_percent))

		if cond_pierce and cond_damage <= 0:
			parts.append(L.t("card.cond.pierce_tag"))
	if cond_hits > hits:
		parts.append(L.tn("card.more.hits", cond_hits - hits))
	if block_damage_cap > 0:
		if short:
			parts.append(L.t("card.cond.block_dmg_short"))
		else:
			parts.append(L.t("card.cond.block_dmg_that" if cond == "block" else "card.cond.block_dmg_own", { "n": scaled(block_damage_cap, tier) }))
	if cond_all:
		parts.append(L.t("card.cond.all"))
	if cond_flinch:
		parts.append(L.t("card.cond.flinch_short" if short else "card.cond.flinch"))
	if cond_burst > poison_burst:
		parts.append(L.tn("card.more.burst", cond_burst - poison_burst))
	if cond_block > 0:
		parts.append(L.t("card.cond.plus", { "n": scaled(cond_block, tier) }))
	if cond_block_percent > 0:
		var main_block:= 0
		for amount in [block, block_self, block_front, block_all]:
			if amount > 0:
				main_block = amount
				break
		if main_block > 0:
			parts.append(L.t("card.more.block", { "n": int(scaled(main_block, tier) * cond_block_percent / 100.0) - scaled(main_block, tier) }))
		else:
			parts.append(L.t("card.cond.block_times", { "times": _times_text(cond_block_percent) }))
	if cond_block_self > 0:
		parts.append(L.t("card.line.self_block_n", { "n": scaled(cond_block_self, tier) }))
	if cond_block_front > 0:
		parts.append(L.t("card.line.front_block_n", { "n": scaled(cond_block_front, tier) }))
	if cond_block_all > 0:
		parts.append(L.t("card.cond.all_block_tight" if cond_instead and block_self > 0 and not cond_allies_statuses.is_empty() else "card.line.all_block_n",
			{ "n": scaled(cond_block_all, tier) }))
	for id in cond_allies_statuses:
		var bit_args:= { "status": Status.display_name(id), "n": st("cond_allies_statuses", id, tier) }

		var all_key:= "card.cond.all_status_plus" if allies_statuses.has(id) else "card.cond.all_status"
		parts.append(L.t("card.cond.status" if cond_block_all > 0 and block_self > 0 else all_key, bit_args))
	for id in cond_statuses:

		if enemy_statuses.has(id):
			parts.append(L.t("card.cond.status_plus", { "status": Status.display_name(id), "n": st("cond_statuses", id, tier) }))
		else:
			parts.append(L.t("card.cond.status_give", { "status": Status.display_name(id), "n": st("cond_statuses", id, tier) }))
	for id in cond_self_statuses:
		parts.append(L.t("card.cond.self_status_plus" if self_statuses.has(id) else "card.cond.self_status", { "status": Status.display_name(id), "n": st("cond_self_statuses", id, tier) }))
	for id in cond_receiver_statuses:
		parts.append(_status_bit(id, st("cond_receiver_statuses", id, tier)))
	if cond_draw > 0:

		parts.append(L.tn("card.cond.draw_more" if total_draw() > 0 else "card.line.draw", cond_draw))

	if cond_ranged:
		parts.insert(0, L.t("card.word.ranged"))
	if cond_next_cut > 0:
		parts.append(L.t("card.cond.next_cut", { "n": cond_next_cut }))
	if cond_next_other > 0:
		parts.append(L.t("card.cond.next_other", { "n": cond_next_other }))
	if cond_turn_cut > 0:
		parts.append(L.t("card.cond.turn_cut", { "n": cond_turn_cut }))

	if cond_poison_add_percent > 0:
		parts.append(L.t("card.cond.poison_full") if cond_poison_add_percent == 100 else L.t("card.cond.poison_percent", { "n": cond_poison_add_percent }))
	if cond_breaks:
		parts.append(L.t("card.cond.breaks"))

	if team_strike_cap > 0:
		parts.append(L.t("remake.cond.team_strike", { "n": scaled(team_strike_cap, tier) }))
	if cond_block_prev:
		parts.append(L.t("remake.cond.block_prev"))
	if cond_allies_next_attack > 0:
		parts.append(L.t("remake.cond.allies_next_attack", { "n": cond_allies_next_attack }))
	if cond_prev_block_cap > 0:
		parts.append(L.t("remake.cond.prev_block", { "n": scaled(cond_prev_block_cap, tier) }))
	if cond_strength_first > 0:
		parts.insert(0, L.t("remake.cond.strength_first", { "n": cond_strength_first }))
	if cond_replay:
		parts.append(L.t("remake.cond.replay"))
	if cond_armor_break and cond_shield_break:
		parts.append(L.t("card.cond.breaks"))
	elif cond_armor_break:
		parts.append(L.t("remake.cond.armor_break"))
	elif cond_shield_break:
		parts.append(L.t("remake.cond.shield_break"))

	if cond_turn_buff_damage > 0:
		parts.append(L.t("remake.cond.turn_buff", { "n": scaled(cond_turn_buff_damage, tier) }))
	if cond_fence_twice:
		parts.append(L.t("remake.cond.fence_twice"))
	if cond_push_back:
		parts.append(L.t("remake.cond.push_back"))

	if cond_make_arrows > 0:
		parts.append(L.t("remake.cond.arrows", { "n": cond_make_arrows }))
	if cond_push_one:
		parts.append(L.t("remake.cond.push_one"))
	if cond_poison_all > 0:

		var poison_key:= "remake.cond.poison_all_more" if target_all and enemy_statuses.has("poison") else ("remake.cond.poison_others" if enemy_statuses.has("poison") else "remake.cond.poison_all")
		parts.append(L.t(poison_key, { "n": status_amount("enemy_statuses", "poison", cond_poison_all, tier) }))
	if cond_per_mark_damage > 0:
		parts.append(L.t("remake.cond.per_mark", { "n": scaled(cond_per_mark_damage, tier) }))

	if behind_hp_percent > 0:
		parts.append(L.t("remake.cond.hp_percent", { "n": behind_hp_percent, "boss": behind_hp_boss_percent }))
	if cond_behind or cond_behind_now:
		parts.append(L.t("remake.cond.behind"))
	if cond_self_next_behind:
		parts.append(L.t("remake.cond.self_behind"))
	if cond_poison_double > 0:
		parts.append(L.t("remake.cond.poison_double"))
	if cond_reset_plus > 0:
		parts.append(L.t("remake.cond.reset_plus", { "n": cond_reset_plus }))
	if cond_scatter_foes:
		parts.append(L.t("remake.cond.scatter"))

	if cond_pass_damage > 0:

		parts.append(L.t("card.cond.plus_instead", { "old": scaled(pass_damage, tier), "n": scaled(cond_pass_damage, tier) }) if pass_damage > 0 else L.t("card.cond.plus", { "n": scaled(cond_pass_damage, tier) }))
	if cond_fire_engines > 0:
		parts.append(L.t("remake.cond.fire_engines", { "n": cond_fire_engines }))
	if cond_fence_heal > 0:
		parts.append(L.t("remake.cond.fence_heal", { "n": scaled(cond_fence_heal, tier) }))
	if cond_trap_trigger:
		parts.append(L.t("remake.cond.trap_trigger"))
	for id in cond_trap_statuses:

		parts.append(L.t("remake.cond.trap_status_plus" if trap_statuses.has(id) else "remake.cond.trap_status", { "status": Status.display_name(id), "n": st("cond_trap_statuses", id, tier) }))
	if cond_trap_bow_aim > 0:
		parts.append(L.t("remake.cond.trap_bow_aim", { "n": cond_trap_bow_aim }))
	if cond_extra_traps > 0:
		parts.append(L.t("remake.cond.extra_traps", { "n": cond_extra_traps + maxi(trap_count, 1) }))
	if cond_extra_barrels > 0:
		parts.append(L.t("remake.cond.extra_barrels", { "n": cond_extra_barrels + maxi(barrel_count, 1) }))
	if cond_detonate_all:
		parts.append(L.t("remake.cond.detonate_all"))

	if trap_trigger_double and cond != "":
		parts.append(L.t("remake.cond.trap_double"))
	if cond_block_match:
		parts.append(L.t("remake.cond.block_match"))
	for id in cond_prev_statuses:
		parts.append(L.t("remake.cond.prev_status", { "status": Status.display_name(id), "n": int(cond_prev_statuses[id]) }))
	for id in cond_partners_statuses:
		parts.append(L.t("remake.cond.partners_status", { "who": Remake.keys_text(cond_with), "status": Status.display_name(id), "n": int(cond_partners_statuses[id]) }))
	if cond_pull_front:
		parts.append(L.t("remake.cond.pull_front"))
	if cond_push_more > 0:
		parts.append(L.t("remake.cond.push_more", { "n": cond_push_more + 1 }))
	if cond_loot > 0:
		parts.append(L.t("r493.cond.loot", { "n": cond_loot }))
	if cond_focus_after > 0:
		parts.append(L.t("remake.cond.focus_after", { "n": cond_focus_after }))
	if cond_focus_first > 0:
		parts.insert(0, L.t("remake.cond.focus_first", { "n": scaled(cond_focus_first, tier) }))
	if cond_focus_double:
		parts.append(L.t("remake.cond.focus_double"))
	if cond_bare_damage > 0:
		parts.append(L.t("remake.cond.bare", { "n": scaled(cond_bare_damage, tier) }))

	var joined:= L.t("card.join").join(parts)
	if has_partial():
		var partial_text:= L.t("card.cond.plus", { "n": _percent_of(tier, cond_partial_percent) - _percent_of(tier, 100) }) if damage > 0 else _times_text(cond_partial_percent)
		return L.t("card.cond.partial", { "phrase": cond_part(cond, 1), "partial": partial_text, "rest": cond_part(cond, 2), "effects": joined })

	if cond_only_damage and joined == "":
		joined = L.t("remake.cond.deal_damage")
	elif cond_only_damage:

		joined = L.t("card.join").join(PackedStringArray([L.t("remake.cond.deal_damage")]) + parts)

	return cond_says(cond_phrase(), (L.t("card.cond_said.instead") if cond_instead else "") + joined)


# 効果の文は「条件なら、効果」の順。【】はキーワードの名前だけに使い、条件は囲まない（決まり＝research\card_text_rules_design.md）
# 効果が記号・数・【】で始まる時は、読点を入れない（「【背後】なら＋9」「出血の付いた敵なら【貫通】」）
static func cond_says(phrase: String, effects: String) -> String:
	phrase = phrase.strip_edges().trim_suffix("、").trim_suffix("，")
	if L.lang == L.SOURCE:
		return phrase + ("" if effects == "" or effects[0] in "＋−×【（0123456789" else "、") + effects
	return phrase + ("，" if L.lang == "zh" else " ") + effects


# 条件の文。キーワードで言える物は card.cond_said、ほかは card.cond_phrase
const COND_SAID:= ["behind", "no_guard", "combo", "combo_with", "bow_attack", "crew"]

func cond_phrase() -> String:
	var key: String = "card.cond_said." + cond if cond in COND_SAID else String(COND_PHRASES[cond])
	if cond == "advance_full" and forward_steps <= 1:
		key = "card.cond_phrase.advance_one"
	elif cond == "front_with" and cond_min_pos > 0:
		key = "card.cond_phrase.front_with_rear"
	elif cond == "crew" and cond_count <= 1:
		key = "card.cond_phrase.crew_one"
	elif cond == "combo_with" and cond_or_moved:
		key = "card.cond_said.combo_with_or_moved"
	return L.t(key, { "who": Remake.keys_text(cond_with) if cond in Remake.PARTNER_CONDS else "", "n": maxi(cond_count, 1), "pos": cond_min_pos, "rank": cond_min_pos + 1 })


# カードの面に効果まで入らない時、条件だけを見せる文
func cond_word_only() -> String:
	return cond_phrase().strip_edges().trim_suffix("、").trim_suffix("，").trim_suffix(":").trim_suffix(",") + "…"



func has_partial() -> bool:
	return cond_partial_percent > 0 and COND_PARTS.has(cond)



const SLAM_DAMAGE:= [5, 10, 20, 30, 40]


static func slam_damage(tier: int) -> int:
	return SLAM_DAMAGE[clampi(tier, 1, SLAM_DAMAGE.size()) - 1]


func rule_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []

	if aim_double:
		lines.append(L.t("card.rule.aim_double"))
	if leader_rear_percent > 0:
		lines.append(L.t("card.rule.leader_rear", { "x": str(leader_rear_percent / 100.0) }))
	if hunt_merit > 0:
		lines.append(L.t("card.rule.hunt_merit", { "n": hunt_merit }))

	if keepsake_from != "":
		lines.append(L.t("card.rule.keepsake", { "name": MercTypes.shown_name(keepsake_from) }))
	if lure_mark > 0:
		lines.append(L.t("card.rule.lure_mark", { "n": scaled(lure_mark, tier) }))

	if push_one:
		lines.append(L.t("card.rule.push_one") if move_steps <= 1 else L.t("card.rule.push_n", { "n": move_steps }))
	if pull_one:
		lines.append(L.t("card.rule.pull_one") if move_steps <= 1 else L.t("card.rule.pull_n", { "n": move_steps }))
	if lasting_block_percent >= 100:
		lines.append(L.t("card.rule.lasting_block"))
	if flinch_percent > 0:
		lines.append(L.t("card.rule.flinch_easy"))

	if neighbor_only and block <= 0 and share_block_percent <= 0:
		lines.append(L.t("card.rule.neighbor"))
	if share_block_percent > 0 and not share_move:
		lines.append(L.t("card.rule.share_half") if share_block_percent == 50 else L.t("card.rule.share_percent", { "n": share_block_percent }))
	if swap_block > 0:
		lines.append(L.t("card.rule.swap_block", { "n": scaled(swap_block, tier) }))
	if per_weak_block > 0:
		lines.append(L.t("card.rule.per_weak", { "n": scaled(per_weak_block, tier) }))
	if strength_times > 1:
		lines.append(L.t("card.rule.strength_times", { "n": strength_times }))
	if bonus_twice:
		lines.append(L.t("card.rule.bonus_twice"))
	if hit_moved:
		lines.append(L.t("card.rule.hit_moved") + (L.t("card.line.moved_pierce_tail") if moved_pierce else ""))
	if poison_burst > 0 and burst_cap > 0:
		pass

	elif poison_burst > 0 and burst_percent >= 100:
		lines.append(L.t("card.rule.burst_full" + ("_all" if target_all else "")))
	elif poison_burst > 0 and burst_percent > 0:
		lines.append(L.t("card.rule.burst_percent" + ("_all" if target_all else ""), { "n": burst_percent }))
	elif poison_burst > 0:
		lines.append(L.tn("card.rule.burst_times" + ("_all" if target_all else ""), poison_burst))

	if poison_double >= 99:

		lines.append(L.t("card.rule.poison_double_full" + ("_all" if target_all else "")))
	elif poison_double > 0:
		lines.append(L.t("card.rule.poison_double" + ("_all" if target_all else ""), { "n": poison_double }))
	for id in pair_statuses:
		lines.append(L.t("card.rule.pair_status", { "status": Status.display_name(id), "n": st("pair_statuses", id, tier) }))
	if reverse_enemies:
		lines.append(L.t("card.rule.reverse"))
	if kill_gold > 0:
		lines.append(L.t("card.rule.kill_gold", { "n": kill_gold }))

	if hold_pick > 0:
		lines.append(L.t("card.rule.hold_pick", { "n": hold_pick }))
	elif stash:
		lines.append(L.t("card.rule.stash"))
	if hand_reset and reset_fewer >= 0:
		lines.append(L.t("card.rule.hand_reset") if reset_fewer <= 0 else L.t("card.rule.hand_reset_fewer", { "n": reset_fewer }))
	lines.append_array(work_lines(tier))

	lines.append_array(siege_lines(tier))
	if next_ranged > 0:
		lines.append(L.t("card.rule.next_ranged", { "n": next_ranged }))
	if next_other_attack > 0:
		lines.append(L.t("card.rule.next_other_attack", { "n": next_other_attack }))
	if next_other_cost_cut > 0:
		lines.append(L.t("card.rule.next_other_cost", { "n": next_other_cost_cut }))

	if pass_venom > 0:
		lines.append(L.t("card.rule.pass_venom", { "n": status_amount("enemy_statuses", "poison", pass_venom, tier) }))
		if pass_venom_bow > 0:
			lines.append(L.t("card.rule.pass_venom_bow", { "bow": status_amount("enemy_statuses", "poison", pass_venom_bow, tier) }))
	if poison_add_percent == 50:
		lines.append(L.t("card.rule.poison_add_half"))
	elif poison_add_percent == 100:
		lines.append(L.t("card.rule.poison_add_full"))
	elif poison_add_percent > 0 and poison_add_percent % 100 == 0:
		lines.append(L.t("card.rule.poison_add_times", { "x": poison_add_percent / 100 }))
	elif poison_add_percent > 0:
		lines.append(L.t("card.rule.poison_add_percent", { "n": poison_add_percent }))

	if poison_add_percent > 0:
		lines[-1] += L.t("card.rule.poison_stays")
	if next_attack_poison > 0:
		lines.append(L.t("card.rule.next_attack_poison", { "n": status_amount("enemy_statuses", "poison", next_attack_poison, tier) }))
	for id in break_statuses:
		lines.append(L.t("card.rule.break_status", { "status": Status.display_name(id), "n": st("break_statuses", id, tier) }))
	if kill_energy > 0:
		if kill_draw > 0 and extra_text == "":
			lines.append(L.tn("card.rule.kill_energy_draw", kill_draw, { "energy": kill_energy }))
		else:
			lines.append(L.t("card.rule.kill_energy", { "n": kill_energy }))
	elif kill_draw > 0 and extra_text == "":
		lines.append(L.tn("card.rule.kill_draw", kill_draw))
	if users_hits > 0:
		lines.append(L.t("card.rule.users_hits", { "n": users_hits }))
	if breath_song:
		lines.append(L.t("card.rule.breath_song"))
	if bone_cost:
		lines.insert(0, L.t("dead452.rule.bone_cost"))
	if bone_wall:
		lines.append(L.t("dead452.rule.bone_wall"))
	lines.append_array(taught_lines(tier))

	lines.append_array(path_tech_lines(tier))

	lines.append_array(remake_lines(tier))

	lines.append_array(remake1_lines(tier))

	lines.append_array(remake2_lines(tier))

	lines.append_array(remake3_lines(tier))

	lines.append_array(remake4_lines(tier))

	lines.append_array(remake5_lines(tier))

	lines.append_array(path_remake_lines(tier))
	var line:= cond_line(tier)
	if line != "":
		lines.append(line)

	if moved_vuln_damage > 0:
		lines.append(L.t("pr.line.moved_vuln", { "n": scaled(moved_vuln_damage, tier) }))

	if hidden_damage > 0:
		lines.append(L.t("pr.line.hidden_damage", { "n": scaled(hidden_damage, tier) }))
	if five_block > 0:
		lines.append(L.t("card.rule.five_block", { "n": scaled(five_block, tier) }))
	return lines



func remake_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if lasting_turn_block_all > 0:
		lines.append(L.t("remake.line.turn_block_all", { "n": scaled(lasting_turn_block_all, tier) }))
	if lasting_turn_strength_all > 0:
		lines.append(L.t("remake.line.turn_strength_all", { "n": lasting_turn_strength_all }))
	if lasting_turn_arrows > 0:
		lines.append(L.t("remake.line.turn_arrows", { "n": lasting_turn_arrows }))
	if lasting_end_poison_all > 0:
		lines.append(L.t("remake.line.end_poison_all", { "n": status_amount("enemy_statuses", "poison", lasting_end_poison_all, tier) }))
	if make_arrows > 0:
		lines.append(L.t("remake.line.make_arrows", { "n": make_arrows }))
		for id in arrow_statuses:
			lines.append(L.t("remake.line.arrow_status", { "status": Status.display_name(id), "n": arrow_statuses[id] }))
	if arrow_turn_bonus > 0:
		lines.append(L.t("remake.line.arrow_bonus", { "n": arrow_turn_bonus }))
	if per_mark_damage > 0:
		lines.append(L.t("remake.line.per_mark" if marks_keep else "remake.line.per_mark_spend", { "n": scaled(per_mark_damage, tier) }))
	var sly: PackedStringArray = []
	if sly_draw > 0:
		sly.append(L.tn("card.line.draw", sly_draw))
	if sly_energy > 0:
		sly.append(L.t("remake.line.sly_energy", { "n": sly_energy }))
	if sly_dodge > 0:
		sly.append(L.t("remake.line.sly_dodge", { "n": sly_dodge }))
	if not sly.is_empty():
		lines.append(L.t("remake.line.sly", { "effects": L.t("card.join").join(sly) }))
	return lines



func remake1_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if strip_all:
		lines.append(L.t("remake.line.strip_all"))

	if force_flinch and extra_text == "" and not technique:
		lines.append(L.t("remake.line.force_flinch"))

	if lasting_block_percent > 0 and lasting_block_percent < 100:
		lines.append(L.t("remake.line.half_lasting") if lasting_block_percent == 50 else L.t("remake.line.part_lasting", { "n": lasting_block_percent }))
	if per_crew_block > 0:
		lines.append(L.t("remake.line.per_crew_block", { "who": Remake.keys_text(cond_with), "n": scaled(per_crew_block, tier) }))
	if per_fence_block > 0:
		lines.append(L.t("remake.line.per_fence_block", { "n": scaled(per_fence_block, tier) }))
	if block_partners > 0:
		lines.append(L.t("remake.line.block_partners", { "who": Remake.keys_text(cond_with), "n": scaled(block_partners, tier) }))
	if hide_rogue:
		lines.append(L.t("remake.line.hide_rogue"))
	if share_move:
		lines.append(L.t("remake.line.share_move") if share_block_percent >= 100 or neighbor_only else L.t("pr.line.share_half"))
	if lines_hits > 0:
		lines.append(L.t("remake.line.lines_hits", { "n": lines_hits }))
	if break_draw > 0:
		lines.append(L.tn("remake.line.break_draw", break_draw))
	if pain_cap > 0:
		lines.append(L.t("remake.line.pain", { "who": Remake.keys_text(partners if not partners.is_empty() else cond_with), "n": scaled(pain_cap, tier) }))

	if pain_break_at > 0:
		lines.append(L.t("r492.line.pain_break", { "n": pain_break_at }))
	if kill_power > 0:
		lines.append(L.t("remake.line.kill_power", { "n": kill_power }))
	if combo2_draw > 0 and not combo2_with.is_empty():
		lines.append(L.tn("remake.line.combo2_draw", combo2_draw, { "who": Remake.keys_text(combo2_with) }))

	if lasting_keep_block:
		lines.append(L.t("remake.line.keep_block"))
	if lasting_guard_hit > 0:
		lines.append(L.t("remake.line.guard_hit", { "n": lasting_guard_hit }))
	if lasting_last_stand > 0:
		lines.append(L.t("remake.line.last_stand", { "n": lasting_last_stand }))
	if lasting_third_hits > 0:
		lines.append(L.t("remake.line.third_hits", { "n": lasting_third_hits }))
	if lasting_play_ping > 0:
		lines.append(L.t("remake.line.play_ping", { "n": lasting_play_ping, "sword": lasting_play_ping * 2 }))
	if lasting_kill_rush > 0:
		lines.append(L.t("remake.line.kill_rush", { "n": lasting_kill_rush }))
	if lasting_frenzy_loss > 0:
		lines.append(L.t("remake.line.frenzy", { "n": lasting_frenzy_loss }))
	if lasting_unity_block > 0:

		lines.append(L.t("remake.line.unity", { "n": crew_per(lasting_unity_block, tier) }) + crew_now("盾", lasting_unity_block, tier))
	return lines



const REMAKE_UNITY_MAX:= 5

const REMAKE_SKY_MAX:= 6



static func crew_per(base: int, tier: int) -> int:
	if tier <= 0:
		return base
	return (base * int(BASE_SCALE.get(tier, 100)) + 99) / 100



static func crew_alive(line: String) -> int:
	var party: Array = load("res://scripts/battle.gd").party
	if party.is_empty():
		return -1
	return party.filter(func(merc): return merc != null and not merc.is_dead() and not merc.escort and merc.line() == line).size()



static func crew_now(line: String, base: int, tier: int) -> String:
	var count:= crew_alive(line)
	if count < 0:
		return ""
	var per:= crew_per(base, tier)
	return L.t("r380.now", { "c": count, "n": per, "t": count * per })

const REMAKE_DRUM_MAX:= 6



func remake2_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if halve_block:
		lines.append(L.t("remake.line.halve_block"))
	if per_break_status > 0:
		lines.append(L.t("remake.line.per_break", { "n": scaled(per_break_status, tier) }))
	if vuln_times:
		lines.append(L.t("remake.line.vuln_times"))
	if cond_only_damage:
		lines.append(L.t("remake.line.cond_only"))
	if counter_weak > 0:
		lines.append(L.t("remake.line.counter_weak", { "n": counter_weak }))
	if behind_mark:
		lines.append(L.t("remake.line.behind_mark"))
	if disarm > 0:
		lines.append(L.t("remake.line.disarm", { "n": scaled(disarm, tier) }))
	if rotate_back:
		lines.append(L.t("remake.line.rotate_back"))

	var passed: PackedStringArray = []
	if pass_hits > 0:
		passed.append(L.t("remake.line.pass_hits", { "n": pass_hits }))
	if pass_damage > 0:
		passed.append(L.t("card.cond.plus", { "n": scaled(pass_damage, tier) }))
	if pass_shield_break:
		passed.append(L.t("remake.cond.shield_break"))
	if pass_behind:
		passed.append(L.t("remake.line.pass_behind"))
	if not passed.is_empty():
		lines.append(L.t("remake.line.pass_on" if pass_target else "remake.line.pass", { "who": Remake.keys_long_text(pass_with), "effects": L.t("card.join").join(passed) }))

	var buffs:= turn_buff_effects(tier)
	if not buffs.is_empty():
		lines.append(L.t("remake.line.buff_all" if turn_buff_with.is_empty() else "remake.line.buff", { "who": Remake.keys_text(turn_buff_with), "effects": L.t("card.join").join(buffs) }))
	for id in partners_statuses:
		lines.append(L.t("remake.line.partners_status", { "who": Remake.keys_text(partners), "status": Status.display_name(id), "n": partners_statuses[id] }))
	if lines_block_all > 0:
		lines.append(L.t("remake.line.lines_block_all", { "n": scaled(lines_block_all, tier) }))
	if per_lasting_draw > 0 or per_lasting_block_all > 0:
		lines.append(L.t("remake.line.per_lasting", { "draw": per_lasting_draw, "n": scaled(per_lasting_block_all, tier) }))

	if lasting_drum > 0:
		lines.append(L.t("remake.line.drum", { "n": lasting_drum, "max": REMAKE_DRUM_MAX }))
	if lasting_line_vuln > 0:
		lines.append(L.t("remake.line.line_vuln", { "n": lasting_line_vuln }))
	if lasting_team_stand:
		lines.append(L.t("remake.line.team_stand"))
	if lasting_move_power > 0:
		lines.append(L.t("remake.line.move_power", { "n": lasting_move_power }))
	if lasting_hedge > 0:
		lines.append(L.t("remake.line.hedge", { "n": crew_per(lasting_hedge, tier) }) + crew_now("槍", lasting_hedge, tier))
	return lines



func remake3_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not arrows_crew.is_empty():
		lines.append(L.t("remake.line.arrows_crew", { "who": Remake.keys_text(arrows_crew), "n": arrows_crew_plus }))
	if arrows_times > 0:
		lines.append(L.t("remake.line.arrows_times", { "max": arrows_times * scaled(damage, tier) }))
	if bundle_arrows > 0:
		lines.append(L.t("remake.line.bundle", { "n": scaled(bundle_arrows, tier) }))
	if poison_spread_cap > 0:
		lines.append(L.t("remake.line.spread", { "n": status_amount("enemy_statuses", "poison", poison_spread_cap, tier) }))
	if choke > 0:
		lines.append(L.t("remake.line.choke", { "n": scaled(choke, tier) }))
	if random_poison > 0:
		lines.append(L.t("remake.line.random_poison", { "n": status_amount("enemy_statuses", "poison", random_poison, tier), "times": random_poison_times }))
	var passed: PackedStringArray = []
	for id in pass_statuses:

		passed.append(L.t("remake.line.pass_status" if passed.is_empty() else "remake.line.pass_status_more", { "status": Status.display_name(id), "n": status_amount("enemy_statuses", id, int(pass_statuses[id]), tier) }))
	for id in pass_hit_statuses:
		passed.append(L.t("remake.line.pass_hit_status", { "status": Status.display_name(id), "n": status_amount("enemy_statuses", id, int(pass_hit_statuses[id]), tier) }))
	if not passed.is_empty():
		lines.append(L.t("remake.line.pass", { "who": Remake.keys_long_text(pass_with), "effects": L.t("card.join").join(passed) }))
	if trap_poison > 0:
		lines.append(L.t("remake.line.trap_poison", { "n": status_amount("enemy_statuses", "poison", trap_poison, tier) }))
	if corpse_burst:
		lines.append(L.t("remake.line.corpse_burst"))
	if marks_per_crew > 0:
		lines.append(L.t("remake.line.marks_crew", { "n": marks_per_crew }))
	if marks_times:
		lines.append(L.t("remake.line.marks_times"))
	if lasting_arrow_ping > 0:
		lines.append(L.t("remake.line.arrow_ping", { "n": lasting_arrow_ping }))
	if lasting_poison_keep:
		lines.append(L.t("remake.line.poison_keep"))
	if lasting_poison_weak > 0 and lasting_poison_vuln > 0:
		lines.append(L.t("remake.line.poison_weak_vuln", { "n": lasting_poison_weak, "v": lasting_poison_vuln }))
	elif lasting_poison_weak > 0:
		lines.append(L.t("remake.line.poison_weak", { "n": lasting_poison_weak }))
	if lasting_hit_mark > 0:
		lines.append(L.t("remake.line.hit_mark", { "n": lasting_hit_mark }))
	if lasting_true_sight:
		lines.append(L.t("remake.line.true_sight"))
	if lasting_bow_ping > 0:
		lines.append(L.t("remake.line.bow_ping", { "n": crew_per(lasting_bow_ping, tier), "max": REMAKE_SKY_MAX }) + crew_now("弓", lasting_bow_ping, tier))
	return lines



func remake4_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if self_next_behind:
		lines.append(L.t("remake.line.self_behind"))

	if poison_add_cap > 0 and behind_cap_plus > 0:
		lines.append(L.t("remake.line.poison_add_cap_behind", { "n": scaled(poison_add_cap, tier), "b": scaled(poison_add_cap + behind_cap_plus, tier) }))
	elif poison_add_cap > 0:
		lines.append(L.t("remake.line.poison_add_cap", { "n": scaled(poison_add_cap, tier) }))

	if behind_poison > 0:
		lines.append(L.t("pr.line.behind_poison", { "n": behind_poison }))
	if halve_poison:
		lines.append(L.t("remake.line.halve_poison"))
	if poison_card_cut > 0:
		lines.append(L.t("remake.line.poison_card_cut", { "n": poison_card_cut }))
	if poison_triple > 0:
		lines.append(L.t("remake.line.poison_triple", { "n": status_amount("enemy_statuses", "poison", poison_triple, tier) }))
	if keg_poison > 0:
		lines.append(L.t("remake.line.keg_poison", { "n": status_amount("enemy_statuses", "poison", keg_poison, tier) }))
	if lasting_always_behind:
		lines.append(L.t("remake.line.always_behind"))
	if lasting_zero_draw > 0:
		lines.append(L.t("remake.line.zero_draw", { "n": lasting_zero_draw, "max": REMAKE_DANCE_MAX }))
	if lasting_poison_plus > 0:
		lines.append(L.t("remake.line.poison_plus", { "n": lasting_poison_plus }))
	if lasting_discard_draw > 0:
		lines.append(L.t("remake.line.discard_draw", { "n": lasting_discard_draw, "max": REMAKE_SENSE_MAX }))
	if lasting_rogue_ping > 0:
		lines.append(L.t("remake.line.rogue_ping", { "n": crew_per(lasting_rogue_ping, tier), "max": REMAKE_ROGUE_MAX }) + crew_now("ならず者", lasting_rogue_ping, tier))
	return lines



func path_remake_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if burst_ticks:
		lines.append(L.t("pr.line.burst_ticks"))
	if next_poison_cut > 0:
		lines.append(L.t("pr.line.next_poison_cut", { "n": next_poison_cut }))
	if poison_execute > 0:
		lines.append(poison_execute_line())
	if poison_level_cap > 0:
		lines.append(L.t("pr.line.poison_level", { "n": status_amount("enemy_statuses", "poison", poison_level_cap, tier) }))
	if poisoned_poison > 0:
		lines.append(L.t("pr.line.poisoned_poison", { "n": status_amount("enemy_statuses", "poison", poisoned_poison, tier) }))
	if per_poisoned_draw > 0:
		lines.append(L.t("pr.line.per_poisoned_draw", { "n": per_poisoned_draw }))
	if lasting_contagion > 0:

		if lasting_contagion >= 100:
			lines.append(L.t("pr.line.contagion"))
		elif lasting_contagion == 50:
			lines.append(L.t("pr.line.contagion_half"))
		else:
			lines.append(L.t("pr.line.contagion_percent", { "n": lasting_contagion }))
	if lasting_venom_cloak > 0:
		lines.append(L.t("pr.line.venom_cloak", { "n": status_amount("enemy_statuses", "poison", lasting_venom_cloak, tier) }))
	if lasting_end_weak_poisoned > 0 and lasting_end_poison_poisoned > 0:
		lines.append(L.t("pr.line.end_weak_poison", { "w": lasting_end_weak_poisoned, "n": lasting_end_poison_poisoned }))
	elif lasting_end_weak_poisoned > 0:
		lines.append(L.t("pr.line.end_weak", { "w": lasting_end_weak_poisoned }))
	if lasting_miasma > 0:
		lines.append(L.t("pr.line.miasma", { "n": status_amount("enemy_statuses", "poison", lasting_miasma, tier), "max": PATH_MIASMA_MAX }))
	if lasting_hidden_double:
		lines.append(L.t("pr.line.hidden_double"))

	if bare_hits > hits:
		lines.append(cond_says(L.t("card.cond_said.no_guard"), L.tn("card.more.hits", bare_hits - hits)))
	if bare_damage > 0:
		lines.append(L.t("pr.line.bare_damage_each" if hits > 1 or bare_hits > 1 or cond_hits > 1 or lines_hits > 0 or cost_x or parry_strike else "pr.line.bare_damage", { "n": scaled(bare_damage, tier) }))
	if bare_bleed > 0:
		lines.append(L.t("pr.line.bare_bleed", { "n": bare_bleed }))

	if overflow_next:
		lines.append(L.t("r492.rule.overflow"))
	if parry_strike:
		lines.append(L.t("pr.line.parry_strike"))
	if parry_keep:
		lines.append(L.t("pr.line.parry_keep"))
	if kill_heal > 0:
		lines.append(L.t("pr.line.kill_heal", { "n": kill_heal }))
	if next_self_attack > 0:
		lines.append(L.t("pr.line.next_self_attack", { "n": next_self_attack }))
	if break_stun:
		lines.append(L.t("pr.line.break_stun"))
	if berserk_turns > 0:
		lines.append(L.t("pr.line.berserk", { "t": berserk_turns, "n": berserk_percent }))
	if knock_more > 0:
		lines.append(L.t("pr.line.knock_more", { "n": knock_more }))
	if cut_in_front:
		lines.append(L.t("pr.line.cut_in_front"))
	if challenge:
		lines.append(L.t("pr.line.challenge"))
	if lasting_parry_keep:
		lines.append(L.t("pr.line.parry_keep_lasting"))
	if lasting_attack_parry > 0:
		lines.append(L.t("pr.line.attack_parry", { "n": lasting_attack_parry }))
	if lasting_hit_dull > 0:
		lines.append(L.t("pr.line.hit_dull", { "n": lasting_hit_dull, "max": PATH_DULL_MAX }))
	if lasting_proxy_vow:
		lines.append(L.t("pr.line.proxy_vow"))
	if lasting_knock_hit > 0:
		lines.append(L.t("pr.line.knock_hit", { "n": lasting_knock_hit, "max": PATH_KNOCK_MAX }))
	if lasting_turn_block_self > 0:
		lines.append(L.t("pr.line.turn_block_self", { "n": lasting_turn_block_self }))
	lines.append_array(path_lines_336(tier))
	lines.append_array(path_lines_339(tier))
	lines.append_array(path_lines_343(tier))
	return lines



func path_lines_336(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []

	if forward_steps > 0 and charge_step_damage > 0:
		lines.append(L.t("pr.line.forward_with_step", { "steps": forward_steps, "n": scaled(charge_step_damage, tier) }))
	elif forward_steps > 0:
		lines.append(L.t("pr.line.forward_steps", { "n": forward_steps }))
	elif charge and charge_step_damage > 0:
		lines.append(L.t("pr.line.charge_with_step", { "n": scaled(charge_step_damage, tier) }))
	elif charge:
		lines.append(L.t("pr.line.charge"))
	elif charge_step_damage > 0:
		lines.append(L.t("pr.line.charge_step", { "n": scaled(charge_step_damage, tier) }))
	if charge_two_at > 0 and charge_all_at > 0:
		lines.append(L.t("pr.line.charge_wide", { "a": charge_two_at, "b": charge_all_at }))
	if charge_per_foe:
		lines.append(L.t("pr.line.charge_per_foe"))
	if charge_swap_at > 0:
		lines.append(L.t("pr.line.charge_swap", { "n": charge_swap_at }))
	if charge_dodge_per > 0:
		lines.append(L.t("pr.line.charge_dodge", { "n": charge_dodge_per }))
	if charge_return:
		lines.append(L.t("pr.line.charge_return"))
	if next_charge_plus > 0:
		lines.append(L.t("pr.line.next_charge_plus", { "n": next_charge_plus }))
	if back_steps > 0:
		lines.append(L.t("pr.line.back_steps", { "n": back_steps }))
	if pass_ally_block > 0:
		lines.append(L.t("pr.line.pass_ally_block", { "n": scaled(pass_ally_block, tier) }))
	if moved_extra_damage > 0:
		lines.append(L.t("pr.line.moved_extra", { "n": scaled(moved_extra_damage, tier) }))
	if per_mover_damage > 0:
		lines.append(L.t("pr.line.per_mover", { "n": scaled(per_mover_damage, tier), "max": scaled(per_mover_cap, tier) }))
	if per_moved_foe_damage > 0:
		lines.append(L.t("pr.line.per_moved_foe", { "n": scaled(per_moved_foe_damage, tier), "max": scaled(per_moved_foe_cap, tier) }))
		if moved_pierce:
			lines.append(L.t("card.line.moved_pierce"))
	if meet_tip_damage > 0:
		lines.append(L.t("pr.line.meet_tip", { "n": scaled(meet_tip_damage, tier), "w": meet_tip_weak }))
	if swap_pair:
		lines.append(L.t("pr.line.swap_pair"))
	if ready_target:
		lines.append(L.t("pr.line.ready_target"))
	if front_ally_next_attack > 0:
		lines.append(L.t("pr.line.front_ally_next", { "n": front_ally_next_attack }))
	if drawn_other_cut > 0:
		lines.append(L.t("pr.line.drawn_other_cut", { "n": drawn_other_cut }))
	if allies_card_cut_count > 0:
		lines.append(L.t("pr.line.allies_card_free" if allies_card_cut >= 99 else "pr.line.allies_card_cut", { "n": allies_card_cut_count, "c": allies_card_cut }))
	if ally_halved:
		lines.append(L.t("pr.line.ally_halved"))
	if rise_block > 0:
		lines.append(L.t("pr.line.rise_percent" if rise_percent > 0 else "pr.line.rise_block", { "n": rise_block, "p": rise_percent }))
	if low_ally_block > 0:
		lines.append(L.t("pr.line.low_ally_block", { "n": scaled(low_ally_block, tier) }))
	if lasting_runup > 0:
		lines.append(L.t("pr.line.runup", { "n": lasting_runup, "max": lasting_runup_cap }))
	if lasting_charge_double:
		lines.append(L.t("pr.line.charge_double"))
	if lasting_end_back:
		lines.append(L.t("pr.line.end_back"))
	if lasting_moved_plus > 0:
		lines.append(L.t("pr.line.moved_plus", { "n": lasting_moved_plus }))
	if lasting_pike > 0:
		lines.append(L.t("pr.line.pike_wind" if lasting_pike_wind_double else "pr.line.pike", { "n": lasting_pike }))
	if lasting_moved_ping > 0:
		lines.append(L.t("pr.line.moved_ping", { "n": lasting_moved_ping }))
	if lasting_moved_percent > 0:
		lines.append(L.t("pr.line.moved_percent", { "n": lasting_moved_percent }))
	if lasting_forest > 0:
		lines.append(L.t("pr.line.forest", { "n": lasting_forest, "max": PATH_FOREST_MAX }))
	if lasting_team_attack > 0:
		lines.append(L.t("pr.line.team_attack", { "n": lasting_team_attack }))
	if lasting_outlive:
		lines.append(L.t("pr.line.outlive"))
	if lasting_first_other > 0:
		lines.append(L.t("pr.line.first_other", { "n": lasting_first_other }))
	if lasting_half_guard > 0:
		lines.append(L.t("pr.line.half_guard", { "n": lasting_half_guard }))
	return lines



func path_lines_343(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if trap_boost_all > 0:
		lines.append(L.t("pr.line.trap_boost_all", { "n": scaled(trap_boost_all, tier) }))
	if lure_any:
		lines.append(L.t("pr.line.lure_any"))
	if swap_trap:
		lines.append(L.t("pr.line.swap_trap"))
	if trap_chain_next > 0:
		lines.append(L.t("pr.line.trap_chain_full" if trap_chain_next >= 100 else "pr.line.trap_chain_half"))
	if spring_all:
		lines.append(L.t("pr.line.spring_all"))
	if fence_up:
		lines.append(L.t("pr.line.fence_up"))
	if fence_reflect_turn > 0:
		lines.append(L.t("pr.line.fence_reflect_all" if fence_reflect_turn >= 100 else "pr.line.fence_reflect", { "n": fence_reflect_turn }))
	if turn_block_strike:
		lines.append(L.t("pr.line.turn_block_strike"))
	if barrel_armor_break:
		lines.append(L.t("pr.line.barrel_armor_break"))
	if powder:
		lines.append(L.t("pr.line.powder"))
	if break_dull_per > 0:
		lines.append(L.t("pr.line.break_dull", { "n": break_dull_per }))
	if strip_armor_keep > 0:
		lines.append(L.t("pr.line.strip_keep_half" if strip_armor_keep == 50 else "pr.line.strip_keep", { "n": strip_armor_keep }))
	if barrel_grow > 0:
		lines.append(L.t("pr.line.barrel_grow", { "n": barrel_grow }))
	if barrel_boost_all > 0:
		lines.append(L.t("pr.line.barrel_boost_all", { "n": scaled(barrel_boost_all, tier) }))
	if ignite_boost > 0:
		lines.append(L.t("pr.line.ignite", { "n": scaled(ignite_boost, tier) }))
	if barrel_random > 0:
		lines.append(L.t("pr.line.barrel_random", { "c": barrel_random, "n": scaled(barrel_random_damage, tier) }))
	if chain_new_kegs > 0:
		lines.append(L.t("pr.line.chain_new_kegs", { "n": chain_new_kegs }))
	if side_damage > 0:
		lines.append(L.t("pr.line.side_x" if cost_x else "pr.line.side", { "n": scaled(side_damage, tier) }))
	if keg_double:
		lines.append(L.t("pr.line.keg_double"))
	if self_blast > 0:
		lines.append(L.t("pr.line.self_blast", { "n": self_blast }))
	if lasting_trap_hit > 0:
		lines.append(L.t("pr.line.trap_ground", { "n": scaled(lasting_trap_hit, tier), "p": lasting_trap_poison }))
	if lasting_trap_draw > 0:
		lines.append(L.t("pr.line.trap_ground_draw", { "n": lasting_trap_draw, "max": 3 }))
	if lasting_trap_neighbor:
		lines.append(L.t("pr.line.trap_neighbor"))
	if lasting_trap_random > 0:
		lines.append(L.t("pr.line.trap_random", { "n": lasting_trap_random }))
	if lasting_trap_brittle > 0:
		lines.append(L.t("pr.line.trap_brittle", { "n": lasting_trap_brittle, "m": scaled(lasting_trap_mark, tier) }))
	if lasting_tower > 0:
		lines.append(L.t("pr.line.tower", { "n": scaled(lasting_tower, tier), "m": scaled(lasting_tower_fence, tier) }))
	if lasting_fort_cut > 0:
		lines.append(L.t("pr.line.fort_cut", { "n": lasting_fort_cut }))
	if lasting_fast_reload:
		lines.append(L.t("pr.line.fast_reload"))
	if lasting_end_fence_strike > 0:
		lines.append(L.t("pr.line.end_fence_strike", { "n": lasting_end_fence_strike }))
	if lasting_turn_keg > 0:
		lines.append(L.t("pr.line.turn_keg", { "n": scaled(lasting_turn_keg, tier) }))
	if lasting_fuse_chain:
		lines.append(L.t("pr.line.fuse_chain_plus" if lasting_fuse_plus > 0 else "pr.line.fuse_chain", { "n": lasting_fuse_plus }))
	if lasting_keg_plus > 0:
		lines.append(L.t("pr.line.keg_plus", { "n": scaled(lasting_keg_plus, tier) }))
	if lasting_keg_any_range:
		lines.append(L.t("pr.line.keg_any_range"))
	if lasting_keg_renew > 0:
		lines.append(L.t("pr.line.keg_renew", { "n": scaled(lasting_keg_renew, tier), "max": 3 }))
	return lines



func path_lines_339(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if per_aim_damage > 0:
		lines.append(L.t("pr.line.per_aim", { "n": per_aim_damage }))
	if x_eat_arrows:
		lines.append(L.t("pr.line.eat_arrows"))
	if random_no_repeat:
		lines.append(L.t("pr.line.no_repeat"))
	if sure_next:
		lines.append(L.t("pr.line.sure_next"))
	if aim_keep:
		lines.append(L.t("pr.line.aim_keep"))
	if battle_arrow_damage:
		lines.append(L.t("pr.line.battle_arrows", { "n": scaled(damage, tier) }))
		if live_arrows >= 0:
			lines.append(L.t("pr.line.battle_arrows_now", { "a": live_arrows, "n": scaled(damage, tier) * live_arrows }))
	if focus_double:
		lines.append(L.t("pr.line.focus_double"))
	if focus_after > 0:
		lines.append(L.t("pr.line.focus_after", { "n": focus_after }))
	if kill_focus > 0:
		lines.append(L.t("pr.line.kill_focus", { "n": kill_focus }))
	if bleed_damage > 0:
		lines.append(L.t("pr.line.bleed_damage", { "n": scaled(bleed_damage, tier) }))
	if behind_damage > 0:
		lines.append(L.t("pr.line.behind_damage_more" if bleed_damage > 0 else "pr.line.behind_damage", { "n": scaled(behind_damage, tier) }))
	if per_bleed_damage > 0:
		lines.append(L.t("pr.line.per_bleed", { "n": per_bleed_damage, "b": behind_per_bleed - per_bleed_damage }))
	if bleed_pierce:
		lines.append(L.t("pr.line.bleed_pierce"))
	if behind_times > 0:
		lines.append(L.t("pr.line.behind_times", { "n": behind_times / 100 }))
	if kill_hide:
		lines.append(L.t("pr.line.kill_hide"))
	if behind_more_hits > 0:
		lines.append(cond_says(L.t("card.cond_said.behind"), L.tn("card.more.hits", behind_more_hits)))
	if behind_hit_bleed > 0:
		lines.append(L.t("pr.line.behind_hit_bleed", { "n": behind_hit_bleed }))
	if pre_back_steps > 0:
		lines.append(L.t("pr.line.pre_back", { "n": pre_back_steps + (1 if step_back else 0) }))
	if return_edge_damage > 0:
		lines.append(L.t("pr.line.return_edge", { "n": scaled(return_edge_damage, tier), "b": return_edge_bleed }))
	if steal_block_cap > 0 and steal_block:
		lines.append(L.t("pr.line.steal_block_cap", { "n": steal_block_cap }))

	if loot > 0 and cost_x:
		lines.append(L.t("r493.line.loot_x", { "n": loot }))
	elif loot > 0:
		lines.append(L.t("r493.line.loot_behind" if behind_loot > 0 else "r493.line.loot", { "n": loot, "b": behind_loot - loot }))
	if sly_damage > 0:
		lines.append(L.t("r493.line.sly_damage_loot" if sly_loot > 0 else "r493.line.sly_damage", { "n": scaled(sly_damage, tier), "p": sly_loot }))
	elif sly_loot > 0:
		lines.append(L.t("r493.line.sly_loot", { "p": sly_loot }))
	if (loot > 0 or sly_loot > 0) and live_loot_full:
		lines.append(L.t("r493.line.loot_full"))
	if sly_block > 0:
		lines.append(L.t("pr.line.sly_block", { "n": scaled(sly_block, tier) }))
	if clues > 0:
		lines.append(L.t("pr.line.clues_behind" if behind_clues > 0 else "pr.line.clues", { "n": clues, "b": behind_clues - clues }))
	if kill_clues > 0:
		lines.append(L.t("pr.line.kill_clues", { "n": kill_clues }))
	if (clues > 0 or kill_clues > 0) and live_clue_full:
		lines.append(L.t("pr.line.clue_full"))
	if steal_buffs > 0:
		lines.append(L.t("pr.line.steal_buffs", { "n": steal_buffs }))
	if front_bind > 0:
		lines.append(L.t("pr.line.front_bind", { "n": front_bind }))
	if hand_reset and reset_fewer < 0:
		lines.append(L.t("pr.line.hand_swap", { "n": -reset_fewer }))
	if lasting_arrow_plus > 0:
		lines.append(L.t("pr.line.arrow_plus", { "n": lasting_arrow_plus }))
	if lasting_end_volley > 0:
		lines.append(L.t("pr.line.end_volley", { "n": lasting_end_volley, "m": lasting_end_volley_per }))
	if lasting_idle_focus > 0:
		lines.append(L.t("pr.line.idle_focus", { "n": lasting_idle_focus }))
	if lasting_focus_keep:
		lines.append(L.t("pr.line.focus_keep"))
	if lasting_kill_focus > 0:
		lines.append(L.t("pr.line.kill_focus_lasting", { "n": lasting_kill_focus }))
	if lasting_kill_hide > 0:
		lines.append(L.t("pr.line.kill_hide_lasting", { "n": lasting_kill_hide }))
	if lasting_behind_first > 0:
		lines.append(L.t("pr.line.behind_first", { "n": lasting_behind_first }))
	if lasting_hit_bleed > 0:
		lines.append(L.t("pr.line.hit_bleed", { "n": lasting_hit_bleed, "max": PATH_BLEED_MAX }))
	if lasting_sly_ping > 0:

		lines.append(L.t("r493.line.sly_ping", { "n": lasting_sly_ping, "p": lasting_sly_loot, "max": LOOT_SLY_MAX }) if lasting_sly_loot > 0 else L.t("r493.line.sly_ping_plain", { "n": lasting_sly_ping }))
	if lasting_kill_loot > 0:
		lines.append(L.t("r493.line.kill_loot", { "n": lasting_kill_loot }))
	if lasting_draw_discard > 0:
		lines.append(L.t("pr.line.draw_discard", { "n": lasting_draw_discard }))
	if lasting_bind_plus > 0:
		lines.append(L.t("r493.line.bind_plus", { "n": lasting_bind_plus }))
	lines.append_array(thief_lines_493(tier))
	return lines



func thief_lines_493(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	var more: int = max_tier_plus if tier >= 5 else 0
	if copy_move:
		lines.append(L.t("r493.line.copy_move"))
	if line_pick > 0:
		lines.append(L.t("r493.line.line_pick", { "n": line_pick + more }))
	if line_peek > 0:
		lines.append(L.t("r493.line.line_peek", { "n": line_peek + more }))
	if lasting_line_cards > 0:
		lines.append(L.t("r493.line.sleeve_draw" if lasting_line_draw > 0 else "r493.line.sleeve", { "n": lasting_line_cards, "d": lasting_line_draw }))
	if lasting_mirror:
		lines.append(L.t("r493.line.mirror"))
	if stolen_mark != "":
		lines.append(L.t("r493.line.temp"))
	return lines



func remake5_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if fence_keep_block:
		lines.append(L.t("remake.line.fence_keep_block"))
	if fence_strike_cap > 0:
		lines.append(L.t("remake.line.fence_strike", { "n": scaled(fence_strike_cap, tier) }))
	if turn_block_cap > 0:
		lines.append(L.t("remake.line.turn_block", { "n": scaled(turn_block_cap, tier) }))
	if works_card_cut > 0:
		lines.append(L.t("remake.line.works_card_cut", { "n": works_card_cut }))
	if fire_engines > 0:
		lines.append(L.t("remake.line.fire_engines", { "n": fire_engines }))
	if fence_break_pass > 0:
		lines.append(L.t("remake.line.fence_break_pass", { "who": Remake.keys_long_text(pass_with), "n": scaled(fence_break_pass, tier) }))
	if fence_break_blast:
		lines.append(L.t("remake.line.fence_break_blast"))
	if spring_all_draw > 0:
		lines.append(L.t("remake.line.spring_all", { "n": spring_all_draw }))
	if trap_trigger_double and cond == "":
		lines.append(L.t("remake.line.trap_double"))

	if focus_per_crew > 0:
		lines.append(L.t("remake.line.focus_crew", { "n": focus_per_crew }))
	if next_barrel_plus > 0:
		lines.append(L.t("remake.line.next_barrel", { "n": scaled(next_barrel_plus, tier) }))
	if chain_detonate_bonus > 0:
		lines.append(L.t("remake.line.chain_detonate", { "n": scaled(chain_detonate_bonus, tier) }))
	if allies_next_attack > 0:
		lines.append(L.t("remake.line.allies_next_attack", { "n": allies_next_attack }))
	if next_works_cut > 0:
		lines.append(L.t("remake.line.next_works_cut", { "n": next_works_cut }))
	if self_hp_percent > 0:
		lines.append(L.t("remake.line.self_hp_percent", { "n": self_hp_percent }))
	if lasting_fort_block > 0:
		lines.append(L.t("remake.line.fort_block", { "n": scaled(lasting_fort_block, tier) }))
	if lasting_engine_twice:
		lines.append(L.t("remake.line.engine_twice"))
	if lasting_trap_twice:
		lines.append(L.t("remake.line.trap_twice"))
	if lasting_net_trap > 0:
		lines.append(L.t("remake.line.net_trap", { "n": scaled(lasting_net_trap, tier) }))
	if lasting_keg_double:
		lines.append(L.t("remake.line.keg_double"))
	if lasting_death_chain > 0:
		lines.append(L.t("remake.line.death_chain", { "n": lasting_death_chain }))
	if lasting_works_draw > 0:
		lines.append(L.t("remake.line.works_draw", { "d": lasting_works_draw, "n": crew_per(lasting_works_boost, tier), "max": REMAKE_WORKS_MAX }) + crew_now("工兵", lasting_works_boost, tier))
		lines.append(L.t("remake.line.works_boost"))
	return lines



func taught_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if push_first:
		lines.append(L.t("card.taught.push_first"))
	if kick_to_trap:
		lines.append(L.t("card.taught.kick_to_trap"))
	if spark_keg > 0:
		lines.append(L.t("card.taught.spark_keg", { "n": spark_keg }))
	if shield_break and not armor_double:
		lines.append(L.t("card.taught.shield_break"))
	if per_status_damage > 0:
		lines.append(L.t("card.taught.per_status", { "n": scaled(per_status_damage, tier) }))
	if burst_cap > 0:
		lines.append(L.t("card.taught.burst_cap", { "n": burst_cap }))

	if heal_owner > 0:
		lines.append(L.t("card.taught.heal_owner", { "n": heal_owner }))
	if self_cleanse > 0:
		lines.append(L.t("card.taught.self_cleanse", { "n": self_cleanse }))
	if next_draw > 0:
		lines.append(L.tn("card.taught.next_draw", next_draw))
	if next_turn_block > 0:
		lines.append(L.t("card.taught.next_turn_block", { "n": scaled(next_turn_block, tier) }))
	if echo_next:
		lines.append(L.t("card.taught.echo"))
	if grit_again:
		lines.append(L.t("card.taught.grit_again"))
	if grit_block > 0:
		lines.append(L.t("card.taught.grit_block", { "n": scaled(grit_block, tier), "max": scaled(GRIT_BLOCK_CAP, tier) }))
	if ally_hp_cost > 0:
		lines.append(L.t("card.taught.ally_hp", { "n": ally_hp_cost }))
	if drop_block:
		lines.append(L.t("card.taught.drop_block"))
	if add_fatigue > 0:
		lines.append(L.tn("card.taught.add_fatigue", add_fatigue))
	if no_attack_turn:
		lines.append(L.t("card.taught.no_attack"))
	return lines



func path_tech_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if block_strike > 0 and armor_strike:

		lines.append(L.t("pr.line.armor_strike", { "n": block_strike_cap }))
	elif block_strike > 0 and block_strike_cap > 0:

		lines.append(L.t("remake.line.block_strike_cap", { "n": scaled(block_strike_cap, tier) }))
	elif block_strike > 0:
		lines.append(L.t("card.tech.block_strike") if block_strike == 100 else L.t("card.tech.block_strike_percent", { "n": block_strike }))
	if armor_double:
		lines.append(L.t("card.tech.armor_double"))
	if execute_percent > 0:
		lines.append(L.t("pr.line.execute_bare" if execute_bare else "card.tech.execute", { "n": ratio_text(execute_percent) }))
	if technique and finisher_percent > 0:
		lines.append(L.t("card.tech.finisher", { "x": _times_text(finisher_percent) }))
	if technique and force_flinch:
		lines.append(L.t("card.tech.force_flinch"))

	if (technique or rare) and mark_moved:
		lines.append(L.t("card.tech.mark_moved"))
	if random_hits:
		lines.append(L.t("card.tech.random_hits"))
	if per_attack_used > 0:
		lines.append(L.t("card.tech.per_attack", { "n": scaled(per_attack_used, tier) }))
	if behind_percent > 0 and behind_burn > 0:
		lines.append(L.t("card.more.behind_burn", { "n": behind_percent, "b": scaled(behind_burn, tier) }))
	elif behind_percent > 0:
		lines.append(L.t("card.tech.behind", { "n": behind_percent }))
	elif behind_burn > 0:
		lines.append(L.t("card.burn.behind", { "n": scaled(behind_burn, tier) }))
	if side_burn > 0:
		lines.append(L.t("card.burn.side", { "n": scaled(side_burn, tier) }))
	if ricochet:
		lines.append(L.t("card.tech.ricochet"))
	if bowl_percent > 0:
		lines.append(L.t("card.tech.bowl", { "n": bowl_percent }))
	if pin:
		lines.append(L.t("card.tech.pin"))
	if kill_return:
		lines.append(L.t("card.tech.kill_return"))
	if kill_loot > 0:
		lines.append(L.t("card.tech.kill_loot"))
		lines.append(L.t("card.tech.kill_loot_gold", { "n": kill_loot }))

	if steal_block and steal_block_cap <= 0:
		lines.append(L.t("card.tech.steal_block"))
	if deep_poison > 0:
		lines.append(L.t("card.tech.deep_poison", { "n": deep_poison }))
	if poison_transfer > 0:
		lines.append(L.t("card.tech.transfer") if poison_transfer == 100 else L.t("card.tech.transfer_times", { "x": _x_text(poison_transfer) }))
	if riposte_percent > 0:
		lines.append(L.t("card.tech.riposte", { "n": riposte_percent }))
	if counter_cut > 0:
		lines.append(L.t("card.tech.counter", { "n": scaled(counter_cut, tier) }))
	if sword_dance > 0:
		lines.append(L.t("card.tech.sword_dance", { "n": scaled(sword_dance, tier) }))
	if roar:
		lines.append(L.t("card.tech.roar"))
	if next_attack_double:
		lines.append(L.t("card.tech.next_double"))
	if twin_turn:
		lines.append(L.t("card.tech.twin_turn"))
	if allies_cut > 0:
		lines.append(L.t("card.tech.allies_cut", { "n": allies_cut }))
	if rise_flag:
		lines.append(L.t("card.tech.rise_flag"))
	if rotate_enemies:
		lines.append(L.t("card.tech.rotate"))
	for id in front_statuses:
		lines.append(L.t("card.tech.front_status", { "status": Status.display_name(id), "n": front_statuses[id] }))
	if throw_lock:
		lines.append(L.t("card.tech.throw_lock"))
	if fence_riposte > 0:
		lines.append(L.t("card.tech.fence_riposte", { "n": fence_riposte }))
	if stake_block > 0:
		lines.append(L.t("card.tech.stake_block", { "n": scaled(stake_block, tier) }))
	if trap_chain:
		lines.append(L.t("card.tech.trap_chain"))
	if lure_to_trap:
		lines.append(L.t("card.tech.lure_to_trap"))
	if trap_reset:
		lines.append(L.t("card.tech.trap_reset", { "n": reset_count if reset_count > 0 else 99 }))
	if timed_blast > 0:
		lines.append(L.t("card.tech.timed_blast", { "n": scaled(timed_blast, tier) }))
	if fuse_boost > 0:
		lines.append(L.t("card.tech.fuse_boost", { "n": scaled(fuse_boost, tier) }))
	if chain_blast:
		lines.append(L.t("card.tech.chain_blast"))
	return lines



func work_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if fence_hp > 0:
		lines.append(L.t("card.work.fence", { "n": scaled(fence_hp, tier) }))
	if fence_thorns > 0:
		lines.append(L.t("card.work.fence_thorns", { "n": scaled(fence_thorns, tier) }))
	if fence_rebuild > 0:
		lines.append(L.tn("card.work.fence_rebuild", fence_rebuild))
	if fence_heal > 0:
		lines.append(L.t("card.work.fence_heal", { "n": scaled(fence_heal, tier) }))
	if fence_repair:
		lines.append(L.t("card.work.fence_repair"))
	if fence_clear:
		lines.append(L.t("card.work.fence_clear"))
	if fence_restore:
		lines.append(L.t("card.work.fence_restore"))
	if place_boost > 0:
		lines.append(L.t("card.work.place_boost", { "n": place_boost }))
	if armor_all > 0:
		lines.append(L.t("card.work.armor_all", { "n": scaled(armor_all, tier) }))
	if places_trap():
		var parts: PackedStringArray = []
		if trap_damage > 0:
			parts.append(L.t("card.line.damage", { "n": scaled(trap_damage, tier) }))
		for id in trap_statuses:
			parts.append(L.t("card.cond.status_give", { "status": Status.display_name(id), "n": st("trap_statuses", id, tier) }))
		if trap_flinch:
			parts.append(L.t("card.cond.flinch_short"))
		if trap_push:
			parts.append(L.t("card.work.trap_push"))

		if trap_armor_break:
			parts.append(L.t("remake.work.trap_armor_break"))
		if trap_front_blast > 0:
			parts.append(L.t("remake.work.trap_front_blast", { "n": scaled(trap_front_blast, tier) }))
		var effects:= L.t("card.join").join(parts)
		if trap_count >= 99:
			lines.append(L.t("remake.work.trap_all", { "effects": effects }))
		else:
			lines.append(L.tn("card.work.trap_count", trap_count, { "effects": effects }) if trap_count > 0 else L.t("card.work.trap", { "effects": effects }))
	if trap_trigger:
		lines.append(L.t("card.work.trap_trigger"))
	for id in trapped_statuses:
		lines.append(L.t("card.work.trapped_status", { "status": Status.display_name(id), "n": st("trapped_statuses", id, tier) }))
	for id in per_trap_statuses:
		lines.append(L.t("card.work.per_trap_status", { "status": Status.display_name(id), "n": st("per_trap_statuses", id, tier) }))
	if barrel_damage > 0:
		var barrel_args:= { "damage": scaled(barrel_damage, tier), "side": scaled(barrel_side, tier), "n": barrel_count }

		var same:= "_same" if barrel_args["damage"] == barrel_args["side"] else ""
		lines.append(L.t("card.work.barrel_count" + same, barrel_args) if barrel_count > 0 else L.t("card.work.barrel" + same, barrel_args))
	if detonate >= 99:
		lines.append(L.t("card.work.detonate_all"))
	elif detonate > 0:
		lines.append(L.tn("card.work.detonate", detonate))
	if blast_all > 0:
		lines.append(L.t("card.work.blast_all", { "n": scaled(blast_all, tier) }))
	if barrel_boost > 0:
		lines.append(L.t("card.work.barrel_boost", { "n": scaled(barrel_boost, tier) }))
	if front_ally_damage > 0:
		lines.append(L.t("card.work.front_ally_damage", { "n": front_ally_damage }))
	return lines




func x_lines(tier: int = 0, face: bool = false) -> PackedStringArray:
	var lines: PackedStringArray = []
	var n:= scaled(damage, tier)
	match x_kind:
		"hits":
			if not face:
				lines.append(L.t("card.x.hits", { "n": n }))
			if x_bonus_at > 0:
				lines.append(L.t("card.x.bonus_hit", { "at": x_bonus_at }))
			else:
				lines.append(L.t("card.x.same_foe"))

		"hits1":

			if not face:
				lines.append(L.t("remake.x.hits1", { "n": n }))
			else:
				lines.append(L.t("card.x.same_foe"))
				lines.append(L.t("remake.x.hits1_face"))
		"storm":
			if not face:
				lines.append(L.t("card.x.storm", { "n": n }))

			lines.append(L.t("remake.x.storm_vuln"))
		"scatter":
			if not face:
				lines.append(L.t("card.x.scatter", { "n": n }))
			else:
				lines.append(L.t("card.x.random"))
		"stab":
			if not face:
				lines.append(L.t("card.x.stab", { "n": n }))
			lines.append(L.t("card.x.stab_behind"))
		"times":
			if damage > 0 and not face:
				lines.append(L.t("card.x.times_all" if target_all else "card.x.times_one", { "n": n }))
			if block_all > 0 and not face:
				lines.append(L.t("card.x.block_all", { "n": scaled(block_all, tier) }))
			for id in enemy_statuses:
				lines.append(L.t("card.x.status", { "status": Status.display_name(id), "n": status_amount("enemy_statuses", id, enemy_statuses[id], tier) }))
			if fence_hp > 0:
				lines.append(L.t("card.x.fence", { "n": scaled(fence_hp, tier) }))
			if x_bonus_at > 0:
				lines.append(L.t("pr.x.bonus_breaks" if x_breaks else "card.x.bonus_shield", { "at": x_bonus_at }))

			if x_all_at > 0:
				lines.append(L.t("remake.x.all_at", { "at": x_all_at }))
			if x_push:
				lines.append(L.t("card.x.push"))
			if x_kill_gold > 0:
				lines.append(L.t("card.x.kill_gold", { "n": x_kill_gold }))

			if rotate_back:
				lines.append(L.t("remake.line.rotate_back"))
			if x_kill_gold <= 0 and kill_gold > 0:
				lines.append(L.t("card.rule.kill_gold", { "n": kill_gold }))

			if side_damage > 0:
				lines.append(L.t("pr.line.side_x", { "n": scaled(side_damage, tier) }))
			if x_self_hurt:
				lines.append(L.t("card.x.self_hurt") if x_self_hurt_per <= 1 else L.t("pr.x.self_hurt_per", { "n": x_self_hurt_per }))
		"next_all":
			lines.append(L.t("card.x.next_all", { "n": scaled(x_amount, tier) }))
		"next_self":
			lines.append(L.t("card.x.next_self", { "n": scaled(x_amount, tier) }))

		"focus":
			lines.append(L.t("pr.x.focus", { "n": scaled(x_amount, tier) }))
		"traps":
			var parts: PackedStringArray = []
			if trap_damage > 0:
				parts.append(L.t("card.line.damage", { "n": scaled(trap_damage, tier) }))
			for id in trap_statuses:
				parts.append(_status_bit(id, st("trap_statuses", id, tier)))
			if trap_flinch:
				parts.append(L.t("card.cond.flinch_short"))
			lines.append(L.t("card.x.traps", { "effects": L.t("card.join").join(parts) }))

	if bare_damage > 0:
		lines.append(L.t("pr.line.bare_damage_each", { "n": scaled(bare_damage, tier) }))
	for id in self_statuses:
		lines.append(L.t("pr.x.self_status", { "status": Status.display_name(id), "n": st("self_statuses", id, tier) }))

	lines.append_array(path_lines_339(tier))

	if extra_text != "":
		lines.append(shown_extra_for(tier))
	if exhaust:
		lines.append(L.t("card.line.exhaust"))
	return lines



static func x_now_line(copy: CardData, tier: int) -> String:
	var said:= copy.get_description(copy.scaled(copy.damage, tier), func(base: int) -> int: return copy.scaled(base, tier), tier).replace("\n", L.t("card.join"))
	if copy.x_kind == "next_all" or copy.x_kind == "next_self":
		said = L.t("card.x.%s_now" % copy.x_kind, { "n": copy.scaled(copy.x_amount, tier) * copy.x_value })
	elif copy.x_kind == "focus":
		said = L.t("pr.x.focus_now", { "n": copy.scaled(copy.x_amount, tier) * copy.x_value })
	elif copy.x_kind == "storm":
		said += L.t("card.join") + L.t("remake.x.storm_vuln")
	if copy.x_value <= 0 and copy.x_kind != "storm" and copy.x_kind != "hits1":
		said = L.t("card.x.nothing")
	return L.t("card.x.now", { "x": copy.x_value, "text": said })



func siege_lines(tier: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	if siege_place == "any":
		lines.append(L.t("card.siege.place_any", { "stage": siege_stage }))
	elif siege_place != "":
		lines.append(L.t("card.siege.place", { "engine": L.t("siege.%s.name" % siege_place), "stage": siege_stage }) if siege_stage > 1 else L.t("card.siege.place_one", { "engine": L.t("siege.%s.name" % siege_place) }))

		lines.append(L.t("card.siege.place_raise"))
	if siege_tighten > 0:
		lines.append(L.tn("card.siege.tighten", siege_tighten))
	if siege_reload:
		lines.append(L.t("card.siege.reload"))
	if siege_volley:
		lines.append(L.t("card.siege.volley"))
	if retain_tier > 0:
		lines.append(L.t("card.siege.held") if tier >= retain_tier else L.t("card.siege.held_from", { "tier": retain_tier }))
	return lines



func cost_text() -> String:
	return "X" if cost_x else str(cost)



func siege_card() -> bool:
	return siege_place != "" or siege_reload or siege_tighten > 0 or siege_volley



# ブロックを受けた味方・自分の悪い状態を消す（guard_cure・self_cure）の行
func _cure_lines() -> Array:
	var out:= []
	if not guard_cure.is_empty():
		out.append(L.t("card.line.guard_cure", { "statuses": _status_names(guard_cure) }))
	if not self_cure.is_empty():
		out.append(L.t("card.line.self_cure", { "statuses": _status_names(self_cure) }))
	return out


func _status_names(ids: Array) -> String:
	if "all" in ids:
		return L.t("card.word.bad_statuses")
	return L.t("card.word.and").join(ids.map(func(id): return Status.display_name(id)))


func _cure_names() -> String:

	if cure_all:
		return L.t("pr.word.cure_all")
	return L.t("card.word.and").join(cure.map(func(id): return Status.display_name(id)))





func get_description(shown_damage: int, shown_block: Callable = Callable(), tier: int = 0) -> String:
	var before: int = now_damage
	now_damage = shown_damage
	var text:= _description_base(shown_damage, shown_block, tier)
	now_damage = before
	var extra:= fitting_lines()
	if not extra.is_empty():
		text = text + ("\n" if text != "" else "") + "\n".join(extra)
	return shorten(text) if Admin.new_ui() and L.lang == L.SOURCE else text


# カードの説明を短く（12/17 決まり）：鎧砕き・付与・どの敵でも/遠隔を先頭・同じ相手をまとめる・系統の人数
static var _give_re: RegEx = null

static func shorten(text: String) -> String:
	if text == "":
		return text
	if _give_re == null:
		_give_re = RegEx.new()
		_give_re.compile("([^\\s、・/（）]+?)を(\\d+)付与")
	var lines: PackedStringArray = text.split("\n")
	var out: PackedStringArray = []
	var front: PackedStringArray = []
	var powder: String = L.t("pr.line.powder")
	var stack_note: String = "（ほかの倍と重なると、増える分を足し合わせる）"
	for line in lines:
		var one: String = line.replace(stack_note, "")
		one = _give_re.sub(one, "$1$2", true)
		one = one.replace("の系統の人数×", "の数×").replace("の系統の味方", "の味方").replace("の系統の人数", "の数")
		if one == powder:
			var at: int = -1
			for k in out.size():
				if out[k].ends_with("ダメージ") and at < 0:
					at = k
			if at < 0:
				at = out.size() - 1
			if at >= 0:
				out[at] = out[at] + "、【鎧砕き】"
			else:
				out.append("【鎧砕き】")
			continue
		if one == "どの敵でも" or one.begins_with("遠隔 ●"):
			front.append(one)
			continue
		out.append(one)
	# 同じ相手が続く行をまとめる
	var merged: PackedStringArray = []
	for line in out:
		var joined:= false
		for prefix in ["先頭より後ろの敵全員に", "敵全員に"]:
			if line.begins_with(prefix) and not merged.is_empty() and merged[merged.size() - 1].begins_with(prefix):
				var last: String = merged[merged.size() - 1]
				if not last.begins_with(prefix + "："):
					last = prefix + "：" + last.trim_prefix(prefix)
				merged[merged.size() - 1] = last + "・" + line.trim_prefix(prefix)
				joined = true
				break
		if not joined:
			merged.append(line)
	if not front.is_empty():
		merged.insert(0, "・".join(front))
	return "\n".join(merged)


# 仕込みの効果のうち、札の文や数字にまだ出ていないもの（札の面と説明に、そのまま書き足す）
func fitting_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	for id in [fitting, fitting2]:
		if id == "" or not Fittings.FITTINGS.has(id) or id in Fittings.SHOWN_ON_CARD:
			continue
		# 鉛の錘は、札の文に「怯ませる」が出ているときは書かない
		if id == "lead_weight" and extra_text == "" and not technique:
			continue
		lines.append(Fittings.text_on(self, id))
	return lines


func _description_base(shown_damage: int, shown_block: Callable = Callable(), tier: int = 0) -> String:
	var lines: PackedStringArray = head_rules()

	if cost_x:
		if needs_target():
			lines.append(Reach.label_of(self))
		lines.append_array(x_lines(tier))
		return "\n".join(lines)
	if unplayable:
		lines.append(L.t("card.line.unplayable"))

	var scope:= ""
	if target_all:
		scope = "_all"
	elif front_count > 0:
		scope = "_front"
	elif behind_front:

		scope = "_behind"
	if needs_target():
		lines.append(Reach.label_of(self))

	if damage > 0 and necro_trick not in NECRO_NO_DAMAGE_LINE:
		var damage_args:= { "n": shown_damage, "hits": hits, "count": front_count }
		lines.append(L.t("card.line.damage%s%s" % [scope, "_hits" if hits > 1 else ""], damage_args))
	if ignore_block:
		lines.append(L.t("card.line.ignore_block"))

	if guard_proof:
		lines.append(L.t("card.line.guard_proof"))
	if ignore_sturdy:
		lines.append(L.t("card.line.ignore_sturdy"))
	if windup_percent > 0:
		lines.append(L.t("card.line.windup", { "x": _x_text(windup_percent) }))
	if fresh_percent > 0:
		lines.append(L.t("card.line.fresh", { "x": _x_text(fresh_percent) }))
	if swap_ally:
		lines.append(L.t("card.line.swap_ally"))
	if not cure.is_empty():
		lines.append(L.t("card.line.cure", { "statuses": _cure_names() }))
	for id in enemy_statuses:

		lines.append(L.t("card.line.apply" + scope, { "status": Status.display_name(id), "n": st("enemy_statuses", id, tier), "count": front_count }))
	if block > 0:
		lines.append(block_line(_shown(block, shown_block)))
	if block_self > 0:
		lines.append(L.t("card.line.self_block_n", { "n": _shown(block_self, shown_block) }))
	if block_front > 0:
		lines.append(L.t("card.line.front_block_n", { "n": _shown(block_front, shown_block) }))
	if block_all > 0:
		lines.append(L.t("card.line.all_block_n", { "n": _shown(block_all - fit_block_all, shown_block) + fit_block_all }))
	for id in receiver_statuses:
		lines.append(L.t("card.line.receiver_gain", { "status": Status.display_name(id), "n": st("receiver_statuses", id, tier) }))
	if energy_gain > 0:
		lines.append(L.t("card.line.energy", { "n": energy_gain }))
	if total_draw() > 0:
		lines.append(L.tn("card.line.draw", total_draw()))

	for id in self_statuses:
		lines.append(L.t("card.line.self_gain", { "status": Status.display_name(id), "n": st("self_statuses", id, tier) }))
	for id in allies_statuses:
		lines.append(L.t("card.line.wounded_allies_gain" if wounded_only else "card.line.allies_gain", { "status": Status.display_name(id), "n": st("allies_statuses", id, tier) }))
	for id in all_enemy_statuses:
		lines.append(L.t("card.line.all_enemy_status", { "status": Status.display_name(id), "n": st("all_enemy_statuses", id, tier) }))
	lines.append_array(rule_lines(tier))
	if extra_text != "":
		lines.append(shown_extra_for(tier))
	if target_rear:
		lines.append(L.t("card.line.target_rear"))
	if any_target:
		lines.append(L.t("card.line.any_target"))
	if strip_block:
		lines.append(L.t("card.line.strip_block"))
	if lost_hp_per > 0:
		lines.append(L.t("card.line.lost_hp", { "per": lost_hp_per, "n": lost_hp_damage }))
	if hp_cost > 0:
		lines.append(L.t("card.line.hp_cost", { "n": hp_cost }))

	if call_out:
		lines.append(L.t("card.line.call_out"))

	if push_back and bowl_percent <= 0:
		lines.append(L.t("card.line.push_back"))
	if pull_front:
		lines.append(L.t("card.line.pull_front"))
	if self_front:
		lines.append(L.t("card.line.self_front"))
	if self_back:
		lines.append(L.t("card.line.self_back"))
	if step_either:
		lines.append(L.t("card.line.step_either"))

	if step_back and pre_back_steps <= 0:
		lines.append(L.t("card.line.step_back"))
	if taunt:
		lines.append(L.t("card.line.taunt"))
	if lure:
		lines.append(L.t("card.line.lure"))
	lines.append_array(_cure_lines())
	if exhaust:
		lines.append(L.t("card.line.exhaust"))
	return "\n".join(lines)







func head_rules() -> PackedStringArray:
	var lines: PackedStringArray = []
	if innate:
		lines.append(L.t("card.rule.innate"))
	if fleeting:
		lines.append(L.t("card.rule.fleeting"))

	if x_plus > 0:
		lines.append(L.t("card.rule.x_plus", { "n": x_plus }))
	if x_plus_once > 0:
		lines.append(L.t("card.rule.x_plus_once", { "n": x_plus_once }))
	if fit_twice:
		lines.append(L.t("card.rule.fit_twice"))

	if lasting:
		lines.append(L.t("remake.rule.lasting"))
	return lines


# コストX のカードは文の作り方が別で、仕込みの効果が文にも数字にも出ないことがある。その分だけ、仕込みの文を足す
const X_NUMBER_FITTINGS:= ["rough_grit", "leather_patch", "iron_core", "eagle_feather", "keepsake_cord", "tactician_piece", "spider_silk", "strange_potion", "tallow_oil"]
func _x_hidden_fittings(tier: int) -> PackedStringArray:
	var lines: PackedStringArray = []
	if fitting == "" or source_path == "" or not ResourceLoader.exists(source_path):
		return lines
	var base:= load(source_path) as CardData
	for id in Fittings.ids_on(self):
		if id not in Fittings.SHOWN_ON_CARD or id in X_NUMBER_FITTINGS:
			continue
		var one:= Fittings.applied(base, id)
		if one.x_lines(tier, true) == base.x_lines(tier, true) and one.head_rules() == base.head_rules() and one.reach == base.reach:
			lines.append(Fittings.text_on(self, id))
	return lines


func detail_lines(tier: int = 0, shown_block: Callable = Callable(), with_statuses: bool = true) -> PackedStringArray:
	var lines:= _detail_lines_base(tier, shown_block, with_statuses)
	lines.append_array(fitting_lines())
	return lines


func _detail_lines_base(tier: int = 0, shown_block: Callable = Callable(), with_statuses: bool = true) -> PackedStringArray:
	var lines: PackedStringArray = head_rules()

	if cost_x:
		if with_statuses and needs_target():
			lines.append(Reach.label_of(self))
		var x_rows:= x_lines(tier, not with_statuses)
		if not with_statuses and exhaust:
			x_rows.remove_at(x_rows.find(L.t("card.line.exhaust")))
		lines.append_array(x_rows)
		if not with_statuses:
			lines.append_array(_x_hidden_fittings(tier))
		return lines
	if unplayable:
		lines.append(L.t("card.line.unplayable"))
	if with_statuses and needs_target():
		lines.append(Reach.label_of(self))
	if lure:
		lines.append(L.t("card.line.lure"))
	if not with_statuses:
		pass
	elif target_all:
		lines.append(L.t("card.line.scope_all"))
	elif front_count > 0:
		lines.append(L.t("card.line.scope_front", { "count": front_count }))
	elif behind_front:

		lines.append(L.t("card.line.scope_behind"))
	if armor_break and with_statuses:
		lines.append(L.t("card.line.armor_break"))
	if piercing and with_statuses and not guard_proof:
		lines.append(L.t("card.line.pierce"))
	if pierce_first and not piercing:
		lines.append(L.t("card.line.pierce_first"))
	if moved_pierce and not piercing and with_statuses and per_moved_foe_damage <= 0 and not hit_moved:
		lines.append(L.t("card.line.moved_pierce"))
	if twin_half:
		lines.append(L.t("card.line.twin_half"))
	if guard_proof and with_statuses:
		lines.append(L.t("card.line.guard_proof"))
	if ignore_block and with_statuses:
		lines.append(L.t("card.line.ignore_block"))
	if ignore_sturdy and with_statuses:
		lines.append(L.t("card.line.ignore_sturdy"))
	if windup_percent > 0 and with_statuses:
		lines.append(L.t("card.line.windup", { "x": _x_text(windup_percent) }))
	if fresh_percent > 0 and with_statuses:
		lines.append(L.t("card.line.fresh", { "x": _x_text(fresh_percent) }))
	if swap_ally and with_statuses:
		lines.append(L.t("card.line.swap_ally"))
	if not cure.is_empty() and with_statuses:
		lines.append(L.t("card.line.cure", { "statuses": _cure_names() }))
	for id in (enemy_statuses if with_statuses else {}):
		lines.append(L.t("card.line.apply", { "status": Status.display_name(id), "n": st("enemy_statuses", id, tier) }))

	var first:= true
	for entry in [[block, "block"], [block_self, "self_block"], [block_front, "front_block"], [block_all, "all_block"]]:
		if entry[0] <= 0:
			continue
		if not first:
			var amount: int = shown_block.call(entry[0]) if shown_block.is_valid() else scaled(entry[0], tier)
			lines.append(block_line(amount) if entry[1] == "block" else L.t("card.line.%s_n" % entry[1], { "n": amount }))
		elif entry[1] != "block":
			lines.append(L.t("card.line.%s" % entry[1]))
		elif neighbor_only:

			lines.append(L.t("card.line.neighbor_block"))
		first = false
	for id in (receiver_statuses if with_statuses else {}):
		lines.append(L.t("card.line.receiver_gain", { "status": Status.display_name(id), "n": st("receiver_statuses", id, tier) }))
	if energy_gain > 0 and with_statuses:
		lines.append(L.t("card.line.energy", { "n": energy_gain }))
	if total_draw() > 0:
		lines.append(L.tn("card.line.draw", total_draw()))
	for id in (self_statuses if with_statuses else {}):
		lines.append(L.t("card.line.self_gain", { "status": Status.display_name(id), "n": st("self_statuses", id, tier) }))
	for id in (allies_statuses if with_statuses else {}):
		lines.append(L.t("card.line.wounded_allies_gain" if wounded_only else "card.line.allies_gain", { "status": Status.display_name(id), "n": st("allies_statuses", id, tier) }))
	for id in (all_enemy_statuses if with_statuses else {}):
		lines.append(L.t("card.line.all_enemy_status", { "status": Status.display_name(id), "n": st("all_enemy_statuses", id, tier) }))
	lines.append_array(rule_lines(tier))
	if extra_text != "":
		lines.append(shown_extra_for(tier))
	if target_rear and with_statuses:
		lines.append(L.t("card.line.target_rear"))
	if any_target and with_statuses:
		lines.append(L.t("card.line.any_target"))
	if strip_block and with_statuses:
		lines.append(L.t("card.line.strip_block"))
	if lost_hp_per > 0:
		lines.append(L.t("card.line.lost_hp", { "per": lost_hp_per, "n": lost_hp_damage }))
	if hp_cost > 0 and with_statuses:
		lines.append(L.t("card.line.hp_cost", { "n": hp_cost }))
	if call_out and with_statuses:
		lines.append(L.t("card.line.call_out"))
	if push_back and with_statuses and bowl_percent <= 0:
		lines.append(L.t("card.line.push_back"))
	if pull_front and with_statuses:
		lines.append(L.t("card.line.pull_front"))
	if self_front and with_statuses:
		lines.append(L.t("card.line.self_front"))
	if self_back and with_statuses:
		lines.append(L.t("card.line.self_back"))
	if step_either and with_statuses:
		lines.append(L.t("card.line.step_either"))
	if step_back and with_statuses and pre_back_steps <= 0:
		lines.append(L.t("card.line.step_back"))
	if taunt and with_statuses:
		lines.append(L.t("card.line.taunt"))
	if with_statuses:
		lines.append_array(_cure_lines())
	if exhaust and with_statuses:
		lines.append(L.t("card.line.exhaust"))

	var only_line:= L.t("remake.line.cond_only")
	if cond_only_damage and lines.has(only_line):
		lines.remove_at(lines.find(only_line))
		lines.append(only_line)
	return lines



func poison_execute_line(short: bool = false) -> String:
	var key:= "pr.line.poison_execute" if poison_execute >= 100 else ("pr.line.poison_execute_half" if poison_execute == 50 else "pr.line.poison_execute_part")
	return L.t(key + ("_short" if short else ""), { "n": poison_execute })




func face_shorts(tier: int = 0) -> Dictionary:
	var shorts:= {}
	var add:= func(full: String, short: String) -> void:
		if short != "" and short != full:
			shorts[full] = short
	# 仕込みの文の短い形（札の面に入りきらないとき）
	for id in [fitting, fitting2]:
		if id != "" and L.has("fitting.%s.short" % id):
			add.call(Fittings.text_on(self, id), L.t("fitting.%s.short" % id))
	if powder:
		add.call(L.t("pr.line.powder"), L.t("pr.line.powder_short"))

	if bone_cost:
		add.call(L.t("dead452.rule.bone_cost"), L.t("dead470.rule.bone_cost_short"))

	if poison_execute > 0:
		add.call(poison_execute_line(), poison_execute_line(true))

	if siege_place != "" and siege_place != "any":
		add.call(L.t("card.siege.place_raise"), L.t("card.siege.place_raise_short"))
	if ignite_boost > 0:
		add.call(L.t("pr.line.ignite", { "n": scaled(ignite_boost, tier) }), L.t("pr.line.ignite_short", { "n": scaled(ignite_boost, tier) }))
	if side_damage > 0 and not cost_x:
		add.call(L.t("pr.line.side", { "n": scaled(side_damage, tier) }), L.t("pr.line.side_short", { "n": scaled(side_damage, tier) }))
	if moved_pierce:
		add.call(L.t("card.line.moved_pierce"), L.t("card.line.moved_pierce_short"))
	if moved_vuln_damage > 0:
		add.call(L.t("pr.line.moved_vuln", { "n": scaled(moved_vuln_damage, tier) }), L.t("pr.line.moved_vuln_short", { "n": scaled(moved_vuln_damage, tier) }))
	if self_blast > 0:
		add.call(L.t("pr.line.self_blast", { "n": self_blast }), L.t("pr.line.self_blast_short", { "n": self_blast }))

	match nb_trick:
		"the_game":
			add.call(shown_extra_for(tier), L.t("r502.face.the_game"))
		"thunder_back":
			add.call(shown_extra_for(tier), L.t("r502.face.thunder", { "x": THUNDER_TIMES_TEXT[clampi(tier, 1, 5)] }))
		"talk_out":
			add.call(shown_extra_for(tier), L.t("r502.face.talk_out"))
	if x_eat_arrows:
		add.call(L.t("pr.line.eat_arrows"), L.t("pr.line.eat_arrows_short"))

	if charge_dodge_per > 0:
		add.call(L.t("pr.line.charge_dodge", { "n": charge_dodge_per }), L.t("pr.line.charge_dodge_short", { "n": charge_dodge_per }))
	if charge_per_foe:
		add.call(L.t("pr.line.charge_per_foe"), L.t("pr.line.charge_per_foe_short"))
		if charge_step_damage > 0:
			add.call(L.t("pr.line.charge_with_step", { "n": scaled(charge_step_damage, tier) }), L.t("pr.line.charge_with_step_short", { "n": scaled(charge_step_damage, tier) }))
		if mark_moved:
			add.call(L.t("card.tech.mark_moved"), L.t("card.tech.mark_moved_short"))
	if charge_swap_at > 0:
		add.call(L.t("pr.line.charge_swap", { "n": charge_swap_at }), L.t("pr.line.charge_swap_short", { "n": charge_swap_at }))
	if turn_block_strike:
		add.call(L.t("pr.line.turn_block_strike"), L.t("pr.line.turn_block_strike_short"))
	if charge_two_at > 0 and charge_all_at > 0:
		var wide:= { "a": charge_two_at, "b": charge_all_at }
		add.call(L.t("pr.line.charge_wide", wide), L.t("pr.line.charge_wide_short", wide))
	if focus_after > 0:
		add.call(L.t("pr.line.focus_after", { "n": focus_after }), L.t("pr.line.focus_after_short", { "n": focus_after }))

	if not pass_target and (pass_shield_break or pass_hits > 0 or pass_damage > 0 or pass_behind):
		var keep:= L.t("remake.line.pass_keep")
		for line in remake2_lines(tier):
			if line.ends_with(keep):
				add.call(line, line.trim_suffix(keep))

			if (push_one or pull_one) and pass_shield_break and pass_hits <= 0 and pass_damage <= 0 and not pass_behind and line.contains(L.t("remake.cond.shield_break")):
				add.call(line, L.t("r492.face.pass_shield", { "who": Remake.keys_text(pass_with) }))
	if lasting_works_draw > 0:
		var args:= { "d": lasting_works_draw, "n": crew_per(lasting_works_boost, tier), "max": REMAKE_WORKS_MAX }
		var now:= crew_now("工兵", lasting_works_boost, tier)
		add.call(L.t("remake.line.works_draw", args) + now, L.t("remake.line.works_draw_short", args) + now)
		add.call(L.t("remake.line.works_boost"), L.t("remake.line.works_boost_short"))

	var buffs:= turn_buff_effects(tier)
	if not buffs.is_empty() and not turn_buff_with.is_empty():
		var effects:= L.t("card.join").join(buffs)
		add.call(L.t("remake.line.buff", { "who": Remake.keys_text(turn_buff_with), "effects": effects }), L.t("remake.line.buff_short", { "who": Remake.keys_text(turn_buff_with), "effects": effects }))
	return shorts



func turn_buff_effects(tier: int = 0) -> PackedStringArray:
	var buffs: PackedStringArray = []
	if turn_buff_damage > 0:
		buffs.append(L.t("remake.line.buff_moved" if turn_buff_moved else ("remake.line.buff_target" if turn_buff_target else "card.cond.plus"), { "n": scaled(turn_buff_damage, tier) }))
	for id in turn_buff_statuses:
		buffs.append(L.t("remake.line.buff_status", { "status": Status.display_name(id), "n": turn_buff_statuses[id] }))
	return buffs



func _kw(icon: String, mark: String, what: String, args: Dictionary = {}) -> Array:
	return [icon, mark, L.t("card.kw.%s.name" % what, args), L.t("card.kw.%s.text" % what, args)]



func keyword_parts() -> Array:
	var parts:= []
	if needs_target() and reach >= Reach.RANGED:
		parts.append(_kw("card_ranged", "", "ranged"))
	elif needs_target() and reach > 1:
		parts.append(["card_reach2", str(reach), Reach.label(reach), L.t("card.kw.reach.text", { "n": reach })])
	if target_all:
		parts.append(_kw("card_all", "", "all"))
	elif front_count > 0:
		parts.append(_kw("card_front", str(front_count), "front", { "n": front_count }))
	if target_rear:
		parts.append(_kw("card_rear", "", "rear"))
	if any_target:
		parts.append(_kw("card_any", "", "any"))
	if guard_proof:
		parts.append(_kw("card_pierce", "", "guard_proof"))
	elif piercing:
		parts.append(_kw("card_pierce", "", "pierce"))
	if armor_break:
		parts.append(_kw("intent_armor_break", "", "armor_break"))
	if ignore_block:
		parts.append(_kw("card_ignore_block", "", "ignore_block"))
	if ignore_sturdy:
		parts.append(_kw("card_ignore_sturdy", "", "ignore_sturdy"))
	if windup_percent > 0:
		parts.append(_kw("card_windup", "", "windup", { "x": _x_text(windup_percent) }))
	if fresh_percent > 0:
		parts.append(_kw("card_fresh", "", "fresh", { "x": str(fresh_percent / 100.0) }))
	if swap_ally:
		parts.append(_kw("card_move", "", "swap"))
	if not cure.is_empty():
		parts.append(_kw("card_cure", "", "cure", { "statuses": _cure_names() }))
	if not guard_cure.is_empty():
		parts.append(_kw("card_cure", "", "guard_cure", { "statuses": _status_names(guard_cure) }))
	if not self_cure.is_empty():
		parts.append(_kw("card_cure", "", "self_cure", { "statuses": _status_names(self_cure) }))
	if strip_block:
		parts.append(_kw("card_strip", "", "strip"))
	if push_back:
		parts.append(_kw("card_push", "", "push"))
	if pull_front:
		parts.append(_kw("card_pull", "", "pull"))
	if self_front:
		parts.append(_kw("card_move", L.t("card.kw.self_front.mark"), "self_front"))
	if self_back:
		parts.append(_kw("card_move", L.t("card.kw.self_back.mark"), "self_back"))
	if call_out:
		parts.append(_kw("taunt", "", "call_out"))
	if step_either:
		parts.append(_kw("card_move", L.t("card.kw.step_either.mark"), "step_either"))

	if step_back and pre_back_steps <= 0:
		parts.append(_kw("card_move", L.t("card.kw.step_back.mark"), "step_back"))
	if energy_gain > 0:
		parts.append(_kw("energy", "+%d" % energy_gain, "energy", { "n": energy_gain }))
	if hp_cost > 0:
		parts.append(_kw("hp", "-%d" % hp_cost, "hp", { "n": hp_cost }))
	if taunt:
		parts.append(_kw("taunt", "", "taunt"))
	if exhaust:
		parts.append(_kw("card_exhaust", "", "exhaust"))
	return parts




func status_parts(tier: int = 0) -> Array:
	var parts:= []

	if cost_x:
		return parts
	for entry in [["enemy_statuses", ""], ["hit_statuses", ""], ["guard_statuses", "card.who.ally"], ["receiver_statuses", "card.who.ally"], ["self_statuses", "card.who.self"],
			["allies_statuses", "card.who.wounded_allies" if wounded_only else "card.who.all"], ["all_enemy_statuses", "card.who.all_enemies"]]:
		for id in get(entry[0]):
			parts.append([L.t(entry[1]), id, st(entry[0], id, tier)])
	return parts



static var bonus_draw_enabled:= true



func total_draw() -> int:
	return draw + (tier_draw if bonus_draw_enabled else 0)







const STACKING_STATUSES:= ["strength", "poison", "thorns", "aim", "vital_mark", "concentration"]
const LASTING_STATUSES:= ["weak", "vulnerable", "frail"]
const ENEMY_FIELDS:= ["enemy_statuses", "all_enemy_statuses", "hit_statuses", "cond_statuses", "break_statuses"]
const FITTING_FIELDS:= ["hit_statuses", "guard_statuses"]



func status_amount(field: String, id: String, amount: int, tier: int) -> int:

	if not scaling_enabled or tier <= 1 or copied_move:
		return amount
	var from_fitting: bool = field in FITTING_FIELDS
	if technique and not from_fitting:
		return amount
	if id in STACKING_STATUSES:
		return (amount * BASE_SCALE.get(tier, 100) + 50) / 100
	if id in LASTING_STATUSES and field in ENEMY_FIELDS and not from_fitting:
		return amount + (1 if tier >= 5 else 0)
	return amount



func st(field: String, id: String, tier: int) -> int:

	var flat: int = int(fit_flat.get("%s:%s" % [field, id], 0))
	var amount:= status_amount(field, id, int(get(field)[id]) - flat, tier) + flat

	return amount * x_times if x_times >= 0 and field != "self_statuses" else amount


func _shown(base: int, shown_block: Callable) -> int:
	return shown_block.call(base) if shown_block.is_valid() else base



func get_keyword_tooltip() -> String:
	var parts: PackedStringArray = []
	if technique:
		parts.append(L.t("card.tip.technique"))

	if cost_x:
		parts.append("%s\n%s" % [Glossary.shown_word("コスト X"), Glossary.text_of("コスト X")])

		if x_kind == "next_all":
			parts.append(Status.tooltip("rally_next"))
		elif x_kind == "next_self":
			parts.append(Status.tooltip("breath_next"))
		elif x_kind == "focus":
			parts.append(Status.tooltip("concentration"))

	if siege_card():
		parts.append("%s\n%s" % [Glossary.shown_word("攻城兵器"), Glossary.text_of("攻城兵器")])
	if siege_reload or siege_volley:
		parts.append("%s\n%s" % [Glossary.shown_word("弾切れ"), Glossary.text_of("弾切れ")])
	if retain_tier > 0:
		parts.append("%s\n%s" % [Glossary.shown_word("保留"), Glossary.text_of("保留")])

	if unplayable and (burden or dread or bond):
		parts.append(L.t("card.tip.burden" if burden else ("card.tip.dread" if dread else "card.tip.bond"), { "name": shown_name(), "n": Run.BOND_PRICE }))
	elif unplayable and scar and card_name == "悪夢":
		parts.append(L.t("card.tip.nightmare", { "name": shown_name() }))
	elif unplayable and scar:
		parts.append(L.t("card.tip.scar", { "name": shown_name() }))
	elif unplayable:
		parts.append(L.t("card.tip.fatigue_card", { "name": shown_name() }))
	if total_draw() > 0 and fitting == "":
		parts.append(L.tn("card.tip.draw", total_draw()))
	if needs_target() and reach >= Reach.RANGED:
		parts.append(L.t("card.tip.ranged"))
	elif needs_target() and reach > 1:
		parts.append(L.t("card.tip.reach", { "n": reach }))
	elif needs_target():
		parts.append(L.t("card.tip.reach1"))
	if front_count > 0:
		parts.append(L.t("card.tip.front", { "n": front_count }))

	if guard_proof:
		parts.append(L.t("card.tip.guard_proof"))
	elif piercing:
		parts.append(L.t("card.tip.pierce"))
	if aim_double:
		parts.append(L.t("card.tip.aim_double"))
	if leader_rear_percent > 0:
		parts.append(L.t("card.tip.leader_rear", { "x": str(leader_rear_percent / 100.0) }))
	if hunt_merit > 0:
		parts.append(L.t("card.tip.hunt_merit", { "n": hunt_merit }))
	if armor_break:
		parts.append(L.t("card.tip.armor_break"))
	if ignore_block:
		parts.append(L.t("card.tip.ignore_block"))
	if shield_break or pain_break_at > 0:
		parts.append(L.t("card.tip.shield_break"))

	if overflow_next:
		parts.append("%s\n%s" % [Glossary.shown_word("余ったダメージ"), Glossary.text_of("余ったダメージ")])
	if powder:
		parts.append(L.t("card.tip.powder"))

	if grit_again or grit_block > 0:
		parts.append("%s\n%s" % [L.t("card.tip.grit"), Glossary.text_of("古参の意地")])
	if add_fatigue > 0:
		parts.append("%s\n%s" % [L.t("card.tip.fatigue"), Glossary.text_of("疲労")])
	if block_front > 0:
		parts.append(L.t("card.tip.block_front"))
	if block_all > 0 or not allies_statuses.is_empty():
		parts.append(L.t("card.tip.all"))
	if needs_ally_target():
		parts.append(L.t("card.tip.block_ally"))
	if taunt:
		parts.append(L.t("card.tip.taunt"))
	var seen:= []
	for id in enemy_statuses.keys() + self_statuses.keys() + allies_statuses.keys() + receiver_statuses.keys() + all_enemy_statuses.keys():
		if id not in seen:
			seen.append(id)
			parts.append(Status.tooltip(id))
	if hp_cost > 0:
		parts.append(L.t("card.tip.hp_cost"))
	if lost_hp_per > 0:
		parts.append(L.t("card.tip.lost_hp"))
	if push_back or pull_front:
		parts.append(L.t("card.tip.move_enemy"))
	if self_front or self_back:
		parts.append(L.t("card.tip.self_move"))
	if step_either or step_back:
		parts.append(L.t("card.tip.self_step"))

	if places_work() or fence_heal > 0 or fence_repair or fence_clear or fence_restore or place_boost > 0:
		parts.append("%s\n%s" % [L.t("card.tip.work"), Glossary.text_of("設置物")])
	if fence_hp > 0 or fence_heal > 0 or fence_repair or fence_clear or fence_restore or cond == "fence":
		parts.append("%s\n%s" % [L.t("card.tip.fence"), Glossary.text_of("柵")])
	if places_trap() or trap_trigger or not trapped_statuses.is_empty() or not per_trap_statuses.is_empty():
		parts.append("%s\n%s" % [L.t("card.tip.trap"), Glossary.text_of("罠")])
	if barrel_damage > 0 or detonate > 0 or barrel_boost > 0:
		parts.append("%s\n%s" % [L.t("card.tip.barrel"), Glossary.text_of("火薬樽")])
	if target_rear:
		parts.append(L.t("card.tip.rear"))
	if any_target:
		parts.append(L.t("card.tip.any"))
	if energy_gain > 0:
		parts.append(L.t("card.tip.energy", { "n": energy_gain }))
	if breath_song:
		parts.append(L.t("card.tip.breath_song"))
	if bone_cost or bone_wall:
		parts.append(L.t("dead452.tip.bones"))
	if exhaust:
		parts.append(L.t("card.tip.exhaust"))

	if deep_poison > 0:
		parts.append("%s\n%s" % [Glossary.shown_word("減らない毒"), Glossary.text_of("減らない毒")])
	if berserk_turns > 0:
		parts.append(Status.tooltip("berserk"))
	if lasting_runup > 0:
		parts.append(Status.tooltip("runup"))
	if pin or break_stun or ready_target:
		parts.append(L.t("card.tip.daze_enemy"))
	if ready_target:
		parts.append("%s\n%s" % [Glossary.shown_word("溜め"), Glossary.text_of("溜め")])

	if loot > 0 or sly_loot > 0 or lasting_sly_loot > 0 or lasting_kill_loot > 0 or cond_loot > 0:
		parts.append("%s\n%s" % [Glossary.shown_word("盗品"), Glossary.text_of("盗品")])
	if copy_move or line_pick > 0 or line_peek > 0 or lasting_line_cards > 0 or lasting_mirror or stolen_mark != "":
		parts.append("%s\n%s" % [Glossary.shown_word("写し"), Glossary.text_of("写し")])
	if steal_buffs > 0:
		parts.append(L.t("card.tip.good_status"))
	if keepsake_from != "":
		parts.append(L.t("card.tip.keepsake", { "name": MercTypes.shown_name(keepsake_from) }))
	if fitting != "":
		parts.append(L.t("card.tip.fitting", { "name": Fittings.fitting_name(fitting), "text": Fittings.text_on(self, fitting) }))
	if fitting2 != "" and Fittings.FITTINGS.has(fitting2):
		parts.append(L.t("card.tip.fitting", { "name": Fittings.fitting_name(fitting2), "text": Fittings.text_on(self, fitting2) }))

		var together:= Fittings.total_lines(self)
		if not together.is_empty():
			parts.append(L.t("card.tip.fitting_total", { "first": Fittings.fitting_name(fitting), "second": Fittings.fitting_name(fitting2), "text": L.t("card.join").join(together) }))

	if cond != "":
		parts.append("%s\n%s" % [L.t("card.tip.cond"), Glossary.text_of("条件")])
		if cond_instead:
			parts.append(L.t("card.tip.instead"))
		for word in cond_terms():
			if word in Glossary.COND_TERMS:
				parts.append("%s\n%s" % [Glossary.shown_word(word), Glossary.text_of(word)])

		if cond_explain() != "":
			parts.append("%s\n%s" % [cond_name(), cond_explain()])

	parts.append_array(Remake.tooltip_parts(self))

	if flavor_line() != "":
		parts.append(flavor_line())
	return "\n\n".join(parts)



func flavor_line() -> String:
	if breath_song:
		return L.t("card.flavor.breath_song")
	var own_id: String = (source_path if source_path != "" else resource_path).get_file().get_basename()
	if own_id != "" and L.has("card.%s.flavor" % own_id):
		return L.t("card.%s.flavor" % own_id)
	return ""
