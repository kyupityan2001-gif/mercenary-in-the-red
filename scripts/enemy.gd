class_name Enemy
extends Combatant




var type_id:= ""
var faction:= ""

var pattern: Array
var turn_index:= 0

var tier: int

var reach: int


var target_position:= 0

var is_leader:= false
var image: Texture2D

var image_size: Vector2

var traits:= {}

var will_rise:= false
var risen:= false

var once_fallen:= false

var windup_delay:= 0

var fled:= false

var surrendered:= false
var flag_hp:= 0

var stolen:= 0

var stolen_cargo: Array = []

var drop:= ""

var lured_by: Merc

var revenant:= {}

const REVENANT_REACH:= MercTypes.LINE_REACH

const REVENANT_TINT:= Color(0.5, 0.72, 0.52)



var mirrored:= false



var crowns: Array = []

var crowned_only:= false

var frenzy:= 0
var endured:= false

var base_armor:= 0

var called_once:= false

var attack_turns: Array = []


var arrived_turn:= -1

var bared:= false


var look:= 0
var tint:= Color.WHITE
var size_scale:= 1.0
var looked:= false

var lure_mark:= 0

# 戦役の群れ（帝国兵）：1つの枠に大勢いる。[始めの人数, 1人ぶんのHP]。人数は残りのHPから数える
var horde_size:= 0
var horde_each:= 0
# 何人で1発の攻撃になるか（1 なら、残っている人数だけ飛んでくる）
var horde_per_hit:= 1


func horde_left() -> int:
	return ceili(hp / float(horde_each)) if horde_size > 0 and hp > 0 else 0

const LOOK_TINTS:= [Color.WHITE, Color(1.0, 0.9, 0.82), Color(0.84, 0.9, 1.0), Color(0.82, 0.82, 0.8), Color(1.0, 0.96, 0.88), Color(0.9, 0.84, 0.78)]
const LOOK_SCALES:= [1.0, 0.95, 1.04, 0.97, 1.02, 1.0]
const LOOK_COUNT:= 6
const LOOKS_DIR:= "res://images/looks/"



static func assign_looks(list: Array) -> void:
	var used:= {}
	for one in list:
		if one.looked or one.is_leader:
			used[one.type_id] = used.get(one.type_id, []) + [one.look]
	for one in list:
		if one.looked or one.is_leader or one.mirrored or not one.revenant.is_empty() or one.faction in ["serpent", "mirror"] or one.type_id.begins_with("dr_"):
			continue
		one.looked = true
		var taken: Array = used.get(one.type_id, [])
		var free: Array = range(LOOK_COUNT).filter(func(n): return n not in taken)
		one.look = free.pick_random() if not free.is_empty() else randi() % LOOK_COUNT
		used[one.type_id] = taken + [one.look]
		one._apply_look()



func _apply_look() -> void:
	tint = Color.WHITE
	size_scale = 1.0
	var path:= "%s%s_%d.png" % [LOOKS_DIR, type_id, look]
	if look > 0 and ResourceLoader.exists(path):
		image = load(path)
		return
	tint = LOOK_TINTS[look % LOOK_TINTS.size()]
	if faction == "beast":
		size_scale = LOOK_SCALES[look % LOOK_SCALES.size()]



static var armor_enabled:= true


func _init(type: Dictionary, p_type_id: String = "") -> void:

	super(L.t(type["name"]) if L.has(type["name"]) else type["name"], type["max_hp"])
	type_id = p_type_id
	faction = type.get("faction", "")

	pattern = EnemyTypes.guarded_pattern(p_type_id, type["pattern"])
	tier = type["tier"]
	reach = type.get("reach", 1)
	image = load(type["image"])
	image_size = type["size"]

	traits = EnemyTypes.traits_of(p_type_id) if EnemyTypes.TYPES.has(p_type_id) else type.get("traits", {})

	if int(traits.get("thorns", 0)) > 0:
		statuses["thorns"] = int(traits["thorns"])
	if int(traits.get("shell", 0)) > 0:
		statuses["shell"] = int(traits["shell"])
	if traits.get("scatter", false):
		statuses["scatter"] = 1

	if armor_enabled:
		armor = type.get("armor", 0)

		if EnemyTypes.reshapes(p_type_id):
			var shape: Dictionary = EnemyTypes.shaped(p_type_id)
			max_hp = shape["max_hp"]
			hp = max_hp
			armor = shape["armor"]

		base_armor = armor
		if type.has("horde"):
			horde_size = int(type["horde"][0])
			horde_each = int(type["horde"][1])
			horde_per_hit = int(type.get("horde_per_hit", 1))
			max_hp = horde_size * horde_each
			hp = max_hp
	else:

		max_hp += EnemyTypes.hp_cut(p_type_id)
		hp = max_hp




