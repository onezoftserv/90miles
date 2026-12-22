extends GutTest
## el-cocodrilo on the real mangrove key, with exactly 1 player, offline: over several run seeds one or
## two crocodiles lie against the banks of its channels and ponds, never in the sea's shallows and never
## by El Viejo's skiff; landed on through the game shell, the lone player is grabbed at night, sees the
## prompt that says how to get free, and mashes loose with the button.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const EL_VIEJO_SOLO: GDScript = preload("res://tests/unit/test_el_viejo_solo.gd")
const CHAIN: StringName = &"mangrove_maze"
const RUN_SEED: int = 3
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_el_cocodrilo_solo_settings.cfg")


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


func test_they_lie_in_the_channels_on_every_seed() -> void:
	var data := GameState.content.get_entry(&"creatures", &"cocodrilo") as CreatureData
	var rule: CreatureSpawnRuleData = data.spawn_rules[0]
	for run_seed: int in range(1, 9):
		var layout := IslandSource.resolve(CHAIN, 3, run_seed)["layout"] as IslandLayoutData
		var spawner := CreatureSpawner.new()
		autofree(spawner)
		spawner.layout = layout
		spawner.built = IslandLayout.build(layout)
		spawner.nav = CreatureNav.build(spawner.built.terrain, spawner.built.size)
		var cells: Array[Vector2i] = spawner._narrowed(spawner._cells_for(rule.terrain, 0), rule)
		assert_gt(cells.size(), 20, "seed %d: room for them" % run_seed)
		var skiff: Vector2i = layout.route_starts[&"esquife"]
		for cell: Vector2i in cells:
			var near_skiff: bool = maxi(absi(cell.x - skiff.x), absi(cell.y - skiff.y)) < rule.clear_poi_tiles
			if spawner._near_deep(cell) or spawner.nav.land_distance(cell) > 1 or near_skiff:
				fail_test("seed %d: %s is no channel bank" % [run_seed, cell])
				break


func test_solo_is_grabbed_at_night_and_mashes_free() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body: PlayerBody = shell.session.body(1)
	body.player_input.enabled = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	await wait_physics_frames(2)
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var crocs: Array[Creature] = spawner.creatures(&"cocodrilo")
	assert_between(crocs.size(), 1, 2, "one or two")
	if crocs.is_empty():
		return
	spawner.world.phase = DataEnums.DayPhase.NIGHT
	var croc: Creature = crocs[0]
	var brain := croc.brain as HiddenAmbush
	brain.roll = func() -> float: return 0.0
	body.global_position = croc.global_position + Vector2(0.0, 14.0)
	await wait_until(func() -> bool: return body.gripped, 5.0)
	assert_true(body.gripped, "grabbed")
	assert_lt(body.meters.health, 61.0)
	await wait_physics_frames(2)
	var prompt := get_tree().get_first_node_in_group(InteractPrompt.GROUP) as InteractPrompt
	assert_true(prompt.visible, "the prompt shows")
	assert_string_contains(prompt.lines()[0], prompt.text.prompt_verb(InteractPrompt.GRIP_VERB, prompt._locale()))
	for i: int in 90:
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, i / 4 % 2 == 0)
		await get_tree().physics_frame
		if not body.gripped:
			break
	assert_false(body.gripped, "loose")
	assert_eq(brain.mashed_free, 1)
