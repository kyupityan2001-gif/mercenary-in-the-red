class_name Settings
extends RefCounted


const PATH:= "user://settings.cfg"

const SFX_BUS:= "SFX"
const MUSIC_BUS:= "Music"

const SFX_CEILING_DB:= -1.5


static var path:= PATH

static var volume:= 80

static var music_volume:= 45
static var fullscreen:= false

static var fast_effects:= false
# カードの数字の横に計算式（もとの数＋ふえた分）を出す
static var card_formula:= false
# 文字の大きさ（％）。100 がいまの大きさ。場所ごとに掛け合わせる
const TEXT_AREAS:= ["all", "ui", "cards", "top", "bottom", "options"]
const TEXT_STEPS:= [100, 110, 120, 135, 150, 175]
static var text_scale:= { "all": 100, "ui": 100, "cards": 100, "top": 100, "bottom": 100, "options": 100 }
# 軽量モード：低い解像度で描いて広げる・動きがないときは描き直さない・30コマ。スマホ・タブレットのブラウザでは最初からオン
static var light_mode:= OS.has_feature("web_android") or OS.has_feature("web_ios")

static var screen_shake:= true

static var card_fx:= true

static var background_motion:= true

static var card_detail:= true

static var card_term_notes:= false

static var confirm_end_turn:= true

static var dev_mode:= false

static var force_touch:= false
# 引き継ぎコードをコピーしたときの遠征回数（そこから3回のあいだは案内を出さない）
static var transfer_copied_runs:= -1





# 「画面に合わせる」(5番目) より後ろは、あとから足した形のちがう大きさ（前の保存の番号を変えないため後ろに足す）
const WINDOW_SIZES:= [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160), Vector2i.ZERO,
	Vector2i(1024, 768), Vector2i(1280, 800), Vector2i(1440, 900), Vector2i(1680, 1050), Vector2i(1600, 1200), Vector2i(2560, 1080), Vector2i(3440, 1440), Vector2i(1170, 540), Vector2i(540, 1170)]
const WINDOW_SIZE_NAMES:= ["1280×720 (16:9)", "1600×900 (16:9)", "1920×1080 (16:9)", "2560×1440 (16:9)", "3840×2160 (16:9)", "画面に合わせる",
	"1024×768 (4:3)", "1280×800 (16:10)", "1440×900 (16:10)", "1680×1050 (16:10)", "1600×1200 (4:3)", "2560×1080 (21:9)", "3440×1440 (21:9)", "1170×540 (スマホ横)", "540×1170 (スマホ縦)"]
# ゲームの画面の形（ウィンドウの中で、その形に切って見せる。ブラウザでも使える）。0 はウィンドウいっぱい
# 縦の形は無し（ゲームは横向きだけ。スマホでも横にして遊ぶ。縦にすると絵が縦に伸びて崩れる）
const SCREEN_SHAPES:= [0.0, 16.0 / 9.0, 16.0 / 10.0, 4.0 / 3.0, 21.0 / 9.0, 19.5 / 9.0, 20.0 / 9.0]
const SCREEN_SHAPE_KEYS:= ["fit", "16_9", "16_10", "4_3", "21_9", "phone_land", "phone_land_long"]
# スマホの形を選んだときは、タッチの操作（長押しで詳しい説明など）も試せる
const PHONE_SHAPES:= ["phone_land", "phone_land_long"]
static var screen_shape:= 0
# ゲームの大きさ（字や絵の大きさ。％）
const GAME_SCALES:= [70, 80, 90, 100, 110, 125, 150]
static var game_scale:= 100
static var window_size:= 0
# ブラウザ版の解像度（WINDOW_SIZES の番号。「画面に合わせる」ならブラウザの窓いっぱい）
static var web_size:= 5
static var _view_hooked:= false



static func window_choices() -> Array:
	var screen:= Vector2i.ZERO
	if DisplayServer.get_name() != "headless":
		screen = DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
	var found:= []
	for i in WINDOW_SIZES.size():
		var size: Vector2i = WINDOW_SIZES[i]
		# 縦長の大きさは出さない（ゲームは横向きだけ。縦にすると絵が縦に伸びて崩れる）
		if size.y > size.x:
			continue
		if size == Vector2i.ZERO or screen.x <= 0 or (size.x <= screen.x and size.y <= screen.y):
			found.append(i)
	return found

static var very_fast:= false

static var master_volume:= 100
static var mute_unfocused:= false
static var unfocused:= false

static var applied_window:= ""

static var skip_narration:= false
# 旧UI（新しい画面を使わない）で遊ぶ
static var old_ui:= false
static var intro_seen:= false

static var skip_merc_lines:= false

static var shouts:= true

