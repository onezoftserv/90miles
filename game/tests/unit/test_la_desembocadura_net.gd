extends GutTest
## la-desembocadura over the network (island-generation "The river mouth"; creatures-ai "Bull shark in
## the river"): real shells for a host and a client over ENet on localhost (ShellHarness), on a line of
## the sandbar, the mangrove key and a reef, on a run seed that draws the river mouth there (nothing
## pinned). Both peers build the same river mouth (variant, text hash, river, launch) and both bull
## sharks stand on the client's screen. The host steps one bull shark by hand (its frames off): it
## circles the client's player swimming alone in the river, and the client draws it circling, then its
## fin up at the end; its strike lands on him on the host, 30 from the bull shark, and he sees his
## health go and his bleeding. Two players swimming 2 tiles apart are circled and never struck. The
## 1-player cases are in test_la_desembocadura_solo.gd.

const T := DataEnums.Terrain
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const STEP_S: float = 0.1
const CHAIN: StringName = &"mangrove_maze"
const RIO: StringName = &"rio"
const LAUNCH: StringName = &"lancha_de_pasaje"
const SHARK: StringName = &"tiburon_toro"
const SOLO := preload("res://tests/unit/test_la_desembocadura_solo.gd")
const MANGLAR_SOLO := preload("res://tests/unit/test_el_manglar_solo.gd")

var shells: ShellHarness
## The first run seed whose mangrove key (island 2 of the test's line) draws the river mouth.
var run_seed: int = -1
## Every state the stepped bull shark was in since the last clear.
var _states: Array[StringName] = []


func before_all() -> void:
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	for seed_value: int in range(1, 200):
		var drawn: ChainVariantData = ChainVariants.pick(chain, 2, seed_value)
		if drawn != null and drawn.id == RIO:
			run_seed = seed_value
			break


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(MANGLAR_SOLO._manglar_journey())
	shells = ShellHarness.new(self)
	_states.clear()


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _at_the_river(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_river(shell)


# Yuni hosting and Papo, both at the river mouth with its creatures, the host's creatures' frames off
# and both bull sharks drawn on Papo's screen. [] on a timeout.
func _pair_at_the_river() -> Array[GameShell]:
	assert_gt(run_seed, 0, "a run seed draws the river mouth")
	var host := shells.add_host("Yuni", func() -> int: return run_seed)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = true
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _at_the_river(host) and _at_the_river(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both at the river mouth")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	# One process holds both peers' sky, and the host would send back each clock the client applies
	# (test_la_jauria_net.gd): the host's echo is cut and what is still on the wire lands.
	var sky: WorldSky = host.session.sky
	if sky.changed.is_connected(host.session.send_sky):
		sky.changed.disconnect(host.session.send_sky)
	await wait_seconds(0.5)
	# The harness runs both peers in one tree, so the client's bodies would count as swimmers for the
	# host's bull sharks: only the host's bodies stay in the players' group.
	for peer: int in papo.session.peer_ids():
		var mirror := papo.session.body(peer)
		if mirror != null:
			mirror.remove_from_group(PlayerBody.GROUP)
	for creature: Creature in SOLO._spawner(host).creatures():
		creature.set_physics_process(false)
	var sharks: Array[Creature] = SOLO._sharks(host)
	assert_eq(sharks.size(), 2, "two bull sharks on the host")
	var drawn := func() -> bool:
		for shark: Creature in sharks:
			if _copy(papo, shark.name) == null:
				return false
		return true
	assert_true(await shells.wait(drawn, SYNC_S), "and on Papo's screen")
	if sharks.is_empty() or not drawn.call():
		return []
	return [host, papo]


# The copy of the creature named `name` on `shell`'s screen, or null.
static func _copy(shell: GameShell, name: StringName) -> Creature:
	return shell.session.entities.get_node_or_null(NodePath(String(name))) as Creature


static func _state(creature: Creature) -> StringName:
	return ApuntesKeeper.state_of(creature) if is_instance_valid(creature) else &""


# Steps `shark` on the host by hand, 0.1 s at a time, until `done` holds or `seconds` pass; true if
# it held. Nothing else runs meanwhile; every state it was in is noted.
func _run_until(shark: Creature, seconds: float, done: Callable) -> bool:
	for i: int in roundi(seconds / STEP_S):
		shark.advance(STEP_S)
		if not _states.has(shark.state_name()):
			_states.append(shark.state_name())
		if done.call():
			return true
	return false


# A river cell `tiles` from `cell` (to the nearest whole tile) in the same water; (-1, -1) if none.
static func _river_cell_near(host: GameShell, cell: Vector2i, tiles: int) -> Vector2i:
	var nav: CreatureNav = SOLO._world(host).nav
	for dy: int in range(-tiles, tiles + 1):
		for dx: int in range(-tiles, tiles + 1):
			var here := cell + Vector2i(dx, dy)
			if roundi(Vector2(dx, dy).length()) != tiles or host.island.built.terrain.terrain_at(here) != T.BRACKISH:
				continue
			if nav.joined(0, cell, here):
				return here
	return Vector2i(-1, -1)


func test_both_peers_build_the_same_river_mouth() -> void:
	var pair := await _pair_at_the_river()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	assert_eq(ChainVariants.variant_id(host.island.layout), RIO, "the run seed drew the river mouth")
	assert_eq(ChainVariants.variant_id(papo.island.layout), RIO, "and Papo's island is the river mouth")
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout), "the same island on both")
	var built: IslandLayout = host.island.built
	var differ: int = 0
	var river: int = 0
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			if papo.session.terrain.terrain_at(cell) != host.session.terrain.terrain_at(cell):
				differ += 1
			if papo.session.terrain.terrain_at(cell) == T.BRACKISH:
				river += 1
	assert_eq(differ, 0, "every cell the same on both")
	assert_gt(river, 0, "the river runs on Papo's island")
	assert_true(papo.island.built.poi_cells.has(LAUNCH), "the launch stands on Papo's island")
	if papo.island.built.poi_cells.has(LAUNCH) and built.poi_cells.has(LAUNCH):
		assert_eq(papo.island.built.poi_cells[LAUNCH], built.poi_cells[LAUNCH], "where it stands on the host's")


