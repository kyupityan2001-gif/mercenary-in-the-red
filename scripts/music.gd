class_name Music
extends Node









const DIR:= "res://music/"




const TRACKS:= ["title", "camp", "battle", "boss", "clear",
	"map_1", "map_2", "map_3", "camp_2", "camp_3", "town", "rest", "event", "event_rare",
	"battle_human", "battle_bandit", "battle_beast", "battle_north", "battle_greenskin", "battle_undead", "battle_cult",
	"boss_black_banner", "boss_black_banner_final", "boss_green_tide", "boss_green_tide_final",
	"boss_dead_march", "boss_dead_march_final", "boss_dragon", "boss_dragon_final",

	"map_4", "camp_4", "battle_kingdom",
	"true_kingdom", "true_mirror", "true_serpent", "true_belly", "defeat"]

const TRACK_NAMES:= {
	"title": "music.track_names.title", "camp": "music.track_names.camp", "battle": "music.track_names.battle", "boss": "music.track_names.boss", "clear": "music.track_names.clear",
	"map_1": "music.track_names.map_1", "map_2": "music.track_names.map_2", "map_3": "music.track_names.map_3",
	"camp_2": "music.track_names.camp_2", "camp_3": "music.track_names.camp_3", "town": "music.track_names.town", "rest": "music.track_names.rest",
	"event": "music.track_names.event", "event_rare": "music.track_names.event_rare",
	"battle_human": "music.track_names.battle_human", "battle_bandit": "music.track_names.battle_bandit", "battle_beast": "music.track_names.battle_beast",
	"battle_north": "music.track_names.battle_north", "battle_greenskin": "music.track_names.battle_greenskin", "battle_undead": "music.track_names.battle_undead", "battle_cult": "music.track_names.battle_cult",
	"boss_black_banner": "music.track_names.boss_black_banner", "boss_black_banner_final": "music.track_names.boss_black_banner_final",
	"boss_green_tide": "music.track_names.boss_green_tide", "boss_green_tide_final": "music.track_names.boss_green_tide_final",
	"boss_dead_march": "music.track_names.boss_dead_march", "boss_dead_march_final": "music.track_names.boss_dead_march_final",
	"boss_dragon": "music.track_names.boss_dragon", "boss_dragon_final": "music.track_names.boss_dragon_final",
	"true_kingdom": "music.track_names.true_kingdom", "true_mirror": "music.track_names.true_mirror", "true_serpent": "music.track_names.true_serpent", "true_belly": "music.track_names.true_belly",
	"defeat": "music.track_names.defeat",
	"map_4": "music.track_names.map_4", "camp_4": "music.track_names.camp_4", "battle_kingdom": "music.track_names.battle_kingdom",
}


const FALLBACKS:= {
	"map_1": "camp", "map_2": "map_1", "map_3": "map_2", "camp_2": "camp", "camp_3": "camp_2",
	"town": "camp", "rest": "camp", "event": "camp", "event_rare": "event",
	"true_kingdom": "boss", "true_mirror": "boss", "true_serpent": "boss", "true_belly": "true_serpent",

	"map_4": "map_3", "camp_4": "camp_3", "battle_kingdom": "true_kingdom",
}

const SERPENT_TRACKS:= ["true_serpent", "true_belly"]
const EXTENSIONS:= ["ogg", "mp3", "wav"]

const FADE:= 1.0
const SILENT_DB:= -50.0

const DUCK_DB:= -16.0
const DUCK_SECONDS:= 2.5


static var instance: Music


var current:= ""

var current_path:= ""

var players: Array[AudioStreamPlayer] = []
var active:= 0
var fades: Array = [null, null]



static func track_path(track: String) -> String:
	for extension in EXTENSIONS:
		var path:= "%s%s.%s" % [DIR, track, extension]
		if ResourceLoader.exists(path):
			return path
	return ""




static func play_path(track: String) -> String:
	var candidate:= track
	for i in 8:
		if candidate == "":
			return ""
		var path:= track_path(candidate)
		if path != "":
			return path
		candidate = _fallback(candidate)
	return ""



