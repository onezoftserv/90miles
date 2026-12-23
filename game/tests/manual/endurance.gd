extends Node
## aguante: many whole runs one after another in one game shell, as an evening of play goes, looking for
## what a run leaves behind. The run bot (RunBot) plays; the ways out take turns: "Otra vez" on the
## summary, back to the title from the summary, and "Abandonar" halfway through a crossing.
##   godot --headless --path game res://tests/manual/endurance.tscn -- [--runs=12] [--from=1] \
##       [--party=1] [--policy=attentive] [--check=1] [--live=0]
## At each title, with nothing of a run alive, it prints "AGUANTE title ..." (objects, nodes, orphans,
## resources, static memory): the numbers must level off. With --check, the first seed is played again
## at the end and must read as it did the first time: a difference is state a run carried into another.
## The bot steps the game by hand. With --live=<n>, n short runs follow in real engine frames, everything
## running as it does for a player: some seconds on the first island, on a later one and at sea, then the
## run menu is opened and the run abandoned.
## "AGUANTE FAIL ..." is a check that failed; the game exits 1 with any.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
## Real frames given to the summary or the title before it is read: fades and queued frees finish.
const REST_FRAMES: int = 240
## Real frames at each of a live run's three places, and the later islands they take turns on.
const LIVE_FRAMES: int = 600
const LIVE_STOPS: Array[Array] = [[&"coast_cay", 2], [&"reef_traps", 4], [&"mangrove_maze", 4], [&"rock_colony", 3], [&"storm_family", 5], [&"wreck_freighter", 5], [&"lighthouse_caridad", 5], [&"final_sandbar", 6]]

var runs: int = 12
var from: int = 1
var party: int = 1
var policy: String = "attentive"
var check: bool = true
var live: int = 0
var shell: GameShell
var fails: int = 0
var _path: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--runs="):
			runs = int(arg.trim_prefix("--runs="))
		elif arg.begins_with("--from="):
			from = int(arg.trim_prefix("--from="))
		elif arg.begins_with("--party="):
			party = int(arg.trim_prefix("--party="))
		elif arg.begins_with("--policy="):
			policy = arg.trim_prefix("--policy=")
		elif arg.begins_with("--check="):
			check = arg == "--check=1"
		elif arg.begins_with("--live="):
			live = int(arg.trim_prefix("--live="))
	_main.call_deferred()


func _main() -> void:
	_path = "user://aguante_%d.cfg" % OS.get_process_id()
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("player", "name_asked", true)
	config.set_value("display", "fullscreen", false)
	config.save(_path)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = _path
	add_child(shell)
	await _wait(REST_FRAMES)
	_read_title("start")
	var first: String = ""
	for i: int in runs:
		var way: int = i % 3
		var line: String = await _play(from + i, 1 + i / 3 % 3 if way == 2 else 0)
		if i == 0:
			first = line
		await _leave(way, i)
	for i: int in live:
		await _live(i)
	if check and runs > 0:
		var again: String = await _play(from, 0)
		_expect(again == first, "seed %d reads the same after %d runs\n  first %s\n  again %s" % [from, runs, first, again])
		await _leave(1, runs)
	if shell.flow != GameShell.Flow.TITLE:
		shell.back_to_title()
	shell.queue_free()
	await _wait(3)
	WeatherManager.stop()
	AudioManager.stop_loops()
	_forget_profile()
	_remove(_path)
	print("AGUANTE done runs=%d party=%d fails=%d" % [runs, party, fails])
	get_tree().quit(1 if fails > 0 else 0)


# One run by the bot in the shell, from whatever screen it shows. The profile is a new one each time, so
# a seed plays the same whatever came before it. Returns what the run was.
func _play(run_seed: int, quit_crossing: int) -> String:
	_forget_profile()
	var bot := RunBot.new()
	bot.lent_shell = shell
	bot.quit_crossing = quit_crossing
	var report: Dictionary = await bot.play(self, run_seed, RunBot.policy_of(policy), party)
	report["wall_ms"] = 0
	var line: String = RunBotTable.run_line(report)
	print("AGUANTE run seed=%d cause=%s islands=%d game_s=%.0f quit=%d" % [run_seed, report["cause"], report["islands"], report["game_s"], quit_crossing])
	_expect(not report["stalled"], "seed %d did not stall" % run_seed)
	return line


