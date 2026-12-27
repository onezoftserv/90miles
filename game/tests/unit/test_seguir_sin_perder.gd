extends GutTest
## seguir-sin-perder with exactly 1 player, offline, through the game shell: going on with a kept run
## takes nothing the player still had, gives back nothing they used up, and puts the weather where it was.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const Ciclon := preload("res://tests/unit/test_el_ciclon_solo.gd")
const RAFT: StringName = &"raft"
const CAR: StringName = &"almendron"
const FOGON: StringName = &"raft_fogon"
const BOAT: StringName = &"bote_familia"
const MOTOR: StringName = &"wreck_motor"

var _shell: GameShell
var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_seguir_sin_perder.cfg")
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.port = 0
	_shell.seed_source = func() -> int: return 7
	add_child_autofree(_shell)


func after_each() -> void:
	_shell._end_run()
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	PartySave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _body() -> PlayerBody:
	return _shell.session.body(1)


func _bag(id: StringName) -> int:
	return _body().inventory.count_id(id)


func _lying(id: StringName) -> int:
	var found: int = 0
	for node: Node in _shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == id:
			found += item.count
	return found


func _keeper() -> RunSaveKeeper:
	return RunSaveKeeper.of(_shell.session)


# As the game closed with no warning and opened again, going on with the run.
func _close_and_go_on() -> void:
	assert_true(_keeper().save())
	_keeper()._done = true
	_shell.back_to_title()
	await wait_process_frames(2)
	assert_true(_shell.go_on_solo())
	await wait_process_frames(3)


func _result(route_id: StringName, launched: float, integrity: float) -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = route_id
	result.launched = launched
	result.maximum = 100.0
	result.integrity = integrity
	return result


func _sail(result: CrossingResult) -> void:
	_shell.travel._results.append(result)
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)


func _stacks(id: StringName, count: int) -> Array[InventorySlot]:
	var slot := InventorySlot.new()
	slot.item_id = id
	slot.count = count
	return [slot] as Array[InventorySlot]


# 1
func test_the_cajon_laid_round_a_raft_that_came_apart_is_there_on_going_on() -> void:
	_shell.start_solo()
	_shell.travel.stow_cargo(RAFT, _stacks(&"machete", 1))
	await _sail(_result(RAFT, 50.0, 20.0))
	assert_eq(_lying(&"machete"), 1, "laid round the site")
	await _close_and_go_on()
	assert_eq(_lying(&"machete") + _bag(&"machete"), 1)
	await _close_and_go_on()
	assert_eq(_lying(&"machete") + _bag(&"machete"), 1, "and again, never twice over")


# 3
func test_the_squall_comes_when_it_was_due() -> void:
	_shell.start_solo()
	var pressure: SquallPressure = WeatherManager.sky.weather.pressure
	pressure.broken = 1
	pressure.goal = SquallPressure.goal_for(pressure.tuning, pressure.run_seed, 1)
	pressure.value = pressure.goal - 0.5
	pressure.dry_left_s = 0.0
	var goal: float = pressure.goal
	await _close_and_go_on()
	assert_eq(pressure.broken, 1)
	assert_eq(pressure.goal, goal)
	assert_almost_eq(pressure.value, goal - 0.5, 0.4)
	assert_eq(pressure.dry_left_s, 0.0, "no opening grace again")


# 4
func test_what_does_not_fit_the_bag_is_laid_at_the_feet() -> void:
	_shell.start_solo()
	var bag: Inventory = _body().inventory
	for slot: InventorySlot in bag.slots:
		slot.clear()
		slot.item_id = &"rope"
		slot.count = 1
	bag.slots[0].item_id = &"jaba_amarrada"
	bag.slots[0].bundle = _stacks(&"machete", 1) + _stacks(&"caldero", 1) + _stacks(&"cancionero", 1)
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	# Four things laid down, the jaba opened into the room they left.
	for index: int in range(1, 5):
		_shell.session.spawn_pickup(&"rope", 1, _body().position)
		bag.slots[index].clear()
	var inside: Array[InventorySlot] = bag.slots[0].bundle
	bag.slots[0].clear()
	for index: int in inside.size():
		bag.slots[index] = inside[index]
	var ropes: int = _bag(&"rope") + _lying(&"rope")
	for again: int in 2:
		await _close_and_go_on()
		for id: StringName in [&"machete", &"caldero", &"cancionero"]:
			assert_eq(_bag(id) + _lying(id), 1, "%s, time %d" % [id, again])
		assert_eq(_bag(&"rope") + _lying(&"rope"), ropes)


