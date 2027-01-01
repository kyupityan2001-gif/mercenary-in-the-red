class_name StorageCheck
extends RefCounted
# スマホで記録が消える問題への対策（ブラウザ版だけ）。
# 対策1: 記録が残らない開き方（アプリ内ブラウザ・プライベートモード・保存の制限）なら、タイトル画面の上に注意の帯を出す。
#   - 帯は閉じられるが、起動のたびにまた出す。遊んでいる最中は出さない（タイトル画面と、遠征に出る直前の一度だけ）。
#   - 判定は外れても困らない形にする（間違って出ても「Safariで開いて」と言うだけで、遊ぶのは止めない）。
# 対策2: スマホのブラウザでは、遠征の終わりに「引き継ぎコードをコピー」の案内を出す（ブラウザの外に控えを残してもらう）。
#   - コピーしてから遠征3回のあいだは出さない。記録が残らない開き方なら、野営地に着いたときにも出す（1遠征に1回まで）。
# 試すとき: ブラウザ版のアドレスの末尾に ?storagewarn を付けると、帯と案内を必ず出す。

# itch.io のゲームページ（埋め込まれたページのアドレスではない）
const PAGE_URL:= "https://evinmo.itch.io/mercenary-in-the-red"
const PROBE_PATH:= "user://_probe.txt"
const IN_APP_MARKS:= ["Twitter", "Line/", "FBAN", "FBAV", "Instagram", "TikTok", "musical_ly"]
const QUIET_RUNS:= 3

static var checked:= false
static var not_persistent:= false
static var probe_lost:= false
static var in_app:= false
static var force:= false
static var shown_before_departure:= false
# 遠征が終わって、まだ案内を出していない（タイトル画面に戻ったときに出す）
static var nudge_pending:= false
# 野営地の案内を出した遠征（遠征回数で見分ける）
static var camp_nudged_run:= -1


static func check() -> void:
	if checked:
		return
	checked = true
	if not OS.has_feature("web"):
		return
	not_persistent = not OS.is_userfs_persistent()
	var agent = JavaScriptBridge.eval("navigator.userAgent", true)
	var agent_text:= String(agent) if agent != null else ""
	for mark in IN_APP_MARKS:
		if agent_text.contains(mark):
			in_app = true
	var search = JavaScriptBridge.eval("window.location.search", true)
	if search != null and String(search).contains("storagewarn"):
		force = true
	# 試しの書き込み: 前回の起動の値が読めたか。ブラウザの localStorage に「前に起動した」印を残し、
	# 印があるのに user:// の試しのファイルが無ければ、前回の記録が残らなかったとみなす（初回は判定しない）。
	var before = JavaScriptBridge.eval("""
		(function() {
			try {
				var v = window.localStorage.getItem('mitr_probe');
				window.localStorage.setItem('mitr_probe', String(Date.now()));
				return v === null ? '' : v;
			} catch (e) { return 'blocked'; }
		})()
	""", true)
	var before_text:= String(before) if before != null else ""
	var had_file:= FileAccess.file_exists(PROBE_PATH)
	if before_text == "blocked" or (before_text != "" and not had_file):
		probe_lost = true
	var now:= str(Time.get_unix_time_from_system())
	var file:= FileAccess.open(PROBE_PATH, FileAccess.WRITE)
	if file == null:
		probe_lost = true
	else:
		file.store_string(now)
		file.close()
		if FileAccess.get_file_as_string(PROBE_PATH) != now:
			probe_lost = true


# 記録が残らない（かもしれない）開き方か
static func unsafe() -> bool:
	check()
	return force or not_persistent or probe_lost or in_app


static func phone() -> bool:
	return force or Settings.force_touch or OS.has_feature("web_ios") or OS.has_feature("web_android")


# ---------------------------------------------------------------- 対策1: 注意の帯

