extends GutTest
## la-nasa (crafting-inventory "Ground craft in hand", "Trap"), with exactly 1 player, offline, on a
## reef with no bench: a lone player with the rope in hand and two sticks sets a trap on the beach,
## baits it with the food in hand, and at dawn takes what the bait's row brings; the bait lies in the
## trap as food on the ground, so whatever steals food can rob it, and a robbed trap says so.

const NASA: StringName = &"nasa"
const NIGHT: DataEnums.DayPhase = DataEnums.DayPhase.NIGHT
const DAWN: DataEnums.DayPhase = DataEnums.DayPhase.DAWN

var settings_path: String = UserTmp.path("test_la_nasa_settings.cfg")
var tuning: FoodTuning = FoodTuning.standard()
var reef: FoodReef


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()
	Nasa.roll = func() -> float: return 0.0


func after_each() -> void:
	Nasa.roll = Callable()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# A trap set by the whole hold on the first landing cell, stepped by hand under its own sky.
func _set_trap() -> Nasa:
	var body := reef.body
	var recipe := GameState.content.get_entry(&"recipes", NASA) as RecipeData
	body.inventory.add(&"driftwood", 2)
	reef.in_hand(&"rope")
	reef.stand_on(reef.built().landing_cells()[0])
	assert_eq(body.crafter.ground_recipe(body.position), recipe, "the rope in hand offers the trap")
	reef.hold(recipe.time_s)
	reef.let_go()
	var traps: Array[Node2D] = reef.structures(NASA)
	assert_eq(traps.size(), 1, "one trap on the beach")
	if traps.is_empty():
		return null
	var trap := traps[0] as Nasa
	trap.set_physics_process(false)
	trap.climate = ClimateState.new()
	return trap


func _night_then_dawn(trap: Nasa, night_s: float) -> void:
	trap.climate.phase = NIGHT
	trap.advance(night_s)
	trap.climate.phase = DAWN
	trap.advance(0.1)


func test_the_bait_table_names_real_items() -> void:
	assert_gt(tuning.nasa_rows.size(), 1)
	var has_default: bool = false
	for row: NasaRow in tuning.nasa_rows:
		has_default = has_default or row.bait_id.is_empty()
		assert_true(GameState.content.has_entry(&"items", row.catch_id), String(row.catch_id))
		if not row.bait_id.is_empty():
			var bait := GameState.content.get_entry(&"items", row.bait_id) as ItemData
			assert_true(bait != null and bait.tags.has(DataEnums.ItemTag.FOOD), "%s is food" % row.bait_id)
		assert_between(row.chance, 0.0, 1.0)
		assert_lte(row.count_min, row.count_max)
	assert_true(has_default, "any other food has a row")
	assert_eq(tuning.nasa_row(&"fish_raw").catch_id, &"lobster")
	assert_eq(tuning.nasa_row(&"conch").bait_id, &"", "a bait with no row of its own gets the default")


func test_the_trap_needs_the_rope_in_hand() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	body.inventory.add(&"driftwood", 2)
	body.inventory.add(&"rope", 1)
	reef.stand_on(reef.built().landing_cells()[0])
	assert_null(body.crafter.ground_recipe(body.position), "carried but not in hand: nothing is offered")
	reef.in_hand(&"driftwood", 0)
	reef.let_go()
	assert_null(body.crafter.ground_recipe(body.position), "wood in hand is not the rope")


