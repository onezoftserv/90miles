extends Node
## guardar-sin-tirones: how the game runs in a real window, saving its run as a player's does: start and loading,
## frames, late frames and what they spent their time on, memory. `perf_probe` is headless and saves nothing.
##   godot --windowed --audio-driver Dummy --path game res://tests/manual/screen_probe.tscn -- \
##       [--stops=reef_traps:6,storm_family:5:huracan,reef_traps:6::22,crossing:raft:squall] [--secs=8] \
##       [--party=1] [--at=0] [--vsync=0] [--loops=1] [--seed=1] [--tile=48,15] [--each=0] [--pace=1]
## A stop is <chain>:<number>[:<weather>[:<hour>]] or crossing:<route>[:<weather>]. --at puts a second copy's window
## beside the first; --loops goes round the stops again, for the memory; --tile stands the
## player there at each stop, and --each=1 says how each second went; --pace=6 is
## the night while everybody sleeps. Somebody using the computer keeps the
## keyboard if game/override.cfg (delete it after) says [display] window/size/no_focus=true.
## Late frames are printed once a stop is over: a print is flushed at once, and costs a frame itself.
## Compare two builds on one machine, one after the other, plugged in.

const SHELL_SCENE_PATH: String = "res://scenes/shell/game_shell.tscn"
const WALK: Array[StringName] = [&"move_right", &"move_down", &"move_left", &"move_up"]

var stops: PackedStringArray = ["sandbar:1", "coast_cay:2", "rock_colony:3", "mangrove_maze:4", "wreck_freighter:5", "lighthouse_caridad:5", "storm_family:5", "storm_family:5:huracan", "reef_traps:6", "reef_traps:6::22", "final_sandbar:6", "crossing:raft", "crossing:raft:squall"]
var secs: float = 8.0
var party: int = 1
var at: int = 0
var vsync: bool = false
var loops: int = 1
var run_seed: int = 1
var tile: Vector2i = Vector2i(-1, -1)
var each: bool = false
var pace: float = 1.0
var shell: Node
var marks: Dictionary[String, int] = {}
var lines: PackedStringArray = []


class Mark extends Node:
	var tells: Callable
	func _process(_d: float) -> void:
		tells.call()


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		var bits: PackedStringArray = arg.trim_prefix("--").split("=", true, 1)
		if bits.size() < 2:
			continue
		match bits[0]:
			"stops": stops = bits[1].split(",", false)
			"secs": secs = float(bits[1])
			"party": party = int(bits[1])
			"at": at = int(bits[1])
			"vsync": vsync = bits[1] == "1"
			"loops": loops = int(bits[1])
			"seed": run_seed = int(bits[1])
			"tile": tile = Vector2i(int(bits[1].get_slice(",", 0)), int(bits[1].get_slice(",", 1)))
			"pace": pace = float(bits[1])
			"each": each = bits[1] == "1"
	for end: Array in [["first", -1000000], ["last", 1000000]]:
		var mark := Mark.new()
		var named: String = end[0]
		mark.process_priority = end[1]
		mark.process_mode = Node.PROCESS_MODE_ALWAYS
		mark.tells = func() -> void: marks[named] = Time.get_ticks_usec()
		add_child(mark)
	RenderingServer.frame_pre_draw.connect(func() -> void: marks["pre"] = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func() -> void: marks["post"] = Time.get_ticks_usec())
	_main.call_deferred()


func _main() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	print("SCREEN device=%s api=%s window=%s vsync=%s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), DisplayServer.window_get_size(), vsync])
	var path: String = "user://screen_probe_%d.cfg" % OS.get_process_id()
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("player", "name_asked", true)
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", 1)
	config.save(path)
	seed(1)
	var booted: int = Time.get_ticks_msec()
	var scene := load(SHELL_SCENE_PATH) as PackedScene
	var read: int = Time.get_ticks_msec()
	shell = scene.instantiate()
	shell.set(&"settings_path", path)
	RunSave.enabled = true
	add_child(shell)
	if DisplayServer.get_name() != "headless":
		var usable: Rect2i = DisplayServer.screen_get_usable_rect()
		DisplayServer.window_set_position(usable.end - Vector2i(660 * (at + 1), 400))
	await _wait(2)
	print("SCREEN start engine=%d ms scene=%d ms title=%d ms total=%d ms mem=%.0f MB" % [booted, read - booted, Time.get_ticks_msec() - read, Time.get_ticks_msec(), OS.get_static_memory_usage() / 1048576.0])
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	await _measure("title", 3.0, false)
	shell.set(&"seed_source", func() -> int: return run_seed)
	var began: int = Time.get_ticks_usec()
	(shell.get(&"screen") as Node).emit_signal(&"solo_requested")
	var call_ms: float = (Time.get_ticks_usec() - began) / 1000.0
	print("SCREEN newrun call=%.0f ms worst_after=%.0f ms" % [call_ms, await _worst(90)])
	var session: Node = shell.get(&"session")
	for peer: int in range(2, party + 1):
		session.call(&"_add_player", peer)
	await _wait(30)
	for loop: int in loops:
		for stop: String in stops:
			await _at_stop(stop, session)
		print("SCREEN memory loop=%d static=%.0f MB video=%.0f MB objects=%d nodes=%d orphans=%d" % [loop, OS.get_static_memory_usage() / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.OBJECT_COUNT), get_tree().get_node_count(), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	shell.call(&"back_to_title")
	await _wait(120)
	print("SCREEN memory back static=%.0f MB video=%.0f MB objects=%d" % [OS.get_static_memory_usage() / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.OBJECT_COUNT)])
	shell.queue_free()
	await _wait(3)
	WeatherManager.stop()
	AudioManager.stop_loops()
	for file: String in DirAccess.get_files_at("user://"):
		if file.begins_with("screen_probe_%d" % OS.get_process_id()):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))
	print("SCREEN done")
	get_tree().quit(0)


