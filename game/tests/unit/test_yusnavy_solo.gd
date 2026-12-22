extends GutTest
## yusnavy (npcs-dialogue "Companions", endings-progression "Ending selection") with exactly 1
## player, offline (no hosting, no port, no second peer), through the real shell on a real reef cay:
## the run's companion lot stands Yusnavy on its rocks; one talk and he joins; he stones a crab that
## goes for the lone player and throws his rope to them when they run out of breath in the water; a
## swim crossing hurts his arm (no stones, no rope, his badge asks for a night's rest) until a whole
## night ashore; he rafts on with the player and, landed at the end, closes the ninth in *Todos*.
## Dead, his ball lies on the empty chair; a raft launched far from him leaves him behind.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const YUSNAVY: StringName = &"yusnavy"
const REEF: StringName = &"reef_traps"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0

var settings_path: String = UserTmp.path("test_yusnavy_solo_settings.cfg")
var shell: GameShell
## The island the lot stands him on in this test's run.
var his_island: int = 0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose lot stands Yusnavy somewhere.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if plan.has(YUSNAVY):
			his_island = plan[YUSNAVY]
			return run_seed
	return 0


# A solo run on the reef cay the lot picked for him, by day.
func _run() -> PlayerBody:
	var run_seed: int = _seed()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = run_seed
	_travel(his_island)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _travel(index: int) -> void:
	var island: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), index)
	shell.session.travel_to(String(REEF), index, island.island_hash, {1: ARRIVAL}, 0.0)


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


# Talks Yusnavy into the party; returns his body.
func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(YUSNAVY)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(YUSNAVY)


# A crab beside `at` that goes for `body` (standing still: no world).
func _crab_after(at: Vector2, body: PlayerBody) -> Creature:
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := shell.session.spawn_creature(data, shell.session.to_local(at) + Vector2(3.0 * PlayerBody.TILE_SIZE, 0.0))
	crab.set_physics_process(false)
	crab.brain.chase_target = body
	return crab


# A water cell within `tiles` of `at` (nearest first) as the player's own ground has it (the tide
# included), or `at` when there is none.
func _water_near(at: Vector2, tiles: float) -> Vector2:
	var ground: TerrainQuery = shell.session.body(1).terrain
	var from: Vector2i = CreatureNav.cell_of(at)
	var reach: int = ceili(tiles)
	var best: Vector2 = at
	var best_px: float = INF
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var cell := from + Vector2i(dx, dy)
			if not TerrainQuery.is_water(ground.terrain_at(cell)):
				continue
			var spot := IslandLayout.cell_center(cell)
			var px: float = spot.distance_to(at)
			if px > PlayerBody.TILE_SIZE * 2.0 and px <= tiles * PlayerBody.TILE_SIZE and px < best_px:
				best = spot
				best_px = px
	return best


func _set_sky(at_s: float) -> void:
	WeatherManager.sky.start_at(at_s)
	await wait_process_frames(2)


