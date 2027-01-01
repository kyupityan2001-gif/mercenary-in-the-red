class_name HitSounds
extends Node










const RECORDED_DIR:= "res://sounds/recorded/"
const SYNTH_DIR:= "res://sounds/"


const WEAPONS:= ["sword", "spear", "bow", "axe", "mace", "dagger", "shield", "claws", "bone_iron"]
const WEAPON_NAMES:= {
	"sword": "sounds.weapon_names.sword", "spear": "sounds.weapon_names.spear", "bow": "sounds.weapon_names.bow", "axe": "sounds.weapon_names.axe", "mace": "sounds.weapon_names.mace", "dagger": "sounds.weapon_names.dagger", "shield": "sounds.weapon_names.shield",
	"claws": "sounds.weapon_names.claws", "bone_iron": "sounds.weapon_names.bone_iron",
}

const WEIGHTS:= ["light", "normal", "heavy"]
const WEIGHT_NAMES:= { "light": "sounds.weight_names.light", "normal": "sounds.weight_names.normal", "heavy": "sounds.weight_names.heavy" }
const LIGHT_UNDER:= 0.15
const HEAVY_FROM:= 0.35

const SURFACES:= ["block", "armor", "flesh", "pierce", "break", "flinch", "kill"]
const SURFACE_NAMES:= {
	"block": "sounds.surface_names.block", "armor": "sounds.surface_names.armor", "flesh": "sounds.surface_names.flesh", "pierce": "sounds.surface_names.pierce", "break": "sounds.surface_names.break",
	"flinch": "sounds.surface_names.flinch", "kill": "sounds.surface_names.kill",
}

const MAX_HITS:= 8



