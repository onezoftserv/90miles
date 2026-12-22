extends GutTest
## el-lazo (crafting-inventory "Setting a trap", "The net is set only on the sand", "A set trap is a
## pick-up", "The night a trap counts", "The dawn's catch", "A catch wears the trap", "A trap's catch
## is practice"), with exactly 1 player, offline, on a reef with no bench: a lone player sets the
## snare on the sand by a timed hold and takes it back with its uses; a land crab that came near it
## during enough night is a raw crab beside it at dawn on the dice's share, the snare wears a use a
## catch, and taking the crab out is Pesca practice.

const T := DataEnums.Terrain
const SNARE: StringName = &"snare"
const NET: StringName = &"net"
const KNIFE: StringName = &"knife"
const CRAB: StringName = &"land_crab"
const CRAB_RAW: StringName = &"crab_raw"
const TILE: float = 16.0
const STEP_S: float = 0.5

var settings_path: String = UserTmp.path("test_el_lazo_settings.cfg")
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
	HandWork.roll = Callable()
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


# Puts one `id` with `uses` in the bag and in the hand. Returns the slot.
func _in_hand(id: StringName, uses: int = -1) -> int:
	reef.body.inventory.add(id, 1, uses)
	for index: int in reef.body.inventory.slots.size():
		if reef.body.inventory.slots[index].item_id == id:
			reef.body.held_slot = index
			return index
	return -1


# The nearest walkable sand cell where nothing but the hand's work is in reach, or (-1, -1).
func _clear_sand(terrains: Array[DataEnums.Terrain] = [T.BEACH]) -> Vector2i:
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
	var before: Array[WorldItem] = reef.pickups(ToolVerbs.held_item(reef.body).id)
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


# A land crab `tiles` to the right of `trap`, standing still.
func _crab_by(trap: WorldItem, tiles: float) -> Creature:
	var data := GameState.content.get_entry(&"creatures", CRAB) as CreatureData
	var crab := reef.session.spawn_creature(data, trap.position + Vector2(tiles * TILE, 0.0))
	crab.set_physics_process(false)
	return crab


# `seconds` of night pass for the keeper, then the dawn.
func _night_then_dawn(keeper: TrapKeeper, seconds: float) -> void:
	sky.phase = DataEnums.DayPhase.NIGHT
	for i: int in ceili(seconds / STEP_S):
		keeper.step(STEP_S)
	sky.phase = DataEnums.DayPhase.DAWN
	keeper.step(STEP_S)


func test_the_numbers_are_data() -> void:
	for id: StringName in [SNARE, NET]:
		assert_true(_item(id).capabilities.has(DataEnums.Capability.TRAP), "%s traps" % id)
		assert_true(_item(id).trap_catches.has(CRAB), "%s catches the land crab" % id)
	assert_true(_item(NET).capabilities.has(DataEnums.Capability.NET_FISH), "the net still casts")
	assert_eq(tuning.trap_terrain, [T.BEACH, T.DUNE, T.SCRUB] as Array[DataEnums.Terrain], "where a stake goes in")
	assert_almost_eq(tuning.trap_set_hold_s, 1.5, 0.001)
	assert_almost_eq(tuning.trap_min_night_s, 60.0, 0.001, "the nasa's night")
	assert_almost_eq(tuning.trap_scan_s, 1.0, 0.001)
	assert_almost_eq(tuning.trap_reach_tiles, 8.0, 0.001)
	assert_almost_eq(tuning.trap_chance, 0.5, 0.001)
	assert_almost_eq(tuning.trap_take_hold_s, 1.0, 0.001)
	assert_eq(tuning.trap_wear, 1)
	assert_true(PracticaTuning.standard().trap_catches.has(CRAB_RAW), "a crab out of a trap is practice")
	var crab := GameState.content.get_entry(&"creatures", CRAB) as CreatureData
	assert_eq(crab.loot, {CRAB_RAW: 1} as Dictionary[StringName, int], "the catch is the crab's loot")
	var words := HudText.load_default()
	assert_eq(words.prompt_verb(&"trap_set", "es"), "Armar trampa con")
	assert_eq(words.prompt_verb(&"trap_set", "en"), "Set a trap with")


