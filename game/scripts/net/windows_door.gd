class_name WindowsDoor
extends RefCounted
## toc-toc (ui-shell "Opening the game to the internet"): whether the Windows of this computer shuts the game's
## door. Windows asks once, the first time somebody hosts; whoever says "Cancelar" gets a rule against the game,
## is never asked again, and nothing in the game would tell. The rules are only read, on a thread and with
## Windows' own `reg`; where they cannot be read, or on another system, the answer is UNKNOWN and nothing is said.

signal changed

## SOME: let in on one kind of network (private, public) and shut on another.
enum State { UNKNOWN, FREE, SOME, SHUT }

const RULES_KEY: String = "HKLM\\SYSTEM\\CurrentControlSet\\Services\\SharedAccess\\Parameters\\FirewallPolicy\\FirewallRules"
## Microsoft's own address for "Firewall y protección de red", where "Permitir una aplicación" is.
const ITS_PAGE: String = "windowsdefender://network/"
const UDP: String = "17"
const PROFILES: PackedStringArray = ["Domain", "Private", "Public"]

var state: State = State.UNKNOWN
## The program whose rules are looked for, as Windows writes it.
var program: String = OS.get_executable_path()
## Gives the lines of the rules that name `file`, "" when there are none or they cannot be read. Tests replace it.
var read: Callable = _read_rules

var _thread: Thread = null
# Asked again while a reading was under way: what that one brings may be old.
var _again: bool = false


## Reads the rules again. The answer comes with `changed`, if there is a new one.
func look() -> void:
	_again = _thread != null
	if _thread == null:
		_thread = Thread.new()
		_thread.start(_look.bind(read, program))


## Every frame while somebody wants to know.
func poll() -> void:
	if _thread == null or _thread.is_alive():
		return
	_take()
	if _again:
		look()


## Waits for a reading under way.
func finish() -> void:
	if _thread != null:
		_take()


func _take() -> void:
	var seen: State = _thread.wait_to_finish()
	_thread = null
	if seen != state:
		state = seen
		changed.emit()


static func _look(reading: Callable, of_program: String) -> State:
	return judge(reading.call(of_program.get_file()), of_program)


static func _read_rules(file: String) -> String:
	if not OS.has_feature("windows"):
		return ""
	var said: Array = []
	OS.execute("reg", ["query", RULES_KEY, "/f", file, "/d"], said)
	return "" if said.is_empty() else String(said[0])


## What `rules` (one in each line, in Windows' own writing: "v2.33|Action=Block|Dir=In|...") mean for `of_program`.
## A rule against wins over any in favour.
static func judge(rules: String, of_program: String) -> State:
	var let_in: PackedStringArray = []
	var shut_out: PackedStringArray = []
	for line: String in rules.split("\n", false):
		var said: Dictionary[String, PackedStringArray] = {}
		for field: String in line.strip_edges().split("|", false):
			if field.contains("="):
				var name: String = field.get_slice("=", 0)
				var values: PackedStringArray = said.get(name, PackedStringArray())
				values.append(field.substr(name.length() + 1))
				said[name] = values
		if _first(said, "App").is_empty() or _plain(_first(said, "App")) != _plain(of_program) or _first(said, "Active").to_upper() != "TRUE" \
				or _first(said, "Dir") != "In" or not _first(said, "Protocol") in ["", UDP]:
			continue
		var where: PackedStringArray = said.get("Profile", PROFILES)
		(shut_out if _first(said, "Action") == "Block" else let_in).append_array(where)
	if shut_out.is_empty():
		return State.FREE if not let_in.is_empty() else State.UNKNOWN
	for profile: String in let_in:
		if not shut_out.has(profile):
			return State.SOME
	return State.SHUT


static func _first(said: Dictionary[String, PackedStringArray], name: String) -> String:
	return said[name][0] if said.has(name) else ""


# Windows writes the path in small letters and `reg` answers in the old alphabet of consoles, where the accent of
# "C:\Users\José" comes out as something else: only what every alphabet has is compared.
static func _plain(path: String) -> String:
	var plain: String = ""
	for letter: String in path.to_lower().replace("/", "\\"):
		if letter.unicode_at(0) > 32 and letter.unicode_at(0) < 127:
			plain += letter
	return plain


## Opens the page of Windows where the game is let in.
static func open_its_page() -> void:
	OS.shell_open(ITS_PAGE)
