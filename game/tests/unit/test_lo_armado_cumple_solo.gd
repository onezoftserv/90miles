extends GutTest
## lo-armado-cumple with exactly 1 player, offline (no hosting, no port, no second peer), on real runs
## through the game shell. On the rocky key a small fire is lit by hand on the cliff itself: it calls the
## fishing boat for sure, and 20 s of night later the guard has seen it. On the storm key the surge takes a
## loose rope and leaves a tied bundle; the hurricane's rain fills the catcher and dries nothing. Aboard the
## freighter a player goes to bed in her rooms with no fire. On the reef a snare and a net catch a red crab
## overnight; a chismosa really in hand, or really set down, keeps the beach's crab off its holder and their
## food. The libreta's page says under each thing made on the ground what it is for.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAGE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const T := DataEnums.Terrain
const TILE: float = 16.0
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const ROCK: StringName = &"rock_colony"
## Island 2 of the test's line is a rocky key that rolls the fishing boat on this seed
## (test_la_candela_del_farallon_solo.gd).
const ROCK_SEED: int = 2
const BOAT: StringName = &"fishing_boat"
const SEEN: StringName = &"candela_farallon_vista"
const STORM: StringName = &"storm_family"
const WARNING_S: float = 150.0
const FREIGHTER: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
## A cell of three of the freighter's rooms, by her plan.
const ROOMS: Array[Vector2i] = [Vector2i(8, 1), Vector2i(13, 2), Vector2i(9, 8)]

var settings_path: String = UserTmp.path("test_lo_armado_cumple_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	TrapKeeper.roll = Callable()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell carried to `chain`, the second island of `line`, on run seed `run_seed`: its creatures off,
# the sky stopped and the lone player stepped by hand. Null when the travel did not land there.
func _landed(line: JourneyData, chain: StringName, run_seed: int) -> GameShell:
	Journey.use(line)
	ChainVariants.pin(chain, &"")
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), chain)
	shell.travel.travel(shell.travel.next_id())
	var there := func() -> bool:
		return shell.travel.history.current_id() == chain and is_instance_valid(shell.island) \
			and shell.island.layout.id == StringName("%s_2" % chain)
	await wait_until(there, LAND_S)
	if not there.call():
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return shell


# One step of `body` with the interact key held or not, and of the ground point under its feet.
func _step(body: PlayerBody, held: bool) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, held)
	body.advance(STEP_S)
	body.crafter.ground_point._physics_process(STEP_S)


