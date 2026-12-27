extends GutTest
## pies-secos with exactly 1 player, offline, through the game shell (npcs-dialogue "Talk about a sign
## that was read"): on the final bar with the piling, the lone player reads the board and, once within
## earshot of Ramón, who waits there, trades three lines with him; the note holds the lines on their
## screen, out of earshot nobody speaks, with the board unread nobody speaks, and it plays once a run.
## With Tomás ashore, asking to stay, he speaks in Ramón's place and still asks to stay.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"final_sandbar"
const TOMAS: StringName = &"tomas"
const RAMON: StringName = &"ramon"
const INDEX: int = 6
## The bar as island 6 has the piling on this seed (test_el_fallo.gd's).
const RUN_SEED: int = 1
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## Longer than a whole exchange, in steps of STEP_S.
const EXCHANGE_S: float = 20.0
const STEP_S: float = 0.25
const RAMONS: Array[String] = ["Antes, con un pie ahí arriba ya eras americano.", "¿Y ahora?", "Ahora eres un tipo parado en un pilote."]
const TOMASES: Array[String] = ["En el noventa y cinco era tocar tierra y ya. Pies secos.", "Abuelo, eso se acabó en el dos mil diecisiete.", "¿Y entonces pa' qué me apuran? En ese pilote me cabe el sillón."]

var settings_path: String = UserTmp.path("test_pies_secos_solo_settings.cfg")
var shell: GameShell
var body: PlayerBody
var board: IslandSign
var talk: SignTalkKeeper
## Every line shown, in order, and who it was over.
var shown: Array[String] = []
var over: Array[Node2D] = []


func before_each() -> void:
	shown.clear()
	over.clear()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell set down on the final bar, creatures off, the exchange stepped by hand.
func _on_the_bar() -> bool:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	body = shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.travel_to(String(CHAIN), INDEX, String(IslandSource.resolve(CHAIN, INDEX, RUN_SEED)["island_hash"]), {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	body.auto_advance = false
	board = shell.session.get_node_or_null(NodePath(SandbarIsland.SIGN_NAME % 0)) as IslandSign
	talk = NpcKeeper.of(shell.session).sign_talk
	talk.set_process(false)
	talk.line_spoken.connect(_on_line_spoken)
	shell.session.call_shown.connect(_on_call_shown)
	assert_not_null(board, "the piling's board stands on this seed")
	assert_true(shell.travel.on_last_island())
	return board != null


func _on_call_shown(speaker: Node2D, text: String) -> void:
	shown.append(text)
	over.append(speaker)


func _on_line_spoken(_line_id: StringName, peer: int) -> void:
	if peer == 0:
		return
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	shown.append(bubble.text if bubble != null else "")
	over.append(body)


func _at(place: Node2D, tiles: float = 0.5) -> void:
	body.global_position = place.global_position + Vector2(tiles * PlayerBody.TILE_SIZE, 0.0)
	body.velocity = Vector2.ZERO


# The player at the board presses E, as the prompt sends it, and closes the note unless `keep_open`.
func _read(keep_open: bool = false) -> void:
	_at(board)
	shell.hud.prompt.sign_pressed.emit(board)
	assert_true(shell.hud.sign_note.is_open(), "the ruling is up")
	if not keep_open:
		shell.hud.sign_note.close()


# The host's check runs, then this screen's exchange for `seconds`.
func _play(seconds: float = EXCHANGE_S) -> void:
	talk._physics_process(1.0 / 60.0)
	for _step: int in ceili(seconds / STEP_S):
		var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
		if bubble != null:
			bubble._process(STEP_S)
			if bubble.is_queued_for_deletion():
				body.remove_child(bubble)
		talk.step(STEP_S)


func test_solo_ramon_talks_of_dry_feet_once_the_board_is_read() -> void:
	if not await _on_the_bar():
		return
	var ramon: NpcBody = NpcKeeper.of(shell.session).body_of(RAMON)
	assert_not_null(ramon, "Ramón waits on the last island")
	if ramon == null:
		return
	shown.clear()
	over.clear()
	# Beside him with the board unread: nothing of it.
	_at(ramon)
	_play()
	assert_eq(shown, [] as Array[String], "nobody has read the board")
	# Read, but nine tiles from him.
	_read()
	_at(ramon, SignTalkKeeper.EARSHOT_TILES + 1.0)
	_play()
	assert_eq(shown, [] as Array[String], "out of earshot, he waits")
	# Back beside him.
	_at(ramon, SignTalkKeeper.EARSHOT_TILES - 1.0)
	var morale: float = body.meters.value(DataEnums.Meter.MORALE)
	_play()
	assert_eq(shown, RAMONS, "the exchange, in order")
	assert_eq(over, [ramon, body, ramon] as Array[Node2D], "each over whoever says it")
	assert_almost_eq(body.meters.value(DataEnums.Meter.MORALE), morale, 0.2, "words only")
	# Once a run.
	_read()
	_at(ramon)
	_play()
	assert_eq(shown.size(), 3, "reading it again starts nothing")


func test_solo_the_open_note_holds_the_lines() -> void:
	if not await _on_the_bar():
		return
	var ramon: NpcBody = NpcKeeper.of(shell.session).body_of(RAMON)
	if ramon == null:
		fail_test("Ramón waits on the last island")
		return
	# He stands by the board, so he hears it read.
	ramon.global_position = board.global_position + Vector2(2.0 * PlayerBody.TILE_SIZE, 0.0)
	shown.clear()
	over.clear()
	_read(true)
	_play()
	assert_eq(shown, [] as Array[String], "the ruling is still up: nobody talks over it")
	shell.hud.sign_note.close()
	_play()
	assert_eq(shown, RAMONS, "it closes and they talk")


func test_solo_tomas_claims_the_piling_and_still_asks_to_stay() -> void:
	if not await _on_the_bar():
		return
	var companions := CompanionKeeper.of(shell.session)
	_at(board)
	companions._join(TOMAS, NpcKeeper.of(shell.session).body_of(RAMON).global_position)
	var tomas: CompanionBody = companions.body_of(TOMAS)
	assert_not_null(tomas, "the old man is on the bar")
	if tomas == null:
		return
	var member: CompanionKeeper.Member = companions.members[TOMAS]
	assert_true(CompanionVitals.stays(member.state, member.npc.companion), "he asks to stay")
	_read()
	shown.clear()
	over.clear()
	_at(tomas, 2.0)
	_play()
	assert_eq(shown, TOMASES, "Tomás speaks, not Ramón beside him")
	assert_eq(over, [tomas, body, tomas] as Array[Node2D])
	assert_true(CompanionVitals.stays(member.state, member.npc.companion), "and he still asks to stay")


func test_solo_a_captive_reader_talks_once_free() -> void:
	if not await _on_the_bar():
		return
	var ramon: NpcBody = NpcKeeper.of(shell.session).body_of(RAMON)
	if ramon == null:
		fail_test("Ramón waits on the last island")
		return
	_read()
	shown.clear()
	over.clear()
	_at(ramon)
	body.captive = true
	_play()
	assert_eq(shown, [] as Array[String], "held by the guard, no talk")
	body.captive = false
	_play()
	assert_eq(shown, RAMONS, "free again, they talk")
