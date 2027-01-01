class_name WebKeep
extends RefCounted
# ブラウザ版で記録が消えるのを防ぐ（1/1。「3日ぶりに開いたら記録が消えていた」という知らせから）。
# 原因：Godot のブラウザ版は、保存のたびに「そのタブが持っているファイル一式」で保存場所（IndexedDB の /userfs）を丸ごと置きかえる。
#   開いたままの古いタブが動くと、あとから別のタブで遊んだ分が消える。itch.io では、ほかの Godot のゲームとも保存場所が同じなので、それでも消える。
# - 見張り：いちばん後に開いたタブだけが書ける（ほかのタブは画面を止め、書きこみも JavaScript の側で断る）。ほかのゲームのファイルには触らない。
# - 控え：記録と途中の遠征を、別の置き場所（localStorage）にも持つ。開いたときに、控えのほうが新しければ戻す。
#   新しいかどうかは、書くたびに増える番号（save_no）で比べる。

const FILES:= { "user://records2.dat": "mitr_keep_records", "user://savegame2.dat": "mitr_keep_save" }
const RECORDS:= "user://records2.dat"
const SAVE:= "user://savegame2.dat"
const WAIT:= 0.4

static var on:= false
static var stopped:= false
# 控えから、目に見えて減っていた記録を戻した（タイトルで知らせる）
static var restored:= false
static var numbers:= {}
static var dirty:= {}
# 試すとき用：ブラウザの代わりに使う置き場所
static var fake = null

const GUARD_JS:= """
(function() {
	try {
		if (window.__mitrTab) { return 1; }
		var id = String(Date.now()) + '_' + Math.random().toString(36).slice(2);
		window.localStorage.setItem('mitr_tab', id);
		if (window.localStorage.getItem('mitr_tab') !== id) { return 0; }
		window.__mitrTab = id;
		var home = '%s';
		var mine = function() { try { return window.localStorage.getItem('mitr_tab') === id; } catch (e) { return true; } };
		var ours = function(key) { key = String(key); return key === home || key.indexOf(home + '/') === 0 || home.indexOf(key + '/') === 0; };
		['put', 'delete'].forEach(function(name) {
			var real = IDBObjectStore.prototype[name];
			IDBObjectStore.prototype[name] = function() {
				if (this.name !== 'FILE_DATA' || this.transaction.db.name !== '/userfs') { return real.apply(this, arguments); }
				if (!mine()) { this.transaction.abort(); throw new Error('mercenary: opened in another tab'); }
				var key = name === 'put' ? arguments[1] : arguments[0];
				return ours(key) ? real.apply(this, arguments) : this.get(key);
			};
		});
		if (navigator.storage && navigator.storage.persist && !/Firefox/.test(navigator.userAgent)) { navigator.storage.persist().catch(function() {}); }
		return 1;
	} catch (e) { return 0; }
})()
"""


# いちばん始め（記録を読む前）に呼ぶ
static func start() -> void:
	if fake == null:
		if not OS.has_feature("web"):
			return
		var home:= OS.get_user_data_dir().replace("\\", "/").replace("'", "\\'")
		JavaScriptBridge.eval(GUARD_JS % home, true)
	on = true
	for path: String in FILES:
		_bring_back(path)


static func _bring_back(path: String) -> void:
	var local = Vault.read(path)
	var here: int = int(local.get("save_no", 0)) if local is Dictionary else -1
	var kept:= _kept(FILES[path])
	var there:= int(kept.get_slice("|", 0)) if kept != "" else -1
	numbers[path] = maxi(maxi(here, there), 0)
	# 控えが無い・手もとのほうが新しい・控えが「消した」印だけ：そのまま
	if there <= here or kept.get_slice_count("|") < 3:
		if there < here or kept == "":
			dirty[path] = true
		return
	var bytes:= Marshalls.base64_to_raw(kept.get_slice("|", 2)).decompress(int(kept.get_slice("|", 1)), FileAccess.COMPRESSION_DEFLATE)
	var value = bytes_to_var(bytes) if bytes.size() > 0 else null
	if not (value is Dictionary) or int(value.get("save_no", -1)) != there or (path == RECORDS and not Records.valid(value)):
		return
	# 途中の遠征を前より新しい物に戻すときは、古い戦闘の手の記録を使わない
	if path == SAVE:
		BattleSeed.clear()
	if not Vault.put(path, value, 1):
		return
	if path == RECORDS and (not (local is Dictionary) or int(local.get("runs", 0)) < int(value.get("runs", 0))):
		restored = true


# Vault.write から呼ぶ：番号を1つ進めて、控えを書く予定に入れる
static func stamp(path: String, value) -> void:
	if not on or not FILES.has(path) or not (value is Dictionary):
		return
	numbers[path] = maxi(int(numbers.get(path, 0)), int(value.get("save_no", 0))) + 1
	value["save_no"] = numbers[path]
	dirty[path] = true


# 遠征が終わって途中の記録を消した：控えには「消した」印だけを置く
static func gone(path: String) -> void:
	if not on or not FILES.has(path):
		return
	numbers[path] = int(numbers.get(path, 0)) + 1
	_keep(FILES[path], str(numbers[path]))
	dirty.erase(path)


static func flush() -> void:
	if not on or stopped:
		return
	for path: String in dirty.keys():
		var value = Vault.read(path)
		if value is Dictionary:
			var bytes:= var_to_bytes(value)
			_keep(FILES[path], "%d|%d|%s" % [int(value.get("save_no", 0)), bytes.size(), Marshalls.raw_to_base64(bytes.compress(FileAccess.COMPRESSION_DEFLATE))])
	dirty.clear()


# いちばん後に開いたタブか
static func mine() -> bool:
	if not on or fake != null:
		return true
	var answer = JavaScriptBridge.eval("(function() { try { return !window.__mitrTab || window.localStorage.getItem('mitr_tab') === window.__mitrTab ? 1 : 0; } catch (e) { return 1; } })()", true)
	return answer == null or int(answer) == 1


static func _kept(key: String) -> String:
	if fake != null:
		return String(fake.get(key, ""))
	var got = JavaScriptBridge.eval("(function() { try { return window.localStorage.getItem('%s') || ''; } catch (e) { return ''; } })()" % key, true)
	return String(got) if got != null else ""


static func _keep(key: String, text: String) -> void:
	if fake != null:
		fake[key] = text
		return
	JavaScriptBridge.eval("(function() { try { window.localStorage.setItem('%s', '%s'); } catch (e) {} })()" % [key, text], true)


# 別のタブで開かれた：こちらは止める
static func stop_screen(host: Node) -> void:
	stopped = true
	host.get_tree().paused = true
	var layer:= CanvasLayer.new()
	layer.name = "OtherTab"
	layer.layer = 200
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(layer)
	var back:= ColorRect.new()
	back.color = Color(0.05, 0.04, 0.04, 0.96)
	back.theme = UI.make_theme()
	layer.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center:= CenterContainer.new()
	back.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 26)
	center.add_child(box)
	var text:= UI.make_label(L.t("othertab.text"), 26)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(text)
	var button:= Button.new()
	button.text = L.t("othertab.here")
	button.custom_minimum_size = Vector2(360, 64)
	button.add_theme_font_size_override("font_size", 24)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(func(): JavaScriptBridge.eval("window.location.reload()", true))
	box.add_child(button)
