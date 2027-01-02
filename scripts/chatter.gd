class_name Chatter
extends RefCounted









const MOODS:= ["cheerful", "quiet", "cynic", "timid", "brute", "pious", "precise", "greedy_soul"]

const TRAIT_MOODS:= {
	"drunk": "cheerful", "teamwork": "cheerful", "lonely": "cheerful",
	"lone": "quiet",
	"coward": "timid", "squeamish": "timid",
	"firebrand": "brute", "showoff": "brute",
	"careful": "precise",
	"greedy": "greedy_soul", "thrifty": "greedy_soul",
}
const TRAIT_WEIGHT:= 3

const REGULAR_MOODS:= {
	"ルイツ": "cheerful", "カール": "quiet", "ブルーノ": "greedy_soul", "ヴォルフ": "brute",
	"ゲオルク": "precise", "ニクラス": "timid", "フーゴ": "greedy_soul", "マティアス": "cynic",
	"アルノ": "pious", "トビアス": "brute", "クラウス": "cheerful", "ペーター": "precise",
	"ヤン": "timid", "ギュンター": "precise", "イーヴォ": "quiet", "エミール": "cynic",
}

const UNDEAD_MOOD:= "quiet"





const MERC_SCENES:= ["hired", "start", "attack", "kill", "held", "guard_broken", "broke_guard", "half", "dying", "ally_fall", "fall", "win", "promote", "camp", "wound", "moment"]
const MERC_RATES:= { "start": 40, "attack": 5, "kill": 25, "held": 15, "guard_broken": 25, "broke_guard": 20,
	"half": 50, "dying": 70, "ally_fall": 70, "fall": 100, "win": 50, "wound": 50, "moment": 100 }
const CAMP_PERCENT:= 20

const CAMP_PERCENTS:= [45, 30, 20, 20]

const ENEMY_SCENES:= ["start", "big", "ally_fall", "broke_guard", "guard_broken", "dying", "fall", "surrender", "last_one"]
const ENEMY_RATES:= { "start": 50, "big": 40, "ally_fall": 20, "broke_guard": 15, "guard_broken": 15, "dying": 30,
	"fall": 20, "surrender": 100, "last_one": 40 }

const ALWAYS:= ["fall", "surrender"]

const ANY_TURN:= ["win"]




const TALKERS:= { "human": "human", "black_banner": "human", "quest": "human", "bandit": "bandit", "north": "north", "cult": "cult", "kingdom": "kingdom" }

const MAGIC:= ["witch", "necromancer", "vampire"]

const BEASTS:= {
	"wolf": "wolf", "dire_wolf": "wolf", "white_wolf": "wolf", "old_wolf": "wolf", "wild_dog": "wolf", "gs_forest_wolf": "wolf", "grave_dog": "wolf",
	"boar": "boar", "resin_boar": "boar", "sow": "boar",
	"bison": "ox", "great_stag": "ox",
	"bear": "bear", "man_eater": "bear", "young_bear": "bear",
	"great_eagle": "bird", "raven": "bird", "old_raven": "bird", "snow_eagle": "bird",
	"giant_spider": "spider",
	"giant_toad": "toad", "toad_lord": "toad",
	"lynx": "cat", "lynx_leader": "cat",
	"badger": "badger",
}
const BEAST_SOUNDS:= { "wolf": 3, "boar": 2, "ox": 2, "bear": 2, "bird": 2, "spider": 2, "toad": 2, "cat": 2, "badger": 2 }
const BEAST_PERCENT:= 50

const UNDEAD_SOUNDS:= 3
const GHOSTS:= ["wraith", "wailing_woman", "hanged_ghost"]
const GHOST_WORDS:= 3
const GHOST_WORD_PERCENT:= 10

const GLYPH_FACTIONS:= ["greenskin"]
const GLYPH_KINS:= ["goblin", "orc"]
const BIG_GLYPH_TYPES:= ["troll"]

const GLYPH_COUNT:= 14
const GLYPH_PATH:= "res://images/glyphs/g%02d.png"

const GLYPH_LINES:= {
	"start": [[3, 9, 3, 12], [7, 1, 14, 5, 5]],
	"big": [[2, 11, 11], [6, 13, 2, 8, 1, 4]],
	"ally_fall": [[10, 4, 7], [14, 14, 3, 6]],
	"broke_guard": [[1, 8, 12, 8], [5, 2, 9]],
	"guard_broken": [[13, 6, 10], [4, 12, 4, 11, 2]],
	"dying": [[9, 10, 1, 7, 13], [8, 3, 6]],
	"fall": [[12, 5, 14], [11, 7, 9, 10]],
	"surrender": [[4, 4, 1, 13], [6, 2, 12]],
	"last_one": [[13, 1, 8, 3, 5], [10, 11, 6]],
}

