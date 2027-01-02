extends RefCounted
# マウスの形（Hotkeys が毎フレーム呼ぶ）。
# ふだんは斜め下から伸びる指、押せる所では真っすぐの指、説明が出る物の上では虫眼鏡。
# 説明が出るまで待つ物では、虫眼鏡の縁が金色にぐるっと満ちていき、満ちた時に説明が出る。

const STEPS:= 16
const SHAPES:= [Input.CURSOR_ARROW, Input.CURSOR_POINTING_HAND, Input.CURSOR_HELP]
const POINT:= "point"
const PRESS:= "press"
const LENS:= "lens"
const TIPS:= { POINT: Vector2(4, 4), PRESS: Vector2(13, 3), LENS: Vector2(16, 16) }

const LINE:= "#2a1d14"
const SKIN:= "#fff1d6"
const CUFF:= "#b87f29"
const RING:= "#8d7a62"
const GOLD:= "#ffc23d"

# 最初の %s は向き（斜めの指は、真っすぐの指を傾けた物）
const HAND_SVG:= "<svg xmlns='http://www.w3.org/2000/svg' width='40' height='40' viewBox='0 0 40 40'><g transform='%s' stroke='%s' stroke-width='2.2' stroke-linejoin='round' stroke-linecap='round'><path d='M13.5 31 H29 V38 H13.5 Z' fill='%s'/><path d='M9.8 5.6 a3.2 3.2 0 0 1 6.4 0 V15.5 a2.7 2.7 0 0 1 5.2 0.6 a2.6 2.6 0 0 1 5 0.9 a2.5 2.5 0 0 1 4.8 1 V25 c0 4 -2.4 7 -6 7 H17.5 c-2.6 0 -4.2 -1.2 -5.6 -3.4 L6.4 21 c-1.6 -2.6 1.2 -4.4 3.4 -2.2 Z' fill='%s'/><path d='M16.2 15.5 V20 M21.4 16.1 V20 M26.4 17 V20.5' fill='none'/></g></svg>"
const LENS_SVG:= "<svg xmlns='http://www.w3.org/2000/svg' width='40' height='40' viewBox='0 0 40 40'><path d='M25 25 L35 35' stroke='%s' stroke-width='9' stroke-linecap='round'/><path d='M26 26 L35 35' stroke='%s' stroke-width='4.6' stroke-linecap='round'/><circle cx='16' cy='16' r='11.5' fill='#dff1ff' fill-opacity='0.28' stroke='%s' stroke-width='7'/><circle cx='16' cy='16' r='11.5' fill='none' stroke='%s' stroke-width='3.4'/>%s</svg>"

static var _made:= {}
static var _now:= ""
static var _web_ready:= false


# 説明の無い所。pressable＝押せる所か
static func show_hand(pressable: bool) -> void:
	_use(PRESS if pressable else POINT)


# 説明のある物の上。progress＝0〜1
static func show_lens(progress: float) -> void:
	_use(LENS + str(int(clampf(progress, 0.0, 1.0) * STEPS)))


# 元の形に戻す（指で触る時・文字を打つ欄）
static func clear() -> void:
	_use("")


static func _use(key: String) -> void:
	if key == _now:
		return
	_now = key
	if OS.has_feature("web"):
		_use_web(key)
		return
	for shape in SHAPES:
		if key == "":
			Input.set_custom_mouse_cursor(null, shape)
		else:
			Input.set_custom_mouse_cursor(picture(key), shape, _tip(key))


# ブラウザ版：Godot の差し替えは毎回新しい画像を読み込ませるので、読み終わるまで矢印に戻って点滅する。
# 全部の絵を初めに読み込ませておき、canvas の class だけを変える
static func _use_web(key: String) -> void:
	if not _web_ready:
		_web_ready = true
		var keys:= [POINT, PRESS]
		for k in STEPS + 1:
			keys.append(LENS + str(k))
		var rules:= ""
		var holders:= ""
		for one in keys:
			var tip:= _tip(one)
			rules += ".help-cursor-%s{cursor:url(data:image/png;base64,%s) %d %d,default!important}" % [one, Marshalls.raw_to_base64(picture(one).save_png_to_buffer()), tip.x, tip.y]
			holders += "<i class=\"help-cursor-%s\"></i>" % one
		JavaScriptBridge.eval("(function(){var s=document.createElement('style');s.textContent=%s;document.head.appendChild(s);var d=document.createElement('div');d.style.cssText='position:fixed;width:0;height:0;overflow:hidden';d.innerHTML=%s;document.body.appendChild(d);})()" % [JSON.stringify(rules), JSON.stringify(holders)], true)
	JavaScriptBridge.eval("(function(){var c=document.querySelector('canvas');c.className=(c.className.replace(/help-cursor-\\w+/g,'')+' %s').trim();})()" % ("help-cursor-" + key if key != "" else ""), true)


static func _tip(key: String) -> Vector2:
	return TIPS[LENS if key.begins_with(LENS) else key]


static func picture(key: String) -> Image:
	if not _made.has(key):
		var image:= Image.new()
		image.load_svg_from_string(_svg(key))
		_made[key] = image
	return _made[key]


static func _svg(key: String) -> String:
	if not key.begins_with(LENS):
		return HAND_SVG % ["rotate(-35 18 20)" if key == POINT else "", LINE, CUFF, SKIN]
	var part: float = int(key.trim_prefix(LENS)) / float(STEPS)
	var arc:= ""
	if part >= 1.0:
		arc = "<circle cx='16' cy='16' r='11.5' fill='none' stroke='%s' stroke-width='3.4'/>" % GOLD
	elif part > 0.0:
		# 真上から時計回り
		var angle:= TAU * part - PI / 2.0
		arc = "<path d='M16 4.5 A11.5 11.5 0 %d 1 %.2f %.2f' fill='none' stroke='%s' stroke-width='3.4'/>" % [1 if part > 0.5 else 0, 16.0 + 11.5 * cos(angle), 16.0 + 11.5 * sin(angle), GOLD]
	return LENS_SVG % [LINE, CUFF, LINE, RING, arc]
