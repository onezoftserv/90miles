extends Node
## el-paso-parejo: where a frame's time goes, island by island. Plays the real shell solo in real
## engine frames (run it headless with a fixed step, so one frame is one physics tick and one draw):
##   godot --headless --fixed-fps 60 --path game res://tests/manual/perf_probe.tscn -- \
##       [--set-pieces=<set piece id>,...] [--weather=<weather id>] \
##       [--seed=1] [--islands=coast_cay,reef_traps:5,...] [--frames=600] [--party=1] [--hour=22] [--top=12]
## A stop is a chain id with an optional island number (default 3). Each prints a "PERF frame ..."
## line (wall ms: mean, median, 99th percentile, worst; the landing's own call and the worst frame after
## it, the island having been prepared ahead as a run does; nodes), the worst frame while a day runs by
## (the tide's turns), then the dearest scripts by the
## time of their _process and _physics_process ("PERF script ..."), timed by calling them by hand.
## A stop `crossing` (or `crossing:<route id>`) sets off from the island before it, everyone aboard, and
## times the sea the same way.
## `--set-pieces` stands those wherever an island takes them; `--weather` starts that weather at each stop.
## Times are of the machine that runs it: compare two builds on one machine, never two machines.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var run_seed: int = 1
var stops: PackedStringArray = ["sandbar:1", "coast_cay:2", "reef_traps:6", "mangrove_maze:4", "storm_family:5", "final_sandbar:6"]
var frames: int = 600
var hour: float = -1.0
var party: int = 1
var top: int = 12
var weather: StringName = &""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			run_seed = int(arg.trim_prefix("--seed="))
		elif arg.begins_with("--islands="):
			stops = arg.trim_prefix("--islands=").split(",", false)
		elif arg.begins_with("--frames="):
			frames = int(arg.trim_prefix("--frames="))
		elif arg.begins_with("--party="):
			party = int(arg.trim_prefix("--party="))
		elif arg.begins_with("--hour="):
			hour = float(arg.trim_prefix("--hour="))
		elif arg.begins_with("--top="):
			top = int(arg.trim_prefix("--top="))
		elif arg.begins_with("--weather="):
			weather = StringName(arg.trim_prefix("--weather="))
		elif arg.begins_with("--set-pieces="):
			for id: String in arg.trim_prefix("--set-pieces=").split(",", false):
				SetPieceSites.pin(StringName(id), true)
	_main.call_deferred()


func _main() -> void:
	var path: String = "user://perf_probe_%d.cfg" % OS.get_process_id()
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("player", "name_asked", true)
	config.set_value("display", "fullscreen", false)
	config.save(path)
	seed(run_seed)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = path
	add_child(shell)
	shell.seed_source = func() -> int: return run_seed
	(shell.screen as TitleScreen).solo_requested.emit()
	for peer: int in range(2, party + 1):
		shell.session.call(&"_add_player", peer)
	await _wait(30)
	for stop: String in stops:
		var parts: PackedStringArray = stop.split(":")
		if parts[0] == "crossing":
			await _cross(StringName(parts[1]) if parts.size() > 1 else &"raft", shell)
			continue
		IslandSource.prepare(StringName(parts[0]), int(parts[1]) if parts.size() > 1 else 3, run_seed)
		IslandSource.settle()
		var began: int = Time.get_ticks_usec()
		shell.travel.call(&"_relocate", StringName(parts[0]), int(parts[1]) if parts.size() > 1 else 3)
		var travel_ms: float = (Time.get_ticks_usec() - began) / 1000.0
		var worst_in: float = 0.0
		for i: int in 90:
			var at: int = Time.get_ticks_usec()
			await get_tree().process_frame
			worst_in = maxf(worst_in, (Time.get_ticks_usec() - at) / 1000.0)
		for id: int in shell.session.peer_ids():
			shell.session.body(id).meters.set_physics_process(false)
		if hour >= 0.0:
			WeatherManager.sky.advance(fposmod((hour - DayClock.DAWN_HOUR) * DayClock.HOUR_S - WeatherManager.time_of_day_s(), DayClock.DAY_S))
			await _wait(120)
		await _stop(stop, travel_ms, worst_in, shell)
	shell.back_to_title()
	shell.queue_free()
	await _wait(3)
	WeatherManager.stop()
	AudioManager.stop_loops()
	for file: String in [path, Perfil.path_beside(path)]:
		for end: String in ["", SafeConfig.TMP, SafeConfig.BACKUP, SafeConfig.ASIDE]:
			if FileAccess.file_exists(file + end):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(file + end))
	get_tree().quit(0)


