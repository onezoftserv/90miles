extends Node
## coop-full-run, coop-party-run: a whole co-op run in separate Godot processes, a host and up to
## three clients, over UDP on localhost. Every process plays the real game shell: the lobby, every
## island of the journey, every crossing, and the summary. The host drives the run: it hands each
## client a task through a shared folder ("ask"), the client does it through its own messages, as a
## player would (swings at a crab, a moray and the tiger boss, picks something up, eats, revives,
## builds the raft and its fittings, stows in the locker, lights the stove, tends the turtle, hails
## the boat, follows the dolphins, launches), and at each stop every process writes what it sees so
## the host can compare: players, meters, inventories, skills, creatures, pick-ups, the build, the
## raft, its locker and stove, the sightings and the crossings. A difference is a desync.
##
## Headless, host first (another session may share the machine, so pick a free port):
##   godot --headless --path game res://tests/manual/coop_full_run.tscn -- --mode=host --party=4 --port=7811 --dir=/tmp/cfr
##   godot --headless --path game res://tests/manual/coop_full_run.tscn -- --mode=client --slot=1 --port=7811 --dir=/tmp/cfr
##   (and --slot=2, --slot=3 for a party of four; tools/net/coop_full_run.sh starts them all)
## `--party=N` (host, 2 to 4): players in the run, the host included. Client 1 does most of the
## playing; client 2 is killed on island 4 and its program started again with `--resume` (a crash
## and a rejoin); client 3 joins the run already under way, on island 2.
## `--islands=N` stops after N islands; `--seed=N` fixes the run seed; `--deadline=S` is the real time
## allowed (1500 s); `--speed=X` plays the run X times as fast (`_set_speed`): the same steps of a
## sixtieth of a game second, more of them a real second; the network keeps real time. `--sea=quiet` keeps every crossing a short quiet one; by default
## the first two crossings are quiet and the rest are the rolled ones, with the riders' meters and
## the vessel kept up by hooks.
##
## Each process starts from a profile written for the run (coop-party-run): the host's world at
## Experiencia level 2, and each client with chosen keepsakes, a bought boost and (client 1) carried
## fishing XP. The host checks each player brings them once, a rejoin and a crash included, and at
## the summary each profile must have counted the landing.
##
## `--langs=es,en,...` gives each program its language by slot, the host first (all Spanish without it),
## and every program checks that no line of the other language is drawn on its own screen
## (LanguageWatch). `--words` also prints every text each program drew. `--looks=body_man:0:hair_0,...` gives
## each its look the same way (mijo-y-mija).
##
## Each check prints "COOPRUN PASS|FAIL <who>: <what> | <detail>". A process quits non-zero on a
## fail or on any engine or script error logged. What a player cannot reach quickly by playing
## (items in hand, standing somewhere, the patrol gone, a quiet sea, the hour) is set through hooks
## on the host and printed as "COOPRUN set <what>".

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0
## Tolerances for comparing two peers' views.
const PLAYER_PX: float = 12.0
const CREATURE_PX: float = 40.0
## How far a client's clock of a patrol may have run on past the host's while the boat is held for the views.
const PATROL_AHEAD_S: float = 1.0
const METER_TOLERANCE: float = 3.0
const PROGRESS_TOLERANCE: float = 0.03
const QUIET_CROSSING_S: float = 20.0
const QUIET_CROSSINGS: int = 2
## The first raft crossing is a quiet one with work for the clients: long enough for it, in s.
const WORK_CROSSING_S: float = 60.0
## How long after the leak is plugged the shark pass strikes, in s (the fin shows `shark_lead_s` before).
const WORK_SHARK_S: float = 9.0
## Presses the host's player makes for the coco at its feet before the check fails.
const HOST_PRESSES: int = 4
const STALL_MS: int = 400
## Physics steps and drawn frames a game second, as players have. Without the cap a headless program
## draws frames as fast as its core allows, and four of them left no core for the network.
const FRAMES_PER_S: int = 60
## Exit code a client's program would die with when killed (SIGKILL); the run script restarts it.
const CRASH_MARK: String = "COOPRUN crashing"
## The island a party of four's third client joins on, and the one the second client crashes on.
const LATE_JOIN_ISLAND: int = 2
const REJOIN_ISLAND: int = 3
## Player names by slot (0 is the host).
const NAMES: Array[String] = ["Yuni", "Papo", "Cuca", "Lele"]
## coop-party-run: what each slot's profile brings (los-recuerdos, los-puntos, la-herencia).
const KEEPSAKES: Array = [[&"nudo_pescador"], [&"cuchillo_abuelo", &"foto_familia"], [&"medalla_caridad"], [&"llave_almendron"]]
const BOOSTS: Array = [{}, {"soga": 1}, {"pomo": 1}, {"chispa": 1}]
const BOOST_ITEMS: Array[StringName] = [&"", &"rope", &"rain_cup", &"flint_steel"]
const CARRIED_FISHING_XP: int = 25
const HOST_LEVEL: int = 2
## The hours of the clock the routes need (DayClock seconds): just after dusk and at dawn.
const AFTER_DUSK_S: float = 427.0
const BEFORE_DAWN_S: float = 697.0
const DAWN_S: float = 10.0
## The SIGHTING routes the run takes, the first time an island offers each.
const SIGHTED_ROUTES: Array[StringName] = [&"fishing_boat", &"dolphins", &"turtle"]
## suelta-a-tiempo: one press while building the raft, in s. The site turns into the raft under the
## builders' hands, and a fresh press held on the raft for Raft.LAUNCH_HOLD_S launches it with whoever
## is near; a press this short builds the same and can never launch it, whatever the lag between the
## host finishing the raft and a client seeing it (a stalled frame steps at most a few physics ticks).
const BUILD_PRESS_S: float = Raft.LAUNCH_HOLD_S * 0.5
## The press watch (_watch_press): how often it looks, how often it writes a line anyway, and the
## most lines it keeps.
const WATCH_EVERY_MS: int = 250
const WATCH_FULL_MS: int = 2000
const WATCH_LINES: int = 40
# nos-entendemos: the other runs whose journey and set pieces are compared, dealt and not played.
const MANY_SEEDS: int = 500


class Collector extends Logger:
	var errors: PackedStringArray = []
	var _lock: Mutex = Mutex.new()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtrace: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		_lock.lock()
		errors.append("%s:%d (%s) %s %s" % [file, line, function, code, rationale])
		_lock.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass

	func error_list() -> PackedStringArray:
		_lock.lock()
		var copy: PackedStringArray = errors.duplicate()
		_lock.unlock()
		return copy


var collector: Collector = Collector.new()
var mode: String = "host"
var port: int = 7811
var dir: String = "/tmp/coop_full_run"
var max_islands: int = 99
var speed: float = 1.0
var quiet_sea: bool = false
## Host: whether the clients have done their work at sea (`_host_sea_work`).
var _sea_worked: bool = false
## `--party=N` (host): players in the run, the host included.
var party: int = 2
## `--slot=K` (client): which client this program is, 1 to 3.
var slot: int = 1
## `--resume` (client): this program was started again after a crash.
var resume: bool = false
## `--crash-island=N` (host): the island client 2's program is killed on (4).
var crash_island: int = 4
# amigo-sin-senal: the players whose signal is gone, by name (one who comes back has a new peer).
var _silent_seen: Dictionary[String, bool] = {}
## `--seed=N`: the run's seed (0: a random one, printed).
var run_seed: int = 0
# What this program deals for MANY_SEEDS runs.
var _many_dealt: int = 0
## `--deadline=S`: real seconds before the run is called stalled.
var deadline_s: float = 1500.0
## `--langs=`: the program's own language; its screen is watched when the option is given.
var language: String = "es"
var language_watch: LanguageWatch = null
var _langs: PackedStringArray = []
var _looks: PackedStringArray = []
var _print_words: bool = false
var shell: GameShell = null
var session: CoopSession = null
var passes: int = 0
var fails: int = 0
var done: bool = false
var settings_path: String = ""
var _keep_up: bool = false
var _hooks_held: bool = false
# Host: the creatures held still while the views are taken, with the process mode each had.
var _held_creatures: Dictionary[Creature, Node.ProcessMode] = {}
var _last_frame_ms: int = 0
# Host: the serial of the last task handed out; the routes already taken.
var _ask_serial: int = 0
# Host: whether `_press_until` is still pressing for the host's own player.
var _pressing: bool = false
# Host: a hook downs a player on purpose (the revive on island 2): the keep-up leaves them down.
var _let_down: bool = false
var _routes_done: Array[StringName] = []
# Client: tasks and snapshot requests already there when this program started (a resumed program
# leaves its first life's alone), the tasks answered, and whether one is under way.
var _stale: Dictionary[String, bool] = {}
var _answered: Dictionary[int, bool] = {}
var _busy: bool = false


func _init() -> void:
	OS.add_logger(collector)


# `--sounds`: every sound this process plays goes to its log as `SFX <id>` (a loop once, as it starts), so
# the two sides' logs say which sounds only one of them heard.
func _log_sounds() -> void:
	var sounding: Dictionary[StringName, bool] = {}
	AudioManager.sfx_played.connect(func(id: StringName) -> void: print("SFX %s" % id))
	AudioManager.loop_level_set.connect(func(id: StringName, level: float) -> void:
		if level > 0.05 and not sounding.get(id, false):
			print("SFX loop:%s" % id)
		sounding[id] = level > 0.05)


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--sounds":
			_log_sounds()
		if arg.begins_with("--mode="):
			mode = arg.trim_prefix("--mode=")
		elif arg.begins_with("--port="):
			port = int(arg.trim_prefix("--port="))
		elif arg.begins_with("--dir="):
			dir = arg.trim_prefix("--dir=")
		elif arg.begins_with("--islands="):
			max_islands = int(arg.trim_prefix("--islands="))
		elif arg.begins_with("--speed="):
			speed = float(arg.trim_prefix("--speed="))
		elif arg.begins_with("--deadline="):
			deadline_s = float(arg.trim_prefix("--deadline="))
		elif arg.begins_with("--seed="):
			run_seed = int(arg.trim_prefix("--seed="))
		elif arg.begins_with("--party="):
			party = clampi(int(arg.trim_prefix("--party=")), 2, 4)
		elif arg.begins_with("--slot="):
			slot = clampi(int(arg.trim_prefix("--slot=")), 1, 3)
		elif arg == "--resume":
			resume = true
		elif arg.begins_with("--crash-island="):
			crash_island = int(arg.trim_prefix("--crash-island="))
		elif arg.begins_with("--langs="):
			_langs = arg.trim_prefix("--langs=").split(",", false)
		elif arg.begins_with("--looks="):
			_looks = arg.trim_prefix("--looks=").split(",")
		elif arg == "--words":
			_print_words = true
		elif arg == "--sea=quiet":
			quiet_sea = true
	DirAccess.make_dir_recursive_absolute(dir)
	if mode == "host":
		_clear_dir()
	else:
		for file: String in DirAccess.get_files_at(dir):
			_stale[file] = true
	_many_dealt = _deal_many()
	_set_speed()
	var who: int = 0 if mode == "host" else slot
	settings_path = "user://coop_full_run_%s.cfg" % ("host" if who == 0 else "client%d" % who)
	if who < _langs.size() and Habla.is_locale(_langs[who]):
		language = _langs[who]
	if not _langs.is_empty():
		language_watch = LanguageWatch.made(language)
		add_child(language_watch)
	# A program started again after its crash keeps its settings: its player id and secret are
	# how the host knows it is the same player.
	if not resume:
		var config := ConfigFile.new()
		config.set_value("player", "name", NAMES[who])
		config.set_value("display", "fullscreen", false)
		config.set_value("text", "language", language)
		config.set_value("player", "pinta", _looks[who] if who < _looks.size() else "")
		config.save(settings_path)
		_seed_profile(who)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	shell.clock = _clock_s
	if run_seed != 0:
		var fixed: int = run_seed
		shell.seed_source = func() -> int: return fixed
	get_tree().create_timer(deadline_s, true, false, true).timeout.connect(_on_deadline)
	_main()


## `speed` game seconds a real second, in the very steps a player's game takes: both the clock and the
## number of physics steps a second go up, so each step still simulates 1/60 s.
func _set_speed() -> void:
	Engine.time_scale = speed
	Engine.physics_ticks_per_second = roundi(FRAMES_PER_S * speed)
	Engine.max_fps = roundi(FRAMES_PER_S * speed)


## The clock the shell and the session read (the summary's run time, the host's rate limits on what
## clients send), in game seconds, so a faster run stays inside the same limits.
func _clock_s() -> float:
	return Time.get_ticks_usec() / 1000000.0 * speed


## Game seconds this program has simulated: the pauses below count these, so a slow machine gets the
## game time it was promised.
func _game_s() -> float:
	return float(Engine.get_physics_frames()) / FRAMES_PER_S


## A time limit of `seconds` from now, for `_is_past`: it holds in game time and in real time both,
## since some of what the run waits for keeps real time (the network noticing a lost client, a program
## starting, an island being made).
func _limit(seconds: float) -> Vector2:
	return Vector2(_game_s() + seconds, Time.get_ticks_usec() / 1000000.0 + seconds)


func _is_past(limit: Vector2) -> bool:
	return _game_s() >= limit.x and Time.get_ticks_usec() / 1000000.0 >= limit.y


