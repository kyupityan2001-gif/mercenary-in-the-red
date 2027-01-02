extends Node

const CardCapScreen:= preload("res://scripts/card_cap.gd")






func _enter_tree() -> void:
	if Settings.script_run and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_position(Vector2i(-20000, -20000))


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	if Settings.script_run:
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), true)

	process_priority = 100
	tip_stack = TipStack.new()
	add_child(tip_stack)

	get_tree().node_added.connect(_on_node_added)

	if DisplayServer.get_name() == "headless":
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP



	ThemeDB.fallback_font = UI.body_font()
	ThemeDB.get_default_theme().default_font = UI.body_font()
	_make_version_corner()


	if OS.has_feature("web"):
		get_tree().root.size_changed.connect(_snap_oversampling)
		_snap_oversampling()

		print("音の受け渡し: %.0f ms（スマホのブラウザ %s）" % [AudioServer.get_output_latency() * 1000.0, OS.has_feature("web_android") or OS.has_feature("web_ios")])



func _snap_oversampling() -> void:
	var window:= get_tree().root
	var base: Vector2 = Vector2(window.content_scale_size) if window.content_scale_size != Vector2i.ZERO else Vector2(1280, 720)
	var raw:= minf(window.size.x / base.x, window.size.y / base.y)
	window.oversampling_override = clampf(ceilf(raw * 4.0) / 4.0, 0.5, 4.0)




const VERSION_RIGHT_SCENES:= ["main"]
var _version_layer: CanvasLayer = null
var _version_label: Label = null


func _make_version_corner() -> void:
	_version_layer = CanvasLayer.new()
	_version_layer.name = "VersionCorner"
	_version_layer.layer = 90
	add_child(_version_layer)
	_version_label = Label.new()
	_version_label.name = "VersionCornerLabel"
	_version_label.text = UI.version_short()
	_version_label.add_theme_font_size_override("font_size", 11)
	_version_label.add_theme_color_override("font_color", Color(0.85, 0.86, 0.9, 0.4))
	_version_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_version_label.set_meta(UI.SMALL_OK, "目立たないための版の印（画面のすみ）")
	_version_label.visible = false
	_version_layer.add_child(_version_label)

	_dev_label = Label.new()
	_dev_label.name = "DevModeMark"
	_dev_label.add_theme_font_size_override("font_size", 11)
	_dev_label.add_theme_color_override("font_color", Color(Dev.MARK_COLOR, 0.8))
	_dev_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dev_label.set_meta(UI.SMALL_OK, "エディタから実行したときだけの開発者モードの印")
	_dev_label.visible = false
	_version_layer.add_child(_dev_label)


var _dev_label: Label = null



func _place_dev_mark() -> void:
	if _dev_label == null:
		return
	_dev_label.visible = Dev.active()
	if not _dev_label.visible:
		return
	_dev_label.text = L.t("dev.mark_beta" if Transfer.game_version().begins_with("B") else "dev.mark")
	var size: Vector2 = _dev_label.get_combined_minimum_size()
	var view: Vector2 = get_viewport().get_visible_rect().size
	var x:= 4.0
	if _version_label != null and _version_label.visible:
		var version_size: Vector2 = _version_label.get_combined_minimum_size()
		if _version_label.position.x > view.x / 2.0:
			x = _version_label.position.x - size.x - 8.0
		else:
			x = _version_label.position.x + version_size.x + 8.0
	_dev_label.position = Vector2(x, view.y - size.y - 1.0)



func _place_version_corner() -> void:
	if _version_label == null:
		return
	var scene:= get_tree().current_scene
	var scene_name:= ""
	if scene != null and scene.scene_file_path != "":
		scene_name = scene.scene_file_path.get_file().get_basename()
	var show:= scene != null and scene_name != "title"
	_version_label.visible = show
	if not show:
		return
	_version_label.text = UI.version_short()
	var size: Vector2 = _version_label.get_combined_minimum_size()
	var view: Vector2 = get_viewport().get_visible_rect().size
	var x:= 4.0
	if scene_name in VERSION_RIGHT_SCENES:
		x = view.x - size.x - 4.0
	_version_label.position = Vector2(x, view.y - size.y - 1.0)


