class_name TavernView
extends RefCounted
# 町の酒場（新しい画面）：上に客の噂、まん中に雇える傭兵の胸像、右に依頼の貼り紙、下の帯に選んだ傭兵の詳しいこと。
# 箱は使わず、背景の上に影つきの文字と細い金の線で見せる。

const GOLD:= Color(1.0, 0.82, 0.36)
const GOLD_LINE:= Color(0.86, 0.68, 0.3, 0.85)
const INK:= Color(0.95, 0.91, 0.82)
const DIM:= Color(0.7, 0.66, 0.58)
const PAPER:= Color(0.86, 0.78, 0.6)
const PAPER_INK:= Color(0.24, 0.17, 0.1)
const PIN:= Color(0.75, 0.16, 0.14)
const CUSTOMER:= "res://images/town/keeper_tavern.png"
# 酒場の客が話す tips の数（camp.tavern.tip_0 〜）
const TIPS:= 13
const MUG:= "res://images/ui/tavern.png"
const POSTER_W:= 330.0
const BAND_H:= 150.0


static func fill(camp: Control) -> void:
	var view: Vector2 = camp.get_viewport_rect().size
	var w: float = view.x - 32.0
	var h: float = maxf(view.y - 150.0, 440.0)
	var canvas:= Control.new()
	canvas.name = "TavernCanvas"
	canvas.custom_minimum_size = Vector2(w, h)
	canvas.mouse_filter = Control.MOUSE_FILTER_PASS
	camp.store_box.add_child(canvas)
	var state:= { "pick": -1 }
	var band:= Control.new()
	band.name = "TavernBand"
	band.position = Vector2(0, h - BAND_H)
	band.size = Vector2(w, BAND_H)
	band.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas.add_child(band)
	var left_w: float = w - POSTER_W - 30.0
	_build_rumor(canvas, left_w)
	var show_band:= func(index: int) -> void:
		_fill_band(camp, band, index, w)
	_build_mercs(camp, canvas, left_w, h, state, show_band)
	_build_posters(camp, canvas, w, h)
	var line:= Control.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.position = Vector2(0, h - BAND_H - 6)
	line.size = Vector2(w, 2)
	line.draw.connect(func(): line.draw_line(Vector2(0, 1), Vector2(w * 0.7, 1), Color(GOLD_LINE.r, GOLD_LINE.g, GOLD_LINE.b, 0.4), 1.0))
	canvas.add_child(line)
	_fill_band(camp, band, -1, w)


