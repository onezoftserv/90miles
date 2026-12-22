extends GutTest
## las-nasas with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell, on a journey of four islands (restored after each test): on the first reef (island 3) Ramón
## stands by his traps and none lie there before he asks; the lone player who mends his trap hears the
## traps' ask right after his thanks, and his four traps go down in the shallows by the reef, each
## hauled in his set's hold, with a moray two tiles from two of them; four in the bag pay the favour:
## the traps go, three rope come, and La Esperanza II floats on the shore water nearest him, his to
## carry; boarding her takes the lone player on with him, and the run remembers who carried them. An
## island loaded anew lays the traps again while the favour is open, and keeps the boat once it is
## paid; a run where nobody asks lays nothing. (The rig turns the island's creatures off, so the tests
## give the island a creature spawner that is never started: the morays laid are its only creatures.)

const RAMON: StringName = &"ramon"
const TRAP: StringName = &"nasa_de_ramon"
const NASAS: StringName = &"ramon_las_nasas"
const BOAT: StringName = &"esperanza_nasas"
const RUN_SEED: int = 7
const OFFER: Array[StringName] = [&"ramon_las_nasas_offer_1", &"ramon_las_nasas_offer_2"]
const DONE: Array[StringName] = [&"ramon_las_nasas_done_1", &"ramon_las_nasas_done_2", &"ramon_las_nasas_done_3"]

var rig: PeopleRig = PeopleRig.new(self, "test_las_nasas_solo")


func before_each() -> void:
	rig.before()
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", &"reef_traps", &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6, 20, 40])
	journey.act_starts = PackedInt32Array([1])
	Journey.use(journey)


func after_each() -> void:
	Journey.use(null)
	rig.after()


func _traps(shell: GameShell) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == TRAP:
			found.append(item)
	return found


func _morays(shell: GameShell) -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node in shell.session.get_node(^"Entities").get_children():
		var creature := node as Creature
		if creature != null and not creature.is_queued_for_deletion() and creature.data != null and creature.data.id == &"morena":
			found.append(creature)
	return found


# The island's creature spawner, never started (the rig turns creatures off): what a favour lays
# goes down through it.
func _spawner(shell: GameShell) -> CreatureSpawner:
	var spawner := CreatureSpawner.new()
	spawner.name = SandbarIsland.CREATURES_NAME
	shell.session.add_child(spawner)
	spawner.setup(shell.session, shell.island.layout)
	return spawner


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# Mends Ramón's trap with two driftwood in the lone player's hand; returns the lines heard.
func _mend(shell: GameShell) -> Array[StringName]:
	shell.session.body(1).inventory.add(&"driftwood", 2)
	return PeopleRig.talk(shell, RAMON)


# The lone player takes every trap lying on the island.
func _haul(shell: GameShell) -> void:
	var body := shell.session.body(1)
	for trap: WorldItem in _traps(shell):
		body.global_position = trap.global_position
		trap.interactable.use(body)
	await wait_process_frames(2)


