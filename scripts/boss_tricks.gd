class_name BossTricks
extends RefCounted









const TYPE_TRICKS:= {
	"bb_captain": ["banner", false], "bb_bannerman": ["banner", true], "bb_scout_chief": ["banner", true],
	"gs_warlord": ["hide", false], "gs_warchief": ["hide", true], "gs_wolf_master": ["hide", true],
	"ud_king": ["undying", false], "ud_acolyte": ["undying", true], "ud_bell_ringer": ["undying", true],
	"dr_body": ["scales", false], "dr_wyvern": ["scales", true], "dr_priest": ["scales", true],
	"kg_marshal": ["music", false],
}
const MIRROR:= "mirror"

static var enabled:= true

const NAMES:= { "banner": "trick.name.banner", "hide": "trick.name.hide", "undying": "trick.name.undying", "scales": "trick.name.scales", "music": "trick.name.music", "mirror": "trick.name.mirror" }

const ICONS:= { "banner": "trick_banner", "hide": "trick_hide", "undying": "trick_undying", "scales": "trick_scales",
	"music": "trick_music", "mirror": "trick_mirror" }


const BANNER_FLOOR_DIVISOR:= [2, 3]

const HIDE_HITS:= [10, 5]

const UNDYING_PERCENT:= [30, 15]

const SCALES_LIGHT_TURNS:= 3

const HALF:= 0.5

const KEEPER_TYPES:= { "banner": "bb_bannerman", "music": "kg_drummer" }

const KEEPER_SWAPS:= { "bb_captain": "bb_soldier", "kg_marshal": "kg_crossbow" }
const ROLE_NAMES:= { "banner": "trick.role.banner", "music": "trick.role.music" }

const MUSIC_CALLS:= ["kg_footman", "kg_pikeman", "kg_crossbow"]


const NOTICE_COLOR:= Color(1.0, 0.78, 0.35)
const CHIP_COLOR:= Color(0.55, 0.35, 0.12, 0.92)
const OFF_COLOR:= Color(0.3, 0.28, 0.26, 0.85)



static func for_leader(type_id: String, contract: Dictionary) -> Array:
	if not contract.has("boss"):
		return []
	if contract.get("gate", "") == "mirror" and contract.has("mirror"):
		return [MIRROR, false]
	if contract.get("gate", "") == "serpent":
		return []
	return TYPE_TRICKS.get(type_id, [])



static func ensure_keeper(contract: Dictionary) -> void:
	if not contract.has("leader") or not contract.has("encounter"):
		return
	var encounter: Array = contract["encounter"]
	var leader: int = contract["leader"]
	if leader < 0 or leader >= encounter.size():
		return
	var trick: Array = for_leader(encounter[leader], contract)
	if trick.is_empty() or trick[1] or not KEEPER_TYPES.has(trick[0]):
		return
	var keeper: String = KEEPER_TYPES[trick[0]]
	if keeper in encounter:
		return
	var swap: String = KEEPER_SWAPS.get(encounter[leader], "")
	var spot:= -1
	for i in encounter.size():
		if i != leader and encounter[i] == swap:
			spot = i
			break
	encounter = encounter.duplicate()
	if spot < 0 and encounter.size() < 5:
		encounter.append(keeper)
	else:
		if spot < 0:
			spot = encounter.size() - 1 if encounter.size() - 1 != leader else encounter.size() - 2
		encounter[spot] = keeper
	contract["encounter"] = encounter


static func trick_name(id: String) -> String:
	return L.t(NAMES.get(id, ""))



static func role_name(role: String) -> String:
	return L.t(ROLE_NAMES.get(role, ""))


static func pick_number(id_light: bool, pair: Array) -> int:
	return pair[1] if id_light else pair[0]



static func banner_floor(enemy: Enemy) -> int:
	var divisor:= pick_number(enemy.trick_light, BANNER_FLOOR_DIVISOR)
	return maxi((enemy.max_hp + divisor - 1) / divisor, 1)



