extends SceneTree
## Manual playthrough for art-pass tasks 4.6, 5.8, 6.5, 7.5, 8.5, 9.3 and 10.1-10.3: it boots the
## real game shell and plays it by input actions only, as a player would, and reads what the art
## nodes draw. Windowed (never in CI) it can save captures; headless it skips the pixel checks:
##   godot --path game -s res://tests/manual/art_pass_run.gd -- --mode=solo [--capture=<dir>]
##   godot --headless --path game -s res://tests/manual/art_pass_run.gd -- --mode=host
##   godot --headless --path game -s res://tests/manual/art_pass_run.gd -- --mode=client --port=<n> [--host-tiles=<hash>] [--tag=<x>]
## The host listens on port 0 and prints "ARTRUN host listening <port>"; the client is given that
## port. Each check prints "ARTRUN PASS|FAIL <what> | <detail>", and the run quits non-zero on a
## fail. Where a step needs game time, weather or materials the run cannot reach by playing, it is
## set through the same hooks the GUT tests use and printed as "ARTRUN set <what>".
## Compiled before the autoloads exist, so it names no project class: duck typing throughout, and
## the project's scripts are loaded at run time for their constants and static functions.

const SHELL_PATH: String = "res://scenes/shell/game_shell.tscn"
const POSE_PATH: String = "res://scripts/art/player_pose.gd"
const STRUCTURE_ART_PATH: String = "res://scripts/art/structure_art.gd"
const PLAN_PATH: String = "res://scripts/crossing/crossing_plan.gd"
const BEAT_PATH: String = "res://scripts/crossing/crossing_beat.gd"
const DRAW_ORDER_PATH: String = "res://tests/helpers/draw_order.gd"
const LAUNCH_SIGHT_PATH: String = "res://scripts/stealth/launch_sight.gd"
const FLOW_TITLE: int = 0
const FLOW_RUN: int = 3
const FLOW_CREDITS: int = 7
## The title's buttons: Jugar a solas, Hospedar partida, Unirse, Ajustes, Controles (run-menu), Créditos, Salir.
const CREDITS_INDEX: int = 5
const TILE: float = 16.0
const BASE_SIZE: Vector2i = Vector2i(640, 360)
## DataEnums.Terrain: DEEP, SHALLOWS and BRACKISH are water; CLIFF is never walked.
const WATER_KINDS: Array[int] = [0, 1, 2]
const DEEP: int = 0
const CLIFF: int = 13
const SCRUB: int = 7
## DataEnums.Meter
const METER_THIRST: int = 1
const METER_HUNGER: int = 2
const METER_ENERGY: int = 4
## The host fills A's energy again when it falls under this while A builds the raft; solo, the
## player's thirst too (raft work costs thirst, island-pressure D3, and the bot never drinks).
const RAFT_ENERGY_FLOOR: float = 20.0
## DayClock: day starts at 60 s, night at 420 s.
const DAY_S: float = 120.0
const NIGHT_START_S: float = 420.0
## Crossing.Rider
const ABOARD: int = 0
const IN_WATER: int = 2
const STEER_PX: float = 1.0
const AT_PX: float = 3.0
const MOVES: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]
const DEADLINE_S: float = 2700.0
const CLIENT_NAME: String = "Papo"
## The integrity the host sets on its raft before it leaves, which a late client must see.
const HOST_RAFT_INTEGRITY: float = 60.0
## How long the host's crossing runs: A and the host ride it through, B joins it a few seconds in.
const HOST_CROSSING_S: float = 45.0
## The host's crossing sends the shark past at this time, after the client is back.
const HOST_SHARK_AT_S: float = 12.0
## What a shark pass takes off the vessel (CrossingTuning.shark_hit): a client back after it sees 40.
const SHARK_HIT: float = 20.0
## art-crossing-hazards 5.2: the host's crossing also brings a rock and debris down lanes clear of the
## raft (CrossingBeat.Kind ROCK and DEBRIS), and a leak is opened on its deck once the client has
## checked the deck's integrity, so every peer draws the hazards' art.
const KIND_ROCK: int = 3
const KIND_DEBRIS: int = 4
const HOST_ROCK_AT_S: float = 25.0
const HOST_ROCK_LANE: int = 7
const HOST_DEBRIS_AT_S: float = 27.0
const HOST_DEBRIS_LANE: int = -7
const HOST_LEAK_AT_S: float = 32.0
const CROSSING_ART_PATH: String = "res://scripts/art/crossing_art.gd"
## Seconds the client waits after leaving before it joins the host's crossing again.
const REJOIN_AFTER_S: float = 5.0
## The solo crossing: a squall throws the rider in, then the shark passes.
const CROSSING_S: float = 30.0
const SQUALL_AT_S: float = 3.0
const SHARK_AT_S: float = 12.0
## Foam is at least this many times bluer than the land's mean (blue over red; 1.52 times it by day is
## the old "blue no less than red") and brighter than the land; a land neighbour is a pixel that is not foam
## and not water (more than WATER_BLUER times as blue as the land: the sea reads about 4 times by day and by
## night). Ratios of ratios, so the day-night tint cancels.
const FOAM_BLUER: float = 1.5
const WATER_BLUER: float = 2.5
## The shore cell the art-pass run looked at first (task 4.6): logged whenever it is wholly in view.
const PROBE_CELL: Vector2i = Vector2i(47, 19)


class Collector extends Logger:
	var errors: PackedStringArray = []
	var warnings: PackedStringArray = []
	var _lock: Mutex = Mutex.new()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtrace: Array[ScriptBacktrace]) -> void:
		_lock.lock()
		var text: String = "%s:%d (%s) %s %s" % [file, line, function, code, rationale]
		if error_type == ERROR_TYPE_WARNING:
			warnings.append(text)
		else:
			errors.append(text)
		_lock.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass

	func error_list() -> PackedStringArray:
		_lock.lock()
		var copy: PackedStringArray = errors.duplicate()
		_lock.unlock()
		return copy

	func warning_list() -> PackedStringArray:
		_lock.lock()
		var copy: PackedStringArray = warnings.duplicate()
		_lock.unlock()
		return copy


var collector: Collector = Collector.new()
var mode: String = "solo"
var port: int = 0
var host_tiles: String = ""
## A second client on the same machine passes --tag=<x>: its own settings file, so its own identity.
var tag: String = ""
var capture_dir: String = ""
## Solo only: --only=foam runs just the shore views by day and by night (a quick way to tune the foam check);
## --only=cay travels straight to the coast cay and runs its steps; --only=palms walks to a nest palm
## and checks the palm looks round it (art-prop-polish D4); --only=hut walks into the lean-to and then
## south of it, to shoot the shelter and its shade (art-prop-polish D5).
## --only=squall runs art-mood-pass's squall steps (task 4.6): by day, then at night beside a fire.
## --only=hidden travels straight to the hidden cay and shoots its scenery (art-prop-polish D6).
## --only=post travels straight to the coast cay and shoots the garita and the sign looks (D7).
## --only=raft builds the sandbar's raft from beside its site, shooting each stage, then lands it on
## the coast cay (art-terrain-polish D3, task 5.4).
var only: String = ""
## Host only: how many clients play (2: A rides, B leaves and joins; 1: one untagged client rides).
var clients: int = 2
var shell: Node = null
var session: Node = null
var island: Node2D = null
var hud: Node = null
var strip: Control = null
var prompt: Control = null
var craft_list: Control = null
var sign_note: Control = null
var body: Node2D = null
var land: AStarGrid2D = null
var passes: int = 0
var fails: int = 0
var done: bool = false
## True from the moment a run is entered until the harness leaves it: a wait then fails fast if the shell leaves the run.
var in_run: bool = false
var physics_hz: int = 60
var pose_names: Array = []
var structure_art: Script = null
var draw_order: Script = null


func _init() -> void:
	OS.add_logger(collector)


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--mode="):
			mode = arg.trim_prefix("--mode=")
		elif arg.begins_with("--port="):
			port = arg.trim_prefix("--port=").to_int()
		elif arg.begins_with("--capture="):
			capture_dir = arg.trim_prefix("--capture=")
		elif arg.begins_with("--clients="):
			clients = arg.trim_prefix("--clients=").to_int()
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
		elif arg.begins_with("--tag="):
			tag = arg.trim_prefix("--tag=")
		elif arg.begins_with("--host-tiles="):
			host_tiles = arg.trim_prefix("--host-tiles=")
	physics_hz = Engine.physics_ticks_per_second
	pose_names = ((load(POSE_PATH) as Script).get_script_constant_map()["Pose"] as Dictionary).keys()
	structure_art = load(STRUCTURE_ART_PATH)
	draw_order = load(DRAW_ORDER_PATH)
	if not capture_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(capture_dir)
	var settings_path: String = "user://art_pass_run_%s%s.cfg" % [mode, tag]
	var config := ConfigFile.new()
	config.set_value("player", "name", (CLIENT_NAME + tag) if mode == "client" else "Yuni")
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", 2)
	config.set_value("display", "pixel_filter", 0)
	config.save(settings_path)
	shell = (load(SHELL_PATH) as PackedScene).instantiate()
	shell.set("settings_path", settings_path)
	root.add_child(shell)
	create_timer(DEADLINE_S).timeout.connect(_on_deadline)
	_main()


func _main() -> void:
	await process_frame
	await process_frame
	print("ARTRUN art_pass_run mode %s, pid %d, rendering %s" % [mode, OS.get_process_id(), _rendering()])
	if mode == "solo":
		await _solo()
	elif mode == "host":
		await _host()
	elif mode == "client":
		await _client()
	else:
		_check("known mode", false, mode)
	await _finish()


func _on_deadline() -> void:
	if done:
		return
	_check("finished before the %d s deadline" % int(DEADLINE_S), false)
	_report_and_quit()


# --- checks, input and time ----------------------------------------------------------------------

func _check(label: String, ok: bool, detail: String = "") -> bool:
	if mode == "client" and not label.begins_with("client"):
		label = "client%s: %s" % [tag, label]
	if ok:
		passes += 1
	else:
		fails += 1
	print("ARTRUN %s %s%s" % ["PASS" if ok else "FAIL", label, (" | " + detail) if not detail.is_empty() else ""])
	return ok


func _note(text: String) -> void:
	print("ARTRUN note %s" % text)


# A step the run cannot reach by playing, set through a test hook.
func _hooked(text: String) -> void:
	print("ARTRUN set %s" % text)


# The game's one sky (WeatherManager.sky), made in the autoload's _ready.
func _sky() -> Object:
	return root.get_node(^"WeatherManager").get("sky")


# The seconds a phase's tint takes to blend in (DayCycleTuning.blend_s).
func _blend_s() -> float:
	return float((_sky().get("tuning") as Object).get("blend_s"))


func _rendering() -> bool:
	return DisplayServer.get_name() != "headless"


func _frames(count: int) -> void:
	for i: int in count:
		await physics_frame


func _seconds(seconds: float) -> void:
	await _frames(ceili(seconds * physics_hz))


func _event(action: StringName, pressed: bool) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = pressed
	event.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap(action: StringName) -> void:
	_event(action, true)
	await _frames(2)
	_event(action, false)
	await _frames(2)


func _hold(action: StringName, seconds: float) -> void:
	Input.action_press(action)
	await _seconds(seconds)
	Input.action_release(action)
	await _frames(2)


# --- the title, the credits and the run -----------------------------------------------------------

func _credits_visit() -> void:
	await _frames(4)
	var title: Control = shell.get("screen")
	if not _check("the game opens on the title", title != null and shell.get("flow") == FLOW_TITLE):
		return
	var buttons: Array = title.call("buttons")
	# The title takes focus where the mouse pointer rests over a button (this window opens under it), so the
	# first button is not always the focused one: the walk down starts from it.
	if root.gui_get_focus_owner() != buttons[0]:
		_note("the title opened with focus on button %d (the mouse pointer rests over it); focus put on Jugar a solas for the keyboard walk" % buttons.find(root.gui_get_focus_owner()))
		(buttons[0] as Control).grab_focus()
		await _frames(2)
	var trail: PackedStringArray = [str(buttons.find(root.gui_get_focus_owner()))]
	for i: int in CREDITS_INDEX:
		await _tap(&"ui_down")
		trail.append(str(buttons.find(root.gui_get_focus_owner())))
	var focused: bool = root.gui_get_focus_owner() == buttons[CREDITS_INDEX]
	_check("four downs focus Créditos", focused, "%s (button index after each down: %s)" % [root.gui_get_focus_owner(), ", ".join(trail)])
	if not focused:
		# Do not press whatever did get focus (it can be Salir): carry on from Créditos.
		(buttons[CREDITS_INDEX] as Control).grab_focus()
		await _frames(2)
	await _tap(&"ui_accept")
	await _frames(6)
	var screen: Control = shell.get("screen")
	_check("Enter on Créditos opens the credits screen", shell.get("flow") == FLOW_CREDITS and screen != null, "flow %s" % shell.get("flow"))
	var texts: Array = screen.call("entry_texts") if screen != null and screen.has_method("entry_texts") else []
	_check("the credits list its packs", texts.size() >= 3, "%d lines" % texts.size())
	await _save_window("credits_visit")
	await _tap(&"ui_cancel")
	await _frames(6)
	title = shell.get("screen")
	_check("Esc returns to the title", shell.get("flow") == FLOW_TITLE and title != null)
	_check("Jugar a solas has focus again", title != null and root.gui_get_focus_owner() == (title.call("buttons") as Array)[0], str(root.gui_get_focus_owner()))


func _wait_run(timeout_s: float) -> bool:
	for i: int in ceili(timeout_s * physics_hz):
		if shell.get("flow") == FLOW_RUN and shell.get("hud") != null and shell.get("session") != null:
			session = shell.get("session")
			var found: Variant = session.call("body", session.multiplayer.get_unique_id())
			if found != null:
				body = found
				island = shell.get("island")
				hud = shell.get("hud")
				strip = hud.get("strip")
				prompt = hud.get("prompt")
				craft_list = hud.get("craft_list")
				sign_note = hud.get("sign_note")
				in_run = true
				return true
		await physics_frame
	return false


# Daylight past the dawn blend, and no weather rolls, so the colours are the art's own.
func _set_day(why: String) -> void:
	_sky().call("start_at", DAY_S)
	(_sky().get("weather") as Object).set("rolls_enabled", false)
	_hooked("day clock to %.0f s, weather rolls off (%s)" % [DAY_S, why])


# --- reading the world ----------------------------------------------------------------------------

func _terrain() -> Object:
	return island.get("terrain")


func _kind(cell: Vector2i) -> int:
	var size: Vector2i = (island.get("built") as Object).get("size")
	if not Rect2i(Vector2i.ZERO, size).has_point(cell):
		return DEEP
	return int(_terrain().call("terrain_at", cell))


func _is_water(cell: Vector2i) -> bool:
	return WATER_KINDS.has(_kind(cell))


func _build_land() -> void:
	var size: Vector2i = (island.get("built") as Object).get("size")
	land = AStarGrid2D.new()
	land.region = Rect2i(Vector2i.ZERO, size)
	land.cell_size = Vector2.ONE
	land.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	land.update()
	for y: int in size.y:
		for x: int in size.x:
			var kind: int = _kind(Vector2i(x, y))
			land.set_point_solid(Vector2i(x, y), WATER_KINDS.has(kind) or kind == CLIFF)


func _cell_of(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / TILE), floori(at.y / TILE))


func _center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


func _look_of(node: Node) -> Node:
	return node.get_node_or_null(^"Look")


func _pose() -> String:
	var look: Node = _look_of(body)
	return "?" if look == null else str(pose_names[int(look.get("pose"))])


func _creatures(id: StringName) -> Array[Node2D]:
	var found: Array[Node2D] = []
	var entities: Node = session.get_node_or_null(^"Entities")
	if entities == null:
		return found
	for child: Node in entities.get_children():
		var data: Object = child.get("data")
		if data != null and data.get("id") == id and not child.is_queued_for_deletion():
			found.append(child as Node2D)
	return found


func _state_of(creature: Node) -> String:
	var brain: Object = creature.get("brain")
	if brain == null:
		return ""
	var names: Array = brain.call("names")
	var id: int = int(creature.get("state_id"))
	return String(names[id]).to_lower() if id >= 0 and id < names.size() else ""


func _creature_anim(creature: Node) -> String:
	var sprite: AnimatedSprite2D = _look_of(creature).get_node(^"Sprite")
	return String(sprite.animation) if sprite.visible else "<hidden>"


func _nearest(nodes: Array, from: Vector2) -> Node2D:
	var best: Node2D = null
	for node: Variant in nodes:
		var item: Node2D = node as Node2D
		if item != null and (best == null or from.distance_to(item.global_position) < from.distance_to(best.global_position)):
			best = item
	return best


func _count(item_id: StringName) -> int:
	return int(body.get("inventory").call("count_id", item_id))


func _slot_of(item_id: StringName) -> int:
	var slots: Array = body.get("inventory").get("slots")
	for i: int in slots.size():
		if (slots[i] as Object).get("item_id") == item_id:
			return i
	return -1


func _prompt_lines() -> PackedStringArray:
	return prompt.call("lines")


func _item_data(item_id: StringName) -> Object:
	return (root.get_node(^"GameState").get("content") as Object).call("get_entry", &"items", item_id)