func _on_node_added(node: Node) -> void:

	if node is BaseButton:
		Sfx.attach(node)

		_floor_later.call_deferred(node.get_instance_id())

		if node is Button and (node as Button).autowrap_mode != TextServer.AUTOWRAP_OFF:
			UI.avoid_orphan_button(node)
		return

	if node is TabContainer:
		(node as TabContainer).clip_tabs = true

	if node is TabBar:
		(node as TabBar).clip_tabs = true
		(node as TabBar).tab_clicked.connect(func(_index: int): Sfx.play("tab"))
		return
	if node is Label and (node as Label).theme_type_variation == &"TooltipLabel":
		_veil_tooltip(node)
		UI.fit_tooltip(node)

		_fit_tooltip_later.call_deferred(node.get_instance_id())
		return


	if node is Label or node is RichTextLabel:
		_floor_later.call_deferred(node.get_instance_id())
	if node is Label and (node as Label).autowrap_mode != TextServer.AUTOWRAP_OFF and not _in_card(node):
		UI.avoid_orphan(node)



func _floor_later(id: int) -> void:
	var node:= instance_from_id(id)
	if node == null or not is_instance_valid(node) or not (node is Control) or not (node as Control).is_inside_tree():
		return
	var control:= node as Control
	UI.show_bad(control)
	if control is Label and control.has_meta(UI.SMALL_OK):
		UI.watch_clipped(control)
	if control.has_meta(UI.SMALL_OK) or control.has_meta(UI.CARD_FACE) or _in_card(control) or control.has_meta("detail") and str((control.get_meta("detail") as Dictionary).get("kind", "")) == "card":
		return
	if control is BaseButton:
		UI.press_size(control)
	if control is RichTextLabel:
		if control.get_theme_font_size("normal_font_size") < UI.FONT_MIN:
			control.add_theme_font_size_override("normal_font_size", UI.FONT_MIN)
	elif control is Label or control is Button:
		if control.get_theme_font_size("font_size") < UI.FONT_MIN:
			control.add_theme_font_size_override("font_size", UI.FONT_MIN)
	if control is Label:
		UI.watch_clipped(control)



func _fit_tooltip_later(id: int) -> void:
	var node:= instance_from_id(id)
	if node != null and is_instance_valid(node) and node is Node:
		UI.fit_tooltip(node)




func _in_card(node: Node) -> bool:
	var above:= node.get_parent()
	while above != null:
		if above.has_meta(UI.CARD_FACE):
			return true
		if above.has_meta("detail"):
			var detail = above.get_meta("detail")
			if detail is Dictionary and detail.get("kind", "") == "card":
				return true
		above = above.get_parent()
	return false





func _input(event: InputEvent) -> void:


	if event is InputEventWithModifiers:
		UI.shift_down = (event as InputEventWithModifiers).shift_pressed
		if event is InputEventKey and (event as InputEventKey).keycode == KEY_SHIFT:
			UI.shift_down = (event as InputEventKey).pressed
	if event is InputEventMouse:
		UI.mouse_at = (event as InputEventMouse).position

	if event is InputEventMouseMotion and (event as InputEventMouseMotion).relative != Vector2.ZERO:
		UI.last_mouse_motion = Time.get_ticks_msec()
	var tree:= get_tree()

	if tip_stack.take_input(event):
		_swallow_release = event is InputEventMouseButton
		get_viewport().set_input_as_handled()
		return
	if Settings.touch_mode() and _touch_input(event):
		return
	if not Settings.touch_mode() and _click_input(event):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and DetailPopup.is_open(tree):
		DetailPopup.close(tree)
		get_viewport().set_input_as_handled()
		return
	if not (event is InputEventMouseButton) or event.button_index != MOUSE_BUTTON_RIGHT:
		return
	if not event.pressed:

		if DetailPopup.is_open(tree) or _swallow_release:
			_swallow_release = false
			get_viewport().set_input_as_handled()
		return
	if DetailPopup.close(tree):
		_swallow_release = true
		get_viewport().set_input_as_handled()
		return
	var right_at: Vector2 = (event as InputEventMouseButton).position
	var target:= DetailPopup.find_target(get_viewport(), right_at, touch_control_at(right_at) if Settings.touch_mode() else null)
	if target == null:
		return

	var screen: Node = target
	while screen != null and not screen.has_method("wants_right_click"):
		screen = screen.get_parent()
	if screen != null and screen.wants_right_click():
		return
	DetailPopup.open(target)
	_swallow_release = true
	get_viewport().set_input_as_handled()



var _swallow_release:= false
const DetailPopup:= preload("res://scripts/detail_popup.gd")



# マウスの左クリックでも、小さいカードや備品などを拡大して見られるようにする（右クリックと同じ詳しい表示）。
# ほかの動作とぶつからないよう、そのクリックがほかに何もしない場所（ボタンでも、クリックを受け取る
# 部品でもない場所）のときだけ開く。人物（味方・敵）は、戦闘で狙う操作があるので左クリックでは開かない。
var _click_tap:= {}


