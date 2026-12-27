extends GutTest
## otra-vez-de-este-lado: whoever lands again writes a line of their own for it, a new one each time, and can
## leave an ending they have read for the summary with one press. Exactly one player, offline. Every profile is
## a scratch file, wiped.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")

var settings_path: String = UserTmp.path("test_otra_vez.cfg")


func before_each() -> void:
	_forget()
	Habla.set_locale("es")
	InputLabels.forget()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Habla.set_locale("es")
	InputLabels.forget()
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _lines() -> DeathLines:
	return DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)


func test_every_landing_after_the_first_has_its_own_line() -> void:
	var from := _lines()
	assert_null(Libreta.landed_again(from, 1), "the first landing has the scene to itself")
	var told := PackedStringArray()
	for nth: int in range(2, 16):
		var line := Libreta.landed_again(from, nth)
		assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%d: in both languages" % nth)
		assert_does_not_have(told, String(line.id), "landing %d says something new" % nth)
		told.append(String(line.id))
	for nth: int in range(16, 40):
		assert_not_null(Libreta.landed_again(from, nth), "and there is always one")
	var ordinals: Array[String] = ["Segunda", "Tercera", "Cuarta", "Quinta", "Sexta", "Séptima", "Octava", "Novena", "Décima"]
	for at: int in ordinals.size():
		assert_string_starts_with(Libreta.landed_again(from, at + 2).text_es, ordinals[at])


# --- through the shell -------------------------------------------------------------------------------

func _land(landings: int, without: int = 0) -> RunSummary:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.save()
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.runs = landings
	perfil.landings = landings
	for i: int in without:
		perfil.log_run(4, 5, true, "drowning")
	perfil.save()
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.travel.landed = true
	var made := RunSummary.new()
	made.islands_reached = 6
	LibretaKeeper.of(shell.session).close_run(made)
	return made


func test_solo_a_second_landing_writes_its_line_and_a_first_none() -> void:
	var second := _land(1)
	assert_true(second.ending, "the card plays")
	assert_eq(second.again.size(), 1)
	assert_string_starts_with(second.again[0]["text"], "Segunda vez que llego.")
	_forget()
	assert_eq(_land(0).again, [] as Array[Dictionary])


# In co-op the party may land without a friend who died: the profile counts it, but they were not there.
func test_a_landing_made_without_you_is_not_one_of_yours() -> void:
	assert_eq(_land(1, 1).again, [] as Array[Dictionary], "the first one lived has the scene to itself")
	_forget()
	assert_string_starts_with(_land(3, 1).again[0]["text"], "Tercera vez.")


func test_the_line_goes_after_the_scene_and_heads_the_libreta_on_the_summary() -> void:
	var made := RunSummary.new()
	made.landed = true
	made.ending = true
	made.ending_name = "Solo"
	made.ending_pages = [{"header": "", "text": "la escena"}]
	made.again = [{"header": "", "text": "otra vez"}]
	made.libreta = [{"header": "Día 1 · Milla 6", "text": "uno"}]
	made.landing = [{"header": "Día 3 · Milla 90", "text": "tierra"}]
	made.entries = [{"name": "Papo", "dead": false, "peer": 1, "line": "", "route": "Balsa"}]
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.show_summary(made, "Otra vez")
	screen.ending.set_process(false)
	assert_true(screen.ending.known, "read before: it may be left")
	while screen.ending.texts().size() < 4:
		screen.ending.skip()
		screen.ending.advance(1.0)
	assert_eq(screen.ending.texts(), ["la escena", "otra vez", "uno", "tierra"] as Array[String])
	screen.ending.leave()
	assert_eq(screen.libreta_lines(), ["otra vez", "uno", "tierra"] as Array[String])


# --- leaving a scene read before ---------------------------------------------------------------------

func _card(known: bool) -> LibretaEnding:
	var card := (load("res://scenes/shell/libreta_ending.tscn") as PackedScene).instantiate() as LibretaEnding
	add_child_autofree(card)
	card.set_process(false)
	card.known = known
	card.play([{"header": "", "text": "uno"}, {"header": "", "text": "dos"}, {"header": "", "text": "tres"}] as Array[Dictionary])
	return card


func _press(card: LibretaEnding, action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	card._input(event)


func test_solo_one_press_leaves_a_scene_read_before() -> void:
	var card := _card(true)
	assert_eq(card.hint.text, LibretaEnding.HINT_KNOWN % InputLabels.close_label(InputLabels.Device.KEYBOARD))
	watch_signals(card)
	_press(card, &"ui_cancel")
	assert_true(card.is_playing(), "a button still held from the run leaves nothing")
	card.advance(LibretaEnding.ACCEPT_DELAY_S)
	_press(card, &"ui_cancel")
	assert_false(card.is_playing())
	assert_signal_emit_count(card, "finished", 1)


func test_solo_a_new_scene_is_read_to_its_end() -> void:
	var card := _card(false)
	card.advance(LibretaEnding.ACCEPT_DELAY_S)
	_press(card, &"ui_cancel")
	assert_true(card.is_playing(), "Esc does nothing")
	_press(card, &"ui_accept")
	assert_eq(card.texts().size(), 2, "a press writes the next, as ever")


func test_on_a_phones_glass_the_hint_names_the_phones_own_back() -> void:
	InputLabels.current = InputLabels.Device.GAMEPAD
	TouchNames.on = true
	var said: String = _card(true).hint.text
	TouchNames.away = true
	var with_a_gamepad: String = _card(true).hint.text
	TouchNames.away = false
	TouchNames.on = false
	assert_eq(said, "Pulsa para seguir · «Atrás» del teléfono: al resumen", "no button of the glass is there to be named")
	assert_eq(with_a_gamepad, LibretaEnding.HINT_KNOWN % InputLabels.close_label(InputLabels.Device.GAMEPAD))


func test_the_hint_names_the_gamepads_button() -> void:
	InputLabels.current = InputLabels.Device.GAMEPAD
	var card := _card(true)
	assert_eq(card.hint.text, LibretaEnding.HINT_KNOWN % InputLabels.close_label(InputLabels.Device.GAMEPAD))
	assert_false(card.hint.text.contains("Esc"))
	Habla.set_locale("en")
	card._say_keys()
	assert_string_starts_with(card.hint.text, "Press to go on")


func test_the_summary_knows_which_endings_were_read() -> void:
	var made := RunSummary.new()
	assert_false(made.ending_known(), "a run with no ending")
	made.ending_name = "Solo"
	made.ending_new = true
	assert_false(made.ending_known())
	made.ending_new = false
	assert_true(made.ending_known())