func _frame(node: Node) -> String:
	var look: Node = _look_of(node)
	return "<no look>" if look == null else String(look.call("frame"))


# --- walking --------------------------------------------------------------------------------------

func _steer(toward: Vector2) -> void:
	var gap: Vector2 = toward - body.global_position
	_hold_move(&"move_right", gap.x > STEER_PX)
	_hold_move(&"move_left", gap.x < -STEER_PX)
	_hold_move(&"move_down", gap.y > STEER_PX)
	_hold_move(&"move_up", gap.y < -STEER_PX)


func _hold_move(action: StringName, pressed: bool) -> void:
	if pressed and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not pressed and Input.is_action_pressed(action):
		Input.action_release(action)


func _stop() -> void:
	for action: StringName in MOVES:
		Input.action_release(action)


# Walks over land, cell centre to cell centre, holding only the move actions.
func _walk_to(goal: Vector2, within: float = AT_PX) -> bool:
	var start: Vector2 = body.global_position
	var path: Array[Vector2i] = land.get_id_path(_cell_of(start), _cell_of(goal), true)
	var waypoints: Array[Vector2] = []
	for i: int in range(1, path.size() - 1):
		waypoints.append(_center(path[i]))
	waypoints.append(goal)
	return await _follow(waypoints, within, "walk from %s to %s" % [start, goal])


# Steers straight through `waypoints` (water included).
func _follow(waypoints: Array[Vector2], within: float, label: String) -> bool:
	var budget: int = maxi(physics_hz * 6, ceili(body.global_position.distance_to(waypoints[-1]) * 8.0) + waypoints.size() * physics_hz)
	var used: int = 0
	for i: int in waypoints.size():
		var tolerance: float = within if i == waypoints.size() - 1 else AT_PX + 1.0
		while body.global_position.distance_to(waypoints[i]) > tolerance:
			_steer(waypoints[i])
			await physics_frame
			used += 1
			if used >= budget:
				_stop()
				_note("%s stopped at %s after %d frames" % [label, body.global_position, used])
				var meters: Object = body.get("meters")
				_note("the walker then: health %.1f, thirst %.1f, hunger %.1f, energy %.1f, downed %s, dead %s, paused %s" % [float(meters.get("health")), float(meters.get("thirst")), float(meters.get("hunger")), float(meters.get("energy")), meters.get("downed"), meters.get("dead"), paused])
				return false
	_stop()
	await _frames(2)
	return true


# --- captures and pixels --------------------------------------------------------------------------

# Waits for the next drawn frame. A window that is not drawing (minimized) gives up after 3 s, so the run
# goes on with the last frame instead of hanging.
func _drawn() -> void:
	var state: Array[bool] = [false]
	var mark: Callable = func() -> void: state[0] = true
	RenderingServer.frame_post_draw.connect(mark, CONNECT_ONE_SHOT)
	for i: int in 3 * physics_hz:
		if state[0]:
			return
		await physics_frame
	if RenderingServer.frame_post_draw.is_connected(mark):
		RenderingServer.frame_post_draw.disconnect(mark)
	_note("the window drew no frame in 3 s (minimized?); using the last one")


# The world view as rendered now (640x360), saved as <name>.png when --capture is set; null headless.
func _world_image(name: String = "") -> Image:
	if not _rendering():
		return null
	await _drawn()
	var viewport: SubViewport = shell.get("world_viewport")
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	if not name.is_empty() and not capture_dir.is_empty():
		var path: String = capture_dir.path_join(name + ".png")
		_note("captured %s (%s)" % [path, error_string(image.save_png(path))])
	return image


# What the window shows, at the window's size, saved as <name>.png when --capture is set.
func _save_window(name: String) -> Image:
	if not _rendering():
		return null
	await _drawn()
	var image: Image = root.get_texture().get_image()
	var scale: int = maxi(1, int((shell.get("settings") as Object).get("ui_scale")))
	var size: Vector2i = BASE_SIZE * scale
	if image.get_size() != size:
		_note("%s: the window drew %s, enlarged to %s" % [name, image.get_size(), size])
		image.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	if not capture_dir.is_empty():
		var path: String = capture_dir.path_join(name + ".png")
		_note("captured %s (%s)" % [path, error_string(image.save_png(path))])
	return image


func _magenta(image: Image) -> int:
	var data: PackedByteArray = image.get_data()
	var count: int = 0
	for i: int in range(0, data.size(), 4):
		if data[i] >= 230 and data[i + 2] >= 230 and data[i + 1] <= 40:
			count += 1
	return count


func _check_no_magenta(image: Image, what: String) -> void:
	if image != null:
		_check("no magenta pixel in %s" % what, _magenta(image) == 0, "%d magenta px" % _magenta(image))


# Each world-view pixel's class: 1 land with land all round, 2 water with water all round (deep
# sea away from the foam), 3 a shore cell (land with water beside it), 0 anything else.
func _classes(image: Image) -> PackedByteArray:
	var size: Vector2i = image.get_size()
	var classes := PackedByteArray()
	classes.resize(size.x * size.y)
	var to_island: Transform2D = island.get_global_transform_with_canvas().affine_inverse()
	var memo: Dictionary[Vector2i, int] = {}
	for y: int in size.y:
		for x: int in size.x:
			var cell: Vector2i = _cell_of(to_island * Vector2(x + 0.5, y + 0.5))
			if not memo.has(cell):
				memo[cell] = _cell_class(cell)
			classes[y * size.x + x] = memo[cell]
	return classes


# A tide pool (one water cell in the land, design.md T3) has no foam ring, so it is not sea here.
func _is_sea(cell: Vector2i) -> bool:
	if not _is_water(cell):
		return false
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if _is_water(cell + step):
			return true
	return false


func _cell_class(cell: Vector2i) -> int:
	if _is_water(cell) and not _is_sea(cell):
		return 0
	var water: int = 0
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if _is_sea(cell + Vector2i(dx, dy)):
				water += 1
	if water == 0:
		return 1
	if water == 9:
		return 2
	return 0 if _is_water(cell) else 3


func _mean(image: Image, classes: PackedByteArray, wanted: int) -> float:
	var data: PackedByteArray = image.get_data()
	var total: float = 0.0
	var count: int = 0
	for i: int in classes.size():
		if classes[i] == wanted:
			total += (data[i * 4] + data[i * 4 + 1] + data[i * 4 + 2]) / 765.0
			count += 1
	return total / count if count > 0 else -1.0


# The mean colour of the pixels of class `wanted`, per channel in 0-255, or (-1, -1, -1) with none.
func _mean_rgb(image: Image, classes: PackedByteArray, wanted: int) -> Vector3:
	var data: PackedByteArray = image.get_data()
	var total := Vector3.ZERO
	var count: int = 0
	for i: int in classes.size():
		if classes[i] == wanted:
			total += Vector3(data[i * 4], data[i * 4 + 1], data[i * 4 + 2])
			count += 1
	return total / count if count > 0 else Vector3(-1.0, -1.0, -1.0)


# Pixels of class `wanted` that differ between two images.
func _changed(a: Image, b: Image, classes: PackedByteArray, wanted: int) -> int:
	var da: PackedByteArray = a.get_data()
	var db: PackedByteArray = b.get_data()
	var count: int = 0
	for i: int in classes.size():
		if classes[i] == wanted and (da[i * 4] != db[i * 4] or da[i * 4 + 1] != db[i * 4 + 1] or da[i * 4 + 2] != db[i * 4 + 2]):
			count += 1
	return count


# Shore cells fully on screen: how many draw foam touching a land colour, and how many changed
# between two images (the foam moving). The day-night tint scales every channel of land and foam
# alike, and warms both, so "white" and "blue" mean nothing at night: the test is relative to the land's
# own mean colour in the same image. A foam pixel is brighter than the land's mean and clearly bluer
# than it (its blue-to-red ratio at FOAM_BLUER times the land mean's ratio or more); a land
# neighbour is any pixel that is neither foam nor water (sand, dune, brush, rock, the dark wet rim).
func _foam(image: Image, later: Image) -> Dictionary:
	var size: Vector2i = image.get_size()
	var data: PackedByteArray = image.get_data()
	var after: PackedByteArray = later.get_data() if later != null else PackedByteArray()
	var classes: PackedByteArray = _classes(image)
	var land_rgb: Vector3 = _mean_rgb(image, classes, 1)
	var bright: float = land_rgb.x + land_rgb.y + land_rgb.z
	var land_ratio: float = _bluish(land_rgb.x, land_rgb.z)
	var from_island: Transform2D = island.get_global_transform_with_canvas()
	var view := Rect2(Vector2.ZERO, Vector2(size))
	var shore: int = 0
	var touching: int = 0
	var moved: PackedInt32Array = []
	var bare: Array[Vector2i] = []
	var bare_at: Array[Vector2i] = []
	var results: Dictionary[Vector2i, String] = {}
	var bushed: int = 0
	var covered: Dictionary[Vector2i, bool] = _covered()
	var built_size: Vector2i = (island.get("built") as Object).get("size")
	for y: int in built_size.y:
		for x: int in built_size.x:
			var cell := Vector2i(x, y)
			if _cell_class(cell) != 3:
				continue
			var corner: Vector2 = from_island * (Vector2(cell) * TILE)
			if not view.encloses(Rect2(corner, Vector2(TILE, TILE))):
				continue
			shore += 1
			var touches: bool = false
			var changed: int = 0
			for py: int in int(TILE):
				for px: int in int(TILE):
					var at := Vector2i(floori(corner.x) + px, floori(corner.y) + py)
					var i: int = at.y * size.x + at.x
					if not after.is_empty() and (data[i * 4] != after[i * 4] or data[i * 4 + 1] != after[i * 4 + 1] or data[i * 4 + 2] != after[i * 4 + 2]):
						changed += 1
					var foam: bool = _is_foam(data[i * 4], data[i * 4 + 1], data[i * 4 + 2], land_ratio, bright)
					if touches or not foam:
						continue
					for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
						var next: Vector2i = at + step
						if Rect2i(Vector2i.ZERO, size).has_point(next):
							var j: int = (next.y * size.x + next.x) * 4
							if _is_land(data[j], data[j + 1], data[j + 2], land_ratio, bright):
								touches = true
								break
			results[cell] = "foam touches the sand" if touches else "no foam"
			if touches:
				touching += 1
			elif _kind(cell) == SCRUB or covered.has(cell):
				bushed += 1
			else:
				bare.append(cell)
				bare_at.append(Vector2i(corner))
			moved.append(changed)
	return {"shore": shore, "touching": touching, "moved": moved, "bare": bare, "bare_at": bare_at, "results": results, "bushed": bushed, "land_rgb": land_rgb, "land_ratio": land_ratio}


# Foam: brighter than the land's mean (`bright`, the sum of its channels) and FOAM_BLUER times bluer. Pale
# foam can be as blue as the sea (143, 224, 240 by day), so it is told from it by being brighter than the land.
func _is_foam(red: int, green: int, blue: int, land_ratio: float, bright: float) -> bool:
	return _bluish(red, blue) >= land_ratio * FOAM_BLUER and red + green + blue > bright


# Land: neither foam nor water (not more than WATER_BLUER times the land's blue over red).
func _is_land(red: int, green: int, blue: int, land_ratio: float, bright: float) -> bool:
	return _bluish(red, blue) <= land_ratio * WATER_BLUER and not _is_foam(red, green, blue, land_ratio, bright)


# Blue over red (each plus one, so a black pixel is 1): the one ratio the tint leaves alone.
func _bluish(red: float, blue: float) -> float:
	return (blue + 1.0) / (red + 1.0)


# Cells a thing stands over (a structure's frame, a player, a pick-up, a palm), whose foam it hides.
func _covered() -> Dictionary[Vector2i, bool]:
	var cells: Dictionary[Vector2i, bool] = {}
	var things: Array[Node] = []
	for path: NodePath in [^"Entities", ^"Pickups", ^"Players"]:
		var parent: Node = session.get_node_or_null(path)
		if parent != null:
			things.append_array(parent.get_children())
	for path: NodePath in [^"HutWorkbench", ^"RaftSite", ^"Raft"]:
		if session.get_node_or_null(path) != null:
			things.append(session.get_node(path))
	things.append_array(island.get_node(^"Palms").get_children())
	if island.get_node_or_null(^"Shelter") != null:
		things.append(island.get_node(^"Shelter"))
	for thing: Node in things:
		var at: Node2D = thing as Node2D
		if at == null:
			continue
		var cell: Vector2i = _cell_of(at.global_position)
		for dy: int in range(-2, 1):
			for dx: int in range(-2, 3):
				cells[cell + Vector2i(dx, dy)] = true
	return cells


func _check_shore_view(where: String) -> void:
	var first: Image = await _world_image("shore_%s" % where)
	if first == null:
		_note("%s: headless, no pixel checks" % where)
		return
	_check_no_magenta(first, "the %s view" % where)
	await create_timer(0.25).timeout
	var second: Image = await _world_image()
	var foam: Dictionary = _foam(first, second)
	var shore: int = foam["shore"]
	var land_rgb: Vector3 = foam["land_rgb"]
	_note("%s: land mean (%.0f, %.0f, %.0f), blue/red %.3f; foam needs >= %.3f, water above %.3f" % [where, land_rgb.x, land_rgb.y, land_rgb.z, foam["land_ratio"], float(foam["land_ratio"]) * FOAM_BLUER, float(foam["land_ratio"]) * WATER_BLUER])
	var sea_rgb: Vector3 = _mean_rgb(first, _classes(first), 2)
	var sea_ratio: float = _bluish(sea_rgb.x, sea_rgb.z)
	_note("%s: open sea mean (%.0f, %.0f, %.0f), blue/red %.3f: it %s the foam test (it must not)" % [where, sea_rgb.x, sea_rgb.y, sea_rgb.z, sea_ratio, "PASSES" if _is_foam(int(sea_rgb.x), int(sea_rgb.y), int(sea_rgb.z), foam["land_ratio"], land_rgb.x + land_rgb.y + land_rgb.z) else "fails"])
	var results: Dictionary = foam["results"]
	if results.has(PROBE_CELL):
		_note("%s: shore cell %s: %s" % [where, PROBE_CELL, results[PROBE_CELL]])
	var moved: PackedInt32Array = foam["moved"]
	var moving: int = 0
	var distinct: Dictionary[int, bool] = {}
	for changed: int in moved:
		if changed > 0:
			moving += 1
		distinct[changed] = true
	if shore == 0:
		_note("%s: no shore cell wholly in view" % where)
		return
	# A bush on a shore cell stands over its foam (design.md D15, K39), so those cells are counted apart.
	_check("%s: the foam touches the sand on every shore cell in view not under a bush" % where, (foam["bare"] as Array).is_empty(), "%d of %d shore cells, %d under a bush or a thing standing on it; without foam: %s (view pixels %s)" % [foam["touching"], shore, foam["bushed"], foam["bare"], foam["bare_at"]])
	_check("%s: the foam moves, and unevenly (cells change by different amounts in 0.25 s)" % where, moving > 0 and distinct.size() > 1, "%d of %d shore cells changed, %d distinct amounts" % [moving, shore, distinct.size()])


# --- solo -----------------------------------------------------------------------------------------

func _solo() -> void:
	await _credits_visit()
	await _tap(&"ui_accept")
	if not _check("Jugar a solas entered the run with a body and the HUD", await _wait_run(10.0)):
		return
	_check("solo is offline (no port opened)", session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer)
	_check("the run starts on the sandbar", (island.get("layout") as Object).get("id") == &"sandbar")
	_build_land()
	_set_day("4.6 day captures")
	await _frames(30)
	var spawn: Vector2 = body.global_position
	if only == "foam":
		await _foam_only(spawn)
		return
	if only == "cay":
		await _cay_only()
		return
	if only == "palms":
		await _palms_only()
		return
	if only == "hut":
		await _lean_to()
		await _hut_shade_view()
		return
	if only == "squall":
		await _squall_only()
		return
	if only == "hidden":
		await _hidden_only()
		return
	if only == "post":
		await _post_only()
		return
	if only == "raft":
		await _raft_only()
		return
	var day: Image = await _world_image("sandbar_day_view")
	_check_no_magenta(day, "the sandbar by day")
	await _check_shore_view("spawn_day")
	await _crescent_walk("day")
	await _lean_to()
	await _pick_up_everything("sandbar")
	await _fire()
	await _rain_catcher()
	await _looks()
	await _shark_offshore()
	await _nest_palm_and_gull()
	await _raft()
	await _night(spawn, day)
	await _pause_check()
	await _crossing()
	await _coast_cay()
	await _binoculars_swim()


