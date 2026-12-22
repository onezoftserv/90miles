extends GutTest
## la-sala-de-maquinas (island-generation "The flooded engine room"; creatures-ai "A call to the engine
## room"): on every seed the dives of the freighter are made in her engine room, on deep water the tiger
## shark swims to, and the outboard goes up on the catwalk; every pull that counts makes the engine room
## her home, wherever she was, and leaves her alone if she was already after someone; beside a wall she
## cannot have the diver, in the middle she can; the content check knows a spot the plan lacks. The
## 1-player run through the shell is in test_la_sala_de_maquinas_solo.gd.

const T := DataEnums.Terrain
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const TIGER: StringName = &"el_tigre"
const SEEDS: Array[int] = [1, 2, 3, 7, 14, 40]
const INDEX: int = 5
const STEP_S: float = 0.1

var catalog: ContentCatalog
var chain: ChainData
var plan: HullPlanData
var _made: Dictionary[int, GeneratedIsland] = {}


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData
	plan = chain.hull


func _island(seed_value: int) -> GeneratedIsland:
	if not _made.has(seed_value):
		_made[seed_value] = IslandGenerator.generate(seed_value, INDEX, chain)
	return _made[seed_value]


func _origin(island: GeneratedIsland) -> Vector2i:
	return plan.origin_from(island.layout.poi_cells[HULL])


# The dives of the freighter of `seed_value`, in a session of their own with the heavy finds' keeper.
func _engine_room(seed_value: int) -> HoleDive:
	var island: GeneratedIsland = _island(seed_value)
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	HeavyLoads.furnish(session, island.built, island.layout, INDEX)
	PoiFittings.furnish(session, island.built, catalog)
	return HoleDive.of(session)


# The reef's tiger on the freighter of `seed_value`, in cell `at`, in a world of that island's ground; the
# test steps it.
func _tiger(dive: HoleDive, seed_value: int, at: Vector2i) -> Creature:
	var session := dive.get_parent() as CoopSession
	var built: IslandLayout = _island(seed_value).built
	var world := CreatureWorld.new()
	world.terrain = built.terrain
	world.nav = CreatureNav.build(built.terrain, built.size)
	world.pickups = session.pickups
	world.rng.seed = 7
	var tiger := Creature.make(catalog.get_entry(&"creatures", TIGER) as CreatureData)
	tiger.position = IslandLayout.cell_center(at)
	tiger.nest = tiger.position
	tiger.world = world
	session.entities.add_child(tiger)
	tiger.set_physics_process(false)
	return tiger


