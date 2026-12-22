extends GutTest
## mareas (weather-daynight "Tides"), with exactly 1 player, offline: the tide is a reading of the
## one clock (two lows and two highs a day by data); at low tide the band of shallows beside the
## beach is dry sand for the player and for the creatures' grids, at high tide it is water again;
## the reef's cave gets an inner chamber whose cache can be searched only at low tide, and staying
## in it past the turn costs; the clock row shows the tide.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const FRAME_S: float = 1.0 / 60.0
const HIGH_S: float = 10.0
const LOW_S: float = 100.0
## reef-growth: the journey's first reef (island 3) is too small for the cave; from island 4 on every
## reef has it.
const REEFS: int = 12
const REEF_INDEX: int = 4

static var _reefs: Dictionary[int, GeneratedIsland] = {}

var session: CoopSession
var me: PlayerBody
var tuning: TideTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	tuning = TideTuning.standard()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _keeper(built: IslandLayout, chamber_seed: int = 7) -> TideKeeper:
	session.terrain = built.terrain
	me.terrain = built.terrain
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, built, chamber_seed)
	return keeper


func _at(keeper: TideKeeper, seconds: float) -> void:
	session.climate.time_of_day_s = seconds
	keeper.step()


func _generated(run_seed: int) -> GeneratedIsland:
	if not _reefs.has(run_seed):
		_reefs[run_seed] = IslandGenerator.generate(run_seed, REEF_INDEX, ReefSamples.chain())
	return _reefs[run_seed]


# The first sample reef whose cave has room for a chamber.
func _reef() -> IslandLayout:
	for run_seed: int in range(1, REEFS + 1):
		var built: IslandLayout = IslandLayout.build(_generated(run_seed).layout)
		if not TideBand.chamber(built, tuning, 7).is_empty():
			return built
	return null