# 5
func test_food_on_the_rack_and_the_sticks_and_a_set_pot_are_kept() -> void:
	_shell.start_solo()
	_body().inventory.add(&"fish_raw", 4)
	_body().inventory.add(&"caldero", 1)
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	var fish: int = _bag(&"fish_raw")
	_body().inventory.remove_id(&"fish_raw", 3)
	_body().inventory.remove_id(&"caldero", 1)
	var rack := Tendedero.new()
	_shell.session.add_child(rack)
	rack.item_id = &"fish_raw"
	rack.count = 1
	rack.spoil_left_s = 100.0
	var fire := Node2D.new()
	_shell.session.add_child(fire)
	var sticks := Asador.attach_to(fire)
	sticks.item_id = &"fish_raw"
	sticks.count = 1
	sticks.spoil_left_s = 100.0
	var pot := Caldero.attach_to(fire)
	pot.restore(true, [&"fish_raw"] as Array[StringName], false, [100.0] as Array[float])
	await _close_and_go_on()
	assert_eq(_bag(&"fish_raw"), fish)
	assert_eq(_bag(&"caldero"), 1)


func _stove() -> RaftStove:
	return _shell.session.get_node(NodePath("%s/%s" % [IslandTravel.RAFT_NAME, RaftStove.NODE_NAME])) as RaftStove


func _sail_with_a_pot_of_fish() -> void:
	_shell.start_solo()
	var result := _result(RAFT, 100.0, 100.0)
	result.fittings.append(FOGON)
	result.stove = {"lit": false, "burn_left_s": 0.0, "mounted": true,
			"ids": [&"fish_raw", &"fish_raw"] as Array[StringName], "spoiled": false, "fresh": [100.0, 100.0] as Array[float],
			"dish": &"fish_cooked", "portions": 2}
	await _sail(result)
	assert_eq(_stove().pot.ids().size(), 2)


# 6
func test_a_stew_eaten_since_landing_does_not_come_back() -> void:
	await _sail_with_a_pot_of_fish()
	_stove().pot.restore(true, [] as Array[StringName], false, [] as Array[float])
	for node: Node in _shell.session.pickups.get_children():
		if (node as WorldItem).item_id == &"fish_cooked":
			node.queue_free()
	await wait_process_frames(2)
	await _close_and_go_on()
	assert_true(_stove().pot.mounted, "the pot is still theirs")
	assert_eq(_stove().pot.ids(), [] as Array[StringName])
	assert_eq(_lying(&"fish_cooked"), 0)


# 6, 1
func test_a_stew_not_touched_is_still_on_the_stove() -> void:
	await _sail_with_a_pot_of_fish()
	for again: int in 2:
		await _close_and_go_on()
		assert_eq(_stove().pot.ids().size(), 2, "time %d" % again)
		assert_eq(_lying(&"fish_cooked"), 2, "the portions, time %d" % again)


