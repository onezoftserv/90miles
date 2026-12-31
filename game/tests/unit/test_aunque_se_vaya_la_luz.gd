extends GutTest
## aunque-se-vaya-la-luz: a kept run survives what it was kept for. At a run's end the profile is written
## before the kept run goes, and a kept run whose end the profile already has is over; right after a crash
## a new run asks before it takes the old one's place; the furthest mile goes on with the run. Through the
## game shell, with exactly 1 player, offline (and one player hosting alone, for the party's file).

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SEED: int = 7
const NEXT_SEED: int = 8
## Another window's run.
const OTHER_SEED: int = 99
## Another window's silence counts in real seconds, and a busy machine takes longer than the game's own limit to
## start two runs. Here it is over only when a test says so.
const NEVER_S: float = 600.0

var _shell: GameShell
var _path: String
# Held, so every shell reads these numbers.
var _tuning: RunSaveTuning
var _silent_s: float = 0.0


func before_each() -> void:
	RunSave.enabled = true
	_tuning = RunSaveTuning.standard()
	_silent_s = _tuning.silent_after_s
	_tuning.silent_after_s = NEVER_S
	_path = UserTmp.path("test_aunque_se_vaya_la_luz.cfg")
	_forget()
	_shell = _open()


func after_each() -> void:
	_shell._end_run()
	get_tree().paused = false
	NetManager.leave()
	_tuning.silent_after_s = _silent_s
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	for save: RunSave in [RunSave.new(Perfil.path_beside(_path)), PartySave.new(Perfil.path_beside(_path))] as Array[RunSave]:
		save.forget()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_sample(save)))
	_forget_profile()
	for end: String in SafeConfig.ALL_ENDS:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_path + end))


func _forget_profile() -> void:
	for end: String in SafeConfig.ALL_ENDS:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(_path) + end))


func _open(run_seed: int = SEED) -> GameShell:
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = _path
	shell.port = 0
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	shell.settings.name_asked = true
	shell.settings.save()
	shell.show_title()
	return shell


# The game dies as it stands and is opened again: nothing is written or deleted on the way out.
func _crash() -> void:
	_rewrite(_shell.group_save() if _keeper() is PartySaveKeeper else _shell.run_save(), {"writer": "the launch that died"})
	_keeper().file = RunSave.new(UserTmp.path("nowhere_perfil.cfg"))
	_keeper()._done = true
	_shell.free()
	NetManager.leave()
	_shell = _open(NEXT_SEED)


# The file as something else than this launch wrote it.
func _rewrite(save: RunSave, changes: Dictionary) -> void:
	var kept: Dictionary = save.read()
	kept.merge(changes, true)
	var config := ConfigFile.new()
	config.set_value(RunSave.SECTION, "run", kept)
	assert_eq(SafeConfig.save(config, save.path, RunSave._reads), OK)


func _another_window(save: RunSave, open: bool = true) -> void:
	_rewrite(save, {"writer": "another window", "open": open, "at": Time.get_unix_time_from_system()})


# A run of its own that another window plays, or (`open` false) has left for later.
func _another_run(save: RunSave, open: bool = false) -> void:
	assert_eq(DirAccess.copy_absolute(ProjectSettings.globalize_path(_sample(save)), ProjectSettings.globalize_path(save.path)), OK)
	var arrival: Dictionary = save.read()["arrival"]
	arrival["seed"] = OTHER_SEED
	# que-viaje-es: and a name of its own, which the log tells runs apart by.
	var about: Dictionary = RunKind.facts(RunKind.Kind.NORMAL, 0, OTHER_SEED)
	_rewrite(save, {"writer": "another window", "arrival": arrival, "about": about, "open": open, "at": Time.get_unix_time_from_system()})


# A kept run set aside while one was in the file, to make another window's of.
func _sample(save: RunSave) -> String:
	return save.path + ".muestra"


func _keep_sample(save: RunSave) -> void:
	assert_eq(DirAccess.copy_absolute(ProjectSettings.globalize_path(save.path), ProjectSettings.globalize_path(_sample(save))), OK)


# "Jugar a solas" on the title, a yes if it asks, and an oficio.
func _play_solo() -> void:
	_title().ask_solo()
	if _title()._question != null:
		_title()._question.confirmed.emit()
	_title().oficio_screen.pick(&"pescador")


