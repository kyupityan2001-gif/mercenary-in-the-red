class_name UI2
extends RefCounted
# 酒場まわりの新しい画面（管理者モードだけ）で使う、見た目の部品。
# 画面は 1280×720 の座標で、見本（ui_redesign/mockups）に合わせて置く。

const TAVERN_SCENE:= "res://tavern2.tscn"
const BET_SCENE:= "res://bet2.tscn"
const FRIEND_SCENE:= "res://friend2.tscn"
const ORIGIN_SCENE:= "res://origin2.tscn"
const EVENT_SCENE:= "res://event2.tscn"
const ART:= "res://images/ui2/"

# 色（見本から拾ったもの）
const GOLD:= Color("#d9a441")
const GOLD_TEXT:= Color("#e8b84a")
const GOLD_DIM:= Color("#8a6a2e")
const CREAM:= Color("#f0e6d2")
const CREAM_DIM:= Color("#b9ab92")
const INK:= Color("#3a2a1e")
const INK_DIM:= Color("#7a6550")
const DARK:= Color("#1c1410")
const DARK2:= Color("#2a1f18")
const WOOD:= Color("#5a3a22")
const WOOD_DARK:= Color("#3a2416")
const RED:= Color("#a8322a")
const RED_LIGHT:= Color("#c8463a")
const PARCHMENT:= Color("#efe3c8")
const PARCHMENT_DARK:= Color("#d8c8a4")
const STRENGTH_COLORS:= { "weak": Color("#3a6aa8"), "slightly_weak": Color("#3a8a8a"), "even": Color("#b8902a"), "slightly_strong": Color("#c0642a"), "strong": Color("#b83a2e") }
const BOON_COLORS:= { "small": Color("#4a7a9a"), "medium": Color("#3a7a4a"), "change": Color("#6a4a9a") }


# ---------------------------------------------------------------- 文字

