extends GutTest
## el-rumbo-puesto with exactly 1 player, offline, through the real game: a heavy find that sailed with
## the raft is still there when a kept run is gone on with, and one used up since is not; the needle's
## choice holds once a crossing has left, whether a piece of it is then lost or found.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MOTOR: StringName = &"wreck_motor"

var tuning: SecretTuning = SecretTuning.standard()
var _shell: GameShell
var _path: String


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_el_rumbo_puesto.cfg")
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.seed_source = func() -> int: return 7
	add_child_autofree(_shell)
	_shell.start_solo()


func after_each() -> void:
	_shell._end_run()
	WeatherManager.stop()
	NetManager.leave()
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


# As the game closed with no warning and opened again, going on with the run.
func _close_and_go_on() -> void:
	assert_true(RunSaveKeeper.of(_shell.session).save())
	RunSaveKeeper.of(_shell.session)._done = true
	_shell.back_to_title()
	await wait_process_frames(2)
	assert_true(_shell.go_on_solo())
	await wait_process_frames(3)


func _sail_with_the_motor() -> void:
	_shell.session.set_meta(HeavyLoads.CARGO_META, {"items": [MOTOR] as Array[StringName]})
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.launched = 100.0
	result.maximum = 100.0
	result.integrity = 100.0
	_shell.travel._results.append(result)
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)


func _motors() -> Array[HeavyLoad]:
	var keeper := HeavyLoads.of(_shell.session)
	var site: Vector2 = IslandLayout.cell_center(_shell.travel.island.built.raft_site)
	return keeper.loads_near(site, MOTOR, 40.0)


func test_solo_a_heavy_find_that_sailed_is_there_on_going_on() -> void:
	await _sail_with_the_motor()
	assert_eq(_motors().size(), 1)
	await _close_and_go_on()
	assert_eq(_motors().size(), 1, "by the beached raft again")
	await _close_and_go_on()
	assert_eq(_motors().size(), 1, "and again, never twice over")


func test_solo_a_heavy_find_used_up_since_landing_is_not_given_back() -> void:
	await _sail_with_the_motor()
	var keeper := HeavyLoads.of(_shell.session)
	keeper.consume(_motors()[0])
	# One of the island's own, found since, does not stand in for it.
	keeper.lay(MOTOR, IslandLayout.cell_center(_shell.travel.island.built.raft_site))
	await _close_and_go_on()
	assert_eq(_motors().size(), 0)


func _to_island(index: int) -> void:
	while _shell.travel.history.current_index() < index:
		_shell.travel.travel(Journey.island_id(_shell.travel.history.current_index() + 1))
		await wait_process_frames(2)


func test_solo_the_needle_holds_when_the_compass_is_lost_after_leaving() -> void:
	await _to_island(3)
	var bag: Inventory = _shell.session.body(1).inventory
	bag.add(tuning.map_item_id, 1)
	bag.add(tuning.compass_item_id, 1)
	_shell.travel.lock_heading()
	bag.remove_id(tuning.compass_item_id, 1)
	assert_eq(_shell.travel.next_id(), tuning.cay_layout_id, "still bound for the cay")
	assert_eq(_shell.travel.departure_choice(), tuning.cay_layout_id)


func test_solo_the_needle_does_not_take_over_when_a_piece_is_found_after_leaving() -> void:
	await _to_island(3)
	var bag: Inventory = _shell.session.body(1).inventory
	bag.add(tuning.map_item_id, 1)
	var bound: StringName = _shell.travel.next_id()
	_shell.travel.lock_heading()
	bag.add(tuning.compass_item_id, 1)
	assert_eq(_shell.travel.next_id(), bound, "still bound where it left for")
	# The next island's choice is free again.
	_shell.travel.travel(bound)
	await wait_process_frames(2)
	assert_eq(_shell.travel.next_id(), tuning.cay_layout_id)
