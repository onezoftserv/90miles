extends GutTest
## el-borde-es-tuyo: while somebody plays on a phone's glass both edges of the screen are the game's, and in a
## menu they are the phone's, whose "back" starts there.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)

var settings_path: String = UserTmp.path("test_el_borde_es_tuyo.cfg")
var window_size: Vector2i = Vector2i.ZERO
var told: Array = []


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


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func test_both_edges_are_asked_for_once_and_given_back() -> void:
	var edges := PhoneEdges.new()
	edges.tell = func(areas: Array[Rect2i]) -> void: told.append(areas)
	var fit := PhoneFit.new(Vector2(WIDE_PHONE))
	edges.keep(fit, false)
	assert_eq(told, [], "nothing was asked for yet")
	for i: int in 3:
		edges.keep(fit, true)
	assert_eq(told, [[Rect2i(0, 0, 120, 1080), Rect2i(2280, 0, 120, 1080)]], "a picture later it has not changed")
	edges.keep(PhoneFit.new(Vector2(2992.0, 1344.0)), true)
	assert_eq(told.size(), 2, "an open Fold, or a screen set to more pixels")
	edges.keep(fit, false)
	assert_eq(told[-1], [], "and the phone has them back")


func test_the_stick_and_every_button_by_an_edge_are_reached_from_it() -> void:
	for screen: Vector2 in [Vector2(2400.0, 1080.0), Vector2(1920.0, 1080.0), Vector2(1600.0, 720.0)]:
		var fit := PhoneFit.new(screen)
		var controls := TouchControls.new()
		add_child_autofree(controls)
		controls.set_process(false)
		controls.lay_out(fit)
		# Android's own gesture starts within 40 dp at the most, about 24 of the picture's pixels on a small phone.
		assert_gte(PhoneEdges.WIDE, 24.0)
		assert_lt(controls.stick_rest().x - TouchControls.STICK_RADIUS, PhoneEdges.WIDE, "the ring reaches into it")


func test_one_player_has_them_while_playing_and_not_in_the_menu() -> void:
	get_window().size = WIDE_PHONE
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	frame.edges.tell = func(areas: Array[Rect2i]) -> void: told.append(areas.size())
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	await _frames(3)
	assert_eq(told, [], "the title's are the phone's")
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	await _frames(4)
	assert_eq(frame.shell.session.peer_ids().size(), 1)
	assert_eq(told, [2])
	frame.go_back()
	await _frames(8)
	assert_eq(frame.controls.mode, TouchControls.Mode.MENU)
	assert_eq(told, [2, 0])
	frame.go_back()
	await _frames(8)
	assert_eq(told, [2, 0, 2], "back in play")
	frame.put_glass(false)
	await _frames(2)
	assert_eq(told, [2, 0, 2, 0], "with a gamepad no thumb is there")
