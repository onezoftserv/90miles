class_name SafeConfig
extends RefCounted
## lo-guardado: reads and writes a ConfigFile that must outlive a crash (the profile, the settings).
## A save is written whole beside the file (`<path>.tmp`) and then put in its place, and the file
## before it is kept as `<path>.bak`, so a write cut short loses nothing. A file that can't be read, or
## that `reads` refuses (one of a newer version), is never written over: it is set aside as
## `<path>.aparte`. Deleting the file itself still starts afresh.

const TMP: String = ".tmp"
const BACKUP: String = ".bak"
const ASIDE: String = ".aparte"


## The config at `path`: the file itself; the last save's own copy when that save was cut short before
## it took its place; the copy before it when the file is there and can't be read. Null when none holds.
## `reads`: whether a config read whole is one this build can use.
static func open(path: String, reads: Callable) -> ConfigFile:
	if not FileAccess.file_exists(path):
		return _read(path + TMP, reads)
	var found := _read(path, reads)
	return found if found != null else _read(path + BACKUP, reads)


## Saves `config` at `path`. The file that was there is kept as the backup if it can be read, and set
## aside if not. When anything fails the file that was there is still there.
static func save(config: ConfigFile, path: String, reads: Callable) -> Error:
	var saved: Error = config.save(path + TMP)
	if saved != OK:
		return saved
	if FileAccess.file_exists(path):
		if _read(path, reads) != null:
			DirAccess.copy_absolute(_whole(path), _whole(path + BACKUP))
		elif _length(path) > 0:
			DirAccess.copy_absolute(_whole(path), _whole(path + ASIDE))
	return DirAccess.rename_absolute(_whole(path + TMP), _whole(path))


static func _read(path: String, reads: Callable) -> ConfigFile:
	if _length(path) == 0:
		return null
	var config := ConfigFile.new()
	if config.load(path) != OK or not reads.call(config):
		return null
	return config


static func _length(path: String) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var file := FileAccess.open(path, FileAccess.READ)
	return file.get_length() if file != null else 0


static func _whole(path: String) -> String:
	return ProjectSettings.globalize_path(path)