func become_revenant(grave: Dictionary) -> void:
	revenant = grave
	display_name = L.t("enemy.revenant_name", { "name": grave["name"] })
	var type: Dictionary = MercTypes.TYPES.get(grave.get("type_id", ""), {})
	if not type.is_empty():
		image = load(MercTypes.image_path(grave["type_id"], grave.get("look", 0)))
		image_size = type["size"]
	reach = REVENANT_REACH.get(grave.get("line", ""), reach)
	traits = traits.duplicate()
	traits.erase("rise")



func add_status(id: String, amount: int) -> void:
	if hostage and amount > 0 and id not in HOSTAGE_STATUSES:
		return

	if id == "bind" and amount > 0 and bind_proof.is_valid() and bind_proof.call(self):
		return

	# 毒に強い：受ける毒を減らす（切り捨て。0 なら付かない）
	if id == "poison" and amount > 0 and int(traits.get("poison_resist", 0)) > 0:
		amount = amount * (100 - mini(int(traits["poison_resist"]), 100)) / 100
		if amount <= 0:
			return
	if amount > 0 and traits.get("veteran", false) and id in VETERAN_HALF:
		amount /= 2
		if amount <= 0:
			return
	var before:= get_status(id)
	super.add_status(id, amount)

	if status_watch.is_valid() and get_status(id) > before:
		status_watch.call(self, id, get_status(id) - before)



const VETERAN_HALF:= ["weak", "vulnerable", "knock", "bind"]


# この毒を受けたら、実際に何点付くか（毒に強い敵は減る）
func poison_taken(amount: int) -> int:
	if amount <= 0:
		return 0
	return amount * (100 - mini(int(traits.get("poison_resist", 0)), 100)) / 100


func has_crown(id: String) -> bool:
	return id in crowns



func immovable() -> bool:
	return has_crown("giant") or EnemyTypes.TYPES.get(type_id, {}).get("immovable", false)



func fixed_part() -> bool:
	return EnemyTypes.TYPES.get(type_id, {}).get("immovable", false)




var bonus_sturdy:= 0

var flinched:= false

var appraised:= false

var silenced:= false

var enraged:= false

var asleep:= false

var sleep_more:= 0

var called_by: Merc = null

var pinned:= false

var stun_rest:= false

var rammed:= false

var poison_floor:= 0

var omen:= false

var purge_now:= -1

var spit_count:= 0

var master_gear:= ""

var master_tech:= {}
var master_done:= false

var master_live:= false

var melee_reflect:= 0

var viper_lock:= false

static var status_watch:= Callable()

static var bind_proof:= Callable()


var traps: Array = []
var barrel: Dictionary = {}



var trick:= ""
var trick_light:= false
var trick_count:= 0
var trick_off:= false
var trick_keeper_name:= ""
var trick_role:= ""
var trick_leader_name:= ""
var mimic_action: Dictionary = {}



var capped:= false
var cap_noticed:= false
var counter:= ""
var counter_light:= false
var counter_mark: Merc
var horde_pending:= 0
var counter_used_turn:= -1


var hostage:= false


const HOSTAGE_STATUSES:= ["poison", "vulnerable"]
var no_surrender:= false
var quest_id:= -1
var witness:= false


func is_dead() -> bool:
	return hp <= 0 or silenced



func sturdy() -> int:
	return traits.get("sturdy", 0) + bonus_sturdy



