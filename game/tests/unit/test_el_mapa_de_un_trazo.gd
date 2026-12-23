extends GutTest
## el-mapa-de-un-trazo with exactly 1 player, offline: the map page works out the island's drawing only when the
## map knows more, and what it draws is what it drew.

const MAP: PackedScene = preload("res://scenes/shell/map_page.tscn")

var page: MapPage = null
var keeper: MapKeeper = null


func before_each() -> void:
	keeper = MapKeeper.new()
	add_child_autofree(keeper)
	page = MAP.instantiate() as MapPage
	page.keeper = keeper
	_use(1)
	add_child_autofree(page)
	await _frames()


func _use(island: int) -> void:
	var made: Dictionary = IslandSource.resolve(Journey.offers(island, 5)[0], island, 5)
	var data := made["layout"] as IslandLayoutData
	keeper.use(IslandLayout.build(data), data)


func _frames() -> void:
	for index: int in 3:
		await get_tree().process_frame


func _middle() -> Vector2i:
	return keeper.layout.raft_site


func test_it_is_made_again_only_when_the_map_knows_more() -> void:
	keeper.see(_middle(), 5.0)
	await _frames()
	var made: ImageTexture = page._land
	assert_not_null(made)
	page._chart.queue_redraw()
	page.locale = "en"
	page.follow()
	page.size += Vector2(20.0, 0.0)
	await _frames()
	assert_same(page._land, made, "another language, another size, another drawing: the same island")
	keeper.see(_middle(), 9.0)
	await _frames()
	assert_not_same(page._land, made, "more of it is known")
	made = page._land
	keeper.chart()
	await _frames()
	assert_not_same(page._land, made, "the charts drew the rest")
	made = page._land
	_use(3)
	keeper.chart()
	await _frames()
	assert_not_same(page._land, made, "another island")
	assert_eq(page._land.get_size(), Vector2(keeper.layout.size))


func test_each_cell_has_its_ink_on_paper_or_nothing() -> void:
	keeper.see(_middle(), 8.0)
	await _frames()
	_check_inks()
	keeper.chart()
	await _frames()
	_check_inks()


func _check_inks() -> void:
	var picture: Image = page._land.get_image()
	var wrong: int = 0
	var inked: int = 0
	for y: int in keeper.layout.size.y:
		for x: int in keeper.layout.size.x:
			var cell := Vector2i(x, y)
			var known: MapKeeper.Known = keeper.known_at(cell)
			var terrain: int = keeper.layout.terrain.terrain_at(cell)
			var wanted := Color(0.0, 0.0, 0.0, 0.0)
			var under_all: bool = known == MapKeeper.Known.CHARTED and terrain == DataEnums.Terrain.DEEP
			if known != MapKeeper.Known.UNSEEN and page.tuning.terrain_inks.has(terrain) and not under_all:
				var ink: Color = page.tuning.terrain_inks[terrain]
				ink.a *= page.tuning.charted_alpha if known == MapKeeper.Known.CHARTED else 1.0
				wanted = HudStyle.CREAM.blend(ink)
				inked += 1
			var got: Color = picture.get_pixelv(cell)
			if absf(got.a - wanted.a) > 0.01 or (wanted.a > 0.0 and maxf(maxf(absf(got.r - wanted.r), absf(got.g - wanted.g)), absf(got.b - wanted.b)) > 0.01):
				wrong += 1
	assert_eq(wrong, 0)
	assert_gt(inked, 50)


func test_the_coast_runs_where_land_known_meets_water_known() -> void:
	keeper.chart()
	await _frames()
	assert_gt(page._coast.size(), 100)
	for piece: Dictionary in page._coast:
		assert_false(MapPage.WATERS.has(keeper.layout.terrain.terrain_at(piece["cell"])), "land at one side")
		assert_true(MapPage.WATERS.has(keeper.layout.terrain.terrain_at(piece["cell"] + piece["side"])), "and water at the other")


func test_the_map_counts_what_it_knows() -> void:
	assert_eq(keeper.count_known(), 0)
	keeper.see(_middle(), 1.0)
	assert_eq(keeper.count_known(), 5)
	assert_eq(keeper.count_known(MapKeeper.Known.CHARTED), 5, "what was seen counts as known too")
	keeper.chart()
	assert_eq(keeper.count_known(), 5)
	assert_eq(keeper.count_known(MapKeeper.Known.CHARTED), keeper.layout.size.x * keeper.layout.size.y)


func test_no_island_is_paper() -> void:
	keeper.use(null, null)
	await _frames()
	assert_eq(page.where_label.text, page.tuning.word(&"no_island", page.locale))
