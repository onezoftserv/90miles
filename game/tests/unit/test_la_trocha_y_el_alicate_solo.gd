extends GutTest
## la-trocha-y-el-alicate with exactly 1 player, offline (player-movement "A trail cut through the
## mangrove"; island-generation "Nails pried from the freighter"; escape-routes "Pliers make repairs
## quicker"): through the game shell on a journey whose second stop is the mangrove key, the lone
## player wades the roots at half speed bare-handed, at the trail's 0.8 with the machete in hand, and
## leaves a cut trail anyone then wades at 0.8 with nothing in hand; on a journey whose second stop is
## the shipwreck reef, the lone player finds the freighter's plates by its hull, reads that it takes
## pliers, and with pliers in hand holds interact four seconds for two nails; on the sandbar, the lone
## player bails the wreck in half its hold with pliers in hand.

const PLAN: HullPlanData = preload("res://resources/hull_carguero.tres")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MANGLAR_SOLO: GDScript = preload("res://tests/unit/test_el_manglar_solo.gd")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const WRECK_COPY_ID: StringName = &"test_sandbar_wreck_pliers"
const T := DataEnums.Terrain
const MANGROVE_CHAIN: StringName = &"mangrove_maze"
const WRECK_CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
const WALK_S: float = 0.5

var settings_path: String = UserTmp.path("test_la_trocha_y_el_alicate_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Journey.use(null)
	GameState.content._cache.erase("islands/%s" % WRECK_COPY_ID)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell landed on the second stop `chain` of `journey`, creatures off. Null when it did not.
func _landed_on(journey: JourneyData, chain: StringName) -> GameShell:
	Journey.use(journey)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), chain)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == chain and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % chain), LAND_S)
	if shell.travel.history.current_id() != chain:
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.held_slot = -1
	return shell


# A cell of `kind` with `run` more cells of it to its east, and its row's neighbours the same kind;
# (-1, -1) when the island has none.
func _stretch(built: IslandLayout, kind: int, run: int) -> Vector2i:
	for y: int in range(1, built.size.y - 1):
		for x: int in range(0, built.size.x - run):
			var fits: bool = true
			for k: int in run + 1:
				for dy: int in [-1, 0, 1]:
					if built.terrain.terrain_at(Vector2i(x + k, y + dy)) != kind:
						fits = false
			if fits:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


# The sandbar with the wreck to repair, furnished in a solo session; its player's body, bag empty.
func _sandbar_with_the_wreck() -> PlayerBody:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = WRECK_COPY_ID
	copy.route_ids = [&"raft", &"wreck_repair"] as Array[StringName]
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = copy
	add_child_autofree(island)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	var body := session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _take_in_hand(body: PlayerBody, item_id: StringName) -> int:
	body.inventory.add(item_id, 1)
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			body.held_slot = i
			return i
	return -1


# Tiles walked east from the middle of `cell` in WALK_S of walking, the trail's keeper stepped with the
# body (a test steps the body by hand, so no physics frame runs the keeper).
func _walk_east(body: PlayerBody, keeper: TrochaKeeper, cell: Vector2i) -> float:
	body.global_position = IslandLayout.cell_center(cell)
	body.meters.energy = 100.0
	var start: Vector2 = body.global_position
	for i: int in roundi(WALK_S / FRAME_S):
		keeper.advance()
		body.intent = MoveIntent.create(Vector2.RIGHT, false, false, false)
		body.advance(FRAME_S)
	body.intent = MoveIntent.new()
	return (body.global_position.x - start.x) / PlayerBody.TILE_SIZE


func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)


func _let_go(body: PlayerBody) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


