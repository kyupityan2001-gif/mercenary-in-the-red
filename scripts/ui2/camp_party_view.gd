class_name CampPartyView
extends Control
# 野営の「団」のタブ（12/16 の作り直し・案2）。
# 箱や枠を並べず、焚き火の野営の絵の上に傭兵が横一列に立っている場面にする。
# 中身の操作（戦功を与える・昇進・並べ替え・出発・装備・仕込み）は camp.gd の今の処理を呼ぶ。

const BACKGROUND:= "res://images/backgrounds/bg_camp_fire.png"
const GOLD:= Color(1.0, 0.82, 0.36)
const GOLD_LINE:= Color(0.86, 0.68, 0.3, 0.85)
const INK:= Color(0.95, 0.91, 0.82)
const DIM:= Color(0.66, 0.62, 0.55)
const RED:= Color(0.92, 0.32, 0.28)
const HP_RED:= Color(0.86, 0.22, 0.2)
const ARMOR_BLUE:= Color(0.45, 0.62, 0.95)
const BAND_H:= 158.0

var camp: Control
var selected: Merc = null
var top:= 52.0
var drag_merc: Merc = null
var drag_from:= Vector2.ZERO
var dragging:= false
var merc_spots: Array = []
# 今のタブ（party＝団 / gear＝装備 / fit＝仕込み）
var mode:= "party"
var town_opened:= false
# 装備タブで選んだ荷物の装備（id）と、帯のずらし
var picked_item:= ""
var stash_scroll:= 0
# 荷物の装備の並べ替え："grade" 格 ／ "slot" 武器・鎧 ／ "line" 系統 ／ "name" 名前
static var stash_sort:= "grade"
# 仕込みタブで選んだ仕込み（id）と、付ける画面のホバー
var picked_fit:= ""
var fit_scroll:= 0


static func wanted(host: Control) -> bool:
	return Admin.new_ui() and host.has_method("site_kind") and not Endless.active()


# 町・休息地では、その場所の絵（camp.gd の背景）をそのまま見せる
func _site() -> String:
	return String(camp.site_kind()) if camp != null else ""


func setup(host: Control, header_room: float) -> void:
	camp = host
	top = header_room
	name = "CampPartyView"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if selected == null and not Battle_party().is_empty():
		selected = Battle_party()[0]
	# 町に着いたら、まず「町」タブ（通り）
	if _town_street() and not town_opened:
		town_opened = true
		mode = "town"
	if _rest_site() and not town_opened:
		town_opened = true
		mode = "rest"
	rebuild()


# 休息地では、タブの先頭に「休息地」＝6つの札
func _rest_site() -> bool:
	return _site() == WorldMap.REST and camp != null and camp.has_method("open_rest_board")


# 町（店のある町）では、タブの先頭に「町」＝通り
func _town_street() -> bool:
	return _site() == "town" and camp != null and camp.merchant_here()


static func Battle_party() -> Array:
	return load("res://scripts/battle.gd").party


func rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	merc_spots.clear()
	if not Battle_party().has(selected):
		selected = Battle_party()[0] if not Battle_party().is_empty() else null
	var view:= get_viewport_rect().size
	if _site() == "":
		var back:= TextureRect.new()
		back.texture = load(BACKGROUND)
		back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(back)
	else:
		# 町・休息地の絵の上は、少しだけ暗くして字を読みやすく
		var dim:= ColorRect.new()
		dim.color = Color(0, 0, 0, 0.25)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dim)
	if mode == "town":
		_build_street_back()
	elif mode == "rest":
		var dark:= ColorRect.new()
		dark.color = Color(0, 0, 0, 0.3)
		dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dark)
	_build_tabs(view)
	if not _town_street():
		_build_site_links(view)
	_build_supplies(view)
	match mode:
		"gear":
			_build_gear_party(view)
			_build_stash(view)
		"fit":
			_build_fit_list(view)
		"cargo":
			_build_cargo(view)
		"attach":
			_build_attach(view)
		"town":
			_build_street(view)
			_build_depart(view)
			_build_repair(view)
		"rest":
			_build_rest_board(view)
			_build_depart(view)
			_build_repair(view, true)
		_:
			_build_party(view)
			_build_band(view)
			_build_repair(view)
			_build_origin_tools(view)
			if Battle_party().size() > 1:
				# 小さな案内：絵をつかんで隊列を入れ替えられる
				var hint:= OptionsScreen._text(L.t("camp.band.drag_hint"), 14, Color(0.85, 0.8, 0.68, 0.85))
				hint.name = "DragHint"
				hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
				hint.add_theme_constant_override("outline_size", 4)
				# 右上は出自の札が入るので、左の備品の下に置く
				_put(hint, 104, 156)


# タブを開いたときの品の数（これより増えたぶんが赤い印）。遠征ごとに Run.camp_seen に残す
func _tab_count(tab: String) -> int:
	match tab:
		"gear":
			return Run.stash.size()
		"fit":
			return Run.fittings.size()
		"cargo":
			return cargo_count()
	return 0


func _unseen(tab: String, now: int) -> int:
	var seen: Dictionary = Run.camp_seen
	if not seen.has(tab) or int(seen[tab]) > now:
		# 売ったり使ったりして減ったら、今の数を見たことにする（初めては全部を新しいものとして出す）
		if seen.has(tab):
			seen[tab] = now
		return now if not seen.has(tab) else 0
	return now - int(seen[tab])


func show_mode(next: String) -> void:
	if next in ["gear", "fit", "cargo"]:
		Run.camp_seen[next] = _tab_count(next)
	elif mode in ["gear", "fit", "cargo"]:
		Run.camp_seen[mode] = _tab_count(mode)
	mode = next
	picked_item = ""
	stash_scroll = 0
	if next != "attach":
		fit_scroll = 0
	Sfx.play("tab")
	rebuild()
	if next == "fit":
		Fittings.mark_seen()


# ---------------------------------------------------------------- 町の通り
const STREET_BACK:= "res://images/backgrounds/bg_town_street.png"
# 場所：店のタブ・名前・看板の絵・建物の真ん中（画面の幅に対する割合）
const STREET_PLACES:= [
	["tavern", "camp.store.tavern", "res://images/ui/tavern.png", 0.09],
	["arms", "camp.street.arms", "res://images/icons/master_blade.png", 0.255],
	["goods", "camp.street.goods", "res://images/icons/war_purse.png", 0.42],
	["heal", "camp.store.heal", "res://images/icons/pouch_bandage.png", 0.585],
	["smith", "camp.store.smith", "res://images/icons/master_anvil.png", 0.75],
	["dojo", "camp.store.dojo", "res://images/icons/wooden_sword.png", 0.915],
]


func _build_street_back() -> void:
	var back:= TextureRect.new()
	back.name = "StreetBack"
	back.texture = load(STREET_BACK)
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)


# 看板（同じ高さで横一列）と、そのすぐ下の石畳に名前。建物・看板・名前のどこを押してもその場所へ
func _build_street(view: Vector2) -> void:
	var sign_y:= view.y * 0.47
	var smith_ready: bool = Smithy.open_here() and Smithy.sets() > 0
	for place in STREET_PLACES:
		var cx: float = view.x * float(place[3])
		var tab: String = place[0]
		var spot:= Control.new()
		spot.name = "Place_" + tab
		spot.mouse_filter = Control.MOUSE_FILTER_STOP
		spot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		spot.size = Vector2(190, view.y * 0.5)
		spot.position = Vector2(cx - 95, view.y * 0.22)
		add_child(spot)
		var local_y:= sign_y - spot.position.y
		var board:= Control.new()
		board.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.size = Vector2(120, 104)
		board.position = Vector2(35, local_y)
		spot.add_child(board)
		var glow: bool = tab == "smith" and smith_ready
		board.draw.connect(func():
			if glow:
				board.draw_circle(Vector2(60, 56), 74, Color(1, 0.78, 0.35, 0.22))
			board.draw_line(Vector2(-6, -14), Vector2(126, -14), INK, 4.0)
			for x in [16.0, 104.0]:
				board.draw_line(Vector2(x, -14), Vector2(x, 2), Color(0.28, 0.23, 0.2), 2.0)
			var plate:= StyleBoxFlat.new()
			plate.bg_color = Color(0.44, 0.3, 0.18)
			plate.border_color = GOLD if glow else INK
			plate.set_border_width_all(3)
			plate.set_corner_radius_all(8)
			board.draw_style_box(plate, Rect2(0, 0, 120, 100))
			board.draw_rect(Rect2(88, 4, 26, 92), Color(0.37, 0.25, 0.15)))
		var icon:= TextureRect.new()
		icon.texture = load(String(place[2]))
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.size = Vector2(76, 76)
		icon.position = Vector2(12, 12)
		board.add_child(icon)
		if glow:
			var dot:= Control.new()
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.position = Vector2(112, -4)
			dot.draw.connect(func():
				dot.draw_circle(Vector2.ZERO, 11, Color(0.82, 0.18, 0.16))
				dot.draw_arc(Vector2.ZERO, 11, 0, TAU, 20, INK, 2.0, true))
			board.add_child(dot)
		var name_label:= OptionsScreen._text(L.t(String(place[1])), 30, INK)
		UI.use_title_font(name_label)
		name_label.add_theme_constant_override("outline_size", 6)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# 長い名前（英語など）は、看板の幅に収まるまで字を小さくする
		name_label.clip_text = true
		name_label.size = Vector2(190, 40)
		name_label.position = Vector2(0, local_y + 116)
		spot.add_child(name_label)
		spot.mouse_entered.connect(func():
			board.modulate = Color(1.2, 1.12, 0.95)
			name_label.add_theme_color_override("font_color", GOLD))
		spot.mouse_exited.connect(func():
			board.modulate = Color.WHITE
			name_label.add_theme_color_override("font_color", INK))
		spot.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				if tab in ["arms", "goods"]:
					ShopView.section = tab
					camp.open_store("buy")
				else:
					camp.open_store(tab))


# ---------------------------------------------------------------- 休息地の6つの札
# 絵＋名前（大きく）＋効果1行を 3×2。札の間にうすい金の線（縦2本・横1本、交わる所は空ける）。右上に「あと N」

func _build_rest_board(view: Vector2) -> void:
	var node: Dictionary = WorldMap.current()
	var ids: Array = RestSite.shown(node)
	var left_n: int = RestSite.left(node)
	var remain:= OptionsScreen._text(L.t("camp.rest.left_short", { "n": left_n }) if left_n > 0 else L.t("camp.rest.picked", { "picks": RestSite.picks() }), 24, GOLD if left_n > 0 else DIM)
	UI.use_title_font(remain)
	add_child(remain)
	remain.reset_size()
	remain.position = Vector2(view.x - remain.size.x - 60, top + 76)
	var area_x:= 180.0
	var area_w: float = view.x - 360.0
	var area_y: float = top + 110.0
	var area_h: float = view.y - area_y - 110.0
	var cell: Vector2 = Vector2(area_w / 3.0, area_h / 2.0)
	var lines:= Control.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.position = Vector2(area_x, area_y)
	lines.size = Vector2(area_w, area_h)
	lines.visible = rest_frame == 0
	lines.draw.connect(func():
		var faint:= Color(GOLD_LINE.r, GOLD_LINE.g, GOLD_LINE.b, 0.55)
		for k in [1, 2]:
			var x: float = cell.x * k
			lines.draw_line(Vector2(x, 10), Vector2(x, cell.y - 14), faint, 1.0)
			lines.draw_line(Vector2(x, cell.y + 14), Vector2(x, area_h - 10), faint, 1.0)
		for k in 3:
			lines.draw_line(Vector2(cell.x * k + 14, cell.y), Vector2(cell.x * (k + 1) - 14, cell.y), faint, 1.0))
	add_child(lines)
	for i in ids.size():
		var id: String = ids[i]
		var at:= Vector2(area_x + cell.x * (i % 3), area_y + cell.y * (i / 3))
		_rest_card(id, at, cell)
	if camp.rest_note != "":
		var note:= OptionsScreen._text(camp.rest_note, 16, INK)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.position = Vector2(area_x, area_y + area_h + 4)
		note.size = Vector2(area_w, 44)
		add_child(note)


# 休息地の札の囲い：0 = 囲いなし（線で区切る）／1 = 細い金の枠／2 = 暗い板＋金の枠／3 = 二重の枠＋四隅の飾り
static var rest_frame:= 4


func _draw_rest_frame(spot: Control, cell: Vector2, lit: bool, usable: bool) -> void:
	var r:= Rect2(Vector2(10, 8), cell - Vector2(20, 16))
	var gold: Color = GOLD if lit else Color(GOLD_LINE.r, GOLD_LINE.g, GOLD_LINE.b, 0.75 if usable else 0.35)
	match rest_frame:
		4:
			GameFrame.draw_plank(spot, r, lit, not usable)
		1:
			var box:= StyleBoxFlat.new()
			box.bg_color = Color(1, 0.8, 0.35, 0.08) if lit else Color(0, 0, 0, 0)
			box.border_color = gold
			box.set_border_width_all(2 if lit else 1)
			box.set_corner_radius_all(6)
			spot.draw_style_box(box, r)
		2:
			var box:= StyleBoxFlat.new()
			box.bg_color = Color(0.1, 0.07, 0.05, 0.72) if not lit else Color(0.2, 0.14, 0.07, 0.8)
			box.border_color = gold
			box.set_border_width_all(2)
			box.set_corner_radius_all(8)
			box.shadow_color = Color(1, 0.78, 0.3, 0.3) if lit else Color(0, 0, 0, 0.35)
			box.shadow_size = 10 if lit else 6
			spot.draw_style_box(box, r)
		3:
			spot.draw_rect(r, Color(0.06, 0.05, 0.04, 0.55))
			spot.draw_rect(r, gold, false, 2.0)
			spot.draw_rect(r.grow(-6), Color(gold, gold.a * 0.6), false, 1.0)
			for c in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
				var d: Vector2 = Vector2(-1 if c.x > r.get_center().x else 1, -1 if c.y > r.get_center().y else 1)
				spot.draw_colored_polygon(PackedVector2Array([c, c + Vector2(16 * d.x, 0), c + Vector2(0, 16 * d.y)]), gold)


