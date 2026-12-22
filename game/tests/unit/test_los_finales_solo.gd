extends GutTest
## los-finales with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell on the two-island journey (ShortJourney: leaving the coast cay is the final crossing): a lone
## balsero who lands with a companion whose NPC names El Niño (El Chino in the test's cache, standing
## in for Yunior) sees the card open on "El Niño."; a run that crossed in the almendrón with the gull
## aboard reads both on its card, before the piling line, and a run that did neither reads only the
## piling; someone never met is remembered by a flag in the credits. The flags never leave the
## machine. The crossing's plan is written short and calm, as the other shell tests do.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 1
const COAST: StringName = &"coast_cay"
const CHINO: StringName = &"el_chino"
const RODRIGUEZ: StringName = &"rodriguez"
const CREDIT_DIALOGUE: StringName = &"test_los_finales_solo_credit"
const CREDIT_ES: String = "Arriba, en el faro, alguien dejó la lámpara encendida."
const GULL_ES: String = "El galleguito se baja primero y sube la playa caminando, como si la playa fuera suya."
const CAR_ES: String = "Del almendrón quedan la llave en el bolsillo y el olor a gasolina en la ropa."
const PILOTE_ES: String = "Pisamos arena. Ahora empieza la otra cola: la de los papeles."

var settings_path: String = UserTmp.path("test_los_finales_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	ShortJourney.use()


func after_each() -> void:
	ShortJourney.restore()
	WeatherManager.stop()
	NetManager.leave()
	for key: String in ["npcs/%s" % CHINO, "npcs/%s" % RODRIGUEZ, "dialogue/%s" % CREDIT_DIALOGUE]:
		GameState.content._cache.erase(key)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell(run_seed: int = RUN_SEED) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = run_seed
	shell.island.with_creatures = false
	return shell


# The party on the coast cay, the journey's last island.
func _to_the_coast(shell: GameShell) -> void:
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.island.with_creatures = false
	assert_true(shell.travel.is_final_crossing(), "leaving the coast cay ends this journey")


# Builds the raft at its site and launches it from there: the final crossing.
func _launch(shell: GameShell) -> Crossing:
	var body := shell.session.body(1)
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft)
	if raft == null:
		return null
	body.global_position = raft.global_position
	var companions := CompanionKeeper.of(shell.session)
	if companions != null:
		for id: StringName in companions.members:
			var standing := companions.body_of(id)
			if standing != null:
				standing.global_position = raft.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	return shell.crossings[0] as Crossing if not shell.crossings.is_empty() else null


# A short, calm crossing ridden flat to the end, and the summary it opens.
func _land(shell: GameShell, crossing: Crossing) -> SummaryScreen:
	crossing.plan = CrossingPlan.create(60.0)
	crossing.tie(1)
	while not crossing.finished:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	for i: int in 12:
		await wait_process_frames(1)
		if shell.flow == GameShell.Flow.SUMMARY:
			break
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the run is over")
	assert_true(shell.travel.landed, "landed: noventa millas")
	return shell.screen as SummaryScreen


# The ending's pages, as the card writes them first, before it reads the libreta back.
func _card(summary: SummaryScreen) -> Array[String]:
	assert_not_null(summary.ending, "the card plays")
	if summary.ending == null:
		return [] as Array[String]
	# The summary lets go of its card when the card ends, so the test keeps its own hold on it.
	var card: LibretaEnding = summary.ending
	card.set_process(false)
	var scene: Array[String] = []
	for page: Dictionary in summary.summary.ending_pages:
		scene.append(page["text"])
	assert_false(scene.is_empty(), "the ending has a scene")
	if scene.is_empty():
		return scene
	assert_eq(card.texts(), [scene[0]] as Array[String], "the card opens on the scene's title")
	card.advance(600.0)
	assert_eq(card.texts().slice(0, scene.size()), scene, "and writes the whole scene before the libreta")
	return scene


# The first run seed whose companion lot stands El Chino on the coast cay.
func _seed_with_chino() -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(CHINO):
			return run_seed
	return 0