const PARTS:= {

	"w_sword": { "rec": [["knifeSlice.ogg", 1.0, 1.0], ["knifeSlice2.ogg", 1.0, 0.0]],
		"syn": [["fx_slash.wav", 1.0, 0.0]] },
	"w_dagger": { "rec": [["knifeSlice2.ogg", 1.2, -1.0], ["knifeSlice.ogg", 1.25, 0.0]],
		"syn": [["fx_slash.wav", 1.2, -2.0]] },
	"w_spear": { "rec": [["knifeSlice2.ogg", 1.35, -1.0]],
		"syn": [["fx_thrust.wav", 1.0, 0.0]] },
	"w_bow": { "rec": [["fx_arrow_hit.wav", 1.0, 0.0]],
		"syn": [["fx_arrow_hit.wav", 1.0, 0.0]] },
	"w_axe": { "rec": [["chop.ogg", 1.0, -1.0], ["chop.ogg", 0.9, -1.0]],
		"syn": [["fx_slash.wav", 0.85, 0.0]] },
	"w_mace": { "rec": [["impactMining_000.ogg", 1.0, 1.0], ["impactMining_001.ogg", 1.0, 1.0], ["impactMining_004.ogg", 1.0, 0.0]],
		"syn": [["fx_bash.wav", 1.0, 0.0]] },
	"w_shield": { "rec": [["impactPlank_medium_001.ogg", 0.9, -1.0]],
		"syn": [["fx_bash.wav", 1.15, -1.0]] },
	"w_claws": { "rec": [["knifeSlice.ogg", 0.8, 0.0], ["knifeSlice2.ogg", 0.8, -1.0]],
		"syn": [["fx_slash.wav", 0.9, 0.0]] },
	"w_bone_iron": { "rec": [["impactPlate_medium_000.ogg", 0.9, 2.0], ["impactPlate_medium_004.ogg", 0.9, 2.0]],
		"syn": [["fx_bash.wav", 1.1, 0.0]] },

	"flesh_light": { "rec": [["impactSoft_medium_000.ogg", 1.0, 2.0], ["impactSoft_medium_001.ogg", 1.0, 2.0], ["impactSoft_medium_002.ogg", 1.0, 2.0]],
		"syn": [["attack.wav", 1.2, -6.0]] },
	"flesh_normal": { "rec": [["impactPunch_medium_000.ogg", 1.0, 0.0], ["impactPunch_medium_001.ogg", 1.0, 0.0], ["impactPunch_medium_002.ogg", 1.0, 0.0]],
		"syn": [["attack.wav", 1.0, -3.0]] },
	"flesh_heavy": { "rec": [["impactPunch_heavy_000.ogg", 1.0, 1.0], ["impactPunch_heavy_001.ogg", 1.0, 1.0], ["impactPunch_heavy_002.ogg", 1.0, 1.0],
			["impactSoft_heavy_000.ogg", 0.95, 2.0], ["impactSoft_heavy_002.ogg", 0.95, 2.0], ["impactSoft_heavy_004.ogg", 0.95, 2.0]],
		"syn": [["heavy_attack.wav", 1.0, -2.0]] },
	"armor": { "rec": [["impactMetal_light_000.ogg", 1.0, 3.0], ["impactMetal_light_001.ogg", 1.0, 3.0], ["impactPlate_medium_000.ogg", 1.0, 3.0]],
		"syn": [["armor_hit.wav", 1.0, 0.0]] },
	"armor_heavy": { "rec": [["impactPlate_heavy_001.ogg", 1.0, 3.0], ["impactPlate_heavy_003.ogg", 1.0, 3.0]],
		"syn": [["armor_hit.wav", 0.85, 1.0]] },
	"block": { "rec": [["impactWood_medium_000.ogg", 1.0, 4.0], ["impactWood_medium_001.ogg", 1.0, 4.0], ["impactWood_medium_002.ogg", 1.0, 4.0]],
		"syn": [["block.wav", 1.0, 0.0]] },
	"block_heavy": { "rec": [["impactWood_heavy_002.ogg", 1.0, 3.0], ["impactWood_heavy_003.ogg", 1.0, 4.0], ["impactPlank_medium_001.ogg", 1.0, -1.0]],
		"syn": [["block.wav", 0.85, 1.0]] },

	"enemy_block": { "rec": [["impactWood_medium_000.ogg", 0.9, 4.0], ["impactWood_medium_002.ogg", 0.9, 4.0]],
		"syn": [["enemy_block.wav", 1.0, 0.0]] },
	"pierce": { "rec": [["knifeSlice2.ogg", 1.1, 0.0]],
		"syn": [["fx_thrust.wav", 0.9, 0.0]] },
	"break": { "rec": [["impactPlate_heavy_000.ogg", 0.95, 3.0], ["impactPlate_heavy_002.ogg", 0.95, 3.0], ["impactPlate_heavy_004.ogg", 0.95, 3.0]],
		"syn": [["armor_hit.wav", 0.7, 1.0]] },

	"break_crack": { "rec": [["impactGlass_heavy_000.ogg", 0.8, 0.0], ["impactGlass_heavy_003.ogg", 0.8, 0.0]],
		"syn": [["fx_arrow_rain.wav", 1.4, -8.0]] },
	"flinch": { "rec": [["impactBell_heavy_002.ogg", 0.9, 0.0], ["impactBell_heavy_003.ogg", 0.9, 0.0]],
		"syn": [["end_turn.wav", 0.9, 0.0]] },
	"kill": { "rec": [["fx_fall.wav", 1.15, 0.0]],
		"syn": [["fx_fall.wav", 1.15, 0.0]] },

	"windup": { "rec": [["draw.wav", 0.6, 0.0]],
		"syn": [["draw.wav", 0.6, 0.0]] },
	"boom": { "rec": [["impactBell_heavy_000.ogg", 0.55, -5.0]],
		"syn": [["fx_bash.wav", 0.6, -4.0]] },

	"special": { "rec": [["impactBell_heavy_000.ogg", 0.8, -2.0]],
		"syn": [["hits/special_tail.wav", 1.0, 0.0]] },

	"bow_release": { "rec": [["fx_bow.wav", 1.0, -2.0]],
		"syn": [["hits/bow_release_0.wav", 1.0, -1.0], ["hits/bow_release_1.wav", 1.0, -1.0]] },
}

