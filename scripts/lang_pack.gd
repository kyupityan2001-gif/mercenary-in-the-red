class_name LangPack
extends RefCounted

# 韓国語・中国語の字と文章は、ブラウザ版では本体に入れず、その言葉を選んだときに読み込む。
# 追加の塊（lang_ko.pck など）は index.pck と同じ場所に置く（tools/build_lang_packs.gd で作る）。
# PC 版やエディタでは本体に入っているので、何もしない。

const PACKS:= { "ko": "lang_ko", "zh": "lang_zh" }
# 塊の中身を確かめる手がかり（読み込めていれば、この表がある）。
const MARK:= "res://lang/%s/ui.csv"
# 塊ごとの印（中身から作った短い文字列）。古い塊を使わないように、読み込む名前に付ける。
const STAMPS_PATH:= "res://lang_packs.cfg"

static var failed:= {}


static func needed(code: String) -> bool:
	return PACKS.has(code)


static func ready(code: String) -> bool:
	return not needed(code) or FileAccess.file_exists(MARK % code)


static func _stamp(code: String) -> String:
	var cfg:= ConfigFile.new()
	if cfg.load(STAMPS_PATH) != OK:
		return ""
	return String(cfg.get_value("stamps", code, ""))


static func _cache_path(code: String) -> String:
	return "user://%s-%s.pck" % [PACKS[code], _stamp(code)]


# 手元にある塊を読み込む（ダウンロードはしない）。読めたら true。
static func try_local(code: String) -> bool:
	if ready(code):
		return true
	var places: Array = [_cache_path(code)]
	if not OS.has_feature("web"):
		places.append(OS.get_executable_path().get_base_dir().path_join(PACKS[code] + ".pck"))
	for path in places:
		if FileAccess.file_exists(path) and ProjectSettings.load_resource_pack(path):
			if ready(code):
				_after_load()
				return true
	return false


# 塊を用意する（手元に無ければブラウザ版ではダウンロードする）。用意できたら true。
static func ensure(code: String, host: Node) -> bool:
	if try_local(code):
		return true
	if not OS.has_feature("web"):
		failed[code] = true
		return false
	var file:= "%s.pck?v=%s" % [PACKS[code], _stamp(code)]
	var url = JavaScriptBridge.eval("new URL('%s', window.location.href).href" % file, true)
	if not url is String:
		failed[code] = true
		return false
	var request:= HTTPRequest.new()
	request.use_threads = false
	host.add_child(request)
	if request.request(url) != OK:
		request.queue_free()
		failed[code] = true
		return false
	# ブラウザ版では download_file に書かれないことがあるので、受け取った中身を自分で書く。
	var result: Array = await request.request_completed
	request.queue_free()
	var body: PackedByteArray = result[3]
	if int(result[0]) != HTTPRequest.RESULT_SUCCESS or int(result[1]) != 200 or body.is_empty():
		push_warning("LangPack %s: result=%d http=%d size=%d" % [code, int(result[0]), int(result[1]), body.size()])
		failed[code] = true
		return false
	_drop_old(code)
	var out:= FileAccess.open(_cache_path(code), FileAccess.WRITE)
	if out == null:
		push_warning("LangPack %s: 書けなかった %s" % [code, _cache_path(code)])
		failed[code] = true
		return false
	out.store_buffer(body)
	out.close()
	var ok:= try_local(code)
	if not ok:
		push_warning("LangPack %s: 読み込めなかった" % code)
		failed[code] = true
	return ok


# 前の版の塊を消す（ブラウザの保存場所を食わないように）。
static func _drop_old(code: String) -> void:
	var keep:= _cache_path(code).get_file()
	for name in DirAccess.get_files_at("user://"):
		if name.begins_with(PACKS[code] + "-") and name.ends_with(".pck") and name != keep:
			DirAccess.remove_absolute("user://" + name)


# 読み込み中の幕（全画面。押しても下に届かない）。
static func make_cover(host: Node, text: String) -> Control:
	var cover:= ColorRect.new()
	cover.name = "LangPackCover"
	cover.color = Color(0.04, 0.04, 0.06, 0.92)
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.z_index = 4000
	var label:= UI.make_label(text, 24)
	label.name = "Text"
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cover.add_child(label)
	host.add_child(cover)
	return cover


# 言葉を切り替えるとき。読み込みのあいだ幕を出し、読めなかったらそう書いて少し待つ。
static func ensure_with_cover(code: String, host: Node) -> bool:
	if ready(code):
		return true
	var cover:= make_cover(host, L.t("lang.loading"))
	var ok: bool = await ensure(code, host)
	if not is_instance_valid(cover):
		return ok
	if ok:
		cover.queue_free()
		return true
	(cover.get_node("Text") as Label).text = L.t("lang.load_failed")
	await host.get_tree().create_timer(2.0).timeout
	if is_instance_valid(cover):
		cover.queue_free()
	failed.erase(code)
	_reset_language_buttons(host)
	return false


# 切り替えられなかったとき、言葉のボタンの押された印を今の言葉に戻す。
static func _reset_language_buttons(host: Node) -> void:
	if not is_instance_valid(host):
		return
	for code in L.LANGS:
		for button in host.find_children("Language_" + code, "Button", true, false):
			(button as Button).set_pressed_no_signal(code == L.lang)


static func _after_load() -> void:
	L.reload_tables()
	UI.lang_fonts_loaded()
