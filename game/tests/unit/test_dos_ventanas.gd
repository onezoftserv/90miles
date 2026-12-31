extends GutTest
## dos-ventanas: two copies of the game open on one computer share the profile and the settings, and
## neither wipes what the other saved. One install; a solo run in each window, or one run played by both.

var _path: String


func before_each() -> void:
	_path = UserTmp.path("test_dos_ventanas.cfg")
	_forget()


func after_each() -> void:
	_forget()


func _forget() -> void:
	for end: String in SafeConfig.ALL_ENDS:
		if FileAccess.file_exists(_path + end):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_path + end))
	SafeConfig.let_go(_path)


func _start() -> void:
	var perfil := Perfil.new(_path)
	perfil.runs = 4
	perfil.puntos = 5
	perfil.album_seen = ["cangrejo"]
	perfil.counts = {"route_raft": 2}
	perfil.carried_xp = {0: 10}
	perfil.experiencia_level = 2
	assert_true(perfil.save())


# A run's end as the keepers write it, in their order.
func _end_run(perfil: Perfil, seed_value: int, islands: int, seen: String) -> void:
	perfil.run_key = seed_value
	perfil.keep_line("línea %s" % seen, "line %s" % seen)
	perfil.keep_run(false, islands)
	perfil.add_count("route_raft")
	perfil.carried_xp[0] = perfil.carried_xp.get(0, 0) + islands
	perfil.log_run(islands, 2, false, seen)
	Puntos.earn(perfil, islands)
	perfil.save()
	perfil.keep_seen(StringName(seen))


func test_two_solo_runs_at_once_both_count() -> void:
	_start()
	var one := Perfil.load_from(_path)
	var two := Perfil.load_from(_path)
	_end_run(one, 11, 2, "medusa")
	_end_run(two, 22, 3, "tiburon")
	var kept := Perfil.load_from(_path)
	assert_eq(kept.runs, 6)
	assert_eq(kept.puntos, 10)
	assert_eq(kept.counts["route_raft"], 4)
	assert_eq(kept.carried_xp[0], 15)
	assert_eq(kept.experiencia_level, 4)
	assert_eq(kept.best_island, 3)
	assert_eq(Array(kept.album_seen), ["cangrejo", "medusa", "tiburon"])
	assert_eq(kept.run_log.map(func(e: Dictionary) -> String: return e["end"]), ["tiburon", "medusa"])
	assert_eq(kept.run_log.map(func(e: Dictionary) -> int: return e["number"]), [6, 5])


func test_one_run_played_in_both_windows_counts_once() -> void:
	_start()
	var host := Perfil.load_from(_path)
	var client := Perfil.load_from(_path)
	_end_run(host, 11, 3, "medusa")
	_end_run(client, 11, 3, "tiburon")
	client.keep_ending("final")
	_check_shared()


# algo-que-querer: whose turn it is moves once for the run, so both summaries and the next run name the same thing.
func test_one_run_played_in_both_windows_moves_the_goal_once() -> void:
	_start()
	var host := Perfil.load_from(_path)
	var client := Perfil.load_from(_path)
	for perfil: Perfil in [host, client]:
		_end_run(perfil, 11, 3, "medusa")
		perfil.refresh()
		Recuerdos.turn_goal(perfil)
		assert_true(perfil.save())
	assert_ne(host.goal, "")
	assert_eq(client.goal, host.goal)
	assert_eq(Perfil.load_from(_path).goal, host.goal)
	_end_run(client, 12, 3, "medusa")
	Recuerdos.turn_goal(client)
	assert_ne(client.goal, host.goal, "and the next run moves it on")


# algo-que-querer: the run that met somebody first is a number and not an amount: two of them never add up.
func test_somebody_met_first_in_each_window_keeps_the_number_of_the_run() -> void:
	_start()
	var one := Perfil.load_from(_path)
	var two := Perfil.load_from(_path)
	var key: String = Recuerdos.MET_IN % "yusnavy"
	for perfil: Perfil in [one, two]:
		perfil.keep_run(false, 2)
		perfil.counts[key] = perfil.runs
		perfil.add_count("met_yusnavy")
		assert_true(perfil.save())
	var kept := Perfil.load_from(_path)
	assert_eq(kept.count_of(key), 5)
	assert_eq(kept.count_of("met_yusnavy"), 2)


