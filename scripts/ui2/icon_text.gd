class_name IconText
extends RefCounted
# 文の中の「名前」（装備・備品・仕込み・使い切りの品・腰袋の品・カード）を、アイコン付きの書き方にする。
# RichTextLabel の bbcode を返す。カードは、小さな札（色の付いた枠に名前）にする。

static var _names:= {}
static var _ready:= false
# 傭兵の名前 → 絵と説明（出来事の文に名前が出たとき、どの傭兵か分かるように）
static var _mercs:= {}

const CARD_BG:= Color("#3a2f4a")
const CURSE_BG:= Color("#5a2626")
const CARD_INK:= Color("#f4ead6")


static func _build() -> void:
	if _ready:
		return
	_ready = true
	for id in Equipment.ITEMS:
		var icon:= Equipment.icon(id)
		_add(Equipment.item_name(id), { "kind": "item", "from": "gear", "id": id, "icon": icon.resource_path if icon != null else "" })
	for id in Supplies.SUPPLIES:
		_add(Supplies.supply_name(id), { "kind": "supply", "from": "supply", "id": id, "icon": _icon_path(id) })
	for id in Fittings.FITTINGS:
		_add(Fittings.fitting_name(id), { "kind": "fitting", "from": "fitting", "id": id, "icon": _icon_path(id) })
	for id in Consumables.ITEMS:
		_add(Consumables.item_name(id), { "kind": "item", "from": "consumable", "id": id, "icon": _icon_path(id) })
	for id in Pouch.ITEMS:
		_add(Pouch.item_name(id), { "kind": "item", "from": "pouch", "id": id, "icon": _icon_path(String(Pouch.ITEMS[id].get("icon", id))) })
	for path in [Merc.WOUND_CARD, Merc.NIGHTMARE_CARD, Merc.BURDEN_CARD, Merc.DREAD_CARD, Merc.BOND_CARD]:
		add_card(load(path) as CardData)
	for id in Ev313.JUNK_IDS:
		add_card(Ev313.junk_card(id))


static func _add(name: String, info: Dictionary) -> void:
	if name != "" and not _names.has(name):
		_names[name] = info


static func _icon_path(id: String) -> String:
	var texture:= Icons.texture(id)
	return texture.resource_path if texture != null else ""


# 出来事の中で名前の出るカード（教わる札など）を足す
static func add_card(card: CardData) -> void:
	if card == null:
		return
	_build()
	var curse: bool = card.unplayable if "unplayable" in card else false
	_names[card.shown_name()] = { "kind": "card", "curse": curse, "icon": CardView.art_path(card), "card": card }


# 出来事の中身（context）にあるカードを覚える
static func learn_context(context: Dictionary) -> void:
	_build()
	_mercs = {}
	for merc in context.get("party", []):
		if merc is Merc:
			_learn_merc(merc)
	for value in context.values():
		if value is Merc:
			_learn_merc(value)
	for value in context.values():
		if value is CardData:
			add_card(value)
		elif value is String and String(value).begins_with("res://cards/") and ResourceLoader.exists(value):
			add_card(load(value) as CardData)


static func _learn_merc(merc: Merc) -> void:
	if merc == null:
		return
	var name:= MercTypes.shown_name(merc.display_name)
	if name == "":
		return
	_mercs[name] = { "icon": merc._image_file(), "hint": "%s　%s %s" % [name, merc.job_name, "★".repeat(merc.tier)] }


static func _with_mercs(text: String, size: int) -> String:
	if _mercs.is_empty():
		return text
	var names: Array = _mercs.keys()
	# 長い名前から先に（短い名前が長い名前の一部のときに、取り違えない）
	names.sort_custom(func(a, b): return String(a).length() > String(b).length())
	var marks:= {}
	for i in names.size():
		var name: String = names[i]
		if not text.contains(name):
			continue
		var mark:= "\u0001%d\u0002" % i
		text = text.replace(name, mark)
		var info: Dictionary = _mercs[name]
		var icon:= String(info["icon"])
		var img:= "[img height=%d]%s[/img]" % [size + 16, icon] if ResourceLoader.exists(icon) else ""
		marks[mark] = "[hint=\"%s\"]%s[u]%s[/u][/hint]" % [UI.strip_bad(String(info["hint"])).replace("]", "").replace("\"", ""), img, name]
	for mark in marks:
		text = text.replace(mark, marks[mark])
	return text


