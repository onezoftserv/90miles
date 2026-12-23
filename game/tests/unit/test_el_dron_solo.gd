extends GutTest
## el-dron with exactly 1 player, offline, through the game shell (island-generation "The drone over the
## far islands"; content-data "Flag lines"; crossing "The Miami fisherman on the Strait"). On a line of
## the sandbar, the storm key and the final bar, the drone's set piece pinned to stand and the storm key
## drawn as standard: no drone over the sandbar; on the storm key the drone comes over the lone player,
## who reads that it came and the question; out in the open they see "Saludar al dron" and hold it 1.5 s:
## the run flag is set, they read its line and the Strait will have the fisherman. Standing under the
## family's roofed porch instead, no wave is offered, and when the drone has flown off they read that it
## went north and no flag is set. Nothing needs a teammate.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const CHAIN: StringName = &"storm_family"
const PIECE: StringName = &"the_drone"
const FLAG: StringName = &"pescador_dron"
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
var settings_path: String = UserTmp.path("test_el_dron_solo_settings.cfg")
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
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


# A solo shell on the storm key with the sky's clock stopped, the lone player's input and frames off and
# the drone's frames off (the test steps them). Null when the travel did not land there.
func _on_the_key() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_null(DroneKeeper.of(shell.session), "no drone over the sandbar (the coast band)")
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	if not CICLON_SOLO.on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	var keeper := DroneKeeper.of(shell.session)
	if keeper != null:
		keeper.set_physics_process(false)
	return shell


# An open scrub cell of the key with nothing else to use within two tiles, or (-1, -1).
static func _open_and_clear(shell: GameShell) -> Vector2i:
	var terrain := shell.session.terrain
	var things: Array[Vector2] = []
	for node: Node in shell.get_tree().get_nodes_in_group(Interactable.GROUP):
		var thing := node as Interactable
		if thing != null and not thing is DroneWave:
			things.append(thing.global_position)
	return CICLON_SOLO._find(shell, func(cell: Vector2i) -> bool:
		if terrain.terrain_at(cell) != CICLON_SOLO.T.SCRUB or terrain.is_sheltered(cell):
			return false
		var at: Vector2 = IslandLayout.cell_center(cell)
		for spot: Vector2 in things:
			if spot.distance_to(at) <= 2.0 * TILE:
				return false
		return true)


# One step of STEP_S for the lone player, the drone and the prompt, as the host's frames would.
static func _step(shell: GameShell, keeper: DroneKeeper) -> void:
	shell.session.body(1).advance(STEP_S)
	keeper.step(STEP_S)
	shell.hud.prompt.tick(STEP_S)


