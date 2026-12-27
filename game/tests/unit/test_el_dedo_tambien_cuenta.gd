extends GutTest
## el-dedo-tambien-cuenta: on a phone any finger on the glass says that somebody is there, also one that drags the map
## or lands beside the picture, and the one that answers "¿Sigues ahí?" does nothing else. What a call is and what
## becomes of who does not answer is in test_seguir_sin_net.gd.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const HOST: int = CoopSession.HOST_ID
const PAPO: int = 7
const LONG_S: float = 60.0

var settings_path: String = UserTmp.path("test_el_dedo_tambien_cuenta.cfg")
var window_size: Vector2i = Vector2i.ZERO
var frame: PhoneFrame = null
var _felt: Array[Vector2] = []


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()
	_felt.clear()
	PhoneShake.motor = func(ms: int, strength: float) -> void: _felt.append(Vector2(ms, strength))


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	PhoneShake.motor = Input.vibrate_handheld
	PadShake.on = true
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Habla.set_locale("es")
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	WeatherManager.stop()
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A run on a phone: of one, or with Papo in it, and then with the window that calls whoever is away.
func _open(with_papo: bool, screen: Vector2i = Vector2i(2400, 1080)) -> void:
	get_window().size = screen
	frame = FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	await _frames(2)
	(frame.shell.screen as TitleScreen).solo_requested.emit()
	await FingerChecks.loaded(frame)
	if with_papo:
		frame.shell.session._add_player(PAPO)
		var moon := LunaCall.new()
		moon.hud = frame.shell.hud
		frame.shell.hud.luna = moon
		frame.shell.hud.add_child(moon)
	await _frames(2)


func _frames(count: int) -> void:
	for index: int in count:
		await get_tree().process_frame


# A finger at `at`, in the glass's own pixels.
func _touch(at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = down
	Input.parse_input_event(event)
	await _frames(2)


func _slide(at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.position = at
	Input.parse_input_event(event)
	await _frames(2)


func _on_glass(at: Vector2) -> Vector2:
	return frame.picture.position + at * frame.fit.scale


func _still_s() -> float:
	return frame.shell.session._idle._still_s.get(HOST, 0.0)


func _long_still() -> void:
	frame.shell.session._idle._still_s[HOST] = LONG_S
	SeguirSin.of(frame.shell.session)._said_s = INF


func _moon() -> LunaCall:
	return frame.shell.hud.get_node(NodePath(LunaCall.NODE_NAME)) as LunaCall


func _is_called() -> void:
	var keeper: SeguirSin = SeguirSin.of(frame.shell.session)
	# Papo is no farther than this one: the keeper would call it off by itself.
	keeper.set_process(false)
	keeper._said_s = INF
	keeper.show_call([HOST] as Array[int], PAPO)


func test_a_finger_that_drags_the_map_is_somebody() -> void:
	await _open(true)
	frame.shell.hud.pause_menu.open()
	frame.shell.hud.pause_menu.open_map()
	await _frames(3)
	var map: FingerMap = frame._map()
	assert_not_null(map)
	var middle: Vector2 = _on_glass(map.get_global_rect().get_center())
	_long_still()
	await _touch(middle, true)
	assert_lt(_still_s(), LONG_S, "the finger lands")
	_long_still()
	await _slide(middle + Vector2(30.0, 0.0))
	assert_lt(_still_s(), LONG_S, "and moves")
	await _touch(middle, false)


func test_so_is_one_beside_the_picture() -> void:
	await _open(true)
	var beside := Vector2(frame.picture.position.x / 2.0, 20.0)
	assert_gt(beside.x, 10.0, "this phone has a border")
	_long_still()
	await _touch(beside, true)
	assert_lt(_still_s(), LONG_S)
	await _touch(beside, false)


func test_the_finger_that_answers_does_nothing_else() -> void:
	await _open(true)
	var at: Vector2 = frame.controls.button(&"menu").center * frame.fit.scale
	_is_called()
	assert_eq(_moon().shows, LunaCall.Shows.CALL)
	await _touch(at, true)
	assert_eq(_moon().shows, LunaCall.Shows.NOTHING, "they are here")
	await _touch(at, false)
	assert_false(frame.shell.hud.pause_menu.visible, "and the menu stays shut")
	await _touch(at, true)
	await _touch(at, false)
	assert_true(frame.shell.hud.pause_menu.visible, "the next one opens it")


func test_solo_nobody_asks_and_the_map_is_dragged_as_ever() -> void:
	await _open(false)
	assert_null(frame.shell.hud.get_node_or_null(NodePath(LunaCall.NODE_NAME)))
	frame.shell.hud.pause_menu.open()
	frame.shell.hud.pause_menu.open_map()
	await _frames(3)
	var middle: Vector2 = _on_glass(frame._map().get_global_rect().get_center())
	await _touch(middle, true)
	await _slide(middle + Vector2(30.0, 0.0))
	assert_eq(frame._map()._fingers.size(), 1)
	await _touch(middle, false)
