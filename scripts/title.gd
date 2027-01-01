extends Control




const Battle:= preload("res://scripts/battle.gd")




const MENU_BUTTON_SIZE:= Vector2(240, 64)

const MENU_GAP:= 10

const TITLE_OUTLINE_COLOR:= Color("#2a1c14")
const TITLE_OUTLINE_SIZE:= 6

const Ruins:= preload("res://scripts/ruins.gd")
const MURAL_ALPHA:= 0.18

const BaseCamp:= preload("res://scripts/base_camp.gd")
const BaseReveal:= preload("res://scripts/base_reveal.gd")


static var settings_loaded:= false

static var reopen_options:= false


const FameCorner:= preload("res://scripts/fame_corner.gd")
var fame_corner
var hover_sound: AudioStreamPlayer
var options_overlay: ColorRect
var volume_slider: HSlider
var volume_value_label: Label
var fullscreen_check: CheckButton
var music_slider: HSlider
var music_value_label: Label
var fast_check: CheckButton
var shake_check: CheckButton

var card_fx_check: CheckButton
var detail_check: CheckButton
var start_button: Button
var quick_button: Button
var continue_button: Button
var erase_button: Button

var start_confirmed:= false
var quick_confirmed:= false
var erase_confirmed:= false

var erase_presses:= 0


func _ready() -> void:
	Daily.leave()
	Music.play(self, "title")
	if not settings_loaded:
		Settings.load_and_apply()
		settings_loaded = true
	# この端末で、もっと新しい版を開いたことがあるなら、警告を出す
	if preload("res://scripts/save_home.gd").guard(self, func(): get_tree().reload_current_scene()):
		return
	# 選んである言葉の字と文章がまだ無ければ（ブラウザ版の韓国語・中国語）、先に読み込む。
	if not LangPack.try_local(L.lang):
		_boot_lang_pack()
		return
	hover_sound = UI.make_hover_sound()
	add_child(hover_sound)
	PlayLog.flush()
	_build_ui()

	Records._ensure_loaded()

	SaveGame.discard_old()
	SaveGame.exists()
	if WebKeep.restored:
		WebKeep.restored = false
		Records.recovery_note = L.t("records.load.browser")
	show_recovery_note()

	show_base_news()

	show_new_origins()
	if reopen_options:
		reopen_options = false
		_on_options_pressed()

	if not Settings.intro_seen:
		Settings.intro_seen = true
		# 初めての人には、更新のお知らせは出さない（読んだことにする）
		RecruitData.see_guide(_patch_notes_key())
		Settings.save()
		# 初めての人：語りのあと、「スタート」を金の枠で光らせる
		Narration.show(self, Narration.opening(), func():
			if is_instance_valid(start_button) and Admin.new_ui():
				LotteGuide.point_at(self, start_button))
	else:
		_point_patch_notes.call_deferred()
	# スマホで記録が消える問題への対策（ブラウザ版だけ）: 注意の帯と、遠征の終わりの案内
	StorageCheck.banner(self)
	StorageCheck.at_title(self)



func open_more_options() -> Control:
	return OptionsMenu.open(self, hover_sound)



func open_backups() -> Control:
	return BackupsMenu.open(self, hover_sound)



func open_transfer() -> Control:
	return Transfer.open_hub(self, hover_sound)



func show_recovery_note() -> Control:
	var notes: PackedStringArray = []
	for note in [Records.recovery_note, SaveGame.recovery_note]:
		if note != "":
			notes.append(note)
	Records.recovery_note = ""
	SaveGame.recovery_note = ""
	if notes.is_empty():
		return null
	var overlay:= ColorRect.new()
	overlay.name = "RecoveryNote"
	overlay.color = Color(0, 0, 0, 0.8)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 80
	add_child(overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var box:= VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)
	var text:= UI.make_label("\n".join(notes), 20)
	text.name = "Text"
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 820
	box.add_child(text)
	var close:= UI.make_button(L.t("ui.title.recovery_ok"), hover_sound)
	close.custom_minimum_size = Vector2(200, 48)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(overlay.queue_free)
	box.add_child(close)
	return overlay



func show_new_origins() -> bool:
	if not Records.announce_origins:
		return false
	var entries:= Records.take_new_origins()
	if entries.is_empty():
		return false
	RunEnd.open_reveals(self, entries)
	return true



func show_base_news() -> Control:
	if not BaseCamp.reveal_enabled:
		return null
	var news:= BaseCamp.take_news()
	if Array(news["changes"]).is_empty() and int(news["rose_from"]) < 0:
		return null
	var reveal: Control = BaseReveal.new()
	reveal.setup(news)
	add_child(reveal)
	return reveal



func open_guide() -> Control:
	return Guide.open_list(self, hover_sound)



func open_keys() -> Control:
	return Guide.open_keys(self, hover_sound)