func _hold(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(FRAME_S)
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	me.advance(FRAME_S)


func _laid() -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion():
			found[item.item_id] = found.get(item.item_id, 0) + item.count
	return found


# --- the clock ----------------------------------------------------------------------------------

func test_a_day_has_two_lows_and_two_highs_by_data() -> void:
	assert_eq(tuning.problems(), PackedStringArray())
	var lows: int = 0
	var highs: int = 0
	var was: bool = Tide.is_low(tuning, DayClock.DAY_S - 0.5)
	for second: int in int(DayClock.DAY_S):
		var now: bool = Tide.is_low(tuning, float(second))
		if now != was:
			if now:
				lows += 1
			else:
				highs += 1
		was = now
	assert_eq(lows, 2, "two lows begin in a day")
	assert_eq(highs, 2, "two highs begin in a day")


func test_the_tide_is_the_same_reading_of_the_clock_every_day() -> void:
	assert_false(Tide.is_low(tuning, HIGH_S))
	assert_true(Tide.is_low(tuning, LOW_S))
	assert_eq(Tide.is_low(tuning, LOW_S + DayClock.DAY_S), Tide.is_low(tuning, LOW_S), "day 2 is day 1")
	assert_almost_eq(Tide.next_turn_in_s(tuning, HIGH_S), tuning.turns_s[0] - HIGH_S, 0.001)
	var last: float = tuning.turns_s[tuning.turns_s.size() - 1]
	assert_almost_eq(Tide.next_turn_in_s(tuning, last + 1.0), DayClock.DAY_S - last - 1.0 + tuning.turns_s[0], 0.001, "the night's tide turns after dawn")
	assert_eq(Tide.warn_step(tuning, HIGH_S), 0)
	assert_eq(Tide.warn_step(tuning, tuning.turns_s[0] - 1.0), tuning.warn_steps, "the last step just before the turn")
	assert_eq(Tide.warn_step(tuning, tuning.turns_s[0] - tuning.warn_s + 1.0), 1)


func test_odd_or_unordered_turns_are_reported() -> void:
	var odd := tuning.duplicate() as TideTuning
	odd.turns_s = [90.0, 270.0, 450.0]
	assert_eq(odd.problems().size(), 1)
	var mixed := tuning.duplicate() as TideTuning
	mixed.turns_s = [270.0, 90.0]
	assert_eq(mixed.problems().size(), 1)


# --- the band -----------------------------------------------------------------------------------

func test_the_band_is_the_shallows_beside_the_beach() -> void:
	var built := IslandLayout.build(SANDBAR)
	var band: Array[Vector2i] = TideBand.cells(built, tuning.band_tiles)
	assert_gt(band.size(), 10, "the sandbar has a shoreline")
	var taken: Array[Vector2i] = []
	taken.append_array(built.drink_spots)
	taken.append_array(built.tide_pools)
	for entry: Dictionary in built.pickups:
		taken.append(entry["cell"])
	for cell: Vector2i in band:
		assert_eq(built.terrain.cells[cell], DataEnums.Terrain.SHALLOWS)
		var beside: bool = false
		for step: Vector2i in TideBand.STEPS:
			beside = beside or built.terrain.cells.get(cell + step) == DataEnums.Terrain.BEACH
		assert_true(beside, "%s touches the beach" % cell)
		assert_false(taken.has(cell), "nothing stands on %s" % cell)
	assert_eq(TideBand.cells(IslandLayout.build(SANDBAR), tuning.band_tiles), band, "the same wherever it is worked out")


func test_low_tide_uncovers_the_band_and_high_tide_floods_it() -> void:
	var built := IslandLayout.build(SANDBAR)
	var keeper := _keeper(built)
	var cell: Vector2i = keeper.band[0]
	assert_eq(session.terrain, keeper.live as TerrainQuery, "the session reads the live ground")
	assert_eq(me.terrain, keeper.live as TerrainQuery, "and so does the player")
	_at(keeper, HIGH_S)
	assert_false(keeper.low)
	assert_eq(me.terrain.terrain_at(cell), DataEnums.Terrain.SHALLOWS)
	watch_signals(keeper)
	_at(keeper, LOW_S)
	assert_true(keeper.low)
	assert_signal_emitted_with_parameters(keeper, "turned", [true])
	assert_eq(me.terrain.terrain_at(cell), DataEnums.Terrain.BEACH, "dry sand at low tide")
	assert_true(keeper.is_exposed(cell))
	assert_eq(built.terrain.terrain_at(cell), DataEnums.Terrain.SHALLOWS, "the built layout is never changed")
	# A player caught on the band by the flood is simply wading: nothing is taken.
	me.position = IslandLayout.cell_center(cell)
	var energy: float = me.meters.energy
	var morale: float = me.meters.morale
	_at(keeper, tuning.turns_s[1] + 1.0)
	assert_false(keeper.low)
	assert_eq(me.terrain.terrain_at(me.cell()), DataEnums.Terrain.SHALLOWS)
	assert_eq(me.meters.energy, energy)
	assert_eq(me.meters.morale, morale)
	assert_eq(keeper.sent_count, 0, "solo sends nothing")


func test_the_sandbar_has_no_cave_and_no_chamber() -> void:
	var keeper := _keeper(IslandLayout.build(SANDBAR))
	assert_eq(keeper.chamber.size(), 0)
	assert_null(keeper.cache)
	assert_eq(keeper.mark, TideBand.NO_CELL)


# --- creatures ----------------------------------------------------------------------------------

func test_the_creature_grids_follow_the_tide() -> void:
	var built := IslandLayout.build(SANDBAR)
	var keeper := _keeper(built)
	var nav := CreatureNav.build(built.terrain, built.size)
	var cell: Vector2i = keeper.band[0]
	var dry: AStarGrid2D = nav.dry()
	var shore: AStarGrid2D = nav.water(0)
	_at(keeper, HIGH_S)
	keeper.bind(nav)
	assert_true(dry.is_point_solid(cell), "water to a crab at high tide")
	assert_false(shore.is_point_solid(cell))
	assert_eq(nav.land.get_point_weight_scale(cell), 2.0)
	_at(keeper, LOW_S)
	assert_false(dry.is_point_solid(cell), "sand to a crab at low tide")
	assert_true(shore.is_point_solid(cell), "no water for a fish")
	assert_eq(nav.land.get_point_weight_scale(cell), 1.0)
	assert_true(nav.water(1).is_point_solid(cell), "a grid built later reads the tide too")
	# A path over the dry grid may now cross the uncovered cell, and is planned again at high tide.
	var beach: Vector2i = TideBand.NO_CELL
	for step: Vector2i in TideBand.STEPS:
		if built.terrain.cells.get(cell + step) == DataEnums.Terrain.BEACH:
			beach = cell + step
	assert_eq(dry.get_id_path(beach, cell).size(), 2)
	_at(keeper, tuning.turns_s[1] + 1.0)
	assert_true(dry.is_point_solid(cell))
	assert_eq(nav.kind_at(cell), DataEnums.Terrain.SHALLOWS)


func test_a_stranded_creature_has_somewhere_to_go() -> void:
	var land: Array = [CreatureData.Domain.LAND]
	var fish: Array = [CreatureData.Domain.SHALLOW, CreatureData.Domain.DEEP]
	assert_true(TideKeeper.suits(land, DataEnums.Terrain.BEACH))
	assert_false(TideKeeper.suits(land, DataEnums.Terrain.SHALLOWS))
	assert_false(TideKeeper.suits(land, DataEnums.Terrain.DEEP))
	assert_true(TideKeeper.suits(fish, DataEnums.Terrain.SHALLOWS))
	assert_false(TideKeeper.suits(fish, DataEnums.Terrain.BEACH))
	assert_true(TideKeeper.suits([CreatureData.Domain.AIR], DataEnums.Terrain.DEEP))
	var keeper := _keeper(IslandLayout.build(SANDBAR))
	_at(keeper, LOW_S)
	for cell: Vector2i in keeper.band:
		var water: Vector2i = keeper.nearest_suited(cell, fish)
		assert_ne(water, TideBand.NO_CELL, "water within reach of %s" % cell)
		assert_true(TerrainQuery.is_water(keeper.live.terrain_at(water)))
	_at(keeper, HIGH_S)
	for cell: Vector2i in keeper.band:
		var sand: Vector2i = keeper.nearest_suited(cell, land)
		assert_ne(sand, TideBand.NO_CELL, "dry ground within reach of %s" % cell)
		assert_false(TerrainQuery.is_water(keeper.live.terrain_at(sand)))


# --- the chamber --------------------------------------------------------------------------------

func test_reef_caves_get_a_chamber_in_the_rock() -> void:
	var with_chamber: int = 0
	var with_cave: int = 0
	for run_seed: int in range(1, REEFS + 1):
		var generated: GeneratedIsland = _generated(run_seed)
		var built := IslandLayout.build(generated.layout)
		var cave: Array[Vector2i] = TideBand.cave_cells(built)
		if cave.is_empty():
			# A reef whose cave fitted nowhere (the generator's fallback island) has no chamber.
			assert_eq(TideBand.chamber(built, tuning, 7).size(), 0)
			continue
		with_cave += 1
		var chamber_seed: int = TideBand.layout_seed(generated.layout, REEF_INDEX)
		var chamber: Array[Vector2i] = TideBand.chamber(built, tuning, chamber_seed)
		assert_eq(TideBand.chamber(IslandLayout.build(generated.layout), tuning, chamber_seed), chamber, "the same on every peer")
		if chamber.is_empty():
			continue
		with_chamber += 1
		assert_lte(chamber.size(), tuning.chamber_cells)
		var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.landing_cells()[0])
		for cell: Vector2i in chamber:
			assert_eq(built.terrain.cells[cell], DataEnums.Terrain.ROCK)
			assert_false(built.terrain.is_shaded(cell), "outside the shade")
			assert_true(walk.has(cell), "reachable on foot")
			var near: int = TideBand._nearest(cell, cave)
			assert_between(near, tuning.chamber_min_tiles, tuning.chamber_max_tiles)
		for entry: Dictionary in built.pickups:
			assert_false(chamber.has(entry["cell"]), "no pick-up in the chamber")
		assert_ne(TideBand.mark_cell(built, chamber), TideBand.NO_CELL, "the mark has a rock to stand on")
	assert_gt(with_cave, REEFS / 3, "the sample has caves")
	assert_eq(with_chamber, with_cave, "every cave has room for its chamber")


