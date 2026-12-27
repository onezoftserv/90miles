extends GutTest
## la-hija-del-diablo (weather-daynight "Rain with the sun out") with exactly 1 player, offline: the first drops
## of a squall fall while the noon sun still burns, and the player says so, once a run.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const TUNING: SquallPressureTuning = preload("res://resources/squall_pressure.tres")
const NOON_S: float = DayClock.MIDDAY_START_S + 30.0

var sky: WorldSky
var session: CoopSession
var forecast: SquallForecast


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	sky = WorldSky.from_catalog(GameState.content)
	sky.start_at(NOON_S, 31)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.sky = sky
	session.climate = sky.climate
	session.world_state = {"run_seed": 31}
	add_child_autofree(session)
	session.start()
	forecast = SquallForecast.new()
	forecast.set_process(false)
	add_child_autofree(forecast)
	forecast.bind(session, 1, null)


func after_each() -> void:
	NetManager.leave()


# The squall is `left_s` seconds away.
func _warned(left_s: float) -> void:
	sky.weather.apply(WeatherCycle.DEFAULT_ID, 0.0, &"squall", left_s)
	sky.advance(0.01)
	forecast.step()


func _said() -> String:
	var bubble := session.body(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble.text if bubble != null else ""


func test_solo_the_first_drops_at_noon_get_their_line_once() -> void:
	assert_true(sky.climate.midday, "noon")
	_warned(40.0)
	assert_false(StormRamp.first_drops(sky.weather), "clouds, and no drop yet")
	assert_eq(_said(), "")
	_warned(29.0)
	assert_true(StormRamp.first_drops(sky.weather), "it drizzles")
	assert_true(sky.climate.direct_sun, "and the sun is out")
	assert_has(Array(TUNING.sunshower_es), _said())
	CoopSession.fall_silent(session.body(1))
	forecast.step()
	assert_eq(_said(), "", "once a run")


func test_solo_nothing_is_said_of_the_sun_in_the_shade_or_late_in_the_day() -> void:
	sky.start_at(DayClock.MIDDAY_END_S + 5.0, 31)
	assert_false(sky.climate.midday)
	_warned(20.0)
	assert_eq(_said(), "", "the noon is over")
	sky.start_at(NOON_S, 31)
	var roof := GridTerrain.new()
	roof.shaded[session.body(1).cell()] = true
	session.body(1).terrain = roof
	_warned(20.0)
	assert_eq(_said(), "", "in the shade")


# la-ultima-lectura: a norte's grey sky leaves its light to burn, and nobody sees a sun in it.
func test_solo_nobody_sees_the_sun_under_a_norte() -> void:
	sky.set_norte(NorteTuning.standard().cloud_from_level)
	_warned(20.0)
	assert_true(sky.climate.midday and StormRamp.first_drops(sky.weather))
	assert_eq(_said(), "")
	sky.set_norte(0)
	_warned(20.0)
	assert_has(Array(TUNING.sunshower_es), _said(), "and it was not spent")


func test_nobody_is_sent_to_a_shade_there_may_not_be() -> void:
	for line: String in Array(TUNING.sunshower_es) + Array(TUNING.sunshower_en):
		assert_false(line.contains("sombra") or line.contains("shade"), "said on a deck too: %s" % line)


# ni-los-cangrejos: under the green sky of a hurricane nobody has the sun to laugh at, and what matters then is a roof.
func test_solo_the_first_drops_of_a_hurricane_are_not_told_as_rain_with_sun() -> void:
	sky.weather.apply(WeatherCycle.DEFAULT_ID, 0.0, &"huracan", 8.0)
	sky.advance(0.01)
	assert_true(sky.climate.midday, "noon")
	assert_true(StormRamp.first_drops(sky.weather), "it drizzles")
	forecast.step()
	assert_eq(_said(), "")
	_warned(29.0)
	assert_has(Array(TUNING.sunshower_es), _said(), "the next squall still gets its line")


func test_the_drops_that_are_drawn_are_the_ones_it_speaks_of() -> void:
	var storm := StormOverlay.new()
	storm.sky = sky
	storm.shelter_override = 0
	add_child_autofree(storm)
	storm.set_process(false)
	for left_s: float in [59.0, 45.0, 31.0, 29.0, 14.0, 1.0]:
		_warned(left_s)
		storm.step(0.1)
		assert_eq(storm.rain_alpha() > 0.0, StormRamp.first_drops(sky.weather), "%d s before" % roundi(left_s))


func test_the_lines_are_short_and_in_both_languages() -> void:
	assert_gte(TUNING.sunshower_es.size(), 4)
	assert_eq(TUNING.sunshower_es.size(), TUNING.sunshower_en.size())
	for line: String in Array(TUNING.sunshower_es) + Array(TUNING.sunshower_en):
		assert_lte(line.length(), 85, line)
