class_name BackupsMenu
extends RefCounted



const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const WARN_COLOR:= Color(1.0, 0.5, 0.45)



static func entries() -> Array:
	var found:= []
	var number:= 1
	for candidate in Vault.fallbacks(Records.path):
		var loaded = Vault.read(candidate)
		if not Records.valid(loaded):
			continue
		var label: String = Vault.when (candidate) if candidate.contains("_run_") else (L.t("backups.unfinished") if candidate.ends_with(".tmp") else L.t("backups.saves_ago", { "number": number }))
		if candidate.contains(".bak"):
			number += 1
		found.append({ "path": candidate, "label": label, "medals": loaded.get("medals", []).size(), "fame": int(loaded.get("fame", 0)), "runs": int(loaded.get("runs", 0)) })
	return found



static func open(host: Control, hover_sound: AudioStreamPlayer, on_restored: Callable = Callable()) -> ColorRect:
	Sfx.play("open")
	var overlay:= ColorRect.new()
	overlay.name = "BackupsMenu"
	overlay.color = Color(0, 0, 0, 0.85)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 65
	host.add_child(overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Color(0.6, 0.6, 0.7)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 720
	panel.add_child(box)
	_fill(overlay, box, hover_sound, on_restored)
	return overlay


static func _fill(overlay: ColorRect, box: VBoxContainer, hover_sound: AudioStreamPlayer, on_restored: Callable, armed: String = "") -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
	box.add_child(UI.make_label(L.t("backups.title"), 28))
	_add_transfer_box(overlay, box, hover_sound)
	var note:= UI.make_label(L.t("backups.about", { "size": Records.data.get("medals", []).size(), "fame": Records.fame(), "runs": int(Records.data.get("runs", 0)) }), 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.add_theme_color_override("font_color", SUB_COLOR)
	box.add_child(note)
	var list:= entries()
	if list.is_empty():
		box.add_child(UI.make_label(L.t("backups.none"), 16))
	for entry in list:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var about:= UI.make_label(L.t("backups.entry", { "label": entry["label"], "medals": entry["medals"], "fame": entry["fame"], "runs": entry["runs"] }), 16)
		about.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(about)

		var waiting: bool = armed == entry["path"]
		var button:= UI.make_button(L.t("backups.confirm") if waiting else L.t("backups.restore"), hover_sound)
		if waiting:
			button.add_theme_color_override("font_color", WARN_COLOR)
		button.pressed.connect(func():
			if not waiting:
				_fill(overlay, box, hover_sound, on_restored, entry["path"])
				return
			Records.restore_from(entry["path"])
			if on_restored.is_valid():
				on_restored.call()
			_fill(overlay, box, hover_sound, on_restored))
		row.add_child(button)
	var foot:= HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 16)
	box.add_child(foot)
	var export_button:= UI.make_button(L.t("transfer.export_file"), hover_sound)
	export_button.name = "Export"
	export_button.pressed.connect(func(): Transfer.open_export(overlay.get_parent(), hover_sound))
	foot.add_child(export_button)
	var folder:= UI.make_button(L.t("backups.open_folder"), hover_sound)
	folder.pressed.connect(func(): OS.shell_open(ProjectSettings.globalize_path(Records.path.get_base_dir())))
	foot.add_child(folder)
	var close:= UI.make_button(L.t("backups.close"), hover_sound)
	close.custom_minimum_size.x = 160
	close.pressed.connect(overlay.queue_free)
	foot.add_child(close)



# 引き継ぎコード（ブラウザの外に残す控え）。ブラウザの記録が丸ごと消えると、この画面の控えも一緒に消えるので、目立つ位置に置く。
static func _add_transfer_box(overlay: ColorRect, box: VBoxContainer, hover_sound: AudioStreamPlayer) -> void:
	var panel:= PanelContainer.new()
	panel.name = "Transfer"
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.26, 0.2, 0.1)
	style.border_color = Color(1.0, 0.8, 0.4)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	box.add_child(panel)
	var inner:= VBoxContainer.new()
	inner.add_theme_constant_override("separation", 8)
	panel.add_child(inner)
	var note:= UI.make_label(L.t("transfer.box_note"), 15)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	inner.add_child(note)
	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	inner.add_child(row)
	var status:= UI.make_label("", 16)
	status.name = "Status"
	status.add_theme_color_override("font_color", Color(0.55, 0.9, 0.55))
	status.hide()
	var copy:= UI.make_button(L.t("transfer.copy_code"), hover_sound)
	copy.name = "CopyCode"
	copy.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	copy.pressed.connect(func():
		# ブラウザ版のクリップボードは、押した瞬間の処理の中でしか書けないので、ここで直接コピーする
		var n:= StorageCheck.copy_code()
		status.text = L.t("storage.copied_code", { "n": Transfer._comma(n) }) if n > 0 else L.t("transfer.web.copy_manual")
		status.show())
	row.add_child(copy)
	var paste:= UI.make_button(L.t("transfer.paste_restore"), hover_sound)
	paste.name = "PasteRestore"
	paste.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	paste.pressed.connect(func(): Transfer.paste_and_import(overlay.get_parent(), hover_sound))
	row.add_child(paste)
	inner.add_child(status)
