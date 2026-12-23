extends Node
## aguante: many short co-op runs one after another between two real processes over ENet, in real time,
## taking the ways out in turns: both die and the host picks "Otra vez" (the party stays connected), the
## host abandons in the middle of a crossing and hosts again, the client abandons there, joins the same
## run again, and then both die and go home.
##   godot --headless --path game res://tests/manual/endurance_coop.tscn -- --mode=host --port=7795 [--cycles=9]
##   godot --headless --path game res://tests/manual/endurance_coop.tscn -- --mode=client --port=7795 [--cycles=9]
## Each side prints "AGUANTE title ..." with nothing of a run alive (objects, nodes, orphans, resources,
## static memory), "AGUANTE FAIL ..." for a check that failed, and exits 1 with any. The launcher also
## reads both logs for engine errors.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const STAY_S: float = 3.0
const REST_S: float = 3.0
const WAIT_S: float = 40.0
const STOPS: Array[Array] = [[&"coast_cay", 2], [&"reef_traps", 4], [&"mangrove_maze", 4], [&"storm_family", 5]]

enum Way { REMATCH, HOST_LEAVES, CLIENT_LEAVES }

var mode: String = "host"
var port: int = 7795
var cycles: int = 9
var shell: GameShell
var fails: int = 0
var _path: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--mode="):
			mode = arg.trim_prefix("--mode=")
		elif arg.begins_with("--port="):
			port = int(arg.trim_prefix("--port="))
		elif arg.begins_with("--cycles="):
			cycles = int(arg.trim_prefix("--cycles="))
	_main.call_deferred()


func _main() -> void:
	_path = "user://aguante_%s_%d.cfg" % [mode, OS.get_process_id()]
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni" if mode == "host" else "Papo")
	config.set_value("player", "name_asked", true)
	config.set_value("display", "fullscreen", false)
	config.save(_path)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = _path
	shell.port = port
	add_child(shell)
	await _seconds(1.0)
	_read_title("start")
	for cycle: int in cycles:
		var way: Way = cycle % 3 as Way
		var ok: bool = await _host(cycle, way) if mode == "host" else await _client(cycle, way)
		print("AGUANTE cycle %d %s %s" % [cycle, Way.keys()[way], "ok" if ok else "stopped"])
		if not ok:
			break
	if shell.flow != GameShell.Flow.TITLE:
		shell.back_to_title()
	await _seconds(REST_S)
	_read_title("end")
	shell.queue_free()
	await _seconds(0.2)
	WeatherManager.stop()
	AudioManager.stop_loops()
	for path: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			if FileAccess.file_exists(path + end):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))
	print("AGUANTE done %s cycles=%d fails=%d" % [mode, cycles, fails])
	get_tree().quit(1 if fails > 0 else 0)