# 前の番に力をためていて、次の行動で放つところか（見た目だけに使う）
func just_wound() -> bool:
	return pattern.size() > 1 and turn_index > 0 and bool(pattern[(turn_index - 1) % pattern.size()].get("windup", false))



func winding() -> bool:

	return not flinched and not is_dead() and current_action().get("windup", false) and not master_live



const FLINCH_PERCENT_BY_TIER:= [30, 20, 25, 30, 35, 40]

const FLINCH_PERCENT_LEADER:= 20
const FLINCH_PERCENT_MIN:= 20
const FLINCH_PERCENT_MAX:= 40



func flinch_percent() -> int:

	var boss_like: bool = is_leader or capped or faction == "serpent"
	var percent: int = FLINCH_PERCENT_LEADER if boss_like else FLINCH_PERCENT_BY_TIER[clampi(tier, 0, FLINCH_PERCENT_BY_TIER.size() - 1)]
	if not boss_like:
		percent += int(EnemyTypes.TYPES.get(type_id, {}).get("flinch_shift", 0))
	return clampi(percent, FLINCH_PERCENT_MIN, FLINCH_PERCENT_MAX)





func flinch_at() -> int:
	return maxi((max_hp * flinch_percent() + 99) / 100, 1)



func wound_action() -> Dictionary:
	return pattern[(turn_index + 1) % pattern.size()]




func make_elite(p_crowns: Array) -> void:
	crowns = p_crowns.duplicate()
	max_hp = Crowns.elite_hp(max_hp, crowns)
	hp = max_hp
	display_name = L.t("crown.elite_name", { "crowns": Crowns.prefix(crowns), "name": display_name })
	image_size *= 1.12
	_apply_crown_effects()



func is_elite() -> bool:
	return not crowns.is_empty() and not crowned_only



func give_crowns(p_crowns: Array) -> void:
	crowns = p_crowns.duplicate()
	crowned_only = true
	display_name = L.t("crown.elite_name", { "crowns": Crowns.prefix(crowns), "name": display_name })
	_apply_crown_effects()



func _apply_crown_effects() -> void:
	if has_crown("armored") and armor_enabled:
		armor += Crowns.armor_bonus(max_hp)
		base_armor = armor
	if has_crown("thorny"):
		add_status("thorns", Crowns.by_tier(tier))

	if has_crown("shield_split"):
		pattern = EnemyTypes.with_shield_split_all(pattern)

	if has_crown("stunning"):
		pattern = EnemyTypes.daze_strongest(pattern)

	if has_crown("thick"):
		bonus_sturdy += Crowns.THICK_BY_TIER[clampi(tier - 1, 0, Crowns.THICK_BY_TIER.size() - 1)]





const POWER_BY_TIER:= { 1: [1.4, 1.7], 2: [1.4, 1.7], 3: [1.5, 1.7], 4: [1.6, 1.3], 5: [1.6, 1.35] }

const BOSS_POWER:= [2.2, 1.55]


const BOSS_HIT_EXTRA:= 1.3


const BOSS_FIGHT_DAMP:= [0.9, 0.9]

const MINION_POWER:= [1.5, 1.5]



const MINION_MAP_POWER:= { "van": [1.4, 1.15], "mid": [1.9, 1.2], "final": [2.2, 1.2], "gate": [2.2, 1.2] }

const DANGER_POWER:= [1.35, 1.35]


const STEP_POWER_ACT:= 2
# 3枚目の地図（act 2）の敵の強さ [HP, 攻撃]：地図の始め → 終わりへ上がる。4枚目からは終わりの値のまま
const STEP_POWER_FIRST:= [1.4, 1.3]

const STEP_POWER_LAST:= [1.85, 1.5]
# 2枚目の地図（act 1）の敵の強さ [HP, 攻撃]：始め → 終わり（ほどほどに上げる）
const STEP_POWER_ACT1_FIRST:= [1.05, 1.05]
const STEP_POWER_ACT1_LAST:= [1.25, 1.15]
const STEP_POWER_STEPS:= 15

const HIT_KEYS:= ["damage", "damage_all"]

const GUARD_KEYS:= ["block", "allies_block", "neighbor_block"]

const ARMOR_KEYS:= ["allies_armor", "ally_armor"]

