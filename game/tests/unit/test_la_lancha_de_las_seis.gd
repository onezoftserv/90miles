extends GutTest
## la-lancha-de-las-seis (guardacostas-stealth "A boat that passes by loops with the day", "A boat that
## passes by never stops", "The six o'clock launch"; crossing "The radio brings the cutter"): the six
## o'clock launch on a test world (a small island on deep water, no session). The sky's clock is set by
## hand and stepped with the boat in 0.1 s ticks. Its data, the pass at dawn, a missed pass, the report,
## launches, and the cutter the report brings.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const STEP_S: float = 0.1
const TILE: float = 16.0
const ID: StringName = &"lancha_de_las_seis"
const FLAG: StringName = &"lancha_seis_aviso"
const DAWN := DataEnums.DayPhase.DAWN
const DAY := DataEnums.DayPhase.DAY
## 14:00 on the sky's clock: eight hours after six, at 30 s an hour.
const AFTERNOON_S: float = 240.0

var island: SmallIsland
var world: CreatureWorld
var root: Node2D
var events: WorldEvents
var watch: PatrolWatch
var boat: Creature
var brain: PatrolRoute
var patrol: PatrolData


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	island = SmallIsland.make(SmallIsland.PLAIN)
	world = CreatureWorld.new()
	world.terrain = island.terrain
	world.nav = CreatureNav.build(island.terrain, island.size)
	world.phase = DAWN
	world.weather_override = _weather(&"calm")
	root = Node2D.new()
	add_child_autofree(root)
	events = WorldEvents.new()
	events.world = world
	root.add_child(events)
	world.events = events
	watch = PatrolWatch.new()
	watch.world = world
	patrol = _data().patrol


func after_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func _data() -> CreatureData:
	return GameState.content.get_entry(&"creatures", ID) as CreatureData


func _weather(id: StringName) -> WeatherData:
	return GameState.content.get_entry(&"weather", id) as WeatherData


# The launch, first ticked with the sky's clock at `at_s` seconds after six.
func _launch_at(at_s: float) -> void:
	WeatherManager.sky.clock.set_time(at_s, 1)
	boat = Creature.make(_data())
	boat.world = world
	root.add_child(boat)
	brain = boat.brain as PatrolRoute
	watch.boats.append(boat)
	boat.advance(0.0)


# The launch first ticked on the horizon, then run into its lap `lap_s` seconds (first ticked inside
# its lap, it would miss that pass).
func _launch_into_lap(lap_s: float) -> void:
	_launch_at(patrol.horizon_warning_s - 1.0)
	_run(1.0 + lap_s)


# The sky's clock and the boat, on together for `seconds`.
func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		WeatherManager.sky.clock.advance(STEP_S)
		boat.advance(STEP_S)


# The sky's clock put at `at_s` on day `day`, the boat settled with a zero-length tick.
func _at(at_s: float, day: int = 1) -> void:
	WeatherManager.sky.clock.set_time(at_s, day)
	boat.advance(0.0)


func _player(cell: Vector2) -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.auto_advance = false
	body.global_position = (cell + Vector2(0.5, 0.5)) * TILE
	return body


func _fire(cell: Vector2i) -> Node2D:
	var node := Node2D.new()
	node.position = (Vector2(cell) + Vector2(0.5, 0.5)) * TILE
	root.add_child(node)
	node.add_to_group(PlayerBody.FIRE_GROUP)
	return node


# The unit direction from the boat out to sea (away from the island's centre).
func _seaward() -> Vector2:
	var centre: Vector2 = Vector2(island.size) * TILE / 2.0
	return (boat.position - centre).normalized()


# A point 3 tiles from the boat that its light covers (`lit`) or does not, found round it.
func _point_round_boat(lit: bool) -> Vector2:
	for step: int in 36:
		var point: Vector2 = boat.position + Vector2.from_angle(deg_to_rad(10.0 * step)) * 3.0 * TILE
		if brain.lights(point) == lit:
			return point
	fail_test("no point round the boat is %s" % ("lit" if lit else "dark"))
	return boat.position


# --- the data ------------------------------------------------------------------------------------