func _rest_card(id: String, at: Vector2, cell: Vector2) -> void:
	var why: String = RestSite.block(id)
	var done: bool = why == L.t("rest.block.done")
	var spot:= Control.new()
	spot.name = "Rest_" + id
	spot.position = at
	spot.size = cell
	spot.mouse_filter = Control.MOUSE_FILTER_STOP
	if rest_frame > 0:
		spot.set_meta("lit", false)
		spot.draw.connect(func(): _draw_rest_frame(spot, cell, spot.get_meta("lit"), why == ""))
		spot.mouse_entered.connect(func():
			spot.set_meta("lit", why == "")
			spot.queue_redraw())
		spot.mouse_exited.connect(func():
			spot.set_meta("lit", false)
			spot.queue_redraw())
	spot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if why == "" else Control.CURSOR_ARROW
	# ここでは吹き出しを出さない（札に書いてある）
	spot.tooltip_text = ""
	add_child(spot)
	var pic_size: float = clampf(cell.y * 0.42, 60.0, 110.0)
	var glow:= Control.new()
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.visible = false
	glow.size = cell
	glow.draw.connect(func():
		for k in 5:
			glow.draw_circle(Vector2(cell.x / 2, 14 + pic_size / 2), pic_size * 0.7 - k * 7, Color(1, 0.8, 0.35, 0.07)))
	spot.add_child(glow)
	var pic:= TextureRect.new()
	pic.texture = Icons.texture(RestSite.ICONS[id]) if not String(RestSite.ICONS[id]).contains("/") else load("res://images/%s.png" % RestSite.ICONS[id])
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.position = Vector2(cell.x / 2 - pic_size / 2, 14)
	pic.size = Vector2(pic_size, pic_size)
	spot.add_child(pic)
	var name_label:= OptionsScreen._text(L.t(RestSite.NAMES[id]), 30, INK)
	UI.use_title_font(name_label)
	name_label.add_theme_constant_override("outline_size", 5)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.position = Vector2(0, 20 + pic_size)
	name_label.size = Vector2(cell.x, 40)
	spot.add_child(name_label)
	var under:= Control.new()
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	under.visible = false
	under.position = Vector2(cell.x / 2 - 50, 62 + pic_size)
	under.size = Vector2(100, 2)
	under.draw.connect(func(): under.draw_line(Vector2(0, 1), Vector2(100, 1), GOLD, 2.0))
	spot.add_child(under)
	var effect_text: String = RestSite.line(id)
	if id == RestSite.FORAGE:
		effect_text = L.t("camp.rest.forage_icons", { "herb": "[img=22]%s[/img]" % Icons.texture("tr_herb").resource_path, "fur": "[img=22]%s[/img]" % Icons.texture("tr_fur").resource_path, "n": RestSite.FORAGE_COUNT })
	var effect:= RichTextLabel.new()
	effect.bbcode_enabled = true
	effect.scroll_active = false
	effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 長い文は字を少し小さくして、それでも入らなければ2行に折り返す（左右を切らない）
	var plain_text:= RegEx.create_from_string("\\[[^\\]]*\\]").sub(effect_text, "", true)
	var effect_size:= 17
	var scale_by: float = Settings.text_scale.get("all", 100) / 100.0 * Settings.text_scale.get("ui", 100) / 100.0
	while effect_size > 14 and maxf(_text_w(plain_text, effect_size), plain_text.length() * effect_size * 0.98) * scale_by > cell.x - 40:
		effect_size -= 1
	effect.add_theme_font_size_override("normal_font_size", effect_size)
	effect.add_theme_color_override("default_color", INK)
	effect.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	effect.add_theme_constant_override("outline_size", 4)
	effect.text = "[center]%s[/center]" % effect_text
	effect.position = Vector2(14, 68 + pic_size)
	effect.size = Vector2(cell.x - 28, 48)
	spot.add_child(effect)
	if done:
		pic.modulate = Color(1, 1, 1, 0.35)
		name_label.modulate = Color(1, 1, 1, 0.45)
		effect.modulate = Color(1, 1, 1, 0.45)
		var chosen:= OptionsScreen._text(L.t("camp.rest.chosen"), 18, GOLD)
		chosen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chosen.position = Vector2(0, 98 + pic_size)
		chosen.size = Vector2(cell.x, 24)
		spot.add_child(chosen)
	elif why != "":
		pic.modulate = Color(1, 1, 1, 0.4)
		name_label.modulate = Color(1, 1, 1, 0.5)
		effect.modulate = Color(1, 1, 1, 0.5)
		var reason:= OptionsScreen._text(why, 16, Color(0.95, 0.4, 0.35))
		reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		reason.clip_text = true
		reason.position = Vector2(0, 98 + pic_size)
		reason.size = Vector2(cell.x, 22)
		spot.add_child(reason)
	else:
		spot.mouse_entered.connect(func():
			glow.visible = true
			under.visible = true
			name_label.add_theme_color_override("font_color", GOLD))
		spot.mouse_exited.connect(func():
			glow.visible = false
			under.visible = false
			name_label.add_theme_color_override("font_color", INK))
		spot.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				camp._press_rest_tile(id))


# ---------------------------------------------------------------- 上の段：タブ・道具袋

func _build_tabs(view: Vector2) -> void:
	# 団・装備・仕込みを同じ幅の区画に分け、あいだに金の縦線。区画のどこを押してもそのタブへ
	# 赤い印は「まだ見ていない数」：そのタブを開いたときの数から増えたぶんだけ出す
	var entries: Array = [["party", L.t("camp.tab.party"), 0], ["gear", L.t("camp.tab.gear"), _unseen("gear", Run.stash.size())], ["fit", L.t("camp.tab.fit"), _unseen("fit", Run.fittings.size())], ["cargo", L.t("camp.tab.cargo"), _unseen("cargo", cargo_count())]]
	if _town_street():
		entries.push_front(["town", L.t("camp.tab.town"), 0])
	elif _rest_site():
		entries.push_front(["rest", L.t("camp.tab.rest"), 0])
	var cell_w:= 210.0 if entries.size() <= 3 else (170.0 if entries.size() == 4 else 150.0)
	var left:= 60.0
	# タブの列を木の枠でしっかり囲う（下の情報の帯と同じ作り）
	var tab_frame:= Control.new()
	tab_frame.name = "CampTabsFrame"
	tab_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(tab_frame, left - 12, top - 6, cell_w * entries.size() + 24, 70)
	tab_frame.draw.connect(func():
		var frame:= Rect2(Vector2.ZERO, tab_frame.size)
		GameFrame.draw_plank(tab_frame, frame, false, false, false)
		var inner:= frame.grow(-8)
		tab_frame.draw_rect(inner, Color(0.09, 0.065, 0.045, 0.96))
		tab_frame.draw_rect(inner, Color(0.86, 0.68, 0.3, 0.55), false, 1.5)
		for c in [Vector2(5, 5), Vector2(frame.end.x - 5, 5), Vector2(5, frame.end.y - 5), frame.end - Vector2(5, 5)]:
			tab_frame.draw_circle(c, 3.4, Color(0.12, 0.08, 0.05))
			tab_frame.draw_circle(c - Vector2(1, 1), 1.9, Color(0.72, 0.66, 0.55)))
	var tabs:= Control.new()
	tabs.name = "CampTabs"
	_put(tabs, left, top + 2, cell_w * entries.size(), 54)
	for k in entries.size():
		var entry: Array = entries[k]
		var on: bool = entry[0] == mode or (entry[0] == "fit" and mode == "attach")
		var cell:= Button.new()
		cell.name = "Tab_" + entry[0]
		cell.text = entry[1]
		cell.focus_mode = Control.FOCUS_NONE
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cell.set_meta(UI.SMALL_OK, "野営のタブ")
		cell.add_theme_font_size_override("font_size", 26)
		UI.use_title_font(cell)
		for state in ["font_color", "font_focus_color", "font_pressed_color"]:
			cell.add_theme_color_override(state, GOLD if on else INK)
		cell.add_theme_color_override("font_hover_color", GOLD)
		cell.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
		cell.add_theme_constant_override("outline_size", 3)
		for state in ["normal", "hover", "pressed", "focus"]:
			var box:= StyleBoxFlat.new()
			box.bg_color = Color(1, 0.8, 0.3, 0.12) if on else (Color(1, 1, 1, 0.06) if state == "hover" else Color(0, 0, 0, 0))
			box.border_color = GOLD
			box.border_width_bottom = 3 if on else 0
			cell.add_theme_stylebox_override(state, box)
		cell.position = Vector2(k * cell_w, 0)
		cell.size = Vector2(cell_w, 54)
		tabs.add_child(cell)
		var to: String = entry[0]
		cell.pressed.connect(func(): show_mode(to))
		if int(entry[2]) > 0:
			var dot:= _badge(int(entry[2]), Vector2(cell_w / 2 + _text_w(entry[1], 26) / 2 + 2, 2))
			cell.add_child(dot)
	var dividers:= Control.new()
	dividers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(dividers, left, top + 2, cell_w * entries.size(), 56)
	dividers.draw.connect(func():
		for k in range(1, entries.size()):
			dividers.draw_line(Vector2(k * cell_w, 8), Vector2(k * cell_w, 46), GOLD_LINE, 1.5)
		pass)
	# 右上：道具袋（戦闘と同じ）
	var pouch:= HBoxContainer.new()
	pouch.name = "CampPouch"
	pouch.add_theme_constant_override("separation", 8)
	var limit:= Pouch.limit()
	var label:= OptionsScreen._text(L.t("camp.pouch_word"), 16, DIM)
	pouch.add_child(label)
	for i in limit:
		var slot:= Panel.new()
		slot.custom_minimum_size = Vector2(40, 40)
		var has: bool = i < Run.pouch.size()
		var style:= StyleBoxFlat.new()
		style.bg_color = Color(0, 0, 0, 0.35)
		style.border_color = GOLD if has else Color(0.45, 0.43, 0.4)
		style.set_border_width_all(2)
		style.set_corner_radius_all(4)
		slot.add_theme_stylebox_override("panel", style)
		# 絵は枠の中に収める（はみ出す飾りは切る）
		slot.clip_contents = true
		if has:
			var made:= Pouch.chip(Run.pouch[i], 30)
			var pic = made.get("picture")
			var chip: Control = made
			if pic is Texture2D:
				made.queue_free()
				var art:= TextureRect.new()
				art.texture = pic
				art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				art.mouse_filter = Control.MOUSE_FILTER_IGNORE
				chip = art
			slot.add_child(chip)
			chip.position = Vector2(6, 6)
			chip.size = Vector2(28, 28)
			slot.mouse_filter = Control.MOUSE_FILTER_STOP
			slot.tooltip_text = Pouch.item_name(Run.pouch[i])
			slot.gui_input.connect(_on_pouch_input.bind(i, slot))
		pouch.add_child(slot)
	_put(pouch, view.x - 36 - (limit * 48 + 70), top + 8)


# 道具袋：押して離すと売る・捨てるの小さな品書き。右クリックか長押し（0.5秒）で詳しい画面
var pouch_hold:= { "down": false, "fired": false }


func _on_pouch_input(event: InputEvent, index: int, slot: Control) -> void:
	if not (event is InputEventMouseButton) or index >= Run.pouch.size():
		return
	var id: String = Run.pouch[index]
	if event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			_item_detail("", id)
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		pouch_hold["down"] = true
		pouch_hold["fired"] = false
		get_tree().create_timer(0.5).timeout.connect(func():
			if is_instance_valid(slot) and pouch_hold["down"] and not pouch_hold["fired"] and index < Run.pouch.size():
				pouch_hold["fired"] = true
				_item_detail("", Run.pouch[index]))
		return
	var was_down: bool = pouch_hold["down"]
	pouch_hold["down"] = false
	if not was_down or pouch_hold["fired"]:
		return
	var menu:= _menu_at(slot.get_global_rect().position + Vector2(0, 46))
	var sell:= OptionsScreen._link(L.t("camp.pouch_sell", { "n": Pouch.sell_price(id) }), 16, INK, null)
	OptionsScreen._box(sell)
	sell.pressed.connect(func():
		Pouch.sell(index)
		Sfx.play("coin")
		menu.queue_free()
		camp._refresh())
	(menu.get_meta("box") as VBoxContainer).add_child(sell)
	var drop:= OptionsScreen._link(L.t("camp.pouch_drop"), 16, RED, null)
	OptionsScreen._box(drop)
	drop.pressed.connect(func():
		if index < Run.pouch.size():
			Run.pouch.remove_at(index)
		menu.queue_free()
		camp._refresh())
	(menu.get_meta("box") as VBoxContainer).add_child(drop)


# ---------------------------------------------------------------- 備品と依頼（タブの段の下、左上から）

func _build_supplies(view: Vector2) -> void:
	var row:= HBoxContainer.new()
	row.name = "CampSupplies"
	row.add_theme_constant_override("separation", 10)
	_put(row, 96, top + 66)
	var bag:= TextureRect.new()
	bag.texture = Icons.texture("big_pack")
	bag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bag.custom_minimum_size = Vector2(34, 34)
	bag.mouse_filter = Control.MOUSE_FILTER_STOP
	bag.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bag.tooltip_text = L.t("camp.supplies_all")
	bag.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_open_supply_list())
	row.add_child(bag)
	var counts:= {}
	var order: Array = []
	for id in Run.supplies:
		if not counts.has(id):
			order.append(id)
		counts[id] = int(counts.get(id, 0)) + 1
	var room: int = 9
	for i in mini(order.size(), room):
		var holder:= Control.new()
		holder.custom_minimum_size = Vector2(34, 34)
		var chip:= Supplies.chip(String(order[i]), 28)
		holder.add_child(chip)
		chip.position = Vector2(2, 2)
		if int(counts[order[i]]) > 1:
			var n:= OptionsScreen._text(str(counts[order[i]]), 13, INK)
			holder.add_child(n)
			n.position = Vector2(24, 18)
		row.add_child(holder)
	if order.size() > room:
		row.add_child(OptionsScreen._text("…", 18, INK))
	# 依頼：備品の右に1行ずつ（達成したものは金色で ✓）
	# 依頼の札：種類のアイコン・内容・報酬。枠は依頼の色、達成したら金の枠と ✓
	for entry in Quests.held():
		var done: bool = int(entry.get("progress", 0)) >= int(entry.get("need", 999999))
		var gap:= Control.new()
		gap.custom_minimum_size.x = 12
		row.add_child(gap)
		row.add_child(_quest_tag(entry, done))


func _quest_tag(entry: Dictionary, done: bool) -> Control:
	var kind: String = entry["kind"]
	var color: Color = Quests.color_of(kind)
	var tag:= PanelContainer.new()
	tag.name = "QuestTag_%d" % int(entry.get("id", 0))
	tag.mouse_filter = Control.MOUSE_FILTER_STOP
	tag.tooltip_text = Quests.detail(entry)
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.06, 0.04, 0.88)
	style.border_color = GOLD if done else color
	style.set_border_width_all(2)
	style.border_width_left = 5
	style.set_corner_radius_all(6)
	style.content_margin_left = 6
	style.content_margin_right = 10
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	tag.add_theme_stylebox_override("panel", style)
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 6)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(line)
	var icon:= Icons.chip(String(Quests.ICONS.get(kind, "")), Quests.kind_name(kind), "", 24)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(icon)
	var text:= OptionsScreen._text(Quests.line_of(entry), 15, GOLD if done else INK)
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(text)
	var reward: int = int(entry.get("reward", 0))
	if reward > 0:
		var money:= Icons.number("gold", L.t("camp.purse"), str(reward), "", 16, 15, GOLD)
		money.mouse_filter = Control.MOUSE_FILTER_IGNORE
		money.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(money)
	if done:
		line.add_child(OptionsScreen._text("✓", 18, GOLD))
	if not Quests.map_spots(entry).is_empty():
		tag.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tag.tooltip_text += "\n" + L.t("quest.map.row_tip")
		tag.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				load("res://scripts/quest_map_peek.gd").open(camp, entry, null))
	return tag


func _open_supply_list() -> void:
	var menu:= _menu_at(Vector2(96, top + 104))
	var flow:= HFlowContainer.new()
	flow.custom_minimum_size.x = 520
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	(menu.get_meta("box") as VBoxContainer).add_child(flow)
	for id in Run.supplies:
		flow.add_child(Supplies.chip(String(id), 34))


# ---------------------------------------------------------------- 傭兵の並び