static func _text(text: String, size: int, color: Color) -> Label:
	var label:= OptionsScreen._text(text, size, color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


# 噂の欄の高さと、右の「次へ」の幅
const RUMOR_H:= 80.0
const NEXT_W:= 96.0
# どの町の、何番目の台詞まで聞いたか（雇ったあとに画面を作り直しても、同じ台詞のまま）
static var rumor_at:= { "town": "", "page": 0 }


# 台詞を1つずつ並べる：主人の世間話 → この先の手がかり（1〜2つ）→ 客の役に立つ話
static func rumor_pages() -> Array:
	var pages: Array = []
	var rumor: Dictionary = Rumors.hear()
	var keeper: String = L.t("camp.tavern.keeper")
	if String(rumor.get("world", "")) != "":
		pages.append({ "who": keeper, "text": L.t("camp.quote", { "text": rumor["world"] }) })
	var hints: Array = rumor.get("hints", [])
	for i in hints.size():
		var hint: String = "[b][color=#%s]%s[/color][/b]" % [Rumors.HINT_COLOR.to_html(false), hints[i]]
		pages.append({ "who": keeper, "text": L.t("camp.quote", { "text": (String(rumor.get("bridge", "")) if i == 0 else "") + hint }) })
	pages.append({ "who": L.t("camp.tavern.guest"), "text": L.t("camp.tavern.tip_%d" % (absi(hash(_town_key())) % TIPS)) })
	return pages


static func _town_key() -> String:
	return "%d/%s/%s" % [Run.act, str(Run.map_pos), Rumors.hear().get("world", "")]


# 欄に収まる、いちばん大きい字。factor は「文字の大きさ」の設定の倍率（画面に出る大きさで測る）
static func rumor_font_size(text: String, room: Vector2, factor: float) -> int:
	var plain: String = RegEx.create_from_string("\\[[^\\]]*\\]").sub(text, "", true)
	for size in range(17, 9, -1):
		if UI.body_font().get_multiline_string_size(plain, HORIZONTAL_ALIGNMENT_LEFT, room.x * 0.98, roundi(size * factor)).y <= room.y:
			return size
	return 9


# 噂：左に客の小さな胸像とジョッキ、その上に小さく「酒場の客」
static func _build_rumor(canvas: Control, width: float) -> void:
	var bust:= TextureRect.new()
	bust.texture = load(CUSTOMER)
	bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bust.position = Vector2(0, 4)
	bust.size = Vector2(70, 80)
	canvas.add_child(bust)
	var mug:= TextureRect.new()
	mug.texture = load(MUG)
	mug.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mug.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mug.position = Vector2(56, 40)
	mug.size = Vector2(34, 34)
	canvas.add_child(mug)
	var pages: Array = rumor_pages()
	if rumor_at["town"] != _town_key():
		rumor_at = { "town": _town_key(), "page": 0 }
	var who:= _text("", 14, DIM)
	who.position = Vector2(104, 0)
	canvas.add_child(who)
	var words:= RichTextLabel.new()
	words.name = "RumorText"
	# 共通の「小さい字を18に上げる」処理の対象から外す（後から大きくなって、最後の行が欄からはみ出していた）
	words.set_meta(UI.SMALL_OK, "酒場の噂。高さを測って字の大きさを決める")
	words.bbcode_enabled = true
	words.scroll_active = false
	words.fit_content = false
	words.mouse_filter = Control.MOUSE_FILTER_PASS
	words.add_theme_font_size_override("normal_font_size", 17)
	words.add_theme_font_size_override("bold_font_size", 17)
	words.add_theme_color_override("default_color", Color.WHITE)
	words.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	words.add_theme_constant_override("outline_size", 4)
	words.position = Vector2(104, 22)
	words.size = Vector2(width - 104 - NEXT_W - 12, RUMOR_H)
	canvas.add_child(words)
	var show_page:= func() -> void:
		var page: Dictionary = pages[int(rumor_at["page"]) % pages.size()]
		who.text = page["who"]
		var size: int = rumor_font_size(page["text"], words.size, TextScale.factor_of(words))
		words.add_theme_font_size_override("normal_font_size", size)
		words.add_theme_font_size_override("bold_font_size", size)
		words.text = page["text"]
		TextScale.apply(words)
	show_page.call()
	# 「次へ」：次の台詞へ。最後まで聞いたら、はじめに戻る
	var next:= OptionsScreen._link(L.t("camp.next"), 18, GOLD, null)
	OptionsScreen._box(next)
	next.name = "RumorNext"
	next.custom_minimum_size = Vector2(NEXT_W, 40)
	next.position = Vector2(width - NEXT_W, 30)
	canvas.add_child(next)
	next.pressed.connect(func():
		rumor_at["page"] = (int(rumor_at["page"]) + 1) % pages.size()
		show_page.call())


# 雇える傭兵：上に★と名前、胸像、足もとに値段。カーソルを合わせるか押すと下の帯に詳しく
static func _build_mercs(camp: Control, canvas: Control, width: float, height: float, state: Dictionary, show_band: Callable) -> void:
	var slots: Array = Tavern.slots()
	if slots.is_empty():
		return
	var step: float = width / slots.size()
	var top_y:= 104.0
	var room: float = height - BAND_H - top_y - 12.0
	var bust_h: float = clampf(room - 150.0, 110.0, 200.0)
	var said_lines: Array = []
	for i in slots.size():
		var slot: Dictionary = slots[i]
		var cx: float = step * (i + 0.5)
		var spot:= Control.new()
		spot.name = "TavernMerc_%d" % i
		spot.position = Vector2(cx - minf(step, 260.0) / 2, top_y)
		spot.size = Vector2(minf(step, 260.0), room)
		spot.mouse_filter = Control.MOUSE_FILTER_STOP
		spot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		canvas.add_child(spot)
		var sw: float = spot.size.x
		if slot.get("gone", false):
			var gone:= _text(L.t("camp.recruit.hired"), 18, DIM)
			gone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			gone.position = Vector2(0, room / 2 - 12)
			gone.size = Vector2(sw, 24)
			spot.add_child(gone)
			spot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			continue
		var merc: Merc = Tavern.merc_of(slot)
		var notable: bool = slot["kind"] == Tavern.NOTABLE
		var sway: float = 14.0 if i % 2 == 1 else 0.0
		# 名乗り：吹き出しで、自分を売り込む（経歴ごとのひとこと。名のある傭兵は、その者の台詞）
		var intro: String = Notables.line_of(merc, "hire") if notable else ""
		if intro.replace("…", "").replace("「", "").replace("」", "").strip_edges().length() < 3:
			intro = _intro_of(merc)
			for shift in range(1, 3):
				if intro not in said_lines:
					break
				intro = _intro_of(merc, shift)
		if slot["kind"] == Tavern.HEIR:
			intro = L.t("heir.intro", { "name": MercTypes.shown_name(merc.will_of) })
		said_lines.append(intro)
		var bubble:= Control.new()
		bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bubble.position = Vector2(6, sway)
		bubble.size = Vector2(sw - 12, 54)
		bubble.draw.connect(func():
			var r:= Rect2(Vector2.ZERO, bubble.size)
			var box:= StyleBoxFlat.new()
			box.bg_color = Color(0.93, 0.88, 0.76, 0.95)
			box.border_color = Color(0.35, 0.25, 0.15)
			box.set_border_width_all(1)
			box.set_corner_radius_all(10)
			bubble.draw_style_box(box, r)
			var c:= Vector2(r.size.x / 2, r.size.y)
			bubble.draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -1), c + Vector2(8, -1), c + Vector2(0, 12)]), Color(0.93, 0.88, 0.76, 0.95)))
		spot.add_child(bubble)
		# 吹き出しに収まるよう、長い台詞は字を小さくする（2行に収まる大きさ）
		# 1行に収まるなら 1行、だめなら 2行に均等に割れる大きさ
		var room_w: float = sw - 28
		var said_size: int = 15 if intro.length() * 15 <= room_w else clampi(int(room_w * 2 / maxf(intro.length() + 1, 1)), 12, 15)
		var said:= _text(intro, said_size, PAPER_INK)
		# 明るい吹き出しの上なので、黒い影と縁取りは付けない（にじんで読みにくい）
		said.add_theme_constant_override("outline_size", 0)
		said.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		said.add_theme_font_override("font", UI.body_font())
		said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if L.spaced() else TextServer.AUTOWRAP_ARBITRARY
		said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		said.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		said.clip_text = true
		said.max_lines_visible = 2
		said.position = Vector2(8, 2)
		said.size = Vector2(sw - 28, 50)
		bubble.add_child(said)
		var body_y: float = 62.0 + sway
		var glow:= Control.new()
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.position = Vector2(0, body_y)
		glow.size = Vector2(sw, bust_h)
		glow.visible = state["pick"] == i
		glow.draw.connect(func():
			for k in 6:
				glow.draw_circle(Vector2(sw / 2, bust_h * 0.55), sw * 0.42 - k * 6, Color(1, 0.8, 0.35, 0.05))
			glow.draw_line(Vector2(sw * 0.15, bust_h - 2), Vector2(sw * 0.85, bust_h - 2), Color(1, 0.8, 0.35, 0.5), 2.0))
		spot.add_child(glow)
		# 足もとの影（ろうそくの明かりの床）
		var floor_shadow:= Control.new()
		floor_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		floor_shadow.position = Vector2(0, body_y + bust_h - 16)
		floor_shadow.size = Vector2(sw, 24)
		floor_shadow.draw.connect(func():
			floor_shadow.draw_set_transform(Vector2(sw / 2, 12), 0, Vector2(1, 0.22))
			floor_shadow.draw_circle(Vector2.ZERO, sw * 0.34, Color(0, 0, 0, 0.45))
			floor_shadow.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE))
		spot.add_child(floor_shadow)
		var bust:= TextureRect.new()
		bust.texture = merc.image
		bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bust.position = Vector2(0, body_y)
		bust.size = Vector2(sw, bust_h)
		spot.add_child(bust)
		# 名札：名前、職と★、経歴、日当（人として紹介する。値段は契約のときに）
		var plate:= Control.new()
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.position = Vector2(10, body_y + bust_h + 2)
		plate.size = Vector2(sw - 20, 74)
		plate.draw.connect(func():
			var r:= Rect2(Vector2.ZERO, plate.size)
			plate.draw_rect(r, Color(0.1, 0.07, 0.05, 0.9))
			var heir_line: bool = slot["kind"] == Tavern.HEIR
			plate.draw_rect(r, GOLD if notable else (Tavern.KIND_COLORS[Tavern.HEIR] if heir_line else Color(0.6, 0.48, 0.3)), false, 3.0 if heir_line else 1.5))
		spot.add_child(plate)
		# 名札の幅に収まる字の大きさ（長い名前ほど小さく）
		var plate_w: float = sw - 28
		var plate_name: String = merc.called() + (Merc.WILL_MARK if merc.will_of != "" else "")
		var name_size: int = clampi(int(plate_w / maxf(plate_name.length(), 1)), 12, 20)
		var name_label:= _text(plate_name, name_size, GOLD if notable else (Tavern.KIND_COLORS[Tavern.HEIR] if slot["kind"] == Tavern.HEIR else INK))
		UI.use_title_font(name_label)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.clip_text = true
		name_label.position = Vector2(4, 2)
		name_label.size = Vector2(plate_w, 24)
		plate.add_child(name_label)
		var job_text:= "%s %s" % [merc.job_name, "★".repeat(merc.tier)]
		if merc.background != "":
			job_text += "・" + Backgrounds.background_name(merc.background)
		var job:= _text(job_text, clampi(int(plate_w / maxf(job_text.length(), 1)), 11, 16), DIM)
		job.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		job.clip_text = true
		job.position = Vector2(4, 26)
		job.size = Vector2(sw - 28, 22)
		plate.add_child(job)
		var wage:= _text(L.t("camp.tavern.wage_n", { "n": merc.wage() }), 16, INK)
		wage.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wage.position = Vector2(4, 48)
		wage.size = Vector2(sw - 28, 22)
		plate.add_child(wage)
		var heir_slot: bool = slot["kind"] == Tavern.HEIR
		if notable or heir_slot:
			# 帯の字は、読みやすい本文の字で。影も縁も付けない
			var ribbon:= UI.make_label(L.t("camp.tavern.notable_tag") if notable else L.t("heir.ribbon", { "name": MercTypes.shown_name(merc.will_of) }), 13)
			ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ribbon.add_theme_color_override("font_color", Color(0.12, 0.06, 0.02))
			ribbon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			ribbon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			var ribbon_w: float = clampf(ribbon.get_combined_minimum_size().x + 20.0, 132.0, sw - 24) if notable else sw - 24
			ribbon.position = Vector2((sw - 20) / 2 - ribbon_w / 2, -22 if notable else -16)
			ribbon.size = Vector2(ribbon_w, 24 if notable else 22)
			var ribbon_bg:= ColorRect.new()
			ribbon_bg.color = GOLD if notable else Tavern.KIND_COLORS[Tavern.HEIR]
			ribbon_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ribbon_bg.position = ribbon.position
			ribbon_bg.size = ribbon.size
			plate.add_child(ribbon_bg)
			plate.add_child(ribbon)
		var index: int = i
		spot.mouse_entered.connect(func(): show_band.call(index))
		spot.mouse_exited.connect(func(): show_band.call(int(state["pick"])))
		spot.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				state["pick"] = index
				for other in canvas.get_children():
					if String(other.name).begins_with("TavernMerc_") and other.get_child_count() > 2:
						other.get_child(1).visible = other == spot
				Sfx.play("tab")
				show_band.call(index))


