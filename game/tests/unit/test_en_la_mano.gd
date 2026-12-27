extends GutTest
## en-la-mano: the phone shakes with what shakes a gamepad, reads no line about keys, a gamepad or a computer, and
## the time a call takes is no part of the run's length. Everything here is 1 player, offline.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const COMFORT: PackedScene = preload("res://scenes/shell/comfort_screen.tscn")
const WIDE_PHONE: Vector2 = Vector2(2400.0, 1080.0)
const NOT_ON_A_PHONE: String = "(?i)\\b(teclas?|teclado|mandos?|computadoras?|windows|rat[oó]n|clic|f11|keys?|keyboard|controller|gamepad|computers?|mouse|click)\\b"
## Lines about keys that a phone never shows, by the window they are in.
const NEVER_SHOWN: Array[String] = [
	# Ajustes: the row of a computer's window.
	"Pantalla completa (F11)",
	# Controles: the columns and the button that a phone leaves out, and the window behind it.
	"Teclado", "Mando", "Cambiar teclas", "Pulsa la tecla para: %s", "Mando: automático",
	# The lobby and its invitation: PhoneNet has a phone's own.
	"Esta computadora no está en ninguna red: nadie podrá unirse.", "esta computadora",
	"Eso vale en la misma casa. Si Windows pregunta por la red, dale permiso al juego.",
	"Si Windows pregunta por la red, dale permiso al juego. Para abrirlo a mano: el puerto UDP %d para %s, en la página de tu router, que suele ser %s.",
	# toc-toc: only where Windows' firewall can be read (WindowsDoor).
	"Verlo en Windows",
	"Windows no deja entrar a nadie a este juego. Ve a «Permitir una aplicación a través del firewall» y marca las dos casillas de 90 Millas.",
	"Windows deja entrar a tus amigos en unas redes y en otras no. Si no entra nadie, ve a «Permitir una aplicación a través del firewall» y marca las dos casillas de 90 Millas.",
]

var settings_path: String = UserTmp.path("test_en_la_mano.cfg")
var window_size: Vector2i = Vector2i.ZERO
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


func _frame() -> PhoneFrame:
	get_window().size = Vector2i(WIDE_PHONE)
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	return frame


func _frames(count: int) -> void:
	for index: int in count:
		await get_tree().process_frame


# --- the shake --------------------------------------------------------------------------------------

func test_the_phone_shakes_with_a_hit_and_a_softer_one_is_shorter() -> void:
	add_child_autofree(PadShake.new())
	PadShake.shake(Vector2(0.3, 1.0), 0.3)
	assert_eq(_felt.size(), 0, "a computer has nothing to shake but its gamepad")
	TouchNames.on = true
	PadShake.shake(Vector2(0.3, 1.0), 0.3)
	PadShake.shake(Vector2(0.1, 0.4), 0.3)
	PadShake.shake(Vector2(0.7, 0.0), 0.3)
	PadShake.shake(Vector2(0.05, 0.05), 0.3)
	assert_eq(_felt.size(), 3, "one too soft to feel is left alone")
	assert_eq(_felt[0], Vector2(300.0, 1.0))
	assert_almost_eq(_felt[1].y, 0.4, 0.001)
	assert_lt(_felt[1].x, _felt[0].x)
	assert_almost_eq(_felt[2].y, 0.7 * PhoneShake.LIGHT_SHARE, 0.001, "the light motor is felt less")
	AudioManager.sfx_played.emit(&"hurt_big")
	assert_eq(_felt.size(), 4, "what happens to the player is felt")
	AudioManager.sfx_played.emit(&"footstep")
	PadShake.on = false
	PadShake.shake(Vector2.ONE, 0.3)
	assert_eq(_felt.size(), 4)


func test_comodidad_turns_it_off_and_on_whoever_shakes() -> void:
	var frame := _frame()
	var comfort := COMFORT.instantiate() as ComfortScreen
	frame.shell.add_child(comfort)
	comfort.changed.connect(func() -> void: PadShake.on = frame.shell.settings.vibration)
	comfort.ask(frame.shell.settings)
	assert_eq(tr(comfort.vibration_box.text), "Vibración")
	comfort.vibration_box.button_pressed = false
	comfort.vibration_box.button_pressed = true
	assert_eq(_felt.size(), 1, "felt as it is turned on")


# --- the words --------------------------------------------------------------------------------------