func _on_intro_pressed() -> Control:
	return Narration.show(self, Narration.opening(), func(): Narration.show_losses(self, Callable(), true), true)




func _on_start_pressed() -> void:
	# 新しい画面では、遠征の途中でも酒場に入れる（遠征のセーブは消さない。酒場の「遠征の続きへ」で戻れる）
	if SaveGame.exists() and not start_confirmed and not Admin.new_ui():
		start_confirmed = true
		start_button.text = L.t("ui.title.start_confirm")
		return
	# 新しい画面では、酒場の扉をくぐる語りを出してから、酒場に入る
	if Admin.new_ui():
		start_button.disabled = true
		# まだ団長の名前を付けていない人は、先に名前を付ける。語りはそのあと
		if not BetData.owner_named():
			await NameWindow.open(self, false).decided
			if not is_inside_tree():
				return
		LotteTalk.arrival = true
		# 酒場の扉をくぐる語りは、1回見たら出さない
		if RecruitData.guide_seen("enter_tavern"):
			SceneSwap.go(get_tree(), UI2.TAVERN_SCENE)
			return
		RecruitData.see_guide("enter_tavern")
		Narration.show(self, Narration.split(L.t("narration.enter_tavern")), func(): SceneSwap.go(get_tree(), UI2.TAVERN_SCENE), true)
		return
	SceneSwap.go(get_tree(), UI.SETUP_SCENE)



# クイックモード：酒場を通らず、クイックを選んだ遠征の支度へ
func _on_quick_pressed() -> void:
	# 遠征の途中なら、もう一度押して確かめる（セーブが上書きされるのは、支度の画面で出発したとき）
	if SaveGame.exists() and not quick_confirmed:
		quick_confirmed = true
		quick_button.text = L.t("ui.title.start_confirm")
		return
	quick_button.disabled = true
	if not BetData.owner_named():
		await NameWindow.open(self, false).decided
		if not is_inside_tree():
			return
	Run.quick_wish = true
	SceneSwap.go(get_tree(), UI2.ORIGIN_SCENE)



func _on_continue_pressed() -> void:
	match SaveGame.load_game():
		"camp":
			SceneSwap.go(get_tree(), UI.CAMP_SCENE)
		"map":
			SceneSwap.go(get_tree(), UI.MAP_SCENE)
		"event":
			Run.preview_event = false
			SceneSwap.go(get_tree(), UI.EVENT_SCENE)
		"battle":
			SceneSwap.go(get_tree(), UI.BATTLE_SCENE)


func _on_records_pressed() -> void:
	SceneSwap.go(get_tree(), UI.RECORDS_SCENE)



func _on_erase_pressed() -> void:

	erase_presses += 1
	erase_confirmed = true
	if erase_presses == 1:
		erase_button.text = L.t("ui.options.erase_confirm1")
		return
	if erase_presses == 2:
		erase_button.text = L.t("ui.options.erase_confirm2")
		return
	Vault.keep_named(Records.path, "before_erase")
	Records.erase_all()
	SaveGame.erase()
	erase_confirmed = false
	erase_presses = 0
	erase_button.text = L.t("ui.options.erased")
	continue_button.disabled = true



func _on_base_pressed() -> void:
	SceneSwap.go(get_tree(), UI.BASE_SCENE)


func _on_options_pressed() -> void:
	# スタート画面のオプションも、新しい画面のオプション（OptionsScreen）を開く
	erase_confirmed = false
	erase_presses = 0
	erase_button.text = L.t("ui.options.erase")
	open_more_options()


func _open_old_options() -> void:
	erase_confirmed = false
	erase_presses = 0
	erase_button.text = L.t("ui.options.erase")
	volume_slider.set_value_no_signal(Settings.volume)
	volume_value_label.text = str(Settings.volume)
	fullscreen_check.set_pressed_no_signal(Settings.fullscreen)
	music_slider.set_value_no_signal(Settings.music_volume)
	music_value_label.text = str(Settings.music_volume)
	fast_check.set_pressed_no_signal(Settings.fast_effects)
	shake_check.set_pressed_no_signal(Settings.screen_shake)
	card_fx_check.set_pressed_no_signal(Settings.card_fx)
	detail_check.set_pressed_no_signal(Settings.card_detail)
	options_overlay.show()


func _on_options_closed() -> void:
	Settings.save()
	options_overlay.hide()


func _on_volume_changed(value: float) -> void:
	Settings.volume = int(value)
	Settings.apply()
	volume_value_label.text = str(Settings.volume)

	hover_sound.play()


func _on_music_changed(value: float) -> void:
	Settings.music_volume = int(value)
	Settings.apply()
	music_value_label.text = str(Settings.music_volume)


func _on_fast_toggled(pressed: bool) -> void:
	Settings.fast_effects = pressed
	Settings.apply()


func _on_shake_toggled(pressed: bool) -> void:
	Settings.screen_shake = pressed
	Settings.apply()