# 名のある傭兵の力の文。「頭目」などの用語は、乗せるとその言葉の説明が出る
static func _power_text(node_name: String, text: String, width: float) -> RichTextLabel:
	var label:= RichTextLabel.new()
	label.name = node_name
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("normal_font_size", 15)
	label.add_theme_color_override("default_color", GOLD)
	label.custom_minimum_size.x = width
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	label.text = Glossary.mark(text, Glossary.HINT)
	return label


# 帯のカードを押した時の窓：その傭兵のデッキだけを、大きく並べる
static func _deck_content(merc: Merc, list: Array) -> Dictionary:
	var make:= func(width: float) -> Control:
		var per_row: int = 6 if list.size() == 6 else clampi(list.size(), 1, 5)
		var ratio: float = minf((width - 10.0 * (per_row - 1)) / per_row / CardView.SIZE.x, 1.2)
		var grid:= GridContainer.new()
		grid.name = "TavernDeck"
		grid.columns = per_row
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 10)
		for path in list:
			grid.add_child(_deck_card(path, merc, ratio))
		return grid
	return { "picture": null, "picture_for": make, "title": "%s　%s" % [merc.called(), L.t("deck.copies", { "count": list.size() })],
		"sub": "", "text": "", "breakdown": PackedStringArray(), "terms": [] }