func test_the_cache_is_searched_only_at_low_tide_and_once() -> void:
	var built := _reef()
	assert_not_null(built)
	if built == null:
		return
	var keeper := _keeper(built)
	me.position = keeper.cache.position + Vector2(-6.0, 0.0)
	_at(keeper, HIGH_S)
	assert_false(keeper.cache.enabled, "under water")
	assert_eq(keeper.live.terrain_at(keeper.chamber[0]), DataEnums.Terrain.DEEP, "the chamber is flooded")
	_hold(tuning.cache_hold_s + 0.5)
	assert_eq(_laid().size(), 0)
	_at(keeper, LOW_S)
	assert_eq(keeper.live.terrain_at(keeper.chamber[0]), DataEnums.Terrain.ROCK)
	assert_true(keeper.cache.enabled)
	_hold(tuning.cache_hold_s - 0.5)
	assert_false(keeper.cache_is_open(), "the hold is not done")
	_hold(tuning.cache_hold_s + 0.5)
	assert_true(keeper.cache_is_open())
	var wanted: Dictionary[StringName, int] = {}
	for row: TideLoot in keeper.cache_contents():
		wanted[row.item_id] = row.count
	assert_eq(wanted.size(), tuning.cache_rolls)
	assert_eq(_laid(), wanted, "what the table rolled for this island lies beside it")
	assert_false(keeper.cache.enabled, "once")
	assert_eq(keeper.sent_count, 0, "solo sends nothing")


