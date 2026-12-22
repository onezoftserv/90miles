extends GutTest
## fishing-boat (escape-routes "Signal a fishing boat"), with exactly 1 player, offline (no hosting, no
## port, no second peer): the boat's lamp shows off the beach in the first hour of the night and the
## last before dawn; a lone player with a fire lit beside them hails it; it may not stop (one answer
## an hour, nothing spent); a patrol whose light is on the hail sees it; a boat that stops carries the
## player to the next island. A test copy of the sandbar offers the route; the reef chain rolls it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const COPY_ID: StringName = &"test_sandbar_fishing_boat"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## Seconds since dawn: 20:15 (the first hour of the night), 23:00, 05:15 (the last before dawn).
const AFTER_DUSK_S: float = 427.0
const LATE_S: float = 510.0
const BEFORE_DAWN_S: float = 697.0
## 12:10 and 13:10.
const NOON_S: float = 185.0
const AFTER_NOON_S: float = 215.0

var settings_path: String = UserTmp.path("test_fishing_boat_route_solo_settings.cfg")
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var started: Array = []
var passed: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(AFTER_DUSK_S)
	started.clear()
	passed.clear()


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"fishing_boat"] as Array[StringName]
	return copy


func _run() -> PlayerBody:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = _copy()
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	_listen(session.get_node("Routes") as IslandRoutes)
	var body := session.body(1)
	body.player_input.enabled = false
	return body


func _listen(on: IslandRoutes) -> void:
	routes = on
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	routes.carrier_passed.connect(func(id: StringName, peer: int) -> void: passed.append([id, peer]))


func _boat() -> RouteSighting:
	return routes.sightings.get(&"fishing_boat") as RouteSighting


func _at(seconds: float, day: int = 1) -> void:
	WeatherManager.sky.clock.set_time(seconds, day)
	WeatherManager.sky.advance(0.001)


# The offered route as a copy whose carrier stops with `chance` (the roll itself is tested apart).
func _force(chance: float) -> void:
	for i: int in routes.offered.size():
		if routes.offered[i].id == &"fishing_boat":
			var copy := routes.offered[i].duplicate() as RouteData
			copy.success_chance = chance
			routes.offered[i] = copy


# A real camp fire, lit, one tile beside `at`, in `in_session`.
func _light_fire(in_session: CoopSession, at: Vector2) -> Node2D:
	var fire := FIRE_SCENE.instantiate() as Node2D
	fire.position = at + Vector2(PlayerBody.TILE_SIZE, 0.0)
	in_session.add_child(fire)
	fire.call(&"light")
	return fire


func test_the_route_loads_from_data() -> void:
	var route := GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData
	assert_not_null(route)
	assert_eq(route.starter_kind, RouteData.StarterKind.SIGHTING)
	assert_eq(route.capacity_mode, RouteData.CapacityMode.ALL)
	assert_eq(route.vessel, DataEnums.Vessel.BOAT)
	assert_false(route.riders_swim)
	assert_false(route.vessel_kept_on_arrival, "a borrowed boat")
	assert_true(route.seen_at_launch, "a patrol in view sees the hail")
	assert_gt(route.success_chance, 0.0)
	assert_lt(route.success_chance, 1.0, "the boat may not stop")
	assert_false(route.name_es.is_empty())
	assert_false(route.name_en.is_empty())
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_reef_chain_rolls_the_boat_and_keeps_the_raft() -> void:
	var rows: Array[StringName] = []
	for row: ChainRouteEntryData in ReefSamples.chain().routes:
		rows.append(row.route_id)
		if row.route_id == &"fishing_boat":
			assert_false(row.guaranteed, "a rolled route, never the guarantee")
	assert_true(rows.has(&"fishing_boat"))
	var rolled: int = 0
	for run_seed: int in range(1, 21):
		var ids: Array[StringName] = ReefSamples.island(run_seed).layout.route_ids
		assert_true(ids.has(&"raft"), "seed %d keeps the raft" % run_seed)
		if ids.has(&"fishing_boat"):
			rolled += 1
	assert_gt(rolled, 0, "some of the first 20 reefs roll the boat")


