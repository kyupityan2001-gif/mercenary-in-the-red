extends CanvasLayer
# 説明の固定と入れ子。Hotkeys が1つだけ持ち、毎フレーム tick を呼ぶ。
#   乗せる＝いつもの説明が出る（下線の言葉はすぐ、ほかは止まってから） → PIN 秒で固定（同じ見た目の写しに置き換わり、中の用語に触れる）
#   → 固定した説明の用語に乗せると、次の説明が重なって出る → これも PIN 秒で固定 …
# 用語の無い説明は固定しない（固定しても、中で触る物が無い）。
# 閉じる＝カーソルが外へ出て GRACE 秒（説明へ向かって動いている間は待つ）・Esc か右クリックで手前の1枚・外を押す。
# 出ている用語は、上に重ねた説明の中では触れない。だから同じ説明が何枚も重なる事は無い。

const PIN:= 0.6
const GRACE:= 0.17
const MOST:= 5
const WIDTH:= 420.0
const MARGIN:= 4.0
const CLICK_NEAR:= 24.0
const GOLD:= Color(1.0, 0.82, 0.35)
const OLD_EDGE:= Color(0.55, 0.5, 0.38)

# 下から順。{ panel, labels: 用語を触れる文, seen: もう出ている用語, word: 出した用語, since, pinned, deep: 中に用語があるか }
var layers: Array = []
# Hotkeys が持つ1つ（台本から Hotkeys の名前で呼べない動かし方があるので、ここから引く）
static var one: CanvasLayer = null
var _root_key: Array = []
var _clicked_at:= Vector2.INF
var _waiting:= { "key": [], "since": 0, "deep": false }
var _off_since:= -1
var _nearest:= INF
var _place: Array = []
# Esc で閉じた物。カーソルがそこを離れるまで、また開かない
var _shut_word:= ""
var _shut_root: Array = []
var _over: Control = null


func _init() -> void:
	name = "TipStack"
	layer = 127
	one = self


func _ready() -> void:
	_over = Control.new()
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.set_anchors_preset(Control.PRESET_FULL_RECT)
	_over.z_index = 1
	_over.draw.connect(_draw_over)
	add_child(_over)


# root＝いま出ている、いつもの説明。{ key, node: 写す元, rect }。無ければ {}
# place＝場面が変わった事を知る印。変わったら全部閉じる
func tick(root: Dictionary, place: Array) -> void:
	if place != _place or UI.tips_hushed:
		close_from(0)
	_place = place
	if layers.is_empty():
		_wait_root(root)
	elif not Settings.touch_mode():
		_follow(root)
	UI.tips_locked = not layers.is_empty()
	_over.queue_redraw()


func _wait_root(root: Dictionary) -> void:
	if root.is_empty() or root["key"] != _shut_root:
		_shut_root = []
	if root.is_empty() or _shut_root != [] or Settings.touch_mode() or Settings.tip_mode != UI.TIP_WAIT:
		_waiting = { "key": [], "since": 0, "deep": false }
		return
	if _waiting["key"] != root["key"]:
		_waiting = { "key": root["key"], "since": Time.get_ticks_msec(), "deep": _root_words(root["node"]), "rect": root["rect"] }
	_waiting["rect"] = root["rect"]
	if _waiting["deep"] and _passed(_waiting["since"]) >= PIN:
		_pin_root(root)


func _follow(root: Dictionary) -> void:
	var mouse:= UI.mouse_at
	var inside:= _inside(mouse)
	var kept:= inside
	if inside + 1 < layers.size():
		var next: Dictionary = layers[inside + 1]
		var on_source: bool = word_at(inside, mouse) == next["word"] if inside >= 0 \
			else (not root.is_empty() and root["key"] == _root_key) or mouse.distance_to(_clicked_at) <= CLICK_NEAR
		if on_source:
			kept = inside + 1
	if kept + 1 < layers.size():
		var leaving: Dictionary = layers[kept + 1]
		var away:= _distance(leaving["panel"], mouse)
		if _off_since < 0 or away < _nearest - 0.5:
			_off_since = Time.get_ticks_msec()
			_nearest = away
		if not leaving["pinned"] or _passed(_off_since) >= GRACE:
			close_from(kept + 1)
	else:
		_off_since = -1
		_nearest = INF
	if layers.is_empty():
		return
	if inside == layers.size() - 1:
		var word:= word_at(inside, mouse)
		if word != _shut_word:
			_shut_word = ""
		if word != "" and _shut_word == "":
			_open_word(word, mouse, false)
	var top: Dictionary = layers[-1]
	if not top["pinned"] and top["deep"] and _passed(top["since"]) >= PIN:
		_set_pinned(top)
	for i in layers.size():
		(layers[i]["panel"] as Control).mouse_default_cursor_shape = Control.CURSOR_HELP if i == inside and word_at(i, mouse) != "" else Control.CURSOR_ARROW


