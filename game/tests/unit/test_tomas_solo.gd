extends GutTest
## tomas (npcs-dialogue "Companions", endings-progression "Ending selection") with exactly 1 player,
## offline (no hosting, no port, no second peer), through the real shell on real reef cays and the
## journey's last island (the final bar since las-noventa-millas): the
## run's companion lot stands the old man at the empty raft; one talk and he joins and names every
## way off the cay; he walks at half speed; he refuses the raft ("Ni muerto.") and rides the boat;
## landed, he names the next cay's routes; on the last island he asks to stay, and the player either
## insists (20 morale, he comes and is ashore in Todos) or lets him stay (he waves in Solo). Dead,
## his cap is on the empty chair; the raft leaves him behind for good.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TOMAS: StringName = &"tomas"
const REEF: StringName = &"reef_traps"
const LAST: int = 6
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const WAVE: String = "Allá atrás, en el último cayo, un viejo levanta la mano y la deja levantada hasta que no se ve. Tomás se quedó donde nadie lo devuelve."
const CAP: String = "En la silla vacía, el sombrero de Tomás, con tres fechas escritas por dentro con bolígrafo: 1994, 2005, y la tercera sin el día, pero ya con la mala palabra."
const ASHORE: String = "Noventa y cuatro, dos mil cinco, y ahora. A la tercera va la vencida, carajo."

var settings_path: String = UserTmp.path("test_tomas_solo_settings.cfg")
var shell: GameShell
var his_island: int = 0
var shown: Array[String] = []


func before_each() -> void:
	shown.clear()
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


# The first run seed whose lot stands the old man on a reef cay, and that island.
func _seed() -> int:
	for run_seed: int in range(1, 300):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if plan.has(TOMAS):
			his_island = plan[TOMAS]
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
	shell.session.call_shown.connect(func(_speaker: Node2D, text: String) -> void: shown.append(text))
	_travel(his_island)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	return body


# Island `index` of the journey's main line: a reef cay as ReefSamples dresses it, the last island (the
# final bar, las-noventa-millas) as IslandSource resolves it. Re-pinned 2026-12-14: island 6 was a reef.
func _travel(index: int) -> void:
	var chain_id: StringName = Journey.island_id(index)
	var island_hash: String = ReefSamples.dressed(shell.travel.run_seed(), index).island_hash if chain_id == REEF \
		else String(IslandSource.resolve(chain_id, index, shell.travel.run_seed())["island_hash"])
	shell.session.travel_to(String(chain_id), index, island_hash, {1: ARRIVAL}, 0.0)


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


func _routes() -> IslandRoutes:
	return shell.session.get_node_or_null(^"Routes") as IslandRoutes


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


func _hidden() -> Array[StringName]:
	var found: Array[StringName] = []
	for route: RouteData in _routes().offered:
		if not _routes().is_discovered(route.id):
			found.append(route.id)
	return found