static var battle_lines:= 1
# 賭け試合・友人戦で、相手の札の演出の速さ（0 ふつう・1 速い・2 とても速い）
static var ghost_speed:= 0

static var tip_mode:= 0

static var boss_intro_always:= false

static var auto_repair:= true

static var show_guide:= true

const GUIDE_ALWAYS:= 0
const GUIDE_FIRST:= 1
const GUIDE_NEVER:= 2

const GUIDE_TIMES:= 3
static var guide_text:= GUIDE_FIRST

static var guide_seen:= {}

static var _guide_last:= {}

static var title_font:= "shipporimincho"

static var language:= ""


static var sfx_recorded:= false
const SFX_VERSION:= 2



static func load_and_apply() -> void:
	var file:= ConfigFile.new()
	if file.load(path) == OK:
		volume = clampi(file.get_value("audio", "volume", volume), 0, 100)
		music_volume = clampi(file.get_value("audio", "music_volume", music_volume), 0, 100)
		fullscreen = file.get_value("display", "fullscreen", fullscreen)
		fast_effects = file.get_value("effects", "fast", fast_effects)
		card_formula = bool(file.get_value("display", "card_formula", card_formula))
		for area in TEXT_AREAS:
			text_scale[area] = clampi(int(file.get_value("text", area, 100)), 100, 200)
		light_mode = bool(file.get_value("display", "light_mode", light_mode))
		screen_shake = file.get_value("effects", "shake", screen_shake)
		card_fx = file.get_value("effects", "card_fx", card_fx)
		background_motion = file.get_value("effects", "background_motion", background_motion)
		card_detail = file.get_value("display", "card_detail", card_detail)
		card_term_notes = file.get_value("display", "card_term_notes", card_term_notes)
		confirm_end_turn = file.get_value("play", "confirm_end_turn", confirm_end_turn)
		if file.has_section_key("display", "window_choice"):
			window_size = clampi(file.get_value("display", "window_choice", window_size), 0, WINDOW_SIZES.size() - 1)
		else:

			var old_size: int = clampi(file.get_value("display", "window_size", window_size), 0, 3)
			window_size = WINDOW_SIZES.find(Vector2i.ZERO) if old_size == 3 else old_size
		web_size = clampi(int(file.get_value("display", "web_size", web_size)), 0, WINDOW_SIZES.size() - 1)
		# 形は名前で残す（前の版の番号で縦の形を選んでいたら、ウィンドウいっぱいに戻す）
		var shape_key:= String(file.get_value("display", "screen_shape_key", ""))
		if shape_key == "":
			var old_keys:= ["fit", "16_9", "16_10", "4_3", "21_9", "phone_land", "phone_port", "phone_land_long", "tablet_port"]
			shape_key = old_keys[clampi(int(file.get_value("display", "screen_shape", 0)), 0, old_keys.size() - 1)]
		screen_shape = maxi(SCREEN_SHAPE_KEYS.find(shape_key), 0)
		game_scale = int(file.get_value("display", "game_scale", game_scale))
		if not game_scale in GAME_SCALES:
			game_scale = 100
		very_fast = file.get_value("effects", "very_fast", very_fast)
		master_volume = clampi(file.get_value("audio", "master_volume", master_volume), 0, 100)
		mute_unfocused = file.get_value("audio", "mute_unfocused", mute_unfocused)
		skip_narration = file.get_value("play", "skip_narration", skip_narration)
		old_ui = file.get_value("play", "old_ui", old_ui)
		intro_seen = file.get_value("play", "intro_seen", intro_seen)
		skip_merc_lines = file.get_value("play", "skip_merc_lines", skip_merc_lines)
		shouts = file.get_value("play", "shouts", shouts)
		battle_lines = clampi(int(file.get_value("play", "battle_lines", battle_lines)), 0, 3)
		ghost_speed = clampi(int(file.get_value("play", "ghost_speed", ghost_speed)), 0, 2)
		tip_mode = clampi(int(file.get_value("display", "tip_mode", tip_mode)), 0, 2)
		boss_intro_always = bool(file.get_value("play", "boss_intro_always", boss_intro_always))
		auto_repair = bool(file.get_value("play", "auto_repair", auto_repair))
		show_guide = file.get_value("play", "show_guide", show_guide)
		guide_text = clampi(int(file.get_value("play", "guide_text", guide_text)), 0, 2)
		var seen = file.get_value("play", "guide_seen", {})
		guide_seen = seen.duplicate() if seen is Dictionary else {}
		title_font = str(file.get_value("display", "title_font", title_font))
		sfx_recorded = bool(file.get_value("audio", "sfx_recorded", sfx_recorded))
		if int(file.get_value("audio", "sfx_version", 1)) < SFX_VERSION:
			sfx_recorded = false
		language = str(file.get_value("display", "language", language))
		# 開発者モードは管理者モードと同じで、起動し直すと通常に戻る（T1.6 から。保存した値は読まない）
		dev_mode = false
		force_touch = bool(file.get_value("dev", "force_touch", force_touch))
		transfer_copied_runs = int(file.get_value("play", "transfer_copied_runs", transfer_copied_runs))
	if not language in L.LANGS:
		language = L.os_lang()
	L.set_lang(language)
	if not UI.TITLE_FONTS.has(title_font):
		title_font = UI.TITLE_DEFAULT
	UI.title_choice = title_font
	apply()