func test_the_cache_holds_only_shipped_items() -> void:
	assert_gt(tuning.cache_loot.size(), tuning.cache_rolls)
	for row: TideLoot in tuning.cache_loot:
		assert_true(GameState.content.has_entry(&"items", row.item_id), String(row.item_id))


func test_staying_past_the_turn_costs() -> void:
	var built := _reef()
	if built == null:
		fail_test("no reef with a chamber")
		return
	var keeper := _keeper(built)
	_at(keeper, LOW_S)
	me.position = IslandLayout.cell_center(keeper.chamber[0])
	me.inventory.add(&"rope", 2)
	me.held_slot = 0
	me.meters.energy = 80.0
	me.meters.morale = 80.0
	keeper.roll = func() -> float: return 0.0
	watch_signals(keeper)
	_at(keeper, tuning.turns_s[1] + 0.5)
	assert_signal_emitted(keeper, "caught")
	assert_almost_eq(me.meters.energy, 80.0 + tuning.caught_meters[DataEnums.Meter.ENERGY], 0.01)
	assert_almost_eq(me.meters.morale, 80.0 + tuning.caught_meters[DataEnums.Meter.MORALE], 0.01)
	assert_eq(me.inventory.count_id(&"rope"), 2 - tuning.sweep_units, "the water took what was in hand")
	assert_eq(_laid().get(&"rope", 0), tuning.sweep_units, "and left it floating in the chamber")
	assert_eq(me.terrain.terrain_at(me.cell()), DataEnums.Terrain.DEEP, "the way out is a swim")


func test_a_lucky_hand_keeps_its_item_and_the_shore_never_catches() -> void:
	var built := _reef()
	if built == null:
		fail_test("no reef with a chamber")
		return
	var keeper := _keeper(built)
	_at(keeper, LOW_S)
	me.position = IslandLayout.cell_center(keeper.chamber[0])
	me.inventory.add(&"rope", 2)
	me.held_slot = 0
	keeper.roll = func() -> float: return 0.99
	_at(keeper, tuning.turns_s[1] + 0.5)
	assert_eq(me.inventory.count_id(&"rope"), 2)
	# Out of the chamber at the next flood: nothing.
	_at(keeper, tuning.turns_s[2] + 0.5)
	me.position = IslandLayout.cell_center(built.landing_cells()[0])
	me.meters.energy = 80.0
	watch_signals(keeper)
	_at(keeper, tuning.turns_s[3] + 0.5)
	assert_signal_not_emitted(keeper, "caught")
	assert_eq(me.meters.energy, 80.0)


