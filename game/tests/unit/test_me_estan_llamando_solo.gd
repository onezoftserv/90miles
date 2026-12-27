extends GutTest
## me-estan-llamando with exactly 1 player at this machine: alone a call tells nobody and changes nothing; a
## friend's phone that was away for long joins again by itself and one that was not does not; the window of a
## host's call takes nothing for a "leave"; and how ENet's patience is stretched and given back.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const LOST_SCENE: PackedScene = preload("res://scenes/ui/host_lost_screen.tscn")

var settings_path: String = UserTmp.path("test_me_estan_llamando.cfg")
var _shell: GameShell = null
var _now: float = 1000.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = settings_path
	add_child(_shell)


func after_each() -> void:
	_shell._end_run()
	_shell.free()
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	NetManager.leave()
	WeatherManager.stop()
	get_tree().paused = false
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _call() -> PhoneCall:
	var made := PhoneCall.new()
	made.clock = func() -> float: return _now
	return made


func test_alone_a_call_tells_nobody() -> void:
	_shell.start_solo()
	var call := _call()
	var body := _shell.session.body(1)
	call.leave(_shell)
	assert_false(_shell.session.is_away(1))
	_now += 600.0
	call.come_back(_shell)
	assert_eq(_shell.flow, GameShell.Flow.RUN, "the run is where it was")
	assert_eq(_shell.session.body(1), body)
	assert_false(body.downed)
	assert_null(_shell.away_screen)
	assert_false(_shell.join_again(), "there is nobody's game to join again")


func test_away_for_long_a_friend_joins_again_by_itself() -> void:
	_shell.start_solo()
	var target := NetJoinTarget.at_address("127.0.0.1", 1)
	_shell._request = NetRequest.new(NetRequest.Kind.JOIN, 0, target)
	var call := _call()
	call.come_back(_shell)
	assert_eq(_shell.flow, GameShell.Flow.RUN, "it was never away")
	call.leave(_shell)
	_now += PhoneCall.SHORT_S - 1.0
	call.leave(_shell)
	call.come_back(_shell)
	assert_eq(_shell.flow, GameShell.Flow.RUN, "a short look goes on with the same line")
	call.leave(_shell)
	_now += PhoneCall.SHORT_S
	call.come_back(_shell)
	var join := _shell.screen as JoinScreen
	assert_not_null(join, "the join screen says how it goes")
	assert_eq(join.address_field.text, "127.0.0.1:1", "the same host")
	assert_eq(_shell._request.target, target)
	join.back_requested.emit()
	assert_eq(_shell.flow, GameShell.Flow.TITLE)
	assert_false(_shell.join_again())


# al-alcance-del-dedo: with the host's phone away too there is nobody to answer a join.
func test_away_for_long_with_the_host_away_too_it_waits_and_joins_once() -> void:
	_shell.start_solo()
	_shell._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	var session: CoopSession = _shell.session
	session.host_away = true
	session.host_away_changed.emit()
	var call := _call()
	for time: int in 2:
		call.leave(_shell)
		_now += PhoneCall.SHORT_S
		call.come_back(_shell)
		assert_eq(_shell.flow, GameShell.Flow.RUN, "it waits with the others")
		assert_not_null(_shell.away_screen)
	assert_eq(_shell.session, session)
	session.host_away = false
	session.host_away_changed.emit()
	assert_eq(_shell.session, session, "not inside the session's own signal")
	await wait_process_frames(1)
	assert_null(_shell.away_screen)
	assert_not_null(_shell.screen as JoinScreen, "and then it joins again")
	assert_eq(_shell._was_in, "127.0.0.1:1", "nobody answering is not taken for a firewall")