func _run(tiger: Creature, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		tiger.advance(STEP_S)


# A cell the tiger swims in, joined to the engine room, `tiles` or a little more from it.
func _out_at_sea(dive: HoleDive, nav: CreatureNav, tiles: int) -> Vector2i:
	for ring: int in range(tiles, tiles + 12):
		for dy: int in range(-ring, ring + 1):
			var cell: Vector2i = dive.middle_cell + Vector2i(ring, dy)
			if nav.joined(2, dive.middle_cell, cell):
				return cell
	return HoleDive.NO_CELL


func test_the_poi_asks_for_three_dives_and_names_the_tiger() -> void:
	var poi := catalog.get_entry(&"pois", HULL) as PoiData
	assert_true(HoleDive.is_dive(poi))
	assert_eq(poi.dive_count, 3)
	assert_eq(poi.dive_prize_id, &"wreck_motor")
	assert_eq(poi.dive_calls_id, chain.boss_id, "it is the reef's boss that hears")
	assert_ne(plan.spot(poi.dive_spot), HullPlanData.NO_CELL)
	assert_eq(HullLook.SUNK_SPOT, poi.dive_spot, "the engine is drawn where the dives are made")


func test_a_spot_the_plan_lacks_is_told() -> void:
	assert_eq(ContentValidator._check_hull(catalog, "chain", chain), PackedStringArray(), "the shipped one is right")
	var bad := chain.duplicate() as ChainData
	bad.hull = plan.duplicate() as HullPlanData
	bad.hull.spots = plan.spots.duplicate()
	bad.hull.spots.erase(&"motor")
	assert_string_contains("\n".join(ContentValidator._check_hull(catalog, "chain", bad)), "motor")


func test_dives_that_cannot_go_as_said_are_told() -> void:
	var poi := (catalog.get_entry(&"pois", HULL) as PoiData).duplicate() as PoiData
	assert_eq(ContentValidator._check_dives("poi", poi), PackedStringArray(), "the shipped one is right")
	poi.dive_sound = &"campana_rota"
	poi.dive_calls_range_tiles = 0.0
	assert_eq(ContentValidator._check_dives("poi", poi).size(), 2, "no such sound, and nowhere to hunt")
	poi.dive_count = 0
	assert_eq(ContentValidator._check_dives("poi", poi).size(), 1, "and no dives at all")


func test_the_dives_are_made_in_her_engine_room_on_every_seed() -> void:
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = _island(seed_value)
		var dive: HoleDive = _engine_room(seed_value)
		assert_not_null(dive, "seed %d has the dives" % seed_value)
		if dive == null:
			continue
		assert_eq(dive.middle_cell, _origin(island) + plan.spot(&"motor"), "over the engine")
		assert_eq(island.built.terrain.terrain_at(dive.middle_cell), T.DEEP)
		var room: StringName = plan.room_at(dive.prize_cell - _origin(island))
		assert_eq(room, &"pasarela", "seed %d: the outboard comes up on the catwalk" % seed_value)
		var nav := CreatureNav.build(island.built.terrain, island.built.size)
		assert_ne(_out_at_sea(dive, nav, 12), HoleDive.NO_CELL, "seed %d: the sea a tiger swims joins it" % seed_value)
		# Every water cell of the room that touches the ship is out of her reach.
		var safe: int = 0
		for cell: Vector2i in _room_water(island):
			if CreatureNav.is_open(nav.water(2), cell):
				continue
			safe += 1
		assert_gte(safe, 8, "seed %d: the walls keep her off" % seed_value)


# The deep cells of the engine room as the plan draws it.
func _room_water(island: GeneratedIsland) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in range(2, 9):
		for x: int in range(18, 24):
			var cell: Vector2i = _origin(island) + Vector2i(x, y)
			if island.built.terrain.terrain_at(cell) == T.DEEP:
				cells.append(cell)
	return cells


func _diver(at: Vector2) -> PlayerBody:
	var body := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	body.global_position = at
	return body


func _pull(dive: HoleDive, body: PlayerBody) -> void:
	body.movement_state = MovementStep.Move.DIVE
	for i: int in 32:
		dive.watch([body] as Array[PlayerBody], STEP_S)
	body.movement_state = MovementStep.Move.SWIM
	dive.watch([body] as Array[PlayerBody], STEP_S)


func test_a_pull_makes_the_engine_room_her_home() -> void:
	var dive: HoleDive = _engine_room(1)
	var middle: Vector2 = IslandLayout.cell_center(dive.middle_cell)
	var tiger: Creature = _tiger(dive, 1, _out_at_sea(dive, CreatureNav.build(_island(1).built.terrain, _island(1).built.size), 20))
	assert_eq(tiger.prowl_range(), 0.0, "she roams as she likes")
	var body := _diver(middle)
	_pull(dive, body)
	assert_eq(dive.count, 1)
	assert_eq(CreatureNav.cell_of(tiger.nest), dive.middle_cell, "the iron rings, and it is her room now")
	assert_eq(tiger.prowl_range(), dive.poi.dive_calls_range_tiles)
	body.global_position = Vector2(-4000.0, 0.0)
	var nearest: float = INF
	for i: int in 20:
		_run(tiger, 1.0)
		nearest = minf(nearest, tiger.position.distance_to(middle))
	assert_lt(nearest, 2.0 * IslandLayout.TILE, "with nobody in the water she is there within twenty seconds")
	for i: int in 60:
		_run(tiger, 1.0)
		var off: Vector2i = CreatureNav.cell_of(tiger.position) - dive.middle_cell
		assert_lte(maxi(absi(off.x), absi(off.y)), ceili(dive.poi.dive_calls_range_tiles) + 2, "and she stays round it")


# cada-cual-en-su-cubierta: at her own 2.5 tiles a second she came when the diver had long gone.
func test_she_comes_in_a_hurry_and_circles_at_her_own_pace() -> void:
	var dive: HoleDive = _engine_room(1)
	var middle: Vector2 = IslandLayout.cell_center(dive.middle_cell)
	var tiger: Creature = _tiger(dive, 1, _out_at_sea(dive, CreatureNav.build(_island(1).built.terrain, _island(1).built.size), 20))
	var hunt := tiger.brain as TigerHunt
	hunt.call_to(tiger, middle, dive.poi.dive_calls_range_tiles)
	var swum: float = 0.0
	for i: int in 20:
		var from: Vector2 = tiger.position
		_run(tiger, 0.1)
		swum += tiger.position.distance_to(from)
	assert_almost_eq(swum, 10.0 * IslandLayout.TILE, 1.0 * IslandLayout.TILE, "ten tiles in the first two seconds")
	var body := _diver(middle)
	body.movement_state = MovementStep.Move.SWIM
	for i: int in 200:
		if hunt.state == PatrolCircleStrike.State.CIRCLE:
			break
		_run(tiger, 0.1)
	assert_eq(hunt.state, PatrolCircleStrike.State.CIRCLE, "somebody is over the engine, and she has them")
	_run(tiger, 5.0)
	assert_eq(body.meters.health, body.meters.health_max, "and circles for as long as ever before she strikes")


func test_the_middle_is_hers_and_the_wall_is_not() -> void:
	var dive: HoleDive = _engine_room(1)
	var middle: Vector2 = IslandLayout.cell_center(dive.middle_cell)
	var tiger: Creature = _tiger(dive, 1, _out_at_sea(dive, CreatureNav.build(_island(1).built.terrain, _island(1).built.size), 8))
	var by_the_wall: Vector2i = _origin(_island(1)) + Vector2i(20, 2)
	assert_eq(_island(1).built.terrain.terrain_at(by_the_wall), T.DEEP, "deep water under the bulkhead")
	var body := _diver(IslandLayout.cell_center(by_the_wall))
	body.movement_state = MovementStep.Move.SWIM
	(tiger.brain as PatrolCircleStrike).call_to(tiger, middle, dive.poi.dive_calls_range_tiles)
	_run(tiger, 40.0)
	assert_false(tiger.brain.history.has(&"CIRCLE"), "hugging the wall, nobody is circled")
	assert_eq(body.meters.health, body.meters.health_max, "nor bitten")
	body.global_position = middle
	_run(tiger, 25.0)
	assert_true(tiger.brain.history.has(&"STRIKE"), "out in the middle, she has them")


func test_one_she_is_after_comes_first() -> void:
	var dive: HoleDive = _engine_room(1)
	var tiger: Creature = _tiger(dive, 1, _out_at_sea(dive, CreatureNav.build(_island(1).built.terrain, _island(1).built.size), 20))
	var hunt := tiger.brain as TigerHunt
	hunt.enter(PatrolCircleStrike.State.CIRCLE)
	_pull(dive, _diver(IslandLayout.cell_center(dive.middle_cell)))
	assert_eq(hunt.state, PatrolCircleStrike.State.CIRCLE, "a call does not break off a hunt")
	assert_eq(CreatureNav.cell_of(tiger.nest), dive.middle_cell, "but it is her room from then on")


func test_the_lines_name_the_motor() -> void:
	var dive := HoleDive.new()
	dive.poi = catalog.get_entry(&"pois", HULL) as PoiData
	var watcher := DiveWatch.new()
	assert_eq(watcher.dive_line(dive, 1, 3, "es"), "Un tirón más al motor (1/3). El hierro suena, y afuera alguien lo oye.")
	assert_string_contains(watcher.dive_line(dive, 2, 3, "en"), "(2/3)")
	assert_string_contains(watcher.raised_line(dive, "es"), "la Jefa")
	dive.free()
	watcher.free()
