extends GutTest
## cocos-al-viento over ENet on localhost (NetHarness), a host and one client: the host's drop
## reaches the client as a shadow, the client lays nothing and takes no coconut from its palm by
## itself, and a client cannot shake a palm.

const PALM_SCENE: PackedScene = preload("res://scenes/levels/palm.tscn")
const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(56.0, 56.0), Vector2(72.0, 56.0), Vector2(88.0, 56.0)]
const PALM_CELL: Vector2i = Vector2i(3, 2)
const TIMEOUT_S: float = 5.0

var net: NetHarness
var tuning: CocoDropTuning = CocoDropTuning.standard()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


# A beach of 8×6 cells with one palm of 2 coconuts and its keeper, at the same path on each peer.
func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var grid := GridTerrain.new()
	grid.fill_rect(Rect2i(0, 0, 8, 6), DataEnums.Terrain.BEACH)
	var palm := PALM_SCENE.instantiate() as Palm
	palm.name = "Palm0"
	palm.coconuts = 2
	palm.position = IslandLayout.cell_center(PALM_CELL)
	session.add_child(palm)
	var keeper := CocoDrops.furnish(session, [palm] as Array[Palm], [PALM_CELL] as Array[Vector2i], grid, 1)
	keeper.set_physics_process(false)
	keeper.gust_override = 0
	keeper.seeded = true


func _keeper(session: CoopSession) -> CocoDrops:
	return session.get_node(NodePath(CocoDrops.NAME)) as CocoDrops


func test_the_hosts_drop_reaches_the_client_as_a_shadow_and_the_client_lays_nothing() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var on_host := _keeper(host)
	var on_client := _keeper(client)
	assert_eq(on_client.shake(), -1, "a client shakes nothing")
	assert_eq(on_client.falling().size(), 0)
	assert_eq(on_host.shake(), 0, "the host shakes the palm")
	assert_eq(on_host.sent_count, 1, "one message to the one client")
	assert_true(await wait_until(func() -> bool: return on_client.falling().size() == 1, TIMEOUT_S), "the shadow reaches the client")
	assert_eq(on_client.falling()[0][1], on_host.falling()[0][1], "where the host said")
	# The client counts its copy down and draws; it never lays or takes anything.
	on_client._count_down(tuning.warn_s + 0.1)
	assert_eq(on_client.falling().size(), 0)
	assert_eq(client.pickups.get_child_count(), 0, "the client laid nothing")
	assert_eq((client.get_node(^"Palm0") as Palm).coconuts, 2, "and took nothing from its palm")
	on_host.step(tuning.warn_s + 0.1)
	assert_eq((host.get_node(^"Palm0") as Palm).coconuts, 1, "the host's palm gave one")
	assert_eq(host.pickups.get_child_count(), 1, "the host laid the pick-up")
	assert_true(await wait_until(func() -> bool: return client.pickups.get_child_count() == 1, TIMEOUT_S), "which the spawner shows the client")
