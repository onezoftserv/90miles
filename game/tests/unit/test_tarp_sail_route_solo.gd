extends GutTest
## tarp-sail (escape-routes "Tarp sail"; crossing "Steering and current"), with exactly 1 player,
## offline (no hosting, no port, no second peer): the squall leaves the trade wind (la brisa) behind;
## a raft fitted with the vela de lona launched while it blows sails the tarp_sail route: shorter, but
## the wind pushes it east, a quarter as hard while someone aboard steers, not at all with a navigator
## aboard, three times as hard when a squall catches the sail still set; drift to the route's line
## carries the raft past the island (lost, the riders spent). A launch in any other wind is the raft.
## A test copy of the sandbar offers the route (the real sandbar's routes are pinned elsewhere); the
## reef chain rolls it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_tarp_sail"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const VELA: StringName = &"raft_vela"
const K := CrossingBeat.Kind
const NIGHT_S: float = DayClock.NIGHT_START_S + 10.0

var settings_path: String = UserTmp.path("test_tarp_sail_route_solo_settings.cfg")
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var started: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
	started.clear()


func after_each() -> void:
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
	copy.route_ids = [&"raft", &"tarp_sail"] as Array[StringName]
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
	routes = session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	var body := session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return body


func _fit(ids: Array) -> Array[StringName]:
	var fitted: Array[StringName] = []
	fitted.assign(ids)
	return fitted


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


func test_the_route_loads_from_data() -> void:
	var route := _route(&"tarp_sail")
	assert_not_null(route)
	assert_eq(route.starter_kind, RouteData.StarterKind.BUILD_SITE)
	assert_eq(route.starter_id, &"raft", "launched from the raft itself")
	assert_eq(route.vessel, DataEnums.Vessel.RAFT)
	assert_true(route.vessel_kept_on_arrival, "the raft is beached")
	assert_gt(route.current_tiles_per_s, 0.0, "the trade wind pushes east")
	assert_lt(route.duration_s.y, _route(&"raft").duration_s.x + 1.0, "shorter than the raft")
	assert_eq(_route(&"raft").current_tiles_per_s, 0.0, "the coast raft never drifts")
	var brisa := GameState.content.get_entry(&"weather", &"brisa") as WeatherData
	assert_not_null(brisa)
	assert_true(brisa.sails_work)
	# Re-pinned 2026-12-12 (el-alisio): this pinned a trade wind that only a squall left behind. It is
	# now in the phase roll too, weighted to the reef's and the coast cay's mornings (test_el_alisio.gd).
	assert_eq(brisa.trigger, WeatherData.Trigger.PHASE_ROLL, "rolled on some mornings, by chain")
	assert_eq(brisa.roll_weight, 0.0, "never on a chain that does not name it")
	assert_eq((GameState.content.get_entry(&"weather", &"squall") as WeatherData).followed_by_weather_id, &"brisa")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_reef_chain_rolls_the_sail_and_keeps_the_raft() -> void:
	var rows: Array[StringName] = []
	for row: ChainRouteEntryData in ReefSamples.chain().routes:
		rows.append(row.route_id)
		if row.route_id == &"tarp_sail":
			assert_false(row.guaranteed, "a rolled route, never the guarantee")
	assert_true(rows.has(&"tarp_sail"))
	var rolled: int = 0
	for run_seed: int in range(1, 31):
		var ids: Array[StringName] = ReefSamples.island(run_seed).layout.route_ids
		assert_true(ids.has(&"raft"), "seed %d keeps the raft" % run_seed)
		if ids.has(&"tarp_sail"):
			rolled += 1
	assert_gt(rolled, 0, "some of the first 30 reefs roll the sail")


func test_found_when_the_trade_wind_blows() -> void:
	_run()
	routes.discover_check()
	assert_false(routes.is_discovered(&"tarp_sail"), "calm: nobody thinks of it")
	WeatherManager.sky.weather.start_weather(&"brisa")
	routes.discover_check()
	assert_true(routes.is_discovered(&"tarp_sail"), "the trade wind is felt")


func test_solo_launch_sails_only_with_the_sail_and_the_trade_wind() -> void:
	var body := _run()
	island.beach_raft(100.0)
	var raft := session.get_node("Raft") as Raft
	body.global_position = raft.global_position
	WeatherManager.sky.weather.start_weather(&"brisa")
	routes.discover_check()
	assert_eq(routes.launch_route(_route(&"raft"), body).id, &"raft", "no sail: the raft")
	island.refit_raft(_fit([VELA]))
	assert_eq(routes.launch_route(_route(&"raft"), body).id, &"tarp_sail", "sail and trade wind")
	WeatherManager.sky.weather.start_weather(&"calm")
	assert_eq(routes.launch_route(_route(&"raft"), body).id, &"raft", "calm: the raft")
	WeatherManager.sky.weather.start_weather(&"brisa")
	assert_true(routes.start_for(1, &"raft"), "the raft's own launch")
	assert_eq(started.size(), 1)
	assert_eq(started[0][0], &"tarp_sail")
	assert_eq(started[0][1], [1], "one rider is a full raft")
	assert_eq(routes.departure_fittings.get(&"tarp_sail", []), [VELA], "the sail leaves with the raft")
	await wait_process_frames(1)
	assert_null(session.get_node_or_null("Raft"), "the raft left")
	assert_not_null(session.get_node_or_null("RaftSite"), "a fresh site for whoever stays")