# 押した・Esc を押した。使ったら true（下の画面には渡さない）
func take_input(event: InputEvent) -> bool:
	if layers.is_empty():
		return false
	if event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			_shut_top()
			return true
		return false
	if not (event is InputEventMouseButton) or not event.pressed:
		return false
	var button: int = event.button_index
	if button != MOUSE_BUTTON_LEFT and button != MOUSE_BUTTON_RIGHT:
		return false
	var inside:= _inside(event.position)
	if inside < 0:
		close_from(0)
		return Settings.touch_mode()
	if button == MOUSE_BUTTON_RIGHT:
		_shut_top()
		return true
	var word:= word_at(inside, event.position)
	if word != "":
		if inside + 1 < layers.size() and layers[inside + 1]["word"] == word:
			_set_pinned(layers[inside + 1])
		else:
			close_from(inside + 1)
			_open_word(word, event.position, true)
	return true


func _shut_top() -> void:
	_shut_word = layers[-1]["word"]
	_shut_root = _root_key if layers.size() == 1 else []
	close_from(layers.size() - 1)


# 画面の中の用語を押した時。待たずに固定して出す
func open_clicked(word: String, at: Vector2) -> void:
	close_from(0)
	if Glossary.meaning_of(word) == "":
		return
	_open_word(word, at, true)
	_clicked_at = at
	UI.tips_locked = true


func close_from(index: int) -> void:
	while layers.size() > maxi(index, 0):
		var gone: Dictionary = layers.pop_back()
		if is_instance_valid(gone["panel"]):
			gone["panel"].hide()
			gone["panel"].queue_free()
	_off_since = -1
	_nearest = INF
	if layers.is_empty():
		_root_key = []
		_clicked_at = Vector2.INF
		_waiting = { "key": [], "since": 0, "deep": false }
	_paint()


# その場所にある、触れる用語（中で使う名前でなく、いまの言語の見える言葉）
func word_at(index: int, at: Vector2) -> String:
	if index < 0 or index >= layers.size() or not layers[index]["pinned"] or layers.size() > MOST:
		return ""
	for rich: RichTextLabel in layers[index]["labels"]:
		if rich.get_global_rect().has_point(at):
			return rich.get_tooltip(at - rich.global_position)
	return ""


func _inside(at: Vector2) -> int:
	for i in range(layers.size() - 1, -1, -1):
		if layers[i]["pinned"] and (layers[i]["panel"] as Control).get_global_rect().has_point(at):
			return i
	return -1


func _passed(since: int) -> float:
	return (Time.get_ticks_msec() - since) / 1000.0


static func _distance(panel: Control, at: Vector2) -> float:
	var rect:= panel.get_global_rect()
	return at.distance_to(at.clamp(rect.position, rect.end))


# ---------------------------------------------------------------- 作る

# いつもの説明を、同じ場所・同じ見た目の写しに置き換える
func _pin_root(root: Dictionary) -> void:
	var panel: PanelContainer
	var style: StyleBox
	var source: Node = root["node"]
	if source is Label:
		panel = PanelContainer.new()
		style = (source.get_parent() as Window).get_theme_stylebox("panel")
		if root.has("style"):
			style = root["style"]
		var label:= source.duplicate(0) as Label
		# 標準の説明の種類のままだと、文の切り詰めがもう一度かかる
		label.theme_type_variation = &""
		label.add_theme_font_override("font", source.get_theme_font("font"))
		label.add_theme_font_size_override("font_size", source.get_theme_font_size("font_size"))
		label.add_theme_color_override("font_color", source.get_theme_color("font_color"))
		label.add_theme_constant_override("line_spacing", source.get_theme_constant("line_spacing"))
		label.modulate.a = 1.0
		label.size_flags_vertical = Control.SIZE_FILL
		label.custom_minimum_size = source.size
		panel.add_child(label)
	else:
		panel = source.duplicate(DUPLICATE_SCRIPTS) as PanelContainer
		_copy_values(source, panel)
		style = (source as Control).get_theme_stylebox("panel")
		panel.top_level = false
		panel.z_index = 0
		panel.show()
	_root_key = root["key"]
	var seen:= _explained(_all_text(source))
	_add_layer(panel, style, "", seen)
	_set_pinned(layers[-1])
	var rect: Rect2 = root["rect"]
	panel.size = rect.size
	panel.position = rect.position