func _on_fullscreen_toggled(pressed: bool) -> void:
	Settings.fullscreen = pressed
	Settings.apply()




func _build_ui() -> void:
	theme = UI.make_theme()
	add_child(UI.make_background(Scenery.for_screen("title")))

	if Ruins.all_dug() and ResourceLoader.exists(Ruins.MURAL):
		var mural:= TextureRect.new()
		mural.name = "RuinsMural"
		mural.texture = load(Ruins.MURAL)
		mural.set_anchors_preset(Control.PRESET_FULL_RECT)
		mural.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mural.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		mural.modulate.a = MURAL_ALPHA
		mural.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(mural)


	var row:= HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 70)
	add_child(row)

	var credit:= UI.make_label(UI.font_credit(), 12)
	credit.name = "FontCredit"

	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	credit.add_theme_color_override("font_color", Color(0.55, 0.58, 0.66))

	credit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	credit.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	credit.grow_vertical = Control.GROW_DIRECTION_BEGIN
	credit.offset_left = 12

	# 右下の版の表示にかぶらない幅で折り返す
	credit.offset_right = -300
	credit.offset_bottom = -8
	credit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(credit)

	var version_label:= UI.make_label(UI.version_title(), 12)
	version_label.name = "GameVersion"
	version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	version_label.add_theme_color_override("font_color", Color(0.55, 0.58, 0.66))
	version_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	version_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	version_label.offset_right = -12
	version_label.offset_bottom = -8
	# 版の表示を続けて 5回押すと、開発者モードに入る（もう入っていれば切る）。
	version_label.mouse_filter = Control.MOUSE_FILTER_STOP
	version_label.gui_input.connect(_on_version_input.bind(version_label))
	add_child(version_label)
	# 開発者メニュー（管理者モードのときだけ）。版の表示の上に置く
	if Dev.active():
		var dev_button:= DevMenu.make_button(self)
		dev_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		dev_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		dev_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
		dev_button.offset_right = -12
		dev_button.offset_bottom = -36
		add_child(dev_button)


	var statue:= Renown.make_statue() if Renown.reached("gods") else null
	# 左右の傭兵は、背景の酒場や行列に重ならないよう、場所を決めて置く（並びには同じ幅の空きだけ入れる）
	row.add_child(_decoration_gap())
	var left_guard: Control = statue if statue != null else _make_decoration(MercTypes.TYPES["footman"]["image"])
	_place_decoration(left_guard, LEFT_GUARD_RECT)

	var menu:= VBoxContainer.new()
	menu.alignment = BoxContainer.ALIGNMENT_CENTER
	menu.add_theme_constant_override("separation", 7)
	row.add_child(menu)

	var title_label:= UI.make_title("\n".join(title_lines()), 54)
	title_label.name = "GameTitle"
	title_label.add_theme_constant_override("line_spacing", -6)


	title_label.add_theme_color_override("font_shadow_color", TITLE_OUTLINE_COLOR)
	title_label.add_theme_constant_override("shadow_outline_size", TITLE_OUTLINE_SIZE)
	title_label.add_theme_constant_override("shadow_offset_x", 0)
	title_label.add_theme_constant_override("shadow_offset_y", 1)
	menu.add_child(title_label)


	var title_gap:= UI.make_label(Renown.subtitle() if Renown.subtitle() != "" else " ", 18)
	title_gap.name = "TitleGap"
	title_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Renown.subtitle() != "":
		title_gap.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
		title_gap.add_theme_color_override("font_shadow_color", TITLE_OUTLINE_COLOR)
		title_gap.add_theme_constant_override("shadow_outline_size", 6)
	menu.add_child(title_gap)
	var gap:= Control.new()
	gap.name = "MenuGap"
	gap.custom_minimum_size.y = 10
	menu.add_child(gap)
	start_button = _make_menu_button(L.t("ui.title.start"), _on_start_pressed)
	# はじめての人には、クイックモードを出さない（案内がふつうの地図で作ってあるため）
	if Admin.new_ui() and not Guide.first_time():
		var start_row:= HBoxContainer.new()
		start_row.name = "StartRow"
		start_row.add_theme_constant_override("separation", MENU_GAP)
		start_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		menu.add_child(start_row)
		start_row.add_child(start_button)
		quick_button = _make_menu_button(L.t("ui.title.quick"), _on_quick_pressed)
		quick_button.name = "QuickButton"
		quick_button.tooltip_text = L.t("quick.note")
		start_row.add_child(quick_button)
	else:
		start_button.custom_minimum_size = Vector2(MENU_BUTTON_SIZE.x * 2 + MENU_GAP, MENU_BUTTON_SIZE.y)
		menu.add_child(start_button)

	var menu_grid:= GridContainer.new()
	menu_grid.name = "MenuGrid"
	menu_grid.columns = 2
	menu_grid.add_theme_constant_override("h_separation", MENU_GAP)
	menu_grid.add_theme_constant_override("v_separation", 7)
	menu_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu.add_child(menu_grid)

	continue_button = _make_menu_button(L.t("ui.title.continue"), _on_continue_pressed)
	continue_button.disabled = not SaveGame.exists()
	menu_grid.add_child(continue_button)
	# 遊び方はタイトルから外した（手ほどきは遊びながら出る）

	var records_button:= _make_menu_button(Renown.heading(), _on_records_pressed)
	records_button.name = "RecordsButton"
	menu_grid.add_child(records_button)

	# 傭兵団の拠点はタイトルから外した
	# オプションは右上の歯車から（メニューの欄からは外した）
	menu_grid.add_child(_make_menu_button(L.t("ui.title.intro"), _on_intro_pressed))

	# データ移行（引き継ぎコードのコピー・貼り付け、ファイル）
	var transfer_button:= _make_menu_button(L.t("ui.title.transfer"), open_transfer)
	transfer_button.name = "TransferButton"
	menu_grid.add_child(transfer_button)

	if not OS.has_feature("web"):
		menu_grid.add_child(_make_menu_button(L.t("ui.title.quit"), get_tree().quit))

	row.add_child(_decoration_gap())
	_place_decoration(_make_decoration(EnemyTypes.TYPES["knight"]["image"]), RIGHT_GUARD_RECT)

	# タイトルの右上は歯車（オプション）だけ（「？」は置かない。歯車は少し大きく：hotkeys.gd）

	fame_corner = FameCorner.make(hover_sound)
	fame_corner.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	fame_corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	fame_corner.offset_left = -(OptionsMenu.OPEN_SIZE + 16)
	fame_corner.offset_right = -(OptionsMenu.OPEN_SIZE + 16)
	fame_corner.offset_top = 14
	add_child(fame_corner)

	_add_discord_button()
	_keep_menu_above_credit.call_deferred(row, menu_grid, credit, title_label)
	if Admin.on:
		UI2.dress_admin_title(self, title_label, version_label)
	_build_options()


