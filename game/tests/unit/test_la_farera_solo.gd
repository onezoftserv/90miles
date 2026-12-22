extends GutTest
## la-farera with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell on a journey whose second island is the lighthouse key (restored after each test; never a
## pinned seed): Caridad stands at the keeper's house with Alfredo beside her, and no drum lies there
## before she asks; her ask lays two drums on the shallows beside deep water, each pulled out in her
## set's hold; both in the bag light the lamp, and the letter is asked right after; the next talk
## hands the letter over, kept when its carrier falls overboard; she is in the Solo ending. A Maestro
## hears a colleague's greeting and gets the medal; anyone else does not. With Alfredo along, the
## letter's last line ends on two choices: the panel opens at the end of the talk, and telling her
## the truth sets the flag and plays her answer; leaving the panel asks again on the next talk. On
## the final crossing (the two-island journey) a lit lamp halves the Gulf Stream's drift and the beam
## shows.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARIDAD: StringName = &"caridad"
const ALFREDO: StringName = &"alfredo"
const CHAIN: StringName = &"lighthouse_caridad"
const HOUSE: StringName = &"keepers_house"
const DRUM: StringName = &"bidon"
const LETTER: StringName = &"carta_de_caridad"
const LAMP: StringName = &"caridad_lamp"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const GREET: Array[StringName] = [&"caridad_greet_1", &"caridad_greet_2"]
const GREET_MAESTRO: Array[StringName] = [&"caridad_greet_maestro_1", &"caridad_greet_maestro_2"]
const OFFER: Array[StringName] = [&"caridad_el_queroseno_offer_1", &"caridad_el_queroseno_offer_2", &"caridad_el_queroseno_offer_3"]
const DONE: Array[StringName] = [&"caridad_el_queroseno_done_1", &"caridad_el_queroseno_done_2", &"caridad_el_queroseno_done_3"]
const DONE_MAESTRO: Array[StringName] = [&"caridad_el_queroseno_done_maestro_1", &"caridad_el_queroseno_done_maestro_2", &"caridad_el_queroseno_done_maestro_3", &"caridad_el_queroseno_done_maestro_4"]
const CARTA_OFFER: Array[StringName] = [&"caridad_la_carta_offer_1", &"caridad_la_carta_offer_2", &"caridad_la_carta_offer_3"]
const CARTA_DONE: Array[StringName] = [&"caridad_la_carta_done_1", &"caridad_la_carta_done_2"]
const CARTA_ALFREDO: Array[StringName] = [&"caridad_la_carta_done_alfredo_1", &"caridad_la_carta_done_alfredo_2", &"caridad_la_carta_done_alfredo_3"]
const TOLD: Array[StringName] = [&"caridad_la_carta_told_1", &"caridad_la_carta_told_2", &"caridad_la_carta_told_3"]
const COAST: StringName = &"coast_cay"

var rig: PeopleRig = PeopleRig.new(self, "test_la_farera_solo")


