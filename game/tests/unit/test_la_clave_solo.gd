extends GutTest
## la-clave with exactly 1 player, offline (no hosting, no port, no second peer), through the real shell: the words
## typed, pasted, wrong and as a phrase; the trip they start; what it gives back; the words to give; and the window's
## size on a computer and a phone, in both languages.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CLAVE: PackedScene = preload("res://scenes/shell/clave_screen.tscn")
const SUMMARY: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const OFICIO: PackedScene = preload("res://scenes/shell/oficio_screen.tscn")
const LOBBY: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const SEED: int = 7
const NAMED: String = "guagua mango chancleta bolero"
const NUMBER: int = 1922252571
## The widest words of the list there are.
const WIDEST: String = "servilleta telescopio ventanilla guayabera"
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const Kind := RunKind.Kind

var _shell: GameShell
var _path: String
var _rolled: int = SEED
var _copied: Array[String] = []


func before_each() -> void:
	_path = UserTmp.path("test_la_clave_solo.cfg")
	_rolled = SEED
	_copied.clear()
	_forget()


func after_each() -> void:
	_close()
	get_tree().paused = false
	Habla.set_locale("es")
	TouchNames.on = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _open() -> void:
	_close()
	# No first-launch name window over the title.
	var settings := GameSettings.new(_path)
	settings.name_asked = true
	settings.save()
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.seed_source = func() -> int: return _rolled
	add_child(_shell)


func _close() -> void:
	if is_instance_valid(_shell):
		_shell._end_run()
		_shell.free()
	_shell = null


func _title() -> TitleScreen:
	return _shell.screen as TitleScreen


# The title's "Jugar a solas" as far as the clave's window.
func _ask_clave() -> ClaveScreen:
	_title().ask_oficio()
	var oficio: OficioScreen = _title().oficio_screen
	assert_eq(oficio.clave_button.text, OficioScreen.CLAVE_TEXT)
	oficio.clave_button.pressed.emit()
	return oficio.clave_screen


func _pick() -> void:
	var oficio: OficioScreen = _title().oficio_screen
	oficio.pick(oficio.ids[0])
	await wait_process_frames(2)
	assert_eq(_shell.flow, GameShell.Flow.RUN)
	_shell.island.with_creatures = false
	assert_eq(_shell.session.peer_ids().size(), 1, "one offline player")
	assert_true(_shell.session.multiplayer.get_peers().is_empty(), "no second peer")
	_shell.session.body(1).player_input.enabled = false


func _type(window: ClaveScreen, text: String) -> void:
	window.field.text = text
	window.field.text_changed.emit(text)


func _number() -> int:
	return RunDice.number_of(_shell.session)


func _land() -> SummaryScreen:
	for slot: int in range(2, Journey.island_count() + 1):
		_shell.travel.travel(Journey.island_id(slot))
		await wait_process_frames(2)
	IslandArrival.hold(_shell.session.body(1))
	_shell._check_run_over()
	return _shell.screen as SummaryScreen


func _start_clave(text: String = NAMED) -> void:
	_open()
	var window := _ask_clave()
	_type(window, text)
	window.use()
	await _pick()


func test_solo_pasted_from_a_chat_and_the_oficio_still_chosen() -> void:
	_open()
	var window := _ask_clave()
	window.clipboard = func() -> String: return "Yoel: mira\n90 MILLAS · Te paso la clave de mi viaje: %s · serie %d · A ver hasta dónde llegas." % [NAMED, Serie.NUMBER]
	window.paste()
	assert_eq(window.line.text, "Clave completa: %s." % NAMED)
	assert_false(window.use_button.disabled)
	assert_eq(window.cells(), [1, 1, 1, 1] as Array[int])
	window.use_button.pressed.emit()
	await wait_process_frames(1)
	var oficio: OficioScreen = _title().oficio_screen
	assert_null(oficio.clave_screen, "the window is done")
	assert_eq(oficio.clave_line.text, "Clave: %s" % NAMED)
	assert_eq(oficio.clave_button.text, OficioScreen.DROP_TEXT)
	await _pick()
	assert_eq(_number(), NUMBER)
	assert_eq(RunKind.of(_shell.session), Kind.CLAVE)


