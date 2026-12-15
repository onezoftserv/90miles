extends GutTest
## la-marea-baja with exactly 1 player, offline: the sand the tide uncovers is the sea's at high
## tide, and so is a king tide's ground on a run that has one, so nothing is built on either (a fire
## laid on the band at low tide no longer ends up in the shallows); and the creatures' grids follow
## the king tide in and out, as they follow the day's tide.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")

var session: CoopSession
var me: PlayerBody
var fire: RecipeData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	fire = GameState.content.get_entry(&"recipes", &"fire") as RecipeData


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _keeper(built: IslandLayout) -> TideKeeper:
	session.terrain = built.terrain
	me.terrain = built.terrain
	var keeper := TideKeeper.new()
	keeper.name = TideKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, built, 7)
	return keeper


func _at(keeper: TideKeeper, seconds: float) -> void:
	session.climate.time_of_day_s = seconds
	keeper.step()


# A dry beach cell that neither tide ever takes.
func _dry_beach(keeper: TideKeeper, built: IslandLayout) -> Vector2i:
	for cell: Vector2i in built.terrain.cells:
		if built.terrain.cells[cell] == DataEnums.Terrain.BEACH and not keeper.live.tidal.has(cell) and not keeper.flood.has(cell):
			return cell
	return TideBand.NO_CELL


func test_solo_nothing_is_built_on_the_band_even_at_low_tide() -> void:
	var built := IslandLayout.build(SANDBAR)
	var keeper := _keeper(built)
	_at(keeper, 260.0)
	assert_true(keeper.low)
	var shore: Vector2i = keeper.band[0]
	assert_eq(keeper.live.terrain_at(shore), DataEnums.Terrain.BEACH, "uncovered sand")
	for cell: Vector2i in keeper.band:
		assert_true(keeper.live.tidal.has(cell))
	assert_false(SitePlacer.ground_fits(shore, fire, keeper.live, []), "not on the band")
	var dry: Vector2i = _dry_beach(keeper, built)
	assert_ne(dry, TideBand.NO_CELL)
	assert_true(SitePlacer.ground_fits(dry, fire, keeper.live, []), "dry beach still takes a fire")
	var found: Array[Vector2i] = SitePlacer.free_cell(IslandLayout.cell_center(shore), Vector2i(-99, -99), fire, keeper.live, [])
	for cell: Vector2i in found:
		assert_false(keeper.live.tidal.has(cell), "a site goes on dry ground beside the band")
	assert_false(SitePlacer.ground_fits(shore, fire, built.terrain, []), "the drawn grid has no tide: the shore cell is water there")


func test_solo_a_king_tide_run_keeps_its_ground_clear_of_building() -> void:
	session.run_record.set_flag(MareaViva.FLAG)
	var built := IslandLayout.build(SANDBAR)
	var keeper := _keeper(built)
	_at(keeper, 100.0)
	assert_false(keeper.king, "hours before it comes")
	var cell: Vector2i = keeper.flood[0]
	assert_true(keeper.live.tidal.has(cell))
	assert_false(SitePlacer.ground_fits(cell, fire, keeper.live, []), "its ground is the sea's later today")


func test_solo_another_run_builds_on_that_ground() -> void:
	var built := IslandLayout.build(SANDBAR)
	var keeper := _keeper(built)
	_at(keeper, 100.0)
	var cell: Vector2i = keeper.flood[0]
	assert_false(keeper.live.tidal.has(cell), "no king tide on this run")


func test_solo_the_creatures_grids_follow_the_king_tide() -> void:
	session.run_record.set_flag(MareaViva.FLAG)
	var built := IslandLayout.build(SANDBAR)
	var keeper := _keeper(built)
	var nav := CreatureNav.build(built.terrain, built.size)
	keeper.bind(nav)
	var cell: Vector2i = keeper.flood[0]
	_at(keeper, 260.0)
	assert_eq(nav.kind_at(cell), built.terrain.cells[cell], "dry before it comes")
	_at(keeper, 280.0)
	assert_true(keeper.king)
	assert_eq(nav.kind_at(cell), DataEnums.Terrain.SHALLOWS, "the crabs' grid has it as water")
	_at(keeper, 640.0)
	assert_false(keeper.king)
	assert_eq(nav.kind_at(cell), built.terrain.cells[cell], "and dry again at dusk")


func test_solo_a_flag_left_from_the_sandbar_never_floods_the_next_island() -> void:
	session.run_record.set_flag(MareaViva.FLAG)
	var coast: IslandLayoutData = load("res://resources/islands/coast_cay.tres") as IslandLayoutData
	var built := IslandLayout.build(coast)
	session.terrain = built.terrain
	me.terrain = built.terrain
	session.climate.time_of_day_s = 300.0
	var keeper := TideKeeper.furnish(session, built, coast, 1)
	assert_false(keeper.king_ground, "the coast cay is not king-tide ground")
	assert_true(keeper.flood.is_empty())
	assert_false(keeper.king, "no flood in the frame before the host clears the flag")
	var sandbar := TideKeeper.furnish(session, IslandLayout.build(SANDBAR), SANDBAR, 0)
	assert_true(sandbar.king_ground)