static func ensure_buses() -> void:
	for bus_name in [SFX_BUS, MUSIC_BUS]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")

	var sfx:= AudioServer.get_bus_index(SFX_BUS)
	var has_limiter:= false
	for i in AudioServer.get_bus_effect_count(sfx):
		if AudioServer.get_bus_effect(sfx, i) is AudioEffectHardLimiter:
			has_limiter = true
	if not has_limiter:
		var limiter:= AudioEffectHardLimiter.new()
		limiter.ceiling_db = SFX_CEILING_DB
		limiter.release = 0.12
		AudioServer.add_bus_effect(sfx, limiter)




static var script_run: bool = "--script" in OS.get_cmdline_args()


static func apply() -> void:
	ensure_buses()
	for entry in [[SFX_BUS, volume], [MUSIC_BUS, music_volume]]:
		var index:= AudioServer.get_bus_index(entry[0])
		AudioServer.set_bus_mute(index, entry[1] <= 0)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(entry[1], 1) / 100.0))

	Effects.speed = 0.25 if very_fast else (0.5 if fast_effects else 1.0)
	Effects.shake_enabled = screen_shake
	Effects.card_fx = card_fx

	AudioServer.set_bus_mute(0, master_volume <= 0 or (mute_unfocused and unfocused) or script_run)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 1) / 100.0))
	apply_window()
	apply_view()


# 画面の形とゲームの大きさ。形は、横長なら高さ720、縦長なら幅1280を基にして、ウィンドウの中にその形で収める（余りは黒い帯）
static var _view_busy:= false
static var _view_queued:= false


# 窓の大きさが変わった時は、次のフレームに1度だけ直す（直すと大きさの合図がまた出て、呼び合いが止まらなくなるのを防ぐ）
static func _on_view_resized() -> void:
	if _view_busy or _view_queued:
		return
	_view_queued = true
	(func():
		_view_queued = false
		apply_view()).call_deferred()


static func apply_view() -> void:
	if DisplayServer.get_name() == "headless" or script_run:
		return
	if _view_busy:
		return
	_view_busy = true
	_apply_view_inner()
	_view_busy = false


static func _apply_view_inner() -> void:
	var tree:= Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var root:= tree.root
	var mode:= Window.CONTENT_SCALE_MODE_VIEWPORT if light_mode else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	if root.content_scale_mode != mode:
		root.content_scale_mode = mode
	# ブラウザ版は、PC でも「何も変わらないときは描き直さない」（1/2。じっとしている画面でも重かった）
	OS.low_processor_usage_mode = light_mode or OS.has_feature("web") or OS.get_environment("MITR_SAVE_DRAW") != ""
	Engine.max_fps = 30 if light_mode else 0
	var ratio: float = SCREEN_SHAPES[clampi(screen_shape, 0, SCREEN_SHAPES.size() - 1)]
	var stretch:= Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	# ブラウザ版の解像度：その大きさ（画素）の枠に出す。窓のほうが小さいときは、縮めて入れる
	var web_want: Vector2i = WINDOW_SIZES[clampi(web_size, 0, WINDOW_SIZES.size() - 1)] if OS.has_feature("web") else Vector2i.ZERO
	if OS.has_feature("web") and not _view_hooked:
		_view_hooked = true
		root.size_changed.connect(_on_view_resized)
	if web_want != Vector2i.ZERO and ratio <= 0.0:
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		root.content_scale_size = web_want
		if root.size.x >= web_want.x and root.size.y >= web_want.y:
			stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
		if root.content_scale_stretch != stretch:
			root.content_scale_stretch = stretch
		root.content_scale_factor = web_want.x / 1280.0 * game_scale / 100.0
		return
	if root.content_scale_stretch != stretch:
		root.content_scale_stretch = stretch
	if ratio <= 0.0:
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		root.content_scale_size = Vector2i(1280, 720)
	else:
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		if ratio >= 16.0 / 9.0:
			root.content_scale_size = Vector2i(roundi(720.0 * ratio), 720)
		else:
			root.content_scale_size = Vector2i(1280, roundi(1280.0 / ratio))
	root.content_scale_factor = game_scale / 100.0


