class_name Vidriera
extends Node
## la-vidriera: the running game, set up and played for the release page's trailer and screenshots.
## Each take (toma) in vidriera_tomas.gd puts the real shell on an island or at sea, moves the bodies by
## their own intents and says which frames are worth keeping. tools/page/page.py runs one Godot a take
## with the movie writer, cuts the frames and puts the trailer together; by hand:
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path game --rendering-driver opengl3 --fixed-fps 60 \
##       --write-movie /tmp/toma/f.png res://tests/manual/vidriera.tscn -- --toma=rayo --language=en --hud=0
## The movie writer saves every frame from the first (f00000000.png on, and f.wav); the lines this prints
## name the ones to use:
##   VIDRIERA rolls <first>            the take starts at this frame
##   VIDRIERA still <name> <frame>     a screenshot
##   VIDRIERA cuts <last>              and ends at this one
##   VIDRIERA failed <why>             the take could not be set up; the program quits with 1
## With --phone the game is in the phone's glass (con-los-dedos), at the window's own size, and
## --stills=<folder> saves each still there, since the movie writer has no way to skip the rest. That is
## how tools/page/phone_shots.py makes the pictures for Google Play.
## Manual, never CI. Nothing here ships in a build (export_presets.cfg leaves tests/ out).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PHONE_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const FPS: float = 60.0
const TILE: float = 16.0
## Names the players of the pictures go by: common ones, nobody's in particular.
const NAMES: Array[String] = ["Yuni", "Papito", "Mayra", "El Flaco"]

var toma: String = ""
var language: String = "es"
var run_seed: int = 7
## Whether the HUD is in the picture. A take that needs it, or must be without it, says so with `bare`.
var with_hud: bool = true
## The phone round the game, or null on a computer.
var phone: PhoneFrame = null
var shell: GameShell
var session: CoopSession
var crossing: Crossing
var _failed: bool = false
var _is_bare: bool = false
var _said: Array[SpeechBubble] = []
var _layers: Array[Node] = []
var _settings_path: String = ""
var _on_phone: bool = false
var _stills_folder: String = ""
var _walks: Dictionary[int, MoveIntent] = {}
## Words of the game that a picture counts on, until they are read on screen.
var _awaited: PackedStringArray = []


func _ready() -> void:
	# After everybody else each frame: what `bare` hides shows itself again in its own. Only the dark comes later:
	# it leaves the plate of every line it finds on show clear, and a hidden one's was a bright box in the night.
	process_priority = NightDarkness.PRIORITY - 1
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--toma="):
			toma = arg.trim_prefix("--toma=")
		elif arg.begins_with("--language="):
			language = arg.trim_prefix("--language=")
		elif arg.begins_with("--seed="):
			run_seed = int(arg.trim_prefix("--seed="))
		elif arg.begins_with("--hud="):
			with_hud = arg.trim_prefix("--hud=") != "0"
		elif arg == "--phone":
			_on_phone = true
		elif arg.begins_with("--stills="):
			_stills_folder = arg.trim_prefix("--stills=")
	_settings_path = "user://vidriera_%d.cfg" % OS.get_process_id()
	_main.call_deferred()


func _main() -> void:
	if toma.is_empty() or not has_method("_toma_" + toma):
		fail("there is no take called '%s'" % toma)
		return
	await call("_toma_" + toma)
	if _failed:
		return
	if not _awaited.is_empty():
		fail("nobody said «%s»" % "» nor «".join(_awaited))
		return
	print("VIDRIERA cuts %d" % Engine.get_frames_drawn())
	_leave(0)


func fail(why: String) -> void:
	_failed = true
	print("VIDRIERA failed ", why)
	_leave(1)


