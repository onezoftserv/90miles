extends GutTest
## guardado-entero and dos-ventanas, offline with exactly 1 player: what the profile keeps from one run to the next
## comes back whole, a file somebody broke gives what can still be read of it and nothing made up, and two windows
## open for the first time lose nothing of each other's.

var path: String = UserTmp.path("test_el_perfil_entero.cfg")


func before_each() -> void:
	_clean()


func after_each() -> void:
	_clean()


func _clean() -> void:
	var folder: String = path.get_base_dir()
	for file: String in DirAccess.get_files_at(folder):
		if file.begins_with(path.get_file()):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(folder.path_join(file)))


func _again() -> Perfil:
	return Perfil.load_from(path)


# A profile file with `values` ([section, key, value]) as somebody left it.
func _written(values: Array) -> Perfil:
	var config := ConfigFile.new()
	config.set_value(Perfil.META, "version", Perfil.VERSION)
	for row: Array in values:
		config.set_value(row[0], row[1], row[2])
	assert_eq(SafeConfig.save(config, path, Perfil._is_ours), OK)
	return _again()


func test_what_was_won_is_there_the_next_time() -> void:
	var mine := _again()
	assert_true(mine.keep_win())
	assert_false(mine.keep_win())
	assert_true(mine.keep_place(&"camp_ruin"), "a place told for the first time")
	assert_false(mine.keep_place(&"camp_ruin"), "and once")
	assert_true(mine.keep_seen(&"crab_red"))
	assert_true(mine.keep_noted(&"crab_red"))
	mine.looks.append("sombrero")
	mine.goal = "knot"
	mine.goal_run = 77
	assert_true(mine.save())
	var back := _again()
	assert_true(back.won)
	assert_true(back.knows_place(&"camp_ruin"))
	assert_true(back.has_seen(&"crab_red"))
	assert_true(back.has_noted(&"crab_red"))
	assert_eq(back.looks, PackedStringArray(["sombrero"]))
	assert_eq(back.goal, "knot")
	assert_eq(back.goal_run, 77, "so the end of one run moves it once")


func test_a_cross_waits_until_it_is_visited() -> void:
	var mine := _again()
	assert_false(mine.keep_cruz(&"sandbar", 0, Vector2i(3, 4), &"line"), "no island, no cross")
	assert_true(mine.keep_cruz(&"sandbar", 2, Vector2i(3, 4), &"line"))
	assert_true(_again().has_cruz())
	assert_true(mine.clear_cruz())
	assert_false(mine.has_cruz())
	assert_eq([mine.cruz_layout, mine.cruz_index, mine.cruz_cell, mine.cruz_line], [&"", 0, Perfil.NO_CELL, &""])
	assert_false(_again().has_cruz())


func test_a_cross_with_a_wrong_word_in_it_is_no_cross() -> void:
	var whole: Dictionary = {"layout": "sandbar", "index": 2, "cell": Vector2i(3, 4), "line": "line"}
	for bad: Array in [["layout", 5], ["index", "two"], ["cell", "here"], ["line", 7], ["index", 0]]:
		var values: Array = []
		for key: String in whole:
			values.append([Perfil.CRUZ_SECTION, key, bad[1] if key == bad[0] else whole[key]])
		assert_false(_written(values).has_cruz(), "%s" % [bad])


func test_a_number_that_is_a_word_is_not_a_version() -> void:
	var config := ConfigFile.new()
	config.set_value(Perfil.META, "version", "1")
	assert_false(Perfil._is_ours(config))
	config.set_value(Perfil.META, "version", 1)
	assert_true(Perfil._is_ours(config))


func test_the_log_keeps_its_last_hundred() -> void:
	var mine := _again()
	for run: int in Perfil.MAX_LOG + 3:
		mine.runs += 1
		mine.log_run(1, 1, false, "x")
	assert_eq(mine.run_log.size(), Perfil.MAX_LOG)
	assert_eq(mine.run_log[0]["number"], Perfil.MAX_LOG + 3, "the newest first")


func test_a_run_somebody_wrote_wrong_is_left_out() -> void:
	var good: Dictionary = {"number": 1, "islands": 2, "days": 3, "landed": true, "end": "", "called_off": false, "cut": true, "paid": {"xp": {}, "counts": {"route_raft": 2, "k".repeat(Perfil.MAX_COUNT_KEY + 1): 3, 9: 4, "none": 0}, "best": 5}}
	var log: Array = [good]
	for bad: Array in [["islands", -1], ["landed", "yes"], ["end", 4], ["days", "three"]]:
		var other: Dictionary = good.duplicate(true)
		other[bad[0]] = bad[1]
		log.append(other)
	var mine := _written([[Perfil.BITACORA_SECTION, "runs", log]])
	assert_eq(mine.run_log.size(), 1)
	assert_false(mine.run_log[0].has(Perfil.LOG_CALLED_OFF), "nobody called it off")
	assert_eq(mine.run_log[0][Perfil.LOG_PAID][Perfil.PAID_COUNTS], {"route_raft": 2})


