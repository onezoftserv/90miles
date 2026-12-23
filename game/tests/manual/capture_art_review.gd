extends Node
## Manual gallery for the art review (art-review): every creature and every object that draws
## itself, staged on the real sandbar's beach and water, enlarged. Run windowed or under Xvfb (it
## needs a real renderer, so never headless and never in CI):
##   xvfb-run -a godot --path game --rendering-driver opengl3 res://tests/manual/capture_art_review.tscn -- --out=<dir> [--zoom=4] [--only=gallery_objects]
## Writes <dir>/gallery_land.png (land creatures, their states and sleep), gallery_sea.png (sea
## creatures and their states), gallery_objects.png (set pieces, finds and camp objects drawn by
## their own scripts) and, for each, a <name>.txt with one "column row label" line per cell, so the
## same script frames "before" and "after" alike. Nothing simulates: processing is off but for the
## looks; each body is posed by setting its synced fields.

## The floor under a gallery that finds no block of land big enough (the beach sand colour).
const SAND: Color = Color(0.91, 0.72, 0.51)
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const NASA_SCENE: PackedScene = preload("res://scenes/structures/nasa.tscn")
const RACK_SCENE: PackedScene = preload("res://scenes/structures/tendedero.tscn")
const JABA_SCENE: PackedScene = preload("res://scenes/structures/jaba_abierta.tscn")
const LAYOUT_PATH: String = "res://resources/islands/sandbar.tres"
const COMITE_PATH: String = "res://resources/npc_comite_fefa.tres"
## The fallback floor lies under everything, the objects that lie flat on the sand (z -1) too.
const FLOOR_Z: int = -50
const SETTLE_FRAMES: int = 45
## Cells of each gallery, and the pixels each cell is (a cell is three tiles wide so a rack or an eel
## has room).
const CELL_PX: Vector2i = Vector2i(48, 48)
const COLUMNS: int = 8

var _zoom: int = 4
var _out_dir: String = ""
## Only this gallery, when given (gallery_land, gallery_sea or gallery_objects).
var _only: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--zoom="):
			_zoom = maxi(1, int(arg.trim_prefix("--zoom=")))
		elif arg.begins_with("--only="):
			_only = arg.trim_prefix("--only=")
	if _out_dir.is_empty():
		push_error("capture_art_review: pass --out=<dir>")
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out_dir)
	WeatherManager.stop()
	if _only.is_empty() or _only == "gallery_land":
		await _gallery("gallery_land", false, _land_entries())
	if _only.is_empty() or _only == "gallery_sea":
		await _gallery("gallery_sea", true, _sea_entries())
	if _only.is_empty() or _only == "gallery_objects":
		await _gallery("gallery_objects", false, _object_entries())
	get_tree().quit()


# [label, callable(view, at) -> Node2D]
func _land_entries() -> Array[Array]:
	return [
		["player", _player],
		["land_crab", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"land_crab", at, 0)],
		["crab_nest", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"crab_nest", at, 0)],
		["seagull", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"seagull", at, 0)],
		["hutia idle", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"hutia", at, 0)],
		["hutia flee", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"hutia", at, 1, Vector2.LEFT)],
		["hutia asleep", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"hutia", at, 0, Vector2.RIGHT, true)],
		["dog wander", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"stray_dog", at, 0)],
		["dog hungry", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"stray_dog", at, 3, Vector2.LEFT)],
		["dog asleep", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"stray_dog", at, 0, Vector2.RIGHT, true)],
		["tied dog", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"fisherman_dog", at, 0)],
		["tied dog stir 2", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"fisherman_dog", at, 0, Vector2.LEFT, false, 2)],
		["tied dog asleep", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"fisherman_dog", at, 0, Vector2.RIGHT, true)],
		["gull colony", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"gull_colony", at, 0)],
		["colony stir 2", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"gull_colony", at, 0, Vector2.RIGHT, false, 2)],
		["colony stir 3", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"gull_colony", at, 0, Vector2.RIGHT, false, 3)],
	]