const MERC_GLYPH_SCENES:= { "hired": "start", "start": "start", "promote": "start", "camp": "start", "win": "start",
	"attack": "big", "kill": "broke_guard", "held": "broke_guard", "broke_guard": "broke_guard",
	"guard_broken": "guard_broken", "half": "dying", "dying": "dying", "ally_fall": "ally_fall", "fall": "fall" }

const MIRROR_SCENES:= { "start": "start", "big": "attack", "ally_fall": "ally_fall", "broke_guard": "broke_guard",
	"guard_broken": "guard_broken", "dying": "dying", "fall": "fall" }




const LEVELS:= ["more", "normal", "less", "off"]

const LEVEL_RATE:= [220, 140, 50, 0]
const LEVEL_MERC_LIMIT:= [14, 8, 2, 0]
const LEVEL_ENEMY_LIMIT:= [8, 5, 1, 0]

const LEVEL_TURN_LIMIT:= [2, 1, 1, 0]

const STAGGER:= 0.4
const NORMAL:= 1




const SECONDS:= 1.2

const BUBBLE_WIDTH:= 220
const FONT_SIZE:= 14
const GLYPH_SIZE:= Vector2(13, 18)
const BIG_GLYPH_SIZE:= Vector2(20, 28)
const MERC_COLOR:= Color(1.0, 0.82, 0.35)
const ENEMY_COLOR:= Color(0.85, 0.4, 0.35)
const GLYPH_COLOR:= Color(0.78, 0.86, 0.55)
const PANEL_NAME:= "ChatterBubble"
const CAMP_NAME:= "CampMutter"
const CAMP_SECONDS:= 6.0




static var enabled:= true

static var rng:= RandomNumberGenerator.new()
static var _seeded:= false

static var host: Node = null
static var active:= false

static var said: Array = []

static var last_out: Array = []
static var turn:= 0
static var _side_turn:= { "merc": -1, "enemy": -1 }

static var _turn_said:= { "merc": 0, "enemy": 0 }

static var _attacked:= {}
static var _brink:= {}
static var _counts:= { "merc": 0, "enemy": 0 }
static var _merc_turns:= {}
static var _used:= {}
static var _half:= {}
static var _dying:= {}
static var _wound:= {}
static var _last_one:= false
static var _start_enemies:= 0


static func _rng() -> RandomNumberGenerator:
	if not _seeded:
		rng.randomize()
		_seeded = true
	return rng



static func seed_with(value: int) -> void:
	rng.seed = value
	_seeded = true


static func level() -> int:
	return clampi(Settings.battle_lines, 0, LEVELS.size() - 1)







static func mood_of(merc: Merc) -> String:
	if merc == null:
		return ""
	if merc.personality == "":
		merc.personality = decide(merc, name_roll(merc))
	return merc.personality



static func decide(merc: Merc, roll: float) -> String:
	if Notables.has(merc.notable):
		return ""
	if merc.undead or merc.kin == "skeleton":
		return UNDEAD_MOOD
	if REGULAR_MOODS.has(merc.display_name):
		return REGULAR_MOODS[merc.display_name]
	var weights:= {}
	for mood in MOODS:
		weights[mood] = 1
	for trait_id in merc.traits:
		if TRAIT_MOODS.has(trait_id):
			weights[TRAIT_MOODS[trait_id]] = TRAIT_WEIGHT
	var total:= 0
	for mood in MOODS:
		total += weights[mood]
	var at:= clampf(roll, 0.0, 0.999999) * total
	for mood in MOODS:
		at -= weights[mood]
		if at < 0.0:
			return mood
	return MOODS[MOODS.size() - 1]



static func name_roll(merc: Merc) -> float:
	var key:= "%s|%s|%d|%s" % [merc.display_name, String(merc.history.get("type_id", merc.type_id)), merc.look, ",".join(merc.traits)]
	return float(posmod(hash(key), 1000003)) / 1000003.0



static func mood_name(mood: String) -> String:
	return L.t("mood.%s.name" % mood) if mood != "" else ""


static func mood_tip(mood: String) -> String:
	return L.t("mood.%s.tip" % mood) if mood != "" else ""



