extends GutTest
## el-reparto (npcs-dialogue "Ramón on the rocky key"): since the rocky key may be island 3, Ramón has a
## third island-3 rule there, so he stands on island 3 whatever it is. It stands him beside the flotsam
## line (`flotsam_line`, a POI every rocky key has, on its stony beach) and lays the traps' favour as at
## the reef's edge: four traps in the shallows beside deep water, the reef flat or coral within 14 tiles
## of him, and the reef rule's two morays two tiles from two of them. On a rocky key or a mangrove key at
## island 4 he does not stand. The pure rules and every sampled rocky key are checked here; one offline
## player through the shell, on a journey of four whose island 3 is the rocky key (restored after each
## test), mends his trap, hauls the four and is paid La Esperanza II beside him.

const RAMON: StringName = &"ramon"
const ROCK: StringName = &"rock_colony"
const MANGROVE: StringName = &"mangrove_maze"
const REEF: StringName = &"reef_traps"
const FLOTSAM: StringName = &"flotsam_line"
const TRAP: StringName = &"nasa_de_ramon"
const NASAS: StringName = &"ramon_las_nasas"
const BOAT: StringName = &"esperanza_nasas"
const RUN_SEED: int = 7
const SEEDS: Array[int] = [1, 2, 3, 7, 11, 42, 90, 1994]
## How far from the flotsam line's anchor he may stand (beside it, never on it).
const BESIDE: float = 2.0
const OFFER: Array[StringName] = [&"ramon_las_nasas_offer_1", &"ramon_las_nasas_offer_2"]
const DONE: Array[StringName] = [&"ramon_las_nasas_done_1", &"ramon_las_nasas_done_2", &"ramon_las_nasas_done_3"]
const WATER: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.REEF_FLAT, DataEnums.Terrain.CORAL]

var rig: PeopleRig = PeopleRig.new(self, "test_ramon_piedra")


func before_each() -> void:
	rig.before()
	ChainVariants.pin(ROCK, &"")
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", ROCK, REEF] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6, 20, 40])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)


func after_each() -> void:
	Journey.use(null)
	ChainVariants.unpin_all()
	rig.after()


func _npc() -> NpcData:
	return GameState.content.get_entry(&"npcs", RAMON) as NpcData


func _rule_on(chain_id: StringName) -> NpcSpawnRuleData:
	for rule: NpcSpawnRuleData in _npc().spawn_rules:
		if rule.chain_ids.has(chain_id):
			return rule
	return null


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _beside_water(built: IslandLayout, cell: Vector2i) -> bool:
	for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if WATER.has(built.terrain.cells.get(cell + step, -1)):
			return true
	return false


# --- the rule --------------------------------------------------------------------------------------

func test_his_rocky_key_rule_stands_him_on_island_3_by_the_flotsam_line() -> void:
	var npc := _npc()
	var rule := _rule_on(ROCK)
	assert_not_null(rule, "a rule for the rocky key")
	if rule == null:
		return
	assert_eq(npc.spawn_rules.find(rule), 4, "after his other four, which keep their places")
	assert_eq(rule.chain_ids, [ROCK] as Array[StringName])
	assert_eq(rule.poi_id, FLOTSAM, "by the flotsam line")
	assert_true(_chain(ROCK).guaranteed_poi_ids.has(FLOTSAM), "which every rocky key has")
	assert_eq([rule.min_island, rule.max_island, rule.last_island], [3, 3, false])
	# On the shipped journey, where island 4 is not the last (his last-island rule).
	Journey.use(null)
	assert_eq(NpcPlacement.rule_for(npc, ROCK, 3), rule, "the rocky key as island 3")
	assert_null(NpcPlacement.rule_for(npc, ROCK, 4), "not the rocky key as island 4")
	assert_null(NpcPlacement.rule_for(npc, MANGROVE, 4), "nor the mangrove as island 4")
	assert_eq(NpcPlacement.rule_for(npc, REEF, 3), npc.spawn_rules[0], "the first reef keeps its own rule")
	assert_eq(NpcPlacement.rule_for(npc, MANGROVE, 3), npc.spawn_rules[3], "and the mangrove its own")


func test_it_lays_the_traps_favour_as_at_the_reefs_edge() -> void:
	var rule := _rule_on(ROCK)
	var reef := _rule_on(REEF)
	assert_not_null(rule)
	assert_not_null(reef)
	if rule == null or reef == null:
		return
	assert_eq(rule.lays_for, NASAS, "the same favour")
	assert_eq(rule.lays, reef.lays, "the reef's traps and morays")