static func label(text: String, size: int = 16, color: Color = CREAM, align: int = HORIZONTAL_ALIGNMENT_LEFT, title: bool = false) -> Label:
	var node:= Label.new()
	node.text = text
	node.horizontal_alignment = align
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# 札や帯の字を 12 のような小さい字にしない（いちばん小さくても 14）
	node.add_theme_font_size_override("font_size", maxi(size, 14))
	node.add_theme_color_override("font_color", color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if title:
		UI.use_title_font(node)
	# 明るい紙の上の濃い字には、影を付けない（にじんで太って見えるため）
	if color.get_luminance() < 0.45:
		node.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	# 見本どおりの大きさで出す（いちばん小さい字でも 12）
	node.set_meta(UI.SMALL_OK, "酒場まわりの新しい画面（見本の大きさに合わせる）")
	return node


static func wrap_label(text: String, size: int, color: Color, width: float) -> Label:
	var node:= label(text, size, color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.custom_minimum_size.x = width
	node.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	return node


# 「／」や \n で改行する
static func lines(text: String) -> String:
	return text.replace("／", "\n").replace("\\n", "\n")


# ---------------------------------------------------------------- 置き方

static func place(control: Control, x: float, y: float, w: float = -1.0, h: float = -1.0) -> Control:
	control.position = Vector2(x, y)
	if w >= 0.0 and h >= 0.0:
		control.size = Vector2(w, h)
		control.custom_minimum_size = Vector2(w, h)
	return control


static func add(parent: Node, control: Control, x: float, y: float, w: float = -1.0, h: float = -1.0) -> Control:
	parent.add_child(control)
	return place(control, x, y, w, h)


static func picture(path: String, mode: int = TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var node:= TextureRect.new()
	if ResourceLoader.exists(path):
		node.texture = load(path)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = mode
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func full_picture(parent: Node, path: String) -> TextureRect:
	var node:= picture(path, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	parent.add_child(node)
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return node


# ---------------------------------------------------------------- 箱

static func box_style(bg: Color, border: Color = Color.TRANSPARENT, width: int = 0, radius: int = 4, margin: int = 8) -> StyleBoxFlat:
	var style:= StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	style.anti_aliasing = true
	return style


static func panel(bg: Color, border: Color = Color.TRANSPARENT, width: int = 0, radius: int = 4) -> Panel:
	var node:= Panel.new()
	node.add_theme_stylebox_override("panel", box_style(bg, border, width, radius))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


# 木の枠（金の鋲つき）。賭け試合の画面の大きな板や列に使う。
static func wood_frame(parent: Node, x: float, y: float, w: float, h: float, inner: Color = DARK2) -> Panel:
	var frame:= panel(WOOD, WOOD_DARK, 2, 6)
	add(parent, frame, x, y, w, h)
	var face:= panel(inner, GOLD_DIM, 1, 3)
	add(frame, face, 8, 8, w - 16, h - 16)
	frame.draw.connect(func():
		for at in [Vector2(5, 5), Vector2(w - 5, 5), Vector2(5, h - 5), Vector2(w - 5, h - 5)]:
			frame.draw_circle(at, 3.2, GOLD)
			frame.draw_circle(at + Vector2(-0.8, -0.8), 1.2, GOLD.lightened(0.5)))
	return face


# 金の二重線の枠（会話枠など）
static func gold_double(parent: Node, x: float, y: float, w: float, h: float, bg: Color = Color(0.1, 0.07, 0.05, 0.92)) -> Panel:
	var outer:= panel(bg, GOLD, 2, 6)
	add(parent, outer, x, y, w, h)
	var inner:= panel(Color.TRANSPARENT, Color(GOLD, 0.55), 1, 3)
	add(outer, inner, 6, 6, w - 12, h - 12)
	return outer


# 札の形の見出し（両端がとがった帯）
static func plaque(parent: Node, text: String, cx: float, y: float, w: float, h: float = 32.0, size: int = 17) -> Control:
	var node:= Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(parent, node, cx - w / 2.0, y, w, h)
	node.draw.connect(func():
		var t:= 14.0
		var points:= PackedVector2Array([Vector2(t, 0), Vector2(w - t, 0), Vector2(w, h / 2.0), Vector2(w - t, h), Vector2(t, h), Vector2(0, h / 2.0)])
		node.draw_colored_polygon(points, DARK)
		var closed:= points.duplicate()
		closed.append(points[0])
		node.draw_polyline(closed, GOLD, 2.0, true))
	var text_node:= label(text, size, CREAM, HORIZONTAL_ALIGNMENT_CENTER, true)
	add(node, text_node, 0, 0, w, h)
	return node


# 横の帯（右が濃く左が薄いグラデーション、上下に細い金線）
static func band(parent: Node, x: float, y: float, w: float, h: float, left_alpha: float = 0.25, right_alpha: float = 0.85) -> Control:
	var node:= Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(parent, node, x, y, w, h)
	node.draw.connect(func():
		var colors:= PackedColorArray([Color(DARK, left_alpha), Color(DARK, right_alpha), Color(DARK, right_alpha), Color(DARK, left_alpha)])
		node.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]), colors)
		node.draw_line(Vector2(0, 0.5), Vector2(w, 0.5), Color(GOLD, 0.7), 1.0)
		node.draw_line(Vector2(0, h - 0.5), Vector2(w, h - 0.5), Color(GOLD, 0.7), 1.0))
	return node


# ---------------------------------------------------------------- ボタン

static func button(text: String, kind: String = "dark", size: int = 17) -> Button:
	var node:= Button.new()
	node.text = text
	node.focus_mode = Control.FOCUS_NONE
	node.add_theme_font_size_override("font_size", size)
	node.set_meta(UI.SMALL_OK, "酒場まわりの新しい画面（見本の大きさに合わせる）")
	var bg:= DARK2
	var border:= Color(GOLD, 0.6)
	var text_color:= CREAM
	match kind:
		"red":
			bg = RED
			border = RED_LIGHT.lightened(0.25)
			text_color = Color.WHITE
		"gold":
			bg = DARK
			border = GOLD
			text_color = GOLD_TEXT
		"parchment":
			bg = PARCHMENT
			border = INK_DIM
			text_color = INK
		"ghost":
			bg = Color(DARK, 0.55)
			border = Color(GOLD, 0.45)
	var normal:= box_style(bg, border, 2 if kind in ["red", "gold"] else 1, 4, 6)
	node.add_theme_stylebox_override("normal", normal)
	var hover:= normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg.lightened(0.12)
	hover.border_color = GOLD
	node.add_theme_stylebox_override("hover", hover)
	var pressed:= normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.15)
	node.add_theme_stylebox_override("pressed", pressed)
	var disabled:= normal.duplicate() as StyleBoxFlat
	disabled.bg_color = bg.darkened(0.35)
	disabled.border_color = Color(border, 0.3)
	node.add_theme_stylebox_override("disabled", disabled)
	node.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		node.add_theme_color_override(state, text_color)
	node.add_theme_color_override("font_disabled_color", Color(text_color, 0.4))
	return node


