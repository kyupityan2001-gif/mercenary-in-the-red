extends SceneTree
# Usage: godot --headless --path <exported_dir> -s convert_assets.gd -- <out_dir>
# Loads every imported resource through its .import remap and writes a source file.

var out_dir := ""
var report := {}

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0]
	ProjectSettings.save_custom(out_dir.path_join("project.godot"))
	_walk("res://")
	print("REPORT ", JSON.stringify(report))
	quit()

func _count(k: String) -> void:
	report[k] = report.get(k, 0) + 1

func _walk(dir: String) -> void:
	for d in DirAccess.get_directories_at(dir):
		if d.begins_with("."):
			continue
		_walk(dir.path_join(d))
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".import"):
			_convert(dir.path_join(f.trim_suffix(".import")))

func _convert(src: String) -> void:
	var dest := out_dir.path_join(src.trim_prefix("res://"))
	DirAccess.make_dir_recursive_absolute(dest.get_base_dir())
	var res = ResourceLoader.load(src)
	if res == null:
		_count("fail_load")
		printerr("FAIL load ", src)
		return
	var ext := src.get_extension().to_lower()
	var err := OK
	if res is Texture2D:
		var img: Image = res.get_image()
		if img == null:
			_count("fail_img"); printerr("FAIL img ", src); return
		if img.is_compressed():
			img.decompress()
		match ext:
			"jpg", "jpeg": err = img.save_jpg(dest, 0.95)
			"webp": err = img.save_webp(dest)
			_:
				if ext != "png":
					dest = dest.get_basename() + ".png"
				err = img.save_png(dest)
		_count("texture")
	elif res is AudioStreamWAV:
		if ext != "wav":
			dest = dest.get_basename() + ".wav"
		err = res.save_to_wav(dest)
		_count("wav")
	elif res is AudioStreamOggVorbis:
		# Dump packets; a Python helper rebuilds the Ogg container.
		var seq: OggPacketSequence = res.packet_sequence
		var f := FileAccess.open(dest + ".packets", FileAccess.WRITE)
		var pages: Array = seq.packet_data
		var gran: PackedInt64Array = seq.granule_positions
		f.store_32(pages.size())
		for i in pages.size():
			var page: Array = pages[i]
			f.store_64(gran[i])
			f.store_32(page.size())
			for pkt in page:
				var b: PackedByteArray = pkt
				f.store_32(b.size())
				f.store_buffer(b)
		f.close()
		var meta := FileAccess.open(dest + ".meta.json", FileAccess.WRITE)
		meta.store_string(JSON.stringify({"loop": res.loop, "loop_offset": res.loop_offset, "bpm": res.bpm, "beat_count": res.beat_count, "bar_beats": res.bar_beats}))
		meta.close()
		_count("ogg")
	elif res is FontFile:
		var fa := FileAccess.open(dest, FileAccess.WRITE)
		fa.store_buffer(res.data)
		fa.close()
		_count("font")
	else:
		_count("other_" + res.get_class())
		printerr("OTHER ", src, " ", res.get_class())
		return
	if err != OK:
		_count("fail_save")
		printerr("FAIL save ", src, " ", err)
