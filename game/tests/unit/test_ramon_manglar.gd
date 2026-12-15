extends GutTest
## ramon-manglar: since the island 3 fork (el-manglar), about half of all runs reach the mangrove key
## instead of the first reef, so Ramón has a second island-3 rule there. It stands him beside the
## hardwood hammock (`hamaca_dura`, a POI every mangrove has and the key's dry ground: the roots are no
## ground to stand on) and lays the traps' favour by the roots: four traps in the channel shallows
## beside the mangrove within 14 tiles of him, and the reef rule's two morays two tiles from two of them. His first reef keeps its own rule, and the trap lines name no reef. The pure
## rules and every sampled mangrove are checked here; one offline player through the shell, on a
## journey of four whose island 3 is the mangrove (restored after each test), mends his trap, hauls the
## four and is paid La Esperanza II beside him.

const RAMON: StringName = &"ramon"
const MANGROVE: StringName = &"mangrove_maze"
const REEF: StringName = &"reef_traps"
const HAMMOCK: StringName = &"hamaca_dura"
const TRAP: StringName = &"nasa_de_ramon"
const NASAS: StringName = &"ramon_las_nasas"
const BOAT: StringName = &"esperanza_nasas"
const RUN_SEED: int = 7
const SEEDS: Array[int] = [1, 2, 3, 7, 11, 42, 90, 1994]
## How far from the hammock's anchor he may stand: the hammock is dry ground, so he stands beside it
## (the oyster roots, tried first, left him 6 to 48 cells off on twelve seeds: nobody stands in roots).
const BESIDE: float = 2.0
const OFFER: Array[StringName] = [&"ramon_las_nasas_offer_1", &"ramon_las_nasas_offer_2"]
const DONE: Array[StringName] = [&"ramon_las_nasas_done_1", &"ramon_las_nasas_done_2", &"ramon_las_nasas_done_3"]
const TRAP_LINES: Array[StringName] = [&"ramon_las_nasas_offer_1", &"ramon_las_nasas_active_1", &"ramon_watched_ramon_las_nasas_offer_1"]

var rig: PeopleRig = PeopleRig.new(self, "test_ramon_manglar")


func before_each() -> void:
	rig.before()
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", MANGROVE, REEF] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6, 20, 40])
	journey.act_starts = PackedInt32Array([1])
	Journey.use(journey)


func after_each() -> void:
	Journey.use(null)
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


static func _beside(built: IslandLayout, cell: Vector2i, terrain: DataEnums.Terrain) -> bool:
	for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if built.terrain.cells.get(cell + step, -1) == terrain:
			return true
	return false


# --- the rule --------------------------------------------------------------------------------------

func test_his_mangrove_rule_stands_him_on_island_3_by_the_hammock() -> void:
	var npc := _npc()
	var rule := _rule_on(MANGROVE)
	assert_not_null(rule, "a rule for the mangrove key")
	if rule == null:
		return
	assert_eq(npc.spawn_rules.find(rule), 3, "after his other three, which keep their places")
	assert_eq(rule.chain_ids, [MANGROVE] as Array[StringName])
	assert_eq(rule.poi_id, HAMMOCK, "by the hardwood hammock")
	assert_true((GameState.content.get_entry(&"chains", MANGROVE) as ChainData).guaranteed_poi_ids.has(HAMMOCK), "which every mangrove has")
	assert_eq([rule.min_island, rule.max_island, rule.last_island], [3, 3, false])
	assert_eq(NpcPlacement.rule_for(npc, MANGROVE, 3), rule, "the mangrove as island 3")
	assert_null(NpcPlacement.rule_for(npc, MANGROVE, 2), "not before")
	assert_eq(NpcPlacement.rule_for(npc, REEF, 3), npc.spawn_rules[0], "the first reef keeps its own rule")
	assert_ne(NpcPlacement.rule_for(npc, MANGROVE, 4), rule, "island 4 is not his traps' island")


