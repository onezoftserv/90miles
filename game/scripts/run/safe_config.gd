class_name SafeConfig
extends RefCounted
## lo-guardado, guardado-entero: reads and writes a ConfigFile that must outlive a crash, a power cut
## and a full disk (the profile, the settings).
## A save is written beside the file (`<path>.tmp`), read back, and only then put in its place, with a
## mark at its start and its end: a file cut short reads as cut, never as a shorter whole one. The file
## before it is moved, not copied, to `<path>.bak`; the one this launch found goes to `<path>.sesion`.
## Moving matters: Godot can't make the system write to the disk now, so whatever was written in the last
## seconds can be lost with the power, and a file from the session before was written long ago.
## A file that can't be read, or that `reads` refuses (one of a newer version), is never written over: it
## is set aside as `<path>.aparte`. Deleting the file itself still starts afresh.
## dos-ventanas: two copies of the game open on one computer share these files. `hold` and `let_go` stand
## round reading the file again and saving it, one copy at a time; `stamp` tells whether another saved it
## since; `merged` puts together what each changed.

const TMP: String = ".tmp"
const BACKUP: String = ".bak"
const SESSION: String = ".sesion"
const ASIDE: String = ".aparte"
## Every name a save can leave beside the file, and the file's own.
const ALL_ENDS: Array[String] = ["", TMP, BACKUP, SESSION, ASIDE]
## The marks: the first section, with the save's number, and the last one. A file of an older build has
## neither and reads as it always did.
const HEAD_SECTION: String = "archivo"
const TAIL_SECTION: String = "fin"
## The folder that stands while a copy of the game saves (making a folder is one step on every system).
const LOCK: String = ".turno"
## A save takes a millisecond: a turn not over after this long was left by a game that died in it.
const LOCK_WAIT_MS: int = 300
const LOCK_STEP_MS: int = 3

## The files already saved since the game was started. guardar-sin-tirones: a run is saved on a thread, so it is
## read and written under `_saved_lock`.
static var _saved: Dictionary[String, bool] = {}
static var _saved_lock := Mutex.new()


## The config at `path`; when it can't be read, or a save was cut short before it took its place, the
## newest whole copy beside it. Null when none holds.
## `reads`: whether a config read whole is one this build can use.
static func open(path: String, reads: Callable) -> ConfigFile:
	var found: ConfigFile = null
	if FileAccess.file_exists(path):
		found = _read(path, reads)
	elif not FileAccess.file_exists(path + TMP):
		return null
	if found == null:
		var newest: int = -1
		for end: String in [TMP, BACKUP, SESSION]:
			var copy := _read(path + end, reads)
			if copy != null and _number(copy) > newest:
				found = copy
				newest = _number(copy)
	return _unmarked(found)


## Saves `config` at `path`. The file that was there is kept beside it if it can be read, and set aside
## if not. When anything fails (a full disk), what was there can still be read.
## `writer`: who saves, for `stamp`.
static func save(config: ConfigFile, path: String, reads: Callable, writer: String = "") -> Error:
	return save_text(config.encode_to_text(), path, reads, writer)


## guardar-sin-tirones: the same, from a config already made text (`ConfigFile.encode_to_text`). It touches nothing
## but the files, so it may run on a thread; `reads` must be a static function.
static func save_text(body: String, path: String, reads: Callable, writer: String = "") -> Error:
	var there := _read(path, reads)
	var number: int = 0
	for copy: ConfigFile in [there, _read(path + BACKUP, reads), _read(path + SESSION, reads)]:
		if copy != null:
			number = maxi(number, _number(copy))
	var text: String = "[%s]\n\nnumber=%d\nwriter=%s\n\n%s\n[%s]\n\nwhole=true\n" % [HEAD_SECTION, number + 1, var_to_str(writer), body, TAIL_SECTION]
	var written: Error = _write(path + TMP, text)
	if written != OK:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(_whole(path + TMP))
		return written
	_saved_lock.lock()
	var again: bool = _saved.has(path)
	_saved[path] = true
	_saved_lock.unlock()
	if there != null:
		DirAccess.rename_absolute(_whole(path), _whole(path + (BACKUP if again else SESSION)))
	elif _length(path) > 0:
		DirAccess.copy_absolute(_whole(path), _whole(path + ASIDE))
	return DirAccess.rename_absolute(_whole(path + TMP), _whole(path))


