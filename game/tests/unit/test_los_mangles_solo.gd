extends GutTest
## los-mangles with exactly 1 player, offline: on the mangrove key the high tide floods the
## mangrove's rim (the roots one cell from the sea) to wading water and the low tide gives the roots
## back; the creatures' grids follow; the skiff's start, the POIs and what lies on the island keep
## their roots dry; no other island has a rim.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const SEEDS: Array[int] = [1, 2, 3, 7]

var session: CoopSession
var me: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _mangrove(seed_value: int) -> IslandLayout:
	var chain := GameState.content.get_entry(&"chains", &"mangrove_maze") as ChainData
	return IslandGenerator.generate(seed_value, 3, chain).built


func _keeper(built: IslandLayout) -> TideKeeper:
	session.terrain = built.terrain
	me.terrain = built.terrain
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	session.climate.time_of_day_s = 50.0
	keeper.setup(session, built, 7)
	return keeper


func _at(keeper: TideKeeper, seconds: float) -> void:
	session.climate.time_of_day_s = seconds
	keeper.step()


func test_the_rim_is_data() -> void:
	assert_eq(TideTuning.standard().mangrove_flood_tiles, 1)


func test_every_mangrove_key_has_a_rim_of_roots_beside_the_sea() -> void:
	for seed_value: int in SEEDS:
		var built := _mangrove(seed_value)
		var rim: Array[Vector2i] = TideBand.mangrove_rim(built, 1)
		assert_gt(rim.size(), 20, "seed %d: a rim to flood" % seed_value)
		for cell: Vector2i in rim:
			assert_eq(built.terrain.cells[cell], DataEnums.Terrain.MANGROVE)
			var by_sea: bool = false
			for step: Vector2i in TideBand.STEPS:
				if TerrainQuery.is_water(built.terrain.cells.get(cell + step, DataEnums.Terrain.DEEP)):
					by_sea = true
			assert_true(by_sea, "seed %d: %s touches the water" % [seed_value, cell])
		for at: Vector2i in built.route_starts.values() + built.poi_cells.values():
			assert_false(rim.has(at), "seed %d: the skiff and the POIs stay dry" % seed_value)


func test_no_other_island_has_a_rim() -> void:
	assert_eq(TideBand.mangrove_rim(IslandLayout.build(SANDBAR), 1).size(), 0)


func test_solo_the_high_tide_floods_the_rim_and_the_low_tide_gives_it_back() -> void:
	var built := _mangrove(1)
	var keeper := _keeper(built)
	var nav := CreatureNav.build(built.terrain, built.size)
	keeper.bind(nav)
	var cell: Vector2i = keeper.rim[0]
	assert_false(keeper.low, "high at the start")
	assert_eq(keeper.live.terrain_at(cell), DataEnums.Terrain.SHALLOWS, "flooded")
	assert_eq(nav.kind_at(cell), DataEnums.Terrain.SHALLOWS, "the creatures' grid too")
	_at(keeper, 100.0)
	assert_true(keeper.low)
	assert_eq(keeper.live.terrain_at(cell), DataEnums.Terrain.MANGROVE, "the roots are back")
	assert_eq(nav.kind_at(cell), DataEnums.Terrain.MANGROVE)
	assert_true(keeper.live.tidal.has(cell), "nothing is built on the rim")
	_at(keeper, 280.0)
	assert_eq(keeper.live.terrain_at(cell), DataEnums.Terrain.SHALLOWS, "flooded again")