const DISCORD_URL:= "https://discord.gg/EJnq5eGzhb"

# 左上：公式 Discord へのボタンと、そのすぐ下に「感想、バグ報告大歓迎」
func _add_discord_button() -> void:
	var box:= VBoxContainer.new()
	box.name = "DiscordBox"
	box.add_theme_constant_override("separation", 4)
	box.position = Vector2(20, 18)
	box.z_index = 50
	add_child(box)
	var button:= UI.make_button(L.t("ui.title.discord"), hover_sound)
	button.name = "DiscordButton"
	button.custom_minimum_size = Vector2(220, 48)
	button.add_theme_font_size_override("font_size", 20)
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.35, 0.4, 0.85, 0.92)
	style.border_color = Color(0.8, 0.84, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", style)
	var lit:= style.duplicate() as StyleBoxFlat
	lit.bg_color = Color(0.45, 0.5, 0.95, 0.96)
	button.add_theme_stylebox_override("hover", lit)
	button.add_theme_stylebox_override("pressed", lit)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.tooltip_text = DISCORD_URL
	button.pressed.connect(func(): OS.shell_open(DISCORD_URL))
	box.add_child(button)
	var note:= UI.make_label(L.t("ui.title.discord_note"), 16)
	note.name = "DiscordNote"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_color", Color.WHITE)
	note.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.16))
	note.add_theme_constant_override("outline_size", 6)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(note)
	# 更新のお知らせ（パッチノート）
	if not _note_versions().is_empty():
		var notes:= UI.make_button(L.t("ui.title.patch_notes"), hover_sound)
		notes.name = "PatchNotesButton"
		notes.custom_minimum_size = Vector2(220, 44)
		notes.add_theme_font_size_override("font_size", 18)
		notes.pressed.connect(_open_patch_notes)
		box.add_child(notes)


const PATCH_NOTES_DIR:= "res://data/patch_notes/"


# 読めるパッチノートの版（新しい順）
static func _note_versions() -> Array:
	var order = JSON.parse_string(FileAccess.get_file_as_string(PATCH_NOTES_DIR + "index.json"))
	return Array(order).filter(func(v): return FileAccess.file_exists(PATCH_NOTES_DIR + String(v) + ".txt")) if order is Array else []


static func _note_text(version: String) -> String:
	return FileAccess.get_file_as_string(PATCH_NOTES_DIR + version + ".txt")
var _notes_glow: Control = null


# 更新のお知らせを、まだ読んでいない人には、起動したときに開いて見せる。
# 中身で見分けるので、パッチノートが書き足されるたび（更新のたび）にまた開く
func _patch_notes_key() -> String:
	var versions:= _note_versions()
	return "patch_notes_" + (_note_text(String(versions[0])).md5_text().left(12) if not versions.is_empty() else "")


