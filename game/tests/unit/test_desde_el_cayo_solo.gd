extends GutTest
## desde-el-cayo with exactly 1 player, offline (no hosting, no port, no second peer), through the shell: the
## crossing that leaves the coast cay, the run's second, can meet somebody (crossing "Encounters at sea"), and
## the one that leaves the sandbar never does. Both are ramp stage 0, which is what kept the second one empty.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RAFT: StringName = &"raft"
const CASTAWAY: StringName = &"naufrago"
const SEEDS: int = 200

var _shell: GameShell
var _path: String


func before_each() -> void:
	_path = UserTmp.path("test_desde_el_cayo_solo.cfg")
	_forget()
	NetManager.start_solo()
	_under_a_calm_sky()


func after_each() -> void:
	if is_instance_valid(_shell):
		_shell._end_run()
		_shell.free()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _under_a_calm_sky() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


# The plan a run of `run_seed` sails as one rider leaves the journey's island `left` by the raft: rolled, and
# then cleared by the cutter where the island closes the coast (island 2).
func _plan(run_seed: int, left: int) -> CrossingPlan:
	var route := GameState.content.get_entry(&"routes", RAFT) as RouteData
	var dice := RandomNumberGenerator.new()
	dice.seed = SeaDice.seed_for(run_seed, left, RAFT, 0)
	var rolled := CrossingPlan.roll(route, DataEnums.DistanceBand.COAST, WeatherManager.sky, dice, CrossingTuning.standard(), 1, Journey.stage(left), false, left)
	return CutterPass.applied(rolled, Journey.act(left) if Journey.act(left + 1) > Journey.act(left) else -1, CrossingTuning.standard())


# The encounters `plan` holds, by their piece ids.
func _met(plan: CrossingPlan) -> Array[StringName]:
	var found: Array[StringName] = []
	for encounter: EncounterTuning in CrossingTuning.standard().encounters:
		if plan.find_piece(CrossingTuning.standard().flotsam_items.find(encounter.piece_id)) >= 0:
			found.append(encounter.piece_id)
	return found


func test_the_second_crossing_is_the_first_that_meets_somebody() -> void:
	assert_eq([Journey.stage(1), Journey.stage(2)], [0, 0], "the two opening islands share a stage, so a stage cannot tell them apart")
	var crossings_met: Dictionary[int, int] = {1: 0, 2: 0, 3: 0}
	for run_seed: int in range(1, SEEDS + 1):
		for left: int in crossings_met:
			if not _met(_plan(run_seed, left)).is_empty():
				crossings_met[left] += 1
	assert_eq(crossings_met[1], 0, "nobody off the sandbar")
	# Dealt to 41% of them; the cutter's window takes about half.
	assert_between(crossings_met[2], int(SEEDS * 0.12), int(SEEDS * 0.35), "leaving the coast cay: %d of %d" % [crossings_met[2], SEEDS])
	assert_between(crossings_met[3], int(SEEDS * 0.25), int(SEEDS * 0.55), "and after it: %d of %d" % [crossings_met[3], SEEDS])


func test_solo_a_castaway_drifts_by_on_the_way_out_of_the_coast_cay() -> void:
	var run_seed: int = 1
	while run_seed < SEEDS and not _met(_plan(run_seed, 2)).has(CASTAWAY):
		run_seed += 1
	assert_lt(run_seed, SEEDS, "some run meets the castaway there")
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.seed_source = func() -> int: return run_seed
	add_child(_shell)
	_shell.start_solo()
	_under_a_calm_sky()
	assert_eq(_shell.session.peer_ids().size(), 1, "one offline player")
	_shell._on_route_started(RAFT, [1] as Array[int])
	assert_eq(_met((_shell.crossings[0] as Crossing).plan), [] as Array[StringName], "the first crossing meets nobody")
	_shell.travel.travel(_shell.travel.next_id())
	await wait_process_frames(3)
	_under_a_calm_sky()
	assert_eq(_shell.travel.journey_index(), 2)
	_shell._on_route_started(RAFT, [1] as Array[int])
	assert_has(_met((_shell.crossings[_shell.crossings.size() - 1] as Crossing).plan), CASTAWAY, "the second one does")
