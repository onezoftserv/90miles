extends GutTest
## papo (npcs-dialogue "Companions", endings-progression "Ending selection") with exactly 1 player,
## offline (no hosting, no port, no second peer), through the real shell: on a reef that offers the
## wreck (island 3), Papo stands by the launch; one talk and he joins; he walks after the lone
## player; a raft mended or built beside him goes twice as fast, and so does the wreck's bailing;
## his flask runs dry and sinks Ánimo until a cup of water fills it; he boards the launch, lands on
## the next island beside the player and, landed at the end, makes the ending *Todos* with his line
## on the beach. And when he dies the summary loses him, and two survivors get his empty chair.
## A test copy of the sandbar offers the wreck (the reef chain rolls it).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COPY_ID: StringName = &"test_sandbar_papo"
const PAPO: StringName = &"papo"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0

var settings_path: String = UserTmp.path("test_papo_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"wreck_repair"] as Array[StringName]
	return copy


# A solo run on the wreck's reef, island 3.
func _run() -> PlayerBody:
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.travel_to(String(COPY_ID), 3, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


func _routes() -> IslandRoutes:
	return shell.session.get_node("Routes") as IslandRoutes


func _wreck() -> RouteSighting:
	return _routes().sightings.get(&"wreck_repair") as RouteSighting


# Talks Papo into the party; returns his body.
func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(PAPO)
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(PAPO)


# A dry cell the player can stand on, at least `tiles` from `from`.
func _far_cell(from: Vector2, tiles: float) -> Vector2:
	for cell: Vector2i in NpcPlacement.free_cells(shell.island.built):
		var at := IslandLayout.cell_center(cell)
		if at.distance_to(from) >= tiles * PlayerBody.TILE_SIZE:
			return at
	return from


func test_papo_is_content() -> void:
	var npc := GameState.content.get_entry(&"npcs", PAPO) as NpcData
	assert_not_null(npc, "papo.tres loads")
	assert_eq(npc.category, NpcData.Category.COMPANION)
	assert_eq(npc.age, 52)
	assert_not_null(npc.companion)
	assert_eq(npc.companion.thirst_drain_mult, 1.5, "his thirst drains faster")
	assert_gt(npc.companion.flask_max, 0.0, "he carries a flask")
	assert_eq(CompanionVitals.work_factor(npc.companion, GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData), 2.0, "mends twice as fast")
	assert_eq(CompanionVitals.work_factor(npc.companion, GameState.content.get_entry(&"recipes", &"raft") as RecipeData), 2.0, "builds twice as fast")
	assert_not_null(NpcLookData.frame_of(PAPO), "his figure, composed from the people parts")
	assert_eq(npc.spawn_rules[0].route_id, &"wreck_repair")
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("papo") or line.contains("companion") or line.contains("wreck_repair"), line)


func test_he_stands_by_the_wreck_only_on_island_three_and_later() -> void:
	var body := await _run()
	var standing := NpcKeeper.of(shell.session).body_of(PAPO)
	assert_not_null(standing, "Papo stands on a reef that offers the wreck")
	if standing == null:
		return
	assert_lte(standing.global_position.distance_to(_wreck().global_position), 3.0 * PlayerBody.TILE_SIZE, "beside the launch")
	assert_false(_keeper().has_joined(PAPO))
	assert_not_null(body)
	var npc := GameState.content.get_entry(&"npcs", PAPO) as NpcData
	assert_null(NpcPlacement.rule_for(npc, COPY_ID, 1, [&"wreck_repair"] as Array[StringName]), "never on island 1")
	assert_null(NpcPlacement.rule_for(npc, COPY_ID, 4, [&"raft"] as Array[StringName]), "never where no wreck is")


func test_solo_meets_keeps_and_lands_with_him() -> void:
	var body := await _run()
	var papo := await _join(body)
	# Meet and join.
	assert_not_null(papo, "one talk and he joins")
	if papo == null:
		return
	assert_true(_keeper().has_joined(PAPO))
	assert_null(NpcKeeper.of(shell.session).body_of(PAPO), "his standing figure is gone")
	assert_eq(NpcKeeper.of(shell.session).last_heard[0], &"papo_greet_1", "the lone player hears him")
	assert_true(NpcKeeper.of(shell.session).last_heard.has(&"papo_join_1"))
	assert_true(shell.session.run_record.has_flag(&"companion_papo_alive"))
	assert_true(papo.is_in_group(CompanionState.GROUP), "the HUD's badge reads him")
	var state := CompanionState.of_node(papo)
	assert_eq(state.npc_id, PAPO)
	assert_eq(state.flask, 1.0, "a full flask")
	# Follow: the player walks off; he walks after on the dry grid and stops two tiles short.
	var keeper := _keeper()
	body.global_position = _far_cell(papo.global_position, 8.0)
	var gap_before: float = papo.global_position.distance_to(body.global_position)
	for i: int in 600:
		keeper._physics_process(FRAME_S)
	var gap_after: float = papo.global_position.distance_to(body.global_position)
	assert_lt(gap_after, gap_before, "he follows")
	assert_lte(gap_after, (CompanionFollow.GAP_TILES + 1.0) * PlayerBody.TILE_SIZE, "and keeps near")
	assert_ne(shell.island.built.terrain.terrain_at(CreatureNav.cell_of(papo.global_position)), DataEnums.Terrain.DEEP, "never in deep water")
	# The skill: a mend and a raft are worked twice as fast beside him.
	var mend := GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData
	var near_s: float = body.crafter.recipe_time(mend)
	papo.global_position = body.global_position + Vector2(40.0 * PlayerBody.TILE_SIZE, 0.0)
	var far_s: float = body.crafter.recipe_time(mend)
	assert_almost_eq(far_s / near_s, 2.0, 0.001, "a mend beside Papo takes half the time")
	papo.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	# The wreck's bailing is a repair too.
	var wreck := _wreck()
	papo.global_position = wreck.global_position + Vector2(0.0, PlayerBody.TILE_SIZE)
	assert_almost_eq(wreck.hold_time_for(body), 5.0, 0.001, "he bails beside you: 10 s become 5")
	# The need: the flask runs dry, Ánimo sinks near him, and a cup of rain fills it.
	var member: CompanionKeeper.Member = keeper.members[PAPO]
	member.flask = 0.0
	member.state.thirst = 40.0
	keeper._physics_process(FRAME_S)
	assert_true(CompanionState.of_node(papo).flask_empty())
	assert_eq(CompanionNeed.of(CompanionState.of_node(papo), member.npc.companion, CompanionBadgeTuning.new()), CompanionNeed.Kind.FLASK, "the badge says the flask is dry")
	body.global_position = papo.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	var sum := AnimoAuras.around(body)
	assert_true(sum.has(&"pomo_vacio"), "a dry flask sinks the party's Ánimo")
	assert_lt(sum.morale_per_s, 0.0)
	body.inventory.add(&"rain_cup", 1)
	_select(body, &"rain_cup")
	assert_eq(_keeper().prompt_for(papo, body, "es"), "Llenarle el pomo a Papo")
	papo.interactable.use(body)
	assert_eq(body.inventory.count_id(&"rain_cup"), 0, "the cup is poured in")
	assert_almost_eq(member.flask, 50.0, 0.001)
	assert_false(CompanionState.of_node(papo).flask_empty())
	assert_true(AnimoAuras.around(body).has(&"company"), "with a drink in him he keeps you company")
	member.state.thirst = 90.0
	# Cross and land: the launch takes him (everyone fits), and he lands beside the player.
	body.inventory.add(&"nails", 4)
	body.inventory.add(&"resin", 2)
	body.inventory.add(&"bidon", 1)
	body.global_position = wreck.global_position
	papo.global_position = wreck.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	_routes().discover_check()
	wreck.use(body)
	for i: int in 7:
		wreck.use(body)
	assert_eq(wreck.stage(), RouteSighting.Stage.RIDE)
	wreck.use(body)
	assert_true(_routes().has_left(1), "gone in the launch")
	var flask_aboard: float = member.state.flask
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "Papo boards with him")
	assert_eq(member.riders, [1] as Array[int])
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_frames(2)
	assert_eq(shell.island.layout.id, &"coast_cay", "the lone sailor lands")
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "and Papo with him")
	var landed := _keeper().body_of(PAPO)
	assert_not_null(landed, "standing on the next island")
	if landed == null:
		return
	assert_lte(landed.global_position.distance_to(shell.session.body(1).global_position), 4.0 * PlayerBody.TILE_SIZE, "beside the player")
	assert_almost_eq(CompanionState.of_node(landed).flask, flask_aboard, 0.01, "his flask crossed as it was")
	# The ending: he boards the last crossing and the party lands: two survivors, all met, Todos.
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	_keeper().board(raft, landed.global_position, [shell.session.body(1)] as Array[PlayerBody])
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companion_fates, {PAPO: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int])
	assert_eq(made.companions_saved, 1)
	assert_eq(made.companions_lost, 0)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS, "a lone balsero who brings Papo ashore gets Todos")
	var texts: Array[String] = []
	for page: Dictionary in made.ending_pages:
		texts.append(page["text"])
	assert_eq(texts[0], "Todos.")
	assert_true(texts.any(func(text: String) -> bool: return text.begins_with("Papo se baja el último")), "his line on the beach")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_when_he_dies_the_ending_keeps_his_chair_empty() -> void:
	var body := await _run()
	var papo := await _join(body)
	assert_not_null(papo)
	if papo == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[PAPO]
	member.flask = 0.0
	member.state.thirst = 0.0
	member.state.health = 1.0
	keeper._physics_process(2.0 * FRAME_S)
	keeper._physics_process(4.0)
	assert_false(papo.alive, "parched, he dies")
	assert_eq(CompanionNeed.of(CompanionState.of_node(papo), member.npc.companion, CompanionBadgeTuning.new()), CompanionNeed.Kind.GONE)
	assert_false(papo.interactable.enabled, "he offers nothing now")
	assert_eq(papo.animo_aura_id, &"", "and carries no aura")
	assert_false(shell.session.run_record.has_flag(&"companion_papo_alive"))
	assert_eq(keeper.fates(), {PAPO: EndingRoleData.NpcEndState.DIED} as Dictionary[StringName, int])
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companions_lost, 1)
	assert_eq(made.companions_saved, 0)
	assert_eq(SummaryScreen.format_companions(made.companions_saved, made.companions_lost).is_empty(), false)
	# Alone on land, the design's order says Solo: one survivor.
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO, "a lone survivor who lost Papo walks alone")
	# Two survivors who lost him: Los que llegamos, with his flask on the empty chair.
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
	assert_eq(texts[3], "Sobra una silla. Nadie la quita, y el café de ese puesto se lo toman entre to's.")
	assert_eq(texts[4], "En la silla vacía alguien dejó un pomo de metal, abollado. Nadie lo endereza: Papo llevaba años diciendo que eso eran diez minutos.", "his empty chair")
	# He was not there to arrive: no line on a Todos beach either.
	assert_eq(EndingScene.slot_lines(DataEnums.Ending.TODOS, &"beach", keeper.fates(), GameState.content), [] as Array[DialogueLineData])


func test_a_route_that_leaves_him_behind_sets_the_flag() -> void:
	var body := await _run()
	var papo := await _join(body)
	assert_not_null(papo)
	if papo == null:
		return
	var keeper := _keeper()
	# The player leaves alone from far away: the last living player is gone, so Papo stays.
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	papo.global_position = body.global_position + Vector2(30.0 * PlayerBody.TILE_SIZE, 0.0)
	keeper.board(raft, body.global_position, [body] as Array[PlayerBody])
	assert_eq(keeper.members[PAPO].where, CompanionKeeper.Where.GONE)
	assert_true(shell.session.run_record.has_flag(&"companion_papo_left_behind"), "the left-behind flag")
	assert_eq(keeper.fates()[PAPO], EndingRoleData.NpcEndState.LEFT_BEHIND)


func _select(body: PlayerBody, id: StringName) -> void:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return
