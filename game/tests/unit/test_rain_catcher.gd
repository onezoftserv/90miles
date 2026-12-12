extends GutTest
## crafting-inventory "Water structures": a rain catcher fills one rain cup for every 30 s of
## continuous rain, up to 3 (agua-dulce: the whole squall, not once per squall), and holds them until
## a player takes them.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const CATCHER_SCENE: PackedScene = preload("res://scenes/structures/rain_catcher.tscn")

var catcher: RainCatcher


func before_each() -> void:
	catcher = CATCHER_SCENE.instantiate() as RainCatcher
	catcher.climate = ClimateState.new()
	add_child_autofree(catcher)


func test_a_rain_cup_fills_during_a_squall() -> void:
	catcher.climate.weather_id = &"squall"
	catcher.advance(29.9)
	assert_eq(catcher.cups, 0)
	catcher.advance(0.2)
	assert_eq(catcher.cups, 1)


## agua-dulce, "A whole squall fills three": 1 at 30 s, 2 at 60 s, 3 at 90 s, still 3 at 120 s.
func test_a_whole_squall_fills_three() -> void:
	catcher.climate.weather_id = &"squall"
	var held: Array[int] = []
	for step: int in 4:
		for second: int in 30:
			catcher.advance(1.0)
		held.append(catcher.cups)
	assert_eq(held, [1, 2, 3, 3] as Array[int], "a cup per 30 s of rain, three at most")


## agua-dulce, "Taking cups makes room": a solo player empties a full catcher in the rain and it
## counts again from nothing.
func test_taking_cups_makes_room() -> void:
	NetManager.start_solo()
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	catcher.climate.weather_id = &"squall"
	catcher.advance(95.0)
	assert_eq(catcher.cups, 3)
	catcher.advance(20.0)
	catcher.interactable.use(body)
	assert_eq(body.inventory.count_id(&"rain_cup"), 3)
	assert_eq(catcher.cups, 0)
	catcher.advance(29.0)
	assert_eq(catcher.cups, 0, "the rain while it was full did not count")
	catcher.advance(1.5)
	assert_eq(catcher.cups, 1)


func test_no_rain_no_cup() -> void:
	catcher.climate.weather_id = &"calm"
	catcher.advance(300.0)
	assert_eq(catcher.cups, 0)


func test_a_new_squall_fills_it_again() -> void:
	catcher.climate.weather_id = &"squall"
	catcher.advance(31.0)
	catcher.climate.weather_id = &"calm"
	catcher.advance(1.0)
	catcher.climate.weather_id = &"squall"
	catcher.advance(31.0)
	assert_eq(catcher.cups, 2, "the cup of the first squall waits; the second adds one")


func test_rain_that_stops_early_restarts_the_count() -> void:
	catcher.climate.weather_id = &"squall"
	catcher.advance(20.0)
	catcher.climate.weather_id = &"calm"
	catcher.advance(1.0)
	catcher.climate.weather_id = &"squall"
	catcher.advance(20.0)
	assert_eq(catcher.cups, 0, "30 s of continuous rain")


func test_a_solo_player_takes_the_cup() -> void:
	NetManager.start_solo()
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	catcher.climate.weather_id = &"squall"
	catcher.advance(30.0)
	catcher.interactable.use(body)
	assert_eq(body.inventory.count_id(&"rain_cup"), 1)
	assert_eq(catcher.cups, 0)
