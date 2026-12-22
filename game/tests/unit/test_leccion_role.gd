extends GutTest
## LeccionRole (npcs-dialogue "Three finds of Polaris", "Caridad's charts", "The lesson is the
## host's"), with exactly 1 player, offline, past what the la_leccion tests play: the wait's edge, a
## wrong pick with her charts and the hour it holds, a downed player, a pick from her charts far from
## her, and the messages a peer does not take.

const CHAIN: StringName = &"lighthouse_caridad"
const CARIDAD: StringName = &"caridad"
const RUN_SEED: int = 7
const LAND_S: float = 30.0
## Seconds since dawn: 22:00.
const NIGHT_10PM: float = 480.0

var rig: PeopleRig = PeopleRig.new(self, "test_leccion_role")
var tuning: LeccionTuning = LeccionTuning.standard()


# The lighthouse is pinned to its standard variant: the dark one has no Caridad (test_la_leccion.gd).
func before_all() -> void:
	ChainVariants.pin(&"lighthouse_caridad", &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	rig.before()
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)


func after_each() -> void:
	# As in test_la_leccion.gd: the next island's thread reads the journey, so it ends first.
	IslandSource.settle()
	Journey.use(null)
	rig.after()


# A solo shell on the lighthouse key at night, Caridad standing. Null when it did not land.
func _on_the_lighthouse() -> GameShell:
	var shell := rig.shell(RUN_SEED)
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		fail_test("did not land on the lighthouse key")
		return null
	await wait_process_frames(2)
	shell.session.body(1).player_input.enabled = false
	LibretaKeeper.of(shell.session).card.clear()
	if NpcKeeper.of(shell.session).body_of(CARIDAD) == null:
		fail_test("Caridad stands at her house")
		return null
	_at(NIGHT_10PM)
	return shell


static func _at(seconds: float) -> void:
	var sky := WeatherManager.sky
	sky.clock.set_time(seconds, sky.clock.day)
	sky.advance(0.0)


# Meets her, then hears her ask: a sky is open for the lone player.
func _asked(shell: GameShell) -> void:
	PeopleRig.talk(shell, CARIDAD)
	PeopleRig.talk(shell, CARIDAD)


func test_the_next_find_counts_exactly_the_gap_after_the_last() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	if shell == null:
		return
	var body := shell.session.body(1)
	var leccion := NpcKeeper.of(shell.session).leccion
	assert_eq(leccion.finds_of(null), 0)
	assert_eq(leccion.finds_of(body), 0)
	assert_false(leccion.waits(body), "the first find waits for nothing")
	_asked(shell)
	assert_true(leccion.decide(1, tuning.pole_star))
	NpcKeeper.of(shell.session).panel.close()
	_at(NIGHT_10PM + tuning.gap_s() - 1.0)
	assert_true(leccion.waits(body), "a second short")
	_at(NIGHT_10PM + tuning.gap_s())
	assert_false(leccion.waits(body))


func test_a_wrong_pick_with_her_charts_holds_the_sky_an_hour() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	if shell == null:
		return
	var body := shell.session.body(1)
	var leccion := NpcKeeper.of(shell.session).leccion
	var said: Array[StringName] = []
	leccion.line_said.connect(func(moment: StringName) -> void: said.append(moment))
	var missed: Array[StringName] = []
	leccion.missed.connect(func(_player: PlayerBody, star: StringName) -> void: missed.append(star))
	# Her charts work anywhere: far from her.
	body.global_position += Vector2(20.0 * IslandLayout.TILE, 0.0)
	shell.session.looked_up.emit(body)
	assert_true(leccion.panel.is_open(), "the charts open a sky")
	leccion.panel.close()
	assert_true(leccion.decide(1, &"vega"))
	assert_eq(missed, [&"vega"] as Array[StringName])
	assert_eq(said, [LeccionRole.WRONG] as Array[StringName], "the player says it")
	assert_eq(leccion.finds_of(body), 0)
	_at(NIGHT_10PM + tuning.hold_s() - 1.0)
	shell.session.looked_up.emit(body)
	assert_eq(said.back(), LeccionRole.WAIT)
	assert_false(leccion.panel.is_open(), "no sky while held")
	_at(NIGHT_10PM + tuning.hold_s())
	shell.session.looked_up.emit(body)
	assert_true(leccion.panel.is_open(), "after the hour it opens again")
	leccion.panel.close()
	assert_true(leccion.decide(1, tuning.pole_star), "and a pick far from her counts")
	assert_eq(leccion.finds_of(body), 1)
	await wait_process_frames(2)


func test_a_downed_player_neither_looks_nor_picks() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	if shell == null:
		return
	var body := shell.session.body(1)
	var leccion := NpcKeeper.of(shell.session).leccion
	body.meters.downed = true
	shell.session.looked_up.emit(body)
	assert_true(leccion.offered.is_empty(), "no sky from the charts")
	assert_false(leccion.panel.is_open())
	body.meters.downed = false
	_asked(shell)
	body.meters.downed = true
	assert_false(leccion.decide(1, tuning.pole_star))
	assert_eq(leccion.finds_of(body), 0)
	body.meters.downed = false
	assert_true(leccion.decide(1, tuning.pole_star), "the refused pick did not spend the sky")


func test_messages_a_peer_does_not_take() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	if shell == null:
		return
	var leccion := NpcKeeper.of(shell.session).leccion
	var said: Array[StringName] = []
	leccion.line_said.connect(func(moment: StringName) -> void: said.append(moment))
	var skies: Array[int] = []
	leccion.sky_offered.connect(func(mode: LeccionTuning.SkyMode) -> void: skies.append(mode))
	leccion.offer_sky(1, 1, 0.0, -1)
	leccion.offer_sky(1, 1, 0.0, LeccionTuning.SkyMode.size())
	assert_true(leccion.offered.is_empty(), "a mode there is none of")
	assert_eq(skies, [] as Array[int])
	assert_false(leccion.open_offered(), "nothing to open")
	leccion.say_line("no_such_moment")
	leccion.say_line("a".repeat(LeccionRole.MAX_ID_LENGTH + 1))
	assert_eq(said, [] as Array[StringName])


func test_the_sky_she_asks_about_waits_for_her_own_talk_to_end() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var leccion := keeper.leccion
	PeopleRig.talk(shell, CARIDAD)
	PeopleRig.talk(shell, CARIDAD)
	assert_false(leccion.offered.is_empty())
	assert_false(leccion.panel.is_open(), "a talk closed early opens nothing")
	var asked: Array[StringName] = tuning.lines_for(LeccionRole.ASK)
	keeper.last_heard = asked.duplicate()
	leccion.talk_finished(&"ramon")
	assert_false(leccion.panel.is_open(), "another NPC's talk")
	keeper.last_heard = [&"caridad_chat_1"] as Array[StringName]
	leccion.talk_finished(CARIDAD)
	assert_false(leccion.panel.is_open(), "a talk without her ask")
	keeper.last_heard = asked.duplicate()
	leccion.talk_finished(CARIDAD)
	assert_true(leccion.panel.is_open())
	assert_true(leccion.offered.is_empty(), "the offer is taken up")
	leccion.panel.close()
