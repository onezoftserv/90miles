extends GutTest
## los-ratones over the network (creatures-ai "Rats in the freighter's hull"): real shells for a
## host and a client over ENet on localhost (ShellHarness), on a journey whose second stop is the
## shipwreck reef, with the island's creatures on. The client sees the hull's rats where the host
## stands them; a coconut a host rat takes by day leaves the client's beach too; and when the host
## claps one under the caldero the client's player holds, it is gone from the client's screen. The
## 1-player cases are in test_los_ratones_solo.gd.

const CARGUERO := preload("res://tests/unit/test_el_carguero_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const RAT: StringName = &"rata"
const POT: StringName = &"caldero"
const STEP_S: float = 0.1
const TILE: float = 16.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(CARGUERO._carguero_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_wreck(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# The rats `shell` has on its island (on a client, the copies the host's sync made).
func _rats(shell: GameShell) -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in shell.session.entities.get_children():
		var creature := node as Creature
		if creature != null and not creature.is_queued_for_deletion() and creature.data != null and creature.data.id == RAT:
			found.append(creature)
	return found


# True when `shell` shows a rat within a pixel of each of `spots`, and no other.
func _rats_at(shell: GameShell, spots: Array[Vector2]) -> bool:
	var rats := _rats(shell)
	if rats.size() != spots.size():
		return false
	for spot: Vector2 in spots:
		var seen: bool = false
		for rat: Creature in rats:
			if rat.global_position.distance_to(spot) <= 1.0:
				seen = true
		if not seen:
			return false
	return true


func _coconuts_at(shell: GameShell, at: Vector2) -> int:
	var count: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == &"coco" and item.global_position.distance_to(at) <= 0.5 * TILE:
			count += item.count
	return count


# The centre of the land cell farthest from the hull, out of every rat's reach.
func _far_from_the_hull(shell: GameShell) -> Vector2:
	var built: IslandLayout = shell.island.built
	var hull: Vector2i = built.poi_cells[HULL]
	var best := Vector2i(-1, -1)
	var best_d: int = -1
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var ground: DataEnums.Terrain = built.terrain.terrain_at(cell)
			if not IslandLayout.WALKABLE.has(ground) or TerrainQuery.is_water(ground):
				continue
			var d: int = maxi(absi(cell.x - hull.x), absi(cell.y - hull.y))
			if d > best_d:
				best_d = d
				best = cell
	return IslandLayout.cell_center(best)


# Yuni hosting and Papo, both on the shipwreck reef by day with its creatures, the rats stepped by
# hand on the host and both bodies far from the hull. [] on a timeout.
func _pair_on_the_wreck() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = true
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool:
		return _on_the_wreck(host) and _on_the_wreck(papo) and papo.session.body(shells.peer_id(papo)) != null and _rats(host).size() >= 3
	assert_true(await shells.wait(landed, LAND_S), "both on the shipwreck reef, its rats out")
	if not landed.call():
		return []
	shells.silence_input()
	for rat: Creature in _rats(host):
		rat.set_physics_process(false)
	for peer: int in [1, shells.peer_id(papo)]:
		host.session.body(peer).global_position = _far_from_the_hull(host)
	(host.session.get_node(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner).world.phase = DataEnums.DayPhase.DAY
	return [host, papo]


# Where the host's rats stand now (stepped by hand, they stay put between steps).
func _spots(host: GameShell) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for rat: Creature in _rats(host):
		spots.append(rat.global_position)
	return spots


func test_the_client_sees_the_rats_and_the_taken_coconut_go() -> void:
	var pair := await _pair_on_the_wreck()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var spots := _spots(host)
	assert_true(await shells.wait(func() -> bool: return _rats_at(papo, spots), SYNC_S), "Papo sees the rats by the hull, where the host's stand")
	var rats := _rats(host)
	var nest: Vector2 = rats[0].nest
	for item: WorldItem in (host.session.get_node(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner).world.food_pickups():
		if item.item_id != &"canned_food" and item.global_position.distance_to(nest) <= 16.0 * TILE:
			item.queue_free()
	host.session.spawn_pickup(&"coco", 1, nest)
	assert_true(await shells.wait(func() -> bool: return _coconuts_at(papo, nest) == 1, SYNC_S), "Papo sees the coconut by the nest")
	var t: float = 0.0
	while t < 32.0 and _coconuts_at(host, nest) > 0:
		for rat: Creature in rats:
			rat.advance(STEP_S)
		t += STEP_S
	assert_eq(_coconuts_at(host, nest), 0, "a host rat took it")
	assert_true(await shells.wait(func() -> bool: return _coconuts_at(papo, nest) == 0, SYNC_S), "and it is gone from Papo's beach too")


func test_a_rat_the_host_claps_under_the_clients_pot_leaves_the_clients_screen() -> void:
	var pair := await _pair_on_the_wreck()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var count: int = _rats(host).size()
	assert_true(await shells.wait(func() -> bool: return _rats(papo).size() == count, SYNC_S), "Papo sees every rat")
	var body := host.session.body(shells.peer_id(papo))
	body.inventory.add(POT, 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == POT:
			body.held_slot = index
	var rat: Creature = _rats(host)[0]
	body.global_position = rat.position
	assert_true(rat.shoo(body), "Papo's pot comes down over it on the host")
	assert_true(await shells.wait(func() -> bool: return _rats(papo).size() == count - 1, SYNC_S), "and Papo sees one rat fewer")
