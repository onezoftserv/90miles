extends GutTest
## ese-ya-me-lo-se with real shells over ENet (ShellHarness): an evening of runs with the same friends says no joke
## twice, on every screen the same, and who died before the others landed has not landed. The 1-player cases are in
## test_ese_ya_me_lo_se.gd.

const RUNS: int = 4
## Two players who do nothing much go through the six nicknames for that in three runs.
const NEW_NICKNAMES_RUNS: int = 3
const SYNC_S: float = 10.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _summary_of(shell: GameShell) -> RunSummary:
	return (shell.screen as SummaryScreen).summary


func _press(shell: GameShell) -> void:
	var screen := shell.screen as SummaryScreen
	screen.shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
	screen.restart_button.pressed.emit()


# Every one-liner of `made`, in the order shown.
func _jokes(made: RunSummary) -> PackedStringArray:
	var ids := PackedStringArray()
	for entry: Dictionary in made.entries:
		ids.append(String(entry["line_id"]))
	return ids


# otro-nombrete: every nickname of `made`, in the order shown.
func _nicknames(made: RunSummary) -> PackedStringArray:
	var ids := PackedStringArray()
	for entry: Dictionary in made.entries:
		ids.append(String(entry["nickname_id"]))
	return ids


func _perfil(shell: GameShell) -> Perfil:
	return Perfil.load_from(Perfil.path_beside(shell.settings_path))


func test_an_evening_says_no_joke_twice() -> void:
	# The same seed every run: by the seed alone each would say what the one before did.
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	var said := PackedStringArray()
	for run: int in RUNS:
		# The shells share one sky (ShellHarness): the client's would answer the host's for ever.
		papo.session.sky = null
		assert_true(await shells.begin_run(), "run %d" % (run + 1))
		host.island.with_creatures = false
		for id: int in host.session.peer_ids():
			host.session.body(id).meters.death_cause = DeathCause.DROWNING
		assert_true(await shells.end_run(), "and its end")
		var jokes: PackedStringArray = _jokes(_summary_of(host))
		assert_eq(jokes.size(), 2, "a row each")
		assert_eq(_jokes(_summary_of(papo)), jokes, "the same on Papo's screen")
		for id: String in jokes:
			assert_false(said.has(id), "run %d says %s again" % [run + 1, id])
		said.append_array(jokes)
		var names: PackedStringArray = _nicknames(_summary_of(host))
		assert_eq(_nicknames(_summary_of(papo)), names, "and the same nicknames")
		for id: String in names:
			assert_false(run < NEW_NICKNAMES_RUNS and said.has(id), "run %d calls somebody %s again" % [run + 1, id])
		said.append_array(names)
		if run == RUNS - 1:
			break
		_press(host)
		assert_true(await shells.wait(func() -> bool: return papo.screen is SummaryScreen and (papo.screen as SummaryScreen).restart_button.visible), "Papo can go to the boat")
		_press(papo)
		assert_true(await shells.wait(func() -> bool: return papo.screen is LobbyScreen and host.session.roster.size() == 2 and papo.session != null and papo.session.roster.size() == 2, SYNC_S), "both in the lobby")
	# What he read with friends he does not read alone, or as a host.
	for id: String in said:
		assert_true(_perfil(papo).read_lines.has(id), "Papo's profile has %s" % id)


func test_who_comes_late_reads_the_same() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 0)
	var perfil := _perfil(host)
	perfil.keep_read(["death_drowning_1"])
	perfil.save()
	host.back_to_title()
	host._on_hosting()
	assert_true(host.session.begin_run())
	host.island.with_creatures = false
	var papo := shells.add_client("Papo")
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.RUN and papo.session.peer_ids().size() == 2, SYNC_S), "Papo is in")
	papo.session.sky = null
	shells.silence_input()
	for id: int in host.session.peer_ids():
		host.session.body(id).meters.death_cause = DeathCause.DROWNING
	assert_true(await shells.end_run())
	assert_eq(_jokes(_summary_of(host)), PackedStringArray(["death_drowning_2", "death_drowning_3"]), "past the one Yuni had read")
	assert_eq(_jokes(_summary_of(papo)), _jokes(_summary_of(host)))


## Papo drowns on the way and Yuni lands: it counts for him too, and nothing tells him he made it.
func test_who_died_on_the_way_reads_that_their_people_landed() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	papo.session.sky = null
	assert_true(await shells.begin_run())
	host.island.with_creatures = false
	var his: PlayerBody = host.session.body(shells.peer_id(papo))
	assert_true(await shells.wait(func() -> bool: return not his.background_id.is_empty() and not papo.session.body(shells.peer_id(papo)).background_id.is_empty()), "with an oficio")
	var oficio: StringName = his.background_id
	his.meters.death_cause = DeathCause.DROWNING
	his.meters.dead = true
	assert_true(await shells.wait(func() -> bool: return papo.session.body(shells.peer_id(papo)).meters.dead))
	assert_true(await shells.land_run())
	assert_string_starts_with(_landed_as(host), "Primera llegada de ")
	assert_string_starts_with(_landed_as(papo), "Tu gente llegó, y te vale de ")
	for shell: GameShell in [host, papo] as Array[GameShell]:
		assert_eq(_perfil(shell).count_of(Perfil.LANDED_AS_COUNT % String(oficio)), 1)
		assert_eq(_perfil(shell).landings, 1)


func _landed_as(shell: GameShell) -> String:
	for prize: RunPrize in _summary_of(shell).prizes:
		if prize.kind == RunPrize.Kind.LANDED_AS:
			return prize.title()
	return ""
