extends GutTest
## el-trato with exactly 1 player, offline (no hosting, no port, no second peer), through the real shell
## on the real islands: a lone player with no background who carries Caridad's letter and is caught on
## island 2 hears Rodríguez read the envelope, answers him, and is let go to island 3 with the letter and
## the lighter; caught again there, on that visit, he says the favour is paid and sets the player down
## without the lighter (el-acta); a landing then shows the star line on the Solo card. A Médico who passes pleads
## and the letter waits; Marisol's release comes first and the favour plays at the next capture; on a
## journey's last island the favour sets the player down there and the run goes on.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SANDBAR: StringName = &"sandbar"
const COAST: StringName = &"coast_cay"
const LETTER: StringName = &"carta_de_caridad"
const FLAG: StringName = &"captura_trato"
const FAVOUR: Array[StringName] = [&"captura_trato_sobre", &"captura_trato_libro", &"captura_trato_carta_singular",
	&"captura_trato_singular", &"captura_puerto", &"captura_trato_acta"]
const STAR_ES: String = "Esa noche, en su puente, Rodríguez abre el libro viejo de la maestra y dibuja una estrellita en el margen, como las que ella les ponía a los que aprendían."
const PILOTE_ES: String = "Pisas arena. Ahora faltan los papeles, que nadan más despacio que tú."

