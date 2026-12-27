extends GutTest
## suena-y-tiembla: a phone shakes with the bell that asks whether its player is still there. What a call is and what
## becomes of who doesn't answer is in test_seguir_sin_net.gd.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const HOST: int = CoopSession.HOST_ID
const PAPO: int = 7

var settings_path: String = UserTmp.path("test_suena_y_tiembla.cfg")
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
		frame.shell.hud.add_child(moon)
	await _frames(2)


func _frames(count: int) -> void:
	for index: int in count:
		await get_tree().process_frame


func _moon() -> LunaCall:
	return frame.shell.hud.get_node(NodePath(LunaCall.NODE_NAME)) as LunaCall


func _is_called() -> void:
	var keeper: SeguirSin = SeguirSin.of(frame.shell.session)
	# Papo is no farther than this one: the keeper would call it off by itself.
	keeper.set_process(false)
	keeper._said_s = INF
	keeper.show_call([HOST] as Array[int], PAPO)


func test_the_phone_shakes_with_the_bell_unless_told_not_to() -> void:
	await _open(true)
	_felt.clear()
	_is_called()
	_moon()._process(0.1)
	assert_eq(_felt, [Vector2(LunaCall.BUZZ_S * 1000.0, 1.0)] as Array[Vector2])
	_moon()._process(LunaCall.BELL_EVERY_S)
	assert_eq(_felt.size(), 2)
	PadShake.on = false
	_moon()._process(LunaCall.BELL_EVERY_S)
	assert_eq(_felt.size(), 2)
	PadShake.on = true
	TouchNames.on = false
	_moon()._process(LunaCall.BELL_EVERY_S)
	assert_eq(_felt.size(), 2, "a computer only rings")
	TouchNames.on = true
	TouchNames.away = true
	assert_false(TouchNames.glass(), "played with a gamepad or keys")
	_moon()._process(LunaCall.BELL_EVERY_S)
	assert_eq(_felt.size(), 3, "it is the phone on the table that shakes all the same")
	TouchNames.away = false


func test_solo_has_no_such_window() -> void:
	await _open(false)
	assert_null(frame.shell.hud.get_node_or_null(NodePath(LunaCall.NODE_NAME)))
	assert_eq(_felt.size(), 0)
