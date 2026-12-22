extends GutTest
## gut_run: alone
## art-pass "Terrain tile layers" (design.md T12): the build of both drawn islands' tile layers is
## timed and bounded. The bound is real time, so CI runs this script by itself, before the scripts
## it runs side by side (the line above; tools/ci/gut_run.py): with every core taken the same build
## takes up to three times as long.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const VIEW_NAME: NodePath = ^"Terrain"
const TILE_LAYERS: Array[StringName] = [&"Sand", &"Dune", &"Plain", &"Shore", &"Brush", &"Decals"]
## The bound on one island's layer build; about 300 ms on the dev laptop.
const BUILD_BOUND_MS: float = 1500.0


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


func _view(layout: IslandLayoutData) -> TerrainView:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = layout
	island.with_creatures = false
	add_child_autofree(island)
	return island.get_node_or_null(VIEW_NAME) as TerrainView


func test_the_layer_build_of_both_islands_is_timed_and_bounded() -> void:
	for layout: IslandLayoutData in [SANDBAR, COAST_CAY]:
		var view := _view(layout)
		assert_not_null(view)
		if view == null:
			continue
		var ms: float = view.build_usec / 1000.0
		var counts: PackedStringArray = []
		for layer: StringName in TILE_LAYERS:
			counts.append("%s %d" % [layer, (view.get_node(NodePath(layer)) as TileMapLayer).get_used_cells().size()])
		gut.p("%s: layers built in %.1f ms (%s)" % [layout.id, ms, ", ".join(counts)])
		assert_gt(view.build_usec, 0, "%s: the build was timed" % layout.id)
		assert_lt(ms, BUILD_BOUND_MS, "%s: built within %d ms" % [layout.id, BUILD_BOUND_MS])