# Nothing can be written to the profile, or it can again.
func _fill_disk(full: bool) -> void:
	var scratch: String = ProjectSettings.globalize_path(Perfil.path_beside(_path) + SafeConfig.TMP)
	assert_eq(DirAccess.make_dir_absolute(scratch) if full else DirAccess.remove_absolute(scratch), OK)


# Neither the profile nor the kept run can be written, or they can again.
func _fill_whole_disk(full: bool) -> void:
	_fill_disk(full)
	var scratch: String = ProjectSettings.globalize_path(_shell.run_save().path + SafeConfig.TMP)
	assert_eq(DirAccess.make_dir_absolute(scratch) if full else DirAccess.remove_absolute(scratch), OK)


# Nobody has written to the file for as long as a window that plays it could be silent.
func _silence_passes() -> void:
	_tuning.silent_after_s = 0.0


# The kept run is over: not offered, and its file goes once no window can be at its summary.
func _it_is_over(save: RunSave) -> void:
	assert_eq(_title().solo_at, TitleScreen.NO_RUN)
	assert_eq(_title().group_at, TitleScreen.NO_RUN)
	assert_false(_title().go_on.visible)
	_silence_passes()
	_shell._offer_runs()
	assert_false(_title().go_on.visible)
	assert_true(save.read().is_empty())
	_tuning.silent_after_s = NEVER_S


func _keeper() -> RunSaveKeeper:
	return RunSaveKeeper.of(_shell.session)


func _title() -> TitleScreen:
	return _shell.screen as TitleScreen


func _kept_seed(save: RunSave) -> int:
	var kept: Dictionary = save.read()
	return kept["arrival"]["seed"] if not kept.is_empty() else 0


# --- a run's end ------------------------------------------------------------------------------------

func test_a_death_is_in_the_profile_before_the_kept_run_goes() -> void:
	_shell.start_solo()
	_shell.session.body(1).meters.dead = true
	assert_eq(_shell.flow, GameShell.Flow.SUMMARY)
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).run_log.size(), 1)
	assert_eq(_kept_seed(_shell.run_save()), SEED, "the disk may not have the profile yet")
	_shell._end_run()
	assert_true(_shell.run_save().read().is_empty(), "it goes with the summary")
	_shell.back_to_title()
	assert_false(_title().go_on.visible)


# A run can end with the player alive (a landing, a chair at the family's table): what is kept stays as it
# was, or the log's end would be older than the file and the run offered again.
func test_a_run_that_ends_well_writes_nothing_more() -> void:
	_shell.start_solo()
	var at: float = _shell.run_save().read()["at"]
	var keeper := _keeper()
	_shell.travel.stayed = true
	_shell.session.body(1).left_island = true
	_shell._check_run_over()
	assert_eq(_shell.flow, GameShell.Flow.SUMMARY)
	assert_false(_shell.session.body(1).meters.dead)
	assert_false(keeper.save())
	assert_eq(float(_shell.run_save().read()["at"]), at)
	_crash()
	_it_is_over(_shell.run_save())


func test_a_full_disk_leaves_the_run_to_go_on_with() -> void:
	_shell.start_solo()
	_fill_disk(true)
	_shell.session.body(1).meters.dead = true
	assert_true((_shell.screen as SummaryScreen).summary.unsaved)
	_shell.back_to_title()
	assert_eq(_kept_seed(_shell.run_save()), SEED, "the profile does not have its end")
	assert_true(_title().go_on.visible)
	_fill_disk(false)


func test_a_disk_with_room_again_gets_the_end_after_all() -> void:
	_shell.start_solo()
	_fill_disk(true)
	_shell.session.body(1).meters.dead = true
	_fill_disk(false)
	_shell.back_to_title()
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).run_log.size(), 1)
	assert_true(_shell.run_save().read().is_empty())
	assert_false(_title().go_on.visible)


# A run never kept: the disk was full before it began.
func test_a_run_with_no_file_gets_its_end_after_all() -> void:
	_fill_whole_disk(true)
	_shell.start_solo()
	_shell.session.body(1).meters.dead = true
	assert_true((_shell.screen as SummaryScreen).summary.unsaved)
	_fill_whole_disk(false)
	_shell.back_to_title()
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).run_log.size(), 1)
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).runs, 1, "counted once")


# Nor is one that still waited for its file, and that file is let be.
func test_a_run_that_waited_gets_its_end_after_all() -> void:
	_shell.start_solo()
	_another_window(_shell.run_save())
	_shell._end_run()
	_shell.start_solo()
	assert_true(_keeper().waits())
	_fill_disk(true)
	_shell.session.body(1).meters.dead = true
	_fill_disk(false)
	_shell._restart_solo()
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).run_log.size(), 1)
	assert_eq(_shell.run_save().read()["writer"], "another window")