func _at_stop(stop: String, session: Node) -> void:
	var bits: PackedStringArray = stop.split(":")
	var began: int
	if bits[0] == "crossing":
		began = Time.get_ticks_usec()
		shell.call(&"_on_route_started", StringName(bits[1]), session.call(&"peer_ids"))
	else:
		IslandSource.prepare(StringName(bits[0]), int(bits[1]), run_seed)
		IslandSource.settle()
		began = Time.get_ticks_usec()
		(shell.get(&"travel") as Node).call(&"_relocate", StringName(bits[0]), int(bits[1]))
	var call_ms: float = (Time.get_ticks_usec() - began) / 1000.0
	var first: float = await _worst(90)
	for id: int in session.call(&"peer_ids"):
		var body: Node = session.call(&"body", id)
		if body != null:
			(body.get(&"meters") as Node).set_physics_process(false)
			if tile.x >= 0:
				(body as Node2D).global_position = (Vector2(tile) + Vector2(0.5, 0.5)) * PlayerBody.TILE_SIZE
	if bits.size() > 3:
		WeatherManager.sky.advance(fposmod((float(bits[3]) - DayClock.DAWN_HOUR) * DayClock.HOUR_S - WeatherManager.time_of_day_s(), DayClock.DAY_S))
		await _wait(60)
	if bits.size() > 2 and not bits[2].is_empty():
		WeatherManager.sky.weather.start_weather(StringName(bits[2]))
		await _wait(60)
	print("SCREEN land %-26s call=%.0f ms worst_after=%.0f ms" % [stop, call_ms, first])
	Engine.time_scale = pace
	await _measure(stop, secs, true)
	Engine.time_scale = 1.0


func _worst(count: int) -> float:
	var worst: float = 0.0
	for i: int in count:
		var began: int = Time.get_ticks_usec()
		await get_tree().process_frame
		worst = maxf(worst, (Time.get_ticks_usec() - began) / 1000.0)
	return worst


func _measure(what: String, for_s: float, walks: bool) -> void:
	var rid: RID = get_viewport().get_viewport_rid()
	var walls: PackedFloat64Array = []
	var gpu: PackedFloat64Array = []
	var cpu: float = 0.0
	var draws: float = 0.0
	var step: int = -1
	var over: Array[int] = [0, 0, 0]
	var start: int = Time.get_ticks_usec()
	var last: int = start
	var told: int = 0
	while last - start < for_s * 1000000.0:
		if walks and (last - start) / 1000000 != step:
			if step >= 0:
				Input.action_release(WALK[step % 4])
			step = (last - start) / 1000000
			Input.action_press(WALK[step % 4])
			if each and step > 0:
				var sky: WorldSky = WeatherManager.sky
				lines.append("SCREEN second %s %02d:%02d fps=%d nodes=%d creatures=%d process=%.1f physics=%.1f" % [what, sky.clock.hour(), sky.clock.minute(), walls.size() - told, get_tree().get_node_count(), get_tree().get_nodes_in_group(&"creatures").size(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
				told = walls.size()
		await get_tree().process_frame
		var now: int = Time.get_ticks_usec()
		var wall: float = (now - last) / 1000.0
		last = now
		walls.append(wall)
		if wall > 17.5:
			lines.append("SCREEN split scripts=%.1f queue=%.1f draw=%.1f present_and_physics=%.1f" % [(marks["last"] - marks["first"]) / 1000.0, (marks["pre"] - marks["last"]) / 1000.0, (marks["post"] - marks["pre"]) / 1000.0, (now - marks["post"]) / 1000.0])
			lines.append("SCREEN hitch %s at=%.2f s wall=%.1f process=%.1f physics=%.1f setup=%.1f rcpu=%.1f gpu=%.1f frame=%d nodes=%d island=%s" % [what, (last - start) / 1000000.0, wall, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, RenderingServer.get_frame_setup_time_cpu(), RenderingServer.viewport_get_measured_render_time_cpu(rid), RenderingServer.viewport_get_measured_render_time_gpu(rid), walls.size(), get_tree().get_node_count(), str((shell.get(&"island") as Node).get(&"layout").get(&"id")) if is_instance_valid(shell.get(&"island")) else ""])
		over[0] += int(wall > 17.5)
		over[1] += int(wall > 34.0)
		over[2] += int(wall > 50.0)
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid) + RenderingServer.get_frame_setup_time_cpu()
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	if walks and step >= 0:
		Input.action_release(WALK[step % 4])
	if not lines.is_empty():
		print("\n".join(lines))
	lines.clear()
	walls.sort()
	gpu.sort()
	var n: int = walls.size()
	print("SCREEN run  %-26s fps=%.0f p50=%.2f p95=%.2f p99=%.2f max=%.1f over17=%d over34=%d over50=%d gpu50=%.2f gpu99=%.2f rcpu=%.2f draws=%.0f nodes=%d flow=%d" % [what, n / ((last - start) / 1000000.0), walls[n / 2], walls[int(n * 0.95)], walls[int(n * 0.99)], walls[n - 1], over[0], over[1], over[2], gpu[n / 2], gpu[int(n * 0.99)], cpu / n, draws / n, get_tree().get_node_count(), shell.get(&"flow")])


func _wait(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame
