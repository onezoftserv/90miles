extends GutTest
## la-misma-suerte (core-services "Loose rolls belong to the run", creatures-ai "What comes out with an hour",
## coop-networking "Players in seat order before a die"): a loose roll is named by the run's number, the island's
## place, the seat, the act and which time it is, and by nothing else; what comes out with an hour is the same for
## everybody with one number, however they walked; and the players are put in the order of their seats, not of the
## numbers their connections happen to have, before a die picks among them.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const T := DataEnums.Terrain
const CRAB: StringName = &"land_crab"
const FLIES: StringName = &"jejenes"
const MOSQUITOS: StringName = &"mosquitos"
## Two parties of three: the host is always 1, a friend's number is new at every connection.
const PARTY: Array[int] = [1, 900, 40]
const OTHER_PARTY: Array[int] = [1, 17, 5000]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	HandWork.roll = Callable()
	WeatherManager.stop()
	NetManager.leave()


func _session(run_seed: int, peers: Array[int] = [1]) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.world_state["run_seed"] = run_seed
	for peer: int in peers:
		session._add_player(peer)
	for body: PlayerBody in session.bodies_by_seat():
		body.player_input.enabled = false
		body.auto_advance = false
	return session


func _spawner(run_seed: int, layout: IslandLayoutData) -> CreatureSpawner:
	var session := _session(run_seed)
	var spawner := CreatureSpawner.new()
	session.add_child(spawner)
	spawner.set_physics_process(false)
	spawner.setup(session, layout)
	spawner.spawn_permanent()
	return spawner


func _hour(spawner: CreatureSpawner, day: int, phase: DataEnums.DayPhase) -> void:
	WeatherManager.sky.clock.set_time(DayClock.PHASE_STARTS[phase], day)
	spawner.apply_phase(phase)


func _spots(spawner: CreatureSpawner, id: StringName) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for creature: Creature in spawner.creatures(id):
		spots.append(creature.nest)
	return spots


# --- the dice ------------------------------------------------------------------------------------------

func test_a_roll_is_named_by_every_part_of_its_key_and_by_nothing_else() -> void:
	var own: int = RunDice.seed_for(7, 2, "0", "cast", 3)
	assert_eq(RunDice.seed_for(7, 2, "0", "cast", 3), own)
	assert_gte(own, 0)
	for other: int in [RunDice.seed_for(8, 2, "0", "cast", 3), RunDice.seed_for(7, 3, "0", "cast", 3), RunDice.seed_for(7, 2, "1", "cast", 3),
			RunDice.seed_for(7, 2, RunDice.NOBODY, "cast", 3), RunDice.seed_for(7, 2, "0", "spear", 3), RunDice.seed_for(7, 2, "0", "cast", 4)]:
		assert_ne(other, own)
	# The text itself: another version of the game must deal the same.
	assert_eq(own, "suerte|7|2|0|cast|3".sha256_text().substr(0, 15).hex_to_int())


func test_the_dice_are_fair() -> void:
	var dice := RandomNumberGenerator.new()
	var sum: float = 0.0
	for run_seed: int in 2000:
		dice.seed = RunDice.seed_for(run_seed + 1, 1, "0", "cast", 1)
		sum += dice.randf()
	assert_almost_eq(sum / 2000.0, 0.5, 0.02)


func test_each_act_is_counted_by_itself_and_by_its_seat() -> void:
	var session := _session(7, [1, 900] as Array[int])
	var me := session.body(1)
	var friend := session.body(900)
	RunDice.next(session, me, &"cast")
	assert_eq(RunDice.next(session, me, &"cast").seed, RunDice.seed_for(7, 1, "0", "cast", 2))
	assert_eq(RunDice.next(session, me, &"spear").seed, RunDice.seed_for(7, 1, "0", "spear", 1), "a cast does not change a strike")
	assert_eq(RunDice.next(session, friend, &"cast").seed, RunDice.seed_for(7, 1, "1", "cast", 1), "nor one's the other's")
	assert_eq(RunDice.next_of_nobody(session, &"trap").seed, RunDice.seed_for(7, 1, "-", "trap", 1))
	assert_eq(session.run_record.rolls, {"1|0|cast": 2, "1|0|spear": 1, "1|1|cast": 1, "1|-|trap": 1} as Dictionary[String, int])


func test_with_no_run_the_machine_rolls_and_nothing_is_counted() -> void:
	var session := _session(0)
	assert_ne(RunDice.next(session, session.body(1), &"cast").seed, RunDice.next(session, session.body(1), &"cast").seed)
	assert_true(session.run_record.rolls.is_empty())
	assert_not_null(RunDice.next(null, null, &"cast"), "a body in no session")


