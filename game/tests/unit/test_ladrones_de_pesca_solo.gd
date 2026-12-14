extends GutTest
## ladrones-de-pesca (creatures-ai "Pelican", "Frigatebird"), with exactly 1 player, offline, on a reef
## with no bench: a lone player fishes with the line from the shore while a catch thief hovers over
## them. The real HandWork runs the wait; the line's dice and the bird's dice are set by the test.

const T := DataEnums.Terrain
const LINE: StringName = &"fishing_line"
const LURE: StringName = &"lure"

var settings_path: String = UserTmp.path("test_ladrones_de_pesca_solo_settings.cfg")
var tuning: FoodTuning = FoodTuning.standard()
var reef: FoodReef
var slot: int = -1


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	HandWork.roll = Callable()
	CatchThief.roll = Callable()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


func _spawner() -> CreatureSpawner:
	return reef.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


# Whether deep water lies within the line's reach of `cell` on the reef.
func _near_deep(cell: Vector2i) -> bool:
	var reach: int = tuning.line_reach_tiles
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			if reef.built().terrain.terrain_at(cell + Vector2i(dx, dy)) == T.DEEP:
				return true
	return false


func _edge_cell() -> Vector2i:
	var walk: Dictionary[Vector2i, int] = reef.built().walk_distances_from(reef.built().landing_cells()[0])
	var best := Vector2i(-1, -1)
	for cell: Vector2i in walk:
		# Dry ground: a player in the shallows swims, and a catch thief leaves a swimmer alone.
		if TerrainQuery.is_water(reef.built().terrain.terrain_at(cell)):
			continue
		if _near_deep(cell) and (best.x < 0 or walk[cell] < walk[best]):
			best = cell
	return best


# The lone player stands at deep water's edge with the line in hand, by day; the island's own catch
# thief (if one rolled in) is taken away, and a bird of `id` is set at a station one tile above them.
func _fisher_and(id: StringName) -> Creature:
	await reef.land(self, settings_path)
	var world: CreatureWorld = _spawner().world
	world.phase = DataEnums.DayPhase.DAY
	for creature: Creature in _spawner().creatures():
		if creature.brain is CatchThief:
			creature.get_parent().remove_child(creature)
			creature.queue_free()
	slot = reef.in_hand(LINE)
	var edge: Vector2i = _edge_cell()
	assert_gte(edge.x, 0, "the reef has dry ground within the line's reach of deep water")
	reef.stand_on(edge)
	assert_eq(reef.body.crafter.hand_work.verb_for(reef.body), HandWork.Verb.LINE)
	assert_false(CreatureWorld.is_swimming(reef.body), "the fisher stands on the shore")
	var at: Vector2 = reef.session.to_local(reef.body.global_position) + Vector2.UP * CatchThief.HOVER_OFFSET_TILES * CreatureNav.TILE
	var bird := reef.session.spawn_creature(_data(id), at)
	assert_not_null(bird)
	bird.set_physics_process(false)
	bird.world = world
	bird.nest = bird.position
	return bird


# The player holds the line for `seconds` while the bird is stepped beside them, then lets go for a
# second.
func _wait(bird: Creature, seconds: float) -> void:
	for i: int in roundi(seconds / FoodReef.STEP_S):
		reef.hold(FoodReef.STEP_S)
		bird.advance(FoodReef.STEP_S)
	reef.let_go()
	# A second with the line let go: a plunge (DIVE_S) is over by then.
	for i: int in 10:
		bird.advance(FoodReef.STEP_S)
	# The line wears one use a fish; the test keeps it whole so ten waits fit.
	reef.body.inventory.slots[slot].uses_left = (GameState.content.get_entry(&"items", LINE) as ItemData).durability


# The bird alone, the player idle, until it is at its station or watching again.
func _until_back(bird: Creature, limit_s: float) -> void:
	var left: float = limit_s
	while not [&"PERCH", &"WATCH"].has(bird.state_name()) and left > 0.0:
		bird.advance(FoodReef.STEP_S)
		left -= FoodReef.STEP_S


# Dice that hand out `values` in turn, then 0.99.
func _dice(values: Array[float]) -> Callable:
	var left: Array[float] = values.duplicate()
	return func() -> float: return float(left.pop_front()) if not left.is_empty() else 0.99


