extends GutTest
## bajo-el-agua-no-hay-sol (survival-meters "No sun under a closed sky"): a squall at noon used to give
## sunstroke in the rain. With exactly 1 player, offline, on the session's own sky.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOON_S: float = 180.0
const STEP_S: float = 0.5

var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(NOON_S)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = WeatherManager.sky.climate
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)


func after_each() -> void:
	WeatherManager.sky.weather.start_weather(&"calm")
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()


func _weather(id: StringName) -> void:
	WeatherManager.sky.weather.start_weather(id)


func _let_pass(seconds: float) -> void:
	for step: int in roundi(seconds / STEP_S):
		body._tick_meters(STEP_S)


func test_solo_only_a_sky_with_sun_puts_anyone_in_the_sun() -> void:
	for id: StringName in [&"calm", &"brisa", &"caloron"]:
		_weather(id)
		assert_true(body._meter_context().in_direct_sun(), "%s: the sun is out" % id)
	for id: StringName in [&"squall", &"neblina", &"huracan"]:
		_weather(id)
		assert_false(body._meter_context().in_direct_sun(), "%s: no sun" % id)
		assert_true(body._meter_context().midday, "at noon all the same")


func test_solo_a_noon_squall_cools_and_the_sun_after_it_heats_again() -> void:
	_weather(&"squall")
	body.meters.heat = 90.0
	body.meters.thirst = 80.0
	_let_pass(20.0)
	assert_lt(body.meters.heat, 80.0, "the rain cools")
	assert_false(body.meters.sunstroke)
	assert_false(body.meters.has_status(DataEnums.Status.SUNBURN))
	assert_almost_eq(body.meters.thirst, 80.0 - body.meters.tuning.thirst_per_s * body.meters.tuning.thirst_lone_factor * 20.0, 0.05, "and thirst runs as at rest")
	var cooled: float = body.meters.heat
	_weather(&"brisa")
	_let_pass(10.0)
	assert_gt(body.meters.heat, cooled, "the sun is back")


func test_solo_nobody_burns_in_the_rain() -> void:
	_weather(&"squall")
	body.meters.heat = 100.0
	_let_pass(1.0)
	assert_false(body.meters.has_status(DataEnums.Status.SUNBURN), "sunstruck before it rained, but not burnt by it")
