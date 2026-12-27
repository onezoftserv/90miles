extends GutTest
## alfredo (npcs-dialogue "Companions", endings-progression "Ending selection") with exactly 1 player,
## offline (no hosting, no port, no second peer), through the real shell on a real reef cay: the
## run's companion lot stands the doctor on the rocks; one talk and he joins; a night's rest beside
## him heals twice Dayana's rate, and beside him an unknown plant in the bag is named; he takes a
## pill each dawn, and with none left the dawn costs him 20 health until the player hands him the
## expired pills; he refuses the long swim and rafts on with the player; landed, he speaks at the pier.
## With no pills he dies, and his bag is on the empty chair; left behind, he says why.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ALFREDO: StringName = &"alfredo"
const PILLS: StringName = &"pastillas_vencidas"
const REEF: StringName = &"reef_traps"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0
const SPEECH: String = "Señores, yo esto ya lo hice una vez, en el noventa y cuatro. La segunda vez duele igual. Bienvenidos a Hialeah... bueno, casi. Gracias a Dios."
const BAG: String = "En la silla vacía, el maletín del doctor, abierto: el pomo de sus pastillas, una estampita de la Caridad y un mazo de tarjetas de su consulta. En Hialeah, claro."

var settings_path: String = UserTmp.path("test_alfredo_solo_settings.cfg")
var shell: GameShell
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


# The first run seed whose lot stands the doctor on a reef cay, and that island.
func _seed() -> int:
	for run_seed: int in range(1, 300):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if plan.has(ALFREDO):
			his_island = plan[ALFREDO]
			return run_seed
	return 0


# A solo run on his reef cay, by day.
func _run() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = _seed()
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


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(ALFREDO)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(ALFREDO)


# A whole night, then the dawn after it, with the keeper stepping at each.
func _night_and_dawn() -> void:
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	await wait_process_frames(2)
	_keeper()._physics_process(FRAME_S)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	await wait_process_frames(2)
	_keeper()._physics_process(FRAME_S)


func _select(body: PlayerBody, id: StringName) -> void:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


func _card(item_id: StringName, body: PlayerBody) -> String:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	return ItemCardText.build(item, null, body, load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning, HudText.load_default()).text()