const SYNTH_SURFACES:= {
	"flesh_light": "s_flesh", "flesh_normal": "s_flesh", "flesh_heavy": "s_flesh", "armor": "s_armor", "armor_heavy": "s_armor",
	"block": "s_block", "block_heavy": "s_block", "enemy_block": "s_block", "pierce": "s_pierce", "break": "s_break", "flinch": "s_flinch",
}
const SYNTH_VARIANTS:= 2
const SYNTH_HITS_DIR:= "hits/"


const TYPE_WEAPONS:= {
	"goblin": "dagger", "thief": "dagger", "thug": "mace", "orc": "axe", "orc_crusher": "mace", "maul_orc": "mace",
	"scrap_orc": "mace", "troll": "mace", "gs_berserker": "axe", "gs_warchief": "axe", "gs_warlord": "axe",
	"gs_wolf_rider": "claws", "gs_forest_wolf": "claws", "gs_wolf_master": "claws", "gs_shaman": "mace",
	"wolf": "claws", "boar": "claws", "great_eagle": "claws", "giant_spider": "claws", "dire_wolf": "claws", "bear": "claws",
	"man_eater": "claws", "resin_boar": "claws", "bison": "claws", "great_stag": "claws",
	"dr_wyvern": "claws", "dr_head": "claws", "dr_body": "claws", "dr_tail": "claws",
	"sp_tail": "claws", "sp_heart": "claws", "sp_body": "claws", "sp_neck": "claws", "sp_head": "claws", "sp_core": "claws",
	"skeleton": "bone_iron", "skeleton_archer": "bow", "bone_heap": "bone_iron", "rusted_armor": "bone_iron",
	"barrow_warrior": "bone_iron", "barrow_lord": "bone_iron", "ud_headless": "bone_iron", "ud_king": "bone_iron",
	"plate_knight": "bone_iron", "army_smith": "mace", "shield_warrior": "shield", "axe_thrower": "axe",
	"huscarl": "axe", "jarl": "axe", "raider": "axe", "bearskin": "axe", "flagellant": "mace",
	"kg_pikeman": "spear", "halberdier": "spear", "spearman": "spear", "militia": "spear", "watchman": "spear",
	"shieldbearer": "shield", "guard": "shield",
}

const FACTION_WEAPONS:= {
	"human": "sword", "bandit": "dagger", "north": "axe", "cult": "dagger", "beast": "claws", "greenskin": "axe",
	"undead": "bone_iron", "black_banner": "sword", "dragon": "claws", "kingdom": "sword", "serpent": "claws",
	"mirror": "sword",

	"empire": "sword",
}

const LINE_WEAPONS:= { "盾": "sword", "槍": "spear", "弓": "bow", "ならず者": "dagger", "工兵": "mace" }


static var cache:= {}



const SAME_LIMIT:= 2

const MERGE_WINDOW:= 0.05

const MIN_HIT_GAP:= 0.06

const FIRST_HIT_AT:= 0.07
const RANGED_FLIGHT:= 0.16

var players: Array[AudioStreamPlayer] = []
var next_player:= 0

var last_played:= {}

var active:= {}

var busy_until:= 0


func _init() -> void:
	name = "HitSounds"


func _ready() -> void:
	for i in 16:
		var player:= AudioStreamPlayer.new()
		player.bus = Settings.SFX_BUS
		add_child(player)
		players.append(player)





static func weapon_of(attacker: Combatant, style: String = "") -> String:
	if style in [Effects.SHOOT, Effects.RAIN]:
		return "bow"
	if attacker is Merc:
		var item: String = attacker.weapon
		var kind: String = Equipment.ITEMS[item].get("kind", "") if item != "" and Equipment.ITEMS.has(item) else ""
		if kind in WEAPONS:
			return kind
		return LINE_WEAPONS.get(attacker.line(), "sword")
	if attacker is Enemy:
		if TYPE_WEAPONS.has(attacker.type_id):
			return TYPE_WEAPONS[attacker.type_id]
		if attacker.weapon != "" and Equipment.ITEMS.has(attacker.weapon):
			var enemy_kind: String = Equipment.ITEMS[attacker.weapon].get("kind", "")
			if enemy_kind in WEAPONS:
				return enemy_kind
		if style == Effects.THRUST:
			return "spear"
		return FACTION_WEAPONS.get(attacker.faction, "sword")
	return "sword"