func _point_patch_notes() -> void:
	if _note_versions().is_empty() or RecruitData.guide_seen(_patch_notes_key()) or not is_inside_tree():
		return
	_open_patch_notes()


# 更新のお知らせを、画面の真ん中の板に出す（読むだけ。外か「閉じる」で閉じる）
func _open_patch_notes() -> void:
	RecruitData.see_guide(_patch_notes_key())
	if is_instance_valid(_notes_glow):
		_notes_glow.queue_free()
	var layer:= CanvasLayer.new()
	layer.name = "PatchNotesLayer"
	layer.layer = 60
	add_child(layer)
	var shade:= ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			layer.queue_free())
	layer.add_child(shade)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.12, 0.09, 0.98)
	style.border_color = Color(0.79, 0.64, 0.29)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	var view:= get_viewport().get_visible_rect().size
	panel.size = Vector2(minf(980, view.x - 40), view.y - 60)
	panel.position = (view - panel.size) / 2
	layer.add_child(panel)
	var column:= VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	# 版を選ぶ札（新しい順。いちばん新しい版を開いておく）
	var tabs:= HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 8)
	column.add_child(tabs)
	var scroll:= ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var versions:= _note_versions()
	var text:= UI.make_label(_note_text(String(versions[0])), 18)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_color_override("font_color", Color(0.95, 0.9, 0.78))
	scroll.add_child(text)
	var group:= ButtonGroup.new()
	for version in versions:
		var tab:= UI.make_button(String(version), hover_sound)
		tab.name = "Notes_" + String(version).replace(".", "_")
		tab.toggle_mode = true
		tab.button_group = group
		tab.button_pressed = version == versions[0]
		tab.custom_minimum_size = Vector2(110, 44)
		tab.add_theme_font_size_override("font_size", 18)
		var gold:= StyleBoxFlat.new()
		gold.bg_color = Color(0.52, 0.34, 0.11)
		gold.border_color = Color(0.96, 0.78, 0.36)
		gold.set_border_width_all(2)
		gold.set_corner_radius_all(6)
		tab.add_theme_stylebox_override("pressed", gold)
		tab.toggled.connect(func(on: bool):
			if on:
				text.text = _note_text(String(version))
				scroll.scroll_vertical = 0)
		tabs.add_child(tab)
	var close:= UI.make_button(L.t("ui.title.patch_notes_close"), hover_sound)
	close.name = "PatchNotesClose"
	close.custom_minimum_size = Vector2(220, 56)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(layer.queue_free)
	column.add_child(close)


# フォントの表記が長い言語では、表記がボタンに重ならないようメニュー全体を上へずらす
func _keep_menu_above_credit(row: Control, menu_grid: Control, credit: Control, title_label: Control) -> void:
	for i in 2:
		await get_tree().process_frame
	if not is_instance_valid(row) or not is_instance_valid(credit):
		return
	var overlap:= menu_grid.get_global_rect().end.y + 6.0 - credit.get_global_rect().position.y
	if overlap <= 0.0:
		return
	# まず題字とボタンの間の空きを詰める（空の副題の行と、すき間）
	var menu:= menu_grid.get_parent() as VBoxContainer
	var title_gap:= menu.get_node_or_null("TitleGap") as Label
	var gap:= menu.get_node_or_null("MenuGap") as Control
	var saved:= 0.0
	if gap != null and overlap > 0.0:
		saved += gap.size.y + menu.get_theme_constant("separation")
		gap.visible = false
	if title_gap != null and title_gap.text.strip_edges() == "" and overlap - saved > 0.0:
		saved += title_gap.size.y + menu.get_theme_constant("separation")
		title_gap.visible = false
	# 縮めた分の半分だけ下端が上がる（真ん中寄せのため）
	overlap -= saved / 2.0
	# 残りは全体を上げる。ただし題字が右上の名声の表示に届かない範囲で
	if is_instance_valid(fame_corner):
		overlap = minf(overlap, title_label.get_global_rect().position.y + saved / 2.0 - fame_corner.get_global_rect().end.y - 4.0)
	if overlap > 0.0:
		row.offset_bottom -= overlap * 2.0


func _make_menu_button(text: String, on_pressed: Callable) -> Button:
	var button:= UI.make_button(text, hover_sound)
	button.custom_minimum_size = MENU_BUTTON_SIZE
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	# 長い言葉（英語など）でもボタンの幅からはみ出さないよう、文字を小さくするか2行にする
	UI.fit_button(button, 20, 18, true)
	button.pressed.connect(on_pressed)
	return button


