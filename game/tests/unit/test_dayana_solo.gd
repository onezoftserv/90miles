extends GutTest
## dayana (npcs-dialogue "Companions", endings-progression "Ending selection") with exactly 1 player,
## offline (no hosting, no port, no second peer), through the real shell on the real reef: the
## run's companion lot stands Dayana on one reef cay; one talk and she joins with her broken ankle;
## she limps after the lone player at half a walk and a swimmers' route cannot take her; aloe and a
## rag held out to her splint the ankle and she walks and runs again; a night's sleep beside her
## heals; she boards the raft, lands beside the player and, landed at the end, calls everyone's
## family in *Todos*. Dead, she leaves her rag and aloe on the empty chair; a swim leaves her behind.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const DAYANA: StringName = &"dayana"
const REEF: StringName = &"reef_traps"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0

var settings_path: String = UserTmp.path("test_dayana_solo_settings.cfg")
var shell: GameShell
## The island the lot stands her on in this test's run.
var her_island: int = 0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose lot stands Dayana somewhere.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if plan.has(DAYANA):
			her_island = plan[DAYANA]
			return run_seed
	return 0


# A solo run on the reef cay the lot picked for her.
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
	_travel(her_island)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _travel(index: int) -> void:
	var island: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), index)
	shell.session.travel_to(String(REEF), index, island.island_hash, {1: ARRIVAL}, 0.0)


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


# Talks Dayana into the party; returns her body.
func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(DAYANA)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(DAYANA)


# A dry cell the player can stand on, at least `tiles` from `from`.
func _far_cell(from: Vector2, tiles: float) -> Vector2:
	for cell: Vector2i in NpcPlacement.free_cells(shell.island.built):
		var at := IslandLayout.cell_center(cell)
		if at.distance_to(from) >= tiles * PlayerBody.TILE_SIZE:
			return at
	return from


func _select(body: PlayerBody, id: StringName) -> void:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