# 押せる透明な面（張り紙や行を押すため）
static func hit_area(parent: Node, x: float, y: float, w: float, h: float, on_press: Callable) -> Button:
	var node:= Button.new()
	node.flat = true
	node.focus_mode = Control.FOCUS_NONE
	node.set_meta(UI.SMALL_OK, "押せる面")
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		node.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	node.pressed.connect(on_press)
	add(parent, node, x, y, w, h)
	return node


# ---------------------------------------------------------------- 会話枠・受付嬢

static func dialog(parent: Node, x: float, y: float, w: float, h: float, speaker: String, text: String, size: int = 18,
		tag_bg: Color = Color("#b8862e"), tag_ink: Color = Color("#2a1a0e")) -> Label:
	var box:= gold_double(parent, x, y, w, h)
	var tag:= panel(tag_bg, GOLD.lightened(0.2), 1, 2)
	add(parent, tag, x + 22, y - 16, 0, 0)
	var tag_text:= label(speaker, 15, tag_ink, HORIZONTAL_ALIGNMENT_CENTER)
	tag.add_child(tag_text)
	var tag_w:= maxf(96.0, tag_text.get_minimum_size().x + 28.0)
	place(tag, x + 22, y - 16, tag_w, 30)
	place(tag_text, 0, 0, tag_w, 30)
	var body:= label(lines(text), size, CREAM)
	body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	body.clip_text = true
	body.add_theme_constant_override("line_spacing", 6)
	add(box, body, 34, 14, w - 68, h - 28)
	var arrow:= label("▼", 12, GOLD)
	add(box, arrow, w - 30, h - 28, 16, 16)
	# 話し手の名札（あとで名前を変えるとき用）
	body.set_meta("speaker_label", tag_text)
	return body


# 受付嬢の上半身（帳簿を持った姿）。全身の絵の上の方を切り出して使う。
# 酒場の中の画面の「ひとつ前へ戻る」ボタン。酒場の「◀ タイトルへ」と同じ場所・同じ形（左上）
const TOP_BACK_POS:= Vector2(120, 10)


static func top_back(parent: Node, text: String, action: Callable) -> Button:
	var back:= button(text, "ghost", 17)
	back.name = "TopBack"
	back.custom_minimum_size = Vector2(0, 42)
	back.pressed.connect(func():
		Sfx.play("tab")
		action.call())
	add(parent, back, TOP_BACK_POS.x, TOP_BACK_POS.y, 0, 42)
	back.z_index = 5
	(func(): if is_instance_valid(back): back.move_to_front()).call_deferred()
	return back


static func receptionist_bust(parent: Node, x: float, y: float, w: float, h: float) -> Control:
	var face:= wood_frame(parent, x, y, w, h, Color("#6b4a2a"))
	face.clip_contents = true
	var tex: Texture2D = load(ART + "receptionist/receptionist.png")
	var art:= TextureRect.new()
	art.texture = tex
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner_w:= w - 16.0
	var scale:= inner_w * 1.08 / float(tex.get_width())
	face.add_child(art)
	place(art, (inner_w - tex.get_width() * scale) / 2.0, 6, tex.get_width() * scale, tex.get_height() * scale)
	return face


