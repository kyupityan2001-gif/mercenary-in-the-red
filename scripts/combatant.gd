class_name Combatant
extends RefCounted


var display_name: String
var max_hp: int

var hp: int:
	set(value):
		if value > hp and hp > 0 and _heal_locked():
			return
		hp = value

var block:= 0:
	set(value):
		block = 0 if value > 0 and _block_locked() else value

var armor:= 0

var armor_lock:= false


var bonus_damage:= 0
var last_blocked:= 0
# 殻：数字より弱い一撃は 25% しか通らない（"bounced"）。数字以上の一撃で割れる（"broke"）
var last_shell:= ""
const SHELL_THROUGH:= 25
var last_absorbed:= 0

var prevented:= 0
var hurt:= 0

var hp_hits:= 0
var struck_full:= false

var weapon:= ""

var statuses:= {}

var poison_from:= ""

static var status_source:= ""


static var hit_watch:= Callable()

var outer_layers: Array = []
var last_fenced:= 0

var fence_times:= 1.0


var hp_floor:= 0
var floor_held:= 0


var hold_one:= false
var held_one:= false


var turn_cap:= -1

var hit_at_one:= false

var fell_from:= 0
var cap_held:= 0

var hit_cap:= 0

var shoulder:= 0


func _init(p_name: String, p_max_hp: int) -> void:
	display_name = p_name
	max_hp = p_max_hp
	hp = p_max_hp



func _heal_locked() -> bool:
	return false


func _block_locked() -> bool:
	return false


func get_status(id: String) -> int:
	return statuses.get(id, 0)



func weapon_stat(key: String) -> int:
	return Equipment.stat(weapon, key)


func add_status(id: String, amount: int) -> void:
	if id == "poison" and amount > 0 and status_source != "":
		poison_from = status_source
	if amount > 0 and EpithetDeeds.on:
		EpithetDeeds.on_status(self, id, amount)
	var value:= get_status(id) + amount
	if value > 0:
		statuses[id] = value
	else:
		statuses.erase(id)









func take_damage(amount: int, ignore_block: bool = false, usable_block: int = -1, armor_multiplier: float = 1.0, block_multiplier: float = 1.0) -> int:
	last_shell = ""
	# 古参の意地で踏みとどまった直後（闘技場）：何も受けない
	if get_status("grit_guard") > 0:
		return 0
	var shell:= get_status("shell")
	if shell > 0 and amount > 0:
		if amount < shell:
			last_shell = "bounced"
			amount = roundi(amount * SHELL_THROUGH / 100.0)
		else:
			statuses.erase("shell")
			last_shell = "broke"


	var block_before:= block
	var armor_before:= armor
	var fence_mult:= maxf(block_multiplier, armor_multiplier)
	if fence_mult > 1.0:
		fence_mult = maxf(fence_mult, 2.0)

	fence_mult = maxf(fence_mult, fence_times)
	last_fenced = 0
	for layer in outer_layers:
		if amount - last_fenced <= 0:
			break
		var come:= amount - last_fenced

		if int(layer.get("block", 0)) > 0:
			var guard: Array = soak(int(layer["block"]), come, fence_mult)
			layer["block"] = int(layer["block"]) - guard[1]
			layer["hit"] = true
			last_fenced += guard[0]
			come -= guard[0]
			if come <= 0:
				continue

		var hard: int = mini(layer.get("sturdy", 0), come)
		var held: Array = soak(layer["hp"], come - hard, fence_mult)
		layer["hp"] -= held[1]
		layer["hit"] = true
		last_fenced += held[0] + hard
	amount -= last_fenced
	var blocked:= 0
	if not ignore_block:
		var held: Array = soak(block if usable_block < 0 else mini(usable_block, block), amount, block_multiplier)
		blocked = held[0]
		block -= held[1]

	var soaked: Array = soak(armor, amount - blocked, armor_multiplier)
	var absorbed: int = soaked[0]
	if not armor_lock:
		armor -= soaked[1]
	last_blocked = blocked
	last_absorbed = absorbed
	prevented += blocked + absorbed
	var dealt:= amount - blocked - absorbed

	if shoulder > 0:
		dealt = maxi(dealt - shoulder, 0)
	if hit_cap > 0 and dealt > hit_cap:
		dealt = hit_cap
	var lost:= lose_hp(dealt)
	if hit_watch.is_valid():
		hit_watch.call(self, block_before, armor_before, lost)
	return lost






static func soak(layer: int, amount: int, multiplier: float = 1.0) -> Array:
	multiplier = maxf(multiplier, 1.0)
	var stopped:= clampi(floori(layer / multiplier + 0.0001), 0, maxi(amount, 0))
	var used:= mini(ceili(stopped * multiplier - 0.0001), layer)
	if multiplier > 1.0 and stopped < amount:
		used = maxi(layer, 0)
	return [stopped, used]



func lose_hp(amount: int) -> int:
	if get_status("grit_guard") > 0:
		return 0

	if hp_floor > 0 and amount > 0 and hp - amount < hp_floor:
		var allowed:= maxi(hp - hp_floor, 0)
		floor_held += amount - allowed
		amount = allowed

	var auto_hold:= false
	if not hold_one and hp > 0 and amount >= hp and Surrender.spare_check.is_valid() and Surrender.spare_check.call(self):
		hold_one = true
		auto_hold = true
	if hold_one and hp > 0 and amount >= hp:
		held_one = true
		amount = hp - 1
	if auto_hold:
		hold_one = false

	if turn_cap >= 0 and amount > 0 and hp > 0:
		var room:= mini(turn_cap, hp)
		if amount > room and room < hp:
			cap_held += amount - room
			amount = room
		turn_cap = maxi(turn_cap - mini(amount, hp), 0)
	if amount > 0 and hp > 0:
		hit_at_one = hp == 1
		if amount >= hp:
			fell_from = hp
		if hp_hits == 0:
			struck_full = hp >= max_hp
		hp_hits += 1
	hurt += mini(amount, hp)
	hp = maxi(hp - amount, 0)
	return amount


func is_dead() -> bool:
	return hp <= 0



func tick_down_statuses() -> void:
	for id in statuses.keys():
		if Status.INFO[id]["decays"]:
			add_status(id, -1)
