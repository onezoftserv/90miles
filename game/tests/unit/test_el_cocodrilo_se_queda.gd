extends GutTest
## el-cocodrilo-se-queda: a creature of the island lets go of whoever leaves it on a crossing.
## Through the game shell: 1 player offline and a party of two.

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