static func banner(host: Control) -> CanvasLayer:
	if not unsafe() or host == null or not is_instance_valid(host):
		return null
	var layer:= CanvasLayer.new()
	layer.name = "StorageBanner"
	layer.layer = 50
	host.add_child(layer)
	var bar:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.45, 0.12, 0.08, 0.96)
	style.border_color = Color(1.0, 0.75, 0.4)
	style.border_width_bottom = 2
	style.set_content_margin_all(8)
	style.content_margin_left = 16
	style.content_margin_right = 12
	bar.add_theme_stylebox_override("panel", style)
	bar.theme = UI.make_theme()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	layer.add_child(bar)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	bar.add_child(row)
	var text:= UI.make_label(L.t("storage.banner"), 18)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var copy:= _button(L.t("storage.copy_url"), null)
	copy.name = "CopyUrl"
	copy.pressed.connect(func():
		# ブラウザ版のクリップボードは、押した瞬間の処理の中でしか書けない
		if Transfer.copy_text(PAGE_URL, false):
			copy.text = L.t("storage.copied_url"))
	row.add_child(copy)
	var close:= _button("✕", null)
	close.name = "Close"
	close.custom_minimum_size.x = 64
	close.pressed.connect(layer.queue_free)
	row.add_child(close)
	return layer


# 遠征に出る直前（出自を選ぶ画面）に一度だけ
static func banner_before_departure(host: Control) -> void:
	if shown_before_departure:
		return
	shown_before_departure = true
	banner(host)


# ---------------------------------------------------------------- 対策2: 引き継ぎコードをコピーする案内

static func _quiet() -> bool:
	if Daily.using:
		return true
	var runs:= int(Records.data.get("runs", 0))
	return Settings.transfer_copied_runs >= 0 and runs - Settings.transfer_copied_runs < QUIET_RUNS


# 遠征が終わったとき（勝っても負けても）。出せなければ、タイトル画面に戻ったときに出す。
static func after_run(host: Node) -> void:
	if not phone() or _quiet():
		nudge_pending = false
		return
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		nudge_pending = true
		return
	nudge_pending = false
	nudge(host)


static func at_title(host: Node) -> void:
	if nudge_pending:
		after_run(host)


# 記録が残らない開き方なら、野営地に着いたときにも（1遠征に1回まで）
static func at_camp(host: Node) -> void:
	if not unsafe() or not phone() or _quiet():
		return
	var runs:= int(Records.data.get("runs", 0))
	if camp_nudged_run == runs:
		return
	camp_nudged_run = runs
	nudge(host)


static func nudge(host: Node) -> CanvasLayer:
	var layer:= CanvasLayer.new()
	layer.name = "TransferNudge"
	layer.layer = 60
	host.add_child(layer)
	var holder:= MarginContainer.new()
	holder.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	holder.anchor_left = 0.5
	holder.anchor_right = 0.5
	holder.anchor_top = 1.0
	holder.anchor_bottom = 1.0
	holder.grow_horizontal = Control.GROW_DIRECTION_BOTH
	holder.grow_vertical = Control.GROW_DIRECTION_BEGIN
	holder.add_theme_constant_override("margin_bottom", 24)
	holder.theme = UI.make_theme()
	layer.add_child(holder)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.11, 0.086, 0.97)
	style.border_color = Color(1.0, 0.8, 0.4)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	holder.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 640
	panel.add_child(box)
	var text:= UI.make_label(L.t("storage.nudge"), 18)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(text)
	var status:= UI.make_label("", 16)
	status.name = "Status"
	status.add_theme_color_override("font_color", Color(0.55, 0.9, 0.55))
	status.hide()
	box.add_child(status)
	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var copy:= _button(L.t("storage.nudge_copy"), null)
	copy.name = "Copy"
	var later:= _button(L.t("storage.nudge_later"), null)
	later.name = "Later"
	copy.pressed.connect(func():
		var n:= copy_code()
		status.text = L.t("storage.copied_code", { "n": Transfer._comma(n) }) if n > 0 else L.t("transfer.web.copy_manual")
		status.show()
		later.text = L.t("backups.close"))
	later.pressed.connect(layer.queue_free)
	row.add_child(copy)
	row.add_child(later)
	return layer


# 引き継ぎコードを作ってクリップボードに入れる（ボタンを押した処理の中から直接呼ぶこと）。
# 文字数を返す。入れられなかったら -1（そのときはコードを選んだ欄が出る）。
static func copy_code() -> int:
	var code:= Transfer.make_code()
	var ok:= Transfer.copy_text(code)
	Settings.transfer_copied_runs = int(Records.data.get("runs", 0))
	Settings.save()
	return code.length() if ok else -1


static func _button(text: String, _hover = null) -> Button:
	var button:= Button.new()
	button.text = text
	button.custom_minimum_size.y = UI.PRESS_MIN
	button.focus_mode = Control.FOCUS_NONE
	return button