func test_the_launch_is_a_patrol_that_passes_the_lighthouse_at_six() -> void:
	var data := _data()
	assert_not_null(data)
	assert_eq(data.behavior, CreatureData.Behavior.PATROL_ROUTE)
	assert_true(data.creature_tags.has(DataEnums.CreatureTag.PATROL))
	assert_true(patrol.passes_by)
	assert_eq(patrol.pass_at_s, 0.0, "six o'clock, the sky's dawn")
	assert_eq(patrol.route_period_s, DayClock.DAY_S, "a loop that is the day")
	assert_eq(patrol.horizon_warning_s, 15.0)
	assert_eq(patrol.route_lap_s, 45.0)
	assert_eq(patrol.horizon_warning_s + patrol.route_lap_s, DayClock.DAY_START_S, "the pass fills dawn")
	assert_eq(patrol.searchlight_phases, [DAWN] as Array[DataEnums.DayPhase], "its light on at dawn")
	assert_eq(patrol.chase_speed_mult, 0.0, "no chase")
	assert_false(patrol.has_squad(), "no squad")
	assert_eq(patrol.decoy_sight_tiles, 0.0, "no flare draws it")
	assert_true(patrol.vigil_after_s.is_empty(), "no vigilance")
	assert_eq(patrol.report_flag, FLAG)
	assert_false(patrol.give_up_lines_es.is_empty(), "its radio report")
	assert_eq(patrol.give_up_lines_es.size(), patrol.give_up_lines_en.size())
	assert_eq(data.spawn_rules.size(), 1)
	var rule: CreatureSpawnRuleData = data.spawn_rules[0]
	assert_eq(rule.chain_families, [DataEnums.ChainFamily.LIGHTHOUSE] as Array[DataEnums.ChainFamily], "every lighthouse key, and no other")
	assert_eq(rule.terrain, [DataEnums.Terrain.DEEP] as Array[DataEnums.Terrain])
	assert_eq(rule.count, Vector2i(1, 1))
	assert_eq(data.party_extra_count_every_n_players, 0, "one launch whatever the party's size")
	assert_eq(ContentValidator._check_patrol("creatures/%s" % ID, data), PackedStringArray())


func test_the_content_check_asks_a_boat_that_passes_by_for_the_day_its_hour_and_its_flag() -> void:
	var broken := CreatureData.new()
	broken.id = &"broken"
	broken.creature_tags = [DataEnums.CreatureTag.PATROL] as Array[DataEnums.CreatureTag]
	broken.patrol = patrol.duplicate() as PatrolData
	assert_eq(ContentValidator._check_patrol("creatures/broken", broken), PackedStringArray(), "no alert lines and no alert time asked of it")
	broken.patrol.route_period_s = 600.0
	broken.patrol.pass_at_s = DayClock.DAY_S
	broken.patrol.report_flag = &""
	broken.patrol.give_up_lines_en = PackedStringArray()
	var problems: PackedStringArray = ContentValidator._check_patrol("creatures/broken", broken)
	assert_eq(problems.size(), 4, "\n".join(problems))
	for part: String in ["route_period_s must be 720", "pass_at_s", "report_flag", "give_up_lines_en"]:
		assert_true(" ".join(problems).contains(part), part)


func test_its_loop_is_the_day_at_any_experiencia() -> void:
	assert_eq(PatrolLoop.period_s(patrol, 0), DayClock.DAY_S)
	assert_eq(PatrolLoop.period_s(patrol, 3), DayClock.DAY_S, "no Experiencia seconds")
	var boat_patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	assert_gt(PatrolLoop.period_s(boat_patrol, 3), PatrolLoop.period_s(boat_patrol, 0), "the patrol boat's loop still grows")


func test_the_report_has_its_line_and_its_words() -> void:
	var words := HudText.load_default()
	assert_string_contains(words.flag_line(FLAG, "es"), "La lancha de las seis siguió de largo")
	assert_string_contains(words.flag_line(FLAG, "es"), "el guardacostas los va a estar esperando")
	assert_string_contains(words.flag_line(FLAG, "en"), "The six o'clock launch went on by")
	var data := _data()
	assert_eq(data.name_es, "La lancha de las seis")
	assert_eq(data.name_en, "The six o'clock launch")
	for line: String in patrol.give_up_lines_es:
		assert_false(line.contains("pa'"), "the boat on duty speaks formal Spanish")
		assert_string_contains(line, "cayo del faro")