# el-faro-apagado: these cases need Caridad's lighthouse, so the lighthouse key is pinned to its
# standard variant for the whole file (a run seed's own draw may give the dark lighthouse, which has no Caridad).
func before_all() -> void:
	ChainVariants.pin(&"lighthouse_caridad", &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	rig.before()
	Journey.use(_faro_journey())


func after_each() -> void:
	Journey.use(null)
	rig.after()


# The sandbar, the lighthouse key, then a reef: a line, so one crossing reaches the lighthouse.
static func _faro_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


# A solo shell on the lighthouse key, its lone player of `background`. Null when it did not land.
func _on_the_lighthouse(background: StringName = &"pescador") -> GameShell:
	var shell := rig.shell(RUN_SEED)
	shell.session.body(1).background_id = background
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	await wait_process_frames(2)
	shell.session.body(1).player_input.enabled = false
	LibretaKeeper.of(shell.session).card.clear()
	return shell


func _drums(shell: GameShell) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == DRUM:
			found.append(item)
	return found


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# Pulls out every drum lying on the island into the lone player's bag.
func _haul(shell: GameShell, drums: Array[WorldItem]) -> void:
	var body := shell.session.body(1)
	for drum: WorldItem in drums:
		body.global_position = drum.global_position
		drum.interactable.use(body)
	await wait_process_frames(2)


# Lights the lamp the quick way: the drums in hand, a first talk, then the pay. Returns the pay's lines.
func _light(shell: GameShell) -> Array[StringName]:
	var body := shell.session.body(1)
	if not NpcKeeper.of(shell.session).talk_of(CARIDAD).has_met(body.get_instance_id()):
		PeopleRig.talk(shell, CARIDAD)
	body.inventory.add(DRUM, 2)
	return PeopleRig.talk(shell, CARIDAD)


# la-leccion: a plain talk by day may end with her come-back-tonight line; her lines without the lesson's.
static func _her_own(lines: Array[StringName]) -> Array[StringName]:
	var own: Array[StringName] = []
	for line_id: StringName in lines:
		if not String(line_id).begins_with("caridad_leccion_"):
			own.append(line_id)
	return own


# Talks to NPC `id` and lets the talk panel run to its end (the press of a player reading on).
func _talk_through(shell: GameShell, id: StringName) -> Array[StringName]:
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	var npc := keeper.body_of(id)
	body.global_position = npc.global_position + Vector2(8.0, 0.0)
	keeper.last_heard = []
	npc.interactable.use(body)
	var heard: Array[StringName] = keeper.last_heard.duplicate()
	for press: int in 40:
		if not keeper.panel.is_open():
			break
		keeper.panel.press()
		await wait_process_frames(1)
	return heard


func test_solo_lights_the_lamp_and_carries_the_letter() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell, "the lone player lands on the lighthouse key")
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var standing := keeper.body_of(CARIDAD)
	assert_not_null(standing, "Caridad at her house")
	if standing == null:
		return
	var house: Vector2i = shell.island.built.poi_cells[HOUSE]
	var spot: Vector2i = CreatureNav.cell_of(standing.position)
	assert_lte(_chebyshev(spot, house), 2, "by the keeper's house")
	var alfredo := keeper.body_of(ALFREDO)
	assert_not_null(alfredo, "Alfredo argues with her there")
	if alfredo != null:
		assert_lte(_chebyshev(CreatureNav.cell_of(alfredo.position), house), 3, "at the same house")
	var before: int = _drums(shell).size()
	assert_eq(before, 0, "no drum lies there before she asks")
	# The first talk: her greeting and the kerosene; the drums go down.
	assert_eq(PeopleRig.talk(shell, CARIDAD), GREET + OFFER, "never the letter before the lamp")
	await wait_process_frames(2)
	var drums := _drums(shell)
	assert_eq(drums.size(), 2, "two drums")
	var built: IslandLayout = shell.island.built
	var drum_cells: Array[Vector2i] = []
	for drum: WorldItem in drums:
		var cell: Vector2i = CreatureNav.cell_of(drum.position)
		drum_cells.append(cell)
		assert_eq(built.terrain.cells.get(cell, -1), DataEnums.Terrain.SHALLOWS, "%s in the shallows" % cell)
		var by_deep: bool = false
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			by_deep = by_deep or built.terrain.cells.get(cell + side, -1) == DataEnums.Terrain.DEEP
		assert_true(by_deep, "%s beside deep water" % cell)
		assert_lte(_chebyshev(cell, spot), 18, "%s within her sight" % cell)
		assert_eq(drum.harvest_hold_s, 3.0, "pulled out in her set's hold")
	if drum_cells.size() == 2:
		assert_gte(Vector2(drum_cells[0] - drum_cells[1]).length(), 5.0, "apart")
	# A talk with one drum is still a wait.
	await _haul(shell, drums.slice(0, 1))
	assert_eq(body.inventory.count_id(DRUM), 1)
	var waiting: Array[StringName] = _her_own(PeopleRig.talk(shell, CARIDAD))
	assert_true(String(waiting[-1]).begins_with("caridad_el_queroseno_active_"), "one drum is not the lamp")
	await _haul(shell, _drums(shell))
	assert_eq(body.inventory.count_id(DRUM), 2, "both drums in the bag")
	assert_eq(keeper.prompt_for(CARIDAD, body, "es"), "Darle los bidones a Caridad")
	# Both drums light the lamp; the letter is asked right after.
	assert_eq(PeopleRig.talk(shell, CARIDAD), DONE + CARTA_OFFER)
	assert_eq(body.inventory.count_id(DRUM), 0, "the drums are hers")
	assert_true(shell.session.run_record.has_flag(LAMP), "the lamp burns tonight")
	assert_false(shell.session.run_record.has_flag(&"keepsake_medalla_caridad"), "no Maestro, no medal")
	assert_eq(keeper.prompt_for(CARIDAD, body, "es"), "Llevar la carta de Caridad")
	# The next talk hands the letter over.
	assert_eq(PeopleRig.talk(shell, CARIDAD), CARTA_DONE)
	assert_eq(body.inventory.count_id(LETTER), 1, "the letter in the bag")
	assert_true(shell.session.run_record.has_flag(&"caridad_carta"))
	assert_true(shell.session.run_record.has_flag(&"caridad_la_carta_done"))
	var after: Array[StringName] = PeopleRig.talk(shell, CARIDAD)
	assert_true(String(after[-1]).begins_with("caridad_la_carta_after_"), "her talk closes on the letter")
	assert_eq(keeper.choices.offer_of(1).get("line"), after[-1], "no choice without Alfredo along")
	assert_true(NpcChoices.offered(keeper.talk_of(CARIDAD), after[-1], body).is_empty())
	# She is in the Solo ending, and the letter reaches a neighbour's drawer.
	var texts: Array[String] = []
	for page: Dictionary in EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es", {}, DataEnums.Vessel.RAFT, 0, shell.session.run_record.flags):
		texts.append(String(page["text"]))
	var talk := keeper.talk_of(CARIDAD)
	assert_true(texts.has(talk.line(&"caridad_ending_credits_solo").text_es), "Caridad in Solo")
	assert_true(texts.has(talk.line(&"caridad_ending_letter_kept").text_es), "and her letter")