func _sea_entries() -> Array[Array]:
	return [
		["reef_shark", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"reef_shark", at, 0, Vector2.RIGHT)],
		["morena hidden", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"morena", at, 0)],
		["morena rise", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"morena", at, 1, Vector2.RIGHT, false, 0, 1.0)],
		["morena sink", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"morena", at, 2, Vector2.LEFT)],
		["aguaviva drift", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"aguaviva", at, 0)],
		["aguaviva rest", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"aguaviva", at, 1)],
		["picua mill", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"picua", at, 0, Vector2.RIGHT)],
		["picua dart", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"picua", at, 1, Vector2.LEFT)],
		["swimmer", _swimmer],
		["", _nothing],
		["", _nothing],
		["el_tigre", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"el_tigre", at, 0, Vector2.RIGHT)],
		["", _nothing],
		["el_tigre up", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"el_tigre", at, 0, Vector2.UP)],
		["", _nothing],
		["el_tigre left", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"el_tigre", at, 0, Vector2.LEFT)],
		["", _nothing],
		["el_tigre down", func(v: SubViewport, at: Vector2) -> Node2D: return _creature(v, &"el_tigre", at, 0, Vector2.DOWN)],
	]


func _object_entries() -> Array[Array]:
	return [
		["shrine", func(v: SubViewport, at: Vector2) -> Node2D: return _place(v, at, &"virgen_del_cayo", false)],
		["shrine tended", func(v: SubViewport, at: Vector2) -> Node2D: return _place(v, at, &"virgen_del_cayo", true)],
		["raft wreck", func(v: SubViewport, at: Vector2) -> Node2D: return _place(v, at, &"balsa_rota", false)],
		["stones", func(v: SubViewport, at: Vector2) -> Node2D: return _place(v, at, &"piedras", false)],
		["cache", func(v: SubViewport, at: Vector2) -> Node2D: return _cache(v, at, false)],
		["cache dug", func(v: SubViewport, at: Vector2) -> Node2D: return _cache(v, at, true)],
		["nasa empty", func(v: SubViewport, at: Vector2) -> Node2D: return _nasa(v, at, Nasa.State.EMPTY)],
		["nasa baited", func(v: SubViewport, at: Vector2) -> Node2D: return _nasa(v, at, Nasa.State.BAITED)],
		["nasa caught", func(v: SubViewport, at: Vector2) -> Node2D: return _nasa(v, at, Nasa.State.FULL)],
		["nasa caught 3", func(v: SubViewport, at: Vector2) -> Node2D: return _nasa(v, at, Nasa.State.FULL, 3)],
		["nasa robbed", func(v: SubViewport, at: Vector2) -> Node2D: return _nasa(v, at, Nasa.State.ROBBED)],
		["rack empty", func(v: SubViewport, at: Vector2) -> Node2D: return _rack(v, at, &"", 0, false)],
		["rack fish", func(v: SubViewport, at: Vector2) -> Node2D: return _rack(v, at, &"fish_raw", 2, false)],
		["rack dried", func(v: SubViewport, at: Vector2) -> Node2D: return _rack(v, at, &"fish_raw", 3, true)],
		["jaba empty", func(v: SubViewport, at: Vector2) -> Node2D: return _jaba(v, at, 0)],
		["jaba 2", func(v: SubViewport, at: Vector2) -> Node2D: return _jaba(v, at, 2)],
		["chest", func(v: SubViewport, at: Vector2) -> Node2D: return _chest(v, at, false)],
		["chest open", func(v: SubViewport, at: Vector2) -> Node2D: return _chest(v, at, true)],
		["domino box", func(v: SubViewport, at: Vector2) -> Node2D: return _domino(v, at, false)],
		["domino open", func(v: SubViewport, at: Vector2) -> Node2D: return _domino(v, at, true)],
		["bottle wreck", func(v: SubViewport, at: Vector2) -> Node2D: return _plain(v, at, BottleWreckLook.new())],
		["manual stand", func(v: SubViewport, at: Vector2) -> Node2D: return _stand(v, at, 1, false)],
		["manual done", func(v: SubViewport, at: Vector2) -> Node2D: return _stand(v, at, 3, true)],
		["manual page", func(v: SubViewport, at: Vector2) -> Node2D: return _plain(v, at, ManualPage.new())],
		["cave cache", func(v: SubViewport, at: Vector2) -> Node2D: return _cave(v, at, false)],
		["cave searched", func(v: SubViewport, at: Vector2) -> Node2D: return _cave(v, at, true)],
		["rite flowers", func(v: SubViewport, at: Vector2) -> Node2D: return _rite(v, at, 0)],
		["rite laid", func(v: SubViewport, at: Vector2) -> Node2D: return _rite(v, at, 1)],
		["promise", func(v: SubViewport, at: Vector2) -> Node2D: return _promise(v, at, false)],
		["promise lit", func(v: SubViewport, at: Vector2) -> Node2D: return _promise(v, at, true)],
		["fire+pot", _fire_pot],
		["comite post", _comite],
	]


