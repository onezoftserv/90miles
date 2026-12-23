extends GutTest
## la-orilla (first-time player review, 2026-12-12): a swimmer who runs dry floats with strokes
## ignored and gets their breath back at the winded rate up to the breather's cap, so holding the
## arrows no longer keeps a newcomer adrift; land ends it; a crossing keeps its own swim. The player
## says once that swimming tires, and that they are winded. The real body, 1 player, offline.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const STEP_S: float = 0.1


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _solo_session() -> CoopSession:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	session.climate.phase = DataEnums.DayPhase.NIGHT
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	var body := session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	return session


func _steps(body: PlayerBody, count: int) -> void:
	for i: int in count:
		body.advance(STEP_S)
		body._tick_meters(STEP_S)


func test_the_shipped_rate() -> void:
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	assert_eq(tuning.winded_energy_per_s, 1.5)
	assert_eq(tuning.breather_energy_cap, 25.0)


func test_solo_holding_the_arrows_dry_in_the_water_still_gets_the_breath_back() -> void:
	var session: CoopSession = await _solo_session()
	var body := session.body(1)
	(body.terrain as GridTerrain).fill_rect(Rect2i(body.cell() - Vector2i(50, 50), Vector2i(100, 100)), DataEnums.Terrain.DEEP)
	body.meters.energy = 0.0
	body.intent = MoveIntent.create(Vector2.RIGHT)
	_steps(body, 2)
	var start: Vector2 = body.position
	_steps(body, 8)
	assert_true(body.winded, "dry in the water: winded")
	assert_eq(body.movement_state, MovementStep.Move.FLOAT, "it floats")
	var drift: Vector2 = body.terrain.current_at(body.cell()) * PlayerBody.TILE_SIZE * STEP_S * 8.0
	assert_almost_eq(body.position.x, start.x + drift.x, 0.5, "the stroke is ignored: only the current moves it")
	_steps(body, 212)
	assert_false(body.winded, "5 s of wait and about 17 s of breath: up at 25")
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "and it swims again")
	assert_gt(body.velocity.x, body.terrain.current_at(body.cell()).x * PlayerBody.TILE_SIZE, "under its own power, toward the arrow")


func test_solo_land_ends_it() -> void:
	var session: CoopSession = await _solo_session()
	var body := session.body(1)
	(body.terrain as GridTerrain).fill_rect(Rect2i(body.cell() - Vector2i(50, 50), Vector2i(100, 100)), DataEnums.Terrain.DEEP)
	body.meters.energy = 0.0
	_steps(body, 2)
	assert_true(body.winded)
	(body.terrain as GridTerrain).fill_rect(Rect2i(body.cell() - Vector2i(50, 50), Vector2i(100, 100)), DataEnums.Terrain.BEACH)
	_steps(body, 1)
	assert_false(body.winded, "ashore, not winded")


func test_solo_the_water_lines_are_said_once() -> void:
	var session: CoopSession = await _solo_session()
	var body := session.body(1)
	var voices := MeterVoices.new()
	add_child_autofree(voices)
	voices.set_process(false)
	voices.bind(session)
	var said: Array[StringName] = []
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: said.append(key))
	var terrain := body.terrain as GridTerrain
	terrain.fill_rect(Rect2i(body.cell() - Vector2i(50, 50), Vector2i(100, 100)), DataEnums.Terrain.DEEP)
	# aguanta-abajo: "out here" is not a step from the beach.
	terrain.set_cell(body.cell() + Vector2i(2, 0), DataEnums.Terrain.BEACH)
	body.movement_state = MovementStep.Move.SWIM
	voices.tick(0.1)
	assert_eq(said.size(), 0, "nothing beside the land")
	# sin-soga-pero-zarpa: nor beside shallows, where one can stand.
	terrain.set_cell(body.cell() + Vector2i(2, 0), DataEnums.Terrain.SHALLOWS)
	voices.tick(0.1)
	assert_eq(said.size(), 0, "nor a stroke from where they can stand")
	terrain.set_cell(body.cell() + Vector2i(2, 0), DataEnums.Terrain.DEEP)
	# Nor on a crossing: there is no shore to stay close to.
	body.left_island = true
	voices.tick(0.1)
	assert_eq(said.size(), 0, "nor on a crossing")
	body.left_island = false
	voices.tick(0.1)
	assert_eq(said, [MeterVoices.SWIM_KEY] as Array[StringName], "the first swim")
	for child: Node in body.get_children():
		if child is SpeechBubble:
			body.remove_child(child)
			child.free()
	voices.tick(0.1)
	assert_eq(said.size(), 1, "not twice")
	body.winded = true
	voices.tick(0.1)
	assert_eq(said.back(), MeterVoices.WINDED_KEY, "winded")
	for child: Node in body.get_children():
		if child is SpeechBubble:
			body.remove_child(child)
			child.free()
	voices.tick(0.1)
	assert_eq(said.size(), 2, "once per winding")


func test_the_lines_are_in_the_dialogue() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	assert_gte(lines.count(MeterVoices.SWIM_KEY), 2)
	assert_gte(lines.count(MeterVoices.WINDED_KEY), 2)


# donde-da-pie: whoever runs dry at the water's edge, working on the raft or wading in, stands on the
# bottom: the sea does not carry them off, and they can wade ashore.
func test_solo_spent_in_the_shallows_stays_and_wades_out() -> void:
	var session: CoopSession = await _solo_session()
	var body := session.body(1)
	(body.terrain as GridTerrain).fill_rect(Rect2i(body.cell() - Vector2i(50, 50), Vector2i(100, 100)), DataEnums.Terrain.SHALLOWS)
	body.meters.energy = 0.0
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var start: Vector2 = body.position
	_steps(body, 100)
	assert_eq(body.position, start, "10 s at work with nothing left: still there")
	assert_false(body.winded, "standing, not adrift")
	body.meters.energy = 0.0
	body.intent = MoveIntent.create(Vector2.LEFT)
	_steps(body, 10)
	assert_almost_eq(body.position.x, start.x - MovementModel.CRAWL_SPEED * PlayerBody.TILE_SIZE, 0.5, "a slow step to land")


func test_solo_spent_in_deep_water_still_drifts() -> void:
	var session: CoopSession = await _solo_session()
	var body := session.body(1)
	(body.terrain as GridTerrain).fill_rect(Rect2i(body.cell() - Vector2i(50, 50), Vector2i(100, 100)), DataEnums.Terrain.DEEP)
	body.meters.energy = 0.0
	var start: Vector2 = body.position
	_steps(body, 10)
	assert_gt(body.position.x, start.x + 8.0, "the current has them")
	assert_true(body.winded)