static func undying_hp(enemy: Enemy) -> int:
	return maxi((enemy.max_hp * pick_number(enemy.trick_light, UNDYING_PERCENT) + 99) / 100, 1)



static func chip_number(enemy: Enemy) -> String:
	match enemy.trick:
		"hide", "undying":
			return str(enemy.trick_count)
		"scales":
			return str(enemy.trick_count) if enemy.trick_light and not enemy.trick_off else ""
	return ""



static func line(id: String, light: bool, keeper_name: String = "") -> String:
	var keeper: String = keeper_name if keeper_name != "" else role_name(id)
	match id:
		"banner":
			return L.t("trick.line.banner_light" if light else "trick.line.banner", { "keeper": keeper if keeper_name != "" or not light else L.t("trick.line.banner_keeper") })
		"hide":
			return L.t("trick.line.hide", { "n": pick_number(light, HIDE_HITS) })
		"undying":
			return L.t("trick.line.undying", { "n": pick_number(light, UNDYING_PERCENT) })
		"scales":
			return L.t("trick.line.scales_light", { "n": SCALES_LIGHT_TURNS }) if light else L.t("trick.line.scales")
		"music":
			return L.t("trick.line.music", { "keeper": keeper if keeper != "" else L.t("trick.line.music_keeper") })
		"mirror":
			return L.t("trick.line.mirror")
	return ""



static func heading_line(id: String, light: bool, keeper_name: String = "") -> String:
	if id == "":
		return ""
	return L.t("trick.heading", { "name": trick_name(id), "line": line(id, light, keeper_name) })



static func chip_text(enemy: Enemy) -> String:
	var text:= heading_line(enemy.trick, enemy.trick_light, enemy.trick_keeper_name)
	if enemy.trick_off:
		text += "\n" + L.t("trick.chip.off")
	else:
		match enemy.trick:
			"hide":
				text += "\n" + L.tn("trick.chip.hits_left", enemy.trick_count)
			"undying":
				text += "\n" + (L.t("trick.chip.can_rise") if enemy.trick_count > 0 else L.t("trick.chip.used"))
			"banner":
				text += "\n" + L.t("trick.chip.floor", { "n": banner_floor(enemy) })
			"scales":
				if enemy.trick_light:
					text += "\n" + L.tn("trick.chip.turns_left", enemy.trick_count)
	return text



static func role_text(enemy: Enemy) -> String:
	match enemy.trick_role:
		"banner":
			return L.t("trick.role_text.banner", { "role": role_name("banner"), "leader": enemy.trick_leader_name })
		"music":
			return L.t("trick.role_text.music", { "role": role_name("music"), "leader": enemy.trick_leader_name })
	return ""



static func codex_lines(type_id: String) -> PackedStringArray:
	var lines: PackedStringArray = []
	var trick: Array = TYPE_TRICKS.get(type_id, [])
	if not trick.is_empty():
		lines.append(L.t("trick.codex.row", { "text": heading_line(trick[0], trick[1]), "note": L.t("trick.codex.light") if trick[1] else "" }))

	var counter: Array = TYPE_COUNTERS.get(type_id, [])
	if not counter.is_empty():
		lines.append(L.t("trick.codex.row", { "text": counter_heading(counter[0], counter[1]), "note": L.t("trick.codex.counter_light") if counter[1] else "" }))

	if type_id in EnemyTypes.boss_leaders() or type_id == "kg_marshal" or EnemyTypes.TYPES.get(type_id, {}).get("faction", "") == "serpent":
		lines.append(L.t("trick.codex.cap", { "line": L.t(CAP_LINE) }))
	for id in KEEPER_TYPES:
		if KEEPER_TYPES[id] == type_id:
			lines.append(L.t("trick.codex.keeper_banner" if id == "banner" else "trick.codex.keeper_music", { "trick": trick_name(id) }))
	return lines







const CAP_PERCENT:= 50