# --- the pass ------------------------------------------------------------------------------------

func test_away_all_day_then_on_the_horizon_at_six_one_lit_lap_and_away() -> void:
	_launch_at(AFTERNOON_S)
	assert_eq(boat.state_name(), &"AWAY")
	assert_almost_eq(brain.clock_s, AFTERNOON_S, 0.001, "its clock is the time since six")
	assert_false(boat.light_on)
	_at(DayClock.DAY_S - 1.0)
	assert_eq(boat.state_name(), &"AWAY", "05:59")
	_run(1.5)
	assert_eq(boat.state_name(), &"HORIZON", "six o'clock")
	assert_false(boat.light_on)
	_run(14.0)
	assert_eq(boat.state_name(), &"HORIZON")
	_run(1.0)
	assert_eq(boat.state_name(), &"LAP")
	assert_true(boat.light_on, "its searchlight at dawn")
	var loop := PatrolLoop.build(island.terrain, island.size, patrol.route_lap_s, patrol.route_offshore_tiles)
	assert_almost_eq(boat.position.x, loop.pose_px(brain.clock_s - patrol.horizon_warning_s).x, 0.001, "on the island's loop")
	_run(43.0)
	assert_eq(boat.state_name(), &"LAP")
	_run(1.5)
	assert_eq(boat.state_name(), &"AWAY", "gone at seven")
	assert_false(boat.light_on)
	_at(DayClock.DAY_S - 1.0, 2)
	assert_eq(boat.state_name(), &"AWAY", "away the rest of the day")


func test_tanias_forecast_counts_down_to_the_next_six_oclock() -> void:
	_launch_at(AFTERNOON_S)
	assert_almost_eq(PatrolForecast.seconds_to_pass(boat), DayClock.DAY_S - AFTERNOON_S, 0.01, "from 14:00, sixteen hours")
	_at(DayClock.DAY_S - 1.0)
	_run(1.5)
	assert_eq(PatrolForecast.seconds_to_pass(boat), 0.0, "here at six")


func test_first_ticked_on_the_horizon_it_still_passes() -> void:
	_launch_at(10.0)
	assert_eq(boat.state_name(), &"HORIZON", "announced for the seconds left")
	_run(6.0)
	assert_eq(boat.state_name(), &"LAP")


func test_first_ticked_inside_its_lap_it_misses_that_pass_and_comes_the_next_dawn() -> void:
	_launch_at(30.0)
	assert_eq(boat.state_name(), &"AWAY", "never in sight unannounced")
	assert_almost_eq(brain.clock_s, patrol.horizon_warning_s + patrol.route_lap_s, 0.001, "its clock held at the lap's end")
	_run(20.0)
	assert_eq(boat.state_name(), &"AWAY")
	assert_almost_eq(brain.clock_s, patrol.horizon_warning_s + patrol.route_lap_s, 0.001)
	_run(15.0)
	assert_eq(boat.state_name(), &"AWAY")
	assert_almost_eq(brain.clock_s, 65.0, 0.01, "the day's clock again once the lap is over")
	_at(DayClock.DAY_S - 0.5)
	_run(1.0)
	assert_eq(boat.state_name(), &"HORIZON", "the next six o'clock")
	_run(15.0)
	assert_eq(boat.state_name(), &"LAP")


func test_a_squall_that_ends_inside_the_lap_costs_that_pass() -> void:
	world.weather_override = _weather(&"squall")
	_launch_at(5.0)
	assert_eq(boat.state_name(), &"AWAY", "in port")
	_run(20.0)
	assert_eq(boat.state_name(), &"AWAY")
	world.weather_override = _weather(&"calm")
	_run(1.0)
	assert_eq(boat.state_name(), &"AWAY", "back inside its lap: no pass")
	_run(40.0)
	assert_eq(boat.state_name(), &"AWAY")
	_at(DayClock.DAY_S - 0.5)
	_run(1.0)
	assert_eq(boat.state_name(), &"HORIZON")