# 隊列の卵：絵・名前・HP・温もり（押しても何もしない。カーソルで説明）
func _build_egg_spot(cx: float, w: float, base_y: float, body: Vector2) -> void:
	var spot:= Control.new()
	spot.name = "EggSpot"
	spot.mouse_filter = Control.MOUSE_FILTER_PASS
	spot.size = Vector2(w, 360)
	spot.position = Vector2(cx - w / 2, base_y - 360)
	spot.tooltip_text = L.t("camp.egg.spot_tip", { "hp": DragonEgg.egg_hp(), "max": DragonEgg.EGG_HP, "warmth": DragonEgg.warmth(), "full": DragonEgg.FULL_WARMTH })
	# 卵を押すと、卵の世話の窓
	spot.mouse_filter = Control.MOUSE_FILTER_STOP
	spot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	spot.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			camp._open_egg())
	add_child(spot)
	var art:= TextureRect.new()
	art.texture = load(DragonEgg.egg_image())
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art_h:= body.y * 0.8
	art.size = Vector2(w, art_h)
	art.position = Vector2(0, 288 - art_h)
	spot.add_child(art)
	var name_label:= OptionsScreen._text(L.t("egg.unit.name"), 20, GOLD)
	UI.use_title_font(name_label)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.size = Vector2(w, 28)
	name_label.position = Vector2(0, 288 - art_h - 32)
	spot.add_child(name_label)
	var bars:= Control.new()
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bars.size = Vector2(w, 30)
	bars.position = Vector2(0, 292)
	spot.add_child(bars)
	var bar_w:= minf(w - 30, 140)
	var hp_ratio:= clampf(float(DragonEgg.egg_hp()) / DragonEgg.EGG_HP, 0, 1)
	var warm_ratio:= clampf(float(DragonEgg.warmth()) / DragonEgg.FULL_WARMTH, 0, 1)
	bars.draw.connect(func():
		var x0:= (w - bar_w) / 2
		bars.draw_rect(Rect2(x0, 0, bar_w, 9), Color(0.2, 0.08, 0.08))
		bars.draw_rect(Rect2(x0, 0, bar_w * hp_ratio, 9), Color(0.85, 0.2, 0.18))
		bars.draw_rect(Rect2(x0, 12, bar_w, 9), Color(0.2, 0.14, 0.05))
		bars.draw_rect(Rect2(x0, 12, bar_w * warm_ratio, 9), Color(1.0, 0.65, 0.2)))
	var line:= OptionsScreen._text(L.t("camp.egg.spot_line", { "hp": DragonEgg.egg_hp(), "warmth": DragonEgg.warmth(), "full": DragonEgg.FULL_WARMTH }), 16, INK)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.size = Vector2(w, 22)
	line.position = Vector2(0, 316)
	spot.add_child(line)


func _build_party(view: Vector2) -> void:
	var party: Array = Battle_party()
	var count:= party.size()
	if count == 0:
		return
	# 竜の卵を運んでいる団は、卵を隊列のいちばん初めに並べる
	var egg:= 1 if DragonEgg.carrying() else 0
	var scale_by:= 0.72 if count + egg >= 6 else 0.8
	var body:= Vector2(220, 240) * scale_by
	var area_left:= 40.0
	var area_w:= view.x - 80.0
	var step:= area_w / (count + egg)
	var base_y:= view.y - BAND_H + 6.0
	if egg > 0:
		_build_egg_spot(area_left + step * 0.5, minf(step - 10, 200), base_y, body)
	for i in count:
		var merc: Merc = party[i]
		# 戦闘と同じく、右が先頭（party[0] がいちばん右）
		var cx:= area_left + step * ((count - 1 - i) + egg + 0.5)
		var spot:= Control.new()
		spot.name = "Merc_%d" % i
		spot.mouse_filter = Control.MOUSE_FILTER_STOP
		spot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var w:= minf(step - 10, 200)
		spot.size = Vector2(w, 360)
		spot.position = Vector2(cx - w / 2, base_y - 360)
		add_child(spot)
		merc_spots.append(spot)
		spot.set_meta("merc", merc)
		spot.gui_input.connect(_on_merc_input.bind(merc, spot))
		var sel:= merc == selected
		var y:= 330.0
		# 下から：戦功の勲章 → HP・装甲の帯 → 絵 → 名前 → ★ → ▲
		var goal:= merc.merit_goal()
		var shown:= clampi(goal, 1, 5) if goal > 0 else 0
		var as_number: bool = goal > 5
		var full: bool = goal > 0 and merc.merit >= goal
		y -= 26
		if shown > 0:
			var medals:= Control.new()
			medals.mouse_filter = Control.MOUSE_FILTER_PASS
			medals.tooltip_text = L.t("camp.band.merit_tip", { "now": merc.merit, "goal": goal })
			medals.size = Vector2(w, 26)
			medals.position = Vector2(0, y)
			spot.add_child(medals)
			var medal_tex:= Icons.texture("merit")
			var size:= 24.0 if full else 20.0
			medals.draw.connect(func():
				if as_number:
					# 6つ以上要るときは「勲章 5/10」と数字で
					var text:= "%d/%d" % [merc.merit, goal]
					var font:= ThemeDB.fallback_font
					var tw:= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
					var x1:= (w - (size + 4 + tw)) / 2
					var ts:= medal_tex.get_size()
					var fit1:= minf(size / ts.x, size / ts.y)
					medals.draw_texture_rect(medal_tex, Rect2(Vector2(x1, 0) + (Vector2(size, size) - ts * fit1) / 2, ts * fit1), false)
					medals.draw_string_outline(font, Vector2(x1 + size + 4, 17), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 3, Color(0, 0, 0, 0.8))
					medals.draw_string(font, Vector2(x1 + size + 4, 17), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD if full else Color(0.95, 0.9, 0.8))
					return
				var total_w:= shown * (size + 4)
				var x0:= (w - total_w) / 2
				for k in shown:
					var rect:= Rect2(x0 + k * (size + 4), 0, size, size)
					if full:
						medals.draw_circle(rect.get_center(), size * 0.7, Color(1, 0.8, 0.3, 0.35))
					# 絵は縦長なので、縦横の比を保って枠の真ん中に置く（引き伸ばさない）
					var tex_size:= medal_tex.get_size()
					var fit:= minf(rect.size.x / tex_size.x, rect.size.y / tex_size.y)
					var draw_size:= tex_size * fit
					var draw_rect:= Rect2(rect.get_center() - draw_size / 2.0, draw_size)
					medals.draw_texture_rect(medal_tex, draw_rect, false, Color(1, 1, 1) if k < merc.merit else Color(0.35, 0.35, 0.35, 0.9)))
			# 戦功が余っていれば、勲章の右に「＋」。押すと、その傭兵に 1つ渡す
			if Run.can_give_merit(merc):
				var plus:= Button.new()
				plus.name = "GiveMerit_%d" % i
				plus.text = "＋"
				plus.set_meta(UI.SMALL_OK, "勲章の横の小さな「＋」")
				plus.focus_mode = Control.FOCUS_NONE
				plus.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				plus.tooltip_text = L.t("camp.band.give_tip", { "n": Run.free_merit })
				plus.add_theme_font_size_override("font_size", 18)
				plus.add_theme_color_override("font_color", Color(0.15, 0.1, 0.02))
				plus.add_theme_color_override("font_hover_color", Color(0.15, 0.1, 0.02))
				for state in ["normal", "hover", "pressed", "focus"]:
					var ball:= StyleBoxFlat.new()
					ball.bg_color = GOLD if state != "hover" else GOLD.lightened(0.2)
					ball.set_corner_radius_all(14)
					ball.content_margin_top = 0
					ball.content_margin_bottom = 2
					plus.add_theme_stylebox_override(state, ball)
				plus.custom_minimum_size = Vector2(26, 26)
				plus.size = Vector2(26, 26)
				plus.add_theme_font_size_override("font_size", 16)
				var medal_size:= 24.0 if full else 20.0
				plus.position = Vector2((w + (80.0 if as_number else shown * (medal_size + 4))) / 2 + 6, y - 3)
				var who: Merc = merc
				plus.pressed.connect(func(): camp.give_merit(who))
				spot.add_child(plus)
		y -= 33
		var bars:= Control.new()
		bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bars.size = Vector2(w, 32)
		bars.position = Vector2(0, y)
		spot.add_child(bars)
		var bar_w:= minf(w - 84, 120)
		bars.draw.connect(func():
			# HP と装甲：それぞれ太めの帯と、右に数字
			var font:= ThemeDB.fallback_font
			var x0:= (w - bar_w) / 2 - 24
			bars.draw_rect(Rect2(x0, 0, bar_w, 10), Color(0.15, 0.08, 0.07))
			bars.draw_rect(Rect2(x0, 0, bar_w * clampf(float(merc.hp) / maxf(merc.max_hp, 1), 0, 1), 10), HP_RED)
			bars.draw_string_outline(font, Vector2(x0 + bar_w + 5, 11), "%d/%d" % [merc.hp, merc.max_hp], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 3, Color(0, 0, 0, 0.8))
			bars.draw_string(font, Vector2(x0 + bar_w + 5, 11), "%d/%d" % [merc.hp, merc.max_hp], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 0.75, 0.72))
			var top_armor:= merc.max_armor()
			if top_armor > 0:
				bars.draw_rect(Rect2(x0, 17, bar_w, 10), Color(0.08, 0.1, 0.18))
				bars.draw_rect(Rect2(x0, 17, bar_w * clampf(float(merc.armor_now()) / top_armor, 0, 1), 10), ARMOR_BLUE)
				bars.draw_rect(Rect2(x0, 17, bar_w, 10), Color(0.55, 0.7, 1.0, 0.5), false, 1.0)
				bars.draw_string_outline(font, Vector2(x0 + bar_w + 5, 28), "%d/%d" % [merc.armor_now(), top_armor], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 3, Color(0, 0, 0, 0.8))
				bars.draw_string(font, Vector2(x0 + bar_w + 5, 28), "%d/%d" % [merc.armor_now(), top_armor], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.72, 0.82, 1.0)))
		y -= body.y + 4
		if sel:
			var glow:= Control.new()
			glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			glow.size = Vector2(w, 30)
			glow.position = Vector2(0, y + body.y - 18)
			spot.add_child(glow)
			glow.draw.connect(func():
				for k in 6:
					var r:= (w * 0.42) * (1.0 - k * 0.12)
					glow.draw_set_transform(Vector2(w / 2, 15), 0, Vector2(1, 0.22))
					glow.draw_circle(Vector2.ZERO, r, Color(1, 0.8, 0.3, 0.07 + k * 0.02))
				glow.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE))
		var art:= TextureRect.new()
		art.texture = load(merc._image_file())
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.size = body
		art.position = Vector2((w - body.x) / 2, y)
		spot.add_child(art)
		# 装備の印（絵の右下に丸い枠で。武器・鎧の2つまで）
		var gear_x:= (w + body.x) / 2 - 34
		for slot_id in [merc.armor_item, merc.slot_item(Equipment.WEAPON)]:
			if String(slot_id) == "":
				continue
			var ring:= _gear_ring(String(slot_id), 30)
			ring.position = Vector2(gear_x, y + body.y - 40)
			spot.add_child(ring)
			gear_x -= 32
		y -= 30
		var name_label:= OptionsScreen._text(merc.shown_mark_name(), 20 if count < 6 else 18, GOLD if sel else INK)
		UI.use_title_font(name_label)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.size = Vector2(w, 28)
		name_label.position = Vector2(0, y)
		name_label.clip_text = true
		spot.add_child(name_label)
		# 名前の上に系統の札（装備の画面と同じ見え方）。系統の無い者は★だけ
		var tag:= _line_tag(merc, count >= 5)
		if tag != null:
			y -= 32
			spot.add_child(tag)
			tag.reset_size()
			tag.position = Vector2((w - tag.size.x) / 2, y)
		else:
			y -= 20
			var stars:= UI.make_stars(merc.tier, 15)
			stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			stars.size = Vector2(w, 18)
			stars.position = Vector2(0, y)
			spot.add_child(stars)
		if merc.can_promote():
			y -= 24
			# 昇進できる者は、戦功のメダルの下に金の「昇進」ボタン（押すと昇進。光らせてひと目で分かるように）
			var go:= _promote_button(merc)
			go.name = "PromoteButton_%d" % i
			go.position = Vector2((w - 120) / 2, 330)
			spot.add_child(go)
		elif merc.can_drill():
			# ★5 は戦功がたまると「鍛錬」（体・腕・鎧のどれかを伸ばす）。昇進と同じ金のボタン
			var drill_go:= _promote_button(merc, true)
			drill_go.name = "DrillButton_%d" % i
			drill_go.position = Vector2((w - 120) / 2, 330)
			spot.add_child(drill_go)


func _gear_ring(id: String, size: float) -> Control:
	var ring:= Control.new()
	ring.size = Vector2(size, size)
	ring.mouse_filter = Control.MOUSE_FILTER_PASS
	ring.tooltip_text = Equipment.item_name(id)
	var icon:= Equipment.icon(id)
	ring.draw.connect(func():
		var c:= Vector2(size, size) / 2
		ring.draw_circle(c, size / 2, Color(0.12, 0.1, 0.08, 0.95))
		ring.draw_arc(c, size / 2 - 1, 0, TAU, 32, GOLD, 1.5, true)
		if icon != null:
			ring.draw_texture_rect(icon, Rect2(c - Vector2(size, size) * 0.33, Vector2(size, size) * 0.66), false))
	return ring


func _on_merc_input(event: InputEvent, merc: Merc, spot: Control) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag_merc = merc
			drag_from = event.global_position
			dragging = false
		else:
			_drop_lift()
			if dragging and drag_merc != null:
				_drop(event.global_position)
			elif drag_merc == merc:
				selected = merc
				Sfx.play("tab")
				rebuild()
			drag_merc = null
			dragging = false
	elif event is InputEventMouseMotion and drag_merc != null:
		if not dragging and event.global_position.distance_to(drag_from) > 16:
			dragging = true
		if dragging:
			spot.modulate.a = 0.35
			_lift(merc, event.global_position)


# つかんでいる傭兵の絵を、カーソルに付いてくるように持ち上げて見せる。落とす先には金の印
var lifted: Control = null

func _lift(merc: Merc, at: Vector2) -> void:
	if lifted == null or not is_instance_valid(lifted):
		lifted = Control.new()
		lifted.name = "LiftedMerc"
		lifted.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lifted.top_level = true
		lifted.z_index = 50
		lifted.size = Vector2(150, 150)
		var art:= TextureRect.new()
		art.texture = load(merc._image_file())
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.size = Vector2(150, 150)
		lifted.draw.connect(func():
			# 足もとの影と、落とす先の印
			lifted.draw_set_transform(Vector2(75, 160), 0, Vector2(1, 0.25))
			lifted.draw_circle(Vector2.ZERO, 55, Color(0, 0, 0, 0.45))
			lifted.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE))
		lifted.add_child(art)
		lifted.rotation = -0.06
		lifted.pivot_offset = Vector2(75, 75)
		lifted.scale = Vector2(1.08, 1.08)
		add_child(lifted)
		Sfx.play("tab")
	lifted.global_position = at - Vector2(75, 110)
	# いちばん近い並びの場所を金の線で示す
	var best:= -1
	var dist:= INF
	for i in merc_spots.size():
		var d:= absf(merc_spots[i].get_global_rect().get_center().x - at.x)
		if d < dist:
			dist = d
			best = i
	for i in merc_spots.size():
		var spot_i: Control = merc_spots[i]
		if merc_spots[i].get_meta("merc", null) == merc:
			continue
		spot_i.modulate = Color(1.3, 1.15, 0.75) if i == best else Color.WHITE


func _drop_lift() -> void:
	if lifted != null and is_instance_valid(lifted):
		lifted.queue_free()
	lifted = null


# 絵をつかんで動かすと、落とした所の並びに入れ替える（右が先頭）
func _drop(at: Vector2) -> void:
	var party: Array = Battle_party()
	var from:= party.find(drag_merc)
	var to:= from
	var best:= INF
	for i in merc_spots.size():
		var spot: Control = merc_spots[i]
		var d:= absf(spot.get_global_rect().get_center().x - at.x)
		if d < best:
			best = d
			to = i
	if from < 0 or to == from:
		rebuild()
		return
	party.remove_at(from)
	party.insert(to, drag_merc)
	Sfx.play("swap")
	camp._refresh()


# ---------------------------------------------------------------- 下の帯（選んだ傭兵）

