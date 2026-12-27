extends GutTest
## que-duerma-la-pantalla: a phone left on a menu may put its screen out; one that is played, or that friends
## count on, may not.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const PHONE: Vector2i = Vector2i(2400, 1080)

var settings_path: String = UserTmp.path("test_que_duerma_la_pantalla.cfg")
var window_size: Vector2i = Vector2i.ZERO
var told: Array[bool] = []


func before_each() -> void:
	window_size = get_window().size
	told.clear()
	NetManager.start_solo()


func after_each() -> void:
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	Habla.set_locale("es")
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _nap() -> PhoneNap:
	var nap := PhoneNap.new()
	nap.keep_lit = func(on: bool) -> void: told.append(on)
	return nap


func test_a_menu_with_nobody_there_lets_go_once_and_a_touch_takes_it_back() -> void:
	var nap := _nap()
	for i: int in 170:
		nap.pass_time(1.0, false)
	assert_eq(told, [] as Array[bool], "a long page is still being read")
	nap.touched()
	for i: int in 179:
		nap.pass_time(1.0, false)
	assert_eq(told, [] as Array[bool], "it counts from the last touch")
	for i: int in 30:
		nap.pass_time(1.0, false)
	assert_eq(told, [false] as Array[bool])
	nap.touched()
	nap.touched()
	assert_eq(told, [false, true] as Array[bool])


func test_play_keeps_it_lit() -> void:
	var nap := _nap()
	for i: int in 400:
		nap.pass_time(1.0, true)
	assert_eq(told, [] as Array[bool])


func _frame() -> PhoneFrame:
	get_window().size = PHONE
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	frame.nap = _nap()
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	return frame


# As if nobody had touched it for all that time.
func _left_alone(frame: PhoneFrame) -> void:
	frame.nap._still_s = PhoneNap.LEFT_ALONE_S
	await wait_process_frames(2)


func test_one_player_alone_the_title_and_the_menu_sleep_and_the_run_does_not() -> void:
	var frame := _frame()
	await _left_alone(frame)
	assert_eq(told, [false] as Array[bool], "the title")
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	get_window().window_input.emit(tap)
	assert_eq(told, [false, true] as Array[bool])
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	await wait_process_frames(4)
	assert_eq(frame.shell.session.peer_ids().size(), 1)
	await _left_alone(frame)
	assert_eq(told, [false, true] as Array[bool], "somebody who watches the sea is playing")
	frame.go_back()
	await wait_process_frames(8)
	assert_eq(frame.controls.mode, TouchControls.Mode.MENU)
	await _left_alone(frame)
	assert_eq(told, [false, true, false] as Array[bool], "the pause menu")


func test_a_phone_that_hosts_stays_lit() -> void:
	var frame := _frame()
	frame.shell.port = 0
	frame.shell.start_host()
	await wait_process_frames(4)
	assert_eq(frame.shell.flow, GameShell.Flow.LOBBY)
	await _left_alone(frame)
	assert_eq(told, [] as Array[bool], "friends are on their way")


# The window of "Toc, toc" of a friend alone, after a public address that did not answer.
func _knock(frame: PhoneFrame) -> TocTocScreen:
	frame.shell.show_join()
	(frame.shell.screen as JoinScreen).address_field.text = "203.0.113.5:7780"
	(frame.shell.screen as JoinScreen).ask_knock()
	var knock: TocTocScreen = (frame.shell.screen as JoinScreen).knock_screen
	knock.copy = func(_text: String) -> void: pass
	return knock


# toc-toc: a message to the host is good for ten minutes, and a phone that goes dark answers nobody.
func test_a_phone_that_waits_to_be_let_in_stays_lit() -> void:
	var frame := _frame()
	var knock := _knock(frame)
	await _left_alone(frame)
	assert_eq(told, [false] as Array[bool], "nothing was sent yet")
	frame.nap.touched()
	knock.field.text = "198.51.100.7"
	assert_true(knock.give())
	assert_false(NetManager.is_online())
	await _left_alone(frame)
	assert_eq(told, [false, true] as Array[bool], "the host may paste it at any moment")
	knock.back_requested.emit()
	await _left_alone(frame)
	assert_eq(told, [false, true, false] as Array[bool], "nobody is waited for any more")