static func _deck_card(path: String, merc: Merc, ratio: float) -> Control:
	var card:= load(path) as CardData
	var small:= CardView.make_small(card, merc.tier, ratio)
	small.mouse_filter = Control.MOUSE_FILTER_PASS
	small.tooltip_text = card.shown_name() + "\n" + card.describe_for_tier(merc.tier)
	return small


# 下の帯：名前（名のある傭兵は金字）／職★・HP・装甲・日当／素質ごとに印＋1行／山札／装備とひとこと／右下「雇う 値段」
static func _fill_band(camp: Control, band: Control, index: int, width: float) -> void:
	for child in band.get_children():
		band.remove_child(child)
		child.queue_free()
	var slots: Array = Tavern.slots()
	if index < 0 or index >= slots.size() or slots[index].get("gone", false):
		return
	var slot: Dictionary = slots[index]
	var merc: Merc = Tavern.merc_of(slot)
	var name_row:= HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 14)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(name_row)
	var name_label:= _text(merc.called() + (Merc.WILL_MARK if merc.will_of != "" else ""), 28, INK)
	UI.use_title_font(name_label)
	name_row.add_child(name_label)
	# 「名のある傭兵」の札は、上の絵に付いている
	var notable: bool = slot["kind"] == Tavern.NOTABLE and Notables.has(String(merc.notable))
	var stats:= HBoxContainer.new()
	stats.add_theme_constant_override("separation", 14)
	stats.position = Vector2(0, 40)
	band.add_child(stats)
	stats.add_child(UI.make_job_line(merc.job_name, merc.tier, 17, DIM))
	stats.add_child(Icons.number("hp", "HP", "%d/%d" % [merc.max_hp, merc.max_hp], "", 20, 18))
	stats.add_child(Icons.number("armor", L.t("camp.stat.armor"), str(merc.starting_armor()), "", 20, 18))
	stats.add_child(_text(L.t("camp.tavern.wage_n", { "n": merc.wage() }), 17, INK))
	# カードは名前のすぐ右。8枚までは1列で、その下まで文の幅に使う。9枚からは2段になるので、文はカードの左に収める
	var list: Array = []
	for path in merc.cards:
		for k in int(merc.cards[path]):
			list.append(path)
	var gear_x: float = width * 0.36 + 8 * (CardView.SIZE.x * 0.3 + 3) + 30
	# 数値の行が長い言語では、その分だけ右へ
	var deck_x: float = maxf(width * 0.36, stats.get_combined_minimum_size().x + 16)
	var ratio: float = 0.3 if list.size() <= 12 else 0.24
	var one_row: bool = list.size() <= 8
	var per_row: int = maxi(list.size(), 1) if one_row else ceili(list.size() / 2.0)
	gear_x = maxf(gear_x, deck_x + per_row * (CardView.SIZE.x * ratio + 3) + 40)
	# 欄の右端＝1列なら「雇う」の印の左、2段ならカードの左。印（28）と送りの棒（14）の分を引いて、文の幅にする
	var text_w: float = (width - 660 if one_row else deck_x - 14) - 28 - 14
	# 名前がカードに届く時は、字を小さくする
	for font_size in range(27, 15, -1):
		if name_row.get_combined_minimum_size().x <= deck_x - 14:
			break
		name_label.add_theme_font_size_override("font_size", font_size)
	# 強みと弱み・素質は、左の欄にまとめる。入りきらない分は、欄の中を送って読む
	var scroll:= ScrollContainer.new()
	scroll.name = "TavernText"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.position = Vector2(0, 74)
	scroll.size = Vector2(text_w + 28 + 14, BAND_H - 74)
	band.add_child(scroll)
	var texts:= VBoxContainer.new()
	texts.add_theme_constant_override("separation", 4)
	texts.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(texts)
	# 名のある傭兵：その者だけの力（素質より先に、金色で）
	if notable:
		var power:= HBoxContainer.new()
		power.add_theme_constant_override("separation", 8)
		power.mouse_filter = Control.MOUSE_FILTER_PASS
		texts.add_child(power)
		var power_chip: Control = Notables.chip(String(merc.notable), 20)
		power_chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		power.add_child(power_chip)
		# 強みと弱みは、上下に続けて全部出す
		power.add_child(_power_text("NotablePower", Notables.describe_power(String(merc.notable)), text_w))
	for id in merc.traits.slice(0, 2):
		var line:= HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		texts.add_child(line)
		for chip in Traits.chips([id], 20):
			line.add_child(chip)
		# 素質の名前に続けて、説明を最後まで出す（長ければ折り返す）
		var about:= RichTextLabel.new()
		about.name = "TraitText"
		about.bbcode_enabled = true
		about.fit_content = true
		about.scroll_active = false
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		about.add_theme_font_size_override("normal_font_size", 14)
		about.add_theme_color_override("default_color", DIM)
		about.custom_minimum_size.x = text_w
		about.mouse_filter = Control.MOUSE_FILTER_IGNORE
		about.text = "[color=#%s]%s[/color]　%s" % [INK.to_html(false), Traits.trait_name(id), Traits.trait_text(id)]
		line.add_child(about)
	# 山札：全部のカードを重ねずに小さく並べる（2段まで）、横に枚数。どこを押しても、デッキ全体を大きく見せる
	var card_size: Vector2 = CardView.SIZE * ratio
	var deck:= Control.new()
	deck.name = "TavernCards"
	deck.mouse_filter = Control.MOUSE_FILTER_PASS
	deck.position = Vector2(deck_x, 4)
	deck.size = Vector2(per_row * (card_size.x + 3) - 3, ceilf(list.size() / float(per_row)) * (card_size.y + 3) - 3)
	deck.set_meta("detail", { "kind": "deck", "content": _deck_content.bind(merc, list) })
	band.add_child(deck)
	for k in list.size():
		var small:= _deck_card(list[k], merc, ratio)
		small.position = Vector2((k % per_row) * (card_size.x + 3), (k / per_row) * (card_size.y + 3))
		for part in small.find_children("*", "Control", true, false):
			part.remove_meta("detail")
		deck.add_child(small)
	var count:= _text(str(merc.card_count()), 20, INK)
	count.position = Vector2(deck_x + per_row * (card_size.x + 3) + 6, 4)
	band.add_child(count)
	# 装備とひとこと
	var gear_y:= 10.0
	for slot_name in [Equipment.WEAPON, Equipment.ARMOR]:
		var id: String = merc.slot_item(slot_name)
		if id == "":
			continue
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.position = Vector2(gear_x, gear_y)
		row.tooltip_text = Equipment.describe(id)
		band.add_child(row)
		var icon:= TextureRect.new()
		icon.texture = Equipment.icon(id)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.custom_minimum_size = Vector2(26, 26)
		row.add_child(icon)
		row.add_child(_text(Equipment.item_name(id), 17, INK))
		gear_y += 34
	# ひとことは、上の吹き出しに同じ文が出ているので、ここには出さない
	if slot["kind"] == Tavern.HEIR:
		# 弟子：師の戦功を受け取ることを、目立つ橙の札ではっきり出す
		var gift:= PanelContainer.new()
		var gift_style:= StyleBoxFlat.new()
		gift_style.bg_color = Tavern.KIND_COLORS[Tavern.HEIR]
		gift_style.set_corner_radius_all(6)
		gift_style.set_content_margin_all(8)
		gift.add_theme_stylebox_override("panel", gift_style)
		gift.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gift.position = Vector2(gear_x, maxf(gear_y - 34, 0))
		var gift_box:= VBoxContainer.new()
		gift_box.add_theme_constant_override("separation", 0)
		gift_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gift.add_child(gift_box)
		var gift_who:= UI.make_label(L.t("heir.band_who", { "name": MercTypes.shown_name(merc.will_of) }), 16)
		var gift_gain:= UI.make_label(L.t("heir.band_gain", { "n": merc.will_merit }), 22)
		for one in [gift_who, gift_gain]:
			one.add_theme_color_override("font_color", Color(0.12, 0.06, 0.02))
			one.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gift_box.add_child(one)
		band.add_child(gift)
	# 右下「雇う 値段」（金の線ではさむ）
	var cost: int = Tavern.hire_cost(slot)
	var reason: String = Tavern.block_reason(slot)
	var box:= Control.new()
	box.position = Vector2(width - 600, BAND_H - 62)
	box.size = Vector2(280, 62)
	box.draw.connect(func():
		box.draw_line(Vector2(0, 2), Vector2(280, 2), GOLD_LINE, 1.5)
		box.draw_line(Vector2(0, 60), Vector2(280, 60), GOLD_LINE, 1.5))
	band.add_child(box)
	# 契約の印（赤い封蝋）
	var seal:= Control.new()
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal.position = Vector2(-44, 8)
	seal.size = Vector2(44, 44)
	seal.draw.connect(func():
		var c:= Vector2(22, 22)
		for k in 10:
			var a:= TAU * k / 10.0
			seal.draw_circle(c + Vector2(cos(a), sin(a)) * 15, 6, Color(0.62, 0.1, 0.1) if reason == "" else Color(0.35, 0.3, 0.3))
		seal.draw_circle(c, 16, Color(0.72, 0.14, 0.12) if reason == "" else Color(0.42, 0.38, 0.38))
		seal.draw_arc(c, 10, 0, TAU, 24, Color(0.95, 0.75, 0.6, 0.7), 1.5, true))
	box.add_child(seal)
	var hire:= OptionsScreen._link(L.t("camp.tavern.hire_n", { "n": cost }), 26, INK if reason == "" else DIM, null)
	hire.name = "TavernHire"
	UI.use_title_font(hire)
	hire.custom_minimum_size = Vector2(280, 56)
	hire.alignment = HORIZONTAL_ALIGNMENT_CENTER
	hire.disabled = reason != ""
	hire.tooltip_text = reason
	hire.position = Vector2(0, 3)
	hire.pressed.connect(func(): camp.hire_tavern(index))
	box.add_child(hire)