static func weight_of(amount: int, max_hp: int) -> String:
	var share:= amount / maxf(max_hp, 1.0)
	if share >= HEAVY_FROM:
		return "heavy"
	if share < LIGHT_UNDER:
		return "light"
	return "normal"



static func surface_of(result: Dictionary) -> String:
	var dealt: int = result.get("dealt", 0)
	if result.get("flinch", false):
		return "flinch"
	if result.get("armor_break", false) and result.get("absorbed", 0) > 0:
		return "break"
	if result.get("pierce", false) and dealt > 0:
		return "pierce"
	if dealt > 0:
		return "flesh"
	if result.get("absorbed", 0) > 0:
		return "armor"
	return "block"



static func surface_part(surface: String, weight: String, enemy_guard: bool = false) -> String:
	match surface:
		"flesh":
			return "flesh_" + weight
		"armor":
			return "armor_heavy" if weight == "heavy" else "armor"
		"block":
			if enemy_guard and weight != "heavy":
				return "enemy_block"
			return "block_heavy" if weight == "heavy" else "block"
	return surface





static func plan(attacker: Combatant, style: String, results: Array, options: Dictionary = {}) -> Array:
	var sounds: Array = []
	if results.is_empty():
		return sounds
	var weapon: String = options.get("weapon", "") if options.get("weapon", "") != "" else weapon_of(attacker, style)
	var ranged:= style in [Effects.SHOOT, Effects.RAIN]

	if options.get("together", false) and results.size() > 1:
		return _together_plan(weapon, ranged, results, options)
	var picked:= results
	if results.size() > MAX_HITS:
		picked = results.slice(0, MAX_HITS - 1) + [results[-1]]
	var multi:= picked.size() > 1
	var at:= FIRST_HIT_AT + (RANGED_FLIGHT if ranged else 0.0)
	for i in picked.size():
		var first_of_hit:= sounds.size()
		var result: Dictionary = picked[i]
		var last:= i == picked.size() - 1
		var amount: int = result.get("dealt", 0) + result.get("blocked", 0) + result.get("absorbed", 0)
		var weight:= weight_of(amount, result.get("max_hp", 1))

		var pitch:= 1.0
		var db:= 0.0
		if multi:
			pitch = 1.0 + 0.05 * float((i % 3) - 1)
			db = -2.0
			if last:
				pitch = 0.9
				db = 1.0
				if weight == "light":
					weight = "normal"
		var surface:= surface_of(result)
		var enemy_guard: bool = result.get("view") != null and result["view"].combatant is Enemy
		var flesh:= surface in ["flesh", "pierce", "flinch"]

		if ranged and i == 0 and not Settings.sfx_recorded:
			sounds.append(_entry("bow_release", 1.0, 0.0, 0.0))

		sounds.append(_entry("w_" + weapon, pitch, db + (0.0 if flesh else -5.0), at, weight))
		sounds.append(_entry(surface_part(surface, weight, enemy_guard), pitch, db, at, weight))
		if surface == "break":
			sounds.append(_entry("break_crack", pitch, db, at + 0.03))

		if weight == "heavy" and (last or not multi):
			sounds.append(_entry("windup", 1.0, -2.0, maxf(at - 0.08, 0.0)))
			sounds.append(_entry("boom", 1.0, 0.0, at + 0.05))

		for k in range(first_of_hit, sounds.size()):
			sounds[k]["hit"] = i
		if not last:
			at += 0.07 if picked[i + 1].get("view") != result.get("view") else 0.16
	if options.get("special", false):
		sounds.append(_entry("special", 1.0, 0.0, 0.0))
	return sounds




