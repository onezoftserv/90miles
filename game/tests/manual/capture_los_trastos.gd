extends Node
## los-trastos-de-la-playa: a lived-in camp in the running game, for the art review: the things people
## use, leave and read, laid out in rows on the sandbar's beach round one solo player. Run windowed or
## under Xvfb (it needs a real renderer, so never headless and never in CI):
##   xvfb-run -a godot --path game --rendering-driver opengl3 --audio-driver Dummy --resolution 640x360 \
##       res://tests/manual/capture_los_trastos.tscn -- --out=<dir>
## Writes <dir>/trastos_day.png and <dir>/trastos_night.png, one screen pixel to a world pixel, then
## <dir>/trastos_finds.png and <dir>/trastos_finds_night.png: the finds and the other states on the same
## sand, and <dir>/trastos_board.png: the same player out on a board of their own (the tests' fixture route).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SCENES: Dictionary[StringName, PackedScene] = {
	&"catcher": preload("res://scenes/structures/rain_catcher.tscn"),
	&"still": preload("res://scenes/structures/destilador.tscn"),
	&"fire": preload("res://scenes/structures/fire.tscn"),
	&"rack": preload("res://scenes/structures/tendedero.tscn"),
	&"jaba": preload("res://scenes/structures/jaba_abierta.tscn"),
	&"cooler": preload("res://scenes/structures/nevera_abierta.tscn"),
	&"nasa": preload("res://scenes/structures/nasa.tscn"),
	&"pit": preload("res://scenes/structures/hueco.tscn"),
}
const SETTINGS_PATH: String = "user://capture_los_trastos.cfg"
const DAY_S: float = 120.0
const NIGHT_S: float = 470.0
const SETTLE_FRAMES: int = 60
## Where the camp's middle is from the solo spawn (the wide beach in the south), and its three rows.
const MIDDLE: Vector2 = Vector2(-84.0, 600.0)
const BACK: float = -32.0
const FRONT: float = 14.0
const SIGNS: float = 58.0
## The second picture: a look of a sheet of frames, or a whole picture, and where its feet stand.
const ART_ROOT: String = "res://assets/art/%s"
const FINDS: Array[Array] = [
	["structures/workbench.png", &"", Vector2(-124.0, -34.0)], ["structures/rain_catcher_frames.tres", &"empty", Vector2(-80.0, -34.0)],
	["structures/cama_familia_frames.tres", &"slept", Vector2(-30.0, -36.0)], ["structures/domino_box_frames.tres", &"open", Vector2(34.0, -34.0)],
	["structures/manual_stand_frames.tres", &"found_3", Vector2(72.0, -34.0)], ["structures/refri.png", &"", Vector2(114.0, -34.0)],
	["structures/nasa_frames.tres", &"baited", Vector2(-124.0, 12.0)], ["structures/nasa_frames.tres", &"full_2", Vector2(-80.0, 12.0)],
	["structures/nasa_frames.tres", &"robbed", Vector2(-36.0, 12.0)], ["decals/hueco_frames.tres", &"stash", Vector2(36.0, 12.0)],
	["decals/buried_cache_frames.tres", &"dug", Vector2(74.0, 12.0)], ["structures/cave_cache_frames.tres", &"closed", Vector2(112.0, 12.0)],
	["decals/stake.png", &"", Vector2(150.0, 12.0)], ["structures/bottle_wreck_frames.tres", &"marker", Vector2(-76.0, 62.0)],
	["structures/mojon.png", &"", Vector2(-28.0, 62.0)], ["structures/jaba_abierta_frames.tres", &"open", Vector2(14.0, 62.0)],
	["structures/caldero_frames.tres", &"broth_2", Vector2(48.0, 62.0)], ["structures/rite_flowers_frames.tres", &"wild", Vector2(82.0, 62.0)],
	["structures/rumbo_post_frames.tres", &"right", Vector2(120.0, 62.0)],
]

