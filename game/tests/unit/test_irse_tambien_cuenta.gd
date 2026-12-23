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


# Nothing can be written to the profile, or it can again. The folder in the way has another in it, or the first save that
# failed would take it away.
func _fill_disk(full: bool) -> void:
	var scratch: String = ProjectSettings.globalize_path(Perfil.path_beside(rig.settings_path) + SafeConfig.TMP)
	if full:
		assert_eq(DirAccess.make_dir_recursive_absolute(scratch.path_join("lleno")), OK)
		return
	assert_eq(DirAccess.remove_absolute(scratch.path_join("lleno")), OK)
	assert_eq(DirAccess.remove_absolute(scratch), OK)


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
	assert_false(shell.go_on_solo(), "and nobody goes on with it")
	assert_true(shell.run_save().read().is_empty(), "so its file is gone")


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


# What the summary asks for is worth doing: they make room, and leaving it writes the run down.
func test_solo_a_disk_with_room_again_gets_the_run_after_all() -> void:
	for again: bool in [false, true]:
		await _to_the_second_island()
		_fill_disk(true)
		await _give_up()
		var summary := shell.screen as SummaryScreen
		assert_true(summary.summary.unsaved)
		assert_false(summary.summary.points_spent, "nobody spent anything")
		assert_eq(summary.summary.points_banked, _perfil().puntos + 2 * Puntos.tuning().points_per_island)
		_fill_disk(false)
		(summary.restart_requested if again else summary.home_requested).emit()
		await wait_process_frames(2)
		assert_eq(_perfil().runs, 2 if again else 1)
		assert_eq(_perfil().puntos, (4 if again else 2) * Puntos.tuning().points_per_island)
		if not again:
			assert_false((shell.screen as TitleScreen).go_on.visible)
			shell.start_solo()
			await wait_process_frames(2)


func test_solo_a_full_disk_leaves_the_run_to_go_on_with() -> void:
	await _to_the_second_island()
	assert_true(RunSaveKeeper.of(shell.session).save())
	_fill_disk(true)
	await _give_up()
	(shell.screen as SummaryScreen).home_requested.emit()
	_fill_disk(false)
	assert_eq(_perfil().runs, 0)
	assert_true(shell.go_on_solo(), "it is not lost")
	await wait_process_frames(4)


# Another window has the file, so this run is written nowhere and nobody could go on with it.
func test_solo_the_window_of_a_run_with_no_file_counts_it() -> void:
	await _to_the_second_island()
	var keeper := RunSaveKeeper.of(shell.session)
	keeper.is_free = func() -> bool: return false
	assert_true(keeper.waits())
	shell.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	assert_eq(_perfil().runs, 1)
	assert_eq(_perfil().puntos, 2 * Puntos.tuning().points_per_island)


# Marisol goes on with the others, or was left on the beach by whoever gave up: neither is a death.
func test_whoever_travels_with_them_was_not_lost() -> void:
	var made := RunSummary.new()
	made.set_companions({&"marisol": EndingRoleData.NpcEndState.ANY, &"papo": EndingRoleData.NpcEndState.DIED} as Dictionary[StringName, int])
	assert_eq(made.companions_lost, 2, "a run that ended without landing")
	made.cut_short(RunSummary.CutBy.LEAVING, 5)
	assert_eq(made.companions_lost, 1)


# Who a run cut short leaves on the way and who is out of it.
func test_who_left_the_run_and_who_is_still_in_it() -> void:
	for by: RunSummary.CutBy in RunSummary.CutBy.values():
		var made := RunSummary.new()
		var lines := DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID)
		made.add_survivor("Yuni", 1, &"", 0, lines, GameState.content)
		made.add_survivor("Papo", 5, &"", 0, lines, GameState.content)
		made.cut_short(by, 5)
		assert_eq(made.entries[0]["left"], by in [RunSummary.CutBy.GIVING_UP, RunSummary.CutBy.CALLED_OFF], "Yuni")
		assert_eq(made.entries[1]["left"], by in [RunSummary.CutBy.LEAVING, RunSummary.CutBy.GIVING_UP, RunSummary.CutBy.CALLED_OFF], "Papo")
		assert_eq(made.goes_on(), by in [RunSummary.CutBy.LINE, RunSummary.CutBy.LEAVING, RunSummary.CutBy.SAVED])


# Each heading and line has its English, and the question fits its window in both.
func test_the_question_fits_in_both_languages() -> void:
	await _to_the_second_island()
	var menu: PauseMenu = shell.hud.pause_menu
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var lines: Array[String] = [Habla.t(PauseMenu.COUNTED_LINES[PauseMenu.Role.SOLO]), "%s %s" % [Habla.t(PauseMenu.COUNTED_LINES[PauseMenu.Role.HOST]), Habla.t(PauseMenu.SAVE_INSTEAD)]]
		for guests: String in [PauseMenu.ABANDON_LINES[PauseMenu.Role.CLIENT], PauseMenu.ABANDON_LINE_HELD, PauseMenu.ABANDON_LINE_LAST, PauseMenu.ABANDON_LINE_END]:
			lines.append("%s %s" % [Habla.t(PauseMenu.TAKE_LINE), Habla.t(guests)])
		for line: String in lines:
			menu.open()
			menu.ask_abandon()
			var box := menu.view as ConfirmBox
			box.line.text = line
			await wait_process_frames(2)
			var panel := box.get_node(^"%Panel") as Control
			assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(panel.get_global_rect()), "%s: %s: %s" % [locale, line, panel.get_global_rect()])
			menu.resume()
	Habla.set_locale("es")
