class_name Transfer
extends RefCounted
# 記録の引き継ぎコード（スマホのブラウザ ⇔ PC）。サーバーは使わない。
# - 移すもの: 団の記録（records.dat）、途中の遠征（savegame.dat と、戦闘の途中ならその乱数と手の記録）、
#   管理者モードなら賭け試合の記録（admin_bet.dat）。設定（settings.cfg）は移さない。
# - 管理者モードのときは、管理者モード用のファイルを読み書きする（パスは Admin が切り替えている）。
# - コードの形: 「MITR1:」（管理者モードは「MITR1A:」）＋ 圧縮して Base64 にした中身 ＋「.」＋ CRC32（16進8桁）。
#   書き換えを防ぐ暗号化はしない（1人で遊ぶ部分なので）。
# - 取り込む前に、今の記録を「記録の控え」に1つ残す。取り込んだらタイトル画面から読み込み直す。

const MARK:= "MITR"
const FORMAT:= 1
const ADMIN_TAG:= "A"
const FILE_NAME:= "mercenary_records.txt"
const MAX_SIZE:= 64 * 1024 * 1024
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const WARN_COLOR:= Color(1.0, 0.5, 0.45)
const OK_COLOR:= Color(0.55, 0.9, 0.55)

static var _crc_table: PackedInt64Array = []
# ブラウザの JavaScript から呼び返してもらうための関数（消えないように持っておく）
static var _js_callbacks: Array = []


# ---------------------------------------------------------------- コードを作る・読む

static func game_version() -> String:
	return String(ProjectSettings.get_setting("application/config/version", ""))


# 今の記録（ファイルに書いてあるもの）をまとめる。開発者モードで一時的に開けたものは入れない。
static func gather() -> Dictionary:
	var payload:= {
		"format": FORMAT,
		"game": game_version(),
		"made": int(Time.get_unix_time_from_system()),
		"admin": Admin.on,
		"records": Vault.read(Records.path),
	}
	var state = Vault.read(SaveGame.path)
	if state is Dictionary:
		payload["save"] = state
		for key in ["seed", "moves"]:
			var file_path: String = BattleSeed.path if key == "seed" else BattleSeed.moves_path
			if FileAccess.file_exists(file_path):
				payload[key] = FileAccess.get_file_as_bytes(file_path)
	if Admin.on and FileAccess.file_exists(BetData.PATH):
		var file:= FileAccess.open(BetData.PATH, FileAccess.READ)
		if file != null:
			payload["bet"] = file.get_var()
	return payload


static func make_code() -> String:
	return encode(gather())


static func encode(payload: Dictionary) -> String:
	var raw:= var_to_bytes(payload)
	var packed:= raw.compress(FileAccess.COMPRESSION_DEFLATE)
	var head:= "%s%d%s:" % [MARK, FORMAT, ADMIN_TAG if payload.get("admin", false) else ""]
	var body:= head + Marshalls.raw_to_base64(packed)
	return "%s.%08x" % [body, crc32(body.to_ascii_buffer())]


# 読めたら { "ok": true, "payload": {...} }、読めなければ { "ok": false, "error": 文 }。
static func decode(text: String) -> Dictionary:
	var code:= ""
	for c in text:
		if c not in [" ", "\n", "\r", "\t", "　"]:
			code += c
	if code.is_empty():
		return _fail("transfer.error.empty")
	if not code.begins_with(MARK):
		return _fail("transfer.error.broken")
	var colon:= code.find(":")
	var dot:= code.rfind(".")
	if colon < 0 or dot < colon:
		return _fail("transfer.error.broken")
	var head:= code.substr(MARK.length(), colon - MARK.length())
	var admin_code:= head.ends_with(ADMIN_TAG)
	var number:= head.trim_suffix(ADMIN_TAG)
	if not number.is_valid_int():
		return _fail("transfer.error.broken")
	var body:= code.substr(0, dot)
	var check:= code.substr(dot + 1).to_lower()
	if check.length() != 8 or not check.is_valid_hex_number() or check != "%08x" % crc32(body.to_ascii_buffer()):
		return _fail("transfer.error.broken")
	if int(number) > FORMAT:
		return _fail("transfer.error.newer")
	if admin_code and not Admin.on:
		return _fail("transfer.error.admin")
	var packed:= Marshalls.base64_to_raw(code.substr(colon + 1, dot - colon - 1))
	if packed.is_empty():
		return _fail("transfer.error.broken")
	var raw:= packed.decompress_dynamic(MAX_SIZE, FileAccess.COMPRESSION_DEFLATE)
	if raw.is_empty():
		return _fail("transfer.error.broken")
	var payload = bytes_to_var(raw)
	if not payload is Dictionary:
		return _fail("transfer.error.broken")
	payload = _upgrade(payload)
	if bool(payload.get("admin", false)) and not Admin.on:
		return _fail("transfer.error.admin")
	var records = payload.get("records", null)
	if records is Dictionary and int(records.get("version", 0)) > Records.VERSION:
		return _fail("transfer.error.newer")
	var state = payload.get("save", null)
	if state is Dictionary and int(state.get("version", 0)) > SaveGame.VERSION:
		return _fail("transfer.error.newer")
	if records != null and not Records.valid(records):
		return _fail("transfer.error.broken")
	return { "ok": true, "payload": payload }