func test_a_phones_words_come_first_and_the_shared_ones_come_back() -> void:
	var line: String = "Vibración del mando"
	Habla.set_locale("en")
	assert_eq(Habla.t(line), "Gamepad vibration")
	var frame := _frame()
	Habla.set_locale("en")
	assert_eq(Habla.t(line), "Vibration")
	assert_eq(Habla.t("Volver"), "Back", "every other line is the game's")
	assert_eq(HudText.load_default().line(&"rest_get_up", "en"), "Tap to get up")
	Habla.set_locale("es")
	assert_eq(Habla.t(line), "Vibración")
	assert_eq(HudText.load_default().line(&"rest_get_up", "es"), "Toca pa' levantarte")
	assert_string_contains(NetManager.failure_text(NetFailure.Reason.PORT_UNAVAILABLE, [7777], "es"), "7777. Si hay otra partida abierta en este teléfono")
	remove_child(frame)
	assert_eq(Habla.t(line), line)
	assert_eq(HudText.load_default().line(&"rest_get_up", "es"), "Cualquier tecla o botón pa' levantarte")
	assert_string_contains(NetManager.failure_text(NetFailure.Reason.PORT_UNAVAILABLE, [7777], "es"), "esta computadora")
	Habla.set_locale("en")
	assert_eq(Habla.t(line), "Gamepad vibration")
	add_child(frame)


func test_no_line_a_phone_reads_names_a_key_a_gamepad_or_a_computer() -> void:
	var menus: Translation = TranslationServer.find_translations("en", true)[0]
	var known: PackedStringArray = _messages()
	assert_gt(known.size(), 300)
	assert_gt(menus.get_message_count(), 0)
	for line: String in PhoneWords.MENUS:
		assert_true(known.has(line), "nobody says this any more: %s" % line)
	for line: String in NEVER_SHOWN:
		assert_true(known.has(line), "nobody says this any more: %s" % line)
	_frame()
	var names := RegEx.create_from_string(NOT_ON_A_PHONE)
	for locale: String in Habla.LOCALES:
		Habla.set_locale(locale)
		for line: String in known:
			if not NEVER_SHOWN.has(line):
				assert_null(names.search(Habla.t(line)), Habla.t(line))
		for key: StringName in HudText.load_default().lines:
			var said: String = HudText.load_default().line(key, locale)
			assert_null(names.search(said), "%s: %s" % [key, said])
	# Why a connection failed may name the friend's computer, never this one.
	for pair: PackedStringArray in NetManager.table.failure_texts.values():
		assert_false(pair[0].contains("esta computadora") or pair[1].contains("this computer"), pair[0])


# The Spanish of every menu line that has an English one.
func _messages() -> PackedStringArray:
	var found := PackedStringArray()
	var file := FileAccess.open("res://locale/en.po", FileAccess.READ)
	while not file.eof_reached():
		var line: String = file.get_line()
		if line.begins_with("msgid \"") and line.length() > 8:
			found.append(line.trim_prefix("msgid \"").trim_suffix("\"").c_unescape())
	return found


func test_alone_a_tap_or_the_stick_gets_the_player_up_as_the_line_says() -> void:
	var frame := _frame()
	frame.shell.start_solo()
	await _frames(3)
	WeatherManager.stop()
	var session: CoopSession = frame.shell.session
	var body := session.body(1)
	var keeper := session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.rate_sink = func(_rate: float) -> void: pass
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	body.global_position = session.to_global(IslandLayout.cell_center(frame.shell.travel.island.built.shelter_cells[0]))
	for by_stick: bool in [false, true]:
		assert_eq(keeper.rest_for(1), RestKeeper.Note.NONE)
		await _frames(2)
		assert_eq(keeper.state_of(1), RestKeeper.State.SLEEP)
		if by_stick:
			frame.controls.press(4, frame.controls.stick_rest())
			frame.controls.drag(4, frame.controls.stick_rest() + Vector2(0.0, 30.0))
		else:
			_touch(frame, Vector2(320.0, 180.0), true)
		for step: int in 4:
			await get_tree().physics_frame
		assert_eq(keeper.state_of(1), RestKeeper.State.AWAKE, "the stick" if by_stick else "a tap")
		frame.controls.release(4)
		_touch(frame, Vector2(320.0, 180.0), false)
		await _frames(4)
	assert_eq(frame._picture_finger, -1)


