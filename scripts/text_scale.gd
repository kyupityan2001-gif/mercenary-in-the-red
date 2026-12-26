class_name TextScale
extends Node
# 文字の大きさ：オプションの「文字」タブの設定で、場所ごとに文字を大きくする。
# 足された Label・Button・RichTextLabel の文字の大きさを、もとの大きさ×倍率にする。

const BOTTOM_NAMES:= ["HandRow", "BottomRow", "CampBand", "BottomBar", "RestBottom", "PromotionBottom", "LastingTray"]
const TOP_NAMES:= ["TopHeader", "TopBar"]

var _pending: Array = []


func _ready() -> void:
	get_tree().node_added.connect(_on_added)


static func active() -> bool:
	for area in Settings.TEXT_AREAS:
		if int(Settings.text_scale.get(area, 100)) != 100:
			return true
	return false


func _on_added(node: Node) -> void:
	if not (node is Label or node is Button or node is RichTextLabel):
		return
	if _pending.is_empty():
		call_deferred("_flush")
	_pending.append(node)


func _flush() -> void:
	var list:= _pending
	_pending = []
	var scaled:= active()
	for node in list:
		if is_instance_valid(node) and node.is_inside_tree():
			drop_dark_shadow(node)
			if scaled:
				apply(node)


# 濃い字に黒い影や縁を重ねると、二重につぶれて読めない（酒場の「名のある傭兵」の札）。どの画面でも必ず外す
const DARK_TEXT:= 0.25

static func drop_dark_shadow(node: Control) -> void:
	if not (node is Label or node is RichTextLabel):
		return
	var color: Color = node.get_theme_color("default_color" if node is RichTextLabel else "font_color")
	if color.get_luminance() >= DARK_TEXT:
		return
	if node.get_theme_color("font_shadow_color").get_luminance() < DARK_TEXT:
		node.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	if node.get_theme_constant("outline_size") > 0 and node.get_theme_color("font_outline_color").get_luminance() < DARK_TEXT:
		node.add_theme_constant_override("outline_size", 0)


static func refresh_all() -> void:
	_walk((Engine.get_main_loop() as SceneTree).root)


static func _walk(node: Node) -> void:
	if node is Label or node is Button or node is RichTextLabel:
		apply(node)
	for child in node.get_children():
		_walk(child)


static func factor_of(node: Node) -> float:
	var card:= false
	var area:= ""
	var at:= node
	while at != null:
		if at.has_meta("ts_card"):
			card = true
		var name:= String(at.name)
		if area == "":
			if name == "OptionsMenu":
				area = "options"
			elif name in TOP_NAMES:
				area = "top"
			elif name in BOTTOM_NAMES:
				area = "bottom"
		at = at.get_parent()
	var f: float = Settings.text_scale.get("all", 100) / 100.0
	f *= Settings.text_scale.get("cards" if card else "ui", 100) / 100.0
	if area != "" and not card:
		f *= Settings.text_scale.get(area, 100) / 100.0
	return f


static func apply(node: Control) -> void:
	var keys: Array = ["normal_font_size", "bold_font_size", "italics_font_size", "mono_font_size"] if node is RichTextLabel else ["font_size"]
	var f:= factor_of(node)
	for key in keys:
		var base_key: String = "ts_base_" + key
		var set_key: String = "ts_set_" + key
		var now: int = node.get_theme_font_size(key)
		var base: int
		if node.has_meta(base_key) and int(node.get_meta(set_key, -1)) == now:
			base = int(node.get_meta(base_key))
		else:
			base = now
		if f == 1.0 and not node.has_meta(base_key):
			continue
		var want: int = maxi(roundi(base * f), 1)
		node.set_meta(base_key, base)
		node.set_meta(set_key, want)
		if want != now:
			node.add_theme_font_size_override(key, want)