# 7
func test_a_car_that_left_the_shore_is_not_there_again() -> void:
	_shell.start_solo()
	await _sail(_result(CAR, 100.0, 100.0))
	var routes := _shell.session.get_node(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes
	var car := routes.sightings.get(CAR) as RouteSighting
	assert_not_null(car, "it floats off the landing")
	if car == null:
		return
	car.set_care(car.freed, car.fed, true)
	await _close_and_go_on()
	routes = _shell.session.get_node(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes
	assert_false(routes.sightings.has(CAR))


# cada-tabla-su-aleta: closed with the car in pieces and its rider swimming still, the sea has it all the same.
func test_a_car_that_broke_at_sea_is_not_afloat_again() -> void:
	_shell.start_solo()
	var car := GameState.content.get_entry(&"routes", CAR) as RouteData
	var crossing := Crossing.launch(_shell.session, car, [1] as Array[int], 100.0, DataEnums.DistanceBand.COAST, RandomNumberGenerator.new())
	assert_eq(_keeper()._shared_cost()["flags"].has(car.sunk_flag), false, "whole, it is nobody's loss")
	crossing.integrity.hit(1000.0)
	assert_false(_shell.session.run_record.has_flag(car.sunk_flag), "the crossing is not over")
	await _close_and_go_on()
	assert_true(_shell.session.run_record.has_flag(car.sunk_flag))
	var rows: Array[ChainRouteEntryData] = []
	assert_true(IslandRoutes.closed_by_run(_shell.session.run_record, &"reef_traps", rows).has(CAR), "no island offers it")


# `raft`: the party comes ashore on the key on its raft; `ropes` are in the bag when it does.
func _to_the_storm_key(raft: bool = false, ropes: int = 0) -> void:
	Journey.use(Ciclon.storm_journey())
	ChainVariants.pin(Ciclon.CHAIN, &"")
	_shell.seed_source = func() -> int: return Ciclon.RUN_SEED
	_shell.start_solo()
	_shell.island.with_creatures = false
	if ropes > 0:
		_body().inventory.add(&"rope", ropes)
	if raft:
		_shell.travel._results.append(_result(RAFT, 100.0, 100.0))
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	assert_not_null(HurricaneKeeper.of(_shell.session))


# 8
func test_the_hurricane_keeps_the_time_left_of_its_warning() -> void:
	await _to_the_storm_key()
	WeatherManager.sky.weather.pending_in_s = 5.0
	await _close_and_go_on()
	var storm := HurricaneKeeper.of(_shell.session)
	assert_true(storm.is_warned() or storm.is_blowing())
	assert_lt(storm.warned_left_s(), 5.1)


# 8
func test_a_hurricane_that_passed_does_not_come_again() -> void:
	await _to_the_storm_key()
	var weather: WeatherCycle = WeatherManager.sky.weather
	var id: StringName = HurricaneKeeper.of(_shell.session).weather.id
	weather.start_weather(id)
	weather.call_off(id)
	await wait_process_frames(2)
	assert_true(HurricaneKeeper.of(_shell.session).gone)
	for again: int in 2:
		await _close_and_go_on()
		var storm := HurricaneKeeper.of(_shell.session)
		assert_false(storm.sea_closed(), "time %d" % again)
		assert_true(_shell.session.run_record.has_flag(HurricaneKeeper.PASSED_FLAG))


func _beached() -> Raft:
	var raft := _shell.session.get_node_or_null(NodePath(IslandTravel.RAFT_NAME)) as Raft
	return raft if raft != null and not raft.is_queued_for_deletion() else null


# The hurricane comes in, on the sky as it stands.
func _storm_comes() -> void:
	var weather: WeatherCycle = WeatherManager.sky.weather
	weather.start_weather(HurricaneKeeper.of(_shell.session).weather.id)
	await wait_process_frames(2)


# 11
func test_a_raft_tied_down_is_still_tied() -> void:
	await _to_the_storm_key(true, 2)
	_body().inventory.remove_id(&"rope", 2)
	_beached().tied = true
	WeatherManager.sky.weather.pending_in_s = 1.5
	var whole: float = _beached().integrity
	var ropes: int = _bag(&"rope") + _lying(&"rope")
	await _close_and_go_on()
	assert_true(_beached().tied, "no time left to tie it again")
	assert_eq(_bag(&"rope") + _lying(&"rope"), ropes, "the ropes stay spent")
	await _storm_comes()
	assert_not_null(_beached(), "it stands")
	if _beached() == null:
		return
	var hurt: float = _beached().integrity
	assert_lt(hurt, whole)
	for again: int in 2:
		await _close_and_go_on()
		assert_true(HurricaneKeeper.of(_shell.session).is_blowing(), "time %d" % again)
		assert_true(_beached() != null and _beached().tied, "time %d" % again)
		if _beached() != null:
			assert_eq(_beached().integrity, hurt, "the storm takes its share once")


func _routes() -> IslandRoutes:
	return _shell.session.get_node(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes


func _boat() -> RouteSighting:
	return _routes().sightings.get(BOAT) as RouteSighting


func _boat_ready() -> bool:
	return _routes().carrier_ready(GameState.content.get_entry(&"routes", BOAT) as RouteData)


func _boat_flag(lost: bool) -> bool:
	var route: RouteData = _boat().route
	return _shell.session.run_record.has_flag(route.storm_lost_flag() if lost else route.storm_tied_flag())


# 12
func test_the_family_boat_tied_down_still_carries_after_the_storm() -> void:
	await _to_the_storm_key()
	assert_true(_routes().tie_against_storm(BOAT))
	await _storm_comes()
	await _close_and_go_on()
	assert_true(_boat_ready() and _boat_flag(false), "while it blows")
	WeatherManager.sky.weather.call_off(HurricaneKeeper.of(_shell.session).weather.id)
	await wait_process_frames(2)
	assert_true(HurricaneKeeper.of(_shell.session).gone)
	for again: int in 2:
		await _close_and_go_on()
		assert_true(_boat_ready(), "time %d" % again)
		assert_true(_boat_flag(false), "time %d" % again)
		assert_false(_boat_flag(true))


# 12
func test_a_family_boat_the_storm_took_stays_taken() -> void:
	await _to_the_storm_key()
	await _storm_comes()
	assert_true(_boat().gone)
	for again: int in 2:
		await _close_and_go_on()
		assert_true(_boat().gone, "time %d" % again)
		assert_true(_boat_flag(true), "time %d" % again)


func _finds() -> int:
	var found: int = 0
	for find: HeavyLoad in HeavyLoads.of(_shell.session).loads:
		if find.item_id == MOTOR and find.brought and not find.consumed:
			found += 1
	return found


# 13
func test_what_came_with_a_raft_since_lost_still_lies_by_its_site() -> void:
	Journey.use(Ciclon.storm_journey())
	ChainVariants.pin(Ciclon.CHAIN, &"")
	_shell.seed_source = func() -> int: return Ciclon.RUN_SEED
	_shell.start_solo()
	_shell.island.with_creatures = false
	_shell.session.set_meta(HeavyLoads.CARGO_META, {"items": [MOTOR] as Array[StringName]})
	_shell.travel.stow_cargo(RAFT, _stacks(&"machete", 1))
	var result := _result(RAFT, 100.0, 100.0)
	result.fittings.append(&"raft_cajon")
	await _sail(result)
	await _storm_comes()
	assert_null(_beached(), "the storm smashed it")
	assert_eq(_finds(), 1)
	assert_eq(_lying(&"machete"), 1)
	for again: int in 2:
		await _close_and_go_on()
		assert_null(_beached(), "time %d" % again)
		assert_eq(_finds(), 1, "the motor, time %d" % again)
		assert_eq(_lying(&"machete") + _bag(&"machete"), 1, "the machete, time %d" % again)


# 9: the friend's part, put on the one body there is here.
func test_coming_back_to_the_party_keeps_the_downed_seconds_bought() -> void:
	_shell.settings.name_asked = true
	_shell.settings.save()
	_shell.show_title()
	_shell.start_host()
	assert_true(_shell.session.begin_run())
	var saving := _keeper() as PartySaveKeeper
	var body := _body()
	var bonus: float = body.meters.downed_bonus_s
	body.boost_downed_s = 10.0
	var id: String = _shell.session.player_id_of(1)
	saving._arrival["players"][id] = saving._row(body)
	body.boost_downed_s = 0.0
	saving._away[id] = true
	# The one body there is here is watched already: a friend's would not be yet.
	for sig: Signal in [body.meters.last_stand_changed, body.meters.died]:
		for each: Dictionary in sig.get_connections():
			if (each["callable"] as Callable).get_object() == saving:
				sig.disconnect(each["callable"])
	saving._on_player_spawned(1, body)
	assert_eq(body.meters.downed_bonus_s, bonus + 10.0)


# 10
func test_a_player_down_comes_back_down_with_the_seconds_they_had() -> void:
	_shell.settings.name_asked = true
	_shell.settings.save()
	_shell.show_title()
	_shell.start_host()
	assert_true(_shell.session.begin_run())
	await wait_process_frames(2)
	var meters := _body().meters
	meters.solo = false
	meters.health = 0.0
	meters.downed = true
	meters.downed_time_left_s = 2.0
	assert_true(_keeper().save(false))
	_keeper()._done = true
	_shell.back_to_title()
	await wait_process_frames(2)
	assert_true(_shell.go_on_group())
	_shell._begin_party_run()
	assert_true(_body().meters.downed)
	assert_lt(_body().meters.downed_time_left_s, 2.1)


func test_a_run_kept_before_loads() -> void:
	_shell.start_solo()
	await _sail(_result(RAFT, 100.0, 100.0))
	assert_true(_keeper().save())
	_keeper()._done = true
	_shell.back_to_title()
	var save := _shell.run_save()
	var kept: Dictionary = save.read()
	for key: String in ["squall", "storm_passed", "carriers_gone", "pots_counted", "raft_tied", "storm_carriers"]:
		(kept["now"] as Dictionary).erase(key)
	assert_true(save.write(kept["arrival"], kept["now"], false))
	await wait_process_frames(2)
	assert_true(_shell.go_on_solo())
	assert_eq(_shell.travel.history.current_index(), 2)
	await wait_process_frames(4)


# cada-oficio-cumple: the raw hutía of a run kept before it spoiled has no freshness written down. It begins
# fresh the day the run goes on, not rotten; what this build kept rotten stays so.
func test_meat_kept_before_it_spoiled_is_not_rotten_on_going_on() -> void:
	_shell.start_solo()
	for id: StringName in [&"hutia_raw", &"fish_raw"]:
		_body().inventory.add(id, 1, -1, 0.0)
	RunSaveKeeper.of(_shell.session).begin()
	assert_true(_keeper().save())
	_keeper()._done = true
	_shell.back_to_title()
	await wait_process_frames(2)
	var save := _shell.run_save()
	var kept: Dictionary = save.read()
	for stack: Dictionary in kept["arrival"]["bag"]:
		if stack[&"item_id"] == &"hutia_raw":
			stack.erase(RunSnapshot.SPOILS)
	assert_true(save.write(kept["arrival"], kept["now"], false))
	assert_true(_shell.go_on_solo())
	var found: Dictionary[StringName, float] = {}
	for slot: InventorySlot in _body().inventory.slots:
		if not slot.is_empty():
			found[slot.item_id] = slot.spoil_left_s
	assert_gt(found[&"hutia_raw"], 890.0, "nobody's meat rots because the game was updated")
	assert_eq(found[&"fish_raw"], 0.0, "what was rotten is rotten")
	await wait_process_frames(4)


# --- what was said ------------------------------------------------------------------------------------------

# la-ultima-lectura: the still is explained twice a run, one left for another day included: what this run read is kept,
# how many times it was said is not.
func test_solo_the_still_is_not_explained_again_in_a_run_taken_up_again() -> void:
	_shell.start_solo()
	var voices: MeterVoices = _shell.find_children("*", "MeterVoices", true, false)[0]
	assert_true(voices._has_ways_left(MeterVoices.STILL_HINT_KEY, _body()), "nobody has said it")
	for line: DialogueLineData in voices.lines.pool(MeterVoices.STILL_HINT_KEY):
		VoiceTurns.turn(_shell.session.world_state, _body().look_slot, MeterVoices.CONTENT_ID, MeterVoices.CONTENT_ID, MeterVoices.STILL_HINT_KEY, GameState.content)
		RecuerdosKeeper.of(_shell.session).note_said([line.id] as Array[StringName])
	assert_false(voices._has_ways_left(MeterVoices.STILL_HINT_KEY, _body()))
	await _close_and_go_on()
	voices = _shell.find_children("*", "MeterVoices", true, false)[0]
	assert_eq(VoiceTurns.times(_shell.session.world_state, _body().look_slot, MeterVoices.CONTENT_ID, MeterVoices.CONTENT_ID, MeterVoices.STILL_HINT_KEY, GameState.content), 0, "the count is not kept")
	assert_false(voices._has_ways_left(MeterVoices.STILL_HINT_KEY, _body()), "and it was read all the same")