static func _together_plan(weapon: String, ranged: bool, results: Array, options: Dictionary) -> Array:
	var sounds: Array = []
	var at:= FIRST_HIT_AT + (RANGED_FLIGHT if ranged else 0.0)
	var counts:= {}
	var guard_of:= {}
	var heaviest:= 0
	for result in results:
		var amount: int = result.get("dealt", 0) + result.get("blocked", 0) + result.get("absorbed", 0)
		heaviest = maxi(heaviest, WEIGHTS.find(weight_of(amount, result.get("max_hp", 1))))
		var surface:= surface_of(result)
		counts[surface] = counts.get(surface, 0) + 1
		if not guard_of.has(surface):
			guard_of[surface] = result.get("view") != null and result["view"].combatant is Enemy

	var surface:= ""
	for one in ["flinch", "pierce", "flesh", "break", "armor", "block"]:
		if counts.get(one, 0) > counts.get(surface, 0):
			surface = one
	var weight: String = WEIGHTS[heaviest]
	var wave_weight: String = WEIGHTS[mini(heaviest + 1, WEIGHTS.size() - 1)]
	var flesh:= surface in ["flesh", "pierce", "flinch"]
	if ranged and not Settings.sfx_recorded:
		sounds.append(_entry("bow_release", 1.0, 0.0, 0.0))
	sounds.append(_entry("w_" + weapon, 0.92, 1.0 if flesh else -3.0, at, wave_weight))
	sounds.append(_entry(surface_part(surface, weight, guard_of.get(surface, false)), 0.95, 0.0, at, weight))
	if surface == "break":
		sounds.append(_entry("break_crack", 1.0, 0.0, at + 0.03))
	if wave_weight == "heavy":
		sounds.append(_entry("windup", 1.0, -2.0, maxf(at - 0.08, 0.0)))
		sounds.append(_entry("boom", 1.0, 0.0, at + 0.05))
	if options.get("special", false):
		sounds.append(_entry("special", 1.0, 0.0, 0.0))
	return sounds




static func special_tail() -> Dictionary:
	var choice: Array = PARTS["special"]["rec" if Settings.sfx_recorded else "syn"][0]
	return { "part": "special", "file": choice[0], "pitch": choice[1], "db": choice[2], "at": 0.0 }


static func _entry(part: String, pitch: float, db: float, at: float, weight: String = "normal") -> Dictionary:

	if not Settings.sfx_recorded:
		var head:= synth_head(part)
		if head != "":
			var file:= "%s%s_%s_%d.wav" % [SYNTH_HITS_DIR, head, weight if weight in WEIGHTS else "normal", VisualRng.rng.randi() % SYNTH_VARIANTS]
			return { "part": part, "file": file, "pitch": pitch * VisualRng.rng.randf_range(0.98, 1.02), "db": db - 2.0, "at": at }
	var choices: Array = PARTS[part]["rec" if Settings.sfx_recorded else "syn"]
	var choice: Array = choices[VisualRng.rng.randi() % choices.size()]
	return { "part": part, "file": choice[0], "pitch": choice[1] * pitch * VisualRng.rng.randf_range(0.96, 1.04), "db": choice[2] + db, "at": at }



static func synth_head(part: String) -> String:
	if part.begins_with("w_"):
		return part
	return SYNTH_SURFACES.get(part, "")



static func synth_paths() -> PackedStringArray:
	var paths: PackedStringArray = []
	var heads: Array = WEAPONS.map(func(weapon): return "w_" + weapon)
	for head in SYNTH_SURFACES.values():
		if head not in heads:
			heads.append(head)
	for head in heads:
		for weight in WEIGHTS:
			for v in SYNTH_VARIANTS:
				paths.append(SYNTH_DIR + "%s%s_%s_%d.wav" % [SYNTH_HITS_DIR, head, weight, v])
	return paths



static func path_of(file: String) -> String:
	return (RECORDED_DIR if file.ends_with(".ogg") else SYNTH_DIR) + file



static func all_paths() -> PackedStringArray:
	var paths: PackedStringArray = []
	for part in PARTS:
		for mode in ["rec", "syn"]:
			for choice in PARTS[part][mode]:
				var path:= path_of(choice[0])
				if path not in paths:
					paths.append(path)
	paths.append_array(synth_paths())
	return paths


