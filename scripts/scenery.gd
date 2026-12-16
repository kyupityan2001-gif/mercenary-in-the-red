class_name Scenery
extends RefCounted










const DIR:= "res://images/backgrounds/"

const FACTIONS:= ["human", "bandit", "north", "cult", "beast", "greenskin", "undead"]


const BORROWED_FACTIONS:= { "quest": "human", "ruin": "cult" }

const FALLBACK_FACTION:= "human"

const CALAMITIES:= ["black_banner", "green_tide", "dead_march", "dragon"]

const GATES:= { "kingdom": "gate_kingdom", "mirror": "gate_mirror", "serpent": "gate_serpent" }

const SEASONAL_SCREENS:= ["camp", "town", "rest", "event"]
const PLAIN_SCREENS:= {
	"shop": "shop", "chest": "chest", "map": "map", "title": "title",
	"setup": "interior", "codex": "interior", "records": "interior", "interior": "interior",
	"end_clear": "end_clear", "end_wipe": "end_wipe",
}

const THAWED_TITLE:= "bg_title_thaw"

const BELLY:= "bg_serpent_belly"
const BELLY_PULSE_SECONDS:= 1.6

const SERPENT_LAIR:= "bg_serpent_lair"

const NODE_NAME:= "Scenery"

const FADE_TIME:= 0.3


static var enabled:= true



static func season(act: int = -1) -> int:
	if act < 0:
		act = Run.act
	return clampi(act, 0, 2) + 1



static func for_battle(contract: Dictionary, act: int = -1) -> String:
	if act < 0:
		act = Run.act
	if contract.get("belly", false):
		return BELLY
	var gate:= String(contract.get("gate", ""))
	if gate != "":

		if gate == "serpent" and exists(SERPENT_LAIR):
			return SERPENT_LAIR
		return "bg_" + String(GATES.get(gate, "gate_kingdom"))
	var boss:= String(contract.get("boss", ""))
	if boss in ["van", "mid", "final"]:
		return "bg_boss_%s_%d" % [Run.calamity, season(act)]
	var faction:= String(contract.get("faction", ""))

	if faction == "kingdom" or act >= 3:
		return "bg_gate_kingdom"
	if faction == "serpent":
		return "bg_gate_serpent"
	if faction == "mirror":
		return "bg_gate_mirror"

	if faction in ["black_banner", "dragon"]:
		return "bg_boss_%s_%d" % [faction, season(act)]
	faction = String(BORROWED_FACTIONS.get(faction, faction))
	var id:= "bg_battle_%s_%d" % [faction, season(act)]
	if not exists(id):
		id = "bg_battle_%s_%d" % [FALLBACK_FACTION, season(act)]
	return id



static func for_screen(kind: String, act: int = -1) -> String:

	if kind == "title" and Records.serpent_calms() > 0 and exists(THAWED_TITLE):
		return THAWED_TITLE
	if kind in SEASONAL_SCREENS:
		return "bg_%s_%d" % [kind, season(act)]
	return "bg_" + String(PLAIN_SCREENS.get(kind, kind))


static func path_of(id: String) -> String:
	return DIR + id + ".png"




const EAST_RANGE_DIR:= "res://images/scenery/"
static func east_range(act: int) -> Texture2D:
	var file:= "%seast_range_%d.png" % [EAST_RANGE_DIR, clampi(act, 0, 3) + 1]
	if not enabled or not ResourceLoader.exists(file):
		return null
	return load(file) as Texture2D


static func exists(id: String) -> bool:
	return id != "" and ResourceLoader.exists(path_of(id))



static func texture(id: String) -> Texture2D:
	if not enabled or not exists(id):
		return null
	return load(path_of(id)) as Texture2D



static func make_picture(id: String) -> TextureRect:
	var tex:= texture(id)
	if tex == null:
		return null
	var picture:= TextureRect.new()
	picture.name = NODE_NAME
	picture.texture = tex
	picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.set_meta("scenery", id)
	return picture




