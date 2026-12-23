extends Node
## con-los-dedos: a phone joins a computer's game, in two programs on one machine. The host is the game as
## a computer runs it; the client is the phone's frame, played by simulated fingers. In two shells:
##   godot --headless --path game res://tests/manual/phone_coop.tscn -- --mode=host --port=7831
##   godot --headless --path game res://tests/manual/phone_coop.tscn -- --mode=phone --port=7831
## Each prints "PHONECOOP ok|BAD <what>" and "PHONECOOP done <bad>"; with a picture (xvfb-run,
## --rendering-driver opengl3) the phone's `--out=<folder>` keeps some.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var deadline_s: float = 75.0
var phone: bool = false
## A phone that hosts, and a computer that joins: only phone_call.gd plays those.
var hosts: bool = false
var friend: bool = false
var port: int = 7831
var out: String = ""
var shell: GameShell = null
var frame: PhoneFrame = null
var bad: int = 0


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--mode="):
			phone = arg.begins_with("--mode=phone")
			hosts = arg == "--mode=phone_host"
			friend = arg == "--mode=friend"
		elif arg.begins_with("--port="):
			port = int(arg.trim_prefix("--port="))
		elif arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
			DirAccess.make_dir_recursive_absolute(out)
	Engine.max_fps = 60
	var path: String = "user://phone_coop_%s_%d.cfg" % ["phone" if phone else "host", port]
	for left: String in [path, Perfil.path_beside(path)]:
		if FileAccess.file_exists(left):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(left))
	var settings := GameSettings.load_from(path)
	settings.player_name = "Yunior" if phone else "Tamara"
	settings.name_asked = true
	settings.one_press = phone
	settings.save()
	get_tree().create_timer(deadline_s).timeout.connect(_finish.bind("in time", false))
	if phone:
		get_window().size = Vector2i(2400, 1080)
		frame = FRAME_SCENE.instantiate() as PhoneFrame
		frame.settings_path = path
		# As the program starts it: a child of the root.
		get_tree().root.add_child.call_deferred(frame)
		await frame.ready
		shell = frame.shell
		await _phone()
	else:
		shell = SHELL_SCENE.instantiate() as GameShell
		shell.settings_path = path
		shell.port = port
		get_tree().root.add_child.call_deferred(shell)
		await shell.ready
		await _host()
	_finish("", true)


func check(ok: bool, what: String) -> bool:
	print("PHONECOOP %s %s" % ["ok" if ok else "BAD", what])
	bad += 0 if ok else 1
	return ok


func _finish(what: String, ok: bool) -> void:
	if not what.is_empty():
		check(ok, what)
	print("PHONECOOP done %d" % bad)
	get_tree().quit(1 if bad > 0 else 0)


func _until(what: String, happens: Callable, seconds: float = 30.0) -> bool:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if happens.call():
			return check(true, what)
		await get_tree().process_frame
	return check(false, what)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _host() -> void:
	shell.start_host()
	var session: CoopSession = shell.session
	if not await _until("the phone is in the lobby", func() -> bool: return session.roster.size() == 2):
		return
	await _wait(0.5)
	check(session.begin_run(), "the run begins")
	if not await _until("the run is on", func() -> bool: return shell.flow == GameShell.Flow.RUN and is_instance_valid(shell.hud)):
		return
	var others := func() -> Array: return session.peer_ids().filter(func(peer: int) -> bool: return peer != 1)
	var body: PlayerBody = session.body(others.call()[0])
	var from: Vector2 = body.global_position
	var said: Array[int] = []
	session.quick_chat_shown.connect(func(peer: int, slot: int) -> void:
		if peer != 1:
			said.append(slot))
	var hands := Suertes.of(session)
	session.body(1).global_position = from + Vector2(20.0, 0.0)
	await _until("the phone's player dares this one", func() -> bool: return hands.dared_by == others.call()[0])
	await _wait(0.6)
	hands.ask(others.call()[0])
	await _until("and they are at it", func() -> bool: return hands.against != 0)
	await _wait(1.5)
	hands.choose(Suertes.Hand.ROCK)
	await _until("the phone showed paper", func() -> bool:
		var game: Suertes.Game = hands.game_of(others.call()[0])
		return game != null and game.hands.get(others.call()[0], Suertes.NONE) == Suertes.Hand.PAPER)
	await _until("the phone's player walks here", func() -> bool: return body.global_position.distance_to(from) > 24.0)
	await _until("and crouches here", func() -> bool: return body.is_crouching() if body.has_method(&"is_crouching") else body.intent.crouch)
	await _until("and says something", func() -> bool: return not said.is_empty())
	await _until("the phone leaves", func() -> bool: return shell.multiplayer.get_peers().is_empty())