static func stream_of(file: String) -> AudioStream:
	var path:= path_of(file)
	if not cache.has(path):
		cache[path] = load(path) if ResourceLoader.exists(path) else null
	return cache[path]





func play_plan(sounds: Array, delay: float = 0.0) -> void:
	var waits:= waits_of(sounds)
	var now:= Time.get_ticks_msec()
	for i in sounds.size():
		var wait: float = waits[i] + delay
		busy_until = maxi(busy_until, now + int((wait + 0.3) * 1000.0))
		if wait <= 0.005 or not is_inside_tree():
			_play_now(sounds[i])
		else:
			get_tree().create_timer(wait).timeout.connect(_play_now.bind(sounds[i]))




static func waits_of(sounds: Array) -> Array:
	var hit_start:= {}
	for sound in sounds:
		var hit: int = sound.get("hit", -1)
		if hit >= 0:
			hit_start[hit] = minf(hit_start.get(hit, INF), Effects.t(sound["at"]))
	var hits:= hit_start.keys()
	hits.sort()
	var shift:= {}
	var previous:= -INF
	for hit in hits:
		var start: float = maxf(hit_start[hit], previous + MIN_HIT_GAP)
		shift[hit] = start - hit_start[hit]
		previous = start
	var waits:= []
	for sound in sounds:
		waits.append(Effects.t(sound["at"]) + shift.get(sound.get("hit", -1), 0.0))
	return waits



func busy_left() -> float:
	return maxf((busy_until - Time.get_ticks_msec()) / 1000.0, 0.0)


func _play_now(sound: Dictionary) -> void:
	if not is_inside_tree() or players.is_empty():
		return
	var stream:= stream_of(sound["file"])
	if stream == null:
		return

	var key: String = sound.get("part", sound["file"])
	var now:= Time.get_ticks_msec()
	if now - int(last_played.get(key, -100000)) < int(MERGE_WINDOW * 1000.0):
		return
	last_played[key] = now
	Sfx.mark()

	var playing: Array = active.get(key, []).filter(func(one: AudioStreamPlayer):
		return is_instance_valid(one) and one.playing and one.get_meta("key", "") == key)
	while playing.size() >= SAME_LIMIT:
		playing.pop_front().stop()
	var player:= players[next_player]
	next_player = (next_player + 1) % players.size()
	player.stream = stream
	player.pitch_scale = clampf(sound["pitch"], 0.3, 3.0)
	player.volume_db = sound["db"]
	player.set_meta("key", key)
	player.play()
	playing.erase(player)
	playing.append(player)
	active[key] = playing