# Every player sets off by `route_id` from the island they are on; ends when the crossing does.
func _cross(route_id: StringName, shell: GameShell) -> void:
	var began: int = Time.get_ticks_usec()
	shell.call(&"_on_route_started", route_id, shell.session.peer_ids())
	var launch_ms: float = (Time.get_ticks_usec() - began) / 1000.0
	var worst_in: float = 0.0
	for i: int in 90:
		var at: int = Time.get_ticks_usec()
		await get_tree().process_frame
		worst_in = maxf(worst_in, (Time.get_ticks_usec() - at) / 1000.0)
	await _stop("crossing:%s" % route_id, launch_ms, worst_in, shell)


func _wait(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _stop(stop: String, travel_ms: float, worst_in: float, shell: GameShell) -> void:
	if not weather.is_empty():
		WeatherManager.sky.weather.start_weather(weather)
		await _wait(5)
	var walls: PackedFloat64Array = []
	for i: int in frames:
		var began: int = Time.get_ticks_usec()
		await get_tree().process_frame
		walls.append((Time.get_ticks_usec() - began) / 1000.0)
	walls.sort()
	var total: float = 0.0
	for wall: float in walls:
		total += wall
	print("PERF frame %-18s island=%s mean=%.2f p50=%.2f p99=%.2f max=%.2f travel=%.0f first=%.0f nodes=%d flow=%d" % [
		stop, shell.travel.current_id if &"current_id" in shell.travel else "", total / walls.size(), walls[walls.size() / 2], walls[int(walls.size() * 0.99)],
		walls[walls.size() - 1], travel_ms, worst_in, get_tree().get_node_count(), shell.flow])
	await _tide(stop)
	var cost: Dictionary[String, PackedFloat64Array] = {}
	var rounds: int = 60
	for i: int in rounds:
		await get_tree().process_frame
		_time_nodes(get_tree().root, cost)
	var names: Array = cost.keys()
	var all_us: float = 0.0
	for what: String in names:
		all_us += cost[what][0]
	print("PERF sum    %-18s scripts ms/frame=%.2f" % [stop, all_us / 1000.0 / rounds])
	names.sort_custom(func(a: String, b: String) -> bool: return cost[a][0] > cost[b][0])
	for what: String in names.slice(0, top):
		print("PERF script %-18s %-58s ms/frame=%.3f worst=%.2f nodes=%d" % [
			stop, what, cost[what][0] / 1000.0 / rounds, cost[what][2] / 1000.0, roundi(cost[what][1] / rounds)])


# The worst frame while the clock runs through a day's tide turns, an hour or so at a time.
func _tide(stop: String) -> void:
	var worst: float = 0.0
	for i: int in 45:
		WeatherManager.sky.advance(17.0)
		for k: int in 4:
			var began: int = Time.get_ticks_usec()
			await get_tree().process_frame
			worst = maxf(worst, (Time.get_ticks_usec() - began) / 1000.0)
	print("PERF day    %-18s worst frame=%.0f ms" % [stop, worst])


# Calls every scripted node's processing once by hand, one more simulated step, timing each.
func _time_nodes(node: Node, cost: Dictionary[String, PackedFloat64Array]) -> void:
	if node == self and get_child_count() == 0:
		return
	var script: Script = node.get_script() as Script
	if script != null and node != self and node.can_process():
		if node.is_physics_processing() and node.has_method(&"_physics_process"):
			_time(node, &"_physics_process", script, cost)
		if is_instance_valid(node) and node.is_processing() and node.has_method(&"_process"):
			_time(node, &"_process", script, cost)
	if not is_instance_valid(node):
		return
	for child: Node in node.get_children():
		if is_instance_valid(child):
			_time_nodes(child, cost)


func _time(node: Node, method: StringName, script: Script, cost: Dictionary[String, PackedFloat64Array]) -> void:
	var what: String = "%s %s" % [script.resource_path.get_file(), method]
	var began: int = Time.get_ticks_usec()
	node.call(method, 1.0 / 60.0)
	var took: float = Time.get_ticks_usec() - began
	var row: PackedFloat64Array = cost.get(what, PackedFloat64Array([0.0, 0.0, 0.0]))
	row[0] += took
	row[1] += 1.0
	row[2] = maxf(row[2], took)
	cost[what] = row