# ---------------------------------------------------------------- 顔の絵

# 傭兵の種類（MercTypes の id）と血筋（kin）から、顔の絵の名前を決める。
# 絵の無い傭兵は、同じ系統のいちばん近い顔（盾なら盾持ち、槍なら民兵、弓なら猟兵）を使う。
const PORTRAIT_OF:= {
	"peasant": "peasant", "watchman": "watchman", "hunter": "hunter",
	"shieldbearer": "shieldbearer", "militia": "militia", "ranger": "ranger", "footman": "footman",
	"rg_vagrant": "vagrant", "en_laborer": "laborer", "en_sapper": "sapper",
}
const KIN_PORTRAITS:= {
	"goblin": { "盾": "goblin_s", "槍": "goblin_p", "弓": "goblin_b", "": "goblin_s" },
	"orc": { "": "orc" },
	"kingdom": { "盾": "k_footman", "槍": "k_spearman", "弓": "k_archer", "": "k_footman" },
	"skeleton": { "盾": "skel_s", "槍": "skel_p", "": "skel_p" },
	"necromancer": { "": "necro" },
	"singer": { "": "singer" },
	"heretic": { "": "heretic" },
}
const LINE_FALLBACK:= { "盾": "shieldbearer", "槍": "militia", "弓": "ranger", "ならず者": "vagrant", "工兵": "laborer" }


static func portrait_key(type_id: String, kin: String = "") -> String:
	var line:= MercTypes.line_of(type_id) if MercTypes.TYPES.has(type_id) else ""
	if KIN_PORTRAITS.has(kin):
		var by_line: Dictionary = KIN_PORTRAITS[kin]
		return by_line.get(line, by_line[""])
	if type_id.begins_with("nc_"):
		return "necro"
	if PORTRAIT_OF.has(type_id):
		return PORTRAIT_OF[type_id]
	if ResourceLoader.exists(ART + "portraits/portrait_%s.png" % type_id):
		return type_id
	return LINE_FALLBACK.get(line, "unknown")


static func merc_portrait_key(merc: Merc) -> String:
	if merc == null:
		return "unknown"
	if merc.has_method("is_cursed_bearer") and merc.call("is_cursed_bearer"):
		return "cursed"
	return portrait_key(merc.type_id, merc.kin)


static func portrait_path(key: String, badge: bool = true) -> String:
	return ART + "portraits/portrait_%s%s.png" % [key, "" if badge else "_nobadge"]


# ゲームの中の傭兵の絵（戦闘と同じ絵）の、頭と肩のあたりを四角く切り出した顔
static var _face_cache:= {}


static var _circle_material: ShaderMaterial = null


# 丸く切り抜く（丸の外は透明、ふちは少しぼかす）
static func circle_material() -> ShaderMaterial:
	if _circle_material == null:
		var shader:= Shader.new()
		shader.code = """shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float d = distance(UV, vec2(0.5));
	c.a *= 1.0 - smoothstep(0.47, 0.5, d);
	COLOR = c * COLOR;
}"""
		_circle_material = ShaderMaterial.new()
		_circle_material.shader = shader
	return _circle_material


