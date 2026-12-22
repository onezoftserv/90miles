extends GutTest
## el-chino (npcs-dialogue "Companions", endings-progression "Ending selection") with exactly 1
## player, offline (no hosting, no port, no second peer), through the real shell on the real coast
## cay: the run's companion lot stands El Chino in its scrub; one talk and he joins; beside him a
## patrol takes longer to spot the lone player; a fire lit near him at night frightens him, sinks
## the player's Ánimo and shows on his badge until it goes out (by day he does not mind); he boards
## the raft, lands on the reef beside the player and, landed at the end, has the last word in
## *Todos*. Dead, his card lies on the empty chair; a raft launched far from him leaves him behind.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHINO: StringName = &"el_chino"
const COAST: StringName = &"coast_cay"
const REEF: StringName = &"reef_traps"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0

var settings_path: String = UserTmp.path("test_el_chino_solo_settings.cfg")
var shell: GameShell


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


# The first run seed whose lot stands El Chino on the coast cay.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(CHINO):
			return run_seed
	return 0


# A solo run on the coast cay, island 2, at night.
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
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


# Talks El Chino into the party; returns his body.
func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(CHINO)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(CHINO)


func _fire_at(at: Vector2) -> Node2D:
	var fire := Node2D.new()
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	shell.session.add_child(fire)
	fire.global_position = at
	return fire