func _open_word(word: String, at: Vector2, pinned: bool) -> void:
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.set_corner_radius_all(6)
	style.set_content_margin_all(10)
	style.set_border_width_all(1)
	var label:= UI.make_label(L.t("glossary.note_line", { "word": word, "text": Glossary.meaning_of(word) }), 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# 幅を先に決めてから並べる（後から決めると、1文字ずつ折り返した高さのまま残る）
	var font:= label.get_theme_font("font")
	var wide:= 0.0
	for line in label.text.split("\n"):
		wide = maxf(wide, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(16)).x)
	label.custom_minimum_size.x = minf(wide + 4.0, WIDTH)
	label.size.x = label.custom_minimum_size.x
	panel.add_child(label)
	var seen: PackedStringArray = [word]
	if not layers.is_empty():
		seen.append_array(layers[-1]["seen"])
	_add_layer(panel, style, word, seen)
	if pinned:
		_set_pinned(layers[-1])
	panel.reset_size()
	_set_place(panel, at)
	_settle.call_deferred(panel, at)


func _settle(panel: Variant, at: Vector2) -> void:
	if is_instance_valid(panel):
		panel.reset_size()
		_set_place(panel, at)


func _add_layer(panel: PanelContainer, style: StyleBox, word: String, seen: PackedStringArray) -> void:
	panel.theme = UI.make_theme()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var flat: StyleBoxFlat = style.duplicate() if style is StyleBoxFlat else null
	if flat == null:
		flat = StyleBoxFlat.new()
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			flat.set_content_margin(side, style.get_margin(side))
	else:
		# 縁を太くしても、中の文が動かないようにする
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			flat.set_content_margin(side, style.get_margin(side))
	# 手前の説明ほど、面を少し明るくして見分ける
	flat.bg_color = Color(0.05, 0.055, 0.08).lightened(0.05 * layers.size())
	panel.add_theme_stylebox_override("panel", flat)
	add_child(panel)
	var labels: Array = []
	_quiet(panel)
	for node in panel.find_children("*", "Label", true, false):
		if node.name != &"FlavorText":
			var rich:= _link(node, seen)
			if rich != null:
				labels.append(rich)
	layers.append({ "panel": panel, "labels": labels, "seen": seen, "word": word, "since": Time.get_ticks_msec(), "pinned": false, "deep": not labels.is_empty() })
	_paint()


func _set_pinned(item: Dictionary) -> void:
	item["pinned"] = true
	(item["panel"] as Control).mouse_filter = Control.MOUSE_FILTER_STOP
	for rich: RichTextLabel in item["labels"]:
		rich.show()
		(rich.get_parent() as Label).self_modulate.a = 0.0
	_paint()


# いちばん手前だけ、金の縁にする。次の説明を出した用語は、地を光らせる
func _paint() -> void:
	for i in layers.size():
		var lit: String = layers[i + 1]["word"] if i + 1 < layers.size() else ""
		for rich: RichTextLabel in layers[i]["labels"]:
			var text: String = rich.get_meta("plain")
			if lit != "":
				var head:= "[hint=%s]" % lit
				text = text.replace(head, head + "[bgcolor=#ffd87a50]").replace("%s[/color][/hint]" % lit, "%s[/color][/bgcolor][/hint]" % lit)
			if rich.text != text:
				rich.text = text
		var flat:= (layers[i]["panel"] as Control).get_theme_stylebox("panel") as StyleBoxFlat
		flat.border_color = GOLD if i == layers.size() - 1 and layers[i]["pinned"] else OLD_EDGE
		flat.set_border_width_all(2 if layers[i]["pinned"] else 1)