const CAP_WORD:= "耐える（ボス）"
const CAP_ICON:= "trick_cap"
const CAP_LINE:= "trick.cap_line"
const CAP_COLOR:= Color(1.0, 0.86, 0.55)

static var cap_enabled:= true


const TYPE_COUNTERS:= {
	"bb_captain": ["snipe", false], "bb_bannerman": ["snipe", true],
	"gs_warlord": ["horde", false], "gs_warchief": ["horde", true],
	"ud_king": ["shake", false], "ud_acolyte": ["shake", true],
	"dr_body": ["wrath", false], "dr_wyvern": ["wrath", true],
	"kg_marshal": ["break_line", false],
}

static var counters_enabled:= true
const COUNTER_NAMES:= { "snipe": "counter.name.snipe", "horde": "counter.name.horde", "shake": "counter.name.shake", "wrath": "counter.name.wrath", "break_line": "counter.name.break_line" }
const COUNTER_ICONS:= { "snipe": "trick_snipe", "horde": "trick_horde", "shake": "trick_shake", "wrath": "trick_wrath", "break_line": "trick_break_line" }

const HORDE_LIMIT:= [5, 4]

const SHAKE_TURNS:= [2, 3]
const SHAKE_STATUSES:= ["weak", "vulnerable", "frail", "poison"]

const WRATH_PERCENT:= [15, 25]
const WRATH_PART:= 0.5

const BREAK_TURNS:= 3



static func counter_for(type_id: String, contract: Dictionary) -> Array:
	if not contract.has("boss") or contract.get("boss", "") == "van" or contract.get("gate", "") in ["mirror", "serpent"]:
		return []
	return TYPE_COUNTERS.get(type_id, [])


static func counter_name(id: String) -> String:
	return L.t(COUNTER_NAMES.get(id, ""))



static func counter_line(id: String, light: bool) -> String:
	match id:
		"snipe":
			return L.t("counter.line.snipe_light" if light else "counter.line.snipe")
		"horde":
			return L.t("counter.line.horde", { "n": pick_number(light, HORDE_LIMIT) })
		"shake":
			return L.t("counter.line.shake", { "n": pick_number(light, SHAKE_TURNS) })
		"wrath":
			return L.t("counter.line.wrath", { "n": pick_number(light, WRATH_PERCENT) })
		"break_line":
			return L.t("counter.line.break_line", { "n": BREAK_TURNS })
	return ""



static func counter_heading(id: String, light: bool) -> String:
	if id == "":
		return ""
	return L.t("trick.heading", { "name": counter_name(id), "line": counter_line(id, light) })



static func counter_turn(id: String, light: bool, turn: int) -> bool:
	match id:
		"shake":
			return turn > 0 and turn % pick_number(light, SHAKE_TURNS) == 0
		"break_line":
			return turn > 0 and turn % BREAK_TURNS == 0
	return false



static func counter_wait(id: String, light: bool, turn: int) -> int:
	var every: int = pick_number(light, SHAKE_TURNS) if id == "shake" else BREAK_TURNS
	return posmod(-maxi(turn, 0), every)


# 表示に使う「あと何ターン」：このターンにもう発動したなら、次の発動まで（「今」のままにしない）
static func counter_wait_shown(enemy: Enemy, turn: int) -> int:
	var wait:= counter_wait(enemy.counter, enemy.counter_light, turn)
	if wait == 0 and enemy.counter_used_turn == turn and turn > 0:
		return pick_number(enemy.counter_light, SHAKE_TURNS) if enemy.counter == "shake" else BREAK_TURNS
	return wait



static func counter_number(enemy: Enemy, turn: int) -> String:
	match enemy.counter:
		"shake", "break_line":
			var wait:= counter_wait_shown(enemy, turn)
			return L.t("counter.now") if wait == 0 else str(wait)
		"horde":
			return str(enemy.horde_pending) if enemy.horde_pending > 0 else ""
	return ""