func test_solo_what_the_line_says() -> void:
	_open()
	var window := _ask_clave()
	assert_eq(window.line.text, ClaveScreen.HINT)
	assert_true(window.use_button.disabled)
	assert_eq(window.cells(), [0, 0, 0, 0] as Array[int])
	_type(window, "guagua mango chancleto bolero")
	assert_eq(window.line.text, "«chancleto» no está en la lista. ¿Será «chancleta»?")
	assert_eq(window.cells(), [1, 1, 2, 1] as Array[int])
	assert_true(window.use_button.disabled)
	watch_signals(window)
	window.field.text_submitted.emit(window.field.text)
	assert_signal_not_emitted(window, "chosen", "a slip is not opened at a second press either")
	_type(window, "guagua mango pasaporte bolero")
	assert_eq(window.line.text, "«pasaporte» no está en la lista. Pregunta otra vez, que por teléfono se oye cualquier cosa.")
	_type(window, "%s serie %d" % [NAMED, Serie.NUMBER + 1])
	assert_eq(window.line.text, ClaveScreen.OTHER_SERIES % [Serie.NUMBER + 1, Serie.NUMBER])
	assert_eq(window.cells(), [-1, -1, -1, 5] as Array[int])
	assert_false(window.use_button.disabled)
	_type(window, "pan con timba")
	assert_eq(window.line.text, ClaveScreen.PHRASE)
	assert_eq(window.cells(), [-1, -1, -1, 3] as Array[int])
	window.clipboard = func() -> String: return ""
	window.paste()
	assert_eq(window.line.text, ClaveScreen.NOTHING_COPIED)
	assert_eq(window.field.text, "pan con timba")
	_type(window, "pan con timbal")
	assert_eq(window.line.text, ClaveScreen.PHRASE, "gone at the next key")
	window.clipboard = func() -> String: return "bla ".repeat(100) + NAMED
	window.paste()
	assert_eq(window.field.text, NAMED, "a clave in a message too long for the field goes in alone")


func test_solo_a_phrase_starts_its_trip() -> void:
	await _start_clave("PAN  CON TIMBA")
	assert_eq(_number(), 333184448)


func test_solo_with_the_letters_on_the_screen() -> void:
	_open()
	var window := _ask_clave()
	var letters := PadKeyboard.open(window.field, PadKeyboard.Kind.NAME, ClaveScreen.HEADING)
	for letter: String in NAMED:
		letters.write(letter)
	await wait_process_frames(2)
	assert_eq(window.line.text, "Clave completa: %s." % NAMED, "the line follows the letters")
	letters.done()
	await wait_process_frames(1)
	assert_eq(_title().clave, NUMBER, "Start is Enter")


func test_solo_dropping_it_gives_a_run_of_its_own() -> void:
	_open()
	var window := _ask_clave()
	_type(window, NAMED)
	window.use()
	await wait_process_frames(1)
	var oficio: OficioScreen = _title().oficio_screen
	oficio.clave_button.pressed.emit()
	assert_eq(oficio.clave_button.text, OficioScreen.CLAVE_TEXT)
	assert_false(oficio.clave_line.visible)
	await _pick()
	assert_eq(_number(), SEED)
	assert_eq(RunKind.of(_shell.session), Kind.NORMAL)


func test_solo_the_friends_islands_and_it_does_not_count() -> void:
	_open()
	_rolled = NUMBER
	_shell.start_solo()
	_shell.island.with_creatures = false
	_shell.session.body(1).player_input.enabled = false
	var first: Array = [_shell.island.layout.rows.duplicate()]
	var words: String = Clave.words_of(_number())
	_shell.travel.travel(Journey.island_id(3))
	await wait_process_frames(2)
	first.append(_shell.island.layout.rows.duplicate())
	_close()
	_forget()
	_rolled = SEED
	await _start_clave(words)
	assert_eq(_shell.island.layout.rows, first[0])
	_shell.travel.travel(Journey.island_id(3))
	await wait_process_frames(2)
	assert_eq(_shell.island.layout.rows, first[1])
	var summary := await _land()
	assert_false(summary.summary.counted)
	assert_eq(Perfil.load_from(Perfil.path_beside(_path)).runs, 0)


func test_solo_once_more_is_the_same_and_the_title_gives_another() -> void:
	await _start_clave()
	var summary := await _land()
	summary.restart_requested.emit()
	await wait_process_frames(2)
	assert_eq(_number(), NUMBER)
	assert_eq(RunKind.of(_shell.session), Kind.CLAVE)
	_shell.back_to_title()
	_title().solo_requested.emit()
	await wait_process_frames(2)
	assert_eq(_number(), SEED)
	assert_eq(RunKind.of(_shell.session), Kind.NORMAL)