func test_solo_mends_the_trap_pulls_the_traps_and_rides_la_esperanza() -> void:
	var shell := rig.shell(RUN_SEED)
	var body := shell.session.body(1)
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	var standing := keeper.body_of(RAMON)
	assert_not_null(standing, "Ramón by his traps on the first reef")
	if standing == null:
		return
	var spot: Vector2i = CreatureNav.cell_of(standing.position)
	assert_eq(_traps(shell).size(), 0, "no trap lies there before he asks")
	_spawner(shell)
	var met: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(met.slice(-2), [&"ramon_la_nasa_offer_1", &"ramon_la_nasa_offer_2"] as Array[StringName], "the trap first")
	assert_eq(_traps(shell).size(), 0, "the trap's ask lays nothing")
	# The wood mends the trap; the traps' ask follows his thanks, and the traps go down.
	var mended: Array[StringName] = _mend(shell)
	assert_eq(mended.slice(-2), OFFER, "the traps' ask right after his thanks")
	assert_eq(body.inventory.count_id(&"rope"), 2, "the trap paid as before")
	await wait_process_frames(2)
	var traps := _traps(shell)
	assert_eq(traps.size(), 4, "his four traps")
	var built: IslandLayout = shell.island.built
	var trap_cells: Array[Vector2i] = []
	for trap: WorldItem in traps:
		var cell: Vector2i = CreatureNav.cell_of(trap.position)
		trap_cells.append(cell)
		assert_eq(built.terrain.cells.get(cell, -1), DataEnums.Terrain.SHALLOWS, "%s in the shallows" % cell)
		assert_lte(_chebyshev(cell, spot), 14, "%s within his reach" % cell)
		assert_eq(trap.harvest_hold_s, 4.0, "hauled in his set's hold")
		assert_eq(trap.count, 1)
	var morays := _morays(shell)
	assert_eq(morays.size(), 2, "two morays")
	for moray: Creature in morays:
		var by_one: bool = false
		for cell: Vector2i in trap_cells:
			by_one = by_one or _chebyshev(CreatureNav.cell_of(moray.position), cell) == 2
		assert_true(by_one, "a moray two tiles from a trap")
		assert_not_null(moray.world, "the island's own creature")
	# A second talk lays nothing more.
	PeopleRig.talk(shell, RAMON)
	await wait_process_frames(2)
	assert_eq(_traps(shell).size(), 4, "laid once")
	assert_eq(_morays(shell).size(), 2)
	# Four in the bag pay the favour.
	await _haul(shell)
	assert_eq(body.inventory.count_id(TRAP), 4, "four traps in the bag")
	assert_eq(keeper.prompt_for(RAMON, body, "es"), "Darle las nasas a Ramón")
	var paid: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(paid, DONE)
	assert_eq(body.inventory.count_id(TRAP), 0, "the traps are his again")
	assert_eq(body.inventory.count_id(&"rope"), 5, "three rope more")
	assert_true(shell.session.run_record.has_flag(&"ramon_las_nasas_done"))
	assert_true(keeper.talk_of(RAMON).is_done(NASAS))
	# La Esperanza II floats on the shore water nearest him, his to carry.
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	assert_true(routes.offered.any(func(route: RouteData) -> bool: return route.id == BOAT), "offered here now")
	assert_true(routes.is_discovered(BOAT))
	assert_eq(routes.carriers.get(BOAT, &""), RAMON, "Ramón carries it")
	var boat := routes.sightings.get(BOAT) as RouteSighting
	assert_not_null(boat, "his boat off the shore")
	if boat == null:
		return
	var boat_cell: Vector2i = CreatureNav.cell_of(boat.position)
	assert_true([DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS].has(shell.session.terrain.terrain_at(boat_cell)), "on the water")
	assert_eq(boat_cell, IslandRoutes.shore_water_cell(shell.session.terrain, built.size, spot, [] as Array[Vector2i]), "the shore water nearest him")
	assert_false(routes.grant(BOAT, RAMON, spot), "granted once")
	assert_false(routes.grant(&"no_such_route", RAMON, spot), "an unknown route is not")
	var after: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_string_starts_with(String(after[-1]), "ramon_las_nasas_after_", "he talks about the boat")
	# Boarding her takes the lone player on; he sails with his boat.
	body.global_position = boat.global_position
	boat._process(0.0)
	boat.use(body)
	assert_true(routes.has_left(1), "aboard La Esperanza II")
	assert_true(shell.session.run_record.has_flag(&"rode_with_ramon"), "the run remembers who carried them")
	await wait_process_frames(2)
	assert_null(keeper.body_of(RAMON), "he sailed with his boat")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.is_empty():
		return
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, BOAT)
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_physics_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone player lands")
	assert_eq(shell.travel.history.current_index(), 4, "on the next island")
	assert_null(shell.session.get_node_or_null("Raft"), "the borrowed boat is not beached")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_island_loaded_anew_lays_again_while_open_and_keeps_the_boat_once_paid() -> void:
	var shell := rig.shell(RUN_SEED)
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	if keeper.body_of(RAMON) == null:
		fail_test("Ramón by his traps")
		return
	PeopleRig.talk(shell, RAMON)
	_mend(shell)
	await wait_process_frames(2)
	assert_eq(_traps(shell).size(), 4)
	# On to island 4 and back to island 3 rebuilt (a capture's restart): the traps lie again.
	shell.travel.travel(&"reef_traps")
	await wait_process_frames(2)
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 3, "island 3 rebuilt")
	assert_not_null(keeper.body_of(RAMON), "he stands again")
	assert_eq(_traps(shell).size(), 4, "his traps lie again while the favour is open")
	await _haul(shell)
	assert_eq(PeopleRig.talk(shell, RAMON), DONE)
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	assert_not_null(routes.sightings.get(BOAT), "the boat")
	# Again: the boat is there once more, carried by him, and no trap lies.
	shell.travel.travel(&"reef_traps")
	await wait_process_frames(2)
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 3)
	routes = shell.session.get_node(^"Routes") as IslandRoutes
	assert_true(routes.offered.any(func(route: RouteData) -> bool: return route.id == BOAT), "the granted boat is offered again")
	assert_eq(routes.carriers.get(BOAT, &""), RAMON)
	assert_not_null(routes.sightings.get(BOAT), "and floats again")
	assert_eq(_traps(shell).size(), 0, "a favour done lays nothing")


