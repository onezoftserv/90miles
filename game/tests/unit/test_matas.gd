extends GutTest
## fruta-roja (island-generation "Unknown plants on the islands"): the identify game's plants on an
## island: 3 or 4 of them on its dune and scrub, a walk from the landing and apart, never on a cell
## the layout lays a pick-up on; the manchineel on about half the islands; the same plan for the same
## island; none on the secret cay; and laying them moves nothing else (with exactly 1 player, offline,
## through a real session).

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SANDBAR: StringName = &"sandbar"
const COAST: StringName = &"coast_cay"
const CAY: StringName = &"cayo_sin_norte"

var tuning: IdentifyTuning = IdentifyTuning.standard()


func _layout(id: StringName) -> IslandLayoutData:
	return GameState.content.get_entry(&"islands", id) as IslandLayoutData


func test_the_numbers_are_data() -> void:
	assert_eq(tuning.per_island, Vector2i(3, 4))
	assert_eq(tuning.manzanillo_id, &"manzanillo")
	assert_almost_eq(tuning.manzanillo_chance, 0.5, 0.0001)
	assert_eq(tuning.terrains, [DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB] as Array[DataEnums.Terrain])
	assert_eq(tuning.fallback_terrains, [DataEnums.Terrain.BEACH] as Array[DataEnums.Terrain])
	assert_eq([tuning.min_walk_tiles, tuning.apart_tiles], [6, 3])


func test_the_plants_grow_where_a_player_walks_to_them() -> void:
	for id: StringName in [SANDBAR, COAST]:
		var layout := _layout(id)
		var built := IslandLayout.build(layout)
		var laid: Dictionary[Vector2i, bool] = {}
		for pickup: Dictionary in built.pickups:
			laid[pickup["cell"]] = true
		var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.landing_cells()[0])
		for index: int in range(1, 13):
			var plan: Array[Dictionary] = Matas.plan_for(built, layout, index, tuning)
			assert_between(plan.size(), 3, 4, "%s #%d: 3 or 4 plants" % [id, index])
			var cells: Array[Vector2i] = []
			for entry: Dictionary in plan:
				var cell: Vector2i = entry["cell"]
				var item := GameState.content.get_entry(&"items", entry["id"]) as ItemData
				assert_true(PlantLooks.is_plant(item), "%s is a plant of the game" % entry["id"])
				assert_true(walk.has(cell), "%s #%d: %s is reached on foot" % [id, index, cell])
				assert_gte(walk.get(cell, 0), tuning.min_walk_tiles, "a walk from the landing")
				assert_false(laid.has(cell), "never on a laid pick-up")
				var ground: DataEnums.Terrain = built.terrain.terrain_at(cell)
				assert_true(ground in [DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB, DataEnums.Terrain.BEACH], "on the dune or the scrub (%d)" % ground)
				for other: Vector2i in cells:
					assert_gte(maxi(absi(other.x - cell.x), absi(other.y - cell.y)), tuning.apart_tiles, "apart")
				cells.append(cell)


func test_the_same_island_grows_the_same_plants() -> void:
	var layout := _layout(SANDBAR)
	var built := IslandLayout.build(layout)
	assert_eq(Matas.plan_for(built, layout, 1, tuning), Matas.plan_for(built, layout, 1, tuning))
	var differs: bool = false
	for index: int in range(2, 8):
		differs = differs or Matas.plan_for(built, layout, index, tuning) != Matas.plan_for(built, layout, 1, tuning)
	assert_true(differs, "another island, other plants")


func test_the_manchineel_on_about_half_the_islands() -> void:
	var layout := _layout(COAST)
	var built := IslandLayout.build(layout)
	var with: int = 0
	var kinds: Dictionary[StringName, int] = {}
	for index: int in range(1, 201):
		var found: bool = false
		for entry: Dictionary in Matas.plan_for(built, layout, index, tuning):
			found = found or entry["id"] == &"manzanillo"
			kinds[entry["id"]] = kinds.get(entry["id"], 0) + 1
		with += 1 if found else 0
	gut.p("manchineel on %d of 200 islands; kinds %s" % [with, kinds])
	assert_between(with, 80, 120, "about half")
	for id: StringName in [&"noni", &"jaguey", &"hicaco", &"uva_caleta_unripe", &"guao", &"tabaco_silvestre", &"hongo_playa", &"guanabana"]:
		assert_gt(kinds.get(id, 0), 0, "%s grows somewhere" % id)
	assert_lt(kinds.get(&"guanabana", 0), kinds.get(&"noni", 0), "the guanábana is rare")


func test_none_on_the_secret_cay() -> void:
	var layout := _layout(CAY)
	assert_true(layout.off_graph)
	assert_true(Matas.plan_for(IslandLayout.build(layout), layout, 3, tuning).is_empty())


func test_solo_laying_them_moves_nothing_else() -> void:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var layout := _layout(SANDBAR)
	var built := IslandLayout.build(layout)
	var before: Array[String] = []
	var marker := session.spawn_pickup(&"salt", 1, IslandLayout.cell_center(Vector2i(1, 1)))
	for node: Node in session.pickups.get_children():
		before.append("%s@%s" % [node.get(&"item_id"), (node as Node2D).position])
	var plan: Array[Dictionary] = Matas.plan_for(built, layout, 1, tuning)
	var laid: Array[WorldItem] = Matas.furnish(session, built, layout, 1)
	assert_eq(laid.size(), plan.size(), "the plan, laid")
	var after: Array[String] = []
	for node: Node in session.pickups.get_children():
		if not laid.has(node):
			after.append("%s@%s" % [node.get(&"item_id"), (node as Node2D).position])
	assert_eq(after, before, "every other pick-up lies where it lay")
	assert_true(is_instance_valid(marker))
	for item: WorldItem in laid:
		assert_eq(item.count, 1, "one plant a cell, whatever the party")
	NetManager.leave()


## The island before is cleared in the same frame the next one is laid: its pick-ups are still in the
## tree, on their way out, and must not push this island's plants off their cells.
func test_solo_what_lay_on_the_island_before_moves_no_plant() -> void:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var layout := _layout(SANDBAR)
	var built := IslandLayout.build(layout)
	var plan: Array[Dictionary] = Matas.plan_for(built, layout, 1, tuning)
	assert_false(plan.is_empty())
	for entry: Dictionary in plan:
		session.spawn_pickup(&"salt", 1, IslandLayout.cell_center(entry["cell"]))
	for node: Node in session.pickups.get_children():
		node.queue_free()
	var laid: Array[WorldItem] = Matas.furnish(session, built, layout, 1)
	var cells: Array[Vector2i] = []
	for item: WorldItem in laid:
		cells.append(Vector2i((item.position / float(IslandLayout.TILE)).floor()))
	var planned: Array[Vector2i] = []
	for entry: Dictionary in plan:
		planned.append(entry["cell"])
	assert_eq(cells, planned, "the plants of this island's own seed")
	NetManager.leave()