func _build_band(view: Vector2) -> void:
	var band:= Control.new()
	band.name = "CampBand"
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(band, 0, view.y - BAND_H, view.x, BAND_H)
	band.draw.connect(func():
		var colors:= PackedColorArray([Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.72), Color(0, 0, 0, 0.72)])
		band.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(view.x, 0), Vector2(view.x, 40), Vector2(0, 40)]),
			PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.72), Color(0, 0, 0, 0.72)]))
		band.draw_rect(Rect2(0, 40, view.x, BAND_H - 40), Color(0, 0, 0, 0.72))
		# 木の枠で囲う（釘留めの板の縁、内側は暗い板、細い金の線）
		var frame:= Rect2(14, 6, view.x - 348, BAND_H - 10)
		GameFrame.draw_plank(band, frame, false, false, false)
		var inner:= frame.grow(-9)
		band.draw_rect(inner, Color(0.09, 0.065, 0.045, 0.96))
		band.draw_rect(inner, Color(0.86, 0.68, 0.3, 0.55), false, 1.5)
		band.draw_rect(inner.grow(-4), Color(0.86, 0.68, 0.3, 0.18), false, 1.0)
		for c in [frame.position + Vector2(5, 5), Vector2(frame.end.x - 5, frame.position.y + 5), Vector2(frame.position.x + 5, frame.end.y - 5), frame.end - Vector2(5, 5)]:
			band.draw_circle(c, 3.6, Color(0.12, 0.08, 0.05))
			band.draw_circle(c - Vector2(1, 1), 2.0, Color(0.72, 0.66, 0.55))
		for x in [372.0, 610.0, 760.0]:
			for k in 10:
				var a:= sin(PI * (k + 0.5) / 10.0) * 0.8
				band.draw_line(Vector2(x, 18 + k * 13), Vector2(x, 18 + (k + 1) * 13), Color(GOLD_LINE, a), 1.0))
	if selected == null:
		return
	var merc:= selected
	# ① 名前・職★・HP・装甲・生まれと素質
	var name_label:= OptionsScreen._text(merc.shown_mark_name(), 30, INK)
	UI.use_title_font(name_label)
	# 名前の横に「名前を変える」「解雇」
	var name_row:= HBoxContainer.new()
	name_row.name = "BandNameRow"
	name_row.add_theme_constant_override("separation", 6)
	name_row.add_child(name_label)
	var who: Merc = merc
	var name_text: String = MercTypes.shown_name(merc.display_name)
	if name_text.length() * 30 > 230:
		name_label.add_theme_font_size_override("font_size", maxi(int(230.0 / name_text.length()), 16))
	var rename:= _band_small_button("", L.t("r494.rename.tip"))
	rename.icon = Icons.texture("rename_brush")
	rename.expand_icon = true
	rename.custom_minimum_size = Vector2(34, 30)
	rename.name = "BandRename"
	rename.pressed.connect(func(): camp.open_rename(who))
	name_row.add_child(rename)
	if load("res://scripts/battle.gd").party.size() > 1 and not merc.keystone:
		var fire:= _band_small_button(L.t("camp.dismiss"), L.t("camp.dismiss.ask", { "name": MercTypes.shown_name(merc.display_name) }))
		fire.name = "BandDismiss"
		fire.add_theme_color_override("font_color", Color(1, 0.6, 0.5))
		fire.pressed.connect(func(): camp.ask_dismiss(who))
		name_row.add_child(fire)
	_put(name_row, 40, view.y - BAND_H + 14)
	var stats:= HBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	var job_box:= HBoxContainer.new()
	job_box.add_theme_constant_override("separation", 4)
	job_box.add_child(OptionsScreen._text(merc.job_name, 17, DIM))
	var job_stars:= UI.make_stars(merc.tier, 16)
	job_stars.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	job_box.add_child(job_stars)
	# 道の特性と、昇進で選んだ特性は、★の右に絵で並べる（カーソル・右クリックで名前と説明）
	for perk_id in merc.all_perks():
		var perk_mark: Control = Perks.chip(perk_id, 18, perk_id == merc.path_perk(), merc.tier)
		perk_mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		job_box.add_child(perk_mark)
	_put(job_box, 40, view.y - BAND_H + 52)
	stats.add_child(Icons.number("hp", L.t("camp.stat.hp"), "%d/%d" % [merc.hp, merc.max_hp], "", 17, 17, INK))
	if merc.max_armor() > 0:
		stats.add_child(Icons.number("armor", L.t("camp.stat.armor"), "%d/%d" % [merc.armor_now(), merc.max_armor()], "", 17, 17, INK))
	# 生まれと素質は、HP・装甲の右にアイコンだけで並べる（カーソルで名前と説明）
	for mark in _band_marks(merc):
		stats.add_child(mark)
	_put(stats, 40, view.y - BAND_H + 80)
	# ② カード（手札のように左から重ねる）
	var deck_box:= Control.new()
	deck_box.name = "BandCards"
	deck_box.mouse_filter = Control.MOUSE_FILTER_STOP
	deck_box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_put(deck_box, 384, view.y - BAND_H + 22, 214, 120)
	var deck_owner: Merc = merc
	deck_box.gui_input.connect(func(event: InputEvent):
		if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
			DeckView.open(camp, camp.hover_sound, DeckView.BY_OWNER, deck_owner))
	# カードは重ねず、名前の札を 2列に並べる（コストと種類の色。カーソルで中身、押すとデッキ）
	var paths: Array = merc.cards.keys()
	var rows: int = maxi(ceili(paths.size() / 2.0), 1)
	var tag_h: float = minf(24.0, 118.0 / rows - 2.0)
	var tag_w:= 105.0
	for i in paths.size():
		var data:= merc.card_data(String(paths[i]))
		if data == null:
			continue
		var tag:= PanelContainer.new()
		var box:= StyleBoxFlat.new()
		var kind_color: Color = CardView.BAND_COLORS.get(CardView.kind_of(data), Color(0.35, 0.36, 0.4))
		box.bg_color = kind_color.darkened(0.35)
		box.border_color = kind_color.lightened(0.2)
		box.set_border_width_all(1)
		box.set_corner_radius_all(3)
		box.content_margin_left = 3
		box.content_margin_right = 3
		tag.add_theme_stylebox_override("panel", box)
		tag.mouse_filter = Control.MOUSE_FILTER_PASS
		tag.tooltip_text = "%s\n%s" % [data.shown_name(), data.describe_for_tier(merc.card_tier())]
		var line:= HBoxContainer.new()
		line.add_theme_constant_override("separation", 3)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_child(line)
		var cost:= OptionsScreen._text(str(data.cost), int(minf(13.0, tag_h - 8.0)), GOLD)
		cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(cost)
		var copies: int = int(merc.cards[paths[i]])
		var card_label:= OptionsScreen._text(data.shown_name() + (" ×%d" % copies if copies > 1 else ""), int(minf(13.0, tag_h - 8.0)), Color(1, 0.96, 0.9))
		card_label.clip_text = true
		card_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(card_label)
		tag.position = Vector2((i % 2) * (tag_w + 4), (i / 2) * (tag_h + 2))
		tag.size = Vector2(tag_w, tag_h)
		tag.custom_minimum_size = Vector2(tag_w, tag_h)
		deck_box.add_child(tag)
	var count_label:= OptionsScreen._text(str(merc.card_count()), 15, DIM)
	_put(count_label, 584, view.y - BAND_H + 112)
	# ③ 昇進：勲章の絵＋「今 / 要る数」（数が多くても収まる）と細い棒、次の職の小さな絵＋名前。「与える」と余った戦功
	# ★4で止まる者（自警団・ゴブリンなど）には、上の職を見せない
	var next_id:= merc.next_type() if merc.tier < merc.tier_cap() else ""
	var col_x:= 622.0
	var col_w:= 128.0
	var goal:= merc.merit_goal()
	var promo:= HBoxContainer.new()
	promo.name = "BandMerit"
	promo.add_theme_constant_override("separation", 6)
	_put(promo, col_x, view.y - BAND_H + 16)
	var medal:= TextureRect.new()
	medal.texture = Icons.texture("merit")
	medal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	medal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	medal.custom_minimum_size = Vector2(18, 22)
	promo.add_child(medal)
	var ready: bool = goal > 0 and merc.merit >= goal
	promo.add_child(OptionsScreen._text("%d / %d" % [merc.merit, goal] if goal > 0 else str(merc.merit), 17, GOLD if ready else INK))
	if goal > 0:
		var bar:= Control.new()
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(bar, col_x, view.y - BAND_H + 44, col_w, 6)
		var fill: float = clampf(float(merc.merit) / float(goal), 0.0, 1.0)
		bar.draw.connect(func():
			bar.draw_rect(Rect2(0, 0, col_w, 6), Color(1, 1, 1, 0.12))
			bar.draw_rect(Rect2(0, 0, col_w * fill, 6), GOLD))
	if next_id != "":
		var next_row:= HBoxContainer.new()
		next_row.add_theme_constant_override("separation", 4)
		next_row.mouse_filter = Control.MOUSE_FILTER_PASS
		next_row.tooltip_text = MercTypes.job_name(next_id) + " " + "★".repeat(merc.tier + 1)
		_put(next_row, col_x, view.y - BAND_H + 56)
		next_row.add_child(OptionsScreen._text("▶", 12, GOLD))
		var next_art:= TextureRect.new()
		next_art.texture = load(MercTypes.image_path(next_id, merc.look))
		next_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		next_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		next_art.custom_minimum_size = Vector2(26, 32)
		next_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		next_row.add_child(next_art)
		var next_name:= OptionsScreen._text(MercTypes.job_name(next_id), 13, INK)
		next_name.clip_text = true
		next_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		next_name.custom_minimum_size.x = col_w - 46
		next_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		next_row.add_child(next_name)
		var next_stars:= OptionsScreen._text("★".repeat(merc.tier + 1), 11, GOLD)
		_put(next_stars, col_x + 46, view.y - BAND_H + 80)
	var give:= OptionsScreen._link(L.t("camp.band.give"), 15, GOLD if Run.can_give_merit(merc) else DIM, null)
	OptionsScreen._box(give)
	give.name = "BandGive"
	give.icon = Icons.texture("merit")
	give.expand_icon = false
	give.add_theme_constant_override("icon_max_width", 16)
	give.disabled = not Run.can_give_merit(merc)
	give.pressed.connect(func(): camp.give_merit(merc))
	_put(give, col_x, view.y - BAND_H + 102)
	if Run.free_merit > 0:
		var left:= _badge(Run.free_merit, Vector2.ZERO, GOLD, Color(0.15, 0.1, 0.02))
		_put(left, col_x + 96, view.y - BAND_H + 104)
	# ④ 装備：印＋名前（武器・鎧の2行）、その下に「装備」
	var gear_y:= view.y - BAND_H + 22
	for slot in [Equipment.WEAPON, Equipment.ARMOR]:
		var id:= merc.slot_item(slot)
		# 1枠ずつ囲い。空きは枠だけ（押すと装備の画面へ）。付いている物は右クリックで詳しく
		var cell:= PanelContainer.new()
		cell.name = "BandSlot_" + slot
		cell.custom_minimum_size = Vector2(152, 28)
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cell.tooltip_text = (Equipment.item_name(id) + "\n" + Equipment.describe(id) if id != "" else L.t("camp.band.slot_empty", { "slot": Equipment.slot_name(slot) }))
		var frame:= StyleBoxFlat.new()
		frame.bg_color = Color(0, 0, 0, 0.35)
		frame.border_color = Color(INK.r, INK.g, INK.b, 0.5) if id != "" else Color(GOLD.r, GOLD.g, GOLD.b, 0.55)
		frame.set_border_width_all(1)
		frame.set_corner_radius_all(4)
		frame.content_margin_left = 4
		frame.content_margin_right = 8
		cell.add_theme_stylebox_override("panel", frame)
		var line:= HBoxContainer.new()
		line.add_theme_constant_override("separation", 6)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(line)
		var icon:= TextureRect.new()
		icon.texture = Equipment.icon(id) if id != "" else Icons.texture("slot_armor" if slot == Equipment.ARMOR else "slot_weapon")
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(22, 22)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if id == "":
			icon.modulate = Color(1, 1, 1, 0.45)
		line.add_child(icon)
		var word:= OptionsScreen._text(Equipment.item_name(id) if id != "" else L.t("camp.band.slot_empty", { "slot": Equipment.slot_name(slot) }), 14, INK if id != "" else DIM)
		word.mouse_filter = Control.MOUSE_FILTER_IGNORE
		word.clip_text = true
		word.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		word.custom_minimum_size.x = 112
		word.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(word)
		var item_id:= id
		cell.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed:
				if event.button_index == MOUSE_BUTTON_RIGHT and item_id != "":
					_item_detail(item_id)
				elif event.button_index == MOUSE_BUTTON_LEFT:
					show_mode("gear"))
		_put(cell, 776, gear_y - 2)
		gear_y += 32
	var gear_link:= OptionsScreen._link(L.t("camp.band.gear"), 18, INK, null)
	OptionsScreen._box(gear_link)
	gear_link.name = "BandGear"
	gear_link.pressed.connect(func(): show_mode("gear"))
	_put(gear_link, 776, gear_y + 6)
	_build_depart(view)


func _build_depart(view: Vector2) -> void:
	# 右下：出発。枠ごと押せる大きなボタン（赤茶の地に金の縁）と払う額
	var depart:= Button.new()
	depart.name = "CampDepart"
	depart.text = "  " + L.t("camp.band.depart") + "  ▶"
	depart.alignment = HORIZONTAL_ALIGNMENT_LEFT
	depart.focus_mode = Control.FOCUS_NONE
	depart.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	depart.set_meta(UI.SMALL_OK, "出発ボタン")
	depart.add_theme_font_size_override("font_size", 30)
	UI.use_title_font(depart)
	for state in ["font_color", "font_focus_color", "font_pressed_color", "font_hover_color"]:
		depart.add_theme_color_override(state, Color(1, 0.93, 0.75))
	depart.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	depart.add_theme_constant_override("outline_size", 4)
	for state in ["normal", "hover", "pressed", "focus"]:
		var box:= StyleBoxFlat.new()
		box.bg_color = {"normal": Color(0.5, 0.16, 0.1, 0.92), "hover": Color(0.62, 0.22, 0.12, 0.95), "pressed": Color(0.38, 0.12, 0.08, 0.95), "focus": Color(0.5, 0.16, 0.1, 0.92)}[state]
		box.border_color = GOLD
		box.set_border_width_all(2)
		box.set_corner_radius_all(6)
		box.shadow_color = Color(0, 0, 0, 0.5)
		box.shadow_size = 6
		depart.add_theme_stylebox_override(state, box)
	_put(depart, view.x - 320, view.y - 96, 280, 70)
	# 1回押せば、そのまま地図へ（確かめは出さない）
	depart.pressed.connect(func():
		if _site() == WorldMap.REST:
			camp._leave_rest()
		else:
			camp.open_map())
	var cost:= depart_cost()
	var money:= Icons.number("gold", L.t("camp.band.depart_cost"), "−%d" % cost, "", 20, 20, Color(1, 0.55, 0.5) if Run.gold < cost else Color(1, 0.93, 0.75))
	money.mouse_filter = Control.MOUSE_FILTER_PASS
	money.tooltip_text = L.t("camp.band.depart_cost_tip", { "wage": Run.wages_due(), "repair": repair_cost() })
	depart.add_child(money)
	# 「出発」の字が長い言葉でも、額と重ならないようにする
	var word_w: float = depart.get_theme_font("font").get_string_size(depart.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	while word_w > 158.0 and depart.get_theme_font_size("font_size") > 20:
		depart.add_theme_font_size_override("font_size", depart.get_theme_font_size("font_size") - 1)
		word_w = depart.get_theme_font("font").get_string_size(depart.text, HORIZONTAL_ALIGNMENT_LEFT, -1, depart.get_theme_font_size("font_size")).x
	money.position = Vector2(maxf(170.0, word_w + 16.0), 22)


static func repair_cost() -> int:
	if not Settings.auto_repair:
		return 0
	var full:= Repair.full_here()
	return Repair.total(Repair.affordable(Battle_party(), full))


static func depart_cost() -> int:
	return Run.wages_due() + repair_cost()


# ---------------------------------------------------------------- 部品

func _badge(n: int, at: Vector2, fill: Color = Color(0.82, 0.18, 0.16), ink: Color = Color.WHITE) -> Control:
	var dot:= Control.new()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.size = Vector2(22, 22)
	dot.position = at
	dot.draw.connect(func():
		dot.draw_circle(Vector2(11, 11), 11, fill)
		var font:= dot.get_theme_default_font()
		var text:= str(n)
		var w:= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		dot.draw_string(font, Vector2(11 - w / 2, 16), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ink))
	return dot


func _menu_at(at: Vector2) -> Control:
	var old:= get_node_or_null("CampMenu")
	if old != null:
		old.free()
	var veil:= Control.new()
	veil.name = "CampMenu"
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.z_index = 20
	veil.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			veil.queue_free())
	add_child(veil)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.06, 0.05, 0.94)
	style.border_color = GOLD_LINE
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	veil.add_child(panel)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var view:= get_viewport_rect().size
	panel.position = Vector2(clampf(at.x, 8, view.x - 560), clampf(at.y, 8, view.y - 200))
	veil.set_meta("box", box)
	return veil