func _click_input(event: InputEvent) -> bool:
	if not (event is InputEventMouseButton) or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return false
	var at: Vector2 = (event as InputEventMouseButton).position
	var tree:= get_tree()
	if not event.pressed:
		var tap: Dictionary = _click_tap
		_click_tap = {}
		if _swallow_release:
			_swallow_release = false
			get_viewport().set_input_as_handled()
			return true
		if not tap.is_empty() and at.distance_to(tap["at"]) <= TOUCH_SLOP and is_instance_valid(tap["target"]):
			_click_open.call_deferred(tap["target"])
		return false
	_click_tap = {}
	if DetailPopup.is_open(tree):
		var panel:= DetailPopup.layer_of(tree).get_node_or_null("DetailPopup/Panel") as Control
		if panel == null or not panel.get_global_rect().has_point(at):
			DetailPopup.close(tree)
			_swallow_release = true
			get_viewport().set_input_as_handled()
			return true
		return false
	var top:= touch_control_at(at)
	if top == null or not _click_is_inert(top):
		return false
	var target:= DetailPopup.find_target(get_viewport(), at, top)
	if target == null or not _click_may_open(target):
		return false
	_click_tap = { "target": target, "at": at }
	return false


# クリックがその場所で何もしないか（ボタンでもなく、クリックを受け取る部品でもない）。
func _click_is_inert(top: Control) -> bool:
	if top is Range or top is LineEdit or top is TextEdit or top is ItemList or top is Tree or top is RichTextLabel:
		return false
	var node: Node = top
	while node is Control:
		var control:= node as Control
		if control is BaseButton or control.has_meta("touch_own") or not control.gui_input.get_connections().is_empty():
			return false
		var script: Script = control.get_script()
		if script != null and script.get_script_method_list().any(func(m): return m["name"] == "_gui_input"):
			return false
		if control.mouse_filter == Control.MOUSE_FILTER_STOP:
			return true
		node = node.get_parent()
	return true


func _click_may_open(target: Control) -> bool:
	var node: Node = target
	while node != null:
		if node is Control and node.has_meta("detail") and (node.get_meta("detail") as Dictionary).get("kind", "") == "combatant":
			return false
		if node.has_method("wants_right_click") and node.wants_right_click():
			return false
		node = node.get_parent()
	return not _touch_dragging()


func _click_open(target: Control) -> void:
	if not is_instance_valid(target) or not target.is_inside_tree() or DetailPopup.is_open(get_tree()) or _touch_dragging():
		return
	DetailPopup.open(target)


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if (event.keycode == KEY_F11 or (event.keycode == KEY_ENTER and event.alt_pressed)) and not OS.has_feature("web"):
		Settings.fullscreen = not Settings.fullscreen
		Settings.apply()
		Settings.save()
		get_viewport().set_input_as_handled()



# ブラウザ版：タブを切り替えた・別の窓を前にした、を Godot の通知だけでは拾えないので、ページの様子を0.5秒ごとに見る
var _web_focus_wait:= 0.0


var _web_focus_callback: JavaScriptObject = null


# タブが隠れた・窓が後ろに回ったときに、すぐ知らせてもらう（隠れたタブでは毎フレームの処理が止まることがあるため）
func _web_focus_listen() -> void:
	if not OS.has_feature("web") or _web_focus_callback != null:
		return
	_web_focus_callback = JavaScriptBridge.create_callback(func(_args):
		var away: Variant = JavaScriptBridge.eval("document.hidden || !document.hasFocus()", true)
		if away is bool:
			Settings.set_unfocused(away))
	var window:= JavaScriptBridge.get_interface("window")
	var document:= JavaScriptBridge.get_interface("document")
	if window != null and document != null:
		document.addEventListener("visibilitychange", _web_focus_callback)
		window.addEventListener("blur", _web_focus_callback)
		window.addEventListener("focus", _web_focus_callback)


func _web_focus_tick(delta: float) -> void:
	if not OS.has_feature("web"):
		return
	_web_focus_listen()
	_web_focus_wait -= delta
	if _web_focus_wait > 0.0:
		return
	_web_focus_wait = 0.5
	var away: Variant = JavaScriptBridge.eval("document.hidden || !document.hasFocus()", true)
	if away is bool and away != Settings.unfocused:
		Settings.set_unfocused(away)


# 遊んだ時間を進める。デイリーのときは、画面が裏にあって止まっていた分も、戻ってきたときにまとめて足す
var _daily_clock_at:= -1


func _play_clock_tick(delta: float) -> void:
	if not Run.play_clock_counts(get_tree()):
		_daily_clock_at = -1
		return
	if not Daily.on():
		_daily_clock_at = -1
		Run.play_seconds += delta
		return
	var now:= Time.get_ticks_msec()
	if _daily_clock_at >= 0:
		Run.play_seconds += (now - _daily_clock_at) / 1000.0
	_daily_clock_at = now
	Daily.keep_clock()


