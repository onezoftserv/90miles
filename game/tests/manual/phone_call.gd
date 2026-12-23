extends "res://tests/manual/phone_coop.gd"
## me-estan-llamando: a phone in a run with a friend's computer leaves the game for a call and comes back, in two
## programs. While it is away the phone's program does nothing at all, as Android stops it. In two shells, the
## phone joining or hosting:
##   godot --headless --path game res://tests/manual/phone_call.tscn -- --mode=host --port=7841 --call=40
##   godot --headless --path game res://tests/manual/phone_call.tscn -- --mode=phone --port=7841 --call=40
## or --mode=phone_host with --mode=friend. It says how long each thing took.

const TO_NOTICE_S: float = 2.0

var call_s: int = 40


func _enter_tree() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--call="):
			call_s = int(arg.trim_prefix("--call="))
	deadline_s = 120.0 + 2.0 * call_s


func _in_run() -> bool:
	return shell.flow == GameShell.Flow.RUN and is_instance_valid(shell.hud) and shell.hud.strip.body != null and shell.session.peer_ids().size() == 2


func _friend_of(session: CoopSession) -> int:
	for peer: int in session.peer_ids():
		if peer != session.multiplayer.get_unique_id():
			return peer
	return 0


# Says `what` happened and how long after `since_ms`.
func _timed(what: String, since_ms: int, happens: Callable, seconds: float) -> bool:
	var ok: bool = await _until(what, happens, seconds)
	print("PHONECOOP    after %.1f s" % ((Time.get_ticks_msec() - since_ms) / 1000.0))
	return ok


# The phone's program stops, and goes on.
func _take_the_call() -> void:
	frame.notification(NOTIFICATION_APPLICATION_PAUSED)
	OS.delay_msec(call_s * 1000)
	frame.notification(NOTIFICATION_APPLICATION_RESUMED)


# Walks this program's player for a moment.
func _walk() -> void:
	var event := InputEventAction.new()
	event.action = &"move_left"
	event.pressed = true
	Input.parse_input_event(event)
	await _wait(1.0)
	event = event.duplicate() as InputEventAction
	event.pressed = false
	Input.parse_input_event(event)


func _open_run() -> bool:
	shell.port = port
	shell.start_host()
	if not await _until("the friend is in the lobby", func() -> bool: return shell.session.roster.size() == 2):
		return false
	await _wait(0.5)
	check(shell.session.begin_run(), "the run begins")
	return await _until("the run is on", _in_run)


# The friend's body moves here, which only what they send now can do.
func _sees_them_walk(since_ms: int, body: PlayerBody) -> void:
	var from: Vector2 = body.global_position
	await _timed("and walks", since_ms, func() -> bool: return is_instance_valid(body) and body.global_position.distance_to(from) > 8.0, 45.0)


# A computer hosts, a phone is away.
func _host() -> void:
	if friend:
		await _wait_for_the_host()
		return
	if not await _open_run():
		return
	var session: CoopSession = shell.session
	var body: PlayerBody = session.body(_friend_of(session))
	if not await _until("the phone says it leaves", func() -> bool: return session.is_away(_friend_of(session)), 20.0):
		return
	var left: int = Time.get_ticks_msec()
	await _timed("the phone is back", left, func() -> bool: return not session.is_dropped(_friend_of(session)), call_s + 45.0)
	check(session.body(_friend_of(session)) == body, "in the same body")
	await _sees_them_walk(left, body)
	await _until("the phone leaves", func() -> bool: return session.multiplayer.get_peers().is_empty(), 20.0)


# A phone that joined, or that hosts.
func _phone() -> void:
	if hosts:
		await _phone_hosts()
		return
	shell._join("127.0.0.1", port)
	if not await _until("joined and in the run", _in_run, 40.0):
		return
	await _wait(3.0)
	_take_the_call()
	var back: int = Time.get_ticks_msec()
	await get_tree().process_frame
	check((shell.flow == GameShell.Flow.JOIN) == (call_s >= PhoneCall.SHORT_S), "it joins again by itself only after a long call")
	if not await _timed("in the run again", back, _in_run, 40.0):
		return
	await _until("on its feet", func() -> bool: return not shell.hud.strip.body.downed, 10.0)
	await _wait(1.0)
	await _walk()
	await _wait(3.0)
	shell.back_to_title()
	await _wait(0.5)


func _phone_hosts() -> void:
	if not await _open_run():
		return
	var session: CoopSession = shell.session
	var body: PlayerBody = session.body(_friend_of(session))
	var said: Array[int] = []
	session.quick_chat_shown.connect(func(peer: int, _slot: int) -> void:
		if peer != 1:
			said.append(peer))
	await _wait(3.0)
	_take_the_call()
	var back: int = Time.get_ticks_msec()
	await _timed("the friend says something", back, func() -> bool: return not said.is_empty(), 45.0)
	check(session.multiplayer.get_peers().size() == 1 and not session.is_dropped(_friend_of(session)), "their line has held")
	await _sees_them_walk(back, body)
	# As long again: nothing asked while it was away may close the line now.
	await _wait(call_s + LinePatience.SETTLE_S + 5.0)
	check(session.multiplayer.get_peers().size() == 1 and not session.is_dropped(_friend_of(session)), "and stays")
	shell.back_to_title()
	await _wait(0.5)


# A computer in a run that a phone hosts.
func _wait_for_the_host() -> void:
	shell._join("127.0.0.1", port)
	if not await _until("joined and in the run", _in_run, 40.0):
		return
	if not await _until("the host's phone says it leaves", func() -> bool: return shell.away_screen != null, 20.0):
		return
	var left: int = Time.get_ticks_msec()
	await _timed("and that it is back", left, func() -> bool: return shell.away_screen == null, call_s + 20.0)
	check(shell.flow == GameShell.Flow.RUN, "the run goes on")
	shell.session.say(1)
	await _wait(0.5)
	await _walk()
	await _until("the host closes", func() -> bool: return shell.host_lost_screen != null, call_s + 60.0)