func test_solo_meets_hides_fears_the_fire_and_lands_with_him() -> void:
	var body := await _run()
	assert_eq(shell.island.layout.id, COAST)
	var standing := NpcKeeper.of(shell.session).body_of(CHINO)
	assert_not_null(standing, "the lot stood him on the coast cay")
	if standing == null:
		return
	assert_eq(shell.island.built.terrain.terrain_at(CreatureNav.cell_of(standing.global_position)), DataEnums.Terrain.SCRUB, "crouched in the scrub")
	var chino := await _join(body)
	assert_not_null(chino, "one talk and he joins")
	if chino == null:
		return
	var keeper := _keeper()
	var talk := NpcKeeper.of(shell.session)
	assert_eq(talk.last_heard[0], &"el_chino_greet_1", "the lone player hears him")
	assert_true(talk.last_heard.has(&"el_chino_join_1"))
	assert_true(shell.session.run_record.has_flag(&"companion_el_chino_alive"))
	var block: CompanionData = keeper.members[CHINO].npc.companion
	# The skill: beside him a patrol's spot takes 3.5 s instead of 2.
	chino.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	body.spot_meter.spot_time_s = 2.0
	body.spot_meter.value = 2.0
	assert_almost_eq(body.spot_fraction(), 2.0 / 3.5, 0.001, "the eye fills slower beside him")
	var bonus: float = SpotMeter.stealth_bonus_s(0, CompanionSkill.modifiers_near(body, ModifierData.Stat.PATROL_SPOT_TIME))
	assert_almost_eq(bonus, 1.5, 0.001, "what the patrol watch adds to the spot time")
	body.spot_meter.value = 0.0
	assert_false(body.spot_meter.step(true, false, 2.0, bonus), "two seconds in the light and still unseen")
	chino.global_position = body.global_position + Vector2(30.0 * PlayerBody.TILE_SIZE, 0.0)
	assert_eq(CompanionSkill.modifiers_near(body, ModifierData.Stat.PATROL_SPOT_TIME), [] as Array[ModifierData], "out of his range, no help")
	body.spot_meter.value = 0.0
	# The need: a fire lit near him at night frightens him.
	chino.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper._physics_process(FRAME_S)
	assert_false(chino.afraid, "no fire, no fear")
	assert_true(AnimoAuras.around(body).has(&"company"), "he keeps the lone balsero company")
	var fire := _fire_at(body.global_position + Vector2(2.0 * PlayerBody.TILE_SIZE, 0.0))
	keeper._physics_process(FRAME_S)
	assert_true(chino.afraid, "a fire at night")
	assert_eq(CompanionNeed.of(CompanionState.of_node(chino), block, CompanionBadgeTuning.new()), CompanionNeed.Kind.FIRE, "the badge says so")
	var sum := AnimoAuras.around(body)
	assert_true(sum.has(&"candela_de_noche"), "his fear sinks the player's Ánimo")
	assert_false(sum.has(&"company"), "no company from him while it burns")
	chino.interactable.use(body)
	assert_true(String(talk.last_heard[0]).begins_with("el_chino_fire_"), "he wants it out")
	fire.queue_free()
	await wait_process_frames(1)
	keeper._physics_process(FRAME_S)
	assert_false(chino.afraid, "the fire is out")
	# By day a fire does not frighten him.
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	await wait_process_frames(2)
	fire = _fire_at(body.global_position + Vector2(2.0 * PlayerBody.TILE_SIZE, 0.0))
	keeper._physics_process(FRAME_S)
	assert_eq(shell.session.climate.phase, DataEnums.DayPhase.DAY)
	assert_false(chino.afraid, "by day he does not mind a fire")
	fire.queue_free()
	# Cross and land: the raft takes him, and he lands on the reef beside the player.
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	keeper.board(raft, body.global_position, [body] as Array[PlayerBody])
	var member: CompanionKeeper.Member = keeper.members[CHINO]
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "he boards the raft")
	var reef: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), 3)
	shell.session.travel_to(String(REEF), 3, reef.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "and lands")
	var landed := keeper.body_of(CHINO)
	assert_not_null(landed, "standing on the reef")
	if landed == null:
		return
	assert_lte(landed.global_position.distance_to(shell.session.body(1).global_position), 4.0 * PlayerBody.TILE_SIZE, "beside the player")
	# The ending: Todos, with his narration last.
	keeper.board(raft, landed.global_position, [shell.session.body(1)] as Array[PlayerBody])
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companion_fates.get(CHINO), EndingRoleData.NpcEndState.ARRIVED)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS, "a lone balsero who brings El Chino ashore gets Todos")
	assert_true((made.ending_pages[-1]["text"] as String).ends_with("Fin de la transmisión."), "he has the last word")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_when_he_dies_his_card_is_on_the_chair() -> void:
	var body := await _run()
	var chino := await _join(body)
	assert_not_null(chino)
	if chino == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[CHINO]
	member.flask = 0.0
	member.state.thirst = 0.0
	member.state.health = 1.0
	keeper._physics_process(4.0)
	assert_false(chino.alive, "parched, he dies")
	chino.global_position = body.global_position
	assert_eq(CompanionSkill.modifiers_near(body, ModifierData.Stat.PATROL_SPOT_TIME), [] as Array[ModifierData], "the dead hide nobody")
	var fire := _fire_at(body.global_position)
	keeper._physics_process(FRAME_S)
	assert_eq(chino.animo_aura_id, &"", "and fear nothing")
	fire.queue_free()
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
	assert_true(texts.has("En la silla vacía hay una tarjeta de internet, raspada y sin usar. El Chino siempre guardaba una pa' cuando llegara. Nadie la coge: seguro que la cobra."), "his empty chair")


func test_a_raft_launched_far_from_him_leaves_him_behind() -> void:
	var body := await _run()
	var chino := await _join(body)
	assert_not_null(chino)
	if chino == null:
		return
	var keeper := _keeper()
	chino.global_position = body.global_position + Vector2(30.0 * PlayerBody.TILE_SIZE, 0.0)
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	keeper.board(raft, body.global_position, [body] as Array[PlayerBody])
	assert_eq(keeper.members[CHINO].where, CompanionKeeper.Where.GONE)
	assert_true(shell.session.run_record.has_flag(&"companion_el_chino_left_behind"))
	assert_eq(keeper.fates()[CHINO], EndingRoleData.NpcEndState.LEFT_BEHIND)
