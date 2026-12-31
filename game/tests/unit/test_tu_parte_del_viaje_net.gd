extends GutTest
## tu-parte-del-viaje with real shells over ENet (ShellHarness): a guest whose connection drops, or whose host
## leaves the run for another day, comes back to what they had counted, learned and written in it, beside a
## friend who never left. The 1-player cases are in test_tu_parte_del_viaje.gd.

const SYNC_S: float = 10.0
const BUILDING: DataEnums.Skill = DataEnums.Skill.BUILDING
const RAFT: String = "route_raft"
const RECIPE: StringName = &"raft_amarre"

var shells: ShellHarness
var host: GameShell


func before_each() -> void:
	RunSave.enabled = true
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Yuni", func() -> int: return 7)
	host.group_save().forget()


func after_each() -> void:
	get_tree().multiplayer_poll = true
	var save := host.group_save()
	shells.teardown()
	save.forget()
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _perfil(shell: GameShell) -> Perfil:
	return Perfil.load_from(Perfil.path_beside(shell.settings_path))


func _own(shell: GameShell) -> PlayerBody:
	return shell.session.body(shells.peer_id(shell))


# What happened to `shell`'s player so far: two rafts crossed, Ramón met, a page written and work learned.
func _live(shell: GameShell) -> void:
	var keeper := RecuerdosKeeper.of(shell.session)
	keeper.count(RAFT, 2)
	keeper.met(&"ramon")
	LibretaKeeper.of(shell.session).book().write_note(&"prueba", 1, 1, GameState.content.get_entry(&"dialogue", Libreta.CONTENT_ID).states[0].lines[0])
	var practica := Practica.of(host.session.body(shells.peer_id(shell)))
	while practica.xp(BUILDING) < 40:
		var before: int = practica.xp(BUILDING)
		practica.teach(BUILDING, 1)
		if practica.xp(BUILDING) == before:
			break
	assert_true(await shells.wait(func() -> bool: return Practica.of(_own(shell)).xp(BUILDING) == practica.xp(BUILDING)), "they know what they learned")


func _back_in_the_run(shell: GameShell) -> bool:
	return await shells.wait(func() -> bool: return shell.flow == GameShell.Flow.RUN and _own(shell) != null, SYNC_S)


func _notes(shell: GameShell) -> int:
	return LibretaKeeper.of(shell.session).book().entries.filter(func(entry: Dictionary) -> bool: return entry.get("note", &"") == &"prueba").size()


func test_a_drop_costs_the_guest_nothing_of_theirs() -> void:
	var papo := await shells.join_lobby("Papo")
	var yeny := await shells.join_lobby("Yeny")
	assert_true(await shells.begin_run(), "in the run")
	await _live(papo)
	await _live(yeny)
	var old_peer: int = shells.peer_id(papo)
	shells.go_home(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_peer), SYNC_S), "Papo drops")
	assert_eq(_perfil(papo).guest_run.get("run"), RunKind.run_id(host.session), "his part waits in his own profile")
	shells.rejoin(papo)
	assert_true(await _back_in_the_run(papo), "and he is back")
	shells.silence_input()
	assert_eq(_notes(papo), 1, "his libreta has its page")
	var seen: Dictionary[String, int] = RecuerdosKeeper.of(papo.session).run_counts
	assert_eq(seen.get(RAFT, 0), 2)
	assert_eq(seen.get(Perfil.FAMILY_COUNT % DataEnums.ChainFamily.SANDBAR, 0), 1, "the same island is one visit")
	assert_true(await shells.end_run(), "the run ends")
	var his := _perfil(papo)
	var hers := _perfil(yeny)
	assert_gt(int(hers.carried_xp.get(int(BUILDING), 0)), 0, "she learned something")
	assert_eq(his.carried_xp, hers.carried_xp, "he learned as much as she did")
	assert_eq(his.counts, hers.counts, "and has as much counted")
	assert_eq(his.count_of(RAFT), 2)
	assert_eq(his.runs, 1)
	assert_true(his.guest_run.is_empty(), "nothing waits for a run that is over")

# What a guest is shown and keeps when a run lands, whoever they are: the names of its prizes.
func _shown(shell: GameShell) -> Array[String]:
	var said: Array[String] = []
	for prize: RunPrize in (shell.screen as SummaryScreen).summary.prizes:
		said.append("%s: %s" % [RunPrize.Kind.keys()[prize.kind], prize.title()])
	return said


