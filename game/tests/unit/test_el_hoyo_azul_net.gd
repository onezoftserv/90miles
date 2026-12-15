extends GutTest
## el-hoyo-azul over the network (island-generation "The blue hole"; creatures-ai "Lionfish in the
## water column"): real shells for a host and a client over ENet on localhost (ShellHarness), on a
## line of the sandbar and the reef, on a run seed that draws the blue hole there (the reef left to
## its draw). Both peers build the same blue hole (variant, text hash, every cell, the hole's middle
## and rim) and every lionfish stands on the client's screen. The host steps the client's player by
## hand (its intents off): its three dives at the middle are counted on the host, the client hears
## each on its notice row and finds the outboard laid on the rim. A lionfish the host steps stings
## the client's player swimming beside it, 15 on the host, and the client sees its health go. The
## 1-player cases are in test_el_hoyo_azul_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const STEP_S: float = 0.1
const CHAIN: StringName = &"reef_traps"
const HOLE: StringName = &"hoyo"
const LIONFISH: StringName = &"pez_leon"
const MOTOR: StringName = &"wreck_motor"
const SOLO := preload("res://tests/unit/test_el_hoyo_azul_solo.gd")

var shells: ShellHarness
## The first run seed whose reef (island 2 of the test's line) draws the blue hole.
var run_seed: int = -1


func before_all() -> void:
	# The test hook holds the standard reef; this suite plays the run seed's own draw.
	ChainVariants.unpin(CHAIN)
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	for seed_value: int in range(1, 200):
		var drawn: ChainVariantData = ChainVariants.pick(chain, 2, seed_value)
		if drawn != null and drawn.id == HOLE:
			run_seed = seed_value
			break


func before_each() -> void:
	ChainVariants.unpin(CHAIN)
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.reef_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_hole(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_hole(shell)


static func _creatures(shell: GameShell) -> Array[Creature]:
	var spawner := shell.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	return spawner.creatures() if spawner != null else [] as Array[Creature]


# Yuni hosting and Papo, both on the blue hole with its creatures, the host's creatures' frames off and
# every lionfish drawn on Papo's screen. [] on a timeout.
func _pair_on_the_hole() -> Array[GameShell]:
	assert_gt(run_seed, 0, "a run seed draws the blue hole")
	var host := shells.add_host("Yuni", func() -> int: return run_seed)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = true
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_hole(host) and _on_the_hole(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the blue hole")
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
	# host's lionfish: only the host's bodies stay in the players' group.
	for peer: int in papo.session.peer_ids():
		var mirror := papo.session.body(peer)
		if mirror != null:
			mirror.remove_from_group(PlayerBody.GROUP)
	for creature: Creature in _creatures(host):
		creature.set_physics_process(false)
	var fish: Array[Creature] = SOLO._lionfish(host)
	assert_between(fish.size(), 5, 7, "5 to 7 lionfish on the host")
	var drawn := func() -> bool:
		for one: Creature in fish:
			if _copy(papo, one.name) == null:
				return false
		return true
	assert_true(await shells.wait(drawn, SYNC_S), "and on Papo's screen")
	if fish.is_empty() or not drawn.call():
		return []
	return [host, papo]


# The copy of the creature named `name` on `shell`'s screen, or null.
static func _copy(shell: GameShell, name: StringName) -> Creature:
	return shell.session.entities.get_node_or_null(NodePath(String(name))) as Creature


# `seconds` of `body` holding crouch at the hole's middle, stepped by hand on the host with its keeper,
# then a step back at the surface.
static func _dive(body: PlayerBody, dive: HoleDive, seconds: float) -> void:
	var bodies: Array[PlayerBody] = [body]
	body.global_position = IslandLayout.cell_center(dive.middle_cell)
	body.velocity = Vector2.ZERO
	body.meters.energy = 100.0
	body.intent = MoveIntent.create(Vector2.ZERO, false, true)
	for i: int in roundi(seconds / STEP_S):
		body.advance(STEP_S)
		dive.watch(bodies, STEP_S)
	body.intent = MoveIntent.create()
	body.advance(STEP_S)
	dive.watch(bodies, STEP_S)


# The outboard laid on `shell`'s island at `cell`, or null.
static func _outboard_at(shell: GameShell, cell: Vector2i) -> HeavyLoad:
	var keeper := HeavyLoads.of(shell.session)
	if keeper == null:
		return null
	for find: HeavyLoad in keeper.loads:
		if find.item_id == MOTOR and not find.consumed and CreatureNav.cell_of(find.position) == cell:
			return find
	return null


func test_both_peers_build_the_same_blue_hole() -> void:
	var pair := await _pair_on_the_hole()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	assert_eq(ChainVariants.variant_id(host.island.layout), HOLE, "the run seed drew the blue hole")
	assert_eq(ChainVariants.variant_id(papo.island.layout), HOLE, "and Papo's island is the blue hole")
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout), "the same island on both")
	var built: IslandLayout = host.island.built
	var differ: int = 0
	var deep_shut_in: int = 0
	var open_sea: PackedByteArray = TerrainQuery.open_sea(papo.session.terrain, built.size)
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var kind: int = papo.session.terrain.terrain_at(cell)
			if kind != host.session.terrain.terrain_at(cell):
				differ += 1
			if kind == DataEnums.Terrain.DEEP and open_sea[y * built.size.x + x] == 0:
				deep_shut_in += 1
	assert_eq(differ, 0, "every cell the same on both")
	assert_eq(deep_shut_in, 37, "the hole's deep disc on Papo's island")
	var theirs := SOLO._dive_keeper(host)
	var mine := SOLO._dive_keeper(papo)
	assert_not_null(theirs, "the host keeps the dives")
	assert_not_null(mine, "and Papo's island has the hole's keeper")
	if theirs == null or mine == null:
		return
	assert_eq(mine.middle_cell, theirs.middle_cell, "the same middle on both")
	assert_eq(mine.prize_cell, theirs.prize_cell, "the same rim cell for the prize")
	assert_eq(mine.needed, 3)
	assert_eq(mine.count, 0)


