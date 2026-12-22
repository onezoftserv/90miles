extends GutTest
## los-de-la-duna with exactly 1 player, offline (npcs-dialogue "Out of the hurricane's sea"): the other
## balseros camped on the storm cay's beach, where the hurricane's sea stood over their heads while they
## talked of coconuts. The lone player now finds them up the dune, clear of the sea, hears the storm in
## their hail and their talk before, during and after it, and none of them walks out while it blows.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const CHAIN: StringName = &"storm_family"
const PIECE: StringName = &"balseros_camp"
const GROUP: StringName = &"otros_balseros"
const SEEDS: Array[int] = [1, 3, 5, 11]
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_los_de_la_duna_solo_settings.cfg")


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


func _on_the_cay(run_seed: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	WeatherManager.stop()
	var lone := shell.session.body(1)
	lone.player_input.enabled = false
	lone.set_physics_process(false)
	NpcKeeper.of(shell.session).balseros.set_physics_process(false)
	return shell if CICLON_SOLO.on_the_key(shell) else null


func test_the_whole_camp_stands_clear_of_the_sea_on_every_seed_held() -> void:
	var rise: int = (GameState.content.get_entry(&"weather", &"huracan") as WeatherData).water_rise_tiles
	for run_seed: int in SEEDS:
		var shell: GameShell = await _on_the_cay(run_seed)
		assert_not_null(shell, "seed %d lands" % run_seed)
		if shell == null:
			continue
		var keeper := NpcKeeper.of(shell.session)
		var rings: Dictionary[Vector2i, int] = TideKeeper.rings_of(shell.island.built)
		var camp := keeper.balseros.camp_of(GROUP)
		assert_not_null(camp, "seed %d: they camp here" % run_seed)
		if camp != null:
			assert_gt(camp.looks.size(), 0, "seed %d: with company" % run_seed)
			var places: Array[Vector2] = [keeper.body_of(GROUP).position, camp.pile]
			places.append_array(Array(camp.spots))
			for at: Vector2 in places:
				assert_gt(rings[CreatureNav.cell_of(at)], rise, "seed %d: the sea never gets to %s" % [run_seed, CreatureNav.cell_of(at)])
		remove_child(shell)
		shell.free()
		NetManager.leave()
		NetManager.start_solo()
		WeatherManager.sky.start_at(0.0)


func test_they_speak_of_the_storm_before_during_and_after() -> void:
	var shell: GameShell = await _on_the_cay(1)
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var lone := shell.session.body(1)
	lone.global_position = keeper.body_of(GROUP).global_position + Vector2(16.0, 0.0)
	keeper.balseros.step(0.1)
	assert_eq(keeper.last_call, &"otros_balseros_call_storm_1", "the storm is their hail")
	assert_eq(PeopleRig.talk(shell, GROUP).slice(0, 3), [&"otros_balseros_greet_storm_1", &"otros_balseros_greet_storm_2", &"otros_balseros_greet_storm_3"] as Array[StringName])
	var talk := keeper.talk_of(GROUP)
	var key: int = lone.get_instance_id()
	assert_string_starts_with(String(talk.state_lines(&"chat", key, lone)[0]), "otros_balseros_chat_storm_warned")
	CICLON_SOLO._turn(shell, 151.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing())
	assert_string_starts_with(String(talk.state_lines(&"chat", key, lone)[0]), "otros_balseros_chat_storm_")
	assert_false(String(talk.state_lines(&"chat", key, lone)[0]).contains("warned"), "it is on top of them now")
	var camp := keeper.balseros.camp_of(GROUP)
	lone.global_position = Vector2(-4000.0, -4000.0)
	camp.wait_s = 0.0
	keeper.balseros.step(0.1)
	assert_null(camp.trip, "nobody goes for coconuts in it")
	CICLON_SOLO._turn(shell, 241.0)
	assert_string_starts_with(String(talk.state_lines(&"chat", key, lone)[0]), "otros_balseros_chat_storm_passed")
	WeatherManager.sky.start_at(120.0)
	camp.wait_s = 0.0
	keeper.balseros.step(0.1)
	assert_true(camp.trip != null or camp.wait_s > 0.0, "and by day they go out again")


func test_no_other_island_loses_ground() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	var rig := PeopleRig.new(self, "test_los_de_la_duna_solo_reef")
	rig.before()
	var shell := rig.shell()
	await rig.go_to(shell, 2)
	assert_eq(NpcKeeper.of(shell.session).sea_takes(), [] as Array[Vector2i])
	rig.after()
