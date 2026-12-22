extends GutTest
## el-concurso with exactly 1 player, offline, through the game shell (island-generation "The radio
## contest at El Loco's cave"; content-data "Flag lines"; crossing "The Miami fisherman on the Strait").
## On a line of the sandbar, the rocky key and a reef, the rocky key drawn as its bird colony and the
## contest's set piece pinned to stand: nothing airs by day; at 21:00 the lone player reads that the
## Miami station is on El Loco's radio; carrying the VHF, they stand at the cave mouth, see "Llamar a la
## emisora" and hold it 3 s: the VHF is spent, their Ánimo rises, the run flag is set, they read its
## line and the Strait will have the fisherman. Without the VHF no call is offered, and when the show
## runs out they read that a lady from Hialeah won. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CHAIN: StringName = &"rock_colony"
const PIECE: StringName = &"radio_contest"
const CHOICE: StringName = &"llamar"
const FLAG: StringName = &"pescador_concurso"
const VHF: StringName = &"vhf"
const CAVE: StringName = &"cueva_de_la_radio"
const MORALE := DataEnums.Meter.MORALE
## Island 2 of the test's line is the rocky key on this seed, as in test_la_piedra_solo.gd.
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const STEP_S: float = 0.1
var settings_path: String = UserTmp.path("test_el_concurso_solo_settings.cfg")
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
	ChainVariants.pin(CHAIN, &"")
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the rocky key with the sky's clock stopped, the lone player's input and frames off and
# the contest's frames off (the test steps them). Null when the travel did not land there.
func _on_the_rock() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_null(ConcursoKeeper.of(shell.session), "no contest on the sandbar")
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_the_rock_now(shell), LAND_S)
	if not _on_the_rock_now(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	var keeper := ConcursoKeeper.of(shell.session)
	if keeper != null:
		keeper.set_physics_process(false)
	return shell


static func _on_the_rock_now(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# The contest of `shell`'s island, standing at the radio cave's anchor, or null.
func _keeper_at_the_cave(shell: GameShell) -> ConcursoKeeper:
	var keeper := ConcursoKeeper.of(shell.session)
	assert_not_null(keeper, "the contest stands on the rocky key")
	if keeper == null:
		return null
	assert_true(shell.island.built.poi_cells.has(CAVE), "the colony stands El Loco's cave")
	if shell.island.built.poi_cells.has(CAVE):
		assert_eq(keeper.cell, shell.island.built.poi_cells[CAVE], "its radio at the cave mouth")
	return keeper


# Night falls at 21:00 on the sky's clock, and the host's contest steps once.
static func _night(keeper: ConcursoKeeper) -> void:
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 30.0)
	keeper.step(STEP_S)


# One step of STEP_S for the lone player, the contest and the prompt, as the host's frames would.
static func _step(shell: GameShell, keeper: ConcursoKeeper) -> void:
	shell.session.body(1).advance(STEP_S)
	keeper.step(STEP_S)
	shell.hud.prompt.tick(STEP_S)


func test_the_lone_player_calls_the_station_from_el_locos_cave_and_the_fisherman_will_come() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var keeper := _keeper_at_the_cave(shell)
	if keeper == null:
		return
	var body := shell.session.body(1)
	body.inventory.add(VHF, 1)
	body.global_position = keeper.radio.global_position
	keeper.step(STEP_S)
	assert_eq(keeper.state, ConcursoKeeper.State.WAITING, "nothing on the air by day")
	_night(keeper)
	assert_true(keeper.on_air(), "on the air at 21:00")
	assert_eq(shell.hud.note_label.shown_text(), words.line(ConcursoKeeper.ON_AIR_LINE, "es"), "they read that the Miami station is on")
	_step(shell, keeper)
	assert_same(shell.hud.prompt.target, keeper.radio, "the prompt offers the call")
	var lines: PackedStringArray = shell.hud.prompt.lines()
	assert_false(lines.is_empty())
	if not lines.is_empty():
		assert_eq(" ".join(lines), "[E] Llamar a la emisora (gastas el radio de mano)", "whole, with what it costs")
	var animo: float = 50.0
	body.meters.set_value(MORALE, animo)
	# The lone player holds interact 3 s.
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 32:
		_step(shell, keeper)
	body.intent = MoveIntent.new()
	assert_eq(keeper.state, ConcursoKeeper.State.WON, "the call won it")
	assert_eq(body.inventory.count_id(VHF), 0, "the VHF's one call spent")
	assert_almost_eq(body.meters.value(MORALE), animo + 15.0, 0.5, "their names on the radio")
	assert_true(shell.session.run_record.has_flag(FLAG), "the run flag")
	assert_true(shell.session.run_record.has_flag(SetPieceSites.flag_of(PIECE, CHOICE)), "the contest won this run")
	assert_eq(shell.hud.note_label.shown_text(), words.flag_line(FLAG, "es"), "they read the flag's line")
	assert_true(EstrechoTuning.standard().met_by(shell.session.run_record), "the Strait will have the fisherman")
	assert_false(keeper.radio.enabled, "the radio goes quiet")
	_step(shell, keeper)
	assert_ne(shell.hud.prompt.target, keeper.radio, "nothing more is offered")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_without_a_radio_no_call_is_offered_and_a_lady_from_hialeah_wins() -> void:
	var shell: GameShell = await _on_the_rock()
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	var keeper := _keeper_at_the_cave(shell)
	if keeper == null:
		return
	var body := shell.session.body(1)
	assert_eq(body.inventory.count_id(VHF), 0, "no VHF")
	body.global_position = keeper.radio.global_position
	_night(keeper)
	assert_true(keeper.on_air(), "on the air at 21:00")
	_step(shell, keeper)
	assert_false(keeper.radio.usable_by(body), "the radio refuses them")
	assert_ne(shell.hud.prompt.target, keeper.radio, "the prompt does not offer it")
	keeper.called(body)
	assert_true(keeper.on_air(), "a call without the VHF wins nothing")
	keeper.step(keeper.left_s + STEP_S)
	assert_eq(keeper.state, ConcursoKeeper.State.LOST, "off the air after its 150 s")
	assert_false(shell.session.run_record.has_flag(FLAG), "no flag")
	assert_false(EstrechoTuning.standard().met_by(shell.session.run_record), "no fisherman")
	assert_eq(shell.hud.note_label.shown_text(), words.line(ConcursoKeeper.LOST_LINE, "es"), "they read that a lady from Hialeah won")
	_night(keeper)
	assert_eq(keeper.state, ConcursoKeeper.State.LOST, "not again this stay")
