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
