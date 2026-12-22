extends GutTest
## la-nevera with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell (crafting-inventory "The cooler", "A structure names its take-down verb"; island-generation
## "The tour boat's cooler"). The lone player lands on the mangrove key in its standard look as
## island 3, finds the empty cooler beside the tour boat and takes it. With it in hand, a 1 s hold
## sets it down open where they stand ("Abrir Nevera"); a press puts the fish in hand in it; a 1 s
## hold with nothing in hand closes it into one sealed slot, in which the fish turns at half the pace
## on the host's own clock; the use button opens it back into the bag and leaves the empty cooler,
## which sets down again and, empty, is picked up whole ("Recoger Nevera"). A raft worn through by
## the landing brings the closed cooler in its cajón ashore opened: the cooler and what it held lie
## by the site, and no cloth.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"mangrove_maze"
const COAST: StringName = &"coast_cay"
const BOAT: StringName = &"lancha_turistica"
const COOLER: StringName = &"nevera"
const CLOSED: StringName = &"nevera_cerrada"
const OPEN: StringName = &"nevera_abierta"
const FISH: StringName = &"fish_raw"
const INDEX: int = 3
const RUN_SEED: int = 1
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## The body and its points are stepped by hand, as FoodReef does.
const STEP_S: float = 0.1
## How far (Chebyshev, in cells) from the boat's anchor the cooler lies: its row's reach.
const NEAR_CELLS: int = 3

var settings_path: String = UserTmp.path("test_la_nevera_solo_settings.cfg")
var kind: JabaTuning = load("res://resources/nevera_tuning.tres") as JabaTuning
var shell: GameShell
var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	shell = null
	session = null
	body = null
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell still on the sandbar; with `as_drawn`, every island as drawn (run seed 0).
func _shell(as_drawn: bool = false) -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	if as_drawn:
		shell.seed_source = func() -> int: return 0
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(1)
	body.player_input.enabled = false