# el-cuerpo-no-se-repite: what was read again is what was read last, whoever saves second.
func test_what_was_read_again_stays_the_last_read() -> void:
	var first := Perfil.new(_path)
	first.keep_heard(["a", "b", "c", "d"])
	first.keep_read(["x", "y", "z"])
	assert_true(first.save())
	var one := Perfil.load_from(_path)
	var two := Perfil.load_from(_path)
	one.keep_heard(["c", "e"])
	assert_true(one.save())
	two.keep_heard(["a", "f", "b"])
	two.keep_read(["x"])
	assert_true(two.save())
	var kept := Perfil.load_from(_path)
	assert_eq(Array(kept.heard_lines), ["d", "c", "e", "a", "f", "b"])
	assert_eq(Array(kept.read_lines), ["y", "z", "x"])


func test_one_run_closed_by_both_windows_at_the_same_moment_counts_once() -> void:
	_start()
	var host := Perfil.load_from(_path)
	var client := Perfil.load_from(_path)
	for perfil: Perfil in [host, client]:
		perfil.run_key = 11
		perfil.keep_line("a", "b")
	client.keep_run(false, 3)
	host.keep_run(false, 3)
	for perfil: Perfil in [host, client]:
		perfil.add_count("route_raft")
		perfil.log_run(3, 2, false, "sed")
		Puntos.earn(perfil, 3)
		perfil.keep_seen(&"medusa")
	client.keep_seen(&"tiburon")
	host.keep_ending("final")
	_check_shared()


# irse-tambien-cuenta: the host gives the run up, and the guest's window counts what it saw when the line went, or
# (se-acabo-pa-todos) what it was told.
func test_a_run_given_up_in_the_hosts_window_stays_over() -> void:
	for guest_mark: String in [Perfil.LOG_CUT, Perfil.LOG_CALLED_OFF]:
		_start()
		var host := Perfil.load_from(_path)
		var client := Perfil.load_from(_path)
		for perfil: Perfil in [host, client]:
			perfil.run_key = 11
			perfil.keep_run(false, 3, true)
			perfil.add_count("route_raft")
			Puntos.earn(perfil, 3)
			perfil.log_run(3, 2, false, "la línea" if perfil == client else "ahí", {"at": 100, guest_mark: perfil == client})
			perfil.save()
		var kept := Perfil.load_from(_path)
		assert_eq(kept.runs, 5, "one run")
		assert_eq(kept.puntos, 8)
		assert_eq(kept.counts["route_raft"], 3)
		assert_eq(kept.run_log.size(), 1)
		assert_eq(kept.run_log[0]["end"], "ahí")
		assert_false(kept.run_log[0].has(Perfil.LOG_CUT))
		assert_true(RunSave.new(_path).has_ended({"at": 90.0, "arrival": {"seed": 11}}, kept.run_log), "so the title offers it to nobody")


# Two runs may share a seed: the one that ended long ago does not hide the one that was cut now.
func test_an_old_run_of_that_seed_hides_no_new_one() -> void:
	_start()
	var before := Perfil.load_from(_path)
	_end_run(before, 11, 2, "medusa")
	var client := Perfil.load_from(_path)
	Perfil.load_from(_path).keep_seen(&"tiburon")
	client.run_key = 11
	client.keep_run(false, 3, true)
	client.log_run(3, 2, false, "la línea", {Perfil.LOG_CUT: true})
	client.save()
	assert_true(Perfil.load_from(_path).run_log.any(func(entry: Dictionary) -> bool: return entry.get(Perfil.LOG_CUT, false)))


func _check_shared() -> void:
	var kept := Perfil.load_from(_path)
	assert_eq(kept.runs, 5)
	assert_eq(kept.puntos, 8)
	assert_eq(kept.counts["route_raft"], 3)
	assert_eq(kept.experiencia_level, 3)
	assert_eq(kept.run_log.size(), 1)
	assert_eq(kept.run_log[0]["ending"], "final")
	assert_eq(Array(kept.album_seen), ["cangrejo", "medusa", "tiburon"], "what either saw")


func test_points_are_spent_once() -> void:
	_start()
	var one := Perfil.load_from(_path)
	var two := Perfil.load_from(_path)
	var boost: StringName = Puntos.tuning().boosts[0]
	one.puntos = Puntos.tuning().cost[boost]
	one.save()
	two.refresh()
	assert_true(Puntos.buy(one, boost))
	assert_false(Puntos.buy(two, boost), "the other window spent them")
	assert_eq(Perfil.load_from(_path).puntos, 0)
	assert_true(Puntos.refund(two, boost))
	assert_eq(Perfil.load_from(_path).puntos, Puntos.tuning().cost[boost])
	assert_true(Perfil.load_from(_path).boost_ranks.is_empty())