# 画面 1280×720 での場所（左：酒場と道の間の草地／右：行列の上の丘）
const LEFT_GUARD_RECT:= Rect2(178, 318, 210, 270)
const RIGHT_GUARD_RECT:= Rect2(960, 150, 230, 285)
# 置き方の見本：field（草地と丘）／beside（題字の左右）／none（出さない）
static var guard_style:= "sym_high"
const BESIDE_LEFT:= Rect2(300, 96, 170, 230)
# 左右対称の見本（左の場所。右は折り返し）
const GUARD_LAYOUTS:= {
	"sym_title": Rect2(305, 100, 170, 230),
	"sym_high": Rect2(205, 215, 180, 235),
	"sym_menu": Rect2(250, 330, 140, 190),
	"sym_wide": Rect2(215, 110, 200, 260),
}
const BESIDE_RIGHT:= Rect2(808, 90, 180, 240)


func _decoration_gap() -> Control:
	var gap:= Control.new()
	gap.custom_minimum_size = Vector2(250, 300)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


func _place_decoration(node: Control, rect: Rect2) -> void:
	if guard_style == "none":
		node.free()
		return
	if guard_style == "beside":
		rect = BESIDE_LEFT if rect == LEFT_GUARD_RECT else BESIDE_RIGHT
	elif GUARD_LAYOUTS.has(guard_style):
		# 左右対称：右は左を画面の真ん中で折り返した場所
		var left_rect: Rect2 = GUARD_LAYOUTS[guard_style]
		rect = left_rect if rect == LEFT_GUARD_RECT else Rect2(1280.0 - left_rect.end.x, left_rect.position.y, left_rect.size.x, left_rect.size.y)
	node.custom_minimum_size = Vector2.ZERO
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)
	# 画面の大きさに合わせて、1280×720 の比で置く
	node.anchor_left = rect.position.x / 1280.0
	node.anchor_top = rect.position.y / 720.0
	node.anchor_right = rect.end.x / 1280.0
	node.anchor_bottom = rect.end.y / 720.0
	node.offset_left = 0
	node.offset_top = 0
	node.offset_right = 0
	node.offset_bottom = 0


func _make_decoration(image_path: String) -> TextureRect:
	var picture:= TextureRect.new()
	picture.texture = load(image_path)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(250, 300)
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return picture