## Waits for this copy's turn at `path`. Always followed by `let_go`.
static func hold(path: String) -> void:
	var waited: int = 0
	while DirAccess.make_dir_absolute(_whole(path + LOCK)) == ERR_ALREADY_EXISTS and waited < LOCK_WAIT_MS:
		OS.delay_msec(LOCK_STEP_MS)
		waited += LOCK_STEP_MS


static func let_go(path: String) -> void:
	DirAccess.remove_absolute(_whole(path + LOCK))


## Which save the file at `path` is: its number and who wrote it; "" when it is missing or broken.
static func stamp(path: String, reads: Callable) -> String:
	var there := _read(path, reads)
	return "" if there == null else "%d %s" % [_number(there), there.get_value(HEAD_SECTION, "writer", "")]


## The file at `path` itself, never a copy beside it; null when it is missing or broken.
static func current(path: String, reads: Callable) -> ConfigFile:
	return _unmarked(_read(path, reads))


## `mine` with what `theirs` changed since `base`, the file as this copy last had it: a value this copy did
## not touch is theirs, one it did is its own.
static func merged(mine: ConfigFile, base: ConfigFile, theirs: ConfigFile) -> ConfigFile:
	var out := ConfigFile.new()
	for section: String in mine.get_sections():
		for key: String in mine.get_section_keys(section):
			var value: Variant = mine.get_value(section, key)
			if base.has_section_key(section, key) and base.get_value(section, key) == value:
				if not theirs.has_section_key(section, key):
					continue
				value = theirs.get_value(section, key)
			out.set_value(section, key, value)
	for section: String in theirs.get_sections():
		for key: String in theirs.get_section_keys(section):
			if not mine.has_section_key(section, key) and not base.has_section_key(section, key):
				out.set_value(section, key, theirs.get_value(section, key))
	return out


## Puts into `into` what `from` holds and this build does not know, so an older build's save keeps what a
## newer one wrote. In the `own` sections a missing key is one this build left out, and stays out.
static func keep_unknown(from: ConfigFile, into: ConfigFile, own: Array[String]) -> void:
	if from == null:
		return
	for section: String in from.get_sections():
		if own.has(section):
			continue
		for key: String in from.get_section_keys(section):
			if not into.has_section_key(section, key):
				into.set_value(section, key, from.get_value(section, key))


# A full disk is not an error to Godot's own ConfigFile.save: the file is read back.
static func _write(path: String, text: String) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(text)
	file.close()
	return OK if FileAccess.get_file_as_bytes(path) == text.to_utf8_buffer() else ERR_FILE_CANT_WRITE


static func _read(path: String, reads: Callable) -> ConfigFile:
	if _length(path) == 0:
		return null
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return null
	if config.has_section(HEAD_SECTION) and not config.has_section_key(TAIL_SECTION, "whole"):
		return null
	return config if reads.call(config) else null


static func _number(config: ConfigFile) -> int:
	var number: Variant = config.get_value(HEAD_SECTION, "number", 0)
	return maxi(number, 0) if number is int else 0


static func _unmarked(config: ConfigFile) -> ConfigFile:
	if config != null:
		for section: String in [HEAD_SECTION, TAIL_SECTION]:
			if config.has_section(section):
				config.erase_section(section)
	return config


static func _length(path: String) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var file := FileAccess.open(path, FileAccess.READ)
	return file.get_length() if file != null else 0


static func _whole(path: String) -> String:
	return ProjectSettings.globalize_path(path)