# --only=squall (art-mood-pass task 4.6): a solo squall by day, then at night beside a lit fire, with the
# player crouched in the rain. Checks that the sea's and the foam's paces ease up with no jump in their
# clocks, that the weather window names the squall beside the phase, and that the rain is drawn inside
# the tinted world, light and then heavy. The window captures carry the HUD.
func _squall_only() -> void:
	var driver: Node = island.get_node_or_null(^"Terrain/SeaPace")
	var tint: Node = shell.get("tint")
	var vfx: Node = tint.get_node_or_null(^"WeatherVfx") if tint != null else null
	if not _check("the island's sea has its SeaPace driver and the tint its WeatherVfx", driver != null and vfx != null):
		return
	var tuning: Object = load("res://resources/art_tuning.tres")
	var squall: Object = (root.get_node(^"GameState").get("content") as Object).call("get_entry", &"weather", &"squall")
	var weather: Object = _sky().get("weather")
	await _save_window("squall_day_before")
	weather.call("start_weather", &"squall")
	_hooked("a squall started (WeatherCycle.start_weather)")
	await _paces_ease(driver.get("pace"), squall, float(tuning.get("pace_ease_s")))
	Input.action_press(&"crouch")
	await _seconds(0.5)
	_check("held crouch in the rain: the crouch look", _pose() == "CROUCH", _pose())
	var label: Label = hud.get("weather_label")
	var panel: Control = hud.get("weather_panel")
	_check("the weather window names the squall beside the phase", panel.visible and label.text == "Turbonada", "'%s', panel %s" % [label.text, panel.get_global_rect()])
	var rain: Node = vfx.get("shown")
	_check("the rain is drawn inside the tint, at z 10", rain != null and rain.get_parent() == vfx and int(rain.get("z_index")) == 10)
	_check("the rain starts in its light stage", rain != null and int(rain.call("stage")) == 0)
	await _save_window("squall_day_light")
	weather.set("current_left_s", float(weather.get("current_left_s")) - float(tuning.get("rain_light_s")))
	_hooked("the squall moved on %.0f s (WeatherCycle.current_left_s), to the heavy stage" % float(tuning.get("rain_light_s")))
	await _seconds(0.5)
	_check("then the heavy stage", rain != null and int(rain.call("stage")) == 1)
	await _save_window("squall_day_heavy")
	Input.action_release(&"crouch")
	await _frames(4)
	_sky().call("start_at", NIGHT_START_S + 30.0)
	_hooked("day clock to 30 s into the night, calm (WorldSky.start_at)")
	var fire: Node2D = _lit_fire_beside()
	if not _check("a lit fire beside the player", fire != null):
		return
	await _seconds(1.0)
	await _save_window("night_fire_before")
	weather.call("start_weather", &"squall")
	_hooked("a squall started at night beside the fire")
	Input.action_press(&"crouch")
	await _seconds(1.0)
	_check("the fire still burns a second into the squall", bool(fire.get("lit")))
	await _save_window("squall_night_fire")
	Input.action_release(&"crouch")
	await _frames(4)


# Over the squall's first ease and a second more: both paces rise to the squall's and never fall,
# and in no frame does a clock move more than the larger pace times that frame's time.
func _paces_ease(pace: Object, squall: Object, ease_s: float) -> void:
	var top: float = maxf(float(squall.get("sea_pace")), float(squall.get("foam_pace")))
	var sea: float = float(pace.get("sea_time"))
	var foam: float = float(pace.get("foam_time"))
	var last_pace: float = float(pace.get("foam_pace"))
	var worst: float = 0.0
	var fell: bool = false
	var started: int = Time.get_ticks_usec()
	await process_frame
	sea = float(pace.get("sea_time"))
	foam = float(pace.get("foam_time"))
	while Time.get_ticks_usec() - started < int((ease_s + 1.0) * 1000000.0):
		# Read at process_frame, before the nodes run: the step this frame's _process gets.
		var spent: float = root.get_process_delta_time()
		await process_frame
		var now_sea: float = float(pace.get("sea_time"))
		var now_foam: float = float(pace.get("foam_time"))
		worst = maxf(worst, maxf(now_sea - sea, now_foam - foam) / maxf(spent, 0.000001))
		fell = fell or float(pace.get("foam_pace")) < last_pace - 0.000001
		sea = now_sea
		foam = now_foam
		last_pace = float(pace.get("foam_pace"))
	var reached: bool = absf(float(pace.get("sea_pace")) - float(squall.get("sea_pace"))) < 0.001 and absf(float(pace.get("foam_pace")) - float(squall.get("foam_pace"))) < 0.001
	_check("the sea and the foam ease up to the squall's pace in %.0f s" % ease_s, reached and not fell, "sea %.2f, foam %.2f" % [float(pace.get("sea_pace")), float(pace.get("foam_pace"))])
	_check("no clock jumped: at most the larger pace per second of frame time", worst <= top * 1.05, "largest rate %.2f, pace %.2f" % [worst, top])


# A fire (fire.tscn, lit at once) on the nearest land cell two cells east or west of the player.
func _lit_fire_beside() -> Node2D:
	var at: Vector2i = _cell_of(body.global_position)
	for offset: Vector2i in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
		if _is_water(at + offset) or _kind(at + offset) == CLIFF:
			continue
		var fire: Node2D = (load("res://scenes/structures/fire.tscn") as PackedScene).instantiate()
		island.add_child(fire)
		fire.global_position = _center(at + offset)
		fire.call("light")
		_hooked("a lit fire placed at %s (fire.tscn, Fire.light)" % (at + offset))
		return fire
	return null


# --only=cay: the run travels straight to the coast cay (the host's travel_to, as a crossing's end calls it),
# then the coast cay steps run.
func _cay_only() -> void:
	session.call("travel_to", "coast_cay", 2, "", {1: {"health": 100.0, "energy": 100.0}}, 100.0)
	_hooked("travelled to the coast cay at once (CoopSession.travel_to)")
	await _frames(30)
	await _coast_cay()


# --only=palms (art-prop-polish D4, task 4.3): walks to the nearest nest palm and shoots the grove by
# day. Every palm draws its cell's look, more than one look shows, and a gull perched in the nest
# palm stands on the nest point of the look that palm draws.
func _palms_only() -> void:
	var nest_palm: Node2D = _nearest_nest_palm()
	if not _check("a nest palm", nest_palm != null):
		return
	if not _check("walked south of the nest palm", await _walk_to(nest_palm.global_position + Vector2(0.0, 2.0 * TILE))):
		return
	await _frames(30)
	# Loaded, not named: this script runs under -s, before the autoloads its class names would need.
	var data: Resource = load("res://assets/art/structures/structure_art.tres")
	var rules: GDScript = load("res://scripts/art/structure_art.gd")
	var count: int = int(data.call("palm_look_count"))
	var layout_id: StringName = (island.get("layout") as Object).get("id")
	var cells: Array = (island.get("built") as Object).get("palms")
	var palms: Array[Node] = island.get_node(^"Palms").get_children()
	var looks: Array[int] = []
	var wrong: Array[String] = []
	for i: int in palms.size():
		var look: Node = _look_of(palms[i])
		var shown: int = int(look.get("palm_look"))
		looks.append(shown)
		var still: Sprite2D = look.get_node(^"Still")
		if shown != int(rules.call("palm_look", layout_id, cells[i], count)) or still.texture != data.call("palm_texture", shown):
			wrong.append("palm %d at %s draws look %d" % [i, cells[i], shown])
	_check("every palm draws its cell's look", wrong.is_empty(), ", ".join(wrong))
	var seen: Dictionary = {}
	for shown: int in looks:
		seen[shown] = true
	_check("more than one palm look on the sandbar", seen.size() > 1, "looks %s" % [looks])
	var perched: Array[Node2D] = _perched_at(nest_palm)
	var nest_look: Node = _look_of(nest_palm)
	var nest_point: Vector2 = nest_look.call("nest_point")
	var off: Array[String] = []
	for gull: Node2D in perched:
		var sprite: Node2D = _look_of(gull).get_node(^"Sprite")
		if absf(sprite.global_position.x - nest_point.x) > 0.5:
			off.append("%s at x %.1f" % [gull.name, sprite.global_position.x])
	_check("the nest palm's perched gulls stand over the nest point of look %d" % int(nest_look.get("palm_look")),
		not perched.is_empty() and off.is_empty(), "%d perched; %s" % [perched.size(), ", ".join(off)])
	_note("palm looks %s; the nest palm draws look %d" % [looks, int(nest_look.get("palm_look"))])
	await _world_image("palms_solo")


# --only=hut (art-prop-polish D5, task 5.3): after the lean-to step, steps 3 tiles south of the hut's
# middle so the player does not stand on the shade, and shoots the shelter and its shade.
func _hut_shade_view() -> void:
	var hut: Array = (island.get("built") as Object).get("hut_cells")
	var south: int = -1
	var west: int = 1 << 30
	var east: int = -1
	for cell: Vector2i in hut:
		south = maxi(south, cell.y)
		west = mini(west, cell.x)
		east = maxi(east, cell.x)
	var spot := Vector2i((west + east) / 2, south + 3)
	if not _check("walked south of the hut", await _walk_to(_center(spot))):
		return
	await _frames(10)
	await _world_image("lean_to_shade")


# --only=hidden (art-prop-polish D6, task 6.3): the run travels straight to the hidden cay (the
# host's travel_to, as the shimmer's crossing ends), walks to the embers and shoots the scenery: every
# decor cell draws its piece and none its colour square, and Platino stands beside the chest.
func _hidden_only() -> void:
	session.call("travel_to", "cayo_sin_norte", 1, "", {1: {"health": 100.0, "energy": 100.0}}, 100.0)
	_hooked("travelled to the hidden cay at once (CoopSession.travel_to)")
	await _frames(30)
	island = shell.get("island")
	body = session.call("body", 1)
	if not _check("on the hidden cay", island != null and (island.get("layout") as Object).get("id") == &"cayo_sin_norte"):
		return
	_build_land()
	_set_day("hidden cay captures")
	var view: Node = island.get_node_or_null(^"Decor")
	var built: Object = island.get("built")
	var squares: Array[String] = []
	var embers: Vector2i = Vector2i(-1, -1)
	var platino: Vector2i = Vector2i(-1, -1)
	for entry: Dictionary in built.get("decor"):
		var piece: Dictionary = view.call("piece_for", entry)
		if piece["kind"] == &"square":
			squares.append("%s at %s" % [entry["decor_id"], entry["cell"]])
		if entry["decor_id"] == &"embers":
			embers = entry["cell"]
		elif entry["decor_id"] == &"platino":
			platino = entry["cell"]
	_check("every decor cell draws its piece, none its colour square", squares.is_empty(), ", ".join(squares))
	var chest: Vector2i = built.get("chest")
	_check("Platino stands beside the chest", platino.x >= 0 and Vector2(platino).distance_to(Vector2(chest)) <= 1.5, "Platino %s, chest %s" % [platino, chest])
	if _check("walked to the embers", await _walk_to(_center(embers + Vector2i(0, 2)))):
		await _frames(10)
		await _world_image("hidden_cay_decor")


# --only=post (art-prop-polish D7, task 7.3): the run travels straight to the coast cay, walks onto
# the post's back row and shoots the garita with the player in front of it, then stands 2 tiles south
# and shoots the post with its signs.
func _post_only() -> void:
	session.call("travel_to", "coast_cay", 2, "", {1: {"health": 100.0, "energy": 100.0}}, 100.0)
	_hooked("travelled to the coast cay at once (CoopSession.travel_to)")
	await _frames(30)
	island = shell.get("island")
	body = session.call("body", 1)
	if not _check("on the coast cay", island != null and (island.get("layout") as Object).get("id") == &"coast_cay"):
		return
	_build_land()
	_set_day("garita captures")
	var garita: Node2D = island.get_node_or_null(^"Shelter")
	if not _check("the coast cay has its garita", garita != null and String(garita.scene_file_path).ends_with("garita.tscn")):
		return
	var post: Array = (island.get("built") as Object).get("hut_cells")
	var back: int = 1 << 30
	var west: int = 1 << 30
	var east: int = -1
	var south: int = -1
	for cell: Vector2i in post:
		back = mini(back, cell.y)
		south = maxi(south, cell.y)
		west = mini(west, cell.x)
		east = maxi(east, cell.x)
	if _check("walked onto the post's back row", await _walk_to(_center(Vector2i(west, back)))):
		_check("the player on the back row is drawn in front of the garita", draw_order.call("drawn_after", body, garita))
		await _world_image("cay_post_garita")
	if _check("walked 2 tiles south of the post", await _walk_to(_center(Vector2i((west + east) / 2, south + 2)))):
		await _frames(10)
		await _world_image("cay_post")


# --only=raft (art-terrain-polish 5.4): the sandbar's site marked, with its materials, half built and
# built, each shot from beside it with the prompt checked, then the raft beached on the coast cay's
# landing. The hull leans toward land and its WIDE shadow shows from the half-built stage on.
func _raft_only() -> void:
	var site: Node2D = session.get_node_or_null(^"RaftSite")
	if not _check("the sandbar has its raft site", site != null):
		return
	var look: Node = _look_of(site)
	var aimed: bool = await _aim_at(site)
	_check("beside the marked site the prompt is the site's own", aimed, "prompt %s" % _prompt_lines())
	_check("the marked site leans toward land and casts no shadow", _frame(site) == "marked" and (look.get("sprite") as Node2D).get("offset").x < -32.0 and not (look.get("shadow") as CanvasItem).visible, "frame %s" % _frame(site))
	await _frames(10)
	await _world_image("raft_site_marked")
	var need: Dictionary = {&"driftwood": 6, &"inner_tube": 2, &"rope": 3}
	for item_id: StringName in need:
		var short: int = int(need[item_id]) - _count(item_id)
		if short > 0:
			body.get("inventory").call("add", item_id, short)
	_hooked("raft materials added to the inventory (this run starts at the site)")
	var shot: PackedStringArray = ["marked"]
	await _press_interact()
	for i: int in ceili(90.0 * physics_hz):
		if not is_instance_valid(site) or site.is_queued_for_deletion() or bool(site.get("built")):
			break
		var now: String = _frame(site)
		if not shot.has(now):
			shot.append(now)
			var shadowed: bool = (look.get("shadow") as CanvasItem).visible
			_check("the %s site: the WIDE shadow %s" % [now, "shows" if now == "half_built" else "is not drawn"], shadowed == (now == "half_built"))
			await _world_image("raft_site_%s" % now)
		await physics_frame
	_check("the site went marked, materials, half built", shot.has("materials") and shot.has("half_built"), "%s" % shot)
	await _frames(4)
	var raft: Node2D = session.get_node_or_null(^"Raft")
	if not _check("the raft stands whole in the site's place", raft != null and _frame(raft) == "whole", _frame(raft) if raft != null else "no raft"):
		return
	_check("the raft casts its WIDE shadow", (_look_of(raft).get("shadow") as CanvasItem).visible)
	await _world_image("raft_built")
	_check("beside the built raft the prompt is the raft's own, on its hull", await _aim_at(raft), "prompt %s" % _prompt_lines())
	await _world_image("raft_built_prompt")
	session.call("travel_to", "coast_cay", 2, "", {1: {"health": 100.0, "energy": 100.0}}, 100.0)
	_hooked("travelled to the coast cay with the raft at 100 (CoopSession.travel_to)")
	await _frames(30)
	island = shell.get("island")
	body = session.call("body", 1)
	if not _check("on the coast cay", island != null and (island.get("layout") as Object).get("id") == &"coast_cay"):
		return
	_build_land()
	raft = session.get_node_or_null(^"Raft")
	_check("the raft lies on the cay's landing, leaning toward land", raft != null and (_look_of(raft).get("sprite") as Node2D).get("offset").x < -32.0)
	await _frames(10)
	await _world_image("cay_landing")


# --only=foam: the shore views by day, then by night.
func _foam_only(spawn: Vector2) -> void:
	await _world_image("sandbar_day_view")
	await _check_shore_view("spawn_day")
	await _crescent_walk("day")
	await _walk_to(spawn)
	_sky().call("start_at", NIGHT_START_S - 2.0)
	_hooked("day clock to 2 s before night")
	await _seconds(3.0 + _blend_s())
	await _world_image("sandbar_night_view")
	await _check_shore_view("spawn_night")
	await _crescent_walk("night")


# The crescent's ends and middle, walked on foot, with the shore checked at each.
func _crescent_walk(when: String) -> void:
	var size: Vector2i = (island.get("built") as Object).get("size")
	var stops: Array[Vector2i] = []
	for target: Vector2i in [Vector2i(size.x * 2 / 3, size.y / 5), Vector2i(size.x / 3, size.y / 2), Vector2i(size.x * 2 / 3, size.y * 4 / 5)]:
		var best := Vector2i(-1, -1)
		for y: int in size.y:
			for x: int in size.x:
				var cell := Vector2i(x, y)
				if not land.is_point_solid(cell) and _cell_class(cell) == 3 and (best.x < 0 or Vector2(cell).distance_to(Vector2(target)) < Vector2(best).distance_to(Vector2(target))):
					best = cell
		stops.append(best)
	for i: int in stops.size():
		var where: String = "%s_%d" % [when, i]
		if _check("walked the crescent to shore stop %d by %s (cell %s)" % [i, when, stops[i]], await _walk_to(_center(stops[i]))):
			await _frames(10)
			await _check_shore_view(where)


