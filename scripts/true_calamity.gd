class_name TrueCalamity
extends RefCounted








const ACT:= 3
const Battle:= preload("res://scripts/battle.gd")
const NAME:= "true.name"

const GATE_NAMES:= { "kingdom": "true.gate.kingdom", "mirror": "true.gate.mirror", "serpent": "true.gate.serpent" }
const GATE_GOLD:= { "kingdom": 200, "mirror": 150, "serpent": 0 }
const GATE_MERIT:= { "kingdom": 6, "mirror": 6, "serpent": 0 }


const GATE_FAME:= { "kingdom": 20, "mirror": 20, "serpent": 160 }
const GATE_MEDALS:= { "kingdom": "defy_king", "mirror": "surpass_self", "serpent": "serpent_slayer" }


const HQ:= ["kg_knight", "kg_knight", "kg_bannerman", "kg_marshal", "kg_drummer"]
const HQ_LEADER:= 3


const SERPENT:= ["sp_tail", "sp_heart", "sp_body", "sp_neck", "sp_head"]
const SERPENT_LEADER:= 1



static func gate_contract(gate: String) -> Dictionary:
	var contract:= {
		"name": L.t("true.gate_contract", { "name": gate_name(gate) }),
		"faction": "kingdom",
		"encounter": HQ.duplicate(),
		"skulls": 3,
		"reward": GATE_GOLD[gate],
		"merit": GATE_MERIT[gate],
		"weapons": {},
		"boss": "gate_" + gate,
		"gate": gate,
		"leader": HQ_LEADER,
		"loot": "",
		"fitting": "",
	}
	if gate == "serpent":

		contract["name"] = L.t("true.gate_contract", { "name": gate_name(gate) })
		contract["faction"] = "serpent"
		contract["encounter"] = SERPENT.duplicate()

		contract.erase("leader")
	elif gate == "mirror":
		var mirror:= Mirror.contract()
		if not mirror.is_empty():
			return mirror

		contract["name"] = L.t("true.gate_detachment")
		contract["encounter"] = ["kg_footman", "kg_knight", "kg_pikeman", "kg_bannerman", "kg_drummer"]
		contract["leader"] = 3
	return contract




static func begin(skip_newest: bool = false) -> void:
	Run.serpent = true

	Run.play_clock_on = true
	Run.gate_wins = []
	WorldMap.start_act(ACT)
	Mirror.choose(skip_newest)




static func final_supply_offer() -> void:
	Run.provisions = Supplies.roll_boss_offers(true).map(func(id): return { "drop": id, "final": true })



const BOUNTY:= 1000
const KINGDOM_FINE:= 450
const MIRROR_SHARE:= 200
const FUNERAL_COST:= 40
const ADVANCE_REPAY:= 120




static func ledger(wages: int, fallen_count: int) -> Array:
	var rows:= [[L.t("true.ledger.bounty"), BOUNTY]]
	if "kingdom" in Run.gate_wins:
		rows.append([L.t("true.ledger.kingdom"), -KINGDOM_FINE])
	if "mirror" in Run.gate_wins and not Run.mirror.is_empty():
		rows.append([L.t("true.ledger.mirror"), -MIRROR_SHARE])
	rows.append([L.t("true.ledger.wages"), -wages])
	if fallen_count > 0:
		rows.append([L.t("true.ledger.funeral", { "n": fallen_count }), -FUNERAL_COST * fallen_count])
	if Run.advance_taken:
		rows.append([L.t("true.ledger.advance"), -ADVANCE_REPAY])
	var left:= 0
	for row in rows:
		left += row[1]
	rows.append([L.t("true.ledger.left"), left])
	return rows



static func calamity_names() -> String:
	return L.t("true.sep").join(Records.CALAMITY_MEDALS.keys().map(func(id): return Calamities.calamity_name(id)))



static func gate_name(gate: String) -> String:
	return L.t(GATE_NAMES[gate]) if GATE_NAMES.has(gate) else ""