# toc-toc-en-el-telefono: back from the chat, one back too many would throw away the message the host has.
func test_the_first_back_at_the_door_says_what_it_would_cost_and_the_second_goes() -> void:
	var frame := _frame()
	var knock := _knock(frame)
	var join := frame.shell.screen as JoinScreen
	await wait_process_frames(2)
	knock.field.text = "198.51.100.7"
	assert_true(knock.give())
	frame.go_back()
	await wait_process_frames(4)
	assert_eq(join.knock_screen, knock, "still at the door")
	assert_eq(knock.status.text, PhoneNet.STILL_WAITING)
	assert_true(frame.shell.is_joining())
	# To the chat once more, and once more a back too many.
	knock.notification(NOTIFICATION_APPLICATION_PAUSED)
	assert_eq(knock.status.text, TocTocScreen.WAITING)
	frame.go_back()
	await wait_process_frames(4)
	assert_eq(join.knock_screen, knock, "every trip has its own warning")
	assert_eq(knock.status.text, PhoneNet.STILL_WAITING)
	frame.go_back()
	await wait_process_frames(4)
	assert_null(join.knock_screen)
	assert_false(frame.shell.is_joining())


func test_with_nothing_sent_one_back_is_enough() -> void:
	var frame := _frame()
	_knock(frame)
	var join := frame.shell.screen as JoinScreen
	await wait_process_frames(2)
	frame.go_back()
	await wait_process_frames(4)
	assert_null(join.knock_screen)


func test_on_the_phones_own_data_the_door_says_to_find_a_wifi() -> void:
	var frame := _frame()
	var knock := _knock(frame)
	var networks: Array[PackedStringArray] = [PackedStringArray()]
	knock._router.networks = func() -> PackedStringArray: return networks[0]
	knock.router_button.grab_focus()
	frame._watch_network()
	assert_false(knock.router_button.visible, "no router to ask")
	assert_eq(knock.router_line.text, PhoneNet.BY_DATA)
	assert_eq(knock.get_viewport().gui_get_focus_owner(), knock.copy_button)
	assert_false(knock.copy_button.disabled, "it gets a few of them in all the same")
	networks[0] = PackedStringArray(["192.168.1.20"])
	frame._watch_network()
	assert_true(knock.router_button.visible, "the phone found a Wi-Fi")
	assert_eq(knock.router_line.text, TocTocScreen.ROUTER_LINES[RouterPort.State.CLOSED])
	for line: String in [PhoneNet.BY_DATA, PhoneNet.STILL_WAITING]:
		Habla.set_locale("en")
		assert_ne(tr(line), line, "said in English too")
		Habla.set_locale("es")


func test_a_computer_asks_nobody_twice_and_knows_no_phone_data() -> void:
	var frame := _frame()
	var knock := _knock(frame)
	knock._router.networks = func() -> PackedStringArray: return PackedStringArray()
	TouchNames.on = false
	knock.look_again()
	assert_true(knock.router_button.visible)
	assert_eq(knock.router_line.text, TocTocScreen.ROUTER_LINES[RouterPort.State.CLOSED])
	knock.field.text = "198.51.100.7"
	assert_true(knock.give())
	var back := InputEventAction.new()
	back.action = &"ui_cancel"
	back.pressed = true
	knock._unhandled_input(back)
	assert_null((frame.shell.screen as JoinScreen).knock_screen, "Esc closes, as ever")


func test_after_ten_minutes_a_phone_reads_to_send_another() -> void:
	_frame()
	for locale: String in Habla.LOCALES:
		var line: String = NetManager.failure_text(NetFailure.Reason.NOBODY_CALLED, [], locale)
		assert_true(line.contains("manda otro") or line.contains("send another"), line)
		assert_true(line.contains("Wi-Fi"), "the router's button is there only on one: %s" % line)
		assert_false(line.contains("copia") or line.contains("copy"), line)