func test_one_player_sets_the_snare_and_takes_it_back() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	var slot: int = _in_hand(SNARE, 7)
	var sand: Vector2i = _clear_sand()
	assert_gte(sand.x, 0, "the reef has a clear stretch of beach")
	assert_eq(work.verb_for(body), HandWork.Verb.SET)
	assert_eq(work.prompt_id_for(body), &"trap_set")
	assert_eq(work.prompt_target(body, "es"), "Lazo", "the prompt names the trap")
	assert_eq(work.prompt_target(body, "en"), "Snare")
	assert_almost_eq(work.hold_time_for(body), tuning.trap_set_hold_s, 0.001)
	# Cut short, nothing is laid.
	reef.hold(tuning.trap_set_hold_s - 0.4)
	reef.let_go()
	assert_eq(body.inventory.count_id(SNARE), 1, "a hold cut short sets nothing")
	assert_eq(reef.pickups(SNARE).size(), 0)
	var trap: WorldItem = _set_here()
	assert_not_null(trap, "a snare lies where the player stood")
	assert_eq(body.inventory.count_id(SNARE), 0, "it left the hand")
	assert_true(body.inventory.slots[slot].is_empty())
	assert_eq(trap.uses_left, 7, "with the uses it had")
	assert_almost_eq(trap.position.distance_to(IslandLayout.cell_center(sand)), 0.0, 0.5)
	var keeper := _keeper()
	assert_not_null(keeper, "the session's keeper counts its nights")
	assert_eq(keeper.traps().size(), 1)
	assert_almost_eq(keeper.trap_of(trap).luck, Practica.fishing_factor(body), 0.0001, "its setter's Pesca luck")
	# Taking it back is the ordinary pick-up, uses and all.
	assert_eq(reef.pick(), trap.interactable, "standing on it, a press takes it")
	reef.hold(0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(SNARE), 1, "back in the bag")
	for held: InventorySlot in body.inventory.slots:
		if held.item_id == SNARE:
			assert_eq(held.uses_left, 7, "with its 7 uses")
	assert_eq(keeper.traps().size(), 0, "a trap taken back stops counting")


func test_not_in_the_water_and_not_with_any_tool() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	_in_hand(SNARE)
	reef.stand_on(reef.cell_of([T.SHALLOWS]))
	assert_eq(work.verb_for(body), HandWork.Verb.NONE, "no stake goes into the water")
	var sand: Vector2i = _clear_sand()
	assert_eq(work.verb_for(body), HandWork.Verb.SET)
	_in_hand(KNIFE)
	assert_eq(work.verb_for(body), HandWork.Verb.NONE, "a knife is no trap")
	body.held_slot = -1
	assert_eq(work.verb_for(body), HandWork.Verb.NONE, "nor is an empty hand")
	assert_gte(sand.x, 0)


func test_the_net_is_set_only_on_the_sand() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var work: HandWork = body.crafter.hand_work
	_in_hand(NET)
	reef.stand_on(reef.cell_of([T.SHALLOWS]))
	assert_eq(work.verb_for(body), HandWork.Verb.CAST, "in the shallows the net is cast")
	assert_gte(_clear_sand().x, 0)
	assert_eq(work.verb_for(body), HandWork.Verb.SET, "on the beach it is set for the night")
	assert_eq(work.prompt_target(body, "es"), "Atarraya")
	var trap: WorldItem = _set_here()
	assert_not_null(trap)
	assert_eq(trap.uses_left, _item(NET).durability, "a fresh net lies with all its uses")