# 依頼の貼り紙：木の掲示板に、画鋲で留めた紙。左上に赤い「！」の印、右下に金色の報酬札。
# 受けられる紙はゆっくり金色に光る。カーソルで浮き、押すと大きく出す
static func _build_posters(camp: Control, canvas: Control, width: float, height: float) -> void:
	var town: Dictionary = Market.shop_node()
	Quests.post(town)
	var list: Array = Quests.posters(town)
	var count: int = mini(list.size(), 3)
	var x: float = width - POSTER_W
	var top:= 34.0
	var gap: float = minf(130.0, (height - BAND_H - top - 4.0) / maxf(count, 1))
	var paper_h: float = minf(116.0, gap - 10.0)
	# 掲示板
	var board:= Control.new()
	board.name = "PosterBoard"
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.position = Vector2(x - 14, 8)
	board.size = Vector2(POSTER_W + 22, top - 8 + gap * maxi(count, 1) + 6)
	board.draw.connect(func():
		var bs: Vector2 = board.size
		board.draw_rect(Rect2(6, 8, bs.x, bs.y), Color(0, 0, 0, 0.45))
		board.draw_rect(Rect2(Vector2.ZERO, bs), Color(0.3, 0.19, 0.11))
		var planks: int = 5
		for k in planks:
			var py: float = 8 + k * (bs.y - 16) / planks
			var tone: float = 0.025 * (k % 2)
			board.draw_rect(Rect2(8, py, bs.x - 16, (bs.y - 16) / planks - 2), Color(0.4 + tone, 0.26 + tone, 0.15))
		board.draw_rect(Rect2(Vector2.ZERO, bs), Color(0.18, 0.11, 0.06), false, 8.0)
		for c in [Vector2(10, 10), Vector2(bs.x - 10, 10), Vector2(10, bs.y - 10), Vector2(bs.x - 10, bs.y - 10)]:
			board.draw_circle(c, 3.5, Color(0.65, 0.6, 0.5)))
	canvas.add_child(board)
	# 上の札「依頼」
	var plate:= Control.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.size = Vector2(150, 34)
	plate.position = Vector2(x - 14 + (POSTER_W + 22) / 2 - 75, -6)
	plate.draw.connect(func():
		GameFrame.draw_plank(plate, Rect2(Vector2.ZERO, plate.size), true, false, true))
	canvas.add_child(plate)
	var plate_text:= _text(L.t("camp.tavern.board"), 20, GOLD)
	UI.use_title_font(plate_text)
	plate_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plate_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate_text.size = plate.size
	plate.add_child(plate_text)
	for i in count:
		var poster: Dictionary = list[i]
		var reason: String = Quests.block_reason(town, i)
		var taken: bool = poster.get("taken", false)
		var open: bool = not taken and reason == ""
		var paper:= Control.new()
		paper.name = "Poster_%d" % i
		paper.position = Vector2(x, top + i * gap)
		paper.size = Vector2(POSTER_W - 8, paper_h)
		paper.pivot_offset = Vector2(paper.size.x / 2, 8)
		paper.rotation = deg_to_rad([-1.8, 1.4, -1.0][i % 3])
		paper.mouse_filter = Control.MOUSE_FILTER_STOP
		paper.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		paper.tooltip_text = Quests.poster_detail(town, poster) + (("\n" + L.t("camp.quests.cant", { "reason": reason })) if reason != "" and not taken else "")
		var pw: float = paper.size.x
		var lit:= { "on": false }
		var seed_no: int = i * 13 + 5
		paper.draw.connect(func():
			var rng:= RandomNumberGenerator.new()
			rng.seed = seed_no
			if lit["on"]:
				paper.draw_rect(Rect2(-7, -7, pw + 14, paper_h + 14), Color(1, 0.8, 0.35, 0.3))
			# 下の縁を少しぎざぎざに
			var pts:= PackedVector2Array([Vector2(0, 0), Vector2(pw, 0)])
			var steps:= 12
			for k in steps + 1:
				pts.append(Vector2(pw - pw * k / steps, paper_h - rng.randf_range(0, 5)))
			var shadow:= PackedVector2Array()
			for pt in pts:
				shadow.append(pt + Vector2(5, 7))
			paper.draw_colored_polygon(shadow, Color(0, 0, 0, 0.45))
			paper.draw_colored_polygon(pts, Color(0.9, 0.83, 0.66))
			paper.draw_rect(Rect2(0, 0, pw, 22), Color(0.78, 0.66, 0.46, 0.35))
			for k in 4:
				paper.draw_rect(Rect2(k * 3, k * 3, pw - k * 6, paper_h - 4 - k * 6), Color(0.55, 0.38, 0.18, 0.06), false, 3.0)
			paper.draw_circle(Vector2(pw * 0.3, paper_h * 0.6), 26, Color(0.6, 0.45, 0.25, 0.06))
			for c in [Vector2(20, 12), Vector2(pw - 20, 12)]:
				paper.draw_circle(c + Vector2(2, 3), 7, Color(0, 0, 0, 0.35))
				paper.draw_circle(c, 7, PIN)
				paper.draw_circle(c - Vector2(2, 2), 2.5, Color(1, 0.6, 0.55)))
		canvas.add_child(paper)
		# ゆっくり光る（受けられる紙だけ）
		if open:
			var aura:= Control.new()
			aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
			aura.show_behind_parent = true
			aura.size = paper.size
			aura.draw.connect(func():
				for k in 4:
					var grow: float = 4.0 + k * 4.0
					aura.draw_rect(Rect2(-grow, -grow, pw + grow * 2, paper_h + grow * 2), Color(1, 0.78, 0.3, 0.09), false, 4.0))
			paper.add_child(aura)
			var pulse:= aura.create_tween().set_loops()
			pulse.tween_property(aura, "modulate:a", 0.25, 1.1).set_trans(Tween.TRANS_SINE)
			pulse.tween_property(aura, "modulate:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
			# 左上の赤い「！」印
			var seal:= Control.new()
			seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
			seal.size = Vector2(34, 34)
			seal.position = Vector2(-12, -10)
			seal.pivot_offset = seal.size / 2
			seal.rotation = deg_to_rad(-12)
			seal.draw.connect(func():
				seal.draw_circle(Vector2(18, 19), 16, Color(0, 0, 0, 0.35))
				seal.draw_circle(Vector2(17, 17), 16, Color(0.72, 0.12, 0.1))
				seal.draw_arc(Vector2(17, 17), 12.5, 0, TAU, 24, Color(1, 0.75, 0.6, 0.6), 1.5, true))
			paper.add_child(seal)
			var mark:= _text("！", 20, Color(1, 0.95, 0.85))
			mark.add_theme_constant_override("outline_size", 0)
			mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			mark.size = seal.size
			seal.add_child(mark)
			var bob:= seal.create_tween().set_loops()
			bob.tween_property(seal, "scale", Vector2(1.12, 1.12), 0.55).set_trans(Tween.TRANS_SINE)
			bob.tween_property(seal, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_SINE)
		var kind: String = poster["kind"]
		var title: String = poster["name"] if kind in [Quests.BOUNTY, Quests.CAPTURE, Quests.HUNT] else Quests.kind_name(kind)
		var head:= _text(title, 23, Color(0.5, 0.1, 0.06))
		head.add_theme_constant_override("outline_size", 0)
		head.remove_theme_color_override("font_shadow_color")
		head.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		UI.use_title_font(head)
		head.position = Vector2(26, 20)
		head.size = Vector2(pw - 40, 32)
		head.clip_text = true
		paper.add_child(head)
		var rule:= ColorRect.new()
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rule.color = Color(0.5, 0.1, 0.06, 0.45)
		rule.position = Vector2(26, 53)
		rule.size = Vector2(pw - 52, 2)
		paper.add_child(rule)
		var where_text: String = Quests.poster_where(town, poster)
		var where:= _text(where_text, 14, PAPER_INK)
		where.add_theme_constant_override("outline_size", 0)
		where.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
		where.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if L.spaced() else TextServer.AUTOWRAP_ARBITRARY
		where.max_lines_visible = 2
		where.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		where.position = Vector2(22, 58)
		# 右下の報酬の札（幅 pw×0.46）に隠れない幅で折り返す
		where.size = Vector2(pw * 0.54 - 36, paper_h - 62)
		if where_text.length() * 14 > where.size.x * 2 - 14:
			where.add_theme_font_size_override("font_size", 12)
			where.max_lines_visible = 3
		paper.add_child(where)
		# 報酬札：右下に金色の帯
		if kind != Quests.DUEL:
			var tag:= Control.new()
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tag.size = Vector2(pw * 0.46, 40)
			tag.position = Vector2(pw - tag.size.x - 10, paper_h - tag.size.y - 9)
			tag.draw.connect(func():
				var ts: Vector2 = tag.size
				tag.draw_rect(Rect2(3, 4, ts.x, ts.y), Color(0, 0, 0, 0.3))
				tag.draw_rect(Rect2(Vector2.ZERO, ts), Color(0.38, 0.22, 0.1))
				tag.draw_rect(Rect2(2, 2, ts.x - 4, ts.y - 4), Color(0.95, 0.75, 0.3), false, 2.0)
				tag.draw_rect(Rect2(4, 4, ts.x - 8, ts.y * 0.36), Color(1, 1, 1, 0.07)))
			paper.add_child(tag)
			var row:= HBoxContainer.new()
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 6)
			row.size = tag.size
			tag.add_child(row)
			var small:= _text(L.t("camp.tavern.reward"), 13, Color(1, 0.88, 0.62))
			small.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(small)
			if int(poster["reward"]) > 0:
				var money:= Icons.number("gold", L.t("camp.purse"), str(int(poster["reward"])), "", 22, 24, GOLD)
				money.mouse_filter = Control.MOUSE_FILTER_IGNORE
				money.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(money)
			else:
				var goods:= _text(L.t("quest.poster.half_shop"), 17, GOLD)
				goods.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(goods)
			if kind in Quests.SHORTCUT_KINDS or int(poster.get("deposit", 0)) > 0:
				var extra:= _text(Quests.poster_pay(poster).replace(L.t("quest.poster.reward", { "gold": int(poster["reward"]) }), "").replace(L.t("quest.poster.half_shop"), "").lstrip("・, "), 12, PAPER_INK)
				extra.add_theme_constant_override("outline_size", 0)
				extra.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
				extra.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				extra.position = Vector2(pw - 190, tag.position.y - 20)
				extra.size = Vector2(180, 16)
				paper.add_child(extra)
		else:
			where.size = Vector2(pw - 44, paper_h - 62)
		if taken or reason != "":
			paper.modulate = Color(0.55, 0.52, 0.48)
		if taken:
			var stamp:= _text(L.t("camp.tavern.taken"), 26, Color(0.7, 0.1, 0.08, 0.85))
			stamp.add_theme_constant_override("outline_size", 0)
			stamp.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
			UI.use_title_font(stamp)
			stamp.position = Vector2(pw * 0.5, 30)
			stamp.rotation = deg_to_rad(-14)
			paper.add_child(stamp)
		var index: int = i
		paper.mouse_entered.connect(func():
			lit["on"] = true
			paper.position.y -= 4
			paper.scale = Vector2(1.02, 1.02)
			paper.queue_redraw())
		paper.mouse_exited.connect(func():
			lit["on"] = false
			paper.position.y += 4
			paper.scale = Vector2.ONE
			paper.queue_redraw())
		paper.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				PosterView.open(camp, town, index))