func test_a_maestro_hears_a_colleague_and_gets_the_medal() -> void:
	var shell: GameShell = await _on_the_lighthouse(&"maestro")
	assert_not_null(shell)
	if shell == null:
		return
	assert_eq(PeopleRig.talk(shell, CARIDAD), GREET_MAESTRO + OFFER, "a colleague's greeting")
	assert_eq(_light(shell), DONE_MAESTRO + [&"caridad_la_carta_offer_1", &"caridad_la_carta_offer_2", &"caridad_la_carta_offer_3"] as Array[StringName], "and the medal in her thanks")
	assert_true(shell.session.run_record.has_flag(LAMP))
	assert_true(shell.session.run_record.has_flag(&"keepsake_medalla_caridad"), "the medal opens at the run's end")


func test_with_alfredo_along_she_can_be_told_the_truth() -> void:
	var shell: GameShell = await _on_the_lighthouse()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	if keeper.body_of(ALFREDO) == null:
		fail_test("Alfredo stands at the house")
		return
	# He joins on a talk.
	PeopleRig.talk(shell, ALFREDO)
	assert_true(PeopleRig.say_yes(body, keeper.body_of(ALFREDO)), "he asks, and the lone player says yes")
	await wait_process_frames(3)
	assert_true(CompanionKeeper.of(shell.session).has_joined(ALFREDO), "the doctor joins")
	assert_eq(_light(shell).slice(-3), CARTA_OFFER)
	# The letter's talk: his whisper under his name, her question, then the panel at the end.
	var heard: Array[StringName] = await _talk_through(shell, CARIDAD)
	assert_eq(heard, CARTA_ALFREDO, "his whisper, then her question")
	assert_eq(body.inventory.count_id(LETTER), 1, "the letter is handed over all the same")
	var panel := keeper.choices.panel
	assert_not_null(panel, "the run's HUD made the choice panel")
	if panel == null:
		return
	assert_true(panel.is_open(), "the choices open at the end of the talk")
	assert_eq(panel.choice_count(), 2)
	assert_eq(ChoicePanel.label_of(panel.shown[0], "es"), "Decirle la verdad")
	assert_eq(ChoicePanel.label_of(panel.shown[1], "es"), "No decirle nada")
	# Leaving the panel picks nothing; her next talk asks again.
	panel.close()
	assert_false(shell.session.run_record.has_flag(&"caridad_verdad"))
	assert_false(shell.session.run_record.has_flag(&"caridad_callado"))
	var again: Array[StringName] = await _talk_through(shell, CARIDAD)
	assert_eq(again[-1], &"caridad_la_carta_after_alfredo_1", "she asks again")
	assert_true(panel.is_open(), "and the choices come back")
	# Telling her: the flag, and her answer to the one who told.
	keeper.last_heard = []
	assert_true(panel.choose(0), "the truth")
	await wait_process_frames(2)
	assert_true(shell.session.run_record.has_flag(&"caridad_verdad"), "she knows")
	assert_false(shell.session.run_record.has_flag(&"caridad_callado"))
	assert_eq(keeper.last_heard, TOLD, "her answer")
	assert_eq(body.inventory.count_id(LETTER), 1, "the letter is kept")
	assert_false(keeper.choices.decide(1, CARIDAD, &"caridad_la_carta_after_alfredo_1", &"callar"), "asked once")
	assert_false(shell.session.run_record.has_flag(&"caridad_callado"))
	var later: Array[StringName] = _her_own(PeopleRig.talk(shell, CARIDAD))
	assert_true(String(later[-1]).begins_with("caridad_la_carta_after_told_"), "and talks of it after")


func test_the_lit_lamp_halves_the_final_crossings_drift_and_shows_the_beam() -> void:
	ShortJourney.use()
	var shell := rig.shell(1)
	shell.session.run_record.set_flag(LAMP)
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.island.with_creatures = false
	assert_true(shell.travel.is_final_crossing(), "leaving the coast cay ends this journey")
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
		return
	body.global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	var crossing := shell.crossings[0] as Crossing if not shell.crossings.is_empty() else null
	assert_not_null(crossing)
	if crossing == null:
		return
	var tuning := EstrechoTuning.standard()
	assert_true(crossing.in_strait, "the Strait")
	assert_true(crossing.lamp_lit, "lit by her lamp")
	assert_almost_eq(crossing.route.current_tiles_per_s, tuning.current_tiles_per_s * tuning.beam_current_factor, 0.0001, "half the Stream")
	assert_not_null(crossing.get_node_or_null(NodePath(String(FaroBeamView.NODE_NAME))), "her beam on the sea")
	var unlit := EstrechoPass.strait_route(GameState.content.get_entry(&"routes", &"raft") as RouteData, tuning, false)
	var mode: CrossingDrift.Mode = crossing.drift.mode_of(crossing)
	var expected_dark: float = crossing.drift.rate_of(mode, unlit) * 10.0
	var expected_lit: float = crossing.drift.rate_of(mode, crossing.route) * 10.0
	assert_gt(expected_dark, 0.0, "the Stream would push it")
	assert_almost_eq(expected_lit, expected_dark * 0.5, 0.0001, "half the drift in 10 s")