func test_the_boat_shows_only_in_its_three_hours() -> void:
	_run()
	var boat := _boat()
	assert_not_null(boat, "placed with the island")
	if boat == null:
		return
	boat._process(0.0)
	assert_true(boat.shown() and boat.enabled, "20:15")
	_at(LATE_S)
	boat._process(0.0)
	assert_false(boat.shown() or boat.enabled, "23:00")
	_at(BEFORE_DAWN_S)
	boat._process(0.0)
	assert_true(boat.shown(), "05:15")
	_at(100.0, 2)
	boat._process(0.0)
	assert_false(boat.shown(), "09:20")
	_at(NOON_S, 2)
	boat._process(0.0)
	assert_true(boat.shown() and boat.enabled, "12:10")
	_at(AFTER_NOON_S, 2)
	boat._process(0.0)
	assert_false(boat.shown(), "13:10")


func test_solo_needs_a_fire_beside_them() -> void:
	var body := _run()
	var boat := _boat()
	body.global_position = boat.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(&"fishing_boat"), "seen in its hour")
	_force(1.0)
	boat.interacted.emit(body)
	assert_eq(started.size(), 0, "no fire, no signal")
	assert_eq(passed.size(), 0, "not even asked")
	_light_fire(session, body.global_position)
	boat.interacted.emit(body)
	assert_eq(started.size(), 1)
	assert_eq(started[0][0], &"fishing_boat")
	assert_eq(started[0][1], [1])
	assert_true(routes.has_left(1))


func test_a_boat_that_does_not_stop_is_not_asked_again_that_hour() -> void:
	var body := _run()
	var boat := _boat()
	body.global_position = boat.global_position
	routes.discover_check()
	_light_fire(session, body.global_position)
	_force(0.0)
	boat.interacted.emit(body)
	assert_eq(passed, [[&"fishing_boat", 1]], "it went past")
	assert_eq(started.size(), 0)
	assert_false(routes.has_left(1), "still on the island")
	# Asked again in the same hour, even a boat that nearly always stops goes past.
	_force(0.9999)
	boat.interacted.emit(body)
	assert_eq(passed.size(), 2, "the same hour gets the same answer")
	assert_eq(started.size(), 0)
	_force(1.0)
	_at(BEFORE_DAWN_S)
	boat.interacted.emit(body)
	assert_eq(started.size(), 1, "the boat before dawn stops")


func test_the_roll_is_fixed_per_hour_and_near_its_chance() -> void:
	var route := GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData
	var stops: int = 0
	for key: int in 400:
		var first: bool = IslandRoutes.carrier_stops(route, 7, key)
		assert_eq(IslandRoutes.carrier_stops(route, 7, key), first, "hour %d answers the same twice" % key)
		if first:
			stops += 1
	assert_between(stops, int(400 * (route.success_chance - 0.1)), int(400 * (route.success_chance + 0.1)))


func test_solo_hailed_in_a_patrol_light_is_seen() -> void:
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	var shell := await _shell()
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_not_null(spawner)
	if spawner == null or spawner.creatures(&"patrol_boat").is_empty():
		fail_test("the copy keeps the sandbar's patrol boat")
		return
	var patrol := spawner.creatures(&"patrol_boat")[0]
	var brain := patrol.brain as PatrolRoute
	brain.set_clock(patrol.data.patrol.horizon_warning_s + 10.0)
	patrol.advance(0.0)
	var seen: Array = []
	routes.launch_seen.connect(func(id: StringName, peer: int) -> void: seen.append([id, peer]))
	var body := shell.session.body(1)
	var boat := _boat()
	body.global_position = boat.global_position
	routes.discover_check()
	_light_fire(shell.session, body.global_position)
	_force(1.0)
	# The cone put on the player: the patrol 4 tiles south, its beam pointing north.
	patrol.position = body.global_position + Vector2(0.0, 4.0 * 16.0)
	patrol.beam = -90.0
	patrol.light_on = true
	boat.interacted.emit(body)
	assert_eq(seen, [], "primera-hora: the first hail in the light is only a warning")
	boat.interacted.emit(body)
	assert_eq(seen, [[&"fishing_boat", 1]], "seen in the light")
	assert_false(routes.has_left(1))