## coop-party-run: a fresh profile for this program: the host's at Experiencia level 2, every one
## with its keepsakes opened and chosen and its boost bought, client 1 with carried fishing XP.
func _seed_profile(who: int) -> void:
	var path: String = Perfil.path_beside(settings_path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var perfil := Perfil.new(path)
	if who == 0:
		perfil.experiencia_level = HOST_LEVEL
	for id: StringName in KEEPSAKES[who]:
		perfil.keepsakes.append(String(id))
		perfil.chosen_keepsakes.append(String(id))
	for boost: String in BOOSTS[who]:
		perfil.boost_ranks[boost] = int(BOOSTS[who][boost])
	if who == 1:
		perfil.carried_xp[DataEnums.Skill.FISHING] = CARRIED_FISHING_XP
	perfil.save()


func _main() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	print("COOPRUN coop_full_run %s, pid %d, port %d, dir %s, speed %.1f%s" % [_who(), OS.get_process_id(), port, dir, speed, ", resumed" if resume else ""])
	if mode == "host":
		await _host()
	elif mode == "client":
		await _client()
	else:
		_check("a known mode", false, mode)
	_report_and_quit()


## Notes every frame that took over STALL_MS: a long stall on either side can time the link out.
func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_msec()
	if _last_frame_ms > 0 and now - _last_frame_ms > STALL_MS:
		_note("a %d ms frame (island %d, flow %d)" % [now - _last_frame_ms, _island_index() if session != null and is_instance_valid(session) else -1, shell.flow if shell != null else -1])
	_last_frame_ms = now
	_note_silent()


func _on_deadline() -> void:
	if done:
		return
	_check("finished before the %d s deadline" % int(deadline_s), false)
	_report_and_quit()


# amigo-sin-senal: a note each time a player's signal goes or comes back, so a run over a bad line shows
# whether a friend who was there all along was ever called silent.
func _note_silent() -> void:
	if session == null or not is_instance_valid(session) or not session.is_inside_tree():
		return
	for peer: int in session.peer_ids():
		var who: String = session.player_name(peer)
		if session.is_silent(peer) != _silent_seen.has(who):
			_note("%s's signal is %s" % [who, "back" if _silent_seen.has(who) else "gone"])
			if not _silent_seen.erase(who):
				_silent_seen[who] = true


# --- small helpers ------------------------------------------------------------------------------

func _who() -> String:
	return "host" if mode == "host" else "client%d" % slot


func _check(label: String, ok: bool, detail: String = "") -> bool:
	if ok:
		passes += 1
	else:
		fails += 1
	print("COOPRUN %s %s: %s%s" % ["PASS" if ok else "FAIL", _who(), label, (" | " + detail) if not detail.is_empty() else ""])
	return ok


func _hooked(text: String) -> void:
	print("COOPRUN set %s" % text)


func _note(text: String) -> void:
	print("COOPRUN note %s: %s" % [_who(), text])


func _seconds(seconds: float) -> void:
	var until: float = _game_s() + seconds
	while _game_s() < until:
		_serve()
		await get_tree().physics_frame


## Waits until `ready` holds, `timeout_s` at most (`_limit`); a timeout is a fail unless `quiet`.
## A client answers the host meanwhile.
func _wait_for(what: String, ready: Callable, timeout_s: float, quiet: bool = false) -> bool:
	var limit: Vector2 = _limit(timeout_s)
	while not _is_past(limit):
		_serve()
		if ready.call():
			return true
		await get_tree().physics_frame
	if ready.call():
		return true
	if not quiet:
		_check("in time: %s" % what, false, "%.0f s" % timeout_s)
	return false


func _me() -> int:
	return session.multiplayer.get_unique_id()


func _live() -> bool:
	return session != null and is_instance_valid(session)


func _body(peer: int) -> PlayerBody:
	return session.body(peer) if _live() and peer > 0 else null


func _travel() -> IslandTravel:
	return IslandTravel.of(session) if _live() else null


func _island_index() -> int:
	var travel := _travel()
	return travel.history.current_index() if travel != null else -1


func _island_id() -> StringName:
	var island: SandbarIsland = shell.island
	return island.layout.id if island != null and is_instance_valid(island) and island.layout != null else &""


# los-parajes: the island's hash (a reef's, or a handmade island's dressing for the run seed), so a
# client that built another dressing of the same island fails the agreement check.
func _island_hash() -> String:
	var island: SandbarIsland = shell.island
	return IslandSource.hash_of(island.layout) if island != null and is_instance_valid(island) and island.layout != null else ""


func _routes() -> IslandRoutes:
	return session.get_node_or_null(^"Routes") as IslandRoutes if _live() else null


func _site() -> BuildSite:
	for node: Node in session.get_children():
		if node is BuildSite and not node is RaftJob and not node.is_queued_for_deletion() and not (node as BuildSite).built and (node as BuildSite).recipe != null and (node as BuildSite).recipe.id == &"raft":
			return node as BuildSite
	return null


func _raft() -> Raft:
	var raft := session.get_node_or_null(^"Raft") as Raft if _live() else null
	return raft if raft != null and not raft.is_queued_for_deletion() else null


func _sighting(route_id: StringName) -> RouteSighting:
	var sighting := session.get_node_or_null(NodePath(RouteSighting.node_name(route_id))) as RouteSighting if _live() else null
	return sighting if sighting != null and not sighting.is_queued_for_deletion() else null


func _creatures() -> Array[Creature]:
	var found: Array[Creature] = []
	if not _live():
		return found
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		if node is Creature and not node.is_queued_for_deletion() and session.is_ancestor_of(node):
			found.append(node as Creature)
	return found


func _creature(creature_name: String) -> Creature:
	for creature: Creature in _creatures():
		if creature.name == creature_name:
			return creature
	return null


func _creature_of(id: StringName) -> Creature:
	for creature: Creature in _creatures():
		if creature.data != null and creature.data.id == id and not creature.slain:
			return creature
	return null


## suelta-a-tiempo: a player launched by a route (at sea, or waiting on the next shore) is not ashore,
## even before the crossing holds their body.
func _ashore(peer: int) -> bool:
	var player := _body(peer)
	return player != null and not player.left_island and not player.meters.dead and not session.has_left(peer)


func _quiet_input() -> void:
	var player := _body(_me())
	if player != null:
		player.player_input.enabled = false


func _intent(direction: Vector2 = Vector2.ZERO, interact: bool = false) -> void:
	var player := _body(_me())
	if player != null:
		# The keyboard is switched on again whenever the body is made this peer's own (a rejoin,
		# a crossing's arrival): off again, or it writes over the intent every frame.
		player.player_input.enabled = false
		player.intent = MoveIntent.create(direction, false, false, interact)


func _slot_of(id: StringName) -> int:
	var slots: Array = _body(_me()).inventory.slots
	for i: int in slots.size():
		if slots[i] != null and slots[i].item_id == id:
			return i
	return -1


# --- the shared folder: flags, tasks and snapshots ----------------------------------------------

func _clear_dir() -> void:
	for file: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))


func _flag(flag_name: String, data: Dictionary = {}) -> void:
	var path: String = dir.path_join(flag_name + ".json")
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	DirAccess.rename_absolute(path + ".tmp", path)


func _read_flag(flag_name: String) -> Variant:
	var path: String = dir.path_join(flag_name + ".json")
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _wait_flag(flag_name: String, timeout_s: float, quiet: bool = false) -> Variant:
	var got: Array = [null]
	var ready := func() -> bool:
		got[0] = _read_flag(flag_name)
		return got[0] != null
	if not await _wait_for("the flag '%s'" % flag_name, ready, timeout_s, quiet):
		return null
	return got[0]


## What this peer sees now, in plain JSON terms.
func _snapshot() -> Dictionary:
	var shot: Dictionary = {}
	shot["me"] = _me()
	shot["island"] = String(_island_id())
	shot["island_hash"] = _island_hash()
	shot["index"] = _island_index()
	shot["flow"] = shell.flow
	shot["experiencia"] = GameState.experiencia_level
	shot["day"] = WeatherManager.sky.clock.day if WeatherManager.sky != null else -1
	shot["time_s"] = WeatherManager.sky.clock.time_of_day_s if WeatherManager.sky != null else -1.0
	shot["weather"] = String(WeatherManager.sky.weather.current.id) if WeatherManager.sky != null and WeatherManager.sky.weather.current != null else ""
	var players: Dictionary = {}
	for peer: int in session.peer_ids():
		var player := _body(peer)
		if player == null:
			continue
		var practica := Practica.of(player)
		players[str(peer)] = {
			"x": player.global_position.x, "y": player.global_position.y,
			"thirst": player.meters.thirst, "hunger": player.meters.hunger, "heat": player.meters.heat,
			"morale": player.meters.morale, "health": player.meters.health, "energy": player.meters.energy,
			"health_max": player.meters.health_max, "status": player.meters.status_flags,
			"bleeding": player.meters.bleeding_left_s > 0.0, "dead": player.meters.dead,
			"downed": player.meters.downed, "left": player.left_island,
			"inventory": JSON.stringify(player.inventory.to_net()),
			"practica": Array(practica.to_net()) if practica != null else [],
			"background": String(player.background_id),
		}
	shot["players"] = players
	var creatures: Dictionary = {}
	for creature: Creature in _creatures():
		if creature.slain:
			continue
		var entry: Dictionary = {
			"id": String(creature.data.id) if creature.data != null else "",
			"x": creature.global_position.x, "y": creature.global_position.y,
			"hits": creature.hit_serial, "asleep": creature.asleep, "tangled": creature.tangled,
		}
		if creature.data != null and creature.data.boss_kind == CreatureData.BossKind.CREATURE:
			entry["health"] = creature.health_left
		if creature.is_patrol() and creature.view().runs(creature):
			entry["clock"] = creature.route_t
		creatures[String(session.get_path_to(creature))] = entry
	shot["creatures"] = creatures
	var items: Dictionary = {}
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion():
			continue
		items[String(item.name)] = {"id": String(item.item_id), "count": item.count, "x": item.global_position.x, "y": item.global_position.y}
	shot["pickups"] = items
	var site := _site()
	var deposited: Dictionary = {}
	if site != null:
		for id: StringName in site.deposited:
			if site.deposited[id] > 0:
				deposited[String(id)] = site.deposited[id]
	shot["site"] = {"progress": site.progress(), "deposited": JSON.stringify(deposited), "party": site.party} if site != null else {}
	var raft := _raft()
	if raft != null:
		shot["raft"] = {
			"integrity": raft.integrity, "max": raft.max_integrity, "x": raft.global_position.x, "y": raft.global_position.y,
			"fittings": str(raft.fittings), "job": String(raft.job.recipe.id) if raft.job != null and is_instance_valid(raft.job) and raft.job.recipe != null else "",
			"locker": JSON.stringify(raft.locker.contents.to_net()) if raft.locker != null else "",
			"stove": raft.stove.lit if raft.stove != null else false,
		}
	else:
		shot["raft"] = {}
	var seen: Dictionary = {}
	var routes := _routes()
	if routes != null:
		for id: StringName in routes.sightings:
			var sighting := _sighting(id)
			if sighting != null:
				seen[String(id)] = {"stage": sighting.stage(), "freed": sighting.freed, "fed": sighting.fed, "shown": sighting.shown()}
	shot["sightings"] = seen
	var seas: Dictionary = {}
	for node: Node in shell.crossings:
		var crossing := node as Crossing
		if crossing == null or not is_instance_valid(crossing):
			continue
		seas[String(crossing.name)] = {"elapsed": crossing.elapsed_s, "integrity": crossing.integrity.value, "peers": crossing.peers(), "finished": crossing.finished}
	shot["crossings"] = seas
	var travel := _travel()
	shot["pending"] = str(travel._pending) if travel != null else ""
	# What the host spawned there. Each screen also draws its own dust and splashes there (BeastFx, FallenLook), only
	# where that player is near.
	shot["entities"] = session.entities.get_children().filter(func(node: Node) -> bool: return node is Creature).size()
	shot["pickup_count"] = session.pickups.get_child_count()
	shot["kills"] = JSON.stringify(session.run_record.kills)
	shot["dealt"] = _dealt()
	return shot


## nos-entendemos: what each program works out by itself from the run's seed and its own files and never asks
## the host: the islands every stop of the journey offers and the set pieces that stand on each; with them the
## stamp of its messages and content names, and the same deal for MANY_SEEDS other runs, as one number: a set
## piece a little less likely than before deals most runs alike. Two programs of one commit always agree; two
## releases may not, and nothing on screen would say so.
func _dealt() -> Dictionary:
	var dealt: Dictionary = _dealt_for(session.world_state["run_seed"] if session.world_state.get("run_seed") is int else 0)
	dealt["stamp"] = NetVersion.stamp()
	dealt["%d other runs" % MANY_SEEDS] = _many_dealt
	return dealt


# The deal of MANY_SEEDS runs as one number: about half a second's work, so done before the run begins.
func _deal_many() -> int:
	var many: PackedStringArray = []
	for each: int in range(1, MANY_SEEDS + 1):
		many.append(str(_dealt_for(each)))
	return "\n".join(many).hash()


func _dealt_for(each_seed: int) -> Dictionary:
	var dealt: Dictionary = {}
	for index: int in range(1, Journey.island_count() + 1):
		var pieces: PackedStringArray = []
		for id: StringName in GameState.content.list_ids(SetPieceSites.SET_PIECES):
			if SetPieceSites.rolled(GameState.content.get_entry(SetPieceSites.SET_PIECES, id) as SetPieceData, each_seed, index):
				pieces.append(id)
		dealt["stop %d" % index] = "%s with %s" % [" or ".join(Journey.offers(index, each_seed)), ", ".join(pieces)]
	return dealt


## Host: every client in the run writes what it sees; the host compares each with its own.
func _compare(label: String) -> void:
	# No hook writes while the views are taken, and the last hook's effect has had a resync (the
	# crossing's is every second) to reach the clients.
	_hooks_held = true
	_hold_creatures(true)
	# Each peer runs its clock on its own frames, and Godot caps a long frame's step at 8 physics
	# ticks, so a client that spends seconds making an island falls behind the host until the next
	# resync (every 10 s ashore): a CI run's late joiner was 5.1 s behind at island 5's arrival. The
	# views are taken just after a fresh one.
	session.send_sky()
	await _seconds(1.2)
	var mine: Dictionary = _snapshot()
	var slots: Array[int] = _live_slots()
	_flag("snap_req_" + label, {"label": label, "slots": slots})
	mine = JSON.parse_string(JSON.stringify(mine))
	var theirs: Dictionary = {}
	for each: int in slots:
		var got: Variant = await _wait_flag("snap_c%d_%s" % [each, label], 20.0)
		if got != null:
			theirs[each] = got
	_hold_creatures(false)
	_hooks_held = false
	_flag("snap_host_" + label, mine)
	# A view taken in a client's long frame (an island being made) can miss the last unreliable
	# StateSync packet: a difference is taken again once, 2 s on, and only one that stays fails.
	var differ: bool = false
	for each: int in theirs:
		differ = differ or not _diff(mine, theirs[each] as Dictionary).is_empty()
	if differ and not label.ends_with("_again"):
		var first: PackedStringArray = []
		for each: int in theirs:
			first.append("client %d: %s" % [each, "; ".join(_diff(mine, theirs[each] as Dictionary).slice(0, 4))])
		_note("%s differed, taken again in 2 s: %s" % [label, " | ".join(first)])
		await _seconds(2.0)
		await _compare(label + "_again")
		return
	for each: int in theirs:
		var diffs: PackedStringArray = _diff(mine, theirs[each] as Dictionary)
		_check("host and client %d agree at %s" % [each, label], diffs.is_empty(), "; ".join(diffs.slice(0, 12)) + (" (+%d more)" % (diffs.size() - 12) if diffs.size() > 12 else ""))


