extends GutTest
## los-yates over the network (coop-networking "The yachts on every peer"): real shells for a host and a
## client over ENet on localhost (ShellHarness), on a line of the sandbar and a shipwreck reef pinned to
## the yachts. Both peers build the same graveyard and keep the same six yachts. The host steps the
## client's player by hand: its dive opens a yacht on the host, its goods go to the client's bag, and the
## client hears the state and the line; two more by the host's player bury the rest on both. The
## 1-player cases are in test_los_yates_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"wreck_freighter"
const YATES: StringName = &"yates"
const SOLO := preload("res://tests/unit/test_los_yates_solo.gd")

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.wreck_journey())
	ChainVariants.pin(CHAIN, YATES)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _landed(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.among_the_yachts(shell)


func _pair() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _landed(host) and _landed(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both among the yachts")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


func test_the_partys_three_dives_open_and_bury_the_same_yachts_on_both() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout), "the same island on both")
	var theirs := SunkenVaults.of(host.session)
	var mine := SunkenVaults.of(papo.session)
	assert_not_null(theirs)
	assert_not_null(mine)
	if theirs == null or mine == null:
		return
	assert_eq(mine.ids, theirs.ids)
	assert_eq(mine.cells, theirs.cells)
	# The host steps both players by hand: the intents the client sends would step its player too.
	theirs.set_physics_process(false)
	var on_host := host.session.body(shells.peer_id(papo))
	on_host.net.set_physics_process(false)
	on_host.set_physics_process(false)
	var tools: int = theirs.ids.find(&"yate_taller")
	SOLO.dive(on_host, theirs, theirs.spot(tools), 3.5)
	assert_eq(theirs.states[tools], SunkenVaults.State.OPENED, "Papo's dive opens it on the host")
	assert_eq(on_host.inventory.count_id(&"nails"), 8, "the goods are Papo's")
	assert_true(await shells.wait(func() -> bool: return mine.states[tools] == SunkenVaults.State.OPENED, SYNC_S), "and Papo hears it")
	assert_eq(mine.left(), 2)
	assert_string_contains(mine.last_line, "Segunda Hipoteca" if not CoopSession.locale_of(papo.session).begins_with("en") else "Second Mortgage")
	var own := host.session.body(1)
	own.auto_advance = false
	own.set_physics_process(false)
	for id: StringName in [&"yate_buzo", &"yate_velas"]:
		SOLO.dive(own, theirs, theirs.spot(theirs.ids.find(id)), 3.5)
	assert_eq(theirs.left(), 0)
	assert_true(await shells.wait(func() -> bool: return mine.states == theirs.states, SYNC_S), "both peers agree")
	assert_eq(mine.states.count(SunkenVaults.State.BURIED), 3, "the sand has the rest on Papo's screen too")


func test_a_joiner_reads_the_states_as_no_news() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var theirs := SunkenVaults.of(host.session)
	var mine := SunkenVaults.of(papo.session)
	theirs.set_physics_process(false)
	mine.set_physics_process(false)
	watch_signals(mine)
	theirs.states[0] = SunkenVaults.State.OPENED
	host.session.join_state_sent.emit(shells.peer_id(papo))
	assert_true(await shells.wait(func() -> bool: return mine.states[0] == SunkenVaults.State.OPENED, SYNC_S), "the join state carries it")
	assert_signal_not_emitted(mine, "vault_opened")
	assert_eq(mine.last_line, "", "and nothing is told")