static func word_chip(merc: Merc, font_size: int = 12) -> Control:
	var mood:= mood_of(merc)
	if mood == "":
		return null
	var word:= UI.make_label(mood_name(mood), font_size)
	word.name = "MoodWord"
	word.add_theme_color_override("font_color", Color(0.78, 0.78, 0.8))
	word.mouse_filter = Control.MOUSE_FILTER_STOP
	word.tooltip_text = L.t("mood.word_tip", { "name": mood_name(mood), "tip": mood_tip(mood) })
	return word



static func suffix(mood: String) -> String:
	return L.t("mood.suffix", { "name": mood_name(mood) }) if mood != "" else ""




static func _glyph_merc(merc: Merc) -> bool:
	return merc != null and merc.kin in GLYPH_KINS



static func _pick(keys: Array) -> String:
	var open: Array = keys.filter(func(key): return not _used.has(key))
	if open.is_empty():
		return ""
	var key: String = open[_rng().randi_range(0, open.size() - 1)]
	_used[key] = true
	return key


static func _merc_keys(mood: String, scene: String) -> Array:
	return ["lines.%s.%s.0" % [mood, scene], "lines.%s.%s.1" % [mood, scene]]


static func _glyph_keys(scene: String) -> Array:
	var keys:= []
	for i in GLYPH_LINES.get(scene, []).size():
		keys.append("glyph.%s.%d" % [scene, i])
	return keys



static func glyph_ids(key: String) -> Array:
	var parts:= key.split(".")
	if parts.size() != 3 or not GLYPH_LINES.has(parts[1]):
		return []
	return GLYPH_LINES[parts[1]][int(parts[2])]



static func voice_of(enemy: Enemy) -> String:
	if enemy == null or enemy.hostage:
		return ""

	if enemy.type_id == "albrecht":
		return ""
	if enemy.mirrored:
		return "mood"
	if enemy.type_id in MAGIC:
		return "magic"
	if BEASTS.has(enemy.type_id):
		return "beast"
	if enemy.type_id in GHOSTS:
		return "ghost"
	if enemy.type_id in BIG_GLYPH_TYPES:
		return "big_glyph"
	if enemy.faction in GLYPH_FACTIONS:
		return "glyph"
	if enemy.faction == "undead":
		return "undead"
	if TALKERS.has(enemy.faction):
		return "talk"
	return ""



static func _enemy_key(enemy: Enemy, scene: String) -> String:
	match voice_of(enemy):
		"talk":
			return _pick(["lines.foe.%s.%s.0" % [TALKERS[enemy.faction], scene], "lines.foe.%s.%s.1" % [TALKERS[enemy.faction], scene]])
		"magic":
			return _pick(["lines.magic.%s.%s" % [enemy.type_id, scene]]) if scene in ["start", "fall"] else ""
		"beast":
			var group: String = BEASTS[enemy.type_id]
			var keys:= []
			for i in BEAST_SOUNDS[group]:
				keys.append("lines.beast.%s.%d" % [group, i])
			return _pick(keys)
		"ghost":
			if _rng().randi_range(1, 100) <= GHOST_WORD_PERCENT:
				var words:= []
				for i in GHOST_WORDS:
					words.append("lines.ghost.%d" % i)
				var word:= _pick(words)
				if word != "":
					return word
			return _undead_key()
		"undead":
			return _undead_key()
		"glyph", "big_glyph":
			return _pick(_glyph_keys(scene))
		"mood":
			if not MIRROR_SCENES.has(scene):
				return ""
			return _pick(_merc_keys(String(enemy.get_meta("mood", UNDEAD_MOOD)), MIRROR_SCENES[scene]))
	return ""


static func _undead_key() -> String:
	var keys:= []
	for i in UNDEAD_SOUNDS:
		keys.append("lines.undead.%d" % i)
	return _pick(keys)





static func begin(battle: Node) -> void:
	host = battle
	active = true
	said = []
	turn = 0
	_side_turn = { "merc": -1, "enemy": -1 }
	_turn_said = { "merc": 0, "enemy": 0 }
	_attacked = {}
	_brink = {}
	_counts = { "merc": 0, "enemy": 0 }
	_merc_turns = {}
	_used = {}
	_half = {}
	_dying = {}
	_wound = {}
	_last_one = false
	Combatant.hit_watch = Chatter.on_hit

	for merc in battle.mercs:
		if merc.hp * 2 <= merc.max_hp:
			_half[merc] = true
		if merc.hp * 10 <= merc.max_hp * 3:
			_dying[merc] = true
		if merc.hp * 10 <= merc.max_hp:
			_brink[merc] = true
	_start_enemies = battle.enemies.size()



static func finish() -> void:
	active = false



static func new_turn(number: int) -> void:
	turn = number



