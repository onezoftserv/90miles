extends GutTest
## tania (npcs-dialogue "Companions", endings-progression "Ending selection") with exactly 1 player,
## offline (no hosting, no port, no second peer), through the real shell on the real coast cay: the
## run's companion lot stands Tania beside the observation post; one talk and she joins; her badge
## and her talk say when the launch comes round; while she travels with the party a found page is
## laid on a second island; when a squad lands she runs into the water, her badge says so and she
## boards nothing, until the lone player wades out and talks her back; she rafts on with the player
## and, landed at the end, narrates the credits of *Todos*. Left in the water she drowns, and her
## wall is the last screen.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TANIA: StringName = &"tania"
const COAST: StringName = &"coast_cay"
const REEF: StringName = &"reef_traps"
const PAGE: StringName = &"receta_calafateo"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0
const WALL: String = "En una pared de la garita del cayo, con letra apretada, quedó lo último que escribió Tania: «Aquí estuvo una que no se calló. Si alguien lee esto, ya llegó. Hashtag NoMeCallé»."

var settings_path: String = UserTmp.path("test_tania_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	# el-caserio: Tania keeps the observation post, so her coast cay is the standard (the fishing
	# village has no post and no Tania), whatever the run seed's variant draw.
	ChainVariants.pin(COAST, &"")


func after_each() -> void:
	Engine.time_scale = 1.0
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose lot stands Tania on the coast cay.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(TANIA):
			return run_seed
	return 0


# A solo run on the coast cay, island 2, by day.
func _run() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = _seed()
	shell.session.travel_to(String(COAST), 2, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


# Talks Tania into the party; returns her body.
func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(TANIA)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(TANIA)


# A patrol boat standing still offshore (no world), away at `route_t` of its period.
func _boat(route_t: float) -> Creature:
	var data := GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData
	var boat := shell.session.spawn_creature(data, Vector2(8.0, 8.0))
	boat.set_physics_process(false)
	boat.route_t = route_t
	boat.state_id = 0
	return boat


func _badges() -> CompanionBadges:
	var badges := CompanionBadges.new()
	add_child_autofree(badges)
	badges.bind(shell.session)
	return badges


# The first reef island index (3 to 6) of this run with the found page's point of interest, or 0.
func _reef_with_page() -> int:
	var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
	var table := FoundPageTable.standard()
	var poi: StringName = table.pages[0].poi_id
	for index: int in range(3, 7):
		for record: Dictionary in IslandSource.generated_island(chain, index, shell.travel.run_seed(), GameState.content).pois:
			if record.get("id") == poi:
				return index
	return 0


func test_solo_meets_reads_the_log_fetches_her_and_lands_with_her() -> void:
	var body := await _run()
	assert_eq(shell.island.layout.id, COAST)
	var standing := NpcKeeper.of(shell.session).body_of(TANIA)
	assert_not_null(standing, "the lot stood her on the coast cay")
	if standing == null:
		return
	var hut: Vector2i = shell.island.built.hut_cells[0]
	var cell: Vector2i = CreatureNav.cell_of(standing.global_position)
	assert_lte(Vector2(cell - hut).length(), 2.0, "beside the observation post")
	var tania := await _join(body)
	assert_not_null(tania, "one talk and she joins")
	if tania == null:
		return
	var keeper := _keeper()
	var talk := NpcKeeper.of(shell.session)
	assert_eq(talk.last_heard[0], &"tania_greet_1", "the lone player hears her")
	assert_true(talk.last_heard.has(&"tania_join_1"))
	assert_true(shell.session.run_record.has_flag(&"companion_tania_alive"))
	var member: CompanionKeeper.Member = keeper.members[TANIA]
	var block: CompanionData = member.npc.companion
	assert_true(AnimoAuras.around(body).has(&"company"), "she keeps the lone balsero company")
	# The log: with no boat round this island her badge says nothing and she chats.
	var badges := _badges()
	assert_eq(badges.badge(0).need, "", "no boat, no forecast")
	tania.interactable.use(body)
	assert_true(String(talk.last_heard[0]).begins_with("tania_chat_"))
	# A boat away for 30 s more: her badge counts it down, and she says it comes soon.
	var boat := _boat(150.0)
	badges.refresh()
	assert_eq(badges.badge(0).need, "Lancha en 0:30", "the badge reads the log")
	tania.interactable.use(body)
	assert_true(String(talk.last_heard[0]).begins_with("tania_forecast_soon_"), "she warns of it")
	boat.route_t = 125.0
	badges.refresh()
	assert_eq(badges.badge(0).need, "Lancha en 0:55")
	tania.interactable.use(body)
	assert_true(String(talk.last_heard[0]).begins_with("tania_forecast_later_"), "and says when there is time")
	boat.state_id = 2
	badges.refresh()
	assert_eq(badges.badge(0).need, "La lancha 'tá aquí")
	boat.state_id = 0
	# Found texts: while she is with the party a page goes on twice its islands.
	var pages := FoundPages.of(shell.session)
	assert_almost_eq(pages.find_rate(), 2.0, 0.0001, "found texts at 2x")
	# The need: a squad lands, and she runs into the water.
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	keeper._physics_process(FRAME_S)
	assert_true(member.state.fled, "the dinghy rows in: she runs")
	assert_eq(keeper.last_call, &"tania_flee_1", "she says why")
	for i: int in 40:
		keeper._physics_process(0.25)
	var ground: DataEnums.Terrain = shell.island.built.terrain.terrain_at(CreatureNav.cell_of(tania.global_position))
	assert_true(TerrainQuery.is_water(ground), "she is in the water")
	assert_lt(member.state.health, 100.0, "and the sea takes its toll")
	assert_true(tania.fled, "her body shows it")
	assert_eq(CompanionNeed.of(CompanionState.of_node(tania), block, CompanionBadgeTuning.new()), CompanionNeed.Kind.FLED, "her badge says so")
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_eq(keeper.staying(raft, body.global_position, 1), [TANIA] as Array[StringName], "a raft now would leave her")
	# The lone player wades out and talks her back; she stays out for the rest of the landing.
	body.global_position = tania.global_position + Vector2(8.0, 0.0)
	boat.squad_state = PatrolRoute.Squad.ASHORE
	tania.interactable.use(body)
	assert_eq(talk.last_heard[0], &"tania_talked_back_1", "talked back")
	assert_false(member.state.fled)
	keeper._physics_process(FRAME_S)
	assert_false(member.state.fled, "she does not run again this landing")
	boat.squad_state = PatrolRoute.Squad.NONE
	keeper._physics_process(FRAME_S)
	assert_false(member.calmed, "the squad gone, the next landing starts over")
	boat.queue_free()
	# Cross and land: the raft takes her to the reef, where a page is laid on a second island.
	tania.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper.board(raft, body.global_position, [body] as Array[PlayerBody])
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "she boards the raft")
	var index: int = _reef_with_page()
	assert_gt(index, 0, "a reef island of this run with the empty raft")
	if index == 0:
		return
	pages._laid_on[PAGE] = [99] as Array
	var reef: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), index)
	shell.session.travel_to(String(REEF), index, reef.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "and lands")
	assert_eq((pages._laid_on.get(PAGE, []) as Array).size(), 2, "the page laid on a second island beside her")
	# The ending: Todos, with her credits last.
	var landed := keeper.body_of(TANIA)
	assert_not_null(landed)
	if landed == null:
		return
	keeper.board(raft, landed.global_position, [shell.session.body(1)] as Array[PlayerBody])
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companion_fates.get(TANIA), EndingRoleData.NpcEndState.ARRIVED)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS, "a lone balsero who brings Tania ashore gets Todos")
	assert_eq(made.ending_pages[-1]["text"], "Hashtag FinDeLaTransmisión. Hashtag Llegamos. Hashtag... ya, ya, me callo.", "she signs off")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_without_her_the_page_goes_on_one_island() -> void:
	await _run()
	var pages := FoundPages.of(shell.session)
	assert_almost_eq(pages.find_rate(), 1.0, 0.0001, "nobody who reads paper")
	var index: int = _reef_with_page()
	if index == 0:
		pending("no reef island of this run has the empty raft")
		return
	pages._laid_on[PAGE] = [99] as Array
	var reef: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), index)
	shell.session.travel_to(String(REEF), index, reef.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq((pages._laid_on.get(PAGE, []) as Array).size(), 1, "one island already had it")


func test_left_in_the_water_she_drowns_and_her_wall_is_the_last_screen() -> void:
	var body := await _run()
	var tania := await _join(body)
	assert_not_null(tania)
	if tania == null:
		return
	var keeper := _keeper()
	var boat := _boat(150.0)
	boat.squad_state = PatrolRoute.Squad.ASHORE
	for i: int in 30:
		keeper._physics_process(5.0)
	assert_false(tania.alive, "nobody fetched her")
	assert_false(shell.session.run_record.has_flag(&"companion_tania_alive"))
	assert_eq(keeper.fates()[TANIA], EndingRoleData.NpcEndState.DIED)
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO, "alone on land after losing her")
	assert_eq(made.ending_pages[-1]["text"], WALL, "her wall is the final screen")
	var pair := RunSummary.new()
	pair.landed = true
	pair.entries.append({"name": "Yuni", "dead": false})
	pair.entries.append({"name": "Lázaro", "dead": false})
	pair.set_companions(keeper.fates())
	EndingScene.fill(pair, false, GameState.content, "es")
	assert_eq(pair.ending_id, DataEnums.Ending.LOS_QUE_LLEGAMOS)
	assert_eq(pair.ending_pages[-1]["text"], WALL)


func test_a_raft_launched_while_she_hides_in_the_water_leaves_her_behind() -> void:
	var body := await _run()
	var tania := await _join(body)
	assert_not_null(tania)
	if tania == null:
		return
	var keeper := _keeper()
	var boat := _boat(150.0)
	boat.squad_state = PatrolRoute.Squad.ASHORE
	keeper._physics_process(FRAME_S)
	assert_true(keeper.members[TANIA].state.fled)
	tania.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	keeper.board(raft, body.global_position, [body] as Array[PlayerBody])
	assert_eq(keeper.members[TANIA].where, CompanionKeeper.Where.GONE, "hiding, she boards nothing")
	assert_true(shell.session.run_record.has_flag(&"companion_tania_left_behind"))
	assert_eq(keeper.fates()[TANIA], EndingRoleData.NpcEndState.LEFT_BEHIND)