static func counter_text(enemy: Enemy, turn: int, mark_name: String = "") -> String:
	var text:= counter_heading(enemy.counter, enemy.counter_light)
	match enemy.counter:
		"snipe":
			text += "\n" + (L.t("counter.text.snipe", { "name": mark_name }) if mark_name != "" else L.t("counter.text.snipe_none"))
		"horde":
			text += "\n" + (L.tn("counter.text.horde", enemy.horde_pending) if enemy.horde_pending > 0 else L.t("counter.text.horde_none"))
		"shake", "break_line":
			var wait:= counter_wait_shown(enemy, turn)
			text += "\n" + (L.t("counter.text.this_turn") if wait == 0 else L.tn("trick.chip.turns_left", wait))
		"wrath":
			text += "\n" + (L.t("counter.text.wrath_used") if enemy.counter_used_turn == turn and turn > 0 else L.t("counter.text.wrath_ready"))
	return text



static func wrath_damage(enemy: Enemy) -> int:
	var strongest:= 1
	for action: Dictionary in enemy.pattern:
		strongest = maxi(strongest, int(action.get("damage", 0)) * int(action.get("hits", 1)))
		strongest = maxi(strongest, int(action.get("damage_all", 0)))
	return maxi(ceili(strongest * WRATH_PART), 1)



static func wrath_at(enemy: Enemy) -> int:
	return maxi(ceili(enemy.max_hp * pick_number(enemy.counter_light, WRATH_PERCENT) / 100.0), 1)



static func cap_of(enemy: Combatant) -> int:
	return maxi(ceili(enemy.max_hp * CAP_PERCENT / 100.0), 1)



static func cap_label(left: int) -> String:
	return L.t("trick.cap_label", { "n": left })



static func preview_rows(contract: Dictionary) -> Array:
	var rows:= []
	if not contract.has("boss") or not contract.has("encounter"):
		return rows
	var leader: int = contract.get("leader", 0)
	if leader < 0 or leader >= contract["encounter"].size():
		return rows

	if not Calamities.leader_known(contract):
		return rows
	var type_id: String = contract["encounter"][leader]
	var trick:= for_leader(type_id, contract)
	if not trick.is_empty():
		rows.append([ICONS.get(trick[0], ""), trick_name(trick[0]), line(trick[0], trick[1])])
	var counter:= counter_for(type_id, contract)
	if not counter.is_empty():
		rows.append([COUNTER_ICONS.get(counter[0], ""), counter_name(counter[0]), counter_line(counter[0], counter[1])])
	rows.append([CAP_ICON, L.t("trick.cap_word"), L.t(CAP_LINE)])
	return rows



static func preview_text(contract: Dictionary) -> String:
	var lines: PackedStringArray = []

	if contract.has("boss") and not Calamities.leader_known(contract):
		return L.t(Calamities.UNSEEN_LINE)
	for row in preview_rows(contract):
		lines.append(L.t("trick.heading", { "name": row[1], "line": row[2] }))
	return "\n".join(lines)



static func preview_box(contract: Dictionary, font_size: int = 13) -> VBoxContainer:
	var box:= VBoxContainer.new()
	box.name = "BossTrickRows"
	box.add_theme_constant_override("separation", 1)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	if contract.has("boss") and not Calamities.leader_known(contract):
		var unseen:= UI.make_label(L.t(Calamities.UNSEEN_LINE), font_size)
		unseen.name = "UnseenLine"
		unseen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		unseen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		unseen.custom_minimum_size.x = 120
		unseen.add_theme_color_override("font_color", Color(0.75, 0.75, 0.8))
		box.add_child(unseen)
		return box
	for row in preview_rows(contract):
		var full:= L.t("trick.heading", { "name": row[1], "line": row[2] })
		box.add_child(Icons.short_line(Icons.chip(row[0], row[1], row[2], font_size + 5), L.t("trick.short_row", { "name": row[1], "line": row[2] }), full, font_size, NOTICE_COLOR))
	return box