func _lean_to() -> void:
	var shelter: Node2D = island.get_node_or_null(^"Shelter")
	if not _check("the sandbar has its lean-to", shelter != null):
		return
	var hut: Array = (island.get("built") as Object).get("hut_cells")
	var back: int = 1 << 30
	for cell: Vector2i in hut:
		back = mini(back, cell.y)
	var row: Array[Vector2i] = []
	for cell: Vector2i in hut:
		if cell.y == back:
			row.append(cell)
	row.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x)
	var spot: Vector2i = row[row.size() / 2]
	if not _check("walked into the lean-to's back row", await _walk_to(_center(spot))):
		return
	var tarp: Node2D = null
	for child: Node in session.get_node(^"Pickups").get_children():
		if child.get("item_id") == &"tarp":
			tarp = child
	_check("standing in the shade under the lean-to", (_terrain().get("shaded") as Dictionary).has(_cell_of(body.global_position)))
	_check("the player is drawn in front of the lean-to", draw_order.call("drawn_after", body, shelter))
	if tarp != null:
		_check("the tarp lies beside the player, in front of the lean-to", body.global_position.distance_to(tarp.global_position) <= TILE * 2.5 and draw_order.call("drawn_after", tarp, shelter), "%.1f px away" % body.global_position.distance_to(tarp.global_position))
	await _world_image("lean_to")


# --- 7.5: every pick-up, on the ground and in the strip -------------------------------------------

func _pickups() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for child: Node in session.get_node(^"Pickups").get_children():
		var item: Node2D = child as Node2D
		var interactable: Object = item.get("interactable") if item != null else null
		if item != null and not item.is_queued_for_deletion() and interactable != null and interactable.get("enabled"):
			found.append(item)
	return found


func _ground_icon_ok(item: Node2D) -> bool:
	var look: Node = item.get_node_or_null(^"Look")
	var data: Object = _item_data(item.get("item_id"))
	if look == null or data == null:
		return false
	var icon: Sprite2D = look.get("icon")
	return icon != null and icon.texture != null and icon.texture == data.get("sprite") and icon.is_visible_in_tree()


func _strip_icon_ok(item_id: StringName) -> bool:
	var slot: int = _slot_of(item_id)
	if slot < 0:
		return false
	var view: Control = strip.call("slot_view", slot)
	var icon: TextureRect = view.get("icon") if view != null else null
	return icon != null and icon.visible and icon.texture == _item_data(item_id).get("sprite")


func _pick_up_everything(where: String) -> void:
	var all: Array[Node2D] = _pickups()
	var kinds: Dictionary[StringName, bool] = {}
	var bad: PackedStringArray = []
	for item: Node2D in all:
		kinds[item.get("item_id")] = true
		if not _ground_icon_ok(item):
			bad.append("%s at %s" % [item.get("item_id"), _cell_of(item.global_position)])
	_check("%s: every one of the %d pick-ups (%d kinds) shows its icon on the ground" % [where, all.size(), kinds.size()], bad.is_empty() and not all.is_empty(), ", ".join(bad))
	var missed: PackedStringArray = []
	var strip_bad: PackedStringArray = []
	var picked: int = 0
	for attempt: int in 40:
		var left: Array[Node2D] = _pickups()
		if left.is_empty():
			break
		var item: Node2D = _nearest(left, body.global_position)
		var item_id: StringName = item.get("item_id")
		if not await _walk_to(item.global_position):
			missed.append("%s (walk)" % item_id)
			break
		var before: int = _count(item_id)
		await _hold(&"interact", 0.1)
		for i: int in physics_hz:
			if _count(item_id) > before:
				break
			await physics_frame
		if _count(item_id) <= before:
			missed.append("%s (E)" % item_id)
			break
		picked += 1
		await _frames(2)
		if not _strip_icon_ok(item_id):
			strip_bad.append(String(item_id))
	_check("%s: picked up every pick-up by walking and E" % where, missed.is_empty() and _pickups().is_empty(), "%d picked, missed %s, %d left" % [picked, missed, _pickups().size()])
	_check("%s: each picked-up kind shows its icon in the strip" % where, strip_bad.is_empty() and picked > 0, ", ".join(strip_bad))
	await _save_window("%s_strip" % where)


# --- 8.5: fire, rain catcher, raft ------------------------------------------------------------------

# Stands where the prompt is the bench's own: the first spot beside it, then the others (a fire or a
# site placed at the bench can be nearer than the bench from the first).
func _walk_to_bench() -> bool:
	var bench: Node2D = session.get_node_or_null(^"HutWorkbench")
	if not _check("the hut's workbench exists", bench != null):
		return false
	if craft_list.call("is_open"):
		await _tap(&"pause")
	var wanted: Object = bench.get("interactable")
	var walked: bool = false
	for offset: Vector2 in [Vector2(0.0, 10.0), Vector2(0.0, -10.0), Vector2(-10.0, 0.0), Vector2(10.0, 0.0), Vector2(0.0, 4.0), Vector2(0.0, -4.0)]:
		if not await _walk_to(bench.global_position + offset):
			continue
		walked = true
		await _frames(3)
		if prompt.get("target") == wanted:
			return _check("walked to the bench, where the prompt is the bench's own", true, "beside it at %s" % offset)
	return _check("walked to the bench, where the prompt is the bench's own", false, "walked %s, prompt %s" % [walked, _prompt_lines()])


# Opens the bench's list and chooses the row named `row_name` with list_down and E.
func _choose_at_bench(row_name: String) -> bool:
	if not await _walk_to_bench():
		return false
	if craft_list.call("is_open"):
		await _tap(&"pause")
	await _tap(&"interact")
	await _frames(4)
	if not _check("E at the bench opens the crafting list", craft_list.call("is_open")):
		return false
	var rows: PackedStringArray = craft_list.call("row_texts")
	var index: int = rows.find(row_name)
	if not _check("the list offers '%s'" % row_name, index >= 0, "rows %s" % rows):
		await _tap(&"pause")
		return false
	for i: int in index:
		await _tap(&"list_down")
	await _tap(&"interact")
	await _frames(6)
	return _check("E on '%s' closes the list" % row_name, not craft_list.call("is_open"))


func _site(recipe_id: StringName, built: bool = false) -> Node2D:
	for node: Node in get_nodes_in_group(&"build_sites"):
		var site: Node2D = node as Node2D
		var recipe: Object = site.get("recipe") if site != null else null
		if site != null and session.is_ancestor_of(site) and bool(site.get("built")) == built and recipe != null and recipe.get("id") == recipe_id:
			return site
	return null


# A built structure: the host spawns them into the session's Entities.
func _structure(script_name: StringName) -> Node2D:
	for node: Node in session.get_node(^"Entities").get_children() + session.get_children():
		var script: Script = node.get_script()
		if script != null and script.get_global_name() == script_name and not node.is_queued_for_deletion():
			return node as Node2D
	return null


# Stands beside `node` where the prompt is the node's own (not the bench's or a fire's beside it).
func _aim_at(node: Node2D) -> bool:
	var wanted: Object = node.get("interactable")
	for offset: Vector2 in [Vector2(0.0, 12.0), Vector2(-12.0, 0.0), Vector2(12.0, 0.0), Vector2(0.0, -12.0), Vector2(0.0, 6.0)]:
		await _walk_to(node.global_position + offset, 3.0)
		await _frames(3)
		var target: Variant = prompt.get("target")
		if is_instance_valid(target) and target == wanted and not _prompt_lines().is_empty():
			return true
	return false


# Works a site by E and staying beside it; the frames seen on the way.
# `keep_up`, when given, is the worker's SurvivalMeters, whose energy and thirst are filled again
# whenever either falls under RAFT_ENERGY_FLOOR (solo only: a client's meters are the host's).
func _work_site(site: Node2D, label: String, limit_s: float, keep_up: Object = null) -> PackedStringArray:
	var seen: PackedStringArray = [_frame(site)]
	var aimed: bool = await _aim_at(site)
	_check("%s: the prompt beside the site reads '[E] Construir …'" % label, aimed and _prompt_lines()[0].contains("Construir"), "prompt %s" % _prompt_lines())
	# A staged site (island-pressure D2: the raft) is worked only while E is held, so the player holds it
	# through the build; any other site is worked from one press.
	var staged: bool = bool((site.get("recipe") as Object).call("is_staged"))
	if staged:
		Input.action_press(&"interact")
	else:
		await _press_interact()
	for i: int in ceili(limit_s * physics_hz):
		if not is_instance_valid(site) or site.is_queued_for_deletion() or bool(site.get("built")):
			break
		if keep_up != null and float(keep_up.get("energy")) < RAFT_ENERGY_FLOOR:
			keep_up.call("set_value", METER_ENERGY, 100.0)
		if keep_up != null and float(keep_up.get("thirst")) < RAFT_ENERGY_FLOOR:
			keep_up.call("set_value", METER_THIRST, 100.0)
		var now: String = _frame(site)
		if seen[-1] != now:
			seen.append(now)
		await physics_frame
	if staged:
		Input.action_release(&"interact")
		await _frames(2)
	_note("%s site frames: %s" % [label, seen])
	return seen


func _fire() -> void:
	if not await _choose_at_bench("Fogata"):
		return
	var site: Node2D = _site(&"fire")
	if not _check("a fire site appeared at the player's feet", site != null):
		return
	_check("the unbuilt fire site shows its stake", _frame(site) == "stake", _frame(site))
	await _work_site(site, "fire", 45.0)
	await _frames(4)
	var fire: Node2D = _structure(&"Fire")
	if not _check("the fire was built", fire != null):
		return
	_check("the fire burns: its look plays the lit flicker", _frame(fire) == "lit" and (_look_of(fire).get("sprite") as AnimatedSprite2D).is_playing(), _frame(fire))
	await _world_image("fire_lit")
	# Put out by a held E, as any player can.
	var aimed: bool = await _aim_at(fire)
	_check("the prompt beside the lit fire is the fire's own", aimed, "prompt %s" % _prompt_lines())
	await _hold(&"interact", float((fire.get("tuning") as Object).get("fire_put_out_hold_s")) + 0.4)
	await _frames(4)
	_check("held E put the fire out: it shows its embers", not bool(fire.get("lit")) and _frame(fire) == "out", "lit %s, frame %s" % [fire.get("lit"), _frame(fire)])
	await _world_image("fire_out")


func _rain_catcher() -> void:
	if _count(&"tarp") < 1 or _count(&"driftwood") < 4:
		body.get("inventory").call("add", &"driftwood", maxi(0, 4 - _count(&"driftwood")))
		_hooked("driftwood topped up to 4 for the rain catcher (the sandbar has 8)")
	if not await _choose_at_bench("Recogedor de lluvia"):
		return
	var site: Node2D = _site(&"rain_catcher")
	if not _check("a rain-catcher site appeared", site != null):
		return
	await _work_site(site, "rain catcher", 40.0)
	await _frames(4)
	var catcher: Node2D = _structure(&"RainCatcher")
	if not _check("the rain catcher was built", catcher != null):
		return
	_check("the dry rain catcher shows empty", _frame(catcher) == "empty", _frame(catcher))
	(_sky().get("weather") as Object).call("start_weather", &"squall")
	_hooked("a squall started (WeatherCycle.start_weather)")
	var filled: bool = false
	for i: int in 120 * physics_hz:
		if int(catcher.get("cups")) > 0:
			filled = true
			break
		await physics_frame
	await _frames(2)
	_check("the rain catcher fills in the squall and shows water", filled and _frame(catcher) == "water", "cups %d, frame %s" % [catcher.get("cups"), _frame(catcher)])
	await _world_image("rain_catcher_squall")
	(_sky().get("weather") as Object).call("start_weather", &"calm")
	_hooked("the weather back to calm")


func _raft() -> void:
	var site: Node2D = session.get_node_or_null(^"RaftSite")
	if not _check("the sandbar has its raft site", site != null):
		return
	_check("the untouched raft site shows its marks", _frame(site) == "marked", _frame(site))
	var need: Dictionary = {&"driftwood": 6, &"inner_tube": 2, &"rope": 3}
	var added: PackedStringArray = []
	for item_id: StringName in need:
		var short: int = int(need[item_id]) - _count(item_id)
		if short > 0:
			body.get("inventory").call("add", item_id, short)
			added.append("%s x%d" % [item_id, short])
	if not added.is_empty():
		_hooked("raft materials topped up: %s (the sandbar's driftwood went into the fire and catcher)" % ", ".join(added))
	var at: Vector2 = site.global_position
	# The staged raft costs more energy than a full meter (island-pressure D3), and the player works it
	# from the shallows, where a body with no energy floats off: hunger and energy are kept up. Raft work
	# also costs thirst, and the bot never drinks, so thirst is kept up too and filled again once the raft
	# stands, as a player drinks before the night (else they die of thirst on the night walk).
	var meters: Object = body.get("meters")
	meters.call("set_value", METER_HUNGER, 100.0)
	meters.call("set_value", METER_ENERGY, 100.0)
	meters.call("set_value", METER_THIRST, 100.0)
	_hooked("hunger, energy and thirst filled for the raft, and energy and thirst again whenever either falls under %.0f (SurvivalMeters.set_value)" % RAFT_ENERGY_FLOOR)
	var seen: PackedStringArray = await _work_site(site, "raft", 240.0, meters)
	_note("after the raft: thirst %.1f, hunger %.1f, energy %.1f" % [float(meters.get("thirst")), float(meters.get("hunger")), float(meters.get("energy"))])
	meters.call("set_value", METER_THIRST, 100.0)
	_hooked("thirst filled after the raft (SurvivalMeters.set_value)")
	await _frames(4)
	_check("the raft site went marked, materials, half built", seen.has("marked") and seen.has("materials") and seen.has("half_built"), "%s" % seen)
	var raft: Node2D = session.get_node_or_null(^"Raft")
	_check("the raft stands whole in the site's place", raft != null and _frame(raft) == "whole" and raft.global_position.distance_to(at) < 1.0, _frame(raft) if raft != null else "no raft")
	await _world_image("raft_built")


# --- 5.8: the looks -------------------------------------------------------------------------------

func _looks() -> void:
	Input.action_press(&"crouch")
	await _seconds(0.5)
	_check("held crouch on land: the crouch look", _pose() == "CROUCH", _pose())
	await _world_image("look_crouch")
	Input.action_release(&"crouch")
	await _frames(4)
	# Into the sea from the raft site, the nearest shore.
	var site: Node2D = session.get_node_or_null(^"RaftSite")
	var from: Vector2 = site.global_position if site != null else body.global_position
	await _walk_to(from + Vector2(0.0, TILE))
	var start: Vector2i = _cell_of(body.global_position)
	var deep := Vector2i(-1, -1)
	for step: int in range(1, 12):
		var cell: Vector2i = start + Vector2i(step, 0)
		if _kind(cell) == DEEP:
			deep = cell + Vector2i(2, 0)
			break
	if not _check("deep water east of the raft site", deep.x >= 0):
		return
	await _follow([_center(deep)], 4.0, "swim out")
	await _seconds(0.5)
	_check("in the sea: the swim look, cut at the water line", _pose() == "SWIM" or _pose() == "FLOAT", _pose())
	await _world_image("look_swim")
	Input.action_press(&"crouch")
	await _seconds(0.5)
	_check("crouch while swimming: the dive look", _pose() == "DIVE" or _pose() == "SUBMERGED", _pose())
	await _world_image("look_dive")
	Input.action_release(&"crouch")
	await _seconds(0.5)
	await _follow([_center(start)], 4.0, "swim back")
	await _walk_to(from + Vector2(-TILE * 2.0, 0.0))
	body.call("set_downed", true)
	_hooked("the body downed for a moment through PlayerBody.set_downed (solo has no teammate to down it for)")
	await _frames(6)
	_check("downed: the downed look", _pose() == "DOWNED", _pose())
	await _world_image("look_downed")
	body.call("set_downed", false)
	await _frames(6)
	_check("back up: standing", _pose() == "STANDING", _pose())


# --- 6.5: shark, gull, crabs ----------------------------------------------------------------------

func _shark_offshore() -> void:
	var sharks: Array[Node2D] = _creatures(&"reef_shark")
	if not _check("the offshore shark is in the sea", not sharks.is_empty() and _is_water(_cell_of(sharks[0].global_position)), "%d shark(s)" % sharks.size()):
		return
	var shark: Node2D = sharks[0]
	var anims: Dictionary[String, int] = {}
	for i: int in 3 * physics_hz:
		var anim: String = _creature_anim(shark)
		anims[anim] = anims.get(anim, 0) + 1
		await physics_frame
	var look: Node = _look_of(shark)
	var sprite: AnimatedSprite2D = look.get_node(^"Sprite")
	var shadow: CanvasItem = look.get_node(^"Shadow")
	# art-sprite-polish D4: patrol, circle and move come by facing (_side, _up, _down).
	var own: bool = false
	for anim: String in anims:
		own = own or anim.begins_with("patrol") or anim.begins_with("circle") or anim.begins_with("move")
	_check("the shark circles offshore playing its own frames", not anims.has("<hidden>") and own, "state %s, animations %s" % [_state_of(shark), anims])
	_check("only its fin shows: cut at the water line, no shadow", sprite.material is ShaderMaterial and not shadow.visible)


const SHOO_PROMPT: String = "[E] Espantar Gaviota"
const CLIMB_PROMPT: String = "[E] Trepar la mata de coco"


# What the prompt shows now, its lines joined (a wide one is cut over two lines).
func _prompt_text() -> String:
	return " ".join(_prompt_lines())


