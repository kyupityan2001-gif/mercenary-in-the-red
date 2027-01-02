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


# いまの出来事に出てくる品の名前（かぎ括弧の無い文でも、説明を付ける）
static var _here:= {}
static var _lang:= ""
static var _quoted: RegEx = null


static func _build() -> void:
	if _ready and _lang == L.lang:
		return
	_ready = true
	_lang = L.lang
	_names = {}
	_here = {}
	_quoted = RegEx.create_from_string("「([^「」]+)」|\"([^\"]+)\"|“([^“”]+)”")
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
	for id in Traits.TRAITS:
		_add(Traits.trait_name(id), { "kind": "trait", "from": "trait", "id": id })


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
	_here = {}
	for value in context.values():
		_learn_things(value)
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


# 出来事の中身にある品の id から、いま出てくる名前を覚える
static func _learn_things(value: Variant) -> void:
	if value is Array:
		for one in value:
			_learn_things(one)
	elif value is Dictionary:
		for one in value.values():
			if one is String:
				_learn_things(one)
	elif value is String or value is StringName:
		var id:= String(value)
		var name:= ""
		if Equipment.ITEMS.has(id):
			name = Equipment.item_name(id)
		elif Supplies.SUPPLIES.has(id):
			name = Supplies.supply_name(id)
		elif Fittings.FITTINGS.has(id):
			name = Fittings.fitting_name(id)
		elif Consumables.ITEMS.has(id):
			name = Consumables.item_name(id)
		elif Pouch.ITEMS.has(id):
			name = Pouch.item_name(id)
		elif id != "" and not id.begins_with("res://") and ResourceLoader.exists(Paths.card_path(id)):
			add_card(load(Paths.card_path(id)) as CardData)   # 教わるカード
		if _names.has(name):
			_here[name] = true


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
	var slots:= {}
	var rest:= text.replace("[", "［").replace("]", "］")
	# 括弧で囲んだ品・カード・素質の名前
	var from:= 0
	while true:
		var hit:= _quoted.search(rest, from)
		if hit == null:
			break
		var name:= hit.get_string(1) + hit.get_string(2) + hit.get_string(3)
		if not _names.has(name):
			from = hit.get_start() + 1
			continue
		var slot:= "\u0003%d\u0004" % slots.size()
		slots[slot] = _piece(name, size)
		var after:= rest.substr(hit.get_end())
		# 短く書くとき：すぐあとの説明（「（使えない）」など）は省く。格（並・上質・逸品など、短いもの）は残す
		if short and after.begins_with("（") and _paren_end(after) > 4:
			after = after.substr(_paren_end(after) + 1)
		rest = rest.left(hit.get_start()) + slot + after
		from = hit.get_start() + slot.length()
	# 囲みの無い、この出来事の品の名前（長い名前から）
	var here: Array = _here.keys()
	here.sort_custom(func(a, b): return String(a).length() > String(b).length())
	for name: String in here:
		if rest.contains(name):
			var slot:= "\u0003%d\u0004" % slots.size()
			slots[slot] = _piece(name, size)
			rest = rest.replace(name, slot)
	rest = _with_mercs(rest, size)
	for slot in slots:
		rest = rest.replace(slot, slots[slot])
	return rest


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
		"trait":
			text = Traits.trait_text(id)
	if info.get("card") is CardData:
		text = (info["card"] as CardData).describe_for_tier(1)
	# 装備の説明には、悪い効果を赤くする印が入っている。hint の中では色にできないので外す
	text = text.replace(UI.BAD_OPEN, "").replace(UI.BAD_CLOSE, "")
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
