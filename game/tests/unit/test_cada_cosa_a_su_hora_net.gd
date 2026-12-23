extends GutTest
## cada-cosa-a-su-hora (audio "A run's end is told in order", "Whoever sits down in a rematch is heard then") with real
## shells for a host and a guest over ENet on localhost (ShellHarness), in the engine's own frames: who hears whom sit
## down, each one's own end of the run, and a guest whose host is gone. Sound only.

const TUNING: MenuSoundTuning = preload("res://resources/menu_sounds.tres")
const NONE: Array[StringName] = []
const SYNC_S: float = 10.0

## Stands in for the AudioManager of one peer: what its menus asked for, and when.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var ids: Array[StringName] = []
	var at_s: Array[float] = []

	func play_ui(id: StringName, _pitch: float = 1.0) -> void:
		ids.append(id)
		at_s.append(Time.get_ticks_msec() / 1000.0)

	func forget() -> void:
		ids.clear()
		at_s.clear()

	func voices() -> int:
		return ids.filter(func(id: StringName) -> bool: return String(id).begins_with("habla_")).size()


var shells: ShellHarness
var host: GameShell
var papo: GameShell
var ears: Dictionary[GameShell, Ear] = {}


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	ears.clear()
	shells = ShellHarness.new(self)
	host = _heard(shells.add_host("Yuni", func() -> int: return 7))
	papo = _heard(await shells.join_lobby("Papo"))
	assert_true(await shells.begin_run(), "in the run")


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


# `shell` with an ear of its own. Both shells of the test live in one tree, and the menus' listener hears a whole tree:
# here it is shown the screens of its own shell alone.
func _heard(shell: GameShell) -> GameShell:
	var ear := Ear.new()
	add_child_autofree(ear)
	ears[shell] = ear
	shell.menu_sounds.audio = ear
	get_tree().node_added.disconnect(shell.menu_sounds._on_added)
	shell._screens.child_entered_tree.connect(shell.menu_sounds._hook_all)
	return shell


func _otra_vez() -> void:
	var summary := host.screen as SummaryScreen
	summary.shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	summary.restart_button.pressed.emit()


func _al_bote() -> void:
	var summary := papo.screen as SummaryScreen
	summary.shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	# What a screen says goes to the one listener of its game.
	MenuSounds._listening = papo.menu_sounds
	summary.restart_button.pressed.emit()


func _rows() -> Array[String]:
	return (host.screen as LobbyScreen).rows() if host.screen is LobbyScreen else [] as Array[String]


func test_a_friend_is_heard_to_sit_down_when_they_do_by_both() -> void:
	assert_true(await shells.end_run())
	ears[host].forget()
	ears[papo].forget()
	# What a screen says goes to the one listener of its game, and here there are two games in one.
	MenuSounds._listening = papo.menu_sounds
	_otra_vez()
	var reads: Array[String] = ["Yuni (anfitrión)", "Papo (mirando lo que ganó)"]
	assert_true(await shells.wait(func() -> bool: return _rows() == reads), "the host sees he still reads")
	await wait_seconds(TUNING.seat_after_s + TUNING.look_after_s + 0.4)
	assert_eq(ears[host].ids.count(&"seat_in"), 0, "and hears nobody sit down")
	assert_eq(ears[host].voices(), 0, "nor anybody speak from an empty place")
	assert_eq(ears[papo].ids.count(&"guamo"), 1, "the call is for whoever is called")
	assert_eq(ears[host].ids.count(&"guamo"), 0, "and the host pressed a button")
	assert_eq(ears[papo].ids.count(&"seat_in"), 0, "he sits in no boat yet")
	ears[papo].forget()
	_al_bote()
	assert_eq(papo.flow, GameShell.Flow.LOBBY)
	assert_true(await shells.wait(func() -> bool: return ears[host].ids.has(&"seat_in")), "the host hears him as he comes")
	await wait_seconds(TUNING.look_after_s + 0.4)
	assert_eq(ears[host].ids.count(&"seat_in"), 1, "once")
	assert_eq(ears[host].voices(), 0, "a chair and no syllable")
	assert_eq(ears[papo].ids.count(&"seat_in"), 1, "he hears himself sit down")
	assert_eq(ears[papo].ids.count(&"ui_press"), 0, "in place of the button")
	ears[host].forget()
	shells.go_home(papo)
	assert_true(await shells.wait(func() -> bool: return ears[host].ids.has(&"seat_out")), "and leave")


func test_somebody_new_in_a_rematch_sits_down_while_a_friend_still_reads() -> void:
	assert_true(await shells.end_run())
	_otra_vez()
	assert_true(await shells.wait(func() -> bool: return _rows().size() == 2))
	await wait_seconds(TUNING.seat_after_s + 0.3)
	ears[host].forget()
	var cuca := await shells.join_lobby("Cuca")
	assert_not_null(cuca)
	assert_true(await shells.wait(func() -> bool: return ears[host].ids.has(&"seat_in")))
	await wait_seconds(TUNING.look_after_s + 0.3)
	assert_eq(ears[host].ids.count(&"seat_in"), 1)
	assert_eq(ears[host].voices(), 0)
	shells.go_home(papo)
	assert_true(await shells.wait(func() -> bool: return _rows().size() == 2), "Papo went home from his summary")
	await wait_seconds(0.2)
	assert_eq(ears[host].ids.count(&"seat_out"), 0, "and leaves no chair, for he took none")


func test_each_hears_the_end_of_their_own_run_in_order() -> void:
	for shell: GameShell in [host, papo] as Array[GameShell]:
		ears[shell].forget()
	var began_s: float = Time.get_ticks_msec() / 1000.0
	assert_true(await shells.end_run())
	assert_true(await shells.wait(func() -> bool: return ears[host].ids.has(&"lost_tune") and ears[papo].ids.has(&"lost_tune"), 15.0))
	for shell: GameShell in [host, papo] as Array[GameShell]:
		var made: RunSummary = (shell.screen as SummaryScreen).summary
		var told: Array[StringName] = []
		for prize: RunPrize in made.prizes:
			told.append(TUNING.sound_of(prize))
		if made.experiencia_after > made.experiencia_before:
			told.append(TUNING.level_id)
		told.append(TUNING.lost_id)
		assert_eq(ears[shell].ids, told, "each from their own profile")
		# The first picture after the screen opens counts the whole picture it opened in, long on a busy machine.
		assert_gt(ears[shell].at_s[0] - began_s, SummaryScreen.BELLS_S - 0.3, "after the bells")


func test_a_guest_whose_host_is_gone_hears_no_losing_tune() -> void:
	host.travel.travel(host.travel.next_id())
	assert_true(await shells.wait(func() -> bool: return papo.travel.history.current_index() == LibretaKeeper.COUNTS_FROM_ISLAND, SYNC_S))
	await wait_seconds(0.5)
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	await wait_physics_frames(2)
	papo._leave_host_lost()
	var summary := papo.screen as SummaryScreen
	assert_not_null(summary)
	assert_true(summary.summary.cut)
	ears[papo].forget()
	assert_true(await shells.wait(summary.told, SYNC_S), "all of it is told")
	await wait_seconds(TUNING.lost_after_big_s + 0.5)
	var told: Array[StringName] = []
	for prize: RunPrize in summary.summary.prizes:
		told.append(TUNING.sound_of(prize))
	assert_eq(ears[papo].ids, told, "what he won, and nothing falls")
