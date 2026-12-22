extends Node
## Pictures of one whole island of the running game, one screen pixel to a world pixel, for the art
## reviews. Plays the real shell solo, lands it on the island asked for, stops the clock and saves
## <out>/<chain>_<variant>_<island><suffix>.png (the whole island) and ..._frame.png (what the player
## sees). It needs a renderer, so not --headless:
##   xvfb-run -a godot --path game --rendering-driver opengl3 --audio-driver Dummy --resolution 640x360 \
##       res://tests/manual/capture_islands.tscn -- --chain=mangrove_maze --island=3 [--variant=rio] \
##       [--pieces=la_boda,la_cola] [--clock=120] [--seed=7] [--settle=120] [--suffix=_noche] [--out=user://] \
##       [--at=lighthouse_tower] [--flags=caridad_lamp] [--trail=14] [--parajes=antena,refri] \
##       [--hail=fishing_boat] [--give=mirror]
## `clock` is the second of the day (dawn 50, noon 120, night 470); `pieces` are set pieces that roll;
## `at` stands the player two tiles south of a POI, or of a cell `x,y`, for the frame; `flags` are run flags set on arrival;
## `trail` cuts that many cells of the mangrove east of the player, as the machete does; `parajes` are the only
## scenes a generated island is dressed with; `give` puts items in the player's hands, and `hail` stands the
## player by that route's carrier (granted when the island has not rolled it), holds E and saves what they see in <out>/<name>_hail_<n>.png meanwhile.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
## Frames for the ground, the looks and the picture to be drawn.
const DRAW_FRAMES: int = 60
## Pictures of one hail.
const HAIL_SHOTS: int = 12

var options: Dictionary[String, String] = {
	"chain": "coast_cay", "island": "2", "variant": "", "pieces": "", "clock": "120", "seed": "7", "settle": "120", "suffix": "", "at": "", "flags": "", "trail": "0", "parajes": "", "hail": "", "give": "", "out": "user://",
}


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		var parts: PackedStringArray = arg.trim_prefix("--").split("=")
		if parts.size() == 2 and options.has(parts[0]):
			options[parts[0]] = parts[1]
	_main.call_deferred()


func _main() -> void:
	var chain := StringName(options["chain"])
	var index: int = int(options["island"])
	var path: String = "user://capture_islands_%d.cfg" % OS.get_process_id()
	var config := ConfigFile.new()
	config.set_value("player", "name_asked", true)
	config.set_value("display", "fullscreen", false)
	config.save(path)
	if options["hail"] != "":
		# A player past their first runs: no "Cómo se juega" card over the hail.
		var perfil := Perfil.load_from(Perfil.path_beside(path))
		perfil.runs = LibretaKeeper.HOW_TO_PLAY_RUNS
		perfil.save()
	# An empty variant pins the plain island, so the seed never picks another one.
	ChainVariants.pin(chain, StringName(options["variant"]))
	for id: String in options["pieces"].split(",", false):
		SetPieceSites.pin(StringName(id), true)
	_only_parajes(options["parajes"].split(",", false))
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = path
	shell.seed_source = func() -> int: return int(options["seed"])
	add_child(shell)
	await _wait(5)
	(shell.screen as TitleScreen).solo_requested.emit()
	await _wait(20)
	shell.travel.call(&"_relocate", chain, index)
	await _wait(DRAW_FRAMES)
	WeatherManager.stop()
	WeatherManager.sky.start_at(float(options["clock"]))
	for flag: String in options["flags"].split(",", false):
		shell.session.run_record.set_flag(StringName(flag))
	var cell: PackedStringArray = options["at"].split(",")
	var spot: Vector2i = Vector2i(int(cell[0]), int(cell[1])) if cell.size() == 2 else shell.island.built.poi_cells.get(StringName(options["at"]), Vector2i(-1, -1))
	if spot.x >= 0:
		shell.session.body(1).global_position = IslandLayout.cell_center(spot + Vector2i(0, 2))
	_cut_trail(shell, int(options["trail"]))
	await _wait(int(options["settle"]))
	var view := SubViewport.new()
	view.size = shell.island.built.size * IslandLayout.TILE
	view.world_2d = shell.world_viewport.world_2d
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var camera := Camera2D.new()
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	view.add_child(camera)
	camera.make_current()
	await _wait(DRAW_FRAMES)
	await RenderingServer.frame_post_draw
	var variant: String = options["variant"] if options["variant"] != "" else "plain"
	var file: String = options["out"].path_join("%s_%s_%d%s" % [chain, variant, index, options["suffix"]])
	view.get_texture().get_image().save_png(file + ".png")
	get_viewport().get_texture().get_image().save_png(file + "_frame.png")
	for id: String in options["give"].split(",", false):
		shell.session.body(1).inventory.add(StringName(id))
	if options["hail"] != "":
		await _hail(shell, StringName(options["hail"]), file)
	print("CAPTURE ", ProjectSettings.globalize_path(file), ".png ", view.size)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	get_tree().quit()


# The player on the nearest dry cell to `route`'s carrier, holding E: a picture every other frame.
func _hail(shell: GameShell, route: StringName, file: String) -> void:
	var body: PlayerBody = shell.session.body(1)
	var routes := shell.session.get_node("Routes") as IslandRoutes
	if not routes.sightings.has(route):
		routes.grant(route, &"", body.cell())
	var sighting: RouteSighting = routes.sightings.get(route)
	if sighting == null:
		push_error("no carrier of %s on this island" % route)
		return
	var ground: GridTerrain = shell.island.built.terrain
	var stand := Vector2i(-1, -1)
	var to: Vector2i = Vector2i((sighting.global_position / IslandLayout.TILE).floor())
	for cell: Vector2i in ground.cells:
		if not TerrainQuery.is_water(ground.terrain_at(cell)) and (stand.x < 0 or cell.distance_squared_to(to) < stand.distance_squared_to(to)):
			stand = cell
	body.global_position = IslandLayout.cell_center(stand)
	await _wait(DRAW_FRAMES)
	Input.action_press(&"interact")
	for n: int in HAIL_SHOTS:
		await _wait(2)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_hail_%d.png" % [file, n])
	Input.action_release(&"interact")


# Leaves no paraje but `wanted` anything to be picked for, and lets those be dealt to any island.
func _only_parajes(wanted: PackedStringArray) -> void:
	if wanted.is_empty():
		return
	for id: StringName in GameState.content.list_ids(&"parajes"):
		var paraje := GameState.content.get_entry(&"parajes", id) as ParajeData
		paraje.weight = 1.0 if wanted.has(String(id)) else 0.0
		paraje.once_per_run = false


# A winding trail of `length` cells from the mangrove cell nearest to the player.
func _cut_trail(shell: GameShell, length: int) -> void:
	var keeper := TrochaKeeper.of(shell.session)
	if keeper == null or length <= 0:
		return
	var from: Vector2i = shell.session.body(1).cell()
	var at := Vector2i(-1, -1)
	for cell: Vector2i in keeper.ground.cells:
		if keeper.ground.terrain_at(cell) == keeper.tuning.cut_terrain and (at.x < 0 or cell.distance_squared_to(from) < at.distance_squared_to(from)):
			at = cell
	for step: int in length:
		keeper._add(at)
		var ways: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
		if step % 5 >= 3:
			ways = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT]
		for way: Vector2i in ways:
			if not keeper.is_cut(at + way) and keeper.ground.terrain_at(at + way) == keeper.tuning.cut_terrain:
				at += way
				break


func _wait(frames: int) -> void:
	for i: int in frames:
		await get_tree().process_frame
