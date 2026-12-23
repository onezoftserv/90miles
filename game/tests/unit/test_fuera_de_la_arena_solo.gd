extends GutTest
## fuera-de-la-arena (art-pass "A carrier keeps off the beach"), with exactly 1 player, offline: a boat
## that comes in while the tide covers the beach stops where it floats when the tide is out too.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_fuera_de_la_arena"
const BOAT: StringName = &"fishing_boat"
## 12:10, in seconds since dawn.
const NOON_S: float = 185.0
const T := DataEnums.Terrain


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(NOON_S)


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)


# `built` with every cell of sand within `tiles` of water under the sea, as a king tide leaves it, and
# `tidal` the shallows that dry when the tide is out.
static func _flooded(built: GridTerrain, tiles: int, tidal: Dictionary[Vector2i, bool]) -> GridTerrain:
	var live := GridTerrain.new()
	live.cells = built.cells.duplicate()
	live.default_terrain = built.default_terrain
	live.built = built
	live.tidal = tidal
	for cell: Vector2i in built.cells:
		if built.terrain_at(cell) != T.BEACH:
			continue
		for dy: int in range(-tiles, tiles + 1):
			for dx: int in range(-tiles, tiles + 1):
				if TerrainQuery.is_water(built.terrain_at(cell + Vector2i(dx, dy))):
					live.set_cell(cell, T.SHALLOWS)
	return live


func test_the_boat_that_comes_in_with_the_tide_is_not_left_on_the_sand() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", BOAT] as Array[StringName]
	island.layout = copy
	add_child_autofree(island)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	session.body(1).player_input.enabled = false
	var boat := (session.get_node("Routes") as IslandRoutes).sightings.get(BOAT) as RouteSighting
	assert_not_null(boat, "the island offers the boat")
	var ground: GridTerrain = island.built.terrain
	var tidal: Dictionary[Vector2i, bool] = (session.terrain as GridTerrain).tidal
	assert_false(tidal.is_empty(), "the island has a tide")
	session.terrain = _flooded(ground, 4, tidal)
	var look := boat.get_node(NodePath(RouteSightingLook.NODE_NAME)) as RouteSightingLook
	look.visible = false
	look.step()
	assert_true(look.visible, "it is noon")
	var hull: Rect2 = SightingArt.standard().afloat_rect(boat.route)
	hull.position += boat.position + look.shift
	var dry: Array[Vector2i] = []
	var from: Vector2i = CreatureNav.cell_of(hull.position)
	var to: Vector2i = CreatureNav.cell_of(hull.end - Vector2.ONE)
	for y: int in range(from.y, to.y + 1):
		for x: int in range(from.x, to.x + 1):
			var cell := Vector2i(x, y)
			if not TerrainQuery.is_water(ground.terrain_at(cell)) or tidal.has(cell):
				dry.append(cell)
	assert_eq(dry, [] as Array[Vector2i], "all of its hull is afloat once the sea goes down")


func test_the_tide_never_changes_where_a_boat_stops() -> void:
	# Sand from x 5 on, the sea west of it; the boat's cell is the last of the water.
	var ground := GridTerrain.new()
	for y: int in 12:
		for x: int in range(-8, 14):
			ground.set_cell(Vector2i(x, y), T.SHALLOWS if x < 5 else T.BEACH)
	var art := SightingArt.standard()
	var at: Vector2 = IslandLayout.cell_center(Vector2i(4, 6))
	for id: StringName in art.keeps_off:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		var tidal: Dictionary[Vector2i, bool] = {Vector2i(4, 5): true, Vector2i(4, 6): true, Vector2i(4, 7): true}
		var flooded: GridTerrain = _flooded(ground, 4, tidal)
		var out: GridTerrain = _flooded(ground, 0, tidal)
		for cell: Vector2i in tidal:
			out.set_cell(cell, T.BEACH)
		var stops: Vector2 = art.shift_for(route, at, out)
		assert_lt(stops.x, 0.0, "%s keeps off the sand" % id)
		assert_eq(art.shift_for(route, at, flooded), stops, "%s, high tide and low" % id)