func _gallery(capture: String, water: bool, entries: Array[Array]) -> void:
	var layout := load(LAYOUT_PATH) as IslandLayoutData
	var built: IslandLayout = IslandLayout.build(layout)
	var rows: int = ceili(float(entries.size()) / COLUMNS)
	var size := Vector2i(COLUMNS * CELL_PX.x, rows * CELL_PX.y)
	var span := Vector2i(ceili(float(size.x) / IslandLayout.TILE), ceili(float(size.y) / IslandLayout.TILE))
	var origin: Vector2i = _block(built, span, water)
	var floor_needed: bool = origin == Vector2i(-1, -1)
	if floor_needed:
		origin = built.solo_spawn
	var view := SubViewport.new()
	view.size = size
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = layout
	island.with_creatures = false
	island.position = -Vector2(origin * IslandLayout.TILE)
	view.add_child(island)
	if floor_needed:
		# No block of land: plain sand under the cells, and none of the island over it.
		island.visible = false
		var sand := ColorRect.new()
		sand.color = SAND
		sand.size = Vector2(size)
		sand.z_index = FLOOR_Z
		view.add_child(sand)
	var labels: PackedStringArray = []
	for index: int in entries.size():
		var column: int = index % COLUMNS
		var row: int = index / COLUMNS
		var at := Vector2(column * CELL_PX.x + CELL_PX.x / 2, row * CELL_PX.y + CELL_PX.y - 10)
		var make: Callable = entries[index][1]
		make.call(view, at)
		labels.append("%d %d %s" % [column, row, entries[index][0]])
	await _frames(SETTLE_FRAMES)
	var image := view.get_texture().get_image()
	image.resize(image.get_width() * _zoom, image.get_height() * _zoom, Image.INTERPOLATE_NEAREST)
	image.save_png(_out_dir.path_join(capture + ".png"))
	var file := FileAccess.open(_out_dir.path_join(capture + ".txt"), FileAccess.WRITE)
	file.store_string("cell %d %d zoom %d\n" % [CELL_PX.x, CELL_PX.y, _zoom] + "\n".join(labels) + "\n")
	file.close()
	print("capture_art_review: %s (%d cells)" % [capture, entries.size()])
	view.queue_free()
	await _frames(2)


func _player(view: SubViewport, at: Vector2) -> Node2D:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	body.process_mode = Node.PROCESS_MODE_DISABLED
	body.local_player = false
	body.position = at
	view.add_child(body)
	body.camera.enabled = false
	(body.get_node(^"Look") as Node).process_mode = Node.PROCESS_MODE_ALWAYS
	return body


func _swimmer(view: SubViewport, at: Vector2) -> Node2D:
	var body := _player(view, at) as PlayerBody
	body.movement_state = MovementStep.Move.SWIM
	return body


func _creature(view: SubViewport, id: StringName, at: Vector2, state: int, facing: Vector2 = Vector2.RIGHT, asleep: bool = false, stir: int = 0, windup: float = 0.0) -> Node2D:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	if data == null:
		push_error("capture_art_review: no creature %s" % id)
		return null
	var creature := Creature.make(data)
	creature.process_mode = Node.PROCESS_MODE_DISABLED
	creature.position = at
	creature.state_id = state
	creature.facing = facing
	creature.asleep = asleep
	creature.stir_level = stir
	creature.windup = windup
	view.add_child(creature)
	for child: Node in creature.get_children():
		if child is BossBar:
			(child as CanvasLayer).visible = false
	for child_name: String in ["Look", "Mood", "Tell"]:
		var child := creature.get_node_or_null(NodePath(child_name))
		if child != null:
			child.process_mode = Node.PROCESS_MODE_ALWAYS
	return creature


func _nothing(_view: SubViewport, _at: Vector2) -> Node2D:
	return null


func _plain(view: SubViewport, at: Vector2, node: Node2D) -> Node2D:
	node.position = at
	view.add_child(node)
	node.queue_redraw()
	return node


func _place(view: SubViewport, at: Vector2, piece: StringName, tended: bool) -> Node2D:
	var place := AnimoPlace.new()
	place.piece_id = piece
	place.position = at
	view.add_child(place)
	place.tended = tended
	place.queue_redraw()
	return place


func _cache(view: SubViewport, at: Vector2, dug: bool) -> Node2D:
	var cache := BuriedCache.new()
	cache.position = at
	view.add_child(cache)
	cache.dug = dug
	cache.queue_redraw()
	return cache