func test_solo_meets_splints_rests_and_lands_with_her() -> void:
	var body := await _run()
	assert_gt(her_island, 2, "a reef cay")
	var standing := NpcKeeper.of(shell.session).body_of(DAYANA)
	assert_not_null(standing, "the lot stood her on island %d" % her_island)
	var standing_at: Vector2 = standing.position
	var dayana := await _join(body)
	# Meet and join.
	assert_not_null(dayana, "one talk and she joins")
	if dayana == null:
		return
	var keeper := _keeper()
	var talk := NpcKeeper.of(shell.session)
	assert_eq(talk.last_heard[0], &"dayana_greet_1", "the lone player hears her")
	assert_true(talk.last_heard.has(&"dayana_join_1"))
	# lo-que-si-hay: the aloe her deal asks for grows near her (a reef has none of its own).
	var aloes: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"aloe" and item.position.distance_to(standing_at) <= 15.0 * PlayerBody.TILE_SIZE:
			aloes.append(item)
	assert_eq(aloes.size(), 1, "one aloe, a short walk from her")
	# lo-que-me-pidieron: and the libreta keeps what she asked for.
	assert_eq(talk.errand_lines(), PackedStringArray(["Dayana (tobillo partido): 0/1 Sábila, 0/1 Trapo."]))
	assert_true(shell.session.run_record.has_flag(&"companion_dayana_alive"))
	var state := CompanionState.of_node(dayana)
	assert_eq(state.statuses, [&"tobillo"] as Array[StringName], "her body shows the ankle")
	var block: CompanionData = keeper.members[DAYANA].npc.companion
	assert_eq(CompanionNeed.of(state, block, CompanionBadgeTuning.new()), CompanionNeed.Kind.CURE, "hasta-en-balsa: her badge asks for what mends it")
	# She limps after the player: never faster than half a walk.
	body.global_position = _far_cell(dayana.global_position, 12.0)
	var from: Vector2 = dayana.global_position
	for i: int in 120:
		keeper._physics_process(FRAME_S)
	var limped: float = dayana.global_position.distance_to(from)
	assert_gt(limped, 0.0, "she follows")
	assert_lte(limped, MovementModel.WALK_SPEED * 0.5 * 2.0 * PlayerBody.TILE_SIZE + 1.0, "at half a walk, never a run")
	# A swimmers' route cannot take her while she is hurt.
	var dolphins := GameState.content.get_entry(&"routes", &"dolphins") as RouteData
	assert_false(CompanionKeeper.may_ride(block, dolphins, 1, keeper.members[DAYANA].state))
	# The need: aloe alone is not enough; aloe and a rag splint the ankle.
	dayana.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	body.inventory.add(&"aloe", 1)
	_select(body, &"aloe")
	assert_eq(keeper.prompt_for(dayana, body, "es"), "Entablillarle el tobillo a Dayana")
	dayana.interactable.use(body)
	assert_eq(talk.last_heard, [&"dayana_cure_missing"] as Array[StringName], "the rest of the cure is missing")
	assert_eq(body.inventory.count_id(&"aloe"), 1, "nothing taken")
	body.inventory.add(&"cloth", 1)
	dayana.interactable.use(body)
	assert_eq(talk.last_heard, [&"dayana_cured_1"] as Array[StringName], "splinted")
	assert_eq(body.inventory.count_id(&"aloe") + body.inventory.count_id(&"cloth"), 0, "both taken")
	state = CompanionState.of_node(dayana)
	assert_true(state.statuses.is_empty(), "the ankle is cured")
	assert_true(talk.errand_lines().is_empty(), "nothing left to bring her")
	assert_eq(CompanionNeed.of(state, block, CompanionBadgeTuning.new()), CompanionNeed.Kind.NONE)
	assert_true(CompanionKeeper.may_ride(block, dolphins, 1, keeper.members[DAYANA].state), "healed, she swims")
	assert_true(AnimoAuras.around(body).has(&"company"), "she keeps the lone balsero company")
	# The skill: a night's sleep beside her heals.
	var rest := shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	var fire := Node2D.new()
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	shell.session.add_child(fire)
	fire.global_position = body.global_position
	body.meters.health = 50.0
	assert_eq(rest.rest_for(1), RestKeeper.Note.NONE, "asleep by the fire")
	for i: int in 10:
		rest.step(1.0)
	var per_s: float = 30.0 / rest.tuning.full_night_s
	# bien-comio-y-dormio: the sleep itself heals too; hers comes on top.
	var slept_per_s: float = rest.tuning.heal_health_per_s
	assert_almost_eq(body.meters.health, 50.0 + (per_s + slept_per_s) * 10.0, 0.05, "she tends the sleeper")
	dayana.global_position = body.global_position + Vector2(30.0 * PlayerBody.TILE_SIZE, 0.0)
	var before: float = body.meters.health
	for i: int in 10:
		rest.step(1.0)
	assert_almost_eq(body.meters.health, before + slept_per_s * 10.0, 0.001, "out of her reach, only the sleep's")
	rest.wake_for(1, RestKeeper.Note.NONE)
	rest.step(FRAME_S)
	fire.queue_free()
	# Cross and land: the raft takes her, and she lands beside the player.
	dayana.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	keeper.board(raft, body.global_position, [body] as Array[PlayerBody])
	var member: CompanionKeeper.Member = keeper.members[DAYANA]
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "she boards the raft")
	_travel(her_island + 1)
	await wait_process_frames(2)
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "and lands")
	var landed := keeper.body_of(DAYANA)
	assert_not_null(landed, "standing on the next island")
	if landed == null:
		return
	assert_lte(landed.global_position.distance_to(shell.session.body(1).global_position), 4.0 * PlayerBody.TILE_SIZE, "beside the player")
	assert_true(CompanionState.of_node(landed).statuses.is_empty(), "her splint crossed with her")
	# The ending: she boards the last crossing and the party lands: two survivors, Todos.
	keeper.board(raft, landed.global_position, [shell.session.body(1)] as Array[PlayerBody])
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companion_fates, {DAYANA: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int])
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS, "a lone balsero who brings Dayana ashore gets Todos")
	var texts: Array[String] = []
	for page: Dictionary in made.ending_pages:
		texts.append(page["text"])
	assert_true(texts.any(func(text: String) -> bool: return text.begins_with("En el muelle, Dayana")), "she calls everyone's family")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_when_she_dies_her_chair_is_empty() -> void:
	var body := await _run()
	var dayana := await _join(body)
	assert_not_null(dayana)
	if dayana == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[DAYANA]
	member.flask = 0.0
	member.state.thirst = 0.0
	member.state.health = 1.0
	keeper._physics_process(4.0)
	assert_false(dayana.alive, "parched, she dies")
	assert_false(shell.session.run_record.has_flag(&"companion_dayana_alive"))
	assert_eq(CompanionSkill.heal_per_night_at(body), 0.0, "the dead heal nobody")
	assert_eq(dayana.animo_aura_id, &"", "and keep no company")
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companions_lost, 1)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO, "alone on land after losing her")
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
	assert_true(texts.has("En la silla vacía hay un trapo enrollado y una penca de sábila. Dayana habría dicho que eso no es un vendaje, que eso es una vergüenza."), "her empty chair")


func test_a_swim_leaves_her_behind_while_she_is_hurt() -> void:
	var body := await _run()
	var dayana := await _join(body)
	assert_not_null(dayana)
	if dayana == null:
		return
	var keeper := _keeper()
	dayana.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	var swim := GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData
	keeper.board(swim, body.global_position, [body] as Array[PlayerBody])
	assert_eq(keeper.members[DAYANA].where, CompanionKeeper.Where.GONE, "nobody carries her through the water")
	assert_true(shell.session.run_record.has_flag(&"companion_dayana_left_behind"))
	assert_eq(keeper.fates()[DAYANA], EndingRoleData.NpcEndState.LEFT_BEHIND)