# 古い形式のコードを今の形に直す（形式を変えたら、ここに直し方を足す）。
# 記録やセーブの中身が古い版のときは、取り込んだあと、ふだんの読み込みと同じ方法で直る。
static func _upgrade(payload: Dictionary) -> Dictionary:
	return payload


static func _fail(key: String) -> Dictionary:
	return { "ok": false, "error": L.t(key) }


static func crc32(bytes: PackedByteArray) -> int:
	if _crc_table.is_empty():
		_crc_table.resize(256)
		for n in 256:
			var c:= n
			for k in 8:
				c = (0xEDB88320 ^ (c >> 1)) if (c & 1) else (c >> 1)
			_crc_table[n] = c
	var crc:= 0xFFFFFFFF
	for b in bytes:
		crc = _crc_table[(crc ^ b) & 0xFF] ^ (crc >> 8)
	return crc ^ 0xFFFFFFFF


# ---------------------------------------------------------------- 要約と取り込み

static func summary(records, state, made: int = 0) -> String:
	var parts: PackedStringArray = []
	if records is Dictionary:
		parts.append(L.t("transfer.sum.records", { "medals": Array(records.get("medals", [])).size(), "fame": _comma(int(records.get("fame", 0))), "runs": int(records.get("runs", 0)) }))
	else:
		parts.append(L.t("transfer.sum.no_records"))
	parts.append(L.t("transfer.sum.run") if state is Dictionary else L.t("transfer.sum.no_run"))
	if made > 0:
		var when:= Time.get_datetime_dict_from_unix_time(made + _zone_seconds())
		parts.append(L.t("transfer.sum.made", { "date": "%04d/%02d/%02d %02d:%02d" % [when["year"], when["month"], when["day"], when["hour"], when["minute"]] }))
	return "\n".join(parts)


static func _zone_seconds() -> int:
	return int(Time.get_time_zone_from_system().get("bias", 0)) * 60


static func _comma(n: int) -> String:
	var text:= str(absi(n))
	var out:= ""
	while text.length() > 3:
		out = "," + text.right(3) + out
		text = text.left(text.length() - 3)
	return ("-" if n < 0 else "") + text + out


# 今の記録が、取り込む記録より進んでいるか（名声か遠征回数が多い）
static func ahead(now, incoming) -> bool:
	if not now is Dictionary:
		return false
	if not incoming is Dictionary:
		return true
	return int(now.get("fame", 0)) > int(incoming.get("fame", 0)) or int(now.get("runs", 0)) > int(incoming.get("runs", 0))


static func current_summary() -> String:
	return summary(Vault.read(Records.path), Vault.read(SaveGame.path))