func _fish() -> int:
	return reef.body.inventory.count_id(tuning.cast_item_id)


func test_a_slow_lone_fisher_loses_three_of_ten_to_the_pelican() -> void:
	var bird := await _fisher_and(&"pelican")
	var work: HandWork = reef.body.crafter.hand_work
	var hold_s: float = work.hold_time_for(reef.body)
	assert_gt(hold_s, bird.data.windup_s, "a bare line's wait is longer than the pelican's watch")
	HandWork.roll = func() -> float: return 0.0
	CatchThief.roll = _dice([0.0, 0.5, 0.5, 0.1, 0.5, 0.5, 0.2, 0.5, 0.5, 0.5])
	for i: int in 10:
		_wait(bird, hold_s + 0.2)
	assert_eq(_fish(), 7, "seven fish landed")
	assert_eq(bird.brain.history.count(&"DIVE"), 3, "three taken")
	assert_eq(bird.state_name(), &"WATCH", "the pelican stays over the fisher")
	assert_true(bird.carried.is_empty(), "it swallows what it takes")
	assert_false(bird.brain.history.has(&"FLEE"), "the pelican never flees")


func test_the_lure_lands_the_fish_before_the_pelican_has_watched() -> void:
	var bird := await _fisher_and(&"pelican")
	var work: HandWork = reef.body.crafter.hand_work
	reef.body.inventory.add(LURE, 1)
	var hold_s: float = work.hold_time_for(reef.body)
	assert_lt(hold_s + 0.2, bird.data.windup_s, "the lure's wait is over before the pelican's watch")
	HandWork.roll = func() -> float: return 0.0
	CatchThief.roll = func() -> float: return 0.0
	_wait(bird, hold_s + 0.2)
	assert_eq(_fish(), 1, "reeled fast: the fish is the player's")
	assert_false(bird.brain.history.has(&"DIVE"))
	assert_eq(bird.state_name(), &"WATCH", "it came over all the same")


func test_by_night_the_pelican_stays_at_its_station() -> void:
	var bird := await _fisher_and(&"pelican")
	_spawner().world.phase = DataEnums.DayPhase.NIGHT
	var hold_s: float = reef.body.crafter.hand_work.hold_time_for(reef.body)
	HandWork.roll = func() -> float: return 0.0
	CatchThief.roll = func() -> float: return 0.0
	_wait(bird, hold_s + 0.2)
	assert_eq(_fish(), 1, "the night's fish is the player's")
	assert_eq(bird.state_name(), &"PERCH")
	assert_false(bird.brain.history.has(&"WATCH"))


func test_a_missed_bite_is_never_stolen_and_the_bait_holds() -> void:
	var bird := await _fisher_and(&"pelican")
	var hold_s: float = reef.body.crafter.hand_work.hold_time_for(reef.body)
	HandWork.roll = func() -> float: return 0.99
	var asked: Array[int] = [0]
	CatchThief.roll = func() -> float:
		asked[0] += 1
		return 0.0
	_wait(bird, hold_s + 0.2)
	assert_eq(_fish(), 0, "nothing bit")
	assert_eq(asked[0], 0, "the bird rolls only on a bite")


func test_the_frigatebird_takes_two_of_ten_and_each_theft_ends_its_visit() -> void:
	var bird := await _fisher_and(&"rabihorcado")
	assert_true(bird.brain is CatchThief, "the same machine as the pelican")
	var hold_s: float = reef.body.crafter.hand_work.hold_time_for(reef.body)
	assert_gt(hold_s, bird.data.windup_s)
	HandWork.roll = func() -> float: return 0.0
	CatchThief.roll = _dice([0.1, 0.5, 0.5, 0.5, 0.5, 0.15, 0.5, 0.5, 0.5, 0.5])
	var flees: int = 0
	for i: int in 10:
		_wait(bird, hold_s + 0.2)
		if bird.state_name() == &"FLEE":
			flees += 1
			assert_true(bird.carried.has(tuning.cast_item_id), "it carries the fish off")
			_until_back(bird, bird.data.steal_interval_s + 30.0)
			assert_true([&"PERCH", &"WATCH"].has(bird.state_name()), "back after its flight")
	assert_eq(_fish(), 8, "eight fish landed")
	assert_eq(flees, 2, "two taken, each one a visit ended")
	assert_eq(bird.brain.history.count(&"DIVE"), 2)
