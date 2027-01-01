extends Node
# 記録の置き場所と、版の見張り（1/1。昔の exe「19」を開いて、新しい版の記録で遊んでいた人がいたため）。
# - 記録・途中の遠征は、前の版とは別の名前のファイルに置く。初めて開いたときに1度だけ、前の版の分を写す（元のファイルは触らない）。
#   こうすると、もう配った古い exe からは新しい記録が見えず、上書きもできない。
# - いちばん新しく開いた版を書いておき、それより古い版で開いたら、警告の画面を出す。
# project.godot の autoload のいちばん上に置く（ほかが記録を読む前に動くように）。

const MARK:= "user://moved_to_2.txt"
const NEWEST:= "user://newest_version.txt"
const MOVES:= {
	"user://records.dat": "user://records2.dat",
	"user://savegame.dat": "user://savegame2.dat",
	"user://battle_seed.dat": "user://battle_seed2.dat",
	"user://battle_moves.dat": "user://battle_moves2.dat",
}
const TAILS:= ["", ".bak1", ".bak2", ".bak3"]

static var allowed:= false


var web_wait:= 0.0


func _init() -> void:
	move_once()
	WebKeep.start()
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	set_process(WebKeep.on)


# ブラウザ版だけ：別のタブで開かれていないかを見張り、控えを書く
func _process(delta: float) -> void:
	if WebKeep.stopped:
		return
	web_wait += delta
	if web_wait < WebKeep.WAIT:
		return
	web_wait = 0.0
	if not WebKeep.mine():
		WebKeep.stop_screen(self)
		return
	WebKeep.flush()


# 前の版のファイルを、新しい名前へ1度だけ写す。写せなかったら、途中の物を消して、前の名前のまま使う（記録を失わないのが先）
static func move_once() -> bool:
	if FileAccess.file_exists(MARK):
		# 写した印はあるのに新しい記録が無い（ブラウザに消された）：前の版の記録が残っていれば、もう一度写す
		if Vault.fallbacks("user://records2.dat").is_empty():
			_copy("user://records.dat", "user://records2.dat", [])
		return true
	var made: Array = []
	for old: String in MOVES:
		var new: String = MOVES[old]
		for tail in TAILS:
			if not _copy(old + tail, new + tail, made):
				return _give_up(made)
		# 日付の付いた控え（records_run_….dat）も写す
		for dated in Vault.dated(old):
			var target: String = new.get_basename() + String(dated).trim_prefix(old.get_basename())
			if not _copy(dated, target, made):
				return _give_up(made)
	var mark:= FileAccess.open(MARK, FileAccess.WRITE)
	if mark == null:
		return _give_up(made)
	mark.store_string("ok")
	mark.close()
	return true


static func _copy(from: String, to: String, made: Array) -> bool:
	# もう新しい名前の物があれば、そちらを残す
	if not FileAccess.file_exists(from) or FileAccess.file_exists(to):
		return true
	made.append(to)
	var bytes:= FileAccess.get_file_as_bytes(from)
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(from), ProjectSettings.globalize_path(to)) != OK:
		return false
	return FileAccess.get_file_as_bytes(to) == bytes


static func _give_up(made: Array) -> bool:
	for path in made:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	Admin.NORMAL_PATHS = { "save": "user://savegame.dat", "seed": "user://battle_seed.dat", "moves": "user://battle_moves.dat", "records": "user://records.dat" }
	Records.path = "user://records.dat"
	SaveGame.path = "user://savegame.dat"
	BattleSeed.path = "user://battle_seed.dat"
	BattleSeed.moves_path = "user://battle_moves.dat"
	return false


# 版の名前を、比べられる数にする（T2.7・B2.10 → [2, 7]・[2, 10]）
static func number_of(version: String) -> Array:
	var digits:= version.strip_edges().lstrip("TBtbvV")
	var parts:= digits.split(".")
	return [int(parts[0]) if parts.size() > 0 else 0, int(parts[1]) if parts.size() > 1 else 0]


static func newest() -> String:
	return FileAccess.get_file_as_string(NEWEST).strip_edges() if FileAccess.file_exists(NEWEST) else ""


# 今の版が、前に開いた版より古いか
static func is_old(now: String, before: String) -> bool:
	if now == "" or before == "":
		return false
	var a:= number_of(now)
	var b:= number_of(before)
	return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1])


static func note_version() -> void:
	var now:= Transfer.game_version()
	if now == "" or now == newest() or is_old(now, newest()):
		return
	var file:= FileAccess.open(NEWEST, FileAccess.WRITE)
	if file != null:
		file.store_string(now)


# タイトルの始めに呼ぶ。古い版なら警告を出して true（タイトルは作らない）。「それでも開く」で on_go
static func guard(host: Control, on_go: Callable) -> bool:
	var now:= Transfer.game_version()
	if allowed or not is_old(now, newest()):
		note_version()
		return false
	var back:= ColorRect.new()
	back.name = "OldVersion"
	back.color = Color(0.05, 0.04, 0.04)
	back.z_index = 90
	host.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.theme = UI.make_theme()
	var center:= CenterContainer.new()
	back.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 22)
	center.add_child(box)
	var web:= OS.has_feature("web")
	for row in [[L.t("oldver.title", { "now": now }), 34, Color(1.0, 0.45, 0.35)], [L.t("oldver.web" if web else "oldver.text", { "newest": newest() }), 22, Color(0.95, 0.92, 0.85)]]:
		var label:= UI.make_label(row[0], row[1])
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color", row[2])
		box.add_child(label)
	var main:= Button.new()
	main.name = "OldVersionClose"
	main.text = L.t("oldver.reload" if web else "oldver.quit")
	main.custom_minimum_size = Vector2(360, 64)
	main.add_theme_font_size_override("font_size", 24)
	main.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	main.pressed.connect(func():
		if web:
			JavaScriptBridge.eval("window.location.reload(true)", true)
		else:
			host.get_tree().quit())
	box.add_child(main)
	var go:= Button.new()
	go.name = "OldVersionGo"
	go.text = L.t("oldver.go")
	go.custom_minimum_size = Vector2(360, 46)
	go.add_theme_font_size_override("font_size", 17)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func():
		allowed = true
		back.queue_free()
		on_go.call())
	box.add_child(go)
	return true