func test_over_many_runs_the_net_brings_what_its_weights_say() -> void:
	var session := _session(1)
	var body := session.body(1)
	var tuning := FoodTuning.standard()
	var work: HandWork = body.crafter.hand_work
	var brought: Array[int] = []
	brought.resize(tuning.cast_weights.size())
	for run_seed: int in 200:
		session.world_state["run_seed"] = run_seed + 1
		session.run_record = RunRecord.new()
		for cast: int in 10:
			brought[work._rolled_count(body)] += 1
	var total: int = 0
	for weight: int in tuning.cast_weights:
		total += weight
	for count: int in brought.size():
		assert_almost_eq(brought[count] / 2000.0, float(tuning.cast_weights[count]) / total, 0.03, "%d fish" % count)


# The hands of four games between two who never choose one.
func _hands(run_seed: int, machine: int) -> Array:
	var session := _session(run_seed, [1, 900] as Array[int])
	seed(machine)
	var ground := GridTerrain.new()
	ground.default_terrain = T.BEACH
	for body: PlayerBody in session.bodies_by_seat():
		body.terrain = ground
		body.position = Vector2(200.0, 200.0)
	var hands := Suertes.of(session)
	hands.set_physics_process(false)
	# A clock the test turns: a second dare is refused within `dare_every_s`.
	var now: Array[float] = [100.0]
	session.clock = func() -> float: return now[0]
	var shown: Array = []
	hands.hands_shown.connect(func(_one: int, _other: int, hand: int, other_hand: int) -> void: shown.append([hand, other_hand]))
	for game: int in 4:
		now[0] += hands.tuning.dare_every_s
		assert_true(hands.answer_dare(1, 900))
		assert_true(hands.answer_dare(900, 1))
		while hands.game_of(1) != null:
			hands.step(hands.tuning.choose_s + hands.tuning.show_s)
	return shown


func test_the_hand_nobody_chose_is_the_runs() -> void:
	var first: Array = _hands(7, 1)
	assert_gte(first.size(), 4)
	assert_eq(_hands(7, 2), first, "one number")
	assert_ne(_hands(8, 1), first, "another number")


# --- what comes out with an hour -------------------------------------------------------------------------

func test_two_evenings_of_one_number_are_the_same_however_they_walked() -> void:
	for layout: IslandLayoutData in [SANDBAR, COAST_CAY] as Array[IslandLayoutData]:
		var one := _spawner(3, layout)
		var other := _spawner(3, layout)
		# The creatures of the second walked much further.
		for step: int in 137:
			other.world.rng.randf()
		var met: int = 0
		for day: int in [1, 2]:
			for phase: DataEnums.DayPhase in [DataEnums.DayPhase.DUSK, DataEnums.DayPhase.NIGHT]:
				_hour(one, day, phase)
				_hour(other, day, phase)
				for id: StringName in [CRAB, FLIES, MOSQUITOS]:
					assert_eq(_spots(other, id), _spots(one, id), "%s on %s, day %d, phase %d" % [id, layout.id, day, phase])
					met += _spots(one, id).size()
			_hour(one, day + 1, DataEnums.DayPhase.DAWN)
			_hour(other, day + 1, DataEnums.DayPhase.DAWN)
		assert_gt(met, 0)


func test_another_day_and_another_number_bring_the_crabs_out_elsewhere() -> void:
	var one := _spawner(3, SANDBAR)
	_hour(one, 1, DataEnums.DayPhase.NIGHT)
	var first: Array[Vector2] = _spots(one, CRAB)
	_hour(one, 2, DataEnums.DayPhase.DAWN)
	_hour(one, 2, DataEnums.DayPhase.NIGHT)
	assert_ne(_spots(one, CRAB), first)
	var other := _spawner(4, SANDBAR)
	_hour(other, 1, DataEnums.DayPhase.NIGHT)
	assert_ne(_spots(other, CRAB), first)


func test_over_many_numbers_the_sand_flies_come_as_often_as_their_file_says() -> void:
	var spawner := _spawner(1, SANDBAR)
	var came: int = 0
	for run_seed: int in 500:
		spawner.session.world_state["run_seed"] = run_seed + 1
		_hour(spawner, 1, DataEnums.DayPhase.DUSK)
		for creature: Creature in spawner.creatures(FLIES):
			came += 1
			spawner._remove(creature)
	assert_almost_eq(came / 500.0, 0.6, 0.05)
	await wait_process_frames(2)


func test_what_stands_there_at_landing_rolls_as_it_did() -> void:
	# The shark off the sandbar comes from the island's own dice, before anything has walked.
	var one := _spawner(3, SANDBAR)
	var other := _spawner(4, SANDBAR)
	assert_eq(one.world.rng.state, other.world.rng.state)
	assert_eq(_spots(one, &"").size(), _spots(other, &"").size())