# 押した貼り紙を真ん中に大きく出し、後ろを暗く。右下に「受ける」「戻る」
static func _open_poster(camp: Control, town: Dictionary, index: int) -> void:
	var list: Array = Quests.posters(town)
	if index >= list.size():
		return
	var poster: Dictionary = list[index]
	var layer:= Control.new()
	layer.name = "PosterView"
	layer.z_index = 40
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	camp.store_overlay.add_child(layer)
	var shade:= ColorRect.new()
	shade.color = Color(0, 0, 0, 0.7)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(shade)
	var view: Vector2 = camp.get_viewport_rect().size
	var paper:= Control.new()
	var pw:= 620.0
	var ph:= 400.0
	paper.position = Vector2((view.x - pw) / 2, (view.y - ph) / 2 - 20)
	paper.size = Vector2(pw, ph)
	paper.draw.connect(func():
		paper.draw_rect(Rect2(6, 8, pw, ph), Color(0, 0, 0, 0.4))
		paper.draw_rect(Rect2(0, 0, pw, ph), PAPER)
		paper.draw_circle(Vector2(pw / 2, 14), 9, PIN))
	layer.add_child(paper)
	var kind: String = poster["kind"]
	var kind_label:= _text(Quests.kind_name(kind), 18, PIN)
	kind_label.add_theme_constant_override("outline_size", 0)
	kind_label.position = Vector2(30, 30)
	paper.add_child(kind_label)
	var title:= _text(poster.get("name", Quests.kind_name(kind)), 34, PAPER_INK)
	title.add_theme_constant_override("outline_size", 0)
	UI.use_title_font(title)
	title.position = Vector2(30, 56)
	paper.add_child(title)
	var where:= Icons.rich_label(Quests.poster_line(Market.shop_node(), poster), 18, PAPER_INK, false)
	where.position = Vector2(30, 108)
	where.size = Vector2(pw - 60, 30)
	paper.add_child(where)
	var detail:= _text(Quests.poster_detail(town, poster), 17, PAPER_INK)
	detail.add_theme_constant_override("outline_size", 0)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.position = Vector2(30, 150)
	detail.size = Vector2(pw - 60, ph - 170)
	paper.add_child(detail)
	var reason: String = Quests.block_reason(town, index)
	var buttons:= HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 40)
	layer.add_child(buttons)
	var take:= OptionsScreen._link(L.t("camp.quests.take"), 26, GOLD if reason == "" else DIM, null)
	OptionsScreen._box(take)
	UI.use_title_font(take)
	take.disabled = reason != "" or poster.get("taken", false)
	take.tooltip_text = reason
	take.pressed.connect(func():
		layer.queue_free()
		camp.accept_bounty(index))
	buttons.add_child(take)
	var back:= OptionsScreen._link(L.t("ui.options.back"), 22, INK, null)
	OptionsScreen._box(back)
	UI.use_title_font(back)
	back.pressed.connect(func(): layer.queue_free())
	buttons.add_child(back)
	buttons.reset_size()
	buttons.position = Vector2(view.x - buttons.size.x - 60, view.y - 80)
	layer.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			layer.queue_free())


# 雇い口を探す傭兵の名乗り（経歴ごと。無ければ職の系統で）
static func _intro_of(merc: Merc, shift: int = 0) -> String:
	# 経歴ごとに 3つ。名前で決める（同じ人はいつも同じ台詞。並んだ人とかぶるときは次の台詞）
	var pick: int = (abs(hash(merc.display_name)) + shift) % 3
	var key:= "camp.tavern.intro.%s" % merc.background + ("" if pick == 0 else "_%d" % pick)
	var text:= L.t(key)
	if text == key:
		key = "camp.tavern.intro.%s" % merc.background
		text = L.t(key)
	if merc.background == "" or text == key:
		var seed: int = abs(hash(merc.display_name)) % 4
		return L.t("camp.tavern.intro.any_%d" % seed)
	return text


static func _text_width(label: Label) -> float:
	return label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
