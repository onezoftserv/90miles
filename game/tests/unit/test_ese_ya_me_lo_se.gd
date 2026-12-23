extends GutTest
## ese-ya-me-lo-se (endings-progression "One-liner picked by the run seed", "What to do next time"): no summary says
## a joke its host has read while there is one they have not, and a friend's row does not speak as if it had
## happened to the reader. The cases with real friends are in test_ese_ya_me_lo_se_net.gd.

const ROUTE: StringName = &"raft"
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")

var _deaths: DeathLines
var _arrivals: DeathLines
var _path: String = UserTmp.path("test_ese_ya_me_lo_se.cfg")


func before_each() -> void:
	_deaths = DeathLines.from_catalog(GameState.content)
	_arrivals = DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID)
	_forget()


func after_each() -> void:
	_forget()


func _forget() -> void:
	for path: String in [_path, Perfil.path_beside(_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A summary of `dead` players gone by thirst and `alive` in by raft, whose host had read `told`.
func _ended(dead: int, alive: int, told: PackedStringArray = [], run_seed: int = 0) -> RunSummary:
	var made := RunSummary.new()
	made._told = told.duplicate()
	for i: int in dead:
		made._add_dead("Balsero %d" % i, i + 1, DeathCause.THIRST, run_seed, _deaths, GameState.content, "es")
	for i: int in alive:
		made.add_survivor("Balsero %d" % (dead + i), dead + i + 1, ROUTE, run_seed, _arrivals, GameState.content, "es")
	return made


func _ids(made: RunSummary) -> PackedStringArray:
	var ids := PackedStringArray()
	for entry: Dictionary in made.entries:
		ids.append(String(entry["line_id"]))
	return ids


func test_with_nothing_read_the_seed_chooses() -> void:
	for run_seed: int in [0, 3, 9, 23, -4]:
		var ids: PackedStringArray = _ids(_ended(4, 0, [], run_seed))
		for nth: int in 4:
			assert_eq(StringName(ids[nth]), _deaths.line_for(DeathCause.THIRST, run_seed, nth).id, "seed %d, player %d" % [run_seed, nth])


func test_four_friends_hear_every_joke_before_one_comes_back() -> void:
	var told := PackedStringArray()
	var runs: int = _deaths.count(DeathCause.THIRST) / 2
	for run: int in runs:
		var ids: PackedStringArray = _ids(_ended(2, 0, told, 5))
		for id: String in ids:
			assert_false(told.has(id), "run %d says %s again" % [run + 1, id])
			told.append(id)
	assert_eq(_ids(_ended(2, 0, told, 5)), told.slice(0, 2), "then the ones read longest ago")


func test_more_players_than_jokes_still_all_get_one() -> void:
	var made := _ended(_deaths.count(DeathCause.THIRST) + 1, 0)
	assert_eq(made.entries[-1]["line_id"], made.entries[0]["line_id"])


func test_the_way_in_takes_turns_too() -> void:
	var first: PackedStringArray = _ids(_ended(0, 2))
	var second: PackedStringArray = _ids(_ended(0, 2, first))
	for id: String in second:
		assert_false(first.has(id), id)


## Everything the summary says is remembered, so a joke heard with friends is not the next one alone.
func test_a_summary_remembers_all_it_said() -> void:
	var made := _ended(1, 1)
	var said: PackedStringArray = made.speak_anew(2, [], "", GameState.content, "es")
	assert_eq(said, PackedStringArray(["death_thirst_1", "tip_thirst_1", "arrival_raft_1"]))
	assert_eq(made.speak_anew(2, [], "", GameState.content, "es", true), PackedStringArray(["death_thirst_1", "tip_thirst_1", "tip_devuelto_1"]), "sent back: nobody arrived")
	made.cut_short()
	assert_eq(made.speak_anew(1, [], "", GameState.content, "es"), PackedStringArray(["death_thirst_1", "tip_thirst_1"]), "cut short: only the dead have a line")


func test_only_the_summarys_jokes_travel() -> void:
	var read: PackedStringArray = ["promise_2", "death_boa_1", "tip_thirst_1", "arrival_raft_3", "isle_faro_1"]
	assert_eq(RunSummary.jokes_in(read, GameState.content), PackedStringArray(["death_boa_1", "arrival_raft_3"]))


func test_the_world_state_takes_a_list_of_a_profiles_size_and_no_more() -> void:
	var told := PackedStringArray()
	for i: int in Perfil.MAX_READ:
		told.append("death_thirst_%d" % i)
	assert_eq(CoopSession.checked_world_state({CoopSession.TOLD_KEY: told})[CoopSession.TOLD_KEY], told)
	told.append("one_more")
	assert_false(CoopSession.checked_world_state({CoopSession.TOLD_KEY: told}).has(CoopSession.TOLD_KEY))
	assert_false(CoopSession.checked_world_state({CoopSession.TOLD_KEY: "death_thirst_1"}).has(CoopSession.TOLD_KEY))


## With exactly one player, offline, through the whole shell: what the profile has read is what the run leaves out.
func test_solo_the_run_starts_knowing_what_was_read() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var perfil := Perfil.load_from(Perfil.path_beside(_path))
	perfil.keep_read(["tip_thirst_1", "death_thirst_4"])
	perfil.save()
	var shell := (load("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = _path
	# The seed picks the fourth line.
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.session.world_state[CoopSession.TOLD_KEY], PackedStringArray(["death_thirst_4"]))
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.meters.death_cause = DeathCause.THIRST
	body.meters.dead = true
	await wait_process_frames(2)
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	assert_eq((shell.screen as SummaryScreen).summary.entries[0]["line_id"], &"death_thirst_5")
	assert_true(Perfil.load_from(Perfil.path_beside(_path)).read_lines.has("death_thirst_5"), "and it is read now")
	shell.back_to_title()
	WeatherManager.stop()
	NetManager.leave()


## Yuni (1) died of thirst and Papo (7) drowned: each reads their own row first, and the other's as something
## that has not happened to them, with a tip they have not read.
func test_a_friends_tip_is_for_the_reader_too() -> void:
	for me: int in [1, 7]:
		var made := RunSummary.new()
		made._add_dead("Yuni", 1, DeathCause.THIRST, 0, _deaths, GameState.content, "es")
		made._add_dead("Papo", 7, DeathCause.DROWNING, 0, _deaths, GameState.content, "es")
		var mine: StringName = DeathCause.THIRST if me == 1 else DeathCause.DROWNING
		var theirs: StringName = DeathCause.DROWNING if me == 1 else DeathCause.THIRST
		var said: PackedStringArray = made.speak_anew(me, ["tip_%s_1" % theirs], made.entries[1 if me == 1 else 0]["cause_label"], GameState.content, "es")
		assert_true(said.has("tip_%s_1" % mine) and said.has("tip_%s_2" % theirs), "%d reads %s" % [me, said])
		var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
		add_child_autofree(screen)
		screen.show_summary(made, "", me)
		assert_eq(screen.tips(), ["Pa' que no te pase otra vez: " + _tip(mine, 0), "Pa' que no te pase a ti: " + _tip(theirs, 1)] as Array[String])


func _tip(cause: StringName, index: int) -> String:
	return DeathLines.tips_of(cause, GameState.content)[index].text_es


## The party's landing counts for whoever died on the way, and their prize does not say they made it.
func test_the_prize_for_a_landing_says_who_landed() -> void:
	var pescador := GameState.content.get_entry(&"backgrounds", &"pescador") as BackgroundData
	assert_eq(RunPrize.landed_as(pescador, 6).title(), "Primera llegada de Pescador.")
	assert_eq(RunPrize.landed_as(pescador, 6, true).title(), "Primer viaje de Pescador que llega.")
	assert_eq(RunPrize.landed_as(pescador, 6, true).use, RunPrize.landed_as(pescador, 6).use)


func test_the_jokes_said_most_have_room_for_an_evening() -> void:
	for cause: StringName in [DeathCause.THIRST, DeathCause.DROWNING]:
		assert_gte(_deaths.count(cause), 10, cause)
	assert_gte(_arrivals.count(ROUTE), 8)