func _process(delta: float) -> void:
	_web_focus_tick(delta)
	_corner_wait -= delta
	if _corner_wait <= 0.0:
		_corner_wait = 0.3
		_place_options_corner()
	_play_clock_tick(delta)
	UI.set_hover(null if Settings.touch_mode() else _tip_source())
	_reveal_tooltips()
	_keep_tips_inside()
	_stack_tick()
	_cursor_tick()
	_place_version_corner()
	_place_dev_mark()
	_touch_hold_tick()

	CardCapScreen.watch(get_tree())













var _tips: Array = []


# ---------------------------------------------------------------- 説明の固定と入れ子（scripts/tip_stack.gd）

const TipStack:= preload("res://scripts/tip_stack.gd")
var tip_stack: TipStack = null


func _stack_tick() -> void:
	var scene:= get_tree().current_scene
	tip_stack.tick(_tip_root(), [scene.get_instance_id() if scene != null else 0, DetailPopup.is_open(get_tree())])


const HelpCursor:= preload("res://scripts/help_cursor.gd")
# 虫眼鏡が満ちた物。同じ物の上にいる間は、動かしても満ちたまま
var _cursor_full: Control = null


# 指（ふだん・押せる所）か、虫眼鏡か。下線の言葉はすぐ満ち、ほかはその物の上にいる時間で満ちる（動かしても戻らない）
func _cursor_tick() -> void:
	if Settings.touch_mode() or DisplayServer.get_name() == "headless":
		HelpCursor.clear()
		return
	var inside:= tip_stack._inside(UI.mouse_at)
	if inside >= 0:
		if tip_stack.word_at(inside, UI.mouse_at) != "":
			HelpCursor.show_lens(1.0)
		else:
			HelpCursor.show_hand(false)
		return
	var source:= _tip_source()
	if source == null:
		_cursor_full = null
		var hovered:= get_viewport().gui_get_hovered_control()
		if hovered is LineEdit or hovered is TextEdit:
			HelpCursor.clear()
		else:
			HelpCursor.show_hand(_can_press(hovered))
		return
	if source != _cursor_full:
		_cursor_full = null
		var part: float = 1.0 if UI.tip_underlined(source) else UI.hover_part()
		if part < 1.0:
			HelpCursor.show_lens(part)
			return
		_cursor_full = source
	HelpCursor.show_lens(1.0)


# 押すと何かが起きる所か（使えないボタンは含めない）
func _can_press(node: Node) -> bool:
	while node is Control:
		var control:= node as Control
		if control is BaseButton:
			return not (control as BaseButton).disabled
		if control is Slider or control is ScrollBar or control is TabBar:
			return true
		if control.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND:
			return true
		if control.has_meta("detail") and (control.get_meta("detail") as Dictionary).get("kind", "") != "combatant":
			return true
		if control.mouse_filter == Control.MOUSE_FILTER_STOP or control.top_level:
			return false
		node = control.get_parent()
	return false


# カーソルの下の、説明を持つ部品。無ければ null
func _tip_source() -> Control:
	if UI.tips_hushed or Settings.tip_mode == UI.TIP_RIGHT_ONLY:
		return null
	var node: Node = get_viewport().gui_get_hovered_control()
	# 戦闘は、待っている説明と出ている説明を自分で持っている
	var scene:= get_tree().current_scene
	if scene != null and "tip_pending" in scene:
		for one in [scene.tip_pending[1] if scene.tip_pending.size() > 1 else null, scene.tip_source if scene.tooltip_panel.visible else null, scene.detail_source if scene.detail_panel.visible else null]:
			if one is Control and is_instance_valid(one) and one.is_visible_in_tree() and one.get_global_rect().has_point(UI.mouse_at):
				return one
	while node is Control:
		var control:= node as Control
		if control.has_meta("map_tip") or control.get_tooltip(control.get_global_transform_with_canvas().affine_inverse() * UI.mouse_at) != "":
			return control
		if control.mouse_filter == Control.MOUSE_FILTER_STOP or control.top_level:
			break
		node = control.get_parent()
	return null