func test_solo_copied_from_the_menu_and_from_the_summary() -> void:
	_open()
	_shell.start_solo()
	_shell.island.with_creatures = false
	var words: String = Clave.words_of(SEED)
	var message: String = ShareText.clave(SEED, "es")
	var menu: PauseMenu = _shell.hud.pause_menu
	menu.copy = func(text: String) -> void: _copied.append(text)
	menu.open()
	assert_eq(menu.clave_line.text, "Clave: %s" % words)
	assert_eq(menu.copy_button.text, PauseMenu.COPY_CLAVE_TEXT)
	menu.copy_button.pressed.emit()
	assert_eq(_copied, [message] as Array[String])
	assert_eq(menu.copy_button.text, PauseMenu.COPIED_CLAVE_TEXT)
	menu.resume()
	var summary := await _land()
	summary.copy = func(text: String) -> void: _copied.append(text)
	assert_eq(summary.clave_line.text, "La clave de este viaje: %s" % words)
	summary.copy_button.pressed.emit()
	assert_eq(_copied, [message, message] as Array[String])
	assert_eq(summary.copy_button.text, PauseMenu.COPIED_CLAVE_TEXT)


# secret-cay "Existence roll": 300 numbers that hold the secret lay no piece in a clave, and theirs in a normal run.
func test_solo_a_clave_never_holds_the_secret() -> void:
	_open()
	_shell.start_solo()
	_shell.island.with_creatures = false
	var tuning: SecretTuning = SecretTuning.standard()
	var hunt := _shell.session.get_node(NodePath(SecretHunt.NAME)) as SecretHunt
	var island: SandbarIsland = _shell.island
	var was: int = island.journey_index
	var held: int = 0
	var number: int = 0
	var laid_in_clave: int = 0
	var laid_in_normal: int = 0
	while held < 300:
		number += 1
		var plan: Dictionary = SecretPlan.roll(number, tuning)
		if not plan["held"]:
			continue
		held += 1
		island.journey_index = plan["pieces"][tuning.map_item_id]
		_shell.session.world_state["run_seed"] = number
		for kind: int in [Kind.CLAVE, Kind.NORMAL]:
			_shell.session.world_state[RunKind.KIND_KEY] = kind
			# The normal run is asked of the first few only: it puts things on the ground.
			if kind == Kind.NORMAL and held > 10:
				continue
			hunt.cells.clear()
			island._lay_secret_piece(_shell.session)
			if not hunt.cells.is_empty():
				if kind == Kind.CLAVE:
					laid_in_clave += 1
				else:
					laid_in_normal += 1
	island.journey_index = was
	assert_eq(laid_in_clave, 0)
	assert_eq(laid_in_normal, 10, "and the same numbers lay it in a normal run")


func _inside(screen: Control, panel: Control, what: String) -> void:
	await wait_process_frames(3)
	assert_eq(FingerChecks.slips(screen), PackedStringArray(), what) if TouchNames.on else pass_test(what)
	assert_true(VIEW.encloses(panel.get_global_rect()), "%s: %s" % [what, panel.get_global_rect()])


func _add(scene: PackedScene) -> Control:
	var screen := scene.instantiate() as Control
	if TouchNames.on:
		screen.ready.connect(FingerMenus.lay_out.bind(screen), CONNECT_ONE_SHOT)
	add_child_autofree(screen)
	return screen


func test_solo_the_windows_fit_on_a_computer_and_a_phone() -> void:
	for phone: bool in [false, true]:
		TouchNames.on = phone
		for language: String in ["es", "en"]:
			Habla.set_locale(language)
			var what: String = "%s %s" % ["phone" if phone else "computer", language]
			var window := _add(CLAVE) as ClaveScreen
			await wait_process_frames(10)
			var tall: float = window.panel.size.y
			for text: String in ["", WIDEST, "servilleta telescopio ventanilla guayaberas", "%s serie 99" % WIDEST,
					"una frase muy larga que no dice nada de nada",
					"guagua mango %s bolero" % "w".repeat(170)]:
				_type(window, text)
				await _inside(window, window.panel, "%s clave '%s'" % [what, text])
				assert_eq(window.panel.size.y, tall, "%s: one height, whatever it says" % what)
				var rows: int = window.line.get_line_count()
				assert_lte(rows, ClaveScreen.LINE_ROWS, "%s '%s'" % [what, window.line.text])
			var lobby := _add(LOBBY) as LobbyScreen
			lobby.settings = GameSettings.new(_path)
			lobby.show_roster({1: "Wwwwwwwwwwwwwwww", 5: "Papo", 6: "Dayana", 7: "Yoel"} as Dictionary[int, String])
			lobby.set_addresses(PackedStringArray(["192.168.100.200", "10.100.200.230"]))
			lobby.show_trip(Kind.CLAVE, Clave.read(WIDEST)["number"])
			await _inside(lobby, lobby.panel, what + " lobby")
			lobby.free()
			window.free()