static func open_bench(host: Control, hover_sound: AudioStreamPlayer) -> Control:
	Sfx.play("open")
	var overlay:= ColorRect.new()
	overlay.name = "SoundBench"
	overlay.color = Color(0, 0, 0, 0.85)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 70
	host.add_child(overlay)
	var player:= HitSounds.new()
	overlay.add_child(player)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Color(0.6, 0.6, 0.7)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var columns:= HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	panel.add_child(columns)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	columns.add_child(box)

	var title_row:= HBoxContainer.new()
	box.add_child(title_row)
	var bench_title:= UI.make_label(L.t("sounds.compare_title"), 28)
	bench_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(bench_title)
	var note:= UI.make_label(L.t("sounds.compare_note"), 15)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 640
	note.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	box.add_child(note)
	var state:= { "weapon": WEAPONS[0], "weight": "normal", "hits": 1 }
	var rows:= [[L.t("sounds.weapon"), "weapon", WEAPONS, WEAPON_NAMES], [L.t("sounds.weight"), "weight", WEIGHTS, WEIGHT_NAMES],
		[L.t("sounds.hits"), "hits", [1, 2, 3, 5], { 1: L.t("sounds.hits_1"), 2: L.t("sounds.hits_2"), 3: L.t("sounds.hits_3"), 5: L.t("sounds.hits_5") }]]
	for row_info in rows:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		box.add_child(row)
		var label:= UI.make_label(row_info[0], 17)
		label.custom_minimum_size.x = 60
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_child(label)
		var group:= ButtonGroup.new()
		for value in row_info[2]:
			var button:= UI.make_button(L.shown(row_info[3][value]), hover_sound)
			button.name = "Bench_%s_%s" % [row_info[1], value]
			button.toggle_mode = true
			button.button_group = group
			button.add_theme_font_size_override("font_size", UI.fs(16))
			button.custom_minimum_size = Vector2(64, 36)
			button.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.35))
			button.set_pressed_no_signal(state[row_info[1]] == value)
			var key: String = row_info[1]
			button.toggled.connect(func(pressed: bool):
				if pressed:
					state[key] = value)
			row.add_child(button)
	var surface_row:= HFlowContainer.new()
	surface_row.add_theme_constant_override("h_separation", 6)
	surface_row.add_theme_constant_override("v_separation", 6)
	surface_row.custom_minimum_size.x = 640
	box.add_child(surface_row)
	for surface in SURFACES + ["special"]:
		var button:= UI.make_button("▶ " + L.shown(SURFACE_NAMES.get(surface, "sounds.special")), hover_sound)
		button.name = "BenchPlay_" + surface
		button.add_theme_font_size_override("font_size", UI.fs(16))
		button.custom_minimum_size = Vector2(0, 40)
		button.pressed.connect(func(): player.play_plan(bench_plan(state["weapon"], state["weight"], state["hits"], surface)))
		surface_row.add_child(button)

	var crowd_row:= HFlowContainer.new()
	crowd_row.name = "BenchCrowd"
	crowd_row.add_theme_constant_override("h_separation", 6)
	crowd_row.add_theme_constant_override("v_separation", 6)
	crowd_row.custom_minimum_size.x = 640
	box.add_child(crowd_row)
	for scene in CROWD_SCENES:
		var button:= UI.make_button("▶ " + L.t(CROWD_NAMES[scene]), hover_sound)
		button.name = "BenchCrowd_" + scene
		button.add_theme_font_size_override("font_size", UI.fs(16))
		button.custom_minimum_size = Vector2(0, 40)
		button.pressed.connect(func(): play_crowd(player, scene, state["weapon"], state["weight"]))
		crowd_row.add_child(button)
	add_source_row(box, hover_sound)
	var credit:= UI.make_label(L.t("sounds.credit"), 13)
	credit.add_theme_color_override("font_color", Color(0.65, 0.68, 0.75))
	box.add_child(credit)
	var close_button:= UI.make_button(L.t("sounds.close"), hover_sound)
	close_button.name = "BenchClose"
	close_button.custom_minimum_size = Vector2(160, 64)

	var track_before:= Music.current_track()
	columns.add_child(_bench_music_column(host, hover_sound))
	close_button.pressed.connect(func():
		Settings.save()
		if Music.current_track() != track_before:
			Music.play(host, track_before)
		overlay.queue_free())
	title_row.add_child(close_button)
	return overlay



static func _bench_music_column(host: Control, hover_sound: AudioStreamPlayer) -> VBoxContainer:
	var column:= VBoxContainer.new()
	column.name = "BenchMusic"
	column.add_theme_constant_override("separation", 8)
	column.add_child(UI.make_label(L.t("sounds.music"), 28))
	var note:= UI.make_label(L.t("sounds.music_note"), 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 300
	note.add_theme_color_override("font_color", Color(0.75, 0.8, 0.9))
	column.add_child(note)
	var scroll:= ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(320, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var list:= VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var group:= ButtonGroup.new()
	for track in Music.TRACKS:
		var text: String = "▶ " + Music.track_name(track)
		if Music.track_path(track) == "":
			text += L.t("sounds.no_track")
		var button:= UI.make_button(text, hover_sound)
		button.name = "BenchMusic_" + track
		button.toggle_mode = true
		button.button_group = group
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", UI.fs(15))
		button.custom_minimum_size = Vector2(0, 32)
		button.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.35))
		button.set_pressed_no_signal(Music.current_track() == track)
		button.pressed.connect(func(): Music.play(host, track))
		list.add_child(button)
	return column



