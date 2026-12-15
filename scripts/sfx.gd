class_name Sfx
extends Node










const SOUNDS:= {

	"click": ["ui_click", -9.0, 1.0],

	"tab": ["ui_tab", -8.0, 1.0],

	"open": ["ui_open", -7.0, 1.0],
	"close": ["ui_close", -8.0, 1.0],

	"deny": ["ui_deny", -5.0, 1.0],

	"buy": ["ui_coin", -4.0, 1.0],
	"sell": ["ui_coin", -4.0, 1.15],

	"equip": ["ui_equip", -4.0, 1.0],
	"unequip": ["ui_equip", -6.0, 0.82],

	"fit": ["ui_fit", -4.0, 1.0],

	"hire": ["ui_hire", -4.0, 1.0],
	"dismiss": ["ui_dismiss", -5.0, 1.0],

	"merit": ["ui_merit", -6.0, 1.0],
	"promote": ["promote", -2.0, 1.0],

	"swap": ["fx_card", -1.0, 0.8],
	"reroll": ["fx_card", -1.0, 1.1],

	"heal": ["ui_heal", -5.0, 1.0],
	"rest": ["ui_heal", -3.0, 0.85],

	"prune": ["ui_prune", -5.0, 1.0],

	"chest": ["ui_chest", -3.0, 1.0],
	"supply": ["ui_supply", -5.0, 1.0],
	"supply_rare": ["ui_supply", -3.0, 1.2],

	"choice": ["ui_choice", -5.0, 1.0],

	"select": ["ui_select", -8.0, 1.0],
	"march": ["ui_march", -4.0, 1.0],

	"toggle_on": ["ui_toggle", -7.0, 1.0],
	"toggle_off": ["ui_toggle", -8.0, 0.8],

	"reveal": ["ui_reveal", -3.0, 1.0],

	"anvil": ["ui_anvil", -4.0, 1.0],
	"anvil_last": ["ui_anvil_last", -3.0, 1.0],
	"forge_done": ["ui_forge_done", -3.0, 1.0],
	"forge_fanfare": ["ui_forge_fanfare", -2.0, 1.0],

	"bell": ["ui_bell", -3.0, 1.0],
	"applause": ["ui_applause", -4.0, 1.0],
	"honor_fanfare": ["ui_honor_fanfare", -2.0, 1.0],
	"flip": ["ui_flip", -4.0, 1.0],

	# 賭け試合
	"bet_coins": ["ui_bet_coins", -3.0, 1.0],
	"bet_win": ["ui_bet_win", -2.0, 1.0],
	"bet_lose": ["defeat", -5.0, 1.0],
	"bet_hurt": ["hurt", -5.0, 0.9],
}

const CLICK_YIELD_MS:= 60

static var _node: Sfx = null

static var enabled:= true


var players:= {}

var last_played:= {}

var last_other:= -100000

var pending: Array = []


func _init() -> void:
	name = "Sfx"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	for id in pending:
		_play_now(id)
	pending.clear()



static func play(id: String) -> void:
	if not enabled or not SOUNDS.has(id):
		return
	var node:= _shared()
	if node == null:
		return
	if id != "click":
		node.last_other = Time.get_ticks_msec()
	if not node.is_inside_tree():
		node.pending.append(id)
		return
	if id == "click":

		var asked:= Time.get_ticks_msec()
		node.get_tree().create_timer(CLICK_YIELD_MS / 1000.0, true).timeout.connect(func():
			if is_instance_valid(node) and node.last_other < asked:
				node._play_now("click"))
		return
	node._play_now(id)



static func mark() -> void:
	if _node != null and is_instance_valid(_node):
		_node.last_other = Time.get_ticks_msec()




static func attach(button: BaseButton) -> void:
	if button.has_meta("sfx_attached"):
		return
	button.set_meta("sfx_attached", true)
	button.pressed.connect(func():
		if not button.get_meta("no_click", false):
			play("click"))
	button.gui_input.connect(func(event: InputEvent):
		if button.disabled and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
		and not button.get_meta("no_click", false):
			play("deny"))


static func _shared() -> Sfx:
	if _node != null and is_instance_valid(_node):
		return _node
	var tree:= Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	_node = Sfx.new()
	tree.root.add_child.call_deferred(_node)
	return _node


func _play_now(id: String) -> void:
	var entry: Array = SOUNDS[id]
	var key: String = entry[0]

	var now:= Time.get_ticks_msec()
	if now - int(last_played.get(key, -100000)) < int(HitSounds.MERGE_WINDOW * 1000.0):
		return
	last_played[key] = now
	var player: AudioStreamPlayer = players.get(key)
	if player == null:
		var path:= "res://sounds/%s.wav" % key
		if not ResourceLoader.exists(path):
			return
		player = AudioStreamPlayer.new()
		player.stream = load(path)

		player.max_polyphony = HitSounds.SAME_LIMIT
		player.bus = Settings.SFX_BUS
		add_child(player)
		players[key] = player
	player.volume_db = entry[1]
	player.pitch_scale = entry[2]
	player.play()



static func play_later(id: String, seconds: float) -> void:
	var node:= _shared()
	if node == null or not enabled:
		return
	var tree:= Engine.get_main_loop() as SceneTree
	tree.create_timer(seconds, true).timeout.connect(func(): play(id))