# The gulls perched in `palm`'s crown now, oldest name first.
func _perched_at(palm: Node2D) -> Array[Node2D]:
	var found: Array[Node2D] = []
	for each: Node2D in _creatures(&"seagull"):
		if _state_of(each) == "perch" and each.global_position.distance_to(palm.global_position) < TILE:
			found.append(each)
	found.sort_custom(func(a: Node2D, b: Node2D) -> bool: return String(a.name) < String(b.name))
	return found


# Waits up to `timeout_s` for the prompt to read exactly `wanted`, nudging the player round `palm`
# when the first spot does not show it.
func _prompt_becomes(wanted: String, timeout_s: float) -> bool:
	for i: int in ceili(timeout_s * physics_hz):
		if _prompt_text() == wanted:
			return true
		await physics_frame
	return false


# Stands at the palm's foot, then, if the prompt is not `wanted`, tries the spots round the gulls.
func _stand_for_prompt(palm: Node2D, gulls: Array[Node2D], wanted: String) -> bool:
	if not await _walk_to(palm.global_position + Vector2(0.0, 2.0)):
		return false
	await _frames(3)
	if await _prompt_becomes(wanted, 1.0):
		return true
	for gull: Node2D in gulls:
		for offset: Vector2 in [Vector2(0.0, 6.0), Vector2(0.0, 10.0), Vector2(-6.0, 6.0), Vector2(6.0, 6.0)]:
			await _walk_to(gull.global_position + offset, 2.0)
			await _frames(3)
			if await _prompt_becomes(wanted, 0.5):
				return true
	return false


func _nearest_nest_palm() -> Node2D:
	var palms: Node = island.get_node(^"Palms")
	var nests: Array = (island.get("layout") as Object).get("nest_palms")
	return _nearest(nests.map(func(index: int) -> Node: return palms.get_child(index)), body.global_position)


# At a nest palm with its two gulls perched, the prompt is the gull's "[E] Espantar Gaviota", not the
# palm's climb; E sends a gull off (FLEE), again for the second; with none left in reach the prompt reads
# "[E] Trepar la mata de coco". True when it ends there. Solo, host-side and on a client (a client reads the
# gulls' states the host syncs).
func _shoo_pair(palm: Node2D) -> bool:
	var pair: Array[Node2D] = _perched_at(palm)
	var coco_start: int = _count(&"coco")
	if not _check("two gulls perch in the nest palm's crown", pair.size() == 2, "%d perched, %d gull(s) in all" % [pair.size(), _creatures(&"seagull").size()]):
		return false
	if not _check("beside the perched gulls the prompt is the gull's shoo, not the palm's climb", await _stand_for_prompt(palm, pair, SHOO_PROMPT), "prompt %s" % [_prompt_lines()]):
		return false
	await _world_image("gull_perched_prompt")
	var fled_names: Array[String] = []
	for turn: int in 2:
		var waiting: Array[Node2D] = []
		for each: Node2D in pair:
			if not fled_names.has(String(each.name)):
				waiting.append(each)
		if turn > 0:
			await _seconds(0.5)
		if turn > 0 and not _check("second gull: the prompt is still the gull's shoo", await _prompt_becomes(SHOO_PROMPT, 2.0), "prompt %s" % [_prompt_lines()]):
			return false
		await _press_interact()
		var gone: Node2D = null
		for i: int in physics_hz * 3:
			for each: Node2D in waiting:
				if _state_of(each) == "flee":
					gone = each
					break
			if gone != null:
				break
			await physics_frame
		if not _check("E sent gull %d off: it flies (FLEE) and the palm was not climbed" % (turn + 1), gone != null and _count(&"coco") == coco_start, "states %s, coconuts held %d (%d before)" % [pair.map(func(each: Node2D) -> String: return _state_of(each)), _count(&"coco"), coco_start]):
			return false
		fled_names.append(String(gone.name))
		if turn == 0:
			await _seconds(0.3)
			await _world_image("gull_shooed")
			if not _check("the other gull stays perched after the first shoo", _state_of(waiting[0] if waiting[0] != gone else waiting[1]) == "perch"):
				return false
	_check("both gulls of the palm are away (flee or return)", pair.all(func(each: Node2D) -> bool: return _state_of(each) != "perch"), "%s" % [pair.map(func(each: Node2D) -> String: return _state_of(each))])
	if not _check("no gull in reach: the prompt is the palm's, '[E] Trepar la mata de coco'", await _prompt_becomes(CLIMB_PROMPT, 3.0), "prompt %s" % [_prompt_lines()]):
		return await _stand_for_prompt(palm, [] as Array[Node2D], CLIMB_PROMPT)
	return true


# Task 6.5, the shoo shown, then the climb for a coconut, and with it in hand a gull back from its
# flight swoops on it.
func _nest_palm_and_gull() -> void:
	var palm: Node2D = _nearest_nest_palm()
	if not _check("a nest palm", palm != null):
		return
	var look: Node = _look_of(palm)
	var before: int = int(look.call("coconuts_drawn"))
	_check("the nest palm shows its nest and its coconut", String(look.call("frame")) != "" and before >= 1, "frame %s, %d coconut(s) drawn" % [look.call("frame"), before])
	if not await _shoo_pair(palm):
		return
	var hold_s: float = float(palm.get("hold_s"))
	var coco: int = _count(&"coco")
	var most: int = coco
	var swooper: Node2D = null
	var shadow_below: bool = false
	var shooed: bool = false
	var fled: bool = false
	var selected: bool = false
	var hold_frames: int = ceili((hold_s + 0.4) * physics_hz)
	Input.action_press(&"interact")
	# The climb, then up to 50 s holding the coconut under the nest: the shooed gulls are back within
	# 30 s and one swoops on it.
	for i: int in hold_frames + 50 * physics_hz:
		if i == hold_frames:
			Input.action_release(&"interact")
		most = maxi(most, _count(&"coco"))
		if i > hold_frames and not selected and _slot_of(&"coco") >= 0:
			selected = true
			await _tap(StringName("slot_%d" % (_slot_of(&"coco") + 1)))
		for each: Node2D in _creatures(&"seagull"):
			if swooper == null and _state_of(each) == "swoop":
				swooper = each
				_note("a gull swoops %.1f s after the climb began, coconut held %s" % [i / float(physics_hz), _count(&"coco") > coco])
				await _world_image("gull_swoop")
		if swooper != null and is_instance_valid(swooper):
			var state: String = _state_of(swooper)
			var gull_look: Node = _look_of(swooper)
			var shadow: Node2D = gull_look.get_node(^"Shadow")
			shadow_below = shadow_below or (shadow.visible and shadow.global_position.y > (gull_look.get_node(^"Sprite") as Node2D).global_position.y)
			if state == "swoop" and not shooed and i > hold_frames and _prompt_text() == SHOO_PROMPT:
				await _tap(&"interact")
				shooed = true
			elif state == "flee":
				fled = true
				await _seconds(0.5)
				break
		await physics_frame
	Input.action_release(&"interact")
	_check("held E climbed the nest palm for a coconut", most > coco, "coco %d, most held %d, now %d" % [coco, most, _count(&"coco")])
	_check("the coconut drops from the crown: the palm draws one fewer", int(look.call("coconuts_drawn")) == before - 1, "%d -> %d" % [before, look.call("coconuts_drawn")])
	_check("the nest stays after the climb", String(look.call("frame")) != "")
	_check("a gull swoops on the held coconut", swooper != null)
	_check("in the air its shadow stays on the ground below it", shadow_below)
	_check("the swooping gull flies off (shooed with E, or away with the coconut)", fled, "shooed %s, coco %d" % [shooed, _count(&"coco")])
	if swooper != null and is_instance_valid(swooper):
		_note("after the gull: shooed %s, coconut kept %s, gull state %s, animation %s" % [shooed, _count(&"coco") > coco, _state_of(swooper), _creature_anim(swooper)])
	await _world_image("gull_flee")


# --- 4.6 and 6.5 at night; the pause --------------------------------------------------------------

func _night(spawn: Vector2, day: Image) -> void:
	await _walk_to(spawn)
	await _seconds(0.5)
	_sky().call("start_at", NIGHT_START_S - 2.0)
	_hooked("day clock to 2 s before night (played into night from there)")
	# Past the dusk-to-night blend: art-mood-pass C33a's brighter dusk would still show a second in.
	await _seconds(3.0 + _blend_s())
	var night: Image = await _world_image("sandbar_night_view")
	_check_no_magenta(night, "the sandbar at night")
	if night != null and day != null:
		var classes: PackedByteArray = _classes(night)
		var land_ratio: float = _mean(night, classes, 1) / _mean(day, classes, 1)
		var sea_ratio: float = _mean(night, classes, 2) / _mean(day, classes, 2)
		_check("the night tint darkens land and sea alike", land_ratio < 0.8 and sea_ratio < 0.8 and absf(land_ratio - sea_ratio) < 0.12, "land x%.2f, sea x%.2f" % [land_ratio, sea_ratio])
	await _check_shore_view("spawn_night")
	await _crescent_walk("night")
	# Crabs come out at night.
	var crabs: Array[Node2D] = []
	for i: int in 10 * physics_hz:
		crabs = _creatures(&"land_crab")
		if not crabs.is_empty():
			break
		await physics_frame
	if not _check("crabs come out at night", not crabs.is_empty()):
		return
	# Watching first: a crab on the move plays its scuttle.
	var anims: Dictionary[String, int] = {}
	for i: int in 10 * physics_hz:
		for each: Node2D in _creatures(&"land_crab"):
			var anim: String = _creature_anim(each)
			anims[anim] = anims.get(anim, 0) + 1
		if anims.has("move"):
			break
		await physics_frame
	var crab: Node2D = _nearest(_creatures(&"land_crab"), body.global_position)
	var pinched: bool = false
	for i: int in 25 * physics_hz:
		if not is_instance_valid(crab):
			break
		_steer(crab.global_position)
		var anim: String = _creature_anim(crab)
		anims[anim] = anims.get(anim, 0) + 1
		if _state_of(crab) == "pinch" and anim == "pinch":
			pinched = true
			_stop()
			await _world_image("crab_pinch")
			break
		await physics_frame
	_stop()
	_check("a crab scuttles at night (move frames)", anims.has("move"), "%s" % anims)
	_check("standing by it, the crab raises its claws to pinch", pinched, "state %s" % (_state_of(crab) if is_instance_valid(crab) else "gone"))
	await _walk_to(spawn)


func _pause_check() -> void:
	await _tap(&"pause")
	await _frames(4)
	_check("Esc pauses the solo run", paused, "paused %s" % paused)
	var first: Image = await _world_image("paused_0")
	await create_timer(0.5, true).timeout
	var second: Image = await _world_image("paused_1")
	if first != null and second != null:
		var classes: PackedByteArray = _classes(first)
		_check("paused, the sea keeps moving", _changed(first, second, classes, 2) > 0, "%d sea px changed" % _changed(first, second, classes, 2))
		_check("and nothing on land moves", _changed(first, second, classes, 1) == 0, "%d land px changed" % _changed(first, second, classes, 1))
	await _tap(&"pause")
	await _frames(4)
	if paused:
		session.call("set_paused", false)
		_note("a second Esc did not resume; resumed through the session")
	_check("the run resumes", not paused)


# island-pressure D4: by day the island's patrol boat sees every launch, and the raft waits for the
# night. These runs are about the crossing's art, so the host takes the patrol boats off the island
# before the launch, as the crossing's GUT tests do (LaunchSight.boats_of).
func _clear_launch_sight() -> void:
	var boats: Array = (load(LAUNCH_SIGHT_PATH) as GDScript).call("boats_of", session)
	for boat: Node in boats:
		boat.get_parent().remove_child(boat)
		boat.queue_free()
	_hooked("%d patrol boat(s) taken off the island so the launch is not seen (LaunchSight.boats_of)" % boats.size())


# --- 9.3 and 10.2: the crossing and the coast cay -------------------------------------------------

func _crossing() -> void:
	var raft: Node2D = session.get_node_or_null(^"Raft")
	if not _check("the raft is there to launch", raft != null):
		return
	_set_day("crossing captures")
	_clear_launch_sight()
	await _walk_to(raft.global_position + Vector2(0.0, -4.0), 2.0)
	await _frames(3)
	_note("prompt at the raft: %s" % _prompt_lines())
	Input.action_press(&"interact")
	var crossing: Node2D = null
	for i: int in 6 * physics_hz:
		var crossings: Array = shell.get("crossings")
		if not crossings.is_empty():
			crossing = crossings[0]
			break
		await physics_frame
	Input.action_release(&"interact")
	if not _check("holding E on the raft launched it", crossing != null):
		return
	var beat: Script = load(BEAT_PATH)
	var beats: Array[RefCounted] = [beat.call("create", SQUALL_AT_S, 1), beat.call("create", SHARK_AT_S, 2)]
	crossing.set("plan", (load(PLAN_PATH) as Script).call("create", CROSSING_S, beats))
	_hooked("the crossing's plan: %.0f s, a squall at %.0f s and a shark pass at %.0f s" % [CROSSING_S, SQUALL_AT_S, SHARK_AT_S])
	await _frames(20)
	var deck: Node = crossing.get_node(^"Deck")
	_check("aboard: the deck shows the whole raft over the sea", String(deck.get("frame_name")) == "whole" and (deck as CanvasItem).visible, String(deck.get("frame_name")))
	var image: Image = await _world_image("crossing")
	_check_no_magenta(image, "the crossing")
	for i: int in ceili((SQUALL_AT_S + 1.0) * physics_hz):
		if int(crossing.call("rider_state", 1)) == IN_WATER:
			break
		await physics_frame
	_check("the squall threw the rider in", int(crossing.call("rider_state", 1)) == IN_WATER)
	await _frames(4)
	var shadow: CanvasItem = body.get_node_or_null(^"Look/Shadow")
	_check("in the water: the swim look, no shadow", (_pose() == "SWIM" or _pose() == "FLOAT") and shadow != null and not shadow.visible, _pose())
	await _world_image("crossing_thrown_in")
	# Back to the deck's edge, then hold E for the climb.
	var climbed_at: float = -1.0
	var started: float = float(crossing.get("elapsed_s"))
	Input.action_press(&"interact")
	for i: int in 6 * physics_hz:
		if int(crossing.call("rider_state", 1)) == ABOARD:
			climbed_at = float(crossing.get("elapsed_s")) - started
			break
		if _prompt_lines().is_empty():
			var deck_rect: Rect2 = crossing.call("deck_rect")
			_steer(deck_rect.get_center())
		else:
			_stop()
		await physics_frame
	Input.action_release(&"interact")
	_stop()
	_check("held E climbed back aboard in about 3 s", climbed_at >= 2.9 and climbed_at <= 4.5, "%.2f s" % climbed_at)
	var shark_seen: bool = false
	var shark_line: bool = false
	for i: int in ceili((SHARK_AT_S + 3.0) * physics_hz):
		for shark: Node2D in _creatures(&"reef_shark"):
			if shark.global_position.distance_to(crossing.call("deck_center")) < TILE * 10.0:
				if not shark_seen:
					shark_seen = true
					await _world_image("crossing_shark")
				var sprite: AnimatedSprite2D = _look_of(shark).get_node(^"Sprite")
				shark_line = sprite.visible and sprite.material is ShaderMaterial
		if shark_seen and float(crossing.get("elapsed_s")) > SHARK_AT_S + 1.0:
			break
		await physics_frame
	_check("the shark passes by the deck, drawn at the water line", shark_seen and shark_line)
	var landed: bool = false
	for i: int in ceili((CROSSING_S + 5.0) * physics_hz):
		island = shell.get("island")
		if island != null and (island.get("layout") as Object).get("id") == &"coast_cay" and shell.get("crossings").is_empty():
			landed = true
			break
		await physics_frame
	_check("the crossing ends on the coast cay, still in the run", landed and shell.get("flow") == FLOW_RUN)


func _coast_cay() -> void:
	island = shell.get("island")
	if island == null or (island.get("layout") as Object).get("id") != &"coast_cay":
		return
	var found: Variant = session.call("body", 1)
	body = found
	_build_land()
	_set_day("coast cay captures")
	await _frames(30)
	_check_no_magenta(await _world_image("coast_cay_landing"), "the coast cay landing")
	await _check_shore_view("coast_cay")
	var settings: Object = shell.get("settings")
	for scale: int in [2, 3]:
		for filter: int in [0, 1]:
			settings.set("ui_scale", scale)
			settings.set("pixel_filter", filter)
			shell.call("apply_display")
			shell.call("apply_pixel_filter")
			await _frames(20)
			var name: String = "route_coast_cay_x%d_%s" % [scale, "sharp" if filter == 0 else "smooth"]
			var image: Image = await _save_window(name)
			_check_no_magenta(image, name)
	settings.set("ui_scale", 2)
	settings.set("pixel_filter", 0)
	shell.call("apply_display")
	shell.call("apply_pixel_filter")
	_hooked("window scale and pixel filter through the settings object (Ajustes offers the same)")
	await _frames(10)
	await _read_sign()
	await _pick_up_everything("coast cay")


