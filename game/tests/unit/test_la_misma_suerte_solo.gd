extends GutTest
## la-misma-suerte with exactly 1 player, offline (no hosting, no port, no second peer), through the shell: two
## trips with one number bring the same fish, the same bites, the same bad cans and the same dawns, whatever order
## they are done in; another number brings others; and leaving a run and going on with it is not a second roll. The
## sandbar's creatures are there from the first frame, as before: alone there is no lobby to wait for.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const SEED: int = 7
const NET: StringName = &"net"
const SPEAR: StringName = &"spear"
const LINE: StringName = &"fishing_line"
const CAN: StringName = &"canned_food"
const RAW_FISH: StringName = &"fish_raw"
const CRAB: StringName = &"land_crab"
const CRAB_RAW: StringName = &"crab_raw"
const CASTS: int = 10

var _shell: GameShell
var _path: String
var _tuning: FoodTuning = FoodTuning.standard()


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_la_misma_suerte_solo.cfg")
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


func _run(run_seed: int = SEED) -> void:
	_forget()
	_open(run_seed)
	_shell.start_solo()
	_settle()


# The lone player held still, wading with deep water two tiles off, whatever island they are on.
func _settle() -> void:
	WeatherManager.stop()
	assert_eq(_shell.session.peer_ids().size(), 1, "one offline player")
	var body := _body()
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	var water := GridTerrain.new()
	water.default_terrain = T.SHALLOWS
	water.cells[body.cell() + Vector2i(2, 0)] = T.DEEP
	body.terrain = water


func _body() -> PlayerBody:
	return _shell.session.body(1)


# `id` alone in the bag, and in the hand.
func _in_hand(id: StringName) -> void:
	for slot: InventorySlot in _body().inventory.slots:
		slot.clear()
	_body().inventory.add(id, 1)
	_body().held_slot = 0
	_body().meters.energy = 100.0


# What comes up, `times` times, with `id` in the hand.
func _fish(id: StringName, times: int, verb: HandWork.Verb) -> Array[int]:
	var up: Array[int] = []
	for each: int in times:
		_in_hand(id)
		assert_eq(_body().crafter.hand_work.work(_body()), verb)
		up.append(_body().inventory.count_id(RAW_FISH))
	return up


func _casts(times: int = CASTS) -> Array[int]:
	return _fish(NET, times, HandWork.Verb.CAST)


func _lines(times: int = 5) -> Array[int]:
	return _fish(LINE, times, HandWork.Verb.LINE)


# Whether each of `times` cans was bad.
func _cans(times: int = 3) -> Array[bool]:
	var bad: Array[bool] = []
	for each: int in times:
		_in_hand(CAN)
		_body().inventory.add(&"knife", 1)
		_body().meters.set_status(DataEnums.Status.POISON, false)
		_body().meters.hunger = 20.0
		assert_true(_shell.session.use_for(1, 0, 0, 0), "eaten")
		bad.append(_body().meters.has_status(DataEnums.Status.POISON))
	_body().meters.set_status(DataEnums.Status.POISON, false)
	return bad


# The crabs at `times` dawns by a snare a crab came to every night.
func _dawns(times: int = 6) -> Array[int]:
	var session := _shell.session
	var keeper := TrapKeeper.of(session)
	keeper.set_physics_process(false)
	var trap := session.spawn_pickup(&"snare", 1, _body().position)
	keeper.add_trap(trap)
	var caught: Array[int] = []
	for each: int in times:
		var set_trap := keeper.trap_of(trap)
		if set_trap == null:
			break
		set_trap.night_s = _tuning.trap_min_night_s
		set_trap.seen.assign([CRAB])
		var before: int = _lying(CRAB_RAW)
		keeper.dawn()
		caught.append(_lying(CRAB_RAW) - before)
	return caught


func _lying(id: StringName) -> int:
	var count: int = 0
	for node: Node in _shell.session.pickups.get_children():
		if (node as WorldItem).item_id == id and not node.is_queued_for_deletion():
			count += (node as WorldItem).count
	return count


func test_solo_two_trips_with_one_number_whatever_the_order() -> void:
	_run()
	var first: Array = [_casts(), _lines(), _cans(), _dawns()]
	_run()
	var dawns: Array[int] = _dawns()
	var cans: Array[bool] = _cans()
	var casts: Array[int] = _casts(4)
	_fish(SPEAR, 3, HandWork.Verb.SPEAR)
	var lines: Array[int] = _lines()
	casts.append_array(_casts(CASTS - 4))
	assert_eq([casts, lines, cans, dawns], first)
	assert_true(casts.any(func(fish: int) -> bool: return fish > 0) and casts.any(func(fish: int) -> bool: return fish == 0), "%s: some of each" % str(casts))
	_run(SEED + 1)
	assert_ne([_casts(), _lines(), _cans(), _dawns()], first, "another number")


func test_solo_eating_the_raw_fish_does_not_change_the_casts() -> void:
	_run()
	var first: Array[int] = _casts()
	_run()
	_in_hand(RAW_FISH)
	_body().meters.hunger = 20.0
	assert_true(_shell.session.use_for(1, 0, 0, 0))
	assert_eq(_casts(), first)


func test_solo_going_on_with_a_run_is_not_a_second_roll() -> void:
	_run()
	_casts(2)
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	_settle()
	assert_eq(_shell.travel.journey_index(), 2)
	var casts: Array[int] = _casts()
	assert_true(RunSaveKeeper.of(_shell.session).save())
	RunSaveKeeper.of(_shell.session)._done = true
	_open()
	assert_true(_shell.go_on_solo())
	_settle()
	assert_eq(_shell.travel.journey_index(), 2)
	assert_eq(_casts(), casts, "the cast you did not like is the cast you get")
	# What was rolled on the island before is kept too.
	assert_eq(_shell.session.run_record.rolls.get("1|0|cast"), 2)
	_run()
	assert_eq(_shell.session.run_record.rolls.size(), 0, "a new run counts from the start")