func _host(cycle: int, way: Way) -> bool:
	if shell.flow == GameShell.Flow.TITLE:
		shell.start_host()
	if not await _until("the client in the lobby", func() -> bool: return shell.flow == GameShell.Flow.LOBBY and shell.session != null and shell.session.roster.size() == 2):
		return false
	await _seconds(0.5)
	shell.session.begin_run()
	if not await _until("both bodies", func() -> bool: return shell.flow == GameShell.Flow.RUN and shell.session.peer_ids().size() == 2):
		return false
	await _seconds(STAY_S)
	var stop: Array = STOPS[cycle % STOPS.size()]
	shell.travel.call(&"_relocate", stop[0], stop[1])
	await _seconds(STAY_S)
	# The raft built at once, and its launch as the host tells it.
	(shell.session.get_node(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite).finish_whole()
	if not await _until("the raft", func() -> bool: return shell.session.has_node(NodePath(SandbarIsland.RAFT_NAME))):
		return false
	await _seconds(1.0)
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	var riders: Array[int] = shell.session.peer_ids()
	routes.receive_departure.rpc(&"raft", riders)
	routes.call(&"_depart", &"raft", riders)
	if not await _until("a crossing", func() -> bool: return not shell.crossings.is_empty()):
		return false
	await _seconds(STAY_S)
	if way == Way.HOST_LEAVES:
		return await _abandon(cycle)
	if way == Way.CLIENT_LEAVES:
		if not await _until("the client gone", func() -> bool: return shell.session.multiplayer.get_peers().is_empty()):
			return false
		if not await _until("the client back", func() -> bool: return not shell.session.multiplayer.get_peers().is_empty() and shell.session.peer_ids().has(shell.session.multiplayer.get_peers()[0])):
			return false
		await _seconds(STAY_S)
	for id: int in shell.session.peer_ids():
		shell.session.body(id).meters.dead = true
	if not await _until("the summary", func() -> bool: return shell.flow == GameShell.Flow.SUMMARY):
		return false
	await _seconds(REST_S)
	if way == Way.REMATCH:
		(shell.screen as SummaryScreen).restart_requested.emit()
	else:
		(shell.screen as SummaryScreen).home_requested.emit()
		await _seconds(REST_S)
		_read_title("after %d" % (cycle + 1))
	return true


func _client(cycle: int, way: Way) -> bool:
	if shell.flow == GameShell.Flow.TITLE and not await _join():
		return false
	if not await _until("the run", func() -> bool: return shell.flow == GameShell.Flow.RUN and _own() != null):
		return false
	if not await _until("the crossing", func() -> bool: return not shell.crossings.is_empty()):
		return false
	if way == Way.CLIENT_LEAVES:
		await _seconds(1.0)
		if not await _abandon(cycle) or not await _join():
			return false
		if not await _until("its player back at sea", func() -> bool: return shell.flow == GameShell.Flow.RUN and _own() != null and not shell.crossings.is_empty()):
			return false
	if way == Way.HOST_LEAVES:
		if not await _until("the host-lost window", func() -> bool: return shell.flow == GameShell.Flow.HOST_LOST):
			return false
		await _seconds(0.5)
		shell.host_lost_screen.back_requested.emit()
		await _past_the_summary()
		_read_title("after %d" % (cycle + 1))
		return true
	if not await _until("the summary", func() -> bool: return shell.flow == GameShell.Flow.SUMMARY):
		return false
	if way == Way.REMATCH:
		# al-bote: the host's "Otra vez" closes nobody's summary.
		if not await _until("\"Al bote\"", func() -> bool: return (shell.screen as SummaryScreen).restart_button.text == SummaryScreen.BOAT_TEXT):
			return false
		(shell.screen as SummaryScreen).restart_requested.emit()
		return await _until("the next lobby", func() -> bool: return shell.flow == GameShell.Flow.LOBBY)
	await _seconds(REST_S + 1.0)
	(shell.screen as SummaryScreen).home_requested.emit()
	await _seconds(REST_S)
	_read_title("after %d" % (cycle + 1))
	return true


# Client: joins, asking again while the host is not there yet.
func _join() -> bool:
	for i: int in 20:
		shell.call(&"_join", "127.0.0.1", port)
		for k: int in 180:
			await get_tree().process_frame
			if shell.flow == GameShell.Flow.LOBBY or shell.flow == GameShell.Flow.RUN:
				return true
			if not shell.get(&"_joining"):
				break
		await _seconds(0.5)
	return _expect(false, "joined the host")


# Out of a run under way by the run menu.
func _abandon(cycle: int) -> bool:
	shell.hud.pause_menu.open()
	await _seconds(0.3)
	_expect(not get_tree().paused, "the run menu pauses nothing in co-op")
	shell.hud.pause_menu.abandon_confirmed.emit()
	await _past_the_summary()
	_read_title("after %d" % (cycle + 1))
	return true


# irse-tambien-cuenta: from the second island on, whoever leaves or loses a run sees what it was worth before the title.
func _past_the_summary() -> void:
	await _seconds(REST_S)
	if _expect(shell.flow == GameShell.Flow.SUMMARY, "the summary of what it was worth (flow %d)" % shell.flow):
		(shell.screen as SummaryScreen).home_requested.emit()
		await _seconds(REST_S)


func _own() -> PlayerBody:
	return shell.session.body(shell.session.multiplayer.get_unique_id()) if shell.session != null else null


func _read_title(what: String) -> void:
	_expect(shell.flow == GameShell.Flow.TITLE and shell.screen is TitleScreen, "%s: the title shows (flow %d)" % [what, shell.flow])
	_expect(shell.session == null and shell.island == null and shell.hud == null and shell.travel == null and shell.crossings.is_empty(), "%s: no run left" % what)
	_expect(not shell.fade.is_busy(), "%s: the screen is clear" % what)
	_expect(not get_tree().paused and not WeatherManager.running, "%s: nothing paused, no sky running" % what)
	print("AGUANTE title %-9s objects=%d nodes=%d orphans=%d resources=%d static_mb=%.1f" % [what,
		int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0])


func _expect(ok: bool, what: String) -> bool:
	if not ok:
		fails += 1
		print("AGUANTE FAIL %s: %s" % [mode, what])
	return ok


func _until(what: String, ready: Callable) -> bool:
	var end_ms: int = Time.get_ticks_msec() + int(WAIT_S * 1000.0)
	while Time.get_ticks_msec() < end_ms:
		if ready.call():
			return true
		await get_tree().process_frame
	return _expect(false, "%s within %.0f s" % [what, WAIT_S])


func _seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