static func _allowed(side: String, who: Combatant, scene: String, always: bool) -> bool:
	if not enabled or not active or LEVELS[level()] == "off":
		return false
	if always:
		return true
	var limit: int = LEVEL_MERC_LIMIT[level()] if side == "merc" else LEVEL_ENEMY_LIMIT[level()]
	if _counts[side] >= limit:
		return false
	if scene in ANY_TURN:
		return true
	if _side_turn[side] == turn and int(_turn_said[side]) >= LEVEL_TURN_LIMIT[level()]:
		return false
	if side == "merc" and turn > 0 and int(_merc_turns.get(who, -99)) == turn - 1:
		return false
	return true


static func _roll(percent: int) -> bool:
	var chance: int = percent * int(LEVEL_RATE[level()]) / 100
	return _rng().randi_range(1, 100) <= chance



static func merc_event(scene: String, merc: Merc) -> bool:
	if merc == null or merc.escort or not active:
		return false
	if merc.is_dead() and scene != "fall":
		return false

	var notable: bool = merc.notable in NotableScenes.IDS
	var notable_keys:= NotableScenes.say_keys(merc, scene)
	var glyph:= _glyph_merc(merc) and not notable
	var mood:= mood_of(merc)
	if notable:
		if notable_keys.is_empty() or notable_keys.all(func(one): return _used.has(one)):
			return false
	elif mood == "" and not glyph:
		return false
	if scene == "wound" and not notable:
		return false
	var always: bool = scene in ALWAYS
	if not _allowed("merc", merc, scene, always):
		return false
	if not always and not _roll(MERC_RATES.get(scene, 0)):
		return false
	var key:= ""
	if notable:
		key = _pick(notable_keys)
	elif glyph:
		key = _pick(_glyph_keys(MERC_GLYPH_SCENES[scene]))
	else:
		key = _pick(_merc_keys(mood, scene))
	if key == "":
		return false
	_record("merc", scene, merc, key)
	_show(merc, key, false, scene == "start", 0, _delay("merc"))
	return true



static func moment(merc: Merc) -> bool:
	if merc == null or merc.is_dead() or merc.escort or not active:
		return false
	var key:= NotableScenes.moment_key(merc)
	if key == "" or not L.has(key) or _used.has(key):
		return false
	if not _allowed("merc", merc, "moment", false):
		return false
	_used[key] = true
	_record("merc", "moment", merc, key)
	_show(merc, key, false, true, 0, _delay("merc"))
	return true



static var last_card_line:= ""
static func card_line(merc: Merc, key: String) -> void:
	if merc == null or not L.has(key):
		return
	last_card_line = key
	if not enabled or not active or LEVELS[level()] == "off":
		return
	_show(merc, key, false, false)



static func _notable(battle: Node, id: String) -> Merc:
	if battle == null or not is_instance_valid(battle):
		return null
	for merc in battle._living_mercs():
		if merc.notable == id and not merc.escort:
			return merc
	return null



static func _delay(side: String) -> float:
	return STAGGER * maxi(int(_turn_said[side]) - 1, 0) if _side_turn[side] == turn else 0.0



static func _talks(merc: Merc, scene: String = "") -> bool:
	if merc == null or merc.escort:
		return false
	if merc.notable in NotableScenes.IDS:
		return scene == "" or not NotableScenes.say_keys(merc, scene).is_empty()
	return mood_of(merc) != "" or _glyph_merc(merc)



static func _choose(mercs: Array, scene: String) -> Merc:
	var talkers: Array = mercs.filter(func(merc): return _talks(merc, scene))
	if talkers.is_empty():
		return null
	var named: Array = talkers.filter(func(merc): return merc.notable in NotableScenes.IDS)
	var pool: Array = named if not named.is_empty() else talkers
	return pool[_rng().randi_range(0, pool.size() - 1)]



static func enemy_event(scene: String, enemy: Enemy) -> bool:
	if enemy == null or not active:
		return false
	var voice:= voice_of(enemy)
	if voice == "":
		return false
	if voice == "magic" and scene not in ["start", "fall"]:
		return false
	var always: bool = scene in ALWAYS and (scene != "fall" or enemy.is_leader)
	if not _allowed("enemy", enemy, scene, always):
		return false
	var percent: int = ENEMY_RATES.get(scene, 0)
	if voice == "beast":
		percent = percent * BEAST_PERCENT / 100
	if not always and not _roll(percent):
		return false
	var key:= _enemy_key(enemy, scene)
	if key == "":
		return false
	_record("enemy", scene, enemy, key)
	_show(enemy, key, voice == "big_glyph", scene == "start", 0, _delay("enemy"))
	return true