func _put(node: Control, x: float, y: float, w: float = -1, h: float = -1) -> void:
	add_child(node)
	node.position = Vector2(x, y)
	if w > 0 or h > 0:
		node.size = Vector2(w if w > 0 else node.size.x, h if h > 0 else node.size.y)


# 1行の RichTextLabel が幅を越えるあいだ、字を1ずつ小さくする（描いた幅で見る）
# 呼ぶまでに画面が作り直されて文が消えていることがある：型を付けずに受け、生きているか確かめてから使う



func _text_w(text: String, size: int) -> float:
	var font:= get_theme_default_font()
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x if font != null else text.length() * size


# ---------------------------------------------------------------- 装備タブ

const GRADE_ORDER:= ["master", "rare", "fine", "good", "common"]


# 傭兵を並べ、名前の下に丸い枠を2つ（武器・鎧）。選んだ装備が付けられる枠は金に光る
const GEAR_PARTY_Y:= 160.0
const GEAR_LIST_Y:= 316.0


func _build_gear_party(view: Vector2) -> void:
	var party: Array = Battle_party()
	var count:= party.size()
	if count == 0:
		return
	# 団のタブと同じ高さ・同じ並び：系統の札 → 名前 → 絵。絵の下（団のタブの勲章の所）に丸い枠を2つ
	var egg:= 1 if DragonEgg.carrying() else 0
	var scale_by:= 0.72 if count + egg >= 6 else 0.8
	var body:= Vector2(220, 240) * scale_by
	var step:= (view.x - 80.0) / (count + egg)
	# 絵は出さない（荷物の一覧を広く見せる）。系統の札・名前・丸い枠を上に詰める
	var art_y:= GEAR_PARTY_Y + 62.0
	body.y = 0.0
	var slot_kind:= String(Equipment.ITEMS[picked_item]["slot"]) if picked_item != "" else ""
	# 1人ぶん：左に小さな絵、右に系統の札・名前・丸い枠2つ（6人でも収まる幅）
	var small: bool = count + egg >= 5
	for i in count:
		var merc: Merc = party[i]
		var cx:= 40.0 + step * (i + egg + 0.5)
		var block_w: float = minf(step - 8.0, 280.0)
		var left: float = cx - block_w / 2.0
		var pic_w: float = 56.0 if small else 70.0
		var art:= TextureRect.new()
		art.texture = load(merc._image_file())
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(art, left, GEAR_PARTY_Y, pic_w, pic_w * 1.2)
		var rx: float = left + pic_w + 6.0
		var room: float = block_w - pic_w - 6.0
		var tag:= _line_tag(merc, small)
		if tag != null:
			add_child(tag)
			tag.reset_size()
			tag.position = Vector2(rx, GEAR_PARTY_Y)
			if tag.size.x > room:
				tag.scale = Vector2.ONE * (room / tag.size.x)
		var name_label:= OptionsScreen._text(merc.shown_mark_name(), 17 if small else 19, INK)
		UI.use_title_font(name_label)
		name_label.clip_text = true
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_put(name_label, rx + 4, GEAR_PARTY_Y + 30, room - 4, 26)
		var x:= rx + 18.0
		for slot in [Equipment.WEAPON, Equipment.ARMOR]:
			var id:= merc.slot_item(slot)
			var lit: bool = slot_kind == slot and merc.can_equip(picked_item)
			var ring:= _slot_ring(id, slot, lit, 36)
			ring.name = "Slot_%d_%s" % [i, slot]
			_put(ring, x - 18, GEAR_PARTY_Y + 58)
			ring.gui_input.connect(_on_slot_input.bind(merc, slot, lit))
			x += 46.0


# 系統（盾・槍・弓…）を一目で：系統アイコン＋「盾」＋職名の札を頭の上に
func _put_line_tag(merc: Merc, cx: float, y: float) -> void:
	var tag:= _line_tag(merc)
	if tag == null:
		return
	add_child(tag)
	tag.reset_size()
	tag.position = Vector2(cx - tag.size.x / 2, y)


# 系統の札：系統の印・系統名・職名・★（★はゲーム内と同じ、★の数ごとの色）
func _line_tag(merc: Merc, small: bool = false) -> PanelContainer:
	var line: String = MercTypes.line_of(merc.type_id)
	if line == "":
		return null
	var tag:= PanelContainer.new()
	tag.name = "LineTag"
	tag.mouse_filter = Control.MOUSE_FILTER_PASS
	tag.tooltip_text = L.t("camp.gear.line", { "line": MercTypes.line_name(line) })
	var box:= StyleBoxFlat.new()
	box.bg_color = Color(0.08, 0.06, 0.04, 0.78)
	box.border_color = GOLD_LINE
	box.set_border_width_all(1)
	box.set_corner_radius_all(12)
	box.content_margin_left = 8
	box.content_margin_right = 10
	box.content_margin_top = 2
	box.content_margin_bottom = 2
	tag.add_theme_stylebox_override("panel", box)
	var row:= HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(row)
	var chip:= Icons.chip(str(MercTypes.LINE_ICONS.get(line, "")), MercTypes.line_name(line), "", 18 if small else 22)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(chip)
	var head:= OptionsScreen._text(MercTypes.line_name(line), 15 if small else 18, GOLD)
	UI.use_title_font(head)
	row.add_child(head)
	row.add_child(OptionsScreen._text(MercTypes.job_name(merc.type_id), 13 if small else 15, INK))
	var stars:= UI.make_stars(merc.tier, 13 if small else 15)
	stars.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(stars)
	return tag


func _slot_ring(id: String, slot: String, lit: bool, size: float) -> Control:
	var ring:= Control.new()
	ring.size = Vector2(size, size)
	ring.custom_minimum_size = ring.size
	ring.mouse_filter = Control.MOUSE_FILTER_STOP
	ring.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ring.tooltip_text = Equipment.item_name(id) + "\n" + Equipment.describe(id) if id != "" else Equipment.slot_name(slot)
	var icon: Texture2D = Equipment.icon(id) if id != "" else Icons.texture("slot_armor" if slot == Equipment.ARMOR else "slot_weapon")
	ring.draw.connect(func():
		var c:= Vector2(size, size) / 2
		if lit:
			ring.draw_circle(c, size / 2 + 5, Color(1, 0.8, 0.3, 0.35))
		ring.draw_circle(c, size / 2, Color(0.1, 0.09, 0.08, 0.95))
		ring.draw_arc(c, size / 2 - 1, 0, TAU, 40, GOLD if lit or id != "" else Color(0.45, 0.43, 0.4), 2.0, true)
		if icon != null:
			ring.draw_texture_rect(icon, Rect2(c - Vector2(size, size) * 0.32, Vector2(size, size) * 0.64), false, Color.WHITE if id != "" else Color(1, 1, 1, 0.35)))
	return ring


func _on_slot_input(event: InputEvent, merc: Merc, slot: String, lit: bool) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if merc.slot_item(slot) != "":
			_item_detail(merc.slot_item(slot))
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if lit and picked_item != "":
		var index:= Run.stash.find(picked_item)
		if index >= 0:
			picked_item = ""
			camp.swap_item(merc, index)
			return
	# 何も選んでいないときに付いている物を押すと、外して荷物へ
	if picked_item == "" and merc.slot_item(slot) != "":
		camp.remove_item(merc, slot)


# 右クリックで装備の詳しい説明（もう一度押すか、どこかを押すと閉じる）
func _item_detail(id: String, pouch_id: String = "") -> void:
	var old_layer:= get_node_or_null("ItemDetail")
	if old_layer != null:
		old_layer.queue_free()
	var layer:= Control.new()
	layer.name = "ItemDetail"
	layer.z_index = 40
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer)
	var shade:= ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(shade)
	layer.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			layer.queue_free())
	var panel:= PanelContainer.new()
	var box:= StyleBoxFlat.new()
	box.bg_color = Color(0.07, 0.06, 0.05, 0.96)
	box.border_color = GOLD_LINE
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", box)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(panel)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var head:= HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	column.add_child(head)
	var icon:= TextureRect.new()
	# 道具袋の品も同じ形で詳しく見せる
	if pouch_id != "":
		var made:= Pouch.chip(pouch_id, 56)
		var pic = made.get("picture")
		made.queue_free()
		icon.texture = pic if pic is Texture2D else null
	else:
		icon.texture = Equipment.icon(id)
	icon.custom_minimum_size = Vector2(56, 56)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(icon)
	var title:= OptionsScreen._text(Pouch.item_name(pouch_id) if pouch_id != "" else Equipment.item_name(id), 26, GOLD)
	UI.use_title_font(title)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(title)
	var text:= OptionsScreen._text(Pouch.text(pouch_id) if pouch_id != "" else Equipment.describe_with_flavor(id), 18, INK)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 560
	column.add_child(text)
	if pouch_id == "":
		var power:= OptionsScreen._text(_power_text(id), 16, DIM)
		column.add_child(power)
	var hint:= OptionsScreen._text(L.t("camp.gear.detail_close"), 13, DIM)
	column.add_child(hint)
	panel.reset_size()
	panel.position = (size - panel.size) / 2


# 荷物の装備：1行の帯（印・数・名前・右に系統と強さ）を 3列×4行。格の高い順、同じ物はまとめて数
func _build_stash(view: Vector2) -> void:
	var counts:= {}
	var order: Array = []
	# 売れない装備（ローンウルフの剣など）も、外したら一覧に出す（また装備できるように。売るボタンだけ出さない）
	for id in Run.stash:
		if not counts.has(id):
			order.append(id)
		counts[id] = int(counts.get(id, 0)) + 1
	order.sort_custom(func(a, b): return _stash_less(a, b))
	# 1品1行の横長（仕込みと同じ）。傭兵の丸い枠の下から並べる
	var cols:= 1
	# 説明が入るよう、右の端まで伸ばす
	var cell:= Vector2(view.x - 90, 34)
	var y0:= GEAR_LIST_Y
	# 全部を縦に並べ、収まらなければスクロール
	var rows: int = order.size()
	var start:= 0
	var list_scroll:= ScrollContainer.new()
	list_scroll.name = "StashScroll"
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_put(list_scroll, 40, y0, cell.x + 16, view.y - y0 - 8)
	var list_box:= VBoxContainer.new()
	list_box.add_theme_constant_override("separation", 5)
	list_scroll.add_child(list_box)
	# 並べ替え（一覧のすぐ上）
	if order.size() > 1:
		var sorts:= HBoxContainer.new()
		sorts.name = "StashSort"
		sorts.add_theme_constant_override("separation", 14)
		sorts.add_child(OptionsScreen._text(L.t("camp.gear.sort"), 14, DIM))
		for pair in [["grade", "camp.gear.sort_grade"], ["slot", "camp.gear.sort_slot"], ["line", "camp.gear.sort_line"], ["name", "camp.gear.sort_name"]]:
			var key: String = pair[0]
			var pick:= OptionsScreen._link(L.t(String(pair[1])), 15, INK, null)
			pick.name = "Sort_" + key
			OptionsScreen._mark(pick, stash_sort == key)
			pick.pressed.connect(func():
				stash_sort = key
				stash_scroll = 0
				Sfx.play("tab")
				rebuild())
			sorts.add_child(pick)
		_put(sorts, 40, y0 - 32)
	for k in mini(cols * rows, order.size() - start):
		var id: String = order[start + k]
		var col:= k % cols
		var row:= k / cols
		var bar:= _stash_bar(id, int(counts[id]), cell)
		bar.custom_minimum_size = cell
		list_box.add_child(bar)
	var left:= 0
	if false:
		var more:= OptionsScreen._link(L.t("camp.gear.more", { "n": maxi(left, 0) }) if left > 0 else L.t("camp.gear.back_up"), 15, DIM, null)
		more.pressed.connect(func():
			stash_scroll = stash_scroll + 1 if left > 0 else 0
			rebuild())
		_put(more, view.x - 210, view.y - 40)
	if order.is_empty():
		var none:= OptionsScreen._text(L.t("camp.gear.none"), 16, DIM)
		_put(none, 40, view.y - 60)
	# 右下：売る（選んだ物に効く）
	if picked_item != "":
		var index:= Run.stash.find(picked_item)
		if index >= 0 and not Equipment.bound(picked_item):
			var box:= Control.new()
			box.name = "SellBox"
			_put(box, view.x - 220, view.y - 120, 180, 60)
			box.draw.connect(func():
				box.draw_line(Vector2(0, 2), Vector2(180, 2), GOLD_LINE, 1.5)
				box.draw_line(Vector2(0, 58), Vector2(180, 58), GOLD_LINE, 1.5))
			var sell:= OptionsScreen._link(L.t("camp.gear.sell", { "n": Repair.stash_sell_price(index) }), 22, INK, null)
			OptionsScreen._box(sell)
			sell.name = "SellPicked"
			sell.icon = Icons.texture("gold")
			sell.add_theme_constant_override("icon_max_width", 22)
			sell.pressed.connect(func():
				camp.sell(index)
				picked_item = ""
				camp._refresh())
			box.add_child(sell)
			sell.position = Vector2(16, 12)


# 装備の1行：右へはみ出す文は、収まるまで字を小さくする（絵の印は字1つ半ぶんと数える）
static func _fit_gear_line(effect: RichTextLabel, scale_by: float) -> void:
	var font:= effect.get_theme_font("normal_font")
	var plain: String = RegEx.create_from_string("\\[img[^\\]]*\\][^\\[]*\\[/img\\]").sub(effect.text, "　", true)
	plain = RegEx.create_from_string("\\[/?(color|b|i|font_size)[^\\]]*\\]").sub(plain, "", true).replace("[lb]", "[").replace("[rb]", "]")
	var size_now: int = mini(UI.fs(effect.get_theme_font_size("normal_font_size")), 16)
	var started:= size_now
	effect.set_meta(UI.SMALL_OK, "1行に収める説明")
	while size_now > 9 and font.get_string_size(plain, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(size_now * scale_by)).x + 8.0 > effect.size.x:
		size_now -= 1
	effect.add_theme_font_size_override("normal_font_size", size_now)
	effect.position.y += (started - size_now) * 0.7


