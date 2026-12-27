extends GutTest
## a-solas (survival-meters "Thirst"): with nobody else in the run thirst drains a fifth faster at
## every hour and the night takes nothing off it; for a party the night takes a tenth off, where it took
## half. One player, offline, but for the cases on a friend.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const P := DataEnums.DayPhase
const TUNING: SurvivalTuning = preload("res://resources/survival_tuning.tres")
const FRIEND: int = 2

var session: CoopSession


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()


func _context(phase: DataEnums.DayPhase, lone: bool, shaded: bool = false) -> MeterContext:
	var context := MeterContext.new()
	context.phase = phase
	context.shaded = shaded
	context.lone = lone
	return context


func _start() -> PlayerBody:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = WeatherManager.sky.climate
	add_child_autofree(session)
	session.start()
	var body: PlayerBody = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	return body


func test_alone_thirst_is_a_fifth_faster_by_day() -> void:
	assert_almost_eq(SurvivalRules.thirst_drain(_context(P.DAY, true, true), TUNING), 0.12, 0.00001, "in the shade")
	assert_almost_eq(SurvivalRules.thirst_drain(_context(P.DAY, true), TUNING), 0.24, 0.00001, "in the sun")


func test_alone_the_night_costs_what_the_shade_does() -> void:
	assert_almost_eq(SurvivalRules.thirst_drain(_context(P.NIGHT, true), TUNING), 0.12, 0.00001)


func test_alone_a_swimmer_pays_it_too() -> void:
	var context := _context(P.NIGHT, true)
	context.in_water = true
	context.swimming = true
	assert_almost_eq(SurvivalRules.thirst_drain(context, TUNING), 0.36, 0.00001)


func test_a_party_pays_the_ordinary_pace() -> void:
	assert_almost_eq(SurvivalRules.thirst_drain(_context(P.DAY, false), TUNING), 0.2, 0.00001)
	assert_almost_eq(SurvivalRules.thirst_drain(_context(P.NIGHT, false), TUNING), 0.09, 0.00001, "a-solas: it was half")


func test_solo_the_only_body_in_the_run_is_alone() -> void:
	var body: PlayerBody = _start()
	assert_true(body._meter_context().lone)
	body.meters.thirst = 80.0
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 30.0)
	for step: int in 20:
		body._tick_meters(0.5)
	assert_almost_eq(body.meters.thirst, 78.8, 0.01, "ten seconds of night, and the meters pay them")


func test_with_a_friend_nobody_is_alone_not_even_once_the_friend_is_dead() -> void:
	var body: PlayerBody = _start()
	session.call(&"_add_player", FRIEND)
	var friend: PlayerBody = session.body(FRIEND)
	friend.set_physics_process(false)
	assert_false(body._meter_context().lone)
	assert_false(friend._meter_context().lone)
	friend.meters.dead = true
	assert_false(body._meter_context().lone, "the last one left goes on as the party did")


func test_a_friend_who_died_and_left_the_game_leaves_nobody_alone() -> void:
	# el-que-quedo: their body is gone from the run 90 s later, and the thirst goes on as the party's did.
	var body: PlayerBody = _start()
	session.call(&"_add_player", FRIEND)
	session.body(FRIEND).set_physics_process(false)
	session.body(FRIEND).meters.dead = true
	session.call(&"_remove_player", FRIEND)
	await wait_process_frames(2)
	assert_eq(session.peer_ids(), [CoopSession.HOST_ID] as Array[int], "only the host stands")
	assert_false(body._meter_context().lone)
	body.meters.thirst = 80.0
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 30.0)
	for step: int in 20:
		body._tick_meters(0.5)
	assert_almost_eq(body.meters.thirst, 79.1, 0.01, "ten seconds of night at a party's pace")


func test_a_kept_run_whose_friends_are_only_names_is_still_a_partys() -> void:
	var body: PlayerBody = _start()
	session.restore_removed([], [])
	assert_true(body._meter_context().lone, "one who hosted and played alone")
	session.restore_removed(["Papo"], [&"thirst"])
	assert_false(body._meter_context().lone)