static func _record(side: String, scene: String, who: Combatant, key: String) -> void:
	_counts[side] += 1
	if scene not in ANY_TURN:
		if _side_turn[side] != turn:
			_turn_said[side] = 0
		_side_turn[side] = turn
		_turn_said[side] = int(_turn_said[side]) + 1
	if side == "merc":
		_merc_turns[who] = turn
	said.append({ "side": side, "scene": scene, "who": who, "key": key, "turn": turn })



static func battle_start(battle: Node) -> void:
	if not active:
		return

	_start_moments(battle)
	var talker:= _choose(battle._living_mercs(), "start")
	if talker != null:
		merc_event("start", talker)
	var foes: Array = battle._living_enemies().filter(func(enemy): return not enemy.hostage)
	var leader: Enemy = null
	for enemy in foes:
		if enemy.is_leader:
			leader = enemy
			break
	if leader == null and not foes.is_empty():
		leader = foes[0]
	if leader != null:
		enemy_event("start", leader)



static func _start_moments(battle: Node) -> void:
	var foes: Array = battle._living_enemies().filter(func(enemy): return not enemy.hostage)
	var checks:= [
		["joachim", foes.any(func(enemy): return enemy.faction == "undead" or String(enemy.type_id).begins_with("skeleton"))],
		["gunhild", foes.any(func(enemy): return BEASTS.get(enemy.type_id, "") == "wolf")],
		["siegbert", foes.any(func(enemy): return "knight" in String(enemy.type_id))],
		["ilse", foes.any(func(enemy): return enemy.faction == "black_banner")],
		["heinz", foes.any(func(enemy): return enemy.is_leader)],
	]
	for check in checks:
		if check[1] and moment(_notable(battle, check[0])):
			return





static func on_card(user: Merc, card: CardData, target: Enemy) -> void:
	if not active or user == null or card == null or host == null or not is_instance_valid(host):
		return
	if card.damage > 0:
		var first: bool = not _attacked.has(user)
		_attacked[user] = true
		if first and user.notable == "reinhard":
			moment(user)
		elif first and user.tier == 1 and user.notable != "ottmar":
			moment(_notable(host, "ottmar"))
		if target != null and not target.is_dead():
			if user.notable == "ekkehard" and host._living_enemies().find(target) > 0:
				moment(user)
			elif user.notable == "gottfried" and target.is_leader:
				moment(user)
	if user.notable == "dorothea" and card.resource_path.get_file().get_basename() == "nb_low_song" \
		and host._living_enemies().any(func(enemy): return enemy.faction == "serpent"):
		moment(user)



static func enemy_action(enemy: Enemy, action: Dictionary) -> void:
	if not active:
		return
	if action.get("windup", false):
		_wound[enemy] = true
		return
	var hits: bool = action.has("damage") or action.has("damage_all")
	var big: bool = hits and _wound.has(enemy)
	_wound.erase(enemy)
	if action.has("damage_all") and enemy.is_leader:
		big = true
	if big:
		enemy_event("big", enemy)



static func on_hit(target: Combatant, block_before: int, armor_before: int, lost: int) -> void:
	if not active or host == null or not is_instance_valid(host):
		return
	if target is Merc:

		if host.acting_merc != null:
			return
		var foe: Enemy = host.acting_enemy

		if lost > 0 and lost * 10 >= target.max_hp * 3 and not target.is_dead():
			merc_event("wound", target)

		var front: Array = host._living_mercs()
		if not front.is_empty() and front[0] == target and target.notable != "foundling":
			moment(_notable(host, "foundling"))
		if lost <= 0 and target.last_blocked + target.last_absorbed > 0:
			merc_event("held", target)
		elif lost > 0 and block_before > 0:
			merc_event("guard_broken", target)
			if foe != null and not foe.is_dead():
				enemy_event("broke_guard", foe)
	elif target is Enemy:
		var broke: bool = (block_before > 0 and target.block <= 0) or (armor_before > 0 and target.armor <= 0)
		if broke:
			if host.acting_merc != null:
				merc_event("broke_guard", host.acting_merc)
			if not target.is_dead():
				enemy_event("guard_broken", target)



static func foes_down(battle: Node, fallen: Array) -> void:
	if not active or fallen.is_empty():
		return
	for enemy in fallen:
		enemy_event("fall", enemy)
	if battle.acting_merc != null and not battle.acting_merc.is_dead():
		merc_event("kill", battle.acting_merc)

	moment(_notable(battle, "glick"))
	var living: Array = battle._living_enemies().filter(func(enemy): return not enemy.hostage)
	if living.size() == 1 and not _last_one and _start_enemies > 1:
		_last_one = true
		enemy_event("last_one", living[0])
	elif not living.is_empty():
		enemy_event("ally_fall", living[_rng().randi_range(0, living.size() - 1)])