func test_it_lays_the_traps_favour_by_the_roots_with_the_reefs_morays() -> void:
	var rule := _rule_on(MANGROVE)
	var reef := _rule_on(REEF)
	assert_not_null(rule)
	assert_not_null(reef)
	if rule == null or reef == null:
		return
	assert_eq(rule.lays_for, NASAS, "the same favour")
	assert_eq(rule.lays.size(), 2)
	if rule.lays.size() != 2:
		return
	var traps: SpawnEntryData = rule.lays[0]
	assert_eq([traps.kind, traps.ref_id, traps.count], [SpawnEntryData.Kind.ITEM, TRAP, Vector2i(4, 4)])
	assert_eq(traps.on_terrain, [DataEnums.Terrain.SHALLOWS] as Array[DataEnums.Terrain], "in the shallows")
	assert_eq(traps.beside_terrain, [DataEnums.Terrain.MANGROVE] as Array[DataEnums.Terrain], "by the roots")
	assert_eq([traps.within_tiles, traps.apart_tiles, traps.group], [14, 4, &"nasas_ramon"], "his reach, spacing and hold, as on the reef")
	assert_eq(rule.lays[1], reef.lays[1], "the reef's two morays")


func test_his_trap_lines_name_no_reef() -> void:
	var dialogue := GameState.content.get_entry(&"dialogue", &"ramon_talk") as DialogueData
	assert_not_null(dialogue)
	if dialogue == null:
		return
	var talk := NpcTalk.create(_npc(), GameState.content)
	for id: StringName in TRAP_LINES:
		var line := talk.line(id)
		assert_not_null(line, String(id))
		if line == null:
			continue
		assert_false(line.text_es.contains("arrecife"), "%s fits the mangrove too" % id)
		assert_false(line.text_en.contains("reef"), "%s fits the mangrove too" % id)
		assert_true(line.text_es.contains("bajo"), "%s: in the shallows" % id)


func test_on_every_sampled_mangrove_he_stands_by_the_hammock_and_his_traps_fit() -> void:
	var chain := GameState.content.get_entry(&"chains", MANGROVE) as ChainData
	var rule := _rule_on(MANGROVE)
	if chain == null or rule == null:
		fail_test("the mangrove chain and his rule")
		return
	for seed_value: int in SEEDS:
		var island: GeneratedIsland = IslandSource.generated_island(chain, 3, seed_value, GameState.content)
		var built: IslandLayout = island.built
		var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, HAMMOCK)
		assert_ne(anchor, NpcPlacement.NO_CELL, "seed %d has the hammock" % seed_value)
		var cell: Vector2i = NpcPlacement.cell_for(built, anchor)
		assert_ne(cell, NpcPlacement.NO_CELL, "seed %d places him" % seed_value)
		if anchor == NpcPlacement.NO_CELL or cell == NpcPlacement.NO_CELL:
			continue
		assert_lte(Vector2(cell - anchor).length(), BESIDE, "seed %d: beside the hammock (%s, %s)" % [seed_value, cell, anchor])
		assert_true(NpcPlacement.DRY.has(built.terrain.terrain_at(cell)), "seed %d: on dry ground" % seed_value)
		var reachable: Dictionary[Vector2i, bool] = built.reachable_from(built.landing_cells()[0])
		assert_true(reachable.has(cell), "seed %d: a player can walk to him" % seed_value)
		var rng := _rng(FavourLays.lay_seed(seed_value, 3, RAMON, NASAS))
		var traps: Array[Vector2i] = FavourLays.pick_cells(built, rule.lays[0], cell, [] as Array[Vector2i], 4, rng)
		assert_eq(traps.size(), 4, "seed %d: his four traps fit" % seed_value)
		for trap: Vector2i in traps:
			assert_eq(built.terrain.cells.get(trap, -1), DataEnums.Terrain.SHALLOWS, "seed %d: %s in the shallows" % [seed_value, trap])
			assert_lte(_chebyshev(trap, cell), 14, "seed %d: %s within his reach" % [seed_value, trap])
			assert_true(_beside(built, trap, DataEnums.Terrain.MANGROVE), "seed %d: %s by the roots" % [seed_value, trap])
			assert_true(reachable.has(trap), "seed %d: %s can be waded to" % [seed_value, trap])
		var morays: Array[Vector2i] = FavourLays.guard_cells(built, rule.lays[1], traps, traps, 2, rng)
		assert_eq(morays.size(), 2, "seed %d: two morays" % seed_value)
		for index: int in morays.size():
			assert_eq(_chebyshev(morays[index], traps[index]), 2, "seed %d: a moray two tiles from trap %d" % [seed_value, index])


