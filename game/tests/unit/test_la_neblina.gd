extends GutTest
## la-neblina (weather-daynight "Fog", "Fog on screen"; crossing "Fog at sea"; island-generation
## "The lookout in the fog"), with exactly 1 player, offline: the fog is data that rolls at dawn and
## at nightfall on its own chains and never on the first sandbar; it takes the boat's light; the grey
## comes in through its warning, holds and lifts; the still and the rack get no sun; no shark finds a
## vessel launched in it by chance while the rest of the plan rolls the same, and blood may draw one
## more; the cutter sees nobody through it; and a tower climbed in it shows nothing and costs nothing.

const TINT_SCENE: PackedScene = preload("res://scenes/world/day_night_tint.tscn")
const STILL_SCENE: PackedScene = preload("res://scenes/structures/destilador.tscn")
const FARO := preload("res://tests/unit/test_el_faro_solo.gd")
const K := CrossingBeat.Kind
const F := DataEnums.ChainFamily
const P := DataEnums.DayPhase
const ID: StringName = &"neblina"
const CUT_AT_S: float = 20.0

var settings_path: String = UserTmp.path("test_la_neblina_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fog() -> WeatherData:
	return GameState.content.get_entry(&"weather", ID) as WeatherData


func _cycle() -> WeatherCycle:
	return WeatherManager.sky.weather


# Fog from now on, whole.
func _in_fog() -> void:
	_cycle().start_weather(ID)
	WeatherManager.sky.advance(0.0)


func test_the_fog_is_data_and_rolls_at_dawn_and_nightfall_on_its_chains() -> void:
	var fog := _fog()
	assert_not_null(fog)
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())
	assert_eq(fog.start_line.size(), 2, "Spanish then English")
	assert_false(fog.is_clear, "no dolphins, no far cay through the binoculars")
	var states: Array[WeatherData] = []
	for id: StringName in GameState.content.list_ids(WorldSky.WEATHER_TYPE):
		var state := GameState.content.get_entry(WorldSky.WEATHER_TYPE, id) as WeatherData
		if state.trigger == WeatherData.Trigger.PHASE_ROLL:
			states.append(state)
	for phase: DataEnums.DayPhase in [P.DAWN, P.NIGHT]:
		assert_almost_eq(WeatherCycle.chance_of(states, ID, phase, F.REEF), 0.2, 0.0001, "1 in 5 on a reef")
		assert_almost_eq(WeatherCycle.chance_of(states, ID, phase, F.MANGROVE), 1.0 / 3.0, 0.0001, "1 in 3 on the mangrove")
		for family: int in [F.SANDBAR, F.STORM, F.FINAL, WeatherCycle.NO_FAMILY]:
			assert_eq(WeatherCycle.chance_of(states, ID, phase, family), 0.0, "never on chain %d" % family)
	for phase: DataEnums.DayPhase in [P.DAY, P.DUSK]:
		assert_eq(WeatherCycle.chance_of(states, ID, phase, F.REEF), 0.0, "never in phase %d" % phase)
	# A dawn fog is gone before the sun is high.
	assert_lte(fog.warning_lead_s + fog.duration_s, DayClock.DAY_START_S + 90.0)


func test_the_fog_puts_out_every_light() -> void:
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	assert_false(SightCone.sight_works(_fog().disabled_senses))
	assert_true(patrol.searchlight_phases.has(P.NIGHT))
	assert_eq(LightSight.reach_tiles(patrol, 1.0, 11.0, P.NIGHT, _fog().disabled_senses), LightSight.NO_REACH)