func test_a_boost_with_an_endless_name_is_left_out() -> void:
	var mine := _written([[Perfil.PUNTOS_SECTION, "banked", 3], [Perfil.PUNTOS_SECTION, "legs", 2], [Perfil.PUNTOS_SECTION, "b".repeat(Perfil.MAX_COUNT_KEY + 1), 2]])
	assert_eq(mine.puntos, 3)
	assert_eq(mine.boost_ranks, {"legs": 2} as Dictionary[String, int])


func test_what_has_no_name_is_not_kept() -> void:
	var mine := _again()
	assert_false(mine.keep_seen(&""))
	assert_eq(mine.keep_killed([&"", &"crab_red"] as Array[StringName]), 1)
	assert_eq(mine.keep_plants(PackedStringArray(["", "noni"])), 1)
	mine.add_count("")
	mine.add_count("c".repeat(Perfil.MAX_COUNT_KEY + 1))
	assert_true(mine.counts.is_empty())
	mine.mark_unseen("knot")
	mine.mark_unseen("knot")
	assert_eq(mine.unseen, PackedStringArray(["knot"]))
	for i: int in Perfil.MAX_UNSEEN + 5:
		mine.mark_unseen("k%d" % i)
	assert_eq(mine.unseen.size(), Perfil.MAX_UNSEEN)
	mine.carried_xp = {0: 5, Practica.SKILL_COUNT + 2: 9, -1: 4}
	assert_eq(mine.carried_row()[0], 5)
	assert_eq(mine.carried_row().size(), Practica.SKILL_COUNT, "a skill nobody has carries nothing")


func test_a_keepsake_chosen_is_one_that_was_opened() -> void:
	var mine := _again()
	mine.keepsakes = PackedStringArray(["knot"])
	mine.chosen_keepsakes = PackedStringArray(["knot", "medal", "knot"])
	assert_eq(mine.chosen(), [&"knot"] as Array[StringName])


func test_only_a_trip_that_landed_is_the_shortest() -> void:
	var mine := _again()
	mine.runs = 1
	mine.log_run(6, 5, true, "", {"seconds": 900})
	mine.runs = 2
	mine.log_run(2, 1, false, "", {"seconds": 100})
	assert_eq(mine.best_trip_s(), 900, "a run given up is no trip")


func test_what_a_run_paid_is_asked_by_its_own_seed() -> void:
	var mine := _again()
	mine.runs = 1
	mine.run_key = 11
	mine.log_run(1, 1, false, "", {"cut": true, "paid": {"xp": {}, "counts": {"stood_up": 2}, "best": 0}})
	assert_eq(mine.counts_paid(11), {"stood_up": 2})
	assert_eq(mine.counts_paid(12), {})
	assert_eq(mine.counts_paid(0), {})
	mine.run_log[0].erase(Perfil.LOG_CUT)
	assert_eq(mine.counts_paid(11), {}, "a run that is closed has nothing left to settle")
	mine.run_log[0].erase("run")
	mine.run_log[0][Perfil.LOG_CUT] = true
	assert_eq(mine.counts_paid(0), {}, "nor has a run with no seed")
	mine.run_key = 0
	assert_true(mine.recount_cut_run().is_empty())
	assert_eq(mine.runs, 1)


func test_two_windows_open_for_the_first_time_lose_nothing() -> void:
	var one := _again()
	var other := _again()
	assert_true(one.keep_seen(&"crab_red"))
	assert_true(other.keep_seen(&"pelican"))
	var back := _again()
	assert_true(back.has_seen(&"crab_red"), "there was no file yet, and still")
	assert_true(back.has_seen(&"pelican"))


func test_a_window_sees_what_the_other_won_before_choosing() -> void:
	var one := _again()
	one.save()
	one = _again()
	var other := _again()
	other.keepsakes.append("knot")
	other.save()
	assert_true(one.toggle_chosen(&"knot"), "opened in the other window, chosen in this one")


func test_what_is_not_saved_yet_is_not_taken_back() -> void:
	var one := _again()
	one.runs = 1
	one.log_run(1, 1, false, "x")
	one.add_count("stood_up")
	one.save()
	for changed: String in ["log", "count"]:
		one = _again()
		var other := _again()
		other.keep_seen(StringName("seen_%s" % changed))
		if changed == "log":
			one.run_log[0]["ending"] = "beat"
		else:
			one.counts["stood_up"] = 9
		one.refresh()
		if changed == "log":
			assert_eq(one.run_log[0].get("ending", ""), "beat")
		else:
			assert_eq(one.count_of("stood_up"), 9)