func test_the_power_goes_and_the_profile_is_whole() -> void:
	_shell.start_solo()
	_shell.session.body(1).meters.dead = true
	_crash()
	assert_false(_shell.go_on_solo(), "a run is counted once")
	_it_is_over(_shell.run_save())


func test_the_power_goes_and_takes_the_profile() -> void:
	_tuning.silent_after_s = 0.0
	_shell.start_solo()
	_shell.session.body(1).meters.dead = true
	_forget_profile()
	_crash()
	assert_true(_title().go_on.visible, "one of the two is still there")
	assert_true(_shell.go_on_solo())
	assert_eq(_shell.travel.run_seed(), SEED)
	await wait_process_frames(4)


func test_the_same_seed_again_is_another_run() -> void:
	_shell.start_solo()
	_shell.session.body(1).meters.dead = true
	_shell._restart_solo()
	await wait_seconds(1.1)
	assert_true(_keeper().leave())
	_shell.back_to_title()
	assert_true(_title().go_on.visible, "its end is not in the log")
	assert_true(_shell.go_on_solo())
	await wait_process_frames(4)


func test_only_an_end_after_the_last_save_ends_a_kept_run() -> void:
	var save := _shell.run_save()
	var kept: Dictionary = {"arrival": {"seed": SEED}, "at": 100.7}
	assert_true(save.has_ended(kept, [{"run": SEED, "at": 100}]), "the log cuts its seconds off")
	assert_false(save.has_ended(kept, [{"run": SEED, "at": 99}]), "an earlier run of the seed")
	assert_false(save.has_ended(kept, [{"run": NEXT_SEED, "at": 200}]))
	assert_false(save.has_ended(kept, [{"run": SEED}]), "logged before the log kept its hour")
	assert_false(save.has_ended(kept, [{"run": SEED, "at": 200, "cut": true}]), "a guest who lost the host: it may go on")
	assert_false(save.has_ended({}, [{"run": SEED, "at": 200}]))


func test_giving_up_deletes_at_once() -> void:
	_shell.start_solo()
	_keeper().over()
	assert_true(_shell.run_save().read().is_empty())


# Another window may have begun a run in the file while this one's summary was up.
func test_the_summary_takes_only_its_own_run() -> void:
	_shell.start_solo()
	_shell.session.body(1).meters.dead = true
	var arrival: Dictionary = _shell.run_save().read()["arrival"]
	arrival["seed"] = NEXT_SEED
	_rewrite(_shell.run_save(), {"writer": "another window", "arrival": arrival})
	_shell.back_to_title()
	assert_eq(_shell.run_save().read()["writer"], "another window")


func test_hosting_alone_ends_the_same_way() -> void:
	_shell.start_host()
	assert_true(_shell.session.begin_run())
	await wait_process_frames(2)
	_shell.session.body(1).meters.dead = true
	assert_eq(_shell.flow, GameShell.Flow.SUMMARY)
	assert_eq(_kept_seed(_shell.group_save()), SEED)
	_crash()
	assert_false(_shell.go_on_group())
	_it_is_over(_shell.group_save())
	# And with no crash it goes with the summary.
	_shell.start_host()
	assert_true(_shell.session.begin_run())
	await wait_process_frames(2)
	_shell.session.body(1).meters.dead = true
	assert_eq(_kept_seed(_shell.group_save()), NEXT_SEED)
	_shell._end_run()
	assert_true(_shell.group_save().read().is_empty())


# --- right after a crash ----------------------------------------------------------------------------

func test_right_after_a_crash_a_new_run_asks() -> void:
	_shell.start_solo()
	_crash()
	assert_false(_title().go_on.visible, "another window may be playing it")
	_title().ask_solo()
	assert_not_null(_title()._question, "the run is not lost without a word")
	assert_null(_title().oficio_screen)
	_title()._question.cancelled.emit()
	_silence_passes()
	assert_true(await wait_until(func() -> bool: return _title().go_on.visible, 5.0))
	assert_eq(_kept_seed(_shell.run_save()), SEED)