# いま出ている、いつもの説明（標準の説明か、戦闘・地図の自前の説明）。無ければ {}
func _tip_root() -> Dictionary:
	for node in get_tree().get_nodes_in_group(UI.CUSTOM_TIP_GROUP):
		# 拡大したカードと、傭兵の札は対象にしない
		if not (node is PanelContainer) or not (node as Control).is_visible_in_tree() or node.name == &"MercPickPopup":
			continue
		return { "key": [node.get_instance_id(), TipStack._all_text(node)], "node": node, "rect": (node as Control).get_global_rect() }
	for entry in _tips:
		var popup = entry["popup"]
		if not is_instance_valid(popup) or not is_instance_valid(entry["label"]) or not is_instance_valid(entry["control"]) or not popup.visible:
			continue
		# 固定している間は隠れているが、同じ物に乗ったままかを知るために返す
		if entry["shown"] or UI.tips_locked:
			var label: Label = entry["label"]
			var style: StyleBox = entry["style"]
			# 窓の大きさには影の分が入っているので、文の大きさと余白から、見えている面を出す
			return { "key": [(entry["control"] as Control).get_instance_id(), label.text], "node": label, "style": style,
				"rect": Rect2(Vector2(popup.position) + label.position - style.get_offset(), label.size + style.get_minimum_size()) }
	return {}


# どの画面でも右上にオプションの歯車を出す（その画面に歯車が無いときだけ。タイトルと戦闘は自前のものがある）
var _corner_wait:= 0.0
var _corner_layer: CanvasLayer = null
var _corner_button: Button = null
var _corner_overlay: Control = null


func _place_options_corner() -> void:
	# 右上の歯車は OptionsCorner（scripts/options_corner.gd）にまとめた。ここでは出さない
	if _corner_layer != null:
		_corner_layer.visible = false
	return
	@warning_ignore("unreachable_code")
	var scene:= get_tree().current_scene
	var want:= scene is Control and not Settings.script_run and scene.scene_file_path != "" \
		and scene.scene_file_path != UI.BATTLE_SCENE \
		and scene.find_child("OptionsButton", true, false) == null \
		and not is_instance_valid(_corner_overlay) \
		and not (scene.get("options_overlay") is Control and (scene.get("options_overlay") as Control).visible)
	if not want:
		if _corner_layer != null:
			_corner_layer.visible = false
		return
	if _corner_layer == null:
		_corner_layer = CanvasLayer.new()
		_corner_layer.name = "OptionsCorner"
		_corner_layer.layer = 5
		add_child(_corner_layer)
		_corner_button = OptionsMenu.make_open_button(null)
		_corner_button.name = "CornerOptionsButton"
		_corner_button.pressed.connect(func():
			var host:= get_tree().current_scene as Control
			if host == null:
				return
			# タイトルは自前のオプションの画面を開く
			if host.has_method("_on_options_pressed"):
				host.call("_on_options_pressed")
			else:
				_corner_overlay = OptionsMenu.open(host, null)
			_corner_layer.visible = false)
		_corner_layer.add_child(_corner_button)
	_corner_layer.visible = true
	var side:= 52.0 if scene.scene_file_path == UI.TITLE_SCENE else 40.0
	_corner_button.custom_minimum_size = Vector2(side, side)
	for state in ["normal", "hover", "pressed", "focus"]:
		var box:= _corner_button.get_theme_stylebox(state)
		if box != null:
			box.set_content_margin_all(4)
	_corner_button.size = Vector2(side, side)
	# 右上に「？」（遊び方）がある画面は、その左に並べる
	var right:= get_viewport().get_visible_rect().size.x - 8.0
	var help:= scene.get_node_or_null("HelpButton") as Control
	if help != null and help.visible:
		right = help.get_global_rect().position.x - 6.0
	_corner_button.position = Vector2(right - side, 12.0)


func _veil_tooltip(label: Label) -> void:
	var popup:= label.get_parent() as Window
	if popup == null:
		return
	var control:= get_viewport().gui_get_hovered_control()
	var entry:= { "popup": popup, "label": label, "control": control, "ready": _tip_at_once(control), "shown": true, "style": popup.get_theme_stylebox("panel") }
	_tips.append(entry)
	_apply_tip(entry, _tip_allowed(entry))


func _reveal_tooltips() -> void:
	if _tips.is_empty():
		return
	for entry in _tips.duplicate():
		if not is_instance_valid(entry["popup"]) or not is_instance_valid(entry["label"]):
			_tips.erase(entry)
			continue
		if not entry["ready"] and UI.cursor_rested():
			entry["ready"] = true
			if Settings.tip_mode == UI.TIP_RIGHT_ONLY and _name_only(entry):
				_name_line_only(entry["popup"], entry["label"])
		_apply_tip(entry, _tip_allowed(entry))


# 乗せた瞬間に出すか。下線のある言葉だけ。ほかは、カーソルが止まるのを待つ
func _tip_at_once(control: Variant) -> bool:
	return Settings.tip_mode != UI.TIP_RIGHT_ONLY and not Settings.touch_mode() and UI.tip_underlined(control)


func _tip_allowed(entry: Dictionary) -> bool:
	if UI.tips_hushed or UI.tips_locked or not entry["ready"] or UI.custom_tip_open(get_tree()):
		return false
	return Settings.tip_mode != UI.TIP_RIGHT_ONLY or _name_only(entry) or _instant(entry["control"])