static func mercs_down(battle: Node, fallen: Array) -> void:
	if not active or fallen.is_empty():
		return
	for merc in fallen:
		merc_event("fall", merc)

	for pair in [["anselm", "abel"], ["abel", "anselm"]]:
		if fallen.any(func(merc): return merc.notable == pair[0]):
			moment(_notable(battle, pair[1]))
	moment(_notable(battle, "lutz"))
	var talker:= _choose(battle._living_mercs(), "ally_fall")
	if talker != null:
		merc_event("ally_fall", talker)



static func check_hp(battle: Node) -> void:
	if not active:
		return
	for merc in battle._living_mercs():
		if merc.escort:
			continue
		if not _brink.has(merc) and merc.hp * 10 <= merc.max_hp:
			_brink[merc] = true

			moment(_notable(battle, "margarete"))
		if not _dying.has(merc) and merc.hp * 10 <= merc.max_hp * 3:
			_dying[merc] = true
			_half[merc] = true
			merc_event("dying", merc)

			moment(_notable(battle, "bruno"))
		elif not _half.has(merc) and merc.hp * 2 <= merc.max_hp:
			_half[merc] = true
			merc_event("half", merc)
	for enemy in battle._living_enemies():
		if not _dying.has(enemy) and enemy.hp * 10 <= enemy.max_hp * 3:
			_dying[enemy] = true
			enemy_event("dying", enemy)



static func won(battle: Node) -> void:
	if not active:
		return

	var wenzel:= _notable(battle, "wenzel")
	var wenzel_key:= NotableScenes.moment_key(wenzel)
	if wenzel != null and not _used.has(wenzel_key) and _allowed("merc", wenzel, "win", false):
		_used[wenzel_key] = true
		_record("merc", "win", wenzel, wenzel_key)
		_show(wenzel, wenzel_key, false, false)
		return
	var talker:= _choose(battle._living_mercs(), "win")
	if talker != null:
		merc_event("win", talker)



static func surrendered(enemy: Enemy) -> void:
	enemy_event("surrender", enemy)





static func make_content(key: String, big: bool) -> Control:
	if key.begins_with("glyph."):
		var row:= HBoxContainer.new()
		row.name = "Glyphs"
		row.add_theme_constant_override("separation", 1 if not big else 2)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for id in glyph_ids(key):
			var glyph:= TextureRect.new()
			glyph.texture = load(GLYPH_PATH % int(id))
			glyph.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			glyph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			glyph.custom_minimum_size = BIG_GLYPH_SIZE if big else GLYPH_SIZE
			glyph.modulate = GLYPH_COLOR if not big else GLYPH_COLOR.darkened(0.15)
			glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(glyph)
		return row

	var text:= Notables.rename_in(L.t(key))
	var label:= UI.make_label(text, FONT_SIZE)
	label.name = "Words"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var font: Font = label.get_theme_font("font")
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(FONT_SIZE)).x + 4.0 if font != null else BUBBLE_WIDTH
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = minf(width, BUBBLE_WIDTH)
	return label



static func make_bubble(key: String, big: bool, color: Color) -> PanelContainer:
	var panel:= PanelContainer.new()
	panel.name = PANEL_NAME
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 30
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.07, 0.09, 0.9)
	style.border_color = color
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 3
	style.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel", style)
	panel.add_child(make_content(key, big))
	return panel



static func _hushed() -> bool:
	if host == null or not is_instance_valid(host):
		return true
	var intro = host.get("boss_intro")
	if intro != null and is_instance_valid(intro) and intro.is_inside_tree():
		return true
	var swallow = host.get("swallow_layer")
	return swallow != null and is_instance_valid(swallow)




const TOP_BAR:= 74.0


static func bubble_spot(rect: Rect2, bubble_size: Vector2, screen: Vector2) -> Vector2:
	return Vector2(
		clampf(rect.get_center().x - bubble_size.x / 2.0, 4.0, screen.x - bubble_size.x - 4.0),
		# 名前の下、頭の上の端に重ねる（名前や予告の数字にかぶせない）
		clampf(rect.position.y + 4.0, TOP_BAR, screen.y - bubble_size.y - 4.0))