func test_solo_meets_heals_identifies_takes_his_pills_and_speaks_at_the_pier() -> void:
	var body := await _run()
	assert_between(his_island, 5, 6, "a late reef cay")
	var standing := NpcKeeper.of(shell.session).body_of(ALFREDO)
	assert_not_null(standing, "the lot stood him there")
	if standing == null:
		return
	var ground: DataEnums.Terrain = shell.island.built.terrain.terrain_at(CreatureNav.cell_of(standing.global_position))
	assert_eq(ground, DataEnums.Terrain.ROCK, "on the rocks")
	var alfredo := await _join(body)
	assert_not_null(alfredo, "one talk and he joins")
	if alfredo == null:
		return
	var keeper := _keeper()
	var talk := NpcKeeper.of(shell.session)
	assert_eq(talk.last_heard[0], &"alfredo_greet_1")
	assert_true(talk.last_heard.has(&"alfredo_join_1"))
	assert_true(shell.session.run_record.has_flag(&"companion_alfredo_alive"))
	var member: CompanionKeeper.Member = keeper.members[ALFREDO]
	var block: CompanionData = member.npc.companion
	assert_eq(alfredo.doses, 3, "three pills in his bag, on his body")
	# The médico: a night beside him heals twice Dayana's rate.
	alfredo.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_almost_eq(CompanionSkill.heal_per_night_at(body), 60.0, 0.0001, "60 a night beside him")
	# He identifies plants. Re-pinned 2026-12-13 (fruta-roja): the card no longer reads the plant by
	# itself beside him; beside him an unknown plant in the bag is named for the party, for good, and
	# then its card says what it is. Away from him nothing names it.
	var names := IdentifyKeeper.of(shell.session)
	body.inventory.add(&"manzanillo", 1)
	alfredo.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE * 20.0, 0.0)
	names.check_sight()
	assert_false(names.knows(&"manzanillo"), "alone, an unknown plant")
	assert_false(_card(&"manzanillo", body).contains("manzanita de la muerte"), "its card tells nothing")
	alfredo.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	names.check_sight()
	assert_true(names.knows(&"manzanillo"), "he names it")
	assert_true(_card(&"manzanillo", body).contains("manzanita de la muerte"), "he knows the plant")
	alfredo.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE * 20.0, 0.0)
	assert_true(_card(&"manzanillo", body).contains("manzanita de la muerte"), "known for good")
	alfredo.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	body.inventory.remove_id(&"manzanillo", 1)
	# His heart: no running.
	assert_false(CompanionVitals.can_run(member.state, block))
	# A pill at dawn.
	await _night_and_dawn()
	assert_eq(member.state.doses, 2, "one pill a day")
	assert_eq(keeper.last_call, &"alfredo_pill_1", "he says so")
	assert_eq(alfredo.doses, 2)
	# lo-que-acaba-de-pasar: with something else still over his head the pill waits, and the roof comes first.
	member.state.doses = 3
	assert_lt(member.quiet_s, CompanionKeeper.DOSE_AFTER_S, "he has just said so")
	keeper.last_call = &""
	await _night_and_dawn()
	assert_eq([member.state.doses, keeper.last_call], [2, &""], "he takes it, and lets his words be read")
	member.quiet_s = CompanionKeeper.DOSE_AFTER_S
	keeper._physics_process(FRAME_S)
	assert_eq(keeper.last_call, &"alfredo_pill_2", "and then he says so")
	# Out of pills: the dawn costs him 20 health and his badge asks for them.
	member.state.doses = 0
	member.state.health = 100.0
	# lo-que-acaba-de-pasar: a day has gone by since he said his good morning.
	member.quiet_s = CompanionKeeper.DOSE_AFTER_S
	await _night_and_dawn()
	assert_almost_eq(member.state.health, 80.0, 0.5, "health -20 with no pill")
	assert_true(String(keeper.last_call).begins_with("alfredo_no_pill_"), "he says so")
	assert_eq(CompanionNeed.of(CompanionState.of_node(alfredo), block, CompanionBadgeTuning.new()), CompanionNeed.Kind.DOSE, "his badge: no pills")
	alfredo.interactable.use(body)
	assert_eq(talk.last_heard[0], &"alfredo_no_pills_talk_1", "he asks for them")
	# The player hands him the expired pills.
	body.inventory.add(PILLS, 2)
	_select(body, PILLS)
	assert_eq(keeper.prompt_for(alfredo, body, "es"), "Darle las pastillas a Doctor Alfredo")
	alfredo.interactable.use(body)
	assert_eq(String(talk.last_heard[0]), "alfredo_dose_given_1", "he reads the date and takes them")
	assert_eq(member.state.doses, 1)
	assert_eq(body.inventory.count_id(PILLS), 1, "one taken")
	# hasta-en-balsa: a "not one left" still held back is no news once a pill is in his bag.
	member.state.doses = 0
	member.dose_call = CompanionKeeper.NO_DOSE_CALL
	member.quiet_s = 0.0
	_select(body, PILLS)
	alfredo.interactable.use(body)
	assert_eq([member.state.doses, member.dose_call], [1, &""], "handed over, it is taken back")
	body.inventory.add(PILLS, 1)
	_select(body, PILLS)
	member.state.doses = block.daily_item_max
	alfredo.interactable.use(body)
	assert_eq(talk.last_heard[0], &"alfredo_dose_full_1", "a full bag takes no more")
	assert_eq(body.inventory.count_id(PILLS), 1)
	body.held_slot = -1
	# The long swim: the launch prompt names him; the raft takes him.
	assert_eq(keeper.staying_names(_route(&"binoculars_swim"), body.global_position, 1, "es"), PackedStringArray(["Doctor Alfredo"]))
	assert_eq(keeper.staying_names(_route(&"raft"), body.global_position, 1, "es"), PackedStringArray())
	keeper.board(_route(&"raft"), body.global_position, [body] as Array[PlayerBody])
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "he boards the raft")
	var next: int = his_island + 1 if his_island < 6 else 6
	_travel(next)
	await wait_process_frames(2)
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "and lands")
	var landed := keeper.body_of(ALFREDO)
	assert_not_null(landed)
	if landed == null:
		return
	keeper.board(_route(&"raft"), landed.global_position, [shell.session.body(1)] as Array[PlayerBody])
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companion_fates.get(ALFREDO), EndingRoleData.NpcEndState.ARRIVED)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS, "a lone balsero who brings the doctor ashore gets Todos")
	var texts: Array[String] = []
	for page: Dictionary in made.ending_pages:
		texts.append(page["text"])
	assert_true(texts.has(SPEECH), "he speaks at the pier")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_without_pills_his_heart_gives_out_and_his_bag_is_on_the_chair() -> void:
	var body := await _run()
	var alfredo := await _join(body)
	assert_not_null(alfredo)
	if alfredo == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[ALFREDO]
	member.state.doses = 0
	for day: int in 5:
		await _night_and_dawn()
	assert_false(alfredo.alive, "five dawns with no pill")
	assert_eq(keeper.fates()[ALFREDO], EndingRoleData.NpcEndState.DIED)
	assert_false(shell.session.run_record.has_flag(&"companion_alfredo_alive"))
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
	assert_true(texts.has(BAG), "his bag of pills on the empty chair")
	assert_false(texts.has(SPEECH), "nobody speaks at the pier")


func test_the_long_swim_leaves_him_and_he_says_why() -> void:
	var body := await _run()
	var alfredo := await _join(body)
	assert_not_null(alfredo)
	if alfredo == null:
		return
	var keeper := _keeper()
	alfredo.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper.board(_route(&"binoculars_swim"), body.global_position, [body] as Array[PlayerBody])
	assert_eq(keeper.last_call, &"alfredo_refuse_vessel_1", "his heart will not swim it")
	assert_eq(keeper.members[ALFREDO].where, CompanionKeeper.Where.GONE)
	assert_eq(keeper.fates()[ALFREDO], EndingRoleData.NpcEndState.LEFT_BEHIND)
	assert_true(shell.session.run_record.has_flag(&"companion_alfredo_left_behind"))
	assert_almost_eq(body.meters.morale, 100.0, 0.5, "no morale cost but Marisol's")