func test_the_grey_comes_in_holds_and_lifts() -> void:
	var tint := TINT_SCENE.instantiate() as DayNightTint
	add_child_autofree(tint)
	var overlay := tint.get_node(^"WeatherVfx/FogOverlay") as FogOverlay
	assert_not_null(overlay, "every tinted world has it")
	overlay.step(0.1)
	assert_eq(overlay.strength(), 0.0, "nothing in the calm")
	assert_eq(overlay.sight_tiles(), 0.0)
	_cycle().warn_weather(ID)
	overlay.step(0.1)
	assert_almost_eq(overlay.strength(), 0.0, 0.001, "warned: still open")
	_cycle().advance(_fog().warning_lead_s * 0.5)
	overlay.step(0.1)
	assert_almost_eq(overlay.strength(), 0.5, 0.01, "half way in")
	_cycle().advance(_fog().warning_lead_s * 0.5)
	assert_eq(_cycle().current.id, ID)
	overlay.step(0.1)
	assert_eq(overlay.strength(), 1.0)
	assert_eq(overlay.sight_tiles(), float(_fog().visibility_tiles), "only its own tiles are seen")
	_cycle().advance(_fog().duration_s - FogOverlay.LIFT_S * 0.5)
	overlay.step(0.1)
	assert_almost_eq(overlay.strength(), 0.5, 0.01, "lifting")
	_cycle().advance(FogOverlay.LIFT_S)
	overlay.step(0.1)
	assert_eq(overlay.strength(), 0.0)
	assert_eq(_cycle().current.id, WeatherCycle.DEFAULT_ID, "then the calm")
	assert_eq(FogOverlay.strength_of(null), 0.0)


func test_a_squall_warned_in_the_fog_leaves_it_closed() -> void:
	_in_fog()
	_cycle().current_left_s = 2.0
	_cycle().warn_weather(&"squall")
	assert_eq(FogOverlay.strength_of(_cycle()), 1.0, "the fog holds until the squall takes its place")


func test_the_grey_covers_the_rest_of_the_view_once() -> void:
	var view := Rect2(0.0, 0.0, 640.0, 360.0)
	for clear: Rect2 in [Rect2(192.0, 52.0, 256.0, 256.0), Rect2(-60.0, -40.0, 256.0, 256.0), Rect2(500.0, 200.0, 256.0, 256.0)] as Array[Rect2]:
		var parts := FogOverlay.around(view, clear)
		var area: float = view.intersection(clear).get_area()
		for index: int in parts.size():
			area += parts[index].get_area()
			assert_false(parts[index].intersects(clear), "never over the clear ground")
			for other: int in range(index + 1, parts.size()):
				assert_false(parts[index].intersects(parts[other]), "never twice")
		assert_almost_eq(area, view.get_area(), 0.01, "the whole view")
	assert_eq(FogOverlay.around(view, Rect2(700.0, 0.0, 10.0, 10.0)), [view] as Array[Rect2])


func test_the_still_and_the_rack_get_no_sun() -> void:
	var still := STILL_SCENE.instantiate() as SolarStill
	still.climate = WeatherManager.sky.climate
	still.terrain = GridTerrain.new()
	add_child_autofree(still)
	still.set_physics_process(false)
	var rack := Tendedero.new()
	rack.climate = WeatherManager.sky.climate
	add_child_autofree(rack)
	rack.set_physics_process(false)
	WeatherManager.sky.advance(0.0)
	assert_true(still.sunny(), "a calm day")
	assert_true(rack.sunny())
	_in_fog()
	assert_false(still.sunny(), "no sun in the fog")
	assert_false(rack.sunny())


func test_solo_no_shark_finds_a_raft_launched_in_fog_and_the_rest_rolls_the_same() -> void:
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var tuning := CrossingTuning.standard()
	var with_shark: int = 0
	for dice: int in 40:
		var clear: Array[CrossingPlan] = []
		for id: StringName in [WeatherCycle.DEFAULT_ID, ID]:
			_cycle().start_weather(id)
			var rng := RandomNumberGenerator.new()
			rng.seed = dice
			clear.append(CrossingPlan.roll(route, DataEnums.DistanceBand.FAR, WeatherManager.sky, rng, tuning, 1, 3))
		assert_eq(clear[0].length_s, clear[1].length_s, "as long")
		with_shark += 1 if _sharks(clear[0]) > 0 else 0
		assert_eq(_sharks(clear[1]), 0, "no shark by chance (dice %d)" % dice)
		if _sharks(clear[0]) == 0:
			assert_eq(clear[0].to_array(), clear[1].to_array(), "a plan with no shark is the same plan (dice %d)" % dice)
	assert_gt(with_shark, 0, "in the calm some had one")


func _sharks(plan: CrossingPlan) -> int:
	var count: int = 0
	for item: RefCounted in plan.events:
		count += 1 if (item as CrossingBeat).kind == K.SHARK_PASS else 0
	return count


