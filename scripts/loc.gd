class_name L
extends RefCounted















static var table_dir:= "res://lang"

const LANGS:= ["ja", "en", "ko", "zh"]

const SOURCE:= "ja"



const ENGLISH_ENABLED:= true

static var english_override:= -1

static var wanted:= SOURCE

static var lang:= SOURCE

static var unknown:= {}

static var _translations:= {}

static var _cells:= {}

static var _file_of:= {}

static var duplicates: PackedStringArray = []
static var _loaded:= false




const TOUCH_DROP_HINTS:= ["（F1）", "（Tab）", "（L キー）", "（Esc でも）", "（Ctrl＋Z）"]


static func t(key: String, args: Dictionary = {}) -> String:

	if key == "":
		return ""
	_ensure()
	var text:= _message(lang, key)
	if text == "" and lang != SOURCE and lang != "en":
		text = _message("en", key)
	if text == "" and lang != SOURCE:
		text = _message(SOURCE, key)
	if text == "":
		unknown[key] = true
		text = key

	if text.contains("（") and Settings.touch_mode():
		for hint in TOUCH_DROP_HINTS:
			text = text.replace(hint, "")
	if not args.is_empty():
		text = text.format(args)
	return said(text) if RuleText.is_rule(key) else text


# 効果の文は、どの画面でも同じ書き方で出す
const RuleText:= preload("res://scripts/rule_text.gd")
static var _said:= {}


static func said(text: String) -> String:
	var at:= lang + text
	if not _said.has(at):
		if _said.size() > 6000:
			_said.clear()
		_said[at] = RuleText.say(text, lang)
	return _said[at]



static func shown(value) -> String:
	var text:= str(value)
	return t(text) if text != "" and has(text) else text



static func tn(key: String, n: int, args: Dictionary = {}) -> String:
	var all:= args.duplicate()
	all["n"] = n
	var form:= plural_suffix(lang, n)
	if form != "" and has(key + form):
		return t(key + form, all)
	return t(key, all)



static func plural_suffix(code: String, n: int) -> String:
	if code == "en" and n != 1:
		return ".plural"
	return ""



static func has(key: String) -> bool:
	_ensure()
	return _file_of.has(key)



static func text_in(code: String, key: String) -> String:
	_ensure()
	return _message(code, key)



static func keys() -> Array:
	_ensure()
	return _file_of.keys()



static func empty_keys(code: String) -> PackedStringArray:
	_ensure()
	var found: PackedStringArray = []
	var cells: Dictionary = _cells.get(code, {})
	for key in _file_of:
		if str(cells.get(key, "")) == "":
			found.append(key)
	return found



static func set_lang(code: String, tree: SceneTree = null) -> void:
	_ensure()
	if not code in LANGS:
		code = SOURCE
	wanted = code

	Settings.language = code
	if code != SOURCE and not english_enabled():
		code = SOURCE
	lang = code
	TranslationServer.set_locale(code)
	UI.apply_lang_font()
	UI.refresh_title_fonts(tree)
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_title(t("game.title"))



static func english_enabled() -> bool:
	if english_override >= 0:
		return english_override == 1
	return ENGLISH_ENABLED



static func os_lang() -> String:
	var code:= OS.get_locale_language()
	if code in LANGS:
		return code
	return "en"


# 単語の間を空白で区切る言葉か（英語・韓国語）。日本語と中国語は空白を入れない。
static func spaced() -> bool:
	return lang != SOURCE and lang != "zh"




static func reload_tables() -> void:
	for code in _translations:
		TranslationServer.remove_translation(_translations[code])
	_translations.clear()
	_cells.clear()
	_file_of.clear()
	duplicates.clear()
	unknown.clear()
	_loaded = false
	_ensure()



static func files() -> PackedStringArray:
	var found: PackedStringArray = []
	for file_name in DirAccess.get_files_at(table_dir):
		if file_name.get_extension() == "csv":
			found.append(table_dir.path_join(file_name))
	found.sort()
	# 訳だけの表（lang/<言葉>/*.csv。列は key と その言葉）。元の表のあとに読む。
	var extra: PackedStringArray = []
	for code in LANGS:
		var folder:= table_dir.path_join(code)
		if not DirAccess.dir_exists_absolute(folder):
			continue
		for file_name in DirAccess.get_files_at(folder):
			if file_name.get_extension() == "csv":
				extra.append(folder.path_join(file_name))
	extra.sort()
	found.append_array(extra)
	return found


static func _message(code: String, key: String) -> String:
	var tr: Translation = _translations.get(code)
	if tr == null:
		return ""
	return String(tr.get_message(key))


static func _ensure() -> void:
	if _loaded:
		return
	_loaded = true
	for code in LANGS:
		_cells[code] = {}
	for path in files():
		_read_table(path)
	for code in LANGS:
		var tr:= Translation.new()
		tr.locale = code
		var cells: Dictionary = _cells[code]
		for key in cells:
			if str(cells[key]) != "":
				tr.add_message(key, cells[key])
		_translations[code] = tr
		TranslationServer.add_translation(tr)
	TranslationServer.set_locale(lang)


static func _read_table(path: String) -> void:
	var file:= FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("言語の表が開けない: " + path)
		return
	var head:= file.get_csv_line()
	var columns:= {}
	for i in head.size():
		columns[head[i].strip_edges()] = i
	while not file.eof_reached():
		var row:= file.get_csv_line()
		if row.is_empty():
			continue
		var key:= row[0].strip_edges()

		if key == "" or key.begins_with("#"):
			continue
		# 訳だけの表は、その言葉の欄だけを埋める（元の日本語や、どの表の言葉かは変えない）。
		if not columns.has(SOURCE):
			for code in LANGS:
				if columns.has(code) and columns[code] < row.size() and row[columns[code]] != "":
					_cells[code][key] = row[columns[code]].replace("\\n", "\n")
			continue
		if _file_of.has(key):
			duplicates.append("%s（%s・%s）" % [key, _file_of[key].get_file(), path.get_file()])
		_file_of[key] = path
		for code in LANGS:
			var text:= ""
			if columns.has(code) and columns[code] < row.size():
				text = row[columns[code]].replace("\\n", "\n")
			_cells[code][key] = text