func test_the_client_draws_the_bull_shark_circling_his_lone_swimmer_and_its_strike_lands_on_the_host() -> void:
	var pair := await _pair_at_the_river()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var peer: int = shells.peer_id(papo)
	var on_host := host.session.body(peer)
	var mine := papo.session.body(peer)
	var yuni := host.session.body(CoopSession.HOST_ID)
	var shark: Creature = SOLO._sharks(host)[0]
	var copy := _copy(papo, shark.name)
	var spot := SOLO._swim_spot(host, shark)
	assert_ne(spot, Vector2i(-1, -1), "a stretch of river by the bull shark")
	if spot.x < 0:
		return
	on_host.global_position = IslandLayout.cell_center(spot)
	on_host.velocity = Vector2.ZERO
	on_host.meters.energy = 80.0
	assert_false(TerrainQuery.is_water(host.session.terrain.terrain_at(CreatureNav.cell_of(yuni.global_position))), "Yuni stays ashore")
	assert_eq(SOLO._world(host).company_near(on_host, shark.data.alone_radius_tiles), 0, "Papo swims alone")
	var health: float = on_host.meters.health
	assert_true(_run_until(shark, 5.0, func() -> bool: return shark.state_name() == &"CIRCLE"), "it circles Papo on the host (%s)" % [_states])
	assert_true(await shells.wait(func() -> bool: return _state(copy) == &"CIRCLE", SYNC_S), "Papo sees it circle him")
	assert_true(_run_until(shark, 8.0, func() -> bool: return shark.windup > 0.0), "its fin rises at the end of the circle")
	assert_true(await shells.wait(func() -> bool: return is_instance_valid(copy) and copy.windup > 0.0, SYNC_S), "Papo sees the fin rise")
	assert_true(_run_until(shark, 3.0, func() -> bool: return on_host.meters.health < health), "it strikes Papo on the host")
	assert_almost_eq(health - on_host.meters.health, 30.0, 0.01, "for 30")
	assert_eq(on_host.meters._last_harm, SHARK, "a bull shark's bite")
	assert_true(on_host.meters.has_status(DataEnums.Status.BLEEDING), "and he bleeds")
	assert_true(await shells.wait(func() -> bool: return absf(mine.meters.health - on_host.meters.health) < 0.5, SYNC_S), "Papo sees his health go")
	assert_true(await shells.wait(func() -> bool: return mine.meters.has_status(DataEnums.Status.BLEEDING), SYNC_S), "and that he bleeds")
	assert_true(await shells.wait(func() -> bool: return _state(copy) == &"RETREAT", SYNC_S), "and the bull shark pull back")


func test_two_players_swimming_together_are_circled_and_never_struck() -> void:
	var pair := await _pair_at_the_river()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var on_host := host.session.body(shells.peer_id(papo))
	var yuni := host.session.body(CoopSession.HOST_ID)
	var shark: Creature = SOLO._sharks(host)[0]
	var spot := SOLO._swim_spot(host, shark)
	var beside := _river_cell_near(host, spot, 2) if spot.x >= 0 else Vector2i(-1, -1)
	assert_ne(beside, Vector2i(-1, -1), "two river cells 2 tiles apart by the bull shark")
	if beside.x < 0:
		return
	yuni.global_position = IslandLayout.cell_center(spot)
	on_host.global_position = IslandLayout.cell_center(beside)
	for body: PlayerBody in [yuni, on_host]:
		body.velocity = Vector2.ZERO
		body.meters.energy = 80.0
	var yuni_health: float = yuni.meters.health
	var papo_health: float = on_host.meters.health
	assert_true(_run_until(shark, 5.0, func() -> bool: return shark.state_name() == &"CIRCLE"), "it circles one of them (%s)" % [_states])
	_run_until(shark, 12.0, func() -> bool: return false)
	assert_eq(yuni.meters.health, yuni_health, "Yuni is never struck")
	assert_eq(on_host.meters.health, papo_health, "nor Papo")
	assert_true(_states.has(&"LEAVE"), "it leaves them alone (%s)" % [_states])