func _leave(code: int) -> void:
	for path: String in [_settings_path, Perfil.path_beside(_settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	get_tree().quit(code)


func _process(_delta: float) -> void:
	if not _awaited.is_empty() and Engine.get_process_frames() % 10 == 0:
		_read_the_screen()
	if not _is_bare or not is_instance_valid(session):
		return
	# Both show themselves when they have something to say.
	for each: Node in _layers:
		if is_instance_valid(each):
			each.set(&"visible", false)
	for peer: int in session.peer_ids():
		var tag := body(peer).get_node_or_null(NodePath(BodyMarks.TAG_NAME)) as CanvasItem
		if tag != null:
			tag.visible = false
			# A name on a layer of its own goes by itself.
			for layer: Node in tag.find_children("*", "CanvasLayer", true, false):
				(layer as CanvasLayer).visible = false
		var bubble := body(peer).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
		if bubble != null and not _said.has(bubble):
			bubble.visible = false


func _physics_process(delta: float) -> void:
	# A body forgets its intent when a network tick reads it, so the one asked for is given every step.
	for peer: int in _walks:
		var who := body(peer)
		if who != null:
			who.intent = _walks[peer]
			# The host steps its own player; the others wait for the network, and here there is none.
			if peer != 1:
				who.advance(delta)


# --- the camera's words --------------------------------------------------------------------------

func rolls() -> void:
	print("VIDRIERA rolls %d" % Engine.get_frames_drawn())


func still(still_name: String) -> void:
	print("VIDRIERA still %s %d" % [still_name, Engine.get_frames_drawn()])
	if not _stills_folder.is_empty():
		RenderingServer.frame_post_draw.connect(_save.bind(still_name), CONNECT_ONE_SHOT)


func _save(still_name: String) -> void:
	get_window().get_texture().get_image().save_png(_stills_folder.path_join(still_name + ".png"))


func seconds(length_s: float) -> void:
	await frames(roundi(length_s * FPS))


func frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


# --- the stage ------------------------------------------------------------------------------------

## The game on its title, with a player past their first runs (no "Cómo se juega" card).
func open() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "name", NAMES[0])
	config.set_value("player", "name_asked", true)
	config.set_value("text", "language", language)
	config.set_value("display", "fullscreen", false)
	config.save(_settings_path)
	if _on_phone:
		# What a phone starts with (PhoneFrame's first choices), which it leaves alone when there is a file.
		var settings := GameSettings.load_from(_settings_path)
		settings.text_size = Letra.Size.LARGE
		settings.one_press = true
		settings.save()
	var perfil := Perfil.load_from(Perfil.path_beside(_settings_path))
	perfil.runs = LibretaKeeper.HOW_TO_PLAY_RUNS
	perfil.save()
	if _on_phone:
		phone = PHONE_SCENE.instantiate() as PhoneFrame
		phone.settings_path = _settings_path
		add_child(phone)
		shell = phone.shell
	else:
		shell = SHELL_SCENE.instantiate() as GameShell
		shell.settings_path = _settings_path
	shell.seed_source = func() -> int: return run_seed
	if not _on_phone:
		add_child(shell)
	await frames(5)


## A run on `island` of `chain`, at second `clock` of the day, with `party` players on this one machine.
## The sky rolls nothing by itself. `pieces` are the set pieces that take place, `variant` the chain's.
func ashore(chain: StringName, island: int, clock: float, party: int = 1, pieces: PackedStringArray = [], variant: StringName = &"") -> void:
	ChainVariants.pin(chain, variant)
	for id: String in pieces:
		SetPieceSites.pin(StringName(id), true)
	if shell == null:
		await open()
	(shell.screen as TitleScreen).solo_requested.emit()
	await frames(20)
	session = shell.session
	for peer: int in range(2, party + 1):
		session.call(&"_add_player", peer)
		session.roster[peer] = NAMES[peer - 1]
	session.roster_updated.emit()
	for peer: int in session.peer_ids():
		session.body(peer).player_input.enabled = false
	shell.travel.call(&"_relocate", chain, island)
	await frames(60)
	WeatherManager.sky.weather.rolls_enabled = false
	hour(clock)
	await frames(30)
	clear_papers()
	bare(not with_hud)


## The second of the day (dawn 50, noon 120, dusk 380, night 470). The clock goes on from there.
func hour(clock: float) -> void:
	WeatherManager.sky.start_at(clock)
	# The run opened in the dark of its dawn, which lifts in seconds and not with this jump.
	for node: Node in get_tree().root.find_children("*", "NightDarkness", true, false):
		var night := node as NightDarkness
		night.level = night.target_darkness(false)


## Puts to sea in `route_id`'s vessel with everybody ashore, on a plan of `beats` alone.
func at_sea(route_id: StringName, beats: Array[RefCounted], fitted: Array[StringName] = [], length_s: float = 60.0) -> void:
	var routes := session.get_node(^"Routes") as IslandRoutes
	routes.departure_fittings[route_id] = fitted
	routes.call(&"_depart", route_id, session.peer_ids())
	if shell.crossings.is_empty():
		fail("nobody left in %s" % route_id)
		return
	crossing = shell.crossings.back() as Crossing
	crossing.plan = CrossingPlan.create(length_s, beats)
	await frames(75)
	clear_papers()
	bare(not with_hud)


## The cards and notes on screen go away; the HUD stays.
func clear_papers() -> void:
	for child: Node in shell.hud.get_children():
		if child.has_method(&"clear") and child.has_method(&"card_rect"):
			child.call(&"clear")


## Without the HUD: for the shots that are only a picture. The game's own lines over the players' heads
## go with it, and so do their names and the notes taken on an animal; only what `say` puts there stays.
func bare(is_bare: bool = true) -> void:
	_is_bare = is_bare
	shell.hud.visible = not is_bare
	_layers.clear()
	for kind: String in ["RestOverlay", "CrossingHud", "ApuntesKeeper"]:
		for node: Node in get_tree().root.find_children("*", kind, true, false):
			_layers.append(node)
			node.set(&"visible", not is_bare)


## Run flags, as the story sets them.
func flag(id: StringName) -> void:
	session.run_record.set_flag(id)


## Weather `id` breaks now, with no warning first.
func breaks(id: StringName) -> void:
	WeatherManager.sky.weather.start_weather(id)


## A lit campfire at `at`.
func fire_at(at: Vector2) -> Fire:
	var fire := (load("res://scenes/structures/fire.tscn") as PackedScene).instantiate() as Fire
	fire.position = session.to_local(at)
	session.add_child(fire)
	fire.light()
	return fire


## Nothing lies loose within `reach` tiles of `at`: a log in the fire or a tin under the cake is luck, not a picture.
func tidy(at: Vector2, reach: float = 6.0) -> void:
	for node: Node in session.find_children("*", "WorldItem", true, false):
		if (node as Node2D).global_position.distance_to(at) <= reach * TILE:
			node.queue_free()


## A creature of `id` at `at`, as the raid's crabs come.
func creature_at(id: StringName, at: Vector2) -> Creature:
	var made: Creature = session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, session.to_local(at))
	# It thinks once it has an island to think of, and a home there.
	made.world = spawner().world
	made.nest = made.position
	return made