# 絵の中の頭のあたり（いちばん上の描いてある行から下へ、四角く）。絵ごとに覚えておく
static func _face_region(texture: Texture2D) -> Rect2:
	var key:= texture.resource_path if texture.resource_path != "" else str(texture.get_instance_id())
	if _face_cache.has(key):
		return _face_cache[key]
	var whole:= texture.get_size()
	# 人でない者（竜・獣・骨など）は、頭が真ん中に無いので、絵のどこかで最初に太くなる所を頭とみる
	var beast:= texture.resource_path.get_file().begins_with("kin_")
	var side:= minf(whole.x * (0.36 if beast else 0.46), whole.y)
	var top:= whole.y * 0.05
	var center_x:= whole.x / 2.0
	var image:= texture.get_image()
	if image != null:
		if image.is_compressed():
			image.decompress()
		var w:= image.get_width()
		var h:= image.get_height()
		var need:= int(w * 0.2)
		# 人は、肌の色のいちばん上（顔）を探して、そこを丸の真ん中あたりに置く
		if not beast:
			var skin_top:= -1
			var xs:= 0.0
			var count:= 0
			for y in range(0, int(h * 0.75), 2):
				var row_hits:= 0
				for x in range(int(w * 0.3), int(w * 0.7), 2):
					var c:= image.get_pixel(x, y)
					if c.a > 0.8 and c.r > 0.6 and c.r > c.g and c.g > c.b and c.r - c.b > 0.15 and c.g > 0.4 and c.b < 0.75:
						row_hits += 1
						if skin_top >= 0 and y < skin_top + h * 0.12:
							xs += x
							count += 1
				if skin_top < 0 and row_hits >= 3:
					skin_top = y
				if skin_top >= 0 and y >= skin_top + h * 0.12:
					break
			if skin_top >= 0 and count > 0:
				top = skin_top * whole.y / h - side * 0.26
				center_x = (xs / count) * whole.x / w
				var face_region:= Rect2(clampf(center_x - side / 2.0, 0.0, whole.x - side), clampf(top, 0.0, whole.y - side), side, side)
				_face_cache[key] = face_region
				return face_region
		# 上の行から見て、描いてある画素が横に続く所（羽根飾り・槍・角のような細い物は飛ばす）が、頭の幅ほどある最初の行
		for y in range(0, h, 2):
			var run_start:= -1
			var found:= false
			for x in range(0, w + 1, 2):
				var solid: bool = x < w and image.get_pixel(x, y).a > 0.5
				if solid and run_start < 0:
					run_start = x
				elif not solid and run_start >= 0:
					var run_end:= x
					var middle:= (run_start + run_end) / 2.0
					var over_center:= run_start <= w * 0.6 and run_end >= w * 0.4
					if run_end - run_start >= need and (beast or over_center):
						top = y * whole.y / h
						if beast:
							center_x = middle * whole.x / w
						found = true
						break
					run_start = -1
			if found:
				break
	var region:= Rect2(clampf(center_x - side / 2.0, 0.0, whole.x - side), clampf(top - side * 0.06, 0.0, whole.y - side), side, side)
	_face_cache[key] = region
	return region


static func merc_face(merc: Merc, size: float) -> Control:
	var frame:= Control.new()
	frame.custom_minimum_size = Vector2(size, size)
	frame.size = Vector2(size, size)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r:= size / 2.0
	# 下地の丸
	var back:= Control.new()
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.size = Vector2(size, size)
	back.draw.connect(func(): back.draw_circle(Vector2(r, r), r - 0.5, Color("#4a3828"), true, -1.0, true))
	frame.add_child(back)
	var texture: Texture2D = merc.image if merc != null else null
	if texture != null:
		# 絵の頭と肩のあたり（上の方の四角）を、丸い形のまま描く
		var whole:= texture.get_size()
		var region:= _face_region(texture)
		var tint:= merc.portrait_tint()
		var face:= Control.new()
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.size = Vector2(size, size)
		face.draw.connect(func():
			var points:= PackedVector2Array()
			var uvs:= PackedVector2Array()
			var inner:= r - 1.5
			for i in 48:
				var dir:= Vector2.from_angle(TAU * i / 48.0)
				points.append(Vector2(r, r) + dir * inner)
				var at:= region.position + (dir * 0.5 + Vector2(0.5, 0.5)) * region.size
				uvs.append(at / whole)
			var colors:= PackedColorArray()
			colors.resize(points.size())
			colors.fill(tint)
			face.draw_polygon(points, colors, uvs, texture))
		frame.add_child(face)
	# 金のふち
	var ring:= Control.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.size = Vector2(size, size)
	ring.draw.connect(func(): ring.draw_arc(Vector2(r, r), r - 1.0, 0.0, TAU, 48, Color(GOLD, 0.8), 1.5, true))
	frame.add_child(ring)
	return frame