func test_solo_the_menu_fits() -> void:
	for phone: bool in [false, true]:
		for language: String in ["es", "en"]:
			TouchNames.on = false
			Habla.set_locale("es")
			_forget()
			_open()
			_shell.settings.language = language
			_shell.apply_language()
			TouchNames.on = phone
			_rolled = Clave.read(WIDEST)["number"]
			_shell.start_solo()
			_shell.island.with_creatures = false
			var what: String = "%s %s" % ["phone" if phone else "computer", language]
			var menu: PauseMenu = _shell.hud.pause_menu
			if phone:
				FingerMenus.lay_out(menu)
			menu.open()
			await wait_process_frames(30)
			assert_true(VIEW.encloses(menu.frame.get_global_rect()), "%s menu: %s" % [what, menu.frame.get_global_rect()])
			menu.resume()


# Every door open: the most buttons the summary ever has.
func test_solo_the_summary_fits_with_every_button() -> void:
	for phone: bool in [false, true]:
		TouchNames.on = phone
		for language: String in ["es", "en"]:
			Habla.set_locale(language)
			var what: String = "%s %s" % ["phone" if phone else "computer", language]
			var screen := _add(SUMMARY) as SummaryScreen
			var made := RunSummary.new()
			made.number = Clave.read(WIDEST)["number"]
			made.entries = [{"name": "Yuni", "dead": true, "cause": &"thirst", "cause_label": "sed", "line": "Se acabó la lucha.", "line_id": &"death_thirst_1", "peer": 1}] as Array[Dictionary]
			screen.perfil = Perfil.new(Perfil.path_beside(_path))
			screen.settings = GameSettings.new(_path)
			screen.show_summary(made, "Otra vez")
			assert_eq(screen.copy_button.mouse_filter, Control.MOUSE_FILTER_IGNORE, "held with the others as it comes up")
			await wait_process_frames(30)
			assert_true(VIEW.encloses(screen.panel.get_global_rect()), "%s summary: %s" % [what, screen.panel.get_global_rect()])
			for button: Button in [screen.restart_button, screen.copy_button, screen.home_button]:
				assert_true(button.is_visible_in_tree() and VIEW.encloses(button.get_global_rect()), "%s %s: %s" % [what, button.name, button.get_global_rect()])
			screen.free()


func test_solo_the_oficio_window_and_the_fullest_lobbies_fit() -> void:
	var friends: Dictionary[int, String] = {1: "Wwwwwwwwwwwwwwww", 5: "Wwwwwwwwwwwwwwww 2", 6: "Dayana", 7: "Yoel"}
	for phone: bool in [false, true]:
		TouchNames.on = phone
		for language: String in ["es", "en"]:
			Habla.set_locale(language)
			var what: String = "%s %s" % ["phone" if phone else "computer", language]
			var oficio := OFICIO.instantiate() as OficioScreen
			oficio.heading_text = OficioScreen.START_HEADING
			oficio.takes_clave = true
			oficio.clave = Clave.read(WIDEST)["number"]
			if phone:
				oficio.ready.connect(FingerMenus.lay_out.bind(oficio), CONNECT_ONE_SHOT)
			add_child_autofree(oficio)
			oficio.ask(GameSettings.new(_path))
			for id: StringName in oficio.ids:
				oficio.describe(id)
				await wait_process_frames(3)
				var paper: Rect2 = (oficio.get_node(^"%Panel") as Control).get_global_rect()
				assert_true(VIEW.encloses(paper), "%s oficio %s: %s" % [what, id, paper])
			oficio.free()
			# A party that goes again, with everybody still reading; and a kept trip with two who have not come.
			for kept: bool in [false, true]:
				var lobby := _add(LOBBY) as LobbyScreen
				lobby.settings = GameSettings.new(_path)
				lobby.perfil_source = func() -> Perfil: return Perfil.load_from(Perfil.path_beside(_path))
				lobby.rematch = true
				var reading: Dictionary[int, bool] = {5: true, 6: true, 7: true}
				# A kept trip's lobby is new: nobody in it is reading, and two have still to come.
				var aboard: Dictionary[int, String] = friends.duplicate()
				if kept:
					aboard.erase(6)
					aboard.erase(7)
					reading.clear()
					# And its host picked long ago what they play (GameShell._show_kept_run).
					lobby.settings = null
				lobby.show_roster(aboard, 1, {} as Dictionary[int, Array], reading)
				lobby.set_addresses(PackedStringArray(["192.168.100.200", "10.100.200.230"]))
				lobby.show_party(12, 90, 7)
				if kept:
					lobby.show_trip(Kind.CLAVE, Clave.read(WIDEST)["number"])
					lobby.show_kept_line("%s\n%s" % [Habla.t(LobbyScreen.KEPT_LINE) % [6, 12], Habla.t(LobbyScreen.MISSING_LINE) % "Wwwwwwwwwwwwwwww, Dayana"])
				else:
					lobby.show_trip(Kind.NORMAL, SEED)
				await _inside(lobby, lobby.panel, "%s lobby, kept %s" % [what, kept])
				lobby.free()
