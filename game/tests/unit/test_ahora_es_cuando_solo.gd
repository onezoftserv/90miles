extends GutTest
## ahora-es-cuando (weather-daynight "What the weather is good for") with exactly 1 player, offline, on the
## coast cay: a squall that starts is said by what the island has (a fire that will not last, a patrol in
## port, a raft to leave on), a breeze is said to whoever has a sail where it opens a way out (the coast
## cay offers no sailing route, so there nobody hurries; lo-que-dice-la-mar), and at sea the
## player says neither, because the crossing shouts its own weather.

const LIST_SCENES: GDScript = preload("res://tests/unit/test_raft_list.gd")

var island: SandbarIsland
var session: CoopSession
var watch: WeatherWatch


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.weather.start_weather(&"calm")
	island = LIST_SCENES.ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = LIST_SCENES.COAST_CAY
	add_child_autofree(island)
	session = LIST_SCENES.SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	session.body(1).player_input.enabled = false
	watch = WeatherWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(session, 1, null)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _weather(id: StringName) -> WeatherData:
	return GameState.content.get_entry(&"weather", id) as WeatherData


# What the player says as `id` starts, after a calm.
func _said_at(id: StringName) -> String:
	AlbumRig.free_bubble_in(session)
	WeatherManager.sky.weather.start_weather(&"calm")
	watch.step()
	watch.last_line = ""
	WeatherManager.sky.weather.start_weather(id)
	watch.step()
	return watch.last_line


func _add_patrol() -> void:
	var boat := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	boat.set_physics_process(false)
	session.entities.add_child(boat)


func test_solo_a_squall_says_what_it_is_good_for_here() -> void:
	var squall := _weather(&"squall")
	assert_eq(_said_at(&"squall"), squall.ashore_line[0], "no patrol, no raft: the fire")
	_add_patrol()
	assert_eq(_said_at(&"squall"), squall.guard_away_line[0], "the patrol is in port")
	island.beach_raft(48.0)
	assert_eq(_said_at(&"squall"), squall.launch_line[0], "and there is a raft to leave on")
	watch.last_line = ""
	watch.step()
	assert_eq(watch.last_line, "", "once a squall")


## lo-dicho-dicho: a raft under 30 is refused its launch, so nobody says to leave on it.
func test_solo_nobody_says_to_leave_on_a_raft_that_is_refused() -> void:
	_add_patrol()
	island.beach_raft(18.0)
	var raft := session.get_node("Raft") as Raft
	assert_true(raft.wont_sail())
	assert_eq(watch.field_for(_weather(&"squall")), &"guard_away_line")
	raft.integrity = 30.0
	assert_false(raft.wont_sail())
	assert_eq(watch.field_for(_weather(&"squall")), &"launch_line", "one that leaves with a warning may")


func test_solo_a_breeze_is_said_only_to_a_sail() -> void:
	assert_eq(_said_at(&"brisa"), "", "no raft")
	island.beach_raft(48.0)
	assert_eq(_said_at(&"brisa"), "", "no sail")
	var raft := session.get_node("Raft") as Raft
	raft.fittings.append(&"raft_vela")
	var routes := session.get_node(^"Routes") as IslandRoutes
	for route: RouteData in routes.offered:
		assert_ne(route.id, &"tarp_sail", "the coast cay offers no way out under sail")
	assert_eq(_said_at(&"brisa"), "", "the breeze changes nothing for the sail here: no hurry")
	routes.offered.append(GameState.content.get_entry(&"routes", &"tabla") as RouteData)
	assert_eq(_said_at(&"brisa"), "", "a surfboard's route is not the raft's sail")
	routes.offered.append(GameState.content.get_entry(&"routes", &"tarp_sail") as RouteData)
	assert_eq(_said_at(&"brisa"), _weather(&"brisa").sail_line[0], "where the raft's sail has its route: now")
	_add_patrol()
	assert_eq(_said_at(&"brisa"), "", "by day the patrol sees every launch: no advice to leave")


func test_solo_at_sea_the_crossing_speaks_instead() -> void:
	session.body(1).left_island = true
	assert_eq(_said_at(&"squall"), "")
	assert_eq(_said_at(&"neblina"), _weather(&"neblina").start_line[0], "the fog is said anywhere")


func test_every_line_is_a_pair_that_a_bubble_holds() -> void:
	for id: StringName in GameState.content.list_ids(&"weather"):
		var weather := _weather(id)
		for line: PackedStringArray in [weather.start_line, weather.ashore_line, weather.guard_away_line, weather.guard_ashore_line, weather.launch_line, weather.sail_line, weather.clouded_line]:
			if line.is_empty():
				continue
			assert_eq(line.size(), 2, "%s: Spanish then English" % id)
			for words: String in line:
				assert_between(words.length(), 1, 95, "%s: %s" % [id, words])
