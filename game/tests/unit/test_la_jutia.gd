extends GutTest
## la-jutia (crafting-inventory "A snare catches a hutía"), with exactly 1 player, offline, on a
## reef with no bench: the snare lists the hutía after the land crab, so a hutía that stood near a
## snare set in the scrub through enough night is raw hutía beside it at dawn, on el-lazo's odds,
## hold and wear, and taking it out is Pesca practice. The net still catches crabs only, and a snare
## that noted a crab and a hutía catches one of them, as the dawn's second roll picks.

const T := DataEnums.Terrain
const SNARE: StringName = &"snare"
const NET: StringName = &"net"
const CRAB: StringName = &"land_crab"
const CRAB_RAW: StringName = &"crab_raw"
const HUTIA: StringName = &"hutia"
const HUTIA_RAW: StringName = &"hutia_raw"
const TILE: float = 16.0
const STEP_S: float = 0.5

var settings_path: String = UserTmp.path("test_la_jutia_settings.cfg")
var tuning: FoodTuning = FoodTuning.standard()
var reef: FoodReef
var sky: ClimateState


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()
	sky = ClimateState.new()
	sky.phase = DataEnums.DayPhase.DAY


func after_each() -> void:
	TrapKeeper.roll = Callable()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# Puts one `id` with `uses` in the bag and in the hand.
func _in_hand(id: StringName, uses: int = -1) -> void:
	reef.body.inventory.add(id, 1, uses)
	for index: int in reef.body.inventory.slots.size():
		if reef.body.inventory.slots[index].item_id == id:
			reef.body.held_slot = index
			return


# The nearest walkable cell of `terrains` where nothing but the hand's work is in reach, or (-1, -1).
func _clear_ground(terrains: Array[DataEnums.Terrain]) -> Vector2i:
	var work: HandWork = reef.body.crafter.hand_work
	var walk: Dictionary[Vector2i, int] = reef.built().walk_distances_from(reef.built().landing_cells()[0])
	var cells: Array[Vector2i] = []
	for cell: Vector2i in walk:
		if terrains.has(reef.built().terrain.terrain_at(cell)):
			cells.append(cell)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return walk[a] < walk[b] or (walk[a] == walk[b] and (a.y < b.y or (a.y == b.y and a.x < b.x))))
	for cell: Vector2i in cells:
		reef.stand_on(cell)
		if reef.pick() == work:
			return cell
	return Vector2i(-1, -1)


# Sets the item in hand where the body stands: the whole hold, then let go. Returns the trap laid.
func _set_here() -> WorldItem:
	var work: HandWork = reef.body.crafter.hand_work
	var before: Array[WorldItem] = reef.pickups(SNARE) + reef.pickups(NET)
	reef.hold(work.hold_time_for(reef.body) + 0.2)
	reef.let_go()
	for item: WorldItem in reef.pickups(SNARE) + reef.pickups(NET):
		if not before.has(item):
			return item
	return null


func _keeper() -> TrapKeeper:
	var keeper := reef.session.get_node_or_null(NodePath(TrapKeeper.NODE_NAME)) as TrapKeeper
	if keeper != null:
		keeper.set_physics_process(false)
		keeper.climate = sky
	return keeper


# A creature `id` `tiles` to the right of `trap`, standing still.
func _creature_by(trap: WorldItem, id: StringName, tiles: float) -> Creature:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var creature := reef.session.spawn_creature(data, trap.position + Vector2(tiles * TILE, 0.0))
	creature.set_physics_process(false)
	return creature


# `seconds` of night pass for the keeper, then the dawn.
func _night_then_dawn(keeper: TrapKeeper, seconds: float) -> void:
	sky.phase = DataEnums.DayPhase.NIGHT
	for i: int in ceili(seconds / STEP_S):
		keeper.step(STEP_S)
	sky.phase = DataEnums.DayPhase.DAWN
	keeper.step(STEP_S)


func test_the_snare_lists_the_hutia_after_the_crab_and_the_net_does_not() -> void:
	assert_eq(_item(SNARE).trap_catches, [CRAB, HUTIA, &"raid_crab"] as Array[StringName], "the snare: the crab, the hutía, then the red crab")
	assert_eq(_item(NET).trap_catches, [CRAB, &"raid_crab"] as Array[StringName], "the net: crabs only, of either kind")
	assert_true(PracticaTuning.standard().trap_catches.has(HUTIA_RAW), "raw hutía out of a trap is practice")
	assert_true(PracticaTuning.standard().trap_catches.has(CRAB_RAW), "and the crab still is")
	var hutia := GameState.content.get_entry(&"creatures", HUTIA) as CreatureData
	assert_eq(hutia.loot, {HUTIA_RAW: 1} as Dictionary[StringName, int], "the catch is the hutía's loot")
	assert_string_contains(hutia.hint_es, "lazo armao de noche")
	assert_string_contains(hutia.hint_en, "snare set at night by its patch of brush")