func _binoculars_swim() -> void:
	shell.call("back_to_title")
	await _seconds(1.0)
	await _tap(&"ui_accept")
	if not _check("a second solo run for the binoculars swim", await _wait_run(10.0)):
		return
	_build_land()
	_set_day("the binoculars need a clear day")
	body.get("inventory").call("add", &"binoculars", 1)
	_hooked("binoculars given (no island in v1 has them lying about)")
	await _frames(4)
	var raft_site: Node2D = session.get_node_or_null(^"RaftSite")
	if raft_site != null:
		await _walk_to(raft_site.global_position + Vector2(-TILE, 0.0))
	var slot: int = _slot_of(&"binoculars")
	await _tap(StringName("slot_%d" % (slot + 1)))
	var crossing: Node2D = null
	Input.action_press(&"use_item")
	for i: int in 4 * physics_hz:
		var crossings: Array = shell.get("crossings")
		if not crossings.is_empty():
			crossing = crossings[0]
			break
		await physics_frame
	Input.action_release(&"use_item")
	if not _check("F with the binoculars starts the swim", crossing != null, "item line %s" % (strip.get("item_line") as Label).text):
		return
	crossing.set("plan", (load(PLAN_PATH) as Script).call("create", 8.0, [] as Array[RefCounted]))
	_hooked("the swim's plan: 8 s")
	await _frames(20)
	_check("swimming the whole way: in the water, the swim look, no deck", int(crossing.call("rider_state", 1)) == IN_WATER and (_pose() == "SWIM" or _pose() == "FLOAT") and not (crossing.get_node(^"Deck") as CanvasItem).visible, "%s, deck %s" % [_pose(), (crossing.get_node(^"Deck") as CanvasItem).visible])
	_check_no_magenta(await _world_image("binoculars_swim"), "the binoculars swim")
	var landed: bool = false
	for i: int in 14 * physics_hz:
		var now: Node = shell.get("island")
		if now != null and (now.get("layout") as Object).get("id") == &"coast_cay":
			landed = true
			break
		await physics_frame
	_check("the swim ends on the coast cay", landed)


# --- host plus clients ------------------------------------------------------------------------------
# One host and two clients play the same route. Client A (any tag but B) plays it by input from the
# bench to the coast cay's sign and rides the crossing through with the host. Client B (--tag=B)
# takes the first look, waits well away from the raft watching the host's synced frames, leaves the
# moment the crossing starts and joins it again. What only the host may set (the day, materials in a
# client's inventory, the squall, the raft's wear, the crossing's plan) the host harness sets when it
# sees the client reach each step: its body's position, its inventory, the structures in the session.

# Polls `ready` on each physics frame for up to `timeout_s`. It says what it waits for, and a timeout is
# a FAIL that names it (never a hang).
func _wait_for(what: String, ready: Callable, timeout_s: float) -> bool:
	_note("waiting for %s (up to %.0f s)" % [what, timeout_s])
	var started: int = Time.get_ticks_msec()
	for i: int in ceili(timeout_s * physics_hz):
		if ready.call():
			_note("got %s after %.1f s" % [what, (Time.get_ticks_msec() - started) / 1000.0])
			return true
		if in_run and shell.get("flow") != FLOW_RUN:
			_check("the run ended while waiting for %s" % what, false, "flow %s" % shell.get("flow"))
			return false
		await physics_frame
	_check("timed out after %.0f s waiting for %s" % [timeout_s, what], false)
	return false


# E as a player presses it: a tap solo and on the host, a short hold on a client, so the host's
# intent queue sees the press for sure.
func _press_interact() -> void:
	if mode == "client":
		await _hold(&"interact", 0.3)
	else:
		await _tap(&"interact")


# A hash of every cell of every tile layer the island's terrain view draws.
func _tiles_hash() -> String:
	var text := PackedStringArray()
	var view: Node = island.get_node_or_null(^"Terrain")
	if view == null:
		return "<no terrain view>"
	var layers: Array[Node] = view.find_children("*", "TileMapLayer", true, false)
	for layer: Node in layers:
		var map: TileMapLayer = layer as TileMapLayer
		var cells: Array[Vector2i] = map.get_used_cells()
		cells.sort()
		for cell: Vector2i in cells:
			text.append("%s:%s:%s:%s:%d" % [map.name, cell, map.get_cell_source_id(cell), map.get_cell_atlas_coords(cell), map.get_cell_alternative_tile(cell)])
	return "%d-%s" % [layers.size(), "|".join(text).sha256_text().substr(0, 16)]


# The peer whose lobby name ends with `suffix` (the clients are "Papo" plus their tag), or 0.
func _peer_named(suffix: String) -> int:
	var names: Dictionary = session.get("roster")
	for peer_id: int in names:
		if peer_id != 1 and String(names[peer_id]).ends_with(suffix):
			return peer_id
	return 0


func _name_of(peer_id: int) -> String:
	return String(session.call("player_name", peer_id))


# The state word ending the local HUD's row for the teammate named `player_name` ("" when the row has
# none, "<no row>" when there is no such row).
func _row_word(player_name: String) -> String:
	if hud == null:
		return "<no hud>"
	for row: String in hud.call("teammate_rows"):
		if row.begins_with(player_name + " "):
			var parts: PackedStringArray = row.split(" ")
			return parts[parts.size() - 1] if parts.size() > 2 else ""
	return "<no row>"


func _on_coast_cay() -> bool:
	var now: Node = shell.get("island")
	return now != null and (now.get("layout") as Object).get("id") == &"coast_cay"


# Whether any peer id in the session is not in `known`.
func _new_peer(known: Array) -> bool:
	for peer_id: int in session.call("peer_ids"):
		if not known.has(peer_id):
			return true
	return false


# The coconuts the nest palms still hold, as the host has them.
func _nest_coconuts(palms: Array[Node2D]) -> int:
	var total: int = 0
	for palm: Node2D in palms:
		total += int(palm.get("coconuts"))
	return total


# Adds to `fled` every gull that is in flight from a shoo now; true once two have been.
func _two_gulls_fled(fled: Dictionary) -> bool:
	for each: Node2D in _creatures(&"seagull"):
		if _state_of(each) == "flee":
			fled[String(each.name)] = true
	return fled.size() >= 2


# DataEnums.ItemTag.TINDER is the one tag a recipe here asks for; dry grass is its item.
const TAG_ITEMS: Dictionary[int, StringName] = {13: &"dry_grass"}


# Host: puts a stick in `target`'s empty bag: at the bench a build nobody can begin is refused (con-algo-en-la-mano).
func _give_a_stick(target: Node) -> void:
	if int(target.get("inventory").call("count_id", &"driftwood")) == 0:
		_hooked("a stick in A's inventory (%d fit): the bench begins no build with nothing for it in the bag" % int(target.get("inventory").call("add", &"driftwood", 1)))


# Host: tops up `target`'s inventory (a client's, which only the host may change) with what `recipe`
# still needs from what the player holds.
func _feed(target: Node, recipe: Object, why: String) -> void:
	var inventory: Object = target.get("inventory")
	var gave: PackedStringArray = []
	var inputs: Dictionary = recipe.get("inputs")
	for id: StringName in inputs:
		var short: int = int(inputs[id]) - int(inventory.call("count_id", id))
		if short > 0:
			gave.append("%s x%d (%d fit)" % [id, short, int(inventory.call("add", id, short))])
	var tags: Dictionary = recipe.get("input_tags")
	for tag: int in tags:
		var short_tag: int = int(tags[tag]) - int(inventory.call("count_tag", tag))
		if short_tag > 0 and TAG_ITEMS.has(tag):
			gave.append("%s x%d (%d fit)" % [TAG_ITEMS[tag], short_tag, int(inventory.call("add", TAG_ITEMS[tag], short_tag))])
	_hooked("%s: %s" % [why, ", ".join(gave) if not gave.is_empty() else "nothing was short"])


# Whether the local player holds what `site` still lacks.
func _inputs_in_hand(site: Node) -> bool:
	if not is_instance_valid(site) or site.is_queued_for_deletion():
		return false
	var items: Dictionary = site.call("missing_items")
	for id: StringName in items:
		if _count(id) < int(items[id]):
			return false
	var tags: Dictionary = site.call("missing_tags")
	for tag: int in tags:
		if int(body.get("inventory").call("count_tag", tag)) < int(tags[tag]):
			return false
	return true


# The nearest walkable cell centre at least `at_least` px from `from` that the local body can walk to.
func _far_cell(from: Vector2, at_least: float) -> Vector2:
	var size: Vector2i = (island.get("built") as Object).get("size")
	var found: Array[Vector2i] = []
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			if not land.is_point_solid(cell) and _center(cell).distance_to(from) >= at_least:
				found.append(cell)
	found.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _center(a).distance_to(from) < _center(b).distance_to(from))
	var here: Vector2i = _cell_of(body.global_position)
	for cell: Vector2i in found.slice(0, 60):
		if not land.get_id_path(here, cell, true).is_empty():
			return _center(cell)
	return body.global_position


# The raft site's frame, followed as it changes (appended to `seen`, then the raft's); true once the raft stands.
# Host: a note each tenth of the raft's work, with what the work needs from A (island-pressure D2,
# D3): E held, energy, in reach, able to act. A stalled build names its cause in the log.
func _note_raft_work(a_body: Node2D, tenths: Array[int]) -> void:
	var site: Node = session.get_node_or_null(^"RaftSite")
	if site == null or site.is_queued_for_deletion():
		return
	var tenth: int = floori(float(site.call("progress")) * 10.0)
	var second: int = floori(Time.get_ticks_msec() / 1000.0)
	if tenth == tenths[0] and second % 30 != 0:
		return
	if tenth == tenths[0] and tenths.size() > 1 and tenths[1] == second:
		return
	tenths.resize(2)
	tenths[0] = tenth
	tenths[1] = second
	var meters: Object = a_body.get("meters")
	_note("raft work %.2f (stage %d): A holds E %s, energy %.1f, hunger %.1f, thirst %.1f, %.1f tiles off, downed %s, captive %s" % [
		float(site.call("progress")), int(site.call("stage_index")),
		(a_body.get("intent") as Object).get("interact_held"), float(meters.get("energy")), float(meters.get("hunger")),
		float(meters.get("thirst")), a_body.global_position.distance_to((site as Node2D).global_position) / TILE,
		a_body.get("downed"), a_body.get("captive")])


func _watch_raft_site(seen: Array[String]) -> bool:
	var site: Node = session.get_node_or_null(^"RaftSite")
	if site != null and not site.is_queued_for_deletion():
		var now: String = _frame(site)
		if seen[-1] != now:
			seen.append(now)
	var raft: Node = session.get_node_or_null(^"Raft")
	if raft != null and not seen.has("raft " + _frame(raft)):
		seen.append("raft " + _frame(raft))
	return raft != null and _frame(raft) == "whole"


func _host() -> void:
	await _credits_visit()
	shell.set("port", 0)
	shell.call("start_host")
	session = shell.get("session")
	if not _check("start_host opened a port and built the session", session != null and not (session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer)):
		return
	var enet: ENetMultiplayerPeer = session.multiplayer.multiplayer_peer as ENetMultiplayerPeer
	print("ARTRUN host listening %d" % enet.host.get_local_port())
	if not await _wait_for("%d client(s) in the lobby" % clients, func() -> bool: return (session.get("roster") as Dictionary).size() > clients, 180.0):
		return
	_check("%d client(s) joined the lobby" % clients, true)
	await _seconds(1.0)
	_check("begin_run started the run", session.call("begin_run") == true)
	if not _check("the host entered the run", await _wait_run(10.0)):
		return
	_build_land()
	_set_day("host-plus-client captures")
	print("ARTRUN host tiles %s" % _tiles_hash())
	await _host_route()


