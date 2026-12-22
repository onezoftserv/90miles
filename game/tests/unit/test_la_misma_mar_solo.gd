extends GutTest
## la-misma-mar with exactly 1 player, offline (no hosting, no port, no second peer), through the shell: the
## run's seed deals the seas between the islands. The same seed, the same island left and the same route give
## the same crossing: its length, squall, sharks, rocks, flotsam and the creatures that ride along. Another
## seed, another island or another try at the same one give another; a run put down and gone on with meets the
## sea it would have met; and a squall already in the sky, or a bigger party, does not change the length or
## whether a shark comes. The unknown plants of an island are the same whatever was left lying on the last.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RAFT: StringName = &"raft"
const SEED: int = 7

var _shell: GameShell
var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_la_misma_mar_solo.cfg")
	_forget()


func after_each() -> void:
	_close()
	NetManager.leave()
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _close() -> void:
	if is_instance_valid(_shell):
		_shell._end_run()
		_shell.free()
	_shell = null


func _open(run_seed: int = SEED) -> void:
	_close()
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.seed_source = func() -> int: return run_seed
	add_child(_shell)


# A solo run of `run_seed`, under the same sky every time.
func _run(run_seed: int = SEED) -> void:
	_forget()
	_open(run_seed)
	_shell.start_solo()
	_under_a_calm_sky()
	assert_eq(_shell.session.peer_ids().size(), 1, "one offline player")


func _under_a_calm_sky() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


# The lone player leaves by the raft, as the routes tell the shell; what the sea holds, as plain values.
func _sail() -> Array:
	_shell._on_route_started(RAFT, [1] as Array[int])
	var crossing := _shell.crossings[_shell.crossings.size() - 1] as Crossing
	var aboard: Array[String] = []
	for node: Node in crossing.find_children("*", "Creature", true, false):
		aboard.append(String((node as Creature).data.id))
	aboard.sort()
	return [crossing.plan.to_array(), aboard]


func test_solo_the_same_seed_meets_the_same_sea() -> void:
	_run()
	var first: Array = _sail()
	assert_gt((first[0] as Array)[1].size(), 0, "a sea with something in it")
	_run()
	assert_eq(_sail(), first, "the same run again")
	_run(SEED + 1)
	assert_ne(_sail(), first, "another run, another sea")


func test_solo_another_try_is_another_sea_and_the_same_for_everybody() -> void:
	_run()
	var tries: Array = [_sail(), _sail(), _sail()]
	assert_ne(tries[0], tries[1], "sent back to try again, the sea has changed")
	assert_ne(tries[1], tries[2])
	_run()
	assert_eq([_sail(), _sail(), _sail()], tries, "and it changes the same way in the same run")


func test_solo_a_run_put_down_meets_the_sea_it_would_have() -> void:
	_run()
	_sail()
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	_under_a_calm_sky()
	var number: int = Crossing.next_serial(_shell.session)
	assert_eq(number, 1, "one crossing so far")
	assert_true(RunSaveKeeper.of(_shell.session).save())
	RunSaveKeeper.of(_shell.session)._done = true
	var uncut: Array = _sail()
	_open()
	assert_true(_shell.go_on_solo())
	_under_a_calm_sky()
	assert_eq(_shell.travel.journey_index(), 2)
	assert_eq(Crossing.next_serial(_shell.session), number, "the crossings go on being counted")
	assert_eq(_sail(), uncut)


func test_the_key_of_a_sea() -> void:
	var own: int = SeaDice.seed_for(SEED, 2, RAFT, 0)
	assert_eq(SeaDice.seed_for(SEED, 2, RAFT, 0), own)
	for other: int in [SeaDice.seed_for(SEED + 1, 2, RAFT, 0), SeaDice.seed_for(SEED, 3, RAFT, 0), SeaDice.seed_for(SEED, 2, &"tarp_sail", 0), SeaDice.seed_for(SEED, 2, RAFT, 1)]:
		assert_ne(other, own)
	var record := RunRecord.new()
	assert_eq(SeaDice.for_launch(record, SEED, 2, RAFT).seed, own)
	assert_eq(SeaDice.for_launch(record, SEED, 2, RAFT).seed, SeaDice.seed_for(SEED, 2, RAFT, 1), "counted")
	assert_eq(SeaDice.for_launch(record, SEED, 3, RAFT).seed, SeaDice.seed_for(SEED, 3, RAFT, 0), "each island its own count")
	assert_eq(record.launched(), 3)


# A squall already on its way takes the squall's own dice out of the roll and nothing else.
func test_one_part_of_a_sea_moves_no_other() -> void:
	var route := GameState.content.get_entry(&"routes", RAFT) as RouteData
	var tuning: CrossingTuning = load("res://resources/crossing_tuning.tres") as CrossingTuning
	var squall := GameState.content.get_entry(WorldSky.WEATHER_TYPE, &"squall") as WeatherData
	var sharks: int = 0
	for run_seed: int in range(1, 41):
		var plans: Array[CrossingPlan] = []
		for how: int in 3:
			var sky := WorldSky.from_catalog(GameState.content)
			sky.start_at(DayClock.NIGHT_START_S + 10.0)
			if how == 1:
				sky.weather.pending = squall
				sky.weather.pending_in_s = 30.0
			var dice := RandomNumberGenerator.new()
			dice.seed = SeaDice.seed_for(run_seed, 2, RAFT, 0)
			plans.append(CrossingPlan.roll(route, DataEnums.DistanceBand.COAST, sky, dice, tuning, 3 if how == 2 else 1, 1))
		var has_shark := func(plan: CrossingPlan) -> bool:
			return plan.events.any(func(beat: RefCounted) -> bool: return (beat as CrossingBeat).kind == CrossingBeat.Kind.SHARK_PASS)
		for how: int in [1, 2]:
			assert_eq(plans[how].length_s, plans[0].length_s, "seed %d: the same length" % run_seed)
			assert_eq(has_shark.call(plans[how]), has_shark.call(plans[0]), "seed %d: a shark or none, as before" % run_seed)
		sharks += 1 if has_shark.call(plans[0]) else 0
	assert_between(sharks, 1, 39, "some seas have a shark and some do not")


func test_solo_the_plants_do_not_dodge_what_lay_on_the_last_island() -> void:
	var grown: Array[Array] = []
	for littered: bool in [false, true]:
		_run()
		if littered:
			var land: Array[Vector2i] = []
			land.assign(_shell.island.built.walk_distances_from(_shell.island.built.landing_cells()[0]).keys())
			for at: int in range(0, land.size(), 4):
				_shell.session.spawn_pickup(&"driftwood", 1, IslandLayout.cell_center(land[at]))
		else:
			for node: Node in _shell.session.pickups.get_children():
				node.free()
		_shell.travel.travel(_shell.travel.next_id())
		await wait_process_frames(3)
		var plants: Array[String] = []
		var ids: Array[StringName] = []
		for plant: ItemData in PlantLooks.plants():
			ids.append(plant.id)
		for node: Node in _shell.session.pickups.get_children():
			var item := node as WorldItem
			if item != null and ids.has(item.item_id):
				plants.append("%s %s" % [item.item_id, item.position])
		plants.sort()
		assert_gt(plants.size(), 0, "the coast cay has unknown plants")
		grown.append(plants)
	assert_eq(grown[1], grown[0])
