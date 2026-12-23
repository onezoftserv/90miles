extends GutTest
## la-balsa-de-verdad (art-pass "Raft site and raft", "The broken raft ashore"): where a raft drawn ashore lies.
## It keeps its place whatever the tide does, nothing that stands for good is under it while there is room beside
## it, no bush comes up through its deck, and the other balseros' raft lies on free ground under no palm. Pure
## rules, and one landing with exactly 1 player, offline (no hosting, no port, no second peer).

const T := DataEnums.Terrain
const GROUP: StringName = &"los_del_motor"
const PIECE: StringName = &"other_raft"
const PLACES: Array[Array] = [
	[&"mangrove_maze", 3], [&"rock_colony", 4], [&"lighthouse_caridad", 4], [&"storm_family", 5], [&"final_sandbar", 6],
]
const SITE := Vector2i(20, 20)


func after_each() -> void:
	SetPieceSites.hold_off()


# The ground of `built` with the low tide on it, as the tide keeper makes it.
func _low(built: IslandLayout) -> GridTerrain:
	var live := GridTerrain.new()
	live.cells = built.terrain.cells.duplicate()
	live.default_terrain = built.terrain.default_terrain
	for cell: Vector2i in TideBand.cells(built, TideTuning.standard().band_tiles):
		live.cells[cell] = T.BEACH
	live.built = built.terrain
	return live


func test_solo_the_tide_never_moves_a_beached_raft_and_no_bush_grows_through_it() -> void:
	for place: Array in PLACES:
		var chain := GameState.content.get_entry(&"chains", place[0]) as ChainData
		for seed_value: int in [1, 2, 3, 6]:
			var built: IslandLayout = IslandSource.reef_island(chain, place[1], seed_value, GameState.content).built
			if built.raft_site.x < 0:
				continue
			var said: String = "%s, seed %d" % [place[0], seed_value]
			var under: Array[Vector2i] = RaftBed.under(built.terrain, built.raft_site)
			assert_eq(under.size(), RaftBed.COLUMNS * RaftBed.ROWS, said)
			assert_eq(RaftBed.under(_low(built), built.raft_site), under, "%s: the same bed at low tide" % said)
			var clear: Dictionary = GrowthRule.clearings(built)[0]
			assert_true(under.all(func(cell: Vector2i) -> bool: return clear.has(cell)), "%s: nothing grows under it" % said)
			if built.poi_cells.has(&"mastil_de_la_boya"):
				assert_does_not_have(under, built.poi_cells[&"mastil_de_la_boya"], "%s: the buoy's mast is not on its deck" % said)


func test_solo_a_palm_where_it_would_lie_sends_it_to_the_other_side() -> void:
	var ground := GridTerrain.new()
	assert_eq(RaftBed.side(ground, SITE), -1, "sand all round: west")
	ground.standing[SITE + Vector2i(-2, 0)] = true
	assert_eq([RaftBed.side(ground, SITE), RaftBed.drop(ground, SITE, 1)], [1, 0], "a palm to the west: east")
	ground.standing[SITE + Vector2i(2, -2)] = true
	assert_eq([RaftBed.side(ground, SITE), RaftBed.drop(ground, SITE, 1)], [1, 1], "and one behind it there: a row south of it")
	var clear := GridTerrain.new()
	clear.standing[SITE + Vector2i(-5, 0)] = true
	assert_eq([RaftBed.side(clear, SITE), RaftBed.drop(clear, SITE, -1)], [-1, 0], "a palm at the end of its tube is beside it")


func test_solo_the_tides_ground_is_never_read() -> void:
	var built := GridTerrain.new()
	built.set_cell(SITE + Vector2i.LEFT, T.SHALLOWS)
	assert_eq(RaftBed.side(built, SITE), 1)
	var live := GridTerrain.new()
	live.built = built
	assert_eq(RaftBed.side(live, SITE), 1, "dry for a while is not land")


# A block of free places `size` cells big from `from`, in reading order.
func _block(from: Vector2i, size: Vector2i) -> Array[Vector2]:
	var free: Array[Vector2] = []
	for y: int in size.y:
		for x: int in size.x:
			free.append(IslandLayout.cell_center(from + Vector2i(x, y)))
	return free