# Lands the lone player on the mangrove key as island 3 for RUN_SEED, its creatures still and the
# body stepped by hand from an empty bag.
func _land_on_key() -> void:
	_shell()
	shell.island.with_creatures = false
	session.world_state["run_seed"] = RUN_SEED
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	var island_hash: String = IslandSource.reef_island(chain, INDEX, shell.travel.run_seed(), GameState.content).island_hash
	session.travel_to(String(CHAIN), INDEX, island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	body.set_physics_process(false)
	var creatures := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	if creatures != null:
		creatures.set_physics_process(false)
	for index: int in body.inventory.slots.size():
		body.inventory.slots[index].clear()


func _built() -> IslandLayout:
	return shell.travel.island.built


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _cell_of(item: WorldItem) -> Vector2i:
	return Vector2i((item.position / IslandLayout.TILE).floor())


func _slot_of(id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# Every pick-up of `item_id` lying in the session.
func _lying(item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion() and item.count > 0:
			found.append(item)
	return found


func _structures(recipe_id: StringName) -> Array[Node2D]:
	var found: Array[Node2D] = []
	for node: Node in session.entities.get_children():
		if node is Node2D and not node.is_queued_for_deletion() and node.get_meta(SitePlacer.RECIPE_META, &"") == recipe_id:
			found.append(node as Node2D)
	return found


func _stand_on(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))
	_let_go()


# The cell nearest `from` on foot where the cooler can be set down (dry, not the roots, clear of
# anything built).
func _ground_cell(from: Vector2i, recipe: RecipeData) -> Vector2i:
	var walk: Dictionary[Vector2i, int] = _built().walk_distances_from(from)
	var taken: Array[Vector2] = body.crafter._taken_spots()
	var best := NpcPlacement.NO_CELL
	for cell: Vector2i in walk:
		if SitePlacer.ground_fits(cell, recipe, body.terrain, taken) and _alone_at(cell) and (best == NpcPlacement.NO_CELL or walk[cell] < walk[best]):
			best = cell
	return best


# Nothing but the ground's own point within reach of the cell's centre.
func _alone_at(cell: Vector2i) -> bool:
	for node: Node in body.get_tree().get_nodes_in_group(Interactable.GROUP):
		var other := node as Interactable
		if other != null and other.enabled and not other is GroundCraft and not body.is_ancestor_of(other) and other.global_position.distance_to(IslandLayout.cell_center(cell)) <= InteractionPicker.REACH_PX:
			return false
	return true


func _pick() -> Interactable:
	var nearby: Array[Interactable] = []
	for node: Node in body.get_tree().get_nodes_in_group(Interactable.GROUP):
		nearby.append(node as Interactable)
	return InteractionPicker.pick(body.global_position, nearby, body)


func _let_go() -> void:
	body.intent = MoveIntent.create()
	_step()


func _hold(seconds: float) -> void:
	for i: int in ceili(seconds / STEP_S - 0.001):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		_step()


func _step() -> void:
	body.advance(STEP_S)
	body.crafter.ground_point._physics_process(STEP_S)
	body.crafter.hand_work._physics_process(STEP_S)


func _stack(item_id: StringName, count: int, uses: int = 0, spoil: float = 0.0) -> InventorySlot:
	var slot := InventorySlot.new()
	slot.item_id = item_id
	slot.count = count
	slot.uses_left = uses
	slot.spoil_left_s = spoil
	return slot


# The lone player's raft crossing ended at `integrity` of 100, having set out at `launched`.
func _result(integrity: float, launched: float) -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = integrity
	result.launched = launched
	result.maximum = 100.0
	result.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	return result


func test_solo_takes_the_tour_boats_cooler_and_keeps_fish_in_it() -> void:
	await _land_on_key()
	assert_eq(shell.travel.history.current_id(), CHAIN, "on the mangrove key")
	assert_eq(shell.travel.history.current_index(), INDEX, "as island 3")
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	var pois: Array[Dictionary] = IslandSource.generated_island(chain, INDEX, shell.travel.run_seed(), GameState.content).pois
	var anchor: Vector2i = NpcPlacement.anchor_of(pois, BOAT)
	assert_ne(anchor, NpcPlacement.NO_CELL, "the tour boat stands")
	var lying := _lying(COOLER)
	assert_eq(lying.size(), 1, "one empty cooler lies on the key")
	if lying.size() != 1 or anchor == NpcPlacement.NO_CELL:
		return
	var found_at: Vector2i = _cell_of(lying[0])
	assert_lte(_chebyshev(found_at, anchor), NEAR_CELLS, "beside the tour boat")
	_stand_on(found_at)
	lying[0].interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(COOLER), 1, "taken like any pick-up")
	# Set down open, a 1 s hold with the cooler in hand.
	var recipe := GameState.content.get_entry(&"recipes", OPEN) as RecipeData
	var spot: Vector2i = _ground_cell(found_at, recipe)
	assert_ne(spot, NpcPlacement.NO_CELL, "dry ground near the boat")
	if spot == NpcPlacement.NO_CELL:
		return
	body.held_slot = -1
	_stand_on(spot)
	assert_null(body.crafter.ground_recipe(body.position), "nothing in hand: nothing to set down")
	body.held_slot = _slot_of(COOLER)
	_let_go()
	assert_eq(body.crafter.ground_recipe(body.position), recipe, "the cooler in hand: set it down")
	var point := body.crafter.ground_point
	assert_eq(_pick(), point, "the press goes to the ground")
	assert_eq(point.prompt_id_for(body), &"nevera_open")
	assert_eq(point.prompt_target(body, "es"), "Nevera", "Abrir Nevera")
	var set_down_s: float = point.hold_time_for(body)
	assert_almost_eq(set_down_s, recipe.time_s, 0.001, "a 1 s hold")
	_hold(set_down_s + STEP_S)
	_let_go()
	var opened := _structures(OPEN)
	assert_eq(opened.size(), 1, "set down open where they stand")
	if opened.is_empty():
		return
	var open := opened[0] as JabaAbierta
	assert_eq(open.tuning.bundle_item_id, CLOSED, "the cooler's kind")
	assert_eq(body.inventory.count_id(COOLER), 0, "out of the bag")
	# A press puts the fish in hand in it.
	body.inventory.add(FISH, 1)
	body.held_slot = _slot_of(FISH)
	assert_eq(open.point_prompt(body), &"nevera_put")
	assert_eq(_pick(), open.interactable, "the cooler answers the press")
	_hold(0.2)
	_let_go()
	assert_eq(open.count, 1, "the fish lies in it")
	assert_eq(body.inventory.count_id(FISH), 0)
	# Nothing in hand: close it, a 1 s hold; letting go early closes nothing.
	body.held_slot = -1
	assert_eq(open.point_prompt(body), &"nevera_close")
	assert_almost_eq(open.point_hold(body), kind.tie_hold_s, 0.001)
	_hold(kind.tie_hold_s - 0.3)
	_let_go()
	assert_eq(body.inventory.count_id(CLOSED), 0, "letting go early closes nothing")
	_hold(kind.tie_hold_s + STEP_S)
	_let_go()
	assert_true(open.is_queued_for_deletion(), "closed and taken off the ground")
	var index: int = _slot_of(CLOSED)
	assert_gt(index, -1, "one closed cooler in the bag")
	if index < 0:
		return
	assert_eq(body.inventory.slots[index].bundle.size(), 1)
	assert_eq(body.inventory.held_food(), &"", "nothing for the gulls")
	# 100 s on the host's own tick: the fish inside turns 50.
	var inner: InventorySlot = body.inventory.slots[index].bundle[0]
	var before: float = inner.spoil_left_s
	assert_gt(before, 100.0, "a fresh fish")
	for second: int in 100:
		body._tick_meters(1.0)
	assert_almost_eq(inner.spoil_left_s, before - 50.0, 0.01, "half the pace in the cooler")
	# The use button opens it: the fish back, the empty cooler left.
	assert_eq(ItemUser.check(body, index, 0), ItemUser.Reason.OK)
	assert_true(session.use_for(1, index, 0, 0), "the use button opens it")
	assert_eq(body.inventory.count_id(CLOSED), 0)
	assert_eq(body.inventory.count_id(FISH), 1, "the fish back in the bag")
	assert_almost_eq(body.inventory.slots[_slot_of(FISH)].spoil_left_s, before - 50.0, 0.01, "as fresh as it was kept")
	assert_eq(body.inventory.count_id(COOLER), 1, "the empty cooler left")
	await wait_process_frames(1)
	# It sets down again and, empty, is picked up whole.
	body.held_slot = _slot_of(COOLER)
	_let_go()
	assert_eq(body.crafter.ground_recipe(body.position), recipe, "it sets down again")
	_hold(set_down_s + STEP_S)
	_let_go()
	var again := _structures(OPEN)
	assert_eq(again.size(), 1)
	if again.is_empty():
		return
	body.held_slot = -1
	var take_down := again[0].get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	assert_eq(_pick(), take_down, "empty-handed at an empty cooler: pick it up")
	assert_eq(take_down.prompt_id_for(body), &"pick_up", "Recoger Nevera")
	assert_eq(take_down.prompt_target(body, "es"), "Nevera")
	_hold(recipe.dismantle_s + STEP_S)
	_let_go()
	assert_true(again[0].is_queued_for_deletion(), "off the ground")
	assert_eq(body.inventory.count_id(COOLER), 1, "the cooler back in the bag")


func test_solo_a_closed_cooler_in_a_worn_rafts_cajon_comes_ashore_open() -> void:
	_shell(true)
	var closed := _stack(CLOSED, 1)
	closed.bundle = [_stack(FISH, 1, 0, 300.0)] as Array[InventorySlot]
	shell.travel.stow_cargo(&"raft", [closed] as Array[InventorySlot])
	# Set out at 50, ended at 20: the sandbar's landing wears it to 0.
	shell.travel._results = [_result(20.0, 50.0)] as Array[CrossingResult]
	assert_eq(shell.travel.arrival_integrity(), 0.0, "worn through")
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, COAST)
	assert_eq(_lying(CLOSED), [] as Array[WorldItem], "the cooler came out opened")
	var coolers := _lying(COOLER)
	assert_eq(coolers.size(), 1, "the empty cooler lies by the site")
	assert_eq(_lying(&"cloth"), [] as Array[WorldItem], "and no cloth: that is the jaba's")
	var fish := _lying(FISH)
	assert_eq(fish.size(), 1, "the fish it held beside it")
	if coolers.size() != 1 or fish.size() != 1:
		return
	var walk: Dictionary[Vector2i, int] = shell.island.built.walk_distances_from(shell.island.built.raft_site)
	for item: WorldItem in [coolers[0], fish[0]]:
		assert_lte(walk.get(_cell_of(item), 99), 3, "%s next to the site" % item.item_id)
	fish[0].interactable.interacted.emit(body)
	assert_almost_eq(body.inventory.slots[_slot_of(FISH)].spoil_left_s, 300.0, 0.001, "the fish as fresh as it was")
	coolers[0].interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(COOLER), 1, "the cooler taken again")