const HIT_DAMP:= 0.8

const GUARD_DAMP:= 0.75

static var power_enabled:= true



static func power_for(tier: int, boss: bool, danger: bool = false) -> Array:
	var power: Array = BOSS_POWER.duplicate() if boss else (POWER_BY_TIER[tier].duplicate() if POWER_BY_TIER.has(tier) else MINION_POWER.duplicate())
	if danger:
		power = [power[0] * DANGER_POWER[0], power[1] * DANGER_POWER[1]]

	power[1] *= HIT_DAMP
	return power



static func boss_hit_extra(contract: Dictionary) -> float:
	return 1.0 if contract.get("boss", "") == "van" else BOSS_HIT_EXTRA




static func minion_map_power(contract: Dictionary) -> Array:
	var kind:= String(contract.get("boss", ""))
	if kind == "" or contract.has("endless"):
		return [1.0, 1.0]
	if kind.begins_with("gate"):
		kind = "gate"
	return MINION_MAP_POWER.get(kind, [1.0, 1.0]).duplicate()



static func boss_fight_damp(contract: Dictionary) -> Array:
	if String(contract.get("boss", "")) == "" or contract.has("endless"):
		return [1.0, 1.0]
	return BOSS_FIGHT_DAMP.duplicate()



# クイックモードの強さの上がり方（[HP の倍率, 攻撃の倍率] の、1段目とボス）。2枚目は、ふつうの 2枚目と 3枚目のあいだ
const QUICK_STEP_POWER:= { 0: [[0.72, 0.76], [0.8, 0.8]], 2: [[0.72, 0.72], [0.93, 0.8]] }


# クイックモードのボス本体（[HP の倍率, 攻撃の倍率]）。その地図のドクロ3の精鋭（1枚目 HP＋装甲 113・攻撃 12、2枚目 288・19 ほど）と
# 同じか、少し強いくらいにそろえる。足りない所だけ上げる（決戦のボスの HP と、大族長の攻撃は、もう上回っている）
const QUICK_BOSS_POWER:= {
	"bb_scout_chief": [1.1, 1.15], "gs_wolf_master": [1.4, 1.45], "ud_bell_ringer": [1.05, 1.45], "dr_priest": [1.15, 1.45],
	"bb_captain": [1.0, 1.2], "ud_king": [1.0, 1.15], "dr_body": [1.0, 1.6],
}


static func quick_boss_power(enemy: Enemy) -> Array:
	return QUICK_BOSS_POWER.get(enemy.type_id, [1.0, 1.0]) if Run.quick and enemy.is_leader else [1.0, 1.0]


# 遠征の敵を、通常もクイックも、どの地図でも HP・装甲・攻撃とも10%弱く（作者の決定 1/1。果てなき連戦・闘技場は別）
const FOE_POWER:= 0.9
# この日のデイリーは、もう遊んだ人がいるので、前の強さのまま
const OLD_POWER_DAY:= "2027-01-01"


static func foe_power() -> float:
	return 1.0 if Daily.on() and String(Run.daily.get("day", "")) == OLD_POWER_DAY else FOE_POWER


static func step_power(act: int, step: int) -> Array:
	if Run.quick and QUICK_STEP_POWER.has(act):
		var ends: Array = QUICK_STEP_POWER[act]
		var at: float = clampf((step - 1) / 6.0, 0.0, 1.0)
		return [lerpf(ends[0][0], ends[1][0], at) * foe_power(), lerpf(ends[0][1], ends[1][1], at) * foe_power()]
	if act == STEP_POWER_ACT - 1:
		var t1: float = clampf((step - 1) / float(STEP_POWER_STEPS - 1), 0.0, 1.0)
		return [lerpf(STEP_POWER_ACT1_FIRST[0], STEP_POWER_ACT1_LAST[0], t1) * foe_power(), lerpf(STEP_POWER_ACT1_FIRST[1], STEP_POWER_ACT1_LAST[1], t1) * foe_power()]
	if act < STEP_POWER_ACT:
		return [foe_power(), foe_power()]
	var t: float = 1.0 if act > STEP_POWER_ACT else clampf((step - 1) / float(STEP_POWER_STEPS - 1), 0.0, 1.0)
	return [lerpf(STEP_POWER_FIRST[0], STEP_POWER_LAST[0], t) * foe_power(), lerpf(STEP_POWER_FIRST[1], STEP_POWER_LAST[1], t) * foe_power()]