## The plain way it happens: the line goes, the game says so, and the friend comes back without ever closing
## it. Papo lives his part before the drop and Yeny, who never leaves, lives the same; then the party lands.
func test_a_line_that_drops_and_comes_back_costs_nothing_at_the_landing() -> void:
	var papo := await shells.join_lobby("Papo")
	var yeny := await shells.join_lobby("Yeny")
	assert_true(await shells.begin_run(), "in the run")
	for shell: GameShell in [papo, yeny] as Array[GameShell]:
		await _live(shell)
		RecuerdosKeeper.of(shell.session).note_said([&"una_linea", &"otra_linea"])
		assert_true(Oficio.of(host.session.body(shells.peer_id(shell))).learn(RECIPE), "somebody teaches them")
		assert_true(await shells.wait(func() -> bool: return Oficio.of(_own(shell)).has_learned(RECIPE)))
	var old_peer: int = shells.peer_id(papo)
	# The host goes silent for too long, and his game hangs up (suelta-al-caer).
	get_tree().multiplayer_poll = false
	_own(papo).net.silent_s = CoopSession.HOST_GIVEN_UP_S
	await wait_physics_frames(3)
	get_tree().multiplayer_poll = true
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S), "his game says the line is gone")
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_peer) and papo.session == null, SYNC_S))
	# As the lost-connection screen's way back does (GameShell._return_to_run), on this harness's own peer.
	papo.host_lost_screen.queue_free()
	papo.host_lost_screen = null
	shells.rejoin(papo)
	assert_true(await _back_in_the_run(papo), "and he is back")
	shells.silence_input()
	# Six seconds were seen on a machine with too much to do.
	assert_true(await shells.wait(func() -> bool: return Oficio.of(_own(papo)).has_learned(RECIPE), SYNC_S * 3.0), "knowing the recipe")
	assert_eq(_own(papo).background_id, _own(yeny).background_id, "with the oficio he set out with")
	assert_true(await shells.land_run(), "the run ends")
	var his := _perfil(papo)
	var hers := _perfil(yeny)
	assert_eq(_shown(papo), _shown(yeny), "the summary shows him what it shows her")
	assert_eq((papo.screen as SummaryScreen).summary.carried, (yeny.screen as SummaryScreen).summary.carried)
	for kind: String in ["LANDED_AS", "PEOPLE", "RECIPE"]:
		assert_true(_shown(papo).any(func(line: String) -> bool: return line.begins_with(kind)), "%s in %s" % [kind, _shown(papo)])
	assert_gt(int(his.carried_xp.get(int(BUILDING), 0)), 0, "he learned something")
	assert_eq(his.carried_xp, hers.carried_xp, "as much as she did")
	assert_eq(his.counts, hers.counts, "people, crossings and the landing with the oficio")
	assert_eq(his.count_of(Perfil.LANDED_AS_COUNT % String(_own(papo).background_id)), 1)
	assert_eq(his.taught_recipes, PackedStringArray([String(RECIPE)]))
	assert_true(his.heard_lines.has("una_linea") and his.heard_lines.has("otra_linea"), "nobody tells him the same again")
	assert_eq([his.runs, his.landings, his.best_mile], [hers.runs, hers.landings, hers.best_mile])
	assert_eq([his.runs, his.landings], [1, 1])


func test_a_run_for_another_day_waits_with_the_guests_part() -> void:
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	await _live(papo)
	host.travel.travel(host.travel.next_id())
	assert_true(await shells.wait(func() -> bool: return papo.travel.history.current_index() == 2, SYNC_S), "on the next island")
	await wait_seconds(0.5)
	var seen: Dictionary[String, int] = RecuerdosKeeper.of(papo.session).run_counts.duplicate()
	var keeper := RunSaveKeeper.of(host.session) as PartySaveKeeper
	assert_true(keeper.leave())
	assert_true(await shells.wait(func() -> bool: return not host.session.waits_to_be_heard(), SYNC_S), "everybody has heard")
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S))
	papo._leave_host_lost()
	shells.go_home(papo)
	shells.go_on_group()
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S), "in the lobby")
	assert_eq(_perfil(papo).guest_run.get("run"), RunKind.run_id(host.session), "a lobby changes nothing")
	assert_true(await shells.begin_run(), "in the run again")
	assert_true(await shells.wait(func() -> bool: return papo.travel.history.current_index() == 2, SYNC_S))
	await wait_seconds(0.5)
	assert_eq(RecuerdosKeeper.of(papo.session).run_counts, seen, "as he left it")
	assert_eq(_notes(papo), 1)


func test_another_run_does_not_take_it() -> void:
	var papo := await shells.join_lobby("Papo")
	var perfil := _perfil(papo)
	perfil.guest_run = {"run": 8, "island": 3, "Recuerdos": {&"run_counts": {RAFT: 5}, &"_people": {}}}
	perfil.save()
	LibretaKeeper.of(papo.session).perfil.refresh()
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(0.3)
	assert_eq(RecuerdosKeeper.of(papo.session).run_counts.get(RAFT, 0), 0, "another run's part stays out of this one")
	# From here on this is the run whose part waits.
	host.travel.travel(host.travel.next_id())
	assert_true(await shells.wait(func() -> bool: return _perfil(papo).guest_run.get("run") == RunKind.run_id(host.session), SYNC_S))