static func portrait(key: String, size: float, badge: bool = true) -> TextureRect:
	var node:= picture(portrait_path(key, badge), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	node.custom_minimum_size = Vector2(size, size)
	node.size = Vector2(size, size)
	return node


# ---------------------------------------------------------------- 星取り

# 12個の丸。勝ちは白丸、負けは ×、次の試合が光る。
static func record_dots(parent: Node, x: float, y: float, results: Array, cap: int, gap: float = 40.0, radius: float = 12.0, numbers: bool = true) -> Control:
	var node:= Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(parent, node, x, y, gap * cap, radius * 2 + (18 if numbers else 0))
	node.draw.connect(func():
		for i in cap:
			var c:= Vector2(gap * i + radius, radius)
			if i < results.size():
				if results[i]:
					node.draw_circle(c, radius, CREAM)
					node.draw_circle(c, radius * 0.55, GOLD_DIM, false, 2.0, true)
				else:
					node.draw_circle(c, radius, Color("#4a3a30"))
					var d:= radius * 0.45
					node.draw_line(c + Vector2(-d, -d), c + Vector2(d, d), RED_LIGHT, 3.0, true)
					node.draw_line(c + Vector2(-d, d), c + Vector2(d, -d), RED_LIGHT, 3.0, true)
			elif i == results.size():
				node.draw_circle(c, radius + 2, Color(GOLD, 0.35))
				node.draw_circle(c, radius, Color("#3a2c22"))
				node.draw_arc(c, radius, 0, TAU, 32, GOLD_TEXT, 2.5, true)
			else:
				node.draw_circle(c, radius, Color("#3a2c22"))
				node.draw_arc(c, radius, 0, TAU, 32, Color(CREAM, 0.15), 1.0, true))
	if numbers:
		for i in cap:
			var n:= label(str(i + 1), 12, CREAM_DIM, HORIZONTAL_ALIGNMENT_CENTER)
			add(node, n, gap * i, radius * 2 + 2, radius * 2, 14)
	return node


# 判子（斜めの枠つきの文字）
static func stamp(parent: Node, text: String, color: Color, cx: float, cy: float, w: float = 130.0, h: float = 54.0, angle: float = -12.0, size: int = 26) -> Control:
	var node:= Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(parent, node, cx - w / 2.0, cy - h / 2.0, w, h)
	node.pivot_offset = Vector2(w / 2.0, h / 2.0)
	node.rotation_degrees = angle
	node.draw.connect(func():
		node.draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color(color, 0.12), true)
		node.draw_rect(Rect2(Vector2(2, 2), Vector2(w - 4, h - 4)), color, false, 3.0)
		node.draw_rect(Rect2(Vector2(7, 7), Vector2(w - 14, h - 14)), Color(color, 0.6), false, 1.5))
	var text_node:= label(text, size, color, HORIZONTAL_ALIGNMENT_CENTER, true)
	add(node, text_node, 0, 0, w, h)
	return node


# 紋章（丸の中に三角）
static func emblem(parent: Node, color: Color, cx: float, cy: float, r: float) -> Control:
	var node:= Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(parent, node, cx - r, cy - r, r * 2, r * 2)
	node.draw.connect(func():
		var c:= Vector2(r, r)
		node.draw_circle(c, r, GOLD)
		node.draw_circle(c, r - 2.5, color)
		var t:= r * 0.5
		node.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -t), c + Vector2(t * 0.95, t * 0.6), c + Vector2(-t * 0.95, t * 0.6)]), GOLD_TEXT))
	return node


# ---------------------------------------------------------------- タイトル画面（管理者モード）