func _stash_bar(id: String, count: int, cell: Vector2) -> Control:
	var bar:= Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	bar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bar.tooltip_text = Equipment.describe(id)
	var picked:= id == picked_item
	var grade_color:= Grades.color(Grades.of_item(id))
	bar.draw.connect(func():
		bar.draw_rect(Rect2(Vector2.ZERO, cell), Color(0, 0, 0, 0.55))
		bar.draw_rect(Rect2(Vector2.ZERO, cell), GOLD if picked else Color(1, 1, 1, 0.12), false, 2.0 if picked else 1.0)
		bar.draw_rect(Rect2(4, 4, 32, 32), Color(0.1, 0.09, 0.08))
		bar.draw_rect(Rect2(4, 4, 32, 32), grade_color, false, 2.0))
	var icon_rect:= TextureRect.new()
	icon_rect.texture = Equipment.icon(id)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_rect.position = Vector2(7, 7)
	icon_rect.size = Vector2(26, 26)
	bar.add_child(icon_rect)
	if count > 1:
		var n:= OptionsScreen._text(str(count), 12, INK)
		bar.add_child(n)
		n.position = Vector2(30, 20)
	var name_label:= OptionsScreen._text(Equipment.item_name(id), 16, grade_color.lightened(0.2) if Grades.of_item(id) != "common" else INK)
	bar.add_child(name_label)
	name_label.position = Vector2(46, 8)
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.size = Vector2(180, 22)
	# 札（［弓］［重］など）と、効果の文（全部）。持てる人がいなければ右に赤く
	var nobody: bool = not Equipment.party_can_wear(id)
	var tag_text:= _gear_tag_text(id)
	var tag:= OptionsScreen._text(tag_text, 14, Color(0.95, 0.84, 0.6))
	bar.add_child(tag)
	tag.position = Vector2(232, 8)
	# 札が長い言葉（[Engineer] など）では、効果の文の始まりを右へずらす
	var effect_x: float = maxf(300.0, 232.0 + tag.get_theme_font("font").get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 10.0)
	var effect_text:= _gear_effect_text(id, tag_text)
	var right_w: float = tag.get_theme_font("font").get_string_size(L.t("camp.shop.nobody_short"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 20.0 if nobody else 0.0
	# 強さはアイコン＋数字（剣＝ダメージ、盾＝ブロック、鎧＝装甲）
	var effect:= RichTextLabel.new()
	effect.bbcode_enabled = true
	effect.scroll_active = false
	effect.autowrap_mode = TextServer.AUTOWRAP_OFF
	effect.clip_contents = true
	# とても長い説明だけ、切れないように字を少し小さくする
	effect.add_theme_font_size_override("normal_font_size", 15 if UI.strip_bad(effect_text).length() <= 50 else 13)
	effect.add_theme_color_override("default_color", INK)
	effect.text = UI.tint_bad(ShopView.stat_icons(effect_text, 16))
	effect.tooltip_text = Equipment.describe(id)
	effect.mouse_filter = Control.MOUSE_FILTER_PASS
	bar.add_child(effect)
	effect.position = Vector2(effect_x, 6)
	effect.size = Vector2(cell.x - effect_x - 8 - right_w, 24)
	# 設定の「文字の大きさ」の倍率は、あとから掛かる
	_fit_gear_line(effect, load("res://scripts/text_scale.gd").factor_of(self))
	if nobody:
		var power:= OptionsScreen._text(L.t("camp.shop.nobody_short"), 14, Color(1.0, 0.45, 0.38))
		power.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		bar.add_child(power)
		power.clip_text = true
		power.position = Vector2(cell.x - right_w - 10, 8)
		power.size = Vector2(right_w, 20)
	# 押して離すと選ぶ。長押し（0.5秒）で詳しい画面。右クリックでも詳しい画面
	var hold:= { "down": false, "fired": false }
	bar.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			_item_detail(id)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				hold["down"] = true
				hold["fired"] = false
				get_tree().create_timer(0.5).timeout.connect(func():
					if is_instance_valid(bar) and hold["down"] and not hold["fired"]:
						hold["fired"] = true
						_item_detail(id))
			else:
				var was_down: bool = hold["down"]
				hold["down"] = false
				if was_down and not hold["fired"]:
					picked_item = "" if picked_item == id else id
					Sfx.play("tab")
					rebuild()
		elif event is InputEventMouseMotion and hold["down"] and event.relative.length() > 6.0:
			# 動かしたら（スクロールなど）長押しをやめる
			hold["down"] = false)
	return bar


# 並べ替えの順
static func _stash_less(a: String, b: String) -> bool:
	var ga:= GRADE_ORDER.find(Grades.of_item(a))
	var gb:= GRADE_ORDER.find(Grades.of_item(b))
	match stash_sort:
		"slot":
			var sa: String = String(Equipment.ITEMS[a].get("slot", ""))
			var sb: String = String(Equipment.ITEMS[b].get("slot", ""))
			if sa != sb:
				return sa == Equipment.WEAPON
		"line":
			var la: String = MercTypes.line_name(Equipment.wield_line(a)) if Equipment.wield_line(a) != "" else Equipment.weight_name(a)
			var lb: String = MercTypes.line_name(Equipment.wield_line(b)) if Equipment.wield_line(b) != "" else Equipment.weight_name(b)
			if la != lb:
				return la < lb
		"name":
			return Equipment.item_name(a) < Equipment.item_name(b)
	return ga < gb if ga != gb else Equipment.item_name(a) < Equipment.item_name(b)


# 装備の札：武器は［系統］、鎧は［重さ］
static func _gear_tag_text(id: String) -> String:
	var item: Dictionary = Equipment.ITEMS[id]
	if item.get("slot", "") == Equipment.ARMOR:
		var w:= Equipment.weight_name(id)
		return "［%s］" % w if w != "" else ""
	var line:= Equipment.wield_line(id)
	return "［%s］" % MercTypes.line_name(line) if line != "" else ""


# 効果の文：強さ（ダメージ・ブロック・装甲）と、ほかの効果を1行に
static func _gear_effect_text(id: String, tag_text: String) -> String:
	var item: Dictionary = Equipment.ITEMS[id]
	var parts: Array = []
	if item.get("slot", "") == Equipment.ARMOR:
		# 鎧の説明は1行（装甲・効果・デメリット）なので、装甲の数のあとに残りをそのまま出す
		parts.append(L.t("camp.gear.armor_n", { "n": int(item.get("armor", 0)) }))
		for line in Equipment.armor_notes(id):
			parts.append(line)
		return "　".join(PackedStringArray(parts))
	else:
		var short: String = Equipment.short_effect(id).replace("　", " ").strip_edges()
		if tag_text != "" and short.begins_with(tag_text):
			short = short.substr(tag_text.length()).strip_edges()
		# 先頭の［特殊］などの札は出さない（数字の無い武器は、効果だけ）
		for pair in [["［", "］"], ["[", "]"]]:
			if short.begins_with(pair[0]) and short.find(pair[1]) > 0:
				short = short.substr(short.find(pair[1]) + 1).strip_edges()
		if short != "":
			parts.append(short)
	var perk_key: String = "item.%s.perk_text" % id
	if L.has(perk_key) and not parts.any(func(seen): return String(seen).contains(L.t(perk_key))):
		parts.append(L.t(perk_key))
	var lines: PackedStringArray = Equipment.describe(id).split("\n")
	for k in range(1, lines.size()):
		var more: String = lines[k].strip_edges()
		if more == "" or more == L.t("item.wield.party_none"):
			continue
		if parts.any(func(seen): return String(seen).contains(more) or more.contains(String(seen))):
			continue
		# 書き出しが同じ文（短い説明と詳しい説明で数字だけ違うなど）は、詳しい説明のほうを残す
		var same_start:= -1
		for i in parts.size():
			var seen_text:= String(parts[i])
			var cut:= seen_text.find("＋") if seen_text.begins_with("＋") == false and seen_text.find("＋") > 0 and seen_text.find("＋") < 4 else -1
			if seen_text.length() >= 10 and more.length() >= 10 and seen_text.contains(more.left(10)):
				same_start = i
		if same_start >= 0:
			var seen_part:= String(parts[same_start])
			var at:= seen_part.find(more.left(10))
			parts[same_start] = (seen_part.left(at) + more).strip_edges()
			continue
		parts.append(more)
	return "　".join(PackedStringArray(parts))


static func _power_text(id: String) -> String:
	var item: Dictionary = Equipment.ITEMS[id]
	if item.get("slot", "") == Equipment.ARMOR:
		var w:= Equipment.weight_name(id)
		return ("［%s］" % w if w != "" else "") + L.t("camp.gear.armor_n", { "n": int(item.get("armor", 0)) })
	var line:= Equipment.wield_line(id)
	var tag:= "［%s］" % MercTypes.line_name(line) if line != "" else ""
	if int(item.get("block", 0)) > 0:
		return tag + L.t("camp.gear.block_n", { "n": int(item["block"]) })
	return tag + L.t("camp.gear.damage_n", { "n": int(item.get("damage", 0)) })


# ---------------------------------------------------------------- 仕込みタブ

# 仕込みは1行の帯（印・数・名前・効果）を 2列×8行。格の高い順、同じ物はまとめて数。まだ見ていない物は赤い点
func _build_fit_list(view: Vector2) -> void:
	var counts:= {}
	var fresh:= {}
	var order: Array = []
	var flags: Array = Fittings.new_flags()
	for i in Run.fittings.size():
		var id: String = Run.fittings[i]
		if not counts.has(id):
			order.append(id)
		counts[id] = int(counts.get(id, 0)) + 1
		if i < flags.size() and flags[i]:
			fresh[id] = true
	order.sort_custom(func(a, b):
		var ga:= Fittings.GRADE_ORDER.find(Fittings.grade_of(a))
		var gb:= Fittings.GRADE_ORDER.find(Fittings.grade_of(b))
		return ga < gb if ga != gb else Fittings.fitting_name(a) < Fittings.fitting_name(b))
	# 荷物のタブと同じ作り：板の上に、品ごとの区切った枠。押すと選ぶ・2回続けて押すと付ける画面へ。その場で売れる（野営の値）
	var list:= _item_board(view, L.t("camp.fit.note"))
	if order.is_empty():
		list.add_child(OptionsScreen._text(L.t("camp.fit.none"), 18, DIM))
		return
	for id in order:
		var fit_id: String = id
		var grade_color:= Grades.color(Fittings.grade_of(fit_id))
		var chip:= Fittings.chip(fit_id, 40)
		var name_text:= Fittings.fitting_name(fit_id) + (" ×%d" % int(counts[fit_id]) if int(counts[fit_id]) > 1 else "")
		var extra:= Fittings.fit_row(fit_id, 20)
		var block:= _item_block({ "key": "fit_" + fit_id, "chip": chip, "name": name_text, "color": grade_color.lightened(0.2) if Fittings.grade_of(fit_id) != "common" else INK,
			"about": Fittings.fitting_text(fit_id), "need": Fittings.fit_text(fit_id), "extra": extra, "price": Fittings.sell_price(fit_id), "fresh": fresh.has(fit_id), "picked": fit_id == picked_fit,
			"sell": func():
				var at:= Run.fittings.find(fit_id)
				if at >= 0:
					camp.sell_fitting(at)
				if not Run.fittings.has(picked_fit):
					picked_fit = ""
				camp._refresh(),
			"action": L.t("camp.fit.attach_short"),
			"act": func():
				picked_fit = fit_id
				show_mode("attach"),
			"tap": func():
				picked_fit = "" if picked_fit == fit_id else fit_id
				Sfx.play("tab")
				rebuild(),
			"double": func():
				picked_fit = fit_id
				show_mode("attach") })
		list.add_child(block)


# 荷物・仕込みの板：説明の一行と、縦に送れる一覧（区切った枠を並べる）を返す
func _item_board(view: Vector2, note_text: String) -> VBoxContainer:
	# 備品の段（y=118〜152）に重ねない
	var y0:= 172.0
	var board:= GameFrame.board(Rect2(48, y0 - 12, view.x - 96, view.y - y0 - 20))
	add_child(board)
	var note:= OptionsScreen._text(note_text, 16, DIM)
	_put(note, 70, y0)
	var scroll:= ScrollContainer.new()
	scroll.name = "ItemList"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_put(scroll, 60, y0 + 34, view.x - 120, view.y - y0 - 34 - 24)
	var list:= VBoxContainer.new()
	list.custom_minimum_size.x = view.x - 140
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	return list


# 同じ品を素早く2回押したか（指で触るときは double_click が来ないことがあるので、自分で数える）
var item_tap_key:= ""
var item_tap_ms:= -10000


# 品1つの枠：絵・名前・説明・（印）・売値と「売る」・（付ける）
func _item_block(row: Dictionary) -> Control:
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.5)
	var picked: bool = row.get("picked", false)
	style.border_color = GOLD if picked else Color(1, 1, 1, 0.14)
	style.set_border_width_all(2 if picked else 1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var line:= HBoxContainer.new()
	line.add_theme_constant_override("separation", 14)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(line)
	var chip: Control = row["chip"]
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(chip)
	var name_box:= VBoxContainer.new()
	name_box.custom_minimum_size.x = 250
	name_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	name_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_label:= OptionsScreen._text(String(row["name"]), 19, row.get("color", INK))
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_box.add_child(name_label)
	if row.get("extra") is Control:
		(row["extra"] as Control).mouse_filter = Control.MOUSE_FILTER_PASS
		name_box.add_child(row["extra"])
	line.add_child(name_box)
	var about:= OptionsScreen._text(String(row.get("about", "")), 17, INK)
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if String(row.get("need", "")) == "":
		line.add_child(about)
	else:
		# 仕込みは、付けられるカードの条件も初めから出す
		var words:= VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		words.add_theme_constant_override("separation", 2)
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_child(about)
		var need:= OptionsScreen._text(String(row["need"]), 14, DIM)
		need.name = "FitNeed"
		need.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(need)
		line.add_child(words)
	if row.get("fresh", false):
		var dot:= OptionsScreen._text("●", 14, RED)
		dot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		line.add_child(dot)
	if row.get("act") is Callable:
		var act:= OptionsScreen._link(String(row.get("action", "")), 20, GOLD, null)
		OptionsScreen._box(act)
		UI.use_title_font(act)
		act.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act.pressed.connect(row["act"])
		line.add_child(act)
	if row.get("sell") is Callable:
		var sell:= OptionsScreen._link(L.t("camp.gear.sell", { "n": int(row.get("price", 0)) }), 18, INK, null)
		OptionsScreen._box(sell)
		sell.icon = Icons.texture("gold")
		sell.add_theme_constant_override("icon_max_width", 20)
		sell.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sell.tooltip_text = L.t("camp.cargo.camp_price")
		sell.pressed.connect(row["sell"])
		line.add_child(sell)
	var key:= String(row.get("key", ""))
	panel.gui_input.connect(func(event: InputEvent):
		if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
			return
		var now:= Time.get_ticks_msec()
		var twice: bool = event.double_click or (key == item_tap_key and now - item_tap_ms <= 450)
		item_tap_key = "" if twice else key
		item_tap_ms = -10000 if twice else now
		if twice and row.get("double") is Callable:
			(row["double"] as Callable).call()
		elif row.get("tap") is Callable:
			(row["tap"] as Callable).call())
	return panel


func _fit_bar(id: String, count: int, fresh: bool, cell: Vector2) -> Control:
	var bar:= Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	bar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bar.tooltip_text = Fittings.fit_text(id)
	var picked:= id == picked_fit
	var grade_color:= Grades.color(Fittings.grade_of(id))
	bar.draw.connect(func():
		bar.draw_rect(Rect2(Vector2.ZERO, cell), Color(0, 0, 0, 0.55))
		bar.draw_rect(Rect2(Vector2.ZERO, cell), GOLD if picked else Color(1, 1, 1, 0.12), false, 2.0 if picked else 1.0)
		bar.draw_rect(Rect2(4, 3, 28, 28), Color(0.1, 0.09, 0.08))
		bar.draw_rect(Rect2(4, 3, 28, 28), grade_color, false, 2.0)
		if fresh:
			bar.draw_circle(Vector2(cell.x - 10, 8), 4, RED))
	var icon:= TextureRect.new()
	icon.texture = Icons.texture(id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(6, 5)
	icon.size = Vector2(24, 24)
	bar.add_child(icon)
	if count > 1:
		var n:= OptionsScreen._text(str(count), 12, INK)
		bar.add_child(n)
		n.position = Vector2(30, 16)
	var name_label:= OptionsScreen._text(Fittings.fitting_name(id), 16, grade_color.lightened(0.2) if Fittings.grade_of(id) != "common" else INK)
	bar.add_child(name_label)
	name_label.position = Vector2(44, 5)
	# 付けられるカードの種類（攻撃・ブロックなど）を印で
	var marks:= Fittings.fit_row(id, 20)
	marks.mouse_filter = Control.MOUSE_FILTER_PASS
	bar.add_child(marks)
	marks.position = Vector2(184, 6)
	var effect:= OptionsScreen._text(Fittings.fitting_text(id), 14, INK)
	effect.clip_text = true
	effect.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	bar.add_child(effect)
	effect.position = Vector2(252, 7)
	effect.size = Vector2(cell.x - 266, 20)
	bar.gui_input.connect(func(event: InputEvent):
		if not (event is InputEventMouseButton and event.pressed):
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			# ダブルクリックで、そのまま付ける画面へ
			if event.double_click:
				picked_fit = id
				show_mode("attach")
				return
			picked_fit = "" if picked_fit == id else id
			Sfx.play("tab")
			rebuild()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_fit_sell_menu(id, bar))
	return bar


# 右クリック：この1つを売る・格ごとにまとめて売る
func _fit_sell_menu(id: String, anchor: Control) -> void:
	var menu:= _menu_at(anchor.get_global_rect().position + Vector2(0, anchor.size.y + 4))
	var box: VBoxContainer = menu.get_meta("box")
	var one:= OptionsScreen._link(L.t("camp.gear.sell", { "n": Fittings.sell_price(id) }), 16, INK, null)
	OptionsScreen._box(one)
	one.pressed.connect(func():
		var at:= Run.fittings.find(id)
		if at >= 0:
			camp.sell_fitting(at)
		menu.queue_free()
		camp._refresh())
	box.add_child(one)
	for grade in [Fittings.COMMON, Fittings.GOOD, Fittings.FINE]:
		if not Run.fittings.any(func(f): return Fittings.grade_of(f) == grade):
			continue
		var all:= OptionsScreen._link(L.t("camp.fit.sell_grade", { "grade": L.t(Fittings.GRADE_NAMES[grade]) }), 16, INK, null)
		OptionsScreen._box(all)
		all.pressed.connect(func():
			menu.queue_free()
			camp.ask_sell_fittings(grade))
		box.add_child(all)


# ---------------------------------------------------------------- 付ける画面

const ATTACH_RATIO:= 1.0


func _build_attach(view: Vector2) -> void:
	if picked_fit == "" or not Run.fittings.has(picked_fit):
		mode = "fit"
		_build_fit_list(view)
		return
	var id:= picked_fit
	var head_icon:= TextureRect.new()
	head_icon.texture = Icons.texture(id)
	head_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	head_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_put(head_icon, 40, top + 112, 40, 40)
	var title:= OptionsScreen._text(Fittings.fitting_name(id), 24, Grades.color(Fittings.grade_of(id)).lightened(0.2))
	_put(title, 90, top + 108)
	var title_marks:= Fittings.fit_row(id, 22)
	_put(title_marks, 100 + title.get_minimum_size().x, top + 114)
	_put(OptionsScreen._text(Fittings.fitting_text(id), 16, INK), 90, top + 140)
	var again:= OptionsScreen._link(L.t("camp.fit.repick"), 18, INK, null)
	OptionsScreen._box(again)
	again.name = "FitRepick"
	again.pressed.connect(func(): show_mode("fit"))
	_put(again, view.x - 160, top + 114)
	var party: Array = Battle_party()
	var area_top:= top + 172
	# カードは、字が読める大きさで出す。入りきらない分は下へスクロール（1/2「スクロールしていいから、1枚1枚をでかく」）
	var scroll:= ScrollContainer.new()
	scroll.name = "AttachScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_put(scroll, 40, area_top, view.x - 60, view.y - area_top - 8)
	var rows:= VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 14)
	rows.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(rows)
	var index:= Run.fittings.find(id)
	for merc: Merc in party:
		var row:= HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		rows.add_child(row)
		var who:= VBoxContainer.new()
		who.custom_minimum_size.x = 130
		who.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(who)
		var art:= TextureRect.new()
		art.texture = load(merc._image_file())
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.custom_minimum_size = Vector2(130, 150)
		who.add_child(art)
		var name_label:= OptionsScreen._text(merc.shown_mark_name(), 18, INK)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		who.add_child(name_label)
		var line:= HFlowContainer.new()
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_theme_constant_override("h_separation", 12)
		line.add_theme_constant_override("v_separation", 10)
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(line)
		for path in merc.cards.keys():
			line.add_child(_attach_card(merc, String(path), id, index, ATTACH_RATIO))


func _attach_card(merc: Merc, path: String, id: String, index: int, ratio: float) -> Control:
	var base:= load(path) as CardData
	var on: Array = camp.fittings_on(merc, path)
	# 付け口が埋まっているカードは、前の仕込みを捨てて付け替える（1/2）
	var full: bool = on.size() >= camp.card_fit_slots(merc, path)
	var swaps: Array = camp.swap_choices(merc, path, id) if full else []
	var reason: String = Fittings.blocked_reason(id, base, camp.fits_left(merc, path, swaps[0] if not swaps.is_empty() else 0))
	if reason == "":
		reason = Fittings.merc_blocked_reason(id, merc)
	if merc.undead:
		reason = "undead"
	var ok: bool = reason == "" and (not full or not swaps.is_empty())
	var now: CardData = merc.card_data(path)
	var tile:= Control.new()
	var w:= CardView.SIZE.x * ratio
	var h:= CardView.SIZE.y * ratio
	tile.custom_minimum_size = Vector2(w, h + 20)
	tile.mouse_filter = Control.MOUSE_FILTER_PASS
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var face:= CardView.make_small(now, merc.card_tier(), ratio)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(face)
	if not ok:
		face.modulate = Color(0.45, 0.45, 0.45, 0.85)
		# 付けられない訳を、カードの上に短く出す（持続×・廃棄× など）。くわしい訳はカーソルを合わせると出る
		if reason != "" and reason != "undead":
			var why:= OptionsScreen._text(camp._short_fit_reason(reason, now), 15, Color(1.0, 0.62, 0.5))
			why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			why.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
			why.add_theme_constant_override("outline_size", 4)
			why.size = Vector2(w, 22)
			why.position = Vector2(0, h * 0.28)
			why.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tile.add_child(why)
			tile.tooltip_text = reason
			tile.mouse_filter = Control.MOUSE_FILTER_PASS
	# 付け口：カードの下の ○（付いている物は印）
	var slots:= Control.new()
	slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slots.position = Vector2(0, h + 2)
	slots.size = Vector2(w, 16)
	tile.add_child(slots)
	var count: int = camp.card_fit_slots(merc, path)
	slots.draw.connect(func():
		for k in count:
			var c:= Vector2(w / 2 + (k - (count - 1) / 2.0) * 18, 8)
			slots.draw_arc(c, 6, 0, TAU, 20, INK if k >= on.size() else GOLD, 1.5, true)
			if k < on.size():
				slots.draw_circle(c, 4, GOLD))
	if ok:
		var hint:= Control.new()
		hint.visible = false
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var here:= OptionsScreen._text(L.t("camp.fit.swap" if full else "camp.fit.here"), 18, GOLD)
		hint.add_child(here)
		var note:= OptionsScreen._text(L.t("camp.fit.swap_note" if full else "camp.fit.no_undo"), 14, INK)
		hint.add_child(note)
		note.position = Vector2(0, 24)
		hint.z_index = 5
		tile.add_child(hint)
		# カードの絵の上に重ねる（横に出すと、隣のカードにかぶる）
		hint.size = Vector2(w, 54)
		hint.position = Vector2(0, h * 0.2)
		hint.draw.connect(func(): hint.draw_rect(Rect2(Vector2.ZERO, hint.size), Color(0, 0, 0, 0.82)))
		for label: Label in [here, note]:
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.size.x = w
		tile.mouse_entered.connect(func():
			face.modulate = Color(1.15, 1.05, 0.8)
			hint.visible = true)
		tile.mouse_exited.connect(func():
			face.modulate = Color.WHITE
			hint.visible = false)
		# 押して離したら選ぶ。指で動かしたとき（スクロール）は選ばない
		var hold:= { "at": Vector2.INF }
		tile.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
				if event.pressed:
					hold["at"] = event.global_position
				elif event.global_position.distance_to(hold["at"]) < 12.0:
					hold["at"] = Vector2.INF
					_confirm_fit(merc, path, id))
	return tile


