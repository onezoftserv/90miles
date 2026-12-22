extends GutTest
## la-sala-de-maquinas over the network (island-generation "The flooded engine room"; creatures-ai "A call
## to the engine room"): real shells for a host and a client over ENet on localhost (ShellHarness), landed
## on the shipwreck reef. Papo and Yuni pull at the drowned engine by turns: the host counts both, Papo's
## screen hears each and his engine is drawn without its outboard after the third, which lies on the
## catwalk on both; Tito, joining after, finds it so and is told nothing as news. The 1-player cases are in
## test_la_sala_de_maquinas_solo.gd.

const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const STEP_S: float = 0.1
const CHAIN: StringName = &"wreck_freighter"
const MOTOR: StringName = &"wreck_motor"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _on(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) and HoleDive.of(shell.session) != null


# One pull of `body` at the engine, stepped on the host by hand.
static func _pull(body: PlayerBody, dive: HoleDive) -> void:
	var bodies: Array[PlayerBody] = [body]
	body.meters.energy = 100.0
	body.global_position = IslandLayout.cell_center(dive.middle_cell)
	body.velocity = Vector2.ZERO
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	for i: int in 35:
		body.advance(STEP_S)
		dive.watch(bodies, STEP_S)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	dive.watch(bodies, STEP_S)


static func _engine_frame(shell: GameShell) -> int:
	var look := shell.island.get_node_or_null(NodePath(SandbarIsland.SHELTER_NAME)) as HullLook
	if look == null:
		return -1
	look.step(0.0)
	return look.sunk_frame


static func _motor_on_the_catwalk(shell: GameShell) -> bool:
	for find: HeavyLoad in HeavyLoads.of(shell.session).loads:
		if find.item_id == MOTOR and CreatureNav.cell_of(find.position) == HoleDive.of(shell.session).prize_cell:
			return true
	return false


func test_two_pull_by_turns_and_a_joiner_finds_it_up() -> void:
	Journey.use(CARGUERO_SOLO._carguero_journey())
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on(host) and _on(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the reef")
	if not landed.call():
		return
	shells.silence_input()
	var theirs := HoleDive.of(host.session)
	var mine := HoleDive.of(papo.session)
	assert_eq(mine.middle_cell, theirs.middle_cell, "the same engine room on both")
	# The host steps both players by hand: the intents their screens send would step them too.
	theirs.set_physics_process(false)
	var yuni_body := host.session.body(CoopSession.HOST_ID)
	var papo_body := host.session.body(shells.peer_id(papo))
	yuni_body.auto_advance = false
	papo_body.net.set_physics_process(false)
	var lines: DiveWatch = papo.hud.dive_watch
	lines.step()
	assert_eq(_engine_frame(papo), 0, "the outboard on the engine on Papo's screen")
	var pullers: Array[PlayerBody] = [papo_body, yuni_body, papo_body]
	for i: int in pullers.size():
		_pull(pullers[i], theirs)
		assert_eq(theirs.count, i + 1, "pull %d counts" % (i + 1))
		assert_true(await shells.wait(func() -> bool: return mine.count == i + 1, SYNC_S), "Papo hears pull %d" % (i + 1))
	assert_true(mine.raised)
	assert_string_contains(lines.last_line, "¡Salió el motor!")
	assert_eq(_engine_frame(papo), 1, "the engine without it on his screen")
	assert_true(_motor_on_the_catwalk(host), "on the catwalk")
	assert_true(await shells.wait(func() -> bool: return _motor_on_the_catwalk(papo), SYNC_S), "on both")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the reef")
	if not joined.call():
		return
	assert_true(await shells.wait(func() -> bool: return HoleDive.of(tito.session).raised, SYNC_S), "Tito finds it up")
	assert_eq(_engine_frame(tito), 1)
	assert_eq(tito.hud.dive_watch.last_line, "", "and nobody tells him as news")