# Out of the run: 0 leaves the summary for the next run's "Otra vez", 1 goes to the title from it, 2
# abandons a run under way (or goes to the title when the run ended before that crossing).
func _leave(way: int, index: int) -> void:
	await _wait(REST_FRAMES)
	if shell.flow == GameShell.Flow.RUN:
		shell.hud.pause_menu.abandon_confirmed.emit()
		await _past_the_summary()
	else:
		_expect(shell.flow == GameShell.Flow.SUMMARY and shell.screen is SummaryScreen, "run %d ends on its summary (flow %d)" % [index, shell.flow])
		if way == 0:
			return
		(shell.screen as SummaryScreen).home_requested.emit()
	await _wait(REST_FRAMES)
	_read_title("after %d" % (index + 1))


# irse-tambien-cuenta: from the second island on, a run given up shows what it was worth on the way to the title.
func _past_the_summary() -> void:
	await _wait(REST_FRAMES)
	if shell.flow == GameShell.Flow.SUMMARY:
		(shell.screen as SummaryScreen).home_requested.emit()


# A short run in real frames, from the title and back to it through the run menu.
func _live(index: int) -> void:
	if shell.flow != GameShell.Flow.TITLE:
		shell.back_to_title()
		await _wait(REST_FRAMES)
	_forget_profile()
	shell.seed_source = func() -> int: return from + index
	shell.clock = func() -> float: return Time.get_ticks_msec() / 1000.0
	(shell.screen as TitleScreen).solo_requested.emit()
	for peer: int in range(2, party + 1):
		shell.session.call(&"_add_player", peer)
	await _wait(LIVE_FRAMES)
	var stop: Array = LIVE_STOPS[index % LIVE_STOPS.size()]
	shell.travel.call(&"_relocate", stop[0], stop[1])
	await _wait(LIVE_FRAMES)
	if shell.flow == GameShell.Flow.RUN:
		(shell.session.get_node(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite).finish_whole()
		await _wait(60)
		shell.session.get_node(^"Routes").call(&"_depart", &"raft", shell.session.peer_ids())
		await _wait(LIVE_FRAMES)
	if shell.flow == GameShell.Flow.RUN:
		var menu: PauseMenu = shell.hud.pause_menu
		menu.open()
		await _wait(30)
		_expect(party > 1 or get_tree().paused, "live %d: the run menu pauses a solo run" % index)
		menu.abandon_confirmed.emit()
		await _past_the_summary()
	else:
		(shell.screen as SummaryScreen).home_requested.emit()
	await _wait(REST_FRAMES)
	_read_title("live %d" % (index + 1))


func _read_title(what: String) -> void:
	_expect(shell.flow == GameShell.Flow.TITLE and shell.screen is TitleScreen, "%s: the title shows" % what)
	_expect(shell.session == null and shell.island == null and shell.hud == null and shell.travel == null and shell.crossings.is_empty(), "%s: no run left" % what)
	_expect(not shell.fade.is_busy(), "%s: the screen is clear" % what)
	_expect(not get_tree().paused, "%s: nothing paused" % what)
	_expect(not WeatherManager.running, "%s: the sky stands still" % what)
	print("AGUANTE title %-9s objects=%d nodes=%d orphans=%d resources=%d static_mb=%.1f" % [what,
		int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0])


func _expect(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("AGUANTE FAIL %s" % what)


func _wait(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _forget_profile() -> void:
	_remove(Perfil.path_beside(_path))


func _remove(path: String) -> void:
	for end: String in SafeConfig.ALL_ENDS:
		if FileAccess.file_exists(path + end):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))
