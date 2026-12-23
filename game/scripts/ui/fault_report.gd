class_name FaultReport
extends RefCounted
## contar-un-fallo: the text a player sends when something broke, made from the game's own log (RunTrail
## writes in it what we need) and nothing else. It holds no player's name, no internet address, no id and
## no user of the computer, whoever wrote the line they were in. The game never sends it: ReportScreen
## copies it or saves it as a file.

const HEADING: String = "90 MILLAS %s, FALLO"
const ASKS: String = "¿Qué estabas haciendo cuando pasó? Cuando lo mandes, escríbelo aquí:"
const BEFORE: String = "LA ÚLTIMA VEZ QUE EL JUEGO SE CERRÓ DE GOLPE"
const NOW: String = "ESTA VEZ"
## lo-que-quedaba-suelto: whoever played, closed the game and read later where to tell a fault.
const PLAYED: String = "LA ÚLTIMA VEZ QUE JUGASTE"
const LEFT_OUT: String = "(aquí van %d líneas más)"
const NO_LOG: String = "(no hay registro)"
## The run left halfway, in the file only.
const RUN: String = "EL VIAJE A MEDIAS"

## How many entries of each log are kept: its first ones and its last. An entry is a line and those
## indented under it.
const FIRST: int = 12
const LAST: int = 110
## The whole text is no longer than this: itch.io takes 20480 letters a comment, its own marks and the
## player's words included.
const LONGEST: int = 16000
## An entry's line longer than this is cut. The trail's own are never near it.
const LONGEST_LINE: int = 1000
## A log can grow without end while an error repeats: only its two ends are read.
const READ_HEAD: int = 16 * 1024
const READ_TAIL: int = 256 * 1024
const FOLDER: String = "fallos"
const FILE_NAME: String = "90-millas-fallo-%s.txt"
## A name shorter than this is left: it would break every word that holds it, and it tells nobody anything.
const SHORTEST_NAME: int = 3
const NAME_MARK: String = "(nombre)"
const ADDRESS_MARK: String = "(IP)"
const USER_MARK: String = "(usuario)"
const NEWLINE: int = 10


## Where Godot keeps the logs.
static func folder() -> String:
	return String(ProjectSettings.get_setting("debug/file_logging/log_path", "user://logs/godot.log")).get_base_dir()


## The log of this session, in `where`.
static func log_now(where: String = folder()) -> String:
	return where.path_join(String(ProjectSettings.get_setting("debug/file_logging/log_path", "user://logs/godot.log")).get_file())


## The log of the session before this one; "" with none.
static func log_before(where: String = folder()) -> String:
	var older: PackedStringArray = logs_before(where)
	return older[0] if not older.is_empty() else ""


## The logs of the sessions before this one, the newest first. Godot renames each with the hour of the launch
## after it. One of an hour still to come was left by a clock that was wrong, and would be "the newest" for years.
static func logs_before(where: String = folder()) -> PackedStringArray:
	var older := PackedStringArray()
	if not DirAccess.dir_exists_absolute(where):
		return older
	var now: String = log_now(where).get_file()
	var latest: String = now.get_basename() + Time.get_datetime_string_from_system().replace(":", ".") + ".log"
	for file: String in DirAccess.get_files_at(where):
		if file.get_extension() == "log" and file != now and file <= latest:
			older.append(where.path_join(file))
	older.sort()
	older.reverse()
	return older


## The log of the last session that died, whatever came after it; "" with none.
static func last_crash(where: String = folder()) -> String:
	for path: String in logs_before(where):
		if crashed(path):
			return path
	return ""


## The log of the last session before this one that had a run in it; "" with none.
static func last_played(where: String = folder()) -> String:
	for path: String in logs_before(where):
		if not last_standing(read(path)).is_empty():
			return path
	return ""