## Host: while the views are taken no creature acts. A bite between the host's view and a client's is
## a race of the two views, not a replication fault: a night landing on the island 4 reef among land
## crabs (5 a bite, every second) bit a player standing still through both takes. A creature's last
## move has the views' wait to reach the clients; released, each goes on as it was. It is sent at the
## quick pace meanwhile: a patrol's clock runs on by itself on a client and each state brings it back to
## the host's stopped one, so at a resting creature's pace (sin-brincos) a jet-ski ran 100 px ahead.
func _hold_creatures(on: bool) -> void:
	_hold_stove(on)
	if on:
		for creature: Creature in _creatures():
			if not _held_creatures.has(creature):
				_held_creatures[creature] = creature.process_mode
				creature.process_mode = Node.PROCESS_MODE_DISABLED
				var sync := creature.get_node_or_null(String(Creature.SYNC_NAME)) as MultiplayerSynchronizer
				if sync != null:
					sync.replication_interval = SyncPace.FAST_S
		return
	# Untyped, over a copy of the keys: a creature freed while it was held (one whose lifetime ran
	# out) is an invalid key, and stepping a typed dictionary onto it is an engine error.
	for creature: Variant in _held_creatures.keys():
		if is_instance_valid(creature):
			(creature as Creature).process_mode = _held_creatures[creature]
	_held_creatures.clear()


## Host: nor does the raft's stove burn down meanwhile. It is told that it went out in that very step, but the ask for a
## view goes by file and the word by the net: a client that read the ask first still had it lit (2026-12-28, the two
## views of island4_crab_again, which its last second of burning falls between).
func _hold_stove(on: bool) -> void:
	var raft: Raft = _raft()
	if raft != null and is_instance_valid(raft.stove):
		raft.stove.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT


# A patrol on its loop is drawn from its clock, and between two of the host's words each client's runs on by
# itself (PatrolView.step_client), while the boat held for the views stands on the host: a client that answers in
# a long frame had a jet-ski 43 px ahead (2026-12-23). No difference, when it is where that boat will be within
# PATROL_AHEAD_S. (Its clock may be the host's again already, and its place not yet.)
func _only_ran_on(path: String, host: Dictionary, client: Dictionary) -> bool:
	var boat := session.get_node_or_null(NodePath(path)) as Creature
	if boat == null or not host.has("clock") or not client.has("clock") or not boat.is_patrol() or not boat.view().valid:
		return false
	if absf(float(client.clock) - float(host.clock)) > PATROL_AHEAD_S:
		return false
	var view: PatrolView = boat.view()
	var lap_t: float = PatrolLoop.lap_time(float(host.clock), view.patrol.horizon_warning_s)
	for step: int in 21:
		var at: Vector2 = view.loop.pose_px(clampf(lap_t + PATROL_AHEAD_S * step / 20.0, 0.0, view.loop.lap_s))
		if (boat.get_parent() as Node2D).to_global(at).distance_to(Vector2(client.x, client.y)) <= PLAYER_PX:
			return true
	return false


## Client: answers every snapshot request that names it and that it has not answered, at once.
func _answer_snapshots() -> void:
	if not _live():
		return
	for file: String in DirAccess.get_files_at(dir):
		if not file.begins_with("snap_req_") or not file.ends_with(".json") or _stale.has(file):
			continue
		var label: String = file.trim_prefix("snap_req_").trim_suffix(".json")
		var answer: String = "snap_c%d_%s" % [slot, label]
		if FileAccess.file_exists(dir.path_join(answer + ".json")):
			continue
		var request: Variant = _read_flag("snap_req_" + label)
		if request is Dictionary and (request.get("slots", []) as Array).has(float(slot)):
			_flag(answer, _snapshot())