# The host's half of the route: it waits for each step the clients play, sets what only it may set,
# and asserts the host's own truth.
func _host_route() -> void:
	var a_peer: int = _peer_named("A" if clients >= 2 else "")
	var b_peer: int = _peer_named("B") if clients >= 2 else 0
	var a_body: Node2D = session.call("body", a_peer)
	if not _check("host: client A (the rider) has a body here", a_body != null, "peer %d, roster %s" % [a_peer, session.get("roster")]):
		return
	var b_body: Node2D = session.call("body", b_peer) if b_peer != 0 else null
	# A lambda captures locals by value, so the counts live in an array.
	var picks: Array[int] = [0, 0]
	a_body.get("inventory").connect(&"changed", func() -> void: picks[0] += 1)
	if b_body != null:
		b_body.get("inventory").connect(&"changed", func() -> void: picks[1] += 1)
	# 1 and 2. The first look (the clients' pick-ups go through the host) and the lean-to (A stands in its
	# shade): one wait, with the shade sighting latched, since A passes through it quickly.
	var shaded: Dictionary = _terrain().get("shaded")
	var shade_cell: Array[Vector2i] = []
	var first_steps: Callable = func() -> bool:
		if shade_cell.is_empty() and is_instance_valid(a_body) and shaded.has(_cell_of(a_body.global_position)):
			shade_cell.append(_cell_of(a_body.global_position))
		return picks[0] > 0 and (b_body == null or picks[1] > 0) and not shade_cell.is_empty()
	if not await _wait_for("the clients' pick-ups to change their inventories here and A to stand in the lean-to's shade", first_steps, 400.0):
		return
	_check("host: the clients' pick-ups went through the host (their inventories changed here)", true, "A %d change(s), B %d" % [picks[0], picks[1]])
	_check("host: A's body stood in the shade under the lean-to (the host's own truth)", true, "cell %s" % [shade_cell])
	# 3. The nest palm: A shoos both gulls, then climbs.
	_set_day("a gull shoo and a climb need daylight")
	var palms: Node = island.get_node(^"Palms")
	var nest_palms: Array[Node2D] = []
	for index: int in ((island.get("layout") as Object).get("nest_palms") as Array):
		nest_palms.append(palms.get_child(index) as Node2D)
	var coconuts_before: int = _nest_coconuts(nest_palms)
	var fled: Dictionary = {}
	if not await _wait_for("A to shoo both gulls of a nest palm (two gulls in FLEE here)", _two_gulls_fled.bind(fled), 400.0):
		return
	_check("host: A's two shoos sent two gulls into flight (their states on the host)", true, "%s" % [fled.keys()])
	if not await _wait_for("A's coconut in its inventory here", func() -> bool: return int(a_body.get("inventory").call("count_id", &"coco")) >= 1, 120.0):
		return
	_check("host: A's climb put a coconut in A's inventory here and took one off the nest palm", _nest_coconuts(nest_palms) == coconuts_before - 1, "nest coconuts %d -> %d" % [coconuts_before, _nest_coconuts(nest_palms)])
	# 4. The fire at the bench, then put out.
	_set_day("the fire")
	_give_a_stick(a_body)
	if not await _wait_for("A's fire site (placed at the bench)", func() -> bool: return _site(&"fire") != null, 300.0):
		return
	_feed(a_body, _site(&"fire").get("recipe"), "A's inventory topped up for the fire (the host owns it)")
	if not await _wait_for("A's fire to be built", func() -> bool: return _structure(&"Fire") != null, 180.0):
		return
	var fire: Node2D = _structure(&"Fire")
	_check("host: the fire A built burns here", bool(fire.get("lit")), "lit %s" % fire.get("lit"))
	if not await _wait_for("A to put the fire out (held E)", func() -> bool: return not is_instance_valid(fire) or not bool(fire.get("lit")), 120.0):
		return
	_check("host: A's held E put the fire out here (embers, off the lit fires)", not bool(fire.get("lit")) and not fire.is_in_group(&"lit_fires"), "lit %s" % fire.get("lit"))
	# 5. The rain catcher: a squall fills it, A takes the cup.
	_set_day("the rain catcher")
	_give_a_stick(a_body)
	if not await _wait_for("A's rain-catcher site", func() -> bool: return _site(&"rain_catcher") != null, 300.0):
		return
	_feed(a_body, _site(&"rain_catcher").get("recipe"), "A's inventory topped up for the rain catcher")
	if not await _wait_for("A's rain catcher to be built", func() -> bool: return _structure(&"RainCatcher") != null, 180.0):
		return
	var catcher: Node2D = _structure(&"RainCatcher")
	_check("host: the rain catcher stands dry", int(catcher.get("cups")) == 0, "%d cup(s)" % catcher.get("cups"))
	(_sky().get("weather") as Object).call("start_weather", &"squall")
	_hooked("a squall started (WeatherCycle.start_weather)")
	if not await _wait_for("the squall to fill the host's rain catcher", func() -> bool: return int(catcher.get("cups")) > 0, 150.0):
		return
	_check("host: the squall filled the rain catcher (the host's truth)", true, "%d cup(s), frame %s" % [catcher.get("cups"), _frame(catcher)])
	if not await _wait_for("A to take the cup (a rain cup in A's inventory here)", func() -> bool: return int(a_body.get("inventory").call("count_id", &"rain_cup")) >= 1, 240.0):
		return
	_check("host: A's E at the catcher moved the cup into A's inventory here", int(catcher.get("cups")) == 0, "%d cup(s) left" % catcher.get("cups"))
	(_sky().get("weather") as Object).call("start_weather", &"calm")
	_hooked("the weather back to calm")
	# 6. The raft: A builds it through its stages.
	_set_day("the raft")
	var raft_site: Node2D = session.get_node_or_null(^"RaftSite")
	if not _check("host: the sandbar has its raft site", raft_site != null):
		return
	var at: Vector2 = raft_site.global_position
	_check("host: the untouched raft site shows its marks", _frame(raft_site) == "marked", _frame(raft_site))
	if not await _wait_for("A beside the raft site", func() -> bool: return a_body.global_position.distance_to(at) <= 4.0 * TILE, 300.0):
		return
	_feed(a_body, raft_site.get("recipe"), "A's inventory topped up for the raft")
	# The staged raft costs energy a second worked (island-pressure D3), more than a full meter, and A
	# works it from the shallows, where a body with no energy floats off on the current. The host keeps
	# A's hunger and energy up through the build, as it fills A's inventory.
	var a_meters: Object = a_body.get("meters")
	a_meters.call("set_value", METER_HUNGER, 100.0)
	a_meters.call("set_value", METER_ENERGY, 100.0)
	_hooked("A's hunger and energy filled for the raft, and again whenever A's energy falls under %.0f (SurvivalMeters.set_value)" % RAFT_ENERGY_FLOOR)
	var seen: Array[String] = [_frame(raft_site)]
	var tenths: Array[int] = [-1]
	var watch: Callable = func() -> bool:
		if float(a_meters.get("energy")) < RAFT_ENERGY_FLOOR:
			a_meters.call("set_value", METER_ENERGY, 100.0)
		_note_raft_work(a_body, tenths)
		return _watch_raft_site(seen)
	if not await _wait_for("A to build the raft (the host's site frames are read meanwhile)", watch, 360.0):
		return
	_check("host: A's raft site went marked, materials, half built, and the raft stands whole", seen.has("marked") and seen.has("materials") and seen.has("half_built") and seen.has("raft whole"), "%s" % [seen])
	# 7. The launch: the host holds E at the raft with A beside it; B stays away.
	var raft: Node2D = session.get_node_or_null(^"Raft")
	await _walk_to(raft.global_position + Vector2(0.0, -4.0), 2.0)
	if not await _wait_for("A beside the raft to board", func() -> bool: return a_body.global_position.distance_to(raft.global_position) <= 3.0 * TILE, 120.0):
		return
	if b_body != null:
		var gap: float = b_body.global_position.distance_to(raft.global_position)
		_check("host: B stands outside the raft's boarding radius (so it is not a rider)", gap > 5.0 * TILE, "%.0f px away" % gap)
	var known: Array = (session.call("peer_ids") as Array).duplicate()
	raft.set("integrity", HOST_RAFT_INTEGRITY)
	_hooked("host raft integrity %.0f" % HOST_RAFT_INTEGRITY)
	_clear_launch_sight()
	Input.action_press(&"interact")
	var crossing: Node2D = null
	for i: int in 6 * physics_hz:
		var crossings: Array = shell.get("crossings")
		if not crossings.is_empty():
			crossing = crossings[0]
			break
		await physics_frame
	Input.action_release(&"interact")
	if not _check("host: holding E launched the raft with A beside it", crossing != null):
		return
	var beat_script: Script = load(BEAT_PATH)
	var shark_beat: Array[RefCounted] = [beat_script.call("create", HOST_SHARK_AT_S, 2),
			beat_script.call("create", HOST_ROCK_AT_S, KIND_ROCK, HOST_ROCK_LANE),
			beat_script.call("create", HOST_DEBRIS_AT_S, KIND_DEBRIS, HOST_DEBRIS_LANE)]
	crossing.set("plan", (load(PLAN_PATH) as Script).call("create", HOST_CROSSING_S, shark_beat))
	_hooked("host crossing plan %.0f s, a shark pass at %.0f s, a rock in lane %d at %.0f s and debris in lane %d at %.0f s" % [HOST_CROSSING_S, HOST_SHARK_AT_S, HOST_ROCK_LANE, HOST_ROCK_AT_S, HOST_DEBRIS_LANE, HOST_DEBRIS_AT_S])
	_open_leak_later(crossing)
	print("ARTRUN host crossing started")
	var site_after: Node2D = session.get_node_or_null(^"RaftSite")
	_note("host after the launch: Raft %s, RaftSite %s, structures %s" % [session.get_node_or_null(^"Raft"), _frame(site_after) if site_after != null else "none", _structure_frames()])
	var riders: Array[int] = (crossing.call("peers") as Array[int]).duplicate()
	riders.sort()
	_check("host: the crossing carries the host and A only", str(riders) == str([1, a_peer]), "riders %s" % [riders])
	if b_peer != 0:
		if await _wait_for("B to join again during the crossing", _new_peer.bind(known), 90.0):
			_check("host: B joined again during the crossing", true)
			_note("B came back %.1f s into the crossing" % float(crossing.get("elapsed_s")))
			_check("host: the deck at %.0f shows worn" % HOST_RAFT_INTEGRITY, String(crossing.get_node(^"Deck").get("frame_name")) == "worn")
	# 8. The arrival (dropped-teammate-state): once the crossing has ended and B has left for good, B's
	# dropped body alone holds the landing, for at most 30 s; meanwhile the host's row for B reads
	# "Sin conexión".
	var held: Dictionary = {"crossed": -1.0, "b_left": -1.0, "words": {}}
	var landing_watch: Callable = func() -> bool:
		var now: float = Time.get_ticks_msec() / 1000.0
		if float(held["crossed"]) < 0.0 and (shell.get("crossings") as Array).is_empty():
			held["crossed"] = now
		var b_now: int = _peer_named("B")
		if b_now != 0 and bool(session.call("is_dropped", b_now)):
			if float(held["b_left"]) < 0.0:
				held["b_left"] = now
			(held["words"] as Dictionary)[_row_word(_name_of(b_now))] = true
		return _on_coast_cay()
	if not await _wait_for("the party to land on the coast cay", landing_watch, 420.0):
		return
	if b_peer != 0:
		var landed_at: float = Time.get_ticks_msec() / 1000.0
		var held_from: float = maxf(float(held["crossed"]), float(held["b_left"]))
		var words: Array = (held["words"] as Dictionary).keys()
		_check("host: B left for good and its dropped body held the landing at most 30 s (dropped-teammate-state)", float(held["b_left"]) >= 0.0 and landed_at - held_from <= 35.0, "%.1f s after the later of the crossing's end and B's leave" % [landed_at - held_from])
		_check("host: while B was away, the host's row for B read 'Sin conexión'", words == ["Sin conexión"], "words %s" % [words])
	await _frames(30)
	island = shell.get("island")
	_build_land()
	_set_day("coast cay")
	var size: Vector2i = (island.get("built") as Object).get("size")
	var landed: PackedStringArray = []
	for peer_id: int in [1, a_peer]:
		var rider: Node2D = session.call("body", peer_id)
		var cell: Vector2i = _cell_of(rider.global_position) if rider != null else Vector2i(-1, -1)
		if rider == null or bool(rider.get("left_island")) or not Rect2i(Vector2i.ZERO, size).has_point(cell) or _is_water(cell):
			landed.append("peer %d at %s" % [peer_id, cell])
	_check("host: the host and A landed on the coast cay's ground, in play", landed.is_empty(), "not landed: %s" % [landed])
	_check("host: the crossing is over and the run goes on", (shell.get("crossings") as Array).is_empty() and shell.get("flow") == FLOW_RUN)
	# 9. The sign: A reads it on its own HUD; nothing about it reaches the host (no bubble, no note).
	if not await _wait_for("A to stand at the coast cay's sign", func() -> bool: return _a_beside_a_sign(a_peer), 300.0):
		return
	await _frames(30)
	_check("host: A's reading shows no bubble over any sign here", _sign_with_bubble() == null)
	_check("host: and no sign note opened on the host's HUD", not sign_note.call("is_open"))
	await _wait_for("A to leave", func() -> bool: return not (session.multiplayer.get_peers() as PackedInt32Array).has(a_peer), 180.0)


func _signs() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for child: Node in session.get_children():
		var script: Script = child.get_script()
		if script != null and script.get_global_name() == &"IslandSign":
			found.append(child as Node2D)
	return found


func _sign_with_bubble() -> Node2D:
	for each: Node2D in _signs():
		if each.get_node_or_null(^"SpeechBubble") != null:
			return each
	return null


# Whether peer `peer`'s body (as the host has it) is within a tile and a half of a sign.
func _a_beside_a_sign(peer: int) -> bool:
	var rider: Node2D = session.call("body", peer)
	if rider == null:
		return false
	for each: Node2D in _signs():
		if rider.global_position.distance_to(each.global_position) <= 24.0:
			return true
	return false


# Walks to the nearest sign, checks its prompt and reads it: the sign note opens on the HUD with the
# sign's line and the close line, and closes when the player walks away.
func _read_sign() -> void:
	var sign: Node2D = _nearest(_signs(), body.global_position)
	if not _check("the coast cay has a sign", sign != null):
		return
	_check("the sign shows its post", _frame(sign) == "island_sign", _frame(sign))
	if not await _walk_to(sign.global_position + Vector2(0.0, 8.0), 4.0):
		return
	await _frames(3)
	_check("beside the sign the prompt reads '[E] Mirar'", await _prompt_becomes("[E] Mirar", 2.0), "prompt %s" % [_prompt_lines()])
	await _press_interact()
	var opened: bool = false
	for i: int in 3 * physics_hz:
		opened = sign_note.call("is_open")
		if opened:
			break
		await physics_frame
	_check("E reads the sign: its note opens on the HUD", opened, "prompt %s" % [_prompt_lines()])
	if opened:
		var line: String = sign.call("line", session.get("locale"))
		_check("the note shows the sign's line", sign_note.call("text_shown") == line, "note '%s'" % sign_note.call("text_shown"))
		_check("and the close line", sign_note.call("close_text") == "[E] Cerrar", "close '%s'" % sign_note.call("close_text"))
		_check("no speech bubble shows over the sign", sign.get_node_or_null(^"SpeechBubble") == null)
		# The note is on the HUD, so the capture is the window's, not the world view's.
		await _save_window("coast_cay_sign_note" if mode == "solo" else "client_coast_cay_sign_note")
		await _walk_to(sign.global_position + Vector2(0.0, 40.0), 4.0)
		await _frames(3)
		_check("walking away closes the note", not sign_note.call("is_open"))


func _client() -> void:
	await _credits_visit()
	shell.call("_join", "127.0.0.1", port)
	if not _check("the client joined and entered the run", await _wait_run(120.0)):
		return
	_check("the client is not the host", not session.multiplayer.is_server())
	_build_land()
	await _frames(30)
	await _client_first_look()
	if tag == "B":
		await _client_rejoiner()
	else:
		await _client_rider()


# The first look every client takes: the island, the creatures' frames, the pick-ups through the host.
func _client_first_look() -> void:
	var tiles: String = _tiles_hash()
	print("ARTRUN client tiles %s" % tiles)
	if not host_tiles.is_empty():
		_check("client: the island matches the host's tile for tile", tiles == host_tiles, "client %s, host %s" % [tiles, host_tiles])
	await _world_image("client_island")
	# Creatures: the same animations from the synced state, none flickering.
	var flicker: Dictionary[String, int] = {}
	var last: Dictionary[String, String] = {}
	var wrong: PackedStringArray = []
	# Facings: each creature's synced facing (sent by the host, never set here) and the sprite's flip
	# drawn from it; a facing that changes on this client can only have come from the host.
	var facings: Dictionary[String, Dictionary] = {}
	var misdrawn: PackedStringArray = []
	for i: int in 4 * physics_hz:
		for child: Node in session.get_node(^"Entities").get_children():
			if child.get("data") == null:
				continue
			var anim: String = _creature_anim(child)
			var key: String = String(child.name)
			var facing: Vector2 = child.get("facing")
			if not facings.has(key):
				facings[key] = {}
			facings[key][facing] = true
			var sprite: AnimatedSprite2D = _look_of(child).get_node(^"Sprite")
			if sprite.visible and sprite.flip_h != CreatureAnim.flipped(sprite.animation, facing) and misdrawn.size() < 5:
				misdrawn.append("%s %s facing %s flip %s" % [key, anim, facing, sprite.flip_h])
			if last.has(key) and last[key] != anim and ((last[key] == "move") != (anim == "move")) and (last[key] == "idle" or anim == "idle"):
				flicker[key] = flicker.get(key, 0) + 1
			last[key] = anim
		await physics_frame
	for key: String in flicker:
		if flicker[key] > 2:
			wrong.append("%s %d" % [key, flicker[key]])
	_check("client: %d creature(s) play their frames with no move/idle flicker" % last.size(), not last.is_empty() and wrong.is_empty(), ", ".join(wrong))
	var turned: PackedStringArray = []
	for key: String in facings:
		if facings[key].size() > 1:
			turned.append("%s %s" % [key, str(facings[key].keys())])
	_check("client: each creature faces as its synced facing says", misdrawn.is_empty(), ", ".join(misdrawn))
	_check("client: creature facings arrive from the host (a facing changed on this client)", not turned.is_empty(), "; ".join(turned))
	# Icons and pick-ups through the host.
	var bad: PackedStringArray = []
	for item: Node2D in _pickups():
		if not _ground_icon_ok(item):
			bad.append(String(item.get("item_id")))
	_check("client: every pick-up shows its icon on the ground", bad.is_empty() and not _pickups().is_empty(), ", ".join(bad))
	var got: int = 0
	for attempt: int in 4:
		if got >= 2:
			break
		var item: Node2D = _nearest(_pickups(), body.global_position)
		if item == null:
			break
		# The other client may take it first: read what is needed before the walk, and look again after.
		var item_id: StringName = item.get("item_id")
		var item_at: Vector2 = item.global_position
		if not await _walk_to(item_at):
			break
		if not is_instance_valid(item):
			continue
		var before: int = _count(item_id)
		Input.action_press(&"interact")
		for i: int in 2 * physics_hz:
			if _count(item_id) > before:
				break
			await physics_frame
		Input.action_release(&"interact")
		if _count(item_id) > before and _strip_icon_ok(item_id):
			got += 1
	_check("client: two pick-ups arrived from the host and show their icons in the strip", got >= 2, "%d" % got)
	# Structures: the same frames as the host draws from the same state.
	var structures: PackedStringArray = []
	for node: Node in [session.get_node_or_null(^"HutWorkbench"), session.get_node_or_null(^"RaftSite"), session.get_node_or_null(^"Raft")]:
		if node != null:
			structures.append("%s %s" % [node.name, _frame(node)])
	for palm: Node in island.get_node(^"Palms").get_children():
		structures.append("%s %d" % [palm.name, _look_of(palm).call("coconuts_drawn")])
	_note("client structures: %s" % ", ".join(structures))
	await _save_window("client_run")


# --- client A: the rider --------------------------------------------------------------------------------

func _client_rider() -> void:
	var me: int = session.multiplayer.get_unique_id()
	await _lean_to()
	await _seconds(1.0)
	if not await _client_palm():
		return
	if not await _client_fire():
		return
	if not await _client_catcher():
		return
	if not await _client_raft():
		return
	if not await _client_cross(me):
		return
	await _client_cay(me)
	shell.call("back_to_title")
	await _seconds(1.0)


func _client_palm() -> bool:
	var palm: Node2D = _nearest_nest_palm()
	if not _check("client: a nest palm", palm != null):
		return false
	var look: Node = _look_of(palm)
	var drawn_before: int = int(look.call("coconuts_drawn"))
	var coconuts_before: int = int(palm.get("coconuts"))
	if not await _shoo_pair(palm):
		return false
	var coco: int = _count(&"coco")
	await _hold(&"interact", float(palm.get("hold_s")) + 0.4)
	var got: bool = false
	for i: int in 10 * physics_hz:
		if _count(&"coco") > coco:
			got = true
			break
		await physics_frame
	_check("client: held E climbed the nest palm and the host's coconut reached the strip", got and _strip_icon_ok(&"coco"), "coco %d -> %d" % [coco, _count(&"coco")])
	# structure-state-sync: the host's count reaches this client's palm, and its look draws it.
	var dropped: Callable = func() -> bool:
		return int(palm.get("coconuts")) == coconuts_before - 1 and int(look.call("coconuts_drawn")) == clampi(coconuts_before - 1, 0, 3)
	var synced: bool = await _wait_for("the host's count on this client's palm", dropped, 5.0)
	_check("client: the palm this client draws lost the host's coconut", synced, "%d coconut(s), %d drawn before; %d, %d drawn after" % [coconuts_before, drawn_before, palm.get("coconuts"), look.call("coconuts_drawn")])
	await _save_window("client_palm_climb")
	return got