func test_solo_a_small_fire_by_hand_on_the_cliff_is_the_beacon() -> void:
	var shell: GameShell = await _landed(PIEDRA_SOLO._piedra_journey(), ROCK, ROCK_SEED)
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(415.0)
	var keeper := CandelaKeeper.of(shell.session)
	keeper.set_physics_process(false)
	var body := shell.session.body(1)
	var built: IslandLayout = shell.island.built
	var recipe := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	body.inventory.add(&"driftwood", 2)
	body.inventory.add(&"dry_grass", 1)
	# The first cliff cell a player walks to from the landing where the fire is on offer.
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.landing_cells()[0])
	var cliffs: Array[Vector2i] = []
	for cell: Vector2i in walk:
		if built.terrain.terrain_at(cell) == T.CLIFF:
			cliffs.append(cell)
	cliffs.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return walk[a] < walk[b])
	assert_gt(cliffs.size(), 0, "the generated key has cliff to walk on")
	var on: Vector2i = Vector2i(-1, -1)
	for cell: Vector2i in cliffs:
		body.global_position = IslandLayout.cell_center(cell)
		if body.crafter.ground_recipe(body.position) == recipe:
			on = cell
			break
	assert_gte(on.x, 0, "and the fire is on offer there")
	if on.x < 0:
		return
	_step(body, false)
	var held_s: float = 0.0
	while held_s < recipe.time_s * 3.0 and body.inventory.count_id(&"driftwood") > 0:
		_step(body, true)
		held_s += STEP_S
	_step(body, false)
	var fires: Array[Node2D] = []
	for node: Node in shell.session.entities.get_children():
		if node is Fire and not node.is_queued_for_deletion():
			fires.append(node as Node2D)
	assert_eq(fires.size(), 1, "the hold makes one fire")
	if fires.is_empty():
		return
	assert_true((fires[0] as Fire).lit, "lit")
	fires[0].set_physics_process(false)
	assert_eq(built.terrain.terrain_at(Vector2i((fires[0].position / TILE).floor())), T.CLIFF, "on the cliff, not over the water")
	assert_eq(fires[0].find_children("*", "StaticBody2D", true, false).size(), 0, "nobody bumps into it: no way is closed")
	assert_true(keeper.beacon_lit(), "it is the cliff fire")
	var boat := (shell.session.get_node("Routes") as IslandRoutes).sightings.get(BOAT) as RouteSighting
	assert_not_null(boat, "this seed's key rolls the fishing boat")
	if boat == null:
		return
	body.global_position = boat.global_position
	assert_true(IslandRoutes.stops_for_sure(boat.route, body), "the boat stops for sure")
	# The guard: 20 s of night, no sooner.
	while WeatherManager.sky.clock.time_of_day_s < DayClock.NIGHT_START_S + 19.5:
		WeatherManager.sky.advance(STEP_S)
		keeper.advance(STEP_S)
	assert_false(shell.session.run_record.has_flag(SEEN), "19.5 s into the night: not yet")
	for i: int in 10:
		WeatherManager.sky.advance(STEP_S)
		keeper.advance(STEP_S)
	assert_true(shell.session.run_record.has_flag(SEEN), "20 s: the guard has seen it")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")


func test_solo_the_hurricane_leaves_the_bundle_fills_the_catcher_and_dries_nothing() -> void:
	var shell: GameShell = await _landed(CICLON_SOLO.storm_journey(), STORM, 1)
	assert_not_null(shell, "the lone player lands on the storm key")
	if shell == null:
		return
	var tide := TideKeeper.of(shell.session)
	var first: Vector2i = CICLON_SOLO._ring_cell(tide, 1)
	var second: Vector2i = CICLON_SOLO._ring_cell(tide, 1, [first] as Array[Vector2i])
	var third: Vector2i = CICLON_SOLO._ring_cell(tide, 1, [first, second] as Array[Vector2i])
	assert_gte(third.x, 0, "three cells of the first ring")
	var rope := shell.session.spawn_pickup(&"rope", 1, IslandLayout.cell_center(first))
	var bundle := shell.session.spawn_pickup(&"jaba_amarrada", 1, IslandLayout.cell_center(second))
	var cooler := shell.session.spawn_pickup(&"nevera_cerrada", 1, IslandLayout.cell_center(third))
	var catcher := (load("res://scenes/structures/rain_catcher.tscn") as PackedScene).instantiate() as RainCatcher
	catcher.climate = shell.session.climate
	catcher.set_physics_process(false)
	shell.session.add_child(catcher)
	var rack := Tendedero.new()
	rack.climate = shell.session.climate
	rack.set_physics_process(false)
	shell.session.add_child(rack)
	rack.item_id = &"fish_raw"
	rack.count = 1
	rack.dry_left_s = 10.0
	rack.spoil_left_s = 300.0
	CICLON_SOLO._turn(shell, WARNING_S + 45.0)
	assert_eq(tide.surge_level, 1, "the sea is up a ring")
	assert_true(not is_instance_valid(rope) or rope.is_queued_for_deletion(), "it took the rope")
	for afloat: WorldItem in [bundle, cooler]:
		assert_true(is_instance_valid(afloat) and not afloat.is_queued_for_deletion(), "it left what floats")
	assert_true(shell.session.climate.rain, "it rains in the hurricane")
	assert_eq(catcher.wait_key(null), &"wait_catcher_rain", "and the catcher says it is filling")
	for i: int in 31:
		catcher.advance(1.0)
		rack.climate.phase = DataEnums.DayPhase.DAY
		rack.advance(1.0)
	assert_eq(catcher.cups, 1, "a cup of the hurricane's rain")
	assert_false(rack.dried, "and nothing dries in it")