# Said yes at once: the new run is kept too, as soon as it is clear that nobody plays the old one.
func test_the_new_run_takes_the_file_once_the_old_one_is_nobodys() -> void:
	_shell.start_solo()
	_crash()
	_play_solo()
	assert_eq(_shell.flow, GameShell.Flow.RUN)
	assert_true(_keeper().waits())
	assert_eq(_kept_seed(_shell.run_save()), SEED)
	_silence_passes()
	assert_true(await wait_until(func() -> bool: return _kept_seed(_shell.run_save()) == NEXT_SEED, 5.0))
	assert_false(_keeper().waits())


func test_another_window_that_plays_it_is_left_alone() -> void:
	_shell.start_solo()
	_crash()
	var save := _shell.run_save()
	_another_window(save)
	_title().ask_solo()
	assert_eq(_title().solo_at, TitleScreen.NO_RUN)
	assert_null(_title()._question, "nothing of this window's is lost")
	_title().oficio_screen.pick(&"pescador")
	assert_true(_keeper().waits())
	assert_true(_shell.hud.pause_menu.open())
	assert_false(_shell.hud.pause_menu.leave_button.visible, "this one can't be left for later")
	_shell.hud.pause_menu.resume()
	# The other window leaves it for later: "Otra vez" here does not take its place unasked.
	_another_window(save, false)
	assert_false(_keeper().save())
	_shell._restart_solo()
	assert_false(_keeper().save())
	assert_eq(_kept_seed(save), SEED)
	# Giving this one up is not giving up the other.
	_keeper().over()
	assert_eq(_kept_seed(save), SEED)
	# From the title it is offered, and somebody who gives it up has their new run kept.
	_shell.back_to_title()
	assert_true(_title().go_on.visible)
	_play_solo()
	assert_eq(_kept_seed(save), NEXT_SEED)


# This window's run ended, and another's was begun and left, or crashed out of, while the summary was up.
func test_again_from_the_summary_takes_no_other_windows_run() -> void:
	for open: bool in [false, true]:
		_shell.start_solo()
		var save := _shell.run_save()
		_keep_sample(save)
		_shell.session.body(1).meters.dead = true
		_another_run(save, open)
		(_shell.screen as SummaryScreen).restart_requested.emit()
		_silence_passes()
		assert_eq(_shell.flow, GameShell.Flow.RUN)
		assert_false(_keeper().save())
		assert_eq(_kept_seed(save), OTHER_SEED, "crashed" if open else "left for later")
		_tuning.silent_after_s = NEVER_S
		_shell.back_to_title()
		save.forget()


# The other window's run ends while this one's goes on: from then on this one is kept, from where it began.
func test_a_file_that_comes_free_is_taken() -> void:
	_shell.start_solo()
	var save := _shell.run_save()
	_keep_sample(save)
	_keeper().over()
	_shell.back_to_title()
	_another_run(save, true)
	_shell.start_solo()
	_shell.session.body(1).inventory.add(&"rope", 1)
	assert_false(_keeper().save())
	var log := Perfil.load_from(Perfil.path_beside(_path))
	log.run_key = OTHER_SEED
	log.log_run(1, 1, false, "", {"at": int(Time.get_unix_time_from_system())})
	assert_true(log.save())
	assert_false(_keeper().save(), "the other window's summary is up: a power cut must not take that run")
	_silence_passes()
	assert_true(_keeper().save())
	assert_eq(_kept_seed(save), SEED)
	assert_eq(save.read()["arrival"]["bag"].filter(func(stack: Dictionary) -> bool: return stack[&"item_id"] == &"rope").size(), 0, "as it began, not as it is now")


# The yes was for the run as it was then: the other window played on and left it for later.
func test_a_yes_is_for_the_run_asked_about() -> void:
	_shell.start_solo()
	_crash()
	var save := _shell.run_save()
	var title := _title()
	title.ask_solo()
	title._question.confirmed.emit()
	_another_window(save)
	_shell._offer_runs()
	_another_window(save, false)
	_shell._offer_runs()
	title.oficio_screen.pick(&"pescador")
	assert_eq(_shell.flow, GameShell.Flow.TITLE)
	assert_not_null(title._question, "asked again")
	title._question.confirmed.emit()
	assert_eq(_shell.flow, GameShell.Flow.RUN)
	assert_eq(_kept_seed(save), NEXT_SEED)


# Two windows at the title: the other one plays and leaves its run for later.
func test_a_run_another_window_left_meanwhile_is_asked_about() -> void:
	_shell.start_solo()
	assert_true(_keeper().leave())
	var kept: Dictionary = _shell.run_save().read()
	_shell.run_save().forget()
	_shell.back_to_title()
	assert_false(_title().go_on.visible)
	_shell.run_save().write(kept["arrival"], kept["now"], false)
	_another_window(_shell.run_save(), false)
	_title().ask_solo()
	assert_not_null(_title()._question)
	assert_true(_title().go_on.visible)


