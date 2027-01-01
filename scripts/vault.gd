class_name Vault
extends RefCounted








static var generations_enabled:= true



static func write(path: String, value, generations: int = 0) -> bool:
	# ブラウザ版：別のタブで開かれて止まったタブからは書かない。番号を進めて、控えにも残す
	if WebKeep.stopped:
		return false
	WebKeep.stamp(path, value)
	return put(path, value, generations)


static func put(path: String, value, generations: int = 0) -> bool:
	var temp:= path + ".tmp"
	var file:= FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_var(value)
	file.close()
	if FileAccess.file_exists(path):
		if generations > 0 and generations_enabled:

			for n in range(generations, 1, -1):
				if FileAccess.file_exists(_bak(path, n - 1)):
					_move(_bak(path, n - 1), _bak(path, n))
			_move(path, _bak(path, 1))
		else:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return _move(temp, path)



static func read(path: String):
	if not FileAccess.file_exists(path):
		return null
	var file:= FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() == 0:
		return null
	return file.get_var()



static func fallbacks(path: String) -> Array:
	var found:= []
	for candidate in [path + ".tmp", _bak(path, 1), _bak(path, 2), _bak(path, 3)]:
		if FileAccess.file_exists(candidate):
			found.append(candidate)
	found.append_array(dated(path))
	return found




static func load_first(path: String, valid: Callable) -> Dictionary:
	var result:= { "value": null, "source": "", "broken": false, "kept": "" }
	var main = read(path)
	if main != null and valid.call(main):
		result["value"] = main
		result["source"] = path
		return result
	if FileAccess.file_exists(path):

		result["broken"] = true
		result["kept"] = "%s.broken_%s" % [path, stamp()]
		_move(path, result["kept"])
	for candidate in fallbacks(path):
		var loaded = read(candidate)
		if loaded != null and valid.call(loaded):
			result["value"] = loaded
			result["source"] = candidate
			return result
	return result



static func keep_dated(path: String, keep: int = 5) -> String:
	if not FileAccess.file_exists(path) or not generations_enabled:
		return ""

	_serial += 1
	var target:= "%s_run_%s_%04d.dat" % [path.get_basename(), stamp(), _serial]
	DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(target))
	var all:= dated(path)
	for old in all.slice(keep):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(old))
	return target


static var _serial:= 0



static func keep_named(path: String, tag: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var target:= "%s_%s.dat" % [path.get_basename(), tag]
	DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(target))
	return target



static func dated(path: String) -> Array:
	var folder:= path.get_base_dir()
	var prefix:= path.get_file().get_basename() + "_run_"
	var found:= []
	for file_name in DirAccess.get_files_at(folder):
		if file_name.begins_with(prefix) and file_name.ends_with(".dat"):
			found.append(folder.path_join(file_name))
	found.sort()
	found.reverse()
	return found



static func remove_backups(path: String) -> void:
	for candidate in [path + ".tmp", _bak(path, 1), _bak(path, 2), _bak(path, 3)]:
		if FileAccess.file_exists(candidate):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(candidate))



static func stamp() -> String:
	var now:= Time.get_datetime_dict_from_system()
	return "%04d%02d%02d_%02d%02d%02d" % [now["year"], now["month"], now["day"], now["hour"], now["minute"], now["second"]]



static func when (backup_path: String) -> String:
	var digits:= backup_path.get_file().get_basename().get_slice("_run_", 1)
	if digits.length() >= 13:
		return "%s/%s/%s %s:%s" % [digits.substr(0, 4), digits.substr(4, 2), digits.substr(6, 2), digits.substr(9, 2), digits.substr(11, 2)]
	return backup_path.get_file()


static func _bak(path: String, number: int) -> String:
	return "%s.bak%d" % [path, number]



static func _move(from: String, to: String) -> bool:
	if FileAccess.file_exists(to):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(to))
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(from), ProjectSettings.globalize_path(to)) == OK
