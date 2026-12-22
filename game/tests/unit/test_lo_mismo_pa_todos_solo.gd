extends GutTest
## lo-mismo-pa-todos with exactly 1 player, offline: a patrol boat's lap comes from the island as built,
## so it is the same at low and at high tide; and the lights' keeper stays through a trip to the next
## island, with none of the last island's lights and the seed's dice for the new one's smoulder.

const LAP_S: float = 120.0

var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	if is_instance_valid(shell):
		shell._end_run()
	ChainVariants.unpin_all()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func test_the_lap_does_not_follow_the_tide() -> void:
	var as_built := GridTerrain.new()
	as_built.default_terrain = DataEnums.Terrain.DEEP
	as_built.fill_rect(Rect2i(20, 20, 16, 12), DataEnums.Terrain.BEACH)
	var size := Vector2i(60, 56)
	var flooded := GridTerrain.new()
	flooded.default_terrain = as_built.default_terrain
	flooded.cells = as_built.cells.duplicate()
	flooded.fill_rect(Rect2i(20, 20, 4, 12), DataEnums.Terrain.SHALLOWS)
	var dry := PatrolLoop.build(as_built, size, LAP_S)
	assert_true(dry.valid)
	assert_ne(PatrolLoop.build(flooded, size, LAP_S).points, dry.points, "other ground, another lap")
	flooded.built = as_built
	assert_eq(PatrolLoop.build(flooded, size, LAP_S).points, dry.points, "the tide over the same ground: the same lap")


func test_the_lights_keeper_stays_through_a_trip() -> void:
	shell = (load("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = UserTmp.path("test_lo_mismo_solo.cfg")
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	shell.start_solo()
	assert_true(await wait_until(func() -> bool: return shell.flow == GameShell.Flow.RUN and shell.travel != null, 10.0))
	WeatherManager.stop()
	var keeper := LightKeeper.of(shell.session)
	keeper.phase_override = DataEnums.DayPhase.NIGHT
	shell.session.body(CoopSession.HOST_ID).player_input.enabled = false
	keeper.throw_flare(shell.session.body(CoopSession.HOST_ID), 3.0, 60.0)
	assert_eq(LightSpot.all(shell.session).size(), 1, "a flare burns")
	shell.travel.travel(&"coast_cay")
	assert_true(await wait_until(func() -> bool: return shell.travel.history.current_id() == &"coast_cay", 20.0))
	assert_eq(LightKeeper.of(shell.session), keeper, "the same keeper")
	assert_eq(keeper.rng.seed, hash([7, 2, "smoulder"]), "whose dice come from the run's seed")
	assert_eq(LightSpot.all(shell.session).filter(func(spot: LightSpot) -> bool: return spot.source == LightSpot.Source.FLARE).size(), 0, "and the flare stayed behind")