func test_solo_a_ships_room_is_a_bed_at_night() -> void:
	var shell: GameShell = await _landed(CARGUERO_SOLO._carguero_journey(), FREIGHTER, 3)
	assert_not_null(shell, "the lone player lands on the shipwreck reef")
	if shell == null:
		return
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 5.0)
	WeatherManager.sky.advance(0.0)
	var plan := load("res://resources/hull_carguero.tres") as HullPlanData
	var origin: Vector2i = plan.origin_from(shell.island.built.poi_cells[HULL])
	var body := shell.session.body(1)
	var rest: RestKeeper = null
	for node: Node in shell.session.get_children():
		if node is RestKeeper:
			rest = node as RestKeeper
	assert_not_null(rest)
	if rest == null:
		return
	assert_eq(shell.session.climate.phase, DataEnums.DayPhase.NIGHT)
	for at: Vector2i in ROOMS:
		body.global_position = IslandLayout.cell_center(origin + at)
		assert_ne(plan.room_at(at), &"", "%s is a room" % at)
		assert_eq(rest.refusal_for(body), RestKeeper.Note.NONE, "%s: a roof overhead, no fire" % plan.room_at(at))
	assert_eq(rest.rest_for(1), RestKeeper.Note.NONE, "and to bed")
	assert_eq(rest.state_of(1), RestKeeper.State.SLEEP)
	rest.wake_for(1, RestKeeper.Note.NONE)
	body.global_position = IslandLayout.cell_center(shell.island.built.landing_cells()[0])
	assert_eq(rest.refusal_for(body), RestKeeper.Note.NO_FIRE, "out on the sand it still takes a fire")


# --- the lamp a player really holds ----------------------------------------------------------------

# The lamp's own light, made by the island's light keeper from what is in the bag and on the ground, and the
# beach's crab as the island runs it.
func test_solo_a_chismosa_in_hand_or_set_down_holds_the_beachs_crab() -> void:
	var reef := FoodReef.new()
	await reef.land(self, settings_path)
	var lights := LightKeeper.of(reef.session)
	lights.set_physics_process(false)
	lights.phase_override = DataEnums.DayPhase.NIGHT
	var spawner := reef.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.world.phase = DataEnums.DayPhase.NIGHT
	var here: Vector2i = reef.built().landing_cells()[0]
	var from: Vector2i = Vector2i(-1, -1)
	var walk: Dictionary[Vector2i, int] = reef.built().walk_distances_from(here)
	for cell: Vector2i in walk:
		var far: float = Vector2(cell).distance_to(Vector2(here))
		if reef.built().terrain.terrain_at(cell) == T.BEACH and far >= 5.0 and far <= 7.0 and (from.x < 0 or walk[cell] < walk[from]):
			from = cell
	assert_gte(from.x, 0, "a beach cell the crab comes from")
	var reach: float = lights.tuning.kind_of(&"chismosa").crab_radius_tiles
	var crab_data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	for way: String in ["none", "in hand", "set down"]:
		for slot: InventorySlot in reef.body.inventory.slots:
			slot.clear()
		reef.stand_on(here)
		reef.body.meters.set_value(DataEnums.Meter.HEALTH, 100.0)
		if way != "none":
			var slot: int = reef.in_hand(&"chismosa")
			if way == "set down":
				assert_true(ItemUser.use(reef.body, slot, 0), "Poner")
				assert_eq(reef.pickups(&"chismosa").size(), 1)
		var food := reef.session.spawn_pickup(&"coco", 3, IslandLayout.cell_center(here))
		var crab := reef.session.spawn_creature(crab_data, IslandLayout.cell_center(from))
		crab.set_physics_process(false)
		crab.world = spawner.world
		var nearest: float = INF
		for i: int in 600:
			lights.step(STEP_S)
			crab.advance(STEP_S)
			nearest = minf(nearest, crab.position.distance_to(reef.body.position) / TILE)
		if way == "none":
			assert_lt(nearest, reach, "in the dark it comes up to them")
			assert_lt(reef.body.meters.health, 100.0, "and pinches")
		else:
			assert_gte(nearest, reach - 0.001, "%s: no closer than the lamp's light" % way)
			assert_eq(food.count, 3, "%s: the food is all there" % way)
			assert_eq(reef.body.meters.health, 100.0, "%s: nobody is pinched" % way)
		crab.free()
		food.free()


