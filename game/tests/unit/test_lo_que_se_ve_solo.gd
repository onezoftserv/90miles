extends GutTest
## lo-que-se-ve with exactly 1 player, offline, on the sandbar and on its twin bars: the ground the
## hut's roof hides is shade (the sun does not heat a player there, a siesta is allowed, and nothing
## of it counts as the hut), and the raft's site answers from either end of the raft being built, for
## the prompt, the host's hold and the work.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const LAYOUTS: Array[String] = ["res://resources/islands/sandbar.tres", "res://resources/islands/variants/sandbar_gemelos.tres", "res://resources/islands/cayo_sin_norte.tres"]
const TILE: float = 16.0
const STEP_S: float = 0.1

var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _run() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)


func _picked() -> Interactable:
	var nearby: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		nearby.append(node as Interactable)
	return InteractionPicker.pick(body.global_position, nearby, body)


# bajo-techo: it was one row and the rain got in; the picture grew, so it is every row it hides and dry
# (test_bajo_techo.gd holds them to the drawing).
func test_solo_the_ground_the_huts_roof_hides_is_shade() -> void:
	for path: String in LAYOUTS:
		var built := IslandLayout.build(load(path) as IslandLayoutData)
		var top: int = built.shelter_cells[0].y
		for cell: Vector2i in built.shelter_cells:
			top = mini(top, cell.y)
		var behind: int = 0
		for cell: Vector2i in built.shelter_cells:
			if cell.y != top:
				continue
			for up: int in range(1, IslandLayout.HOUSE_ROWS + 1):
				var back := Vector2i(cell.x, top - up)
				if TerrainQuery.is_water(built.terrain.terrain_at(back)):
					continue
				behind += 1
				assert_true(built.terrain.is_shaded(back), "%s: %s is under the roof's back" % [path, back])
				assert_true(built.terrain.is_indoors(back), "and dry")
				assert_false(built.terrain.is_roofed(back), "but no cell of the roof")
				assert_false(built.hut_cells.has(back), "nor of the hut")
		assert_gt(behind, 1, path)


func test_solo_the_midday_sun_does_not_heat_who_stands_there() -> void:
	_run()
	var sky: ClimateState = body.climate
	sky.phase = DataEnums.DayPhase.DAY
	sky.midday = true
	sky.heat_factor = 1.0
	var grid := session.terrain as GridTerrain
	var back: Vector2i = grid.indoors.keys()[0]
	body.global_position = IslandLayout.cell_center(back)
	body.meters.heat = 40.0
	for _step: int in 50:
		body._tick_meters(STEP_S)
	assert_lt(body.meters.heat, 40.0, "it falls in the shade")


func test_solo_the_rafts_site_answers_from_either_end() -> void:
	_run()
	var site := session.get_node(Objective.RAFT_SITE_NAME) as BuildSite
	var far: Vector2 = Raft.length_from(session.terrain, Vector2i((site.position / TILE).floor()))
	assert_almost_eq(absf(far.x), Raft.FAR_END_PX, 0.001, "the sandbar's raft leans on its land side")
	body.global_position = site.global_position + far + Vector2(0.0, TILE)
	assert_same(_picked(), site.interactable, "beside its far end")
	# Re-pinned 2026-12-23 (primero-el-remiendo): from the picture, six tiles along the row, not a line of three.
	var past: Vector2 = site.global_position + Vector2(signf(far.x) * (RaftBed.COLUMNS + 1) * TILE, 0.0)
	assert_almost_eq(site.interactable.distance_from(past), InteractionPicker.REACH_PX, 0.001, "a hand past its far end, and no more")
	assert_almost_eq(site.interactable.distance_from(site.global_position - far), Raft.FAR_END_PX - TILE / 2.0, 0.001, "on the water side its own cell is where it ends")
	body.global_position = site.global_position + far + Vector2(0.0, TILE)
	body.inventory.add(&"inner_tube", 2)
	body.inventory.add(&"rope", 1)
	for _step: int in 30:
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(STEP_S)
		body.crafter.advance(STEP_S)
	assert_eq(body.inventory.count_id(&"inner_tube"), 0, "laid down from there")
	assert_gt(site.progress(), 0.0, "and worked on")
