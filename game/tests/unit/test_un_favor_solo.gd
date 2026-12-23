extends GutTest
## un-favor (guardacostas-stealth "Persuasion check") with exactly 1 player, offline, through the game
## shell: a lone Médico in good spirits is let go once, keeping everything; caught again on the next
## island they still plead, and are turned down and sent back; the letter still saves them after that.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const LETTER: StringName = &"carta_de_caridad"
const FLAG: StringName = &"captura_suelta"

var settings_path: String = UserTmp.path("test_un_favor_solo_settings.cfg")
var shell: GameShell
var body: PlayerBody
var scene: CaptureScene
var lines: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	lines = []


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A lone Médico at 70 with a lighter, let go once: caught on the sandbar, standing on the coast cay.
func _let_go_once() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	scene = CaptureScene.of(shell.session)
	scene.line_changed.connect(func() -> void: lines.append(scene.current_line_id))
	FixtureBackgrounds.give(body, &"medico")
	body.inventory.add(&"lighter", 1)
	await _capture()
	assert_true(lines.has(&"captura_release_singular"), "let go")
	assert_eq(_index(), 2, "on the coast cay")
	assert_eq(body.inventory.count_id(&"lighter"), 1, "with everything")
	assert_true(shell.session.run_record.has_flag(FLAG), "and that was the favour")


# A soldier's capture of the lone player (the whole party), played to its end.
func _capture() -> void:
	lines.clear()
	body.meters.morale = 70.0
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	CaptureRules.capture(body, body, patrol)
	scene.on_captured(body, null)
	await wait_process_frames(2)
	var guard: int = 0
	while scene.playing and guard < 40:
		scene.skip()
		guard += 1
	await wait_process_frames(3)


# The party reaches the next island by a crossing, which ends the visit the release began.
func _go_on() -> void:
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	shell.session.run_record.clear_flag(CaptureScene.ACTA_FLAG)


func _index() -> int:
	return shell.travel.history.current_index()


func test_solo_the_second_plea_is_heard_and_turned_down() -> void:
	await _let_go_once()
	await _go_on()
	assert_eq(_index(), 3)
	await _capture()
	assert_true(lines.any(func(id: StringName) -> bool: return String(id).begins_with("captura_plea_medico_singular")), "the plea is still made, in other words (otra-planilla)")
	assert_true(lines.has(&"captura_suelta_no_singular"), "and turned down in his words")
	assert_false(lines.has(&"captura_release_singular"), "nobody is let go")
	assert_false(lines.has(&"captura_return_singular"), "one goodbye, not two")
	assert_eq(_index(), 2, "back one cay")
	assert_eq(body.inventory.count_id(&"lighter"), 0, "without fire, as after any return")
	assert_false(body.captive, "in play")


# cada-tabla-su-aleta: the same with a car that the sea took behind them.
func test_solo_the_second_plea_is_answered_after_the_sea_took_the_car() -> void:
	await _let_go_once()
	await _go_on()
	shell.session.run_record.set_flag(&"almendron_a_bordo")
	shell.session.run_record.set_flag(&"almendron_hundido")
	await _capture()
	assert_true(lines.has(&"captura_suelta_no_singular"))
	assert_false(lines.has(&"captura_return_singular"), "one goodbye, not two")


func test_solo_the_letter_speaks_once_the_favour_is_spent() -> void:
	await _let_go_once()
	await _go_on()
	body.inventory.add(LETTER, 1)
	await _capture()
	assert_true(lines.has(&"captura_trato_sobre"), "the envelope")
	assert_false(lines.has(&"captura_suelta_no_singular"))
	assert_eq(_index(), 4, "let go for the letter")


func test_the_oficios_say_it_is_once() -> void:
	for id: StringName in [&"medico", &"maestro"]:
		var oficio := GameState.content.get_entry(&"backgrounds", id) as BackgroundData
		assert_string_contains(oficio.skill_summary_es, "una vez")
		assert_string_contains(oficio.skill_summary_en, "once")
