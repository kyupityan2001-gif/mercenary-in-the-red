class_name Admin
extends RefCounted
# 管理者モード（試作の画面を試すためのモード。開発者モードと同じ）。状態はこのクラスの1か所（Admin.on）で持つ。
# キー入力（test1115）は、オートロード AdminInput（admin_input.gd）が受けてここを切り替える。
# - タイトル画面で半角の「test1115」を続けて打つか、タイトル右下の版の表示を 1秒以内の間隔で 5回押すと切り替わる。
# - 切り替えは保存しない。ブラウザを更新する（起動し直す）と通常モードに戻る。
# - 管理者モードのあいだは、セーブ・戦闘の記録・団の記録を別のファイルに書く（通常のセーブには触らない）。
# - 数値は data/ui2/ui_config.json から読む（コードに直書きしない）。


const CODE:= "test1115"
const CONFIG_PATH:= "res://data/ui2/ui_config.json"
const TAP_COUNT:= 5
const TAP_GAP_MS:= 1000

# 通常モードと管理者モードのファイルの置き場所
# 写せなかったときは、save_home.gd が前の名前に戻す
static var NORMAL_PATHS:= {
	"save": "user://savegame2.dat",
	"seed": "user://battle_seed2.dat",
	"moves": "user://battle_moves2.dat",
	"records": "user://records2.dat",
}
const ADMIN_PATHS:= {
	"save": "user://admin_savegame.dat",
	"seed": "user://admin_battle_seed.dat",
	"moves": "user://admin_battle_moves.dat",
	"records": "user://admin_records.dat",
}

static var on:= false
static var _taps:= 0
static var _tap_at:= -100000
static var _json_cache:= {}


# 設定（ui_config.json）を「tavern.menu.x」のような点つなぎの名前で読む。
static func cfg(dotted: String, fallback: Variant = null) -> Variant:
	var value: Variant = json(CONFIG_PATH)
	for part in dotted.split("."):
		if value is Dictionary and (value as Dictionary).has(part):
			value = value[part]
		elif value is Array and part.is_valid_int() and int(part) < (value as Array).size():
			value = value[int(part)]
		else:
			return fallback
	# JSON の数は小数になるので、整数のものは整数にして返す（「150.0金」とならないように）
	if value is float and is_equal_approx(value, roundf(value)):
		return int(value)
	return value


static func json(path: String) -> Variant:
	if _json_cache.has(path):
		return _json_cache[path]
	var parsed: Variant = null
	var file:= FileAccess.open(path, FileAccess.READ)
	if file != null:
		parsed = JSON.parse_string(file.get_as_text())
	if parsed == null:
		push_warning("Admin: could not read %s" % path)
		parsed = {}
	parsed = _whole_numbers(parsed)
	_json_cache[path] = parsed
	return parsed


static func _whole_numbers(value: Variant) -> Variant:
	if value is float and is_equal_approx(value, roundf(value)):
		return int(value)
	if value is Array:
		return (value as Array).map(func(one): return _whole_numbers(one))
	if value is Dictionary:
		var out:= {}
		for key in value:
			out[key] = _whole_numbers(value[key])
		return out
	return value


# 新しい画面（酒場・賭け試合・団長の日誌など、ui2）を使うか。管理者モードのときと、ベータ版（版の名前が B で始まる）では
# 管理者モードに入らなくても使う（ui_config の beta.new_ui_for_all）。管理者のコマンドや試し用の物は、これまでどおり管理者モードだけ
static func new_ui() -> bool:
	# オプションで「旧UI」にしたときは、新しい画面を使わない
	if Settings.old_ui:
		return false
	return on or ((String(ProjectSettings.get_setting("application/config/version", "")).begins_with("B") or Transfer.is_v2()) and bool(cfg("beta.new_ui_for_all", true)))


static func toggle() -> void:
	set_on(not on)


# 管理者モードと開発者モードは同じもの（T1.6 から）。片方を切り替えると、もう片方も切り替わる。
# 開発者モードの「すべて開放」は管理者用の団の記録だけにかかり、通常の記録には触らない。
static var syncing:= false


static func set_on(value: bool) -> void:
	if value == on:
		return
	syncing = true
	if not value:
		_dev(false)
	on = value
	_use_paths(ADMIN_PATHS if on else NORMAL_PATHS)
	if value:
		_dev(true)
	syncing = false


static func _dev(value: bool) -> void:
	Dev.unlock_tester()
	if Settings.dev_mode != value:
		Dev.set_mode(value)


static func _use_paths(paths: Dictionary) -> void:
	# 管理者用の団の記録がまだ無ければ、通常の記録を写して始める（開放の状態などをそろえるため）
	if paths == ADMIN_PATHS and not FileAccess.file_exists(paths["records"]) and FileAccess.file_exists(NORMAL_PATHS["records"]):
		DirAccess.copy_absolute(NORMAL_PATHS["records"], paths["records"])
	SaveGame.path = paths["save"]
	BattleSeed.path = paths["seed"]
	BattleSeed.moves_path = paths["moves"]
	Records.path = paths["records"]
	Records.load_records()


# タイトル画面の版の表示を押したとき（title.gd から呼ぶ）。5回続けて押すと切り替わる。
static func tap_version(tree: SceneTree) -> bool:
	var now:= Time.get_ticks_msec()
	_taps = _taps + 1 if now - _tap_at <= TAP_GAP_MS else 1
	_tap_at = now
	if _taps < TAP_COUNT:
		return false
	_taps = 0
	switch_on_title(tree)
	return true


static func on_title(tree: SceneTree) -> bool:
	var scene:= tree.current_scene
	return scene != null and scene.scene_file_path == UI.TITLE_SCENE


static func switch_on_title(tree: SceneTree) -> void:
	toggle()
	Sfx.play("tab")
	# タイトル画面を作り直して、見た目を切り替える
	tree.change_scene_to_file.call_deferred(UI.TITLE_SCENE)
