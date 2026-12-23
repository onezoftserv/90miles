extends GutTest
## aunque-se-caiga, the 1-player cases: the count of a run that goes on without its player, in the profile and
## on the summary, and a lone player's own run, which it never touches. Two shells are in
## test_aunque_se_caiga_net.gd.

const RUN: int = 77

var _path: String


func before_each() -> void:
	_path = UserTmp.path("test_aunque_se_caiga.cfg")


func after_each() -> void:
	for file: String in [_path, Perfil.path_beside(_path)]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	get_tree().paused = false
	NetManager.leave()


func _profile() -> Perfil:
	var perfil := Perfil.load_from(_path)
	perfil.run_key = RUN
	return perfil


func _cut_run(dead: bool) -> RunSummary:
	var made := RunSummary.new()
	made.islands_reached = 3
	made.entries = [{"peer": 5, "name": "Papo", "dead": dead, "cause_label": "sed"}]
	made.cut_short()
	return made


func test_a_run_counted_as_it_stood_is_counted_once() -> void:
	var perfil := _profile()
	perfil.keep_run(false, 3, true)
	var paying: Dictionary = {Perfil.PAID_XP: {2: 20}, Perfil.PAID_COUNTS: {"route_raft": 2}, Perfil.PAID_BEST: 12}
	perfil.log_run(3, 2, false, "sed", {Perfil.LOG_CUT: true, Perfil.LOG_PAID: paying})
	perfil.save()
	var back := _profile()
	assert_eq(back.runs, 1)
	assert_true(back.run_log[0].get(Perfil.LOG_CUT, false), "the log knows it was cut")
	var paid: Dictionary = back.recount_cut_run()
	assert_eq(paid["islands"], 3, "three islands are paid")
	assert_eq(paid[Perfil.LOG_PAID], paying, "and the rest")
	assert_eq(back.runs, 0)
	assert_true(back.run_log.is_empty())
	assert_eq(back.recount_cut_run(), {}, "once")


func test_what_a_broken_entry_says_it_paid_is_dropped() -> void:
	var perfil := _profile()
	perfil.keep_run(false, 3, true)
	perfil.log_run(3, 2, false, "sed", {Perfil.LOG_CUT: true, Perfil.LOG_PAID: {Perfil.PAID_XP: {2: "x", 99: 5}, Perfil.PAID_COUNTS: ["a"], Perfil.PAID_BEST: -4}})
	assert_eq(perfil.run_log[0][Perfil.LOG_PAID], {Perfil.PAID_XP: {}, Perfil.PAID_COUNTS: {}, Perfil.PAID_BEST: 0})


# irse-tambien-cuenta: with a full bank the points paid are fewer than the islands.
func test_the_points_a_count_paid_are_kept_with_it() -> void:
	var perfil := _profile()
	perfil.log_run(3, 2, false, "sed", {Perfil.LOG_CUT: true, Perfil.LOG_PAID: {Perfil.PAID_POINTS: 1}})
	perfil.save()
	assert_eq(Perfil.load_from(_path).run_log[0][Perfil.LOG_PAID][Perfil.PAID_POINTS], 1)
	assert_eq(Puntos.earn(perfil, 4, 1), 4 * Puntos.tuning().points_per_island - 1)
	assert_eq(Puntos.earn(perfil, 1, 99), 0, "nothing is taken back")


# Another body in the same run set out with what the first one learned: that is carried XP now.
func test_what_the_first_body_learned_stays_when_there_is_a_new_one() -> void:
	var perfil := _profile()
	perfil.keep_run(false, 3, true)
	perfil.log_run(3, 2, false, "sed", {Perfil.LOG_CUT: true, Perfil.LOG_PAID: {Perfil.PAID_XP: {2: 20}, Perfil.PAID_COUNTS: {"route_raft": 2}}})
	perfil.save()
	perfil.forget_counted_body(RUN + 1)
	assert_eq(Perfil.load_from(_path).run_log[0][Perfil.LOG_PAID][Perfil.PAID_XP], {2: 20}, "another run's stays")
	perfil.forget_counted_body(RUN)
	var kept: Dictionary = Perfil.load_from(_path).run_log[0][Perfil.LOG_PAID]
	assert_eq(kept[Perfil.PAID_XP], {})
	assert_eq(kept[Perfil.PAID_COUNTS], {"route_raft": 2}, "what was counted is still paid")