func _touch(finger: int, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = at * frame.fit.scale
	event.pressed = down
	Input.parse_input_event(event)


func _slide(finger: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = at * frame.fit.scale
	Input.parse_input_event(event)


func _shot(called: String) -> void:
	if out.is_empty():
		return
	await RenderingServer.frame_post_draw
	get_window().get_texture().get_image().save_png(out.path_join("%s.png" % called))


func _tap(id: StringName) -> void:
	_touch(1, frame.controls.button(id).center, true)
	await _wait(0.1)
	_touch(1, frame.controls.button(id).center, false)


# a-quien-le-toca: rock, paper, scissors on the glass, with an empty hand.
func _hands_game(session: CoopSession) -> void:
	var hands := Suertes.of(session)
	var strip: InventoryStrip = shell.hud.strip
	if not await _until("the computer's player stands beside this one", func() -> bool: return strip.give_receiver() != null, 10.0):
		return
	# An empty slot, by a tap.
	var slot: Rect2 = frame.bag.slot_rect(strip.slot_count() - 1, strip.slot_count())
	var glass: Vector2 = frame.picture.position / float(frame.fit.scale) + slot.get_center()
	_touch(1, glass, true)
	await _wait(0.1)
	_touch(1, glass, false)
	await _wait(0.5)
	check(ItemUser.item_at(strip.body, strip.selected) == null, "an empty slot by a tap")
	check(frame.controls.button(&"give").useful, "the give button is bright beside a friend")
	await _shot("dare")
	await _tap(&"give")
	if not await _until("the dare is taken", func() -> bool: return hands.against == 1, 10.0):
		return
	await _wait(0.5)
	check([&"hand", &"use", &"give"].all(func(id: StringName) -> bool: return frame.controls.button(id).lit), "the three buttons light up")
	await _shot("hands")
	await _tap(&"use")
	await _wait(0.2)
	check(hands.chosen == Suertes.Hand.PAPER, "the middle one shows paper")
	await _wait(0.6)
	await _shot("waits")
	await _until("it ends", func() -> bool: return hands.against == 0, 20.0)
	await _shot("after")


func _phone() -> void:
	shell._join("127.0.0.1", port)
	if not await _until("joined and in the run", func() -> bool: return shell.flow == GameShell.Flow.RUN and is_instance_valid(shell.hud) and shell.hud.strip.body != null, 40.0):
		return
	await _wait(1.5)
	check(frame.controls.mode == TouchControls.Mode.PLAY and frame.controls.button(&"chat").shown, "the stick and the chat button show")
	var session: CoopSession = shell.session
	var body: PlayerBody = shell.hud.strip.body
	var mate: PlayerBody = session.body(1)
	check(is_instance_valid(mate), "the computer's player is here")
	await _hands_game(session)
	var from: Vector2 = body.global_position
	var rest: Vector2 = frame.controls.stick_rest()
	for way: Vector2 in [Vector2(0.0, -28.0), Vector2(-28.0, 0.0), Vector2(28.0, 0.0)]:
		_touch(0, rest, true)
		_slide(0, rest + way)
		await _wait(1.2)
		_touch(0, rest, false)
		await _wait(0.2)
		if body.global_position.distance_to(from) > 40.0:
			break
	check(body.global_position.distance_to(from) > 24.0, "the stick walks")
	_touch(1, frame.controls.button(&"crouch").center, true)
	_touch(1, frame.controls.button(&"crouch").center, false)
	await _wait(1.0)
	check(body.intent.crouch, "a tap crouches")
	var chat: Vector2 = frame.controls.button(&"chat").center
	var said: Array[int] = []
	shell.hud.wheel.phrase_picked.connect(func(slot: int) -> void: said.append(slot))
	_touch(1, chat, true)
	await _wait(0.6)
	check(shell.hud.wheel.visible, "holding the chat button opens the wheel")
	_slide(1, chat + Vector2(0.0, 34.0))
	await _wait(0.2)
	_touch(1, chat + Vector2(0.0, 34.0), false)
	await _wait(0.5)
	check(said.size() == 1 and not shell.hud.wheel.visible, "sliding to a phrase and letting go says it (%s)" % [said])
	await _wait(1.0)
	shell.back_to_title()
	await _wait(0.5)
	check(shell.flow == GameShell.Flow.TITLE, "back at the title")
