extends Node
## Manual capture of every island of one run's journey, whole, in journey order. Run windowed or
## under xvfb (it needs a real renderer, so never headless and never in CI):
##   godot --path game res://tests/manual/capture_journey.tscn -- --out=<dir> [--seed=<n>]
## Builds the real SandbarIsland scene for each Journey island (handmade layouts as they are, the
## reef chain generated from the seed and the island index, as IslandTravel does), without a
## session, so no players, creatures or pick-ups. Writes <dir>/island_<index>_<id>.png.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SETTLE_FRAMES: int = 30

var _out_dir: String = ""
var _seed: int = 1


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--seed="):
			_seed = int(arg.trim_prefix("--seed="))
	if _out_dir.is_empty():
		push_error("capture_journey: pass --out=<dir>")
		get_tree().quit(1)
		return
	WeatherManager.stop()
	for index: int in range(1, Journey.island_count() + 1):
		var id: StringName = Journey.island_id(index)
		var resolved: Dictionary = IslandSource.resolve(id, index, _seed)
		var layout := resolved.get("layout") as IslandLayoutData
		var island := ISLAND_SCENE.instantiate() as SandbarIsland
		island.layout = layout
		island.with_creatures = false
		island.journey_index = index
		var view := SubViewport.new()
		view.size = island.built.size * IslandLayout.TILE
		view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(view)
		view.add_child(island)
		await _frames(SETTLE_FRAMES)
		var path := _out_dir.path_join("island_%d_%s.png" % [index, id])
		var image := view.get_texture().get_image()
		print("capture_journey: %d %s cells=%s mile=%d stage=%d hash=%s -> %s (%s)" % [index, id, island.built.size, Journey.mile_at(index), Journey.stage(index), String(resolved.get("island_hash", "")).left(12), path, error_string(image.save_png(path))])
		view.queue_free()
		await _frames(2)
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame
