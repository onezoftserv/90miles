extends "res://tests/manual/run_bot_movie.gd"
## la-banda: what a whole run sounds like, written down. A bot plays the run as for the movie
## (run_bot_movie.gd), with no picture, and every sound asked of AudioManager goes to a file, a JSON object a
## line, with the game's second it was asked for:
##   godot --headless --path game --fixed-fps 30 res://tests/manual/sound_log.tscn -- --seed=2 \
##       --policy=attentive --party=1 --every=0.2 --log=/tmp/run.jsonl
## (0.2 is the bot's own step ashore: with less, what counts its own seconds, such as a tune, lasts too long.)
## con-otra-melodia: what it counts are the game's seconds, on both sides. The bot runs the world `--every` times 30 as fast
## as the engine's clock, and a listener takes a world that runs fast for a party asleep and counts its own seconds for it
## (EarClock). Here nobody sleeps: the engine says that the world runs at its own pace for as long as the nodes of a frame
## take their step, so that a gap, a rest, a fade and a tune last what they last in a game somebody plays. Logs written
## before 2026-12-27 have all of those `--every` times 30 too long, so what a listener times came that much too seldom.
## Line kinds: `sfx` (id, db, pan, pitch), `loop` (id, level), `pan`
## (id, pan), and `at` when where the player is changes (island, chain, variant, place, phase, weather, riding).

const STATE_EVERY_S: float = 0.5
# A process_priority after every other node of the frame, and with a minus before them all.
const FIRST_OR_LAST: int = 1 << 30

var log_path: String = "user://sound_log.jsonl"
var _file: FileAccess = null
var _bot: RunBot = null
var _placed: Dictionary = {}
var _state: Dictionary = {}
var _next_state_s: float = 0.0
# How many times as fast as the engine's clock the bot runs the world.
var _bot_rate: float = 1.0


## con-otra-melodia: a mark in the frame, before every other node's step or after it.
class Mark extends Node:
	var reached: Callable = Callable()

	func _init(priority: int, told: Callable) -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		process_priority = priority
		reached = told

	func _process(_delta: float) -> void:
		reached.call()


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--log="):
			log_path = arg.trim_prefix("--log=")
	super()


func _main() -> void:
	_file = FileAccess.open(log_path, FileAccess.WRITE)
	if _file == null:
		push_error("sound_log: cannot write %s" % log_path)
		get_tree().quit(1)
		return
	var bot := RunBot.new()
	_bot = bot
	bot.frame_every_s = every_s
	bot.hold_end_frames = maxi(int(hold_s * MOVIE_FPS), 1)
	AudioManager.clock = func() -> float: return bot.game_s
	# otra-conga: the bot's tree stands still between its steps, and whose turn it is among the tunes hangs on what the
	# service still holds.
	AudioManager.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(Mark.new(-FIRST_OR_LAST, func() -> void:
		_bot_rate = Engine.time_scale
		Engine.time_scale = 1.0))
	add_child(Mark.new(FIRST_OR_LAST, func() -> void: Engine.time_scale = _bot_rate))
	AudioManager.sfx_played.connect(_on_sfx)
	AudioManager.sfx_placed.connect(_on_placed)
	AudioManager.loop_level_set.connect(func(id: StringName, level: float) -> void: _write({"kind": "loop", "id": id, "level": level}))
	AudioManager.loop_pan_set.connect(func(id: StringName, pan: float) -> void: _write({"kind": "pan", "id": id, "pan": pan}))
	get_tree().process_frame.connect(_note_place)
	var report: Dictionary = await bot.play(self, run_seed, RunBot.policy_of(policy_name), party)
	get_tree().process_frame.disconnect(_note_place)
	_flush()
	_write({"kind": "end", "won": report["won"], "cause": report["cause"]})
	Engine.time_scale = 1.0
	print(RunBotTable.run_line(report))
	AudioManager.stop_loops()
	_file.close()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit(0)


# A placed one-shot is reported twice, first as played and then with its place: it is written once.
func _on_sfx(id: StringName) -> void:
	_flush()
	_placed = {"kind": "sfx", "id": id, "db": 0.0, "pan": 0.0, "pitch": 1.0}
	_flush.call_deferred()


func _on_placed(id: StringName, db_offset: float, pan: float, pitch: float) -> void:
	if _placed.get("id", &"") == id:
		_placed["db"] = db_offset
		_placed["pan"] = pan
		_placed["pitch"] = pitch
	_flush()


func _flush() -> void:
	if not _placed.is_empty():
		_write(_placed)
		_placed = {}


func _write(line: Dictionary) -> void:
	if _file == null or not _file.is_open():
		return
	line["t"] = snappedf(_bot.game_s, 0.001)
	_file.store_line(JSON.stringify(line))


# On the tree's own frame: the tree is paused while the bot draws one.
func _note_place() -> void:
	if _bot == null or _bot.game_s < _next_state_s or not is_instance_valid(_bot.session) or not is_instance_valid(_bot.shell):
		return
	_next_state_s = _bot.game_s + STATE_EVERY_S
	var travel: IslandTravel = _bot.shell.travel
	var island_id: StringName = travel.history.current_id() if travel != null and travel.history != null else &""
	var now: Dictionary = {
		"kind": "at",
		"island": travel.history.current_index() if travel != null and travel.history != null else 0,
		"id": island_id,
		"variant": travel.chain_variant() if travel != null else &"",
		"phase": DataEnums.DayPhase.find_key(WeatherManager.phase()),
		"weather": WeatherManager.weather_id(),
		"riding": not _bot.shell.crossings.is_empty(),
	}
	var key: Dictionary = now.duplicate()
	if key == _state:
		return
	_state = key
	_write(now)