static func dress(back: ColorRect, id: String) -> void:
	var picture:= make_picture(id)
	if picture == null:
		return
	back.add_child(picture)
	back.move_child(picture, 0)
	if not moving():
		return
	picture.modulate.a = 0.0
	var tween:= picture.create_tween()
	tween.tween_property(picture, "modulate:a", 1.0, FADE_TIME)
	if id == BELLY:

		var beat:= picture.create_tween().set_loops()
		beat.tween_property(picture, "self_modulate", Color(0.84, 0.8, 0.82), BELLY_PULSE_SECONDS).set_trans(Tween.TRANS_SINE)
		beat.tween_property(picture, "self_modulate", Color(1, 1, 1), BELLY_PULSE_SECONDS).set_trans(Tween.TRANS_SINE)
	var fall:= make_weather(weather(id))
	if fall != null:
		back.add_child(fall)
		back.move_child(fall, picture.get_index() + 1)



static func moving() -> bool:
	return Effects.enabled and Settings.background_motion and not Settings.light_mode




static func weather(id: String) -> String:
	if id.begins_with("bg_boss_dragon"):
		return "ash"
	if id.ends_with("_2") or id.ends_with("_3"):
		return "snow"
	return ""



const WEATHER:= {
	"snow": [70, Color(1, 1, 1, 0.5), 26.0, 52.0, 0.14, 0.36, 0.25],
	"ash": [55, Color(0.82, 0.74, 0.68, 0.45), 14.0, 34.0, 0.12, 0.3, -0.35],
}
const WEATHER_NODE:= "Weather"
static var _dot: Texture2D



static func make_weather(kind: String) -> CPUParticles2D:
	if not WEATHER.has(kind):
		return null
	var info: Array = WEATHER[kind]
	var fall:= CPUParticles2D.new()
	fall.name = WEATHER_NODE
	fall.amount = info[0]
	fall.lifetime = 30.0

	fall.preprocess = 30.0
	fall.texture = _dot_texture()
	fall.position = Vector2(640, -16)
	fall.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fall.emission_rect_extents = Vector2(760, 4)
	fall.direction = Vector2(info[6], 1.0).normalized()
	fall.spread = 12.0
	fall.gravity = Vector2.ZERO
	fall.initial_velocity_min = info[2]
	fall.initial_velocity_max = info[3]
	fall.scale_amount_min = info[4]
	fall.scale_amount_max = info[5]
	fall.color = info[1]

	if kind == "ash":
		var ramp:= Gradient.new()
		ramp.set_color(0, Color(1.0, 0.55, 0.25, 0.7))
		ramp.set_color(1, Color(1, 1, 1, 1))
		fall.color_initial_ramp = ramp
	return fall



static func _dot_texture() -> Texture2D:
	if _dot == null:
		var ramp:= Gradient.new()
		ramp.set_color(0, Color(1, 1, 1, 1))
		ramp.set_color(1, Color(1, 1, 1, 0))
		var dot:= GradientTexture2D.new()
		dot.gradient = ramp
		dot.fill = GradientTexture2D.FILL_RADIAL
		dot.fill_from = Vector2(0.5, 0.5)
		dot.fill_to = Vector2(1.0, 0.5)
		dot.width = 16
		dot.height = 16
		_dot = dot
	return _dot



static func current(back: Control) -> String:
	if back == null:
		return ""
	var picture:= back.get_node_or_null(NODE_NAME)
	return String(picture.get_meta("scenery", "")) if picture != null else ""



static func swap(back: ColorRect, id: String) -> void:
	if back == null or current(back) == id:
		return
	var old:= back.get_node_or_null(NODE_NAME)
	var picture:= make_picture(id)
	if old != null:
		old.name = NODE_NAME + "Old"
	if picture != null:
		back.add_child(picture)
		back.move_child(picture, 0 if old == null else old.get_index() + 1)
	if old == null:
		return
	if picture != null and Effects.enabled and back.is_inside_tree():
		picture.modulate.a = 0.0
		var tween:= back.create_tween()
		tween.tween_property(picture, "modulate:a", 1.0, FADE_TIME)
		tween.tween_callback(old.queue_free)
	else:
		old.queue_free()



static func all_ids() -> PackedStringArray:
	var ids: PackedStringArray = []
	for act in 3:
		for faction in FACTIONS:
			ids.append(for_battle({ "faction": faction }, act))
		for calamity in CALAMITIES:
			ids.append("bg_boss_%s_%d" % [calamity, season(act)])
		for kind in SEASONAL_SCREENS:
			ids.append(for_screen(kind, act))
	for gate in GATES:
		ids.append("bg_" + String(GATES[gate]))
	for kind in PLAIN_SCREENS:
		var id:= for_screen(kind)
		if id not in ids:
			ids.append(id)
	return ids