func test_a_squall_that_ends_before_the_lap_keeps_the_pass() -> void:
	world.weather_override = _weather(&"squall")
	_launch_at(DayClock.DAY_S - 10.0)
	_run(12.0)
	assert_eq(boat.state_name(), &"AWAY", "in port at six")
	world.weather_override = _weather(&"calm")
	_run(1.0)
	assert_eq(boat.state_name(), &"HORIZON", "back on the horizon with seconds of warning left")
	_run(15.0)
	assert_eq(boat.state_name(), &"LAP")


# --- the report ----------------------------------------------------------------------------------

func test_a_spot_is_one_report_a_pass_and_the_launch_goes_on() -> void:
	_launch_into_lap(5.0)
	assert_eq(boat.state_name(), &"LAP")
	var player := _player(Vector2(20, 20))
	watch_signals(brain)
	watch_signals(boat)
	brain.spot(player, &"sight")
	assert_eq(boat.state_name(), &"LAP", "it never stops")
	assert_null(brain.locked)
	assert_eq(boat.alert_serial, 1, "its loudhailer's radio call")
	assert_true(world.record.has_flag(FLAG), "the report is on the run's record")
	assert_signal_emit_count(brain, "reported", 1)
	assert_eq(get_signal_parameters(brain, "reported", 0), [&"sight", player.global_position])
	assert_signal_not_emitted(boat, "patrol_alerted", "no alert")
	var clock_then: float = brain.clock_s
	_run(2.0)
	assert_almost_eq(brain.clock_s, clock_then + 2.0, 0.01, "its clock runs on")
	assert_eq(boat.state_name(), &"LAP")
	brain.spot(player, &"sight")
	assert_eq(boat.alert_serial, 1, "one report a pass")
	assert_signal_emit_count(brain, "reported", 1)


func test_the_spot_meter_reports_a_lit_player() -> void:
	_launch_into_lap(5.0)
	var player := _player(Vector2.ZERO)
	player.global_position = _point_round_boat(true)
	watch_signals(brain)
	for i: int in roundi(2.5 / STEP_S):
		boat.advance(STEP_S)
		player.global_position = _point_round_boat(true)
		watch.step(STEP_S)
	assert_signal_emit_count(brain, "reported", 1)
	assert_eq(get_signal_parameters(brain, "reported", 0)[0], &"sight")
	assert_eq(boat.state_name(), &"LAP")


func test_a_swimmer_is_reported_not_chased() -> void:
	world.phase = DAY
	_launch_into_lap(5.0)
	var swimmer := _player(Vector2.ZERO)
	swimmer.global_position = boat.position + _seaward() * 5.0 * TILE
	swimmer.movement_state = MovementStep.Move.SWIM
	watch_signals(brain)
	boat.advance(STEP_S)
	assert_eq(boat.state_name(), &"LAP")
	assert_null(brain.chased)
	assert_signal_emit_count(brain, "reported", 1)
	assert_eq(get_signal_parameters(brain, "reported", 0)[0], &"water")


func test_smoke_on_the_shore_and_a_noise_report_too() -> void:
	var fire := _fire(Vector2i(17, 18))
	_launch_at(patrol.horizon_warning_s - 0.5)
	watch_signals(brain)
	_run(1.5)
	assert_eq(boat.state_name(), &"LAP")
	assert_signal_emit_count(brain, "reported", 1)
	assert_eq(get_signal_parameters(brain, "reported", 0)[0], &"smoke")
	fire.remove_from_group(PlayerBody.FIRE_GROUP)
	world.record.clear_flag(FLAG)
	_at(100.0)
	_at(20.0, 2)
	assert_signal_emit_count(brain, "reported", 1, "no smoke now")
	events.make_noise(boat.position + Vector2(5.0 * TILE, 0.0), 15.0, &"test")
	assert_signal_emit_count(brain, "reported", 2)
	assert_eq(get_signal_parameters(brain, "reported", 1)[0], &"noise")
	assert_eq(boat.state_name(), &"LAP")
	assert_true(world.record.has_flag(FLAG))