# すぐ説明を出す部品か（その部品か、親に UI.TIP_INSTANT の印がある）
func _instant(control: Variant) -> bool:
	var node: Node = control if control is Node and is_instance_valid(control) else null
	for i in 4:
		if node == null:
			return false
		if node.has_meta(UI.TIP_INSTANT):
			return true
		node = node.get_parent()
	return false


func _name_only(entry: Dictionary) -> bool:
	return is_instance_valid(entry["control"]) and UI.tip_is_name_only(entry["control"])




const TIP_EDGE:= 4.0


func _keep_tips_inside() -> void:
	var screen: Vector2 = get_viewport().get_visible_rect().size
	for entry in _tips:
		var popup: Window = entry["popup"]
		if not is_instance_valid(popup) or not popup.visible:
			continue
		var popup_size:= Vector2(popup.size).max(popup.get_contents_minimum_size())
		var at:= Vector2(popup.position)
		var inside:= Vector2(clampf(at.x, TIP_EDGE, maxf(screen.x - popup_size.x - TIP_EDGE, TIP_EDGE)), clampf(at.y, TIP_EDGE, maxf(screen.y - popup_size.y - TIP_EDGE, TIP_EDGE)))
		# 端で押し戻した窓がカーソルに重なると、物から外れた事になり、出たり消えたりする。カーソルの上へ逃がす
		if Rect2(inside, popup_size).grow(2.0).has_point(UI.mouse_at):
			inside.y = UI.mouse_at.y - popup_size.y - 8.0
			if inside.y < TIP_EDGE:
				inside.y = UI.mouse_at.y + 24.0
		if Vector2i(inside) != popup.position:
			popup.position = Vector2i(inside)
	for node in get_tree().get_nodes_in_group(UI.CUSTOM_TIP_GROUP):
		var tip:= node as Control
		if tip == null or not tip.is_visible_in_tree():
			continue
		var rect:= tip.get_global_rect()
		var moved:= Vector2(clampf(rect.position.x, TIP_EDGE, maxf(screen.x - rect.size.x - TIP_EDGE, TIP_EDGE)), clampf(rect.position.y, TIP_EDGE, maxf(screen.y - rect.size.y - TIP_EDGE, TIP_EDGE)))
		if not moved.is_equal_approx(rect.position):
			tip.global_position += moved - rect.position



func _apply_tip(entry: Dictionary, show: bool) -> void:
	if entry["shown"] == show:
		return
	entry["shown"] = show
	var popup: Window = entry["popup"]
	var label: Label = entry["label"]
	if show:
		popup.remove_theme_stylebox_override("panel")
	else:
		popup.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	label.modulate.a = 1.0 if show else 0.0



func _name_line_only(popup: Window, label: Label) -> void:
	var flavor:= label.get_node_or_null("TooltipFlavor")
	if flavor != null:
		label.remove_child(flavor)
		flavor.queue_free()
	label.text = label.text.get_slice("\n", 0)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.custom_minimum_size = Vector2.ZERO
	popup.reset_size()