# al-alcance-del-dedo: a thumb that only rests where it always does, and one on a button that a gamepad pulls and does not press.
func test_alone_a_still_tap_on_the_stick_or_on_a_button_gets_the_player_up_and_presses_nothing() -> void:
	var frame := _frame()
	frame.shell.start_solo()
	await _frames(3)
	WeatherManager.stop()
	var session: CoopSession = frame.shell.session
	var body := session.body(1)
	var keeper := session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.rate_sink = func(_rate: float) -> void: pass
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	body.global_position = session.to_global(IslandLayout.cell_center(frame.shell.travel.island.built.shelter_cells[0]))
	var sent: Array[InputEvent] = []
	var send: Callable = frame.controls.send
	frame.controls.send = func(event: InputEvent) -> void:
		sent.append(event)
		send.call(event)
	for id: StringName in [&"", &"attack", &"crouch", &"hand", &"use", &"map", &"menu"]:
		assert_eq(keeper.rest_for(1), RestKeeper.Note.NONE, id)
		await _frames(2)
		assert_eq(keeper.state_of(1), RestKeeper.State.SLEEP, id)
		assert_eq(frame.controls.mode, TouchControls.Mode.PLAY)
		sent.clear()
		var at: Vector2 = frame.controls.stick_rest() if id == &"" else frame.controls.button(id).center
		var on_picture: Vector2 = (at * frame.fit.scale - frame.picture.position) / frame.fit.scale
		_touch(frame, on_picture, true)
		for step: int in 4:
			await get_tree().physics_frame
		_touch(frame, on_picture, false)
		await _frames(4)
		var opens: bool = id in [&"map", &"menu"]
		assert_eq(keeper.state_of(1), RestKeeper.State.SLEEP if opens else RestKeeper.State.AWAKE, "a tap on %s" % id)
		assert_false(body.player_input.keeps_crouch(), id)
		assert_eq(frame.shell.hud.pause_menu.visible, opens, "%s opens" % id)
		assert_eq(sent.is_empty(), not opens, "%s: %s" % [id, sent])
		if opens:
			frame.shell.hud.pause_menu.resume()
			await _frames(4)
			keeper.ask_wake()
			await _frames(2)
			assert_eq(keeper.state_of(1), RestKeeper.State.AWAKE)


func test_the_first_page_names_no_button_to_run_with_on_the_glass() -> void:
	var text := HudText.load_default()
	for locale: String in Habla.LOCALES:
		Habla.set_locale(locale)
		var with_a_pad: String = LibretaKeeper.how_to_play_text(text, locale, InputLabels.Device.GAMEPAD)
		TouchNames.on = true
		var on_glass: String = LibretaKeeper.how_to_play_text(text, locale, InputLabels.Device.GAMEPAD)
		TouchNames.away = true
		assert_eq(LibretaKeeper.how_to_play_text(text, locale, InputLabels.Device.GAMEPAD), with_a_pad, "with a gamepad in hand it is the gamepad's page")
		TouchNames.away = false
		TouchNames.on = false
		assert_false(on_glass.contains("%s"), on_glass)
		assert_eq(on_glass.count("["), with_a_pad.count("[") - 1, on_glass)
		assert_string_contains(on_glass, "sin soltarla, trabajar" if locale == "es" else "hold it to work")
		# As a phone is set from its first launch: there letting go stops nothing.
		PlayerInput.one_press = true
		assert_eq(LibretaKeeper.how_to_play_text(text, locale, InputLabels.Device.GAMEPAD), with_a_pad, "a computer's page is the same with it")
		TouchNames.on = true
		var with_one_press: String = LibretaKeeper.how_to_play_text(text, locale, InputLabels.Device.GAMEPAD)
		TouchNames.on = false
		PlayerInput.one_press = false
		assert_eq(with_one_press.count("["), on_glass.count("["), with_one_press)
		assert_string_contains(with_one_press, "trabajar con un toque" if locale == "es" else "one tap to pick up, open or work")
		for page: String in [on_glass, with_one_press]:
			assert_string_contains(page, "fuera del aro, correr" if locale == "es" else "past the ring, run")
			for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
				Letra.size = size
				assert_lte(Letra.wrap(page, SignNote.snug_width(page, text.line(&"controls_header", locale))).size(), LibretaCard.MAX_LINES, page)
			Letra.size = Letra.Size.NORMAL


func _touch(frame: PhoneFrame, at: Vector2, down: bool) -> void:
	var touch := InputEventScreenTouch.new()
	touch.position = frame.picture.position + at * frame.fit.scale
	touch.pressed = down
	get_window().push_input(touch, true)


# --- the time away ----------------------------------------------------------------------------------

func test_alone_the_time_of_a_call_is_not_played() -> void:
	var frame := _frame()
	var now: Array[float] = [1000.0]
	frame.shell.clock = func() -> float: return now[0]
	frame.call.clock = func() -> float: return now[0]
	frame.shell.start_solo()
	now[0] += 60.0
	assert_almost_eq(frame.shell._run_age(), 60.0, 0.01)
	frame.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	now[0] += 600.0
	frame.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert_almost_eq(frame.shell._run_age(), 60.0, 0.01, "ten minutes of a call are not played")
	now[0] += 5.0
	assert_almost_eq(frame.shell._run_age(), 65.0, 0.01)
	frame.shell.leave_out(5.0)
	assert_almost_eq(frame.shell._run_age(), 60.0, 0.01)