func test_solo_cuts_a_trail_through_the_roots_with_the_machete() -> void:
	var shell: GameShell = await _landed_on(MANGLAR_SOLO._manglar_journey(), MANGROVE_CHAIN)
	assert_not_null(shell, "the lone player lands on the mangrove key")
	if shell == null:
		return
	var keeper := TrochaKeeper.of(shell.session)
	assert_not_null(keeper, "the key's mangrove gets the trail's keeper")
	if keeper == null:
		return
	var built: IslandLayout = shell.island.built
	var body := shell.session.body(1)
	var bare_row: Vector2i = _stretch(built, T.MANGROVE, 4)
	assert_ne(bare_row, Vector2i(-1, -1), "room to walk in the roots")
	if bare_row.x < 0:
		return
	var half: float = MovementModel.WALK_SPEED * MovementModel.MANGROVE_SPEED_FACTOR * WALK_S
	var trail: float = MovementModel.WALK_SPEED * TrochaTuning.standard().trail_ground_factor * WALK_S
	assert_almost_eq(_walk_east(body, keeper, bare_row), half, 0.1, "bare-handed, the roots' half")
	assert_true(keeper.cut_cells.is_empty(), "and nothing cut")
	var slot: int = _take_in_hand(body, &"machete")
	var uses: int = body.inventory.slots[slot].uses_left
	assert_almost_eq(_walk_east(body, keeper, bare_row), trail, 0.1, "the machete clears the way: 0.8 of a walk")
	assert_true(keeper.is_cut(bare_row), "the trail starts where they stood")
	assert_true(keeper.is_cut(bare_row + Vector2i(1, 0)), "and runs east")
	assert_eq(body.stealth_state, MovementStep.Stealth.HIDDEN, "a trail through the roots still hides")
	assert_eq(body.inventory.slots[slot].uses_left, uses, "three cells cost no use yet")
	body.held_slot = -1
	assert_almost_eq(_walk_east(body, keeper, bare_row), trail, 0.1, "the trail stays quick with nothing in hand")
	assert_eq(keeper.sent_count, 0, "solo: nothing sent")


func test_solo_pries_the_freighters_nails_with_the_pliers_in_hand() -> void:
	var shell: GameShell = await _landed_on(CARGUERO_SOLO._carguero_journey(), WRECK_CHAIN)
	assert_not_null(shell, "the lone player lands on the shipwreck reef")
	if shell == null:
		return
	var built: IslandLayout = shell.island.built
	assert_true(built.poi_cells.has(HULL), "the hull stands")
	var spot := shell.session.get_node_or_null(NodePath(PrySpot.NAME_PREFIX + String(HULL))) as PrySpot
	assert_not_null(spot, "its plates stand")
	if spot == null:
		return
	assert_eq(spot.position, IslandLayout.cell_center(PLAN.spot_on(&"planchas", built.poi_cells[HULL])), "at the plan's loose plates, in the hold")
	var body := shell.session.body(1)
	# Clear the pick-ups lying by the camp, so the plates are the one thing in reach.
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var other := node as Interactable
		if other != null and other != spot and CoopSession.of(other) == shell.session and other.global_position.distance_to(spot.global_position) < 3.0 * IslandLayout.TILE:
			other.enabled = false
	body.global_position = spot.global_position
	var words := HudText.load_default()
	assert_eq(InteractPrompt.head_text(spot, body, "E", words, "es"), "[E] Hace falta un alicate pa' despegar las planchas del casco", "bare hands read what it takes")
	_hold(body, 1.0)
	_let_go(body)
	assert_eq(body.inventory.count_id(&"nails"), 0, "and a press does nothing")
	var slot: int = _take_in_hand(body, &"pliers")
	var uses: int = body.inventory.slots[slot].uses_left
	assert_eq(InteractPrompt.head_text(spot, body, "E", words, "es"), "[E] Sacarle clavos con el alicate al casco")
	_hold(body, 2.0)
	_let_go(body)
	assert_eq(body.inventory.count_id(&"nails"), 0, "half a pull pries nothing")
	_hold(body, 4.2)
	_let_go(body)
	assert_eq(body.inventory.count_id(&"nails"), 2, "a pull: two nails")
	assert_eq(body.inventory.slots[slot].uses_left, uses - 1, "the pliers wear a use")
	assert_eq(spot.left, 6)
	assert_eq(spot.sent_count, 0, "solo: nothing sent")


func test_solo_bails_the_wreck_in_half_the_hold_with_pliers() -> void:
	var body := _sandbar_with_the_wreck()
	var session := CoopSession.of(body)
	var routes := session.get_node("Routes") as IslandRoutes
	var wreck := routes.sightings.get(&"wreck_repair") as RouteSighting
	assert_not_null(wreck, "the wreck lies off the sandbar")
	if wreck == null:
		return
	body.global_position = wreck.global_position
	routes.discover_check()
	assert_almost_eq(wreck.hold_time_for(body), 10.0, 0.0001, "bare hands bail in ten")
	var slot: int = _take_in_hand(body, &"pliers")
	var uses: int = body.inventory.slots[slot].uses_left
	assert_almost_eq(wreck.hold_time_for(body), 5.0, 0.0001, "pliers in hand: five")
	_hold(body, 5.2)
	_let_go(body)
	assert_eq(wreck.stage(), RouteSighting.Stage.FEED, "bailed in half the time")
	assert_eq(body.inventory.slots[slot].uses_left, uses, "and the pliers do not wear")
	assert_eq(wreck.prompt_id_for(body), &"nail_wreck_repair", "the nailing goes on as before")