func test_solo_meets_stones_ropes_rests_and_lands_with_him() -> void:
	var body := await _run()
	assert_between(his_island, 4, 5, "a reef cay past Dayana's first")
	var standing := NpcKeeper.of(shell.session).body_of(YUSNAVY)
	assert_not_null(standing, "the lot stood him on island %d" % his_island)
	if standing == null:
		return
	assert_eq(shell.island.built.terrain.terrain_at(CreatureNav.cell_of(standing.global_position)), DataEnums.Terrain.ROCK, "on the rocks")
	var yusnavy := await _join(body)
	assert_not_null(yusnavy, "one talk and he joins")
	if yusnavy == null:
		return
	var keeper := _keeper()
	var talk := NpcKeeper.of(shell.session)
	assert_eq(talk.last_heard[0], &"yusnavy_greet_1", "the lone player hears him")
	assert_true(talk.last_heard.has(&"yusnavy_join_1"))
	assert_true(shell.session.run_record.has_flag(&"companion_yusnavy_alive"))
	var member: CompanionKeeper.Member = keeper.members[YUSNAVY]
	var block: CompanionData = member.npc.companion
	assert_true(AnimoAuras.around(body).has(&"company"), "he keeps the lone balsero company")
	# The stones: a crab that goes for the player takes 3 a stone, one every 2.5 s.
	yusnavy.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	var crab := _crab_after(yusnavy.global_position, body)
	keeper._physics_process(FRAME_S)
	assert_almost_eq(crab.health_left, 3.0, 0.001, "a stone of 3 on a crab of 6")
	assert_eq(keeper.last_call, &"yusnavy_stone_1", "he calls the strike out")
	keeper._physics_process(FRAME_S)
	assert_almost_eq(crab.health_left, 3.0, 0.001, "one stone at a time")
	keeper._physics_process(2.5)
	assert_true(crab.slain, "the second stone kills it")
	# The rope: the player out of breath in the water within 10 tiles is hauled ashore beside him.
	var water: Vector2 = _water_near(yusnavy.global_position, 9.0)
	assert_ne(water, yusnavy.global_position, "water within reach of his rope")
	body.global_position = water
	body.meters.energy = 0.0
	body.winded = true
	assert_true(CompanionThrow.needs_rope(body, false))
	keeper._physics_process(FRAME_S)
	var ground: DataEnums.Terrain = shell.island.built.terrain.terrain_at(CreatureNav.cell_of(body.global_position))
	assert_true(NpcPlacement.DRY.has(ground), "hauled onto dry ground")
	assert_lte(body.global_position.distance_to(yusnavy.global_position), 2.0 * PlayerBody.TILE_SIZE, "beside him")
	assert_false(body.winded)
	assert_eq(keeper.last_call, &"yusnavy_rope_1", "he shouts to grab it")
	body.meters.energy = 100.0
	# The need: a swim crossing hurts his arm.
	var swim := GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData
	keeper.board(swim, body.global_position, [body] as Array[PlayerBody])
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "he swims with the player")
	_travel(his_island + 1)
	await wait_process_frames(2)
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "and lands")
	yusnavy = keeper.body_of(YUSNAVY)
	assert_not_null(yusnavy)
	if yusnavy == null:
		return
	var state := CompanionState.of_node(yusnavy)
	assert_eq(state.statuses, [&"brazo"] as Array[StringName], "the swim hurt his arm")
	assert_eq(CompanionNeed.of(state, block, CompanionBadgeTuning.new()), CompanionNeed.Kind.REST, "his badge asks for a night")
	body = shell.session.body(1)
	yusnavy.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	crab = _crab_after(yusnavy.global_position, body)
	keeper._physics_process(3.0)
	assert_almost_eq(crab.health_left, 6.0, 0.001, "a sore arm throws no stone")
	yusnavy.interactable.use(body)
	assert_true(String(talk.last_heard[0]).begins_with("yusnavy_rest_"), "he says why")
	# A whole night ashore rests it: the evening after landing, then dawn.
	await _set_sky(DayClock.NIGHT_START_S + 10.0)
	keeper._physics_process(FRAME_S)
	assert_true(member.night_ashore, "ashore as the night began")
	assert_eq(CompanionState.of_node(yusnavy).statuses, [&"brazo"] as Array[StringName], "still sore at night")
	await _set_sky(DayClock.DAY_START_S + 30.0)
	keeper._physics_process(FRAME_S)
	assert_true(CompanionState.of_node(yusnavy).statuses.is_empty(), "rested at dawn")
	keeper._physics_process(3.0)
	assert_lt(crab.health_left, 6.0, "and back on the mound")
	# Cross and land: the raft does not hurt him; landed at the end, he closes the ninth.
	yusnavy.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	keeper.board(raft, body.global_position, [body] as Array[PlayerBody])
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "he boards the raft")
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companion_fates.get(YUSNAVY), EndingRoleData.NpcEndState.ARRIVED)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS, "a lone balsero who brings Yusnavy ashore gets Todos")
	var texts: Array[String] = []
	for page: Dictionary in made.ending_pages:
		texts.append(page["text"])
	assert_true(texts.has("Fin del noveno, compadre. Ganamos. Ganamos por una."), "he closes the ninth")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_when_he_dies_his_ball_is_on_the_chair() -> void:
	var body := await _run()
	var yusnavy := await _join(body)
	assert_not_null(yusnavy)
	if yusnavy == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[YUSNAVY]
	member.flask = 0.0  # 2026-12-12: he carries a flask now; empty it first.
	member.state.thirst = 0.0
	member.state.health = 1.0
	keeper._physics_process(4.0)
	assert_false(yusnavy.alive, "parched, he dies")
	assert_false(shell.session.run_record.has_flag(&"companion_yusnavy_alive"))
	var crab := _crab_after(yusnavy.global_position, body)
	keeper._physics_process(3.0)
	assert_almost_eq(crab.health_left, 6.0, 0.001, "the dead throw nothing")
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companions_lost, 1)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO, "alone on land after losing him")
	var pair := RunSummary.new()
	pair.landed = true
	pair.entries.append({"name": "Yuni", "dead": false})
	pair.entries.append({"name": "Lázaro", "dead": false})
	pair.set_companions(keeper.fates())
	EndingScene.fill(pair, false, GameState.content, "es")
	assert_eq(pair.ending_id, DataEnums.Ending.LOS_QUE_LLEGAMOS)
	var texts: Array[String] = []
	for page: Dictionary in pair.ending_pages:
		texts.append(page["text"])
	assert_true(texts.has("En la silla vacía hay una pelota de béisbol pelada, cosida con hilo de pescar. Yusnavy decía que era la de la prueba. Eso mismo decía de tres más."), "his empty chair")


func test_a_raft_launched_far_from_him_leaves_him_behind() -> void:
	var body := await _run()
	var yusnavy := await _join(body)
	assert_not_null(yusnavy)
	if yusnavy == null:
		return
	var keeper := _keeper()
	yusnavy.global_position = body.global_position + Vector2(30.0 * PlayerBody.TILE_SIZE, 0.0)
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	keeper.board(raft, body.global_position, [body] as Array[PlayerBody])
	assert_eq(keeper.members[YUSNAVY].where, CompanionKeeper.Where.GONE)
	assert_true(shell.session.run_record.has_flag(&"companion_yusnavy_left_behind"))
	assert_eq(keeper.fates()[YUSNAVY], EndingRoleData.NpcEndState.LEFT_BEHIND)


func test_after_three_companions_he_does_not_stand() -> void:
	await _run()
	assert_not_null(NpcKeeper.of(shell.session).body_of(YUSNAVY), "the lot stands him here")
	# Three have stood before him this run (Papo's wreck counted): the run's cap is met.
	var npcs := NpcKeeper.of(shell.session)
	npcs._stood_on[&"el_chino"] = [2]
	npcs._stood_on[&"dayana"] = [3]
	npcs._stood_on[&"papo"] = [3]
	npcs._stood_on.erase(YUSNAVY)
	npcs._placements.erase(YUSNAVY)
	_travel(his_island)
	await wait_process_frames(2)
	assert_null(npcs.body_of(YUSNAVY), "a fourth companion never stands")