## Whether the session that wrote the log at `path` died: the trail opened and never closed. A phone's opens and
## closes many times: the last of them counts.
static func crashed(path: String) -> bool:
	var text: String = read(path)
	return text.rfind(RunTrail.MARK + RunTrail.OPENED) > text.rfind(RunTrail.MARK + RunTrail.CLOSED)


## The log at `path`, or its two ends when it is long; "" with none.
static func read(path: String) -> String:
	if path.is_empty() or not FileAccess.file_exists(path):
		return ""
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	var size: int = file.get_length()
	if size <= READ_HEAD + READ_TAIL:
		return _words(file.get_buffer(size))
	var head: PackedByteArray = file.get_buffer(READ_HEAD)
	file.seek(size - READ_TAIL)
	var tail: PackedByteArray = file.get_buffer(READ_TAIL)
	# Whole lines only: a letter cut in half is not text.
	return _words(head.slice(0, head.rfind(NEWLINE) + 1)) + _words(tail.slice(tail.find(NEWLINE) + 1))


static func _words(bytes: PackedByteArray) -> String:
	return bytes.get_string_from_utf8().replace("\r", "")


## The whole text, from the logs in `where`, with none of `names` in it, short enough to paste: this session's,
## and before it the one that died and, with no run in this one, the last that had it.
static func compose(names: PackedStringArray, where: String = folder()) -> String:
	var now: String = read(log_now(where))
	var stood: String = last_standing(now)
	var crash: String = last_crash(where)
	var paths: Array[String] = [crash]
	if stood.is_empty() and last_played(where) != crash:
		paths.append(last_played(where))
	paths.sort()
	# Each [its title, its log], the oldest first.
	var sessions: Array[PackedStringArray] = []
	for path: String in paths:
		var old: String = read(path)
		if old.is_empty():
			continue
		sessions.append(PackedStringArray([BEFORE if path == crash else PLAYED, old]))
		if last_standing(now).is_empty() and not last_standing(old).is_empty():
			stood = last_standing(old)
	sessions.append(PackedStringArray([NOW, now]))
	var last: int = LAST
	var text: String = clean(_whole(stood, sessions, last), names)
	while text.length() > LONGEST and last > 1:
		@warning_ignore("integer_division")
		last = last * 2 / 3
		text = clean(_whole(stood, sessions, last), names)
	return text


# The text: how the run `stood` on top, and each of the `sessions` with `last` entries of its end.
static func _whole(stood: String, sessions: Array[PackedStringArray], last: int) -> String:
	var parts := PackedStringArray([Habla.t(HEADING) % ProjectSettings.get_setting("application/config/version", "")])
	if not stood.is_empty():
		parts.append(stood)
	parts.append_array(PackedStringArray(["", Habla.t(ASKS), "", ""]))
	for session: PackedStringArray in sessions:
		parts.append_array(PackedStringArray(["== %s ==" % Habla.t(session[0]), tidy(session[1], FIRST, last) if not session[1].is_empty() else Habla.t(NO_LOG), ""]))
	return "\n".join(parts)


## The last line of `text` that says how a run stood, without the trail's mark; "" with none.
static func last_standing(text: String) -> String:
	var at: int = text.rfind(RunTrail.MARK + RunTrail.STANDS)
	return text.substr(at + RunTrail.MARK.length()).get_slice("\n", 0) if at >= 0 else ""


## `text` with each error told once, however often it came, and its middle left out when it is long.
static func tidy(text: String, first: int = FIRST, last: int = LAST) -> String:
	var numbers := RegEx.create_from_string("[0-9]+")
	var told := PackedStringArray()
	var times: Dictionary[int, int] = {}
	var places: Dictionary[String, int] = {}
	for entry: String in _entries(text):
		# The trail's own lines are each of another moment.
		var kind: String = entry if entry.begins_with(RunTrail.MARK) else numbers.sub(entry, "#", true)
		if places.has(kind):
			times[places[kind]] = times.get(places[kind], 1) + 1
			continue
		places[kind] = told.size()
		told.append(entry)
	for at: int in times:
		told[at] += "  (x%d)" % times[at]
	if told.size() <= first + last:
		return "\n".join(told)
	return "\n".join(told.slice(0, first)) + "\n" + Habla.t(LEFT_OUT) % (told.size() - first - last) + "\n" + "\n".join(told.slice(-last))