static func _show(who: Combatant, key: String, big: bool, wait_for_intro: bool, tries: int = 0, delay: float = 0.0) -> void:
	if not Effects.enabled or host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return

	if delay > 0.0:
		host.get_tree().create_timer(delay).timeout.connect(func(): _show(who, key, big, wait_for_intro, tries))
		return
	if _hushed():

		if wait_for_intro and tries < 60 and host.is_inside_tree():
			host.get_tree().create_timer(0.3).timeout.connect(func(): _show(who, key, big, true, tries + 1))
		return
	var view: Control = null
	if who is Merc:
		if host.merc_views.has(who):
			view = host.merc_views[who]
	else:
		var index: int = host.enemies.find(who)
		if index >= 0 and index < host.enemy_views.size():
			view = host.enemy_views[index]

	if view == null or not is_instance_valid(view):
		return
	var layer: Control = host.fx if host.get("fx") != null and is_instance_valid(host.fx) else host
	var bubble:= make_bubble(key, big, MERC_COLOR if who is Merc else ENEMY_COLOR)
	layer.add_child(bubble)
	bubble.reset_size()
	# 絵の段（名前より下）に合わせる。無ければ体の枠
	var body: Control = view.get("body") if view.get("body") != null else view
	if view.get("art_zone") != null and is_instance_valid(view.art_zone):
		body = view.art_zone



	bubble.set_meta("speaker_view", view)
	bubble.modulate.a = 0.0
	var tree:= host.get_tree()
	var state:= { "placed": false, "frames": 0 }
	var follow:= func():
		if not is_instance_valid(bubble) or bubble.is_queued_for_deletion():
			return
		if not is_instance_valid(view) or not is_instance_valid(body) or (state["placed"] and not view.is_visible_in_tree()):
			bubble.queue_free()
			return
		state["frames"] += 1
		var rect: Rect2 = body.get_global_rect()

		if state["frames"] < 2 or not view.is_visible_in_tree() or rect.size.x < 4.0 or rect.size.y < 4.0 or rect.position.length() < 1.0:
			if state["frames"] > 180:
				bubble.queue_free()
			return
		bubble.global_position = bubble_spot(rect, bubble.size, host.size if host.size.x > 0 else Vector2(1280, 720))
		# 遠征の戦闘では、頭上の数字を隠さないよう、胸のあたりに出す
		if host.has_method("one_bar") and host.one_bar():
			bubble.global_position.y = rect.position.y + rect.size.y * 0.55
		if not state["placed"]:
			state["placed"] = true
			var tween:= bubble.create_tween()
			tween.tween_property(bubble, "modulate:a", 1.0, 0.12)
			tween.tween_interval(SECONDS)
			tween.tween_property(bubble, "modulate:a", 0.0, 0.3)
			tween.tween_callback(bubble.queue_free)
	tree.process_frame.connect(follow)
	bubble.tree_exiting.connect(func():
		if tree.process_frame.is_connected(follow):
			tree.process_frame.disconnect(follow))






static func say_out(where: Control, merc: Merc, scene: String) -> String:
	if not enabled or merc == null or Settings.skip_merc_lines or Notables.has(merc.notable):
		return ""
	var key:= ""
	if _glyph_merc(merc):
		var keys:= _glyph_keys(MERC_GLYPH_SCENES[scene])
		key = keys[_rng().randi_range(0, keys.size() - 1)]
	else:
		var mood:= mood_of(merc)
		if mood == "":
			return ""
		var keys:= _merc_keys(mood, scene)
		key = keys[_rng().randi_range(0, keys.size() - 1)]
	last_out = [merc.display_name, key]
	if key.begins_with("glyph."):

		Notables.say(where, merc.image, merc.called(), " ")
		_fill_glyph_panel(where, key)
	else:
		Notables.say(where, merc.image, merc.called(), L.t(key))
	return key



static func _fill_glyph_panel(where: Control, key: String) -> void:
	if where == null or not is_instance_valid(where):
		return
	for i in range(where.get_child_count() - 1, -1, -1):
		var child:= where.get_child(i)
		if String(child.name).begins_with(Notables.PANEL_NAME) and child.get_child_count() > 0:
			var column: Node = child.get_child(0).get_child(child.get_child(0).get_child_count() - 1)
			if column.get_child_count() >= 2:
				column.get_child(1).queue_free()
				column.add_child(make_content(key, false))
			return