# --- the island and the HUD ---------------------------------------------------------------------

func test_the_island_furnishes_its_tide() -> void:
	var island := (load("res://scenes/levels/sandbar_island.tscn") as PackedScene).instantiate() as SandbarIsland
	island.with_creatures = false
	add_child_autofree(island)
	session.terrain = island.terrain
	island.furnish(session)
	var keeper := TideKeeper.of(session)
	assert_not_null(keeper)
	assert_eq(island.terrain, keeper.live, "the island hands out the live ground")
	assert_eq(session.terrain, keeper.live as TerrainQuery)
	assert_ne(island.built.terrain, keeper.live, "and keeps its own as it was built")
	assert_gt(keeper.band.size(), 0)


func test_the_islands_creatures_follow_the_tide() -> void:
	var island := (load("res://scenes/levels/sandbar_island.tscn") as PackedScene).instantiate() as SandbarIsland
	add_child_autofree(island)
	session.terrain = island.terrain
	session.climate.time_of_day_s = LOW_S
	island.furnish(session)
	var keeper := TideKeeper.of(session)
	var spawner := session.get_node(^"Creatures") as CreatureSpawner
	keeper.step()
	assert_eq(spawner.world.terrain, keeper.live, "the creatures' world reads the live ground")
	var cell: Vector2i = keeper.band[0]
	assert_false(spawner.nav.dry().is_point_solid(cell), "the spawner's own grid has the low tide")
	spawner.spawn_permanent()
	var moved: Array[Creature] = spawner.creatures()
	assert_gt(moved.size(), 0, "the sandbar has its creatures")
	# Every creature is put on the uncovered sand, then the flood comes.
	for creature: Creature in moved:
		creature.position = CreatureNav.center_of(cell)
	_at(keeper, tuning.turns_s[1] + 1.0)
	assert_true(spawner.nav.dry().is_point_solid(cell))
	var stranded: int = 0
	for creature: Creature in moved:
		var at: Vector2i = CreatureNav.cell_of(creature.position)
		assert_true(TideKeeper.suits(creature.data.domains, keeper.live.terrain_at(at)), "%s can use the cell it is on" % creature.data.id)
		if at != cell:
			stranded += 1
	assert_eq(keeper.unstuck_count, stranded, "only the ones the water stranded were moved")


func test_the_clock_row_shows_the_tide() -> void:
	var keeper := _keeper(IslandLayout.build(SANDBAR))
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	_at(keeper, tuning.turns_s[3] + 5.0)
	hud.refresh()
	var mark := hud.get_node_or_null(NodePath(TideMark.NAME)) as TideMark
	assert_not_null(mark)
	assert_true(mark.visible)
	assert_false(mark.low)
	assert_eq(mark.pips_lit, TideMark.PIPS, "a tide with most of its time left")
	assert_false(mark.warning)
	_at(keeper, tuning.turns_s[1] - 2.0)
	hud.refresh()
	assert_true(mark.low)
	assert_eq(mark.pips_lit, 1, "nearly over")
	assert_true(mark.warning, "the flood is coming")
	# The mark stands in the gap left of the clock window, clear of it and of the meters window.
	var window := hud.clock.get_parent() as Control
	var at := Rect2(mark.global_position - Vector2.ONE, TideMark.MARK_SIZE + Vector2(2.0, 2.0))
	assert_false(at.intersects(window.get_global_rect()), "clear of the clock window")
	assert_gte(at.position.x, 136.0, "clear of the meters window")
	assert_almost_eq(at.end.x, window.get_global_rect().position.x - TideMark.GAP_PX + 1.0, 0.5)
	# No tide, no mark (a crossing has no keeper).
	session.remove_child(keeper)
	keeper.queue_free()
	hud.refresh()
	assert_false(mark.visible)