func test_solo_the_boas_coils_and_the_bird_roll_by_the_run() -> void:
	var seconds: Array[Array] = []
	for trip: int in 2:
		_run()
		if trip == 1:
			_casts(3)
		var rolled: Array[float] = []
		for second: int in 4:
			rolled.append(HiddenAmbush.new()._roll(_body()))
			rolled.append(CatchThief._roll(_body()))
		seconds.append(rolled)
	assert_eq(seconds[1], seconds[0])


func test_solo_two_openings_of_the_sky_never_share_a_spot() -> void:
	var views: Array[Array] = []
	for trip: int in 2:
		_run()
		var opened: Array[int] = []
		for opening: int in 4:
			opened.append(RunDice.step_of(_shell.session, _body(), LeccionRole.LESSON_ACT, LeccionRole.VIEW_BASE))
		assert_eq(opened, range(opened[0], opened[0] + 4), "one step on each time")
		views.append(opened)
	assert_eq(views[1], views[0])


# --- each roll through its own use, in two trips with one number --------------------------------------

# `use` in a trip with `run_seed`, under other dice of the machine's each time.
func _trip(run_seed: int, machine: int, use: Callable) -> Array:
	_run(run_seed)
	seed(machine)
	return use.call()


func _one_number_and_another(use: Callable) -> void:
	var first: Array = _trip(SEED, 1, use)
	assert_eq(_trip(SEED, 2, use), first, "one number")
	assert_ne(_trip(SEED + 1, 1, use), first, "another number")


func test_solo_the_gift_at_sea_is_the_runs() -> void:
	_one_number_and_another(func() -> Array:
		var gifts: Array = []
		for launch: int in 6:
			var session := _shell.session
			var crossing := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 60.0)
			# As the game's launch deals it (GameShell, Crossing.launch).
			crossing.sea_seed = SeaDice.for_launch(session.run_record, _shell.travel.run_seed(), 1, &"raft").seed
			for slot: InventorySlot in _body().inventory.slots:
				slot.clear()
			assert_true(crossing.encounter_of(&"naufrago").take(crossing, 1))
			gifts.append(_body().inventory.slots[0].item_id)
			crossing.free()
		return gifts)


func test_solo_a_texts_random_page_is_the_runs() -> void:
	_one_number_and_another(func() -> Array:
		var note := GameState.content.get_entry(&"items", &"nota_llegaste_tarde") as TextData
		assert_eq(note.pick_mode, TextData.PickMode.RANDOM_ONE)
		var pages: Array = []
		for reading: int in 8:
			var shown: Array[TextEntryData] = Lectura.of(_shell.session).read(_body(), note)
			assert_eq(shown.size(), 1)
			pages.append(shown[0].id)
		return pages)


func test_solo_the_sky_of_the_lesson_is_the_runs() -> void:
	_one_number_and_another(func() -> Array:
		var leccion := NpcKeeper.of(_shell.session).leccion
		var views: Array = []
		for opening: int in 3:
			leccion._open_sky(_body(), LeccionTuning.SkyMode.TEACHER)
			views.append(leccion.offered["view"])
		return views)


func test_solo_the_fish_trap_at_dawn_is_the_runs() -> void:
	_one_number_and_another(func() -> Array:
		var trap := Nasa.new()
		_shell.session.add_child(trap)
		trap.set_physics_process(false)
		var dawns: Array = []
		for dawn: int in 10:
			trap.state = Nasa.State.BAITED
			trap.bait_id = CRAB_RAW
			trap.settle()
			dawns.append([trap.state, trap.catch_count])
		return dawns)


func test_solo_the_chests_note_is_the_runs() -> void:
	_one_number_and_another(func() -> Array:
		var entries: Array = []
		for opening: int in 6:
			var chest := Chest.new()
			chest.note_id = &"nota_llegaste_tarde"
			_shell.session.add_child(chest)
			chest._on_interacted(_body())
			assert_true(chest.opened)
			entries.append(chest.entry_id)
			chest.free()
		return entries)


# coop-networking "Players in seat order before a die", solo: the one player is the one picked, and the dice are the
# ones the lightning had before this change.
func test_solo_the_lightning_falls_where_it_did_for_the_number_and_the_place() -> void:
	var storm := func() -> Array:
		var session := _shell.session
		var keeper := LightningKeeper.new()
		session.add_child(keeper)
		keeper.setup(session, GameState.content.get_entry(&"weather", &"rayos") as WeatherData, [], Vector2i(40, 30), 5)
		keeper.set_process(false)
		keeper.view.set_process(false)
		var ground := GridTerrain.new()
		ground.default_terrain = T.SCRUB
		_body().terrain = ground
		_body().position = IslandLayout.cell_center(Vector2i(14, 10))
		var bolts: Array = []
		for bolt: int in 3:
			bolts.append(keeper.next_gap())
			assert_eq(keeper.aim(), _body().position)
		assert_eq(keeper.pick_dice.seed, hash([_shell.travel.run_seed(), 5, LightningKeeper.PICK_SALT]))
		keeper.free()
		return bolts
	_one_number_and_another(storm)


func test_solo_the_sandbar_has_one_patrol_boat() -> void:
	_run()
	await wait_process_frames(2)
	var spawner := _shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_eq(spawner.creatures(&"patrol_boat").size(), 1)


func test_solo_the_sandbar_is_alive_from_the_first_frame() -> void:
	_run()
	await wait_process_frames(2)
	var spawner := _shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_false(spawner.creatures(&"seagull").is_empty())
	assert_true(spawner.is_physics_processing())
