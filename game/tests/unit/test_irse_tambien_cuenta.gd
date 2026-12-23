extends GutTest
## irse-tambien-cuenta (endings-progression "A run that goes on without its player", ui-shell "Abandoning a run") with
## exactly 1 player, offline (no hosting, no port, no second peer), through the real shell: a run given up counts what
## it was worth, once, and says so before and after.

const RUN: int = 7

var rig: PeopleRig
var shell: GameShell


func before_each() -> void:
	RunSave.enabled = true
	rig = PeopleRig.new(self, "test_irse_tambien_cuenta")
	rig.before()
	shell = rig.shell(RUN)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")


func after_each() -> void:
	RunSave.new(Perfil.path_beside(rig.settings_path)).forget()
	RunSave.enabled = false
	rig.after()


func _perfil() -> Perfil:
	return Perfil.load_from(Perfil.path_beside(rig.settings_path))


func _to_the_second_island() -> void:
	shell.travel.travel(shell.travel.next_id())
	assert_eq(shell.travel.islands_reached, 2)
	await wait_process_frames(2)


# What the run menu says before the run is given up, which it then is.
func _give_up() -> String:
	var menu: PauseMenu = shell.hud.pause_menu
	assert_true(menu.open())
	menu.ask_abandon()
	var said: String = (menu.view as ConfirmBox).line.text
	(menu.view as ConfirmBox).confirm_button.pressed.emit()
	await wait_process_frames(2)
	return said


func test_solo_a_run_given_up_counts_what_it_was_worth() -> void:
	await _to_the_second_island()
	RecuerdosKeeper.of(shell.session).count("route_raft", 1)
	var level: int = _perfil().experiencia_level
	assert_eq(await _give_up(), PauseMenu.COUNTED_LINES[PauseMenu.Role.SOLO])
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	assert_null(shell.session, "the run is gone")
	var summary := shell.screen as SummaryScreen
	assert_eq(summary.heading.text, SummaryScreen.GIVEN_UP_HEADING)
	assert_eq(summary.summary.points_earned, 2 * Puntos.tuning().points_per_island)
	assert_true(summary.summary.entries[0]["left"])
	var kept := _perfil()
	assert_eq(kept.runs, 1)
	assert_eq(kept.puntos, 2 * Puntos.tuning().points_per_island, "like a run that is lost there")
	assert_eq(kept.count_of("route_raft"), 1)
	assert_eq(kept.experiencia_level, level, "the sea is as it was")
	assert_eq(kept.landings, 0)
	assert_eq(kept.run_log[0]["end"], RecuerdosKeeper.LEFT_CAUSE)
	assert_false(kept.run_log[0].has(Perfil.LOG_CUT), "it is over: nothing takes its place")
	assert_false(shell.go_on_solo(), "and its file is gone")


func test_solo_the_summary_goes_again_or_home() -> void:
	await _to_the_second_island()
	await _give_up()
	var summary := shell.screen as SummaryScreen
	assert_true(summary.restart_button.visible)
	assert_eq(summary.restart_button.text, "Otra vez")
	summary.restart_requested.emit()
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.RUN and shell.session != null, 5.0)
	assert_eq(shell.travel.islands_reached, 1, "a new run")
	await _to_the_second_island()
	await _give_up()
	assert_eq(_perfil().runs, 2, "two runs, though they shared a seed")
	assert_eq(_perfil().puntos, 4 * Puntos.tuning().points_per_island)
	(shell.screen as SummaryScreen).home_requested.emit()
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	assert_eq(_perfil().runs, 2, "and the way home counts nothing more")


func test_solo_a_run_hardly_begun_is_lost_and_the_question_says_so() -> void:
	assert_eq(await _give_up(), PauseMenu.ABANDON_LINES[PauseMenu.Role.SOLO])
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	assert_eq(_perfil().runs, 0)
	assert_eq(_perfil().puntos, 0)


# The run is not over: it counts when it is.
func test_solo_a_run_left_by_the_window_waits() -> void:
	await _to_the_second_island()
	shell.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	assert_eq(_perfil().runs, 0)
	shell.back_to_title()
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	assert_true(shell.go_on_solo(), "it can be gone on with")


func test_solo_a_run_left_for_later_waits_and_then_counts_once() -> void:
	await _to_the_second_island()
	shell._leave_for_later()
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	assert_eq(_perfil().runs, 0)
	assert_true(shell.go_on_solo())
	await wait_process_frames(4)
	await _give_up()
	assert_eq(_perfil().runs, 1, "and now it counts, once")
	assert_eq(_perfil().puntos, 2 * Puntos.tuning().points_per_island)


# Who a run cut short leaves on the way and who is out of it.
func test_who_left_the_run_and_who_is_still_in_it() -> void:
	for by: RunSummary.CutBy in [RunSummary.CutBy.LINE, RunSummary.CutBy.LEAVING, RunSummary.CutBy.GIVING_UP]:
		var made := RunSummary.new()
		var lines := DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID)
		made.add_survivor("Yuni", 1, &"", 0, lines, GameState.content)
		made.add_survivor("Papo", 5, &"", 0, lines, GameState.content)
		made.cut_short(by, 5)
		assert_eq(made.entries[0]["left"], by == RunSummary.CutBy.GIVING_UP, "Yuni")
		assert_eq(made.entries[1]["left"], by != RunSummary.CutBy.LINE, "Papo")


# Each heading and line has its English, and the question fits its window in both.
func test_the_question_fits_in_both_languages() -> void:
	await _to_the_second_island()
	var menu: PauseMenu = shell.hud.pause_menu
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		for role: PauseMenu.Role in PauseMenu.COUNTED_LINES:
			menu.open()
			menu.ask_abandon()
			var box := menu.view as ConfirmBox
			box.line.text = Habla.t(PauseMenu.COUNTED_LINES[role])
			await wait_process_frames(2)
			var panel := box.get_node(^"%Panel") as Control
			assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(panel.get_global_rect()), "%s %d: %s" % [locale, role, panel.get_global_rect()])
			menu.resume()
	Habla.set_locale("es")
