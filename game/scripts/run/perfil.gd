class_name Perfil
extends RefCounted
## The player's profile across runs (la-travesia "Runs talk to each other"): a tiny versioned file,
## `user://perfil.cfg`, that keeps the last libreta line of the last finished run, in both languages,
## so the next run's sandbar can show it. It never holds a name. A missing file, a broken one or one
## of a newer version reads as an empty profile. Tests pass their own path, never the real file.

const DEFAULT_PATH: String = "user://perfil.cfg"
const FILE_NAME: String = "perfil.cfg"
const VERSION: int = 1
const META: String = "perfil"
const SECTION: String = "libreta"

var path: String
## The last line of the last finished run; empty before any run has ended with a line.
var last_line_es: String = ""
var last_line_en: String = ""


func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path


## The profile file that sits beside the settings file at `settings_path`, so a shell given a
## scratch settings path (every test) never touches the real profile.
static func path_beside(settings_path: String) -> String:
	return settings_path.get_base_dir().path_join(FILE_NAME)


static func load_from(file_path: String = DEFAULT_PATH) -> Perfil:
	var made := Perfil.new(file_path)
	var config := ConfigFile.new()
	if config.load(file_path) != OK:
		return made
	var version: Variant = config.get_value(META, "version", 0)
	if not version is int or version < 1 or version > VERSION:
		return made
	var es: Variant = config.get_value(SECTION, "last_line_es", "")
	var en: Variant = config.get_value(SECTION, "last_line_en", "")
	made.last_line_es = es if es is String else ""
	made.last_line_en = en if en is String else ""
	return made


func has_line() -> bool:
	return not last_line_es.is_empty()


## Keeps `es` and `en` as the last run's line and saves. An empty line changes nothing: a run that
## wrote no line leaves the one before it.
func keep_line(es: String, en: String) -> bool:
	if es.is_empty():
		return false
	last_line_es = es
	last_line_en = en
	return save()


func save() -> bool:
	var config := ConfigFile.new()
	config.set_value(META, "version", VERSION)
	config.set_value(SECTION, "last_line_es", last_line_es)
	config.set_value(SECTION, "last_line_en", last_line_en)
	return config.save(path) == OK