func test_solo_blood_in_the_fog_draws_one_shark_more() -> void:
	var troll := TrollTuning.standard()
	assert_eq(troll.fog_blood_sharks, 1)
	for foggy: bool in [false, true]:
		_cycle().start_weather(ID if foggy else WeatherCycle.DEFAULT_ID)
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 120.0)
		CrossingRig.run(crossing, 1.0)
		var first: int = crossing.troll.draw_shark(crossing)
		assert_gte(first, 0, "blood always calls one")
		assert_eq(crossing.troll.draw_shark(crossing), -1, "never two at once")
		CrossingRig.run(crossing, crossing.plan.beat_at(first).time_s + 1.0 - crossing.elapsed_s)
		var second: int = crossing.troll.draw_shark(crossing)
		assert_eq(second >= 0, foggy, "a second fish calls another only in the fog")
		var client := CrossingPlan.create(120.0)
		assert_true(client.read_late(crossing.plan.late_array(), troll.most_blood_sharks()), "a client takes what the host added")
		assert_eq(client.appended, crossing.plan.appended)


func _cutter_crossing() -> Crossing:
	var beats: Array[RefCounted] = [CrossingBeat.create(CUT_AT_S, K.CUTTER, 0, CrossingBeat.Side.EAST)]
	return CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)


func test_solo_the_cutter_passes_a_rider_who_stands_in_the_fog() -> void:
	for foggy: bool in [false, true]:
		_cycle().start_weather(ID if foggy else WeatherCycle.DEFAULT_ID)
		var crossing := _cutter_crossing()
		CrossingRig.run(crossing, CUT_AT_S + 1.0)
		assert_eq(is_nan(crossing.cutter.beam_lane(crossing)), foggy, "no beam gets through")
		CrossingRig.run(crossing, crossing.cutter.tuning.sweep_s + crossing.cutter.tuning.chase_s)
		var expected: CrossingCutter.Outcome = CrossingCutter.Outcome.PASSED if foggy else CrossingCutter.Outcome.CAUGHT
		assert_eq(crossing.cutter.outcome, expected, "standing up, fog %s" % foggy)


func test_solo_fog_that_comes_in_mid_chase_loses_the_cutter() -> void:
	var crossing := _cutter_crossing()
	CrossingRig.run(crossing, CUT_AT_S)
	for step: int in 200:
		if crossing.cutter.spotted_at_s >= 0.0:
			break
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.CHASE)
	_in_fog()
	CrossingRig.run(crossing, crossing.cutter.tuning.chase_s + 0.2)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.LOST)
	assert_false(crossing.body_of(1).captive)


func test_solo_a_tower_in_the_fog_shows_nothing_and_costs_nothing() -> void:
	ChainVariants.pin(FARO.CHAIN, &"")
	Journey.use(FARO._faro_journey())
	var shell := FARO.SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return FARO.RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return is_instance_valid(shell.island) and shell.session.get_node_or_null("Lookout_lighthouse_tower") != null, FARO.LAND_S)
	var lookout := shell.session.get_node_or_null("Lookout_lighthouse_tower") as Lookout
	assert_not_null(lookout, "the tower stands")
	if lookout == null:
		return
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.global_position = lookout.global_position
	var routes := shell.session.get_node("Routes") as IslandRoutes
	var known: int = routes.offered.filter(func(route: RouteData) -> bool: return routes.is_discovered(route.id)).size()
	body.meters.energy = 50.0
	_in_fog()
	lookout.use(body)
	assert_eq(body.meters.energy, 50.0, "no energy spent")
	assert_eq(lookout.climbs, 0)
	assert_eq(routes.offered.filter(func(route: RouteData) -> bool: return routes.is_discovered(route.id)).size(), known, "no route found")
	assert_eq(shell.hud.rumbo_words.last_line, HudText.load_default().line(&"lookout_fog", "es"), "and the player reads why")
	_cycle().start_weather(WeatherCycle.DEFAULT_ID)
	lookout.use(body)
	assert_almost_eq(body.meters.energy, 45.0, 0.01, "once it lifts the climb is a climb")
	assert_eq(lookout.climbs, 1)