func test_the_clients_dives_counted_on_the_host_raise_the_outboard_on_both() -> void:
	var pair := await _pair_on_the_hole()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var peer: int = shells.peer_id(papo)
	var on_host := host.session.body(peer)
	var theirs := SOLO._dive_keeper(host)
	var mine := SOLO._dive_keeper(papo)
	assert_not_null(theirs)
	assert_not_null(mine)
	if theirs == null or mine == null:
		return
	# The host steps Papo's player by hand: the intents Papo's client sends would step it too.
	theirs.set_physics_process(false)
	on_host.net.set_physics_process(false)
	var lines: DiveWatch = papo.hud.dive_watch
	lines.step()
	for i: int in 3:
		_dive(on_host, theirs, 3.5)
		assert_eq(theirs.count, i + 1, "dive %d counted on the host" % (i + 1))
		var heard := func() -> bool: return mine.count == i + 1
		assert_true(await shells.wait(heard, SYNC_S), "Papo hears dive %d" % (i + 1))
		if i == 0:
			assert_eq(lines.last_line, "Un tirón más al motor de Chicho (1/3).", "on Papo's notice row")
	assert_true(mine.raised, "raised on Papo's island too")
	assert_eq(lines.last_line, "¡Salió el motor! Quedó en el borde del hoyo.", "and Papo is told")
	assert_not_null(_outboard_at(host, theirs.prize_cell), "the outboard on the host's rim")
	var laid := func() -> bool: return _outboard_at(papo, mine.prize_cell) != null
	assert_true(await shells.wait(laid, SYNC_S), "and on Papo's")


func test_a_lionfish_stings_the_clients_swimmer_on_the_host() -> void:
	var pair := await _pair_on_the_hole()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var peer: int = shells.peer_id(papo)
	var on_host := host.session.body(peer)
	var mine := papo.session.body(peer)
	var fish: Creature = SOLO._lionfish(host)[0]
	assert_true(TerrainQuery.is_water(host.session.terrain.terrain_at(CreatureNav.cell_of(fish.position))), "the lionfish hangs in the water")
	on_host.global_position = fish.global_position + Vector2(4.0, 0.0)
	on_host.velocity = Vector2.ZERO
	var health: float = on_host.meters.health
	var stung := func() -> bool: return on_host.meters.health < health
	for i: int in roundi(2.0 / STEP_S):
		fish.advance(STEP_S)
		if stung.call():
			break
	assert_true(stung.call(), "it stings Papo's swimmer on the host")
	assert_almost_eq(health - on_host.meters.health, 15.0, 0.01, "for 15")
	assert_eq(on_host.meters._last_harm, LIONFISH, "a lionfish's spines")
	assert_almost_eq(on_host.meters.drain_boost(DataEnums.Meter.THIRST), 1.5, 0.0001, "and Papo's thirst runs ×1.5")
	var seen := func() -> bool: return absf(mine.meters.health - on_host.meters.health) < 0.5
	assert_true(await shells.wait(seen, SYNC_S), "Papo sees the health go")
