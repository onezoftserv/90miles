extends GutTest
## el-cocodrilo-se-queda: a creature of the island lets go of whoever leaves it on a crossing, and a
## crossing that ends after its run is over covers nothing. Through the game shell: 1 player offline,
## a party of two, and a host with a client.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const EL_VIEJO_SOLO: GDScript = preload("res://tests/unit/test_el_viejo_solo.gd")
const CHAIN: StringName = &"mangrove_maze"
const RUN_SEED: int = 3
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_el_cocodrilo_se_queda_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(EL_VIEJO_SOLO._manglar_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_solo_a_seized_player_who_leaves_by_the_board_is_let_go() -> void:
	var shell := await _on_the_key()
	var body: PlayerBody = shell.session.body(1)
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var croc: Creature = spawner.creatures(&"cocodrilo")[0]
	spawner.world.phase = DataEnums.DayPhase.NIGHT
	(croc.brain as HiddenAmbush).roll = func() -> float: return 0.99
	body.global_position = croc.global_position + Vector2(0.0, 14.0)
	await wait_until(func() -> bool: return body.gripped, 5.0)
	assert_true(body.gripped, "seized")
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	if routes._route(&"tabla") == null:
		routes.offered.append(GameState.content.get_entry(&"routes", &"tabla") as RouteData)
	routes.discovered[&"tabla"] = true
	body.inventory.add(&"tabla_vela", 1)
	WeatherManager.sky.weather.start_weather(&"brisa")
	await wait_physics_frames(2)
	var health: float = body.meters.health
	assert_true(shell.session.start_route_for(1, &"tabla"), "the board leaves by the normal checks")
	await wait_physics_frames(90)
	assert_not_null(Crossing.ridden_by(shell.session, 1), "at sea")
	assert_false(body.gripped, "let go")
	assert_almost_eq(body.meters.health, health, 1.0, "no bite at sea")
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING))
	assert_gt(croc.global_position.distance_to(body.global_position), 200.0, "the crocodile stays in its channel")


func test_the_island_keeps_those_ashore_and_the_crossing_its_riders() -> void:
	var shell := _shell(2, true)
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var one: PlayerBody = shell.session.body(1)
	var two: PlayerBody = shell.session.body(2)
	assert_eq(spawner.world.players().size(), 2, "both ashore")
	var crossing := CrossingRig.launch_on(shell.session, &"raft", [2] as Array[int], 100.0, 60.0)
	assert_eq(spawner.world.players(), [one] as Array[PlayerBody], "the island sees who stayed")
	assert_eq(spawner.world.prey(), [one] as Array[PlayerBody])
	var at_sea := CreatureWorld.new()
	at_sea.crossing = crossing
	assert_eq(at_sea.players(), [two] as Array[PlayerBody], "the crossing's creatures see its rider")


func test_solo_a_death_at_sea_is_not_covered_again() -> void:
	var shell := _shell(1, false)
	var fade: ScreenFade = shell.fade
	var crossing := CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 20.0)
	_follow(shell, crossing)
	_clear(fade)
	var body: PlayerBody = shell.session.body(1)
	body.meters.solo = true
	body.meters.thirst = 0.0
	body.meters.health = 2.0
	body.meters.tick(1.0, MeterContext.new())
	body.meters.tick(12.0, MeterContext.new())
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the run is over")
	_clear(fade)
	CrossingRig.run(crossing, 21.0)
	assert_true(crossing.finished, "the crossing reached its end")
	assert_false(fade.is_busy(), "nothing covers the summary")


func test_a_client_fades_on_landing_and_neither_peer_over_the_summary() -> void:
	var harness := ShellHarness.new(self)
	var host := harness.add_host("Yuni", func() -> int: return 7)
	var client := await harness.join_lobby("Lazaro")
	assert_not_null(client, "joined")
	if client == null:
		harness.teardown()
		return
	assert_true(await harness.begin_run(), "in the run")
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 70.0
	for id: int in host.session.peer_ids():
		result.riders[id] = {"health": 90.0, "energy": 60.0, "aboard": false, "dead": false}
	_clear(client.fade)
	# Outside the tree: the shell frees it, as it frees a crossing that ended.
	client._on_crossing_ended(result, Crossing.new())
	assert_true(client.fade.is_busy(), "a client's landing, swum ashore, fades")
	assert_eq(client.fade.colour, client.fade.tuning.travel_color)
	assert_true(await harness.end_run(), "both summaries")
	for shell: GameShell in [host, client]:
		_clear(shell.fade)
		shell._on_crossing_ended(result, Crossing.new())
		assert_false(shell.fade.is_busy(), "nothing covers the summary")
		# The crossings handed to the shell are freed at the frame's end.
		await wait_process_frames(1)
	harness.teardown()


func _on_the_key() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	await wait_physics_frames(2)
	return shell


# A run on the first island; a second player is a body beside the host's, with no peer.
func _shell(players: int, creatures: bool) -> GameShell:
	Journey.use(null)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = creatures
	for id: int in range(2, players + 1):
		var body := CoopSession.PLAYER_SCENE.instantiate() as PlayerBody
		body.name = str(id)
		shell.session.players.add_child(body)
		body.player_input.enabled = false
		shell.session._bodies[id] = body
	return shell


func _follow(shell: GameShell, crossing: Crossing) -> void:
	crossing.ended.connect(shell._on_crossing_ended.bind(crossing))
	shell.crossings.append(crossing)


# Ends whatever fade is under way.
func _clear(fade: ScreenFade) -> void:
	for _step: int in 200:
		fade.advance(0.05)