func test_solo_lands_with_the_kid_and_the_card_opens_on_el_nino() -> void:
	# El Chino stands in for Yunior: his NPC names El Niño as the ending his arrival picks.
	var npc := (GameState.content.get_entry(&"npcs", CHINO) as NpcData).duplicate(true) as NpcData
	npc.arrival_ending = DataEnums.Ending.EL_NINO
	GameState.content._cache["npcs/%s" % CHINO] = npc
	var run_seed: int = _seed_with_chino()
	assert_gt(run_seed, 0, "a seed stands him on the coast cay")
	var shell := _shell(run_seed)
	await _to_the_coast(shell)
	var body := shell.session.body(1)
	var standing := NpcKeeper.of(shell.session).body_of(CHINO)
	assert_not_null(standing, "the lot stood him on the coast cay")
	if standing == null:
		return
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	assert_true(PeopleRig.say_yes(body, standing), "he asks, and the lone player says yes")
	await wait_process_frames(2)
	var keeper := CompanionKeeper.of(shell.session)
	assert_true(keeper.has_joined(CHINO), "one talk and he joins")
	var crossing := await _launch(shell)
	if crossing == null:
		return
	assert_eq(keeper.members[CHINO].where, CompanionKeeper.Where.ABOARD, "he boards the raft")
	var summary := await _land(shell, crossing)
	assert_eq(summary.summary.ending_id, DataEnums.Ending.EL_NINO, "the kid came ashore: El Niño")
	assert_eq(summary.summary.companions_saved, 1, "one companion saved")
	var card := _card(summary)
	if card.is_empty():
		return
	assert_eq(card[0], "El Niño.", "the card opens on the fifth scene")
	assert_true(card[-1].begins_with("—Y ahora los créditos"), "and his last words close it")
	assert_eq(summary.heading.text, SummaryScreen.LANDED_HEADING)
	assert_eq(shell.session.run_flags_sent, 0, "a lone player's flags go nowhere")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_who_crossed_in_the_almendron_with_the_gull_reads_both() -> void:
	var shell := _shell()
	await _to_the_coast(shell)
	# Earlier in the run: the almendrón and the gull came along (their routes set these on the host).
	shell.session.run_record.set_flag(&"almendron_a_bordo")
	shell.session.run_record.set_flag(&"galleguito_a_bordo")
	var crossing := await _launch(shell)
	if crossing == null:
		return
	var summary := await _land(shell, crossing)
	assert_eq(summary.summary.ending_id, DataEnums.Ending.SOLO, "one survivor: Solo")
	assert_eq(summary.summary.flags.get(&"almendron_a_bordo"), true, "the summary keeps the run's flags")
	var card := _card(summary)
	if card.is_empty():
		return
	assert_eq(card[0], "Solo.")
	var gull: int = card.find(GULL_ES)
	assert_gt(gull, 0, "the gull walks up the beach")
	assert_eq(card.slice(gull, gull + 3), [GULL_ES, CAR_ES, PILOTE_ES] as Array[String], "then the car's key, then the piling")
	assert_eq(card[-1], PILOTE_ES, "nobody owns the last page here")
	assert_eq(shell.session.run_flags_sent, 0, "a lone player's flags go nowhere")


func test_solo_who_used_neither_reads_only_the_piling() -> void:
	var shell := _shell()
	await _to_the_coast(shell)
	var crossing := await _launch(shell)
	if crossing == null:
		return
	var summary := await _land(shell, crossing)
	var card := _card(summary)
	if card.is_empty():
		return
	assert_eq(card[0], "Solo.")
	assert_false(card.has(GULL_ES), "no gull came")
	assert_false(card.has(CAR_ES), "no car crossed")
	assert_eq(card[-1], PILOTE_ES, "the piling line needs no flag")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_someone_never_met_is_remembered_by_a_flag() -> void:
	# Rodríguez, never met, stands in for anyone remembered by a flag: a credits role in every ending,
	# any fate, while a run flag of this test is set (Caridad's own lamp fills her real roles, which
	# test_la_farera.gd checks).
	var npc := (GameState.content.get_entry(&"npcs", RODRIGUEZ) as NpcData).duplicate(true) as NpcData
	npc.dialogue_id = CREDIT_DIALOGUE
	var role := EndingRoleData.new()
	role.slot = &"credits"
	role.dialogue_state = &"ending_credits"
	var lamp := ConditionData.new()
	lamp.kind = ConditionData.Kind.FLAG_SET
	lamp.ref_id = &"test_los_finales_solo_lamp"
	role.conditions = [lamp] as Array[ConditionData]
	npc.ending_roles = [role] as Array[EndingRoleData]
	GameState.content._cache["npcs/%s" % RODRIGUEZ] = npc
	var line := DialogueLineData.new()
	line.id = &"test_los_finales_solo_credit_1"
	line.text_es = CREDIT_ES
	line.text_en = "Up at the lighthouse, someone left the lamp lit."
	var own := DialogueStateData.new()
	own.state = &"ending_credits"
	own.lines = [line] as Array[DialogueLineData]
	var dialogue := DialogueData.new()
	dialogue.id = CREDIT_DIALOGUE
	dialogue.states = [own] as Array[DialogueStateData]
	GameState.content._cache["dialogue/%s" % CREDIT_DIALOGUE] = dialogue
	var shell := _shell()
	await _to_the_coast(shell)
	shell.session.run_record.set_flag(&"test_los_finales_solo_lamp")
	var crossing := await _launch(shell)
	if crossing == null:
		return
	var summary := await _land(shell, crossing)
	var made: RunSummary = summary.summary
	assert_eq(made.companion_fates, {} as Dictionary[StringName, int], "nobody was met")
	var card := _card(summary)
	if card.is_empty():
		return
	assert_eq(card[-1], CREDIT_ES, "the lamp was lit: the credits remember it")
	assert_eq(card[-2], PILOTE_ES)
	# Unlit, the same landing carries no such line.
	var unlit := EndingScene.pages(made.ending_id, GameState.content, "es", made.companion_fates, DataEnums.Vessel.RAFT, 0, {} as Dictionary[StringName, bool])
	for page: Dictionary in unlit:
		assert_ne(page["text"], CREDIT_ES, "no lamp, no line")