func test_solo_signals_the_boat_to_the_next_island() -> void:
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	var shell := await _shell()
	var body := shell.session.body(1)
	var boat := _boat()
	assert_not_null(boat)
	if boat == null:
		return
	body.global_position = boat.global_position
	routes.discover_check()
	_light_fire(shell.session, body.global_position)
	_force(1.0)
	boat.use(body)
	assert_true(routes.has_left(1), "aboard the fishing boat")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, &"fishing_boat")
	assert_eq(crossing.integrity.value, 200.0, "the boat's own hull")
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone player lands")
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_false(shell.session.body(1).left_island)
	assert_null(shell.session.get_node_or_null("Raft"), "the borrowed boat is not beached")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# The real shell, solo, moved to the test copy at 20:15 with the weather held.
func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.travel_to(String(COPY_ID), 1, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, COPY_ID)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.stop()
	WeatherManager.sky.start_at(AFTER_DUSK_S)
	var spawner := shell.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	if spawner != null:
		spawner.apply_phase(WeatherManager.phase())
	_listen(shell.session.get_node("Routes") as IslandRoutes)
	return shell


func _in_hand(body: PlayerBody, item_id: StringName) -> void:
	body.inventory.add(item_id, 1)
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			body.held_slot = i


# que-te-vean: at noon a mirror and a clear sky do the fire's work, and the prompt says what is missing.
func test_solo_flashes_the_boat_at_noon_with_a_mirror() -> void:
	var body := _run()
	_at(NOON_S)
	WeatherManager.sky.weather.rolls_enabled = false
	var boat := _boat()
	body.global_position = boat.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(&"fishing_boat"), "seen at noon")
	_force(1.0)
	var why: Dictionary = RouteRefusal.of_conditions(boat.route.requirements, body)
	assert_eq(why["key"], RouteRefusal.ITEM, "by day it asks for the mirror, not a fire")
	assert_eq(RouteRefusal.line(why["key"], why["ref"], why["amount"], HudText.load_default(), "es"), "Te falta: espejo.")
	_light_fire(session, body.global_position)
	boat.interacted.emit(body)
	assert_eq(started.size(), 0, "a fire is not seen by day")
	body.inventory.add(&"mirror", 1)
	boat.interacted.emit(body)
	assert_eq(started, [[&"fishing_boat", [1]]], "the flash is seen")


func test_the_mirror_is_no_signal_at_night() -> void:
	var body := _run()
	var boat := _boat()
	body.global_position = boat.global_position
	routes.discover_check()
	_force(1.0)
	body.inventory.add(&"mirror", 1)
	boat.interacted.emit(body)
	assert_eq(started.size(), 0)
	assert_eq(RouteRefusal.of_conditions(boat.route.requirements, body)["key"], RouteRefusal.FIRE, "at night, the fire")


# que-te-vean: the conch horn in hand makes the boat stop for sure, and its noise is made at the hail.
func test_solo_the_horn_in_hand_stops_the_boat_and_is_heard() -> void:
	var body := _run()
	var boat := _boat()
	body.global_position = boat.global_position
	routes.discover_check()
	_light_fire(session, body.global_position)
	_force(0.0)
	body.inventory.add(&"conch_horn", 1)
	body.held_slot = -1
	assert_false(IslandRoutes.stops_for_sure(boat.route, body), "in the bag it calls nobody")
	_in_hand(body, &"conch_horn")
	var noises: Array[StringName] = []
	session.events.noise_made.connect(func(_at_point: Vector2, _radius: float, source: StringName) -> void: noises.append(source))
	boat.interacted.emit(body)
	assert_eq(passed, [], "it does not go past")
	assert_eq(started.size(), 1, "it stops for sure")
	assert_eq(noises.count(&"conch_horn"), 1, "blown once, for whoever is near")
