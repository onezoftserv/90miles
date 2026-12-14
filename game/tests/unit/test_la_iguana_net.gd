extends GutTest
## la-iguana over the network (creatures-ai "Shy prey with a blind side, a noon and a bite", "The
## iguana"; art-pass "The iguana drawn side-on"): real shells for a host and a client over ENet on
## localhost (ShellHarness), on a journey whose second stop is the rocky key. The iguanas stand on
## both peers' islands, and the client draws an iguana basking at noon on the side it faces, mirrored
## when it faces left, turning when it turns. Cornered against the water by the client's player, it
## turns at bay facing them on both screens and bites them on the host, and the client sees their
## health go. The client's catch goes through the host, the raw iguana reaches the client's own
## inventory and the iguana leaves the client's screen. The 1-player cases are in
## test_la_iguana_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const CHAIN: StringName = &"rock_colony"
const IGUANA: StringName = &"iguana"
const RAW: StringName = &"iguana_raw"
## 11:00 and 08:00 on the island's clock.
const NOON_S: float = 150.0
const MORNING_S: float = 60.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(preload("res://tests/unit/test_la_piedra_solo.gd")._piedra_journey())
	ChainVariants.pin(CHAIN, &"")
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_rock(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# Yuni hosting and Papo, both on the rocky key with its creatures, the clock stopped at `at_s`.
# [] on a timeout.
func _pair_on_the_rock(at_s: float) -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = true
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_rock(host) and _on_the_rock(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the rocky key")
	if not landed.call():
		return []
	shells.silence_input()
	# One process holds both peers' sky: a snapshot the host sent before the clock was set may still
	# land on the client and turn it back, so the host sends the set clock and sets it again after.
	WeatherManager.stop()
	for pass_index: int in 2:
		WeatherManager.sky.clock.set_time(at_s, WeatherManager.sky.clock.day)
		host.session.send_sky()
		await wait_seconds(0.5)
	assert_almost_eq(WeatherManager.sky.clock.time_of_day_s, at_s, 0.01, "the clock holds")
	return [host, papo]


static func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


# The copy of the creature named `name` on `shell`'s screen, or null.
static func _copy(shell: GameShell, name: StringName) -> Creature:
	return shell.session.entities.get_node_or_null(NodePath(String(name))) as Creature


static func _sprite(creature: Creature) -> AnimatedSprite2D:
	return (creature.get_node("Look") as CreatureLook).sprite


static func _state(creature: Creature) -> StringName:
	return ApuntesKeeper.state_of(creature) if is_instance_valid(creature) else &""


static func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


# A dry cell the iguana can stand on with no dry cell east of it and a dry one west of it; (-1, -1)
# if none. Pressed from the west, it has no step left.
static func _pocket(world: CreatureWorld) -> Vector2i:
	var grid: AStarGrid2D = world.nav.dry()
	var size: Vector2i = grid.region.size
	for y: int in range(1, size.y - 1):
		for x: int in range(1, size.x - 1):
			var cell := Vector2i(x, y)
			if CreatureNav.is_open(grid, cell) and CreatureNav.is_open(grid, cell + Vector2i.LEFT) and not CreatureNav.is_open(grid, cell + Vector2i.RIGHT):
				return cell
	return Vector2i(-1, -1)


func test_the_client_draws_it_basking_on_the_side_it_faces() -> void:
	var pair := await _pair_on_the_rock(NOON_S)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var iguanas: Array[Creature] = _spawner(host).creatures(IGUANA)
	assert_between(iguanas.size(), 2, 3, "the iguanas stand on the host")
	if iguanas.is_empty():
		return
	var iguana: Creature = iguanas[0]
	var name: StringName = iguana.name
	assert_true(await shells.wait(func() -> bool: return _copy(papo, name) != null, SYNC_S), "and on Papo's screen")
	var copy := _copy(papo, name)
	if copy == null:
		return
	var drawn := func(side: float) -> bool:
		return _state(copy) == &"BASK" and is_equal_approx(copy.facing.x, side) and _sprite(copy).animation == &"bask" and _sprite(copy).flip_h == (side < 0.0)
	assert_true(await shells.wait(func() -> bool: return _state(iguana) == &"BASK", SYNC_S), "it basks at noon on the host")
	var side: float = signf(iguana.facing.x)
	assert_ne(side, 0.0, "it faces a side")
	assert_true(await shells.wait(func() -> bool: return drawn.call(side), SYNC_S), "Papo draws it basking, facing the host's side (mirrored when left)")
	# It looks round on the host (its own glances held off, so only this turn counts).
	var brain := iguana.brain as PassiveFlee
	brain._look_left_s = 60.0
	iguana.facing = Vector2(-side, 0.0)
	assert_true(await shells.wait(func() -> bool: return drawn.call(-side), SYNC_S), "it looks round, and Papo draws the other side")


func test_cornered_by_the_clients_player_it_turns_at_bay_and_bites_on_the_host() -> void:
	var pair := await _pair_on_the_rock(MORNING_S)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var spawner := _spawner(host)
	var iguanas: Array[Creature] = spawner.creatures(IGUANA)
	var pocket: Vector2i = _pocket(spawner.world)
	assert_ne(pocket, Vector2i(-1, -1), "a dry cell with water east of it")
	if iguanas.is_empty() or pocket.x < 0:
		return
	var iguana: Creature = iguanas[0]
	var name: StringName = iguana.name
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	var health: float = papo_body.meters.health
	iguana.position = IslandLayout.cell_center(pocket)
	papo_body.global_position = iguana.global_position + Vector2(-14.4, 0.0)
	assert_true(await shells.wait(func() -> bool: return _state(iguana) == &"BAY", SYNC_S), "no step left: at bay on the host")
	var copy := _copy(papo, name)
	assert_not_null(copy)
	if copy == null:
		return
	var at_bay := func() -> bool: return _state(copy) == &"BAY" and _sprite(copy).animation == &"bay" and _sprite(copy).flip_h
	assert_true(await shells.wait(at_bay, SYNC_S), "Papo sees it at bay, facing him (west, mirrored)")
	# It backed up to the water's edge; Papo steps within its reach.
	papo_body.global_position = iguana.global_position + Vector2(-14.0, 0.0)
	assert_true(await shells.wait(func() -> bool: return (iguana.brain as PassiveFlee).bites >= 1, SYNC_S), "it bites")
	assert_lte(papo_body.meters.health, health - 7.5, "8 off Papo's health on the host")
	assert_eq(papo_body.meters._last_harm, IGUANA, "the cause is the iguana")
	var mine := papo.session.body(papo_peer)
	assert_true(await shells.wait(func() -> bool: return mine.meters.health <= health - 7.5, SYNC_S), "and on his own screen")


func test_the_clients_catch_goes_through_the_host() -> void:
	var pair := await _pair_on_the_rock(NOON_S)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var iguanas: Array[Creature] = _spawner(host).creatures(IGUANA)
	if iguanas.is_empty():
		fail_test("no iguana")
		return
	var iguana: Creature = iguanas[0]
	var name: StringName = iguana.name
	assert_true(await shells.wait(func() -> bool: return _copy(papo, name) != null and _state(iguana) == &"BASK", SYNC_S), "it basks, on both")
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	_clear(papo_body)
	# Behind it at noon, within a hand's reach: the host completes Papo's held press.
	papo_body.global_position = iguana.global_position + Vector2(-signf(iguana.facing.x) * 13.0, 0.0)
	assert_eq(iguana.interactable.hold_time_for(papo_body), 1.0, "a 1 s hold by hand")
	iguana.interactable.use(papo_body)
	assert_eq(papo_body.inventory.count_id(RAW), 1, "a raw iguana into Papo's inventory, on the host")
	var mine := papo.session.body(papo_peer)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(RAW) == 1, SYNC_S), "in Papo's own inventory")
	assert_true(await shells.wait(func() -> bool: return _copy(papo, name) == null, SYNC_S), "and gone from his screen")