## The creatures the island drew for itself.
func spawner() -> CreatureSpawner:
	return session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


## The middle of the nearest cell to `from` whose ground is one of `grounds` (dry sand unless told),
## or `from` when there is none within `reach` tiles.
func ground_near(from: Vector2, grounds: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH], reach: int = 14) -> Vector2:
	var terrain: GridTerrain = shell.island.terrain
	var start := Vector2i((from / TILE).floor())
	var best: Vector2 = from
	var best_tiles: float = INF
	for x: int in range(-reach, reach + 1):
		for y: int in range(-reach, reach + 1):
			var cell := start + Vector2i(x, y)
			var tiles: float = Vector2(x, y).length()
			if tiles < best_tiles and terrain.cells.has(cell) and grounds.has(terrain.cells[cell]):
				best_tiles = tiles
				best = cell_px(cell)
	return best


# --- the players ------------------------------------------------------------------------------------

func body(peer: int = 1) -> PlayerBody:
	return session.body(peer) if is_instance_valid(session) else null


func place(peer: int, at: Vector2) -> void:
	body(peer).global_position = at
	if peer == 1:
		body(peer).camera.reset_smoothing()


## `peer` walks (or runs) in `direction` until told otherwise.
func go(peer: int, direction: Vector2, running: bool = false) -> void:
	_walks[peer] = MoveIntent.create(direction, running)


func halt(peer: int) -> void:
	_walks[peer] = MoveIntent.new()


## Holds E.
func holds(peer: int) -> void:
	_walks[peer] = MoveIntent.create(Vector2.ZERO, false, false, true)


## A line over `peer`'s head, in the language of the pictures.
func say(peer: int, spanish: String, english: String) -> void:
	_said.append(session.show_bubble(body(peer), english if language == "en" else spanish))


## The guard calls out `words`, one of the `ways` it has of saying `stem` (CoopSession.called). A new profile hears
## the plain one, and its name is a real institution's: the pictures of the page leave that one out.
func calls_out(stem: String, ways: PackedStringArray, words: String) -> void:
	var way: int = ways.find(words)
	if way < 0:
		fail("the guard no longer says «%s»" % words)
		return
	var others: Callable = session.next_way
	session.next_way = func(each: String, count: int) -> int:
		return way if each == stem else (others.call(each, count) as int if others.is_valid() else 0)


## The picture counts on these words of the game: the take fails when nobody says them. Lines take turns from run
## to run, and a new one must not slip into the page unread.
func expects(spanish: String, english: String) -> void:
	if with_hud:
		_awaited.append(english if language == "en" else spanish)


## The bubble in which the game itself says these words stays in a picture without a HUD, and somebody has to say them.
func keeps(spanish: String, english: String) -> void:
	var words: String = english if language == "en" else spanish
	_awaited.append(words)
	session.bubble_shown.connect(func(speaker: Node2D, text: String) -> void:
		if text == words:
			_said.append(speaker.get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble))


func _read_the_screen() -> void:
	for node: Node in get_tree().root.find_children("*", "", true, false):
		var item := node as CanvasItem
		var written: Variant = node.get(&"text")
		if item == null or not item.is_visible_in_tree() or not written is String:
			continue
		# A bubble breaks its words into rows by itself.
		var line: String = (written as String).replace("\n", " ")
		for words: String in _awaited.duplicate():
			if line.contains(words):
				_awaited.remove_at(_awaited.find(words))


## The middle of the island's cell `cell`.
func cell_px(cell: Vector2i) -> Vector2:
	return IslandLayout.cell_center(cell)


## The cell of a place on this island, or the players' landing when it has none.
func poi(id: StringName) -> Vector2i:
	return shell.island.built.poi_cells.get(id, shell.island.built.solo_spawn)
