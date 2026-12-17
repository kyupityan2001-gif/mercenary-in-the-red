class_name MedalToast
extends RefCounted
# 勲章の知らせ：勲章を取った瞬間、どの画面でも右下に出す（Steam の実績のように）。
# 右からすっと入る（0.3秒）→ 4秒ほど止まる → 0.5秒で消える。2つ以上なら1つずつ順番に。押すと閉じる。

const GOLD:= Color(1.0, 0.82, 0.36)
const INK:= Color(0.95, 0.91, 0.82)
const SIZE:= Vector2(400, 116)
const HOLD:= 4.0

static var waiting: Array = []
static var showing:= false


# id は勲章の名前、または { "head", "title", "text", "icon"(Texture2D), "red" } の知らせ
static func queue(id) -> void:
	if DisplayServer.get_name() == "headless":
		return
	waiting.append(id)
	if not showing:
		showing = true
		_next.call_deferred()


static func _next() -> void:
	if waiting.is_empty():
		showing = false
		return
	var tree:= Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		waiting.clear()
		showing = false
		return
	showing = true
	var id = waiting.pop_front()
	var note: Dictionary = id if id is Dictionary else {}
	var red: bool = note.get("red", false)
	var layer:= CanvasLayer.new()
	layer.name = "MedalToast"
	layer.layer = 120
	tree.root.add_child(layer)
	var view: Vector2 = tree.root.get_visible_rect().size
	var panel:= PanelContainer.new()
	var box:= StyleBoxFlat.new()
	box.bg_color = Color(0.2, 0.14, 0.07, 0.96)
	box.border_color = Color(0.95, 0.4, 0.3) if red else GOLD
	box.set_border_width_all(2)
	box.set_corner_radius_all(8)
	box.shadow_color = Color(0.9, 0.3, 0.2, 0.35) if red else Color(1, 0.78, 0.3, 0.35)
	box.shadow_size = 10
	box.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", box)
	panel.custom_minimum_size = SIZE
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(panel)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	var icon:= TextureRect.new()
	icon.texture = note.get("icon", null) if note.has("icon") else load("res://images/ui/medal.png")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(64, 80)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.custom_minimum_size.x = SIZE.x - 110
	row.add_child(column)
	var head:= Label.new()
	head.text = String(note.get("head", "")) if not note.is_empty() else L.t("medal_toast.head")
	head.add_theme_font_size_override("font_size", 15)
	head.add_theme_color_override("font_color", Color(1, 0.55, 0.45) if red else GOLD)
	column.add_child(head)
	var name_label:= Label.new()
	name_label.text = String(note.get("title", "")) if not note.is_empty() else Records.medal_name(id)
	name_label.add_theme_font_size_override("font_size", 24)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	UI.use_title_font(name_label)
	column.add_child(name_label)
	var how:= Label.new()
	how.text = String(note.get("text", "")) if not note.is_empty() else Records.medal_text(id)
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	how.max_lines_visible = 2
	how.add_theme_font_size_override("font_size", 13)
	how.add_theme_color_override("font_color", INK)
	column.add_child(how)
	panel.reset_size()
	var rest:= Vector2(view.x - panel.size.x - 20, view.y - panel.size.y - 24)
	panel.position = rest + Vector2(panel.size.x + 40, 0)
	Sfx.play("dismiss" if red else "honor_fanfare")
	var done:= func():
		if is_instance_valid(layer):
			layer.queue_free()
		_next.call_deferred()
	var tween:= panel.create_tween()
	tween.tween_property(panel, "position", rest, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_interval(HOLD)
	tween.tween_property(panel, "modulate:a", 0.0, 0.5)
	tween.tween_callback(done)
	panel.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			tween.kill()
			done.call())