func test_solo_the_other_balseros_raft_looks_for_open_ground() -> void:
	var nobody: Array[Vector2] = []
	var no_palms: Array[Vector2i] = []
	var free: Array[Vector2] = _block(Vector2i.ZERO, Vector2i(5, 3))
	assert_eq(BalserosKeeper._raft_place(free, nobody, no_palms), IslandLayout.cell_center(Vector2i(2, 1)), "whole on five by three")
	var palms: Array[Vector2i] = [Vector2i(2, 4)]
	assert_eq(BalserosKeeper._raft_place(free, nobody, palms), IslandLayout.cell_center(Vector2i(2, 1)), "under a palm when there is nowhere else")
	free.append_array(_block(Vector2i(20, 0), Vector2i(5, 3)))
	assert_eq(BalserosKeeper._raft_place(free, nobody, palms), IslandLayout.cell_center(Vector2i(22, 1)), "and out from under it when there is")
	# Two rows only: the raft goes up a row, so what hangs off its bed is its back and not its foot in the water.
	assert_eq(BalserosKeeper._raft_place(_block(Vector2i.ZERO, Vector2i(5, 2)), nobody, no_palms), IslandLayout.cell_center(Vector2i(2, 0)))
	assert_null(BalserosKeeper._raft_place(_block(Vector2i.ZERO, Vector2i(4, 2)), nobody, no_palms), "no room, no raft")


func test_solo_their_camp_keeps_off_the_raft_and_the_bushes_under_it_go() -> void:
	var rig := PeopleRig.new(self, "test_la_cama_de_la_balsa_solo")
	rig.before()
	SetPieceSites.pin(PIECE, true)
	var shell := rig.shell()
	await rig.go_to(shell, 2)
	WeatherManager.stop()
	assert_eq(shell.session.peer_ids().size(), 1, "one player, offline")
	var group: BalserosKeeper = NpcKeeper.of(shell.session).balseros
	var raft := group.raft_of(GROUP)
	assert_not_null(raft, "they have their raft")
	if raft != null:
		var picture: Rect2 = raft.global_transform * raft.get_rect()
		var people: Array[Node2D] = [NpcKeeper.of(shell.session).body_of(GROUP), group.pile_of(GROUP), group.mate_of(GROUP, 0), group.mate_of(GROUP, 1)]
		for one: Node2D in people:
			assert_false(picture.grow_individual(-16.0, -8.0, -16.0, -8.0).has_point(one.global_position), "%s is beside it" % one.name)
		assert_true(raft.is_in_group(GrowthView.LAID_GROUP))
		var growth := shell.find_children("*", "GrowthView", true, false)[0] as GrowthView
		growth._process(GrowthView.LOOK_EVERY_S)
		for cell: Vector2i in growth.get_used_cells():
			assert_false(picture.has_point(growth.to_global(growth.map_to_local(cell))), "nothing grows through it at %s" % cell)
	rig.after()


func test_solo_what_grows_under_a_laid_raft_goes_and_the_rest_stays() -> void:
	NetManager.start_solo()
	var view := GrowthView.new()
	view.tile_set = TileSet.new()
	view.tile_set.tile_size = Vector2i(16, 16)
	var source := TileSetAtlasSource.new()
	source.texture = PlaceholderTexture2D.new()
	(source.texture as PlaceholderTexture2D).size = Vector2(16, 16)
	source.create_tile(Vector2i.ZERO)
	view.tile_set.add_source(source, 0)
	add_child_autofree(view)
	view._drawn = TerrainPaint.new()
	var raft := BalserosRaft.new()
	raft.position = Vector2(200, 200)
	add_child_autofree(raft)
	# Its picture is x 152..248, y 168..232.
	var low := Vector3i(0, 0, 0)
	var tall := Vector3i(0, 0, 1)
	var goes: Dictionary[Vector2i, Vector3i] = {Vector2i(12, 12): low, Vector2i(12, 13): tall, Vector2i(12, 16): tall}
	var stays: Dictionary[Vector2i, Vector3i] = {Vector2i(12, 16) + Vector2i.RIGHT * 6: tall, Vector2i(13, 15): low, Vector2i(12, 9): tall}
	for cell: Vector2i in goes:
		view._drawn.growth[cell] = goes[cell]
		view.set_cell(cell, 0, Vector2i.ZERO)
	for cell: Vector2i in stays:
		view._drawn.growth[cell] = stays[cell]
		view.set_cell(cell, 0, Vector2i.ZERO)
	view._clear_laid()
	for cell: Vector2i in goes:
		assert_eq(view.get_cell_source_id(cell), -1, "%s goes" % cell)
		assert_true(view.cut_cells.has(cell), "and covers nobody any more")
	for cell: Vector2i in stays:
		assert_eq(view.get_cell_source_id(cell), 0, "%s stays" % cell)
	NetManager.leave()