func _build_options() -> void:
	options_overlay = ColorRect.new()
	options_overlay.color = Color(0, 0, 0, 0.75)
	options_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	options_overlay.hide()
	add_child(options_overlay)

	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	options_overlay.add_child(center)

	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.17, 0.22)
	style.border_color = Color(0.6, 0.6, 0.7)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)


	var outer:= VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	panel.add_child(outer)
	outer.add_child(UI.make_label(L.t("ui.options.title"), 30))
	var box:= VBoxContainer.new()
	box.name = "Box"

	box.add_theme_constant_override("separation", 5)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll:= ScrollContainer.new()
	scroll.name = "Scroll"

	scroll.custom_minimum_size = Vector2(590, 545)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	scroll.add_child(box)


	OptionsMenu.add_language_row(box, hover_sound, _on_language_picked)

	var volume_row:= HBoxContainer.new()
	volume_row.add_theme_constant_override("separation", 16)
	box.add_child(volume_row)
	volume_row.add_child(_make_option_name(L.t("ui.options.sfx_volume")))
	volume_slider = HSlider.new()
	volume_slider.min_value = 0
	volume_slider.max_value = 100
	volume_slider.step = 5
	volume_slider.custom_minimum_size.x = 260
	volume_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	volume_slider.value_changed.connect(_on_volume_changed)
	volume_row.add_child(volume_slider)
	volume_value_label = UI.make_label("")
	volume_value_label.custom_minimum_size.x = 48
	volume_row.add_child(volume_value_label)

	var music_row:= HBoxContainer.new()
	music_row.add_theme_constant_override("separation", 16)
	box.add_child(music_row)
	music_row.add_child(_make_option_name(L.t("ui.options.music_volume")))
	music_slider = HSlider.new()
	music_slider.min_value = 0
	music_slider.max_value = 100
	music_slider.step = 5
	music_slider.custom_minimum_size.x = 260
	music_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	music_slider.value_changed.connect(_on_music_changed)
	music_row.add_child(music_slider)
	music_value_label = UI.make_label("")
	music_value_label.custom_minimum_size.x = 48
	music_row.add_child(music_value_label)


	var fast_row:= HBoxContainer.new()
	fast_row.add_theme_constant_override("separation", 16)
	box.add_child(fast_row)
	fast_row.add_child(_make_option_name(L.t("ui.options.fast")))
	fast_check = CheckButton.new()
	fast_check.toggled.connect(_on_fast_toggled)
	fast_row.add_child(fast_check)

	var card_fx_name:= UI.make_label(L.t("ui.options.card_fx"), 17)
	card_fx_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_fx_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fast_row.add_child(card_fx_name)
	card_fx_check = CheckButton.new()
	card_fx_check.name = "CardFxCheck"
	card_fx_check.toggled.connect(func(pressed: bool):
		Settings.card_fx = pressed
		Settings.apply())
	fast_row.add_child(card_fx_check)
	var shake_row:= HBoxContainer.new()
	shake_row.add_theme_constant_override("separation", 16)
	box.add_child(shake_row)
	shake_row.add_child(_make_option_name(L.t("ui.options.shake")))
	shake_check = CheckButton.new()
	shake_check.toggled.connect(_on_shake_toggled)
	shake_row.add_child(shake_check)

	var chatter_name:= UI.make_label(L.t("ui.options.battle_lines"), 17)
	chatter_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chatter_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	shake_row.add_child(chatter_name)
	shake_row.add_child(OptionsMenu.make_chatter_pick())

	var detail_row:= HBoxContainer.new()
	detail_row.add_theme_constant_override("separation", 16)
	box.add_child(detail_row)
	detail_row.add_child(_make_option_name(L.t("ui.options.card_detail")))
	detail_check = CheckButton.new()
	detail_check.toggled.connect(func(pressed: bool): Settings.card_detail = pressed)
	detail_row.add_child(detail_check)

	var notes_name:= UI.make_label(L.t("ui.options.card_terms"), 17)
	notes_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	detail_row.add_child(notes_name)
	var notes_check:= CheckButton.new()
	notes_check.name = "CardTermNotes"
	notes_check.set_pressed_no_signal(Settings.card_term_notes)
	notes_check.toggled.connect(func(pressed: bool): Settings.card_term_notes = pressed)
	detail_row.add_child(notes_check)

	var confirm_row:= HBoxContainer.new()
	confirm_row.add_theme_constant_override("separation", 16)
	box.add_child(confirm_row)
	confirm_row.add_child(_make_option_name(L.t("ui.options.confirm_end_turn")))
	var confirm_check:= CheckButton.new()
	confirm_check.set_pressed_no_signal(Settings.confirm_end_turn)
	confirm_check.toggled.connect(func(pressed: bool): Settings.confirm_end_turn = pressed)
	confirm_row.add_child(confirm_check)

	var intro_name:= UI.make_label(L.t("ui.options.boss_intro"), 17)
	intro_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	confirm_row.add_child(intro_name)
	var intro_check:= CheckButton.new()
	intro_check.name = "BossIntroAlways"
	intro_check.set_pressed_no_signal(Settings.boss_intro_always)
	intro_check.toggled.connect(func(pressed: bool): Settings.boss_intro_always = pressed)
	confirm_row.add_child(intro_check)

	var story_row:= HBoxContainer.new()
	story_row.add_theme_constant_override("separation", 16)
	box.add_child(story_row)
	story_row.add_child(_make_option_name(L.t("ui.options.skip_narration")))
	var story_check:= CheckButton.new()
	story_check.set_pressed_no_signal(Settings.skip_narration)
	story_check.toggled.connect(func(pressed: bool): Settings.skip_narration = pressed)
	story_row.add_child(story_check)

	var lines_row:= story_row
	var lines_name:= UI.make_label(L.t("ui.options.skip_merc_lines"), 17)
	lines_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lines_row.add_child(lines_name)
	var lines_check:= CheckButton.new()
	lines_check.name = "SkipMercLines"
	lines_check.set_pressed_no_signal(Settings.skip_merc_lines)
	lines_check.toggled.connect(func(pressed: bool): Settings.skip_merc_lines = pressed)
	lines_row.add_child(lines_check)

	var fullscreen_row:= HBoxContainer.new()
	fullscreen_row.add_theme_constant_override("separation", 16)
	box.add_child(fullscreen_row)
	fullscreen_row.add_child(_make_option_name(L.t("ui.options.fullscreen")))
	fullscreen_check = CheckButton.new()
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	fullscreen_row.add_child(fullscreen_check)

	if OS.has_feature("web"):
		fullscreen_row.get_child(0).visible = false
		fullscreen_check.visible = false

	var tip_name:= UI.make_label(L.t("ui.options.tip_mode"), 17)
	tip_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fullscreen_row.add_child(tip_name)
	fullscreen_row.add_child(OptionsMenu.make_tip_pick())

	OptionsMenu.add_title_font_row(box, hover_sound)

	OptionsMenu.add_guide_rows(box, self, hover_sound)



	if Dev.available():
		var dev_row:= HBoxContainer.new()
		dev_row.name = "DevRow"
		dev_row.add_theme_constant_override("separation", 12)
		box.add_child(dev_row)
		dev_row.add_child(_make_option_name(L.t("dev.option")))
		var dev_check:= CheckButton.new()
		dev_check.name = "DevMode"
		dev_check.tooltip_text = L.t("dev.option_tip")
		dev_check.set_pressed_no_signal(Settings.dev_mode)
		dev_check.toggled.connect(_on_dev_toggled.bind(dev_check))
		dev_row.add_child(dev_check)
		var unlock_button:= UI.make_button(L.t("ui.options.dev_unlock"), hover_sound)
		unlock_button.add_theme_font_size_override("font_size", UI.fs(14))
		unlock_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		unlock_button.pressed.connect(func():
			Records.unlock_everything()
			unlock_button.text = L.t("ui.options.dev_unlocked"))
		dev_row.add_child(unlock_button)

	var more_button:= UI.make_button(L.t("ui.options.more"), hover_sound)
	more_button.add_theme_font_size_override("font_size", UI.fs(16))
	more_button.pressed.connect(open_more_options)
	box.add_child(more_button)

	erase_button = UI.make_button(L.t("ui.options.erase"), hover_sound)
	erase_button.add_theme_font_size_override("font_size", UI.fs(16))
	erase_button.pressed.connect(_on_erase_pressed)
	box.add_child(erase_button)
	var close_button:= UI.make_button(L.t("ui.options.close"), hover_sound)
	close_button.custom_minimum_size = Vector2(200, 52)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.pressed.connect(_on_options_closed)
	outer.add_child(close_button)