static func bench_plan(weapon: String, weight: String, hits: int, surface: String) -> Array:
	var max_hp:= 100
	var amount: int = { "light": 8, "normal": 25, "heavy": 50 }[weight]
	if surface == "kill":
		return [_entry("w_" + weapon, 1.0, 0.0, 0.0, weight), _entry("flesh_" + weight, 1.0, 0.0, 0.0, weight), _entry("kill", 1.0, 0.0, 0.08)]
	if surface == "special":
		return plan(null, _bench_style(weapon), [{ "dealt": amount, "max_hp": max_hp }], { "special": true, "weapon": weapon })
	var results: Array = []
	for i in hits:
		var result:= { "dealt": 0, "blocked": 0, "absorbed": 0, "max_hp": max_hp }
		match surface:
			"block":
				result["blocked"] = amount
			"armor", "break":
				result["absorbed"] = amount
				result["armor_break"] = surface == "break"
			_:
				result["dealt"] = amount
				result["pierce"] = surface == "pierce"
				result["flinch"] = surface == "flinch"
		results.append(result)
	return plan(null, _bench_style(weapon), results, { "weapon": weapon })



const CROWD_SCENES:= ["together5", "combo4", "enemy_twice"]
const CROWD_NAMES:= { "together5": "sounds.crowd_names.together5", "combo4": "sounds.crowd_names.combo4", "enemy_twice": "sounds.crowd_names.enemy_twice" }

const SECOND_ACTION_GAP:= 0.25



static func crowd_plans(scene: String, weapon: String, weight: String) -> Array:
	var max_hp:= 100
	var amount: int = { "light": 8, "normal": 25, "heavy": 50 }[weight]
	var style:= _bench_style(weapon)
	match scene:
		"together5":
			var results: Array = []
			for i in 5:
				results.append({ "dealt": amount if i != 2 else 0, "blocked": 0 if i != 2 else amount, "absorbed": 0, "max_hp": max_hp })
			return [plan(null, style, results, { "together": true, "weapon": weapon })]
		"combo4":
			return [bench_plan(weapon, weight, 4, "flesh")]
		"enemy_twice":
			var first:= bench_plan(weapon, weight, 2, "flesh")
			return [first, bench_plan(weapon, weight, 1, "block")]
	return []



static func second_action_delay(first: Array) -> float:
	var waits:= waits_of(first)
	var last:= 0.0
	for wait in waits:
		last = maxf(last, wait)
	return last + maxf(Effects.t(SECOND_ACTION_GAP + 0.2), 0.25)



static func play_crowd(player: HitSounds, scene: String, weapon: String, weight: String) -> void:
	var plans:= crowd_plans(scene, weapon, weight)
	if plans.is_empty():
		return
	player.play_plan(plans[0])
	if plans.size() > 1:
		player.play_plan(plans[1], second_action_delay(plans[0]))


static func _bench_style(weapon: String) -> String:
	return Effects.SHOOT if weapon == "bow" else Effects.SLASH



static func add_source_row(box: Container, hover_sound: AudioStreamPlayer) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.name = "SfxSourceRow"
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var label:= UI.make_label(L.t("ui.options.sfx_source"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.custom_minimum_size.x = 190
	row.add_child(label)
	var group:= ButtonGroup.new()
	for entry in [[true, L.t("ui.options.sfx_recorded")], [false, L.t("ui.options.sfx_synth")]]:
		var button:= UI.make_button(entry[1], hover_sound)
		button.name = "SfxSource_" + ("recorded" if entry[0] else "synth")
		button.toggle_mode = true
		button.button_group = group
		button.custom_minimum_size = Vector2(100, 40)
		button.add_theme_font_size_override("font_size", UI.fs(18))
		button.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.35))
		button.add_theme_color_override("font_hover_pressed_color", Color(1.0, 0.85, 0.35))
		button.tooltip_text = L.t("ui.options.sfx_source_tip")
		button.set_pressed_no_signal(Settings.sfx_recorded == entry[0])
		var recorded: bool = entry[0]
		button.toggled.connect(func(pressed: bool):
			if pressed:
				Settings.sfx_recorded = recorded
				Settings.save())
		row.add_child(button)
	return row
