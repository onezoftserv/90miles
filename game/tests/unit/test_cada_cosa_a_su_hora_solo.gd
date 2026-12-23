extends GutTest
## cada-cosa-a-su-hora (audio "A run's end is told in order", "A record is cheered when it is seen", "Whoever sits down in
## a rematch is heard then", "A raft's name that cannot be paid is refused", "Papers are heard as they are seen") with
## exactly 1 player at this machine, offline: each thing once, at its hour, and nothing changed by listening. Who hears
## a friend sit down over a network is in test_cada_cosa_a_su_hora_net.gd. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const ENDING_SCENE: PackedScene = preload("res://scenes/shell/libreta_ending.tscn")
const RECUERDOS_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const TUNING: MenuSoundTuning = preload("res://resources/menu_sounds.tres")
const NONE: Array[StringName] = []
const FRAME_S: float = 0.02
## Two sounds of a list come no nearer a time than this.
const NEAR_S: float = 0.05
const KNIFE: StringName = &"cuchillo_abuelo"
const HOST: int = CoopSession.HOST_ID

## Stands in for the AudioManager: what was asked for, and when.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var clock: Callable = Callable()
	## Each one-shot: [id, seconds, pitch].
	var shots: Array[Array] = []

	func play_ui(id: StringName, pitch: float = 1.0) -> void:
		shots.append([id, clock.call(), pitch])


var settings_path: String = UserTmp.path("test_cada_cosa_a_su_hora.cfg")
var ear: Ear
var shell: GameShell
var menus: MenuSounds
var screen: SummaryScreen
var now_s: float = 0.0
var _flashes: bool = false


func before_each() -> void:
	_flashes = HurtCues.reduce_flashes
	now_s = 0.0
	NetManager.start_solo()
	ear = Ear.new()
	ear.clock = func() -> float: return now_s
	add_child_autofree(ear)
	# What the screens play for themselves goes through the service.
	AudioManager.sfx_played.connect(_on_service)


func after_each() -> void:
	AudioManager.sfx_played.disconnect(_on_service)
	AudioManager.stop_loops()
	HurtCues.reduce_flashes = _flashes
	TouchNames.on = false
	ShortJourney.restore()
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_service(id: StringName) -> void:
	ear.shots.append([id, now_s, 1.0])


func _shell() -> void:
	# Its repeat intervals run on the real clock, and the tests are quicker than that.
	AudioManager._last_played_s.clear()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.port = 0
	shell.clock = func() -> float: return now_s
	add_child_autofree(shell)
	menus = shell.menu_sounds
	menus.audio = ear
	menus.clock = func() -> float: return now_s
	menus.set_process(false)
	HurtCues.reduce_flashes = false
	_said()


# What the menus asked for since the last look, a frame later.
func _said() -> Array[StringName]:
	now_s += FRAME_S
	menus.step()
	return _ids()


func _ids() -> Array[StringName]:
	var list: Array[StringName] = []
	for shot: Array in ear.shots:
		list.append(shot[0])
	ear.shots.clear()
	return list


# --- the end of a run ---------------------------------------------------------------------------

func _dead(peer: int = HOST) -> Dictionary:
	return {"name": "Papo", "dead": true, "cause": DeathCause.THIRST, "cause_label": "", "line": "", "line_id": &"", "peer": peer}