func test_a_crab_by_the_snare_at_night_is_a_crab_at_dawn() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	_in_hand(SNARE, 7)
	assert_gte(_clear_sand().x, 0)
	var trap: WorldItem = _set_here()
	var keeper := _keeper()
	_crab_by(trap, 3.0)
	TrapKeeper.roll = func() -> float: return 0.1
	_night_then_dawn(keeper, tuning.trap_min_night_s + 1.0)
	var caught: Array[WorldItem] = reef.pickups(CRAB_RAW)
	assert_eq(caught.size(), 1, "one raw crab beside the snare")
	assert_true(reef.session.run_record.has_flag(RunRecord.HUNTED_FLAG), "lo-vivido-cuenta: the run remembers it")
	var crab: WorldItem = caught[0]
	assert_eq(crab.count, 1)
	assert_lt(crab.position.distance_to(trap.position), TILE, "beside it")
	assert_gt(crab.position.distance_to(trap.position), 1.0, "not on top of it")
	assert_almost_eq(crab.harvest_hold_s, tuning.trap_take_hold_s, 0.001, "out of the noose: a 1 s hold")
	assert_eq(trap.uses_left, 6, "the catch wore it once")
	assert_true(is_instance_valid(trap) and not trap.is_queued_for_deletion(), "it still lies there")
	# The next night starts from nothing: a dawn right after catches nothing.
	_night_then_dawn(keeper, 10.0)
	assert_eq(reef.pickups(CRAB_RAW).size(), 1, "the night and its visits started again")
	# Taking the crab out is Pesca practice.
	var xp: int = Practica.of(body).xp(DataEnums.Skill.FISHING)
	body.held_slot = -1
	body.global_position = reef.session.to_global(crab.position)
	reef.let_go()
	assert_eq(reef.pick(), crab.interactable, "standing on the crab, a press reaches it")
	reef.hold(tuning.trap_take_hold_s - 0.4)
	reef.let_go()
	assert_eq(body.inventory.count_id(CRAB_RAW), 0, "the hold cut short takes nothing")
	reef.hold(tuning.trap_take_hold_s + 0.2)
	reef.let_go()
	assert_eq(body.inventory.count_id(CRAB_RAW), 1, "the crab is in the bag")
	assert_gt(Practica.of(body).xp(DataEnums.Skill.FISHING), xp, "a trap's catch is Pesca practice")


func test_no_crab_near_no_catch() -> void:
	await reef.land(self, settings_path)
	_in_hand(SNARE, 7)
	assert_gte(_clear_sand().x, 0)
	var trap: WorldItem = _set_here()
	var keeper := _keeper()
	_crab_by(trap, tuning.trap_reach_tiles + 4.0)
	TrapKeeper.roll = func() -> float: return 0.0
	_night_then_dawn(keeper, 200.0)
	assert_eq(reef.pickups(CRAB_RAW).size(), 0, "a crab far off never came near it")
	assert_eq(trap.uses_left, 7, "and it keeps its uses")


func test_a_short_night_catches_nothing() -> void:
	await reef.land(self, settings_path)
	_in_hand(SNARE, 7)
	assert_gte(_clear_sand().x, 0)
	var trap: WorldItem = _set_here()
	var keeper := _keeper()
	_crab_by(trap, 1.0)
	TrapKeeper.roll = func() -> float: return 0.0
	_night_then_dawn(keeper, 30.0)
	assert_eq(reef.pickups(CRAB_RAW).size(), 0, "30 s of night are not enough")
	assert_eq(trap.uses_left, 7)


func test_the_dice_and_the_setters_luck() -> void:
	await reef.land(self, settings_path)
	_in_hand(SNARE, 7)
	assert_gte(_clear_sand().x, 0)
	var trap: WorldItem = _set_here()
	var keeper := _keeper()
	_crab_by(trap, 2.0)
	keeper.trap_of(trap).luck = 1.0
	TrapKeeper.roll = func() -> float: return 0.55
	_night_then_dawn(keeper, 70.0)
	assert_eq(reef.pickups(CRAB_RAW).size(), 0, "over the chance, the night brought nothing")
	assert_eq(trap.uses_left, 7, "and nothing wore it")
	keeper.trap_of(trap).luck = 1.2
	_night_then_dawn(keeper, 70.0)
	assert_eq(reef.pickups(CRAB_RAW).size(), 1, "a better fisher's luck: 0.6 beats 0.55")


func test_the_last_use_leaves_the_catch() -> void:
	await reef.land(self, settings_path)
	_in_hand(SNARE, 1)
	assert_gte(_clear_sand().x, 0)
	var trap: WorldItem = _set_here()
	var at: Vector2 = trap.position
	var keeper := _keeper()
	_crab_by(trap, 2.0)
	TrapKeeper.roll = func() -> float: return 0.0
	_night_then_dawn(keeper, 61.0)
	assert_true(not is_instance_valid(trap) or trap.is_queued_for_deletion(), "worn to nothing, the snare is gone")
	assert_eq(reef.pickups(SNARE).size(), 0)
	var caught: Array[WorldItem] = reef.pickups(CRAB_RAW)
	assert_eq(caught.size(), 1, "its catch stays")
	assert_lt(caught[0].position.distance_to(at), TILE, "where the snare was")
	assert_eq(keeper.traps().size(), 0)