# The run turns up while the oficio is being picked: left for later by another window, or crashed out of.
func test_a_run_that_turns_up_late_is_asked_about() -> void:
	_shell.start_solo()
	_keep_sample(_shell.run_save())
	_keeper().over()
	for open: bool in [false, true]:
		_shell.back_to_title()
		var title := _title()
		watch_signals(title)
		title.ask_solo()
		assert_not_null(title.oficio_screen)
		_another_run(_shell.run_save(), open)
		_shell._offer_runs()
		assert_eq(title.go_on.visible, not open)
		if not open:
			assert_eq(title.go_on.focus_mode, Control.FOCUS_NONE, "behind the window")
		title.oficio_screen.pick(&"pescador")
		assert_signal_emit_count(title, "solo_requested", 0)
		assert_not_null(title._question)
		title._question.cancelled.emit()
		if not open:
			assert_eq(title.go_on.focus_mode, Control.FOCUS_ALL)
		assert_eq(_kept_seed(_shell.run_save()), OTHER_SEED)
		_shell.run_save().forget()


func test_asked_once_is_enough() -> void:
	_shell.start_solo()
	assert_true(_keeper().leave())
	_shell.back_to_title()
	var title := _title()
	watch_signals(title)
	title.ask_solo()
	title._question.confirmed.emit()
	title.oficio_screen.pick(&"pescador")
	assert_null(title._question)
	assert_signal_emit_count(title, "solo_requested", 1)


# The run on offer was gone on with in another window: it is not this title's to offer, or to ask about.
func test_an_offer_is_taken_back() -> void:
	_shell.start_solo()
	_keep_sample(_shell.run_save())
	assert_true(_keeper().leave())
	_shell.back_to_title()
	var title := _title()
	var top: float = title._menu.offset_top
	assert_true(title.go_on.has_focus())
	_shell.run_save().forget()
	title.ask_solo()
	assert_null(title._question, "it ended there")
	assert_false(title.go_on.visible)
	assert_eq(title._menu.offset_top, top, "the column keeps its place (a-la-entrada)")
	title.oficio_screen.close()
	assert_true((title._menu.get_node(^"Solo") as Button).has_focus())
	_another_run(_shell.run_save())
	_shell._offer_runs()
	assert_true(title.go_on.visible)
	assert_eq(title._menu.offset_top, top)
	# Gone while the question is up, and another one after it: the button takes the focus as before.
	title.ask_solo()
	_shell.run_save().forget()
	_shell._offer_runs()
	title._question.cancelled.emit()
	_another_run(_shell.run_save())
	_shell._offer_runs()
	assert_true(title.go_on.has_focus())
	# It is played there: once it has been seen written to, nothing is asked.
	_another_window(_shell.run_save())
	_shell._offer_runs()
	assert_false(title.go_on.visible)
	_another_window(_shell.run_save())
	title.ask_solo()
	assert_null(title._question)


func test_right_after_a_crash_hosting_asks() -> void:
	_shell.start_host()
	assert_true(_shell.session.begin_run())
	await wait_process_frames(2)
	_crash()
	var title := _title()
	watch_signals(title)
	title.ask_host()
	assert_signal_emit_count(title, "host_requested", 0)
	assert_eq(title._question.question.text, Habla.t(TitleScreen.NEW_QUESTION))
	assert_true(title._question.cancel_button.has_focus())
	title._question.cancelled.emit()
	_silence_passes()
	assert_true(await wait_until(func() -> bool: return not title._group_line.is_empty(), 5.0))
	assert_eq(_kept_seed(_shell.group_save()), SEED)


func _begin_party() -> void:
	assert_eq(_shell.flow, GameShell.Flow.LOBBY)
	assert_true(_shell.session.begin_run())
	await wait_process_frames(2)


# Hosting takes its yes through the lobby.
func test_a_hosted_run_takes_the_file_once_the_old_one_is_nobodys() -> void:
	_shell.start_host()
	await _begin_party()
	_crash()
	_title().ask_host()
	_title()._question.confirmed.emit()
	await _begin_party()
	assert_true(_keeper().waits())
	assert_eq(_kept_seed(_shell.group_save()), SEED)
	_silence_passes()
	assert_true(await wait_until(func() -> bool: return _kept_seed(_shell.group_save()) == NEXT_SEED, 5.0))


