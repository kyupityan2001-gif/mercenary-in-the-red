class_name AdminMode
extends RefCounted

# 管理者モード（試作の新要素を出すためのモード）。
# 管理者モードかどうかは、ここの `on` だけで管理する。新要素はすべて AdminMode.on を見て出し分ける。
# static var なので、ゲームを再起動（ブラウザを更新）すると必ず通常モード（false）に戻る。

const SECRET:= "test1115"

const TAPS_NEEDED:= 5

const TAP_GAP_MSEC:= 1000

static var on:= false

static var _typed:= 0

static var _taps:= 0

static var _last_tap_msec:= -100000


# 通常モードと管理者モードで、セーブのファイルを分ける。
const PATHS:= {
	"save": ["user://savegame.dat", "user://admin_savegame.dat"],
	"records": ["user://records.dat", "user://admin_records.dat"],
	"seed": ["user://battle_seed.dat", "user://admin_battle_seed.dat"],
}


static func toggle() -> void:
	set_on(not on)


static func set_on(value: bool) -> void:
	if value == on:
		return
	on = value
	var index:= 1 if on else 0
	SaveGame.path = PATHS["save"][index]
	Records.path = PATHS["records"][index]
	BattleSeed.path = PATHS["seed"][index]

	Records.data = {}
	AdminMeta.data = {}


# タイトル画面で、半角の文字が 1つ打たれたら呼ぶ。「test1115」を打ち終えたら true。
# 途中で違う文字を打ったら、最初からやり直し。
static func feed_char(text: String) -> bool:
	if text.length() != 1:
		return false
	if text == SECRET[_typed]:
		_typed += 1
	else:
		_typed = 1 if text == SECRET[0] else 0
	if _typed >= SECRET.length():
		_typed = 0
		return true
	return false


# バージョン表示がタップされたら呼ぶ。前のタップから 1秒以内なら「連続」。5回連続で true。
static func feed_tap() -> bool:
	var now:= Time.get_ticks_msec()
	if now - _last_tap_msec <= TAP_GAP_MSEC:
		_taps += 1
	else:
		_taps = 1
	_last_tap_msec = now
	if _taps >= TAPS_NEEDED:
		_taps = 0
		_last_tap_msec = -100000
		return true
	return false