static func step_power_here() -> Array:

	if Run.endless_wave > 0:
		return Endless.power(Run.endless_wave)
	return step_power(Run.act, int(Run.map_pos[0]) + 1)



static func power_scaled(value: int, scale: float) -> int:
	return maxi(roundi(value * scale), 1) if value > 0 else value




func apply_power(hp_scale: float, hit_scale: float) -> void:
	max_hp = maxi(ceili(max_hp * hp_scale - 0.001), 1)
	hp = max_hp
	var full_armor:= armor == base_armor
	armor = power_scaled(armor, hp_scale)
	base_armor = armor if full_armor else power_scaled(base_armor, hp_scale)
	if traits.get("sturdy", 0) > 0:
		traits = traits.duplicate()
		traits["sturdy"] = power_scaled(traits["sturdy"], hit_scale)
	bonus_sturdy = power_scaled(bonus_sturdy, hit_scale)

	if int(traits.get("shell", 0)) > 0 and get_status("shell") > 0:
		statuses["shell"] = power_scaled(int(traits["shell"]), hit_scale)
	if int(traits.get("riposte", 0)) > 0:
		traits = traits.duplicate()
		traits["riposte"] = power_scaled(int(traits["riposte"]), hit_scale)
	var scaled_pattern:= []
	for action: Dictionary in pattern:
		var copy:= action.duplicate(true)
		for key in HIT_KEYS:
			if copy.has(key):
				copy[key] = power_scaled(int(copy[key]), hit_scale)

		for key in ARMOR_KEYS:
			if copy.has(key):
				copy[key] = power_scaled(int(copy[key]), hp_scale)
		for key in GUARD_KEYS:
			if copy.has(key):
				copy[key] = power_scaled(int(copy[key]), hp_scale * GUARD_DAMP)
		scaled_pattern.append(copy)
	pattern = scaled_pattern




# 難しさで、装甲と守りの行動（ブロック・仲間の装甲を戻す）だけを増やす。HP と攻撃は別に掛かる。
func apply_guard_percent(percent: int) -> void:
	if percent == 100:
		return
	var scale:= percent / 100.0
	var full_armor:= armor == base_armor
	armor = power_scaled(armor, scale)
	base_armor = armor if full_armor else power_scaled(base_armor, scale)
	var scaled_pattern:= []
	for action: Dictionary in pattern:
		var copy:= action.duplicate(true)
		for key in ARMOR_KEYS + GUARD_KEYS:
			if copy.has(key):
				copy[key] = power_scaled(int(copy[key]), scale)
		scaled_pattern.append(copy)
	pattern = scaled_pattern



func ensure_boss_reach() -> void:

	pattern = EnemyTypes.with_shield_split(pattern)
	var attacks:= pattern.filter(func(action): return action.has("damage"))
	var has_back:= pattern.any(func(action): return action.get("target_back", false))
	var has_all:= pattern.any(func(action): return action.has("damage_all"))
	if (has_back or attacks.is_empty()) and has_all:
		return
	pattern = pattern.map(func(action): return action.duplicate(true))
	if not has_back and not attacks.is_empty():
		for action: Dictionary in pattern:
			if action.has("damage"):
				action["target_back"] = true
				break
	if not has_all:
		var strongest:= 4
		for action: Dictionary in pattern:
			strongest = maxi(strongest, int(action.get("damage", 0)) * int(action.get("hits", 1)))
		pattern.append({ "damage_all": maxi(roundi(strongest * 0.45), 1), "label": "enemy.label.all_at_once" })



func current_action() -> Dictionary:
	var action: Dictionary = pattern[turn_index % pattern.size()]
	if horde_size > 0 and action.has("damage"):
		action = action.duplicate()
		action["hits"] = maxi(ceili(horde_left() / float(horde_per_hit)), 1)
	return action