func test_a_run_where_nobody_asks_lays_nothing() -> void:
	var shell := rig.shell(RUN_SEED)
	await rig.go_to(shell, 3)
	_spawner(shell)
	assert_not_null(NpcKeeper.of(shell.session).body_of(RAMON), "Ramón by his traps")
	await wait_process_frames(10)
	assert_eq(_traps(shell).size(), 0, "no trap")
	assert_eq(_morays(shell).size(), 0, "no moray")
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	assert_false(routes.offered.any(func(route: RouteData) -> bool: return route.id == BOAT), "no boat")


func test_a_grant_refuses_what_it_cannot_float_and_an_effect_grants_by_the_actor() -> void:
	var shell := rig.shell(RUN_SEED)
	await rig.go_to(shell, 3)
	var body := shell.session.body(1)
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	var spot: Vector2i = CreatureNav.cell_of(body.global_position)
	assert_false(routes.grant(&"no_such_route", RAMON, spot), "an unknown route")
	# A route the journey's last island does not offer, asked there.
	routes._last_island = true
	assert_false(routes.grant(&"binoculars_swim", &"", spot), "not on the last island")
	routes._last_island = false
	# A boat with no shore water to float on.
	var ground: TerrainQuery = routes._terrain
	routes._terrain = GridTerrain.new()
	assert_false(routes.grant(BOAT, RAMON, spot), "no shore water, no boat")
	routes._terrain = ground
	assert_false(routes.offered.any(func(route: RouteData) -> bool: return route.id == BOAT), "nothing changed")
	assert_true(routes.granted.is_empty())
	# An effect anywhere else grants it by the actor, carried by nobody by name.
	var effect := EffectData.new()
	effect.kind = EffectData.Kind.GRANT_ROUTE
	effect.ref_id = BOAT
	EffectApplier.apply(effect, body, body)
	assert_true(routes.offered.any(func(route: RouteData) -> bool: return route.id == BOAT), "offered by the effect")
	assert_false(routes.carriers.has(BOAT), "nobody carries it by name")
	var boat := routes.sightings.get(BOAT) as RouteSighting
	assert_not_null(boat)
	if boat != null:
		assert_eq(CreatureNav.cell_of(boat.position), IslandRoutes.shore_water_cell(shell.session.terrain, shell.island.built.size, spot, [] as Array[Vector2i]), "the shore water nearest the actor")
	assert_eq(routes.granted.get(BOAT, {}).get("npc", &"x"), &"")


func test_solo_on_the_last_cay_he_does_not_ask_for_traps_that_are_not_there() -> void:
	var shell := rig.shell(RUN_SEED)
	var body := shell.session.body(1)
	await rig.go_to(shell, 4)
	var keeper := NpcKeeper.of(shell.session)
	assert_not_null(keeper.body_of(RAMON), "Ramón waits on the last cay")
	PeopleRig.talk(shell, RAMON)
	var mended: Array[StringName] = _mend(shell)
	assert_eq(mended[0], &"ramon_la_nasa_done_1", "his thanks")
	assert_false(mended.has(OFFER[0]), "and no traps to pull")
	assert_false(keeper.talk_of(RAMON).was_asked(NASAS))
	assert_eq(_traps(shell).size(), 0)
	var later: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_true((later[later.size() - 1] as String).begins_with("ramon_la_nasa_after"), "nor a reminder of them")
	# Four carried from the first reef are still his, and still paid for.
	body.inventory.add(TRAP, 4)
	assert_eq(PeopleRig.talk(shell, RAMON), DONE)


func test_solo_asked_on_the_first_reef_he_drops_it_on_the_last_cay() -> void:
	var shell := rig.shell(RUN_SEED)
	await rig.go_to(shell, 3)
	PeopleRig.talk(shell, RAMON)
	_mend(shell)
	var keeper := NpcKeeper.of(shell.session)
	assert_true(keeper.talk_of(RAMON).was_asked(NASAS))
	await rig.go_to(shell, 4)
	var later: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_true((later[later.size() - 1] as String).begins_with("ramon_la_nasa_after"), "the traps stayed on the other reef")