func _join(body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(TOMAS)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return _keeper().body_of(TOMAS)


# Rides `route` with the player to island `index`; his body there, or null.
func _ride(route: StringName, index: int) -> CompanionBody:
	var tomas := _keeper().body_of(TOMAS)
	var body := shell.session.body(1)
	if tomas != null:
		tomas.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	_keeper().board(_route(route), body.global_position, [body] as Array[PlayerBody])
	_travel(index)
	await wait_process_frames(2)
	return _keeper().body_of(TOMAS)


# Every route name of `ids` shown in one of his calls.
func _named(ids: Array[StringName]) -> bool:
	for text: String in shown:
		var all: bool = true
		for id: StringName in ids:
			all = all and text.contains(_route(id).get_display_name("es"))
		if all and text.begins_with("En el "):
			return true
	return false


func _texts(made: RunSummary) -> Array[String]:
	var texts: Array[String] = []
	for page: Dictionary in made.ending_pages:
		texts.append(page["text"])
	return texts


func test_solo_meets_him_he_names_the_routes_insisted_he_comes_ashore() -> void:
	var body := await _run()
	assert_between(his_island, 3, 5, "a reef cay before the last")
	var standing := NpcKeeper.of(shell.session).body_of(TOMAS)
	assert_not_null(standing, "the lot stood him there")
	if standing == null:
		return
	var hidden := _hidden()
	var tomas := await _join(body)
	assert_not_null(tomas, "one talk and he joins")
	if tomas == null:
		return
	var keeper := _keeper()
	var talk := NpcKeeper.of(shell.session)
	assert_eq(talk.last_heard[0], &"tomas_greet_1")
	assert_true(talk.last_heard.has(&"tomas_join_1"))
	assert_true(shell.session.run_record.has_flag(&"companion_tomas_alive"))
	assert_eq(_hidden(), [] as Array[StringName], "every way off this cay is known now")
	assert_false(hidden.is_empty(), "a reef cay hides most of its ways off")
	assert_true(String(keeper.last_call).begins_with("tomas_reveal_"), "he says how")
	assert_true(_named(hidden), "naming each route he revealed")
	var member: CompanionKeeper.Member = keeper.members[TOMAS]
	var block: CompanionData = member.npc.companion
	assert_almost_eq(CompanionVitals.walk_factor(member.state, block), 0.5, 0.0001, "half a walk")
	# The raft: ni muerto. The prompt names him; the boat takes him.
	tomas.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_eq(keeper.staying_names(_route(&"raft"), body.global_position, 1, "es"), PackedStringArray(["El Viejo Tomás"]))
	assert_eq(keeper.staying_names(_route(&"fishing_boat"), body.global_position, 1, "es"), PackedStringArray())
	var next: int = his_island + 1
	shown.clear()
	var landed := await _ride(&"fishing_boat", next)
	assert_not_null(landed, "he lands on the next cay")
	if landed == null:
		return
	assert_eq(member.where, CompanionKeeper.Where.ISLAND)
	assert_eq(_hidden(), [] as Array[StringName], "he knows this cay's ways off too")
	if next < LAST:
		assert_false(member.state.statuses.has(&"quedarse"), "not the last island yet")
	# The last island: he asks to stay.
	if next < LAST:
		landed = await _ride(&"fishing_boat", LAST)
	assert_not_null(landed)
	if landed == null:
		return
	assert_eq(keeper.last_call, &"tomas_ask_stay_1", "hasta aquí llego yo")
	assert_true(member.state.statuses.has(&"quedarse"))
	assert_eq(CompanionNeed.of(CompanionState.of_node(landed), block, CompanionBadgeTuning.new()), CompanionNeed.Kind.STAY, "his badge says so")
	assert_eq(keeper.staying_names(_route(&"fishing_boat"), body.global_position, 1, "es"), PackedStringArray(["El Viejo Tomás"]), "even the boat leaves without him")
	assert_true(keeper.staying_names(_route(&"raft"), body.global_position, 1, "es").has("El Viejo Tomás"), "and a raft too")
	# The player insists: it costs 20 morale and he comes.
	body = shell.session.body(1)
	var morale: float = body.meters.morale
	body.global_position = landed.global_position + Vector2(8.0, 0.0)
	landed.interactable.use(body)
	assert_eq(talk.last_heard[0], &"tomas_insisted_1", "'tá bien, cojones")
	assert_almost_eq(body.meters.morale, morale - 20.0, 0.5, "insisting weighs on everyone")
	assert_false(member.state.statuses.has(&"quedarse"))
	# hasta-en-balsa: nothing but rafts leaves the last island, and he said "voy, y hasta en balsa".
	assert_eq(keeper.staying_names(_route(&"raft"), body.global_position, 1, "es"), PackedStringArray(), "the raft's prompt names nobody")
	keeper.board(_route(&"raft"), landed.global_position, [body] as Array[PlayerBody])
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "he boards the final crossing, on a raft")
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companion_fates.get(TOMAS), EndingRoleData.NpcEndState.ARRIVED)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS, "a lone balsero who brings the old man ashore gets Todos")
	assert_true(_texts(made).has(ASHORE), "a la tercera va la vencida")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_let_him_stay_and_he_waves_in_solo() -> void:
	var body := await _run()
	var tomas := await _join(body)
	assert_not_null(tomas)
	if tomas == null:
		return
	var landed := await _ride(&"fishing_boat", LAST)
	assert_not_null(landed)
	if landed == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[TOMAS]
	body = shell.session.body(1)
	var morale: float = body.meters.morale
	landed.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper.board(_route(&"fishing_boat"), body.global_position, [body] as Array[PlayerBody])
	assert_eq(keeper.last_call, &"tomas_stay_wave_1", "¡vayan, coño!")
	assert_eq(member.where, CompanionKeeper.Where.GONE)
	assert_eq(keeper.fates()[TOMAS], EndingRoleData.NpcEndState.STAYED, "he stayed, of his own will")
	assert_true(shell.session.run_record.has_flag(&"companion_tomas_stayed"))
	assert_false(shell.session.run_record.has_flag(&"companion_tomas_left_behind"))
	assert_almost_eq(body.meters.morale, morale, 0.5, "letting him stay costs nothing")
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 6, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq([made.companions_saved, made.companions_lost], [0, 0], "neither saved nor lost")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO)
	assert_eq(_texts(made).find(WAVE), 1, "he waves, right after the title")