func test_the_lone_player_waves_at_the_drone_from_the_open_and_the_fisherman_will_come() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "the lone player lands on the storm key")
	if shell == null:
		return
	var keeper := DroneKeeper.of(shell.session)
	assert_not_null(keeper, "the drone stands over the storm key (the far band)")
	if keeper == null:
		return
	assert_eq(keeper.journey_index, 2, "island 2 of the line")
	var body := shell.session.body(1)
	var cell: Vector2i = _open_and_clear(shell)
	assert_gte(cell.x, 0, "an open cell with nothing else in reach")
	body.global_position = IslandLayout.cell_center(cell)
	assert_true(DroneKeeper.in_the_open(body), "out in the open")
	var pickups: int = shell.session.pickups.get_child_count()
	# Its moment comes.
	keeper.step(keeper.come_in_s + 0.01)
	assert_true(keeper.flying(), "it came")
	assert_eq(keeper.flight.point, body.position, "over the lone player")
	assert_eq(shell.hud.note_label.shown_text(), words.line(DroneKeeper.CAME_LINE, "es"), "they read that it came and the question")
	while not keeper.flight.circling(keeper.flown_s):
		_step(shell, keeper)
	_step(shell, keeper)
	assert_true(keeper.can_wave(body), "under its circle")
	assert_same(shell.hud.prompt.target, keeper.wave_of(CoopSession.HOST_ID), "the prompt offers the wave")
	var lines: PackedStringArray = shell.hud.prompt.lines()
	assert_false(lines.is_empty())
	if not lines.is_empty():
		assert_string_contains(lines[0], "Saludar al dron")
	# The lone player holds interact 1.5 s.
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 17:
		_step(shell, keeper)
	body.intent = MoveIntent.new()
	assert_true(keeper.answered, "the wave was seen")
	assert_true(shell.session.run_record.has_flag(FLAG), "the run flag")
	assert_eq(shell.hud.note_label.shown_text(), words.flag_line(FLAG, "es"), "they read the flag's line")
	assert_true(EstrechoTuning.standard().met_by(shell.session.run_record), "the Strait will have the fisherman")
	var left: float = keeper.flight.duration_s() - keeper.flown_s
	keeper.step(left + 0.1)
	assert_true(keeper.over, "it flew off")
	assert_false(keeper.said.has(DroneKeeper.GONE_LINE), "no line that it went north")
	assert_eq(shell.session.pickups.get_child_count(), pickups, "it laid nothing")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_under_the_porch_no_wave_is_offered_and_it_goes_north() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "the lone player lands on the storm key")
	if shell == null:
		return
	var keeper := DroneKeeper.of(shell.session)
	assert_not_null(keeper)
	if keeper == null:
		return
	var body := shell.session.body(1)
	var roof: Vector2i = CICLON_SOLO._roofed_cell(shell)
	assert_gte(roof.x, 0, "a roofed cell")
	if roof.x < 0:
		return
	body.global_position = IslandLayout.cell_center(roof)
	assert_false(DroneKeeper.in_the_open(body), "under the roof")
	keeper.step(keeper.come_in_s + 0.01)
	assert_true(keeper.flying(), "it came, over them")
	while not keeper.flight.circling(keeper.flown_s):
		_step(shell, keeper)
	_step(shell, keeper)
	assert_lte(body.position.distance_to(keeper.ground()), keeper.tuning.sight_tiles * TILE, "within its sight")
	assert_false(keeper.can_wave(body), "no wave from under a roof")
	var wave := keeper.wave_of(CoopSession.HOST_ID)
	assert_false(wave != null and wave.usable_by(body), "the wave refuses them")
	assert_ne(shell.hud.prompt.target, wave, "the prompt does not offer it")
	keeper.waved(body)
	assert_false(keeper.answered, "a wave from there is not seen")
	keeper.step(keeper.flight.duration_s())
	assert_true(keeper.over, "it flew off")
	assert_false(shell.session.run_record.has_flag(FLAG), "no flag")
	assert_eq(shell.hud.note_label.shown_text(), words.line(DroneKeeper.GONE_LINE, "es"), "they read that it went north")


# cada-cosa-con-su-tiempo: its camera sees nobody through a fog, and nothing that light flies in a squall.
func test_the_drone_waits_for_a_sky_it_can_see_through() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "the lone player lands on the storm key")
	if shell == null:
		return
	var keeper := DroneKeeper.of(shell.session)
	assert_not_null(keeper, "the drone stands over the storm key")
	if keeper == null:
		return
	for weather: StringName in [&"neblina", &"squall", &"huracan"] as Array[StringName]:
		WeatherManager.sky.weather.start_weather(weather)
		keeper.step(maxf(keeper.come_in_s, 0.0) + 1.0)
		assert_false(keeper.flying(), "not in %s" % weather)
	assert_false(keeper.said.has(DroneKeeper.CAME_LINE), "nothing read of it")
	WeatherManager.sky.weather.start_weather(&"calm")
	keeper.step(STEP_S)
	assert_true(keeper.flying(), "it comes when it clears")
	assert_true(keeper.said.has(DroneKeeper.CAME_LINE), "and the lone player reads it")
