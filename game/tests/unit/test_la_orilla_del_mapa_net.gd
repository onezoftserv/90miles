extends GutTest
## la-orilla-del-mapa over ENet on localhost with two real shells (player-movement "The edge of the map"):
## the client's player swims at the side of the map; the host and the client's own prediction stop them at
## the same place, in the client's picture, so no correction pulls at them there.

const LAND_S: float = 30.0
const HALF_TILE_PX: float = 8.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func test_the_client_stops_at_the_edge_on_both_screens() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 1)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	WeatherManager.stop()
	shells.silence_input()
	var id: int = shells.peer_id(papo)
	var on_host := host.session.body(id)
	var own := papo.session.body(id)
	var west: float = float(host.island.bounds.position.x)
	assert_eq(own.room, on_host.room, "the same room on both peers")
	on_host.global_position = Vector2(west + 30.0, Rect2(host.island.bounds).get_center().y)
	assert_true(await shells.wait(func() -> bool: return own.global_position.x < west + 40.0, LAND_S), "Papo is by the west side")
	own.intent = MoveIntent.create(Vector2.LEFT, false, false, false)
	assert_true(await shells.wait(func() -> bool: return is_equal_approx(on_host.global_position.x, west + HALF_TILE_PX), LAND_S), "the host holds them at the edge")
	for i: int in 30:
		await get_tree().physics_frame
		assert_almost_eq(on_host.global_position.x, west + HALF_TILE_PX, 0.01)
		assert_almost_eq(own.global_position.x, west + HALF_TILE_PX, 0.5)
	assert_gte(own.global_position.x, float(own.camera.limit_left), "in Papo's picture")