var _out_dir: String = ""
var _shell: GameShell
var _laid: Array[Node2D] = []


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
	if _out_dir.is_empty() or DisplayServer.get_name() == "headless":
		push_error("capture_los_trastos: run windowed and pass --out=<dir>")
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out_dir)
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = SETTINGS_PATH
	add_child(_shell)
	await _frames(5)
	# Seed 0 keeps the first island as it was drawn, so the beach is always where MIDDLE says.
	_shell.seed_source = func() -> int: return 0
	_shell.start_solo()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	var body: PlayerBody = _shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	var middle: Vector2 = IslandLayout.cell_center(_shell.island.built.solo_spawn) + MIDDLE
	body.global_position = middle
	body.camera.reset_smoothing()
	_shell.hud.visible = false
	_lay_out(_shell.session.to_local(middle))
	await _frames(SETTLE_FRAMES)
	await _save("trastos_day")
	WeatherManager.sky.start_at(NIGHT_S)
	await _frames(SETTLE_FRAMES)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as CanvasItem
	if bubble != null:
		bubble.hide()
	await _save("trastos_night")
	WeatherManager.sky.start_at(DAY_S)
	for index: int in _laid.size():
		if is_instance_valid(_laid[index]):
			_laid[index].queue_free()
	for find: Array in FINDS:
		_still(String(find[0]), StringName(find[1]), _shell.session.to_local(middle) + Vector2(find[2]))
	await _frames(SETTLE_FRAMES)
	await _save("trastos_finds")
	WeatherManager.sky.start_at(NIGHT_S)
	await _frames(SETTLE_FRAMES)
	await _save("trastos_finds_night")
	WeatherManager.sky.start_at(DAY_S)
	for boat: Creature in LaunchSight.boats_of(_shell.session):
		boat.free()
	var route: RouteData = FixtureRoutes.put_in()[&"test_board"]
	route.requirements.clear()
	route.rider_requirements.clear()
	var routes := _shell.session.get_node(^"Routes") as IslandRoutes
	routes.offered.append(route)
	routes.discovered[route.id] = true
	body.global_position = IslandLayout.cell_center(_shell.island.built.solo_spawn)
	if _shell.session.start_route_for(CoopSession.HOST_ID, &"test_board"):
		await _frames(SETTLE_FRAMES)
		await _save("trastos_board")
	else:
		push_error("capture_los_trastos: the board did not leave")
	FixtureRoutes.take_out()
	_shell.back_to_title()
	get_tree().quit()


func _lay_out(at: Vector2) -> void:
	var catcher := _put(&"catcher", at + Vector2(-120.0, BACK))
	catcher.set(&"cups", 2)
	_put(&"still", at + Vector2(-80.0, BACK)).set(&"cups", 1)
	var fire := _put(&"fire", at + Vector2(-40.0, BACK))
	fire.set(&"lit", true)
	var pot := fire.get_node_or_null(^"Caldero") as Caldero
	if pot == null:
		pot = Caldero.attach_to(fire)
	pot.mounted = true
	pot.stew = "fish_raw,coco"
	var chest := Chest.new()
	_add(chest, at + Vector2(40.0, BACK))
	var opened := Chest.new()
	_add(opened, at + Vector2(72.0, BACK))
	opened.opened = true
	_add(DominoBox.new(), at + Vector2(108.0, BACK))
	var rack := _put(&"rack", at + Vector2(-120.0, FRONT))
	rack.set(&"item_id", &"fish_raw")
	rack.set(&"count", 3)
	_put(&"jaba", at + Vector2(-72.0, FRONT)).set(&"count", 3)
	_put(&"cooler", at + Vector2(-32.0, FRONT)).set(&"count", 2)
	_put(&"nasa", at + Vector2(40.0, FRONT))
	_put(&"pit", at + Vector2(84.0, FRONT))
	_add(BuriedCache.new(), at + Vector2(124.0, FRONT))
	var looks: Array[StringName] = [&"", &"sticks", &"slogan", &"pintada", &"radio", &"boya", &"pilote"]
	for index: int in looks.size():
		var post := IslandSign.new()
		post.look = looks[index]
		_add(post, at + Vector2(-132.0 + 40.0 * index, SIGNS))
	_add(RumboPost.new(), at + Vector2(148.0, SIGNS))


func _put(id: StringName, at: Vector2) -> Node2D:
	return _add(SCENES[id].instantiate() as Node2D, at)


func _add(node: Node2D, at: Vector2) -> Node2D:
	node.position = at
	_shell.session.add_child(node)
	_laid.append(node)
	# The posed state holds: no host step answers for it.
	node.set_physics_process(false)
	node.queue_redraw()
	return node


# A picture on its feet at `at`, sorted among the people like the thing it stands for.
func _still(path: String, look: StringName, at: Vector2) -> void:
	var art: Resource = load(ART_ROOT % path)
	var frames := art as SpriteFrames
	var sprite := Sprite2D.new()
	sprite.texture = art as Texture2D if frames == null else PropLook.frame_of(frames, look)
	sprite.centered = false
	sprite.offset = PropLook.top_left(sprite.texture.get_size(), 0.0)
	sprite.position = at
	_shell.session.add_child(sprite)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _save(stem: String) -> void:
	await RenderingServer.frame_post_draw
	var path: String = _out_dir.path_join("%s.png" % stem)
	print("capture_los_trastos: %s (%s)" % [path, error_string(get_viewport().get_texture().get_image().save_png(path))])