func _diff(host: Dictionary, client: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	for key: String in ["island", "island_hash", "index", "flow", "experiencia", "day", "weather", "pending", "entities", "pickup_count", "kills"]:
		if str(host.get(key)) != str(client.get(key)):
			out.append("%s host %s client %s" % [key, host.get(key), client.get(key)])
	var hd: Dictionary = host.get("dealt", {})
	var cd: Dictionary = client.get("dealt", {})
	_diff_keys("dealt", hd, cd, out)
	for part: String in hd:
		if cd.has(part) and str(hd[part]) != str(cd[part]):
			out.append("each deals its own %s: host %s, client %s" % [part, hd[part], cd[part]])
	if absf(float(host.get("time_s", 0.0)) - float(client.get("time_s", 0.0))) > 5.0:
		out.append("clock host %.1f client %.1f" % [host.get("time_s"), client.get("time_s")])
	var own: String = str(int(client.get("me", 0)))
	var hp: Dictionary = host.get("players", {})
	var cp: Dictionary = client.get("players", {})
	_diff_keys("players", hp, cp, out)
	for peer: String in hp:
		if not cp.has(peer):
			continue
		var h: Dictionary = hp[peer]
		var c: Dictionary = cp[peer]
		var gap: float = Vector2(h.x, h.y).distance_to(Vector2(c.x, c.y))
		if gap > PLAYER_PX:
			out.append("player %s position off by %.0f px" % [peer, gap])
		for meter: String in ["thirst", "hunger", "heat", "morale", "health", "energy", "health_max"]:
			if absf(float(h[meter]) - float(c[meter])) > METER_TOLERANCE:
				out.append("player %s %s host %.1f client %.1f" % [peer, meter, h[meter], c[meter]])
		for exact: String in ["status", "bleeding", "dead", "downed", "left", "inventory", "practica", "background"]:
			# A background is known to the host and its owner only (Oficio.voice_id).
			if exact == "background" and peer != own:
				continue
			if str(h[exact]) != str(c[exact]):
				out.append("player %s %s host %s client %s" % [peer, exact, h[exact], c[exact]])
	var hc: Dictionary = host.get("creatures", {})
	var cc: Dictionary = client.get("creatures", {})
	_diff_keys("creatures", hc, cc, out)
	for path: String in hc:
		if not cc.has(path):
			continue
		var h: Dictionary = hc[path]
		var c: Dictionary = cc[path]
		if str(h.id) != str(c.id):
			out.append("creature %s id host %s client %s" % [path, h.id, c.id])
		var gap: float = Vector2(h.x, h.y).distance_to(Vector2(c.x, c.y))
		if gap > CREATURE_PX and not _only_ran_on(path, h, c):
			out.append("creature %s (%s) off by %.0f px" % [path, h.id, gap])
		for exact: String in ["hits", "asleep", "tangled"]:
			if str(h[exact]) != str(c[exact]):
				out.append("creature %s (%s) %s host %s client %s" % [path, h.id, exact, h[exact], c[exact]])
		if h.has("health") and (not c.has("health") or absf(float(h.health) - float(c.health)) > 0.01):
			out.append("creature %s (%s) health host %s client %s" % [path, h.id, h.get("health"), c.get("health")])
	var hi: Dictionary = host.get("pickups", {})
	var ci: Dictionary = client.get("pickups", {})
	_diff_keys("pickups", hi, ci, out)
	for item: String in hi:
		if ci.has(item) and (str(hi[item].id) != str(ci[item].id) or int(hi[item].count) != int(ci[item].count) or Vector2(hi[item].x, hi[item].y).distance_to(Vector2(ci[item].x, ci[item].y)) > 1.0):
			out.append("pickup %s host %s client %s" % [item, hi[item], ci[item]])
	var hs: Dictionary = host.get("site", {})
	var cs: Dictionary = client.get("site", {})
	if hs.is_empty() != cs.is_empty():
		out.append("site host %s client %s" % [hs, cs])
	elif not hs.is_empty():
		if absf(float(hs.progress) - float(cs.progress)) > PROGRESS_TOLERANCE:
			out.append("site progress host %.3f client %.3f" % [hs.progress, cs.progress])
		for exact: String in ["deposited", "party"]:
			if str(hs[exact]) != str(cs[exact]):
				out.append("site %s host %s client %s" % [exact, hs[exact], cs[exact]])
	var hr: Dictionary = host.get("raft", {})
	var cr: Dictionary = client.get("raft", {})
	if hr.is_empty() != cr.is_empty():
		out.append("raft host %s client %s" % [hr, cr])
	elif not hr.is_empty():
		for number: String in ["integrity", "max"]:
			if absf(float(hr[number]) - float(cr[number])) > 0.5:
				out.append("raft %s host %.1f client %.1f" % [number, hr[number], cr[number]])
		if Vector2(hr.x, hr.y).distance_to(Vector2(cr.x, cr.y)) > 1.0:
			out.append("raft position host %s client %s" % [Vector2(hr.x, hr.y), Vector2(cr.x, cr.y)])
		for exact: String in ["fittings", "job", "locker", "stove"]:
			if str(hr[exact]) != str(cr[exact]):
				out.append("raft %s host %s client %s" % [exact, hr[exact], cr[exact]])
	var hg: Dictionary = host.get("sightings", {})
	var cg: Dictionary = client.get("sightings", {})
	_diff_keys("sightings", hg, cg, out)
	for id: String in hg:
		if cg.has(id) and str(hg[id]) != str(cg[id]):
			out.append("sighting %s host %s client %s" % [id, hg[id], cg[id]])
	var hx: Dictionary = host.get("crossings", {})
	var cx: Dictionary = client.get("crossings", {})
	_diff_keys("crossings", hx, cx, out)
	for crossing: String in hx:
		if not cx.has(crossing):
			continue
		if absf(float(hx[crossing].elapsed) - float(cx[crossing].elapsed)) > 1.5:
			out.append("crossing %s elapsed host %.1f client %.1f" % [crossing, hx[crossing].elapsed, cx[crossing].elapsed])
		if absf(float(hx[crossing].integrity) - float(cx[crossing].integrity)) > 0.5:
			out.append("crossing %s integrity host %.1f client %.1f" % [crossing, hx[crossing].integrity, cx[crossing].integrity])
		if str(hx[crossing].peers) != str(cx[crossing].peers):
			out.append("crossing %s riders host %s client %s" % [crossing, hx[crossing].peers, cx[crossing].peers])
	return out


func _diff_keys(what: String, host: Dictionary, client: Dictionary, out: PackedStringArray) -> void:
	var only_host: PackedStringArray = []
	var only_client: PackedStringArray = []
	for key: String in host:
		if not client.has(key):
			only_host.append("%s(%s)" % [key, host[key].get("id", "") if host[key] is Dictionary else ""])
	for key: String in client:
		if not host.has(key):
			only_client.append("%s(%s)" % [key, client[key].get("id", "") if client[key] is Dictionary else ""])
	if not only_host.is_empty():
		out.append("%s only on the host: %s" % [what, ", ".join(only_host.slice(0, 6))])
	if not only_client.is_empty():
		out.append("%s only on the client: %s" % [what, ", ".join(only_client.slice(0, 6))])


# --- the host: who is who -----------------------------------------------------------------------

## The peer client `which` is now (it writes it on every join), or 0 when it is not in the run.
func _peer_of(which: int) -> int:
	var flagged: Variant = _read_flag("peer_%d" % which)
	if not flagged is Dictionary or not _live():
		return 0
	var peer: int = int((flagged as Dictionary).get("peer", 0))
	return peer if session.peer_ids().has(peer) and not session.is_dropped(peer) else 0


## The clients in the run now, by slot.
func _live_slots() -> Array[int]:
	var found: Array[int] = []
	for which: int in range(1, party):
		if _peer_of(which) != 0 and _body(_peer_of(which)) != null:
			found.append(which)
	return found


## Every connected player's peer, the host's included.
func _live_peers() -> Array[int]:
	var found: Array[int] = [_me()]
	for which: int in _live_slots():
		found.append(_peer_of(which))
	return found


## Host: hands client `which` the task `act` and waits for its answer ({} on a timeout, a fail).
func _ask(which: int, act: String, data: Dictionary = {}, timeout_s: float = 60.0) -> Dictionary:
	var answers: Dictionary = await _ask_all([which] as Array[int], act, data, timeout_s)
	return answers.get(which, {})


## Host: hands every client of `slots` the task `act` at once and waits for all their answers.
func _ask_all(slots: Array[int], act: String, data: Dictionary = {}, timeout_s: float = 60.0) -> Dictionary:
	var serials: Dictionary = {}
	for which: int in slots:
		_ask_serial += 1
		var task: Dictionary = data.duplicate()
		task["act"] = act
		task["serial"] = _ask_serial
		_flag("ask_%d_%d" % [which, _ask_serial], task)
		serials[which] = _ask_serial
	var answers: Dictionary = {}
	for which: int in slots:
		var answer: Variant = await _wait_flag("done_%d_%d" % [which, serials[which]], timeout_s, true)
		if answer == null:
			_check("client %d did '%s' in time" % [which, act], false, "%.0f s" % timeout_s)
			answers[which] = {}
		else:
			answers[which] = answer
	return answers


# --- the host -----------------------------------------------------------------------------------

func _host() -> void:
	shell.port = port
	shell.start_host()
	session = shell.session
	session.clock = _clock_s
	if not _check("start_host opened port %d" % port, session != null and not (session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer)):
		return
	var first: int = mini(party, 3)
	if not await _wait_for("%d players in the lobby" % first, func() -> bool: return session.roster.size() >= first, 120.0):
		return
	await _seconds(1.0)
	_check("begin_run started the run with %d players" % first, session.begin_run())
	if not await _wait_run(20.0):
		return
	var all_in := func() -> bool:
		for which: int in range(1, first):
			if _peer_of(which) == 0 or _body(_peer_of(which)) == null:
				return false
		return true
	if not await _wait_for("every client's body here", all_in, 30.0):
		return
	_quiet_input()
	_note("run seed %s, party %d" % [session.world_state.get("run_seed"), party])
	_check("the run plays at the host's Experiencia level", GameState.experiencia_level == HOST_LEVEL, str(GameState.experiencia_level))
	WeatherManager.sky.weather.rolls_enabled = false
	_hooked("calm weather pinned (no rolls)")
	_keep_up = true
	_keep_meters_up()
	await _seconds(2.0)
	_check_carried(0, _me())
	for which: int in range(1, first):
		_check_carried(which, _peer_of(which))
	var island_number: int = 0
	while island_number < max_islands:
		island_number += 1
		if not await _host_island(island_number):
			return
		var over := func() -> bool: return shell.flow == GameShell.Flow.SUMMARY
		var next := func() -> bool:
			if over.call():
				return true
			if _island_index() <= island_number:
				return false
			for peer: int in _live_peers():
				if not _ashore(peer):
					return false
			return true
		if not await _host_crossing(island_number):
			return
		if not await _wait_for("the next island or the summary", next, 240.0):
			_note("after island %d: index %d, ashore %s" % [island_number, _island_index(), _live_peers().map(func(p: int) -> String: return "%d:%s" % [p, _ashore(p)])])
			return
		if over.call():
			await _host_summary()
			return
	_note("stopped after %d islands" % max_islands)
	_flag("finished", {"summary": false})


## coop-party-run: client `which`'s player (0: the host's own) brought its profile once: its
## keepsakes in hand, its boost's item, and (client 1) the fishing XP it carried.
func _check_carried(which: int, peer: int) -> void:
	var player := _body(peer)
	if not _check("%s's player is here to bring its profile" % NAMES[which], player != null, str(peer)):
		return
	var expected: Array[StringName] = []
	expected.assign(KEEPSAKES[which])
	_check("%s's keepsakes are equipped once" % NAMES[which], player.keepsake_ids == expected, "%s, want %s" % [player.keepsake_ids, expected])
	for id: StringName in expected:
		_check("%s carries one %s" % [NAMES[which], id], player.inventory.count_id(id) == 1, str(player.inventory.count_id(id)))
	if which > 0:
		_check("%s's boost gave its %s" % [NAMES[which], BOOST_ITEMS[which]], player.boosts_applied and player.inventory.count_id(BOOST_ITEMS[which]) >= 1, "applied %s, %d" % [player.boosts_applied, player.inventory.count_id(BOOST_ITEMS[which])])
	if which == 1:
		var practica := Practica.of(player)
		_check("%s's carried fishing XP is on its player" % NAMES[which], practica != null and practica.xp(DataEnums.Skill.FISHING) >= CARRIED_FISHING_XP, str(practica.xp(DataEnums.Skill.FISHING) if practica != null else -1))
	if which == 2:
		_check("%s's medal gives a free revive" % NAMES[which], player.meters.free_revives >= 1, str(player.meters.free_revives))


## Host: one island, from arrival to launch. False stops the run.
func _host_island(island_number: int) -> bool:
	var here := func() -> bool:
		if _island_index() != island_number:
			return false
		for peer: int in _live_peers():
			if not _ashore(peer):
				return false
		return true
	if not await _wait_for("everyone ashore on island %d" % island_number, here, 120.0):
		_note("index %d, ashore %s" % [_island_index(), _live_peers().map(func(p: int) -> String: return "%d:%s" % [p, _ashore(p)])])
		return false
	_note("island %d: %s (index %d), routes %s" % [island_number, _island_id(), _island_index(), _offered()])
	_calm_sky(island_number)
	await _seconds(2.0)
	if island_number == LATE_JOIN_ISLAND and party >= 4:
		if not await _host_late_join(island_number):
			return false
	await _compare("island%d_arrival" % island_number)
	await _host_presses(island_number, "arrival")
	if island_number == crash_island and party >= 3:
		if not await _host_crash(island_number):
			return false
		await _host_presses(island_number, "after the crash")
	await _host_fight(island_number, &"land_crab", "crab")
	if island_number >= 3:
		await _host_fight(island_number, &"morena", "moray")
	var tiger := _creature_of(&"el_tigre")
	if tiger != null:
		await _host_tiger(island_number, tiger)
	await _host_pickup_and_eat(island_number)
	if island_number == 2:
		await _host_revive_and_give(island_number)
	if island_number == REJOIN_ISLAND:
		if not await _host_rejoin(island_number):
			return false
	await _compare("island%d_after_play" % island_number)
	for creature: Creature in _creatures():
		if creature.is_patrol() or (creature.data != null and creature.data.id == &"shore_soldier"):
			creature.queue_free()
	_hooked("island %d: the patrol and its squad taken away" % island_number)
	if not await _host_build(island_number):
		return false
	await _host_presses(island_number, "built")
	if island_number == 1 and party >= 3:
		await _host_fittings(island_number)
	if island_number == LATE_JOIN_ISLAND and party >= 4:
		await _host_take_from_locker(island_number)
	var route: StringName = _pick_route()
	if route != &"" and island_number == LATE_JOIN_ISLAND - 1 and party >= 4:
		## los-gemelos: the locker stocked here crosses on the raft to the late joiner, and a boat
		## leaves the raft behind. Seed 1's island 1 is the twin bars, which offer Ramón's night boat.
		_hooked("island %d: the raft goes, not the %s: its locker crosses to the late joiner" % [island_number, route])
		route = &""
	match route:
		&"fishing_boat":
			return await _host_fishing_boat(island_number)
		&"dolphins":
			return await _host_dolphins(island_number)
		&"turtle":
			return await _host_turtle(island_number)
	return await _host_launch(island_number, _live_peers(), 1)


## suelta-a-tiempo: the run pins calm weather (no rolls), but a crossing's squall beat starts a squall
## that can outlast the landing, and the dolphins stay away in a squall (a CI run had them refused at
## dawn on island 4 that way, twice, the retry inside the same squall): each island starts calm.
func _calm_sky(island_number: int) -> void:
	var weather: WeatherCycle = WeatherManager.sky.weather
	if weather.pending == null and (weather.current == null or weather.current.id == WeatherCycle.DEFAULT_ID):
		return
	var was: String = String(weather.current.id) if weather.current != null else "?"
	if weather.pending != null:
		was += " (and a warned %s)" % weather.pending.id
	weather.start_weather(WeatherCycle.DEFAULT_ID)
	session.send_sky()
	_hooked("island %d: the %s the crossing brought is over (calm pinned)" % [island_number, was])


func _offered() -> Array[StringName]:
	var ids: Array[StringName] = []
	var routes := _routes()
	if routes != null:
		for route: RouteData in routes.offered:
			ids.append(route.id)
	return ids


## The first SIGHTING route this island offers that the run has not taken yet (empty: the raft).
func _pick_route() -> StringName:
	var offered: Array[StringName] = _offered()
	for id: StringName in SIGHTED_ROUTES:
		if offered.has(id) and not _routes_done.has(id) and _sighting(id) != null:
			return id
	return &""


## Holds interact for this peer's own player until `ready` holds, `timeout_s` at most, letting go
## for a moment every few seconds: a press goes to the nearest thing in reach, which may be a loose
## item by the site, and holding on does not pick again (player.gd); a player presses again.
func _press_until(ready: Callable, timeout_s: float, press_s: float = 2.5) -> bool:
	_pressing = true
	var limit: Vector2 = _limit(timeout_s)
	while _pressing and not _is_past(limit) and not ready.call():
		_intent(Vector2.ZERO, true)
		await _seconds(press_s)
		if ready.call() or not _pressing:
			break
		_intent()
		await _seconds(0.2)
	_intent()
	var ok: bool = ready.call()
	_pressing = false
	return ok


## Host: its own player takes a coco laid at its feet, one press of interact for each thing there (the
## host's own presses, which no client task covers). What the island laid on the landing spot may be
## picked first (seed 4's last bar has a nailon there), so a press that takes something else is
## followed by another; a press that takes nothing fails.
func _host_presses(island_number: int, when: String) -> void:
	var mine := _body(_me())
	_intent()
	await _seconds(0.3)
	var before: int = mine.inventory.count_id(&"coco")
	var coco: Variant = session.spawn_pickup(&"coco", 1, mine.global_position)
	await _seconds(0.3)
	var took := func() -> bool: return mine.inventory.count_id(&"coco") > before
	var ok: bool = false
	for press: int in HOST_PRESSES:
		var bag: Array = mine.inventory.to_net()
		var something := func() -> bool: return mine.inventory.to_net() != bag
		_intent(Vector2.ZERO, true)
		var pressed: bool = await _wait_for("the host's press", something, 3.0, true)
		ok = took.call()
		if ok or not pressed:
			break
		_note("island %d (%s): the host's press took what lay there first" % [island_number, when])
		_intent()
		await _seconds(0.3)
	if not ok:
		_note("island %d (%s): the host's press: target %s, was held %s, role %d, queue %d, ack %d, sent %d, input %s" % [island_number, when, mine.interaction_hold.target, mine._interact_was_held, mine.net.role, mine.net._queue.size(), mine.net.net_ack_seq, mine.net._sent_seq, mine.player_input.enabled])
		_why_not_taken(island_number, mine, coco, &"coco")
	_intent()
	_check("island %d: the host's own press takes a coco (%s)" % [island_number, when], ok)
	if ok:
		mine.inventory.remove_id(&"coco", 1)


## Host: a creature of `id` lands beside client 1's player, who swings until it dies.
func _host_fight(island_number: int, id: StringName, tag: String) -> void:
	var other: int = _peer_of(1)
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	if not _check("island %d: %s data loads" % [island_number, id], data != null):
		return
	var where: Vector2 = _body(other).global_position + Vector2(TILE * 0.8, 0.0)
	var creature := session.spawn_creature(data, where)
	var spawner := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	if creature != null and spawner != null:
		creature.world = spawner.world
	if not _check("island %d: a %s spawned beside client 1's player" % [island_number, id], creature != null):
		return
	_hooked("island %d: a %s at %s, beside client 1's player" % [island_number, id, where])
	var kills_before: int = session.run_record.kills.get(id, 0)
	var pickups_before: int = session.pickups.get_child_count()
	var creature_id: int = creature.get_instance_id()
	var answer: Dictionary = await _ask(1, "fight", {"name": String(creature.name), "id": String(id)}, 70.0)
	var still := instance_from_id(creature_id) as Creature
	var killed: bool = still == null or still.is_queued_for_deletion() or still.slain
	if not killed:
		_note("the %s at %s (state %d, %.0f health), client 1's player at %s (%s, move %d)" % [id, still.global_position, still.state_id, still.health_left, _body(other).global_position, "down" if _body(other).meters.downed else "up", _body(other).movement_state])
	_check("island %d: client 1's swings killed the %s" % [island_number, id], killed, str(answer))
	if killed:
		await _seconds(0.5)
		_note("island %d: %s loot pick-ups %d, kills %d -> %s" % [island_number, id, session.pickups.get_child_count() - pickups_before, kills_before, session.run_record.kills.get(id, 0)])
	_check("island %d: client 1 saw its %s die" % [island_number, id], bool(answer.get("saw_gone", false)), str(answer))
	await _compare("island%d_%s" % [island_number, tag])


## Host: the tiger is brought beside client 1's player, who lands three blows; every peer must show
## the same health on its bar.
func _host_tiger(island_number: int, tiger: Creature) -> void:
	var other: int = _peer_of(1)
	var before: float = tiger.health_left
	tiger.global_position = _body(other).global_position + Vector2(TILE * 0.8, 0.0)
	_hooked("island %d: el tigre (%.0f health) moved beside client 1's player" % [island_number, before])
	var answer: Dictionary = await _ask(1, "tiger", {}, 40.0)
	if answer.is_empty():
		return
	if not is_instance_valid(tiger):
		_check("island %d: el tigre still here after three blows" % island_number, false)
		return
	_check("island %d: client 1's blows hurt el tigre" % island_number, tiger.health_left < before, "%.0f -> %.0f" % [before, tiger.health_left])
	await _seconds(1.0)
	await _compare("island%d_tiger" % island_number)
	# Out of the way again, so it does not chew on the party while they build.
	tiger.global_position = _body(other).global_position + Vector2(TILE * 40.0, TILE * 40.0)


## Host: a pick-up lands at client 1's player's feet and they take it; then a mango in their hands,
## which they eat.
func _host_pickup_and_eat(island_number: int) -> void:
	var player := _body(_peer_of(1))
	var ropes_before: int = player.inventory.count_id(&"rope")
	var cleared: int = _clear_reach(player)
	if cleared > 0:
		_note("island %d: %d other pick-up(s) cleared from client 1's player's reach" % [island_number, cleared])
		await _seconds(0.5)
	var item := session.spawn_pickup(&"rope", 1, player.global_position)
	_hooked("island %d: a rope at client 1's player's feet" % island_number)
	var watch: Array[String] = []
	var stop: Array[bool] = []
	_watch_press(player, item, watch, stop)
	var answer: Dictionary = await _ask(1, "take", {"name": String(item.name), "id": "rope"}, 30.0)
	stop.append(true)
	if not _check("island %d: client 1's player picked up the rope" % island_number, player.inventory.count_id(&"rope") > ropes_before, str(answer)):
		_why_not_taken(island_number, player, item)
		_note("island %d: while the press was out: %s" % [island_number, " | ".join(PackedStringArray(watch))])
	player.meters.hunger = 40.0
	var mangos_before: int = player.inventory.count_id(&"mango")
	player.inventory.add(&"mango", 1)
	_hooked("island %d: client 1's player at 40 hunger with a mango" % island_number)
	answer = await _ask(1, "eat", {"id": "mango"}, 30.0)
	var ate := func() -> bool: return player.inventory.count_id(&"mango") == mangos_before and player.meters.hunger > 41.0
	_check("island %d: client 1's player ate the mango" % island_number, await _wait_for("the mango eaten", ate, 10.0), "hunger %.1f, %s" % [player.meters.hunger, answer])


## Host: frees every other pick-up within two reaches of `player`, so that a press there can only take
## what the step lays next. On island 6 (four times, 2026-12-14) a salt crust under client 1's player,
## which takes a hold, drew the press; the press took the salt and stayed held, and the rope laid beside
## it waited for a fresh press that never came. Returns how many were freed (the spawner frees them on
## every peer).
func _clear_reach(player: PlayerBody) -> int:
	var cleared: int = 0
	for node: Node in session.pickups.get_children():
		var other := node as WorldItem
		if other != null and not other.is_queued_for_deletion() and other.global_position.distance_to(player.global_position) <= InteractionPicker.REACH_PX * 2.0:
			other.queue_free()
			cleared += 1
	return cleared


## Host: client 1's player as the host steps it while a client's press is out, a line every
## WATCH_EVERY_MS when its state changed and every WATCH_FULL_MS anyway, at most WATCH_LINES (the
## island 6 rope, 2026-12-14: held 20 s and never taken, though the note after it says a press
## takes it). Runs beside the ask until `stop` holds anything. `item` is a Variant, not an Object:
## the rope is freed once taken, often before `stop` is set, and a freed object passed on to a typed
## parameter is a script error (the co-op run on #275, 2026-12-14).
func _watch_press(player: PlayerBody, item: Variant, lines: Array[String], stop: Array[bool]) -> void:
	var start: int = Time.get_ticks_msec()
	var next_at: int = start
	var full_at: int = start
	var last_state: String = ""
	lines.append("owner peer %d, role %d" % [player.net.owner_peer, player.net.role])
	while stop.is_empty() and is_instance_valid(player) and is_instance_valid(item) and lines.size() < WATCH_LINES:
		var now: int = Time.get_ticks_msec()
		if now >= next_at:
			next_at = now + WATCH_EVERY_MS
			var state: String = _press_state(player, item)
			if state != last_state or now >= full_at:
				full_at = now + WATCH_FULL_MS
				last_state = state
				lines.append("%.2f s: %s; queued %d, ack %d, last queued %d, at %s" % [(now - start) / 1000.0, state, player.net._queue.size(), player.net.net_ack_seq, player.net.last_queued_seq(), player.global_position])
		await get_tree().physics_frame


## Host: what `player`'s press is doing now, and what a fresh press would take. `item` may have been
## freed meanwhile (taken, stolen or washed away): it then reads "gone" (a Variant for that).
func _press_state(player: PlayerBody, item: Variant) -> String:
	var hold: InteractionHold = player.interaction_hold
	var nearby: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var point := node as Interactable
		if point != null:
			nearby.append(point)
	var picked: Interactable = InteractionPicker.pick(player.global_position, nearby, player)
	return "held %s, was held %s, target %s%s, a press takes %s, the rope %s, left %s, captive %s, downed %s, pinned %s, taken %s" % [
		player.intent.interact_held, player._interact_was_held,
		String(hold.target.get_parent().name) if is_instance_valid(hold.target) else "none", " (used)" if hold.completed else "",
		String(picked.get_parent().name) if picked != null else "nothing",
		("on" if item.interactable.enabled else "off") if is_instance_valid(item) else "gone",
		player.left_island, player.captive, player.downed, player.pinned, player.taken]


## Host: why `player` did not take `item`, an `id` (client 1's rope, twice on island 6, 2026-12-14, cause unknown):
## the room in their bag, what lies within a hand's reach, what a fresh press would take there, and
## where they stand.
func _why_not_taken(island_number: int, player: PlayerBody, item: Variant, id: StringName = &"rope") -> void:
	var room: Inventory.Room = player.inventory.room_for(id)
	var bag: PackedStringArray = PackedStringArray()
	for bag_slot: InventorySlot in player.inventory.slots:
		if not bag_slot.is_empty():
			bag.append("%s×%d" % [bag_slot.item_id, bag_slot.count])
	var nearby: Array[Interactable] = []
	var within: PackedStringArray = PackedStringArray()
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var point := node as Interactable
		if point == null:
			continue
		nearby.append(point)
		var gap: float = point.global_position.distance_to(player.global_position)
		if gap <= InteractionPicker.REACH_PX * 2.0:
			within.append("%s/%s %.1f px p%d%s" % [point.get_parent().name, point.name, gap, point.priority, "" if point.enabled else " off"])
	var picked: Interactable = InteractionPicker.pick(player.global_position, nearby, player)
	var rope_at: String = ("%.1f px away" % item.global_position.distance_to(player.global_position)) if is_instance_valid(item) else "gone"
	var tide := TideKeeper.of(session)
	var tide_text: String = ("bar step %d of %d at %.0f s" % [tide.bar_step, tide.bar_steps(), tide.bar_clock_s]) if tide != null and tide.bar_floods else "no bar tide"
	_note("island %d: not taken: room %s, weight %.1f of %.1f, bag [%s]; the %s %s; a press takes %s; within 2 tiles [%s]; the player at %s on terrain %s (move %d, downed %s, held %s); %s" % [
		island_number, Inventory.Room.keys()[room], player.inventory.weight(), player.inventory.tuning.weight_limit, ", ".join(bag),
		id, rope_at, ("%s/%s" % [picked.get_parent().name, picked.name]) if picked != null else "nothing", ", ".join(within),
		player.global_position, str(session.terrain.terrain_at(player.cell())) if session.terrain != null else "?",
		player.movement_state, player.meters.downed, player.intent.interact_held, tide_text])


## Host: the host's player goes down; client 1's player stands them up with a suero, then hands
## them a rope.
func _host_revive_and_give(island_number: int) -> void:
	var other: int = _peer_of(1)
	var mine := _body(_me())
	_let_down = true
	mine.global_position = _body(other).global_position + Vector2(TILE * 0.5, 0.0)
	_body(other).inventory.add(&"suero_casero", 1)
	mine.meters.add(DataEnums.Meter.HEALTH, -1000.0)
	_hooked("island %d: the host's player down beside client 1's player, who holds a suero" % island_number)
	if not _check("island %d: the host's player is down" % island_number, mine.meters.downed, "health %.1f, last stand %s" % [mine.meters.health, mine.meters.last_stand]):
		_let_down = false
		return
	await _seconds(0.5)
	await _compare("island%d_downed" % island_number)
	var answer: Dictionary = await _ask(1, "revive", {"target": _me()}, 30.0)
	var up := func() -> bool: return not mine.meters.downed and not mine.meters.dead
	_check("island %d: client 1's suero stood the host's player up" % island_number, await _wait_for("the revive", up, 10.0), "health %.1f, %s" % [mine.meters.health, answer])
	_let_down = false
	var ropes_before: int = mine.inventory.count_id(&"rope")
	answer = await _ask(1, "give", {"id": "rope", "target": _me()}, 30.0)
	var given := func() -> bool: return mine.inventory.count_id(&"rope") > ropes_before
	_check("island %d: client 1's player handed the host's a rope" % island_number, await _wait_for("the rope handed", given, 10.0), str(answer))


## Host: client 1's program leaves the run for the title and joins again; its player, with what it
## carried and learned, is its own again under its new peer id, and its keepsakes and boost are not
## given twice.
func _host_rejoin(island_number: int) -> bool:
	var old: int = _peer_of(1)
	var carried: String = JSON.stringify(_body(old).inventory.to_net())
	var learned: PackedInt32Array = Practica.of(_body(old)).to_net()
	var count_before: int = session.peer_ids().size()
	var answer: Dictionary = await _ask(1, "rejoin", {}, 90.0)
	var other: int = _peer_of(1)
	if not _check("island %d: client 1's player is back under a new peer" % island_number, other != 0 and other != old and _body(other) != null, "old %d, now %d, %s" % [old, other, answer]):
		return false
	_check("island %d: it kept what it carried, nothing given twice" % island_number, JSON.stringify(_body(other).inventory.to_net()) == carried, "%s -> %s" % [carried, JSON.stringify(_body(other).inventory.to_net())])
	_check("island %d: and what it learned" % island_number, Practica.of(_body(other)).to_net() == learned, "%s -> %s" % [learned, Practica.of(_body(other)).to_net()])
	_check("island %d: as many players in the run" % island_number, session.peer_ids().size() == count_before, str(session.peer_ids()))
	return true


## Host (coop-party-run): client 3's program joins the run under way; its player appears, brings its
## profile, and learns the run (the kills so far, the raft's locker that crossed).
func _host_late_join(island_number: int) -> bool:
	var count_before: int = session.peer_ids().size()
	_flag("join_3")
	var in_run := func() -> bool: return _peer_of(3) != 0 and _body(_peer_of(3)) != null and _ashore(_peer_of(3))
	if not _check("island %d: client 3 joined the run under way" % island_number, await _wait_for("client 3 in the run", in_run, 90.0), str(session.peer_ids())):
		return false
	_check("island %d: one more player in the run" % island_number, session.peer_ids().size() == count_before + 1, str(session.peer_ids()))
	await _seconds(2.0)
	_check_carried(3, _peer_of(3))
	return true


## Host (coop-party-run): client 2's program dies without a word; the host keeps its player as
## dropped, and the program started again takes it back with all it carried.
func _host_crash(island_number: int) -> bool:
	var old: int = _peer_of(2)
	var player := _body(old)
	if player == null:
		return true
	player.inventory.add(&"coco", 2)
	await _seconds(1.0)
	var carried: String = JSON.stringify(player.inventory.to_net())
	var count_before: int = session.peer_ids().size()
	_hooked("island %d: client 2's player holds 2 cocos, then its program is killed" % island_number)
	var task: Dictionary = {"act": "crash", "serial": 0}
	_flag("ask_2_crash", task)
	var gone := func() -> bool: return session.is_dropped(old) or not session.peer_ids().has(old) or (_read_flag("peer_2") != null and int((_read_flag("peer_2") as Dictionary).get("peer", 0)) != old)
	var dropped_at: int = Time.get_ticks_msec()
	_check("island %d: the host notices client 2 is gone" % island_number, await _wait_for("client 2 dropped", gone, 60.0), str(session.peer_ids()))
	_note("island %d: client 2 noticed gone after %.1f s" % [island_number, (Time.get_ticks_msec() - dropped_at) / 1000.0])
	var back := func() -> bool:
		var now: int = _peer_of(2)
		return now != 0 and now != old and _body(now) != null
	if not _check("island %d: client 2's restarted program has its player back" % island_number, await _wait_for("client 2 back", back, 120.0), "old %d, peers %s, peer flag %s" % [old, session.peer_ids(), _read_flag("peer_2")]):
		return false
	var now: int = _peer_of(2)
	await _seconds(2.0)
	_check("island %d: it kept what it carried, nothing given twice" % island_number, JSON.stringify(_body(now).inventory.to_net()) == carried, "%s -> %s" % [carried, JSON.stringify(_body(now).inventory.to_net())])
	_check("island %d: as many players in the run" % island_number, session.peer_ids().size() == count_before, str(session.peer_ids()))
	await _compare("island%d_after_crash" % island_number)
	return true


## Host: the raft built by the whole party, the inputs handed out among them one unit at a time
## (bags fill up), unless one is beached here.
func _host_build(island_number: int) -> bool:
	if _raft() != null:
		return true
	var site := _site()
	if not _check("island %d: a raft site or a raft is here" % island_number, site != null):
		return false
	var builders: Array[int] = _live_peers()
	var wants: Dictionary[StringName, int] = site.missing_items()
	for tag: int in site.missing_tags():
		var stand_in: StringName = _item_with_tag(tag)
		if not stand_in.is_empty():
			wants[stand_in] = wants.get(stand_in, 0) + site.missing_tags()[tag]
	var short: Dictionary = {}
	var turn: int = 0
	for id: StringName in wants:
		for unit: int in wants[id]:
			var given: bool = false
			for tries: int in builders.size():
				turn += 1
				if _body(builders[turn % builders.size()]).inventory.add(id, 1) == 1:
					given = true
					break
			if not given:
				short[id] = short.get(id, 0) + 1
	_hooked("island %d: %s handed out among %s%s" % [island_number, wants, builders, (", no room for %s" % short) if not short.is_empty() else ""])
	# Close in: ten pixels off, a press went to the dominoes box the camp had laid beside the site (seed 11,
	# island 6), and the fourth builder's wood never went in.
	for i: int in builders.size():
		_body(builders[i]).global_position = site.global_position + Vector2(TILE * (0.2 * float(i) - 0.3), 0.0)
	_hooked("island %d: everyone at the raft site" % island_number)
	await _seconds(0.5)
	var built := func() -> bool: return _raft() != null
	var crossings_before: int = Crossing.next_serial(session)
	_press_until(built, 220.0, BUILD_PRESS_S)
	var answers: Dictionary = await _ask_all(_live_slots(), "hold", {"until": "raft"}, 220.0)
	_pressing = false
	_intent()
	# suelta-a-tiempo: the raft built here stands on this island; a press that launched it would have
	# carried the party off to the next one, where a beached raft would pass for this one.
	if not _check("island %d: building the raft launched nothing" % island_number, _island_index() == island_number and Crossing.next_serial(session) == crossings_before, "index %d, crossings started %d" % [_island_index(), Crossing.next_serial(session) - crossings_before]):
		return false
	var ok: bool = _raft() != null
	if not ok:
		for peer: int in builders:
			var player := _body(peer)
			var held: Dictionary = {}
			for id: StringName in wants:
				held[id] = player.inventory.count_id(id) if player != null else -1
			var target: Interactable = player.interaction_hold.target if player != null else null
			_note("builder %d: holds %s, %.0f px from the site, downed %s, holding %s, target %s" % [peer, held, player.global_position.distance_to(site.global_position) if player != null and is_instance_valid(site) else -1.0, player.meters.downed if player != null else false, player.intent.interact_held if player != null and player.intent != null else false, String(target.get_parent().name) + "/" + String(target.name) if is_instance_valid(target) else "none"])
			if player != null:
				_note("builder %d: %s" % [peer, _press_state(player, null)])
	if not _check("island %d: the party built the raft" % island_number, ok, "site progress %.2f, missing %s, %s" % [site.progress() if is_instance_valid(site) else 1.0, site.missing_items() if is_instance_valid(site) else {}, answers]):
		return false
	await _seconds(1.0)
	await _compare("island%d_raft" % island_number)
	return true


## Host (coop-party-run): client 1 fits the locker and the stove on the raft, client 2 stows two
## cocos in the locker, and client 1 lights the stove.
func _host_fittings(island_number: int) -> void:
	var raft := _raft()
	var one := _body(_peer_of(1))
	for recipe_id: StringName in [&"raft_cajon", &"raft_fogon"]:
		var recipe := GameState.content.get_entry(&"recipes", recipe_id) as RecipeData
		for id: StringName in recipe.inputs:
			one.inventory.add(id, recipe.inputs[id])
		one.global_position = raft.work_point.global_position
		_hooked("island %d: client 1's player at the raft's work point with %s" % [island_number, recipe.inputs])
		var answer: Dictionary = await _ask(1, "fit", {"recipe": String(recipe_id)}, 120.0)
		_check("island %d: client 1 fitted %s" % [island_number, recipe_id], raft.fittings.has(recipe_id), "%s, %s" % [raft.fittings, answer])
	await _compare("island%d_fitted" % island_number)
	if raft.locker == null or raft.stove == null:
		_check("island %d: the raft has its locker and stove" % island_number, false, "%s %s" % [raft.locker, raft.stove])
		return
	var two := _body(_peer_of(2))
	two.inventory.add(&"coco", 2)
	two.global_position = raft.locker.global_position
	_hooked("island %d: client 2's player at the locker with 2 cocos" % island_number)
	var stowed: Dictionary = await _ask(2, "stow", {"id": "coco"}, 30.0)
	_check("island %d: client 2 stowed its cocos in the locker" % island_number, raft.locker.contents.count_id(&"coco") == 2 and two.inventory.count_id(&"coco") == 0, "locker %d, hand %d, %s" % [raft.locker.contents.count_id(&"coco"), two.inventory.count_id(&"coco"), stowed])
	one.inventory.add(&"driftwood", 1)
	one.inventory.add(&"dry_grass", 1)
	one.global_position = raft.stove.global_position
	_hooked("island %d: client 1's player at the stove with driftwood and dry grass" % island_number)
	var lit: Dictionary = await _ask(1, "hold", {"until": "stove"}, 30.0)
	_check("island %d: client 1 lit the stove" % island_number, raft.stove.lit, str(lit))
	await _compare("island%d_locker_stove" % island_number)


## Host (coop-party-run): client 3, who joined after the crossing, takes the cocos the locker carried.
func _host_take_from_locker(island_number: int) -> void:
	var raft := _raft()
	if not _check("island %d: the raft and its locker crossed" % island_number, raft != null and raft.locker != null and raft.locker.contents.count_id(&"coco") == 2, str(raft.locker.contents.to_net()) if raft != null and raft.locker != null else "no locker"):
		return
	var three := _body(_peer_of(3))
	three.global_position = raft.locker.global_position
	var answer: Dictionary = await _ask(3, "take_locker", {"id": "coco"}, 30.0)
	_check("island %d: client 3 took the cocos out" % island_number, three.inventory.count_id(&"coco") == 2 and raft.locker.contents.count_id(&"coco") == 0, "hand %d, locker %d, %s" % [three.inventory.count_id(&"coco"), raft.locker.contents.count_id(&"coco"), answer])
	await _compare("island%d_locker_taken" % island_number)


## Host: everyone in `peers` beside the raft at 100; client `sender` launches it.
func _host_launch(island_number: int, peers: Array[int], sender: int) -> bool:
	var raft := _raft()
	if not _check("island %d: a raft to launch" % island_number, raft != null):
		return false
	raft.integrity = raft.max_integrity
	for i: int in peers.size():
		_body(peers[i]).global_position = raft.global_position + Vector2(TILE * (0.5 * float(i) - 0.5), 0.0)
	_hooked("island %d: %s beside the raft at full" % [island_number, peers])
	var routes := _routes()
	var heard: Array[String] = []
	var on_seen := func(_id: StringName, peer: int) -> void: heard.append("seen %d" % peer)
	var on_refused := func(_id: StringName, peer: int) -> void: heard.append("refused %d" % peer)
	routes.launch_seen.connect(on_seen)
	routes.launch_refused.connect(on_refused)
	var answer: Dictionary
	if sender == 0:
		session.start_route(&"raft")
		answer = {}
	else:
		answer = await _ask(sender, "route", {"id": "raft"}, 40.0)
	var gone := func() -> bool:
		for peer: int in peers:
			if not session.has_left(peer):
				return false
		return true
	var ok: bool = await _wait_for("the launch", gone, 20.0)
	if not ok:
		_note("launch report: %s; heard %s; %s" % [_launch_report(_peer_of(sender) if sender > 0 else _me()), heard, answer])
	if is_instance_valid(routes):
		routes.launch_seen.disconnect(on_seen)
		routes.launch_refused.disconnect(on_refused)
	return _check("island %d: the raft carried %s" % [island_number, peers], ok)


func _launch_report(peer: int) -> String:
	var routes := _routes()
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var sender := _body(peer)
	var parts: PackedStringArray = []
	parts.append("discovered %s" % routes.is_discovered(&"raft"))
	parts.append("left %s" % routes.has_left(peer))
	parts.append("anchor %s" % routes._anchor(route, sender))
	parts.append("can_start %s" % RouteLauncher.can_start(route, sender))
	parts.append("refused %s" % routes.raft_refused(route))
	var seer: Creature = LaunchSight.seen_in(session, sender.global_position)
	parts.append("seen by %s" % (seer.data.id if seer != null else &"nobody"))
	parts.append("sender at %s, raft at %s" % [sender.global_position, _raft().global_position if _raft() != null else Vector2.INF])
	return ", ".join(parts)


## Host: sets the shared clock to `seconds` of today (a later hour) and tells every client.
func _set_clock(seconds: float) -> void:
	var clock: DayClock = WeatherManager.sky.clock
	var day: int = clock.day if seconds > clock.time_of_day_s else clock.day + 1
	clock.set_time(seconds, day)
	WeatherManager.sky.advance(0.001)
	session.send_sky()
	_hooked("the clock at %.0f s of day %d" % [seconds, day])


## Host (coop-party-run): the fishing boat: after dusk, a fire lit by client 1's player at the
## shore, client 1 hails it; everyone within its reach goes. A boat that does not stop that hour is
## hailed again in its next hour.
func _host_fishing_boat(island_number: int) -> bool:
	_routes_done.append(&"fishing_boat")
	var boat := _sighting(&"fishing_boat")
	var peers: Array[int] = _live_peers()
	var fire_recipe := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	var lit_fire: bool = false
	for attempt: int in 4:
		_set_clock(AFTER_DUSK_S if attempt % 2 == 0 else BEFORE_DAWN_S)
		await _seconds(1.0)
		var shore: Vector2 = _shore_by(boat.global_position)
		for i: int in peers.size():
			_body(peers[i]).global_position = shore + Vector2(TILE * 0.4 * float(i), 0.0)
		if not lit_fire:
			session.spawn_structure(fire_recipe, shore + Vector2(-TILE * 0.5, 0.0))
			lit_fire = true
			_hooked("island %d: a lit fire beside client 1's player at the shore" % island_number)
		_hooked("island %d: %s on the shore by the boat" % [island_number, peers])
		await _seconds(1.0)
		_routes().discover_check()
		if attempt == 0:
			await _compare("island%d_boat_in_sight" % island_number)
		var passed: Array[int] = []
		var on_passed := func(_id: StringName, peer: int) -> void: passed.append(peer)
		_routes().carrier_passed.connect(on_passed)
		var answer: Dictionary = await _ask(1, "route", {"id": "fishing_boat"}, 30.0)
		if is_instance_valid(_routes()):
			_routes().carrier_passed.disconnect(on_passed)
		if bool(answer.get("left", false)):
			var everyone := func() -> bool:
				for peer: int in peers:
					if not session.has_left(peer):
						return false
				return true
			return _check("island %d: the fishing boat stopped and carried %s" % [island_number, peers], await _wait_for("everyone aboard", everyone, 10.0), str(answer))
		_note("island %d: the boat did not take them (passed %s, %s); its next hour" % [island_number, passed, answer])
	_check("island %d: the fishing boat stopped in one of four hours" % island_number, false)
	return await _host_launch(island_number, peers, 1)


## Host (coop-party-run): the dolphins: at dawn, in calm weather, everyone rested by the pod; client
## 1 follows it and every swimmer goes.
func _host_dolphins(island_number: int) -> bool:
	_routes_done.append(&"dolphins")
	var pod := _sighting(&"dolphins")
	var peers: Array[int] = _live_peers()
	await _wait_out_weather(island_number)
	_set_clock(DAWN_S)
	# Rolls are off, but a squall the last crossing warned can still run here; the pod needs calm.
	WeatherManager.sky.weather.start_weather(WeatherCycle.DEFAULT_ID)
	for i: int in peers.size():
		var player := _body(peers[i])
		player.meters.energy = 95.0
		player.global_position = _shore_by(pod.global_position) + Vector2(TILE * 0.4 * float(i), 0.0)
	_hooked("island %d: %s rested beside the pod at dawn" % [island_number, peers])
	await _seconds(1.5)
	_routes().discover_check()
	await _compare("island%d_pod_in_sight" % island_number)
	var answer: Dictionary = await _ask(1, "route", {"id": "dolphins"}, 30.0)
	if not bool(answer.get("left", false)):
		# Say why the host refused, then set the dawn and the places again and ask once more.
		_note("island %d: dolphins refused: %s" % [island_number, _route_why(&"dolphins", _peer_of(1), pod)])
		await _wait_out_weather(island_number)
		_set_clock(DAWN_S)
		WeatherManager.sky.weather.start_weather(WeatherCycle.DEFAULT_ID)
		for i: int in peers.size():
			var again := _body(peers[i])
			again.meters.energy = 95.0
			again.global_position = _shore_by(pod.global_position) + Vector2(TILE * 0.4 * float(i), 0.0)
		await _seconds(1.0)
		answer = await _ask(1, "route", {"id": "dolphins"}, 30.0)
	var everyone := func() -> bool:
		for peer: int in peers:
			if not session.has_left(peer):
				return false
		return true
	if _check("island %d: everyone follows the dolphins" % island_number, bool(answer.get("left", false)) and await _wait_for("every swimmer gone", everyone, 10.0), "%s, left %s" % [answer, peers.map(func(p: int) -> bool: return session.has_left(p))]):
		return true
	var still: Array[int] = []
	for peer: int in peers:
		if not session.has_left(peer):
			still.append(peer)
	return await _host_launch(island_number, still, 0)


## Host: the dolphins pass only under a clear sky. Rolls are pinned off, but a squall warned at sea
## (Crossing) still falls on the island it reaches; this waits it out (it ends by itself, into a
## clear brisa) and any warned weather with it, keeping the meters up meanwhile.
func _wait_out_weather(island_number: int) -> void:
	var weather: WeatherCycle = WeatherManager.sky.weather
	var clear := func() -> bool: return weather.pending == null and weather.current != null and weather.current.is_clear
	if clear.call():
		return
	var was: StringName = weather.pending.id if weather.pending != null else weather.current.id
	var started_s: float = Time.get_ticks_msec() / 1000.0
	var waited: bool = await _wait_for("a clear sky", clear, 400.0, true)
	_note("island %d: waited %.0f s for the %s to pass (%s)" % [island_number, Time.get_ticks_msec() / 1000.0 - started_s, was, "clear" if waited else "still not clear"])


## Host: what a refused sighting route reads on the host, for the log.
func _route_why(id: StringName, peer: int, sighting: RouteSighting) -> String:
	var routes := _routes()
	var player := _body(peer)
	if routes == null or player == null:
		return "no routes or no player"
	var route := GameState.content.get_entry(&"routes", id) as RouteData
	var clock: DayClock = WeatherManager.sky.clock
	return "time %.1f s (phase %d), weather %s, discovered %s, starts %s, rides %s, ready %s, left %s, downed %s, captive %s, energy %.0f, %.1f px from the sighting (board %.0f px)" % [
			clock.time_of_day_s, clock.phase(), WeatherManager.sky.weather.current.id if WeatherManager.sky.weather.current != null else &"none",
			routes.is_discovered(id), RouteLauncher.can_start(route, player), ConditionCheck.all_hold(route.rider_requirements, player),
			routes.carrier_ready(route), session.has_left(peer), player.meters.downed, player.captive, player.meters.energy,
			player.global_position.distance_to(sighting.global_position), route.board_radius_tiles * PlayerBody.TILE_SIZE]


## Host (coop-party-run): the turtle: client 1 frees Vieja from the net and feeds her three fish, and
## rides her with the nearest player, client 2 (two seats); the host and the others take the raft.
## The two who rode wait on the next island's shore for the rest.
func _host_turtle(island_number: int) -> bool:
	_routes_done.append(&"turtle")
	var vieja := _sighting(&"turtle")
	var one := _body(_peer_of(1))
	var shore: Vector2 = _shore_by(vieja.global_position)
	one.global_position = shore
	_hooked("island %d: client 1's player beside Vieja in the net" % island_number)
	await _seconds(0.5)
	_routes().discover_check()
	var freed: Dictionary = await _ask(1, "hold", {"until": "freed"}, 30.0)
	if not _check("island %d: client 1 freed Vieja" % island_number, vieja.freed, str(freed)):
		return await _host_launch(island_number, _live_peers(), 1)
	one.inventory.add(&"fish_raw", 3)
	_hooked("island %d: client 1's player holds 3 raw fish" % island_number)
	var fed: Dictionary = await _ask(1, "feed", {"count": 3}, 40.0)
	if not _check("island %d: client 1 fed Vieja three fish" % island_number, vieja.fed >= 3, "fed %d, %s" % [vieja.fed, fed]):
		return await _host_launch(island_number, _live_peers(), 1)
	await _compare("island%d_vieja_ready" % island_number)
	var riders: Array[int] = [_peer_of(1)]
	var second: int = _peer_of(2) if _peer_of(2) != 0 else _me()
	riders.append(second)
	_body(second).global_position = shore + Vector2(TILE * 0.5, 0.0)
	var stayers: Array[int] = []
	for peer: int in _live_peers():
		if not riders.has(peer):
			stayers.append(peer)
			_body(peer).global_position = _raft().global_position if _raft() != null else shore + Vector2(TILE * 8.0, 0.0)
	_hooked("island %d: %s beside Vieja, %s far off" % [island_number, riders, stayers])
	await _seconds(0.5)
	# uno-se-apura: with a friend left ashore the first press only asks; the second one leaves.
	var asks: bool = not stayers.is_empty()
	var answer: Dictionary = await _ask(1, "route", {"id": "turtle", "asks": asks}, 30.0)
	_check("island %d: the first press %s" % [island_number, "asks about who stays" if asks else "leaves"], bool(answer.get("asked", false)) == asks, str(answer))
	var two_gone := func() -> bool: return session.has_left(riders[0]) and session.has_left(riders[1])
	_check("island %d: client 1 and the nearest ride Vieja" % island_number, bool(answer.get("left", false)) and await _wait_for("both riders gone", two_gone, 10.0), "%s, left %s" % [answer, riders.map(func(p: int) -> bool: return session.has_left(p))])
	_check("island %d: the others keep the island" % island_number, stayers.all(func(p: int) -> bool: return not session.has_left(p)), str(stayers))
	await _seconds(1.0)
	await _compare("island%d_vieja_gone" % island_number)
	if stayers.is_empty():
		return true
	return await _host_launch(island_number, stayers, 0 if stayers.has(_me()) else _slot_with(stayers[0]))


## The land cell beside the water cell at `at` (a sighting's), as a position; `at` when none.
func _shore_by(at: Vector2) -> Vector2:
	var cell := Vector2i((at / TILE).floor())
	for step: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		if not TerrainQuery.is_water(session.terrain.terrain_at(cell + step)):
			return IslandLayout.cell_center(cell + step)
	return at


func _slot_with(peer: int) -> int:
	for which: int in range(1, party):
		if _peer_of(which) == peer:
			return which
	return 0


func _item_with_tag(tag: int) -> StringName:
	for id: StringName in [&"driftwood", &"rope", &"inner_tube", &"tire", &"plastic_jug", &"cloth", &"tarp", &"hardwood", &"nails", &"resin"]:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item != null and item.tags.has(tag):
			return id
	return &""


## Host: the crossing after island `island_number`.
func _host_crossing(island_number: int) -> bool:
	var launched := func() -> bool: return not shell.crossings.is_empty() or shell.flow == GameShell.Flow.SUMMARY
	if not await _wait_for("the crossing", launched, 20.0):
		return false
	if shell.flow == GameShell.Flow.SUMMARY:
		return true
	for node: Node in shell.crossings:
		var crossing := node as Crossing
		if crossing == null or not is_instance_valid(crossing):
			continue
		if not _sea_worked and crossing.integrity.intact() and not crossing.is_board_route() and crossing.peers().has(_peer_of(1)):
			_sea_worked = true
			await _host_sea_work(island_number, crossing)
		elif quiet_sea or island_number <= QUIET_CROSSINGS:
			crossing.plan = CrossingPlan.create(QUIET_CROSSING_S)
			_hooked("crossing %d (%s): a quiet %d s sea" % [island_number, crossing.name, int(QUIET_CROSSING_S)])
		else:
			_note("crossing %d (%s): the rolled sea, %.0f s, %d beats" % [island_number, crossing.name, crossing.plan.length_s, crossing.plan.events.size()])
			_lie_flat_through_the_cutter(crossing)
	await _seconds(8.0)
	if shell.crossings.any(func(node: Node) -> bool: return is_instance_valid(node) and not (node as Crossing).finished):
		await _compare("crossing%d_mid" % island_number)
	return true


## Host: the clients' work at sea, on the run's first raft: every client aboard ties down and unties,
## client 1 plugs a leak, and the last client aboard shoos a shark's fin. The rest of the sea is quiet;
## each client makes its own plan as quiet as the host's, so the pass added late has the same number
## on every peer.
func _host_sea_work(island_number: int, crossing: Crossing) -> void:
	crossing.plan = CrossingPlan.create(WORK_CROSSING_S)
	_hooked("crossing %d (%s): a quiet %d s sea with a leak and a shark" % [island_number, crossing.name, int(WORK_CROSSING_S)])
	await _seconds(1.0)
	var hands: Array[int] = []
	for which: int in _live_slots():
		if crossing.peers().has(_peer_of(which)):
			hands.append(which)
	for work: String in ["tie", "untie"]:
		var wanted: Crossing.Rider = Crossing.Rider.TIED if work == "tie" else Crossing.Rider.ABOARD
		for which: int in hands:
			_body(_peer_of(which)).global_position = crossing.deck_center()
		await _ask_all(hands, "sea", {"work": work}, 20.0)
		for which: int in hands:
			var state: Crossing.Rider = crossing.rider_state(_peer_of(which))
			_check("crossing %d: client %d's press: %s" % [island_number, which, work], state == wanted, Crossing.Rider.keys()[state])
	var leak: int = crossing.leaks.open(0, false, crossing.tuning.max_leaks)
	crossing._dirty = true
	crossing._sync_plug_points()
	_body(_peer_of(1)).global_position = crossing.leak_position(crossing.leaks.get_leak(leak))
	await _ask(1, "sea", {"work": "plug", "id": leak}, 20.0)
	_check("crossing %d: client 1 plugged the leak" % island_number, crossing.leaks.get_leak(leak).is_empty(), "%d open" % crossing.leaks.list.size())
	var last: int = hands[hands.size() - 1]
	var strike_s: float = crossing.elapsed_s + WORK_SHARK_S
	var index: int = crossing.plan.append_late(CrossingBeat.create(strike_s, CrossingBeat.Kind.SHARK_PASS, 0, CrossingBeat.Side.EAST))
	crossing._dirty = true
	if not await _wait_for("the shark's fin", func() -> bool: return crossing.fins.has(index), WORK_SHARK_S):
		return
	var deck: Rect2 = crossing.deck_rect().grow(-TILE * 0.25)
	_body(_peer_of(last)).global_position = (crossing.fins[index] as Vector2).clamp(deck.position, deck.end)
	await _ask(last, "sea", {"work": "shoo", "id": index}, 20.0)
	_check("crossing %d: client %d shooed the shark" % [island_number, last], crossing.shooed.has(index), "struck at %.1f, now %.1f" % [strike_s, crossing.elapsed_s])


## devuelto-para-todos: the run checks replication, not the cutter's ram (the final crossing's last
## pass ended the run as devuelto in a CI run), so on a crossing the cutter sweeps every rider lies flat
## (tied) from the launch until the pass is over, as a careful party does: a flat raft never shows to
## the beam, and a squall throws no tied rider off. Then they sit up. Every physics frame, because the
## beam spots a raft in 0.6 s.
func _lie_flat_through_the_cutter(crossing: Crossing) -> void:
	var beat := CutterPass.beat_of(crossing.plan)
	if beat == null or beat.extra == CrossingBeat.CUTTER_IN_PORT:
		return
	_hooked("%s: the riders lie flat until the cutter has gone" % crossing.name)
	while is_instance_valid(crossing) and not crossing.finished and not done:
		var phase := crossing.cutter.phase(crossing)
		var gone: bool = phase in [CrossingCutter.Phase.PASSED, CrossingCutter.Phase.LOST, CrossingCutter.Phase.CAUGHT]
		for peer: int in crossing.peers():
			if gone:
				crossing.untie(peer)
			else:
				crossing.tie(peer)
		if gone:
			_note("%s: the cutter's pass ended %s" % [crossing.name, CrossingCutter.Phase.keys()[phase]])
			return
		await get_tree().physics_frame


## Host: on the players' meters and the vessels, every second, while the run lasts: the run checks
## replication, not survival.
func _keep_meters_up() -> void:
	while _keep_up and not done:
		await _seconds(1.0)
		if _hooks_held or not _live():
			continue
		for peer: int in session.peer_ids():
			var player := _body(peer)
			if player == null or player.meters.dead:
				continue
			if (player.meters.downed or player.meters.last_stand) and not _let_down and not session.is_dropped(peer):
				# Down by the sea or a creature, not by a hook: noted, and stood up again.
				_note("player %d went down (%s, last harm %s) on island %d%s; stood up again" % [peer, player.meters._down_cause, player.meters._last_harm, _island_index(), " at sea" if session.has_left(peer) else ""])
				player.meters.revive()
				player.set_downed(false)
				player.meters.health = minf(player.meters.health_max, 80.0)
				continue
			if player.meters.downed or player.meters.last_stand:
				continue
			for meter: String in ["thirst", "hunger"]:
				if float(player.meters.get(meter)) < 30.0:
					player.meters.set(meter, 80.0)
			if player.meters.health < 50.0:
				player.meters.health = minf(player.meters.health_max, 80.0)
			if player.meters.energy < 30.0:
				player.meters.energy = 80.0
		for node: Node in shell.crossings:
			var crossing := node as Crossing
			if crossing != null and is_instance_valid(crossing) and not crossing.finished and crossing.integrity.value < 60.0 and crossing.integrity.has_integrity():
				crossing.integrity.repair(40.0)
				crossing.touch()


## Host: the summary on every peer, and every profile counted the landing.
func _host_summary() -> void:
	_keep_up = false
	var shown := func() -> bool: return shell.flow == GameShell.Flow.SUMMARY
	_check("the host shows the summary", await _wait_for("the summary", shown, 30.0))
	_flag("finished", {"summary": true})
	await _seconds(3.0)
	var reached: int = Journey.island_count()
	var mine := _profile_report()
	_check_profile(0, mine, reached)
	for which: int in range(1, party):
		var answered: Variant = await _wait_flag("summary_c%d" % which, 90.0)
		if answered == null:
			continue
		_check("client %d shows the summary too" % which, int((answered as Dictionary).get("flow", -1)) == GameShell.Flow.SUMMARY, str(answered))
		_check_profile(which, (answered as Dictionary).get("profile", {}), reached)


## This program's profile as the run left it.
func _profile_report() -> Dictionary:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	return {
		"runs": perfil.runs, "landings": perfil.landings, "level": perfil.experiencia_level,
		"puntos": perfil.puntos, "best": perfil.best_island, "keepsakes": Array(perfil.keepsakes),
		"fishing": perfil.carried_xp.get(DataEnums.Skill.FISHING, 0),
	}


func _check_profile(which: int, report: Dictionary, reached: int) -> void:
	var who: String = NAMES[which]
	_check("%s's profile counts one run, landed" % who, int(report.get("runs", 0)) == 1 and int(report.get("landings", 0)) == 1, str(report))
	_check("%s's profile banked a point per island" % who, int(report.get("puntos", 0)) == reached and int(report.get("best", 0)) == reached, str(report))
	_check("%s's landing opened the almendrón key" % who, (report.get("keepsakes", []) as Array).has("llave_almendron"), str(report))
	var level: int = maxi((HOST_LEVEL if which == 0 else 0) - 2, 0)
	_check("%s's Experiencia level fell with the landing" % who, int(report.get("level", -1)) == level, str(report))
	if which == 1:
		_check("%s kept its fishing XP, and more" % who, int(report.get("fishing", 0)) >= CARRIED_FISHING_XP, str(report))


func _wait_run(timeout_s: float) -> bool:
	var ready := func() -> bool:
		if shell.flow != GameShell.Flow.RUN or shell.session == null:
			return false
		session = shell.session
		session.clock = _clock_s
		return session.body(session.multiplayer.get_unique_id()) != null
	return await _wait_for("the run", ready, timeout_s)


# --- the client ---------------------------------------------------------------------------------

func _client() -> void:
	if slot == 3 and not resume:
		# Client 3 joins the run already under way, when the host says.
		if await _wait_flag("join_3", 1200.0) == null:
			return
	if not await _join():
		return
	_check("joined 127.0.0.1:%d and in the run" % port, not session.multiplayer.is_server())
	NetManager.host_lost.connect(func() -> void: _note("the host was lost (flow %d)" % shell.flow))
	var until: int = Time.get_ticks_msec() + int(deadline_s * 1000.0)
	while Time.get_ticks_msec() < until:
		_serve()
		if _read_flag("finished") != null or shell.flow == GameShell.Flow.SUMMARY:
			break
		if _read_flag("host_over") != null:
			# Its run ended on a failed check: nobody is left to ask this program for anything.
			_note("the host's program is over")
			return
		await get_tree().physics_frame
	var finished: Variant = _read_flag("finished")
	if finished is Dictionary and not bool((finished as Dictionary).get("summary", true)):
		return
	var summary := func() -> bool: return shell.flow == GameShell.Flow.SUMMARY
	await _wait_for("the summary here", summary, 60.0)
	await _seconds(3.0)
	_flag("summary_c%d" % slot, {"flow": shell.flow, "profile": _profile_report()})


## Joins the host and tells it which peer this program is.
func _join() -> bool:
	shell._join("127.0.0.1", port)
	if not await _wait_run(120.0):
		return false
	_quiet_input()
	_flag("peer_%d" % slot, {"peer": _me()})
	return true


## Client: answers snapshot requests and starts the host's next task, one at a time.
func _serve() -> void:
	if mode == "host":
		return
	_answer_snapshots()
	if _busy or not _live():
		return
	if not resume and slot == 2 and FileAccess.file_exists(dir.path_join("ask_2_crash.json")) and not _stale.has("ask_2_crash.json"):
		_crash()
		return
	var next: int = -1
	var prefix: String = "ask_%d_" % slot
	for file: String in DirAccess.get_files_at(dir):
		if not file.begins_with(prefix) or not file.ends_with(".json") or _stale.has(file):
			continue
		var serial_text: String = file.trim_prefix(prefix).trim_suffix(".json")
		if not serial_text.is_valid_int():
			continue
		var serial: int = int(serial_text)
		if not _answered.has(serial) and (next < 0 or serial < next):
			next = serial
	if next < 0:
		return
	var task: Variant = _read_flag("ask_%d_%d" % [slot, next])
	if not task is Dictionary:
		return
	_answered[next] = true
	_busy = true
	_run_task(next, task as Dictionary)


func _run_task(serial: int, task: Dictionary) -> void:
	var act: String = str(task.get("act", ""))
	var answer: Dictionary = {}
	match act:
		"fight":
			answer = await _do_fight(str(task.name))
		"tiger":
			answer = await _do_tiger()
		"take":
			answer = await _do_take(str(task.name), StringName(str(task.id)))
		"eat":
			answer = await _do_eat(StringName(str(task.id)))
		"revive":
			answer = await _do_revive(int(task.target))
		"give":
			answer = await _do_give(StringName(str(task.id)), int(task.target))
		"rejoin":
			answer = await _do_rejoin()
		"hold":
			answer = await _do_hold(str(task.until))
		"fit":
			answer = await _do_fit(StringName(str(task.recipe)))
		"stow":
			answer = await _do_stow(StringName(str(task.id)))
		"take_locker":
			answer = await _do_take_locker(StringName(str(task.id)))
		"sea":
			answer = await _do_sea(str(task.work), int(task.get("id", 0)))
		"feed":
			answer = await _do_feed(int(task.count))
		"route":
			answer = await _do_route(StringName(str(task.id)), bool(task.get("asks", false)))
		_:
			_check("a known task", false, act)
	_intent()
	_flag("done_%d_%d" % [slot, serial], answer)
	_busy = false


## The host asked this program to die without a word (a crash): the run script starts it again.
func _crash() -> void:
	print(CRASH_MARK)
	OS.kill(OS.get_process_id())


func _do_fight(creature_name: String) -> Dictionary:
	var seen := func() -> bool: return _creature(creature_name) != null
	if not await _wait_for("the creature here", seen, 10.0):
		return {"saw_gone": false, "why": "never saw it"}
	var swings: int = 0
	var gone := func() -> bool:
		var creature := _creature(creature_name)
		return creature == null or creature.slain
	# The creature moves (its brain runs on the host): the player steps up to it before each swing.
	var reach_px: float = TILE * 0.9
	while not gone.call() and swings < 60:
		var creature := _creature(creature_name)
		var me := _body(_me())
		var gap: Vector2 = creature.global_position - me.global_position
		if gap.length() > reach_px:
			_intent(gap.normalized())
			await _seconds(0.1)
			continue
		_intent()
		session.attack()
		swings += 1
		await _seconds(0.9)
	_intent()
	await _seconds(0.5)
	return {"saw_gone": gone.call(), "swings": swings}


func _do_tiger() -> Dictionary:
	await _seconds(1.0)
	for i: int in 3:
		session.attack()
		await _seconds(1.0)
	return {"blows": 3}


## One job aboard, where the host put this player: "tie" down, "untie", "plug" leak `id` or "shoo" the
## shark pass of beat `id`. Answers once this peer sees it done.
func _do_sea(work: String, id: int) -> Dictionary:
	var crossing: Crossing = null
	for node: Node in shell.crossings:
		var each := node as Crossing
		if each != null and is_instance_valid(each) and each.peers().has(_me()):
			crossing = each
	if not _check("this player rides a crossing here", crossing != null):
		return {"done": false}
	if crossing.plan == null or crossing.plan.length_s != WORK_CROSSING_S:
		crossing.plan = CrossingPlan.create(WORK_CROSSING_S)
	var shown := func() -> bool: return true
	var ready: Callable
	match work:
		"tie":
			ready = func() -> bool: return crossing.rider_state(_me()) == Crossing.Rider.TIED
		"untie":
			ready = func() -> bool: return crossing.rider_state(_me()) == Crossing.Rider.ABOARD
		"plug":
			shown = func() -> bool: return not crossing.leaks.get_leak(id).is_empty()
			ready = func() -> bool: return crossing.leaks.get_leak(id).is_empty()
		"shoo":
			shown = func() -> bool: return crossing.fins.has(id)
			ready = func() -> bool: return crossing.shooed.has(id)
		_:
			return {"done": false, "why": "unknown " + work}
	if not _check("this peer sees what to %s" % work, await _wait_for("what to %s here" % work, shown, 5.0)):
		return {"done": false}
	await _seconds(0.3)
	return {"done": _check("this peer sees its press at sea: %s" % work, await _press_until(ready, 10.0, 3.5))}


func _do_take(item_name: String, id: StringName) -> Dictionary:
	var here := func() -> bool: return session.pickups.get_node_or_null(NodePath(item_name)) != null
	await _wait_for("the %s here" % id, here, 10.0)
	var before: int = _body(_me()).inventory.count_id(id)
	_intent(Vector2.ZERO, true)
	var took := func() -> bool: return _body(_me()).inventory.count_id(id) > before
	var ok: bool = _check("the %s in this player's hands" % id, await _wait_for("the %s in hand here" % id, took, 20.0))
	if not ok:
		var me := _body(_me())
		_note("the %s not taken: intent held %s, sent up to %d, %d unacknowledged, the host acknowledged %d, the %s here %s" % [id, me.intent.interact_held, me.net.buffer.last_seq, me.net.buffer.size(), me.net.net_ack_seq, id, here.call()])
	_intent()
	return {"took": ok}


func _do_eat(id: StringName) -> Dictionary:
	var has := func() -> bool: return _body(_me()).inventory.count_id(id) > 0
	if not await _wait_for("the %s in hand here" % id, has, 10.0):
		return {"ate": false}
	var before: int = _body(_me()).inventory.count_id(id)
	var item := _body(_me()).inventory.item_for(id)
	var use_index: int = 0
	if item != null:
		for i: int in item.uses.size():
			if item.uses[i] != null and item.uses[i].action == ItemUseData.UseAction.EAT:
				use_index = i
				break
	session.use_item(_slot_of(id), use_index)
	var ate := func() -> bool: return _body(_me()).inventory.count_id(id) < before
	return {"ate": _check("this peer sees the %s eaten" % id, await _wait_for("the %s gone here" % id, ate, 10.0))}


func _do_revive(target: int) -> Dictionary:
	var down := func() -> bool: return _body(target) != null and _body(target).meters.downed
	_check("this peer sees player %d down" % target, await _wait_for("player %d down here" % target, down, 10.0))
	var slot_index: int = _slot_of(&"suero_casero")
	var item := _body(_me()).inventory.item_for(&"suero_casero")
	var use_index: int = UsePlan.first_reviving_use(item, true) if item != null else -1
	if not _check("this player holds a suero with a reviving use", slot_index >= 0 and use_index >= 0, "slot %d, use %d" % [slot_index, use_index]):
		return {"used": false}
	session.use_item(slot_index, use_index, target)
	var up := func() -> bool: return _body(target) != null and not _body(target).meters.downed
	return {"used": true, "up": _check("this peer sees player %d up" % target, await _wait_for("player %d up here" % target, up, 20.0))}


func _do_give(id: StringName, target: int) -> Dictionary:
	var slot_index: int = _slot_of(id)
	if not _check("this player holds a %s to give" % id, slot_index >= 0):
		return {"given": false}
	session.give_item(slot_index, target)
	await _seconds(1.0)
	return {"given": true}


func _do_rejoin() -> Dictionary:
	var old: int = _me()
	shell.back_to_title()
	session = null
	await get_tree().create_timer(2.0).timeout
	_check("left for the title", shell.flow == GameShell.Flow.TITLE, str(shell.flow))
	if not await _join():
		return {"back": false}
	_check("back in the run as a new peer on %s" % _island_id(), _me() != old, "%d -> %d" % [old, _me()])
	await _seconds(1.0)
	return {"back": true, "old": old, "new": _me()}


## Holds interact where the host put this player until `until` holds: "raft" built, a fitting on the
## raft ("fit:<id>"), the stove lit, or Vieja freed.
func _do_hold(until: String) -> Dictionary:
	var ready: Callable
	match until:
		"raft":
			ready = func() -> bool: return _raft() != null
		"stove":
			ready = func() -> bool: return _raft() != null and _raft().stove != null and _raft().stove.lit
		"freed":
			ready = func() -> bool: return _sighting(&"turtle") != null and _sighting(&"turtle").freed
		_:
			if until.begins_with("fit:"):
				var id := StringName(until.trim_prefix("fit:"))
				ready = func() -> bool: return _raft() != null and _raft().fittings.has(id)
			else:
				return {"done": false, "why": "unknown " + until}
	await _seconds(0.5)
	# Freeing Vieja is one 8 s hold by hand: let go before it ends and it starts over. The raft site
	# becomes the raft under this player's hands: presses shorter than its launch hold (suelta-a-tiempo).
	var press_s: float = 2.5
	match until:
		"freed":
			press_s = 12.0
		"raft":
			press_s = BUILD_PRESS_S
	var ok: bool = _check("this peer sees '%s' after holding" % until, await _press_until(ready, 200.0, press_s))
	return {"done": ok}


## Chooses fitting `recipe_id` at the raft (its job opens) and works it until it is on the raft.
func _do_fit(recipe_id: StringName) -> Dictionary:
	var raft := _raft()
	if raft == null:
		return {"done": false, "why": "no raft here"}
	var at := func() -> bool: return _body(_me()).global_position.distance_to(raft.work_point.global_position) < PlayerBody.HOLD_REACH_PX
	await _wait_for("at the work point here", at, 10.0)
	session.craft(recipe_id, session.get_path_to(raft))
	var opened := func() -> bool: return raft.job != null and is_instance_valid(raft.job) and raft.job.recipe != null and raft.job.recipe.id == recipe_id
	if not _check("this peer sees the %s job open" % recipe_id, await _wait_for("the %s job here" % recipe_id, opened, 10.0)):
		return {"done": false}
	return await _do_hold("fit:" + String(recipe_id))


func _do_stow(id: StringName) -> Dictionary:
	var raft := _raft()
	var has := func() -> bool: return _body(_me()).inventory.count_id(id) > 0 and raft != null and raft.locker != null
	if not await _wait_for("a %s in hand and a locker here" % id, has, 10.0):
		return {"stowed": false}
	session.cajon_put(raft.locker, _slot_of(id))
	var stowed := func() -> bool: return _body(_me()).inventory.count_id(id) == 0 and raft.locker.contents.count_id(id) > 0
	return {"stowed": _check("this peer sees the %s in the locker" % id, await _wait_for("the %s stowed here" % id, stowed, 10.0))}


func _do_take_locker(id: StringName) -> Dictionary:
	var raft := _raft()
	if raft == null or raft.locker == null:
		return {"taken": false, "why": "no locker here"}
	var stocked := func() -> bool: return raft.locker.contents.count_id(id) > 0
	if not await _wait_for("the %s in the locker here" % id, stocked, 10.0):
		return {"taken": false}
	var index: int = -1
	for i: int in raft.locker.contents.slots.size():
		var stack: InventorySlot = raft.locker.contents.slots[i]
		if stack != null and stack.item_id == id:
			index = i
			break
	session.cajon_take(raft.locker, index)
	var taken := func() -> bool: return _body(_me()).inventory.count_id(id) > 0 and raft.locker.contents.count_id(id) == 0
	return {"taken": _check("this peer sees the %s taken out" % id, await _wait_for("the %s taken here" % id, taken, 10.0))}


## Feeds Vieja one fish a press until she has had `count`.
func _do_feed(count: int) -> Dictionary:
	var vieja := _sighting(&"turtle")
	if vieja == null:
		return {"fed": 0}
	var fish := func() -> bool: return _body(_me()).inventory.count_id(&"fish_raw") >= count - vieja.fed
	await _wait_for("the fish in hand here", fish, 10.0)
	for press: int in count * 4:
		if vieja.fed >= count:
			break
		# Each fish is a hold of RouteSighting.HOLD_S, so hold past it.
		_intent(Vector2.ZERO, true)
		await _seconds(RouteSighting.HOLD_S + 0.6)
		_intent()
		await _seconds(0.4)
	var full := func() -> bool: return vieja.fed >= count
	_check("this peer sees Vieja fed %d fish" % count, await _wait_for("Vieja fed here", full, 5.0), "fed %d" % vieja.fed)
	return {"fed": vieja.fed}


## Asks the host to start route `id` for this player; `left` once it is at sea. `asks`: friends stay ashore, so the first
## press must only ask (`asked`), and the second one leaves.
func _do_route(id: StringName, asks: bool = false) -> Dictionary:
	await _seconds(0.5)
	session.start_route(id)
	var gone := func() -> bool: return session.has_left(_me())
	var asked: bool = false
	if asks:
		# uno-se-apura: who stays ashore is asked about once, so nobody has left yet; the same press again leaves.
		await _seconds(1.5)
		asked = not session.has_left(_me())
		if asked:
			session.start_route(id)
	var left: bool = await _wait_for("at sea by %s here" % id, gone, 15.0, true)
	return {"left": left, "asked": asked}


func _report_and_quit() -> void:
	if done:
		return
	done = true
	if mode == "host":
		_flag("host_over", {})
	var errors: PackedStringArray = collector.error_list()
	for text: String in errors:
		print("COOPRUN engine error: ", text)
	_check("no engine or script errors logged", errors.is_empty(), "%d error(s)" % errors.size())
	if language_watch != null:
		_check("every line on the screen is in its own language (%s)" % language, language_watch.wrong.is_empty() and not language_watch.seen.is_empty(), str(language_watch.wrong))
		if _print_words:
			for text: String in language_watch.seen:
				print("WORDS %s\t%s\t%s" % [language, text.c_escape(), language_watch.seen[text]])
	print("COOPRUN summary %s: %d passed, %d failed" % [_who(), passes, fails])
	get_tree().quit(0 if fails == 0 else 1)
