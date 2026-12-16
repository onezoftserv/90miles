extends GutTest
## el-fallo with exactly 1 player, offline, through the game shell (island-generation "A POI's sign
## rewards its reading", "A POI's sign"): on a journey whose second and last stop is the final bar with
## the piling, the lone player swims out to the board, presses E and reads the ruling in the sign note:
## +5 Ánimo and the run flag `pilote_leido`; a second read shows the ruling again and lands nothing; a
## read from out in the flats, out of reach, lands nothing; and any other sign (one of no POI, the
## blue hole's) opens the note and lands nothing.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"final_sandbar"
const PILING: StringName = &"el_pilote"
const FLAG: StringName = &"pilote_leido"
## The bar (island 2 of the test's line) has the piling on this seed (test_las_noventa_millas_solo.gd's).
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
const M := DataEnums.Meter
var settings_path: String = UserTmp.path("test_el_fallo_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(final_journey())


func after_each() -> void:
	get_tree().paused = false
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## The sandbar, then the final bar: a line of two, so one crossing reaches the last island.
static func final_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 70])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


static func on_the_bar(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# A solo shell on the final bar, creatures off. Null when the travel did not land there.
func _on_the_bar() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return on_the_bar(shell), LAND_S)
	if not on_the_bar(shell):
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


func _board(shell: GameShell) -> IslandSign:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.SIGN_NAME % 0)) as IslandSign


# The player beside the board in the flats, half a tile off, standing still.
func _beside(body: PlayerBody, board: IslandSign, tiles: float = 0.5) -> void:
	body.global_position = board.global_position + Vector2(tiles * PlayerBody.TILE_SIZE, 0.0)
	body.velocity = Vector2.ZERO


func _morale(body: PlayerBody) -> float:
	return body.meters.value(M.MORALE)


func test_solo_the_ruling_lifts_the_reader_once() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell, "landed on the final bar")
	if shell == null:
		return
	var board := _board(shell)
	assert_not_null(board, "the piling's board stands on this seed")
	if board == null:
		return
	assert_eq(board.poi_id, PILING, "the board knows its POI")
	var body := shell.session.body(1)
	_beside(body, board)
	await wait_physics_frames(2)
	body.meters.set_value(M.MORALE, 50.0)
	var note: SignNote = shell.hud.sign_note
	# The press at the board, as the prompt sends it.
	shell.hud.prompt.sign_pressed.emit(board)
	assert_true(note.is_open(), "the note opens")
	assert_string_starts_with(note.text_shown(), "AVISO OFICIAL. Oficina de Asuntos de Orilla", "the ruling")
	assert_almost_eq(_morale(body), 55.0, 0.2, "+5 Ánimo on the first read")
	assert_true(shell.session.run_record.has_flag(FLAG), "the flag for the exchange")
	note.close()
	await wait_physics_frames(2)
	var after_first: float = _morale(body)
	shell.hud.prompt.sign_pressed.emit(board)
	assert_true(note.is_open(), "it opens again")
	assert_string_starts_with(note.text_shown(), "AVISO OFICIAL.", "the ruling as ever")
	assert_almost_eq(_morale(body), after_first, 0.2, "nothing more on the second read")
	note.close()


func test_solo_out_of_reach_the_read_lands_nothing() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	var board := _board(shell)
	assert_not_null(board)
	if board == null:
		return
	var body := shell.session.body(1)
	_beside(body, board, 3.0)
	await wait_physics_frames(2)
	body.meters.set_value(M.MORALE, 50.0)
	# The note told from 3 tiles (a press the host never saw so far away): the host refuses it.
	shell.hud.sign_note.open(board)
	assert_almost_eq(_morale(body), 50.0, 0.2, "out of reach: nothing")
	assert_false(shell.session.run_record.has_flag(FLAG), "and no flag")
	# One frame of the note, as the other solo tests drive it.
	shell.hud.sign_note._process(0.1)
	assert_false(shell.hud.sign_note.is_open(), "the note closes out of reach")
	# Swum in, the first read still lands.
	_beside(body, board)
	await wait_physics_frames(2)
	shell.hud.prompt.sign_pressed.emit(board)
	assert_gt(_morale(body), 54.0, "in reach, the first read lands")
	assert_true(shell.session.run_record.has_flag(FLAG))


func test_solo_any_other_sign_lands_nothing() -> void:
	var shell: GameShell = await _on_the_bar()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	body.meters.set_value(M.MORALE, 50.0)
	# A sign of no POI and the blue hole's (a POI's sign with no read effects), where the player stands.
	for poi: StringName in [&"", &"hoyo_azul"] as Array[StringName]:
		var other := IslandSign.new()
		other.name = "SignOther%s" % String(poi)
		other.line_es = "Un cartel cualquiera."
		other.poi_id = poi
		shell.session.add_child(other)
		other.global_position = body.global_position
		shell.hud.prompt.sign_pressed.emit(other)
		assert_true(shell.hud.sign_note.is_open(), "the note opens at %s" % other.name)
		assert_eq(shell.hud.sign_note.text_shown(), "Un cartel cualquiera.")
		assert_true(other.read_effects().is_empty(), "%s reads nothing" % other.name)
		shell.hud.sign_note.close()
	assert_almost_eq(_morale(body), 50.0, 0.2, "no Ánimo from any other sign")
	assert_false(shell.session.run_record.has_flag(FLAG), "and no flag")