static func reveal_lines() -> PackedStringArray:
	return PackedStringArray([
		L.t("true.reveal.0"),
		L.t("true.reveal.1", { "names": calamity_names() }),
		L.t("true.reveal.2"),
		L.t("true.reveal.3"),
	])



static func pursue_lines() -> PackedStringArray:

	if Records.has_pursued():
		return PackedStringArray([
			L.t(AGAIN_LINE),
			L.t("true.pursue_again.1"),
			L.t("true.pursue.2"),
		])
	return PackedStringArray([
		L.t("true.pursue.0"),
		L.t("true.pursue.1"),
		L.t("true.pursue.2"),
	])



const AGAIN_LINE:= "true.again_line"



const MAP_TEXT:= "true.map_text"





const SCENE_BARRIER:= "kings_barrier"
const SCENE_END:= "worlds_end"
# 3枚目の地図の決戦の前の場面（災いごとに 1つ。「大地の果て」と同じ形）
const SCENE_FINAL:= "final_"
const SCENE_KEYS:= { SCENE_BARRIER: "true.scene.barrier", SCENE_END: "true.scene.end",
	"final_black_banner": "true.scene.final_black_banner", "final_green_tide": "true.scene.final_green_tide",
	"final_dead_march": "true.scene.final_dead_march", "final_dragon": "true.scene.final_dragon" }



static func scene_before(contract: Dictionary) -> String:
	if Run.act == 2 and not contract.is_empty() and contract.get("boss", "") == "final" and not is_gate(contract):
		var final_scene: String = SCENE_FINAL + Run.calamity
		return final_scene if SCENE_KEYS.has(final_scene) and final_scene not in Run.true_scenes else ""
	if Run.act != ACT or contract.is_empty():
		return ""
	if contract.get("gate", "") == "serpent":
		return SCENE_END if SCENE_END not in Run.true_scenes else ""
	if SCENE_BARRIER in Run.true_scenes or not _kingdom_fight(contract):
		return ""

	for i in maxi(Run.map_path.size() - 1, 0):
		var at: Array = Run.map_path[i]
		var node: Dictionary = WorldMap.node_at(at[0], at[1])
		if node.get("kind", "") in WorldMap.COMBAT:
			return ""
	return SCENE_BARRIER



static func _kingdom_fight(contract: Dictionary) -> bool:
	if contract.get("faction", "") == "kingdom":
		return true
	return contract.get("encounter", []).any(func(id): return str(id).begins_with("kg_"))



static func start_scene(scene: String) -> void:
	if scene not in Run.true_scenes:
		Run.true_scenes.append(scene)
	Run.pending_event = { "id": scene, "scene": true, "battle": true }
	Run.place = "event"



static func scene_title(scene: String) -> String:
	return L.t(SCENE_KEYS[scene] + ".title")


static func scene_choice(scene: String) -> String:
	return L.t(SCENE_KEYS[scene] + ".choice")


static func scene_lines(scene: String) -> PackedStringArray:
	var head: String = SCENE_KEYS[scene]
	var lines: PackedStringArray = []
	if scene == SCENE_BARRIER:
		var deserters: bool = Run.origin == "deserters"
		for i in 5:
			var key:= "%s.%d" % [head, i]

			if deserters and i in [2, 3]:
				key = "%s.deserters.%d" % [head, i]
			lines.append(L.t(key))
		return lines
	if scene.begins_with(SCENE_FINAL):
		for i in 7:
			var key:= "%s.%d" % [head, i]
			if L.t(key) == key:
				break
			lines.append(L.t(key))
		return lines
	for i in 7:

		if i == 5:
			if Run.origin == "heretics" and Battle.party.any(func(merc): return merc.kin == "singer" and merc.hp > 0):
				lines.append(L.t(head + ".heretics.0"))
				lines.append(L.t(head + ".heretics.1"))
			elif Run.origin == "dead_band":
				lines.append(L.t(head + ".dead_band.0"))
		lines.append(L.t("%s.%d" % [head, i]))
	return lines



static func is_gate(contract: Dictionary) -> bool:
	return contract.get("gate", "") != ""