func test_the_raft_leaves_him_and_dead_his_cap_is_on_the_chair() -> void:
	var body := await _run()
	var tomas := await _join(body)
	assert_not_null(tomas)
	if tomas == null:
		return
	var keeper := _keeper()
	tomas.global_position = body.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper.board(_route(&"raft"), body.global_position, [body] as Array[PlayerBody])
	# His calls take turns across his states (the reveal came first), so either refusal line.
	assert_true(String(keeper.last_call).begins_with("tomas_refuse_vessel_"), "not on a raft")
	var refusal: DialogueLineData = NpcKeeper.of(shell.session).talk_of(TOMAS).line(keeper.last_call)
	assert_true(shown[-1].contains(refusal.text_es), "he says it over his head")
	assert_eq(keeper.fates()[TOMAS], EndingRoleData.NpcEndState.LEFT_BEHIND, "the raft leaves him behind")
	assert_true(shell.session.run_record.has_flag(&"companion_tomas_left_behind"))
	var pair := RunSummary.new()
	pair.landed = true
	pair.entries.append({"name": "Yuni", "dead": false})
	pair.entries.append({"name": "Lázaro", "dead": false})
	pair.set_companions(keeper.fates())
	EndingScene.fill(pair, false, GameState.content, "es")
	assert_eq(pair.ending_id, DataEnums.Ending.LOS_QUE_LLEGAMOS)
	assert_true(_texts(pair).has(CAP), "his cap on the empty chair")
	assert_false(_texts(pair).has(WAVE), "he did not choose to stay")


func test_parched_he_dies() -> void:
	var body := await _run()
	var tomas := await _join(body)
	assert_not_null(tomas)
	if tomas == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[TOMAS]
	member.flask = 0.0  # 2026-12-12: he carries a flask now; empty it first.
	member.state.thirst = 0.0
	member.state.health = 1.0
	keeper._physics_process(4.0)
	assert_false(tomas.alive, "parched, he dies")
	assert_eq(keeper.fates()[TOMAS], EndingRoleData.NpcEndState.DIED)
	assert_false(shell.session.run_record.has_flag(&"companion_tomas_alive"))
	var pair := RunSummary.new()
	pair.landed = true
	pair.entries.append({"name": "Yuni", "dead": false})
	pair.entries.append({"name": "Lázaro", "dead": false})
	pair.set_companions(keeper.fates())
	EndingScene.fill(pair, false, GameState.content, "es")
	assert_true(_texts(pair).has(CAP))


func test_he_says_sorry_to_marisols_belly_once() -> void:
	var body := await _run()
	var tomas := await _join(body)
	assert_not_null(tomas)
	if tomas == null:
		return
	var keeper := _keeper()
	var talk := NpcKeeper.of(shell.session)
	# Marisol travels with the party too (her record as the host keeps it).
	var marisol := CompanionKeeper.Member.new()
	marisol.npc = GameState.content.get_entry(&"npcs", &"marisol") as NpcData
	marisol.state = CompanionState.starting(marisol.npc)
	keeper.members[&"marisol"] = marisol
	tomas.global_position = body.global_position + Vector2(8.0, 0.0)
	tomas.interactable.use(body)
	assert_eq(talk.last_heard[0], &"tomas_chat_marisol_1", "perdón, polizón")
	tomas.interactable.use(body)
	assert_true(String(talk.last_heard[0]).begins_with("tomas_chat_"), "then his stories")
	assert_ne(talk.last_heard[0], &"tomas_chat_marisol_1", "the apology comes once")
