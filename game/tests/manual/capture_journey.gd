extends Node
## Manual capture of every island of one run's journey, whole, in journey order. Run windowed or
## under xvfb (it needs a real renderer, so never headless and never in CI):
##   godot --path game res://tests/manual/capture_journey.tscn -- --out=<dir> [--seed=<n>] [--islands=<n>] [--marks] [--undressed]
## Builds the real SandbarIsland scene for each Journey island (handmade layouts dressed from the
## seed, los-parajes, and as drawn for seed 0; the reef chain generated from the seed and the island
## index, as IslandTravel does), without a session, so no players, creatures or pick-ups. With
## --marks, each pick-up the layout lists is drawn as its item's icon and each creature it stands as
## a red ring. --islands=<n> stops after island n. --undressed (parajes-del-arrecife) draws every
## island with no parajes: handmade ones as drawn, reefs as the generator made them for the seed.
## --chain=<id> (el-casco-por-dentro) draws that generated chain at the one stop --at=<n> (5) instead of
## the journey's islands: how the shipwreck reef is looked at, which no main line lands on.
## Writes <dir>/island_<index>_<id>.png.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SETTLE_FRAMES: int = 30

var _out_dir: String = ""
var _seed: int = 1
var _islands: int = 0
var _marks: bool = false
var _undressed: bool = false
var _chain: StringName = &""
var _at: int = 5


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--seed="):
			_seed = int(arg.trim_prefix("--seed="))
		elif arg.begins_with("--islands="):
			_islands = int(arg.trim_prefix("--islands="))
		elif arg.begins_with("--chain="):
			_chain = StringName(arg.trim_prefix("--chain="))
		elif arg.begins_with("--at="):
			_at = int(arg.trim_prefix("--at="))
		elif arg == "--marks":
			_marks = true
		elif arg == "--undressed":
			_undressed = true
	if _out_dir.is_empty():
		push_error("capture_journey: pass --out=<dir>")
		get_tree().quit(1)
		return
	WeatherManager.stop()
	var last: int = Journey.island_count() if _islands <= 0 else mini(_islands, Journey.island_count())
	var stops: Array = range(1, last + 1) if _chain.is_empty() else [_at]
	for index: int in stops:
		var id: StringName = Journey.island_id(index) if _chain.is_empty() else _chain
		var resolved: Dictionary = IslandSource.resolve(id, index, _seed)
		if _undressed:
			var chain := GameState.content.get_entry(&"chains", id) as ChainData
			if chain != null:
				var plain: GeneratedIsland = IslandGenerator.generate(_seed, index, chain)
				resolved = {"layout": plain.layout, "island_hash": plain.island_hash}
			else:
				resolved = IslandSource.resolve(id, index, 0)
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
		if _marks:
			view.add_child(_Marks.new(island.built))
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


# los-parajes: what the layout holds, drawn over the island (pick-ups as their item's icon, creature
# posts as a red ring), since the capture has no session to place them.
class _Marks:
	extends Node2D

	var built: IslandLayout

	func _init(of: IslandLayout) -> void:
		built = of
		z_index = 50

	func _draw() -> void:
		for entry: Dictionary in built.pickups:
			var item := GameState.content.get_entry(&"items", entry["item_id"]) as ItemData
			var corner: Vector2 = Vector2(entry["cell"]) * float(IslandLayout.TILE)
			if item != null and item.sprite != null:
				draw_texture_rect(item.sprite, Rect2(corner, Vector2(IslandLayout.TILE, IslandLayout.TILE)), false)
			else:
				draw_rect(Rect2(corner + Vector2(4, 4), Vector2(8, 8)), Color(1.0, 0.9, 0.2))
		for post: Dictionary in built.creature_posts:
			draw_arc(IslandLayout.cell_center(post["cell"]), 7.0, 0.0, TAU, 16, Color(0.9, 0.1, 0.1), 2.0)