func test_hosting_looks_again_and_a_rematch_takes_no_other_windows_run() -> void:
	_shell.start_host()
	await _begin_party()
	var save := _shell.group_save()
	_keep_sample(save)
	_shell.session.body(1).meters.dead = true
	_another_run(save)
	await wait_process_frames(2)
	_shell._rematch()
	await _begin_party()
	assert_false(_keeper().save())
	assert_eq(_kept_seed(save), OTHER_SEED)
	save.forget()
	_shell.back_to_title()
	# Another window leaves a party's run while this title is up.
	var title := _title()
	watch_signals(title)
	_another_run(save)
	title.ask_host()
	assert_signal_emit_count(title, "host_requested", 0)
	assert_eq(title._question.question.text, Habla.t(TitleScreen.GROUP_QUESTION))
	title._question.other_chosen.emit()
	assert_eq(title._question.question.text, Habla.t(TitleScreen.NEW_QUESTION))
	title._question.cancelled.emit()
	assert_eq(_kept_seed(save), OTHER_SEED)
	# And ends it: there is nothing left to go on with.
	save.forget()
	title.ask_host()
	assert_null(title._question)
	assert_signal_emit_count(title, "host_requested", 1)


# --- the furthest mile ------------------------------------------------------------------------------

# Drowns the player halfway through the first crossing, or only leaves them there.
func _sail_halfway() -> int:
	var routes := _shell.session.get_node(^"Routes") as IslandRoutes
	routes.route_started.emit(&"raft", [1] as Array[int])
	var crossing := _shell.crossings[0] as Crossing
	crossing.set_physics_process(false)
	crossing.elapsed_s = crossing.plan.length_s * 0.5
	return Journey.mile_between(1, 0.5)


func test_the_miles_go_on_with_the_run() -> void:
	_tuning.silent_after_s = 0.0
	_shell.start_solo()
	var mile: int = _sail_halfway()
	assert_gt(mile, Journey.mile_at(1))
	assert_true(_keeper().save())
	_crash()
	assert_true(_shell.go_on_solo())
	assert_eq(_shell.sea_mile, mile)
	await wait_process_frames(4)
	# Left for later once more: still there.
	assert_true(_keeper().leave())
	_shell.back_to_title()
	assert_eq(_shell.sea_mile, 0, "a new run starts from Cuba")
	assert_true(_shell.go_on_solo())
	await wait_process_frames(4)
	_shell.session.body(1).meters.dead = true
	assert_eq((_shell.screen as SummaryScreen).summary.mile, mile)


# At 98 of 100 of the last crossing the mile rounds up to the far shore, where only a landing gets.
func test_no_kept_run_has_reached_the_far_shore() -> void:
	_tuning.silent_after_s = 0.0
	_shell.start_solo()
	_shell.sea_mile = Journey.total_miles()
	assert_true(_keeper().leave())
	var kept: Dictionary = _shell.run_save().read()
	assert_eq(kept["now"]["mile"], Journey.total_miles() - 1)
	kept["now"]["mile"] = Journey.total_miles()
	assert_eq(_shell.run_save().worst(kept)["mile"], Journey.total_miles() - 1, "nor one kept by an older build")
	_shell.back_to_title()
	assert_true(_shell.go_on_solo())
	await wait_process_frames(4)
	_shell.session.body(1).meters.dead = true
	assert_eq((_shell.screen as SummaryScreen).summary.mile, Journey.total_miles() - 1)
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).best_mile, Journey.total_miles() - 1)


func test_a_run_kept_before_has_no_miles() -> void:
	_shell.start_solo()
	assert_true(_keeper().leave())
	var save := _shell.run_save()
	var kept: Dictionary = save.read()
	kept["now"].erase("mile")
	assert_eq(save.worst(kept)["mile"], 0)
	_shell.back_to_title()


func test_a_party_goes_on_with_its_miles() -> void:
	_shell.start_host()
	assert_true(_shell.session.begin_run())
	await wait_process_frames(2)
	_shell.sea_mile = 5
	_shell._leave_for_later()
	assert_true(_shell.go_on_group())
	_shell._begin_party_run()
	assert_eq(_shell.sea_mile, 5)
	assert_eq(CoopSession.checked_world_state(_shell.session.join_state()).get(CoopSession.SEA_MILE_KEY), 5, "a guest is told")
	await wait_process_frames(4)