static func title_lines() -> PackedStringArray:
	var whole:= L.t("game.title")
	for mark in ["、", ":"]:
		var at:= whole.find(mark)
		if at > 0 and at < whole.length() - 1:
			return PackedStringArray([whole.substr(0, at + 1), whole.substr(at + 1).strip_edges()])
	return PackedStringArray([whole])



func _boot_lang_pack() -> void:
	var code:= L.lang
	var cover:= LangPack.make_cover(self, "Loading...")
	var ok: bool = not LangPack.failed.has(code) and await LangPack.ensure(code, self)
	if not is_inside_tree():
		return
	cover.queue_free()
	if not ok:
		# 読み込めなかったら英語で始める（選んだ言葉は覚えたまま。次の起動でまた試す）。
		L.set_lang("en", get_tree())
		Settings.language = code
	get_tree().reload_current_scene()


func _on_language_picked(code: String) -> void:
	if code == L.lang:
		return
	if not await LangPack.ensure_with_cover(code, self):
		return
	L.set_lang(code, get_tree())
	Settings.save()
	reopen_options = true
	get_tree().reload_current_scene()



var version_clicks:= 0
var version_click_at:= 0
const VERSION_CLICKS:= 5
const VERSION_CLICK_GAP_MS:= 1200


func _on_version_input(event: InputEvent, label: Label) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	label.accept_event()
	# 1秒以内の間隔で 5回押すと、管理者モードが切り替わる（Admin が画面を作り直す）。
	# 管理者モードは開発者モードと同じ（Admin.set_on が開発者モードも切り替える）。
	Admin.tap_version(get_tree())


func _flash_dev_note(text: String) -> void:
	var note:= UI.make_label(text, 18)
	note.name = "DevNote"
	note.add_theme_color_override("font_color", Dev.MARK_COLOR)
	note.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	note.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	note.offset_right = -12
	note.offset_bottom = -32
	note.z_index = 100
	add_child(note)
	var tween:= note.create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(note, "modulate:a", 0.0, 0.6)
	tween.tween_callback(note.queue_free)


func _ask_dev_on(done: Callable, cancelled: Callable) -> void:
	var ask:= ConfirmationDialog.new()
	ask.name = "DevConfirm"
	ask.title = L.t("dev.option")
	ask.dialog_text = L.t("dev.confirm")
	ask.ok_button_text = L.t("dev.confirm_ok")
	ask.cancel_button_text = L.t("dev.confirm_cancel")
	ask.confirmed.connect(func():
		Dev.set_mode(true)
		done.call()
		ask.queue_free())
	ask.canceled.connect(func():
		cancelled.call()
		ask.queue_free())
	add_child(ask)
	ask.popup_centered()


# 開発者モード（＝管理者モード）を切り替えたら、タイトル画面を作り直して見た目を合わせる
func _rebuild_for_admin() -> void:
	get_tree().change_scene_to_file.call_deferred(UI.TITLE_SCENE)


func _on_dev_toggled(pressed: bool, check: CheckButton) -> void:
	if not pressed:
		Dev.set_mode(false)
		_rebuild_for_admin()
		return
	var ask:= ConfirmationDialog.new()
	ask.name = "DevConfirm"
	ask.title = L.t("dev.option")
	ask.dialog_text = L.t("dev.confirm")
	ask.ok_button_text = L.t("dev.confirm_ok")
	ask.cancel_button_text = L.t("dev.confirm_cancel")
	ask.confirmed.connect(func():
		Dev.set_mode(true)
		_rebuild_for_admin()
		ask.queue_free())
	ask.canceled.connect(func():
		check.set_pressed_no_signal(false)
		ask.queue_free())
	add_child(ask)
	ask.popup_centered()


func _make_option_name(text: String) -> Label:
	var label:= UI.make_label(text)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.custom_minimum_size.x = 190
	return label
