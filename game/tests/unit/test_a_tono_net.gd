extends GutTest
## a-tono (audio "Short tunes are in the key of what plays", "The losing tune comes first and then its theme") with real shells
## for a host and a guest over ENet on localhost (ShellHarness), in the engine's own frames: the same news at each one is
## in the key of the score that one hears, and each summary's theme comes after its own tune. Sound only.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const SYNC_S: float = 10.0

var shells: ShellHarness
var host: GameShell
var papo: GameShell
## The audio service of each machine: both shells of the test live in one tree, and share the game's own.
var services: Dictionary[GameShell, Node] = {}
## [shell, id, pitch] of each sound, in order.
var heard: Array[Array] = []
## [loop, seconds] of each theme asked of the game's own service, by whichever summary.
var themes: Array[Array] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	services.clear()
	heard.clear()
	themes.clear()
	shells = ShellHarness.new(self)
	host = _heard_by(shells.add_host("Yuni", func() -> int: return 7))
	papo = _heard_by(await shells.join_lobby("Papo"))
	assert_true(await shells.begin_run(), "in the run")


func after_each() -> void:
	if AudioManager.loop_level_set.is_connected(_on_loop):
		AudioManager.loop_level_set.disconnect(_on_loop)
	shells.teardown()
	AudioManager.stop_loops()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


# `shell` with an audio service of its own, and its menus' listener shown its own screens alone.
func _heard_by(shell: GameShell) -> GameShell:
	var service: Node = MANAGER_SCRIPT.new()
	add_child_autofree(service)
	services[shell] = service
	service.sfx_played.connect(func(id: StringName) -> void: heard.append([shell, id, service]))
	shell.menu_sounds.audio = service
	get_tree().node_added.disconnect(shell.menu_sounds._on_added)
	shell._screens.child_entered_tree.connect(shell.menu_sounds._hook_all)
	return shell


# The two summaries ask one service, which says nothing of a loop asked for again: forgotten here, the second is told too.
func _on_loop(id: StringName, level: float) -> void:
	if level > 0.0 and AudioManager.bank.shell_music().has(id):
		themes.append([id, Time.get_ticks_msec() / 1000.0])
		AudioManager._loop_target.erase(id)


func _count(shell: GameShell, id: StringName) -> int:
	return heard.filter(func(each: Array) -> bool: return each[0] == shell and each[1] == id).size()


func _alarms(shell: GameShell) -> AlarmSounds:
	return shell.hud.get_node("AlarmSounds") as AlarmSounds


func test_the_same_news_is_in_the_key_each_one_hears() -> void:
	for shell: GameShell in [host, papo] as Array[GameShell]:
		assert_not_null(_alarms(shell))
		_alarms(shell).out.audio = services[shell]
	services[host].set_loop_level(&"music_danger", 1.0)
	services[papo].set_loop_level(&"tune_reef", 1.0)
	await wait_seconds(AlarmSoundTuning.standard().settle_s + 1.0)
	services[host].step_loops(10.0)
	services[papo].step_loops(10.0)
	var pitches: Dictionary[GameShell, float] = {}
	for shell: GameShell in [host, papo] as Array[GameShell]:
		var service: Node = services[shell]
		service.sfx_played.connect(func(id: StringName) -> void:
			if id == &"feat_done":
				pitches[shell] = service.last_voice().pitch_scale)
	host.session.tell_feat(&"kill_morena")
	assert_true(await shells.wait(func() -> bool: return pitches.size() == 2, SYNC_S), "both are told")
	assert_almost_eq(pitches[host], pow(2.0, 3.0 / 12.0), 0.001, "Yuni is chased")
	assert_almost_eq(pitches[papo], pow(2.0, -2.0 / 12.0), 0.001, "Papo strolls on the reef")


func test_each_ones_theme_comes_after_their_own_tune() -> void:
	AudioManager.stop_loops()
	AudioManager.loop_level_set.connect(_on_loop)
	assert_true(await shells.end_run())
	for shell: GameShell in [host, papo] as Array[GameShell]:
		assert_true((shell.screen as SummaryScreen).falls(), "a lost run, still to fall")
	assert_true(await shells.wait(func() -> bool: return _count(host, &"lost_tune") == 1 and _count(papo, &"lost_tune") == 1, 15.0))
	assert_eq(themes, [] as Array[Array], "no theme under either")
	var fell_s: float = Time.get_ticks_msec() / 1000.0
	assert_true(await shells.wait(func() -> bool: return themes.size() == 2, SYNC_S), "one for each")
	for theme: Array in themes:
		assert_eq(theme[0], AudioManager.bank.lost_music)
		assert_gt(float(theme[1]) - fell_s, 4.0, "the tune is over")
	await wait_seconds(1.0)
	assert_eq(themes.size(), 2, "and no more")
	for shell: GameShell in [host, papo] as Array[GameShell]:
		assert_eq(_count(shell, &"lost_tune"), 1)
		assert_false((shell.screen as SummaryScreen)._theme_waits, "each has asked for its own")


## The guest who goes home while it falls has the title's music and no theme of a run behind it.
func test_a_guest_who_leaves_early_starts_no_theme() -> void:
	assert_true(await shells.end_run())
	assert_true(await shells.wait(func() -> bool: return _count(papo, &"lost_tune") == 1, 15.0))
	shells.go_home(papo)
	shells.go_home(host)
	AudioManager.stop_loops()
	AudioManager.loop_level_set.connect(_on_loop)
	await wait_seconds(AudioManager.bank.entry(&"lost_tune").stream.get_length() + 0.5)
	for each: Array in themes:
		assert_ne(each[0], AudioManager.bank.lost_music)