func _quiet_card(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		(node as Control).tooltip_text = ""
	if node.has_meta("detail"):
		node.remove_meta("detail")
	for child in node.get_children():
		_quiet_card(child)


# 付ける前の確認：今 → 仕込むと の2枚を大きく並べ、変わる所を出す。「付ける」で装着
func _confirm_fit(merc: Merc, path: String, id: String, which: int = -1) -> void:
	var swaps: Array = camp.swap_choices(merc, path, id) if camp.fittings_on(merc, path).size() >= camp.card_fit_slots(merc, path) else []
	if which < 0 and not swaps.is_empty():
		which = swaps[0]
	var old_layer:= get_node_or_null("FitConfirm")
	if old_layer != null:
		old_layer.name = "FitConfirmOld"
		old_layer.queue_free()
	var layer:= Control.new()
	layer.name = "FitConfirm"
	layer.z_index = 40
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer)
	var shade:= ColorRect.new()
	shade.color = Color(0, 0, 0, 0.72)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(shade)
	shade.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			layer.queue_free())
	var view: Vector2 = size
	var now: CardData = merc.card_data(path)
	var after: CardData = camp.fit_result(merc, path, id, which)
	var zoom:= 1.35
	var card_size: Vector2 = CardView.SIZE * zoom
	var gap:= 90.0
	var left:= (view.x - card_size.x * 2 - gap) / 2
	var y0:= 120.0
	var head:= OptionsScreen._text(L.t("camp.fit.confirm_head", { "card": now.shown_name(), "fit": Fittings.fitting_name(id) }), 26, GOLD)
	UI.use_title_font(head)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.position = Vector2(0, 54)
	head.size = Vector2(view.x, 36)
	layer.add_child(head)
	for k in 2:
		var card: CardData = now if k == 0 else after
		var face: Array = camp._fit_face(merc, card)
		var big:= CardView.make(card, merc.card_tier(), "", face[0], face[1])
		big.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# 付ける前の確認では、カードを押しても詳しい画面を出さない（中の部品も押せないようにする）
		_quiet_card(big)
		big.size = CardView.SIZE
		big.scale = Vector2(zoom, zoom)
		var x:= left + k * (card_size.x + gap)
		big.position = Vector2(x, y0 + 28)
		layer.add_child(big)
		var tag:= OptionsScreen._text(L.t("camp.fit.before" if k == 0 else "camp.fit.after"), 20, INK if k == 0 else Color(0.5, 0.85, 0.55))
		UI.use_title_font(tag)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.position = Vector2(x, y0 - 16)
		tag.size = Vector2(card_size.x, 26)
		layer.add_child(tag)
	var arrow:= OptionsScreen._text("▶", 40, GOLD)
	arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow.position = Vector2(left + card_size.x, y0 + 28 + card_size.y / 2 - 28)
	arrow.size = Vector2(gap, 56)
	layer.add_child(arrow)
	var lines: Array = []
	lines.append(Fittings.fitting_text(id))
	var changes: Array = Fittings.diff_lines(now, after, merc.tier)
	if after.cost_cut > now.cost_cut:
		changes.erase(L.tn("fitting.total.cost_cut", after.cost_cut - now.cost_cut))
		changes.append(L.t("camp.fit.cost", { "before": maxi(now.cost - now.cost_cut, 0), "after": maxi(after.cost - after.cost_cut, 0) }))
	if id != "keepsake_cord" and Fittings.wasted(now, after):
		lines.append("[color=#ff9a6a]" + L.t("camp.fit.wasted") + "[/color]")
	elif not changes.is_empty():
		lines.append("[color=#7fd08a]" + L.t("camp.fit.changes", { "list": L.t("camp.sep").join(changes) }) + "[/color]")
	if id == "keepsake_cord":
		lines.append("[color=#7fd08a]" + L.t("camp.fit.keepsake_copy", { "card": now.shown_name() }) + "[/color]")
	var olds: Array = camp.fittings_on(merc, path)
	if not olds.is_empty() and olds.size() >= camp.card_fit_slots(merc, path):
		lines.append("[color=#ff9a6a]" + L.t("camp.fit.overwrite", { "name": Fittings.fitting_name(olds[clampi(which, 0, olds.size() - 1)]) }) + "[/color]")
	lines.append("[color=#e07060]" + L.t("camp.fit.no_undo") + "[/color]")
	var text:= RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = true
	text.scroll_active = false
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_theme_font_size_override("normal_font_size", 17)
	text.add_theme_color_override("default_color", INK)
	text.text = "[center]" + "\n".join(lines) + "[/center]"
	text.position = Vector2(view.x / 2 - 360, y0 + 40 + card_size.y)
	text.size = Vector2(720, 80)
	layer.add_child(text)
	# 付け口が2つとも埋まっているカードは、どちらを捨てるかを選べる
	if swaps.size() >= 2:
		var picks:= HBoxContainer.new()
		picks.name = "FitSwapPick"
		picks.add_theme_constant_override("separation", 24)
		layer.add_child(picks)
		for k: int in swaps:
			var pick:= OptionsScreen._link(L.t("camp.fit.replace", { "name": Fittings.fitting_name(camp.fittings_on(merc, path)[k]) }), 18, GOLD if k == which else INK, null)
			OptionsScreen._box(pick)
			OptionsScreen._mark(pick, k == which)
			pick.pressed.connect(func(): _confirm_fit(merc, path, id, k))
			picks.add_child(pick)
		picks.reset_size()
		picks.position = Vector2(view.x / 2 - picks.size.x / 2, view.y - 146)
	var buttons:= HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 60)
	layer.add_child(buttons)
	var yes:= OptionsScreen._link(L.t("camp.fit.attach"), 28, GOLD, null)
	OptionsScreen._box(yes)
	yes.name = "FitYes"
	UI.use_title_font(yes)
	buttons.add_child(yes)
	var no:= OptionsScreen._link(L.t("camp.fit.cancel"), 24, INK, null)
	OptionsScreen._box(no)
	no.name = "FitNo"
	UI.use_title_font(no)
	buttons.add_child(no)
	buttons.reset_size()
	buttons.position = Vector2(view.x / 2 - buttons.size.x / 2, view.y - 92)
	no.pressed.connect(func(): layer.queue_free())
	yes.pressed.connect(func():
		layer.queue_free()
		var at:= Run.fittings.find(id)
		if at >= 0 and camp.fit(merc, path, at, which):
			picked_fit = id if Run.fittings.has(id) else ""
			mode = "fit"
			camp._refresh())


# 町・休息地だけの入口（タブの段の右、道具袋の左）：店・酒場／鍛冶屋／休息地の札
func _build_site_links(view: Vector2) -> void:
	var links:= HBoxContainer.new()
	links.name = "SiteLinks"
	links.add_theme_constant_override("separation", 26)
	if camp.shop_here() or Smithy.rest_open():
		var shop:= OptionsScreen._link(L.t("camp.site.shop") if camp.merchant_here() else (L.t("camp.smithy_button") if not camp.shop_here() else L.t("camp.site.shop")), 22, GOLD, null)
		OptionsScreen._box(shop)
		shop.name = "SiteShop"
		UI.use_title_font(shop)
		shop.icon = load("res://images/ui/smithy.png") if not camp.shop_here() else load(camp.MERCHANT_ICON)
		shop.add_theme_constant_override("icon_max_width", 26)
		shop.pressed.connect(func(): camp.open_store("buy" if camp.shop_here() else "smith"))
		links.add_child(shop)
	if _site() == WorldMap.REST and not _rest_site():
		var left: int = RestSite.left(WorldMap.current())
		var rest:= OptionsScreen._link(L.t("camp.site.rest", { "n": left }) if camp.can_use_rest() else L.t("camp.site.rest_done"), 22, GOLD if camp.can_use_rest() else INK, null)
		OptionsScreen._box(rest)
		rest.name = "SiteRest"
		UI.use_title_font(rest)
		rest.icon = Icons.texture("map_rest")
		rest.add_theme_constant_override("icon_max_width", 26)
		rest.pressed.connect(func(): camp.open_rest_board())
		links.add_child(rest)
	if links.get_child_count() == 0:
		links.queue_free()
		return
	_put(links, 760, top + 10)