# A run of their own in between: no two runs in the log carry one number.
func test_the_runs_after_it_move_up_one() -> void:
	var perfil := _profile()
	perfil.run_key = 1
	perfil.keep_run(false, 2)
	perfil.log_run(2, 1, false, "sed")
	perfil.run_key = RUN
	perfil.keep_run(false, 3, true)
	perfil.log_run(3, 2, false, "sed", {Perfil.LOG_CUT: true})
	perfil.run_key = 2
	perfil.keep_run(false, 4)
	perfil.log_run(4, 3, false, "hambre")
	perfil.run_key = RUN
	perfil.recount_cut_run()
	perfil.keep_run(false, 5)
	perfil.log_run(5, 4, false, "frío")
	assert_eq(perfil.run_log.map(func(entry: Dictionary) -> int: return entry["number"]), [3, 2, 1])
	assert_eq(perfil.runs, 3)


# dos-ventanas: the guest's window left dead and counted it, the host's saved something of its own, and then ends.
func test_the_two_windows_of_one_computer_count_it_once() -> void:
	_profile().save()
	var guest := _profile()
	var host := Perfil.load_from(_path)
	guest.keep_run(false, 2, true)
	guest.add_count("route_raft")
	Puntos.earn(guest, 2)
	guest.log_run(2, 1, false, "sed", {Perfil.LOG_CUT: true})
	guest.save()
	host.keep_seen(&"medusa")
	host.run_key = RUN
	host.recount_cut_run()
	host.keep_line("se acabó", "it is over")
	host.keep_run(false, 3)
	host.add_count("route_raft")
	Puntos.earn(host, 3)
	host.log_run(3, 2, false, "sed")
	host.save()
	host.keep_seen(&"tiburon")
	var kept := Perfil.load_from(_path)
	assert_eq(kept.runs, 1)
	assert_eq(kept.count_of("route_raft"), 1)
	assert_eq(kept.puntos, mini(3 * Puntos.tuning().points_per_island, Puntos.tuning().max_banked))
	assert_eq(kept.run_log.size(), 1)
	assert_false(kept.run_log[0].has(Perfil.LOG_CUT), "the end takes its place")
	assert_eq(kept.album_seen, PackedStringArray(["medusa", "tiburon"]))


func test_no_other_run_gives_its_place() -> void:
	var perfil := _profile()
	perfil.keep_run(false, 3)
	perfil.log_run(3, 2, false, "sed")
	assert_eq(perfil.recount_cut_run(), {}, "a run that ended stays")
	perfil.run_key = RUN + 1
	perfil.keep_run(false, 2, true)
	perfil.log_run(2, 1, false, "", {Perfil.LOG_CUT: true})
	perfil.run_key = RUN
	assert_eq(perfil.recount_cut_run(), {}, "and so does another run cut short")
	assert_eq(perfil.runs, 2)


func test_whoever_is_alive_is_still_on_the_way() -> void:
	var made := _cut_run(false)
	assert_eq(SummaryScreen.heading_for(made, 5), SummaryScreen.CUT_HEADING)
	assert_true(made.entries[0]["cut"])
	var dead := _cut_run(true)
	assert_eq(SummaryScreen.heading_for(dead, 5), SummaryScreen.CUT_HEADING, "the dead may go in again too")
	dead.cut_by = RunSummary.CutBy.CALLED_OFF
	assert_eq(SummaryScreen.heading_for(dead, 5), SummaryScreen.ENDED_HEADING, "but not into a run that is over")
	assert_false(dead.entries[0].has("cut"))


# The host was lost in the middle of a crossing.
func test_whoever_is_at_sea_has_not_arrived() -> void:
	var made := RunSummary.new()
	made.add_survivor("Papo", 5, &"raft", 0, DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID), GameState.content)
	assert_ne(made.entries[0]["line"], "")
	made.cut_short()
	assert_eq(made.entries[0]["line"], "", "nothing about dry land")


# A run that went on after it was counted: its end tells what nobody has read.
func test_the_end_tells_what_nobody_has_read() -> void:
	var unread := _cut_run(false)
	unread.prizes = [RunPrize.recipes(PackedStringArray(["pescado_salado"]))]
	unread.points_earned = 2
	unread.carried = "Pesca 1"
	var ended := RunSummary.new()
	ended.points_earned = 1
	ended.take_in(unread)
	assert_eq(ended.points_earned, 3)
	assert_eq(ended.prizes.size(), 1)
	assert_eq(ended.carried, "Pesca 1")
	ended.carried = "Pesca 2"
	ended.take_in(unread)
	assert_eq(ended.carried, "Pesca 2", "the end's own word on it is the newer one")


func test_a_lone_player_who_abandons_goes_to_the_title_as_ever() -> void:
	var shell := (load("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = _path
	shell.seed_source = func() -> int: return RUN
	add_child_autofree(shell)
	NetManager.start_solo()
	shell.start_solo()
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.RUN and shell.session != null, 5.0)
	shell._abandon()
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).runs, 0)
	shell._end_run()