static func _fallback(track: String) -> String:
	if FALLBACKS.has(track):
		return FALLBACKS[track]
	if track.begins_with("boss_") and track.ends_with("_final"):
		return track.trim_suffix("_final")
	if track.begins_with("boss_"):
		return "boss"
	if track.begins_with("battle_"):
		return "battle"
	return ""








static func for_battle(contract: Dictionary) -> String:
	var gate: String = contract.get("gate", "")
	if gate == "serpent":
		return "true_belly" if contract.get("belly", false) else "true_serpent"
	if gate != "":
		return "true_" + gate

	if contract.has("endless"):
		return "true_kingdom"
	var boss: String = contract.get("boss", "")
	if boss in ["van", "mid", "final"]:
		var track:= "boss_" + Run.calamity

		return track + "_final" if boss == "final" else track
	if contract.has("leader") or boss != "":
		return "boss"
	var faction: String = contract.get("faction", "")
	return "battle_" + faction if faction != "" else "battle"





static func for_camp(kind: String = "camp") -> String:
	if Run.act >= TrueCalamity.ACT:
		return "camp_4"
	if kind == "town" or kind == "rest":
		return kind
	return ["camp", "camp_2", "camp_3"][clampi(Run.act, 0, 2)]



static func for_map() -> String:
	if Run.act >= TrueCalamity.ACT:
		return "map_4"
	return "map_%d" % (clampi(Run.act, 0, 2) + 1)



static func for_event(rare: bool = false) -> String:
	return "event_rare" if rare else "event"



static func for_event_id(event_id: String) -> String:
	var info: Dictionary = Events.EVENTS.get(event_id, {})
	return for_event(info.get("jackpot", false) or info.get("big", false))



static func play(from: Node, track: String) -> void:
	var music:= _node(from)
	if music != null:
		music.switch_to(track)



static func duck(from: Node) -> void:
	var music:= _node(from)
	if music != null and music.is_inside_tree():
		var player:= music.players[music.active]
		var tween:= music.create_tween()
		tween.tween_property(player, "volume_db", DUCK_DB, 0.2)
		tween.tween_interval(DUCK_SECONDS)
		tween.tween_property(player, "volume_db", 0.0, 0.6)




static func track_name(track: String) -> String:

	if track in SERPENT_TRACKS and not Records.serpent_met():
		return L.t("calamity.unknown_name")
	return L.t(TRACK_NAMES[track]) if TRACK_NAMES.has(track) else track


static func current_track() -> String:
	return instance.current if is_instance_valid(instance) else ""


static func _node(from: Node) -> Music:
	if is_instance_valid(instance):
		return instance
	if from == null or not from.is_inside_tree():
		return null
	instance = Music.new()
	instance.name = "Music"
	from.get_tree().root.add_child.call_deferred(instance)
	return instance


func _init() -> void:
	Settings.ensure_buses()
	for i in 2:
		var player:= AudioStreamPlayer.new()
		player.bus = Settings.MUSIC_BUS
		player.volume_db = SILENT_DB
		add_child(player)
		players.append(player)


func _ready() -> void:

	var wanted:= current
	current = ""
	switch_to(wanted)



func switch_to(track: String) -> void:
	if not is_inside_tree():
		current = track
		return
	if track == current:
		return
	current = track
	var path:= play_path(track)
	if path != "" and path == current_path and players[active].playing:
		return
	current_path = path
	_fade(active, SILENT_DB, true)
	if path == "":
		return
	active = 1 - active
	var player:= players[active]
	player.stream = _looping(load(path))
	player.volume_db = SILENT_DB
	player.play()
	_fade(active, 0.0, false)





static func loop_frames(stream: AudioStreamWAV) -> int:
	return roundi(stream.get_length() * stream.mix_rate)



func _looping(stream: AudioStream) -> AudioStream:
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = loop_frames(stream)
	elif stream != null and "loop" in stream:
		stream.loop = true
	return stream


func _fade(index: int, to_db: float, stop_after: bool) -> void:
	if fades[index] != null and fades[index].is_valid():
		fades[index].kill()
	var tween:= create_tween()
	tween.tween_property(players[index], "volume_db", to_db, FADE)
	if stop_after:
		tween.tween_callback(players[index].stop)
	fades[index] = tween