# la-misma-piedra: the order says what was read longest ago, and the other window's saves don't undo it.
func test_lines_read_again_go_to_the_end() -> void:
	var before := Perfil.new(_path)
	before.keep_read(["tip_1", "tip_2", "tip_3"])
	before.keep_heard(["a", "b", "c"])
	before.save()
	var mine := Perfil.load_from(_path)
	var other := Perfil.load_from(_path)
	other.keep_read(["tip_4"])
	other.save()
	mine.keep_read(["tip_1", "tip_5"])
	mine.keep_heard(["b"])
	mine.save()
	assert_eq(Perfil.load_from(_path).read_lines, PackedStringArray(["tip_2", "tip_3", "tip_4", "tip_1", "tip_5"]))
	assert_eq(Perfil.load_from(_path).heard_lines, PackedStringArray(["a", "c", "b"]))


func test_a_keepsake_put_back_stays_back() -> void:
	var first := Perfil.new(_path)
	first.keepsakes = ["medalla", "foto"]
	first.chosen_keepsakes = ["medalla"]
	assert_true(first.save())
	var one := Perfil.load_from(_path)
	var two := Perfil.load_from(_path)
	two.keep_seen(&"cangrejo")
	assert_false(one.toggle_chosen(&"medalla"))
	assert_true(two.toggle_chosen(&"foto"))
	assert_eq(Array(Perfil.load_from(_path).chosen_keepsakes), ["foto"])


# aunque-se-caiga: the host refuses whoever brings three.
func test_each_window_puts_one_on_and_no_more_than_two_stay() -> void:
	var start := Perfil.new(_path)
	start.keepsakes = ["casete_son", "cuchillo_abuelo", "foto_familia"]
	start.chosen_keepsakes = ["casete_son"]
	start.save()
	var one := Perfil.load_from(_path)
	var two := Perfil.load_from(_path)
	two.toggle_chosen(&"cuchillo_abuelo", Recuerdos.MAX_CHOSEN)
	one.chosen_keepsakes.append("foto_familia")
	one.save()
	assert_eq(Perfil.load_from(_path).chosen(), [&"casete_son", &"cuchillo_abuelo"] as Array[StringName], "the one there first stays")


func test_a_broken_file_never_takes_from_what_this_window_holds() -> void:
	_start()
	var perfil := Perfil.load_from(_path)
	perfil.keep_run(false, 2)
	var file := FileAccess.open(_path, FileAccess.WRITE)
	file.store_string("")
	file.close()
	perfil.keep_run(false, 2)
	assert_eq(Perfil.load_from(_path).runs, 6)


func test_settings_changed_in_each_window_both_stay() -> void:
	var first := GameSettings.load_from(_path)
	first.keys = {&"run": "k70"}
	assert_eq(first.save(), OK)
	var one := GameSettings.load_from(_path)
	var two := GameSettings.load_from(_path)
	one.volume = 3
	one.keys = {}
	assert_eq(one.save(), OK)
	two.player_name = "Yuni"
	assert_eq(two.save(), OK)
	two.fullscreen = true
	assert_eq(two.save(), OK)
	var kept := GameSettings.load_from(_path)
	assert_eq(kept.volume, 3)
	assert_eq(kept.player_name, "Yuni")
	assert_true(kept.fullscreen)
	assert_true(kept.keys.is_empty())
	assert_eq(kept.identity.id, first.identity.id)


func test_a_turn_left_by_a_dead_game_is_taken_over() -> void:
	_start()
	SafeConfig.hold(_path)
	var perfil := Perfil.load_from(_path)
	assert_eq(perfil.puntos, 5)
	assert_true(perfil.keep_seen(&"medusa"))
	assert_false(DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(_path + SafeConfig.LOCK)))


func test_every_kept_field_is_named() -> void:
	var apart: Array[String] = ["path", "unsaved", "held"]
	for property: Dictionary in Perfil.new(_path).get_property_list():
		var field: String = property["name"]
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and not field.begins_with("_") and not apart.has(field):
			assert_has(Perfil.FIELDS, StringName(field))


# que-viaje-es: two runs of one number have a name each, so the log holds both.
func test_two_runs_of_one_number_are_two_runs() -> void:
	_start()
	var one := Perfil.load_from(_path)
	var two := Perfil.load_from(_path)
	_end_run(one, RunKind.new_id(), 2, "medusa")
	_end_run(two, RunKind.new_id(), 3, "tiburon")
	var kept := Perfil.load_from(_path)
	assert_eq(kept.runs, 6)
	assert_eq(kept.run_log.size(), 2)