static func dress_admin_title(title: Control, title_label: Label, version_label: Label) -> void:
	# 赤みの暗い膜と、「管理者モード」の帯
	var veil:= ColorRect.new()
	veil.name = "AdminVeil"
	veil.color = Color(0.35, 0.05, 0.05, 0.28)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_child(veil)
	title.move_child(veil, mini(2, title.get_child_count() - 1))
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tag:= panel(Color(0.45, 0.08, 0.06, 0.92), GOLD, 2, 4)
	tag.name = "AdminBanner"
	title.add_child(tag)
	place(tag, 14, 14, 250, 44)
	var text:= label(L.t("ui2.admin.banner"), 18, GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	add(tag, text, 0, 0, 250, 44)
	title_label.add_theme_color_override("font_color", Color("#ffd98a"))
	# 版の文字は長さを変えずに色だけ変える（下のクレジットと重ならないように）
	version_label.add_theme_color_override("font_color", GOLD_TEXT)


# 難しさボーナスの札「全能力 +X%」。カーソルを乗せる（スマホは押す）と、下に内訳（難しさ N／攻撃・ブロック・HP・装甲）が出る。
# 難しさ 0（ボーナスが無い）なら null
static func difficulty_bonus_badge(difficulty: int, font_size: int = 13) -> Control:
	var parts: Array = BetFight.hardship_breakdown(difficulty)
	var values: Array = parts.map(func(part): return int(part[1]))
	if int(values.max()) <= 0:
		return null
	var badge:= PanelContainer.new()
	badge.name = "DifficultyBonus"
	badge.mouse_filter = Control.MOUSE_FILTER_STOP
	var style:= StyleBoxFlat.new()
	style.bg_color = WOOD_DARK
	style.border_color = GOLD
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	badge.add_theme_stylebox_override("panel", style)
	var top: int = int(values.max())
	var same: bool = int(values.min()) == top
	var text:= L.t("ui2.bonus.all", { "n": top }) if same else L.t("ui2.bonus.some", { "n": top })
	var word:= label(text, font_size, GOLD_TEXT)
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(word)
	# 内訳（札の子だが、ほかの枠に切られないよう top_level）
	var pop:= PanelContainer.new()
	pop.name = "DifficultyBonusDetail"
	pop.top_level = true
	pop.visible = false
	pop.z_index = 50
	pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pop_style:= StyleBoxFlat.new()
	pop_style.bg_color = DARK
	pop_style.border_color = GOLD
	pop_style.set_border_width_all(2)
	pop_style.set_corner_radius_all(4)
	pop_style.set_content_margin_all(10)
	pop.add_theme_stylebox_override("panel", pop_style)
	var lines:= VBoxContainer.new()
	lines.add_theme_constant_override("separation", 6)
	pop.add_child(lines)
	lines.add_child(label(L.t("ui2.bonus.level", { "n": difficulty }), font_size + 1, GOLD_TEXT))
	for part in parts:
		var row:= HBoxContainer.new()
		row.custom_minimum_size = Vector2(150, 0)
		var name_label:= label(L.t("ui2.bonus.stat_" + String(part[0])), font_size, CREAM)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		row.add_child(label("+%d%%" % int(part[1]), font_size, CREAM, HORIZONTAL_ALIGNMENT_RIGHT))
		lines.add_child(row)
	badge.add_child(pop)
	var show_pop:= func(on: bool) -> void:
		if not is_instance_valid(pop):
			return
		pop.visible = on
		if on:
			pop.reset_size()
			var at:= badge.global_position + Vector2(badge.size.x - pop.size.x, badge.size.y + 4)
			var view:= badge.get_viewport_rect().size
			at.x = clampf(at.x, 4.0, view.x - pop.size.x - 4.0)
			if at.y + pop.size.y > view.y - 4.0:
				at.y = badge.global_position.y - pop.size.y - 4.0
			pop.global_position = at
	badge.mouse_entered.connect(func(): show_pop.call(true))
	badge.mouse_exited.connect(func(): show_pop.call(false))
	badge.gui_input.connect(func(event: InputEvent):
		if event is InputEventScreenTouch and event.pressed:
			show_pop.call(not pop.visible))
	return badge
