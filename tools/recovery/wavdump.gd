extends SceneTree
# Dump raw AudioStreamWAV data for every .wav import into out_dir/<path>.qoa + meta json
func _init():
	var out = OS.get_cmdline_user_args()[0]
	_walk("res://", out)
	quit()
func _walk(dir, out):
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with("."): _walk(dir.path_join(d), out)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".wav.import"):
			var src = dir.path_join(f.trim_suffix(".import"))
			var r: AudioStreamWAV = load(src)
			var dest = out.path_join(src.trim_prefix("res://"))
			DirAccess.make_dir_recursive_absolute(dest.get_base_dir())
			var fa = FileAccess.open(dest + ".raw", FileAccess.WRITE); fa.store_buffer(r.data); fa.close()
			var m = FileAccess.open(dest + ".meta.json", FileAccess.WRITE)
			m.store_string(JSON.stringify({"format": r.format, "mix_rate": r.mix_rate, "stereo": r.stereo, "loop_mode": r.loop_mode, "loop_begin": r.loop_begin, "loop_end": r.loop_end}))
			m.close()