static func _place_mutter(box: Control, anchor) -> void:
	var at:= Vector2(12, 640)
	var view: Vector2 = box.get_viewport_rect().size if box.is_inside_tree() else Vector2(1280, 720)
	if anchor != null and is_instance_valid(anchor) and (anchor as Control).get_global_rect().size.y > 1.0:
		at = (anchor as Control).get_global_rect().position
		# 新しい画面では下の帯を隠しているので、左上の金に重なっていた。傭兵の欄のすぐ上に出す
		if not (anchor as Control).is_visible_in_tree() or at.y < view.y / 2.0:
			at = Vector2(40, view.y - 151.0)
	box.global_position = Vector2(clampf(at.x, 12.0, maxf(view.x - box.size.x - 4.0, 12.0)), clampf(at.y - box.size.y - 2.0, 0.0, view.y - box.size.y - 2.0))



static func _overlay_open(where: Control) -> bool:
	for child in where.get_children():

		if child is ColorRect and not (String(child.name) in ["RestBoard", "Background"]) and (child as ColorRect).visible and (child as ColorRect).mouse_filter == Control.MOUSE_FILTER_STOP and (child as ColorRect).size.x >= 1000.0:
			return true
	return false


# 野営の画面では、団の並びを出しているときだけ（装備・仕込みの一覧に重なるため）
static func _camp_on_party(host: Control) -> bool:
	var view = host.get("party_view")
	return view == null or not is_instance_valid(view) or not (view as Control).is_visible_in_tree() or String(view.mode) == "party"


static func camp_mutter(where: Control, anchor: Control, party: Array) -> String:
	if not enabled or Settings.skip_merc_lines:
		return ""

	var talkers: Array = party.filter(func(merc): return not merc.is_dead() and (NotableScenes.has_monologue(merc) or mood_of(merc) != "" or _glyph_merc(merc)))
	if talkers.is_empty() or _rng().randi_range(1, 100) > CAMP_PERCENTS[level()]:
		return ""
	var named: Array = talkers.filter(func(merc): return NotableScenes.has_monologue(merc))
	var pool: Array = named if not named.is_empty() and _rng().randi_range(0, 1) == 0 else talkers
	var merc: Merc = pool[_rng().randi_range(0, pool.size() - 1)]
	var key:= ""
	if NotableScenes.has_monologue(merc):
		var keys:= NotableScenes.monologue_keys(merc)
		key = keys[_rng().randi_range(0, keys.size() - 1)]
	elif _glyph_merc(merc):
		var keys:= _glyph_keys("start")
		key = keys[_rng().randi_range(0, keys.size() - 1)]
	else:
		var keys:= _merc_keys(mood_of(merc), "camp")
		key = keys[_rng().randi_range(0, keys.size() - 1)]
	last_out = [merc.display_name, key]
	if where == null or not where.is_inside_tree() or not Effects.enabled:
		return key
	var box:= HBoxContainer.new()
	box.name = CAMP_NAME
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 6)
	box.z_index = 20
	var who:= UI.make_label(L.t("mood.camp_speaker", { "name": merc.called() }), 13)
	who.add_theme_color_override("font_color", MERC_COLOR)
	who.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	who.add_theme_constant_override("outline_size", 4)
	who.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(who)
	var words:= make_content(key, false)
	if words is Label:
		UI.style_flavor(words, 13)
		words.custom_minimum_size.x = 0
		words.autowrap_mode = TextServer.AUTOWRAP_OFF
		words.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
		words.add_theme_constant_override("outline_size", 4)
	box.add_child(words)
	where.add_child(box)
	box.reset_size()
	_place_mutter(box, anchor)


	var box_ref: WeakRef = weakref(box)
	var anchor_ref: WeakRef = weakref(anchor) if anchor != null else null
	var tree:= where.get_tree()
	var left:= { "frames": 6 }
	var again:= func():
		var shown: Control = box_ref.get_ref()
		if shown != null:
			_place_mutter(shown, anchor_ref.get_ref() if anchor_ref != null else null)
		left["frames"] -= 1
	for n in left["frames"]:
		tree.create_timer(0.05 * (n + 1)).timeout.connect(again)

	var where_ref: WeakRef = weakref(where)
	var hide_under:= func():
		var shown: Control = box_ref.get_ref()
		var host: Control = where_ref.get_ref()
		if shown != null and host != null:
			shown.visible = not _overlay_open(host) and _camp_on_party(host)
	tree.process_frame.connect(hide_under)
	box.tree_exiting.connect(func():
		if tree.process_frame.is_connected(hide_under):
			tree.process_frame.disconnect(hide_under))
	var tween:= box.create_tween()
	tween.tween_interval(CAMP_SECONDS)
	tween.tween_property(box, "modulate:a", 0.0, 0.8)
	tween.tween_callback(box.queue_free)
	return key