# --- a red crab in the snare and the net ---------------------------------------------------------

func test_solo_a_red_crab_by_the_snare_or_the_net_is_a_raw_crab_at_dawn() -> void:
	var reef := FoodReef.new()
	await reef.land(self, settings_path)
	var sky := ClimateState.new()
	TrapKeeper.roll = func() -> float: return 0.1
	var crab := GameState.content.get_entry(&"creatures", &"raid_crab") as CreatureData
	var caught: int = 0
	for id: StringName in [&"snare", &"net"]:
		var trap: WorldItem = null
		for slot: InventorySlot in reef.body.inventory.slots:
			slot.clear()
		reef.in_hand(id)
		var work: HandWork = reef.body.crafter.hand_work
		for cell: Vector2i in reef.built().walk_distances_from(reef.built().landing_cells()[0]):
			if reef.built().terrain.terrain_at(cell) != T.BEACH:
				continue
			reef.stand_on(cell)
			if reef.pick() == work and work.verb_for(reef.body) == HandWork.Verb.SET:
				break
		reef.hold(work.hold_time_for(reef.body) + 0.2)
		reef.let_go()
		assert_eq(reef.pickups(id).size(), 1, "the %s is set" % id)
		if reef.pickups(id).is_empty():
			return
		trap = reef.pickups(id)[0]
		var uses: int = trap.uses_left
		var keeper := reef.session.get_node(NodePath(TrapKeeper.NODE_NAME)) as TrapKeeper
		keeper.set_physics_process(false)
		keeper.climate = sky
		var raider := reef.session.spawn_creature(crab, trap.position + Vector2(3.0 * TILE, 0.0))
		raider.set_physics_process(false)
		sky.phase = DataEnums.DayPhase.NIGHT
		for i: int in 130:
			keeper.step(0.5)
		sky.phase = DataEnums.DayPhase.DAWN
		keeper.step(0.5)
		caught += 1
		assert_eq(reef.pickups(&"crab_raw").size(), caught, "%s: one raw crab beside it" % id)
		assert_eq(trap.uses_left, uses - 1, "%s: and one use worn" % id)
		raider.free()
		trap.free()


# --- the libreta -----------------------------------------------------------------------------------

func test_solo_the_page_says_what_each_ground_recipe_is_for() -> void:
	var rig := FoodReef.new()
	await rig.land(self, settings_path)
	rig.body.inventory.add(&"driftwood", 2)
	rig.body.inventory.add(&"rope", 1)
	var page := PAGE.instantiate() as LibretaPage
	add_child_autofree(page)
	page.bind(rig.session, rig.shell.hud)
	var shown := PackedStringArray()
	for label: Node in page.find_children("*", "Label", true, false):
		shown.append((label as Label).text)
	var rows := PackedStringArray()
	for row: String in rig.shell.hud.recipe_lines(false):
		rows.append(LibretaPage._counts_kept(row))
	for id: StringName in [&"small_fire", &"nasa", &"tendedero"]:
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		var at: int = shown.find(recipe.get_description("es"))
		assert_gt(at, 0, "%s says what it is for" % id)
		if at > 0:
			assert_true(rows.has(shown[at - 1]), "under its own row")
			assert_string_contains(shown[at - 1], recipe.get_display_name("es"))
