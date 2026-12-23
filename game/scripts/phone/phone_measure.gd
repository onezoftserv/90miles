class_name PhoneMeasure
extends Node
## telefono-humilde: a copy made to be tried measures the phone it is on. A press on its numbers in the title takes
## the player by itself through the places that ask most of a phone, for a minute and a half, and then says what it
## found, on the screen, in the phone's log and ready to paste in a message. It plays in a profile of its own: the
## player's things are not touched.

const PATH: String = "user://medida.cfg"
const SEED: int = 1
## How long a place settles, and for how long it is measured.
const SETTLE_S: float = 2.0
const MEASURE_S: float = 8.0
const TURN_S: float = 1.0
## Longer than PhonePace takes to find out that a phone cannot draw 60.
const FOUND_OUT_S: float = 10.0
## Whoever films the screen has this long to do it before the next place.
const SHOWN_S: float = 2.0
const WALK: Array[StringName] = [&"move_right", &"move_down", &"move_left", &"move_up"]
const PLACES: Array[Dictionary] = [
	{"name": "title", "wait": 6.0},
	{"name": "first island", "island": &"sandbar", "number": 1, "hour": 11.0, "walks": true, "wait": FOUND_OUT_S},
	{"name": "first island, untouched", "wait": 6.0},
	{"name": "last reef at night", "island": &"reef_traps", "number": 6, "hour": 22.0, "walks": true},
	{"name": "sea in a squall", "route": &"raft", "weather": &"squall", "walks": true},
	{"name": "last reef at night, hosting 4", "island": &"reef_traps", "number": 6, "hour": 22.0, "walks": true, "friends": 3},
]
## Android's name for the battery's own reading of what it gives, in millionths of an ampere.
const BATTERY_CURRENT_NOW: int = 2

## The next start of the frame measures instead of being played (`PhoneFrame._ready`).
static var asked: bool = false

var frame: PhoneFrame = null
var lines: PackedStringArray = PackedStringArray()

# In millionths of a second: since when the steps before this picture are being made, and how long all of them took.
var _stepping: int = 0
var _in_steps: int = 0


static func forget_files() -> void:
	RunSave.new(Perfil.path_beside(PATH)).forget()
	for path: String in [PATH, Perfil.path_beside(PATH)]:
		for end: String in SafeConfig.ALL_ENDS:
			if FileAccess.file_exists(path + end):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))


static func write_settings() -> void:
	forget_files()
	var config := ConfigFile.new()
	config.set_value("player", "name", "Medida")
	config.set_value("player", "name_asked", true)
	config.save(PATH)


func _init(of: PhoneFrame) -> void:
	frame = of
	name = &"Measure"


func _ready() -> void:
	get_tree().physics_frame.connect(_on_step)
	get_tree().process_frame.connect(_on_picture)
	_go.call_deferred()


func _on_step() -> void:
	if _stepping == 0:
		_stepping = Time.get_ticks_usec()


func _on_picture() -> void:
	if _stepping > 0:
		_in_steps += Time.get_ticks_usec() - _stepping
		_stepping = 0


func _go() -> void:
	_say(", ".join(what_it_is().filter(func(said: String) -> bool: return not said.is_empty())))
	var opened_ms: int = PhoneFrame.opened_ms if PhoneFrame.opened_ms > 0 else Time.get_ticks_msec()
	_say("opened in %.1f s, screen %s, something moved after %.1f s" % [opened_ms / 1000.0, DisplayServer.window_get_size(), PhoneDoor.shown_ms / 1000.0])
	var shell: GameShell = frame.shell
	for place: Dictionary in PLACES:
		if shell.session == null and (place.has("island") or place.has("route")):
			shell.seed_source = func() -> int: return SEED
			(shell.screen as TitleScreen).solo_requested.emit()
			while shell.load_wait.is_up() or shell.session == null:
				await get_tree().process_frame
		await _stand(place, shell)
		await _measure(place)
		await get_tree().create_timer(SHOWN_S, true, false, true).timeout
	shell.back_to_title()
	_say("END")
	DisplayServer.clipboard_set("\n".join(lines))
	frame.show_measure("\n".join(lines))


## The phone: its name, its Android, what it thinks and draws with, and its memory. Nothing for what it does not say.
static func what_it_is() -> Array[String]:
	var chip: String = OS.get_processor_name()
	if chip.is_empty():
		chip = _asked_of("getprop", ["ro.board.platform"])
	var bytes: int = int(OS.get_memory_info().get("physical", 0))
	var memory: int = bytes / 1048576 if bytes > 0 else int(_asked_of("grep", ["MemTotal", "/proc/meminfo"]).get_slice(":", 1)) / 1024
	return [OS.get_model_name(), OS.get_version_alias(), chip, RenderingServer.get_video_adapter_name(), "%d MB" % memory if memory > 0 else ""]


# What one of the phone's own small programs answers: the engine reads none of its files outside the game.
static func _asked_of(program: String, words: PackedStringArray) -> String:
	var said: Array = []
	return str(said[0]).strip_edges() if OS.execute(program, words, said) == 0 and not said.is_empty() else ""