func test_the_next_dawn_it_can_report_again() -> void:
	_launch_into_lap(5.0)
	var player := _player(Vector2(20, 20))
	brain.spot(player, &"sight")
	world.record.clear_flag(FLAG)
	_at(100.0)
	assert_eq(boat.state_name(), &"AWAY")
	brain.spot(player, &"sight")
	assert_eq(boat.alert_serial, 1, "away it sees nobody")
	assert_false(world.record.has_flag(FLAG))
	_at(20.0, 2)
	assert_eq(boat.state_name(), &"LAP")
	brain.spot(player, &"sight")
	assert_eq(boat.alert_serial, 2, "a new pass, a new report")
	assert_true(world.record.has_flag(FLAG))


# --- launches ------------------------------------------------------------------------------------

func test_away_it_neither_comes_to_see_a_launch_nor_sees_one() -> void:
	world.phase = DAY
	_launch_at(AFTERNOON_S)
	var player := _player(Vector2(20, 20))
	watch_signals(brain)
	brain.launch_seen(player)
	assert_eq(boat.state_name(), &"AWAY", "it does not come onto its lap to look")
	assert_signal_not_emitted(brain, "reported")
	assert_false(world.record.has_flag(FLAG))
	var calm := _weather(&"calm")
	assert_null(LaunchSight.seen_by([boat] as Array[Creature], DAY, calm, player.global_position), "by day, away, it sees no launch")
	assert_null(LaunchSight.seen_by([boat] as Array[Creature], DAWN, calm, player.global_position))


func test_in_its_lap_only_its_light_sees_a_launch_and_that_is_a_report() -> void:
	_launch_into_lap(5.0)
	var calm := _weather(&"calm")
	var dark: Vector2 = _point_round_boat(false)
	var lit: Vector2 = _point_round_boat(true)
	assert_null(LaunchSight.seen_by([boat] as Array[Creature], DAWN, calm, dark), "out of its light")
	assert_same(LaunchSight.seen_by([boat] as Array[Creature], DAWN, calm, lit), boat, "in its light")
	assert_null(LaunchSight.seen_by([boat] as Array[Creature], DAWN, _weather(&"squall"), lit), "a squall hides it")
	var player := _player(Vector2.ZERO)
	player.global_position = lit
	watch_signals(brain)
	brain.launch_seen(player)
	assert_eq(boat.state_name(), &"LAP")
	assert_signal_emit_count(brain, "reported", 1)
	assert_eq(get_signal_parameters(brain, "reported", 0)[0], &"launch")
	assert_true(world.record.has_flag(FLAG))


# --- the radio: the cutter -----------------------------------------------------------------------

func test_a_report_brings_the_cutter_onto_the_next_crossing_whatever_act_it_closes() -> void:
	var cutter := CutterTuning.standard()
	assert_true(cutter.radio_flags.has(FLAG))
	var record := RunRecord.new()
	assert_false(cutter.radioed(record))
	assert_false(cutter.radioed(null))
	record.set_flag(FLAG)
	assert_true(cutter.radioed(record))
	var crossing_tuning := CrossingTuning.standard()
	var plan := CrossingPlan.create(60.0)
	assert_same(CutterPass.applied(plan, 1, crossing_tuning, cutter, false), plan, "an act the cutter does not close, no report: untouched")
	var radioed := CutterPass.applied(plan, 1, crossing_tuning, cutter, true)
	assert_not_null(CutterPass.beat_of(radioed), "the radio brings the cutter")
	assert_eq(radioed.to_array(), CutterPass.applied(plan, 0, crossing_tuning, cutter).to_array(), "the coast's cutter, placed as ever")
	assert_eq(CutterPass.applied(plan, 0, crossing_tuning, cutter, true).to_array(), radioed.to_array(), "one cutter, not two, on the coast's crossing")
	cutter.spend_radio(record)
	assert_false(record.has_flag(FLAG), "the launch spends the report")
	assert_false(cutter.radioed(record))