# --- one offline player through the shell ----------------------------------------------------------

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
func _spawner(shell: GameShell) -> void:
	var spawner := CreatureSpawner.new()
	spawner.name = SandbarIsland.CREATURES_NAME
	shell.session.add_child(spawner)
	spawner.setup(shell.session, shell.island.layout)


# Travels the lone player to island 3, the mangrove (the rig's own walk takes the reef).
func _to_the_mangrove(shell: GameShell) -> void:
	while shell.travel.history.current_index() < 3:
		shell.travel.travel(&"coast_cay" if shell.travel.history.current_index() == 1 else MANGROVE)
		await wait_process_frames(2)
	LibretaKeeper.of(shell.session).card.clear()


func test_solo_on_the_mangrove_mends_the_trap_hauls_the_four_and_is_paid_the_boat() -> void:
	var shell := rig.shell(RUN_SEED)
	var body := shell.session.body(1)
	await _to_the_mangrove(shell)
	assert_eq(IslandSource.source_id(shell.travel.island.layout), MANGROVE, "island 3 is the mangrove key")
	var keeper := NpcKeeper.of(shell.session)
	var standing := keeper.body_of(RAMON)
	assert_not_null(standing, "Ramón stands on the mangrove")
	if standing == null:
		return
	var spot: Vector2i = CreatureNav.cell_of(standing.position)
	var built: IslandLayout = shell.island.built
	var island: GeneratedIsland = IslandSource.generated_island(GameState.content.get_entry(&"chains", MANGROVE) as ChainData, 3, shell.travel.run_seed(), GameState.content)
	var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, HAMMOCK)
	assert_lte(Vector2(spot - anchor).length(), BESIDE, "beside the hammock (%s, %s)" % [spot, anchor])
	assert_eq(_traps(shell).size(), 0, "no trap lies there before he asks")
	_spawner(shell)
	var met: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(met.slice(-2), [&"ramon_la_nasa_offer_1", &"ramon_la_nasa_offer_2"] as Array[StringName], "the trap first")
	shell.session.body(1).inventory.add(&"driftwood", 2)
	var mended: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(mended.slice(-2), OFFER, "the traps' ask right after his thanks")
	await wait_process_frames(2)
	var traps := _traps(shell)
	assert_eq(traps.size(), 4, "his four traps")
	var reachable: Dictionary[Vector2i, bool] = built.reachable_from(built.landing_cells()[0])
	var trap_cells: Array[Vector2i] = []
	for trap: WorldItem in traps:
		var cell: Vector2i = CreatureNav.cell_of(trap.position)
		trap_cells.append(cell)
		assert_eq(built.terrain.cells.get(cell, -1), DataEnums.Terrain.SHALLOWS, "%s in the shallows" % cell)
		assert_lte(_chebyshev(cell, spot), 14, "%s within his reach" % cell)
		assert_true(reachable.has(cell), "%s can be waded to" % cell)
		assert_eq(trap.harvest_hold_s, 4.0, "hauled in his set's hold")
	var morays := _morays(shell)
	assert_eq(morays.size(), 2, "two morays")
	for moray: Creature in morays:
		var by_one: bool = false
		for cell: Vector2i in trap_cells:
			by_one = by_one or _chebyshev(CreatureNav.cell_of(moray.position), cell) == 2
		assert_true(by_one, "a moray two tiles from a trap")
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
	var boat := routes.sightings.get(BOAT) as RouteSighting
	assert_not_null(boat, "his boat off the mangrove's shore")
	if boat != null:
		var boat_cell: Vector2i = CreatureNav.cell_of(boat.position)
		# los-mangles: placed on the drawn ground, as every sighting is (the live ground's high tide
		# floods the mangrove's rim, which may lie nearer).
		assert_eq(boat_cell, IslandRoutes.shore_water_cell(built.terrain, built.size, spot, [] as Array[Vector2i]), "the shore water nearest him")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