func test_a_hutia_by_the_snare_at_night_is_meat_at_dawn() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	_in_hand(SNARE, 7)
	assert_gte(_clear_ground([T.SCRUB]).x, 0, "the reef has clear scrub")
	var trap: WorldItem = _set_here()
	assert_not_null(trap, "the snare is set in the scrub")
	if trap == null:
		return
	var keeper := _keeper()
	_creature_by(trap, HUTIA, 3.0)
	TrapKeeper.roll = func() -> float: return 0.1
	_night_then_dawn(keeper, tuning.trap_min_night_s + 1.0)
	var caught: Array[WorldItem] = reef.pickups(HUTIA_RAW)
	assert_eq(caught.size(), 1, "one raw hutía beside the snare")
	assert_eq(reef.pickups(CRAB_RAW).size(), 0, "and no crab")
	if caught.is_empty():
		return
	var meat: WorldItem = caught[0]
	assert_eq(meat.count, 1)
	assert_lt(meat.position.distance_to(trap.position), TILE, "beside it")
	assert_almost_eq(meat.harvest_hold_s, tuning.trap_take_hold_s, 0.001, "out of the noose: a 1 s hold")
	assert_eq(trap.uses_left, 6, "the catch wore it once")
	# Taking it out is Pesca practice.
	var xp: int = Practica.of(body).xp(DataEnums.Skill.FISHING)
	body.held_slot = -1
	body.global_position = reef.session.to_global(meat.position)
	reef.let_go()
	assert_eq(reef.pick(), meat.interactable, "standing on the meat, a press reaches it")
	reef.hold(tuning.trap_take_hold_s + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(HUTIA_RAW), 1, "the raw hutía is in the bag")
	assert_gt(Practica.of(body).xp(DataEnums.Skill.FISHING), xp, "a trap's catch is Pesca practice")


func test_the_net_does_not_take_a_hutia() -> void:
	await reef.land(self, settings_path)
	_in_hand(NET, 5)
	assert_gte(_clear_ground([T.BEACH]).x, 0, "the reef has a clear stretch of beach")
	var trap: WorldItem = _set_here()
	assert_not_null(trap, "the net is set on the beach")
	if trap == null:
		return
	var keeper := _keeper()
	_creature_by(trap, HUTIA, 1.0)
	TrapKeeper.roll = func() -> float: return 0.0
	_night_then_dawn(keeper, tuning.trap_min_night_s + 1.0)
	assert_eq(reef.pickups(HUTIA_RAW).size(), 0, "nothing beside the net")
	assert_eq(reef.pickups(CRAB_RAW).size(), 0, "no crab came")
	assert_eq(trap.uses_left, 5, "it keeps its uses")


func test_a_snare_that_noted_a_crab_and_a_hutia_catches_one_by_the_second_roll() -> void:
	await reef.land(self, settings_path)
	_in_hand(SNARE, 7)
	assert_gte(_clear_ground([T.SCRUB, T.DUNE, T.BEACH]).x, 0, "the reef has clear ground for a stake")
	var trap: WorldItem = _set_here()
	assert_not_null(trap)
	if trap == null:
		return
	var keeper := _keeper()
	_creature_by(trap, CRAB, 2.0)
	_creature_by(trap, HUTIA, -2.0)
	# The first roll is the chance, the second picks in the list's order: high is the hutía.
	var rolls: Array[float] = [0.1, 0.9]
	TrapKeeper.roll = func() -> float: return rolls.pop_front() if not rolls.is_empty() else 0.9
	_night_then_dawn(keeper, tuning.trap_min_night_s + 1.0)
	assert_eq(reef.pickups(HUTIA_RAW).size(), 1, "the high second roll is the hutía")
	assert_eq(reef.pickups(CRAB_RAW).size(), 0, "one noose, one catch")
	assert_eq(trap.uses_left, 6)
	# The next night both come again, and a low second roll is the crab.
	rolls.assign([0.1, 0.1])
	_night_then_dawn(keeper, tuning.trap_min_night_s + 1.0)
	assert_eq(reef.pickups(CRAB_RAW).size(), 1, "the low second roll is the crab")
	assert_eq(reef.pickups(HUTIA_RAW).size(), 1, "the first night's meat still lies there")
	assert_eq(trap.uses_left, 5)