# A line and those indented under it, as the engine writes an error.
static func _entries(text: String) -> PackedStringArray:
	var entries := PackedStringArray()
	for line: String in text.split("\n", false):
		if line.strip_edges().is_empty():
			continue
		if line.length() > LONGEST_LINE:
			line = line.left(LONGEST_LINE) + "..."
		if not entries.is_empty() and (line.begins_with(" ") or line.begins_with("\t")):
			entries[-1] += "\n" + line
		else:
			entries.append(line)
	return entries


## `text` with no name of `names`, no internet address and no user of the computer in it. The trail's own lines
## keep every word: they hold ids, and a player may well be called Coco or Caridad.
static func clean(text: String, names: PackedStringArray) -> String:
	for place: String in [OS.get_user_data_dir(), OS.get_executable_path().get_base_dir()]:
		if place.length() > SHORTEST_NAME:
			text = text.replace(place, "(...)").replace(place.replace("/", "\\"), "(...)")
	text = RegEx.create_from_string("(?i)([a-z]:[\\\\/]+(?:users|documents and settings)[\\\\/]+|/(?:home|users)/)[^\\\\/\\r\\n\"'<>|:*?]+").sub(text, "$1" + USER_MARK, true)
	text = RegEx.create_from_string("(?<![0-9.])(?:[0-9]{1,3}\\.){3}[0-9]{1,3}(?![0-9]|\\.[0-9])").sub(text, ADDRESS_MARK, true)
	text = RegEx.create_from_string("(?i)(?<![0-9a-z:])(?:[0-9a-f]{0,4}:){3,7}[0-9a-f]{1,4}(?![0-9a-z:])").sub(text, ADDRESS_MARK, true)
	var lines: PackedStringArray = text.split("\n")
	for name: String in names:
		if name.length() < SHORTEST_NAME or name == GameSettings.DEFAULT_NAME:
			continue
		var word := RegEx.create_from_string("(?i)(?<![\\p{L}\\p{N}])\\Q%s\\E(?![\\p{L}\\p{N}])" % name.replace("\\E", "\\E\\\\E\\Q"))
		for at: int in lines.size():
			if not lines[at].begins_with(RunTrail.MARK) and not lines[at].begins_with(RunTrail.STANDS):
				lines[at] = word.sub(lines[at], NAME_MARK, true)
	return "\n".join(lines)


## Everything of this install that names somebody.
static func names_of(settings: GameSettings) -> PackedStringArray:
	var names := PackedStringArray([settings.player_name, settings.public_address, settings.last_address, settings.last_house])
	if settings.identity != null:
		names.append_array(PackedStringArray([settings.identity.id, settings.identity.secret]))
	names.append_array(RunTrail.party_names())
	return names


## Writes `text`, and after it the solo run kept at `run_path` if there is one, as a file in `where`. Its
## path, or "" when the disk refuses. The run goes as it is, to be opened again: it holds nobody's name.
static func save(text: String, run_path: String, where: String = "user://" + FOLDER) -> String:
	if DirAccess.make_dir_recursive_absolute(where) != OK:
		return ""
	var path: String = where.path_join(FILE_NAME % Time.get_datetime_string_from_system().replace("T", "-").replace(":", "-"))
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return ""
	if FileAccess.file_exists(run_path):
		text += "\n== %s ==\n%s" % [Habla.t(RUN), FileAccess.get_file_as_string(run_path)]
	file.store_string(text)
	file.close()
	# A full disk is not an error to Godot: the file is read back.
	return path if FileAccess.get_file_as_bytes(path) == text.to_utf8_buffer() else ""