func _stand(place: Dictionary, shell: GameShell) -> void:
	if place.has("friends"):
		for peer: int in range(2, 2 + int(place["friends"])):
			shell.session.call(&"_add_player", peer)
	if place.has("island"):
		IslandSource.prepare(place["island"], place["number"], SEED)
		IslandSource.settle()
		shell.travel.call(&"_relocate", place["island"], place["number"])
	elif place.has("route"):
		shell.call(&"_on_route_started", place["route"], shell.session.peer_ids())
	if shell.session != null:
		# Nobody dies of thirst while a phone is being measured.
		for id: int in shell.session.peer_ids():
			shell.session.body(id).meters.set_physics_process(false)
	if place.has("hour"):
		WeatherManager.sky.advance(fposmod((float(place["hour"]) - DayClock.DAWN_HOUR) * DayClock.HOUR_S - WeatherManager.time_of_day_s(), DayClock.DAY_S))
	if place.has("weather"):
		WeatherManager.sky.weather.start_weather(place["weather"])
	await _pass(SETTLE_S + float(place.get("wait", 0.0)), place.get("walks", false))


# So many seconds of play: how many pictures were drawn, the longest of them in millionths, how long it was in all, and
# what the battery gave.
func _pass(seconds: float, walks: bool) -> Dictionary:
	var began: int = Time.get_ticks_usec()
	var last: int = began
	var found: Dictionary = {"pictures": 0, "worst": 0, "milliamps": 0.0}
	var turn: int = -1
	while last - began < int(seconds * 1000000.0):
		var now_turn: int = int((last - began) / (TURN_S * 1000000.0))
		if walks and now_turn != turn:
			_walk(turn, false)
			turn = now_turn
			_walk(turn, true)
			found["milliamps"] += absi(_battery()) / 1000.0
		await get_tree().process_frame
		var now: int = Time.get_ticks_usec()
		found["worst"] = maxi(found["worst"], now - last)
		last = now
		found["pictures"] += 1
	_walk(turn, false)
	found["milliamps"] /= maxi(1, turn + 1)
	found["seconds"] = (last - began) / 1000000.0
	return found


func _measure(place: Dictionary) -> void:
	var steps: int = Engine.get_physics_frames()
	_in_steps = 0
	var main_ms: int = _thread_ms()
	var all_ms: int = _program_ms()
	var found: Dictionary = await _pass(MEASURE_S, place.get("walks", false))
	var passed_s: float = found["seconds"]
	steps = Engine.get_physics_frames() - steps
	_say("%s: %.0f fps of %d, worst %d ms, world %d%%, one picture %.1f ms of work, a step %.1f, %d%% of a core, %d MB%s" % [
		place["name"], found["pictures"] / passed_s, Engine.max_fps, found["worst"] / 1000,
		roundi(100.0 * steps / (passed_s * Engine.physics_ticks_per_second)),
		float(_thread_ms() - main_ms) / found["pictures"], _in_steps / (1000.0 * maxi(1, steps)), roundi((_program_ms() - all_ms) / (passed_s * 10.0)), PhoneSpeed.memory(),
		", %d mA" % found["milliamps"] if found["milliamps"] > 0.0 else ""])


func _walk(turn: int, on: bool) -> void:
	if turn < 0:
		return
	if on:
		Input.action_press(WALK[turn % WALK.size()])
	else:
		Input.action_release(WALK[turn % WALK.size()])


func _say(line: String) -> void:
	lines.append(line)
	print("PHONE MEASURE %s" % line)


# How long the thread that draws the game has worked, in milliseconds.
static func _thread_ms() -> int:
	if OS.has_feature("android"):
		var clock: JavaClass = JavaClassWrapper.wrap("android.os.SystemClock")
		return int(clock.call(&"currentThreadTimeMillis"))
	return _worked_ms("/proc/thread-self/stat")


# The same for all of them together.
static func _program_ms() -> int:
	if OS.has_feature("android"):
		var program: JavaClass = JavaClassWrapper.wrap("android.os.Process")
		return int(program.call(&"getElapsedCpuTime"))
	return _worked_ms("/proc/self/stat")


# Linux counts in hundredths of a second: the 14th and 15th fields, after a name that may hold spaces.
static func _worked_ms(path: String) -> int:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return 0
	var fields: PackedStringArray = file.get_line().get_slice(") ", 1).split(" ")
	return (int(fields[11]) + int(fields[12])) * 10


# What the battery gives now, in millionths of an ampere, or 0 where the phone does not say.
static func _battery() -> int:
	if not Engine.has_singleton(PhoneSurface.RUNTIME):
		return 0
	var context: Object = Engine.get_singleton(PhoneSurface.RUNTIME).call(&"getApplicationContext")
	var battery: Object = context.call(&"getSystemService", "batterymanager") if context != null else null
	return int(battery.call(&"getIntProperty", BATTERY_CURRENT_NOW)) if battery != null else 0