var settings_path: String = UserTmp.path("test_el_trato_solo_settings.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var keeper: CaptureScene
var patrol: PatrolData
var lines: Array[StringName] = []
var peers: Array[int] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	lines = []
	peers = []
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol


func after_each() -> void:
	ShortJourney.restore()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run on the sandbar with an empty inventory, the scene's lines and their speakers recorded.
func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	keeper = CaptureScene.of(session)
	keeper.line_changed.connect(func() -> void:
		lines.append(keeper.current_line_id)
		peers.append(keeper.current_speaker_peer))


func _go(id: StringName) -> void:
	shell.travel.travel(id)
	await wait_process_frames(2)


# A soldier's capture of the lone player (the whole party), played to its end.
func _capture() -> void:
	lines.clear()
	peers.clear()
	CaptureRules.capture(body, body, patrol)
	keeper.on_captured(body, null)
	await wait_process_frames(2)
	var guard: int = 0
	while keeper.playing and guard < 40:
		keeper.skip()
		guard += 1
	await wait_process_frames(3)


func _index() -> int:
	return shell.travel.history.current_index()


func test_solo_the_letter_lets_the_player_go_once_and_the_card_remembers() -> void:
	_start()
	await _go(COAST)
	assert_eq(_index(), 2)
	body.inventory.add(LETTER, 1)
	body.inventory.add(&"lighter", 1)
	await _capture()
	assert_eq(lines[0], &"captura_open_1", "a first capture, one player")
	assert_true(lines.has(&"captura_act_singular_acta"), "the act is read")
	assert_eq(lines.slice(lines.size() - FAVOUR.size()), FAVOUR, "then the envelope, the book, the answer and the act")
	assert_eq(peers[lines.find(&"captura_trato_carta_singular")], CoopSession.HOST_ID, "the carrier answers him")
	assert_false(lines.has(&"captura_return_singular"), "no return")
	assert_eq(_index(), 3, "let go to island 3")
	assert_eq(body.inventory.count_id(LETTER), 1, "he hands the letter back")
	assert_eq(body.inventory.count_id(&"lighter"), 1, "and takes nothing")
	assert_true(session.run_record.has_flag(FLAG), "the favour is spent")
	assert_true(session.run_record.has_flag(&"captura_previa"))
	assert_false(body.captive)
	assert_eq(shell.flow, GameShell.Flow.RUN)
	# Caught again with the letter on the visit the favour began: paid, and the outcome is el-acta's as
	# without the letter (set down on island 3, the lighter taken).
	await _capture()
	assert_eq(lines[0], &"captura_open_again", "he remembers the player")
	assert_true(lines.has(&"captura_trato_pagado_singular"), "the favour is paid")
	assert_false(lines.has(&"captura_trato_sobre"), "once a run")
	assert_true(lines.has(&"captura_aqui_singular"), "the outcome as without the letter")
	assert_lt(lines.find(&"captura_trato_pagado_singular"), lines.find(&"captura_aqui_singular"))
	assert_eq(_index(), 3, "set down on island 3")
	assert_eq(body.inventory.count_id(&"lighter"), 0, "without fire sources")
	assert_eq(body.inventory.count_id(LETTER), 1, "still with the letter")
	# Landed, the Solo card shows the star after the piling.
	shell.travel.landed = true
	var made := RunSummary.collect(session, 6, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO)
	var texts: Array[String] = []
	for page: Dictionary in made.ending_pages:
		texts.append(String(page["text"]))
	assert_true(texts.has(STAR_ES), "the star line")
	assert_eq(texts.find(STAR_ES), texts.find(PILOTE_ES) + 1, "after the piling")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# la-luz-de-caridad (npcs-dialogue "The found letter and the captain"): a letter found on the dark lighthouse.
func test_solo_a_found_letter_tells_him_she_is_dead() -> void:
	_start()
	await _go(COAST)
	body.inventory.add(LETTER, 1)
	session.run_record.set_flag(&"caridad_carta_hallada")
	await _capture()
	var at: int = lines.find(&"captura_trato_hallada")
	assert_gt(at, lines.find(&"captura_trato_libro"), "he asks after her, and is told")
	assert_eq(peers[at], CoopSession.HOST_ID, "by the carrier")
	assert_eq(lines[at + 1], &"captura_trato_gorra", "he takes off his cap")
	assert_eq(lines[at + 2], &"captura_trato_singular", "and lets the player go")
	assert_false(lines.has(&"captura_trato_carta_singular"), "nobody gave it by hand")
	assert_eq(_index(), 3)
	assert_true(session.run_record.has_flag(FLAG))


func test_solo_a_medico_who_passes_pleads_and_the_letter_waits() -> void:
	_start()
	await _go(COAST)
	FixtureBackgrounds.give(body, &"medico")
	body.meters.morale = 65.0
	body.inventory.add(LETTER, 1)
	await _capture()
	assert_true(lines.has(&"captura_plea_medico_singular"), "the Médico pleads")
	assert_true(lines.has(&"captura_release_singular"), "and is released")
	assert_false(lines.has(&"captura_trato_sobre"), "the letter is not shown")
	assert_false(lines.has(&"captura_trato_pagado_singular"))
	assert_eq(_index(), 3)
	assert_false(session.run_record.has_flag(FLAG), "the favour waits")
	assert_eq(body.inventory.count_id(LETTER), 1)


func test_solo_marisol_goes_first_and_the_favour_comes_at_the_next_capture() -> void:
	_start()
	session.run_record.set_flag(&"companion_marisol_alive")
	body.inventory.add(LETTER, 1)
	await _capture()
	assert_true(lines.has(&"captura_marisol_open"), "he softens toward Marisol")
	assert_false(lines.has(&"captura_trato_sobre"))
	assert_true(session.run_record.has_flag(&"captura_marisol"))
	assert_false(session.run_record.has_flag(FLAG), "the letter waits")
	assert_eq(shell.island.layout.id, COAST, "released at the next island")
	# Her softening is spent: now the letter decides.
	await _capture()
	assert_eq(lines[0], &"captura_open_again")
	assert_true(lines.has(&"captura_trato_sobre"), "the letter's turn")
	assert_true(session.run_record.has_flag(FLAG))
	assert_eq(_index(), 3, "let go again")


# Spec "The letter on the last island": no island follows, so he sets the player down where caught.
func test_solo_the_favour_on_the_last_island_sets_the_player_down_there() -> void:
	ShortJourney.use()
	_start()
	await _go(COAST)
	assert_true(shell.travel.next_id().is_empty(), "the coast cay is this journey's last island")
	body.inventory.add(LETTER, 1)
	body.inventory.add(&"lighter", 1)
	await _capture()
	assert_true(lines.has(&"captura_trato_acta"), "the favour plays")
	assert_eq(shell.flow, GameShell.Flow.RUN, "the run goes on")
	assert_eq(shell.island.layout.id, COAST, "on the last island still")
	assert_eq(CreatureNav.cell_of(body.global_position), shell.island.built.landing_cells()[0], "on its first landing cell")
	assert_eq(body.inventory.count_id(LETTER), 1)
	assert_eq(body.inventory.count_id(&"lighter"), 1)
	assert_true(session.run_record.has_flag(FLAG))
	assert_true(session.run_record.has_flag(CaptureScene.ACTA_FLAG), "the visit has its acta")
	assert_false(body.captive)
	assert_false(body.left_island, "in play again")
