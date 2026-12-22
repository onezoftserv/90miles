extends GutTest
## las-gaviotas over the network (creatures-ai "Gulls in the lighthouse garden"): real shells for a
## host and clients over ENet on localhost (ShellHarness), on a journey whose second stop is the
## lighthouse key, with the island's creatures on. The client sees the garden's pair where the host
## stands them; when a host gull takes a mango by day, the mango leaves the client's garden too; a
## player who joins on the key sees the pair. The 1-player cases are in test_las_gaviotas_solo.gd.

const FARO := preload("res://tests/unit/test_el_faro_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"lighthouse_caridad"
const GARDEN: StringName = &"old_garden"
const GULL: StringName = &"seagull"
const MANGO: StringName = &"mango"
const STEP_S: float = 0.1
const TILE: float = 16.0

var shells: ShellHarness


func before_all() -> void:
	ChainVariants.pin(CHAIN, &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(FARO._faro_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_lighthouse(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# The seagulls `shell` has on its island (on a client, the copies the host's sync made).
func _gulls(shell: GameShell) -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in shell.session.entities.get_children():
		var creature := node as Creature
		if creature != null and not creature.is_queued_for_deletion() and creature.data != null and creature.data.id == GULL:
			found.append(creature)
	return found


# True when `shell` shows a gull within a pixel of each of `spots`.
func _gulls_at(shell: GameShell, spots: Array[Vector2]) -> bool:
	var gulls := _gulls(shell)
	if gulls.size() != spots.size():
		return false
	for spot: Vector2 in spots:
		var seen: bool = false
		for gull: Creature in gulls:
			if gull.global_position.distance_to(spot) <= 1.0:
				seen = true
		if not seen:
			return false
	return true


# The mangoes lying on `shell`'s garden.
func _garden_mangoes(shell: GameShell) -> Array[WorldItem]:
	var garden: Vector2 = IslandLayout.cell_center(shell.island.built.poi_cells[GARDEN])
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == MANGO and item.count > 0 and item.global_position.distance_to(garden) <= 3.0 * TILE:
			found.append(item)
	return found


# Yuni hosting and Papo, both on the lighthouse key at night with its creatures. [] on a timeout.
func _pair_on_the_lighthouse() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = true
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool:
		return _on_lighthouse(host) and _on_lighthouse(papo) and papo.session.body(shells.peer_id(papo)) != null and _gulls(host).size() == 2
	assert_true(await shells.wait(landed, LAND_S), "both on the lighthouse key, its gulls out")
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


# The centre of the land cell farthest from the garden, out of every gull's sight.
func _far_from_the_garden(shell: GameShell) -> Vector2:
	var built: IslandLayout = shell.island.built
	var garden: Vector2i = built.poi_cells[GARDEN]
	var best := Vector2i(-1, -1)
	var best_d: int = -1
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var ground: DataEnums.Terrain = built.terrain.terrain_at(cell)
			if not IslandLayout.WALKABLE.has(ground) or TerrainQuery.is_water(ground):
				continue
			var d: int = maxi(absi(cell.x - garden.x), absi(cell.y - garden.y))
			if d > best_d:
				best_d = d
				best = cell
	return IslandLayout.cell_center(best)


func _nests(host: GameShell) -> Array[Vector2]:
	var nests: Array[Vector2] = []
	for gull: Creature in _gulls(host):
		nests.append(gull.nest)
	return nests


func test_the_client_sees_the_pair_and_the_taken_mango_go() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var nests := _nests(host)
	assert_true(await shells.wait(func() -> bool: return _gulls_at(papo, nests), SYNC_S), "Papo sees both gulls on their nests by the garden")
	assert_true(await shells.wait(func() -> bool: return _garden_mangoes(papo).size() == _garden_mangoes(host).size(), SYNC_S), "and the same mangoes lying there")
	var mangoes: int = _garden_mangoes(host).size()
	assert_gt(mangoes, 0, "the garden has its mangoes")
	# By day on the host, every body kept far off: the gulls go for the garden's fruit.
	var gulls := _gulls(host)
	for gull: Creature in gulls:
		gull.set_physics_process(false)
	for peer: int in [1, shells.peer_id(papo)]:
		host.session.body(peer).global_position = _far_from_the_garden(host)
	var spawner := host.session.get_node(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner
	spawner.world.phase = DataEnums.DayPhase.DAY
	# Only the mangoes are left to eat, wherever this seed put the nests: two lie in a heap, and each is
	# one flight (30 s).
	for item: WorldItem in spawner.world.food_pickups():
		if item.item_id != MANGO:
			item.queue_free()
	var t: float = 0.0
	while t < 45.0 and _garden_mangoes(host).size() == mangoes:
		for gull: Creature in gulls:
			gull.advance(STEP_S)
		t += STEP_S
	var left: int = _garden_mangoes(host).size()
	assert_lt(left, mangoes, "a host gull took a mango")
	assert_true(await shells.wait(func() -> bool: return _garden_mangoes(papo).size() == left, SYNC_S), "and it is gone from Papo's garden too")


func test_a_joiner_sees_the_pair() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var nests := _nests(host)
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on_lighthouse(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the lighthouse key")
	assert_true(await shells.wait(func() -> bool: return _gulls_at(tito, nests), SYNC_S), "Tito sees both gulls on their nests")