static func phone_shape() -> bool:
	return SCREEN_SHAPE_KEYS[clampi(screen_shape, 0, SCREEN_SHAPE_KEYS.size() - 1)] in PHONE_SHAPES


static func set_unfocused(away: bool) -> void:
	unfocused = away
	AudioServer.set_bus_mute(0, master_volume <= 0 or (mute_unfocused and unfocused) or script_run)




static func apply_window() -> void:

	if DisplayServer.get_name() == "headless" or script_run:
		return

	if OS.has_feature("web"):
		return
	var wanted:= "full" if fullscreen else "window %d" % window_size
	if wanted == applied_window:
		return
	applied_window = wanted
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	var screen: Rect2i = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var size: Vector2i = WINDOW_SIZES[window_size]
	if size == Vector2i.ZERO or size.x > screen.size.x or size.y > screen.size.y:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(size)
	DisplayServer.window_set_position(screen.position + (screen.size - size) / 2)


static func save() -> void:
	var file:= ConfigFile.new()
	file.set_value("audio", "volume", volume)
	file.set_value("audio", "music_volume", music_volume)
	file.set_value("display", "fullscreen", fullscreen)
	file.set_value("display", "screen_shape_key", SCREEN_SHAPE_KEYS[clampi(screen_shape, 0, SCREEN_SHAPE_KEYS.size() - 1)])
	file.set_value("display", "game_scale", game_scale)
	file.set_value("effects", "fast", fast_effects)
	file.set_value("display", "card_formula", card_formula)
	for area in TEXT_AREAS:
		file.set_value("text", area, int(text_scale.get(area, 100)))
	file.set_value("display", "light_mode", light_mode)
	file.set_value("effects", "shake", screen_shake)
	file.set_value("effects", "card_fx", card_fx)
	file.set_value("effects", "background_motion", background_motion)
	file.set_value("display", "card_detail", card_detail)
	file.set_value("display", "card_term_notes", card_term_notes)
	file.set_value("play", "confirm_end_turn", confirm_end_turn)

	file.set_value("display", "window_size", window_size if window_size <= 2 else 3)
	file.set_value("display", "window_choice", window_size)
	file.set_value("display", "web_size", web_size)
	file.set_value("effects", "very_fast", very_fast)
	file.set_value("audio", "master_volume", master_volume)
	file.set_value("audio", "mute_unfocused", mute_unfocused)
	file.set_value("play", "skip_narration", skip_narration)
	file.set_value("play", "old_ui", old_ui)
	file.set_value("play", "intro_seen", intro_seen)
	file.set_value("play", "skip_merc_lines", skip_merc_lines)
	file.set_value("play", "shouts", shouts)
	file.set_value("play", "battle_lines", battle_lines)
	file.set_value("play", "ghost_speed", ghost_speed)
	file.set_value("display", "tip_mode", tip_mode)
	file.set_value("play", "boss_intro_always", boss_intro_always)
	file.set_value("play", "auto_repair", auto_repair)
	file.set_value("play", "show_guide", show_guide)
	file.set_value("play", "guide_text", guide_text)
	file.set_value("play", "guide_seen", guide_seen)
	file.set_value("display", "title_font", title_font)
	if language != "":
		file.set_value("display", "language", language)
	file.set_value("audio", "sfx_recorded", sfx_recorded)
	file.set_value("audio", "sfx_version", SFX_VERSION)
	file.set_value("play", "transfer_copied_runs", transfer_copied_runs)

	if force_touch:
		file.set_value("dev", "force_touch", true)
	file.save(path)






static func touch_mode() -> bool:
	return force_touch or phone_shape() or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")





static func guide_long(key: String, owner: Object = null) -> bool:
	if guide_text == GUIDE_ALWAYS:
		return true
	if guide_text == GUIDE_NEVER:
		return false
	var id:= owner.get_instance_id() if owner != null else 0
	if id != 0 and _guide_last.has(key) and _guide_last[key][0] == id:
		return _guide_last[key][1]
	var shown:= int(guide_seen.get(key, 0))
	var long:= shown < GUIDE_TIMES
	if long:
		guide_seen[key] = shown + 1

		if not (script_run and path == PATH):
			save()
	_guide_last[key] = [id, long]
	return long



static func guide_t(key: String, args: Dictionary = {}, owner: Object = null) -> String:
	if guide_long(key, owner):
		return L.t(key, args)
	return L.t(key + ".brief", args) if L.has(key + ".brief") else ""



static func reset_guide_text() -> void:
	guide_seen.clear()
	_guide_last.clear()
	if not (script_run and path == PATH):
		save()