func _promote_button(merc: Merc, drill:= false) -> Button:
	var go:= Button.new()
	go.text = L.t("camp.band.drill_mark" if drill else "camp.band.promote_mark")
	go.focus_mode = Control.FOCUS_NONE
	go.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	go.set_meta(UI.SMALL_OK, "野営の傭兵の下の「昇進」（メダルの下に収める）")
	go.custom_minimum_size = Vector2(120, 30)
	go.size = Vector2(120, 30)
	go.add_theme_font_size_override("font_size", 18)
	UI.use_title_font(go)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		go.add_theme_color_override(state, Color(0.2, 0.12, 0.02))
	for state in ["normal", "hover", "pressed", "focus"]:
		var box:= StyleBoxFlat.new()
		box.bg_color = GOLD.lightened(0.15) if state == "hover" else GOLD
		box.border_color = Color(1, 0.95, 0.7)
		box.set_border_width_all(2)
		box.set_corner_radius_all(6)
		box.content_margin_left = 10
		box.content_margin_right = 10
		box.content_margin_top = 1
		box.content_margin_bottom = 1
		box.shadow_color = Color(1, 0.75, 0.2, 0.6)
		box.shadow_size = 8
		go.add_theme_stylebox_override(state, box)
	go.pressed.connect(func(): camp.open_drill(merc) if drill else camp.promote(merc))
	var pulse:= go.create_tween().set_loops()
	pulse.tween_property(go, "modulate", Color(1.15, 1.1, 0.9), 0.55).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(go, "modulate", Color.WHITE, 0.55).set_trans(Tween.TRANS_SINE)
	return go



# カードの絵の中の部品がクリックを奪わないように、まとめて素通しにする
static func _ignore_mouse(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)



# 生まれと素質のアイコン（カーソルで名前と説明）
func _band_marks(merc: Merc) -> Array:
	var marks: Array = []
	if merc.background != "":
		var about: String = Backgrounds.describe(merc.background, merc.tier)
		marks.append(Icons.chip("bg_" + merc.background, L.t("icons.background_head") + Backgrounds.background_name(merc.background), about.get_slice(": ", 1), 24, Icons.SQUARE, Color(0.75, 0.8, 0.9)))
	for t in merc.traits:
		marks.append(Traits.chips([t], 24)[0])
	for chip in marks:
		(chip as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return marks



# 帯の名前の横の小さなボタン
func _band_small_button(text: String, tip: String) -> Button:
	var button:= Button.new()
	button.text = text
	button.tooltip_text = tip
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.set_meta(UI.SMALL_OK, "帯の名前の横の小さなボタン")
	button.add_theme_font_size_override("font_size", 14)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for state in ["normal", "hover", "pressed", "focus"]:
		var box:= StyleBoxFlat.new()
		box.bg_color = Color(0.22, 0.16, 0.1) if state != "hover" else Color(0.32, 0.24, 0.14)
		box.border_color = Color(GOLD, 0.6)
		box.set_border_width_all(1)
		box.set_corner_radius_all(4)
		box.content_margin_left = 8
		box.content_margin_right = 8
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		button.add_theme_stylebox_override(state, box)
	return button



# ---------------------------------------------------------------- 装甲を直す
# 出発の上に「装甲を直す 金N」。減った装甲がある時だけ出す（出発のときの自動の直しとは別に、いつでも押せる）
func _build_repair(view: Vector2, beside: bool = false) -> void:
	var party: Array = Battle_party()
	if not party.any(func(merc: Merc) -> bool: return merc.lost_armor() > 0):
		return
	var full:= Repair.full_here()
	var whole:= Repair.needed(party, full)
	var steps:= Repair.affordable(party, full)
	var price:= Repair.total(steps)
	var reason:= Repair.block_reason()
	var text:= L.t("camp.repair.oath") if reason != "" else L.t("camp.repair.done") if whole <= 0 else (L.t("camp.repair.poor") if steps.is_empty() else (L.t("camp.repair.partial", { "price": price }) if price < whole else L.t("camp.repair.all", { "price": price })))
	var button:= Button.new()
	button.name = "BandRepair"
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.set_meta(UI.SMALL_OK, "装甲を直すボタン")
	button.add_theme_font_size_override("font_size", 17)
	button.disabled = reason != "" or steps.is_empty()
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box:= StyleBoxFlat.new()
		box.bg_color = Color(0.12, 0.16, 0.24, 0.92) if state != "hover" else Color(0.18, 0.24, 0.36, 0.95)
		box.border_color = Color(0.55, 0.7, 1.0) if state != "disabled" else Color(0.4, 0.42, 0.48)
		box.set_border_width_all(2)
		box.set_corner_radius_all(6)
		button.add_theme_stylebox_override(state, box)
	button.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	button.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	button.add_theme_color_override("font_disabled_color", Color(0.6, 0.62, 0.66))
	button.text = text
	button.tooltip_text = L.t("camp.band.repair_tip") + ("" if full else "\n" + L.t("repair.tip.camp_cap", { "n": Repair.CAMP_PERCENT }))
	button.pressed.connect(func(): camp.repair_all())
	# 休息地では、上に「手入れ」の札があるので、出発の左に置く
	if beside:
		_put(button, view.x - 560, view.y - 88, 226, 56)
	else:
		_put(button, view.x - 320, view.y - 142, 280, 40)


# ---------------------------------------------------------------- 荷物（売るだけの素材など）
static func cargo_count() -> int:
	return Run.cargo.size() + Run.goods.size() + (1 if Run.bullion > 0 else 0)


func _build_cargo(view: Vector2) -> void:
	var list:= _item_board(view, L.t("camp.cargo.note_sell"))
	var blocks: Array = []
	for stack in Trade.stacks():
		var cargo: Dictionary = stack[0]
		var good: String = cargo["id"]
		blocks.append({ "key": "cargo_%s_%d" % [good, int(cargo.get("act", 0))], "chip": Trade.chip(good, 40, cargo), "name": L.t("sell458.stack", { "name": Trade.good_name(good), "n": stack[1] }),
			"color": Trade.COLOR, "about": Trade.text(good) + "　" + Trade.origin_line(cargo), "price": Trade.sell_price(cargo),
			"sell": func():
				var at:= Run.cargo.find(cargo)
				if at >= 0:
					Trade.sell(at)
				camp._refresh() })
	for stack in Goods.stacks(Run.goods):
		var id: String = stack[0]
		blocks.append({ "key": "goods_" + id, "chip": Goods.chip(id, 40), "name": "%s ×%d" % [Goods.good_name(id), int(stack[1])], "color": Grades.color(Goods.grade_of(id)),
			"about": Goods.text(id), "price": Market.sell_price(Market.GOODS, id),
			"sell": func():
				var at:= Run.goods.find(id)
				if at >= 0:
					Goods.sell(at)
				camp._refresh() })
	if Run.bullion > 0:
		blocks.append({ "key": "bullion", "chip": Icons.chip("bullion", L.t("smithy2.bullion", { "n": Run.bullion }), "", 40), "name": L.t("smithy2.bullion", { "n": Run.bullion }),
			"color": GOLD, "about": L.t("camp.cargo.bullion_text"), "price": Smithy.bullion_price(),
			"sell": func():
				Smithy.sell_bullion(1)
				Sfx.play("sell")
				camp._refresh() })
	if blocks.is_empty():
		list.add_child(OptionsScreen._text(L.t("camp.cargo.empty"), 18, DIM))
		return
	for row in blocks:
		list.add_child(_item_block(row))



# ---------------------------------------------------------------- 特殊な出自の道具
# 右上（道具袋の下）に、出自に合わせたボタンを並べる：死霊術の魂・竜の卵/子竜・呪いの刃
static var blade_open:= false


# 出自だけの仕組み（魂・竜の卵・子竜・呪いの刃）を、右上の大きな札で見せる：絵・今の数・次までの棒・何で増えるか・押すと何ができるか
const ORIGIN_CARD:= Vector2(480, 82)

func _build_origin_tools(view: Vector2) -> void:
	var cards: Array = []
	if DeadBand.active():
		var top: bool = Run.souls >= DeadBand.SOUL_TOP
		var into: float = 1.0 if top else float(Run.souls % DeadBand.SOUL_STEP) / DeadBand.SOUL_STEP
		cards.append(_origin_card("BandSouls", Icons.texture("kin_necromancer"), Color(0.6, 0.85, 0.75), L.t("dead470.camp.button", { "n": Run.souls }),
			"" if top else L.t("camp.origin.next", { "n": DeadBand.SOUL_STEP - Run.souls % DeadBand.SOUL_STEP }), into, L.t("camp.origin.soul_hint"), L.t("camp.origin.soul_use"),
			L.t("r489.camp.button_tip_bone" if DeadBand.bone_army() else "dead470.camp.button_tip"), func(): load("res://scripts/soul_menu.gd").open(camp)))
	if DragonEgg.carrying():
		cards.append(_origin_card("BandEgg", load(DragonEgg.egg_image()), DragonEgg.EGG_COLOR, L.t("egg.button.egg"),
			L.t("camp.origin.warmth", { "n": DragonEgg.warmth(), "max": DragonEgg.FULL_WARMTH }), float(DragonEgg.warmth()) / DragonEgg.FULL_WARMTH,
			L.t("camp.origin.egg_hint", { "win": DragonEgg.win_warmth(), "camp": DragonEgg.camp_warmth() }), L.t("camp.origin.look"), L.t("egg.button.tip"), func(): camp._open_egg()))
	elif DragonEgg.dragon() != null:
		var left:= DragonEgg.food_to_next()
		var now:= DragonEgg.stage()
		var from: int = DragonEgg.STAGE_FOOD[now - 1]
		var ratio: float = 1.0 if left <= 0 else float(DragonEgg.food() - from) / maxf(DragonEgg.food() + left - from, 1)
		cards.append(_origin_card("BandEgg", DragonEgg.dragon().image, DragonEgg.EGG_COLOR, L.t("egg.button.dragon"),
			L.t("camp.origin.next", { "n": left }) if left > 0 else "", ratio, L.t("camp.origin.dragon_hint"), L.t("egg.feed.button"), L.t("camp.origin.dragon_tip"), func(): camp._open_egg()))
	# 砕いた剣は、もう出さない（押しても何も開かない札が残っていた）
	if CursedBlade.active() and Run.blade.get("fate", "") != CursedBlade.FATE_BREAK:
		var holder:= CursedBlade.owner()
		var need:= CursedBlade.blood_to_next()
		var at:= CursedBlade.stage()
		var base: int = CursedBlade.need_at(at - 1)
		cards.append(_origin_card("BandBlade", Equipment.icon(holder.weapon) if holder != null else Icons.texture("slot_weapon"), CursedBlade.AURA_COLOR.lightened(0.45),
			L.t("camp.origin.blade", { "stage": at }), L.t("camp.origin.blood_next", { "n": CursedBlade.blood(), "m": CursedBlade.blood() + need }) if need > 0 else L.t("camp.origin.blood", { "n": CursedBlade.blood() }),
			1.0 if need <= 0 else float(CursedBlade.blood() - base) / maxf(CursedBlade.blood() + need - base, 1), L.t("camp.origin.blade_hint"), L.t("camp.origin.look"), L.t("camp.blade.tip"), func():
				blade_open = not blade_open
				rebuild()))
		if blade_open and holder != null:
			var lines: PackedStringArray = CursedBlade.detail_lines(holder.weapon) if CursedBlade.is_blade(holder.weapon) else PackedStringArray()
			var box:= VBoxContainer.new()
			box.add_theme_constant_override("separation", 2)
			var head:= OptionsScreen._text(L.t("camp.blade.holder", { "name": MercTypes.shown_name(holder.display_name), "blade": CursedBlade.blade_name(holder.weapon) if CursedBlade.is_blade(holder.weapon) else "" }), 18, GOLD)
			box.add_child(head)
			for line in lines:
				var one:= OptionsScreen._text(line, 17, INK)
				one.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				one.custom_minimum_size.x = 560
				box.add_child(one)
			var board_w:= 600.0
			var board:= GameFrame.board(Rect2(view.x - 20 - board_w, 198, board_w, 40))
			add_child(board)
			_put(box, view.x - 20 - board_w + 18, 210)
			box.reset_size()
			board.size.y = box.get_combined_minimum_size().y + 28
	for n in cards.size():
		_put(cards[n], view.x - 20 - ORIGIN_CARD.x, 104 + n * (ORIGIN_CARD.y + 6), ORIGIN_CARD.x, ORIGIN_CARD.y)


func _origin_card(node_name: String, picture: Texture2D, color: Color, title: String, value: String, ratio: float, hint: String, action: String, tip: String, on_press: Callable) -> Button:
	var card:= Button.new()
	card.name = node_name
	card.tooltip_text = tip
	card.focus_mode = Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus"]:
		var box:= StyleBoxFlat.new()
		box.bg_color = Color(0.1, 0.075, 0.055, 0.96) if state != "hover" else Color(0.2, 0.15, 0.1, 0.98)
		box.border_color = color
		box.set_border_width_all(3)
		box.set_corner_radius_all(10)
		box.shadow_color = Color(color, 0.28)
		box.shadow_size = 8
		card.add_theme_stylebox_override(state, box)
	card.pressed.connect(on_press)
	var art:= TextureRect.new()
	art.texture = picture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = Vector2(8, 8)
	art.size = Vector2(58, 66)
	card.add_child(art)
	var button_w:= 108.0
	var x:= 74.0
	var room:= ORIGIN_CARD.x - x - button_w - 20.0
	var number:= _card_text(card, value, 17, INK, room * 0.55)
	number.position = Vector2(x + room - number.size.x, 8)
	var name_label:= _card_text(card, title, 21, color.lightened(0.35), room - number.size.x - 8.0, true)
	name_label.position = Vector2(x, 4)
	var bar:= Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.position = Vector2(x, 36)
	bar.size = Vector2(room, 12)
	bar.draw.connect(func():
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size), Color(0, 0, 0, 0.6))
		bar.draw_rect(Rect2(0, 0, bar.size.x * clampf(ratio, 0, 1), bar.size.y), color)
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size), Color(color, 0.7), false, 1.0))
	card.add_child(bar)
	var about:= _card_text(card, hint, 16, Color(0.88, 0.84, 0.74), room)
	about.position = Vector2(x, 51)
	# 右：押すと何ができるか（札のどこを押しても同じ）
	var plate:= Panel.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill:= StyleBoxFlat.new()
	fill.bg_color = color.lightened(0.15)
	fill.set_corner_radius_all(6)
	plate.add_theme_stylebox_override("panel", fill)
	plate.position = Vector2(ORIGIN_CARD.x - button_w - 12, 20)
	plate.size = Vector2(button_w, 42)
	card.add_child(plate)
	var go:= _card_text(plate, action, 18, Color(0.15, 0.09, 0.03), button_w - 10.0)
	go.position = ((plate.size - go.size) / 2.0).floor()
	go.add_theme_constant_override("outline_size", 0)
	go.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	return card


# 1行の字を、幅に収まる大きさにして置く（切らない）
func _card_text(parent: Control, text: String, size: int, color: Color, room: float, title: bool = false) -> Label:
	var label:= OptionsScreen._text(text, size, color)
	if title:
		UI.use_title_font(label)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	var font:= label.get_theme_font("font")
	while size > 11 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	label.add_theme_font_size_override("font_size", size)
	label.size = label.get_combined_minimum_size()
	return label