# 今の記録を控えに残してから、コードの中身に置き換える。
static func apply(payload: Dictionary) -> void:
	Records.keep_backup()
	Vault.keep_named(SaveGame.path, "before_import")
	var records = payload.get("records", null)
	if records is Dictionary:
		Vault.write(Records.path, records, 3)
	if payload.get("save", null) is Dictionary:
		Vault.write(SaveGame.path, payload["save"], 1)
		for key in ["seed", "moves"]:
			var file_path: String = BattleSeed.path if key == "seed" else BattleSeed.moves_path
			if payload.get(key, null) is PackedByteArray:
				var file:= FileAccess.open(file_path, FileAccess.WRITE)
				if file != null:
					file.store_buffer(payload[key])
			elif FileAccess.file_exists(file_path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
	else:
		SaveGame.erase()
	if Admin.on and payload.get("bet", null) is Dictionary:
		var file:= FileAccess.open(BetData.PATH, FileAccess.WRITE)
		if file != null:
			file.store_var(payload["bet"])
			file.close()
		BetData.data = {}
	Records.dev_dirty = false
	Records.load_records()
	SaveGame.recovery_note = ""


# ---------------------------------------------------------------- クリップボードとファイル

static func copy_text(text: String) -> void:
	DisplayServer.clipboard_set(text)
	if OS.has_feature("web"):
		# ブラウザによっては Godot の書き込みが効かないので、こちらでも書く
		var window = JavaScriptBridge.get_interface("window")
		if window != null and window.navigator != null and window.navigator.clipboard != null:
			window.navigator.clipboard.writeText(text)


static func paste_text(on_text: Callable) -> void:
	if OS.has_feature("web"):
		var window = JavaScriptBridge.get_interface("window")
		if window != null and window.navigator != null and window.navigator.clipboard != null:
			var callback:= JavaScriptBridge.create_callback(func(args: Array):
				on_text.call(String(args[0]) if not args.is_empty() else ""))
			_js_callbacks.append(callback)
			window.navigator.clipboard.readText().then(callback)
			return
	on_text.call(DisplayServer.clipboard_get())


static func save_file(host: Node, text: String, on_done: Callable) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(text.to_utf8_buffer(), FILE_NAME, "text/plain")
		on_done.call(true)
		return
	var dialog:= _dialog(host, FileDialog.FILE_MODE_SAVE_FILE)
	dialog.current_file = FILE_NAME
	dialog.file_selected.connect(func(chosen: String):
		var file:= FileAccess.open(chosen, FileAccess.WRITE)
		var ok:= file != null
		if ok:
			file.store_string(text)
			file.close()
		on_done.call(ok)
		dialog.queue_free())
	dialog.popup_centered_ratio(0.7)


static func open_file(host: Node, on_text: Callable) -> void:
	if OS.has_feature("web"):
		var callback:= JavaScriptBridge.create_callback(func(args: Array):
			on_text.call(String(args[0]) if not args.is_empty() else ""))
		_js_callbacks.append(callback)
		var window = JavaScriptBridge.get_interface("window")
		window.__mitrPicked = callback
		JavaScriptBridge.eval("""
			(function() {
				var input = document.createElement('input');
				input.type = 'file';
				input.accept = '.txt,text/plain';
				input.onchange = function() {
					var f = input.files && input.files[0];
					if (!f) { return; }
					var reader = new FileReader();
					reader.onload = function() { window.__mitrPicked(String(reader.result)); };
					reader.readAsText(f);
				};
				input.click();
			})();
		""", true)
		return
	var dialog:= _dialog(host, FileDialog.FILE_MODE_OPEN_FILE)
	dialog.file_selected.connect(func(chosen: String):
		on_text.call(FileAccess.get_file_as_string(chosen))
		dialog.queue_free())
	dialog.popup_centered_ratio(0.7)


static func _dialog(host: Node, mode: int) -> FileDialog:
	var dialog:= FileDialog.new()
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode = mode
	dialog.filters = PackedStringArray(["*.txt"])
	dialog.use_native_dialog = true
	dialog.canceled.connect(dialog.queue_free)
	host.add_child(dialog)
	return dialog


# ---------------------------------------------------------------- 画面

static func _overlay(host: Control, overlay_name: String) -> VBoxContainer:
	Sfx.play("open")
	var overlay:= ColorRect.new()
	overlay.name = overlay_name
	overlay.color = Color(0, 0, 0, 0.88)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 70
	host.add_child(overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.17, 0.22)
	style.border_color = Color(0.6, 0.6, 0.7)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 760
	panel.add_child(box)
	return box


static func _note(text: String, size: int = 16, color: Color = SUB_COLOR) -> Label:
	var label:= UI.make_label(text, size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_color", color)
	return label


static func _code_box(editable: bool) -> TextEdit:
	var edit:= TextEdit.new()
	edit.name = "Code"
	edit.custom_minimum_size = Vector2(760, 150)
	edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	edit.editable = editable
	edit.add_theme_font_size_override("font_size", 14)
	edit.set_meta(UI.SMALL_OK, true)
	return edit


static func _row(box: Control) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	return row


# 「記録を持ち出す」
static func open_export(host: Control, hover_sound: AudioStreamPlayer) -> ColorRect:
	var box:= _overlay(host, "TransferExport")
	var overlay: ColorRect = box.get_parent().get_parent().get_parent()
	var code:= make_code()
	box.add_child(UI.make_label(L.t("transfer.export.title"), 28))
	box.add_child(_note(L.t("transfer.export.about")))
	box.add_child(_note(current_summary(), 16, Color(1, 1, 1)))
	box.add_child(_note(L.t("transfer.export.length", { "n": _comma(code.length()) }), 16))
	var status:= _note("", 16, OK_COLOR)
	status.name = "Status"
	box.add_child(status)
	var row:= _row(box)
	var copy:= UI.make_button(L.t("transfer.copy"), hover_sound)
	copy.name = "Copy"
	copy.pressed.connect(func():
		copy_text(code)
		Settings.transfer_copied_runs = int(Records.data.get("runs", 0))
		Settings.save()
		status.text = L.t("storage.copied_code", { "n": _comma(code.length()) }))
	row.add_child(copy)
	var save:= UI.make_button(L.t("transfer.save_file"), hover_sound)
	save.name = "SaveFile"
	save.pressed.connect(func():
		save_file(host, code, func(ok: bool):
			if is_instance_valid(status):
				status.text = L.t("transfer.saved") if ok else L.t("transfer.save_failed")))
	row.add_child(save)
	var close:= UI.make_button(L.t("backups.close"), hover_sound)
	close.pressed.connect(overlay.queue_free)
	row.add_child(close)
	return overlay


# 「記録を取り込む」
static func open_import(host: Control, hover_sound: AudioStreamPlayer) -> ColorRect:
	var box:= _overlay(host, "TransferImport")
	var overlay: ColorRect = box.get_parent().get_parent().get_parent()
	var state:= { "payload": {}, "armed": false }
	box.add_child(UI.make_label(L.t("transfer.import.title"), 28))
	box.add_child(_note(L.t("transfer.import.about")))
	var edit:= _code_box(true)
	edit.placeholder_text = L.t("transfer.import.placeholder")
	box.add_child(edit)
	var top_row:= _row(box)
	var paste:= UI.make_button(L.t("transfer.paste"), hover_sound)
	paste.name = "Paste"
	top_row.add_child(paste)
	var pick:= UI.make_button(L.t("transfer.pick_file"), hover_sound)
	pick.name = "PickFile"
	top_row.add_child(pick)

	var message:= _note("", 16, WARN_COLOR)
	message.name = "Message"
	box.add_child(message)
	var compare:= HBoxContainer.new()
	compare.name = "Compare"
	compare.add_theme_constant_override("separation", 24)
	compare.hide()
	box.add_child(compare)
	var incoming:= VBoxContainer.new()
	incoming.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	compare.add_child(incoming)
	var current:= VBoxContainer.new()
	current.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	compare.add_child(current)

	var row:= _row(box)
	var replace:= UI.make_button(L.t("transfer.replace"), hover_sound)
	replace.name = "Replace"
	replace.disabled = true
	row.add_child(replace)
	var cancel:= UI.make_button(L.t("transfer.cancel"), hover_sound)
	cancel.pressed.connect(overlay.queue_free)
	row.add_child(cancel)

	var read_code:= func():
		state["armed"] = false
		state["payload"] = {}
		replace.text = L.t("transfer.replace")
		replace.remove_theme_color_override("font_color")
		replace.disabled = true
		compare.hide()
		message.text = ""
		if edit.text.strip_edges().is_empty():
			return
		var result:= decode(edit.text)
		if not result["ok"]:
			message.add_theme_color_override("font_color", WARN_COLOR)
			message.text = result["error"]
			return
		var payload: Dictionary = result["payload"]
		state["payload"] = payload
		for child in incoming.get_children() + current.get_children():
			child.queue_free()
		incoming.add_child(_note(L.t("transfer.import.incoming"), 16, Color(1, 0.85, 0.4)))
		incoming.add_child(_note(summary(payload.get("records"), payload.get("save"), int(payload.get("made", 0))), 16, Color(1, 1, 1)))
		current.add_child(_note(L.t("transfer.import.current"), 16, Color(1, 0.85, 0.4)))
		current.add_child(_note(current_summary(), 16, Color(1, 1, 1)))
		compare.show()
		message.add_theme_color_override("font_color", SUB_COLOR)
		message.text = L.t("transfer.import.replace_note")
		# 今の記録のほうが進んでいたら（名声や遠征回数が多ければ）、その旨を警告する
		if ahead(Vault.read(Records.path), payload.get("records")):
			message.add_theme_color_override("font_color", WARN_COLOR)
			message.text = L.t("transfer.import.current_ahead") + "\n" + L.t("transfer.import.replace_note")
		replace.disabled = false
	edit.text_changed.connect(read_code)
	paste.pressed.connect(func():
		paste_text(func(text: String):
			if is_instance_valid(edit):
				edit.text = text
				read_code.call()))
	pick.pressed.connect(func():
		open_file(host, func(text: String):
			if is_instance_valid(edit):
				edit.text = text
				read_code.call()))
	replace.pressed.connect(func():
		if (state["payload"] as Dictionary).is_empty():
			return
		if not state["armed"]:
			state["armed"] = true
			replace.text = L.t("transfer.replace_confirm")
			replace.add_theme_color_override("font_color", WARN_COLOR)
			return
		apply(state["payload"])
		Sfx.play("choice")
		var tree:= host.get_tree()
		overlay.queue_free()
		SceneSwap.go(tree, UI.TITLE_SCENE))
	return overlay
