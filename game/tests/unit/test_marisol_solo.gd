extends GutTest
## marisol (npcs-dialogue "Companions", endings-progression "Ending selection") with exactly 1 player,
## offline (no hosting, no port, no second peer), through the real shell on the real sandbar: the
## run's companion lot stands Marisol under a palm; one talk and she joins; she drinks half again as
## fast; a vessel she cannot ride leaves without her and she says so (the launch prompt names her); the
## first capture with her softens the captain, who releases the party at the next island with her;
## the second capture does not; she rafts on with the player and, landed, the credits of *Todos* end
## with the baby's name. A raft that breaks under her with no tube to spare drowns her; left behind,
## she costs the lone player 15 morale and leaves a coconut on the empty chair.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MARISOL: StringName = &"marisol"
const SANDBAR: StringName = &"sandbar"
const COAST: StringName = &"coast_cay"
const REEF: StringName = &"reef_traps"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const SURVIVAL: SurvivalTuning = preload("res://resources/survival_tuning.tres")
const BABY: String = "Al final de los créditos, en letra chiquita: Esteban, como su papá. Nacido en tierra firme. Polizón de la balsa."
const CHAIR: String = "En la silla de Marisol alguien dejó un coco sin abrir, con un buchito marcado con la uña. Con eso, según ella, hay pa' una semana."

var settings_path: String = UserTmp.path("test_marisol_solo_settings.cfg")
var shell: GameShell
var lines: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	lines = []


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose lot stands Marisol on the sandbar.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(MARISOL):
			return run_seed
	return 0