static func bbcode(text: String, size: int = 13, short: bool = false) -> String:
	_build()
	var out:= ""
	var known_seen:= false
	var rest:= _with_mercs(text.replace("[", "［").replace("]", "］"), size)
	while true:
		var open:= rest.find("「")
		if open < 0:
			out += rest
			break
		var close:= rest.find("」", open + 1)
		if close < 0:
			out += rest
			break
		var name:= rest.substr(open + 1, close - open - 1)
		out += rest.left(open)
		out += _piece(name, size)
		rest = rest.substr(close + 1)
		# 短く書くとき：品やカードのすぐあとの説明（「（使えない）」「（効果…）」）は省く（アイコンで分かる）
		if short and _names.has(name):
			known_seen = true
			if rest.begins_with("（"):
				var paren_end:= _paren_end(rest)
				var inside:= rest.substr(1, paren_end - 1)
				# 格（並・上質・逸品など、短いもの）は残す
				if inside.length() > 3:
					rest = rest.substr(paren_end + 1)
	# 短く書くとき：品の名前のあとの「: 説明」は省く
	if short and known_seen:
		for mark in ["を得る: ", "を得る："]:
			var at:= out.find(mark)
			if at >= 0:
				out = out.left(at + 3)
	return out


static func _paren_end(text: String) -> int:
	var depth:= 0
	for i in text.length():
		var c:= text[i]
		if c == "（":
			depth += 1
		elif c == "）":
			depth -= 1
			if depth == 0:
				return i
	return text.length() - 1


static func _piece(name: String, size: int) -> String:
	if not _names.has(name):
		return "「%s」" % name
	var info: Dictionary = _names[name]
	var px:= size + 9
	var icon:= String(info.get("icon", ""))
	var img:= "[img=%dx%d]%s[/img]" % [px, px, icon] if icon != "" and ResourceLoader.exists(icon) else ""
	var about:= _hint_of(name, info)
	if info["kind"] == "card":
		# カードは［名前］の色文字（呪い・使えない札は赤茶、ふつうの札は紫）。帯にすると上下の行に掛かる
		var ink: Color = Color("#8a2b22") if info.get("curse", false) else Color("#4a3470")
		var small:= "[img height=%d]%s[/img]" % [size + 2, icon] if img != "" else ""
		return _with_hint(about, "%s[b][color=#%s]［%s］[/color][/b]" % [small, ink.to_html(false), name])
	return _with_hint(about, "%s[b]%s[/b]" % [img, name])


# カーソルを合わせたときに出す、その品・カードの説明
static func _hint_of(name: String, info: Dictionary) -> String:
	var id:= String(info.get("id", ""))
	var text:= ""
	match String(info.get("from", "")):
		"gear":
			text = Equipment.describe_with_flavor(id)
		"supply":
			text = Supplies.text_with_flavor(id)
		"fitting":
			text = Fittings.fitting_text(id)
		"consumable":
			text = Consumables.text(id)
		"pouch":
			text = Pouch.text(id)
	if info.get("card") is CardData:
		text = (info["card"] as CardData).describe_for_tier(1)
	return "%s\n%s" % [name, text] if text != "" else ""


static func _with_hint(about: String, body: String) -> String:
	if about == "":
		return body
	var safe:= about.replace("[", "［").replace("]", "］").replace("\"", "”")
	return "[hint=\"%s\"]%s[/hint]" % [UI.strip_bad(safe), body]


static func label(text: String, size: int, color: Color, width: float, short: bool = false) -> RichTextLabel:
	var rich:= RichTextLabel.new()
	rich.bbcode_enabled = true
	rich.fit_content = true
	rich.scroll_active = false
	rich.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rich.custom_minimum_size.x = width
	rich.mouse_filter = Control.MOUSE_FILTER_PASS
	rich.set_meta(UI.SMALL_OK, "日誌の書き込み（見本の大きさに合わせる）")
	rich.add_theme_font_size_override("normal_font_size", size)
	rich.add_theme_font_size_override("bold_font_size", size)
	rich.add_theme_color_override("default_color", color)
	rich.add_theme_constant_override("outline_size", 0)
	rich.add_theme_constant_override("line_separation", 4)
	rich.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	# 日誌の字（明朝）にそろえる
	var probe:= Label.new()
	UI.use_title_font(probe)
	var font:= probe.get_theme_font("font")
	probe.free()
	# 英語の題字の字体は全部大文字なので、本文には使わない
	if font != null and L.lang != "en":
		rich.add_theme_font_override("normal_font", font)
		rich.add_theme_font_override("bold_font", font)
	rich.text = bbcode(text, size, short)
	rich.tooltip_text = text
	return rich


# 文の中に、使えないカード（呪い・悪夢など）の名前があるか
static func mentions_curse(text: String) -> bool:
	_build()
	for name in _names:
		if _names[name].get("kind", "") == "card" and _names[name].get("curse", false) and text.contains("「%s」" % name):
			return true
	return false
