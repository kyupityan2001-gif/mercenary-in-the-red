class_name NameWindow
extends Control
# 団長の名前を付ける小窓。スタートを押したとき（まだ付けていない人）と、酒場の上の団長名を押したときに出す。
# ここで付けた名前を、賭け試合・友人戦・デイリーの順位など、すべてで使う

signal decided


static func open(host: Control, can_cancel: bool) -> NameWindow:
	var window:= NameWindow.new()
	window.name = "NameWindow"
	window.z_index = 60
	window.theme = host.theme if host.theme != null else UI.make_theme()
	host.add_child(window)
	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	window._build(can_cancel)
	return window


func _build(can_cancel: bool) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.mark_modal(self)
	var shade:= ColorRect.new()
	shade.color = Color(0.04, 0.03, 0.02, 0.8)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# スマホの画面の下半分は文字入力の板で隠れるので、上寄りに置く
	var view:= get_viewport_rect().size
	var box:= Control.new()
	UI2.add(self, box, (view.x - 560) / 2.0, 110, 560, 270)
	UI2.wood_frame(box, 0, 0, 560, 270)
	UI2.add(box, UI2.label(L.t("name.title"), 24, UI2.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER, true), 0, 22, 560, 40)
	var limit:= int(BetData.cfg("profile.owner_name_max", 10))
	var edit:= LineEdit.new()
	edit.name = "NameEdit"
	edit.max_length = limit
	edit.text = String(BetData.profile().get("owner", "")) if BetData.owner_named() else ""
	edit.add_theme_font_size_override("font_size", 24)
	edit.set_meta(UI.SMALL_OK, "団長の名前の入力")
	edit.add_theme_stylebox_override("normal", UI2.box_style(UI2.PARCHMENT, UI2.GOLD, 2, 3, 10))
	edit.add_theme_stylebox_override("focus", UI2.box_style(UI2.PARCHMENT, UI2.GOLD_TEXT, 2, 3, 10))
	edit.add_theme_color_override("font_color", UI2.INK)
	edit.add_theme_color_override("caret_color", UI2.INK)
	UI2.add(box, edit, 50, 84, 340, 54)
	var dice:= UI2.button(L.t("crest.random"), "ghost", 16)
	dice.name = "NameRandom"
	UI2.add(box, dice, 402, 84, 108, 54)
	var ok:= UI2.button(L.t("name.ok"), "red", 20)
	ok.name = "NameOk"
	UI2.add(box, ok, 290 if can_cancel else 170, 180, 220, 56)
	var refresh:= func(_t: String = "") -> void:
		ok.disabled = edit.text.strip_edges() == ""
	var decide:= func(_t: String = "") -> void:
		if edit.text.strip_edges() == "":
			return
		BetData.set_owner(edit.text)
		Sfx.play("choice")
		queue_free()
		decided.emit()
	edit.text_changed.connect(refresh)
	edit.text_submitted.connect(decide)
	ok.pressed.connect(decide)
	dice.pressed.connect(func():
		var pool:= L.t("ui2.bet.random_owners").split("|")
		edit.text = pool[randi() % pool.size()].left(limit)
		Sfx.play("flip")
		refresh.call())
	if can_cancel:
		var cancel:= UI2.button(L.t("ui2.bet.cancel"), "dark", 18)
		cancel.name = "NameCancel"
		cancel.pressed.connect(queue_free)
		UI2.add(box, cancel, 50, 180, 220, 56)
	refresh.call()
	edit.grab_focus.call_deferred()