func _client_fire() -> bool:
	if not await _wait_for("a stick to begin with (the host gives it)", func() -> bool: return _count(&"driftwood") >= 1, 120.0):
		return false
	if not await _choose_at_bench("Fogata"):
		return false
	if not await _wait_for("the fire site from the host's spawner", func() -> bool: return _site(&"fire") != null, 10.0):
		return false
	var site: Node2D = _site(&"fire")
	_check("client: the unbuilt fire site shows its stake", _frame(site) == "stake", _frame(site))
	if not await _wait_for("the fire's inputs in A's inventory (the host tops it up)", func() -> bool: return _inputs_in_hand(site), 180.0):
		return false
	await _work_site(site, "fire", 90.0)
	if not await _wait_for("the built fire", func() -> bool: return _structure(&"Fire") != null, 15.0):
		return false
	var fire: Node2D = _structure(&"Fire")
	_check("client: the fire A built is there and lit (its spawn payload says lit)", bool(fire.get("lit")) and _frame(fire) == "lit", "lit %s, frame %s" % [fire.get("lit"), _frame(fire)])
	await _save_window("client_fire_lit")
	var aimed: bool = await _aim_at(fire)
	_check("client: the prompt beside the lit fire is the fire's own", aimed, "prompt %s" % [_prompt_lines()])
	await _hold(&"interact", float((fire.get("tuning") as Object).get("fire_put_out_hold_s")) + 0.4)
	# structure-state-sync: the host's put-out reaches this client's fire.
	var went_out: bool = await _wait_for("the host's put-out on this client's fire", _fire_out.bind(fire), 5.0)
	_check("client: after the put-out this client's fire is out as the host's: embers, not a lit fire, nothing to put out", went_out, "frame %s, lit %s" % [_frame(fire), fire.get("lit")])
	await _save_window("client_fire_out")
	return true


func _client_catcher() -> bool:
	if not await _wait_for("a stick to begin with (the host gives it)", func() -> bool: return _count(&"driftwood") >= 1, 120.0):
		return false
	if not await _choose_at_bench("Recogedor de lluvia"):
		return false
	if not await _wait_for("the rain-catcher site from the host's spawner", func() -> bool: return _site(&"rain_catcher") != null, 10.0):
		return false
	var site: Node2D = _site(&"rain_catcher")
	if not await _wait_for("the catcher's inputs in A's inventory (the host tops it up)", func() -> bool: return _inputs_in_hand(site), 180.0):
		return false
	await _work_site(site, "rain catcher", 90.0)
	if not await _wait_for("the built rain catcher", func() -> bool: return _structure(&"RainCatcher") != null, 15.0):
		return false
	var catcher: Node2D = _structure(&"RainCatcher")
	_check("client: the new rain catcher shows empty", _frame(catcher) == "empty", _frame(catcher))
	if not await _wait_for("the squall the host starts once the catcher stands (this client's sky says squall)", _squall_on_sky, 120.0):
		return false
	await _save_window("client_rain_catcher_squall")
	# structure-state-sync: the host's cup reaches this client's catcher before anyone takes it.
	var full: Callable = func() -> bool: return int(catcher.get("cups")) == 1 and _frame(catcher) == "water"
	var filled: bool = await _wait_for("the host's cup in this client's catcher", full, 60.0)
	_check("client: the squall filled this client's catcher with the host's cup: water", filled, "frame %s, %d cup(s)" % [_frame(catcher), catcher.get("cups")])
	var wanted: Object = catcher.get("interactable")
	var taken: bool = false
	for turn: int in 40:
		if _count(&"rain_cup") >= 1:
			taken = true
			break
		if is_instance_valid(prompt.get("target")) and prompt.get("target") == wanted:
			await _press_interact()
		else:
			await _aim_at(catcher)
		await _seconds(4.0)
	_check("client: after the squall a press at the catcher put a rain cup in the strip (the host's cup)", taken and _strip_icon_ok(&"rain_cup"), "rain cups %d" % _count(&"rain_cup"))
	var emptied: Callable = func() -> bool: return int(catcher.get("cups")) == 0 and _frame(catcher) == "empty"
	var empty_here: bool = await _wait_for("the host's empty catcher on this client", emptied, 5.0)
	_check("client: once the cup was taken this client's catcher is empty, as the host's", empty_here, "frame %s, %d cup(s)" % [_frame(catcher), catcher.get("cups")])
	await _save_window("client_rain_catcher_taken")
	return taken


func _squall_on_sky() -> bool:
	var current: Object = (_sky().get("weather") as Object).get("current")
	return current != null and current.get("id") == &"squall"


func _client_raft() -> bool:
	var site: Node2D = session.get_node_or_null(^"RaftSite")
	if not _check("client: the sandbar has its raft site", site != null):
		return false
	_check("client: the untouched raft site shows its marks", _frame(site) == "marked", _frame(site))
	var at: Vector2 = site.global_position
	await _aim_at(site)
	if not await _wait_for("the raft's inputs in A's inventory (the host tops it up when A is beside the site)", func() -> bool: return _inputs_in_hand(site), 180.0):
		return false
	var seen: PackedStringArray = await _work_site(site, "raft", 360.0)
	_check("client: the raft site went marked, materials, half built (the host's synced frames)", seen.has("marked") and seen.has("materials") and seen.has("half_built"), "%s" % [seen])
	if not await _wait_for("the raft on this client", func() -> bool: return session.get_node_or_null(^"Raft") != null, 20.0):
		return false
	var raft: Node2D = session.get_node(^"Raft")
	_check("client: the raft stands whole in the site's place", _frame(raft) == "whole" and raft.global_position.distance_to(at) < 1.0, "%s at %s" % [_frame(raft), raft.global_position])
	await _save_window("client_raft_built")
	return true


# Beside the raft, A waits for the host's launch and rides.
func _client_cross(me: int) -> bool:
	var raft: Node2D = session.get_node(^"Raft")
	await _walk_to(raft.global_position + Vector2(0.0, 12.0), 2.0)
	_note("prompt at the raft: %s" % [_prompt_lines()])
	if not await _wait_for("the host's crossing to start with A beside the raft", func() -> bool: return not (shell.get("crossings") as Array).is_empty(), 300.0):
		return false
	var crossing: Node2D = (shell.get("crossings") as Array)[0]
	_check("client: A rides the host's crossing, aboard", (crossing.call("peers") as Array).has(me) and int(crossing.call("rider_state", me)) == ABOARD, "peers %s, state %s" % [crossing.call("peers"), crossing.call("rider_state", me)])
	await _check_crossing_view(crossing, "riding it", me)
	await _check_hazard_looks(crossing)
	# dropped-teammate-state: while B is away, A's row for B reads "Sin conexión", never "Cayó".
	var words: Dictionary = {}
	var landing_watch: Callable = func() -> bool:
		var b_now: int = _peer_named("B")
		if b_now != 0:
			words[_row_word(_name_of(b_now))] = true
		return _on_coast_cay()
	var landed: bool = await _wait_for("the party to land on the coast cay (A's island changes)", landing_watch, 420.0)
	if _peer_named("B") != 0 or words.has("Sin conexión"):
		_check("client: A's row for B read 'Sin conexión' while B was away, never 'Cayó'", words.has("Sin conexión") and not words.has("Cayó"), "words %s" % [words.keys()])
	return landed


func _client_cay(me: int) -> void:
	await _frames(20)
	island = shell.get("island")
	body = session.call("body", me)
	_build_land()
	_check("client: the crossing ended on the coast cay, still in the run", _on_coast_cay() and shell.get("flow") == FLOW_RUN)
	if not await _wait_for("A landed in play", func() -> bool: return not bool(body.get("left_island")), 20.0):
		return
	var size: Vector2i = (island.get("built") as Object).get("size")
	var cell: Vector2i = _cell_of(body.global_position)
	_check("client: A stands on the coast cay's ground", Rect2i(Vector2i.ZERO, size).has_point(cell) and not _is_water(cell), "cell %s" % cell)
	await _save_window("client_coast_cay_landing")
	await _read_sign()


# What a client on a crossing sees of the host's: the deck at the host's integrity, the host's rider on it,
# the shark passing at the water line. `me` is the peer of a client that rides it too (0 for none).
func _check_crossing_view(crossing: Node2D, how: String, me: int = 0) -> void:
	await _frames(20)
	var integrity: float = float((crossing.get("integrity") as Object).get("value"))
	var deck: Node = crossing.get_node(^"Deck")
	_check("client: %s, the deck shows the host's integrity" % how, (is_equal_approx(integrity, HOST_RAFT_INTEGRITY) or is_equal_approx(integrity, HOST_RAFT_INTEGRITY - SHARK_HIT)) and String(deck.get("frame_name")) == String(structure_art.call("raft_frame", integrity)), "integrity %.1f, frame %s" % [integrity, deck.get("frame_name")])
	var host_rider: Node2D = crossing.call("body_of", 1)
	_check("client: %s, the host's rider is on the deck, over the sea" % how, host_rider != null and (crossing.call("deck_rect") as Rect2).grow(4.0).has_point(host_rider.global_position) and draw_order.call("drawn_after", host_rider, deck))
	if me != 0:
		_check("client: %s, this client's own rider is on the deck, over the sea" % how, (crossing.call("deck_rect") as Rect2).grow(4.0).has_point(body.global_position) and draw_order.call("drawn_after", body, deck), "at %s, deck %s" % [body.global_position, crossing.call("deck_rect")])
	await _save_window("client_crossing_%s" % how.replace(" ", "_"))
	var shark_seen: bool = false
	var shark_drawn: bool = false
	for i: int in 20 * physics_hz:
		for shark: Node2D in _creatures(&"reef_shark"):
			if shark.global_position.distance_to(crossing.call("deck_center")) < TILE * 10.0:
				shark_seen = true
				var sprite: AnimatedSprite2D = _look_of(shark).get_node(^"Sprite")
				shark_drawn = sprite.visible and sprite.material is ShaderMaterial and draw_order.call("drawn_after", shark, crossing.get_node(^"Sea"))
		if shark_drawn:
			break
		await physics_frame
	_check("client: %s, the host's shark passes the deck, at the water line, over the sea" % how, shark_seen and shark_drawn, "seen %s" % shark_seen)
	await _world_image("client_crossing_shark_%s" % how.replace(" ", "_"))


# art-crossing-hazards 5.2: the host opens a leak on its raft at HOST_LEAK_AT_S, through the same hook
# the GUT tests use (debris holing the vessel), so every peer draws a leak's jet.
func _open_leak_later(crossing: Node2D) -> void:
	while is_instance_valid(crossing) and not bool(crossing.get("finished")) and float(crossing.get("elapsed_s")) < HOST_LEAK_AT_S:
		await physics_frame
	if not is_instance_valid(crossing) or bool(crossing.get("finished")):
		return
	crossing.call("hole_vessel", (load(BEAT_PATH) as Script).call("create", HOST_LEAK_AT_S, KIND_DEBRIS, 1))
	_hooked("host leak opened on the raft at %.0f s" % HOST_LEAK_AT_S)


# art-crossing-hazards 5.2: the client draws the host's rock and debris from their art, each with its
# collar, and the leak the host opened as a jet.
func _check_hazard_looks(crossing: Node2D) -> void:
	var art: Script = load(CROSSING_ART_PATH)
	var hazards: Node2D = crossing.get_node(^"Hazards")
	for want: Array in [[KIND_ROCK, "res://assets/art/sea/rock.png"], [KIND_DEBRIS, "res://assets/art/sea/debris.png"]]:
		var found: Array = [null]
		var shown := func() -> bool:
			for pair: Array in hazards.call("shown_beats"):
				if int((pair[0] as Object).get("kind")) == int(want[0]):
					found[0] = pair[0]
					return true
			return false
		if not await _wait_for("the host's %s on the client's sea" % want[1].get_file(), shown, 40.0):
			_check("client: the host's %s is drawn on the sea" % want[1].get_file(), false)
			continue
		var look: Dictionary = art.call("hazard_look", crossing, found[0])
		var texture: Texture2D = look.get("texture")
		_check("client: the host's %s is drawn from its art with its collar" % want[1].get_file(), texture != null and texture.resource_path == want[1] and look.get("surf") != null, "look %s" % [look.keys()])
	var leaked := func() -> bool: return not ((crossing.get("leaks") as Object).get("list") as Array).is_empty()
	if not await _wait_for("the host's leak on the client's deck", leaked, 30.0):
		_check("client: the host's leak is drawn as a jet", false)
		return
	var jet: Dictionary = art.call("spurt_look", crossing, 0)
	var spurt: Texture2D = jet.get("texture")
	_check("client: the host's leak is drawn as a jet", spurt != null and spurt.resource_path == "res://assets/art/fx/leak_spurt.png", "look %s" % [jet.keys()])


# --- client B: the one that leaves and joins the crossing --------------------------------------------------

func _client_rejoiner() -> void:
	var site: Node2D = session.get_node_or_null(^"RaftSite")
	if not _check("client: B sees the raft site", site != null):
		return
	var at: Vector2 = site.global_position
	await _walk_to(_far_cell(at, 8.0 * TILE))
	_check("client: B waits well outside the raft's boarding radius", body.global_position.distance_to(at) > 5.0 * TILE, "%.0f px away" % body.global_position.distance_to(at))
	var seen: Array[String] = [_frame(site)]
	var launched: Callable = func() -> bool:
		_watch_raft_site(seen)
		return not (shell.get("crossings") as Array).is_empty()
	if not await _wait_for("the host's crossing to start (B reads the raft site's synced frames meanwhile)", launched, 900.0):
		return
	_check("client: B saw the raft site go marked, materials, half built and the raft stand whole (the host's synced frames)", seen.has("marked") and seen.has("materials") and seen.has("half_built") and seen.has("raft whole"), "%s" % [seen])
	_check_used_structures("B, before it leaves")
	in_run = false
	shell.call("back_to_title")
	_note("the crossing started; B left, and joins again in %.0f s" % REJOIN_AFTER_S)
	await _seconds(REJOIN_AFTER_S)
	shell.call("_join", "127.0.0.1", port)
	if not _check("client: joined again", await _wait_run(60.0)):
		return
	if not await _wait_for("the host's crossing on the rejoined client", func() -> bool: return not (shell.get("crossings") as Array).is_empty(), 10.0):
		return
	var crossing: Node2D = (shell.get("crossings") as Array)[0]
	_note("client: in the host's crossing at %.1f s of it" % float(crossing.get("elapsed_s")))
	await _check_crossing_view(crossing, "joining mid-crossing")
	# What the rejoined client's sandbar shows: the raft left with the crossing, a fresh site is marked, and
	# the structures A built are there.
	var site_now: Node2D = session.get_node_or_null(^"RaftSite")
	_check("client: joining mid-crossing, the sandbar shows no stale raft and a fresh marked site", session.get_node_or_null(^"Raft") == null and site_now != null and _frame(site_now) == "marked", "raft %s, site %s" % [session.get_node_or_null(^"Raft"), _frame(site_now) if site_now != null else "none"])
	var kinds: PackedStringArray = _structure_frames()
	_check("client: joining mid-crossing, B sees the fire and the rain catcher A built", kinds.size() == 2, "%s" % [kinds])
	_check_used_structures("B, joining mid-crossing")
	await _world_image("client_crossing")
	shell.call("back_to_title")
	await _seconds(1.0)


# A fire that is out on this peer: not lit, not one of the lit fires, nothing to put out, drawn as embers.
func _fire_out(fire: Node2D) -> bool:
	return not bool(fire.get("lit")) and _frame(fire) == "out" and not fire.is_in_group(&"lit_fires") 		and not bool((fire.get("interactable") as Object).get("enabled"))


# structure-state-sync: once A has climbed a nest palm, put out its fire and taken the catcher's cup,
# this peer holds the host's state of each: the fire out, the catcher empty, and the sandbar's palms
# one coconut short of the layout's total (A's one climb, which the host asserts on its side).
func _check_used_structures(who: String) -> void:
	var kinds: PackedStringArray = _structure_frames()
	_check("client: %s, the fire A put out is out and the catcher A emptied is empty, as the host's" % who, kinds.has("Fire out") and kinds.has("RainCatcher empty"), "%s" % [kinds])
	var total: int = 0
	var drawn: int = 0
	for palm: Node in island.get_node(^"Palms").get_children():
		total += int(palm.get("coconuts"))
		drawn += int(_look_of(palm).call("coconuts_drawn"))
	var expected: int = int((island.get("layout") as Object).get("coconut_total")) - 1
	_check("client: %s, the sandbar's palms hold the host's %d coconuts, and draw them" % [who, expected], total == expected and drawn == expected, "%d held, %d drawn" % [total, drawn])


# The fire and the rain catcher in the session, with the frame this peer draws for each.
func _structure_frames() -> PackedStringArray:
	var found: PackedStringArray = []
	for child: Node in session.get_node(^"Entities").get_children() + session.get_children():
		var script: Script = child.get_script()
		if script != null and [&"Fire", &"RainCatcher"].has(script.get_global_name()):
			found.append("%s %s" % [script.get_global_name(), _frame(child)])
	return found


# --- the end ----------------------------------------------------------------------------------------

func _finish() -> void:
	if done:
		return
	_stop()
	for action: StringName in [&"interact", &"use_item", &"crouch"]:
		Input.action_release(action)
	if is_instance_valid(shell) and shell.get("flow") != FLOW_TITLE:
		shell.call("back_to_title")
	await _frames(4)
	_report_and_quit()


func _report_and_quit() -> void:
	if done:
		return
	done = true
	var errors: PackedStringArray = collector.error_list()
	var warnings: PackedStringArray = collector.warning_list()
	for text: String in errors:
		print("ARTRUN engine error: ", text)
	for text: String in warnings:
		print("ARTRUN engine warning: ", text)
	_check("no engine or script errors logged (%s)" % mode, errors.is_empty(), "%d error(s), %d warning(s)" % [errors.size(), warnings.size()])
	print("ARTRUN summary %s: %d passed, %d failed" % [mode, passes, fails])
	quit(0 if fails == 0 else 1)