func test_the_hammocks_mosquitoes_keep_their_own_dice() -> void:
	var data := GameState.content.get_entry(&"creatures", MOSQUITOS) as CreatureData
	var spawner := _spawner(3, SANDBAR)
	for rule: CreatureSpawnRuleData in data.spawn_rules:
		if rule.own_dice:
			assert_eq(spawner._dice_for(data, rule).seed, CreatureSpawner.own_stream(3, SANDBAR.id, MOSQUITOS).seed)
		else:
			assert_ne(spawner._dice_for(data, rule), spawner.world.rng)
			assert_same(spawner._dice_for(data, rule), spawner._dice_for(data, rule), "one for its chance, count and places")


# --- seats -----------------------------------------------------------------------------------------------

func test_the_players_are_in_the_order_of_their_seats() -> void:
	var session := _session(7, PARTY)
	assert_eq(session.peer_ids(), [1, 40, 900] as Array[int], "the order of the connections")
	assert_eq(session.bodies_by_seat().map(session.peer_of), [1, 900, 40], "the order they sat down")
	# Two in one seat for a while: whoever joined first, also once they are back on another connection.
	session.body(40).look_slot = session.body(900).look_slot
	session._rebind_body(900, 7000)
	assert_eq(session.bodies_by_seat().map(session.peer_of), [1, 7000, 40])


# Who, of a party with these connections all standing where their seat stands, the third bolt goes for.
func _struck(peers: Array[int], run_seed: int) -> int:
	var session := _session(run_seed, peers)
	var ground := GridTerrain.new()
	ground.default_terrain = T.SCRUB
	session.terrain = ground
	for body: PlayerBody in session.bodies_by_seat():
		body.terrain = ground
		body.position = IslandLayout.cell_center(Vector2i(4 + body.look_slot * 10, 10))
	var keeper := LightningKeeper.new()
	session.add_child(keeper)
	keeper.setup(session, GameState.content.get_entry(&"weather", &"rayos") as WeatherData, [], Vector2i(40, 30), 5)
	keeper.set_process(false)
	keeper.view.set_process(false)
	var at := Vector2.INF
	for bolt: int in 3:
		at = keeper.aim()
	for body: PlayerBody in session.bodies_by_seat():
		if body.position == at:
			return body.look_slot
	return -1


func test_the_lightning_goes_for_the_same_seat_in_two_parties() -> void:
	var seats: Dictionary[int, bool] = {}
	for run_seed: int in range(1, 9):
		var seat: int = _struck(PARTY, run_seed)
		assert_gte(seat, 0)
		assert_eq(_struck(OTHER_PARTY, run_seed), seat, "run %d" % run_seed)
		seats[seat] = true
	assert_gt(seats.size(), 1, "and not always the same one")


func test_the_drone_and_the_plane_come_for_the_same_seat_in_two_parties() -> void:
	for run_seed: int in range(1, 5):
		var over: Array[Array] = []
		for peers: Array[int] in [PARTY, OTHER_PARTY] as Array[Array]:
			var session := _session(run_seed, peers)
			for body: PlayerBody in session.bodies_by_seat():
				body.position = Vector2(160.0 * (body.look_slot + 1), 160.0)
			var drone := DroneKeeper.new()
			session.add_child(drone)
			drone.setup(session, Vector2i(60, 40), 3, run_seed)
			drone.set_physics_process(false)
			drone.start_pass()
			var plane := AvionetaKeeper.new()
			session.add_child(plane)
			plane.setup(session, 3, run_seed)
			plane.set_physics_process(false)
			plane._start_look()
			over.append([drone.flight.point, plane.flight.point])
		assert_eq(over[1], over[0], "run %d" % run_seed)


func test_a_scattered_landing_puts_the_same_seat_on_the_same_cell() -> void:
	var built: IslandLayout = IslandLayout.build(COAST_CAY)
	var landed: Array[Array] = []
	for peers: Array[int] in [PARTY, OTHER_PARTY] as Array[Array]:
		var session := _session(7, peers)
		var scatter: Dictionary[int, Vector2i] = {}
		for body: PlayerBody in session.bodies_by_seat():
			scatter[session.peer_of(body)] = Vector2i(6, 12)
		var cells: Dictionary[int, Vector2i] = ArrivalScatter.pick(built, scatter, 99)
		landed.append(session.bodies_by_seat().map(func(body: PlayerBody) -> Vector2i: return cells[session.peer_of(body)]))
	assert_eq(landed[1], landed[0])


func test_the_gull_with_nothing_to_choose_by_goes_for_the_same_seat() -> void:
	var one := _session(7, PARTY)
	var backwards: Array[PlayerBody] = one.bodies_by_seat()
	backwards.reverse()
	assert_eq(CoopSession.in_seat_order(backwards), one.bodies_by_seat())