func test_steering_cuts_the_push_and_a_navigator_cancels_it() -> void:
	var crossing := CrossingRig.make(self, &"tarp_sail", 1, 100.0, 60.0)
	CrossingRig.run(crossing, 10.0)
	assert_almost_eq(crossing.drift.offset_tiles, 2.5, 0.05, "aboard: a quarter of 1 tile/s")
	var body := crossing.body_of(1)
	body.inventory.add(&"compass", 1)
	body.inventory.add(&"charts", 1)
	CrossingRig.run(crossing, 10.0)
	assert_almost_eq(crossing.drift.offset_tiles, 2.5, 0.05, "compass and charts: no drift")
	body.inventory.remove_id(&"charts", 1)
	body.inventory.add(&"mapa_sin_norte", 1)
	body.inventory.add(&"brujula_rota", 1)
	CrossingRig.run(crossing, 4.0)
	assert_almost_eq(crossing.drift.offset_tiles, 3.5, 0.05, "the secret map never counts as charts")
	crossing.throw_in(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	CrossingRig.run(crossing, 5.0)
	assert_almost_eq(crossing.drift.offset_tiles, 8.5, 0.05, "nobody aboard: the whole push")
	assert_almost_eq(float(crossing.play_state().get("drift")), crossing.drift.offset_tiles, 0.001, "sent in the play state")


func test_a_squall_catching_the_set_sail_throws_it_east_until_furled() -> void:
	var beats: Array[RefCounted] = [CrossingRig.beat(5.0, K.SQUALL_WARN), CrossingRig.beat(30.0, K.SQUALL)]
	var crossing := CrossingRig.make(self, &"tarp_sail", 1, 100.0, 90.0, beats, _fit([VELA]))
	crossing.body_of(1).inventory.add(&"compass", 1)
	crossing.body_of(1).inventory.add(&"charts", 1)
	CrossingRig.run(crossing, 3.5)
	assert_almost_eq(crossing.drift.offset_tiles, 0.0, 0.01, "a navigator aboard: no drift in the trade wind")
	CrossingRig.run(crossing, 2.5)
	var warned: float = crossing.drift.offset_tiles
	CrossingRig.run(crossing, 5.0)
	assert_almost_eq(crossing.drift.offset_tiles - warned, 15.0, 0.05, "the wrong wind: 3 tiles/s, no navigator holds it")
	crossing.sail.toggle(crossing)
	assert_eq(crossing.sail.state, CrossingSail.State.FURLED)
	var furled: float = crossing.drift.offset_tiles
	CrossingRig.run(crossing, 5.0)
	assert_almost_eq(crossing.drift.offset_tiles, furled, 0.01, "furled: the navigator holds the course again")


func test_drift_to_the_line_carries_the_raft_past_the_island() -> void:
	var crossing := CrossingRig.make(self, &"tarp_sail", 1, 100.0, 10.0)
	crossing.route.current_tiles_per_s = 20.0
	CrossingRig.run(crossing, 9.9)
	assert_eq(crossing.drift.offset_tiles, 40.0, "never past the line")
	var energy: float = crossing.body_of(1).meters.energy
	CrossingRig.run(crossing, 0.2)
	assert_true(crossing.finished)
	assert_eq(crossing.result.drift_offset_tiles, 40.0)
	assert_true(CrossingDrift.result_overshot(crossing.result, crossing.route))
	assert_almost_eq(crossing.body_of(1).meters.energy, energy - DriftTuning.standard().overshoot_energy, 1.0, "ashore spent")
	var coast := CrossingRig.make(self, &"raft", 1, 100.0, 10.0)
	coast.throw_in(1)
	CrossingRig.run(coast, 10.1)
	assert_eq(coast.result.drift_offset_tiles, 0.0, "the coast raft records no drift")


func test_solo_sails_under_the_trade_wind_to_the_next_island() -> void:
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.travel_to(String(COPY_ID), 1, "", {1: ARRIVAL}, 100.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, COPY_ID)
	WeatherManager.sky.start_at(NIGHT_S)
	shell.island.refit_raft(_fit([VELA]))
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "the raft lies on its site")
	if raft == null:
		return
	assert_eq(raft.fittings, _fit([VELA]))
	var body := shell.session.body(1)
	body.global_position = raft.global_position
	WeatherManager.sky.weather.start_weather(&"brisa")
	var trip := shell.session.get_node("Routes") as IslandRoutes
	trip.discover_check()
	assert_true(trip.is_discovered(&"tarp_sail"))
	raft.interactable.interacted.emit(body)
	assert_true(trip.has_left(1), "gone under sail")
	assert_eq(trip.route_left_by(1), &"tarp_sail")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, &"tarp_sail")
	assert_eq(crossing.sail.state, CrossingSail.State.SET, "the sail is set")
	crossing.plan = CrossingPlan.create(45.0)
	CrossingRig.run(crossing, 40.0)
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone sailor lands")
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_false(shell.session.body(1).left_island)
	var beached := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(beached, "steered across: the raft is beached")
	if beached != null:
		assert_eq(beached.fittings, _fit([VELA]), "with its sail")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
