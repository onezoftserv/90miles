extends GutTest
## los-delfines-del-musico with exactly 1 player, offline: the Músico's music draws the dolphins
## closer (the pod takes him from 4 tiles further off than anyone else), and a crossing with the pod,
## which no shark follows, carries no pass of el tigre even when she heard the launch.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _solo(background: StringName) -> Array:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.background_id = background
	return [session, body]


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


func test_solo_the_pod_takes_the_musico_from_further_off() -> void:
	var parts: Array = await _solo(&"maestro")
	var body: PlayerBody = parts[1]
	var dolphins := _route(&"dolphins")
	var anchor: Vector2 = body.global_position + Vector2(8.0 * PlayerBody.TILE_SIZE, 0.0)
	assert_eq(RouteLauncher.riders(dolphins, body, [body] as Array[PlayerBody], anchor).size(), 0, "8 tiles off: too far for the Maestro")
	body.background_id = &"musico"
	assert_eq(RouteLauncher.riders(dolphins, body, [body] as Array[PlayerBody], anchor).size(), 1, "the music draws them closer")
	assert_eq(RouteLauncher.board_radius_px(dolphins, [body] as Array[PlayerBody]), 10.0 * PlayerBody.TILE_SIZE)
	assert_eq(RouteLauncher.board_radius_px(_route(&"raft"), [body] as Array[PlayerBody]), _route(&"raft").board_radius_tiles * PlayerBody.TILE_SIZE, "the raft does not care for music")


func test_solo_the_pod_keeps_el_tigre_off() -> void:
	var parts: Array = await _solo(&"maestro")
	var session: CoopSession = parts[0]
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var with_pod := Crossing.launch(session, _route(&"dolphins"), [CoopSession.HOST_ID] as Array[int], 100.0, DataEnums.DistanceBand.MID, rng, [], {}, 30.0)
	assert_eq(with_pod.boss_pass, -1, "no tiger pass with the dolphins")
	with_pod.queue_free()
	await wait_process_frames(1)
	rng.seed = 5
	var by_raft := Crossing.launch(session, _route(&"raft"), [CoopSession.HOST_ID] as Array[int], 100.0, DataEnums.DistanceBand.MID, rng, [], {}, 30.0)
	assert_gte(by_raft.boss_pass, 0, "a raft she heard carries her pass")