func _notification(what: int) -> void:

	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		UI.shift_down = false
		Settings.set_unfocused(true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		Settings.set_unfocused(false)











const TOUCH_LONG_PRESS:= 0.5

const TOUCH_SLOP:= 20.0

var _touch_hold:= {}

var _touch_tap:= {}


func _touch_input(event: InputEvent) -> bool:
	if event is InputEventMouseMotion:
		var moved_to: Vector2 = (event as InputEventMouseMotion).position

		if _touch_scroll_move(event as InputEventMouseMotion):
			_touch_hold = {}
			_touch_tap = {}
			get_viewport().set_input_as_handled()
			return true
		if not _touch_hold.is_empty() and moved_to.distance_to(_touch_hold["at"]) > TOUCH_SLOP:
			_touch_hold = {}
		if not _touch_tap.is_empty() and moved_to.distance_to(_touch_tap["at"]) > TOUCH_SLOP:
			_touch_tap = {}
		return false
	if not (event is InputEventMouseButton) or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return false
	var at: Vector2 = (event as InputEventMouseButton).position
	var tree:= get_tree()
	if not event.pressed:
		_touch_hold = {}
		_touch_scroll_end()
		if _swallow_release:
			_swallow_release = false
			get_viewport().set_input_as_handled()
			return true
		if not _touch_tap.is_empty():
			var tap: Dictionary = _touch_tap
			_touch_tap = {}
			if at.distance_to(tap["at"]) <= TOUCH_SLOP and is_instance_valid(tap["target"]):

				_touch_open.call_deferred(tap["target"])
		return false
	_touch_hold = {}
	_touch_tap = {}
	_touch_scroll_end()

	if DetailPopup.is_open(tree):
		var panel:= DetailPopup.layer_of(tree).get_node_or_null("DetailPopup/Panel") as Control
		if panel == null or not panel.get_global_rect().has_point(at):
			DetailPopup.close(tree)
			_swallow_release = true
			get_viewport().set_input_as_handled()
			return true
		_touch_scroll_begin(at, touch_control_at(at))
		return false
	var top:= touch_control_at(at)
	_touch_scroll_begin(at, top)
	_touch_hold = { "button": _touch_button_of(top) if top != null else null, "at": at, "since": Time.get_ticks_msec() }
	if top == null:
		return false
	# 小さいカードのように、絵の部分がマウスを受けない作りでも見つかるよう、下の子も探す。
	var info:= DetailPopup.find_target(get_viewport(), at, top)
	if info == null:
		info = _touch_info_of(top)
	if info == null:
		return false

	var up: Node = top
	while up != null:
		if up is Control and up.has_meta("touch_own"):
			return false
		up = up.get_parent()
	var button:= _touch_button_of(top)
	if button != null:
		return false

	var screen: Node = info
	while screen != null and not screen.has_method("wants_right_click"):
		screen = screen.get_parent()
	if screen != null and screen.wants_right_click():
		return false
	_touch_tap = { "target": info, "at": at }
	return false







var _touch_scroll:= {}


func _touch_scroll_begin(at: Vector2, top: Control) -> void:
	_touch_scroll = {}
	if top == null or top is Range or top is LineEdit or top is TextEdit:
		return
	var scrolls:= []
	var node: Node = top
	while node is Control:
		if node is ScrollContainer and (node as Control).is_visible_in_tree():
			var sc:= node as ScrollContainer
			scrolls.append([sc, sc.scroll_horizontal, sc.scroll_vertical])
		node = node.get_parent()
	if scrolls.is_empty():
		return
	_touch_scroll = { "at": at, "scrolls": scrolls, "active": null, "button": _touch_button_of(top) }



func _touch_can_scroll(sc: ScrollContainer, horizontal: bool) -> bool:
	if horizontal:
		var bar:= sc.get_h_scroll_bar()
		return sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED and bar.max_value - bar.page > 1.0
	var bar_v:= sc.get_v_scroll_bar()
	return sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED and bar_v.max_value - bar_v.page > 1.0


func _touch_scroll_move(motion: InputEventMouseMotion) -> bool:
	if _touch_scroll.is_empty():
		return false
	if (motion.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
		_touch_scroll_end()
		return false
	var moved: Vector2 = motion.position - _touch_scroll["at"]
	var active = _touch_scroll["active"]
	if active == null:
		if moved.length() <= TOUCH_SLOP:
			return false
		var horizontal: bool = absf(moved.x) > absf(moved.y)
		for entry in _touch_scroll["scrolls"]:
			if is_instance_valid(entry[0]) and _touch_can_scroll(entry[0], horizontal):
				active = entry
				break
		if active == null:
			for entry in _touch_scroll["scrolls"]:
				if is_instance_valid(entry[0]) and (_touch_can_scroll(entry[0], true) or _touch_can_scroll(entry[0], false)):
					active = entry
					break
		if active == null:
			_touch_scroll = {}
			return false
		_touch_scroll["active"] = active

		var button: BaseButton = _touch_scroll["button"] if is_instance_valid(_touch_scroll["button"]) else null
		if button != null and not button.disabled:
			button.disabled = true
			_touch_scroll["restore"] = weakref(button)
	var sc: ScrollContainer = active[0]
	if not is_instance_valid(sc):
		_touch_scroll_end()
		return false
	if sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		sc.scroll_horizontal = int(active[1] - moved.x)
	if sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		sc.scroll_vertical = int(active[2] - moved.y)
	return true



func _touch_scroll_end() -> void:
	if _touch_scroll.has("restore"):
		var button_ref: WeakRef = _touch_scroll["restore"]
		var restore:= func() -> void:
			var button_now: BaseButton = button_ref.get_ref()
			if button_now != null:
				button_now.disabled = false
		restore.call_deferred()
	_touch_scroll = {}



func _touch_hold_tick() -> void:
	if _touch_hold.is_empty():
		return


	if get_viewport().get_mouse_position().distance_to(_touch_hold["at"]) > TOUCH_SLOP or _touch_dragging():
		_touch_hold = {}
		return
	if Time.get_ticks_msec() - int(_touch_hold["since"]) < int(TOUCH_LONG_PRESS * 1000.0):
		return
	var hold: Dictionary = _touch_hold
	_touch_hold = {}
	_touch_tap = {}
	var button: BaseButton = hold["button"] if is_instance_valid(hold["button"]) else null

	if button != null and not button.disabled:
		button.disabled = true
		var button_ref: WeakRef = weakref(button)
		var restore:= func() -> void:
			var button_now: BaseButton = button_ref.get_ref()
			if button_now != null:
				button_now.disabled = false
		get_tree().create_timer(0.6).timeout.connect(restore)
	for down in [true, false]:
		var click:= InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_RIGHT
		click.pressed = down
		click.button_mask = MOUSE_BUTTON_MASK_RIGHT if down else 0
		click.position = hold["at"]
		click.global_position = hold["at"]
		Input.parse_input_event(click)



func _touch_dragging() -> bool:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	return scene.get("card_dragging") == true or scene.get("merc_dragging") == true



func _touch_open(target: Control) -> void:
	if not is_instance_valid(target) or not target.is_inside_tree():
		return
	if target.has_meta("detail"):
		DetailPopup.open(target)
		return
	var text:= _touch_tip_text(target)
	if text == "":
		return
	var lines:= text.split("\n", false)
	target.set_meta("detail", { "kind": "info", "title": lines[0] if lines.size() > 1 else "", "text": "\n".join(lines.slice(1)) if lines.size() > 1 else text })
	DetailPopup.open(target)
	target.remove_meta("detail")



func _touch_tip_text(target: Control) -> String:
	var text:= target.tooltip_text
	if text == "" and target.has_meta("node_tip"):
		text = str(target.get_meta("node_tip"))
	var kept:= PackedStringArray()
	for line in text.split("\n"):
		if line == L.t("glossary.link_detail") or line == L.t("glossary.link_list"):
			continue
		kept.append(line)
	return "\n".join(kept).strip_edges()



func _touch_info_of(top: Control) -> Control:
	var node: Node = top
	while node is Control:
		var control:= node as Control
		if control.has_meta("detail") or _touch_tip_text(control) != "":
			return control
		node = node.get_parent()
	return null



func _touch_button_of(top: Control) -> BaseButton:
	var node: Node = top
	while node is Control:
		if node is BaseButton:
			return node
		node = node.get_parent()
	return null




func touch_control_at(at: Vector2) -> Control:
	return top_control_at(get_tree(), at)



static func top_control_at(tree: SceneTree, at: Vector2) -> Control:
	var best: Array = [null, -1000000, -1]
	var order:= [0]
	_touch_walk(tree.root, at, 0, Rect2(), false, best, order)
	return best[0]


static func _touch_walk(node: Node, at: Vector2, layer: int, clip: Rect2, clipped: bool, best: Array, order: Array) -> void:
	if node is Window and node != node.get_tree().root:
		return
	if node is CanvasLayer:
		if not (node as CanvasLayer).visible:
			return
		layer = (node as CanvasLayer).layer
		clipped = false
	if node is CanvasItem and not (node as CanvasItem).visible:
		return
	if node is Control:
		var control:= node as Control
		var rect:= control.get_global_rect()
		order[0] += 1
		if control.mouse_filter != Control.MOUSE_FILTER_IGNORE and rect.has_point(at) and (not clipped or clip.has_point(at)):
			if layer > best[1] or (layer == best[1] and order[0] > best[2]):
				best[0] = control
				best[1] = layer
				best[2] = order[0]
		if control.clip_contents:
			clip = rect.intersection(clip) if clipped else rect
			clipped = true
	for child in node.get_children():
		_touch_walk(child, at, layer, clip, clipped, best, order)



func go_back() -> void:
	var tree:= get_tree()
	if DetailPopup.close(tree):
		return
	var scene:= tree.current_scene
	if scene != null and scene.scene_file_path.get_file().get_basename() == "title":
		_ask_quit(scene)
		return
	for pressed in [true, false]:
		var key:= InputEventKey.new()
		key.keycode = KEY_ESCAPE
		key.physical_keycode = KEY_ESCAPE
		key.pressed = pressed
		get_viewport().push_input(key)



func _ask_quit(host: Node) -> void:
	if host.get_node_or_null("QuitAsk") != null:
		return
	var dialog:= ConfirmationDialog.new()
	dialog.name = "QuitAsk"
	dialog.title = L.t("ui.touch.quit_title")
	dialog.dialog_text = L.t("ui.touch.quit_text")
	dialog.ok_button_text = L.t("ui.touch.quit_yes")
	dialog.cancel_button_text = L.t("ui.touch.quit_no")
	dialog.confirmed.connect(func(): get_tree().quit())
	dialog.canceled.connect(dialog.queue_free)
	host.add_child(dialog)
	dialog.popup_centered()