# A solo run on the sandbar, island 1, by day, with her seed.
func _run() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = _seed()
	shell.session.travel_to(String(SANDBAR), 1, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var capture := CaptureScene.of(shell.session)
	capture.line_changed.connect(func() -> void: lines.append(capture.current_line_id))
	return body


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


# Talks Marisol into the party; returns her body.
func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(MARISOL)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(MARISOL)


# A soldier's capture of the lone player, played to its end.
func _capture(body: PlayerBody) -> void:
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var capture := CaptureScene.of(shell.session)
	CaptureRules.capture(body, body, patrol)
	capture.on_captured(body, null)
	await wait_process_frames(2)
	var guard: int = 0
	while capture.playing and guard < 40:
		capture.skip()
		guard += 1
	await wait_process_frames(3)


func _reef(index: int) -> void:
	var island: GeneratedIsland = ReefSamples.dressed(shell.travel.run_seed(), index)
	shell.session.travel_to(String(REEF), index, island.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)


# A raft crossing of the lone player that broke on the way, with `tubes` spare inner tubes.
func _broken_raft(tubes: int) -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.broken = true
	result.tubes_left = tubes
	result.riders[1] = {"health": 80.0, "energy": 40.0, "aboard": false, "dead": false}
	return result


func test_solo_meets_her_under_a_palm_is_freed_by_the_captain_and_lands_with_her() -> void:
	var body := await _run()
	assert_eq(shell.island.layout.id, SANDBAR)
	var standing := NpcKeeper.of(shell.session).body_of(MARISOL)
	assert_not_null(standing, "the lot stood her on the sandbar")
	if standing == null:
		return
	var palm: Vector2i = shell.island.built.palms[-1]
	assert_lte(Vector2(CreatureNav.cell_of(standing.global_position) - palm).length(), 2.5, "under a palm")
	var marisol := await _join(body)
	assert_not_null(marisol, "one talk and she joins")
	if marisol == null:
		return
	var keeper := _keeper()
	var talk := NpcKeeper.of(shell.session)
	assert_eq(talk.last_heard[0], &"marisol_greet_1", "the lone player hears her")
	assert_true(talk.last_heard.has(&"marisol_join_1"))
	assert_true(shell.session.run_record.has_flag(&"companion_marisol_alive"))
	var member: CompanionKeeper.Member = keeper.members[MARISOL]
	assert_true(AnimoAuras.around(body).has(&"company"), "she keeps the lone balsero company")
	# Thirst: half again the players' rate.
	var before: float = member.state.thirst
	keeper._physics_process(10.0)
	assert_almost_eq(before - member.state.thirst, SURVIVAL.thirst_per_s * 1.5 * 10.0, 0.01, "she drinks for two")
	# The dolphins will not take her: the launch prompt names her, and nothing is decided yet.
	marisol.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_eq(keeper.staying_names(_route(&"dolphins"), body.global_position, 1, "es"), PackedStringArray(["Marisol"]), "the launch warns")
	assert_eq(keeper.staying_names(_route(&"raft"), body.global_position, 1, "es"), PackedStringArray(), "the raft takes her")
	# The first capture with her: the captain softens and lets the party go on, her with it.
	await _capture(body)
	assert_true(lines.has(&"captura_marisol_open"), "he sees the belly")
	assert_true(lines.has(&"captura_marisol_plea"), "she speaks for the party")
	assert_false(lines.has(&"captura_act_singular_acta"), "no interrogation")
	assert_true(shell.session.run_record.has_flag(&"captura_marisol"), "spent")
	assert_eq(shell.island.layout.id, COAST, "released at the next island")
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "with her")
	assert_eq(member.fate, EndingRoleData.NpcEndState.ANY, "not left behind")
	assert_not_null(keeper.body_of(MARISOL), "she stands on the coast cay")
	assert_false(shell.session.run_record.has_flag(&"companion_marisol_left_behind"))
	# The second capture: no more softening.
	lines.clear()
	await _capture(body)
	assert_false(lines.has(&"captura_marisol_open"), "once")
	assert_eq(lines[0], &"captura_open_again", "and he remembers the party")
	# Cross and land: the raft takes her to the reef, and at the end Todos names the baby.
	var landed := keeper.body_of(MARISOL)
	assert_not_null(landed, "she came back with the party")
	if landed == null:
		return
	var player := shell.session.body(1)
	landed.global_position = player.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper.board(_route(&"raft"), player.global_position, [player] as Array[PlayerBody])
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "she boards the raft")
	await _reef(3)
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "and lands")
	var ashore := keeper.body_of(MARISOL)
	assert_not_null(ashore)
	if ashore == null:
		return
	keeper.board(_route(&"raft"), ashore.global_position, [shell.session.body(1)] as Array[PlayerBody])
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companion_fates.get(MARISOL), EndingRoleData.NpcEndState.ARRIVED)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS, "a lone balsera who brings Marisol ashore gets Todos")
	assert_eq(made.ending_pages[-1]["text"], BABY, "the credits name the baby")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_a_raft_that_breaks_under_her_drowns_her_unless_a_tube_is_left() -> void:
	var body := await _run()
	var marisol := await _join(body)
	assert_not_null(marisol)
	if marisol == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[MARISOL]
	marisol.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper.board(_route(&"raft"), body.global_position, [body] as Array[PlayerBody])
	assert_eq(member.where, CompanionKeeper.Where.ABOARD)
	# One spare tube: she clings to it and lands.
	shell.travel._results.append(_broken_raft(1))
	shell.session.travel_to(String(COAST), 2, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(member.where, CompanionKeeper.Where.ISLAND, "a tube held her up")
	assert_true(member.state.alive)
	# No tube left, no float worn: the sea takes her.
	var ashore := keeper.body_of(MARISOL)
	ashore.global_position = shell.session.body(1).global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper.board(_route(&"raft"), shell.session.body(1).global_position, [shell.session.body(1)] as Array[PlayerBody])
	shell.travel._results.append(_broken_raft(0))
	await _reef(3)
	assert_eq(member.where, CompanionKeeper.Where.GONE, "nothing held her up")
	assert_false(member.state.alive)
	assert_eq(keeper.fates()[MARISOL], EndingRoleData.NpcEndState.DIED)
	assert_false(shell.session.run_record.has_flag(&"companion_marisol_alive"))
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO, "alone on land after losing her")


func test_left_behind_she_weighs_on_the_lone_player() -> void:
	var body := await _run()
	var marisol := await _join(body)
	assert_not_null(marisol)
	if marisol == null:
		return
	var keeper := _keeper()
	body.meters.morale = 80.0
	marisol.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper.board(_route(&"dolphins"), body.global_position, [body] as Array[PlayerBody])
	assert_eq(keeper.last_call, &"marisol_refuse_binoculars_swim_1", "she will not swim behind the dolphins, and says so")
	assert_eq(keeper.members[MARISOL].where, CompanionKeeper.Where.GONE, "left on the sandbar")
	assert_true(shell.session.run_record.has_flag(&"companion_marisol_left_behind"))
	assert_almost_eq(body.meters.morale, 65.0, 0.01, "morale -15")
	assert_eq(keeper.fates()[MARISOL], EndingRoleData.NpcEndState.LEFT_BEHIND)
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
	assert_true(texts.has(CHAIR), "her coconut on the chair")