func _alive(peer: int = HOST) -> Dictionary:
	return {"name": "Yuni", "dead": false, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": peer}


# A run lost by a lone player's death, whose bells ring now, with `won` small prizes and a level gained or not.
func _lost(won: int = 0, level: bool = true) -> RunSummary:
	var made := RunSummary.new()
	made.entries = [_dead()] as Array[Dictionary]
	made.bells_s = SummaryScreen.BELLS_S
	for i: int in won:
		made.prizes.append(RunPrize.keepsake(Recuerdos.data(KNIFE), false))
	made.experiencia_before = 1
	made.experiencia_after = 2 if level else 1
	return made


# The summary of `made` as the shell brings it up: under the fade of a run's end, `dark` or not. Heard from now on.
func _show(made: RunSummary, dark: bool = true, peer: int = HOST) -> void:
	_shell()
	if dark:
		shell.fade.cover(shell.fade.ending_colour(made.ending))
	screen = shell._show(SUMMARY_SCENE, GameShell.Flow.SUMMARY) as SummaryScreen
	for node: Node in [screen, screen.strip, shell.fade]:
		node.set_process(false)
	screen.clock = func() -> float: return now_s
	now_s = 0.0
	ear.shots.clear()
	screen.show_summary(made, "", peer)
	if screen.ending != null:
		screen.ending.set_process(false)


# `seconds` of the game's frames, each part in the engine's order.
func _live(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		now_s += FRAME_S
		menus.step()
		screen._process(FRAME_S)
		screen.strip._process(FRAME_S)
		shell.fade._process(FRAME_S)


# Asserts what was heard, each [id, seconds], and nothing else.
func _assert_told(expected: Array[Array], why: String = "") -> void:
	var said: Array[StringName] = []
	for shot: Array in ear.shots:
		said.append(shot[0])
	var asked: Array[StringName] = []
	for each: Array in expected:
		asked.append(each[0])
	assert_eq(said, asked, why)
	for i: int in mini(expected.size(), ear.shots.size()):
		assert_almost_eq(float(ear.shots[i][1]), float(expected[i][1]), NEAR_S, "%s %d %s" % [expected[i][0], i, why])


func test_solo_first_the_bells_then_the_prizes_then_the_level_then_the_tune() -> void:
	_show(_lost(2))
	_live(12.0)
	var second: float = SummaryScreen.BELLS_S + SummaryScreen.PRIZE_EVERY_S
	var level: float = second + TUNING.level_after_s
	_assert_told([[&"prize", SummaryScreen.BELLS_S], [&"prize", second], [&"prize", level], [&"lost_tune", level + TUNING.lost_after_s]])
	var pitches: Array[float] = []
	for shot: Array in ear.shots:
		pitches.append(shot[2])
	assert_eq(pitches[0], 1.0)
	assert_gt(pitches[1], pitches[0])
	assert_gt(pitches[2], pitches[1], "the level is one step further up")


func test_solo_a_run_that_won_only_a_level() -> void:
	_show(_lost())
	_live(12.0)
	_assert_told([[&"prize", SummaryScreen.BELLS_S], [&"lost_tune", SummaryScreen.BELLS_S + TUNING.lost_after_s]], "no fanfare for a loss")


func test_solo_with_nothing_to_tell_the_tune_answers_the_bells() -> void:
	_show(_lost(0, false))
	_live(12.0)
	_assert_told([[&"lost_tune", SummaryScreen.BELLS_S]])


func test_solo_with_less_flashing_the_rows_come_together_and_after_the_bells() -> void:
	_show(_lost(3))
	HurtCues.reduce_flashes = true
	_live(SummaryScreen.BELLS_S - 0.1)
	assert_eq(screen.prizes_shown(), 0)
	_live(0.2)
	assert_eq(screen.prizes_shown(), 3)
	_live(10.0)
	# 2026-12-23, change a-tono: rows that come together are strummed (`strum_gap_s`), and no longer `prize_gap_s` apart.
	var last: float = SummaryScreen.BELLS_S + 2.0 * TUNING.strum_gap_s
	_assert_told([[&"prize", SummaryScreen.BELLS_S], [&"prize", SummaryScreen.BELLS_S + TUNING.strum_gap_s], [&"prize", last], [&"prize", last + TUNING.level_after_s], [&"lost_tune", last + TUNING.level_after_s + TUNING.lost_after_s]])


## siempre-a-la-vista: a press brings out whatever was still to come.
# 2026-12-23, change a-tono: it is one strum, a pluck a row and the big one last. This change had made of it one pluck for
# all, which did not tell one prize from six.
func test_solo_a_press_that_shows_it_all_is_one_strum() -> void:
	for big: bool in [false, true]:
		var made := _lost(4)
		made.prizes[3].completes = big
		_show(made)
		_live(SummaryScreen.BELLS_S + 0.1)
		assert_eq(_ids(), [&"prize"] as Array[StringName], "the first came by itself")
		screen.show_all_prizes()
		var pressed_s: float = now_s
		_live(10.0)
		var first: float = pressed_s + (TUNING.strum_gap_s - 0.1)
		var told: float = first + 2.0 * TUNING.strum_gap_s
		var level: float = told + TUNING.level_after_s
		_assert_told([[&"prize", first], [&"prize", first + TUNING.strum_gap_s], [&"prize_big" if big else &"prize", told], [&"prize", level],
				[&"lost_tune", maxf(told + (TUNING.lost_after_big_s if big else TUNING.lost_after_s), level + TUNING.lost_after_s)]], "big %s" % big)
		shell.free()


## The rows come at the press, and what they say waits for the bells.
func test_solo_a_press_under_the_bells_puts_nothing_over_them() -> void:
	_show(_lost(3))
	_live(1.2)
	screen.show_all_prizes()
	assert_eq(screen.prizes_shown(), 3)
	_live(10.0)
	# 2026-12-23, change a-tono: three plucks for the three, and no longer one.
	var strum: float = TUNING.strum_gap_s
	var last: float = SummaryScreen.BELLS_S + 2.0 * strum
	var level: float = last + TUNING.level_after_s
	_assert_told([[&"prize", SummaryScreen.BELLS_S], [&"prize", SummaryScreen.BELLS_S + strum], [&"prize", last], [&"prize", level], [&"lost_tune", level + TUNING.lost_after_s]])


## con-los-dedos: a phone's back stays on the summary while there are prizes to come, and shows them: no sound of going.
func test_solo_a_phones_back_that_shows_it_all_is_heard_once() -> void:
	TouchNames.on = true
	for at_s: float in [2.0, SummaryScreen.BELLS_S + 0.1]:
		_show(_lost(4))
		_live(at_s)
		var heard: int = ear.shots.size()
		ear.shots.clear()
		screen.home_button.grab_focus()
		var back := InputEventAction.new()
		back.action = &"ui_cancel"
		back.pressed = true
		menus._input(back)
		screen._unhandled_input(back)
		assert_eq(screen.prizes_shown(), 4)
		assert_eq(shell.flow, GameShell.Flow.SUMMARY, "it stays")
		_live(10.0)
		var left: Array[StringName] = []
		left.resize(4 - heard + 1)
		left.fill(&"prize")
		left.append(&"lost_tune")
		assert_eq(_ids(), left, "what was left in one strum, the level and the tune, from %.1f" % at_s)
		shell.free()


func test_solo_the_tune_waits_for_the_chord_of_a_big_prize() -> void:
	var made := _lost(0, false)
	var big := RunPrize.keepsake(Recuerdos.data(KNIFE), false)
	big.completes = true
	made.prizes.append(big)
	_show(made)
	_live(12.0)
	_assert_told([[&"prize_big", SummaryScreen.BELLS_S], [&"lost_tune", SummaryScreen.BELLS_S + TUNING.lost_after_big_s]])


# A page or a window over the summary, by its button's name, and back from it.
func _open(door: StringName) -> void:
	screen.perfil = Perfil.load_from(Perfil.path_beside(settings_path))
	screen.settings = shell.settings
	match door:
		&"Recuerdos":
			screen.open_recuerdos()
		&"Oficio":
			screen.open_oficio()
		&"Pinta":
			screen.open_pinta()
	assert_false(screen.panel.visible, "%s is over it" % door)
	# What opens has its own sounds.
	_said()


func _shut(door: StringName) -> void:
	if door == &"Recuerdos":
		screen._close_recuerdos()
	else:
		screen._close_window(screen.restart_button)
	assert_true(screen.panel.visible)
	ear.shots.clear()


func test_solo_a_page_over_the_summary_holds_the_rest_back() -> void:
	_show(_lost(1))
	_live(1.0)
	_open(&"Recuerdos")
	_live(5.0)
	assert_eq(_ids(), NONE)
	_shut(&"Recuerdos")
	var back_s: float = now_s
	_live(8.0)
	# No tune: whoever opened a page has gone on, and it would answer "Volver".
	var first: float = back_s + SummaryScreen.PRIZE_FIRST_S
	_assert_told([[&"prize", first], [&"prize", first + TUNING.level_after_s]], "when they can be seen, and not with the button")


## The rows are all out, and what is left is the level and the tune.
func test_solo_a_page_opened_after_the_last_row_holds_the_level_back() -> void:
	for door: StringName in [&"Recuerdos", &"Oficio", &"Pinta"] as Array[StringName]:
		_show(_lost(1))
		_live(SummaryScreen.BELLS_S + SummaryScreen.PRIZE_EVERY_S + 0.1)
		assert_eq(_ids(), [&"prize"] as Array[StringName], "its row is out")
		_open(door)
		_live(5.0)
		assert_eq(_ids(), NONE, "nothing over %s" % door)
		_shut(door)
		var back_s: float = now_s
		_live(8.0)
		_assert_told([[&"prize", back_s + SummaryScreen.PRIZE_FIRST_S]], "the level, and no tune after %s" % door)
		shell.free()


func test_solo_a_page_opened_before_the_tune_has_none() -> void:
	_show(_lost(0, false))
	_live(1.0)
	_open(&"Recuerdos")
	_live(5.0)
	assert_eq(_ids(), NONE)
	_shut(&"Recuerdos")
	_live(8.0)
	assert_eq(_ids(), NONE)


func test_solo_with_less_flashing_a_page_holds_back_the_sounds_that_wait() -> void:
	_show(_lost(3))
	HurtCues.reduce_flashes = true
	_live(SummaryScreen.BELLS_S + 0.1)
	assert_eq(screen.prizes_shown(), 3, "every row at once")
	assert_eq(_ids(), [&"prize"] as Array[StringName])
	_open(&"Recuerdos")
	_live(5.0)
	assert_eq(_ids(), NONE, "the other two wait under the page")
	_shut(&"Recuerdos")
	var back_s: float = now_s
	_live(8.0)
	assert_almost_eq(float(ear.shots[0][1]), back_s + SummaryScreen.PRIZE_FIRST_S, NEAR_S)
	assert_eq(_ids(), [&"prize", &"prize", &"prize"] as Array[StringName], "the two and the level")


## No bells: the guest who lost the host is alive, and their run may go on.
func test_a_line_that_dropped_has_no_losing_tune_for_whoever_was_alive() -> void:
	var made := _lost(1, false)
	made.entries = [_alive(), _dead(5)] as Array[Dictionary]
	made.bells_s = 0.0
	made.cut = true
	_show(made, false)
	_live(10.0)
	_assert_told([[&"prize", SummaryScreen.PRIZE_FIRST_S]], "nor a wait for bells that rang long ago")
	assert_eq(screen.heading.text, SummaryScreen.CUT_HEADING)


## irse-tambien-cuenta: a run they gave up on their feet counts, and closes as they chose it.
func test_solo_a_run_given_up_alive_has_no_losing_tune() -> void:
	var made := _lost(1, false)
	made.entries = [_alive()] as Array[Dictionary]
	made.bells_s = 0.0
	made.cut_short(RunSummary.CutBy.GIVING_UP, HOST)
	_show(made, false)
	_live(10.0)
	_assert_told([[&"prize", SummaryScreen.PRIZE_FIRST_S]])
	assert_eq(screen.heading.text, SummaryScreen.GIVEN_UP_HEADING)


func test_a_line_that_dropped_after_their_own_death_has_it() -> void:
	var made := _lost(1, false)
	made.bells_s = 0.0
	made.cut = true
	_show(made, false)
	_live(10.0)
	_assert_told([[&"prize", SummaryScreen.PRIZE_FIRST_S], [&"lost_tune", SummaryScreen.PRIZE_FIRST_S + TUNING.lost_after_s]])


## Their party landed later: whoever had died on the way hears no bells now, and waits for the picture alone.
func test_whoever_died_before_the_landing_waits_for_the_picture_alone() -> void:
	var made := _lost(1, false)
	made.entries = [_dead(), _alive(5)] as Array[Dictionary]
	made.bells_s = 0.0
	made.landed = true
	_show(made)
	var clear_s: float = 0.0
	while shell.fade.is_busy():
		_live(FRAME_S)
		clear_s = now_s
	assert_gt(clear_s, 0.8)
	_live(10.0)
	var first: float = clear_s + SummaryScreen.PRIZE_FIRST_S
	_assert_told([[&"prize", first], [&"lost_tune", first + TUNING.lost_after_s]])


# A run of this machine's player and a friend, Papo, in one session.
func _with_papo() -> void:
	_shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session._add_player(PAPO)
	shell.session.roster[PAPO] = "Papo"


## Papo waits on the far shore, and then the last one alive dies: the party landed, and the bells ring all the same.
func test_a_friend_had_landed_and_the_last_death_still_has_its_bells() -> void:
	ShortJourney.use()
	_with_papo()
	shell.travel.travel(Journey.island_id(Journey.island_count()))
	await wait_process_frames(2)
	IslandArrival.hold(shell.session.body(PAPO))
	assert_eq(shell.flow, GameShell.Flow.RUN)
	# The fades of the way there.
	shell.fade.fade_in(0.0)
	shell.session.body(HOST).meters.dead = true
	screen = shell.screen as SummaryScreen
	assert_not_null(screen)
	assert_true(screen.summary.landed)
	assert_null(screen.ending, "whoever died sees no landing")
	for node: Node in [screen, screen.strip, shell.fade]:
		node.set_process(false)
	var died_s: float = now_s
	ear.shots.clear()
	_live(15.0)
	assert_gt(float(ear.shots[0][1]) - died_s, SummaryScreen.BELLS_S - NEAR_S, "nothing over the bells")
	assert_eq(_ids().back(), &"lost_tune")


## A run that ends some time after its last death waits for what is left of the bells, and no more.
func test_a_run_that_ends_after_the_death_waits_for_what_is_left_of_the_bells() -> void:
	for later: float in [0.0, 1.0, 10.0] as Array[float]:
		_with_papo()
		shell.session.body(HOST).meters.dead = true
		assert_eq(shell.flow, GameShell.Flow.RUN, "Papo is still in it")
		now_s += later
		# His line had fallen, and the host takes him out.
		shell.session._remove_player(PAPO)
		screen = shell.screen as SummaryScreen
		assert_not_null(screen)
		assert_almost_eq(screen.summary.bells_s, maxf(SummaryScreen.BELLS_S - later, 0.0), 0.001, "%.0f s later" % later)
		shell.free()


func test_four_players_all_dead_have_the_same_order() -> void:
	var made := _lost(1)
	made.entries = [_dead(), _dead(5), _dead(7), _dead(9)] as Array[Dictionary]
	_show(made, true, 7)
	_live(12.0)
	assert_almost_eq(float(ear.shots[0][1]), SummaryScreen.BELLS_S, NEAR_S)
	assert_eq(_ids(), [&"prize", &"prize", &"lost_tune"] as Array[StringName])


func test_solo_sent_back_the_tune_falls_over_the_scene_and_not_again() -> void:
	var made := _lost()
	made.entries = [_alive()] as Array[Dictionary]
	made.bells_s = 0.0
	made.ending_id = DataEnums.Ending.DEVUELTO
	made.ending_pages = [{"header": "", "text": "Devuelto"}] as Array[Dictionary]
	_show(made)
	assert_not_null(screen.ending, "its scene plays first")
	_live(6.0)
	_assert_told([[&"lost_tune", SummaryScreen.BELLS_S]])
	ear.shots.clear()
	screen._on_ending_finished()
	_live(6.0)
	assert_eq(_ids(), [&"prize"] as Array[StringName], "the level, and no second tune")


## Known already, so Esc leaves it: its tune does not fall over the prizes, and it is not lost.
func test_solo_a_scene_left_before_its_tune_has_it_at_the_end() -> void:
	var made := _lost(2)
	made.entries = [_alive()] as Array[Dictionary]
	made.bells_s = 0.0
	made.ending_id = DataEnums.Ending.DEVUELTO
	made.ending_name = "Devuelto"
	made.ending_pages = [{"header": "", "text": "Devuelto"}] as Array[Dictionary]
	_show(made)
	_live(1.0)
	screen.ending.advance(LibretaEnding.ACCEPT_DELAY_S)
	screen.ending.leave()
	assert_null(screen.ending, "left for the summary")
	_live(8.0)
	var second: float = 1.0 + SummaryScreen.PRIZE_FIRST_S + SummaryScreen.PRIZE_EVERY_S
	var level: float = second + TUNING.level_after_s
	_assert_told([[&"prize", 1.0 + SummaryScreen.PRIZE_FIRST_S], [&"prize", second], [&"prize", level], [&"lost_tune", level + TUNING.lost_after_s]])


func test_solo_a_landing_keeps_its_tune_first() -> void:
	var made := _lost(1, false)
	made.bells_s = 0.0
	made.entries = [_alive()] as Array[Dictionary]
	made.landed = true
	made.ending = true
	made.landing = [{"header": "", "text": "Llegué."}] as Array[Dictionary]
	_show(made)
	assert_eq(_ids(), [&"landing_tune"] as Array[StringName])
	_live(3.0)
	assert_eq(_ids(), NONE)
	screen._on_ending_finished()
	_live(8.0)
	assert_eq(_ids(), [&"prize"] as Array[StringName], "and nothing falls after it")


## They landed, and a friend's death on the other shore is what ended the run.
func test_a_landing_waits_for_the_bells_of_a_friend() -> void:
	for early: bool in [false, true]:
		var made := _lost(0, false)
		made.entries = [_alive(), _dead(5)] as Array[Dictionary]
		made.landed = true
		made.ending = true
		made.ending_name = "Llegaste"
		made.landing = [{"header": "", "text": "Llegué."}] as Array[Dictionary]
		_show(made)
		_live(1.0)
		if early:
			screen.ending.advance(LibretaEnding.ACCEPT_DELAY_S)
			screen.ending.leave()
			assert_eq(_said(), [&"note_shut"] as Array[StringName])
		_live(7.0)
		_assert_told([[&"landing_tune", SummaryScreen.BELLS_S]], "also for who leaves the card early: %s" % early)
		shell.free()


## The whole of it in the engine's own frames: a lone player dies in a run started from the title.
func test_solo_in_a_real_run() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	# What happens in a player's first moments is no news to AlarmSounds.
	await wait_seconds(AlarmSoundTuning.standard().settle_s + 1.0)
	var began_ms: int = Time.get_ticks_msec()
	var heard: Array[Array] = []
	var note := func(id: StringName) -> void: heard.append([id, (Time.get_ticks_msec() - began_ms) / 1000.0])
	AudioManager.sfx_played.connect(note)
	shell.session.body(HOST).meters.dead = true
	var summary := shell.screen as SummaryScreen
	assert_not_null(summary)
	await wait_until(func() -> bool: return not heard.is_empty() and heard.back()[0] == &"lost_tune", 15.0)
	AudioManager.sfx_played.disconnect(note)
	var told: Array[StringName] = [&"died"]
	for prize: RunPrize in summary.summary.prizes:
		told.append(TUNING.sound_of(prize))
	if summary.summary.experiencia_after > summary.summary.experiencia_before:
		told.append(TUNING.level_id)
	told.append(&"lost_tune")
	var ids: Array[StringName] = []
	for each: Array in heard:
		ids.append(each[0])
	assert_eq(ids, told)
	assert_gt(float(heard[1][1]), SummaryScreen.BELLS_S - NEAR_S, "nothing over the bells")


# --- how far it got ------------------------------------------------------------------------------

func test_solo_a_record_is_cheered_after_the_bells_and_before_the_prizes() -> void:
	var made := _lost(1, false)
	made.mile = 28
	made.best_mile_before = 20
	_show(made)
	_live(0.6)
	assert_eq(screen.strip.shown_mile, 0.0, "nobody could see it sail yet")
	_live(12.0)
	var prize: float = SummaryScreen.BELLS_S + SummaryScreen.AFTER_CHEER_S
	_assert_told([[&"morale_up", SummaryScreen.BELLS_S], [&"prize", prize], [&"lost_tune", prize + TUNING.lost_after_s]])


func test_solo_a_record_and_nothing_won() -> void:
	var made := _lost(0, false)
	made.mile = 28
	made.best_mile_before = 20
	_show(made)
	_live(8.0)
	_assert_told([[&"morale_up", SummaryScreen.BELLS_S], [&"lost_tune", SummaryScreen.BELLS_S + TUNING.lost_after_s]], "the cheer is told too")


func test_solo_the_raft_gets_there_as_the_bells_end() -> void:
	var made := _lost(0, false)
	made.mile = 28
	made.best_mile_before = 20
	_show(made)
	_live(SummaryScreen.BELLS_S - 0.2)
	assert_between(screen.strip.shown_mile, 15.0, 27.9, "it takes its time")
	assert_eq(_ids(), NONE)
	_live(0.3)
	assert_true(screen.strip.arrived())
	assert_eq(_ids(), [&"morale_up"] as Array[StringName], "the cheer is heard as the flag is taken along")


func test_solo_a_far_run_sails_on_past_the_bells() -> void:
	var made := _lost(1, false)
	made.mile = 80
	made.best_mile_before = 35
	_show(made)
	_live(12.0)
	var there: float = float(ear.shots[0][1])
	assert_gt(there, SummaryScreen.BELLS_S + 0.3)
	_assert_told([[&"morale_up", there], [&"prize", there + SummaryScreen.AFTER_CHEER_S], [&"lost_tune", there + SummaryScreen.AFTER_CHEER_S + TUNING.lost_after_s]])


func test_solo_with_less_flashing_the_cheer_waits_too() -> void:
	var made := _lost(2, false)
	made.mile = 28
	made.best_mile_before = 20
	_show(made)
	HurtCues.reduce_flashes = true
	_live(1.5)
	assert_true(screen.strip.arrived(), "the raft is there at once")
	assert_eq(_ids(), NONE)
	_live(10.0)
	assert_almost_eq(float(ear.shots[0][1]), SummaryScreen.BELLS_S, NEAR_S)
	assert_almost_eq(float(ear.shots[1][1]), SummaryScreen.BELLS_S + SummaryScreen.AFTER_CHEER_S, NEAR_S)
	assert_eq(_ids(), [&"morale_up", &"prize", &"prize", &"lost_tune"] as Array[StringName])


## tu-mejor-viaje: a landing sooner than any before it is cheered too, once, with its tune over.
func test_solo_the_quickest_landing_is_cheered_once() -> void:
	var made := _lost(1, false)
	made.bells_s = 0.0
	made.entries = [_alive()] as Array[Dictionary]
	made.landed = true
	made.ending = true
	made.mile = Journey.total_miles()
	made.best_mile_before = made.mile
	made.length_s = 2000.0
	made.best_trip_before_s = 2400
	made.landing = [{"header": "", "text": "Llegué."}] as Array[Dictionary]
	_show(made)
	_live(2.0)
	assert_eq(_ids(), [&"landing_tune"] as Array[StringName])
	screen._on_ending_finished()
	_live(12.0)
	assert_eq(_ids(), [&"morale_up", &"prize"] as Array[StringName])


func test_solo_no_record_no_cheer_and_no_wait() -> void:
	for best: int in [0, 28, 40]:
		var made := _lost(1, false)
		made.mile = 28
		made.best_mile_before = best
		_show(made)
		_live(12.0)
		_assert_told([[&"prize", SummaryScreen.BELLS_S], [&"lost_tune", SummaryScreen.BELLS_S + TUNING.lost_after_s]], "best %d" % best)
		assert_true(screen.strip.arrived())
		shell.free()


# --- the seats of a rematch ----------------------------------------------------------------------

const YUNI: int = HOST
const PAPO: int = 5
const CUCA: int = 7

var lobby: LobbyScreen


func _lobby(host: bool, rematch: bool) -> void:
	lobby = LOBBY_SCENE.instantiate() as LobbyScreen
	lobby.is_host = host
	lobby.rematch = rematch
	shell.add_child(lobby)


# Who is aboard, in the look of their place; the peers in `reading` are still on their summary.
func _list(peers: Array[int], reading: Array[int] = [], shirts: Dictionary[int, String] = {}) -> void:
	var roster: Dictionary[int, String] = {}
	var looks: Dictionary[int, Array] = {}
	var away: Dictionary[int, bool] = {}
	for at: int in peers.size():
		roster[peers[at]] = "Tita%d" % peers[at]
		looks[peers[at]] = [at, shirts.get(peers[at], "")]
	for peer: int in reading:
		away[peer] = true
	lobby.show_roster(roster, HOST, looks, away)


# Everything heard in `seconds`.
func _wait(seconds: float) -> Array[StringName]:
	for i: int in roundi(seconds / FRAME_S):
		now_s += FRAME_S
		menus.step()
	return _ids()


func test_a_friend_who_still_reads_sits_down_when_they_do() -> void:
	_shell()
	_lobby(true, true)
	_list([YUNI])
	assert_eq(_wait(1.0), NONE)
	_list([YUNI, PAPO])
	assert_eq(_wait(0.2), NONE, "whether he still reads is told a moment later")
	_list([YUNI, PAPO], [PAPO])
	assert_eq(_wait(3.0), NONE, "nobody sat down, and nobody says anything")
	_list([YUNI, PAPO])
	assert_eq(_said(), [&"seat_in"] as Array[StringName], "there he is")
	assert_eq(_wait(3.0), NONE, "once, and not a word from him")
	_list([YUNI])
	assert_eq(_said(), [&"seat_out"] as Array[StringName])


## Nobody saw them sit down, so nobody gets up: gone home from their summary, or their line fell as the call came.
func test_a_friend_who_never_sat_down_leaves_no_chair() -> void:
	_shell()
	_lobby(true, true)
	_list([YUNI])
	_wait(1.0)
	_list([YUNI, PAPO], [PAPO])
	_wait(3.0)
	_list([YUNI])
	assert_eq(_wait(1.0), NONE, "he went home from what he was reading")
	_list([YUNI, PAPO])
	_wait(TUNING.seat_after_s - 0.2)
	_list([YUNI])
	assert_eq(_wait(1.0), NONE, "nor one who was hardly on the list")


func test_a_friend_who_reads_nothing_sits_down_a_moment_after_the_call() -> void:
	_shell()
	_lobby(true, true)
	_list([YUNI])
	_wait(1.0)
	_list([YUNI, PAPO])
	assert_eq(_wait(TUNING.seat_after_s - 0.1), NONE)
	_list([YUNI, PAPO, CUCA])
	assert_eq(_wait(0.2), [&"seat_in"] as Array[StringName], "one who comes after him does not make him wait again")
	assert_eq(_wait(TUNING.seat_after_s), [&"seat_in"] as Array[StringName], "and she sits too")
	assert_eq(_wait(2.0), NONE)


func test_somebody_new_in_a_first_lobby_sits_down_at_once() -> void:
	_shell()
	_lobby(true, false)
	_list([YUNI])
	assert_eq(_wait(1.0), NONE)
	_list([YUNI, PAPO])
	assert_eq(_said(), [&"seat_in"] as Array[StringName])
	assert_eq(_wait(2.0), NONE)


func test_a_new_shirt_still_says_a_syllable() -> void:
	_shell()
	_lobby(true, true)
	_list([YUNI, PAPO, CUCA])
	_wait(1.0)
	_list([YUNI, PAPO, CUCA], [], {CUCA: "2.0.0.0"})
	assert_eq(_wait(TUNING.look_after_s + 0.1), [HablaVoice.of_player(2).id] as Array[StringName])
	# Papo gets up: she moves up a place on the raft, and nobody changed.
	_list([YUNI, CUCA], [], {CUCA: "2.0.0.0"})
	assert_eq(_said(), [&"seat_out"] as Array[StringName])


## The guest does not know who reads: whoever is listed stands there on their screen.
func test_a_guest_in_a_rematch_hears_who_comes_after_them() -> void:
	_shell()
	_lobby(false, true)
	_list([YUNI, PAPO])
	assert_eq(_wait(1.0), NONE, "their own seat was heard with \"Al bote\"")
	_list([YUNI, PAPO, CUCA])
	assert_eq(_said(), [&"seat_in"] as Array[StringName])


func test_solo_a_lone_host_hears_nobody() -> void:
	_shell()
	for rematch: bool in [false, true]:
		_lobby(true, rematch)
		_list([YUNI])
		assert_eq(_wait(3.0), NONE)
		lobby.free()


# --- the raft's name -----------------------------------------------------------------------------

func test_solo_a_name_that_cannot_be_paid_is_refused() -> void:
	_shell()
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	var page := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
	shell.add_child(page)
	page.show_profile(perfil)
	page.show_side(RecuerdosScreen.PageSide.RAFT)
	_said()
	var ware: Button = page.raft_page.buttons()[0]
	ware.pressed.emit()
	assert_eq(_said(), [&"refuse"] as Array[StringName], "closed until every boost is bought")
	for boost: StringName in Puntos.tuning().boosts:
		perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank[boost]
	perfil.puntos = page.raft_page.wares[0].cost - 1
	ware.pressed.emit()
	assert_eq(_said(), [&"refuse"] as Array[StringName], "one short")
	# On a phone a tap is how a row is read.
	TouchNames.on = true
	ware.pressed.emit()
	assert_does_not_have(_said(), &"refuse")
	TouchNames.on = false
	perfil.puntos += 1
	ware.pressed.emit()
	assert_does_not_have(_said(), &"refuse")
	assert_true(RaftShop.owns(perfil, page.raft_page.wares[0].id), "and paid for it says yes")


# --- papers --------------------------------------------------------------------------------------

func _card(lines: int, scene: int = 0) -> LibretaEnding:
	var card := ENDING_SCENE.instantiate() as LibretaEnding
	shell.add_child(card)
	card.set_process(false)
	var pages: Array[Dictionary] = []
	for i: int in lines:
		pages.append({"header": "Día %d" % i, "text": "Llegamos de noche y sin remos, y to' el mundo estaba contando los que faltaban. ".repeat(3)})
	card.play(pages, scene, EndingPicture.new() if scene > 0 else null)
	return card


func test_solo_a_leaf_that_turns_is_a_leaf_and_the_libreta_shuts() -> void:
	_shell()
	var card := _card(14)
	assert_eq(_said(), NONE, "the first line has the landing's tune")
	var turned: int = 0
	for i: int in 13:
		card._step()
		var leaf: bool = card.leaves_turned > turned
		turned = card.leaves_turned
		assert_eq(_said(), [&"page_turn" if leaf else &"pencil_line"] as Array[StringName], "line %d" % (i + 2))
	assert_gt(turned, 0, "that many days fill more than two leaves")
	card._step()
	assert_eq(_said(), [&"note_shut"] as Array[StringName])
	assert_eq(_said(), NONE)


func test_solo_what_is_said_over_a_picture_is_not_written() -> void:
	_shell()
	var card := _card(5, 3)
	assert_eq(_said(), NONE)
	for i: int in 2:
		card._step()
		assert_eq(_said(), NONE)
	card._step()
	assert_eq(_said(), [&"page_turn"] as Array[StringName], "the libreta comes")
	card._step()
	assert_eq(_said(), [&"pencil_line"] as Array[StringName])
	card._step()
	assert_eq(_said(), [&"note_shut"] as Array[StringName])


func test_solo_a_scene_alone_shuts_no_libreta() -> void:
	_shell()
	var card := _card(2, 2)
	_said()
	card._step()
	card._step()
	assert_false(card.is_playing())
	assert_eq(_said(), NONE)


## In the engine's own frames, for the second sound came one frame after the first.
func test_solo_the_map_is_folded_once_whatever_folds_it() -> void:
	_shell()
	menus.set_process(true)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_physics_frames(5)
	var menu: PauseMenu = shell.hud.pause_menu
	for how: Key in [KEY_M, KEY_ESCAPE, KEY_NONE] as Array[Key]:
		for round_no: int in 3:
			menu.toggle_map()
			await wait_process_frames(3)
			assert_eq(_papers(), [&"map_open"] as Array[StringName])
			if how == KEY_NONE:
				(menu.view as MapPage).back_button.pressed.emit()
			else:
				_key(how, true)
			await wait_process_frames(5)
			# Let go too: a key left down is still down for the scripts that run after this one.
			if how != KEY_NONE:
				_key(how, false)
				await wait_process_frames(1)
			assert_false(menu.visible)
			assert_eq(_papers(), [&"map_close"] as Array[StringName], "%s" % OS.get_keycode_string(how))


## A death with the map open: what goes is the whole screen, and nobody folds a map.
func test_solo_a_run_that_ends_folds_no_map() -> void:
	_shell()
	menus.set_process(true)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_physics_frames(5)
	shell.hud.pause_menu.toggle_map()
	await wait_process_frames(3)
	_papers()
	shell.session.body(HOST).meters.dead = true
	await wait_process_frames(5)
	assert_does_not_have(_papers(), &"map_close")


func _key(key: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = down
	Input.parse_input_event(event)


# What the menus were heard to do since the last look.
func _papers() -> Array[StringName]:
	return _ids().filter(func(id: StringName) -> bool: return [&"map_open", &"map_close", &"ui_press", &"ui_back"].has(id))


# --- nothing changed -----------------------------------------------------------------------------

func test_every_sound_they_name_is_in_the_bank() -> void:
	assert_eq(TUNING.problems(), PackedStringArray())
	for id: StringName in [TUNING.level_id, TUNING.lost_id, TUNING.said_id(MenuSoundTuning.Said.ABOARD), JourneyStrip.RECORD_SOUND]:
		assert_not_null(ear.bank.entry(id), "%s is in the sound bank" % id)
	assert_ne(TUNING.level_id, TUNING.prize_big_id, "a loss is no feast")
	var wrong := TUNING.duplicate() as MenuSoundTuning
	wrong.lost_after_big_s = -1.0
	assert_eq(wrong.problems().size(), 1)


func test_listening_changes_nothing() -> void:
	var made := _lost(2)
	made.mile = 28
	made.best_mile_before = 20
	_show(made)
	var before: Array = [made.prizes.size(), made.mile, made.best_mile_before, made.experiencia_after, screen.rows(), screen.prize_lines()]
	_live(8.0)
	assert_eq([made.prizes.size(), made.mile, made.best_mile_before, made.experiencia_after, screen.rows(), screen.prize_lines()], before)