func test_on_every_sampled_rocky_key_he_stands_by_the_flotsam_line_and_his_traps_fit() -> void:
	var chain := _chain(ROCK)
	var rule := _rule_on(ROCK)
	if chain == null or rule == null:
		fail_test("the rocky key chain and his rule")
		return
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = IslandSource.generated_island(chain, 3, seed_value, GameState.content)
		var built: IslandLayout = island.built
		var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, FLOTSAM)
		assert_ne(anchor, NpcPlacement.NO_CELL, "seed %d has the flotsam line" % seed_value)
		var cell: Vector2i = NpcPlacement.cell_for(built, anchor)
		assert_ne(cell, NpcPlacement.NO_CELL, "seed %d places him" % seed_value)
		if anchor == NpcPlacement.NO_CELL or cell == NpcPlacement.NO_CELL:
			continue
		assert_lte(Vector2(cell - anchor).length(), BESIDE, "seed %d: beside the flotsam line (%s, %s)" % [seed_value, cell, anchor])
		assert_true(NpcPlacement.DRY.has(built.terrain.terrain_at(cell)), "seed %d: on dry ground" % seed_value)
		var reachable: Dictionary[Vector2i, bool] = built.reachable_from(built.landing_cells()[0])
		assert_true(reachable.has(cell), "seed %d: a player can walk to him" % seed_value)
		var rng := _rng(FavourLays.lay_seed(seed_value, 3, RAMON, NASAS))
		var traps: Array[Vector2i] = FavourLays.pick_cells(built, rule.lays[0], cell, [] as Array[Vector2i], 4, rng)
		assert_eq(traps.size(), 4, "seed %d: his four traps fit" % seed_value)
		for trap: Vector2i in traps:
			assert_eq(built.terrain.cells.get(trap, -1), DataEnums.Terrain.SHALLOWS, "seed %d: %s in the shallows" % [seed_value, trap])
			assert_lte(_chebyshev(trap, cell), 14, "seed %d: %s within his reach" % [seed_value, trap])
			assert_true(_beside_water(built, trap), "seed %d: %s beside deep water, the reef flat or coral" % [seed_value, trap])
			assert_true(reachable.has(trap), "seed %d: %s can be waded to" % [seed_value, trap])
		var morays: Array[Vector2i] = FavourLays.guard_cells(built, rule.lays[1], traps, traps, 2, rng)
		assert_eq(morays.size(), 2, "seed %d: two morays" % seed_value)


static func _chain(id: StringName) -> ChainData:
	return GameState.content.get_entry(&"chains", id) as ChainData


# --- one offline player through the shell ----------------------------------------------------------

func _traps(shell: GameShell) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == TRAP:
			found.append(item)
	return found


# The island's creature spawner, never started (the rig turns creatures off): what a favour lays
# goes down through it.
func _spawner(shell: GameShell) -> void:
	var spawner := CreatureSpawner.new()
	spawner.name = SandbarIsland.CREATURES_NAME
	shell.session.add_child(spawner)
	spawner.setup(shell.session, shell.island.layout)


# Travels the lone player to island 3, the rocky key.
func _to_the_rock(shell: GameShell) -> void:
	while shell.travel.history.current_index() < 3:
		shell.travel.travel(&"coast_cay" if shell.travel.history.current_index() == 1 else ROCK)
		await wait_process_frames(2)
	LibretaKeeper.of(shell.session).card.clear()


func test_solo_on_the_rocky_key_mends_the_trap_hauls_the_four_and_is_paid_the_boat() -> void:
	var shell := rig.shell(RUN_SEED)
	var body := shell.session.body(1)
	await _to_the_rock(shell)
	assert_eq(IslandSource.source_id(shell.travel.island.layout), ROCK, "island 3 is the rocky key")
	var keeper := NpcKeeper.of(shell.session)
	var standing := keeper.body_of(RAMON)
	assert_not_null(standing, "Ramón stands on the rocky key")
	if standing == null:
		return
	var spot: Vector2i = CreatureNav.cell_of(standing.position)
	var built: IslandLayout = shell.island.built
	var island: GeneratedIsland = IslandSource.generated_island(_chain(ROCK), 3, shell.travel.run_seed(), GameState.content)
	var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, FLOTSAM)
	assert_lte(Vector2(spot - anchor).length(), BESIDE, "beside the flotsam line (%s, %s)" % [spot, anchor])
	assert_not_null(keeper.body_of(&"el_loco"), "El Loco keeps his cave")
	assert_eq(_traps(shell).size(), 0, "no trap lies there before he asks")
	_spawner(shell)
	var met: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(met.slice(-2), [&"ramon_la_nasa_offer_1", &"ramon_la_nasa_offer_2"] as Array[StringName], "the trap first")
	body.inventory.add(&"driftwood", 2)
	var mended: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(mended.slice(-2), OFFER, "the traps' ask right after his thanks")
	await wait_process_frames(2)
	var traps := _traps(shell)
	assert_eq(traps.size(), 4, "his four traps")
	var reachable: Dictionary[Vector2i, bool] = built.reachable_from(built.landing_cells()[0])
	for trap: WorldItem in traps:
		var cell: Vector2i = CreatureNav.cell_of(trap.position)
		assert_eq(built.terrain.cells.get(cell, -1), DataEnums.Terrain.SHALLOWS, "%s in the shallows" % cell)
		assert_lte(_chebyshev(cell, spot), 14, "%s within his reach" % cell)
		assert_true(reachable.has(cell), "%s can be waded to" % cell)
	# The lone player hauls the four and hands them over.
	for trap: WorldItem in traps:
		body.global_position = trap.global_position
		trap.interactable.use(body)
	await wait_process_frames(2)
	assert_eq(body.inventory.count_id(TRAP), 4, "four traps in the bag")
	var paid: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(paid, DONE)
	assert_true(shell.session.run_record.has_flag(&"ramon_las_nasas_done"))
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	assert_eq(routes.carriers.get(BOAT, &""), RAMON, "La Esperanza II, his to carry")
	assert_not_null(routes.sightings.get(BOAT), "his boat off the rocky key's shore")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
