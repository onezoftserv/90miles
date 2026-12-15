extends GutTest
## la-piedra over the network (island-generation "Rocky key contents", "The rain pools";
## player-movement "Falling off a cliff"): real shells for a host and a client over ENet on localhost
## (ShellHarness), on a journey whose second stop is the rocky key. Both peers build the same rock,
## cliffs and cave shade; the client walks its own player off a cliff and the host alone decides the
## fall: 10 health once, the client's player counts one fall and its notice row shows the line while
## the host's does not; a squall fills the pools again on the client's screen, the pool taken in part
## too. The 1-player cases are in test_la_piedra_solo.gd.

const T := DataEnums.Terrain
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const CHAIN: StringName = &"rock_colony"
const SOLO := preload("res://tests/unit/test_la_piedra_solo.gd")

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO._piedra_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_rock(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


func _pools(shell: GameShell) -> Array[WorldItem]:
	return SOLO._lying(shell, &"rain_cup")


# Yuni hosting and Papo, both on the rocky key. [] on a timeout.
func _pair_on_the_rock() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_rock(host) and _on_the_rock(papo) and papo.session.body(shells.peer_id(papo)) != null and _pools(papo).size() == 3
	assert_true(await shells.wait(landed, LAND_S), "both on the rocky key")
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


func test_both_peers_build_the_same_rock() -> void:
	var pair := await _pair_on_the_rock()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var built: IslandLayout = host.island.built
	assert_eq(papo.island.built.size, built.size)
	var differ: int = 0
	var cliffs: int = 0
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var kind: int = host.session.terrain.terrain_at(cell)
			if papo.session.terrain.terrain_at(cell) != kind or papo.session.terrain.is_shaded(cell) != host.session.terrain.is_shaded(cell):
				differ += 1
			if kind == T.CLIFF:
				cliffs += 1
	assert_gt(cliffs, 0)
	assert_eq(differ, 0, "the same ground and shade on every cell, so Papo predicts every step the host runs")
	assert_eq(papo.island.built.poi_cells, built.poi_cells, "the same POIs where they stand")


func test_a_clients_fall_is_the_hosts_to_decide_and_shows_once() -> void:
	var pair := await _pair_on_the_rock()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var edge: Vector2i = SOLO._cliff_edge(host.island.built)
	assert_ne(edge, Vector2i(-1, -1), "a cliff edge over deep water")
	if edge.x < 0:
		return
	var papo_peer: int = shells.peer_id(papo)
	var on_host := host.session.body(papo_peer)
	var own := papo.session.body(papo_peer)
	on_host.global_position = IslandLayout.cell_center(edge)
	own.global_position = IslandLayout.cell_center(edge)
	assert_true(await shells.wait(func() -> bool: return own.cell() == edge, SYNC_S), "Papo stands on the edge on both screens")
	own.intent = MoveIntent.create(Vector2.RIGHT, false, false, false)
	assert_true(await shells.wait(func() -> bool: return on_host.falls > 0, SYNC_S), "Papo's walk takes him off the edge on the host")
	own.intent = MoveIntent.new()
	assert_true(await shells.wait(func() -> bool: return own.falls == 1 and is_equal_approx(own.meters.health, 90.0), SYNC_S), "Papo's player hears of the fall, and the 10 health")
	await wait_seconds(0.5)
	assert_eq(on_host.falls, 1, "the host counted one fall")
	assert_almost_eq(on_host.meters.health, 90.0, 0.001, "and took 10 health once")
	assert_eq(own.falls, 1, "Papo's own steps count none of their own")
	assert_eq(papo.session.body(1).falls, 0, "nobody else fell")
	var line: String = HudText.load_default().line(&"cliff_fall", "es")
	papo.hud.refresh()
	host.hud.refresh()
	assert_eq(papo.hud.notice.shown_text(), line, "Papo's notice row shows the fall")
	assert_ne(host.hud.notice.shown_text(), line, "Yuni's does not: Yuni did not fall")


func test_a_squall_fills_the_pools_again_on_the_clients_screen() -> void:
	var pair := await _pair_on_the_rock()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var pools: Array[WorldItem] = _pools(host)
	assert_eq(pools.size(), 3)
	if pools.size() != 3:
		return
	# A party of two finds more rain than one (the island's water cups scale with the party).
	var laid: Array[int] = _counts(papo)
	assert_eq(laid, _counts(host), "Papo sees the pools the host laid")
	var cups: int = 0
	for count: int in laid:
		cups += count
	assert_gt(cups, 9, "more than a lone player's nine")
	var yuni := host.session.body(1)
	yuni.global_position = pools[0].global_position
	pools[0].interactable.interacted.emit(yuni)
	pools[1].count = 1
	var drunk := func() -> bool: return _counts(papo).size() == 2 and _counts(papo).has(1)
	assert_true(await shells.wait(drunk, SYNC_S), "Papo sees one pool taken and one taken in part")
	WeatherManager.sky.weather.start_weather(&"squall")
	WeatherManager.sky.weather.start_weather(&"calm")
	var full := func() -> bool: return _counts(papo) == laid
	assert_true(await shells.wait(full, SYNC_S), "after the squall Papo sees every pool full again, as laid")


# The counts of the pools lying on `shell`'s screen, smallest first.
func _counts(shell: GameShell) -> Array[int]:
	var counts: Array[int] = []
	for pool: WorldItem in _pools(shell):
		counts.append(pool.count)
	counts.sort()
	return counts