func test_one_player_sets_baits_and_checks_at_dawn() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var trap := _set_trap()
	if trap == null:
		return
	assert_eq(body.inventory.count_id(&"rope"), 0, "the rope went into it")
	assert_eq(body.inventory.count_id(&"driftwood"), 0)
	assert_eq(trap.point_prompt(body), &"", "empty hands: nothing to do with an empty trap")
	reef.in_hand(&"fish_raw", 2)
	assert_eq(trap.point_prompt(body), Nasa.PROMPT_BAIT)
	assert_eq(trap.prompt_target(body, "es"), "Pescado crudo")
	trap.interactable.interacted.emit(body)
	assert_eq(trap.state, Nasa.State.BAITED)
	assert_eq(body.inventory.count_id(&"fish_raw"), 1, "one unit is the bait")
	assert_eq(reef.pickups(&"fish_raw").size(), 1, "the bait lies in the trap as food on the ground")
	assert_eq(reef.pick(), trap.interactable, "the trap is pressed before the bait in it")
	# A dawn with too little night behind it settles nothing.
	_night_then_dawn(trap, tuning.nasa_min_night_s * 0.5)
	assert_eq(trap.state, Nasa.State.BAITED)
	trap.climate.phase = DataEnums.DayPhase.DAY
	trap.advance(1.0)
	_night_then_dawn(trap, tuning.nasa_min_night_s)
	assert_eq(trap.state, Nasa.State.FULL)
	assert_eq(trap.catch_id, &"lobster", "fish brings lobster")
	assert_eq(trap.catch_count, 1)
	await wait_process_frames(2)
	assert_eq(reef.pickups(&"fish_raw").size(), 0, "the bait is gone")
	assert_eq(trap.point_prompt(body), Nasa.PROMPT_TAKE)
	assert_almost_eq(trap.point_hold(body), tuning.nasa_take_hold_s, 0.001)
	trap.interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"lobster"), 1)
	assert_eq(trap.state, Nasa.State.EMPTY, "ready for the next night")


func test_a_bad_night_brings_nothing_and_rotten_bait_brings_more() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var trap := _set_trap()
	if trap == null:
		return
	Nasa.roll = func() -> float: return 0.99
	reef.in_hand(&"fish_raw")
	trap.interactable.interacted.emit(body)
	_night_then_dawn(trap, tuning.nasa_min_night_s)
	assert_eq(trap.state, Nasa.State.EMPTY, "the row's odds failed: the bait is eaten and nothing is there")
	assert_eq(trap.catch_count, 0)
	Nasa.roll = func() -> float: return 0.0
	var slot: int = reef.in_hand(&"fish_raw")
	body.inventory.slots[slot].spoil_left_s = 0.0
	trap.interactable.interacted.emit(body)
	_night_then_dawn(trap, tuning.nasa_min_night_s)
	assert_eq(trap.state, Nasa.State.FULL)
	assert_eq(trap.catch_count, 1 + tuning.nasa_spoiled_bait_extra, "podrido bait is the better bait")


func test_stolen_bait_leaves_the_trap_robbed_and_the_thieves_can_find_it() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var trap := _set_trap()
	if trap == null:
		return
	reef.in_hand(&"sea_grapes", 2)
	trap.interactable.interacted.emit(body)
	var bait: WorldItem = trap.get(&"_bait") as WorldItem
	assert_not_null(bait)
	var spawner := reef.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_true(spawner.world.food_pickups().has(bait), "the bait is food the night's thieves look for")
	# A thief takes it the way the crabs do.
	assert_eq(spawner.world.take_from_pickup(bait, 1), 1)
	trap.climate.phase = NIGHT
	trap.advance(0.1)
	assert_eq(trap.state, Nasa.State.ROBBED)
	_night_then_dawn(trap, tuning.nasa_min_night_s)
	assert_eq(trap.state, Nasa.State.ROBBED, "dawn brings nothing to a robbed trap")
	assert_eq(trap.point_prompt(body), Nasa.PROMPT_BAIT, "it can be baited again")
	trap.interactable.interacted.emit(body)
	assert_eq(trap.state, Nasa.State.BAITED)
	# Taking the bait back.
	assert_eq(trap.point_prompt(body), Nasa.PROMPT_UNBAIT)
	trap.interactable.interacted.emit(body)
	assert_eq(trap.state, Nasa.State.EMPTY)
	assert_eq(body.inventory.count_id(&"sea_grapes"), 1)
