extends SceneTree

# ブラウザ版の追加の塊（韓国語・中国語の字と文章）を作る。
#   godot --headless --path . -s tools/build_lang_packs.gd -- build/web
# 書き出し先に lang_ko.pck・lang_zh.pck を作り、塊の印を res://lang_packs.cfg に書く。
# 本体の書き出しは、このあとに行う（印の表を本体に入れるため）。
# 本体からは lang/ko/*・lang/zh/*・fonts/notosanskr/*・fonts/notosanssc/* を外しておく
# （export_presets.cfg の exclude_filter）。

const PACKS:= {
	"ko": { "file": "lang_ko.pck", "folder": "res://lang/ko", "font": "res://fonts/notosanskr/NotoSansKR-Hangul.ttf" },
	"zh": { "file": "lang_zh.pck", "folder": "res://lang/zh", "font": "res://fonts/notosanssc/NotoSansSC-Subset.ttf" },
}


func _initialize() -> void:
	var args:= OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else "build/web"
	if not out_dir.is_absolute_path():
		out_dir = ProjectSettings.globalize_path("res://").path_join(out_dir)
	var stamps:= ConfigFile.new()
	for code in PACKS:
		var info: Dictionary = PACKS[code]
		var files:= {}
		for name in DirAccess.get_files_at(info["folder"]):
			if name.get_extension() == "csv":
				files[info["folder"].path_join(name)] = info["folder"].path_join(name)
		var import_path: String = info["font"] + ".import"
		var import_cfg:= ConfigFile.new()
		if import_cfg.load(import_path) != OK:
			push_error("字の取り込み情報が無い: " + import_path)
			quit(1)
			return
		var imported: String = import_cfg.get_value("remap", "path", "")
		files[import_path] = import_path
		files[imported] = imported
		var pack_path:= out_dir.path_join(info["file"])
		var packer:= PCKPacker.new()
		packer.pck_start(pack_path)
		var keys:= files.keys()
		keys.sort()
		var hashing:= HashingContext.new()
		hashing.start(HashingContext.HASH_MD5)
		for target in keys:
			packer.add_file(target, ProjectSettings.globalize_path(files[target]))
			hashing.update(target.to_utf8_buffer())
			hashing.update(FileAccess.get_file_as_bytes(files[target]))
		packer.flush()
		var stamp:= hashing.finish().hex_encode().left(10)
		stamps.set_value("stamps", code, stamp)
		print("%s: %d files, %.2f MB, stamp %s" % [info["file"], keys.size(), FileAccess.get_file_as_bytes(pack_path).size() / 1048576.0, stamp])
	stamps.save("res://lang_packs.cfg")
	quit()
