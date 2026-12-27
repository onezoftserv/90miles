extends GutTest
## la-garita (island-generation "Coast cay contents"; el-guardacostas task 4.3), with exactly 1
## player, offline, through the real shell: on the coast cay, the island whose leaving crossing meets
## the cutter, a lone player reads the post's slogan and finds, scratched under it, a warning of the
## guardacostas that names both of a rider's answers to its light (tie down flat, or paddle for the
## dark side), before the party sets out. The line fits the sign note in both languages.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const SLOGAN: String = "«VIGILANCIA"

var settings_path: String = UserTmp.path("test_la_garita_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	# el-caserio: the post stands on the bunker; a run seed may draw the fishing village, whose warning
	# is under a house's slogan (test_el_caserio_solo.gd).
	ChainVariants.pin(COAST, &"")


func after_each() -> void:
	_key(KEY_E, false)
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run standing on the coast cay. The sandbar is freed by the time this returns.
func _on_the_cay() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	return shell


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _frame(shell: GameShell) -> void:
	var body := shell.session.body(1)
	body.intent = body.player_input.build_intent()
	body.advance(0.1)
	shell.hud.prompt.tick(0.1)
	shell.hud.sign_note._process(0.1)


func _slogan(shell: GameShell) -> IslandSign:
	for node: Node in shell.session.get_children():
		var sign_node := node as IslandSign
		if sign_node != null and sign_node.line_es.begins_with(SLOGAN):
			return sign_node
	return null


func test_the_coast_cay_is_the_island_the_cutter_waits_off() -> void:
	var journey := load("res://resources/journey.tres") as JourneyData
	var coast_index: int = journey.islands.find(COAST) + 1
	assert_gt(coast_index, 0, "the coast cay is on the journey")
	assert_true(CutterTuning.standard().acts.has(0), "the cutter closes the first act")
	assert_eq(journey.act_starts[1], coast_index + 1, "and the coast cay is the first act's last island, so leaving it meets the cutter")


func test_a_lone_player_reads_the_warning_at_the_post() -> void:
	var shell := await _on_the_cay()
	var slogan := _slogan(shell)
	assert_not_null(slogan, "the post's slogan is on the cay")
	if slogan == null:
		return
	for word: String in ["guardacostas", "amárrate", "fuera de la luz"]:
		assert_string_contains(slogan.line_es, word, false)
	for word: String in ["cutter", "tie yourself down", "paddle out of it"]:
		assert_string_contains(slogan.line_en, word, false)
	var body := shell.session.body(1)
	# On the slogan's own cell: a pick-up of the post lies on the cell below it.
	body.global_position = slogan.global_position
	_frame(shell)
	assert_same(shell.hud.prompt.target, slogan, "the slogan is the candidate")
	_key(KEY_E, true)
	_frame(shell)
	_key(KEY_E, false)
	_frame(shell)
	var note := shell.hud.sign_note
	assert_true(note.is_open(), "E opens the note")
	assert_eq(note.text_shown(), slogan.line_es, "the whole warning, in Spanish")
	assert_lte(note.card_rect().size.y, 2.0 * SignNote.PADDING.y + SignNote.MAX_LINES * SignNote.LINE_HEIGHT + SignNote.GAP + SignNote.LINE_HEIGHT, "within the note's eight lines")
