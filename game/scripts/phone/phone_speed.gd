class_name PhoneSpeed
extends Logger
## con-los-dedos: what a build made to be tried on a phone says of itself, for whoever holds it and has no
## console: pictures a second, the longest one, how fast the game's own time goes, memory, and the last
## thing that went wrong. Only such a build makes one.

## The numbers are those of the last stretch this long.
const WINDOW_S: float = 2.0
## Asking the phone for the memory takes it some milliseconds.
const MEMORY_S: float = 10.0
const ERROR_LENGTH: int = 90

var fps: int = 0
var worst_ms: float = 0.0
## 100 while the world moves as fast as it should; less when the phone cannot keep up.
var pace: int = 100
var memory_mb: int = 0
var errors: int = 0
var last_error: String = ""
var _began_us: int = -1
var _last_us: int = 0
var _ticks: int = 0
var _frames: int = 0
var _longest_us: int = 0
var _memory_us: int = -1
# A thread's own errors come from that thread.
var _mutex: Mutex = Mutex.new()


## One picture drawn at `now_us`, with `ticks` steps of the world made since the program began.
func frame(now_us: int, ticks: int) -> void:
	if _began_us < 0:
		_begin(now_us, ticks)
		return
	_frames += 1
	_longest_us = maxi(_longest_us, now_us - _last_us)
	_last_us = now_us
	var passed_s: float = float(now_us - _began_us) / 1000000.0
	if passed_s < WINDOW_S:
		return
	fps = roundi(_frames / passed_s)
	worst_ms = _longest_us / 1000.0
	pace = roundi(100.0 * (ticks - _ticks) / (passed_s * Engine.physics_ticks_per_second))
	_begin(now_us, ticks)


func _begin(now_us: int, ticks: int) -> void:
	_began_us = now_us
	_last_us = now_us
	_ticks = ticks
	_frames = 0
	_longest_us = 0
	if _memory_us < 0 or now_us - _memory_us >= int(MEMORY_S * 1000000.0):
		_memory_us = now_us
		memory_mb = _memory()


func text() -> String:
	return "%d fps · %.1f ms · %d%% · %d MB" % [fps, worst_ms, pace, memory_mb]


## The last error and how many there were, or nothing.
func trouble() -> String:
	_mutex.lock()
	var said: String = "" if errors == 0 else "%d: %s" % [errors, last_error.left(ERROR_LENGTH)]
	_mutex.unlock()
	return said


func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
	if error_type == Logger.ERROR_TYPE_WARNING:
		return
	var at: String = "%s:%d" % [file.get_file(), line]
	for trace: ScriptBacktrace in script_backtraces:
		if trace.get_frame_count() > 0:
			at = "%s:%d" % [trace.get_frame_file(0).get_file(), trace.get_frame_line(0)]
			break
	_mutex.lock()
	errors += 1
	last_error = "%s %s" % [at, code if rationale.is_empty() else rationale]
	_mutex.unlock()


# What the phone counts as this program's memory. The engine's own count is empty in a release build, and
# a phone does not let a program read its own /proc.
static func _memory() -> int:
	if OS.has_feature("android"):
		var debug: JavaClass = JavaClassWrapper.wrap("android.os.Debug")
		return int(debug.call("getPss")) / 1024 if debug != null else 0
	var status := FileAccess.open("/proc/self/status", FileAccess.READ)
	while status != null and not status.eof_reached():
		var line: String = status.get_line()
		if line.begins_with("VmRSS:"):
			return line.to_int() / 1024
	return 0