func test_a_run_the_host_kept_or_gave_up_is_not_joined_again() -> void:
	for word: StringName in [&"put_away", &"called_off"]:
		_shell.back_to_title()
		await wait_process_frames(2)
		_shell.start_solo()
		_shell._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
		_shell.session.set(word, true)
		var call := _call()
		call.leave(_shell)
		_now += 600.0
		call.come_back(_shell)
		assert_eq(_shell.flow, GameShell.Flow.RUN, "%s: heard, and the line is about to go" % word)
		_shell._on_host_lost()
		assert_not_null(_shell.host_lost_screen)
		call.leave(_shell)
		_now += 600.0
		call.come_back(_shell)
		assert_eq(_shell.flow, GameShell.Flow.HOST_LOST, "%s: the window that says so stays" % word)
		assert_not_null(_shell.host_lost_screen)


func test_the_phone_says_it_leaves_and_that_it_is_back() -> void:
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	frame.call.clock = func() -> float: return _now
	frame.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_eq(frame.call._left_at, -1.0, "the notices pulled down do not stop the game")
	frame.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_eq(frame.call._left_at, _now)
	frame.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert_eq(frame.call._left_at, -1.0)


func test_the_window_of_a_call_leaves_only_by_its_button() -> void:
	var window := LOST_SCENE.instantiate() as HostLostScreen
	add_child_autofree(window)
	watch_signals(window)
	window.tell_away()
	assert_false(window.back_button.visible)
	assert_null(get_viewport().gui_get_focus_owner())
	for action: StringName in [&"ui_cancel", &"ui_accept"]:
		_press(action)
	window.back_button.show()
	_press(&"ui_accept")
	assert_signal_not_emitted(window, "back_requested", "nothing pressed by habit leaves")
	_press(&"ui_cancel")
	assert_eq(get_viewport().gui_get_focus_owner(), window.back_button, "looked for, the button is found")
	assert_signal_not_emitted(window, "back_requested")
	_press(&"ui_accept")
	assert_signal_emitted(window, "back_requested")


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		get_viewport().push_input(event)


func test_patience_lasts_as_long_again_as_the_call() -> void:
	var patience := LinePatience.new()
	var line := OfflineMultiplayerPeer.new()
	patience.wait(line, false)
	assert_eq(patience._left_s, 0.0, "nobody was away")
	patience.wait(line, true)
	for second: int in 40:
		patience.step(line, 1.0)
	assert_eq(patience.waited_s, 40.0)
	patience.wait(line, false)
	assert_eq(patience._left_s, 40.0 + LinePatience.SETTLE_S)
	for second: int in 60:
		patience.step(line, 1.0)
	assert_lte(patience._left_s, 0.0)
	assert_gt(LinePatience.STRETCHED_MS, int(CoopSession.AWAY_S * 2000.0), "ENet's last question may be out that long")
	patience.wait(line, true)
	assert_eq(patience.waited_s, 0.0, "each call is counted by itself")


func test_every_line_is_said_in_english_too() -> void:
	Habla.set_locale("en")
	for line: String in [HostLostScreen.AWAY_TITLE, HostLostScreen.AWAY, HostLostScreen.AWAY_NEXT, HostLostScreen.AWAY_LEAVE, TeammateBlock.AWAY_WORD]:
		assert_ne(Habla.t(line), line)
	Habla.set_locale("es")


# toc-toc: in by a message, no door ever opened by itself, and after a call the way back is the same one.
func test_after_a_call_a_friend_from_another_house_goes_back_the_way_they_came() -> void:
	var call := _call()
	_shell.start_solo()
	var way_in := NetJoinTarget.at_address("198.51.100.7", 7780)
	way_in.from_port = NetHarness.port_of_a_friend()
	_shell._request = NetRequest.new(NetRequest.Kind.JOIN, 0, way_in)
	_shell._way_in = way_in
	call.leave(_shell)
	_now += PhoneCall.SHORT_S
	call.come_back(_shell)
	assert_eq(_shell._request.target, way_in, "out of the port the host calls at")
	NetManager._fail_join(NetFailure.Reason.NO_ANSWER_OUTSIDE, [7780])
	var join := _shell.screen as JoinScreen
	assert_eq(join.status.text, JoinScreen.NOT_BACK_YET)
	assert_eq(get_viewport().gui_get_focus_owner(), join.connect_button)
	join.connect_button.pressed.emit()
	assert_eq(_shell._request.target, way_in)