# 文（Label）の上に、用語に印の付いた同じ文を重ねる。用語が無ければ null
func _link(label: Label, seen: PackedStringArray) -> RichTextLabel:
	if not label.visible or not _has_word(label.text, seen):
		return null
	var old:= label.get_node_or_null("BadTint")
	if old != null:
		label.remove_child(old)
		old.queue_free()
		label.self_modulate.a = 1.0
	label.set_meta("bad_watch", true)
	var rich:= RichTextLabel.new()
	rich.name = "Linked"
	rich.bbcode_enabled = true
	rich.scroll_active = false
	rich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rich.set_meta(UI.SMALL_OK, "下の Label と同じ大きさ")
	rich.set_anchors_preset(Control.PRESET_FULL_RECT)
	rich.autowrap_mode = label.autowrap_mode
	rich.horizontal_alignment = label.horizontal_alignment
	rich.vertical_alignment = label.vertical_alignment
	rich.add_theme_font_override("normal_font", label.get_theme_font("font"))
	rich.add_theme_font_size_override("normal_font_size", label.get_theme_font_size("font_size"))
	rich.add_theme_color_override("default_color", label.get_theme_color("font_color"))
	rich.add_theme_constant_override("line_separation", label.get_theme_constant("line_spacing"))
	rich.text = UI.tint_bad(Glossary.mark(label.text, Glossary.WORD, seen))
	rich.set_meta("plain", rich.text)
	rich.hide()
	label.add_child(rich)
	return rich


static func _has_word(text: String, seen: PackedStringArray) -> bool:
	for word in Glossary.find_linked(text):
		if not seen.has(word):
			return true
	return false


# その文の中に、もう意味まで書いてある用語（1行目がその用語だけなら、その用語の説明）
static func _explained(text: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for word in Glossary.find_linked(text):
		# 道の名前は、題名だけで中身がまだ出ていない時は触れるままにする
		if text.contains(Glossary.short_of(word)) or (text.get_slice("\n", 0).strip_edges() == word and not Glossary.is_path_name(word)):
			out.append(word)
	return out


static func _root_words(source: Node) -> bool:
	return _has_word(_all_text(source), _explained(_all_text(source)))


static func _all_text(source: Node) -> String:
	if source is Label:
		return source.text
	var lines: PackedStringArray = []
	for label: Label in source.find_children("*", "Label", true, false):
		if label.visible and label.name != &"FlavorText":
			lines.append(label.text)
	return "\n".join(lines)


static func _quiet(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			child.tooltip_text = ""
		_quiet(child)


# duplicate は、台本の中の値（印の絵など）を写さない
static func _copy_values(from: Node, to: Node) -> void:
	if from.get_script() != null:
		for item in from.get_property_list():
			if int(item["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
				to.set(item["name"], from.get(item["name"]))
	for i in mini(from.get_child_count(), to.get_child_count()):
		_copy_values(from.get_child(i), to.get_child(i))


# 親の説明の外側の、カーソルにいちばん近い辺に付ける。ほかの説明や画面の端にかかる所は避ける
func _set_place(panel: Control, at: Vector2) -> void:
	var screen:= get_viewport().get_visible_rect().size
	var mine:= panel.size
	var below:= [Rect2(at - Vector2(10, 12), Vector2(20, 24))]
	for item in layers:
		if item["panel"] == panel:
			break
		below.append((item["panel"] as Control).get_global_rect())
	var parent: Rect2 = below[-1]
	var spots: Array = [Vector2(at.x - 24, parent.end.y), Vector2(at.x - 24, parent.position.y - mine.y),
		Vector2(parent.end.x, at.y - 20), Vector2(parent.position.x - mine.x, at.y - 20)]
	var best:= Vector2.ZERO
	var best_cost:= INF
	for spot: Vector2 in spots:
		var put:= spot.clamp(Vector2.ONE * MARGIN, (screen - mine - Vector2.ONE * MARGIN).max(Vector2.ONE * MARGIN))
		var rect:= Rect2(put, mine)
		var cost:= at.distance_to(at.clamp(rect.position, rect.end))
		for other: Rect2 in below:
			cost += rect.intersection(other).get_area() * 0.05
		if cost < best_cost:
			best_cost = cost
			best = put
	panel.position = best


# ---------------------------------------------------------------- 進み具合と、どの用語から出たかの印

func _draw_over() -> void:
	if layers.is_empty():
		if _waiting["deep"]:
			_draw_bar(_waiting["rect"], _passed(_waiting["since"]))
	elif not layers[-1]["pinned"] and layers[-1]["deep"]:
		_draw_bar((layers[-1]["panel"] as Control).get_global_rect(), _passed(layers[-1]["since"]))


func _draw_bar(rect: Rect2, passed: float) -> void:
	var line:= Rect2(rect.position.x, rect.end.y, rect.size.x, 3.0)
	_over.draw_rect(line, Color(0.05, 0.05, 0.08, 0.8))
	_over.draw_rect(Rect2(line.position, Vector2(line.size.x * clampf(passed / PIN, 0.0, 1.0), 3.0)), GOLD)