func _nasa(view: SubViewport, at: Vector2, state: int, catches: int = 1) -> Node2D:
	var nasa := NASA_SCENE.instantiate() as Nasa
	nasa.process_mode = Node.PROCESS_MODE_DISABLED
	nasa.position = at
	view.add_child(nasa)
	nasa.state = state
	if state == Nasa.State.BAITED:
		nasa.bait_id = &"fish_raw"
	if state == Nasa.State.FULL:
		nasa.catch_id = &"lobster"
		nasa.catch_count = catches
	nasa.process_mode = Node.PROCESS_MODE_ALWAYS
	# Its host step would find no bait lying in it and call it robbed: hold the posed state.
	nasa.set_physics_process(false)
	nasa.queue_redraw()
	return nasa


func _rack(view: SubViewport, at: Vector2, item: StringName, count: int, dried: bool) -> Node2D:
	var rack := RACK_SCENE.instantiate() as Tendedero
	rack.position = at
	view.add_child(rack)
	rack.item_id = item
	rack.count = count
	rack.dried = dried
	rack.set_physics_process(false)
	rack.queue_redraw()
	return rack


func _jaba(view: SubViewport, at: Vector2, count: int) -> Node2D:
	var jaba := JABA_SCENE.instantiate() as JabaAbierta
	jaba.position = at
	view.add_child(jaba)
	jaba.count = count
	jaba.set_physics_process(false)
	jaba.queue_redraw()
	return jaba


func _chest(view: SubViewport, at: Vector2, opened: bool) -> Node2D:
	var chest := Chest.new()
	chest.position = at
	view.add_child(chest)
	chest.opened = opened
	chest.queue_redraw()
	return chest


func _domino(view: SubViewport, at: Vector2, opened: bool) -> Node2D:
	var box := DominoBox.new()
	box.position = at
	view.add_child(box)
	box.opened = opened
	box.queue_redraw()
	return box


func _stand(view: SubViewport, at: Vector2, found: int, done: bool) -> Node2D:
	var stand := ManualStand.new()
	stand.position = at
	view.add_child(stand)
	stand.found = found
	stand.done = done
	stand.queue_redraw()
	return stand


func _cave(view: SubViewport, at: Vector2, opened: bool) -> Node2D:
	var cache := CaveCache.new()
	cache.position = at
	view.add_child(cache)
	cache.dry = true
	cache.opened = opened
	cache.queue_redraw()
	return cache


func _rite(view: SubViewport, at: Vector2, flowers: int) -> Node2D:
	var point := RitePoint.new()
	point.position = at
	view.add_child(point)
	point.flowers = flowers
	point.queue_redraw()
	return point


# The comité's porch with its lamp off (no sky: a bare rig), the porch centred on the cell.
func _comite(view: SubViewport, at: Vector2) -> Node2D:
	var post := ComitePost.new()
	post.data = load(COMITE_PATH) as ComiteData
	post.position = at - post.data.lamp_offset_tiles * float(IslandLayout.TILE)
	view.add_child(post)
	post.queue_redraw()
	return post


func _promise(view: SubViewport, at: Vector2, lit: bool) -> Node2D:
	var point := PromisePoint.new()
	point.position = at
	view.add_child(point)
	point.lit = lit
	point.queue_redraw()
	return point


func _fire_pot(view: SubViewport, at: Vector2) -> Node2D:
	var fire := FIRE_SCENE.instantiate() as Node2D
	fire.process_mode = Node.PROCESS_MODE_DISABLED
	fire.position = at
	view.add_child(fire)
	fire.set(&"lit", true)
	var look := fire.get_node_or_null(^"Look")
	if look != null:
		look.process_mode = Node.PROCESS_MODE_ALWAYS
	var pot := fire.get_node_or_null(^"Caldero") as Caldero
	if pot == null:
		pot = Caldero.attach_to(fire)
	if pot != null:
		pot.process_mode = Node.PROCESS_MODE_ALWAYS
		pot.mounted = true
		pot.stew = "fish_raw,coco"
		pot.queue_redraw()
	return fire


# The top-left cell of the first block of `span` cells that is all land (or all water).
func _block(built: IslandLayout, span: Vector2i, water: bool) -> Vector2i:
	for y: int in built.size.y - span.y:
		for x: int in built.size.x - span.x:
			var ok: bool = true
			for dy: int in span.y:
				for dx: int in span.x:
					var terrain: DataEnums.Terrain = built.terrain.terrain_at(Vector2i(x + dx, y + dy))
					ok = TerrainQuery.is_water(terrain) == water
					if not ok:
						break
				if not ok:
					break
			if ok:
				return Vector2i(x, y)
	print("capture_art_review: no %s block of %s; plain sand under the cells" % ["water" if water else "land", span])
	return Vector2i(-1, -1)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame
